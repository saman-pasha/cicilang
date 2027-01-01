%% cicilang -- library(ccl_check): the safe part. The ownership check,
%% run by cicilang_ir/2 before anything is lowered.
%%
%% An OWNER is a pointer declared with the qualifier `own' -- a local, a
%% parameter (the callee owns what it is given), or a FIELD of a struct held
%% by an owner or by value (`a->name', `p.name', `p.inner.name'). An owner is
%% linear: it is CONSUMED exactly once on every path, by free(p) or fclose(p),
%% by move(p) (into another owner, or as an argument), by `return p', or by
%% passing it to a function whose parameter is `own'; a defer(p) { free(p); }
%% consumes it at the scope's exit, on every path, as the lowering runs it.
%% A consumed owner may own again by assignment. clone(p) hands a function a
%% fresh copy of what p points to (a statement expression whose last value is
%% a new owner), so p is not consumed.
%%
%% The states of an owner: live (holds memory), null (holds nothing: a null
%% constant was assigned; freeing or moving it is fine, so is overwriting it),
%% unset (declared without a value, or a field of a struct fresh from malloc:
%% garbage, not to be read, freed or moved), moved (consumed), partial (moved
%% on one path and not on another: not to be used, and a leak where a live one
%% would be). The walk is flow-sensitive: the states are threaded through the
%% statements and joined at every merge; a path that ends (return, break,
%% continue) contributes its state where it goes.
%%
%% A struct's own fields go with the struct. Freeing an owner (free, fclose)
%% demands its fields consumed first, else the field leaks; moving it (move,
%% an own parameter, return) demands them complete -- live or null -- and moves
%% them along; a struct copied by value moves its fields into the copy. An own
%% pointer from a call other than malloc/calloc/realloc is complete; one from
%% malloc has unset fields. Only a variable's own fields are tracked, and the
%% fields of the structs it holds by value: what an own pointer FIELD points to
%% is not opened (a list's next is one owner, whatever it holds).
%%
%% A BORROW is a plain pointer whose value came from an owner -- `char *q = p',
%% `q = p + 1', `&p[i]', `&p->x', `a->name', or from another borrow. It is
%% bound to the owner: the moment the owner is consumed the borrow dangles, and
%% a use of it is refused; a borrow may not be returned, since the owner is
%% consumed by then; and a borrow, or an owner's pointer, may only be held by a
%% local plain pointer -- stored into a plain struct field, an array element,
%% through a pointer, or into a global, the checker could not follow it, so
%% that is refused. An OWN field or slot receives an owner (moved in), a null,
%% or a fresh value, never a borrow. Assigning a borrow from something else
%% unbinds it.
%%
%% A PLAIN POINTER PARAMETER is a borrow of the caller's, tagged with its own
%% name: the callee may read it, pass it on, and return it (the caller still
%% owns what it points to), but not store it, free it, or move it -- so a
%% borrow handed to any function is safe, and `own' is the one way memory
%% comes in. What a borrowed pointer reaches -- a member, an element, what it
%% points to -- is borrowed from the same. A callee's prototype is read the
%% same way through a function pointer.
%%
%% A TIE is declared with the word tie, `x tie y': x lives within y. y is
%% declared before x -- in scope, an earlier parameter, an earlier member of
%% the struct -- and x is dead the moment y is consumed or y's scope ends. A
%% tied plain value is a BORROW of y (of y's root, when y is itself a borrow),
%% whatever its type: it dangles when y goes, may not escape, and takes only
%% values whose root outlives y (y within the root: the same, or tied to it).
%% A tied OWNER must be consumed before y is, and may be moved
%% only into a slot within y, or to a parameter tied the same way. A struct
%% member tied to an earlier member is such a slot in every instance (`l.cur'
%% tied to `l.head'), where a borrow of the tie may be stored -- the one place
%% a borrow is stored; a struct instance tied to an owner may hold borrows of
%% it in any plain field. On a prototype the tie is a contract: a parameter
%% tied to an earlier one is checked at every call, the argument within the
%% argument; a result tied to a parameter makes the caller's variable a borrow
%% of that argument, and the callee's returns are checked against it. A tie
%% to a plain local ANCHORS it: a root consumed by nothing, ending with its
%% scope, so what is tied to it dangles there; `&x' of a plain local and a
%% local array used as a pointer anchor it the same way.
%%
%% THE ERRORS, each error(ownership(Kind, Name, Form), where(Function, line(L))),
%% the line the statement's, Name the owner's path (`a->name'):
%%   use_after_move      a consumed owner read, passed, freed again (the double free)
%%   owner_unset         an owner read, passed, freed or moved before it was given anything
%%   borrow_after_move   a borrow used after its owner was consumed (a tied value after its tie went)
%%   borrow_after_call   a borrow used after a call that may replace its owner, a struct's own field (0.265)
%%   borrow_into_call    a borrow of such a field handed to the call that may replace it, beside its struct (0.293)
%%   assign_to_const     an own field of a const object assigned (0.265; in clang's words)
%%   borrow_escapes      a borrow returned from the function
%%   borrow_stored       a borrow stored where it outlives the function -- a global, through a pointer -- and is no flow, or into an own slot;
%%                       a local's own slot holds it (1.6.127)
%%   borrow_consumed     a borrow freed, or passed where an owner is taken (a parameter freed in its callee)
%%   borrow_incomplete   an own field of a struct a parameter points to, freed or moved out and not replaced by the return
%%   owner_stored        an owner's pointer stored into a plain slot that outlives the function, or moved into any (its ownership would be lost)
%%   owner_leaked        an owner live, or partial, at its scope's end, at a return, or a field when its struct is freed
%%   owner_across_throw  an owner live where a call that may throw is made outside every try, which no defer frees (C++)
%%   move_in_loop        an owner from outside a loop consumed inside it (and not re-assigned)
%%   move_of_non_owner   move(x) of something that is not an owner
%%   owner_overwritten   assignment to a live owner (what it held would leak)
%%   goto_with_owners    a goto over a plain pointer's fresh memory or an own array's declaration (it would be garbage)
%%   goto_over_defer     a goto over a `defer' (or a C++ local with a destructor) to a label in its scope
%%   tie_unknown         `tie y' with no y declared before it (in scope, an earlier parameter or member)
%%   tie_outlived        an owner tied to y still live when y is consumed
%%   tie_escapes         a tied owner moved beyond its tie: into an untied slot, to an untied own parameter, returned with no result tie
%%   tie_mismatch        a value not within the tie of the slot, the parameter or the result it is given to
%%   own_unbounded       an own pointer with no owner to name: behind a plain pointer, in an array with no constant bound, an array parameter
%%   own_array_by_value  a struct with an own array held by value
%%   own_array_untagged  an own array in a struct without a tag
%%   array_unset         an own array not zeroed at birth: from malloc or realloc, or a local without an initializer
%%   elem_not_moved      an own array's element given to an owner, an own field or an element with no move (0.307)
%%   result_untied       a borrow of an own array of static storage returned with no tie on the result (0.307)
%%   slot_not_moved      an own pointer of static storage given to an owner with no move (1.6.126)
%%   slot_untied         a borrow of an own pointer of static storage returned with no tie on the result (1.6.126)
%%   slot_left_freed     an own pointer of static storage handed to a function that leaves it freed (1.6.126)
%%   field_left_freed    an own field behind a pointer handed to such a function (1.6.214)
%% A plain pointer LOCAL given fresh memory -- malloc's result, an untied
%% function's, anything not null, not static, not a borrow -- is LOOSE: memory
%% with no owner behind it, that the check follows as an owner without the
%% word. free (fclose, realloc, an own parameter), a return, a store into a
%% slot, or an own slot taking it over consumes it; a borrow of it dangles
%% when it is freed, as an owner's would; and where it is still unconsumed --
%% its scope's end, a return, an overwrite -- it is refused (owner's rule:
%% every pointer has an ownership path, or the program is not accepted):
%%   unconsumed          a loose pointer (a plain local holding fresh memory) at its scope's end, a return, or overwritten
%%   untied              a slot the check cannot follow -- a field, an element, a global, *p, a struct by value -- given a value with no owner behind it
%% An OWN ARRAY, `own node *c[4]', holds a fixed number of owners: which one an
%% index names cannot be told at compile time, so the array is one key whose
%% elements are null or owned -- an invariant the lowering keeps by draining
%% it: every non-null element freed (its own struct drained first) when the
%% struct holding it is freed or the local's scope ends, the old element freed
%% when one is overwritten, the slot nulled when an element is moved out or
%% consumed. The check asks the rest: an element takes an owner (moved in), a
%% null or a fresh value, never a borrow; an element leaves by move (or free,
%% or an own parameter), and every borrow of the array dangles when any
%% element goes; the array is zeroed at birth (calloc, an initializer, a call:
%% `array_unset' for malloc or nothing); it lives as a local or in a struct
%% behind an own pointer, never by value (`own_array_by_value': a copy would
%% own its elements twice), in a struct with a tag (`own_array_untagged': the
%% drain is a function named by it); and an own pointer sits nowhere else --
%% behind a plain pointer, in an array with no constant bound, as an array
%% parameter -- `own_unbounded'. One more bound the check can name: a struct's
%% LAST member may be `own T *a[n]' with n an earlier integer member of the
%% same struct, a flexible array the developer allocates room for and counts
%% (`calloc(1, sizeof(struct s) + k * sizeof(T *))', `s->n = k'); the drain
%% loops to n. A wrong n is the developer's, as a wrong index is.
%%
%% A function's result may be tied to a static local of its own or to a global
%% (`tie table'): the caller's variable is then a borrow of static storage,
%% static(Name), which nothing ends and nothing may free. `if (!p)' and
%% `if (p == NULL)' make an owner null on the then path, `if (p)' and
%% `if (p != NULL)' on the else path, its own fields with it.
%% Not tracked: what a plain pointer reaches is not opened for ownership (a
%% borrowed struct's own field may be given an owner, that is all).

:- use_module(library(ccl_infer)).

ccl_check_units(Units0) :- nb_setval('$ck_refs', []), ccl_nm_open('$ck_refrec'), ccl_nm_open('$ck_inits'), ccl_nm_open('$ck_own_inits'), ccl_nm_open('$ck_null_inits'), ccl_nm_open('$ck_leaves'), ccl_nm_open('$ck_ret_nulls'), nb_setval('$ck_arrays', []), ccl_nm_open('$ck_lv_one'), ccl_nm_open('$ck_lv_fill'), ccl_nm_open('$ck_lv_roads'), ccl_nm_open('$ck_arr_of'), nb_setval('$ck_arr_now', []), nb_setval('$ck_hs_any', no), nb_setval('$ck_ra_any', no), nb_setval('$ck_hs_fns', []), nb_setval('$ck_gv_uses', []), nb_setval('$ck_releasers', []), nb_setval('$ck_lv_names', []), nb_setval('$ck_targets', []), nb_setval('$ck_entry_unset', []), nb_setval('$ck_return_warns', []), nb_setval('$ck_lj_out', off), ccl_ensure_globals, ccl_scope_init, catch(retractall('$ir_hlib'(_)), _, true), ck_sys_fns(Units0), ck_note_units(Units0), ck_neg_arrays(Units0), ck_const_callees(Units0, Units1), ck_const_places(Units1, Units2), ck_member_lits(Units2, Units), ck_arr_note(Units), ck_program_globals(Units), ck_flows(Units), ck_static_results(Units), ck_static_arrays, ck_static_writes(Units), ck_noreturn_fns(Units), ck_frame_slots(Units), ck_longjmp_fns(Units), ck_releasers(Units), ck_arr_note(Units), ck_async_entries(Units), ck_leaves(Units), ck_local_arrays(Units), ck_lj_refine(Units), ck_units(Units).   % no lowering's library functions (0.212)
ccl_check_noted(Units0) :- nb_setval('$ck_refs', []), ccl_nm_open('$ck_refrec'), ccl_nm_open('$ck_inits'), ccl_nm_open('$ck_own_inits'), ccl_nm_open('$ck_null_inits'), ccl_nm_open('$ck_leaves'), ccl_nm_open('$ck_ret_nulls'), nb_setval('$ck_arrays', []), ccl_nm_open('$ck_lv_one'), ccl_nm_open('$ck_lv_fill'), ccl_nm_open('$ck_lv_roads'), ccl_nm_open('$ck_arr_of'), nb_setval('$ck_arr_now', []), nb_setval('$ck_hs_any', no), nb_setval('$ck_ra_any', no), nb_setval('$ck_hs_fns', []), nb_setval('$ck_gv_uses', []), nb_setval('$ck_releasers', []), nb_setval('$ck_lv_names', []), nb_setval('$ck_targets', []), nb_setval('$ck_entry_unset', []), nb_setval('$ck_return_warns', []), nb_setval('$ck_lj_out', off), ck_sys_fns(Units0), ck_neg_arrays(Units0), ck_const_callees(Units0, Units1), ck_const_places(Units1, Units2), ck_member_lits(Units2, Units), ck_arr_note(Units), ck_program_globals(Units), ck_flows(Units), ck_static_results(Units), ck_static_arrays, ck_static_writes(Units), ck_noreturn_fns(Units), ck_frame_slots(Units), ck_longjmp_fns(Units), ck_releasers(Units), ck_arr_note(Units), ck_async_entries(Units), ck_leaves(Units), ck_local_arrays(Units), ck_note_ctor_nulls(Units), ck_lj_refine(Units), ck_units(Units).   % on the table the caller built
%% A CALL THROUGH A POINTER THAT HOLDS ONE FUNCTION FOR GOOD IS A CALL OF THAT FUNCTION (1.6.214; C17 6.5.2.2/1, 6.7.3/6: a const object is
%% modified by nothing that the program may do): `static void (*const die)(int) = exit; ... die(3);' went on past the call, `use
%% after free' of what the branch had freed, and `static void (*const rel)(void *) = free; rel(p);' consumed nothing, `plain
%% pointer not consumed', where clang builds both. A pointer to a function is so where it is initialized by a function's name
%% -- a const one, at file scope or in a block; one that is not const where it is a block's or a static one and the unit names
%% it nowhere but as the callee of a call -- and no volatile one. The check reads the units with each such call written as the
%% call of the function (ck_const_callees/2), so that every rule of a call by its name holds there: what free, a closer or an
%% own parameter consumes, a call that does not return, a flow, a function that may longjmp. A pointer whose every use is
%% such a call loses its initializer there: it hands the function's name to nobody (ck_jumping_fn_value/1). A name that a
%% parameter or another declaration of the function has is that one's
ck_const_callees(Units, Units1) :- findall(P-G, ( ck_unit_item(Units, declaration(_, Sto, _, Vs)), Sto \== extern, is_list(Vs), member(var(P, T, I), Vs), ck_const_callee(P, T, I, G, K), ( K == const -> true ; Sto == static, ck_only_called(Units, P) ) ), Gs0), sort(Gs0, Gs),
    ( Gs == [], \+ ck_block_callee(Units) -> Units1 = Units ; ck_cc_units(Units, Gs, Units1) ).
%% a declarator of a pointer to a function given a function's name: const, or not
ck_const_callee(P, T, I, G, K) :- atom(P), nonvar(I), ck_fn_named(I, G), G \== P, catch(ccl_resolve_type(T, ptr(Q, F)), _, fail), catch(ccl_resolve_type(F, fn(_, _, _)), _, fail), \+ memberchk(volatile, Q),
    \+ ck_local_type(G, _), catch(ccl_gdeclared(G, GT), _, fail), catch(ccl_resolve_type(GT, fn(_, _, _)), _, fail), ( memberchk(const, Q) -> K = const ; K = plain ).
ck_fn_named(id(G), G) :- atom(G).
ck_fn_named(scoped(_, G), G) :- atom(G).   % C++: a qualified name is its bare name, as ck_expr/3 reads it: `std::exit'
ck_fn_named(addr(E), G) :- nonvar(E), ck_fn_named(E, G).
%% every use of the name P in a term is the callee of a call, `p(x)' or `(*p)(x)'
ck_only_called(T, P) :- findall(x, ( ck_sub_term(X, T), X == id(P) ), All), findall(x, ( ck_sub_term(X, T), nonvar(X), X = call(C, _), ck_callee_of(C, P) ), Cs), length(All, N), length(Cs, N).
ck_callee_of(C, P) :- nonvar(C), ( C = id(P0) -> P0 == P ; C = deref(C1), ck_callee_of(C1, P) ).
ck_block_callee(Units) :- ck_unit_item(Units, function(_, _, _, F, _, _, B)), \+ ck_library_fn(F), ck_sub_term(D, B), nonvar(D), D = declaration(_, _, _, Vs), is_list(Vs), member(V, Vs), nonvar(V), V = var(P, T, I), ck_const_callee(P, T, I, _, _), !.
ck_cc_units([], _, []).
ck_cc_units([unit(Is)|Us], Gs, [unit(Js)|Vs]) :- !, findall(P, ( member(P-_, Gs), ck_only_called([unit(Is)|Us], P) ), Os), ck_cc_items(Is, Gs, Os, Js), ck_cc_units(Us, Gs, Vs).
ck_cc_units([U|Us], Gs, [U|Vs]) :- ck_cc_units(Us, Gs, Vs).
ck_cc_items([], _, _, []).
ck_cc_items([I|Is], Gs, Os, [J|Js]) :- ck_cc_item(I, Gs, Os, J), ck_cc_items(Is, Gs, Os, Js).
ck_cc_item(namespace(A, B, Js0), Gs, Os, namespace(A, B, Js)) :- !, ck_cc_items(Js0, Gs, Os, Js).
ck_cc_item(extern_c(A, Js0), Gs, Os, extern_c(A, Js)) :- !, ck_cc_items(Js0, Gs, Os, Js).
ck_cc_item(declaration(L, Sto, B, Vs0), _, Os, declaration(L, Sto, B, Vs)) :- Os \== [], is_list(Vs0), member(var(P, _, _), Vs0), memberchk(P, Os), !, ck_cc_vars(Vs0, Os, Vs).
ck_cc_item(function(L, Sto, R, F, Ps, V, B0), Gs, _, function(L, Sto, R, F, Ps, V, B)) :- B0 \== none, \+ ck_library_fn(F), !,
    findall(N, ( member(X, Ps), compound(X), arg(2, X, N), atom(N) ), PNs), findall(N, ( ck_sub_term(X, B0), nonvar(X), X = var(N, _, _), atom(N) ), Ns0), append(PNs, Ns0, Ns),
    findall(P-G, ( ck_sub_term(D, B0), nonvar(D), D = declaration(_, Sto1, _, Vs), Sto1 \== extern, is_list(Vs), member(V1, Vs), nonvar(V1), V1 = var(P, T, I), ck_const_callee(P, T, I, G, K), \+ memberchk(G, Ns), findall(x, ( member(N1, Ns), N1 == P ), [_]), ( K == const -> true ; ck_only_called(B0, P) ) ), Ls),
    findall(P-G, ( member(P-G, Gs), \+ memberchk(P, PNs), \+ memberchk(G, Ns) ), Map), findall(P, ( member(P-_, Ls), ck_only_called(B0, P) ), Os1),
    ( Map == [], Ls == [] -> B = B0 ; ck_cc_term(B0, Map, cc(Ls, Os1), B) ).
ck_cc_item(I, _, _, I).
ck_cc_vars([], _, []).
ck_cc_vars([V|Vs0], Os, [W|Vs]) :- ( V = var(P, T, _), memberchk(P, Os) -> W = var(P, T, none) ; W = V ), ck_cc_vars(Vs0, Os, Vs).
%% the calls of a term, Map the pointers that its place sees with their functions; a declaration of a block, and a for's, hides an outer
%% pointer of its name, or is one itself, to the block's end
ck_cc_term(T, _, _, T) :- \+ compound(T), !.
ck_cc_term(call(C, As0), Map, L, call(id(G), As)) :- member(P-G, Map), ck_callee_of(C, P), !, ck_cc_term(As0, Map, L, As).
ck_cc_term(block(Is0), Map, L, block(Is)) :- is_list(Is0), !, ck_cc_block(Is0, Map, L, Is).
ck_cc_term('$splice'(Is0), Map, L, '$splice'(Is)) :- is_list(Is0), !, ck_cc_block(Is0, Map, L, Is).
ck_cc_term(for(N, decl(D, Vs0), C0, St0, S0), Map, L, for(N, decl(D, Vs), C, St, S)) :- !, ck_cc_hidden(Vs0, Map, L, Map1), ck_cc_args([Vs0, C0, St0, S0], Map1, L, [Vs, C, St, S]).
ck_cc_term(var(P, T, _), _, cc(_, Os), var(P, T, none)) :- memberchk(P, Os), !.
ck_cc_term(T0, Map, L, T) :- T0 =.. [F|As0], ck_cc_args(As0, Map, L, As), T =.. [F|As].
ck_cc_args([], _, _, []).
ck_cc_args([A0|As0], Map, L, [A|As]) :- ck_cc_term(A0, Map, L, A), ck_cc_args(As0, Map, L, As).
ck_cc_block([], _, _, []).
ck_cc_block([I0|Is0], Map, L, [I|Is]) :- ck_cc_term(I0, Map, L, I), ( I0 = declaration(_, _, _, Vs), is_list(Vs) -> ck_cc_hidden(Vs, Map, L, Map1) ; Map1 = Map ), ck_cc_block(Is0, Map1, L, Is).
ck_cc_hidden(Vs, Map0, cc(Ls, _), Map) :- findall(P, member(var(P, _, _), Vs), Ps), findall(P-G, ( member(P-G, Map0), \+ memberchk(P, Ps) ), Map1), findall(P-G, ( member(P, Ps), memberchk(P-G, Ls) ), New), append(New, Map1, Map).
%% A LOCAL POINTER THAT NAMES ONE PLACE FOR GOOD IS THE PLACE (1.6.214; C17 6.5.3.2/3-4): `struct buf *pv = &h.v; int *q = &pv->data[0]; growb(pv, 1);
%% *q' read the block that growb freed, since `pv->data' was a borrow of h and not `h.v.data'; `struct S *p = &s; p->name = strdup("a");' left
%% s.name as it was, a leak that was built, and `free(p->name)' was `a borrow consumed'. A pointer whose every value is the address of one place of a
%% local or a parameter, or a null, which nothing steps or takes the address of, whose place's own names are declared once in the
%% function and are no pointer that it writes, is read as its place in every pass of the check: `p->f', `(*p).f' and `p[0].f' the place's member, `p' as a
%% call's argument its address. In C
ck_const_places(Units, Units) :- \+ ccl_lang(c), !.
ck_const_places(Units, Units1) :- ck_cp_units(Units, Units1).
ck_cp_units([], []).
ck_cp_units([unit(Is)|Us], [unit(Js)|Vs]) :- !, ck_cp_items(Is, Js), ck_cp_units(Us, Vs).
ck_cp_units([U|Us], [U|Vs]) :- ck_cp_units(Us, Vs).
ck_cp_items([], []).
ck_cp_items([I|Is], [J|Js]) :- ( I = function(L, Sto, R, F, Ps, V, B0), nonvar(B0), B0 = block(_), \+ ck_library_fn(F) -> ( ck_cp_map(B0, Ps, Map) -> ck_cp(B0, Map, B1) ; B1 = B0 ), ck_cp_fresh(B1, Ps, B), J = function(L, Sto, R, F, Ps, V, B) ; J = I ), ck_cp_items(Is, Js).
%% A PLAIN LOCAL POINTER THAT HOLDS A NEW STRUCT FROM ITS DECLARATION TO ITS free IS THE STRUCT'S OWNER (1.6.214): `struct S *h = calloc(1, sizeof *h); h->a =
%% strdup("x"); free(h);' lost the memory of h->a with no word, where `own struct S *h' was refused, as a plain pointer has no own fields in the
%% state. One whose one value is a call that gives new memory, and which is only read through, tested, handed to a plain parameter and freed by its
%% name, or handed on by it, is declared `own' for the check, which follows the fields then
ck_cp_fresh(B0, Ps, B) :- findall(P, ( ck_sub_term(D, B0), nonvar(D), D = declaration(_, Sto, _, Vs), Sto \== static, Sto \== extern, is_list(Vs), member(V, Vs), nonvar(V), V = var(P, T, I), atom(P), nonvar(I), ck_strip_casts(I, C), C = call(id(F), _), atom(F),
        \+ ck_own_type(T), catch(ck_pointee_fields(P, T, _), _, fail), ( memberchk(F, [malloc, calloc]) -> true ; ck_callee_sig(id(F), fn(RT, _, _)), ck_own_type(RT) ),
        \+ ck_param_pos(Ps, P, 1, _), ck_cp_once(B0, P), findall(x, ck_ptr_write(B0, P, _), [_]), once(( ck_sub_term(X, B0), nonvar(X), X = call(id(free), [A]), ck_strip_casts(A, A1), A1 == id(P) )), ck_fr(B0, P) ), Fs),
    ( Fs == [] -> B = B0 ; ck_fr_own(B0, Fs, B) ).
ck_fr(T, _) :- \+ compound(T), !.
ck_fr(id(N), P) :- !, N \== P.
ck_fr(E, _) :- functor(E, F, 1), memberchk(F, [sizeof, sizeof_type, alignof_type, alignof_expr, typeof]), !.
ck_fr(arrow(E, _), P) :- E == id(P), !.
ck_fr(member(E, _), P) :- ( E == deref(id(P)) ; E == index(id(P), int(0)) ), !.
ck_fr(not(E), P) :- !, ck_fr_test(E, P).
ck_fr(bin(Op, A, B), P) :- memberchk(Op, ['==', '!=', '&&', '||']), !, ck_fr_test(A, P), ck_fr_test(B, P).
ck_fr(if(_, C, A, B), P) :- !, ck_fr_test(C, P), ck_fr(A, P), ck_fr(B, P).
ck_fr(while(_, C, B), P) :- !, ck_fr_test(C, P), ck_fr(B, P).
ck_fr(cond(C, A, B), P) :- !, ck_fr_test(C, P), ck_fr(A, P), ck_fr(B, P).
ck_fr(call(F, As), P) :- !, ck_fr(F, P), \+ ( member(A, As), ck_strip_casts(A, A1), ( A1 == id(P) -> \+ ( F = id(free) -> true ; ck_callee_sig(F, fn(_, _, _)) ) ; \+ ck_fr(A, P) ) ).
ck_fr(T, P) :- T =.. [_|As], \+ ( member(A, As), \+ ck_fr(A, P) ).
ck_fr_test(E, P) :- ( E == id(P) -> true ; ck_fr(E, P) ).
ck_fr_own(T, _, T) :- \+ compound(T), !.
ck_fr_own(var(P, T0, I), Fs, var(P, T, I)) :- memberchk(P, Fs), !, catch(ccl_resolve_type(T0, ptr(Q, E0)), _, fail), ( T0 = ptr(_, E) -> true ; E = E0 ), T = ptr([own|Q], E).
ck_fr_own(T0, Fs, T) :- T0 =.. [F|As0], ck_fr_owns(As0, Fs, As), T =.. [F|As].
ck_fr_owns([], _, []).
ck_fr_owns([A0|As0], Fs, [A|As]) :- ck_fr_own(A0, Fs, A), ck_fr_owns(As0, Fs, As).
%% ONE WALK OF THE BODY GIVES WHAT THE RULE ASKS OF EACH NAME (1.6.222): its declarations' storage, its count and what is written into it, a table a name. Each declared name,
%% a plain integer too, had walks of its own: a function of 300 locals was 3.6 s of processor time where 1.6.212 took 0.4 s, and one of 1,500 was over a minute
ck_ix_make(B) :- ccl_nm_open('$ck_ixd'), ccl_nm_open('$ck_ixv'), ccl_nm_open('$ck_ixw'),
    forall(( ck_sub_term(X, B), nonvar(X), compound(X) ), ck_ix_note(X)), nb_setval('$ck_ix_on', yes).
ck_ix_note(declaration(_, S, _, Vs)) :- !, ( is_list(Vs) -> forall(( member(V, Vs), nonvar(V), V = var(N, _, _), atom(N) ), ck_ix_add('$ck_ixd', N, S)) ; true ).
ck_ix_note(var(N, _, I)) :- !, ( atom(N) -> ck_ix_add('$ck_ixv', N, x), ( I == none -> true ; ck_ix_add('$ck_ixw', N, I) ) ; true ).
ck_ix_note(assign(Op, L, R)) :- !, ( nonvar(L), L = id(N), atom(N) -> ( Op == '=' -> W = R ; W = '$other' ), ck_ix_add('$ck_ixw', N, W) ; true ).
ck_ix_note(X) :- functor(X, F, 1), memberchk(F, [preinc, predec, postinc, postdec, addr]), arg(1, X, A), nonvar(A), A = id(N), atom(N), !, ck_ix_add('$ck_ixw', N, '$other').
ck_ix_note(_).
ck_ix_add(T, N, V) :- ( ccl_nm_get(T, N, Vs0) -> ( ck_ix_enough(Vs0, V) -> true ; append(Vs0, [V], Vs), ccl_nm_put(T, N, Vs) ) ; ccl_nm_put(T, N, [V]) ).
%% ... a value a third time, or a seventeenth, tells the rule nothing more: it asks whether there is one, and one that is no null
ck_ix_enough(Vs, V) :- ( findall(x, ( member(V1, Vs), V1 == V ), [_, _|_]) -> true ; length(Vs, K), K >= 16 ).
ck_cp_map(B, Ps, Map) :- ck_ix_make(B), ( catch(ck_cp_map_(B, Ps, Map0), E, true) -> true ; Map0 = none ), nb_setval('$ck_ix_on', no), ( nonvar(E) -> throw(E) ; Map0 \== none, Map = Map0 ).
ck_cp_map_(B, Ps, Map) :- findall(P-Pl, ( ck_sub_term(D, B), nonvar(D), D = declaration(_, Sto, _, Vs), Sto \== static, Sto \== extern, is_list(Vs), member(V, Vs), nonvar(V), V = var(P, T, I0), atom(P), nonvar(I0), \+ ck_param_pos(Ps, P, 1, _), ck_cp_once(B, P), ck_cp_value(B, P, I), I = addr(Pl), ck_cp_place(Pl, R, Ptrs),
        ( ck_param_pos(Ps, R, 1, _) -> ck_al_once_param(B, R) ; ck_cp_once(B, R), ( I0 \== none, ck_strip_casts(I0, I1), I1 == I -> true ; ck_cp_before(B, R, P) ) ), \+ ( member(Q, Ptrs), ck_ptr_write(B, Q, _) ),
        ck_cp_typed(B, Ps, R, Pl, PT), catch(ccl_resolve_type(T, ptr(_, ET)), _, fail), ck_same_type(ET, PT) ), Map0),
    findall(P-as(H, Os), ck_cp_as(B, Ps, P, H, Os), Map1), Map0-Map1 \== []-[],
    findall('$own'(P), ( member(P-_, Map0), once(( ck_sub_term(X, B), nonvar(X), X = var(P1, T, _), P1 == P )), catch(ck_pointee_fields(P, T, _), _, fail) ), Map2), append([Map0, Map1, Map2], Map).
%% ... AND A POINTER WHOSE ONE VALUE IS ANOTHER'S, WHICH NOTHING WRITES AFTER ITS DECLARATION, NAMES THE SAME STRUCT (1.6.214): `struct S *q = h; q->a = strdup("x");
%% free(h);' over an owner h left h->a as it was, a leak that was built, `char *b = q->a; free(h->a); *b' read the freed block, each with no word, and `free(q->a)' was
%% `a borrow consumed'. The own fields alone are read by the other's name, and an argument that its callee does not take; Os the names of the members that hold them
ck_cp_as(B, Ps, P, H, Os) :- ck_sub_term(D, B), nonvar(D), D = declaration(_, Sto, _, Vs), Sto \== static, Sto \== extern, is_list(Vs), member(V, Vs), nonvar(V), V = var(P, T, _), atom(P), \+ ck_own_type(T), \+ ck_param_pos(Ps, P, 1, _), ck_cp_once(B, P), ck_cp_value(B, P, I), I = id(H), atom(H), H \== P,
    (   ck_param_pos(Ps, H, 1, J) -> \+ ck_ptr_write(B, H, _), ck_param_type(Ps, J, HT)
    ;   ck_cp_once(B, H), findall(W, ck_ptr_write(B, H, W), [_]), once(( ck_sub_term(X, B), nonvar(X), X = var(H1, HT, _), H1 == H )), ck_cp_before(B, H, P) ),
    catch(ccl_resolve_type(T, ptr(_, ET)), _, fail), catch(ccl_resolve_type(HT, ptr(_, HE)), _, fail), ck_same_type(ET, HE), catch(ck_pointee_fields(P, T, Ks), _, fail),
    findall(O, ( member(K, Ks), atom_concat(P, '->', P1), atom_concat(P1, O0, K), ( sub_atom(O0, Bf, 1, _, '.') -> sub_atom(O0, 0, Bf, _, O) ; O = O0 ) ), Os0), sort(Os0, Os).
%% the one value that a pointer has, wherever it is given it, a null beside it: `struct S *q = NULL; ... q = &s; free(q->a);'
ck_cp_value(B, P, V) :- findall(W, ( ck_ptr_write(B, P, W0), ck_strip_casts(W0, W), \+ ck_null(W) ), Ws0), sort(Ws0, [V]).
%% the other's declaration stands in the same block before it, or in one around it
ck_cp_before(B, H, P) :- ck_sub_term(X, B), nonvar(X), X = block(Is), is_list(Is), append(_, [D|Post], Is), nonvar(D), D = declaration(_, _, _, Vs), is_list(Vs), nth1(I, Vs, V), nonvar(V), V = var(H1, _, _), H1 == H, !,
    ( ck_sub_term(Y, Post) ; nth1(J, Vs, Y), J > I ), nonvar(Y), Y = var(P1, _, _), P1 == P, !.
ck_cp_once(_, N) :- nb_current('$ck_ix_on', yes), atom(N), !, ccl_nm_get('$ck_ixd', N, [S1]), S1 \== static, S1 \== extern, ccl_nm_get('$ck_ixv', N, [_]).
ck_cp_once(B, N) :- findall(S, ( ck_sub_term(D, B), nonvar(D), D = declaration(_, S, _, Vs), is_list(Vs), member(V, Vs), nonvar(V), V = var(N1, _, _), N1 == N ), [S1]), S1 \== static, S1 \== extern, ck_al_once(B, N).
%% a place's root and the pointers that it is reached through
ck_cp_place(E, _, _) :- var(E), !, fail.
ck_cp_place(id(N), N, []) :- atom(N).
ck_cp_place(member(E, F), R, Ps) :- atom(F), ck_cp_place(E, R, Ps).
ck_cp_place(arrow(E, F), R, [R]) :- atom(F), nonvar(E), E = id(R), atom(R).
ck_cp_typed(B, Ps, R, Pl, PT) :- ( ck_param_pos(Ps, R, 1, I) -> ck_param_type(Ps, I, RT) ; once(( ck_sub_term(V, B), nonvar(V), V = var(R0, RT, _), R0 == R )) ), catch(ccl_resolve_type(RT, RT1), _, fail),
    ( RT1 = ptr(_, ET) -> K = p(ET) ; K = s(RT1) ), ck_al_place(Pl, [R-K], PT, in, _).
ck_cp(T, _, T) :- \+ compound(T), !.
ck_cp(var(P, T, I), Map, var(P, T, I)) :- memberchk(P-_, Map), !.
ck_cp(arrow(E, F), Map, member(Pl1, F)) :- nonvar(E), E = id(P), atom(P), memberchk(P-Pl, Map), Pl \= as(_, _), !, ck_cp(Pl, Map, Pl1).
ck_cp(assign('=', L, R), Map, assign('=', L1, R1)) :- nonvar(L), ( L = deref(E) ; L = index(E, I), I == int(0) ), nonvar(E), E = id(P), atom(P), memberchk(P-Pl, Map), ( Pl = as(H, _) -> L1 = deref(id(H)) ; memberchk('$own'(P), Map), ck_cp(Pl, Map, L1) ), !, ck_cp(R, Map, R1).   % a struct with own fields stored whole through it, `*q = v'
ck_cp(arrow(E, F), Map, arrow(id(H), F)) :- nonvar(E), E = id(P), atom(P), memberchk(P-as(H, Os), Map), memberchk(F, Os), !.
ck_cp(member(E, F), Map, arrow(id(H), F)) :- nonvar(E), ( E = deref(X) ; E = index(X, I), I == int(0) ), nonvar(X), X = id(P), atom(P), memberchk(P-as(H, Os), Map), memberchk(F, Os), !.
ck_cp(member(E, F), Map, member(Pl1, F)) :- nonvar(E), ( E = deref(X) ; E = index(X, I), I == int(0) ), nonvar(X), X = id(P), atom(P), memberchk(P-Pl, Map), Pl \= as(_, _), !, ck_cp(Pl, Map, Pl1).
ck_cp(call(F0, As0), Map, call(F, As)) :- is_list(As0), !, ck_cp(F0, Map, F), findall(A, ( nth1(I, As0, A0), ( nonvar(A0), A0 = id(P), atom(P), memberchk(P-Pl, Map) -> ( Pl = as(H, _) -> ( ck_consumes(F0, I) -> A = A0 ; A = id(H) ) ; ck_cp(Pl, Map, Pl1), A = addr(Pl1) ) ; ck_cp(A0, Map, A) ) ), As).
ck_cp(T0, Map, T) :- T0 =.. [F|As0], ck_cp_list(As0, Map, As), T =.. [F|As].
ck_cp_list([], _, []).
ck_cp_list([A0|As0], Map, [A|As]) :- ck_cp(A0, Map, A), ck_cp_list(As0, Map, As).
ck_note_units([]).
ck_note_units([unit(Is)|Us]) :- ccl_items_note_program(Is), ck_note_units(Us).
%% A STATEMENT EXPRESSION THAT GIVES ITS OWN LOCAL RECORD'S MEMBERS THEIR VALUES AND THEN IS THE RECORD IS THE COMPOUND LITERAL OF THOSE VALUES (1.6.214): `t_ = Tok{p_, 1};' in a
%% member function over a struct with default member initializers, which the desugaring makes so, and C's `l->t = ({ struct tok t; t.b = s; t; });' were `no owner behind', where
%% the literal's own store was taken. Written so before the flows are asked, since they and the walk know a store by its form
ck_member_lits([], []).
ck_member_lits([unit(Is)|Us], [unit(Js)|Vs]) :- !, ck_ml_items(Is, Js), ck_member_lits(Us, Vs).
ck_member_lits([U|Us], [U|Vs]) :- ck_member_lits(Us, Vs).
ck_ml_items([], []).
ck_ml_items([I|Is], [J|Js]) :- ( I = function(L, Sto, R, F, Ps, V, B0), nonvar(B0), B0 = block(_), \+ ck_library_fn(F), once(( ck_sub_term(X, B0), nonvar(X), ( X = assign('=', _, Y), nonvar(Y), ck_member_lit(Y, _) ; ck_ml_stored(X, _) ) )) -> ck_ml(B0, B), J = function(L, Sto, R, F, Ps, V, B) ; J = I ), ck_ml_items(Is, Js).
ck_ml(T, T) :- \+ compound(T), !.
ck_ml(assign('=', L0, R0), assign('=', L, R)) :- nonvar(R0), ck_member_lit(R0, R1), !, ck_ml(L0, L), ck_ml(R1, R).
ck_ml(T0, T) :- ck_ml_stored(T0, T1), !, ck_ml_kids(T1, T).
ck_ml(T0, T) :- ck_ml_kids(T0, T).
ck_ml_kids(T0, T) :- T0 =.. [F|As0], ck_ml_all(As0, As), T =.. [F|As].
%% ... AND A PLAIN POINTER THAT A LITERAL GIVES THE RECORD THAT A POINTER NAMES IS A STORE INTO THAT MEMBER (1.6.214; C17 6.5.2.5/5): `*s = (struct sub){ 1, ctx, move(b->subs) };' over
%% new memory and a parameter ctx was `a borrow stored where it cannot be followed', where `s->ctx = ctx;' is followed to where the record goes (ck_fl2/1, ck_mh_hold/4)
ck_ml_stored(expr(L, assign('=', D, compound_lit(T, init(Is0)))), expr(L, E)) :- nonvar(D), D = deref(id(S)), atom(S), \+ sub_atom(S, 0, _, _, '$new'), is_list(Is0), \+ ck_mentions(Is0, S), catch(ccl_members_of(T, Ms), _, fail), ck_ml_named(Is0, Ms, Ms, Is, Fs), Fs \== [], ck_ml_chain(Fs, S, assign('=', D, compound_lit(T, init(Is))), E).
ck_ml_named([], _, _, [], []).
ck_ml_named([item(Ds, V)|Is0], Ms, All, [item([field(F)], V1)|Is], Fs) :- nonvar(V), V \= init(_), ( Ds = [field(F)] -> append(_, [member(MT, F, _)|Ms1], All) ; Ds == [], Ms = [member(MT, F, _)|Ms1] ), !,
    ( \+ ck_null(V), ck_is_pointer_type(MT) -> V1 = cast(ptr([], base([], [void])), int(0)), Fs = [F-V|Fs1] ; V1 = V, Fs = Fs1 ), ck_ml_named(Is0, Ms1, All, Is, Fs1).
ck_ml_chain([], _, E, E).
ck_ml_chain([F-V|Fs], S, E0, E) :- ck_ml_chain(Fs, S, comma(E0, assign('=', arrow(id(S), F), V)), E).
ck_ml_all([], []).
ck_ml_all([A|As], [B|Bs]) :- ck_ml(A, B), ck_ml_all(As, Bs).
ck_member_lit(stmt_expr(block([declaration(_, _, _, [var(N, T, none)]), expr(_, E), expr(_, id(M))])), compound_lit(T, init([]))) :- M == N, atom(N), ( E = comma(call(id(memset), _), C) -> true ; C = E ), C = call(id(_), [addr(id(N1))]), N1 == N, !.   % `t_ = {};': made by its constructor of nothing else
ck_member_lit(stmt_expr(block(Is)), compound_lit(T, init(Items))) :- is_list(Is), append([declaration(_, _, _, [var(N, T, none)])|As0], [expr(_, id(M))], Is), M == N, atom(N), ( As0 = [expr(_, call(id(memset), [addr(id(N2)), int(0), _]))|As], N2 == N -> true ; As = As0 ), As \== [],   % its other members zeroed first
    findall(item(Ds, V), ( member(I, As), nonvar(I), I = expr(_, assign('=', Pl, V)), ck_ml_path(Pl, N, [], Ds) ), Items), length(As, K), length(Items, K), \+ ck_mentions(Items, N).
ck_ml_path(Pl, N, Ds0, Ds) :- nonvar(Pl), Pl = member(X, F), nonvar(X), ( X == id(N) -> Ds = [field(F)|Ds0] ; ck_ml_path(X, N, [field(F)|Ds0], Ds) ).   % a member's own member, `Node{6, {}}' over a member with a default member initializer (1.6.218)
ck_units([]).
ck_units([unit(Is)|Us]) :- ck_items(Is), ck_units(Us).
ck_trace(T) :- ( nb_current('$cpp_trace', yes) -> print(T), nl ; true ).
ck_items([]).
ck_items([function(L, Sto, Ret, Name, Params, _, Body)|Is]) :- !,
    ( ccl_ctext_fn(Name, Sto) -> nb_setval('$ck_ctext', yes) ; nb_setval('$ck_ctext', no) ),   % a function of a type macro's C text (1.6.137, ck_place_over/2)
    ( ck_library_fn(Name) -> true ; ck_trusted_fn(Name) -> true ; ck_fn_checked(L, Ret, Name, Params, Body) -> true ; ck_trace(check_failed(Name)), fail ),   % a library header's function: C++'s rules, not these (ccl_cpp); inside `\+ \+', so a function's walk is reclaimed; one that merely FAILS says its name under the trace (0.108)
    ck_items(Is).
ck_items([declaration(L, _, _, Vs)|Is]) :- is_list(Vs), member(var(_, T, _), Vs), ck_release_type0(T, _), !,   % a global owner's release names a function of the unit (1.6.138, ck_release_known/3)
    nb_setval('$ck_fn', file), nb_setval('$ck_line', L), forall(member(var(N, T1, _), Vs), ck_release_known(T1, N, var(N, none))), ck_items(Is).
ck_items([I|Is]) :- ck_item_container(I, Js), !, ck_items(Js), ck_items(Is).
ck_items([_|Is]) :- ck_items(Is).
%% A NAMESPACE AND AN `extern "C"' BLOCK HOLD ITEMS OF THE UNIT (1.6.16): the desugaring keeps both in its output, and the
%% table's noter (ccl_collect_item/9) and the lowering (ir_item/1) open them; the check took the units' top level alone, so
%% a function of a namespace -- a free one, its class's members, an anonymous namespace's -- or of an `extern "C"' block was
%% never walked, nor known to the passes before the walk (a static result, a static array's writes, a flow): `namespace ns
%% { void f(int x) { int *p = new int(x); *p = 1; } }' was compiled, its leak unrefused
ck_item_container(namespace(_, _, Js), Js).
ck_item_container(extern_c(_, Js), Js).
%% each item of the units, a container's at any depth
ck_unit_item(Units, I) :- member(unit(Is), Units), ck_item_in(Is, I).
ck_item_in(Is, I) :- member(I0, Is), ( ck_item_container(I0, Js) -> ck_item_in(Js, I) ; I = I0 ).
%% AN ARRAY OF A NEGATIVE SIZE (1.6.76; C17 6.7.6.2/1, [dcl.array]/1) at any depth of a declarator -- `int (*p)[-4]'
%% too -- is clang's `'a' declared as an array with a negative size', the first by its line: a file's and a block's
%% object, a typedef, a parameter, a record's member at its record's line; a library's function's body is not walked
%% ... IN THE PROGRAM'S OWN HEADERS TOO, IN THE TEXT'S ORDER AND AT THE HEADER'S LINE (1.6.196): the fault of a header's typedef or
%% prototype had no word, and a definition's was said at its line of the includer. The items are the file's with each own header's
%% where its #include stands (ir_ut_own_item/4); a header's definition that stands before the units for the lowering
%% (ir_header_defs/2) is met there, and is passed over here
ck_neg_arrays(Units) :- findall(X, ck_text_item(Units, X), Xs), findall(P-Ps, ( member(t(P, I), Xs), findall(Ln-W, ck_decl_fault(I, Ln, W), Ps0), Ps0 \== [], keysort(Ps0, Ps) ), PPs), PPs \== [], !,
    forall(member(P-Ps, PPs), ( nb_setval('$ir_fail_file', P), nb_setval('$ck_fn', file), ck_faults(ck_decl_fail, Ps, file) )), nb_setval('$ir_fail_file', none).   % each fault, where the build goes on (ck_faults/3)
ck_neg_arrays(_).
ck_text_item(Units, t(P, I)) :- ir_ut_own_item(Units, none, P, I0), ck_item_in([I0], I), \+ ( P == none, ck_item_name(I, N), catch('$ir_hfile'(N, _), _, fail) ).
ck_item_name(function(_, _, _, N, _, _, _), N) :- atom(N).
ck_item_name(declaration(_, _, _, [var(N, _, _)|_]), N) :- atom(N).
ck_neg_array(function(Ln, _, _, Name, Ps, _, Body), L, N) :- !, \+ ck_library_fn(Name), ( member(param(T, N), Ps), atom(N), ck_neg_bound(T), L = Ln ; ck_sub_term(D, Body), compound(D), ck_neg_array(D, L, N) ).
ck_neg_array(declaration(Ln, _, Ty, Vs), Ln, N) :- ( member(var(N, T, _), Vs), atom(N), ck_neg_bound(T), \+ ( sub_atom(N, _, 1, A, '.'), sub_atom(N, _, A, 0, N1), ck_neg_read(N1) ) ; ck_neg_member(Ty, N) ).
ck_neg_array(typedef(Ln, Vs), Ln, N) :- member(var(N0, T, _), Vs), atom(N0), ck_neg_bound(T), ( ck_blktd_name(N0, N) -> true ; N = N0 ).   % (a C++ block's typedef by the name that the block wrote, 1.6.214)
ck_neg_array(declare(Ln, Ty), Ln, N) :- ck_neg_member(Ty, N).
ck_neg_member(Ty, N) :- ck_sub_term(R, Ty), compound(R), ( R = struct(_, Ms) ; R = union(_, Ms) ), is_list(Ms), member(member(T, N, _), Ms), atom(N), ck_neg_bound(T), \+ ck_neg_read(N).
ck_neg_read(N) :- ir_rc_on, atomic_list_concat(['''', N, ''' declared as an array with a negative size'], M), nb_getval('$ir_pend', Es), member(pe(_, _, _, _, error(R, _), _), Es), compound(R), arg(1, R, M0), M0 == M, !.   % the reader said it at the member's line (1.6.214, ccl_mf_fault/4)
%% ... AN ARRAY OF FUNCTIONS AND A FUNCTION THAT RETURNS AN ARRAY (1.6.77; C17 6.7.6.2/1, 6.7.6.3/1, [dcl.array]/1,
%% [dcl.fct]/11): `'f' declared as array of functions of type 'int (void)'' and `function cannot return array type
%% 'int[2]'', a declaration's, a typedef's and a function definition's, by the same walk
ck_decl_fault(I, Ln, neg_array(N)) :- ck_neg_array(I, Ln, N).
ck_decl_fault(I, Ln, W) :- ck_fn_fault_item(I, Ln, W).
ck_decl_fault(I, Ln, void_array(E)) :- ck_void_fault_item(I, Ln, E).
ck_decl_fault(declaration(Ln, Sto, _, Vs), Ln, W) :- member(var(N, T, _), Vs), atom(N), ck_vla_kind(T, [], K), \+ ( Sto == extern, ck_static_vla_said(N) ), ck_vla_word(T, K, W).   % each declarator's (1.6.214)
ck_decl_fault(typedef(Ln, Vs), Ln, W) :- once(( member(var(N, T, _), Vs), atom(N), ck_vla_kind(T, [], K) )), ck_vla_word(T, K, W).
ck_decl_fault(function(_, _, _, Name, Ps, _, Body), Ln, W) :- ccl_lang(c), \+ ck_library_fn(Name), ck_const_locals(Body, Cs), ck_sub_term(D, Body), compound(D),
    D = declaration(Ln, Sto, _, Vs), integer(Ln), memberchk(Sto, [static, extern]), member(var(N, T, _), Vs), atom(N), compound(T), T = arr(B, _), ck_vla_bound(B, Cs),
    ( ck_bound_unnamed(B, Ps, Body, N1) -> W = undeclared_use(N1) ; W = vla_storage(Sto) ).   % (a bound that names nothing has the name's error alone, 1.6.209)
ck_decl_fault(function(_, _, _, Name, Ps, _, Body), Ln, vla_storage(Sto)) :- ccl_lang(cpp), \+ ck_library_fn(Name), ck_sub_term(D, Body), compound(D),   % C++'s, over an object that is not const (1.6.214)
    D = declaration(Ln, Sto, _, Vs), integer(Ln), memberchk(Sto, [static, extern]), member(var(N, T, _), Vs), atom(N), compound(T), T = arr(B, _), ck_cpp_varying(B, Ps, Body).
ck_decl_fault(function(_, _, _, Name, _, _, Body), Ln, unsized_local(N)) :- \+ ck_library_fn(Name), ck_sub_term(D, Body), compound(D), D = declaration(Ln, Sto, _, Vs), integer(Ln), \+ memberchk(Sto, [extern, typedef]),
    member(var(N, T0, _), Vs), atom(N), compound(T0), ccl_open_array(T0, sized, T), T = arr(B, _), B == none.   % (a typedef's array too, 1.6.214) one with an initializer has its items' bound here already (1.6.131)
%% ... A FLOATING VALUE FOR A POINTER (1.6.191; C17 6.5.16.1/1, 6.7.9/11): C's `char *p = 0.5;' at file scope and in a block is clang's
%% `initializing 'char *' with an expression of incompatible type 'double'' at its line; the file's made an IR that LLVM refused,
%% `floating point constant invalid for type', and the block's was the safe part's `plain pointer not consumed'
ck_decl_fault(declaration(Ln, _, _, Vs), Ln, float_ptr(A, B)) :- ccl_lang(c), ck_float_ptr(Vs, A, B).
ck_decl_fault(function(_, _, _, Name, _, _, Body), Ln, float_ptr(A, B)) :- ccl_lang(c), \+ ck_library_fn(Name), ck_sub_term(D, Body), compound(D), D = declaration(Ln, _, _, Vs), integer(Ln),
    findall(var(N, T, I), ( member(var(N, T, I), Vs), ck_no_names(I) ), Vs1), ck_float_ptr(Vs1, A, B).   % a block's initializer of no name alone: this walk runs outside the function's scope, where a name is the global's (1.6.191)
ck_cpp_varying(id(N), Ps, Body) :- atom(N), \+ catch(ccl_enum_value(N, _), _, fail), once(( member(param(T, N), Ps) ; ck_sub_term(V, Body), compound(V), V = var(N, T, _) ; catch(ccl_gdeclared(N, T), _, fail) )), catch(ccl_resolve_type(T, R), _, fail), ( R = ref(_, R1) -> true ; R1 = R ), R1 = base(Q, _), \+ memberchk(const, Q), \+ memberchk(constexpr, Q).
ck_cpp_varying(bin(Op, A, B), Ps, Body) :- memberchk(Op, ['+', '-', '*', '/']), ( ck_cpp_varying(A, Ps, Body) -> true ; ck_cpp_varying(B, Ps, Body) ).
ck_no_names(E) :- \+ ( ck_sub_term(X, E), compound(X), X = id(_) ).
ck_float_ptr(Vs, A, B) :- member(var(N, T, I), Vs), atom(N), I \== none, \+ is_list(I), catch(ccl_resolve_type(T, ptr(_, _)), _, fail),
    catch(ccl_type_of(I, IT), _, fail), IT \== unknown, catch(ccl_is_float(IT), _, fail), !, ir_type_aka(IT, A), ir_type_aka(T, B).
ck_fn_fault_item(function(Ln, _, Ret, Name, _, _, Body), L, W) :- !, \+ ck_library_fn(Name), ( ck_ret_array(Ret, W), L = Ln ; ck_sub_term(D, Body), compound(D), ck_fn_fault_item(D, L, W) ).
ck_fn_fault_item(declaration(Ln, _, _, Vs), Ln, W) :- member(var(N, T, _), Vs), atom(N), ck_fn_fault_type(N, T, W).
ck_fn_fault_item(typedef(Ln, Vs), Ln, W) :- member(var(N, T, _), Vs), atom(N), ck_fn_fault_type(N, T, W).
ck_fn_fault_type(N, arr(_, E), W) :- !, ( compound(E), catch(ccl_resolve_type(E, fn(_, _, _)), _, fail) -> ( ir_unqual(E, U) -> true ; U = E ), catch(ir_type_aka(U, A), _, fail), atom(A), W = fn_array(N, A) ; ck_fn_fault_type(N, E, W) ).   % ... through a typedef of the function's type too (1.6.214)
ck_fn_fault_type(N, ptr(_, X), W) :- !, ck_fn_fault_type(N, X, W).
ck_fn_fault_type(_, fn(R, _, _), W) :- ck_ret_array(R, W).
ck_ret_array(R, fn_ret_fn(A)) :- compound(R), catch(ccl_resolve_type(R, fn(_, _, _)), _, fail), !, catch(ir_type_aka(R, A), _, fail), atom(A).   % a function that returns a function (1.6.196)
ck_ret_array(R, fn_ret_array(A)) :- compound(R), catch(ccl_resolve_type(R, arr(_, _)), _, fail), catch(ir_type_text(R, A), _, fail), atom(A).
ck_decl_fail(neg_array(N)) :- ck_fail(neg_array, N, N).
ck_decl_fail(fn_array(N, A)) :- ck_fail(fn_array(A), N, N).
ck_decl_fail(fn_ret_array(A)) :- ck_fail(fn_ret_array, A, A).
ck_decl_fail(fn_ret_fn(A)) :- ck_fail(fn_ret_fn, A, A).
ck_decl_fail(void_array(E)) :- ( catch(ir_type_aka(E, A), _, fail), atom(A) -> true ; A = void ), ck_fail(void_array, A, A).
ck_decl_fail(unsized_local(N)) :- ck_fail(unsized_local, N, N).
ck_decl_fail(vla_file(K)) :- ck_fail(vla_file(K), K, K).
ck_decl_fail(vla_storage(Sto)) :- ck_fail(vla_storage(Sto), Sto, Sto).
ck_decl_fail(undeclared_use(N)) :- nb_getval('$ck_fn', F), nb_getval('$ck_line', L), E = error(not_lowered(undeclared_use(N)), where(F, line(L))), nb_getval('$ir_fail_file', P), ( ir_rc_on, nb_getval('$ir_pend', Es), ir_rc_ut_read(E, P, Es) -> true ; throw(E) ).   % (none that the read said there)
ck_decl_fail(float_ptr(A, B)) :- nb_getval('$ck_fn', F), nb_getval('$ck_line', L), throw(error(not_lowered(site_conversion(initializing, A, B, none)), where(F, line(L)))).
%% AN ARRAY OF NO CONSTANT BOUND WHERE C TAKES NONE (1.6.90; C17 6.7.6.2/2): a file's object or typedef, `variable length array
%% declaration not allowed at file scope' (K = vla), a pointer to one or another type that one modifies, `variably modified type
%% declaration not allowed at file scope' (K = vm); a block's static or extern one, by its storage. A bound is no constant where
%% it does not fold and it reads the run time: a name of no constant -- not an enumerator, nor a const local of the function
%% (Cs), which clang folds as GCC does, nor a const floating object of the file's (fconst, 1.6.90 after its chain), which clang folds as
%% GNU's extension -- or a call, outside sizeof and alignof (ck_vla_bound/2). Each was taken
%% ... a bound that names nothing has the name's error alone (1.6.214)
ck_vla_word(T, K, W) :- ( ccl_lang(cpp), ck_sub_term(X, T), compound(X), X = arr(B, _), compound(B), ck_bound_unnamed(B, [], none, N) -> W = undeclared_use(N) ; W = vla_file(K) ).
%% ... none of a class's static member that the desugaring declares at its class's line, where the class gives no bound or the read has refused it (1.6.214): `int S::a[n];' after
%% `struct S { static int a[]; };', whose definition completes the declaration's type, had the error at both lines, clang++'s at the definition's alone
ck_static_vla_said(N) :- ccl_lang(cpp), '$cpp_clsl'(C, cls(_, _, Ss, _, _)), atom(C), member(SN-T0, Ss), atom(SN), catch(cpp_static_member(C, SN, N1), _, fail), N1 == N, !,
    ( T0 = arr(none, _) -> true ; nb_current('$ccl_soft', Es), member(error(refusal(M, _), _), Es), M == 'variable length array declaration not allowed at file scope' -> true ).
ck_vla_kind(arr(B, _), Cs, vla) :- ck_vla_bound(B, Cs), !.
ck_vla_kind(arr(_, E), Cs, vla) :- ck_vla_kind(E, Cs, vla), !.   % an array of them is one, `int b[3][n];' (1.6.214)
ck_vla_kind(T, Cs, vm) :- compound(T), ( T = ptr(_, X) ; T = arr(_, X) ; T = fn(X, _, _) ), ck_vla_inner(X, Cs), !.
ck_vla_inner(arr(B, E), Cs) :- !, ( ck_vla_bound(B, Cs) -> true ; ck_vla_inner(E, Cs) ).
ck_vla_inner(ptr(_, X), Cs) :- ck_vla_inner(X, Cs).
ck_vla_bound(B, Cs) :- B \== none, compound(B), \+ catch(ccl_const_eval(B, _), _, fail), ck_runtime_term(B, Cs), !.
ck_runtime_term(id(N), Cs) :- !, atom(N), \+ memberchk(N, Cs), \+ ccl_enum_value(N, _), \+ catch(ccl_named_constant(N, _), _, fail), \+ ccl_consts_float(N, _).
ck_runtime_term(call(id(F), As), _) :- atom(F), ( catch(ccl_bit_builtin(F, _), _, fail) ; catch(ccl_bit_builtin2(F, _, _), _, fail) ), catch(ccl_const_eval(call(id(F), As), _), _, fail), !, fail.   % a bit count that folds, as clang folds it, is no run time (1.6.92); a count of zero, undefined, folds not
ck_runtime_term(call(_, _), _) :- !.
ck_runtime_term(bin(Op, _, B), _) :- ccl_lang(c), ccl_div_by_zero(Op, B), !.   % `int a[1 / 0];' (1.6.214)
ck_runtime_term(sizeof_type(T), _) :- !, catch(ccl_c_vla_type(T), _, fail).   % sizeof of a variable length array's type is the run time's (1.6.185, ccl_c_vla_type/1)
ck_runtime_term(X, Cs) :- compound(X), functor(X, F, _), \+ memberchk(F, [sizeof, sizeof_type, alignof, alignof_type, '_Alignof']), X =.. [_|As], member(A, As), ck_runtime_term(A, Cs), !.
ck_const_locals(Body, Cs) :- findall(N, ( ck_sub_term(D, Body), compound(D), D = declaration(_, _, base(Q, _), Vs), is_list(Q), memberchk(const, Q), member(var(N, _, _), Vs), atom(N) ), Cs).
%% AN ARRAY OF VOID AND A BLOCK'S ARRAY OF NO SIZE (1.6.86; C17 6.7.6.2/1, 6.7/7, [dcl.array]/1, [dcl.init]/12): `void a[3];', a
%% typedef's, a parameter's, a record member's and a pointer to one, clang's `array has incomplete element type 'void'' -- the
%% lowering's alloca of `[3 x void]' met LLVM's parser --, and a block's `int z[];' with no initializer, `definition of variable
%% with array type needs an explicit size or an initializer' -- `not lowered yet: expr(none)'; a file's `int z[];' is a
%% tentative definition, which clang takes
ck_void_fault_item(function(Ln, _, _, Name, Ps, _, Body), L, E) :- !, \+ ck_library_fn(Name), ( member(P, Ps), ( P = param(T, _) ; P = param(T, _, _) ), ck_void_arr(T, E), \+ catch(ccl_resolve_type(E, arr(none, _)), _, fail), L = Ln ; ck_sub_term(D, Body), compound(D), D \= function(_, _, _, _, _, _, _), ck_void_fault_item(D, L, E) ).   % each of the body's (1.6.214)
ck_void_fault_item(declaration(Ln, _, Ty, Vs), Ln, E) :- ( once(( member(var(_, T, _), Vs), ck_void_arr(T, E) )) ; once(( ck_sub_term(R, Ty), compound(R), ( R = struct(_, Ms) ; R = union(_, Ms) ), is_list(Ms), member(member(T, _, _), Ms), ck_void_arr(T, E) )) ).
ck_void_fault_item(typedef(Ln, Vs), Ln, E) :- member(var(_, T, _), Vs), ck_void_arr(T, E), !.
ck_void_fault_item(declare(Ln, Ty), Ln, E) :- ck_sub_term(R, Ty), compound(R), ( R = struct(_, Ms) ; R = union(_, Ms) ), is_list(Ms), member(member(T, _, _), Ms), ck_void_arr(T, E), !.
ck_void_arr(arr(_, E), V) :- !, ( catch(ccl_resolve_type(E, base(_, [void])), _, fail) -> V = E ; catch(ccl_resolve_type(E, arr(none, _)), _, fail) -> V = E ; ck_void_arr(E, V) ).   % the element's type as written, `'V' (aka 'void')'
ck_void_arr(ptr(_, X), V) :- ck_void_arr(X, V).
ck_neg_bound(arr(B, E)) :- !, ( catch(ccl_const_eval(B, V), _, fail), integer(V), V < 0 -> true ; ck_neg_bound(E) ).   % the declarator's own types, no record's members
ck_neg_bound(ptr(_, X)) :- ck_neg_bound(X).
%% THE PROGRAM'S OWN GLOBAL OBJECTS (1.6.31, for ck_global_slot/1): the names that a file-scope declaration of the units
%% defines, with no `extern' -- a C library's `stdin' and `optarg' are no part of them
ck_program_globals(Units) :- findall(N, ( ck_unit_item(Units, declaration(_, Sto, _, Vs)), Sto \== extern, member(var(N, _, _), Vs), atom(N) ), Ns0), sort(Ns0, Ns), nb_setval('$ck_own_globals', Ns).
%% a library's function, its code not the program's: C++'s (cpp_library_function/1), and in C one that a library's header
%% defines and the unit uses, lowered with it (ir_header_defs/2, '$ir_hlib'/1; 0.212)
ck_library_fn(Name) :- ( ccl_lang(cpp) -> ( cpp_library_function(Name) -> true ; nb_current('$ck_sys_fns', [_|_]), catch('$ir_hlib'(Name), _, fail) ) ; catch('$ir_hlib'(Name), _, fail) ).
%% A SYSTEM DIRECTORY'S HEADER IS NO PROGRAM'S OWN (1.6.196; ccl_sys_place/2): the functions of a header that -isystem, -iframework, a root
%% or a header's own mark gives are a third party's, as a library header's are, and the safe part does not walk them: `static inline
%% int leak(int n) { int *p = malloc(4); ... }' in a header of -isystem was `plain pointer not consumed', and the program's file that
%% includes it did not build. In C++ each is found by its line, which names its file; in C the lowering notes them as it takes them
ck_sys_fns(Units) :- ccl_lang(cpp), ( ccl_sys_dirs([_|_]) -> true ; nb_current('$pp_syssegs', [_|_]) -> true ; nb_current('$ccl_sysprefix', [_|_]) ), !, catch(retractall('$ir_hlib'(_)), _, true),
    findall(N, ( ck_unit_item(Units, function(L, _, _, N, _, _, B)), atom(N), B \== none, ccl_line_plain(L, P, HL), ccl_sys_place(P, HL) ), Ns0), sort(Ns0, Ns), forall(member(N, Ns), assertz('$ir_hlib'(N))), nb_setval('$ck_sys_fns', Ns).
ck_sys_fns(_) :- nb_setval('$ck_sys_fns', []).
%% A FUNCTION OF AN INSTANCE WHOSE ELEMENTS OWN (1.6.141; the owner's decision of 2026-12-14, CCLLIB.md's decision 2): the
%% type macro's C text is trusted for its elements, and the check does not walk it -- its store of an element into the
%% buffer is a move, its read of one by value a move out, its drop drops each element (ccllib_element/3 marks the
%% instance trusted(N)). The program's calls of it are checked by its signature, as every call is
ck_trusted_fn(Name) :- ccl_lang(cpp), ck_implicit_assign_fn(Name), !.   % ... and a class's implicit assignment (1.6.196), whose body the program did not write: it copies what a struct's assignment copies, `a borrow stored where it cannot be followed: '$src'' over a class with a plain pointer
ck_trusted_fn(Name) :- ccl_lang(cpp), ck_implicit_copy_fn(Name), !.   % ... its implicit copy and move constructors too: `struct P { const char *n; std::string s; }; P b = a;' (1.6.196); the new object holds what its source holds (ck_flow_store/4)
ck_trusted_fn(Name) :- atom(Name), nb_current('$ccl_instances', Is), member(trusted(N), Is), atom_concat(N, '_', P), sub_atom(Name, 0, _, _, P), !.
ck_implicit_assign_fn(N) :- atom(N), catch('$cpp_implicit_assign'(_, _, N), _, fail), !.
ck_implicit_copy_fn(N) :- atom(N), catch('$cpp_implicit_copy'(_, _, N), _, fail), !.

%% ---- state: frames of Key-State, innermost first; with each frame its defers ----------
ck_function(L, Ret, Name, Params0, Body0) :-
    nb_setval('$ck_live_return', no), nb_setval('$ck_ehc', []), nb_setval('$ck_temps_lent', []),           % a return that a path reaches, for C's warning of a body's end (1.6.105)
    ck_lib_calls(Body0, Body00), ck_sj_tagged(Body00, Body),              % C: a library builtin is its function (1.6.47), below
    ck_ref_params(Params0, Params),                                      % C++: a reference parameter is a borrow, as a pointer is
    ( ccl_nm_get('$ck_arr_of', Name, ANs) -> true ; ANs = [] ), nb_setval('$ck_arr_now', ANs), nb_setval('$ck_hs_any', no), nb_setval('$ck_ra_any', no), nb_setval('$ck_gv_uses', []),
    ck_edges_open, nb_setval('$ck_fn', Name), nb_setval('$ck_reallocs', []), nb_setval('$ck_local_slots', []), ( ck_aslots_of(Name, _, SAl) -> nb_setval('$ck_aslot_al', SAl) ; nb_setval('$ck_aslot_al', []) ), nb_setval('$ck_static_copies', []), nb_setval('$ck_ret', Ret), nb_setval('$ck_line', L), nb_setval('$ck_loops', []), nb_setval('$ck_trys', []), nb_setval('$ck_ties', []), nb_setval('$ck_statics', []), nb_setval('$ck_arrays', []),
    nb_setval('$ck_arrlocals', []), nb_setval('$ck_ref_binds', []), nb_setval('$ck_holders', []), nb_setval('$ck_tops', []), nb_setval('$ck_cont', []), nb_setval('$ck_unread', none), nb_setval('$ck_el_any', no), nb_setval('$ck_junk_any', no), nb_setval('$ck_fl2_held', no), nb_setval('$ck_el_seen', []), ck_note_arrparams(Params),
    ck_note_whole(Body0),                                                % the locals that hold another's value as it is (1.6.126)
    nb_setval('$ck_body0', Body0), ck_note_out_results(Body0),                                          % the locals that took an allocating call's result (1.6.128)
    ck_form_errors(Name, L, Params0, Body0),                              % a name declared twice, a jump with no loop (1.6.76)
    ccl_scope_push, ccl_declare_params(Params),
    ck_param_names(Params, Names), nb_setval('$ck_params', Names),
    ( ccl_nm_get('$ck_unions_of', Name, UNs) -> true ; UNs = [] ), nb_setval('$ck_unions', UNs), nb_setval('$ck_un_busy', none),   % the unions that are followed (1.6.214)
    ck_note_targets(Body0, Params),                                               % the structs with own fields that a local pointer may name (1.6.214)
    ck_note_place_aliases(Body0, Names),                                  % the local pointers that name one slot for good (1.6.155)
    (   ccl_tie_of(Ret, RY)
    ->  (   memberchk(RY, Names) -> RT = RY
        ;   ck_body_static_slot(Body, RY) -> RT = RY                      % a static local own pointer of the function's: its slot's key (1.6.126)
        ;   ck_body_static(Body, RY) -> RT = static(RY)                   % a static local of the function's, or a global: storage nothing ends
        ;   ck_is_global(RY), nb_current('$ck_static_arrays', SKs), memberchk(RY, SKs) -> RT = RY   % an own array of static storage: its key (0.307)
        ;   ck_is_global(RY) -> RT = static(RY)
        ;   ck_fail(tie_unknown, RY, result(Name)) ),
        nb_setval('$ck_ret_tie', RT)
    ;   nb_setval('$ck_ret_tie', none) ),
    ck_borrowed_fields(Params, Borrowed), nb_setval('$ck_borrowed', Borrowed), nb_setval('$ck_replaced', []),
    ck_dying_fields(Params, Dying), nb_setval('$ck_dying_fields', Dying),
    ck_param_owners(Params, OwnersE), ck_entry_unset(Name, OwnersE, Owners),   % ... those that an initializer finds without a value (1.6.214)
    ( nb_current('$ck_releasers', Rls) -> findall(RP, member(Name-_-RP, Rls), RPs) ; RPs = [] ), nb_setval('$ck_released', RPs), nb_setval('$ck_released_ends', []),   % the parameters whose pointee the body frees (1.6.126)
    findall(RK-RS, ( member(RP, RPs), atom_concat('*', RP, RK), ( ck_out_alloc_param(Name, RP), \+ ( memberchk(Name-IOi-RP, Rls), nb_current('$ck_out_inout', IOs), memberchk(Name-IOi, IOs) ) -> RS = null ; RS = live ) ), ROs0),
    findall(RI-none, ( member(RP, RPs), nb_current('$ck_out_inout', IOs1), memberchk(Name-IOj-RP, Rls), memberchk(Name-IOj, IOs1), atom_concat('$io:', RP, RI) ), RIs), append(ROs0, RIs, ROs),   % what an in-out parameter held at the entry is there yet (1.6.214, ck_io_stored/3)   % an allocator's `*out' holds nothing at the entry (1.6.128)
    ck_param_selves(Names, Selves), ( ck_own_dealloc(Name, DP), selectchk(DP-_, Owners, OwnersD) -> append([DP-loose|OwnersD], Selves, Owners00) ; append(Owners, Selves, Owners00) ), append(Owners00, ROs, Owners0), ck_static_array_frame(Names, SAs), append(Owners0, SAs, Owners1a), ( nb_current('$ck_sj_on', yes) -> ck_async_start(Name, SjL), Owners1b = ['$sj'-sj(SjL, [])|Owners1a], ck_sj_note_ptrs(Body0) ; Owners1b = Owners1a ),
    ( nb_current('$ck_frame_slots', FSl), FSl \== [] -> findall(FG-none, ( member(FG, FSl), \+ memberchk(FG, Names) ), FGs), append(FGs, Owners1b, Owners1c) ; Owners1c = Owners1b ), ck_res_frame(Names, Owners1c, Owners1),   % the slots that a block's frame is linked in (1.6.214, ck_frame_slots/1)
    ck_param_ties(Params, [], st([fr(Owners1, [])]), St0),
    ck_param_dtors(Params, Body, Body1),
    ( ck_declared_noreturn(Name, Ret) -> NR = yes, ck_noreturn_no_return(Name, Body1) ; NR = no ),
    ck_walk_body(Body1, St0, St1),
    (   St1 == dead -> ck_return_type_inferred(Name, Ret, L, Body1)
    ;   NR == yes -> ck_body_end_line(L, Body1, EL), nb_setval('$ck_line', EL), ck_display_name(Name, DN), ck_fail(noreturn_returns, DN, function_end(L))
    ;   ( ck_cl_covers(Body1, Params) -> true ; catch(ir_cfg_ends(Body1), _, fail) -> true ; catch(ck_cl_pruned_ends(Body1, Params), _, fail) -> true ; ck_return_type_warn(Name, Ret, L) ), nb_setval('$ck_ret_class', other), nb_setval('$ck_ret_fields', other), ck_released_out(St1, St1r), St1r = st([fr(Os, _)]), ck_leave_end(Os), ck_complete_owners(Os, function_end), ck_complete_ties(Os, function_end), ck_leaks_all(St1r, function_end) ),
    ck_released_done(Name),
    ccl_scope_pop.
%% C'S NON-VOID FUNCTION WHOSE END A PATH REACHES (1.6.105; C17 6.9.1/12, undefined where the caller uses the value; clang's CFG
%% walk): `non-void function does not return a value [-Wreturn-type]' where no path returns, `... in all control paths' where
%% one does -- `main' none, its end returning 0 -- said at the body's closing brace, which the driver finds from the function's
%% line in its file (dr_close_line/3); it built with no word
ck_return_type_warn(Name, Ret, L) :- \+ ( Ret = base(RQ, _), is_list(RQ), memberchk(noresult, RQ) ), \+ ( Name == main, ccl_main_int(Ret, _) ), \+ ck_library_fn(Name), \+ ck_naked_fn(Name, Ret), \+ catch(ccl_resolve_type(Ret, base(_, [void])), _, fail), !,
    ( nb_current('$ck_live_return', yes) -> K = some ; K = none ),
    ( nb_current('$ck_return_warns', Ws) -> true ; Ws = [] ), nb_setval('$ck_return_warns', [Name-w(return_type(K, Name, L), none, L)|Ws]).   % said at the function's end of the lowering's words (ir_warn_order/2)
ck_return_type_warn(_, _, _).
ck_place_returned(E) :- ck_held_place(E), !,
    catch(ccl_type_of(E, T0), _, fail), T0 \== unknown, ccl_unref(T0, T), catch(ccl_resolve_type(T, base(_, [struct(_, _)])), _, fail), catch(cpp_holds_owners(T), _, fail).
%% ... one that stands in the object itself, a member of it or an element of an array member, or in what a pointer's name points to
ck_held_place(id(N)) :- !, atom(N), \+ ck_is_ref(N).
ck_held_place(member(X, _)) :- !, ( X = id(N) -> atom(N) ; ck_held_place(X) ).
ck_held_place(arrow(id(N), _)) :- !, atom(N).
ck_held_place(index(X, _)) :- ck_held_place(X), catch(ccl_type_of(X, T), _, fail), catch(ccl_resolve_type(T, arr(_, _)), _, fail).
ck_naked_fn(N, Ret) :- ( ccl_gattr_of(Ret, naked(_)) -> true ; catch(ccl_tab_all('$ccl_gscope', N, Ts), _, fail), member(T, Ts), nonvar(T), ccl_gattr_of(T, naked(_)) ), !.   % GCC's naked: its asm returns (1.6.196)
%% ... AND WHERE THE SAFE PART'S PATH ENDS AT A CALL OF A FUNCTION WHOSE BODY RETURNS NEVER (1.6.105, '$ck_noreturn_fns'): clang knows
%% no such function but a declared one, walks on to the body's end and warns. The end is clang's where the body ends by such a
%% call by the safe part's rules and not by clang's (ck_cl_ends/1: a return, a call that does not return -- a declared one alone
%% for clang --, an `if' whose two branches end so, a loop that never ends, a block one of whose statements ends so, a switch
%% with a `default' and no break out of it whose last statement ends so), and no label is in the body.
%% `static int first(int x) { ... die(9); }' built with no word
ck_return_type_inferred(Name, Ret, L, B) :- nb_current('$ck_noreturn_fns', [_|_]), \+ ( ck_sub_term(T, B), compound(T), T = label(_, _, _) ), catch(ck_cl_ends(B), _, fail),
    nb_getval('$ck_noreturn_fns', Fs), nb_setval('$ck_noreturn_fns', []), ( catch(ck_cl_ends(B), _, fail) -> E = yes ; E = no ), nb_setval('$ck_noreturn_fns', Fs), E == no, !,
    ck_return_type_warn(Name, Ret, L).
ck_return_type_inferred(_, _, _, _).
ck_cl_ends(return(_)) :- !.
ck_cl_ends(return(_, _)) :- !.
ck_cl_ends(expr(_, E)) :- !, ck_noreturn_call(E).
ck_cl_ends(block(Is)) :- !, ck_cl_ends_list(Is).
ck_cl_ends(if(_, _, T, E)) :- !, ck_cl_ends(T), ck_cl_ends(E).
ck_cl_ends(case(_, _, S)) :- !, ck_cl_ends(S).
ck_cl_ends(default(_, S)) :- !, ck_cl_ends(S).
ck_cl_ends(switch(_, E, block(Is))) :- !, ( ck_cl_default(Is) -> true ; ck_cl_covered(E, Is) ), ck_cl_scan(Is, no, no).   % no path past the last statement, nor to a break
ck_cl_ends(S) :- ( S = while(_, _, _) ; S = do(_, _, _) ; S = for(_, _, _, _, _) ), ck_unended(S).
ck_cl_ends_list([S|Ss]) :- ( ck_cl_ends(S) -> true ; \+ ck_free_jump(S, break), \+ ck_free_jump(S, continue), ck_cl_ends_list(Ss) ).
%% a switch's statements in their order, whether a path reaches each: a label starts one, a statement that ends stops it, and a
%% break that a path reaches leaves the switch (brk); the end is `no' where no path falls past the last
ck_cl_scan([], L, L).
ck_cl_scan([I|Is], L0, L) :- ck_cl_unlabel(I, S, L0, L1a), ( L1a \== yes, ck_inner_label(S) -> L1 = yes ; L1 = L1a ), ( L1 == yes, ck_cl_brk(S) -> L = brk ; ( L1 == yes, \+ ck_cl_ends(S) -> L2 = yes ; L2 = no ), ck_cl_scan(Is, L2, L) ).
ck_cl_unlabel(case(_, _, S0), S, _, L) :- !, ck_cl_unlabel(S0, S, yes, L).
ck_cl_unlabel(default(_, S0), S, _, L) :- !, ck_cl_unlabel(S0, S, yes, L).
ck_cl_unlabel(S, S, L, L).
ck_cl_brk(break(_)) :- !.
ck_cl_brk(block(Is)) :- !, ck_cl_brk_list(Is).
ck_cl_brk(if(_, _, T, E)) :- !, ( ck_cl_brk(T) -> true ; ck_cl_brk(E) ).
ck_cl_brk(S) :- ck_free_jump(S, break).
ck_cl_brk_list([S|Ss]) :- ( ck_cl_brk(S) -> true ; \+ ck_cl_ends(S), ck_cl_brk_list(Ss) ).
ck_cl_default(default(_, _)) :- !.
ck_cl_default(T) :- compound(T), \+ T = switch(_, _, _), T =.. [_|As], member(A, As), ck_cl_default(A), !.
%% ... or a case for each enumerator of its condition's enumeration, whose default edge clang's CFG leaves out (isAllEnumCasesCovered; 1.6.196):
%% `switch (e) { case A: return 1; case B: return 2; }' over `enum E { A, B }' at a function's end was warned of, `non-void function does not
%% return a value in all control paths'. The words alone ask it: the safe part follows the path, which a value of no enumerator takes
ck_cl_covered(E, Is) :- nb_current('$ck_cl_words', yes), ( nb_current('$ck_cl_types', Ts) -> true ; Ts = [] ), ( E = id(N), atom(N), memberchk(N-T, Ts) -> true ; catch(ccl_type_of(E, T), _, fail) ), T \== unknown, ccl_unref(T, T1), ir_switch_enum(T1, _, Pairs), ck_case_flat(Is, Fl),
    ir_case_all(Fl, Cs, _), Cs \== [], \+ ( member(_-V, Pairs), \+ ( member(c(_, Lo, Hi), Cs), V >= Lo, V =< Hi ) ).
%% the locals' types of a function, by their names, each declared once
ck_cl_covers(B, Ps) :- ck_sub_term(X, B), nonvar(X), X = switch(_, _, _), !, findall(N-T, ( ( member(P, Ps), ( P = param(T, N) ; P = param(T, N, _) ) ; ck_sub_term(V, B), nonvar(V), V = var(N, T, _) ), atom(N) ), NTs0),
    findall(N-T, ( member(N-T, NTs0), \+ ( member(N-T1, NTs0), T1 \== T ) ), NTs), nb_setval('$ck_cl_types', NTs), nb_setval('$ck_cl_words', yes), ( catch(ck_cl_ends(B), _, fail) -> R = yes ; R = no ), nb_setval('$ck_cl_words', no), nb_setval('$ck_cl_types', []), R == yes.
%% ... NOR AN END THAT A CONSTANT CONDITION CUTS OFF (1.6.236; clang's CFG leaves out the edge that a constant never takes): `if (1) return a;', and `const int one = 1; while (one)
%% { ... }' at a function's end, whose const integer object is its value in its block, were `non-void function does not return a value'. The body is asked again with
%% each such branch gone and each such name its value; a branch that holds a label stays
ck_cl_pruned_ends(B, Ps) :- ck_cl_prune(B, [], B1), B1 \== B, ( ck_cl_covers(B1, Ps) -> true ; ir_cfg_ends(B1) -> true ; ir_clang_rules(ck_cl_ends(B1)) -> true ; \+ ( ck_sub_term(X, B1), nonvar(X), ( X = return(_) ; X = return(_, _) ; X = expr(_, E), catch(ck_noreturn_call(E), _, fail) ) ), nb_setval('$ck_live_return', no), fail ).   % the word of no path, where the branch that returned is gone
ck_cl_prune(block(Is), Env, block(Js)) :- is_list(Is), !, ck_cl_prune_list(Is, Env, Js).
ck_cl_prune(if(L, C, T, E), Env, S) :- !, ck_cl_named(C, Env, C1), ck_cl_prune(T, Env, T1), ( E == none -> E1 = none ; ck_cl_prune(E, Env, E1) ),
    (   ck_cl_const(C1, V), ( V =\= 0 -> Out = E, S0 = T1 ; Out = T, ( E1 == none -> S0 = block([]) ; S0 = E1 ) ) -> S = S0 ; S = if(L, C1, T1, E1) ).
ck_cl_prune(while(L, C, B), Env, while(L, C1, B1)) :- !, ck_cl_valued(C, Env, C1), ck_cl_prune(B, Env, B1).
ck_cl_prune(do(L, B, C), Env, do(L, B1, C1)) :- !, ck_cl_valued(C, Env, C1), ck_cl_prune(B, Env, B1).
ck_cl_prune(for(L, I, C, St, B), Env, for(L, I, C1, St, B1)) :- !, ( I = decl(Bs, Vs) -> ck_cl_consts(Bs, Vs, Env, Env1) ; Env1 = Env ), ( C == none -> C1 = none ; ck_cl_valued(C, Env1, C1) ), ck_cl_prune(B, Env1, B1).
ck_cl_prune(switch(L, C, B), Env, S) :- !, ck_cl_named(C, Env, C1), ck_cl_prune(B, Env, B1),
    ( B1 = block(Is), ck_cl_const(C1, V), ck_cl_from(Is, V, Js) -> S = do(L, block(Js), int(0)) ; S = switch(L, C1, B1) ).   % a constant's: the statements from its case on, a break their end
ck_cl_prune(case(L, V, B), Env, case(L, V, B1)) :- !, ck_cl_prune(B, Env, B1).
ck_cl_prune(default(L, B), Env, default(L, B1)) :- !, ck_cl_prune(B, Env, B1).
ck_cl_prune(label(L, N, B), Env, label(L, N, B1)) :- !, ck_cl_prune(B, Env, B1).
ck_cl_prune(S, _, S).
ck_cl_prune_list([], _, []).
ck_cl_prune_list(['$splice'(Ds)|Is], Env, Js) :- is_list(Ds), !, append(Ds, Is, Is1), ck_cl_prune_list(Is1, Env, Js).   % a C++ declaration's declarators
ck_cl_prune_list([I|Is], Env, [J|Js]) :- ( I = declaration(_, _, Bs, Vs) -> J = I, ck_cl_consts(Bs, Vs, Env, Env1) ; ck_cl_prune(I, Env, J), Env1 = Env ), ck_cl_prune_list(Is, Env1, Js).
%% ... the names that a declaration gives, each with its value or with none
ck_cl_consts(_, [], Env, Env).
ck_cl_consts(Bs, [V|Vs], Env0, Env) :- ( V = var(N, T, I), atom(N) -> ( Bs = base(Q, _), memberchk(const, Q), \+ memberchk(volatile, Q), T = base(_, S), I \== none, catch(ccl_is_integer(T), _, fail), ck_cl_named(I, Env0, I1), ck_cl_const(cast(base([], S), I1), X) -> Env1 = [N-cast(base([], S), int(X))|Env0] ; Bs = base(Q, _), memberchk(const, Q), \+ memberchk(volatile, Q), I \== none, catch(ccl_is_float(T), _, fail), ck_cl_named(I, Env0, I1), catch(ccl_const_fp(I1, X), _, fail) -> Env1 = [N-float(X)|Env0] ; Env1 = [N-none|Env0] ) ; Env1 = Env0 ), ck_cl_consts(Bs, Vs, Env1, Env).
ck_cl_const(E, V) :- catch(ccl_const_eval(E, V0), _, fail), integer(V0), !, V = V0.
ck_cl_const(float(X), V) :- ( X =:= 0 -> V = 0 ; V = 1 ).
%% ... the items of a switch's block that a constant's case, or the default, begins, their labels off; none where a label of another statement holds one
ck_cl_from(Is, V, Js) :- \+ ( member(I, Is), ck_cl_bare(I, S), ck_inner_label(S) ), \+ ( member(I, Is), ck_cl_label(I, C, _), C \== default, \+ ck_cl_const(C, _) ),
    ( ck_cl_after(Is, V, Js0) -> true ; ck_cl_after(Is, default, Js0) -> true ; Js0 = [] ), findall(S, ( member(I, Js0), ck_cl_bare(I, S) ), Js).
ck_cl_after([I|Is], V, Js) :- ( ck_cl_label(I, C, _), ( C == default -> V == default ; V \== default, ck_cl_const(C, V) ) -> Js = [I|Is] ; ck_cl_after(Is, V, Js) ).
ck_cl_label(case(_, C, _), C, x).
ck_cl_label(default(_, _), default, x).
ck_cl_label(case(_, _, S), C, X) :- ck_cl_label(S, C, X).
ck_cl_label(default(_, S), C, X) :- ck_cl_label(S, C, X).
ck_cl_bare(case(_, _, S), T) :- !, ck_cl_bare(S, T).
ck_cl_bare(default(_, S), T) :- !, ck_cl_bare(S, T).
ck_cl_bare(S, S).
ck_cl_valued(C, Env, C2) :- ck_cl_named(C, Env, C1), ( C1 \== C, ck_cl_const(C1, V) -> C2 = int(V) ; C2 = C1 ).
ck_cl_named(E, [], E) :- !.
ck_cl_named(id(N), Env, E) :- !, ( memberchk(N-V, Env), V \== none -> E = V ; E = id(N) ).
ck_cl_named(E, _, E) :- ( \+ compound(E) ; E = addr(_) ; E = str(_) ), !.
ck_cl_named(E, Env, E1) :- E =.. [F|As], ck_cl_named_l(As, Env, Bs), E1 =.. [F|Bs].
ck_cl_named_l([], _, []).
ck_cl_named_l([A|As], Env, [B|Bs]) :- ck_cl_named(A, Env, B), ck_cl_named_l(As, Env, Bs).
%% THE FUNCTION'S FORM, BEFORE THE WALK (1.6.76), in clang's words at the first by its line (a stable sort keeps a line's
%% order): a name that one block declares twice, or that the body's own block declares again beside a parameter of the
%% name -- `redefinition of 'a'' (C17 6.7/3, [basic.scope.block]/2; C++'s for-statement's declaration beside its body's
%% own block, cpp_for_redef/3) -- with `extern' and a block's function declaration taken again, as C
%% takes them; two parameters of one name, `redefinition of parameter 'a''; a break outside a loop or a switch, a
%% continue outside a loop (ck_jump_unmet/5), in code that the walk reaches or not. A library's function is not the
%% program's
ck_form_errors(Name, _, _, _) :- ( \+ atom(Name) ; ck_library_fn(Name) ), !.
ck_form_errors(Name, L, Ps, Body) :-
    findall(N, ( member(param(_, N), Ps), atom(N), N \== anon ), PNs),
    findall(E, ( \+ sub_atom(Name, 0, _, _, 'lambda.'), append(_, [N|R], PNs), memberchk(N, R) -> E = L-redef_param(N) ; fail ), E0),
    findall(N-T, ( member(param(T, N), Ps), atom(N), N \== anon ), PTs), ( nb_current('$ir_tdef_fs', Tf), is_list(Tf) -> E1 = [] ; findall(E, ( Body = block(Is) -> ck_redef_items(Is, PTs, E) ; ck_redef_nested(Body, E) ), E1) ),   % the parameters' types too (1.6.85)
    findall(Ln-K, ck_jump_unmet(Body, no, no, K, Ln), E2),
    findall(Ln-multi_default(L2), ck_switch_twice(Body, Ln, L2), E3),
    findall(Ln-label_twice(N, L4), ck_label_twice(Body, Ln, N, L4), E4),
    findall(Ln-extern_init, ( ck_sub_term(D, Body), nonvar(D), D = declaration(Ln, extern, _, Vs), integer(Ln), member(var(_, T, I), Vs), I \== none, \+ ( compound(T), T = fn(_, _, _) ) ), E5),
    findall(Ln-register_addr, ( ccl_lang(c), ck_register_params(Name, L, Ps, Rs6), ck_register_addr(Body, Rs6, Ln) ), E6),
    ck_goto_bypasses(Body, E7),   % a jump into an initialization's or a cleanup's scope (1.6.79)
    ( ir_rc_on -> ck_undeclared_labels(Body, Us8), findall(Ln-undeclared_label(N), ( append(Pre, [Ln-N|_], Us8), \+ memberchk(_-N, Pre) ), E8) ; E8 = [] ),   % each label that the function does not have, where the build goes on (1.6.196)
    findall(Ln-W9, ( ck_linkage_clash(Body, Ln, W9) ; ck_param_extern(PTs, L, Body, Ln, W9) ), E90), sort(E90, E9),
    append([E0, E1, E2, E3, E4, E5, E6, E8, E9], Es), ( Es \== [] ; E7 \== [] ), !, keysort(Es, Ss0), ( ir_rc_on -> append(Ss0, E7, Ss) ; append(Ss0, E7, Es1), keysort(Es1, Ss) ),   % the jumps' after the others, where the body ends
     nb_getval('$ck_fn', Fn), ck_faults(ck_form_fail, Ss, Fn).
ck_form_errors(_, _, _, _).
ck_form_fail(redef(N)) :- ck_redef_said(N), !.
ck_form_fail(redef(N)) :- ck_fail(redefinition, N, N).
ck_form_fail(redef_param(N)) :- ck_fail(redefinition_param, N, N).
ck_form_fail(redef_type(N, _, _)) :- ck_redef_said(N), !.
ck_form_fail(redef_type(N, A, B)) :- nb_getval('$ck_fn', Fn), nb_getval('$ck_line', L), throw(error(not_lowered(redef_type(redefinition, N, A, B)), where(Fn, line(L)))).
ck_form_fail(break) :- ck_fail(break_outside, break, break).
ck_form_fail(continue) :- ck_fail(continue_outside, continue, continue).
ck_form_fail(case) :- ck_fail(case_outside, case, case).
ck_form_fail(default) :- ck_fail(default_outside, default, default).
ck_form_fail(multi_default(L2)) :- nb_setval('$ir_fail_note', default(L2)), ck_fail(multi_default, default, default).
ck_form_fail(label_twice(N, L0)) :- nb_setval('$ir_fail_note', prev_at(definition, here(none, L0))), ck_fail(label_twice, N, N).   % the first's place in the function (1.6.214): the note was at another function's label of the name
ck_form_fail(linkage(K, N, L0)) :- memberchk(K-[New, Old, Kd], [non_extern-['non-extern', extern, declaration], extern-[extern, 'non-extern', definition], static-[static, 'non-static', declaration], non_static-['non-static', static, definition]]), nb_getval('$ck_line', L), ( nb_current('$ccl_src_file', F) -> true ; F = none ),
    atomic_list_concat([New, ' declaration of \'', N, '\' follows ', Old, ' declaration'], M), nb_setval('$ir_fail_note', prev_at(Kd, here(none, L0))), throw(error(refusal(M, here(F, L)), linkage)).
ck_form_fail(linkage_type(N, A, B, L0)) :- nb_getval('$ck_fn', Fn), nb_getval('$ck_line', L), nb_setval('$ir_fail_note', prev_at(declaration, here(none, L0))), throw(error(not_lowered(redef_type(redefinition, N, A, B)), where(Fn, line(L)))).
ck_form_fail(param_extern(N, A, B, L0)) :- nb_getval('$ck_fn', Fn), nb_getval('$ck_line', L), nb_setval('$ir_fail_note', prev_at(definition, here(none, L0))), throw(error(not_lowered(redef_type(redeclaration, N, A, B)), where(Fn, line(L)))).
ck_form_fail(extern_init) :- ck_fail(extern_init, extern, extern).
ck_form_fail(undeclared_label(N)) :- ck_fail(undeclared_label, N, goto(N)).
ck_form_fail(register_addr) :- ck_fail(register_addr, register, register).
ck_form_fail(bypass(K, Ns)) :- nb_getval('$ck_line', L), nb_setval('$ir_fail_note', jumps(Ns)), ck_jump_bypass_fail(K, L).
%% ... one that the read said, a structured binding's name among them (1.6.214, ccl_scd_clash/10)
ck_redef_said(N) :- ( ir_rc_on -> true ; nb_current('$ck_redef_dep', Dep), is_list(Dep) ), ccl_lang(cpp), nb_getval('$ck_line', L), atomic_list_concat(['redefinition of \'', N, '\''], W), nb_getval('$ir_pend', Es), member(pe(_, _, _, _, error(refusal(M, here(_, L)), _), _), Es), atom(M), sub_atom(M, 0, _, _, W), !.
%% A BLOCK'S EXTERN OBJECT AND ANOTHER OF ITS NAME IN THE BLOCK (1.6.196; C17 6.7/3, 6.2.2/6, [basic.link]/8; clang's MergeVarDecl):
%% `extern int q; double q;' is `non-extern declaration of 'q' follows extern declaration', the other order `extern declaration
%% of 'q' follows non-extern declaration', a static one after it `static ... follows non-static', and one of another type that has no
%% initializer before it `redefinition of 'q' with a different type: 'double' vs 'int''. Each built with no word
ck_linkage_clash(Body, Ln, W) :- ck_sub_term(B, Body), nonvar(B), B = block(Is), is_list(Is), memberchk(declaration(_, extern, _, _), Is), append(_, [declaration(L0, S0, _, Vs0)|R], Is), member(var(N, T0, I0), Vs0), atom(N), \+ ( compound(T0), functor(T0, fn, 3) ),
    once(( member(declaration(Ln, S1, _, Vs1), R), member(var(N1, T1, _), Vs1), N1 == N, \+ ( compound(T1), functor(T1, fn, 3) ) )), integer(Ln),
    ( S0 == extern, S1 == static -> K = static ; S0 == extern, S1 \== extern -> K = non_extern ; S0 == static, S1 == extern -> K = non_static ; S0 \== extern, S1 == extern, S0 \== typedef -> K = extern ),
    ( I0 == none, K \== static, K \== non_static, \+ ccl_redef_obj_compat(T0, T1) -> ccl_redef_words(T1, A), ccl_redef_words(T0, B0), W = linkage_type(N, A, B0, L0) ; W = linkage(K, N, L0) ).
%% ... and an extern declaration of a parameter's name in the body's own block, C's (1.6.196; C17 6.2.1/4)
ck_param_extern(PTs, L0, block(Is), Ln, W) :- ccl_lang(c), PTs \== [], member(declaration(Ln, extern, _, Vs), Is), integer(Ln), member(var(N, T, _), Vs), atom(N), \+ ( compound(T), functor(T, fn, 3) ), member(N-T0, PTs), !,
    ( ccl_redef_obj_compat(T0, T) -> W = linkage(extern, N, L0) ; ccl_redef_words(T, A), ccl_redef_words(T0, B), W = param_extern(N, A, B, L0) ).
%% A JUMP INTO THE SCOPE OF A C++ INITIALIZATION OR OF A CLEANUP, BY THE SCOPES (1.6.79; [stmt.dcl]/3, GCC's cleanup; clang's
%% JumpScopeChecker): the walk's own rule (ck_jump_bypass/3) compares the state that falls through to the label with the
%% goto's, and where the code before the label is dead there is none -- `goto in; int a = 4; in:' in C++ built. A goto, and
%% a computed goto for each label whose address the function takes, whose label stands in the scope of such a declaration
%% or defer -- its block encloses the label and it comes first -- where the goto does not, is clang's `cannot jump from this
%% goto statement to its label' or `cannot jump from this indirect goto statement to one of its possible targets' at the
%% goto's line. Each statement is numbered in the order of the text, each block given a number of its own. A SWITCH JUMPS TO
%% EACH OF ITS LABELS, HOWEVER DEEP (1.6.196): a case or a default whose label stands in such a scope where the switch does
%% not is `cannot jump from switch statement to this case label' at the label's line; and a for's initialized declaration, a
%% statement expression and a try block are scopes that no jump enters too
%% CLANG'S ORDER AND ITS NOTES (1.6.214): the jumps from the last to the first, a switch's labels too, a jump each though two stand on one line, and under each what it passes
%% from the inmost scope outwards -- `jump bypasses variable initialization', a trivially made object with a destructor, a cleanup, a try block, a catch block and a
%% statement expression --, bypass(K, Notes) with a note n(L, Kind) each; and an object that its constructor makes, `R c;', is initialized though no initializer is written
ck_goto_bypasses(Body, Es) :- ccl_log_open('$ck_gs'), nb_setval('$ck_gs_open', []), nb_setval('$ck_gs_items', []), nb_setval('$ck_gs_sw', none), nb_setval('$ck_gs_id', 0), nb_setval('$ck_gs_line', 0), ck_gs(Body, []), ck_gs_notes(Ns),
    (   memberchk(decl(_, _)-_, Ns)
    ->  findall(N, ( ck_sub_term(X, Body), nonvar(X), X = label_addr(_, N), atom(N) ), As), findall(d(P, K, W), member(decl(P, W)-K, Ns), Ds),
        findall(j(KG, KL, Ln)-bypass(K, Nts), ( ck_gs_jump(Ns, As, K, PG, KG, PL, KL, Ln), findall(W, ( member(d(PD, KD, W), Ds), ck_gs_in(PD, KD, PL, KL), \+ ck_gs_in(PD, KD, PG, KG) ), Nts), Nts \== [] ), Js0), keysort(Js0, Js1), reverse(Js1, Js), findall(Ln-W, member(j(_, _, Ln)-W, Js), Es0), ck_gs_indirect(Ns, As, Ds, Es1), append(Es0, Es1, Es)
    ;   Es = [] ).
%% a jump of the kind K at the line Ln, from the scopes PG at KG to the label's
ck_gs_jump(Ns, _, goto, PG, KG, PL, KL, Ln) :- member(goto(N, PG, Ln)-KG, Ns), once(member(label(N, PL, _)-KL, Ns)).
ck_gs_jump(Ns, _, switch, PG, KG, PL, KL, Ln) :- member(case(Ln, PL, PG, KG)-KL, Ns).
%% A COMPUTED GOTO'S (1.6.214; clang's VerifyIndirectJumps): one error for each scope that a label whose address is taken stands in and each scope that such gotos stand in, at the first
%% of these gotos, with the first of the labels, `possible target of indirect goto statement', and what it passes. The goto's own place in the text was not asked: a goto after `int acc = 0;'
%% to a label after it was refused, a valid program
ck_gs_indirect(Ns, As, Ds, Es) :- ck_gs_scopes(Ds, Ns, igoto, As, Gs), ( Gs == [] -> Es = [] ; ck_gs_scopes(Ds, Ns, label, As, Ts), findall(Ln-bypass(igoto, [n(Ll, target)|Nts]), ( member(t(ST, Ll), Ts), member(t(SG, Ln), Gs), findall(W, ( member(K-W, ST), \+ memberchk(K-_, SG) ), Nts), Nts \== [] ), Es) ).
%% ... the scopes, each with the line of its first, in the text's order
ck_gs_scopes(Ds, Ns, Kd, As, Ts) :- findall(K-t(S, L), ( member(X-K, Ns), ck_gs_place(Kd, X, As, P, L), findall(KD-W, ( member(d(PD, KD, W), Ds), ck_gs_in(PD, KD, P, K) ), S) ), Xs0), keysort(Xs0, Xs), ck_gs_firsts(Xs, [], Ts).
ck_gs_place(igoto, igoto(P, L), _, P, L).
ck_gs_place(label, label(N, P, L), As, P, L) :- memberchk(N, As).
ck_gs_firsts([], _, []).
ck_gs_firsts([_-t(S, L)|Xs], Seen, Ts) :- ( memberchk(S, Seen) -> Ts = Ts1 ; Ts = [t(S, L)|Ts1] ), ck_gs_firsts(Xs, [S|Seen], Ts1).
%% the notes and their numbers, the newest first
ck_gs_notes(Ns) :- nb_getval('$ck_gs', N), ccl_log_back('$ck_gs', Xs), ck_gs_numbered(Xs, N, Ns).
ck_gs_numbered([], _, []).
ck_gs_numbered([X|Xs], K, [X-K|Ns]) :- K1 is K - 1, ck_gs_numbered(Xs, K1, Ns).
ck_gs(X, _) :- var(X), !.
ck_gs('$splice'(Is), P) :- is_list(Is), member(declaration(_, _, _, Vs0), Is), is_list(Vs0), member(var(N0, _, _), Vs0), atom(N0), \+ sub_atom(N0, 0, 1, _, '$'), !, ck_gs_splice(Is, Is, P).
ck_gs(block(Is), P) :- is_list(Is), !, nb_getval('$ck_gs_id', I0), I is I0 + 1, nb_setval('$ck_gs_id', I), nb_getval('$ck_gs_open', O), nb_getval('$ck_gs_items', Is0), nb_setval('$ck_gs_items', Is), ck_gs_args(Is, [I|P]), nb_setval('$ck_gs_items', Is0), nb_setval('$ck_gs_open', O).
ck_gs(label(L, N, S), P) :- atom(N), !, ck_gs_note(label(N, P, L)), ck_gs(S, P).
ck_gs(goto(Ln, N), P) :- atom(N), !, ck_gs_note(goto(N, P, Ln)).
ck_gs(igoto(Ln, _), P) :- !, ck_gs_note(igoto(P, Ln)).
ck_gs(declaration(L, Sto, _, Vs), P) :- !, ( ck_initialized_local(Sto, Vs) -> forall(( member(V, Vs), ck_initialized_local(Sto, [V]), \+ ck_gs_cleaned(V) ), ck_gs_decl(P, n(L, init))) ; true ), ck_gs_vms(L, Vs, vla, P).
ck_gs(typedef(L, Vs), P) :- is_list(Vs), !, ck_gs_vms(L, Vs, vla_typedef, P).
ck_gs(defer(L, Tag, _), P) :- !, ( ck_jumpless_defer(Tag) -> ( Tag == [] -> K = dtor ; K = cleanup ), ck_gs_decl(P, n(L, K)) ; true ).
ck_gs(expr(L, E), P) :- !, ( integer(L), L > 0 -> nb_setval('$ck_gs_line', L) ; true ), ck_gs(E, P).
ck_gs(switch(_, E, S), P) :- !, ck_gs(E, P), nb_getval('$ck_gs_sw', Sw0), nb_getval('$ck_gs', KS0), KS is KS0 + 1, nb_setval('$ck_gs_sw', sw(P, KS)),   % (its place is after what is noted: `int x = 1; switch (x) {' passed x, 1.6.214)
    ck_gs(S, P), nb_setval('$ck_gs_sw', Sw0).
ck_gs(case(L, _, S), P) :- !, ck_gs_case(L, P), ck_gs(S, P).
ck_gs(default(L, S), P) :- !, ck_gs_case(L, P), ck_gs(S, P).
ck_gs(for(L, decl(_, Vs), _, _, S), P) :- !, ck_gs_into(( ck_initialized_local(none, Vs) -> true ; fail ), n(L, init), S, P).
ck_gs(stmt_expr(S), P) :- !, nb_getval('$ck_gs_line', L), ck_gs_into(true, n(L, stmt_expr), S, P).
ck_gs(try(L, B, Cs), P) :- Cs \= [catch(terminate, _)], !, ck_gs_into(true, n(L, try), B, P), ck_gs(Cs, P).
ck_gs(C, P) :- compound(C), functor(C, catch, N), N > 1, !, arg(N, C, S), ck_gs_into(true, n(S, catch), S, P).
ck_gs(S, P) :- compound(S), !, S =.. [_|As], ck_gs_args(As, P).
ck_gs(_, _).
%% S in a scope of its own, which a jump into S enters where G holds
ck_gs_into(G, W, S, P) :- nb_getval('$ck_gs_id', I0), I is I0 + 1, nb_setval('$ck_gs_id', I), nb_getval('$ck_gs_open', O), ( call(G) -> ck_gs_decl([I|P], W) ; true ), ck_gs(S, [I|P]), nb_setval('$ck_gs_open', O).
%% a switch's label, noted where a block between it and its switch has such a declaration before it: '$ck_gs_open' holds the
%% blocks open that do, so that a label asks its few blocks alone
ck_gs_case(L, P) :- ( integer(L), nb_getval('$ck_gs_sw', sw(SP, KS)), nb_getval('$ck_gs_open', O), O \== [], append(New, SP, P), !, member(I, New), memberchk(I, O) -> ck_gs_note(case(L, P, SP, KS)) ; true ).
%% a declaration's statements, spliced: each object that its initializer or its constructor makes, and one that has a destructor alone; the drops are theirs
%% ... a variable of GCC's cleanup has one note, the cleanup's (1.6.214)
ck_gs_cleaned(var(N, _, _)) :- atom(N), nb_getval('$ck_gs_items', Is), member(I, Is), nonvar(I), I = defer(_, ['$cleanup'(N0)], _), N0 == N, !.
ck_gs_splice([], _, _).
ck_gs_splice([I|Is], All, P) :-
    (   I = declaration(L, Sto, _, Vs), is_list(Vs) -> forall(( member(V, Vs), V = var(N, _, _), atom(N) ), ( ck_gs_made(Sto, V, All, K) -> ck_gs_decl(P, n(L, K)) ; true )), ck_gs_vms(L, Vs, vla, P)
    ;   I = '$splice'(Js), is_list(Js) -> ck_gs_splice(Js, Js, P)
    ;   I = defer(_, [], _) -> true
    ;   ck_gs(I, P) ), ck_gs_splice(Is, All, P).
ck_gs_made(Sto, V, _, init) :- ck_initialized_local(Sto, [V]), !.
ck_gs_made(Sto, var(N, _, _), All, K) :- ccl_lang(cpp), \+ memberchk(Sto, [static, extern, typedef]), \+ sub_atom(N, 0, 1, _, '$'),
    (   member(I, All), nonvar(I), ( I = expr(_, X) ; I = block(X) ), ck_sub_term(C, X), nonvar(C), C = call(id(F), [A|_]), atom(F), F \== memset, \+ sub_atom(F, _, _, _, '.dtor'), ck_sub_term(Y, A), Y == id(N) -> K = init
    ;   member(defer(_, [], B), All), ck_sub_term(Y, B), Y == id(N) -> K = dtor ).
%% ... AND A VARIABLY MODIFIED TYPE'S (1.6.214; C17 6.8.4.2/2, 6.8.6.1/1): an array, a pointer to one or a typedef whose bound the run time gives, which a switch's label after it passes:
%% `switch (n) { case 1: ; int a[n]; case 2: ; }' was built, the array's room never made; a goto past a typedef of one was built too
ck_gs_vms(L, [var(V, _, _)], vla, P) :- atom(V), sub_atom(V, 0, _, _, '$vtd'), !, ck_gs_decl(P, n(L, vla_typedef)).   % ... C++'s typedef, whose bound a hidden object holds (cpp_td_bounds/5)
ck_gs_vms(L, Vs, K, P) :- ( is_list(Vs) -> forall(( member(V, Vs), nonvar(V), V = var(_, T, _), ck_gs_vm(T) ), ck_gs_decl(P, n(L, K))) ; true ).
ck_gs_vm(T) :- compound(T), ( T = arr(B, E) -> ( compound(B), B \= int(_), \+ catch(ccl_const_eval(B, _), _, fail) -> true ; ck_gs_vm(E) ) ; T = ptr(_, E) -> ck_gs_vm(E) ).
ck_gs_decl(P, W) :- ck_gs_note(decl(P, W)), ( P = [I|_] -> nb_getval('$ck_gs_open', O), nb_setval('$ck_gs_open', [I|O]) ; true ).
ck_gs_args([], _).
ck_gs_args([A|As], P) :- ck_gs(A, P), ck_gs_args(As, P).
ck_gs_note(X) :- ccl_log_add('$ck_gs', X).
ck_gs_in(PD, KD, P, K) :- KD < K, append(_, PD, P), !.
%% the redefinitions of a block's items, their names Seen before them; each nested scope's apart
ck_redef_items(['$splice'(Js)|Is], Seen, E) :- is_list(Js), !, append(Js, Is, Is1), ck_redef_items(Is1, Seen, E).   % a class's object with its construction (1.6.214): `int b; K b(1);' was not asked
ck_redef_items([expr(_, '$refused'(K))|Is], Seen, E) :- nb_current('$cpp_rc_objs', Os), memberchk(K-N, Os), \+ memberchk(N-_, Seen), !, ck_redef_items(Is, [N-'$notype'|Seen], E).   % C++'s object whose type or whose initializer is refused gives its name (1.6.214): `x9 z; int z;' is `redefinition of 'z''
ck_redef_items([I|Is], Seen, E) :- compound(I), ( I = case(_, _, S) ; I = default(_, S) ; I = label(_, _, S) ), compound(S), functor(S, F, _), memberchk(F, [declaration, case, default, label]), !, ck_redef_items([S|Is], Seen, E).   % a label's declaration is the block's (1.6.214)
ck_redef_items([declaration(_, _, base(_, [typedef(scoped(_, _))]), [var(_, ptr(_, _), none)])|Is], Seen, E) :- nb_current('$ck_redef_dep', Dep), is_list(Dep), !, ck_redef_items(Is, Seen, E).   % (1.6.218) `T::n * k;' in a template's text, a product without `typename'
ck_redef_items([I|Is], Seen, E) :-
    ( I = declaration(Ln, Sto, B, Vs), Sto \== extern, \+ ck_no_type(B) -> ck_redef_vars(Vs, Ln, Sto, Seen, Seen1, E0) ; Seen1 = Seen, E0 = [] ),
    ( member(E, E0) ; ck_redef_nested(I, E) ; ck_redef_items(Is, Seen1, E) ).
%% ... a declaration of a type that nothing declares declares nothing (1.6.196): `retunr r;' beside `int r'
ck_no_type(base(_, [typedef(N)])) :- ir_rc_on, ccl_lang(c), catch(ccl_resolve_type(base([], [typedef(N)]), base(_, [typedef(M)])), _, fail), M == N.
ck_redef_vars([], _, _, S, S, []).
ck_redef_vars([var(N, T, _)|Vs], Ln, Sto, S0, S, Es) :-
    (   atom(N), \+ sub_atom(N, 0, 1, _, '$'), \+ ( compound(T), T = fn(_, _, _) )
    ->  ( memberchk(N, S0) -> Es = [Ln-redef(N)|Es1], ck_redef_vars(Vs, Ln, Sto, S0, S, Es1)
        ; memberchk(N-T0, S0) -> ck_redef_kind(N, T, T0, W0), ( W0 = redef(N), Sto \== static, memberchk(static(N, L0), S0) -> W = linkage(non_static, N, L0) ; W = W0 ), Es = [Ln-W|Es1], ck_redef_vars(Vs, Ln, Sto, S0, S, Es1)   % clang's MergeVarDecl: `static int s; int s;' (1.6.214)
        ; ( Sto == static -> S1 = [N-T, static(N, Ln)|S0] ; S1 = [N-T|S0] ), ck_redef_vars(Vs, Ln, Sto, S1, S, Es) )
    ;   ck_redef_vars(Vs, Ln, Sto, S0, S, Es) ).
%% ... a local of another type, clang's `redefinition of 'q' with a different type: 'int' vs 'char'' (1.6.85; C17 6.7/3,
%% [basic.scope.block]/2): the types compared as the file scope's are (ccl_redef_obj_compat/2), a parameter's among them
ck_redef_kind(N, T, T0, redef(N)) :- nb_current('$ck_redef_dep', Dep), is_list(Dep), ( cpp_tdef_dep(T, Dep) ; cpp_tdef_dep(T0, Dep) ; ck_sub_term(A, T), A == auto ; ck_sub_term(A, T0), A == auto ), !.   % ... in a template's text one that depends has no type yet (1.6.214)
ck_redef_kind(N, _, T0, redef(N)) :- ( T0 == '$notype' -> true ; catch(ccl_resolve_type(T0, R), _, fail), R = base(_, [Sp]), ( Sp = struct(_, none) ; Sp = union(_, none) ; Sp = void ) ), !.   % ... an earlier object that is none has no type to name (1.6.214)
ck_redef_kind(N, T, T0, W) :- \+ ccl_redef_obj_compat(T0, T), catch(( ccl_redef_words(T, A), ccl_redef_words(T0, B) ), _, fail), !, W = redef_type(N, A, B).
ck_redef_kind(N, _, _, redef(N)).
ck_redef_nested(T, _) :- \+ compound(T), !, fail.
ck_redef_nested(block(Is), E) :- !, ck_redef_items(Is, [], E).
ck_redef_nested(X, E) :- nb_current('$ck_redef_dep', Dep), is_list(Dep), ( X = for(_, decl(_, Vs), _, _, block(Is)), findall(N-T, member(var(N, T, _), Vs), S) ; X = lambda(_, Ps, _, block(Is)), is_list(Ps), findall(N-T, ( member(P, Ps), compound(P), arg(1, P, T), arg(2, P, N) ), S) ), !, ck_redef_items(Is, S, E).   % ... and in a template's text a for's scope and a lambda's, which the desugaring opens elsewhere (1.6.214)
ck_redef_nested(T, E) :- arg(_, T, X), ck_redef_nested(X, E).
%% A LIBRARY BUILTIN IS ITS FUNCTION TO THE CHECK (1.6.47; ccl_lib_builtin/3): C's `__builtin_free(p)', `__builtin_realloc'
%% and `__builtin_strdup' are free, realloc and strdup, whose rules the check knows by their names -- `m =
%% __builtin_realloc(m, n)' was `plain pointer not consumed', and a block given to `__builtin_free' was not consumed. C++'s
%% desugaring has given them their functions' names already (cpp_builtin_call/3)
ck_lib_calls(B0, B) :- ccl_lang(c), !, ck_lib_call(B0, B).
ck_lib_calls(B, B).
ck_lib_call(T, T) :- \+ compound(T), !.
ck_lib_call(call(id(N), As0), call(id(F), As)) :- atom(N), ccl_lib_builtin(N, F, _), !, ck_lib_call_args(As0, As).
ck_lib_call(call(id(N), As0), call(id(F), As)) :- memberchk(N-F, ['__builtin_memcpy_inline'-memcpy, '__builtin_memset_inline'-memset]), !, ck_lib_call_args(As0, As).   % ... and the inline copies (1.6.81)
ck_lib_call(call(id(N), As0), call(id(memchr), As)) :- N == '__builtin_char_memchr', !, ck_lib_call_args(As0, As).
ck_lib_call(call(id('__builtin_addressof'), [X0]), addr(X)) :- !, ck_lib_call(X0, X).   % ... and C's addressof, its operand's address, as C++'s desugaring writes it (1.6.81)
ck_lib_call(T0, T) :- T0 =.. [Fn|As0], ck_lib_call_args(As0, As), T =.. [Fn|As].
ck_lib_call_args([], []).
ck_lib_call_args([A0|As0], [A|As]) :- ck_lib_call(A0, A), ck_lib_call_args(As0, As).
%% A FUNCTION DECLARED NOT TO RETURN THAT RETURNS (1.6.17; C17 6.7.4/8, [dcl.attr.noreturn]/2: it shall not return to its
%% caller): its first `return' is refused at its line, a dead one too, as clang warns at each -- `function 'f' declared
%% 'noreturn' should not return' --, and its end, where the walk reaches it, at the line of the body's last statement --
%% clang's is the closing brace's, which the reader keeps under -g alone --, `function declared 'noreturn' should not
%% return'. The mark is the definition's or an earlier declaration's, the table's (ck_declared_noreturn/2); a path ends where
%% a call does not return, a loop does not end or a throw leaves (ck_noreturn_call/1). In C++ the name is the function's own:
%% its class's prefix, an anonymous namespace's and its parameters' keys are off (ck_display_name/2)
ck_declared_noreturn(_, Ret) :- ccl_noreturn_type(fn(Ret, [], false)), !.
ck_declared_noreturn(Name, _) :- catch(ccl_type_of(id(Name), T), _, fail), T \== unknown, ccl_resolve_type(T, R), ccl_noreturn_type(R), !.
ck_noreturn_no_return(Name, Body) :-
    ( ck_sub_term(R, Body), ( R = return(L) ; R = return(L, _) ), integer(L) -> nb_setval('$ck_line', L), ck_display_name(Name, DN), ck_fail(noreturn_returns, DN, return) ; true ).
ck_body_end_line(_, block(Is), L) :- reverse(Is, Rs), member(I, Rs), compound(I), arg(1, I, L1), integer(L1), L1 > 0, !,
    ( I = try(_, B, [catch(terminate, _)]) -> ck_body_end_line(L1, B, L) ; L = L1 ).
ck_body_end_line(L, _, L).
ck_display_name(N, D) :- ccl_lang(cpp), atom(N), atomic_list_concat(Cs, '.', N), Cs = [_, _|_], !, length(Cs, Len), K is Len - 1, ck_display_scoped(K, Cs, D).
ck_display_name(N, N).
ck_display_scoped(0, [D|_], D) :- !.
ck_display_scoped(K, Cs, D) :- length(Pre, K), append(Pre, [D0|_], Cs), atomic_list_concat(Pre, '.', P),
    ( ( catch('$cpp_cls'(P, _), _, fail) ; sub_atom(P, 0, _, _, '_GLOBAL__N') ) -> D = D0 ; K1 is K - 1, ck_display_scoped(K1, Cs, D) ).
%% A BY-VALUE PARAMETER OF A CLASS WITH A DESTRUCTOR IS DESTROYED BY THE CALLER (0.207; the Itanium C++ ABI's 3.1.2.3, the
%% desugaring's cpp_byval_arg/3), and the callee's code destroys no parameter; to the check it is the callee's object all the
%% same, moved from or not, and its destructor runs at every exit: the walk takes a defer of it at the body's head, as the
%% desugaring's own defer was until 0.207. A borrow instead, as a reference parameter is, refused `push(T x) { v.push_back(move(x)); }'
%% as a move of a non-owner; no defer, `int len(Name n)' over an own member as `owner leaked'
ck_param_dtors(Ps, block(Ss), block(Ss1)) :- ccl_lang(cpp),
    findall(defer(0, [], block([expr(0, call(id(D), [addr(id(N))]))])),
            ( member(param(T, N), Ps), atom(N), N \== anon, N \== this, once(( catch(cpp_class_of_type(T, C), _, fail), catch(cpp_dtor(C, D), _, fail) )) ), Ds),
    Ds \== [], !, append(Ds, Ss, Ss1).
ck_param_dtors(_, B, B).
%% the own fields of the structs the plain pointer parameters point to: the
%% struct's, not the callee's -- one may be freed and replaced, and must be
%% whole (live or null) again when the callee returns
ck_borrowed_fields([], []).
ck_borrowed_fields([param(T, N)|Ps], Fs) :-
    ck_borrowed_fields(Ps, Fs0),
    ( N \== anon, \+ ck_own_type(T), \+ ck_arr_ptr(N), ck_pointee_fields(N, T, Fs1) -> append(Fs1, Fs0, Fs) ; Fs = Fs0 ).
ck_pointee_fields(N, T, Fs) :- ccl_resolve_type(T, ptr(_, PT)), ccl_members_of(PT, Ms), ck_member_fields(Ms, N, '->', Fs), Fs \== [].
ck_is_borrowed_field(N) :- nb_getval('$ck_borrowed', Bs), memberchk(N, Bs).
%% WHAT A FUNCTION LEAVES IN THE OWN FIELDS OF THE STRUCT THAT IT IS HANDED IS READ FROM ITS BODY (1.6.214): a call that hands a struct by a plain
%% pointer may replace its own fields, so each was live after it whatever the function does -- `void clear(struct S *s) { free(s->a); s->a = NULL; }' and
%% `clear(&s); return 0;' was `owner leaked: 's.a'', `show(&s)' ended the caller's borrows. For each function that the units define, two facts of
%% each such parameter ('$ck_leaves'): the fields that the body does not touch, which are after the call what they were before it, borrows and
%% all; and those that hold a null at each of its ends, which are null after it. The second is asked of the function's own walk, whose fields are live at
%% the entry, so it holds for any state of theirs, and where the parameter is not null (ck_lv_given/3): a null one is no struct. A function above another takes the other's
%% facts, a recursion has none, and one that gives the parameter to another name has none either
ck_leaves(Units) :- nb_setval('$ck_leave_ends', off),
    findall(F, ( ck_unit_item(Units, function(_, Sto, Ret0, F, Ps, _, B)), atom(F), B \== none, \+ ck_library_fn(F), \+ ccl_ctext_fn(F, Sto), ( ck_lv_param(Ps, _, _, _, _, _) -> true ; ck_lv_result(Ret0) -> true ; ck_lv_own_params(Ps, B, [_|_]) ) ), Fs0), sort(Fs0, Fs1),
    (   Fs1 == [] -> true
    ;   nb_getval('$ck_return_warns', Ws), ck_callees_first(Units, Fs1, Fs),
        forall(( member(F, Fs), once(ck_unit_item(Units, function(L, Sto, Ret, F, Ps, _, B))) ), ( ck_lv_note(L, Ret, F, Ps, B, in(Sto, Units)) -> true ; true )), nb_setval('$ck_entry_unset', []),
        nb_setval('$ck_return_warns', Ws), nb_setval('$ck_leave_ends', off) ), nb_setval('$ck_lv_names', []).
ck_lv_param(Ps, I, P, Ks, Ref, T) :- nth1(I, Ps, param(T0, P)), atom(P), P \== anon, ck_ref_as_ptr(T0, T), ( T == T0 -> Ref = no ; Ref = yes ), \+ ck_own_type(T), catch(ck_pointee_fields(P, T, Ks), _, fail).
ck_lv_note(L, Ret, F, Ps, B, In) :-
    ck_param_names(Ps, PNs0), findall(N, ( member(N, PNs0) ; ck_sub_term(V, B), nonvar(V), V = var(N, _, _) ), LNs), nb_setval('$ck_lv_names', LNs), findall(q(I, P, Ks, Ref, Cs), ( ck_lv_param(Ps, I, P, Ks, Ref, T), findall(K, ( member(K, Ks), ck_lv_carries(T, P, K) ), Cs) ), Qs), findall(P, member(q(_, P, _, no, _), Qs), PNs), ck_lv_given(B, PNs, B1), ck_lv_uses(F, Ps, B, Qs, UXs),
    W = w(L, Ret, F, Ps, B1), ck_lv_own_params(Ps, B, OQs), append(Qs, OQs, Qs1), ck_lv_tries(W, Qs1, In, [], U, Es), findall(I-S, ( member(q(I, P, _, own, _), OQs), member(X, U), ( X = z(K) -> S = z(S1) ; X = K, S = S1 ), atom_concat(P, S1, K), sub_atom(S1, 0, 2, _, '->') ), OIs), ( OIs == [] -> true ; ccl_nm_put('$ck_own_inits', F, OIs) ),
    findall(I-S, ( member(q(I, P, _, Rf, _), Qs), Rf \== own, member(z(K), U), atom_concat(P, S, K), sub_atom(S, 0, 2, _, '->') ), ZIs), ( ZIs == [] -> true ; ccl_nm_put('$ck_null_inits', F, ZIs) ),
    findall(I, ( member(q(I, _, [K|_], _, _), Qs), memberchk(K, U) ), Is), ( U == [] -> true ; ccl_nm_put('$ck_inits', F, is(Is, U)) ),
    findall(lv(I, Ss, Ns, Nd), ( member(q(I, P, Ks, _, Cs), Qs), memberchk(P-Xs, UXs),
        findall(S, ( member(K, Ks), atom_concat(P, S, K), \+ ( member(X, Xs), ck_lv_reaches(X, K, S, Cs) ) ), Ss),
        ( ( Es == [] ; memberchk(alias, Xs) ; memberchk(walk, Xs) ) -> Ns = [] ; findall(S, ( member(K, Ks), atom_concat(P, S, K), \+ memberchk(S, Ss), \+ ( member(E, Es), \+ memberchk(K-null, E) ) ), Ns) ),
        ( memberchk(I, Is) -> Nd = [] ; ck_arr_param(F, P) -> findall(S, ( member(K, Ks), atom_concat(P, S, K) ), Nd) ; ck_lv_needs(W, U, Ks, 6, NKs), findall(S, ( member(K, NKs), atom_concat(P, S, K) ), Nd) ) ), Ls),
    ( Ls == [] -> true ; ccl_nm_put('$ck_leaves', F, Ls) ), findall(I-N, ( member(lv(I, Ss, _, _), Ls), member(q(I, P, Ks, _, _), Qs), member(K, Ks), atom_concat(P, S, K), \+ memberchk(S, Ss), atom_concat('->', N, S), ck_lv_fills(B, N) ), Gs), ( Gs == [] -> true ; ccl_nm_put('$ck_lv_fill', F, Gs) ),
    ( ck_lv_result(Ret), Es \== [], findall(X, ( member(E1, Es), ( memberchk('$rf'-X0, E1) -> X = X0 ; X = other ) ), RFs), ck_lv_ret_nulls(RFs, RNs), RNs \== [] -> ccl_nm_put('$ck_ret_nulls', F, RNs) ; true ),
    ck_lv_roads(Qs, Es, Ls, RDs0), ( RDs0 == [], member(E0, Es), memberchk('$rc'-other, E0), \+ ck_is_pointer_type(Ret), ck_split_body(Ps, B1, B2), B2 \== B1, ck_lv_walk(w(L, Ret, F, Ps, B2), U, ends(Es2)) -> ck_lv_roads(Qs, Es2, Ls, RDs) ; RDs = RDs0 ), ( RDs == [] -> true ; ccl_nm_put('$ck_lv_roads', F, RDs) ),   % ... a result that a local keeps, each road to its own return (ck_split_body/3)
    findall(I, ( member(q(I, P, _, _, _), Qs), memberchk(P-Xs, UXs), \+ ( member(X, Xs), memberchk(X, [alias, all, walk]) ) ), Os), ccl_nm_put('$ck_lv_one', F, Os).   % the parameters that name one object, no array (1.6.214, ck_one_element/2)
%% ... and those that it gives a value, by the field's name: an assignment of what is no null, one of a whole record, an allocating function's address of it, or a call of a function
%% that does so (ck_gv_called/5)
ck_lv_fills(B, N) :- ck_hs_last(N, M), ck_sub_term(X, B), nonvar(X),
    ( X = assign('=', L, R), nonvar(L), ( ( L = member(_, M) ; L = arrow(_, M) ) -> \+ ck_null(R) ; ( L = deref(_) ; L = index(_, _) ), \+ ( R = compound_lit(_, init(Is)), \+ ( member(item(_, V), Is), \+ ck_null(V) ) ) )
    ; X = addr(L), nonvar(L), ( L = member(_, M) ; L = arrow(_, M) ) ; X = call(id(G), _), atom(G), ccl_nm_get('$ck_lv_fill', G, Gs), member(_-N, Gs) ), !.
%% ... AND THE OWN FIELDS THAT ITS RESULT HOLDS NULL (1.6.214; C17 7.22.3.2): `own struct ent *e = ent_new(k, v); e->next = move(l->head);' over a function that gives a calloc its key and its value was
%% `owner overwritten while live: 'e->next'', each field of a call's new memory live. A field is null there where it is so at each return that gives an object (a null
%% result has none), a record given by value too
ck_lv_result(Ret) :- ( ck_own_type(Ret), ck_pointee_fields('$r', Ret, _) -> true ; catch(ccl_resolve_type(Ret, base(_, [struct(_, _)])), _, fail), ccl_members_of(Ret, Ms), ck_member_fields(Ms, '$r', '.', [_|_]) ), !.
ck_lv_ret_nulls(RFs, Ns) :- \+ memberchk(other, RFs), findall(L, member(ns(L), RFs), [L1|Ls]), findall(N, ( member(N, L1), \+ ( member(L, Ls), \+ memberchk(N, L) ) ), Ns).
ck_ret_fields_note(E0, St) :- ( nb_current('$ck_leave_ends', Es), is_list(Es) -> ck_strip_casts(E0, E1), ck_strip_move(E1, E), ( ck_null(E) -> X = null ; E = id(N), atom(N), ck_own_under(St, N, [_|_]) -> ck_under_states(St, N, Ps), findall(Sx, ( member(K-null, Ps), atom_concat(N, Sx, K) ), Ns), X = ns(Ns) ; X = other ), nb_setval('$ck_ret_fields', X) ; true ).
ck_ret_nulls(R, Key, St0, St) :- ( ck_strip_casts(R, call(id(F), _)), atom(F), ccl_nm_get('$ck_ret_nulls', F, Ns) -> findall(K, ( member(Sx, Ns), atom_concat(Key, Sx, K), ck_state(St0, K, live) ), Ks), ck_set_all(St0, Ks, null, St) ; St = St0 ).
%% ... AND WITH WHICH RESULTS A FIELD HOLDS MEMORY (1.6.214): `if (!m->tab) return 0; ... return 1;' and `return m->tab != NULL;' say that a zero comes with a null field, so
%% `if (!init(&m)) return 1;' leaves nothing on that road, where it was `owner leaked: 'm.tab'': rd(I, S, Ls), Ls the classes of the ends that a value may come with (ck_ret_class/2,
%% ck_out_result_of/3)
ck_lv_roads(Qs, Es, Ls, RDs) :- findall(rd(I, S, Cs), ( Es \== [], member(q(I, P, Ks, _, _), Qs), member(K, Ks), atom_concat(P, S, K), memberchk(lv(I, Ss, Ns, _), Ls), \+ memberchk(S, Ss), \+ memberchk(S, Ns),
        findall(C, ( member(E, Es), \+ memberchk(K-null, E), memberchk('$rc'-C, E) ), Cs0), sort(Cs0, Cs), \+ memberchk(other, Cs), member(E1, Es), memberchk('$rc'-C1, E1), C1 \== other, \+ memberchk(C1, Cs) ), RDs0), sort(RDs0, RDs).
%% a walk before the units' own knows a type macro's function by its name (1.6.214): the mark was not set there, so `*slot = tracked<int>(tag, 9);', which drops the old value first, was a store over an owner,
%% `put' a function that fills its parameter, and its own walk `a borrowed struct's own field not whole at the return', which 1.6.212 took
ck_ctext_by_name(F) :- ( ccl_lang(cpp) -> ( ccl_ctext_fn(F, none) -> X = yes ; X = no ) ; atom(F), catch(ccl_inst_fn_name(F), _, fail) -> X = yes ; X = no ), nb_setval('$ck_ctext', X).
%% the function's own walk, quiet, where the keys U hold no value at the entry: its ends, or its error
ck_lv_walk(w(L, Ret, F, Ps, B), U, R) :- ck_ctext_by_name(F), nb_setval('$ck_entry_unset', [none|U]), nb_setval('$ck_leave_ends', []),
    nb_getval('$ccl_scope', Sc), length(Sc, D), ( \+ \+ ( catch(ck_function(L, Ret, F, Ps, B), E, true) -> ( var(E) -> nb_setval('$ck_lv_err', none) ; nb_setval('$ck_lv_err', E) ) ; nb_setval('$ck_lv_err', failed) ) -> true ; true ), ck_scope_back(D), nb_getval('$ck_leave_ends', Es), nb_setval('$ck_leave_ends', off), nb_setval('$ck_entry_unset', []),
    nb_getval('$ck_lv_err', E1), ( E1 == none -> R = ends(Es) ; R = err(E1) ).
%% the symbol table's frames that a walk ended by an error left behind are closed: a local's type was that of a later function's name (1.6.214)
ck_scope_back(D) :- nb_getval('$ccl_scope', S), length(S, N), ( N > D -> ccl_scope_pop, ck_scope_back(D) ; true ).
%% A FUNCTION THAT GIVES THE FIELDS THEIR FIRST VALUES IS AN INITIALIZER (1.6.214): `static void init(struct S *s) { s->a = NULL; s->k = 0; }' was `owner overwritten while
%% live: 's->a'', since a parameter's fields are live at the entry, where C has no other way to write it, and `*s = (struct S){0}' and a memset, which were taken, lost
%% what a caller's struct held, with no word. A walk that meets such a store is asked again with that parameter's fields without a value, and one that passes makes
%% them so for the function ('$ck_inits'); a call of it over a field that holds memory is `owner overwritten while live' at the call (ck_init_arg/5). A function that other
%% units may call, by its name or through a pointer, is one where the store is of the whole struct alone, since their calls are not seen
ck_lv_tries(W, Qs, In, U0, U, Es) :- ck_lv_walk(W, U0, R),
    (   R = ends(Es) -> U = U0
    ;   R = err(error(ownership(owner_overwritten, K, Fm), _)), member(q(_, _, Ks, Rf, _), Qs), memberchk(K, Ks), \+ memberchk(K, U0), \+ memberchk(z(K), U0), W = w(_, _, F, _, _), ( ck_lv_whole_form(Fm) -> true ; ck_lv_inner(F, In) )
    ->  ( Rf == own -> Ks1 = [K] ; Ks1 = Ks ), append(Ks1, U0, U1), ck_lv_tries(W, Qs, In, U1, U2, Es2),
        ( Es2 \== [] -> U = U2, Es = Es2 ; findall(z(X), member(X, Ks1), Zs), append(Zs, U0, U3), ck_lv_tries(W, Qs, In, U3, U4, Es4), ( Es4 == [] -> U = [], Es = [] ; U = U4, Es = Es4 ) )
    ;   U = [], Es = [] ).
%% ... AND A NODE THAT AN OWN PARAMETER TAKES IS HANDED WITH THE FIELD THAT THE FUNCTION WRITES FIRST NULL (1.6.214): `static void push(struct list *l, own struct node *n) { n->next =
%% move(l->head); l->head = move(n); }' was `owner overwritten while live: 'n->next'', where C has no other way to link a node. Such a field has no value at the entry of a
%% function that this unit alone calls, '$ck_own_inits' I-Suffix, and each call hands a node whose field holds nothing (ck_own_init/5): `owner overwritten while live' there else
ck_lv_own_params(Ps, B, OQs) :- findall(q(I, P, Ks, own, []), ( nth1(I, Ps, param(T, P)), atom(P), P \== anon, ck_own_type(T), ck_is_pointer_type(T), catch(ck_pointee_fields(P, T, Ks), _, fail), once(( ck_sub_term(X, B), nonvar(X), X = assign('=', L, _), ck_path(L, K), memberchk(K, Ks) )) ), OQs).
ck_own_init(Callee, I, A0, St0, St) :- ( Callee = id(F), atom(F), ccl_nm_get('$ck_own_inits', F, L), findall(S, member(I-S, L), Ss), Ss \== [], ck_strip_move(A0, A), \+ ck_null(A) -> ck_own_init_(Ss, F, I, A, St0, St) ; St = St0 ).
ck_own_init_([], _, _, _, St, St).
ck_own_init_([S1|Ss], F, I, A, St0, St) :- ( S1 = z(S) -> Md = null ; S = S1, Md = unset ),
    (   ck_owner_path(St0, A, K) -> atom_concat(K, S, Y), ( ck_state(St0, Y, S0) -> true ; S0 = live ), ( memberchk(S0, [live, partial]), \+ ck_state(St0, K, null) -> ck_fail(owner_overwritten, Y, call(F)) ; Md == unset, memberchk(S0, [unset, moved]) -> ck_set(St0, Y, null, St1) ; St1 = St0 )
    ;   ck_strip_casts(A, call(id(G), _)), ( ck_allocator(G), ( Md == unset -> true ; memberchk(G, [calloc, '__builtin_calloc']) ) -> true ; ccl_nm_get('$ck_ret_nulls', G, Ns), memberchk(S, Ns) ) -> St1 = St0
    ;   ck_arg_words(A, id(F), I, N), ck_fail(owner_overwritten, N, call(F)) ),
    ck_own_init_(Ss, F, I, A, St1, St).
ck_lv_whole_form(call(id(memset), _)).
ck_lv_whole_form(assign(_, L, _)) :- nonvar(L), ( L = deref(_) ; L = index(_, _) ).
ck_lv_inner(F, in(static, Units)) :- \+ ( member(unit(Is), Units), ck_lv_valued(Is, F) ).
ck_lv_valued(T, F) :- compound(T), ( T = id(G) -> G == F ; T = call(id(G), As), G == F -> ck_lv_valued(As, F) ; T =.. [_|As], member(A, As), ck_lv_valued(A, F) ), !.
%% the fields that the function reads or frees before it gives them a value: a caller's that holds none is `owner used before it was given anything' (1.6.214)
ck_lv_needs(_, _, _, 0, []) :- !.
ck_lv_needs(W, U, Ks, N, Ns) :- append(Ks, U, U1), ck_lv_walk(W, U1, R), ( R = err(error(ownership(owner_unset, K, _), _)), memberchk(K, Ks) -> ck_delete_all(Ks, K, Ks1), N1 is N - 1, ( Ks1 == [] -> Ns = [K] ; ck_lv_needs(W, U, Ks1, N1, Ns1), Ns = [K|Ns1] ) ; Ns = [] ).
ck_entry_unset(Name, Os0, Os) :- ( nb_getval('$ck_entry_unset', [none|U]) -> true ; ccl_nm_get('$ck_inits', Name, is(_, U)) -> true ; U = [] ), ( U == [] -> Os = Os0 ; findall(K-S, ( member(K-S0, Os0), ( S0 == live, memberchk(K, U) -> S = unset ; S0 == live, memberchk(z(K), U) -> S = null ; S = S0 ) ), Os) ).
%% the body where the parameters Ps are not null: `if (!s) return;' is no road of it, `s && s->a' is `s->a'
ck_lv_given(T, _, T) :- \+ compound(T), !.
ck_lv_given(if(L, C0, A0, B0), Ps, S) :- !, ck_lv_test(C0, Ps, C), ck_lv_given(A0, Ps, A), ck_lv_given(B0, Ps, B), ( C == int(1) -> S = A ; C == int(0) -> ( B == none -> S = block([]) ; S = B ) ; S = if(L, C, A, B) ).
ck_lv_given(cond(C0, A0, B0), Ps, E) :- !, ck_lv_test(C0, Ps, C), ck_lv_given(A0, Ps, A), ck_lv_given(B0, Ps, B), ( C == int(1) -> E = A ; C == int(0) -> E = B ; E = cond(C, A, B) ).
ck_lv_given(T0, Ps, T) :- T0 =.. [F|As0], ck_lv_givens(As0, Ps, As), T =.. [F|As].
ck_lv_givens([], _, []).
ck_lv_givens([A0|As0], Ps, [A|As]) :- ck_lv_given(A0, Ps, A), ck_lv_givens(As0, Ps, As).
ck_lv_test(id(P), Ps, int(1)) :- memberchk(P, Ps), !.
ck_lv_test(not(A0), Ps, C) :- !, ck_lv_test(A0, Ps, A), ( A == int(1) -> C = int(0) ; A == int(0) -> C = int(1) ; C = not(A) ).
ck_lv_test(bin(Op, A, B), Ps, C) :- memberchk(Op-R, ['=='-0, '!='-1]), ( A = id(P), ck_null(B) ; B = id(P), ck_null(A) ), memberchk(P, Ps), !, C = int(R).
ck_lv_test(bin('&&', A0, B0), Ps, C) :- !, ck_lv_test(A0, Ps, A), ck_lv_test(B0, Ps, B), ( A == int(1) -> C = B ; A == int(0) -> C = A ; C = bin('&&', A, B) ).
ck_lv_test(bin('||', A0, B0), Ps, C) :- !, ck_lv_test(A0, Ps, A), ck_lv_test(B0, Ps, B), ( A == int(0) -> C = B ; A == int(1) -> C = A ; C = bin('||', A, B) ).
ck_lv_test(E0, Ps, E) :- ck_lv_given(E0, Ps, E).
ck_lv_reaches(all, _, _, _).
ck_lv_reaches(alias, _, _, _).
ck_lv_reaches(but(Ss), _, S, _) :- \+ memberchk(S, Ss).
ck_lv_reaches(deep, K, _, Cs) :- memberchk(K, Cs).   % ... and by the pointer that a function gives for the object, `struct rec *r = at(a, 0); free(r->name);' (ck_lv_hands_out/1)
ck_lv_reaches(in(K), K, _, Cs) :- memberchk(K, Cs).   % a field read whose pointee holds pointers: what they name may be freed through it, `free(s->n->t)', and the caller's borrow of it ends
ck_lv_reaches(K0, K, _, _) :- atom(K0), ( K0 == K -> true ; atom_concat(K0, '.', K1), sub_atom(K, 0, _, _, K1) ).
%% the field of that key points to memory that holds pointers
ck_lv_carries(T, P, K) :- atom_concat(P, '->', P1), atom_concat(P1, N, K), atomic_list_concat(Ns, '.', N), catch(ccl_resolve_type(T, ptr(_, ST)), _, fail), ck_lv_field(Ns, ST, FT), catch(ccl_resolve_type(FT, ptr(_, PT)), _, fail), ck_carries_type(PT).
ck_lv_field([], T, T).
ck_lv_field([N|Ns], T0, T) :- catch(ccl_members_of(T0, Ms), _, fail), memberchk(member(T1, N, _), Ms), ck_lv_field(Ns, T1, T).
%% each use of the parameter P in a body that writes a field or lets the struct go on under another name: the key of the place that it writes, `in(K)' of a field that it reads, `but(Ss)' the call
%% of a function that leaves Ss alone, `all' any field, `alias'. The context is `w' where a place is written or its address is taken, `n' where a value is
%% tested alone, `r' any other. A field that is moved away or freed is given a value before the end, or the function is refused, so that store is the one that counts
ck_lv_t(T, _, _, _) :- \+ compound(T), !, fail.
ck_lv_t(T, C, E, X) :- C \== n, ck_lv_number(T), !, ck_lv_t(T, n, E, X).   % a number that is read or written is no own field and no pointer's
ck_lv_t(T, C, e(P, Ref), X) :- ck_lv_chain(T, P, Ref, K), !, ( C == w -> X = K ; C == r, X = in(K) ).
ck_lv_t(id(N), C, e(P, _), alias) :- !, N == P, C \== n.
ck_lv_t(T, _, _, _) :- functor(T, F, _), memberchk(F, [int, str, sizeof, sizeof_type, alignof_type, alignof_expr, typeof, offsetof, float]), !, fail.
ck_lv_t(deref(id(N)), C, e(P, _), all) :- N == P, !, C == w.
ck_lv_t(index(id(N), I), C, e(P, _), all) :- N == P, I == int(0), !, C == w.
ck_lv_t(T, C, E, X) :- ck_lv_elem(T, E, T1, I), !, ( X = walk ; ck_lv_t(T1, C, E, X) ; ck_lv_t(I, n, E, X) ).   % ... an element's place is the object's own, `p[i].a', `(p + i)->a', `p++->a'
ck_lv_t(index(A, I), C, E, X) :- !, ( E = e(P, Ref), ck_lv_chain(A, P, Ref, K), ck_is_array_key(K), ck_lv_t(A, C, E, X) ; ck_lv_through(C, C1), ck_lv_t(A, C1, E, X) ; ck_lv_t(I, r, E, X) ).
ck_lv_t(arrow(A, _), C, E, X) :- ck_lv_through(C, t), !, ck_lv_t(A, t, E, X).
ck_lv_t(deref(A), C, E, X) :- ck_lv_through(C, t), !, ck_lv_t(A, t, E, X).
ck_lv_t(addr(A), C, E, X) :- ck_lv_through(C, t), A \= id(_), E = e(P, Ref), \+ ck_lv_chain(A, P, Ref, _), !, ( nonvar(A), A = index(Y, I) -> ck_lv_t(bin('+', Y, I), C, E, X) ; ck_lv_t(A, t, E, X) ).   % ... an own field's own address goes on, `return &o->i;'
ck_lv_t(return(_, A), _, E, X) :- !, ck_lv_t(A, t, E, X).
ck_lv_t(member(A, _), C, E, X) :- !, ck_lv_t(A, C, E, X).
ck_lv_t(move(A), _, E, X) :- !, ck_lv_t(A, w, E, X).
ck_lv_t(cast(_, A), C, E, X) :- !, ck_lv_t(A, C, E, X).
ck_lv_t(cond(A, B, D), C, E, X) :- !, ( ck_lv_t(A, n, E, X) ; ck_lv_t(B, C, E, X) ; ck_lv_t(D, C, E, X) ).
ck_lv_t(comma(A, B), C, E, X) :- !, ( ck_lv_t(A, n, E, X) ; ck_lv_t(B, C, E, X) ).
ck_lv_t(not(A), _, E, X) :- !, ck_lv_t(A, n, E, X).
ck_lv_t(bin(Op, A, B), C0, E, X) :- !, ( ( C0 == n ; memberchk(Op, ['==', '!=', '&&', '||']) ) -> C = n ; ck_lv_through(C0, C) ), ( ck_lv_t(A, C, E, X) ; ck_lv_t(B, C, E, X) ).
ck_lv_t(expr(_, A), _, E, X) :- !, ck_lv_t(A, n, E, X).
ck_lv_t(if(_, A, B, D), _, E, X) :- !, ( ck_lv_t(A, n, E, X) ; ck_lv_t(B, r, E, X) ; ck_lv_t(D, r, E, X) ).
ck_lv_t(while(_, A, B), _, E, X) :- !, ( ck_lv_t(A, n, E, X) ; ck_lv_t(B, r, E, X) ).
ck_lv_t(do(_, B, A), _, E, X) :- !, ( ck_lv_t(A, n, E, X) ; ck_lv_t(B, r, E, X) ).
ck_lv_t(for(_, I, A, S, B), _, E, X) :- !, ( ck_lv_t(I, n, E, X) ; ck_lv_t(A, n, E, X) ; ck_lv_t(S, n, E, X) ; ck_lv_t(B, r, E, X) ).
ck_lv_t(assign(_, L, R), _, E, X) :- E = e(P, no), L == id(P), !, ( X = walk ; ck_lv_walked(R, E) -> ck_lv_t(R, n, E, X) ; ck_lv_taken(R, E, X) ).   % `p += 2', `p = p->next': another element
ck_lv_t(assign('=', id(Q), R), _, E, X) :- ck_lv_walked(R, E), nb_getval('$ck_lv_body', B), \+ \+ ck_sub_term(var(Q, _, _), B), !, ( ck_lv_t(R, n, E, X) ; ck_lv_by(Q, no, E, X) ).   % ... under another name, `q = p + i' (ck_lv_by/4)
ck_lv_t(assign(_, L, R), _, E, X) :- !, ( ( ck_lv_named(L, E) -> X = all ; ck_lv_t(L, w, E, X) ) ; ck_lv_taken(R, E, X) ).
ck_lv_t(var(Q, T, R), _, E, X) :- atom(Q), nonvar(T), ( T = ptr(_, _) -> A = R, Ref = no ; T = ref(_, _), nonvar(R), Ref = yes, ( R = index(A0, I) -> A = bin('+', A0, I) ; R = deref(A) ) ), ck_lv_walked(A, E), !, ( X = walk ; ck_lv_t(A, n, E, X) ; ck_lv_by(Q, Ref, E, X) ).
ck_lv_t(T, C, E, X) :- C == n, T =.. [F, A], memberchk(F, [postinc, preinc, postdec, predec]), E = e(P, no), A == id(P), !, X = walk.
ck_lv_t(var(_, T, I), _, E, X) :- nonvar(I), I = call(_, _), catch(ccl_resolve_type(T, ptr(_, PT)), _, fail), ck_const_type(PT), !, ck_lv_t(I, n, E, X).   % what a call gives of the object, kept by a pointer to const, frees nothing
ck_lv_t(var(_, T, I), _, E, X) :- !, ( ( T = ref(_, _) ; T = rref(_, _) ) -> ck_lv_t(I, w, E, X) ; nonvar(I), I \= move(_), catch(( ccl_resolve_type(T, T1), ccl_is_arith(T1) ), _, fail) -> ck_lv_t(I, t, E, X) ; ck_lv_taken(I, E, X) ).
ck_lv_t(call(F, As), C, E, X) :- !, ( ck_lv_t(F, r, E, X) ; nth1(I, As, A), ck_lv_arg(F, I, A, E, X) ; C == r, E = e(P, _), \+ \+ ck_sub_term(id(P), As), ck_lv_hands_out(F), X = deep ).
ck_lv_t(T, _, E, X) :- T =.. [F|As], ( F == addr -> C = w ; C = r ), member(A, As), ck_lv_t(A, C, E, X).
%% A POINTER THAT WALKS OVER THE ELEMENTS (1.6.214): `for (rec *q = p; q != p + n; q++) c += q->k;', `for (int i = 0; i < n; i++) c += p[i].k;' and `while (p != e) c += p++->k;' took the
%% parameter for one that gives it another name, so a caller's calloc'ed record whose own field is null was `owner leaked' after a call that counts, and its borrows ended. What
%% a local does that is made of the parameter's value or of a step from it is asked as the parameter's own uses are, by the parameter's keys; and one that walks names no
%% single object, `walk': its null fields at the ends are not all the elements' (ck_lv_note/6)
ck_lv_uses(F, Ps, B, Qs, UXs) :- ccl_scope_push, ( catch(ccl_declare_params(Ps), _, fail) -> true ; true ),
    findall(N-T, ( ck_sub_term(V, B), nonvar(V), V = var(N, T, _), atom(N) ), Vs0), sort(Vs0, Vs), forall(member(N-T, Vs), ( ( member(N-T1, Vs) ; member(param(T1, N), Ps) ), T1 \== T -> ccl_declare(N, unknown) ; ccl_declare(N, T) )), nb_setval('$ck_lv_body', B), nb_setval('$ck_lv_bys', []),
    findall(P-Xs, ( member(q(I, P, _, Ref, _), Qs), nb_setval('$ck_lv_self', F-I), findall(X, ck_lv_t(B, r, e(P, Ref), X), Xs0), sort(Xs0, Xs1), ck_lv_kids(Xs1, Xs) ), UXs), ccl_scope_pop.
ck_lv_elem(T, E, T1, I) :- ( T = member(A, F) -> nonvar(A), ck_lv_elem(A, E, A1, I), T1 = member(A1, F) ; T = index(A, J), ck_lv_walked(A, E), \+ J == int(0) -> E = e(P, _), T1 = deref(id(P)), I = bin('+', A, J)
    ; ( T = index(A, _) ; T = deref(A) ), ck_lv_walked(A, E), E = e(P, _), A \== id(P) -> T1 = deref(id(P)), I = A ; T = arrow(A, F), ck_lv_walked(A, E), E = e(P, _), A \== id(P) -> T1 = arrow(id(P), F), I = A ).
ck_lv_walked(A0, e(P, no)) :- ck_strip_casts(A0, A), nonvar(A), ( A == id(P) -> true ; A = bin(Op, B, _), memberchk(Op, ['+', '-']) -> ck_lv_walked(B, e(P, no)) ; A = addr(index(B, _)) -> ck_lv_walked(B, e(P, no)) ; A =.. [F, B], memberchk(F, [postinc, preinc, postdec, predec]) -> B == id(P) ).
ck_lv_by(Q, Ref, e(P, _), X) :- nb_getval('$ck_lv_body', B), nb_getval('$ck_lv_bys', Ns), ( ( memberchk(Q, Ns) ; Ns = [_, _|_] ) -> X = alias ; nb_setval('$ck_lv_bys', [Q|Ns]), findall(Y, ck_lv_t(B, r, e(Q, Ref), Y), Ys0), nb_setval('$ck_lv_bys', Ns), sort(Ys0, Ys), member(Y, Ys), ck_lv_renamed(Y, Q, P, X) ).
ck_lv_renamed(X0, Q, P, X) :- compound(X0), X0 =.. [F, K0], memberchk(F, [in, kid]), !, atom_concat(Q, S, K0), atom_concat(P, S, K), X =.. [F, K].
ck_lv_renamed(K0, Q, P, K) :- atom(K0), \+ memberchk(K0, [alias, all, walk, deep]), !, atom_concat(Q, S, K0), atom_concat(P, S, K).
ck_lv_renamed(X, _, _, X).
ck_lv_number(T) :- nonvar(T), functor(T, F, _), memberchk(F, [member, arrow, index, deref, id, bin]), \+ ( ck_sub_term(Y, T), nonvar(Y), Y = cast(_, _) ), catch(ccl_type_of(T, Ty), _, fail), Ty \== unknown, catch(ccl_resolve_type(Ty, Ty1), _, fail), ccl_is_arith(Ty1).
%% ... C++: the object of a reference parameter by its name, `v = S{};' as `*v = S{};' and `t = move(v);' as `t = move(*v);' (1.6.214): the name was taken for another holder of the
%% object, so a caller's record that the function left with null fields was `owner leaked' or `owner overwritten while live' after the call
ck_lv_named(E, e(P, yes)) :- E == id(P).
ck_lv_taken(R, E, _) :- nonvar(R), R = move(V), ck_lv_named(V, E), !, fail.
ck_lv_taken(R, E, X) :- ck_lv_t(R, r, E, X).
%% ... a value that is returned, computed with, compared or read by a function that takes it as const goes to nobody that could free what it points to (1.6.214): context `t',
%% through an element, a star and an arrow. `T *end() { return v + n; }' over records that hold a pointer ended the caller's borrow of v, so `for (T *p = a.begin(); p != a.end();
%% ++p)' and a range-based for over the program's own container were `use of a borrow after a call that may replace its owner'
ck_lv_through(C, C1) :- ( memberchk(C, [n, t]) -> C1 = t ; C1 = r ).
%% ... but where the function that gets it keeps what a call gives of it, a pointer to what holds pointers that is not const
ck_lv_hands_out(F) :- nonvar(F), F = id(G), atom(G), catch(ccl_declared(G, T0), _, fail), catch(ccl_resolve_type(T0, fn(R, _, _)), _, fail), !, ( R = ref(_, PT) -> true ; catch(ccl_resolve_type(R, ptr(_, PT)), _, fail) ), \+ ck_const_type(PT), ck_carries_type(PT).
ck_lv_hands_out(_).
%% a chain of members from the parameter, by its key in the function's own walk; a C++ reference's is written with a dot
ck_lv_chain(arrow(E, F), P, no, K) :- E == id(P), atom(F), !, atomic_list_concat([P, '->', F], K).
ck_lv_chain(member(E, F), P, Ref, K) :- nonvar(E), atom(F), ( ( Ref == yes -> E == id(P) ; E == deref(id(P)) -> true ; E == index(id(P), int(0)) ) -> atomic_list_concat([P, '->', F], K) ; ck_lv_chain(E, P, Ref, K0), atomic_list_concat([K0, '.', F], K) ).
%% an argument: the parameter itself, by the callee's own facts; a field's address for a pointee that is const; a field for a C++ reference; any other is a value
ck_lv_arg(F, I, A, E, X) :- catch(ck_consumes(F, I), _, fail), !, ck_lv_t(A, w, E, X).   % what is freed or taken is no value: `free(p[i].name)' leaves the element's slot null (ck_hs_give/5)
ck_lv_arg(id(G), I, A0, E, X) :- nb_getval('$ck_lv_self', G-I), E = e(P, Ref), \+ ( nb_getval('$ck_lv_names', Ns), memberchk(G, Ns) ), ck_strip_casts(A0, A), ck_lv_again(A, P, Ref, X0), !, X0 \== none, X = X0.
ck_lv_arg(F, I, A0, e(P, Ref), X) :- ck_strip_casts(A0, A), ( A == id(P) -> true ; Ref == yes, A == addr(id(P)) ), !,
    ( ck_lv_known(F), ck_param_const_pointee(F, I) -> fail ; ck_lv_known(F), F = id(G), ccl_nm_get('$ck_leaves', G, Ls), memberchk(lv(I, Ss, _, _), Ls), Ss \== [] -> X = but(Ss) ; X = all ).
ck_lv_arg(F, I, A, E, X) :- E = e(P, _), ( ck_lv_walked(A, E) -> B = A ; ck_lv_elem(A, E, deref(_), B), ck_lv_known(F), ck_callee_params(F, Ps), ccl_nth(I, Ps, param(ref(_, _), _)) ), !, ( X = walk ; ck_lv_arg(F, I, id(P), E, X) ; ck_lv_t(B, n, E, X) ).   % ... an element, `clear(p + i)', `clear(p[i])'
ck_lv_arg(F, I, A0, e(P, Ref), _) :- ck_strip_casts(A0, A), nonvar(A), A = addr(B), ck_lv_chain(B, P, Ref, _), ck_lv_known(F), ck_param_const_pointee(F, I), !, fail.
ck_lv_arg(F, I, A, E, X) :- ck_lv_known(F), ( ck_param_const_pointee(F, I) -> true ; ck_callee_params(F, Ps), ccl_nth(I, Ps, param(PT, _)) -> catch(( ccl_resolve_type(PT, PT1), ccl_is_arith(PT1) ), _, fail) ; F = id(G), ck_c_library_name(G) ), !, ck_lv_t(A, n, E, X).   % ... of a function that frees nothing through it: a pointer to const, a number, printf's
ck_lv_arg(F, I, A, E, X) :- ( ccl_lang(cpp), ( \+ ck_lv_known(F) -> true ; ck_callee_params(F, Ps), ccl_nth(I, Ps, param(PT, _)), ( PT = ref(_, _) ; PT = rref(_, _) ) ) -> C = w ; C = r ), ck_lv_t(A, C, E, X).
%% ... THE FUNCTION ITSELF (1.6.214): `value(s, i, j, depth + 1)' and `size(t->left)' in a function that only reads were calls of who knows what, since a recursion has no facts of its own
%% yet. What the inner call does to the object is what this one does; and a part of it that is handed so, `kid(K)', is changed where the function changes any (ck_lv_kids/2)
ck_lv_again(A, P, Ref, none) :- ( A == id(P) ; Ref == yes, A == addr(id(P)) ), !.
ck_lv_again(A, P, Ref, kid(K)) :- ck_lv_chain(A, P, Ref, K).
ck_lv_kids(Xs0, Xs) :- ( member(X, Xs0), X \= kid(_), X \== walk -> findall(Y, ( member(Y0, Xs0), ( Y0 = kid(K) -> Y = in(K) ; Y = Y0 ) ), Ys), sort(Ys, Xs) ; findall(Y, ( member(Y, Xs0), Y \= kid(_) ), Xs) ).
%% a function by its name, which no parameter and no local of the body has taken
ck_lv_known(F) :- nonvar(F), F = id(G), atom(G), nb_getval('$ck_lv_names', Ns), \+ memberchk(G, Ns), catch(ccl_declared(G, T), _, fail), catch(ccl_resolve_type(T, fn(_, _, _)), _, fail).
%% the ends of the walk that is asked: what each finds in the parameters' own fields
ck_leave_end(Os) :- ( nb_current('$ck_leave_ends', Es), is_list(Es) -> nb_getval('$ck_borrowed', Bs), findall(K-S, ( member(K-S, Os), atom(K), memberchk(K, Bs) ), E), ( nb_current('$ck_ret_class', RC) -> true ; RC = other ), ( nb_current('$ck_ret_fields', RF) -> true ; RF = other ), nb_setval('$ck_leave_ends', [['$rc'-RC, '$rf'-RF|E]|Es]) ; true ).   % ... with the class of the result (ck_lv_roads/4)
%% ... AND A MEMBER THAT IS TIED TO AN OWN FIELD OF THE STRUCT NAMES MEMORY OF THAT FIELD WHERE THE STRUCT LEAVES THE FUNCTION'S SIGHT (1.6.214): `struct buf { own char *d; char *e tie d; };
%% void grow(struct buf *b) { free(b->d); b->d = malloc(8); }' left b->e in the freed block with no word, and the next function that was handed the struct read it, in every version. At
%% the function's end it is `not whole', where the field that it is tied to holds memory; so a call that replaces the field gives the member a borrow of the new one, which the caller
%% may read, and a struct whose member dangles is neither handed on nor given away by value
ck_complete_ties(Os, Form) :- nb_getval('$ck_ties', Ts), nb_getval('$ck_borrowed', Bs), ( member(K-R, Ts), memberchk(R, Bs), memberchk(K-dangling(_), Os), memberchk(R-live, Os) -> ck_fail(borrow_incomplete, K, Form) ; true ).
ck_ties_of(Fs, St, K, R) :- nb_getval('$ck_ties', Ts), member(K-R, Ts), memberchk(R, Fs), ck_state(St, K, dangling(_)), ck_state(St, R, live).
ck_ties_whole(Fs, St) :- ( ck_ties_of(Fs, St, K, R) -> ck_fail_dangling(K, R) ; true ).
ck_ties_kept(Fs, St0, St) :- findall(K-R, ck_ties_of(Fs, St0, K, R), KRs), ck_ties_kept_(KRs, St0, St).
ck_ties_kept_([], St, St).
ck_ties_kept_([K-R|KRs], St0, St) :- ck_set(St0, K, borrow(R), St1), ck_ties_kept_(KRs, St1, St).
ck_ties_arg(A0, Callee, I, St) :- ( nb_getval('$ck_ties', [_|_]), ck_by_address(A0, Callee, I, A), ck_replaced_base(A, St, K) -> ck_own_under(St, K, Fs), ck_ties_whole(Fs, St) ; true ).
ck_complete_owners([], _).
ck_complete_owners([N-S|Os], Form) :-
    ( S = un(freed, UM) -> atom_concat(U, '.$un', N), ck_key_root(N, UR), ( ck_is_param(UR) -> atomic_list_concat([U, '.', UM], UN), ck_fail(borrow_incomplete, UN, Form) ; true ) ; true ),   % (1.6.214)
    ( S \== shadow, ck_is_borrowed_field(N),\+ ck_is_dying_field(N), \+ memberchk(S, [live, null, array]) -> ck_fail(borrow_incomplete, N, Form) ; true ),
    ( ck_is_dying_field(N), \+ ( ccl_lang(cpp), sub_atom(N, 0, _, _, 'this->') ), memberchk(S, [live, partial]) -> ck_fail(owner_leaked, N, Form) ; true ),   % a drop frees what its object owns (0.262; in C++ too, 0.267: an instance's drop, whose dying parameter is no destructor's `this')
    ck_complete_owners(Os, Form).
%% C++ (M6): a constructor's `this' points at fresh storage -- its own fields
%% start unset, and must be live or null when it returns -- and a destructor's
%% at dying storage: its fields may be consumed and left, and the caller of a
%% destructor (delete, a scope's end) takes the object's own fields as moved.
%% The desugaring marks the pointee: ptr(_, base([fresh | dying], ...)).
ck_this_marker(T, M) :- ccl_resolve_type(T, ptr(_, base(Q, _))), memberchk(M, Q), !.
ck_dying_fields([], []).
ck_dying_fields([param(T, N)|Ps], Fs) :-
    ck_dying_fields(Ps, Fs0),
    ( N \== anon, ck_this_marker(T, dying), ck_pointee_fields(N, T, Fs1) -> ck_field_names(Fs1, Ns), append(Ns, Fs0, Fs) ; Fs = Fs0 ).
ck_field_names([], []).
ck_field_names([K-_|Fs], [K|Ns]) :- !, ck_field_names(Fs, Ns).
ck_field_names([K|Fs], [K|Ns]) :- ck_field_names(Fs, Ns).
ck_is_dying_field(N) :- nb_getval('$ck_dying_fields', Ds), memberchk(N, Ds).
ck_dying_param(Callee, I) :- ck_callee_params(Callee, Ps), ccl_nth(I, Ps, param(PT, _)), ck_this_marker(PT, dying).
ck_fresh_param(Callee, I) :- ck_callee_params(Callee, Ps), ccl_nth(I, Ps, param(PT, _)), ck_this_marker(PT, fresh).
%% ... whose own fields are live once the constructor ran, after every argument (1.6.214; [expr.call]/8): `Bag a(f(3));' was `owner live where a call may
%% throw, and no defer frees it: 'a.v'' in the call of f, which makes the argument before there is an object
ck_fresh_made([A|_], Callee, St0, St) :- ck_fresh_param(Callee, 1), ck_arg_base(A, K), ck_own_under(St0, K, Fs), Fs \== [], !, ck_set_all(St0, Fs, live, St1), ck_ctor_null_keys(Callee, K, Fs, Ns), ck_set_all(St1, Ns, null, St).
ck_fresh_made(_, _, St, St).
%% ... but those that the constructor leaves null on every road, which are null (1.6.214): `struct Node { own Node *next; Node() : next(nullptr) {} };' and
%% `k = new Node; k->next = move(head);' was `owner overwritten while live: 'k->next''. A field is so where every store of the constructor's into it is a null and
%% `this' stands nowhere but before a member: no other function is handed the object
ck_note_ctor_nulls(Units) :- ( ccl_lang(cpp) -> findall(F-Ns, ( ck_unit_item(Units, function(_, _, _, F, [param(PT, this)|_], _, B)), atom(F), B \== none, \+ ck_library_fn(F), catch(ck_this_marker(PT, fresh), _, fail), ck_ctor_nulls(B, Ns), Ns \== [] ), L) ; L = [] ),
    nb_setval('$ck_ctor_nulls', L).
ck_ctor_nulls(B, Ns) :- findall(N-V, ( ck_sub_term(X, B), nonvar(X), X = assign('=', A, R), nonvar(A), A = arrow(id(T), N), T == this, ( ck_null(R) -> V = null ; V = other ) ), Ws), memberchk(_-null, Ws),
    findall(x, ( ck_sub_term(X, B), X == id(this) ), As), findall(x, ( ck_sub_term(X, B), nonvar(X), X = arrow(T, _), T == id(this) ), Ms), length(As, Na), length(Ms, Na),
    findall(N, ( member(N-null, Ws), \+ memberchk(N-other, Ws), \+ ( ck_sub_term(X, B), nonvar(X), ( X = addr(arrow(T, N1)) ; X = assign(Op, arrow(T, N1), _), Op \== '=' ), T == id(this), N1 == N ) ), Ns0), sort(Ns0, Ns).
ck_ctor_null_keys(Callee, K, Fs, Ks) :- ( Callee = id(F), nb_current('$ck_ctor_nulls', L), memberchk(F-Ns, L) -> findall(K1, ( member(N, Ns), ( S = '->' ; S = '.' ), atomic_list_concat([K, S, N], K1), memberchk(K1, Fs) ), Ks) ; Ks = [] ).
%% the callee takes the argument by value (not by C++'s reference, which borrows); an unknown callee is taken to
ck_ref_parameter(Callee, I) :- ck_callee_params(Callee, Ps), ccl_nth(I, Ps, param(PT, _)), ( PT = ref(_, _) -> true ; PT = rref(_, _) ).
ck_param_by_value(Callee, I) :- ( ck_callee_params(Callee, Ps), ccl_nth(I, Ps, param(PT, _)) -> \+ PT = ref(_, _), \+ PT = rref(_, _) ; true ).
ck_arg_base(addr(id(K)), K) :- !.
ck_arg_base(addr(E), K) :- ck_path(E, K), !.                                   % &this->name, &p.name: the member's own fields
ck_arg_base(id(K), K).
ck_body_static(declaration(_, static, _, Vs), N) :- member(var(N, _, _), Vs), !.
ck_body_static(T, N) :- compound(T), T =.. [_|As], member(A, As), ck_body_static(A, N), !.
ck_param_names([], []).
ck_param_names([param(_, N)|Ps], Ns) :- ck_param_names(Ps, Ns0), ( N == anon -> Ns = Ns0 ; Ns = [N|Ns0] ).
ck_is_param(N) :- nb_getval('$ck_params', Ps), memberchk(N, Ps).
%% an own parameter is an owner, complete: its own fields are live; a struct
%% given by value with own fields owns those fields (the struct itself is not
%% freed); a plain pointer parameter is a BORROW of the caller's, tagged with
%% its own name: read, passed on and returned, never stored, freed or moved
ck_param_owners([], []).
ck_param_owners([param(T, N)|Ps], Os) :-
    ck_param_owners(Ps, Os0),
    (   N == anon -> Os = Os0
    ;   ck_own_type(T)
    ->  ck_var_fields(N, T, Fs), ck_field_states(Fs, complete, FOs),
        ( ck_is_pointer_type(T) -> append([N-live|FOs], Os0, Os) ; append(FOs, Os0, Os) )
    ;   ck_is_pointer_type(T) -> ( \+ ck_arr_ptr(N), ck_pointee_fields(N, T, Fs) -> ( ck_this_marker(T, fresh) -> Mode = garbage ; Mode = complete ), ck_field_states(Fs, Mode, FOs) ; FOs = [] ), append([N-borrow(N)|FOs], Os0, Os)
    ;   ccl_resolve_type(T, arr(_, _)) -> Os = [N-borrow(N)|Os0]
    ;   ck_var_fields(N, T, Fs), Fs \== [] -> ck_field_states(Fs, complete, FOs), append(FOs, Os0, Os)   % a struct by value with owners inside: theirs to consume (a moved string)
    ;   nb_current('$ck_ret_tie', RT), RT \== none, ck_carries_type(T), \+ ck_type_drop(T, _) -> ( ck_param_places(T, N, Ks), Ks \== [] -> ck_note_holder(N), findall(K-borrow(N), member(K, Ks), KOs), append(KOs, Os0, Os) ; Os = [N-borrow(N)|Os0] )   % a struct by value that carries a plain pointer, under a result's tie (1.6.236): it holds the caller's borrow, as a pointer is one -- `struct L f(struct L l, struct L m) tie l { return m; }' was taken
    ;   Os = Os0 ).
%% ... the plain pointers of a record of the program, by their keys, `m.n', `m.in.n' (1.6.236): a store into one replaces it alone. None of a record whose pointers have no such
%% key, a union's or an array's
ck_param_places(T, N, Ks) :- ccl_resolve_type(T, base(_, [struct(Tag, _)])), \+ ck_view_type(T), \+ ( ccl_lang(cpp), ( Tag == anon -> true ; atom(Tag), ck_library_class(Tag) ) ), ccl_members_of(T, Ms), ck_param_places_(Ms, N, Ks).
ck_param_places_([], _, []).
ck_param_places_([member(MT, F, _)|Ms], N, Ks) :- F \== '$vptr', ck_carries_type(MT), !, atom(F), F \== anon, atomic_list_concat([N, '.', F], K), ( ck_is_pointer_type(MT) -> Ks = [K|Ks1] ; ck_param_places(MT, K, K0), K0 \== [], append(K0, Ks1, Ks) ), ck_param_places_(Ms, N, Ks1).
ck_param_places_([_|Ms], N, Ks) :- ck_param_places_(Ms, N, Ks).
%% the ties of the parameters, in order: the fields' (a struct's members tied
%% to earlier members, in what an own or a plain pointer parameter points to,
%% or a struct given by value), then the parameter's own, to an earlier one
ck_param_ties([], _, St, St).
ck_param_ties([param(T, N)|Ps], Seen, St0, St) :-
    (   N == anon -> St2 = St0, Seen1 = Seen
    ;   ( ck_own_array_type(T) -> ck_fail(own_unbounded, N, param(N)) ; ck_type_rules(N, T, param(N)) ),
        (   ck_own_type(T) -> ck_var_ties(N, T, Ts)
        ;   ck_is_pointer_type(T) -> ( ck_pointee_ties(N, T, Ts) -> true ; Ts = [] )
        ;   ck_var_ties(N, T, Ts) ),
        ck_field_ties_(Ts, St0, St1),
        (   ccl_tie_of(T, Y) -> ( memberchk(Y, Seen) -> true ; ck_fail(tie_unknown, Y, param(N)) ), ck_var_tie(N, T, St1, St2)
        ;   St2 = St1 ),
        Seen1 = [N|Seen] ),
    ck_param_ties(Ps, Seen1, St2, St).
%% `own char *p': C's grammar puts the qualifier with the pointee, so an owner
%% is a pointer with own on itself or on what it points to
ck_own_type(ptr(Q, B)) :- ( memberchk(own, Q) ; B = base(Q2, _), memberchk(own, Q2) ), !.
ck_own_type(base(Q, _)) :- memberchk(own, Q), !.
ck_is_pointer_type(T) :- ccl_resolve_type(T, T1), T1 = ptr(_, P), \+ ccl_resolve_type(P, fn(_, _, _)), !.   % a FUNCTION pointer is code, never memory the check follows (0.100): `int (*f)(int) = c ? a : b' was a loose pointer
%% a type whose value carries a pointer: a pointer, an array of them, a struct
%% holding one at any depth -- what a borrow, or a tie, travels in
ck_carries_type(T) :- ccl_resolve_type(T, T1), ck_carries_(T1).
ck_carries_(memptr(_, _, _)) :- !, fail.
ck_carries_(ptr(_, F)) :- ccl_resolve_type(F, fn(_, _, _)), !, fail.                    % nor a pointer to a function                                            % a pointer to member is a code address or an offset, never an owner or a borrow (0.100: the ABI's `{ ptr, adj }' has a pointer field, which is not memory)
ck_carries_(ptr(_, _)) :- !.
ck_carries_(block(_, _)) :- !, fail.   % nor a block pointer (1.6.214): its record is the runtime's to copy and to release, `Block_copy(b)', and its captures are values of their own
ck_carries_(arr(_, E)) :- !, ck_carries_type(E).
ck_carries_(base(_, [struct(N, _)])) :- ccl_lang(cpp), ck_library_class(N), !, fail.   % A LIBRARY CLASS'S VALUE IS OPAQUE: its pointers are libc++'s own discipline, as its functions' bodies are (0.45) -- a map's iterator, `auto it = m.find(3)', holds a node pointer the safe part cannot follow and need not, since nothing here frees it
ck_carries_(T) :- ccl_members_of(T, Ms), member(member(MT, MN, _), Ms), MN \== '$vptr', ck_carries_type(MT), !.   % a class's TABLE POINTER is static storage, never memory the check follows (0.127): `V v = V();' of a polymorphic class was refused `untied'
%% A CLOSURE IS FOLLOWED AS A BORROW OF WHAT IT CAPTURES (0.100): its reference captures are `ref' members, which
%% `ck_carries_' does not count (a reference member is bound once and read through, and counting it refused every
%% closure's construction as a borrow stored), so the two places that make a value a borrow -- a declaration's
%% initializer and a return -- ask this test beside it. A closure that holds `&x' of a local and leaves the function
%% is borrow_escapes, where a dangling reference compiled and ran (the hole 0.59 named).
ck_borrowing_type(T) :- ck_carries_type(T), !.
ck_borrowing_type(T) :- ccl_lang(cpp), ck_closure_type(T), !.
ck_borrowing_type(T) :- ck_ref_record(T), !.
ck_borrowing_type(T) :- ck_holds_lib_borrow(T).
ck_closure_type(T) :- ccl_resolve_type(T, base(_, [struct(N, _)])), atom(N), atom_concat('lambda.', _, N), !.
%% A RECORD OF THE PROGRAM'S WITH A REFERENCE MEMBER HOLDS WHAT THE MEMBER IS BOUND TO (1.6.294; [dcl.ref]/5, [basic.stc.auto]): `struct S { int &r; }; S f() { int x = 3; return S{x}; }' was built, in a constructor's form
%% too, and the caller read a dead frame, where the same class over an `int *' was refused
ck_ref_record(T) :- ccl_lang(cpp), catch(ccl_resolve_type(T, R), _, fail), R = base(_, [struct(N, _)]), atom(N), \+ atom_concat('lambda.', _, N), \+ ck_library_class(N),
    ( ccl_nm_get('$ck_refrec', N, V) -> true ; ( ck_ref_record_in(R, 4) -> V = yes ; V = no ), ccl_nm_put('$ck_refrec', N, V) ), V == yes.
ck_ref_record_in(R, D) :- D > 0, D1 is D - 1, catch(ccl_members_of(R, Ms), _, fail), is_list(Ms), member(member(MT, _, _), Ms), nonvar(MT), ( ck_ref_typed(MT) -> true ; catch(ccl_resolve_type(MT, MR), _, fail), ( MR = arr(_, E) -> catch(ccl_resolve_type(E, MR1), _, fail) ; MR1 = MR ), MR1 = base(_, [struct(N, _)]), atom(N), \+ ck_library_class(N), ck_ref_record_in(MR1, D1) ), !.
ck_ref_typed(ref(_, _)).
ck_ref_typed(rref(_, _)).
%% ... the values that a list gives its reference members
ck_ref_item(T, Items, V) :- catch(( ccl_resolve_type(T, R), ccl_members_of(R, Ms0), ccl_initialized_members(Ms0, Ms) ), _, fail), nth0(I, Ms, member(MT, F, _)), ( nth0(I, Items, item([], V0)) -> true ; member(item([field(F)|_], V0), Items) ), nonvar(V0),
    ( ck_ref_typed(MT) -> ( V0 = init([item(_, V1)]) -> true ; V1 = V0 ), nonvar(V1), ck_lvalue_form(V1), V = V1 ; ( V0 = init(Is) ; V0 = compound_lit(_, init(Is)) ), ck_ref_record(MT), ck_ref_item(MT, Is, V) ).
ck_library_class(N) :- atom(N), catch(cpp_lib_class(N), _, fail).
ck_library_root(P) :- ccl_lang(cpp), atom(P), ccl_type_of(id(P), T), T \== unknown, catch(ccl_resolve_type(T, base(_, [struct(N, _)])), _, fail), ck_library_class(N).   % a borrow rooted at a local of a library class's type
%% A LIBRARY OBJECT THAT HOLDS BORROWS (0.216; the owner's decision of 0.190): an instance whose template arguments carry a
%% pointer, a reference or a closure -- `std::vector<int *>', `std::pair<int *, int>', an iterator over raw pointers, a map
%% of functions -- or a view or a holder of a callable by its nature (ck_lib_view/1). The safe part follows the borrows it
%% is handed (ck_lib_store/4) and the ones its value carries out (ck_borrows_from/3), as a closure's; its own memory stays
%% the library's (0.45's decision): a `std::string' or a `std::vector<int>' holds no borrow, and no rule of the owners asks
%% one, `ck_carries_/1' keeping a library class opaque, so a library object is never loose memory nor `untied'
ck_holds_lib_borrow(T) :- ccl_lang(cpp), catch(ccl_resolve_type(T, T1), _, fail), ck_holds_lib_borrow_(T1).
ck_holds_lib_borrow_(base(_, [struct(N, _)])) :- atom(N), ck_library_class(N), !, ck_lib_borrowing(N).
ck_holds_lib_borrow_(T) :- T = base(_, [struct(_, _)]), !, ccl_members_of(T, Ms), member(member(MT, MN, _), Ms), MN \== '$vptr', ck_holds_lib_borrow(MT), !.   % a class of the program's holding such an object by value: `struct S { std::vector<int *> v; }'
ck_holds_lib_borrow_(arr(_, E)) :- ck_holds_lib_borrow(E).
ck_lib_borrowing(N) :- atom_concat('$ck_lb:', N, K), ( nb_current(K, V) -> true ; nb_setval(K, no), ( ck_lib_borrowing_(N) -> V = yes ; V = no ), nb_setval(K, V) ), V == yes.   % `no' while it is asked: `struct Node { std::vector<Node> kids; }' asks itself
ck_lib_borrowing_(N) :- catch('$cpp_inst'(N, inst(T, Args)), _, fail), ( ck_lib_view(T) -> true ; member(A0, Args), ( memberchk(T, ['__bind', '__bind_r']), compound(A0), ( A0 = ref(_, A) ; A0 = rref(_, A) ) -> true ; A = A0 ), ck_lib_arg_carries(A) ), !.   % (std::bind keeps each argument by value, whatever the instance names, 1.6.288)
ck_lib_view(T) :- memberchk(T, [basic_string_view, span, reference_wrapper, function, move_only_function, copyable_function, function_ref, ref_view, mdspan]).
ck_lib_arg_carries(A) :- compound(A), catch(ccl_resolve_type(A, A1), _, fail), ck_lib_arg_carries_(A1).
ck_lib_arg_carries_(ptr(_, F)) :- !, \+ catch(ccl_resolve_type(F, fn(_, _, _)), _, fail).
ck_lib_arg_carries_(ref(_, _)) :- !.
ck_lib_arg_carries_(rref(_, _)) :- !.
ck_lib_arg_carries_(base(Q, [struct(M, Ms)])) :- atom(M), ( atom_concat('lambda.', _, M) -> true ; ck_library_class(M) -> ck_lib_borrowing(M) ; ck_carries_type(base(Q, [struct(M, Ms)])) -> true ; ck_holds_lib_borrow(base(Q, [struct(M, Ms)])) ).

%% the own fields of a variable: N->f under an own pointer to a struct, N.f in a
%% struct held by value; a member held by value opens its own fields too
%% (N.inner.f); an own pointer member is one field and stops there
ck_var_fields(N, T, Fs) :-
    ccl_resolve_type(T, T1),
    (   T1 = ptr(_, PT), ck_own_type(T), \+ ck_arr_ptr(N), ccl_members_of(PT, Ms) -> ck_member_fields(Ms, N, '->', Fs)
    ;   T1 = base(_, [struct(_, _)]), ccl_members_of(T1, Ms) -> ck_member_fields(Ms, N, '.', Fs)
    ;   Fs = [] ).
ck_member_fields([], _, _, []).
ck_member_fields([M|Ms], Base, Sep, Fs) :- M \= member(_, _, _), !, ck_member_fields(Ms, Base, Sep, Fs).   % a C++ class's methods, labels
ck_member_fields([member(MT, F, _)|Ms], Base, Sep, Fs) :-
    (   F == anon -> Fs = Fs1
    ;   atomic_list_concat([Base, Sep, F], K),
        (   ck_own_type(MT) -> Fs = [K|Fs1]
        ;   ck_own_array_type(MT) -> ck_note_array(K), Fs = [K|Fs1]
        ;   ccl_resolve_type(MT, MT1), MT1 = base(_, [struct(_, _)]), ccl_members_of(MT1, Sub) -> ck_member_fields(Sub, K, '.', Fs0), append(Fs0, Fs1, Fs)
        ;   Fs = Fs1 ) ),
    ck_member_fields(Ms, Base, Sep, Fs1).
ck_states([], _, []).
ck_states([K|Ks], S, [K-S|Ps]) :- ck_states(Ks, S, Ps).
%% the fields' states by how the struct was born: complete (a call, a move),
%% zeroed (calloc: null), garbage (malloc: unset); an own array is `array' or
%% refused, since the lowering drains it and garbage cannot be drained
ck_field_states([], _, []).
ck_field_states([K|Ks], Mode, [K-S|Ps]) :- ck_field_state(K, Mode, S), ck_field_states(Ks, Mode, Ps).
ck_field_state(K, Mode, S) :- ( ck_is_array_key(K) -> S = array ; Mode = made(Ns), sub_atom(K, _, 2, A, '->'), sub_atom(K, _, A, 0, N), memberchk(N, Ns) -> S = null ; Mode == garbage -> S = unset ; Mode == zeroed -> S = null ; S = live ).
%% ... a block that realloc grew out of a place that the state has no key of, `realloc(r->c, n)' over `struct row *r = &t->r[i]', holds what the old one's records did (1.6.214;
%% C17 7.22.3.5/3), which its new owner takes with it: they were garbage, and `r->c = move(c);' was `owner used before it was given anything: 'c->t''
ck_alloc_mode_at(E0, St, complete) :- ck_strip_casts(E0, call(id(realloc), [A0|_])), ck_strip_casts(A0, A1), ck_strip_move(A1, A), ck_hs_place(A, St, _), !.
ck_alloc_mode_at(E0, St, zeroed) :- ck_strip_casts(E0, call(id(realloc), [A0|_])), ck_strip_casts(A0, A1), ck_strip_move(A1, A), ( A = member(_, _) ; A = arrow(_, _) ), ck_path(A, K), ck_state(St, K, null), !.   % ... and a member's buffer that is null in the loop's first pass grows as it does in the next one
ck_alloc_mode_at(E, _, M) :- ck_alloc_mode(E, M).
ck_alloc_mode(call(id(F), _), garbage) :- memberchk(F, [malloc, realloc]), !.
ck_alloc_mode(call(id(calloc), _), zeroed) :- !.
ck_alloc_mode(cast(_, E), M) :- !, ck_alloc_mode(E, M).                              % C++'s new T is (T *) malloc(sizeof(T))
ck_alloc_mode(new(_, []), garbage) :- !.                                            % new T of a struct without a constructor: malloc's bytes
ck_alloc_mode(new_array(_, _), garbage) :- !.
ck_alloc_mode(alloc(M, _, _), Mode) :- !, ( M == garbage -> Mode = garbage ; Mode = zeroed ).   % a new-expression's block from its allocation function (0.202): its bytes as they are, or value-initialization's zero bytes
ck_alloc_mode(stmt_expr(block(Is)), made(Ns)) :- nb_current('$ck_ctor_nulls', L), L \== [], append(_, [expr(_, id(P))], Is), atom(P), sub_atom(P, 0, _, _, '$new'), ck_sub_term(X, Is), nonvar(X), X = call(id(F), [A|_]), A == id(P), memberchk(F-Ns, L), !.   % the fields that the constructor leaves null (1.6.214, ck_note_ctor_nulls/1)
%% ... a new-expression with no constructor to call (1.6.214; [expr.new]/19): `new S', `new S()' and `new S{}' are the allocation's bytes, and `new S{nullptr, 2}' has a null
%% where the list gives one or gives nothing. Each was complete, its fields live: `own S *h = new S{}; h->a = strdup("x");' was `owner overwritten while live'
ck_alloc_mode(stmt_expr(block([declaration(_, _, _, [var(P, _, A)])|Is])), M) :- atom(P), sub_atom(P, 0, _, _, '$new'), nonvar(A), A = alloc(_, _, _), append(Mid0, [expr(_, id(P))], Is), findall(I, ( member(I, Mid0), I \= eh_cleanup(_, _) ), Mid),
    ( Mid == [] -> ck_alloc_mode(A, M) ; ( Mid = [if(_, id(P), block(Ys), none)] -> findall(Y, ( member(Y, Ys), Y \= eh_cleanup(_, _) ), Mid1) ; Mid1 = Mid ), ck_new_nulls(Mid1, P, Ns), M = made(Ns) ), !.
ck_alloc_mode(_, complete).
%% the members that such a list leaves null: by their places; and where each is given its value alone, as the list of an aggregate whose members have initializers of their own is
%% made ([dcl.init.aggr]/5.1): `struct expr { int k; own expr *l = nullptr; };' and `e = new expr{k}; e->l = move(l);' was `owner overwritten while live'
ck_new_nulls([expr(_, assign('=', deref(id(P0)), compound_lit(T, init(Its))))], P, Ns) :- P0 == P, !, \+ ( member(I, Its), I \= item([], _) ), catch(ccl_members_of(T, Ms), _, fail),
    findall(N, ( nth1(K, Ms, member(_, N, _)), ( nth1(K, Its, item(_, V)) -> ck_null(V) ; true ) ), Ns).
ck_new_nulls(Ys, _, Ns) :- \+ ( member(X, Ys), \+ ( X = expr(_, assign('=', L, _)), nonvar(L), L = member(deref(id(_)), _) ) ), findall(N, ( member(expr(_, assign(_, member(_, N), V)), Ys), ck_null(V) ), Ns).
ck_set_fields(St0, Key, Mode, Form, St) :-
    ck_under_states(St0, Key, Ps),
    ( Mode == garbage, member(A-_, Ps), ck_is_array_key(A) -> ck_fail(array_unset, A, Form) ; true ),
    ck_set_fields_(Ps, Mode, St0, St).
ck_set_fields_([], _, St, St).
ck_set_fields_([K-S|Ps], Mode, St0, St) :-
    (   ck_is_array_key(K) -> ck_set(St0, K, array, St1)
    ;   ck_owner_state(S) -> ck_field_state(K, Mode, S1), ck_set(St0, K, S1, St1)
    ;   St1 = St0 ),
    ck_set_fields_(Ps, Mode, St1, St).

%% ---- own arrays ---------------------------------------------------------------------------
%% `own node *c[4]': the key is the array's (a local's name, a field's path,
%% listed in '$ck_arrays'), its state `array'; an element is index(Path, _)
ck_own_array_type(arr(_, ET)) :- !, ck_own_type(ET).                            % asked of every type the lowering meets: the shape first
ck_own_array_type(ptr(_, _)) :- !, fail.
ck_own_array_type(base(_, [S|_])) :- atom(S), !, fail.
ck_own_array_type(T) :- ccl_resolve_type(T, arr(_, ET)), ck_own_type(ET), !.
ck_const(E, N) :- ccl_const_eval(E, N), !.                          % a literal, an enumerator, a constant expression
ck_note_array(K) :- nb_getval('$ck_arrays', As), ( memberchk(K, As) -> true ; nb_setval('$ck_arrays', [K|As]) ).
ck_is_array_key(K) :- nb_getval('$ck_arrays', As), memberchk(K, As), \+ ck_hidden_array(K).
%% ... NOT A LOCAL'S OF ANOTHER TYPE THAT HIDES THE GLOBAL OF THE KEY (1.6.214; C17 6.2.1/4): over `static track<int> t;' the function of the
%% type macro's text that has a local `t' was refused, `a struct with an own array is not copied by value'
ck_hidden_array(K) :- nb_current('$ck_static_arrays', Ks), memberchk(K, Ks), ck_key_root(K, R0), ck_slot_key_root(R0, R), ck_is_local(R), ck_local_type(R, T), catch(ck_static_array_keys(R, T, As), _, fail), \+ memberchk(K, As), \+ ( nb_current('$ck_local_slots', Ls), memberchk(K, Ls) ).
ck_own_elem(index(A, _), K) :- ck_path(A, K), ck_is_array_key(K), \+ ck_plain_array_named(A).
ck_own_elem(E, K) :- ( E = id(_) ; E = member(_, _) ; E = scoped(_, _) ), ck_path(E, K), ck_static_slot(K), !.   % an own pointer of static storage: its own element (1.6.126)
ck_own_elem(E0, K) :- ck_slot_form(E0, E), ck_slot_path(E, K, _), sub_atom(K, _, _, _, '[]'), ck_static_slot(K), !.   % ... and an own field of an element of a global array of records (1.6.128, ck_slot_path/3)
%% AN OWN FIELD OF AN ELEMENT OF A GLOBAL ARRAY OF RECORDS IS AN OWN SLOT TOO (1.6.128; the record of 0.290 and 1.6.126): over
%% `struct V { own char *data; }; static struct V table[2];' a store over `table[0].data' freed nothing, so two stores
%% lost the first block, and `char *q = table[0].data; free(q);' was built, the element left with the freed pointer --
%% the field's value was new memory to the check. The fields of all the elements are one key, `table[].data', as an own
%% array's elements are one (0.307): the value of any is a borrow that a store into any, a free, a move and a call
%% that may store end
%% ... AND A RECORD OF STATIC STORAGE THAT HOLDS OWN SLOTS IS NOT COPIED WHOLE: `struct V v = table[0]; free(v.data);' was built, and
%% the element kept the pointer that the copy freed. The copy's field would own what the slot holds still, `slot_not_moved';
%% the program takes the field by move(), which empties the slot
%% ... AND SO IS ONE OF AN ELEMENT OF A LOCAL ARRAY OF RECORDS (1.6.214; C17 6.2.4/5): `struct V t[2]; t[0].data = strdup("ab"); ... free(t[0].data);'
%% was `a borrow consumed: 't'', where clang builds it. The fields of all the elements are one key, `t[].data', in state `array' where the array
%% is declared (ck_local_slots/4), as an own array's elements are: a store frees what the slot held, a free, a move and an own
%% parameter leave it null, and the lowering gives the array zeros where it has no initializer and frees what the slots hold where its
%% scope ends (library(ccl_ir)'s ir_slot_drains/3). A static local record or array of records has its slots so too, its storage never
%% ending. A class of C++ with a destructor of its own frees its fields itself, and a type with a drop is the drop's: neither has one
ck_slot_holder(R0, SK) :- ck_slot_form(R0, R), ck_slot_path(R, P, Root), \+ ck_is_param(Root), ( ck_is_local(Root) -> nb_current('$ck_local_slots', Ss) ; nb_current('$ck_static_slots', Ss) ; nb_current('$ck_local_slots', Ss) ),
    atom_concat(P, '.', Pre), member(SK, Ss), atom_concat(Pre, _, SK), !.
%% the slots of a place that a store of the whole object replaces
ck_slots_under(L0, Ks) :- ck_slot_form(L0, L), ck_slot_path(L, P, R), ( ck_is_param(R) -> fail ; ck_is_local(R) -> Ss = [] ; nb_current('$ck_static_slots', Ss) -> true ; Ss = [] ), ( nb_current('$ck_local_slots', Ls) -> true ; Ls = [] ),
    atom_concat(P, '.', Pre), findall(K, ( ( member(K, Ls) ; member(K, Ss) ), atom_concat(Pre, _, K) ), Ks), Ks \== [].
%% ... but moved whole, which empties its slots (1.6.214): `struct job t = move(a[i]); a[i] = move(a[j]); a[j] = move(t);'
ck_slots_moved(E, Ks) :- nonvar(E), ck_slot_holder(E, _), catch(ccl_type_of(E, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, base(_, [struct(_, _)])), _, fail), \+ ck_const_type(T), \+ ck_fields_destroyed(T), ck_slots_under(E, Ks).
%% ... nor is it handed or returned whole (1.6.214): the callee frees the field, `eat(g[1]); g[1].data = strdup("b");', and the store freed it again
ck_slot_whole(E, Form) :- compound(E), ck_slot_holder(E, SK), !, ck_slot_kind(SK, elem_not_moved, Kd), ck_fail(Kd, SK, Form).
ck_slot_whole(_, _).
%% `t->f' over an array t is `t[0].f', and `(t + i)->f' and `(*(t + i)).f' are `t[i].f' (C17 6.5.2.1/2, 6.5.3.2/4)
ck_slot_form(E, E) :- var(E), !.
ck_slot_form(member(X, F), member(Y, F)) :- !, ck_slot_form(X, Y).
ck_slot_form(index(X, I), E) :- nonvar(X), X = id(P), atom(P), nb_current('$ck_aslot_al', As), memberchk(P-N, As), !, ck_slot_at(id(N), I, E).
ck_slot_form(index(X, I), index(Y, I)) :- !, ck_slot_form(X, Y).
ck_slot_form(arrow(X, F), member(E, F)) :- ck_slot_elem(X, Y, I), !, ck_slot_at(Y, I, E).
ck_slot_form(deref(X), E) :- ck_slot_elem(X, Y, I), !, ck_slot_at(Y, I, E).
ck_slot_form(E, E).
%% ... a pointer to a record that holds the array names the record, `struct st *p = &s; p->v[1].name = NULL;', whose old value was lost with no word (1.6.214)
ck_slot_at(id(N), I, id(N)) :- I == int(0), catch(ccl_type_of(id(N), T), _, fail), T \== unknown, catch(ccl_resolve_type(T, base(_, [struct(_, _)])), _, fail), !.
ck_slot_at(Y, I, index(Y, I)).
ck_slot_elem(bin('+', X, I), Y, I) :- !, ck_slot_elem(X, Y, _).
ck_slot_elem(id(P), id(N), int(0)) :- atom(P), nb_current('$ck_aslot_al', As), memberchk(P-N, As), !.   % a local pointer that walks the array's elements (ck_local_arrays/1)
ck_slot_elem(X, Y, int(0)) :- catch(ccl_type_of(X, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, arr(_, _)), _, fail), ck_slot_form(X, Y).
%% the own slots of a local of the type T: an automatic one's under its arrays, a static one's every own field, each a key of the
%% array's one state. No fields of a class that destroys them, of a type that has a drop or beside an own array
ck_local_slots(N, T, St0, St) :- ck_slot_keys_of(N, T, Ks), Ks \== [], !, ck_states(Ks, array, Ps), ck_declare_all(St0, Ps, St), forall(member(K, Ks), ( ck_note_array(K), ck_note_local_slot(K) )).
ck_local_slots(_, _, St, St).
ck_slot_keys_of(N, T, Ks) :- atom(N), ( ck_is_static(N), ck_static_ended(T) -> true ; ck_slot_type(T) ), ( ck_is_static(N) -> ck_static_slot_keys(N, T, Ks0), Ks0 \== [N], Ks = Ks0 ; nb_current('$ck_fn', F), ck_aslots_of(F, Ns, _), memberchk(N, Ns), ck_static_slot_keys(N, T, Ks0), findall(K, ( member(K, Ks0), sub_atom(K, _, _, _, '[]') ), Ks) ).
%% ... A STATIC LOCAL OF A TYPE WHOSE DROP OR DESTRUCTOR FREES ITS FIELDS HAS ITS SLOTS TOO ([basic.stc.static]/1; 1.6.214): `static bag b;' over a class
%% that holds a vector, or an own pointer that its destructor frees, was `owner live where a call may throw, and no defer frees it' at the
%% registration of its destructor: no exit of the function ends the object, and no road of it owns the fields
ck_static_ended(T) :- ck_dropped_elem(T), !.
ck_static_ended(T) :- catch(ccl_resolve_type(T, T1), _, fail), ck_fields_destroyed(T1).
ck_slot_type(T) :- catch(ccl_resolve_type(T, T1), _, fail), ( T1 = arr(_, _) ; T1 = base(_, [struct(_, _)]) ), !, ck_owner_in_type(T1), \+ ck_own_array_in(T1), \+ ck_fields_destroyed(T1).
%% an own field in an element of an array that the type holds by value
ck_slots_in(T) :- catch(ccl_resolve_type(T, T1), _, fail), ( T1 = arr(_, _) -> true ; T1 = base(_, [struct(_, _)]), ccl_members_of(T1, Ms), member(member(MT, _, _), Ms), ck_owner_in_type(MT), \+ ck_own_type(MT), ck_slots_in(MT) ), !.
ck_own_array_in(T) :- catch(ccl_resolve_type(T, T1), _, fail), ( ck_own_array_type(T1) ; T1 = arr(_, ET), ck_own_array_in(ET) ; T1 = base(_, [struct(_, _)]), ck_has_own_array(T1) ), !.
ck_fields_destroyed(T) :- catch(ccl_resolve_type(T, T1), _, fail), ( T1 = arr(_, ET) -> ck_fields_destroyed(ET) ; ck_type_drop(T1, _) -> true ; T1 = base(_, [struct(C, _)]), ( ccl_lang(cpp), atom(C), catch(cpp_dtor(C, _), _, fail) -> true ; ccl_members_of(T1, Ms), member(member(MT, _, _), Ms), \+ ck_is_pointer_type(MT), ck_fields_destroyed(MT) ) ), !.
%% WHICH ONES (ck_local_arrays/1, before the walk): a free that the lowering makes is right where no pointer to a field's memory stands in two
%% places, so an automatic array has slots only where every use of it is one that the walk and the lowering read whole -- a field of an
%% element, `t[i].f', `t->f', `(t + i)->f'; the array, an element's address or a sum in a comparison; handed to a function of the unit whose
%% parameter is used so too, to a memset of zeros and to qsort, which moves the records about; a local pointer that takes such an
%% address at its every write, used the same way --, and no jump passes its declaration. An array with another use -- an element copied whole, its address stored or
%% handed to another unit's function, a memmove over the elements, which leaves a pointer twice -- is followed as it was before 1.6.214. In C alone
ck_local_arrays(Units) :- ccl_nm_open('$ck_aslots_of'), ccl_nm_open('$ck_unions_of'), nb_setval('$ck_lib_names', none), nb_setval('$ck_al_fns', none), nb_setval('$ck_al_good', []), nb_setval('$ck_aslot_al', []),
    (   ccl_lang(c) -> forall(( ck_unit_item(Units, function(_, _, _, F, Ps, _, B)), atom(F), B \== none, \+ ck_library_fn(F) ), ( ignore(ck_al_fn(F, Ps, B, Units)), ignore(ck_un_objects(F, B, Ps, Units)) )) ; true ).
ck_al_fn(F, Ps, B, Units) :-
    findall(N-T, ( ck_sub_term(D, B), nonvar(D), D = declaration(_, Sto, _, Vs), \+ memberchk(Sto, [static, extern, typedef]), is_list(Vs), member(var(N, T, _), Vs), atom(N), once(catch(( ck_slots_in(T), ck_slot_type(T) ), _, fail)) ), Cs0), sort(Cs0, Cs), Cs \== [],
    ( nb_getval('$ck_al_fns', none) -> findall(f(G, GPs, GB), ( ck_unit_item(Units, function(_, _, _, G, GPs, _, GB)), atom(G), GB \== none ), Fns), nb_setval('$ck_al_fns', Fns) ; true ),
    findall(N-As, ( member(N-T, Cs), ck_al_once(B, N), \+ ck_param_pos(Ps, N, 1, _), ck_al_jumps(B, N), catch(ccl_resolve_type(T, T1), _, fail), ( T1 = arr(_, ET) -> K = p(ET) ; K = s(T1) ), ck_al_names(B, Ps, [N-K], 6, S), ck_al(B, S), findall(P-N, ( member(P-_, S), P \== N ), As0), sort(As0, As) ), NAs), NAs \== [],
    findall(N, member(N-_, NAs), Ns), findall(X, ( member(_-As1, NAs), member(X, As1) ), Al), ccl_nm_put('$ck_aslots_of', F, al(Ns, Al)).
ck_aslots_of(F, Ns, Al) :- atom(F), ccl_nm_get('$ck_aslots_of', F, al(Ns, Al)).
ck_al_once(B, N) :- findall(x, ( ck_sub_term(X, B), nonvar(X), X = var(N1, _, _), N1 == N ), [_]).
%% no jump may pass the declaration, whose storage the lowering gives zeros: a label after it in its block has every goto to it there, no computed one
%% stands in the body, and a switch's own items do not hold it
ck_al_jumps(B, N) :- \+ ( ck_sub_term(X, B), nonvar(X), ( X = igoto(_, _) ; X = gnu_asm(_, ext(_, _, _, _, _, [_|_])) ; X = switch(_, _, block(Is)), member(D, Is), nonvar(D), D = declaration(_, _, _, Vs), member(V, Vs), nonvar(V), V = var(N, _, _) ) ),
    once(( ck_sub_term(X1, B), nonvar(X1), X1 = block(Is1), is_list(Is1), append(_, [D1|Post], Is1), nonvar(D1), D1 = declaration(_, _, _, Vs1), member(var(N1, _, _), Vs1), N1 == N )),
    \+ ( ck_sub_term(X2, Post), nonvar(X2), X2 = label(_, L, _), findall(x, ( ck_sub_term(G, B), nonvar(G), G = goto(_, L1), L1 == L ), Gs), findall(x, ( ck_sub_term(G, Post), nonvar(G), G = goto(_, L1), L1 == L ), Gs1), Gs \== Gs1 ).
%% the local pointers that take an address in the array, each write such an address or a null
ck_al_names(_, _, S, 0, S) :- !.
ck_al_names(B, Ps, S0, K, S) :- findall(P-p(ET), ( ck_al_write(B, P, W), \+ memberchk(P-_, S0), ck_al_ptr(W, S0, ET, _) ), New0), sort(New0, New),
    ( New == [] -> S = S0 ; \+ ( member(P-_, New), \+ ( \+ ck_param_pos(Ps, P, 1, _), ck_al_once(B, P) ) ), append(S0, New, S1), K1 is K - 1, ck_al_names(B, Ps, S1, K1, S) ).
ck_al_write(B, P, W) :- ck_sub_term(X, B), nonvar(X), ( X = var(P, _, W), atom(P) ; X = assign('=', L, W), nonvar(L), L = id(P), atom(P) ), nonvar(W), W \== none.
%% an address in the array, the type that it points to, and the indexes that it reads
ck_al_ptr(E, _, _, _) :- var(E), !, fail.
ck_al_ptr(id(N), S, T, []) :- atom(N), memberchk(N-p(T), S).
ck_al_ptr(bin(Op, A, I), S, T, [I|Is]) :- memberchk(Op, ['+', '-']), ck_al_ptr(A, S, T, Is), !, \+ ck_al_ptr(I, S, _, _).
ck_al_ptr(bin('+', I, A), S, T, [I|Is]) :- ck_al_ptr(A, S, T, Is).
ck_al_ptr(addr(E), S, T, Is) :- nonvar(E), ck_al_place(E, S, T, in, Is).
ck_al_ptr(E, S, T, Is) :- ( E = index(_, _) ; E = member(_, _) ; E = arrow(_, _) ), ck_al_place(E, S, T0, in, Is), catch(ccl_resolve_type(T0, arr(_, T)), _, fail).   % a row, an array member
ck_al_ptr(assign('=', L, R), S, T, Is) :- nonvar(L), L = id(P), atom(P), memberchk(P-p(T), S), ck_al_ptr(R, S, _, Is).
ck_al_ptr(assign(Op, L, I), S, T, [I]) :- memberchk(Op, ['+=', '-=']), nonvar(L), L = id(P), atom(P), memberchk(P-p(T), S).
ck_al_ptr(E, S, T, []) :- E =.. [F, L], memberchk(F, [preinc, predec, postinc, postdec]), nonvar(L), L = id(P), atom(P), memberchk(P-p(T), S).
%% a place in the array's own storage (in), or one that a pointer read out of it reaches (out)
ck_al_place(E, _, _, _, _) :- var(E), !, fail.
ck_al_place(id(N), S, T, in, []) :- atom(N), memberchk(N-s(T), S).
ck_al_place(deref(P), S, T, in, Is) :- ck_al_ptr(P, S, T, Is), !.
ck_al_place(index(P, I), S, T, in, [I|Is]) :- ck_al_ptr(P, S, T, Is), !.
ck_al_place(arrow(P, F), S, T, in, Is) :- ck_al_ptr(P, S, T0, Is), !, ck_al_member(T0, F, T).
ck_al_place(member(X, F), S, T, H, Is) :- ck_al_place(X, S, T0, H, Is), !, ck_al_member(T0, F, T).
ck_al_place(index(X, I), S, T, H, [I|Is]) :- ck_al_place(X, S, T0, H0, Is), !, ck_al_elem(T0, H0, T, H).
ck_al_place(deref(X), S, T, H, Is) :- ck_al_place(X, S, T0, H0, Is), !, ck_al_elem(T0, H0, T, H).
ck_al_place(arrow(X, F), S, T, H, Is) :- ck_al_place(X, S, T0, H0, Is), ck_al_elem(T0, H0, T1, H), ck_al_member(T1, F, T).
ck_al_member(T0, F, T) :- atom(F), catch(( ccl_resolve_type(T0, T1), ccl_members_of(T1, Ms) ), _, fail), memberchk(member(T, F, _), Ms).
ck_al_elem(T0, H0, T, H) :- catch(ccl_resolve_type(T0, T1), _, fail), ( T1 = arr(_, T) -> H = H0 ; T1 = ptr(_, T), H = out ).
ck_al_whole(T, H) :- H == in, \+ ck_own_type(T), ck_owner_in_type(T).
%% every use in a term is one of these
ck_al(T, _) :- \+ compound(T), !.
ck_al(id(N), S) :- !, \+ memberchk(N-_, S).
ck_al(E, _) :- functor(E, F, 1), memberchk(F, [sizeof, sizeof_type, alignof_type, alignof_expr, typeof, int, str]), !.
ck_al(var(_, _, none), _) :- !.
ck_al(var(N, _, I), S) :- atom(N), memberchk(N-p(_), S), !, ( ck_al_ptr(I, S, _, Is) -> ck_al_list(Is, S) ; I = init(_) -> ck_al(I, S) ; ck_null(I) ).
ck_al(expr(_, E), S) :- ck_al_ptr(E, S, _, Is), !, ck_al_list(Is, S).
ck_al(for(_, I, C, P, B), S) :- !, ck_al_void(I, S), ck_al_test(C, S), ck_al_void(P, S), ck_al(B, S).
ck_al(while(_, C, B), S) :- !, ck_al_test(C, S), ck_al(B, S).
ck_al(do(_, B, C), S) :- !, ck_al(B, S), ck_al_test(C, S).
ck_al(if(_, C, T, E), S) :- !, ck_al_test(C, S), ck_al(T, S), ck_al(E, S).
ck_al(bin(Op, A, B), S) :- memberchk(Op, ['==', '!=', '<', '>', '<=', '>=', '-', '&&', '||']), ( ck_al_ptr(A, S, _, _) ; ck_al_ptr(B, S, _, _) ), !, ck_al_test(A, S), ck_al_test(B, S).
ck_al(not(A), S) :- !, ck_al_test(A, S).
ck_al(assign('=', L, R), S) :- nonvar(L), L = id(P), atom(P), memberchk(P-p(_), S), !, ( ck_al_ptr(R, S, _, Is) -> ck_al_list(Is, S) ; ck_null(R) ).
ck_al(call(F, As), S) :- !, ck_al(F, S), ck_al_args(As, F, As, 1, S).
ck_al(move(E), S) :- nonvar(E), ck_al_place(E, S, T, H, Is), ck_al_whole(T, H), !, ck_al_list(Is, S).   % an element moved whole, which leaves its own fields null, and one stored whole, whose old ones are freed: a swap (1.6.214)
ck_al(assign('=', L, R), S) :- nonvar(L), nonvar(R), memberchk(R, [move(_), call(_, _), compound_lit(_, _)]), ck_al_place(L, S, T, H, Is), ck_al_whole(T, H), !, ck_al_list(Is, S), ck_al(R, S).
ck_al(addr(E), S) :- ck_al_place(E, S, T, H, Is), !, \+ ck_al_whole(T, H), \+ ( H == in, ck_own_type(T) ), ck_al_list(Is, S).
ck_al(E, S) :- ck_al_place(E, S, T, H, Is), !, \+ ck_al_whole(T, H), ck_al_list(Is, S).
ck_al(E, S) :- E =.. [_|As], ck_al_list(As, S).
ck_al_list([], _).
ck_al_list([A|As], S) :- ck_al(A, S), ck_al_list(As, S).
ck_al_void(E, S) :- compound(E), E = comma(A, B), !, ck_al_void(A, S), ck_al_void(B, S).
ck_al_void(E, S) :- ( compound(E), ck_al_ptr(E, S, _, Is) -> ck_al_list(Is, S) ; ck_al(E, S) ).
ck_al_test(E, S) :- ( compound(E), ck_al_ptr(E, S, _, Is) -> ck_al_list(Is, S) ; ck_al(E, S) ).
ck_al_args([], _, _, _, _).
ck_al_args([A|As], F, All, I, S) :-
    (   compound(A), ck_al_ptr(A, S, T, Is), ( ck_owner_in_type(T) -> \+ ck_own_type(T) ; A \= addr(_) ) -> ck_al_list(Is, S), F = id(G), atom(G), ck_al_taken(G, I, All)
    ;   ck_al(A, S) ), I1 is I + 1, ck_al_args(As, F, All, I1, S).
%% the function that takes it: a fill with zeros, the C library's sort, or one of the unit whose parameter has these uses alone, a recursion among them
ck_al_taken(memset, 1, [_, Z, _]) :- !, ck_null(Z).
ck_al_taken(qsort, 1, _) :- !.
ck_al_taken(G, I, _) :- nb_getval('$ck_al_good', Gd), ( memberchk(G-I-R, Gd) -> R == yes ; nb_setval('$ck_al_good', [G-I-yes|Gd]), nb_getval('$ck_al_fns', Fns), ( ck_al_param(G, I, Fns) -> true ; nb_getval('$ck_al_good', Gd1), findall(X-no, member(X-no, Gd1), Nos), nb_setval('$ck_al_good', [G-I-no|Nos]), fail ) ).   % a yes that a recursion took for granted is asked again
ck_al_param(G, I, Fns) :- memberchk(f(G, Ps, B), Fns), ck_param_type(Ps, I, PT), ccl_nth(I, Ps, P0), arg(2, P0, P), atom(P), ck_al_once_param(B, P), catch(ccl_resolve_type(PT, PT1), _, fail), ( PT1 = ptr(_, ET) ; PT1 = arr(_, ET) ), \+ ck_own_type(PT),
    ck_al_names(B, Ps, [P-p(ET)], 6, S), ck_al(B, S).
ck_al_once_param(B, P) :- \+ ( ck_sub_term(X, B), nonvar(X), X = var(P1, _, _), P1 == P ).
%% the slots of a local that an argument hands: its address, an element's, or the array itself, whose pointee holds owners
ck_handed_slots(A, St, Fs) :- nb_current('$ck_local_slots', [L|Ls]), catch(ccl_type_of(A, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, T1), _, fail), ( T1 = ptr(_, PT) ; T1 = arr(_, PT) ), !,
    ck_owner_in_type(PT), \+ ck_own_type(PT), ck_borrows_from(A, St, R), atom(R), findall(K, ( member(K, [L|Ls]), ck_key_root(K, R0), ck_slot_key_root(R0, R) ), Fs), Fs \== [], !.
%% ... AND THOSE OF AN OBJECT OF STATIC STORAGE THAT ITS ADDRESS HANDS (1.6.214): `static struct bag g; int *p = &g.v[0]; add(&g, 2); *p' over a struct that holds a
%% vector read the block that the callee's push may have moved; the fields that the callee's body leaves as they are stay (ck_lv_split/7)
ck_handed_static(A, Callee, I, St, Fs) :- ck_static_under(A, K, Fs0), ck_lv_split(Callee, I, K, St, Fs0, Fs, _), Fs \== [].
ck_static_under(addr(E), K, Fs) :- catch(ck_path(E, K), _, fail), atom(K), ck_key_root(K, R0), ck_slot_key_root(R0, R), ( ck_is_static(R) -> nb_current('$ck_local_slots', Ks) ; \+ ck_is_local(R), \+ ck_is_param(R), nb_current('$ck_static_arrays', Ks) ),
    atom_concat(K, '.', P), findall(X, ( member(X, Ks), sub_atom(X, 0, _, _, P) ), Fs), Fs \== [].
ck_slot_path(id(N), N, N) :- atom(N).
ck_slot_path(member(E, F), K, R) :- atom(F), ck_slot_path(E, K0, R), atomic_list_concat([K0, '.', F], K).
ck_slot_path(index(E, _), K, R) :- ck_slot_path(E, K0, R), atom_concat(K0, '[]', K).
%% A BLOCK'S ARRAY OF ANOTHER TYPE UNDER AN OWN ARRAY'S NAME IS NO OWN ARRAY (0.307): '$ck_arrays' names the function's
%% own arrays by their keys -- those at file scope among them --, and a local that hides one, `thing *slot[1];' in a
%% function over `static own thing *slot[2];', or in a block under a local own array's name, is known by its type: its
%% elements are plain slots. `slot[0] = &x;' over it was `a borrow stored where it cannot be followed'
ck_plain_array_named(A) :- catch(ccl_type_of(A, AT), _, fail), AT \== unknown, \+ ck_own_array_type(AT).
ck_has_array_under(St, K) :- ck_under_states(St, K, Ps), member(A-_, Ps), ck_is_array_key(A), !.
%% THE OWN ARRAYS OF STATIC STORAGE (0.307; the Ambitious session's finding 38): an own array at file scope, and an own
%% array member of an object at file scope held by value, at any depth, are own arrays as a local one is -- each its
%% key, the name or the path (`g.a'), listed once before the functions' walks (ck_static_arrays/0, '$ck_static_arrays')
%% and noted in each function's first frame in state `array' (ck_static_array_frame/2), unless a parameter takes the
%% name. An element is an own slot that its array holds: its value a borrow of the array, `move(slot[i])' the element
%% out, the slot nulled by the lowering; a consumer's argument and a store are a local array's. The check knew none of
%% them: an element's value was new memory (ck_kind/3's last clause), so an owner took it with no move and the store
%% that replaced it freed what the owner held -- `own thing *out = slot[0]; slot[0] = make(2);' was a double free --, a
%% plain local that read it was `plain pointer not consumed', and `move(slot[0])' was `move of a non-owner'
ck_static_arrays :- ccl_tab_list('$ccl_gscope', Es),
    findall(K, ( member(N-T, Es), atom(N), T \= fn(_, _, _), ck_static_array_keys(N, T, Ks), member(K, Ks) ), Ks0),
    findall(K, ( member(N-T, Es), atom(N), T \= fn(_, _, _), ck_static_slot_keys(N, T, Ks), member(K, Ks) ), Ss0), sort(Ss0, Ss), nb_setval('$ck_static_slots', Ss),
    append(Ks0, Ss, Ks1), sort(Ks1, Ks), nb_setval('$ck_static_arrays', Ks).
%% AN OWN POINTER OF STATIC STORAGE IS AN OWN ARRAY OF ONE ELEMENT (1.6.126; the owner's rule that the record of 0.290 and 0.307
%% asked for: a store over it frees its old value, as an own array's store does): a global's own pointer, an own pointer
%% member of a global held by value at any depth, and a static local's ('$ck_static_slots', '$ck_local_slots',
%% ck_static_slot/1) are keys in state `array' of each function's first frame, as the own arrays of static storage are
%% (0.307), and the place itself is the element (ck_own_elem/2). So its value is a borrow of it, which a store into it,
%% its free, its move and a call that may store into it end; a store takes an owner, a null or new memory and the
%% lowering frees what it held; `free(g)', `move(g)' and an own parameter take the pointer out and the lowering nulls
%% the slot; a borrow of it leaves a function only by its result's tie. Until 1.6.126 the check followed none of it:
%% `char *q = gbuf; use(q);' was `plain pointer not consumed: 'q'', `take(q)' over an own parameter left the global with
%% the pointer that `take' freed, `g = make(1); g = make(2);' lost the first block, `move(g)' was `move of a non-owner',
%% and a static local's `free(last)' was `owner used before it was given anything'
ck_static_slot_keys(N, T, [N]) :- ck_own_type(T), ck_is_pointer_type(T), \+ ck_own_array_type(T), !.
ck_static_slot_keys(N, T, Ks) :- catch(ccl_resolve_type(T, T1), _, fail), T1 = base(_, [struct(_, _)]), catch(ccl_members_of(T1, Ms), _, fail), !, ck_member_slot_keys(Ms, N, Ks).
ck_static_slot_keys(N, T, Ks) :- \+ ck_own_array_type(T), catch(ccl_resolve_type(T, arr(_, ET)), _, fail), !, atom_concat(N, '[]', B), ck_static_slot_keys(B, ET, Ks).   % an array of records: the elements' fields, one key each (1.6.128)
ck_static_slot_keys(_, _, []).
ck_member_slot_keys([], _, []).
ck_member_slot_keys([member(MT, F, _)|Ms], Base, Ks) :- atom(F), F \== anon, !, atomic_list_concat([Base, '.', F], K),
    ck_static_slot_keys(K, MT, K1), ck_member_slot_keys(Ms, Base, K2), append(K1, K2, Ks).
ck_member_slot_keys([_|Ms], Base, Ks) :- ck_member_slot_keys(Ms, Base, Ks).
%% the refusal's kind where the key is an own pointer of static storage, an own array's else: the words name what the program wrote
ck_slot_kind(K, elem_not_moved, slot_not_moved) :- ck_static_slot(K), \+ ck_auto_slot(K), !.
ck_slot_kind(K, result_untied, slot_untied) :- ck_static_slot(K), !.
ck_slot_kind(_, Kd, Kd).
ck_auto_slot(K) :- ck_key_root(K, R0), ck_slot_key_root(R0, R), ck_is_local(R).   % a slot of an automatic array's element is an own array's element in the words (1.6.214)
ck_static_slot(K) :- atom(K), nb_current('$ck_static_slots', Ss), memberchk(K, Ss), ck_key_root(K, R0), ck_slot_key_root(R0, R), \+ ck_is_param(R), \+ ck_is_local(R), !.
ck_static_slot(K) :- atom(K), nb_current('$ck_local_slots', Ls), memberchk(K, Ls).
ck_slot_key_root(R0, R) :- ( sub_atom(R0, B, _, _, '[') -> sub_atom(R0, 0, B, _, R) ; R = R0 ).   % `table[]' is table's
ck_body_static_slot(Body, N) :- ck_sub_term(D, Body), nonvar(D), D = declaration(_, Sto, _, Vs), Sto == static, memberchk(var(N, T, _), Vs), ck_own_type(T), ck_is_pointer_type(T), \+ ck_own_array_type(T), !.
ck_note_local_slot(N) :- ( nb_current('$ck_local_slots', Ls) -> true ; Ls = [] ), nb_setval('$ck_local_slots', [N|Ls]).
ck_static_array_keys(N, T, [N]) :- ck_own_array_type(T), !.
ck_static_array_keys(N, T, Ks) :- catch(ccl_resolve_type(T, T1), _, fail), T1 = base(_, [struct(_, _)]), ck_has_own_array(T1),
    ccl_members_of(T1, Ms), !, ck_member_array_keys(Ms, N, Ks).
ck_static_array_keys(_, _, []).
ck_member_array_keys([], _, []).
ck_member_array_keys([member(MT, F, _)|Ms], Base, Ks) :- F \== anon, !, atomic_list_concat([Base, '.', F], K),
    ck_static_array_keys(K, MT, K1), ck_member_array_keys(Ms, Base, K2), append(K1, K2, Ks).
ck_member_array_keys([_|Ms], Base, Ks) :- ck_member_array_keys(Ms, Base, Ks).
ck_static_array_frame(Names, SAs) :- ( nb_current('$ck_static_arrays', Ks) -> true ; Ks = [] ),
    findall(K-array, ( member(K, Ks), ck_key_root(K, R0), ck_slot_key_root(R0, R), \+ memberchk(R, Names) ), SAs),
    forall(member(K-_, SAs), ck_note_array(K)).
%% AN OWN RESULT IS NO ELEMENT THAT ITS ARRAY HOLDS STILL (0.307): `return slot[0];' from a function whose result is own
%% gave the caller an owner of what the array frees at its next store, a double free; `return move(slot[0]);' empties
%% the slot. A result that is no owner is a borrow of the array, as it was
ck_ret_truth(E) :- ( E = addr(_) ; E = id(_) ; E = member(_, _) ; E = arrow(_, _) ; E = index(_, _) ; E = deref(_) ), nb_getval('$ck_ret', Ret), catch(once(ccl_resolve_type(Ret, base(_, [B]))), _, fail), memberchk(B, ['_Bool', bool]), catch(ccl_type_of(E, T0), _, fail), T0 \== unknown, ccl_unref(T0, T1), catch(once(ccl_resolve_type(T1, T)), _, fail), ( T = ptr(_, _) ; T = arr(_, _) ), !.
ck_own_result_elem(E) :- ck_own_elem(E, K0), nb_getval('$ck_ret', Ret), ck_own_type(Ret), !, ck_slot_name(E, EN), ck_slot_kind(K0, elem_not_moved, Kd), ck_fail(Kd, EN, return(E)).
ck_own_result_elem(_).
%% A BORROW OF AN OWN ARRAY OF STATIC STORAGE LEAVES A FUNCTION ONLY BY ITS RESULT'S TIE (0.307): the caller takes an
%% untied pointer result for new memory -- `thing *peek(void) { return slot[0]; }' was `plain pointer not consumed' at
%% the caller's end, a word of no cause --; with `tie slot' after the parameters it is a borrow of the array there, which
%% a store into the array and a call that may store into it end. A result whose type carries no pointer is no borrow:
%% `int first(void) { return slot[0]->v; }' gives an int
ck_static_borrow_result(E, St) :- nb_getval('$ck_ret_tie', none), nb_getval('$ck_ret', Ret), \+ ck_own_type(Ret),
    ck_ref_as_ptr(Ret, RP), ck_carries_type(RP), ck_borrows_from(E, St, P), atom(P), ck_is_array_key(P), ( nb_current('$ck_static_arrays', SKs), memberchk(P, SKs) -> true ; ck_static_slot(P) ), !,   % a static local's slot too (1.6.126)
    ck_slot_kind(P, result_untied, Kd), ck_fail(Kd, P, return(E)).
ck_static_borrow_result(_, _).
%% A CALL THAT MAY STORE INTO AN OWN ARRAY OF STATIC STORAGE ENDS THE CALLER'S BORROWS OF ITS ELEMENTS (0.307): the callee
%% may free and replace an element, so after the call, its arguments read, what the caller borrowed of the array dangles,
%% as after a store -- `thing *b = slot[0]; refill(); b->v' read what refill's store freed, and was taken. A function
%% of the unit writes the arrays its body stores into, moves an element out of or hands an element of, and those of
%% the functions it calls ('$ck_static_writes', a fixpoint as the static results'); a call through a pointer writes
%% them all, and a function with no body in the unit -- the C library's -- none. A name that a parameter or a
%% declaration of the body hides is the function's own, not the array's: `int fill(void) { int slot[2]; slot[0] = 3;
%% ... }' writes no `slot' of the file's (ck_writes_in/4, which walks a block's items in their order)
ck_static_writes(Units) :- ( nb_current('$ck_static_arrays', SKs) -> true ; SKs = [] ), ck_extern_fns(Units, SKs),
    (   SKs == [] -> nb_setval('$ck_static_writes', [])
    ;   findall(F-w(Ds, Cs), ( ck_unit_item(Units, function(_, _, _, F, Ps, _, B)), atom(F),
                               ck_body_writes(Ps, B, SKs, Ds), ck_body_callees(B, Cs) ), Fns),
        findall(F-Ds, member(F-w(Ds, _), Fns), W0), ck_static_writes_close(Fns, SKs, W0, W), nb_setval('$ck_static_writes', W) ).
ck_body_writes(Ps, B, SKs, Ds) :- ( catch(ck_param_names(Ps, Hs0), _, fail) -> Hs = Hs0 ; Hs = [] ),
    findall(K, ck_writes_in(B, Hs, SKs, K), Ds0), sort(Ds0, Ds).
%% a key that a term writes, whose root no name hides that the walk met before it: a parameter, a declaration earlier
%% in the same list of items or of arguments -- a block's, a `for''s first part's -- but an `extern' one, which names
%% the file's
ck_writes_in(T, _, _, _) :- \+ compound(T), !, fail.
ck_writes_in([X|Xs], Hs, SKs, K) :- !, ck_writes_seq([X|Xs], Hs, SKs, K).
ck_writes_in(T, Hs, SKs, K) :- ck_elem_written(T, A), ( catch(ck_path(A, K), _, fail) -> true ; ck_slot_path(A, K, _) ), memberchk(K, SKs), ck_key_root(K, R0), ck_slot_key_root(R0, R), \+ memberchk(R, Hs).
ck_writes_in(T, Hs, SKs, K) :- T =.. [_|As], ck_writes_seq(As, Hs, SKs, K).
ck_writes_seq([X|Xs], Hs, SKs, K) :- ( ck_writes_in(X, Hs, SKs, K) ; ck_decl_names(X, Ns), append(Ns, Hs, Hs1), ck_writes_seq(Xs, Hs1, SKs, K) ).
ck_decl_names(declaration(_, Sto, _, Vs), Ns) :- Sto \== extern, !, findall(N, member(var(N, _, _), Vs), Ns).
ck_decl_names(_, []).
ck_elem_written(assign(_, index(A, _), _), A).
ck_elem_written(move(index(A, _)), A).
ck_elem_written(call(_, Args), A) :- member(Arg, Args), ck_strip_move(Arg, index(A, _)).
ck_elem_written(assign(_, L, _), L) :- nonvar(L), ( L = id(_) ; L = member(_, _) ).   % an own slot of static storage, the place itself (1.6.126): a store,
ck_elem_written(move(E), E) :- nonvar(E), ( E = id(_) ; E = member(_, _) ).            % a move out,
ck_elem_written(call(_, Args), E) :- member(Arg, Args), ck_strip_move(Arg, E0), nonvar(E0), ( E0 = addr(E) -> true ; E = E0 ), nonvar(E), ( E = id(_) ; E = member(_, _) ).   % a consumer's argument, and its address handed on
ck_body_callees(B, Cs) :- findall(C, ( ck_sub_term(call(F, _), B), ( F = id(G), atom(G) -> C = G ; C = '$pointer' ) ), Cs0), sort(Cs0, Cs).
ck_static_writes_close(Fns, SKs, W0, W) :-
    findall(F-Ks, ( member(F-w(Ds, Cs), Fns), findall(K, ( member(K, Ds) ; member(C, Cs), ck_callee_writes(C, W0, SKs, K) ), Ks0), sort(Ks0, Ks) ), W1),
    ( W1 == W0 -> W = W0 ; ck_static_writes_close(Fns, SKs, W1, W) ).
ck_callee_writes('$pointer', _, SKs, K) :- !, member(K, SKs).
ck_callee_writes(G, W0, _, K) :- memberchk(G-Ks, W0), !, member(K, Ks).
ck_callee_writes(G, _, _, K) :- nb_current('$ck_extern_fns', Fs), memberchk(G, Fs), !, nb_getval('$ck_extern_keys', Ks), member(K, Ks).   % another unit's function (1.6.128)
ck_callee_writes(G, _, SKs, K) :- \+ ( catch(ccl_gdeclared(G, T), _, fail), catch(ccl_resolve_type(T, fn(_, _, _)), _, fail) ), member(K, SKs).   % a variable: a pointer
%% A FUNCTION OF ANOTHER UNIT WRITES THE OWN ARRAYS AND OWN SLOTS OF STATIC STORAGE THAT IT CAN NAME (1.6.128): a function
%% that the program's own text declares -- the file's, a header's of the program -- and that no unit of the build
%% defines is another unit's, and what it can name is each own array and own slot of static storage whose root has
%% external linkage. A call of it ends the borrows of those, as a call of a function of the unit that stores into them
%% does (0.307): two units over one `own thing *slot[2];', the second storing into `slot[0]' in a function that the
%% first calls while it keeps a borrow of `slot[0]', built, and the run read the block that the store freed. A
%% library's function -- one that a library header declares, or the program under a name of the C library's -- names
%% none of the program's objects and writes none, and a `static' array is the unit's own
ck_extern_fns(_, []) :- !, nb_setval('$ck_extern_fns', []), nb_setval('$ck_extern_keys', []).
ck_extern_fns(Units, SKs) :-
    findall(F, ( ck_lib_item(Units, I), ck_proto_item(I, F) ), Ls0), sort(Ls0, Ls),   % the names that a library header declares
    findall(F, ( ck_own_item(Units, I), ck_proto_item(I, F), \+ memberchk(F, Ls), \+ ck_c_library_name(F) ), Fs0), sort(Fs0, Fs),   % one that a unit defines too is asked for its body's writes first (ck_static_writes_of/2)
    findall(R, ( ck_own_item(Units, declaration(_, Sto, _, Vs)), Sto \== static, member(var(R, T, _), Vs), atom(R), \+ ( nonvar(T), T = fn(_, _, _) ) ), Rs0), sort(Rs0, Rs),
    findall(K, ( member(K, SKs), ck_key_root(K, R0), ck_slot_key_root(R0, R), memberchk(R, Rs) ), Ks),
    nb_setval('$ck_extern_fns', Fs), nb_setval('$ck_extern_keys', Ks).
%% a C library function that the program declares itself, `int atoi(const char *);', is the library's still: a name that
%% a library header of the unit declares too (ck_lib_item/2), C++'s library functions, the driver's table of the
%% library's names (dr_lib_fn/3) and clang's library builtins (ccl_lib_builtin_fn/2)
ck_c_library_name(F) :- ( ck_library_fn(F) ; catch(dr_lib_fn(F, _, _), _, fail) ; catch(ccl_lib_builtin_fn(F, _), _, fail) ), !.
ck_proto_item(declaration(_, Sto, _, Vs), F) :- Sto \== static, member(var(F, T, _), Vs), atom(F), nonvar(T), T = fn(_, _, _).
ck_proto_item(function(_, Sto, _, F, _, _, B), F) :- Sto \== static, atom(F), B == none.
%% each item of the program's own text: the units' and their own headers', a container's at any depth
ck_own_item(Units, I) :- member(unit(Is), Units), ck_own_item_in(Is, I).
ck_own_item_in(Is, I) :- member(I0, Is),
    (   ck_item_container(I0, Js) -> ck_own_item_in(Js, I)
    ;   nonvar(I0), I0 = include(_, _, file(P, _, U)) -> catch(ccl_own_header(P), _, fail), ( U = unit(Js) ; U = partial(unit(Js), _, _) ), ck_own_item_in(Js, I)
    ;   I = I0 ).
%% each item of a library header that the units include, at any depth: a header that is not the program's own, and what it includes
ck_lib_item(Units, I) :- member(unit(Is), Units), ck_lib_item_in(Is, no, I).
ck_lib_item_in(Is, In, I) :- member(I0, Is),
    (   ck_item_container(I0, Js) -> ck_lib_item_in(Js, In, I)
    ;   nonvar(I0), I0 = include(_, _, file(P, _, U)) -> ( U = unit(Js) ; U = partial(unit(Js), _, _) ),
        ( In == yes -> In1 = yes ; catch(ccl_own_header(P), _, fail) -> In1 = no ; In1 = yes ), ck_lib_item_in(Js, In1, I)
    ;   In == yes, I = I0 ).
ck_static_writes_of(id(F), Ks) :- atom(F), nb_current('$ck_static_writes', W), memberchk(F-Ks0, W), !, Ks = Ks0.
ck_static_writes_of(id(F), Ks) :- atom(F), nb_current('$ck_extern_fns', Fs), memberchk(F, Fs), !, nb_getval('$ck_extern_keys', Ks).   % another unit's (1.6.128)
ck_static_writes_of(id(F), []) :- atom(F), catch(ccl_declared(F, T), _, fail), catch(ccl_resolve_type(T, fn(_, _, _)), _, fail), !.   % no body in the unit: a library's
ck_static_writes_of(_, Ks) :- ( nb_current('$ck_static_arrays', Ks0) -> Ks = Ks0 ; Ks = [] ).   % through a pointer
ck_static_replaced(_, St, St) :- \+ nb_current('$ck_static_arrays', [_|_]), !.   % no own array of static storage in the unit
ck_static_replaced(Callee, St0, St) :- ck_static_writes_of(Callee, Ks0), findall(K, ( member(K, Ks0), ck_is_array_key(K) ), Ks), Ks \== [], !, ck_dangle_all(St0, Ks, St), ck_note_replaced(Ks).
ck_static_replaced(_, St, St).
%% the rules a declared type must meet: an own pointer only where its owner is
%% named (never behind a plain pointer, never in an array without a constant
%% bound); a struct with an own array behind a pointer, never by value, and
%% with a tag
ck_type_rules(N, T, Form) :-
    ck_bounds_ok(T, N, Form), ck_release_known(T, N, Form),
    ccl_resolve_type(T, T1),
    (   T1 = ptr(_, PT) -> ck_array_struct_ok(PT, N, Form)
    ;   T1 = base(_, [struct(_, _)]) -> ( ck_has_own_array(T1) -> ck_fail(own_array_by_value, N, Form) ; true )
    ;   true ).
%% AN ARRAY OF OBJECTS THAT HAVE A DROP (0.262): a block's automatic one is dropped element by element, the last first,
%% where its scope ends (1.6.137; library(ccl_syntax)'s ccl_autodrop_vars/4), and a struct's array member by the struct's
%% drop; a static local's, an array's or one object's, after `main' (1.6.214, library(ccl_ir)'s ir_sdrops_note/3); a thread's, where
%% its thread ends (1.6.214, ir_tls_first/4)
ck_dropped_elem(T) :- ck_type_drop(T, _), !.
ck_dropped_elem(T) :- catch(ccl_resolve_type(T, R), _, fail), R = arr(_, ET), ck_dropped_elem(ET).
%% the drop of a type, as the program's symbol table has it: <tag>_drop, its one parameter a dying pointer (0.262); a
%% struct's that holds instances, `__ccl_drop_struct_<tag>' or `__ccl_drop_typedef_<name>' (1.6.137, 1.6.145;
%% library(ccl_syntax)'s ccl_sdrop_name/2)
ck_type_drop(T, D) :- catch(ccl_resolve_type(T, R), _, fail), R = base(_, [struct(Tag, _)]), atom(Tag),
    (   Tag \== anon -> ( atom_concat(Tag, '_drop', D) ; ccl_sdrop_name(struct(Tag), D) )
    ;   ccl_sdrop_typedef(T, N), ccl_sdrop_name(typedef(N), D) ),
    catch(ccl_declared(D, FT), _, fail), FT = fn(_, [param(PT, _)], _), ck_this_marker(PT, dying), !.
ck_bounds_ok(T, N, Form) :- ccl_resolve_type(T, T1), ck_bounds_ok_(T1, N, Form).
ck_bounds_ok_(arr(NE, ET), N, Form) :- !, ( ck_own_type(ET), \+ ck_const(NE, _) -> ck_fail(own_unbounded, N, Form) ; true ), ck_bounds_ok(ET, N, Form).
ck_bounds_ok_(ptr(_, ET), N, Form) :- !,
    ccl_resolve_type(ET, ET1),
    (   ( ET1 = ptr(_, _), ck_own_type(ET1) ; ck_own_array_type(ET1) ) -> ck_fail(own_unbounded, N, Form)
    ;   ( ET1 = ptr(_, _) ; ET1 = arr(_, _) ) -> ck_bounds_ok(ET1, N, Form)
    ;   true ).
ck_bounds_ok_(_, _, _).
ck_array_struct_ok(T, N, Form) :-
    ccl_resolve_type(T, T1),
    (   ck_has_own_array(T1)
    ->  ( T1 = base(_, [struct(anon, _)]) -> ck_fail(own_array_untagged, N, Form) ; true ),
        ccl_members_of(T1, Ms), ck_members_ok(Ms, [], Form)
    ;   true ).
%% a member's bound: a constant, or -- for the last member -- an earlier integer member
ck_members_ok([], _, _).
ck_members_ok([member(MT, F, _)|Ms], Seen, Form) :-
    (   ccl_resolve_type(MT, arr(NE, ET)), ck_own_type(ET), \+ ck_const(NE, _)
    ->  ( NE = id(B), memberchk(B-BT, Seen), ccl_is_integer(BT), Ms == [] -> true ; ck_fail(own_unbounded, F, Form) )
    ;   ck_bounds_ok(MT, F, Form) ),
    ( ccl_resolve_type(MT, MT1), MT1 = base(_, [struct(_, _)]) -> ck_array_struct_ok(MT1, F, Form) ; true ),
    ck_members_ok(Ms, [F-MT|Seen], Form).
%% answered once per tag: the lowering asks it of every struct in the symbol
%% table, the headers' too, and walks their members with a resolution each
ck_has_own_array(T) :-
    (   ccl_resolve_type(T, base(_, [struct(Tag, _)])), Tag \== anon
    ->  ccl_cached_named('$ck_oa:', Tag, V, ( ck_has_own_array_nocache(T) -> V = yes ; V = no )), V == yes
    ;   ck_has_own_array_nocache(T) ).
ck_has_own_array_nocache(T) :-
    ccl_members_of(T, Ms), member(member(MT, _, _), Ms),
    ( ck_own_array_type(MT) -> true ; ccl_resolve_type(MT, MT1), MT1 = base(_, [struct(_, _)]), ck_has_own_array(MT1) ), !.
ck_no_array_copy(St, K, Form) :- ( ck_has_array_under(St, K) -> ck_fail(own_array_by_value, K, Form) ; true ).
%% the tied fields of a variable, Key-TieKey in member order (a tie names an
%% earlier member, else tie_unknown): under an own pointer with `->', in a
%% struct by value with `.', a member held by value opened the same way
ck_var_ties(N, T, Ts) :-
    ccl_resolve_type(T, T1),
    (   T1 = ptr(_, PT), ck_own_type(T), ccl_members_of(PT, Ms) -> ck_member_ties(Ms, N, '->', [], Ts)
    ;   T1 = base(_, [struct(_, _)]), ccl_members_of(T1, Ms) -> ck_member_ties(Ms, N, '.', [], Ts)
    ;   Ts = [] ).
ck_pointee_ties(N, T, Ts) :- ccl_resolve_type(T, ptr(_, PT)), ccl_members_of(PT, Ms), ck_member_ties(Ms, N, '->', [], Ts).
ck_member_ties([], _, _, _, []).
ck_member_ties([member(MT, F, _)|Ms], Base, Sep, Seen, Ts) :-
    (   F == anon -> Ts = Ts1, Seen1 = Seen
    ;   atomic_list_concat([Base, Sep, F], K),
        (   ccl_tie_of(MT, Y) -> ( memberchk(Y, Seen) -> true ; ck_fail(tie_unknown, Y, member(F)) ), atomic_list_concat([Base, Sep, Y], YK), Ts = [K-YK|Ts0]
        ;   Ts = Ts0 ),
        (   ccl_resolve_type(MT, MT1), MT1 = base(_, [struct(_, _)]), ccl_members_of(MT1, Sub) -> ck_member_ties(Sub, K, '.', [], Sub1), append(Sub1, Ts1, Ts0)
        ;   Ts0 = Ts1 ),
        Seen1 = [F|Seen] ),
    ck_member_ties(Ms, Base, Sep, Seen1, Ts1).

%% the path an lvalue names: a, a.f, a->f, a->inner.f
ck_path(id(N), N) :- atom(N).
ck_path(deref(id(P)), K) :- atom(P), ck_released(P), !, atom_concat('*', P, K).   % a releaser's `*p' (1.6.126)
ck_path(scoped(_, N), N) :- atom(N).   % C++: a qualified name is its bare name, as ck_expr/3 and ck_borrows_from/3 read it -- `store::slot[0]' an own element of `namespace store { own thing *slot[2]; }' (0.307)
ck_path(member(id(R), F), K) :- ck_is_ref(R), !, ck_path(arrow(id(R), F), K).            % C++: r.f with r a reference is the referent's field, r->f
ck_path(member(deref(E), F), K) :- !, ck_path(arrow(E, F), K).                           % (*p).f IS p->f (C17 6.5.2.3/4; 0.303): it had no path, and a borrow of it none
ck_path(member(E, F), K) :- ck_path(E, B), atomic_list_concat([B, '.', F], K).
ck_path(arrow(E, F), K) :- ck_path(E, B), atomic_list_concat([B, '->', F], K).
ck_owner_path(St, E, K) :- ck_path(E, K), ck_is_owner(St, K).
%% the base of a path: `a' of `a.f', `a->f' of `a->f.g'
ck_base_path(K, B) :-
    atom(K), sub_atom(K, Bl, _, _, Sep), memberchk(Sep, ['.', '->']),
    \+ ( sub_atom(K, Bl2, _, _, Sep2), memberchk(Sep2, ['.', '->']), Bl2 > Bl ),
    sub_atom(K, 0, Bl, _, B).
%% the keys under a base: its fields, at any depth; the own ones among them
ck_under(st(Frs), Base, Keys) :- ck_under_states(st(Frs), Base, Ps), ck_keys(Ps, Keys).
ck_own_under(St, Base, Keys) :- ck_under_states(St, Base, Ps), ck_own_keys(Ps, Keys).
%% A KEY THAT AN INNER FRAME HOLDS HIDES THE SAME KEY OF AN OUTER ONE (0.287), as ck_state/3 reads the innermost: an object
%% with own fields declared in a block under the name of an outer one had the outer's fields under its base too, each key
%% twice, and its first value was `owner_overwritten' over the outer object's live field -- `vector<int> v' in a block
%% inside the scope of another `v' was refused at its declaration
ck_under_states(st(Frs), Base, Ps) :-
    atom_concat(Base, '.', P1), atom_concat(Base, '->', P2),
    findall(K-S, ( member(fr(Os, _), Frs), member(K-S, Os), atom(K), ( sub_atom(K, 0, _, _, P1) ; sub_atom(K, 0, _, _, P2) ) ), Ps0),
    ck_innermost(Ps0, [], Ps).
ck_innermost([], _, []).
ck_innermost([K-S|Ps], Seen, Out) :- ( memberchk(K, Seen) -> Out = Out1 ; S == shadow -> Out = Out1 ; Out = [K-S|Out1] ), ck_innermost(Ps, [K|Seen], Out1).   % a hidden key is no key (0.297, ck_shadow_outer/3)
ck_keys([], []).
ck_keys([K-_|T], [K|Ks]) :- ck_keys(T, Ks).
ck_own_keys([], []).
ck_own_keys([K-S|T], Ks) :- ( ck_owner_state(S) -> Ks = [K|Ks1] ; Ks = Ks1 ), ck_own_keys(T, Ks1).
ck_owner_state(S) :- memberchk(S, [live, moved, partial, null, unset]).
%% the base of a path is read when the path is
ck_base_use(id(_), St, St) :- !.
ck_base_use(member(E, _), St0, St) :- !, ck_base_read(E, St0, St).
ck_base_use(arrow(E, _), St0, St) :- !, ck_expr(E, St0, St).
ck_base_use(move(E), St0, St) :- !, ck_base_use(E, St0, St).
ck_base_use(_, St, St).
%% the base of a member read or written: its own state and its members' own keys, not what it holds whole (0.217)
ck_base_read(id(N), St, St) :- !, ( ck_state(St, N, S) -> ck_read(N, S) ; true ).
ck_base_read(member(E, F), St0, St) :- !, ck_base_read(E, St0, St), ( ck_path(member(E, F), K), ck_state(St, K, S) -> ck_read(K, S) ; true ).
ck_base_read(E, St0, St) :- ck_expr(E, St0, St).
ck_strip_move(move(E), E) :- !.
ck_strip_move(E, E).
%% a null constant
ck_null(int(0)).
ck_null(id('NULL')).
ck_null(cast(ptr(_, base(_, [void])), int(0))).                                  % NULL expanded: ((void *)0)
ck_null(int(0)).
ck_null(cast(_, E)) :- ck_null(E).
ck_null(nullptr).                                                                % C++
ck_null(comma(_, X)) :- ck_null(X).   % ... after a comma, and a call's of the null pointer's type (1.6.284): `int *p = t;' over `operator decltype(nullptr)()' was `plain pointer not consumed'
ck_null(call(F, _)) :- ccl_lang(cpp), F = id(N), atom(N), catch(ccl_declared(N, fn(R, _, _)), _, fail), ccl_nullptr_type(R).
ck_null(long(0)).
ck_null(uint(0)).
ck_null(ulong(0)).
ck_null(ccast(_, _, E)) :- ck_null(E).
ck_null(E) :- ccl_lang(c), ck_null_ice(E), catch(( ccl_const_eval(E, V), \+ ccl_nonice(E) ), _, fail), V == 0, !.   % C's integer constant expression of value 0 (1.6.196, 6.3.2.3/3): `int *p = 1 - 1;' in a function was `plain pointer not consumed', new memory
%% ... the forms that a constant expression takes, an enumerator's name among them (ccl_const_eval/2 asks the locals first)
ck_null_ice(E) :- nonvar(E), ( E = id(N) -> atom(N) ; functor(E, F, _), memberchk(F, [chr, bin, neg, pos, not, bitnot, cond]) ).
ck_minus_one(cast(T, X)) :- ( X == neg(int(1)) ; X == int(-1) ; X == neg(long(1)) ), catch(ccl_resolve_type(T, ptr(_, _)), _, fail), !.   % a pointer type's `(T)-1' (1.6.97, ck_null_test/3)
%% C++ (M6): the check sees a reference as the pointer it is -- a parameter a
%% borrow, a local bound to an lvalue a borrow of its address (an anchor, an
%% array's element); one bound to a call's result is not followed (no state)
%% The reference names of the function are '$ck_refs': a use of one as a
%% place is a use of what it refers to (`x = v' stores through, `&x' is the
%% pointer held), never a rebinding of the pointer.
ck_ref_params(Ps0, Ps) :- ck_ref_params_(Ps0, Ps, Names), nb_setval('$ck_refs', Names).
ck_ref_params_([], [], []).
ck_ref_params_([param(T0, N)|Ps], [param(T, N)|Ps1], Ns) :- !, ck_ref_as_ptr(T0, T), ( T \== T0 -> Ns = [N|Ns1] ; Ns = Ns1 ), ck_ref_params_(Ps, Ps1, Ns1).
ck_ref_params_([P|Ps], [P|Ps1], Ns) :- ck_ref_params_(Ps, Ps1, Ns).
ck_ref_as_ptr(ref(Q, T), ptr(Q, T)) :- !.
ck_ref_as_ptr(rref(Q, T), ptr(Q, T)) :- !.
ck_ref_as_ptr(T, T).
ck_ref_decl(N, T0, Init00, T, Init) :-
    (   ck_ref_as_ptr(T0, T), T \== T0
    ->  ck_xvalue_place(Init00, Init0), nb_getval('$ck_refs', Rs), nb_setval('$ck_refs', [N|Rs]),
        ( ck_lvalue_form(Init0) -> Init = addr(Init0) ; Init = none ), ck_ref_bind(N, Init0)
    ;   T = T0, Init = Init00,
        ( nb_getval('$ck_refs', Rs), memberchk(N, Rs) -> ccl_delete_one(Rs, N, Rs1), nb_setval('$ck_refs', Rs1) ; true ) ).
ck_is_ref(N) :- nb_getval('$ck_refs', Rs), memberchk(N, Rs).
ck_ref_lib_place(call(id(F), [addr(_)|_])) :- ccl_lang(cpp), atom(F), cpp_library_function(F), catch(ccl_declared(F, fn(R, _, _)), _, fail), ( R = ref(_, _) ; R = ptr(_, _) ), !.
ck_ref_lib_place(call(id(F), [A|_])) :- ccl_lang(cpp), atom(F), nonvar(A), A = id(_), cpp_library_function(F), catch(ccl_declared(F, fn(R, [P|_], _)), _, fail), ( R = ref(_, _) ; R = ptr(_, _) ), ( P = param(PT, _) ; P = param(PT, _, _) ), ( PT = ref(_, _) ; PT = ptr(_, _) ), !.   % `std::get<1>(m)', a structured binding's
ck_ref_lib_place(member(E, _)) :- nonvar(E), ck_ref_lib_place(E).
ck_ref_lib_place(deref(E)) :- nonvar(E), ck_ref_lib_place(E).
ck_ref_lib_place(arrow(E, _)) :- nonvar(E), ck_ref_lib_place(E).
%% A REFERENCE OWNS NOTHING THAT ITS SCOPE'S END COULD LEAK (1.6.196; [dcl.ref]): `int &g = p->k;' over a global pointer p, `for (int &x :
%% p->a)' and `const int &a = n::A;' of an enumerator were `plain pointer not consumed: 'g'', the pointer that the check has for
%% the reference taken for one to new memory; one bound to an object of a new-expression, `int &r = *new int;', holds it still
ck_ref_to_place(N, Init) :- ck_is_ref(N), \+ ( ck_sub_term(X, Init), compound(X), ck_new_memory_call(X) ).

%% A REFERENCE BOUND TO A MEMBER OF AN XVALUE BINDS THE MEMBER'S PLACE (1.6.152; [dcl.init.ref]/5.3, [expr.ref]/6.2): `double &&z =
%% std::move(a).val;', the desugaring's `move(a.val)', and `int &&k = static_cast<A &&>(a).k;' move nothing -- the first was `move of a
%% non-owner: 'a.val'' over a local and the second reference of two `plain pointer not consumed'
ck_xvalue_place(E, member(X1, F)) :- nonvar(E), E = member(X, F), !, ck_xvalue_object(X, X1).
ck_xvalue_place(E, P) :- nonvar(E), E = ccast(_, rref(_, _), X), nonvar(X), ck_lvalue_form(X), !, ck_xvalue_place(X, P).   % ... AND A SCALAR'S XVALUE, `std::move(s.v)', the desugaring's `static_cast<int &&>(s.v)' (1.6.155): its place is s.v, and `p = &r;' a borrow of s
ck_xvalue_place(E, E).
ck_xvalue_object(X, X) :- var(X), !.
ck_xvalue_object(ccast(_, rref(_, _), E), E1) :- !, ck_xvalue_object(E, E1).
ck_xvalue_object(member(X, F), member(X1, F)) :- !, ck_xvalue_object(X, X1).
ck_xvalue_object(E, E).
%% A PLACE'S TYPE WITH EACH REFERENCE ITS REFERENT (1.6.22): the check holds a local reference as the pointer it is, and the
%% desugared code reads the reference's name as its referent -- `int *&q = p; *q = 9;' is `deref(id(q))', a store into
%% arr[0], which the pointer's model typed as p itself, an `int *' slot given no owner, `no owner behind: '*q''
ck_ref_view(id(N), deref(id(N))) :- atom(N), ck_is_ref(N), !.
ck_ref_view(T, T) :- \+ compound(T), !.
ck_ref_view(T, T1) :- T =.. [F|As], ck_ref_view_l(As, As1), T1 =.. [F|As1].
ck_ref_view_l([], []).
ck_ref_view_l([A|As], [A1|As1]) :- ck_ref_view(A, A1), ck_ref_view_l(As, As1).
%% the place a local reference was bound to, the latest binding of the name first: where a library object reached
%% through it lives (ck_resolve/3, 0.216, 0.217)
ck_ref_bind(N, E) :- ( ck_mentions(E, N) -> true ; ( nb_current('$ck_ref_binds', Bs) -> true ; Bs = [] ), nb_setval('$ck_ref_binds', [N-E|Bs]) ).
ck_ref_bound(N, E) :- nb_current('$ck_ref_binds', Bs), memberchk(N-E, Bs).
ck_mentions(id(N), N) :- !.
ck_mentions(E, N) :- compound(E), E =.. [_|As], member(A, As), ck_mentions(A, N), !.
ck_lvalue_form(id(_)).
ck_lvalue_form(scoped(_, _)).
ck_lvalue_form(index(_, _)).
ck_lvalue_form(member(_, _)).
ck_lvalue_form(arrow(_, _)).
ck_lvalue_form(deref(_)).
ck_lvalue_form(E) :- ck_effect_place(E, P), ck_lvalue_form(P).   % C++: a comma over a place, an assignment, a prefix ++ or -- (1.6.13)
%% C++: THE PLACE THAT A COMMA, AN ASSIGNMENT OR A PREFIX ++ OR -- NAMES (1.6.13): the comma's right operand
%% ([expr.comma]/1), the assignment's left one ([expr.ass]/1), the step's operand ([expr.pre.incr]/1), through nested
%% ones. A reference bound to one, and an address taken of one, borrow that place, and the effect is walked with the
%% initializer; until 1.6.13 a reference bound to one had no initializer here (none), and `&(g(), b)' no source
ck_effect_place(comma(_, B), P) :- ccl_lang(cpp), ck_effect_inner(B, P).
ck_effect_place(assign(_, L, _), P) :- ccl_lang(cpp), ck_effect_inner(L, P).
ck_effect_place(preinc(E), P) :- ccl_lang(cpp), ck_effect_inner(E, P).
ck_effect_place(predec(E), P) :- ccl_lang(cpp), ck_effect_inner(E, P).
ck_effect_inner(E, P) :- ck_effect_place(E, P0), !, P = P0.
ck_effect_inner(E, E).
%% a value that lives as long as the program: a string literal, a global's
%% address, a global array or function used as a pointer
ck_static_value(str(_)) :- !.
ck_static_value(wstr(_)) :- !.
ck_static_value(u16str(_)) :- !.
ck_static_value(u32str(_)) :- !.
ck_static_value(u8str(_)) :- !.   % C23's and C++20's u8 literal (0.196)
ck_static_value(label_addr(_, _)) :- !.   % GNU's address of a label: code, which lives as long as the program (1.6.79)
ck_static_value(call(id(F), _)) :- memberchk(F, ['__builtin_return_address', '__builtin_frame_address', '__builtin_extract_return_addr', '__builtin_thread_pointer']), !.   % a code or a frame address, which nothing frees (1.6.81)
ck_static_value(E) :- ck_global_slot(E), !.   % a pointer read out of a plain slot of the program's global object (1.6.31, ck_global_slot/1)
ck_static_value(cast(_, E)) :- !, ck_static_value(E).
ck_static_value(ccast(_, _, E)) :- !, ck_static_value(E).
ck_static_value(addr(deref(E))) :- ck_static_value(E), !.   % `&*X' is X: a static compound literal's address (1.6.31)
ck_static_value(addr(E)) :- ( E = rtti(_) ; E = rtti_dyn(_) ), !.   % `&typeid(X)' (1.6.196; [expr.typeid]/1, /7): the std::type_info lives as long as the program, `const std::type_info *a; { a = &typeid(S); }' was `plain pointer not consumed'
ck_static_value(addr(E)) :- ( E = id(N) -> atom(N), ccl_func_name(N) ; ccl_literal_type(E, _) ), !.   % a literal's address, `char (*p)[4] = &"abc";', and the function's own name's (1.6.218; C17 6.4.5/6)
ck_static_value(addr(E)) :- ( E = arrow(P, _) ; E = index(P, _), \+ ck_array_typed(P) ), ck_static_value(P), !.   % `&p->k' and `&p[i]' of a pointer into static storage (1.6.214, ck_static_locals/4)
ck_static_value(addr(E)) :- ck_given_static(E), !.   % `struct L { int *q = &s; };' over its function's static s, which a static member function of the class gives (1.6.219, cpp_static_giver/3): `no owner behind'
ck_static_value(call(id(F), As)) :- ck_given_static(call(id(F), As)), catch(ccl_declared(F, fn(ref(_, T), _, _)), _, fail), catch(ccl_resolve_type(T, T1), _, fail), ( T1 = arr(_, _) -> true ; T1 = ptr(Q, _), \+ ( is_list(Q), memberchk(own, Q) ) ), !.   % ... an array, and a plain pointer read out of a static one, as out of a global's slot
ck_static_value(addr(E)) :- !, ck_storage_base(E, N), ck_is_global(N).
ck_static_value(id(N)) :- atom(N), nb_current('$ck_static_ptrs', L), L \== [], memberchk(N, L), !.   % (1.6.214, ck_static_locals/4)
ck_static_value(global_fn(_)) :- !.   % the file's function that a qualified name gives beside a local (1.6.34)
ck_static_value(id(N)) :- atom(N), nb_current('$ck_static_copies', L), memberchk(N, L), !.   % a local record copied from static storage (1.6.35, ck_note_static_copy/3)
ck_static_value(id(N)) :- !, ck_is_global(N), ccl_declared(N, T), ccl_resolve_type(T, T1), ( T1 = arr(_, _) ; T1 = fn(_, _, _) ), !.
ck_static_value(index(E, I)) :- !, ck_static_array_place(index(E, I)).   % a row of a static array, used as a pointer (0.297, ck_static_array_place/1)
ck_static_value(member(id(N), F)) :- atom(N), nb_current('$ck_static_copies', L), memberchk(N, L), catch(ccl_type_of(member(id(N), F), MT), _, fail), catch(ck_is_pointer_type(MT), _, fail), !.   % a pointer member of a local record copied from static storage (1.6.35, ck_note_static_copy/3)   % a function of the program whose every return is static storage (0.294, ck_static_results/1)
ck_static_value(member(E, F)) :- !, ck_static_array_place(member(E, F)).   % an array member of a static object (0.297)
ck_static_value(deref(E)) :- !, ck_array_typed(deref(E)), ck_static_value(E).   % `*table', the first row (0.297)
ck_static_value(E) :- ck_step_of(E, X), !, ck_static_value(X).
ck_static_value(bin('+', A, B)) :- ck_int_plus_ptr(A, B), !, ck_static_value(B).   % `2 + p', the pointer on the right (1.6.80)
ck_static_value(bin(Op, A, _)) :- memberchk(Op, ['+', '-']), !, ck_static_value(A).
ck_static_value(cond(_, A, B)) :- !, ck_static_value(A), ck_static_value(B).
ck_static_value(comma(_, B)) :- !, ck_static_value(B).
ck_static_value(assign('=', _, R)) :- !, ck_static_value(R).   % `v[0] = v[1] = "x"' (1.6.214; C17 6.5.16/3)
ck_static_value(call(id(F), _)) :- atom(F), ck_library_static(F), !.   % the C library's own static storage, and a source-location builtin's literal (0.201, ck_library_static/1)
ck_static_value(call(id(F), As)) :- atom(F), ck_lib_place_arg(F, I, static), ccl_nth(I, As, A), ck_null(A), !.   % the library's own storage where that argument is null (1.6.83, ck_lib_place_arg/3): `strtok(NULL, d)', `tmpnam(NULL)'
ck_static_value(call(id(F), As)) :- atom(F), ck_library_place(F, As, A), !, ck_static_value(A).   % a place in an argument's object (0.206, 1.6.83, ck_library_place/3): static where that is
ck_static_value(call(id(F), _)) :- atom(F), nb_current('$ck_static_fns', Fs), Fs \== [], memberchk(F, Fs), !.
ck_static_value(E) :- E = stmt_expr(block(_)), ccl_lang(cpp), ck_param_addr(E, P), P == null, !.   % a class's temporary whose pointers are all null, `It()' over `int *p = nullptr;' (1.6.294)
ck_static_value(call(id(F), Args)) :- ck_place_args(F, Args, As), member(A, As), ck_static_value(A), !.   % ... an address in a global object that it is handed
ck_static_value(call(id(F), As)) :- ccl_lang(cpp), atom(F), ( cpp_library_function(F) -> true ; ck_std_symbol(F) ),   % A POINTER TO CONST THAT A C++ LIBRARY FUNCTION RETURNS FROM NO POINTER ARGUMENT is the library's storage (0.138): libc++'s `locate_zone' answers a zone of the database it keeps for the whole run; a pointer to const cannot be freed, and what the function does is the library's discipline (its functions are not checked)
    catch(ccl_declared(F, fn(R, _, _)), _, fail), catch(ccl_resolve_type(R, ptr(_, base(Q, Sp))), _, fail), ( memberchk(const, Q) -> true ; As == [], ( ck_std_symbol(F) -> true ; Sp = [struct(CN, _)], ck_library_class(CN) ) ),   % ... and one to an object of a library class that a function of no argument answers (1.6.214): `std::pmr::new_delete_resource()'
    ( sub_atom(F, _, _, _, 'type_info.name.') -> true ; \+ ( member(A, As), A \== nullptr, ck_pointer_arg(A) ) ), !.
ck_static_value(stmt_expr(block(Is))) :- ck_block_static_place(Is), !.   % A STATEMENT EXPRESSION WHOSE VALUE IS A PLACE OF ITS OWN STATIC LOCAL (1.6.36, below)
ck_static_value(stmt_expr(block(Is))) :- ck_static_complit(Is), !.   % A STATIC COMPOUND LITERAL, the reader's static local of an unnamed object (1.6.31, ck_static_complit/1)
ck_static_value(stmt_expr(block(Is))) :- append(_, [expr(_, id(N))], Is), atom(N), atom_concat('$at', _, N), member(declaration(_, _, _, Vs), Is), memberchk(var(N, _, I), Vs), !, I \== none, ck_static_value(I).   % A PLACEMENT NEW IN STATIC STORAGE (1.6.214): `B *b = new (buf) B;' of a B with a constructor over the file's or a static local's buffer was `plain pointer not consumed'
ck_static_value(stmt_expr(B)) :- ck_block_value(B, E), !, ck_static_value(E).   % a block of declarations alone, then its value (1.6.22, ck_block_value/2)
%% A STEP'S VALUE IS THE POINTER'S (1.6.214; C17 6.5.2.4/2, 6.5.3.1/2): `int *q = p++;', `char *start = ++s + 1;' and `q = (*pp)++;' borrow what the pointer does; each was `plain
%% pointer not consumed' in every version
ck_step_of(E, X) :- compound(E), ( E = postinc(X) ; E = postdec(X) ; E = preinc(X) ; E = predec(X) ), !.
ck_given_static(call(id(F), _)) :- atom(F), sub_atom(F, _, _, _, '.$st_'), !.
ck_given_static(index(E, _)) :- ck_given_static(E).
ck_given_static(member(E, _)) :- ck_given_static(E).
ck_pointer_arg(addr(_)) :- !.
ck_pointer_arg(A) :- catch(ccl_type_of(A, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, T1), _, fail), ( T1 = ptr(_, _) ; T1 = arr(_, _) ), !.
%% A FILL OF AN OBJECT WITH OWNERS WRITES OVER THEM (0.297): `memset(&x, v, n)' over an object that holds an own pointer,
%% or over an own pointer, is no read of it: an owner that holds memory is `owner_overwritten', what it held lost, and
%% each other is null after a fill of zero (garbage, unset, after another value). It was a call that read x:
%% `memset(&h, 0, sizeof h)' over a live `h.items.data' was built, and its buffer lost; and C++'s value-initialization
%% of a member, `: items()', the desugaring's `memset' over a constructor's member not yet given anything, was
%% `owner_unset'
ck_fill_keys(St, K, Ks) :- ck_own_under(St, K, Fs), ( ck_is_owner(St, K) -> Ks = [K|Fs] ; Ks = Fs ).
ck_fill_over([], St, _, _, St).
ck_fill_over([K|Ks], St0, S, Form, St) :- ck_state(St0, K, Cur), ( memberchk(Cur, [live, partial]) -> ck_fail(owner_overwritten, K, Form) ; ck_set(St0, K, S, St1) ), ck_fill_over(Ks, St1, S, Form, St).
%% A ROW OF A STATIC ARRAY, AND AN ARRAY MEMBER OF A STATIC OBJECT, ARE STATIC STORAGE (0.297): an lvalue of an array
%% type, used as a pointer, is the address of its first element (C17 6.3.2.1/3), in the storage of the object it is
%% part of -- `table[i]' of `static unsigned char table[2][3]', `words[i][1]' of a static array of three bounds, `cfg.name'
%% of a static struct, `*table'. Each was a pointer read out of a slot (ck_loaded_value/1), which a free and an own slot
%% take: `unsigned char *row = table[i]; free(row);' and `char *p = cfg.name; free(p);' were built and aborted in
%% `free', and `own unsigned char *o = table[1];' was `owner leaked' where `borrow_stored' is the words. A global's object
%% or a static local's is the storage (ck_storage_base/2 through members and array indexes, ck_is_global/1); a place
%% behind a pointer is not, the pointer's target unknown
ck_static_array_place(E) :- ck_array_typed(E), catch(ck_storage_base(E, N), _, fail), ck_is_global(N), !.
ck_array_typed(E) :- catch(ccl_type_of(E, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, arr(_, _)), _, fail).
%% A POINTER THAT THE C LIBRARY ANSWERS FROM ITS OWN STATIC STORAGE (C17 7.11.1.1, 7.11.2.1, 7.22.4.6, 7.24.6.2, 7.27.3; 0.201):
%% `getenv', `setlocale', `localeconv', `strerror', `asctime', `ctime', `gmtime' and `localtime' answer an object the library
%% keeps for the whole run, which a later call may overwrite and the program never frees, as a string literal is; and
%% clang's `__builtin_FILE()', `__builtin_FILE_NAME()' and `__builtin_FUNCTION()' answer a literal (the lowering's
%% ir_call/4). Each was fresh memory to the check, `plain pointer not consumed'. `cwrap.c', `srcbuiltins.c'.
ck_library_static(F) :- memberchk(F, [getenv, setlocale, localeconv, strerror, asctime, ctime, gmtime, localtime, '__builtin_FILE', '__builtin_FILE_NAME', '__builtin_FUNCTION']), !.
%% ... AND POSIX'S AND GLIBC'S FUNCTIONS THAT ANSWER THEIR OWN STORAGE (1.6.83; POSIX's readdir, getpwuid, getgrgid, inet_ntoa,
%% strsignal, nl_langinfo, ttyname, gethostbyname, dlerror, dlsym, getlogin, gai_strerror, tsearch and kin; glibc's
%% `__errno_location', `sigdescr_np', `strerrorname_np' and kin): an entry the library keeps -- a directory's record until
%% the next readdir, a node of the tree that tsearch builds, errno's thread's slot, a symbol's address -- which the
%% program never frees. Each was new memory to the check, and the plain local that took it `plain pointer not consumed'
ck_library_static(F) :- memberchk(F, [readdir, readdir64, getpwuid, getpwnam, getpwent, getgrgid, getgrnam, getgrent, getlogin, inet_ntoa, strsignal,
    nl_langinfo, nl_langinfo_l, ttyname, gethostbyname, gethostbyname2, gethostbyaddr, gethostent, getservbyname, getservbyport, getservent,
    getprotobyname, getprotobynumber, getprotoent, getnetbyname, getnetbyaddr, getnetent, dlerror, dlsym, dlvsym, gai_strerror, hstrerror,
    strerror_l, sigdescr_np, sigabbrev_np, strerrorname_np, strerrordesc_np, l64a, ecvt, fcvt, secure_getenv, tsearch, tfind, tdelete,
    '__errno_location', getmntent, ptsname, crypt, getusershell, getpass, ether_ntoa]), !.
%% ... AND THE REST OF GLIBC'S (1.6.214), from every function of its headers with a pointer result: the locale's names and tables, the
%% entries of the databases, `sbrk's old break, and the state that `initstate' and `setstate' leave, the caller's own from before
ck_library_static(F) :- memberchk(F, [bindtextdomain, bind_textdomain_codeset, textdomain, gnu_get_libc_version, gnu_get_libc_release, uselocale,
    getutent, getutid, getutline, getutxent, getutxid, getutxline, pututline, pututxline, getspnam, getspent, fgetspent, sgetspent, getsgnam, getsgent,
    fgetsgent, sgetsgent, fgetpwent, fgetgrent, getaliasbyname, getaliasent, getfsent, getfsfile, getfsspec, getrpcbyname, getrpcbynumber, getrpcent,
    getttyent, getttynam, getdate, hsearch, initstate, setstate, seed48, sbrk, ether_aton, qecvt, qfcvt, re_compile_pattern, crypt_gensalt,
    crypt_preferred_method, '__ctype_b_loc', '__ctype_tolower_loc', '__ctype_toupper_loc', '__h_errno_location', '__res_state']).
%% A FUNCTION OF THE PROGRAM WHOSE EVERY RETURN IS STATIC STORAGE ANSWERS NO NEW MEMORY (0.294): a pointer into a static
%% table (`return table + i', `return &table[i]'), a string literal, a global's or a static local's address, a pointer
%% that a global's plain slot holds, a null, a conditional of two such, or a call of another such function. Its call was
%% fresh memory to the check, and the plain local that took it `plain pointer not consumed': `const int *p = row(2);'
%% over `static const int *row(int i) { return table + i; }' (`f15.c' of the Ambitious session's twelfth phase), which
%% clang builds. The functions are found before the walk, over the program's own functions with a plain pointer result
%% and no tie: all of them at first, then each that has a return of something else taken away, until none is (a call
%% of one that stays answers static storage, or never returns). Each return is asked as a caller's value is
%% (ck_static_value/1, ck_loaded_value/1), in a scope over the unit's where the function's parameters and locals are
%% declared, its static and extern locals marked static ('$ck_statics') -- a name that a block of the function declares
%% plain is the call's own wherever another block declares it static. A function that returns a parameter's pointer or
%% another local's, `malloc''s, or a static one on one road and new memory on another, stays fresh: its result is the
%% caller's to give back, or the function's to tie
ck_static_results(Units) :- ck_tie_fields(Units), nb_setval('$ck_static_fns', []), nb_setval('$ck_param_places', []),
    findall(r(F, Ps, Es, Vs-B), ( ck_unit_item(Units, function(_, _, Ret, F, Ps, _, B)), atom(F), \+ ck_library_fn(F),
        \+ ccl_tie_of(Ret, _), ck_static_result_type(Ret),
        findall(E, ( ck_sub_term(return(L, E), B), integer(L) ), Es), Es \== [], ck_body_vars(B, Vs) ), Cs),
    Cs = [_|_], !, nb_setval('$ck_sr_cs', Cs), findall(F, member(r(F, _, _, _), Cs), Fs0), sort(Fs0, Fs), nb_setval('$ck_static_fns', Fs), ck_static_results_close(Cs), ck_param_places(Cs).
ck_static_results(_).
%% ... BUT AN ARRAY MEMBER OF WHAT A PARAMETER POINTS TO IS A PLACE IN THE CALLER'S OBJECT, NO SLOT'S VALUE (1.6.214; C17 6.3.2.1/3): `static char *at(struct
%% arena *a, int n) { return a->buf + n; }' was taken for a read of a slot, whose pointer nothing ends, and `char *q = at(a, 3); free(a); q[0]' was built. The
%% call's value borrows what the argument does ('$ck_param_places', F-Js)
ck_param_places(Cs) :- nb_getval('$ck_static_fns', Fs),
    findall(F-Js, ( member(r(F, Ps, Es, Vs-_), Cs), memberchk(F, Fs), findall(J, ck_param_place_of(Ps, Vs, Es, J), Js0), sort(Js0, Js), Js \== [] ), L0),
    findall(F-[J], ( member(r(F, Ps, Es0, Vs-B), Cs), \+ memberchk(F, Fs), ck_local_recs(Es0, Vs, B, Es), ck_param_addr_of(Ps, Vs, Es, J) ), L1), append(L0, L1, L), nb_setval('$ck_param_places', L).
%% ... AND A FUNCTION WHOSE EVERY RETURN IS AN ADDRESS IN THE OBJECT OF ONE PARAMETER, OR A NULL, GIVES A BORROW OF IT (1.6.214; [expr.unary.op]/3, C17 6.5.3.2/3): `const cfg *get() const {
%% return &c; }', `const S *end() const { return this + 1; }' and `static int *val(struct s *p) { return &p->v; }' gave new memory to their callers, `plain pointer not consumed', where no caller
%% may free it. A pointer parameter returned as it is stays the caller's to give back or the function's to tie, as the memory may be new; `this' is an object's
ck_param_addr_of(Ps, Vs, Es, J) :- ccl_scope_push, ( catch(ccl_declare_params(Ps), _, fail) -> true ; true ), forall(member(v(N, _, T), Vs), ccl_declare(N, T)),
    ( catch(( findall(P, ( member(E, Es), ck_param_addr(E, P) ), Qs), length(Es, N1), length(Qs, N1) ), _, fail) -> true ; Qs = [] ), ccl_scope_pop, findall(Q, ( member(Q, Qs), Q \== null ), Rs), sort(Rs, [P1]), nth1(J, Ps, param(_, P1)), \+ memberchk(v(P1, _, _), Vs), !.
ck_param_addr(E, null) :- ck_null(E), !.
%% ... AND A RECORD MADE OF SUCH ADDRESSES, OF NULLS AND OF WHAT CARRIES NO POINTER, in a list, by a constructor or in a local of the function (1.6.294): `struct it first(struct l *x) { return (struct it){&x->a}; }' and an
%% own container's `It begin() { return It{&a}; }' gave `no owner behind: 'b'' to `struct it b = first(&x);' and to a range-for, where `x->arr' was taken
ck_param_addr('$vals'(Vs), P) :- !, ck_param_addr_vals(Vs, null, P).
ck_param_addr(compound_lit(T, init(Is)), P) :- !, \+ ck_is_pointer_type(T), ck_param_addr_items(Is, null, P).
ck_param_addr(stmt_expr(block(Is)), P) :- append(Is0, [expr(_, id(N))], Is), atom(N), atom_concat('$tmp', _, N), findall(A, ( member(expr(_, I), Is0), ( I = call(id(_), [addr(id(N0))|As]), N0 == N, member(A, As) ; I = assign('=', member(id(N0), _), A), N0 == N ) ), Vs), !, ck_param_addr_vals(Vs, null, P).
ck_param_addr(cast(_, E), P) :- !, ck_param_addr(E, P).
ck_param_addr(ccast(_, _, E), P) :- !, ck_param_addr(E, P).
ck_param_addr(bin(Op, A, _), P) :- memberchk(Op, ['+', '-']), !, ck_param_addr(A, P).
ck_param_addr(id(this), this) :- !.
ck_param_addr(cond(_, A, B), P) :- !, ( ck_param_addr(A, PA) -> true ; ck_loaded_value(A), PA = null ), ( ck_param_addr(B, PB) -> true ; ck_loaded_value(B), PB = null ), ( PA == null -> P = PB ; PB == null -> P = PA ; PA == PB, P = PA ).
ck_param_addr(addr(X), P) :- nonvar(X), ck_param_part(X, P), !.
ck_param_addr(call(id(F), [A|_]), P) :- ccl_lang(cpp), atom(F), nonvar(A), A = addr(X), nonvar(X), ck_library_fn(F), ck_lib_look(F), ck_param_part(X, P), !.   % ... and what a library object of the argument's gives to look at, `It(head.get())' over a std::unique_ptr member
%% a library's member function that gives its object's own place: a const one, or one of these
ck_lib_look(F) :- sub_atom(F, _, 2, 0, '.c'), !.
ck_lib_look(F) :- member(M, ['.data.', '.front.', '.back.', '.begin.', '.end.', '.at.', '.op.index.', '.find.']), sub_atom(F, _, _, _, M), !.
ck_param_addr_items([], P, P).
ck_param_addr_items([item(_, V)|Is], P0, P) :- ( V = init(Js) -> ck_param_addr_items(Js, P0, P1) ; ck_param_addr_val(V, P0, P1) ), ck_param_addr_items(Is, P1, P).
ck_param_addr_vals([], P, P).
ck_param_addr_vals([V|Vs], P0, P) :- ( V = init(Is) -> ck_param_addr_items(Is, P0, P1) ; ck_param_addr_val(V, P0, P1) ), ck_param_addr_vals(Vs, P1, P).
ck_param_addr_val(V, P0, P) :- ( ( ck_param_addr(V, P1) -> true ; ck_array_part(V, P1) ) -> ( P1 == null -> P = P0 ; P0 == null -> P = P1 ; P1 == P0, P = P0 ) ; catch(ccl_type_of(V, T), _, fail), T \== unknown, \+ catch(ck_carries_type(T), _, true), P = P0 ; ck_loaded_value(V), P = P0 ).   % (a pointer read out of a slot is no new memory: `const T *t = this; while (t->kid) t = t->kid; return t;')
%% ... a local record that is returned, by the values that it and its members are given; one whose address is taken is not told
ck_local_recs([], _, _, []).
ck_local_recs([E0|Es0], Vs, B, [E|Es]) :- ( E0 = id(R), atom(R), member(v(R, none, T), Vs), \+ ck_own_type(T), \+ ( ck_sub_term(A, B), compound(A), A = addr(id(R0)), R0 == R ),
        findall(V, ( ck_sub_term(X, B), compound(X), ( X = var(R0, _, V), R0 == R, V \== none ; X = assign('=', L, V), ck_rec_part(L, R) ), \+ ck_self_step(V, R) ), Gs), Gs \== [] -> E = '$vals'(Gs) ; E = E0 ), ck_local_recs(Es0, Vs, B, Es).
%% ... and a step from where the local is stays in the object (1.6.294): `auto *p = &r; while (*p && (*p)->k != k) p = &(*p)->l; return p;', the slot of a tree over std::unique_ptr or plain nodes, gave `plain pointer not consumed' to its caller
ck_self_step(V, R) :- nonvar(V), ck_strip_casts(V, V1), V1 = addr(X), ck_self_root(X, R).
ck_self_root(X, R) :- nonvar(X), ( X = id(R0) -> R0 == R ; ( X = arrow(Y, _) ; X = member(Y, _) ; X = deref(Y) ; X = index(Y, _) ; X = addr(Y) ; X = cast(_, Y) ; X = ccast(_, _, Y) ) -> ck_self_root(Y, R) ; X = call(id(F), [Y|_]), atom(F), ck_library_fn(F), ck_lib_look(F) -> ck_self_root(Y, R) ).
ck_rec_part(X, R) :- nonvar(X), ( X = id(R0) -> R0 == R ; X = member(Y, _) -> ck_rec_part(Y, R) ).
%% the arguments that such a call's result is a place in the object of
ck_place_args(F, Args, As) :- atom(F), nb_current('$ck_param_places', L), L \== [], memberchk(F-Js, L), catch(ccl_declared(F, fn(_, Ps, _)), _, fail),
    findall(A, ( member(J, Js), ccl_nth(J, Args, A0), ( ccl_nth(J, Ps, param(PT, _)), ( PT = ref(_, _) ; PT = rref(_, _) ) -> A = addr(A0) ; A = A0 ) ), As).
ck_param_place_of(Ps, Vs, Es, J) :- ccl_scope_push, ( catch(ccl_declare_params(Ps), _, fail) -> true ; true ), forall(member(v(N, _, T), Vs), ccl_declare(N, T)),
    findall(P, ( member(E, Es), ck_array_part(E, P) ), Qs), ccl_scope_pop, nth1(J, Ps, param(_, P1)), memberchk(P1, Qs), \+ memberchk(v(P1, _, _), Vs).
ck_array_part(cast(_, E), P) :- !, ck_array_part(E, P).
ck_array_part(ccast(_, _, E), P) :- !, ck_array_part(E, P).
ck_array_part(cond(_, A, B), P) :- !, ( ck_array_part(A, P) ; ck_array_part(B, P) ).
ck_array_part(bin(Op, A, B), P) :- !, memberchk(Op, ['+', '-']), ( ck_array_part(A, P) ; Op == '+', ck_array_part(B, P) ).
%% ... and of a class that a constructor or its members make of such a place, a container's own iterator (1.6.214): `It begin() { return It(e); }' was `no owner behind: '$it_3''
ck_array_part(stmt_expr(block(Is)), P) :- !, member(expr(_, I), Is), ( I = assign('=', _, V) ; I = call(id(_), [_|As]), member(V, As) ), ck_array_part(V, P).
ck_array_part(compound_lit(_, I), P) :- !, ck_array_part(I, P).
ck_array_part(addr(E), P) :- !, nonvar(E), ck_param_part(E, P).   % ... and of the address of a part that is no array (1.6.294): `struct it b0(struct l *x) { return (struct it){&x->a}; }' was `no owner behind: 'b'' at `struct it b = b0(&x);', where `x->arr' was taken
ck_array_part(init(Items), P) :- !, member(item(_, V), Items), ck_array_part(V, P).
ck_array_part(E, P) :- ck_param_part(E, P), catch(ccl_type_of(E, T), _, fail), catch(ccl_resolve_type(T, arr(_, _)), _, fail).
ck_param_part(id(P), P) :- atom(P), catch(ccl_declared(P, T), _, fail), ( T = ref(_, _) ; T = rref(_, _) ), !.   % C++'s reference parameter
ck_param_part(arrow(id(P), _), P) :- atom(P).
ck_param_part(deref(id(P)), P) :- atom(P).
ck_param_part(member(E, _), P) :- ck_param_part(E, P).
ck_param_part(index(id(P), _), P) :- atom(P), !.
ck_param_part(index(E, _), P) :- ck_param_part(E, P), catch(ccl_type_of(E, T), _, fail), catch(ccl_resolve_type(T, arr(_, _)), _, fail).
%% the results that 0.294's rule asks: a plain pointer, AND A RECORD THAT CARRIES ONE (1.6.35): `struct tok pick(int i)
%% { return toks[i]; }' over a static table of records with a `const char *' each, and a function that returns a global
%% record, answered a value with no owner behind, `no owner behind: 't'' at `struct tok t = pick(1);'. A record with an
%% own member takes its own members' road at the caller (ck_fill/6), whatever its call answers
ck_static_result_type(Ret) :- catch(ck_is_pointer_type(Ret), _, fail), !, \+ ck_own_type(Ret).
ck_static_result_type(Ret) :- catch(ck_carries_type(Ret), _, fail).
%% A LOCAL RECORD COPIED FROM STATIC STORAGE HOLDS STATIC POINTERS (1.6.35; ck_note_static_copy/3): a record that
%% carries a pointer and has no own member (one with an own member takes ck_fill/6's road), declared or assigned from a global's object, an element or a member of one (a
%% static local's too), from a call of a function whose every return is such (ck_static_results/1), or from another such
%% local, holds in its pointer members what the static object holds -- `struct tok t = toks[1]; free((char *) t.s);' was
%% built, a pointer read out of a plain slot, and aborted in free; it is `a borrow consumed' now. A pointer member alone:
%% an array member is the local's own storage. Any other value assigned to the local takes it off
ck_note_static_copy(N, T, V) :- atom(N), catch(ck_carries_type(T), _, fail), \+ catch(ck_is_pointer_type(T), _, fail), nb_current('$ck_static_copies', L0), !,
    delete(L0, N, L1), ( ck_static_record_value(V) -> L = [N|L1] ; L = L1 ), nb_setval('$ck_static_copies', L).
ck_note_static_copy(_, _, _).
ck_static_record_value(V) :- ck_strip_casts(V, V1),
    (   V1 = call(id(F), _) -> atom(F), nb_current('$ck_static_fns', Fs), memberchk(F, Fs)
    ;   V1 = id(M), atom(M), nb_current('$ck_static_copies', L), memberchk(M, L) -> true
    ;   catch(ck_storage_base(V1, G), _, fail), ck_is_global(G) ), !.
ck_static_results_close(Cs) :- nb_getval('$ck_static_fns', S0),
    findall(F, ( member(r(F, Ps, Es, Vs-B), Cs), memberchk(F, S0), nb_setval('$ck_sr_fn', F), \+ ck_returns_static(Ps, Es, Vs, B) ), Out),
    ( Out == [] -> true ; findall(F, ( member(F, S0), \+ memberchk(F, Out) ), S1), nb_setval('$ck_static_fns', S1), ck_static_results_close(Cs) ).
%% the names a body declares, each with its storage class and its type: a for's own declaration too
ck_body_vars(B, Vs) :- findall(v(N, Sto, T), ( ck_sub_term(declaration(_, Sto, _, Ds), B), member(var(N, T, _), Ds), atom(N)
                                             ; ck_sub_term(decl(_, Ds), B), is_list(Ds), Sto = none, member(var(N, T, _), Ds), atom(N) ), Vs).
ck_returns_static(Ps, Es, Vs, B) :-
    findall(N, ( member(v(N, Sto, _), Vs), memberchk(Sto, [static, extern]), \+ ( member(v(N, Sp, _), Vs), \+ memberchk(Sp, [static, extern]) ) ), SNs0),
    sort(SNs0, SNs), ( nb_current('$ck_statics', S0) -> true ; S0 = [] ),
    ccl_scope_push, ( catch(ccl_declare_params(Ps), _, fail) -> true ; true ), forall(member(v(N, _, T), Vs), ccl_declare(N, T)), nb_setval('$ck_statics', SNs),
    nb_setval('$ck_sr_body', B), ( forall(member(E, Es), ck_return_static(E)) -> R = yes ; ck_static_locals(Ps, Vs, B, SNs), forall(member(E, Es), ck_return_static(E)) -> R = yes ; R = no ), nb_setval('$ck_sr_body', none),
    nb_setval('$ck_static_ptrs', []), nb_setval('$ck_statics', S0), ccl_scope_pop, R == yes.
%% A LOCAL POINTER THAT EVERY ASSIGNMENT GIVES STATIC STORAGE HOLDS STATIC STORAGE, AND SO DOES A REFERENCE TO IT (1.6.214): `struct ent *find(int k) { struct ent *p; for (p =
%% table; p < table + 3; p++) if (p->k == k) return p; return NULL; }', a table's search, and C++'s `for (const Ent &e : table) ... return &e;' were new memory to
%% the caller, `plain pointer not consumed'. A name by its every declaration, none a parameter's; one whose address is taken, or which a reference binds, may be written
%% elsewhere and is none; the names are taken together, each that has another value taken away until none is
ck_static_locals(Ps, Vs, B, SNs) :- \+ ( ccl_lang(cpp), nb_current('$ck_sr_fn', F), catch(cpp_library_function(F), _, fail) ),
    findall(N-K, ( member(v(N, _, _), Vs), atom(N), \+ ( member(P, Ps), ( P = param(_, N) ; P = param(_, N, _) ) ), forall(member(v(N, Sto1, T1), Vs), ( \+ memberchk(Sto1, [static, extern]), ck_static_local_kind(T1, K1), nb_setval('$ck_slk', K1) )), nb_getval('$ck_slk', K),
                   \+ ( K == ptr, ck_ptr_written_elsewhere(N, Vs, B) ) ), Cs0), sort(Cs0, Cs), Cs \== [],
    findall(N-V, ( member(N-_, Cs), ck_static_local_source(N, B, V) ), Ss), ck_static_locals_close(Cs, Ss, SNs).
%% ... a place in a static object, a literal, a function or a null: a pointer read out of a slot is none, since the function may take what the slot held out of it,
%% `n = head; head = n->next; return n;', whose result is the caller's to free
ck_static_source(V) :- ck_null(V), !.
ck_static_source(cast(_, V)) :- !, ck_static_source(V).
ck_static_source(ccast(_, _, V)) :- !, ck_static_source(V).
ck_static_source(cond(_, A, B)) :- !, ck_static_source(A), ck_static_source(B).
ck_static_source(comma(_, V)) :- !, ck_static_source(V).
ck_static_source(bin('+', A, B)) :- ck_int_plus_ptr(A, B), !, ck_static_source(B).
ck_static_source(bin(Op, A, _)) :- memberchk(Op, ['+', '-']), !, ck_static_source(A).
ck_static_source(addr(deref(P))) :- !, ck_static_source(P).
ck_static_source(addr(arrow(P, _))) :- !, ck_static_source(P).
%% ... AND THE MIDDLE OF A BUFFER THAT ANOTHER FUNCTION GIVES, `void *p = get(sizeof(T)); return p ? new (p) T : nullptr;' over an arena's `return b + at;' (1.6.214): no list's node is one
ck_static_source(call(id(F), _)) :- atom(F), nb_getval('$ck_static_fns', Fs), memberchk(F, Fs), nb_current('$ck_sr_cs', Cs), member(r(F, _, Es, _), Cs), !, forall(member(E, Es), ck_inner_return(E)).
ck_static_source(V) :- \+ ck_global_slot(V), ( V = id(_) ; V = addr(_) ; ck_static_array_place(V) ; atom(V) ; V =.. [F|_], memberchk(F, [str, wstr, u8str, u16str, u32str, lstr]) ), !, ck_static_value(V).
ck_inner_return(E) :- ck_null(E), !.
ck_inner_return(cast(_, E)) :- !, ck_inner_return(E).
ck_inner_return(cond(_, A, B)) :- !, ck_inner_return(A), ck_inner_return(B).
ck_inner_return(bin('+', _, _)).
ck_static_local_kind(ref(_, _), ref) :- !.
ck_static_local_kind(rref(_, _), ref) :- !.
ck_static_local_kind(T, ptr) :- catch(ck_is_pointer_type(T), _, fail), \+ ck_own_type(T), \+ ccl_tie_of(T, _).
%% ... the values that a name is given: a declaration's, an assignment's; a step and `+= n' stay in the object
ck_static_local_source(N, B, V) :- ck_sub_term(X, B), nonvar(X), ( X = var(N0, _, I), N0 == N, I \== none, ( I = init([item(_, V)]) -> true ; V = I ) ; X = assign(Op, id(N0), V0), N0 == N, ( memberchk(Op, ['+=', '-=']) -> fail ; Op == '=' -> V = V0 ; V = none ) ).
ck_ptr_written_elsewhere(N, Ws, B) :- ck_sub_term(X, B), nonvar(X),
    (   X = addr(id(N0)), N0 == N ; functor(X, gnu_asm, _), ck_sub_term(id(N0), X), N0 == N
    ;   ccl_lang(cpp), ( X = var(M, _, I), I == id(N), member(v(M, _, T), Ws), ( T = ref(_, _) ; T = rref(_, _) ) ; X = call(F, As), is_list(As), nth0(K0, As, A), A == id(N), K is K0 + 1, \+ ck_arg_kept(F, K) ) ), !.
ck_arg_kept(F, K) :- catch(ck_callee_params(F, Ps), _, fail), ( ccl_nth(K, Ps, P) -> ( P = param(T, _) ; P = param(T, _, _) ), T \= ref(_, _), T \= rref(_, _) ; true ), !.
ck_static_locals_close(Cs, Ss, SNs) :- findall(N, member(N-ref, Cs), Rs), findall(N, member(N-ptr, Cs), Qs), append(SNs, Rs, Ts), nb_setval('$ck_statics', Ts), nb_setval('$ck_static_ptrs', Qs),
    findall(N, ( member(N-K, Cs), member(N-V, Ss), \+ ( K == ref -> catch(ck_static_source(addr(V)), _, fail) ; catch(ck_static_source(V), _, fail) ) ), Out),
    ( Out == [] -> true ; findall(N-K, ( member(N-K, Cs), \+ memberchk(N, Out) ), Cs1), ( Cs1 == [] -> nb_setval('$ck_statics', SNs), nb_setval('$ck_static_ptrs', []), fail ; ck_static_locals_close(Cs1, Ss, SNs) ) ).
ck_return_static(E) :- catch(( ck_null(E) ; ck_static_value(E) ; \+ E = cond(_, _, _), ck_loaded_value(E) ), _, fail), !.   % a conditional by its arms below (1.6.232): `return k ? l : m;' of two struct parameters was static storage, and what the result held was read after its owner's free
ck_return_static(E) :- ( E = compound_lit(_, _) -> true ; ck_strip_casts(E, E1), E1 = compound_lit(_, _) ), ck_static_record(E), !.   % `return (struct R){1, "z"};' and C++'s `return {1, "z"};' (1.6.214)
%% ... and a list whose aggregate is made member by member, the desugaring's temporary (1.6.214): each member given static storage, a null or a number, each constructor
%% of a part numbers alone -- `L mk(int n) { return { n }; }' of `struct L { A z; int *p = nullptr; };' over `A(int)' was `no owner behind: 'a'' at `L a = mk(5);'
ck_return_static(stmt_expr(block(Is))) :- nb_setval('$ck_sr_made', []), append(Is0, [expr(_, id(N))], Is), atom(N), once(( sub_atom(N, 0, _, _, '$tmp') ; sub_atom(N, 0, _, _, '$ret') )), forall(member(I, Is0), ck_static_part(I, N)), !.
%% ... AND AN OBJECT PLACED IN SUCH STORAGE, `return ::new (p) T(a...);' of an arena's member (1.6.214; [new.delete.placement]): the placement is its place, no new memory
ck_return_static(cond(_, A, B)) :- ck_return_static(A), ck_return_static(B), !.
ck_return_static(stmt_expr(block([declaration(_, _, _, [var(N, _, P)])|Is]))) :- atom(N), sub_atom(N, 0, _, _, '$at_'), last(Is, expr(_, id(N))), ck_strip_casts(P, P1), !, ck_return_static(P1).
ck_return_static(id(L)) :- atom(L), nb_current('$ck_sr_body', B), B \== none, ( ck_static_filled(L, B) -> true ; ck_static_made(L, B) -> true ; nb_setval('$ck_sr_made', []), ck_static_built(L, B) ), !.
%% A LOCAL RECORD THAT ITS FUNCTION FILLS WITH STATIC VALUES AND RETURNS (1.6.35): `struct tok t = { "lit", n }; return
%% t;' answered a value with no owner behind at its caller. The local is declared once, plain, with braces whose every
%% value that carries a pointer is such a return (a literal, a null, a static place). A later store into it is the store
%% rules': a plain record's pointer member takes no new memory and no borrow (`no owner behind', `a borrow stored where it
%% cannot be followed'), and a static value keeps it static
ck_static_filled(L, B) :-
    findall(T-I, ( ck_sub_term(declaration(_, Sto, _, Ds), B), member(var(L, T, I), Ds), Sto \== static, Sto \== extern ), [T-init(Items)]),
    catch(ck_carries_type(T), _, fail), ck_static_items(Items), !.
%% ... OR THAT IS DECLARED WITH NO LIST AND GIVEN SUCH VALUES ALONE (1.6.214): `P l; l.n = k; return l;' over a struct P whose pointers have their null by a default member initializer, a
%% constructor or an assignment, was `no owner behind: 'a'' at `P a = mk();'. Each value that a part of the local is given is static storage, a null or a number; its address is
%% a constructor's of numbers alone, and nothing binds a reference to it
ck_static_made(L, B) :-
    findall(T-I, ( ck_sub_term(declaration(_, Sto, _, Ds), B), member(var(L, T, I), Ds), Sto \== static, Sto \== extern ), [T-none]), catch(ck_carries_type(T), _, fail),
    \+ ( ck_sub_term(X, B), compound(X), ck_static_unmade(X, L, B) ),
    findall(x, ( ck_sub_term(X1, B), compound(X1), X1 = addr(E1), ck_static_part_of(E1, L) ), As), length(As, N),
    findall(x, ( ck_sub_term(X2, B), compound(X2), X2 = expr(_, call(id(F), [_|_])), atom(F), atomic_list_concat([C, C|_], '.', F), ck_static_part(X2, L) ), Cs), length(Cs, N), !.
ck_static_unmade(assign('=', P, V), L, _) :- ck_static_part_of(P, L), \+ ck_static_leaf(V).
ck_static_unmade(var(_, T, I), L, _) :- nonvar(T), ( T = ref(_, _) ; T = rref(_, _) ), nonvar(I), ck_static_part_of(I, L).
ck_static_unmade(call(F, As), L, _) :- ccl_lang(cpp), is_list(As), nth0(K0, As, A), nonvar(A), ck_static_part_of(A, L), K is K0 + 1, \+ ck_arg_kept(F, K).
ck_static_unmade(X, L, _) :- functor(X, gnu_asm, _), ck_sub_term(Y, X), Y == id(L).
ck_static_items([]).
ck_static_items([item(_, V)|Is]) :- ( V = init(Js) -> ck_static_items(Js) ; ck_number_read(V) -> true ; ck_static_leaf(V) ), ck_static_items(Is).
ck_static_part(declaration(_, _, _, [var(N, _, none)]), N).
ck_static_part(expr(_, assign('=', L, V)), N) :- ck_static_part_of(L, N), ck_static_leaf(V).
ck_static_part(expr(_, call(id(_), [A|As])), N) :- ck_strip_casts(A, addr(L)), ck_static_part_of(L, N), forall(member(X, As), ck_static_made_arg(X)).
%% ... AND ONE THAT A CONSTRUCTOR MAKES OF SUCH VALUES (1.6.219): `M mk() { M a("p"); return a; }' over a class that keeps the pointer was `no owner behind: 'a'' at
%% `M a = mk();', where a plain struct's `K a = {"p"};' was taken. Each call that is given the object's address gives it numbers, static storage and other
%% such objects alone; one that hands the object on in another place is none
ck_static_built(L, B) :-
    findall(T-I, ( ck_sub_term(declaration(_, Sto, _, Ds), B), member(var(L, T, I), Ds), Sto \== static, Sto \== extern ), [T-none]), ccl_lang(cpp), catch(ck_carries_type(T), _, fail),
    findall(F-As, ( ck_sub_term(call(id(F), [A|As]), B), ck_strip_casts(A, addr(P)), ck_static_part_of(P, L) ), Ass), Ass \== [], \+ ( member(F0-_, Ass), \+ ( atom(F0), atomic_list_concat([C, C1|_], '.', F0), ( C1 == C ; C1 == dtor ) ) ),   % (each call a constructor's or the destructor's)
    \+ ( ck_sub_term(call(_, [A0|As1]), B), is_list(As1), \+ ( As1 = [_], ck_strip_casts(A0, addr(id(R0))), atom(R0), sub_atom(R0, 0, _, _, '$ret') ), member(X, As1),   % (the result's own copy)
         ck_strip_casts(X, X1), ( X1 == id(L) ; X1 = addr(P1), ck_static_part_of(P1, L) ) ),
    \+ ( ck_sub_term(X3, B), nonvar(X3), X3 = call(_, [A3|As3]), \+ ( As3 = [_], ck_strip_casts(A3, addr(id(R3))), atom(R3), sub_atom(R3, 0, _, _, '$ret') ), ck_static_unmade(X3, L, B) ),   % ... nor any that a reference hands a part of it
    nb_current('$ck_sr_made', Seen), \+ memberchk(L, Seen), nb_setval('$ck_sr_made', [L|Seen]), ( forall(( member(_-As2, Ass), member(X2, As2) ), ck_static_made_arg(X2)) -> R = yes ; R = no ), nb_setval('$ck_sr_made', Seen), R == yes.
ck_static_made_arg(X) :- catch(( ccl_type_of(X, T), ccl_resolve_type(T, R), ccl_is_arith(R) ), _, fail), !.
ck_static_made_arg(X) :- ck_static_leaf(X), !.
ck_static_made_arg(X) :- ck_strip_casts(X, X1), ( X1 = move(id(L)) -> true ; X1 = addr(id(L)) -> true ; X1 = id(L) ), atom(L), nb_current('$ck_sr_body', B), B \== none, ( ck_static_built(L, B) -> true ; ck_static_made(L, B) ).
ck_static_part_of(id(N0), N) :- !, N0 == N.
ck_static_part_of(member(E, _), N) :- !, ck_static_part_of(E, N).
ck_static_part_of(deref(E), N) :- ck_strip_casts(E, addr(E1)), ck_static_part_of(E1, N).
ck_static_leaf(V) :- ck_return_static(V), !.
ck_static_leaf(V) :- catch(ccl_type_of(V, T), _, fail), T \== unknown, \+ catch(ck_carries_type(T), _, fail).
%% A POINTER READ OUT OF A PLAIN SLOT OF THE PROGRAM'S OWN GLOBAL OBJECT IS STATIC STORAGE (1.6.31): `names[1]' over `static
%% char *names[]', `gp' over `static char *gp', `g.name' over a global struct -- the slot itself in static storage, reached
%% through no pointer. Such a slot holds static storage alone, since a store of new memory or of a local's address into it
%% is refused (`untied', `borrow_stored'), so its value is freed by no `free' and taken by no owner, as a literal's: `char
%% *p = names[1]; free(p);', `free(gp)' and `own char *o = names[0];' were each built, and the run aborted in free. An own
%% slot is its owner's (ck_owner_in_type/1); a slot reached through a pointer -- scandir's `namelist[i]', `r->name' -- is
%% no static storage, and stays a read (ck_loaded_value/1)
ck_global_slot(E) :- ck_slot_root(E, N), nb_current('$ck_own_globals', Gs), memberchk(N, Gs), \+ ck_is_local(N),
    catch(ccl_type_of(E, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, ptr(_, _)), _, fail), \+ ck_owner_in_type(T).
ck_slot_root(id(N), N) :- atom(N).
ck_slot_root(index(A, _), N) :- catch(ccl_type_of(A, T), _, fail), catch(ccl_resolve_type(T, arr(_, _)), _, fail), ck_slot_root(A, N).
ck_slot_root(member(E, _), N) :- ck_slot_root(E, N).
%% STATIC STORAGE IS A BORROW THAT NOTHING ENDS (0.294; ck_kind/3, and a plain local given it): a free of it, its hand-over
%% to an own parameter and its store into an owner are refused, `borrow_consumed' and `borrow_stored', as a borrow's are.
%% It was a fresh value to them: `free("abc")', `free(table)', `int *p = table + 1; free(p);', `free(row(1))' and `own int
%% *o = &g;' were each built, and the run aborted in `free'. The storage is named by its global, the function that
%% answers it, or `a string literal'
ck_static_name(E, N) :- ( ck_static_root(E, N0) -> N = N0 ; N = 'a string literal' ).
ck_static_root(cast(_, E), N) :- !, ck_static_root(E, N).
ck_static_root(ccast(_, _, E), N) :- !, ck_static_root(E, N).
ck_static_root(bin(_, A, _), N) :- !, ck_static_root(A, N).
ck_static_root(E, N) :- ck_step_of(E, X), !, ck_static_root(X, N).
ck_static_root(cond(_, A, B), N) :- !, ( ck_static_root(A, N) -> true ; ck_static_root(B, N) ).
ck_static_root(comma(_, B), N) :- !, ck_static_root(B, N).
ck_static_root(addr(deref(E)), N) :- ck_static_root(E, N), !.
ck_static_root(addr(E), N) :- !, ck_storage_base(E, N).
ck_static_root(index(E, _), N) :- !, ck_static_root(E, N).   % a row of a static array: the array's name (0.297)
ck_static_root(member(E, _), N) :- !, ck_static_root(E, N).
ck_static_root(deref(E), N) :- !, ck_static_root(E, N).
ck_static_root(id(N), N) :- atom(N), !.
ck_static_root(call(id(F), _), F) :- atom(F).
ck_static_root(stmt_expr(block(Is)), 'a compound literal') :- ck_static_complit(Is), !.
ck_static_root(stmt_expr(block(Is)), N) :- append(_, [expr(_, E)], Is), ck_strip_casts(E, E1), ck_block_static_name(E1, N), !.   % the block's static local (1.6.36)
%% A STATEMENT EXPRESSION WHOSE VALUE IS A PLACE OF A STATIC LOCAL OF ITS OWN BLOCK IS STATIC STORAGE (1.6.36; GNU's
%% statement expression, its value the last expression's): `char *s = ({ static char x[4] = "ab"; &x[0]; }); free(s);'
%% was built and aborted in free, `invalid size' -- the block's static local is no name of the function's scope when its
%% value is asked, and C23's compound literal, the reader's `$cl' static local, was the one form read so (1.6.31's broken
%% copy ST6 found the name's test reached by nothing). The place's base is the static local -- its address, an element of
%% its array, a member, or the array itself, which decays; an element through a pointer is no place of it
ck_block_static_place(Is) :- append(_, [expr(_, E)], Is), ck_strip_casts(E, E1), ck_block_static_of(E1, Is), !.
ck_block_static_of(addr(P), Is) :- ck_block_static_base(P, Is).
ck_block_static_of(id(N), Is) :- atom(N), ck_block_static_var(N, Is, T), catch(ccl_resolve_type(T, arr(_, _)), _, fail).
ck_block_static_base(id(N), Is) :- atom(N), ck_block_static_var(N, Is, _).
ck_block_static_base(member(P, _), Is) :- ck_block_static_base(P, Is).
ck_block_static_base(index(id(N), _), Is) :- atom(N), ck_block_static_var(N, Is, T), catch(ccl_resolve_type(T, arr(_, _)), _, fail).
ck_block_static_base(index(P, _), Is) :- P \= id(_), ck_block_static_base(P, Is).
ck_block_static_var(N, Is, T) :- member(declaration(_, Sto, _, Vs), Is), memberchk(Sto, [static, extern]), member(var(N, T, _), Vs), !.   % (a local class's of its function, 1.6.219)
ck_block_static_name(addr(P), N) :- !, ck_block_static_name(P, N).
ck_block_static_name(member(P, _), N) :- !, ck_block_static_name(P, N).
ck_block_static_name(index(P, _), N) :- !, ck_block_static_name(P, N).
ck_block_static_name(id(N), N) :- atom(N).
%% C23's static compound literal as the reader gives it (1.6.31, ccl_complit_stored/5): `*({ static T $clN = I; &$clN; })'
ck_static_complit([declaration(_, static, _, [var(N, _, _)]), expr(_, addr(id(N)))]) :- atom(N), atom_concat('$cl', _, N).

ck_line(L) :- ( integer(L), L > 0 -> nb_setval('$ck_line', L) ; true ).
ck_fail(Kind, Name0, Form) :- nb_getval('$ck_fn', F), nb_getval('$ck_line', L), ck_short(Form, Short0), ck_squash(Short0, Short1), ck_unmark(Name0, Name), ck_unmark(Short1, Short), throw(error(ownership(Kind, Name, Short), where(F, line(L)))).
%% the words name an object by its own name: an outer object's mark while a block hides its name is taken off (1.6.33, ck_sh_borrows/4)
ck_unmark('$sh'(X), Y) :- !, ck_unmark(X, Y).
ck_unmark(T, 'a compound literal') :- atom(T), sub_atom(T, 0, _, _, '$clit'), !.   % a compound literal's key of its block (1.6.37)
ck_unmark(T, 'a temporary') :- atom(T), sub_atom(T, 0, _, _, '$tmp'), !.   % the statement's (1.6.214, ck_temp_root/4)
ck_unmark('$alloca', alloca) :- !.   % the frame's memory (1.6.54, ck_borrows_from/3)
ck_unmark(T, T) :- \+ compound(T), !.
ck_unmark(T0, T) :- T0 =.. [F|As0], maplist(ck_unmark, As0, As), T =.. [F|As].
%% a form without a macro's whole expansion in it
ck_squash(stmt_expr(_), '({ ... })') :- !.
ck_squash(T, S) :- compound(T), !, T =.. [F|As], ck_squash_list(As, Bs), S =.. [F|Bs].
ck_squash(T, T).
ck_squash_list([], []).
ck_squash_list([A|As], [B|Bs]) :- ck_squash(A, B), ck_squash_list(As, Bs).
%% a statement form is named without its line
ck_short(T, S) :- compound(T), functor(T, F, A), A > 1, memberchk(F, [expr, if, while, do, for, return, switch, case, default, label, goto]), arg(1, T, L), integer(L), !, T =.. [F, _|As], S =.. [F|As].
ck_short(return(L), return) :- integer(L), !.
ck_short(break(_), break) :- !.
ck_short(continue(_), continue) :- !.
ck_short(T, T).

%% lookup and update, innermost frame first; a key that a frame hides has no state there (0.297, ck_shadow_outer/3)
ck_state(st(Frs), N, S) :- ck_in(Frs, N, S).
ck_in([fr(Os, _)|Frs], N, S) :- ( memberchk(N-S0, Os) -> S0 \== shadow, S = S0 ; ck_in(Frs, N, S) ).
ck_set(st(Frs), N, S, st(Frs1)) :- ck_set_(Frs, N, S, Frs1).
ck_set_([fr(Os, Ds)|Frs], N, S, [fr(Os1, Ds)|Frs]) :- memberchk(N-_, Os), !, ck_put(Os, N, S, Os1).
ck_set_([F|Frs], N, S, [F|Frs1]) :- ck_set_(Frs, N, S, Frs1).
ck_put([], _, _, []).
ck_put([N-_|T], N, S, [N-S|T]) :- !.
ck_put([X|T], N, S, [X|T1]) :- ck_put(T, N, S, T1).
ck_set_all(St, [], _, St).
ck_set_all(St0, [K|Ks], S, St) :- ( ck_state(St0, K, _) -> ck_set(St0, K, S, St1) ; St1 = St0 ), ck_set_all(St1, Ks, S, St).
ck_set_if(St0, K, S, St) :- ( ck_state(St0, K, _) -> ck_set(St0, K, S, St) ; St = St0 ).
ck_is_owner(St, N) :- ck_state(St, N, S), ck_owner_state(S).
%% a key declared in the innermost frame, in place of the frame's mask of an outer one; a tie it had before is gone with it
ck_declare(st([fr(Os0, Ds)|Frs]), N, S, st([fr([N-S|Os], Ds)|Frs])) :- ck_unmask(Os0, N, Os), ck_drop_tie(N).
ck_declare_all(St, [], St).
ck_declare_all(St0, [K-S|Ps], St) :- ck_declare(St0, K, S, St1), ck_declare_all(St1, Ps, St).
ck_push(st(Frs), st([fr([], [])|Frs])).
ck_push(dead, dead).   % a dead block walked for its label (1.6.79, ck_block_label/1)
ck_declare_borrow(st([fr(Os0, Ds)|Frs]), N, P, st([fr([N-borrow(P)|Os], Ds)|Frs])) :- ck_unmask(Os0, N, Os).
%% A COMPOUND LITERAL THAT A POINTER BORROWS IS A KEY OF THE BLOCK IT STANDS IN (1.6.37; C17 6.5.2.5/5: its storage is
%% automatic, associated with the enclosing block): `int *p; { p = &(int){ 1 }; } return *p;' read a dead object and was
%% built, and so was a loop's pass's literal used after the loop. Each such literal gets a key of its own in the walk's
%% innermost frame, `$clitN', which the frame's end ends as a local's, so that its borrows dangle; the words name it `a
%% compound literal' (ck_unmark/2). A dead frame has no key
ck_complit_key(St0, 'a compound literal', St, K) :- St0 = st([_|_]), !, ( nb_current('$ck_clit_n', C0) -> true ; C0 = 0 ), C is C0 + 1, nb_setval('$ck_clit_n', C),
    atom_concat('$clit', C, K), ck_declare(St0, K, array, St).
ck_complit_key(St, P, St, P).
ck_unmask(Os0, N, Os) :- ( select(N-shadow, Os0, Os1) -> Os = Os1 ; Os = Os0 ).
%% A NAME THAT A BLOCK DECLARES AGAIN HIDES THE OUTER ONE'S STATES (0.297): the states are keyed by names, and a
%% plain local -- an `int', a `double', a pointer with no initializer -- declares no state of its own, so that the
%% outer object's states answered for it: `double v; v = i;' in a block of a function whose parameter is `vector<int>
%% *v' was `owner overwritten while live: v->data', and `int v; ... printf("%d", v)' in a block under an outer
%% `vector<int> v' was `dropped_copied' (the Ambitious session's finding 21, which clang builds). The declaration masks,
%% in its own frame, each key of an outer frame under the name -- the name, `N.f' and `N->f' at any depth, and the name
%% of an outer object that a scope drops -- with the state `shadow', which is no state (ck_in/3), no key under a base
%% (ck_innermost/3), no key whose borrows dangle at the frame's end (ck_ending_keys/3), no leak (ck_leaks/2), and gives way at a join to the state that
%% the other side holds (ck_merge_state/3) and to a state that the frame declares for the key (ck_unmask/3); the frame's
%% end takes the masks with it, and the outer states answer again
ck_shadow_outer(st([fr(Os, Ds)|Frs]), N, St) :- atom(N),
    findall(K-shadow, ( member(fr(Os2, Ds2), Frs), ( member(K-_, Os2), atom(K), ck_key_of(K, N) ; memberchk('$autodrop'(_, N), Ds2), K = N ),
                        \+ memberchk(K-_, Os) ), Ks0),
    Ks0 \== [], !, sort(Ks0, Ks), append(Ks, Os, Os1),
    findall(K, member(K-_, Ks), Keys), ck_sh_borrows(wrap, Keys, st([fr(Os1, Ds)|Frs]), St).
ck_shadow_outer(St, _, St).
%% ... AND THE BORROWS OF THE OUTER OBJECT ARE ITS OWN (1.6.33): a borrow names its object by its key, so at the
%% declaration each borrow of a masked key, in any frame, is marked as the outer object's, `borrow('$sh'(x))' -- a mark
%% on a mark where a name is declared again twice --, and the frame's end, after its own keys' borrows dangle, takes
%% one mark off (ck_scope_end/2, ck_shadowed_keys/3). The frame's end dangled every borrow of the key: `int x = 1; int
%% *p = &x; { int x = 2; ... } *p' was `use of a borrow after its owner was consumed: 'p'', where clang builds it
ck_sh_borrows(How, Keys, st(Frs0), st(Frs)) :- maplist(ck_sh_frame(How, Keys), Frs0, Frs).
ck_sh_frame(How, Keys, fr(Os0, Ds), fr(Os, Ds)) :- maplist(ck_sh_entry(How, Keys), Os0, Os).
ck_sh_entry(How, Keys, K-S0, K-S) :- ( ck_sh_state(How, Keys, S0, S1) -> S = S1 ; S = S0 ).
ck_sh_state(How, Keys, borrow(P0), borrow(P)) :- ck_sh_key(How, Keys, P0, P).
ck_sh_state(How, Keys, dangling(P0), dangling(P)) :- ck_sh_key(How, Keys, P0, P).
ck_sh_state(How, Keys, slot(P0), slot(P)) :- ck_sh_key(How, Keys, P0, P).   % a frame's slot (1.6.214): the inner TRY's frame hides the outer's by its name
ck_sh_key(wrap, Keys, P0, '$sh'(P0)) :- ck_sh_base(P0, B), memberchk(B, Keys).
ck_sh_key(unwrap, Keys, '$sh'(P), P) :- ck_sh_base(P, B), memberchk(B, Keys).
ck_sh_base('$sh'(P), B) :- !, ck_sh_base(P, B).
ck_sh_base(B, B).
%% a key of a name's: the name itself, or a path under it
ck_key_of(K, N) :- K == N, !.
ck_key_of(K, N) :- atom_concat(N, Sfx, K), ( sub_atom(Sfx, 0, 1, _, '.') ; sub_atom(Sfx, 0, 2, _, '->') ), !.
%% a plain pointer assigned again: a borrow of something else, or of nothing
ck_rebind(St0, N, none, St) :- !, ( ck_state(St0, N, S), ( S = borrow(_) ; S = dangling(_) ; S == loose ; S == freed ; S == realloced ) -> ck_set(St0, N, none, St) ; St = St0 ).
ck_rebind(St0, N, S, St) :- ( ck_state(St0, N, _) -> ck_set(St0, N, S, St) ; ck_declare_at(St0, N, S, St) -> true ; ck_declare(St0, N, S, St) ).
%% a local: declared in a frame of the function's, not the file's, and not
%% static (a static local's storage never ends: a global's); its type from there
ck_is_local(N) :- \+ ck_is_static(N), ccl_fr_find('$ccl_scope', N, _).
ck_is_static(N) :- nb_getval('$ck_statics', Ss), memberchk(N, Ss).
ck_note_statics([]).
ck_note_statics([var(N, _, _)|Vs]) :- nb_getval('$ck_statics', Ss), nb_setval('$ck_statics', [N|Ss]), ck_note_statics(Vs).
ck_local_type(N, T) :- var(T), !, ccl_fr_find('$ccl_scope', N, T).
ck_local_type(N, T) :- ccl_locals(Ls), member(F, Ls), memberchk(N-T, F), !.
ck_is_global(N) :- atom(N), \+ ck_is_local(N), ccl_declared(N, _).

%% ---- ties ---------------------------------------------------------------------------------
%% '$ck_ties' holds Key-Root for every declared tie: a local's, a parameter's,
%% a field's in an instance; the root is an owner, an anchor, a parameter or a
%% global -- what y borrows when y is a borrow. A slot under a tied base is
%% tied to the base's root.
ck_note_tie(K, R) :- nb_getval('$ck_ties', Ts), ck_del_tie(K, Ts, Ts1), nb_setval('$ck_ties', [K-R|Ts1]).
ck_drop_tie(K) :- nb_getval('$ck_ties', Ts), ( memberchk(K-_, Ts) -> ck_del_tie(K, Ts, Ts1), nb_setval('$ck_ties', Ts1) ; true ).
ck_del_tie(_, [], []).
ck_del_tie(K, [K-_|T], T1) :- !, ck_del_tie(K, T, T1).
ck_del_tie(K, [X|T], [X|T1]) :- ck_del_tie(K, T, T1).
ck_declared_tie(K, R) :- nb_getval('$ck_ties', Ts), memberchk(K-R, Ts).
ck_tied_to(K, R) :- ck_declared_tie(K, R), !.
ck_tied_to(K, R) :- ck_base_path(K, B), ck_tied_to(B, R).
%% P lies within Y: the same; P tied to something within Y; P a borrow of
%% something within Y; P a field of something within Y
ck_within(_, P, P) :- !.
ck_within(St, P, '$any'(Q, _)) :- !, ck_within(St, P, Q).
ck_within(St, '$any'(P, _), Y) :- !, ck_within(St, P, Y).
ck_within(St, _, P) :- ck_state(St, P, loose), !.                      % nobody ends a loose pointer's memory
ck_within(_, _, static(_)) :- !.                                        % nor static storage
ck_within(St, P, Y) :- ck_declared_tie(P, T), !, ck_within(St, T, Y).
ck_within(St, P, Y) :- ck_state(St, P, S), ( S = borrow(R) ; S = dangling(R) ), R \== P, !, ck_within(St, R, Y).
ck_within(St, P, Y) :- ck_base_path(P, B), ck_within(St, B, Y), !.
ck_within(St, Y, P) :- ck_base_path(P, B), ck_within(St, Y, B).        % a value rooted at a field: its holder stands for it (a child of x, returned as x's)
%% what `tie y' refers to, for a local or a parameter: a key's root (its state
%% borrow or dangling when y is a borrow); a plain local, anchored now; a
%% global, which never ends; else nothing declared before, tie_unknown
ck_tie_ref(St0, Y, Form, St, Kind, R) :-
    (   ck_state(St0, Y, S) -> St = St0, ck_root_of(Y, S, Kind, R)
    ;   ck_is_local(Y) -> ck_anchor(St0, Y, St), Kind = borrow, R = Y
    ;   ck_is_global(Y) -> St = St0, Kind = borrow, R = Y
    ;   ck_fail(tie_unknown, Y, Form) ).
ck_root_of(_, borrow(R), borrow, R) :- !.
ck_root_of(_, dangling(R), dangling, R) :- !.
ck_root_of(Y, _, borrow, Y).
%% a field's tie: the sibling's key, anchored when it is a plain member
ck_field_tie_ref(St0, YK, St, Kind, R) :-
    (   ck_state(St0, YK, S) -> St = St0, ck_root_of(YK, S, Kind, R)
    ;   ck_declare(St0, YK, anchor, St), Kind = borrow, R = YK ).
%% an anchor for a plain local: a root in the frame where the local was
%% declared (the state's frames and the symbol table's are pushed together)
ck_anchor(St, Y, St1) :- ck_declare_at(St, Y, anchor, St1).
ck_declare_at(st(Frs), N, S, st(Frs1)) :- nb_getval('$ccl_scope', Ls), ( ck_frame_index(Ls, N, 0, I) -> true ; ccl_gdeclared(N, _), length(Ls, I) ), ck_insert_at(Frs, I, N-S, Frs1).   % the file scope is the LAST frame: a name in no open frame is there if it is declared at all -- asked of the table, the list of all its names no longer copied (0.119)
ck_frame_index([F|Fs], Y, I0, I) :- ( ccl_fr_in(F, Y, _) -> I = I0 ; I1 is I0 + 1, ck_frame_index(Fs, Y, I1, I) ).
ck_insert_at([fr(Os, Ds)|Frs], 0, P, [fr(Os1, Ds)|Frs]) :- !, P = K-_, ck_unmask(Os, K, Os0), append(Os0, [P], Os1).
ck_insert_at([F|Frs], I, P, [F|Frs1]) :- I1 is I - 1, ck_insert_at(Frs, I1, P, Frs1).
%% `&x' of a plain local, `&x.f', `&a[i]' of a local array, a local array used
%% as a pointer: the local's storage is what is pointed to, so it is anchored
%% before the expression is read, and the pointer is a borrow of it
ck_anchor_addrs(E, St, St) :- \+ compound(E), !.
ck_anchor_addrs(addr(E), St0, St) :- !, ( ck_storage_base(E, N), \+ ck_is_ref(N) -> ck_anchor_local(N, St0, St1) ; St1 = St0 ), ck_anchor_addrs(E, St1, St).
ck_anchor_addrs(id(N), St0, St) :- !, ( ck_arrlocal(N), ck_local_type(N, T), ccl_resolve_type(T, arr(_, _)) -> ck_anchor_local(N, St0, St) ; St = St0 ).
ck_anchor_addrs(bin(_, A, B), St0, St) :- !, ck_anchor_addrs(A, St0, St1), ck_anchor_addrs(B, St1, St).      % the common shapes, without a univ
ck_anchor_addrs(index(A, I), St0, St) :- !, ck_anchor_addrs(A, St0, St1), ck_anchor_addrs(I, St1, St).
ck_anchor_addrs(arrow(E, _), St0, St) :- !, ck_anchor_addrs(E, St0, St).
ck_anchor_addrs(member(E, F), St0, St) :- !, ( ck_storage_base(E, N), ck_is_local(N), \+ ck_is_ref(N), ck_array_member(E, F) -> ck_anchor_local(N, St0, St1) ; St1 = St0 ), ck_anchor_addrs(E, St1, St).   % an ARRAY member of a local struct used as a pointer anchors the struct (0.108)
ck_anchor_addrs(assign(_, L, R), St0, St) :- !, ck_anchor_addrs(L, St0, St1), ck_anchor_addrs(R, St1, St).
ck_anchor_addrs(call(id(F), As), St0, St) :- ck_out_writer(F, I), ccl_nth(I, As, addr(id(N))), atom(N), ck_state(St0, N, S),
    memberchk(S, [freed, loose, maybe_freed]), !,
    ( S == freed -> ck_set(St0, N, anchor, St1) ; ck_fail(unconsumed, N, call(id(F), As)) ), ck_anchor_addrs_list(As, St1, St).
ck_anchor_addrs(call(F, As), St0, St) :- !, ck_anchor_addrs(F, St0, St1), ck_freed_addrs(As, F, 1, St1, St2), ck_anchor_addrs_list(As, St2, St).   % a freed pointer's address (1.6.126, ck_freed_addrs/5)
ck_anchor_addrs(E, St0, St) :- E =.. [_|As], ck_anchor_addrs_list(As, St0, St).
%% the names declared with an array type in this function, so the walk over
%% every expression asks the scope only of those (every id cost a lookup and
%% a resolution: 7 ms of the B-tree's check); the scope still decides
ck_note_arrlocal(N, T) :- ( ccl_resolve_type(T, arr(_, _)) -> nb_getval('$ck_arrlocals', As), nb_setval('$ck_arrlocals', [N|As]) ; true ).
ck_note_arrparams([]).
ck_note_arrparams([P|Ps]) :- ( ( P = param(T, N) ; P = param(T, N, _) ), N \== anon -> ck_note_arrlocal(N, T) ; true ), ck_note_arrparams(Ps).
ck_arrlocal(N) :- nb_getval('$ck_arrlocals', As), memberchk(N, As).
ck_array_member(E, F) :- ccl_type_of(member(E, F), MT), ccl_resolve_type(MT, arr(_, _)).
%% A FUNCTION THAT FREES WHAT ITS PARAMETER POINTS TO RELEASES THE CALLER'S POINTER (1.6.126; GCC's manual, Common Variable
%% Attributes: a cleanup's function is given a pointer to the variable): `void free_str(char **p) { free(*p); }', the
%% function that `__attribute__((cleanup(free_str)))' names, was `a borrow consumed: 'p'', and the same call written by
%% hand, where clang builds both. A function of the program's whose body hands `*p' of a parameter `T **p' to free or to
%% a closer is a RELEASER of that parameter ('$ck_releasers', F-I-P): in its body `*p' is an owner, live at the entry
%% ('$ck_released', ck_path/2's key `*p'), which every path consumes or leaves null, a leak else; at a call the argument
%% `&v' there consumes v as `free(v)' does -- an owner's and new memory's last use, a borrow's refusal, a freed one's
%% double free. The pointee's own state at the call is the caller's: a null one is freed with no harm, as free takes it
ck_releasers(Units) :- ck_own_deallocs(Units), ck_deleters(Units),
    findall(F-I-P, ( ck_unit_item(Units, function(_, _, _, F, Ps, _, B)), atom(F), B \== none, \+ ck_library_fn(F), nth1(I, Ps, param(T, P)), atom(P), P \== anon, ck_ptr_to_ptr(T),
                     ck_sub_term(C, B), nonvar(C), C = call(id(G), [A|_]), nonvar(A), A == deref(id(P)), atom(G), ( G == free ; ck_lib_closer(G) ) ), Rs0),
    findall(F-I-P, ( ck_unit_item(Units, function(_, _, _, F, Ps, _, B)), atom(F), B \== none, \+ ck_library_fn(F), nth1(I, Ps, param(T, P)), atom(P), P \== anon, ck_ptr_to_ptr(T),
                     ck_out_store(B, P) ), As0),   % ... and the functions that store new memory through it (1.6.128, ck_out_store/2)
    sort(Rs0, Rs1), findall(k(F-I-P, K), ( member(F-I-P, As0), once(ck_unit_item(Units, function(_, _, _, F, _, _, B))), ck_out_first_use(B, P, K), memberchk(K, [store, inout]) ), OK0), sort(OK0, OK),
    findall(X, member(k(X, _), OK), OA0), sort(OA0, OA1), findall(F-I, member(k(F-I-_, inout), OK), IOs), nb_setval('$ck_out_inout', IOs), nb_setval('$ck_out_freed', []), nb_setval('$ck_out_kept', []), nb_setval('$ck_out_priors', []), nb_setval('$ck_out_allocs', OA1), nb_setval('$ck_releasers', Rs1), nb_setval('$ck_out_lives', []),
    findall(one(F, PNs, E), ( ck_unit_item(Units, function(_, _, _, F, Ps, _, block([return(_, E)]))), atom(F), nonvar(E), \+ ck_library_fn(F), ck_param_names(Ps, PNs) ), Ones), nb_setval('$ck_one_returns', Ones),
    findall(h(F, I, P, B), ( ck_unit_item(Units, function(_, _, _, F, Ps, _, B)), atom(F), B \== none, \+ ck_library_fn(F), nth1(I, Ps, param(T, P)), atom(P), P \== anon, ck_ptr_to_ptr(T), once(( ck_sub_term(C, B), nonvar(C), C = call(id(_), As), member(A, As), A == id(P) )) ), Hs), ck_handers(Hs, 6),
    nb_getval('$ck_out_allocs', OAs), nb_getval('$ck_releasers', Rs1b),
    append(Rs1b, OAs, Rs2), sort(Rs2, Rs), nb_setval('$ck_releasers', Rs), nb_setval('$ck_release_kinds', []),
    findall(F-I, ( ck_unit_item(Units, function(_, _, _, F, Ps, _, B)), atom(F), B \== none, \+ ck_library_fn(F), nth1(I, Ps, param(T, P)), atom(P), P \== anon, ck_ptr_to_ptr(T), ck_fills_through(B, P) ), Ws0),
    sort(Ws0, Ws), nb_setval('$ck_ptr_fillers', Ws),
    findall(F, ( ck_unit_item(Units, function(_, _, _, F, _, _, B)), atom(F), B \== none, \+ ck_library_fn(F) ), Bd0), sort(Bd0, Bd), nb_setval('$ck_bodied', Bd),   % the functions that the units define (1.6.127, ck_arg_dropped/4)
    findall(F, member(F-_-_, Rs), Fs0), sort(Fs0, Fs1), ck_callees_first(Units, Fs1, Fs),
    forall(( member(F, Fs), once(ck_unit_item(Units, function(L, _, Ret, F, Ps, _, B))) ), ( ck_ctext_by_name(F), ck_param_names(Ps, PNs), nb_setval('$ck_params', PNs), nb_setval('$ck_statics', []), ck_split_body(Ps, B, B1), nb_setval('$ck_summary', yes), nb_getval('$ccl_scope', Sc), length(Sc, D), ( \+ \+ catch(ck_function(L, Ret, F, Ps, B1), _, true) -> true ; true ), ck_scope_back(D), nb_setval('$ck_summary', no) )).   % each one's walk, for what it leaves (ck_released_done/1); its faults are its own walk's to say
%% ... AND WHAT THE RELEASER LEAVES IN `*p' IS THE CALLER'S POINTER'S STATE AFTER THE CALL ('$ck_release_kinds', F-I-Kind): the
%% states of `*p' at the function's every exit (ck_released_out/2, which also takes the key out of the exits' leak checks) --
%% each null, `nulls': `if (*p) { free(*p); *p = NULL; }' leaves a pointer that the caller may read and give memory again;
%% new memory or a null, `refills': `free(*p); *p = strdup(s);' leaves the caller new memory to give back; freed on every
%% road, or freed and null, `frees': the caller's pointer is as after `free(v)'; freed on one road and memory on another
%% is the releaser's leak, `owner leaked: '*p''. A function is walked for its summary before the units' walk, so that a
%% call above its definition has it
ck_released_out(St0, St) :- nb_current('$ck_released', Ps), Ps \== [], St0 = st(_), !, ck_released_out_(Ps, St0, St).
ck_released_out(St, St).
ck_released_out_([], St, St).
%% ... the memory that an in-out parameter's pointee held at the entry and holds yet, `kept': a function that failed left it as it was, so
%% the caller's pointer is what it was before the call, null among it -- `char *p = NULL; if (grow(&p, &c) != 0) return 1;'
ck_released_out_([P|Ps], St0, St) :- atom_concat('*', P, K),
    (   ck_state(St0, K, S00) -> ( S00 == live, atom_concat('$io:', P, KI), ck_state(St0, KI, none) -> S = kept ; S = S00 ), ( nb_current('$ck_released_ends', Es) -> true ; Es = [] ), ( nb_current('$ck_ret_class', RC) -> true ; RC = other ),
                                 nb_setval('$ck_released_ends', [P-S-RC|Es]), ck_set(St0, K, moved, St1)
    ;   St1 = St0 ),
    ck_released_out_(Ps, St1, St).
ck_released_done(Name) :- nb_current('$ck_summary', no), nb_current('$ck_released', Ps), Ps \== [], nb_getval('$ck_release_kinds', Ks), nb_getval('$ck_releasers', Rs), \+ ( member(P, Ps), memberchk(Name-I-P, Rs), \+ memberchk(Name-I-_, Ks) ), !.   % the summary's walk, road by road, said what it leaves (1.6.214)
ck_released_done(Name) :- nb_current('$ck_released', Ps), Ps \== [], !, ( nb_current('$ck_released_ends', Es) -> true ; Es = [] ),
    forall(member(P, Ps), ( findall(S, ( member(P-S0-_, Es), ( S0 == kept -> S = live ; S = S0 ) ), Ss), ck_release_roads(Name, P, Es, Ss, Kd), nb_getval('$ck_releasers', Rs), memberchk(Name-I-P, Rs), ck_kept_note(Name, I, P, Es),
                            nb_getval('$ck_release_kinds', Ks0), ( selectchk(Name-I-_, Ks0, Ks1) -> true ; Ks1 = Ks0 ), nb_setval('$ck_release_kinds', [Name-I-Kd|Ks1]),
                            findall(C, ( member(P-S1-C, Es), memberchk(S1, [live, kept]) ), Ls0), sort(Ls0, Ls),   % the classes of the results that come with memory in `*p' (1.6.128, ck_out_lives/3)
                            ( nb_current('$ck_out_lives', OL0) -> true ; OL0 = [] ), ( selectchk(Name-I-_, OL0, OL1) -> true ; OL1 = OL0 ), nb_setval('$ck_out_lives', [Name-I-Ls|OL1]) )).
ck_released_done(_).
%% ... AN ALLOCATOR THAT FREES WHAT IT STORED ON ITS ROAD OF FAILURE AND LEAVES THE POINTER, `if (bad) { free(*out); return -1; }' (1.6.214): the
%% classes of the results that come with it freed, none of which comes with memory. The caller's pointer may be freed
%% until the result's test says which road was taken (ck_out_road/5)
ck_release_roads(Name, P, Es, Ss, refills) :- memberchk(moved, Ss), memberchk(live, Ss), \+ ( member(S, Ss), \+ memberchk(S, [live, null, moved]) ), nb_current('$ck_out_allocs', OAs), memberchk(Name-I-P, OAs),
    findall(C, member(P-moved-C, Es), Ms0), sort(Ms0, Ms), findall(C, ( member(P-S1-C, Es), memberchk(S1, [live, kept]) ), Ls), \+ memberchk(other, Ms), \+ memberchk(other, Ls), \+ ( member(C, Ms), memberchk(C, Ls) ), !,
    ( nb_current('$ck_out_freed', Fs) -> true ; Fs = [] ), nb_setval('$ck_out_freed', [Name-I-Ms|Fs]).
ck_release_roads(_, P, _, Ss, Kd) :- ck_release_kind(Ss, P, Kd).
%% the classes that come with the memory of the entry alone
ck_kept_note(Name, I, P, Es) :- findall(C, member(P-kept-C, Es), Cs0), sort(Cs0, Cs1), findall(C, ( member(C, Cs1), C \== other, \+ ( member(P-S-C, Es), S \== kept, S \== null ) ), Cs), Cs \== [], !, ( nb_current('$ck_out_kept', K0) -> true ; K0 = [] ), nb_setval('$ck_out_kept', [Name-I-Cs|K0]).
ck_kept_note(_, _, _, _).
%% a store through the parameter: what the entry held is there no more
ck_io_stored(Key, St0, St) :- atom(Key), atom_concat('*', P, Key), atom_concat('$io:', P, KI), ck_state(St0, KI, none), !, ck_set(St0, KI, anchor, St).
ck_io_stored(_, St, St).
%% what the pointer held before the call, noted at the call
ck_out_prior(Callee, I, N, St) :- Callee = id(F), ck_out_keeps(F, I, _), atom(N), !, ( nb_current('$ck_out_priors', L0) -> true ; L0 = [] ), findall(M-S, ( member(M-S, L0), M \== N ), L), ( atom_concat('*', Q, N) -> ( atom_concat('$io:', Q, KI), ck_state(St, KI, none) -> P = entry ; P = held ) ; ck_state(St, N, S1), \+ memberchk(S1, [none, null, anchor]) -> P = held ; P = nothing ), nb_setval('$ck_out_priors', [N-P|L]).
ck_out_prior(_, _, _, _).
%% the classes of results that leave the pointer as it was: the program's own by their walk, the library's by the table
ck_out_keeps(F, I, Cs) :- atom(F), ( ck_out_alloc(F, I, Ls) -> Ls = io(_, Cs) ; nb_current('$ck_out_kept', Ks), memberchk(F-I-Cs, Ks) ), !.
ck_out_freed(id(F), I, Ms) :- atom(F), nb_current('$ck_out_freed', Fs), memberchk(F-I-Ms, Fs).
ck_release_kind(Ss, P, Kd) :- atom_concat('*', P, K),
    (   member(S, Ss), \+ memberchk(S, [live, null, moved]) -> ck_fail(owner_leaked, K, function_end)        % partial, unset: no state to hand back
    ;   memberchk(moved, Ss), memberchk(live, Ss) -> ck_fail(owner_leaked, K, function_end)
    ;   memberchk(moved, Ss) -> Kd = frees
    ;   memberchk(live, Ss) -> Kd = refills
    ;   Ss == [] -> Kd = frees                                                                                 % no exit reached: a body that never returns
    ;   Kd = nulls ).
ck_release_kind_of(id(F), I, Kd) :- ( nb_current('$ck_release_kinds', Ks), memberchk(F-I-Kd0, Ks) -> Kd = Kd0 ; Kd = frees ).
%% the caller's pointer after a releaser's call, by what the releaser leaves: an owner's key null or live, a plain
%% pointer's none or loose; a place that is no name keeps what the consumption left
ck_release_after(frees, _, St, St) :- !.
ck_release_after(_, E, St, St) :- ck_own_elem(E, _), !.   % an own slot keeps its key's state
ck_release_after(Kd, E, St0, St) :- ck_path(E, K), ck_state(St0, K, S), !,
    (   ck_own_slot_state(S), Kd == nulls -> ck_set(St0, K, null, St)
    ;   ck_own_slot_state(S), Kd == refills -> ck_set(St0, K, live, St)
    ;   Kd == nulls -> ck_set(St0, K, none, St)
    ;   E = id(_) -> ck_set(St0, K, loose, St)
    ;   St = St0 ).
ck_release_after(_, _, St, St).
ck_own_slot_state(S) :- memberchk(S, [moved, live, null, unset, partial]).
%% A FREED POINTER WHOSE ADDRESS A CALL TAKES IS GIVEN A VALUE BY IT (1.6.126): `free(p); init(&p);' over `void init(char **p)
%% { *p = 0; }' kept p freed, and its next read was `use after free', where clang builds it. The pointer is anchored, as an
%% out-writer's is (ck_out_writer/2), where the callee is a function of the units whose body names the parameter only to
%% store through it, `*p = ...' ('$ck_ptr_fillers'): it reads no freed value. A callee that reads `*p', or hands p on,
%% leaves the pointer freed -- `void grow(char **p) { *p = realloc(*p, 8); }' frees it again --, and so does one with no
%% body in the units, as getline's is (freed_getline.c); a releaser's argument is its own rule
ck_fills_through(B, P) :- findall(x, ( ck_sub_term(X, B), X == id(P) ), All), All \== [],
    findall(x, ( ck_sub_term(X, B), nonvar(X), X = assign(Op, L, R), Op == '=', nonvar(L), ( L == deref(id(P)) ; L = index(B0, _), B0 == id(P) ), \+ ( ck_sub_term(Y, R), Y == id(P) ) ), Ws),
    length(All, N), length(Ws, N).
ck_fills_param(id(F), I) :- atom(F), nb_current('$ck_ptr_fillers', Ws), memberchk(F-I, Ws).
ck_freed_addrs([], _, _, St, St).
ck_freed_addrs([A|As], F, I, St0, St) :-
    (   nonvar(A), A = addr(id(N)), atom(N), ck_state(St0, N, freed), \+ ck_releases(F, I), ck_fills_param(F, I) -> ck_set(St0, N, anchor, St1) ; St1 = St0 ),
    I1 is I + 1, ck_freed_addrs(As, F, I1, St1, St).
ck_ptr_to_ptr(T) :- \+ ck_own_type(T), catch(ccl_resolve_type(T, ptr(_, PT)), _, fail), \+ ck_own_type(PT), catch(ccl_resolve_type(PT, ptr(_, _)), _, fail).
ck_releases(id(F), I) :- atom(F), nb_current('$ck_releasers', Rs), memberchk(F-I-_, Rs).
ck_released(P) :- nb_current('$ck_released', Ps), memberchk(P, Ps).
%% A LIBRARY FUNCTION THAT WRITES A NEW BLOCK THROUGH AN ARGUMENT AND NEVER READS IT (1.6.35; POSIX: asprintf and
%% vasprintf store a pointer to the string they allocate in *strp, posix_memalign one to its block in *memptr): a freed
%% pointer's address handed to one is anchored, as a pointer that holds nothing is (ck_anchor_local/3), where it stayed
%% freed and its next read was `use after free' -- `free(p); asprintf(&p, "%d", n); puts(p);'; and the address of one
%% that holds new memory, or may, is `plain pointer not consumed' at the call, its block thrown away -- it was built
ck_out_writer(asprintf, 1).
ck_out_writer(vasprintf, 1).
ck_out_writer(posix_memalign, 1).
ck_anchor_addrs_list([], St, St).
ck_anchor_addrs_list([A|As], St0, St) :- ck_anchor_addrs(A, St0, St1), ck_anchor_addrs_list(As, St1, St).
ck_anchor_local(N, St0, St) :- ( ck_state(St0, N, S) -> ( S == none -> ck_set(St0, N, anchor, St) ; St = St0 ) ; ck_is_local(N) -> ck_anchor(St0, N, St) ; St = St0 ).   % A LOCAL THAT HOLDS NOTHING THE CHECK FOLLOWS (none) IS ANCHORED BY ITS ADDRESS, as one with no state is (1.6.18): its copy is null, and getline's memory, given through `&line' after `free(line)', went unfollowed into an own pointer
ck_storage_base(id(N), N).
ck_storage_base(member(E, _), N) :- ck_storage_base(E, N).
ck_storage_base(X, N) :- ck_ref_cast(X, E), ck_storage_base(E, N).
ck_storage_base(index(E, _), N) :- ccl_type_of(E, T), ccl_resolve_type(T, arr(_, _)), ck_storage_base(E, N).
ck_storage_base(E, N) :- ck_effect_place(E, P), !, ck_storage_base(P, N).   % C++: the place an effect names (1.6.13)
%% the tie a variable declares for itself: an owner (or a struct by value with
%% own fields) keeps its state and the tie is noted; anything else becomes a
%% borrow of the root, whatever its type
ck_var_tie(N, T, St0, St) :-
    (   ccl_tie_of(T, Y)
    ->  ( Y == N -> ck_fail(tie_unknown, Y, tie(N, Y)) ; true ),
        ck_tie_ref(St0, Y, tie(N, Y), St1, Kind, R),
        (   ck_state(St1, N, S), ck_owner_state(S) -> St = St1
        ;   ck_own_under(St1, N, [_|_]) -> St = St1
        ;   Sn =.. [Kind, R], ( ck_state(St1, N, _) -> ck_set(St1, N, Sn, St) ; ck_declare(St1, N, Sn, St) ) ),
        ck_note_tie(N, R)
    ;   St = St0 ).
%% the tied fields of an instance: each an own field (the tie noted) or a
%% borrow of its sibling's root, declared in order
ck_field_ties(N, T, St0, St, Ts) :- ck_var_ties(N, T, Ts), ck_field_ties_(Ts, St0, St).
ck_field_ties_([], St, St).
ck_field_ties_([K-YK|Ts], St0, St) :-
    ck_field_tie_ref(St0, YK, St1, Kind, R),
    (   ck_state(St1, K, S), ck_owner_state(S) -> St2 = St1
    ;   ck_own_under(St1, K, [_|_]) -> St2 = St1
    ;   Sn =.. [Kind, R], ck_declare(St1, K, Sn, St2) ),
    ck_note_tie(K, R),
    ck_field_ties_(Ts, St2, St).
%% a tied owner consumed: nothing tied to it may still hold memory
ck_tied_consumed(St, K, Form) :- nb_getval('$ck_ties', Ts), ck_tied_consumed_(Ts, St, K, Form).
ck_tied_consumed_([], _, _, _).
ck_tied_consumed_([X-R|Ts], St, K, Form) :-
    ( X \== K, ck_within(St, R, K), ck_state(St, X, S), memberchk(S, [live, partial]) -> ck_fail(tie_outlived, X, Form) ; true ),
    ck_tied_consumed_(Ts, St, K, Form).
%% an owner moved: its tie, if any, must cover the slot it goes into
ck_tie_kept(St, P, Key, Form) :- ( ck_tied_to(P, T) -> ( Key \== none, ck_within(St, Key, T) -> true ; ck_fail(tie_escapes, P, Form) ) ; true ).
%% a value with no owner behind it, given to a variable that carries a pointer
%% without being one (a struct by value: the check cannot follow it). A TYPE WITH A DROP IS ITS OWNER (1.6.142): the
%% object's drop frees what its value holds where its scope ends -- `array<string, 3> b = clone(a);', whose strings stand
%% in an array member that no own field of the check names
ck_no_owner_behind(N, T, V, Form) :-
    (   ck_carries_type(T), \+ ck_is_pointer_type(T), \+ ck_declared_tie(N, _), ck_fresh_value(V), \+ ck_type_drop(T, _) -> ck_fail(untied, N, Form)
    ;   true ).
ck_fresh_value(V) :- V \== none, V \= init(_), V \= assign(_, _, _), \+ ck_null(V), \+ ck_static_value(V), \+ ck_ref_rooted(V), \+ ck_va_value(V), \+ ck_loaded_value(V), \+ ck_void_value(V), \+ ck_local_record(V), \+ ck_tied_record(V), \+ ck_made_object(V), \+ ( V = call(id(Fp), Ap), ck_place_args(Fp, Ap, [_|_]) ), \+ ck_closure_value(V).   % (the last: a record of addresses in an argument's object, 1.6.294)
%% ... NOR IS AN OBJECT THAT A CONSTRUCTOR OF C++ MAKES OUT OF WHAT IS NO NEW MEMORY (1.6.242): `T t = c ? mk(42) : T(58);' over a class with a plain pointer was `no owner behind: 't'', where
%% either arm alone is taken
ck_made_object(comma(_, B)) :- !, ck_made_object(B).
ck_made_object(cond(_, A, B)) :- !, ck_made_object(A), ck_made_object(B).
ck_made_object(stmt_expr(block(Is))) :- ccl_lang(cpp), append(Is0, [expr(_, id(N))], Is), atom(N), atom_concat('$tmp', _, N), member(I, Is0), I = expr(_, call(id(_), [addr(id(N0))|As])), N0 == N, \+ ( member(A, As), \+ ( catch(ccl_type_of(A, AT), _, fail), AT \== unknown, \+ ck_carries_type(AT) ), ck_fresh_value(A) ), !.
%% ... NOR IS WHAT A FUNCTION GIVES BACK OF THEM UNDER ITS TIE (1.6.232): `struct tok w = same(u);' over `struct tok same(struct tok t) tie t' was `no owner behind: 'w'' where u held a literal alone
ck_tied_record(call(F, Args)) :- ck_callee_sig(F, fn(R, Ps, _)), ccl_tie_of(R, Y), \+ ck_is_pointer_type(R), ck_param_index(Ps, Y, 1, I), ccl_nth(I, Args, A), ( A = compound_lit(_, _) -> ck_static_record(A) ; ck_made_plain(A) -> true ; \+ ck_fresh_value(A) ), !.
%% ... and of an object that C++'s constructor makes for the parameter out of what is no new memory, `Log c = pass(a);'
ck_made_plain(stmt_expr(block(Is))) :- append(Is0, [expr(_, id(N))], Is), atom(N), once(( atom_concat('$tmp', _, N) ; atom_concat('$copy_', _, N) )), findall(A, ( ck_sub_term(X, Is0), compound(X), X = call(_, [addr(id(N0))|As]), N0 == N, member(A, As) ), As1), As1 \== [],
    \+ ( member(A1, As1), \+ A1 = addr(_), \+ ck_local_record(A1), \+ ck_made_plain(A1), ck_fresh_value(A1) ).
%% A LOCAL RECORD'S VALUE IS NO NEW MEMORY (1.6.127): `struct tok w = u;' was `no owner behind: 'w'' -- a copy holds what its
%% source holds (ck_borrows_from/3 of a holder), or static storage and nulls. No rule of static storage asks this: a
%% record that holds a parameter's borrow is no static result (ck_return_static/1)
ck_local_record(stmt_expr(block(Is))) :- append(_, [expr(_, id(N))], Is), atom(N), atom_concat('$tmp', _, N), findall(V, ( member(I, Is), ck_tmp_member(I, N, V) ), Vs), Vs \== [], \+ ( member(V1, Vs), ck_fresh_value(V1) ), !.   % ... an object that the desugaring makes in a block, no member of it given new memory (1.6.196)
ck_local_record(id(N)) :- atom(N), ck_is_local(N), ck_local_type(N, T), \+ ck_is_pointer_type(T), \+ catch(ccl_resolve_type(T, arr(_, _)), _, fail), ck_plain_read(id(N)).
%% A VOID VALUE IS NO NEW MEMORY (1.6.14): `int *p = f();' and `char *p = (char *)f();' over `void f(void)' have no value,
%% which the lowering refuses at the line in clang's words (ir_void_check/3, ir_void_cast/2); the local was loose, and the
%% check's `plain pointer not consumed' at the function's end came first
ck_void_value(V) :- catch(ccl_type_of(V, T), _, fail), ccl_void_typed(T), !.
ck_void_value(cast(_, E)) :- ck_void_value(E), !.
ck_void_value(ccast(_, _, E)) :- ck_void_value(E).
%% A POINTER READ OUT OF A SLOT IS NO NEW MEMORY (0.290): `names[i]' over a table of string literals, `g.name', a
%% global pointer's own value, `r->name' through a pointer that the check does not follow. New memory comes from a call;
%% a read gives what a slot holds, and a plain slot holds no memory of nobody's -- a store of such a value into a
%% field, an element, a global or `*p' is `untied'. Where the slot is an owner's that the check follows, the read is a
%% borrow of it, found before this rule is asked (ck_borrows_from/3). A plain local given such a value was LOOSE, a
%% pointer that its function must free, return or store: `const char *s = names[i]; return strlen(s);' was `plain
%% pointer not consumed', and so was every read of a pointer from a global object into a local.
%% THE SLOT IS A PLAIN ONE (ck_plain_read/1): an OWN slot holds memory that is its owner's, and a read of one that the
%% check does not follow -- a global own pointer, an own field of a global record -- is as it was, new to the check, so
%% that `char *q = gbuf; gc = q;' does not keep an owner's pointer in a plain slot. A value whose type is not known is
%% as it was too
ck_loaded_value(id(N)) :- atom(N), ck_is_global(N), ck_plain_read(id(N)).
ck_loaded_value(index(A, I)) :- ck_plain_read(index(A, I)).
ck_loaded_value(member(E, F)) :- ck_plain_read(member(E, F)).
ck_loaded_value(arrow(E, F)) :- ck_plain_read(arrow(E, F)).
ck_loaded_value(deref(E)) :- ck_plain_read(deref(E)).
ck_loaded_value(cast(_, E)) :- ck_loaded_value(E).
ck_loaded_value(ccast(_, _, E)) :- ck_loaded_value(E).
ck_loaded_value(E) :- ck_step_of(E, X), !, ck_loaded_value(X).
ck_loaded_value(bin('+', A, B)) :- ck_int_plus_ptr(A, B), !, ck_loaded_value(B).
ck_loaded_value(bin(Op, A, _)) :- memberchk(Op, ['+', '-']), ck_loaded_value(A).
ck_loaded_value(addr(index(A, _))) :- !, ck_loaded_value(A).   % `&E[K]' IS `E + K' (C17 6.5.3.2p3; 1.6.214): `const int *begin() const { return &e[0]; }' over an array member was new memory to `for (int x : m)', `plain pointer not consumed: '$end_2''; `return e;' and `return e + 3;' were right
ck_loaded_value(comma(_, B)) :- ck_loaded_value(B).
ck_loaded_value(E) :- ck_stepped(E, L), ck_loaded_value(L).   % `const char *s = ++l->p;' (1.6.214; C17 6.5.2.4/2, 6.5.3.1/2, 6.5.16.2/3): the pointer that the slot holds, moved
ck_loaded_value(cond(_, A, B)) :- \+ ck_fresh_value(A), \+ ck_fresh_value(B).
ck_stepped(E, L) :- nonvar(E), ( E = preinc(L) ; E = predec(L) ; E = postinc(L) ; E = postdec(L) ; E = assign(Op, L, _), Op \== '=' ), !, nonvar(L).
ck_plain_read(E) :- catch(ccl_type_of(E, T), _, fail), T \== unknown, \+ ck_owner_in_type(T).
%% a type that an owner's pointer is in: an own pointer, an own array, a struct by value with one in a member at any
%% depth, an array of such
ck_owner_in_type(T) :- ( ck_own_type(T) ; ck_own_array_type(T) ), !.
ck_owner_in_type(T) :- catch(ccl_resolve_type(T, T1), _, fail), ck_owner_in_type_(T1), !.
ck_owner_in_type_(T) :- ck_own_type(T).
ck_owner_in_type_(arr(_, ET)) :- ck_owner_in_type(ET).
ck_owner_in_type_(base(Q, [struct(N, B)])) :- catch(ccl_members_of(base(Q, [struct(N, B)]), Ms), _, fail), member(member(MT, _, _), Ms), ck_owner_in_type(MT).
%% a value read by `va_arg' is the CALLER's argument, handed on and never this function's to consume (0.108)
ck_va_value(va_arg(_, _)).
ck_va_value(call(id(B), _)) :- memberchk(B, [pthread_getspecific, tss_get]).   % ... and so is the pointer that the program gave a thread's key (1.6.214; C17 7.26.6.3)
ck_va_value(compound_lit(_, _)).   % C99's compound literal is an object of the enclosing block, never a fresh value to consume (0.108)
ck_va_value(addr(compound_lit(_, _))).   % ... and so is its address (1.6.31): `struct p *q = &(struct p){ 3, 4 };' was `plain pointer not consumed: 'q''
ck_va_value(dyncast(_, _, _, _)).
ck_va_value(eh_alloc(_)).
ck_va_value(call(id(B), _)) :- memberchk(B, ['__builtin_coro_frame', '__builtin_coro_promise', '__builtin_coro_noop']).   % a coroutine's frame: the lowering's (0.108)
ck_va_value(dyncast_ref(_, _, _, _)).
ck_va_value(addr(deref(X))) :- ck_va_value(X).
ck_va_value(cast(_, X)) :- ck_va_value(X).
%% C++: THE ADDRESS OF A PATH UNDER A REFERENCE THE CHECK DOES NOT FOLLOW is no fresh value -- a reference bound to
%% a call (a container's element, `*it') has no state, and `const auto &[k, v] = *it' binds v to a member of it:
%% nothing here is to be consumed, so the binding is a plain value, never a loose pointer (0.79)
ck_ref_rooted(addr(P)) :- ck_path_root(P, R), ck_is_ref(R).
ck_ref_rooted(addr(E)) :- nonvar(E), ( E = member(X, _) ; E = index(X, _), ck_array_typed(X) ), ck_lib_call_place(X), !, ck_ref_rooted(addr(X)).   % ... and of its member (1.6.214), `&hr().k', `&hr().a[1]', `&hr().q.i'
ck_ref_rooted(addr(call(F, _))) :- catch(ck_callee_sig(F, fn(R, _, _)), _, fail), ( R = ref(_, _) ; R = rref(_, _) ), !.   % THE ADDRESS OF WHAT A RETURNED REFERENCE NAMES (1.6.22): `int *p = &hr();' over `int &hr()' is no new memory; it was `plain pointer not consumed'
%% ... AND THE CONST TEXT THAT A LIBRARY'S VALUE CLASS ANSWERS OVER NO POINTER OF THE PROGRAM (1.6.214): `std::source_location::current().file_name()'
%% is a member of a temporary that no destructor ends, made of nothing that the program holds
ck_ref_rooted(call(id(F), [addr(X)])) :- nonvar(X), X = call(_, As), ccl_lang(cpp), atom(F), cpp_library_function(F), catch(ccl_declared(F, fn(R, _, _)), _, fail), catch(ccl_resolve_type(R, ptr(_, base(Q, _))), _, fail), memberchk(const, Q),
    catch(ccl_type_of(X, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, base(_, [struct(C, _)])), _, fail), \+ catch(cpp_dtor(C, _), _, fail), \+ ( member(A, As), \+ ck_null(A), \+ ck_static_value(A) ), !.
ck_path_root(id(R), R).
ck_path_root(member(X, _), R) :- ck_path_root(X, R).
ck_path_root(arrow(X, _), R) :- ck_path_root(X, R).
ck_path_root(index(X, _), R) :- ck_path_root(X, R).
ck_path_root(deref(X), R) :- ck_path_root(X, R).
%% a loose pointer's memory taken: by free, a return, a slot, an owner
ck_consume_loose(St0, P, St) :- ck_set(St0, P, none, St1), ck_dangle(St1, P, St).
%% ... AND FREED: THE POINTER IS `freed' (1.6.32; C17 7.22.3.3/2, 6.2.4/2: its value is indeterminate), a state of no owner
%% -- a read, a second free and a write through it are `use after free' (ck_read/2), an assignment gives it new memory, a
%% borrow or a null, and a join keeps new memory or its own state (ck_merge_state/3). Its address handed to a call leaves
%% it freed (ck_anchor_local/3): the call may read it -- getline reallocs `*lineptr' --, so a null is given it first. `free', `fclose' and a deallocator consume so (ck_args_/5's `free'); an own
%% parameter leaves it `none', and realloc's old block is `realloced' (1.6.34, below). It was `none', a pointer that holds nothing
%% that the check follows: `char *p = malloc(8); free(p); free(p);', a write through p after its free and its read were
%% built
ck_free_loose(St0, P, St) :- ck_outs_kept(St0, P, St0a), ck_set(St0a, P, freed, St1), ck_dangle(St1, P, St).
%% ... WHAT WAS READ OUT OF THE BLOCK DOES NOT END WITH IT (1.6.214; C17 7.22.3.3/2: free ends its own block): `struct n *q = p->next; free(p); p = q;', the walk of a list that
%% another unit made, was `a borrow used after p ended'. A local whose every write is a pointer read out of p's block, or a copy of such a one, is
%% nobody's after p's free; what a function of the program
%% frees through its parameter may hold it still, and ends it as before
ck_outs_kept(St0, P, St) :- St0 = st(Frs), nb_getval('$ck_body0', B), findall(N, ( member(fr(Os, _), Frs), member(N-borrow(P), Os), atom(N), N \== P, ck_out_local(N, P, B, 3) ), Ns), Ns \== [], !, ck_set_all(St0, Ns, none, St).
ck_outs_kept(St, _, St).
ck_out_local(N, P, B, K) :- K > 0, findall(W, ( ck_ptr_write(B, N, W), \+ ck_null(W) ), Ws), Ws \== [], K1 is K - 1, \+ ( member(W, Ws), \+ ( W \== '$other', ( ck_loaded_out(W, P) -> true ; ck_strip_casts(W, id(M)), atom(M), M \== N, M \== P, ck_out_local(M, P, B, K1) ) ) ).
%% ... AND REALLOC'S OLD BLOCK IS `realloced' (1.6.34; C17 7.22.3.5/3-4): freed where the result is not null, live where it
%% is null. The result's variable is noted beside it (ck_note_realloc/2), and the result's null test refines it
%% (ck_realloc_refine/4): live and still to be given back where the result is null, freed where it is not; with no test
%% its read is a use after free. It was `none', so `q = realloc(p, n); if (q) free(p);' was built, a double free
ck_realloc_loose(St0, P, St) :- ck_set(St0, P, realloced, St1), ck_dangle(St1, P, St).
ck_note_realloc(N, I) :- ck_strip_casts(I, call(id(realloc), [A|_])), ck_strip_casts(A, A1), A1 = id(P), atom(P), !, nb_getval('$ck_reallocs', L), nb_setval('$ck_reallocs', [N-P|L]).
%% ... AND OVER AN OWNER'S, `q = realloc(*buf, n); if (!q) return -1; *buf = q;' of a parameter `char **buf', the growing buffer's idiom, and over
%% an own pointer (1.6.214): the old block is there still where the result is null, C17 7.22.3.5/4; the note stands where the call is
%% the body's one that takes it, so that a pointer consumed otherwise is not given back
ck_note_realloc(N, I) :- ck_strip_casts(I, call(id(realloc), [A|_])), ck_strip_casts(A, A1), ( A1 = deref(id(P)), atom(P), ck_released(P) -> atom_concat('*', P, K) ; fail ), !,
    nb_getval('$ck_body0', B), ( findall(x, ( ck_sub_term(C, B), nonvar(C), ck_takes_place(C, A1) ), [_]) -> nb_getval('$ck_reallocs', L), nb_setval('$ck_reallocs', [N-own(K)|L]) ; true ).
ck_note_realloc(_, _).
ck_takes_place(call(id(F), As), P) :- atom(F), nth1(I, As, A), nonvar(A), ck_strip_casts(A, A1), A1 == P, ( F == realloc -> true ; ck_consumes(id(F), I) -> true ).
ck_takes_place(move(A), P) :- A == P.
%% A LOCAL THAT HOLDS ANOTHER'S VALUE AS IT IS (1.6.126; '$ck_whole', ck_exact_copy/3): a borrow says whose memory a pointer
%% reaches, not where in it -- `t = q' and `t = q + 1' are both borrows of q. A local is WHOLE where every value that the
%% function gives it is a null, another local's value as it is (a cast aside), or a call's result that is no place in an
%% argument and has no tie -- never a sum, an address, a member, a conditional --, where it is not stepped, assigned by
%% a compound operator or named by `&', and where each local that it copies is whole too. A whole local that borrows a
%% whole one holds its very value. Four rules ask it: the null test of a copy of new memory finds the memory's pointer
%% null too, and realloc's old block is refined by a copy of the result's local (`char *q = realloc(p, 8); char *t = q;
%% if (t == NULL) { free(p); return 1; }' was `use after free' of p, then `plain pointer not consumed: 'q''); a free of
%% a borrow of new memory frees it only where the borrow is its copy -- `char *q = p + 1; free(q);' was built, and
%% the run stopped in free (`invalid pointer'); and new memory goes out of its block to the copies alone (ck_hand_out/4)
ck_note_whole(Body) :-
    findall(N-W, ck_ptr_write(Body, N, W), Ws), findall(N, member(N-_, Ws), Ns0), sort(Ns0, Ns),
    findall(N, ( member(N-W, Ws), \+ ck_whole_shape(W) ), B0), sort(B0, Bad0), ck_whole_fix(Ws, Bad0, Bad),
    findall(N, ( member(N, Ns), \+ memberchk(N, Bad) ), Whole), nb_setval('$ck_whole', Whole).
ck_ptr_write(_, N, W) :- nb_current('$ck_ix_on', yes), atom(N), !, ccl_nm_get('$ck_ixw', N, Ws), member(W, Ws).   % (ck_ix_make/1)
ck_ptr_write(Body, N, W) :- ck_sub_term(X, Body), nonvar(X),
    (   X = var(N, _, I), atom(N), I \== none, W = I
    ;   X = assign(Op, L, R), nonvar(L), L = id(N), atom(N), ( Op == '=' -> W = R ; W = '$other' )
    ;   compound(X), X =.. [F, A], memberchk(F, [preinc, predec, postinc, postdec, addr]), nonvar(A), A = id(N), atom(N), W = '$other' ).
%% THE STRUCTS THAT A PLAIN LOCAL POINTER MAY NAME (1.6.214): `struct S *q = c ? &s : &t; q->a = strdup("x"); return 0;' and `q = NULL; if (c) q = h; q->a = ...' over
%% an owner h left s.a, t.a and h->a as they were, a leak that was built with no word, `b = q->a; free(h->a); *b' read the freed block and
%% `clear(q)' made s.a null where q named t. What the pointer was given last on each road stands beside its state, `q.$tg' tg(Rs): an address `s(K)' of a place,
%% another pointer `v(H)', what a pointer of the same kind names, or `other', a null none; a join has both roads'. What is stored or replaced through such a pointer is
%% stored in each of them, or in none (ck_weak_store/4, ck_weak_arg/5): a null field may hold memory after it
ck_note_targets(B, Ps) :- findall(P, ( ( ck_sub_term(V, B), nonvar(V), V = var(P, T, _) ; member(param(T, P), Ps) ), atom(P), ck_tg_ptr(P, T) ), Ns0), sort(Ns0, Ns), nb_setval('$ck_targets', Ns),
    ( Ns == [] -> Ss = [] ; findall(P, ( ck_sub_term(X, B), nonvar(X), ck_tg_step(X, P), memberchk(P, Ns) ), Ss0), sort(Ss0, Ss) ), nb_setval('$ck_tg_stepped', Ss).   % one that is stepped names what stands beside the struct too
ck_tg_step(assign(Op, id(P), _), P) :- Op \== '=', atom(P).
ck_tg_step(X, P) :- compound(X), X =.. [F, id(P)], atom(P), memberchk(F, [postinc, preinc, postdec, predec]).
ck_tg_ptr(P, T0) :- ck_ref_as_ptr(T0, T), \+ ck_own_type(T), catch(ck_pointee_fields(P, T, _), _, fail).
ck_tg_note(N, R, St0, St) :- nb_getval('$ck_targets', Ns), Ns \== [], memberchk(N, Ns), !, ck_tg_pointee(id(N), PT), findall(X, ( ck_tg_value(R, PT, St0, X) ; X = other, nb_getval('$ck_tg_stepped', Ss), memberchk(N, Ss) ), Xs0), sort(Xs0, Xs), ck_tg_moved(N, St0, St1),
    atom_concat(N, '.$tg', K), ( ck_state(St1, K, _) -> ck_set(St1, K, tg(Xs), St) ; ck_declare_under(St1, N, K, tg(Xs), St) ).
ck_tg_note(_, _, St, St).
ck_tg_value(W0, PT, St, X) :- ck_strip_casts(W0, W),
    (   W = id(H), atom(H) -> ( ck_tg_of(H, St, Rs) -> member(X, Rs) ; ck_tg_pointee(W, HT), ck_same_type(HT, PT) -> X = v(H) ; X = other )   % a pointer of another type, by a cast, is another value
    ;   W = addr(E), nonvar(E), E = cond(_, A, B) -> ( ck_tg_value(addr(A), PT, St, X) ; ck_tg_value(addr(B), PT, St, X) )
    ;   W = addr(E), nonvar(E), E = deref(P) -> ck_tg_value(P, PT, St, X)
    ;   W = addr(E), nonvar(E), catch(ck_path(E, K), _, fail), catch(ccl_type_of(E, ET), _, fail), ck_same_type(ET, PT) -> X = s(K)
    ;   ck_null(W) -> fail
    ;   W = cond(_, A, B) -> ( ck_tg_value(A, PT, St, X) ; ck_tg_value(B, PT, St, X) )
    ;   W = comma(_, B) -> ck_tg_value(B, PT, St, X) ; W = assign('=', _, B) -> ck_tg_value(B, PT, St, X) ; X = other ).
ck_tg_pointee(E, PT) :- ( catch(ccl_type_of(E, T0), _, fail), catch(ccl_resolve_type(T0, ptr(_, PT0)), _, fail) -> PT = PT0 ; PT = none ).
ck_tg_of(P, St, Rs) :- atom(P), nb_getval('$ck_targets', Ns), Ns \== [], memberchk(P, Ns), atom_concat(P, '.$tg', K), ck_state(St, K, tg(Rs)).
%% a place behind a pointer that the function moves on, `b = &p->v; p = p->next;', is another place after it
ck_tg_moved(N, st(Frs0), st(Frs)) :- atom_concat(N, '->', N1), findall(fr(Os, D), ( member(fr(Os0, D), Frs0), findall(K-S, ( member(K-S0, Os0), ( S0 = tg(Rs0) -> findall(R, ( member(Q, Rs0), ( ( Q = v(N) ; Q = s(K1), sub_atom(K1, 0, _, _, N1) ) -> R = other ; R = Q ) ), Rs1), sort(Rs1, Rs), S = tg(Rs) ; S = S0 ) ), Os) ), Frs).
%% the own keys that a member chain through such a pointer may be, those that the state holds
ck_tg_keys(E, St, Ys) :- ck_tg_root(E, P, Ref), ck_tg_of(P, St, Rs), ck_lv_chain(E, P, Ref, K), \+ ck_state(St, K, _), atom_concat(P, S, K), findall(Y, ( member(R, Rs), ck_tg_key(R, S, Y), ck_state(St, Y, _) ), Ys0), sort(Ys0, Ys).
ck_tg_root(E, _, _) :- var(E), !, fail.
ck_tg_root(arrow(id(P), _), P, no) :- !, atom(P).
ck_tg_root(member(E, _), P, Ref) :- nonvar(E), ( E = id(P) -> ck_is_ref(P), Ref = yes ; ( E = deref(id(P)) ; E = index(id(P), _) ) -> Ref = no ; ck_tg_root(E, P, Ref) ), !, atom(P).
ck_tg_key(v(H), S, Y) :- atom_concat(H, S, Y).
ck_tg_key(s(K), S, Y) :- atom_concat('->', S1, S), atomic_list_concat([K, '.', S1], Y).
%% ... the one key, where the pointer names one struct on every road here: a free or a move of the field is of that one, `struct node *q = p; own struct node *r = move(q->next);' (1.6.214)
ck_tg_owner(E, St, Y) :- ck_tg_keys(E, St, [Y]), ck_tg_root(E, P, _), ck_tg_of(P, St, [R]), R \== other, ck_state(St, Y, S), ck_owner_state(S).
%% a store through it: each of the places may hold the value, and lose what it held
ck_weak_store(L, R, St0, St) :- ck_tg_keys(L, St0, Ys), Ys \== [], !, ( ck_null(R) -> S = null ; S = live ),
    (   ck_tg_root(L, P, _), ck_tg_of(P, St0, Rs), \+ memberchk(other, Rs)   % ... named structs alone: a field that holds memory would be lost, and where there is one struct the field holds the value
    ->  ( member(Y, Ys), findall(S1, ( St0 = st(Frs), member(fr(Os, _), Frs), member(Y1-S1, Os), Y1 == Y ), [S0]), memberchk(S0, [live, partial]) -> ck_fail(owner_overwritten, Y, assign('=', L, R)) ; true ),   % (a name that a block takes again tells nothing)
         ( Rs = [_] -> ck_set_all(St0, Ys, S, St) ; ck_weak_keyed(Ys, S, St0, St) )
    ;   ck_weak_keyed(Ys, S, St0, St) ).
ck_weak_store(_, _, St, St).
ck_weak_set(Ys, S, St0, St) :- ck_dangle_all(St0, Ys, St1), ck_note_replaced(Ys), ck_weak_keyed(Ys, S, St1, St).
ck_weak_keyed([], _, St, St).
ck_weak_keyed([Y|Ys], S, st(Frs), St) :- findall(fr(Os1, D), ( member(fr(Os, D), Frs), ck_weak_keys(Os, Y, S, Os1) ), Frs1), ck_weak_keyed(Ys, S, st(Frs1), St).
%% ... in every block that declares the name: a block's own `s' hides the one that the pointer names, whose field holds the memory
ck_weak_keys([], _, _, []).
ck_weak_keys([K-S0|Os], Y, S, [K-S1|Os1]) :- ( K == Y, ck_owner_state(S0) -> ck_merge_state(S0, S, S1) ; S1 = S0 ), ck_weak_keys(Os, Y, S, Os1).
%% a call that takes it: the own fields of each of them but those that the callee leaves alone
ck_weak_arg(A0, Callee, I, St0, St) :- ck_tg_named(A0, P), ck_tg_of(P, St0, Rs), ck_may_replace(Callee, I), !,
    findall(Y-S, ( member(R, Rs), ( R = v(K) ; R = s(K) ), ck_own_under(St0, K, Fs0), ck_lv_split(Callee, I, K, St0, Fs0, Fs, Ns), member(Y, Fs), ( memberchk(Y, Ns) -> S = null ; S = live ) ), Ys0), sort(Ys0, Ys),
    findall(Y, member(Y-null, Ys), Ns1), findall(Y, member(Y-live, Ys), Ls1), ck_weak_set(Ns1, null, St0, St1), ck_weak_set(Ls1, live, St1, St).
ck_weak_arg(_, _, _, St, St).
%% the argument names one struct, the one of that key
ck_tg_exact(A0, St, K) :- ( ck_tg_named(A0, N) -> ( ck_tg_of(N, St, Rs) -> Rs = [_] ; N == K -> true ; ck_is_param(N) ) ; ck_strip_casts(A0, addr(_)) ).
ck_tg_named(A0, P) :- ck_strip_casts(A0, A), nonvar(A), ( A = id(P) -> true ; A = addr(id(P)), ck_is_ref(P) ), atom(P).
ck_whole_shape(W) :- W \== '$other', ck_whole_value(W, V),
    (   ck_null(V) -> true
    ;   V = id(X), atom(X) -> true
    ;   V = alloc(_, _, _) -> true        % C++: a new-expression's allocation (1.6.128)
    ;   V = call(id(F), As), atom(F), \+ ck_library_place(F, As, _), \+ ( ccl_lang(cpp), cpp_library_function(F) ),
        \+ ( catch(ccl_declared(F, T), _, fail), ck_fn_sig(T, fn(R, _, _)), ccl_tie_of(R, _) ) ).
ck_whole_fix(Ws, Bad0, Bad) :-
    findall(N, ( member(N-W, Ws), \+ memberchk(N, Bad0), W \== '$other', ck_whole_value(W, V), nonvar(V), V = id(X), atom(X), memberchk(X, Bad0) ), New0), sort(New0, New),
    ( New == [] -> Bad = Bad0 ; append(Bad0, New, Bad1), ck_whole_fix(Ws, Bad1, Bad) ).
ck_whole(N) :- atom(N), nb_current('$ck_whole', Ws), memberchk(N, Ws).
%% N holds P's very value: the same local, or a whole borrow of a whole pointer
ck_exact_copy(St, N, P) :- atom(N), ( N == P -> true ; ck_state(St, N, borrow(P)), atom(P), ck_whole(N), ck_whole(P) ).
ck_strip_casts(cast(_, X), Y) :- !, ck_strip_casts(X, Y).
ck_strip_casts(X, X).
%% the value that a write gives, casts aside; IN C++ A NEW-EXPRESSION'S BLOCK IS ITS `$new' (1.6.128): `int *p = new int(3); int *q =
%% p; delete q;' was `a borrow consumed: 'q'' since 1.6.126 -- the desugaring's block was no whole shape, so p was no whole
%% pointer and q no copy of it -- and so was `delete (S2 *) p0', whose `$del' copies p0 (test/cpp/run/vslotorder.cpp)
ck_whole_value(W, V) :- nonvar(W), W = cast(_, X), !, ck_whole_value(X, V).
ck_whole_value(W, V) :- nonvar(W), W = ccast(_, _, X), !, ck_whole_value(X, V).   % C++'s named casts
ck_whole_value(W, V) :- nonvar(W), W = stmt_expr(block(Is)), is_list(Is), append(_, [expr(_, id(N))], Is), atom(N), atom_concat('$at', _, N), member(declaration(_, _, _, Vs), Is), memberchk(var(N, _, I), Vs), !, ck_whole_value(I, V).   % a placement new's is the address that it was given (1.6.214): `B *b = new (p) B; b->~B(); ::operator delete(p);'
ck_whole_value(W, V) :- nonvar(W), W = stmt_expr(block(Is)), is_list(Is), append(_, [expr(_, E)], Is), !, ck_whole_value(E, V).
ck_whole_value(W, V) :- nonvar(W), W = call(id(F), [A|_]), atom(F), ck_answers_first(F), !, ck_whole_value(A, V).   % `p = strcpy(p, s)' (1.6.214)
ck_whole_value(W, V) :- nonvar(W), W = call(id(F), [_, _, A]), atom(F), ck_reopens(F), !, ck_whole_value(A, V).   % the stream that it was given (1.6.214)
ck_whole_value(W, V) :- nonvar(W), W = assign('=', _, R), !, ck_whole_value(R, V).   % `p = q = strdup(s)' (1.6.214)
ck_whole_value(W, W).
%% the C library's functions whose result is their first argument as it is (C17 7.24.2, 7.24.3, 7.24.6.1, 7.29.4)
ck_answers_first(F) :- memberchk(F, [memcpy, memmove, memset, strcpy, strncpy, strcat, strncat, wmemcpy, wmemmove, wmemset, wcscpy, wcsncpy, wcscat, wcsncat]), !.
ck_answers_first(F) :- atom_concat('__builtin_', G, F), !, ck_answers_first(G).
ck_answers_first(F) :- atom_concat('__', R, F), atom_concat(G, '_chk', R), ck_answers_first(G).
ck_realloc_refine(assign('=', id(Q), _), Side, St0, St) :- !, ck_realloc_refine(id(Q), Side, St0, St).
ck_realloc_refine(id(Q), null, St0, St) :- atom(Q), nb_getval('$ck_ra_any', yes), atom_concat(Q, '.$ra', KR), ck_state(St0, KR, ra(_)), !, ck_ra_null(Q, St0, St).   % an owner's block (1.6.214)
ck_realloc_refine(id(Q), Side, St0, St) :- atom(Q), nb_current('$ck_reallocs', L), findall(P, member(Q-P, L), Ps), Ps \== [], !, foldl(ck_realloc_side(Side), Ps, St0, St).
ck_realloc_refine(id(T), Side, St0, St) :- atom(T), ck_state(St0, T, borrow(Q)), ck_exact_copy(St0, T, Q), nb_current('$ck_reallocs', L), memberchk(Q-_, L), !, ck_realloc_refine(id(Q), Side, St0, St).   % a copy of the result's local (1.6.126)
ck_realloc_refine(_, _, St, St).
ck_realloc_side(Side, own(K), St0, St) :- !, ( Side == null, ck_state(St0, K, moved) -> ck_set(St0, K, live, St) ; St = St0 ).
ck_realloc_side(Side, P, St0, St) :- ( ck_state(St0, P, realloced) -> ( Side == null -> ck_set(St0, P, loose, St) ; ck_set(St0, P, freed, St) ) ; St = St0 ).
ck_loose_taken(E, St0, St) :- ( ck_carries_none(E) -> St = St0 ; ck_borrows_from(E, St0, P), ck_state(St0, P, loose) -> ck_set(St0, P, none, St) ; St = St0 ).
%% ... NEVER BY AN ARITHMETIC VALUE (0.238): `return p[0] - 1' hands the caller an int, and the block stays the function's
%% to give back -- it was taken, and the leak never seen. A class's value may take it (a `unique_ptr' made from it)
ck_carries_none(E) :- catch(ccl_type_of(E, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, T1), _, fail), ccl_is_arith(T1).
%% the borrows of a loose pointer, once an owner holds its memory, borrow the owner
ck_retarget(st(Frs), P, Key, st(Frs1)) :- ck_retarget_frames(Frs, P, Key, Frs1).
ck_retarget_frames([], _, _, []).
ck_retarget_frames([fr(Os, D)|T], P, K, [fr(Os1, D)|T1]) :- ck_retarget_owners(Os, P, K, Os1), ck_retarget_frames(T, P, K, T1).
ck_retarget_owners([], _, _, []).
ck_retarget_owners([N-borrow(P)|T], P, K, [N-borrow(K)|T1]) :- !, ck_retarget_owners(T, P, K, T1).
ck_retarget_owners([X|T], P, K, [X|T1]) :- ck_retarget_owners(T, P, K, T1).
%% a borrow of P bound to N: within N's tie when N has one, else a plain borrow
ck_bind_var(N, P, Form, St0, St) :-
    (   ck_declared_tie(N, R) -> ( ck_within(St0, R, P) -> true ; ck_fail(tie_mismatch, N, Form) ), ck_tied_state(St0, R, S), ck_set(St0, N, S, St)
    ;   ck_anchor_lent(P, St0, St1), ck_declare_borrow(St1, N, P, St) ).
%% ... A LOCAL LENT BY A REFERENCE PARAMETER IS ANCHORED AS ONE WHOSE ADDRESS IS TAKEN IS (1.6.288): `{ int k = 7; t = std::bind(f, std::ref(k)); }' and a use of t after the block built, since k had no state that
%% its block's end could find
ck_anchor_lent(P, St0, St) :- ( atom(P), ccl_lang(cpp), ck_is_local(P), \+ ck_is_ref(P) -> ck_anchor_local(P, St0, St) ; St = St0 ).
%% the state of something tied to root R now: dangling when R is gone
ck_tied_state(St, R, S) :-
    (   ck_state(St, R, RS) -> ( memberchk(RS, [moved, partial]) -> S = dangling(R) ; RS = dangling(R1) -> S = dangling(R1) ; S = borrow(R) )
    ;   S = borrow(R) ).
%% what an expression borrows from: an owner named, a field, through arithmetic,
%% a cast, the address of an element or a member, another borrow
%% (an anchored plain variable's VALUE borrows nothing -- only its address does,
%% and a local array's value, which is its address)
ck_borrows_from(member(E, F), St, _) :- ck_temporary_part(E, St), ck_hs_type(member(E, F), ptr(_, _)), !, fail.   % a pointer read out of the temporary that a reference keeps, `const S &r = one(2); return r.n;', is what the call put there, as an object's is (1.6.214)
ck_borrows_from(scoped(_, N), St, P) :- !, ck_borrows_from(id(N), St, P).        % C++ (M6): a qualified name is its bare name
ck_borrows_from(ccast(_, _, E), St, P) :- !, ck_borrows_from(E, St, P).
ck_borrows_from(call(id(F), _), _, '$alloca') :- memberchk(F, [alloca, alloca_uninitialized, alloca_with_align, '__builtin_alloca', '__builtin_alloca_uninitialized', '__builtin_alloca_with_align']), !.   % THE FRAME'S MEMORY (1.6.54): `__builtin_alloca(n)', `alloca' to the walk (ck_lib_calls/2), is a borrow of no local, the key `$alloca' that no name is (the words' `alloca', ck_unmark/2), which ends with the function -- no owner frees it, and it leaves the function as a local's address would not
%% A LOCAL THAT HOLDS BORROWS IN ITS STORAGE (0.217, ck_hold_key/6): its value carries what it holds -- a struct with a
%% pointer member given `&x', a library object handed one --, the borrow that can dangle first; its address is its own
ck_borrows_from(E, St, P) :- nb_getval('$ck_fl2_held', yes), ck_mh_value(E, St, Ps), !, Ps = [_|_], ck_first_of(Ps, P).   % what a place in new memory holds, `t = s[1].ud' (1.6.214)
ck_borrows_from(id(N), St, P) :- ck_holder(N), \+ ck_arrlocal(N), ck_held_borrow(St, N, P), !.
ck_borrows_from(id(N), St, P) :- ck_state(St, N, S), !, \+ ck_plain_null(St, id(N)), ( S == anchor -> ck_local_type(N, T), ccl_resolve_type(T, arr(_, _)), P = N ; ck_borrow_source(N, S, P) ).
ck_borrows_from(E, St, P) :- ( E = index(_, _) ; E = member(_, _) ), ck_elem_key(E, K), ck_elem_holds(St, K, Ss, Own), findall(P0, ( member(S, Ss), ( S = borrow(P0) ; S = dangling(P0) ) ), Bs), ( Bs \== [] ; Own == yes ), !, Bs = [_|_], ck_first_of(Bs, P).   % one element of a local array (1.6.214, ck_elem_key/2)
ck_borrows_from(member(E, F), St, P) :- ck_path(member(E, F), K), ck_state(St, K, S), !, ck_borrow_source(K, S, P).
ck_borrows_from(member(E, F), St, P) :- ck_own_elem(member(E, F), K), ck_state(St, K, array), !, P = K.   % an own field of an element of a global array of records: a borrow of its key (1.6.128)
ck_borrows_from(arrow(E, F), St, P) :- ck_path(arrow(E, F), K), ck_state(St, K, S), !, ck_borrow_source(K, S, P).
ck_borrows_from(arrow(E, F), St, P) :- ck_own_elem(arrow(E, F), K), ck_state(St, K, array), !, P = K.   % ... of the element that a pointer names (1.6.214)
%% A PLACE THROUGH A LOCAL POINTER OR A LOCAL REFERENCE IS THE PLACE IT NAMES (0.303; ck_resolve/3, 0.217's): `bp->data' over
%% `buf *bp = &b' is `b.data', whose state the check holds, where the pointer's own key holds none -- so it was a borrow of b,
%% which no call that replaces b's own fields ends, and `growb(bp, &bp->data[0])' was taken
ck_borrows_from(E, St, P) :- ( E = member(_, _) ; E = arrow(_, _) ), ck_resolved_key(E, St, K), ck_state(St, K, S), !, ck_borrow_source(K, S, P).
ck_borrows_from(E, St, P) :- ck_step_of(E, X), !, ck_borrows_from(X, St, P).
ck_borrows_from(bin('+', A, B), St, P) :- ck_int_plus_ptr(A, B), !, ck_borrows_from(B, St, P).   % `2 + p' borrows what p does (1.6.80)
ck_borrows_from(bin(Op, A, _), St, P) :- memberchk(Op, ['+', '-']), !, ck_borrows_from(A, St, P).
ck_borrows_from(E, St, P) :- ( E = preinc(A) ; E = predec(A) ; E = postinc(A) ; E = postdec(A) ), !, ck_borrows_from(A, St, P).   % a step's value, as `p + 1''s (1.6.219): `if (k) a = ++m;' over a borrow `m' was new memory on one road, a valid program
ck_borrows_from(cast(_, A), St, P) :- !, ck_borrows_from(A, St, P).
ck_borrows_from(dyncast(A, _, _, _), St, P) :- !, ck_borrows_from(A, St, P).   % the object a dynamic_cast finds is the one it was given (0.108)
ck_borrows_from(dyncast_ref(A, _, _, _), St, P) :- !, ck_borrows_from(A, St, P).
%% &a[i] OVER A POINTER IS a + i (0.265; CCLLIB.md's phase 0.8, in C; C17 6.5.2.1/2, 6.5.3.2/3): a place in what the
%% pointer points to, its borrow -- a pointer member's (`&v.data[0]' of an own buffer), a parameter's, a pointer or an
%% array that C adjusts to one (6.7.6.3/7), a local pointer's. The address was traced as `&a''s: `&v.data[0]' traced &v,
%% a struct that borrows nothing, and was fresh memory, `plain pointer not consumed'; `int *f(int *p) { return &p[1]; }'
%% traced the parameter's own storage (0.219) and was `a borrow leaves the function', where `p + 1' was taken. An array,
%% and a pointer whose borrow the check does not trace, keep the clause below. In C++ too (0.272; [expr.sub]/1,
%% [expr.unary.op]/3): the desugaring leaves `[]' over a pointer alone
ck_borrows_from(call(id(F), Args), St, P) :- ck_cont_op(F, Args, V, Op), ck_cont_value(Op, E), ck_cont_states(St, V, E, Ss), findall(P0, ( member(S, Ss), ( S = borrow(P0) ; S = dangling(P0) ) ), Bs), Bs = [_|_], !, ck_first_of(Bs, P).
ck_borrows_from(assign(Op, L, R), St, P) :- !, ( ck_borrows_from(R, St, P0) -> P = P0 ; Op == '=', ck_static_value(R) -> fail ; ck_borrows_from(L, St, P) ).   % the value of an assignment is its left operand's (1.6.214; C17 6.5.16/3): `p = q = strdup(s);' made two pointers of new memory of one, so `free(p); free(q);' was built and `free(p);' alone refused
ck_borrows_from(E, St, P) :- ck_stepped(E, L), !, ck_borrows_from(L, St, P).   % ... `r = q++': what q borrows
ck_borrows_from(addr(X), St, P) :- ck_ref_cast(X, E), !, ck_borrows_from(addr(E), St, P).   % `&static_cast<B &>(d).b' (1.6.214)
ck_borrows_from(addr(E), St, P) :- ck_effect_place(E, X), !, ck_borrows_from(addr(X), St, P).   % C++: the address of the place an effect names (1.6.13): `&(g(), b)', `int &r = (a = 1);'
ck_borrows_from(addr(index(A, _)), St, P) :- ck_points_into(A), ck_borrows_from(A, St, P0), !, P = P0.
ck_borrows_from(addr(index(A, _)), St, P) :- !, ck_borrows_from(addr(A), St, P).             % &a[i], &c.f: what &a, &c borrow (an anchor, an owner's slot)
ck_borrows_from(addr(E), St, P) :- ( E = member(A, _) ; E = index(A, _), ck_array_typed(A) ), ccl_lang(cpp), ck_lib_call_place(A), ck_lib_chain_root(A, 8, R), !, ck_borrow_of(R, St, P).   % `&v[0].b', a member of what a library's member answers by reference (1.6.214): `plain pointer not consumed'
ck_borrows_from(addr(member(A, _)), St, P) :- !, ck_borrows_from(addr(A), St, P).
ck_borrows_from(addr(arrow(A, _)), St, P) :- !, ck_borrows_from(A, St, P).
ck_borrows_from(addr(deref(A)), St, P) :- !, ck_borrows_from(A, St, P).                       % &*p: what p borrows (0.132) -- a reference bound to `*it', which every `for (auto&& x : r)' over raw-pointer iterators makes (std::array, std::string_view, the empty and single views), was fresh memory, `plain pointer not consumed'
ck_borrows_from(addr(id(N)), St, P) :- ck_is_ref(N), !, ck_state(St, N, S), ck_borrow_source(N, S, P).   % C++: &x of a reference is the pointer held
ck_borrows_from(id(N), St, P) :- ck_is_ref(N), !, ck_local_type(N, ptr(_, RT)), ck_carries_type(RT), ck_state(St, N, S), ck_borrow_source(N, S, P).   % its value: what it refers to
%% THE ADDRESS OF A POINTER OR ARRAY PARAMETER is a borrow of the parameter's own storage (0.219), keyed `&p' apart from p,
%% which keys what p points to, the caller's: anchored in the function's outer frame (ck_param_selves/2) and short-lived
%% (ck_short_lived/1). `int **f(int *p) { return &p; }' answered p's referent and was accepted, a dead parameter's address
ck_borrows_from(addr(id(N)), _, K) :- atom(N), ck_is_param(N), \+ ck_is_ref(N), \+ ck_param_storage(N), !, atom_concat('&', N, K).
%% THE ADDRESS OF A LOCAL is a borrow of the local: an anchored one's, an owner's slot, and one that holds a borrow -- a
%% pointer, a view, an iterator (0.217): `&p' over `int *p = q' answered what p points to, so `int **f(int *q) { int *p = q;
%% return &p; }' and the address of a local view of a static string returned were accepted, each a dead local's address
ck_borrows_from(addr(id(N)), St, P) :- !, ck_state(St, N, S),
    (   S == anchor -> P = N
    ;   ( S = borrow(_) ; S = dangling(_) ), ck_is_local(N), \+ ck_is_param(N) -> P = N
    ;   ck_borrow_source(N, S, P) ).
%% what a borrowed pointer reaches -- a member, an element, what it points to -- is borrowed from the same
ck_borrows_from(arrow(E, _), St, P) :- !, ck_borrows_from(E, St, P).
ck_borrows_from(member(E, F), St, P) :- ck_storage_base(E, N), ck_state(St, N, anchor), ck_array_member(E, F), !, P = N.   % the array member of an anchored local struct: a borrow of the struct (0.108)
ck_borrows_from(member(E, F), St, P) :- !, ( ck_borrows_from(E, St, P0) -> P = P0 ; ck_tg_keys(member(E, F), St, Ys), Ys = [_|_], ck_first_of(Ys, P) ).   % ... or an own field of the structs that a C++ reference may name, `S &q = c ? s : t; q.a' (1.6.214)
ck_borrows_from(index(A, _), St, P) :- ck_held_key_array(A, K), atom_concat(K0, '.$held', K), ck_under_states(St, K0, Ps), findall(P0, ( member(HK-S, Ps), ( HK == K ; sub_atom(HK, _, _, _, '.[') ), ( S = borrow(P0) ; S = dangling(P0) ) ), Bs), Bs = [_|_], !, ck_first_of(Bs, P).   % an element's value: what the array's elements hold (0.217)
ck_borrows_from(index(A, _), _, P) :- ck_local_elem(A, N), !, P = static(N).   % AN ELEMENT'S POINTER IS NOT ITS ARRAY'S STORAGE (1.6.214; C17 6.5.2.1/2): `const char *n[2] = { "x", "y" }; return n[i];' was `a borrow leaves the function: 'n''
ck_borrows_from(index(A, _), St, P) :- !, ck_borrows_from(A, St, P).
ck_borrows_from(deref(E), St, P) :- !, ck_borrows_from(E, St, P).
ck_borrows_from(cond(_, A, B), St, P) :- !, ( ck_borrows_from(A, St, PA) -> ( ck_borrows_from(B, St, PB) -> ck_merge_state(borrow(PA), borrow(PB), borrow(P)) ; P = PA ) ; ck_borrows_from(B, St, P) ).   % of two arms that borrow, the one that can dangle first, as a join keeps (1.6.153): `c ? g : &x' borrowed g alone, and outlived x
ck_borrows_from(comma(_, B), St, P) :- !, ck_borrows_from(B, St, P).
ck_borrows_from(stmt_expr(block(Is)), St, P) :- append(_, [expr(_, id(N))], Is), atom(N), ( atom_concat('$at', _, N) ; atom_concat('$new', _, N) ),   % A NEW-EXPRESSION'S RESULT, `$new', what its block's allocation borrows (alloc/3, 0.202); A PLACEMENT NEW'S RESULT is the address it was given (0.112): the desugaring's `$at', declared in the block from that address and never assigned again, borrows what the address borrows -- `int *p = new (buf) int(7)' over a local buffer had read as a loose pointer, `plain pointer not consumed'
    member(declaration(_, _, _, Vs), Is), memberchk(var(N, _, I), Vs), I \== none, !, ck_borrows_from(I, St, P).
%% A LIBRARY OBJECT MADE IN A BLOCK BORROWS WHAT ITS MEMBERS ARE HANDED THERE (0.216, ck_lib_handed/4): the desugaring's
%% `$tmp' or `$ret', declared in the block and built there by the library's constructor -- `return std::function<int()>([&x]
%% { return x; })', `std::string_view(buf)', the move out of a parameter by value `return v' -- is a borrow of what its
%% arguments borrow, the closure's captures among them
ck_borrows_from(stmt_expr(block(Is)), St, P) :- append(_, [expr(_, id(N))], Is), atom(N), member(declaration(_, _, _, Vs), Is), memberchk(var(N, _, _), Vs),
    member(expr(_, call(id(F), [addr(id(N))|As])), Is), atom(F), cpp_library_function(F), ck_lib_handed(As, none, St, P), !.
ck_borrows_from(stmt_expr(block(Is)), St, P) :- append(_, [expr(_, id(N))], Is), atom(N), atom_concat('$tmp', _, N), member(I, Is), ck_tmp_member(I, N, V), ck_borrows_from(V, St, P), !.   % AN AGGREGATE OR A CLOSURE THAT THE DESUGARING MAKES MEMBER BY MEMBER (1.6.196): `[p, s]' of a pointer and a class's value held the borrow of p, as the compound literal of `[p]' does, and was `no owner behind: 'l''
ck_borrows_from(E, St, P) :- ck_ctor_made(E, St, P), !.   % ... and one that its constructor fills with an argument's address (1.6.294), `return C(x);' over `C(int &a) : q(&a)'
ck_borrows_from(stmt_expr(B), St, P) :- ck_block_value(B, E), !, ck_borrows_from(E, St, P).   % ... a block of declarations alone, then its value (1.6.22)
ck_borrows_from(stmt_expr(block(Is)), St, P) :- append(_, [expr(_, E)], Is), !, ck_borrows_from(E, St, P).
%% A CLOSURE THAT A FUNCTION OF THE PROGRAM GIVES BACK HOLDS WHAT IT CAPTURED OF THE ARGUMENTS, by its flows (1.6.294; [expr.prim.lambda.capture]/10): `add(std::string("a"))("b")("c")' over `[](auto a) { return [a](auto b)
%% { return [a, b](auto c) { ... }; }; }' was `no owner behind: 'a temporary'', and C++ has no place for a tie on a closure's type
ck_borrows_from(call(id(F), Args), St, P) :- ck_closure_gives(call(id(F), Args), Ss), !, findall(P0, ( member(S, Ss), once(ck_closure_src(S, F, Args, St, P0)) ), Ps), ( Ps = [_|_] -> ck_first_of(Ps, P) ; P = static(F) ).
ck_borrows_from(alloc(_, _, Call), St, P) :- !, ck_borrows_from(Call, St, P).   % A NEW-EXPRESSION'S BLOCK borrows what its allocation function's result borrows (0.202): an arena's `void *operator new(std::size_t, Arena &a) tie a' hands back memory of `a'
%% A CLOSURE BORROWS WHAT ITS CAPTURES BORROW (0.100): the desugaring makes a lambda a compound literal of the
%% captures' values, `&x' for a reference capture and `this' for the object, so a closure local is a borrow of the
%% captured local (an anchor) or of the parameter, and `return f' of one that holds `&x' is borrow_escapes where a
%% dangling reference had compiled and run -- the hole 0.59 named. A by-value capture of a plain value borrows nothing.
%% A COMPOUND LITERAL OF A BLOCK IS AN OBJECT OF THE BLOCK (1.6.31; C17 6.5.2.5/5): its address, and an array's value, which
%% decays to its first element's, are a borrow of `a compound literal', which no owner takes, no free consumes and no
%% return gives out, as a local's -- `free(&(int){ 7 })', `own int *o = (int[]){ 1, 2 }; free(o);' and `return &(struct p){
%% 1 };' each built, the first two aborted in free and the last read a dead frame. A static one is static storage
%% (ck_static_complit/1), and C++ takes no address of one (cpp_complit_addr_words/2)
ck_borrows_from(addr(compound_lit(_, _)), _, 'a compound literal') :- !.
ck_borrows_from(compound_lit(T, _), _, 'a compound literal') :- catch(ccl_resolve_type(T, arr(_, _)), _, fail), !.
%% ... of several items' borrows the one that dangles first (1.6.214): `*b = (struct R){ b->q->p, &u };' was the first item's, a parameter's,
%% and u's address left the function
ck_borrows_from(compound_lit(T, init(Items)), St, P) :- ck_ref_record(T), findall(P0, ( ck_ref_item(T, Items, V), once(ck_place_borrow(V, St, P0)) ), Ps), Ps = [_|_], !, ck_first_of(Ps, P).
ck_borrows_from(compound_lit(T, init(Items)), St, P) :- findall(P0, ( ck_item_value(Items, V), \+ ck_number_read(V), \+ ck_ref_copied(T, V), once(ck_borrows_from(V, St, P0)) ), Ps), Ps = [_|_], !, ck_first_of(Ps, P).
ck_borrows_from(compound_lit(T, init(Items)), _, static(N)) :- ck_view_type(T), member(item(_, V), Items), ck_static_value(V), !, ck_static_name(V, N).   % a view of static storage (0.295)
%% a call whose result is tied to a parameter borrows from that argument (an
%% own result is an owner instead: fresh, checked against the tie where it lands)
%% A PLAIN POINTER A LIBRARY CLASS'S MEMBER ANSWERS IS A BORROW OF THE OBJECT, never fresh memory:
%% `std::array''s iterators ARE raw pointers, where a vector's are a `__wrap_iter' class and opaque since
%% 0.79 (`ck_carries_'), so the range-for's own `auto __e = a.end()' was a loose pointer and the owner's
%% rule refused it at the scope's end (`plain pointer not consumed'). The library's discipline is its own
%% (0.45's decision), and what its member hands back points INTO the object -- which is what a borrow says,
%% so the lifetime rules still hold rather than the pointer being merely exempted.
ck_borrows_from(call(id(F), _), _, _) :- ccl_lang(cpp), atom(F), catch(ccl_declared(F, fn(FR, _, _)), _, fail), catch(ccl_resolve_type(FR, FT), _, fail), ccl_is_arith(FT), !, fail.   % a number holds none (1.6.294): `std::string_view op = "=="; s.remove_prefix(op.size());' over a member s was `a borrow stored where it cannot be followed'
ck_borrows_from(call(id(F), [A0|_]), _, P) :- ccl_lang(cpp), ck_pool_member(F, gives), !, ck_pool_of(A0, 6, R), ( R = at(P) -> true ; R == static -> P = static(F) ).   % a memory resource's block (1.6.214, ck_pool_of/3)
ck_borrows_from(call(id(F), _), _, _) :- ccl_lang(cpp), ( ck_lib_allocate(F) ; ck_allocator(F) ), !, fail.   % ... BUT AN ALLOCATOR'S BLOCK, fresh memory (0.238, ck_lib_allocate/1), the C library's among them, which a library builtin declares as the library's (1.6.47: `__builtin_strdup(a)' was a borrow of a)
ck_borrows_from(call(id(F), [addr(E)|_]), St, P) :- ccl_lang(cpp), atom(F), ck_temp_storage(F, E, R), !, ck_borrow_of(R, St, P).   % a pointer into a temporary's storage (1.6.214, ck_temp_storage/3)
ck_borrows_from(call(id(F), [addr(E)|_]), St, P) :- ccl_lang(cpp), atom(F), cpp_library_function(F), ck_path_root(E, R), !, ck_borrow_seen(F, R, St, P).
%% ... BUT AN OBJECT THAT A LIBRARY FUNCTION MAKES OF ITS ARGUMENTS HOLDS ONE ONLY WHERE ITS CLASS HAS A PLACE FOR IT (1.6.294): `kids.push_back(std::make_unique<Node>(v));' over `struct Node { int val; Node *up; Node(int); };'
%% was `a borrow stored where it cannot be followed: 'this->kids'', the parameter v taken for what the node keeps; a class with a reference or a pointer to such a type keeps it, `const int &val;'
ck_borrows_from(call(id(F), Args), St, P) :- ccl_lang(cpp), atom(F), ck_maker_fn(F, T), !, catch(ccl_declared(F, fn(_, Ps, _)), _, fail),
    (   member(A, Args), nonvar(A), A \== nullptr, \+ ck_maker_plain(A), ck_borrows_from(A, St, P0) -> P = P0
    ;   nth0(I, Args, E), nonvar(E), nth0(I, Ps, Pm), ( Pm = param(PT, _) ; Pm = param(PT, _, _) ), ( PT = ref(_, _) ; PT = rref(_, _) ), ck_maker_plain(E), ck_path_root(E, R), catch(ccl_type_of(E, ET), _, fail), ck_holds_ref_to(T, ET) -> ck_borrow_of(R, St, P) ).
%% ... OF THE OBJECT THAT A CHAIN OF ITS MEMBERS' CALLS STARTS AT, AND BY A VIRTUAL MEMBER OF A LIBRARY CLASS TOO (1.6.214): `&m.find(1)->second',
%% `v.front().data()', `it->second.c_str()' and `e.what()', `e.category().name()', each a call through the class's table, were `plain
%% pointer not consumed'. A smart pointer's release() gives its object away, new memory as before
ck_borrows_from(call(C, [A|_]), St, P) :- ccl_lang(cpp), ck_lib_callee_of(C), \+ ( C = id(F), sub_atom(F, _, _, _, '.release.') ), ck_lib_chain_root(A, 8, R), !, ( C = id(F1), atom(F1) -> ck_borrow_seen(F1, R, St, P) ; ck_borrow_of(R, St, P) ).
%% ... AND SO IS WHAT A LIBRARY STATIC FUNCTION ANSWERS OVER AN OBJECT IT TAKES BY REFERENCE (0.117): a static member takes a null
%% `this' first, and the object is the first argument whose parameter is a reference -- `std::allocator_traits<A>::allocate(a, n)'
%% hands back memory the allocator `a' manages, so the pointer is a borrow of `a' and not loose memory that nothing consumes
ck_borrows_from(call(id(F), [nullptr|As]), St, P) :- ccl_lang(cpp), atom(F), cpp_library_function(F), ccl_declared(F, fn(_, [_|Ps], _)), ck_ref_object(As, Ps, E), ck_path_root(E, R), !, ck_borrow_of(R, St, P).
%% ... AND A LIBRARY FUNCTION'S POINTER RESULT BORROWS WHAT ITS POINTER ARGUMENTS BORROW (0.117), the first that borrows anything:
%% `std::construct_at(p + 2, 42)' hands back its first argument, `std::find' a place in its range -- not fresh memory
ck_borrows_from(call(id(F), Args), St, P) :- ccl_lang(cpp), atom(F), cpp_library_function(F), member(A, Args), A \== nullptr, \+ ck_lib_container_arg(F, Args, A), ck_borrows_from(A, St, P), !.
%% ... AND WHAT A FREE LIBRARY FUNCTION ANSWERS OVER AN OBJECT IT TAKES BY REFERENCE BORROWS THAT OBJECT (0.216; the owner's
%% decision of 0.190): `Del *d = std::get_deleter<Del>(sp)' points into sp's control block, `std::ref(x)' refers to x,
%% `std::data(v)' into v -- an object that holds no borrow of its own, a pointer's or a view's value being the clause above's.
%% The deleter's pointer was fresh memory, `plain pointer not consumed', and a returned `std::ref' of a local compiled
ck_borrows_from(call(id(F), Args), St, P) :- ccl_lang(cpp), atom(F), cpp_library_function(F), catch(ccl_declared(F, fn(_, Ps, _)), _, fail),
    ck_ref_object(Args, Ps, E), ck_path_root(E, R), \+ ( catch(ccl_type_of(E, ET), _, fail), ET \== unknown, ( ck_carries_type(ET) ; ck_value_like(ET) ) ), !, ck_borrow_of(R, St, P).
ck_borrows_from(call(id(F), [A0|_]), St, P) :- ck_ccl_borrowing_fn(F, _), ck_ccl_holder(A0, Obj), ck_path_root(Obj, R), !, ( ck_held_borrow(St, R, P0) -> P = P0 ; ck_borrow_of(R, St, P) ).   % an element read out of a ccllib instance of borrows: what it holds (1.6.153, ck_ccl_borrowing_fn/2)
ck_borrows_from(call(id(F), As), St, P) :- atom(F), ck_library_place(F, As, A), !, ck_borrows_from(A, St, P).   % a place in an argument's object (0.206, 1.6.83, ck_library_place/3)
ck_borrows_from(call(F, Args), St, P) :- ck_callee_sig(F, fn(R, _, _)), \+ ck_own_type(R), ck_call_tie(call(F, Args), St, P0), !, ck_tied_own(call(F, Args), St, P0, P).
ck_borrows_from(call(id(F), Args), St, P) :- ck_place_args(F, Args, As), member(A, As), ck_borrows_from(A, St, P), !.   % (1.6.214, ck_param_places/1)
%% ... a value read through a reference, `st[n] = Nd{v, h};' of a `const int &v', is copied (1.6.214): v was `a borrow stored where it cannot be followed'. A record with a reference member binds it
ck_ref_copied(T, id(V)) :- ccl_lang(cpp), atom(V), nb_current('$ck_refs', Rs), memberchk(V, Rs), catch(ccl_declared(V, ptr(_, T1)), _, fail), \+ catch(ck_is_pointer_type(T1), _, fail), \+ catch(ck_carries_type(T1), _, fail), \+ catch(ccl_resolve_type(T1, arr(_, _)), _, fail),
    \+ ( catch(( cpp_agg_name(T, C), ccl_tag(C, Ms) ), _, fail), is_list(Ms), member(member(MT, _, _), Ms), ( MT = ref(_, _) ; MT = rref(_, _) ) ), !.
%% ... a number read out of an object borrows nothing of it (1.6.214): `throw Err{ t.at, "expected )" }' in a member function was `a borrow stored where
%% it cannot be followed: 'this'', the int member of its member read as a pointer into the object
ck_number_read(V) :- ( V = member(_, _) ; V = arrow(_, _) ; V = index(_, _) ; V = bin(_, _, _) ), ck_read_type(V, R), !, ccl_is_arith(R).
ck_number_read(bin(_, A, B)) :- ck_number_part(A), ck_number_part(B).
ck_number_part(V) :- ( ck_number_read(V) -> true ; ck_read_type(V, R), ccl_is_arith(R) ).
ck_read_type(V, R) :- catch(( ccl_type_of(V, T), T \== unknown, ccl_resolve_type(T, R) ), _, fail), !.
ck_read_type(member(E, F), R) :- !, ck_read_type(E, T0), ( T0 = ptr(_, T1) -> true ; T1 = T0 ), catch(( ccl_resolve_type(T1, T2), ccl_members_of(T2, Ms), memberchk(member(MT, F, _), Ms), ccl_resolve_type(MT, R) ), _, fail).   % ... through a reference parameter, a pointer to the walk
ck_read_type(index(E, _), R) :- ck_read_type(E, T0), ( T0 = arr(_, T1) ; T0 = ptr(_, T1) ), !, catch(ccl_resolve_type(T1, R), _, fail).
%% ... its sources, each a parameter's value or what a parameter's object holds
ck_closure_gives(call(id(F), Args), Ss) :- ccl_lang(cpp), atom(F), \+ ck_library_fn(F), catch(ccl_declared(F, fn(R, _, _)), _, fail), ck_closure_type(R), ccl_nm_get('$ck_fl2', F, Fl), findall(S, member(S-ret, Fl), Ss), Ss = [_|_],
    \+ ( member(S1, Ss), S1 \= v(_), S1 \= h(_), S1 \= g(_) ), \+ ( member(v(J), Ss), ccl_nth(J, Args, A0), ck_strip_casts(A0, A), ( A = call(_, _) ; A = stmt_expr(_) ; A = alloc(_, _, _) ), ck_fresh_value(A) ).
ck_closure_src(v(J), F, Args, St, P) :- ccl_nth(J, Args, A), ( catch(ccl_declared(F, fn(_, Ps, _)), _, fail), ccl_nth(J, Ps, P0), arg(1, P0, PT), ck_ref_typed(PT), A \= addr(_) -> ck_place_borrow(A, St, P) ; ck_array_typed(A), ck_lvalue_form(A) -> ck_place_borrow(A, St, P) ; A = addr(A1), ck_lvalue_form(A1) -> ck_place_borrow(A1, St, P) ; ck_borrows_from(A, St, P) ).
ck_closure_src(h(J), _, Args, St, P) :- ccl_nth(J, Args, A0), ( A0 = addr(A) -> true ; A = A0 ), ck_storage_base(A, N), atom(N), ( ck_state(St, N, borrow(P)) -> true ; ck_under_states(St, N, Ps), member(_-borrow(P), Ps) ).
ck_closure_src(g(G), _, _, _, static(G)).
ck_closure_value(V) :- nonvar(V), ( V = comma(_, B) -> ck_closure_value(B) ; V = stmt_expr(block(Is)) -> append(_, [expr(_, E)], Is), ck_closure_value(E) ; V = call(_, _), ck_closure_gives(V, _) ), !.
%% what a constructor stores into its object of its arguments, by its flows
ck_ctor_holds(F, As, St, P) :- catch(ccl_declared(F, fn(_, [_|Ps], _)), _, fail), nth0(I, As, A), nonvar(A), J is I + 2, once(( ck_fx_flow_of(F, v(J), o(1)) ; nb_getval('$ck_flows', Fl), member(flow(F, J, 1), Fl) )), nth0(I, Ps, P0), ( P0 = param(PT, _) ; P0 = param(PT, _, _) ),
    ( ck_ref_typed(PT), A \= addr(_) -> ck_lvalue_form(A), ck_place_borrow(A, St, P) ; ck_borrows_from(A, St, P) ), !.
%% the borrow of a place that a reference is bound to; a local whose address nothing took has no state yet, and is its own
ck_place_borrow(V, St, P) :- ( ck_borrows_from(addr(V), St, P0) -> P = P0 ; ck_storage_base(V, N), atom(N), ck_is_local(N), \+ ck_is_ref(N), \+ ck_is_static(N), \+ ck_state(St, N, _), ( ck_is_param(N) -> ck_param_storage(N) ; true ), P = N ).
ck_tmp_member(expr(_, assign('=', member(id(M), _), V)), N, V) :- M == N.
ck_tmp_member(expr(_, bind_ref(member(id(M), _), V)), N, addr(V)) :- M == N.
%% A STATEMENT EXPRESSION OF DECLARATIONS ALONE, THEN ITS VALUE, GIVES THAT VALUE WITH EACH LOCAL'S INITIALIZER IN ITS PLACE
%% (1.6.22): nothing in the block changes a local after its declaration, so `({ const char *t = pick(1); t ? t : "none"; })'
%% is `pick(1) ? pick(1) : "none"' to the check -- static storage where pick's every return is, a borrow where its value
%% borrows -- and was new memory, `plain pointer not consumed'. GNU's `x ?: y' over a call is such a block (ccl_gnu_cond/3)
ck_block_value(block(Is), E) :- is_list(Is), append(Ds, [expr(_, E0)], Is), Ds \== [], forall(member(D, Ds), D = declaration(_, _, _, _)),
    findall(V, ( member(declaration(_, _, _, Vs), Ds), member(V, Vs) ), Vs1), ck_block_map(Vs1, [], Map), Map \== [], ck_subst_ids(E0, Map, E).
%% each local's initializer with the earlier locals' in their places, so that `const char *b = a;' after `const char *a =
%% "x";' is "x" and never an outer a; a local with no initializer, or one that is no name, makes the block no such value
ck_block_map([], Map, Map).
ck_block_map([var(N, _, I)|Vs], Map0, Map) :- atom(N), I \== none, ck_subst_ids(I, Map0, I1), ck_block_map(Vs, [N-I1|Map0], Map).
ck_subst_ids(id(N), Map, I) :- atom(N), memberchk(N-I, Map), !.
ck_subst_ids(T, _, T) :- \+ compound(T), !.
ck_subst_ids(T, Map, T1) :- T =.. [F|As], ck_subst_ids_l(As, Map, As1), T1 =.. [F|As1].
ck_subst_ids_l([], _, []).
ck_subst_ids_l([A|As], Map, [A1|As1]) :- ck_subst_ids(A, Map, A1), ck_subst_ids_l(As, Map, As1).
%% A RESULT TIED TO A STRUCT WITH OWN FIELDS IS A BORROW OF THEM (0.266; CCLLIB.md's phase 0.9, in C): `V *f(S *s, ...)
%% tie s' over `&x', or over a pointer that borrows x, may answer a place in a buffer that x owns -- `&m[k]' over a
%% dictionary, `*dict_index(&m, k)' -- so its borrow is of an own field of x, the first that the state holds, which a
%% call that may replace x's own fields ends with the others (ck_replaced_args/5), as a move or a drop of x ends it. It
%% was a borrow of x, which no such call ends: `int *p = &m[3]; m[9] = 1; *p' read the buffer that the insertion's
%% realloc freed. In C++ too (0.272)
%% ... OF THE FIELD THAT THE RESULT COMES FROM WHERE THE STRUCT OWNS SEVERAL (1.6.214): the one that the tie names, `tie t->a',
%% `tie this->v' (ccl_tie_field_of/2), or the one that every return of the function's body reads (ck_tie_fields/1); of a
%% function whose body says none -- another unit's --, any of them, `'$any'(P, Fs)', which the end of each ends
%% (ck_dangle_owners/3). It was the first in each case: `int *p = getb(&t); free(t.b); *p' over `int *getb(two *t) tie t {
%% return t->b; }' was built, and `free(t.a)' before the same read refused
ck_tied_own(call(F, Args), St, _, P) :- ck_callee_sig(F, fn(R, Ps, _)), ccl_tie_of(R, Y), ck_param_index(Ps, Y, 1, I),
    ccl_nth(I, Args, A0), ck_by_address(A0, params(Ps), I, A), ( ck_replaced_base(A, St, K), ck_own_under(St, K, Fs), Fs \== [] -> true ; nonvar(A), ck_static_under(A, K, Fs) ), Fs = [P0|Rest], !,
    (   Rest == [] -> P = P0
    ;   ( ccl_tie_field_of(R, TF) -> true ; F = id(FN), nb_current('$ck_tie_fields', TFs), memberchk(FN-TF, TFs) ), member(P1, Fs), atom_concat(K, S1, P1), member(Sep, ['.', '->']), atom_concat(Sep, S2, S1), ck_tie_field_fits(S2, TF) -> P = P1
    ;   P = '$any'(P0, Fs) ).
ck_tied_own(_, _, P, P).
ck_tie_field_fits(F, F) :- !.
ck_tie_field_fits(F, TF) :- member(Sep, ['.', '->']), ( atom_concat(TF, Sep, Pre), sub_atom(F, 0, _, _, Pre) ; atom_concat(F, Sep, Pre), sub_atom(TF, 0, _, _, Pre) ), !.
%% the field of its tied parameter that every return of a function's body answers a place of, '$ck_tie_fields' (1.6.214)
ck_tie_fields(Units) :- findall(F-TF, ( ck_unit_item(Units, function(_, _, Ret, F, Ps, _, B)), atom(F), B \== none, ccl_tie_of(Ret, Y), \+ ccl_tie_field_of(Ret, _), memberchk(param(PT, Y), Ps),
        catch(ccl_resolve_type(PT, ptr(_, _)), _, fail), findall(X, ( ck_sub_term(return(_, E), B), ( ck_ret_field(E, Y, B, 0, X0) -> X = X0 ; X = none ) ), Xs0), sort(Xs0, Xs), delete(Xs, null, [TF]), TF \== none ), TFs), nb_setval('$ck_tie_fields', TFs).
ck_ret_field(E, _, _, _, null) :- ck_null(E), !.
ck_ret_field(cast(_, E), Y, B, D, F) :- !, ck_ret_field(E, Y, B, D, F).
ck_ret_field(cond(_, A, C), Y, B, D, F) :- !, ck_ret_field(A, Y, B, D, F1), ck_ret_field(C, Y, B, D, F2), ( F1 == null -> F = F2 ; F2 == null -> F = F1 ; F1 == F2, F = F1 ).
ck_ret_field(bin(Op, A, _), Y, B, D, F) :- memberchk(Op, ['+', '-']), !, ck_ret_field(A, Y, B, D, F).
ck_ret_field(addr(index(A, _)), Y, B, D, F) :- !, ck_ret_field(A, Y, B, D, F).
ck_ret_field(addr(member(E, _)), Y, B, D, F) :- !, ck_ret_field(addr(E), Y, B, D, F).
ck_ret_field(addr(arrow(E, _)), Y, B, D, F) :- E \= id(Y), !, ck_ret_field(E, Y, B, D, F).
ck_ret_field(addr(deref(E)), Y, B, D, F) :- !, ck_ret_field(E, Y, B, D, F).
ck_ret_field(arrow(id(Y), F), Y, _, _, F) :- atom(F), !.
ck_ret_field(member(E, F0), Y, B, D, F) :- atom(F0), !, ck_ret_field(E, Y, B, D, F1), F1 \== null, atomic_list_concat([F1, '.', F0], F).
ck_ret_field(id(N), Y, B, D, F) :- atom(N), N \== Y, D < 4, D1 is D + 1,   % a local whose every value is one's
    findall(E, ( ck_sub_term(X, B), nonvar(X), ( X = var(N, _, E) ; X = assign('=', id(N), E) ), E \== none ), Es), Es \== [],
    findall(F0, ( member(E, Es), ( ck_ret_field(E, Y, B, D1, F1) -> F0 = F1 ; F0 = none ) ), Fs0), sort(Fs0, Fs1), delete(Fs1, null, [F]), F \== none.
%% a pointer's value, not an array's storage, for `&a[i]' (0.265): a pointer-typed place, or a parameter -- a member through a
%% C++ local reference typed as through the pointer it is (ck_lib_obj_type/2; 0.303): `&r.data[0]' over `Buf &r = v' had no
%% type, took the road of an array's element and borrowed v, where it borrows v.data
ck_points_into(id(N)) :- atom(N), ck_is_param(N), \+ ck_is_ref(N), !.
ck_points_into(A) :- ck_lib_obj_type(A, T), catch(ccl_resolve_type(T, T1), _, fail), T1 = ptr(_, _).
%% a container that holds borrows, bound to a function's lvalue reference: its result is in the container (0.217) --
%% `std::back_inserter(dst)', `std::begin(v)' -- where a value's borrow (std::move's) is the clause before it
ck_lib_container_arg(F, Args, A) :- catch(ccl_declared(F, fn(_, Ps, _)), _, fail), ck_ref_object(Args, Ps, E), E == A, catch(ccl_type_of(A, AT), _, fail), AT \== unknown,
    ck_holds_lib_borrow(AT), \+ ck_value_like(AT).
%% A C LIBRARY FUNCTION WHOSE POINTER RESULT LIES IN ITS FIRST ARGUMENT'S OBJECT (C17 7.24.2, 7.24.3, 7.24.5, 7.24.6.1,
%% 7.29.4; C23 7.26.2.2; POSIX's `stpcpy' and `stpncpy', glibc's `mempcpy', `memrchr', `rawmemchr' and `strchrnul'; 0.206):
%% the copies, the concatenations and `memset' answer the destination, the searches a place in the object searched or null,
%% `memccpy' a place in the destination or null -- a borrow of what that argument borrows, never fresh memory: `char *e =
%% memccpy(buf, s, ',', n)' was `plain pointer not consumed'. clang's `__builtin_' spelling of one is the function.
%% ... AND CLANG'S BUILTINS THAT ANSWER THEIR FIRST OPERAND, ALIGNED OR LAUNDERED (1.6.81): `q = __builtin_align_up(p, 16)' and
%% `r = __builtin_assume_aligned(r, 8)' were `plain pointer not consumed'
ck_library_borrow(F) :- memberchk(F, ['__builtin_assume_aligned', '__builtin_align_up', '__builtin_align_down', '__builtin_launder']), !.
ck_library_borrow(F) :- atom_concat('__builtin_', G, F), !, ck_library_borrow(G).
ck_library_borrow(F) :- atom_concat('__', R, F), atom_concat(G, '_chk', R), !, ck_library_borrow(G).   % ... and its _chk form, the library's `__mempcpy_chk' (1.6.112)
ck_library_borrow(F) :- memberchk(F, [memcpy, memmove, memset, memccpy, memchr, strcpy, strncpy, strcat, strncat, strchr, strrchr, strpbrk, strstr,
    wmemcpy, wmemmove, wmemset, wmemchr, wcscpy, wcsncpy, wcscat, wcsncat, wcschr, wcsrchr, wcspbrk, wcsstr,
    stpcpy, stpncpy, wcpcpy, wcpncpy, mempcpy, wmempcpy, memrchr, rawmemchr, strchrnul]), !.
%% ... AND THE OTHER SEARCHES AND EDITS IN PLACE THAT ANSWER A PLACE IN THEIR FIRST ARGUMENT (1.6.83): POSIX's `basename' and
%% `dirname' (the last component, or the path cut short in place), `fgets' (its buffer, or null), BSD's `index' and
%% `rindex', glibc's `memmem', `strcasestr', `strfry' and `memfrob'. Each was new memory to the check, `plain pointer not
%% consumed'
ck_library_borrow(F) :- memberchk(F, [basename, dirname, '__xpg_basename', fgets, fgets_unlocked, fgetws, index, rindex, memmem, strcasestr, strfry, memfrob]), !.
%% ... AND THE REST OF GLIBC'S (1.6.214): a template's own text for mkdtemp and mktemp, a place in the argz, in the time's text and in the
%% entry's options, the message itself where gettext has no translation, an fts stream's entry, the next header of a message
ck_library_borrow(F) :- memberchk(F, [mkdtemp, mktemp, argz_next, '__argz_next', envz_entry, envz_get, hasmntopt, strptime, strptime_l, gettext, fts_read, fts_children,
    fts64_read, fts64_children, '__cmsg_nxthdr', getwd, tmpnam_r, fgetws_unlocked, wcschrnul, wcswcs, inet6_rth_init, inet6_rth_getaddr]).
%% A C LIBRARY CALL'S POINTER RESULT IS A PLACE IN THE OBJECT OF THE ARGUMENT THAT THIS NAMES (1.6.83), or fails where it
%% is none: the first argument's for ck_library_borrow/1's functions, as before; the second's for `bsearch', `lfind' and
%% `lsearch' (the array searched) and for `gmtime_r', `localtime_r', `asctime_r', `ctime_r' and GNU's `strerror_r' (the
%% caller's buffer, or the library's text for strerror_r, a borrow either way), the third's for `gcvt'; `realpath' and
%% `getcwd' answer their buffer, or new memory where it is null; `strtok', `tmpnam', `ctermid' and `cuserid' their
%% first argument, or the library's storage where it is null (ck_static_value/1); `strtok_r' and `wcstok' their first
%% argument, or where it is null a place in what their save pointer points into; `strsep' a place in what its first
%% argument points to. Each was new memory to the check: `int *f = bsearch(&key, keys, 5, sizeof(int), cmp);' and
%% `char *t = strtok_r(s, ",", &save);' were `plain pointer not consumed'
ck_library_place(F, [A|_], A) :- ck_library_borrow(F), !.
ck_library_place(strsep, [D|_], A) :- !, ck_deref_place(D, A).
ck_library_place(F, As, cond(int(1), A, B)) :- ck_lib_two_places(F, I, J), !, ccl_nth(I, As, A), ccl_nth(J, As, B).
ck_library_place(F, As, A) :- ck_lib_place_arg(F, I, N), ccl_nth(I, As, A0), !, ( \+ ck_null(A0) -> A = A0 ; N = deref(J), ccl_nth(J, As, D), ck_deref_place(D, A) ).
%% the argument that holds the place, and what a null there gives: new memory (fresh), no memory -- the library's storage,
%% or a null result where the array searched is null (static) --, or a place in what another argument points to (deref(J))
ck_lib_place_arg(F, 2, static) :- memberchk(F, [bsearch, lfind, lsearch, gmtime_r, localtime_r, gmtime64_r, localtime64_r, asctime_r, ctime_r, strerror_r]), !.
ck_lib_place_arg(F, 2, static) :- memberchk(F, [dgettext, dcgettext, if_indextoname, ether_aton_r, ether_ntoa_r, inet_neta]), !.   % (1.6.214)
ck_lib_place_arg(F, 3, static) :- memberchk(F, [inet_ntop, freopen, freopen64, inet_nsap_ntoa, crypt_r, crypt_rn, qgcvt]), !.
ck_lib_place_arg(F, 4, static) :- memberchk(F, [catgets, inet_net_ntop]), !.
ck_lib_place_arg(gcvt, 3, static) :- !.
ck_lib_place_arg(realpath, 2, fresh) :- !.
ck_lib_place_arg(getcwd, 1, fresh) :- !.
ck_lib_place_arg(F, 1, static) :- memberchk(F, [strtok, tmpnam, ctermid, cuserid]), !.
ck_lib_place_arg(F, 1, deref(3)) :- memberchk(F, [strtok_r, '__strtok_r', wcstok]).
%% ... in one of two arguments' objects (1.6.214): a message's singular or plural where there is no translation, and getmntent_r's entry over its text
ck_lib_two_places(ngettext, 1, 2).
ck_lib_two_places(F, 2, 3) :- memberchk(F, [dngettext, dcngettext, getmntent_r]).
%% the object that a pointer argument points to: `&save' names save itself
ck_deref_place(D, deref(D)).   % `strsep(&p, ...)''s place is `*&p', which the check follows to p: a clause that named p itself gave the same (found at chain87, taken out at 1.6.131)
%% a function that the library's header declares and its binary defines, by its symbol
ck_std_symbol(F) :- ( sub_atom(F, 0, _, _, '_ZNSt') ; sub_atom(F, 0, _, _, '_ZNKSt') ; sub_atom(F, 0, _, _, '_ZSt') ), !.
%% a member of a library class: by its name, or by its slot of the class's table
ck_lib_callee_of(id(F)) :- atom(F), ( cpp_library_function(F) -> true ; ck_std_symbol(F) ).
ck_lib_callee_of(arrow(cast(ptr(_, base(_, [struct(V, _)])), arrow(_, '$vptr')), _)) :- atom(V), atom_concat(C, '.vt', V), ck_library_class(C).
%% A POINTER INTO A TEMPORARY ENDS WITH ITS FULL EXPRESSION (1.6.214; [class.temporary]/4): `const char *s = std::string(t).c_str(); puts(s);' was built and read freed memory, s new memory
%% to the check. The temporary is a local of the statement, whose destructor's call ends what borrows it (ck_temp_ended/4); one of a class with no destructor, `std::string_view(p)', gives what it was
%% made of; and what a shared_ptr's temporary points to may live on by another owner
ck_temp_root(N, Is, K, R) :- ck_local_type(N, T), catch(ccl_resolve_type(T, base(_, [struct(C, _)])), _, fail), cpp_lib_class(C),
    (   catch(cpp_dtor(C, _), _, fail) -> \+ sub_atom(C, 0, _, _, 'shared_ptr.'), R = N
    ;   K > 0, member(expr(_, call(id(_), [addr(id(N0)), A|_])), Is), N0 == N, K1 is K - 1, ck_lib_chain_root(A, K1, R) ), !.
ck_temp_ended(F, [addr(id(N))], St0, St) :- atom(F), atom(N), nb_current('$ck_temps_lent', Ns), memberchk(N, Ns), sub_atom(F, _, _, 0, '.dtor.0'), !, St0 = st(Frs), findall(M, ( member(fr(Os, _), Frs), member(M-borrow(P), Os), P == N ), Ms), ck_set_all(St0, Ms, dangling('a temporary'), St).
ck_temp_ended(_, _, St, St).
%% ... the members that give a place in the object's own storage alone: what an element holds, a function object's result and `release()' are values
ck_temp_storage(F, E, R) :- ( E = stmt_expr(block(Is)) -> append(_, [expr(_, id(N))], Is) ; E = id(N), Is = [] ), atom(N), sub_atom(N, 0, _, _, '$tmp'), ck_el_word(F, addr(id(N)), M), memberchk(M, [data, c_str, get, begin, end, cbegin, cend]),
    catch(ccl_declared(F, fn(T, _, _)), _, fail), catch(ccl_resolve_type(T, ptr(_, _)), _, fail), ck_temp_root(N, Is, 8, R),
    ( R == N -> ( nb_current('$ck_temps_lent', Ns) -> true ; Ns = [] ), nb_setval('$ck_temps_lent', [N|Ns]) ; true ).
ck_lib_call_place(E) :- nonvar(E), ( E = call(_, _) -> true ; ( E = member(X, _) ; E = index(X, _), ck_array_typed(X) ), ck_lib_call_place(X) ).
ck_lib_chain_root(E, _, _) :- var(E), !, fail.
ck_lib_chain_root(stmt_expr(block(Is)), K, R) :- !, append(_, [expr(_, id(N))], Is), atom(N), ck_temp_root(N, Is, K, R).   % a temporary of the statement (1.6.214)
ck_lib_chain_root(addr(E), K, R) :- !, ck_lib_chain_root(E, K, R).
ck_lib_chain_root(id(N), _, N) :- !, atom(N).
ck_lib_chain_root(call(C, [A|_]), K, R) :- !, K > 0, ck_lib_callee_of(C), K1 is K - 1, ck_lib_chain_root(A, K1, R).
ck_lib_chain_root(E, K, R) :- ( E = member(X, _) ; E = arrow(X, _) ; E = index(X, _) ; E = deref(X) ), !, ck_lib_chain_root(X, K, R).
%% an argument whose type carries no pointer, which an object can keep by a reference or a pointer to it alone
ck_maker_plain(E) :- catch(ccl_type_of(E, ET), _, fail), ET \== unknown, \+ ck_carries_type(ET), \+ ck_value_like(ET), !.
%% a library function that makes an object of a class, T, out of its arguments
ck_maker_fn(F, T) :- member(M, ['make_unique.', 'make_shared.', 'allocate_shared.', 'make_pair.', 'make_tuple.', 'make_optional.', 'make_any.']), atom_concat(M, _, F), cpp_library_function(F), catch(ccl_declared(F, fn(R, _, _)), _, fail),
    ( catch(cpp_class_of_type(R, C), _, fail), catch('$cpp_inst'(C, inst(N, [T0|_])), _, fail), memberchk(N, [unique_ptr, shared_ptr, optional]) -> T = T0 ; T = R ), !.
%% whether an object of T may keep a reference or a pointer to an object of X: a member of it, or of a class or an array that it holds, is one of X's type, of void or of a class that X derives from; a library's class by its arguments, a callable and std::any always
ck_holds_ref_to(T, X) :- ccl_unref(X, X1), ck_hr(T, X1, 6).
ck_hr(T, X, D) :- D > 0, D1 is D - 1, catch(ccl_resolve_type(T, R), _, fail),
    (   ( T = ref(_, Y) ; T = rref(_, Y) ; R = ref(_, Y) ; R = rref(_, Y) ; R = ptr(_, Y) ) -> ck_hr_to(Y, X)
    ;   R = arr(_, E) -> ck_hr(E, X, D1)
    ;   catch(cpp_class_of_type(T, C), _, fail), atom(C), ck_library_class(C) -> ( catch('$cpp_inst'(C, inst(N, As)), _, fail) -> ( memberchk(N, [function, move_only_function, copyable_function, function_ref]) -> true ; memberchk(N, [reference_wrapper, span, basic_string_view]) -> As = [Y|_], ck_hr_to(Y, X) ; member(A, As), ( A = base(_, _) ; A = ptr(_, _) ; A = arr(_, _) ; A = ref(_, _) ), ck_hr(A, X, D1) ) ; C == any )
    ;   ccl_members_of(R, Ms), member(member(MT, MN, _), Ms), MN \== '$vptr', ck_hr(MT, X, D1) ), !.
ck_hr_to(Y0, X0) :- catch(ccl_resolve_type(Y0, Y), _, true), ( var(Y) -> true ; Y = base(_, [void]) -> true ; cpp_strip_quals(Y0, _, Y1), cpp_strip_quals(X0, _, X1), ( cpp_same_type(Y1, X1) -> true ; catch(( cpp_class_of_type(X1, CX), cpp_class_of_type(Y1, CY), cpp_derives(CX, CY) ), _, fail) ) ), !.
ck_ref_object([A|_], [param(T, _)|_], A) :- catch(ccl_resolve_type(T, ref(_, _)), _, fail), !.
ck_ref_object([_|As], [_|Ps], E) :- ck_ref_object(As, Ps, E).
%% ... WHAT A VIEW THAT IS A PARAMETER BY VALUE SEES IS ITS CALLER'S (1.6.290): `std::string_view head(std::string_view s) { return s.substr(0, 2); }', a std::span's first() and an iterator's place were `a borrow
%% leaves the function: 's'', where nothing of s but its copy ends. A member that answers the view itself, `s = t', answers the parameter's storage still
ck_borrow_seen(F, R, St, P) :- atom(R), ccl_lang(cpp), ck_state(St, R, anchor), \+ ck_is_param(R), catch(ccl_type_of(id(R), T), _, fail), T \== unknown, ck_lib_view_type(T), \+ ck_answers_object(F, T), !, P = static(R).   % a local view that holds no borrow sees static storage: `std::string_view p = "[abc]"; return p.substr(1, 3);' was `a borrow leaves the function: 'p'' (1.6.294)
ck_borrow_seen(F, R, St, P) :- ck_borrow_of(R, St, P0), ( P0 == R, atom(R), ck_is_param(R), ck_param_storage(R), catch(ccl_type_of(id(R), T), _, fail), T \== unknown, ck_value_like(T), \+ ck_closure_type(T), \+ ck_answers_object(F, T) -> P = static(R) ; P = P0 ).
ck_lib_view_type(T) :- catch(cpp_class_of_type(T, C), _, fail), atom(C), catch('$cpp_inst'(C, inst(N, _)), _, fail), memberchk(N, [basic_string_view, span]), !.
ck_answers_object(F, T) :- catch(ccl_declared(F, fn(FR0, _, _)), _, fail), ( FR0 = ref(_, FR) ; FR0 = rref(_, FR) ; FR0 = ptr(_, FR) ), catch(( ccl_resolve_type(FR, base(_, [struct(N, _)])), ccl_resolve_type(T, base(_, [struct(N, _)])) ), _, fail), !.
ck_borrow_of(R, St, P) :- ck_state(St, R, S), !, ( ck_borrow_source(R, S, P) -> true ; P = R ).
ck_borrow_of(R, _, P) :- ( ccl_lang(cpp), atom(R), ck_is_ref(R), \+ ck_is_param(R) -> P = static(R) ; P = R ).   % (a reference that names no place that is followed, a member's element in a range-for, 1.6.294: `v.push_back(std::cref(p.second))' was the reference's own borrow)
%% A LIBRARY OBJECT BORROWS WHAT IT IS HANDED (0.216; the owner's decision of 0.190): a library member's call -- its
%% constructor, `push_back', `insert', `operator=', the assignment through `operator[]' -- whose object holds borrows
%% (ck_holds_lib_borrow/1) and whose arguments borrow (ck_lib_handed/4) stores the borrow where the object lives
%% (ck_where/3): a local object holds it (ck_hold_place/5), so returning the object obeys the borrow rules
%% (ck_no_escape/2, `borrow_escapes') and it dangles where that local's scope ends; an object that outlives the function --
%% through a reference or pointer parameter, `this', a global or a static -- that is handed a borrow of this function's own
%% local is `borrow_stored'. A parameter's borrow and static storage may go anywhere, as they may leave by a return. `int x
%% = 5; std::vector<int *> v; v.push_back(&x); return v;' and `return std::function<int()>([&x] { return x; })' compiled
%% and ran, each handing out a dead local
ck_lib_store(F, [A0|As], St0, St) :- ccl_lang(cpp), atom(F), cpp_library_function(F), ck_lib_member(F), ck_lib_holder(A0, St0, Obj), ck_lib_obj_type(Obj, T),
    ck_holds_lib_borrow(T), \+ ck_lib_no_store(F), \+ ck_lib_elems_own(T, F), ck_lib_self(Obj, St0, Self), ck_lib_kept(T, As, As1), ck_lib_handed(As1, Self, St0, P), !, ck_lib_store_into(Obj, P, join, call(id(F), [A0|As]), St0, St).
ck_lib_store(_, _, St, St).
%% ... A CONTAINER WHOSE ELEMENTS HOLD NO BORROW KEEPS WHAT ITS CONSTRUCTOR WAS GIVEN ALONE (1.6.288; [container.reqmts]): `std::priority_queue<std::string, std::vector<std::string>, decltype(cmp)> q(cmp);' over a
%% lambda holds the closure, and `q.push(n)' copies the string, whose reference n may end before q does: it was `use of a borrow after its owner was consumed: 'q''
ck_lib_elems_own(T, F) :- catch(ccl_resolve_type(T, base(_, [struct(N, _)])), _, fail), atom(N), catch('$cpp_inst'(N, inst(C, Args)), _, fail), ck_container_args(C, K), \+ ( atomic_list_concat([N, '.', N, '.'], Pre), sub_atom(F, 0, _, _, Pre) ),
    \+ ( nth1(I, Args, A), I =< K, ck_lib_arg_carries(A) ), !.
%% ... and a std::function copies the callable that it is given: one of a class that holds no borrow, `f = std::bind(std::minus<int>{}, _1, 7)', gives it none
ck_lib_kept(T, As, As1) :- catch(ccl_resolve_type(T, base(_, [struct(N, _)])), _, fail), atom(N), catch('$cpp_inst'(N, inst(C, _)), _, fail), memberchk(C, [function, move_only_function, copyable_function]), !,
    findall(A, ( member(A, As), \+ ( catch(( ccl_type_of(A, TA0), TA0 \== unknown, ccl_unref(TA0, TA), ccl_resolve_type(TA, base(_, [struct(_, _)])) ), _, fail), \+ ck_borrowing_type(TA) ) ), As1).
ck_lib_kept(_, As, As).
ck_container_args(C, 1) :- memberchk(C, [vector, deque, list, forward_list, set, multiset, unordered_set, unordered_multiset, queue, stack, priority_queue, flat_set, flat_multiset]).
ck_container_args(C, 2) :- memberchk(C, [map, multimap, unordered_map, unordered_multimap, flat_map, flat_multimap]).
%% A CCLLIB INSTANCE WHOSE ELEMENTS BORROW (1.6.153; the owner's decision of 2026-12-15, CCLLIB.md's decision 2; library(ccllib/
%% ccllib)'s ccllib_element/3 marks it borrows(N)): its type macro's C text is trusted, and what a call of its functions hands it
%% is held where the instance lives by the flows of that text (ck_flow_store/4: `push' stores its parameter into the object),
%% and the object handed to any call reads what it holds -- so a read after a source ended or was freed is `borrow_after_move',
%% a global's or a parameter's instance handed a borrow of a local is `borrow_stored', and static storage, a string literal's
%% among them, may go anywhere. An element read out of it borrows what the instance holds, the source that dangles first
%% (ck_borrows_from/3); it leaves its function with what it holds (ck_ret_held/4); its `clear' lets go of what it held
ck_ccl_borrowing_fn(F, N) :- atom(F), nb_current('$ccl_instances', Is), member(borrows(N), Is), atom_concat(N, '_', P), sub_atom(F, 0, _, _, P), !.
ck_ccl_holder(addr(Obj), Obj) :- !.
ck_ccl_holder(id(P), deref(id(P))) :- atom(P).
ck_ccl_clear(F, [A0|_], St0, St) :- ck_ccl_borrowing_fn(F, _), ( sub_atom(F, _, _, 0, '_clear') -> true ; F == any_reset ), ck_ccl_holder(A0, Obj), ck_path(Obj, K), atom_concat(K, '.$held', HK), ck_state(St0, HK, _), !, ck_set(St0, HK, none, St).
ck_ccl_clear(_, _, St, St).
%% the object a member's call is on: `this', or the element another member answers by reference -- in a container its
%% object (`m[k] = f' stores into m, `g[0].push_back(&x)' into g), through an iterator or a view what that borrows (`*it =
%% &x' over `it = v.begin()' stores into v, 0.217); a free function's arguments are not its objects (`std::copy(a.begin(),
%% a.end(), o)')
ck_lib_holder(addr(call(id(G), As)), St, Obj) :- !, ck_lib_holder(call(id(G), As), St, Obj).
ck_lib_holder(addr(Obj), _, Obj) :- !.
ck_lib_holder(id(P), _, deref(id(P))) :- atom(P), !.
ck_lib_holder(call(id(G), [A|_]), St, Obj) :- atom(G), cpp_library_function(G), ck_lib_member(G), ck_lib_holder(A, St, O),
    ( O = id(V), ck_lib_obj_type(O, T), ck_value_like(T), ck_state(St, V, borrow(R)), atom(R) -> Obj = id(R) ; Obj = O ).
ck_lib_member(F) :- catch(ccl_declared(F, fn(_, [param(_, this)|_], _)), _, fail).
%% its type as the check sees it, a reference the pointer it is: `s.v' over a reference parameter s is `s->v'
ck_lib_obj_type(Obj, T) :- ck_lib_through_refs(Obj, Obj1), catch(ccl_type_of(Obj1, T), _, fail), T \== unknown.
ck_lib_through_refs(id(R), deref(id(R))) :- atom(R), ck_is_ref(R), !.
ck_lib_through_refs(member(E, F), member(E1, F)) :- !, ck_lib_through_refs(E, E1).
ck_lib_through_refs(index(E, I), index(E1, I)) :- !, ck_lib_through_refs(E, E1).
ck_lib_through_refs(E, E).
%% a member that stores nothing it is handed: a const one, and the lookups and the erasures by their names
ck_lib_no_store(F) :- catch(ccl_declared(F, fn(_, [param(ptr(_, base(Q, _)), this)|_], _)), _, fail), memberchk(const, Q), !.
ck_lib_no_store(F) :- member(W, ['.find.', '.count.', '.contains.', '.lower_bound.', '.upper_bound.', '.equal_range.', '.erase.', '.at.', '.rfind.',
    '.find_first_of.', '.find_last_of.', '.find_first_not_of.', '.find_last_not_of.', '.starts_with.', '.ends_with.', '.compare.', '.remove.',
    '.remove_if.', '.extract.', '.deallocate.', '.op.call.']), sub_atom(F, _, _, _, W), !.
%% WHERE A PLACE LIVES (0.217): ck_resolve/3 follows a place to the storage it names -- a local reference to the place it
%% was bound to (ck_ref_bound/2), a local pointer to the local it borrows now where the types agree (`p->f' over `p = &s'
%% is `s.f'; a pointer into a library container is in the container), an element a library member answers to its holder
%% (ck_lib_holder/3) -- and ck_where/3 says where that is: local(E), a local's own storage by value, a parameter's by
%% value among them; `out', storage that outlives the function (through a reference or a pointer parameter, `this', a
%% global, a static); `unknown', through a pointer the check does not follow
ck_where(E, St, W) :- ck_resolve(E, St, E1), ck_root(E1, R, V), !,
    (   V == own, ck_is_local(R) -> W = local(E1)
    ;   V == ref, ck_is_local(R), \+ ck_is_param(R) -> W = unknown
    ;   W = out ).
ck_where(_, _, unknown).
ck_resolve(id(N), St, E) :- atom(N), ck_is_ref(N), \+ ck_is_param(N), ck_ref_bound(N, B), !, ck_resolve(B, St, E).
ck_resolve(member(X, F), St, member(X1, F)) :- !, ck_resolve(X, St, X1).
ck_resolve(index(id(P), I), St, E) :- ck_points_to(P, St, T), !, ( T = into(R) -> E = id(R) ; T = id(_) -> E = T ; E = index(T, I) ).   % `pv[0]' over `pv = &v' is v, as `*pv' is (1.6.128); so is `pv[i]', whose one element is v (1.6.155: [expr.add]/4, an index past it is undefined)
ck_resolve(index(X, I), St, E) :- I == int(0), ck_two_levels(X, St, T), !, E = T.   % `ppv[0][0]', `(*ppv)[0]' (1.6.128, ck_two_levels/3)
ck_resolve(index(X, I), St, index(X1, I)) :- !, ck_resolve(X, St, X1).
ck_resolve(arrow(id(P), F), St, E) :- ck_points_to(P, St, T), !, ( T = into(R) -> E = id(R) ; E = member(T, F) ).
ck_resolve(deref(id(P)), St, E) :- ck_points_to(P, St, T), !, ( T = into(R) -> E = id(R) ; E = T ).
ck_resolve(deref(id(P)), St, E) :- ck_place_alias(P, Pl), !, ck_resolve(Pl, St, E).   % ... a local pointer that names one slot for good (1.6.155, ck_note_place_aliases/2)
ck_resolve(arrow(id(P), F), St, E) :- ck_place_alias(P, Pl), !, ck_resolve(member(Pl, F), St, E).
ck_resolve(index(id(P), I), St, E) :- I == int(0), ck_place_alias(P, Pl), !, ck_resolve(Pl, St, E).
ck_resolve(arrow(X, F), St, E) :- ck_member_points_to(X, St, T), !, E = member(T, F).   % ... and a pointer that a local record keeps (1.6.127, ck_member_points_to/3)
ck_resolve(deref(X), St, E) :- ck_member_points_to(X, St, T), !, E = T.
ck_resolve(arrow(X, F), St, E) :- ck_two_levels(X, St, T), !, E = member(T, F).
ck_resolve(deref(X), St, E) :- ck_two_levels(X, St, T), !, E = T.
ck_resolve(C, St, E) :- C = call(_, _), ck_lib_holder(C, St, O), O \== C, !, ck_resolve(O, St, E).
ck_resolve(arrow(C, F), St, member(E, F)) :- nonvar(C), C = call(_, _), ck_lib_holder(C, St, O), O \== C, !, ck_resolve(O, St, E).   % A MEMBER THROUGH A LIBRARY OBJECT'S POINTER (1.6.155; the record of 0.238): `b->q = &x' over a local `unique_ptr<B> b' stores into b, which holds the borrow and leaves with it; it was a store through a call's result, accepted
ck_resolve(deref(C), St, E) :- nonvar(C), C = call(_, _), ck_lib_holder(C, St, O), O \== C, !, ck_resolve(O, St, E).
ck_resolve(E, _, E).
%% a local pointer's target now: the local it borrows, of the type it points to (`p = &s'), an array's element (`p = a'),
%% or into(R), in a library container R it points into
ck_points_to(P, St, T) :- atom(P), \+ ck_is_ref(P), ck_is_local(P), \+ ck_is_param(P), ck_state(St, P, borrow(R)), atom(R), ck_is_local(R),
    ck_local_type(P, PT), catch(ccl_resolve_type(PT, ptr(_, PE)), _, fail), ck_local_type(R, RT), catch(ccl_resolve_type(RT, RT1), _, fail),
    (   ck_same_type(PE, RT1) -> T = id(R)
    ;   RT1 = arr(_, RE), ck_same_type(PE, RE) -> T = index(id(R), int(0))
    ;   ck_holds_lib_borrow(RT1) -> T = into(R) ).
%% A POINTER THAT A LOCAL RECORD KEEPS POINTS TO THE LOCAL THAT ITS SLOT BORROWS (1.6.127; the record of 0.303): `ctx c = { &v };
%% grow(c.b, c.b->data)' built, and the callee read the buffer that it freed -- the slot's key holds the borrow of v now
%% (ck_local_slot/1), so `c.b->data' is `v.data' and `c.b' hands v, as a local pointer's do (ck_points_to/3)
ck_member_points_to(X, St, id(R)) :- X = member(_, _), ck_path(X, K), ck_state(St, K, borrow(R)), atom(R), ck_is_local(R),
    catch(ccl_type_of(X, PT), _, fail), PT \== unknown, catch(ccl_resolve_type(PT, ptr(_, PE)), _, fail), ck_local_type(R, RT), catch(ccl_resolve_type(RT, RT1), _, fail),
    ck_same_type(PE, RT1).
%% A LOCAL POINTER THAT NAMES ONE SLOT FOR GOOD IS THE SLOT (1.6.155; the record of 0.238): `int **slot = &h->p; *slot = &x;'
%% stored a local's address into the caller's struct, and `int **slot = &h.p; { int x; *slot = &x; } *h.p' read it after its
%% block -- each was a store through a pointer the check did not follow, and built. A local pointer declared once, not static,
%% whose initializer is the address of a member, of a constant element or of a pointee's member of a local or a parameter, and
%% whose name the body uses only as `*slot', `slot->f' or `slot[0]' -- no write, step, hand-over or address of it --, names that slot wherever it is followed: `*slot',
%% `slot->f' and `slot[0]' are the slot itself (ck_resolve/3). A slot through a pointer is taken where that pointer is never
%% written in the body. THE BODY IS WALKED ONCE FOR ALL OF THEM (1.6.196): each candidate's declarations, its uses and its uses as the slot
%% are counted together, in a named table each, and whether a root is written is asked once a root; the body was walked three times
%% a pointer, 157 million steps for 500 `int *q = &g[1];' and their reads
ck_note_place_aliases(Body, Params) :- findall(c(P, Pl, Rs), ck_place_alias_cand(Body, Params, P, Pl, Rs), Cs),
    (   Cs == [] -> As = []
    ;   ck_place_alias_counts(Cs, Body), findall(P-Pl, ( member(c(P, Pl, Rs), Cs), ck_place_alias_only(P), forall(member(R, Rs), ck_place_root_kept(Body, R)) ), As) ),
    nb_setval('$ck_palias', As).
ck_place_alias(P, Pl) :- atom(P), nb_current('$ck_palias', As), memberchk(P-Pl, As).
ck_place_alias_cand(Body, Params, P, Pl, Roots) :- ck_sub_term(D, Body), nonvar(D), D = declaration(_, Sto, _, Vs), Sto \== static, Sto \== extern, is_list(Vs),
    member(V, Vs), nonvar(V), V = var(P, _, I), atom(P), \+ memberchk(P, Params), nonvar(I), I = addr(Pl), ck_slot_place(Pl, Roots).
ck_place_alias_counts(Cs, Body) :- ccl_nm_open('$ck_pal_d'), ccl_nm_open('$ck_pal_a'), ccl_nm_open('$ck_pal_u'), ccl_nm_open('$ck_pal_w'), forall(member(c(P, _, _), Cs), ccl_nm_put('$ck_pal_d', P, 0)),
    forall(( ck_sub_term(Y, Body), nonvar(Y), ck_place_alias_mark(Y, T, N), atom(N), ccl_nm_get('$ck_pal_d', N, _) ), ccl_nm_count(T, N, _)).
ck_place_alias_mark(var(N, _, _), '$ck_pal_d', N).
ck_place_alias_mark(id(N), '$ck_pal_a', N).
ck_place_alias_mark(Y, '$ck_pal_u', N) :- ck_slot_use(Y, Z), nonvar(Z), Z = id(N).
%% ... declared once, each use of its name the slot's
ck_place_alias_only(P) :- ccl_nm_get('$ck_pal_d', P, 1), ( ccl_nm_get('$ck_pal_a', P, A) -> true ; A = 0 ), ( ccl_nm_get('$ck_pal_u', P, U) -> true ; U = 0 ), A =:= U.
ck_place_root_kept(Body, R) :- ( ccl_nm_get('$ck_pal_w', R, W) -> true ; ( ck_ptr_write(Body, R, _) -> W = yes ; W = no ), ccl_nm_put('$ck_pal_w', R, W) ), W == no.
ck_slot_use(deref(Z), Z).
ck_slot_use(arrow(Z, _), Z).
ck_slot_use(index(Z, I), Z) :- I == int(0).
%% a slot's place and the pointers it is reached through, which must keep their values: a local's or a parameter's name, its members,
%% its elements by a constant, a pointee's members
ck_slot_place(member(B, F), Rs) :- atom(F), ck_slot_base(B, Rs).
ck_slot_place(arrow(B, F), [R]) :- nonvar(B), B = id(R), atom(R), atom(F).
ck_slot_place(index(B, I), Rs) :- nonvar(I), I = int(_), ck_slot_base(B, Rs).
ck_slot_base(B, []) :- nonvar(B), B = id(R), atom(R), !.
ck_slot_base(B, Rs) :- nonvar(B), ck_slot_place(B, Rs).
%% A POINTER TO A LOCAL POINTER IS FOLLOWED TO THE LOCAL THAT THE SECOND BORROWS (1.6.128; the record of 0.303): `vector<item> **ppv
%% = &pv; grow(*ppv, data(**ppv))' built, and the callee read the buffer that it freed -- `*ppv' is pv (ck_points_to/3), and
%% what pv points to is `**ppv'; `ppv[0]' is `*ppv'
ck_two_levels(X, St, T) :- nonvar(X), ( X = deref(_) ; X = index(_, I), I == int(0) ), ck_resolve(X, St, X1), nonvar(X1), X1 = id(P), atom(P), ck_points_to(P, St, T), T \= into(_).
ck_same_type(A, B) :- catch(ccl_resolve_type(A, A1), _, fail), catch(ccl_resolve_type(B, B1), _, fail), ck_unqual(A1, U), ck_unqual(B1, U).
ck_unqual(ptr(_, T), ptr([], U)) :- !, catch(ccl_resolve_type(T, T1), _, fail), ck_unqual(T1, U).
ck_unqual(base(_, S), base([], S)) :- !.
ck_unqual(arr(N, T), arr(N, U)) :- !, ck_unqual(T, U).
ck_unqual(T, T).
%% the variable a place's storage is, and how it is reached: `own', it holds the place by value; `ref', through a pointer
%% or a reference
ck_ref_cast(X, E) :- nonvar(X), ( X = ccast(_, T, E) ; X = cast(T, E) ), nonvar(T), T = ref(_, _), !.
ck_root(id(N), N, V) :- atom(N), !, ( ck_is_ref(N) -> V = ref ; V = own ).
ck_root(member(E, _), R, V) :- !, ck_root(E, R, V).
ck_root(X, R, V) :- ck_ref_cast(X, E), !, ck_root(E, R, V).   % `static_cast<B &>(d).b', the object that the cast names (1.6.214; [expr.static.cast]/2)
ck_root(index(E, _), R, V) :- !, ck_root(E, R, V0), ( ck_lib_obj_type(E, T), catch(ccl_resolve_type(T, arr(_, _)), _, fail) -> V = V0 ; V = ref ).
ck_root(deref(E), R, ref) :- !, ck_root(E, R, _).
ck_root(arrow(E, _), R, ref) :- ck_root(E, R, _).
%% the object's own variable, whose borrow is left out of what it is handed (`v.insert(v.begin(), &x)')
ck_lib_self(Obj, St, Self) :- ( ck_resolve(Obj, St, O1), ck_root(O1, R, _) -> Self = R ; Self = none ).
%% what an object is handed: its arguments' borrows (an initializer list's items for the list), its own (Self, its
%% storage's root) left out; of several, the one that cannot leave the function -- a borrow of a local here -- first
ck_lib_handed(As, Self, St, P) :- findall(P0, ( member(A, As), ck_lib_arg_borrow(A, St, P0), P0 \== Self ), Ps), Ps = [_|_], ck_first_of(Ps, P).
ck_lib_arg_borrow(A, St, P) :- ck_il_items(A, Items), !, member(item(_, V), Items), ck_borrows_from(V, St, P).
ck_lib_arg_borrow(A, St, P) :- ck_il_object(A, IL), !, ( ck_state(St, IL, S) ; ck_under_states(St, IL, Ps), member(_-S, Ps) ), ( S = borrow(P) ; S = dangling(P) ).   % ... and of a list whose elements are objects, what they hold: the container copies them (1.6.294)
ck_lib_arg_borrow(A, St, P) :- ck_borrows_from(A, St, P).
ck_il_object(stmt_expr(block(Is)), IL) :- append(_, [expr(_, V)], Is), nonvar(V), V = stmt_expr(block(Js)), member(expr(_, call(id(_), [addr(id(T)), id(IL), int(_)])), Js), atom(T), atom_concat('$tmp', _, T), atom(IL), atom_concat('$il', _, IL), !.   % (`static const std::map<int, std::function<int(int)>> ops{{1, f}};' was `a borrow stored where it cannot be followed: 'ops'')
ck_il_items(stmt_expr(block(Is)), Items) :- member(declaration(_, _, _, Vs), Is), member(var(IL, _, init(Items)), Vs), atom(IL), atom_concat('$il', _, IL), !.   % the desugaring's array under a list
%% a borrow that can dangle while the function runs: of a local of its own, a parameter's own storage among them (0.217)
%% -- `int *f(int n) { return &n; }' was accepted, the parameter counted as the caller's --, no static storage, no pointer
%% or reference parameter's referent; the one a join keeps (ck_merge_state/3) and an object that outlives the function may
%% not hold
ck_short_lived(P) :- atom(P), ck_param_self(P), !.                     % a pointer or array parameter's own storage, `&p' (0.219)
ck_short_lived(P) :- atom(P), ck_is_local(P), ( ck_is_param(P) -> ck_param_storage(P) ; true ).
ck_param_storage(P) :- ck_local_type(P, T), \+ ck_is_pointer_type(T), \+ catch(ccl_resolve_type(T, arr(_, _)), _, fail).
ck_param_self(K) :- atom_concat('&', N, K), N \== '', ck_is_param(N).
%% the outer frame's anchors of the pointer and array parameters' own storage, `&p' (0.219, the address of a parameter above)
ck_param_selves(Names, Selves) :- findall(K-anchor, ( member(N, Names), atom(N), N \== anon, N \== this, \+ ck_is_ref(N), \+ ck_param_storage(N), atom_concat('&', N, K) ), Selves).
%% OF SEVERAL BORROWS, THE ONE THAT DANGLES FIRST (0.217): a local's before a parameter's or static storage's (0.216), and
%% of two locals the inner one, whose scope ends first -- a vector given `&a' and then `&b' of an inner block kept a's,
%% and was used after b's end unseen
ck_first_to_dangle(P, Q, R) :- ( ck_short_lived(Q), ( \+ ck_short_lived(P) -> true ; ck_inner_of(Q, P) ) -> R = Q ; R = P ).
ck_inner_of(Q, P) :- nb_getval('$ccl_scope', Ls), ck_frame_index(Ls, Q, 0, IQ), ck_frame_index(Ls, P, 0, IP), IQ < IP.
ck_item_value(Items, V) :- is_list(Items), member(item(_, V0), Items), ( nonvar(V0), V0 = init(Is) -> ck_item_value(Is, V) ; V = V0 ).
ck_first_of([P1|Ps], P) :- ck_first_of_(Ps, P1, P).
ck_first_of_([], P, P).
ck_first_of_([Q|Qs], P0, P) :- ck_first_to_dangle(P0, Q, P1), ck_first_of_(Qs, P1, P).
ck_lib_store_into(Obj, P, Mode, Form, St0, St) :- ck_where(Obj, St0, W),
    (   W = local(E1) -> ck_anchor_lent(P, St0, St1), ck_hold_place(E1, P, Mode, St1, St)
    ;   W == out, ck_short_lived(P) -> ( ck_slot_name(Obj, N) -> true ; ck_name(Obj, N) ), ck_fail(borrow_stored, N, Form)
    ;   St = St0 ).
%% a borrow joined to what an object holds: a dangling one stays, two borrows as a join keeps them (ck_merge_state/3)
ck_lib_more(dangling(P0), _, dangling(P0)) :- !.
ck_lib_more(borrow(P0), P, S) :- !, ck_merge_state(borrow(P0), borrow(P), S).
ck_lib_more(_, P, borrow(P)).
%% THE LAST ELEMENT OF A CONTAINER HAS A KEY OF ITS OWN, AND SO HAS A MAP'S UNDER A CONSTANT KEY (1.6.214; [sequence.reqmts], [map.access]): what a
%% vector, a stack or ccllib's vector was handed by its last push is under `v.$top.$held', and what the pushes before gave under `v.$held':
%% `v.push_back(&b); ... v.pop_back();' lets go of b, and `m[2] = &b; ... m.erase(2);' too, where one key held all, and `*v[0]' after b's
%% end was `a borrow used after b ended'. In C++ a push, a size and a pop read no element, so `v.push_back(b)' in a loop's next pass, over a
%% dangling one that nothing reads, is taken; each use of a ccllib container is a use of what it holds (1.6.153, the owner's decision; ck_cont_use/2). The two keys are one again where another function may move the elements: a member that this table does
%% not name, a function that takes the container not as const (ck_cont_fold/4); and a container that a reference, a pointer or a closure
%% names beside, or whose element's address is taken, has the one key alone (ck_cont_alone/1)
ck_cont_op(F, [addr(id(V))|As], V, Op) :- atom(F), atom(V), \+ nb_getval('$ck_unread', V), ( ck_ccl_borrowing_fn(F, _) -> ck_cont_ccl(F, As, Op) ; ccl_lang(cpp), cpp_library_function(F), ck_cont_lib(F, As, Op) ),
    ck_is_local(V), \+ ck_is_ref(V), \+ ck_is_static(V), \+ ck_is_param(V), ck_cont_alone(V), !.
ck_cont_ccl(F, As, Op) :- ( sub_atom(F, 0, _, _, vector_) ; sub_atom(F, 0, _, _, stack_) ), !, member(W-Op, ['_push'-push(As), '_emplace_back'-push(As), '_emplace'-push(As), '_pop'-take, '_len'-size, '_empty'-size, '_capacity'-size, '_reserve'-size, '_back'-top, '_top'-top, '_index'-index, '_at'-index]), sub_atom(F, _, _, 0, W), !, ck_cont_last(Op, As).
ck_cont_lib(F, As, Op) :- atomic_list_concat([C|_], '.', F), memberchk(C, [vector, stack]), !, member(W-Op, ['.push_back.'-push(As), '.push.'-push(As), '.pop_back.'-pop, '.pop.'-pop, '.size.'-size, '.empty.'-size, '.capacity.'-size, '.reserve.'-size, '.back.'-top, '.top.'-top, '.op.index.'-index, '.at.'-index]), sub_atom(F, _, _, _, W), !, ck_cont_last(Op, As).
ck_cont_lib(F, [K|_], Op) :- atomic_list_concat([C|_], '.', F), memberchk(C, [map, unordered_map]), ck_int_const(K, N), member(W-Op, ['.op.index.'-key(N), '.at.'-key(N), '.erase.'-erase(N)]), sub_atom(F, _, _, _, W), !.
%% an element by its index: the last one by `size() - 1' is the top
ck_cont_last(index, As) :- !, As = [I|_], I = bin('-', call(id(G), [addr(id(_))]), int(1)), atom(G), ( sub_atom(G, _, _, 0, '_len') ; sub_atom(G, _, _, _, '.size.') ), !.
ck_cont_last(_, _).
ck_cont_alone(V) :- nb_getval('$ck_cont', Cs), ( memberchk(V-A, Cs) -> true ; ( ck_cont_escapes(V) -> A = no ; A = yes ), nb_setval('$ck_cont', [V-A|Cs]) ), A == yes.
ck_cont_escapes(V) :- ck_holds_elements(V), nb_getval('$ck_body0', B), ck_cont_named(B, V), !.
ck_cont_escapes(V) :- \+ ck_holds_elements(V).
ck_holds_elements(V) :- ( ck_ccl_borrowing_obj(V) -> true ; ck_local_type(V, T), ck_holds_lib_borrow(T) ).
%% the container named elsewhere than as a call's own argument, or an element of it by its address or to a reference
ck_cont_named(T, V) :- compound(T),
    (   T = call(F, As), is_list(As) -> ( ck_cont_named(F, V) ; nth1(I, As, A), \+ A == addr(id(V)), \+ A == id(V), ( ck_cont_named(A, V) ; ck_cont_elem(A, V), F = id(_), ck_callee_params(F, Ps), ccl_nth(I, Ps, param(PT, _)), ( PT = ref(_, _) ; PT = rref(_, _) ), \+ ck_param_const_pointee(F, I) ) )
    ;   T = addr(X), ck_cont_elem(X, V) -> true
    ;   T = var(_, VT, I), nonvar(I), nonvar(VT), ( VT = ref(_, _) ; VT = rref(_, _) ), ck_cont_elem(I, V) -> true
    ;   T = id(N) -> N == V
    ;   T =.. [_|Xs], member(X, Xs), ck_cont_named(X, V) ).
ck_cont_elem(E, V) :- nonvar(E), E = call(id(_), [A|_]), A == addr(id(V)).
ck_cont_call(Op, V, F, Args, St0, St) :- nb_setval('$ck_unread', V),
    (   catch(ck_expr(call(id(F), Args), St0, St1), X, ( nb_setval('$ck_unread', none), throw(X) )) -> nb_setval('$ck_unread', none) ; nb_setval('$ck_unread', none), fail ),
    ck_cont_after(Op, V, St0, St1, St).
ck_cont_value(take, '.$top').
ck_cont_value(top, '.$top').
ck_cont_value(index, '.$top').
ck_cont_value(key(N), E) :- atomic_list_concat(['.[', N, ']'], E).
ck_cont_after(size, V, St0, St, St) :- ck_cont_use(St0, V).   % a ccllib container's every use is a use of what it holds, the owner's decision of 1.6.153
ck_cont_after(push([A|_]), V, St0, St1, St) :- ck_cont_use(St0, V), atom_concat(V, '.$held', G), atom_concat(V, '.$top.$held', K), ck_state_or(St0, G, G0), ck_state_or(St0, K, T0), ck_cont_join(G0, T0, G1),
    ( ck_lib_handed([A], V, St0, P) -> S = borrow(P) ; S = none ), ck_put_key(V, G, G1, St1, St2), ck_put_key(V, K, S, St2, St),
    ck_note_holder(V), nb_getval('$ck_tops', Ts), ( memberchk(V, Ts) -> true ; nb_setval('$ck_tops', [V|Ts]) ).
ck_cont_after(pop, V, _, St1, St) :- atom_concat(V, '.$top.$held', K), ( ck_state(St1, K, _) -> ck_set(St1, K, none, St) ; St = St1 ).
ck_cont_after(take, V, St0, St1, St) :- ck_cont_read(St0, V, '.$top'), ck_cont_after(pop, V, St0, St1, St).
ck_cont_after(top, V, St0, St, St) :- ck_cont_read(St0, V, '.$top').
ck_cont_after(index, V, St0, St, St) :- ck_cont_read(St0, V, '.$top').
ck_cont_after(key(N), V, St0, St, St) :- atomic_list_concat(['.[', N, ']'], E), ck_cont_read(St0, V, E).
ck_cont_after(erase(N), V, _, St1, St) :- atomic_list_concat([V, '.[', N, '].$held'], K), ( ck_state(St1, K, _) -> ck_set(St1, K, none, St) ; St = St1 ).
%% the element's own state where it has one, and what the container's one key holds: the last push told the top whole
ck_cont_states(St, V, E, Ss) :- atomic_list_concat([V, E, '.$held'], K), atom_concat(V, '.$held', G), ( ck_state(St, K, S), S \== none -> true ; S = none ), ( S \== none, E == '.$top' -> Ss = [S] ; ck_state_or(St, G, S1), Ss = [S, S1] ).
ck_cont_use(St, V) :- ( ck_ccl_borrowing_obj(V) -> ck_cont_read(St, V, '.$top'), ck_cont_read(St, V, '.$all') ; true ).
ck_cont_read(St, V, E) :- ck_cont_states(St, V, E, Ss), ( member(dangling(P), Ss) -> ck_fail_dangling(V, P) ; true ).
ck_state_or(St, K, S) :- ( ck_state(St, K, S0) -> S = S0 ; S = none ).
ck_cont_join(S0, T, S) :- ( T = borrow(P) -> ck_lib_more(S0, P, S) ; T = dangling(_) -> S = T ; S = S0 ).
ck_put_key(R, K, S, St0, St) :- ( ck_state(St0, K, _) -> ck_set(St0, K, S, St) ; S == none -> St = St0 ; ck_declare_under(St0, R, K, S, St) ).
%% a store through an element: another element's place, so the top is one of all again; under a map's constant key the old value is not read
ck_cont_exprs(G, Args, St0, St) :- ( ck_cont_op(G, Args, V, key(_)) -> nb_setval('$ck_unread', V), ( catch(ck_exprs(Args, St0, St1), X, ( nb_setval('$ck_unread', none), throw(X) )) -> true ; St1 = St0 ), nb_setval('$ck_unread', none), St = St1
    ; Args = [addr(id(V))|_], atom(V), nb_getval('$ck_tops', Ts), memberchk(V, Ts) -> ck_cont_fold_([V], St0, St1), ck_exprs(Args, St1, St) ; ck_exprs(Args, St0, St) ).
ck_cont_fold(F, Args, St0, St) :- nb_getval('$ck_tops', Ts), nb_getval('$ck_unread', U), findall(V, ( member(V, Ts), V \== U, nth1(I, Args, A), ( A == addr(id(V)) ; A == id(V) ), \+ ck_param_const_pointee(id(F), I) ), Vs), ck_cont_fold_(Vs, St0, St).
ck_cont_fold_([], St, St).
ck_cont_fold_([V|Vs], St0, St) :- atom_concat(V, '.$held', G), atom_concat(V, '.$top.$held', K),
    ( ck_state(St0, K, T), T \== none -> ck_state_or(St0, G, G0), ck_cont_join(G0, T, G1), ck_put_key(V, G, G1, St0, St1), ck_set(St1, K, none, St2) ; St2 = St0 ), ck_cont_fold_(Vs, St2, St).
ck_lib_dtor(F) :- atom(F), sub_atom(F, _, _, _, '.dtor.'), cpp_library_function(F).
%% A MEMBER THAT REPLACES WHAT ITS OBJECT HOLDS (0.216): `operator=', `assign', `clear', `reset' -- the old borrows are not
%% read, a dangling one among them, and what the member is handed, read where the object still held its old value (`sv =
%% sv.substr(1)' borrows what sv borrowed), is all the object holds after; nothing handed, it holds nothing. A view
%% given a new string after the old one died was `use of a borrow after its owner was consumed'
ck_lib_replacing(F, A0, St, Obj) :- ccl_lang(cpp), atom(F), ck_lib_replace_name(F), cpp_library_function(F), ck_lib_member(F), ck_lib_holder(A0, St, Obj),
    ck_lib_obj_type(Obj, T), ck_holds_lib_borrow(T), \+ ( ( A0 = addr(call(id(G), _)) ; A0 = call(id(G), _) ), atom(G), sub_atom(G, _, _, _, '.op.index.') ).   % ... AN ELEMENT'S OWN ASSIGNMENT REPLACES THE ELEMENT ALONE (1.6.288): `m[1] = w;' of a map of vectors of pointers let go of all that m held, and the use of m after another element's source had ended built
ck_lib_replace_name(F) :- member(W, ['.assign.', '.clear.', '.reset.']), sub_atom(F, _, _, _, W), !.
ck_lib_replace(Obj, F, Args, St0, St1, St) :- Args = [_|As], ck_lib_self(Obj, St0, Self),
    (   ck_lib_handed(As, Self, St0, P) -> ck_lib_store_into(Obj, P, replace, call(id(F), Args), St1, St)
    ;   ck_where(Obj, St1, local(E1)) -> ck_unhold(E1, St1, St)
    ;   St = St1 ).
%% ---- what a function of the program stores of its parameters (0.217) ----
%% A FUNCTION THAT STORES ONE PARAMETER'S BORROW IN ANOTHER'S OBJECT -- a member's `items.push_back(w)', `put(v, p)' over
%% `v.push_back(p)', a view member's `sv = v', `r = p' through a reference -- makes its call do the same (ck_flow_store/4):
%% what the caller hands for the holder holds what it hands for the stored one, so `Registry r; r.add(&w); return r;' is
%% `borrow_escapes' and `r.add(&w)' over a reference parameter r `borrow_stored', where until 0.217 the call stored
%% nothing; and one that stores it in a global's or a static's object (`all.push_back(p)', `gsv = v') makes its call
%% store it there, `borrow_stored' for a borrow of the caller's local. The flows are found before the walk, over the
%% program's own functions (ck_flows/1): a store whose object or slot is reached through a parameter that is a pointer or
%% a reference, or is a global's or a static's, of an argument that is another parameter's value, and a call of a
%% function with a flow over the caller's own parameters, until no flow is new. C has none: a store of a pointer
%% parameter's borrow is `borrow_stored' in the function itself, wherever it goes (ck_into_plain/6), and so is one into a
%% plain pointer member in C++; the flows are what the function accepts -- a library object's store, a library value's,
%% a slot through a reference
ck_flows(Units) :- nb_setval('$ck_flows', []), nb_setval('$ck_fl2_any', no), nb_setval('$ck_fl2_forms', []), nb_setval('$ck_fl2_st', []), nb_setval('$ck_fl2_in', []), nb_setval('$ck_fl2_tg', []), nb_setval('$ck_flow_forms', []), nb_setval('$ck_flow_lj', []), nb_setval('$ck_flow_ljs', []),
    findall(f(F, Ps, B, Ls), ( ck_unit_item(Units, function(_, _, _, F, Ps, _, B)), atom(F), \+ catch(cpp_library_function(F), _, fail),
        ck_body_locals(B, Ls) ), Fns),
    Fns = [_|_], !,
    findall(F-LJ, ( member(f(F, Ps, B, Ls), Fns), ck_flow_locals(Ps, B, Ls, LJ), LJ \== [] ), LJs), nb_setval('$ck_flow_ljs', LJs),
    findall(flow(F, J, I), ( member(f(F, Ps, B, Ls), Fns), ck_flow_in(F), ck_flow_direct(Ps, B, Ls, J, I) ), Fl0), sort(Fl0, Fl1),
    findall(ff(F, C, J), ( member(f(F, Ps, B, Ls), Fns), ck_flow_in(F), ck_sub_term(C, B), nonvar(C), C = assign('=', _, R), ck_flow_target(C, Ps, Ls, I, _), ck_flow_value(R, Ps, J), J \== I ), FF0),
    sort(FF0, FF), nb_setval('$ck_flow_forms', FF),   % the plain stores that are flows, each with its function and the parameter that it stores (1.6.127, ck_flow_carried/2)
    ck_flows_close(Fns, Fl1, 8, Fl), nb_setval('$ck_flows', Fl), nb_setval('$ck_flow_lj', []),
    findall(F, member(f(F, _, _, _), Fns), FNs), nb_setval('$ck_fl2_fns', FNs), findall(L, ( ck_lib_item(Units, I), ck_proto_item(I, L) ), RLs0), sort(RLs0, RLs), nb_setval('$ck_rd_lib', RLs), ck_fl2(Fns).   % ... and of what the parameters' objects hold (1.6.214)
ck_flows(_).
%% A LOCAL THAT HOLDS A PARAMETER'S BORROW AT ITS EVERY WRITE (1.6.127; '$ck_flow_ljs', a function's locals each with its
%% parameter's place, '$ck_flow_lj' the function's that the scan is in): `char *p = strchr(s, '='); *right = p + 1;' stores
%% s's borrow as `*right = s + 1' does, and was no flow, so C's own out-parameters of a place in an argument were
%% refused, `borrow_stored'. A local qualifies where each value that the function gives it -- its initializer, each
%% plain assignment, nulls aside -- is a flow's value of one parameter: the parameter, a pointer moved within it, a
%% place that a C library call answers in it (ck_library_place/3), another such local; and where it is no static. The
%% walk holds the store to it: what is stored there is that parameter's borrow (ck_flow_carried/2), so a local that a
%% write through its address changed is found there -- a test of the address here was caught by no program, and is gone
ck_flow_locals(Ps, B, Ls, LJ) :- findall(N-W, ck_flow_write(B, N, W), Ws), Ws \== [],
    findall(N, ( member(N-Sto, Ls), Sto \== static, \+ ck_param_pos(Ps, N, 1, _), memberchk(N-_, Ws) ), Ns0), sort(Ns0, Ns), Ns \== [], !,
    nb_setval('$ck_flow_lj', []), ck_flow_locals_fix(Ns, Ws, Ps, 4, LJ), nb_setval('$ck_flow_lj', []).
ck_flow_locals(_, _, _, []).
ck_flow_write(B, N, W) :- ck_sub_term(X, B), nonvar(X),
    (   X = var(N, _, I), atom(N), I \== none, W = v(I)
    ;   X = assign('=', L, R), nonvar(L), L = id(N), atom(N), W = v(R)
    ;   X = call(id(G), Args), atom(G), ck_lib_flow(G, J0, I0), ccl_nth(I0, Args, A), nonvar(A), A = addr(id(N)), atom(N), ccl_nth(J0, Args, AJ), W = v(AJ) ).   % `strtol(s, &end, 10)' writes a place in s (1.6.128, ck_lib_flow/3)
ck_flow_locals_fix(_, _, _, 0, LJ) :- !, nb_getval('$ck_flow_lj', LJ).
ck_flow_locals_fix(Ns, Ws, Ps, K, LJ) :- nb_getval('$ck_flow_lj', LJ0),
    findall(N-J, ( member(N, Ns), \+ memberchk(N-_, LJ0),
                   findall(J0, ( member(N-v(V), Ws), \+ ck_null(V), ( ck_flow_value(V, Ps, J1) -> J0 = J1 ; J0 = none ) ), Js), sort(Js, [J]), J \== none ), New),
    ( New == [] -> LJ = LJ0 ; append(LJ0, New, LJ1), nb_setval('$ck_flow_lj', LJ1), K1 is K - 1, ck_flow_locals_fix(Ns, Ws, Ps, K1, LJ) ).
ck_flow_in(F) :- nb_getval('$ck_flow_ljs', LJs), ( memberchk(F-LJ, LJs) -> true ; LJ = [] ), nb_setval('$ck_flow_lj', LJ).
%% the names a body declares, each with its storage class: a static local's slot outlives every call, a plain one's is the
%% call's own, whatever global it hides
ck_body_locals(B, Ls) :- findall(N-Sto, ( ck_sub_term(declaration(_, Sto, _, Vs), B), member(var(N, _, _), Vs) ), Ls).
ck_flow_direct(Ps, B, Ls, J, I) :- ck_sub_term(C, B), ck_flow_target(C, Ps, Ls, I, Hs), member(H, Hs), ck_flow_value(H, Ps, J), J \== I.
%% where a form stores: a library member's object, or a plain assignment's slot, reached through a parameter (its
%% position) or a global's or a static's (`out(G)')
ck_flow_target(C, Ps, Ls, I, Hs) :- ck_flow_form(C, A0, Hs), ( ck_flow_root(A0, Ps, I) -> true ; ck_flow_obj_out(A0, Ps, Ls, G), I = out(G) ).
ck_flow_target(bind_ref(L, R), Ps, _, I, [addr(R)]) :- nonvar(L), nonvar(R), ck_lvalue_form(R), ck_flow_slot_root(L, Ps, I).   % a constructor that binds a reference member (1.6.294)
ck_flow_target(assign('=', L, R), Ps, Ls, I, [R]) :- L \= call(_, _), ( ck_flow_slot_root(L, Ps, I) -> true ; ck_flow_out_slot(L, Ps, Ls, G), I = out(G) ).
ck_flow_form(call(id(G), [A0|As]), A0, As) :- atom(G), catch(cpp_library_function(G), _, fail), ck_lib_member(G), \+ ck_lib_no_store(G).
ck_flow_form(assign('=', call(id(G), [A0|_]), R), A0, [R]) :- atom(G), catch(cpp_library_function(G), _, fail), ck_lib_member(G).
ck_flows_close(_, Fl, 0, Fl) :- !.
ck_flows_close(Fns, Fl0, K, Fl) :-
    findall(flow(F, J, I), ( member(f(F, Ps, B, Ls), Fns), ck_flow_in(F), ck_sub_term(call(id(G), Args), B), atom(G), member(flow(G, GJ, GI), Fl0),
        ccl_nth(GJ, Args, AJ), ck_flow_value(AJ, Ps, J), ck_flow_close_target(GI, Args, Ps, Ls, I), J \== I ), New),
    append(Fl0, New, Fl1), sort(Fl1, Fl2), ( Fl2 == Fl0 -> Fl = Fl0 ; K1 is K - 1, ck_flows_close(Fns, Fl2, K1, Fl) ).
%% the holder: an object reached through a parameter that is a pointer or a reference -- `this', `v' of `std::vector<int *>
%% &v' -- never one by value, whose store is the callee's copy's
ck_flow_root(addr(E), Ps, I) :- !, ck_flow_name(E, N), ck_param_pos(Ps, N, 1, I), ck_flow_indirect(Ps, I).
ck_flow_root(id(N), Ps, I) :- !, ck_param_pos(Ps, N, 1, I), ck_flow_indirect(Ps, I).
ck_flow_root(call(id(G), [A|_]), Ps, I) :- atom(G), catch(cpp_library_function(G), _, fail), ck_flow_root(A, Ps, I).
%% the holder of a callee's flow, at a call in the caller: the argument for it, rooted at the caller's parameter or a global
ck_flow_close_target(out(G), _, _, _, out(G)) :- !.
ck_flow_close_target(GI, Args, Ps, Ls, I) :- ccl_nth(GI, Args, AI), ( ck_flow_root(AI, Ps, I) -> true ; ck_flow_obj_out(AI, Ps, Ls, G), I = out(G) ).
%% a library member's object that outlives every call: a global's or a static's, by its address or through a pointer
ck_flow_obj_out(addr(E), Ps, Ls, G) :- !, ck_flow_out_slot(E, Ps, Ls, G).
ck_flow_obj_out(id(N), Ps, Ls, G) :- !, ck_flow_out_slot(id(N), Ps, Ls, G).
ck_flow_obj_out(call(id(F), [A|_]), Ps, Ls, G) :- atom(F), catch(cpp_library_function(F), _, fail), ck_flow_obj_out(A, Ps, Ls, G).
%% a plain store's slot reached through a pointer or a reference parameter -- `s->p', `*pp', `a[i]' over a pointer, `r.p'
%% and `r' over a reference --, never the parameter's own variable nor a member of one by value, the callee's copy
ck_flow_slot_root(id(N), Ps, I) :- !, atom(N), ck_param_pos(Ps, N, 1, I), ck_flow_by_ref(Ps, I).
ck_flow_slot_root(member(E, _), Ps, I) :- !, ck_flow_slot_root(E, Ps, I).
ck_flow_slot_root(arrow(E, _), Ps, I) :- !, ck_flow_ptr_root(E, Ps, I).
ck_flow_slot_root(deref(E), Ps, I) :- !, ck_flow_ptr_root(E, Ps, I).
ck_flow_slot_root(index(E, _), Ps, I) :- ck_flow_ptr_root(E, Ps, I).
ck_flow_ptr_root(id(N), Ps, I) :- !, atom(N), ck_param_pos(Ps, N, 1, I), ck_flow_indirect(Ps, I).
ck_flow_ptr_root(E, Ps, I) :- ck_flow_slot_root(E, Ps, I).
ck_flow_by_ref(Ps, I) :- ck_param_type(Ps, I, T), catch(ccl_resolve_type(T, T1), _, fail), ( T1 = ref(_, _) ; T1 = rref(_, _) ), !.
%% a slot that outlives every call, reached by a name that is no parameter's: a static local's, or a global's that the body
%% declares no local of -- `g', `g.p', `g[i]', `*g'
ck_flow_out_slot(L, Ps, Ls, G) :- ck_flow_name(L, G), \+ ck_param_pos(Ps, G, 1, _),
    ( memberchk(G-Sto, Ls) -> Sto == static ; catch(ccl_declared(G, T), _, fail), T \= fn(_, _, _) ), !.
ck_flow_name(id(N), N) :- atom(N).
ck_flow_name(member(E, _), N) :- ck_flow_name(E, N).
ck_flow_name(arrow(E, _), N) :- ck_flow_name(E, N).
ck_flow_name(deref(E), N) :- ck_flow_name(E, N).
ck_flow_name(index(E, _), N) :- ck_flow_name(E, N).
ck_param_pos([P|_], N, I, I) :- ( P = param(_, N) ; P = param(_, N, _) ), !.
ck_param_pos([_|Ps], N, I0, I) :- I1 is I0 + 1, ck_param_pos(Ps, N, I1, I).
ck_flow_indirect(Ps, I) :- ck_param_type(Ps, I, T), catch(ccl_resolve_type(T, T1), _, fail), ( T1 = ptr(_, _) ; T1 = ref(_, _) ; T1 = rref(_, _) ), !.
%% what is stored: a parameter's value that borrows -- a pointer's, a reference's referent (`&r'), a library object's --, under
%% a cast, a move or a forward, or an initializer list's item; ... AND A VALUE COMPUTED FROM ONE (0.221): a pointer or an
%% iterator moved within what it points into (`p + n', `n + p', `p - n'), and a place in a pointer's pointee (`&p->f',
%% `&p[i]', `&*p'), which a flow took for none, so `out.push_back(&p->v)' over the caller's `&s' let `s' escape with `out'.
%% AN OWN PARAMETER'S VALUE IS NO BORROW (1.6.5): the call moves the caller's owner into it, so its store is the owner's
%% and no flow -- `put(b)' over `size_t put(own blk *b) { slot[0] = b; ... }' was `borrow_stored' in C++ and taken in C
ck_flow_value(id(N), _, J) :- atom(N), nb_current('$ck_flow_lj', LJ), memberchk(N-J0, LJ), !, J = J0.   % a local that holds a parameter's borrow at its every write (1.6.127, ck_flow_locals/4)
ck_flow_value(call(id(G), As), Ps, J) :- atom(G), ck_library_place(G, As, A), !, ck_flow_value(A, Ps, J).   % a place that a C library call answers in its argument (1.6.127): `strchr(s, c)'
ck_flow_value(id(N), Ps, J) :- !, ck_param_pos(Ps, N, 1, J), ck_param_type(Ps, J, T), catch(ccl_resolve_type(T, T1), _, fail),
    ( T1 = ptr(_, _) -> \+ ck_own_type(T), \+ ck_own_type(T1) ; T1 = ref(_, RT) -> ( ck_borrowing_type(RT) -> \+ ck_own_record(RT) ; catch(ccl_resolve_type(RT, arr(_, _)), _, fail) ) ; T1 = rref(_, RT) -> ck_borrowing_type(RT) ; ck_borrowing_type(T1) ).   % a reference to an array by its name is its first element's address (1.6.214): `template <int N> str(const char (&s)[N]) : p(s) {}' was `a borrow stored where it cannot be followed'
ck_flow_value(addr(E), Ps, J) :- !, ck_flow_name(E, N), ck_param_pos(Ps, N, 1, J), ck_param_type(Ps, J, T), catch(ccl_resolve_type(T, T1), _, fail), ( T1 = ref(_, _) ; T1 = rref(_, _) ; T1 = ptr(_, _), ck_flow_pointee(E) ), !.
ck_flow_value(bin(Op, X, Y), Ps, J) :- memberchk(Op, ['+', '-']), !, ( ck_flow_value(X, Ps, J), \+ ck_flow_ptr_operand(Y, Ps) ; Op == '+', ck_flow_value(Y, Ps, J), \+ ck_flow_ptr_operand(X, Ps) ).   % a pointer moved by an INTEGER: `b - a' of two pointers is a number, which borrows nothing (0.221: `n = (int) (b - a)' made a flow of b into *this)
ck_flow_value(cast(_, X), Ps, J) :- !, ck_flow_value(X, Ps, J).
ck_flow_value(ccast(_, _, X), Ps, J) :- !, ck_flow_value(X, Ps, J).
ck_flow_value(move(X), Ps, J) :- !, ck_flow_value(X, Ps, J).
ck_flow_value(call(id(G), [X]), Ps, J) :- atom(G), catch(cpp_library_function(G), _, fail), \+ ck_lib_member(G), !, ck_flow_value(X, Ps, J).
ck_flow_value(S, Ps, J) :- ck_il_items(S, Items), member(item(_, V), Items), ck_flow_value(V, Ps, J).
%% ... a record of the program's that a reference names is copied, what it holds and never its own address (1.6.214; [class.copy.assign]/12): `static void swap_(S &a, S &b) { S t = a; a
%% = b; b = t; }' over a struct with a `const char *' left each holding the other, and `*h = s' after it was `a borrow stored where it cannot be followed: 't''. What the
%% objects hold is ck_fl2/1's
ck_own_record(T) :- catch(ccl_resolve_type(T, base(_, [struct(N, _)])), _, fail), \+ ck_library_class(N), \+ ck_closure_type(T), \+ ck_view_type(T).
%% an operand of pointer type: a parameter's by the parameter list, else as the inference types it
ck_flow_ptr_operand(id(N), Ps) :- ck_param_pos(Ps, N, 1, J), ck_param_type(Ps, J, T), catch(ccl_resolve_type(T, T1), _, fail), ( T1 = ptr(_, _) ; T1 = arr(_, _) ), !.
ck_flow_ptr_operand(E, _) :- ck_pointer_arg(E).
%% a place reached through the pointer, not the pointer's own variable: `p->f', `p[i]', `*p', a member of one
ck_flow_pointee(arrow(_, _)).
ck_flow_pointee(index(_, _)).
ck_flow_pointee(deref(_)).
ck_flow_pointee(member(E, _)) :- ck_flow_pointee(E).
ck_sub_term(T, T).
ck_sub_term(X, T) :- compound(T), T =.. [_|As], member(A, As), ck_sub_term(X, A).
%% a call of a function with flows: the holder's object takes the stored argument's borrow, as a library member's would
ck_flow_store(F, Args, St0, St) :- atom(F), findall(J-I-How, ( ck_lib_fill(F, J, I), How = fill ; ck_lib_flow(F, J, I), How = flow ), Fs), Fs \== [], !, ck_lib_flows(Fs, F, Args, St0, St).   % a C library function's out-parameter (1.6.128)
ck_flow_store(F, Args, St0, St) :- atom(F), nb_current('$ck_flows', [_|_]), nb_getval('$ck_flows', Fl), findall(J-I, member(flow(F, J, I), Fl), JIs), JIs \== [],
    catch(ccl_declared(F, fn(_, Ps, _)), _, fail), !, ck_flow_apply(JIs, F, Args, Ps, St0, St).
ck_flow_store(F, [D0, S0], St0, St) :- atom(F), ccl_lang(cpp), ck_copy_ctor(F, K), ck_flow_place(ptr, D0, D), ck_flow_place(K, S0, S), ck_path(D, Key), atom(Key), !, ck_value_held(S, Key, St0, St0, St).
ck_flow_store(_, _, St, St).
ck_lib_flows([], _, _, St, St).
ck_lib_flows([J-I-How|Fs], F, Args, St0, St) :-
    (   ccl_nth(J, Args, AJ), ccl_nth(I, Args, AI), \+ ck_null(AI), ck_flow_holder(AI, ptr, Obj), ( How == flow -> true ; ck_where(Obj, St0, local(_)) ) -> ck_lib_flow_(AJ, Obj, F, Args, St0, St1)
    ;   St1 = St0 ),
    ck_lib_flows(Fs, F, Args, St1, St).
ck_lib_flow_(AJ, Obj, F, Args, St0, St) :-
    (   ck_null(AJ) -> St = St0 % `strtok_r(NULL, d, &save)': the pointer keeps the place that it holds
    ;   ck_lib_handed([AJ], none, St0, P) -> ck_lib_store_into(Obj, P, replace, call(id(F), Args), St0, St)
    ;   ck_where(Obj, St0, local(E1)) -> ck_unhold(E1, St0, St)   % a place in static storage: the pointer holds nothing that ends
    ;   St = St0 ).
%% A CLASS'S COPY OR MOVE CONSTRUCTOR CARRIES WHAT ITS SOURCE HOLDS (1.6.155; the record of 0.238): `Holder c = h; return c;' over
%% a holder whose vector took `&x' returned the borrow -- the constructor's member stores carry nothing, as a flow; the new
%% object holds what the source holds, as a plain record's copy does (ck_value_held/5)
ck_copy_ctor(F, K) :- catch(ccl_declared(F, fn(R, [param(TT, this), param(PT, _)], false)), _, fail), catch(ccl_resolve_type(R, base(_, [void])), _, fail),
    catch(ccl_resolve_type(TT, ptr(_, TC)), _, fail), ( PT = ref(_, SC) -> K = ref ; PT = rref(_, SC) -> K = ref ; catch(ccl_resolve_type(PT, ptr(_, SC)), _, fail), K = ptr ), ck_same_type(TC, SC),
    ck_type_tag(TC, Tag), atomic_list_concat(Segs, '.', Tag), ccl_last(Segs, Short), atomic_list_concat([Tag, '.', Short, '.'], Pre), sub_atom(F, 0, _, _, Pre).
ck_type_tag(T, Tag) :- catch(ccl_resolve_type(T, base(_, Ss)), _, fail), member(S, Ss), ( S = struct(Tag) ; S = struct(Tag, _) ), atom(Tag), !.
ck_flow_place(ref, E0, E) :- !, nonvar(E0), ck_strip_move(E0, E).
ck_flow_place(_, E, P) :- nonvar(E), E = addr(P), !.
ck_flow_place(_, E, deref(E)) :- nonvar(E).
%% WHAT A FUNCTION STORES OF WHAT ITS PARAMETERS' OBJECTS HOLD (1.6.214; C17 6.5.2.3, 6.5.16.1): `d->p = s->p', `*d = *s', a swap `t = *a;
%% *a = *b; *b = t;', a cursor's `*ps = s' over `s = *ps', a lexer's token, a list linked, unlinked and reversed, `o->name = v[++i]' and
%% `out[n++] = strtok(NULL, " ")' were `a borrow stored where it cannot be followed' in the function, where clang builds each. The
%% flows above are of a parameter's own value; here a store's SOURCES are v(J), parameter J's value, h(J), a pointer read out of
%% what J reaches, a(N), a local's address, g(G), static storage, and its TARGETS the objects at such addresses: o(I), the object
%% that parameter I points to, deep(I), one that a pointer in it reaches, out(G). A local's sources are the union over every
%% write of its name, of its members and through its address, to a fixpoint (ck_fx_locals/5), so a conditional's arms, a
%% compound literal's items, a local that two parameters give and one that another function's flow writes (`skip(s, &e)') carry
%% each of theirs. Where a source or a target is not known the store is no flow, and the walk refuses it as before
%% (ck_flow_carried/2); a call hands what each source borrows to each target's object (ck_fl2_store/4)
ck_fl2(Fns) :- ccl_nm_open('$ck_fl2'), ccl_nm_open('$ck_rd'), ck_rd_table(Fns), ccl_nm_open('$ck_cap_addr'), ( ccl_lang(cpp) -> forall(( member(f(F0, _, B0, _), Fns), atom(F0), sub_atom(F0, _, _, _, '.op.call.') ), ( findall(M, ( ck_sub_term(X, B0), nonvar(X), X = addr(Y), nonvar(Y), Y = arrow(id(this), M) ), Ms), ccl_nm_put('$ck_cap_addr', F0, Ms) )) ; true ), findall(Fx, ( member(f(F, Ps, B, _), Fns), ck_fx_compile(F, Ps, B, Fx) ), Fxs), nb_setval('$ck_fl2_any', yes),
    (   ck_fl2_rounds(Fxs, all, 8)
    ->  findall(R, ( member(Fx, Fxs), ck_fx_answer(Fx, R) ), Rs), findall(ff2(F, C, Js), member(ff2(F, C, Js), Rs), Ffs), nb_setval('$ck_fl2_forms', Ffs), findall(tg(F, C, T), member(tg(F, C, T), Rs), Tgs), nb_setval('$ck_fl2_tg', Tgs),
        findall(st(F, N, K), member(st(F, N, K), Rs), Sts), nb_setval('$ck_fl2_st', Sts), findall(F, member(in(F), Rs), Ins), nb_setval('$ck_fl2_in', Ins)
    ;   nb_setval('$ck_fl2_any', no) ).   % that do not settle: no flow of these, and each such store refused as before
ck_fx_data(PT) :- catch(ccl_resolve_type(PT, ptr(_, T)), _, fail), catch(ccl_resolve_type(T, base(_, [W|_])), _, fail), W \== void, W \= struct(_, _), W \= union(_, _), \+ ck_fx_carries(T).
ck_fx_carries(T) :- ( \+ catch(ck_plain_type(T), _, fail) -> true ; ck_ref_record(T) ).
ck_plain_type(T) :- ccl_resolve_type(T, _), ( T = ref(_, T1) ; T = rref(_, T1) ; T1 = T ), !, \+ ck_carries_type(T1).
%% A FUNCTION'S WRITES, CALLS AND RETURNS, EACH EXPRESSION ONCE as a term over its locals' sources, so that the rounds ask no type: k(S) a set,
%% ld(X) what is read at X's addresses, u(Xs) a union, cl(G, Xs) a call of the unit's function, xt(Xs) of another's, nm(Ns) a form
%% that is not followed, over the names Ns. fx(F, the own parameters, the locals' first sources, edges, callees, statics asked)
ck_fx_compile(F, Ps, B, fx(F, Own, Ss, Es, Gs)) :-
    findall(X, ( ck_sub_term(Y, B), nonvar(Y), ck_fx_item(Y, X) ), Xs), Xs \== [], findall(l(N, T, Sto), member(l(N, T, Sto), Xs), Ls),
    findall(G, ( member(c(G, _), Xs) ), Gs0), sort(Gs0, Gs), ck_fx_start(Ps, Ls, Ss), nb_setval('$ck_fx', Ss),
    findall(O, ( nth0(J0, Ps, P), J is J0 + 1, ( P = param(PT, _) ; P = param(PT, _, _) ), ( ck_own_type(PT), O = J ; ck_fx_data(PT), O = d(J) ) ), Own),   % ... and those that point to data that holds no pointer, no place of a store of one (1.6.214)
    ccl_scope_push, ( catch(( ck_fx_open(Ps, Ls), findall(E, ( member(X, Xs), ck_fx_edge_of(X, E) ), Es) ), _, fail) -> true ; Es = [] ), ccl_scope_pop.
ck_fx_item(declaration(_, Sto, _, Vs), l(N, T, static)) :- memberchk(Sto, [static, extern]), is_list(Vs), member(V, Vs), nonvar(V), V = var(N, T, _), atom(N).
ck_fx_item(var(N, T, _), l(N, T, none)) :- atom(N), nonvar(T).   % a for's too
ck_fx_item(var(N, _, I), w(id(N), I, none)) :- atom(N), nonvar(I), I \== none.
ck_fx_item(assign('=', L, R), w(L, R, assign('=', L, R))) :- nonvar(L), nonvar(R).
ck_fx_item(bind_ref(L, R), w(L, addr(R), bind_ref(L, R))) :- nonvar(L), nonvar(R), ck_lvalue_form(R).   % a reference member bound (1.6.294)
ck_fx_item(call(id(G), As), c(G, As)) :- atom(G).
ck_fx_item(return(_, E), w('$ret', E, none)) :- nonvar(E), E \== none.
ck_fx_open(Ps, Ls) :- findall(N, ( member(l(N, T, _), Ls), catch(ccl_resolve_type(T, arr(_, _)), _, fail) ), As), nb_setval('$ck_fx_arrays', As), ccl_declare_params(Ps), findall(N-T, member(l(N, T, _), Ls), NTs0), sort(NTs0, NTs), ck_fx_twice(NTs, Ms),
    forall(( member(l(N, T, _), Ls), \+ ck_param_pos(Ps, N, 1, _) ), ( memberchk(N, Ms) -> ccl_declare(N, unknown) ; ccl_declare(N, T) )).
%% ... the names that two declarations of two types have, by one sort (1.6.229): each local walked all of them
ck_fx_twice([N-_, N1-T|NTs], Ms) :- !, ( N1 == N -> Ms = [N|Ms1] ; Ms = Ms1 ), ck_fx_twice([N1-T|NTs], Ms1).
ck_fx_twice(_, []).
%% a parameter's own value at first, h(J) of a record by value, r(J) a reference's; a local's none; a static's is no local's
ck_fx_start(Ps, Ls, [s('$mem', [])|Ss]) :- findall(s(N, S), ( nth0(J0, Ps, P), J is J0 + 1, ( P = param(T, N) ; P = param(T, N, _) ), atom(N), ck_fx_param(T, J, S) ), Ss0),
    findall(N, member(l(N, _, static), Ls), Sts), findall(s(N, []), ( member(l(N, _, none), Ls), \+ memberchk(N, Sts), \+ memberchk(s(N, _), Ss0) ), Ss1), append(Ss0, Ss1, Ss2), sort(Ss2, Ss).
ck_fx_param(T, J, S) :- catch(ccl_resolve_type(T, T1), _, fail), ( ( T1 = ptr(_, _) ; T1 = arr(_, _) ) -> S = [v(J)] ; ( T1 = ref(_, _) ; T1 = rref(_, _) ) -> S = [r(J)] ; ck_fx_carries(T1) -> S = [h(J)] ; S = [] ).
%% an edge: e(the addresses written, the sources, the store's form or none, whether it is one that the walk may not follow)
ck_fx_edge_of(w(L, R, Form), e(T, S, Form, Far)) :- ck_fs(R, S), S \== k([]), ( L == '$ret' -> T = k(['$ret']) ; ck_fa(L, T) ), ( Form \== none, ck_fx_far(L) -> Far = far ; Far = near ).
ck_fx_edge_of(c(G, As), c(G, Xs, Ls)) :- As \== [], ck_fx_args(G, As, Xs), ( ck_fx_known(G) -> Ls = [] ; findall(N, ( nth0(_, As, A), \+ ck_fx_inert(A), ck_sub_term(X, A), nonvar(X), X = id(N), atom(N), nb_getval('$ck_fx', Ss), memberchk(s(N, _), Ss), ccl_type_of(X, NT), ck_fx_carries(NT) ), Ls) ).
%% ... an address of a part that holds no pointer that a function may give, a closure's std::string (1.6.294)
ck_fx_inert(addr(E)) :- nonvar(E), E = member(_, _), catch(ccl_type_of(E, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, R), _, fail), ( R = base(_, [struct(N, _)]), atom(N), ck_library_class(N) -> \+ ck_lib_borrowing(N) ; \+ ck_fx_carries(R) ).
ck_fx_known(G) :- ( ck_lib_flow(G, _, _) ; nb_getval('$ck_fl2_fns', Fs), memberchk(G, Fs) ), !.
ck_fx_args(G, As, Xs) :- ( catch(ccl_declared(G, fn(_, Sig0, _)), _, fail) -> Sig = Sig0 ; Sig = [] ), findall(X, ( nth0(I0, As, A), I is I0 + 1, ck_fx_arg(Sig, I, A, X) ), Xs).
ck_fx_arg(Sig, I, A, S) :- ( ck_param_type(Sig, I, PT), catch(ccl_resolve_type(PT, T1), _, fail), ( T1 = ref(_, _) ; T1 = rref(_, _) ), A \= addr(_) -> ck_fa(A, S) ; ck_fs(A, S) ).   % a reference parameter takes the place
ck_fx_far(arrow(_, _)).
ck_fx_far(deref(_)).
ck_fx_far(index(_, _)).
ck_fx_far(member(E, _)) :- ck_fx_far(E).
%% the address of a place
ck_fa(E, k([unknown])) :- var(E), !.
ck_fa(id(N), k(S)) :- atom(N), !, nb_getval('$ck_fx', Ss), ( memberchk(s(N, S0), Ss) -> ( member(r(J), S0) -> S = [r(J)] ; S = [a(N)] ) ; S = [g(N)] ).
ck_fa(member(E, _), S) :- !, ck_fa(E, S).
ck_fa(arrow(E, _), S) :- !, ck_fs(E, S).
ck_fa(deref(E), S) :- !, ck_fs(E, S).
ck_fa(index(E, _), S) :- !, ck_fs(E, S).
ck_fa(cast(_, E), S) :- !, ck_fa(E, S).
ck_fa(ccast(_, _, E), S) :- !, ck_fa(E, S).
ck_fa(call(id(G), [A|_]), S) :- ck_fs_lib(G, A, S), !.
ck_fa(call(F, As), S) :- !, ck_fs(call(F, As), S).   % a member of a record that a call gives
ck_fa(E, S) :- ck_fs_names(E, S).
%% the sources of a value
ck_fs(E, k([unknown])) :- var(E), !.
ck_fs(E, k([])) :- \+ compound(E), !.
ck_fs(E, k([])) :- functor(E, F, 1), memberchk(F, [int, uint, long, ulong, char, str, wstr, u16str, u32str, u8str, float, sizeof, sizeof_type, alignof_type]), !.
ck_fs(E, k([])) :- catch(ck_null(E), _, fail), !.
ck_fs(init(Is), S) :- is_list(Is), !, findall(V, member(item(_, V), Is), Vs), ck_fs_join(Vs, S).
ck_fs(compound_lit(_, I), S) :- !, ck_fs(I, S).
ck_fs(E, k([])) :- E \= move(_), catch(ccl_type_of(E, T), _, fail), T \== unknown, \+ ck_fx_carries(T), \+ catch(ccl_resolve_type(T, arr(_, _)), _, fail), !.   % a number, a pointer to a function; an array is its own address, `char w[4]; s->ud = w;' (1.6.214)
ck_fs(id(N), S) :- atom(N), !, ck_fa(id(N), S0), ck_fs_read(id(N), S0, S).
ck_fs(E, S) :- ( E = member(_, _) ; E = arrow(_, _) ; E = deref(_) ; E = index(_, _) ), !, ck_fa(E, S0), ck_fs_read(E, S0, S).
ck_fs(addr(E), S) :- !, ck_fa(E, S).
ck_fs(stmt_expr(block(Is)), S) :- append(_, [expr(_, E)], Is), nonvar(E), !, ck_fs(E, S).   % a temporary's value, its items the edges that its block writes (1.6.294)
ck_fs(cast(_, E), S) :- !, ck_fs(E, S).
ck_fs(move(E), mv(S)) :- !, ck_fs(E, S).   % ... memory given away is no borrow of the object that it leaves, m(J), as `z->C[j] = move(y->C[j + 2]);' (1.6.214): the new holder holds what the block does
ck_fs(ccast(_, _, E), S) :- !, ck_fs(E, S).
ck_fs(bin(Op, A, B), S) :- memberchk(Op, ['+', '-']), !, ck_fs_join([A, B], S).
ck_fs(cond(_, A, B), S) :- !, ck_fs_join([A, B], S).
ck_fs(comma(_, B), S) :- !, ck_fs(B, S).
ck_fs(assign('=', _, R), S) :- !, ck_fs(R, S).
ck_fs(E, S) :- ( E = assign(_, L, _) ; E = preinc(L) ; E = predec(L) ; E = postinc(L) ; E = postdec(L) ), !, ck_fs(L, S).
ck_fs(call(id(G), As), S) :- atom(G), ck_library_place(G, As, A), !, ck_fs(A, S).
ck_fs(call(id(G), [A|_]), S) :- ck_allocator(G), !, ( memberchk(G, [realloc, '__builtin_realloc']) -> ck_fs(A, S0), S = u([k([a('$mem')]), S0]) ; S = k([a('$mem')]) ).
ck_fs(call(id(G), [A|_]), S) :- ck_fs_lib(G, A, S), !.   % ... a place that a parameter's library objects hold (1.6.294), `void put(Node *o) { kids.back()->up = o; }': the object that the parameter points to, as `kid->up = o;' is
ck_fs(call(id(G), As), S) :- atom(G), !, ck_fx_args(G, As, Xs), ( ck_fx_known(G) -> S = cl(G, Xs) ; S = xt(Xs) ).
ck_fs(E, S) :- ck_fs_names(E, S).
%% ... what a place holds: an array's own address, or the value there, lw(X) where it points to data that holds no pointer, `greek[1]' of a static
%% `const char *greek[]', which no store of a pointer goes through
ck_fs_read(E, S0, S) :- ( ck_fx_array(E) -> S = S0 ; E = id(N), catch(ccl_type_of(E, unknown), _, fail), nb_getval('$ck_fx_arrays', As), memberchk(N, As) -> S = u([S0, ld(S0)])   % a name that two blocks declare with two types, an array's one, `char w[8]' and `char w[4]': its address or its value
    ; catch(ccl_type_of(E, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, ptr(_, PT)), _, fail), \+ ck_fx_carries(PT) -> S = lw(S0) ; S = ld(S0) ).
ck_fs_join(Es, S) :- findall(S1, ( member(E, Es), ck_fs(E, S1), S1 \== k([]) ), Ss), ( Ss == [] -> S = k([]) ; Ss = [S1] -> S = S1 ; S = u(Ss) ).
ck_fs_names(E, nm(Ns)) :- nb_getval('$ck_fx', Ss), findall(N, ( ck_sub_term(X, E), nonvar(X), X = id(N), atom(N), memberchk(s(N, _), Ss) ), Ns0), sort(Ns0, Ns).
ck_fx_array(E) :- catch(ccl_type_of(E, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, arr(_, _)), _, fail), \+ ( E = id(N), nb_getval('$ck_fx', Ss), memberchk(s(N, S), Ss), member(v(_), S) ).
%% the flows of every function until none is new: a round asks again those that call one whose flows are new; none where they do not settle
ck_fl2_rounds(_, _, 0) :- !, fail.
ck_fl2_rounds(Fxs, Dirty, K) :-
    findall(F, ( member(Fx, Fxs), Fx = fx(F, _, _, _, Gs), ( Dirty == all -> true ; member(G, Gs), memberchk(G, Dirty) -> true ), ck_fx_flows(Fx, Fl), ( ccl_nm_get('$ck_fl2', F, Fl0) -> true ; Fl0 = [] ), Fl \== Fl0, ccl_nm_put('$ck_fl2', F, Fl) ), New),
    ( New == [] -> true ; K1 is K - 1, ck_fl2_rounds(Fxs, New, K1) ).
ck_fx_flows(fx(F, Own, Ss, Es, _), Fl) :- ck_fx_fix(Es, Ss, 12, Ss1), findall(S-T, ( member(E, Es), ck_fx_edge(E, Ss1, Ts, Srcs, _, _), ck_fx_whole(Srcs, Ss1, Srcs1), member(T0, Ts), ck_fx_out(T0, T), \+ ( ( T0 = v(D0) ; T0 = h(D0) ), memberchk(d(D0), Own) ), member(S9, Srcs1), ( ck_fx_kept(S9, T, Own), S = S9 ; S9 = v(J9), memberchk(J9, Own), S = m(J9) ; S9 = r(J9), T == ret, S = v(J9) ), \+ ( S = m(J1), ( T == o(J1) ; T == deep(J1) ) ) ), Fl0),
    ( ck_fx_fresh(Es, Ss1) -> findall(v(J)-fresh(M), ( member(E1, Es), ck_fx_edge(E1, Ss1, Ts1, S1, Fm, _), memberchk(a('$mem'), Ts1), ( nonvar(Fm), Fm = assign(_, L, _), nonvar(L), L = arrow(_, M0), atom(M0) -> M = M0 ; M = any ), member(v(J), S1), \+ memberchk(J, Own) ), Fl1) ; Fl1 = [] ), append(Fl0, Fl1, Fl2), sort(Fl2, Fl), atom(F).
%% ... AND WHAT NEW MEMORY THAT IT RETURNS HOLDS (1.6.214; C17 6.5.16.1): `struct N *n = malloc(sizeof *n); n->next = h; return n;' over a parameter h, the push of a list, was `a borrow stored where it
%% cannot be followed'. The memory is the caller's through the result alone, no store hands it elsewhere, and a call's result holds what each such argument borrows, under the member that
%% it was stored in (ck_fl2_result/5): `h = push(&x, 1);' ends with x, and new memory handed so is still the caller's to free
ck_fx_fresh(Es, Ss) :- memberchk(s('$mem', [_|_]), Ss), findall(T, ( member(E, Es), ck_fx_edge(E, Ss, Ts, Srcs, _, _), memberchk(a('$mem'), Srcs), member(T, Ts) ), Ts1), memberchk('$ret', Ts1), \+ ( member(T, Ts1), T \== '$ret', T \= a(_) ).
%% ... AND WHAT NEW MEMORY THAT IT LINKS INTO A PARAMETER'S OBJECT HOLDS IS THAT OBJECT'S (1.6.214): `s->f = f; s->ud = ud; s->next = move(b->subs); b->subs = move(s);' over `own struct sub *s =
%% malloc(sizeof *s)' and a parameter `struct bus *b', a callback's registration, was `a borrow stored where it cannot be followed: 'ud''. The memory goes into the objects of
%% parameters alone, and a call's argument for each of them holds what the stored one borrows
ck_fx_linked(Es, Ss) :- memberchk(s('$mem', [_|_]), Ss), findall(T, ( member(E, Es), ck_fx_edge(E, Ss, Ts, Srcs, _, _), memberchk(a('$mem'), Srcs), member(T, Ts), T \= a(_) ), Ts0), sort(Ts0, Ts1), Ts1 \== [],
    \+ ( member(T1, Ts1), \+ ( ck_fx_param_src(T1), ck_fx_out(T1, _) ) ).
ck_fx_kept(h(_), _, _).
ck_fx_kept(m(_), _, _).
ck_fx_kept(v(J), _, Own) :- \+ memberchk(J, Own).
ck_fx_kept(S, ret, _) :- ( S = g(_) ; S == unknown ; S == res ; S = a('$mem') ).
ck_fx_out(v(I), o(I)).
ck_fx_out(r(I), o(I)).
ck_fx_out(h(I), deep(I)).
ck_fx_out(m(I), deep(I)).
ck_fx_out(g(G), out(G)).
ck_fx_out('$ret', ret).
%% each local's sources, to a fixpoint over its writes
ck_fx_fix(_, _, 0, _) :- !, fail.
ck_fx_fix(Es, Ss0, K, Ss) :- findall(N-S, ( member(E, Es), ck_fx_edge(E, Ss0, T, Srcs, _, _), member(a(N), T), member(S, Srcs) ), New0), sort(New0, New),
    findall(s(N, Sx), ( member(s(N, S0), Ss0), findall(S1, member(N-S1, New), Add), append(S0, Add, S2), sort(S2, Sx) ), Ss1),
    ( Ss1 == Ss0 -> Ss = Ss0 ; K1 is K - 1, ck_fx_fix(Es, Ss1, K1, Ss) ).
%% an edge under the locals' sources: the addresses and the sources, a call's by the callee's flows
ck_fx_edge(e(Tx, Sx, Form, Far), Ss, T, Srcs, Form, Far) :- ck_fe(Sx, Ss, Srcs), Srcs \== [], ck_fe(Tx, Ss, T0), ( T0 == [] -> T = [unknown] ; T = T0 ).
ck_fx_edge(c(G, Xs, _), Ss, T, Srcs, none, near) :- ck_fx_known(G), !, ck_fx_flow_of(G, Src, Tgt), Tgt \== ret, ck_fx_src(Src, Xs, Ss, Srcs), Srcs \== [], ck_fx_tgt(Tgt, Xs, Ss, T).
ck_fx_edge(c(_, Xs, Ls), Ss, T, [unknown], none, near) :- Ls \== [], nth0(I, Xs, X), ck_fe(X, Ss, T0), findall(a(N), ( member(a(N), T0), memberchk(N, Ls) ), T), T \== [],   % a function that the units do not define, given a local's address and what a parameter reaches
    once(( nth0(J, Xs, X1), J \== I, ck_fe(X1, Ss, S1), ck_fx_deep(S1, Ss, S2), member(P, S2), ck_fx_param_src(P) )).
ck_fx_flow_of(G, v(J), o(I)) :- ck_lib_flow(G, J, I).
ck_fx_flow_of(G, S, T) :- ccl_nm_get('$ck_fl2', G, Fl), member(S-T, Fl).
ck_fx_flow_of(G, v(J), T) :- nb_getval('$ck_flows', Fl), member(flow(G, J, I), Fl), ( I = out(_) -> T = I ; T = o(I) ).
ck_fx_src(v(J), Xs, Ss, S) :- !, ccl_nth(J, Xs, X), ck_fe(X, Ss, S).
ck_fx_src(h(J), Xs, Ss, S) :- !, ccl_nth(J, Xs, X), ck_fe(X, Ss, S0), ck_fx_deep(S0, Ss, S).
ck_fx_src(m(J), Xs, Ss, S) :- ck_fx_src(h(J), Xs, Ss, S0), ck_fx_given(S0, S).
ck_fx_tgt(o(I), Xs, Ss, T) :- !, ccl_nth(I, Xs, X), ck_fe(X, Ss, T).
ck_fx_tgt(deep(I), Xs, Ss, T) :- !, ccl_nth(I, Xs, X), ck_fe(X, Ss, T0), ck_fx_deep(T0, Ss, T).
ck_fx_tgt(out(G), _, _, [g(G)]).
ck_fx_tgt(fresh(_), _, _, [a('$mem')]).
ck_fx_given(S0, S) :- findall(Y, ( member(Y0, S0), ( Y0 = h(J) -> Y = m(J) ; Y = Y0 ) ), Ys), sort(Ys, S).
%% a term's set, under the locals' sources
ck_fs_lib(G, A, S) :- ccl_lang(cpp), atom(G), nonvar(A), A = addr(_), ck_lib_member(G), \+ sub_atom(G, _, _, _, '.release.'), ck_lib_chain_root(A, 8, R), nb_getval('$ck_fx', Ss), memberchk(s(R, S0), Ss), once(( member(v(_), S0) ; member(r(_), S0) )), ck_fs(A, S).
ck_fe(k(S), _, S).
ck_fe(ld(X), Ss, S) :- ck_fe(X, Ss, S0), ck_fx_load(S0, Ss, S).
ck_fe(lw(X), Ss, S) :- ck_fe(ld(X), Ss, S0), findall(Y, ( member(Y0, S0), ( Y0 = g(_) -> Y = g('$data') ; Y = Y0 ) ), Ys), sort(Ys, S).
ck_fe(mv(X), Ss, S) :- ck_fe(X, Ss, S0), ck_fx_given(S0, S).
ck_fe(u(Xs), Ss, S) :- findall(Y, ( member(X, Xs), ck_fe(X, Ss, S1), member(Y, S1) ), Ys), sort(Ys, S).
ck_fe(cl(G, Xs), Ss, S) :- findall(Y, ( ck_fx_flow_of(G, S0, ret), ( ( S0 = v(_) ; S0 = h(_) ; S0 = m(_) ) -> ck_fx_src(S0, Xs, Ss, S1), member(Y, S1) ; Y = S0 ) ), Ys), sort(Ys, S).   % the program's function: what its returns give
ck_fe(xt(Xs), Ss, S) :- findall(Y, ( member(X, Xs), ck_fe(X, Ss, S1), ck_fx_deep(S1, Ss, S2), ( member(Y, S1) ; member(Y, S2) ) ), Ys), sort([res|Ys], S).
ck_fe(nm(Ns), Ss, S) :- ( member(N, Ns), ck_fx_deep([a(N)], Ss, S1), member(Y, S1), ck_fx_param_src(Y) -> S = [unknown] ; S = [res] ).
%% what is read at each address of a set, and all that is reached from it
ck_fx_load(S0, Ss, S) :- findall(X, ( member(Y, S0), ck_fx_load1(Y, Ss, X) ), Xs), sort(Xs, S).
ck_fx_load1(a(N), Ss, X) :- !, memberchk(s(N, S), Ss), member(X, S).
ck_fx_load1(v(J), _, h(J)) :- !.
ck_fx_load1(r(J), _, h(J)) :- !.
ck_fx_load1(X, _, X).
ck_fx_deep(S0, Ss, S) :- ck_fx_load(S0, Ss, S1), ck_fx_deep_(S1, S1, Ss, 6, S).
ck_fx_deep_(_, S, _, 0, S) :- !.
ck_fx_deep_(S0, Acc, Ss, K, S) :- ck_fx_load(S0, Ss, S1), append(Acc, S1, A1), sort(A1, A2), ( A2 == Acc -> S = Acc ; K1 is K - 1, ck_fx_deep_(S1, A2, Ss, K1, S) ).
ck_fx_param_src(X) :- X == unknown ; X = v(_) ; X = h(_) ; X = m(_) ; X = r(_).
%% ... what a local's address or new memory holds goes with it
ck_fx_whole(S0, Ss, S) :- ( ( memberchk(a(_), S0) ; member(r(_), S0) ) -> findall(a(N), member(a(N), S0), As), ck_fx_deep(As, Ss, S1), findall(h(J), member(r(J), S0), Rs), append([S0, S1, Rs], S2), sort(S2, S) ; S = S0 ).
%% THE STORES OF WHICH EVERY SOURCE AND EVERY TARGET IS KNOWN, ff2(F, Form, the parameters whose borrow it may store); and
%% WHERE A LOCAL'S ADDRESS GOES THROUGH A POINTER THAT THE WALK DOES NOT FOLLOW (1.6.214), tg(F, Form, Targets): `struct S *w = a->q; w->p =
%% &x', `get()->p = &x' over a function that returns static storage's address, `s.p->q = &x' over a record that holds a global's,
%% `int **slot = &h->p; if (c) slot = &h->q; *slot = &x' were taken, a dead local's address left in what the caller reads. A
%% target that a parameter reaches or that is static is `borrow_stored'; a local, `struct In *i = (struct In *)&s; i->q = &x', holds
%% the borrow, and goes out with it no more; new memory's holder holds it (ck_fl2_unknown/4). What another unit's function gives is not told.
%% And THE LOCALS WHOSE POINTERS MAY REACH AN OBJECT OF STATIC STORAGE, st(F, N, K): `struct R z = sr;' over `static struct R sr = { p, &sr };'
%% and `z.q = &sr': a call that stores into what z reaches stores there, where a local's address may not go (ck_fl2_static/6); g one
%% of a named object that holds pointers, r one that a call gave
ck_fx_answer(fx(F, _, Ss, Es, Gs), R) :- ck_fx_fix(Es, Ss, 12, Ss1), !,
    (   member(E, Es), ck_fx_edge(E, Ss1, Ts, S0, Form, Far), Form \== none,
        (   Far == far, memberchk(a(_), S0), R = tg(F, Form, Ts)
        ;   \+ ( member(T, Ts), \+ ck_fx_out(T, _), \+ ( T == a('$mem'), ( ck_fx_fresh(Es, Ss1) -> true ; ck_fx_linked(Es, Ss1) ) ) ), ck_fx_whole(S0, Ss1, S1), \+ memberchk(unknown, S1), findall(J, ( member(S, S1), ( S = v(J) ; S = h(J) ; S = m(J) ) ), Js0), sort(Js0, Js), Js \== [], R = ff2(F, Form, Js) )
    ;   memberchk(s('$mem', [_|_]), Ss1), \+ ( member(E, Es), ck_fx_edge(E, Ss1, Ts, S0, _, _), memberchk(a('$mem'), S0), member(T, Ts), T \= a(_) ), R = in(F)
    ;   once(( member(G, Gs), ccl_nm_get('$ck_fl2', G, Fl), member(_-T, Fl), ( T = deep(_) ; T = o(_) ) )), member(s(N, S), Ss1), member(X, S), ( X == res -> K = r ; X = g(V), atom(V), catch(ccl_declared(V, VT), _, fail), VT \= fn(_, _, _), ck_fx_carries(VT), K = g ), R = st(F, N, K) ).
ck_fl2_unknown(P, Form, St0, St) :- ck_short_lived(P), nb_current('$ck_fl2_tg', [_|_]), nb_current('$ck_fn', F), nb_getval('$ck_fl2_tg', Tgs), member(tg(F0, Form0, Ts), Tgs), F0 == F, Form0 == Form, !,
    (   member(T, Ts), ( T = v(_) ; T = h(_) ; T = m(_) ; T = r(_) ; T = g(_) ) -> ck_fail(borrow_stored, P, Form)
    ;   findall(id(N), ( member(a(N), Ts), N \== '$mem', N \== P, ck_is_local(N) ), Os0),
        ( memberchk(a('$mem'), Ts), Form = assign(_, L, _), ck_mh_owner(L, St0, B), B \== P -> ck_mh_slot(L, St0, B, O), Os = [O|Os0] ; Os = Os0 ), ck_fl2_hold(Os, P, St0, St) ).
ck_fl2_unknown(_, _, St, St).
ck_fl2_hold([], _, St, St).
ck_fl2_hold([mem(R, K)|Os], P, St0, St) :- !, nb_setval('$ck_fl2_held', yes), ( ck_state(St0, K, _) -> ck_set(St0, K, borrow(P), St1) ; ck_declare_under(St0, R, K, borrow(P), St1) ), ck_fl2_hold(Os, P, St1, St).   % the member of the block, by its path
ck_fl2_hold([blk(B)|Os], P, St0, St) :- !, ck_mh_hold(B, P, St0, St1), ck_fl2_hold(Os, P, St1, St).   % ... under no member's name, `v[i] = w'
ck_fl2_hold([O|Os], P, St0, St) :- ck_hold_place(O, P, join, St0, St1), ck_fl2_hold(Os, P, St1, St).
%% ... and such a member given what is no local's borrow holds none
ck_mem_unhold(assign('=', L, _), St0, St) :- nb_getval('$ck_fl2_held', yes), ck_mh_place_key(L, St0, K), ( ck_state(St0, K, S) -> ( S = borrow(_) ; S = dangling(_) ), ck_set(St0, K, none, St) ; ck_mh_owner(L, St0, B), atom_concat(B, '->$held', HK), ck_state(St0, HK, _), ck_key_root(K, R), ck_declare_under(St0, R, K, none, St) ), !.
ck_mem_unhold(_, St, St).
ck_mem_given(assign('=', L, _), P, St0, St) :- nb_getval('$ck_fl2_held', yes), ck_mh_place_key(L, St0, K), ck_state(St0, K, S), ( S = borrow(_) ; S = dangling(_) ), !, ck_set(St0, K, borrow(P), St).   % ... and one given a parameter's borrow that a flow carries, that borrow
ck_mem_given(_, _, St, St).
ck_mh_value_of(id(T), St, B) :- !, atom(T), nb_getval('$ck_body0', Bd), findall(W, ( ck_ptr_write(Bd, T, W0), ck_strip_casts(W0, W) ), Ws), Ws \== [], \+ ( member(W, Ws), \+ ck_null(W), \+ ( nonvar(W), W \= id(_), ck_mh_value_of(W, St, B) ) ).   % a local that has such a value alone, a swap's
ck_mh_value_of(R, St, B) :- memberchk(R, [index(_, _), member(_, _), arrow(_, _), deref(_)]), ck_mh_plain(R), ck_mh_owner(R, St, B).
%% ... the place's old borrows let go first, a record's each; what the block itself held, `v[0] = v[1];', is no borrow of it
ck_mh_put(L, B, P, StR, St0, St) :- ( ck_mh_place_key(L, StR, K) -> ( ck_mh_told(L, K, St0, _) -> ck_mh_record_keys(L, K, St0, Ks0), ( ck_state(St0, K, _) -> Ks = [K|Ks0] ; Ks = Ks0 ), ck_set_all(St0, Ks, none, St1) ; St1 = St0 ) ; St1 = St0 ),
    ( P == B -> St = St1 ; ck_mh_pointer(L) -> ck_mh_slot(L, StR, B, O), ck_fl2_hold([O], P, St1, St) ; ck_mh_hold(B, P, St1, St) ).
%% ... and a local record given one whose member is dead holds it dead, `struct sub t = s[1];'
ck_mh_copy(N, R, StR, St0, St) :- ( nb_getval('$ck_fl2_held', yes), atom(N), nonvar(R), memberchk(R, [index(_, _), arrow(_, _), member(_, _), deref(_)]), ck_mh_plain(R), \+ ck_mh_pointer(R), ck_mh_place_key(R, StR, K), ck_mh_told(R, K, StR, Ss), member(S, Ss), S = dangling(_)
    -> atom_concat(N, '.$held', HK), ck_put_key(N, HK, S, St0, St), ck_note_holder(N) ; St = St0 ).
ck_mh_pointer(L) :- catch(ccl_type_of(L, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, ptr(_, _)), _, fail).
ck_mh_slot(L, St, B, O) :- ( ck_mh_pointer(L), ck_mh_place_key(L, St, K), ck_key_root(K, R), ck_is_local(R) -> O = mem(R, K) ; O = blk(B) ).
%% A CALL HANDS ON WHAT THE FUNCTION STORES (1.6.214): the borrows of each source, read before the call, go to each target's object -- the
%% one that the argument names and those that its pointers reach (ck_fl2_names/4) --, a borrow of this function's local to no object
%% that outlives it
ck_fl2_store(F, Args, St0, St) :- nb_current('$ck_fl2_any', yes), atom(F), ccl_nm_get('$ck_fl2', F, Fl), findall(T-S, ( member(S-T, Fl), T \== ret, T \= fresh(_), S \== unknown, S \== res ), TSs), TSs \== [], catch(ccl_declared(F, fn(_, Ps, _)), _, fail), !,
    findall(T-Bs, ( member(T-S, TSs), ck_fl2_borrows(S, Args, Ps, St0, Bs), Bs \== [] ), TBs), ck_fl2_put(TBs, F, Args, Ps, St0, St0, St).
ck_fl2_store(_, _, St, St).
ck_fl2_fresh_args(F, JMs) :- nb_current('$ck_fl2_any', yes), atom(F), ccl_nm_get('$ck_fl2', F, Fl), findall(J-M, member(v(J)-fresh(M), Fl), JMs), JMs \== [].
%% the result's own members hold what the call was handed, each under its name
ck_fl2_result(N, R, StA, St0, St) :- nonvar(R), ck_strip_casts(R, call(id(F), Args)), ck_fl2_fresh_args(F, JMs), ck_state(St0, N, loose), catch(ccl_declared(F, fn(_, Ps, _)), _, fail), !,
    findall(K-P, ( member(J-M, JMs), M \== any, ck_fl2_borrows(v(J), Args, Ps, StA, Bs), member(P, Bs), atomic_list_concat([N, '->', M], K) ), KPs), ck_fl2_result_(KPs, N, St0, St).
ck_fl2_result(_, _, _, St, St).
ck_fl2_result_([], _, St, St).
ck_fl2_result_([K-P|KPs], N, St0, St) :- nb_setval('$ck_fl2_held', yes), ( ck_state(St0, K, _) -> ck_set(St0, K, borrow(P), St1) ; ck_declare_under(St0, N, K, borrow(P), St1) ), ck_fl2_result_(KPs, N, St1, St).
ck_fl2_borrows(v(J), Args, Ps, St, Bs) :- ccl_nth(J, Args, A), ck_param_type(Ps, J, PT), ( ck_flow_borrow(A, PT, St, P), P \= static(_) -> Bs = [P] ; Bs = [] ).
ck_fl2_borrows(m(J), Args, Ps, St, Bs) :- !, ( ck_fl2_names(J, Args, Ps, St, R, Ns), Ns \== [R] -> Bs = Ns ; Bs = [] ).
ck_fl2_borrows(h(J), Args, Ps, St, Bs) :- ( ck_fl2_names(J, Args, Ps, St, _, Ns) -> Bs = Ns ; Bs = [] ).
%% WHAT NEW MEMORY HOLDS GOES WHERE THE MEMORY GOES, AND IS READ WHERE A CALL READS IT (1.6.214; C17 6.2.4/2, 6.5.16.1): `own struct sub *s = malloc(...); { char w[4]; s->ud = w; } show(s);' read
%% w after its block with no word, and so did each road that the memory takes with a borrow under it, `s->ud': `t->next = move(s);', `t = move(s);', `a[0] = move(s);', a store of it into the
%% caller's object, `b->subs = move(s);' -- the borrow left with the function --, a call that gives it, `s = mk(w);', and one that links it, `link(&b, move(s));'. The keys under the memory go
%% with a move to its new name (ck_mh_carry/7), `borrow_stored' where the new holder outlives the local; and a call that is handed memory whose member dangles is refused
%% where the function, or one that it calls, reads a member of the name (ck_rd_reads/2): `sfree(move(s))', which reads `next' alone, is taken after the block, as C has it
ck_mh_args(Args, Callee, St) :- ( ( nb_getval('$ck_fl2_held', yes) ; nb_current('$ck_holders', [_|_]) ) -> ck_mh_args_(Args, [Callee|Args], St) ; true ).   % ... or a function that the call names, `qsort(s, n, sizeof *s, cmp)'
ck_mh_args_([], _, _).
ck_mh_args_([A|As], Cs, St) :- ( ck_mh_dead(A, St, K, HK, M, P), ck_mh_reads(Cs, M), \+ ( atom_concat(K, '->[', E), sub_atom(HK, 0, _, _, E), Cs = [id(F)|_], ccl_nm_get('$ck_rd', F, _), \+ ( ck_rd_in(Cs, X), memberchk(X, [any, el, step]) ) ) -> ck_held_name(HK, N), ck_fail_dangling(N, P) ; true ), ck_mh_args_(As, Cs, St).   % `say(&s[0])' over a function that steps no pointer reads no other element
ck_mh_reads(Cs, M) :- ck_rd_in(Cs, X), ( X == any -> true ; M == '$held' -> ( X == el -> true ; X = m(M1), ck_rd_pointer(M1) ) ; sub_atom(M, 0, 1, _, '[') -> X == el ; X == m(M) ), !.
ck_mh_dead(A0, St, K, HK, M, P) :- ck_mh_place(A0, K0), ( K = K0, How = same ; ck_state(St, K0, borrow(K)), atom(K), ck_mh_second(K0, K, How) ),
    ( How \== inner, ck_under_states(St, K, Ps), member(HK-dangling(P), Ps), ck_mh_member(HK, M) ; ck_mh_block(St, K), ck_mh_held(K, St, HK, dangling(P)), M = '$held' ).
ck_mh_block(St, K) :- ck_state(St, K, S), memberchk(S, [live, loose, array]).
ck_mh_place(A0, K) :- ck_strip_casts(A0, A1), ck_strip_move(A1, A2), ck_strip_casts(A2, A), ( A = addr(B) -> ( B = index(_, I), I \== int(0), ck_mh_key(B, K) -> true ; ck_mh_path(B, K) ) ; \+ ( A = index(_, _), catch(ccl_type_of(A, T), _, fail), \+ ck_own_type(T) ), ck_mh_path(A, K) ).   % an argument's place, by itself or by its address, an element's own where its index is a constant; a plain element is its value, which is read (ck_mh_read/2)
ck_mh_path(E, K) :- nonvar(E), ( ck_path(E, K0) -> K = K0, atom(K) ; ( E = index(A, _) ; E = member(A, _) ; E = arrow(A, _) ; E = deref(A) ; E = cast(_, A) ; E = bin('+', A, _) ; E = bin('-', A, _) ; E = postinc(A) ; E = preinc(A) ; E = postdec(A) ; E = predec(A) ) -> ck_mh_path(A, K) ).   % ... an element's, its array's
%% THE KEY OF A PLACE IN NEW MEMORY (1.6.214; C17 6.5.2.1/2): `s->ud', `s->[1].ud' for `s[1].ud', `v->[0]' for `v[0]' and `*v', `s->v.[2]' for `s->v[2]', a constant index alone; a second name of the block is the block's, `*q'
%% over `q = &s->ud' is no key and is held under the block's one, `s->$held' (ck_mh_owner/3)
ck_mh_place_key(E, St, K) :- ck_mh_key(E, K0), ck_key_root(K0, R), ( ck_state(St, R, borrow(S)), atom(S), ck_mh_block(St, S) -> ck_mh_second(R, S, same), atom_concat(R, Sfx, K0), atom_concat(S, Sfx, K) ; K = K0 ).
%% a second name of a block, by what its function gives it: the block's own pointer alone, `same'; places in it alone, `inner'; or one that walks, `any'
ck_mh_second(Q, S, How) :- nb_getval('$ck_body0', B), findall(W, ( ck_ptr_write(B, Q, W0), ck_strip_casts(W0, W), \+ ck_null(W) ), Ws),
    ( \+ ( member(W, Ws), \+ ck_path(W, S) ) -> How = same ; \+ ( member(W, Ws), \+ ( W = addr(_) ; W = bin(_, _, _) ) ) -> How = inner ; How = any ).
ck_mh_key(E, K) :- nonvar(E), ( E = arrow(_, _) ; E = member(_, _) ), ck_path(E, K), !, atom(K), sub_atom(K, _, _, _, '->').
ck_mh_key(member(E, F), K) :- ( ck_mh_first(E, A) -> ck_mh_key(arrow(A, F), K) ; ck_mh_key(E, K0), atomic_list_concat([K0, '.', F], K) ).
ck_mh_key(deref(A0), K) :- ck_strip_casts(A0, A), ( A = bin('+', B, I) -> true ; B = A, I = int(0) ), ck_mh_key(index(B, I), K).
ck_mh_key(index(A, I), K) :- ck_int_const(I, V), integer(V), V >= 0, ( ck_path(A, KA) -> atom(KA) ; ck_mh_key(A, KA) ), catch(ccl_type_of(A, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, T1), _, fail),
    ( T1 = ptr(_, _) -> atomic_list_concat([KA, '->[', V, ']'], K) ; T1 = arr(_, _), sub_atom(KA, _, _, _, '->'), atomic_list_concat([KA, '.[', V, ']'], K) ).
ck_mh_first(index(A, I), A) :- I == int(0), catch(ccl_type_of(A, T), _, fail), catch(ccl_resolve_type(T, ptr(_, _)), _, fail).
%% the block that a place is in
ck_mh_owner(L, St, B) :- ck_mh_ptr(L, E), ck_mh_path(E, P0), ( ck_state(St, P0, borrow(P1)), atom(P1) -> B = P1 ; B = P0 ), ck_state(St, B, S), memberchk(S, [live, loose]), !.
%% ... and the pointer that it goes through
ck_mh_ptr(L, _) :- var(L), !, fail.
ck_mh_ptr(arrow(E, _), E).
ck_mh_ptr(deref(E), E).
ck_mh_ptr(member(E, _), P) :- ck_mh_ptr(E, P).
ck_mh_ptr(index(A, _), P) :- ( catch(ccl_type_of(A, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, arr(_, _)), _, fail) -> ck_mh_ptr(A, P) ; P = A ).
%% what the value at a place in new memory borrows, where a key told it: a record's by the keys under it; one by a computed index what each element holds
ck_mh_value(E, St, Ps) :- nonvar(E), memberchk(E, [index(_, _), member(_, _), arrow(_, _), deref(_)]), ck_mh_plain(E), ck_mh_owner(E, St, B),
    ( ck_mh_place_key(E, St, K) -> ( ck_mh_told(E, K, St, Ss) -> true ; atom_concat(K, '.', K1), findall(S, ck_mh_held(K1, St, _, S), Ss), Ss \== [] ) ; ck_under_states(St, B, Us), findall(S, ( member(_-S, Us), ( S = borrow(_) ; S = dangling(_) ) ), Ss), Ss \== [] ),
    findall(P, ( member(S, Ss), ( S = borrow(P) ; S = dangling(P) ), atom(P) ), Ps).
ck_mh_told(_, K, St, [S]) :- ck_state(St, K, S), !.
ck_mh_told(E, K, St, Ss) :- ck_mh_record_keys(E, K, St, Ks), Ks \== [], findall(S, ( member(K1, Ks), ck_state(St, K1, S) ), Ss).
%% ... the keys of a record in the block, `s->[1].ud' of `s[1]' and `s->ud' of `s[0]'
ck_mh_record_keys(E, K, St, Ks) :- ( ck_mh_first(E, A) -> ck_mh_path(A, B), atom_concat(B, '->', Pre) ; E = deref(A), ck_mh_path(A, B) -> atom_concat(B, '->', Pre) ; atom_concat(K, '.', Pre) ),
    St = st(Frs), findall(K1, ( member(fr(Os, _), Frs), member(K1-S, Os), atom(K1), atom_concat(Pre, Sfx, K1), \+ sub_atom(Sfx, 0, 1, _, '['), ( Sfx == '$held' -> true ; \+ sub_atom(Sfx, 0, 1, _, '$') ), \+ ck_owner_state(S) ), Ks0), sort(Ks0, Ks).
ck_mh_plain(E) :- catch(ccl_type_of(E, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, T1), _, fail), T1 \= arr(_, _), ( T1 = ptr(_, _) -> \+ ck_own_type(T) ; T1 = base(_, Ss), T2 = base([], Ss), ck_fx_carries(T2), \+ ck_owner_in_type(T2) ).   % a pointer that nothing owns, or a record of such; `own struct sub *s' puts own with the record that `s[1]' is
%% a value read out of new memory: a dead one of its own key, or the block's one where nothing told the place's
ck_mh_read(E, St) :- ( ( nb_getval('$ck_fl2_held', yes) ; nb_current('$ck_holders', [_|_]) ), ck_mh_plain(E),
        ( ck_mh_place_key(E, St, K), ck_state(St, K, SK) -> SK = dangling(P), HK = K ; ck_mh_ptr(E, E1), ck_mh_path(E1, Q), ck_state(St, Q, borrow(S)), atom(S), ck_mh_second(Q, S, any), ck_under_states(St, S, Ps), member(HK-dangling(P), Ps), ck_mh_member(HK, M), sub_atom(M, 0, 1, _, '[') ; ck_mh_ptr(E, E1), ck_mh_path(E1, Q), ( ck_state(St, Q, borrow(S)), atom(S) -> true ; S = Q ), ck_mh_block(St, S), atom_concat(S, '.', S1), ck_mh_held(S1, St, HK, dangling(P)) )
    ->  ck_held_name(HK, N), ck_fail_dangling(N, P) ; true ).
%% the member at a key's end, one of memory that a pointer names; `$held', what a function's store left under no member's name, `set(s, w)' over `s->ud = u' (ck_mh_hold/4)
ck_mh_member(HK, M) :- sub_atom(HK, _, _, _, '->'), !, findall(B, ( sub_atom(HK, B, 1, _, '.') ; sub_atom(HK, B0, 2, _, '->'), B is B0 + 1 ), Bs), max_list(Bs, B1), B2 is B1 + 1, sub_atom(HK, B2, _, 0, M).
%% ... and what the holders of the block hold so, `b.$held' for `b.subs' and `s->$held' for `s->next'
ck_mh_held(K, St, HK, S) :- ck_mh_base(K, B), member(E, ['.$held', '->$held']), atom_concat(B, E, HK), ck_state(St, HK, S), ( S = borrow(_) ; S = dangling(_) ), \+ ck_held_void(HK, St).
ck_mh_base(K, B) :- member(Sep, ['.', '->']), sub_atom(K, N, _, _, Sep), sub_atom(K, 0, N, _, B).
ck_mh_hold(B, P, St, St) :- P == B, !.   % what a block gives itself, `push(vv[0], 9)' over a vector of vectors, is no borrow of its own that ends with a call (found by ccllib's owners.c)
ck_mh_hold(B, P, St0, St) :- nb_setval('$ck_fl2_held', yes), atom_concat(B, '->$held', K), ( ck_state(St0, K, S0) -> ( S0 == dangling(P) -> S = borrow(P) ; ck_lib_more(S0, P, S) ), ck_set(St0, K, S, St) ; ck_key_root(B, R), ck_declare_under(St0, R, K, borrow(P), St) ).
%% a record whose every pointer is an own one, each null or given away, holds nothing: `clear(&b)' over a list of dead registrations
ck_held_void(HK, St) :- atom_concat(B, '->$held', HK), !, ck_state(St, B, S), memberchk(S, [null, moved]).   % a pointer that holds no block
ck_held_void(HK, St) :- atom_concat(R, '.$held', HK), ck_local_type(R, T), catch(ccl_resolve_type(T, base(_, [struct(_, _)])), _, fail), ccl_members_of(T, Ms), \+ ( member(member(MT, _, _), Ms), \+ ck_own_type(MT), ck_carries_type(MT) ),
    ck_own_under(St, R, Fs), Fs \== [], \+ ( member(F, Fs), ck_state(St, F, FS), \+ memberchk(FS, [null, moved]) ).
%% ... from the next statement on, whatever its fields hold then
ck_held_sweep(St0, St) :- ( nb_getval('$ck_fl2_held', H), ( nb_current('$ck_holders', Hs) -> true ; Hs = [] ), ( H == yes ; Hs \== [] ), St0 = st(Frs) ->
        findall(HK, ( ( member(R, Hs), atom_concat(R, '.$held', HK) ; H == yes, member(fr(Os, _), Frs), member(HK-_, Os), atom(HK), sub_atom(HK, _, _, 0, '->$held') ), ck_state(St0, HK, S), S \== none, ck_held_void(HK, St0) ), HKs), ( HKs == [] -> St = St0 ; ck_set_all(St0, HKs, none, St) )
    ; St = St0 ).
%% ... a member read through the block's own name or a second one, `struct sub *q = s; q->ud'
ck_mh_alias_read(E, F, St) :- (   ( nb_getval('$ck_fl2_held', yes) ; nb_current('$ck_holders', [_|_]) ), ( E = id(Q), ck_state(St, Q, borrow(S)), atom(S) -> ck_mh_second(Q, S, How) ; ck_mh_path(E, S), How = same ), atomic_list_concat([S, '->', F], K),
        ( How == same, ck_state(St, K, SK) -> SK = dangling(P), HK = K ; How == any, ck_under_states(St, S, Ps), member(HK-dangling(P), Ps), ck_mh_member(HK, F) ; ck_rd_pointer(F), atom_concat(K, '.', K1), ck_mh_held(K1, St, HK, dangling(P)) )
    ->  ck_held_name(HK, N), ck_fail_dangling(N, P) ; true ).
%% the borrows under a value that an owner takes: Src's of the memory P, what P's holders hold, and those that a call's new memory holds
ck_mh_carry(Src, P, Key, Form, StR, St0, St) :- findall(SK-S, ( member(SK-S, Src), ( S = borrow(X) ; S = dangling(X) ), atom(X), \+ ck_under_root(X, P, P, _) ), Cs0),
    ( ( nb_getval('$ck_fl2_held', yes) ; nb_current('$ck_holders', [_|_]) ) -> findall(SK-S, ( ck_mh_held(P, StR, _, S), arg(1, S, X), atom(X), atom_concat(P, '->$held', SK) ), Cs1), append(Cs0, Cs1, Cs) ; Cs = Cs0 ),
    ( Cs == [] -> St = St0 ; nb_setval('$ck_fl2_held', yes), ck_mh_dest(Key, Form, StR, D), ck_mh_carry_(Cs, P, Key, D, Form, St0, St) ).
ck_mh_dest(none, Form, St, D) :- !, ( Form = assign(_, L, _) -> ck_where(L, St, D) ; D = unknown ).
ck_mh_dest(Key, _, _, D) :- ck_key_root(Key, R), ( ck_is_local(R), \+ ( ck_is_param(R), \+ ck_param_storage(R), \+ ( ck_local_type(R, T), ck_own_type(T) ) ) -> D = key(R) ; D = out ).
ck_mh_carry_([], _, _, _, _, St, St).
ck_mh_carry_([SK-S|Cs], P, Key, D, Form, St0, St) :-
    (   D == out -> ( ( S = dangling(X) ; S = borrow(X), ck_short_lived(X) ) -> ck_fail(borrow_stored, X, Form) ; St1 = St0 )
    ;   D = key(R) -> atom_concat(P, Sfx, SK), atom_concat(Key, Sfx, TK), ( ck_state(St0, TK, S0) -> ( S = borrow(X), sub_atom(TK, _, _, 0, '$held') -> ck_lib_more(S0, X, S1) ; S1 = S ), ck_set(St0, TK, S1, St1) ; ck_declare_under(St0, R, TK, S, St1) )
    ;   D = local(E1), ck_held_key(E1, K, _), ck_root(E1, R, _) -> ( S = borrow(X) -> ck_hold_place(E1, X, join, St0, St1) ; ck_put_key(R, K, S, St0, St1), ck_note_holder(R) )
    ;   Form = assign(_, L, _), ck_mh_path(L, LK), ck_mh_base(LK, B), ck_mh_block(St0, B), arg(1, S, X) -> ck_mh_hold(B, X, St0, St2), ( S = dangling(_) -> atom_concat(B, '->$held', K), ck_set(St2, K, S, St1) ; St1 = St2 )   % an element of an array in a block
    ;   St1 = St0 ),
    ck_mh_carry_(Cs, P, Key, D, Form, St1, St).
ck_mh_moved(SK, S, TK, P, Key, Form, St0, St) :- ( ck_mh_member(TK, _) -> ck_mh_carry([SK-S], P, Key, Form, St0, St0, St) ; ( S = borrow(_) ; S = dangling(_) ), ck_key_root(Key, R), ck_is_local(R) -> ck_put_key(R, TK, S, St0, St), ck_note_holder(R) ; St = St0 ).   % `struct bus c = b;' over `b.subs->ud', and `struct sub t = *s;', whose member it is
ck_mh_made(R, St, Cs) :- ( ck_strip_casts(R, call(id(F), Args)), ck_fl2_fresh_args(F, JMs), catch(ccl_declared(F, fn(_, Ps, _)), _, fail) -> findall(SK-borrow(P), ( member(J-M, JMs), M \== any, ck_fl2_borrows(v(J), Args, Ps, St, Bs), member(P, Bs), atom_concat('$mk->', M, SK) ), Cs) ; ck_mh_through(R, St, Cs) -> true ; Cs = [] ).
ck_mh_through(R, St, Cs) :- nb_getval('$ck_fl2_held', yes), ck_strip_casts(R, call(id(F), Args)), atom(F), ccl_nm_get('$ck_fl2', F, Fl),
    findall(SK-S, ( member(m(J)-ret, Fl), ccl_nth(J, Args, A), A = move(E), ck_path(E, K), ck_under_states(St, K, Ps), member(HK-S, Ps), ck_mh_member(HK, _), atom_concat(K, Sfx, HK), atom_concat('$mk', Sfx, SK) ), Cs), Cs \== [].   % `t = tail(move(s))': what its block held, the result's may hold
%% the names of the members that each function reads, m(M), and of what it names and calls, g(G) and c(G); any where it calls through a value
ck_rd_table(Fns) :- forall(member(f(F, _, B, _), Fns), ( findall(X, ck_rd_item(B, X), Xs0), sort(Xs0, Xs), ccl_nm_put('$ck_rd', F, Xs) )).
ck_rd_item(T, X) :- compound(T),
    (   T = assign('=', L, R), nonvar(L), ( L = arrow(E, F) ; L = member(E, F) ), atom(F) -> ( ck_rd_item(E, X) ; ck_rd_item(R, X) )   % a member written is not read
    ;   ( T = member(E, F), nonvar(E), E = index(A, I) ; T = addr(E), nonvar(E), E = index(A, I), F = none ) -> ( X = step ; F \== none, X = m(F) ; ck_rd_item(A, X) ; ck_rd_item(I, X) )   % a member of an element, an element's address: no element read
    ;   ( T = arrow(_, F) ; T = member(_, F) ), atom(F), X = m(F)
    ;   ( T = index(A, I) ; T = deref(A), I = int(0) ) -> ( X = el ; ck_rd_item(A, X) ; ck_rd_item(I, X) )
    ;   T = id(G) -> atom(G), X = g(G)
    ;   ( T = postinc(_) ; T = preinc(_) ; T = assign('+=', _, _) ; T = bin('+', _, _) ), X = step
    ;   T = call(C, _), ( nonvar(C), C = id(G), atom(G) -> X = c(G) ; X = any )
    ;   T =.. [_|As], member(A, As), nonvar(A), ck_rd_item(A, X) ).
%% ... and a record of the program's that holds a borrow under no member's name, `b.$held' of `on(&b, w)', handed to a function that reads no member which could give it: `bus_free(&b)', which reads
%% the own pointers `subs' and `next' alone, after w's block
ck_rd_spared(F, Args, St, V) :- nb_getval('$ck_unread', none), nb_current('$ck_holders', [_|_]), atom(F), ccl_nm_get('$ck_rd', F, _), member(A, Args), ck_mh_place(A, K), ck_key_root(K, V), ck_holder(V),
    ck_under_states(St, V, Ps), member(_-dangling(_), Ps), !, \+ ( ck_rd_of(id(F), X1), ( memberchk(X1, [any, el]) -> true ; X1 = m(M), ck_rd_pointer(M) ) ).
ck_rd_pointer(M) :- ccl_tab_list('$ccl_tags', Ts), member(_-Ms, Ts), is_list(Ms), member(member(T, M0, _), Ms), M0 == M, \+ ck_own_type(T), ck_carries_type(T), !.
ck_rd_in([C|As], X) :- ck_rd_of(C, X) ; member(A, As), ck_strip_casts(A, B), B = id(G), atom(G), ccl_nm_get('$ck_rd', G, _), ck_rd_of(B, X).
%% what a function, or one that it calls or names, reads: m(M), and any where it calls through a value or another unit's
ck_rd_of(id(F), X) :- atom(F), !, ck_rd_of_([F], [], X).
ck_rd_of(_, any).
ck_rd_of_([F|Fs], Seen, X) :- memberchk(F, Seen), !, ck_rd_of_(Fs, Seen, X).
ck_rd_of_([F|Fs], Seen, X) :- ( ccl_nm_get('$ck_rd', F, Xs) -> ( member(X, Xs), ( memberchk(X, [any, el, step]) ; X = m(_) ) ; findall(G, ( member(c(G), Xs) ; member(g(G), Xs), ccl_nm_get('$ck_rd', G, _) ), Gs), append(Gs, Fs, Fs1), ck_rd_of_(Fs1, [F|Seen], X) )
    ; ( nb_getval('$ck_rd_lib', Ls), memberchk(F, Ls) ; ck_c_library_name(F) ) -> ck_rd_of_(Fs, [F|Seen], X) ; X = any ).
%% the object that an argument gives, by its name, and the names of what its pointers reach
ck_fl2_names(I, Args, Ps, St, R, Ns) :- ccl_nth(I, Args, A0), ck_strip_move(A0, A), ck_param_type(Ps, I, PT), ck_fl2_root(A, PT, St, R), atom(R), ( ck_is_local(R), \+ ( ck_is_param(R), \+ ck_param_storage(R) ) -> ck_fl2_reach([R], [R], St, Ns) ; Ns = [R] ).
ck_fl2_root(A, PT, St, R) :- catch(ccl_resolve_type(PT, T1), _, fail),
    ( ( T1 = ptr(_, _) ; T1 = arr(_, _) ) -> ck_borrows_from(A, St, R) ; ( T1 = ref(_, _) ; T1 = rref(_, _) ), A \= addr(_) -> ( ck_borrows_from(addr(A), St, R) -> true ; ck_path_root(A, R), atom(R), ck_is_local(R), \+ ck_is_ref(R) ) ; ck_path_root(A, R) ).   % ... a local bound to a reference, whose address nothing took
ck_fl2_reach([], _, _, []).
ck_fl2_reach([R|Rs], Seen, St, Ns) :-
    findall(P, ( ck_local_type(R, RT), \+ catch(ccl_resolve_type(RT, arr(_, _)), _, fail), ck_state(St, R, S), ck_fl2_held(R, S, P, St) ; ck_under_states(St, R, KSs), member(K-S, KSs), ck_fl2_held(K, S, P, St) ), Ps0), sort(Ps0, Ps),
    findall(P, ( member(P, Ps), \+ memberchk(P, Seen) ), New), append(Seen, New, Seen1),
    findall(P, ( member(P, New), ck_is_local(P), \+ ( ck_is_param(P), \+ ck_param_storage(P) ) ), Next), append(Rs, Next, Rs1), ck_fl2_reach(Rs1, Seen1, St, Ns0), append(Ps, Ns0, Ns1), sort(Ns1, Ns).
ck_fl2_held(_, S, P, _) :- ( S = borrow(P) ; S = slot(P) ; S = mixed(P) ), atom(P).
ck_fl2_held(K, dangling(P), _, St) :- ck_key_root(K, R), \+ nb_getval('$ck_unread', R), \+ ck_held_void(K, St), ck_held_name(K, N), ck_fail_dangling(N, P).
ck_fl2_put([], _, _, _, _, St, St).
ck_fl2_put([T-Bs|TBs], F, Args, Ps, St0, St1, St) :- ck_fl2_static(T, Bs, F, Args, Ps, St0), ck_fl2_objs(T, Args, Ps, St0, Objs), ck_fl2_put_all(Objs, Bs, call(id(F), Args), St1, St2), ck_fl2_put(TBs, F, Args, Ps, St0, St2, St).
%% ... none of a local where the target may be static storage, or, for a flow that the older scan has not, what a call gave
ck_fl2_static(T, Bs, F, Args, Ps, St) :- nb_current('$ck_fl2_st', [_|_]), member(P, Bs), ck_short_lived(P), nb_current('$ck_fn', Fn), nb_getval('$ck_fl2_st', Sts),
    (   T = deep(I), ck_fl2_names(I, Args, Ps, St, R, Ns) -> Rs = [R|Ns] ; T = o(I), ccl_nth(I, Args, A), nonvar(A), A = id(V) -> Rs = [V] ; fail ),
    member(st(Fn, N, K), Sts), memberchk(N, Rs), ( K == g -> true ; \+ ( nb_getval('$ck_flows', Fl1), member(flow(F, _, I), Fl1) ) ), !, ck_fail(borrow_stored, P, call(id(F), Args)).
ck_fl2_static(_, _, _, _, _, _).
ck_fl2_objs(out(G), _, _, _, [out(G)]).
ck_fl2_objs(o(I), Args, Ps, St, Objs) :- ( ccl_nth(I, Args, A), ck_param_type(Ps, I, PT), ck_fl2_obj(A, PT, St, O) -> Objs = [O] ; Objs = [] ).
ck_fl2_objs(deep(I), Args, Ps, St, Objs) :- ck_fl2_objs(o(I), Args, Ps, St, Os), ( ck_fl2_names(I, Args, Ps, St, _, Ns) -> findall(D, ( member(N, Ns), ck_fl2_deep_obj(N, St, D) ), Ds) ; Ds = [] ), append(Os, Ds, Objs).
%% ... a pointer that owns or holds new memory stands for its block, which a store of a pointer reaches only where its type holds one: `push(v, s); push(v, "lit"); free(s);' over a
%% `vector<const char *>' and s = strdup("heap") took s's block for the place of the second push
ck_fl2_deep_obj(N, St, D) :- ck_state(St, N, S), ( S == loose ; ck_owner_state(S) ), ck_local_type(N, T), catch(ccl_resolve_type(T, ptr(_, PT)), _, fail), !, ck_fx_carries(PT), D = deref(id(N)).
ck_fl2_deep_obj(N, _, id(N)) :- ( ck_local_type(N, NT) -> ck_fx_carries(NT) ; true ).
%% ... as a place that ck_where/3 follows, or by the name of the local that it is in
ck_fl2_obj(A, PT, St, O) :- ( ck_flow_holder(A, PT, O0), ck_where(O0, St, W), W \== unknown -> O = O0 ; ck_fl2_root(A, PT, St, R), atom(R), ( ck_is_param(R), \+ ck_param_storage(R) -> O = out(R) ; O = id(R) ) ).
ck_fl2_put_all([], _, _, St, St).
ck_fl2_put_all([O|Os], Bs, Form, St0, St) :- ck_fl2_put_each(Bs, O, Form, St0, St1), ck_fl2_put_all(Os, Bs, Form, St1, St).
ck_fl2_put_each([], _, _, St, St).
ck_fl2_put_each([P|Ps], O, Form, St0, St) :-
    (   O = out(_) -> ( ck_short_lived(P) -> ck_fail(borrow_stored, P, Form) ; St1 = St0 )
    ;   O = id(R), atom(R), ck_mh_block(St0, R), ck_mh_dest(R, none, St0, key(_)) -> ck_mh_hold(R, P, St0, St1)   % a pointer to new memory stands for its block: `set(s, w)' took s's own state (1.6.214)
    ;   ck_where(O, St0, out) -> ( ck_short_lived(P) -> ck_fail(borrow_stored, P, Form) ; St1 = St0 )
    ;   O = id(R), atom(P), P \== R, ck_key_root(P, R) -> St1 = St0   % an object holds no borrow of its own field: its tied member does, `b->e = b->d + k' (ck_complete_ties/2)
    ;   ck_lib_store_into(O, P, join, Form, St0, St1) ),
    ck_fl2_put_each(Ps, O, Form, St1, St).
%% THE C LIBRARY'S OUT-PARAMETERS THAT TAKE A PLACE IN AN ARGUMENT (1.6.128; C17 7.22.1.3/5 and 7.22.1.4/5: strtod and strtol store
%% a pointer to the final string in the object that endptr points to; 7.29.4.1; POSIX's strtoimax): the pointer whose
%% address the call takes holds a place in the string argument, as a flow of the program's own function stores it
%% (ck_flow_store/4) -- `char buf[8]; ... strtol(buf, &end, 10); g = end;' into a global was built, a pointer into a dead
%% array, and a read of `end' after the string's free too: the address made the pointer an anchor, which no rule follows
ck_lib_flow(F, 1, 2) :- memberchk(F, [strtol, strtoll, strtoul, strtoull, strtod, strtof, strtold, strtoimax, strtoumax, strtoq, strtouq,
    wcstol, wcstoll, wcstoul, wcstoull, wcstod, wcstof, wcstold, wcstoimax, wcstoumax]), !.
ck_lib_flow(F, 1, 3) :- memberchk(F, [strtok_r, '__strtok_r', wcstok]), !.   % the save pointer holds a place in the string (POSIX; C17 7.29.4.5.7)
%% ... THE REENTRANT READS OF THE DATABASES (1.6.214; POSIX's getpwnam_r and kin): the result's pointer is the caller's record, and the record's
%% strings are places in the caller's buffer (ck_lib_fill/3), which a record of static storage may hold while its function runs
ck_lib_flow(F, J, I) :- ck_lib_fills(F, _, J, I), !.
ck_lib_flow(F, 2, 3) :- memberchk(F, [readdir_r, readdir64_r, getutid_r, getutline_r]), !.
ck_lib_flow(getutent_r, 1, 2) :- !.
ck_lib_flow(hsearch_r, 4, 3).
ck_lib_fill(F, J, I) :- ck_lib_fills(F, J, I, _), !.
%% the buffer, the record and the result's pointer
ck_lib_fills(F, 3, 2, 5) :- memberchk(F, [getpwnam_r, getpwuid_r, getgrnam_r, getgrgid_r, fgetpwent_r, fgetgrent_r, getspnam_r, fgetspent_r, sgetspent_r, getsgnam_r, gethostbyname_r, getprotobyname_r, getprotobynumber_r, getnetbyname_r, getrpcbyname_r, getrpcbynumber_r, getaliasbyname_r]), !.
ck_lib_fills(F, 2, 1, 4) :- memberchk(F, [getpwent_r, getgrent_r, getspent_r, getsgent_r, gethostent_r, getservent_r, getprotoent_r, getnetent_r, getrpcent_r, getaliasent_r]), !.
ck_lib_fills(F, 4, 3, 6) :- memberchk(F, [gethostbyname2_r, getservbyname_r, getservbyport_r, getnetbyaddr_r]), !.
ck_lib_fills(gethostbyaddr_r, 5, 4, 7).
%% A PARAMETER'S BORROW STORED THROUGH ANOTHER PARAMETER, OR IN A GLOBAL, IS THE CALLER'S TO ANSWER FOR (1.6.127): `void fill(struct
%% tok *t, const char *s) { t->s = s; }' was `a borrow stored where it cannot be followed: 's'' in C and in C++, where clang
%% builds it. The store is a flow of the function (ck_flows/1, which C has too now): each call hands the stored argument's
%% borrow to the holder's object (ck_flow_apply/6) -- the caller's local record holds it, and one that outlives the caller
%% may not take a borrow of the caller's local, `borrow_stored' at the call. A store that is no flow -- of a local's
%% borrow, of an owner's, of a local that two parameters or a local's address may give -- is refused in the function as
%% before: the store itself is one that the flows' scan took for that parameter ('$ck_flow_forms'), and what the walk
%% finds stored there is the parameter's borrow
ck_flow_carried(P, assign('=', L, _)) :- ccl_lang(cpp), atom(P), ck_is_param(P), \+ ck_param_storage(P), nonvar(L), L = arrow(C, _), nonvar(C), C = call(_, _), ck_lib_chain_root(C, 8, R), R == P, !.   % into an object that the same parameter's own library objects hold (1.6.294): `kids.back()->up = this;' of a tree's node
ck_flow_carried(P, Form) :- atom(P), ck_is_param(P), \+ ck_param_storage(P), nb_current('$ck_fn', F), nb_current('$ck_flow_forms', FF), nb_current('$ck_params', Ns),
    ck_flow_param_no(Ns, P, 1, J), ( member(ff(F0, Form0, J0), FF), F0 == F, J0 == J, Form0 == Form -> true ; nb_current('$ck_fl2_forms', FF2), member(ff2(F0, Form0, Js), FF2), F0 == F, Form0 == Form, memberchk(J, Js) ), !.
ck_flow_param_no([N|_], P, I, I) :- N == P, !.
ck_flow_param_no([_|Ns], P, I0, I) :- I1 is I0 + 1, ck_flow_param_no(Ns, P, I1, I).
ck_flow_apply([], _, _, _, St, St).
ck_flow_apply([J-out(_)|T], F, Args, Ps, St0, St) :- !,   % stored where it outlives the caller: a borrow of the caller's local may not go
    (   ccl_nth(J, Args, AJ), ck_param_type(Ps, J, PJ), ck_flow_borrow(AJ, PJ, St0, P), ck_short_lived(P) -> ck_fail(borrow_stored, P, call(id(F), Args))
    ;   true ),
    ck_flow_apply(T, F, Args, Ps, St0, St).
ck_flow_apply([J-I|T], F, Args, Ps, St0, St) :-
    (   ccl_nth(J, Args, AJ), ccl_nth(I, Args, AI), ck_param_type(Ps, I, PT), ck_flow_holder(AI, PT, Obj), ck_param_type(Ps, J, PJ),
        ck_flow_borrow(AJ, PJ, St0, P)
    ->  ck_lib_store_into(Obj, P, join, call(id(F), Args), St0, St1)
    ;   St1 = St0 ),
    ck_flow_apply(T, F, Args, Ps, St1, St).
ck_flow_holder(addr(O), _, O) :- !.
ck_flow_holder(A, PT, A) :- catch(ccl_resolve_type(PT, PT1), _, fail), ( PT1 = ref(_, _) ; PT1 = rref(_, _) ), !.
ck_flow_holder(id(P), _, deref(id(P))) :- atom(P).
ck_param_type(Ps, I, T) :- ccl_nth(I, Ps, P), ( P = param(T, _) ; P = param(T, _, _) ), !.
%% the borrow an argument hands: an object bound to a reference parameter is borrowed whole -- a local's own storage, a
%% reference's referent --, any other argument as a library member's is (ck_lib_handed/4)
ck_flow_borrow(A, PT, St, P) :- catch(ccl_resolve_type(PT, PT1), _, fail), ( PT1 = ref(_, _) ; PT1 = rref(_, _) ), A \= addr(_), !,
    ( ck_storage_base(A, N), atom(N), \+ ck_is_ref(N), ck_is_local(N) -> P = N ; ck_lib_handed([addr(A)], none, St, P) ).
ck_flow_borrow(A, _, St, P) :- ck_lib_handed([A], none, St, P).
%% A FREE LIBRARY FUNCTION THAT STORES (0.217), known by its template's name (an instance is the name, then a key per
%% argument): `std::swap(a, b)' and `std::exchange(o, n)' give each object what the other held; `std::fill', `fill_n',
%% `replace', `replace_if' and `uninitialized_fill' put their value's borrow in the container of the range; `std::copy'
%% and its kin put what the source ranges' containers hold in the destination's -- the container an iterator borrows
%% (`v.begin()', `std::back_inserter(dst)', an array). `std::swap(a, b)' over a vector holding `&x' and another returned,
%% `std::fill(v.begin(), v.end(), &x)' and a copy into a back inserter stored nothing until 0.217
ck_lib_free_store(F, Args, St0, St) :- ccl_lang(cpp), atom(F), cpp_library_function(F), ( ck_lib_niebloid(F, B0) -> Args = [_|Args1], ck_lib_range_kind(B0, Args1, K) ; \+ ck_lib_member(F), ck_lib_base_name(F, B), Args1 = Args, ck_lib_free_kind(B, Args, K) ), !,
    ck_lib_free_apply(K, call(id(F), Args), Args1, St0, St).
ck_lib_free_store(_, _, St, St).
%% ... A FUNCTION OBJECT OF std::ranges IS ITS ALGORITHM (1.6.214; [algorithms.requirements]/2), `ranges.__copy.op.call...', over a range in place of two iterators or
%% over the two: `std::ranges::copy(s, v.begin())' and `std::ranges::fill(v, &x)' stored nothing, a dead local handed out in v
ck_lib_niebloid(F, B) :- atom_concat('ranges.__', R, F), sub_atom(R, N, _, _, '.op.call.'), !, sub_atom(R, 0, N, _, B).
ck_lib_range_kind(B, [A|As], K) :- ( ck_lib_iterator_arg(A) -> ck_lib_free_kind(B, [A|As], K) ; ck_lib_free_kind(B, [A, A|As], K0), ( K0 = copy(O) -> O1 is O - 1, K = copy(O1) ; K0 = map(O) -> O1 is O - 1, K = map(O1) ; K0 == swap2 -> K = swap1 ; K0 == gen -> K = gen1 ; K = K0 ) ).
ck_lib_iterator_arg(A) :- ck_lib_obj_type(A, T), ( ck_is_pointer_type(T) -> true ; catch(ccl_resolve_type(T, base(_, [struct(N, _)])), _, fail), atom(N), sub_atom(N, _, _, _, iter) ), !.
ck_lib_base_name(F, B) :- ( sub_atom(F, Bf, _, _, '.') -> sub_atom(F, 0, Bf, _, B) ; B = F ).
ck_lib_free_kind(swap, [_, _], swap) :- !.
ck_lib_free_kind(exchange, [_, _], exchange) :- !.
ck_lib_free_kind(for_each, [_, _|_], each) :- !.
ck_lib_free_kind(iter_swap, [_, _], swap1) :- !.
ck_lib_free_kind(swap_ranges, [_, _, _|_], swap2) :- !.
ck_lib_free_kind(transform, Args, map(O)) :- length(Args, N), memberchk(N, [4, 5]), O is N - 1, !.
ck_lib_free_kind(B, Args, value) :- memberchk(B, [fill, fill_n, replace, replace_if, uninitialized_fill, uninitialized_fill_n]), length(Args, N), N >= 3, !.
ck_lib_free_kind(B, Args, copy(O)) :- ck_lib_copy_out(B, O), length(Args, N), N >= O, !.
ck_lib_free_kind(B, [_, _, _], gen) :- memberchk(B, [generate, generate_n]), !.   % ... and `std::generate', whose generator's result goes in: a closure that took `&x' gives it (1.6.155; the record of 0.238)
ck_lib_copy_out(B, 3) :- memberchk(B, [copy, copy_n, copy_if, copy_backward, move, move_backward, reverse_copy, unique_copy, replace_copy, replace_copy_if,
    remove_copy, remove_copy_if, uninitialized_copy, uninitialized_copy_n, uninitialized_move, uninitialized_move_n]), !.
ck_lib_copy_out(rotate_copy, 4) :- !.
ck_lib_copy_out(B, 5) :- memberchk(B, [merge, set_union, set_intersection, set_difference, set_symmetric_difference]).
%% ... TWO ELEMENTS CHANGE PLACES IN THEIR CONTAINERS (1.6.214): `std::swap(v[0], v[1])' gave v its own borrow for what it held, `std::iter_swap(v.begin(), ps)' and
%% `std::swap_ranges(v.begin(), v.end(), ps)' nothing
ck_lib_free_apply(swap1, Form, [A, B|_], St0, St) :- !, ck_lib_swap_ends(A, B, Form, St0, St).
ck_lib_free_apply(swap2, Form, [A, _, B|_], St0, St) :- !, ck_lib_swap_ends(A, B, Form, St0, St).
ck_lib_free_apply(swap, Form, [A, B], St0, St) :- member(X, [A, B]), ck_lib_ref_obj(X, C), C = call(_, _), !, ck_lib_swap_ends(A, B, Form, St0, St).
%% ... std::transform's results are its function's (1.6.214): the borrows of what that function's returns carry, by its flows (ck_fl2/1), a closure's own, an element's or an element's address
ck_lib_free_apply(map(O), Form, Args, St0, St) :- !, ccl_nth(O, Args, Out), append(In, [Out, G|_], Args), length(In, NI), NI is O - 1,
    (   ck_lib_container_of(Out, St0, D), findall(P, ck_lib_result_borrow(G, In, St0, P), Ps), Ps = [_|_] -> ck_first_of(Ps, P1), ck_lib_store_into(D, P1, join, Form, St0, St)
    ;   St = St0 ).
%% ... and what std::for_each's function stores in an element, `[&](int *&p) { p = &x; }'
ck_lib_free_apply(each, Form, [A|As], St0, St) :- !, last(As, G),
    (   ck_lib_callee(G, F, First), ccl_nm_get('$ck_fl2', F, Fl), ck_lib_container_of(A, St0, C), catch(ccl_declared(F, FT), _, fail), ck_fn_params(FT, Ps),
        findall(P, ( member(S-o(J), Fl), J >= First, ( S = v(I) ; S = h(I) ), I < First, ccl_nth(J, Ps, param(PT, _)), ( PT = ref(_, ET) ; PT = rref(_, ET) ), ck_lib_closure_gives(G, F, ET, St0, P) ), Bs), Bs = [_|_]
    ->  ck_first_of(Bs, P1), ck_lib_store_into(C, P1, join, Form, St0, St)
    ;   St = St0 ).
ck_lib_free_apply(gen1, Form, [R, G|_], St0, St) :- !, ck_lib_free_apply(gen, Form, [R, R, G], St0, St).
ck_lib_free_apply(swap, Form, [A, B], St0, St) :- ck_lib_ref_obj(A, OA), ck_lib_ref_obj(B, OB),
    ( ck_lib_value_borrow(OA, St0, PA) -> HA = yes(PA) ; HA = no ), ( ck_lib_value_borrow(OB, St0, PB) -> HB = yes(PB) ; HB = no ),
    ck_lib_take(OA, HB, Form, St0, St1), ck_lib_take(OB, HA, Form, St1, St).
ck_lib_free_apply(exchange, Form, [A, B], St0, St) :- ck_lib_ref_obj(A, OA), ( ck_lib_value_borrow(B, St0, PB) -> HB = yes(PB) ; HB = no ), ck_lib_take(OA, HB, Form, St0, St).
ck_lib_free_apply(value, Form, [First|Rest], St0, St) :- last(Rest, V),
    ( ck_lib_container_of(First, St0, C), ck_lib_handed([V], none, St0, P) -> ck_lib_store_into(C, P, join, Form, St0, St) ; St = St0 ).
ck_lib_free_apply(copy(O), Form, Args, St0, St) :- ccl_nth(O, Args, Out),
    (   ck_lib_container_of(Out, St0, D), O1 is O - 1, length(Pre, O1), append(Pre, _, Args),
        findall(P, ( member(A, Pre), ck_lib_container_of(A, St0, C), C \== D, ck_lib_value_borrow(C, St0, P) ), Ps), Ps = [_|_]
    ->  ck_first_of(Ps, P1), ck_lib_store_into(D, P1, join, Form, St0, St)
    ;   St = St0 ).
ck_lib_free_apply(gen, Form, [First, _, G], St0, St) :-
    ( ck_lib_container_of(First, St0, C), ck_lib_obj_type(C, CT), ck_holds_lib_borrow(CT), ck_lib_handed([G], none, St0, P) -> ck_lib_store_into(C, P, join, Form, St0, St) ; St = St0 ).
ck_lib_ref_obj(addr(O), O) :- !.
ck_lib_ref_obj(O, O).
ck_lib_swap_ends(A, B, Form, St0, St) :- ( ck_lib_end_of(A, St0, CA), ck_lib_end_of(B, St0, CB) -> findall(P, ck_lib_held_by(CA, St0, P), PAs), findall(P, ck_lib_held_by(CB, St0, P), PBs), ck_lib_give(PBs, CA, Form, St0, St1), ck_lib_give(PAs, CB, Form, St1, St) ; St = St0 ).
ck_lib_end_of(A, St, C) :- ck_lib_ref_obj(A, X), ( X = call(id(G), [A0|_]), ck_lib_member(G) -> ck_lib_holder(A0, St, C) ; ck_lib_container_of(X, St, C) -> true ; C = X ), !.
ck_lib_held_by(C, St, P) :- ck_path(C, K), ( ck_under_states(St, K, Ss), findall(P0, ( member(_-S, Ss), ( S = borrow(P0) ; S = dangling(P0) ) ), Bs), Bs = [_|_] -> ck_first_of(Bs, P) ; ck_lib_value_borrow(C, St, P), P \== K ), atom(P).
ck_lib_give([], _, _, St, St).
ck_lib_give([P|_], C, Form, St0, St) :- ck_lib_store_into(C, P, join, Form, St0, St).
%% the borrows that a call of a function object's result carries, over the containers of its elements
ck_lib_result_borrow(G, In, St, P) :- ck_lib_callee(G, F, First), ccl_nm_get('$ck_fl2', F, Fl), member(S-ret, Fl), ( S = v(J) ; S = h(J) ),
    (   J < First -> catch(ccl_declared(F, FT0), _, fail), ck_fn_sig(FT0, fn(R0, _, _)), ck_lib_closure_gives(G, F, R0, St, P)
    ;   member(A, In), ( ck_lib_container_of(A, St, C) -> true ; C = A ), ( catch(ccl_declared(F, FT), _, fail), ck_fn_sig(FT, fn(R, Ps, _)), ccl_nth(J, Ps, param(PT, _)), ( PT = ref(_, T) ; PT = rref(_, T) ), catch(ccl_resolve_type(R, ptr(_, T1)), _, fail), ck_same_type(T1, T) -> ck_path_root(C, P) ; ck_lib_held_by(C, St, P) ) ).   % the element's own address, or what it holds
%% ... and a closure's own: a captured object's address where the result points to its type, the value of a captured pointer where it is one
ck_lib_closure_gives(G, F, R, St, P) :- catch(ccl_resolve_type(R, ptr(_, T1)), _, fail), ( ccl_nm_get('$ck_cap_addr', F, As) -> true ; As = [] ), ck_lib_obj_type(G, GT), ccl_members_of(GT, Ms),
    ( G = compound_lit(_, init(Is)) -> nth1(I, Is, item(_, X)), ccl_nth(I, Ms, member(_, M, _)) ; Ms = [member(_, M, _)], X = G ), ck_borrows_from(X, St, P0),
    ( ( X = addr(id(N)) -> true ; atom(P0), N = P0 ), atom(N), ck_local_type(N, NT) -> ( ck_same_type(NT, T1) -> memberchk(M, As), P = P0 ; ck_same_type(NT, R) -> ck_borrows_from(id(N), St, P) ) ; P = P0 ).
ck_lib_callee(id(F), F, 1) :- atom(F), ccl_nm_get('$ck_fl2', F, _), !.
ck_lib_callee(G, F, 2) :- ck_lib_obj_type(G, T), catch(ccl_resolve_type(T, base(_, [struct(N, _)])), _, fail), atom(N), atom_concat(N, '.op.call.', Pre), nb_getval('$ck_fl2_fns', Fs), member(F, Fs), atom(F), sub_atom(F, 0, _, _, Pre), !.
%% what an object's value carries: a holder's held borrow, a pointer's or a view's own
ck_lib_value_borrow(O, St, P) :- ck_borrows_from(O, St, P), atom(P).
ck_lib_take(O, yes(P), Form, St0, St) :- !, ck_lib_store_into(O, P, replace, Form, St0, St).
ck_lib_take(O, no, _, St0, St) :- ( ck_where(O, St0, local(E1)) -> ck_unhold(E1, St0, St) ; St = St0 ).
%% the container an iterator or a range's start lies in, as a place: the object of a member's (`v.begin()'), the object a
%% free function takes by reference (`std::back_inserter(dst)', `std::begin(v)'), an array, and what an iterator or a
%% pointer local borrows
ck_lib_container_of(call(id(G), [addr(E)|_]), _, E) :- atom(G), cpp_library_function(G), ck_lib_member(G), !.
ck_lib_container_of(call(id(G), Args), _, Pl) :- atom(G), cpp_library_function(G), \+ ck_lib_member(G), catch(ccl_declared(G, fn(_, Ps, _)), _, fail), ck_ref_object(Args, Ps, E), !, ck_lib_ref_obj(E, Pl).
ck_lib_container_of(bin('+', X, Y), St, Pl) :- ck_int_plus_ptr(X, Y), !, ck_lib_container_of(Y, St, Pl).
ck_lib_container_of(bin(Op, X, _), St, Pl) :- memberchk(Op, ['+', '-']), !, ck_lib_container_of(X, St, Pl).
ck_lib_container_of(cast(_, X), St, Pl) :- !, ck_lib_container_of(X, St, Pl).
ck_lib_container_of(id(N), _, id(N)) :- atom(N), ck_lib_obj_type(id(N), T), \+ ck_is_pointer_type(T), ck_holds_lib_borrow(T), \+ ck_value_like(T), !.   % a range itself, std::ranges' argument (1.6.214)
ck_lib_container_of(id(N), St, Pl) :- atom(N), ( ck_local_type(N, T), catch(ccl_resolve_type(T, arr(_, _)), _, fail) -> Pl = id(N)
    ; ck_state(St, N, borrow(C)), atom(C), ( ck_local_type(C, CT), ck_is_pointer_type(CT) -> Pl = deref(id(C)) ; Pl = id(C) ) ).
%% ---- what a local's storage holds (0.217) ----
%% THE BORROWS A LOCAL'S STORAGE HOLDS ARE KEYS UNDER IT: a pointer's, a pointer member's or a view's own path (`q', `s.p',
%% `s.sv'), and `$held' below a library container or an array for what it or its elements hold (`v.$held', `s.v.$held',
%% `a.$held'). A holder's own key stays its storage's, so `&s', `v.begin()' and a reference bound to v borrow the local
%% itself and dangle when it ends; what it holds dangles when the held local ends (ck_dangle/3), and a read of the holder
%% after is `borrow_after_move' (ck_held_read/2). Until 0.217 a library object's own state took the borrow, so an
%% iterator into `std::vector<int *> v{&x}' borrowed x and outlived v unseen, and a struct's member kept a local's address
%% with no state at all
ck_hold_place(E1, P, Mode0, St0, St) :- ck_held_key(E1, K, KMode), ck_root(E1, R, _), !, ( Mode0 == default -> Mode = KMode ; Mode = Mode0 ), ck_hold_key(R, K, Mode, P, St0, St).
ck_hold_place(_, _, _, St, St).
ck_hold_key(R, K, Mode, P, St0, St) :-
    (   ck_state(St0, K, S0) -> ( Mode == join, \+ ck_held_void(K, St0) -> ck_lib_more(S0, P, S) ; S = borrow(P) ), ck_set(St0, K, S, St)
    ;   ck_declare_under(St0, R, K, borrow(P), St) ),
    ( K == R -> true ; ck_note_holder(R) ).
ck_declare_under(st(Frs), R, K, S, st(Frs1)) :- nb_getval('$ccl_scope', Ls), ( ck_frame_index(Ls, R, 0, I) -> true ; length(Ls, I) ), ck_insert_at(Frs, I, K-S, Frs1).
%% a place given nothing a borrow names: what it held is let go -- a path's key and a pointer hold nothing, a view's own key
%% is its storage again
ck_unhold(E1, St0, St) :- ck_elem_key(E1, _), !, ( ck_held_key(E1, K, replace) -> ck_root(E1, R, _), ( ck_state(St0, K, _) -> ck_set(St0, K, none, St) ; ck_declare_under(St0, R, K, none, St) ) ; St = St0 ).
ck_unhold(E1, St0, St) :- \+ ck_elem_place(E1, _), ck_held_key(E1, K, _), ck_root(E1, R, _), ck_state(St0, K, S0), ( S0 = borrow(_) ; S0 = dangling(_) ), !,   % never one element's store (1.6.127, ck_elem_place/2)
    ( K == R, \+ ( ck_local_type(R, T), ck_is_pointer_type(T) ) -> S = anchor ; S = none ), ck_set(St0, K, S, St).
ck_unhold(_, St, St).
%% the key a place's held borrow is under, and how a store joins it: a pointer's or a view's own key is replaced, a holder's
%% `$held' joined
ck_held_key(E, K, Mode) :- ck_elem_key(E, K0), !, atom_concat(K0, '.$held', K), ( ck_holds_itself(E) -> Mode = replace ; Mode = join ).
ck_held_key(E, K, replace) :- ck_path(E, K), ck_holds_itself(E), !.
ck_held_key(E, K, join) :- ck_path(E, K0), !, atom_concat(K0, '.$held', K).
ck_held_key(E, K, join) :- ck_elem_place(E, A), ck_held_key_array(A, K).
ck_held_key_array(E, K) :- ck_path(E, K0), !, atom_concat(K0, '.$held', K).
ck_held_key_array(index(E, _), K) :- !, ck_held_key_array(E, K).
ck_held_key_array(member(E, _), K) :- ck_held_key_array(E, K).
%% A PLACE IN AN ELEMENT OF AN ARRAY -- `a[i]', `a[i].p', `a[i].in.p', `s.rows[i][j]' -- is held under its array's one key, with
%% what the other elements hold (1.6.127): a member of an element had no key, so its store held nothing, and a store of
%% a null or of static storage into ONE element let go what ALL held -- `int *a[2]; { int y; a[0] = &y; a[1] = 0; }
%% *a[0]' was built, a read of a dead local
ck_elem_place(index(A, _), A) :- !.
ck_elem_place(member(X, _), A) :- ck_elem_place(X, A).
%% ... BUT ONE THAT A CONSTANT INDEX NAMES IN A LOCAL ARRAY HAS A KEY OF ITS OWN (1.6.214; C17 6.5.2.1/2), `a.[1].$held', `t.[0].p.$held': `a[1] = 0;' lets
%% go what a[1] held, and `*a[0]' reads its own; `int *v[2] = { &a, 0 }; { int b; v[1] = &b; ... v[1] = 0; } *v[0]' was `a borrow used after b
%% ended'. An element holds its key's borrow and those that a computed index stored under the array's one key, and an array read whole or by such an
%% index what every element holds
ck_elem_key(index(A, I), K) :- ck_int_const(I, V), integer(V), V >= 0, ck_elem_base(A, K0), catch(ccl_type_of(A, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, arr(_, ET)), _, fail), \+ ck_owner_in_type(ET), atomic_list_concat([K0, '.[', V, ']'], K).
ck_elem_key(member(X, F), K) :- ck_elem_key(X, K0), atomic_list_concat([K0, '.', F], K).
ck_elem_base(A, K) :- ck_elem_key(A, K), !.
ck_elem_base(A, K) :- ck_path(A, K), ck_root(A, R, own), ck_is_local(R), \+ ck_is_static(R).
%% an array of pointers or of records in a local's own storage, whose elements hold nothing that the check follows
ck_local_elem(A, N) :- catch(ccl_type_of(A, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, arr(_, ET)), _, fail), \+ catch(ccl_resolve_type(ET, arr(_, _)), _, fail), \+ ck_owner_in_type(ET), ck_array_path(A), ck_root(A, N, own), ck_is_local(N).
ck_array_path(id(_)).
ck_array_path(member(X, _)) :- ck_array_path(X).
ck_array_path(index(X, _)) :- ck_array_path(X).
%% A LOOP OF A CONSTANT COUNT OVER THE ELEMENTS OF A LOCAL ARRAY OF POINTERS IS ITS PASSES IN ORDER (1.6.214; C17 6.8.5.3): `for (int i = 0; i < 2; i++) free(v[i]);' over `v[0] = a;
%% v[1] = b;' frees each block that an element holds, where one walk of the body with an index that is no constant had one borrow for all, `a borrow
%% consumed: 'a''. Eight passes at most, of a body that neither leaves the loop nor writes its counter
ck_unrolled(Init, C, Step, S, Ss) :- nonvar(C), C = bin(Op, id(I), N0), memberchk(Op, ['<', '<=']), atom(I), ck_count_start(Init, I, A), ck_count_step(Step, I), ck_int_const(N0, N1), integer(N1), ( Op == '<' -> N = N1 ; N is N1 + 1 ), N - A =< 8, N > A,
    once(( ck_sub_term(X, S), nonvar(X), X = index(V, J), J == id(I), nonvar(V), ck_local_elem(V, _) )),
    \+ ( ck_sub_term(Y, S), nonvar(Y), ( Y = break(_) ; Y = continue(_) ; Y = goto(_, _) ; Y = label(_, _, _) ; Y = igoto(_, _) ; Y = var(I1, _, _), I1 == I ) ), \+ ck_ptr_write(S, I, _),
    N9 is N - 1, findall(S1, ( between(A, N9, K), ck_count_put(S, I, K, S1) ), Ss).
ck_count_start(decl(_, [var(I0, _, V)]), I, A) :- !, I0 == I, nonvar(V), ck_int_const(V, A), integer(A).
ck_count_start(E0, I, A) :- nonvar(E0), ( E0 = expr(_, E) -> true ; E = E0 ), E = assign('=', X, V), X == id(I), ck_int_const(V, A), integer(A).
ck_count_step(E, I) :- nonvar(E), ( E = postinc(X) ; E = preinc(X) ; E = assign('+=', X, int(1)) ), !, X == id(I).
ck_count_put(T, _, _, T) :- var(T), !.
ck_count_put(id(X), I, K, T) :- !, ( X == I -> T = int(K) ; T = id(X) ).
ck_count_put(T, I, K, T1) :- compound(T), !, T =.. [F|As], ck_count_put_(As, I, K, Bs), T1 =.. [F|Bs].
ck_count_put(T, _, _, T).
ck_count_put_([], _, _, []).
ck_count_put_([A|As], I, K, [B|Bs]) :- ck_count_put(A, I, K, B), ck_count_put_(As, I, K, Bs).
%% what an element or a member of one holds: the states under its key, and those of the one key of each array and record that it is in; own is yes where a store by its own index told it
ck_elem_holds(St, K, Ss, Own) :- ck_under_states(St, K, Ps), findall(S, member(_-S, Ps), S1), ( S1 == [] -> Own = no ; Own = yes ),
    findall(S, ( sub_atom(K, B, _, _, '.'), sub_atom(K, 0, B, _, K0), atom_concat(K0, '.$held', G), ck_state(St, G, S) ), S2), append(S1, S2, Ss).
ck_elem_read(St, E, K) :- ck_elem_holds(St, K, Ss, _), ( member(dangling(P), Ss), catch(ccl_type_of(E, T), _, fail), T \== unknown, ck_carries_type(T) -> sub_atom(K, B, _, _, '.['), !, sub_atom(K, 0, B, _, N), ck_fail_dangling(N, P) ; true ).
ck_holds_itself(E) :- ck_lib_obj_type(E, T), ( ck_is_pointer_type(T) -> true ; ck_value_like(T) ).
%% a value that is a reference to what it borrows, never a holder of it: a closure, a library view, an iterator, a range
%% adaptor -- its own state is the borrow, as a pointer's is
ck_value_like(T) :- ccl_lang(cpp), ( ck_closure_type(T) -> true ; catch(ccl_resolve_type(T, base(_, [struct(N, _)])), _, fail), atom(N), ck_library_class(N),
    catch('$cpp_inst'(N, inst(Tm, _)), _, fail), atom(Tm), ( ck_lib_view(Tm) -> true ; sub_atom(Tm, _, _, _, iter) -> true ; sub_atom(Tm, _, _, _, '_view') -> true ; Tm == subrange ) ).
ck_note_holder(R) :- ( nb_current('$ck_holders', Hs) -> true ; Hs = [] ), ( memberchk(R, Hs) -> true ; nb_setval('$ck_holders', [R|Hs]) ).
ck_holder(R) :- nb_current('$ck_holders', Hs), Hs \== [], memberchk(R, Hs).
%% what a holder's storage holds, the borrow that can dangle first
ck_held_borrow(St, N, P) :- ck_under_states(St, N, Ps), findall(P0, ( member(_-S, Ps), ( S = borrow(P0) ; S = dangling(P0) ) ), Bs), Bs = [_|_], ck_first_of(Bs, P).
%% a holder read whole -- copied, handed on, returned, a library member called on it -- reads what it holds: a dangling
%% borrow under it is `borrow_after_move'; a member read reads what that member holds, not its siblings
ck_held_read(St, K) :- ( nb_current('$ck_holders', [_|_]), ck_key_root(K, R), ck_holder(R), \+ nb_getval('$ck_unread', R), ck_under_states(St, K, Ps), member(HK-dangling(P), Ps), \+ ( atom_concat(K, Sfx, HK), sub_atom(Sfx, _, _, _, '->') ), \+ ck_held_void(HK, St) -> ck_held_name(HK, N), ck_fail_dangling(N, P) ; true ).   % ... and its own pointer's block is read by its members and by a call (ck_mh_args/3)
%% ... AND WHAT ITS OBJECT WAS HANDED AT NO MEMBER'S NAME (1.6.127): a flow's store and a library member's are under the object's
%% `$held' -- `fill(&t, m)' over `void fill(struct tok *t, const char *s) { t->s = s; }' --, so a read of a member that
%% carries a pointer and has no state of its own reads that key: `fill(&t, m); free(m); puts(t.s);' was built
ck_held_member_read(St, M, K) :-
    (   nb_current('$ck_holders', [_|_]), ck_key_root(K, R), ck_holder(R), atom_concat(R, '.$held', HK), ck_state(St, HK, dangling(P)),
        catch(ccl_type_of(M, T), _, fail), T \== unknown, ck_carries_type(T)
    ->  ck_fail_dangling(R, P)
    ;   true ).
ck_held_name(HK, N) :- ( sub_atom(HK, B, _, _, '.[') ; sub_atom(HK, B, _, _, '.$top') ), !, sub_atom(HK, 0, B, _, N).
ck_held_name(HK, N) :- ( ( atom_concat(N0, '.$held', HK) ; atom_concat(N0, '->$held', HK) ) -> N = N0 ; N = HK ).   % a holder's `$held' is named by the holder
ck_key_root(K, R) :- atom(K), findall(B, ( sub_atom(K, B, _, _, '.') ; sub_atom(K, B, _, _, '->') ), Bs), ( sort(Bs, [B0|_]) -> sub_atom(K, 0, B0, _, R) ; R = K ).
ck_call_tie(call(F, Args), St, P) :-
    ck_callee_sig(F, fn(R, Ps, _)), ccl_tie_of(R, Y),
    (   ck_param_index(Ps, Y, 1, I) -> ccl_nth(I, Args, A0), ( ccl_nth(I, Ps, param(PT, _)), ( PT = ref(_, _) ; PT = rref(_, _) ) -> A = addr(A0) ; A = A0 ), ck_tie_source(A, St, P)   % a result tied to a REFERENCE parameter borrows the object the reference binds, its argument (0.202): `void *operator new(std::size_t, Arena &a) tie a' over `new (ar) S' borrows `ar'
    ;   ck_is_array_key(Y) -> P = Y   % an own array of static storage: a borrow of its key, which a store ends (0.307)
    ;   P = static(Y) ).
ck_param_index([param(_, Y)|_], Y, I, I) :- !.
ck_param_index([_|Ps], Y, I0, I) :- I1 is I0 + 1, ck_param_index(Ps, Y, I1, I).
%% WHAT A RESULT TIED TO A PARAMETER BORROWS (0.295): what the parameter's argument borrows; static storage where the
%% argument is static -- `sv_of("abc")' over `sv sv_of(const char *s) tie s' borrowed nothing, and its view was new
%% memory with no owner behind --; and where the argument is a view's address, what the view borrows: a view is the
%% borrow of its source, never a holder of it, so `substr(&a, 1, 3)' borrows a's text, not the local `a'
ck_tie_source(addr(E), St, P) :- catch(ccl_type_of(E, T), _, fail), T \== unknown, ck_view_type(T), !,
    ( ck_borrows_from(E, St, P0) -> P = P0 ; ck_static_value(E) -> ck_static_name(E, N), P = static(N) ; P = static(nothing) ).
ck_tie_source(A, St, P) :- ck_borrows_from(A, St, P), !.
ck_tie_source(addr(E), St, K) :- ck_path(E, K), ck_own_under(St, K, [_|_]), !.   % C++: an object handed to a reference, `node *r = at(s, 0);' over `node *at(scene &s, int i) tie s', whose address no expression takes (1.6.214): the result was new memory
ck_tie_source(A, _, static(N)) :- ck_static_value(A), ck_static_name(A, N).
%% A VIEW (0.295; CCLLIB.md's phase 1a: `string_view', `span'): an instance of a type macro that its macro file names a
%% view (`view_<N>', ccl_view_macro/1 in library(ccl_syntax)) is to the safe part a borrow, as a pointer is,
%% of the characters or the elements that it sees -- its source --, and never a holder of one. A view is made by a
%% function tied to its source, and its own functions make it of their tied parameter: a braced list or a compound
%% literal of a view type is the borrow of what its pointer borrows, or static storage, not a store of a borrow into a
%% plain slot (`borrow_stored', which refused `return (sv){ s, strlen(s) };'), and a local given one is that borrow
%% (ck_bind_var/5). Where the view goes, its borrow goes: a return within the result's tie, a store as a borrow's is,
%% and a use after its source's end refused
ck_view_type(T) :- nb_current('$ccl_instances', Is), memberchk(view(_), Is), catch(ccl_resolve_type(T, R), _, fail), ccl_inst_type_name(R, N),
    member(view(IT), Is), ccl_inst_type_name(IT, N), !.
%% a view's value that is an object of a view type -- a local's, a parameter's, a field's -- is a borrow of what that
%% view sees, and a parameter's view sees its caller's, which outlives the function: `string_view r = w;' (0.295)
ck_view_copy_source(E, St, P) :-
    ck_view_object(E), ( ck_borrows_from(E, St, P0) -> P = P0 ; ck_path_root(E, R), atom(R), ck_is_param(R) -> P = R ).
ck_view_object(E) :- memberchk(E, [id(_), member(_, _), arrow(_, _), index(_, _), deref(_)]), !, ck_view_expr(E).
ck_view_init(N, Items, Form, St0, St) :- ck_view_items(Items, St0, St1), ( ck_view_source(Items, St1, P) -> ck_bind_var(N, P, Form, St1, St) ; St = St1 ).
ck_view_items([], St, St).
ck_view_items([item(_, V)|Is], St0, St) :- ( V = init(Sub) -> ck_view_items(Sub, St0, St1) ; ck_expr(V, St0, St1) ), ck_view_items(Is, St1, St).
ck_view_source(Items, St, P) :- member(item(_, V), Items), V \= init(_), ( ck_borrows_from(V, St, P0) -> P = P0 ; ck_static_value(V) -> ck_static_name(V, N), P = static(N) ), !.
%% A VIEW GIVEN A VIEW OF ITS OWN SOURCE THROUGH ITS POINTER (0.295): `*v = (V){ v->p + n, v->n - n }' and `v->p = v->p
%% + n', over a parameter `V *v', keep the caller's view on the source it borrowed, or put it on static storage, which
%% nothing ends; a view of another source stored so is a borrow stored where it cannot be followed, as before
ck_view_self(L, R, St) :- ck_view_target(L, V), ( ck_borrows_from(R, St, P) -> P == V ; ck_static_value(R) ), !.
ck_view_target(deref(id(V)), V) :- atom(V), ck_view_ptr(V).
ck_view_target(arrow(id(V), _), V) :- atom(V), ck_view_ptr(V).
ck_view_ptr(V) :- catch(ccl_type_of(id(V), T), _, fail), catch(ccl_resolve_type(T, ptr(_, VT)), _, fail), ck_view_type(VT).
ck_callee_sig(id(F), Sig) :- ccl_declared(F, T), !, ck_fn_sig(T, Sig).
ck_callee_sig(F, Sig) :- ccl_type_of(F, T), T \== unknown, ck_fn_sig(T, Sig).
ck_fn_sig(T, Sig) :- ccl_resolve_type(T, T1), ( T1 = fn(_, _, _) -> Sig = T1 ; T1 = ptr(_, FT), ccl_resolve_type(FT, Sig), Sig = fn(_, _, _) ).
ck_borrow_source(K, S, P) :- ( ck_owner_state(S) -> P = K ; memberchk(S, [anchor, loose, array]) -> P = K ; S = borrow(P) -> true ; S = slot(P) -> true ; S = mixed(P) -> true ; S = dangling(P) ).   % a mixed pointer's value borrows what its borrow does (1.6.139)
%% a return: a tied owner only within the result's tie; a borrow of a parameter
%% or a global may leave, and with a result tie only what lies within it
ck_no_escape(cond(_, A, B), St) :- !, ck_no_escape(A, St), ck_no_escape(B, St).           % c ? a : b returns either
ck_no_escape(comma(_, B), St) :- !, ck_no_escape(B, St).
ck_no_escape(call(id(F), Args), St) :- ck_fl2_fresh_args(F, JMs), catch(ccl_declared(F, fn(_, Ps, _)), _, fail), member(J-_, JMs), ck_fl2_borrows(v(J), Args, Ps, St, [P|_]), ck_short_lived(P), !, ck_fail(borrow_escapes, P, call(id(F), Args)).
%% NEW MEMORY THAT HOLDS A LOCAL'S ADDRESS DOES NOT LEAVE WITH IT (1.6.214): `b->q = &x; return b;' over b's own block or a plain pointer's
ck_no_escape(E, St) :- ( E = id(N) ; E = move(id(N)) ), atom(N), ( nb_current('$ck_fl2_tg', [_|_]) -> true ; nb_current('$ck_fl2_held', yes) ), ck_under_states(St, N, Ps), member(HK-S, Ps), ( ( ck_state(St, N, live) ; ck_state(St, N, loose) ) -> true ; ck_mh_member(HK, _) ), ( S = borrow(P) -> ck_short_lived(P) ; S = dangling(P) ), !, ck_fail(borrow_escapes, P, E).
ck_no_escape(E, St) :-
    nb_getval('$ck_ret_tie', RT),
    (   nb_getval('$ck_ret', Ret), ck_ref_as_ptr(Ret, RP), RP \== Ret                 % C++: a reference result is a pointer out
    ->  (   ck_ret_temp(E, Ret) -> ck_fail(borrow_escapes, 'a temporary', reference_to_local(E))   % (1.6.300)
        ;   E = id(N), ck_is_ref(N) -> ( ck_state(St, N, borrow(P)) -> ck_ret_borrow(St, P, RT, N, borrowed_from(P)) ; true )
        ;   ck_lvalue_form(E), ck_storage_base(E, B), ck_is_local(B), \+ ck_is_ref(B), ( ck_is_param(B) -> ck_param_storage(B) ; true ) -> ck_fail(borrow_escapes, B, reference_to_local(E))   % a parameter by value too (0.217): `int &f(int n) { return n; }'
        ;   true )
    ;   E = id(N), ck_is_ref(N) -> true                                                % a value out of the referent
    ;   ( E = id(N) ; E = move(id(N)) ), atom(N), ck_ccl_borrowing_obj(N), ck_held_borrows(St, N, Bs), Bs \== [] -> forall(member(P, Bs), ck_ret_held(St, P, RT, N))   % a ccllib instance of borrows returned with what it holds (1.6.153)
    ;   ck_owner_path(St, E, K) -> ( RT \== none, \+ ck_ret_field_ok(St, RT, K) -> ck_fail(tie_mismatch, K, E) ; ck_tied_to(K, R) -> ck_ret_tied(St, R, RT, K, E) ; true )
    ;   E = id(N), ck_state(St, N, dangling(P)) -> ck_fail_dangling(N, P)
    ;   E = id(N), ck_state(St, N, borrow(P)) -> ( ck_local_type(N, T), ck_borrowing_type(T) -> ck_ret_borrow(St, P, RT, N, borrowed_from(P)) ; true )
    ;   ck_array_typed(E), catch(ck_storage_base(E, B), _, fail), ck_is_local(B), \+ ck_is_param(B), \+ ck_is_static(B) -> ck_fail(borrow_escapes, B, E)   % A LOCAL'S ARRAY RETURNED DECAYS TO A POINTER INTO IT (1.6.35; C17 6.3.2.1/3): `char buf[8]; return buf;' and a local record's array member were built, the caller reading a dead frame
    ;   RT == none, ck_ctor_made(E, St, P), \+ ck_short_lived(P), \+ ck_state(St, P, dangling(_)) -> true   % an iterator over the object's own field, `Iter begin() const { return Iter(p); }', which 1.6.294 refused with a local's address (1.6.300)
    ;   ck_ref_view(E, EV), ccl_type_of(EV, T), ck_borrowing_type(T), ck_borrows_from(E, St, P) -> ck_ret_borrow(St, P, RT, P, E)   % the value's type with each reference its referent (1.6.23): `return cr + 1;' over `const int &cr = x;' is an int
    ;   true ).
%% A REFERENCE THAT A FUNCTION RETURNS BOUND TO A TEMPORARY DANGLES ([class.temporary]/6.2; 1.6.300): `const int &f() { return 1; }', `const S &g() { return S{1}; }' and `const double &h(const int &i) { return i; }', whose i converts, were taken
%% with no word, where a reference to a local was refused
ck_ret_temp(E, Ret) :- ck_temp_value(E, Ret), !.
ck_temp_value(E, _) :- compound(E), functor(E, F, _), memberchk(F, [int, uint, long, ulong, llong, ullong, int128, float, chr, bool, neg, pos, not, bitnot, postinc, postdec, sizeof, sizeof_type, compound_lit]), !.
ck_temp_value(bin(_, _, _), _) :- !.
ck_temp_value(nullptr, _) :- !.
ck_temp_value(addr(_), _) :- !.
ck_temp_value(cast(T, _), _) :- T \= ref(_, _), T \= rref(_, _), !.
ck_temp_value(ccast(_, T, _), _) :- T \= ref(_, _), T \= rref(_, _), !.
ck_temp_value(call(F, _), _) :- ck_callee_sig(F, fn(R, _, _)), nonvar(R), R \= ref(_, _), R \= rref(_, _), !.
ck_temp_value(stmt_expr(block(Is)), Ret) :- is_list(Is), last(Is, expr(_, X)), ( X = id(N) -> atom(N), sub_atom(N, 0, _, _, '$tmp'), member(declaration(_, _, T, [var(N, _, _)]), Is), T \= ref(_, _), T \= rref(_, _) ; ck_temp_value(X, Ret) ), !.
%% ... an object of another scalar type converts, and the reference names the converted value
ck_temp_value(E, Ret) :- ck_lvalue_form(E), ( Ret = ref(_, T0) ; Ret = rref(_, T0) ), catch(ccl_resolve_type(T0, T1), _, fail), ck_plain_scalar(T1, K1), ( ck_ref_view(E, E1) -> true ; E1 = E ), catch(ccl_type_of(E1, T2), _, fail), T2 \== unknown, ccl_unref(T2, T3), catch(ccl_resolve_type(T3, T4), _, fail), ck_plain_scalar(T4, K2), K1 \== K2, !.
ck_plain_scalar(base(_, S), K) :- \+ ( member(X, S), compound(X) ), ccl_is_arith(base([], S)), cpp_ics_type(base([], S), b(_, arith(K))).   % (`signed int' is int)
%% ... a class's object that its constructor fills with an argument's address (1.6.294)
ck_ctor_made(stmt_expr(block(Is)), St, P) :- ccl_lang(cpp), append(_, [expr(_, id(N))], Is), atom(N), atom_concat('$tmp', _, N), member(expr(_, call(id(F), [addr(id(N0))|As])), Is), N0 == N, atom(F), \+ ck_library_fn(F), ck_ctor_holds(F, As, St, P), !.
%% a local of a ccllib instance whose elements borrow (1.6.153, ck_ccl_borrowing_fn/2)
ck_ccl_borrowing_obj(N) :- catch(ccl_type_of(id(N), T), _, fail), T \== unknown, catch(ccl_resolve_type(T, R), _, fail), ccl_inst_type_name(R, IN),
    nb_current('$ccl_instances', Is), memberchk(borrows(IN), Is), !.
%% EACH BORROW IT HOLDS LEAVES WITH IT (1.6.153), and a parameter's only within the result's tie: the caller follows what
%% the result borrows by the tie alone (ck_value_held/5), so `return v;' over `push(v, a)' with no `tie a' would hand
%% out a borrow of a that no rule follows -- `w = one(s); free(s); puts(w[0]);' read freed memory. A dangling one is a
%% read after its end
ck_held_borrows(St, N, Bs) :- ck_under_states(St, N, Ps), findall(P0, ( member(_-S, Ps), ( S = borrow(P0) ; S = dangling(P0) ) ), Bs0), sort(Bs0, Bs).
ck_ret_held(St, P, RT, N) :-
    (   ck_under_states(St, N, Ps), memberchk(_-dangling(P), Ps) -> ck_fail_dangling(N, P)
    ;   P = static(_) -> true
    ;   RT \== none -> ( ck_within(St, RT, P) -> true ; ck_fail(tie_mismatch, N, borrowed_from(P)) )
    ;   ck_is_global(P) -> true
    ;   ck_fail(borrow_escapes, N, borrowed_from(P)) ).
ck_ret_borrow(St, P, RT, N, Form) :-
    (   ck_state(St, P, loose) -> true                                  % the caller takes the memory over
    ;   P = static(_) -> true
    ;   RT \== none -> ( ck_within(St, RT, P), ck_ret_field_ok(St, RT, P) -> true ; ck_fail(tie_mismatch, N, Form) )
    ;   ( ck_is_param(P), \+ ck_param_storage(P) ; ck_is_global(P) ) -> true
    ;   ck_fail(borrow_escapes, N, Form) ).
%% a result tied to one field of its parameter answers a place of that field alone (1.6.214): `int *f(two *t) tie t->a { return
%% t->b; }' is `a borrow returned outside its tie'
ck_truth_of(E, Ret) :- compound(E), functor(E, F, _), memberchk(F, [id, addr, member, arrow, index, deref, bin]), catch(( ccl_resolve_type(Ret, R), ir_is_bool(R), ccl_type_of(E, T0), ccl_resolve_type(T0, T) ), _, fail), ( T = ptr(_, _) ; T = arr(_, _) ), !.
ck_ret_field_ok(St, RT, P) :- (   nb_current('$ck_ret', Ret), ccl_tie_field_of(Ret, TF), atom(P), atom(RT)
    ->  (   ck_state(St, P, S), ( S = borrow(Q) ; S = dangling(Q) ), Q \== P -> ck_ret_field_ok(St, RT, Q)
        ;   member(Sep, ['.', '->']), atom_concat(RT, Sep, Pre), atom_concat(Pre, F, P) -> ck_tie_field_fits(F, TF)
        ;   P \== RT )
    ;   true ).
ck_ret_tied(St, R, RT, K, Form) :- ( RT \== none, ck_within(St, RT, R) -> true ; ck_fail(tie_escapes, K, Form) ).
ck_pop(st([_|Frs]), st(Frs)).
ck_defer(st([fr(Os, Ds)|Frs]), Body, st([fr(Os, [Body|Ds])|Frs])).

%% a join: the same owner in the same state on both sides keeps it; null beside
%% live is live (one path holds memory), null or unset beside moved is moved,
%% unset beside null is unset (garbage on one path); anything else is partial
ck_merge(dead, S, S) :- !.
ck_merge(S, dead, S) :- !.
ck_merge(st(A), st(B), st(C)) :- ck_merge_frames(A, B, C).
ck_merge_frames([], [], []).
ck_merge_frames([fr(Oa, D)|As], [fr(Ob, _)|Bs], [fr(Oc, D)|Cs]) :- ck_merge_owners(Oa, Ob, Oc0), ck_only_in(Ob, Oa, Extra), append(Oc0, Extra, Oc), ck_merge_frames(As, Bs, Cs).
%% A KEY ONE SIDE MADE IN AN OUTER FRAME IS KEPT (0.217): what a local holds is declared where the local is, from inside a
%% branch or a loop's body (ck_declare_under/5), and the join that took one side's keys alone lost it -- `for (auto &row
%% : g) row.push_back(&b); return g;' was accepted
ck_only_in([], _, []).
ck_only_in([K-S|T], Oa, E) :- ( memberchk(K-_, Oa) -> E = E1 ; ( S = un(_, _) ; S = ra(_) ) -> E = [K-none|E1] ; E = [K-S|E1] ), ck_only_in(T, Oa, E1).   % a union that one side alone wrote is not known (1.6.214)
ck_merge_owners(Oa, Ob, Oc) :- ck_merge_owners_(Oa, Oa, Ob, Oc).
%% A FIELD WHOSE OWNER IS NULL ON ONE SIDE IS THE OTHER SIDE'S (1.6.18): nothing is behind a null, so the state of its
%% own fields there says nothing -- `own node *head = NULL;' left `head->next' unset, and the join with a path that gave
%% head a node whose next is null was unset, `owner used before it was given anything' at the first use of head->next
ck_merge_owners_([], _, _, []).
ck_merge_owners_([N-Sa|T], Oa, Ob, [N-Sc|T1]) :-
    (   memberchk(N-Sb, Ob)
    ->  (   Sa == Sb -> Sc = Sa
        ;   ck_null_base(N, Oa), \+ ck_null_base(N, Ob) -> Sc = Sb
        ;   ck_null_base(N, Ob), \+ ck_null_base(N, Oa) -> Sc = Sa
        ;   ck_merge_state(Sa, Sb, Sc) )
    ;   ( Sa = un(_, _) ; Sa = ra(_) ) -> Sc = none
    ;   Sc = Sa ),
    ck_merge_owners_(T, Oa, Ob, T1).
%% a field's key whose base, or a base of its base, is null in a frame's keys
ck_null_base(N, Os) :- ck_base_path(N, B), ( memberchk(B-S, Os), S == null -> true ; ck_null_base(B, Os) ).
ck_merge_state(S, S, S) :- !.
ck_merge_state(sj(L1, W1), sj(L2, W2), sj(L, W)) :- !, ck_sj_merge(L1, L2, L), append(W1, W2, W3), sort(W3, W).   % the live setjmps of two paths (1.6.214, ck_sj_merge/3)
ck_merge_state(shadow, S, S) :- !.                  % a key that one side masks and the other declares: the other's (0.297)
ck_merge_state(S, shadow, S) :- !.
ck_merge_state(dangling(P), _, dangling(P)) :- !.
ck_merge_state(_, dangling(P), dangling(P)) :- !.
ck_merge_state(borrow(P), borrow(Q), borrow(R)) :- !, ( ck_outside_tie(P, Q, R0) -> R = R0 ; ck_first_to_dangle(P, Q, R) ).   % of two borrows, the one that can dangle first (0.216, 0.217), and of two that dangle alike the one outside the result's tie (1.6.153)
ck_merge_state(loose, borrow(P), mixed(P)) :- !.                    % NEW MEMORY ON ONE PATH, A BORROW ON THE OTHER HAS A STATE OF ITS OWN (1.6.139; the owner's
ck_merge_state(borrow(P), loose, mixed(P)) :- !.                    % decision of 2026-12-14): a free is refused, as the borrow may be there, and the end, as the memory may
ck_merge_state(mixed(P), S, K) :- ck_mixed_merge(S, P, K), !.       % ... and with the other states (ck_mixed_merge/3)
ck_merge_state(S, mixed(P), K) :- ck_mixed_merge(S, P, K), !.
ck_merge_state(anchor, borrow(P), borrow(P)) :- !.                  % a library object anchored on one path, holding a borrow on the other (0.216)
ck_merge_state(borrow(P), anchor, borrow(P)) :- !.
ck_merge_state(null, loose, loose) :- !.               % new memory on one path, a null found by its test on the other (0.290): still to be given back
ck_merge_state(freed, loose, maybe_freed) :- !.        % ... or its free on one path (1.6.32, 1.6.34): `maybe_freed', whose read or free is a use after free
ck_merge_state(loose, freed, maybe_freed) :- !.        % on that path and whose end or overwrite a leak on the other (ck_read/2, ck_leaks/2)
ck_merge_state(maybe_freed, S, maybe_freed) :- memberchk(S, [loose, freed, null, none, realloced]), !.
ck_merge_state(S, maybe_freed, maybe_freed) :- memberchk(S, [loose, freed, null, none, realloced]), !.
ck_merge_state(realloced, freed, freed) :- !.          % realloc's old block (1.6.34): freed on both paths, by realloc on one
ck_merge_state(freed, realloced, freed) :- !.
ck_merge_state(realloced, loose, maybe_freed) :- !.
ck_merge_state(loose, realloced, maybe_freed) :- !.
ck_merge_state(freed, borrow(P), dangling(P)) :- !.    % freed on one path, a borrow on the other, a deleter's `if (f) fclose(f);' (1.6.294): nothing leaks, and a later use may read what is freed
ck_merge_state(borrow(P), freed, dangling(P)) :- !.
ck_merge_state(freed, null, freed) :- !.               % freed on one path, a null on the other: no memory to follow, neither read (1.6.32)
ck_merge_state(null, freed, freed) :- !.
ck_merge_state(loose, null, loose) :- !.
ck_merge_state(slot(P), slot(Q), slot(R)) :- !, ck_first_to_dangle(P, Q, R).   % a frame's slot (1.6.214, ck_frame_slots/1)
ck_merge_state(un(_, _), _, none) :- !.             % a union's member on one path: which one holds memory is the program's tag to tell (1.6.214)
ck_merge_state(_, un(_, _), none) :- !.
ck_merge_state(far(A), far(B), far(C)) :- !, append(A, B, C0), sort(C0, C).   % (1.6.214, ck_far_note/4)
ck_merge_state(tg(A), tg(B), tg(C)) :- !, append(A, B, C0), sort(C0, C).      % (1.6.214, ck_tg_note/4)
ck_merge_state(hs(A), hs(B), hs(C)) :- !, append(A, B, C0), sort(C0, C).      % (1.6.214, ck_hs_note/4)
ck_merge_state(ra(_), _, none) :- !.                  % the result of one road's realloc (1.6.214, ck_ra_note/5)
ck_merge_state(_, ra(_), none) :- !.
ck_merge_state(gv(A), gv(B), gv(C)) :- !, ck_gv_merge(A, B, C).               % (1.6.214, ck_gv_put/4)
ck_merge_state(mj, _, mj) :- !.                      % a pointer that one road gave a value (1.6.214, ck_junk_note/5)
ck_merge_state(_, mj, mj) :- !.
ck_merge_state(junk, none, mj) :- !.
ck_merge_state(none, junk, mj) :- !.
ck_merge_state(none, S, S) :- !.                    % a plain pointer, bound on one side only: bound
ck_merge_state(S, none, S) :- !.
ck_merge_state(null, live, live) :- !.
ck_merge_state(live, null, live) :- !.
ck_merge_state(null, moved, moved) :- !.
ck_merge_state(moved, null, moved) :- !.
ck_merge_state(unset, moved, moved) :- !.
ck_merge_state(moved, unset, moved) :- !.
ck_merge_state(unset, null, unset) :- !.
ck_merge_state(null, unset, unset) :- !.
ck_merge_state(_, _, partial).
%% OF TWO BORROWS THAT DANGLE ALIKE, THE ONE OUTSIDE THE RESULT'S TIE (1.6.153): a holder and a join keep the borrow that
%% can dangle first, and two parameters dangle alike, so `push(v, a); push(v, b); return v;' under `tie a' kept a, and
%% b left with the result unseen
ck_outside_tie(P0, P, R) :- P0 \== P, nb_current('$ck_ret_tie', RT), RT \== none, \+ ck_short_lived(P0), \+ ck_short_lived(P),
    (   \+ ck_within(st([]), RT, P) -> R = P
    ;   \+ ck_within(st([]), RT, P0) -> R = P0 ).
ck_mixed_merge(S, P, mixed(P)) :- memberchk(S, [loose, null, anchor]), !.
ck_mixed_merge(borrow(Q), P, mixed(R)) :- !, ck_first_to_dangle(P, Q, R).
ck_mixed_merge(mixed(Q), P, mixed(R)) :- !, ck_first_to_dangle(P, Q, R).
ck_mixed_merge(S, _, maybe_freed) :- memberchk(S, [freed, maybe_freed, realloced]), !.   % freed on one path: a read there a use after free, the end a leak on the other
%% A CONDITIONAL WHOSE ONE ARM IS NEW MEMORY AND WHOSE OTHER A BORROW OR STATIC STORAGE (1.6.139): `c ? "a" : malloc(4)',
%% `c ? argv[0] : malloc(8)', each the state of a pointer whose roads hold the two
ck_mixed_value(E, St, P) :- ck_strip_casts(E, cond(_, A, B)), ( ck_mixed_new(A), ck_mixed_borrow(B, St, P) -> true ; ck_mixed_borrow(A, St, P), ck_mixed_new(B) ), !.
ck_mixed_new(E) :- ck_strip_casts(E, E1), ck_new_memory_call(E1), !.
ck_mixed_new(E) :- ck_strip_casts(E, cond(_, A, B)), ( ck_mixed_new(A) ; ck_mixed_new(B) ), !.
ck_mixed_borrow(E, _, static(N)) :- \+ ck_loaded_pointer(E), ck_static_value(E), !, ck_static_name(E, N).   % a pointer read out of a global's plain slot is no static storage (0.290): `c ? tab[0] : malloc(4)' stays new memory
ck_mixed_borrow(E, St, P) :- \+ ck_mixed_new(E), ck_borrows_from(E, St, P).
ck_loaded_pointer(E) :- ck_loaded_value(E), catch(ccl_type_of(E, T), _, fail), catch(ccl_resolve_type(T, ptr(_, _)), _, fail).

%% ---- statements: ck_stmt(+S, +St0, -St), St dead when the path ends here --------------
ck_stmt(S, St0, St) :- nb_current('$ck_junk_any', yes), nonvar(S), ck_junk_tests(S, Ks), ck_junk_settle(Ks, St0, St1), !, ck_stmt(S, St1, St).   % a pointer that no road gave a value (1.6.214, ck_junk_note/5)
%% `delete[] p' OVER A CLASS WITH A DESTRUCTOR DESTROYS EVERY ELEMENT BEFORE THE BLOCK IS GIVEN BACK (1.6.214; [expr.delete]/6; cpp_delete_array/3's loop over
%% its count `$dn'): the elements' own fields are gone, as `delete p's object's are. `~Rows() { delete[] d; }' over a Row that owns was `owner leaked: '$del->v''
ck_stmt(if(_, Q, block([declaration(_, none, _, [var(Nv, _, _)]), _|Loop]), none), St0, St) :- atom(Nv), sub_atom(Nv, 0, _, _, '$dn'), !,
    ( Loop = [while(_, _, block([_, expr(_, call(F, [_|As]))]))] -> ck_quiet(ck_expr(call(F, [Q|As]), St0, St)) ; St = St0 ).
%% THE NAMED RETURN VALUE'S DESTRUCTION ASKS ITS FLAG, which the return alone sets, the object moved out with it (0.199; 1.6.214): on every road that
%% finds the object whole the destructor runs. `Bag make() { Bag b; b.add(1); return b; }' over a class that holds an instance's object was
%% `owner live where a call may throw, and no defer frees it'
ck_stmt(if(_, not(id(F)), B, none), St0, St) :- atom(F), sub_atom(F, 0, _, _, '$nrvo.'), !, ck_stmt(B, St0, St).
%% THE DROP OF A STATEMENT'S TEMPORARY BY ITS CLEANUP FLAG (1.6.214; library(ccl_cpp)'s cpp_drop_temp/3): the flag is set where the
%% object is made and says that it stands, so the drop runs where the object's owners are held and is none where nothing made it or a
%% move emptied it -- both roads of the `if' were followed, and the one with no drop was a leak across a call that may throw
ck_stmt(if(0, id(F), S, none), St0, St) :- St0 = st(_), atom(F), sub_atom(F, 0, _, _, '$tf'), ck_flag_drop(S, V), ( ck_own_under(St0, V, Fs) -> true ; Fs = [] ),
    \+ ( Fs == [], ck_temp_destroyed(if(0, id(F), S, none), _) ), !, ck_set_all(St0, Fs, moved, St1), ck_dangle_all(St1, Fs, St).   % ... a class with no own field, the library's string, is destroyed by the rule below, which ends what was borrowed of it
%% -- and before the rule of a class's temporary below, whose block's form took it (1.6.214)
ck_stmt(if(L, C, B, none), St0, St) :- C = id(_), ck_temp_destroyed(if(L, C, B, none), _), !, ck_stmt(B, St0, St).   % ... and a statement's temporary's asks its own (0.207)
ck_stmt(if(_, _, T, E), dead, St) :- ck_holds_label(if(T, E)), !, ck_stmt(T, dead, StT), ( E == none -> StE = dead ; ck_stmt(E, dead, StE) ), ck_merge(StT, StE, St).   % a dead if's branch that holds a label (1.6.80), its condition never evaluated
%% A LOOP WHOSE BODY HOLDS A LABEL IS WALKED IN DEAD CODE (1.6.97): `goto in; while (c) { in: n++; c--; }' was `not_checked', the
%% body that only the goto reaches never walked, where clang builds it; the body is walked from the goto's edge, as a block's is
%% (1.6.79), and the loop from where that pass ends, a for's step first and a do's condition with it. A body that breaks or
%% continues, and a for that declares its variable, stay `not_checked'
ck_stmt(while(L, C, S), dead, St) :- ck_loop_label(S), !, ck_stmt(S, dead, St1), ck_loop_again(while(L, C, S), St1, St).
ck_stmt(do(L, S, C), dead, St) :- ck_loop_label(S), !, ck_stmt(S, dead, St1), ck_loop_again(while(L, C, S), St1, St).
ck_stmt(for(L, Init, C, Step, S), St0, St) :- St0 = st(_), ck_unrolled(Init, C, Step, S, Ss), !, ck_stmt(block([expr(L, int(0))|Ss]), St0, St).   % a loop over the elements of a local array of pointers (1.6.214)
ck_stmt(for(L, Init, C, Step, S), dead, St) :- Init \= decl(_, _), ck_loop_label(S), !, ck_stmt(S, dead, St1), ( ( Step == none ; St1 == dead ) -> St2 = St1 ; ck_expr(Step, St1, St2) ), ck_loop_again(for(L, none, C, Step, S), St2, St).
%% ... AND ONE WHOSE BODY BREAKS OR CONTINUES (1.6.103): the loop is walked as a live one is, its first pass from the dead state, so
%% that the goto's edge at the label starts the pass; a break's and a continue's frames are closed to the depth of the loop's
%% start, which a dead state does not hold, so the loop's record keeps the length of the frames' path there (ck_loop_enter/2,
%% ck_loop_depth/3). `goto in; while (c) { in: n++; if (d) break; c--; }' and a do's and a for's were `not_checked', where clang
%% builds them; a for that declares its variable stays so
ck_stmt(while(L, C, S), dead, St) :- ck_holds_label(S), !, ck_line(L), ck_loop_ends(C, Ends), ck_loop_with_step(S, none, C, Ends, dead, St).
ck_stmt(do(L, S, C), dead, St) :- ck_holds_label(S), !, ck_line(L), ck_loop_ends(C, Ends), ck_do_loop(S, C, Ends, dead, St).
ck_stmt(for(L, Init, C, Step, S), dead, St) :- Init \= decl(_, _), ck_holds_label(S), !, ck_line(L), ck_loop_ends(C, Ends), ck_loop_with_step(S, Step, C, Ends, dead, St).
%% ... AND A FOR THAT DECLARES ITS VARIABLES (1.6.126): `goto in; for (int i = 0; i < c; i++) { in: ... }' was `not_checked', where
%% clang builds it -- the jump passes the declaration, whose object holds no value yet (C17 6.8.6.1 constrains a jump into
%% the scope of a variably modified type alone). The variables are declared with no initializer, in a scope and a frame
%% of the for's own, and the loop is walked as one with no declaration is; a variable that is a pointer or holds one is
%% a declaration that the goto jumps past (1.6.131, ck_dead_decls/2), where it was `not_checked'
ck_stmt(for(L, decl(_, Vs), C, Step, S), dead, St) :- ck_holds_label(S), !,
    ccl_scope_push, ck_bpath_push, ck_dead_decls(none, Vs),
    ck_stmt(for(L, none, C, Step, S), dead, St1), ck_scope_end(St1, St), ck_bpath_pop, ccl_scope_pop.
ck_stmt(declaration(_, Sto, _, Vs), dead, dead) :- !, ck_dead_decls(Sto, Vs).   % a declaration that a goto jumps past (1.6.131, below)
ck_stmt(S, dead, dead) :- S \= label(_, _, _), S \= case(_, _, _), S \= default(_, _), \+ ck_block_label(S), !.   % dead code is not walked -- but a LABEL is, the gotos to it may bring a state (0.133), and a block that holds one (1.6.79), below
ck_stmt(block(Is), St0, St) :- !, ccl_scope_push, ck_bpath_push, ck_push(St0, St1), ck_stmts(Is, St1, St2), ck_scope_end(St2, St), ck_bpath_pop, ccl_scope_pop.
ck_stmt('$splice'(Is), St0, St) :- !, ck_stmts(Is, St0, St).
ck_stmt(declaration(L, Sto, Base, Vs), St0, St) :- !, ck_line(L), ( memberchk(Sto, [static, extern]) -> ck_note_statics(Vs) ; true ), ck_decls(Vs, St0, St1), ccl_note_block_constants(Base, Vs),
    ( ck_initialized_local(Sto, Vs) -> ck_defer(St1, '$jumpless'(block([])), St) ; St = St1 ).   % C++: a local's initialization, which no jump bypasses (1.6.25)   % a C23 `constexpr' local is a constant of its block (0.195)
ck_stmt(typedef(_, Vs), St, St) :- !, ( ccl_lang(c) -> ccl_block_typedefs(Vs) ; true ).   % a C block's typedef is its block's (1.6.2)
ck_stmt(declare(_, _), St, St) :- !.
ck_stmt(directive(_, _), St, St) :- !.
ck_stmt(include(_, _, _), St, St) :- !.
ck_stmt(static_assert(_, _, _), St, St) :- !.
ck_stmt(expr(_, bind_ref(_, E)), St0, St) :- !, ck_expr(E, St0, St).   % a REFERENCE MEMBER BOUND: the object outlives its holder, as a reference capture's does -- the safe part follows neither
ck_stmt(expr(L, born(P, E)), St0, St) :- !, ( P = id(N), atom(N), ck_is_static(N) -> findall(K, ck_object_key(St0, N, K, live), Ks), ck_set_all(St0, Ks, null, St1) ; St1 = St0 ),   % a static local's, once, over its zero bytes (1.6.214)
    ck_stmt(expr(L, assign('=', P, E)), St1, St).   % an object made where it stands (1.6.196)
ck_stmt(empty, St, St) :- !.
ck_stmt(expr(L, assign('=', id(N), E)), St0, St) :- atom(N), sub_atom(N, 0, 5, _, '$tmpv'), \+ ( catch(ccl_declared(N, T), _, fail), ccl_holds_instance(T) ), !, ck_stmt(expr(L, E), St0, St).   % a call's class value thrown away, in the temporary that the desugaring gives it (cpp_dropped/2, 1.6.196): the call, as a statement of it is -- but one that holds an instance is given its value, which its flagged destructor drops (1.6.214)
ck_stmt(expr(L, E), _, _) :- ck_dropped_value(E), !, ck_line(L), ck_fail(dropped_temporary, temporary, E).   % a call's value that has a drop, thrown away (0.262)
ck_stmt(expr(L, E), _, _) :- ck_dropped_memory(E, D), !, ck_line(L), ck_dropped_name(D, N), ck_fail(dropped_memory, N, D).   % new memory thrown away (0.309)
ck_stmt(expr(L, E), St0, dead) :- ck_noreturn_call(E), !, ( St0 \== dead, \+ ( E = call(id(F), _), nb_current('$ck_noreturn_fns', Fs), memberchk(F, Fs) ) -> nb_setval('$ck_live_return', yes) ; true ), ck_line(L), ck_anchor_addrs(E, St0, St1), ck_expr(E, St1, _).   % a call that does not return ends its path (1.6.15)
ck_stmt(expr(L, E), St00, St) :- !, ck_line(L), ck_held_sweep(St00, St0), ck_anchor_addrs(E, St0, St1), ck_expr(E, St1, St).
ck_stmt(defer(L, ['$autodrop'(V)], _), St0, St) :- !, ck_line(L), ck_defer(St0, '$autodrop'(L, V), St).   % an object's drop (0.262): its mark is the defer
ck_stmt(defer(L, ['$autodrops'(V)], _), St0, St) :- !, ck_line(L), ck_defer(St0, '$autodrop'(L, V), St).   % an array's elements' drops (1.6.137)
ck_stmt('$autodrop'(_, V), St0, St) :- !, ck_autodrop(V, St0, St).
ck_stmt(defer(L, Tag, Body), St0, St) :- !, ck_line(L), ( ck_jumpless_defer(Tag) -> B = '$jumpless'(Body) ; B = Body ), ck_defer(St0, B, St).   % a cleanup's and a C++ destructor's marked (1.6.25)
ck_stmt('$jumpless'(B), St0, St) :- !, ck_stmt(B, St0, St).
ck_stmt(eh_cleanup(_, B), St0, St) :- !, ck_temp_cleaned(B, on, St0, St1), ( St1 = st(_) -> ck_defer(St1, '$eh_only'(B), St) ; St = St1 ).   % what a constructor or an aggregate built, destroyed where an exception leaves (0.201): the unwinding road alone runs it (1.6.214, ck_run_defers/3)
ck_stmt(eh_drop(_, B), St0, St) :- !, ck_temp_cleaned(B, off, St0, St).   % ... and a statement's temporary's, dropped at its end (0.207)
ck_stmt(ifce(_, _, RT), St0, St) :- !, ck_stmt(RT, St0, St).                                % `if consteval': the run-time branch (0.108)
%% a try (0.108): the body, then each handler from the state the try began in (what the body did before it threw is
%% not known there), the states merged
%% A HANDLER IS ENTERED FROM ANY POINT OF ITS TRY'S BODY where a call may throw (0.193: libc++'s calls throw now), so it
%% starts from the join of the body's entry, its exit and the state before each statement of the body, each cut to the
%% try's own frames (ck_try_body/4, ck_try_note/1): an owner the body consumed is `partial' there, refused on use and a
%% leak, where the handler took it as the entry's and freed it again. A terminate handler (a noexcept function's guard,
%% cpp_nx_wrap) ends the path, and asks no record.
ck_stmt(try(L, Body, Catches), St0, St) :- !, ck_line(L),
    ( Catches = [catch(terminate, _)] -> ck_stmt(Body, St0, StB), StH = St0 ; ck_try_body(Body, St0, StB, StH) ),
    ck_catches(Catches, StH, StB, St).
ck_stmt(if(L, C, T, E), St0, St) :- !, ck_line(L),
    ( ck_logical(C) -> ck_anchor_addrs(C, St0, St1), ck_cond_walk(C, St1, StThen, StElse) ; ck_cond_expr(C, St0, St1), ck_refine(C, St1, StThen, StElse) ),
    ck_stmt(T, StThen, StT), ( E == none -> StE = StElse ; ck_stmt(E, StElse, StE) ), ck_merge(StT, StE, St).
ck_stmt(while(L, C, S), St0, St) :- !, ck_line(L), ck_loop_cond(C, St0, St1), ck_loop_ends(C, Ends), ck_loop_with_step(S, none, C, Ends, St1, St).
ck_stmt(do(L, S, C), St0, St) :- !, ck_line(L), ck_loop_ends(C, Ends), ck_do_loop(S, C, Ends, St0, St).
ck_stmt(for_each(L, D, R, S), St0, St) :- !, ck_line(L),                        % C++: a range-for over an array is the for it stands for
    ( ccl_for_each_as_for(for_each(L, D, R, S), For) -> ck_stmt(For, St0, St) ; ck_fail(not_checked, range_for, for_each(L, D, R, S)) ).
ck_stmt(using(_, _), St, St) :- !.
ck_stmt(for(L, Init, C, Step, S), St0, St) :- !, ck_line(L),
    ( member(X, [Init, Step]), X \= decl(_, _), X \== none, ck_dropped_memory(X, D) -> ck_dropped_name(D, N), ck_fail(dropped_memory, N, D) ; true ),
    ccl_scope_push, ck_bpath_push, ck_push(St0, St1),
    ( Init = decl(_, Vs) -> ck_decls(Vs, St1, St2) ; Init == none -> St2 = St1 ; ck_anchor_addrs(Init, St1, St1a), ck_expr(Init, St1a, St2) ),
    ( C == none -> St3 = St2 ; ck_loop_cond(C, St2, St3) ),
    ck_loop_ends(C, Ends), ck_loop_with_step(S, Step, C, Ends, St3, St4),
    ck_scope_end(St4, St), ck_bpath_pop, ccl_scope_pop.
ck_stmt(R, St0, _) :- ( R = return(_) ; R = return(_, _) ), St0 \== dead, nb_setval('$ck_live_return', yes), fail.   % a return that a path reaches (1.6.105, ck_return_type_warn/3)
ck_stmt(return(L), St0, dead) :- !, ck_line(L), nb_setval('$ck_ret_class', other), nb_setval('$ck_ret_fields', other), ck_released_out(St0, St0r), ck_exit_all(St0r, return).
%% a coroutine's skeleton (0.108): co_return leaves every scope as a return does; the promise, the frame and the
%% suspensions are the lowering's, their expressions read as any
ck_stmt(coro_begin(L, _, _, _), St, St) :- !, ck_line(L).
ck_stmt(coro_ret(L, E), St0, St) :- !, ck_line(L), ck_expr(E, St0, St).
ck_stmt(coro_body(_, S), St0, St) :- !, ck_stmt(S, St0, St).
ck_stmt(coro_return(L), St0, dead) :- !, ck_line(L), ck_exit_all(St0, return).
ck_stmt(coro_suspend(L, _, E, _), St0, St) :- !, ck_line(L), ck_expr(E, St0, St).
ck_stmt(coro_done(L, _), _, dead) :- !, ck_line(L).
ck_stmt(return(L, cond(C, A, B)), St0, St) :- St0 = st(_), ck_null_test(C, deref(id(P)), _), atom(P), ck_released(P), !,   % `return *out ? 0 : -1;' of an allocator is its two roads, each with the state of `*out' and its result (1.6.128, ck_out_lives/3)
    ck_stmt(if(L, C, return(L, A), return(L, B)), St0, St).
ck_stmt(return(L, move(E)), St0, St) :- nb_getval('$ck_ret', Ret), ck_ref_as_ptr(Ret, RP), RP \== Ret, !, ck_stmt(return(L, E), St0, St).   % `return std::move(x);' WITH A REFERENCE RESULT IS A CAST ([expr.static.cast]; 0.132): `T &&' bound to x, which stays the caller's -- nothing moves, and the reference leaves as any other does (a parameter's referent, never a local's); it was refused `move_of_non_owner' for a reference parameter
ck_stmt(return(L, E), St0, St) :- ccl_lang(cpp), ck_place_returned(E), nb_getval('$ck_ret', Ret), ck_ref_as_ptr(Ret, RP), RP \== Ret, !, nb_setval('$ck_ret', RP), ck_stmt(return(L, addr(E)), St0, St), nb_setval('$ck_ret', Ret).   % AN OBJECT THAT OWNS RETURNED BY REFERENCE IS ITS ADDRESS (1.6.214; [stmt.return]/2): `Bag &get() { return in; }' was `own field not whole at the return'
%% A REFERENCE RESULT THAT NAMES WHAT OWNS IS ITS ADDRESS, A BORROW ([expr.prim.id], [dcl.ref]; 1.6.214): `vector<int> &get() { return v; }' of a class's member was
%% `a borrowed struct's own field not whole at the return', as a value moved out
%% A POINTER RETURNED AS A TRUTH VALUE LEAVES NOTHING OF ITSELF BEHIND (1.6.214; C17 6.3.1.2, [conv.bool]): `bool f(int n) { return &n; }' and `return ar;' of a local array were `a borrow leaves the function'
ck_stmt(return(L, E), St0, St) :- ck_ret_truth(E), !, ck_stmt(return(L, bin('!=', E, int(0))), St0, St).
ck_stmt(return(L, E), St0, St) :- nb_getval('$ck_ret', Ret), ck_ref_as_ptr(Ret, RP), RP \== Ret, ck_path(E, K), ck_by_value(E), ( ck_own_under(St0, K, [_|_]) -> true ; ck_has_array_under(St0, K) ), !, ck_stmt(return(L, addr(E)), St0, St).
ck_stmt(return(L, E), St0, St) :- nb_getval('$ck_ret', Ret), Ret \== none, ck_truth_of(E, Ret), !, ck_stmt(return(L, not(not(E))), St0, St).   % a pointer returned as a truth value is no borrow (1.6.214): `_Bool f(void) { int k; return &k; }'
ck_stmt(return(L, E), St0, dead) :- !, ck_line(L), ck_ret_class(E, RC), nb_setval('$ck_ret_class', RC), ck_ret_fields_note(E, St0), ck_dropped_assign(E, St0, return(E)), ck_slot_whole(E, return(E)), ck_anchor_addrs(E, St0, St1), ck_no_escape(E, St1), ck_own_result_elem(E), ck_static_borrow_result(E, St1), ck_consume_or_use(E, St1, St2), ck_released_out(St2, St2r), ck_exit_all(St2r, return(E)).
ck_stmt(break(L), St0, dead) :- !, ck_line(L), ck_exit_to_loop(St0, break).
ck_stmt(continue(L), St0, dead) :- !, ck_line(L), ck_exit_to_loop(St0, continue).
ck_stmt(goto(Ln, L), St, dead) :- !, ck_line(Ln), ck_goto(L, Ln, St).
ck_stmt(igoto(Ln, E), St0, dead) :- !, ck_line(Ln), ck_expr(E, St0, St), nb_getval('$ck_addr_labels', Ls), ck_asm_gotos(Ls, Ln, St).   % GNU's computed goto (1.6.79): an edge to each label whose address the function takes, as `asm goto' makes
ck_stmt(label(Ln, L, S), St0, St) :- !, ck_label_in(L, Ln, St0, StL), ck_stmt(S, StL, St).
ck_stmt(switch(L, E, S), St0, St) :- !, ck_line(L),
    ck_cond_expr(E, St0, St1),
    ( S = block(Is) -> true ; Is = [S] ),
    ck_switch_defers(Is, no), ck_case_flat(Is, Fl), ( nb_current('$ck_sw', Sw0) -> true ; Sw0 = [] ),
    ccl_scope_push, ck_bpath_push, ck_push(St1, St2), ck_switch_entry(E, Fl, St1, St2, Entry, Miss), ( ( Entry = sj(_, _, _) ; Is = [I1|_], I1 \= case(_, _, _), I1 \= default(_, _), ck_inner_label(I1) ) -> Start = dead ; Start = St2 ), ck_case_edges(Is, Entry), ck_loop_enter(St2, switch), ck_switch_items(Is, Entry, Start, St3), ck_loop_leave(Brk), nb_setval('$ck_sw', Sw0),   % no statement before a switch's first label is reached: a setjmp's roads start at their labels (1.6.129)
    ck_merge_all([St3|Brk], St4), ( memberchk(default(_, _), Fl) -> St5 = St4 ; ck_merge(St4, Miss, St5) ),
    ck_scope_end(St5, St), ck_bpath_pop, ccl_scope_pop.
ck_stmt(assume(L, E), St0, St) :- !, ck_line(L), ck_expr(E, St0, St).   % C++23's [[assume(e)]]: its expression is read, nothing else
ck_stmt(case(L, E, S), St0, St) :- !, ck_case_in(L, E, St0, St1), ck_stmt(S, St1, St).
ck_stmt(default(L, S), St0, St) :- !, ck_case_in(L, default, St0, St1), ck_stmt(S, St1, St).
%% GNU'S ASM STATEMENT (0.215): its inputs are read and its outputs written, as an expression's operands are; an output
%% whose value carries a pointer (ck_carries_type/1: a pointer, an array of them, a struct holding one) is refused by
%% name, since the safe part follows no pointer that an asm makes. `asm goto''s labels (0.231) are each a `goto''s edge,
%% the state after the outputs brought to the label, and the state falls through to the next statement too
ck_stmt(gnu_asm(L, basic(_)), St, St) :- !, ck_line(L).
ck_stmt(gnu_asm(L, ext(_, _, Os, Is, _, Ls)), St0, St) :- !, ck_line(L), ck_asm_ops(Is, St0, St1), ck_asm_outs(Os), ck_asm_ops(Os, St1, St),
    ck_asm_gotos(Ls, L, St).   % `asm goto' (0.231): an edge to each of its labels, as a `goto' makes, and the state falls through too
ck_stmt(S, _, _) :- functor(S, F, _), nb_getval('$ck_fn', Fn), nb_getval('$ck_line', L), throw(error(not_lowered(F), where(Fn, line(L)))).   % a form of C++'s later steps
%% A BLOCK THAT HOLDS A LABEL IS WALKED IN DEAD CODE (1.6.79): `goto in; { int a = 4; in: r = 2; }' was `not_checked', the block
%% that only the goto reaches never walked; its label takes the goto's edge, as one at the function's own level does
ck_block_label(block(Is)) :- is_list(Is), ck_holds_label(Is).
ck_holds_label(T) :- ck_sub_term(X, T), nonvar(X), X = label(_, _, _), !.
ck_holds_label(T) :- nb_current('$ck_sw', [_|_]), ck_inner_label(T).   % ... or a label of the switch around it (1.6.196, ck_case_edges/2)
%% ... a body whose pass from the label ends each path -- `goto in; for (;;) { in: return 3; }' -- has no pass after it (1.6.196): the
%% walk asked the loop again from the dead state, whose body holds the label still, and did not end
ck_loop_again(_, dead, dead) :- !.
ck_loop_again(S, St0, St) :- ck_stmt(S, St0, St).
ck_loop_label(S) :- ck_holds_label(S), \+ ( ck_sub_term(X, S), nonvar(X), ( X = break(_) ; X = continue(_) ) ).   % a loop's body of a label and no exit of its own (1.6.97)
%% A DECLARATION THAT A GOTO JUMPS PAST, IN CODE THAT NO OTHER PATH REACHES, IS A DECLARATION WITH NO INITIALIZER AT THE LABEL
%% (1.6.131; C17 6.8.6.1 and 6.2.4/6: the object lives from its block's entry, and its value is indeterminate where the jump
%% passed its declaration): `goto in; { own char *p = malloc(4); in: p = malloc(2); }' built, and its memory leaked -- the
%% block's dead walk (1.6.79) skipped the declaration, so the name was no local and its owner no key, and the check followed
%% nothing of it. The dead walk declares the name with its type and notes it with its block (`'$ck_dds''); the label gives each
%% edge that brings no key of the name, in the name's frame, what a declaration with no initializer gives: an own pointer
%% `unset' and its own fields with it, a record's own fields `unset', a static own pointer and a static own array their slots;
%% an own array that is not static, and a name with a tie, are `goto_with_owners', as the fall-through's are (ck_skipped/4).
%% A plain pointer has no state, as `char *p;' has none: what the code after the label gives it is followed from there
ck_dead_decls(Sto, Vs) :- ck_bpath_root(BP), ( memberchk(Sto, [static, extern]) -> ck_note_statics(Vs) ; true ),
    forall(member(var(N, T0, I0), Vs), ( atom(N) -> ck_dead_decl(Sto, BP, N, T0, I0) ; true )).
ck_dead_decl(Sto, BP, N, T0, I0) :- ck_ref_decl(N, T0, I0, T, _), ccl_declare(N, T), ck_note_arrlocal(N, T),
    ( memberchk(Sto, [static, extern]) -> Sto1 = static ; Sto1 = none ), ck_dd_put(BP, N, T, Sto1, I0).
ck_dd_put(BP, N, T, Sto, I0) :- ccl_log_add('$ck_dds', dd(BP, N, T, Sto, I0)).
%% ... AND A DECLARATION THAT A PATH RAN, WHERE THAT PATH ENDED BEFORE THE LABEL: `if (c) goto in; { own char *a = malloc(1);
%% free(a); return 0; in: free(a); }' -- the label's one edge passed the declaration, and nothing falls through that holds its
%% key (ck_skipped/4 reads the fall-through's keys). Each block's declaration is noted with its block, and a label that
%% nothing falls through to gives the edges the names of its blocks as above
ck_dd_note(N, T, I0) :- ( atom(N), ck_bpath_root(BP), BP \== [] -> ( ck_is_static(N) -> Sto = static ; Sto = none ), ck_dd_put(BP, N, T, Sto, I0) ; true ).
%% ... at a label of the path LP: each edge's frames, innermost first, and the noted names of the label's blocks
ck_dd_all(Es, LP, L, Es2) :- ccl_log_list('$ck_dds', Ds0),
    findall(D, ( member(D, Ds0), D = dd(BP, _, _, _, _), append(BP, _, LP) ), Mine),
    ( Mine == [] -> Es2 = Es ; length(LP, K), ck_dd_edges(Es, Mine, K, L, Es2) ).
ck_dd_edges([], _, _, _, []).
ck_dd_edges([E|Es], Ds, K, L, [E2|Es2]) :- ( E = st(_) -> ck_dd_edge(Ds, K, L, E, E2) ; E2 = E ), ck_dd_edges(Es, Ds, K, L, Es2).
ck_dd_edge([], _, _, E, E).
ck_dd_edge([dd(BP, N, T, Sto, I0)|Ds], K, L, st(Frs), E) :- length(BP, J), I is K - J, length(In, I),
    (   append(In, [fr(Os, DsF)|Out], Frs), \+ ( member(Key-_, Os), ck_key_of(Key, N) )
    ->  ck_dd_state(Sto, N, T, I0, L, st([fr(Os, DsF)|Out]), st(Frs1)), append(In, Frs1, Frs2), E1 = st(Frs2)
    ;   E1 = st(Frs) ),
    ck_dd_edge(Ds, K, L, E1, E).
ck_dd_state(Sto, N, T, I0, L, St0, St) :-
    (   ( ccl_tie_of(T, _) ; ck_var_ties(N, T, Ts), Ts \== [] ) -> ck_fail(goto_with_owners, N, goto(L))
    ;   ck_own_array_type(T) -> ( Sto == static, I0 == none -> ck_declare(St0, N, array, St), ck_note_array(N) ; ck_fail(goto_with_owners, N, goto(L)) )
    ;   ck_own_type(T), ck_is_pointer_type(T), Sto == static -> ( I0 == none ; ck_null(I0) ), ck_declare(St0, N, array, St), ck_note_array(N), ck_note_local_slot(N)
    ;   memberchk(Sto, [static, extern]) -> St = St0
    ;   ck_shadow_outer(St0, N, St1), ck_var_fields(N, T, Fs), ck_states(Fs, unset, FOs), ck_declare_all(St1, FOs, St2),
        ( ck_own_type(T), ck_is_pointer_type(T) -> ck_declare(St2, N, unset, St) ; St = St2 ) ).
%% A JUMP OVER A CLEANUP'S OR A C++ DESTRUCTOR'S DEFER IS CLANG'S WORDS (1.6.25; C17 6.8.6.1 and GCC's cleanup, [stmt.dcl]/3):
%% such a defer is marked where the frame keeps it, `'$jumpless'(Body)', and a forward goto past one, or a case label
%% after one, is `cannot jump from this goto statement to its label' at the goto's line and `cannot jump from switch
%% statement to this case label' at the label's, where both were the defer rule's `goto over a defer (or a local with a
%% destructor) to label'; the language's own `defer' and an object's drop keep that rule's words
ck_jumpless_defer(['$cleanup'(_)]) :- !.
ck_jumpless_defer([]) :- ccl_lang(cpp).
%% ... AND IN C++ A LOCAL DECLARED WITH AN INITIALIZER ([stmt.dcl]/3: a jump shall not bypass a declaration with
%% initialization of a variable of automatic storage): it marks its frame as a destructor does, with nothing to run; one
%% that the desugaring names, `$...', is its own, and C takes such a jump
ck_initialized_local(Sto, Vs) :- ccl_lang(cpp), \+ memberchk(Sto, [static, extern, typedef]), member(var(N, _, I), Vs), atom(N), I \== none, \+ sub_atom(N, 0, 1, _, '$'), !.
%% A CALL THAT DOES NOT RETURN ENDS ITS PATH (1.6.15; C17 6.7.4/8, 7.22.4.1, 7.22.4.4, 7.13.2.1/4): a statement that calls a
%% function declared not to return -- `_Noreturn', `[[noreturn]]', GCC's `noreturn' (library(ccl_infer)'s ccl_noreturn_type/1):
%% glibc's `exit', `abort', `_Exit', `quick_exit', `longjmp' and `pthread_exit', libc++'s `std::terminate' --, a trap that does
%% not go on (`__builtin_trap()', `__builtin_verbose_trap'), or `__builtin_unreachable()'. Its arguments are walked as any call's;
%% then no owner is asked, as the program ends there -- or goes on where `longjmp' leads, a jump the check follows no more than
%% before. The path went on to the block's end, where new memory still live was refused, `plain pointer not consumed'
ck_noreturn_call(call(id(F), _)) :- nb_current('$ck_hidden', [H|Hs]), memberchk(F, [H|Hs]), !, fail.   % a local's name (ck_hidden_callees/4)
ck_noreturn_call(call(id(F), _)) :- atom(F), ( F == '__builtin_unreachable' ; F == '__builtin_longjmp' ; ccl_trap_builtin(F, _, _, ends) ; atom_concat('__builtin_', F, B), ccl_lib_builtin(B, _, T), ccl_noreturn_type(T) ), !.   % `__builtin_abort()' too, which ck_lib_calls/2 names abort (1.6.47)
ck_noreturn_call(call(id(F), _)) :- atom(F), catch(ccl_type_of(id(F), T), _, fail), T \== unknown, ccl_resolve_type(T, R), ccl_noreturn_type(R), !.
ck_noreturn_call(cast(T, E)) :- ccl_void_typed(T), !, ck_noreturn_call(E).                 % `(void)exit(1);'
ck_noreturn_call(comma(A, B)) :- ( ck_noreturn_call(A) -> true ; ck_noreturn_call(B) ), !.   % `(free(p), exit(1));': a comma evaluates both
ck_noreturn_call(cond(_, A, B)) :- ck_noreturn_call(A), ck_noreturn_call(B), !.             % `c ? exit(1) : abort();': both arms end
ck_noreturn_call(call(id(F), _)) :- atom(F), nb_current('$ck_noreturn_fns', Fs), memberchk(F, Fs), \+ ck_local_type(F, _), !.   % a function whose body returns never (1.6.17, below)
ck_noreturn_call(eh_throw(_, _, _)) :- !.   % A THROW ENDS ITS PATH (1.6.17): the walk goes on in a handler, from the try's notes (ck_try_note/1), never after it
ck_noreturn_call(eh_rethrow) :- !.          % ... and `throw;'
ck_noreturn_call(stmt_expr(block(Is))) :- ck_never(block(Is)), !.   % `throw x;', the desugaring's block that throws at its end
%% A FUNCTION WHOSE BODY RETURNS NEVER (1.6.17): a function of the program's units, not the library's, no path of whose body
%% reaches a `return' or the body's end. Its calls end the caller's path as a declared one's do ('$ck_noreturn_fns'); the
%% lowering ends no block after them, as clang's does not. `static void die(int c) { exit(c); }' was a call that goes on, and new
%% memory live after `die(9);' was refused.
%% THE PATHS ARE FOLLOWED THROUGH THE BODY'S STATEMENTS (1.6.214; ck_reach/6): a statement is walked with whether a path reaches it,
%% and gives whether one reaches its end, with the breaks, the continues, the gotos and the returns that a path reaches. A
%% label is reached where a goto of it is, which the walk asks again until no goto is new (ck_reach_body/2); a switch's label
%% wherever the switch is, at any depth (C17 6.8.4.2/2); a handler wherever its try is. Until 1.6.214 a text rule asked the
%% body's last statements: a function that ends through a goto to a label or a loop by hand (`again: if (n-- == 0) exit(3); goto
%% again;'), a try whose handlers end so too, a switch with a label in an inner block, and `exit(c); return 0;', whose return no
%% path reaches, were calls that go on -- `free(p); die(3); } free(p);' was `use after free', which clang builds.
%% A CALL OF THE FUNCTION ITSELF, AND A RING OF SUCH CALLS, RETURNS NEVER WHERE NO PATH PAST IT RETURNS: `static void run(int n) {
%% if (n == 0) exit(3); run(n - 1); }' has an end that is reached only where a run has returned, and the first run that returns would need one
%% that returned before it. So the functions that may return are found first, the least set of them ('$ck_may_return'): each function
%% whose return or end a path reaches with the calls of the others not yet in the set ending their paths; what is left returns never
ck_noreturn_fns(Units) :- nb_setval('$ck_noreturn_fns', []),
    findall(F-b(Ps, B), ( ck_unit_item(Units, function(_, _, Ret, F, Ps, _, B)), atom(F), B \== none, \+ catch(ccl_gattr_of(Ret, weak), _, fail) ), FBs),   % a weak definition may give way to another unit's
    findall(F, member(F-_, FBs), Fs0), sort(Fs0, Fs),
    findall(c(F, h(B, Hs), Ks, J), ( member(F-b(Ps, B), FBs), ck_ending_callees(B, Fs, Ks1, Ks), ck_hidden_callees(Ks1, Ps, B, Hs), ( ck_expr_jumps(B) -> J = yes ; J = no ) ), Cs),
    nb_setval('$ck_noreturn_fns', Fs), ck_noreturn_rounds(Cs, all), nb_setval('$ck_reach_se', yes), nb_setval('$ck_hidden', []).
%% a round: each function left whose callees lost one of theirs in the round before is asked again
ck_noreturn_rounds(Cs, Lost) :- findall(F, ( member(c(F, h(B, Hs), Ks, J), Cs), ( Lost == all -> true ; ck_sorted_meet(Lost, Ks, [_|_]) ), nb_setval('$ck_hidden', Hs), nb_setval('$ck_reach_se', J), \+ ck_never(B) ), New0), sort(New0, New),
    (   New == [] -> true
    ;   nb_getval('$ck_noreturn_fns', Fs), ck_sorted_less(Fs, New, Fs1), nb_setval('$ck_noreturn_fns', Fs1), findall(c(F, B, Ks, J), ( member(c(F, B, Ks, J), Cs), \+ memberchk(F, New) ), Cs1), ck_noreturn_rounds(Cs1, New) ).
%% ... and a parameter or a local of a function's name is another function (1.6.214; C17 6.2.1/4): over `static void stop(void) { exit(3); }' the call in `void go(void (*stop)(void)) {
%% stop(); }' ended every caller's path, so what the callers held was lost with no word; the rounds know no scope
ck_hidden_callees([], _, _, []) :- !.
ck_hidden_callees(Ks, Ps, B, Hs) :- findall(N, ( ( member(param(_, N), Ps) ; ck_sub_term(V, B), nonvar(V), V = var(N, _, _) ), atom(N) ), Ns0), sort(Ns0, Ns), ck_sorted_meet(Ks, Ns, Hs).
ck_ending_callees(B, Fs, Ks1, Ks) :- findall(K, ( ck_sub_term(X, B), nonvar(X), X = call(id(K), _), atom(K) ), Ks0), sort(Ks0, Ks1), ck_sorted_meet(Ks1, Fs, Ks).
%% two sorted lists: what both hold, and what the first alone holds
ck_sorted_meet([X|Xs], [Y|Ys], Zs) :- !, compare(O, X, Y), ( O = (=) -> Zs = [X|Zs1], ck_sorted_meet(Xs, Ys, Zs1) ; O = (<) -> ck_sorted_meet(Xs, [Y|Ys], Zs) ; ck_sorted_meet([X|Xs], Ys, Zs) ).
ck_sorted_meet(_, _, []).
ck_sorted_less([X|Xs], [Y|Ys], Zs) :- !, compare(O, X, Y), ( O = (=) -> ck_sorted_less(Xs, Ys, Zs) ; O = (<) -> Zs = [X|Zs1], ck_sorted_less(Xs, [Y|Ys], Zs1) ; ck_sorted_less([X|Xs], Ys, Zs) ).
ck_sorted_less(Xs, _, Xs).
%% S ends no path: neither its end nor a return, a break or a continue that leaves it is reached
ck_never(S) :- ck_reach_body(S, r(no, no, no, no)).
%% ... and the end alone, whatever returns: a loop to clang's rules (ck_cl_ends/1)
ck_unended(S) :- ck_reach_body(S, r(no, _, _, _)).
ck_reach_body(S, R) :- ( nb_current('$ck_reach_ls', Ls0) -> true ; Ls0 = [] ), ( ck_reach_rounds(S, [], R0) -> nb_setval('$ck_reach_ls', Ls0), R = R0 ; nb_setval('$ck_reach_ls', Ls0), fail ).
ck_reach_rounds(S, Ls, R) :- nb_setval('$ck_reach_ls', Ls), ck_reach(S, no, yes, Out, a(no, no, no, []), a(B, C, Rt, Gs0)), sort(Gs0, Gs),
    ( subtract(Gs, Ls, []) -> R = r(Out, B, C, Rt) ; append(Gs, Ls, Ls1), sort(Ls1, Ls2), ck_reach_rounds(S, Ls2, R) ).
%% ck_reach(+S, +Sw, +In, -Out, +A0, -A): Sw whether the switch around it is reached; A the breaks, the continues, the returns and
%% the gotos' labels that a path reaches
ck_reach(S, _, In, In, A, A) :- \+ compound(S), !.
ck_reach(block(Is), Sw, In, Out, A0, A) :- !, ck_reach_list(Is, Sw, In, Out, A0, A).
ck_reach('$splice'(Is), Sw, In, Out, A0, A) :- !, ck_reach_list(Is, Sw, In, Out, A0, A).
ck_reach(expr(_, E), _, In, Out, A0, A) :- !, ck_reach_expr(E, In, Out, A0, A).
ck_reach(return(_), _, In, no, A0, A) :- !, ck_reach_note(In, ret, A0, A).
ck_reach(return(_, E), _, In, no, A0, A) :- !, ck_reach_expr(E, In, M, A0, A1), ck_reach_note(M, ret, A1, A).
ck_reach(break(_), _, In, no, A0, A) :- !, ck_reach_note(In, brk, A0, A).
ck_reach(continue(_), _, In, no, A0, A) :- !, ck_reach_note(In, cont, A0, A).
ck_reach(goto(_, L), _, In, no, A0, A) :- !, ck_reach_note(In, to(L), A0, A).
ck_reach(igoto(_, _), _, In, no, A0, A) :- !, ck_reach_note(In, ret, A0, A).   % a computed goto: any label's, taken for a return
ck_reach(label(_, L, S), Sw, In, Out, A0, A) :- !, ( In == no, nb_getval('$ck_reach_ls', Ls), memberchk(L, Ls) -> In1 = yes ; In1 = In ), ck_reach(S, Sw, In1, Out, A0, A).
ck_reach(case(_, _, S), Sw, In, Out, A0, A) :- !, ck_reach_or(In, Sw, In1), ck_reach(S, Sw, In1, Out, A0, A).
ck_reach(default(_, S), Sw, In, Out, A0, A) :- !, ck_reach_or(In, Sw, In1), ck_reach(S, Sw, In1, Out, A0, A).
ck_reach(if(_, C, T, E), Sw, In, Out, A0, A) :- !, ck_reach_expr(C, In, M, A0, A1), ck_reach(T, Sw, M, O1, A1, A2), ck_reach(E, Sw, M, O2, A2, A), ck_reach_or(O1, O2, Out).   % an `if' with no `else' has `none', whose end is its start's
ck_reach(ifce(_, _, RT), Sw, In, Out, A0, A) :- !, ck_reach(RT, Sw, In, Out, A0, A).
ck_reach(while(_, C, S), Sw, In, Out, A0, A) :- !, ck_reach_expr(C, In, M, A0, A1), ck_loop_ends(C, Ends), ck_reach_loop(S, Sw, Ends, M, Out, A1, A).
ck_reach(for(_, _, C, _, S), Sw, In, Out, A0, A) :- !, ck_loop_ends(C, Ends), ck_reach_loop(S, Sw, Ends, In, Out, A0, A).
ck_reach(for_each(_, _, _, S), Sw, In, Out, A0, A) :- !, ck_reach_loop(S, Sw, cond, In, Out, A0, A).
ck_reach(do(_, S, C), Sw, In, Out, A0, A) :- !, ck_loop_ends(C, Ends), ck_reach_pass(S, Sw, In, Back, Brk, A0, A), ( Ends == never -> Out = Brk ; ck_reach_or(Back, Brk, Out) ).
ck_reach(switch(_, E, S), _, In, Out, a(B0, C0, R0, G0), a(B0, C, R, G)) :- !, ck_reach_expr(E, In, M, a(no, C0, R0, G0), A1),
    ( S = block(Is) -> true ; Is = [S] ), ck_reach_list(Is, M, no, O1, A1, a(B, C, R, G)), ck_case_flat(Is, Fl), ( memberchk(default(_, _), Fl) -> O2 = no ; O2 = M ),
    ck_reach_or(O1, B, O3), ck_reach_or(O3, O2, Out).   % left by its body's end, a break, and with no `default' by a value that no label takes
ck_reach(try(_, B, [catch(terminate, _)]), Sw, In, Out, A0, A) :- !, ck_reach(B, Sw, In, Out, A0, A).   % a noexcept function's guard
ck_reach(try(_, B, Cs), Sw, In, Out, A0, A) :- !, ck_reach(B, Sw, In, O1, A0, A1), ck_reach_catches(Cs, Sw, In, O1, Out, A1, A).
ck_reach(defer(_, _, _), _, In, In, A, A) :- !.   % run where its scope ends, by no path of its own
ck_reach(eh_cleanup(_, _), _, In, In, A, A) :- !.
ck_reach(eh_drop(_, _), _, In, In, A, A) :- !.
ck_reach(gnu_asm(_, ext(_, _, _, _, _, Ls)), _, In, In, A0, A) :- !, ck_reach_tos(Ls, In, A0, A).   % `asm goto''s labels, and its end
ck_reach(declaration(_, _, _, Vs), _, In, Out, A0, A) :- is_list(Vs), !, ck_reach_vars(Vs, In, Out, A0, A).
ck_reach(S, _, In, In, A0, A) :- functor(S, F, _), ( sub_atom(F, 0, _, _, coro_) -> ck_reach_note(In, ret, A0, A) ; ck_reach_inner(S, In, A0, A) ).
ck_reach_list([], _, In, In, A, A).
ck_reach_list([S|Ss], Sw, In, Out, A0, A) :- ck_reach(S, Sw, In, M, A0, A1), ck_reach_list(Ss, Sw, M, Out, A1, A).
ck_reach_catches([], _, _, O, O, A, A).
ck_reach_catches([C|Cs], Sw, In, O0, O, A0, A) :- C =.. [_|As], last(As, B), ck_reach(B, Sw, In, O1, A0, A1), ck_reach_or(O0, O1, O2), ck_reach_catches(Cs, Sw, In, O2, O, A1, A).
ck_reach_vars([], In, In, A, A).
ck_reach_vars([V|Vs], In, Out, A0, A) :- ( V = var(_, _, I) -> ck_reach_expr(I, In, M, A0, A1) ; M = In, A1 = A0 ), ck_reach_vars(Vs, M, Out, A1, A).
%% a loop whose test comes first: left where its condition may fail, before a pass or after one, and by its breaks
ck_reach_loop(S, Sw, Ends, In, Out, A0, A) :- ( Ends == once -> In1 = no ; In1 = In ), ck_reach_pass(S, Sw, In1, Back, Brk, A0, A),
    ( Ends == never -> Out = Brk ; ck_reach_or(In, Back, O1), ck_reach_or(O1, Brk, Out) ).
%% its body: entered from the loop's start or from its own end, where a label in it is what a goto reaches
ck_reach_pass(S, Sw, In, Back, Brk, a(B0, C0, R0, G0), a(B0, C0, R, G)) :- ck_reach(S, Sw, In, O, a(no, no, R0, G0), a(B1, C1, R1, G1)), ck_reach_or(O, C1, Back1),
    ( In == no, Back1 == yes -> ck_reach(S, Sw, yes, O2, a(no, no, R1, G1), a(B2, C2, R, G)), ck_reach_or(O2, C2, Back), ck_reach_or(B1, B2, Brk) ; Back = Back1, Brk = B1, R = R1, G = G1 ).
%% an expression: a call that does not return ends its path; a statement expression that holds a jump or a label of its own is
%% taken for a return (ck_reach_inner/4)
ck_reach_expr(E, In, Out, A0, A) :- ( E \== none, ck_noreturn_call(E) -> Out = no ; Out = In ), ck_reach_inner(E, In, A0, A).
ck_reach_inner(_, _, A, A) :- nb_current('$ck_reach_se', no), !.   % a body with none, asked once (ck_noreturn_fns/1)
ck_reach_inner(E, _, A0, A) :- ( ck_expr_jumps(E) -> ck_reach_note(yes, ret, A0, A) ; A = A0 ).
ck_expr_jumps(E) :- ck_sub_term(X, E), nonvar(X), X = stmt_expr(S), ck_sub_term(Y, S), compound(Y), functor(Y, F, N), ck_jumping_form(F, N), !.
ck_jumping_form(return, 1).
ck_jumping_form(return, 2).
ck_jumping_form(goto, 2).
ck_jumping_form(igoto, 2).
ck_jumping_form(label, 3).
ck_jumping_form(break, 1).
ck_jumping_form(continue, 1).
ck_reach_tos([], _, A, A).
ck_reach_tos([L|Ls], In, A0, A) :- ck_reach_note(In, to(L), A0, A1), ck_reach_tos(Ls, In, A1, A).
ck_reach_or(A, B, C) :- ( A == yes -> C = yes ; C = B ).
ck_reach_note(no, _, A, A) :- !.
ck_reach_note(_, brk, a(_, C, R, G), a(yes, C, R, G)).
ck_reach_note(_, cont, a(B, _, R, G), a(B, yes, R, G)).
ck_reach_note(_, ret, a(B, C, _, G), a(B, C, yes, G)).
ck_reach_note(_, to(L), a(B, C, R, G), a(B, C, R, [L|G])).
%% a break or a continue in S that leaves S: none that a loop of S catches, nor a break that a switch of S catches
ck_free_jump(break(_), break) :- !.
ck_free_jump(continue(_), continue) :- !.
ck_free_jump(T, J) :- compound(T), \+ ck_jump_catcher(T, J), T =.. [_|As], member(A, As), ck_free_jump(A, J), !.
ck_jump_catcher(while(_, _, _), _).
ck_jump_catcher(do(_, _, _), _).
ck_jump_catcher(for(_, _, _, _, _), _).
ck_jump_catcher(for_each(_, _, _, _), _).
ck_jump_catcher(switch(_, _, _), break).
%% a switch's label in a statement, none of a switch in it
ck_inner_label(T) :- compound(T), ( T = case(_, _, _) -> true ; T = default(_, _) -> true ; T = switch(_, _, _) -> fail ; T =.. [_|As], member(A, As), ck_inner_label(A) ), !.
%% ... the object that a flagged drop ends: an instance's, a struct's that holds ones or a class's, its drop called over its address
ck_flag_drop(block(Is), V) :- !, append(_, [S], Is), ck_flag_drop(S, V).
ck_flag_drop(expr(_, call(id(D), [addr(id(V))])), V) :- atom(V), atom(D), ( ck_dtor_class(D, _) -> true ; catch(ccl_declared(V, T), _, fail), ck_type_drop(T, D) ).   % ... or a class's destructor
%% AN OBJECT'S DROP AT AN EXIT (0.262; library(ccl_syntax)'s ccl_autodrop_decl/2): the drop of V ran, so V's own fields
%% are gone, each live, null, moved or partial -- a move left it null behind (the lowering's `move'), and the drop frees
%% what is there -- and what borrowed them dangles; an unset one is garbage, refused
ck_autodrop(_, dead, dead) :- !.
ck_autodrop(V, St0, St) :-
    ( ck_own_under(St0, V, Fs) -> true ; Fs = [] ),
    ( member(F, Fs), ck_state(St0, F, unset) -> ck_fail(owner_unset, F, drop(V)) ; true ),
    ck_set_all(St0, Fs, moved, St1), ck_dangle_all(St1, Fs, St).
%% an AUTODROPPED object (0.262): one whose drop is a defer of a frame of the walk -- the innermost frame that holds the
%% name, or a field of it, decides (a later object of the name in an inner block hides the outer one)
ck_autodropped(st(Frs), R) :- atom(R), ck_autodropped_(Frs, R).
ck_autodropped_([fr(Os, Ds)|Frs], R) :- ( memberchk('$autodrop'(_, R), Ds) -> true ; ck_frame_holds(Os, R) -> fail ; ck_autodropped_(Frs, R) ).
ck_frame_holds(Os, R) :- member(K-_, Os), atom(K), ck_key_of(K, R), !.
%% A CALL'S VALUE THAT HAS A DROP AND NO NAME (0.262): thrown away by an expression statement or a cast to void, or a
%% member read off it, it would leak, since nothing drops a temporary yet: refused, `dropped_temporary'
ck_dropped_value(cast(_, E)) :- !, ck_dropped_value(E).
ck_dropped_value(call(F, _)) :- ck_ref_result(F), !, fail.   % ... nor one that a call's reference names, `same(u).v[0]' over `const bag &same(const bag &)' (1.6.214)
ck_dropped_value(call(F, As)) :- catch(ccl_type_of(call(F, As), T), _, fail), T \== unknown, ck_type_drop(T, _).
ck_dropped_value(compound_lit(T, _)) :- ck_type_drop(T, _).   % ... and a compound literal's object (1.6.214), which its block's end does not drop
ck_ref_result(F) :- ccl_lang(cpp), ( F = id(N), atom(N), catch(ccl_declared(N, fn(R0, _, _)), _, fail) -> R = R0 ; catch(ccl_type_of(F, T0), _, fail), T0 \== unknown, catch(ir_callee_fn(T0, R, _), _, fail) ), ( R = ref(_, _) ; R = rref(_, _) ), !.
%% NEW MEMORY THROWN AWAY (0.309; found by the probes of <memory.pl>, whose `release(p);' leaked its object): a call that
%% gives new memory for certain -- an allocator of the C library by its name, C++'s new through the library's allocation
%% function (ck_lib_allocation/1), a call whose declared result is
%% an own pointer (ccllib's release, the program's own function) -- whose value an expression statement, a cast to void,
%% a comma's left operand, a statement's conditional or a for's first or third clause throws away, leaks its block:
%% refused, `dropped_memory'. A call whose pointer the check takes for new memory only where a plain local holds it
%% (`fgets', `getcwd', `strtok') is not refused thrown away: its result is often its argument, or the library's
ck_dropped_memory(cast(_, E), D) :- !, ck_dropped_memory(E, D).
ck_dropped_memory(comma(A, B), D) :- !, ( ck_dropped_memory(A, D) -> true ; ck_dropped_memory(B, D) ).
ck_dropped_memory(cond(_, A, B), D) :- !, ( ck_dropped_memory(A, D) -> true ; ck_dropped_memory(B, D) ).
ck_dropped_memory(stmt_expr(block(Ss)), D) :- last(Ss, expr(_, id(P))), member(declaration(_, _, _, Vs), Ss), member(var(P, _, I), Vs),
    ck_new_memory_call(I), !, D = I.   % a statement expression whose value is a local made of new memory: C++'s new-expression that initializes, the clone macro's copy
ck_dropped_memory(E, E) :- ck_new_memory_call(E).
ck_new_memory_call(call(id(F), _)) :- atom(F), ck_allocator(F), !.
ck_new_memory_call(call(F, As)) :- catch(ccl_type_of(call(F, As), T), _, fail), T \== unknown, ck_own_type(T), !.
ck_new_memory_call(new(_, _)) :- !.
ck_new_memory_call(new_array(_, _)) :- !.
ck_new_memory_call(alloc(_, _, call(id(F), _))) :- atom(F), ck_lib_allocation(F).
ck_allocator(F) :- atom_concat('__builtin_', G, F), !, ck_allocator(G).
ck_allocator(F) :- memberchk(F, [malloc, calloc, realloc, aligned_alloc, strdup, strndup, '_mm_malloc']), \+ ( ccl_lang(c), \+ catch(ccl_declared(F, _), _, fail) ).   % in C ONE THAT SOMETHING DECLARES (1.6.73): `malloc();' that nothing declares was the safe part's `new memory given no owner', where clang names the library function -- the lowering's words come first
%% C++'s new-expression is new memory where its allocation function is the library's global one ([new.delete.single],
%% [new.delete.array]): `_Znwm', `_Znam' and their nothrow and aligned forms, the placement forms of a pointer (`...Pv')
%% apart. The program's own placement function and a class's own operator new give a block that may be its arena's or its
%% pool's: `new (ar) S(-1);' over `operator new(size_t, Arena &) tie a' was refused, the nets' finding of 0.309 over
%% test/cpp/run/placealloc.cpp
ck_lib_allocation(F) :- ( sub_atom(F, 0, 4, _, '_Znw') ; sub_atom(F, 0, 4, _, '_Zna') ), \+ sub_atom(F, _, 2, 0, 'Pv').
ck_dropped_name(call(id(F), _), F) :- atom(F), !.
ck_dropped_name(alloc(_, _, _), new) :- !.
ck_dropped_name(new(_, _), new) :- !.
ck_dropped_name(new_array(_, _), 'new[]') :- !.
ck_dropped_name(_, memory).
ck_asm_ops([], St, St).
ck_asm_ops([op(_, _, E)|Os], St0, St) :- ck_expr(E, St0, St1), ck_asm_ops(Os, St1, St).
ck_asm_outs([]).
ck_asm_outs([op(_, _, E)|Os]) :-
    (   catch(ccl_type_of(E, T), _, fail), T \== unknown, catch(ck_carries_type(T), _, fail)
    ->  nb_getval('$ck_fn', Fn), nb_getval('$ck_line', L), throw(error(not_lowered(asm_pointer_output), where(Fn, line(L))))
    ;   ck_asm_outs(Os) ).
ck_asm_gotos([], _, _).
ck_asm_gotos([Lb|Ls], L, St) :- ck_goto(Lb, L, St), ck_asm_gotos(Ls, L, St).
ck_catches([], _, St, St).
%% A TERMINATE HANDLER ENDS THE PATH (0.267): std::terminate does not return, so what the handler's entry held reaches no
%% later statement -- it was merged after the try, and a noexcept function's guard (cpp_nx_wrap) gave its body's entry
%% state to the function's end: `void vector_int_drop(vector_int *v) { free(v->data); }' in C++ left `v->data' live there
ck_catches([catch(terminate, _)|Cs], St0, Acc, St) :- !, ck_catches(Cs, St0, Acc, St).
ck_catches([catch(K, B)|Cs], St0, Acc, St) :- K == any, !, ck_stmt(B, St0, S1), ck_merge(Acc, S1, Acc1), ck_catches(Cs, St0, Acc1, St).
%% A HANDLER'S PARAMETER HAS A FRAME OF ITS OWN, in the state as in the symbol table (0.201): the two are pushed together,
%% and a defer of a frame outside the handler that an exit from inside it runs -- a `return' in the handler over a local's
%% destructor -- names its local by the symbol table's frame, which the state did not have: the check failed with no word.
ck_catches([catch(_, T, N, B)|Cs], St0, Acc, St) :- ccl_scope_push, ck_bpath_push, ( St0 = st(_) -> ck_push(St0, St0a) ; St0a = St0 ), ( N == anon -> true ; ccl_declare(N, T) ),
    ck_stmt(B, St0a, S0), ( St0 = st(_) -> ck_scope_end(S0, S1) ; S1 = S0 ), ck_bpath_pop, ccl_scope_pop, ck_merge(Acc, S1, Acc1), ck_catches(Cs, St0, Acc1, St).
%% a null test on an owner refines it: `if (!p)', `if (p == NULL)' make p null
%% on the then path, `if (p)', `if (p != NULL)' on the else path -- and its
%% own fields with it, there being nothing behind a null
ck_refine(C, St, StThen, StElse) :- St = st(_), ck_setjmp_test(C, N, RT, RE), !, ck_sj_road(RT, N, St, StThen), ck_sj_road(RE, N, St, StElse).   % a setjmp's value tested: the two returns' roads (1.6.126, 1.6.214)
ck_refine(C, St, StThen, StElse) :- St = st(_), ck_out_test(C, X, RT, RE), ck_out_result_of(X, St, FINs), !,   % an allocating call's result tested (1.6.128): the test's own refinement, then the pointers'
    ck_refine_null(C, St, T0, E0), ck_out_refine(FINs, RT, St, T0, StThen), ck_out_refine(FINs, RE, St, E0, StElse).
ck_refine(C, St, StThen, StElse) :- St = st(_), ck_logical(C), !, ck_refine_logical(C, St, StThen, StElse).
ck_refine(C, St, StThen, StElse) :- ck_refine_null(C, St, StThen, StElse).
%% ... a loop's condition over && and ||, by the state after it (1.6.214): where an && holds both operands do, and where an || fails neither does
ck_refine_logical(bin('&&', A, B), St, StT, St) :- !, ck_refine(A, St, St1, _), ck_refine(B, St1, StT, _).
ck_refine_logical(bin('||', A, B), St, St, StF) :- !, ck_refine(A, St, _, St1), ck_refine(B, St1, _, StF).
ck_refine_logical(not(C), St, StT, StF) :- !, ck_refine(C, St, StF, StT).
ck_refine_logical(comma(_, B), St, StT, StF) :- ck_refine(B, St, StT, StF).
ck_refine_null(C, St, StThen, StElse) :-
    (   ck_null_test(C, E, Sense) -> ( Sense == null -> ck_set_null(E, St, T0), ck_realloc_refine(E, null, T0, StThen), ck_refine_live(E, St, StElse)
                                       ; ck_refine_live(E, St, StThen), ck_set_null(E, St, F0), ck_realloc_refine(E, null, F0, StElse) )   % realloc's old block by its result's test (1.6.34)
    ;   StThen = St, StElse = St ).
%% ... AND AN OWNER THAT HOLDS A NULL TAKES NO ROAD WHERE ITS TEST FINDS AN OBJECT (1.6.214; C17 6.8.4.1/2): in the first pass of a loop over `own struct sec *l = NULL;' the
%% branch `else if (l && n) { k->next = move(l->kv); l->kv = move(k); }' was `owner used before it was given anything: 'l->kv''; the next pass, whose l may hold one, walks it.
%% None of an owner whose address the function takes, as a lambda that captures it by reference does
ck_refine_live(id(N), St, dead) :- atom(N), ck_state(St, N, null), ck_own_under(St, N, [_|_]), nb_getval('$ck_body0', B), \+ ( ck_sub_term(X, B), nonvar(X), X = addr(E), E == id(N) ), !.
ck_refine_live(E, St, StL) :- ck_realloc_refine(E, live, St, St1), ck_gv_live(E, St1, StL).
ck_null_test(not(E), E, null) :- !.
ck_null_test(bin('==', E, N), E, null) :- ck_null(N), !.
ck_null_test(bin('==', N, E), E, null) :- ck_null(N), !.
ck_null_test(bin('!=', E, N), E, live) :- ck_null(N), !.
ck_null_test(bin('!=', N, E), E, live) :- ck_null(N), !.
ck_null_test(bin('==', E, N), E, null) :- ck_minus_one(N), !.   % A HANDLE'S FAILURE VALUE `(T)-1' (1.6.97): iconv_open's `(iconv_t)-1', mmap's MAP_FAILED,
ck_null_test(bin('==', N, E), E, null) :- ck_minus_one(N), !.   % shmat's `(void *)-1' -- tested as a null is; `if (cd == (iconv_t)-1) return 1;' was
ck_null_test(bin('!=', E, N), E, live) :- ck_minus_one(N), !.   % `plain pointer not consumed' at the return
ck_null_test(bin('!=', N, E), E, live) :- ck_minus_one(N), !.
ck_null_test(E, E, live) :- ( E = id(_) ; E = member(_, _) ; E = arrow(_, _) ; E = assign('=', _, _) ), !.
ck_null_test(deref(id(P)), deref(id(P)), live) :- atom(P), ck_released(P), !.   % a releaser's `if (*p)' (1.6.126)
%% THE NULL TEST OF AN ASSIGNMENT TESTS ITS LEFT OPERAND (1.6.34; C17 6.5.16/3: its value is the left operand's after
%% the assignment): `if ((q = malloc(n)) == NULL) return 1;' was `plain pointer not consumed: 'q'' at the return
%% a plain local that a copy of a pointer with no memory left `null' is no owner (1.6.214): in a loop's second pass `t = q->next; q = t;' gave q the borrow that
%% an owner may not take
ck_plain_null(St, id(N)) :- atom(N), ck_state(St, N, null), ck_local_type(N, T), \+ ck_own_type(T), ck_is_pointer_type(T).
ck_set_null(assign('=', L, _), St0, St) :- !, ck_set_null(L, St0, St).
ck_set_null(E, St0, St) :-
    (   ck_path(E, K), ck_state(St0, K, S), memberchk(S, [live, partial]) -> ck_own_under(St0, K, Ks), ck_set_all(St0, [K|Ks], null, St)
    ;   E = member(_, _), nb_getval('$ck_unions', [_|_]), ck_un_place(E, UK, M), ck_state(St0, UK, un(live, M)) -> ck_set(St0, UK, none, St)   % a union's own member found null (1.6.214)
    ;   E = id(N), atom(N), ck_state(St0, N, loose) -> ck_set(St0, N, none, St)   % A LOOSE POINTER THAT IS NULL HOLDS NOTHING (0.290; below), AND IS NO OWNER (1.6.18)
    ;   E = id(N), atom(N), ck_state(St0, N, borrow(P)), ck_exact_copy(St0, N, P), ck_state(St0, P, loose) -> ck_set(St0, P, none, St)   % ... and so does the pointer that it is a copy of (1.6.126, ck_exact_copy/3)
    ;   ck_gv_null(E, St0, St) ).
%% ... AND A NULL TEST ON A PLAIN POINTER THAT HOLDS NEW MEMORY (0.290): `FILE *f = fopen(...); if (f == NULL) return -1;
%% fclose(f);' -- the README's own lines -- was `plain pointer not consumed: 'f'' at the return, since the test refined
%% an owner and no loose pointer. On the path where it is null it holds nothing to give back; where the paths join, null
%% on one and loose on the other is loose (ck_merge_state/3), so `if (!p) puts("none");' with no free after it is still
%% refused
ck_stmts([], St, St).
ck_stmts([S|Ss], St0, St) :- ck_stmt(S, St0, St1), ck_try_whole(S, St0, St1), ck_async_points(St1), ck_stmts(Ss, St1, St).
%% the states a try's handlers may be entered from: one record a try open, `t(Depth, States)' in `'$ck_trys'', each state
%% where its body may throw cut to the try's frames (a state is st(Frames), the innermost frame first): AT EACH CALL THAT MAY
%% THROW, its arguments taken (ck_throw_point/2; 1.6.214), and around a statement with a call that no such point is asked of
%% (ck_try_whole/3). The state before every statement was one: `delete[] p;' at a body's end, whose handler deletes p too,
%% was a use after free, and `delete p; throw 5;' a pointer not consumed. A body that throws nowhere has the entry's state
ck_try_body(Body, St0, StB, St0) :- St0 \= st(_), !, ck_stmt(Body, St0, StB).   % a try on an ended path
ck_try_body(Body, St0, StB, StH) :- St0 = st(Fs0), length(Fs0, D), nb_getval('$ck_trys', Ts0), nb_setval('$ck_trys', [t(D, [])|Ts0]),
    (   catch(ck_stmt(Body, St0, StB), E, ( nb_setval('$ck_trys', Ts0), throw(E) ))
    ->  nb_getval('$ck_trys', [t(_, Rec)|_]), nb_setval('$ck_trys', Ts0), ( Rec == [] -> StH = St0 ; ck_merge_all(Rec, StH) )
    ;   nb_setval('$ck_trys', Ts0), fail ).
ck_try_note(st(Fs)) :- nb_current('$ck_trys', [_|_]), !, nb_getval('$ck_trys', Ts0), length(Fs, N), ck_try_note_(Ts0, Fs, N, Ts), nb_setval('$ck_trys', Ts).
ck_try_note(_).
ck_try_whole(S, St0, St) :- nb_current('$ck_trys', [_|_]), ck_unasked_throw(S), !, ck_try_note(St0), ck_try_note(St).
ck_try_whole(_, _, _).
%% a call that the check walks as something else, a class's implicit copy as an assignment: no throw point
%% (a block's statements are asked by themselves)
ck_unasked_throw(T) :- \+ compound(T), !, fail.
ck_unasked_throw(block(_)) :- !, fail.
ck_unasked_throw(dyncast_ref(_, _, _, _)) :- !.
ck_unasked_throw(call(id(F), _)) :- atom(F), ck_implicit_assign_fn(F), ck_may_throw(id(F)), !.
ck_unasked_throw(T) :- arg(_, T, A), ck_unasked_throw(A), !.
ck_try_note_([], _, _, []).
ck_try_note_([t(D, R)|Ts], Fs, N, [t(D, R1)|Ts1]) :- K is N - D, ( K >= 0, length(Pre, K), append(Pre, P, Fs) -> R1 = [st(P)|R] ; R1 = R ), ck_try_note_(Ts, Fs, N, Ts1).

ck_switch_items([], _, St, St).
ck_switch_items([case(_, E, S)|Is], Entry, St0, St) :- !, ck_label_entry(Entry, E, E0), ck_merge(St0, E0, St1), ck_switch_items([S|Is], Entry, St1, St).
ck_switch_items([default(_, S)|Is], Entry, St0, St) :- !, ck_label_entry(Entry, default, E0), ck_merge(St0, E0, St1), ck_switch_items([S|Is], Entry, St1, St).
ck_switch_items([S|Is], Entry, St0, St) :- ck_stmt(S, St0, St1), ck_switch_items(Is, Entry, St1, St).
%% A SWITCH OVER A SETJMP'S VALUE (1.6.129; C17 7.13.1.1/4 allows it as the controlling expression of a selection statement):
%% `case 0' is the road of the first return, which holds the call's own state, and every other label, `default' among
%% them, the road of a jump's return, which holds the jumps' states of the volatile locals (ck_sj_road/4, 1.6.126), as
%% the two roads of `if (setjmp(e))' do (ck_refine/4); a value that no label takes is a jump's. `switch (setjmp(env)) { case 0: buf =
%% malloc(10); work(1); free(buf); return 0; default: free(buf); return 1; }' over a volatile buf joined the two on
%% every road, and its first road freed what the setjmp saw. WITH NO `case 0' (1.6.214) each label of another number is a jump's
%% road all the same, and `default', or no label, takes both: `switch (setjmp(env)) { case 1: free(buf); return 0; default: break; }' was
%% `plain pointer not consumed'. The value may stand in a local that the setjmp's result is the one write of (ck_setjmp_value/2)
ck_switch_entry(E, Is, St1, _, sj(First, Second, Rest), Rest) :- St1 = st(_), ck_setjmp_value(E, N), !,
    ck_sj_road(first, N, St1, St1a), ck_sj_road(second, N, St1, St1b), ck_push(St1a, First), ck_push(St1b, Second), ( ck_case_zero(Is) -> Rest = Second ; ck_push(St1, Rest) ).
ck_switch_entry(_, _, _, St2, St2, St2).
ck_label_entry(sj(First, Second, Rest), V, E0) :- !, ( V \== default, ck_zero(V) -> E0 = First ; V \== default, catch(ccl_const_eval(V, X), _, fail), integer(X), X =\= 0 -> E0 = Second ; E0 = Rest ).
ck_label_entry(Entry, _, Entry).
ck_case_zero(Fl) :- member(case(_, V, _), Fl), ck_zero(V), !.
%% A SWITCH'S LABEL IN A STATEMENT NESTED IN ITS BODY (1.6.196; C17 6.8.4.2/2-3 and 6.8.1/2, [stmt.switch]/4: a label belongs to
%% the closest switch around it, whatever statements stand between them): Duff's device, `switch (c % 4) { case 0: do { n++; case 3:
%% n++; ... } while (--k > 0); }', and `if (0) { case 1: ... }' lost each such label, in the lowering and here, with no word,
%% and the program did what no case said. ck_case_flat/2 gives the labels of a switch's body in the order of the text, each
%% with no statement; the switch's jump to one that is not at its body's own level is an edge as a forward goto's is
%% ('$ck_fwd', ck_label_in/4), so that the blocks that it enters, the declarations that it jumps past and the loops that it
%% enters are followed as a goto's are; '$ck_sw' names the switches open, since two of them may hold one label
ck_case_flat(Is, Fl) :- findall(X, ck_own_label(Is, X), Fl).
ck_own_label(T, X) :- compound(T),
    (   T = case(L, E, S) -> ( X = case(L, E, empty) ; ck_own_label(S, X) )
    ;   T = default(L, S) -> ( X = default(L, empty) ; ck_own_label(S, X) )
    ;   T = switch(_, _, _) -> fail
    ;   arg(_, T, A), ck_own_label(A, X) ).
%% ... those of the nested statements alone
ck_nested_label(Is, X) :- member(I, Is), ck_past_labels(I, S), ck_own_label(S, X).
ck_past_labels(case(_, _, S0), S) :- !, ck_past_labels(S0, S).
ck_past_labels(default(_, S0), S) :- !, ck_past_labels(S0, S).
ck_past_labels(S, S).
ck_case_edges(Is, Entry) :- findall(X, ck_nested_label(Is, X), Xs), ( nb_current('$ck_sw', Sw) -> true ; Sw = [] ),
    ( nb_current('$ck_bid', B) -> true ; B = 0 ), nb_setval('$ck_sw', [B|Sw]), ck_bpath_root(GP), ck_case_edges_(Xs, B, GP, Entry).
ck_case_edges_([], _, _, _).
ck_case_edges_([X|Xs], B, GP, Entry) :- ( X = case(L, V, _) -> true ; X = default(L, _), V = default ), ck_label_entry(Entry, V, E0),
    ck_fwd_put('$case'(B, L, V), g('$case'(B, L, V), E0, GP, L)), ck_case_edges_(Xs, B, GP, Entry).
ck_case_in(L, V, St0, St) :- nb_current('$ck_sw', [B|_]), ccl_nm_get('$ck_fwds', '$case'(B, L, V), [_|_]), !, ck_label_in('$case'(B, L, V), L, St0, St).
ck_case_in(_, _, St, St).
%% A CASE LABEL AFTER A DEFER OF THE SWITCH'S OWN BLOCK (0.262), or of a block in it (1.6.25) -- a `defer', an object's drop, a C++ local's destructor
%% -- is refused, `goto_over_defer': the jump from the switch passes the defer, which runs at the block's end all the
%% same, over an object never set (C++'s [stmt.dcl]/3, "jump bypasses variable initialization")
ck_switch_defers([], _).
ck_switch_defers([I|Is], Seen) :- ( I = case(L, E, S) ; I = default(L, S), E = default ), !,
    ( Seen == yes -> ck_line(L), ck_case_label(E, N), ck_fail(goto_over_defer, N, I) ; Seen == clang -> ck_jump_bypass_fail(switch, L) ; true ), ck_switch_defers([S|Is], Seen).
ck_switch_defers([defer(_, Tag, _)|Is], Seen0) :- !, ( ck_jumpless_defer(Tag), Seen0 \== yes -> Seen = clang ; Seen = yes ), ck_switch_defers(Is, Seen).   % a cleanup's or a destructor's, clang's words (1.6.25)
ck_switch_defers([declaration(_, Sto, _, Vs)|Is], Seen0) :- ck_initialized_local(Sto, Vs), !, ( Seen0 == yes -> Seen = yes ; Seen = clang ), ck_switch_defers(Is, Seen).   % C++: an initialization (1.6.25)
ck_switch_defers(['$splice'(Ss)|Is], Seen) :- !, append(Ss, Is, Is1), ck_switch_defers(Is1, Seen).   % C23's declaration after a label, and its object's drop
ck_switch_defers([block(Bs)|Is], Seen) :- is_list(Bs), !, ck_switch_defers(Bs, Seen), ck_switch_defers(Is, Seen).   % A NESTED BLOCK'S CASE LABEL after its block's defer (1.6.25): `case 1: { D d; case 2: ...}' was built, a jump past d's construction; the block's defers end with it
ck_switch_defers([S|Is], Seen) :- S \= switch(_, _, _), ccl_stmt_kids(S, Ks), !, ( member(K, Ks), ck_switch_defers([K], Seen), fail ; true ), ck_switch_defers(Is, Seen).   % ... and one in a loop, a branch or a labeled statement (1.6.196)
ck_switch_defers([_|Is], Seen) :- ck_switch_defers(Is, Seen).
ck_case_label(default, default) :- !.
ck_case_label(E, N) :- ( E = int(V) -> true ; E = chr(V) -> true ; V = '...' ), atomic_list_concat([case, ' ', V], N).

%% ---- declarations -----------------------------------------------------------------------
%% every local joins the symbol table (the types of paths come from it); an own
%% pointer is an owner from here, unset until given something, its own fields
%% unset too; a struct by value with own fields owns them; the tied fields are
%% declared with them; then the variable's own tie; a plain pointer given an
%% owner's value is a borrow, given a value with no owner behind it a warning
ck_decls([], St, St).
ck_decls([var(N, T0, Init0)|Vs], St00, St) :-
    ck_shadow_outer(St00, N, St0),   % the outer states under the name hidden in this frame (0.297)
    ck_ref_decl(N, T0, Init0, T, Init), ck_ref_value_init(T0, T, Init0, Init, St0, St0w),
    ccl_declare(N, T), ck_note_arrlocal(N, T), ck_dd_note(N, T, Init0), ck_type_rules(N, T, var(N, Init)),
    ck_slot_static(N, T, Slots), ( Slots == yes -> Fs = [] ; ck_var_fields(N, T, Fs) ), ( ck_static_object(N, T) -> FS = live, nb_getval('$ck_borrowed', Bw0), append(Fs, Bw0, Bw), nb_setval('$ck_borrowed', Bw) ; FS = unset ), ck_states(Fs, FS, FOs),
    ck_declare_all(St0w, FOs, St1), ck_field_ties(N, T, St1, St2, Ts), ck_anchor_addrs(Init, St2, St3a), ck_local_slots(N, T, St3a, St3),
    (   ck_own_array_type(T)
    ->  ck_note_array(N),
        (   Init = init(Items) -> ck_declare(St3, N, array, St5), ck_init_slots(Items, T, N, St5, St6)
        ;   Init == none, ck_is_static(N) -> ck_declare(St3, N, array, St6)   % static storage is zero at birth (0.307; C17 6.7.9/10)
        ;   ck_fail(array_unset, N, var(N, Init)) )
    ;   ck_own_type(T), ck_is_pointer_type(T), ck_is_static(N), ( Init == none ; ck_null(Init) )
    ->  ck_declare(St3, N, array, St6), ck_note_array(N), ck_note_local_slot(N)   % A STATIC LOCAL OWN POINTER IS AN OWN SLOT OF STATIC STORAGE (1.6.126, ck_static_slot/1; C17 6.7.9/10: null at birth, and what an earlier call left in it after) -- `static own char *last; free(last); last = strdup(s);' was `owner used before it was given anything'
    ;   ck_own_type(T), ck_is_pointer_type(T)
    ->  ck_declare(St3, N, unset, St4), ck_var_tie(N, T, St4, St5),
        ( Init == none -> St6 = St5 ; ck_into_own(N, Init, var(N, Init), St5, St6, _) )
    ;   ( Fs \== [] ; Ts \== [] )
    ->  ck_var_tie(N, T, St3, St5), ( Init == none -> St6 = St5 ; ck_fill(N, T, Init, var(N, Init), St5, St6) )
    ;   ck_var_tie(N, T, St3, St5),
        (   Init == none, T \== T0, Init0 \== none, ck_ref_lent(Init0, St5, LP) -> ck_bind_var(N, LP, var(N, Init0), St5, St6)   % C++: A REFERENCE TO WHAT A TIED CALL LENDS (1.6.214): `node &r = at(s, 0); free(s.v); r.k' was read with no word
        ;   Init == none, T \== T0, Init0 \== none, ck_ref_lib_place(Init0), ck_borrows_from(Init0, St5, BP), BP \== N, ck_short_lived(BP) -> ck_bind_var(N, BP, var(N, Init0), St5, St6)   % ... and to an element that a library object of the function gives, `for (const auto &p : m) return &p;' over a local m (1.6.294)
        ;   Init == none, T \== T0, Init0 \== none, ck_ref_value(Init0), ck_borrowing_type(T), ck_borrows_from(Init0, St5, BP), BP \== N -> ck_bind_var(N, BP, var(N, Init0), St5, St6)   % ... and one that keeps a closure or a callable holds what it holds (1.6.288): `t[0] = [&k](int x) { ... };', whose right side is made first, gave t nothing, and its call after k's block built
        ;   Init == none, T \== T0, Init0 \== none, ck_ref_temporary(Init0) -> ck_declare(St5, N, borrow(N), St6)   % C++: A REFERENCE THAT KEEPS A TEMPORARY IS ITS OBJECT'S NAME (1.6.214; [class.temporary]/6): `const S *e; { const S &r = one(3); e = &r; } e->v' read the temporary after its block
        ;   Init == none -> St6 = St5
        ;   Init = init(Items), ck_ref_record(T), ck_borrows_from(compound_lit(T, Init), St5, BP) -> ( Slots == yes -> SB = none ; SB = N ), ck_init_slots(Items, T, SB, St5, St5b), ( atom(BP), ck_is_local(BP), \+ ck_state(St5b, BP, _) -> ck_anchor_local(BP, St5b, St5c) ; St5c = St5b ), ck_bind_var(N, BP, var(N, Init), St5c, St6)   % a record with a reference member (1.6.294)
        ;   Init = init(Items), ck_view_type(T) -> ck_view_init(N, Items, var(N, Init), St5, St6)   % A VIEW is the borrow of its source (0.295)
        ;   Init = init(Items) -> ( Slots == yes -> SB = none ; SB = N ), ck_init_slots(Items, T, SB, St5, St6)
        ;   ck_expr(Init, St5, St5a),
            (   ck_record_copied(Init, id(N), St5, St5a, St6) -> true   % each member's own borrow (1.6.214)
            ;   ck_ccl_borrowing_obj(N), ck_value_held_(Init, N, St5, St5a, St6) -> true   % a ccllib instance of borrows: what its value held (1.6.153, ck_value_held/5)
            ;   ck_view_type(T), ck_view_copy_source(Init, St5a, P) -> ck_bind_var(N, P, var(N, Init), St5a, St6)   % A VIEW COPIED borrows what its view sees (0.295)
            ;   ck_is_pointer_type(T), \+ ck_declared_tie(N, _), ck_mixed_value(Init, St5a, P) -> ck_declare(St5a, N, mixed(P), St6)   % A CONDITIONAL OF NEW MEMORY AND A BORROW (1.6.139, ck_mixed_value/3)
            ;   ck_borrowing_type(T), ck_borrows_from(Init, St5a, P0) -> ck_complit_key(St5a, P0, St5b, P), ck_bind_var(N, P, var(N, Init), St5b, St6)   % a closure of a reference capture is a borrow of the captured local (0.100)
            ;   ck_is_pointer_type(T), ck_plain_value(St5a, Init, _) -> ck_declare(St5a, N, null, St6)   % A POINTER only (0.100): `int x = n' had made x an owner in the null state, and a closure capturing x by value borrowed it                 % a COPY OF A NULL, OR OF A LOCAL WITH NO OWNERSHIP STATE, IS NULL TO THE CHECK (0.99): `int *q = p' with p null was a fresh value, and q `not consumed'; and its sum with an integer, and of an anchored pointer (0.299, ck_plain_value/3)
            ;   ck_is_pointer_type(T), \+ ck_declared_tie(N, _), ck_static_value(Init) -> ck_static_name(Init, SN), ck_bind_var(N, static(SN), var(N, Init), St5a, St6)   % STATIC STORAGE, a borrow that nothing ends (0.294)
            ;   ck_is_pointer_type(T), \+ ck_declared_tie(N, _), ck_fresh_value(Init), \+ ck_ref_to_place(N, Init) -> ck_declare(St5a, N, loose, St6r), ck_note_realloc(N, Init), ck_ra_plain(N, Init, St5, St6r, St6)
            ;   ck_is_pointer_type(T), ck_null(Init), \+ ck_is_static(N) -> ck_declare(St5a, N, none, St6)   % A PLAIN POINTER DECLARED NULL IS A KEY OF ITS FRAME (1.6.20), a static local's kept as it was, one that holds nothing the check follows: in no frame, a label's join took it for a declaration that a goto jumped over
            ;   ck_no_owner_behind(N, T, Init, var(N, Init)), ck_note_static_copy(N, T, Init), St6 = St5a ) ) ),
    ck_sj_note_result(N, Init0), ck_res_write(id(N), Init0, St6, St7), ( Init0 \== none, ck_is_pointer_type(T) -> ck_far_note(N, Init0, St7, St7a), ( ck_is_ref(N) -> TgI = addr(Init0) ; TgI = Init0 ), ck_tg_note(N, TgI, St7a, St8) ; St8 = St7 ), ck_el_note(N, T, Init0, St8, St9), ck_junk_note(N, T, Init0, St9, St10), ck_fl2_result(N, Init0, St10, St10, St11a), ck_mh_copy(N, Init0, St10, St11a, St11), ck_decls(Vs, St11, St).
%% A PLAIN POINTER THAT NO ROAD GAVE A VALUE IS NOT FREED (1.6.214; C17 6.3.2.1/2, 7.22.3.3/2): `char *p; if (c) p = malloc(4); free(p);' was built, and the run stopped in free. A local declared
%% with no initializer whose address nothing takes has a key, `p.$junk': junk, no road gave it a value, or mj, one road did and the one beside it did not. A free, a realloc and an own parameter of either are
%% refused. The program's own test may tell the roads apart, `if (c) free(p);', so an mj is told no more where a test, a loop or a function that may not return stands after the join, and a junk
%% where a loop or a backward goto begins, whose later pass has the value of the one before (ck_junk_tests/2). In C
ck_junk_note(N, T, none, St0, St) :- St0 = st(_), ccl_lang(c), atom(N), \+ ck_is_static(N), ck_is_pointer_type(T), \+ ck_own_type(T), \+ nb_current('$ck_sj_on', yes), ck_junk_alone(N), !, atom_concat(N, '.$junk', K), nb_setval('$ck_junk_any', yes), ( ck_state(St0, K, _) -> ck_set(St0, K, junk, St) ; ck_declare_under(St0, N, K, junk, St) ).
ck_junk_note(_, _, _, St, St).
ck_junk_alone(N) :- nb_getval('$ck_body0', B), findall(x, ( ck_sub_term(X, B), nonvar(X), ( X = addr(A), A == id(N) ; X = var(N1, _, _), N1 == N ; X = gnu_asm(_, _) ) ), [_]).
ck_junk_set(N, St0, St) :- ( nb_current('$ck_junk_any', yes), atom_concat(N, '.$junk', K), ck_state(St0, K, S), S \== none -> ck_set(St0, K, none, St) ; St = St0 ).
%% what a statement begins with tells the roads apart: the states that it forgets
ck_junk_tests(S, [junk, mj]) :- ( S = while(_, _, _) ; S = do(_, _, _) ; S = for(_, _, _, _, _) ), !.
ck_junk_tests(label(_, L, _), [junk, mj]) :- !, nb_getval('$ck_body0', B), findall(E, ( ck_sub_term(X, B), nonvar(X), ( X = label(_, L1, _), L1 == L, E = l ; X = goto(_, L1), L1 == L, E = g ) ), Es), append(_, [l|Gs], Es), memberchk(g, Gs), !.
ck_junk_tests(S, [mj]) :- ( S = if(_, _, _, _) ; S = ifce(_, _, _) ; S = switch(_, _, _) ), !.
ck_junk_tests(S, [mj]) :- ( S = expr(_, E) ; S = return(_, E) ; S = declaration(_, _, _, E) ), ck_sub_term(X, E), nonvar(X), ( X = cond(_, _, _) ; X = bin(Op, _, _), ck_logical_op(Op) ; X = stmt_expr(_) ; X = call(F, _), \+ ( F = id(G), atom(G), ( ck_c_library_name(G) -> true ; ck_library_fn(G) ) ) ), !.
ck_logical_op('&&').
ck_logical_op('||').
ck_junk_settle(Ks, St0, St) :- St0 = st(Frs), findall(K, ( member(fr(Os, _), Frs), member(K-S, Os), memberchk(S, Ks) ), Ns), Ns \== [], ck_set_all(St0, Ns, none, St).
ck_junk_freed(A, St, Form) :- ( nb_current('$ck_junk_any', yes), ck_strip_casts(A, id(N)), atom(N), atom_concat(N, '.$junk', K), ck_state(St, K, S), memberchk(S, [junk, mj]) -> ck_fail(pointer_unset, N, Form) ; true ).
%% a static local record or array of records whose own fields are slots of its storage (1.6.214, ck_local_slots/4)
ck_slot_static(N, T, S) :- ( atom(N), ck_is_static(N), ck_slot_keys_of(N, T, [_|_]) -> S = yes ; S = no ).
%% ... and a static local of a class with a destructor (1.6.214; [basic.start.term]/1) owes its fields to no scope: it lives until the program's end, which
%% destroys it, and they are whole where the function returns, as a borrowed struct's are. `static Bag s; s.add(1);' over a class that owns was `owner live where a call may throw' at the registration of the destructor
ck_static_object(N, T) :- ccl_lang(cpp), atom(N), ck_is_static(N), catch(cpp_elem_class(T, C), _, fail), catch(cpp_dtor(C, _), _, fail), !.
%% A BORROW OF AN OWN FIELD THROUGH A POINTER THAT THE STATE HOLDS NO KEY OF ENDS WHERE A CALL MAY REPLACE THE FIELD (1.6.214; the record of 0.303): `int
%% *q = &(*pp)->data[0]; growb(*pp); *q' over a parameter `buf **pp', `*c->pp' and `c->b' over `ctx *c' read the block that growb freed:
%% q was a borrow of pp, which no call ends. Such a pointer is told by its text, where the function writes no part of it and hands
%% none of the pointers that it goes through to a call (ck_far_text/2); a local's copy of the field's value has the fields' texts beside its
%% state, `q.$far' far(Ks), and a call that is handed the text's pointer ends it, or is refused where it takes both (ck_args_alias/3)
ck_far_note(N, R, St0, St) :- ck_far_note_(N, R, St0, St1), ck_hs_note(N, R, St1, St).
ck_far_note_(N, R, St0, St) :- atom(N), atom_concat(N, '.$far', K), ( ck_far_keys(R, St0, Ks) -> ( ck_state(St0, K, _) -> ck_set(St0, K, far(Ks), St) ; ck_declare_under(St0, N, K, far(Ks), St) ) ; ck_state(St0, K, far(_)) -> ck_set(St0, K, none, St) ; St = St0 ).
ck_far_keys(R, St, Ks) :- ck_strip_casts(R, E),
    (   E = id(M), atom(M) -> atom_concat(M, '.$far', K), ck_state(St, K, far(Ks))
    ;   E = bin(Op, A, _), memberchk(Op, ['+', '-']) -> ck_far_keys(A, St, Ks)
    ;   E = addr(X), nonvar(X), ( X = index(A, _) ; X = deref(A) ) -> ck_far_keys(A, St, Ks)
    ;   ck_far_field(E, T) -> Ks = [T]
    ;   ck_tg_keys(E, St, Ks), Ks \== [] ).   % ... or the own fields that a pointer of several structs may name (1.6.214, ck_note_targets/1)
ck_far_field(E, _) :- var(E), !, fail.
ck_far_field(E, T) :- ( E = arrow(X, F) ; E = member(X, F) ), atom(F), catch(ccl_type_of(E, ET), _, fail), ET \== unknown, ck_own_type(ET), ck_is_pointer_type(ET), \+ ck_path(E, _), ck_far_text(E, T).
ck_far_field(E, T) :- E = arrow(X, F), atom(F), X \= id(_), catch(ccl_type_of(E, ET), _, fail), ET \== unknown, ck_own_type(ET), ck_is_pointer_type(ET), ck_far_text(E, T).
%% the text of a place that goes through a pointer other than a name's own, each part of it unwritten and handed to nobody
ck_far_text(E, T) :- ck_far_word(E, T, Ps), Ps = [_|_], nb_getval('$ck_body0', B), \+ ( member(P, Ps), ck_far_touched(B, P) ).
ck_far_word(id(N), N, [id(N)]) :- atom(N).
ck_far_word(deref(E), T, [deref(E)|Ps]) :- ck_far_word(E, T0, Ps), atom_concat('*', T0, T).
ck_far_word(arrow(E, F), T, [arrow(E, F)|Ps]) :- atom(F), ck_far_word(E, T0, Ps), ( E = deref(_) -> atomic_list_concat(['(', T0, ')->', F], T) ; atomic_list_concat([T0, '->', F], T) ).
ck_far_word(member(E, F), T, [member(E, F)|Ps]) :- atom(F), ck_far_word(E, T0, Ps), atomic_list_concat([T0, '.', F], T).
%% a part that the body writes, steps, takes the address of or hands to a call, the own field's own text apart
ck_far_touched(B, P) :- catch(ccl_type_of(P, T), _, fail), T \== unknown, ck_own_type(T), !, \+ P \= id(_), ck_ptr_far_write(B, P).
ck_far_touched(B, P) :- ck_ptr_far_write(B, P), !.
ck_far_touched(B, P) :- ck_far_pointer2(P), ck_sub_term(C, B), nonvar(C), C = call(_, As), is_list(As), member(A, As), ( A == P ; A == addr(P) ), !.
ck_ptr_far_write(B, P) :- ck_sub_term(X, B), nonvar(X), ( X = assign(_, L, _), L == P ; compound(X), X =.. [F, A], memberchk(F, [preinc, predec, postinc, postdec, addr]), A == P ; X = var(N, _, I), I \== none, P = id(N0), N0 == N, ck_is_local(N), \+ ck_is_param(N), findall(x, ck_ptr_write(B, N, _), [_, _|_]) ).
%% a pointer to what holds the next pointer of the text: handed, the callee may put another there
ck_far_pointer2(P) :- catch(ccl_type_of(P, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, T1), _, fail), T1 = ptr(_, PT), \+ ck_owner_in_type(PT).
ck_far_handed(A0, K) :- ck_strip_casts(A0, A1), ( A1 = addr(deref(A)) -> true ; A1 = A ), A \= addr(_), A \= id(_), ck_far_text(A, T), ( A = deref(_) -> atomic_list_concat(['(', T, ')->'], K) ; atom_concat(T, '->', K) ).
%% a call that is handed the object: each local that keeps a borrow of one of its fields
ck_far_replaced(A, Callee, I, St0, St) :- ck_far_handed(A, Pre), ck_may_replace(Callee, I), St0 = st(Frs), findall(N-T, ( member(fr(Os, _), Frs), member(K-far(Ts), Os), atom_concat(N, '.$far', K), member(T, Ts), atom_concat(Pre, _, T) ), NTs), NTs \== [], !, ck_far_end(NTs, St0, St).
ck_far_replaced(_, _, _, St, St).
ck_far_end([], St, St).
ck_far_end([N-T|NTs], St0, St) :- ( ck_state(St0, N, borrow(_)) -> ck_set(St0, N, dangling(T), St1), ck_note_replaced([T]) ; St1 = St0 ), ck_far_end(NTs, St1, St).
%% THE OWN FIELDS OF THE ELEMENTS THAT A POINTER REACHES ARE SLOTS OF THEIR OWN (1.6.214; C17 6.5.2.1/2): over `own struct S *v = calloc(2, sizeof *v);' the state has
%% no key of `v[1].a', `(v + 1)->a', `p.in->a' and `s->a' with `s = &v[1]', and `free(v[1].a)' was `a borrow consumed: 'v'', where C has no other way to write a table of
%% records; over a plain `struct S *v' it was taken, and `free(v[1].a); free(v[1].a);' was a double free with no word, as `char *b = v[1].a; free(v[1].a); puts(b);' and
%% `rel(&v[1]); puts(b);' read the freed block. A free, a move and an own parameter take such a field now, and leave it null, as they leave an own array's element: the
%% lowering stores the null in each function that does so ('$ck_hs_fns', library(ccl_ir)'s ir_hs_slot/1), so a second free frees nothing. A local that holds the field's value
%% has the place beside its state, `b.$hs' hs([h(R, I, F)]) -- the pointer R that the element is reached from, its index and the field --, and ends where a free, a move, or
%% a call that may replace the field reaches the place (ck_hs_end/3). A pointer to const gives none of its fields away
ck_hs_split(E, _, _, _) :- var(E), !, fail.
ck_hs_split(arrow(X, F), Y, I, F) :- atom(F), ck_hs_ptr(X, Y, I), !.
ck_hs_split(member(X, F), Y, I, F) :- atom(F), nonvar(X), ( X = index(Y, I), ( ck_pointer_operand(Y) ; ck_hs_table(Y) ) -> true ; X = deref(P) -> ck_hs_ptr(P, Y, I) ; X = id(R), ( ck_is_ref(R) -> true ; catch(ccl_type_of(X, XT), _, fail), ( XT = ref(_, _) ; XT = rref(_, _) ) ) -> Y = X, I = none ), !.
ck_hs_split(member(X, F), Y, I, T) :- atom(F), nonvar(X), ( X = member(_, _) ; X = arrow(_, _) ), ck_hs_split(X, Y, I, F0), atomic_list_concat([F0, '.', F], T).
%% ... an array of records in an object that a pointer reaches, `s->v[i].name'
ck_hs_table(Y) :- nonvar(Y), ( Y = arrow(_, _) ; Y = member(_, _) ), ck_hs_deep(Y), ck_hs_type(Y, arr(_, _)).   % ... no const one
ck_place_type(E, T) :- ( E \= id(_), catch(ccl_type_of(E, T), _, fail), T \== unknown -> true ; ck_ref_view(E, V), catch(ccl_type_of(V, T), _, fail), T \== unknown ).
ck_hs_type(E, T) :- ck_place_type(E, T0), catch(ccl_resolve_type(T0, T), _, fail).   % a C++ reference's object by its type
ck_hs_deep(E) :- nonvar(E), ( E = arrow(P, _) -> true ; E = member(X, _), nonvar(X), ( X = deref(P) -> true ; X = index(P, _), ck_pointer_operand(P) -> true ; X = id(R), ck_is_ref(R) -> \+ ck_borrowed_place(X, _), P = none ; ( X = index(Z, _) -> true ; Z = X ), ck_hs_deep(Z), P = none ) ),
    ( P == none -> true ; ck_pointer_operand(P), catch(ccl_type_of(deref(P), T), _, fail), T \== unknown, \+ ck_const_type(T) ).
ck_hs_ptr(bin('+', Y, I), Y, I) :- ck_pointer_operand(Y), !.
ck_hs_ptr(Y, Y, none) :- ck_pointer_operand(Y).
%% such a place, no key of the state's: h(R, I, F)
ck_hs_place(E, St, h(R, I, F)) :- nonvar(E), ( E = arrow(_, _) ; E = member(_, _) ), ck_hs_typed(E), \+ ( ck_path(E, K), ck_state(St, K, _) ), \+ ck_own_elem(E, _), \+ ( ck_tg_keys(E, St, Ys), Ys = [_|_], ck_tg_root(E, P, _), ck_tg_of(P, St, Rs), \+ memberchk(other, Rs) ), ck_hs_split(E, Y, I0, F), ck_hs_root(Y, St, R), ( I0 == none, ck_path(Y, K), K == R -> I = at0 ; ck_hs_offset(Y, R, J) -> ck_hs_moved_by(J, I0, I) ; I = I0 ), !.
%% ... BY AN INDEX OF THE POINTER'S OWN (1.6.214): `rec *q = r + 1; char *b = q[0].name; free(r[1].name); puts(b);' read freed memory with no word, q[0] taken for r[0]. A local that
%% another value than the pointer itself was given names the element that its value and the index say, where both are numbers, and one of no known number else, `off'
ck_hs_offset(Y0, R, J) :- ck_strip_casts(Y0, id(V)), atom(V), V \== R, nb_getval('$ck_body0', B), findall(W1, ( ck_sub_term(X, B), nonvar(X), ( X = var(V1, _, W), V1 == V, W \== none ; X = assign('=', L, W), L == id(V) ), ck_strip_casts(W, W1) ), Ws), \+ ( Ws = [W0], ck_path(W0, K0), K0 == R ),
    ( Ws = [W2], ( W2 = bin('+', Y1, int(J)) ; W2 = addr(index(Y1, int(J))) ), ck_strip_casts(Y1, Y2), ck_path(Y2, K), K == R -> true ; J = off ).
ck_hs_moved_by(off, _, off) :- !.
ck_hs_moved_by(J, I0, I) :- ( I0 == none -> I = int(J) ; I0 = int(N) -> M is J + N, I = int(M) ; I = off ).
ck_hs_typed(E) :- ( ck_hs_owned(E) -> true ; ck_ref_view(E, V), V \== E, ck_hs_owned(V) ).   % ... a C++ reference's too, which the check has as a pointer
ck_hs_owned(E) :- catch(ccl_type_of(E, T), _, fail), T \== unknown, ck_own_type(T), ck_is_pointer_type(T).
%% the pointer that it is reached from: an owner's path; the source of the borrow of a local pointer that the function gives one value, where that is an object, or such a pointer itself; else the local pointer, `q = q->next', whose places are others' after its next value (ck_hs_moved/3); the text of
%% a pointer that another holds, no part of it written or handed on (ck_far_text/2); `$any' where none is certain
ck_hs_root(Y0, St, R) :- ck_strip_casts(Y0, Y), ( ck_path(Y, K), ck_is_owner(St, K) -> R = K ; ck_path_root(Y, V), atom(V), ck_hs_from(Y, V, St, R0) -> R = R0 ; Y = addr(_), ck_borrows_from(Y, St, P), ck_hs_steady(P, St, R1) -> R = R1 ; R = '$any' ).
ck_hs_from(id(V), V, St, R) :- !, ( ck_borrows_from(id(V), St, P), P \== V, ck_hs_once(V), ck_hs_same_type(V, P), ck_hs_steady(P, St, R0) -> R = R0 ; R = V ).
ck_hs_from(Y, V, St, R) :- ( ck_is_ref(V) ; ( Y = arrow(_, _) ; Y = member(_, _) ; Y = deref(_) ; Y = index(_, _) ), \+ ck_plain_reached(Y) ), !, ck_borrows_from(Y, St, P), ck_hs_steady(P, St, R).
ck_hs_from(Y, _, _, R) :- ck_far_text(Y, R).
%% ... of the struct that its source holds, points to or has as elements: `struct S *q = (struct S *)d;' reads another type's field, and `&t.in' one of a part
ck_hs_same_type(V, P) :- ( atom(P), catch(ccl_type_of(id(P), T0), _, fail), T0 \== unknown, catch(ccl_resolve_type(T0, T1), _, fail) -> ( ( T1 = ptr(_, T) ; T1 = arr(_, T) ) -> true ; T = T1 ), ck_tg_pointee(id(V), PT), ck_same_type(PT, T) ; true ).
%% a pointer that another pointer's object holds, and that is nobody's own
ck_plain_reached(Y) :- catch(ccl_type_of(Y, T), _, fail), T \== unknown, \+ ck_own_type(T).
ck_hs_steady(static(N), _, N) :- !, atom(N).
ck_hs_steady(P, St, P) :- atom(P), ( ck_state(St, P, S), ( ck_owner_state(S) ; memberchk(S, [anchor, array]) ) -> true ; ck_key_root(P, V), V \== P -> true ; ck_hs_once(P) ).
ck_hs_once(P) :- nb_getval('$ck_body0', B), \+ ck_ptr_far_write(B, id(P)).
ck_hs_moved(N, St0, St) :- ( nb_getval('$ck_hs_any', yes), St0 = st(Frs), findall(K-Hs, ( member(fr(Os, _), Frs), member(K-hs(Hs0), Os), findall(H, ( member(H, Hs0), H = h(R, _, _), \+ ( R == N ; ck_lv_overlap(N, R), atom_concat(N, _, R) ) ), Hs), Hs \== Hs0 ), KHs), KHs \== [] -> ck_hs_drop(KHs, St0, St) ; St = St0 ).
ck_hs_drop([], St, St).
ck_hs_drop([K-Hs|T], St0, St) :- ( Hs == [] -> S = none ; S = hs(Hs) ), ck_set(St0, K, S, St1), ck_hs_drop(T, St1, St).
%% ... that a free, a move or an own parameter may empty
ck_hs_taken(E, St, H) :- ck_hs_place(E, St, H), ck_hs_split(E, Y, _, _), \+ ( catch(ccl_type_of(Y, T), _, fail), T \== unknown, ccl_unref(T, T1), catch(ccl_resolve_type(T1, T2), _, fail), ( T2 = ptr(_, PT) -> true ; PT = T2 ), ck_const_type(PT) ).
%% ... NOR WHAT AN OBJECT THAT IS CONST HAS AS ITS OWN, BY AN OWN POINTER OR A PART OF IT, AT ANY DEPTH (1.6.214): `void f(const struct vec *l) { free(l->v[1].a); }' was
%% taken, and its caller kept what it had read of that field across the call, `char *b = l.v[1].a; f(&l); puts(b);', since a pointer to const says that nothing of the object
%% is replaced (ck_may_replace/2). A mutable member of C++ is no part of it
ck_hs_frozen(E0, St) :- ( ck_ref_view(E0, E) -> true ; E = E0 ), ck_hs_frozen1(E, St), !.
ck_hs_frozen1(E0, St) :- ck_strip_casts(E0, E), nonvar(E), ck_hs_frozen_(E, St).
ck_hs_frozen_(index(X, _), St) :- ck_hs_frozen1(X, St).
ck_hs_frozen_(deref(X), St) :- ck_hs_frozen1(X, St).
ck_hs_frozen_(id(V), St) :- atom(V), ck_borrows_from(id(V), St, P), atom(P), P \== V, ck_key_root(P, R), P \== R, catch(ccl_type_of(deref(id(R)), T), _, fail), T \== unknown, ck_const_type(T).   % `struct it *p = &l->v[1];'
ck_hs_frozen_(E, St) :- ( E = arrow(X, _) -> O = deref(X) ; E = member(X, _), O = X ), \+ ck_mutable_slot(E), catch(ccl_type_of(E, T), _, fail), T \== unknown, ( ck_is_pointer_type(T) -> ck_own_type(T) ; true ), ( catch(ccl_type_of(O, OT), _, fail), OT \== unknown, ck_const_type(OT) -> true ; ck_hs_frozen1(X, St) ).
%% ... handed to a function that replaces one of its fields, `reset(&l->v[1])'
ck_hs_frozen_arg(A0, Callee, I, St) :- ( ck_lv_known(Callee), Callee = id(G), ccl_nm_get('$ck_leaves', G, Ls), memberchk(lv(I, _, _, _), Ls), ck_may_replace(Callee, I), ck_by_address(A0, Callee, I, A1), ck_strip_casts(A1, A), nonvar(A),
        ( A = addr(X) -> true ; X = deref(A) ), ck_hs_frozen(X, St), ck_hs_type(X, T), T = base(_, [struct(_, _)]), ccl_members_of(T, Ms), ck_member_fields(Ms, '', '', Fs), member(F, Fs), \+ ck_hs_left('$x', h('$x', none, F), Callee, I, St)
    ->  ck_slot_name(X, N), ck_fail(borrow_consumed, N, call(Callee)) ; true ).
%% the field given away: the same field by its own key, where the pointer may name that object, holds a value too or the free is of nothing; what was read out of either ends
ck_hs_give(h(R, I, F), E, Form, St0, St) :- ( ck_hs_frozen(E, St0) -> ck_hs_text(h(R, I, F), CT), ck_fail(borrow_consumed, CT, Form) ; true ), ( ck_hs_source(E, St0, R1), R1 \== R -> Hs = [h(R, I, F), h(R1, none, F)] ; Hs = [h(R, I, F)] ), findall(KS, ( member(H, Hs), ck_hs_keys(H, St0, L), member(KS, L) ), KSs0), ( ck_tg_keys(E, St0, Ys) -> findall(Y-YS, ( member(Y, Ys), ck_state(St0, Y, YS) ), KSs1), append(KSs1, KSs0, KSs2) ; KSs2 = KSs0 ), ( ck_hs_certain(R, St0) -> KSs = KSs2 ; ck_hs_like(F, St0, KSs3), append(KSs2, KSs3, KSs) ),
    ( member(K-S, KSs), memberchk(S, [moved, partial]) -> ck_fail(use_after_move, K, Form) ; member(K-unset, KSs) -> ck_fail(owner_unset, K, Form) ; ck_gv_raw(h(R, I, F), Form, St0), ck_gv_gone(R, Form, St0) ),
    findall(K, member(K-_, KSs), Ks), ck_dangle_all(St0, Ks, St1), ck_hs_end_all(Hs, St1, St2a), ck_hs_base_kept(E, St0, St2a, St2), ck_gv_put(h(R, I, F), freed, St2, St),
    nb_getval('$ck_hs_fns', Fs), nb_getval('$ck_fn', Fn), ( memberchk(Fn, Fs) -> true ; nb_setval('$ck_hs_fns', [Fn|Fs]) ).
%% ... but the pointer that the place is reached through, whose object holds the field and is no part of what the field owned: `own struct item *r = move(slow->next); slow->next = NULL;' (1.6.214)
ck_hs_base_kept(E, St0, St1, St) :- ( ck_path_root(E, V), atom(V), ck_state(St0, V, S), S = borrow(_), ck_state(St1, V, dangling(_)) -> ck_set(St1, V, S, St) ; St = St1 ).
%% ... a pointer that is no owner, no new memory and no object of the function may name any of the structs whose field of that name the state holds: `p->in = s; free(s->a); free(p->in->a);'
ck_hs_certain(R, St) :- ck_state(St, R, S), ( ck_owner_state(S) ; memberchk(S, [loose, anchor, array]) ), !.
ck_hs_like(F, st(Frs), KSs) :- findall(K-S, ( member(Sep, ['->', '.', '[].']), atom_concat(Sep, F, E), member(fr(Os, _), Frs), member(K-S, Os), atom(K), ( S == array -> true ; ck_owner_state(S) ), atom_concat(_, E, K), \+ ck_hs_unnamed(K), \+ ( S == unset, ck_key_root(K, R), ( ck_state(st(Frs), R, unset) -> true ; nb_getval('$ck_body0', B), \+ ck_hs_copied(B, R) ) ) ), KSs).   % ... nor one of an owner that has no value yet, `own struct S *r = move(q->next);', or whose value no plain pointer was given
%% ... but a field of a local whose address the function never takes, `struct S t = move(v[i]);' over a parameter v (1.6.214)
ck_hs_unnamed(K) :- \+ sub_atom(K, _, _, _, '->'), ck_key_root(K, R), ck_is_local(R), nb_getval('$ck_body0', B),
    ( ccl_lang(c) -> \+ ( ck_sub_term(X, B), nonvar(X), X = addr(E), ck_mh_path(E, P), ck_key_root(P, R) ) ; \+ ck_hs_bound(B, R) ).
ck_hs_copied(T, _) :- \+ compound(T), !, fail.
ck_hs_copied(id(N), R) :- !, N == R.
ck_hs_copied(T, R) :- ( T = arrow(X, _) ; T = move(X) ; T = not(X) ; T = call(id(free), [X]) ), X == id(R), !, fail.
ck_hs_copied(assign('=', L, V), R) :- L == id(R), !, ck_hs_copied(V, R).
ck_hs_copied(T, R) :- ( T = if(_, X, A, B) -> true ; T = while(_, X, A) -> B = none ; T = cond(X, A, B) ), X == id(R), !, ( ck_hs_copied(A, R) -> true ; ck_hs_copied(B, R) ).
ck_hs_copied(bin(Op, X, Y), R) :- memberchk(Op, ['==', '!=', '&&', '||']), !, member(Z, [X, Y]), Z \== id(R), ck_hs_copied(Z, R).
ck_hs_copied(T, R) :- T =.. [_|As], member(A, As), ck_hs_copied(A, R).
%% ... in C++ one that no reference may be bound to: named by its fields that are no records, moved into an object or given a value
ck_hs_bound(T, _) :- \+ compound(T), !, fail.
ck_hs_bound(id(N), R) :- !, N == R.
ck_hs_bound(member(X, F), R) :- X == id(R), !, catch(ccl_type_of(member(X, F), T), _, fail), T \== unknown, catch(ccl_resolve_type(T, base(_, [struct(_, _)])), _, fail).
ck_hs_bound(var(_, _, V), R) :- V == move(id(R)), !, fail.
ck_hs_bound(assign('=', L, V), R) :- !, ( L \== id(R), ck_hs_bound(L, R) ; V \== move(id(R)), ck_hs_bound(V, R) ).
ck_hs_bound(T, R) :- T =.. [_|As], member(A, As), ck_hs_bound(A, R).
ck_hs_keys(h(_, int(N), _), _, []) :- N \== 0, !.
ck_hs_keys(h(R, _, F), St, KSs) :- findall(K-S, ( member(Sep, ['->', '.', '[].']), atomic_list_concat([R, Sep, F], K), ck_state(St, K, S), ( S == array -> true ; ck_owner_state(S) ) ), KSs).
%% A STRUCT WITH OWN FIELDS TAKEN WHOLE OUT OF SUCH A PLACE IS MOVED BY ITS WORD, `struct S t = move(v[i]);', which leaves its own fields null, and one stored whole into it gives its
%% own away (1.6.214): `v[1] = t;' left t's fields t's, so `free(t.a)' and `free(v[1].a)' freed one block twice, and a program that freed the element's alone was `owner leaked: 't.a''.
%% The fields of the object as places
ck_hs_object(E, St, Hs) :- nonvar(E), \+ ( E = deref(id(A)), \+ ck_arr_ptr(A), \+ ck_elem_ptr(A, St) ), ck_hs_osplit(E, Y, I, F0), ( F0 == '' -> Pre = '' ; atom_concat(F0, '.', Pre) ),
    ck_hs_type(E, T), T = base(_, [struct(_, _)]), \+ ck_const_type(T), ck_owner_in_type(T), \+ ck_fields_destroyed(T), \+ ck_struct_path(E, St, _), \+ ( ck_path(E, K), ck_own_under(St, K, [_|_]) ), \+ ck_slot_holder(E, _), ck_hs_root(Y, St, R),
    ccl_members_of(T, Ms), ck_member_fields(Ms, '', '', Fs), findall(h(R, I, N), ( member(F, Fs), \+ ck_is_array_key(F), atom_concat(Pre, F, N) ), Hs), Hs \== [].
%% ... `struct S *p = &v[i]; struct S t = move(*p);', a local pointer to what no name of the state is
ck_elem_ptr(A, St) :- atom(A), ck_is_local(A), \+ ( ck_tg_of(A, St, Rs), member(R, Rs), R \== other ).
ck_hs_osplit(E, Y, I, F) :- ( E = index(Y0, I0), ( ck_pointer_operand(Y0) ; ck_hs_table(Y0) ) -> Y = Y0, I = I0, F = '' ; E = deref(X) -> ck_hs_ptr(X, Y, I), F = '' ; ck_hs_split(E, Y, I, F) ).
ck_hs_give_all([], _, _, St, St).
ck_hs_give_all([H|Hs], E, Form, St0, St) :- ck_hs_give(H, E, Form, St0, St1), ck_hs_give_all(Hs, E, Form, St1, St).
ck_hs_fill(L, R, Hs, _, _, Form, St0, St) :- R = compound_lit(_, _), !, catch(ccl_type_of(L, T), _, fail), ck_var_fields('$whole', T, Fs), ck_states(Fs, unset, FOs), ck_push(St0, St1), ck_declare_all(St1, FOs, St2), ck_fill('$whole', T, R, Form, St2, st([fr(Os, _)|Frs])),   % `d->u[n++] = (struct act){ k, at, s };', whose items are its fields' (ck_whole_ptr/4's way)
    findall(H, ( member(H, Hs), H = h(_, _, N), member(K-live, Os), atom(K), atom_concat('.', N, E), atom_concat(_, E, K) ), Gs), ck_hs_stored_all(Hs, null, Form, st(Frs), St3), ck_hs_stored_all(Gs, fresh, Form, St3, St).
ck_hs_fill(L, move(id(N)), Hs, Name, W, Form, St0, St) :- ck_ref_record(N, St0), !, ck_hs_fill(L, move(deref(id(N))), Hs, Name, W, Form, St0, St).   % C++: `v[j] = move(x);' over `S &x'
ck_hs_fill(L, move(E), Hs, Name, W, Form, St0, St) :- ( ck_struct_path(E, St0, K) -> true ; ck_path(E, K) ), ck_own_under(St0, K, [_|_]), \+ ck_borrowed_owner(E, St0), !, ck_hs_fill(L, E, Hs, Name, W, Form, St0, St).   % `v[j] = move(t);', a local's, as `v[j] = t;'
ck_hs_fill(L, R, Hs, Name, W, Form, St0, St) :- ( ck_borrowed_owner(R, St0) -> ck_fail(owner_copied, Name, Form) ; true ), ( R = move(E), ( ck_hs_object(E, St0, EHs) ; ck_slots_moved(E, EHs) ) -> ck_expr(R, St0, St1), Kd = EHs ; R = move(E), ck_borrowed_owner(E, St0) -> ck_expr(E, St0, St1), Kd = none ; Kd = none, ( ( R = call(_, _) -> true ; catch(ccl_type_of(L, T), _, fail), ck_own_type(T) ) -> ck_into_own(none, R, Form, St0, St1, _) ; ck_into_plain(Name, R, Form, W, St0, St1) ) ),
    ck_strip_move(R, R1), ( ( ck_struct_path(R1, St0, K) -> true ; ck_path(R1, K) ), ck_own_under(St0, K, Fs0), Fs0 \== [] -> findall(F, ( member(F, Fs0), \+ ck_state(St0, F, null) ), Fs), ck_move_out(St1, Fs, Form, St2) ; K = none, St2 = St1 ),
    findall(H, ( member(H, Hs), H = h(_, _, N), ( K \== none -> member(S, ['.', '->']), atomic_list_concat([K, S, N], Y), ck_state(St0, Y, live) ; K == none, ( Kd == none -> R1 = call(G, _), \+ ( G = id(Fn), ccl_nm_get('$ck_ret_nulls', Fn, RNs), atom_concat('.', N, DN), memberchk(DN, RNs) ) ; Kd = [h(_, _, _)|_] -> \+ ( member(H1, Kd), H1 = h(_, _, N1), ck_hs_last(N, L1), ck_hs_last(N1, L1), ck_hs_empty(H1, St0) ) ; true ) ) ), Gs), ck_hs_stored_all(Hs, null, Form, St2, St3), ck_hs_stored_all(Gs, fresh, Form, St3, St).
%% a place's own field at its key's end, as the other object names it
ck_hs_last(N, L) :- ( sub_atom(N, B, 1, _, '.'), B1 is B + 1, sub_atom(N, B1, _, 0, L), \+ sub_atom(L, _, _, _, '.') -> true ; L = N ).
ck_hs_stored_all([], _, _, St, St).
ck_hs_stored_all([H|Hs], Kd, Form, St0, St) :- ck_hs_stored_at(H, Kd, Form, St0, St1), ck_hs_stored_all(Hs, Kd, Form, St1, St).
%% the locals that hold a place's value
ck_hs_note(N, E, St00, St) :- atom_concat(N, '.$hs', K), ( ck_hs_of(E, St00, Hs0) -> findall(H, ( member(H, Hs0), H \= h('$any', _, _), H \= h(N, _, _) ), Hs1), sort(Hs1, Hs) ; Hs = [] ), ck_hs_moved(N, St00, St0), ( Hs \== [] -> nb_setval('$ck_hs_any', yes), ck_put_key(N, K, hs(Hs), St0, St) ; ck_state(St0, K, hs(_)) -> ck_set(St0, K, none, St) ; St = St0 ).
ck_hs_of(E0, St, Hs) :- ck_strip_casts(E0, E), nonvar(E),
    (   E = id(M) -> atom(M), atom_concat(M, '.$hs', K), ck_state(St, K, hs(Hs))
    ;   E = bin(Op, A, B), memberchk(Op, ['+', '-']) -> ( ck_int_plus_ptr(A, B) -> ck_hs_of(B, St, Hs) ; ck_hs_of(A, St, Hs) )
    ;   E = addr(X) -> ck_hs_inside(X, St, Hs)
    ;   ( E = comma(_, B) ; E = assign('=', _, B) ) -> ck_hs_of(B, St, Hs)
    ;   E = cond(_, A, B) -> findall(H, ( member(X, [A, B]), ck_hs_of(X, St, Hs1), member(H, Hs1) ), Hs)
    ;   E = call(id(F), As) -> ck_library_place(F, As, A), ck_hs_of(A, St, Hs)
    ;   ck_hs_place(E, St, H) -> Hs = [H]
    ;   catch(ccl_type_of(E, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, arr(_, _)), _, fail), ck_hs_inside(E, St, Hs) ).
%% ... an address in the memory that it points to
ck_hs_inside(X, _, _) :- var(X), !, fail.
ck_hs_inside(index(A, _), St, Hs) :- !, ck_hs_of(A, St, Hs).
ck_hs_inside(deref(A), St, Hs) :- !, ck_hs_of(A, St, Hs).
ck_hs_inside(arrow(A, _), St, Hs) :- !, ck_hs_of(A, St, Hs).
ck_hs_inside(member(A, _), St, Hs) :- ck_hs_inside(A, St, Hs).
ck_hs_end_all([], St, St).
ck_hs_end_all([H|Hs], St0, St) :- ck_hs_end(H, St0, St1), ck_hs_end_all(Hs, St1, St).
%% ... and what a local pointer's borrow comes from, whatever its value is now: a free through it may be of any object that is reached from there
ck_hs_source(E, St, R) :- ck_hs_osplit(E, Y, _, _), ck_strip_casts(Y, id(V)), ck_borrows_from(id(V), St, P), ( P = static(N) -> true ; N = P ), atom(N), R = N.
%% each local that holds the value of a place of H
ck_hs_end(H, St0, St) :- ( nb_getval('$ck_hs_any', yes), ck_hs_holders(H, St0, NTs), NTs \== [] -> ck_hs_ended(NTs, St0, St) ; St = St0 ).
ck_hs_holders(H, st(Frs), NTs) :- findall(N-T, ( member(fr(Os, _), Frs), member(K-hs(Hs), Os), member(H1, Hs), ck_hs_same(H, H1), atom_concat(N, '.$hs', K), ck_hs_text(H1, T) ), NTs).
ck_hs_ended([], St, St).
ck_hs_ended([N-T|NTs], St0, St) :- ( ck_state(St0, N, S), ( S = borrow(_) ; memberchk(S, [none, null]) ) -> ck_set(St0, N, dangling(T), St1), ck_note_replaced([T]) ; St1 = St0 ), ck_hs_ended(NTs, St1, St).
%% ... or of one that a key of the state names, where that key's owner ends
ck_hs_key_end(P, St0, St) :- ( nb_getval('$ck_hs_any', yes), St0 = st(Frs), findall(N-T, ( member(fr(Os, _), Frs), member(K-hs(Hs), Os), member(h(R, I, F), Hs), ck_hs_keyed(P, R, I, F), atom_concat(N, '.$hs', K), ck_hs_text(h(R, I, F), T) ), NTs), NTs \== [] -> ck_hs_ended(NTs, St0, St) ; St = St0 ).
ck_hs_keyed(P, R, I, F) :- member(S, ['->', '.', '[].']), \+ ( S \== '[].', I = int(N), N \== 0 ), atomic_list_concat([R, S, F], P1), P1 == P, !.
ck_hs_same(h(R1, I1, F1), h(R2, I2, F2)) :- ( F1 == any -> true ; F1 == F2 ), ( R1 == '$any' -> true ; ck_lv_overlap(R1, R2) ), \+ ( ck_hs_index(I1, X1, N1), ck_hs_index(I2, X2, N2), X1 == X2, N1 \== N2 ), !.
%% an index as a term and a number: `v[i - 1]' is no `v[i]'
ck_hs_index(at0, 0, 0) :- !.   % `p.in->a', the object that the owner points to
ck_hs_index(int(N), 0, N) :- integer(N), !.
ck_hs_index(bin(Op, X, int(N)), X, M) :- memberchk(Op, ['+', '-']), integer(N), ck_hs_index(X, _, 0), !, ( Op == '+' -> M = N ; M is -N ).
ck_hs_index(id(X), id(X), 0).
ck_hs_text(h(R, I, F), T) :- memberchk(I, [none, at0]), !, atomic_list_concat([R, '->', F], T).
ck_hs_text(h(R, int(N), F), T) :- !, atomic_list_concat([R, '[', N, '].', F], T).
ck_hs_text(h(R, _, F), T) :- atomic_list_concat([R, '[].', F], T).
%% a call that is handed the element, or what reaches it, and may replace the field: by the callee's own facts where it is known (ck_leaves/1)
ck_hs_replaced(A0, Callee, I, St0, St) :- ( nb_getval('$ck_hs_any', yes), ck_hs_handed(A0, Callee, I, St0, H), ck_hs_holders(H, St0, NTs0), findall(N-T, ( member(N-T, NTs0), \+ ck_hs_kept(N, H, Callee, I, St0) ), NTs), NTs \== [] -> ck_hs_ended(NTs, St0, St) ; St = St0 ).
ck_hs_handed(A0, Callee, I, St, h(R, Ix, any)) :- \+ ( Callee = id(G), atom(G), ck_c_library_name(G) ), ck_by_address(A0, Callee, I, A1), ck_strip_casts(A1, A), nonvar(A), ck_may_replace(Callee, I), ck_hs_reaches(A),
    ( A = addr(index(Y, Ix0)), ck_pointer_operand(Y) -> ( ck_one_element(Callee, I) -> Ix = Ix0 ; Ix = none ), ck_hs_root(Y, St, R) ; Ix = none, ( A = addr(id(N)), \+ ck_is_ref(N) -> R = N ; ck_hs_root(A, St, R) ) ), R \== '$any'.
%% an argument whose pointee holds pointers
ck_hs_reaches(A) :- ( A = addr(X) -> E = X ; ck_pointer_operand(A) -> E = deref(A) ; E = A ), catch(ccl_type_of(E, T), _, fail), T \== unknown, ck_carries_type(T).
ck_one_element(Callee, I) :- ck_lv_known(Callee), Callee = id(F), ccl_nm_get('$ck_lv_one', F, Is), memberchk(I, Is).
%% ... which the callee leaves as it is
ck_hs_kept(N, h(R, _, _), Callee, I, St) :- atom_concat(N, '.$hs', K), ck_state(St, K, hs(Hs)), \+ ( member(H1, Hs), H1 = h(R1, _, _), ck_lv_overlap(R, R1), ck_hs_given(R, R1, St), \+ ck_hs_left(R, H1, Callee, I, St) ).
%% ... the pointer itself, or what holds it as its own
ck_hs_given(R, R1, St) :- ( R1 == R -> true ; atom_concat(R, _, R1) -> ck_is_owner(St, R1) ; true ).
ck_hs_left(R, h(R1, _, F), Callee, I, St) :- ( R1 == R -> atomic_list_concat([R, '->', F], Y) ; atom_concat(R, _, R1), Y = R1 ), ck_lv_split(Callee, I, R, St, [Y], [], _).
%% ... and beside a value of the field that the same call takes
ck_hs_alias(Args, Callee, St) :- ( Args = [_, _|_], nth1(J, Args, B0), ck_hs_form(B0), ck_pointer_arg(B0), \+ ck_read_first_param(Callee, J), ck_hs_of(B0, St, Hs), nth1(I, Args, A0), J \== I, ck_hs_handed(A0, Callee, I, St, H), H = h(R, _, _), member(H1, Hs), ck_hs_same(H, H1), H1 = h(R1, _, _), ck_hs_given(R, R1, St), \+ ck_hs_left(R, H1, Callee, I, St)
    -> ck_hs_text(H1, T), ( Callee = id(Fn) -> true ; Fn = Callee ), ck_fail(borrow_into_call, T, call(Fn)) ; true ).
ck_hs_form(E0) :- ck_strip_casts(E0, E), compound(E), ( E = id(_) -> nb_getval('$ck_hs_any', yes) ; functor(E, F, _), memberchk(F, [arrow, member, addr, bin, cond, comma, assign, call]) ).
%% a store of a value into such a place: the object's own key, where the pointer may name it, holds one or nothing from there (`v = malloc(...); v[i].a = s;')
%% ... the value moved out of another slot that no road gave memory is null
ck_hs_moved_kind(R, St, Kd0, Kd) :- ( nonvar(R), R = move(E), ck_hs_place(E, St, H), ck_hs_empty(H, St) -> Kd = null ; Kd = Kd0 ).
ck_hs_empty(h(P, I, F), St) :- ccl_lang(c), ck_is_owner(St, P), \+ ( atom_concat(P, '.$gv', K), ck_state(St, K, gv(L)), ck_gv_sure(I, N), member(X, L), ( X = given(F, N1, _), ( N == any ; N1 == any ; N1 == N ) ; X == raw ) ).
ck_hs_stored(L, Kind, Form, St0, St) :- ( ck_hs_place(L, St0, H) -> ck_hs_stored_at(H, Kind, Form, St0, St) ; St = St0 ).
ck_hs_stored_at(H, Kind, Form, St0, St) :- ck_hs_keys(H, St0, KSs), findall(K, member(K-unset, KSs), Ks), ck_set_all(St0, Ks, null, St1), ck_gv_over(H, Form, St1), ( Kind == null -> St = St1 ; ck_gv_put(H, given, St1, St) ).
%% THE MEMORY THAT THE ELEMENTS OF A HEAP ARRAY WERE GIVEN IS LOST WHERE THE ARRAY IS FREED (1.6.214): `v[1].a = strdup("x"); free(v);' and `p.in->a = strdup("x"); free(p.in);' were built
%% with no word. An owner's `v.$gv' gv(L) holds F-given for a field that a road gave memory and none freed or moved since, F-freed after that, and `raw' where its bytes are
%% malloc's; a free of the owner over a given one is `owner leaked while live: 'v[].a'', and a free of an element's field that no road gave a value is `owner used before it was given
%% anything'. Only in C, and of an owner that the function names to reach its elements' members, to test it, to give it a value and to free it alone (ck_gv_plain/1): what is
%% handed to a function, copied or returned is not followed
ck_gv_put(H, S, St0, St) :- H = h(R, I, F), ( ccl_lang(c), ck_is_owner(St0, R), atom_concat(R, '.$gv', K) -> ( ck_state(St0, K, gv(L0)) -> true ; L0 = [] ), ck_gv_sure(I, N), ck_hs_text(H, T), ck_gv_step(S, F, N, T, L0, L1), sort(L1, L), ck_key_root(R, V), ck_put_key(V, K, gv(L), St0, St) ; St = St0 ).
%% ... by its index where that is a number: given(F, N, T) and emptied(F, N), else `any' and freed(F), any of them
ck_gv_sure(I, N) :- ( ck_hs_index(I, 0, N0) -> N = N0 ; N = any ).
ck_gv_step(given, F, N, T, L0, [given(F, N, T)|L]) :- findall(Y, ( member(Y, L0), Y \= given(F, N, _), Y \== emptied(F, N), Y \== freed(F) ), L).
ck_gv_step(freed, F, N, _, L0, L) :- ( N \== any, \+ memberchk(given(F, any, _), L0) -> findall(Y, ( member(Y, L0), Y \= given(F, N, _) ), L1), L = [emptied(F, N)|L1] ; findall(Y, ( member(Y, L0), Y \= given(F, _, _), Y \= emptied(F, _) ), L1), L = [freed(F)|L1] ).
ck_gv_born(Key, E0, St0, St) :- ck_strip_casts(E0, E), ( E = call(id(malloc), _) -> L = [raw] ; L = [] ), ( ccl_lang(c), atom(Key), atom_concat(Key, '.$gv', K), ( ck_state(St0, K, gv(_)) -> true ; L == [raw], ck_arr_ptr(Key) ) -> ck_key_root(Key, V), ck_put_key(V, K, gv(L), St0, St) ; St = St0 ).
ck_gv_left(R, Form, St) :- ( atom(R), atom_concat(R, '.$gv', K), ck_state(St, K, gv(L)), member(given(_, _, T), L), ck_gv_plain(R) -> ck_fail(owner_leaked, T, Form) ; true ).
%% ... and one that a road gave memory by that number is `owner overwritten while live' where it is given a value
ck_gv_over(H, Form, St) :- ( H = h(R, I, F), atom_concat(R, '.$gv', K), ck_state(St, K, gv(L)), ck_gv_sure(I, N), N \== any, member(given(F, N, T), L), ck_gv_plain(R) -> ck_fail(owner_overwritten, T, Form) ; true ).
ck_gv_raw(H, Form, St) :- ( H = h(R, _, F), atom_concat(R, '.$gv', K), ck_state(St, K, gv(L)), memberchk(raw, L), \+ ( member(X, L), ( X = given(F, _, _) ; X = freed(F) ) ), ck_gv_plain(R) -> ck_hs_text(H, T), ck_fail(owner_unset, T, Form) ; true ).
ck_gv_merge(A, B, C) :- append(A, B, AB), findall(X, ( member(X, AB), ( X == raw -> memberchk(raw, A), memberchk(raw, B) ; X == gone -> true ; X = given(F, N, _) -> \+ memberchk(freed(F), AB), \+ memberchk(emptied(F, N), AB) ; true ) ), C0), sort(C0, C).
%% the elements copied whole into another block, `memcpy(w, v, n * sizeof *v);', are that block's: the pointer's own are gone (`gone'), until a memset or a new value
ck_gv_gone(R, Form, St) :- ( atom_concat(R, '.$gv', K), ck_state(St, K, gv(L)), memberchk(gone, L) -> ck_fail(use_after_move, R, Form) ; true ).
ck_gv_copied(F, [D, S0|_], St0, St) :- memberchk(F, [memcpy, memmove, memset]), ccl_lang(c), !, ( F == memset -> ck_strip_casts(D, S) ; ck_strip_casts(S0, S) ), ( ck_pointer_operand(S), catch(ccl_type_of(deref(S), T), _, fail), T \== unknown, ck_owner_in_type(T), ck_hs_root(S, St0, R), ck_is_owner(St0, R), ( F == memset -> L = [] ; ck_strip_casts(D, D1), \+ ( ck_hs_root(D1, St0, RD), RD == R ), L = [gone] ) -> atom_concat(R, '.$gv', K), ck_key_root(R, V), ck_put_key(V, K, gv(L), St0, St) ; St = St0 ).
ck_gv_copied(_, _, St, St).
ck_gv_moved(P, Key, St0, St) :- ( atom(Key), Key \== none, atom_concat(P, '.$gv', KP), atom_concat(Key, '.$gv', KK), ( ck_state(St0, KP, gv(L0)) -> ( ck_gv_plain(P) -> L = L0 ; L = [] ) ; ck_state(St0, KK, gv(_)), L = [] ) -> ck_key_root(Key, V), ck_put_key(V, KK, gv(L), St0, St) ; St = St0 ).
%% ... AND OVER A CALL THAT IS HANDED THE ARRAY OR AN ELEMENT OF IT (1.6.214): `r[1].name = strdup("x"); show(r, 2); free(r);' lost the text with no word, where show only reads. What
%% the callee leaves stays as it is, by its own facts (ck_leaves/1); a field that it may free or give another value is not followed further
ck_gv_called([], _, _, St, St).
ck_gv_called([A|As], F, I, St0, St) :- ( ccl_lang(c), F = id(G), ck_gv_handed(A, Y, J0), ck_hs_root(Y, St0, R), ck_is_owner(St0, R), ck_may_replace(F, I), ck_gv_known(F, I) -> ( ck_hs_offset(Y, R, D) -> ck_hs_moved_by(D, J0, J) ; J = J0 ),
        atom_concat(R, '.$gv', K), ( ck_state(St0, K, gv(L)) -> true ; L = [] ), ( ck_one_element(F, I) -> ck_gv_sure(J, Ix) ; Ix = any ), ( ccl_nm_get('$ck_lv_fill', G, Gs0) -> true ; Gs0 = [] ), findall(N, member(I-N, Gs0), Gs), findall(N, ( member(given(N, _, _), L) ; member(N, Gs) ), Ns0), sort(Ns0, Ns1),
        findall(N, ( member(N, Ns1), \+ ck_gv_left_by(F, I, N), \+ ( memberchk(J, [none, int(0)]), atomic_list_concat([R, '->', N], RN), ck_state(St0, RN, _) ) ), Ns), ck_gv_changed(Ns, Gs, R, J, Ix, L, L1), ( L1 == L -> St1 = St0 ; sort(L1, L2), ck_key_root(R, V), ck_put_key(V, K, gv(L2), St0, St1) ) ; St1 = St0 ), I1 is I + 1, ck_gv_called(As, F, I1, St1, St).
%% ... the fields that it changes: one that its body gives a value holds memory after it, `set(&r[1], "x"); free(r);', and one that it only frees holds none
ck_gv_changed([], _, _, _, _, L, L).
ck_gv_changed([N|Ns], Gs, R, J, Ix, L0, L) :- ( memberchk(N, Gs) -> ck_hs_text(h(R, J, N), T), ck_gv_step(given, N, Ix, T, L0, L1) ; ck_gv_step(freed, N, Ix, none, L0, L1) ), ck_gv_changed(Ns, Gs, R, J, Ix, L1, L).
ck_gv_handed(A0, Y, J) :- ck_strip_casts(A0, A), nonvar(A), ( A = addr(index(Y, J)) -> true ; A = bin('+', Y, J) -> true ; Y = A, J = none ), ck_pointer_operand(Y).
ck_gv_known(F, I) :- ( ck_param_const_pointee(F, I) -> true ; ck_lv_known(F), F = id(G), ccl_nm_get('$ck_leaves', G, Ls), memberchk(lv(I, _, _, _), Ls) ).
ck_gv_left_by(id(G), I, N) :- ccl_nm_get('$ck_leaves', G, Ls), memberchk(lv(I, Ss, _, _), Ls), atom_concat('->', N, S), memberchk(S, Ss).
%% a slot found null by a test: no road is known to have given the array's elements memory
%% ... and one found to hold an object holds memory (1.6.214): `clear(r, 3); if (!r[1].name) r[1].name = strdup("x"); free(r);' was built, since the road where the slot is not null said
%% nothing
ck_gv_live(E, St0, St) :- ( ck_hs_place(E, St0, h(R, I, F)), atom_concat(R, '.$gv', K), ck_state(St0, K, gv(_)) -> ck_gv_put(h(R, I, F), given, St0, St) ; St = St0 ).
ck_gv_null(E, St0, St) :- ( ck_hs_place(E, St0, h(R, I, F)), atom_concat(R, '.$gv', K), ck_state(St0, K, gv(_)) -> ck_gv_put(h(R, I, F), freed, St0, St) ; St = St0 ).
%% every use of the owner in the function's body, where a value is read (no) and where it is a base, a test, a place that is written or what free takes (yes)
ck_gv_plain(R) :- nb_getval('$ck_gv_uses', L), ( memberchk(R-A, L) -> true ; nb_getval('$ck_body0', B), ( ck_gv_other(B, no, R) -> A = no ; A = yes ), nb_setval('$ck_gv_uses', [R-A|L]) ), A == yes.
ck_gv_other(T, _, _) :- \+ compound(T), !, fail.
ck_gv_other(T, C, R) :- ck_path(T, K), ( K == R -> true ; ck_lv_overlap(K, R), atom_concat(K, _, R) ), !, C == no.
ck_gv_other(var(Q, T, V0), _, R) :- atom(Q), nonvar(T), T = ptr(_, _), ck_strip_casts(V0, V), nonvar(V), ( V == id(R) -> true ; ( V = bin('+', Y, _) ; V = addr(index(Y, _)) ), ck_strip_casts(Y, id(R)) ), ck_hs_once(Q), !, nb_getval('$ck_body0', B), ck_gv_other(B, no, Q).   % A LOCAL POINTER TO AN ELEMENT (1.6.214): `rec *q = r + 1; q->name = strdup("x"); free(r);' lost the text with no word
ck_gv_other(member(index(Y, I), _), _, R) :- !, ( ck_gv_other(Y, yes, R) ; ck_gv_other(I, no, R) ).
ck_gv_other(move(index(Y, I)), _, R) :- !, ( ck_gv_other(Y, yes, R) ; ck_gv_other(I, no, R) ).   % an element whole, given and taken (1.6.214)
ck_gv_other(assign('=', index(Y, I), V), _, R) :- memberchk(V, [move(_), call(_, _), compound_lit(_, _)]), !, ( ck_gv_other(Y, yes, R) ; ck_gv_other(I, no, R) ; ck_gv_other(V, no, R) ).
ck_gv_other(arrow(bin('+', Y, I), _), _, R) :- !, ( ck_gv_other(Y, yes, R) ; ck_gv_other(I, no, R) ).
ck_gv_other(arrow(Y, _), _, R) :- !, ck_gv_other(Y, yes, R).
ck_gv_other(member(deref(Y), _), _, R) :- !, ck_gv_other(Y, yes, R).
ck_gv_other(member(Y, _), _, R) :- !, ck_gv_other(Y, yes, R).
ck_gv_other(addr(X), _, R) :- !, ck_sub_term(Y, X), nonvar(Y), ck_path(Y, K), ( K == R -> true ; ck_lv_overlap(K, R), atom_concat(K, _, R) ), !.
ck_gv_other(cast(_, X), C, R) :- !, ck_gv_other(X, C, R).
ck_gv_other(call(F, [A]), _, R) :- F == id(free), !, ck_gv_other(A, yes, R).
ck_gv_other(call(F, As), _, R) :- F = id(_), is_list(As), !, nth1(I, As, A), ( ck_gv_handed(A, Y, _), ck_gv_known(F, I) -> ck_gv_other(Y, yes, R) ; ck_gv_other(A, no, R) ).
ck_gv_other(assign(Op, L, V), _, R) :- !, ( Op == '=' -> C = yes ; C = no ), ( ck_gv_other(L, C, R) ; ( ck_hs_owned(L) -> C1 = yes ; C1 = no ), ck_gv_other(V, C1, R) ).
ck_gv_other(var(_, T, V), _, R) :- nonvar(T), ck_own_type(T), !, ck_gv_other(V, yes, R).   % given to another owner, which has what the elements hold (ck_gv_moved/4)
ck_gv_other(not(X), _, R) :- !, ck_gv_other(X, yes, R).
ck_gv_other(bin(Op, X, Y), _, R) :- memberchk(Op, ['==', '!=', '&&', '||']), !, ( ck_gv_other(X, yes, R) ; ck_gv_other(Y, yes, R) ).
ck_gv_other(cond(X, Y, Z), _, R) :- !, ( ck_gv_other(X, yes, R) ; ck_gv_other(Y, no, R) ; ck_gv_other(Z, no, R) ).
ck_gv_other(if(_, X, Y, Z), _, R) :- !, ( ck_gv_other(X, yes, R) ; ck_gv_other(Y, no, R) ; ck_gv_other(Z, no, R) ).
ck_gv_other(while(_, X, Y), _, R) :- !, ( ck_gv_other(X, yes, R) ; ck_gv_other(Y, no, R) ).
ck_gv_other(expr(_, X), _, R) :- !, ck_gv_other(X, yes, R).
ck_gv_other(T, _, _) :- functor(T, F, _), memberchk(F, [int, str, sizeof, sizeof_type, alignof_type, alignof_expr, typeof, offsetof, float]), !, fail.
ck_gv_other(T, _, R) :- T =.. [_|As], member(A, As), ck_gv_other(A, no, R).
%% A POINTER WHOSE ELEMENTS' FIELDS THE FUNCTION GIVES AWAY NAMES AN ARRAY (1.6.214): `for (int i = 0; i < n; i++) free(v[i].a);' leaves nothing certain of `v->a', which is `v[0].a', so the
%% state has no key of the pointer's own fields there, for a local, an own parameter and a plain one, and one that such a parameter of a function of the units takes: each field
%% is a slot (ck_hs_place/3). Every function where it is so was refused before
ck_arr_note(Units) :- ccl_nm_open('$ck_arr_of'), findall(f(F, Ps, B), ( ck_unit_item(Units, function(_, _, _, F, Ps, _, B)), atom(F), B \== none, \+ ck_library_fn(F) ), Fns),
    findall(G-I, ( member(f(G, Ps, B), Fns), nth1(I, Ps, param(_, P)), atom(P), \+ \+ ( ck_sub_term(X, B), nonvar(X), X = call(F1, [A]), F1 == id(free), nonvar(A), A = arrow(P1, _), P1 == id(P) ) ), Fr), nb_setval('$ck_arr_frees', Fr),
    findall(F-Ns, ( member(f(F, _, B), Fns), findall(N, ( ck_sub_term(X, B), nonvar(X), ck_arr_use(X, N) ), Ns0), Ns0 \== [], sort(Ns0, Ns1), ck_arr_copies(B, Ns1, Ns) ), L0), ( L0 == [] -> true ; ck_arr_rounds(5, Fns, L0, L), forall(member(F-Ns, L), ccl_nm_put('$ck_arr_of', F, Ns)) ).
ck_arr_use(call(C, As), N) :- nonvar(C), is_list(As), C = id(G), atom(G), nth1(I, As, A0), nonvar(A0), ( ck_strip_casts(A0, A1), ck_strip_move(A1, E), ck_arr_elem(E, N), ( G == free -> true ; catch(ck_consumes(C, I), _, fail) ) ; A0 = addr(E), ck_arr_elem(E, N), ck_releases(C, I) ).
ck_arr_use(call(C, As), N) :- C = id(G), atom(G), is_list(As), nb_getval('$ck_arr_frees', Fr), nth1(I, As, A0), nonvar(A0), memberchk(G-I, Fr), ck_strip_casts(A0, A), ( A = addr(index(Y, _)) ; A = bin('+', Y, _) ), ck_arr_base(Y, N).   % ... an element handed to a function that frees its field, `for (i = 0; i < n; i++) clear(&v[i]);' (1.6.214)
ck_arr_use(move(E), N) :- nonvar(E), ( ck_arr_elem(E, N) ; ck_arr_whole(E, N) ).
ck_arr_elem(E, _) :- var(E), !, fail.
ck_arr_elem(arrow(bin('+', Y, _), _), N) :- ck_arr_base(Y, N), !.
ck_arr_elem(member(X, _), N) :- nonvar(X), ( ck_arr_whole(X, N) ; ( X = member(_, _) ; X = arrow(_, _) ), ck_arr_elem(X, N) ), !.
ck_arr_whole(index(Y, _), N) :- ck_arr_base(Y, N).
ck_arr_whole(deref(bin('+', Y, _)), N) :- ck_arr_base(Y, N).
%% ... by its name, or by its place, `t->v'
ck_arr_base(E, _) :- var(E), !, fail.
ck_arr_base(id(N), N) :- atom(N).
ck_arr_base(E, E) :- ( E = arrow(X, F) ; E = member(X, F) ), atom(F), ck_arr_base(X, _).
ck_arr_rounds(0, _, L, L) :- !.
ck_arr_rounds(K, Fns, L0, L) :- findall(G-I, ( member(f(G, Ps, _), Fns), memberchk(G-Ns, L0), nth1(I, Ps, param(_, P)), memberchk(P, Ns) ), GIs),
    ( GIs == [] -> L = L0
    ; findall(F-Ns, ( member(f(F, _, B), Fns), ( memberchk(F-Ns0, L0) -> true ; Ns0 = [] ), findall(N, ( ck_sub_term(X, B), nonvar(X), X = call(id(G), As), member(G0-I, GIs), G0 == G, is_list(As), ccl_nth(I, As, A0), ck_strip_casts(A0, id(N)), atom(N) ), New), append(New, Ns0, Ns1), Ns1 \== [], sort(Ns1, Ns2), ck_arr_copies(B, Ns2, Ns) ), L1),
      ( L1 == L0 -> L = L0 ; K1 is K - 1, ck_arr_rounds(K1, Fns, L1, L) ) ).
%% ... and one that takes the pointer's value, or gives it: `own struct S *w = realloc(v, n); v = w;'
ck_arr_copies(B, Ns0, Ns) :- findall(A-C, ( ck_sub_term(X, B), nonvar(X), ( X = var(A, _, W) ; X = assign('=', L, W), nonvar(L), L = id(A) ), atom(A), nonvar(W), ck_arr_copied(W, C) ), Ps), ( Ps == [] -> Ns = Ns0 ; ck_arr_closed(Ps, Ns0, Ns) ).
ck_arr_copied(W0, C) :- ck_strip_casts(W0, W1), ck_strip_move(W1, W), ( W = id(C) -> true ; W = call(id(realloc), [A|_]), ck_strip_casts(A, A1), ck_strip_move(A1, id(C)) ), atom(C).
ck_arr_closed(Ps, Ns0, Ns) :- findall(N, ( member(A-C, Ps), ( memberchk(A, Ns0) -> N = C ; memberchk(C, Ns0), N = A ), \+ memberchk(N, Ns0) ), New0), ( New0 == [] -> Ns = Ns0 ; sort(New0, New), append(New, Ns0, Ns1), ck_arr_closed(Ps, Ns1, Ns) ).
ck_arr_ptr(N) :- nb_getval('$ck_arr_now', Ns), Ns \== [], memberchk(N, Ns).
ck_arr_param(F, P) :- ccl_nm_get('$ck_arr_of', F, Ns), memberchk(P, Ns).
%% THE ELEMENTS OF A LIBRARY OBJECT END WHERE A MEMBER ENDS THEM (1.6.214; [container.reqmts], [vector.capacity]/6, [string.require]/4, [unique.ptr.single.modifiers], [list.modifiers]): `int *p =
%% &v[0]; v.push_back(i); *p', `r = u.get(); u.reset(); *r', `it = l.begin(); l.erase(it); *it' and a string_view over a string that was assigned read freed memory with no word, since a
%% library class has no own field to the check. A local pointer, reference, iterator or view that a chain of the library's own members gave is told by its texts, under `p.$el': el(V) in the object
%% V, last(V, M) its element that M names, `back', `front' or `top', at(I) where the iterator I stands (ck_el_of/3, ck_el_place/3). Its borrow ends (ck_el_end/3)
%%   where a member ends every element: clear, assign and an assignment, a unique_ptr's and an optional's reset, a string's every member that changes it;
%%   where a vector may move its block, push_back and kin, of a local that nothing gave a capacity: no reserve, clear, pop_back, resize or erase of it stands in the function, no other function takes it and
%%   it was made by no move and no call (ck_el_tight/1); a program that reserves its room keeps its pointers;
%%   where pop_back, pop_front and pop end the last element, and erase of a list, a map or a set the one that its iterator names.
%% An object moved hands its elements to the one that takes it (ck_el_moved/6): `s = q.get(); { auto t = std::move(q); } *s'. The texts are dropped where the check does not see what
%% happens to the object: a function that takes it, a swap, a splice, a release, a member that no table names; and an object that a pointer, a reference or a closure names beside has none (ck_el_seen/1)
ck_el_note(N, T, R, St0, St) :- ccl_lang(cpp), atom(N), nonvar(R), R \== none, ( ck_is_ref(N) -> ck_el_place(R, St0, Ks) ; ck_el_pointer(T), ck_el_of(R, St0, Ks) ), Ks \== [], !, ck_el_put(N, Ks, St0, St).
ck_el_note(N, _, _, St0, St) :- ( nb_current('$ck_el_any', yes), atom(N) -> ck_el_put(N, [], St0, St) ; St = St0 ).
ck_el_put(N, Ks, St0, St) :- atom_concat(N, '.$el', K), atom_concat(N, '.$end', E),
    ( Ks == [] -> S = none ; S = far(Ks), nb_setval('$ck_el_any', yes) ), ck_el_set(N, K, S, St0, St1), ( ck_state(St1, E, _) -> ck_set(St1, E, none, St2) ; St2 = St1 ), ck_el_drop(at(N), St2, St).
ck_el_set(N, K, S, St0, St) :- ( ck_state(St0, K, _) -> ck_set(St0, K, S, St) ; S == none -> St = St0 ; ck_declare_under(St0, N, K, S, St) ).
ck_el_pointer(T) :- catch(ccl_resolve_type(T, T1), _, fail), ( T1 = ptr(_, _) -> true ; T1 = base(_, [struct(N, _)]), ck_el_walker(N) ).
%% the library's classes that point into another's elements
ck_el_walker(N) :- atom(N), ck_library_class(N), ( sub_atom(N, B, _, _, '.') -> sub_atom(N, 0, B, _, C) ; C = N ),
    memberchk(C, ['__wrap_iter', '__bounded_iter', '__list_iterator', '__list_const_iterator', '__forward_list_iterator', '__forward_list_const_iterator', '__deque_iterator', '__map_iterator', '__map_const_iterator', '__tree_iterator', '__tree_const_iterator',
        '__hash_map_iterator', '__hash_map_const_iterator', '__hash_iterator', '__hash_const_iterator', reverse_iterator, basic_string_view, span]).
%% what a value points into
ck_el_of(E, _, _) :- var(E), !, fail.
ck_el_of(E, St, Ks) :- ( E = member(_, _) ; E = arrow(_, _) ; E = index(_, _) ; E = id(_) ), ck_el_array(E), !, ck_el_place(E, St, Ks).   % ... the array as a pointer, `v[1].a'
ck_el_of(id(M), St, Ks) :- !, atom(M), \+ ck_is_ref(M), atom_concat(M, '.$el', K), ck_state(St, K, far(Ks)).
ck_el_of(addr(P), St, Ks) :- !, ck_el_place(P, St, Ks).
ck_el_of(bin(Op, A, _), St, Ks) :- memberchk(Op, ['+', '-']), !, ck_el_of(A, St, Ks).
ck_el_of(cast(_, A), St, Ks) :- !, ck_el_of(A, St, Ks).
ck_el_of(call(id(F), [A|_]), St, Ks) :- ck_el_result(F, R), \+ ck_el_word(F, A, release), ( R = ptr(_, _) -> true ; R = base(_, [struct(N, _)]), ck_el_walker(N) ), ck_el_object(A, F, St, Ks).
%% ... and what a place is in
ck_el_place(P, _, _) :- var(P), !, fail.
ck_el_place(id(M), St, Ks) :- !, atom(M), ck_is_ref(M), atom_concat(M, '.$el', K), ck_state(St, K, far(Ks)).
ck_el_place(member(P, _), St, Ks) :- !, ck_el_place(P, St, Ks).
ck_el_place(index(Q, _), St, Ks) :- ck_el_array(Q), !, ck_el_place(Q, St, Ks).   % an element of an array member, `&v[1].a[1]' (1.6.214)
ck_el_place(P, St, Ks) :- ( P = deref(Q) ; P = arrow(Q, _) ; P = index(Q, _) ), !, ck_el_of(Q, St, Ks).
ck_el_place(call(id(F), [A|_]), St, Ks) :- ck_el_result(F, R), ( R = ref(_, _) ; R = rref(_, _) ), ck_el_object(A, F, St, Ks).
%% an array, a reference's object among them
ck_el_array(E) :- ck_lib_obj_type(E, T0), catch(ccl_resolve_type(T0, T1), _, fail), ( T1 = ref(_, T2) -> catch(ccl_resolve_type(T2, arr(_, _)), _, fail) ; T1 = arr(_, _) ), !.
%% by its name, or by the symbol that the shipped library defines, `_ZNSt3__112basic_string...6appendEmc'
ck_el_library(F) :- ( cpp_library_function(F) -> true ; ck_std_symbol(F) ).
ck_el_result(F, R) :- atom(F), ck_el_library(F), catch(ccl_declared(F, fn(R0, _, _)), _, fail), ( ( R0 = ref(_, _) ; R0 = rref(_, _) ) -> R = R0 ; catch(ccl_resolve_type(R0, R), _, fail) ).
%% the object whose member answers: a container by its path, an iterator, or a place in one
ck_el_object(A, F, St, Ks) :- ck_el_box(A, V, C), !, ck_el_seen(V), ( ck_el_word(F, A, M), ck_el_last(C, _, M) -> Ks = [el(V), last(V, M)] ; Ks = [el(V)] ).
ck_el_object(A, _, St, Ks) :- ( A = addr(id(I)) ; A = id(I) ), atom(I), \+ ck_is_ref(I), !, ck_el_of(id(I), St, Ks0), sort([at(I)|Ks0], Ks).
ck_el_object(addr(P), _, St, Ks) :- ( ck_el_place(P, St, Ks) -> true ; ck_el_of(P, St, Ks) ), !.
ck_el_object(A, _, St, Ks) :- A = call(_, _), ( ck_el_place(A, St, Ks) -> true ; ck_el_of(A, St, Ks) ).
%% a container named by its path, and its class
ck_el_box(A, V, C) :- ( A = addr(Obj) -> true ; Obj = A ), nonvar(Obj), Obj \= call(_, _), ck_el_based(Obj, Obj1), ck_path(Obj1, V), atom(V), ck_lib_obj_type(Obj1, T), ck_el_class(T, _, C).
ck_el_based(member(E, '$base'), O) :- !, ck_el_based(E, O).
ck_el_based(O, O).
ck_el_class(T, N, C) :- catch(ccl_resolve_type(T, base(_, [struct(N, _)])), _, fail), atom(N), ck_library_class(N), ( sub_atom(N, B, _, _, '.') -> sub_atom(N, 0, B, _, C) ; C = N ), ck_el_kept(C, _).
%% the classes, and whether an element stays where it is when the object is moved
ck_el_kept(C, stays) :- memberchk(C, [vector, deque, list, forward_list, map, multimap, set, multiset, unordered_map, unordered_multimap, unordered_set, unordered_multiset, unique_ptr, queue, stack, priority_queue]), !.
ck_el_kept(C, moves) :- memberchk(C, [basic_string, optional]).
%% a member's word: `clear', `op.assign', `$ctor'
ck_el_word(F, A, M) :- ( A = addr(Obj) -> true ; Obj = A ), ck_lib_obj_type(Obj, T), catch(ccl_resolve_type(T, base(_, [struct(N, _)])), _, fail), atom(N), atom_concat(N, '.', Pre),
    (   atom_concat(Pre, Rest, F) -> ( atom_concat(Pre, _, Rest) -> M = '$ctor' ; ck_el_first_word(Rest, M) )
    ;   sub_atom(F, 0, _, _, '_ZNSt3__112basic_stringI'), sub_atom(F, B, 1, _, 'E'), B1 is B + 1, sub_atom(F, B1, _, 0, R1), ck_el_mangled(R1, M) ), !.
ck_el_first_word(Rest, M) :- atomic_list_concat([W|Ws], '.', Rest), ( W == op, Ws = [W1|_] -> atom_concat('op.', W1, M) ; M = W ).
ck_el_mangled(R, M) :- member(M, [append, assign, clear, erase, insert, replace, push_back, pop_back, resize, reserve, shrink_to_fit]), atom_length(M, L), atom_concat(L, M, P), atom_concat(P, 'E', P1), atom_concat(P1, _, R), !.
ck_el_mangled(R, 'op.assign') :- atom_concat(aSE, _, R), !.
ck_el_mangled(R, 'op.plus_assign') :- atom_concat(pLE, _, R).
%% the member that ends the element that another names
ck_el_last(vector, pop_back, back).
ck_el_last(basic_string, pop_back, back).
ck_el_last(C, pop_back, back) :- memberchk(C, [deque, list]).
ck_el_last(C, pop_front, front) :- memberchk(C, [deque, list, forward_list]).
ck_el_last(C, pop, top) :- memberchk(C, [stack, priority_queue]).
ck_el_last(queue, pop, front).
%% what a member does to the elements: all, grow, at, or none; no clause where the check does not know
ck_el_does(_, M, none) :- memberchk(M, ['$ctor', dtor, begin, end, rbegin, rend, before_begin, find, at, 'op.index', front, back, top, data, get, get_deleter, 'op.times', 'op.arrow', 'op.conv___self_view', emplace_hint, try_emplace, insert_or_assign, lower_bound, upper_bound, equal_range, rehash, sort, reverse, size, empty, length, capacity, c_str, value, value_or, has_value, count, contains, pop, pop_front, push_front, emplace_front, emplace_after, insert_after]), !.
ck_el_does(C, M, all) :- memberchk(C, [unique_ptr, optional]), !, memberchk(M, [reset, emplace, 'op.assign']), \+ ( C == optional, M == 'op.assign' ).
ck_el_does(_, M, all) :- memberchk(M, [clear, assign, 'op.assign']), !.
ck_el_does(basic_string, M, D) :- !, ( memberchk(M, [append, 'op.plus_assign', push_back, insert, resize, reserve]) -> D = roomy ; memberchk(M, [erase, replace, shrink_to_fit, pop_back]), D = all ).
ck_el_does(vector, M, D) :- !, ( memberchk(M, [push_back, emplace_back, insert, emplace, resize, reserve, shrink_to_fit]) -> D = grow ; memberchk(M, [pop_back, erase]), D = none ).
ck_el_does(deque, M, D) :- !, memberchk(M, [push_back, emplace_back, pop_back, resize, shrink_to_fit, erase]), D = none.
ck_el_does(_, erase, at) :- !.
ck_el_does(_, M, none) :- memberchk(M, [push_back, emplace_back, push, emplace, insert, resize, pop_back, erase_after, reserve]).
%% a reference whose object is gone is read
ck_el_read(St, N) :- ( nb_current('$ck_el_any', yes), ck_is_ref(N), atom_concat(N, '.$end', K), ck_state(St, K, dangling(P)) -> ck_fail_dangling(N, P) ; true ).
%% ---- a call
ck_el_call(F, Args, St0, St) :- nb_current('$ck_el_any', yes), is_list(Args), !,
    (   F = id(G), atom(G), ck_el_library(G) -> ( ck_lib_member(G), Args = [A|As], ck_el_member(G, A, As, St0, St1) -> St = St1 ; ck_el_taken(Args, 1, F, St0, St) )
    ;   ck_el_taken(Args, 1, F, St0, St1), ck_el_far_calls(St1, St) ).
ck_el_call(_, _, St, St).
ck_el_member(F, A, As, St0, St) :- ck_el_box(A, V, C), !, ( ck_el_word(F, A, M) -> true ; M = '$unknown' ),
    (   ck_param_const_pointee(id(F), 1) -> St1 = St0
    ;   ck_el_does(C, M, D) -> ck_el_done(D, M, V, C, As, St0, St1)
    ;   ck_el_drop(V, St0, St1) ),
    ck_el_moved(As, 2, F, V, St1, St2), ck_el_taken(As, 2, id(F), St2, St).
%% an iterator's own members: a step names another element; a view made by its constructor
ck_el_member(F, addr(id(I)), As, St0, St) :- atom(I), ck_local_type(I, T), ck_el_pointer(T), !, ck_el_word(F, addr(id(I)), M),
    (   M == '$ctor' -> ( As = [R|_], ( ck_el_of(R, St0, Ks) -> true ; ck_el_object(R, F, St0, Ks) ) -> ck_el_put(I, Ks, St0, St) ; ck_el_put(I, [], St0, St) )
    ;   M == 'op.assign', As = [R|_] -> ( ck_el_of(R, St0, Ks) -> true ; Ks = [] ), ck_el_put(I, Ks, St0, St)
    ;   ck_param_const_pointee(id(F), 1) -> St = St0
    ;   ck_el_drop(at(I), St0, St) ).
ck_el_done(none, M, V, C, _, St0, St) :- ( ck_el_last(C, M, W) -> ck_el_end(last(V, W), V, St0, St) ; memberchk(M, [push_back, emplace_back, push, emplace, insert, push_front, emplace_front, resize, erase]) -> ck_el_drop(last(V, _), St0, St) ; St = St0 ).
ck_el_done(all, _, V, _, _, St0, St) :- ck_el_end(el(V), V, St0, St).
ck_el_done(roomy, _, V, _, _, St0, St) :- ( ck_el_calls(V, [reserve]) -> ck_el_drop(V, St0, St) ; ck_el_end(el(V), V, St0, St) ).
ck_el_done(grow, _, V, _, _, St0, St) :- ( ck_el_tight(V) -> ck_el_end(el(V), V, St0, St) ; ck_el_drop(V, St0, St) ).
ck_el_done(at, _, V, _, As, St0, St) :- ( As = [A], ck_el_erased(A, I) -> ck_el_end(at(I), V, St0, St1), ck_el_ends([I], V, St1, St) ; ck_el_drop(V, St0, St) ).
%% the iterator that erase takes by its name, through the conversion to a const one
ck_el_erased(id(I), I) :- !, atom(I), ck_local_type(I, T), ck_el_pointer(T).
ck_el_erased(stmt_expr(block(Is)), I) :- member(expr(_, call(id(_), [addr(id(_)), id(I)])), Is), atom(I), ck_local_type(I, T), ck_el_pointer(T), !.
%% the end of what the text X tells, by the object V: a dangling borrow; a reference's under a key of its own
ck_el_end(X, V, St0, St) :- St0 = st(Frs), findall(N, ( member(fr(Os, _), Frs), member(K-far(Ts), Os), atom_concat(N, '.$el', K), memberchk(X, Ts) ), Ns), ck_el_ends(Ns, V, St0, St).
ck_el_ends([], _, St, St).
ck_el_ends([N|Ns], V, St0, St) :- ( ck_is_ref(N) -> atom_concat(N, '.$end', K), ck_el_set(N, K, dangling(V), St0, St1) ; ck_state(St0, N, _) -> ck_set(St0, N, dangling(V), St1) ; ck_declare_under(St0, N, N, dangling(V), St1) ), ck_note_replaced([V]), ck_el_ends(Ns, V, St1, St).
%% the texts X, or every text of the object X, are told no more
ck_el_drop(X, St0, St) :- St0 = st(Frs), findall(K-Ts1, ( member(fr(Os, _), Frs), member(K-far(Ts), Os), atom_concat(_, '.$el', K), findall(Y, ( member(Y, Ts), \+ ck_el_text_of(X, Y) ), Ts1), Ts1 \== Ts ), KTs), ck_el_puts(KTs, St0, St).
ck_el_text_of(X, Y) :- ( atom(X) -> ( Y = el(X) ; Y = last(X, _) ) ; \+ X \= Y ), !.
ck_el_puts([], St, St).
ck_el_puts([K-Ts|KTs], St0, St) :- ( Ts == [] -> S = none ; S = far(Ts) ), ck_set(St0, K, S, St1), ck_el_puts(KTs, St1, St).
%% an object given by a move: its elements are the taker's, where the taker is a container whose elements stay
ck_el_moved([], _, _, _, St, St).
ck_el_moved([A|As], I, F, V, St0, St) :-
    (   ck_el_box(A, Q, C), Q \== V, ck_callee_params(id(F), Ps), ccl_nth(I, Ps, param(rref(_, _), _)) -> ( ck_el_kept(C, stays), ck_el_seen(V) -> ck_el_hand(Q, V, St0, St1) ; ck_el_drop(Q, St0, St1) )
    ;   St1 = St0 ), I1 is I + 1, ck_el_moved(As, I1, F, V, St1, St).
ck_el_hand(Q, V, St0, St) :- St0 = st(Frs), ck_key_root(V, VR), findall(K-Ts1, ( member(fr(Os, _), Frs), member(K-far(Ts), Os), atom_concat(_, '.$el', K), memberchk(el(Q), Ts), findall(Y1, ( member(Y, Ts), Y \= last(Q, _), ( Y == el(Q) -> Y1 = el(V) ; Y1 = Y ) ), Ts0), sort(Ts0, Ts1) ), KTs),
    ck_el_puts(KTs, St0, St1), findall(N, ( member(K-_, KTs), atom_concat(N, '.$el', K), ck_state(St1, N, borrow(_)) ), Ns), ck_set_all(St1, Ns, borrow(VR), St).
%% an object handed to a function that may change it, and one that an unknown function may reach
ck_el_taken([], _, _, St, St).
ck_el_taken([A|As], I, F, St0, St) :- ( ck_el_box(A, V, _), \+ ck_param_const_pointee(F, I) -> ck_el_drop(V, St0, St1) ; ( A = addr(id(N)) ; A = id(N) ), atom(N), \+ ck_param_const_pointee(F, I) -> ck_el_drop_under(N, St0, St1) ; St1 = St0 ), I1 is I + 1, ck_el_taken(As, I1, F, St1, St).
ck_el_drop_under(N, St0, St) :- ck_el_objects(St0, Vs), findall(V, ( member(V, Vs), V \== N, ck_key_root(V, N) ), Vs1), ck_el_drop_all(Vs1, St0, St).
ck_el_far_calls(St0, St) :- ck_el_objects(St0, Vs), findall(V, ( member(V, Vs), ck_key_root(V, R), ( \+ ck_is_local(R) ; ck_is_ref(R) ; ck_is_param(R), ck_local_type(R, T), ck_is_pointer_type(T) ) ), Vs1), ck_el_drop_all(Vs1, St0, St).
ck_el_objects(st(Frs), Vs) :- findall(V, ( member(fr(Os, _), Frs), member(K-far(Ts), Os), atom_concat(_, '.$el', K), member(el(V), Ts) ), Vs0), sort(Vs0, Vs).
ck_el_drop_all([], St, St).
ck_el_drop_all([V|Vs], St0, St) :- ck_el_drop(V, St0, St1), ck_el_drop_all(Vs, St1, St).
%% an object that the function names nowhere but in calls, at its members and where it returns it
ck_el_seen(V) :- ck_key_root(V, R), nb_getval('$ck_el_seen', L), ( memberchk(R-A, L) -> true ; nb_getval('$ck_body0', B), ( ck_el_beside(B, R) -> A = no ; A = yes ), nb_setval('$ck_el_seen', [R-A|L]) ), A == yes, ( ck_is_local(R) -> true ; ck_is_param(R) ).
ck_el_beside(T, R) :- compound(T),
    (   T = id(N) -> N == R
    ;   T = call(F, As), is_list(As) -> ( ck_el_beside(F, R) ; member(A, As), A \== id(R), A \== addr(id(R)), ck_el_beside(A, R) )
    ;   ( T = member(id(_), _) ; T = arrow(id(_), _) ; T = return(_, id(_)) ) -> fail
    ;   T = addr(member(id(N), _)), N == R -> true
    ;   T =.. [_|Xs], member(X, Xs), ck_el_beside(X, R) ), !.
%% a local vector that its function gives no room
ck_el_tight(V) :- ck_key_root(V, V), ck_is_local(V), \+ ck_is_param(V), \+ ck_is_ref(V), \+ ck_el_calls(V, [reserve, clear, pop_back, resize, erase, swap, shrink_to_fit, assign, 'op.assign', capacity]), nb_getval('$ck_body0', B),
    \+ ( ck_sub_term(X, B), nonvar(X), ( X = var(N, _, I), N == V, I \== none ; X = call(id(F), As), atom(F), is_list(As), nth1(J, As, A), ( A == id(V) ; A == addr(id(V)) ), ( \+ ck_el_library(F) ; J > 1 ; \+ ck_lib_member(F) ; ck_el_word(F, A, '$ctor'), As = [_|Rs], member(R, Rs), ck_el_box(R, _, _) ) ) ).
%% the function calls one of these members of V
ck_el_calls(V, Ms) :- nb_getval('$ck_body0', B), ck_sub_term(X, B), nonvar(X), X = call(id(F), [A|_]), atom(F), ck_el_box(A, V1, _), V1 == V, ck_el_word(F, A, M), memberchk(M, Ms), !.
%% C++: A REFERENCE BOUND TO A VALUE -- the temporary C++ makes for it, no place to borrow -- has its initializer walked
%% for what it does (1.6.13): until 1.6.13 the walk was left out with the borrow, so `const int &r = consume(move(p));'
%% and `const int &r = c(move(p)) ? b : b;' moved p unseen, and the `free(p)' after each was taken, a double free
ck_ref_value_init(T0, T, Init0, none, St0, St) :- T \== T0, Init0 \== none, !, ck_expr(Init0, St0, St).
ck_ref_value_init(_, _, _, _, St, St).

%% what a right-hand side is to a slot: an owner (moved in), a null, a borrow, or a fresh value
ck_kind(E, _, null) :- ck_null(E), !.
ck_kind(assign('=', _, R), _, null) :- ck_chained_null(R), !.   % `r->name = r->note = NULL;' (1.6.214; C17 6.5.16/3): the value stored was `a borrow stored where it cannot be followed'
ck_kind(ccast(_, rref(_, T), E), St, K) :- catch(ccl_resolve_type(T, R), _, fail), ( R = ptr(_, _) ; ccl_is_arith(R) ), !, ck_kind(E, St, K).   % an xvalue cast of a scalar is the object it names (0.201: `std::move(p)' of a plain pointer is `static_cast<T *&&>(p)', cpp_scalar_xvalue/2)
ck_kind(id(N), St, borrow(P)) :- atom(N), ck_holder(N), \+ ck_arrlocal(N), ck_held_borrow(St, N, P), !.   % A HOLDER'S VALUE IS WHAT IT HOLDS, before the rule of a plain local with no state (1.6.127): `*out = t;' over a local record t that holds a local's address was built -- t's own key has no state, and the value was a null's
ck_kind(E, St, null) :- ( E = index(_, _) ; E = member(_, _) ), ck_elem_key(E, K), ck_elem_holds(St, K, Ss, yes), \+ ( member(S, Ss), S \== none ), !.   % an element that was given a null (1.6.214)
ck_kind(E, St, null) :- ck_plain_value(St, E, null), !.                % a copy of a null pointer, or of a plain local with no state (0.99), and its sum (0.299); an anchored pointer's value is no null: an own slot takes it as new memory
ck_kind(move(id(N)), St, K) :- ck_ref_record(N, St), !, ck_kind(move(deref(id(N))), St, K).
ck_kind(move(E), St, K) :- ( ck_hs_taken(E, St, _) ; ck_hs_object(E, St, _) ), !, K = fresh.             % ... and a slot behind a pointer (1.6.214)
ck_kind(move(E), _, fresh) :- ck_own_elem(E, _), !.                  % an element moved out: an owner, complete
ck_kind(move(E), St, K) :- ( ck_path(E, P) -> true ; ck_struct_path(E, St, P) ), ck_by_value(E), ck_own_under(St, P, Fs), Fs \== [], !, ck_kind(E, St, K).   % a struct with owners moved whole: the value's kind, the fields going in ck_expr
ck_kind(move(E), St, K) :- !, ( ( ck_owner_path(St, E, P) ; ck_tg_owner(E, St, P) ) -> K = owner(P) ; ck_moves_library(E) -> ck_kind(E, St, K) ; ck_name(E, N), ck_fail(move_of_non_owner, N, move(E)) ).   % a library class's value: the kind its own form has (ck_moves_library)
ck_kind(E, St, owner(P)) :- ck_owner_path(St, E, P), !.
ck_kind(E, St, borrow(P)) :- ck_borrows_from(E, St, P), !.
ck_kind(E, _, borrow(static(N))) :- ck_static_value(E), !, ck_static_name(E, N).   % STATIC STORAGE, a borrow that nothing ends (0.294, ck_static_name/2)
ck_kind(_, _, fresh).
ck_chained_null(E) :- ( E = assign('=', _, R) -> ck_chained_null(R) ; ck_null(E) ).
ck_plain_copy(St, P, How) :- atom(P), ( ck_state(St, P, S) -> ( memberchk(S, [null, none]) -> How = null ; S == anchor, ck_anchored_pointer(P), How = anchor ) ; ck_is_local(P), How = null ).   % A COPY OF A LOCAL THAT HOLDS NOTHING THE CHECK FOLLOWS (none) IS NULL TO THE CHECK, as a copy of a local with no state is (1.6.18): a pointer that its null test found null, copied in its branch, was new memory
%% A POINTER VALUE THAT HOLDS NO MEMORY THE CHECK FOLLOWS IS NO NEW MEMORY (0.299; C17 6.5.6/8, the sum points into the
%% object that its pointer operand points into): the value of a plain local that holds none -- null or no state, How =
%% null; or a pointer local whose address is taken, `anchor', whose value any write through that address gives
%% (ck_anchor_addrs/3), How = anchor -- and that value plus or minus an integer, or cast, is no new memory, as a copy of
%% a null is (0.99): a plain local declared or assigned so is null to the check, and a plain slot takes it. An own slot
%% takes a value of How = null as a null (ck_kind/3), and an anchored pointer's value as new memory, as before 0.299:
%% the memory that a library function writes through an out-parameter is not followed, and getline's is new memory.
%% Why: after `strtod(s, &end)', `char *rest = end + 2;' was fresh memory to the check, `plain pointer not consumed:
%% 'rest'' at the return, and so was `char *rest = end;', `rest = end + 2' and `char *p = end; while (*p == ' ') p++;'
%% -- the Ambitious session's finding 29 -- and `char *rest = end + 1' over a null `end' with no call at all. A value of
%% an owner, of a loose pointer or of a borrow is not this one: each is a borrow of what it holds (ck_borrows_from/3),
%% and a pointer that a free left `none' stays as it was
ck_plain_value(_, id(N), null) :- atom(N), ccl_lang(c), ck_undeclared_name(N), !.   % A NAME THAT NOTHING DECLARES (1.6.85) holds no memory to the check: the lowering's `use of undeclared identifier' comes first, as clang's does -- `void *p = foo;' was `plain pointer not consumed: 'p''
ck_plain_value(_, E, null) :- ck_int_valued(E), \+ catch(ccl_const_eval(E, 0), _, fail), !.   % AN INTEGER FOR A POINTER (1.6.86; in C++, through its cast, since 1.6.97) holds no memory to the check: the lowering's clang words, `incompatible integer to pointer conversion', come -- `char *s = 'a';' and `int *p = 5;' were `plain pointer not consumed'
ck_plain_value(St, id(P), How) :- !, ck_plain_copy(St, P, How).
ck_plain_value(St, bin(Op, A, B), How) :- memberchk(Op, ['+', '-']), !, ( ck_pointer_operand(A) -> ck_plain_value(St, A, How) ; Op == '+', ck_pointer_operand(B) -> ck_plain_value(St, B, How) ).
ck_plain_value(St, E, How) :- ck_stepped(E, L), !, ck_plain_value(St, L, How).   % `k = q++' over a q that holds no memory (1.6.214)
ck_plain_value(St, cast(_, E), How) :- !, ck_plain_value(St, E, How).
ck_plain_value(St, ccast(_, _, E), How) :- ck_plain_value(St, E, How).
ck_plain_value(St, call(id(F), As), How) :- atom(F), ck_library_place(F, As, A), ck_plain_value(St, A, How).   % a place in an argument's object, as plain as that argument (1.6.81, 1.6.83)
%% A CONDITIONAL WHOSE ARMS HOLD NO MEMORY THAT THE CHECK FOLLOWS (1.6.98): each arm plain or static storage, the value plain --
%% an anchor where an arm is one, else null. `q = strchr(q ? q : g, 'y')' with q null and g a global array was new memory to
%% the check, `plain pointer not consumed', as no rule asked a conditional's arms
ck_plain_value(St, cond(_, A, B), How) :- ck_plain_arm(St, A, HA), ck_plain_arm(St, B, HB), !, ( ( HA == anchor ; HB == anchor ) -> How = anchor ; How = null ).
%% AN INTEGER PLUS A POINTER IS THE POINTER MOVED (C17 6.5.6/8; 1.6.80): `p = 2 + p' was `plain pointer not consumed', the rules taking
%% the left operand alone for the pointer
ck_int_plus_ptr(A, B) :- \+ ck_addr_operand(A), ck_addr_operand(B).
ck_undeclared_name(N) :- \+ ck_local_type(N, _), \+ catch(ccl_declared(N, _), _, fail), \+ ccl_enum_value(N, _).   % (1.6.85, ck_plain_value/3)
%% ... in an array's bound, before the function's walk: a name that is no parameter's and no declaration's of the body either (1.6.209; 1.6.208 asked the
%% read's scope, which has none of them any more, and `static int a[n];' over a local n was built)
ck_bound_unnamed(B, Ps, Body, N) :- ccl_named_in(X, B), X = id(N), atom(N), ck_undeclared_name(N), \+ catch(ccl_typedef_of(N, _), _, fail), \+ sub_atom(N, 0, _, _, '__'), \+ ( member(P, Ps), arg(2, P, N0), N0 == N ),
    \+ ( ck_sub_term(V, Body), compound(V), V = var(N1, _, _), N1 == N ), !.
ck_plain_arm(_, E, null) :- ( ck_null(E) ; ck_static_value(E) ), !.   % a conditional's arm (1.6.98, ck_plain_value/3)
ck_plain_arm(St, E, How) :- ck_plain_value(St, E, How).
%% ... no null pointer constant, `0' or C's NULL, `(void *)0', which clang takes and the check follows as before 1.6.86 (mended after
%% chain87's compile gate: twelve fixtures of the safe part, loop_pass_leak.c among them, changed their words)
ck_int_valued(E) :- compound(E), functor(E, F, 1), memberchk(F, [int, uint, long, ulong]), !.   % a character constant is the next clause's, by its type (1.6.131)
ck_int_valued(E) :- catch(( ccl_type_of(E, T), T \== unknown, ccl_is_integer(T) ), _, fail), !.
ck_addr_operand(E) :- ck_pointer_operand(E), !.
ck_addr_operand(E) :- catch(ccl_type_of(E, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, arr(_, _)), _, fail).   % an array, which decays
ck_pointer_operand(E) :- catch(ccl_type_of(E, T), _, fail), T \== unknown, !, ck_is_pointer_type(T).
ck_pointer_operand(E) :- ck_ref_view(E, V), V \== E, catch(ccl_type_of(V, T), _, fail), T \== unknown, ck_is_pointer_type(T).   % C++: `l.items[i]' over `struct value &l', whose object the check has as a pointer's (1.6.214)
%% an anchored local that is a pointer: its value is a pointer that no rule follows (an anchored array's value is a
%% borrow of the array, ck_borrows_from/3)
ck_anchored_pointer(P) :- ck_local_type(P, T), ck_is_pointer_type(T).
ck_name(E, N) :- ( ck_path(E, N) -> true ; N = E ).

%% an own slot -- an owner, an own field (Key), or an untracked own place (none) --
%% receives a value: an owner is consumed into it and its own fields come along
%% (a tied owner only into a slot within its tie), a null makes it null, a
%% fresh value makes it live (an own result tied to an argument, the same
%% rule), a borrow is refused
ck_into_own(Key, R, Form, St0, St, Kind) :-
    ck_kind(R, St0, Kind),
    (   Kind = owner(P) -> ck_strip_move(R, E), ck_base_use(E, St0, St1), ck_tie_kept(St1, P, Key, Form), ck_under_states(St1, P, Src), ck_unset_carried(St1, P, Key, Src, Us, St1u), ck_consume(P, move, Form, St1u, St2, Prior), New = Prior, ck_transfer(St2, Src, P, Key, St3c), ck_mh_carry(Src, P, Key, Form, St0, St3c, St3a), ck_gv_moved(P, Key, St3a, St3b), ck_complete_rest(St3b, Key, Prior, St3d), ck_set_all(St3d, Us, unset, St3)
    ;   Kind = null -> ck_expr(R, St0, St3), New = null
    ;   Kind = borrow(P) -> ( ck_state(St0, P, loose) -> ck_expr(R, St0, St3a), ck_set(St3a, P, none, St3b), ( Key == none -> St3 = St3b ; ck_retarget(St3b, P, Key, St3) ), New = live   % the owner takes loose memory over
                              ; ck_own_elem(R, K0) -> ck_slot_name(R, EN), ck_slot_kind(K0, elem_not_moved, Kd0), ck_fail(Kd0, EN, Form)   % an own array's element, its array's still (0.307)
                              ; P = static(N) -> ck_fail(borrow_stored, N, Form)   % static storage, which no owner frees (0.294)
                              ; ck_fail(borrow_stored, P, Form) )
    ;   ck_strip_move(R, E), ( ck_call_tie(E, St0, PR) -> ( Key \== none, ck_within(St0, Key, PR) -> true ; ck_fail(tie_escapes, Key, Form) ) ; true ),
        ck_expr(R, St0, St3a), New = live,
        ( Key == none -> St3m = St3a ; ck_alloc_mode_at(E, St0, Mode), ck_set_fields(St3a, Key, Mode, Form, St3n), ck_ret_nulls(E, Key, St3n, St3g), ck_gv_born(Key, E, St3g, St3h), ck_ra_note(Key, E, St0, St3h, St3m) ), ck_mh_made(E, St0, Cs), ck_mh_carry(Cs, '$mk', Key, Form, St0, St3m, St3) ),   % its fields: complete, zeroed, or garbage
    (   Key == none -> St = St3
    ;   ck_state(St3, Key, Cur) -> ( Cur == live -> ( ck_kept_old(St3, Key, O) -> ck_set(St3, O, loose, St4), ck_set(St4, Key, New, St5) ; ck_fail(owner_overwritten, Key, Form) ) ; ck_set(St3, Key, New, St5) ), ck_io_stored(Key, St5, St)
    ;   St = St3 ).
%% THE BLOCK OF AN OWNER THAT REALLOC COULD NOT GROW IS THE OWNER'S STILL (1.6.214; C17 7.22.3.5/4): `own int *w = realloc(b->d, n); if (!w) return; b->d = w;' was `borrowed struct
%% left incomplete' over b->d, C's own way to grow a buffer. The result keeps the owner's name beside its state, `w.$ra' ra(K), until K is given away again, and its
%% null test finds K whole; and what the block's own fields held they hold in the new one, `w->a' where `h->a' was live
ck_ra_note(Key, E0, StP, St0, St) :- atom_concat(Key, '.$ra', KR), ck_strip_casts(E0, E),
    (   E = call(id(realloc), [A0|_]), ck_strip_casts(A0, A1), ck_strip_move(A1, A), ck_path(A, K), ck_state(StP, K, live) -> ck_under_states(StP, K, Src), ( ck_own_keys(Src, []) -> ck_own_under(St0, Key, Fs), ck_set_all(St0, Fs, live, St1) ; ck_transfer(St0, Src, K, Key, St1) ), ck_gv_moved(K, Key, St1, St2), ( K == Key -> St = St2 ; ck_key_root(Key, V), ck_put_key(V, KR, ra(K), St2, St3), ck_ra_ties(K, StP, St3, St), nb_setval('$ck_ra_any', yes) )
    ;   ( ck_state(St0, KR, ra(_)) -> ck_set(St0, KR, none, St1) ; St1 = St0 ), ( E = call(id(realloc), [A0|_]), ck_strip_casts(A0, A1), ck_strip_move(A1, A), ck_path(A, K), K \== Key, ck_state(StP, K, null), ck_state(St1, K, moved) -> ck_set(St1, K, null, St) ; St = St1 ) ).   % ... of a null, `own int *v = NULL; own int *t = realloc(v, n); if (!t) return v;', nothing: v is null still
%% ... AND A PLAIN POINTER'S RESULT KEEPS THE OWNER TOO (1.6.214): `char *q = realloc(b->data, n); if (!q) return; b->data = q;' and `q = realloc(d, n); if (!q) { free(d); return; }'
%% of an own d were `a borrowed struct's own field not whole' and `use after move', C's plainest way to grow a buffer, in every version
ck_ra_plain(N, E0, StP, St0, St) :-
    (   ck_strip_casts(E0, call(id(realloc), [A0|_])), ck_strip_casts(A0, A1), ck_strip_move(A1, A), ck_path(A, K), K \== N, ck_state(StP, K, live)
    ->  atom_concat(N, '.$ra', KR), ck_put_key(N, KR, ra(K), St0, St), nb_setval('$ck_ra_any', yes)
    ;   St = St0 ).
ck_ra_null(T, St0, St) :- ( atom_concat(T, '.$ra', KR), ck_state(St0, KR, ra(K)), ck_state(St0, K, moved) -> ck_own_under(St0, K, Fs), ck_set_all(St0, [K|Fs], live, St1), ck_gv_moved(T, K, St1, St2), ck_set(St2, KR, none, St3), findall(TK, ( ck_declared_tie_to(K, TK), ck_state(St3, TK, dangling(K)) ), TKs), ck_set_all(St3, TKs, borrow(K), St) ; St = St0 ).
%% ... with the members that are tied to it, but those that dangled before the call
ck_ra_ties(K, StP, St0, St) :- findall(TK, ( ck_declared_tie_to(K, TK), ck_state(StP, TK, dangling(_)) ), TKs), ck_ra_ties_(TKs, St0, St).
ck_ra_ties_([], St, St).
ck_ra_ties_([TK|TKs], St0, St) :- ck_set(St0, TK, dangling(TK), St1), ck_ra_ties_(TKs, St1, St).
ck_declared_tie_to(R, K) :- nb_getval('$ck_ties', Ts), member(K-R0, Ts), R0 == R.
ck_ra_end(K, St0, St) :- ( nb_getval('$ck_ra_any', yes), St0 = st(Frs), findall(KR, ( member(fr(Os, _), Frs), member(KR-ra(K0), Os), K0 == K ), KRs), KRs \== [] -> ck_set_all(St0, KRs, none, St) ; St = St0 ).
%% ... `char *old = *out; ... *out = q; free(old);' (1.6.214): the block that a parameter's pointee held is the local's that copied its pointer
%% whole, its one write, and is that local's to free
ck_kept_old(St, Key, O) :- atom(Key), atom_concat('*', P, Key), ck_released(P), nb_getval('$ck_body0', B), findall(O0, ( ck_sub_term(X, B), nonvar(X), X = var(O0, _, I), atom(O0), nonvar(I), ck_strip_casts(I, I1), I1 == deref(id(P)) ), Os0), sort(Os0, Os),
    atom_concat('$io:', P, KI), ck_state(St, KI, none), member(O, Os), findall(x, ck_ptr_write(B, O, _), [_]), ck_state(St, O, borrow(Q)), ( Q == P ; Q == Key ), !.
%% a plain slot (named, for the warning) receives a value: an owner's pointer
%% or a borrow may not be stored there -- but the address of a plain local (a
%% borrow of its anchor) may, as C has always had it: nothing consumes an
%% anchor; a fresh value that is not static has no owner behind it, a warning
%% ... AND A MEMBER OF NEW MEMORY THAT A LOCAL HOLDS IS SUCH A SLOT (1.6.214): `own char *p = strdup("x"); s->ud = p;' over `own struct sub *s = calloc(...)' was `an owner stored in a plain
%% slot', and over a second name of p `a borrow stored where it cannot be followed'. The key `s->ud' holds the borrow, which goes where the memory goes (ck_mh_carry/7)
ck_into_plain(_, R, Form, unknown, St0, St) :- Form = assign('=', L, _), ck_mh_owner(L, St0, B), ck_kind(R, St0, Kind), ( Kind = owner(P), R \= move(_) ; Kind = borrow(P), \+ ck_state(St0, P, anchor) ), atom(P), ( P \== B ; ck_mh_value_of(R, St0, B) ),
    ( ck_short_lived(P) -> true ; ck_is_param(P), nb_current('$ck_fn', F), nb_getval('$ck_fl2_in', Ins), memberchk(F, Ins) ), !,   % ... a parameter's where the memory never leaves the function, `v[i] = argv[i]'
    ck_expr(R, St0, St1), ck_mh_put(L, B, P, St0, St1, St).
ck_into_plain(Name, R, Form, W, St0, St) :-
    ck_kind(R, St0, Kind),
    (   Kind = owner(P), R \= move(_), ck_local_slot(W) -> ck_expr(R, St0, St1), ck_anchor_stored(W, P, Form, St1, St)   % a local's slot borrows the owner (1.6.127, ck_local_slot/1)
    ;   Kind = owner(P) -> ck_fail(owner_stored, P, Form)
    ;   Kind = borrow(P) -> (   ck_state(St0, P, anchor) -> ck_expr(R, St0, St1), ck_anchor_stored(W, P, Form, St1, St)
                            ;   P = static(_) -> ck_expr(R, St0, St1a), ck_static_at(W, P, St1a, St1), ck_mem_unhold(Form, St1, St)
                            ;   ck_local_slot(W) -> ck_expr(R, St0, St1), ck_anchor_stored(W, P, Form, St1, St)   % ... and any other borrow: a parameter's, an owner's, new memory's (1.6.127)
                            ;   ck_state(St0, P, loose) -> ck_fail(untied, Name, Form)             % stored, still nobody's
                            ;   ck_il_slot(Name) -> ck_expr(R, St0, St)   % AN INITIALIZER LIST'S ARRAY hands its items to the library object, which holds the borrow (ck_lib_handed/4, 0.216): `std::vector<int *> v{p}' over a parameter p was borrow_stored
                            ;   ( W == out ; W == unknown ), ck_flow_carried(P, Form) -> ck_expr(R, St0, St1), ck_mem_given(Form, P, St1, St)   % a parameter's borrow stored where the function's flow carries it to the caller (1.6.127, ck_flow_carried/2)
                            ;   ck_fail(borrow_stored, P, Form) )
    ;   Kind == null -> ck_expr(R, St0, St1a), ck_unhold_at(W, St1a, St1), ck_mem_unhold(Form, St1, St)
    ;   ( ck_static_value(R) -> true ; ck_loaded_value(R) -> true ; ck_plain_value(St0, R, anchor) -> true ; ck_static_record(R) -> true ; ck_class_made(Form) -> true ; ck_fail(untied, Name, Form) ), ck_expr(R, St0, St1a), ck_static_at(W, static(Name), St1a, St1), ck_mem_unhold(Form, St1, St) ).   % what a plain slot held goes into a plain slot (0.290, ck_loaded_value/1), and an anchored pointer's value (0.299, ck_plain_value/3)
%% ... a slot of a class with a destructor made of a call's value (1.6.214): the object owns what it holds, and what destroys the slot destroys it, `S arr[2] = {1, add(S(2),
%% 3)};' over `S add(S a, const S &b) { return a; }', which was refused; an assignment over a live one is a call by now
ck_class_made(assign('=', L, _)) :- ccl_lang(cpp), catch(( ccl_type_of(L, T), cpp_class_of_type(T, C), cpp_dtor(C, _) ), _, fail), !.
%% A RECORD'S VALUE WHOSE POINTERS ARE STATIC STORAGE'S HAS NO OWNER TO ASK FOR (1.6.129; found at 1.6.69): `new O{11, &g, 12}' over
%% `struct O { R a; int z; }' and `struct R { int k; int *p; }' -- the desugaring's `*$new = (O){11, &g, 12}' -- and C's
%% `*r = (struct R){1, &g}' were `no owner behind', the literal a fresh value that no rule named; each item is a null,
%% a value of static storage, a value that carries no pointer, or a braced list of such -- the items' rule of a local
%% record that its function fills with static values (ck_static_items/1, 1.6.35)
ck_static_record(compound_lit(T, init(Items0))) :- \+ catch(ccl_resolve_type(T, arr(_, _)), _, fail), findall(I, ( member(I, Items0), \+ ( I = item(_, V), nonvar(V), ck_ref_copied(T, V) ) ), Items), ck_static_items(Items).   % (a value read through a reference is copied, 1.6.214)
ck_il_slot(Name) :- atom(Name), atom_concat('$il', _, Name).
%% A SLOT OF A LOCAL'S OWN STORAGE HOLDS THE BORROW THAT IT IS GIVEN (1.6.127): a pointer member of a local record, an element of
%% a local array of pointers. 0.217 held a local's address there (ck_anchor_stored/5); every other borrow was refused --
%% `struct tok t = { s, n };' over a parameter s `a borrow stored where it cannot be followed', `t.s = m;' over an owner m
%% `an owner stored in a plain slot', over new memory `no owner behind' -- where clang builds each and the slot's state
%% follows the borrow as a local pointer's does: the holder may not leave with it (ck_held_borrow/3), a read of what it
%% holds after the owner's free or the block's end is `borrow_after_move' (ck_held_read/2), and the memory stays its
%% pointer's to give back. A slot that outlives the function is as before
ck_local_slot(local(E1)) :- ck_held_key(E1, _, _), ck_root(E1, _, _), !.   % a place that a key holds; another is refused as before
ck_local_slot(key(_, _, _)).
ck_local_slot(temp).
ck_local_slot(given).
ck_local_slot(handed).
%% THE ADDRESS OF A LOCAL STORED IN A PLAIN SLOT (0.217): held where the slot is a local's own storage (ck_hold_key/6),
%% so the local that holds it may not leave with it and dangles with it; `borrow_stored' where the slot outlives the
%% function -- `void put(struct S *s) { int x; s->p = &x; }', `g = &x' over a global, `*pp = &x' over a parameter, each
%% accepted until 0.217; through a pointer the check does not follow, as C has had it
ck_anchor_stored(local(E1), P, _, St0, St) :- !, ck_hold_place(E1, P, default, St0, St).
ck_anchor_stored(key(R, K, Mode), P, _, St0, St) :- !, ck_hold_key(R, K, Mode, P, St0, St).
ck_anchor_stored(out, P, Form, _, _) :- !, ck_fail(borrow_stored, P, Form).
ck_anchor_stored(_, P, Form, St0, St) :- ck_fl2_unknown(P, Form, St0, St).   % through a pointer that the walk does not follow (1.6.214)
%% ... static storage or nobody's memory in an element that has a key of its own is what the element holds (1.6.214)
ck_static_at(local(E1), P, St0, St) :- ck_elem_key(E1, _), ck_held_key(E1, K, replace), !, ck_root(E1, R, _), ck_hold_key(R, K, replace, P, St0, St).
ck_static_at(key(R, K, replace), P, St0, St) :- sub_atom(K, _, _, _, '.['), !, ck_hold_key(R, K, replace, P, St0, St).
ck_static_at(W, _, St0, St) :- ck_unhold_at(W, St0, St).
ck_unhold_at(key(R, K, replace), St0, St) :- sub_atom(K, _, _, _, '.['), !, ( ck_state(St0, K, _) -> ck_set(St0, K, none, St) ; ck_declare_under(St0, R, K, none, St) ).
ck_unhold_at(local(E1), St0, St) :- !, ck_unhold(E1, St0, St).
ck_unhold_at(key(_, K, replace), St0, St) :- !, ( ck_state(St0, K, S0), ( S0 = borrow(_) ; S0 = dangling(_) ) -> ck_set(St0, K, none, St) ; St = St0 ).   % a list's element lets go nothing of what its array holds (1.6.127)
ck_unhold_at(_, St, St).
%% a slot's name for a diagnostic: a path, `*p', `a[]', else the expression
ck_slot_name(E, N) :- ck_path(E, N), !.
ck_slot_name(member(E, F), N) :- atom(F), ck_slot_name(E, N0), atom(N0), !, atomic_list_concat([N0, '.', F], N).
ck_slot_name(deref(E), N) :- ck_slot_name(E, N0), atom(N0), !, atom_concat('*', N0, N).
ck_slot_name(index(E, _), N) :- ck_slot_name(E, N0), atom(N0), !, atom_concat(N0, '[]', N).
ck_slot_name(E, E).
%% a tied slot (Key, tied to Root) receives a value: a borrow of something
%% within the root, a null, a fresh value; an owner's pointer is refused as
%% for any plain slot; the slot is a borrow of the root from here
ck_into_tied(Key, Root, R, Form, St0, St) :-
    (   R = move(_) -> ck_fail(owner_stored, Key, Form)
    ;   ck_borrows_from(R, St0, P) -> ( ck_within(St0, Root, P) -> true ; ck_fail(tie_mismatch, Key, Form) )
    ;   true ),
    ck_expr(R, St0, St1), ck_loose_taken(R, St1, St2), ck_tied_state(St2, Root, S), ck_set_if(St2, Key, S, St).
%% the fields the source did not cover -- an own FIELD's pointee is not opened,
%% so it has none -- are complete, as the source was when it moved
%% ... and so are those that the pointer's old value had given away (1.6.262): `own struct node *h = move(q); q = move(h->next); free(h);', C's way to take a list's first
%% node, left `q->next' moved for the node that q names now, and the next move of q was `use after move of 'q->next''
ck_complete_rest(St, none, _, St) :- !.
ck_complete_rest(St0, Key, Prior, St) :- ck_under_states(St0, Key, Ps), ( Prior == null -> S = null ; S = live ), ck_complete_unset(Ps, S, St0, St).
ck_complete_unset([], _, St, St).
ck_complete_unset([K-KS|Ps], S, St0, St) :- ( ( KS == unset ; KS == moved ) -> ( ck_is_array_key(K) -> ck_set(St0, K, array, St1) ; ck_set(St0, K, S, St1) ) ; St1 = St0 ), ck_complete_unset(Ps, S, St1, St).
%% ... BUT THE FIELDS OF A NEW BLOCK THAT HOLD NO VALUE YET, WHERE THE FUNCTION'S OWN LOCAL TAKES IT (1.6.214; C17 7.22.3.4/2): `own struct S *t = malloc(sizeof *t); if (!t)
%% return 1; v = move(t); v->a = strdup(s);', and `t = realloc(l.v, n)' over a null l.v, C's way to grow a buffer, were `owner used before it was given anything: 't->a'' at the
%% move, which reads no field. They hold none under the new name either, and a move out of the function's sight, to a parameter's object, a global or a call, is refused still
ck_unset_carried(St0, P, Key, Src, Us, St) :-
    (   atom(Key), Key \== none, ck_key_root(Key, R), ck_is_local(R),
        findall(SK-TK, ( member(SK-unset, Src), atom_concat(P, Sfx, SK), atom_concat(Key, Sfx, TK), ck_state(St0, TK, _) ), Ps), Ps \== []
    ->  findall(SK, member(SK-_, Ps), SKs), findall(TK, member(_-TK, Ps), Us), ck_set_all(St0, SKs, null, St)
    ;   Us = [], St = St0 ).
%% the fields of an owner moved into another owner: the same states, under the
%% new base; a field's borrow of a sibling is re-rooted to the sibling's copy
ck_transfer(St, _, _, none, St) :- !.
ck_transfer(St, [], _, _, St) :- !.
ck_transfer(St0, [SK-SS|Ps], P, Key, St) :-
    ( atom_concat(P, Suffix, SK), ( atom_concat(Key, Suffix, TK) ) -> ck_reroot(SS, P, Key, SS1), ck_set_if(St0, TK, SS1, St1) ; St1 = St0 ),
    ck_transfer(St1, Ps, P, Key, St).
ck_reroot(borrow(R0), P, Key, borrow(R)) :- ck_under_root(R0, P, Key, R), !.
ck_reroot(dangling(R0), P, Key, dangling(R)) :- ck_under_root(R0, P, Key, R), !.
ck_reroot(S, _, _, S).
ck_under_root(R0, P, Key, R) :- atom_concat(P, Sfx, R0), ( sub_atom(Sfx, 0, 1, _, '.') ; sub_atom(Sfx, 0, 2, _, '->') ), !, atom_concat(Key, Sfx, R).
%% a struct by value with own fields receives a whole value: from another such
%% struct its fields move over; from an initializer list, item by item; from a
%% call or anything else, fresh: every own field live
%% AN ASSIGNMENT OVER AN OBJECT THAT ITS SCOPE DROPS (0.287; `Over' is `over', and `new' for a declaration): the lowering
%% makes the right side's value, runs the object's drop and stores (ir_expr_(assign('=', id(N), R))), so the old value's
%% fields go as they do at an exit of the scope (ck_autodrop/3: each gone, what borrowed them dangles) AFTER the right
%% side is walked and BEFORE the fields take their new states -- `a = clone(a)' reads a live, `a = b' is no
%% `owner_overwritten', and a borrow of the old buffer used after it is refused. A braced list's items are walked after
%% the drop
ck_fill(Key, T, R, Form, St0, St) :- ck_fill(Key, T, R, Form, new, St0, St).
ck_fill(Key, T, R, Form, Over, St0, St) :-
    ( Over == new, Form = var(_, init(_)) -> true ; ck_no_array_copy(St0, Key, Form) ), ck_dropped_assign(R, St0, Form),
    (   R = init(Items) -> ck_fill_drop(Over, Key, St0, St0d), ck_init_slots(Items, T, Key, St0d, St0a), ck_unlisted_null(St0a, Key, St)
    ;   R = compound_lit(_, init(Items)) -> ck_fill_drop(Over, Key, St0, St0d), ck_init_slots(Items, T, Key, St0d, St0a), ck_unlisted_over(Items, T, Key, Form, St0d, St0a, St0b), ck_unlisted_null(St0b, Key, St)
    ;   ck_slot_holder(R, SK0) -> ck_fail(slot_not_moved, SK0, Form)   % (1.6.128, 1.6.214), a record whose fields the state holds as slots too: `struct buf u = g;' over a global g was built, the field two owners'
    ;   ck_struct_path(R, St0, P), ck_under_states(St0, P, Src), Src \== [], \+ ck_borrowed_owner(R, St0) -> ck_dropped_copy(St0, [P], Form), ck_expr(R, St0, St1), ck_fill_drop(Over, Key, St1, St1d), ck_move_fields(St1d, Src, P, Key, Form, St)
    ;   ck_borrowed_owner(R, St0) -> ck_fail(owner_copied, Key, Form)   % a value that owns, read out of a place that a borrow reaches (1.6.141, ck_borrowed_owner/2)
    ;   ck_expr(R, St0, St1), ck_fill_drop(Over, Key, St1, St1d), ck_own_under(St1d, Key, Ks), ck_set_live(St1d, Ks, Form, St1n), ck_ret_nulls(R, Key, St1n, St1e), ck_value_held(R, Key, St0, St1e, St1f), ck_ccl_made(R, Key, St1f, St) ).
%% ... and an instance that owns a copy of a borrow, `any<> a = p;' (1.6.214): the object holds the source of the pointer that it was made of
ck_ccl_made(R, Key, St0, St) :- atom(Key), ck_ccl_borrowing_obj(Key), ck_strip_move(R, E), E = call(_, [_|_]), ck_borrows_from(E, St0, P), atom(P), P \== Key, !, atom_concat(Key, '.$held', K), ck_put_key(Key, K, borrow(P), St0, St), ck_note_holder(Key).
ck_ccl_made(_, _, St, St).
%% A VALUE THAT OWNS, READ OUT OF A PLACE THAT A BORROW REACHES, IS NO OWNER OF ITS OWN (1.6.141; found with the owner's
%% decision 2 of 2026-12-14, whose containers of owners hand out such places): `vector<int> x = vv[0];' over a vector of
%% vectors, `struct S x = *p;' over `struct S *p = &a;' -- the copy's own fields were taken as new owners, live, and the
%% object that the place is in freed them a second time. The place is an element or a field that a tied call's result
%% reaches, `*index(&vv, 0)', or one through a local pointer that the state holds as a borrow -- a pointer parameter
%% among them, the caller's object. move() of such a place is refused too: it empties no owner that the check follows
ck_borrowed_owner(move(E), St) :- !, \+ ck_hs_object(E, St, _), \+ ( ck_struct_path(E, St, K), ck_own_under(St, K, [_|_]), catch(ccl_type_of(E, T), _, fail), T \== unknown, \+ ck_const_type(T) ), \+ ck_slots_moved(E, _), ck_borrowed_owner(E, St).   % ... but of an element behind a pointer, whose own fields the move leaves null (1.6.214)
%% ... and the value of a statement expression that reads one through its own block's pointer, `({ vector<int> *q = &a; *q; })', which was built and freed twice
%% in every version (1.6.214)
ck_borrowed_owner(stmt_expr(block(Is)), St) :- ccl_lang(c), !, append(Js, [expr(_, E)], Is), ck_borrowed_place(E, id(Q)), atom(Q), \+ sub_atom(Q, 0, 1, _, '$'), member(declaration(_, _, _, Vs), Js), member(var(Q, ptr(_, T), I), Vs), I \== none, ck_owner_in_type(T), ck_borrowed_ptr(I, St).
ck_borrowed_owner(E, St) :- ck_borrowed_place(E, X), ck_place_type(E, T), \+ ck_is_pointer_type(T), ( T = base(Q, Sp) -> ccl_delete_one(Q, own, Q1), T1 = base(Q1, Sp) ; T1 = T ), ck_owner_in_type(T1), ck_borrowed_ptr(X, St), !.   % an object by value; a pointer's value read out is a borrow
ck_borrowed_words(E, N) :- ( E = deref(id(P)), atom(P) -> atom_concat('*', P, N) ; E = move(X) -> ck_borrowed_words(X, N) ; ck_name(E, N) ).
%% the argument's name in the words: its path, else its place by the callee's name and its number
ck_arg_words(A, _, _, N) :- ck_path(A, N), !.
ck_arg_words(_, Callee, I, N) :- ( Callee = id(F) -> true ; F = 'the call' ), format(atom(N), 'argument ~w of ~w', [I, F]).
ck_borrowed_place(deref(X), X).
ck_borrowed_place(id(R), id(R)) :- atom(R), ck_is_ref(R), ck_local_type(R, RT), catch(ccl_resolve_type(RT, ptr(_, PT)), _, fail), ck_const_type(PT).   % C++: what a reference to const names; another's own fields move, and are given a value before the end (1.6.214)
ck_borrowed_place(index(X, _), X) :- ck_hs_type(X, ptr(_, _)).
ck_borrowed_place(arrow(X, _), X).
ck_borrowed_place(member(E, _), X) :- ck_borrowed_place(E, X).
ck_borrowed_ptr(addr(_), _) :- !.   % `*&a' and `(&a)[0]' (1.6.214): a's own bytes, a second owner, built with no word in every version
ck_borrowed_ptr(call(F, Args), St) :- !, ck_call_tie(call(F, Args), St, _).
ck_borrowed_ptr(bin(Op, A, _), St) :- memberchk(Op, ['+', '-']), !, ck_borrowed_ptr(A, St).
ck_borrowed_ptr(cast(_, A), St) :- !, ck_borrowed_ptr(A, St).
ck_borrowed_ptr(id(N), St) :- atom(N), ck_is_local(N), ck_state(St, N, borrow(P)), P \= static(_), !.
ck_borrowed_ptr(X, St) :- ck_arr_base(X, B), ck_arr_ptr(B), ck_path(X, K), ck_is_owner(St, K), !.   % ... or an array of the function's that gives its elements' fields away: `struct S t = v[0]; free(t.a); free(v[0].a);' (1.6.214)
ck_borrowed_ptr(X, St) :- ( X = arrow(_, _) ; X = member(_, _) ; X = id(_) ), ck_hs_typed(X), ck_path_root(X, V), atom(V), ( ck_state(St, V, borrow(_)) -> true ; ck_global_name(V) ), \+ ck_count_lowered(V), !.   % ... or an own array in the caller's object or in a global one: `struct S t = l->v[1]; free(t.a);' was built and freed the element's field, which `l' has still (1.6.214)
%% ... but in a function that lowers a count of that object or a global one, `struct S x = t->v[t->n - 1]; t->n--; return x;', C's way to take the last element out
ck_count_lowered(V) :- nb_getval('$ck_body0', B), ck_sub_term(D, B), nonvar(D), ( D = predec(P) ; D = postdec(P) ; D = assign('-=', P, _) ; D = assign('=', P, bin('-', _, _)) ), nonvar(P), ck_path_root(P, V1), atom(V1), ( V1 == V, P \= id(_) -> true ; ck_global_name(V1) ),
    catch(ccl_type_of(P, T), _, fail), T \== unknown, ccl_is_integer(T), !.
%% A PLACE OF AN INSTANCE'S TYPE THAT THE PROGRAM'S CODE ASSIGNS (1.6.137; library(ccl_ir)'s ir_place_drop/2): through a
%% pointer, a member or an element, its type with a drop, outside a type macro's C text and outside an initialization
%% that the desugaring writes as a store: the old value is dropped first, as it is over an object that its scope drops
ck_place_over(L, T) :- ck_drop_place(L, T), \+ ( catch(b_getval('$ck_init_place', P), _, fail), P == L ), !.
ck_drop_place(L, T) :- ( L = id(N) -> ck_global_name(N) ; true ), T \== unknown, nb_current('$ck_ctext', no), ck_type_drop(T, _), !.
%% a global's name, no local's or parameter's (1.6.137): the unit's end drops it, library(ccl_ir)'s ir_gdrops_note/2; and a static local's (1.6.214)
ck_global_name(N) :- atom(N), ck_is_static(N), \+ ck_is_param(N), ccl_fr_find('$ccl_scope', N, _), !.
ck_global_name(N) :- atom(N), \+ ck_is_param(N), \+ ccl_fr_find('$ccl_scope', N, _), catch(ccl_declared(N, T), _, fail), T \= fn(_, _, _), !.
ck_handed_value(move(_)).
ck_handed_value(call(_, _)).
ck_handed_value(compound_lit(_, _)).
ck_handed_value(stmt_expr(block(Is))) :- append(_, [expr(_, E)], Is), !, ck_handed_value(E).   % a full expression's temporaries before it (1.6.214)
%% ... a compound literal's items go to the place whole (1.6.214): `r = (struct rec){mk(), 3}' over a struct that holds a string
%% was `no owner behind: 'name''
ck_handed_expr(compound_lit(T, init(Items)), St0, St) :- \+ ck_view_type(T), !, ck_init_slots(Items, T, '$out', St0, St).
ck_handed_expr(R, St0, St) :- ck_expr(R, St0, St).
%% ... AND A COMPOUND LITERAL THAT IS A BY-VALUE ARGUMENT OR A RETURN'S VALUE (1.6.214; C17 6.5.2.5): its items' owners go with it,
%% each to the callee's parameter or the caller's object -- `return (struct rec){3, mk()};' and `push(v, (rec){3, mk()})' over a
%% struct that holds a string were `no owner behind: 'name'' --, and its plain slots hold what they are given, as before
ck_given_expr(compound_lit(T, init(Items)), St0, St) :- \+ ck_view_type(T), \+ catch(ccl_resolve_type(T, arr(_, _)), _, fail), !, ck_init_slots(Items, T, '$arg', St0, St).
ck_given_expr(E, St0, St) :- ck_expr(E, St0, St).
ck_fill_drop(new, _, St, St) :- !.
ck_fill_drop(over, Key, St0, St) :- ck_autodrop(Key, St0, St).
ck_set_live(St, [], _, St).
ck_set_live(St0, [K|Ks], Form, St) :- ( ck_state(St0, K, live) -> ck_fail(owner_overwritten, K, Form) ; ck_set(St0, K, live, St1) ), ck_set_live(St1, Ks, Form, St).
%% WHAT A BRACED LIST DOES NOT NAME IS ZERO (C17 6.7.9/21; 0.262): an own field the list leaves out is null, as a
%% static object's is -- `vector_int v = {0};', autodrop's empty object, left `data' unset, garbage to the check. In C++
%% too (0.267; [dcl.init.aggr]/5, an element the list leaves out copy-initialized from `{}'): a list that reaches the
%% check is an aggregate's with no default member initializer, as the desugaring writes one that has them member by
%% member, so `vector_int v = {0};' in an instance's C text read by cicilang++ is the empty object there as well
ck_unlisted_null(St0, Key, St) :- ck_own_under(St0, Key, Fs), !, ck_unset_null(Fs, St0, St).
ck_unlisted_null(St, _, St).
%% ... AND AN ASSIGNMENT OF A LITERAL THAT LEAVES A FIELD OUT IS A STORE OF A NULL OVER IT (1.6.214; C17 6.5.2.5/9, 6.7.9/21): `m = (struct mat){0};' over a live m.name lost its
%% memory with no word, in every version, and over freed fields left them `use after move', where C resets an object so. The fields that the literal gives are told by a fill of
%% an object of their own
ck_unlisted_over(Items, T, Key, Form, StB, St0, St) :- Form = assign(_, _, _), ck_own_under(St0, Key, Fs), member(F0, Fs), ck_state(St0, F0, S0), memberchk(S0, [live, partial, moved]), !,
    ck_var_fields('$whole', T, Ws), ck_states(Ws, unset, WOs), ck_push(StB, St1), ck_declare_all(St1, WOs, St2), ( ck_quiet(ck_init_slots(Items, T, '$whole', St2, st([fr(Os, _)|_]))) -> true ; Os = [] ),
    findall(F, ( member(F, Fs), atom_concat(Key, Sx, F), atom_concat('$whole', Sx, W), memberchk(W-unset, Os) ), Us), ck_unlisted_set(Us, Form, St0, St).
ck_unlisted_over(_, _, _, _, _, St, St).
ck_unlisted_set([], _, St, St).
ck_unlisted_set([F|Fs], Form, St0, St) :- ck_state(St0, F, S), ( memberchk(S, [live, partial]) -> ck_fail(owner_overwritten, F, Form) ; ck_set(St0, F, null, St1) ), ck_unlisted_set(Fs, Form, St1, St).
ck_unset_null([], St, St).
ck_unset_null([F|Fs], St0, St) :- ( ck_state(St0, F, unset) -> ck_set(St0, F, null, St1) ; St1 = St0 ), ck_unset_null(Fs, St1, St).
ck_move_fields(St, [], _, _, _, St).
ck_move_fields(St0, [SK-SS|Ps], P, Key, Form, St) :- \+ ck_owner_state(SS), !,          % a tied field, an anchor: copied, re-rooted
    ck_field_moved(P, SK, Key, TK), ck_reroot(SS, P, Key, SS1),
    ( ck_state(St0, TK, _) -> ck_set(St0, TK, SS1, St1) ; ck_mh_member(SK, _) -> ck_mh_moved(SK, SS, TK, P, Key, Form, St0, St1) ; ck_held_carried(TK, SS1, Key, St0, St1) ),
    ck_move_fields(St1, Ps, P, Key, Form, St).
ck_move_fields(St0, [SK-SS|Ps], P, Key, Form, St) :-
    ( SS == live -> New = live ; SS == null -> New = null ; SS == unset -> ck_fail(owner_unset, SK, Form) ; ck_fail(use_after_move, SK, Form) ),
    ck_field_moved(P, SK, Key, TK),
    ck_set(St0, SK, moved, St1), ck_dangle(St1, SK, St2),
    ( ck_state(St2, TK, live) -> ck_fail(owner_overwritten, TK, Form) ; ck_set_if(St2, TK, New, St3) ),
    ck_move_fields(St3, Ps, P, Key, Form, St).
%% the key of the copy's own field: `*h' names h's fields with an arrow
ck_field_moved(P, SK, Key, TK) :- atom_concat(P, Sx, SK), ( atom_concat('->', N, Sx) -> atomic_list_concat([Key, '.', N], TK) ; atom_concat(Key, Sx, TK) ).
%% A STRUCT THAT AN OWNER POINTS TO, READ WHOLE, GIVES ITS OWN FIELDS AWAY AS A NAMED ONE DOES (1.6.214; C17 6.5.16.1/2): `struct S t = *h; free(h);' was `owner leaked: 'h->a'', and with
%% `free(h->a)' before it, a double free, it was built with no word, `print(*h)', `return *h' and `t = *h' alike
ck_ref_record(N, St) :- atom(N), ck_is_ref(N), ( ck_own_under(St, N, [_|_]), ck_struct_path(deref(id(N)), St, _) -> true ; ck_hs_object(deref(id(N)), St, _) ).
ck_struct_path(E, _, K) :- ck_path(E, K), !.
ck_struct_path(E, St, H) :- ( E = deref(id(H)) -> true ; E = index(id(H), I), I == int(0) ), atom(H), ( ck_is_owner(St, H) -> true ; ck_state(St, H, borrow(_)) ), ck_own_under(St, H, [_|_]).   % ... and a parameter's object, `t = move(*a)', whose fields hold a value again before the end
%% WHAT A HOLDER HOLDS GOES WITH ITS VALUE (1.6.153): a record or a container of borrows copied or moved whole into another
%% local -- `vector<const char *> w = v;', `struct rec r2 = r1;' -- gives the new one the borrows under its `$held', and
%% the new one is a holder: `w = v; free(s); puts(w[0]);' was built, and read freed memory
ck_held_carried(TK, S, Key, St0, St) :- sub_atom(TK, _, _, 0, '.$held'), ( S = borrow(_) ; S = dangling(_) ), ck_key_root(Key, R), !,
    ck_declare_under(St0, R, TK, S, St), ck_note_holder(R).
ck_held_carried(_, _, _, St, St).
%% A PLAIN RECORD COPIED WHOLE OUT OF A LOCAL'S STORAGE GIVES EACH MEMBER ITS OWN (1.6.214; C17 6.5.16.1/2): `q = p;' over `struct P p = { &x, &y };'
%% held the borrow that dangles first alone, so `*q.a' after y's end was `a borrow used after y ended'. The keys under the copy are those under
%% the source, and what the copy held before goes. StR is the state before the value was walked
ck_record_copied(R, L, StR, St0, St) :- ck_strip_move(R, E), ( E = id(_) ; E = member(_, _) ), ck_path(E, P), ck_path(L, K), P \== K, atom_concat(P, '.', PD), atom_concat(K, '.', KD), \+ sub_atom(PD, 0, _, _, KD), \+ sub_atom(KD, 0, _, _, PD),
    ck_plain_record(E), ck_root(E, R1, own), ck_is_local(R1), ck_root(L, R2, own), ck_is_local(R2), \+ ck_is_static(R2), ck_holder(R1), \+ ( ck_state(StR, P, SP), \+ memberchk(SP, [none, anchor]) ),
    ck_under_states(StR, P, Ss), Ss \== [], \+ ( member(_-S, Ss), \+ ( S = borrow(_) ; S = dangling(_) ; S == none ) ), \+ member(_-dangling(_), Ss),
    ck_under_states(St0, K, Ks), findall(K1, member(K1-_, Ks), Ks1), ck_set_all(St0, Ks1, none, St1), ck_copy_keys(Ss, P, K, R2, St1, St), ck_note_holder(R2).
ck_copy_keys([], _, _, _, St, St).
ck_copy_keys([SK-S|Ss], P, K, R, St0, St) :- atom_concat(P, Sfx, SK), atom_concat(K, Sfx, TK), ( ck_state(St0, TK, _) -> ck_set(St0, TK, S, St1) ; ck_declare_under(St0, R, TK, S, St1) ), ck_copy_keys(Ss, P, K, R, St1, St).
ck_plain_record(E) :- catch(ccl_type_of(E, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, base(_, [struct(N, _)])), _, fail), \+ ck_owner_in_type(T), \+ ck_view_type(T), \+ ( ccl_lang(cpp), atom(N), catch(cpp_lib_class(N), _, fail) ), \+ ck_type_drop(T, _).
%% ... and a holder moved whole (1.6.153): `vector<const char *> w = v;' is `move(v)' to the walk, which ck_move_fields/6 never
%% sees; a call whose result is tied to a parameter gives its borrow by the rule of a borrowing type. StR is the state before
%% the value was walked
ck_value_held(R, Key, StR, St0, St) :- ck_value_held_(R, Key, StR, St0, St), !.
ck_value_held(_, _, _, St, St).
ck_value_held_(R, Key, StR, St0, St) :- atom(Key), ck_strip_move(R, E),
    ck_path(E, P), ck_under_states(StR, P, Ps), findall(SK-SS, ( member(SK-SS, Ps), sub_atom(SK, _, _, 0, '.$held') ), Hs), Hs \== [],
    ck_carry_held(Hs, P, Key, St0, St).
ck_carry_held([], _, _, St, St).
ck_carry_held([SK-SS|Hs], P, Key, St0, St) :- atom_concat(P, Sfx, SK), atom_concat(Key, Sfx, TK), ck_reroot(SS, P, Key, SS1),
    ( ck_state(St0, TK, _) -> ck_set(St0, TK, SS1, St1) ; ck_held_carried(TK, SS1, Key, St0, St1) ), ck_carry_held(Hs, P, Key, St1, St).

%% an initializer list against its type: every slot is own, tied, or plain;
%% under a base (a variable's key) an own or tied slot is that field
ck_init_slots(Items00, T, Base, St0, St) :- ck_ref_items(Items00, St0, Items0), ccl_resolve_type(T, T1), ( T1 = arr(_, E) -> ccl_arr_elide(Items0, E, Items) ; ck_record_elide(T1, Items0, Items) -> true ; Items = Items0 ), ck_init_slots_(Items, T1, Base, 0, St0, St).   % an array's elements braced as the lowering takes them (0.310, ccl_arr_elide/3): `css_prop t[2] = {"color", 0, "margin", 1};' was `no owner behind: 't[]''
%% ... C++: a reference's object moved whole into a member, `wrap w = {move(l), 1};' over `vec &l', is that member's item (1.6.214): by the pointer that the check has for the reference
%% it was the first of the member's own, `a borrow stored'
ck_ref_items(Is, _, Is) :- \+ ccl_lang(cpp), !.
ck_ref_items([], _, []).
ck_ref_items([item(Ds, V0)|Is0], St, [item(Ds, V)|Is]) :- ( V0 = move(id(N)), ck_ref_record(N, St) -> V = move(deref(id(N))) ; V = V0 ), ck_ref_items(Is0, St, Is).
ck_init_slots_([], _, _, _, St, St).
ck_init_slots_([item(Ds, V)|Is], T, Base, I, St0, St) :-
    ck_slot(T, Ds, I, SlotT, F, I1),
    ( ( Base == none ; Base == '$out' ; Base == '$arg' ; F == none ) -> Key = none ; atomic_list_concat([Base, '.', F], Key) ),
    ck_slot_label(Base, F, Key, Name0), ( sub_atom(Name0, _, _, _, '.['), F \== none -> Name = F ; Name = Name0 ),
    (   F == '$this' -> ck_expr(V, St0, St1)                                            % A CLOSURE'S CAPTURED OBJECT: `[this]' keeps the enclosing this, which outlives the
    ;   F == none, Base \== none, T = arr(_, _), SlotT \== unknown, \+ ck_owner_in_type(SlotT) -> I0 is I1 - 1, atomic_list_concat([Base, '.[', I0, ']'], EK),   % an element's own key (1.6.214, ck_elem_key/2)
        ( V = init(Sub) -> ck_init_slots(Sub, SlotT, EK, St0, St1) ; ck_init_where(Base, EK, W), ck_init_slot(V, SlotT, none, Name, W, St0, St1) )
    ;   F == none, Base \== none, V = init(Sub), SlotT \== unknown, ck_dropped_elem(SlotT) -> ck_owned_slots(Sub, SlotT, St0, St1)
    ;   ck_init_where(Base, Key, W), ck_init_slot(V, SlotT, Key, Name, W, St0, St1) ),   % closure -- a lambda is scope-bound here, as a reference capture already is
    ck_init_slots_(Is, T, Base, I1, St1, St).
ck_owned_slots(Items, T, St0, St) :- ( nb_current('$ck_lit_own', O) -> true ; O = no ), nb_setval('$ck_lit_own', yes),
    ( catch(ck_init_slots(Items, T, none, St0, St1), E, ( nb_setval('$ck_lit_own', O), throw(E) )) -> nb_setval('$ck_lit_own', O), St = St1 ; nb_setval('$ck_lit_own', O), fail ).
%% ... AND A RECORD'S MEMBERS THAT ARE RECORDS OR ARRAYS, GIVEN ITEMS THAT ARE NO BRACED LIST (1.6.69; C17 6.7.9/20,
%% [dcl.init.aggr]/16), braced as the lowering takes them (ccl_elide_record/4): `struct O o = { 1, &i, 2 };' over `struct O {
%% struct R a; int z; }' and `struct R { int k; int *p; }' was `no owner behind: 'o.a' in init(int(1))', where clang builds it
ck_record_elide(T, Items0, Items) :- ccl_record_type(T), member(item([], V), Items0), V \= init(_), !, ccl_elide_record(T, Items0, Sub, Rest), append(Sub, Rest, Items).
ck_slot_label(_, _, Key, Key) :- Key \== none, !.
ck_slot_label(Base, none, _, Name) :- Base \== none, !, atom_concat(Base, '[]', Name).
ck_slot_label(_, F, _, F) :- F \== none, !.
ck_slot_label(_, _, _, element).
ck_slot(T, [field(F)|_], _, MT, F, I1) :- ccl_members_of(T, Ms), ck_member_at(Ms, F, 0, MT, Idx), !, I1 is Idx + 1.
ck_slot(arr(_, ET), [at(int(K))|_], _, ET, none, I1) :- !, I1 is K + 1.
ck_slot(arr(_, ET), [], I, ET, none, I1) :- !, I1 is I + 1.
ck_slot(T, [], I, MT, F, I1) :- ccl_members_of(T, Ms), ccl_init_at(Ms, I, I2), I1 is I2 + 1, ccl_nth(I1, Ms, member(MT, F, _)), !.
ck_slot(_, _, I, unknown, none, I1) :- I1 is I + 1.
ck_member_at([member(MT, F, _)|_], F, I, MT, I) :- !.
ck_member_at([_|Ms], F, I0, MT, I) :- I1 is I0 + 1, ck_member_at(Ms, F, I1, MT, I).
ck_init_slot(init(Sub), SlotT, Key, _, W, St0, St) :- !, ( W == out, Key == none -> B = '$out' ; W == given, Key == none -> B = '$arg' ; B = Key ), ck_init_slots(Sub, SlotT, B, St0, St).
%% ... AND ONE WHOSE TYPE HOLDS OWNERS AND HAS NO DROP (1.6.214), its fields the program's to free: `struct r a = {3, mk()};' over a
%% member that is a struct of an own pointer was `no owner behind: 'a.name'', where `a.name = mk();' was built
ck_init_slot(V, SlotT, Key, Name, W, St0, St) :- W \== temp, SlotT \== unknown, \+ ck_own_type(SlotT), ( ck_type_drop(SlotT, _) -> true ; ck_owner_record(SlotT) ), !,   % A MEMBER WHOSE TYPE HAS A DROP IS ITS OBJECT'S (1.6.142): `pair<vector<int>, int> p = {v, 1};' -- the object's drop drops it, as its own field is an owner's
    ck_handed_whole(V, Name, init(V), St0, St1), ( Key \== none, ck_own_under(St1, Key, Fs), Fs \== [], member(F, Fs), ck_state(St1, F, FS), memberchk(FS, [moved, unset]) -> ck_set_all(St1, Fs, live, St) ; St = St1 ).   % ... its owners the slot's again where the old value was dropped (1.6.214): `r = (struct rec){1, "again"}; r.name' was `use after move'
ck_init_slot(V, SlotT, Key, Name, W, St0, St) :-
    ck_dropped_assign(V, St0, init(V)),   % a braced list's item takes a value too (0.287)
    (   SlotT \== unknown, ck_own_type(SlotT) -> ck_into_own(Key, V, init(V), St0, St, _)
    ;   Key \== none, ck_tied_to(Key, Root) -> ck_into_tied(Key, Root, V, init(V), St0, St)
    ;   SlotT \== unknown, ck_carries_type(SlotT) -> ck_into_plain(Name, V, init(V), W, St0, St)
    ;   ck_expr(V, St0, St) ).
%% where an initializer's slot lands (0.217): in the variable it initializes, a static outliving the function
ck_owner_record(T) :- ccl_record_type(T), ck_var_fields('$r', T, [_|_]).
ck_init_where('$arg', _, given) :- !.   % ... one that a by-value argument or a return hands on whole (1.6.214, ck_given_expr/3)
ck_init_where('$out', _, out) :- !.   % ... one assigned to a place whose drop drops it (1.6.214, ck_handed_expr/3)
%% ... but a literal's whose type has a drop, and an array's element's in braces, is the slot of an object that its new owner drops (1.6.214): the
%% parameter, the variable, the array. `first((pair2){ make(5), 1 })' and `pair2 a[2] = { { make(6), 7 }, { make(8), 9 } };' were `no owner behind: 'a''
ck_init_where(none, _, handed) :- nb_current('$ck_lit_own', yes), !.
ck_init_where(none, _, temp) :- !.   % a compound literal's or a braced temporary's own slot (1.6.127): its value carries what it is given (ck_borrows_from/3 of a compound literal)
ck_init_where(Base, Key, W) :- ck_key_root(Base, R),
    (   ( ck_is_static(R) ; \+ ck_is_local(R) ) -> W = out
    ;   Key \== none, sub_atom(Key, _, _, _, '.[') -> atom_concat(Key, '.$held', K), W = key(R, K, replace)
    ;   Key \== none -> W = key(R, Key, replace)
    ;   atom_concat(Base, '.$held', K), W = key(R, K, join) ).

%% ---- loops: a body may not consume an owner from outside, unless it re-owns it ------------
%% A LOOP THAT ENDS BY A BREAK ALONE (1.6.15; C17 6.8.5/4, 6.8.5.3/2): a condition left out, `for (;;)', or an integer constant
%% other than zero, `while (1)', `do ... while (1)', ends the loop never (ck_loop_ends/2), and the path after it is its breaks'
%% alone, or none. The state before the loop and the state at its body's end went on past it: a loop that only a `return' left
%% made the function's end live, and new memory there was refused, `plain pointer not consumed'
%% A LOOP'S CONDITION REFINES WHAT IT TESTS (1.6.18), as an `if''s does (ck_refine/4): the body is walked from where it
%% holds, and the path after the loop leaves from where it fails -- before the first pass and after the body. The two
%% went on unrefined: after `while (p) { free(p); p = NULL; }' over a plain pointer the entry's new memory went past the
%% loop, `plain pointer not consumed' at the return
%% A LOOP'S BODY IS WALKED AGAIN WHILE A PASS CHANGES WHAT THE NEXT ONE FINDS (1.6.19): the next pass starts from the join
%% of the last one's start and its end -- its body's end and its continues, through the step --, and the passes end where
%% the join is the start; a loop whose state does not settle in eight passes is refused by name (ck_loop_more/2). The
%% loop rule asks the first pass alone (ck_no_moves_across/3): a later pass that consumes an owner of the loop's start
%% leaves it moved, or partial, to the next, whose walk refuses its use. The path after the loop leaves from each pass's
%% test that fails, and from each pass's breaks. A pass was walked once from the entry, so what it left to the next was
%% never asked: `char *p = NULL; for (...) p = malloc(4); free(p);' leaked in the second pass, and a jump of a later pass
%% to an earlier pass's setjmp was held to no note. EACH PASS STARTS WITH THE LABELS NOTED AT THE LOOP'S START
%% (ck_loop_at/1): a pass notes its body's labels again, as the first did, so a goto before one of them is a forward goto
%% in every pass; with the first pass's notes, a later pass's goto was a backward one, closed to the frames that it
%% shares with that pass's label, and a body's own pointer, live across the goto, was `plain pointer not consumed'
ck_loop_with_step(S, Step, C, Ends, St0, St) :-
    ck_loop_at(At),
    ck_loop_passes(S, Step, C, At, St0, 1, PassEnds, Exits),
    (   Ends == never -> ( Exits == [] -> St = dead ; ck_merge_all(Exits, St) )
    ;   ck_refine_falses(C, [St0|PassEnds], Fs), append(Fs, Exits, All), ck_merge_all(All, St) ).
ck_loop_passes(S, Step, C, At, In, N, [End|Ends], Exits) :-
    ck_refine_cond(C, In, InT, _),
    ck_loop_pass(S, Step, At, InT, End0, Exits1), ( N == 1 -> ck_no_moves_across(InT, End0, S) ; true ),
    ck_loop_cond_again(C, End0, End),
    (   ck_loop_join(In, End, J), J \== In
    ->  ck_loop_more(N, At), N1 is N + 1, ck_loop_passes(S, Step, C, At, J, N1, Ends, Exits2), append(Exits1, Exits2, Exits)
    ;   Ends = [], Exits = Exits1 ).
%% THE CONDITION IS EVALUATED AGAIN AFTER EACH PASS (1.6.34; C17 6.8.5/4: before each execution of the body), so a
%% pass ends where it does: `while ((q = malloc(n)) != NULL) { free(q); }' was refused, its next pass entered with the
%% body's end and no assignment, and the loop's last state evaluated the assignment again after the test that refined it
ck_loop_cond_again(C, End0, End) :- ( C == none ; End0 == dead ), !, End = End0.
ck_loop_cond_again(C, End0, End) :- ck_loop_cond(C, End0, End).
%% ... a condition over && and || keeps its two roads apart, two(True, False), from pass to pass (1.6.214, ck_cond_walk/4): `while (n < 3 && (l =
%% strdup("a")) != NULL) { free(l); }' joined the freed l of the road that ends the loop with the new one of the next pass, `use after free'
ck_loop_cond(C, St0, St) :- ck_logical(C), St0 = st(_), !, ck_anchor_addrs(C, St0, St1), ck_cond_walk(C, St1, T, F), St = two(T, F).
ck_loop_cond(C, St0, St) :- ck_cond_expr(C, St0, St).
ck_loop_join(two(T1, F1), two(T2, F2), two(T, F)) :- !, ck_merge(T1, T2, T), ck_merge(F1, F2, F).
ck_loop_join(dead, S, S) :- !.
ck_loop_join(S, dead, S) :- !.
ck_loop_join(S1, S2, S) :- ck_merge(S1, S2, S).
ck_loop_more(N, _) :- N < 8, !.
ck_loop_more(_, at(Ln, _)) :- nb_getval('$ck_fn', Fn), throw(error(not_lowered(loop_state_unsettled), where(Fn, line(Ln)))).
%% where a loop is: its line, for the refusal of a loop that does not settle, and the labels noted at its start
ck_loop_at(at(Ln, Ls)) :- nb_getval('$ck_line', Ln), ( nb_current('$ck_labels', Ls) -> true ; Ls = 0 ).
%% a pass: the labels as the loop's start noted them, the body walked from its start, joined with its continues, the step
%% after them; its exits are its breaks
ck_loop_pass(S, Step, at(_, Ls), In, End, Exits) :-
    nb_setval('$ck_labels', Ls),
    ck_loop_enter(In, loop),
    ck_stmt(S, In, St1),
    ck_loop_leave(Exits, Conts),
    ck_merge_all([St1|Conts], St2),
    ( Step == none -> End = St2 ; St2 == dead -> End = dead ; ck_expr(Step, St2, End) ).
ck_refine_falses(_, [], []).
ck_refine_falses(C, [S|Ss], [F|Fs]) :- ck_refine_cond(C, S, _, F), ck_refine_falses(C, Ss, Fs).
%% A DO'S BODY RUNS ONCE AT LEAST (1.6.18; C17 6.8.5.2: the condition is evaluated after each run of the body): the path
%% after it leaves from the body's end, where the condition fails, and from its breaks, never from the state before it;
%% and a `do' whose condition is a constant zero -- `do { ... } while (0)', a macro's statement -- runs its body once, and
%% no pass after it is asked to own again what it consumed. The state before it went past it: `do { free(p); p = NULL; }
%% while (0)' over an own pointer was `owner consumed inside a loop', and over a plain one the entry's new memory went on,
%% `plain pointer not consumed'. ITS PASSES (1.6.19) start from the join of the state before it and each pass's end where
%% the condition holds, as a while's do
ck_do_loop(S, C, Ends, St0, St) :-
    ck_loop_at(At),
    ck_do_passes(S, C, Ends, At, St0, 1, Fs, Exits),
    (   Ends == never -> ( Exits == [] -> St = dead ; ck_merge_all(Exits, St) )
    ;   append(Fs, Exits, All), ck_merge_all(All, St) ).
ck_do_passes(S, C, Ends, At, In, N, [F|Fs], Exits) :-
    ck_loop_pass(S, none, At, In, StEnd, Exits1),
    ( StEnd == dead -> StC = dead ; ck_loop_cond(C, StEnd, StC) ),
    ck_refine_cond(C, StC, StT, StF),
    (   Ends == once -> ( StC = two(_, _) -> F = StF ; F = StC ), Fs = [], Exits = Exits1
    ;   F = StF, ( N == 1 -> ck_no_moves_across(In, StT, S) ; true ),
        (   ck_merge(In, StT, J), J \== In
        ->  ck_loop_more(N, At), N1 is N + 1, ck_do_passes(S, C, Ends, At, J, N1, Fs, Exits2), append(Exits1, Exits2, Exits)
        ;   Fs = [], Exits = Exits1 ) ).
%% A CONDITION ANCHORS THE ADDRESSES THAT IT HANDS TO A CALL, AS AN EXPRESSION STATEMENT DOES (1.6.35;
%% ck_anchor_addrs/3): `if (asprintf(&p, "%d", n) < 0)' and `while (getline(&line, &n, f) != -1)' anchored nothing, so
%% what the call wrote through the address was the state before it
ck_cond_expr(C, St0, St) :- ck_anchor_addrs(C, St0, St1), ck_expr(C, St1, St).
%% THE TWO ROADS OF A CONDITION (1.6.214; C17 6.5.13/4, 6.5.14/4, 6.5.15/4): the right operand of an && is walked where the left one held and of
%% an || where it did not, a road whose expression does not return ends there, and what leaves the operator is each road's own
%% state. `q && (free(q), 1);' and `p != NULL || (die(1), 0);' were joined with no test, `plain pointer not consumed' after the first,
%% and `if (argc > 5 && (free(p), die(2), 1)) return 1;' had the memory live in the branch that no path reaches
ck_logical(bin(Op, _, _)) :- ( Op == '&&' ; Op == '||' ), !.
ck_logical(not(C)) :- ck_logical(C).
ck_logical(comma(_, _)).
ck_cond_walk(C, St0, StT, StF) :- var(C), !, StT = St0, StF = St0.
ck_cond_walk(bin('&&', A, B), St0, StT, StF) :- !, ck_cond_walk(A, St0, AT, AF), ck_cond_next(B, AT, StT, BF), ck_merge(AF, BF, StF).
ck_cond_walk(bin('||', A, B), St0, StT, StF) :- !, ck_cond_walk(A, St0, AT, AF), ck_cond_next(B, AF, BT, StF), ck_merge(AT, BT, StT).
ck_cond_walk(not(C), St0, StT, StF) :- ck_logical(C), !, ck_cond_walk(C, St0, StF, StT).
ck_cond_walk(comma(A, B), St0, StT, StF) :- !, ck_expr(A, St0, St1), ( ck_expr_ends(A) -> StT = dead, StF = dead ; ck_cond_walk(B, St1, StT, StF) ).
ck_cond_walk(C, St0, StT, StF) :- ck_expr(C, St0, St1), ( ck_expr_ends(C) -> StT = dead, StF = dead ; ck_refine(C, St1, StT, StF) ).
ck_cond_next(_, dead, dead, dead) :- !.
ck_cond_next(C, St0, StT, StF) :- ck_cond_walk(C, St0, StT, StF).
%% an expression whose evaluation does not return
ck_expr_ends(E) :- var(E), !, fail.
ck_expr_ends(E) :- ck_noreturn_call(E), !.
ck_expr_ends(comma(A, B)) :- !, ( ck_expr_ends(A) -> true ; ck_expr_ends(B) ).
ck_expr_ends(cast(_, E)) :- !, ck_expr_ends(E).
ck_expr_ends(bin(Op, A, _)) :- ( Op == '&&' ; Op == '||' ), ck_expr_ends(A).
ck_refine_cond(none, St, St, St) :- !.
ck_refine_cond(_, two(T, F), T, F) :- !.
ck_refine_cond(_, dead, dead, dead) :- !.   % a dead state refines to itself: a loop that a goto enters starts so (1.6.103)
ck_refine_cond(C, St, StT, StF) :- ck_refine(C, St, StT, StF).
ck_loop_ends(none, never) :- !.
ck_loop_ends(C, Ends) :- catch(ccl_const_eval(C, V), _, fail), number(V), !, ( V =\= 0 -> Ends = never ; Ends = once ).
ck_loop_ends(_, cond).
ck_loop_enter(St, Kind) :- nb_getval('$ck_loops', L), ( St == dead -> ( nb_current('$ck_bpath', BP) -> true ; BP = [] ), length(BP, BL), S1 = dead(BL) ; S1 = St ), ck_ex_open(Ex), ck_ex_open(Cn), nb_setval('$ck_loops', [lp(Kind, S1, Ex, Cn)|L]).   % a dead start keeps its frames' depth (1.6.103, ck_loop_depth/3)
ck_loop_leave(Exits) :- nb_getval('$ck_loops', [lp(_, _, Ex, _)|L]), ck_ex_all(Ex, Exits), nb_setval('$ck_loops', L).
ck_loop_leave(Exits, Conts) :- nb_getval('$ck_loops', [lp(_, _, Ex, Cn)|L]), ck_ex_all(Ex, Exits), ck_ex_all(Cn, Conts), nb_setval('$ck_loops', L).
%% ... the states that a loop's or a switch's breaks bring to its exit, and its continues to its end, ex(Id, N): a key a state and their
%% count (1.6.196), where the record of the open loops held them and was copied whole at each of the 1,000 breaks of a switch
ck_ex_open(ex(Id, 0)) :- ( nb_current('$ck_ex', I0) -> true ; I0 = 0 ), Id is I0 + 1, nb_setval('$ck_ex', Id).
ck_ex_add(ex(Id, N0), St, ex(Id, N)) :- N is N0 + 1, atomic_list_concat(['$ck_ex:', Id], G), ccl_log_put(G, N, St).
ck_ex_all(ex(Id, N), Sts) :- atomic_list_concat(['$ck_ex:', Id], G), ccl_log_up(1, N, G, [], Sts).
ck_no_moves_across(_, dead, _) :- !.
ck_no_moves_across(dead, _, _) :- !.   % a first pass from a dead start, a goto's edge in its body (1.6.103): nothing of the start to move
ck_no_moves_across(st(Before), st(After), S) :- ck_frames_kept(Before, After, S).
ck_frames_kept([], _, _).
ck_frames_kept([fr(Ob, _)|Bs], [fr(Oa, _)|As], S) :-
    ( member(N-live, Ob), memberchk(N-SA, Oa), \+ memberchk(SA, [live, null]) -> ck_fail(move_in_loop, N, S) ; true ),   % OWNED AGAIN, OR NULL (1.6.18): `free(head); head = next;' over the last node leaves head null, and the next pass frees nothing
    ck_frames_kept(Bs, As, S).
%% a break or continue: its state joins the loop's exits (or the switch's), the frames inside the loop closed first.
%% A CONTINUE'S LOOP IS THE NEAREST LOOP, PAST ANY SWITCH (0.290; C17 6.8.6.2): its frames are closed down to that
%% loop's, the switch's among them. They were closed down to the switch's alone, and the state went to the loop's exits
%% with the frames of the switch and of the loop's body still open: the join of the loop met frame stacks of two
%% lengths and failed, and every `continue' in a `switch' in a loop stopped the check with no line named, `not lowered
%% yet: phase(check)'
ck_exit_to_loop(St0, continue) :- !, nb_getval('$ck_loops', Ls), ck_continue_to(Ls, St0, Ls1), nb_setval('$ck_loops', Ls1).
ck_exit_to_loop(_, break) :- nb_getval('$ck_loops', []), !, ck_fail(break_outside, break, break).   % A BREAK OUTSIDE A LOOP OR A SWITCH (1.6.76; C17 6.8.6.3/1, [stmt.break]/1), clang's words
ck_exit_to_loop(St0, _) :-
    nb_getval('$ck_loops', [lp(LKind, StIn, Exits, Conts)|L]),
    ck_loop_depth(StIn, St0, Depth), ck_close_to(St0, Depth, St1),
    ck_ex_add(Exits, St1, Exits1), nb_setval('$ck_loops', [lp(LKind, StIn, Exits1, Conts)|L]).
ck_continue_to([lp(switch, StIn, Exits, Conts)|L], St0, [lp(switch, StIn, Exits, Conts)|L1]) :- !, ck_continue_to(L, St0, L1).
ck_continue_to([lp(K, StIn, Exits, Conts)|L], St0, [lp(K, StIn, Exits, Conts1)|L]) :- !,   % a continue rejoins the head: its state joins the pass's end, which the test after it leaves from and the next pass starts from (1.6.19)
    ck_loop_depth(StIn, St0, Depth), ck_close_to(St0, Depth, St1), ck_ex_add(Conts, St1, Conts1).
ck_continue_to([], _, _) :- ck_fail(continue_outside, continue, continue).   % A CONTINUE OUTSIDE A LOOP (1.6.76; C17 6.8.6.2/1, [stmt.cont]/1), a switch's included, clang's words
%% the depth of a loop's start: its state's frames, or, where the start was dead (1.6.103), the frames' path's length there and the
%% frames that the exit's state holds past its own path -- a frame and its path's entry are pushed together
ck_loop_depth(st(Frs), _, D) :- !, length(Frs, D).
ck_loop_depth(dead(BL), st(Frs0), D) :- ( nb_current('$ck_bpath', BP) -> true ; BP = [] ), length(BP, BN), length(Frs0, FN), D is BL + FN - BN.
%% close the frames opened inside the loop: their defers run, their owners must be consumed
ck_close_to(St, Depth, St) :- st(Frs) = St, length(Frs, Depth), !.
ck_close_to(St0, Depth, St) :- ck_in_state_scope(St0, ck_scope_end(St0, St1)), ck_close_to(St1, Depth, St).

%% ---- goto (0.133): the walk follows it ------------------------------------------------------
%% A goto was refused wherever an owner lived (`goto_with_owners', M3) and the code after a label that only a goto
%% reaches was never walked (a dead state skips statements). Now the goto is an edge of the flow: every frame the check
%% pushes has an id, `'$ck_bpath'' the open ones' (innermost first), and a label is where a goto's state, the frames
%% it leaves closed -- their defers run, their owners consumed or leaked, their borrows dangling, as a `break' closes
%% them -- joins the state that falls through. A FORWARD goto's state waits for its label (`'$ck_fwd''); a BACKWARD
%% one, the label walked already, is closed down to the label's frames and, where the label's frame is one of its own,
%% that frame loses what was declared since the label (jumping back past a declaration ends it: its owner must be
%% consumed, its defers run); its state joins the label's on the NEXT walk (`'$ck_seed''): the function is walked again
%% until no label's state changes, as a loop's state settles -- an owner freed and taken again (`retry:') settles, one
%% left live and taken again is `owner_overwritten'. A goto whose label no walk reached (a label in dead code inside a
%% statement) is `not_checked'. The lowering runs the same defers on the jump (ir_goto, 0.133).
%% A GOTO INTO A BLOCK, OR OVER A DECLARATION, IS FOLLOWED (0.138; C 6.8.6.1 allows both but for a VLA): the frames it
%% enters are new to it, and at the label every owner the fall-through holds and the edge does not -- its declaration
%% skipped -- is `unset' on that edge (`ck_skipped/4'): a merge with a live owner is `partial', refused on use and at
%% the scope's end, one with null is `unset', and the code after the label must give it a value before it frees it.
%% A plain pointer holding fresh memory and an own array, skipped, would be garbage that must be freed: refused,
%% `goto_with_owners'. A goto over a `defer' (or a C++ local with a destructor, a defer of the desugaring) is refused,
%% `goto_over_defer' (`ck_defers_agree/2'): the defer runs at its scope's end on every path, the skipped one too. A
%% backward goto into a block closes its frames to the one it shares with the label and ends what that frame declared
%% since the label, as a goto in the label's own frame does (`lab(LP, KDs)': the keys and defers of each frame).
ck_bpath_push :- ( nb_current('$ck_bpath', P) -> true ; P = [] ), ( nb_current('$ck_bid', N0) -> true ; N0 = 0 ),
    N is N0 + 1, nb_setval('$ck_bid', N), nb_setval('$ck_bpath', [N|P]).
ck_bpath_pop :- ( nb_current('$ck_bpath', [_|P]) -> nb_setval('$ck_bpath', P) ; true ).
ck_bpath_root(P) :- ( nb_current('$ck_bpath', P0) -> true ; P0 = [] ), reverse(P0, P).
ck_common_prefix([X|Xs], [Y|Ys], [X|Zs]) :- X == Y, !, ck_common_prefix(Xs, Ys, Zs).
ck_common_prefix(_, _, []).
ck_goto(L, Ln, St) :- ck_bpath_root(GP),
    (   ck_label_seen(L, lab(LP, KDs))
    ->  ck_edge_state(GP, LP, St, KDs, StC),
        ( ccl_nm_get('$ck_backs', L, St1) -> ck_merge(St1, StC, St2) ; ccl_log_add('$ck_back', L), St2 = StC ), ccl_nm_put('$ck_backs', L, St2)
    ;   ck_fwd_put(L, g(L, St, GP, Ln)) ).
%% THE LABELS, THE GOTOS THAT WAIT AND THE STATES THAT GO BACK ARE KEPT BY THE LABEL'S NAME (1.6.196): each was one list, written whole at
%% every label and at every goto, so a function of 1,000 labels, a generated scanner's, took 3 s in them. The labels noted so far are a
%% log of their names, whose count a loop's pass puts back (ck_loop_at/1), and a label's entry holds its place there; a goto that waits
%% is an entry of a log, the last one left what a label that no walk reached is refused by, and its label holds their numbers
ck_edges_open :- nb_setval('$ck_ex', 0), ccl_log_open('$ck_dds'), ccl_log_open('$ck_labels'), ccl_nm_open('$ck_label'), ccl_log_open('$ck_fwd'), ccl_nm_open('$ck_fwds'), ccl_log_open('$ck_back'), ccl_nm_open('$ck_backs').
ck_label_seen(L, V) :- ccl_nm_get('$ck_label', L, at(I, V)), nb_getval('$ck_labels', N), I =< N, ccl_log_item('$ck_labels', I, L0), L0 == L.
ck_label_note(L, V) :- ccl_log_add('$ck_labels', L), nb_getval('$ck_labels', I), ccl_nm_put('$ck_label', L, at(I, V)).
ck_fwd_put(K, G) :- ccl_log_add('$ck_fwd', G), nb_getval('$ck_fwd', I), ( ccl_nm_get('$ck_fwds', K, Is) -> true ; Is = [] ), ccl_nm_put('$ck_fwds', K, [I|Is]).
ck_fwd_take(K, Gs) :- ( ccl_nm_get('$ck_fwds', K, Is), Is \== [] -> ck_fwd_items(Is, Gs), ccl_nm_put('$ck_fwds', K, []) ; Gs = [] ).
ck_fwd_items([], []).
ck_fwd_items([I|Is], [G|Gs]) :- ccl_log_item('$ck_fwd', I, G), ccl_log_put('$ck_fwd', I, taken), ck_fwd_items(Is, Gs).
ck_fwd_left(G) :- nb_getval('$ck_fwd', N), ck_fwd_left(N, G).
ck_fwd_left(I, G) :- I > 0, ccl_log_item('$ck_fwd', I, G0), ( G0 == taken -> I1 is I - 1, ck_fwd_left(I1, G) ; G = G0 ).
ck_backs(Bs) :- ccl_log_back('$ck_back', Ls), findall(L-S, ( member(L, Ls), ccl_nm_get('$ck_backs', L, S) ), Bs).
ck_seeds(Seed) :- nb_setval('$ck_seed', Seed), ccl_nm_open('$ck_seeds'), forall(member(L-S, Seed), ccl_nm_put('$ck_seeds', L, S)).
%% the state an edge brings to a label at the path LP: the frames the goto leaves closed; for a backward goto (KDs, the
%% label's keys and defers per frame, innermost first) the frame it shares with the label without what that frame
%% declared since the label; the frames it enters (a jump into a block) new and empty
ck_edge_state(GP, LP, St0, KDs, St) :- ck_common_prefix(GP, LP, CP), length(CP, NC), D is NC + 1, ck_close_to(St0, D, St1),
    length(LP, NL), Enter is NL - NC,
    (   St1 \== dead, KDs \== none, nth0(Enter, KDs, LKeys-LDefs) -> ck_close_since_label(St1, LKeys, LDefs, St2) ; St2 = St1 ),
    (   Enter =:= 0 -> St = St2
    ;   St2 == dead -> St = dead
    ;   St2 = st(Frs), length(New, Enter), ck_fresh_frames(New), append(New, Frs, Frs2), St = st(Frs2) ).
ck_fresh_frames([]).
ck_fresh_frames([fr([], [])|Fs]) :- ck_fresh_frames(Fs).
%% back past declarations in the label's own frame: the defers registered since the label run, the keys declared
%% since it end (consumed or leaked, their borrows dangling), as at the frame's end
ck_close_since_label(st([fr(Os, Ds)|Frs]), LKeys, LDefs, St) :-
    length(Ds, ND), New is ND - LDefs,
    ( New > 0 -> length(NewDs, New), append(NewDs, OldDs, Ds) ; NewDs = [], OldDs = Ds ),
    ck_run_defers(NewDs, st([fr(Os, OldDs)|Frs]), St1),
    (   St1 == dead -> St = dead
    ;   St1 = st([fr(Os1, Ds1)|Frs1]),
        findall(K-S, ( member(K-S, Os1), \+ memberchk(K, LKeys) ), Gone), findall(K-S, ( member(K-S, Os1), memberchk(K, LKeys) ), Kept),
        ck_leaks(Gone, scope_end), ck_ending_keys(Gone, Frs1, GKs), ck_dangle_all(st([fr(Kept, Ds1)|Frs1]), GKs, St2),
        ck_shadowed_keys(Gone, Frs1, Sh), ( Sh == [] -> St = St2 ; ck_sh_borrows(unwrap, Sh, St2, St) ) ).   % the outer object's borrows its own again, as at the frame's end (1.6.33)
%% a label: the state that falls through, then every forward goto's, then the back edges of the last walk
ck_label_in(L, _, St0, StL) :- ck_bpath_root(LP),
    ck_fwd_take(L, Mine),
    ck_label_edges(Mine, LP, L, Es),
    ( ccl_nm_get('$ck_seeds', L, SS) -> Es1 = [SS|Es] ; Es1 = Es ),
    ck_jump_bypass(Mine, Es, St0),
    ck_defers_agree([St0|Es1], L),
    ck_skipped_all(Es1, St0, L, Es2a), ( St0 == dead -> ck_dd_all(Es2a, LP, L, Es2) ; Es2 = Es2a ),   % ... and, where nothing falls through, the declarations that a goto jumped past (1.6.131)
    ck_merge_all([St0|Es2], StL),
    ( StL = st(Frs) -> findall(Ks-ND, ( member(fr(Os, Ds), Frs), ck_keys(Os, Ks), length(Ds, ND) ), KDs) ; KDs = none ),
    ck_label_note(L, lab(LP, KDs)).
ck_label_edges([], _, _, []).
ck_label_edges([g(_, St, GP, GLn)|Gs], LP, L, [StC|Es]) :- nb_getval('$ck_line', L0), ck_line(GLn), ck_edge_state(GP, LP, St, none, StC), nb_setval('$ck_line', L0), ck_label_edges(Gs, LP, L, Es).
%% ... a forward goto whose edge lacks a cleanup's or a destructor's defer that the fall-through holds, at the goto's line
ck_jump_bypass([], [], _) :- !.
ck_jump_bypass([g(_, _, _, GLn)|Gs], [StC|Es], St0) :- !, ( ck_bypassed_jumpless(St0, StC) -> ck_jump_bypass_fail(goto, GLn) ; true ), ck_jump_bypass(Gs, Es, St0).
ck_jump_bypass(_, _, _).
ck_bypassed_jumpless(st(Fs0), st(Fs1)) :- length(Fs0, N), length(Fs1, N), ck_bypassed_frames(Fs0, Fs1).
ck_bypassed_frames([fr(_, D0)|F0], [fr(_, D1)|F1]) :- ( length(D0, N0), length(D1, N1), N0 > N1, K is N0 - N1, length(New, K), append(New, _, D0), memberchk('$jumpless'(_), New) -> true ; ck_bypassed_frames(F0, F1) ).
ck_jump_bypass_fail(K, L) :- nb_getval('$ck_fn', Fn), throw(error(not_lowered(jump_bypass(K)), where(Fn, line(L)))).
%% every path to a label has run the same defers of each frame it shares with the label: one that jumped over a defer
%% would have it run at the scope's end with its operands never set (`goto_over_defer')
ck_defers_agree(Sts, L) :- findall(Ns, ( member(st(Frs), Sts), findall(N, ( member(fr(_, Ds), Frs), length(Ds, N) ), Ns) ), All),
    ( All = [N0|Rest], member(N1, Rest), N1 \== N0 -> ck_fail(goto_over_defer, L, goto(L)) ; true ).
%% the owners the fall-through holds and an edge does not: their declarations skipped, `unset' on that edge
ck_skipped_all([], _, _, []).
ck_skipped_all([E|Es], St0, L, [E2|Es2]) :- ck_skipped(E, St0, L, E2), ck_skipped_all(Es, St0, L, Es2).
ck_skipped(E, St0, L, E2) :- E = st(FE), St0 = st(F0), length(FE, N), length(F0, N), !, ck_skipped_frames(FE, F0, L, FE2), E2 = st(FE2).
ck_skipped(E, _, _, E).
ck_skipped_frames([], [], _, []).
ck_skipped_frames([fr(OE, DE)|Fs], [fr(O0, _)|F0s], L, [fr(OE2, DE)|Fs2]) :-
    findall(K-unset, ( member(K-S0, O0), \+ memberchk(K-_, OE), ck_skipped_owner(S0, K, L) ), Add), append(OE, Add, OE2),
    ck_skipped_frames(Fs, F0s, L, Fs2).
ck_skipped_owner(S0, K, L) :- ( memberchk(S0, [loose, array]) -> ck_fail(goto_with_owners, K, goto(L)) ; ck_owner_state(S0) ).
%% the walk of a function's body, again while a back edge changes a label's state
ck_walk_body(Body, St0, St) :- ck_walk_snapshot(Snap), ck_seeds([]), nb_setval('$ck_sj_seed', []), findall(N, ( ck_sub_term(X, Body), nonvar(X), X = label_addr(_, N), atom(N) ), Ns0), sort(Ns0, Ns), nb_setval('$ck_addr_labels', Ns), ck_walk_iter(Body, St0, Snap, 1, St).
ck_walk_iter(Body, St0, Snap, I, St) :-
    ck_walk_restore(Snap), nb_setval('$ck_bpath', []), nb_setval('$ck_sw', []), ck_edges_open, nb_setval('$ck_setjmps', []), nb_setval('$ck_sj_walking', []), nb_setval('$ck_sj_vol', []), nb_setval('$ck_sj_vals', []), nb_setval('$ck_sj_of', []),
    ck_stmt(Body, St0, St1),
    ck_undeclared_label(Body), ( ck_fwd_left(g(PL, _, _, PLn)), \+ ( nb_current('$ccl_cut_fn', fn(CN)), atom(CN), nb_current('$ck_fn', CN) ) -> ck_line(PLn), ck_fail(not_checked, goto, goto(PL)) ; true ),
    ck_backs(Back), nb_getval('$ck_seed', Seed0), ck_seed_merge(Back, Seed0, Seed1),
    nb_getval('$ck_sj_vol', Vol0), msort(Vol0, Vol), nb_getval('$ck_sj_seed', VS0),   % the jumps' volatile keys, a seed of the next walk as a back edge's state is (1.6.126)
    (   Seed1 == Seed0, Vol == VS0 -> St = St1
    ;   I >= 8 -> ck_fail(not_checked, goto, goto)
    ;   ck_seeds(Seed1), nb_setval('$ck_sj_seed', Vol), I1 is I + 1, ck_walk_iter(Body, St0, Snap, I1, St) ).
%% A JUMP WITH NO TARGET (1.6.76; C17 6.8.6.2/1, 6.8.6.3/1, [stmt.cont]/1, [stmt.break]/1), by the body's form
%% (ck_form_errors/4): a break with no loop or switch around it, a continue with no loop; a live one the walk meets too
%% (ck_exit_to_loop/2)
ck_jump_unmet(T, _, _, _, _) :- var(T), !, fail.
ck_jump_unmet(break(L), no, no, break, L) :- integer(L), !.
ck_jump_unmet(continue(L), no, _, continue, L) :- integer(L), !.
ck_jump_unmet(case(L, _, _), _, no, case, L) :- integer(L), !.   % ... and a case label or a default with no switch around it (1.6.77)
ck_jump_unmet(default(L, _), _, no, default, L) :- integer(L), !.
ck_jump_unmet(T, Lp, Sw, K, L) :- compound(T), functor(T, F, A), ( memberchk(F/A, [while/3, do/3, for/5, for_each/4]) -> Lp1 = yes, Sw1 = Sw ; F/A == switch/3 -> Lp1 = Lp, Sw1 = yes ; Lp1 = Lp, Sw1 = Sw ), arg(_, T, X), ck_jump_unmet(X, Lp1, Sw1, K, L).
%% A SWITCH'S SECOND DEFAULT AND A LABEL'S SECOND DEFINITION (1.6.77; C17 6.8.4.2/3, 6.8.1/3, [stmt.switch]/3, [stmt.label]/1),
%% clang's `multiple default labels in one switch' and `redefinition of label 'L'' at the second's line; a nested switch's
%% defaults are its own
ck_switch_twice(Body, Ln, Ln2) :- ck_sub_term(Sw, Body), nonvar(Sw), Sw = switch(_, _, S), findall(L, ck_switch_default(S, L), [Ln, Ln2|_]).   % clang's error at the first, its note at the second (1.6.196)
ck_switch_default(T, _) :- \+ compound(T), !, fail.
ck_switch_default(default(L, S), D) :- !, ( integer(L), D = L ; ck_switch_default(S, D) ).
ck_switch_default(switch(_, _, _), _) :- !, fail.
ck_switch_default(T, D) :- arg(_, T, X), ck_switch_default(X, D).
ck_label_twice(Body, Ln, N, L0) :- findall(L-N0, ( ck_sub_term(X, Body), nonvar(X), X = label(L, N0, _), atom(N0) ), Ls), findall(N0, member(_-N0, Ls), Ns), length(Ns, K), sort(Ns, Ns1), length(Ns1, K1), K1 < K, append(Pre, [Ln-N|_], Ls), once(( member(L0-N1, Pre), N1 == N )).
%% THE ADDRESS OF A REGISTER VARIABLE (1.6.77; C17 6.5.3.2/1, 6.7.1/6), C's: clang's `address of register variable
%% requested' at the statement that takes it, in the block of its declaration and below, but where a block declares
%% the name again
ck_register_addr(block(Is), R0, Ln) :- !, ck_register_items(Is, R0, Ln).
ck_register_addr(T, R0, Ln) :- compound(T), arg(_, T, X), ck_register_addr(X, R0, Ln).
ck_register_items([I|Is], R0, Ln) :-
    findall(D, ( I = declaration(_, _, _, Vs), member(var(N, _, _), Vs), atom(N), ( D = N ; D = array(N) ) ), Ds), subtract(R0, Ds, R1),
    ( I = declaration(_, register, _, Vs2) -> findall(D, ( member(var(N, T, _), Vs2), atom(N), ( D = N ; catch(ccl_resolve_type(T, arr(_, _)), _, fail), D = array(N) ) ), Rs), append(Rs, R1, R2) ; R2 = R1 ),
    (   I = defer(_, [T0], _), nonvar(T0), T0 = '$cleanup'(_) -> ck_register_items(Is, R2, Ln)   % GCC's cleanup takes its variable's address itself, a register's too (1.6.77)
    ;   ( compound(I), arg(1, I, L), integer(L), \+ ck_sub_term(block(_), I), member(N, R2), ck_sub_term(A, I), nonvar(A), ck_register_use(A, N) -> Ln = L ; compound(I), ck_register_addr(I, R2, Ln) )   % (each statement's, 1.6.214)
    ;   ck_register_items(Is, R2, Ln) ).
%% ... a parameter's too (1.6.214; C17 6.7.6.3/2), `int h(register int a) { return &a != 0; }', taken with no word: the read drops the word of a parameter, the function's own tokens have it
ck_register_params(F, L, Ps, Rs) :- findall(N, ( member(param(_, N), Ps), atom(N), N \== anon ), Ns), Ns \== [], ( ccl_line_plain(L, Fl, L1) -> true ; nb_current('$ccl_src_file', Fl), L1 = L ), catch(ck_register_file(Fl, Ds), _, fail),
    member(rp(F, LN, Is), Ds), LN >= L1, !, findall(N, ( member(Js, Is), findall(M, ( member(M, Js), memberchk(M, Ns) ), Ms), Ms \== [], last(Ms, N) ), Rs).
ck_register_params(_, _, _, []).
%% ... the file's, found in one walk of its tokens (1.6.218): rp(Name, Line, Lists) of each declarator of a function that has a `register' somewhere, a list a `register' of its
%% parameters, the names between it and the parameter's end. Each function with a
%% parameter read the whole file again, the square of a C file: 400 functions took 8 s, 1,600 two minutes
ck_register_file(F, Ds) :- ( nb_current('$ck_regs', F0-D0), F0 == F -> Ds = D0 ; dr_en_toks(F, Ts), ( memberchk(tok(_, register, _), Ts) -> ck_register_walk(Ts, Ds0), findall(N, ( member(rp(N, _, Is), Ds0), Is \== [] ), Ns0), sort(Ns0, Ns), findall(D, ( member(D, Ds0), arg(1, D, N), memberchk(N, Ns) ), Ds) ; Ds = [] ), nb_setval('$ck_regs', F-Ds) ).
ck_register_walk([], []).
ck_register_walk([tok(id, N, L), tok(p, '(', _)|Ts], [rp(N, L, Is)|Ds]) :- integer(L), !, ck_register_list(Ts, 1, Is, R), ck_register_walk(R, Ds).
ck_register_walk([_|Ts], Ds) :- ck_register_walk(Ts, Ds).
ck_register_list([], _, [], []).
ck_register_list([tok(p, '(', _)|Ts], D, Is, R) :- !, D1 is D + 1, ck_register_list(Ts, D1, Is, R).
ck_register_list([tok(p, ')', _)|Ts], D, Is, R) :- !, ( D =:= 1 -> Is = [], R = Ts ; D1 is D - 1, ck_register_list(Ts, D1, Is, R) ).
ck_register_list([tok(_, register, _)|Ts], D, [Js|Is], R) :- !, ck_register_names(Ts, Js), ck_register_list(Ts, D, Is, R).
ck_register_list([_|Ts], D, Is, R) :- ck_register_list(Ts, D, Is, R).
ck_register_names([tok(p, X, _)|_], []) :- memberchk(X, [',', ')']), !.
ck_register_names([tok(id, N, _)|Ts], [N|Ns]) :- !, ck_register_names(Ts, Ns).
ck_register_names([_|Ts], Ns) :- !, ck_register_names(Ts, Ns).
ck_register_names([], []).
%% ... ANY PLACE OF ONE (1.6.214; clang's CheckAddressOfOperand and its array's decay): `&s.c', and an array that decays, `a[0]' and `g(a)' over `register int a[2]',
%% whose elements' address C has not (6.3.2.1/3); `sizeof a' asks none, nor does a register struct's array
ck_register_use(A, array(N)) :- !, ( A = id(N0), N0 == N -> fail ; ck_register_part(A, X), X = id(N0), N0 == N ).
ck_register_use(addr(E), N) :- !, ck_register_root(E, N).
ck_register_root(id(N0), N) :- N0 == N.
ck_register_root(member(E, _), N) :- ck_register_root(E, N).
%% an operand of a form that takes its value: a declarator's initializer, an argument, an operator's
ck_register_part(A, X) :- A =.. [F|As], \+ memberchk(F, [sizeof, alignof_expr, typeof, addr, id]), member(X0, As), ( X = X0 ; is_list(X0), member(X, X0) ), nonvar(X).
%% A GOTO OF A LABEL THAT THE FUNCTION DOES NOT HAVE (1.6.76; C17 6.8.6.1/1, [stmt.goto]/1) is clang's `use of undeclared
%% label', at the function's end as Sema's scope meets it, at the first such goto's line, dead code's too; a label that the
%% walk did not reach, in dead code, stays the check's own `not_checked'
ck_undeclared_label(Body) :- ck_undeclared_labels(Body, [Ln-PL|_]), !, ck_line(Ln), ck_fail(undeclared_label, PL, goto(PL)).
ck_undeclared_label(_).
ck_undeclared_labels(_, Us) :- nb_current('$ccl_cut_fn', fn(N)), atom(N), nb_current('$ck_fn', N), !, Us = [].   % a function whose end the run did not meet (1.6.218)
ck_undeclared_labels(Body, Us) :- findall(Ln-PL, ( ck_sub_term(G, Body), nonvar(G), ( G = goto(Ln, PL) ; G = label_addr(Ln, PL) ), integer(Ln), atom(PL), \+ ( nb_current('$ccl_ifc_gos', Ig), memberchk(Ln-PL, Ig) ) ), Gs),   % a label's address too (1.6.79)
    (   Gs == [] -> Us = []
    ;   ccl_nm_open('$ck_lnames'), forall(( ck_sub_term(X, Body), nonvar(X), X = label(_, PL0, _), atom(PL0) ), ccl_nm_put('$ck_lnames', PL0, yes)),   % the body's labels in one walk (1.6.196): it was walked whole at every goto
        findall(Ln-PL, ( member(Ln-PL, Gs), \+ ccl_nm_get('$ck_lnames', PL, _) ), Us0), msort(Us0, Us) ).
ck_seed_merge([], S, S).
ck_seed_merge([L-St|Bs], S0, S) :- ( select(L-Old, S0, S1) -> ck_merge(Old, St, New), ck_seed_put(S1, L, New, Old, S0, S2) ; S2 = [L-St|S0] ), ck_seed_merge(Bs, S2, S).
ck_seed_put(S1, L, New, Old, S0, S) :- ( New == Old -> S = S0 ; S = [L-New|S1] ).
%% what a walk writes and a second walk must start from as the first did
ck_walk_snapshot(snap(Ti, Sa, Ar, Al, Rf)) :- nb_getval('$ck_ties', Ti), nb_getval('$ck_statics', Sa), nb_getval('$ck_arrays', Ar), nb_getval('$ck_arrlocals', Al),
    ( nb_current('$ck_refs', Rf) -> true ; Rf = '$none' ).
ck_walk_restore(snap(Ti, Sa, Ar, Al, Rf)) :- nb_setval('$ck_ties', Ti), nb_setval('$ck_statics', Sa), nb_setval('$ck_arrays', Ar), nb_setval('$ck_arrlocals', Al),
    ( Rf == '$none' -> true ; nb_setval('$ck_refs', Rf) ).

%% ---- scope ends and returns -----------------------------------------------------------------
%% the frame's defers run, last first; then its owners must be consumed; then
%% whatever borrowed one of its keys -- an anchor, an owner -- dangles
ck_scope_end(dead, dead) :- !.
ck_scope_end(st([fr(Os, Ds)|Frs]), St) :-
    ck_run_defers(Ds, st([fr(Os, [])|Frs]), St1),
    ( St1 == dead -> St = dead ; st([fr(Os0, _)|Frs0]) = St1, ck_hand_out(Os0, Frs0, Os1, Frs1), ck_leaks(Os1, scope_end), ck_ending_keys(Os1, Frs1, Ks), ck_dangle_all(st(Frs1), Ks, St2),
      ck_shadowed_keys(Os1, Frs1, Sh), ( Sh == [] -> St = St2 ; ck_sh_borrows(unwrap, Sh, St2, St) ) ).   % the outer object's borrows its own again (1.6.33, ck_sh_borrows/4)
%% NEW MEMORY THAT ONE COPY OF AN OUTER SCOPE HOLDS GOES TO THE COPY AT THE END OF ITS POINTER'S SCOPE (1.6.35; C17
%% 6.2.4/2: the allocated object outlives the pointer's lifetime; ck_hand_out/4): `char *p; { char *q = malloc(4); p = q;
%% } free(p);' was `plain pointer not consumed: 'q'' at the block's end, and so was realloc's idiom in a loop's body,
%% `char *q = realloc(p, n); if (!q) { ... } p = q;'. The copy is a borrow of the ending pointer; where it is the one
%% borrow of it in the outer frames, it holds the memory as new memory, and the ending pointer holds none. No copy
%% leaves it as before: refused at the end. THE COPIES ARE THE POINTER'S VERY VALUE, AND THERE MAY BE SEVERAL (1.6.126):
%% `p = q + 1;' in the block took the memory too, and `free(p)' after it stopped the run in free -- the outer borrows
%% and the ending pointer are whole (ck_whole/1), or the end is refused; with two copies, `p = q; r = q;', the first
%% holds the memory and the others are its copies, which a free of any one frees (ck_exact_copy/3) -- it was `plain
%% pointer not consumed: 'q'', where clang builds it
ck_hand_out([], Frs, [], Frs).
ck_hand_out([K-S|Os], Frs0, [K-S1|Os1], Frs) :-
    (   S == loose, atom(K), findall(N, ( member(fr(Os2, _), Frs0), member(N-B, Os2), B == borrow(K) ), [N|Ns]), atom(N), ck_whole(K), forall(member(X, [N|Ns]), ck_whole(X))
    ->  S1 = none, ck_set(st(Frs0), N, loose, st(Frs1a)), foldl(ck_hand_copy(N), Ns, st(Frs1a), st(Frs1))   % the first copy holds it, the others are its copies (1.6.126)
    ;   S1 = S, Frs1 = Frs0 ),
    ck_hand_out(Os, Frs1, Os1, Frs).
ck_hand_copy(N, X, St0, St) :- ck_set(St0, X, borrow(N), St).
ck_temporary_part(id(R), St) :- atom(R), ck_is_ref(R), \+ ck_is_param(R), ck_state(St, R, borrow(R)), !.
ck_temporary_part(member(E, _), St) :- ck_temporary_part(E, St).
ck_ref_lent(E0, St, P) :- ck_strip_casts(E0, E), E = call(F, _), ck_callee_sig(F, fn(R, _, _)), ( R = ref(_, _) ; R = rref(_, _) ), !, ccl_tie_of(R, _), ck_borrows_from(E, St, P).
ck_ref_temporary(E0) :- ck_strip_casts(E0, E), E = call(F, _), \+ ( ck_callee_sig(F, fn(R, _, _)), ( R = ref(_, _) ; R = rref(_, _) ) ), catch(ccl_type_of(E, T), _, fail), T \== unknown, T \= ref(_, _), T \= rref(_, _), catch(ccl_resolve_type(T, base(_, [struct(_, _)])), _, fail).   % a class's: a pointer's holds what the call gave, new memory or not; and no call's that gives a reference, `auto &[n, c] = p;' (1.6.288)
ck_ref_value(E0) :- ck_strip_casts(E0, E), ( E = compound_lit(_, _) ; E = stmt_expr(_) ), !.
ck_ref_value(E) :- ck_ref_temporary(E).
ck_shadowed_keys(Os, Frs, Sh) :- findall(K, ( member(K-_, Os), atom(K), member(fr(Os2, _), Frs), memberchk(K-_, Os2) ), Sh0), sort(Sh0, Sh).
%% THE KEYS WHOSE BORROWS DANGLE AT A FRAME'S END: the frame's own -- but a mask of an outer key (0.297,
%% ck_shadow_outer/3), and a key of a name that an outer frame holds too, where the frame's state of it is a borrow or
%% none: a pointer of the block that holds a borrow is no object that a borrow is of, and `borrow(v)' in an outer frame
%% is the outer v's -- a pointer parameter's own, which `{ int *v; v = &x; }' in its function ended (0.297)
ck_ending_keys([], _, []).
ck_ending_keys([K-S|Os], Frs, Ks) :-
    (   S == shadow -> Ks = Ks1
    ;   ( S = borrow(_) ; S = dangling(_) ; S == none ; S == freed ; S == realloced ), member(fr(Os2, _), Frs), memberchk(K-_, Os2) -> Ks = Ks1
    ;   Ks = [K|Ks1] ),
    ck_ending_keys(Os, Frs, Ks1).
ck_run_defers([], St, St).
ck_run_defers(['$eh_only'(B)|Bs], St0, St) :- !, ( nb_current('$ck_unwinding', yes) -> ck_stmt(B, St0, St1) ; St1 = St0 ), ck_run_defers(Bs, St1, St).
ck_run_defers([B|Bs], St0, St) :- ( nb_current('$ck_unwinding', yes), ck_nrvo_defer(B, D) -> true ; D = B ), ck_stmt(D, St0, St1), ck_run_defers(Bs, St1, St).
%% THE NAMED RETURN VALUE'S DESTRUCTOR RUNS WHERE AN EXCEPTION LEAVES (1.6.214; [class.copy.elision]/1.1, cpp_nrvo_pieces/4): its defer asks the flag
%% that the return alone sets, so on the unwinding road it frees the object. `bag r; r.add(x); return r;' over a class that holds an
%% instance's object was `owner live where a call may throw, and no defer frees it'
ck_nrvo_defer('$jumpless'(block([if(_, not(id(F)), D, none)])), '$jumpless'(D)) :- atom(F), sub_atom(F, 0, _, _, '$nrvo.').
%% a return: every frame's defers run, innermost first, then no owner may be live
ck_exit_all(St0, Form) :- ck_exit_frames(St0, Form).
ck_exit_frames(dead, _) :- !.
ck_exit_frames(st([]), _) :- !.
ck_exit_frames(st([fr(Os, Ds)|Frs]), Form) :-
    ck_in_state_scope(st([fr(Os, [])|Frs]), ck_run_defers(Ds, st([fr(Os, [])|Frs]), St1)),
    (   St1 == dead -> true
    ;   st([fr(Os1, _)|Frs1]) = St1, ( Frs1 == [], Form \== unwind -> ck_leave_end(Os1), ck_complete_owners(Os1, Form), ck_complete_ties(Os1, Form) ; true ),   % an unwinding asks the leaks alone (0.237)
        ck_leaks(Os1, Form), ck_exit_frames(st(Frs1), Form) ).
%% AN EXIT RUNS A FRAME'S DEFERS UNDER THAT FRAME'S SYMBOL TABLE (0.201): the state's frames and the symbol table's are
%% pushed together, and a `return', a `break' or a `goto' closes the state's frames one by one while the symbol table
%% keeps the walk's own; a defer of an outer frame that anchors its local (`&h' of a destructor's call, the local's
%% first anchor where an aggregate's braces made it) put the anchor in the state frame of the symbol table's index, a
%% frame too deep or none: `H h{1}; for (...) { H d{2}; if (c) return 3; }' failed the check with no word. The table is
%% cut to the frame's while its defers run, and is the walk's again afterwards, however they end.
ck_in_state_scope(st(Frs), G) :- nb_getval('$ccl_scope', S0), length(Frs, N), length(S0, M), M > N, !,
    K is M - N, length(Drop, K), append(Drop, S1, S0), nb_setval('$ccl_scope', S1), ccl_tables_changed,
    ( catch(G, E, true) -> R = done ; R = failed ), nb_setval('$ccl_scope', S0), ccl_tables_changed,
    ( R == failed -> fail ; var(E) -> true ; throw(E) ).
ck_in_state_scope(_, G) :- call(G).
ck_leaks_all(st(Frs), Form) :- ck_leaks_frames(Frs, Form).
ck_leaks_frames([], _).
ck_leaks_frames([fr(Os, _)|Frs], Form) :- ck_leaks(Os, Form), ck_leaks_frames(Frs, Form).
ck_leaks([], _).
ck_leaks([N-S|Os], Form) :-
    (   S = un(live, M), ck_key_root(N, UR), \+ ck_is_param(UR) -> atom_concat(U, '.$un', N), atomic_list_concat([U, '.', M], N1), ck_fail(owner_leaked, N1, Form)   % a union's member that holds memory still (1.6.214)
    ;   ( S == loose ; S == maybe_freed ) -> ck_fail(unconsumed, N, Form)
    ;   S = mixed(_) -> ck_fail(mixed_end, N, Form)   % new memory on one road (1.6.139)
    ;   S = slot(P0) -> ck_fail(borrow_stored, P0, Form)   % a frame that the program linked in a global and leaves there (1.6.214, ck_frame_slots/1)
    ;   ( memberchk(S, [moved, unset, null, none, freed, realloced, anchor, array, shadow, junk, mj]) ; S = sj(_, _) ; S = un(_, _) ; S = far(_) ; S = tg(_) ; S = hs(_) ; S = gv(_) ; S = ra(_) ; S = borrow(_) ; S = dangling(_) ; ck_is_borrowed_field(N) ) -> true
    ;   ck_fail(owner_leaked, N, Form) ),
    ck_leaks(Os, Form).
ck_any_owner(st(Frs)) :- member(fr(Os, _), Frs), member(_-S, Os), ck_owner_state(S), !.
ck_merge_all([S], S) :- !.
ck_merge_all([A, B|T], S) :- ck_merge(A, B, C), ck_merge_all([C|T], S).

%% ---- expressions --------------------------------------------------------------------------------
%% a value that is consumed if it is an owner or a struct with own fields (a return), else used
ck_consume_or_use(E, St0, St) :- ck_owner_path(St0, E, K), ck_is_borrowed_field(K), nb_getval('$ck_ret', Ret), \+ ck_own_type(Ret), !,   % a parameter's own field returned as a plain pointer: a borrow out, the caller's still (c_str)
    ck_base_use(E, St0, St).
ck_consume_or_use(E, St0, St) :- ck_owner_path(St0, E, K), !, ck_base_use(E, St0, St1), ck_consume(K, move, E, St1, St, _).
ck_consume_or_use(move(E), St0, St) :- !, ck_expr(move(E), St0, St).
ck_consume_or_use(E, St0, St) :- ck_path(E, K), ck_by_value(E), ck_has_array_under(St0, K), !, ck_fail(own_array_by_value, K, E).
ck_consume_or_use(E, St0, _) :- ck_borrowed_owner(E, St0), \+ ck_ref_result, !, ck_borrowed_words(E, N), ck_fail(owner_copied, N, return(E)).   % `return *s;' over a parameter s (1.6.214); a reference result copies nothing: `Bag &me() { return *this; }'
ck_consume_or_use(E, St0, St) :- \+ ck_borrowed_owner(E, St0), ck_struct_path(E, St0, K), ck_by_value(E), ck_own_under(St0, K, Fs), Fs \== [], !, ck_expr(E, St0, St1), ck_move_out(St1, Fs, E, St).
ck_consume_or_use(E, St0, St) :- ck_given_expr(E, St0, St1), ck_loose_taken(E, St1, St).
ck_ref_result :- nb_getval('$ck_ret', R), ck_ref_as_ptr(R, P), P \== R.
%% a struct held by value, not a pointer to one (whose own fields are the struct's, not the pointer's to move)
ck_by_value(E) :- ccl_type_of(E, T), T \== unknown, \+ ck_is_pointer_type(T).
%% consuming an owner, by free (fclose) or by move: it must be live or null; its
%% own fields must be consumed already when it is freed, complete when it is
%% moved; nothing tied to it may still hold memory; then it and they are moved,
%% and their borrows dangle
ck_consume(K, How, Form, St0, St, Prior) :-
    ck_dropped_field(St0, K, Form), ck_state(St0, K, Prior),
    ( Prior == live -> true ; Prior == null -> true ; Prior == unset -> ck_fail(owner_unset, K, Form) ; ck_fail(use_after_move, K, Form) ),
    ck_own_under(St0, K, Fs),
    ( Prior == null -> true ; ck_fields_consumable(Fs, How, St0, Form), ( How == free -> ck_gv_left(K, Form, St0) ; ck_ties_whole(Fs, St0) ) ),
    ck_tied_consumed(St0, K, Form),
    ck_ra_end(K, St0, St0e), ck_set(St0e, K, moved, St1), ck_set_all(St1, Fs, moved, St2),
    ck_under(St2, K, All), ck_dangle_all(St2, [K|All], St).
%% AN OWNER INSIDE AN AUTODROPPED OBJECT TAKEN OUT (0.262) -- freed, moved, handed to an own parameter, returned -- is
%% refused, `dropped_field': the object's drop frees what the field holds at the scope's end. The instance's own
%% functions reach the fields through a pointer, the borrow rules' (the field whole again at the return)
ck_dropped_field(St, K, Form) :- ( atom(K), ck_key_root(K, R), R \== K, ck_autodropped(St, R) -> ck_fail(dropped_field, K, Form) ; true ).
ck_fields_consumable([], _, _, _).
ck_fields_consumable([F|Fs], How, St, Form) :-
    ck_state(St, F, S),
    (   How == free -> ( memberchk(S, [moved, unset, null]) -> true ; ck_fail(owner_leaked, F, Form) )
    ;   memberchk(S, [live, null]) -> true
    ;   S == unset -> ck_fail(owner_unset, F, Form)
    ;   ck_fail(use_after_move, F, Form) ),
    ck_fields_consumable(Fs, How, St, Form).
%% a struct by value moved out (returned, passed to an own parameter): its fields go, complete
ck_move_out(St0, Fs, Form, St) :- ck_ties_whole(Fs, St0), ck_dropped_copy(St0, Fs, Form), ck_fields_consumable(Fs, move, St0, Form), ck_set_all(St0, Fs, moved, St1), ck_dangle_all(St1, Fs, St).
%% AN AUTODROPPED OBJECT COPIED WHOLE (0.262) is refused, `dropped_copied': the copy and the object would both be
%% dropped. The reader moves it where it names it by value (ccl_amv_stmt/3), move(v), which leaves it null behind; what
%% the reader cannot see as a copy -- a statement expression's value -- stays one
ck_dropped_copy(St, [F|_], Form) :- \+ ck_moved_form(Form), ck_key_root(F, R), ck_autodropped(St, R), !, ck_fail(dropped_copied, R, Form).
ck_dropped_copy(_, _, _).
%% THE VALUE OF AN ASSIGNMENT OVER AN OBJECT THAT ITS SCOPE DROPS IS NOT TAKEN (0.287): `b = a = make(3)' and `eat(a =
%% make(3))' copied a whole -- the reader moves an object named whole by value, and an assignment is no name --, so two
%% objects held one buffer and the program freed it twice, with no refusal. Refused where a value is taken: what fills
%% an object (ck_fill/7), a call's argument, a return's value, a braced list's item; `dropped_copied', the object's name
ck_dropped_assign(E, St, Form) :- ck_assign_under(E, V), ck_autodropped(St, V), !, ck_fail(dropped_copied, V, Form).
ck_dropped_assign(_, _, _).
ck_assign_under(assign('=', id(V), _), V) :- atom(V), !.
ck_assign_under(cast(_, E), V) :- !, ck_assign_under(E, V).
ck_assign_under(cond(_, A, B), V) :- !, ( ck_assign_under(A, V) -> true ; ck_assign_under(B, V) ).
ck_assign_under(comma(_, B), V) :- !, ck_assign_under(B, V).
ck_moved_form(move(_)) :- !.
ck_moved_form(call(_, [move(_)|_])).
%% the borrows of a consumed owner dangle, in every frame
ck_dangle_all(St, [], St).
ck_dangle_all(St0, [K|Ks], St) :- ck_dangle(St0, K, St1), ck_dangle_all(St1, Ks, St).
ck_dangle(st(Frs), P, St) :- ck_unnote_replaced(P), ck_dangle_frames(Frs, P, Frs1),
    ( nb_getval('$ck_targets', [_|_]), findall(N-P, ( member(fr(Os, _), Frs1), member(K-far(Ts), Os), memberchk(P, Ts), atom_concat(N, '.$far', K) ), NPs), NPs \== [] -> ck_far_ended(NPs, st(Frs1), St1) ; St1 = st(Frs1) ), ck_hs_key_end(P, St1, St).
ck_far_ended([], St, St).
ck_far_ended([N-T|NTs], St0, St) :- ( ck_state(St0, N, borrow(_)) -> ck_set(St0, N, dangling(T), St1) ; St1 = St0 ), ck_far_ended(NTs, St1, St).
ck_dangle_frames([], _, []).
ck_dangle_frames([fr(Os, D)|T], P, [fr(Os1, D)|T1]) :- ck_dangle_owners(Os, P, Os1), ck_dangle_frames(T, P, T1).
ck_dangle_owners([], _, []).
ck_dangle_owners([N-borrow(P)|T], P, [N-dangling(P)|T1]) :- !, ck_dangle_owners(T, P, T1).
ck_dangle_owners([N-borrow('$any'(_, Fs))|T], P, [N-dangling(P)|T1]) :- memberchk(P, Fs), !, ck_dangle_owners(T, P, T1).   % a borrow of one of several (1.6.214, ck_tied_own/4)
ck_dangle_owners([N-mixed(P)|_], P, _) :- !, ck_fail(mixed_end, N, id(N)).   % a mixed pointer whose borrow ends: its new memory is lost on the other road (1.6.139)
ck_dangle_owners([N-slot(P)|_], P, _) :- !, ck_fail(borrow_stored, P, assign('=', id(N), addr(id(P)))).   % ... whose block ends with its address in the slot (1.6.214)
ck_dangle_owners([X|T], P, [X|T1]) :- ck_dangle_owners(T, P, T1).
%% a read of an owner, a field, a borrow, an anchor
ck_read(K, S) :- ( memberchk(S, [live, null, none, anchor, loose, array]) -> true ; S = borrow(_) -> true ; S = slot(_) -> true ; S = mixed(_) -> true ; S = dangling(P) -> ck_fail_dangling(K, P) ; S == unset -> ck_fail(owner_unset, K, id(K)) ; ( S == freed ; S == maybe_freed ; S == realloced ) -> ck_fail(use_after_free, K, id(K)) ; ck_fail(use_after_move, K, id(K)) ).

%% the walk's clauses are ordered by what a node is most often (counted on
%% the B-tree: a third are names, then members, operators, literals), and a
%% node no clause below cares for is walked without a univ: an operator or a
%% number was tried against every head before the last clause took it, a
%% `x->f' that is no owner's key computed its path, looked it up, then went
%% the generic way with its field name as a child
ck_expr(_, dead, dead) :- !.
ck_expr(E, St, St) :- \+ compound(E), !.                                          % an operator, a number, a name as a field
ck_expr(member(C, F), _, _) :- ck_dropped_value(C), !, ck_fail(dropped_temporary, temporary, member(C, F)).   % a member of a call's value that has a drop (0.262)
ck_expr(addr(C), _, _) :- nonvar(C), C = compound_lit(T, _), ck_dropped_elem(T), !, ck_fail(dropped_temporary, temporary, addr(C)).   % (1.6.214)
ck_expr(comma(A, _), _, _) :- ck_dropped_memory(A, D), !, ck_dropped_name(D, N), ck_fail(dropped_memory, N, D).   % a comma's left operand is thrown away wherever it stands (0.309)
ck_expr(addr(E), _, _) :- ccl_c_no_lvalue(E), catch(ccl_type_of(E, T0), _, fail), T0 \== unknown, ( ir_sized_text(E, A) -> true ; catch(ir_type_aka(T0, A), _, fail) ), !, nb_getval('$ck_fn', Fn), nb_getval('$ck_line', L), throw(error(not_lowered(address_of_rvalue(A)), where(Fn, line(L)))).   % C: THE ADDRESS OF A FORM THAT IS NO LVALUE (1.6.13, ccl_c_no_lvalue/1), in clang's words, before the lowering meets it: `int *p = &(c ? a : b);' was `plain pointer not consumed'
ck_expr(list_lit(L, _, _), _, _) :- !, nb_getval('$ck_fn', Fn), throw(error(not_lowered(list_literal_with_no_type_given), where(Fn, line(L)))).   % a literal where no place gives it a type (0.263)
%% A UNION'S OWN MEMBER IS FOLLOWED WHERE EVERY USE OF THE UNION IS PLAIN TO SEE (1.6.214; C17 6.5.2.3/3, footnote 97): `union u { own char *o; char
%% *p; } v;' -- `v.o = strdup("ab"); return 0;' was built, a leak, and `free(v.o); v.p[0]', a read of the freed block through the other
%% member. The union's key, `v.$un', holds un(live, M), the member that was given new memory, or un(freed, M); a store into the union over a live
%% one is a leak too, `an owner overwritten'; and a join of two paths that differ knows nothing (ck_merge_state/3), as the program's tag tells
%% which member is there, so that `if (x.k == 1) free(x.u.o);' stays taken. A union whose address, whose whole value or whose
%% own member's value goes elsewhere is not followed (ck_un_objects/2), as before
ck_expr(E, St0, St) :- nb_getval('$ck_unions', [_|_]), ck_un_form(E, St0, How, K, M), !, nb_setval('$ck_un_busy', E),
    ( How == read -> ck_fail(use_after_free, M, E) ; true ),
    ( How == store, ck_state(St0, K, un(live, M0)), \+ ck_un_mentions(E, K) -> atom_concat(U, '.$un', K), atomic_list_concat([U, '.', M0], N0), ck_fail(owner_overwritten, N0, E) ; true ),
    ck_expr(E, St0, St1), nb_setval('$ck_un_busy', none), ck_un_after(How, E, K, M, St1, St).
ck_expr(id(F), _, _) :- ck_jumping_fn_value(F), !, ck_fail(longjmp_fn_value, F, id(F)).   % a function that may longjmp, as a value (1.6.17, ck_jump_call/3)
ck_expr(id(N), St, St) :- !, ( ck_state(St, N, S) -> ck_read(N, S) ; true ), ck_el_read(St, N), ck_held_read(St, N).   % what a holder's storage holds is read with it (0.217)
ck_expr(deref(id(P)), St, St) :- atom(P), ck_released(P), atom_concat('*', P, K), ck_state(St, K, S), !, ck_read(K, S).   % a releaser's `*p', read as its owner is (1.6.126)
ck_expr(int(_), St, St) :- !.
ck_expr(uint(_), St, St) :- !.
ck_expr(long(_), St, St) :- !.
ck_expr(ulong(_), St, St) :- !.
ck_expr(wstr(_), St, St) :- !.
ck_expr(u16str(_), St, St) :- !.
ck_expr(u32str(_), St, St) :- !.
ck_expr(u8str(_), St, St) :- !.
ck_expr(wchr(_), St, St) :- !.
ck_expr(u16chr(_), St, St) :- !.
ck_expr(u32chr(_), St, St) :- !.
ck_expr(wb(_), St, St) :- !.
ck_expr(uwb(_), St, St) :- !.
ck_expr(float(_), St, St) :- !.
ck_expr(imag(_), St, St) :- !.
ck_expr(imagf(_), St, St) :- !.
ck_expr(imagl(_), St, St) :- !.
ck_expr(imagi(_, _), St, St) :- !.
ck_expr(chr(_), St, St) :- !.
ck_expr(str(_), St, St) :- !.
ck_expr(label_addr(_, _), St, St) :- !.   % GNU's address of a label (1.6.79)
ck_expr(member(E, F), St0, St) :- ck_elem_key(member(E, F), K), !, ck_elem_read(St0, member(E, F), K), St = St0.   % (1.6.214)
ck_expr(member(E, F), St0, St) :- ck_path(member(E, F), K), ck_state(St0, K, S), !, ck_base_read(E, St0, St), ck_read(K, S), ck_held_read(St, K).
ck_expr(member(E, F), St0, St) :- !, ck_base_read(E, St0, St), ( ck_path(member(E, F), K) -> ck_held_read(St, K), ck_held_member_read(St, member(E, F), K) ; ck_mh_read(member(E, F), St0) ).   % a member reads what it holds, not its siblings (0.217)
ck_expr(arrow(E, F), St0, St) :- ck_path(arrow(E, F), K), ck_state(St0, K, S), !, ck_expr(E, St0, St), ck_read(K, S).
ck_expr(arrow(E, F), St0, St) :- !, ck_expr(E, St0, St), ck_mh_alias_read(E, F, St0).
ck_expr(index(A, I), St0, St) :- ck_elem_key(index(A, I), K), !, ck_elem_read(St0, index(A, I), K), St = St0.   % (1.6.214)
ck_expr(index(A, I), St0, St) :- !, ck_expr(A, St0, St1), ck_expr(I, St1, St), ck_mh_read(index(A, I), St0).
ck_expr(deref(A), St0, St) :- ( nb_getval('$ck_fl2_held', yes) ; nb_current('$ck_holders', [_|_]) ), !, ck_expr(A, St0, St), ck_mh_read(deref(A), St0).
ck_expr(bin(Op, A, B), St0, St) :- Op \== '&&', Op \== '||', !, ck_expr(A, St0, St1), ck_expr(B, St1, St).
ck_expr(E, St0, St) :- ck_sj_written(E, SjL), ( ck_state(St0, '$sj', sj(_, _)) -> true ; ck_res_local(SjL) ), \+ ck_sj_walking(E), !, ck_sj_walk(E, St0, St).   % A KEY GIVEN A VALUE SINCE A SETJMP (1.6.17): walked by the clauses below, then noted (ck_sj_write/3)
ck_expr(E, St0, St) :- ck_unary_shape(E, A), !, ck_expr(A, St0, St).           % a wrapper around one expression: its child
ck_expr(move(E), St0, St) :- ck_hs_object(E, St0, Hs), !, ck_expr(E, St0, St1), ck_hs_give_all(Hs, E, move(E), St1, St).   % a struct whole (1.6.214)
ck_expr(move(E), St0, St) :- ck_hs_taken(E, St0, H), !, ck_expr(E, St0, St1), ck_hs_give(H, E, move(E), St1, St).   % (1.6.214)
ck_expr(move(E), St0, St) :- ck_slots_moved(E, Ks), !, ck_expr(E, St0, St1), ck_dangle_all(St1, Ks, St).   % ... of an array whose elements' own fields are slots
ck_expr(move(E), St0, St) :- ck_own_elem(E, K), !, ck_expr(E, St0, St1), ck_dangle(St1, K, St).   % an element out: the array's borrows dangle
ck_expr(move(id(N)), St0, St) :- ck_ref_record(N, St0), !, ck_expr(move(deref(id(N))), St0, St).   % C++: `S t = move(x);' over `S &x', the caller's object as `*x' is (1.6.214)
ck_expr(move(E), St0, St) :- ck_struct_path(E, St0, K), ck_by_value(E), ck_own_under(St0, K, Fs), Fs \== [], !, ck_expr(E, St0, St1), ck_move_out(St1, Fs, move(E), St).   % a struct with owners moved whole: its fields go
ck_expr(move(E), St0, St) :- !, ( ( ck_owner_path(St0, E, K) ; ck_tg_owner(E, St0, K) ) -> ck_base_use(E, St0, St1), ck_consume(K, move, move(E), St1, St, _) ; ck_moves_library(E) -> ck_expr(E, St0, St) ; ck_name(E, N), ck_fail(move_of_non_owner, N, move(E)) ).
ck_expr(scoped(_, N), St0, St) :- !, ck_expr(id(N), St0, St).                  % C++ (M6)
ck_expr(ccast(_, _, E), St0, St) :- !, ck_expr(E, St0, St).
ck_expr(new(_, Args), St0, St) :- !, ck_exprs(Args, St0, St).
ck_expr(new_array(_, N), St0, St) :- !, ck_expr(N, St0, St).
ck_expr(delete(E), St0, St) :- !, ck_expr(call(id(free), [E]), St0, St).
ck_expr(delete_array(E), St0, St) :- !, ck_expr(call(id(free), [E]), St0, St).
ck_expr(delete_poly(E, D, _), St0, St) :- !, ck_quiet(ck_expr(D, St0, St1)), ck_expr(call(id(free), [E]), St1, St), ck_dtor_throw_point(D, St).   % the destructor, then the free of the complete object (0.108)
ck_expr(alloc(_, _, Call), St0, St) :- !, ( Call = call(AF, As) -> ck_exprs(As, St0, St), ck_throw_point(AF, St) ; St = St0 ).   % a new-expression's block (0.202): the allocation function's arguments read, the block fresh
%% ... `delete[]' of elements that own, whose destructors or drops the loop before it ran by the count (1.6.214, cpp_delete_array/3): the fields of
%% the pointer's object are gone, `void kill(own R *p) { delete[] p; }' was `owner leaked: 'p->p''
ck_expr(dealloc('$elems', F, X), St0, St) :- !, ( ck_path(X, K), St0 = st(Frs), atom_concat(K, '->', Pre), findall(K1, ( member(fr(Os, _), Frs), member(K1-S, Os), sub_atom(K1, 0, _, _, Pre), ck_owner_state(S) ), Ks), Ks \== [] -> ck_set_all(St0, Ks, moved, St1) ; St1 = St0 ), ck_expr(dealloc(none, F, X), St1, St).
ck_expr(dealloc(D, _, X), St0, St) :- !, ( D == none -> St1 = St0 ; ck_quiet(ck_expr(D, St0, St1)) ), ck_expr(call(id(free), [X]), St1, St), ck_dtor_throw_point(D, St).   % a delete-expression (0.202): the destructor, then the block given back -- a free of the pointer to the check
ck_expr(call(id(F), Args), St0, St) :- nb_current('$ccl_ovl', Os), Os \== [], ccl_ovl_pick(F, Args, ok(N)), N \== F, !, ck_expr(call(id(N), Args), St0, St).   % clang's overloadable (1.6.196)
%% ... and a memcpy or a memmove of one struct with own fields copies its owners as an assignment does (1.6.214): `memcpy(&t, &s, sizeof t); free(s.a); free(t.a);' was built, a double free
ck_expr(call(id(F), [D0, S0, N]), St0, St) :- memberchk(F, [memcpy, memmove]), ( N = sizeof(_) -> true ; N = sizeof_type(_) ), ck_pointed(D0, L), ck_pointed(S0, R), catch(ccl_type_of(L, T), _, fail), T \== unknown, catch(ccl_type_of(R, T1), _, fail), ck_same_type(T, T1), \+ ck_is_pointer_type(T), ck_owner_in_type(T), ck_mem_struct(L, St0), ck_mem_struct(R, St0), !, ck_expr(assign('=', L, R), St0, St).
ck_expr(call(id(memset), [P0, V, N]), St0, St) :- ck_strip_casts(P0, X), nonvar(X), ck_whole_ptr(deref(X), St0, _, Ks), !,   % ... and of what a pointer points to (1.6.214)
    ck_expr(V, St0, St1), ck_expr(N, St1, St2), ( ck_null(V) -> S = null ; S = unset ), ck_fill_over(Ks, St2, S, call(id(memset), [P0, V, N]), St).
ck_expr(call(id(memset), [addr(P), V, N]), St0, St) :- ck_path(P, K), ck_fill_keys(St0, K, Ks), Ks \== [], !,   % a fill of an object with owners (0.297, ck_fill_over/5)
    ck_expr(V, St0, St1), ck_expr(N, St1, St2), ( ck_null(V) -> S = null ; S = unset ), ck_fill_over(Ks, St2, S, call(id(memset), [addr(P), V, N]), St).
ck_expr(call(id(F), [A0, B]), St0, St) :- ccl_lang(cpp), ck_implicit_assign_fn(F), !, ck_throw_point(id(F), St0), ( A0 = addr(A) -> true ; A = deref(A0) ), ( ck_cloned_members(F, Ns) -> ck_plain_call(F, [A0, B], St0, St1), ck_members_assigned(Ns, A, B, St1, St) ; ck_expr(assign('=', A, B), St0, St) ).   % A CLASS'S IMPLICIT ASSIGNMENT IS THE ASSIGNMENT OF THE WHOLE OBJECT (1.6.196): what it holds follows it as a struct's does
ck_expr(call(id(F), [addr(id(N)), B]), St0, St) :- ccl_lang(cpp), ck_implicit_copy_fn(F), ck_is_local(N), !, ck_throw_point(id(F), St0), ( ck_cloned_members(F, Ns) -> ck_strip_move(B, E), ck_plain_call(F, [addr(id(N)), B], St0, St1), ( ck_path(E, _) -> ck_members_assigned(Ns, id(N), E, St1, St) ; St = St1 ) ; ck_expr(assign('=', id(N), B), St0, St) ).   % ... and its implicit copy constructor a declaration's initialization of a local by the whole object (1.6.196)
ck_expr(call(id(F), [D, B]), St0, _) :- ccl_lang(cpp), ck_implicit_copy_fn(F), ck_strip_move(B, E), ck_path(E, P), ck_under_states(St0, P, Ps), member(_-borrow(X), Ps), ck_short_lived(X), !,   % ... elsewhere, in new memory, a member's or an element's place, what a local's end would leave dangling is not stored
    ck_fail(borrow_stored, X, call(id(F), [D, B])).
ck_expr(call(id(F), [addr(E)]), St0, St) :- ck_lib_dtor(F), !, ck_temp_ended(F, [addr(E)], St0, St).   % a library object's destructor reads nothing it holds (0.216)
ck_expr(call(id(F), [A0|As]), St0, St) :- ck_lib_replacing(F, A0, St0, Obj), !,   % what it held replaced: not read (0.216)
    ( A0 = addr(P0), ck_path(P0, _) -> St0a = St0 ; ck_expr(A0, St0, St0a) ), ck_args_(As, id(F), 2, St0a, St1), ck_throw_point(id(F), St1), ck_lib_replace(Obj, F, [A0|As], St0, St1, St).
ck_expr(call(id(F), Args), St0, St) :- ck_cont_op(F, Args, V, Op), !, ck_cont_call(Op, V, F, Args, St0, St).   % a container's last element, and a map's under a constant key (1.6.214)
ck_expr(call(id(F), Args), St0, St) :- nb_getval('$ck_tops', [_|_]), ck_cont_fold(F, Args, St0, St1), St1 \== St0, !, ck_expr(call(id(F), Args), St1, St).
ck_expr(call(id(F), Args), St0, St) :- ck_lit_from(F), !, ck_lit_args(Args, call(id(F), Args), St0, St).   % a literal's elements, moved into the container (1.6.142, ck_lit_from/1)
ck_expr(call(id(F), Args), St0, St) :- !, ck_plain_call(F, Args, St0, St).
ck_expr(call(F, Args), St0, St) :- !,
    ck_expr(F, St0, St1),
    ( ccl_type_of(F, FT), ck_fn_params(FT, Ps) -> ck_args(Args, params(Ps), St1, St2), Cal = params(Ps) ; ck_exprs(Args, St1, St1b), ck_static_replaced(none, St1b, St2), Cal = none ), ck_throw_point(F, St2), ck_el_call(Cal, Args, St2, St).
%% assignment: to an owner or an own field; to a struct by value with own fields;
%% to a tied slot; to a local plain pointer (a borrow, or not); to any other
%% place, by its type
ck_expr(assign('=', L, R), St0, St) :- nonvar(L), ck_signal_slot(L), ck_fn_named(R, F), ck_jumping_fn_value(F), !, ck_lval_use(L, St0, St).   % `sa.sa_handler = on' (1.6.214, ck_lj_async/3)
ck_expr(assign(Op, L, R), St0, St) :- nb_getval('$ck_tops', Ts), Ts = [_|_], nonvar(L), L \= id(_), findall(V, ( member(V, Ts), ck_sub_term(X, L), X == id(V) ), Vs), Vs \== [], ck_cont_fold_(Vs, St0, St1), St1 \== St0, !, ck_expr(assign(Op, L, R), St1, St).   % a store into an element: another's value may go there (1.6.214)
ck_expr(assign('=', L, R), St0, St) :- ck_vptr_slot(L), !, ck_expr(R, St0, St1), ck_lval_use(L, St1, St).   % A TABLE POINTER is static storage, never memory the check follows (ck_carries_, 0.127): a base-variant constructor stores the construction tables its `$vtt' names (0.172)
ck_expr(assign('=', id(G), R0), St0, St) :- ck_frame_slot(G), ck_state(St0, G, SG), !, ck_frame_place(R0, St0, R), ck_expr(R, St0, St1),
    ( ck_borrows_from(R, St1, P), \+ ( ck_state(St1, P, SP), memberchk(SP, [null, none]) ) -> ( ( P = '$sh'(_) -> true ; ck_state(St1, P, anchor), ck_short_lived(P) ) -> S = slot(P) ; ck_fail(borrow_stored, P, assign('=', id(G), R0)) ) ; S = none ), ( S == SG -> St = St1 ; ck_set(St1, G, S, St) ).
%% C++: A POINTER GIVEN THROUGH A REFERENCE TO ONE (1.6.214; [dcl.ref]/1): `void loc(const char *&r) { char b[4]; r = b; }' and `int *&r = g; r = &x;' over a
%% global g were built, a dead local's address left where the caller reads it: the store was read as one through the pointer that the
%% reference names. An address of a local is stored where the reference is bound (ck_where/3), and a local pointer or slot behind it holds what it is
%% given, as `*r = b' in C does; new memory given to a parameter `char *&r' is the caller's, as before
ck_expr(assign('=', id(N), R), St0, St) :- ck_is_ref(N), \+ ck_released(N), ck_local_type(N, RT), catch(ccl_resolve_type(RT, ptr(_, T)), _, fail), \+ ck_own_type(T), catch(ccl_resolve_type(T, ptr(_, _)), _, fail), ck_carries_type(T), ck_where(id(N), St0, W),
    ck_kind(R, St0, K), ( K = borrow(P), P \= static(_), \+ ck_state(St0, P, loose), ( W = local(_) -> true ; ck_state(St0, P, anchor) ) -> true ; ( K == null ; K = borrow(static(_)) ), W = local(_) ), !,
    ck_into_plain(N, R, assign('=', id(N), R), W, St0, St).
ck_expr(assign(Op, id(N), R), St0, St) :- ck_is_ref(N), !, ck_expr(assign(Op, deref(id(N)), R), St0, St).   % C++: through the reference
%% THE RIGHT SIDE IS WALKED FIRST, as the lowering evaluates it (C++17 [expr.ass]/1; 0.197), then the place: `p->next =
%% take(p)' over an own parameter of take frees p before p->next is written, a use after the move
ck_expr(assign('=', L, R), St0, St) :- ck_owner_path(St0, L, K), \+ ck_plain_null(St0, L), !,
    ck_const_owner_slot(L),
    ck_into_own(K, R, assign('=', L, R), St0, St1, _), ck_base_use(L, St1, St).
ck_expr(assign(Op, '$init'(L), R), St0, St) :- !, b_setval('$ck_init_place', L), ck_expr(assign(Op, L, R), St0, St), b_setval('$ck_init_place', none).   % an initialization that the desugaring writes as a store (1.6.137)
%% AN INSTANCE'S OBJECT STORED THROUGH A PLACE WHOSE OWNERS THE CHECK DOES NOT FOLLOW (1.6.137): `*p = t', `a[i] = t'
%% over a pointer or an array of objects -- the place's old value is dropped (library(ccl_ir)'s ir_place_drop/2) and the
%% value's owners go to the place's owner, as an argument by value goes to its callee: an object moved whole (the
%% reader's walk moves an object that its scope drops, `move(t)'), a call's value, a compound literal. Any other value,
%% a copy of a place's, keeps the rules below
ck_expr(assign('=', L, R), St0, St) :- ( L = id(N0) -> ck_global_name(N0) ; L \= '$init'(_) ), \+ ( ck_path(L, K0), ck_own_under(St0, K0, [_|_]) ),
    catch(ccl_type_of(L, T0), _, fail), ck_drop_place(L, T0), ck_handed_value(R), !,
    ck_handed_expr(R, St0, St1), ck_lval_use(L, St1, St2), ( ck_slots_under(L, Ks) -> ck_dangle_all(St2, Ks, St) ; St = St2 ).   % what the old value's slots held is freed (1.6.214)
%% A STRUCT WITH OWN FIELDS STORED WHOLE THROUGH A POINTER (1.6.214; C17 6.5.16.1/2): `*s = (struct S){0}', `*s = t', `*h = make()'. The value fills an object of its own, as
%% a declaration's does, whose fields are then the pointee's: a live one there is `owner overwritten', the source's are moved. `*s = (struct S){0};' over a live
%% field was built, and lost it, `*d = *s' copied an owner, a double free, each with no word, and `free(s->a); *s = t;' was refused, `owner leaked: 't.a''
ck_expr(assign('=', L, R), St0, St) :- ck_whole_ptr(L, St0, P, Ks), !, catch(ccl_type_of(L, T), _, fail), ( ck_borrowed_owner(R, St0) -> ck_fail(owner_copied, P, assign('=', L, R)) ; true ),
    ck_var_fields('$whole', T, Fs), ck_states(Fs, unset, FOs), ck_push(St0, St1), ck_declare_all(St1, FOs, St2), ck_fill('$whole', T, R, assign('=', L, R), St2, St3), St3 = st([fr(Os, _)|_]),
    ( \+ R = compound_lit(_, _), ck_strip_move(R, R1), ck_borrows_from(R1, St0, X), X \= static(_), \+ ck_struct_path(R1, St0, X), ck_short_lived(X) -> ck_fail(borrow_stored, X, assign('=', L, R)) ; true ), St3 = st([_|Frs]), ( ck_place_over(L, T) -> Over = over ; Over = new ), ck_whole_set(Ks, P, Os, Over, assign('=', L, R), st(Frs), St).   % an instance's object: its old value is dropped first (1.6.137)
ck_expr(assign('=', L, R), St0, St) :- ck_path(L, K), ck_by_value(L), ck_own_under(St0, K, [_|_]), !,
    ( ccl_type_of(L, T) -> true ; T = unknown ),
    ( L = id(V), ck_autodropped(St0, V) -> Over = over ; ck_place_over(L, T) -> Over = over ; Over = new ),   % an object that its scope drops, named by its name: its old value is dropped first (0.287); a place of the program's code (1.6.137)
    ck_fill(K, T, R, assign('=', L, R), Over, St0, St1), ck_base_use(L, St1, St).
ck_expr(assign('=', L, R), St0, St) :- ck_path(L, K), ck_tied_to(K, Root), \+ ( ck_hs_typed(L), \+ ck_declared_tie(K, _) ), !,   % ... but an own field of the object that a tied member names, `q->tail->next = move(m);' over `struct n *tail tie head;', an own slot as any (1.6.214)
    ck_into_tied(K, Root, R, assign('=', L, R), St0, St1), ck_base_use(L, St1, St).
ck_expr(assign('=', L, R), St0, St) :- ck_own_elem(L, K), !,                 % an element: an own slot; the old one freed by the lowering
    ck_into_own(none, R, assign('=', L, R), St0, St1, _), ck_lval_use(L, St1, St2), ck_dangle(St2, K, St).
ck_expr(assign('=', id(N), R), St0, St) :- ( ck_state(St0, N, _) ; ck_is_local(N) ), !,
    ck_expr(R, St0, St1),
    (   ck_whole_value(R, V), V == id(N), ck_state(St1, N, SV), memberchk(SV, [loose, mixed(_)]) -> St = St1   % its own value back, `p = strcat(p, s)' (1.6.214)
    ;   ck_plain_assigned(N, R, St0, St1, St) ).
%% A STORE THROUGH A LIBRARY MEMBER (0.216): `m[k] = &x' and `v[0] = &y' write what a library object holds, through the
%% reference its member answers; the object holds the borrow as its own member calls do (ck_lib_store/4)
ck_expr(assign('=', call(id(G), [A0|As]), R), St0, St) :- atom(G), cpp_library_function(G), ck_lib_member(G), ck_lib_holder(A0, St0, Obj),
    ck_lib_obj_type(Obj, T), ck_holds_lib_borrow(T), !,
    ck_expr(R, St0, St1), ck_cont_exprs(G, [A0|As], St1, St2), ck_lib_self(Obj, St2, Self),
    ( ck_lib_no_store(G) -> Hs = [R] ; Hs = [R|As] ),   % through a lookup (`m.at(k) = &x') the key is not stored
    (   ck_lib_elems_own(T, G) -> St = St2
    ;   ck_cont_op(G, [A0|As], V, key(N)) -> atomic_list_concat([V, '.[', N, '].$held'], K), ( ck_lib_handed([R], Self, St2, P) -> S = borrow(P) ; S = none ), ck_put_key(V, K, S, St2, St), ck_note_holder(V)   % (1.6.214)
    ;   ck_lib_handed(Hs, Self, St2, P) -> ck_lib_store_into(Obj, P, join, assign('=', call(id(G), [A0|As]), R), St2, St) ; St = St2 ).
ck_expr(assign('=', L, R), St0, St) :- !,
    ( ck_path(R, RK), ck_by_value(R), ck_has_array_under(St0, RK) -> ck_fail(own_array_by_value, RK, assign('=', L, R)) ; true ),
    (   ck_ref_view(L, LV), ccl_type_of(LV, T), T \== unknown   % the place's type with each reference its referent (1.6.22, ck_ref_view/2)
    ->  (   ck_hs_object(L, St0, LHs) -> ck_slot_name(L, Name), ck_where(L, St0, W), ck_hs_fill(L, R, LHs, Name, W, assign('=', L, R), St0, St1)   % a struct with own fields into an element (1.6.214)
        ;   ck_slots_moved(L, Ks) -> ck_slot_name(L, Name), ck_where(L, St0, W), ck_hs_fill(L, R, [], Name, W, assign('=', L, R), St0, St1a), ck_dangle_all(St1a, Ks, St1)   % ... of an array whose elements' own fields are slots, which frees the old ones' memory
        ;   ck_own_type(T), ck_mh_plain(L), ck_mh_owner(L, St0, _), ck_kind(R, St0, borrow(_)) -> ck_slot_name(L, Name), ck_into_plain(Name, R, assign('=', L, R), unknown, St0, St1)   % a record of a block given another place's, `s[0] = s[1]' (1.6.214)
        ;   ck_own_type(T), ck_carries_type(T) -> ck_into_own(none, R, assign('=', L, R), St0, St1a, Kd), ck_hs_moved_kind(R, St0, Kd, Kd1), ck_hs_stored(L, Kd1, assign('=', L, R), St1a, St1b), ck_weak_store(L, R, St1b, St1)   % AN ELEMENT OF AN OWN BUFFER THAT CARRIES NO POINTER IS A PLAIN VALUE'S SLOT (0.274): `own int *data' puts own with the pointee (ck_own_type/1), so `b->data[i]' has the type `own int', and `b->data[i] = q[i]' over a parameter q was `borrow_stored', a number taken for a borrow of q
        ;   ck_view_self(L, R, St0) -> ck_expr(R, St0, St1)   % a view given a view of its own source, through its pointer (0.295)
        ;   ck_where(L, St0, local(E1)), ck_record_copied(R, E1, St0, St0, St1) -> true
        ;   ck_carries_type(T) -> ck_slot_name(L, Name), ck_where(L, St0, W), ck_into_plain(Name, R, assign('=', L, R), W, St0, St1)
        ;   ck_holds_lib_borrow(T) -> ck_into_lib_slot(L, R, assign('=', L, R), St0, St1)
        ;   ck_expr(R, St0, St1) )
    ;   ck_lib_obj_type(L, T), ck_carries_type(T) -> ck_ref_slot(L, R, assign('=', L, R), St0, St1)
    ;   ck_lib_obj_type(L, T), ck_holds_lib_borrow(T) -> ck_into_lib_slot(L, R, assign('=', L, R), St0, St1)
    ;   ck_expr(R, St0, St1) ),
    ck_lval_use(L, St1, St).
ck_expr(assign(_, L, R), St0, St) :- !, ck_expr(R, St0, St1), ( L = member(_, _) -> ck_expr(L, St1, St) ; ck_lval_use(L, St1, St) ).   % a compound assignment reads the member it writes
ck_expr(sizeof(_), St, St) :- !.
ck_expr(sizeof_type(_), St, St) :- !.
ck_expr(alignof_expr(_), St, St) :- !.                                 % GNU's `__alignof__(e)' (0.205): unevaluated, as sizeof's operand
ck_expr(offsetof(_, _), St, St) :- !.
ck_expr(contract_violation(_, _, _), St, St) :- !.
ck_expr(rtti(_), St, St) :- !.                                                     % RTTI's nodes (0.108)
ck_expr(eh_alloc(_), St, St) :- !.                                                 % an exception's storage, handed to __cxa_throw (0.108)
ck_expr(eh_throw(P, _, _), St0, St) :- !, ck_expr(P, St0, St), ck_throw_point(throw, St).   % a throw unwinds as a call that throws (0.237)
ck_expr(eh_rethrow, St, St) :- !, ck_throw_point(throw, St).   % ... and `throw;' (0.237)
ck_expr(eh_terminate, St, St) :- !.
ck_expr(rtti_dyn(X), St0, St) :- !, ck_expr(X, St0, St).
ck_expr(dyncast(X, _, _, _), St0, St) :- !, ck_expr(X, St0, St).
ck_expr(dyncast_ref(X, _, _, _), St0, St) :- !, ck_expr(X, St0, St).
ck_expr(va_arg(AP, _), St0, St) :- !, ck_expr(AP, St0, St).
ck_expr(cond(C, A, B), St0, St) :- !, ck_cond_walk(C, St0, St1, St2), ( St1 == dead -> StA = dead ; ck_expr(A, St1, StA) ), ( St2 == dead -> StB = dead ; ck_expr(B, St2, StB) ),
    ( ck_expr_ends(A) -> St3 = StB ; ck_expr_ends(B) -> St3 = StA ; ck_merge(StA, StB, St3) ), ( St3 == dead -> St = St0 ; St = St3 ).   % an arm that does not return ends its path: the other's state goes on (1.6.128)
ck_expr(bin(Op, A, B), St0, St) :- ( Op == '&&' ; Op == '||' ), !, ck_cond_walk(bin(Op, A, B), St0, StT, StF), ck_merge(StT, StF, St1), ( St1 == dead -> St = St0 ; St = St1 ).
%% a statement expression: its last expression is its value, consumed when it
%% is an owner (clone's fresh copy leaves this way), else used
ck_expr(stmt_expr(block(Is)), St0, St) :- append(Init, [expr(L, E)], Is), !,
    ccl_scope_push, ck_bpath_push, ck_push(St0, St1), ck_stmts(Init, St1, St2), ck_line(L),
    ( St2 == dead -> St3 = dead ; ck_anchor_addrs(E, St2, St2a), ( E = id(AN), atom(AN), atom_concat('$at', _, AN) -> ck_expr(E, St2a, St3) ; ck_consume_or_use(E, St2a, St3) ) ),   % a placement new's address is read, its memory the pointer's that it was given still (1.6.214)
    ck_scope_end(St3, St), ck_bpath_pop, ccl_scope_pop.
ck_expr(stmt_expr(B), St0, St) :- !, ck_stmt(B, St0, St).
ck_expr(compound_lit(T, init(Items)), St0, St) :- ck_view_type(T), !, ck_view_items(Items, St0, St).   % a view's: its items read, no slot stored (0.295)
ck_expr(compound_lit(T, init(Items)), St0, St) :- ck_dropped_elem(T), !, ck_owned_slots(Items, T, St0, St).   % (1.6.214)
ck_expr(compound_lit(T, init(Items)), St0, St) :- !, ( nb_current('$ck_lit_own', yes) -> nb_setval('$ck_lit_own', no), ck_init_slots(Items, T, none, St0, St), nb_setval('$ck_lit_own', yes) ; ck_init_slots(Items, T, none, St0, St) ).
ck_expr(E, St0, St) :- compound(E), !, E =.. [_|Args], ck_exprs(Args, St0, St).
ck_expr(_, St, St).
ck_plain_call(F, Args, St0, St) :- ck_rd_spared(F, Args, St0, V), !, nb_setval('$ck_unread', V), ( catch(ck_plain_call(F, Args, St0, St1), X, ( nb_setval('$ck_unread', none), throw(X) )) -> nb_setval('$ck_unread', none), St = St1 ; nb_setval('$ck_unread', none), fail ).   % `bus_free(&b)' over a dead registration (1.6.214)
ck_plain_call(F, Args, St0, St) :- ck_cb_args(F, Args, ArgsW), ck_args(ArgsW, id(F), St0, St1b), ck_ccl_clear(F, Args, St1b, St1a), ck_cb_points(F, Args, St1a), ck_throw_point(id(F), Args, St0, St1a), ck_jump_call(F, Args, St1a, St1j), ck_sj_after(F, St1j, St1k), ck_async_arm(F, Args, St1k, St1), ck_lib_store(F, Args, St1, St2), ck_flow_store(F, Args, St2, St3a), ck_fl2_store(F, Args, St3a, St3), ck_lib_free_store(F, Args, St3, St4), ck_el_call(id(F), Args, St4, St5), ck_temp_ended(F, Args, St5, St6), ck_gv_copied(F, Args, St6, St).   % what a library object is handed it holds (0.216), what a function of the program or a free library function stores (0.217)
ck_pointed(E0, X) :- ck_strip_casts(E0, E), ( E = addr(X) -> true ; E = id(P), atom(P), X = deref(E) ).
ck_mem_struct(E, St) :- ( E = deref(id(P)) -> ck_own_under(St, P, [_|_]) ; ck_path(E, K), ck_own_under(St, K, [_|_]) ).
ck_whole_ptr(L, St, P, Ks) :- ( L = deref(id(P)) -> true ; L = index(id(P), I), I == int(0) ), atom(P), ck_own_under(St, P, Ks0), atom_concat(P, '->', P1), findall(K, ( member(K, Ks0), sub_atom(K, 0, _, _, P1) ), Ks), Ks \== [].
ck_whole_set([], _, _, _, _, St, St).
ck_whole_set([K|Ks], P, Os, Over, Form, St0, St) :- ck_state(St0, K, S0), ( Over == new, memberchk(S0, [live, partial]) -> ck_fail(owner_overwritten, K, Form) ; true ), atom_concat(P, '->', P1), atom_concat(P1, N, K), atom_concat('$whole.', N, W),
    ( memberchk(W-S, Os) -> ck_set(St0, K, S, St1) ; St1 = St0 ), ck_whole_set(Ks, P, Os, Over, Form, St1, St).
%% THE IMPLICIT ASSIGNMENT OF A CLASS THAT HOLDS AN INSTANCE'S OBJECT (1.6.214; cpp_clone_of/2) drops the object's old instances and
%% stores clones: a call that may replace what the object owns, and each other member assigned as a struct's is
ck_cloned_members(F, Ns) :- ( '$cpp_implicit_assign'(C, _, F) -> true ; '$cpp_implicit_copy'(C, _, F) ), cpp_holds_owners(base([], [typedef(C)])), !, cpp_class(C, cls(_, Data, _, _, _, _)),
    findall(N, ( member(member(T, N, _), Data), atom(N), N \== '$vptr', N \== anon, \+ cpp_holds_owners(T) ), Ns).
ck_members_assigned([], _, _, St, St).
ck_members_assigned([N|Ns], A, B, St0, St) :- ck_expr(assign('=', member(A, N), member(B, N)), St0, St1), ck_members_assigned(Ns, A, B, St1, St).
%% a store into a union's member, a call that consumes one, a pointer read out of a union whose memory was freed
ck_un_form(E, _, _, _, _) :- nb_getval('$ck_un_busy', B), B == E, !, fail.
ck_un_form(assign('=', L, _), _, store, K, M) :- ck_un_place(L, K, M).
ck_un_form(call(id(F), As), _, freed, K, M) :- atom(F), nth1(I, As, A0), ck_strip_casts(A0, A), ck_un_place(A, K, M), ck_consumes_arg(id(F), I, A), !.
ck_un_form(member(E, F), St, read, K, N) :- ck_un_place(member(E, F), K, _), ck_state(St, K, un(freed, _)), catch(ccl_type_of(member(E, F), T), _, fail), T \== unknown, ck_is_pointer_type(T), ck_name(member(E, F), N).
%% the union that a place is in, by its key, and the union's member
ck_un_place(E, K, M) :- nonvar(E), E = member(X, F), ( catch(ccl_type_of(X, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, base(_, [union(_, _)])), _, fail) -> atom(F), M = F, ck_path(X, P), ck_key_root(P, R), nb_getval('$ck_unions', Us), memberchk(R, Us), ck_is_local(R), atom_concat(P, '.$un', K) ; ck_un_place(X, K, M) ).
ck_un_mentions(assign(_, _, R), K) :- atom_concat(P, '.$un', K), ck_sub_term(X, R), nonvar(X), X = member(_, _), ck_path(X, P1), atom_concat(P, '.', Pre), sub_atom(P1, 0, _, _, Pre), !.
ck_un_after(freed, _, K, M, St0, St) :- ck_un_put(K, un(freed, M), St0, St).
ck_un_after(store, assign(_, L, R), K, M, St0, St) :- ( catch(ccl_type_of(L, T), _, fail), T \== unknown, ck_owner_in_type(T) -> ( ck_null(R) -> S = none ; S = un(live, M) ) ; ck_state(St0, K, S0) -> S = none, S0 = S0 ; S = none ), ck_un_put(K, S, St0, St).
ck_un_put(K, S, St0, St) :- ( ck_state(St0, K, _) -> ck_set(St0, K, S, St) ; ck_key_root(K, R), ck_declare_under(St0, R, K, S, St) ).
%% ... AND A PARAMETER'S POINTEE (1.6.214): `static void val_free(struct val *v) { if (v->k == 1) free(v->u.s); }' was `a borrow consumed: 'v''. What the union
%% held at the entry is not known; its member freed on every road is no whole object that the caller gets back, as a struct's own field is
%% the locals whose unions are followed: declared once, never static, no uses but a field's of the storage, an own member's value read through, given
%% to a function of the C library or compared, stored to and freed
ck_un_objects(F, B, Ps, Units) :-
    findall(N-s(T1), ( ck_sub_term(D, B), nonvar(D), D = declaration(_, Sto, _, Vs), \+ memberchk(Sto, [static, extern, typedef]), is_list(Vs), member(var(N, T, _), Vs), atom(N), once(catch(ck_union_owner(T, no), _, fail)), ck_al_once(B, N), \+ ck_param_pos(Ps, N, 1, _), catch(ccl_resolve_type(T, T1), _, fail) ), Cs0),
    findall(N-p(ET), ( member(param(T, N), Ps), atom(N), N \== anon, catch(ccl_resolve_type(T, ptr(_, ET)), _, fail), \+ ck_own_type(T), once(catch(ck_union_owner(ET, no), _, fail)), ck_al_once_param(B, N) ), Cs1), append(Cs0, Cs1, Cs), Cs \== [],
    ( nb_getval('$ck_lib_names', none) -> findall(L, ( ck_lib_item(Units, I), ck_proto_item(I, L) ), Ls0), sort(Ls0, Ls), nb_setval('$ck_lib_names', Ls) ; true ),   % the functions that a library header declares
    findall(N, ( member(N-K, Cs), ck_un(B, [N-K]) ), Ns), Ns \== [], ccl_nm_put('$ck_unions_of', F, Ns).
ck_union_owner(T, In) :- ccl_resolve_type(T, T1), ( T1 = base(_, [struct(_, _)]) -> In1 = In ; T1 = base(_, [union(_, _)]), In1 = yes ),
    ( In1 == yes, ck_owner_in_type(T1) -> true ; In1 == yes, ccl_members_of(T1, Ms0), member(member(MT0, _, _), Ms0), ck_owner_in_type(MT0) -> true ; ccl_members_of(T1, Ms), member(member(MT, _, _), Ms), ck_union_owner(MT, In1) -> true ).
ck_un(T, _) :- \+ compound(T), !.
ck_un(id(N), S) :- !, \+ memberchk(N-_, S).
ck_un(E, _) :- functor(E, F, 1), memberchk(F, [sizeof, sizeof_type, alignof_type, alignof_expr, typeof, int, str]), !.
ck_un(assign('=', L, R), S) :- ck_al_place(L, S, _, _, Is), !, L \= id(_), ck_al_list(Is, S), ck_un(R, S).
ck_un(call(F, As), S) :- !, ck_un(F, S), ck_un_args(As, F, 1, S).
ck_un(index(A, I), S) :- ck_al_place(A, S, _, _, Is), !, ck_al_list(Is, S), ck_un(I, S).
ck_un(deref(A), S) :- ck_al_place(A, S, _, _, Is), !, ck_al_list(Is, S).
ck_un(arrow(A, _), S) :- ck_al_place(A, S, _, _, Is), !, ck_al_list(Is, S).
ck_un(E, S) :- E =.. [F, A], memberchk(F, [not]), ck_al_place(A, S, _, _, Is), !, A \= id(_), ck_al_list(Is, S).
ck_un(bin(Op, A, B), S) :- memberchk(Op, ['==', '!=', '&&', '||']), !, ck_un_test(A, S), ck_un_test(B, S).
ck_un(if(_, C, T, E), S) :- !, ck_un_test(C, S), ck_un(T, S), ck_un(E, S).
ck_un(E, S) :- ck_al_place(E, S, T, H, Is), !, ( H == out -> true ; \+ ck_owner_in_type(T), \+ ck_union_owner(T, no) ), ck_al_list(Is, S).
ck_un(E, S) :- E =.. [_|As], ck_un_list(As, S).
ck_un_list([], _).
ck_un_list([A|As], S) :- ck_un(A, S), ck_un_list(As, S).
ck_un_test(E, S) :- ( compound(E), E \= id(_), ck_al_place(E, S, _, _, Is) -> ck_al_list(Is, S) ; ck_un(E, S) ).
ck_un_args([], _, _, _).
ck_un_args([A0|As], F, I, S) :- ck_strip_casts(A0, A),
    (   compound(A), A = member(_, _), ck_al_place(A, S, T, in, Is), ck_own_type(T) -> F = id(G), atom(G), ( ck_consumes_arg(F, I, A) -> true ; nb_getval('$ck_lib_names', Ls), memberchk(G, Ls) -> true ; ck_c_library_name(G) ), ck_al_list(Is, S)
    ;   ck_un(A0, S) ), I1 is I + 1, ck_un_args(As, F, I1, S).
%% A LITERAL'S ELEMENTS ARE MOVED INTO ITS CONTAINER (1.6.142): `[a, b]' over an instance whose elements own is a call of
%% its `_from' over a compound literal of the elements (library(ccl_syntax)'s ccl_lit_make/6), and the C text moves each
%% element into the container (library(ccllib/ccllib)'s ccllib_from_moves/1) -- so each element is handed as a value to
%% the call: a new value taken, an object of the program's moved, an own pointer consumed, and a value that owns read out
%% of a place that a borrow reaches refused, as `push(v, x)' takes x. The compound literal's slot was a plain one, which
%% refused `[row(1, 2)]' as `no owner behind'
ck_lit_from(F) :- atom(F), atom_concat(N, '_from', F), nb_current('$ccl_instances', Is), memberchk(trusted(N), Is), !.
ck_lit_args([], _, St, St).
ck_lit_args([compound_lit(arr(_, ET), init(Items))|As], Form, St0, St) :- !, ck_lit_elems(Items, ET, Form, St0, St1), ck_lit_args(As, Form, St1, St).
ck_lit_args([A|As], Form, St0, St) :- ck_expr(A, St0, St1), ck_lit_args(As, Form, St1, St).
ck_lit_elems([], _, _, St, St).
ck_lit_elems([item(_, V)|Is], ET, Form, St0, St) :- ck_lit_elem(V, ET, Form, St0, St1), ck_lit_elems(Is, ET, Form, St1, St).
ck_lit_elem(V, ET, Form, St0, St) :- ET \== unknown, ck_own_type(ET), !,
    ( ck_borrowed_owner(V, St0) -> ck_fail(owner_copied, 'an element of the literal', Form) ; true ),
    ck_into_own(none, V, init(V), St0, St, _).
ck_lit_elem(V, _, Form, St0, St) :- ck_handed_whole(V, 'an element of the literal', Form, St0, St).
%% a value handed whole to a slot whose drop owns it -- a literal's element, a member of an object whose type has a drop
%% (ck_init_slot/7): a value that owns, read out of a place that a borrow reaches, refused; an object of the program moved,
%% its own fields gone; a new value taken
ck_handed_whole(V, Name, Form, St0, St) :-
    ( ck_borrowed_owner(V, St0) -> ck_fail(owner_copied, Name, Form) ; true ),
    ck_dropped_assign(V, St0, Form),
    (   ck_strip_move(V, V1), ck_struct_path(V1, St0, K), ck_by_value(V1), ck_own_under(St0, K, Fs), Fs \== [] -> ( V = move(_) -> MF = V ; MF = Form ), ck_expr(V1, St0, St1), ck_move_out(St1, Fs, MF, St)
    ;   ck_expr(V, St0, St) ).
%% A LONGJMP AND WHERE IT LANDS (1.6.17; C17 7.13.1.1, 7.13.2.1): a call of `setjmp' (glibc's macro is `_setjmp') or
%% `sigsetjmp' (`__sigsetjmp') notes its buffer (ck_env_key/3) with the state there and the depth of its frames ('$ck_setjmps', reset at
%% each walk of a body). A jump point is a call of `longjmp', `_longjmp', `siglongjmp' or `__longjmp_chk', or of a
%% function that may longjmp ('$ck_lj_fns', ck_longjmp_fns/1), its buffer named in the caller's terms. A jump to a buffer
%% that the function set: the frames it leaves, deeper than the setjmp's, hold no owner still live, no new memory and no
%% defer -- a destructor, an object's drop, a `defer': the jump runs none --, and the frames it lands in hold each key in
%% the state that the setjmp saw, and given no value since (ck_sj_write/3), since the second return is walked from that
%% state; a key declared since holds no live owner, and a defer pushed since is refused. A jump to a buffer that it did not
%% set -- a caller's, a parameter's, any -- leaves every frame: none holds a live owner, new memory or a defer, and a
%% borrowed struct's own fields are whole, as at a return. A setjmp whose block has ended is no target for a frame that
%% held an owner. The path was a plain call's: a longjmp ended it and asked nothing, and a call that jumped went on --
%% `char *p = malloc(4); if (setjmp(e) == 0) { free(p); longjmp(e, 1); } free(p);' freed p twice, and memory live at a
%% jump that left its frame was never refused.
%% WHICH SETJMPS A JUMP MAY LAND IN, AND WHAT CHANGED SINCE EACH, ARE THE PATH'S (1.6.214; 7.13.2.1/2: the most recent invocation of
%% setjmp with the buffer): the key `$sj' of the function's first frame holds sj(Live, Written) -- a buffer and the number
%% of the last setjmp of it on the path, each such pair of the paths that join here, and each key that a path gave a value
%% since a setjmp --, so that two branches have each their own, a path that returns, breaks, continues or leaves by a goto takes its writes
%% with it, in C++ too, a loop's next pass and a backward goto's label bring what the last pass wrote, and a setjmp of
%% the buffer ends the earlier one. They were lists in the walk's order: `if (setjmp(e)) { ... } if (c) { free(p); p = malloc(8); } else
%% longjmp(e, 1);' was refused for the other branch's write, a second setjmp of the buffer for what the first saw, and a pointer
%% given new memory in a goto's cycle after the jump was taken. A buffer that one of the paths did not set is `out' beside its
%% number, a jump there leaving the function on that path
ck_setjmp_fn(F) :- memberchk(F, [setjmp, '_setjmp', sigsetjmp, '__sigsetjmp', '__builtin_setjmp']).
ck_longjmp_fn(F) :- memberchk(F, [longjmp, '_longjmp', siglongjmp, '__longjmp_chk', '__builtin_longjmp']).
ck_jump_call(_, _, dead, dead) :- !.
ck_jump_call(F, [E|_], St0, St) :- ck_setjmp_fn(F), ck_state(St0, '$sj', sj(L0, W0)), !, ck_env_key(E, St0, K), ( E = cast('$sj'(Site), _) -> true ; nb_getval('$ck_line', Site) ), N = s(Site, K), St0 = st(Frs), length(Frs, D),
    findall(E1, ( member(E1, L0), E1 = K1-N1, N1 \== N, ( K == any -> true ; K1 \== K ) ), L1), sort([K-N|L1], L), findall(M-V, ( member(M-V, W0), M \== N, memberchk(_-M, L) ), W),
    ck_set(St0, '$sj', sj(L, W), St), nb_getval('$ck_setjmps', Rs0), ( selectchk(sj(N, _, _), Rs0, Rs1) -> true ; Rs1 = Rs0 ), nb_setval('$ck_setjmps', [sj(N, D, St)|Rs1]).   % one that a later pass of its loop reaches again takes its place (1.6.19)
ck_jump_call(F, [E|_], St, St) :- ck_longjmp_fn(F), !, ck_env_key(E, St, K), ck_jump_point(K, F, St).
ck_jump_call(F, Args, St0, St) :- ( nb_current('$ck_lj_fns', Ls), memberchk(F-Ks, Ls) -> forall(member(K0, Ks), ( ck_lj_key_at(K0, Args, St0, K), ck_jump_point(K, F, St0) )) ; true ), ck_sj_sets(F, Args, St0, St).
%% a setjmp is told from another of its buffer by its line; two calls of a body over one buffer are given numbers, in a mark over the
%% argument, since a macro writes several on one line
ck_sj_tagged(B0, B) :- nb_current('$ck_sj_on', yes), findall(E, ( ck_sub_term(X, B0), nonvar(X), X = call(id(F), [E|_]), atom(F), ck_setjmp_fn(F) ), Es0), msort(Es0, Es), append(_, [E1, E2|_], Es), E1 == E2, !, ck_sj_tag(B0, 1, _, B).
ck_sj_tagged(B, B).
ck_sj_tag(T, N, N, T) :- \+ compound(T), !.
ck_sj_tag(call(id(F), [E|As]), N0, N, call(id(F), [cast('$sj'(N0), E)|As])) :- atom(F), ck_setjmp_fn(F), !, N is N0 + 1.
ck_sj_tag(T0, N0, N, T) :- T0 =.. [F|As0], ck_sj_tag_l(As0, N0, N, As), T =.. [F|As].
ck_sj_tag_l([], N, N, []).
ck_sj_tag_l([A0|As0], N0, N, [A|As]) :- ck_sj_tag(A0, N0, N1, A), ck_sj_tag_l(As0, N1, N, As).
%% A CALL OF A FUNCTION THAT SETS THE BUFFER ITSELF LEAVES IT AT A FRAME THAT HAS ENDED (1.6.214; 7.13.2.1/2: undefined where the function of the
%% setjmp has returned): `static void step(void) { if (setjmp(env)) ...; } ... step(); longjmp(env, 1);' was built, and the jump
%% went into step's dead frame. The buffer is `dead' after the call until the function sets it again, and a jump to it is refused
ck_sj_sets(F, Args, St0, St) :- nb_current('$ck_sj_fns', Ls), memberchk(F-Ks, Ls), ck_state(St0, '$sj', sj(L0, W)), !,
    findall(K-dead, ( member(K0, Ks), ck_lj_key_at(K0, Args, St0, K), K \== any ), Ds), append(Ds, L0, L1), sort(L1, L), ck_set(St0, '$sj', sj(L, W), St).
ck_sj_sets(_, _, St, St).
%% the live setjmps of two paths that join: both's, with `out' for a buffer that one alone set
ck_sj_merge(L1, L2, L) :- findall(K-out, ( member(K-_, L1), K \== async, \+ memberchk(K-_, L2) ; member(K-_, L2), K \== async, \+ memberchk(K-_, L1) ), Os), append(L1, L2, L3), append(Os, L3, L4), sort(L4, L).
%% THE BUFFER THAT AN ARGUMENT NAMES (1.6.214; ck_env_key/3): a place of the program's own storage by its path -- a name, a member, an element by a
%% constant --, g(Path) of a global's object and l(Depth, Path) of a block's, the scope's depth telling a buffer that hides
%% another of its name; a place through a pointer that the body gives one value, p(Root, Path); and any other, any. A member and an
%% element were any, held to every setjmp of the function, and a callee's jump to the global `env' was the caller's own `jmp_buf env'
ck_env_key(E0, St, away) :- ck_lj_root(E0, G, ptr), ck_frame_slot(G), ck_state(St, G, none), !.   % the frame that the slot holds is another function's
ck_env_key(E0, St, K) :- ck_lj_root(E0, G, ptr), ck_frame_slot(G), ck_state(St, G, slot('$sh'(P))), ck_sh_name(P, 1, X, N), !, ck_subst_ids(E0, [G-addr(id(X))], E1), ck_env_place(E1, E2),   % an outer frame whose name a block's own hides
    ( ck_buf_path(E2, _, T, val), ccl_locals(Ls), findall(I, ( nth0(I, Ls, F), memberchk(X-_, F) ), Is), nth0(N, Is, I1) -> length(Ls, Len), D is Len - I1, K = l(D, T) ; K = any ).
ck_env_key(E00, St, K) :- ck_frame_place(E00, St, E0), ck_strip_casts(E0, E1), ck_env_place(E1, E2), ( catch(ck_resolve(E2, St, E3), _, fail) -> true ; E3 = E2 ), ck_env_place(E3, E), ck_buf_key(E, K).
ck_buf_key(E, K) :- ck_buf_path(E, R, T, M), !,
    (   M == val, \+ ck_env_param(R) -> ( ck_local_type(R, _) -> nb_getval('$ccl_scope', Ls), ck_frame_index(Ls, R, 0, I), length(Ls, Len), D is Len - I, K = l(D, T) ; K = g(T) )
    ;   ck_local_type(R, _), nb_current('$ck_sj_ptrs', Ws), \+ memberchk(R, Ws) -> K = p(R, T)
    ;   K = any ).
ck_buf_key(_, any).
ck_env_param(R) :- ck_is_param(R), \+ ck_param_storage(R).   % `jmp_buf e', a parameter: the caller's buffer
ck_env_place(cast(_, X), Y) :- !, ck_env_place(X, Y).
ck_env_place(deref(X0), Y) :- !, ck_env_place(X0, X), ( X = addr(Z) -> Y = Z ; Y = deref(X) ).
ck_env_place(arrow(addr(X), F), member(Y, F)) :- !, ck_env_place(X, Y).
ck_env_place(arrow(X, F), arrow(Y, F)) :- !, ck_env_place(X, Y).
ck_env_place(member(X, F), member(Y, F)) :- !, ck_env_place(X, Y).
ck_env_place(index(addr(X), I), Y) :- I == int(0), !, ck_env_place(X, Y).
ck_env_place(index(X, I), index(Y, I)) :- !, ck_env_place(X, Y).
ck_env_place(E, E).
ck_buf_path(id(R), R, R, val) :- atom(R).
ck_buf_path(member(E, F), R, T, M) :- atom(F), ck_buf_path(E, R, T0, M), atomic_list_concat([T0, '.', F], T).
ck_buf_path(arrow(E, F), R, T, ptr) :- atom(F), ck_buf_path(E, R, T0, _), atomic_list_concat([T0, '->', F], T).
ck_buf_path(deref(E), R, T, ptr) :- ck_buf_path(E, R, T0, _), atom_concat('*', T0, T).
ck_buf_path(index(E, I), R, T, M) :- catch(ccl_const_eval(I, V), _, fail), integer(V), ck_buf_path(E, R, T0, M0), atomic_list_concat([T0, '[', V, ']'], T),
    ( catch(ccl_type_of(E, ET), _, fail), catch(ccl_resolve_type(ET, arr(_, _)), _, fail) -> M = M0 ; M = ptr ).
%% the names that a body gives a value other than at their one declaration, a parameter at all, or whose address it takes
ck_sj_note_ptrs(Body) :- findall(N, ck_ptr_write(Body, N, _), Ns0), msort(Ns0, Ns), findall(N, ( member(N, Ns), ck_is_param(N) ; append(_, [N, N1|_], Ns), N1 == N ), Ws0), sort(Ws0, Ws), nb_setval('$ck_sj_ptrs', Ws).
%% two names that may be one buffer: a pointer's place may be a global's, another pointer's, or -- through no parameter -- a local's
ck_env_alias(away, _) :- !, fail.
ck_env_alias(_, away) :- !, fail.
ck_env_alias(any, _) :- !.
ck_env_alias(_, any) :- !.
ck_env_alias(p(_, _), g(_)) :- !.
ck_env_alias(g(_), p(_, _)) :- !.
ck_env_alias(p(R1, T1), p(R2, T2)) :- !, T1 \== T2, \+ ( R1 == R2, ck_one_step(T1), ck_one_step(T2) ).   % but two members of the one object behind a pointer are two
ck_env_alias(p(R, _), l(_, _)) :- !, \+ ck_is_param(R).
ck_env_alias(l(_, _), p(R, _)) :- \+ ck_is_param(R).
ck_one_step(T) :- findall(B, ( sub_atom(T, B, _, _, '->') ; sub_atom(T, B, _, _, '*') ), [_]).
%% a callee's buffer in the caller's terms (ck_lj_term/5): a global's place, the place that its parameter's argument gives, or any
ck_lj_key_at(x(E, _, g), _, _, K) :- !, ( ck_buf_path(E, _, T, val) -> K = g(T) ; K = any ).
ck_lj_key_at(x(E, _, s), _, St, K) :- !, ck_env_key(E, St, K).
ck_lj_key_at(x(E, R, p(I)), Args, St, K) :- nth1(I, Args, A), !, ck_subst_ids(E, [R-A], E1), ck_env_key(E1, St, K).
ck_lj_key_at(_, _, _, any).
ck_jump_point(K, F, St) :- ( ck_state(St, '$sj', sj(L, W)) -> true ; L = [], W = [] ),
    findall(N, ( member(K1-N, L), K1 \== async, ( K1 == K -> true ; ck_env_alias(K, K1) ) ), Ns0), sort(Ns0, Ns),
    ( memberchk(dead, Ns) -> ck_env_words(K, EN), ck_fail(longjmp_into_returned, EN, longjmp) ; true ),
    ( K = l(_, _), ( memberchk(K-out, L) ; \+ memberchk(K-_, L) ) -> ck_env_words(K, EN1), ck_fail(longjmp_unset, EN1, longjmp) ; true ),   % the function's own buffer, which no setjmp of this path set
    nb_getval('$ck_setjmps', Rs), forall(( member(N, Ns), memberchk(sj(N, D, StS), Rs) ), ( nb_setval('$ck_sj_cur', N), ck_jump_to(F, D, StS, N-W, St) )),
    ( ( K == any ; memberchk(K-out, L) ; \+ ( member(K1-N1, L), K1 == K, N1 \== out ) ) -> ck_lj_note_out(K), ck_jump_out(F, St) ; true ).
ck_env_words(K, T) :- ( K = g(T0) ; K = l(_, T0) ; K = p(_, T0) ), !, T = T0.
ck_env_words(_, 'a buffer').
ck_sh_name('$sh'(P), N0, X, N) :- !, N1 is N0 + 1, ck_sh_name(P, N1, X, N).
ck_sh_name(X, N, X, N) :- atom(X).
%% a place through a frame's slot is the frame's own where the state holds one
ck_frame_place(E0, St, E) :- ck_lj_root(E0, G, ptr), ck_frame_slot(G), ck_state(St, G, slot(P)), atom(P), !, ck_subst_ids(E0, [G-addr(id(P))], E1), ck_env_place(E1, E).
ck_frame_place(E, _, E).
ck_jump_to(F, D, st(FrsS), NW, st(Frs)) :- length(Frs, N),
    (   N < D -> K is D - N, length(Closed, K), append(Closed, OuterS, FrsS),   % a setjmp whose block has ended, its function not (1.6.214: the outer frames' keys are asked too)
        ( member(fr(Os, _), Closed), member(V-S, Os), ( ck_owner_state(S) ; S == loose ) -> ck_fail(longjmp_into_ended, V, longjmp) ; true ),
        ( member(fr(_, Ds0), Closed), ck_runs_defer(Ds0) -> ck_fail(longjmp_over_defer, F, longjmp) ; true ), ck_jump_same(F, NW, Frs, OuterS)
    ;   K is N - D, length(Deeper, K), append(Deeper, Outer, Frs),
        ( member(fr(_, Ds), Deeper), ck_runs_defer(Ds) -> ck_fail(longjmp_over_defer, F, longjmp) ; true ),
        ck_leaks_frames(Deeper, longjmp), ck_jump_same(F, NW, Outer, FrsS) ).
ck_jump_same(_, _, [], []).
ck_jump_same(F, NW, [fr(Os, Ds)|T], [fr(OsS, DsS)|TS]) :- ( ck_run_defers(Ds, R), ck_run_defers(DsS, RS), R == RS -> true ; ck_fail(longjmp_over_defer, F, longjmp) ),
    forall(( member(V-S, Os), V \== '$sj' ), ( memberchk(V-SS, OsS), \+ ck_volatile_local(V) -> ( S == SS, \+ ck_written_since(V, NW) -> true ; ck_fail(changed_across_setjmp, V, longjmp) ) ; memberchk(V-_, OsS), ck_volatile_local(V) -> ck_sj_note_vol(V, S) ; ck_leaks([V-S], longjmp) )),
    ck_jump_same(F, NW, T, TS).
%% A VOLATILE LOCAL KEEPS ITS VALUE ACROSS THE JUMP (1.6.20; C17 7.13.2.1/3 names the objects that are not volatile), so
%% the rule of a key changed since the setjmp is not its. WHAT IT HOLDS AT THE JUMP IS WHAT THE SECOND RETURN FINDS IN IT
%% (1.6.126): `char *volatile buf = NULL; if (setjmp(env) != 0) { free(buf); return 1; } buf = malloc(10); work(1);
%% free(buf);', the cleanup idiom of a jump's handler, was `plain pointer not consumed: 'buf'' at the jump -- the second
%% return was walked from the state that the setjmp saw, where buf held nothing. Each jump notes the state of the
%% setjmp's volatile keys ('$ck_sj_vol', N-Key-State, of several jumps their join), and the body is walked again with
%% them ('$ck_sj_seed', ck_walk_iter/5) until they settle, as a back edge's state does. After the setjmp each such key holds the join
%% of the two returns' states, both kept beside it ('$ck_sj_vals'); where the setjmp's value is
%% tested -- `if (setjmp(e))', `!= 0', `== 0', `!' -- the road of the second return holds the jumps' states and the
%% first return's the setjmp's own (ck_refine/4); another use of the value joins the two on every road. A handler that
%% does not free what the jump left is the leak, at the handler's end, and one that frees what was freed before the jump
%% a use after free
ck_sj_note_vol(V, S) :- nb_current('$ck_sj_cur', N), nb_getval('$ck_sj_vol', L0),
    ( selectchk(N-V-S0, L0, L1) -> ck_merge_state(S0, S, S1) ; L1 = L0, S1 = S ), nb_setval('$ck_sj_vol', [N-V-S1|L1]).
ck_sj_seeds(N, Ps) :- ( nb_current('$ck_sj_seed', L) -> true ; L = [] ), findall(V-S, member(N-V-S, L), Ps).
%% the state after a setjmp's call: the jumps' states joined in, and each such key's two states kept for the value's test
ck_sj_after(F, St0, St) :- ck_setjmp_fn(F), nb_getval('$ck_setjmps', [sj(N, _, _)|_]), !, nb_setval('$ck_sj_last', N),
    ck_sj_seeds(N, Ps), ck_sj_join(Ps, St0, St, Vs), nb_getval('$ck_sj_vals', L0), ( selectchk(N-_, L0, L1) -> true ; L1 = L0 ), nb_setval('$ck_sj_vals', [N-Vs|L1]).
ck_sj_after(_, St, St).
ck_sj_join([], St, St, []).
ck_sj_join([V-S|Ps], St0, St, Vs) :- ( ck_state(St0, V, S0) -> ck_merge_state(S0, S, S1), ck_set(St0, V, S1, St1), Vs = [v(V, S0, S, S1)|Vs1] ; St1 = St0, Vs = Vs1 ), ck_sj_join(Ps, St1, St, Vs1).
%% one return's road at a test of the value: each such key that the path gave no value since holds that return's state
ck_sj_road(both, _, St, St) :- !.
ck_sj_road(R, N, St0, St) :- ( nb_current('$ck_sj_vals', L), memberchk(N-Vs, L) -> true ; Vs = [] ), ( ck_state(St0, '$sj', sj(_, W)) -> true ; W = [] ), ck_sj_road_(Vs, R, N-W, St0, St).
ck_sj_road_([], _, _, St, St).
ck_sj_road_([v(V, S0, S, S1)|Vs], R, NW, St0, St) :- ( ck_state(St0, V, Now), Now == S1, \+ ck_written_since(V, NW) -> ( R == first -> ck_set(St0, V, S0, St1) ; ck_set(St0, V, S, St1) ) ; St1 = St0 ), ck_sj_road_(Vs, R, NW, St1, St).
%% THE VALUE OF A SETJMP: its call, an assignment of it, and a local that it is the one write of (1.6.214; '$ck_sj_of'): `volatile int r = setjmp(env); if
%% (r != 0) { free(buf); return 0; }' and `if ((r = setjmp(env)) != 0)', which clang takes and glibc defines, joined the two
%% returns on both roads, `plain pointer not consumed' of what the volatile pointer held. A test of it tells the two apart by what it
%% says of zero, the first return's value: `r == 2' is a jump's road where it holds, and either's where it fails
ck_setjmp_value(E, N) :- ck_strip_casts(E, E1), ck_setjmp_value_(E1, N).
ck_setjmp_value_(call(id(F), _), N) :- atom(F), ck_setjmp_fn(F), !, nb_current('$ck_sj_last', N).
ck_setjmp_value_(assign('=', _, E), N) :- !, ck_setjmp_value(E, N).
ck_setjmp_value_(id(R), N) :- atom(R), nb_current('$ck_sj_of', L), memberchk(R-N, L).
ck_setjmp_test(E, N, T, F) :- ck_strip_casts(E, E1), ck_setjmp_test_(E1, N, T, F).
ck_setjmp_test_(not(E), N, T, F) :- !, ck_setjmp_test(E, N, F, T).
ck_setjmp_test_(bin(Op, A, B), N, T, F) :- memberchk(Op-Neg, ['=='-'!=', '!='-'==', '<'-'>=', '>='-'<', '>'-'<=', '<='-'>']), !, ck_setjmp_value(A, N), ck_strip_casts(B, B1), ( ck_null(B1) -> V = 0 ; catch(ccl_const_eval(B1, V), _, fail), integer(V) ),
    ck_sj_side(Op, V, T), ck_sj_side(Neg, V, F).
ck_setjmp_test_(E, N, second, first) :- ck_setjmp_value(E, N).
%% the returns that a comparison with V holds for: the first where it holds of zero, the second where it holds of some other number
ck_sj_side('==', V, R) :- !, ( V =:= 0 -> R = first ; R = second ).
ck_sj_side('!=', V, R) :- !, ( V =:= 0 -> R = second ; R = both ).
ck_sj_side(Op, V, R) :- C =.. [Op, 0, V], ( Op == '<=' -> C1 = (0 =< V) ; C1 = C ), ( call(C1) -> R = both ; R = second ).
ck_sj_note_result(N, I) :- atom(N), nonvar(I), nb_current('$ck_sj_on', yes), ck_setjmp_value(I, S), I \= id(_), nb_current('$ck_sj_ptrs', Ws), \+ memberchk(N, Ws), !, nb_getval('$ck_sj_of', L), nb_setval('$ck_sj_of', [N-S|L]).
ck_sj_note_result(_, _).
ck_zero(E) :- ck_strip_casts(E, E1), ( E1 == int(0) ; ck_null(E1) ), !.
ck_volatile_local(V) :- ck_frame_slot(V), !.   % no automatic object: it keeps its value (1.6.214)
ck_volatile_local(V) :- atom(V), ck_local_type(V, T), !, ck_volatile_type(T).   % a typedef's own qualifier too: `typedef char *volatile vptr;' (1.6.126)
%% ... AND A MEMBER OF A VOLATILE RECORD, OR A VOLATILE MEMBER OF ONE (1.6.214; C17 6.5.2.3/3: a member of a volatile object is volatile):
%% `volatile struct st s;', whose own field a jump's handler frees, was `a pointer that changed between a setjmp and a longjmp to it'
ck_volatile_local(V) :- atom(V), \+ sub_atom(V, _, _, _, '->'), atomic_list_concat([R|Fs], '.', V), Fs \== [], ck_local_type(R, T), ck_volatile_path(Fs, T).
ck_volatile_path(_, T) :- ck_volatile_type(T), !.
ck_volatile_path([F|Fs], T) :- catch(ccl_members_of(T, Ms), _, fail), memberchk(member(MT, F, _), Ms), ck_volatile_path(Fs, MT).
ck_volatile_type(T) :- ck_top_quals(T, Q), memberchk(volatile, Q), !.
ck_volatile_type(T) :- catch(ccl_resolve_type(T, R), _, fail), ck_top_quals(R, Q), memberchk(volatile, Q).
ck_top_quals(ptr(Q, _), Q) :- !.
ck_top_quals(base(Q, _), Q).
%% A KEY GIVEN A VALUE SINCE A SETJMP (1.6.17; C17 7.13.2.1/3: its value after the jump is not known): a local's path that
%% an assignment or a step gives a value while a setjmp is live on the path, once its walk is done, noted with each such setjmp in the
%% path's `$sj' key (1.6.214); a write through a pointer is no local's value. A jump refuses
%% such a key whatever its state, as `changed_across_setjmp': `free(p); p = malloc(4);' between the setjmp and the jump
%% gave p the state that the setjmp saw, and a pointer stepped in a loop the same
ck_sj_write(E, St0, St) :- St0 = st(_), ck_sj_written(E, L), ck_sj_local_path(L, K), ck_state(St0, '$sj', sj(Ls, W0)), findall(N-K, ( member(K1-N, Ls), K1 \== async, N \== out, N \== dead ), Ns), Ns \== [], !,
    append(Ns, W0, W1), sort(W1, W), ck_set(St0, '$sj', sj(Ls, W), St).
ck_sj_write(_, St, St).
ck_sj_written(assign(_, L, _), L).
ck_sj_written(E, L) :- compound(E), E =.. [F, L], memberchk(F, [preinc, predec, postinc, postdec]).
ck_sj_local_path(L, K) :- ck_path(L, K), \+ sub_atom(K, _, _, _, '->').
ck_written_since(V, N-W) :- member(N1-K, W), N1 == N,
    ( K == V -> true ; atom_concat(K, Rest, V), ( sub_atom(Rest, 0, _, _, '.') ; sub_atom(Rest, 0, _, _, '->') ) ), !.
%% the walk of an assignment or a step where the function's state has the key: the clauses below walk it, then its write is noted
%% ('$ck_sj_walking' holds the forms whose walks the clauses below do)
ck_sj_walking(E) :- nb_current('$ck_sj_walking', Ws), member(W, Ws), W == E, !.
ck_sj_walk(E, St0, St) :- ( nb_current('$ck_sj_walking', W0) -> true ; W0 = [] ), nb_setval('$ck_sj_walking', [E|W0]),
    (   catch(ck_expr(E, St0, St1), X, ( nb_setval('$ck_sj_walking', W0), throw(X) ))
    ->  nb_setval('$ck_sj_walking', W0), ( E = assign('=', id(N), R), atom(N) -> ck_sj_note_result(N, R), V = R ; V = none ), ck_sj_write(E, St1, St2), ck_sj_written(E, L), ck_res_write(L, V, St2, St)   % ... and an allocating call's result (1.6.214)
    ;   nb_setval('$ck_sj_walking', W0), fail ).
ck_jump_out(F, st(Frs)) :- ( member(fr(_, Ds), Frs), ck_runs_defer(Ds) -> ck_fail(longjmp_over_defer, F, longjmp) ; true ),
    ck_leaks_frames(Frs, longjmp), ( last(Frs, fr(Os, _)) -> ck_leave_end(Os), ck_complete_owners(Os, longjmp) ; true ).
%% ... A DEFER THAT RUNS NOTHING IS NONE TO A LONGJMP (1.6.26): the mark of a C++ local declared with an initializer,
%% '$jumpless'(block([])) (ck_initialized_local/2), is a goto's and a case label's alone; 1.6.25 counted it, and a longjmp
%% past `int r = setjmp(env);' was refused, `cwrap.cpp'
ck_runs_defer(Ds) :- member(D, Ds), D \== '$jumpless'(block([])), !.
ck_run_defers(Ds, Rs) :- exclude(==('$jumpless'(block([]))), Ds, Rs).
%% A FUNCTION THAT MAY LONGJMP IS CALLED BY ITS NAME ALONE (1.6.17): through a pointer, a signal or a library's callback its
%% jump would leave frames whose call of it no walk followed, so its name -- `longjmp''s too -- as a value is refused, in
%% a function's body and in a file-scope initializer (ck_lj_globals/2)
ck_jumping_fn_value(F) :- atom(F), ( ck_longjmp_fn(F) -> true ; nb_current('$ck_lj_fns', Ls), memberchk(F-_, Ls) ),
    catch(ccl_type_of(id(F), T), _, fail), T \== unknown, catch(ccl_resolve_type(T, fn(_, _, _)), _, fail).
%% A GLOBAL THAT A BLOCK'S FRAME IS LINKED IN AND TAKEN OUT OF (1.6.214; '$ck_frame_slots'): the TRY and CATCH macros over a stack of buffers --
%% `struct frame f_; f_.prev = top; top = &f_; if (setjmp(f_.env) == 0) { ... top = f_.prev; } else { top = f_.prev; ... }' -- store a
%% local's address where it outlives the function, `a borrow stored where it cannot be followed: 'f_'', and take it back on
%% each path before the block ends. The slot is a key of each function, `none' at its start, that holds slot(P) while P's
%% address is in it: the end of P's block, a return and a jump out of the function with the address still there are refused, and a
%% jump through the slot, `longjmp(top->env, 1)', is one to the frame that it holds, or leaves the function where it holds none. A SLOT IS
%% a static pointer to a record whose value the unit hands nowhere: each use of its name, of a local that saves it and of the
%% record's own links is a store of it, a test, a place behind it, or its save in a local's link or name (ck_fs_uses/4). A pointer
%% that is copied elsewhere, or that another unit can name, stays refused at the store
ck_frame_slots(Units) :- nb_setval('$ck_frame_slots', []),
    findall(G, ( ck_unit_item(Units, declaration(_, static, _, Vs)), is_list(Vs), member(var(G, T, _), Vs), atom(G), \+ ck_own_type(T), catch(ccl_resolve_type(T, ptr(_, PT)), _, fail), catch(ccl_resolve_type(PT, base(_, [struct(_, _)])), _, fail) ), Gs0), sort(Gs0, Gs),
    ( Gs == [] -> true ; findall(f(Ps, B), ( ck_unit_item(Units, function(_, _, _, _, Ps, _, B)), B \== none ), Fns), findall(G, ( member(G, Gs), once(( member(f(_, B1), Fns), ck_sub_term(X, B1), nonvar(X), X = assign('=', L, R), L == id(G), nonvar(R), R = addr(id(_)) )), ck_fs_eligible(G, Fns, Units) ), Ss), nb_setval('$ck_frame_slots', Ss) ).
ck_frame_slot(G) :- nb_current('$ck_frame_slots', Gs), Gs \== [], atom(G), memberchk(G, Gs), \+ ck_local_type(G, _).
ck_fs_eligible(G, Fns, Units) :- catch(ccl_gdeclared(G, T), _, fail), catch(ccl_resolve_type(T, ptr(_, PT)), _, fail), catch(ccl_members_of(PT, Ms), _, fail),
    findall(F, ( member(member(MT, F, _), Ms), atom(F), catch(ck_same_type(MT, T), _, fail) ), Ls),
    \+ ( ck_unit_item(Units, declaration(_, _, _, Vs)), is_list(Vs), member(var(_, _, I), Vs), ck_sub_term(X, I), X == id(G) ),
    forall(member(f(Ps, B), Fns), ( member(P, Ps), arg(2, P, N), N == G -> true ; ck_fs_saved(B, G, Sv), ck_fs_uses(B, fs(G, Ls, Sv, T, B), other) )).
%% the locals that save the slot's value
ck_fs_saved(B, G, Sv) :- findall(N, ( ck_sub_term(X, B), nonvar(X), X = var(N, _, I), atom(N), nonvar(I), ck_strip_casts(I, I1), I1 == id(G) ), Sv).
%% each use of the slot, of a saved copy and of a link stands where its value goes no further: C is `slot' (the right side of a store into the
%% slot), `cond' (a test), `base' (a place behind it), `save' (a local's link or name) or `other'
ck_fs_uses(T, _, _) :- \+ compound(T), !.
ck_fs_uses(id(N), fs(G, _, Sv, _, _), C) :- !, ( ( N == G ; memberchk(N, Sv) ) -> C \== other, C \== arg ; true ).
ck_fs_uses(assign('=', id(N), R), Fs, _) :- Fs = fs(G, _, Sv, _, _), ( N == G ; memberchk(N, Sv) ), !, ck_fs_uses(R, Fs, slot).
ck_fs_uses(assign('=', L, R), Fs, _) :- ck_fs_link(L, Fs, id(N)), Fs = fs(_, _, _, _, B), ck_sub_term(D, B), nonvar(D), D = var(N0, _, _), N0 == N, !, ck_fs_uses(R, Fs, save).
ck_fs_uses(var(N, T, I), Fs, _) :- !, Fs = fs(_, _, Sv, GT, _), ( memberchk(N, Sv) -> true ; I = init(Is), catch(ccl_resolve_type(GT, ptr(_, PT)), _, fail), ck_same_type(T, PT) -> forall(member(item(_, V), Is), ck_fs_uses(V, Fs, save)) ; ck_fs_uses(I, Fs, other) ).
ck_fs_uses(arrow(B, F), Fs, C) :- !, ( ck_fs_link(arrow(B, F), Fs, _) -> C \== other, C \== arg ; ck_fs_deep(arrow(B, F), Fs) -> memberchk(C, [arg, base, cond]) ; true ), ck_fs_uses(B, Fs, base).
ck_fs_uses(member(B, F), Fs, C) :- !, ( ck_fs_link(member(B, F), Fs, _) -> C \== other, C \== arg ; true ), ck_fs_uses(B, Fs, base).
ck_fs_uses(deref(B), Fs, _) :- !, ck_fs_uses(B, Fs, base).
ck_fs_uses(index(A, I), Fs, _) :- !, ck_fs_uses(A, Fs, base), ck_fs_uses(I, Fs, other).
ck_fs_uses(addr(X), Fs, C) :- !, ( ck_lj_root(X, R, ptr), Fs = fs(G, _, Sv, _, _), ( R == G ; memberchk(R, Sv) ) -> C == arg ; true ), ck_fs_uses(X, Fs, base).
ck_fs_uses(cast(_, X), Fs, C) :- !, ck_fs_uses(X, Fs, C).
ck_fs_uses(not(X), Fs, _) :- !, ck_fs_uses(X, Fs, cond).
ck_fs_uses(bin(Op, A, B), Fs, _) :- memberchk(Op, ['==', '!=', '&&', '||']), !, ck_fs_uses(A, Fs, cond), ck_fs_uses(B, Fs, cond).
ck_fs_uses(if(_, C, T, E), Fs, _) :- !, ck_fs_uses(C, Fs, cond), ck_fs_uses(T, Fs, other), ck_fs_uses(E, Fs, other).
ck_fs_uses(while(_, C, S), Fs, _) :- !, ck_fs_uses(C, Fs, cond), ck_fs_uses(S, Fs, other).
ck_fs_uses(cond(C, A, B), Fs, X) :- !, ck_fs_uses(C, Fs, cond), ck_fs_uses(A, Fs, X), ck_fs_uses(B, Fs, X).
ck_fs_uses(call(F, As), Fs, _) :- !, ck_fs_uses(F, Fs, other), forall(member(A, As), ck_fs_uses(A, Fs, arg)).
ck_fs_uses(T, Fs, _) :- T =.. [_|As], forall(member(A, As), ck_fs_uses(A, Fs, other)).
%% a link of the record: its member that points to another such record; and a member behind the slot whose value is an address into the frame
ck_fs_link(member(B, F), fs(_, Ls, _, _, _), B) :- memberchk(F, Ls).
ck_fs_link(arrow(B, F), fs(_, Ls, _, _, _), B) :- memberchk(F, Ls).
ck_fs_deep(E, fs(_, _, _, GT, _)) :- E = arrow(_, F), catch(ccl_resolve_type(GT, ptr(_, PT)), _, fail), catch(ccl_members_of(PT, Ms), _, fail), memberchk(member(MT, F, _), Ms), catch(ccl_resolve_type(MT, R), _, fail), ( R = arr(_, _) ; R = base(_, [struct(_, _)]) ), !.
%% THE FUNCTIONS THAT MAY LONGJMP (1.6.17), each with the buffers it may jump to in its own terms: a place of a global's object, x(E, R, g), a
%% place reached through a parameter, x(E, P, p(I)) (1.6.214: the parameter itself, `*e' of `jmp_buf *e', `t->env'), or any; a buffer of its own
%% is its own setjmp's, no caller's. A function of the units -- a
%% library's too, which reaches a program's function through a callback -- whose body calls longjmp, or calls a function
%% that may, the buffer carried through the call's arguments: a least fixpoint over the calls ('$ck_lj_fns'). A unit that
%% declares no longjmp has none. THE FUNCTIONS THAT SETJMP A BUFFER THAT OUTLIVES THEM are found the same way ('$ck_sj_fns', ck_sj_sets/4;
%% 1.6.214), but one that copies the buffer aside and back, which names it in a memory copy's call
ck_longjmp_fns(Units) :- nb_setval('$ck_lj_fns', []), nb_setval('$ck_sj_fns', []), nb_setval('$ck_sj_on', no), nb_setval('$ck_cbs', []), nb_setval('$ck_cbc', []), nb_setval('$ck_cb_given', []), nb_setval('$ck_lj_async', []), nb_setval('$ck_async_in', all), nb_setval('$ck_async_at', off),
    (   \+ nb_current('$ck_bsj', yes), \+ ( ( ck_longjmp_fn(J0) ; ck_setjmp_fn(J0) ), catch(ccl_type_of(id(J0), T0), _, fail), T0 \== unknown ) -> true
    ;   findall(f(F, Ps, B), ( ck_unit_item(Units, function(_, _, _, F, Ps, _, B)), atom(F), B \== none ), Fns0), findall(f(F, Ps, B, Cs), ( member(f(F, Ps, B), Fns0), findall(c(G, As, Hs), ( ck_scoped_call(B, [], G, As, Hs), atom(G) ), Cs) ), Fns1), ck_cb_calls(Fns1), Fns = Fns1,
        ( member(f(_, _, _, Cs1), Fns), member(c(J1, _, _), Cs1), ( ck_longjmp_fn(J1) ; ck_setjmp_fn(J1) ) -> nb_setval('$ck_sj_on', yes) ; true ),
        findall(F-K, ( member(f(F, Ps, B, Cs), Fns), member(c(J, [E|_], Hs), Cs), ck_longjmp_fn(J), ck_lj_term(E, Ps, Hs, K), ck_lj_keeps(B, Fns, K) ), P0),
        sort(P0, P1), ck_lj_close(Fns, P1, jump, 64, P), ck_lj_group(P, L), nb_setval('$ck_lj_fns', L), ck_lj_async(Units, Fns, L),
        findall(F-K, ( member(f(F, Ps, _, Cs), Fns), member(c(J, [E|_], Hs), Cs), ck_setjmp_fn(J), ck_lj_term(E, Ps, Hs, K), K \== any, \+ ck_lj_copied(Cs, K) ), S0),
        sort(S0, S1), ck_lj_close(Fns, S1, set, 64, S), ck_lj_group(S, SL), nb_setval('$ck_sj_fns', SL) ).
%% A FUNCTION HANDED TO A CALL THAT CALLS IT WHILE IT RUNS (1.6.214): qsort's and bsearch's comparison (C17 7.22.5), POSIX's lfind's,
%% lsearch's and twalk's, and a parameter of a function of the units that its body only calls, or hands on to such a place ('$ck_cbs', G-I). Its jump leaves
%% the call as a jump of the callee does, so the call is a jump point of the function's buffers, and so is the callee's call of
%% its parameter, whose frames it leaves ('$ck_cb_given', the functions that the units' calls give a parameter): `static int cmp(...) { if (x < 0)
%% longjmp(env, 1); ... } ... qsort(a, 4, sizeof a[0], cmp);' was refused, the function's name taken as a value. How a
%% function calls its parameter is kept, cb(G, I, Ps, As) with the arguments in its own terms ('$ck_cbc'), so that a buffer handed through it, `each(a, n,
%% into, &e)' over `f(a[i], d)', is the caller's `e' at the call that hands `into', and no other function's call of `each' is held to it
ck_lib_cb(F, I) :- member(F-I, [qsort-4, bsearch-5, lfind-5, lsearch-5, twalk-2]).
ck_cb_calls(Fns0) :- findall(G-I, ( member(f(G, Ps, B, _), Fns0), nth1(I, Ps, P), arg(1, P, T), arg(2, P, N), atom(N), N \== anon, ck_fn_pointer(T), \+ ck_ptr_write(B, N, _), \+ ( ck_sub_term(D, B), nonvar(D), D = var(N1, _, _), N1 == N ) ), Cs0), ck_cb_fix(Cs0, Fns0, Cs1),
    findall(G-I, ck_lib_cb(G, I), LCs), append(LCs, Cs1, CBs), nb_setval('$ck_cbs', CBs), findall(F, member(f(F, _, _, _), Fns0), Names), ck_cb_given_fix(Fns0, CBs, Names, [], Gv), nb_setval('$ck_cb_given', Gv),
    findall(cb(G, I, Ps, As), ( member(G-I, Cs1), member(f(G, Ps, _, Cs), Fns0), nth1(I, Ps, P), arg(2, P, N), member(c(N, As, _), Cs) ), Ds0), findall(cb(G, I, [], []), ck_lib_cb(G, I), Ds1), append(Ds0, Ds1, Ds2), ck_cbc_fix(4, Fns0, Cs1, Ds2, Ds), nb_setval('$ck_cbc', Ds).
%% a parameter handed on is called as the callee calls its own, the callee's parameters in the caller's terms
ck_cbc_fix(0, _, _, Ds, Ds) :- !.
ck_cbc_fix(N, Fns, Cs1, Ds0, Ds) :- findall(cb(G, I, Ps, As), ( member(G-I, Cs1), member(f(G, Ps, _, Cs), Fns), nth1(I, Ps, P), arg(2, P, Nm), member(c(H, As1, _), Cs), nth1(J, As1, A), A == id(Nm), member(cb(H, J, PsH, AsH), Ds0), ck_params_map(PsH, As1, Map), ck_subst_ids(AsH, Map, As) ), New),
    append(Ds0, New, Ds1), sort(Ds1, Ds2), sort(Ds0, Ds3), ( Ds2 == Ds3 -> Ds = Ds0 ; N1 is N - 1, ck_cbc_fix(N1, Fns, Cs1, Ds2, Ds) ).
ck_params_map([P|Ps], [A|As], [N-A|Map]) :- !, arg(2, P, N), ck_params_map(Ps, As, Map).
ck_params_map(_, _, []).
%% the buffers that the function F0, handed at a place of the call G(As), jumps to, in the terms of G
ck_cb_key(G, As, L, K1) :- member(cb(G, I, PsG, AsC), L), ccl_nth(I, As, A), ck_fn_named(A, F0), nb_getval('$ck_lj_now', Ls), ( memberchk(F0-Ks, Ls) -> true ; ck_cb_param(F0, F1), memberchk(F1-Ks, Ls) ), member(K0, Ks), ck_lj_caller_key(K0, AsC, PsG, [], K1).
%% ... or that the walked function's own parameter holds, handed on
ck_cb_param(P, F1) :- nb_current('$ck_cb_walk', yes), nb_getval('$ck_fn', Fn), nb_getval('$ck_params', Ps), nth1(J, Ps, P), nb_getval('$ck_cb_given', Gv), member(g(Fn, J, F1), Gv).
ck_fn_pointer(T) :- catch(ccl_resolve_type(T, R), _, fail), ( R = fn(_, _, _) -> true ; R = ptr(_, F), catch(ccl_resolve_type(F, fn(_, _, _)), _, fail) ), !.
%% the parameters left where each use is a call of it or an argument at such a place
ck_cb_fix(Cs0, Fns, Cs) :- findall(G-I, ( member(G-I, Cs0), member(f(G, Ps, B, Calls), Fns), nth1(I, Ps, P), arg(2, P, N), findall(x, ( ck_sub_term(X, B), X == id(N) ), All), length(All, NA),
        findall(x, ( ck_sub_term(X, B), nonvar(X), X = call(C, _), ck_callee_of(C, N) ), Cl), length(Cl, NC),
        findall(x, ( member(c(H, As, _), Calls), nth1(J, As, A), A == id(N), ( ck_lib_cb(H, J) -> true ; memberchk(H-J, Cs0) ) ), Hd), length(Hd, NH), NA =:= NC + NH ), Cs1),
    ( Cs1 == Cs0 -> Cs = Cs0 ; ck_cb_fix(Cs1, Fns, Cs) ).
%% g(G, I, F0): some call of G hands it F0 there
ck_cb_given_fix(Fns, CBs, Names, G0, G) :- findall(g(H, J, F0), ( member(f(F, Ps, _, Cs), Fns), member(c(H, As, _), Cs), nth1(J, As, A), memberchk(H-J, CBs), ck_cb_fn(A, F, Ps, G0, F0), memberchk(F0, Names) ), G1), append(G0, G1, G2), sort(G2, G3),
    ( G3 == G0 -> G = G0 ; ck_cb_given_fix(Fns, CBs, Names, G3, G) ).
ck_cb_fn(A, F, Ps, Gv, F0) :- ck_fn_named(A, N), ( nth1(I, Ps, P), arg(2, P, N) -> member(g(F, I, F0), Gv) ; F0 = N ).
%% the arguments with such a function's name taken out, for the walk of a value (ck_jumping_fn_value/1)
ck_cb_args(F, As0, As) :- nb_current('$ck_cbs', CBs), CBs \== [], ck_cb_args_(As0, F, 1, CBs, As), !.
ck_cb_args(_, As, As).
ck_cb_args_([], _, _, _, []).
ck_cb_args_([A0|As0], F, I, CBs, [A|As]) :- ( ck_cb_place(F, I, CBs), ck_fn_named(A0, F0), ck_jumping_fn_value(F0) -> A = int(0) ; A = A0 ), I1 is I + 1, ck_cb_args_(As0, F, I1, CBs, As).
ck_cb_place(F, I, CBs) :- ( memberchk(F-I, CBs) -> true ; ck_signal_fn(F, I) ).
%% ... the jump points of a call: what a function handed to it jumps to, and, where the callee is such a parameter of the function, what each
%% function given to it does
ck_cb_points(F, Args, St) :- nb_current('$ck_cbs', CBs), CBs \== [], nb_current('$ck_lj_fns', Ls), Ls \== [], !,
    nb_getval('$ck_cbc', Ds), nb_setval('$ck_lj_now', Ls), nb_setval('$ck_cb_walk', yes), findall(K0, ck_cb_key(F, Args, Ds, K0), Ks0), nb_setval('$ck_cb_walk', no), sort(Ks0, Ks), forall(member(K1, Ks), ( ck_lj_key_at(K1, Args, St, K), ck_jump_point(K, F, St) )),
    nb_getval('$ck_fn', Fn), forall(( nb_getval('$ck_params', Ps), nth1(J, Ps, F), nb_getval('$ck_cb_given', Gv), member(g(Fn, J, F1), Gv), memberchk(F1-Ks1, Ls), member(K3, Ks1) ), ( ck_lj_key_at(K3, Args, St, K2), ck_jump_point(K2, F1, St) )).
ck_cb_points(_, _, _).
%% A SIGNAL'S HANDLER THAT JUMPS (1.6.214; POSIX's siglongjmp): `signal(SIGINT, on)' and `sa.sa_handler = on' over a function that may
%% jump -- POSIX's own idiom -- were refused as the function's name taken as a value. From that call on its path the program may
%% jump at any statement, in the functions that it calls too: `$sj' holds async-h(Handler, Signal) of each handler that the path registered,
%% until the signal is given another disposition, and a function starts with those of its calls' paths ('$ck_async_in', by a walk of the functions
%% before the units' own, ck_async_entries/1), one that another unit may call, or that is a value, with each of the unit's. Each statement there is a
%% jump point of the handler's buffers, so what a jump there would leave live, or finds changed, is refused at it. A jump in the middle
%% of a statement, between a call that gives memory and the store of it, no rule sees
ck_signal_fn(signal, 2).
ck_signal_fn('__sysv_signal', 2).
ck_signal_fn(bsd_signal, 2).
ck_signal_fn(sigset, 2).
ck_signal_slot(member(_, F)) :- F == sa_handler.
ck_signal_slot(arrow(_, F)) :- F == sa_handler.
ck_lj_async(_, Fns, L) :- findall(F0, ( member(f(_, _, B, Cs), Fns), ( member(c(G, As, _), Cs), ck_signal_fn(G, I), ccl_nth(I, As, A) ; ck_signal_store(B, A) ), ck_fn_named(A, F0), memberchk(F0-_, L) ), Hs0), sort(Hs0, Hs), nb_setval('$ck_lj_async', Hs), nb_setval('$ck_async_in', all), nb_setval('$ck_async_at', off).
ck_signal_store(B, A) :- ck_sub_term(X, B), nonvar(X), X = assign('=', S, A), nonvar(S), ck_signal_slot(S).
%% the entries: each function's walk notes what its calls of the units' functions find registered, until no set grows
ck_async_entries(Units) :- nb_getval('$ck_lj_async', Hs), ( Hs == [] -> true ; findall(F-B, ( ck_unit_item(Units, function(_, _, _, F, _, _, B)), atom(F), B \== none, \+ ck_library_fn(F) ), Fs),
    findall(F, ( ck_unit_item(Units, function(_, Sto, _, F, _, _, B)), B \== none, F \== main, ( Sto \== static -> true ; ck_fn_valued(Fs, F) ) ), Open0), sort(Open0, Open),
    nb_setval('$ck_async_in', in(Open, [])), ck_async_rounds(6, Units), nb_setval('$ck_async_at', off) ).
ck_fn_valued(Fs, F) :- member(_-B, Fs), findall(x, ( ck_sub_term(X, B), X == id(F) ), All), All \== [], findall(x, ( ck_sub_term(X, B), nonvar(X), X = call(C, _), C == id(F) ), Cs), length(All, N), length(Cs, M), N =\= M, !.
ck_async_rounds(0, _) :- !, nb_setval('$ck_async_in', all).
ck_async_rounds(N, Units) :- nb_getval('$ck_async_in', in(Open, E0)), nb_setval('$ck_async_at', E0),
    forall(( ck_unit_item(Units, function(Ln, _, Ret, F, Ps, _, B)), atom(F), B \== none, \+ ck_library_fn(F), \+ ck_trusted_fn(F) ), ( ck_ctext_by_name(F), \+ \+ catch(ck_function(Ln, Ret, F, Ps, B), _, true) -> true ; true )),
    nb_getval('$ck_async_at', E1), sort(E1, E2), ( E2 == E0 -> true ; nb_setval('$ck_async_in', in(Open, E2)), N1 is N - 1, ck_async_rounds(N1, Units) ).
ck_async_start(F, L) :- nb_getval('$ck_lj_async', Hs), ( Hs == [] -> L = [] ; nb_getval('$ck_async_in', In), ( In = in(Open, E), \+ memberchk(F, Open) -> findall(async-H, member(F-H, E), L0) ; F == main -> L0 = [] ; findall(async-h(H, any), member(H, Hs), L0) ), sort(L0, L) ).
ck_async_note(F, L) :- ( nb_current('$ck_async_at', E), E \== off -> findall(F-H, member(async-H, L), New), append(New, E, E1), sort(E1, E2), nb_setval('$ck_async_at', E2) ; true ).
%% the calls that register a handler, and what a function of the units is called with
ck_async_arm(F, Args, St0, St) :- nb_current('$ck_lj_async', Hs), Hs \== [], ck_state(St0, '$sj', sj(L0, W)), !,
    (   ck_signal_fn(F, I), ccl_nth(I, Args, A), Args = [Sg|_] -> ck_signal_no(Sg, S), findall(E, ( member(E, L0), \+ ( E = async-h(_, S1), S \== any, S1 == S ) ), L1), ( ck_fn_named(A, H), memberchk(H, Hs) -> L2 = [async-h(H, S)|L1] ; L2 = L1 )
    ;   F == sigaction, Args = [Sg|_] -> ck_signal_no(Sg, S), findall(async-h(H, S), member(H, Hs), New), append(New, L0, L2)
    ;   ck_async_note(F, L0), L2 = L0 ),
    sort(L2, L), ( L == L0 -> St = St0 ; ck_set(St0, '$sj', sj(L, W), St) ).
ck_async_arm(_, _, St, St).
ck_signal_no(E, S) :- ( catch(ccl_const_eval(E, V), _, fail), integer(V) -> S = V ; S = any ).
ck_async_points(St) :- nb_current('$ck_lj_async', Hs), Hs \== [], St = st(_), ck_state(St, '$sj', sj(L, _)), findall(H, member(async-h(H, _), L), As0), sort(As0, As), As \== [], !, nb_getval('$ck_lj_fns', Ls),
    forall(( member(H, As), memberchk(H-Ks, Ls), member(K0, Ks) ), ( ck_lj_key_at(K0, [], St, K), ck_jump_point(K, H, St) )).
ck_async_points(_).
%% each call by name of a term, with the names that a declaration hides where it stands
ck_scoped_call(T, _, _, _, _) :- \+ compound(T), !, fail.
ck_scoped_call([X|Xs], Hs, G, As, Hs1) :- !, ( ck_scoped_call(X, Hs, G, As, Hs1) ; ck_all_decl_names(X, Ns), append(Ns, Hs, Hs2), ck_scoped_call(Xs, Hs2, G, As, Hs1) ).
ck_scoped_call(call(id(G), As), Hs, G, As, Hs).
ck_scoped_call(T, Hs, G, As, Hs1) :- T =.. [_|Xs], ck_scoped_call(Xs, Hs, G, As, Hs1).
ck_all_decl_names(declaration(_, Sto, _, Vs), Ns) :- is_list(Vs), !, findall(N, ( member(var(N, _, _), Vs), Sto \== extern ), Ns).
ck_all_decl_names(decl(_, Vs), Ns) :- is_list(Vs), !, findall(N, member(var(N, _, _), Vs), Ns).
ck_all_decl_names(_, []).
ck_lj_copied(Cs, x(E, _, _)) :- member(c(G, As, _), Cs), memberchk(G, [memcpy, memmove, '__builtin_memcpy', '__builtin_memmove']), ck_sub_term(X, As), X == E, !.
%% a buffer's expression in the function's own terms: no caller's where it is a place of the function's own object
ck_lj_term(E0, Ps, Hs, K) :- ck_strip_casts(E0, E1), ck_env_place(E1, E), ( ck_lj_root(E, R, M) -> true ; R = none ),
    (   R == none -> K = any
    ;   memberchk(R, Hs) -> M == ptr, K = any                                  % its own buffer; through a pointer of its own, any
    ;   nth1(I, Ps, P), arg(2, P, R) -> ( ck_lj_deep(E, 4) -> K = x(E, R, p(I)) ; K = any )
    ;   M == ptr -> ( ck_frame_slot(R) -> K = x(E, R, s) ; K = any )
    ;   K = x(E, R, g) ).
ck_lj_root(id(R), R, val) :- atom(R).
ck_lj_root(member(E, _), R, M) :- ck_lj_root(E, R, M).
ck_lj_root(arrow(E, _), R, ptr) :- ck_lj_root(E, R, _).
ck_lj_root(deref(E), R, ptr) :- ck_lj_root(E, R, _).
ck_lj_root(index(E, int(_)), R, M) :- ck_lj_root(E, R, M).
ck_lj_deep(id(_), _) :- !.
ck_lj_deep(E, N) :- N > 0, arg(1, E, X), N1 is N - 1, ck_lj_deep(X, N1).
ck_lj_close(_, P, _, 0, P) :- !.
ck_lj_close(Fns, P0, Kd, N, P) :- ck_lj_group(P0, L0), nb_setval('$ck_lj_now', L0), nb_getval('$ck_cbc', Ds),
    findall(F-K, ( member(f(F, Ps, B, Cs), Fns), member(c(G, Args, Hs), Cs), ( memberchk(G-KsG, L0), member(KG, KsG) ; ck_cb_key(G, Args, Ds, KG) ), ck_lj_caller_key(KG, Args, Ps, Hs, K), ( Kd == jump -> ck_lj_keeps(B, Fns, K) ; K \== any, \+ ck_lj_copied(Cs, K) ) ), New),
    append(P0, New, P1), sort(P1, P2), ( P2 == P0 -> P = P0 ; N1 is N - 1, ck_lj_close(Fns, P2, Kd, N1, P) ).
ck_lj_caller_key(x(E, R, g), _, _, _, x(E, R, g)) :- !.
ck_lj_caller_key(x(E, R, s), _, _, _, x(E, R, s)) :- !.
ck_lj_caller_key(x(E, R, p(I)), Args, Ps, Hs, K) :- nth1(I, Args, A), !, ck_subst_ids(E, [R-A], E1), ck_lj_term(E1, Ps, Hs, K).
ck_lj_caller_key(_, _, _, _, any).
%% A FUNCTION THAT SETS A GLOBAL BUFFER ITSELF CATCHES ITS OWN JUMPS TO IT: a statement of its body's block holds a setjmp
%% of the buffer in its head -- an `if''s, a `switch''s or a `while''s condition, an expression statement, a declaration's
%% initializers --, and no call of `longjmp' or of a function with a body comes before the setjmp, in the statements
%% before it or in its head; every jump to the buffer while the function runs lands in its own setjmp, and its callers
%% are no jump points for it
ck_lj_keeps(B, Fns, K) :- \+ ( K = x(E, R, M), ( M == g -> true ; \+ ck_ptr_write(B, R, _) ), ck_lj_catches(B, Fns, E) ).   % ... and a buffer behind a parameter that keeps its value (1.6.214)
ck_lj_catches(block(Is), Fns, E) :- append(Pre, [S|_], Is), ck_sj_head(S, H), ck_sub_term(call(id(SJ), [X0|_]), H), ck_setjmp_fn(SJ), ck_strip_casts(X0, X), X == E, !,
    \+ ck_lj_candidate_call(H, Fns), \+ ( member(T, Pre), ck_lj_candidate_call(T, Fns) ).
%% ... AND WHAT THE WALK OF A FUNCTION SAYS OF ITS JUMPS (1.6.214): a function that setjmps a buffer and may jump to it is walked before the
%% units' walk, with the functions' lists so far, and a buffer that each of its jumps finds set by the function itself on the path
%% ('$ck_lj_out', the buffers of the jumps that leave it) is no caller's jump: `for (...) { if (setjmp(env) == 0) { ... longjmp(env, 1); } }'
%% in a function took each caller for a jump point, and refused the function's name in a table. One that the walk refuses keeps its list
ck_lj_refine(Units) :- nb_getval('$ck_lj_fns', L0), ( L0 == [] -> true ; nb_current('$ck_sj_fns', _), ck_lj_refine_(2, Units, L0) ), nb_setval('$ck_lj_out', off), nb_getval('$ck_lj_fns', L), ck_lj_globals(Units, L).
ck_lj_refine_(0, _, _) :- !.
ck_lj_refine_(N, Units, L0) :-
    findall(F-Ks, ( member(F-Ks0, L0), ( once(ck_unit_item(Units, function(Ln, _, Ret, F, Ps, _, B))), B \== none, \+ ck_library_fn(F), ck_sub_term(X, B), nonvar(X), X = call(id(SJ), _), atom(SJ), ck_setjmp_fn(SJ) -> ck_lj_walked(Ln, Ret, F, Ps, B, Ks0, Ks) ; Ks = Ks0 ), Ks \== [] ), L),
    ( L == L0 -> true ; nb_setval('$ck_lj_fns', L), N1 is N - 1, ck_lj_refine_(N1, Units, L) ).
ck_lj_walked(Ln, Ret, F, Ps, B, Ks0, Ks) :- ck_ctext_by_name(F), nb_setval('$ck_lj_out', []), nb_getval('$ccl_scope', Sc), length(Sc, D), ( \+ \+ catch(ck_function(Ln, Ret, F, Ps, B), _, fail) -> nb_getval('$ck_lj_out', Os) ; Os = [any] ), ck_scope_back(D),
    ( memberchk(any, Os) -> Ks = Ks0 ; findall(K, ( member(K, Ks0), ( K = x(_, _, s) -> memberchk(away, Os) ; K = x(E, _, _) -> ck_buf_path_of(E, T), memberchk(T, Os) ; fail ) ), Ks) ).
ck_buf_path_of(E, T) :- ( ck_buf_path(E, _, T, _) -> true ; T = any ).
ck_lj_note_out(K) :- ( nb_current('$ck_lj_out', Os), is_list(Os) -> ( K == away -> T = away ; ck_env_words(K, T), K \== any -> true ; T = any ), nb_setval('$ck_lj_out', [T|Os]) ; true ).
ck_sj_head(if(_, C, _, _), C).
ck_sj_head(switch(_, C, _), C).
ck_sj_head(while(_, C, _), C).
ck_sj_head(expr(_, E), E).
ck_sj_head(declaration(_, _, _, Vs), Vs).
ck_lj_candidate_call(T, Fns) :- ck_sub_term(call(id(G), _), T), atom(G), ( ck_longjmp_fn(G) ; memberchk(f(G, _, _, _), Fns) ), !.
ck_lj_group([], []).
ck_lj_group([F-K|T], [F-[K|Ks]|G]) :- ck_lj_same(F, T, Ks, Rest), ck_lj_group(Rest, G).
ck_lj_same(F, [F1-K|T], [K|Ks], Rest) :- F1 == F, !, ck_lj_same(F, T, Ks, Rest).
ck_lj_same(_, T, [], T).
ck_lj_globals(Units, L) :-
    forall(( ck_unit_item(Units, declaration(GL, _, _, Vs)), member(var(_, _, I), Vs), I \== none, ck_sub_term(id(F), I), atom(F), ( ck_longjmp_fn(F) ; memberchk(F-_, L) ) ),
           ( nb_setval('$ck_fn', file), nb_setval('$ck_line', GL), ck_fail(longjmp_fn_value, F, id(F)) )).
%% A PLAIN SLOT THROUGH A REFERENCE (0.217): `s.p = &x' over a reference parameter s lands outside -- `borrow_stored' for a
%% local's address; what else such a slot is given stays unchecked, as before
ck_ref_slot(L, R, Form, St0, St) :- ( ck_kind(R, St0, borrow(P)), ck_state(St0, P, anchor) -> ck_where(L, St0, W), ck_expr(R, St0, St1), ck_anchor_stored(W, P, Form, St1, St) ; ck_expr(R, St0, St) ).
%% A LIBRARY VALUE ASSIGNED TO A MEMBER OR AN ELEMENT (0.217): `s.sv = str', a trivial assignment of a view or of a pair
%% of pointers -- the place holds what the value carries, as a library member's store does (ck_lib_store_into/6)
ck_into_lib_slot(L, R, Form, St0, St) :- ck_expr(R, St0, St1),
    (   ck_lib_handed([R], none, St1, P) -> ck_lib_store_into(L, P, replace, Form, St1, St)
    ;   ck_where(L, St1, local(E1)) -> ck_unhold(E1, St1, St)
    ;   St = St1 ).
ck_vptr_slot(member(_, '$vptr')).
ck_vptr_slot(arrow(_, '$vptr')).
ck_unary_shape(neg(E), E). ck_unary_shape(not(E), E). ck_unary_shape(bitnot(E), E). ck_unary_shape(pos(E), E).
ck_unary_shape(deref(E), E). ck_unary_shape(cast(_, E), E). ck_unary_shape(postinc(E), E). ck_unary_shape(postdec(E), E).
ck_unary_shape(preinc(E), E). ck_unary_shape(predec(E), E).
ck_unary_shape(real_part(E), E). ck_unary_shape(imag_part(E), E).   % a complex's components (0.100)
%% A LIBRARY CLASS'S VALUE MAY BE MOVED: what it holds is libc++'s own discipline, as its pointers are
%% (ck_carries_) and its functions' bodies are (0.45) -- `auto r = std::move(q)' over a unique_ptr is the
%% ordinary way to use one, and the check has no owner behind it to move and needs none.
ck_moves_library(E) :- ccl_lang(cpp), catch(ccl_type_of(E, T), _, fail), T \== unknown, ccl_unref(T, T1),
    catch(ccl_resolve_type(T1, base(_, [struct(N, _)])), _, fail), ck_library_class(N), !.
%% AN OBJECT WHOSE TYPE HAS A DROP MOVES WHOLE (1.6.142): `array<string, 3> d = a;' moves a, whose strings stand in an
%% array member that no own field of the check names; the reader's walk of the moves follows a, and its drop owns what
%% the value holds (ck_no_owner_behind/4)
ck_moves_library(E) :- catch(ccl_type_of(E, T), _, fail), T \== unknown, \+ ck_is_pointer_type(T), ck_type_drop(T, _), !.
%% ... AND A CLOSURE (1.6.196; [expr.xvalue], [expr.prim.lambda.closure]/1): `auto g = std::move(f);' over a lambda f was `move of a
%% non-owner: 'f'' -- a closure is an object of a class that the program does not write, and what the move names is what a copy of
%% it names, its captures; one that holds an object with a destructor stays refused, its bytes copied would be destroyed twice
ck_moves_library(E) :- ccl_lang(cpp), catch(ccl_type_of(E, T), _, fail), T \== unknown, ccl_unref(T, T1), catch(ccl_resolve_type(T1, base(_, [struct(N, _)])), _, fail), catch('$cpp_pf_closure'(N, _, _), _, fail), \+ catch(cpp_dtor(N, _), _, fail), !.
%% ... AND A RECORD OF THE PROGRAM THAT OWNS NOTHING (1.6.294; [expr.xvalue], [class.copy.ctor]/14): `f(std::move(p))' of a parameter by value and `return std::move(p);' of a member, over `struct P { int a = 0; };',
%% were `move of a non-owner: 'p'' in every version; its move is its copy. One that a destructor ends is made by its constructor, and never comes here
ck_moves_library(E) :- ccl_lang(cpp), catch(ccl_type_of(E, T), _, fail), T \== unknown, ccl_unref(T, T1), catch(ccl_resolve_type(T1, R), _, fail), R = base(_, [S]), ( S = struct(N, _) ; S = union(N, _) ), \+ catch(cpp_dtor(N, _), _, fail), !.
%% the parameters of a function type, or of a pointer to one
ck_fn_params(T, Ps) :- ccl_resolve_type(T, T1), ( T1 = fn(_, Ps, _) -> true ; T1 = ptr(_, FT), ccl_resolve_type(FT, fn(_, Ps, _)) ).
ck_exprs([], St, St).
ck_exprs([A|As], St0, St) :- ( is_list(A) -> ck_exprs(A, St0, St1) ; ck_expr(A, St0, St1) ), ck_exprs(As, St1, St).
%% an assignment target: its base is used, not consumed
ck_lval_use(id(_), St, St) :- !.
ck_lval_use(member(E, _), St0, St) :- !, ck_base_read(E, St0, St).   % a member written: its base read, not what it held (0.217)
ck_lval_use(index(A, I), St0, St) :- !, ck_base_read(A, St0, St1), ck_expr(I, St1, St).
ck_lval_use(E, St0, St) :- ( nb_getval('$ck_fl2_held', yes) ; nb_current('$ck_holders', [_|_]) ), E = deref(A), !, ck_expr(A, St0, St).   % ... nor what a member of new memory held (1.6.214)
ck_lval_use(E, St0, St) :- ck_expr(E, St0, St).

%% arguments: first the callee's ties -- an argument for a parameter tied to
%% an earlier one lies within that argument -- then each in turn: the i-th is
%% consumed when the callee consumes it -- freed by free and fclose, moved by
%% an own parameter, the callee named or a function type (a pointer's) -- else
%% used; a borrow is not the callee's to take; a tied owner goes only to a
%% parameter tied itself
ck_args(Args, Callee, St0, St) :- nb_setval('$ck_lv_args', Args), ck_arg_ties(Args, Callee, St0), ck_args_alias(Args, Callee, St0), ck_hs_alias(Args, Callee, St0), ck_args_(Args, Callee, 1, St0, St1b), ck_gv_called(Args, Callee, 1, St1b, St1a), ck_fresh_made(Args, Callee, St1a, St1), nb_setval('$ck_lv_args', Args), ck_replaced_args(Args, Callee, 1, St1, St2), ck_static_replaced(Callee, St2, St), ck_mh_args(Args, Callee, St0).
%% A CALL THAT MAY REPLACE A STRUCT'S OWN FIELDS ENDS THE CALLER'S BORROWS OF THEM (0.265; CCLLIB.md's phase 0.8, in C):
%% a struct handed by a plain pointer -- its address, or a pointer that borrows it -- to a parameter whose pointee is not
%% const may have its own fields freed and replaced by the callee ('$ck_borrowed', ck_complete_owners/2), so after the
%% call, all its arguments read, what the caller borrowed of them dangles, as after a move: `int *p = v.data; grow(&v);
%% *p' read the buffer that grow's realloc freed, and `push(v, 1)' over a vector<int> likewise, and both were accepted.
%% A const pointee, a variadic argument, a constructor's and a drop's `this' end none (the drop ends the fields
%% themselves); a callee with no prototype may replace them. IN C++ TOO (0.272; CCLLIB.md's phase 0.10): a member
%% function that is not const takes its object by a plain `this', and a function its lvalue reference parameter by a
%% plain pointer, so `int *p = v.data; v.grow(); *p' is refused as C's `grow(&v)' is, and a const member function and a
%% reference to const keep the borrows, as a constructor's and a destructor's `this' do
ck_replaced_args([], _, _, St, St).
ck_replaced_args([A|As], Callee, I, St0, St) :- ck_hs_frozen_arg(A, Callee, I, St0), ck_ties_arg(A, Callee, I, St0), ck_replaced_arg(A, Callee, I, St0, St1h), ck_hs_replaced(A, Callee, I, St1h, St1a), ck_weak_arg(A, Callee, I, St1a, St1), I1 is I + 1, ck_replaced_args(As, Callee, I1, St1, St).
ck_replaced_arg(A0, Callee, I, St0, St) :- ck_by_address(A0, Callee, I, A), ck_replaced_base(A, St0, K), ck_may_replace(Callee, I),
    ck_own_under(St0, K, Fs0), Fs0 \== [], !, ck_init_arg(Callee, I, K, Fs0, St0), ck_lv_split(Callee, I, K, St0, Fs0, Fs, Ns1), ( Fs == [] -> St = St0 ; ck_dangle_all(St0, Fs, St1), ck_note_replaced(Fs), subtract(Fs, Ns1, Fs1), ck_null_filled(Fs1, St1, St2a), ck_unset_filled(Callee, I, Fs1, St2a, St2), ( ck_tg_exact(A, St0, K) -> ck_set_all(St2, Ns1, null, St3) ; St3 = St2 ), ck_ties_kept(Fs, St3, St) ).   % C++: `drop(c.v)' is `drop(&c.v)'
ck_replaced_arg(A0, Callee, I, St0, St) :- ck_by_address(A0, Callee, I, A), ck_handed_slots(A, St0, Fs1), ck_may_replace(Callee, I), !, ck_lv_slots(Callee, I, Fs1, Fs), ck_dangle_all(St0, Fs, St), ck_note_replaced(Fs).   % a local's own slots (1.6.214)
ck_replaced_arg(A0, Callee, I, St0, St) :- ck_by_address(A0, Callee, I, A), nonvar(A), ck_handed_static(A, Callee, I, St0, Fs), ck_may_replace(Callee, I), !, ck_dangle_all(St0, Fs, St), ck_note_replaced(Fs).
ck_replaced_arg(A0, Callee, I, St0, St) :- ck_far_replaced(A0, Callee, I, St0, St).
%% ... an initializer's argument holds nothing yet, and a field that the callee reads first holds a value (1.6.214, ck_lv_tries/6, ck_lv_needs/5)
ck_init_arg(Callee, I, K, Fs, St) :- ck_lv_known(Callee), Callee = id(F), !,
    (   ccl_nm_get('$ck_null_inits', F, ZIs), member(I-_, ZIs) -> ( member(I-S, ZIs), member(Y, Fs), ck_lv_key(K, S, Y), ck_state(St, Y, X), ( memberchk(X, [live, partial]) -> Kd = owner_overwritten ; X == unset -> Kd = owner_unset ; X == moved, Kd = use_after_move ) -> ck_fail(Kd, Y, call(F)) ; true )   % ... or null alone
    ;   ck_init_param(Callee, I) -> ( member(Y, Fs), ck_state(St, Y, S), memberchk(S, [live, partial]) -> ck_fail(owner_overwritten, Y, call(F)) ; true )
    ;   ccl_nm_get('$ck_leaves', F, Ls), memberchk(lv(I, _, _, Nd), Ls), member(S, Nd), member(Y, Fs), ck_lv_key(K, S, Y), ck_state(St, Y, unset) -> ck_fail(owner_unset, Y, call(F))
    ;   true ).
ck_init_arg(_, _, _, _, _).
ck_lv_unread(Callee, I, K, Y) :- ck_lv_known(Callee), Callee = id(F), ccl_nm_get('$ck_leaves', F, Ls), memberchk(lv(I, _, _, Nd), Ls), \+ ( member(S, Nd), ck_lv_key(K, S, Y) ).
ck_handed_base(A, St, K) :- findall(K0, ( ck_arg_base(A, K0) ; ck_replaced_base(A, St, K0) ; ck_tg_named(A, P), ck_tg_of(P, St, Rs), member(R, Rs), ( R = v(K0) ; R = s(K0) ) ), Ks0), sort(Ks0, Ks), member(K, Ks), atom(K).
ck_init_param(Callee, I) :- ck_lv_known(Callee), Callee = id(F), ccl_nm_get('$ck_inits', F, is(Is, _)), memberchk(I, Is).
ck_unset_filled(Callee, I, Fs, St0, St) :- ( ck_init_param(Callee, I) -> ck_set_all(St0, Fs, live, St) ; ck_lv_known(Callee), Callee = id(F), ccl_nm_get('$ck_leaves', F, _) -> findall(Y, ( member(Y, Fs), ck_state(St0, Y, unset) ), Ys), ck_set_all(St0, Ys, live, St) ; St = St0 ).
%% ... of which the callee's body leaves some as they are and some null (1.6.214, ck_leaves/1): Fs those that it may replace, Ns those of them that it leaves
%% null. No other argument may name the struct, or a part of it
ck_lv_split(Callee, I, K, St, Fs0, Fs, Ns) :- ck_lv_known(Callee), Callee = id(F), ccl_nm_get('$ck_leaves', F, Ls), memberchk(lv(I, Ss, Ns0, _), Ls),
    nb_getval('$ck_lv_args', As), \+ ( nth1(J, As, B0), J \== I, ck_by_address(B0, Callee, J, B), ck_replaced_base(B, St, KB), ck_lv_overlap(K, KB) ), !,
    findall(Y, ( member(Y, Fs0), \+ ( member(S, Ss), ck_lv_key(K, S, Y) ) ), Fs), findall(Y, ( member(Y, Fs), member(S, Ns0), ck_lv_key(K, S, Y) ), Ns).
ck_lv_split(_, _, _, _, Fs, Fs, []).
%% ... the slots of a local array's elements (ck_handed_slots/3) that no element of what it is handed changes (1.6.214)
ck_lv_slots(Callee, I, Fs0, Fs) :- ( ck_lv_known(Callee), Callee = id(F), ccl_nm_get('$ck_leaves', F, Ls), memberchk(lv(I, Ss, _, _), Ls) -> findall(Y, ( member(Y, Fs0), \+ ( member(S, Ss), atom_concat('->', N, S), atom_concat('[].', N, S1), atom_concat(_, S1, Y) ) ), Fs) ; Fs = Fs0 ).
ck_lv_key(K, S, Y) :- atom_concat('->', N, S), ( atomic_list_concat([K, '->', N], Y0) ; atomic_list_concat([K, '.', N], Y0) ), Y0 == Y, !.
ck_lv_overlap(K, KB) :- ( K == KB -> true ; ( A = K, B = KB ; A = KB, B = K ), member(S, ['.', '->']), atom_concat(A, S, P), sub_atom(B, 0, _, _, P) ), !.
%% A BORROW HANDED TO A CALL THAT MAY REPLACE ITS OWNER (0.293; the finding of a program over 0.284): where an argument
%% hands a struct to a call that may replace its own fields (the rule above), another argument that borrows one of
%% those fields -- a pointer into the buffer, or a C++ reference to an element of it -- dangles in the callee as soon as
%% it replaces the field: `grow(&v, &v.data[0])' over `void grow(buf *b, int *out)' reallocs b->data and then writes
%% through out into the freed block, and `int *p = &v.data[1]; grow(&v, p)' reads it, and both were taken; over a
%% vector, `grow(&t, &t.nodes[0].a)' grew t.nodes in the callee. Such an argument is refused by name, whatever the
%% constness of its own parameter, a variadic one too, before the call's other rules; an element handed by its value
%% (`push_back(v, v[0])' over C's `vector<int>') borrows nothing and stays
ck_args_alias(Args, Callee, St) :-
    findall(I-Fs, ( nth1(I, Args, A0), ck_by_address(A0, Callee, I, A), ( ck_replaced_base(A, St, K), ck_own_under(St, K, Fs0), Fs0 \== [] -> ck_lv_split(Callee, I, K, St, Fs0, Fs, _) ; ck_handed_slots(A, St, Fs1) -> ck_lv_slots(Callee, I, Fs1, Fs) ; nonvar(A), ck_handed_static(A, Callee, I, St, Fs) ), ck_may_replace(Callee, I) ), Rs),
    ( Rs == [] -> true ; ck_args_alias_(Args, 1, Rs, Args, Callee, St) ),
    ( nth1(I, Args, A0), ck_far_handed(A0, Pre), ck_may_replace(Callee, I), nth1(J, Args, B0), J \== I, \+ ck_read_first_param(Callee, J), ck_pointer_arg(B0), ck_far_keys(B0, St, Ks), member(T, Ks), atom_concat(Pre, _, T) -> ( Callee = id(F) -> true ; F = Callee ), ck_fail(borrow_into_call, T, call(F)) ; true ).
ck_args_alias_([], _, _, _, _, _).
ck_args_alias_([A0|As], I, Rs, Args, Callee, St) :-
    (   member(J-Fs, Rs), J \== I, \+ ck_read_first_param(Callee, I), ck_by_address(A0, Callee, I, A), ck_alias_source(A, St, P), memberchk(P, Fs)
    ->  ( Callee = id(F) -> ck_fail(borrow_into_call, P, call(F)) ; ck_fail(borrow_into_call, P, call(Callee)) )
    ;   true ),
    I1 is I + 1, ck_args_alias_(As, I1, Rs, Args, Callee, St).
%% A PARAMETER THAT ITS FUNCTION READS BEFORE IT REPLACES A FIELD (1.6.138; the owner's decision of 2026-12-14): a
%% macro file's C text marks it `read_first' (library(ccl_syntax)'s ccl_specs/10, in a C text alone), and its borrow is
%% taken -- `append(s, c_str(s) + 2)' over <string.pl>, whose change copies a source in the string first; the program's
%% own code has no such mark
ck_read_first_param(Callee, I) :- ck_callee_params(Callee, Ps), ccl_nth(I, Ps, param(PT, _)), ck_this_marker(PT, read_first), !.
%% what such an argument borrows: a pointer's borrow; and A VIEW'S SOURCE (0.295), the view handed by its value or by
%% its address -- `append(s, v)' over a string_view v of s, which a function of the string takes by its address
ck_alias_source(A, St, P) :- ck_view_arg(A, E), !, ck_borrows_from(E, St, P).
ck_alias_source(A, St, P) :- ck_pointer_arg(A), ck_borrows_from(A, St, P).
ck_view_arg(addr(E), E) :- ck_view_expr(E), !.
ck_view_arg(E, E) :- ck_view_expr(E).
ck_view_expr(E) :- catch(ccl_type_of(E, T), _, fail), T \== unknown, ck_view_type(T).
%% A NULL OWN FIELD THAT SUCH A CALL MAY FILL IS LIVE AFTER IT (0.267): the callee returns the field live or null
%% (ck_complete_owners/2), so the caller holds an owner it must free or drop -- `buf v = {0, NULL}; grow(&v); return 0;'
%% was taken, and grow's `realloc(NULL, n)' leaked, as `vector<int> v; push(v, 1);' would without autodrop
ck_null_filled([], St, St).
ck_null_filled([F|Fs], St0, St) :- ( ck_state(St0, F, null) -> ck_set(St0, F, live, St1) ; St1 = St0 ), ck_null_filled(Fs, St1, St).
%% the keys whose borrows a call made dangle, so a use says why (ck_fail_dangling/2); a later dangle of a key by a move or
%% a free takes its note away
ck_note_replaced(Fs) :- ( nb_current('$ck_replaced', Rs0) -> true ; Rs0 = [] ), append(Fs, Rs0, Rs), nb_setval('$ck_replaced', Rs).
ck_unnote_replaced(P) :- ( nb_current('$ck_replaced', Rs0), memberchk(P, Rs0) -> ck_delete_all(Rs0, P, Rs), nb_setval('$ck_replaced', Rs) ; true ).
ck_delete_all([], _, []).
ck_delete_all([X|Xs], P, Ys) :- ( X == P -> Ys = Ys1 ; Ys = [X|Ys1] ), ck_delete_all(Xs, P, Ys1).
ck_fail_dangling(K, P) :- ( nb_current('$ck_replaced', Rs), memberchk(P, Rs) -> Kind = borrow_after_call ; Kind = borrow_after_move ), ck_fail(Kind, K, borrowed_from(P)).
%% AN OWN FIELD OF A CONST OBJECT IS NO MODIFIABLE LVALUE (C17 6.5.16/2; 0.265, in C): its assignment is refused, in
%% clang's words -- `cannot assign to variable 'b' with const-qualified type 'const buf *'' -- so a call whose pointee is
%% const may not replace what the caller borrowed, and keeps those borrows (ck_may_replace/2). Through `->' the object is
%% const where the pointee is, through `.' where its own type is or its object is. cicilang took `free(b->data); b->data =
%% malloc(4)' over a `const buf *b', which clang refuses. IN C++ TOO (0.272; [dcl.type.cv]/4, [class.this]/1): a const
%% member function's `this' points to a const object -- clang's words there, `cannot assign to non-static data member
%% within const member function 'bad'' -- and a reference to const is spelled as one, 'const Buf &'
ck_const_owner_slot(L) :- ck_mutable_slot(L), !.
ck_const_owner_slot(L) :- ck_const_place(L), ck_path_root(L, N), atom(N), catch(ccl_type_of(id(N), T), _, fail), !,
    nb_getval('$ck_fn', F), nb_getval('$ck_line', Ln),
    (   N == this, ccl_lang(cpp), catch(cpp_dbg_fn(F, member(_, M)), _, fail) -> What = const_method(M)
    ;   catch(ck_const_text(N, T, Text), _, fail) -> What = const_type(Text)
    ;   What = const_type('?') ),
    throw(error(ownership(assign_to_const, N, What), where(F, line(Ln)))).
ck_const_owner_slot(_).
ck_mutable_slot(L) :- ccl_lang(cpp), ck_path_root(L, R), R == this, catch(cpp_this_path(L, [], Path), _, fail),   % C++: A `mutable' OWN MEMBER IS WRITTEN IN A CONST MEMBER FUNCTION ([dcl.stc]/9; 1.6.129): the reader's mark, as a plain member's (cpp_member_kept/3, 1.6.51) -- it was refused, `cannot assign to non-static data member within const member function'
    catch(ccl_type_of(id(this), ptr(_, base(_, [TS]))), _, fail), ( TS = typedef(C) ; TS = struct(C, _) ), atom(C), catch(cpp_member_kept(C, Path, K), _, fail), K == mutable.
%% the object's type as clang writes it: a C++ reference's -- the pointer that the check sees it as (ck_ref_as_ptr/2) --
%% is its referent's and `&'
%% ... with a typedef's own type behind it, `'cbuf *' (aka 'const struct buf *')' (1.6.214, ir_type_aka/2): the lowering's words of the
%% same store have it, and the two were two errors of one line
ck_const_text(N, ptr(_, T), Text) :- ck_is_ref(N), !, ir_type_aka(ref([], T), Text).
ck_const_text(_, T, Text) :- ir_type_aka(T, Text).
ck_const_place(arrow(E, _)) :- !, catch(ccl_type_of(E, T), _, fail), catch(ccl_resolve_type(T, ptr(_, P)), _, fail), ck_const_type(P).
ck_const_place(member(id(R), F)) :- ck_is_ref(R), !, ck_const_place(arrow(id(R), F)).   % C++: r.f with r a reference is the referent's field, r->f (ck_path/2)
ck_const_place(member(E, _)) :- ( catch(ccl_type_of(E, T), _, fail), ck_const_type(T) -> true ; ck_const_place(E) ).
ck_const_type(T) :- ( T = base(Q, _), memberchk(const, Q) -> true ; catch(ccl_resolve_type(T, base(Q1, _)), _, fail), memberchk(const, Q1) ).
%% a type in C's spelling, as clang names one in a message: `const buf *', `const struct S'
%% THE SPELLING IS ITS BASE AND ITS DECLARATOR, READ FROM THE TYPE OUTWARD (1.6.1), as clang's type printer writes it:
%% `int **', `int *const', `int[3]', `int *[2]', `int (*)[2]', `void (*)(void)', `int (*)(int, ...)' -- a declarator that
%% opens with `[' takes no space after the base, any other one a space. Through 1.6.0 `int **' was `int * *', and an array
%% or a function was its term in the message
ck_c_type_text(T, Text) :- ck_c_decl_text(T, '', B, D),
    ( D == '' -> Text = B ; sub_atom(D, 0, 1, _, '[') -> atom_concat(B, D, Text) ; atomic_list_concat([B, ' ', D], Text) ).
ck_c_decl_text(ptr(Q, T), D, B, D) :- ccl_lang(c), is_list(Q), memberchk('_Atomic', Q), !, ck_c_type_text(ptr([], T), P), findall(W, ( member(W, [const, volatile]), memberchk(W, Q) ), Ws), append(Ws, [''], Ws1), atomic_list_concat(Ws1, ' ', Q1), atomic_list_concat([Q1, '_Atomic(', P, ')'], B).   % `_Atomic(char *)' (1.6.214)
ck_c_decl_text(T0, D0, B, D) :- ck_c_ptr_glyph(T0, Q, T, G), !, ck_c_ptr_quals(Q, G, P),   % a pointer's `*', Apple's block pointer's `^' (1.6.14)
    ( D0 == '' -> D1 = P ; P \== G, \+ sub_atom(D0, 0, 1, _, '[') -> atomic_list_concat([P, ' ', D0], D1) ; atom_concat(P, D0, D1) ),   % `const char *const[2]', as clang spells it
    ck_c_decl_text(T, D1, B, D).
ck_c_decl_text(ref(_, T), D0, B, D) :- !, atom_concat('&', D0, D1), ck_c_decl_text(T, D1, B, D).   % C++'s `int &', `int *&' (1.6.14)
ck_c_decl_text(rref(_, T), D0, B, D) :- !, atom_concat('&&', D0, D1), ck_c_decl_text(T, D1, B, D).
ck_c_decl_text(memptr(C, Q, T), D0, B, D) :- !, ( atom(C), catch(ck_cpp_class_text(C, CN), _, fail) -> true ; term_to_atom(C, CN) ), ck_c_ptr_quals(Q, '*', P), ( ( D0 == '' ; P == '*' ; sub_atom(D0, 0, 1, _, '[') ) -> atom_concat(P, D0, D01) ; atomic_list_concat([P, ' ', D0], D01) ),
    ( ( T = fn(_, _, _) ; T = arr(_, _) ) -> atomic_list_concat(['(', CN, '::', D01, ')'], D1) ; atomic_list_concat([CN, '::', D01], D1) ), ck_c_decl_text(T, D1, B, D).   % `int S::*', its own qualifiers after the glyph, `int (S::*const)(int)' (1.6.219)
ck_c_decl_text(arr(N, T), D0, B, D) :- !, ck_c_bound_text(N, K),
    ( ck_c_ptr_decl(D0) -> atomic_list_concat(['(', D0, ')[', K, ']'], D1) ; atomic_list_concat([D0, '[', K, ']'], D1) ),
    ck_c_decl_text(T, D1, B, D).
ck_c_decl_text(fn(R, Ps, V), D0, B, D) :- !, ck_c_params_text(Ps, V, PT), ck_c_conv_text(R, CX), ck_c_fn_quals(V, CQ), atom_concat(CX, CQ, NX),   % C++'s `void (*)() noexcept' (1.6.66)
    ( ck_c_ptr_decl(D0) -> atomic_list_concat(['(', D0, ')(', PT, ')', NX], D1) ; atomic_list_concat([D0, '(', PT, ')', NX], D1) ),
    ck_c_decl_text(R, D1, B, D).
ck_c_decl_text(base(Q, S), D, B, D) :- ck_c_spec_text(S, B0), ( memberchk('_Atomic', Q) -> atomic_list_concat(['_Atomic(', B0, ')'], B1a) ; B1a = B0 ), ( ck_c_as_text(Q, AT) -> atomic_list_concat([AT, ' ', B1a], B1) ; B1 = B1a ), ( memberchk(volatile, Q) -> atom_concat('volatile ', B1, B2) ; B2 = B1 ), ( memberchk(const, Q) -> atom_concat('const ', B2, B) ; B = B2 ).   % `_Atomic(int)', as clang spells it (1.6.14)
%% ... a pointer's qualifiers after its glyph, in clang's order, `int *const volatile restrict' (1.6.24: `volatile' and
%% `restrict' were left out, `'int' vs 'int'' for clang's `'int' vs 'volatile int''), and a base's, `const volatile int'
ck_c_ptr_quals(Q, G, P) :- findall(W, ( member(W, [const, volatile, restrict]), memberchk(W, Q) ), Ws0), ( ck_c_as_text(Q, AT) -> append(Ws0, [AT], Ws) ; Ws = Ws0 ), atomic_list_concat(Ws, ' ', WT), atom_concat(G, WT, P).
%% ... a function type's calling convention after its parameters, as clang's type printer has it (1.6.214)
ck_c_conv_text(R, T) :- compound(R), arg(1, R, Q), is_list(Q), findall(X, ( member(gattr(G), Q), nonvar(G), ( G = cc(K) ; G == ncsr, K = no_caller_saved_registers ), atomic_list_concat([' __attribute__((', K, '))'], X) ), Xs), Xs \== [], !, atomic_list_concat(Xs, T).
ck_c_conv_text(_, '').
ck_c_as_text(Q, T) :- is_list(Q), member(gattr(as(N)), Q), !, atomic_list_concat(['__attribute__((address_space(', N, ')))'], T).   % clang's address_space (1.6.196, ccl_as_take/2)
ck_c_bound_text(int(K), K) :- !.
ck_c_bound_text(vla(V), K) :- !, ( nb_current('$ir_vla_src', L), memberchk(V-B, L) -> ck_c_bound_text(B, K) ; K = '' ).
ck_c_bound_text(E, K) :- ck_c_expr_text(E, 0, K), !.
ck_c_bound_text(_, '').
%% ... A VARIABLE LENGTH ARRAY'S BOUND AS IT IS WRITTEN (1.6.214; clang's type printer), `int[n]', `int (*)[n + 1]', from the expression that
%% the lowering keeps beside the register that holds its value ('$ir_vla_src', ir_vla_values/2); a form that is not written here gives `[]',
%% as every one did
ck_c_expr_text(id(N), _, N) :- atom(N), \+ sub_atom(N, 0, 1, _, '$').
ck_c_expr_text(int(K), _, K) :- integer(K).
ck_c_expr_text(call(F, As), _, T) :- ck_c_expr_text(F, 20, FT), findall(AT, ( member(A, As), ck_c_expr_text(A, 0, AT) ), Ts), length(As, N), length(Ts, N), atomic_list_concat(Ts, ', ', AT1), atomic_list_concat([FT, '(', AT1, ')'], T).
ck_c_expr_text(index(A, I), _, T) :- ck_c_expr_text(A, 20, AT), ck_c_expr_text(I, 0, IT), atomic_list_concat([AT, '[', IT, ']'], T).
ck_c_expr_text(arrow(A, M), _, T) :- atom(M), ck_c_expr_text(A, 20, AT), atomic_list_concat([AT, '->', M], T).
ck_c_expr_text(member(A, M), _, T) :- atom(M), ck_c_expr_text(A, 20, AT), atomic_list_concat([AT, '.', M], T).
ck_c_expr_text(E, _, T) :- member(E-Op, [postinc(A)-'++', postdec(A)-'--']), !, ck_c_expr_text(A, 20, AT), atom_concat(AT, Op, T).
ck_c_expr_text(E, P, T) :- member(E-Op, [preinc(A)-'++', predec(A)-'--', deref(A)-'*', neg(A)-'-']), !, ck_c_expr_text(A, 15, AT), ( P > 15 -> atomic_list_concat(['(', Op, AT, ')'], T) ; atom_concat(Op, AT, T) ).
ck_c_expr_text(bin(Op, A, B), P, T) :- member(P1-Ops, [13-['*', '/', '%'], 12-['+', '-'], 11-['<<', '>>']]), memberchk(Op, Ops), !, P2 is P1 + 1, ck_c_expr_text(A, P1, AT), ck_c_expr_text(B, P2, BT),
    ( P > P1 -> atomic_list_concat(['(', AT, ' ', Op, ' ', BT, ')'], T) ; atomic_list_concat([AT, ' ', Op, ' ', BT], T) ).
%% ... a pointer's declarator and its glyph: `*', and `^' of Apple's block pointer, `void (^)(void)' as clang spells it (1.6.14),
%% where its term was printed; an array or a function under one takes the parentheses, `int (*)[2]'
ck_c_ptr_glyph(ptr(Q, T), Q, T, '*').
ck_c_ptr_glyph(block(Q, T), Q, T, '^').
ck_c_ptr_decl(D) :- sub_atom(D, 0, 1, _, G), memberchk(G, ['*', '^', '&']).   % ... and C++'s reference, `int (&)(long)' (1.6.214): it was `int &(long)'
%% a function type's parameters: `void' where it has none and a prototype, nothing where it has none and no prototype
%% (`int (*)()'), `...' after the last where it is variadic
ck_c_params_text([], V, T) :- !, ( ck_c_noproto(V) -> T = '' ; ck_c_variadic(V) -> T = '...' ; ccl_lang(cpp) -> T = '' ; T = void ).   % C++'s `int ()', as clang++ spells it (1.6.24)
ck_c_params_text(Ps, V, T) :- findall(PT, ( member(P, Ps), ( P = param(X0, _) -> true ; P = param(X0, _, _) ), ck_c_param_type(X0, X), ck_c_type_text(X, PT) ), Ts),
    length(Ps, N), length(Ts, N), ( ck_c_variadic(V) -> append(Ts, ['...'], Ts1) ; Ts1 = Ts ), atomic_list_concat(Ts1, ', ', T).
%% ... a parameter as the function's type has it: an array a pointer to its element (1.6.214; C17 6.7.6.3/7), a typedef's qualifiers its element's
ck_c_param_type(arr(_, E), ptr([], E)) :- !.
ck_c_param_type(base(Q, [typedef(N)]), ptr([], E)) :- atom(N), catch(ccl_resolve_type(base(Q, [typedef(N)]), arr(_, E0)), _, fail), !, ( E0 = base(Q0, S), is_list(Q) -> union(Q, Q0, Q1), E = base(Q1, S) ; E = E0 ).
ck_c_param_type(T, T).
ck_c_variadic(V) :- ( V == true -> true ; nonvar(V), V = q(W, _), W == true ).
ck_c_noproto(V) :- nonvar(V), V = q(_, Ms), is_list(Ms), memberchk(noproto, Ms).
%% ... a member function type's qualifiers after its parameters, `int (D::*)(int) const & noexcept' (1.6.214), and C++'s noexcept
ck_c_fn_quals(V, T) :- ccl_lang(cpp), nonvar(V), V = q(_, Ms), is_list(Ms), findall(W, ( member(M, [const, volatile, '&', '&&', noexcept]), memberchk(M, Ms), atom_concat(' ', M, W) ), Ws), Ws \== [], !, atomic_list_concat(Ws, T).
ck_c_fn_quals(_, '').
ck_c_spec_text([typedef(K)], N) :- atom(K), ck_blktd_name(K, N), !.   % a C++ block's typedef as the block wrote it (1.6.67, cpp_blktd_named/3)
ck_c_spec_text([typedef(N)], S) :- atom(N), ccl_lang(cpp), ck_cpp_record_name(N), ck_cpp_class_text(N, S0), !, S = S0.
ck_c_spec_text([typedef(N)], S) :- atom(N), ccl_lang(cpp), ck_cpp_member_enum(N, S0), !, S = S0.   % a class's enumeration, `S::E' (1.6.74)
ck_c_spec_text([typedef(N0)], N) :- atom(N0), !, ( sub_atom(N0, B, 1, _, '@') -> sub_atom(N0, 0, B, _, N) ; N = N0 ).   % a typedef declared again with another alignment by its own name (1.6.196, ccl_typedef_vers/2)
ck_c_spec_text([R], N) :- compound(R), R =.. [K, anon, Ms], memberchk(K, [struct, union, enum]), ck_anon_typedef(K, Ms, N), !.   % an unnamed record that a typedef names, by the typedef's name (1.6.157, ck_anon_typedef/3)
ck_c_spec_text([R], X) :- compound(R), R =.. [K, T, _], memberchk(K, [struct, union, enum]), ccl_td_tag(T, N), !, ( ccl_lang(c) -> atomic_list_concat([K, ' ', N], X) ; X = N ).   % ... or that gave it its name (1.6.214, ccl_td_named/2); C's type with no typedef on it is clang's `struct Node'
ck_c_spec_text([R], X) :- ccl_lang(c), compound(R), R =.. [K, T, _], memberchk(K, [struct, union]), ccl_td_c_named(T, '$tp', N), !, ( ir_anon_loc_text(K, N, X) -> true ; atom_concat(K, ' <unnamed>', X) ).   % ... one that a typedef's pointers alone name, by its key's place
ck_c_spec_text([struct(Tag, _)], T) :- atom(Tag), Tag \== anon, !, atom_concat('struct ', Tag, T).
ck_c_spec_text([union(Tag, _)], T) :- atom(Tag), Tag \== anon, !, atom_concat('union ', Tag, T).
ck_c_spec_text([enum(Tag, _)], T) :- atom(Tag), Tag \== anon, !, atom_concat('enum ', Tag, T).   % `enum e', as clang spells it (0.302): its words were the raw term
ck_c_spec_text(S, T) :- select(bitint(E), S, S1), ck_all_atoms(S1), catch(ccl_bitint_width(E, W), _, fail), integer(W), !,   % C23's `_BitInt(16)' and `unsigned _BitInt(7)', as clang spells them (1.6.89): the term was printed
    ( memberchk(unsigned, S1) -> P = 'unsigned ' ; P = '' ), atomic_list_concat([P, '_BitInt(', W, ')'], T).
ck_c_spec_text(['_Bool'], bool) :- ccl_lang(c), ( ccl_c23_ ; catch(pp_macro(bool, obj, [B]), _, fail), arg(2, B, '_Bool') ), !.   % C's _Bool as clang spells it (1.6.119): `bool' at C23 and where the macro bool is _Bool, its state at the file's end
ck_c_spec_text(S, T) :- ck_all_atoms(S), memberchk('_Complex', S), !, findall(X, ( member(X, S), X \== '_Complex' ), S1), ( S1 == [] -> R = double ; ck_c_spec_text(S1, R) ), atom_concat('_Complex ', R, T).   % C's complex types as clang spells them, `_Complex double' (1.6.196): `double _Complex' was the program's own order
ck_c_spec_text(S, T) :- ck_all_atoms(S), ck_int_spelling(S, T), !.
ck_c_spec_text(S, T) :- ck_all_atoms(S), atomic_list_concat(S, ' ', T).
%% AN UNNAMED RECORD THAT A TYPEDEF NAMES ([dcl.typedef]/9, C17 6.7.8; 1.6.157): a typedef of the record itself gives it its name, and
%% clang spells the record by it -- `&n' of `typedef struct { int b; } NP; NP n;' is `'NP *''. The record's type, the typedef
%% resolved away, was printed as the raw term, `'ptr([],base([],[struct(anon,[member(...)])]))''
ck_anon_typedef(K, Ms, N) :- R0 =.. [K, anon, Ms0], catch(ccl_tab_member('$ccl_typedefs', N, base([], [R0])), _, fail), Ms0 == Ms, atom(N), !.
%% a C++ block's typedef, the unit's under a name of its own (1.6.67, cpp_blktd_named/3): the name its block wrote
ck_blktd_name(K, N) :- sub_atom(K, B, _, _, '.blktd_'), !, sub_atom(K, 0, B, _, N).
%% a class's enumeration as clang++ spells it (1.6.74): its key `S.E' is `S::E', the class as its own words spell it
ck_cpp_member_enum(N, S) :- sub_atom(N, B, 1, A, '.'), \+ ( sub_atom(N, B2, 1, _, '.'), B2 > B ), sub_atom(N, 0, B, _, C), sub_atom(N, _, A, 0, E),
    catch(cpp_class_l(C, _), _, fail), catch(ccl_resolve_type(base([], [typedef(N)]), base(_, [X])), _, fail), compound(X), functor(X, F, _), memberchk(F, [enum, enum_class]),
    ( ck_cpp_class_text(C, CS) -> true ; CS = C ), atomic_list_concat([CS, '::', E], S), !.
%% AN INTEGER TYPE AS CLANG SPELLS IT (1.6.23): its canonical words whatever the order and the words written --
%% `unsigned' is `unsigned int', `long int' `long', `short unsigned int' `unsigned short', `signed' `int', `char signed'
%% `signed char' --, where the words were joined as written, `'unsigned **'' for clang's `'unsigned int **''
ck_int_spelling(S, T) :- S \== [], memberchk(char, S), !, subtract(S, [char, signed, unsigned], []),
    ( memberchk(unsigned, S) -> T = 'unsigned char' ; memberchk(signed, S) -> T = 'signed char' ; T = char ).
ck_int_spelling(S, T) :- S \== [], subtract(S, [signed, unsigned, short, long, int, '__int128'], []),
    include(==(long), S, Ls), length(Ls, NL),
    ( memberchk('__int128', S) -> B = '__int128' ; memberchk(short, S) -> B = short ; NL >= 2 -> B = 'long long' ; NL =:= 1 -> B = long ; B = int ),
    ( memberchk(unsigned, S) -> atom_concat('unsigned ', B, T) ; T = B ).
%% A C++ CLASS AS CLANG'S MESSAGES SPELL IT (1.6.14): its namespaces and an instance's arguments, `ns::C', `TT<int>' (the
%% function's own name's spelling, cpp_pf_class/2), a local class by its own name; a closure keeps its key. A class's key
%% was its spelling: `TT.int'
ck_cpp_record_name(N) :- ( catch(cpp_class_l(N, _), _, fail) -> true ; catch('$cpp_inst_fault'(N, _), _, fail) -> true ; ck_cpp_local_name(N, _) -> true ; catch('$cpp_localst'(_-_-anon-_, N), _, fail) -> true ; catch(ccl_tag(N, _), _, fail), ( catch('$cpp_own_ns'(N, _), _, fail) -> true ; sub_atom(N, _, 1, _, '.'), catch(cpp_pf_ns_name(N, cls, S), _, fail), \+ sub_atom(S, _, 1, _, '.'), \+ sub_atom(S, _, 1, _, '(') ) ).   % a class, a local plain struct or union (1.6.14), or a plain struct of the program's in a namespace, one of a name that the file or another namespace has too (1.6.219: `'n.M'')
ck_cpp_class_text(C, S) :- ck_cpp_local_name(C, Src), !, S = Src.
ck_cpp_class_text(C, S) :- atom(C), sub_atom(C, _, _, _, ' (unnamed at '), !, S = C.   % spelled already
ck_cpp_class_text(C, S) :- catch('$ck_fault_text'(C, S0), _, fail), !, S = S0.   % (kept, 1.6.285: `W<W<W<int>>>' of a deep nest asked each level's text twice)
ck_cpp_class_text(C, S) :- atom(C), catch('$cpp_inst_fault'(C, _), _, fail), '$cpp_iname'(N, As, C), findall(T, ( member(A, As), dr_ci_arg(A, T) ), Ts), length(As, K), length(Ts, K), !, dr_ci_name(N, N1), atomic_list_concat(Ts, ', ', TT), atomic_list_concat([N1, '<', TT, '>'], S), assertz('$ck_fault_text'(C, S)).   % an instance whose body was refused, no class (1.6.219): `S<Inc.char>' in a note
ck_cpp_class_text(C, S) :- atom(C), sub_atom(C, 0, _, _, 'local_'), ( catch('$cpp_localst'(_-K-anon-Ms, C), _, fail) ; catch('$cpp_localcls'(_-class(K, anon, _, Ms), C), _, fail) ), !, R =.. [K, anon, Ms], ir_anon_placed(base([], [R]), base(_, [typedef(S)])).   % a block's record of no name, by its key's place (1.6.219): it was the desugaring's name, `'const local_1_...''
ck_cpp_class_text(C, S) :- \+ catch('$cpp_pf_closure'(C, _, _), _, fail), catch(cpp_pf_class(C, S0), _, fail), atom(S0), !, S = S0.
%% ... a local class's, struct's or union's source name, as its function's local names hold it (cpp_local_note/3): `L', where
%% the key `L.local_1_<tag>' was spelled
ck_cpp_local_name(N, Src) :- atom(N), catch('$cpp_lname'(N, _, named(Src, _)), _, fail), !.
ck_all_atoms([]).
ck_all_atoms([A|As]) :- atom(A), ck_all_atoms(As).
ck_replaced_base(addr(E), St, K) :- ck_effect_place(E, X), !, ck_replaced_base(addr(X), St, K).   % C++: the place an effect names, handed by its address (1.6.13)
ck_replaced_base(addr(id(N)), St, K) :- ck_is_ref(N), ck_state(St, N, borrow(K0)), atom(K0), ck_own_under(St, K0, [_|_]), !, K = K0.   % C++: what a local reference refers to (0.272)
ck_replaced_base(addr(deref(E)), St, K) :- !, ck_replaced_base(E, St, K).   % &*p hands what p hands (0.303): `data(*pv)', `push_back(*pv, x)'
ck_replaced_base(addr(index(E, I)), St, K) :- ( I == int(0) -> true ; nonvar(E), E = id(P), atom(P), ck_points_to(P, St, id(_)) ), nonvar(E), E \= addr(_), ck_pointer_arg(E), catch(ccl_type_of(E, T), _, fail), catch(ccl_resolve_type(T, ptr(_, _)), _, fail), !, ck_replaced_base(E, St, K).   % &pv[0] hands what pv hands (1.6.128)
ck_replaced_base(addr(E), St, K) :- ( E = member(_, _) ; E = arrow(_, _) ), ck_resolved_key(E, St, K0), !, K = K0.   % &hp->v over `holder *hp = &h': h.v (0.303)
ck_replaced_base(addr(E), _, K) :- ck_arg_base(addr(E), K), !.
ck_replaced_base(id(N), St, K) :- atom(N), ck_state(St, N, borrow(K)), atom(K).
ck_replaced_base(id(N), St, N) :- atom(N), ck_is_owner(St, N), ck_own_under(St, N, [_|_]).   % an owner's own name hands what it points to (1.6.214): `char *b = h->a; repl(h); *b' over `own struct S *h' read the freed block, and what repl put into a null field was leaked, each with no word
ck_replaced_base(E, St, K) :- E = member(_, _), ck_member_points_to(E, St, id(K)).   % a pointer that a local record keeps hands the local that it borrows (1.6.127)
ck_replaced_base(E, St, K) :- nonvar(E), ( E = deref(_) ; E = index(_, I), I == int(0) ), ck_resolve(E, St, E1), nonvar(E1), E1 = id(P), atom(P), ck_state(St, P, borrow(K)), atom(K).   % `*ppv' hands what the pointer that it names hands (1.6.128)
%% the key of the place that a member or an element through a local pointer or a local reference names (ck_resolve/3), where
%% that is another place than the one written; and through a local pointer that copies a pointer parameter, the parameter's
%% place: `hp->v' over `holder *hp = h' is `h->v', whose own fields the state holds as the caller's
ck_resolved_key(E, St, K) :- ck_resolve(E, St, E1), E1 \== E, ck_path(E1, K), !.
ck_resolved_key(E, St, K) :- ck_path_root(E, P), ck_param_copy(P, St, R), ck_root_renamed(E, P, R, E1), ck_path(E1, K).
ck_param_copy(P, St, R) :- atom(P), \+ ck_is_ref(P), \+ ck_is_param(P), ck_is_local(P), ck_state(St, P, borrow(R)), atom(R), R \== P,
    ck_is_param(R), \+ ck_is_ref(R), ck_local_type(P, PT), catch(ccl_type_of(id(R), RT), _, fail), ck_same_type(PT, RT), !.
ck_root_renamed(id(P), P, R, id(R)) :- !.
ck_root_renamed(E, P, R, E1) :- E =.. [F, X|Xs], memberchk(F, [member, arrow, index, deref]), !, ck_root_renamed(X, P, R, X1), E1 =.. [F, X1|Xs].
%% C++: AN LVALUE BOUND TO A REFERENCE PARAMETER IS HANDED BY ITS ADDRESS ([dcl.init.ref]/5; 0.272): `grow2(v)' over
%% `void grow2(Buf &)' hands v as C's `grow(&v)' does, and the rules of an object handed by its address hold for it
ck_by_address(A, Callee, I, addr(A)) :- ccl_lang(cpp), ck_lvalue_form(A), ck_callee_params(Callee, Ps), ccl_nth(I, Ps, param(PT, _)), ( PT = ref(_, _) ; PT = rref(_, _) ), !.
ck_by_address(A, _, _, A).
ck_may_replace(Callee, I) :-
    (   ck_callee_params(Callee, Ps)
    ->  ccl_nth(I, Ps, param(_, _)), ( \+ ck_param_const_pointee(Callee, I) -> true ; ck_param_mutable_own(Callee, I) ), \+ ck_dying_param(Callee, I), \+ ck_fresh_param(Callee, I)
    ;   true ).
%% C++: A CONST POINTEE WHOSE CLASS HAS A `mutable' MEMBER THAT HOLDS AN OWNER MAY HAVE IT REPLACED (1.6.129; [dcl.stc]/9): a const
%% member function writes a mutable own member (ck_const_owner_slot/1), so its call ends the caller's borrows of the
%% object's own fields, as a call through a pointee that is not const does -- `int *p = b.cache; b.refill(); *p' over
%% `void refill() const' would read the block that refill freed
ck_param_mutable_own(Callee, I) :- ccl_lang(cpp), ck_callee_params(Callee, Ps), ccl_nth(I, Ps, param(PT, _)),
    ( ( PT = ref(_, T) ; PT = rref(_, T) ) -> true ; catch(ccl_resolve_type(PT, ptr(_, T)), _, fail) ),
    catch(cpp_class_of_type(T, C), _, fail), catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail), member(mutable(F), Ms), memberchk(member(MT, F, _), Ms),
    ( ck_own_type(MT) -> true ; catch(ck_var_fields('$m', MT, Fs), _, fail), Fs \== [] ), !.
ck_arg_ties(Args, Callee, St) :- ( ck_callee_params(Callee, Ps) -> ck_arg_ties_(Ps, 1, Ps, Args, Callee, St) ; true ).
ck_arg_ties_([], _, _, _, _, _).
ck_arg_ties_([param(PT, _)|Rest], I, Ps, Args, Callee, St) :-
    (   ccl_tie_of(PT, Y), ck_param_index(Ps, Y, 1, J), ccl_nth(I, Args, A), ccl_nth(J, Args, B),
        ck_borrows_from(A, St, PA), ck_borrows_from(B, St, PB), \+ ck_within(St, PB, PA)
    ->  ck_name(A, N), ck_fail(tie_mismatch, N, call(Callee, Args))
    ;   true ),
    I1 is I + 1, ck_arg_ties_(Rest, I1, Ps, Args, Callee, St).
ck_callee_params(id(F), Ps) :- ccl_declared(F, T), ck_fn_params(T, Ps).
ck_callee_params(params(Ps), Ps).
ck_param_tied(Callee, I) :- ck_callee_params(Callee, Ps), ccl_nth(I, Ps, param(PT, _)), ccl_tie_of(PT, _).
ck_args_([], _, _, St, St).
ck_args_([id(P)|As], Callee, I, St0, St) :- atom(P), ck_released(P), ( ck_out_allocates(Callee, I, _) ; ck_releases(Callee, I) ), !, ck_args_([addr(deref(id(P)))|As], Callee, I, St0, St).   % a parameter handed on to an allocator or a releaser (1.6.214)
ck_args_([addr(E)|As], Callee, I, St0, St) :- ck_out_allocates(Callee, I, Keeps), !, Form = call(Callee, [addr(E)|As]), ( E = id(PN) -> ck_out_prior(Callee, I, PN, St0) ; E = deref(id(PP)), atom(PP), atom_concat('*', PP, PK) -> ck_out_prior(Callee, I, PK, St0) ; true ),   % an allocating function's out-parameter (1.6.128)
    (   Keeps == keeps -> ( E = id(N0), atom(N0), ck_state(St0, N0, S0), memberchk(S0, [freed, maybe_freed, realloced]) -> ck_fail(use_after_free, N0, id(N0)) ; E = id(N0), atom(N0), ck_state(St0, N0, mixed(_)) -> ck_fail(mixed_freed, N0, Form) ; true )   % getline: the block that the pointer holds is the function's to read and to grow -- a borrow's too, where one may be there (1.6.139)
    ;   ck_owner_path(St0, E, K), ck_state(St0, K, S), memberchk(S, [live, partial]) -> ck_fail(owner_overwritten, K, Form)
    ;   E = id(N), atom(N), ck_state(St0, N, S), memberchk(S, [loose, maybe_freed]) -> ck_fail(unconsumed, N, Form)   % its block thrown away
    ;   E = id(N), atom(N), ck_state(St0, N, mixed(_)) -> ck_fail(mixed_end, N, Form)
    ;   true ),
    ck_out_kind(Callee, I, Kd), ck_release_after(Kd, E, St0, St2e), ( Keeps == keeps, E = id(DN), atom(DN), ck_state(St0, DN, loose) -> ck_dangle(St2e, DN, St2a) ; St2a = St2e ),   % the block may have moved: a copy of the old pointer is one no more (1.6.214)
    ( E = deref(id(EP)), atom_concat('*', EP, EPK) -> ck_io_stored(EPK, St2a, St2b) ; St2b = St2a ), ( ck_out_freed(Callee, I, _) -> ( E = id(EN), ck_state(St2b, EN, loose) -> ck_set(St2b, EN, maybe_freed, St2) ; ck_name(E, EN), ck_fail(owner_leaked, EN, Form) ) ; St2 = St2b ),
    I1 is I + 1, ck_args_(As, Callee, I1, St2, St).
ck_args_([addr(E)|As], Callee, I, St0, St) :- ck_releases(Callee, I), !, Form = call(Callee, [addr(E)|As]),   % a releaser's argument (1.6.126)
    (   ck_owner_path(St0, E, K) -> ck_base_use(E, St0, St1a), ck_consume(K, free, Form, St1a, St1, _)
    ;   ck_borrows_from(E, St0, P), ck_state(St0, P, loose) -> ck_expr(E, St0, St1a), ck_free_loose(St1a, P, St1)
    ;   ck_own_elem(E, K) -> ( ck_release_kind_of(Callee, I, frees) -> ck_slot_name(E, EN), ck_fail(slot_left_freed, EN, Form) ; true ), ck_expr(E, St0, St1a), ck_dangle(St1a, K, St1)   % an own slot: the releaser leaves it null or with new memory, never freed
    ;   ck_hs_taken(E, St0, H) -> ( ck_release_kind_of(Callee, I, frees) -> H = h(HR, HI, HF), ck_hs_text(h(HR, HI, HF), EN), ck_fail(field_left_freed, EN, Form) ; true ), ck_expr(E, St0, St1a), ck_hs_give(H, E, Form, St1a, St1)   % (1.6.214)
    ;   ck_kind(E, St0, borrow(P)), \+ ck_library_root(P) -> ( E = id(N) -> true ; P = static(N) -> true ; N = P ), ck_fail(borrow_consumed, N, Form)
    ;   ck_expr(E, St0, St1) ),
    ck_release_kind_of(Callee, I, Kd), ck_release_after(Kd, E, St1, St2),
    I1 is I + 1, ck_args_(As, Callee, I1, St2, St).
%% AN OBJECT OF STATIC STORAGE THAT OWNS, HANDED TO A REFERENCE PARAMETER, IS HANDED BY ITS ADDRESS ([dcl.ref]/5; 1.6.214): `bag g; void add(bag &b, int x);
%% add(g, 1)' over a class that holds a vector was `a struct with an own array held by value', as its fields are slots of the program's
ck_args_([A|As], Callee, I, St0, St) :- ck_own_init(Callee, I, A, St0, St1), St1 \== St0, !, ck_args_([A|As], Callee, I, St1, St).   % a node whose field the callee writes first (1.6.214)
ck_args_([A|As], Callee, I, St0, St) :- ck_path(A, AK), ck_by_value(A), ck_has_array_under(St0, AK), ck_ref_parameter(Callee, I), !, ck_args_([addr(A)|As], Callee, I, St0, St).
ck_args_([A|As], Callee, I, St0, St) :-
    ( ck_path(A, AK), ck_by_value(A), ck_has_array_under(St0, AK) -> ck_fail(own_array_by_value, AK, call(Callee, [A|As])) ; true ),
    ( ck_param_by_value(Callee, I), ck_borrowed_owner(A, St0) -> ck_arg_words(A, Callee, I, AN0), ck_fail(owner_copied, AN0, call(Callee, [A|As])) ; true ),
    ck_slot_whole(A, call(Callee, [A|As])),   % a value that owns, handed by value out of a borrowed place (1.6.141)
    ck_dropped_assign(A, St0, call(Callee, [A|As])),
    (   ck_consumes_arg(Callee, I, A)
    ->  ( Callee = id(F), ( F == free ; ck_lib_closer(F) ; ck_deleter(F, _, _) ; ck_lib_deallocate(F, _) ; ck_own_dealloc(F, _) ; \+ ck_consumes(Callee, I), ck_release_of(A, F) ) -> How = free ; How = move ),   % a library's release that own(fn) names frees as free does; the program's own release takes its own parameter, a move (1.6.138)
        ( Callee = id(_) -> Form = call(Callee, [A|As]) ; Form = call(pointer, [A|As]) ), ck_release_fits(Callee, A, Form),
        ck_strip_move(A, A1), ck_junk_freed(A1, St0, Form),
        (   ck_plain_null(St0, A1) -> ck_expr(A, St0, St1)   % (1.6.214)
        ;   ( ck_owner_path(St0, A1, K) -> true ; ck_strip_casts(A1, A3), ck_tg_owner(A3, St0, K) )
        ->  ( How == move, ck_tied_to(K, _), \+ ck_param_tied(Callee, I) -> ck_fail(tie_escapes, K, Form) ; true ),
            ck_base_use(A1, St0, St1a), ck_consume(K, How, Form, St1a, St1, _)
        ;   ck_strip_casts(A1, id(AN)), atom(AN), ck_state(St0, AN, mixed(_)) -> ck_fail(mixed_freed, AN, Form)   % a borrow may be there (1.6.139)
        ;   ck_strip_casts(A1, A2), ck_hs_taken(A2, St0, H) -> ck_expr(A1, St0, St1a), ck_hs_give(H, A2, Form, St1a, St1)   % an own field behind a pointer: the slot nulled by the lowering (1.6.214)
        ;   ck_own_elem(A1, K) -> ck_expr(A1, St0, St1a), ck_dangle(St1a, K, St1)          % an element freed, or taken: the slot nulled by the lowering
        ;   A = move(_) -> ck_expr(A, St0, St1)
        ;   nb_getval('$ck_unions', [_|_]), nonvar(A1), ck_un_place(A1, _, _) -> ck_expr(A, St0, St1)   % a followed union's member (1.6.214, ck_un_form/5)
        ;   ck_path(A, K), ck_by_value(A), ck_own_under(St0, K, Fs), Fs \== [] -> ck_expr(A, St0, St1a), ck_move_out(St1a, Fs, Form, St1)
        ;   Callee = id(PF), ck_pool_member(PF, takes), ck_borrows_from(A, St0, PP), \+ ck_state(St0, PP, loose), ck_pool_block(A1, PP) -> ck_expr(A, St0, St1a), ( ck_strip_casts(A1, id(PN)), atom(PN), PN \== PP, ck_state(St1a, PN, borrow(_)) -> ck_set(St1a, PN, freed, St1) ; St1 = St1a )   % a memory resource's block given back (1.6.214, ck_pool_of/3)
        ;   ck_borrows_from(A, St0, P), ck_state(St0, P, loose), ck_loaded_out(A1, P) -> ck_expr(A, St0, St1)   % an element's own pointer, not the memory that holds it (1.6.214)
        ;   ck_borrows_from(A, St0, P), ck_state(St0, P, loose) -> ( How == free, ck_strip_casts(A1, id(AN)), atom(AN), \+ ck_exact_copy(St0, AN, P) -> ck_fail(borrow_consumed, AN, Form) ; true ),   % a pointer into the memory is not its pointer (1.6.126)
            ck_expr(A, St0, St1a), ( How == free -> ck_free_loose(St1a, P, St1) ; Callee == id(realloc) -> ck_realloc_loose(St1a, P, St1) ; ck_consume_loose(St1a, P, St1) )   % loose memory freed, or taken by an own parameter
        ;   ck_strip_casts(A1, id(PD)), atom(PD), nb_current('$ck_fn', DF), ck_deleter(DF, _, PD), \+ ck_state(St0, PD, freed) -> ck_expr(A, St0, St1a), ( ck_state(St1a, PD, _) -> ck_set(St1a, PD, freed, St1) ; ck_declare(St1a, PD, freed, St1) )   % a deleter's own parameter (1.6.294)
        ;   ck_kind(A, St0, borrow(P)), \+ ck_library_root(P) -> ( A = id(N) -> true ; P = static(N) -> true ; N = P ), ck_fail(borrow_consumed, N, Form)   % static storage too, freed or given to an own parameter (0.294) ... unless the borrow is of a LIBRARY OBJECT (0.94): a plain pointer a library class's member answers is a borrow of it (0.91, so an array's `end()' is no loose pointer), and what the program then does with it is the library's discipline -- `delete u.release()' is how a unique_ptr hands its object out, and the check refused it as a borrow freed
        ;   ck_expr(A, St0, St1) )
    ;   ck_strip_move(A, A1), ck_struct_path(A1, St0, K), ck_by_value(A1), ck_own_under(St0, K, Fs), Fs \== [], ck_param_by_value(Callee, I)   % a struct with owners handed by value: its fields go to the callee's copy
    ->  ck_expr(A1, St0, St1a), ck_move_out(St1a, Fs, call(Callee, [A|As]), St1)
    ;   A = compound_lit(_, _), ck_param_by_value(Callee, I) -> ck_given_expr(A, St0, St1)
    ;   ck_expr(A, St0, St1) ),
    ck_hand_drop(A, Callee, I, call(Callee, [A|As]), St0),   % a drop by hand: of an object that its scope drops, or of a moved one (0.262)
    (   ck_dying_param(Callee, I), ck_arg_base(A, K), ck_own_under(St1, K, Fs), Fs \== []                % a destructor ran: the object's own fields are gone
    ->  ck_set_all(St1, Fs, moved, St1m), ck_dangle_all(St1m, Fs, St1d)
    ;   St1d = St1 ),
    ( ck_arg_dropped(A, Callee, I, D) -> ck_dropped_name(D, DN), ck_fail(dropped_memory, DN, call(Callee, [A|As])) ; true ),   % new memory for a plain parameter of the program's own function (1.6.127)
    ck_dropped_arg(A, Callee, I, call(Callee, [A|As]), St1d, St1e),
    ( \+ ck_fresh_param(Callee, I), ck_this_handed_unset(A, Callee, I, St1e, F) -> ck_fail(owner_unset, F, call(Callee, [A|As])) ; true ),
    I1 is I + 1, ck_args_(As, Callee, I1, St1e, St).
%% A POINTER READ OUT OF NEW MEMORY IS NOT THE MEMORY'S OWN (1.6.214; C17 7.22.3.3/2): `free(v[0]);' over `char **v = lib_words();' and `while
%% (n--) free(list[n]); free(list);' over scandir's list took the first free as the table's, so the table's own was `use after
%% free' and a table never freed was built. What the element held is the giver's; the table stays new memory to give back. `*pp' over `pp =
%% &p' is p itself: the root's pointee is of the pointer's own type there
ck_loaded_out(E0, P) :- ck_strip_casts(E0, E), \+ E = id(_), ck_path_root(E, R), atom(R), catch(ccl_type_of(E, ET), _, fail), ET \== unknown, catch(ccl_resolve_type(ET, ptr(_, _)), _, fail),
    ( R == P -> true ; ck_local_type(R, RT), catch(ccl_resolve_type(RT, ptr(_, T1)), _, fail), ck_local_type(P, PT), \+ ck_same_type(T1, PT) ).
%% A POINTER WHOSE ADDRESS AN ALLOCATING FUNCTION TAKES HOLDS NEW MEMORY AFTER THE CALL (1.6.128; the record of 0.299). THE C
%% LIBRARY'S (ck_out_alloc/3; POSIX: asprintf and vasprintf store the string that they allocate in *strp, posix_memalign
%% its block in *memptr, getline and getdelim a buffer that they allocate or grow in *lineptr, which the program frees
%% even where the call failed, getaddrinfo a list in *res, which freeaddrinfo frees, getifaddrs one that freeifaddrs
%% frees, open_memstream the stream's buffer; and regcomp, glob and wordexp fill the caller's RECORD, which regfree,
%% globfree and wordfree free by its address -- the record is the key that holds the memory): the address made the pointer an anchor, which no rule follows, so `getline(&line, &n, f);' with no free and
%% `asprintf(&p, ...)' with none were built. THE PROGRAM'S OWN (ck_out_store/2 in ck_releasers/1, '$ck_out_allocs'): `int
%% make(char **out) { *out = malloc(4); ... }' was `no owner behind: '*out'' in the function, where clang builds it --
%% a function whose body stores new memory through `*out' of a parameter `T **out', a call's result or a local that
%% holds one, and frees nothing through it, is an allocator of that parameter: in its body `*out' is an owner that is
%% null at the entry ('$ck_released', as a releaser's), which takes new memory once and is handed to the caller live
%% or null. After the call the caller's plain pointer is new memory to give back, and an owner is live; a pointer that
%% held new memory before the call, or a live owner, is refused -- the callee overwrites it -- but getline's, which
%% grows what it is given
ck_out_allocates(id(F), I, Keeps) :- atom(F), ( ck_out_alloc(F, I, Ls) -> ( ( Ls == keeps ; Ls = io(_, _) ) -> Keeps = keeps ; Keeps = no ) ; nb_current('$ck_out_allocs', OAs), memberchk(F-I-_, OAs), ( nb_current('$ck_out_inout', IOs), memberchk(F-I, IOs) -> Keeps = keeps ; Keeps = no ) ).
ck_out_alloc(F, 1, [zero, pos]) :- memberchk(F, [asprintf, vasprintf, '__asprintf', '__vasprintf_chk', '__asprintf_chk']), !.   % the count of bytes; -1 where it failed
ck_out_alloc(posix_memalign, 1, [zero]) :- !.
ck_out_alloc(F, 1, keeps) :- memberchk(F, [getline, getdelim, '__getdelim']), !.
ck_out_alloc(getaddrinfo, 4, [zero]) :- !.
ck_out_alloc(getifaddrs, 1, [zero]) :- !.
ck_out_alloc(F, 1, [zero]) :- memberchk(F, [regcomp]), !.                         % a compiled pattern in the caller's record, which regfree frees (POSIX)
ck_out_alloc(F, 4, [zero]) :- memberchk(F, [glob, glob64]), !.                    % the paths in the caller's record, which globfree frees
ck_out_alloc(wordexp, 2, [zero]) :- !.                                            % the words, which wordfree frees
ck_out_alloc(argz_create, 2, [zero]) :- !.                                       % glibc's vectors of strings (1.6.214): new memory in *argz
ck_out_alloc(argz_create_sep, 3, [zero]) :- !.
ck_out_alloc(F, 1, io([zero, pos], [pos])) :- memberchk(F, [argz_add, argz_add_sep, argz_append, argz_insert, argz_replace, envz_add, envz_merge]), !.   % ... grown there, or left as it was where the call failed
ck_out_alloc(F, 2, [zero, pos]) :- memberchk(F, [scandir, scandir64]), !.        % the list of the entries (POSIX), which the program frees after them
ck_out_alloc(F, 3, [zero, pos]) :- memberchk(F, [scandirat, scandirat64]), !.
ck_out_alloc(F, 1, [pos]) :- memberchk(F, [open_memstream, open_wmemstream]), !.  % the stream's buffer, the program's to free after the close; the result is the stream, null where it failed
ck_out_kind(id(F), I, Kd) :- ( ck_out_alloc(F, I, _) -> Kd = refills ; nb_current('$ck_release_kinds', Ks), memberchk(F-I-Kd0, Ks) -> Kd = Kd0 ; Kd = refills ).
ck_out_alloc_param(F, P) :- nb_current('$ck_out_allocs', OAs), memberchk(F-_-P, OAs).
%% the store that makes a function an allocator of its parameter P: `*P = <a call that gives new memory>', or a local
%% that such a call gave (`foo *f = malloc(sizeof *f); ... *out = f;'), under casts
ck_out_store(B, P) :- ck_sub_term(X, B), nonvar(X), X = assign(Op, L, R), Op == '=', nonvar(L), L == deref(id(P)), ck_strip_casts(R, V), nonvar(V),
    ( ck_fresh_call(V) -> true ; V = id(L1), atom(L1), ck_fresh_local(B, L1) ), !.
%% what the body does first with `*P', in the order of its text: a store makes the function an allocator, which may free
%% what it stored on a road that fails (`*a = strdup(s); ... free(*a); *a = NULL; return -1;'); a free makes it a
%% releaser, which may store again (`free(*p); *p = strdup(s);', 1.6.126)
ck_out_first_use(B, P, Kind) :- once(( ck_sub_term(X, B), nonvar(X),
    (   X = assign(Op, L, R), Op == '=', nonvar(L), L == deref(id(P)) -> ( ck_sub_term(Y, R), Y == deref(id(P)) -> Kind0 = inout ; Kind0 = store )
    ;   X = call(id(G), As), atom(G), nth1(I, As, A1), A1 == id(P), ck_out_allocates(id(G), I, Ke) -> ( Ke == keeps -> Kind0 = inout ; Kind0 = store )   % handed on to an allocator (1.6.214)
    ;   X == deref(id(P)) -> Kind0 = inout   % read, tested or handed to realloc first (1.6.214): memory or a null at the entry
    ;   X = call(id(G), [A|_]), atom(G), nonvar(A), A == deref(id(P)), ( G == free ; ck_lib_closer(G) ) -> Kind0 = free ) )), Kind = Kind0.
%% ... A FUNCTION THAT HANDS ITS PARAMETER ON TO SUCH A FUNCTION IS ONE (1.6.214): `static int mk(char **out, int n) { return asprintf(out, "n%d", n);
%% }' left the caller's pointer an anchor, its memory never asked for; and one that hands it to a releaser is a releaser
ck_handers(_, 0) :- !.
ck_handers(Hs, K) :- nb_getval('$ck_out_allocs', OA0), nb_getval('$ck_releasers', Rs0), nb_getval('$ck_out_inout', IO0),
    findall(k(F-I-P, Kd), ( member(h(F, I, P, B), Hs), \+ memberchk(F-I-P, OA0), \+ memberchk(F-I-P, Rs0), ck_hands_on(B, P, Kd) ), New), New \== [], !,
    findall(X, ( member(k(X, Kd), New), Kd \== free ), OA1), findall(X, member(k(X, free), New), Rs1), findall(F-I, member(k(F-I-_, inout), New), IO1),
    append(OA0, OA1, OA), append(Rs0, Rs1, Rs), append(IO0, IO1, IO), nb_setval('$ck_out_allocs', OA), nb_setval('$ck_releasers', Rs), nb_setval('$ck_out_inout', IO), K1 is K - 1, ck_handers(Hs, K1).
ck_handers(_, _).
ck_hands_on(B, P, Kd) :- once(( ck_sub_term(X, B), nonvar(X), X = call(id(G), As), atom(G), nth1(I, As, A), A == id(P), ( ck_out_allocates(id(G), I, _) -> true ; ck_releases(id(G), I) ) )),
    ( ck_out_allocates(id(G), I, _) -> ck_out_first_use(B, P, Kd), memberchk(Kd, [store, inout]) ; Kd = free ).
%% the functions in an order that has each callee's summary before its caller's
ck_callees_first(Units, Fs, Out) :- findall(F-Gs, ( member(F, Fs), once(ck_unit_item(Units, function(_, _, _, F, _, _, B))), findall(G, ( ck_sub_term(X, B), nonvar(X), X = call(id(G), _), atom(G), G \== F, memberchk(G, Fs) ), Gs0), sort(Gs0, Gs) ), FGs), ck_callees_first_(FGs, [], Out).
ck_callees_first_([], _, []) :- !.
ck_callees_first_(FGs, Done, Out) :- findall(F, ( member(F-Gs, FGs), \+ ( member(G, Gs), \+ memberchk(G, Done) ) ), Now0), ( Now0 == [] -> findall(F, member(F-_, FGs), Out) ; append(Done, Now0, Done1), findall(F-Gs, ( member(F-Gs, FGs), \+ memberchk(F, Now0) ), Rest), ck_callees_first_(Rest, Done1, Out1), append(Now0, Out1, Out) ).
ck_fresh_call(V) :- ( V = new(_, _) ; V = new_array(_, _) ; V = alloc(_, _, _) ), !, ck_new_memory_call(V).   % C++'s new-expression
ck_fresh_call(V) :- V = stmt_expr(_), !, ck_dropped_memory(V, _).   % ... as the desugaring makes it, a statement expression whose value is a local made of new memory
ck_fresh_call(call(id(G), As)) :- atom(G), \+ ck_library_place(G, As, _), \+ ck_static_value(call(id(G), As)), \+ ( ccl_lang(cpp), catch(cpp_library_function(G), _, fail) ),
    \+ ( catch(ccl_declared(G, T), _, fail), ck_fn_sig(T, fn(R, _, _)), ( ccl_tie_of(R, _) ; \+ ck_is_pointer_type(R) ) ).
ck_fresh_local(B, L) :- findall(W, ck_ptr_write(B, L, W), Ws), Ws \== [],
    forall(member(W, Ws), ( W \== '$other', ck_strip_casts(W, V), ( ck_null(V) -> true ; ck_fresh_call(V) ) )),
    member(W1, Ws), ck_strip_casts(W1, V1), ck_fresh_call(V1), !.
%% THE RESULT'S TEST SAYS WHERE THE POINTER HOLDS NOTHING (1.6.128): `if (asprintf(&p, ...) < 0) return 1;', `if (make(&p) != 0)
%% return 1;' and `int r = getaddrinfo(...); if (r) return 1;' leave by a road where the call gave no memory, and the
%% pointer was new memory there, `plain pointer not consumed' at the return. The classes of the results that the
%% function gives with memory in the pointer (ck_out_lives/3: the library's by the table, the program's own by the
%% returns of its walk, '$ck_out_lives') say on which road of a test none can be: there the pointer holds nothing. The
%% value tested is the call, an assignment of it, or a local that the call's result is the one write of
%% ('$ck_out_results', ck_note_out_results/1)
ck_out_lives(id(F), 3, [pos]) :- atom(F), ck_reopens(F), !.
ck_out_lives(id(F), I, Ls) :- atom(F), ( ck_out_alloc(F, I, Ls0) -> ( Ls0 = io(Ls, _) -> true ; Ls0 \== keeps, Ls = Ls0 ) ; nb_current('$ck_out_lives', Ks), memberchk(F-I-Ls, Ks) ).
ck_out_test(not(X), X, eq0, ne0) :- !.
ck_out_test(bin(Op, X, Z), X, T, E) :- ( ck_zero(Z) ; ck_int_const(Z, 0) ), !, ck_out_cmp(Op, T, E).
ck_out_test(bin(Op, X, K), X, T, E) :- memberchk(Op, ['==', '!=']), \+ ck_int_const(X, _), ck_int_const(K, V), !, ( V > 0 -> R = gt0 ; R = lt0 ), ( Op == '==' -> T = R, E = any ; T = any, E = R ).   % another constant's road (1.6.214): -1 alone until then
ck_out_test(X, X, ne0, eq0).
ck_out_cmp('!=', ne0, eq0). ck_out_cmp('==', eq0, ne0). ck_out_cmp('<', lt0, ge0). ck_out_cmp('>=', ge0, lt0). ck_out_cmp('>', gt0, le0). ck_out_cmp('<=', le0, gt0).
%% the classes of results that a road of a test admits; the pointer holds nothing where no result with memory is among them
ck_road_classes(ne0, [pos, neg]). ck_road_classes(eq0, [zero]). ck_road_classes(lt0, [neg]). ck_road_classes(ge0, [zero, pos]).
ck_road_classes(gt0, [pos]). ck_road_classes(le0, [zero, neg]).
ck_out_road(F, I, Road, Ls, N, St0, St) :- F \== none, ck_out_freed(F, I, Ms), !,   % ... of one that may leave it freed (1.6.214)
    (   ck_road_classes(Road, Cs), \+ memberchk(other, Ls), ck_state(St0, N, maybe_freed) -> ( member(C, Cs), memberchk(C, Ls) -> L = yes ; L = no ), ( member(C1, Cs), memberchk(C1, Ms) -> Z = yes ; Z = no ),
        ( L == no, Z == no -> ck_set(St0, N, none, St) ; L == no -> ck_set(St0, N, freed, St) ; Z == no -> ck_set(St0, N, loose, St) ; St = St0 )
    ;   St = St0 ).
ck_out_road(id(F), I, Road, Ls, N, St0, St) :- ck_out_keeps(F, I, Kc), nb_current('$ck_out_priors', Pr), memberchk(N-Was, Pr), Was \== held, ck_road_classes(Road, Cs), \+ memberchk(other, Ls),
    \+ ( member(C, Cs), memberchk(C, Ls), \+ memberchk(C, Kc) ), ck_state(St0, N, S), memberchk(S, [loose, live]), !, ( Was == entry -> atom_concat('*', Q, N), atom_concat('$io:', Q, KI), ck_set(St0, KI, none, St) ;  S == loose -> ck_set(St0, N, none, St) ; ck_set(St0, N, null, St) ).   % the road where the pointer is as it was, and it held nothing (1.6.214)
ck_out_road(_, _, Road, Ls, N, St0, St) :-
    (   ck_road_classes(Road, Cs), \+ memberchk(other, Ls), \+ ( member(C, Cs), memberchk(C, Ls) ), ck_state(St0, N, S), memberchk(S, [loose, live])
    ->  ( S == loose -> ck_set(St0, N, none, St) ; ck_set(St0, N, null, St) )
    ;   St = St0 ).
%% the pointers that the tested value's call gave: the call itself, an assignment of it, the local that took its result
ck_out_result_of(X0, St, FINs) :- ck_strip_casts(X0, X),
    (   X = assign('=', _, R) -> ck_out_result_of(R, St, FINs)
    ;   X = call(id(F), Args) -> findall(F-I-N, ( nth1(I, Args, A), ck_out_handed(F, I, A, N) ), FINs0), findall(lv(Y, Ls), ( atom(F), ccl_nm_get('$ck_lv_roads', F, RDs), nth1(I, Args, A0), ck_by_address(A0, id(F), I, A), ck_replaced_base(A, St, K), ck_own_under(St, K, Fs), member(Y, Fs), member(rd(I, S, Ls), RDs), ck_lv_key(K, S, Y) ), LYs), append(FINs0, LYs, FINs), FINs \== []
    ;   X = id(R), atom(R), nb_current('$ck_out_results', Rs), findall(E, ( member(K-R-F-I-N, Rs), ck_state(St, K, none), ( atom_concat('$lv:', V, N) -> ck_lv_road_of(F, I, V, St, E) ; E = F-I-N ) ), FINs), FINs \== [] ).
%% ... the fields of the struct V that the call was handed, which the function itself gives no value
ck_lv_road_of(F, I, V, St, lv(Y, Ls)) :- ccl_nm_get('$ck_lv_roads', F, RDs), nb_getval('$ck_body0', B), ck_own_under(St, V, Fs), member(Y, Fs), member(rd(I, S, Ls), RDs), ck_lv_key(V, S, Y), \+ ( ck_sub_term(X, B), nonvar(X), X = assign(_, L, _), ck_path(L, Y1), Y1 == Y ).
ck_lv_road_arg(F, I, A0, N) :- ccl_nm_get('$ck_lv_roads', F, RDs), memberchk(rd(I, _, _), RDs), ck_strip_casts(A0, A), ( A = addr(id(V)) -> true ; A = id(V) ), atom(V), atom_concat('$lv:', V, N).
ck_out_refine([], _, _, St, St).
ck_out_refine([lv(Y, Ls)|T], Road, St0, St1, St) :- !, ck_out_road(none, 0, Road, Ls, Y, St1, St2), ck_out_refine(T, Road, St0, St2, St).   % an own field of a struct that the call was handed (1.6.214)
ck_out_refine([F-I-N|T], Road, St0, St1, St) :- ( ck_out_lives(id(F), I, Ls) -> ck_out_road(id(F), I, Road, Ls, N, St1, St2) ; St2 = St1 ), ck_out_refine(T, Road, St0, St2, St).
%% a plain local's assignment once its value is walked
ck_plain_assigned(N, R, St0, St1, St) :- ck_plain_assigned_(N, R, St0, St1, St2), ( ck_local_type(N, T) -> true ; T = none ), ( T \== none, ck_is_pointer_type(T) -> ck_far_note(N, R, St2, St2a), ck_tg_note(N, R, St2a, St3) ; St3 = St2 ), ck_el_note(N, T, R, St3, St4), ck_junk_set(N, St4, St5), ck_fl2_result(N, R, St1, St5, St6), ck_mh_copy(N, R, St1, St6, St).
ck_plain_assigned_(N, R, St0, St1, St) :-
    (   ck_is_param(N), ck_state(St1, N, borrow(N)) -> ck_rebind(St1, N, none, St2)   % a parameter re-assigned is a plain local from here
    ;   St2 = St1 ),
    ( ck_local_type(N, T) -> true ; T = unknown ),
    ( ck_state(St2, N, S0), ( S0 == loose ; S0 == maybe_freed ) -> ck_fail(unconsumed, N, assign('=', id(N), R)) ; ck_state(St2, N, mixed(_)) -> ck_fail(mixed_end, N, assign('=', id(N), R)) ; true ),      % overwritten, its memory still nobody's -- on one path where it is maybe freed (1.6.34)
    (   ck_record_copied(R, id(N), St0, St2, St) -> true   % each member's own borrow (1.6.214)
    ;   ck_ccl_borrowing_obj(N), ck_value_held_(R, N, St0, St2, St) -> true   % a ccllib instance of borrows: what its value held (1.6.153, ck_value_held/5)
    ;   T \== unknown, ck_is_pointer_type(T), ck_mixed_value(R, St1, P) -> ck_rebind(St2, N, mixed(P), St)   % a conditional of new memory and a borrow (1.6.139)
    ;   T \== unknown, ck_borrowing_type(T), ck_borrows_from(R, St1, P0) -> ck_complit_key(St2, P0, St2c, P), ck_anchor_lent(P, St2c, St2d), ck_rebind(St2d, N, borrow(P), St)   % read before the parameter was unbound; a library object a trivial assignment copies (`sv = s', 0.216) as a pointer
    ;   T \== unknown, ck_is_pointer_type(T), ck_static_value(R) -> ck_static_name(R, SN), ck_rebind(St2, N, borrow(static(SN)), St)   % static storage (0.294)
    ;   T \== unknown, ck_is_pointer_type(T), ck_plain_value(St1, R, _) -> ( ck_state(St2, N, anchor) -> St = St2 ; ck_rebind(St2, N, null, St) )   % a pointer that holds no memory the check follows (0.299, ck_plain_value/3); an anchored local stays one
    ;   T \== unknown, ck_is_pointer_type(T), ck_fresh_value(R) -> ck_rebind(St2, N, loose, St2r), ck_note_realloc(N, R), ck_ra_plain(N, R, St0, St2r, St)
    ;   ck_state(St2, N, S), ( S = borrow(_) ; S = dangling(_) ; S == loose ; S == freed ; S == realloced ) -> ck_rebind(St2, N, none, St), ( T \== unknown -> ck_no_owner_behind(N, T, R, assign('=', id(N), R)) ; true )   % a freed one given a null or another value of nothing that the check follows (1.6.32)
    ;   T \== unknown, \+ ck_state(St2, N, _) -> ck_no_owner_behind(N, T, R, assign('=', id(N), R)), ck_note_static_copy(N, T, R), St = St2
    ;   St = St2 ).
%% the pointer that a call's argument hands to an allocator; and freopen's stream, which the call closes where it answers a null (1.6.214; C17
%% 7.21.5.4/4): `if (!freopen(path, "r", f)) return 1;' held f open on that road, `plain pointer not consumed'
ck_out_handed(F, I, A, N) :- ck_out_place(A, N), ck_out_allocates(id(F), I, _).
ck_out_handed(F, I, addr(E), K) :- ( E = member(_, _) ; E = arrow(_, _) ), ck_out_allocates(id(F), I, _), ck_path(E, K).   % an own field, `if (asprintf(&r.name, "%d", k) < 0) r.name = NULL;' (1.6.214): `owner overwritten while live'
ck_out_handed(F, 3, A, N) :- ck_reopens(F), ck_strip_casts(A, id(N)), atom(N).
ck_reopens(F) :- memberchk(F, [freopen, freopen64]).
ck_note_out_results(Body) :-
    findall(R-F-I-N, ( ck_sub_term(X, Body), nonvar(X), ( X = var(R, _, Init) ; X = assign(Op, L, Init), Op == '=', nonvar(L), L = id(R) ), atom(R), nonvar(Init), Init \== none,
                       ck_strip_casts(Init, C), nonvar(C), C = call(id(F), Args), atom(F), nth1(I, Args, A), ( ck_out_handed(F, I, A, N) -> true ; ck_lv_road_arg(F, I, A, N) ) ), Rs0),
    sort(Rs0, Rs1), findall(K-R-F-I-N, ( member(R-F-I-N, Rs1), \+ ( ck_sub_term(Y, Body), nonvar(Y), Y = addr(A1), A1 == id(R) ), findall(x, ( ck_sub_term(Y1, Body), nonvar(Y1), Y1 = var(R1, _, _), R1 == R ), Ds), ( Ds == [] ; Ds = [_] ),
        atomic_list_concat(['$res:', R, ':', F, ':', I, ':', N], K) ), Rs), nb_setval('$ck_out_results', Rs).
%% A LOCAL HOLDS A CALL'S RESULT FROM ITS WRITE TO ITS NEXT ONE, OR TO THE POINTER'S (1.6.214): a key of the function's frame says so, `none' where it
%% does and `anchor' where not, so that `r = f(&p); if (r) return 1; r = g(&q); if (r) { free(p); return 1; }' tells each call's
%% road, and `n = scandir(d, &list, 0, alphasort); if (n < 0) return 1; while (n--) free(list[n]);' its own. The local
%% with one write of all was told alone until then, and the road of failure held the memory, `plain pointer not consumed'
ck_res_frame(Names, Fr0, Fr) :- nb_current('$ck_out_results', Rs), nb_getval('$ck_body0', B),
    findall(K-anchor, ( member(K-R-_-_-_, Rs), \+ ( memberchk(R, Names), ck_sub_term(Y, B), nonvar(Y), Y = var(R1, _, _), R1 == R ) ), Ks), append(Ks, Fr0, Fr).
ck_res_local(L) :- nonvar(L), L = id(N), nb_current('$ck_out_results', Rs), member(_-R-_-_-P, Rs), ( R == N ; P == N ), !.
ck_res_write(L, V, St0, St) :- St0 = st(_), ck_res_local(L), !, L = id(N), nb_getval('$ck_out_results', Rs), ck_strip_casts(V, C),
    ( nonvar(C), C = call(id(F), Args) -> findall(K-P, ( member(K-R-F-I-P, Rs), R == N, ccl_nth(I, Args, A), ( ck_out_handed(F, I, A, P1) -> true ; ck_lv_road_arg(F, I, A, P1) ), P1 == P ), Ks) ; Ks = [] ),
    findall(K, ( member(K-R-_-_-P, Rs), \+ memberchk(K-_, Ks), ( R == N ; P == N ; memberchk(_-P, Ks) ) ), Off), ck_res_set(Off, anchor, St0, St1), findall(K, member(K-_, Ks), On), ck_res_set(On, none, St1, St).
ck_res_write(_, _, St, St).
ck_res_set([], _, St, St).
ck_res_set([K|Ks], S, St0, St) :- ( ck_state(St0, K, _) -> ck_set(St0, K, S, St1) ; St1 = St0 ), ck_res_set(Ks, S, St1, St).
%% THE BODY THAT AN ALLOCATOR'S SUMMARY IS WALKED OVER HAS EACH ROAD TO ITS OWN RETURN (1.6.214; ck_split_body/3): `int rc = -1; ... if (!p) goto
%% done; *out = p; rc = 0; done: return rc;' says the class of its result with memory in *out, where the join at the label had one state
%% and one value for both roads, and the caller's road of failure held the memory, `plain pointer not consumed'. What follows an
%% if stands in both its branches and what follows a label at its gotos, up to a bound, and an integer local that a road gives
%% constants alone, or that a test on it tells, is its class at that road's return; a conditional's value, a comparison's and an
%% allocating call's result are returned by their roads, and a call of a function whose body is one return is that
%% value over its arguments. A body that has another shape -- a jump into a loop, a switch's labels after a test -- is walked as it is
ck_split_body(Ps, B, B1) :- nb_setval('$ck_split_n', 0), catch(ck_split_top(Ps, B, B1), split_stop, fail), !.
ck_split_body(_, B, B).
ck_split_top(_, B, block(Out)) :- B = block(Is), is_list(Is), \+ ( ck_sub_term(X, B), nonvar(X), ( functor(X, defer, 3) ; functor(X, try, 3) ; functor(X, igoto, 2) ) ), ck_split(Is, env(Is, [], []), Out).
ck_split_step :- nb_getval('$ck_split_n', N0), N is N0 + 1, ( N > 400 -> throw(split_stop) ; nb_setval('$ck_split_n', N) ).
%% env(the body's own items, the locals' classes, the labels that this road took)
ck_split([], _, []).
ck_split([S|Ss], Env, Out) :- ck_split_step, ck_split_(S, Ss, Env, Out).
ck_split_(S, _, _, _) :- var(S), !, throw(split_stop).
ck_split_(block(Is), Ss, Env, Out) :- is_list(Is), !, ( ck_split_leaves(block(Is)) -> append(Is, Ss, Js), ck_split(Js, Env, Out) ; ck_split_forget(Is, Env, Env1), Out = [block(Is)|Out1], ck_split(Ss, Env1, Out1) ).
ck_split_(expr(L, E), Ss, Env, [expr(L, E)|Out]) :- !, ck_split_set(E, Env, Env1), ck_split(Ss, Env1, Out).
ck_split_(declaration(L, Sto, B, Vs), Ss, Env, [declaration(L, Sto, B, Vs)|Out]) :- !, ck_split_vars(Vs, Env, Env1), ck_split(Ss, Env1, Out).
ck_split_(if(L, C, T, E), Ss, Env, Out) :- !, ( member(X, Ss), ck_sub_term(Y, X), nonvar(Y), ( functor(Y, case, 3) ; functor(Y, default, 2) ) -> throw(split_stop) ; true ),
    ck_split_forget([expr(L, C)], Env, Env0), ck_split_test(C, Env0, EnvT, EnvE),
    (   ck_split_dead(EnvT) -> ( E == none -> ck_split(Ss, EnvE, E1) ; ck_split([E|Ss], EnvE, E1) ), Out = [expr(L, C)|E1]   % a road that the local's class rules out: `out: if (rc) done(r); return rc;' after `goto out' with rc -1
    ;   ck_split_dead(EnvE) -> ck_split([T|Ss], EnvT, T1), Out = [expr(L, C)|T1]
    ;   ck_split([T|Ss], EnvT, T1), ( E == none -> ck_split(Ss, EnvE, E1) ; ck_split([E|Ss], EnvE, E1) ), Out = [if(L, C, block(T1), block(E1))] ).
ck_split_(label(_, _, S), Ss, Env, Out) :- !, ck_split([S|Ss], Env, Out).
ck_split_(goto(_, N), _, env(Is, Cs, Ls), Out) :- !, ( \+ memberchk(N, Ls), ck_split_from(Is, N, Tail) -> ck_split(Tail, env(Is, Cs, [N|Ls]), Out) ; throw(split_stop) ).
ck_split_(return(L, E), _, Env, Out) :- !, ck_split_return(L, E, Env, 4, Out).
ck_split_(return(L), _, _, [return(L)]) :- !.
ck_split_(S, Ss, Env, [S1|Out]) :- ck_split_loop(S, B, S1, B1), !, ck_split_forget([B], Env, Env1), ( ck_split_leaves(B) -> ( ck_sub_term(X, B), nonvar(X), functor(X, label, 3) -> throw(split_stop) ; true ), ck_split([B], Env1, Bs), B1 = block(Bs) ; B1 = B ), ck_split(Ss, Env1, Out).
ck_split_(switch(L, E, B), Ss, Env, [switch(L, E, B)|Out]) :- !, ( ck_sub_term(X, B), nonvar(X), ( functor(X, goto, 2) ; functor(X, label, 3) ; X = return(_, id(_)) ) -> throw(split_stop) ; true ), ck_split_forget([B], Env, Env1), ck_split(Ss, Env1, Out).
ck_split_(S, Ss, Env, [S|Out]) :- ( ck_split_leaves(S) -> throw(split_stop) ; true ), ck_split_forget([S], Env, Env1), ck_split(Ss, Env1, Out).
ck_split_dead(env(_, Cs, _)) :- memberchk(_-[], Cs).
ck_split_loop(while(L, C, S), S, while(L, C, S1), S1).
ck_split_loop(do(L, S, C), S, do(L, S1, C), S1).
ck_split_loop(for(L, I, C, St, S), S, for(L, I, C, St, S1), S1).
ck_split_leaves(S) :- ck_sub_term(X, S), nonvar(X), ( X = return(_, _) ; X = return(_) ; X = goto(_, _) ; X = label(_, _, _) ), !.
%% the items from a label on, wherever a block of the body's own level holds it
ck_split_from([S|Ss], N, Tail) :- ( S = label(_, N0, S1), N0 == N -> Tail = [S1|Ss] ; S = block(Is), is_list(Is), ck_split_from(Is, N, T1) -> append(T1, Ss, Tail) ; ck_split_from(Ss, N, Tail) ).
%% the classes of an integer local on a road: a list of zero, pos, neg; none where it is not told
ck_split_set(assign('=', id(N), V), env(I, Cs0, Ls), env(I, Cs, Ls)) :- atom(N), ck_ret_class(V, C), C \== other, !, ck_split_del(Cs0, N, Cs1), Cs = [N-[C]|Cs1].
ck_split_set(E, Env0, Env) :- ck_split_forget([E], Env0, Env).
ck_split_vars([], Env, Env).
ck_split_vars([V|Vs], Env0, Env) :- ( nonvar(V), V = var(N, _, I), atom(N), I \== none -> ck_split_set(assign('=', id(N), I), Env0, Env1) ; Env1 = Env0 ), ck_split_vars(Vs, Env1, Env).
ck_split_forget(T, env(I, Cs0, Ls), env(I, Cs, Ls)) :- findall(N-C, ( member(N-C, Cs0), \+ ck_ptr_write(T, N, _) ), Cs).
ck_split_del(Cs0, N, Cs) :- findall(M-C, ( member(M-C, Cs0), M \== N ), Cs).
ck_split_test(C, env(I, Cs, Ls), env(I, CsT, Ls), env(I, CsE, Ls)) :- ck_out_test(C, X0, RT, RE), ck_split_tested(X0, N), !, ( memberchk(N-K, Cs) -> true ; K = [zero, pos, neg] ), ck_split_del(Cs, N, Cs1), ck_split_road(RT, N, K, Cs1, CsT), ck_split_road(RE, N, K, Cs1, CsE).
ck_split_test(_, Env, Env, Env).
ck_split_tested(X0, N) :- ck_strip_casts(X0, X), ( X = id(N) -> true ; X = assign('=', id(N), _) ), atom(N), \+ ck_pointer_operand(id(N)).
ck_split_road(R, N, K, Cs, Cs1) :- ( ck_road_classes(R, Rs) -> findall(C, ( member(C, K), memberchk(C, Rs) ), K1) ; K1 = K ), ( length(K1, 3) -> Cs1 = Cs ; Cs1 = [N-K1|Cs] ).
%% a return by the roads of its value
ck_split_return(L, E0, Env, K, Out) :- K > 0, K1 is K - 1, ck_strip_casts(E0, E),
    (   E = cond(C, A, B) -> ck_split_return(L, A, Env, K1, T), ck_split_return(L, B, Env, K1, F), Out1 = [if(L, C, block(T), block(F))]
    ;   ( E = not(_) ; E = bin(Op, _, _), memberchk(Op, ['==', '!=', '<', '>', '<=', '>=', '&&', '||']) ) -> Out1 = [if(L, E, block([return(L, int(1))]), block([return(L, int(0))]))]
    ;   ck_ret_class(E, C), C \== other -> Out1 = [return(L, E0)]
    ;   E = id(N), Env = env(_, Cs, _), memberchk(N-Ks, Cs) -> ck_split_classes(Ks, L, id(N), Out1)
    ;   E = id(N), atom(N), \+ ck_pointer_operand(id(N)) -> ck_split_classes([zero, pos, neg], L, id(N), Out1)
    ;   E = call(id(G), As), atom(G), ck_one_return(G, As, V) -> ck_split_return(L, V, Env, K1, Out1)
    ;   E = call(id(G), As), atom(G), nth1(I, As, A), ( ck_out_place(A, _), ck_out_allocates(id(G), I, _) -> true ; ck_lv_road_arg(G, I, A, _) ) -> ck_split_classes([zero, pos, neg], L, id('$rc'), Out0), Out1 = [declaration(L, none, base([], [int]), [var('$rc', base([], [int]), E)])|Out0]
    ), !, Out = Out1.
ck_split_return(L, E, _, _, [return(L, E)]).
ck_split_classes([C], L, _, [return(L, V)]) :- !, ck_class_value(C, V).
ck_split_classes(Ks, L, X, [if(L, bin('<', X, int(0)), block([return(L, neg(int(1)))]), block(R))]) :- memberchk(neg, Ks), !, findall(K, ( member(K, Ks), K \== neg ), Ks1), ck_split_classes(Ks1, L, X, R).
ck_split_classes(_, L, X, [if(L, X, block([return(L, int(1))]), block([return(L, int(0))]))]).
ck_class_value(zero, int(0)).
ck_class_value(pos, int(1)).
ck_class_value(neg, neg(int(1))).
%% a call of a function of the units whose body is one return, over arguments that are read alone: its value over them
ck_one_return(G, As, V) :- nb_current('$ck_one_returns', Rs), memberchk(one(G, Ps, E), Rs), length(Ps, N), length(As, N), \+ ( member(A, As), \+ ck_pure_read(A) ), ck_one_subst(E, Ps, As, V).
ck_pure_read(A) :- nonvar(A), ( A = id(_) ; A = deref(X), ck_pure_read(X) ; A = cast(_, X), ck_pure_read(X) ; A = int(_) ; A = arrow(X, _), ck_pure_read(X) ; A = member(X, _), ck_pure_read(X) ), !.
ck_one_subst(E, _, _, E) :- \+ compound(E), !.
ck_one_subst(id(N), Ps, As, A) :- nth1(I, Ps, P), P == N, !, nth1(I, As, A).
ck_one_subst(E, Ps, As, E1) :- E =.. [F|Xs], ck_one_substs(Xs, Ps, As, Ys), E1 =.. [F|Ys].
ck_one_substs([], _, _, []).
ck_one_substs([X|Xs], Ps, As, [Y|Ys]) :- ck_one_subst(X, Ps, As, Y), ck_one_substs(Xs, Ps, As, Ys).
%% the pointer that an out-argument names: `&p' is p's, and a parameter `out' handed on its pointee's, the key `*out' (1.6.214)
ck_out_place(A, N) :- nonvar(A), A = addr(id(N)), atom(N), !.
ck_out_place(A, K) :- nonvar(A), A = id(P), atom(P), nb_current('$ck_params', Ns), memberchk(P, Ns), atom_concat('*', P, K).
%% the class of a return's value, for an allocator's summary: zero, positive, negative, or another
ck_int_const(E0, V) :- ck_strip_casts(E0, E), ( E = int(V0) -> true ; ( E = neg(_) ; E = id(_) ; E = bin(_, _, _) ; E = char(_) ), \+ ( ck_sub_term(X, E), nonvar(X), ( functor(X, call, 2) ; X = id(N), atom(N), ck_is_local(N) ) ), catch(ccl_const_eval(E, V0), _, fail) ), integer(V0), !, V = V0.
ck_ret_class(E0, C) :- ck_strip_casts(E0, E),
    (   ck_int_const(E, V) -> ( V =:= 0 -> C = zero ; V > 0 -> C = pos ; C = neg )   % an enumerator too (1.6.214): `return NOMEM;' said nothing to `make(&q) != OK'
    ;   E == bool(true) -> C = pos                % C++'s and C23's
    ;   E == bool(false) -> C = zero
    ;   C = other ).
%% NEW MEMORY HANDED TO A PLAIN PARAMETER OF THE PROGRAM'S OWN FUNCTION IS THROWN AWAY (1.6.127; the rule of 0.309 at one place
%% more): `use(strdup("x"));' over `void use(const char *s)' was built, and the block leaked -- a function that the units
%% define frees no plain parameter (`a borrow consumed') and keeps none but by a flow, whose holder owns nothing. The
%% argument is new memory for certain (ck_dropped_memory/2), under a cast; the parameter is not own; the callee has a
%% body in the units ('$ck_bodied'). A library's function and one of another unit may keep what they are handed
%% (`putenv', a thread's argument), and are not asked
ck_arg_dropped(A, id(F), I, D) :- atom(F), nb_current('$ck_bodied', Bs), memberchk(F, Bs), \+ ck_consumes(id(F), I), ck_dropped_memory(A, D).
%% AN AUTODROPPED OBJECT HANDED BY ITS ADDRESS (0.262): a moved one is refused, `use_after_move' -- the move left it
%% empty, and the safe part takes it as gone until it is given a value again; a parameter that may change it (its
%% pointee not const) may fill an own field it found null, so a null one is live after the call, which a later
%% assignment over it must not lose (`owner_overwritten'), and its drop frees
ck_dropped_arg(addr(E), Callee, I, Form, St0, St) :- \+ ck_dying_param(Callee, I), ck_arg_base(addr(E), K),
    ( ck_autodropped(St0, K) -> true ; catch(ccl_type_of(E, T), _, fail), T \== unknown, ck_type_drop(T, _) ),
    ck_own_under(St0, K, Fs), Fs \== [], !,
    ( member(F, Fs), ck_state(St0, F, S), memberchk(S, [moved, partial]) -> ck_fail(use_after_move, F, Form) ; true ),
    ( ck_param_const_pointee(Callee, I) -> St = St0 ; ck_null_live(Fs, St0, St) ).
%% ... AND A PLAIN STRUCT WHOSE OWN FIELD WENT (1.6.128; the record of 0.262): `person d = c; show(&c);' was built, and show read
%% `c.name', which d holds; `free(c.name); show(&c);' handed the callee a freed block. The callee may read the field
%% whatever its parameter's constness, so the struct's address is refused while a field of it is moved or freed,
%% `use_after_move'; a field given a null or new memory since is as any other, and a constructor's and a destructor's
%% object are their own rules
%% ... AND HANDED BY A POINTER'S OWN NAME (1.6.214): `free(h->a); show(h);' over an owner h, `free(s->a); show(s);' over a parameter and a pointer that may name such a struct handed the
%% callee the freed block, each with no word. A callee whose body the units have is asked what it reads (ck_lv_needs/5): one that never reads the field is given the struct as it is
ck_dropped_arg(A, Callee, I, Form, St, St) :- \+ ck_dying_param(Callee, I), \+ ck_fresh_param(Callee, I), \+ ck_consumes(Callee, I), ( ck_by_value(A) -> \+ ck_param_by_value(Callee, I) ; true ), ck_handed_base(A, St, K),
    ck_own_under(St, K, Fs), member(F, Fs), ck_state(St, F, S), memberchk(S, [moved, partial]), \+ ck_lv_unread(Callee, I, K, F), !, ck_fail(use_after_move, F, Form).
ck_dropped_arg(_, _, _, _, St, St).
%% A DROP BY HAND (0.262; in C++ too, 0.267): of an object that its scope drops it is refused, `dropped_by_hand' -- the
%% scope would drop it again -- and of an object moved on some path, `use_after_move': its owners went with the move. A
%% C++ destructor's `this' is no drop by hand (ck_dtor_this/2): the desugaring calls the destructor where the object's
%% life ends, a moved object's too, which the move left empty -- `v.push(Name("gamma"))' destroys the moved temporary,
%% and bag.cpp and member.cpp were refused `use after move' in 0.267's first form
ck_hand_drop(A, Callee, I, Form, St) :- ck_dying_param(Callee, I), \+ ck_dtor_this(Callee, I), ( ck_arg_base(A, K0) -> K = K0 ; K = none ),
    ( K \== none -> true ; ck_hand_root(A, St, _) ), !,
    (   K \== none, ck_autodropped(St, K) -> ck_fail(dropped_by_hand, K, Form)
    ;   ck_hand_root(A, St, R), ck_whole_dropped(St, R) -> ( K \== none -> W = K ; W = R ), ck_fail(dropped_by_hand, W, Form)   % a part of an object whose drop drops it (1.6.137)
    ;   K \== none, ck_own_under(St, K, Fs), member(F, Fs), ck_state(St, F, S), memberchk(S, [moved, partial]) -> ck_fail(use_after_move, F, Form)
    ;   true ).
ck_hand_drop(_, _, _, _, _).
%% A PART OF AN OBJECT WHOSE DROP DROPS IT (1.6.137): the argument's place -- its member at any depth, an array's
%% element, what a local pointer that borrows it points to -- has the object R at its root, and R is dropped where its
%% scope ends (its struct's drop drops each member that has a drop, library(ccl_syntax)'s ccl_sdrop/4; an array's
%% elements each), a local of a C++ class with a destructor, which destroys such a member (cpp_member_dtor/4), or a global
%% that the unit's end drops (library(ccl_ir)'s ir_gdrops_note/2). A pointer member's pointee is no part of its object.
%% In a destructor's body, a drop of a member of `this' meets the destructor's own drop of it after the body, a use
%% after the move
ck_hand_root(addr(E), St, R) :- !, ck_place_root(E, St, R).
ck_hand_root(id(Q), St, R) :- ck_borrowed_root(Q, St, R).
ck_place_root(id(N), _, N) :- atom(N), !.
ck_place_root(member(E, _), St, R) :- !, ck_place_root(E, St, R).
ck_place_root(index(E, _), St, R) :- catch(ccl_type_of(E, T), _, fail), catch(ccl_resolve_type(T, arr(_, _)), _, fail), !, ck_place_root(E, St, R).
ck_place_root(index(id(Q), _), St, R) :- !, ck_borrowed_root(Q, St, R).
ck_place_root(arrow(id(Q), _), St, R) :- !, ck_borrowed_root(Q, St, R).
ck_place_root(deref(id(Q)), St, R) :- ck_borrowed_root(Q, St, R).
ck_borrowed_root(Q, St, R) :- atom(Q), ck_state(St, Q, borrow(P)), atom(P), ck_key_root(P, R), \+ sub_atom(P, _, _, _, '->').
ck_whole_dropped(St, R) :- ck_autodropped(St, R), !.
ck_whole_dropped(_, R) :- ccl_lang(cpp), ck_local_type(R, T), \+ ck_is_param(R), catch(cpp_class_of_type(T, C), _, fail), cpp_dtor(C, _), !.
ck_whole_dropped(_, R) :- nb_current('$ck_ctext', no), ck_global_name(R), catch(ccl_declared(R, GT), _, fail), ck_dropped_elem(GT), !.
%% a C++ destructor's dying parameter, its `this' (cpp_this_type/4 with the mark dying), where an instance's drop names its own
ck_dtor_this(Callee, I) :- ccl_lang(cpp), ck_callee_params(Callee, Ps), ccl_nth(I, Ps, param(_, this)), !.
%% THE POINTEE'S CONST MAY STAND IN A TYPEDEF (1.6.214; C17 6.7.8/3, [dcl.typedef]/2: a typedef's name is a synonym of the type,
%% its qualifiers with it): `typedef const vector<int> ints; int sum(const int *p, ints *v);' called as `sum(data(v), &v)' was `a
%% borrow handed to a call that may replace its owner', and with `typedef const struct buf cbuf;' a borrow used after a call over
%% `cbuf *' the same, where `const vector<int> *v' built: the pointee's type is resolved before its const is asked. In C++ an
%% alias of the reference itself too, `using R = const Buf &;'
ck_param_const_pointee(Callee, I) :- ck_callee_params(Callee, Ps), ccl_nth(I, Ps, param(PT, _)), catch(ccl_resolve_type(PT, R), _, fail),
    ( R = ptr(_, T) ; R = ref(_, T) ; R = rref(_, T) ), !, ck_const_type(T).   % C++: a reference to const (0.272)
ck_null_live([], St, St).
ck_null_live([F|Fs], St0, St) :- ( ck_state(St0, F, null) -> ck_set(St0, F, live, St1) ; St1 = St0 ), ck_null_live(Fs, St1, St).
%% `this' HANDED OUT OF A CONSTRUCTOR (0.133; "not followed" since 0.37): a constructor's own fields start unset (the
%% `fresh' mark), and a function given `this' -- a method called in the body, a helper, `register(this)' -- takes the
%% object as complete, its owners live or null, and may read or free one that holds garbage: `Q::Q() { look(this); buf
%% = malloc(4); }' was accepted and crashed. Where an argument is `this' or a member of it, in a constructor, and the
%% callee's parameter is no constructor's or destructor's `this' (a base's or a member's constructor initializes what it
%% is given), every own field under it must hold a value already: an unset one is `owner_unset'.
ck_this_handed_unset(A, Callee, I, St, F) :- ck_arg_base(A, K), atom(K), ( K == this -> true ; sub_atom(K, 0, _, _, 'this->') ),
    \+ ck_fresh_param(Callee, I), \+ ck_dying_param(Callee, I),
    catch(ccl_declared(this, TT), _, fail), ck_this_marker(TT, fresh),
    ck_own_under(St, K, Fs), member(F, Fs), ck_state(St, F, unset), !.
ck_consumes(id(free), 1) :- !.
ck_consumes(id(F), 1) :- atom(F), ck_lib_closer(F), !.   % fclose, and the other closers (1.6.83, ck_lib_closer/1)
ck_consumes(id(realloc), 1) :- !.                                    % the old block goes; the result is the new owner
ck_consumes(id(F), I) :- ccl_lang(cpp), ck_lib_deallocate(F, J), !, I == J.   % an allocator's block given back (0.238)
ck_consumes(id(F), I) :- ck_deleter(F, I, _), !.   % the call operator of a smart pointer's deleter (1.6.294)
ck_consumes(id(F), 2) :- ck_own_dealloc(F, _), !.   % ... and one of the program's own allocator class (1.6.214, ck_own_deallocs/1)
ck_consumes(id(F), I) :- ccl_declared(F, T), ck_fn_params(T, Ps), ccl_nth(I, Ps, param(PT, _)), ck_own_type(PT).
ck_consumes(params(Ps), I) :- ccl_nth(I, Ps, param(PT, _)), ck_own_type(PT).
%% (<mm_malloc.h>'s _mm_malloc is new memory and _mm_free frees it, 1.6.214: `plain pointer not consumed' was said of a program
%% that frees it)
%% A C LIBRARY FUNCTION THAT CLOSES WHAT ITS FIRST ARGUMENT HOLDS FREES IT (C17 7.21.5.1; POSIX's closedir, pclose, dlclose,
%% freelocale and iconv_close; 1.6.83): `fclose' alone did, and `DIR *d = opendir("."); ... closedir(d);' was `plain
%% pointer not consumed: 'd'', as was each handle that dlopen, popen, newlocale and iconv_open answer and its closer took
ck_lib_closer(F) :- memberchk(F, ['_mm_free', catclose, fts_close, fts64_close, if_freenameindex, sem_close, '__sched_cpufree', fclose, closedir, pclose, dlclose, freelocale, iconv_close, endmntent, munmap, shmdt, freeaddrinfo, freeifaddrs, regfree, globfree, globfree64, wordfree]).   % freeaddrinfo, freeifaddrs, regfree, globfree and wordfree (1.6.128)   % munmap and shmdt (1.6.97)
%% `own(fn)' AT AN OWNER'S DECLARATION NAMES ITS RELEASE (1.6.138; the owner's decision of 2026-12-14): the owner's type
%% holds `release(fn)' beside `own' (library(ccl_syntax)'s ccl_specs/10). A call of fn consumes the owner as free does
%% (ck_consumes_arg/3), and the lowering's store over an element, its drain and its drop call fn where they called free
%% (ir_release_calls/3); a free or another closer of such an owner is refused, `release_other', and an owner whose
%% release is not a function of the unit that takes a pointer is refused at its declaration, `release_unknown'
%% WHAT A SMART POINTER HANDS ITS DELETER IS THE DELETER'S TO FREE (1.6.294; [unique.ptr.single.dtor]/1, [util.smartptr.shared.dest]/1): `struct FC { void operator()(FILE *f) const { if (f) fclose(f); } };' of a
%% std::unique_ptr<FILE, FC>, a closure and a function that a std::shared_ptr takes were `a borrow consumed: 'f'', where the pointer comes from its owner. '$ck_deleters' has each of the program's functions that is such a
%% deleter's, with the parameter that its body frees; a call of it by the program gives the memory away as a free does
ck_deleter(F, I, N) :- nb_current('$ck_deleters', Ds), Ds \== [], atom(F), memberchk(F-I-N, Ds).
ck_deleters(Units) :- nb_setval('$ck_deleters', []), ccl_lang(cpp), catch(( '$cpp_inst'(_, inst(Sp, _)), memberchk(Sp, [unique_ptr, '__shared_ptr_pointer']) ), _, fail), !,
    findall(D, ck_deleter_class(D), Ds0), sort(Ds0, Ds), findall(G, ( ck_unit_item(Units, function(_, _, _, _, _, _, B0)), ck_sub_term(call(id(K), [_, _|As]), B0), atom(K), ck_deleter_taker(K), member(A, As), ck_deleter_name(A, G) ), Gs0), sort(Gs0, Gs),
    findall(F-I-N, ( ck_unit_item(Units, function(_, _, _, F, Ps, _, B)), atom(F), ( memberchk(F, Gs) -> true ; member(D, Ds), atom_concat(D, '.op.call.', Pre), sub_atom(F, 0, _, _, Pre) -> true ), \+ ck_library_fn(F),
        nth1(I, Ps, P), ( P = param(PT, N) ; P = param(PT, N, _) ), N \== this, ck_is_pointer_type(PT), \+ ck_own_type(PT), ck_frees_name(B, N) ), L0),
    findall(F1-1-N1, ( member(D1, Ds), atom_concat(D1, '.op.call.', Pre1), member(F0-_-_, L0), sub_atom(F0, 0, _, _, Pre1), atom_concat(D1, '.fn', F1), ck_unit_item(Units, function(_, _, _, F2, [P1|_], _, _)), F2 == F1, arg(2, P1, N1) ), L1), append(L0, L1, L), nb_setval('$ck_deleters', L).
ck_deleters(_).
ck_deleter_class(D) :- '$cpp_inst'(_, inst(Sp, [_, base(_, [typedef(D)])|_])), memberchk(Sp, [unique_ptr, '__shared_ptr_pointer']), atom(D), \+ ck_library_class(D).
ck_deleter_taker(K) :- ( sub_atom(K, 0, _, _, 'unique_ptr.') ; sub_atom(K, 0, _, _, 'shared_ptr.') ), !.
ck_deleter_name(A0, G) :- nonvar(A0), ck_strip_casts(A0, A), ( A = id(G) ; A = addr(id(G)) ), atom(G), catch(ccl_gdeclared(G, fn(_, _, _)), _, fail).
ck_frees_name(B, N) :- ck_sub_term(dealloc(_, _, X), B), nonvar(X), ck_strip_casts(X, id(N0)), N0 == N, !.
ck_frees_name(B, N) :- ck_sub_term(call(id(G), As), B), atom(G), nth1(I, As, A), nonvar(A), ck_strip_casts(A, id(N0)), N0 == N, ( G == free ; I == 1, ck_lib_closer(G) ; ck_lib_deallocate(G, I) ; I == 2, ck_own_dealloc(G, _) ), !.
ck_consumes_arg(Callee, I, _) :- ck_consumes(Callee, I), !.
ck_consumes_arg(id(F), 1, A) :- atom(F), ck_release_of(A, F).
ck_release_of(A, R) :- ck_strip_move(A, A0), catch(ccl_type_of(A0, T), _, fail), T \== unknown, ck_release_type(T, R).
ck_release_type(T, R) :- catch(ccl_resolve_type(T, ptr(_, B)), _, fail), nonvar(B), B = base(Q, _), is_list(Q), memberchk(release(R0), Q), !, R = R0.
%% ... a free, a closer or a deallocation of an owner that another function releases
ck_release_fits(id(F), A, Form) :- atom(F), ck_release_of(A, R), R \== F, ( F == free ; ck_lib_closer(F) ; ck_lib_deallocate(F, _) ), !,
    ck_strip_move(A, A0), ( ck_path(A0, K) -> true ; ck_own_elem(A0, K) -> true ; K = A0 ), ck_fail(release_other(R, F), K, Form).
ck_release_fits(_, _, _).
%% ... and a release that names no function of one pointer parameter that the unit declares
ck_release_known(T, N, Form) :- ck_release_type0(T, R), !,
    (   catch(ccl_declared(R, FT), _, fail), catch(ccl_resolve_type(FT, fn(_, [param(PT, _)|_], _)), _, fail), catch(ccl_resolve_type(PT, ptr(_, _)), _, fail) -> true
    ;   ck_fail(release_unknown(R), N, Form) ).
ck_release_known(_, _, _).
ck_release_type0(T, R) :- ck_release_type(T, R), !.
ck_release_type0(T, R) :- catch(ccl_resolve_type(T, arr(_, ET)), _, fail), ck_release_type0(ET, R).
%% ---- THE DEFER RULE (0.237; the owner's decision, from 0.221's record) -----------------------------------------------
%% In C++ an owner live where a call that may throw is made, outside every `try' of its function, is freed by a defer
%% that the unwinding runs, or the program is refused, `owner_across_throw': the unwinding leaves the function through
%% the defers and the destructors of the scopes it leaves -- the exits a `return' takes (ck_exit_all/2) -- and an owner
%% none of them frees leaks, as a raw pointer does in C++. It asks where the program throws (`$cpp_throws'), an owner
%% live or partial. A callee that cannot throw asks nothing: one the lowering calls plainly (ir_nothrow_callee/1:
%% noexcept, a destructor, a deallocation), one whose type is noexcept, and a function of the C library, which reports
%% no error by a throw ([res.on.exception.handling]/2) but `qsort' and `bsearch', which call the program's function. A
%% `throw' and a `throw;' ask as a call that throws. Inside a `try' its handler is entered from the call
%% (ck_try_note/1). The state is the one after the call's arguments: an owner the call takes is the callee's. The walk
%% of the defers writes what a walk writes; it is put back after it (ck_walk_snapshot/1)
ck_throw_point(F, St) :- ccl_lang(cpp), St = st(_), nb_current('$ck_trys', [_|_]), \+ nb_current('$ck_unwinding', yes), !, ( ck_may_throw(F) -> ck_try_note(St) ; true ).   % in a try, its handlers are entered from here
ck_throw_point(F, St) :- ccl_lang(cpp), nb_current('$cpp_throws', yes), St = st(_), nb_current('$ck_trys', []), \+ nb_current('$ck_unwinding', yes), ck_live_owner(St), ck_may_throw(F), \+ ( nb_getval('$ck_fn', Fn), atom(Fn), catch(ir_nothrow_callee(Fn), _, fail) ), !, ck_unwind(F, St).
ck_throw_point(_, _).   % ... and a defer's own calls on that path make none: a throw out of a destructor while one unwinds is std::terminate
%% ... where an object the call constructs holds nothing yet: its own fields as they were before the call (a constructor
%% that throws destroys what it built, [except.ctor]/3; its object's destructor is no defer before it returns)
ck_throw_point(F, Args, St0, St1) :- ( ( ck_live_owner(St1) ; nb_current('$ck_trys', [_|_]) ) -> ck_fresh_args(Args, F, 1, St0, St1, StT), ck_throw_point(F, StT) ; true ).
ck_fresh_args([], _, _, _, St, St).
ck_fresh_args([A|As], F, I, St0, St1, St) :-
    ( ck_fresh_param(F, I), ck_arg_base(A, K), ck_own_under(St1, K, Fs), Fs \== [] -> ck_restore_keys(Fs, St0, St1, St2) ; St2 = St1 ),
    I1 is I + 1, ck_fresh_args(As, F, I1, St0, St2, St).
ck_restore_keys([], _, St, St).
ck_restore_keys([K|Ks], St0, St1, St) :- ( ck_state(St0, K, S) -> ck_set(St1, K, S, St2) ; St2 = St1 ), ck_restore_keys(Ks, St0, St2, St).
ck_may_throw(throw) :- !.
ck_may_throw(id(free)) :- !, fail.   % the check's own spelling of a delete's deallocation
ck_may_throw(id(N)) :- memberchk(N, ['_ZnwmRKSt9nothrow_t', '_ZnamRKSt9nothrow_t', '_ZnwmSt11align_val_tRKSt9nothrow_t', '_ZnamSt11align_val_tRKSt9nothrow_t']), !, fail.   % `new (std::nothrow) T' (1.6.214; [new.delete.single]/5): two in a row were `owner live where a call may throw'
ck_may_throw(id(N)) :- atom(N), sub_atom(N, 0, _, _, '__builtin_'), N \== '__builtin_operator_new', !, fail.   % clang's builtins throw nothing (1.6.218): `va_end(ap)' after a vasprintf that stored its string through the function's out-parameter was `owner live where a call may throw'
ck_may_throw(id(N)) :- atom(N), ( catch(ir_nothrow_callee(N), _, fail) -> true ; ck_c_library_quiet(N) -> true ; catch(cpp_nx_lazy_holds(N), _, fail) -> true ; ck_copy_quiet(N) ), !, fail.
ck_may_throw(F) :- \+ ( catch(ccl_type_of(F, T), _, fail), ccl_resolve_type(T, RT), ( RT = ptr(_, fn(_, _, Q)) ; RT = fn(_, _, Q) ), nonvar(Q), Q = q(_, Qs), memberchk(noexcept, Qs) ).
%% an implicit copy or assignment of a class whose members' throw nothing ([except.spec]/11; 1.6.214): `R x = t->r;' over a struct that holds a std::string, an owner t live, leaked t where
%% the copy throws, with no word, and `R x = std::move(t->r);' leaks none
ck_copy_quiet(F) :- catch('$cpp_implicit_copy'(C, Kd, F), _, fail), !, ( Kd == copy -> K = ref ; K = rref ), catch(cpp_nothrow_copy(C, K), _, fail), !.
ck_copy_quiet(F) :- catch('$cpp_implicit_assign'(C, Kd, F), _, fail), ( Kd == copy -> K = ref ; K = rref ), catch(cpp_nothrow_assign_c(C, K), _, fail), !.
ck_c_library_quiet(N) :- catch(cpp_header_c_name(N), _, fail), \+ memberchk(N, [qsort, bsearch]).
ck_unwind(F, StA) :- ck_temps_unwound(StA, St), nb_getval('$ck_line', L), ck_walk_snapshot(Snap), nb_getval('$ck_loops', Lps), nb_setval('$ck_unwinding', yes),
    ( nb_current('$ck_replaced', Rs) -> true ; Rs = [] ),   % the unwinding path's destructors end keys that a call's note names (ck_note_replaced/1): the path that goes on keeps its notes (0.272)
    ( catch(ck_exit_all(St, unwind), E, true) -> true ; true ),
    nb_setval('$ck_replaced', Rs),
    nb_setval('$ck_unwinding', no), nb_setval('$ck_loops', Lps), ck_walk_restore(Snap), nb_setval('$ck_line', L),
    ( nonvar(E), E = error(ownership(owner_leaked, N, _), _) -> ck_throw_form(F, Form), ck_fail(owner_across_throw, N, Form) ; true ).
%% A STATEMENT'S TEMPORARY IS DESTROYED ON UNWINDING, by the cleanup that stands beside it (0.207; 1.6.214): `make(4).sum()' over a class that holds
%% an instance's object was `owner live where a call may throw, and no defer frees it: 'a temporary''
ck_temps_unwound(St0, St) :- nb_current('$ck_ehc', Ns), Ns = [_|_], !, findall(K, ( member(N, Ns), ck_object_key(St0, N, K, _) ), Ks), ck_set_all(St0, Ks, moved, St).
ck_temps_unwound(St, St).
ck_object_key(st(Frs), N, K, S) :- atom_concat(N, '.', P), member(fr(Os, _), Frs), member(K-S, Os), atom(K), ( K == N -> true ; sub_atom(K, 0, _, _, P) ).
%% ... it holds nothing until its flag is set, and its statement's end destroys what it holds
ck_temp_cleaned(block([S]), How, St0, St) :- ck_temp_destroyed(S, N), !, ( nb_current('$ck_ehc', L0) -> true ; L0 = [] ),
    (   How == on -> nb_setval('$ck_ehc', [N|L0]), findall(K, ck_object_key(St0, N, K, unset), Ks), ck_set_all(St0, Ks, null, St)
    ;   ( selectchk(N, L0, L) -> true ; L = L0 ), nb_setval('$ck_ehc', L), St = St0 ).
ck_temp_cleaned(_, _, St, St).
ck_temp_destroyed(if(_, id(F), S, none), N) :- atom(F), sub_atom(F, 0, _, _, '$tf'), ( S = expr(_, C) -> true ; S = block(Ss), member(expr(_, C), Ss) ), C = call(id(_), [addr(id(N))]), atom(N), !.
ck_throw_form(throw, throw) :- !.
ck_throw_form(id(N), call(N)) :- !.
ck_throw_form(F, call(F)).
ck_live_owner(st(Frs)) :- member(fr(Os, _), Frs), member(_-S, Os), ( S == live ; S == partial ), !.
%% ... BUT ONE DECLARED `noexcept(false)' (1.6.155; [except.spec]/8, [expr.delete]/7): its throw leaves the delete-expression after
%% the block is given back, so the owners live then are asked, as at any call that may throw; `delete t' over `~T() noexcept(false)'
%% made none, and an owner live beside it leaked unseen. The program's classes, by cpp_dtor_nothrow/1
ck_dtor_throw_point(D, St) :- ccl_lang(cpp), nonvar(D), D = call(id(DN), _), atom(DN), ck_dtor_class(DN, C), \+ cpp_lib_class(C), \+ cpp_dtor_nothrow(C), !, ( nb_current('$ck_trys', [_|_]) -> ck_try_note(St) ; true ),
    ( nb_current('$cpp_throws', yes), St = st(_), nb_current('$ck_trys', []), \+ nb_current('$ck_unwinding', yes), ck_live_owner(St) -> ck_unwind(id(DN), St) ; true ).
ck_dtor_throw_point(_, _).
ck_dtor_class(DN, C) :- ( sub_atom(DN, B, _, 0, '.dtor.0') ; sub_atom(DN, B, _, 0, '.dtor_del.0') ), !, sub_atom(DN, 0, B, _, C).
%% a delete's destructor makes no throw point: a destructor does not throw ([except.spec]/8), through the table too
ck_quiet(G) :- ( nb_current('$ck_unwinding', U) -> true ; U = no ), nb_setval('$ck_unwinding', yes),
    ( catch(G, E, true) -> R = ok ; R = failed ), nb_setval('$ck_unwinding', U), R == ok, ( var(E) -> true ; throw(E) ).
%% ---- AN ALLOCATOR'S BLOCK IS FRESH MEMORY (0.238) ----------------------------------------------------------------------
%% `std::allocator<T>::allocate(n)' and `std::allocator_traits<A>::allocate(a, n)' ([allocator.members]/4,
%% [allocator.traits.members]/1) answer storage the program holds until `deallocate' gives it back ([allocator.members]/9):
%% an own pointer may hold it, and a plain one must give it back (`unconsumed'); `deallocate(p, n)' takes p as a free
%% does (ck_consumes/2), its own fields consumed first, and the allocator holds nothing it is handed back
%% (ck_lib_no_store/1). It was a borrow of the allocator (0.91, 0.117): a block never given back, or given back twice,
%% was accepted, and an own pointer could not hold one (`borrow_stored'). The member's own name and its class's: the
%% member's function `allocator.T.allocate.size_t', the static one `allocator_traits.A.allocate. ...', whose block is
%% its third argument after the null `this' and the allocator
ck_lib_allocate(F) :- atom(F), ck_lib_alloc_member(F, allocate), cpp_library_function(F).
ck_lib_deallocate(F, I) :- atom(F), ck_lib_alloc_member(F, deallocate), cpp_library_function(F), ( sub_atom(F, 0, _, _, 'allocator_traits.') -> I = 3 ; I = 2 ).
ck_lib_deallocate(F, 2) :- ck_pool_member(F, takes).
ck_lib_alloc_member(F, M) :- ( sub_atom(F, 0, _, _, 'allocator.') ; sub_atom(F, 0, _, _, 'allocator_traits.') ), atomic_list_concat(['.', M, '.'], Wd), sub_atom(F, _, _, _, Wd), !.
%% ... AND A MEMORY RESOURCE'S BLOCK IS THE RESOURCE'S (1.6.214; [mem.res.public], [mem.poly.allocator.mem]): `std::pmr::polymorphic_allocator<int> al(r); int *p = al.allocate(4); return p;' was `a borrow
%% leaves the function: 'p' in borrowed_from(al)', where the block is r's, which the caller keeps; a block of new_delete_resource() that is never given back was built, a leak, and so was a read
%% after `r.deallocate(p, 16)'. The resource is told by what the allocator was made of and what a pointer to one was given: new_delete_resource()'s block is new memory, which deallocate
%% frees; a parameter's is a borrow of the parameter, a local monotonic buffer's one of the buffer; any other's, get_default_resource()'s, nobody's. A block given back is freed, whoever's it was
ck_pool_member(F, K) :- atom(F), ( sub_atom(F, 0, _, _, 'polymorphic_allocator.') ; sub_atom(F, 0, _, _, 'memory_resource.') ), cpp_library_function(F),
    member(M-K, ['.allocate.'-gives, '.allocate_bytes.'-gives, '.allocate_object.'-gives, '.new_object.'-gives, '.deallocate.'-takes, '.deallocate_bytes.'-takes, '.deallocate_object.'-takes, '.delete_object.'-takes]), sub_atom(F, _, _, _, M), !.
%% the resource of an allocator, of a pointer to one or of the object itself: new, static, or at(V), the local or the parameter that it is
ck_pool_of(E, _, _) :- var(E), !, fail.
ck_pool_of(addr(deref(E)), K, R) :- !, ck_pool_of(E, K, R).
ck_pool_of(addr(E), K, R) :- !, ck_path_root(E, V), nb_getval('$ck_body0', B),
    (   K > 0, E = id(V), \+ ck_is_param(V), ck_sub_term(X, B), nonvar(X), X = call(id(F), [A|As]), A == addr(id(V)), atom(F), atom_concat('polymorphic_allocator.', _, F), ck_pool_ctor(F)
    ->  K1 is K - 1, ( As = [A1|_] -> ck_pool_of(A1, K1, R) ; R = static )
    ;   R = at(V) ).
ck_pool_of(cast(_, E), K, R) :- !, ck_pool_of(E, K, R).
ck_pool_of(call(id(F), As), _, R) :- atom(F), !, ( sub_atom(F, _, _, _, new_delete_resource) -> R = new ; As == [] -> R = static ; ck_borrows_from(call(id(F), As), st([]), P), R = at(P) ).
ck_pool_of(id(V), K, R) :- atom(V), nb_getval('$ck_body0', B), ( K > 0, \+ ck_is_param(V), \+ ck_is_ref(V), findall(W, ck_ptr_write(B, V, W), [W1]), W1 \== '$other' -> K1 is K - 1, ck_pool_of(W1, K1, R) ; ck_is_param(V) -> R = at(V) ; R = static ).
%% what is given back is a resource's block, borrowed of a resource: a plain parameter, a plain slot and an array are none, as free takes none --
%% `static void give(std::pmr::memory_resource *r, int *p) { r->deallocate(p, 16); }' was built, and two calls of it freed one block twice
ck_pool_block(_, static(F)) :- !, ck_pool_member(F, gives).
ck_pool_block(A, P) :- atom(P), \+ ck_path_root(A, P), catch(ccl_type_of(id(P), T0), _, fail), T0 \== unknown, ccl_unref(T0, T1), catch(ccl_resolve_type(T1, T2), _, fail),
    ( T2 = ptr(_, T3) -> catch(ccl_resolve_type(T3, T4), _, fail) ; T4 = T2 ), T4 = base(_, [struct(N, _)]), atom(N), ck_lib_derived(N, 16), !.
ck_lib_derived(N, _) :- ck_library_class(N), !.
ck_lib_derived(N, K) :- K > 0, K1 is K - 1, ( catch(cpp_base_scope(N, B), _, fail) ; catch('$cpp_base_slot'(N, B, _), _, fail) ; catch(cpp_class_l(N, cls(B, _, _, _, _)), _, fail) ), atom(B), B \== none, ck_lib_derived(B, K1), !.
%% THE PROGRAM'S OWN ALLOCATOR CLASS AND ITS OWN MEMORY RESOURCE (1.6.214; [allocator.requirements.general], [mem.res.private]): `T *allocate(std::size_t n) {
%% return static_cast<T *>(::operator new(n * sizeof(T))); }' and `void deallocate(T *p, std::size_t) { ::operator delete(p); }' are a pair: the block that
%% the second is given is the first's. The body was `a borrow consumed: 'p'', and a caller's `a.deallocate(q, 3)' left q `not consumed'. Where the first's
%% body asks for new memory, the second's p is new memory at the entry, which every road gives back, and a call of it frees its argument ('$ck_own_deallocs',
%% F-P); where it does not -- an arena's, whose block is a part of the object --, nothing is told, and a free of p is refused as before. A do_deallocate of a
%% class of the library's memory_resource is the same, which the library alone calls
ck_own_deallocs(Units) :- ccl_lang(cpp), !,
    findall(F-P, ( ck_unit_item(Units, function(_, _, _, F, [_, param(PT, P)|_], _, B)), atom(F), atom(P), P \== anon, B \== none, member(DW-AW, ['.deallocate.'-'.allocate.', '.do_deallocate.'-'.do_allocate.']),
                   once(sub_atom(F, B0, _, _, DW)), \+ ck_library_fn(F), \+ ck_own_type(PT), ck_is_pointer_type(PT), sub_atom(F, 0, B0, _, C), atom_concat(C, AW, CA),
                   once(( ck_unit_item(Units, function(_, _, _, G, _, _, GB)), atom(G), sub_atom(G, 0, _, _, CA), GB \== none, ck_sub_term(X, GB), ck_asks_memory(X) )) ), Ds),
    nb_setval('$ck_own_deallocs', Ds).
ck_own_deallocs(_) :- nb_setval('$ck_own_deallocs', []).
ck_asks_memory(X) :- nonvar(X), X = call(id(G), _), atom(G), ( ck_allocator(G) ; ck_lib_allocation(G) ; ck_lib_allocate(G) ; ck_pool_member(G, gives) ), !.
ck_own_dealloc(F, P) :- atom(F), nb_current('$ck_own_deallocs', Ds), Ds \== [], memberchk(F-P, Ds).
%% a constructor's name holds its class's twice, `polymorphic_allocator.int.polymorphic_allocator.int.memory_resource_p'
ck_pool_ctor(F) :- atom_concat('polymorphic_allocator.', R, F), sub_atom(R, _, _, _, '.polymorphic_allocator.'), !.

%% ---- a name that two blocks of a function declare ------------------------------------------------------------------------
%% THE SAFE PART KNOWS A LOCAL BY ITS NAME, and what it asks of a whole body -- a reference, a pointer that holds another's
%% very value, an array whose address is taken -- it asks of the name: `{ int t[3]; ... } { int *t = malloc(8); int *q = t;
%% free(q); }' was `a borrow consumed: 'q'', and `(A *)&a' of an object after two blocks that each had a reference `a' was
%% `plain pointer not consumed'. A function that is refused is walked again with a name of its own for each later
%% declaration of a name (C17 6.2.1/4, [basic.scope.block]), and it is right where that walk refuses nothing; else its
%% first words stand. A function that a block declares keeps its name (1.6.262)
ck_walked(L, Ret, Name, Ps, Body) :- nb_getval('$ccl_scope', S0), length(S0, D), ( nb_current('$ir_pend', Es0) -> true ; Es0 = [] ),
    ( catch(\+ \+ ck_function(L, Ret, Name, Ps, Body), E, true) -> Ok = yes ; Ok = no ),
    (   var(E) -> Ok == yes
    ;   E = error(ownership(_, _, _), _), ( nb_current('$ir_pend', Es) -> Es == Es0 ; true ), ck_scope_back(D),   % (a body whose form has errors is walked once: they wait already, 1.6.263)
        ck_names_apart(Ps, Body, Body1)
    ->  ( catch(\+ \+ ck_function(L, Ret, Name, Ps, Body1), _, fail) -> true ; ck_scope_back(D), throw(E) )
    ;   throw(E) ).
ck_names_apart(Ps, Body, Body1) :- ck_param_names(Ps, PNs), findall(N, ( ck_sub_term(X0, Body), nonvar(X0), ck_na_kept(X0, N) ), Ks0), sort(Ks0, Ks), append(PNs, Ks, Seen), nb_setval('$ck_na_seen', Seen), nb_setval('$ck_na_new', []), ck_na(Body, [], Body1, _), nb_getval('$ck_na_new', New), New \== [].
%% the names that stay as they are, so that each other declaration of one takes a new one: a function's and the file's
ck_na_kept(var(N, T, _), N) :- atom(N), ( nonvar(T), T = fn(_, _, _) -> true ; catch(ccl_declared(N, _), _, fail) -> true ).
%% ck_na(T, Env, T1, Env1): T with the names of Env, and the names that hold after it. A list's declarations hold in what
%% follows them, a statement's end with it
ck_na(T, Env, T, Env) :- \+ compound(T), !.
ck_na(id(N), Env, id(N1), Env) :- !, ( memberchk(N-N0, Env) -> N1 = N0 ; N1 = N ).
ck_na(tie(N), Env, tie(N1), Env) :- !, ( memberchk(N-N0, Env) -> N1 = N0 ; N1 = N ).
ck_na([X|Xs], Env, [X1|Xs1], Env2) :- !, ck_na(X, Env, X1, Env1), ck_na(Xs, Env1, Xs1, Env2).
ck_na(declaration(L, Sto, Base, Vs), Env, declaration(L, Sto, Base1, Vs1), Env1) :- !, ck_na(Base, Env, Base1, _), ck_na_vars(Vs, Env, Vs1, Env1).
ck_na(decl(Base, Vs), Env, decl(Base1, Vs1), Env1) :- is_list(Vs), !, ck_na(Base, Env, Base1, _), ck_na_vars(Vs, Env, Vs1, Env1).
ck_na('$splice'(Is), Env, '$splice'(Is1), Env1) :- !, ck_na(Is, Env, Is1, Env1).
ck_na(label(L, N, S), Env, label(L, N, S1), Env1) :- !, ck_na(S, Env, S1, Env1).
ck_na(for(L, I, C, St, S), Env, for(L, I1, C1, St1, S1), Env) :- !, ck_na([I, C, St, S], Env, [I1, C1, St1, S1], _).
ck_na(catch(K, T, N, B), Env, catch(K, T, N, B1), Env) :- !, ck_na(B, [N-N|Env], B1, _).
ck_na(T, Env, T1, Env) :- T =.. [F|As], ck_na_each(As, Env, As1), T1 =.. [F|As1].
ck_na_each([], _, []).
ck_na_each([A|As], Env, [A1|As1]) :- ck_na(A, Env, A1, _), ck_na_each(As, Env, As1).
ck_na_vars([], Env, [], Env).
ck_na_vars([var(N, T, I)|Vs], Env, [var(N1, T1, I1)|Vs1], Env2) :- ck_na_name(N, T, N1), ck_na(T, Env, T1, _), Env1 = [N-N1|Env], ck_na(I, Env1, I1, _), ck_na_vars(Vs, Env1, Vs1, Env2).
ck_na_name(N, T, N1) :- nb_getval('$ck_na_seen', Ss),
    (   memberchk(N, Ss), atom(N), T \= fn(_, _, _), \+ sub_atom(N, 0, _, _, '$')
    ->  nb_getval('$ck_na_new', New), length(New, K), atomic_list_concat([N, '$~', K], N1), nb_setval('$ck_na_new', [N|New])
    ;   N1 = N, nb_setval('$ck_na_seen', [N|Ss]) ).
