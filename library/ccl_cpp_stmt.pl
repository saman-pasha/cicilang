%% ccl_cpp_stmt.pl -- statements, the scopes kept: temporaries and their full expressions, coroutines, exceptions,
%% the range-for and the structured bindings, conversion functions, local classes and usings, the named return value,
%% local statics and arrays, aggregates' items and braced arguments. A part of the C++ desugaring that ccl_cpp.pl
%% loads (0.223): its rules as they stood there, in their order.

%% ---- statements, the scopes kept -------------------------------------------------
%% A TEMPORARY DIES AT THE END OF ITS FULL EXPRESSION (C++'s rule), and the full expression here is the STATEMENT.
%% A temporary of a class with a DESTRUCTOR is declared in a block wrapped around the statement and destroyed by a
%% call after it -- `v.push_back(Tag(1))' constructed the temporary and left it alive for good, and a class holding
%% an owner leaked one buffer per call.
cpp_stmt(Ctx, S, Out) :- cpp_rc_walks, !, cpp_rc_stmt(Ctx, S, Out).   % an error of the statement noted, the walk goes on (1.6.196, ccl_recover.pl)
cpp_stmt(Ctx, S, Out) :-
    ( compound(S), arg(1, S, SL), integer(SL), SL > 0 -> nb_setval('$cpp_line', SL) ; true ),   % the line a refusal made inside the statement's expressions is reported at (0.117; the access control)
    cpp_block_check(S), ccl_global('$cpp_temps', Outer, none), nb_setval('$cpp_temps', []),
    (   catch(cpp_stmt_(Ctx, S, S1), E, (nb_setval('$cpp_temps', Outer), throw(E)))
    ->  nb_getval('$cpp_temps', Ts0), nb_setval('$cpp_temps', Outer), cpp_consteval_values(S, S1), cpp_temps_named(Ts0, S1, Ts)
    ;   nb_setval('$cpp_temps', Outer), fail ),
    ( Ts == [] -> Out = S1 ; cpp_cond_flags(Ts, S1, S2, Ts1), cpp_temps_built_order(Ts1, S2, Ts2), cpp_temp_scope(S, Ts2, S2, Out) ),   % EVERY TEMPORARY FLAGGED WHERE IT IS BUILT (0.207), as a conditional operand's (cpp_cond_branch/4): its destruction asks the flag, on unwinding too, and comes in the reverse of the order they were built
    ( ccl_global('$cpp_in_lib', no, no) -> cpp_trace(stmt_out(Out)) ; true ).   % under the trace, the program's own statements as they come out
%% AN EXPRESSION OR A DECLARATION ends where its full expression ends, and the destructors are plain calls after
%% it: C++'s point of destruction, exactly. ANY OTHER statement holds statements of its own, past which an early
%% exit would walk, so its temporaries are destroyed by a DEFER at the end of a block wrapped around it -- which a
%% `return' needs in any case, the defers running after its value is computed. The temporaries are newest first:
%% declared in construction order, destroyed in the reverse, as C++ has it. A STRUCTURED BINDING IS A DECLARATION (1.6.214): `auto [it, ok] = m.insert({"a", 9});' over a map of strings, whose
%% initializer makes a temporary with a destructor, stood in a block of its own, and `it' and `ok' were `use of undeclared identifier' after it, in every version
cpp_temp_scope(S0, Ts, S, '$splice'(Js)) :- ( S0 = expr(_, _) ; S0 = declaration(_, _, _, _) ; S0 = bindings(_, _, _, _) ), !,
    reverse(Ts, Order), cpp_temp_scope_parts(Order, Ts, Pre, Post), ( S = '$splice'(Is) -> true ; Is = [S] ), append([Pre, Is, Post], Js).
cpp_temp_scope(_, Ts, S, block(Js)) :- reverse(Ts, Order), cpp_temp_decls(Order, Ds),
    findall(defer(0, [], block([C])), (member(X, Order), cpp_temp_dtor(X, C)), Fs), append(Ds, Fs, Pre), append(Pre, [S], Js).
cpp_temp_scope_parts(Order, Ts, Pre, Post) :- cpp_temp_decls(Order, Ds), findall(C, (member(X, Ts), cpp_temp_end(X, C)), Cs),
    findall(eh_cleanup(0, block([C])), ( member(X, Order), cpp_temp_flagged(X), cpp_temp_dtor(X, C) ), Es),
    findall(eh_drop(0, block([C])), ( member(X, Ts), cpp_temp_flagged(X), cpp_temp_dtor(X, C) ), Xs), append(Ds, Es, Pre), append(Cs, Xs, Post).
%% ... A FLAGGED TEMPORARY OF AN EXPRESSION OR A DECLARATION IS DESTROYED ON UNWINDING TOO, where it was built (0.207): an
%% unwinding-only cleanup that asks its flag (the lowering's eh_only) runs while the statement does, dropped at its end
%% (`eh_drop'), and the statement's own end clears the flag before the destructor runs, so a destructor that throws is not run
%% again by the cleanup. The callee destroyed a by-value parameter on unwinding before (cpp_byval_arg/3); a temporary bound to a
%% reference parameter was never destroyed by an exception.
cpp_temp_flagged(tmp(_, _, D)) :- nonvar(D), D = flag(_, _).
%% THE TEMPORARIES IN THE ORDER THEIR CONSTRUCTIONS END (0.207): each placed where the walked statement sets its flag, right after
%% its construction, in the evaluation's order -- the register is the order they were made in the desugaring, and a by-value
%% argument's copy is registered by the argument pass after the temporaries its later arguments made: `both(x, T(3), 4)' destroyed
%% the copy of x first, where clang destroys `T(3)' first. An unflagged one is placed where it is first named. Newest first.
cpp_temps_built_order(Ts, S, Ts1) :- cpp_ids_preorder(S, Ns, []),
    findall(K-T, ( member(T, Ts), T = tmp(N, _, D), ( nonvar(D), D = flag(F, _) -> M = F ; M = N ), ( nth0(K0, Ns, M) -> K = K0 ; K = -1 ) ), KTs0),
    keysort(KTs0, KTs), findall(T, member(_-T, KTs), Built), reverse(Built, Ts1).
cpp_ids_preorder(id(N), [N|R], R) :- atom(N), !.
cpp_ids_preorder(T, R0, R) :- compound(T), !, T =.. [_|As], cpp_ids_preorder_list(As, R0, R).
cpp_ids_preorder(_, R, R).
cpp_ids_preorder_list([], R, R).
cpp_ids_preorder_list([A|As], R0, R) :- cpp_ids_preorder(A, R0, R1), cpp_ids_preorder_list(As, R1, R).
%% A TEMPORARY THAT THE WALKED CODE DOES NOT NAME IS NONE OF ITS OWN (1.6.214): a walk whose result was thrown away -- a call's
%% argument typed, a constant tried -- registered it. `std::strlen((s + "x").c_str())' over a std::string destroyed eight such
%% objects that nothing had made, by the bytes that stood there: `free(): invalid pointer', built with no word
cpp_temps_named([], _, []) :- !.
cpp_temps_named(Ts0, S, Ts) :- cpp_ids_preorder(S, Ns, []), findall(T, ( member(T, Ts0), T = tmp(N, _, _), memberchk(N, Ns) ), Ts).
cpp_temp_end(tmp(N, T, flag(F, D)), if(0, id(F), block([expr(0, assign('=', id(F), int(0)))|Ss]), none)) :- !, cpp_temp_dtor(tmp(N, T, D), S), ( S = block(Ss) -> true ; Ss = [S] ).
cpp_temp_end(X, C) :- cpp_temp_dtor(X, C).
cpp_temp_decls(Ts, Ds) :- findall(D, ( member(tmp(N, T, Dt), Ts), ( D = declaration(0, none, T, [var(N, T, none)]) ; nonvar(Dt), Dt = flag(F, _), D = declaration(0, none, base([], [int]), [var(F, base([], [int]), int(0))]) ) ), Ds).   % a flagged temporary's flag declared 0 beside it (cpp_cond_branch, 0.201)
%% A TEMPORARY WHOSE VALUE INITIALIZES ANOTHER OBJECT of its own class is ELIDED, as C++17 guarantees: the object
%% it builds IS the by-value parameter or the result, and whoever holds it destroys it. Its declaration goes back
%% inside its own block and the statement lets it be -- destroyed at both ends, `v.push(Name("gamma"))' freed one
%% buffer twice and `return Counter(n)' counted a destruction that never happened.
cpp_temp_elide(E0, E) :- E0 = stmt_expr(block(Is0)), append(_, [expr(_, id(N))], Is0),
    nb_getval('$cpp_temps', Ts), cpp_temp_take(N, Ts, T, Fl, Ts1), !,
    nb_setval('$cpp_temps', Ts1), cpp_unflag(Fl, Is0, Is), E = stmt_expr(block([declaration(0, none, T, [var(N, T, none)])|Is])).
cpp_temp_elide(cond(C, A0, B0), cond(C, A, B)) :- cpp_elidable_arm(A0), cpp_elidable_arm(B0), !, cpp_temp_elide(A0, A), cpp_temp_elide(B0, B).   % A CONDITIONAL OF TWO PRVALUES IS ELIDED ARM BY ARM ([class.copy.elision]/1, [expr.cond]/7; 0.201): `T x = c ? T(1) : T(2);' -- the object built in place by the arm taken (the lowering's ir_init/3 of a conditional), where it was copied bitwise and both arms' temporaries destroyed, one never built
cpp_temp_elide(comma(I, X0), comma(I, X)) :- cpp_elidable_arm(X0), !, cpp_temp_elide(X0, X).   % ... and a comma's right value ([expr.comma]/1; 1.6.242): `T t = (g(), c ? T(1) : T(2));' destroyed the temporary and the object that its bytes had made, one buffer twice
cpp_temp_elide(E, E).
%% ... AN AGGREGATE'S ITEM THAT IS A TEMPORARY OF ITS MEMBER'S CLASS IS THE MEMBER (1.6.196; [dcl.init.aggr]/4.2): `S s{Q{7}, 8};'
cpp_items_elide(T, init(Is0), init(Is)) :- !, catch(ccl_resolve_type(T, RT), _, fail), ( RT = arr(_, ET) -> Ms = every(ET) ; ccl_members_of(RT, Ms0) -> ccl_initialized_members(Ms0, Ms) ; Ms = [] ),
    ( is_list(Ms), \+ ( member(item(D, _), Is0), D \== [] ), catch(ccl_elide_members(Ms, Is0, Sub, Rest), _, fail) -> append(Sub, Rest, Is1) ; Is1 = Is0 ), cpp_items_elide_(Is1, Ms, Is).
cpp_items_elide(T, V, V1) :- ( cpp_class_of_type(T, C), cpp_own_prvalue(V, C) -> cpp_temp_elide(V, V1) ; V1 = V ).
cpp_items_elide_([], _, []).
cpp_items_elide_([item(D, V)|Is], Ms, [item(D, V1)|Js]) :-
    (   Ms = every(MT) -> Ms1 = Ms ; D = [field(F)|_], Ms = [_|_], append(_, [member(MT, F, _)|Ms1], Ms) -> true ; Ms = [member(MT, _, _)|Ms1] -> true ; MT = none, Ms1 = Ms ),
    ( MT == none -> V1 = V ; cpp_items_elide(MT, V, V1) ), cpp_items_elide_(Is, Ms1, Js).
cpp_elidable_arm(stmt_expr(block(Is))) :- append(_, [expr(_, id(N))], Is), atom(N), nb_current('$cpp_temps', Ts), is_list(Ts), memberchk(tmp(N, _, _), Ts), !.
cpp_elidable_arm(E) :- cpp_called_value(E), !.
cpp_elidable_arm(cond(_, A, B)) :- cpp_elidable_arm(A), cpp_elidable_arm(B).
cpp_elidable_arm(comma(_, B)) :- cpp_elidable_arm(B).
cpp_temp_take(N, Ts, T, Ts1) :- cpp_temp_take(N, Ts, T, _, Ts1).
cpp_temp_take(N, [tmp(N, T, D)|Ts], T, Fl, Ts) :- !, ( nonvar(D), D = flag(F, _) -> Fl = F ; Fl = none ).   % ... and its cleanup flag, `none' where it has none (0.201)
cpp_temp_take(N, [X|Ts], T, Fl, [X|Rs]) :- cpp_temp_take(N, Ts, T, Fl, Rs).
%% a temporary taken out of the statement's register takes its flag's setting out of its block: the flag is declared
%% with the register's entries, and the setting left behind named nothing
cpp_unflag(none, Is, Is) :- !.
cpp_unflag(F, Is0, Is) :- cpp_del_flag(Is0, F, Is).
cpp_del_flag([], _, []).
cpp_del_flag([I|Is], F, Js) :- I = expr(_, assign('=', Id, int(1))), Id == id(F), !, cpp_del_flag(Is, F, Js).
cpp_del_flag([I|Is], F, [I|Js]) :- cpp_del_flag(Is, F, Js).
%% A TEMPORARY BUILT BY cpp_temporary, CONSTRUCTED AT A PLACE INSTEAD (0.121): its statement expression ends in the temporary's name, and the constructor call before it works on `addr(id(Tmp))'. The call over the place's
%% address is the same construction in its final home -- the temporary's own declaration and its entry in the statement's register of destructions (the place's owner destroys the object) are dropped. It fails for any
%% other form (a call returning the class), and where the temporary's name is used otherwise than by that address.
cpp_prvalue_in_place(stmt_expr(block(Is)), Place, block(Is2)) :-
    append(Pre, [expr(_, id(Tmp))], Is), atom(Tmp), sub_atom(Tmp, 0, _, _, '$tmp'),
    cpp_without_decl(Pre, Tmp, Pre1), \+ ( member(declaration(_, _, _, Vs), Pre1), memberchk(var(Tmp, _, _), Vs) ),
    cpp_subst_term(id(Tmp), Place, Pre1, Is1),   % its constructor's object, and an AGGREGATE's temporary built member by member over `$tmp' too (0.206): `Leaf{3, {}}' with a list member
    (   ccl_global('$cpp_temps', Ts, none), is_list(Ts), cpp_temp_take(Tmp, Ts, _, Fl, Ts1) -> nb_setval('$cpp_temps', Ts1), cpp_unflag(Fl, Is1, Is2a) ; Is2a = Is1 ), cpp_births(Is2a, Place, Is2).
%% ... the place given a call's value is born of it (1.6.196)
cpp_births([], _, []).
cpp_births([expr(L, assign('=', P, V))|Is], Place, [expr(L, born(P, V))|Js]) :- P == Place, ( cpp_called_value(V) ; V = cond(_, _, _) ), !, cpp_births(Is, Place, Js).
cpp_births([I|Is], Place, [I|Js]) :- cpp_births(Is, Place, Js).
cpp_without_decl([], _, []).
cpp_without_decl([declaration(_, _, _, [var(N, _, none)])|Is], N, Js) :- !, cpp_without_decl(Is, N, Js).
cpp_without_decl([I|Is], N, [I|Js]) :- cpp_without_decl(Is, N, Js).
cpp_mentions(T, S) :- T == S, !.
cpp_mentions(T, S) :- compound(T), T =.. [_|As], member(A, As), cpp_mentions(A, S), !.
cpp_temp_dtor(tmp(N, T, flag(F, D)), if(0, id(F), S, none)) :- !, cpp_temp_dtor(tmp(N, T, D), S).   % a flagged one where its flag is set (cpp_cond_branch, 0.201)
cpp_temp_dtor(tmp(_, _, stmts(Ds)), block(Ds)) :- !.   % an initializer_list's array of objects, element by element (cpp_init_list/4, 0.206)
cpp_temp_dtor(tmp(N, T, D), expr(0, call(id(D), [addr(id(N))]))) :- cpp_temp_access(T).
%% A LOOP'S CONDITION AND STEP ARE EVALUATED AT EVERY ITERATION, and so are their temporaries ([class.temporary]/4:
%% each dies at the end of its full expression; 0.112, refused as `temporary_in_a_loop_condition' since 0.62): an
%% expression whose walk registered temporaries becomes a statement expression of its own -- the temporaries declared,
%% the value kept in `$cv' (a condition's, after its contextual conversion to bool), the destructors run, the value
%% last -- so each evaluation builds and destroys its own. `while (std::string(p) != "end")'.
cpp_opt_expr_once(_, _, none, none) :- !.
cpp_opt_expr_once(Ctx, L, E, E1) :- cpp_expr_temps(cpp_discarded(Ctx), E, E0, Ts), ( Ts == [] -> E1 = E0 ; cpp_temps_around(L, Ts, E0, none, E1) ).
cpp_opt_cond_once(_, _, none, none) :- !.
cpp_opt_cond_once(Ctx, L, E, E1) :- cpp_cond_once(Ctx, L, E, E1).
cpp_expr_once(Ctx, L, E, E1) :- cpp_expr_temps(Ctx, E, E0, Ts), ( Ts == [] -> E1 = E0 ; cpp_temps_around(L, Ts, E0, none, E1) ).
cpp_cond_once(Ctx, L, E, E1) :- cpp_expr_temps('$cond'(Ctx), E, Eb, Ts), ( Ts == [] -> E1 = Eb ; cpp_temps_around(L, Ts, Eb, value, E1) ).
cpp_expr_temps(Ctx, E, E0, Ts) :- nb_getval('$cpp_temps', B), nb_setval('$cpp_temps', []),
    (   catch(cpp_expr_or_cond(Ctx, E, E0), X, (nb_setval('$cpp_temps', B), throw(X)))
    ->  nb_getval('$cpp_temps', Ts0), nb_setval('$cpp_temps', B), cpp_temps_named(Ts0, E0, Ts)
    ;   nb_setval('$cpp_temps', B), fail ).
cpp_expr_or_cond('$cond'(Ctx), E, Eb) :- !, cpp_full_expr(Ctx, E, E0), cpp_cond_bool(E0, Eb).   % a condition's conversion to bool is of its full-expression (1.6.214)
cpp_expr_or_cond('$switch'(L, Ctx), E, E1) :- !, cpp_full_expr(Ctx, E, E0), ( cpp_class_of_type_of(E0, C0) -> cpp_switch_value(L, C0, E0, E1) ; E1 = E0 ).   % ... and a switch's to its integer
cpp_expr_or_cond(Ctx, E, E0) :- cpp_full_expr(Ctx, E, E0).
cpp_temps_around(L, Ts0, E00, How, stmt_expr(block(Ss))) :-
    cpp_cond_flags(Ts0, E00, E0, Ts1), cpp_temps_built_order(Ts1, E0, Ts), reverse(Ts, Order), cpp_temp_scope_parts(Order, Ts, Ds, Cs),   % ... and on unwinding, as a statement's (1.6.196): `for (;; get(4), boom(i))' whose step threw destroyed nothing
    (   How == value
    ->  ( ccl_type_of(E0, VT), VT \== unknown -> true ; cpp_refuse(L, temporary_in_a_loop_condition) ), ccl_gensym('$cv', V), ccl_declare(V, VT),
        append(Ds, [declaration(L, none, VT, [var(V, VT, E0)])|Cs], S0), append(S0, [expr(L, id(V))], Ss)
    ;   append(Ds, [expr(L, E0)|Cs], Ss) ).
%% THE LAST EXPRESSION OF GNU'S STATEMENT EXPRESSION IS A FULL-EXPRESSION, AND ITS VALUE THE STATEMENT'S (1.6.214; GCC 6.1, [class.temporary]/4): `int i = ({ X(3).g(); });'
%% over an X with a destructor was `cannot initialize a variable of type 'int' with an rvalue of type 'void'', the destruction of X(3) its last statement. A prvalue of a class is the object itself
cpp_value_once(Ctx, _, E, E1) :- E = id(N), atom(N), sub_atom(N, 0, _, _, '$'), !, cpp_expr(Ctx, E, E1).   % (the desugaring's own)
cpp_value_once(Ctx, L, E, E1) :- cpp_expr_temps(Ctx, E, E0, Ts0), cpp_value_own(E0, Ts0, C, E2, Ts),
    (   C \== none -> T = base([], [typedef(C)]), ccl_gensym('$sv', V), ccl_declare(V, T), cpp_temps_built_order(Ts, E2, Ts1), reverse(Ts1, Order), cpp_temp_scope_parts(Order, Ts1, Ds, Cs), append(Ds, [declaration(L, none, T, [var(V, T, E2)])|Cs], S0), append(S0, [expr(L, id(V))], Ss), E1 = stmt_expr(block(Ss))
    ;   Ts == [] -> E1 = E2
    ;   catch(ccl_type_of(E2, VT), _, fail), VT \== unknown, \+ ccl_void_typed(VT) -> cpp_temps_around(L, Ts, E2, value, E1)
    ;   cpp_temps_back(Ts), E1 = E2 ).
%% ... an object of a class with a destructor or a copy constructor: a prvalue is it, an lvalue is copied
cpp_value_own(E0, Ts0, C, E, Ts) :- catch(cpp_class_of_type_of(E0, C), _, fail), ( cpp_dtor(C, _) -> true ; cpp_written_copy_ctor(C) ), nb_getval('$cpp_temps', B), nb_setval('$cpp_temps', Ts0),
    ( cpp_lvalue(E0), \+ ( E0 = stmt_expr(_) ) -> cpp_implicit_temp(base([], [typedef(C)]), C, E0, E9) ; E9 = E0 ), ( cpp_temp_elide(E9, E) -> true ; E = E9 ), nb_getval('$cpp_temps', Ts), nb_setval('$cpp_temps', B), !.
cpp_value_own(E, Ts, none, E, Ts).
cpp_promoted_object(V) :- atom(V), catch('$cpp_promoted'(_), _, fail), catch(ccl_type_of(id(V), T0), _, fail), T0 \== unknown, ccl_unref(T0, T), cpp_elem_class(T, C), '$cpp_promoted'(C), !.
%% THE CONDITION OF AN `if' IS A FULL-EXPRESSION ([intro.execution]/5, [stmt.pre]; 0.201): its temporaries die when its
%% evaluation ends, before a branch runs, as a loop's condition's do (cpp_cond_once); they were the whole statement's,
%% destroyed after the branch. A value the inference cannot type leaves them the statement's, as before.
cpp_if_cond(Ctx, L, C, C2) :- cpp_expr_temps('$cond'(Ctx), C, Cb, Ts),
    (   Ts == [] -> C2 = Cb
    ;   catch(ccl_type_of(Cb, VT), _, fail), VT \== unknown -> cpp_temps_around(L, Ts, Cb, value, C2)
    ;   cpp_temps_back(Ts), C2 = Cb ).
cpp_temps_back(Ts) :- nb_getval('$cpp_temps', R), ( is_list(R) -> append(Ts, R, R1), nb_setval('$cpp_temps', R1) ; true ).
%% A TEMPORARY BUILT IN A CONDITIONALLY EVALUATED OPERAND -- the right operand of `&&' and `||', an arm of `?:' -- IS
%% DESTROYED ONLY WHERE IT WAS BUILT ([class.temporary]/4: only a constructed object is destroyed; 0.201): it is the
%% statement's, as any temporary, with a cleanup flag of its own, `$tf_K', declared 0 beside it (cpp_temp_decls/2), set
%% to 1 right after its construction in the operand's walked form (cpp_flag_set/4), its destructor called only where the
%% flag is set (cpp_temp_dtor/2) -- clang's cleanup flag. It was destroyed at the statement's end on every path, over the
%% stack's garbage: libc++'s `__assoc_sub_state::__has_value()' is `(__state_ & __constructed) || (__exception_ !=
%% nullptr)', whose right operand builds an `exception_ptr(nullptr)', and a `std::future' that a thread set crashed in
%% `__cxa_decrement_exception_refcount'. A temporary flagged already, in a nested operand, keeps its flag, which only its
%% own construction sets; one whose construction is not found in the walked form keeps the old road (trace).
cpp_cond_branch(Ctx, X, X0, Tn) :- ccl_global('$cpp_temps', R, none),
    (   is_list(R)
    ->  nb_setval('$cpp_temps', []),
        (   catch(cpp_expr(Ctx, X, X0), E, ( nb_setval('$cpp_temps', R), throw(E) ))
        ->  nb_getval('$cpp_temps', Tn), nb_setval('$cpp_temps', R)
        ;   nb_setval('$cpp_temps', R), fail )
    ;   cpp_expr(Ctx, X, X0), Tn = [] ).
cpp_cond_flag([], X, X) :- !.
cpp_cond_flag(Tn, X0, X) :- cpp_cond_flags(Tn, X0, X, Fl), nb_getval('$cpp_temps', R), ( is_list(R) -> append(Fl, R, R1), nb_setval('$cpp_temps', R1) ; true ).
cpp_cond_flags([], X, X, []).
cpp_cond_flags([tmp(N, T, D)|Ts], X0, X, [tmp(N, T, D1)|Fs]) :-
    (   nonvar(D), D = flag(_, _) -> D1 = D, X1 = X0
    ;   ccl_gensym('$tf', F), ccl_declare(F, base([], [int])),
        (   cpp_flag_set(N, F, X0, X2) -> D1 = flag(F, D), X1 = X2
        ;   cpp_trace(cleanup_flag_unplaced(N)), D1 = D, X1 = X0 ) ),
    cpp_cond_flags(Ts, X1, X, Fs).
cpp_flag_set(N, F, T0, T) :- compound(T0), T0 = stmt_expr(block(Is)), is_list(Is), cpp_flag_in(Is, N, F, Is1), !, T = stmt_expr(block(Is1)).
cpp_flag_set(N, F, comma(A, B), comma(comma(A, assign('=', id(F), int(1))), B)) :- A = assign('=', Id, _), Id == id(N), !.   % a value made ahead of a comma's right operand (1.6.196): `h(1), throw 2' and `lit(9).get()' whose get throws left it undestroyed
cpp_flag_set(N, F, T0, T) :- compound(T0), T0 =.. [Fn|As], cpp_flag_set_args(As, N, F, Bs), T =.. [Fn|Bs].
cpp_flag_set_args([A|As], N, F, [B|As]) :- cpp_flag_set(N, F, A, B), !.
cpp_flag_set_args([A|As], N, F, [A|Bs]) :- cpp_flag_set_args(As, N, F, Bs).
cpp_flag_in(Is, N, F, Is1) :- append(Pre, [expr(L, Last)], Is), Last == id(N), !, append(Pre, [expr(0, assign('=', id(F), int(1))), expr(L, id(N))], Is1).   % cpp_temporary's block and the `$tmp = A' one end in the temporary's name
cpp_flag_in(Is, N, F, Is1) :- append(Pre, [S|Post], Is), S = expr(_, assign('=', Id, _)), Id == id(N), !, append(Pre, [S, expr(0, assign('=', id(F), int(1)))|Post], Is1).   % a call's object, `$tmp = f()', then its operator() (cpp_temp_call/3)
cpp_flag_in(Is, N, F, Is1) :- append(Pre, [expr(L, Last)], Is), Pre = [_|_], nonvar(Last), Last = call(_, [P|_]), P == addr(id(N)), !, append(Pre, [expr(0, assign('=', id(F), int(1))), expr(L, Last)], Is1).   % a closure made member by member, then called (1.6.261): `c ? T(1) : [=] { return a; }()' destroyed one that no path had made
%% AN LVALUE ARM BESIDE A PRVALUE ARM OF ONE CLASS IS COPIED into a temporary ([expr.cond]/7: the conditional is a prvalue;
%% 0.201): `c ? x : T(2)' -- each arm then builds the result, and a class with a destructor or a written copy constructor
%% is never copied bitwise
cpp_cond_copy_arm(X, Other, Tx, X1, Tx1) :- nb_current('$cpp_temps', R), is_list(R), cpp_class_glvalue(X), ( \+ cpp_class_glvalue(Other) -> true ; nb_current('$cpp_in_lib', no), cpp_glvalue_kind(X, K), cpp_glvalue_kind(Other, KO), K \== KO ),   % an lvalue beside an xvalue too (1.6.214; [expr.cond]/4.3)
    cpp_class_of_type_of(X, C), cpp_class_of_type_of(Other, C), ( cpp_dtor(C, _) -> true ; cpp_written_copy_ctor(C) ), !,
    ( nb_getval('$cpp_in_lib', no), cpp_obj_const(X, const) -> Qc = [const] ; Qc = [] ), nb_setval('$cpp_temps', []),
    (   catch(cpp_temporary(base(Qc, [typedef(C)]), C, [X], X0), E, ( nb_setval('$cpp_temps', R), throw(E) ))
    ->  nb_getval('$cpp_temps', Tn), nb_setval('$cpp_temps', R), X1 = X0, append(Tn, Tx, Tx1)
    ;   nb_setval('$cpp_temps', R), X1 = X, Tx1 = Tx ).
%% ... AND A SCALAR'S OR A PLAIN STRUCT'S LVALUE BESIDE AN XVALUE IS ITS VALUE ([expr.cond]/4, /7; 1.6.274): `const int &j = c ? mk(2).v : q.v;' is a copy of q.v; it named q.v itself, and a
%% later `q.v = 5' changed j with no word
cpp_cond_copy_arm(X, Other, Tx, X1, Tx) :- nb_current('$cpp_in_lib', no), nonvar(X), nonvar(Other), cpp_class_glvalue(X), cpp_class_glvalue(Other), cpp_glvalue_kind(X, K), cpp_glvalue_kind(Other, KO), K \== KO,
    catch(( cpp_arg_type(X, T0), T0 \== unknown, ccl_unref(T0, T1), ccl_resolve_type(T1, R1), cpp_strip_quals(T1, _, T) ), _, fail),
    ( ( ccl_is_arith(R1) ; R1 = ptr(_, _) ) -> X1 = cast(T, X) ; cpp_plain_record(T1), ccl_gensym('$tmp', Tmp), ccl_declare(Tmp, T), X1 = stmt_expr(block([declaration(0, none, T, [var(Tmp, T, X)]), expr(0, id(Tmp))])) ), !.
cpp_cond_copy_arm(X, _, Tx, X, Tx).
cpp_class_glvalue(X) :- ( cpp_lvalue(X) -> true ; cpp_xvalue_object(X) ).
%% a glvalue's kind (1.6.245): a member of a call's value is an xvalue, which cpp_lvalue/1 takes as a place. `c ? mk(1).a : q' is a prvalue, made of the arm
%% by a move; it was the member itself, copied, and a `const S &' to it named an object that was destroyed
cpp_glvalue_kind(X, K) :- ( cpp_xvalue_object(X) -> K = xvalue ; K = lvalue ).
%% A CLASS'S PART OF A DEFAULTED `<=>' (1.6.281; [class.spaceship]/1, /3): what its own `<=>' answers, returned where it is not equal; and of a class with none, whose result the declaration
%% names, the `==' and the `<' give it. The part was compared by its `>' and its `<' alone
cpp_stmt_(Ctx, '$cpp_cmp_step'(L, RetC, A, B), S) :- !,
    (   catch(cpp_quiet_walk(Ctx, bin('<=>', A, B), _), _, fail) -> ccl_gensym('$ci', N), Au = base([], [auto]), S0 = block([declaration(L, none, Au, [var(N, Au, bin('<=>', A, B))]), if(L, bin('!=', id(N), int(0)), return(L, id(N)), none)])
    ;   ( RetC == partial_ordering -> G = cond(bin('<', B, A), int(1), int(-127)) ; G = int(1) ), cpp_ordering_ret(RetC, id('$c'), RV), S0 = if(L, bin('!=', assign('=', id('$c'), cond(bin('==', A, B), int(0), cond(bin('<', A, B), int(-1), G))), int(0)), return(L, RV), none) ),
    cpp_stmt_(Ctx, S0, S).
cpp_stmt_(_, '$in_class'(C, B), B1) :- !, cpp_in_class(C, cpp_stmt(C, B, B1)).   % a friend template's body in its class (0.115; cpp_friend_tmpl_words)
%% THE READ'S DROP OF AN OBJECT WHOSE STRUCT IS A CLASS HERE IS THE CLASS'S DESTRUCTOR'S (1.6.214, library(ccl_syntax)'s ccl_promoted/2): a struct that a class
%% names as its base after the function that declares the object, and one with a member of a library's class
cpp_stmt_(_, defer(_, [M], _), '$splice'([])) :- ( M = '$autodrop'(V) ; M = '$autodrops'(V) ), cpp_promoted_object(V), !.
%% a range-for's list of the program's own is the list again (1.6.214), whose faults and whose const the reader's array lost (cpp_range_list_fault/2): `for (auto &x : {1, 2}) x = 3;' built
cpp_stmt_(Ctx, declaration(L, Sto, B, [var(N, VT, '$bind_at'(O, I, Ns, Qs))]), S) :- !, cpp_at_line(L, cpp_file_binding(L, O, I, Ns, Qs, _, E, _)), cpp_stmt_(Ctx, declaration(L, Sto, B, [var(N, VT, E)]), S).   % a name of C++26's constexpr binding (1.6.287)
cpp_stmt_(Ctx, declaration(L, Sto, B, [var(N, HT, '$bind_obj'(E, Qs))]), S) :- !, cpp_file_bind_obj(Ctx, HT, E, Qs, HT1, E1), cpp_stmt_(Ctx, declaration(L, Sto, B, [var(N, HT1, E1)]), S).   % a block's static one (1.6.214)
cpp_stmt_(Ctx, block([declaration(L, none, _, [var(Rg, _, init(Items))]), for_each(L, D, id(Rg), S)]), Out) :- nb_getval('$cpp_in_lib', no), atom(Rg), sub_atom(Rg, 0, _, _, '$rg'), !, cpp_stmt_(Ctx, for_each(L, D, init(Items), S), Out).
cpp_stmt_(Ctx, block(Is), block(Js)) :- !, cpp_in_frame(cpp_stmts(Ctx, Is, Js)).
cpp_stmt_(Ctx, '$splice'(Is), '$splice'(Js)) :- !, cpp_stmts(Ctx, Is, Js).
cpp_stmt_(Ctx, '$inits'(Is), '$splice'(Js)) :- !, cpp_assign_ask(no, cpp_stmts(Ctx, Is, Js)).   % A CONSTRUCTOR'S PROLOGUE (0.258, cpp_ctor_body/7): its block's statements, which initialize and assign nothing the program wrote
%% AN ARRAY THAT A REFERENCE'S INITIALIZER MAKES LIVES AS LONG AS THE REFERENCE ([class.temporary]/6; 1.6.196): `const D (&r)[2] = D2{1, 2};' is
%% a hidden local array and the reference to it
cpp_stmt_(Ctx, declaration(L, Sto, B, Vs), '$splice'(Js)) :- Sto \== static, Sto \== extern, append(Pre, [var(N, RT, I0)|Post], Vs), ( RT = ref(_, _), E = P ; RT = rref(_, _), E = move(P) ),
    cpp_array_under(I0, X, P, T, I), !, ccl_gensym('$range', X), ( Pre == [] -> Ds = [] ; Ds = [declaration(L, Sto, B, Pre)] ),
    append(Ds, [declaration(L, none, T, [var(X, T, I)]), declaration(L, Sto, B, [var(N, RT, E)|Post])], Ds1), cpp_stmts(Ctx, Ds1, Js).
cpp_stmt_(Ctx, declaration(L, Sto, B, Vs), S) :- !, cpp_fn_array_decl(L, Sto, Vs), ( Sto == extern -> true ; cpp_inst_wanted_vars(Vs) ), cpp_ice_vars(L, block, Sto, B, Vs), cpp_cxa_vars(Vs, L, Sto, B), cpp_decl_stmt(Ctx, L, Sto, B, Vs, S), cpp_note_block_decls(Ctx, Sto, B, Vs).
%% A STRUCTURED BINDING THE READER DEFERRED (bindings/4): the initializer desugared and typed, a temporary of that
%% type (a reference to it for `auto &'), then one `auto' declaration per name from the class's data members by
%% position -- a pair's first and second, a struct's members; a tuple's get<I> is not done
%% ... OVER A STRING LITERAL, AN ARRAY OF CHARACTERS (1.6.214; [dcl.struct.bind]/1, /3): `auto [a, b] = "k";' names the elements of a copy, `auto &[c, d, e] = "xy";' the literal's own,
%% each const; its pointer was taken, `cannot bind non-class, non-array type 'const char *''
cpp_stmt_(Ctx, bindings(L, Ref0, Ns0, E0), S) :- nb_getval('$cpp_in_lib', no), cpp_string_literal(E0, T0), catch(ccl_resolve_type(T0, arr(N, base(_, El))), _, fail), !,
    ccl_gensym('$bstr', X), ( ( Ref0 == no ; Ref0 = c(no) ; Ref0 = v(_, no) ) -> Sto = none ; Sto = static ), T = arr(N, base([const], El)),
    cpp_stmts(Ctx, [declaration(L, Sto, base([const], El), [var(X, T, E0)]), bindings(L, Ref0, Ns0, id(X))], Ss), S = '$splice'(Ss).
cpp_stmt_(Ctx, bindings(L, Ref0, Ns0, E0), S) :- !,
    cpp_expr(Ctx, E0, E1), ( nb_getval('$cpp_in_lib', no) -> cpp_temp_elide(E1, E) ; E = E1 ),   % a temporary of the value's class is the hidden object ([class.copy.elision]/1; 1.6.214): `auto [i, j] = Q{1};' of a class with a destructor
    ( cpp_arg_type(E, T0) -> true ; cpp_refuse(L, bindings_untyped(Ns0)) ), ccl_unref(T0, T1), cpp_type(T1, T),
    ( Ref0 = c(Ref1) -> Qs = [const] ; Ref0 = v(Qs, Ref1) -> true ; Ref1 = Ref0, Qs = [] ),   % a const head (1.6.134): the hidden object's type is const, and so each name; a volatile one (1.6.185) volatile, deprecated at C++20
    ( memberchk(volatile, Qs), ccl_std_at_least(20) -> cpp_warn(vol_binding) ; true ),
    (   Ref1 == lref   % `auto &[a, b] = make();' (1.6.133; [dcl.struct.bind]/3, [dcl.init.ref]/5): the hidden object is `auto &e = make()', which binds no rvalue -- clang++'s words; the names were bound into a copy
    ->  ( nb_getval('$cpp_in_lib', no), \+ cpp_lvalue(E), catch(ir_type_aka(T, TS), _, fail) -> cpp_refuse(L, ref_temp_bind('non-const', TS, TS)) ; true ), Ref = yes
    ;   Ref = Ref1 ),
    ( Ref == no -> ccl_strip_quals(T, Tb0) ; Tb0 = T ), cpp_cv_top(Qs, Tb0, Tb), cpp_bind_check(Ctx, L, T, Tb, Ns0),
    cpp_binding_names(L, T, Ns0, Ns),   % a binding pack's elements named (0.198, below)
    length(Ns, K),
    ccl_gensym('$bind', Tmp),
    cpp_cv_top(Qs, T, Tc),   % THE HEAD'S QUALIFIERS ARE THE HIDDEN OBJECT'S ([dcl.struct.bind]/1), an array's on its elements (1.6.186): each name a reference to its member, whose const and volatile it has -- a volatile head's names were copies that are volatile (1.6.185)
    ( Ref == yes, cpp_lvalue(E) -> TT = ref([], Tc) ; Ref == yes, nb_getval('$cpp_in_lib', no), ( cpp_xvalue_object(E) ; cpp_xvalue_call(E) ) -> TT = rref([], Tc) ; TT = Tc ),   % (an xvalue's names are the object's own, 1.6.214: `auto &&[i, j] = std::move(q);' named a copy's, with no word)
    true,   % EACH NAME THE HIDDEN OBJECT'S MEMBER OR ELEMENT (1.6.186; [dcl.struct.bind]/5: "an lvalue that refers to the member"): a reference to it, by value as by reference -- `auto [a, b] = s;' named two copies, `&b - &a' not the members' distance, and a volatile head's names were copies that are volatile
    (   ( Qs \== [], nb_getval('$cpp_in_lib', no), cpp_rec_tag(T, TC), \+ cpp_lib_class(TC), \+ cpp_tuple_quals_lib -> TS0 = Tc ; TS0 = T ), cpp_tuple_size(TS0, K0)                                                    % THE TUPLE PROTOCOL, below, of the type with the head's qualifiers (1.6.196): the program's specialization for T alone, with no <utility>, is none for `const auto [x, y] = t;'
    ->  ( K0 =:= K -> true ; cpp_refuse(L, bindings_count(K)) ),
        findall(declaration(L, none, base([], [auto]), [var(N, VTn, Get)]),
                ( nth1(I, Ns, N), N \== '_', I0 is I - 1, cpp_binding_elem_type(I0, T, Tc, RTn), cpp_binding_element(T, TT, Tmp, I0, RTn, VTn, Get) ), Decls),
        findall(N-RT, ( nth1(I, Ns, N), N \== '_', I0 is I - 1, cpp_binding_elem_type(I0, T, Tc, RT) ), RTs), cpp_tuple_named(L, Ns, Tc, RTs)
    ;   catch(( ccl_resolve_type(T, arr(NE0, ET)), ccl_const_eval(NE0, NE) ), _, fail), integer(NE)   % AN ARRAY (1.6.108; [dcl.struct.bind]/2): each name its element
    ->  ( NE =:= K -> true ; cpp_refuse(L, bindings_count(K)) ),
        findall(declaration(L, none, base([], [auto]), [var(N, VTn, index(id(Tmp), int(I0)))]), ( nth1(I, Ns, N), N \== '_', I0 is I - 1, cpp_binding_vt(ET, none, Qs, VTn) ), Decls),
        findall(N-RT, ( member(N, Ns), N \== '_', cpp_binding_rt(ET, T, Qs, RT) ), RTs)
    ;   (   cpp_class_of_type(T, C) -> cpp_bind_class(C, 16, C1), cpp_class_l(C1, cls(_, Data, _, _, _)), findall(M-MT-W, ( member(member(MT, M, W), Data), M \== '$base', M \== '$vptr', M \== anon ), Ms)   % ... and no unnamed bit-field (1.6.196)
        ;   ccl_resolve_type(T, base(_, [struct(_, SMs)])) -> findall(M-MT-W, ( member(member(MT, M, W), SMs), M \== anon ), Ms)
        ;   cpp_refuse(L, bindings_of(T)) ),
        ( length(Ms, K) -> true ; cpp_refuse(L, bindings_count(K)) ),
        findall(Dc, ( nth1(I, Ns, N), nth1(I, Ms, M-MT-W), N \== '_', ( W \== none, ( TT = ref(_, _) ; TT = rref(_, _) ) -> Dc = '$bind_bit'(N, MT, member(id(Tmp), M)) ; cpp_bind_quals(T, M, Qs, QsM, _), cpp_binding_vt(MT, W, QsM, VTn), Dc = declaration(L, none, base([], [auto]), [var(N, VTn, member(id(Tmp), M))]) ) ), Decls),
        findall(N-RT, ( nth1(I, Ns, N), nth1(I, Ms, M-MT-_), N \== '_', cpp_bind_quals(T, M, Qs, QsM, TM), cpp_binding_rt(MT, TM, QsM, RT) ), RTs) ),   % A BINDING TO A REFERENCE MEMBER IS A REFERENCE ([dcl.struct.bind]: its type is the tuple element's, `B &'): libc++'s __find_equal answers `pair<__end_node_pointer, __node_base_pointer &>', and `auto [__parent, __child]' then STORES THE NEW NODE THROUGH __child -- copied, the pointer went nowhere and the tree balanced a null root
    ( TT \= ref(_, _), TT \= rref(_, _), cpp_bind_array_copy(E, T, TI0) -> TI = TI0 ; TT = rref(_, _), E = move(Em) -> TI = '$cpp_walked'(Em) ; TI = '$cpp_walked'(E) ),   % AN ARRAY COPIED ELEMENT BY ELEMENT, its rows too (1.6.214) (1.6.185; [dcl.struct.bind]/1, [dcl.init]/17.5's array of the copy): the hidden object was initialized from the array's place, LLVM's `invalid cast opcode'
    ( T = base(_, [AS]), compound(AS), ( AS =.. [_, anon, _] ; AS = class(_, anon, _, _) ) -> BT = base([], [auto]) ; BT = TT ),   % AN UNNAMED CLASS'S OBJECT (1.6.214): `struct { int b; } pl; ... auto [x] = pl;' declared the hidden object with the class's text, which a block takes for a class of its own (`no viable conversion')
    cpp_stmts(Ctx, [declaration(L, none, BT, [var(Tmp, TT, TI)])|Decls], Ss), cpp_bind_drops(L, RTs), cpp_mark_bindings(Ns, RTs), S = '$splice'(Ss).   % THE INITIALIZER WALKED ONCE (0.132): handed on desugared and walked again, its temporary's declaration was default-constructed before its constructor ran, and `const auto [b, e] = ranges::subrange{sv};' asked subrange for a constructor from the whole statement expression
%% A BINDING'S NAME IS MARKED IN ITS FRAME, `'$bn'(N)', as a static local is (1.6.134): a structured binding by reference is a
%% reference here, and clang++ names its type with none -- `cannot assign to variable 'y' with const-qualified type 'const int''
%% (cpp_const_words/3). The reader's own road gives the names in a statement of its own, `'$bind_names'(Ns)'
cpp_stmt_(_, '$bind_bit'(N, T, X), empty) :- !, nb_setval('$cpp_anon_bits', yes), ccl_declare(N, T), ccl_declare('$ab'(N), at(X)).   % a reference binding's bit-field (1.6.214)
cpp_stmt_(_, '$bind_names'(Ns), empty) :- !, cpp_mark_bindings(Ns).
cpp_stmt_(_, '$bind_names'(Ns, RTs), empty) :- !, cpp_mark_bindings(Ns, RTs).
cpp_stmt_(_, '$anon_bits'(Obj, Ns), empty) :- !, nb_setval('$cpp_anon_bits', yes), forall(member(N, Ns), ccl_declare('$ab'(N), Obj)).   % a block's anonymous union's bit-fields, marked in the frame (1.6.134, cpp_anon_bit/2)
cpp_stmt_(Ctx, expr(L, call(id(B), [A, C])), expr(L, call(id(B), [A1, C1]))) :- memberchk(B, ['__builtin_expect']), nb_getval('$cpp_in_lib', no), \+ cpp_local(B), !,   % A STATEMENT OF __builtin_expect (1.6.115):
    cpp_expr(Ctx, A, A1), cpp_expr(Ctx, C, C1).   % the call kept, whose value the lowering says thrown away in clang++'s const words; the call folded to its first argument (cpp_builtin_call/3)
cpp_stmt_(Ctx, '$tdef_part'(L, E), '$tdef_part'(L, E1)) :- !, ( nb_current('$cpp_warns', Ws0) -> true ; Ws0 = [] ), cpp_stmt_(Ctx, expr(L, E), expr(L, E1)), ( nb_current('$cpp_warns', Ws), Ws \== Ws0 -> append(New, Ws0, Ws), !, include(cpp_tdef_part_word, New, New1), append(New1, Ws0, Ws1), nb_setval('$cpp_warns', Ws1) ; true ).   % (1.6.214, cpp_tdef_parts/4)
cpp_stmt_(Ctx, expr(L, '$value'(E)), expr(L, E1)) :- !, ( nb_getval('$cpp_in_lib', no), ccl_global('$cpp_temps', B, none), is_list(B) -> cpp_value_once(Ctx, L, E, E1) ; cpp_expr(Ctx, E, E1) ).   % the value of a statement expression
cpp_stmt_(Ctx, return(L, E), S) :- nb_current('$cpp_ret', base([noresult], _)), !, cpp_stmt(Ctx, expr(L, cast(base([], [void]), E)), S).   % ... of a function whose result nothing deduces: its value alone is walked, whose names have the word (1.6.214, cpp_rc_no_result/1)
cpp_stmt_(Ctx, S, _) :- ( S = if(L, C, _, _) ; S = while(L, C, _) ; S = switch(L, C, _) ), nonvar(C), C = id(N), atom(N), \+ cpp_local(N), nb_getval('$cpp_in_lib', no), cpp_type_lead(Ctx, comma(C, C), W), !, cpp_refuse(L, fault([W])).   % ... a condition of it alone, `if (S)' (1.6.214)
cpp_stmt_(Ctx, expr(L, E), _) :- nb_getval('$cpp_in_lib', no), cpp_type_lead(Ctx, E, W), !, cpp_refuse(L, fault([W])).   % `S.a = 1;', `T + 1;' of a type's name (1.6.214, cpp_type_lead/3)
cpp_stmt_(Ctx, expr(L, E), expr(L, E3)) :- !, cpp_expr(Ctx, E, E00), cpp_unused_cmp3(E, E00, E0), cpp_unused_op(E, E0), cpp_dropped(E0, E2), cpp_thrown_away(E, E0, E2, E1), cpp_discard(E1, E3).
%% (cpp_dropped/2: A CLASS'S VALUE THAT IS THROWN AWAY IS DESTROYED, 1.6.196; [class.temporary]/2, /4, [expr.context]/2)
cpp_stmt_(Ctx, gnu_asm(L, ext(Qs, T, Os, Is, Cs, Ls)), gnu_asm(L, ext(Qs, T, Os1, Is1, Cs, Ls))) :- !, cpp_asm_ops(Ctx, Os, Os1), cpp_asm_ops(Ctx, Is, Is1).   % GNU's asm statement (0.215): its operands desugared
cpp_stmt_(Ctx, assume(L, E), assume(L, E1)) :- !, cpp_expr(Ctx, E, E1).                       % C++23's [[assume(e)]]
cpp_stmt_(_, using(_, enum(_)), empty) :- !.                                                    % C++20: the enumerators are in scope already (a namespace flattens)
cpp_stmt_(Ctx, defer(L, ['$cleanup'(V)], Body), defer(L, ['$cleanup'(V)], Body1)) :- !, cpp_cleanup_single(Body, L), cpp_stmt(Ctx, Body, Body1).   % a cleanup's call (1.6.8)
cpp_stmt_(Ctx, defer(L, Vs, Body), defer(L, Vs, Body1)) :- !, cpp_stmt(Ctx, Body, Body1).
cpp_stmt_(Ctx, eh_cleanup(L, Body), eh_cleanup(L, Body1)) :- !, cpp_stmt(Ctx, Body, Body1).   % a constructor's cleanup of a base or a member it built (cpp_member_cleanup/4, 0.201)
cpp_stmt_(Ctx, if_constexpr(L, C, T, E), Out) :- !, cpp_ice_said(L, C),                                          % C++17: decided here when the condition is a constant, else a plain if
    cpp_expr(Ctx, C, C1),
    (   cpp_ce_bool(C1, V) -> ( V == true -> cpp_ifc_dropped(L, E), cpp_stmt(Ctx, T, Out) ; cpp_ifc_dropped(L, T), ( E == none -> Out = empty ; cpp_stmt(Ctx, E, Out) ) )
    ;   cpp_ifc_unknown(Ctx, L, C), cpp_stmt(Ctx, T, T1), ( E == none -> E1 = none ; cpp_stmt(Ctx, E, E1) ), Out = if(L, C1, T1, E1) ).
%% C++23's `if consteval': BOTH branches are kept, `ifce(L, CompileTime, RunTime)' -- the lowering and the check take
%% the run-time one, the constexpr evaluator the compile-time one (0.108: the evaluator had only the run-time
%% branch, so a consteval function's fold took the wrong road). THE COMPILE-TIME BRANCH IS AN IMMEDIATE FUNCTION CONTEXT
%% (0.234; C++23 [expr.const]/16): a consteval function's call there that does not fold stands, for the evaluator to take
%% where it takes the branch (cpp_immediate_context/0) -- libc++ 22's `std::is_within_lifetime(&b)' inside a constexpr
%% member's `if consteval' was refused `consteval_call_not_constant'
cpp_stmt_(Ctx, if_consteval(L, Neg, T, E), ifce(L, CT1, RT1)) :- !,
    ( Neg == yes -> RT = T, CT = E ; RT = E, CT = T ), cpp_ifc_dropped(L, CT),
    ( CT == none -> CT1 = empty ; ( nb_current('$cpp_in_ifce', I0) -> true ; I0 = no ), nb_setval('$cpp_in_ifce', yes),
      ( catch(cpp_stmt(Ctx, CT, CT1), X, ( nb_setval('$cpp_in_ifce', I0), throw(X) )) -> nb_setval('$cpp_in_ifce', I0) ; nb_setval('$cpp_in_ifce', I0), fail ) ),
    ( RT == none -> RT1 = empty ; cpp_stmt(Ctx, RT, RT1) ).
%% ---- C++20 COROUTINES (0.108; refused by name since 0.42) ---------------------------------------------------
%% A function whose body holds co_await, co_yield or co_return is made the skeleton the lowering takes
%% (`cpp_coro_skeleton', before the walk): the promise `$promise' of `R::promise_type' declared, `coro_begin',
%% `coro_ret' (get_return_object(), converted as a return is), the initial suspend's await, `coro_body' (the body,
%% then a fall-off `return_void()' where the promise has one), the final suspend's await, `coro_done'. co_return is
%% the promise's return_value or return_void and `coro_return'; co_yield e is co_await of `yield_value(e)'; co_await
%% e -- through the promise's await_transform where it has one -- is a statement expression over the awaiter:
%% `await_ready()', else `coro_suspend' over `await_suspend(coroutine_handle<P>::from_address(frame))', then
%% `await_resume()'. The lowering is LLVM's switch-resumed coroutine.
cpp_stmt_(Ctx, co_return(L, none), S) :- !, cpp_stmt(Ctx, block([expr(L, call(member(id('$promise'), return_void), [])), coro_return(L)]), S).
cpp_stmt_(Ctx, co_return(L, E), S) :- !, cpp_stmt(Ctx, block([expr(L, call(member(id('$promise'), return_value), [E])), coro_return(L)]), S).
cpp_stmt_(Ctx, coro_params(L, Cs), '$splice'(Ds)) :- !, cpp_coro_copies(Cs, Ctx, L, Ds, Is), nb_setval('$cpp_coro_cinit', Is).   % each copy's object declared, made after the state's allocation (1.6.285)
cpp_stmt_(Ctx, coro_promise(L, PT, Init), D) :- !, cpp_stmt(Ctx, declaration(L, none, PT, [var('$promise', PT, Init)]), S),   % THE PROMISE IS CONSTRUCTED ONCE THE STATE IS ALLOCATED ([dcl.fct.def.coroutine]/5, /10; 0.205): its storage declared here, where the lowering's `llvm.coro.id' takes it, and its constructor and its destructor's defer after the allocation (below)
    ( S = '$splice'(Ds), select(D, Ds, Rest), nonvar(D), D = declaration(_, _, _, [var('$promise', _, _)]) -> true ; D = S, Rest = [] ), nb_setval('$cpp_coro_pinit', Rest).   % (its own, behind the temporaries that a parameter's conversion makes, 1.6.294)
cpp_stmt_(Ctx, coro_begin(L, P, As), '$splice'([coro_begin(L, P, A, F)|Rest])) :- !, cpp_coro_alloc(Ctx, L, As, A, F),   % the coroutine state's allocation (0.202), then the promise's construction: where `get_return_object_on_allocation_failure()' answers a null state, no promise was built and none is destroyed -- it was built first and destroyed on that return
    ( nb_current('$cpp_coro_pinit', Rest0) -> true ; Rest0 = [] ), nb_setval('$cpp_coro_pinit', []), ( nb_current('$cpp_coro_cinit', CRest) -> true ; CRest = [] ), nb_setval('$cpp_coro_cinit', []), append(CRest, Rest0, Rest).
cpp_stmt_(_, coro_return(L), coro_return(L)) :- !.
cpp_stmt_(_, coro_done(L), coro_done(L, D)) :- !, cpp_coro_dealloc(D).
cpp_stmt_(Ctx, coro_body(L, S0), coro_body(L, S)) :- !, cpp_stmt(Ctx, S0, S).
cpp_stmt_(Ctx, coro_ret(L, E0), S) :- !, cpp_stmt(Ctx, return(L, E0), S0), ( cpp_coro_ret(S0, S) -> true ; cpp_refuse(L, coroutine_return_object) ).
cpp_stmt_(Ctx, coro_falloff(L), S) :- !, ( cpp_promise_class(C), cpp_has_member(C, return_void) -> cpp_stmt(Ctx, expr(L, call(member(id('$promise'), return_void), [])), S) ; S = block([]) ).
cpp_stmt_(Ctx, coro_suspend(L, K, E0), coro_suspend(L, K, E, SK)) :- !, cpp_expr(Ctx, E0, E),
    ( ccl_type_of(E, T0), T0 \== unknown -> true ; cpp_refuse(L, await_suspend_type) ),
    ( ccl_resolve_type(T0, base(_, [void])) -> SK = void ; cpp_class_of_type(T0, _) -> SK = handle ; cpp_coro_suspend_type(L, E0, T0), SK = bool ).
%% ---- EXCEPTIONS (0.108; refused by name since M6's first step) ----------------------------------------------------
%% The PROGRAM's throw and try, over the Itanium C++ ABI's runtime in libc++abi (linked with -lc++), while libc++
%% keeps its own no-exceptions configuration (0.50): `throw e' is __cxa_allocate_exception, the object made in place
%% by the placement new's road, and __cxa_throw with the type's type_info and its destructor; a try's handlers are
%% matched by that type_info in the lowering's landing pads, which also run the destructors and defers of every scope
%% the exception leaves (ir_landing_pad). A handler binds its parameter to the caught object: by reference as C++
%% says, and a class caught BY VALUE is bound to the object itself rather than a copy (named, not done).
cpp_stmt_(Ctx, try(L, Body, Catches), try(L, Body1, Catches1)) :- !, ( Catches = [catch(terminate, _)] -> true ; cpp_eh_needed(try_requires_exceptions) ), nb_setval('$cpp_eh_used', yes),
    cpp_in_frame(( ccl_declare('$sl'('$try'), base([], [int])), cpp_stmt(Ctx, Body, Body1) )), cpp_catches(Ctx, Catches, Catches1).   % the mark that a throw of an outer local meets (cpp_throw_movable/1)
cpp_stmt_(Ctx, if(L, C, T, E), if(L, C2, T1, E1)) :- !, cpp_if_cond(Ctx, L, C, C2), cpp_stmt(Ctx, T, T1), ( E == none -> E1 = none ; cpp_stmt(Ctx, E, E1) ).
cpp_stmt_(Ctx, while(L, C, S), while(L, C2, S1)) :- !, cpp_cond_once(Ctx, L, C, C2), cpp_stmt(Ctx, S, S1).
cpp_stmt_(Ctx, do(L, S, C), do(L, S1, C2)) :- !, cpp_stmt(Ctx, S, S1), cpp_do_cond_line(L), cpp_cond_once(Ctx, L, C, C2).
cpp_stmt_(Ctx, for(L, decl(B, Vs), C, Step, S), Out) :- !,                                  % A FOR'S DECLARATION IS A DECLARATION IN THE FOR'S OWN SCOPE ([stmt.for]/1: `{ init; for (; c; step) s }'), so it takes the declaration road -- `auto' deduced, a class local constructed and its destructor deferred -- where cpp_vars left `auto it2 = m.begin()' undeduced for the lowering to refuse
    cpp_for_redef(L, Vs, S),   % a name of the declaration that the body's own block declares again (1.6.76)
    cpp_stmt_(Ctx, block([declaration(L, none, B, Vs), for(L, none, C, Step, S)]), Out).
cpp_stmt_(Ctx, for(L, Init, C, Step, S), for(L, Init1, C1, Step1, S1)) :- !,
    cpp_in_frame(( ( Init = decl(B, Vs) -> cpp_vars(Ctx, Vs, Vs1), ccl_declare_vars(Vs1), Init1 = decl(B, Vs1) ; cpp_opt_expr_once(Ctx, L, Init, Init1) ),   % the first part a full expression of its own too (1.6.196): `for (g(8); ...)' keeps its temporaries no longer
                   cpp_opt_cond_once(Ctx, L, C, C1), cpp_opt_expr_once(Ctx, L, Step, Step1), cpp_stmt(Ctx, S, S1) )).
%% A RANGE THAT NAMES WHAT THE LOOP'S OWN NAME HIDES (1.6.214; [stmt.ranged]/1: the range is bound to `auto &&__range' before the declaration, [basic.scope.pdecl]):
%% `for (int &x : n::x)', `for (int x : x)' and `for (auto [a, b] : a)' subscripted the loop's own name, `subscripted value is not an array, pointer, or vector'
cpp_stmt_(Ctx, for_each(L, D, R, S), Out) :- nb_getval('$cpp_in_lib', no), R \= init(_), ( D = var(N0, _, _) -> Ns = [N0] ; D = bindings(_, Ns) ), once(( ck_sub_term(X, R), nonvar(X), ( X = id(N) ; X = scoped(_, N) ), atom(N), memberchk(N, Ns) )), !,
    ccl_gensym('$range', Rn), cpp_stmt(Ctx, block([declaration(L, none, base([], [auto]), [var(Rn, rref([], base([], [auto])), R)]), for_each(L, D, id(Rn), S)]), Out).
cpp_stmt_(_, for_each(L, var(_, T0, _), _, _), _) :- nb_getval('$cpp_in_lib', no), cpp_type_unknown(T0, W), !, cpp_refuse(L, W).   % `for (nosuch x : v)' (1.6.214)
cpp_stmt_(Ctx, for_each(L, D, R, S), Out) :- cpp_string_literal(R, AT), !,   % A RANGE-FOR OVER A STRING LITERAL, AN ARRAY OF ITS CHARACTERS ([stmt.ranged]/1, [lex.string]/5; 1.6.214): `for (char c : "ab")' was `invalid range expression of type 'const char *'', a valid program refused
    ccl_gensym('$range', Rn), cpp_stmt(Ctx, block([declaration(L, none, ref([], AT), [var(Rn, ref([], AT), R)]), for_each(L, D, id(Rn), S)]), Out).
cpp_stmt_(Ctx, for_each(L, V, R0, S), Out) :- cpp_ref_place(Ctx, R0, R), !, cpp_stmt_(Ctx, for_each(L, V, R, S), Out).   % `for (auto &x : n::a)', the range a reference to the array (1.6.194)
cpp_stmt_(Ctx, for_each(L, D, call(scoped([std], move), [R]), S), Out) :- cpp_quiet_type(Ctx, R, _, T0), T0 \== unknown, ccl_unref(T0, T), catch(ccl_resolve_type(T, arr(_, _)), _, fail), !, cpp_stmt_(Ctx, for_each(L, D, R, S), Out).   % ... and over an array's move, the range's own name an lvalue of the array ([stmt.ranged]/1; 1.6.218)
%% A RANGE-FOR OVER AN OBJECT WITH begin() AND end() IS C++'s: `auto __b = r.begin(), __e = r.end(); for (; __b != __e;
%% ++__b) { decl = *__b; body }' -- the iterator's `!=', `++' and `*' the class's own (a map's are hidden friends). It
%% comes BEFORE the size()/[] rewrite of 0.38, which is this compiler's shortcut for a container indexed by position:
%% a map has both, and indexed by position it would have inserted the keys 0, 1, 2. A prvalue range is bound to a
%% reference first (`auto &&'), an lvalue used as it is; a structured binding as the declaration becomes bindings/4.
%% A RANGE-FOR OVER A BRACED LIST OF WHAT THE READER CANNOT TYPE (1.6.196; [stmt.ranged]/1): `for (const T &e : {T(1), T(2)})' over a
%% class's temporaries is an array of the first item's type made ahead of the loop, as the reader's list of ints is
%% (ccl_range_stmt/5); it was the check's `not_checked 'range_for''
%% ... the program's items of one type, not none, with <initializer_list> there, and const, as the list's are ([dcl.init.list]/5; 1.6.214)
cpp_stmt_(_, for_each(L, _, init(Items), _), _) :- nb_getval('$cpp_in_lib', no), cpp_range_list_fault(Items, W), !, cpp_refuse(L, W).
cpp_stmt_(Ctx, for_each(L, D, init(Items), S), Out) :- Items = [item(_, E0)|_], length(Items, K), cpp_quiet_type(Ctx, E0, _, T0), !,
    ccl_unref(T0, TU), ccl_decay(TU, T1), ccl_strip_quals(T1, ET0), ( nb_getval('$cpp_in_lib', no) -> ccl_add_quals([const], ET0, ET) ; ET = ET0 ), ccl_gensym('$ri', Rg), AT = arr(int(K), ET),
    cpp_stmt(Ctx, block([declaration(L, none, ET, [var(Rg, AT, init(Items))]), for_each(L, D, id(Rg), S)]), Out).
cpp_stmt_(Ctx, for_each(L, Decl, R, S), Out) :-
    cpp_range_walk(Ctx, R, R0, RTs), cpp_range_class(R0, C), cpp_range_ends(C, How),
    ( Decl = var(_, _, _) ; Decl = bindings(_, _) ), !,
    (   cpp_lvalue(R0), \+ cpp_term_calls(R) -> R1 = R0, Range = R1, Pre = []
    ;   cpp_lvalue(R0) -> ccl_gensym('$range', Rn), Pre = [declaration(L, none, base([], [auto]), [var(Rn, ref([], base([], [auto])), '$cpp_walked'(R0, RTs))])], Range = id(Rn)   % A RANGE THAT A CALL GIVES BY REFERENCE IS ASKED ONCE ([stmt.ranged]/1; 1.6.219): `for (int x : next())' over a `V &next()' called it for `begin' and again for `end', with no word
    ;   ccl_std_at_least(23) -> cpp_temp_elide(R0, R1), ccl_gensym('$range', Rn), Pre = [declaration(L, none, base([], [auto]), [var(Rn, rref([], base([], [auto])), '$cpp_walked'(R1))])], Range = id(Rn)   % (P2718, 1.6.300: every temporary of the range lives while the loop runs)
    ;   R1 = R0,                                                           % THE PRVALUE RANGE IS THE `auto &&' OBJECT (0.117): its temporary was registered with THIS statement, and the declaration below is a statement of its own whose elision looks in its own register -- the vector of `for (auto x : std::vector<int>(3, 7))' was destroyed by both
        ccl_gensym('$range', Rn), Pre = [declaration(L, none, base([], [auto]), [var(Rn, rref([], base([], [auto])), '$cpp_walked'(R1, RTs))])], Range = id(Rn) ),
    ccl_gensym('$it', B), ccl_gensym('$end', E),
    cpp_range_call(How, begin, Range, BCall), cpp_range_call(How, end, Range, ECall),
    Decls = [declaration(L, none, base([], [auto]), [var(B, base([], [auto]), BCall)]),
             declaration(L, none, base([], [auto]), [var(E, base([], [auto]), ECall)])],
    (   Decl = var(N, T0, _) -> Body0 = declaration(L, none, T0, [var(N, T0, deref(id(B)))])
    ;   Decl = bindings(Ref, Ns), Body0 = bindings(L, Ref, Ns, deref(id(B))) ),
    For = for(L, none, bin('!=', id(B), id(E)), preinc(id(B)), block([Body0, S])),
    append(Pre, Decls, Ds), append(Ds, [For], Items),
    cpp_stmt(Ctx, block(Items), Out).
cpp_stmt_(Ctx, for_each(L, D, R, S), Out) :- ccl_string_item(R), ccl_lit_units(R, Us), ccl_type_of(R, ptr(_, ET)), !, length([0|Us], NE), AT = arr(int(NE), ET),   % A RANGE-FOR OVER A STRING LITERAL (1.6.196; [stmt.ranged]/1): `for (char c : "abc")', its terminator the last, was the check's `not_checked 'range_for''
    ccl_gensym('$range', Rn), cpp_stmt(Ctx, block([declaration(L, none, ref([], AT), [var(Rn, ref([], AT), R)]), for_each(L, D, id(Rn), S)]), Out).
cpp_stmt_(Ctx, for_each(L, D, R, S), Out) :- cpp_array_made(R, T, I), !,   % ... and over an array made there, `(P[]){{1, 2}, {3, 4}}' and `A3{1, 2, 3}' of a typedef: an object of its own for the loop
    ccl_gensym('$range', Rn), cpp_stmt(Ctx, block([declaration(L, none, T, [var(Rn, T, I)]), for_each(L, D, id(Rn), S)]), Out).
%% ... A STRUCTURED BINDING OVER AN ARRAY (1.6.108; [stmt.ranged]/1, [dcl.struct.bind]): `for (auto [a, b] : ps)' binds each element
%% by an index, as a class's range binds its iterator's; the check refused it, `not_checked 'range_for''
cpp_stmt_(Ctx, for_each(L, bindings(Ref, Ns), R, S), Out) :- cpp_quiet_type(Ctx, R, _, RT), RT \== unknown, catch(ccl_resolve_type(RT, arr(NE, ET)), _, fail), NE \== none, !,
    ( cpp_arg_lvalue(R), \+ cpp_term_calls(R) -> R2 = R, Pre = [] ; ccl_gensym('$range', Rn), R2 = id(Rn), cpp_range_bound(R, arr(NE, ET), RR), Pre = [declaration(L, none, RR, [var(Rn, RR, R)])] ), ccl_gensym('$i', Ix),   % a value's array and a moved one bound first (1.6.219)
    For = for(L, decl(base([], [int]), [var(Ix, base([], [int]), int(0))]), bin('<', id(Ix), NE), postinc(id(Ix)), block([bindings(L, Ref, Ns, index(R2, id(Ix))), S])),
    ( Pre == [] -> cpp_stmt(Ctx, For, Out) ; append(Pre, [For], Is), cpp_stmt(Ctx, block(Is), Out) ).
cpp_stmt_(Ctx, for_each(L, var(N, T0, I), R, S), Out) :- cpp_range_call_array(Ctx, R, AT), !,   % ... AND OVER A CALL'S ARRAY BY REFERENCE (1.6.159): `for (auto &x : s.get())' of `int (&get())[3]' binds the call's array to a reference of its own, `auto &$range = s.get();', and walks it as the case below; its reference variable was the iterator's plain pointer, `plain pointer not consumed: 'x'', where clang++ builds it
    ccl_gensym('$range', Rn), cpp_range_bound(R, AT, RT), cpp_stmt(Ctx, block([declaration(L, none, RT, [var(Rn, RT, R)]), for_each(L, var(N, T0, I), id(Rn), S)]), Out).
cpp_stmt_(Ctx, for_each(L, var(N, T0, I), R, S), Out) :- cpp_range_class_array(Ctx, T0, R, AT), !,   % ... AND OVER AN ARRAY BY A CLASS'S OBJECT (1.6.214; [stmt.ranged]/1): `for (K k : arr)' over a `K(int)' and an `int arr[3]', whose element makes the object, was refused, `no viable conversion from 'int' to 'K''; the array bound to a reference, walked by the case below
    ccl_gensym('$range', Rn), cpp_range_bound(R, AT, RT), cpp_stmt(Ctx, block([declaration(L, none, RT, [var(Rn, RT, R)]), for_each(L, var(N, T0, I), id(Rn), S)]), Out).
cpp_stmt_(Ctx, for_each(L, var(N, T0, _), R, S), Out) :- R = id(Rn), atom(Rn), ccl_locals(Fs), once(( member(F, Fs), memberchk(Rn-RT0, F) )), catch(( ccl_resolve_type(RT0, ref(_, AT)), ccl_resolve_type(AT, arr(NE, ET)) ), _, fail), NE \== none, !,   % A RANGE-FOR OVER A REFERENCE TO AN ARRAY (1.6.133; [stmt.ranged]/1): `auto &o = arr; for (auto &x : o)' and `int (&q)[2] = arr;' -- by the bound, as a binding's is above; it was the check's `not_checked 'range_for''
    ccl_gensym('$i', Ix), For = for(L, decl(base([], [int]), [var(Ix, base([], [int]), int(0))]), bin('<', id(Ix), NE), postinc(id(Ix)), block([declaration(L, none, T0, [var(N, T0, index(R, id(Ix)))]), S])),
    cpp_stmt(Ctx, For, Out).
%% A RANGE-FOR OVER WHAT IS NO RANGE (1.6.214; [stmt.ranged]/1): a number, a pointer, a function and a plain struct that no `begin' takes; it was `not_checked range_for'
cpp_stmt_(Ctx, for_each(L, _, R, _), _) :- nb_getval('$cpp_in_lib', no), catch(cpp_unevaluated(cpp_expr(Ctx, R, R1)), error(not_lowered(_), _), fail), catch(( ccl_type_of(R1, T0), T0 \== unknown, ccl_unref(T0, T), ccl_resolve_type(T, RT) ), _, fail),
    ( ccl_is_arith(RT) ; RT = ptr(_, _) ; RT = fn(_, _, _) ; RT = base(_, [struct(_, _)]), \+ cpp_names_function(begin), ( cpp_class_of_type(T, C) -> \+ cpp_lib_class(C), \+ ( member(Bm, [begin, size]), catch(cpp_has_member(C, Bm), _, fail) ), \+ cpp_converts_out(C) ; true ) ), !, catch(ir_type_aka(T, A), _, fail), atom(A),
    cpp_refuse(L, fault(['invalid range expression of type \'', A, '\'; no viable \'begin\' function available'])).
%% ... AND OVER AN ARRAY WHOSE ELEMENT THE LOOP'S NAME MAKES ANOTHER OBJECT OF (1.6.196; [stmt.ranged]/1): `for (const A &e : a)' and `for
%% (A e : a)' over an `int a[2]' and a converting constructor, `for (const std::string &s : names)' over literals, and a class's
%% object by value over an array of its own, `for (S e : ss)', declare the name in each pass -- the temporary made and destroyed
%% there, the copy the copy constructor's -- so the loop is by the index, as a reference to an array's is above. The check's own
%% loop bound the name to the element's bytes: the first read an int as an A with no word, the last copied no string
cpp_stmt_(Ctx, for_each(L, var(N, T0, _), R, S), Out) :- R \= init(_), nb_getval('$cpp_in_lib', no), cpp_range_makes(Ctx, T0, R, NE, ET, _), !, ccl_gensym('$i', Ix),
    For = for(L, decl(base([], [int]), [var(Ix, base([], [int]), int(0))]), bin('<', id(Ix), NE), postinc(id(Ix)), block([declaration(L, none, T0, [var(N, T0, index(R1, id(Ix)))]), S])),   % by the type as the loop writes it: `const auto &x' lost its const (1.6.214)
    (   cpp_fixed_operand(R) -> R1 = R, cpp_stmt(Ctx, For, Out)
    ;   ccl_gensym('$range', Rn), R1 = id(Rn), cpp_range_bound(R, arr(NE, ET), RT), cpp_stmt(Ctx, block([declaration(L, none, RT, [var(Rn, RT, R)]), For]), Out) ).
cpp_stmt_(Ctx, for_each(L, var(N, T0, I), R, S), Out) :- !,
    cpp_type(T0, T), cpp_expr(Ctx, R, R1),
    (   nb_getval('$cpp_in_lib', no), cpp_xvalue_array(R1, R2) -> cpp_stmt(Ctx, for_each(L, var(N, T0, I), '$cpp_walked'(R2), S), Out)   % an array's move by a member, `std::move(s).e': the range's name is an lvalue of the array (1.6.219)
    ;   cpp_class_of_type_of(R1, C), cpp_method(C, size, [], _, _), cpp_method(C, operator('[]'), [int(0)], IxName, _)   % a range-for over an object: by size() and []
    ->  ( cpp_lvalue(R1) -> true ; cpp_refuse(L, range_for_over_a_value(C)) ),
        ccl_declared(IxName, fn(ERet, _, _)), ccl_unref(ERet, ET), cpp_range_type(T, ET, T1), ccl_gensym('$i', Ix),
        For = for(L, decl(base([], [int]), [var(Ix, base([], [int]), int(0))]), bin('<', id(Ix), call(member(R1, size), [])), postinc(id(Ix)),
                  block([declaration(L, none, ET, [var(N, T1, index(R1, id(Ix)))]), S])),
        cpp_stmt(Ctx, For, Out)
    ;   catch(( ccl_type_of(R1, RT0), RT0 \== unknown, ccl_unref(RT0, AT), ccl_resolve_type(AT, arr(NE, ET)) ), _, fail), NE \== none, ( cpp_has_auto(T) -> true ; cpp_class_of_type(ET, _) ), cpp_lvalue(R1)
    ->  (   once(( ck_sub_term(X, R1), compound(X), functor(X, XF, _), memberchk(XF, [assign, postinc, postdec, preinc, predec, stmt_expr]) ))   % a range that calls or writes is made once
        ->  ccl_gensym('$range', Rn), cpp_stmt(Ctx, block([declaration(L, none, ref([], AT), [var(Rn, ref([], AT), R)]), for_each(L, var(N, T0, I), id(Rn), S)]), Out)
        ;   ccl_gensym('$i', Ix), cpp_stmt(Ctx, for(L, decl(base([], [int]), [var(Ix, base([], [int]), int(0))]), bin('<', id(Ix), NE), postinc(id(Ix)), block([declaration(L, none, T0, [var(N, T0, index(R, id(Ix)))]), S])), Out) )
    ;   Out = for_each(L, var(N, T, I), R1, S1), cpp_in_frame(( ccl_declare(N, T), cpp_stmt(Ctx, S, S1) )) ).
%% `return { a, b }': the RESULT TYPE's object, built from the items -- through its constructor where it has one
%% (libc++'s __copy returns `{ __last, __result }', a pair), else the aggregate literal -- and the result it is, elided
cpp_stmt_(Ctx, return(L, I), Out) :- nonvar(I), I = init([item(_, _)]), nb_getval('$cpp_ret', Ret), Ret \== none, cpp_own_braces(Ret, I, E), !, cpp_stmt_(Ctx, return(L, E), Out).   % `return { a };' of the result's own aggregate (1.6.196)
cpp_stmt_(Ctx, return(L, I), Out) :- nonvar(I), I = init([item([], A)]), nonvar(A), A \= init(_), nb_getval('$cpp_in_lib', no), nb_getval('$cpp_ret', Ret), Ret \== none, cpp_braced_through(Ctx, Ret, A), !, cpp_stmt_(Ctx, return(L, A), Out).   % `return {p};' for a reference to p's class, or p's conversion to a scalar (1.6.295)
cpp_stmt_(_, return(L, E), _) :- cpp_lam_void_now, ( E = init(_) -> true ; catch(ccl_type_of(E, T0), _, fail), nonvar(T0), T0 \== unknown, \+ ccl_void_typed(T0), \+ cpp_rhs_unsaid(E) ), !, cpp_refuse(L, fault(['void lambda should not return a value'])).   % `[]() -> void { return 1; }' was built (1.6.214)
cpp_stmt_(_, return(L, init(_)), _) :- nb_getval('$cpp_in_lib', no), cpp_free_fn_now(F, Ret), catch(ccl_resolve_type(Ret, base(_, [void])), _, fail), !, cpp_refuse(L, fault(['void function \'', F, '\' must not return a value'])).   % `void h() { return {}; }' was built (1.6.214)
cpp_stmt_(_, return(L, init(Items)), _) :- nb_getval('$cpp_in_lib', no), nb_getval('$cpp_ret', Ret), Ret \== none, cpp_default_ctor_fault(Ret, init(Items), W), !, cpp_refuse(L, W).   % ... a list that the result's default constructor or a reference member takes not (1.6.62, cpp_default_ctor_fault/3)
cpp_stmt_(Ctx, return(L, init(Items)), _) :- nb_getval('$cpp_in_lib', no), nb_getval('$cpp_ret', Ret), Ret \== none, cpp_explicit_list(Ctx, copy, Ret, Items, W), !, cpp_refuse(L, W).   % (1.6.214)
cpp_stmt_(Ctx, return(L, init(Items)), return(L, E2)) :- nb_getval('$cpp_ret', Ret), Ret \== none, cpp_designated(Items), !,   % `return {.a = 1}': a designated list names the result aggregate's members (0.112), where they were taken in order with their designators dropped
    (   cpp_class_of_type(Ret, C), cpp_class_l(C, cls(_, Data, _, _, _)), cpp_agg_slots(Items, Data, 0, [], _)
    ->  cpp_agg_values(Data, Items, Vs0), cpp_exprs(Ctx, Vs0, Vs), cpp_type(Ret, T), cpp_agg_temp(T, C, Data, Vs, E0)
    ;   cpp_expr(Ctx, init(Items), I0), cpp_set_items(I0, Ret, I1), E0 = compound_lit(Ret, I1) ),
    cpp_temp_elide(E0, E2).
cpp_stmt_(Ctx, return(L, init(Items)), return(L, E2)) :- nb_getval('$cpp_ret', Ret), Ret \== none, cpp_class_of_type(Ret, C0), cpp_has_ctors(C0), cpp_il_braced(C0, Items, ET0), !,   % `return {"a", "b"}' of a vector<string>: the initializer_list constructor FIRST ([over.match.list]; 0.117), the list one argument
    cpp_il_of(C0, cpp_init_list(Ctx, ET0, Items, IL0)), cpp_temporary(Ret, C0, [IL0], E0), cpp_temp_elide(E0, E2).
cpp_stmt_(Ctx, return(L, init(Items)), return(L, E2)) :- nb_getval('$cpp_ret', Ret), Ret \== none, nb_getval('$cpp_in_lib', no), cpp_class_of_type(Ret, C), \+ cpp_has_ctors(C),
    catch(cpp_direct_bases(C, Bs), _, fail), member(B, Bs), atom(B), cpp_has_ctors(B), cpp_agg_member_constructs(C), !,   % ... of an aggregate over a base that constructs: a declaration's own road (1.6.214), its default member initializers run
    cpp_type(Ret, T), ccl_gensym('$tmp', Tmp), cpp_stmt(Ctx, block([declaration(L, none, T, [var(Tmp, T, init(Items))]), expr(L, id(Tmp))]), block(Ss)), cpp_temp_elide(stmt_expr(block(Ss)), E2).
cpp_stmt_(Ctx, return(L, init(Items)), return(L, E2)) :- nb_getval('$cpp_ret', Ret), Ret \== none, !,
    findall(V, member(item(_, V), Items), Vs0), cpp_exprs(Ctx, Vs0, Vs), ( Vs = [V1], cpp_braced_scalar_type(Ret) -> Vs0 = [V0r], cpp_enum_raw_call(V0r, cpp_return_int_ptr(V1)), cpp_narrow_entity(Ret, V1, RetN), cpp_item_at(V0r, cpp_narrow_check(RetN, V1)), ( cpp_narrow_refd(Ret) -> true ; cpp_braced_warn(ret, V0r) ) ; true ),   % a scalar's braced result (1.6.75), at its value's line (1.6.122)
    (   cpp_class_of_type(Ret, C), cpp_has_ctors(C) -> cpp_list_temporary(Ret, C, Vs, E0)
    ;   cpp_class_of_type(Ret, C), cpp_class_l(C, cls(_, Data, _, _, _)), member(member(MT, _, _), Data), cpp_class_of_type(MT, MC), cpp_has_ctors(MC)   % AN AGGREGATE WHOSE MEMBER CONSTRUCTS is built member by member (cpp_aggregate_inits, 0.41's road for a local): the tree's `return _InsertReturnType{end(), false, _NodeHandle()}' put a `__tree_iterator' into a `__tree_const_iterator' member bitwise, where its converting constructor was meant
    ->  cpp_type(Ret, T), ccl_gensym('$ret', Tmp), ccl_declare(Tmp, T), cpp_aggregate_vals(Data, Vs, id(Tmp), L, Inits),
        append([declaration(L, none, T, [var(Tmp, T, none)])|Inits], [expr(L, id(Tmp))], Ss), E0 = stmt_expr(block(Ss))
    ;   findall(item([], V), member(V, Vs), Items1), cpp_list_sans_empty(drop, Ret, init(Items1), I1), cpp_init_convs(Ret, I1, I2), cpp_held_list(Ret, I2, E0) ),   % an aggregate's class items converted to its scalar members (cpp_init_convs, 0.168)
    cpp_temp_elide(E0, E2).
cpp_stmt_(Ctx, return(L, paren(E)), Out) :- !, cpp_stmt_(Ctx, return(L, E), Out).   % `return (x);': the parentheses spoke to the deduction of a decltype(auto) result alone (0.197)
cpp_stmt_(_, return(L, nrvo(N)), block([expr(L, assign('=', id(F), int(1))), return(L, id(N))])) :- !, nb_getval('$cpp_ret', Ret), ( Ret == none -> true ; cpp_at_line(L, cpp_value_copied_check(Ret, id(N), local)) ), cpp_nrvo_flag(N, F).   % THE NAMED RETURN VALUE (0.199, cpp_nrvo/3): it is the result already
cpp_stmt_(_, return(L), _) :- cpp_free_fn_now(F, Ret), \+ catch(ccl_resolve_type(Ret, base(_, [void])), _, fail), !, cpp_refuse(L, ret_novalue(F)).   % C++: `return;' in a non-void function, `return 5;' in a void one (1.6.76; [stmt.return]/2), each in clang++'s words; the first built nothing, LLVM's words, the second the value dropped
cpp_stmt_(_, return(L, E), _) :- cpp_free_fn_now(F, Ret), catch(ccl_resolve_type(Ret, base(_, [void])), _, fail), catch(ccl_type_of(E, T0), _, fail), nonvar(T0), T0 \== unknown, \+ ccl_void_typed(T0), \+ cpp_class_of_type(T0, _), \+ cpp_rhs_unsaid(E), !, cpp_refuse(L, ret_value(F)).   % the value's type as the reader's, no walk of it twice
cpp_stmt_(_, return(L, E), _) :- nonvar(E), E = bool(_), nb_getval('$cpp_in_lib', no), assertz('$cpp_bool_ret'(L)), fail.   % a literal that the program wrote (1.6.218; the lowering's `bool literal returned from 'main'')
%% ... AND A LAMBDA WITH NO RESULT TYPE HAS ONE FOR ALL ITS RETURNS (1.6.214; [expr.prim.lambda.closure]/4, [dcl.spec.auto.general]/11): `[] { return; return 1; }' and `[] { return 1; return 1.5; }' built,
%% in clang++'s words of a lambda; a value of no known type is asked nothing
cpp_stmt_(Ctx, S, _) :- ( S = return(L), E = none ; S = return(L, E) ), cpp_lam_deduced_now(C), \+ cpp_ret_arm_now(E), ( E == none -> T = base([], [void]) ; catch(cpp_unevaluated(cpp_expr(Ctx, E, E1)), _, fail), catch(cpp_deduced_ret(E1, T0), _, fail), T0 \== unknown, cpp_decayed(T0, T) ),
    cpp_ret_spelled(T, H0, HR), ( H0 == nullptr_t -> H = 'std::nullptr_t' ; H = H0 ), ( '$cpp_lam_first'(C, R, RR) -> RR \== HR, cpp_refuse(L, fault(['return type \'', H, '\' must match previous return type \'', R, '\' when lambda expression has unspecified explicit return type'])) ; assertz('$cpp_lam_first'(C, H, HR)), fail ).
cpp_stmt_(Ctx, return(L, E), _) :- cpp_auto_fn_now(Ret), \+ cpp_ret_arm_now(E), catch(cpp_unevaluated(cpp_expr(Ctx, E, E1)), _, fail), catch(cpp_deduced_ret(E1, T), _, fail), T \== unknown, cpp_decayed(T, T1),   % AN `auto' RESULT DEDUCED TWICE (1.6.76; [dcl.spec.auto.general]/11)
    cpp_ret_spelled(T1, H, HR), cpp_ret_spelled(Ret, R, RR), HR \== RR, !, cpp_refuse(L, auto_twice(H, R)).
cpp_stmt_(Ctx, return(L, E), _) :- cpp_lambda_body_now(Ret), \+ cpp_ret_arm_now(E), catch(cpp_unevaluated(cpp_expr(Ctx, E, E1)), _, fail), catch(cpp_deduced_ret(E1, T), _, fail), T \== unknown, cpp_decayed(T, T1),   % ... and a lambda's with no written one (1.6.214; [expr.prim.lambda.general]/5)
    cpp_ret_spelled(T1, H, HR), cpp_ret_spelled(Ret, R, RR), HR \== RR, \+ cpp_ret_enumr(E, R), !, cpp_refuse(L, lambda_ret_twice(H, R)).
%% (after the checks of the returns' one type, which ask the whole conditional and neither arm, 1.6.218: `[](int x) { return x > 2 ? std::optional<int>(x) : std::nullopt; }' has one
%% return of one type, and its second arm was refused `return type 'std::nullopt_t' must match previous return type 'std::optional<int>'')
%% ... a throw arm throws and returns nothing (1.6.284; [expr.cond]/2.1): `return b == 0 ? throw 1 : S(b);' was `no viable conversion from returned value of type 'void''
%% ... A STATIC CONSTANT OF A CLASS RETURNED BY REFERENCE IS THE OBJECT, NOT ITS VALUE ([basic.def.odr]/4; 1.6.300): `const int &s() { return sk; }' over a `static const int sk = 7' returned the address of a temporary that held 7, with no word
cpp_stmt_(Ctx, return(L, E), Out) :- ( E = id(_) ; E = scoped(_, _) ; E = member(_, _) ; E = arrow(_, _) ), nb_getval('$cpp_in_lib', no), nb_getval('$cpp_ret', Ret), nonvar(Ret), Ret = ref(_, _), cpp_static_named(Ctx, E, S), !, cpp_stmt_(Ctx, return(L, deref(addr(S))), Out).
cpp_stmt_(Ctx, return(L, cond(C, A, B)), Out) :- nb_getval('$cpp_ret', Ret), Ret \== none, cpp_class_of_type(Ret, _), !, cpp_cond_arms_check(Ctx, A, B),   % A RETURN OF A CONDITIONAL OVER CLASS ARMS returns each arm on its own ([expr.cond], [class.copy.elision]: the chosen arm's prvalue IS the result object): optional's `value_or' is `return has_value() ? __get() : static_cast<value_type>(...)', and as one value the lvalue arm was copied BITWISE and the temporary arm destroyed under the caller
    (   cpp_cond_temps(Ctx, Ret, C) -> ccl_gensym('$rc', V), cpp_stmt_(Ctx, block([declaration(L, nrvo, Ret, [var(V, Ret, cond(C, A, B))]), return(L, nrvo(V))]), Out)   % the condition's temporaries end after the value is made (1.6.245, cpp_cond_temps/3)
    ;   cpp_ret_arm(A, A1), cpp_ret_arm(B, B1), cpp_ret_arm_stmt(L, A1, SA), cpp_ret_arm_stmt(L, B1, SB), cpp_with_ret_arms([A1, B1], cpp_stmt_(Ctx, if(L, C, SA, SB), Out)) ).   % ... a local named by an arm is copied, never moved from (1.6.214, cpp_ret_arm/2)
%% A RETURN'S VALUE FOR A REFERENCE RESULT IS JUDGED AS A DECLARATION'S INITIALIZER IS (1.6.133; [stmt.return]/2,
%% [dcl.init.ref]/5; cpp_return_ref_check/2 over cpp_ref_init_check/2): `int &f() { return 5; }', `double &h() { return gi; }'
%% over an int, `int &k() { return ci; }' over a const int, `int &&g(int &x) { return x; }' and `S &m() { return S(); }' built
%% -- clang++'s words of the binding. A LOCAL OBJECT RETURNED BY ITS NAME IS READ BY THE LEVEL ([expr.prim.id.unqual]/3,
%% P2266): C++23 reads an object of automatic storage, and an rvalue reference, as an xvalue -- `int &h(int x) { return x; }'
%% is `non-const lvalue reference to type 'int' cannot bind to a temporary of type 'int'' there, and `int &&k() { int x; return
%% x; }' is taken --; below C++23 it is an lvalue, the first taken and the second `rvalue reference to type 'int' cannot bind to
%% lvalue of type 'int'', as clang++ 23 has each
cpp_stmt_(_, return(_, E), _) :- nb_getval('$cpp_in_lib', no), nonvar(E), E \== none, nb_getval('$cpp_ret', Ret), Ret \== none, cpp_return_ref_check(Ret, E), fail.
cpp_stmt_(Ctx, return(L, E), return(L, E2)) :- !, cpp_expr(Ctx, E, E00), ( nb_getval('$cpp_ret', RetV), RetV \== none, cpp_via_derived(RetV, E00, E0) -> true ; E0 = E00 ), ( nb_getval('$cpp_ret', Ret0), Ret0 \== none -> cpp_ref_call_value_check(Ret0, E0), ( cpp_implicitly_movable(E) -> H0 = local ; H0 = copy ), cpp_value_copied_check(Ret0, E0, H0) ; true ),   % a call's class value for a reference result (1.6.134)
    cpp_enum_raw_call(E, cpp_return_int_ptr(E0)), ( nb_getval('$cpp_ret', Ret1), Ret1 \== none, cpp_derived_prvalue(Ret1, E0, _) -> E1 = E0 ; cpp_temp_elide(E0, E1) ), ( nb_getval('$cpp_ret', Ret9), Ret9 \== none, cpp_class_of_type(Ret9, _) -> cpp_copy_init_users(returning, Ret9, E1, L) ; true ),   % (a value that no constructor takes, 1.6.214)
    (   nb_getval('$cpp_ret', Ret), Ret \== none, cpp_class_of_type(Ret, C), cpp_copy_init_conv(returning, Ret, C, [E1], [E2a]), E2a \== E1   % A RETURN IS A COPY-INITIALIZATION (1.6.114; [over.match.copy]/1.2):
    ->  E2 = E2a                                                                                   % the value's conversion function to the class where no constructor takes its class as it is (cpp_copy_init_conv/5)
    ;   nb_getval('$cpp_ret', Ret), Ret \== none, cpp_class_of_type(Ret, C), ccl_type_of(E1, AT), AT \== unknown, \+ cpp_class_of_type_of(E1, C),
        ( cpp_implicitly_movable(E), cpp_class_of_type_of(E1, _), cpp_converting_ctor(C, move(E1)) -> E1a = move(E1) ; cpp_converting_ctor(C, E1), E1a = E1 )   % ... an implicitly movable name as an rvalue first (C++20's P1825: `return m;' into `Box(M x)' moves m into x; 1.6.214: `auto n = std::make_unique<Lit>(a); return n;' for a unique_ptr<Node>, whose constructor takes an rvalue alone, was `no viable conversion')   % A VALUE OF ANOTHER TYPE RETURNED converts through the result class's converting constructor, as a call's argument does (0.66): libc++'s `map::find' returns `__tree_.find(__k)', a __tree_iterator where its iterator is a __map_iterator holding one
    ->  cpp_copy_init_users(returning, Ret, E1, L), cpp_implicit_temp(base([], [typedef(C)]), C, E1a, E2a), cpp_temp_elide(E2a, E2)   % ... never through two user conversions (1.6.113, cpp_copy_init_users/4)
    ;   nb_getval('$cpp_ret', Ret), Ret \== none, cpp_class_of_type(Ret, C), cpp_class_of_type_of(E1, C1), C1 \== C, \+ cpp_class_fits(C1, C), cpp_conv_to(E1, Ret, E2a)   % (never a DERIVED object's, which the result's copy or move constructor slices, below; 0.197) ... or through the VALUE's conversion operator ([class.conv.fct]; 0.108): a coroutine's `return h;' of a coroutine_handle<P> where coroutine_handle<> is the result
    ->  E2 = E2a
    ;   nb_getval('$cpp_ret', Ret), Ret \== none, cpp_overload_marker(E1), cpp_conv_to(E1, Ret, E2a), E2a \== E1, \+ cpp_set_ret_other(E2a, Ret)   % an overload set's name or a function template's, by the result's type ([over.over]/1.5; 1.6.214)
    ->  E2 = E2a
    ;   nb_getval('$cpp_in_lib', no), nb_getval('$cpp_ret', Ret), Ret \== none, cpp_overload_marker(E1), cpp_set_misfit(E1, Ret, WM) -> cpp_refuse(L, WM)
    ;   nb_getval('$cpp_ret', Ret), Ret \== none, \+ cpp_class_of_type(Ret, _), cpp_class_of_type_of(E1, _), cpp_conv_to(E1, Ret, E2a), E2a \== E1   % ... AND A SCALAR RESULT takes the value's conversion function too ([stmt.return]/2, [class.conv.fct]; 0.117): libc++'s `bitset::test' is `bool test(size_t) const { return (*this)[__pos]; }', a __bit_const_reference converting to bool, which was compared with zero as a struct
    ->  E2 = E2a
    ;   nb_getval('$cpp_ret', Ret), Ret \== none, cpp_class_of_type(Ret, C), cpp_ret_constructs(C),
        ( E1 = move(EL0), cpp_lvalue(EL0) -> How = move ; E1 = ccast(_, rref(_, _), EL0), cpp_lvalue(EL0) -> How = move ; nb_getval('$cpp_in_lib', no), E1 \= move(_), cpp_xvalue_object(E1) -> EL0 = E1, How = move ; cpp_lvalue(E1), EL0 = E1, ( cpp_implicitly_movable(E) -> How = move ; How = copy ) ),   % ... and any other xvalue, `return static_cast<T &&>(t);', `return std::forward<T>(t);' and a member of one (1.6.196; [dcl.init.general]/16.6.2): the bits were returned, no move constructor run, and the source and the result both destroyed
          % by value: `return std::move(x)' and an implicitly movable name move, any other lvalue is copied (0.197)
        ( cpp_class_of_type_of(EL0, C1), C1 \== C, cpp_class_fits(C1, C) -> cpp_base_sub(C1, C, EL0, EL) ; EL = EL0 )   % a DERIVED object's base sub-object, which the move constructor takes as its own class's (0.197: `M(const M &)' was chosen, the tie the first declared)
    ->  cpp_copies_made(C, How), (   ( How == move, cpp_copy_ctor(C, rref) -> Arg = move(EL) ; cpp_copy_ctor(C, ref) -> Arg = EL )   % C++'s implicit move out of a local, else its copy, the implicit one of a class whose destructor alone is written too (1.6.214)
        ->  T = base([], [typedef(C)]), cpp_implicit_ctor(C, [Arg], CName), ccl_gensym('$ret', Tmp),
            E2 = stmt_expr(block([declaration(L, none, T, [var(Tmp, T, none)]), expr(L, call(id(CName), [addr(id(Tmp)), EL])), expr(L, id(Tmp))]))
        ;   cpp_refuse(L, return_of_a_class_with_destructor(C)) )
    ;   nb_getval('$cpp_ret', Ret), Ret \== none, cpp_derived_prvalue(Ret, E1, C) -> cpp_slice_made(C, E1, E2)   % ... a prvalue of a derived class, which its own destructor ends (1.6.214): `X h() { return Y(7); }' gave Y's bits and never ran ~Y
    ;   nb_getval('$cpp_ret', Ret), Ret \== none, cpp_class_of_type(Ret, C), cpp_class_of_type_of(E1, C1), C1 \== C, cpp_class_fits(C1, C)   % A DERIVED OBJECT RETURNED AS ITS BASE is its base sub-object, sliced as an assignment slices it (0.197): `M h() { D d; return d; }' stored the D as an M, which LLVM refused
    ->  cpp_base_sub(C1, C, E1, E2)
    ;   E2 = E1 ).
cpp_stmt_(Ctx, label(L, N, S), label(L, N, S1)) :- !, cpp_stmt(Ctx, S, S1).
cpp_stmt_(Ctx, switch(L, E, S), switch(L, E1, S1)) :- !, cpp_expr_temps('$switch'(L, Ctx), E, E9, Ts), ( Ts == [] -> E1 = E9 ; cpp_temps_around(L, Ts, E9, value, E1) ),   % a class's value by its conversion ([stmt.switch]/2; 1.6.196), its temporaries ended before the body
    ( nb_current('$cpp_switch_t', T0) -> true ; T0 = none ), ( nb_getval('$cpp_in_lib', no), E \== id('__tdef_i'), cpp_arm_text(E1, ST) -> ( cpp_scoped_enum_typed(E1, _) -> SK = scoped ; SK = plain ), ST9 = SK-ST ; ST9 = none ), nb_setval('$cpp_switch_t', ST9),   % (none of a template's text whose condition depends, cpp_tdef_s/7: `switch (s.op) { case Op::a: ... }' was `value of type 'Op' is not implicitly convertible to 'int'', 1.6.214)
    ( nb_current('$cpp_switch_pt', P0) -> true ; P0 = none ), ( E == id('__tdef_i') -> P9 = none ; cpp_switch_promoted(E1, P9) ), nb_setval('$cpp_switch_pt', sp(L, P9)),
    ( catch(cpp_stmt(Ctx, S, S1), Err, ( nb_setval('$cpp_switch_t', T0), nb_setval('$cpp_switch_pt', P0), throw(Err) )) -> nb_setval('$cpp_switch_t', T0), nb_setval('$cpp_switch_pt', P0) ; nb_setval('$cpp_switch_t', T0), nb_setval('$cpp_switch_pt', P0), fail ), cpp_switch_enums(E1, S), cpp_switch_dups(L, S, S1).   % a case value twice (1.6.76)
cpp_stmt_(Ctx, case(L, gnu_range(A, B), S), case(L, gnu_range(A2, B2), S1)) :- !, cpp_case_bound(Ctx, A, A1, A2), cpp_case_bound(Ctx, B, B1, B2), cpp_case_narrow(L, [A1, B1]), cpp_stmt(Ctx, S, S1).   % GNU's case range (1.6.79), each bound folded
cpp_stmt_(Ctx, case(L, E, S), case(L, E2, S1)) :- !, cpp_ice_said(L, E), cpp_expr(Ctx, E, E1), cpp_case_type_check(L, E1), cpp_case_narrow(L, [E1]),   % A CASE LABEL IS A CONSTANT EXPRESSION, desugared and folded as any (0.112): libc++ 18's `case __format_spec::__type::__default:' reached the lowering raw
    ( ir_case_ptr(E1) -> E2 = E1 ; catch(( cpp_watched_value(E1, K) -> true ; cpp_const_int(E1, K) ), _, fail), integer(K) -> E2 = int(K) ; cpp_unfolded_said(E1, L, case_nonconst_cpp) ; E2 = E1 ), cpp_stmt(Ctx, S, S1).
cpp_stmt_(Ctx, default(L, S), default(L, S1)) :- !, cpp_stmt(Ctx, S, S1).
cpp_stmt_(Ctx, igoto(L, E), igoto(L, E1)) :- !, cpp_expr(Ctx, E, E1).   % GNU's computed goto (1.6.79)
cpp_stmt_(Ctx, static_assert(L, E, M), static_assert(L, E, M)) :- !, cpp_static_assert(Ctx, L, E, M).
cpp_stmt_(_, S, S).
%% THE BRANCH OF A CONSTANT if THAT IS NOT TAKEN IS CHECKED OUTSIDE A TEMPLATE ([stmt.if]/2; 1.6.294), by its names at least: `if constexpr (false) { int x = zz; }' was taken with no word
cpp_ifc_dropped(L, B) :- ( compound(B), nb_getval('$cpp_in_lib', no), nb_current('$ccl_ifc_plain', Ls), memberchk(L, Ls) -> findall(N, ( ck_sub_term(V, B), compound(V), ( V = var(N, _, _) ; V = param(_, N) ; V = param(_, N, _) ; ( V = bindings(_, _, Bs, _) ; V = bindings(_, Bs) ), is_list(Bs), member(N, Bs) ), atom(N) ), Ds), findall(u(L1, N), cpp_ifc_name(B, L, Ds, L1, N), Us), nb_getval('$cpp_ifc_said', Sd), ( memberchk(L-Us, Sd) -> true ; nb_setval('$cpp_ifc_said', [L-Us|Sd]), cpp_ifc_say(Us) ) ; true ).   % (said once, where the body is walked again)
cpp_ifc_name(id(N), L, Ds, L, N) :- !, atom(N), \+ memberchk(N, Ds), \+ cpp_rc_known(N), catch(dr_tok_undeclared(N), _, fail).
cpp_ifc_name(X, L0, Ds, L, N) :- compound(X), functor(X, F, _), \+ sub_atom(F, 0, _, _, lambda), \+ memberchk(F, [stmt_expr, scoped, tmpl, base, requires, requires_expr, sizeof_type, try, label, goto]),
    ( X = [_|_] -> member(Y, X), L1 = L0 ; X =.. [_|As], ( As = [L9|_], integer(L9), L9 >= L0 -> L1 = L9 ; L1 = L0 ), member(Y, As) ), cpp_ifc_name(Y, L1, Ds, L, N).
cpp_ifc_say([]).
cpp_ifc_say([u(L, N)|Us]) :- W = undeclared_use(N), ( cpp_rc_on -> ir_rc_pend(error(not_lowered(W), where(file, line(L))), file) ; cpp_refuse(L, W) ), cpp_ifc_say(Us).
%% ... A CONDITION THAT READS A PARAMETER, A LOCAL THAT IS NO CONSTANT OR A MEMBER OF `this' IS NO CONSTANT EXPRESSION ([stmt.if]/2, [expr.const]/10; 1.6.291): `template <class T> void f(T t) { if constexpr (t) { } }' was a
%% plain `if' at the run, with no word. Any other that the evaluator does not fold stands as it did
cpp_ifc_unknown(Ctx, L, C) :- ( nb_getval('$cpp_in_lib', no), integer(L), L > 0, cpp_ifc_reads(C, N), cpp_ifc_notes(Ctx, N, L, Ns) -> cpp_refuse(L, with_notes(fault(['constexpr if condition is not a constant expression']), Ns)) ; true ).
cpp_ifc_reads(id(N), N) :- atom(N), !.
cpp_ifc_reads(E, N) :- compound(E), ( E = bin(Op, A, B), atom(Op) -> ( memberchk(Op, ['&&', '||']) -> X = A ; member(X, [A, B]) ) ; E = cond(X, _, _) -> true ; E = cast(_, X) -> true ; E = ccast(_, _, X) -> true ; E =.. [K, X], memberchk(K, [not, neg, bitnot, paren, pos]) ), cpp_ifc_reads(X, N).
cpp_ifc_notes(_, N, L, Ns) :- catch(ccl_declared(N, T), _, fail), nonvar(T), \+ T = fn(_, _, _), \+ catch(ccl_enum_value(N, _), _, fail), \+ cpp_ce_bool(id(N), _), nb_current('$ccl_src_file', F), catch(ccl_nc(id(N), F, L, Ns0), _, fail), !, findall(n(DL, Ws), member(n(_, DL, Ws), Ns0), Ns).
cpp_ifc_notes(Ctx, N, L, [n(L, ['implicit use of ''this'' pointer is only allowed within the evaluation of a call to a ''constexpr'' member function'])]) :- \+ catch(ccl_declared(N, _), _, fail), ( Ctx = in(C, _) -> true ; Ctx = C ), atom(C), catch(cpp_class_l(C, _), _, fail), catch(cpp_data_member(C, N, _), _, fail), \+ catch(cpp_static_member(C, N, _), _, fail).
%% ... a label over a scoped enumeration is of its type, and a scoped enumerator labels no other ([stmt.switch]/2, [expr.const]/10; 1.6.214)
cpp_case_type_check(L, E) :- ( nb_getval('$cpp_in_lib', no), nb_current('$cpp_switch_t', K-T), ( cpp_scoped_enum_typed(E, S) -> ( K == scoped -> S \== T ; true ) ; K == scoped, cpp_arm_text(E, S) ) -> cpp_refuse(L, not_implicitly(S, T)) ; true ).
%% A COMPARISON OF CLASSES THROWN AWAY, `k == j;' through an `operator==' (1.6.214; clang's DiagnoseUnusedComparison of a CXXOperatorCallExpr): the built-in's word, which a call had not
cpp_unused_op(E, E0) :- ( nb_getval('$cpp_in_lib', no), E = bin(Op, A, _), ( E0 = call(F, _) ; E0 = not(call(F, _)) ), ir_cmp_word(Op, K), F = id(N), atom(N), catch(ccl_declared(N, fn(R, _, _)), _, fail), \+ R = ref(_, _), \+ ccl_void_typed(R), ir_cmp_note(K, A, Nt) -> cpp_warn(unused_cmp(K, Nt)) ; true ).
%% ... the built-in `i <=> j' is `three-way comparison result unused', and no word of its made object (1.6.219); a class's is a call
cpp_unused_cmp3(bin('<=>', _, _), E, cast(base([], [void]), E)) :- nb_getval('$cpp_in_lib', no), E = compound_lit(_, _), !, cpp_warn(unused_cmp('three-way', none)).
cpp_unused_cmp3(_, E, E).
%% A CASE'S VALUE THAT THE CONDITION'S PROMOTED TYPE HOLDS NOT IS A NARROWING ([stmt.switch]/2, [expr.const]/10; clang's BuildConvertedConstantExpression;
%% 1.6.214): `case 1L << 40:' of an int, `case -1:' of an unsigned int and `case 18446744073709551615ul:' of a long are clang++'s `case value evaluates to
%% 1099511627776, which cannot be narrowed to type 'int'', a range's bounds too, and the label keeps the value that the type gives it, whose duplicate is
%% said beside; each built. C++98 converts it with C's words, which are said nowhere in C++
cpp_switch_promoted(E, P) :- ( nb_getval('$cpp_in_lib', no), ccl_std(SL), \+ memberchk(SL, [98, 3]), catch(( ccl_type_of(E, T0), T0 \== unknown, ccl_unref(T0, T1), ccl_promote(T1, T2), ccl_resolve_type(T2, P1), ccl_is_integer(P1) ), _, fail) -> P = P1 ; P = none ).
cpp_case_narrow(L, Es) :- ( nb_getval('$cpp_in_lib', no), nb_current('$cpp_switch_pt', sp(_, PT)), PT \== none, cpp_cxx_strict, findall(W, ( member(E, Es), cpp_case_misfit(E, PT, W) ), Ws), Ws \== [] -> ( Ws = [W1, W2] -> cpp_refuse(L, both(W1, W2)) ; Ws = [W1], cpp_refuse(L, W1) ) ; true ).
cpp_case_misfit(E, PT, case_narrow(V, PS)) :- catch(( ccl_type_of(E, T0), T0 \== unknown, ccl_unref(T0, T1), ccl_resolve_type(T1, T), cpp_int_like(T), ir_const_wrapped(E, T, V0), ccl_cast_shape(PT, Bits, Signed), ccl_w_wrap(V0, Bits, Signed, W), ccl_w_cmp(W, V0, O) ), _, fail), O \== (=),
    ( V0 = big(V) -> true ; V = V0 ), ir_type_aka(PT, PS), !.
%% THE WORD OF A CAST THAT IS THROWN AWAY WHERE THE DESUGARING LEAVES NONE (1.6.196; clang's Expr::isUnusedResultAWarning, which asks a cast that
%% calls a constructor for the constructor's attribute alone): `std::move(x);' and `std::forward<T>(x);', which are written as a cast, have their function's
%% word, `ignoring return value of function declared with 'nodiscard' attribute'; `static_cast<C>(v);' of a class, a C-style cast of a class's prvalue
%% to the class and one through a conversion function `expression result unused', a value thrown away beside it, which the lowering says in the body's
%% order; `(C)c;' and `C{c};' of the class's own object and `C();' none
cpp_thrown_away(call(scoped([std], N), _), _, E2, E1) :- ( N == move ; nonvar(N), N = tmpl(forward, _) ), !, cpp_thrown_nd(E2, E1).
cpp_thrown_away(call(_, _), ccast(static, _, _), E2, E1) :- !, cpp_thrown_nd(E2, E1).
cpp_thrown_away(ccast(static, T, _), _, E2, E1) :- \+ T = ref(_, _), \+ T = rref(_, _), cpp_class_of_type(T, C), \+ ( catch('$cpp_attr'(C, W, _), _, fail), ( W == tag ; W = ctor(_) ), \+ cpp_has_dtor(C) ), !, cpp_thrown_said(E2, E1).   % one that a destructor ends is a value to clang, whatever its class asks
cpp_thrown_away(cast(T, X), _, E2, E1) :- cpp_class_of_type(T, C), catch(cpp_class_of_type_of(X, D), _, fail), !, ( D == C -> ( cpp_arg_lvalue(X) -> E1 = cast(base([], [void]), E2) ; catch('$cpp_attr'(C, tag, _), _, fail), \+ cpp_has_dtor(C) -> E1 = E2 ; cpp_thrown_said(E2, E1) ) ; cpp_class_method(D, operator(conv(CT)), _, _, _, _), cpp_class_of_type(CT, C) -> cpp_thrown_said(E2, E1) ; E1 = E2 ).
cpp_thrown_away(braced_temp(call(id(_), [X])), id(_), E2, cast(base([], [void]), E2)) :- X = id(_), !.
cpp_thrown_away(cast(T, X), _, E2, cast(base([], [void]), E2)) :- X = id(_), catch(( ccl_type_of(X, XT), ccl_resolve_type(XT, RX), ccl_resolve_type(T, RT), RX = base(_, [struct(Tg, _)]), RT = base(_, [struct(Tg, _)]) ), _, fail), !.   % a plain struct's too
cpp_thrown_away(braced_temp(call(id(_), [])), compound_lit(T, _), E2, cast(base([], [void]), E2)) :- catch(ir_type_nodiscard(T, ty(N, A)), _, fail), !, cpp_warn(nd(none, fattr_unused(ty(N, A)))).   % a list's `return value', where `C()' is a temporary
cpp_thrown_away(call(id(_), []), compound_lit(T, _), E2, E1) :- !, ( catch(ir_type_nodiscard(T, _), _, fail) -> E1 = E2 ; E1 = cast(base([], [void]), E2) ).   % `C();', where `C{};' is a value thrown away
cpp_thrown_away(X, _, E2, E1) :- nb_getval('$cpp_in_lib', no), cpp_own_literal(X, T1, _), catch(( cpp_type(T1, T2), cpp_class_of_type(T2, C) ), _, fail), cpp_ctorless(C), cpp_dtor(C, _), !, cpp_thrown_said(E2, E1).   % `Q{4};' of an aggregate with a destructor (1.6.214)
cpp_thrown_away(_, _, E, E).
cpp_thrown_said(E, comma(cast(base([], [void]), E), ccast(static, base([], [int]), int(0)))).
cpp_thrown_nd(E, cast(base([], [void]), E)) :- cpp_warn(nd(none, fattr_unused(nodiscard(none)))).
%% ... BY THE FUNCTION THAT THE CALL CHOSE (1.6.193): cpp_call_ret_type/2 knows a name of one function, and `for (int x : g(1))' over `int
%% (&g(int))[3]' beside `double (&g(char))[2]' walked the plain iterator over the reference's own bytes, a sum of garbage with no word. The
%% range is walked unevaluated for its type; an operator's call, `o[3]' and `o()' over a class, is a call too
cpp_range_class_array(Ctx, T0, R, AT) :- \+ ( R = id(N), atom(N), sub_atom(N, 0, _, _, '$range') ), catch(cpp_type(T0, T), _, fail), ( T = base(_, [_]) -> By = value ; ( T = ref(_, T1) ; T = rref(_, T1) ), T1 = base(_, [S1]), S1 \== auto, By = ref ),
    ( By == value -> true ; cpp_class_of_type(T1, _) ), catch(cpp_unevaluated(cpp_expr(Ctx, R, R1)), _, fail), cpp_lvalue(R1), catch(( ccl_type_of(R1, RT0), ccl_unref(RT0, RT), ccl_resolve_type(RT, AT) ), _, fail), AT = arr(NE, ET), NE \== none,
    (   By == ref -> cpp_class_of_type(T1, C), cpp_has_ctors(C), \+ ( cpp_class_of_type(ET, D), cpp_class_fits(D, C) )   % ... a reference to a class that the element is not, whose temporary each pass makes: it was bound to the element's bytes
    ;   ( T = base(_, [auto]) -> cpp_class_of_type(ET, C) ; cpp_class_of_type(T, C) -> true ; T = base(_, [typedef(C)]), atom(C), catch(ccl_tag(C, _), _, fail) ), ( cpp_has_ctors(C) -> true ; cpp_class_of_type(ET, D), D \== C ) ).
cpp_array_under(E, X, id(X), T, I) :- cpp_array_made(E, T, I), !.
cpp_array_under(index(E, K), X, index(P, K), T, I) :- cpp_array_under(E, X, P, T, I).   % ... an element of it, `D &&x = D2{1, 2}[1];', and a member
cpp_array_under(member(E, F), X, member(P, F), T, I) :- cpp_array_under(E, X, P, T, I).
%% an array that an expression makes by its type, as it is read: a compound literal, and a type's name and braces
cpp_array_made(compound_lit(T0, I), T, I) :- I = init(_), catch(( cpp_type(T0, T1), ccl_resolve_type(T1, T), T = arr(_, _) ), _, fail).
cpp_array_made(braced_temp(call(F, As)), T, init(Is)) :- cpp_array_named(F, T0), findall(item([], A), member(A, As), Is), cpp_size_by_init(T0, init(Is), T).
cpp_range_call_array(Ctx, R, AT) :- ( ( R = call(_, _) ; R = ccast(_, rref(_, _), _) ) -> true ; R = index(O, _), catch(cpp_unevaluated(cpp_expr(Ctx, O, O1)), _, fail), cpp_class_of_type_of(O1, _) ), nb_getval('$cpp_in_lib', no),
    catch(( cpp_unevaluated(cpp_expr(Ctx, R, R1)), cpp_range_call_type(R1, RT0), ccl_unref(RT0, AT), ccl_resolve_type(AT, arr(NE, _)) ), _, fail), NE \== none, !.
cpp_range_call_array(_, R, AT) :- R = call(_, _), catch(cpp_call_ret_type(R, RT0), _, fail), catch(( ccl_resolve_type(RT0, ref(_, AT)), ccl_resolve_type(AT, arr(NE, _)) ), _, fail), NE \== none.
cpp_range_call_type(call(id(F), _), RT) :- atom(F), ccl_declared(F, fn(RT, _, _)), !.
cpp_range_call_type(R, RT) :- ccl_type_of(R, RT), RT \== unknown.
%% ... AND AN AUTO REFERENCE OVER THE ARRAY MEMBER OF A CONST OBJECT IS A REFERENCE TO CONST (1.6.215; cpp_auto_ref_const/3): `for (auto &r : m)' in a
%% const member function, whose element is const (cpp_obj_const/2), was `int (&)[3]' and refused, `binds_const(r)'
%% A RANGE-FOR OVER AN ARRAY WHOSE VARIABLE IS DEDUCED HAS THE ELEMENT'S TYPE BEFORE ITS BODY IS WALKED (1.6.214; [stmt.ranged]/1,
%% [dcl.type.auto.deduct]/4): `for (auto p : ps) s += p.sum();' over `P ps[2]', and `for (auto p : pp) p->sum();' over `P *pp[2]', were
%% `no member named 'sum' in 'P'' in the program's words, since the walk of the body knew p by `auto' alone, and `f(x)' of an overloaded
%% name had no type to choose by. It is the loop by an index that it stands for (cpp_stmt_/3's for_each), each element declared as the program
%% declares it -- copied and destroyed where its class says so --, a range with a call in it bound once to a reference
cpp_case_bound(Ctx, E, E1, E2) :- cpp_expr(Ctx, E, E1), ( catch(cpp_const_int(E1, K), _, fail), integer(K) -> E2 = int(K) ; E2 = E1 ).   % a case range's bound, folded as a case label is
%% A FOR'S DECLARATION AND ITS BODY'S OWN BLOCK ARE ONE SCOPE (1.6.76; [stmt.for]/1 by [stmt.pre]/5): a name of the one
%% that the other declares again is clang++'s `redefinition of 'i'', at that declaration's line; the desugaring's block
%% around the loop hides it from the check's ck_form_errors/4
cpp_for_redef(L, Vs, block(Is)) :- nb_getval('$cpp_in_lib', no), findall(Ln-r(N, T, T0), ( member(declaration(Ln, Sto, _, Ws), Is), Sto \== extern, member(var(N, T, _), Ws), atom(N), memberchk(var(N, T0, _), Vs) ), Rs), Rs \== [], !, ( Rs = [L1-r(N1, T1, T01)] -> ck_redef_kind(N1, T1, T01, W0), ( W0 = redef_type(_, A, B) -> W = redef_type(redefinition, N1, A, B) ; W = W0 ), nb_setval('$ir_fail_note', gnotes([n(line(L), ['previous definition is here'])])), cpp_refuse(L1, W) ; cpp_for_redefs(Rs, L) ).   % (one stands at its place, before the body's errors, 1.6.218)
cpp_for_redef(_, _, _).
%% ... each of them, in the types' words where the two differ (1.6.214); the body's own hides the for's where the build goes on
cpp_for_redefs([], _).
cpp_for_redefs([Ln-r(N, T, T0)|Rs], L) :- ck_redef_kind(N, T, T0, W0), ( W0 = redef_type(_, A, B) -> W = redef_type(redefinition, N, A, B) ; W = W0 ), nb_setval('$ir_fail_note', gnotes([n(line(L), ['previous definition is here'])])),
    ( cpp_rc_on -> ir_rc_pend(error(not_lowered(W), where(file, line(Ln))), file) ; cpp_refuse(Ln, W) ), cpp_for_redefs(Rs, L).
%% A SWITCH OVER A CLASS'S VALUE TAKES THE ONE TYPE THAT ITS CONVERSION FUNCTIONS GIVE ([stmt.switch]/2, [conv]/5; 1.6.214): of those to an integral or an enumeration
%% type that are not explicit, one type alone -- of two, `operator int()' and `operator long()', the first declared served --; where only an explicit one is there, clang++'s
%% `switch condition type 'X' requires explicit conversion to 'E'' with its note. A function to a floating type or a pointer is none of them
cpp_switch_value(L, C, E0, E9) :- nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), \+ cpp_closure_class(C), catch(cpp_switch_convs(C, Fs), _, fail), !,
    findall(K, member(cv(no, K, _, _, _), Fs), Is0), sort(Is0, Is),
    (   Is = [_] -> member(cv(no, _, T, _, _), Fs), !, ( cpp_conv_to(E0, T, E9), E9 \== E0 -> true ; E9 = E0 )
    ;   Is == [], Fs = [cv(yes, _, T, O, FL)] -> cpp_switch_word(E0, A), ir_type_aka(T, B), cpp_switch_note(cv(yes, _, T, O, FL), N), cpp_refuse(L, with_notes(switch_explicit(A, B), [N]))
    ;   Is = [_, _|_] -> cpp_switch_word(E0, A), findall(N, ( member(F, Fs), F = cv(no, _, _, _, _), cpp_switch_note(F, N) ), Ns), cpp_refuse(L, with_notes(switch_multiple(A), Ns))
    ;   E9 = E0 ).
cpp_switch_value(_, _, E0, E9) :- ( cpp_scalar_conv(E0, E9) -> true ; E9 = E0 ).
cpp_switch_word(E, A) :- cpp_arg_type(E, T0), ccl_unref(T0, T1), ir_unqual(T1, T), ir_type_aka(T, A).
cpp_switch_note(cv(_, _, T, O, L), n(in(O, L), [W, A, ''''])) :- ir_type_aka(T, A), ( catch(( ccl_resolve_type(T, R), cpp_enum_type(R, _) ), _, fail) -> W = 'conversion to enumeration type ''' ; W = 'conversion to integral type ''' ).
cpp_switch_convs(C, Fs) :- cpp_class(C, cls(_, _, Ms, _, _, _)),
    findall(cv(X, K, T, C, L), ( member(method(L, Qs, _, operator(conv(CT0)), _, _, _), Ms), catch(( cpp_conv_ct(C, CT0, CT), ccl_unref(CT, T), ccl_resolve_type(T, R), ( ccl_is_integer(R) -> true ; cpp_enum_type(R, _) ), ccl_type_canon(T, K) ), _, fail), ( cpp_is_explicit(C, Qs) -> X = yes ; X = no ) ), F1),
    findall(F, ( cpp_base_scope(C, B), cpp_switch_convs(B, F2), member(F, F2), F = cv(_, K2, _, _, _), \+ member(cv(_, K2, _, _, _), F1) ), F3), append(F1, F3, Fs).
%% A CASE OF ANOTHER ENUMERATION THAN THE SWITCH'S (1.6.214; clang's checkEnumTypesInSwitchStmt), said nowhere: `comparison of different enumeration types in switch
%% statement ('C' and 'D')', of two that have a name for linkage; C's enumerator is an int
cpp_switch_enums(E, block(Is)) :- nb_getval('$cpp_in_lib', no), ir_case_list(Is, Rs), ir_enum_side(E, K, S), !, forall(( member(L-CE, Rs), CE \= scoped(_, _), ir_enum_side(CE, K1, S1), K1 \== K, \+ ( CE = id(N), cpp_enum_lists(K, N) ) ), cpp_at_line(L, cpp_warn(enum_switch(S, S1)))).
cpp_switch_enums(_, _).
%% ... none for a name that the switch's own enumeration has too: `enum E { P, Q }' of a class beside `enum Plain { P, Q }' of a namespace, a member function's `switch (e) { case P: }'
%% was of 'Plain', the one enumeration that the unit's table of names holds
cpp_enum_lists(K, N) :- ( is_list(K) -> Ms = K ; catch(ccl_tag(K, Ms), _, fail), is_list(Ms) ), memberchk(enumerator(N, _), Ms), !.
%% A CASE VALUE TWICE (1.6.76): the lowering's ir_case_dups/2 over the labels as written, whose names the words give, and
%% as folded, whose values it compares; the folding replaced an enumerator with its number
cpp_switch_dups(_, block(Is), block(Is1)) :- nb_getval('$cpp_in_lib', no), ck_case_flat(Is, Is8), ck_case_flat(Is1, Is9), ir_case_list(Is8, Rs), ir_case_list(Is9, Fs), length(Rs, N), length(Fs, N), !,
    cpp_case_zip(Rs, Fs, Es), forall(member(L-R-F, Es), assertz('$cpp_case_src'(L, F, R))).   % ... said by the lowering at the switch's end, after its body's errors (1.6.214)
cpp_switch_dups(_, _, _).
cpp_case_zip([], [], []).
cpp_case_zip([L-R|Rs], [_-F|Fs], [L-R-F|Es]) :- cpp_case_zip(Rs, Fs, Es).
%% the arms of a returned conditional, desugared as a return each: the checks of the returns' one type asked the conditional whole (1.6.218)
cpp_with_ret_arms(As, G) :- ( nb_current('$cpp_ret_arms', Old) -> true ; Old = [] ), nb_setval('$cpp_ret_arms', As), ( catch(G, Er, ( nb_setval('$cpp_ret_arms', Old), throw(Er) )) -> nb_setval('$cpp_ret_arms', Old) ; nb_setval('$cpp_ret_arms', Old), fail ).
cpp_ret_arm_now(E) :- nb_current('$cpp_ret_arms', As), member(X, As), X == E, !.
%% a free function of the program whose result is a plain `auto', its body walked now, and the type that its first return
%% deduced (cpp_lambda_ret/3): each later return deduced as that one was, clang++'s `'auto' in return type deduced as
%% 'double' here but deduced as 'int' in earlier return statement' where it deduces another type. A member's walk keeps
%% its deduced type alone
cpp_auto_fn_now(Ret) :- nb_getval('$cpp_in_lib', no), cpp_body_ctx(none), nb_current('$cpp_fsig', fsig(free, _, _, base(Q, [auto]), _, _, _, _)), \+ memberchk(decltype_auto, Q),
    nb_current('$cpp_ret', Ret), Ret \== none, !.
cpp_auto_fn_now(Ret) :- nb_getval('$cpp_in_lib', no), cpp_body_ctx(C), C \== none, nb_current('$cpp_fsig', fsig(member, C, M, _, Ps, _, _, _)), '$cpp_auto_member'(C, M-Ps1), Ps1 == Ps,   % ... and a member's (1.6.78), one overload of the name (1.6.287): `auto f(int)' beside `Ev &f(Ev &)' was held to the other's result
    nb_current('$cpp_ret', Ret), Ret \== none, !.
cpp_lambda_body_now(Ret) :- nb_getval('$cpp_in_lib', no), cpp_body_ctx(C), atom(C), nb_current('$cpp_fsig', fsig(member, C, operator('()'), _, _, _, _, _)), '$cpp_lam_auto'(C), nb_current('$cpp_ret', Ret), Ret \== none, !.
%% (an enumerator of the body's own unnamed enumeration, an int to the body's walk, 1.6.219: `[] { enum { C = 3 }; return C; }' was `return type 'int' must match previous return type 'enum (unnamed ...)'')
cpp_ret_enumr(id(N), R) :- atom(N), catch(ccl_enum_value(N, _), _, fail), sub_atom(R, 0, _, _, 'enum (unnamed').
cpp_ret_spelled(T, A, A) :- cpp_class_of_type(T, C), cpp_closure_spelled(C, A), !.   % a closure by its place, one that two walks of a body made is one (1.6.214)
cpp_ret_spelled(T, A, RA) :- catch(ir_type_text(T, A), _, fail), atom(A), catch(ccl_resolve_type(T, R), _, fail), catch(ir_type_text(R, RA), _, fail), atom(RA).
%% the program's free function whose body is walked now, by its plain name, and its result written: no member, closure,
%% operator or instance, whose words name them otherwise (1.6.76)
%% ... and a member function's, and an instance's by its arguments, `t1<int>' (1.6.214): `struct P { int m() { return; } };' was built. No lambda's, and not a
%% template's definition's, whose function here has a name of the desugaring's own
%% the lambda with a deduced result whose body is walked now, a generic one aside
cpp_lam_deduced_now(C) :- nb_getval('$cpp_in_lib', no), \+ nb_current('$cpp_uneval', yes), cpp_fsig_now(fsig(member, C, operator('()'), _, _, _, _, _)), atom(C), '$cpp_lam_deduced'(C), !.
cpp_lam_void_now :- nb_getval('$cpp_in_lib', no), \+ nb_current('$cpp_uneval', yes), nb_current('$cpp_ret', Ret), nonvar(Ret), Ret \== none, cpp_fsig_now(fsig(member, C, operator('()'), _, _, _, _, _)), atom(C), sub_atom(C, 0, _, _, 'lambda.'), catch(ccl_resolve_type(Ret, base(_, [void])), _, fail), !.
cpp_free_fn_now(F, Ret) :- nb_getval('$cpp_in_lib', no), cpp_cxx_strict, cpp_fsig_now(fsig(K, C, N, _, _, _, _, TA)), ( K == free -> true ; K == member, atom(C), \+ sub_atom(C, 0, _, _, 'lambda.'), \+ cpp_closure_class(C) ), atom(N), \+ sub_atom(N, 0, _, _, 'tdef.'),
    nb_current('$cpp_ret', Ret), Ret \== none, \+ ( ck_sub_term(A, Ret), A == auto ), ( TA = ta(TPs, B), catch(ir_inst_args(TPs, B, As), _, fail) -> atomic_list_concat([N, '<', As, '>'], F) ; F = N ), !.
%% a do's condition is walked at its own line, which the reader noted by the do's (1.6.74, ccl_do_line_note/2): the line of a call that
%% it saw and of a refusal in it, where the line was the body's last statement's
cpp_do_cond_line(L) :- nb_current('$cpp_in_lib', no), nb_current('$ccl_do_lines', Ds), memberchk(L-LC, Ds), !, nb_setval('$cpp_line', LC).
cpp_do_cond_line(_).
%% A CLEANUP'S FUNCTION IS ONE FUNCTION (1.6.8; clang's Sema, handleCleanupAttr): a name of more than one of the program's
%% functions ('$cpp_fn'/5, a key a set of parameters) is refused in clang's words, where the call took the overload that
%% fits the object's address
cpp_cleanup_single(block([expr(_, call(id(F), _))]), L) :- atom(F), findall(K, '$cpp_fn'(F, K, _, _, _), Ks0), sort(Ks0, [_, _|_]), !, cpp_refuse(L, cleanup_not_single(F)).
cpp_cleanup_single(_, _).
cpp_asm_ops(_, [], []).
cpp_asm_ops(Ctx, [op(N, C, E)|Os], [op(N, C, E1)|Os1]) :- cpp_expr(Ctx, E, E1), cpp_asm_ops(Ctx, Os, Os1).
%% A C++ STATIC ASSERTION IS CHECKED (0.198; [dcl.pre]/10): the program's own, where its condition folds -- at file scope, in a block and in
%% an instance's body, which a discarded `if constexpr' branch never is (P2593: `static_assert(false)' there is no error). It was read
%% and never asked: `static_assert(sizeof(int) == 8);' compiled. ... AND A LIBRARY HEADER'S TOO (0.221; [temp.inst]/3, /11: an
%% instance's static assertions are asked where it is made), where its condition folds to false, the header's line no line of the
%% program's file: `std::get<5>' of a `std::array<int, 3>' read past the array's end where clang++ says "Index out of bounds in
%% std::get<> (std::array)", and `std::optional<int &>', `std::variant<int, void>' and libc++ 21's `std::vector<const int>' compiled.
%% They were trusted, never asked. An instance made in an unevaluated walk (cpp_unevaluated/1: a decltype, a noexcept operand)
%% asks none of the library's ([temp.inst]/5: a function's definition is instantiated where it is odr-used, and an unevaluated
%% operand odr-uses nothing), as its body is made there: `std::declval<_Tp>()' of `decltype(...)' met its guard, "std::declval
%% can only be used in an unevaluated context", and refused `std::vector<const int>' over libc++ 18, which clang++ takes
%% ... AND THE PROGRAM'S OWN WHOSE CONDITION DOES NOT FOLD IS REFUSED (0.257; [dcl.pre]/10: the condition is a constant expression), in
%% clang's words: it passed, so a false one compiled wherever the evaluator could not fold it -- `static_assert(f() == 41)' over a
%% constexpr `f' that throws and catches (C++26's P3068, which the evaluator does not have) built and ran, where clang++ 22 refuses
%% it so. A library header's whose condition does not fold is trusted, as it was: this compiler makes instances clang++ does not.
%% The condition is MANIFESTLY CONSTANT-EVALUATED ([expr.const]/20), so it folds with std::is_constant_evaluated() true (cpp_with_ce/1):
%% libc++'s constexpr std::sort takes its constant road, `__partial_sort', where `__libcpp_is_constant_evaluated()' is true, and
%% the run-time one ends in the library's compiled `std::__sort', which no evaluator folds (ftmconstexpr20.cpp, 0.257)
cpp_static_assert(Ctx, L, E, M) :- cpp_ice_said(L, E), ( nb_getval('$cpp_in_lib', no), ck_sub_term(Y0, E), nonvar(Y0), Y0 = requires_expr(RPs, RRs) -> cpp_req_hard(Ctx, RPs, RRs) ; true ), ( nb_getval('$cpp_in_lib', no) -> ( integer(L), L > 0 -> nb_setval('$cpp_line', L) ; true ) ; \+ nb_current('$cpp_uneval', yes) ),
    ( memberchk(E, [nullptr, not(nullptr)]) -> cpp_at_line(L, cpp_warn(null_conv(nullptr, bool))) ; true ), ( nb_getval('$cpp_in_lib', no), \+ ( nb_current('$cpp_making', Mk), Mk \== [] ) -> cpp_at_line(L, cpp_logic_words(Ctx, E)) ; true ),   % (1.6.219)
    nb_setval('$cpp_atom_err', none), cpp_eval_watch, cpp_ub_during(L, catch(( cpp_expr(Ctx, E, E1), ( nb_getval('$cpp_in_lib', no), E = bin(CO, _, _), memberchk(CO, ['==', '!=']), cpp_assert_truth(Ctx, L, E, V0) -> true ; cpp_with_ce(cpp_const_bool(E1, V0)) -> true ; nb_getval('$cpp_in_lib', no), ( cpp_assert_truth(Ctx, L, E, V0) -> true ; cpp_eval_truth(E1, V0) -> true ; cpp_assert_object(E1, E2), cpp_const_bool(E2, V0) ) ) ), _, fail), R, U), ( nb_current('$cpp_atom_err', e(AL, AE)), nb_getval('$cpp_in_lib', no) -> nb_setval('$cpp_atom_err', none), cpp_refuse(AL, AE) ; true ),   % an atomic constraint of another type than bool (1.6.291)
    ( nb_getval('$cpp_eval_why', none), cpp_ub_refused(U, L, ['static assertion expression is not an integral constant expression']) -> V = unfolded ; R == yes, \+ U = ub(_, _) -> V = V0 ; V = unfolded ),   % ... a floating condition by its conversion to a bool, `static_assert(d);' ([conv.bool]; 1.6.196): it was refused
    ( V == false -> true ; V == unfolded, nb_getval('$cpp_in_lib', no) ), \+ ( V == unfolded, nb_current('$cpp_cxfn_hit', yes) ), !,   % (none of a constexpr function with a fault of its own, 1.6.214)
    ( V == unfolded, nb_getval('$cpp_in_lib', no), catch(( cpp_unevaluated(cpp_expr(Ctx, E, E9)), cpp_no_bool(E9, none, T9) ), _, fail) -> cpp_refuse(L, not_contextually_bool(T9)) ; true ),   % a class's value that converts to no bool (1.6.214)
    ( V == unfolded -> ( nb_getval('$cpp_in_lib', no), catch(cpp_eval_said(L, Ns), _, fail) -> Err = static_assert_unfolded(Ns) ; Err = static_assert_unfolded ) ; ( ( M == none ; M = str(_) ) -> ccl_assert_text(M, Text) ; Text = '' ), ( nb_getval('$cpp_in_lib', no) -> ( cpp_assert_unsat(E, L) -> true ; dr_assert_note(E, L, Text) ) ; true ), Err = static_assert_failed(Text) ),
    ( nb_getval('$cpp_in_lib', no) -> L1 = L, ( '$cpp_assert_failed'(_, _) -> true ; assertz('$cpp_assert_failed'(Err, L1)) ) ; L1 = 0 ),
    throw(error(Err, here(none, L1))).
cpp_static_assert(_, _, _, _).
%% ... A CONSTANT INTEGER FOR A LOGICAL OPERATOR'S RIGHT OPERAND THAT THE READ DOES NOT KNOW (1.6.294; clang's -Wconstant-logical-operand): `static_assert(q<1>::v && q<2>::v)' over `static constexpr int v'
cpp_logic_words(Ctx, E) :- ( E = paren(E1) -> cpp_logic_words(Ctx, E1) ; E = not(E1) -> cpp_logic_words(Ctx, E1)
    ; E = bin(Op, A, B), memberchk(Op, ['&&', '||']) -> cpp_logic_words(Ctx, A), cpp_logic_words(Ctx, B), ( \+ ir_logic_const(A, B), cpp_logic_int(Ctx, A), cpp_logic_int(Ctx, B), cpp_quiet_value(Ctx, B, _) -> cpp_warn(logic_const(Op)) ; true ) ; true ).
cpp_quiet_value(Ctx, X, V) :- catch(cpp_unevaluated(( cpp_expr(Ctx, X, X1), cpp_const_value(X1, V0) )), _, fail), ( integer(V0) -> V = V0 ; V0 == bool(true) -> V = 1 ; V0 == bool(false) -> V = 0 ), !.
cpp_logic_int(Ctx, X) :- catch(( cpp_quiet_type(Ctx, X, _, T0), T0 \== unknown, ccl_unref(T0, T), ccl_resolve_type(T, R), ccl_is_integer(R), \+ ir_bool_type(R), \+ cpp_enum_type(R, _) ), _, fail), !.
%% ... a concept-id's, or the first operand of `&&' that fails where it is one (1.6.214; clang's findFailedBooleanCondition): the message alone, and why its constraint does not hold
cpp_assert_unsat(E, L) :- cpp_assert_term(E, E1), cpp_unsat_id(E1, _, _), cpp_unsat(E1, E1, at(line(L), []), 0, because, Ns), nb_setval('$ir_fail_note', gnotes(Ns)).
cpp_assert_term(paren(E), E1) :- !, cpp_assert_term(E, E1).
cpp_assert_term(bin('&&', A, B), E1) :- !, ( cpp_unsat_holds(A) -> cpp_assert_term(B, E1) ; cpp_assert_term(A, E1) ).
cpp_assert_term(E, E).
%% ... THE CONDITION IS CONTEXTUALLY CONVERTED TO bool (1.6.196; [dcl.pre]/10, [conv.bool]/1): an address, a string, a function's name, a
%% captureless closure's pointer, a class's value by its conversion, a floating constant and a null pointer were `static assertion
%% expression is not an integral constant expression', each with the word that clang says of it as a truth value
cpp_assert_truth(_, _, E, V) :- E \== int(0), cpp_assert_null(E, V0), !, V = V0.
cpp_assert_truth(_, L, E, V) :- E = bin(Op, A, B), memberchk(Op, ['==', '!=']), !, ( cpp_assert_null(B, false) -> X = A ; cpp_assert_null(A, false), X = B ),
    ( cpp_assert_null(X, NV) -> true ; ir_never_null(X, _, _), NV = true ), ( NV == false -> Eq = true ; Eq = false ), ( Op == '==' -> V = Eq ; Eq == true -> V = false ; V = true ),
    ( ir_never_null(X, K, N) -> cpp_at_line(L, cpp_warn(null_cmp(K, N, Op, V))) ; true ).
cpp_assert_truth(_, L, E, true) :- ir_never_null(E, K, N), !, cpp_at_line(L, cpp_warn(ptr_bool(K, N))).
cpp_assert_truth(Ctx, L, E, V) :- cpp_expr(Ctx, not(not(E)), E2), cpp_with_ce(cpp_const_bool(E2, V)), ( catch(( ccl_type_of(E, T), ir_const_conv_word(E, T, base([], [bool]), W) ), _, fail) -> cpp_at_line(L, cpp_warn(W)) ; true ).
%% the truth of what is known null or not with no word: a null pointer, a string, a place in one, a closure's pointer
cpp_assert_null(nullptr, false).
cpp_assert_null(X, false) :- X == int(0).
cpp_assert_null(cast(ptr(_, _), X), false) :- X == int(0).
cpp_assert_null(X, true) :- compound(X), ( ccl_string_item(X) ; X = addr(index(S, I)), ccl_string_item(S), ccl_const_eval(I, _) ; X = pos(lambda(Cs, _, _, _)), is_list(Cs), \+ ( member(C, Cs), C \= at(_, _) ) ), !.
%% ... over a class's object by its operator bool or its conversion to an arithmetic type ([dcl.pre]/10, contextually converted; 1.6.214)
cpp_assert_object(E, E1) :- nb_getval('$cpp_in_lib', no), cpp_class_of_type_of(E, _), ( cpp_to_bool(E, E1), E1 \== E -> true ; cpp_scalar_conv(E, E1) ).
%% A STRUCTURED BINDING PACK (C++26, [dcl.struct.bind]/1, P1061; 0.198): `auto [a, ...xs, z] = e' -- the pack is the elements the other
%% names leave, each a binding of its own, `xs$1' ... `xs$k'; the statements after the declaration name xs as the pack of them, a
%% parameter pack's way (cpp_stmts, over '$cpp_bindpack': a fold, `sizeof...(xs)', an expansion `f(xs...)', `xs...[I]')
cpp_binding_names(L, T, Ns0, Ns) :- append(Pre, [pack(X)|Post], Ns0), !,
    ( cpp_binding_count(T, K0) -> true ; cpp_refuse(L, bindings_of(T)) ),
    length(Pre, K1), length(Post, K2), KP is K0 - K1 - K2, ( KP >= 0 -> true ; cpp_refuse(L, bindings_count(K0)) ),
    findall(XN, ( between(1, KP, I), atomic_list_concat([X, '$', I], XN) ), XNs), findall(id(XN), member(XN, XNs), Ids),
    append([Pre, XNs, Post], Ns), nb_setval('$cpp_bindpack', [X-vpack(Ids)]).
cpp_binding_names(_, _, Ns, Ns).
cpp_binding_count(T, K) :- cpp_tuple_size(T, K), !.
cpp_binding_count(T, K) :- cpp_class_of_type(T, C), !, cpp_bind_class(C, 16, C1), cpp_class_l(C1, cls(_, Data, _, _, _)), findall(M, ( member(member(_, M, _), Data), M \== '$base', M \== '$vptr', M \== anon ), Ms), length(Ms, K).
cpp_binding_count(T, K) :- ccl_resolve_type(T, base(_, [struct(_, SMs)])), findall(M, member(member(_, M, _), SMs), Ms), length(Ms, K).
%% THE CLASS WHOSE MEMBERS A BINDING NAMES IS THE ONE THAT HAS ANY (1.6.214; [dcl.struct.bind]/5: "all of E's non-static data members shall be direct members of E or of the same base class of
%% E"): `struct D : B { }; auto [a, b] = d;' was `bindings_count', a valid program refused
cpp_bind_class(C, K, D) :- ( cpp_bind_own(C, [_|_]) -> D = C ; K > 0, K1 is K - 1, cpp_base_scope(C, B), cpp_bind_class(B, K1, D), cpp_bind_own(D, [_|_]) -> true ; D = C ).
cpp_bind_own(C, Ms) :- catch(cpp_class_l(C, cls(_, Data, _, _, _)), _, fail), findall(M, ( member(member(_, M, _), Data), M \== '$base', M \== '$vptr', M \== anon, \+ ( atom(M), sub_atom(M, 0, _, _, '$base') ) ), Ms).
%% ... AND WHAT NO BINDING TAKES IS SAID IN CLANG++'S WORDS (1.6.214; Sema's CheckBindings: the array's count, the tuple protocol's, a type that is no class, the bases, the members' count,
%% then each member's access): each was `not lowered yet: bindings_count' or built -- a class whose base has members beside its own, a private member and a private base
cpp_bind_check(Ctx, L, T, Tc, Ns) :- nb_getval('$cpp_in_lib', no), \+ memberchk(pack(_), Ns), length(Ns, K), catch(cpp_bind_fault(Ctx, T, Tc, K, Ps, Nt), _, fail), !, nb_setval('$ir_fail_note', Nt), cpp_refuse(L, fault(Ps)).
cpp_bind_check(_, _, _, _, _).
cpp_bind_fault(Ctx, T, Tc, K, Ps, Nt) :- ir_type_aka(Tc, S), catch(ccl_resolve_type(T, R), _, fail),
    (   R = arr(NE, _) -> ccl_const_eval(NE, N), integer(N), cpp_bind_counts(S, N, K, Ps), Nt = none
    ;   cpp_tuple_size(T, N) -> cpp_bind_counts(S, N, K, Ps), Nt = none
    ;   cpp_class_of_type(T, C) -> cpp_bind_class_fault(Ctx, C, S, K, Ps, Nt)
    ;   R = base(_, [struct(_, SMs)]) -> is_list(SMs), findall(M, ( member(member(_, M, _), SMs), M \== anon ), Ms), length(Ms, N), cpp_bind_counts(S, N, K, Ps), Nt = none
    ;   R = base(_, [union(_, _)]) -> Ps = ['cannot bind union type \'', S, '\''], Nt = none
    ;   ( R = ptr(_, _) ; R = base(_, [X|_]), ( memberchk(X, [int, char, float, double, long, short, bool, unsigned, signed, wchar_t]) ; compound(X), functor(X, enum, _) ) ) -> Ps = ['cannot bind non-class, non-array type \'', S, '\''], Nt = none ).
cpp_bind_counts(S, N, K, ['type \'', S, '\' binds to ', N, E, ', but ', O, K, W]) :- N =\= K, ( N =:= 1 -> E = ' element' ; E = ' elements' ), ( K < N -> O = 'only ' ; O = '' ), ( K =:= 1 -> W = ' name was provided' ; W = ' names were provided' ).
cpp_bind_class_fault(Ctx, C, S, K, Ps, Nt) :- \+ cpp_lib_class(C), findall(B, ( cpp_bind_base(C, 16, B), cpp_bind_own(B, [_|_]) ), Bs0), sort(Bs0, Bs1), findall(B, ( member(B, Bs0), memberchk(B, Bs1) ), Bs), cpp_bind_own(C, Own),
    (   Own = [_|_], Bs = [B|_] -> dr_class_spelled(B, SB), Ps = ['cannot bind class type \'', S, '\': both it and its base class \'', SB, '\' have non-static data members'], Nt = none
    ;   Own == [], Bs = [B1|R], member(B2, R), B2 \== B1 -> dr_class_spelled(B1, S1), dr_class_spelled(B2, S2), Ps = ['cannot bind class type \'', S, '\': its base classes \'', S1, '\' and \'', S2, '\' have non-static data members'], Nt = none
    ;   ( Own == [], Bs = [D|_] -> cpp_bind_own(D, Ms) ; D = C, Ms = Own ),
        (   D \== C, cpp_base_access(C, D, A), A \== (public), \+ cpp_may_access(Ctx, C, A, '$ctor', none) -> dr_class_spelled(D, SD), dr_class_spelled(C, SC), Ps = ['cannot bind members of inaccessible base class \'', SD, '\' of \'', SC, '\''], Nt = none
        ;   length(Ms, N), cpp_bind_counts(S, N, K, Ps) -> Nt = none
        ;   member(M, Ms), atom(M), catch('$cpp_acc'(D, M, A), _, fail), A \== (public), \+ cpp_may_access(Ctx, D, A, M, obj(D)), dr_class_spelled(D, SD), Ps = ['cannot bind ', A, ' member \'', M, '\' of \'', SD, '\''], ( catch(cpp_acc_noted(D, M, A, Nt), _, fail) -> true ; Nt = none ) ) ).
cpp_bind_base(C, K, B) :- K > 0, K1 is K - 1, cpp_base_scope(C, B0), ( B = B0 ; cpp_bind_base(B0, K1, B) ).
%% ... AT NAMESPACE SCOPE (1.6.214): the hidden object, an array's copy made element by element, and what the I-th name refers to -- with the referenced type that decltype gives
cpp_file_bind_obj(Ctx, HT, E, Qs, AT, I) :- HT = base(_, [auto]), catch(( cpp_unevaluated(cpp_expr(Ctx, E, E1)), cpp_arg_type(E1, T0), ccl_unref(T0, T1), ccl_type_of(E1, T2) ), _, fail), ( member(T, [T2, T1]), ccl_unref(T, T3), catch(ccl_resolve_type(T3, arr(NE0, ET)), _, fail) ), !,
    cpp_cv_top(Qs, arr(NE0, ET), AT), cpp_file_bind_items(AT, E, I).
cpp_file_bind_obj(_, HT, E, _, HT, E).
cpp_file_bind_items(T, E, init(Is)) :- catch(ccl_resolve_type(T, arr(NE, ET)), _, fail), !, ccl_const_eval(NE, N), N1 is N - 1, findall(item([], X), ( between(0, N1, K), cpp_file_bind_items(ET, index(E, int(K)), X) ), Is).
cpp_file_bind_items(_, E, E).
cpp_file_binding(L, O, I, Ns, Qs, VT, E, RT) :- cpp_expr(none, O, O1), ccl_type_of(O1, T0), ( T0 = ref(_, T1) -> TT = T0 ; T0 = rref(_, T1) -> TT = T0 ; T1 = T0, TT = T1 ), cpp_type(T1, Tc), ccl_strip_quals(Tc, T), length(Ns, K), I0 is I - 1,
    ( I =:= 1 -> cpp_bind_check(none, L, T, Tc, Ns) ; catch(cpp_bind_check(none, L, T, Tc, Ns), _, fail) -> true ; cpp_refuse(L, bindings_count(K)) ),   % (its fault said once, by the first name)
    (   ( cpp_rec_tag(T, TC), \+ cpp_lib_class(TC), \+ cpp_tuple_quals_lib -> TS0 = Tc ; TS0 = T ), cpp_tuple_size(TS0, K0) -> ( K0 =:= K -> true ; cpp_refuse(L, bindings_count(K)) ), cpp_binding_elem_type(I0, T, Tc, RT), O1 = id(Tmp), cpp_binding_element(T, TT, Tmp, I0, RT, VT, E)
    ;   catch(( ccl_resolve_type(T1, arr(NE0, ET)), ccl_const_eval(NE0, NE) ), _, fail), integer(NE) -> ( NE =:= K -> true ; cpp_refuse(L, bindings_count(K)) ), E = index(O1, int(I0)), cpp_binding_vt(ET, none, Qs, VT), RT = ET
    ;   (   cpp_class_of_type(T, C) -> cpp_bind_class(C, 16, C1), cpp_class_l(C1, cls(_, Data, _, _, _)), findall(M-MT-W, ( member(member(MT, M, W), Data), M \== '$base', M \== '$vptr', M \== anon ), Ms)
        ;   ccl_resolve_type(T, base(_, [struct(_, SMs)])) -> findall(M-MT-W, ( member(member(MT, M, W), SMs), M \== anon ), Ms)
        ;   cpp_refuse(L, bindings_of(T)) ),
        ( length(Ms, K) -> true ; cpp_refuse(L, bindings_count(K)) ), nth1(I, Ms, M1-MT1-W1), ( W1 == none ; W1 == no_unique_address ; cpp_refuse(L, binding_bit_field(M1)) ), !, E = member(O1, M1), cpp_binding_vt(MT1, none, Qs, VT), cpp_binding_rt(MT1, Tc, Qs, RT) ).
%% THE TUPLE PROTOCOL ([dcl.struct.bind]/4): where `std::tuple_size<E>::value' is a constant, THAT many bindings
%% are asked for and each is `get<i>(e)', a reference to what the get answers -- a tuple keeps its elements in its
%% BASES (one `__tuple_leaf' per element) and has no data member of its own, so the member road found none and
%% refused bindings_count. An E that is no tuple simply has no such constant, and the member road stands.
%% ... A PLAIN STRUCT HAS IT TOO, AND A CLASS'S MEMBER `get' COMES FIRST (1.6.196; [dcl.struct.bind]/4): `std::tuple_size<W>' over `struct W { int
%% a; };' was not asked, so the names were its members -- `bindings_count' where the protocol has another count, the members' values and
%% types where it has the same, with no word --, a tuple_size whose value is an enumerator gave none, and `x.get<I>()' was never called
cpp_tuple_size(T, K) :- cpp_tuple_tag(T, _), once(catch(cpp_tuple_size_(T, K), _, fail)).
cpp_tuple_tag(T, C) :- cpp_class_of_type(T, C), !.
cpp_tuple_tag(T, C) :- catch(ccl_resolve_type(T, base(_, [struct(C, _)])), _, fail), atom(C), C \== anon.
%% ... AND ITS `get' IS FOUND BY ARGUMENT-DEPENDENT LOOKUP ([dcl.struct.bind]/4; 0.132), in the namespace of E's class,
%% which the flattening keys apart where it collides: `subrange''s `get' is libc++'s `ranges.get', and `auto [__begin,
%% __end] = ranges::search(...)' in split_view's `__find_next' found only std's 44 overloads (deduction_failed(tuple))
%% ... THE PROGRAM'S OWN PROTOCOL (1.6.196; [dcl.struct.bind]/7): a member template `get' whose first parameter is a value's is called on the
%% hidden object, `e.get<0>()', else the `get<0>(e)' that the argument finds; the object is an xvalue where the binding holds it by value, and
%% each name `auto &&' over the call, or a const one's reference to const, so that a get which answers a value keeps it as the name's own object. A member get was `not lowered yet:
%% template_without_body(get)', and one that answers a value no reference bound
cpp_binding_element(T, TT, Tmp, I, RT, VT, Get) :- nb_getval('$cpp_in_lib', no), cpp_rec_tag(T, C), \+ cpp_lib_class(C), !, ( RT \== none, cpp_type_const(RT), RT \= ref(_, _), RT \= rref(_, _) -> VT = ref([], base([const], [auto])) ; VT = rref([], base([], [auto])) ),
    ( TT = ref(_, _) -> E = id(Tmp) ; E = ccast(static, rref([], TT), id(Tmp)) ),
    cpp_binding_init(T, E, I, Get).
cpp_binding_element(T, _, Tmp, I, _, ref([], base([], [auto])), Get) :- cpp_binding_init(T, id(Tmp), I, Get).
%% a name's tuple_element<i, E>::type, E with the head's qualifiers: decltype of `const auto [a, b] = pair;''s a was `int' for clang++'s `const int'
cpp_binding_elem_type(I, T, Tc, RT) :- member(X, [Tc, T]), catch(( cpp_instantiate_class(tuple_element, [int(I), X], TE), cpp_class_typedef(TE, type, RT0), ccl_resolve_type(RT0, RR) ), _, fail), !,
    RT = RT0.
cpp_binding_elem_type(_, _, _, none).
%% ... and the name that clang++'s words have for a name's type, `std::tuple_element<0UL, const std::pair<int, int>>::type' (1.6.196; dr_tup_name/5)
cpp_tuple_named(L, Ns, Tc, RTs) :- ( nb_getval('$cpp_in_lib', no), catch(ir_type_aka(Tc, E), _, fail), \+ sub_atom(E, _, _, _, 'aka')
    -> forall(( member(N-RT, RTs), RT \== none, nth0(I, Ns, N), ccl_unref(RT, RT0), catch(( cpp_type(RT0, RT2), ccl_type_canon(RT2, RT1), ir_type_aka(RT1, S) ), _, fail), atom(S), \+ sub_atom(S, _, _, _, 'aka') ), ( atomic_list_concat(['std::tuple_element<', I, 'UL, ', E, '>::type'], X), assertz('$cpp_tup_name'(N, L, X, S)) )) ; true ).
%% ... a name of the tuple protocol is a reference to tuple_element<i, E>::type ([dcl.struct.bind]/7; 1.6.294), which a `get' that gives a const place for a type with no const does not bind: `auto [a] = t;' over
%% `const int &get(const T &)' and a tuple_element of int was taken with no word, a const name
cpp_bind_drops(L, RTs) :- ( nb_getval('$cpp_in_lib', no), member(N-RT, RTs), atom(N), RT \== none, '$cpp_tup_name'(N, L, X, S), ( RT = ref(_, RT0) -> true ; RT = rref(_, RT0) -> true ; RT0 = RT ), \+ cpp_type_const(RT0), ccl_declared(N, T), ( T = ref(_, T1) ; T = rref(_, T1) ), cpp_type_const(T1), cpp_strip_quals(T1, _, T2), cpp_type(RT0, RT1), cpp_same_type(T2, RT1)
    -> ir_type_aka(T1, A), cpp_refuse(L, with_notes(fault(['binding reference of type \'', X, '\' (aka \'', S, '\') to value of type \'', A, '\' drops \'const\' qualifier']), [n(L, ['in implicit initialization of binding declaration \'', N, '\''])])) ; true ).
%% the library's tuple_size of a const type, which asks the type's own, is declared
cpp_tuple_quals_lib :- catch('$cpp_spec'(tuple_size, _, Pat, _), _, fail), ck_sub_term(X, Pat), X == '__enable_if_tuple_size_imp', !.
cpp_binding_get(T, G) :- cpp_tuple_tag(T, C), !, cpp_adl_fn(C, get, G).
cpp_binding_get(_, get).
%% the initializer of the I-th name: the class's own `get' where it has a member template of that name over a value, else the function
cpp_binding_init(T, E, I, call(member(E, tmpl(get, [int(I)])), [])) :- cpp_class_of_type(T, C), cpp_member_get(C, 8), !.
cpp_binding_init(T, E, I, call(tmpl(G, [int(I)]), [E])) :- cpp_binding_get(T, G).
cpp_member_get(C, _) :- '$cpp_mt'(C, get, [tparam(K, _, _)|_], _), \+ memberchk(K, [type, pack, template]), !.
cpp_member_get(C, K) :- K > 0, K1 is K - 1, cpp_base_scope(C, B), cpp_member_get(B, K1), !.
cpp_tuple_size_(T, K) :- cpp_template(tuple_size, _, _), cpp_instantiate_class(tuple_size, [T], C), ( cpp_static_const(C, value, V) -> true ; cpp_expr(none, scoped([C], value), V) ), ccl_const_eval(V, K).   % ... an enumerator's too (1.6.196)
cpp_binding_vt(MT, _, _, ref([], base([], [auto]))) :- ( MT = ref(_, _) ; MT = rref(_, _) ), !.
cpp_binding_vt(MT, _, _, ref([], base([], [auto]))) :- catch(ccl_resolve_type(MT, arr(_, _)), _, fail), !.   % ... AND A BINDING TO AN ARRAY MEMBER IS THE ARRAY (1.6.134; [dcl.struct.bind]/5): the member of the hidden object, never a pointer to its first element -- its size the array's, its elements const where the binding's head is
cpp_binding_vt(_, W, Qs, base(Qs, [auto])) :- \+ ccl_plain_width(W), !.   % ... a bit-field's a copy, which no reference names, with the head's qualifiers (1.6.186)
cpp_binding_vt(_, _, Qs, ref([], base(Qs, [auto]))).   % ... a reference with the head's qualifiers, so that a volatile head's names read and write their members as volatile, as clang++'s (1.6.186)
cpp_cv_top(Qs, base(Q0, S), base(Q, S)) :- !, union(Qs, Q0, Q).
cpp_cv_top(Qs, ptr(Q0, X), ptr(Q, X)) :- !, union(Qs, Q0, Q).
cpp_cv_top(Qs, arr(N, E0), arr(N, E)) :- !, cpp_cv_top(Qs, E0, E).
cpp_cv_top(_, T, T).
%% ... A NAME'S REFERENCED TYPE, decltype's of it (1.6.186; [dcl.type.decltype]/1.1): the member's declared type, with the hidden
%% object's qualifiers and the head's where it is no reference; the tuple protocol's tuple_element<i, E>::type. decltype named the
%% reference that a name is, `int &' of `auto &[a, b] = s;' and of `auto [u, v] = pair;', where clang++'s is `int'
cpp_binding_rt(MT, T, Qs, RT) :- ( T = base(Q0, _) -> true ; Q0 = [] ), union(Q0, Qs, Q1), ( Q1 == [] -> RT = MT ; cpp_cv_top(Q1, MT, RT) ).   % a pointer's and an array's too (1.6.214): `const auto &[a, p] = s;''s are `const int[3]' and `int *const'
%% ... a mutable member is const in no object (1.6.282; [dcl.stc]/9): `const auto [a, b] = S{1, 2}; a = 5;' over a mutable a was `cannot assign to variable 'a''
cpp_bind_quals(T, M, Qs, QsM, TM) :- cpp_class_of_type(T, C), cpp_bind_class(C, 16, C1), cpp_class(C1, cls(_, _, Ms, _, _, _)), memberchk(mutable(M), Ms), !, subtract(Qs, [const], QsM), ccl_strip_quals(T, TM).
cpp_bind_quals(T, _, Qs, Qs, T).
%% the hidden object of `auto [a, b] = arr;', each element from the array's own, a row's elements too (1.6.214; [dcl.struct.bind]/1): `int m[2][3];' made its rows of pointers
cpp_bind_array_copy(E, T, init(Is)) :- catch(( ccl_resolve_type(T, arr(NA0, ET)), ccl_const_eval(NA0, NA) ), _, fail), integer(NA), NA > 0, NA1 is NA - 1,
    findall(item([], V), ( between(0, NA1, I), ( cpp_bind_array_copy(index(E, int(I)), ET, V0) -> V = V0 ; V = index(E, int(I)) ) ), Is).
cpp_mark_bindings(Ns) :- cpp_mark_bindings(Ns, []).
cpp_mark_bindings(Ns, RTs) :- ( is_list(Ns), ccl_locals([_|_]) -> forall(( member(N, Ns), atom(N), N \== '_' ), ( memberchk(N-RT, RTs), RT \== none -> ccl_declare('$bn'(N), rt(RT)) ; ccl_declare('$bn'(N), binding) )) ; true ).
cpp_coro_ret(return(L, E), coro_ret(L, E)) :- !.
cpp_coro_ret(block(Ss0), block(Ss)) :- append(Front, [Last0], Ss0), cpp_coro_ret(Last0, Last), !, append(Front, [Last], Ss).
cpp_promise_class(C) :- ccl_declared('$promise', T), cpp_class_of_type(T, C).
%% A COROUTINE'S PROMISE IS ASKED FOR ITS MEMBERS IN CLANG++'S ORDER (1.6.91; [dcl.fct.def.coroutine]/5-/9), before the skeleton
%% calls them: initial_suspend, final_suspend, the first co_return's return_void or return_value, unhandled_exception and
%% get_return_object, each at the function's line but the co_return's at its own; a missing unhandled_exception is clang++'s
%% `'promise_type' is required to declare the member 'unhandled_exception()''. They were named in the skeleton's order by the
%% lowering's `no member named', get_return_object first. A library's promise is not asked
cpp_coro_members_check(PT, Ss) :- catch(cpp_type(PT, T), _, fail), cpp_class_of_type(T, C), \+ cpp_lib_class(C), !, cpp_coro_fn_line(FL),
    ( catch(ir_type_aka(base([], [typedef(C)]), A), _, fail) -> true ; A = C ), findall(ML-W, cpp_coro_member_missing(C, A, Ss, FL, ML, W), Fs0),
    ( Fs0 \== [] -> Fs = Fs0 ; findall(ML-W, cpp_coro_member_late(C, A, FL, ML, W), Fs1), ( Fs1 = [F1|_] -> Fs = [F1] ; Fs = [] ) ),
    ( Fs == [] -> true ; Fs = [L1-W1] -> cpp_refuse(L1, W1) ; Fs = [L1-_|_], cpp_refuse(L1, faults(Fs)) ).   % each `co_return' whose member is not there after the first of the suspends (1.6.219)
cpp_coro_members_check(_, _).
cpp_coro_fn_line(FL) :- ( nb_current('$cpp_item_line', FL0), integer(FL0) -> ( nb_current('$ccl_fnlines', Fs), memberchk(fl(FL0, NL), Fs) -> FL = NL ; FL = FL0 ) ; FL = 0 ).   % the declarator's line (1.6.98, ccl_fn_line_note/2)
cpp_coro_promised(Ret, Params, PT) :- nb_getval('$cpp_in_lib', no), \+ catch('$cpp_spec'(coroutine_traits, _, _, _), _, fail), \+ catch(( cpp_type(PT, T), cpp_class_of_type(T, _) ), _, fail), findall(X, ( member(P, Params), cpp_coro_param_type(P, X) ), Ts),
    findall(S, ( member(Y, [Ret|Ts]), catch(cpp_type(Y, Y1), _, fail), ir_type_aka(Y1, S) ), Ss), length(Ts, N), length(Ss, N1), N1 =:= N + 1, !, atomic_list_concat(Ss, ', ', S1), cpp_coro_fn_line(FL), cpp_refuse(FL, fault(['this function cannot be a coroutine: ''std::coroutine_traits<', S1, '>'' has no member named ''promise_type''']) ).
cpp_coro_promised(_, _, _).
cpp_coro_member_missing(C, _, _, FL, FL, with_notes(fault(['the coroutine promise type \'', P, '\' declares both \'return_value\' and \'return_void\'']), [n(in(C, L1), ['member \'return_void\' first declared here']), n(in(C, L2), ['member \'return_value\' first declared here'])])) :- cpp_class(C, cls(_, _, Ms, _, _, _)), member(method(L1, _, _, return_void, _, _, _), Ms), member(method(L2, _, _, return_value, _, _, _), Ms), !, cpp_class_bare(C, P).   % ([dcl.fct.def.coroutine]/6; 1.6.294)
cpp_coro_member_missing(C, A, _, FL, FL, member_ref_none(M, A)) :- once(( member(M, [initial_suspend, final_suspend]), \+ cpp_has_member(C, M) )).
cpp_coro_member_missing(C, A, Ss, _, RL, member_ref_none(M, A)) :- cpp_co_word(Ss, co_return(RL, E)), ( E == none -> M = return_void ; M = return_value ), \+ cpp_has_member(C, M).
cpp_coro_member_late(C, _, FL, FL, with_notes(fault(['the expression \'co_await __promise.final_suspend()\' is required to be non-throwing']), [n(in(C, L1), ['must be declared with \'noexcept\''])])) :- cpp_class(C, cls(_, _, Ms, _, _, _)), findall(L-Qs, member(method(L, Qs, _, final_suspend, [], _, _), Ms), [L1-Qs1]), \+ ( member(Q, Qs1), ( Q == noexcept ; Q = noexcept(_) ) ).   % ([dcl.fct.def.coroutine]/15; 1.6.294)
cpp_coro_member_late(C, A, FL, FL, member_ref_none(get_return_object, A)) :- \+ cpp_has_member(C, get_return_object).
cpp_coro_member_late(C, A, FL, FL, with_notes(coro_required_member(P, unhandled_exception), [n(class(C), ['\'', P, '\' defined here'])])) :- \+ cpp_has_member(C, unhandled_exception), atomic_list_concat(Ps, '::', A), last(Ps, P).
%% the coroutine's words of a body in their order, no lambda's
cpp_co_word(T, W) :- compound(T), ( ( T = co_return(_, _) ; T = co_await(_) ; T = co_yield(_) ), W = T ; \+ T = lambda(_, _, _, _), T =.. [_|As], member(A, As), cpp_co_word(A, W) ).
%% A BODY THAT CAN BE NO COROUTINE (1.6.219; [basic.start.main]/3, [dcl.fct.def.coroutine]/1, /3, clang's ActOnCoroutineBodyStart): main's, `'co_return' cannot be used in the 'main'
%% function'; one of a file with no <coroutine>, at each of the three words, where the promise's first member was asked; and one whose result has no promise_type
cpp_coro_can(Ss) :- nb_getval('$cpp_in_lib', no), nb_current('$cpp_fsig', fsig(free, _, main, _, _, _, _, _)), !, once(cpp_co_lined(Ss, 0, K, L)), cpp_refuse(L, fault(['''', K, ''' cannot be used in the ''main'' function'])).
cpp_coro_can(Ss) :- nb_getval('$cpp_in_lib', no), \+ ccl_known_template(coroutine_traits), \+ catch('$cpp_spec'(coroutine_traits, _, _, _), _, fail), !,
    findall(L-fault(['std::coroutine_traits type was not found; include <coroutine> before defining a coroutine']), cpp_co_lined(Ss, 0, _, L), Fs), Fs = [L1-W1|R], ( R == [] -> cpp_refuse(L1, W1) ; cpp_refuse(L1, faults(Fs)) ).
cpp_coro_can(_).
%% ... nor a constructor's, a destructor's, one with an ellipsis, a constexpr or consteval one's and one whose result is deduced ([dcl.fct.def.coroutine]/1, [dcl.constexpr]/3; 1.6.294; clang's checkCoroutineContext); each was built or had a promise's word
cpp_coro_allowed(Ret, Ss) :- ( nb_getval('$cpp_in_lib', no) -> cpp_coro_fn_line(FL), findall(F, cpp_coro_barred(Ret, Ss, FL, F), Fs0), ( Fs0 = [_|_] -> Fs = Fs0 ; findall(F, cpp_coro_body_fault(Ss, F), Fs) ), ( Fs == [] -> true ; Fs = [L-W] -> cpp_refuse(L, W) ; Fs = [L-_|_], cpp_refuse(L, faults(Fs)) ) ; true ).
cpp_coro_barred(Ret, Ss, FL, F) :- once(cpp_co_lined(Ss, 0, K, L)), nb_current('$cpp_fsig', S0), cpp_fsig_unwrap(S0, fsig(Kf, _, _, R0, _, V, Qs, _)),
    (   Kf == dtor -> W = 'a destructor' ; Kf == ctor -> W = 'a constructor' ; V == true -> W = 'a varargs function' ; cpp_coro_const(FL, Cw) -> atomic_list_concat(['a ', Cw, ' function'], W)
    ;   ( Ret = base(_, [auto]) ; R0 = base(_, [auto]) ), \+ ( is_list(Qs), member(Qt, Qs), nonvar(Qt), Qt = trailing(_) ), \+ cpp_coro_trailed(FL), W = 'a function with a deduced return type' ),
    ( F = L-fault(['\'', K, '\' cannot be used in ', W]) ; nonvar(Cw), F = FL-fault(['no return statement in ', Cw, ' function']) ).
%% the specifier before the function's name, and a result written after its parameters, from the file's tokens
cpp_coro_const(FL, W) :- cpp_coro_head(FL, Pre, _), reverse(Pre, Rs), ccl_nc_back(Rs, 0, _, St), member(tok(_, W, _), St), memberchk(W, [constexpr, consteval]), !.
cpp_coro_trailed(FL) :- cpp_coro_head(FL, _, R), ccl_scan_group(R, 1, R1), append(H, [tok(p, '{', _)|_], R1), !, memberchk(tok(p, '->', _), H).
cpp_coro_head(FL, Pre, R) :- nb_current('$ccl_src_file', F), catch(dr_en_toks(F, Ts), _, fail), append(Pre, [tok(id, _, FL), tok(p, '(', _)|R], Ts), !.
%% ... AND WHAT A COROUTINE'S BODY HOLDS NOT ([stmt.return]/1, [expr.await]/2): a `return', a co_await in a handler of a try block and one in an operand that is not evaluated
cpp_coro_body_fault(Ss, L-with_notes(fault(['return statement not allowed in coroutine; did you mean \'co_return\'?']), [n(L1, ['function is a coroutine due to use of \'', K, '\' here'])])) :- once(cpp_co_lined(Ss, 0, K, L1)), cpp_coro_part(Ss, return(L, _)), integer(L).
cpp_coro_body_fault(Ss, L-fault(['\'', K, '\' cannot be used in the handler of a try block'])) :- cpp_coro_part(Ss, try(_, _, Cs)), cpp_co_lined(Cs, 0, K, L), K \== co_return.
cpp_coro_body_fault(Ss, L-fault(['\'', K, '\' cannot be used in an unevaluated context'])) :- cpp_coro_stmt(Ss, 0, S, L0), cpp_coro_part(S, X), functor(X, F, _), memberchk(F, [sizeof, noexcept_expr, decltype, decltype_expr, alignof_expr, typeid]), cpp_co_lined(X, L0, K, L).
%% ... an await_suspend that gives no void, bool or handle ([expr.await]/3.7)
cpp_coro_suspend_type(L, E0, T0) :- ( nb_getval('$cpp_in_lib', no), ccl_unref(T0, T1), ccl_resolve_type(T1, R), \+ ir_bool_type(R), E0 = call(member(O, await_suspend), _), catch(cpp_class_of_type_of(O, C), _, fail), \+ cpp_lib_class(C), cpp_member_line(C, await_suspend, ML), ir_type_aka(T0, S)
    -> ( integer(L), L > 0 -> L1 = L ; nb_current('$cpp_line', L1) ), cpp_refuse(ML, with_notes(fault(['return type of \'await_suspend\' is required to be \'void\' or \'bool\' (have \'', S, '\')']), [n(L1, ['call to \'await_suspend\' implicitly required by coroutine function here'])])) ; true ).
cpp_coro_part(T, X) :- compound(T), ( X = T ; \+ cpp_coro_apart(T), T =.. [_|As], member(A, As), cpp_coro_part(A, X) ).
cpp_coro_stmt(T, L0, S, L) :- compound(T), \+ cpp_coro_apart(T), ( arg(1, T, L1), integer(L1), L1 > 0, functor(T, TF, _), cpp_line_functor(TF) -> L2 = L1 ; L2 = L0 ), ( T = [_|_] -> member(A, T), cpp_coro_stmt(A, L2, S, L) ; functor(T, TF, _), memberchk(TF, [block, if, while, do, for, try, switch, label, case, default]) -> T =.. [_|As], member(A, As), cpp_coro_stmt(A, L2, S, L) ; S = T, L = L2 ).
cpp_co_lined(T, L0, K, L) :- compound(T), ( arg(1, T, L1), integer(L1), L1 > 0, functor(T, TF, _), cpp_line_functor(TF) -> L2 = L1 ; T = co_return(L1, _), integer(L1), L1 > 0 -> L2 = L1 ; L2 = L0 ),
    ( ( T = co_return(_, _), K = co_return ; T = co_await(_), K = co_await ; T = co_yield(_), K = co_yield ), L = L2 ; \+ cpp_coro_apart(T), T =.. [_|As], member(A, As), cpp_co_lined(A, L2, K, L) ).
%% a lambda's body and a local class's members are no part of the function's own (1.6.287): `int main() { struct M { T operator()() { co_return; } }; }' was main's co_return
cpp_coro_apart(lambda(_, _, _, _)).
cpp_coro_apart(class(_, _, _, _)).
cpp_first_co_return(T, L, E) :- compound(T), ( T = co_return(L, E) -> true ; \+ cpp_coro_apart(T), T =.. [_|As], member(X, As), cpp_first_co_return(X, L, E) ), !.
%% the body is a coroutine's when it holds one of the three forms outside a lambda
cpp_has_coro(T) :- compound(T), \+ cpp_coro_apart(T), ( ( T = co_return(_, _) ; T = co_await(_) ; T = co_yield(_) ) -> true ; T =.. [_|As], member(A, As), cpp_has_coro(A) ), !.
cpp_coro_skeleton(_, _, Body, Body) :- \+ cpp_has_coro(Body), !.
cpp_coro_skeleton(Ret, Params, block(Ss), block(Sk)) :- cpp_coro_can(Ss), cpp_coro_allowed(Ret, Ss), ( cpp_promise_type(Ret, Params, PT) -> true ; PT = Ret ), cpp_coro_promised(Ret, Params, PT), cpp_coro_members_check(PT, Ss),
    ( Ss = [S1|_], arg(1, S1, L), integer(L) -> true ; L = 0 ), P = id('$promise'), append(Ss, [coro_falloff(L)], Ss2),
    cpp_promise_init(PT, Params, Init), cpp_coro_guard(L, P, block(Ss2), Guarded),
    findall(A, ( member(Pm, Params), cpp_coro_param_arg(Pm, A) ), AllocArgs),
    findall(c(N, T), ( member(Pm, Params), cpp_coro_param_copied(Pm, N, T) ), Cps),
    Sk = [coro_params(L, Cps), coro_promise(L, PT, Init), coro_begin(L, '$promise', AllocArgs),
          coro_ret(L, call(member(P, get_return_object), [])),
          expr(L, co_await_raw(call(member(P, initial_suspend), []), initial)),
          coro_body(L, Guarded),
          expr(L, co_await_raw(call(member(P, final_suspend), []), final)),
          coro_done(L)].
cpp_coro_copies([], _, _, [], []).
cpp_coro_copies([c(N, T)|Cs], Ctx, L, [D1, D|Ds], Is) :- ccl_gensym('$cp', R), cpp_stmt(Ctx, declaration(L, none, T, [var(R, ref([], T), id(N))]), D0), cpp_coro_named(D0, N, '$param'(N), D1), cpp_stmt(Ctx, declaration(L, none, T, [var(N, T, move(id(R)))]), S),
    ( S = '$splice'([D|Rest]), D = declaration(_, _, _, _) -> true ; D = S, Rest = [] ), cpp_coro_copies(Cs, Ctx, L, Ds, Is1), append(Rest, Is1, Is).
%% ... the copy's name in the walked body, `a$co', which the parameter's own stands beside
cpp_coro_body(block([coro_params(_, Cs)|_]), B0, B) :- Cs = [_|_], !, findall(N-M, ( member(c(N, _), Cs), atom_concat(N, '$co', M) ), Ns), cpp_coro_renamed(B0, Ns, B).
cpp_coro_body(_, B, B).
cpp_coro_named(T, N, M, T1) :- ( T == id(N) -> T1 = id(M) ; compound(T) -> T =.. [F|As], findall(X, ( member(A, As), cpp_coro_named(A, N, M, X) ), Bs), T1 =.. [F|Bs] ; T1 = T ).
cpp_coro_renamed(T, _, T) :- \+ compound(T), !.
cpp_coro_renamed(id('$param'(N)), _, id(N)) :- !.
cpp_coro_renamed(id(N), Ns, id(M)) :- atom(N), memberchk(N-M, Ns), !.
cpp_coro_renamed(var(N, T0, I0), Ns, var(M, T, I)) :- atom(N), !, ( memberchk(N-M, Ns) -> true ; M = N ), cpp_coro_renamed(T0, Ns, T), cpp_coro_renamed(I0, Ns, I).
cpp_coro_renamed([X|Xs], Ns, [Y|Ys]) :- !, cpp_coro_renamed(X, Ns, Y), cpp_coro_renamed(Xs, Ns, Ys).
cpp_coro_renamed(T, Ns, T1) :- T =.. [F|As], cpp_coro_renamed(As, Ns, Bs), T1 =.. [F|Bs].
%% ... A PARAMETER OF CLASS TYPE BY VALUE IS COPIED INTO THE COROUTINE STATE ([dcl.fct.def.coroutine]/13; 1.6.285), moved from the parameter once the state is there and before the promise is made, and destroyed after
%% it: the body read the caller's temporary, which the end of the full expression had destroyed
cpp_coro_param_copied(Pm, N, T) :- ( Pm = param(T0, N) ; Pm = param(T0, N, _) ), atom(N), N \== this, N \== anon, \+ T0 = pack(_), catch(cpp_type(T0, T), _, fail), \+ T = ref(_, _), \+ T = rref(_, _), ( cpp_class_of_type(T, _) -> true ; catch(cpp_record_type(T), _, fail) ), !.
%% THE PROMISE TYPE ([dcl.fct.def.coroutine]/4; 0.110): `std::coroutine_traits<R, P1, ..., Pn>::promise_type', the
%% implicit object parameter first for a method, as an lvalue reference -- asked through the traits where the program
%% specializes them (their primary is `R::promise_type' anyway, so a program that does not is served the short way)
cpp_promise_type(Ret, Params, base([], [typedef(scoped([std, tmpl(coroutine_traits, [Ret|Ts])], promise_type))])) :-
    '$cpp_spec'(coroutine_traits, _, _, _), !, findall(T, ( member(P, Params), cpp_coro_param_type(P, T) ), Ts).
cpp_promise_type(Ret, _, PT) :- cpp_promise_type(Ret, PT).
cpp_promise_type(base(_, [typedef(scoped(Path, N))]), base([], [typedef(scoped(Path1, promise_type))])) :- !, append(Path, [N], Path1).
cpp_promise_type(base(_, [typedef(X)]), base([], [typedef(scoped([X], promise_type))])).
cpp_coro_param_type(param(ptr(Q, T), this), ref(Q1, T)) :- !, ( T = base(Q0, _), memberchk(const, Q0) -> Q1 = Q ; Q1 = Q ).
cpp_coro_param_type(param(T, _), T).
cpp_coro_param_type(param(T, _, _), T).
%% THE PROMISE IS CONSTRUCTED FROM THE PARAMETERS where it has a constructor taking them all ([dcl.fct.def.coroutine]/5)
cpp_promise_init(PT, Params, ctor(Args)) :- Params \== [], catch(cpp_type(PT, T), _, fail), cpp_class_of_type(T, C),
    length(Params, N), cpp_class(C, cls(_, _, Ms, _, _, _)), findall(V, ( member(P, Params), cpp_coro_param_type(P, X0), ccl_unref(X0, X), V = deref(cast(ptr([], X), int(0))) ), Vs),
    member(ctor(_, _, CPs, _, _), Ms), length(CPs, K), K >= N, cpp_arity_fits(CPs, N), ( nb_getval('$cpp_in_lib', no) -> catch(cpp_as_callee(C, cpp_promise_fits(CPs, Params, Vs)), _, true) ; true ), !,   % (that takes each, and its defaults the rest, 1.6.294)
    findall(A, ( member(P, Params), cpp_coro_param_arg(P, A) ), Args).
%% ... and one that is an aggregate takes them as its members' values in parentheses, as clang has it (1.6.287; P0960, [dcl.init.general]/16.6.2.2), where each fits
cpp_promise_init(PT, Params, ctor(Args)) :- Params \== [], nb_getval('$cpp_in_lib', no), catch(cpp_type(PT, T), _, fail), cpp_class_of_type(T, C), catch(cpp_aggregate_class(C), _, fail),
    findall(V, ( member(P, Params), cpp_coro_param_type(P, X0), ccl_unref(X0, X), V = deref(cast(ptr([], X), int(0))) ), Vs), length(Vs, N), length(Params, N), \+ catch(cpp_list_excess(T, Vs), _, fail), \+ catch(cpp_list_misfit(T, Vs), _, true),
    findall(ref([], X1), ( member(P1, Params), cpp_coro_param_type(P1, X2), ccl_unref(X2, X1) ), Xs), catch(cpp_agg_constructible(T, Xs), _, true), !,   % (a class's member too, 1.6.294: `const N *n' for a std::optional<int> member was `no viable conversion')
    findall(A, ( member(P, Params), cpp_coro_param_arg(P, A) ), Args).
cpp_promise_init(_, _, none).
cpp_promise_fits([C|Cs], [P|Ps], [V|Vs]) :- !, ( arg(1, C, CT), cpp_arg_fit(CT, V, S), S > 0 -> true ; cpp_coro_param_type(P, X), arg(1, C, CT1), catch(( cpp_type(CT1, CT2), cpp_convertible(X, CT2) ), _, fail) ), cpp_promise_fits(Cs, Ps, Vs).
cpp_promise_fits(_, _, _).
cpp_coro_param_arg(param(_, this), deref(this)) :- !.
cpp_coro_param_arg(P, id(N)) :- arg(2, P, N).
%% AN EXCEPTION OUT OF THE BODY IS THE PROMISE'S ([dcl.fct.def.coroutine]/5: `try { body } catch (...) {
%% promise.unhandled_exception(); }'), where the program throws at all (0.110; its own throws are the only ones)
cpp_coro_guard(L, P, B, block([try(L, B, [catch(any, block([expr(L, call(member(P, unhandled_exception), []))]))])])) :-
    nb_current('$cpp_throws', yes), !.
cpp_coro_guard(_, _, B, B).
%% THE COROUTINE STATE'S ALLOCATION ([dcl.fct.def.coroutine]/9, /10; 0.202; `_Znwm' alone before): the promise type's `operator new', its own or a
%% base's, over the frame's size (`coro_size') and the coroutine's parameters as lvalues, else over the size alone; else the global one, the
%% nothrow form where the promise has `get_return_object_on_allocation_failure' -- whose call the ramp returns where the allocation answers null
cpp_coro_alloc(Ctx, L, As, A, F) :- ( cpp_promise_class(PC) -> true ; PC = none ),
    ( PC \== none, cpp_has_member(PC, get_return_object_on_allocation_failure) -> NT = yes ; NT = no ),
    (   PC \== none, cpp_alloc_owner(PC, new, _), member(Args, [[coro_size|As], [coro_size]]), catch(cpp_call(none, scoped([PC], operator(new)), Args, A0), _, fail), A0 = call(id(Name), _), cpp_alloc_method(PC, new, Name, _, _) -> cpp_copies(A0, A)
    ;   NT == yes, catch(cpp_expr(none, scoped([std], nothrow), NTE), _, fail) -> A = call(id('_ZnwmRKSt9nothrow_t'), [coro_size, NTE])
    ;   A = call(id('_Znwm'), [coro_size]) ), !,
    ( NT == yes -> cpp_stmt(Ctx, return(L, call(scoped([PC], get_return_object_on_allocation_failure), [])), F) ; F = none ).
%% ... AND ITS DEALLOCATION ([dcl.fct.def.coroutine]/12): the promise type's usual `operator delete', the one that takes the size where it has both,
%% else the global one, sized (`_ZdlPv' before)
cpp_coro_dealloc(D) :- cpp_promise_class(PC), cpp_alloc_owner(PC, delete, O), cpp_class(O, cls(_, _, Ms, _, _, _)),
    findall(Sh-(Qs-Ps), ( member(method(_, Qs, _, operator(delete), Ps, _, _), Ms), cpp_alloc_shape(Ps, Sh), memberchk(Sh, [[ptr], [ptr, size]]) ), Us), Us \== [],
    ( memberchk([ptr, size]-(Qs-Ps), Us) -> Rest = [coro_size] ; memberchk([ptr]-(Qs-Ps), Us), Rest = [] ), !,
    cpp_mangle_q(O, operator(delete), Qs, Ps, Name), D = call(id(Name), [nullptr, coro_mem|Rest]).
cpp_coro_dealloc(call(id('_ZdlPvm'), [coro_mem, coro_size])).
%% an awaiter named by an lvalue is awaited where it is; a prvalue is kept for the suspension
cpp_coro_lvalue(E) :- ( E = id(_) ; E = member(_, _) ; E = arrow(_, _) ; E = deref(_) ; E = index(_, _) ), !.
cpp_coro_operand(E, call(member(id('$promise'), await_transform), [E])) :- cpp_promise_class(C), cpp_has_member(C, await_transform), !.
cpp_coro_operand(E, E).
cpp_catches(_, [], []).
cpp_catches(Ctx, [catch(K, B)|Cs], [catch(K, B1)|Cs1]) :- ( K == any ; K == terminate ), !, cpp_stmt(Ctx, B, B1), cpp_catches(Ctx, Cs, Cs1).
%% A CLASS CAUGHT BY VALUE IS A COPY ([except.handle]/15; 0.110): the handler's parameter is copy-initialized from the
%% exception object -- a hidden reference binds the object, the named parameter is a local copied from it at the
%% handler's head and destroyed at its end, before __cxa_end_catch destroys the object itself
cpp_catches(Ctx, [catch(P0, block(Ss))|Cs], [C|Cs1]) :- cpp_rc_on, compound(P0), ( nb_current('$cpp_line', L) -> true ; L = 0 ), cpp_rc_unk_ps([P0], [], L, [P], Fs, Ns), Fs \== [], !,   % a handler of a type that nothing declares says so and its body is walked (1.6.214)
    cpp_rc_unk_said(Fs, Ns, R), nb_getval('$cpp_poison', Ps), cpp_rc_poison(Ns), cpp_catches(Ctx, [catch(P, block([R|Ss]))], [C]), nb_setval('$cpp_poison', Ps), cpp_catches(Ctx, Cs, Cs1).
cpp_catches(_, [catch(P, _)|_], _) :- nb_getval('$cpp_in_lib', no), compound(P), ( P = param(T0, _) ; P = param(T0, _, _) ), cpp_type_unknown(T0, W), !, cpp_refuse_prog(W).   % (1.6.214)
cpp_catches(_, [catch(P, _)|_], _) :- nb_getval('$cpp_in_lib', no), compound(P), ( P = param(T0, _) ; P = param(T0, _, _) ), cpp_inc_handler(catch, T0), fail.   % ... and a class that is not complete (1.6.214; [except.handle]/2)
cpp_catches(Ctx, [catch(P, B)|Cs], Out) :- ( P = param(T0, N) ; P = param(T0, N, _) ), N \== anon, T0 \= ref(_, _), T0 \= rref(_, _),
    catch(cpp_type(T0, T), _, fail), cpp_class_of_type(T, C), cpp_has_ctors(C), !,
    ccl_gensym('$exref', X), ( B = block([S1|_]), arg(1, S1, L), integer(L) -> true ; L = 0 ),
    cpp_catches(Ctx, [catch(param(ref([], T0), X), block([declaration(L, none, T0, [var(N, T0, id(X))]), B]))|Cs], Out0), cpp_handler_copied(Out0, N, L, Out).
cpp_catches(Ctx, [catch(P, B)|Cs], [catch(R, T, N, B1)|Cs1]) :-
    ( P = param(T0, N) -> true ; P = param(T0, N, _) ), cpp_type(T0, T), cpp_rtti_of_type(T, R),
    cpp_in_frame(( ( N == anon -> true ; ccl_declare(N, T) ), cpp_stmt(Ctx, B, B1) )), cpp_catches(Ctx, Cs, Cs1).
%% ... and an exception that the copy of the handler's object throws calls std::terminate ([except.terminate]/1.1; 1.6.300): it went on to the handlers around
cpp_handler_copied([catch(R, T, X, B0)|Cs], N, L, [catch(R, T, X, B)|Cs]) :- nb_getval('$cpp_in_lib', no), B0 = block([D0|Ss]), ( D0 = '$splice'(Is) -> D = '$splice'(Js) ; D0 = block(Is) -> D = block(Js) ), append(Pre, [expr(Lx, E)|Post], Is), E = call(id(_), [addr(id(N1))|_]), N1 == N, !,
    append(Pre, [try(L, block([expr(Lx, E)]), [catch(terminate, block([expr(L, eh_terminate)]))])|Post], Js), B = block([D|Ss]).
cpp_handler_copied(Cs, _, _, Cs).
%% A CLASS VALUE WHERE A BOOL IS WANTED -- an if, a loop's test, `!x', the operands of && and || -- converts through its
%% `operator bool' (explicit or not: these are the contextual conversions C++ allows it), which is how a stream's
%% sentry says whether the stream is good: `if (__s)'. Compared with zero as a struct, LLVM refused the icmp.
cpp_to_bool(E, E1) :- nb_getval('$cpp_in_lib', no), cpp_class_of_type_of(E, C), \+ cpp_lib_class(C), cpp_obj_const(E, K), K \== const, cpp_bool_unconst(C, RCT), cpp_conv_to(E, RCT, E1), E1 \== E, !.   % (1.6.214, cpp_bool_unconst/2)
cpp_to_bool(E, E1) :- cpp_class_of_type_of(E, C), ( nb_getval('$cpp_in_lib', no) -> cpp_method_on(E, C, operator(conv(base(_, [bool]))), [], Name, Hops) ; cpp_method(C, operator(conv(base(_, [bool]))), [], Name, Hops) ), !, cpp_hops(E, Hops, B), cpp_object_arg(Name, addr(B), Obj), cpp_op_dispatched(E, C, operator(conv(base(_, [bool]))), Hops, call(id(Name), [Obj]), E1).
cpp_to_bool(E, _) :- nb_getval('$cpp_in_lib', no), cpp_class_of_type_of(E, C), cpp_conv_tied(implicit, E, C, base([], [bool]), base([], [bool])), fail.
cpp_to_bool(E, E1) :- nb_getval('$cpp_in_lib', no), cpp_class_of_type_of(E, C), ( catch(cpp_arith_conv_result(C, R), _, fail) ; catch(cpp_ptr_conv_result(C, R), _, fail) ), cpp_conv_to(E, R, E1), E1 \== E, !.   % ... and by its conversion to another scalar where it has none to bool (1.6.196; [conv.general]/4): `if (x)' and `while (x)' over `operator int()' reached LLVM's parser, a struct compared with zero
%% ... AND THROUGH ANOTHER CONVERSION FUNCTION, ITS SCALAR THE TRUTH VALUE (1.6.214; [conv]/4, [over.match.conv]): `if (i)' over a class with `operator int()', `!p' over
%% one with `operator int *()', an enumeration's and a reference's; one that is not explicit. The condition reached LLVM's parser, and `(bool) p' was refused
cpp_to_bool(E, E1) :- cpp_class_of_type_of(E, C), cpp_scalar_conv_result(C, RCT), catch(cpp_conv_to(E, RCT, E1), _, fail), E1 \== E, !.
cpp_to_bool(E, E1) :- cpp_class_of_type_of(E, C), cpp_conv_any(C, scalar), catch(cpp_conv_to(E, base([], [bool]), E1), _, fail), E1 \== E, !.   % a conversion template's
cpp_to_bool(E, E).
%% ... a const `operator bool' beside a conversion to a scalar that is not const, which an object that is not const takes first (above): `b ? 1 : 2' over `operator int()' and
%% `explicit operator bool() const'
cpp_bool_unconst(C, RCT) :- cpp_class(C, cls(_, _, Ms, _, _, _)), member(method(_, Qb, _, operator(conv(BT)), [], _, _), Ms), catch(ccl_resolve_type(BT, base(_, [bool])), _, fail), !, memberchk(const, Qb),
    member(method(_, Qs, _, operator(conv(CT0)), [], _, _), Ms), \+ memberchk(const, Qs), \+ cpp_is_explicit(C, Qs), cpp_conv_ct(C, CT0, CT), ccl_unref(CT, CT1), ccl_resolve_type(CT1, RCT), ( ccl_is_arith(RCT) -> true ; RCT = ptr(_, _) ), !.
cpp_scalar_conv_result(C, RCT) :- catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail), member(method(_, Qs, _, operator(conv(CT0)), [], _, _), Ms), \+ cpp_is_explicit(C, Qs),
    cpp_conv_ct(C, CT0, CT), ccl_unref(CT, CT1), ccl_resolve_type(CT1, RCT), ( ccl_is_arith(RCT) ; RCT = ptr(_, _) ; cpp_enum_type(RCT, _) ), !.
cpp_scalar_conv_result(C, RCT) :- cpp_base_scope(C, B), cpp_scalar_conv_result(B, RCT), !.
%% A CONDITION OVER A PLAIN STRUCT OR UNION IN THE PROGRAM'S OWN CODE IS REFUSED IN CLANG++'S WORDS (1.6.22; [conv]/4,
%% [stmt.pre]/4): `if (s)', a loop's condition and `s ? a : b' are `value of type 'S' is not contextually convertible to
%% 'bool'', where the condition reached LLVM's parser; `!s', `s && t' and `s || t' have the operators' own words
%% (cpp_builtin_op_words/4), and a library's body keeps its road
cpp_cond_bool(E, _) :- \+ nb_current('$cpp_in_lib', yes), cpp_plain_operand_text(E, T0, record), !, ( cpp_src_words(cpp_plain_operand_text(E, T1, record)) -> T = T1 ; T = T0 ), cpp_refuse_stmt(not_contextually_bool(T)).
cpp_cond_bool(E, _) :- nb_getval('$cpp_in_lib', no), cpp_scoped_enum_typed(E, S), !, cpp_refuse_stmt(not_contextually_bool(S)).   % a scoped enumeration converts to nothing ([dcl.enum]/10; 1.6.214)
cpp_cond_bool(E, E1) :- cpp_to_bool(E, E0), ( E0 == E, \+ nb_current('$cpp_in_lib', yes), cpp_class_of_type_of(E, _), \+ cpp_truth_converts(E), cpp_src_words(cpp_arg_words(E, S)) -> cpp_refuse_stmt(not_contextually_bool(S)) ; E1 = E0 ), ( E1 == E -> cpp_no_bool_check(E) ; true ).
%% ... AND OVER A CLASS WITH CONSTRUCTORS THAT CONVERTS TO NOTHING (1.6.214): `if (v)', `while (s)' over a std::string and `v ? 1 : 2' built, the object's bytes the
%% condition; a class that converts to another class alone is `no viable conversion from 'S' to 'bool''. A closure and a class with a conversion template are asked not
cpp_no_bool_check(E) :- ( cpp_no_bool(E, K, T) -> ( K == none -> cpp_refuse_stmt(not_contextually_bool(T)) ; cpp_conv_unfit(E, Ns) -> cpp_noted(cpp_no_conversion(initializing, T, bool), Ns, W), cpp_refuse_stmt(W) ; cpp_refuse_stmt(cpp_no_conversion(initializing, T, bool)) ) ; true ).
cpp_no_bool(E, K, T) :- \+ nb_current('$cpp_in_lib', yes), cpp_class_of_type_of(E, C), atom(C), \+ sub_atom(C, 0, _, _, 'lambda.'), \+ cpp_generic_closure(C), catch(cpp_class(C, _), _, fail), ( cpp_conv_any(C, scalar) -> cpp_conv_unfit(E, _), K = class ; cpp_conv_any(C, class) -> K = class ; K = none ), ( cpp_obj_const(E, const), cpp_src_words(cpp_arg_words(E, T)) -> true ; catch(( ccl_type_of(E, T0), ccl_unref(T0, T1), ir_src_aka(E, T1, T) ), _, fail) ).
%% ... AND OVER AN OBJECT THAT NONE OF ITS CLASS'S CONVERSION FUNCTIONS FITS (1.6.281; [over.match.funcs.general]/4): `if (c)', `while (W{})', `!c' and `c && d' over a const object of `operator bool()' and over
%% an rvalue of `operator int() &' were taken with no word, the object's bytes the condition
cpp_conv_unfit(E, Ns) :- nb_getval('$cpp_in_lib', no), cpp_class_of_type_of(E, C), atom(C), \+ cpp_lib_class(C), cpp_obj_const(E, K), cpp_obj_cat(E, Cat), ( K == const -> true ; Cat \== none ),
    findall(D, ( D = C ; catch(cpp_conv_base(C, D), _, fail) ), Ds0), sort(Ds0, Ds), \+ ( member(D1, Ds), ( cpp_lib_class(D1) ; catch('$cpp_mt'(D1, operator(conv(_)), _, _), _, fail) ) ),
    findall(Qs, ( member(D2, Ds), cpp_class_method(D2, operator(conv(_)), Qs, _, _, _) ), Qss), Qss \== [], cpp_with_obj_expr(E, cpp_with_obj_cat(Cat, cpp_with_obj_const(K, \+ ( member(Q, Qss), cpp_const_viable(Q) )))),
    nb_setval('$cpp_rc_obj', o(operator(conv(_)), Cat, E)), ccl_type_of(E, T0), ccl_unref(T0, T1), ( K == const -> ccl_add_quals([const], T1, T2) ; T2 = T1 ), ( catch(ir_conv_fn_notes(C, base([], [bool]), T2, Ns), _, fail) -> true ; Ns = [] ).
%% ... whether a class or a base of it has a conversion function to a scalar, or one that is not known, a template's (scalar), or to a class (class)
cpp_conv_any(C, K) :- catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail), member(M, Ms), nonvar(M),
    ( M = method(_, Qs, _, operator(conv(CT0)), _, _, _) -> \+ ( cpp_is_explicit(C, Qs), \+ catch(( cpp_conv_ct(C, CT0, CTb), ccl_resolve_type(CTb, base(_, [bool])) ), _, fail) ),   % an explicit one to another type converts no condition (1.6.214)
        ( catch(( cpp_conv_ct(C, CT0, CT), ccl_unref(CT, CT1), cpp_record_type(CT1) ), _, fail) -> K = class ; K = scalar ) ; M = template(_, _, M1), nonvar(M1), M1 = method(_, _, _, operator(conv(_)), _, _, _), K = scalar ), !.
cpp_conv_any(C, K) :- cpp_base_scope(C, B), cpp_conv_any(B, K), !.   % ... AND OVER A CLASS WITH NO CONVERSION (1.6.214): LLVM's parser refused its value's comparison with 0
%% ... and so are `&&' and `||' over one, where no free operator of the program takes the two operands ([expr.log.and]/1)
cpp_logic_bool(Op, A, B, A2, B2) :- nb_getval('$cpp_in_lib', no), \+ ( cpp_class_of_type_of(A, C), catch(cpp_method_on(A, C, operator(Op), [B], _, _), error(not_lowered(_), _), fail) ), \+ cpp_free_operator_call(Op, A, [B], _), !, cpp_logic_side(A, A, B, A2), cpp_logic_side(B, A, B, B2).
cpp_logic_bool(_, A, B, A2, B2) :- cpp_to_bool(A, A2), cpp_to_bool(B, B2).
cpp_logic_notes(Xs, Ns) :- ( nb_current('$cpp_line', L) -> true ; L = 0 ), findall(n(L, ['no implicit conversion for scoped enum; consider casting to underlying type']), ( member(X, Xs), cpp_scoped_enum_typed(X, _) ), Ns).
%% ... which clang++ says twice, the operand that is no truth value and then the operator's two (1.6.214)
cpp_logic_side(X, A, B, X2) :- catch(cpp_cond_bool(X, X2), error(not_lowered(W1), P),
    ( cpp_logic_word(W1), cpp_src_words(( cpp_arg_words(A, TA), cpp_arg_words(B, TB) )) -> cpp_logic_notes([A, B], Ns), cpp_noted(binary_operands(TA, TB), Ns, W2), cpp_refuse_stmt(both(W1, W2)) ; throw(error(not_lowered(W1), P)) )).
cpp_logic_word(not_contextually_bool(_)).
cpp_logic_word(cpp_no_conversion(initializing, _, bool)).   % (1.6.281)
cpp_logic_word(with_notes(cpp_no_conversion(initializing, _, bool), _)).
%% A SCALAR DIRECT-INITIALIZED FROM A CLASS'S VALUE TAKES AN EXPLICIT CONVERSION FUNCTION TOO (1.6.214; [over.match.conv]/1.1): `bool b(v);' and `int n{v};'
%% were refused, `no viable conversion from 'V' to 'bool'', as `bool b = v;' is; the value is cast
cpp_direct_conv(Ctx, T, I, X) :- nb_getval('$cpp_in_lib', no), ( I = ctor([X]) ; I = init([item([], X)]) ), !, nonvar(X), X \= init(_), catch(( cpp_type(T, T1), once(ccl_resolve_type(T1, R)), cpp_ncast_kind(R, K), memberchk(K, [int, enum, float, ptr]) ), _, fail),
    catch(cpp_unevaluated(cpp_expr(Ctx, X, X1)), error(not_lowered(_), _), fail), cpp_class_of_type_of(X1, C), cpp_converts_out(C), \+ ( catch(cpp_unevaluated(cpp_conv_to(X1, T1, E1)), _, fail), E1 \== X1 ), catch(cpp_unevaluated(cpp_conv_to(explicit, X1, T1, E2)), _, fail), E2 \== X1.
%% A CLASS VALUE WHERE A SCALAR IS WANTED converts through its CONVERSION OPERATOR -- fpos's `operator streamoff()',
%% which is what `streamoff off = cin.tellg()' and `cout << cout.tellp()' are; an explicit one converts only where
%% the context does (cpp_to_bool). In a declaration, an argument (cpp_ref_args_), a cast; scored as exact after
%% the conversion (2) where the operator's result is the parameter's type, else 1 (cpp_arg_fit_), so
%% `operator<<(long)' takes a streamoff over `operator<<(bool)'.
cpp_conv_to(E, T, E1) :- cpp_conv_to(implicit, E, T, E1).
cpp_conv_to(How, cond(C, A, B), T0, cond(C, A1, B1)) :- nb_getval('$cpp_in_lib', no),   % A CONDITIONAL'S VALUE CONVERTED ARM BY ARM (1.6.114), each arm's temporaries its own (cpp_conv_arm/4):
    cpp_conv_arm(How, A, T0, A1), cpp_conv_arm(How, B, T0, B1), !.   % `int n = b ? Tag{4} : Tag{5};' calls the chosen arm's `operator int()'; the operator took the conditional's address, `not lowered yet: lvalue(cond(...))'
cpp_conv_to(How, E, T0, cast(base([], [bool]), E2)) :- cpp_class_of_type_of(E, C), cpp_closure_class(C), catch(ccl_resolve_type(T0, base(_, [bool])), _, fail),   % A CLOSURE AS A TRUTH VALUE (1.6.196; [conv.bool]): its pointer to a function, never null; LLVM refused the comparison of the closure with 0
    cpp_class(C, cls(_, _, Ms, _, _, _)), member(method(_, _, _, operator(conv(PT)), _, _, _), Ms), !, cpp_warn(closure_true), cpp_conv_to(How, E, PT, E2).
%% ... a deleted one that the conversion chooses ([over.match]/2; 1.6.284): it was `no viable conversion', and a deleted virtual one no word of ours
cpp_conv_to(_, E, T0, _) :- cpp_conv_del_say(E, T0, exact).
cpp_conv_to(How, E, T0, E1) :- cpp_conv_target(T0, T), ( cpp_class_of_type(T, TC) -> cpp_class_of_type_of(E, C), C \== TC ; cpp_class_of_type_of(E, C) ), cpp_conv_op(How, E, C, T, Name, Hops), !, cpp_conv_tied(How, E, C, T, T0), cpp_conv_object(E, E2, Pre), cpp_hops(E2, Hops, B), cpp_object_arg(Name, addr(B), Obj), ( cpp_conv_slot(C, Hops, Name, M) -> cpp_op_dispatched(E2, C, M, Hops, call(id(Name), [Obj]), Ec) ; Ec = call(id(Name), [Obj]) ), ( nb_getval('$cpp_in_lib', no), catch(ccl_declared(Name, fn(RN, _, _)), _, fail), ccl_nullptr_type(RN), catch(ccl_resolve_type(T, ptr(_, _)), _, fail) -> Ed = comma(Ec, nullptr) ; Ed = Ec ), cpp_conv_wrap(Pre, Ed, E1).   % (a null pointer's is one, which no path has to free, 1.6.284) a scalar wanted, or ANOTHER class (0.79): the operator's result is the value
cpp_conv_to(_, E, T0, _) :- cpp_conv_del_say(E, T0, any).
%% ... AND A REFERENCE TARGET IS LOOKED THROUGH, ITS TOP-LEVEL QUALIFIERS WITH IT ([dcl.init.ref]/5,
%% [over.ics.user]: the operator makes a PRVALUE and the reference binds to it, so neither the reference
%% nor the `const' on it is the conversion's business). THE SCORER AND THE EMITTER DISAGREED: `cpp_arg_fit_'
%% unrefs the parameter before it asks (`ccl_unref') and so looks through `const Yards &' -- and then
%% `cpp_ref_args_' handed `cpp_conv_to' the type AS WRITTEN, where `ccl_resolve_type' passes a `ref'
%% through unchanged and the type-level class test must not unref (0.51's rule, whose place is
%% `cpp_class_of_type_of'), so `cpp_conv_fits' had neither an arithmetic pair nor two pointers nor two
%% REGISTERED classes to compare -- a plain struct is no registered class -- and fell to `RT == RCT',
%% which the reference, and then the `const' under it, each defeat on their own. The overload chosen was
%% right and the argument went raw: `by_ref(f)' read Feet's bytes as Yards, and `std::string_view v = s;'
%% took string_view's COPY constructor over the string's own. Stripping HERE, at the emitter's one door,
%% leaves every SCORE where it was and only makes the emission agree with the choice.
cpp_conv_to(_, id(F), T0, id(Name)) :- cpp_uj_keys(F, Ks), !, cpp_fn_target(T0, FnT), cpp_uj_pick(Ks, FnT, Name).   % ... of two using-declarations' functions, a plain one before a template's instance (1.6.214; [over.over]/5)
cpp_conv_to(_, id(F), T0, id(Name)) :- atom(F), \+ cpp_local(F), cpp_using_key(F, KF), cpp_fn_ready(KF), cpp_fn_valset(KF), cpp_fn_target(T0, fn(_, Ps1, V1)),   % ... A KEYED SET THROUGH A USING OF ITS NAMESPACE (0.161): the key's overloads first, then the bare name's (below), the set C++ joins
    cpp_params_key(Ps1, K), cpp_fn_of_target(KF, K, V1, Ps, Vt, D), !, cpp_fn_name_va(KF, Ps, Vt, D, Name), cpp_use_fn(KF, Ps, Name), ( D == no -> cpp_use_mangled(KF, Ps, Name) ; true ).
cpp_conv_to(_, id(F), T0, id(Name)) :- atom(F), nb_getval('$cpp_in_lib', no), \+ cpp_local(F), once(catch('$cpp_using_join'(F, _), _, fail)), cpp_fn_target(T0, fn(_, Ps1, V1)), cpp_params_key(Ps1, K),   % ... of two using-declarations of one name (1.6.214): `using a::f; using b::f; int (*p)(double) = f;'
    ( F1 = F ; '$cpp_using_join'(F, F1) ), cpp_fn_of_target(F1, K, V1, Ps, Vt, D), !, cpp_fn_name_va(F1, Ps, Vt, D, Name), cpp_use_fn(F1, Ps, Name), ( D == no -> cpp_use_mangled(F1, Ps, Name) ; true ).
cpp_conv_to(_, id(F), T0, id(Name)) :- atom(F), \+ cpp_local(F), ( cpp_fn_valset(F) -> true ; nb_getval('$cpp_in_lib', no), cpp_fn_template(F) ), cpp_fn_target(T0, fn(_, Ps1, V1)),   % (one plain function beside templates too, which wins, [over.over]/4; 1.6.300)
      % AN OVERLOAD SET NAMED AS A VALUE IS CHOSEN BY ITS TARGET ([over.over]; 0.99): `int (*pi)(int) = twice' beside `double twice(double)'
    cpp_params_key(Ps1, K), cpp_fn_of_target(F, K, V1, Ps, Vt, D), !, cpp_fn_name_va(F, Ps, Vt, D, Name), cpp_use_fn(F, Ps, Name), ( D == no -> cpp_use_mangled(F, Ps, Name) ; true ).   % ... and by its ellipsis (1.6.38); one that another unit defines by its symbol (1.6.214)
cpp_conv_to(How, addr(id(F)), T0, addr(E)) :- atom(F), \+ cpp_local(F), cpp_fn_valset(F), cpp_conv_to(How, id(F), T0, E), E \== id(F), !.
%% ... AND A FUNCTION TEMPLATE'S NAME IS ITS SPECIALIZATION FOR THE TARGET ([over.over]/2, [temp.deduct.funcaddr]; 1.6.214): `int (*p)(int) = h;' over
%% `template <class T> T h(T)' was refused, `cannot initialize a variable of type 'int (*)(int)' with an lvalue of type 'T (T)'', and so
%% was an item, a member's and `&h'; an argument alone took it (cpp_ref_args_/3)
cpp_conv_to(_, R, T0, id(Name)) :- ( R = id(_) ; R = scoped(_, _) ), cpp_fn_template_ref(R, F), cpp_fn_target(T0, FnT), FnT = fn(_, _, _), cpp_deduce_target(F, FnT, Name), !.
cpp_conv_to(How, addr(R), T0, addr(E)) :- ( R = id(_) ; R = scoped(_, _) ), cpp_fn_template_ref(R, _), cpp_conv_to(How, R, T0, E), E \== R, !.
%% ... AND A NAMESPACE'S, NAMED WITH ITS NAMESPACE (1.6.39; [over.over]): `int (*p)(int) = n::h' beside `n::h(double)' reached the
%% lowering as `scoped([n], h)', `use of undeclared identifier 'h''; the set is its bare name's
cpp_conv_to(How, scoped(Path, N), T0, E) :- atom(N), \+ catch(cpp_scope_class(Path, _), _, fail), cpp_ns_set_key(Path, N, K), cpp_qualified_name(K, cpp_conv_to(How, id(K), T0, E)), E \== id(K), !.   % (a local of the name is none of a path's, [basic.lookup.qual]; 1.6.300)
cpp_conv_to(How, addr(scoped(Path, N)), T0, addr(E)) :- atom(N), \+ catch(cpp_scope_class(Path, _), _, fail), cpp_ns_set_key(Path, N, K), cpp_qualified_name(K, cpp_conv_to(How, id(K), T0, E)), E \== id(K), !.   % ... AND ITS ADDRESS, `&m' ([over.over]/1; 0.181): it was `undeclared(m)', the set's own name no function's
cpp_conv_to(_, '$memaddr'(C, N), T0, E) :- cpp_type_or_self(T0, T1), ccl_resolve_type(T1, memptr(_, _, F0)), ccl_resolve_type(F0, fn(_, Ps1, V1)), cpp_params_key(Ps1, K), cpp_fn_q(V1, Vt, TQs),   % AN OVERLOADED MEMBER'S ADDRESS IS CHOSEN BY ITS TARGET ([over.over]; 0.112): the overload whose parameters are the pointer's
    (   cpp_class_method(C, N, Qs, R0, Ps0, V0), cpp_va_eq(V0, Vt), cpp_method_mfq(Qs, MQs), cpp_mfq_fits(MQs, TQs), cpp_in_class(C, cpp_plain_params(Ps0, PsP)), cpp_params_key(PsP, K) -> true   % ... and whose ellipsis is the target's (1.6.38)
    ;   cpp_class_method(C, N, Qs, R0, Ps0, V0), cpp_method_mfq(Qs, MQs), cpp_mfq_fits(MQs, TQs), cpp_in_class(C, cpp_plain_params(Ps0, PsP)), cpp_params_key(PsP, K) -> true   % ... and whose qualifiers are the target's (0.181): `int (A::*pc)() const = &A::get' is the const `get'
    ;   \+ nb_getval('$cpp_in_lib', no), cpp_class_method(C, N, Qs, R0, Ps0, V0), cpp_in_class(C, cpp_plain_params(Ps0, PsP)), cpp_params_key(PsP, K) ), \+ cpp_member_ret_other(C, R0, T0), !, cpp_method_address(C, N, m(Qs, R0, Ps0, V0), E).
cpp_conv_to(_, '$staticfn'(C, N), T0, id(Thunk)) :- cpp_fn_target(T0, fn(_, Ps1, V1)), cpp_params_key(Ps1, K), cpp_fn_q(V1, Vt, _),   % SEVERAL STATIC FUNCTIONS OF ONE NAME NAMED AS A VALUE: the target's parameters choose ([over.over]; 0.126, cpp_static_fn_value)
    cpp_class(C, cls(_, _, Ms, _, _, _)), cpp_static_of_target(C, Ms, N, K, Vt, Qs, Ps0), \+ cpp_method_ret_other(C, Ms, N, Ps0, T0), !,
    cpp_mangle_q(C, N, Qs, Ps0, Name), cpp_static_thunk(C, N, Name, Thunk).
cpp_conv_to(_, '$staticfn'(C, N), T0, id(Thunk)) :- cpp_fn_target(T0, fn(R, Ps1, V1)), cpp_mt_target(C, N, static, R, Ps1, V1, Name, _), !, cpp_instance_thunk(C, Name, Thunk).   % a member template's instance for the target (1.6.214)
cpp_conv_to(_, '$memaddr'(C, N), T0, cast(memptr(C, [], fn(R, Ps, V)), addr(id(Name)))) :- cpp_type_or_self(T0, T1), ccl_resolve_type(T1, memptr(_, _, F0)), ccl_resolve_type(F0, fn(R1, Ps1, V1)), cpp_mt_target(C, N, member, R1, Ps1, V1, Name, m(R, Ps, V)), !.
cpp_conv_to(_, E, T0, addr(id(Inv))) :- cpp_class_of_type_of(E, C), cpp_generic_closure(C), cpp_fn_target(T0, fn(R, Ps1, V)), !, cpp_generic_invoker(C, R, Ps1, V, Inv).
cpp_conv_to(_, E, _, E).
%% ... the virtual conversion function that Name is, as its class's table writes it (1.6.214, cpp_op_dispatched/6)
cpp_conv_slot(C, Hops, Name, M) :- ( D = C ; Hops \== [], cpp_hops_class(C, Hops, HC), ( D = HC ; cpp_vbases_of(HC, Vs), member(D, Vs) ) ; cpp_vbases_of(C, Vs), member(D, Vs) ), cpp_class_l(D, cls(_, _, _, _, Slots)), member(slot(M, K, _, _, _), Slots), M = operator(conv(_)), cpp_slot_impl(D, M, K, Name), !.
%% ... whose result is the target's too ([over.over]/3; 1.6.214): `double (*p)(int) = S::s;' of an `int s(int)' built, the result read as another type's
cpp_method_ret_other(C, Ms, N, Ps0, T0) :- nb_getval('$cpp_in_lib', no), cpp_fn_target(T0, fn(R, _, _)), member(method(_, _, R0, N, Ps1, _, _), Ms), Ps1 == Ps0, !, \+ cpp_has_auto(R0), catch(cpp_in_class(C, cpp_type_or_self(R0, R1)), _, fail), \+ cpp_same_type(R, R1).
cpp_member_ret_other(C, R0, T0) :- nb_getval('$cpp_in_lib', no), \+ cpp_has_auto(R0), cpp_type_or_self(T0, T1), ccl_resolve_type(T1, memptr(_, _, F0)), ccl_resolve_type(F0, fn(R, _, _)), catch(cpp_in_class(C, cpp_type_or_self(R0, R1)), _, fail), \+ cpp_same_type(R, R1).   % ... a member function's, `double (S::*p)(int) = &S::m;'
cpp_conv_arm(How, A, T0, A2) :- ccl_global('$cpp_temps', R, none), is_list(R), !, nb_setval('$cpp_temps', []),
    (   catch(cpp_conv_to(How, A, T0, A1), E, ( nb_setval('$cpp_temps', R), throw(E) ))
    ->  nb_getval('$cpp_temps', Tn), nb_setval('$cpp_temps', R), cpp_cond_flag(Tn, A1, A2)   % flagged where the arm builds them, as cpp_cond_branch/4's
    ;   nb_setval('$cpp_temps', R), fail ).
cpp_conv_arm(How, A, T0, A1) :- cpp_conv_to(How, A, T0, A1).
%% ... the member template of a name whose parameters and result deduce from the target's, and its instance ([temp.deduct.funcaddr]; 1.6.214)
cpp_mt_target(C, N, K, R, Ps, V, Name, m(R2, Ps2, V)) :- findall(t(Mem, TPs, h(function(L, Qs, Ret, N, Ps0, V0, Bd), B)), ( '$cpp_mt'(C, N, TPs, Mem), Mem = method(L, Qs, Ret, _, Ps0, V0, Bd), once(cpp_mt_holds(C, N, K, TPs, Mem, R, Ps, V, B)) ), Ts), Ts = [T1|Tr],
    ( Tr \== [], nb_getval('$cpp_in_lib', no), cpp_in_class(C, cpp_target_best(Ts, T2)) -> T = T2 ; T = T1 ), T = t(Mem1, TPs1, h(function(_, _, Ret1, _, Ps1, _, _), B1)), !,   % the more specialized of several (1.6.300)
    cpp_member_instance_of(C, N, TPs1, Mem1, B1, Name), cpp_subst(fn(Ret1, Ps1), B1, fn(R1, Ps3)), cpp_in_class(C, ( cpp_type_or_self(R1, R2), cpp_plain_params(Ps3, Ps2) )).
cpp_mt_holds(C, N, K, TPs, method(_, Qs, Ret, _, Ps0, V0, _), R, Ps, V, B) :- ( memberchk(static, Qs) -> K == static ; K == member ), cpp_fn_q(V, Vt, TQs), cpp_va_eq(V0, Vt), ( K == static -> true ; cpp_method_mfq(Qs, MQs), cpp_mfq_fits(MQs, TQs) ),
    catch(cpp_in_class(C, ( cpp_match_target_all(Ps0, Ps, TPs, [], B0), cpp_match_target(Ret, R, TPs, B0, B1), cpp_target_ret_same(Ret, R, TPs, B1), cpp_bind_defaults(TPs, B1, B), ( nb_getval('$cpp_in_lib', no) -> cpp_target_exact(Ps0, Ps, B) ; true ), cpp_constraints_hold(N, TPs, B) )), error(not_lowered(_), _), fail).
%% the overload of a set of one key that a pointer's target takes is named by the target's ellipsis (1.6.38, cpp_fn_name_va/5),
%% whichever definition of the key gives the parameters: `int (*q)(int, ...) = f' beside `int f(int)' took the plain one
cpp_fn_of_target(F, K, V1, Ps, Vt, yes) :- cpp_fn_q(V1, V2, _), ( V2 == true -> Vt = true ; Vt = false ), '$cpp_fn'(F, K1, Ps, yes, _), K1 \== K, ccl_enif_of(Ps, Cs), ccl_enif_taut(Cs), cpp_enif_core(Ps, K0, _), K0 == K, !.   % clang's enable_if whose conditions are true with no argument, before the plain one (1.6.196)
cpp_fn_of_target(F, K, V1, Ps, Vt, yes) :- cpp_fn_q(V1, V2, _), ( V2 == true -> Vt = true ; Vt = false ), '$cpp_fn'(F, K, Ps, yes, _).
cpp_fn_of_target(F, K, V1, Ps, Vt, no) :- nb_getval('$cpp_in_lib', no), cpp_fn_q(V1, V2, _), ( V2 == true -> Vt = true ; Vt = false ), '$cpp_fn'(F, K, Ps, no, decl(_, V0)), cpp_va_eq(V0, Vt).
%% A SET WHOSE FUNCTIONS ANOTHER UNIT DEFINES IS A SET ([over.over]/1; 1.6.214): `int g(int); int g(long); int (*p)(long) = g;' was refused, `type mismatch
%% at 1st parameter ('long' vs 'int')', the first declaration the name's one type; and beside one definition the declared function was no member
cpp_fn_valset(F) :- cpp_fn_overloaded(F), !.
cpp_fn_valset(F) :- nb_getval('$cpp_in_lib', no), catch('$cpp_using_join'(F, _), _, fail), !.   % a set that using-declarations join
cpp_fn_valset(F) :- nb_getval('$cpp_in_lib', no), '$cpp_fn'(F, K1, Ps1, no, _), '$cpp_fn'(F, K2, Ps2, no, _), K1 \== K2, cpp_params_surely_differ(Ps1, Ps2), !.
cpp_va_eq(V0, Vt) :- ( V0 == true -> Vt == true ; Vt \== true ).
%% the keys that two using-declarations of one function's name brought together (cpp_using_sets/4), and the function of them that a target takes (1.6.214)
cpp_uj_keys(F, Ks) :- atom(F), sub_atom(F, 0, _, _, '$uj'), findall(K, '$cpp_using_join'(F, K), Ks), Ks \== [].
cpp_uj_pick(Ks, fn(_, Ps1, V1), Name) :- cpp_params_key(Ps1, K), member(F, Ks), cpp_fn_ready(F), cpp_fn_of_target(F, K, V1, Ps, Vt, D), !, cpp_fn_name_va(F, Ps, Vt, D, Name), cpp_use_fn(F, Ps, Name), ( D == no -> cpp_use_mangled(F, Ps, Name) ; true ).
cpp_uj_pick(Ks, FnT, Name) :- nb_getval('$cpp_in_lib', no), findall(t(k(F, K), TPs, H), ( member(F, Ks), cpp_fn_template(F), cpp_target_picks(F, FnT, _, Ts), member(t(K, TPs, H), Ts) ), Ts1), Ts1 = [_, _|_], cpp_target_best(Ts1, t(k(F1, _), _, _)), cpp_deduce_target(F1, FnT, Name), !.   % the more specialized of all the namespaces' (1.6.300)
cpp_uj_pick(Ks, FnT, Name) :- member(F, Ks), cpp_fn_template(F), cpp_deduce_target(F, FnT, Name), !.
cpp_ns_set_key(P, N, K) :- nb_getval('$cpp_in_lib', no), cpp_ns_key(P, N, K0), K0 \== N, !, cpp_fn_valset(K0), K = K0.   % a set of the namespace's own beside another scope's of the name, before its walk (1.6.214)
cpp_ns_set_key(_, N, N) :- ( nb_getval('$cpp_in_lib', no) -> true ; \+ cpp_local(N) ), cpp_fn_valset(N).   % a keyed set reaches the road as id(Key) already (1.6.39's broken copy NS4)
cpp_static_of_target(C, Ms, N, K, Vt, Qs, Ps0) :- member(method(_, Qs, _, N, Ps0, V0, _), Ms), memberchk(static, Qs), cpp_va_eq(V0, Vt), cpp_in_class(C, cpp_plain_params(Ps0, PsP)), cpp_params_key(PsP, K), !.
cpp_static_of_target(C, Ms, N, K, _, Qs, Ps0) :- member(method(_, Qs, _, N, Ps0, _, _), Ms), memberchk(static, Qs), cpp_in_class(C, cpp_plain_params(Ps0, PsP)), cpp_params_key(PsP, K), !.
%% A CLASS PRVALUE CONVERTED THROUGH ITS CONVERSION FUNCTION IS A TEMPORARY OF THE STATEMENT ([class.temporary]/2 and /4; 0.206):
%% the function is called on it, and it is destroyed at the end of the full-expression. `c_api_make(std::out_ptr(up))' called
%% `operator int **' on a copy of the `out_ptr_t' the call returned and destroyed none, so the pointer the C function wrote into
%% it never reached `up'. Outside a statement walk (no register of temporaries) the prvalue is converted as it was.
cpp_conv_object(E, id(Tmp), [expr(0, assign('=', id(Tmp), E))]) :- cpp_dtor_prvalue(E, T, Dtor), ccl_global('$cpp_temps', Ts, none), is_list(Ts), !,
    ccl_gensym('$tmp', Tmp), ccl_declare(Tmp, T), nb_setval('$cpp_temps', [tmp(Tmp, T, Dtor)|Ts]).
cpp_conv_object(E, id(Tmp), [expr(0, assign('=', id(Tmp), E))]) :- E = compound_lit(T0, _), cpp_class_of_type(T0, C), cpp_dtor(C, Dtor), ccl_global('$cpp_temps', Ts, none), is_list(Ts), !,   % ... AND A BRACED TEMPORARY OF AN AGGREGATE
    T = base([], [typedef(C)]), ccl_gensym('$tmp', Tmp), ccl_declare(Tmp, T), nb_setval('$cpp_temps', [tmp(Tmp, T, Dtor)|Ts]).   % WITH A DESTRUCTOR (1.6.114): `int n = S{5};' over `S::operator int()' destroyed none
cpp_conv_object(E, E, []).
cpp_conv_wrap([], X, X) :- !.
cpp_conv_wrap(Pre, X, stmt_expr(block(Ss))) :- append(Pre, [expr(0, X)], Ss).
%% A CAPTURELESS GENERIC LAMBDA CONVERTS TO A POINTER TO FUNCTION too ([expr.prim.lambda.closure]/9: its closure has a
%% conversion function TEMPLATE whose arguments the target deduces; 0.112, where only a non-generic one had the
%% conversion and the closure's struct was handed on as the pointer): an invoker per closure and target,
%% `lambda.K.fn.<keys>', calls the closure's operator() over the target's parameters, so the member template is
%% instantiated by that call as any is, and the invoker's address is the value
cpp_generic_closure(C) :- cpp_closure_class(C), \+ cpp_closure_default(C), cpp_class(C, cls(_, [], Ms, _, _, _)), member(template(_, _, method(_, Qs, _, operator('()'), Ps, _, _)), Ms), memberchk(closure, Qs), \+ member(param(this(_), _), Ps), !.
cpp_generic_invoker(C, R, Ps1, V, Inv) :-
    cpp_params_key(Ps1, K), atomic_list_concat([C, '.fn.', K], Inv), nb_getval('$cpp_gen_invs', Done),
    (   memberchk(Inv, Done) -> true
    ;   nb_setval('$cpp_gen_invs', [Inv|Done]), cpp_thunk_params(Ps1, 1, IPs, Args),
        Call = call(compound_lit(base([], [typedef(C)]), init([])), Args),
        ( ccl_resolve_type(R, base(_, [void])) -> B0 = block([expr(0, Call)]) ; B0 = block([return(0, Call)]) ),
        cpp_isolated(( ccl_declare(Inv, fn(R, IPs, V)), cpp_method_body(none, R, IPs, B0, B1) )),
        cpp_add_instance_items([function(0, static, R, Inv, IPs, V, B1)]) ).
cpp_conv_target(T0, T) :- cpp_unref_all(T0, T1), cpp_strip_quals(T1, _, T2), ( T2 = base(_, [typedef(scoped(_, _))]) -> cpp_type_or_self(T2, T) ; T = T2 ).   % a name through its scope is what it names (1.6.214): `len(q)' of `len(std::string_view)' over a std::string was `no conversion from 'std::basic_string<char>''
%% a CAST is direct-initialization: an explicit conversion operator applies, and a cast to bool is the contextual one
%% (`(bool) cin' is basic_ios's `explicit operator bool()')
cpp_cast_to(E, T, E1) :- ccl_resolve_type(T, base(_, [bool])), cpp_class_of_type_of(E, _), !, cpp_to_bool(E, E0), ( E0 == E -> E1 = E ; E0 = call(id(N), _), catch(ccl_declared(N, fn(base(_, [bool]), _, _)), _, fail) -> E1 = E0 ; E1 = cast(base([], [bool]), E0) ).
cpp_cast_to(E, T, E1) :- cpp_class_of_type(T, C), \+ cpp_class_of_type_of(E, C), ccl_type_of(E, AT), AT \== unknown, cpp_converting_ctor(C, E), !, cpp_temporary(T, C, [E], E1).   % A CAST TO A CLASS IS ITS CONVERTING CONSTRUCTOR ([expr.static.cast]/4, direct-initialization): optional's `value_or' returns `static_cast<value_type>(std::forward<_Up>(__v))', a string from a `const char *', which the lowering met as a pointer cast to a struct
cpp_cast_to(E, T, E1) :- cpp_class_of_type(T, C), \+ cpp_class_of_type_of(E, C), nb_getval('$cpp_in_lib', no), ccl_type_of(E, AT), AT \== unknown, cpp_explicit_takes(C, E), !, cpp_temporary(T, C, [E], E1).   % ... AND ITS EXPLICIT ONE, a cast a direct-initialization ([expr.static.cast]/4; 1.6.196): `static_cast<X>(i)' and `(X)5' over `explicit X(int)' alone were `not lowered yet: lvalue(cast(...))'
%% A CAST OF A GLVALUE TO ITS OWN CLASS, OR TO A BASE, IS A TEMPORARY DIRECT-INITIALIZED FROM IT ([expr.static.cast]/4; 0.201): `static_cast<R>(
%% std::forward<A>(a))', `static_cast<R>(std::move(s))', `(R) r' -- the move constructor for an xvalue, the copy one for an lvalue --, where
%% the cast was the value itself: libc++'s _LIBCPP_AUTO_CAST over an argument pack copied a move-only value, and `R t = static_cast<R>(
%% std::move(s));' was refused `move of a non-owner'. A prvalue of the class stays itself, the result object initialized from it.
cpp_cast_to(E, T, E1) :- cpp_class_of_type(T, C), cpp_ret_constructs(C), cpp_class_of_type_of(E, D), ( D == C -> true ; cpp_derives(D, C) ), cpp_glvalue_arg(E), !, cpp_temporary(T, C, [E], E1).
cpp_cast_to(E, T, E1) :- cpp_class_of_type(T, C), \+ cpp_ret_constructs(C), cpp_class_of_type_of(E, D), D \== C, catch(cpp_base_hops(D, C, Hops), _, fail), Hops \== [], cpp_arg_lvalue(E), !, cpp_hops(E, Hops, E1).   % ... AND AN LVALUE'S CAST TO A BASE THAT CONSTRUCTS NOTHING IS ITS SUB-OBJECT (1.6.66): `static_cast<M>(d)' and `(M)d' were the lowering's `no conversion from 'D' to 'M''
cpp_cast_to(E, T, E1) :- cpp_derived_prvalue(T, E, C), !, cpp_slice_made(C, E, E1).   % (1.6.214)
cpp_cast_to(E, T, E) :- ( T = ref(_, RT) ; T = rref(_, RT) ), cpp_class_of_type(RT, D), cpp_class_of_type_of(E, B), B \== D, cpp_derives(D, B), !.   % DOWN TO A DERIVED CLASS (1.6.288; [expr.static.cast]/2): `static_cast<_Derived &>(*this)' of std::ranges::view_interface took its `explicit operator bool', a template, and every `v.front()' read a bool's place
cpp_cast_to(E, T, E) :- T = ref(_, RT), cpp_class_of_type_of(E, _), \+ cpp_ref_const_target(RT), \+ ( ccl_resolve_type(RT, ptr(Q, _)), memberchk(const, Q) ), cpp_scalar_object(RT), cpp_arg_lvalue(E), cpp_conv_to(explicit, E, T, E1), E1 = call(id(F), _), atom(F), catch(ccl_declared(F, fn(FR, _, _)), _, fail), FR \= ref(_, _), !.   % `(int &)d' binds no value of `operator int()': it is a reinterpret_cast ([expr.cast]/4; 1.6.214)
cpp_cast_to(E, T, E1) :- cpp_conv_to(explicit, E, T, E1).
cpp_glvalue_arg(move(_)) :- !.
cpp_glvalue_arg(E) :- cpp_xvalue_object(E), !.
cpp_glvalue_arg(E) :- cpp_arg_lvalue(E).
cpp_cast_made(T, X1, X2) :- X2 == X1, cpp_class_of_type(T, C), cpp_own_prvalue(X1, C), !.   % ... AND A PRVALUE CAST TO ITS OWN CLASS IS THE PRVALUE (1.6.196, cpp_own_prvalue/2): `f(static_cast<R>(get(3)))' over a reference never destroyed it, with no word, in every version
cpp_cast_made(T, X1, X2) :- X2 \== X1, nonvar(X2), X2 = call(id(F), _), atom(F), nb_getval('$cpp_in_lib', no), catch(( ccl_declared(F, fn(R, _, _)), ccl_resolve_type(T, RT), cpp_record_type(RT), ccl_resolve_type(R, RR), ir_unqual(RT, U1), ir_unqual(RR, U2), cpp_same_type(U1, U2) ), _, fail), !.   % ... and a conversion function's value of the plain struct is it: `static_cast<S>(d).v' was no lvalue (1.6.214)
cpp_cast_made(T, X1, X2) :- X2 \== X1, X2 = stmt_expr(_), cpp_class_of_type(T, _).   % a cast to a class that MADE its prvalue is that prvalue, which the elisions see (0.201)
cpp_cast_made(T, X1, X2) :- X2 \== X1, X2 = call(id(_), _), cpp_class_of_type(T, C), cpp_class_of_type_of(X2, C), \+ cpp_arg_lvalue(X2).   % ... and the value of a conversion function to the class (1.6.196): `static_cast<A>(c).v' was `not lowered yet: lvalue(cast(...))'
%% A CALL'S VALUE CAST TO A REFERENCE IS A TEMPORARY OF THE STATEMENT (1.6.245; [class.temporary]/4): `S a = static_cast<S &&>(mk(3));' and
%% `f(static_cast<const S &>(mk(3)))' never destroyed it, with no word, over its class and over a base alike
cpp_cast_held(T, X, X1) :- nonvar(T), ( T = ref(_, _) ; T = rref(_, _) ), nb_getval('$cpp_in_lib', no), cpp_object_held(X, X1), !.
cpp_cast_held(_, X, X).
%% THE CONVERSION FUNCTION OF THE OBJECT'S OWN CONST AND VALUE CATEGORY ([over.match.conv]/1, [over.match.funcs]/4; 1.6.214): `operator
%% int() const' beside `operator int()' is another function -- of one symbol, `invalid redefinition of function '_ZN1AcviEv'' --, and a
%% const object, or a `const int *' beside an `int *', took the first declared. Of those whose result is the target itself, then of
%% those that fit it, one whose const is the object's comes first; a member that the object's const does not let run is none
%% ... AND OF AN OBJECT THAT IS NOT CONST A FUNCTION THAT IS NOT COMES BEFORE ONE THAT IS, WHATEVER EACH GIVES (1.6.214; [over.match.best.general]/2.1: the object's own
%% conversion is compared before the result's): `long l = x;' over `operator int()' and `operator long() const' is the first's
%% ... to the object's own class or a base of it none is ever asked (1.6.283; [class.conv.fct]/4): `A &r = c;' over `struct C : A { operator A &() { return *this; } };' called the function, whose return called itself
cpp_conv_op(_, _, C, T, _, _) :- nb_getval('$cpp_in_lib', no), atom(C), ccl_unref(T, T1), catch(cpp_rec_tag(T1, X), _, fail), ( X == C -> true ; cpp_derives(C, X) ), !, fail.
cpp_conv_op(How, E, C, T, Name, Hops) :- nb_getval('$cpp_in_lib', no), ccl_resolve_type(T, RT), cpp_obj_const(E, K),
    findall(CT0-Qs, ( member(Mode, [exact, fits]), cpp_conv_member_(Mode, How, C, RT, CT0, _, Qs) ), Cs), Cs \== [],
    findall(CT0-Qs, ( member(CT0-Qs, Cs), ( memberchk(const, Qs) -> K == const ; K \== const ) ), Cs1), cpp_conv_ranked(C, RT, Cs1, Ds1), cpp_conv_ranked(C, RT, Cs, Ds2), append(Ds1, Ds2, Cs3),   % (the result's rank among those of one const)
    member(CT-_, Cs3), cpp_method_on(E, C, operator(conv(CT)), [], Name, Hops), !, cpp_op_access(C, operator(conv(CT))).
cpp_conv_op(How, _, C, T, Name, Hops) :- nb_getval('$cpp_in_lib', yes), ccl_resolve_type(T, RT), cpp_conv_member(How, C, RT, CT0, _), cpp_method(C, operator(conv(CT0)), [], Name, Hops), !.
cpp_conv_op(How, _, C, T, Name, []) :- ccl_resolve_type(T, RT), cpp_conv_template(How, C, RT, Name), !.
cpp_conv_op(How, _, C, T, Name, Hops) :- \+ cpp_lib_class(C), ccl_resolve_type(T, RT), cpp_conv_base(C, B), cpp_conv_template(How, B, RT, Name), catch(cpp_base_hops(C, B, Hops), _, fail), !.   % ... AND A BASE'S (1.6.214; [class.conv.fct]/5): `f(d)' of a derived class handed the object's own bytes
cpp_conv_base(C, B) :- cpp_base_scope(C, B0), ( B = B0 ; cpp_conv_base(B0, B) ).
%% A CONVERSION FUNCTION TEMPLATE ([temp.deduct.conv]/1, [over.match.conv]; 1.6.21): its template arguments are deduced
%% from the target type, its result type the parameter and the target the argument, and the instance is the one an
%% explicit template-id would name (cpp_member_explicit_instance/4: the arguments bound, the defaults, the constraints);
%% the class's own, after its plain conversion functions. libc++ 23's `__in_out_result' converts to
%% `ranges::in_out_result<_InIter2, _OutIter2>' so, and `ranges::copy' returned it raw: `no conversion from
%% 'std::__in_out_result<...>' to 'std::ranges::in_out_result<...>'' over <format>'s, <print>'s and the ranges' copies
cpp_conv_template(How, C, RT, Name) :-
    '$cpp_mt'(C, operator(conv(Pat)), TPs, method(_, Qs, _, _, [], _, _)), ( How == explicit -> true ; \+ cpp_is_explicit(C, Qs) ),
    catch(cpp_in_class(C, cpp_match(Pat, RT, TPs, [], B)), _, fail), cpp_conv_targs(TPs, B, Explicit),
    catch(cpp_member_explicit_instance(C, operator(conv(Pat)), Explicit, Name), error(not_lowered(_), _), fail), !.
cpp_conv_targs([], _, []).
cpp_conv_targs([tparam(_, P, D)|TPs], B, As0) :- !, ( memberchk(P-A, B) -> As0 = [A|As], cpp_conv_targs(TPs, B, As) ; D \== none, As0 = [] ).   % one that the target gives not has its default (1.6.219): `template <class T, class = decltype(T::tag)> operator T() const' converted to nothing
cpp_conv_targs([_|TPs], B, As) :- cpp_conv_targs(TPs, B, As).   % a requires-clause's entry, which the explicit candidate holds to
cpp_conv_result(C, T, RCT) :- ccl_resolve_type(T, RT), cpp_conv_member(implicit, C, RT, _, RCT), !.
%% TWO CONVERSION FUNCTIONS WHOSE RESULTS THE SCALAR TARGET TAKES ALIKE ARE AMBIGUOUS ([over.match.conv], [over.ics.rank]/3.3; 1.6.214): `double d = t;' over a class with
%% `operator int()' and `operator long()' took the first declared, with no word, and so did a call's argument, a return, a truth value and a cast. A result of the target's
%% own type is the one, then one that is promoted to it, then any other's
cpp_conv_tied(How, E, C, T, T0) :- nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), catch(ccl_resolve_type(T, RT), _, fail), ( ccl_is_arith(RT) ; RT = ptr(_, _) ), \+ cpp_conv_member_(exact, How, C, RT, _, _, _),
    cpp_obj_const(E, K0), findall(Kc-(Rk-c(Ky, D, L)), ( cpp_conv_fn_at(How, C, 0, RT, RCT, D, L, Qs), ( memberchk(const, Qs) -> Kc = const ; Kc = no ), cpp_conv_rank(RT, RCT, Rk), ir_unqual(RCT, U), cpp_type_key(U, Ky) ), KCs),
    ( ( K0 == const -> Kw = const ; member(no-_, KCs) -> Kw = no ; Kw = const ) -> true ), findall(X, member(Kw-X, KCs), Cs0), keysort(Cs0, Cs),   % the object's own const first
    Cs = [Rk1-c(K1, _, _)|_], findall(X, member(Rk1-X, Cs), Xs), member(c(K2, _, _), Xs), K2 \== K1, !,
    findall(L-n(in(D, L), ['candidate function']), member(c(_, D, L), Xs), Ns0), keysort(Ns0, Ns1), findall(N, member(_-N, Ns1), Ns), cpp_src_words(cpp_arg_words(E, S)), ir_type_aka(T0, TS), cpp_refuse_prog(with_notes(ambiguous_conversion(S, TS), Ns)).
cpp_conv_tied(_, _, _, _, _).
cpp_conv_fn_at(How, C, _, RT, RCT, C, L, Qs) :- cpp_class(C, cls(_, _, Ms, _, _, _)), member(method(L, Qs, _, operator(conv(CT0)), [], _, _), Ms), ( How == explicit -> true ; \+ cpp_is_explicit(C, Qs) ), cpp_conv_ct(C, CT0, CT), ccl_resolve_type(CT, R0), cpp_conv_result_type(R0, RCT), cpp_conv_fits(RT, RCT), \+ cpp_conv_explicit_other(C, Qs, RT, RCT).   % (an explicit one of another type is no candidate, 1.6.264)
cpp_conv_fn_at(How, C, K, RT, RCT, D, L, Qs) :- K < 16, K1 is K + 1, cpp_base_scope(C, B), cpp_conv_fn_at(How, B, K1, RT, RCT, D, L, Qs).
%% ... the functions that fit, the best ranked first in the order that they are declared: `int j = b;' of `operator double()' before `operator char()' is the char's
cpp_conv_ranked(C, RT, Cs, Ds) :- findall(R-(CT0-Qs), ( member(CT0-Qs, Cs), ( catch(( cpp_conv_ct(C, CT0, CT), ccl_resolve_type(CT, R0), cpp_conv_result_type(R0, RCT), ( cpp_conv_mode(exact, RT, RCT) -> R1 = 0 ; cpp_conv_rank(RT, RCT, R1) ) ), _, fail) -> R = R1 ; R = 3 ) ), Ks0), keysort(Ks0, Ks), findall(X, member(_-X, Ks), Ds).
cpp_conv_rank(RT, RCT, R) :- ccl_is_arith(RCT), \+ ir_bool_type(RT), !, ( cpp_conv_promotes(RT, RCT) -> R = 1 ; R = 2 ).
cpp_conv_rank(ptr(_, P0), ptr(_, A0), R) :- !, once(ccl_resolve_type(P0, P)), once(ccl_resolve_type(A0, A)), cpp_level_cv(P, Q1), cpp_level_cv(A, Q2), subtract(Q2, Q1, []), ( Q1 == Q2 -> R = 1 ; R = 2 ).
cpp_conv_rank(RT, ptr(_, _), 2.5) :- ir_bool_type(RT), !.   % a pointer to bool, the worst of its rank ([over.ics.rank]/4.1; 1.6.295): `bool b = x;' over `operator int()' and `operator const char *()' was ambiguous
cpp_conv_rank(_, _, 2).
cpp_conv_promotes(base(_, [double]), base(_, [float])) :- !.
cpp_conv_promotes(base(_, S), RCT) :- S == [int], ccl_promote(RCT, T), T = base(_, [int]).
%% ... AND SO IS THE OPERAND OF A BUILT-IN OPERATOR ([over.built]; 1.6.214): `t + 1', `-t' and `n * t' over a class of two arithmetic conversion functions
cpp_conv_many(E) :- cpp_class_of_type_of(E, C), \+ cpp_lib_class(C), findall(K, ( cpp_conv_fn_at(implicit, C, 0, base([], [int]), RCT, _, _, _), ir_unqual(RCT, U), cpp_type_key(U, K) ), Ks0), sort(Ks0, [_, _|_]).
%% THE CONVERSION FUNCTION WHOSE RESULT IS THE TARGET ITSELF comes first ([over.match.conv], [over.ics.rank]/3.3: the identity beats a
%% standard conversion of the result): a class with `operator int()' and `operator long()' (`operator T()' of S<long>) converts to a
%% `long' through the second, where the first declared served every arithmetic target (0.117: S<long>'s `long t = s;' gave `operator
%% int')
cpp_conv_member(How, C, RT, CT0, RCT) :- cpp_conv_member_(exact, How, C, RT, CT0, RCT, _), !.
cpp_conv_member(How, C, RT, CT0, RCT) :- cpp_conv_member_(fits, How, C, RT, CT0, RCT, _), !.
%% the type that a conversion function of the class gives, `operator auto()''s and `operator auto *()''s by its declaration, which deduced it (1.6.284; [class.conv.fct]/4): `double d = t;' over one was `no viable conversion'
cpp_conv_ct(C, CT0, CT) :- cpp_has_auto(CT0), !, cpp_class(C, cls(_, _, Ms, _, _, _)), member(method(_, Qs, _, operator(conv(CT1)), Ps, _, _), Ms), CT1 == CT0, cpp_mangle_q(C, operator(conv(CT0)), Qs, Ps, Name), catch(ccl_declared(Name, fn(CT, _, _)), _, fail), \+ cpp_has_auto(CT), !.
cpp_conv_ct(C, CT0, CT) :- cpp_has_decltype(CT0), cpp_class(C, cls(_, _, Ms, _, _, _)), member(method(_, Qs, _, operator(conv(CT1)), _, _, _), Ms), CT1 == CT0, cpp_this_type(C, Qs, [], ThisT), catch(cpp_in_class(C, cpp_with_params([param(ThisT, this)], [], cpp_type(CT0, CT1a))), error(not_lowered(_), _), fail), !, CT = CT1a.   % `operator decltype(f())() const' over a member f (1.6.285)
cpp_conv_ct(C, CT0, CT) :- cpp_in_class(C, cpp_type_or_self(CT0, CT)).
cpp_conv_member_(Mode, How, C, RT, CT0, RCT) :- cpp_conv_member_(Mode, How, C, RT, CT0, RCT, _).
cpp_conv_member_(Mode, How, C, RT, CT0, RCT, Qs) :- cpp_class(C, cls(_, _, Ms, _, _, _)), member(method(_, Qs, _, operator(conv(CT0)), [], _, _), Ms), ( memberchk(requires(_), Qs) -> cpp_method_viable(C, Qs, []) ; true ), (   % (one whose constraint does not hold is no candidate, 1.6.285)
        How == explicit -> true ; \+ cpp_is_explicit(C, Qs) ),
    cpp_conv_ct(C, CT0, CT), ccl_resolve_type(CT, RCT0), cpp_conv_result_type(RCT0, RCT), cpp_conv_mode(Mode, RT, RCT), \+ cpp_conv_explicit_other(C, Qs, RT, RCT).
cpp_conv_member_(Mode, How, C, RT, CT0, RCT, Qs) :- cpp_base_scope(C, B), cpp_conv_member_(Mode, How, B, RT, CT0, RCT, Qs).
%% ... AN EXPLICIT ONE GIVES ITS OWN TYPE ALONE, or one that a qualification makes of it ([over.match.conv]/1.1; 1.6.214): `long l(s);', `double f{s};',
%% `bool e(s);' and `static_cast<long>(s)' over `explicit operator int() const' alone built, where clang++ says that there is no viable conversion
cpp_conv_explicit_other(C, Qs, RT, RCT) :- nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), cpp_is_explicit(C, Qs), \+ cpp_rec_tag(RT, _), \+ cpp_conv_same_bare(RT, RCT).
cpp_conv_same_bare(ptr(_, A0), ptr(_, B0)) :- !, ccl_resolve_type(A0, A), ccl_resolve_type(B0, B), ( cpp_conv_same_bare(A, B) -> true ; cpp_same_type(ptr([], A0), ptr([], B0)) ).
cpp_conv_same_bare(A0, B0) :- ir_unqual(A0, A1), ir_unqual(B0, B1), cpp_bare_type(A1, A), cpp_bare_type(B1, B), ( A == B -> true ; cpp_same_type(A, B) ).
%% A CONVERSION FUNCTION THAT YIELDS A REFERENCE is a candidate for the referent's type ([over.match.ref]/1.1, [over.match.conv]):
%% libc++'s `reference_wrapper<T>::operator T &()' where a `T &', a T or a base of T is wanted. The result's reference was
%% kept, and neither `cpp_bare_type' nor `cpp_conv_fits' looks through one, so `bump(std::ref(c), 3)' over `void bump(Counter &, int)'
%% passed the WRAPPER's address as the Counter (0.117; std::thread's `std::ref' argument ran the callee on the tuple's bytes)
cpp_conv_result_type(T0, T) :- ( ( T0 = ref(_, X) ; T0 = rref(_, X) ) -> ccl_resolve_type(X, T) ; T = T0 ).
cpp_conv_mode(exact, RT, RCT) :- catch(( cpp_bare_type(RT, B1), cpp_bare_type(RCT, B2) ), _, fail), B1 == B2.
cpp_conv_mode(fits, RT, RCT) :- cpp_conv_fits(RT, RCT).
cpp_conv_fits(RT, RCT) :- RT = memptr(_, _, _), !, ( RCT = memptr(_, _, _) -> cpp_memptr_fit(RT, RCT, F), F > 0 ; ccl_nullptr_type(RCT) ).   % a pointer to member (1.6.283): `int S::*m = n;' over `operator int S::*() const'
cpp_conv_fits(RT, RCT) :- RT = ptr(_, _), ccl_nullptr_type(RCT), !.   % (a null pointer's, `operator decltype(nullptr)()')
cpp_conv_fits(RT, RCT) :- ( RT = base(_, [bool]), ( RCT = ptr(_, _) ; RCT = memptr(_, _, _) ) -> true   % a pointer's truth value after the conversion function ([over.best.ics]/6, [conv.bool]; 1.6.196): `k(x)' of a `bool' over `operator T *() const' was `no matching function'
    ; ccl_is_arith(RT), ccl_is_arith(RCT) -> cpp_conv_arith_fits(RT, RCT) ; ir_bool_type(RT), RCT = ptr(_, _) -> true ; RCT = ptr(_, fn(_, _, _)) -> RT = ptr(_, FT1), FT1 = fn(_, _, _), RCT = ptr(_, FT2), cpp_fn_types_agree(FT1, FT2) ; RT = ptr(_, P0), RCT = ptr(_, A0) -> \+ ( nb_getval('$cpp_in_lib', no), catch(( ccl_resolve_type(P0, P), ccl_resolve_type(A0, A), ( cpp_pointees_misfit(P, A) -> true ; P = fn(_, _, _) -> true ; cpp_level_cv(P, Q1), cpp_level_cv(A, Q2), \+ subtract(Q2, Q1, []) ) ), _, fail) ) ; cpp_class_of_type(RT, C1), cpp_class_of_type(RCT, C2) -> C1 == C2 ; RT == RCT ).   % ... or a CLASS: basic_string's `operator basic_string_view()' where a string_view is wanted (`compare(__self_view(__str))'); a POINTER TO FUNCTION converts to that function type and no other (a captureless closure's, 0.112)
cpp_conv_del_say(E, T0, How) :- nb_getval('$cpp_in_lib', no), cpp_conv_target(T0, T), cpp_class_of_type_of(E, C), atom(C), \+ cpp_lib_class(C), cpp_conv_deleted(C, 8, T, CT, L), ( How == any -> true ; catch(( ccl_unref(CT, CB), cpp_same_unqualified(CB, T) ), _, fail) ), !, dr_class_spelled(C, CS), ir_type_aka(T, TS), ir_type_aka(CT, DS),
    cpp_refuse_stmt(with_notes(fault(['conversion function from \'', CS, '\' to \'', TS, '\' invokes a deleted function']), [n(in(C, L), ['\'operator ', DS, '\' has been explicitly marked deleted here'])])).
cpp_conv_deleted(C, N, T, CT, L) :- N > 0, ( catch('$cpp_mem_del'(C, operator(conv(CT0)), _, _, _), _, fail), cpp_conv_ct(C, CT0, CT), catch(( ccl_unref(CT, RT0), ccl_resolve_type(RT0, RCT), ccl_resolve_type(T, RT), cpp_conv_fits(RT, RCT) ), _, fail), ( catch('$cpp_del_line'(C, operator(conv(CT0)), _, L), _, fail) -> true ; L = 0 ) ; N1 is N - 1, cpp_direct_bases(C, Bs), member(B, Bs), atom(B), cpp_conv_deleted(B, N1, T, CT, L) ), !.
%% ... AN ARITHMETIC RESULT FITS AN ENUMERATION OF ITS OWN TYPE ALONE, AND A SCOPED ENUMERATION FITS NO OTHER TYPE
%% ([conv.integral]/1 converts to an integer type, never to an enumeration; [dcl.enum]/10; 1.6.1): `operator double()'
%% fitted a parameter of a scoped enum, so `+m' beside a free `int operator+(E)' called it over the double made an E
cpp_conv_arith_fits(RT, RCT) :- cpp_conv_enum_tag(RT, _), !, catch(( cpp_bare_type(RT, B1), cpp_bare_type(RCT, B2) ), _, fail), B1 == B2.
cpp_conv_arith_fits(_, RCT) :- cpp_conv_enum_tag(RCT, Tag), ccl_scoped_enum(Tag), !, fail.
cpp_conv_arith_fits(_, _).
cpp_conv_enum_tag(T, Tag) :- catch(ccl_resolve_type(T, base(_, [E])), _, fail), compound(E), ( E = enum(Tag, _) ; E = enum_class(Tag, _) ), !.
%% THE BEGIN AND END OF A RANGE ([stmt.ranged]/1.3): the class's members where it declares both, else the free `begin(range)'
%% and `end(range)' that ARGUMENT-DEPENDENT LOOKUP finds in the namespace of the range's class (0.134; cpp_adl_fn) -- libc++'s
%% `std::filesystem::begin(directory_iterator)' and `end(directory_iterator)', the only begin and end a directory iterator
%% has; `for (const auto &e : fs::directory_iterator(d))' fell to the raw range-for, which the safe part refused (`not_checked')
%% A RANGE'S TEMPORARIES END WITH ITS INITIALIZER BELOW C++23 (1.6.300; [stmt.ranged]/1, [class.temporary]/4): each but the one that `auto &&__range' binds was destroyed after the loop at every level, as C++23's P2718 has it
cpp_range_walk(Ctx, R, R0, []) :- ccl_std_at_least(23), !, cpp_expr(Ctx, R, R0).
cpp_range_walk(Ctx, R, R0, Ts) :- nb_getval('$cpp_temps', B), nb_setval('$cpp_temps', []),
    ( catch(cpp_expr(Ctx, R, R0), X, ( nb_setval('$cpp_temps', B), throw(X) )) -> nb_getval('$cpp_temps', Ts), nb_setval('$cpp_temps', B) ; nb_setval('$cpp_temps', B), fail ).
cpp_range_class(R, C) :- catch(cpp_class_of_type_of(R, C), _, fail), !.
cpp_range_class(R, C) :- catch(cpp_arg_type(R, T), _, fail), ccl_unref(T, T1), ccl_resolve_type(T1, base(_, [struct(C, _)])), atom(C), C \== anon.   % a PLAIN struct is a range too, by the free functions of its namespace
cpp_range_ends(C, member) :- catch(( cpp_method(C, begin, [], _, _), cpp_method(C, end, [], _, _) ), _, fail), !.
cpp_range_ends(C, free(BF, EF)) :- \+ catch(( cpp_has_member(C, begin), cpp_has_member(C, end) ), _, fail),
    cpp_adl_fn(C, begin, BF), cpp_adl_fn(C, end, EF), cpp_free_callable(BF), cpp_free_callable(EF).
cpp_range_call(member, F, Range, call(member(Range, F), [])).
cpp_range_call(free(BF, _), begin, Range, call(F, [Range])) :- cpp_range_callee(BF, F).
cpp_range_call(free(_, EF), end, Range, call(F, [Range])) :- cpp_range_callee(EF, F).
%% ... which no block's object of the name hides (1.6.283; [stmt.ranged]/1.3.3, an argument-dependent lookup alone): `int begin = 2; for (auto i : r::X{begin})' was `called object type 'int' is not a function'
cpp_range_callee(K, F) :- ( nb_getval('$cpp_in_lib', no), cpp_block_object(K) -> F = '$fn_key'(K) ; F = id(K) ).
cpp_free_callable(F) :- ( catch(cpp_fn_ready(F), _, fail) -> true ; catch(cpp_template(F, _, _), _, fail) ), !.
%% A FREE FUNCTION FOUND BY ARGUMENT-DEPENDENT LOOKUP ([basic.lookup.argdep]): F in the namespace of the class C (of its template,
%% for an instance), which the flattening keys apart where the name collides (cpp_ns_key: `filesystem.begin', `ranges.get'),
%% else the bare name
cpp_adl_fn(C, F, G) :- ( '$cpp_inst'(C, inst(N, _)) -> true ; N = C ), atom(N), ( catch(cpp_hdr_ns(N, P), _, fail) ; catch('$cpp_own_ns'(N, P), _, fail) ), is_list(P), catch(cpp_ns_key(P, F, G0), _, fail), !, G = G0.   % a header's namespace, or the program's own (cpp_ns_resolve)
cpp_adl_fn(_, F, F).
cpp_range_type(base(Q, [auto]), ET, T) :- !, ( ccl_resolve_type(ET, arr(_, E)) -> T0 = ptr([], E) ; ccl_strip_quals(ET, T0) ), ( Q == [] -> T = T0 ; ccl_add_quals(Q, T0, T) ).   % by value the element's own const goes ([dcl.type.auto.deduct]; 1.6.214): `for (auto c : a) c++;' over `const int a[2]' was refused
cpp_range_type(ref(Q, base(Qa, [auto])), ET, ref(Q, T)) :- !, ( Qa == [] -> T = ET ; ccl_add_quals(Qa, ET, T) ).
cpp_range_type(rref(Q, base(Qa, [auto])), ET, ref(Q, T)) :- !, ( Qa == [] -> T = ET ; ccl_add_quals(Qa, ET, T) ).
cpp_range_type(T, _, T).
%% THE REFERENCE THAT HOLDS THE RANGE IS `auto &&' ([stmt.ranged]/1; 1.6.219): `for (int x : mk(1).e)' and `for (T &t : C(2).d)' over an array member
%% of a call's or a made object's value were `cannot bind to a temporary of type 'int[3]''
cpp_range_bound(R, AT, RT) :- ( cpp_arg_lvalue(R) -> RT = ref([], AT) ; RT = rref([], AT) ).
%% the loop's name of a class, over an array's elements of another type, or by value (1.6.196)
cpp_range_makes(Ctx, T0, R, NE, ET, T1) :- catch(( cpp_quiet_type(Ctx, R, RX, RT0), cpp_lvalue(RX), ccl_unref(RT0, RT), ccl_resolve_type(RT, arr(NE, ET)), NE \== none,
        cpp_type(T0, T), cpp_range_type(T, ET, T1), ccl_unref(T1, TU),
        ( cpp_term_calls(R) -> true ; cpp_class_of_type(TU, C), atom(C) -> ( TU == T1 -> ( cpp_has_ctors(C) ; cpp_dtor(C, _) ) ; \+ cpp_class_of_type(ET, C), \+ ( cpp_class_of_type(ET, D), cpp_derives(D, C) ) ) ; \+ cpp_class_of_type(ET, _) ) ), _, fail), !.   % (a reference's class asked by its name: 1.6.218)
cpp_lvalue(id(N)) :- N \== this, \+ cpp_enumerator_name(id(N)).   % (`this' is a prvalue, [expr.prim.this]/1; 1.6.294: `f(this)' over `T &&' deduced `C *&')
%   % an enumerator is a value (1.6.214; [expr.prim.id.unqual]/3): `int *p = a1;' is `with an rvalue of type 'X''
cpp_lvalue(scoped(P, N)) :- cpp_ns_object(P, N, _).   % ... and by a path, `inc(n::v)' (1.6.194)
cpp_lvalue(call(id(F), _)) :- atom(F), ccl_declared(F, fn(R, _, _)), R = ref(_, _).   % a call returning an lvalue REFERENCE is an lvalue: `cout << a << b' hands the first insertion's result on as one
cpp_lvalue(call(global_fn(F), _)) :- atom(F), ccl_gdeclared(F, fn(R, _, _)), R = ref(_, _).   % ... SO IS ONE OF THE FILE'S FUNCTION BY A PATH, beside a local of its name (1.6.211; cpp_global_callee/2): `auto &all = db::all();' bound a copy, destroyed twice, and `int &n = app::n();' was refused
cpp_lvalue(rtti(_)).   % `typeid(X)' is an lvalue ([expr.typeid]/1; 1.6.196): `const std::type_info &r = typeid(d);' made a temporary of it, `not lowered yet: expr(rtti_dyn(id(d)))'
cpp_lvalue(rtti_dyn(_)).
cpp_lvalue(member(_, _)).
cpp_lvalue(ccast(_, rref(_, T), _)) :- cpp_names_fn_type(T).   % ... and one to an rvalue reference to a function ([expr.static.cast]/1; 1.6.300), and a call that gives one
cpp_lvalue(call(id(F), _)) :- atom(F), ccl_declared(F, fn(rref(_, T), _, _)), cpp_names_fn_type(T).
cpp_lvalue(ccast(_, ref(_, _), _)).                                       % a cast to an lvalue reference is an lvalue (`const_cast<T &>(x)'); to `T &&' an xvalue, which forwards as a temporary does
cpp_lvalue(cast(ref(_, _), _)).   % ... AND SO IS A C-STYLE CAST TO ONE ([expr.cast]/1; 1.6.6): libc++'s `operator>>(basic_istream<char, _Traits> &, unsigned char &)' is `__is >> (char &)__c', and its operand, taken for an rvalue, misfit the free operator's `char &' (cpp_operands_misfit/2) -- `cin >> uc' read nothing
cpp_lvalue(arrow(_, _)).
cpp_lvalue(deref(_)).
cpp_lvalue(index(_, _)).
cpp_lvalue(stmt_expr(block(Ss))) :- append(_, [expr(_, E)], Ss), E = call(_, _), cpp_lvalue(E).   % A CALL MADE IN A STATEMENT EXPRESSION is the call's value category (0.132): a lambda called where it is made is its closure's temporary, then the call; never the block's last NAME, which is a temporary the block built (a prvalue)
cpp_lvalue(stmt_expr(block(Ss))) :- append(_, [expr(_, call(F, _))], Ss), cpp_called_fn(F, Ss, fn(R, _, _)), R = ref(_, _), !.   % ... through a pointer to member (1.6.214): `O &r = (b.*pn)();' over an `O &(O::*pn)()' bound a copy, with no word
cpp_lvalue(cond(_, A, B)) :- cpp_lvalue(A), cpp_lvalue(B).   % A CONDITIONAL OF TWO LVALUES IS AN LVALUE ([expr.cond]/4; 0.201): `const T &r = c ? a : b;' and a copy constructor over it take the arm's object, never a temporary of it (the lowering's address phi, ir_lval/4 of a conditional)
cpp_lvalue(call(F, _)) :- cpp_indirect_ret(F, ref(_, _)).   % a call through a pointer to a function that gives an lvalue reference (1.6.214)
cpp_lvalue(comma(_, B)) :- cpp_lvalue(B).   % A COMMA IS OF ITS RIGHT OPERAND'S VALUE CATEGORY ([expr.comma]/1; 1.6.13): `int &r = (g(), b);' binds b, where a temporary was bound and b kept its value
cpp_lvalue(assign(_, _, _)).   % ... AN ASSIGNMENT IS AN LVALUE, its left operand ([expr.ass]/1), a compound one too; a class's written operator= is a call by here, its result's category the call's
cpp_lvalue(preinc(_)).         % ... AND SO IS A PREFIX ++ OR -- ([expr.pre.incr]/1); a postfix one is a prvalue
cpp_lvalue(predec(_)).
cpp_collapses_lref(T) :- ( T = ref(_, _) -> true ; T = base(_, [typedef(_)]), nb_getval('$cpp_in_lib', no), catch(ccl_resolve_type(T, ref(_, _)), _, fail) ), !.
cpp_xvalue_object(move(_)).
cpp_xvalue_object(call(scoped(_, move), _)).
cpp_xvalue_object(ccast(_, rref(_, T), _)) :- \+ cpp_collapses_lref(T), \+ cpp_names_fn_type(T).   % one to `T &&' of a T that is an lvalue reference is an lvalue ([dcl.ref]/6): `static_cast<T &&>(t).v' for a `T &&t' of an lvalue was a temporary's
cpp_xvalue_object(X) :- cpp_xvalue_call(X).
cpp_xvalue_object(index(X, _)) :- nb_getval('$cpp_in_lib', no), \+ atomic(X), \+ X = id(_), cpp_xvalue_object(X), catch(( ccl_type_of(X, XT0), ( XT0 == unknown -> cpp_arg_type(X, XT) ; XT = XT0 ), ccl_resolve_type(XT, arr(_, _)) ), _, fail).   % (a braced temporary's typed by its walk, 1.6.283)   % an element of an xvalue's array ([expr.sub]/2)
cpp_xvalue_object(comma(_, X)) :- nb_getval('$cpp_in_lib', no), cpp_xvalue_object(X).   % ([expr.comma]/1; 1.6.214): `T b = (g(), m());' of a `T &&m()' took the object's bytes, no constructor run, and both destroyed
cpp_xvalue_object(cond(_, A, B)) :- nb_getval('$cpp_in_lib', no), cpp_xvalue_object(A), cpp_xvalue_object(B).   % ([expr.cond]/4)
cpp_xvalue_object(member(X, M)) :- cpp_xvalue_object(X), !, \+ ( nb_getval('$cpp_in_lib', no), cpp_member_is_ref(X, M) ).   % (a reference member is an lvalue whatever the object: [expr.ref]/6.1)
cpp_xvalue_object(member(X, N)) :- cpp_plain_prvalue(X), \+ cpp_member_is_ref(X, N).
cpp_xvalue_object(member(X, F)) :- ( X = id(N) -> true ; X = stmt_expr(block(Is)), append(_, [expr(_, id(N))], Is) ), atom(N), sub_atom(N, 0, _, _, '$tmp'), nb_getval('$cpp_in_lib', no), \+ cpp_member_is_ref(id(N), F).   % ... of one that is a temporary of the statement already (1.6.214, cpp_prvalue_temp/5): `M b = mk().m;' copied it and `f(mk().m)' chose `f(M &)' over `f(M &&)', with no word, where the class has a destructor
cpp_xvalue_object(member(X, N)) :- cpp_class_prvalue_form(X), \+ ( nb_getval('$cpp_in_lib', no), cpp_member_is_ref(X, N) ).   % A MEMBER OF A CLASS PRVALUE IS AN XVALUE (1.6.152; [expr.ref]/6.2, the temporary
%% materialized): `int &&y = Q(13).v;', `lit(13).v' and `(c ? Q(1) : Q(2)).v' bind, where `rvalue reference to type 'int' cannot bind
%% to lvalue of type 'int'' refused them
%% ... a static data member of the program's class whose value the walk gives in place of its name, by its path
cpp_static_named(Ctx, id(N), id(N)) :- atom(N), \+ cpp_local(N), cpp_bare_static_class(Ctx, N, C), \+ cpp_lib_class(C), cpp_static_folds(Ctx, id(N)), !.
cpp_static_named(Ctx, scoped(P, N), scoped(P, N)) :- atom(N), catch(cpp_scope_class(P, C), _, fail), atom(C), \+ cpp_lib_class(C), cpp_static_member(C, N, _), cpp_static_folds(Ctx, scoped(P, N)), !.
cpp_static_named(Ctx, E, scoped([C], N)) :- ( E = member(X, N), catch(cpp_class_of_type_of(X, C), _, fail) ; E = arrow(X, N), catch(cpp_class_of_type_of(deref(X), C), _, fail) ), atom(N), atom(C), \+ cpp_lib_class(C), cpp_static_member(C, N, _), cpp_static_folds(Ctx, E), !.
cpp_static_folds(Ctx, E) :- catch(cpp_unevaluated(cpp_expr(Ctx, E, E1)), _, fail), ( E1 = cast(_, E2) -> true ; E2 = E1 ), compound(E2), functor(E2, F, _), memberchk(F, [int, uint, long, ulong, llong, ullong, float, chr, bool, neg]).
cpp_names_fn_type(T) :- ( T = fn(_, _, _) -> true ; T = base(_, [_]), catch(ccl_resolve_type(T, fn(_, _, _)), _, fail) ), !.
cpp_class_prvalue_form(call(id(F), _)) :- atom(F), ( cpp_class(F, _) -> true ; \+ ( nb_getval('$cpp_in_lib', no), cpp_fn_valset(F) ), ccl_declared(F, fn(R, _, _)), R \= ref(_, _), R \= rref(_, _), cpp_class_of_type(R, _) ), !.   % one of several functions of its name is cpp_plain_prvalue/1's: `od(1).v' of `C od(double)' and `C &od(int)' was a temporary's by the first of them
cpp_class_prvalue_form(cond(_, A, B)) :- cpp_class_prvalue_form(A), cpp_class_prvalue_form(B).
%% ... and of a plain struct's (1.6.214): `int &&m = mk(5).a;' over `P mk(int)' was refused, and `over(mk(1).a)' called `over(const int &)' beside `over(int &&)', with no word
cpp_plain_prvalue(X) :- nb_getval('$cpp_in_lib', no), ( X = call(_, _) ; X = compound_lit(_, _) ; X = braced_temp(_) ), ( cpp_deep_form(X, X1) -> true ; X1 = X ),   % by the function that the call chooses, which the written call shows not: `std::forward<alt &>(a)' is an lvalue ([forward]/2), and its member was an xvalue; `ov(p, 1.0)' of `P &ov(P &, int)' and `P ov(P &, double)' a prvalue
    catch(( cpp_arg_type(X1, T), T \== unknown, T \= ref(_, _), T \= rref(_, _), ccl_resolve_type(T, R), cpp_record_type(R) ), _, fail), \+ cpp_lvalue_deep(X1), !.   % ... by the call that it is written as (1.6.219): `rg.self().k' of an `Rg &self()' and `std::forward<S &>(s).k' are lvalues, whose objects are typed without their reference
cpp_stmts(_, [], []).
cpp_stmts(Ctx, ['$held'(L, E)|Ss], [expr(L, E1)|Ts]) :- !, cpp_expr(Ctx, E, E1), cpp_stmts(Ctx, Ss, Ts).   % an item of an array new's list (cpp_new_held/3)
cpp_stmts(Ctx, ['$memberwise_assign'(S, K)|Ss], Ts) :- !, cpp_class_l(Ctx, cls(B, Data, _, _, _)), cpp_assign_part_stmts(Ctx, B, Data, K, S, As), append(As, Ss, Ss1), cpp_stmts(Ctx, Ss1, Ts).   % an assignment defaulted out of its class (1.6.214, cpp_ool_defaults/2)
%% A BLOCK'S USING-DECLARATION HIDES THE CLASS'S MEMBER OF ITS NAME ([basic.lookup.unqual]/1, the innermost scope that has the name; 1.6.204):
%% `void swap(T &o) { using std::swap; swap(b, o.b); }', the usual way to write a class's swap, was `too many arguments to function call,
%% expected single argument 'o'', the member called. The name stands in the block's frame, `$use'(N), so it goes with the block and no
%% other function's body sees it; a call and a use of the name after it look in no class (cpp_block_used/2)
cpp_stmts(Ctx, [U|Ss], Ts) :- U = using(_, name(scoped([std], N))), atom(N), nb_getval('$cpp_in_lib', no), ccl_in_block, \+ ccl_fr_find('$ccl_scope', '$usestd'(N), _), !, ccl_declare('$usestd'(N), std), cpp_stmts(Ctx, [U|Ss], Ts).   % (cpp_block_std/2)
cpp_stmts(Ctx, [U|Ss], Ts) :- U = using(_, name(scoped(P, N))), atom(N), Ctx \== none, ccl_in_block, \+ ccl_fr_find('$ccl_scope', '$use'(N), _), !, ccl_declare('$use'(N), P), cpp_stmts(Ctx, [U|Ss], Ts).
cpp_stmts(Ctx, Ss, Out) :- cpp_rc_walks, Ss = [_|_], !, cpp_rc_stmts(Ctx, Ss, Out).
%% A PLAIN RECORD'S MEMBERS IN A BLOCK (1.6.214): `struct Q { nosuch a; };' in a body was laid out with no word, where at file scope it is
%% `unknown type name 'nosuch''; each member that names none is said, at its line
%% EACH DECLARATOR IS A FULL EXPRESSION OF ITS OWN ([dcl.decl.general]/3, [class.temporary]/4; 1.6.274): `int a = k(mk(1)), b = k(mk(2));' kept the first's temporary to the end of the declaration
cpp_stmts(Ctx, [declaration(L, Sto, B, Vs)|Ss], Ts) :- Vs = [_, _|_], nb_getval('$cpp_in_lib', no), Sto \== static, Sto \== extern, cpp_decls_apart(B, Vs), !, maplist(cpp_decl_alone(L, Sto, B), Vs, Ds), append(Ds, Ss, Ss1), cpp_stmts(Ctx, Ss1, Ts).
cpp_stmts(Ctx, [S|Ss], Ts) :- nb_getval('$cpp_in_lib', no), cpp_block_record(S, L, Ms), cpp_members_own_names(Ms, Ex), cpp_decl_unknowns(L, Ms, Ex, Fs), Fs = [f(L1, W, _)|_], !,
    (   cpp_rc_on, nb_current('$cpp_rec', yes) -> findall(M, member(f(_, _, M), Fs), Bad), subtract(Ms, Bad, Ms1), cpp_subst_term(Ms, Ms1, S, S1),
        findall(expr(L2, '$refused'(K)), ( member(f(L2, W2, _), Fs), cpp_rc_err(error(not_lowered(W2), where(file, line(L2))), [], K) ), Rs), append(Rs, Ts1, Ts), cpp_stmts(Ctx, [S1|Ss], Ts1)
    ;   cpp_refuse(L1, W) ).
%% ... and each member of a class that is not complete, or of an abstract one, a union's, an unnamed record's and a typedef's too (1.6.214, cpp_record_faults/4)
cpp_stmts(Ctx, [S|Ss], Ts) :- nb_getval('$cpp_in_lib', no), cpp_block_record(S, L, Ms), cpp_record_faults(L, none, Ms, Fs), Fs = [f(L1, W, Nt, _)|_], !,
    (   cpp_rc_on, nb_current('$cpp_rec', yes) -> cpp_record_mended(Fs, Ms, Ms1), cpp_subst_term(Ms, Ms1, S, S1),
        findall(expr(L2, '$refused'(K)), ( member(f(L2, W2, Nt2, _), Fs), nb_setval('$ir_fail_note', Nt2), cpp_rc_err(error(not_lowered(W2), where(file, line(L2))), [], K) ), Rs), append(Rs, Ts1, Ts), cpp_stmts(Ctx, [S1|Ss], Ts1)
    ;   nb_setval('$ir_fail_note', Nt), cpp_refuse(L1, W) ).
%% A TYPEDEF IN A BLOCK IS SUBSTITUTED INTO THE STATEMENTS THAT FOLLOW IT, as a template's parameter already is.
%% libc++ writes `using _ValueType = typename iterator_traits<_ContiguousIterator>::value_type;' inside
%% __uninitialized_allocator_relocate and names _ValueType in the lines below -- and the typedef TABLE is one per
%% unit, so half a dozen functions each declaring their own `_ValueType' leave one entry, another function's, whose
%% own parameter is free: `__libcpp_is_trivially_relocatable<_ValueType>' was then keyed by the unresolved NAME.
%% Substituted away, the name is gone and every later use is the concrete type this instance resolved it to.
cpp_stmts(Ctx, [typedef(L, Vs)|Ss], Ts) :- nb_getval('$cpp_in_lib', no), cpp_td_apart(Vs, C, Vs1), !, cpp_stmts(Ctx, [declare(L, base([], [C])), typedef(L, Vs1)|Ss], Ts).   % (1.6.274)
cpp_stmts(Ctx, [typedef(L, [var(N, base(Q, [C0]), I)|Vs])|Ss], Ts) :- nb_getval('$cpp_in_lib', no), atom(N),   % a record that holds a class's object is a class of the block, and a class's tag beside the typedef's name names it (1.6.219)
    ( cpp_sco_holding(C0, class(_, N0, _, Ms)) -> ( N0 == anon -> N1 = N ; N1 = N0 ), D = struct(N1, Ms) ; compound(C0), C0 = class(_, N1, _, _), atom(N1), N1 \== anon, D = C0 ), !,
    cpp_subst_term(C0, typedef(N1), [var(N, base(Q, [C0]), I)|Vs], Vs1), exclude(cpp_sco_self_td, Vs1, Vs2), ( Vs2 == [] -> Ss1 = Ss ; Ss1 = [typedef(L, Vs2)|Ss] ), cpp_stmts(Ctx, [declare(L, base([], [D]))|Ss1], Ts).
cpp_stmts(Ctx, [S0|Ss], Ts) :- cpp_label_type(S0, S1, D), !, cpp_stmts(Ctx, [S1, D|Ss], Ts).   % A TYPE'S NAME DECLARED AFTER A LABEL (1.6.218; [stmt.label]/1, C++23), `L: typedef int T; T z = a;', is the block's: its uses were `unknown type name 'T''
%% ... A VARIABLY MODIFIED ONE'S BOUND IS EVALUATED WHERE THE TYPEDEF STANDS, ONCE (1.6.214; C17 6.7.8/3, clang++'s too): `typedef int T[n]; n = 9; T a;' made nine elements, each use its own. A
%% hidden object of each such bound stands before the typedef, and the type names it
cpp_stmts(Ctx, [typedef(L, Vs0)|Ss], Ts) :- nb_getval('$cpp_in_lib', no), cpp_td_bounds(Vs0, Vs, L, Ds, []), Ds \== [], !, append(Ds, [typedef(L, Vs)|Ss], Ss1), cpp_stmts(Ctx, Ss1, Ts).
cpp_stmts(Ctx, [typedef(L, Vs)|Ss], Ts) :- !,
    ( nb_getval('$cpp_in_lib', no), member(var(N, T0, _), Vs), atom(N), cpp_type_unknown(T0, W) -> cpp_refuse(L, W) ; true ),   % A BLOCK'S TYPEDEF AND ALIAS OF A NAME THAT NAMES NO TYPE (1.6.64): `using A = x;' was substituted away unasked
    cpp_where(stmt(typedef, L), cpp_vars(none, Vs, Vs1)),
    cpp_block_typedefs(Vs1, B0), cpp_blktd_named(L, B0, B), ( B == [] -> Ss1 = Ss ; cpp_td_objects(Ss, B, Ss0, B1), cpp_td_subst(Ss0, B1, Ss1) ),
    cpp_td_shadows(Vs1, B, Vs2), cpp_scoped_typedefs(Vs2, cpp_stmts(Ctx, Ss1, Ts)).
%% A USING-DECLARATION IN A BLOCK that names a class of a namespace whose items were indexed apart (cpp_ns_key) is that class under the short name for the
%% statements that follow (0.121), as a block typedef is: libc++ 18's std::visit opens with `using __variant_detail::__visitation::__variant;' and calls
%% `__variant::__visit_value(...)', where the bare name is `__access::__variant', another class.
cpp_stmts(Ctx, [using(L, U)|Ss], Ts) :- cpp_cplxlit_using(U, Sx), \+ cpp_cplxlit_covered(Sx), !, cpp_with_cplxlit(Sx, cpp_stmts(Ctx, [using(L, U)|Ss], Ts)).   % ... and in a BLOCK, to its end (0.179)
cpp_stmts(Ctx, [using(_, U)|Ss], Ts) :- cpp_relops_using(U, Ops), !, cpp_with_relops(Ops, cpp_stmts(Ctx, Ss, Ts)).   % std::rel_ops in a BLOCK (0.136): in force to the block's end
cpp_stmts(_, [S|_], _) :- ( S = using(_, _) ; S = declare(_, base(_, [class(_, _, _, _)])) ), cpp_block_check(S), fail.   % (1.6.214)
cpp_stmts(Ctx, [using(_, U)|Ss], Ts) :- cpp_op_using(U, Us), !, cpp_with_usings(Us, cpp_stmts(Ctx, Ss, Ts)).   % an operator of the program's, whose lookup ends in the block (1.6.296)
cpp_stmts(Ctx, [using(_, U)|Ss], Ts) :- cpp_hdr_using(U, Us), !, cpp_with_usings(Us, cpp_stmts(Ctx, Ss, Ts)).   % a header namespace's names in a BLOCK (0.160): in force to the block's end
cpp_stmts(Ctx, [declaration(_, extern, _, [var(N, _, none)])|Ss], Ts) :- atom(N), cpp_hidden_global([global], N, T), !,   % ... and a block's `extern int id;' inside the scope of a local id (1.6.214; [basic.link]/6), which named the local, with no word
    cpp_glob_alias(N, T, G), cpp_hid_list(Ss, [N-G], Ss1), cpp_stmts(Ctx, Ss1, Ts).
cpp_stmts(Ctx, [using(_, name(scoped(Path, N)))|Ss], Ts) :- atom(N), cpp_hidden_global(Path, N, T), !,   % `using n::t;' in a block inside the scope of a local t (1.6.193; [namespace.udecl]): the namespace's from there on
    cpp_glob_alias(N, T, G), cpp_hid_list(Ss, [N-G], Ss1), cpp_stmts(Ctx, Ss1, Ts).
cpp_stmts(Ctx, [using(_, name(scoped(Path, N)))|Ss], Ts) :- atom(N), cpp_ns_key(Path, N, K), K \== N, cpp_key_names_type(K), !,   % ... a CLASS's (0.201): a function's keyed name, libc++'s `using __adl_only::make_error_condition;' before the call that ADL answers, was made a type, and the call of it `typedef(...)'; such a using reaches the check and the lowering, which take it as nothing
    cpp_subst(Ss, [N-base([], [typedef(K)])], Ss1), cpp_stmts(Ctx, Ss1, Ts).
%% A LOCAL CLASS (0.121; [class.local]) -- one defined in a function body, named or not, with member functions or bases (a plain struct of data stays C's) -- is a
%% class of the unit under a name of its own, registered and emitted where the walk meets it as a closure's class is (cpp_lambda_), and the statements after it
%% name it by that name. Its name is unique (`Loc.local_7'), so two functions' `Loc' are two classes. libc++ 18's `variant' assigns an alternative through
%% `struct { void operator()(true_type) const {...} void operator()(false_type) const {...}; __assignment *__this; _Arg &&__arg; } __impl{this, std::forward<_Arg>(__arg)};'.
cpp_stmts(Ctx, [declare(L, base(_, [class(K, N, Bases, Ms)]))|Ss], Ts) :- atom(N), N \== anon, !,
    cpp_local_class(L, K, N, Bases, Ms, Name), cpp_class_scoped(Ss, N, Name, Ss1), cpp_rc_here(Ts, Ts1), cpp_stmts(Ctx, Ss1, Ts1).
%% A PLAIN LOCAL STRUCT OR UNION (0.201; [class.local]) is the unit's under a name of its own too: the table holds one tag a name, and two
%% functions' -- or two instances of one function template's -- `struct X { T a; char b; }' had one layout, the first met (`f<double>()'
%% read f<int>'s `sizeof(X)', a silent wrong answer; libc++ 18's std::expected asks `__fits_in_tail_padding<_First, _Second>', a lambda's
%% local struct, of each instance: `variable_template_not_constant'). It stays C's, its members' types resolved, named once per text as
%% the instance has it (`X.local_7_<tag>'); one that a member of class type promotes, a `std::string' among them, takes the local class
%% road, as a file-scope one is promoted (cpp_struct_promotes). The statements after it name it by its new name.
cpp_stmts(Ctx, [S0|Ss], Ts) :- cpp_tag_step(plain, S0, Ss, Ss1), !, cpp_stmts(Ctx, Ss1, Ts).
%% A REFERENCE'S TEMPORARY LIVES THROUGH A COMMA, A CONDITIONAL AND A CAST TO A REFERENCE ([class.temporary]/6.6 to /6.8; 1.6.260): `const T &r = (i, mk(4).b);', `c ? mk(5).b : mk(6).b' and
%% `static_cast<T &&>(mk(9).b)' over a member of a call's value ended the value with the statement, and r named a destroyed object, with no word. The declaration is written as the one whose
%% temporary lives: the comma's left operand a statement of its own before it, where it makes no object to destroy, the conditional the member of a conditional, the cast its operand
cpp_stmts(Ctx, [declaration(L, none, B, [var(N, T, I)])|Ss], Ts) :- nonvar(I), ( T = ref(_, _) ; T = rref(_, _) ), nb_getval('$cpp_in_lib', no), cpp_ext_rewrite(I, Ctx, As, I1), !, findall(expr(L, comma(A, cast(base([], [void]), int(0)))), member(A, As), Es), append(Es, [declaration(L, none, B, [var(N, T, I1)])|Ss], Ss1), cpp_stmts(Ctx, Ss1, Ts).
%% A BLOCK'S UNION WITH A MEMBER FUNCTION IS A LOCAL CLASS (1.6.193; [class.local], [class.union]/1), declared alone, with its objects or in a
%% typedef: the reader gives it C's form, which has no member `d', and `typedef union { int x; int d(); } TU;' was `no member named 'd''
cpp_stmts(Ctx, [S0|Ss], Ts) :- cpp_block_union(S0, U, C), !, cpp_subst_term(U, C, S0, S), cpp_stmts(Ctx, [S|Ss], Ts).
%% A BLOCK'S ENUMERATION THAT HIDES A NAME IS ONE OF ITS OWN (1.6.193; [basic.scope.block], [basic.scope.hiding], [dcl.enum]/11): the tables hold
%% one enumeration and one enumerator a name, so `enum E : long long { A = 1LL << 40 };' in a block under another `E' took the outer's type
%% and the outer's A, `enum { A = 70 };' in a block the file's A, and three blocks' `E' the first one's size, each with no word. Where its
%% name or an enumerator's is known already, the enumeration takes a name of its own, `E.local_7', as a plain local struct does (0.201), and so
%% does each enumerator of an unscoped one, in the statements after it up to a declaration that hides the name again (cpp_hid_list/3)
cpp_stmts(_, [S0|_], _) :- cpp_enum_deferred(S0), fail.
cpp_stmts(Ctx, [S0|_], _) :- cpp_block_enum_check(Ctx, S0), fail.   % (1.6.218)
cpp_stmts(Ctx, [S0|Ss], Ts) :- cpp_tag_step(enum, S0, Ss, Ss1), !, cpp_stmts(Ctx, Ss1, Ts).
%% ... AND ONE OF A MEMBER FUNCTION WHOSE ENUMERATOR HAS THE SIZE OF A TYPE OF THE CLASS (1.6.214, cpp_own_size/2): `int g() { enum { E = sizeof(S) }; ... }' was the file's S, with no word
cpp_stmts(Ctx, [S0|Ss], Ts) :- nb_getval('$cpp_in_lib', no), cpp_enum_defined(S0, S1, _, Es0, Es), cpp_class_ctx(C), atom(C), C \== none, cpp_own_sizes_(Es0, Es1), cpp_enum_own_base(C, Es1, Es), Es \== Es0, !, cpp_stmts(Ctx, [S1|Ss], Ts).
%% ... AND ONE WHOSE VALUES THE LOWERING FOLDS NOT, a block's constant's, a constexpr reference's, a pointer's and a call's (1.6.219): `struct S { int f() { constexpr const int &lr = g; enum { C = lr
%% }; ... } };' alone in its file was 0 for g's 3, with no word, where a second enumeration of the name had it right
cpp_stmts(Ctx, [S0|Ss], Ts) :- cpp_enum_defined(S0, S1, L, Es0, Es), nb_getval('$cpp_in_lib', no), ( cpp_names_local(Es0) -> true ; cpp_enum_unfolded(Es0, 0, []) ), \+ cpp_block_enum_said(L), cpp_enum_fixed_note(Es0),
    cpp_fold_enumerators_in(Ctx, L, scoped('$none'), Es0, Es), Es \== Es0, !, cpp_stmts(Ctx, [S1|Ss], Ts).
cpp_stmts(_, [S0|_], _) :- cpp_enum_note_own(S0), fail.
%% A BLOCK'S `thread_local' OBJECT WITH NO STORAGE CLASS IS STATIC ([dcl.stc]/4: "the thread_local specifier implies static if no
%% other storage-class-specifier appears"; 1.6.172): `thread_local int n = 8;' in a body was an automatic object, made again in each
%% call, so `n++' kept nothing where clang++'s program counts by thread
cpp_stmts(Ctx, [declaration(L, none, B, Vs)|Ss], Ts) :- cpp_thread_local_q(B), !, cpp_stmts(Ctx, [declaration(L, static, B, Vs)|Ss], Ts).
%% AN UNNAMED PLAIN LOCAL STRUCT OR UNION OF THE PROGRAM'S (0.236; [class.local]) is a class of its own too: `struct { int z; } v;' in a
%% function is named where it is met, its variables' type that name, its type information its local name, `Z2nlvE3$_0' -- it was
%% `4anon', and two such structs of one text one type
cpp_stmts(Ctx, [declaration(L, Sto, B, Vs)|Ss], Ts) :- B = base(_, [class(K, N, Bases, Ms)]), atom(N), N \== anon, !,   % A NAMED LOCAL CLASS DEFINED IN ITS OBJECT'S DECLARATION, `struct S2 { int m(int); } o;'
    cpp_sco_tag(K, N, E), cpp_subst_term(class(K, N, Bases, Ms), E, declaration(L, Sto, B, Vs), D1),   % (1.6.22): the class, then the declaration of its objects by its name, each object's type, elaborated (1.6.71)
    cpp_stmts(Ctx, [declare(L, base([], [class(K, N, Bases, Ms)])), D1|Ss], Ts).          % too -- `o.m(1)' was `no_member(m, ...)'
cpp_stmts(Ctx, [declaration(L, Sto, base(Q, [C0]), Vs)|Ss], Ts) :- compound(C0), C0 = class(K, anon, _, _), nb_current('$cpp_anon_objs', AO), member(C1-N, AO), C1 == C0, !,   % `auto c = ob;' over a file's object of an unnamed class (1.6.193, cpp_sco_items/2)
    cpp_sco_tag(K, N, CE), cpp_subst_term(C0, CE, declaration(L, Sto, base(Q, [C0]), Vs), D1), cpp_stmts(Ctx, [D1|Ss], Ts).
cpp_stmts(Ctx, [declaration(L, Sto, B, Vs)|Ss], Ts) :- B = base(_, [class(K, anon, Bases, Ms)]), !,
    cpp_local_class(L, K, anon, Bases, Ms, Name), cpp_subst_term(class(K, anon, Bases, Ms), typedef(Name), declaration(L, Sto, B, Vs), D1), cpp_stmts(Ctx, [D1|Ss], Ts).   % an UNNAMED class is the type of the declaration, its variables' types the same term
%% A FUNCTION THAT A BLOCK DECLARES HIDES THE NAME'S OUTER OVERLOADS TO THE BLOCK'S END ([basic.lookup]/1, [basic.scope.block],
%% [over.dcl]; 1.6.22): `{ void ov(int); ov(2.5); }' calls ov(int), the 2.5 converted, where the file's ov(double) was the
%% best of every overload. The block's declarations of a name are its overloads in the statements after them
%% ('$cpp_blkfns', cpp_blk_hidden/2 in the overload searches), and the name's own again where the block ends
cpp_stmts(Ctx, [S|Ss], Ts) :- S = declaration(_, _, _, Vs), is_list(Vs), nb_getval('$cpp_in_lib', no), once(member(var(operator(_), fn(_, _, _), _), Vs)), !, cpp_block_check(S), cpp_register_([S]), cpp_item_seen(S), cpp_stmts(Ctx, Ss, Ts).   % ... an operator function's, seen from there on (1.6.284): `int operator+(W, int);' in a block was a Prolog type error
cpp_stmts(Ctx, [S|Ss], [S1|Ts]) :- S = declaration(L, _, _, Vs), cpp_block_fn_decls(Vs, Ds), !,
    cpp_where(stmt(declaration, L), cpp_stmt(Ctx, S, S1)),
    ( nb_current('$cpp_blkfns', B0) -> true ; B0 = [] ), cpp_blk_outer_off(Ds, B0, B9), append(Ds, B9, B1), nb_setval('$cpp_blkfns', B1),
    ( catch(cpp_stmts(Ctx, Ss, Ts), E, ( nb_setval('$cpp_blkfns', B0), throw(E) )) -> nb_setval('$cpp_blkfns', B0) ; nb_setval('$cpp_blkfns', B0), fail ).
cpp_stmts(Ctx, [S|Ss], [S1|Ts]) :- S = bindings(L, _, Ns, _), memberchk(pack(_), Ns), !,   % a structured binding pack (0.198, cpp_binding_names): the statements after it name its elements
    nb_setval('$cpp_bindpack', none), cpp_where(stmt(bindings, L), cpp_stmt(Ctx, S, S1)), nb_getval('$cpp_bindpack', PB), nb_setval('$cpp_bindpack', none),
    ( PB == none -> Ss1 = Ss ; cpp_subst(Ss, PB, Ss1) ), cpp_stmts(Ctx, Ss1, Ts).
cpp_stmts(Ctx, [S|Ss], [S1|Ts]) :- cpp_self_named(S), ( S =.. [F, L|_], integer(L) -> W = stmt(F, L) ; W = stmt ), cpp_where(W, cpp_stmt(Ctx, S, S1)), cpp_stmts(Ctx, Ss, Ts).
%% A BLOCK'S STATEMENT THAT DEFINES A PLAIN CLASS, A UNION OR AN ENUMERATION, WITH OR WITHOUT ITS OBJECTS, under the name of its own that the block
%% gives it, the statements after it with it: one step for the body's walk (cpp_stmts/3, whose comments say each) and for the walk that
%% deduces a result (cpp_first_return_in_/3; 1.6.196) -- a lambda that returned an object of its body's own struct, or whose
%% body defined an `enum class' before its return, was `lambda_result_type' or `unknown type name'
cpp_tag_step(plain, declare(L, base(Q, [S0])), Ss, Ss2) :- cpp_plain_local(S0, K, N, Ms0), \+ '$cpp_localst'(_, N), !, ( cpp_class_ctx(Hc) -> true ; Hc = none ), cpp_incomplete_members_check(L, Hc, Ms0), cpp_abstract_members_check(L, none, Ms0),   % (1.6.214)
    (   K == struct, cpp_struct_promotes(N, Ms0)
    ->  Ss2 = [declare(L, base(Q, [class(struct, N, [], Ms0)]))|Ss]
    ;   cpp_plain_local_name(L, K, N, Ms0, Name, Ms), S =.. [K, Name, Ms], ccl_note_spec(S), cpp_class_scoped(Ss, N, Name, Ss1),
        Ss2 = [declare(L, base(Q, [S]))|Ss1] ).
cpp_tag_step(enum, declare(L, base(Q, [E0])), Ss, Ss2) :- cpp_enum_hides(E0, F, N, Es0), !,
    cpp_enum_local_name(L, N, Es0, Name, Es1, Map1), cpp_enum_local_scoped(F, N, Name, Es1, Map1, Es, Map0), cpp_hid_keyed(Map0, Map), ( N == anon -> E1 = enum(anon, Es) ; E1 =.. [F, Name, Es] ), cpp_enum_local_note(E1), cpp_hid_list(Ss, Map, Ss1), Ss2 = [declare(L, base(Q, [E1]))|Ss1].
cpp_tag_step(enum, declaration(L, Sto, base(Q, [E0]), Vs), Ss, Ss2) :- Vs \== [], cpp_enum_hides(E0, _, N, Es0), !,   % ... with its objects, `enum E { B } e = B;'
    (   N == anon -> cpp_enum_local_name(L, N, Es0, _, Es, Map0), cpp_hid_keyed(Map0, Map), E1 = enum(anon, Es), cpp_enum_local_note(E1),
        cpp_subst_term(E0, E1, Vs, Vs1), cpp_hid_vars(Vs1, Map, Vs2), cpp_hid_list([declaration(L, Sto, base(Q, [E1]), Vs2)|Ss], Map, Ss2)
    ;   cpp_subst_term(E0, enum(N, none), declaration(L, Sto, base(Q, [E0]), Vs), D1), Ss2 = [declare(L, base([], [E0])), D1|Ss] ).
cpp_tag_step(enum, declaration(L, Sto, base(Q, [S0]), Vs), Ss, Ss2) :- Vs \== [], cpp_unnamed_local(S0, K, Ms0), \+ nb_current('$cpp_in_lib', yes), \+ cpp_unnamed_copied(Vs, S0), !,
    cpp_unnamed_local_name(L, K, Ms0, Name, Ms), S =.. [K, Name, Ms], ccl_note_spec(S),
    cpp_subst_term(S0, S, declaration(L, Sto, base(Q, [S0]), Vs), D1), Ss2 = [declare(L, base([], [S])), D1|Ss].
cpp_tag_step(enum, declaration(L, Sto, B, Vs), Ss, Ss2) :- B = base(_, [E0]), compound(E0), E0 = enum_class(N, Es), atom(N), N \== anon, is_list(Es), Vs \== [], !,   % ... AND A SCOPED ENUMERATION (1.6.172; [dcl.enum]/5): `enum class L : char { M, N } l1 = L::N;' in a body was an int, four bytes; the enumeration, then its objects by its name
    cpp_subst_term(E0, enum(N, none), declaration(L, Sto, B, Vs), D1), Ss2 = [declare(L, base([], [E0])), D1|Ss].
%% ... A BLOCK'S ENUMERATOR THAT IS NO CONSTANT BESIDE A constexpr CALL (1.6.218; [dcl.enum]/5): `enum { t = four(), u = t + g(1) };' over a g that is not constexpr, and a
%% division by zero, were taken in a block, where the file's are refused; the reader leaves an initializer that calls a constexpr function to the desugaring
cpp_block_enum_check(Ctx, S) :- nb_getval('$cpp_in_lib', no), ( S = declare(L, base(_, [E])) ; S = declaration(L, _, base(_, [E]), _) ), compound(E), ( E = enum(_, Es) ; E = enum_class(_, Es) ), is_list(Es), cpp_enum_unfolded(Es, 0, []), \+ cpp_block_enum_said(L), !, cpp_enum_fixed_note(Es), cpp_block_enum_vals(Es, Ctx, L).
cpp_block_enum_said(L) :- nb_current('$ccl_soft', Es), is_list(Es), member(error(refusal(M, here(_, L)), _), Es), ( memberchk(M, ['expression is not an integral constant expression', 'enumerator value is not a constant expression']) -> true ; atom(M), sub_atom(M, 0, _, _, 'reference to local variable') ), !.   % the reader's word of it
%% ... and a class's, where the call is a namespace's function's: `struct S { enum { B = four() + g(1) }; };' was taken too
cpp_member_enums_check(L, S) :- nb_getval('$cpp_in_lib', no), compound(S), ( S = class(_, C, _, Ms) ; S = struct(C, Ms) ; S = union(C, Ms) ), atom(C), is_list(Ms), member(nested(base(_, [E])), Ms), compound(E), ( E = enum(_, Es) ; E = enum_class(_, Es) ), is_list(Es),
    ck_sub_term(X, Es), nonvar(X), X = call(id(N), _), atom(N), !, ( catch(cpp_in_class(C, cpp_block_enum_check(C, declare(L, base([], [E])))), Er, true) -> true ; true ), nonvar(Er), Er = error(not_lowered(with_notes(_, [n(_, [W|_])|_])), _), memberchk(W, ['division by zero', 'non-constexpr ']), throw(Er).
cpp_block_enum_vals(Es, Ctx, L) :- member(enumerator(M, X), Es), X \== none, \+ catch(ccl_const_eval(X, _), _, fail), nb_setval('$cpp_eval_why', none), \+ ( catch(cpp_unevaluated(cpp_expr(Ctx, X, X2)), _, fail), catch(cpp_watched_value(X2, V), _, fail), integer(V) ),
    ( catch(cpp_unevaluated(cpp_expr(Ctx, X, X3)), _, fail), cpp_eval_asked(X3) -> true ; true ), nb_current('$cpp_eval_why', why(_, _, _)), ( nb_current('$ccl_src_file', F), catch(dr_enum_value_line(F, M, L, L2), _, fail) -> true ; L2 = L ), cpp_eval_said(L2, ENs), !, ( nb_current('$cpp_enum_fixed', yes) -> EW = enumerator_not_constant(fixed(M)) ; EW = enumerator_not_constant(M) ), cpp_refuse(L2, with_notes(EW, ENs)).
cpp_label_type(S0, S1, D) :- compound(S0), ( S0 = label(L, N, S), S1 = label(L, N, S2) ; S0 = case(L, E, S), S1 = case(L, E, S2) ; S0 = default(L, S), S1 = default(L, S2) ), !, compound(S), ( ( S = typedef(_, _) ; S = using(_, _) ) -> D = S, S2 = empty ; cpp_label_type(S, S2, D) ).
%% ... and an inner block's hide those of the blocks around it (1.6.282; [basic.scope.block]): '$cpp_blkfns'' own block of a name is the number of its frames, '$cpp_blkdep'
cpp_blk_outer_off(Ds, B0, B) :- ccl_locals(Fs), length(Fs, D), ( nb_current('$cpp_blkdep', L0) -> true ; L0 = [] ), findall(N, ( member(N-_, Ds), memberchk(N-D0, L0), D0 =\= D ), Ns), findall(N-Ps, ( member(N-Ps, B0), \+ memberchk(N, Ns) ), B),
    findall(N-D, member(N-_, Ds), L1), append(L1, L0, L), nb_setval('$cpp_blkdep', L).
cpp_block_fn_decls(Vs, Ds) :- is_list(Vs), Vs \== [], findall(N-Ps, ( member(V, Vs), V = var(N, fn(_, Ps, _), none), atom(N) ), Ds), length(Ds, K), length(Vs, K).
%% AN OBJECT IS IN SCOPE IN ITS OWN INITIALIZER ([basic.scope.pdecl]/1; 1.6.196): `std::function<int(int)> fact = [&](int n) { return n < 2 ? 1 : n * fact(n - 1); };' was `use of undeclared identifier 'fact'',
%% the closure made before its name was declared
cpp_self_named(declaration(_, _, _, Vs)) :- is_list(Vs), member(var(N, T0, I), Vs), atom(N), nonvar(I), cpp_has_lambda(I), cpp_names_id(I, N), \+ cpp_has_auto(T0), catch(cpp_type(T0, T), _, fail), ccl_declare(N, T), fail.
cpp_self_named(_).
cpp_names_id(E, N) :- compound(E), ( E = id(M), M == N -> true ; E =.. [_|As], member(A, As), cpp_names_id(A, N) ), !.
cpp_td_bounds([], [], _, Ds, Ds).
cpp_td_bounds([var(N, T0, I)|Vs0], [var(N, T, I)|Vs], L, Ds0, Ds) :- !, cpp_td_bound(T0, T, L, Ds0, Ds1), cpp_td_bounds(Vs0, Vs, L, Ds1, Ds).
cpp_td_bounds([V|Vs0], [V|Vs], L, Ds0, Ds) :- cpp_td_bounds(Vs0, Vs, L, Ds0, Ds).
cpp_td_bound(T, T, _, Ds, Ds) :- \+ compound(T), !.
cpp_td_bound(arr(B, E0), arr(B1, E), L, Ds0, Ds) :- !, ( cpp_td_runs(B) -> ccl_gensym('$vtd', V), ( nb_current('$cpp_vtds', VBs) -> true ; VBs = [] ), nb_setval('$cpp_vtds', [V-B|VBs]), B1 = id(V), UL = base([], [unsigned, long]), Ds0 = [declaration(L, none, UL, [var(V, UL, B)])|Ds1] ; B1 = B, Ds1 = Ds0 ), cpp_td_bound(E0, E, L, Ds1, Ds).
cpp_td_bound(ptr(Q, E0), ptr(Q, E), L, Ds0, Ds) :- !, cpp_td_bound(E0, E, L, Ds0, Ds).
cpp_td_bound(T, T, _, Ds, Ds).
cpp_td_runs(B) :- compound(B), B \= int(_), \+ ( B = id(V), atom(V), sub_atom(V, 0, _, _, '$vtd') ), \+ catch(cpp_const_value(B, _), _, fail),
    \+ ( catch(( cpp_arg_type(B, T0), T0 \== unknown, ccl_unref(T0, T1), ccl_resolve_type(T1, T) ), _, fail), \+ ccl_is_integer(T) ).
cpp_block_typedefs([], []).
cpp_block_typedefs([var(N, T, _)|Vs], [N-T|B]) :- atom(N), !, cpp_block_typedefs(Vs, B).
cpp_block_typedefs([_|Vs], B) :- cpp_block_typedefs(Vs, B).
%% A BLOCK'S TYPEDEF AND ALIAS OF THE PROGRAM'S KEEP THEIR NAMES IN THE WORDS (1.6.67; [dcl.typedef]/1-2, [basic.scope.block]/1):
%% clang++ spells a type that a block's typedef names by that name, `cannot initialize a variable of type 'IP' (aka 'int *')',
%% where the substitution above left its target alone, `'int *''. In the program's code each such name is a typedef of the
%% unit under a name of its own, `IP.blktd_7', made once per text, place and function as a local class is (cpp_local_key/2),
%% and the statements after it name that typedef: the words spell it as the block wrote it (ck_blktd_name/2) and its (aka ...)
%% by its target. A target that names what the unit cannot name -- a decltype, a local's bound, a struct defined in it -- is
%% substituted still, and so is every typedef of a library's code. A TARGET THAT HOLDS A TEMPLATE'S INSTANCE OR A LIBRARY'S
%% CLASS IS SUBSTITUTED TOO (cpp_blktd_held/1): an instance is found by its own name (cpp_instance_of/3), and a key in its
%% place hid it -- `using V = std::variant<char, long, double>; std::variant_size_v<V>', `using C =
%% std::common_type_t<...>; C(2s + 5ms)' and libc++'s `std::forward<D>' of `using D = decltype(x)' over `Wrap<S> &&'. A
%% CLASS'S NAME IS ASKED AS A CLASS FIRST, and a file's typedef's by its own target: a library's class is registered at its
%% first use (cpp_class/2 loads it), so `typedef std::runtime_error RE; throw RE("re");' named a tag that no class held
%% yet, and its functional cast found no constructor, `no conversion from 'char *' to 'RE''. A tag that is no class -- the
%% program's plain struct, a C header's -- has no constructor to lose
cpp_blktd_named(_, B, B) :- \+ nb_getval('$cpp_in_lib', no), !.
cpp_blktd_named(_, [], []) :- !.
cpp_blktd_named(L, [N-T|B0], [N-X|B]) :- ( cpp_blktd_closed(T), cpp_blktd_key(L, N, T, K) -> X = base([], [typedef(K)]) ; X = T ), cpp_blktd_named(L, B0, B).
cpp_blktd_key(L, N, T, K) :- cpp_local_key(L, LK), '$cpp_blktd'(LK-N-T1, K0), T1 == T, !, K = K0.
cpp_blktd_key(L, N, T, K) :- ccl_gensym(blktd, G0), cpp_unit_tag(UT), ( UT == '' -> G = G0 ; atomic_list_concat([G0, '_', UT], G) ), atomic_list_concat([N, '.', G], K),
    ccl_note_typedef(K, T), cpp_note_const_td(K, T), cpp_add_instance_items([typedef(L, [var(K, T, none)])]), cpp_local_key(L, LK), assertz('$cpp_blktd'(LK-N-T, K)).
cpp_blktd_closed(T) :- ground(T), cpp_blktd_type(T).
cpp_blktd_type(base(Q, S)) :- !, is_list(Q), forall(member(X, Q), atom(X)), is_list(S), S \== [], forall(member(X, S), cpp_blktd_spec(X)).
cpp_blktd_type(ptr(Q, T)) :- !, is_list(Q), cpp_blktd_type(T).
cpp_blktd_type(ref(_, T)) :- !, cpp_blktd_type(T).
cpp_blktd_type(rref(_, T)) :- !, cpp_blktd_type(T).
cpp_blktd_type(arr(N, T)) :- !, ( integer(N) -> true ; N = int(I), integer(I) ), cpp_blktd_type(T).
cpp_blktd_type(fn(R, Ps, _)) :- is_list(Ps), cpp_blktd_type(R), forall(member(P, Ps), cpp_blktd_param(P)).
cpp_blktd_param(param(T, _)) :- !, cpp_blktd_type(T).
cpp_blktd_param(param(T, _, _)) :- !, cpp_blktd_type(T).
cpp_blktd_param(P) :- atom(P).
cpp_blktd_spec(X) :- atom(X), !.
cpp_blktd_spec(typedef(X)) :- atom(X),
    (   catch(cpp_class(X, _), _, fail) -> \+ cpp_blktd_held(X)
    ;   catch(ccl_typedef_of(X, T), _, fail) -> \+ cpp_blktd_held(X), cpp_blktd_type(T)
    ;   catch(ccl_tag(X, _), _, fail) -> true
    ;   catch(ir_cpp_incomplete_name(X), _, fail) ).   % ... and a class that the program declares and does not define (1.6.68): `typedef C IC; IC c;' in a block is `'IC' (aka 'C')'
cpp_blktd_held(X) :- '$cpp_inst'(X, _), !.
cpp_blktd_held(X) :- catch(cpp_lib_class(X), _, fail), !.
cpp_blktd_held(X) :- catch(ccl_typedef_of(X, T), _, fail), ck_sub_term(typedef(Y), T), atom(Y), Y \== X, cpp_blktd_held(Y), !.
%% ... AND AN INNER BLOCK'S TYPEDEF OF THE NAME HIDES IT TO THAT BLOCK'S END ([basic.scope.block]/1, [basic.lookup]/1; 1.6.67):
%% `typedef int *IP; { typedef double *IP; IP p = 3; }' gave the inner p the outer type, `'int *'', and a kept program's
%% `IP d = 1.5;' was refused. The substitution stops at a later typedef of the name in the statements it walks -- the
%% typedef's own types take the outer one -- and enters a statement that holds such a typedef by its parts
cpp_td_subst([], _, []) :- !.
cpp_td_subst([S|Ss], B, [S1|Ss1]) :- S = typedef(_, Vs), is_list(Vs), !, cpp_subst(S, B, S1), cpp_td_unbind(B, Vs, B1), ( B1 == [] -> Ss1 = Ss ; cpp_td_subst(Ss, B1, Ss1) ).
cpp_td_subst([S|Ss], B, [S1|Ss1]) :- cpp_td_subst_part(S, B, S1), cpp_td_subst(Ss, B, Ss1).
cpp_td_subst_part(X, B, Y) :- cpp_td_hides(X, B), !, ( is_list(X) -> cpp_td_subst(X, B, Y) ; X =.. [F|As], cpp_td_subst_parts(As, B, Bs), Y =.. [F|Bs] ).
cpp_td_subst_part(X, B, Y) :- cpp_subst(X, B, Y).
cpp_td_subst_parts([], _, []).
cpp_td_subst_parts([A|As], B, [C|Cs]) :- cpp_td_subst_part(A, B, C), cpp_td_subst_parts(As, B, Cs).
cpp_td_hides(X, B) :- compound(X), ck_sub_term(typedef(_, Vs), X), is_list(Vs), member(var(N, _, _), Vs), atom(N), memberchk(N-_, B), !.
cpp_td_unbind(B, Vs, B1) :- findall(N-T, ( member(N-T, B), \+ memberchk(var(N, _, _), Vs) ), B1).
%% ... AND AN INNER SCOPE'S OBJECT OF THE NAME HIDES IT (1.6.282; [basic.scope.scope]/4): `typedef int I; { int I = 2; int z = I * y; }' was `unexpected type name 'I': expected expression'. The typedef's own uses, which the walk of
%% the scopes finds (cpp_hid_list/3), take a name apart, and that name the type
cpp_td_objects(Ss, B, Ss1, B1) :- nb_getval('$cpp_in_lib', no), findall(N, ( member(N-_, B), atom(N), cpp_td_object(Ss, N) ), Ns), Ns \== [], !,
    findall(Y, ( member(N, Ns), atom_concat('$td:', N, K), ( Y = N-K ; Y = utag(N)-K ) ), M), cpp_hid_list(Ss, M, Ss1), findall(K-T, ( member(N-T, B), ( memberchk(N, Ns) -> atom_concat('$td:', N, K) ; K = N ) ), B1).
cpp_td_objects(Ss, B, Ss, B).
cpp_td_object(Ss, N) :- ck_sub_term(X, Ss), nonvar(X), ( X = declaration(_, _, _, Vs), is_list(Vs), memberchk(var(N, _, _), Vs) ; X = decl(_, Vs), is_list(Vs), memberchk(var(N, _, _), Vs) ; X = param(_, N) ; X = param(_, N, _) ; X = bindings(_, _, Ns, _), memberchk(N, Ns) ), !.
%% ... A NAME THAT AN OUTER TYPE HAS IS NOT NOTED, SINCE THE STATEMENTS HAVE ITS TARGET (1.6.214; [basic.scope.block]/1): an object of the outer type keeps its name for its type, so with
%% `typedef vector<int> V; V v; { typedef string V; v.push_back(1); }' the call was string's over v, WITH NO WORD, and with `U u; { typedef U *U; U q = &u; }' the look at u had no end
cpp_td_shadows([], _, []).
cpp_td_shadows([V|Vs], B, Ws) :- ( V = var(N, _, _), atom(N), memberchk(N-_, B), ( catch(ccl_typedef_of(N, _), _, fail) ; catch(ccl_tag(N, _), _, fail) ; catch(cpp_class(N, _), _, fail) ) -> Ws = Ws1 ; Ws = [V|Ws1] ), cpp_td_shadows(Vs, B, Ws1).
%% ... NOTED FOR THE STATEMENTS OF ITS BLOCK AND TAKEN BACK AT ITS END (0.127): the note was the unit's for the rest of the walk, and
%% every later function met `_Tp' as a known type
cpp_scoped_typedefs(Vs, Goal) :- ccl_note_typedefs(Vs), findall(N, ( member(var(N, _, _), Vs), atom(N) ), Ns),
    ( catch(Goal, E, ( cpp_unnote_typedefs(Ns), throw(E) )) -> cpp_unnote_typedefs(Ns) ; cpp_unnote_typedefs(Ns), fail ).
cpp_unnote_typedefs(Ns) :- forall(member(N, Ns), ccl_tab_del('$ccl_typedefs', N)), ccl_tables_changed.
%% std::rel_ops (0.136): `using namespace std::rel_ops;' (or `rel_ops' after `using namespace std;') puts all four operators in
%% force, `using std::rel_ops::operator>;' the one it names. The global '$cpp_relops' is `none', `all' or a list of operators.
cpp_relops_using(namespace(Q), all) :- cpp_relops_ns(Q), !.
cpp_relops_using(name(scoped(P, operator(Op))), [Op]) :- is_list(P), append(_, [rel_ops], P), memberchk(Op, ['!=', '>', '<=', '>=']), !.
cpp_relops_ns(rel_ops) :- !.
cpp_relops_ns(scoped(P, rel_ops)) :- is_list(P).
%% A USING OF A HEADER'S NAMESPACE DEEPER THAN std, OR OF ONE OF ITS FUNCTIONS OR OBJECTS (0.160; [namespace.udir], [namespace.udecl]):
%% namespaces flatten, and where two of them declare one name the deeper one's is keyed `<ns>.<name>' (cpp_ns_key), so a bare call
%% found the outer one alone -- `using namespace std::chrono; floor<seconds>(d)' met <cmath>'s floor, and `abs(d)' of a duration the
%% C library's. In force at namespace scope for the rest of the unit and in a block to its end ('$cpp_usings': `ns(Path)' for a
%% directive, `name(Path, N)' for a declaration), a bare call of a name keyed there takes the key first and the bare name's own road
%% if the key's candidates refuse, as a keyed qualified call does (cpp_call). `using namespace std;' brings nothing: std's names are
%% the outermost, the bare ones; a declaration of a CLASS keeps the block rule above.
cpp_op_using(name(scoped(Path, operator(Op))), [op(Op, Sg)]) :- nb_getval('$cpp_in_lib', no), atom(Op), is_list(Path), findall(S, ( member(S, Path), atom(S), S \== global ), Sg), ( catch('$cpp_op_ns'(_, _, P), _, fail), ( Sg == [] -> P == [] ; append(_, Sg, P) ) -> true ).
cpp_hdr_using(namespace(Q), [ns(Segs)]) :- \+ cpp_relops_ns(Q), cpp_using_ns_segs(Q, Segs0), Segs0 \== [], ( Segs0 = [global|Segs] -> true ; Segs = Segs0 ), Segs \== [], Segs \== [std], !.
cpp_hdr_using(name(scoped(Path, N)), [name(Path, N)]) :- atom(N), is_list(Path), Path \== [], Path \== [std], cpp_ns_key(Path, N, K), K \== N,
    once(( cpp_hdr_item(K, I), ( cpp_fn_item(I, _) ; I = template(_, _, I2), cpp_fn_item(I2, _) ; I = declaration(_, _, _, [var(_, T, _)]), T \= fn(_, _, _) ) )), !.
cpp_with_usings(Us, Goal) :- ( nb_current('$cpp_usings', U0) -> true ; U0 = [] ), append(Us, U0, U1), nb_setval('$cpp_usings', U1),
    ( catch(Goal, E, ( nb_setval('$cpp_usings', U0), throw(E) )) -> nb_setval('$cpp_usings', U0) ; nb_setval('$cpp_usings', U0), fail ).
cpp_using_key(F, K) :- nb_current('$cpp_usings', Us), Us \== [], \+ nb_current('$cpp_in_lib', yes), \+ ( nb_current('$cpp_using_skip', Sk), memberchk(F, Sk) ),   % never inside a library's code, whose names the program's usings do not reach
    member(U, Us), ( U = ns(Path) ; U = name(Path, F) ), cpp_ns_key(Path, F, K), K \== F, \+ catch('$cpp_ns_own'(K), _, fail), !.   % a HEADER's key: the program's own namespaces are 0.139's renaming before the walk (cpp_using_map/4), and its usings must never redirect a name here (`nsusing.cpp': `a::f()' called b's f)
%% ... a header's keyed TYPE (0.161): `class' a class or an alias, `template' a class or alias template; `using std::ranges::less;' at namespace scope
cpp_hdr_type_using(name(scoped(Path, N)), [name(Path, N)]) :- atom(N), is_list(Path), Path \== [], Path \== [std], cpp_ns_key(Path, N, K), K \== N,
    once(( cpp_hdr_item(K, I), cpp_key_type_item(I, _) )), !.
cpp_using_type_key(N, Kind, K) :- cpp_using_key(N, K), once(( cpp_hdr_item(K, I), cpp_key_type_item(I, Kind) )).
cpp_key_type_item(declare(_, base(_, [S])), class) :- ( S = class(_, _, _, Ms) ; S = struct(_, Ms) ; S = union(_, Ms) ), Ms \== none, !.
cpp_key_type_item(typedef(_, _), class) :- !.
cpp_key_type_item(template(_, _, I), template) :- cpp_key_type_item(I, class).
cpp_key_names_type(K) :- ( once(( cpp_hdr_item(K, I), cpp_key_type_item(I, _) )) ; catch(cpp_class_l(K, _), _, fail) ; ccl_tag(K, _) ; ccl_typedef_of(K, _) ), !.
%% ... and its OBJECT or its one FUNCTION named as a value (0.161): `auto b = begin;' under `using namespace std::ranges;' is ranges::begin
cpp_using_value(K, id(G)) :- cpp_global_var(K, G), !.
cpp_using_value(K, id(Name)) :- cpp_lazy_fn_value(K, Name), !.
%% ... the object, which a using of its namespace gives for the bare name: no set of the outer namespace's functions of the name -- `auto b = begin;' under
%% `using namespace std::ranges;' was `incompatible initializer of type '<overloaded function type>'', std::begin's
cpp_using_object(N) :- cpp_using_key(N, K), cpp_global_var(K, _), !.
%% the bare name's own road, the key's having refused: the name is no more redirected while it is walked
cpp_without_using(F, Goal) :- ( nb_current('$cpp_using_skip', S0) -> true ; S0 = [] ), nb_setval('$cpp_using_skip', [F|S0]),
    ( catch(Goal, E, ( nb_setval('$cpp_using_skip', S0), throw(E) )) -> nb_setval('$cpp_using_skip', S0) ; nb_setval('$cpp_using_skip', S0), fail ).
cpp_relops_join(none, Ops, Ops) :- !.
cpp_relops_join(all, _, all) :- !.
cpp_relops_join(_, all, all) :- !.
cpp_relops_join(R0, Ops, R) :- append(R0, Ops, R1), sort(R1, R).
cpp_with_relops(Ops, Goal) :- nb_getval('$cpp_relops', R0), cpp_relops_join(R0, Ops, R), nb_setval('$cpp_relops', R),
    ( catch(Goal, E, ( nb_setval('$cpp_relops', R0), throw(E) )) -> nb_setval('$cpp_relops', R0) ; nb_setval('$cpp_relops', R0), fail ).
%% ... AND THE OPERATOR ROAD TAKES THEM (0.136): `a > b' of a class, a struct or a union with no operator of its own, while one
%% is in force and only in the program's own code (a library function's lookup finds its namespace's operators first and stops
%% there), through its template under its key: `rel_ops.op.gt.2', whose body is `__y < __x'. After the free operators, since
%% a library's own (`operator!=(const basic_string &, const basic_string &)') is more specialized than rel_ops's for any type it
%% takes, and before the rewritten candidates, which C++17 does not have.
cpp_relops_call(Op, A, [B], E) :- memberchk(Op, ['!=', '>', '<=', '>=']), nb_current('$cpp_relops', R), R \== none, ( R == all -> true ; memberchk(Op, R) ),
    nb_getval('$cpp_in_lib', no), ( cpp_op_operand(A) ; cpp_op_operand(B) ), cpp_op_word(Op, W), atomic_list_concat(['rel_ops.op.', W, '.2'], Name),
    catch(cpp_call(none, id(Name), [A, B], E), error(not_lowered(_), _), fail), E = call(id(F), _), atom(F), ccl_declared(F, fn(_, _, _)), !.
%% <complex>'S LITERAL OPERATORS MADE VISIBLE (0.179; [lex.ext]/1, [namespace.udir]): `3i', `2.0i', `1.5if' and `3il' call a literal
%% operator where unqualified lookup finds one, else they are GNU's imaginary literals, as clang reads them (cpp_udl_imag/3). libc++
%% declares `operator""i', `if' and `il' in std::literals::complex_literals, inline namespaces of std, so `using namespace std;', a
%% using-directive of `std::literals', `std::complex_literals' or `std::literals::complex_literals', or a using-declaration of the one
%% operator, makes them visible -- at namespace scope for the rest of the unit or of the namespace's block it stands in, in a block to
%% its end, as rel_ops's are ('$cpp_cplxlit':
%% `none', `all' or a list of suffixes). With `using namespace std::complex_literals;' the lexers' `2.0i' was a `_Complex double', and
%% `std::complex<double> z = 1.0 + 2.0i;' was refused (`no_member(real, ...)'); without one, a `_Complex' value stays the program's.
cpp_cplxlit_using(namespace(Q), all) :- cpp_using_ns_segs(Q, Segs0), ( Segs0 = [global|Segs] -> true ; Segs = Segs0 ), cpp_cplxlit_ns(Segs), !.
cpp_cplxlit_using(name(scoped(P, operator(literal(S)))), [S]) :- memberchk(S, [i, if, il]), is_list(P), last(P, N), memberchk(N, [std, literals, complex_literals]), !.
cpp_cplxlit_ns([std]).            cpp_cplxlit_ns([std, literals]).    cpp_cplxlit_ns([std, complex_literals]).
cpp_cplxlit_ns([std, literals, complex_literals]).                    cpp_cplxlit_ns([literals]).
cpp_cplxlit_ns([complex_literals]).                                    cpp_cplxlit_ns([literals, complex_literals]).
cpp_cplxlit_covered(Sx) :- nb_current('$cpp_cplxlit', C), ( C == all -> true ; Sx \== all, is_list(C), forall(member(S, Sx), memberchk(S, C)) ).
cpp_with_cplxlit(Sx, Goal) :- nb_getval('$cpp_cplxlit', C0), cpp_relops_join(C0, Sx, C), nb_setval('$cpp_cplxlit', C),
    ( catch(Goal, E, ( nb_setval('$cpp_cplxlit', C0), throw(E) )) -> nb_setval('$cpp_cplxlit', C0) ; nb_setval('$cpp_cplxlit', C0), fail ).
cpp_cplxlit_visible(S) :- nb_current('$cpp_cplxlit', C), ( C == all -> true ; is_list(C), memberchk(S, C) ), !.
%% ... ELSE GNU'S IMAGINARY LITERAL, as the lexers made it before C++14's <complex> took the suffixes: `3i' a `_Complex int' (a long
%% where the value needs it), `3il' a `_Complex long', `2.0i' a `_Complex double', `1.5if' a `_Complex float', `1.0il' a `_Complex long
%% double', its text kept; `3if' a `_Complex int', the `f' dropped, as clang reads it
cpp_udl_imag(i, int(N), imagi(Sp, N)) :- !, ccl_imag_specs(imagi, N, Sp).
cpp_udl_imag(if, int(N), imagi(Sp, N)) :- !, ccl_imag_specs(imagi, N, Sp).
cpp_udl_imag(il, int(N), imagi(Sp, N)) :- !, ccl_imag_specs(imagli, N, Sp).
cpp_udl_imag(i, ldbl(A), imag(F)) :- !, cpp_text_double(A, F).
cpp_udl_imag(if, ldbl(A), imagf(F)) :- !, cpp_text_double(A, F).
cpp_udl_imag(il, ldbl(A), imagl(A)) :- !.
cpp_udl_imag(S, L, _) :- cpp_refuse(0, literal_operator_not_visible(S, L)).
cpp_text_double(A, F) :- atom_codes(A, Cs), once(phrase(ccl_number(0, tok(float, F, _)), Cs)).   % the double nearest the text, as the lexers read a decimal or a hex one
cpp_local_class(L, K, N, Bases0, Ms0, Name) :- cpp_local_key(L, LK), '$cpp_localcls'(LK-class(K, N, Bases0, Ms0), Name), !, cpp_rc_again_faults(Name).   % ONCE per text, as a lambda is: the result of a function is deduced from a walk of its first return, and the walk that emits meets the class again -- and per place and function in the program's code (0.236, cpp_local_key/2)
cpp_local_class(L, K, N, Bases0, Ms0, Name) :-
    ccl_gensym(local, G0), cpp_unit_tag(UT), ( UT == '' -> G = G0 ; atomic_list_concat([G0, '_', UT], G) ), ( N == anon -> Name = G ; atomic_list_concat([N, '.', G], Name) ),   % the unit's tag in the name (0.192)
    ( N == anon -> Bases1 = Bases0, Ms = Ms0 ; cpp_rename_names(Bases0, ['$deep'-yes, N-Name], Bases1), cpp_rename_names(Ms0, ['$deep'-yes, N-Name], Ms) ), ( nb_getval('$cpp_in_lib', no), cpp_class_ctx(BC), atom(BC), BC \== none -> cpp_bases_in(BC, Bases1, Bases) ; Bases = Bases1 ),   % its own name inside it is the new one
    cpp_fsig_now(Encl), ( N == anon -> cpp_local_note(anon, Name, Encl) ; assertz('$cpp_pf_local'(Name, N, Encl)), cpp_local_note(named(N), Name, Encl) ),   % the function it is written in: its members' own names (0.166), its local name (0.236)
    ( nb_getval('$cpp_in_lib', no), cpp_class_ctx(EC), atom(EC), EC \== none -> cpp_encloses(Name, EC) ; true ),   % IN THE CLASS WHOSE MEMBER FUNCTION IT IS WRITTEN IN, as a closure is (1.6.214; [class.local]/1, [basic.lookup.unqual]/7): its types, its member templates, its enumerators and its static members
    ( Bases == [] -> true ; cpp_promote_plain_bases(Bases) ), cpp_promote_nested_bases(Ms),   % a local class's base that is a plain struct, the file's or the block's, is a class from here (1.6.214): `struct L { int l; }; struct M : L { };' in a function was `variable has incomplete type 'M''
    cpp_note_encl_consts(Name), cpp_local_decltypes(Ms, Ms3), cpp_local_statics(Ms3, Bases, Ms2), cpp_local_locals(Ms2, Bases, Ms1),
    ( K == union, nb_getval('$cpp_in_lib', no) -> assertz('$cpp_union'(Name)) ; true ),   % a block's union shares its members' storage as a file's does (1.6.259): it was laid as a struct, and its class members were made and destroyed with it
    cpp_isolated(( cpp_register_class(K, L, Name, Bases, Ms1), cpp_rc_class_item(declare(L, base([], [class(K, Name, Bases, Ms1)])), Its) )),
    cpp_add_instance_items(Its), cpp_local_key(L, LK), assertz('$cpp_localcls'(LK-class(K, N, Bases0, Ms0), Name)), cpp_rc_note_faults(Name), cpp_trace(local_class(Name)).
%% A LOCAL OR A NESTED CLASS'S BASE IS LOOKED UP IN THE CLASS AROUND IT, C, FIRST (1.6.214; [class.local]/1, [basic.lookup.unqual]/7): `struct L : In { int z; };' in a
%% member function of a class with a member class In had no base of the name, or the file's; and `struct G { struct In { ... }; struct L : In { }; };' beside a file's In with
%% constructors had the file's, with no word
cpp_bases_in(_, [], []).
cpp_bases_in(C, [base(A, B0)|Bs], [base(A, B)|Cs]) :- ( B0 = virtual(X) -> B = virtual(Y) ; X = B0, B = Y ),
    ( atom(X), catch(cpp_class_typedef(C, X, _), _, fail), catch(cpp_in_class(C, cpp_type(base([], [typedef(X)]), T)), _, fail), T = base(_, [typedef(Y0)]), atom(Y0) -> Y = Y0 ; Y = X ), cpp_bases_in(C, Bs, Cs).
%% A MEMBER'S `decltype' TYPE IS RESOLVED WHERE THE CLASS STANDS ([class.local]/1, [dcl.type.decltype]/1; 1.6.72), before its
%% registration, which walks in no function's scope: `struct S { decltype(lam) f; int k; };' over a local lambda `lam' was
%% `not lowered yet: decltype_unknown', where clang++ builds it
cpp_local_decltypes([], []).
cpp_local_decltypes([member(T0, F, I)|Ms], [member(T, F, I)|Ns]) :- T0 = base(_, [decltype(_)]), catch(cpp_type(T0, T1), _, fail), !, T = T1, cpp_local_decltypes(Ms, Ns).
cpp_local_decltypes([M|Ms], [M|Ns]) :- cpp_local_decltypes(Ms, Ns).
%% A LOCAL CLASS IS ITS PLACE'S AND ITS FUNCTION'S (0.236; [class.local], [temp.inst]): two local classes of one text in two blocks or two
%% functions, or in two instances of one function template, are two classes -- `{ struct L {}; } { struct L {}; }' was one, their type
%% information one. Keyed by the line and the description of the function the outermost closure is made in (cpp_fsig_root/2), as a
%% lambda in a closure's body is; the library's stay one per text
cpp_local_key(_, lib) :- nb_current('$cpp_in_lib', yes), !.
cpp_local_key(L, at(L, R)) :- cpp_fsig_now(F0), cpp_fsig_root(F0, R).
cpp_block_record(declare(L, base(_, [S])), L, Ms) :- !, cpp_plain_local(S, _, _, Ms).
cpp_block_record(declaration(L, _, B, _), L, Ms) :- !, cpp_decl_record_members(B, Ms).
cpp_block_record(typedef(L, Vs), L, Ms) :- member(var(_, T, _), Vs), cpp_decl_record_members(T, Ms), !.
cpp_decl_unknowns(L, Ms, Ex, Fs) :- findall(f(ML, W, M), ( member(M, Ms), cpp_member_type(M, T), cpp_type_unknown_(T, Ex, W), cpp_unknown_member_line(L, M, ML) ), Fs).
cpp_plain_local(struct(N, Ms), struct, N, Ms) :- atom(N), N \== anon, is_list(Ms).   % a plain local struct or union's definition (0.201; cpp_stmts)
cpp_plain_local(union(N, Ms), union, N, Ms) :- atom(N), N \== anon, is_list(Ms).
cpp_plain_local_name(L, K, N, Ms0, Name, Ms) :- cpp_local_key(L, LK), '$cpp_localst'(LK-K-N-Ms1, Name), Ms1 == Ms0, !, cpp_plain_local_ms(N, Name, Ms0, Ms).   % ONCE per text, place and function, as a local class is
cpp_plain_local_name(L, K, N, Ms0, Name, Ms) :-
    ccl_gensym(local, G0), cpp_unit_tag(UT), ( UT == '' -> G = G0 ; atomic_list_concat([G0, '_', UT], G) ), atomic_list_concat([N, '.', G], Name),
    cpp_local_key(L, LK), assertz('$cpp_localst'(LK-K-N-Ms0, Name)), cpp_fsig_now(Encl), cpp_local_note(named(N), Name, Encl), cpp_plain_local_ms(N, Name, Ms0, Ms).
cpp_plain_local_ms(N, Name, Ms0, Ms) :- cpp_rename_names(Ms0, ['$deep'-yes, N-Name], Ms1), cpp_plain_members(Ms1, Ms).   % its own name inside it the new one, its members' types resolved
%% ... BUT AN OBJECT GIVEN ANOTHER OF ITS TYPE, `auto y = t;' over a file's `static const struct { ... } t;' (1.6.214): the type is that object's, deduced,
%% and defines nothing here -- a struct that the declaration defines is no other object's type. It was `no viable conversion from 'struct <unnamed>' to 'local_1''
cpp_unnamed_copied(Vs, S0) :- member(var(_, _, I), Vs), nonvar(I), I \== none, I \= init(_), catch(( ccl_type_of(I, T0), T0 \== unknown, ccl_unref(T0, T), ccl_resolve_type(T, base(_, [S])) ), _, fail), S == S0, !.
cpp_unnamed_local(struct(anon, Ms), struct, Ms) :- is_list(Ms).
cpp_unnamed_local(union(anon, Ms), union, Ms) :- is_list(Ms).
cpp_unnamed_local_name(L, K, Ms0, Name, Ms) :- cpp_local_key(L, LK), '$cpp_localst'(LK-K-anon-Ms1, Name), Ms1 == Ms0, !, cpp_plain_members(Ms0, Ms).   % once per text, place and function
cpp_unnamed_local_name(L, K, Ms0, Name, Ms) :-
    ccl_gensym(local, G0), cpp_unit_tag(UT), ( UT == '' -> Name = G0 ; atomic_list_concat([G0, '_', UT], Name) ),
    cpp_local_key(L, LK), assertz('$cpp_localst'(LK-K-anon-Ms0, Name)), cpp_fsig_now(Encl), cpp_local_note(anon, Name, Encl), cpp_plain_members(Ms0, Ms).
cpp_names_local(X) :- ck_sub_term(Y, X), nonvar(Y), Y = id(N), atom(N), cpp_local(N), !.
cpp_enum_defined(S0, S1, L, Es0, Es) :- ( S0 = declare(L, base(Q, [E0])), S1 = declare(L, base(Q, [E])) ; S0 = declaration(L, Sto, base(Q, [E0]), Vs), S1 = declaration(L, Sto, base(Q, [E]), Vs) ),
    compound(E0), ( E0 = enum(N, Es0), E = enum(N, Es) ; E0 = enum_class(N, Es0), E = enum_class(N, Es) ), is_list(Es0), !.
cpp_block_union(S, U, class(union, N, [], Ms)) :- nb_getval('$cpp_in_lib', no), ( S = declare(_, base(_, [U])) ; S = declaration(_, _, base(_, [U]), _) ; S = typedef(_, [var(_, base(_, [U]), _)|_]) ),
    compound(U), U = union(N, Ms), is_list(Ms), cpp_union_class_decl(Ms), !.   % ... and with a default member initializer (1.6.283): `union { int g = 3; float f; } u;' left u as its storage was, with no word
%% an enumeration of a block that hides: the program's, defined there, whose name is a type's already or one of whose enumerators' (an
%% unscoped one's) is declared already; one that this walk named is none
cpp_enum_hides(E0, F, N, Es) :- compound(E0), ( E0 = enum(N, Es), F = enum ; E0 = enum_class(N, Es), F = enum_class ), is_list(Es), atom(N), nb_getval('$cpp_in_lib', no), \+ '$cpp_localst'(_, N), \+ cpp_enum_own(N, Es),
    \+ ( member(enumerator(A0, _), Es), atom(A0), once(sub_atom(A0, _, _, _, '.local_')) ),
    (   N \== anon, cpp_enum_known_type(N) -> true
    ;   F == enum, member(enumerator(A, _), Es), atom(A), ( ccl_enum_value(A, _) -> true ; catch(ccl_declared(A, _), _, fail) ) ), !.
%% the enumeration in the tables, each enumerator's value its frame's constant too, which a static assertion and a bound read
%% ... AND A BLOCK'S ENUMERATION THAT HIDES NOTHING IS IN THE TABLES TOO (1.6.196): in a lambda's body, whose frame the reader's tables left, `M r = R;' over
%% `enum M : short { R = 3 };' beside an outer object M was `unknown type name 'M''; noted once a place and function, so that a second walk of
%% the body takes it for no enumeration that hides
%% ... WITH ITS OBJECTS TOO (1.6.214): after `[] { enum { a = 40 } e = a; ... }' another lambda's `{ enum K { a = 7 }; return a + 0; }' was 40, with no word, neither enumeration known to the other
cpp_enum_note_own(S) :- ( S = declare(_, base(_, [E])) -> true ; S = declaration(_, _, base(_, [E]), _) ), compound(E), ( E = enum(N, Es) ; E = enum_class(N, Es) ), atom(N), is_list(Es), nb_getval('$cpp_in_lib', no), \+ '$cpp_localst'(_, N), \+ cpp_enum_own(N, Es), !,
    cpp_local_key(0, K), assertz('$cpp_enum_own'(N, K-Es)), cpp_enum_local_note(E).
cpp_enum_note_own(_).
cpp_enum_own(N, Es) :- catch('$cpp_enum_own'(N, K-Es1), _, fail), Es1 == Es, cpp_local_key(0, K1), K1 == K, !.
cpp_enum_local_note(E) :- ccl_note_spec(E), ( E = enum(_, Es) -> forall(( member(enumerator(A, _), Es), ccl_enum_value(A, V) ), ccl_declare('$cv'(A), V)) ; true ).
cpp_enum_known_type(N) :- ccl_tab_member('$ccl_tags', N, _), !.
cpp_enum_known_type(N) :- ccl_tab_member('$ccl_typedefs', N, _), !.
cpp_enum_known_type(N) :- cpp_class(N, _), !.
%% its name, once per text, place and function, as a local struct's (cpp_plain_local_name/6), its enumerators' and the map of them
cpp_enum_local_name(L, N, Es0, Name, Es, Map) :- cpp_local_key(L, LK),
    (   '$cpp_localst'(LK-enum-N-Es1, Name0), Es1 == Es0 -> Name = Name0
    ;   ccl_gensym(local, G0), cpp_unit_tag(UT), ( UT == '' -> G = G0 ; atomic_list_concat([G0, '_', UT], G) ), ( N == anon -> Name = G ; atomic_list_concat([N, '.', G], Name) ),
        assertz('$cpp_localst'(LK-enum-N-Es0, Name)), cpp_fsig_now(Encl), ( N == anon -> true ; cpp_local_note(named(N), Name, Encl) ) ),
    ( N == anon -> M0 = [] ; M0 = [tag(N)-Name, call(N)-Name] ),
    cpp_enum_local_es(Es0, Name, M0, 0, [], Es, Map).
%% ... A SCOPED ONE'S ENUMERATORS ARE NO NAMES OF THE BLOCK (1.6.194; [dcl.enum]/11): they keep their names and none is in the map, `int t = 9;
%% enum class E { t = 5 }; return t;' was 5, the block's t taken for E's
cpp_enum_local_scoped(enum, _, _, Es, Map, Es, Map) :- !.
cpp_enum_local_scoped(_, N, Name, Es1, Map1, Es, [tag(N)-Name, call(N)-Name]) :- findall(A1-id(A), ( member(A-A1, Map1), atom(A) ), Back), cpp_enum_back(Es1, Back, Es).
cpp_enum_back([], _, []).
cpp_enum_back([enumerator(A1, V)|Es1], Back, [enumerator(A, V1)|Es]) :- memberchk(A1-id(A), Back), !, cpp_replace_ids(V, Back, V1), cpp_enum_back(Es1, Back, Es).
cpp_enum_back([E|Es1], Back, [E|Es]) :- cpp_enum_back(Es1, Back, Es).
%% ... and the names as a namespace's own function has them, keyed already (cpp_ns_resolve/2): `E' after the block's enumeration is `n.E' there
cpp_hid_keyed(M0, M) :- findall(X-V, ( member(X0-V, M0), ( X0 = tag(N) -> true ; X0 = call(N) -> true ; N = X0 ), atom_concat('.', N, DN), catch('$cpp_ns_own'(K), _, fail), atom(K), sub_atom(K, _, _, 0, DN), ( X0 = tag(_) -> X = tag(K) ; X0 = call(_) -> X = call(K) ; X = K ) ), M1), append(M0, M1, M).
cpp_enum_local_es([], _, M, _, _, [], M).
cpp_enum_local_es([enumerator(A, V0)|Es0], Name, M0, Next, Sf, [enumerator(A1, V)|Es], M) :- !, cpp_enum_local_value(V0, M0, Next, Sf, V, K),
    cpp_enum_local_part(Name, P), atom_concat(A, P, A1), ( integer(K) -> Next1 is K + 1, Sf1 = [A1-K|Sf] ; Next1 = none, Sf1 = Sf ), cpp_enum_local_es(Es0, Name, [A-A1|M0], Next1, Sf1, Es, M).
cpp_enum_local_es([enum_base(T0)|Es0], Name, M0, Next, Sf, [enum_base(T)|Es], M) :- !, ( catch(cpp_type(T0, T1), _, fail) -> T = T1 ; T = T0 ), cpp_enum_local_es(Es0, Name, M0, Next, Sf, Es, M).
cpp_enum_local_es([E|Es0], Name, M0, Next, Sf, [E|Es], M) :- cpp_enum_local_es(Es0, Name, M0, Next, Sf, Es, M).
%% an enumerator's value where it folds, over the enumerators before it and the block's constants: `enum { B = K, E = B * 2 };'
cpp_enum_local_value(none, _, Next, _, none, Next) :- !.
cpp_enum_local_value(V0, M, _, Sf, V, K) :- cpp_hid(V0, M, V1), ccl_enum_ids_in(V1, Sf, V2),
    ( catch(( cpp_unevaluated(cpp_expr(none, V2, V3)), cpp_const_value(V3, K0) ), _, fail), integer(K0), abs(K0) < 1152921504606846976 -> K = K0, V = int(K0) ; K = none, V = V2 ).
cpp_enum_local_part(Name, P) :- atomic_list_concat(Ps, '.', Name), last(Ps, X), atom_concat('.', X, P).
%% THE NAMES OF A MAP PUT IN PLACE IN THEIR SCOPE: in the statements of a list up to one that declares a name of the map, which hides it
%% from there on -- an object, a parameter, a type, an enumerator, a structured binding --; a nested block, a `for', a lambda and a class's body
%% are scopes of their own. The map holds tag(E)-Name and A-Name; `E::A' is the enumerator's own name where the map has it
cpp_hid_list([], _, []).
cpp_hid_list([S|Ss], [], [S|Ss]) :- !.
cpp_hid_list([S0|Ss0], M, [S|Ss]) :- cpp_hid_declares(S0, Ds), cpp_hid_minus(M, Ds, M1), cpp_hid_stmt(S0, M, M1, S), cpp_hid_list(Ss0, M1, Ss).
cpp_hid_stmt(declare(L, B0), M, M1, declare(L, B)) :- !, ( B0 = base(_, [E]), compound(E), ( E = enum(_, _) ; E = enum_class(_, _) ) -> cpp_hid(B0, M, B) ; cpp_hid(B0, M1, B) ).
cpp_hid_stmt(declaration(L, Sto, B0, Vs0), M, _, declaration(L, Sto, B, Vs)) :- !, cpp_hid(B0, M, B), cpp_hid_spec_names(B0, Ds), cpp_hid_minus(M, Ds, M1), cpp_hid_vars(Vs0, M1, Vs).   % `enum { A } x = A;': the A that it declares
cpp_hid_stmt(bindings(L, R, Ns, E0), M, _, bindings(L, R, Ns, E)) :- !, cpp_hid(E0, M, E).
cpp_hid_stmt(S0, M, _, S) :- cpp_hid(S0, M, S).
cpp_hid_vars([], _, []).
cpp_hid_vars([var(N, T0, I0)|Vs0], M, [var(N, T, I)|Vs]) :- !, cpp_hid(T0, M, T), cpp_hid_minus(M, [N], M1), cpp_hid(I0, M1, I), cpp_hid_vars(Vs0, M1, Vs).
cpp_hid_vars([V0|Vs0], M, [V|Vs]) :- cpp_hid(V0, M, V), cpp_hid_vars(Vs0, M, Vs).
cpp_hid_minus([], _, []).
%% a type that is declared is `tag(N)' beside N in the list: AN OBJECT HIDES NO TYPE OF ITS NAME BEFORE `::' AND AFTER `enum' ([basic.lookup.qual]/1,
%% [basic.lookup.elab]; 1.6.196), `enum class s { t = 5 }; { int s = 4; s::t; }' was `use of undeclared identifier 's''
cpp_hid_minus([K-V|M], Ds, M1) :- ( ( ( memberchk(K, Ds) ; K = call(E0), memberchk(E0, Ds) ; ( K = utag(E0) ; atom(K), K = E0 ), ( memberchk(E0, Ds) ; memberchk(tag(E0), Ds) ) ) -> true ; ( K = tag(E) -> member(tag(D), Ds) ; atom(K), E = K, member(D, Ds), atom(D) ), atom_concat('.', D, DD), sub_atom(E, _, _, 0, DD) ) -> M1 = M2 ; M1 = [K-V|M2] ), cpp_hid_minus(M, Ds, M2).
%% the names that a statement declares in the scope that it stands in
cpp_hid_declares(declaration(_, _, B, Vs), Ds) :- !, cpp_hid_var_names(Vs, D1), cpp_hid_spec_names(B, D2), append(D1, D2, Ds).
cpp_hid_declares(typedef(_, Vs), Ds) :- !, cpp_hid_var_names(Vs, Ns), findall(D, ( member(N, Ns), ( D = N ; D = tag(N) ) ), Ds).
cpp_hid_declares(declare(_, B), Ds) :- !, cpp_hid_spec_names(B, Ds).
cpp_hid_declares(bindings(_, _, Ns, _), Ds) :- !, findall(N, ( member(X, Ns), ( atom(X) -> N = X ; X = pack(N), atom(N) ) ), Ds).
cpp_hid_declares(decl(B, Vs), Ds) :- !, cpp_hid_declares(declaration(0, none, B, Vs), Ds).
cpp_hid_declares('$splice'(Is), Ds) :- is_list(Is), !, findall(D, ( member(I, Is), cpp_hid_declares(I, Ds0), member(D, Ds0) ), Ds).
cpp_hid_declares(using(_, name(scoped(_, N))), [N, tag(N)]) :- atom(N), !.   % a using-declaration's name (1.6.214; [namespace.udecl]/1)
cpp_hid_declares(_, []).
cpp_hid_var_names(Vs, Ns) :- ( is_list(Vs) -> findall(N, ( member(var(N, _, _), Vs), atom(N) ), Ns) ; Ns = [] ).
cpp_hid_spec_names(base(_, [S]), Ds) :- compound(S), ( S = class(_, N, _, Ms) -> true ; S =.. [K, N, Ms], memberchk(K, [struct, union, enum, enum_class]) ), is_list(Ms), !,
    ( S = enum(_, _) -> findall(A, member(enumerator(A, _), Ms), As) ; As = [] ), ( N == anon -> Ds = As ; Ds = [N, tag(N)|As] ).
cpp_hid_spec_names(_, []).
%% a type's name in the map: tag(N) stands where a type stands and an object of the name leaves it; utag(N), what a using brings, goes with any
%% declaration of the name (1.6.214)
cpp_hid_tag(N, M, K) :- ( memberchk(tag(N)-K, M) -> true ; memberchk(utag(N)-K, M) ).
cpp_hid(T, [], T) :- !.
cpp_hid(T, _, T) :- \+ compound(T), !.
cpp_hid(id(N), M, E) :- atom(N), memberchk(N-K, M), !, ( atom(K) -> E = id(K) ; E = K ).   % a name by its path too (1.6.214, cpp_nd_units/3)
cpp_hid(typedef(N), M, typedef(K)) :- atom(N), cpp_hid_tag(N, M, K), !.
cpp_hid(tmpl(N, As), M, tmpl(K, Bs)) :- atom(N), is_list(As), memberchk(utag(N)-K, M), !, cpp_hid_args(As, M, Bs).   % a template that a using brings (1.6.214)
cpp_hid(enum(N, none), M, enum(K, none)) :- atom(N), cpp_hid_tag(N, M, K), !.
cpp_hid(enum_class(N, none), M, enum_class(K, none)) :- atom(N), cpp_hid_tag(N, M, K), !.
cpp_hid(S, M, S1) :- functor(S, F, 2), memberchk(F, [struct, union, class]), arg(2, S, none), arg(1, S, N), atom(N), cpp_hid_tag(N, M, K), !, S1 =.. [F, K, none].   % a class's (1.6.214)
cpp_hid(base(Acc, N), M, base(Acc, K)) :- cpp_base_access(Acc), atom(N), cpp_hid_tag(N, M, K), !.   % ... in a base clause
cpp_hid(scoped([S|P0], X0), M, scoped(P, X)) :- atom(S), memberchk('$nsp'(S)-P1, M), !, append(P1, P0, P2), cpp_hid_segs(P2, M, P), cpp_hid_seg(X0, M, X).   % a namespace that a using-directive brings (cpp_dir_spaces/3)
cpp_hid(scoped([E], A), M, X) :- atom(E), cpp_hid_tag(E, M, K), !, ( atom(A), memberchk(A-A1, M) -> X = id(A1) ; X = scoped([K], A) ).
cpp_hid(scoped(P0, X0), M, scoped(P, X)) :- is_list(P0), !, ( P0 = [E|P1], atom(E), cpp_hid_tag(E, M, K) -> P2 = [K|P1] ; P0 = [tmpl(E, As)|P1], atom(E), memberchk(utag(E)-K, M) -> P2 = [tmpl(K, As)|P1] ; P2 = P0 ), cpp_hid_segs(P2, M, P), cpp_hid_seg(X0, M, X).   % a longer path's first class, and the arguments in a path (1.6.214)
cpp_hid(scoped(P, X), _, scoped(P, X)) :- !.
cpp_hid(block(Is0), M, block(Is)) :- is_list(Is0), !, cpp_hid_list(Is0, M, Is).
cpp_hid(for(L, I0, C0, S0, B0), M, for(L, I, C, S, B)) :- !, cpp_hid_declares(I0, Ds), cpp_hid_minus(M, Ds, M1), ( I0 = decl(BT0, Vs0) -> cpp_hid(BT0, M, BT), cpp_hid_vars(Vs0, M, Vs), I = decl(BT, Vs) ; cpp_hid_stmt(I0, M, M1, I) ),
    cpp_hid(C0, M1, C), cpp_hid(S0, M1, S), cpp_hid(B0, M1, B).
cpp_hid(call(id(E), As0), M, call(id(N), As)) :- atom(E), memberchk(call(E)-N, M), !, cpp_hid_args(As0, M, As).   % the enumeration's functional cast, `E(x)' (1.6.196; [expr.type.conv]/1), where no object of the name hides it
cpp_hid(for_each(L, D0, R0, B0), M, for_each(L, D, R, B)) :- !, cpp_hid(R0, M, R),
    ( D0 = var(N, T0, I) -> cpp_hid(T0, M, T), D = var(N, T, I), Ds = [N] ; D0 = bindings(_, Ns) -> D = D0, Ds = Ns ; cpp_hid(D0, M, D), Ds = [] ), cpp_hid_minus(M, Ds, M1), cpp_hid(B0, M1, B).
cpp_hid(lambda(Cs0, Ps0, R0, B0), M, lambda(Cs, Ps, R, B)) :- !, cpp_hid_param_names(Ps0, D1), findall(N, ( member(C, Cs0), compound(C), C =.. [cap, K, N, _], memberchk(K, [init, init_ref]) ), D2), append(D1, D2, Ds), cpp_hid_minus(M, Ds, M1),
    cpp_hid(Cs0, M, Cs), cpp_hid(Ps0, M, Ps), cpp_hid(R0, M1, R), cpp_hid(B0, M1, B).
cpp_hid(class(K, N, Bs0, Ms0), M, class(K, N, Bs, Ms)) :- is_list(Ms0), !, cpp_hid_member_names(Ms0, Ds), cpp_hid_minus(M, [N, tag(N)|Ds], M1), cpp_hid(Bs0, M, Bs), cpp_hid(Ms0, M1, Ms).
cpp_hid(method(L, Q, R0, N, Ps0, V, B0), M, method(L, Q, R, N, Ps, V, B)) :- !, cpp_hid_param_names(Ps0, Ds), cpp_hid_minus(M, Ds, M1), cpp_hid(R0, M, R), cpp_hid(Ps0, M, Ps), cpp_hid(B0, M1, B).
cpp_hid(function(L, S, R0, N, Ps0, V, B0), M, function(L, S, R, N, Ps, V, B)) :- !, cpp_hid_param_names(Ps0, Ds), cpp_hid_minus(M, Ds, M1), cpp_hid(R0, M, R), cpp_hid(Ps0, M, Ps), cpp_hid(B0, M1, B).
cpp_hid(enum(N, Es0), M, enum(N, Es)) :- is_list(Es0), !, cpp_hid_enumerators(Es0, M, Es).
cpp_hid(enum_class(N, Es0), M, enum_class(N, Es)) :- is_list(Es0), !, cpp_hid_enumerators(Es0, M, Es).
cpp_hid(T, M, T1) :- cpp_hid_inner(T, Ds), !, cpp_hid_minus(M, Ds, M1), T =.. [F|As], cpp_hid_args(As, M1, Bs), T1 =.. [F|Bs].
cpp_hid(T, M, T1) :- T =.. [F|As], cpp_hid_args(As, M, Bs), T1 =.. [F|Bs].
cpp_hid_segs([], _, []).
cpp_hid_segs([S|Ss], M, [T|Ts]) :- cpp_hid_seg(S, M, T), cpp_hid_segs(Ss, M, Ts).
cpp_hid_seg(tmpl(N, As), M, tmpl(N, Bs)) :- is_list(As), !, cpp_hid_args(As, M, Bs).
cpp_hid_seg(S, _, S).
%% an `if', a `while' or a `switch' with a declaration in its head, and a handler, whose names stand in what follows
cpp_hid_inner(T, Ds) :- functor(T, F, _), memberchk(F, [if, while, switch, if_constexpr, catch, handler, ctor, dtor, ctor_def, dtor_def, requires_expr]), T =.. [_|As], findall(D, ( member(A, As), cpp_hid_head_name(A, D) ), Ds), Ds \== [].
cpp_hid_head_name(A, D) :- compound(A), ( cpp_hid_declares(A, Ds), member(D, Ds) ; is_list(A), ( cpp_hid_param_names(A, Ds), member(D, Ds) ; cpp_hid_var_names(A, Ds), member(D, Ds) ) ; A = var(D, _, _), atom(D) ; A = param(_, D), atom(D) ; functor(A, F, _), memberchk(F, [cond_decl, init_stmt, declaration]), A =.. [_|Bs], member(B, Bs), cpp_hid_head_name(B, D) ).
cpp_hid_param_names(Ps, Ns) :- ( is_list(Ps) -> findall(N, ( member(P, Ps), ( P = param(_, N) ; P = param(_, N, _) ), atom(N) ), Ns) ; Ns = [] ).
cpp_hid_member_names(Ms, Ns) :- findall(N, ( member(X, Ms), ( X = member(_, N, _) ; X = method(_, _, _, N, _, _, _) ; X = nested(B), cpp_hid_spec_names(B, Ds), member(N, Ds) ), ( atom(N) -> true ; N = tag(_) ) ), Ns).
cpp_hid_enumerators([], _, []).
cpp_hid_enumerators([enumerator(A, V0)|Es0], M, [enumerator(A, V)|Es]) :- !, cpp_hid(V0, M, V), cpp_hid_minus(M, [A], M1), cpp_hid_enumerators(Es0, M1, Es).
cpp_hid_enumerators([E0|Es0], M, [E|Es]) :- cpp_hid(E0, M, E), cpp_hid_enumerators(Es0, M, Es).
cpp_hid_args([], _, []).
cpp_hid_args([A|As], M, [B|Bs]) :- cpp_hid(A, M, B), cpp_hid_args(As, M, Bs).
cpp_subst_term(Old, New, X, Y) :- ( X == Old -> Y = New ; compound(X) -> X =.. [F|As], cpp_subst_term_l(As, Old, New, Bs), Y =.. [F|Bs] ; Y = X ).
cpp_subst_term_l([], _, _, []).
cpp_subst_term_l([A|As], Old, New, [B|Bs]) :- cpp_subst_term(Old, New, A, B), cpp_subst_term_l(As, Old, New, Bs).
%% A LOCAL CLASS'S NAME THAT ITS SCOPE GIVES AGAIN (1.6.214; [basic.scope.hiding], [basic.lookup.qual]/1): an object, a parameter, a binding, an alias or
%% an enumeration of the name in the statements after the class, `struct point { int x; }; point point = { 3 };' and `{ using T = B; T::f(); }', hides it
%% from there on, and the names are put in place by the walk of the scopes (cpp_hid_list/3); the plain renaming below gave the object the class's own
%% name, `undeclared('point.local_1_...')', and the alias's name the outer block's class, with no word. So it is in a namespace that has the name itself
cpp_class_scoped(Ss, N, Name, Ss1) :- nb_getval('$cpp_in_lib', no), M0 = [tag(N)-Name, call(N)-Name], cpp_hid_keyed(M0, M), ( M \== M0 -> true ; cpp_names_again(Ss, N) ), !, cpp_hid_list(Ss, M, Ss1).
cpp_class_scoped(Ss, N, Name, Ss1) :- cpp_tag_scoped_list(Ss, N, ['$deep'-yes, N-Name], Ss1).
cpp_names_again(T, N) :- compound(T), ( cpp_names_again_(T, N) -> true ; T =.. [_|As], member(A, As), cpp_names_again(A, N) ), !.
cpp_names_again_(var(N, _, _), N).
cpp_names_again_(param(_, N), N).
cpp_names_again_(param(_, N, _), N).
cpp_names_again_(member(T, N, _), N) :- compound(T), memberchk(T, [base(_, _), ptr(_, _), ref(_, _), rref(_, _), arr(_, _), fn(_, _, _)]).
cpp_names_again_(method(_, _, _, N, _, _, _), N).
cpp_names_again_(bindings(_, _, Ns, _), N) :- ( memberchk(N, Ns) -> true ; memberchk(pack(N), Ns) ).
cpp_names_again_(cap(_, N, _), N).
cpp_names_again_(enum(N, Es), N) :- is_list(Es).
cpp_names_again_(enum_class(N, Es), N) :- is_list(Es).
%% A LOCAL TAG'S NAME IS RENAMED IN ITS SCOPE (0.201; [basic.scope.block]): the statements after its definition, but from a
%% nested block's own definition of the name on, which names its own type there (its own clause renames it when the walk
%% gets there): `{ struct S { short x, y; } t; struct S *p = &t; ... p->y }' inside a block of another `struct S' read the
%% outer S, `no_member(y, ...)'. A statement that holds no such definition is renamed whole (cpp_rename_names/3).
cpp_tag_scoped_list([], _, _, []).
cpp_tag_scoped_list([S0|Ss0], N, Map, Ss) :- ( cpp_tag_redef(S0, N) -> Ss = [S0|Ss0] ; cpp_tag_scoped(S0, N, Map, S), Ss = [S|Ss1], cpp_tag_scoped_list(Ss0, N, Map, Ss1) ).
cpp_tag_scoped(S0, N, Map, S) :- \+ cpp_tag_redef_in(S0, N), !, cpp_rename_names(S0, Map, S).
cpp_tag_scoped(block(Is0), N, Map, block(Is)) :- is_list(Is0), !, cpp_tag_scoped_list(Is0, N, Map, Is).
cpp_tag_scoped(S0, N, Map, S) :- S0 =.. [F|As0], cpp_tag_scoped_args(As0, N, Map, As), S =.. [F|As].
cpp_tag_scoped_args([], _, _, []).
cpp_tag_scoped_args([A0|As0], N, Map, [A|As]) :- cpp_tag_scoped(A0, N, Map, A), cpp_tag_scoped_args(As0, N, Map, As).
cpp_tag_redef_in(T, N) :- compound(T), ( cpp_tag_redef(T, N) -> true ; T =.. [_|As], member(A, As), cpp_tag_redef_in(A, N) ), !.
cpp_tag_redef(declare(_, base(_, [S])), N) :- cpp_tag_def_spec(S, N).
cpp_tag_redef(declaration(_, _, base(_, [S]), _), N) :- cpp_tag_def_spec(S, N).
cpp_tag_def_spec(S, N) :- compound(S), ( S = class(_, N1, _, Ms) -> true ; S =.. [K, N1, Ms], memberchk(K, [struct, union]) ), N1 == N, is_list(Ms).
%% a declaration: a local of a class type with a constructor is declared, then
%% constructed (from its arguments, or copied from a value of the class),
%% then -- when the class has a destructor -- deferred; several declarators
%% go one by one
cpp_decl_stmt(Ctx, L, Sto, B0, Vs, S) :-
    cpp_vexing_names(L, Sto, Vs), cpp_src_note_vars(Ctx, Vs),   % what each writes as its type, for the words (1.6.214)
    cpp_explicit_vars(Ctx, L, Sto, Vs), cpp_static_keyed(Sto, B0, Vs, B),   % a static local's key in its declaration and its frame (1.6.196)
    cpp_inc_bounds(L, Vs), cpp_bef_vars(L, Sto, Vs), cpp_abstract_decl_check(L, Sto, Vs), cpp_register_check(L, Sto, Vs), ( cpp_vexing(L, Sto, Vs) -> true ; true ),   % an object of an abstract class (1.6.76), `register' (1.6.77)
    cpp_decl_pieces(Ctx, L, Sto, B, Vs, Pieces00), cpp_autos_same(L, Vs), cpp_elided_pieces(Pieces00, L, Pieces0),
    ( Sto == nrvo, Vs = [var(N, _, _)] -> cpp_nrvo_pieces(L, N, Pieces0, Pieces) ; Pieces = Pieces0 ),   % the named return value (0.199, cpp_nrvo/3)
    ( Sto == static, ccl_locals([_|_]) -> forall(( member(var(N, _, _), Vs), atom(N) ), ccl_declare('$sl'(N), static)) ; true ),   % a static local marked in its frame (0.197): no implicitly movable entity
    ( Pieces = [One] -> S = One ; S = '$splice'(Pieces) ).
%% A LOCAL INITIALIZED BY A PRVALUE OF ITS CLASS IS THE OBJECT THAT THE PRVALUE MAKES (1.6.214; [dcl.init.general]/16.6.1): `Sh w = Sh(&b);' over a class with a
%% pointer, a copy constructor and a destructor was the safe part's `no owner behind: 'w'', a valid program refused, where `Sh w(&b);' built: the constructor's
%% call is a statement over the local itself, as the direct form's is
cpp_elided_pieces(Ps, _, Ps) :- \+ nb_getval('$cpp_in_lib', no), !.
cpp_elided_pieces([], _, []).
cpp_elided_pieces([P|Ps0], L, Out) :- ( cpp_elided_piece(P, L, Ps1) -> append(Ps1, Ps, Out) ; Out = [P|Ps] ), cpp_elided_pieces(Ps0, L, Ps).
cpp_elided_piece(declaration(L0, Sto, B, [var(N, T, E)]), L, [declaration(L0, Sto, B, [var(N, T, none)])|Is]) :- memberchk(Sto, [none, nrvo]), atom(N), \+ ( B = base(Q, _), is_list(Q), memberchk(constexpr, Q) ), \+ T = ref(_, _), \+ T = rref(_, _), cpp_rec_tag(T, C), ( cpp_elided_made(E, C, N, Xs) -> findall(expr(L, X), member(X, Xs), Is) ; cpp_elided_block(E, C, N, Is) ).   % a temporary of its own class (1.6.219): `Agg x = A(1);' over another class's was made in x's bytes, with no word
%% ... with the cleanups of what is made before one that throws, as statements (1.6.214): `A &&x = A{nullptr, K{1}, K{2}};'
cpp_elided_block(stmt_expr(block([declaration(_, none, _, [var(Tmp, TT, none)])|Is0])), C, N, Is) :- cpp_rec_tag(TT, C1), C1 == C, atom(Tmp), atom_concat('$tmp', _, Tmp), append(Is1, [expr(_, id(Tmp1))], Is0), Tmp1 == Tmp, Is1 = [_|_],
    \+ ( member(I, Is1), \+ ( I = expr(_, _) ; I = block(_) ; I = eh_cleanup(_, _) ) ), cpp_subst_term(id(Tmp), id(N), Is1, Is).
cpp_elided_made(stmt_expr(block([declaration(_, none, _, [var(Tmp, TT, none)])|Is0])), C, N, Xs) :- cpp_rec_tag(TT, C1), C1 == C, atom(Tmp), atom_concat('$tmp', _, Tmp), append(Is1, [expr(_, id(Tmp1))], Is0), Tmp1 == Tmp, Is1 = [_|_], cpp_made_flat(Is1, Is),   % (a member's construction in a block of its own too: `A x{A{{3}}};' over a pointer, 1.6.214)
    findall(X, ( member(expr(_, X0), Is), cpp_subst_term(id(Tmp), id(N), X0, X) ), Xs).
cpp_elided_made(cond(C, A0, B0), T, N, [cond(C, A, B)]) :- cpp_elided_made(A0, T, N, [A1]), cpp_elided_made(B0, T, N, [B1]), cpp_made_arm(A1, A), cpp_made_arm(B1, B).   % ... by the arm that is taken
cpp_made_arm(assign(Op, P, E), cast(base([], [void]), assign(Op, P, E))) :- !.   % (an aggregate's one member stored, beside a constructor's call, 1.6.214: `A x = c ? A{'a'} : A{};' was `right operand to ? is void')
cpp_made_arm(X, X).
cpp_made_flat([], []).
cpp_made_flat([expr(L, X)|Is], [expr(L, X)|Js]) :- !, cpp_made_flat(Is, Js).
cpp_made_flat([block(Bs)|Is], Js) :- is_list(Bs), cpp_made_flat(Bs, Cs), append(Cs, Ks, Js), cpp_made_flat(Is, Ks).
%% A BLOCK'S DECLARATION OF A FUNCTION THAT MAY BE MEANT AS AN OBJECT (1.6.214; clang's warnAboutAmbiguousFunction): `A b(int());' is `parentheses
%% were disambiguated as a function declaration [-Wvexing-parse]' with the note of what declares a variable; `A a();' is cpp_vexing_warn/1's. None says it for a result of void or a reference, after `extern', where a word follows the parentheses and
%% where a parameter is one that no expression is. The parentheses are read off the file's tokens; it had no word
cpp_vexing(L, Sto, Vs) :- nb_current('$cpp_in_lib', no), \+ memberchk(Sto, [extern, typedef]), \+ ( nb_current('$cpp_making', Ms), Ms \== [] ), member(var(_, fn(_, _, _), none), Vs), !, nb_current('$ccl_src_file', F), catch(dr_file_tokens(F, Ts), _, fail), integer(L),
    forall(( member(var(N, fn(RT, _, _), none), Vs), atom(N) ), ( cpp_vexing_one(L, N, RT, Ts) -> true ; true )).
%% ... AND ONE WHOSE PARENTHESES HOLD NAMES ALONE THAT NOTHING DECLARES (clang's isCXXFunctionDeclarator takes each for a type): `std::string s(nme);' is `unknown type name 'nme'', with the
%% warning, and s an object of no word; it was `use of undeclared identifier 'nme''. Asked where the build goes on after an error alone: such a name is an error by every reading
cpp_vexing_names(L, Sto, Vs) :- cpp_rc_on, \+ memberchk(Sto, [extern, typedef]), member(var(N, _, ctor(As)), Vs), atom(N), As = [_|_], \+ ( member(A, As), \+ ( A = id(Q), atom(Q), \+ memberchk(var(Q, _, _), Vs), \+ cpp_rc_known(Q), \+ ( nb_getval('$cpp_poison', Ps), memberchk(Q, Ps) ) ) ),
    nb_current('$ccl_src_file', F), catch(dr_file_tokens(F, Ts), _, fail), integer(L), As = [id(Q1)|_], once(( append(_, [tok(id, N, L1), tok(p, O, L2)|Rs], Ts), integer(L1), L1 >= L )), O == '(', Rs = [tok(id, Q1, _)|_], !,
    findall(L3-unknown_type(Qn), ( member(id(Qn), As), memberchk(tok(id, Qn, L3), Rs) ), Fs), cpp_refuse(L, vexing(L2, Fs)).
cpp_vexing_names(_, _, _).
cpp_vexing_one(L, N, RT, Ts) :- \+ ( catch(ccl_resolve_type(RT, R), _, fail), ( R = base(_, [void]) ; R = ref(_, _) ; R = rref(_, _) ) ), once(( append(_, [tok(id, N, L1), tok(p, '(', L2)|Rs], Ts), integer(L1), L1 >= L )),
    length(Rs, K0), \+ ( nb_current('$cpp_warns', Ws), is_list(Ws), member(w(say(_, ' [-Wvexing-parse]', [_, of(K0)]), _, _), Ws) ),   % a lambda's body is walked twice; asked of the words themselves, which a walk that failed takes back
    Rs = [tok(K, W, L3)|Rs1], memberchk(K, [id, kw]), W \== decltype, cpp_vexing_type(Rs1), cpp_at_line(L2, cpp_warn(say('parentheses were disambiguated as a function declaration', ' [-Wvexing-parse]', [n(L3, 'add a pair of parentheses to declare a variable'), of(K0)]))).
cpp_vexing_type([tok(p, '(', _)|_]).
cpp_vexing_type([tok(p, '::', _), tok(id, _, _)|Ts]) :- cpp_vexing_type(Ts).
%% NRVO, THE NAMED RETURN VALUE ([class.copy.elision]/1.1; 0.199): a named local of the result's class, of automatic storage, that
%% every return in its scope returns -- none there returns another expression, and the name is declared once -- is the result
%% object itself, as clang builds it at every level of optimization: its storage the caller's (`nrvo' in its storage slot, which
%% the lowering binds to the hidden result pointer, ir_locals/2), its returns handing it over as it is (`return(L, nrvo(N))'),
%% and its destructor run only where its scope ends otherwise -- a jump, an exception -- (a flag `$nrvo.N' the return sets,
%% which its defer asks). It was moved into the result (the implicit move of 0.197), a move constructor where clang runs none:
%% `S make() { S s(3); s.v = 4; return s; }' printed `move 4' and a second destructor. A class with no copy or move constructor
%% written and no destructor is returned in registers, its copy no one's to see; a coroutine's body has no return
cpp_nrvo(Ret, block(Is), block(Os)) :- Ret \== none, b_setval('$cpp_nrvo_al', []), \+ cpp_term_mentions_functor(Is, co_return),
    catch(( cpp_class_of_type(Ret, C), cpp_ret_constructs(C) ), _, fail), !, cpp_nrvo_stmts(C, Is, Os).
cpp_nrvo(_, B, B).
cpp_nrvo_stmts(_, [], []) :- !.
cpp_nrvo_stmts(C, [declaration(L, Sto, B, [var(N, T, I)])|Is], [declaration(L, nrvo, B, [var(N, T, I)])|Os]) :- ( Sto == none ; Sto == auto ), atom(N),
    \+ ( T = base(Q, _), memberchk(volatile, Q) ), cpp_nrvo_candidate(N, Is), cpp_nrvo_type(T, T2), catch(( cpp_type(T2, T1), cpp_class_of_type(T1, C1), C1 == C ), _, fail), !,   % (a class's own type by its name, `In r; return r;' in its member, 1.6.219)
    cpp_nrvo_returns(N, Is, Is1), cpp_nrvo_stmts(C, Is1, Os).
%% (the returned local alone has its type asked, by the block's own aliases, which no scope declares yet, 1.6.214: `using P = std::pair<double, int>; std::vector<P> q;' beside a returned
%% vector made an instance over the bare P, `not lowered yet: item(function(...))')
cpp_nrvo_stmts(C, [S|Is], [S|Os]) :- S = typedef(_, Vs), is_list(Vs), !, ( nb_current('$cpp_nrvo_al', As0) -> true ; As0 = [] ), findall(N-T, ( member(var(N, T0, _), Vs), atom(N), cpp_subst(T0, As0, T) ), As1), append(As1, As0, As), b_setval('$cpp_nrvo_al', As), cpp_nrvo_stmts(C, Is, Os).
cpp_nrvo_stmts(C, [S|Is], [S1|Os]) :- cpp_nrvo_nested(C, S, S1), cpp_nrvo_stmts(C, Is, Os).
cpp_nrvo_type(T0, T) :- ( nb_current('$cpp_nrvo_al', As), As \== [] -> cpp_subst(T0, As, T) ; T = T0 ).
cpp_nrvo_nested(C, block(Is), block(Os)) :- !, cpp_nrvo_stmts(C, Is, Os).
cpp_nrvo_nested(_, S, S) :- ( \+ compound(S) ; cpp_nrvo_opaque(S) ; S = expr(_, _) ; S = return(_, _) ; S = declaration(_, _, _, _) ), !.
cpp_nrvo_nested(C, S, S1) :- S =.. [F|As], cpp_nrvo_nested_list(C, As, Bs), S1 =.. [F|Bs].
cpp_nrvo_nested_list(_, [], []).
cpp_nrvo_nested_list(C, [A|As], [B|Bs]) :- cpp_nrvo_nested(C, A, B), cpp_nrvo_nested_list(C, As, Bs).
%% every return of the statements after the declaration names it, at least one does, and no other declaration there names it
cpp_nrvo_candidate(N, Is) :- \+ cpp_nrvo_redeclared(N, Is), findall(E, cpp_nrvo_ret(Is, E), Es), Es \== [], \+ ( member(E, Es), \+ cpp_nrvo_named(E, N) ).
cpp_nrvo_named(id(N0), N) :- N0 == N.
cpp_nrvo_named(paren(id(N0)), N) :- N0 == N.
cpp_nrvo_ret(T, E) :- compound(T), ( T = return(_, E0) -> E = E0 ; \+ cpp_nrvo_opaque(T), T =.. [_|As], member(A, As), cpp_nrvo_ret(A, E) ).
cpp_nrvo_redeclared(N, T) :- compound(T), \+ cpp_nrvo_opaque(T), ( T = var(N0, _, _), N0 == N -> true ; T =.. [_|As], member(A, As), cpp_nrvo_redeclared(N, A) ), !.
cpp_nrvo_opaque(lambda(_, _, _, _)).   % a lambda's returns are its own, a local class's members' too
cpp_nrvo_opaque(declare(_, _)).
cpp_nrvo_returns(_, T, T) :- \+ compound(T), !.
cpp_nrvo_returns(N, return(L, E), return(L, nrvo(N))) :- cpp_nrvo_named(E, N), !.
cpp_nrvo_returns(_, T, T) :- cpp_nrvo_opaque(T), !.
cpp_nrvo_returns(N, T, T1) :- T =.. [F|As], cpp_nrvo_returns_list(N, As, Bs), T1 =.. [F|Bs].
cpp_nrvo_returns_list(_, [], []).
cpp_nrvo_returns_list(N, [A|As], [B|Bs]) :- cpp_nrvo_returns(N, A, B), cpp_nrvo_returns_list(N, As, Bs).
cpp_nrvo_flag(N, F) :- atom_concat('$nrvo.', N, F).
%% the flag declared before the object, its destructor run where the flag is clear
cpp_nrvo_pieces(L, N, Ps0, [declaration(L, none, base([], [int]), [var(F, base([], [int]), int(0))])|Ps]) :- cpp_nrvo_flag(N, F), ccl_declare(F, base([], [int])), cpp_nrvo_defers(N, F, Ps0, Ps).
cpp_nrvo_defers(_, _, [], []).
cpp_nrvo_defers(N, F, [defer(DL, Vs, block([expr(LE, call(id(D), [addr(id(N0))]))]))|Ps], [defer(DL, Vs, block([if(LE, not(id(F)), block([expr(LE, call(id(D), [addr(id(N0))]))]), none)]))|Qs]) :- N0 == N, !,
    cpp_nrvo_defers(N, F, Ps, Qs).
cpp_nrvo_defers(N, F, [P|Ps], [P|Qs]) :- cpp_nrvo_defers(N, F, Ps, Qs).
%% A NAME IMPLICITLY MOVABLE IN A RETURN ([class.copy.elision]/3, C++20's P1825; 0.197): a local or a parameter of automatic
%% storage of the function being walked -- the innermost open frame that holds it holds no `'$sl'(N)', a static local's mark
%% -- of object type or an rvalue reference, never a member, a global, a static or an lvalue reference: `return s;' of a
%% member was moved out of it, and a later call read an empty string
cpp_implicitly_movable(id(N)) :- atom(N), ccl_locals(Fs), member(F, Fs), memberchk(N-T, F), !, \+ memberchk('$sl'(N)-_, F), \+ ccl_resolve_type(T, ref(_, _)).
%% ... AND IN A THROW (1.6.214; [class.copy.elision]/3.2): a local, a parameter or an rvalue reference of the function whose scope the innermost try around the throw
%% does not end; `throw m;' of a class with a copy and a move constructor called the copy's, and one with a move alone was refused
cpp_throw_movable(E) :- cpp_implicitly_movable(E), E = id(N), ccl_locals(Fs), append(Is, [F|_], Fs), memberchk(N-_, F), !, \+ ( member(I, Is), memberchk('$sl'('$try')-_, I) ).
%% ... AN ARM THAT NAMES A LOCAL IS COPIED, NEVER MOVED (1.6.196; [class.copy.elision]/3: the operand alone that is an id-expression is movable): `M x(1), y(2);
%% return b ? x : y;' took M's move constructor
%% A RETURNED VALUE OF THE RESULT'S CLASS IS CONSTRUCTED through its copy or move constructor where its class has a destructor,
%% or a copy or a move constructor with a body of its own (0.197: such a class without a destructor was copied as its bytes,
%% and the constructor's effects were lost); a defaulted one is memberwise, which the bytes are where nothing is destroyed
cpp_ret_constructs(C) :- cpp_dtor_there(C), !.
cpp_ret_constructs(C) :- cpp_class(C, cls(_, _, Ms, _, _, _)), member(ctor(_, _, [P], I, _), Ms), I \= memberwise(_, _), ( cpp_special_param(P, C, ref) ; cpp_special_param(P, C, rref) ), !.
cpp_ret_constructs(C) :- cpp_plain_copied(C).
cpp_ret_constructs(C) :- cpp_deep_copied(C).   % ... or holds one whose copy is a function's (1.6.196)
%% A RETURNED CONDITIONAL WHOSE CONDITION MAKES A TEMPORARY (1.6.245; [class.temporary]/4, [stmt.return]/3): `return mk(6).ok() ? q : mk(1);' destroyed the
%% condition's object before the result was made, its arms two returns of an if; the result is one object, made in place, and the condition's end after it
cpp_cond_temps(Ctx, Ret, C) :- nb_getval('$cpp_in_lib', no), \+ Ret = ref(_, _), \+ Ret = rref(_, _), cpp_class_of_type(Ret, K), cpp_ret_constructs(K), ck_sub_term(X, C), nonvar(X), ( X = call(_, _) ; X = ccast(functional, _, _) ), !,
    ccl_global('$cpp_temps', R, none), cpp_rc_warns(Ws), nb_setval('$cpp_temps', []), ( catch(cpp_expr_or_cond('$cond'(Ctx), C, _), _, fail) -> nb_getval('$cpp_temps', Ts) ; Ts = [] ),
    nb_setval('$cpp_temps', R), nb_setval('$cpp_warns', Ws), Ts \== [].
cpp_decl_pieces(Ctx, L, Sto, B, [V|Vs], Ps) :- V = var(N, _, _), cpp_sub_in('$var'(N), O), !, ( cpp_decl_pieces(Ctx, L, Sto, B, [V], Ps1) -> b_setval('$cpp_xline', O) ; b_setval('$cpp_xline', O), fail ), cpp_decl_pieces(Ctx, L, Sto, B, Vs, Ps2), append(Ps1, Ps2, Ps).   % a name on a later line than the declaration's first (1.6.270, ccl_sub_note/3)
cpp_decl_pieces(Ctx, L, static, B, [var(N, T0, I)|Vs], Pieces) :- nb_getval('$cpp_in_lib', no), nonvar(I), nonvar(T0), cpp_prvalue_init(T0, I, ctor(As)), As = [_|_], !, cpp_decl_pieces(Ctx, L, static, B, [var(N, T0, ctor(As))|Vs], Pieces).   % ... a static local's (1.6.214, cpp_elided_pieces/3)
cpp_decl_pieces(_, _, _, _, [], []).
cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T, I)|Vs], Ps) :- nb_getval('$cpp_in_lib', no), Sto \== static, ( T = ref(_, _) ; T = rref(_, _) ), nonvar(I), I \== none, cpp_ref_made(T, I, I1), !, cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T, I1)|Vs], Ps).   % `const bool &r = p;' and `int *const &r = arr;' (1.6.214, cpp_ref_made/3)
cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T, I)|Vs], Pieces) :- cpp_own_lists(T, I, I1), !, cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T, I1)|Vs], Pieces).
cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T, I)|Vs], Pieces) :- cpp_own_braces(T, I, E), !, ( cpp_class_of_type(T, C), cpp_has_ctors(C) -> I1 = ctor([E]) ; I1 = E ), cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T, I1)|Vs], Pieces).
%% A PATH IN A DECLARATOR'S OWN INITIALIZER NAMES THE NAMESPACE'S OBJECT, NEVER THE NAME DECLARED (1.6.196; [basic.scope.pdecl]/1,
%% [basic.lookup.qual]/1): `int &w = ::w;' over a using-directive's or an inline namespace's w was bound to its own slot, with no word,
%% and the program crashed; `int *v = &v::v;' was `plain pointer not consumed'. The path is walked with the name declared, as
%% one beside a local of the name is (cpp_hidden_global/3)
%% ... AND A CALL BY A PATH CHOOSES AMONG A TEMPLATE'S INSTANCES AND AMONG OVERLOADS BEFORE THE NAME IS DECLARED (1.6.211): `int area = geo::area(2);' over
%% two overloads and `int twice = n::twice(4);' over a function template were `not lowered yet: call(global_fn(area))' since 1.6.196, the name taken for one
%% function. The initializer is walked here, once, as `auto's is; one that is refused here takes the road below, as before
cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T, I)|Vs], Pieces) :- atom(N), compound(I), nb_current('$cpp_in_lib', no), cpp_self_path(I, N), \+ ( cpp_type(T, TF), cpp_fn_target(TF, _), cpp_set_vars([var(N, T, I)], _) ),   % (a function template's instance by the pointer's type, below; 1.6.214)
    ( cpp_self_calls(I, Ctx, N), catch(cpp_self_walk(I, Ctx, N, I1), error(not_lowered(_), _), fail) -> true ; cpp_self_declared(I, Ctx, N, T, I1) -> true ; cpp_self_init(I, Ctx, N, I1), I1 \== I ), !, cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T, I1)|Vs], Pieces).
cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T, init([item([], V)]))|Vs], Pieces) :- nb_current('$cpp_in_lib', no), cpp_hidden_copy(T, V), !, cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T, V)|Vs], Pieces).   % `P c{p}' of a class that is no aggregate for a private member alone (1.6.196)
cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T0, ctor([X]))|Vs], Pieces) :- nb_getval('$cpp_in_lib', no), atom(N), nonvar(X), X \= init(_), catch(cpp_type(T0, T), _, fail), cpp_class_of_type(T, C), \+ ( cpp_class(C, cls(_, _, MsC, _, _, _)), memberchk(ctor(_, _, _, _, _), MsC) ), \+ catch('$cpp_mt'(C, ctor, _, _), _, fail), cpp_quiet_type(Ctx, X, _, TX), TX \== unknown, ccl_unref(TX, TX1), cpp_class_of_type(TX1, D), D \== C, \+ cpp_lib_class(D), cpp_converts_out(D), \+ cpp_derives(D, C),   % `P t(r);' of an aggregate (1.6.296, cpp_via_derived/3)
    catch(cpp_unevaluated(( cpp_expr(Ctx, X, X0), cpp_via_derived(T, X0, _) )), _, fail), !, cpp_expr(Ctx, X, X1), cpp_via_derived(T, X1, X2), cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T0, '$cpp_walked'(X2))|Vs], Pieces).
cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T, I)|Vs], Pieces) :- atom(N), Sto \== typedef, cpp_direct_conv(Ctx, T, I, X), !, cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T, ccast(static, T, X))|Vs], Pieces).   % `bool b(v);' over an explicit `operator bool()' (1.6.214; [dcl.init.general]/16.7)
cpp_decl_pieces(Ctx, L, _, _, [var(N, T, I)|_], _) :- atom(N), nonvar(T), T = rref(_, _), nonvar(I), I \== none, nb_getval('$cpp_in_lib', no), \+ \+ catch('$cpp_mem_del'(_, '$ctor', _, _, _), _, fail), cpp_ref_del_conv(Ctx, T, I, W), !, cpp_refuse(L, W).   % `N &&x = 1.5;' (1.6.300)
cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T, I)|Vs], Pieces) :- nonvar(T), ( T = ref(_, _) ; T = rref(_, _) ), cpp_ref_made(Ctx, T, I, I1), !, cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T, I1)|Vs], Pieces).   % `const K &k = x;' over a `K(int)' (1.6.214)
cpp_decl_pieces(Ctx, L, _, _, [var(N, T, I)|_], _) :- atom(N), nonvar(T), T = ref(_, _), cpp_ref_unmade(Ctx, T, I, W), !, ( cpp_ref_del_conv(Ctx, T, I, W1) -> cpp_refuse(L, W1) ; cpp_refuse(L, fault(W)) ).
%% ... AND THE NAME ITSELF IN ITS OWN INITIALIZER IS THE OBJECT DECLARED ([basic.scope.pdecl]/1; 1.6.214): `int *p = id(p);' and `long y = sz(y);' over a function template,
%% `S t(isp(&t));' and a lambda that names it were `use of undeclared identifier 'y'', and beside an outer object of the name the outer one's type chose, with no word
cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T0, I)|Vs], Pieces) :- atom(N), nonvar(T0), compound(I), nb_current('$cpp_in_lib', no), once(( ck_sub_term(X, I), X == id(N) )), \+ cpp_has_auto(T0), \+ ( ccl_locals([Fr|_]), memberchk(N-_, Fr) ),
    catch(cpp_type(T0, T), _, fail), ccl_declare(N, T), !, cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T0, I)|Vs], Pieces).
cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T, I)|Vs], Pieces) :- nonvar(T), ( T = ref(_, _) ; T = rref(_, _) ), ( cpp_ref_place(Ctx, I, I1) ; cpp_ref_braced(T, I, I1) ), !, cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T, I1)|Vs], Pieces).   % `int &w = n::v;' (1.6.194): the object by its own name
%% ... A LIST TO A REFERENCE TO AN initializer_list, `const std::initializer_list<int> &l = {1, 2};' and `auto &&l = {1, 2};' ([dcl.type.auto.deduct]/4;
%% 1.6.214): the list is a local of its own, whose backing array lives as long
cpp_decl_pieces(_, L, _, _, [var(N, T, init(Items))|_], _) :- nb_getval('$cpp_in_lib', no), atom(N), nonvar(T), T = ref(_, base(_, [auto])), cpp_auto_var_fault(N, T, init(Items), W), !, cpp_refuse(L, W).
cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T, init(Items))|Vs], Pieces) :- Sto \== static, Sto \== extern, atom(N), nonvar(T), Items = [item(_, E0)|_], E0 \= init(_), ( T = ref(_, X) -> Ref = id(LN) ; T = rref(_, X), Ref = move(id(LN)) ),
    ( X = base(_, [auto]) -> LT = base([], [auto]) ; cpp_il_written(X), LT = X ), !, ccl_gensym('$ill', LN),
    cpp_decl_pieces(Ctx, L, Sto, LT, [var(LN, LT, init(Items))], P0), cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T, Ref)|Vs], P1), append(P0, P1, Pieces).
%% A VOID VARIABLE OF A `decltype' TYPE NAMES THE TYPE AS WRITTEN (1.6.41), as clang++'s words do: `'decltype(f())' (aka 'void')',
%% where the lowering met the type resolved and said `'void''
cpp_decl_pieces(_, L, Sto, _, [var(_, T0, _)|_], _) :- Sto \== extern, nonvar(T0), T0 = base(_, [decltype(E)]), \+ nb_current('$cpp_in_lib', yes),
    catch(cpp_type(T0, T1), _, fail), ccl_void_typed(T1), ccl_spell_operand(E, S), !, atomic_list_concat(['decltype(', S, ')'], W), cpp_refuse(L, void_variable_as(W)).
%% ... AND A BLOCK'S CONST OBJECT WITH NO INITIALIZER, IN CLANG++'S WORDS (1.6.43, cpp_const_default/4): `const int x;'
cpp_decl_pieces(_, L, _, B, [V|_], _) :- B = base(Qv, _), is_list(Qv), ( memberchk(constexpr, Qv) ; memberchk(constinit, Qv) ), nb_getval('$cpp_in_lib', no), cpp_uninit_objects(L, B, [V]), fail.
cpp_decl_pieces(_, L, _, B, [var(N, T0, _)|_], _) :- atom(N), cpp_literal_fault(B, T0, W), !, cpp_refuse(L, W).   % (1.6.196, cpp_literal_fault/3)
cpp_decl_pieces(_, L, Sto, B, [var(N, T0, none)|_], _) :- Sto \== extern, atom(N), cpp_const_default(B, N, T0, W), !, cpp_refuse(L, W).
cpp_decl_pieces(_, L, Sto, _, [var(N, T0, I)|_], _) :- Sto \== typedef, atom(N), \+ sub_atom(N, 0, 1, _, '$'), nb_getval('$cpp_in_lib', no), cpp_auto_var_fault(N, T0, I, W), !, cpp_refuse(L, W).   % an `auto' with no initializer, in its own, or over a list of two types (1.6.73, cpp_auto_var_fault/4)
cpp_decl_pieces(_, L, Sto, _, Vs0, _) :- Vs0 = [var(N, T0, _)|Vs], atom(N), \+ sub_atom(N, 0, 1, _, '$'), nb_getval('$cpp_in_lib', no), cpp_type_unknown(T0, W), !, ( cpp_tid_decl(Sto, [var(N, T0, none)|Vs], Ws) -> findall(L-Wx, member(Wx, Ws), Xs), cpp_refuse(L, faults(Xs)) ; cpp_unknown_refuse(L, W, Vs0) ).   % ... AND A TYPE NAME THAT NOTHING DECLARES, behind a pointer too (1.6.63, cpp_type_unknown/2)
cpp_decl_pieces(_, L, Sto, _, [var(N, T0, I)|_], _) :- Sto \== extern, Sto \== typedef, atom(N), \+ sub_atom(N, 0, 1, _, '$'), nb_getval('$cpp_in_lib', no), cpp_default_ctor_fault(T0, I, W), !, cpp_refuse(L, W).   % ... AND ONE WHOSE DEFAULT CONSTRUCTOR IS NOT THERE, before 1.6.50's words, as clang++ asks them (1.6.55)
cpp_decl_pieces(_, L, Sto, B, [var(N, T0, none)|_], _) :- Sto \== extern, atom(N), nb_getval('$cpp_in_lib', no), cpp_const_class_default(T0, W), !, cpp_refuse(L, W).   % ... and one of a class (1.6.50)
cpp_decl_pieces(_, L, Sto, _, [var(N, T0, I0)|_], _) :- Sto \== extern, Sto \== typedef, atom(N), \+ sub_atom(N, 0, 1, _, '$'), nb_getval('$cpp_in_lib', no), cpp_default_object_fault(dtor, T0, I0, W), !, cpp_refuse(L, W).   % ... and one whose destructor is not there, after them (1.6.55)
%% `auto x = {a, b}' DEDUCES `std::initializer_list<E>' ([dcl.type.auto.deduct]/4; 0.206), E the first item's type decayed, a list of one
%% item too: the reader reads the direct form of one item, `auto x{a}', as `auto x = a' (ccl_var_init_fn//2), and `auto x{a, b}' is
%% ill-formed. It was refused `auto(x)'
cpp_decl_pieces(Ctx, L, Sto, B, [var(N, base(_, [auto]), init(Items))|Vs], Pieces) :- Items = [item(_, E0)|_],
    catch(( cpp_unevaluated(cpp_expr(Ctx, E0, E1)), ccl_type_of(E1, IT0), IT0 \== unknown ), _, fail), ccl_unref(IT0, IT1), cpp_decayed(IT1, ET), !,
    cpp_instantiate_type(initializer_list, [ET], ILT),
    cpp_decl_pieces(Ctx, L, Sto, B, [var(N, ILT, init(Items))|Vs], Pieces).
%% AN AGGREGATE FROM A BRACED LIST OF ONE VALUE OF ITS OWN CLASS, OR OF ONE DERIVED FROM IT, IS ITS COPY ([dcl.init.list]/3.2; 1.6.196): `K k4{k};'
%% gave k to K's first member
cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T0, init([item([], E)]))|Vs], Pieces) :- Sto \== extern, atom(N), E \= init(_), nb_getval('$cpp_in_lib', no), catch(( cpp_type(T0, T), cpp_rec_tag(T, C) ), _, fail),
    ( cpp_class_of_type(T, C1) -> cpp_aggregate_class(C1) ; true ), cpp_quiet_type(Ctx, E, _, AT0), ccl_unref(AT0, AT), cpp_rec_tag(AT, D), ( D == C -> true ; cpp_derives(D, C) ), !,
    cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T0, E)|Vs], Pieces).
%% ... AND A TEMPORARY THAT A LOCAL AGGREGATE'S REFERENCE MEMBER BINDS LIVES AS LONG AS THE AGGREGATE ([class.temporary]/6.10; 1.6.196):
%% `Q q{T(6), 1};' over `struct Q { const T &t; int z; }' destroyed the T where the declaration ended and q.t read a dead object, its
%% destructor run twice. The item is a local of its own ahead of the object, as a reference's temporary is; where an earlier item
%% calls a function, whose place in the order that would change, the item stays
cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T0, init(Items))|Vs], Pieces) :- Sto \== static, Sto \== extern, Items = [_|_], nb_getval('$cpp_in_lib', no), cpp_agg_ref_items(Ctx, T0, Items, Items1, Ts), Ts \== [], !,
    cpp_ext_items(Ctx, L, Ts, Pieces, P1), cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T0, init(Items1))|Vs], P1).
%% A LOCAL `std::initializer_list<E>' FROM A BRACED LIST ([dcl.init.list]/6: the backing array lives as long as the list; 0.206): the
%% array a local of its own, `$ila', built by the roads above (an array of objects in place, destroyed at the scope's end), and the
%% list over it by the class's two-argument constructor, as cpp_init_list/4 makes it -- `std::initializer_list<int> il{1, 2, 3};' was
%% `no_constructor(initializer_list.int, 3)'
cpp_decl_pieces(Ctx, L, static, B, [var(N, T0, init(Items))|Vs], Pieces) :- Items \== [], atom(N), cpp_il_written(T0), nb_getval('$cpp_in_lib', no), !,   % a static local's (1.6.214, cpp_il_array/7)
    cpp_type(T0, T), cpp_class_of_type(T, C), cpp_il_array(local(Ctx, static), L, B, C, Items, As, P0), cpp_decl_pieces(Ctx, L, static, B, [var(N, T0, ctor(As))|Vs], P1), append(P0, P1, Pieces).
cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T0, init(Items))|Vs], Pieces) :- Items \== [], Sto \== static, Sto \== extern, atom(N),
    cpp_il_written(T0), cpp_type(T0, T), cpp_class_of_type(T, C), '$cpp_inst'(C, inst(initializer_list, _)), !,   % the WRITTEN type asked first: a type caught here was every braced declaration's, and a refusal of its instance (a static assertion's) was swallowed, the class then unknown
    cpp_il_array(local(Ctx, Sto), L, B, C, Items, As, P0), cpp_temporary(T, C, As, ILE), ccl_declare(N, T),
    append(P0, [declaration(L, Sto, B, [var(N, T, ILE)])|P1], Pieces), cpp_decl_pieces(Ctx, L, Sto, B, Vs, P1).
cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T0, I0)|Vs], Pieces) :- cpp_has_auto(T0), !,      % auto the reader could not infer: a lambda, a call of a method or a template
    cpp_where(auto(N), cpp_expr(Ctx, I0, I)), ( catch(cpp_sure_operand(I), _, fail) -> KS = sure ; KS = unsure ), cpp_note_auto_local(N, KS), cpp_src_note_auto(N, T0, I),   % ... its type no operand rule asks (1.6.68, cpp_sure_operand/1), but where the walked initializer's is the program's words, an overload's chosen among them (1.6.196)
    ( cpp_auto_init_of(T0, I, IT0), IT0 \== unknown -> cpp_nx_init_type(I0, IT0, IT), cpp_trace(auto_type(N, I, IT)), cpp_auto_deduce_or_refuse(L, N, T0, IT, T2), cpp_fwd_auto(T0, I, T2, T3), cpp_auto_ref_const(I, T3, T) ; cpp_trace(auto_untyped(N, I)), ( I = id(Bi), atom(Bi), ( ccl_trap_builtin(Bi, _, _, _) ; Bi == '__builtin_unreachable' ) -> cpp_refuse(L, builtin_value(Bi)) ; cpp_refuse(L, auto(N)) ) ),   % ... a builtin that is only called, clang++'s words (1.6.29): `auto f = __builtin_trap;' was `auto(f)'   % ANY deduced type, not only a plain one: `auto p = q - n' is a pointer, and required a base before; a noexcept function's name or address a pointer to a noexcept function (0.205, cpp_nx_init_type/3)
    ( cpp_has_auto(T) -> cpp_refuse(L, auto(N)) ; true ),                                  % an initializer whose type is still `auto' -- a call of a function whose result was never deduced -- is refused, where it was asked again without end (0.100)
    cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T, '$cpp_walked'(I))|Vs], Pieces).
%% CLASS TEMPLATE ARGUMENT DEDUCTION IN A DECLARATION ([dcl.type.class.deduct]): `R s(x, 5ul)', `std::pair p(a, b)'
%% -- the template's name as the type, its arguments deduced from the initializer by the implicit guides (cpp_ctad_args,
%% the expression road's since this step). The base spec is rewritten with it, so the lowering sees the instance.
cpp_decl_pieces(Ctx, L, Sto, B0, [var(N, base(Q, [typedef(TN0)]), I)|Vs], Pieces) :- cpp_ctad_name(TN0, TN), \+ cpp_class_l(TN, _), \+ ccl_typedef_of(TN, _),
    cpp_init_args(I, As), ( As \== [] ; I == init([]) ), cpp_ctad_init(TN, I, As, Args), !, cpp_ctad_ext(TN),   % `std::less l{};' too, the template's defaults (0.201)
    cpp_ctad_one(L, N, TN, Args, Vs),
    T1 = base(Q, [typedef(tmpl(TN, Args))]), ( B0 = base(Q0, [typedef(TN0)]) -> B1 = base(Q0, [typedef(tmpl(TN, Args))]) ; B1 = B0 ),
    cpp_decl_pieces(Ctx, L, Sto, B1, [var(N, T1, I)|Vs], Pieces).
%% C++20'S PARENTHESIZED AGGREGATE INITIALIZATION OF A LOCAL (0.197; cpp_paren_aggregate/2): `P p(1, 2);', `Q q(3, P(4, 5));',
%% `int a[](9, 10, 11);' -- the braced list of its values, which the aggregate roads below take
%% ... AND A LOCAL'S (1.6.214; [dcl.init.list]/3.10, [class.temporary]/6): `const A &l{x};' and `const P &p{x, 2};' over an aggregate class and a plain struct are an
%% object that the list makes, which lives as long as the reference; the first read what stood in b's bytes, with no word, the second was `not lowered yet'
cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T00, init(Items))|Vs], Pieces) :- Sto \== static, Sto \== extern, Sto \== typedef, atom(N), nb_getval('$cpp_in_lib', no), cpp_ref_written(T00, T0), \+ ( T0 = ref(_, X9), \+ cpp_type_const(X9) ),
    catch(( ccl_unref(T0, T9), \+ cpp_has_auto(T9), cpp_type(T9, T8), ( cpp_class_of_type(T8, C9) -> cpp_aggregate_class(C9) ; cpp_plain_aggregate(T8) ) ), _, fail), cpp_static_ref(Ctx, T0, init(Items), _, How), ( How = same(X0) ; How = listed(XT) ), !,
    (   How = same(X0) -> cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T00, X0)|Vs], Pieces)
    ;   ccl_gensym('$rt', X), cpp_decl_pieces(Ctx, L, none, XT, [var(X, XT, init(Items))], P0), cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T00, id(X))|Vs], P1), append(P0, P1, Pieces) ).
cpp_decl_pieces(Ctx, L, Sto, B, [V0|Vs], Pieces) :- Sto \== extern, cpp_set_vars([V0], [V]), !, cpp_decl_pieces(Ctx, L, Sto, B, [V|Vs], Pieces).   % an overload set or a function template as the one value (1.6.214)
cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T0, I)|Vs], Pieces) :- Sto \== extern, ( I = init([_]) -> true ; I = ctor([_]) ), cpp_own_brace_vars(Ctx, [var(N, T0, I)], [V]), !, cpp_decl_pieces(Ctx, L, Sto, B, [V|Vs], Pieces).   % `B q{p};' (1.6.196)
cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T0, ctor([init(Items)]))|Vs], Pieces) :- cpp_paren_list_agg(T0, Items), !, cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T0, init(Items))|Vs], Pieces).   % `N q({S{9}, 1});' over an aggregate class: its move constructor's parameter is the object (1.6.196; [dcl.init.general]/16.6.1)
cpp_decl_pieces(_, L, _, _, [var(_, T0, I)|_], _) :- compound(I), I = init(_), cpp_braces_barred(L, T0, I), !.
cpp_decl_pieces(_, L, _, _, [var(_, T0, ctor(As))|_], _) :- cpp_paren_agg_early(L, T0, As), !.   % ... BELOW C++20 none, `no matching constructor' (1.6.89, cpp_paren_agg_early/3)
cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T0, ctor(As))|Vs], Pieces) :- As = [_|_], ccl_std_at_least(20),
    cpp_type(T0, T), cpp_paren_aggregate(T, As), !,
    cpp_paren_items(T, As, Items),   % its items narrow not (1.6.75, mended after its chain)
    cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T0, init(Items))|Vs], Pieces).
cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T0, init(Items))|Vs], Pieces) :-
    cpp_type(T0, T), Sto \== static, Sto \== extern, cpp_class_of_type(T, C), ( cpp_implicit_ctor_needed(C) -> true ; cpp_agg_member_constructs(C) ), cpp_aggregate_class(C), !,   % an aggregate of members that construct: each from its item -- AN AGGREGATE, a class with no constructor WRITTEN ([dcl.init.list]/3; 0.100): `std::atomic<int> a{12}' has `atomic() = default' beside `atomic(_Tp)', which made the implicit default constructor needed and took this clause, the item 12 given to no data member (atomic has only its base) and DROPPED -- the object was never constructed
    ccl_declare(N, T), cpp_note_const_object(B, N, T, init(Items)), cpp_class_l(C, cls(_, Data, _, _, _)),
    cpp_agg_values(Data, Items, Es), cpp_exprs(Ctx, Es, Es1), cpp_aggregate_inits(Data, Es1, id(N), L, Inits),
    Pieces = [declaration(L, Sto, B, [var(N, T, none)])|P1], append(Inits, P2, P1),
    ( cpp_dtor(C, DName) -> cpp_check_access(Ctx, C, '$dtor'), cpp_scope_end(L, N, LE), P2 = [defer(L, [], block([expr(LE, call(id(DName), [addr(id(N))]))]))|P3] ; P2 = P3 ),
    cpp_decl_pieces(Ctx, L, Sto, B, Vs, P3).
%% A FUNCTION-LOCAL STATIC OBJECT IS INITIALIZED THE FIRST TIME CONTROL PASSES ITS DECLARATION ([stmt.dcl]/3; 0.112):
%% at compile time where the evaluator constructs it, else under the Itanium ABI's guard -- `__cxa_guard_acquire'
%% answers non-zero once, the constructor runs over the static's address, its destructor is registered with
%% `__cxa_atexit' (the destructor itself the callback, the object its argument), and `__cxa_guard_release' marks it
%% done. Before, the static took the plain road and the lowering met an initializer that is no constant.
cpp_decl_pieces(Ctx, L, static, B, [var(N, T0, I)|Vs], Pieces) :-
    atom(N), cpp_type(T0, T), cpp_class_of_type(T, C), ( cpp_has_ctors(C), ( I \== none ; \+ cpp_trivial_default(C) ) -> true ; cpp_dtor(C, _), ( I == none ; I = init(_) ; cpp_cloned_class(C) ), \+ cpp_lib_class(C) -> true ; I = init(_), ( cpp_agg_member_constructs(C) -> true ; \+ ( B = base(QB, _), memberchk(constexpr, QB) ), catch(cpp_fill_late(T, I), _, fail) ) ), !,   % an aggregate whose defaults the run time makes (1.6.214, cpp_fill_late/2)   % ... and one of a class with a destructor that no constructor makes (1.6.172): `static Dt sd = {6};' and `static Dt sz;' registered no destructor
    ccl_declare(N, T),
    (   cpp_fold_quietly(T, C, I, IV)   % ... items that the run time makes are no constant (1.6.196): `static S c{h()};' was `global_init(call(...))'
    ->  cpp_folded_words(I, IV), ( atom(N), nonvar(IV), IV \== none, cpp_agg_usable(B) -> cpp_note_local_agg(N, T, IV) ; true ),   % a value to the evaluator (1.6.196)
        (   cpp_dtor(C, DName)   % ... AND ONE CONSTRUCTED AT COMPILE TIME REGISTERS ITS DESTRUCTOR the first time control passes it, under the guard (0.192): it registered none
        ->  cpp_once_guard(B, T, L, N, G, GT, Acq, Rel, _), cpp_once_atexit(B, T, L, N, DName, Reg),
            Pieces = [declaration(L, static, B, [var(N, T, IV)]), declaration(L, static, GT, [var(G, GT, none)]), if(L, Acq, block([Reg, Rel]), none)|P1]
        ;   Pieces = [declaration(L, static, B, [var(N, T, IV)])|P1] )
    ;   ( I = '$cpp_walked'(E1) -> W = I ; I \== none, I \= ctor(_), I \= init(_) -> cpp_expr(Ctx, I, E1), W = '$cpp_walked'(E1) ; W = I ),   % the initializer walked ONCE
        (   cpp_static_conv(Ctx, W, T, C, E1, E9), cpp_class_of_type_of(E9, C), \+ cpp_lvalue(E9), \+ E9 = move(_), \+ cpp_xvalue_object(E9)   % an xvalue is moved from, no prvalue (1.6.214): `static T s = m();' of a `T &&m()' was the object's bytes, no constructor run, with no word
        ->  cpp_temp_elide(E9, E2), InitS = expr(L, born(id(N), E2))   % a prvalue of the class IS the object (C++17)
        ;   I == none, \+ cpp_has_ctors(C) -> InitS = block([])   % nothing to construct: the static's zero bytes (1.6.172)
        ;   I = init(Items), cpp_aggregate_class(C), \+ cpp_il_ctor_for(C, Items, _)   % AN AGGREGATE CLASS FROM ITS BRACED LIST, or C++20's parentheses (0.197): member by member, as a local's (`static Q q{8, P(9, 10)};' was refused `no_constructor(Q, 2)' where its value does not fold)
        ->  cpp_class_l(C, cls(_, Data, _, _, _)), cpp_agg_values(Data, Items, Es), cpp_exprs(Ctx, Es, Es1), cpp_aggregate_inits(Data, Es1, id(N), L, InitSs), InitS = block(InitSs)
        ;   cpp_ctor_args(Ctx, W, C, Args), cpp_copy_init_void(I, T, Args, L), length(Args, NA), cpp_list_ctor(I, C), ( cpp_ambig_to(T, cpp_init_ctor(I, C, Args, CName)) -> true ; cpp_no_init_ctor(L, I, T, C, Args, NA) ),
            cpp_fill_defaults(CName, Args, Args0), cpp_ref_args_of(CName, Args0, Args1), cpp_copies(call(id(CName), [addr(id(N))|Args1]), Call), InitS = expr(L, Call) ),
        cpp_once_guard(B, T, L, N, G, GT, Acq, Rel, Abort),
        ( cpp_dtor(C, DName) -> cpp_once_atexit(B, T, L, N, DName, R1), Reg = [R1] ; Reg = [] ),
        append([Abort, InitS|Reg], [Rel], Once),
        Pieces = [declaration(L, static, B, [var(N, T, none)]), declaration(L, static, GT, [var(G, GT, none)]), if(L, Acq, block(Once), none)|P1] ),
    cpp_decl_pieces(Ctx, L, static, B, Vs, P1).
%% A FUNCTION-LOCAL STATIC ARRAY OF OBJECTS (0.117) is initialized the first time control passes its declaration, as
%% a static object is: under the guard, each element made in order (the local array's road, cpp_elems_from), then the
%% array's destruction registered with `__cxa_atexit' -- a wrapper that takes the array's address (`$cpp_sdtor.N.K',
%% emitted with the unit's other wrappers: the static is a name of this function alone) and destroys the elements in
%% reverse. `static T once[2];' was neither constructed nor destroyed.
cpp_decl_pieces(Ctx, L, static, B, [var(N, T0, I0)|Vs], Pieces) :-
    atom(N), cpp_type(T0, T1), cpp_size_by_init(T1, I0, T2), ccl_resolve_type(T2, arr(_, ET)),
    cpp_elem_class(ET, EC), cpp_elem_made(EC), I0 \= '$cpp_walked'(_), !,
    ccl_declare(N, T2), cpp_elem_values(Ctx, ET, T1, T2, I0, Es0, T), ( T \== T2 -> ccl_declare(N, T) ; true ), cpp_note_const_array(B, N, T, I0), ccl_resolve_type(T, arr(Bd, _)), cpp_array_bound_n(arr(Bd, ET), K), K1 is K - 1,
    (   I0 = init(_) -> Es = Es0
    ;   I0 == none -> Es = []
    ;   cpp_refuse(L, array_of_objects_initialized(N)) ),
    ( cpp_dtor(EC, _) -> cpp_elems_unwind(0, K1, ET, id(N), Es, L, Inits0, []) ; cpp_elems_from(0, K1, ET, id(N), Es, L, Inits0, []) ),
    cpp_once_guard(B, T, L, N, G, GT, Acq, Rel, Abort), Inits = [Abort|Inits0],   % ... AN ELEMENT THAT THROWS (0.201; [stmt.dcl]/4): the elements built destroyed and the guard aborted, so the next pass tries again

    (   cpp_dtor(EC, _)
    ->  VP = ptr([], base([], [void])), Void = base([], [void]),
        ccl_gensym('$cpp_sdtor.', W), cpp_member_dtor(T, deref(cast(ptr([], T), id('$p'))), L, DSs),
        nb_getval('$cpp_ginit_fns', Fs0), append(Fs0, [function(L, static, Void, W, [param(VP, '$p')], false, block(DSs))], Fs1), nb_setval('$cpp_ginit_fns', Fs1),
        ccl_declare(W, fn(Void, [param(VP, '$p')], false)),
        cpp_once_atexit(B, T, L, N, W, R1), Reg = [R1]
    ;   Reg = [] ),
    append(Inits, Reg, Once0), append(Once0, [Rel], Once),
    Pieces = [declaration(L, static, B, [var(N, T, none)]), declaration(L, static, GT, [var(G, GT, none)]),
              if(L, Acq, block(Once), none)|P1],
    cpp_decl_pieces(Ctx, L, static, B, Vs, P1).
%% A LOCAL ARRAY OF OBJECTS ([dcl.init]/7, [dcl.init.aggr]/5; 0.112): each element constructed in order -- from its
%% item, a prvalue of the class BEING the element (C++17's elision, `Tag us[3] = {Tag(10), Tag(20)}'), else
%% value-initialized through the default constructor -- and the array destroyed in reverse at the scope's end, as a
%% member array has been since 0.84 (`cpp_member_from', `cpp_value_init', `cpp_member_dtor'). Before, a local array
%% was neither constructed nor destroyed, and `std::string names[3] = {"ann", "bob"}' stored the literals' pointers
%% into the strings' bytes. An array of arrays of objects stays the plain road (named).
%% A REFERENCE TO A CLASS BOUND TO A VALUE THAT TWO USER CONVERSIONS ALONE MAKE ([dcl.init.ref]/5.4.1, [over.best.ics]/4; 1.6.114):
%% `const Plain &r = t;' over `Plain(int)' and `Tag::operator int()' is clang++'s `no viable conversion from 'Tag' to 'const Plain''
%% (cpp_copy_init_misfit/2); it bound a temporary made through both
%% A REFERENCE BOUND TO A MOVED OBJECT OF A CLASS IS BOUND TO THE OBJECT (1.6.133; [expr.xvalue], [dcl.init.ref]/5.3): `S &&r =
%% std::move(s);' and `const S &c = std::move(s);' over a class with a constructor were the safe part's `move of a non-owner:
%% 's'' -- a class's move stays a move for the overloads to read (cpp_expr/3's clause of move/1), and a reference's declaration
%% handed it on as its value. A reference moves nothing: its initializer is the xvalue `static_cast<S &&>(s)', as a plain
%% struct's move is (0.122)
%% AN `auto &' NAME THAT THE READER TYPED OVER A PLACE THAT IS CONST TO THE DESUGARING ALONE IS A REFERENCE TO CONST (1.6.133;
%% [expr.prim.lambda.closure]/5, [dcl.type.auto.deduct]/4; the reader's note '$ccl_auto_ref'/2): `auto &r = v;' in a lambda that
%% is not mutable, over its value capture, and `auto &[x, y] = p;' there, deduce a reference to const -- the reader's type has
%% no const, and the rule of a const lvalue refused the declaration, `binds_const(r)', which clang++ builds
cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T0, I)|Vs], Pieces) :- nonvar(T0), T0 = ref(Q, X), atom(N), nb_getval('$cpp_in_lib', no), catch('$ccl_auto_ref'(N, L), _, fail),
    nonvar(I), ccl_lvalue_form(I),   % a name's, a member's, an element's and `*p''s form alone is walked here: nothing of a call's temporaries is made twice
    \+ cpp_type_const(X), \+ cpp_top_const(X), catch(ccl_resolve_type(X, R), _, fail), \+ cpp_type_const(R), \+ cpp_top_const(R), R \= arr(_, _),   % a pointer's own const too: the clause is not asked again
    catch(( cpp_expr(Ctx, I, I1), cpp_lvalue(I1), cpp_const_place(I1) ), _, fail), !,
    ccl_add_quals([const], X, X1), cpp_decl_pieces(Ctx, L, Sto, B, [var(N, ref(Q, X1), I)|Vs], Pieces).
%% A REFERENCE TO A CLASS BOUND TO A VALUE OF ANOTHER CLASS THAT ITS CONSTRUCTOR TAKES BINDS A TEMPORARY OF THE CLASS (1.6.152;
%% [dcl.init.ref]/5.4.1, [class.temporary]/6): `const W &f = v;' and `W &&e = v;' over `W(const V &)' are `W(v)', the temporary
%% living as long as the reference; the reference was bound to v's bytes, `f.z' the V's first member, and no destructor ran
cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T0, I)|Vs], Pieces) :- nonvar(I), I \= ctor(_), I \= init(_), I \== none, atom(N), Sto \== extern, nb_getval('$cpp_in_lib', no),
    catch(( ccl_resolve_type(T0, RT0), ( RT0 = rref(_, X) ; RT0 = ref(_, X), cpp_type_const(X) ), cpp_class_of_type(X, C), atom(C), cpp_class(C, _),
            cpp_unevaluated(cpp_expr(Ctx, I, A)), cpp_arg_type(A, AT0), AT0 \== unknown, ccl_unref(AT0, AT), cpp_rec_tag(AT, D) ), _, fail),
    D \== C, \+ cpp_derives(D, C), \+ catch(cpp_conv_result(D, base([], [typedef(C)]), _), _, fail), ( cpp_ctor_takes_rec(C, D) -> K = C ; cpp_conv_to_derived(D, C, K) ), !,
    cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T0, call(id(K), [I]))|Vs], Pieces).
%% ... AND A REFERENCE TO A CLASS BOUND TO A VALUE THAT IS OF NO CLASS (1.6.196; [dcl.init.ref]/5.4.1): `const std::string &s = "hello";',
%% `const G &a = d;' of a double d, `const P &g = fn;', `G &&r = 5;', `const G &r(5);' and `const W &q = {1, 2};' over a converting
%% constructor bind a temporary of the class, made by it, which lives as long as the reference. The reference was bound to the
%% characters or to the scalar, its bytes read as the object's, no constructor run and no destructor, with no word. The temporary is
%% a local of its own, `$rt_K', of the referenced type (a const one stays const), copy-initialized as its declaration is
cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T0, I0)|Vs], Pieces) :- nonvar(I0), I0 \== none, atom(N), Sto \== extern, Sto \== static, nb_getval('$cpp_in_lib', no),
    cpp_class_ref_temp(Ctx, T0, I0, X, I), !,
    ccl_gensym('$rt', R), cpp_decl_pieces(Ctx, L, none, X, [var(R, X, I)], P0), cpp_type(T0, T), ccl_declare(N, T), append(P0, [declaration(L, Sto, B, [var(N, T, id(R))])|P1], Pieces),
    cpp_decl_pieces(Ctx, L, Sto, B, Vs, P1).
cpp_decl_pieces(Ctx, L, Sto, _, [var(N, T0, I0)|_], _) :- nonvar(I0), I0 \== none, atom(N), Sto \== extern, nb_getval('$cpp_in_lib', no), cpp_class_ref_misfit(Ctx, T0, I0, W0), !, ( cpp_ref_del_conv(Ctx, T0, I0, W1) -> W = W1 ; W = W0 ), cpp_refuse(L, W).
cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T0, I)|Vs], Pieces) :- nonvar(I), atom(N), cpp_moved_cast(I, I1),
    catch(ccl_resolve_type(T0, RT), _, fail), ( RT = rref(_, _) ; RT = ref(_, _) ), !,
    cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T0, I1)|Vs], Pieces).
cpp_decl_pieces(Ctx, L, Sto, _, [var(N, T0, I)|_], _) :- Sto \== extern, atom(N), nb_getval('$cpp_in_lib', no), I \= ctor(_), I \= init(_), I \== none,
    catch(( cpp_type(T0, T1), ( T1 = ref(_, RT), cpp_type_const(RT) ; T1 = rref(_, RT) ), cpp_class_of_type(RT, C), cpp_unevaluated(cpp_expr(Ctx, I, A)), cpp_copy_init_misfit(C, A),   % (a non-const lvalue reference has words of its own, 1.6.300)
           
            cpp_arg_type(A, AT0), ccl_unref(AT0, AT), ir_type_aka(AT, AS), ir_type_aka(RT, RS), ( catch(cpp_ctor_notes(copy, C, [A], Ns), _, fail) -> true ; Ns = [] ), cpp_noted(cpp_no_conversion(initializing, AS, RS), Ns, W) ), _, fail), !,
    cpp_refuse(L, W).
%% ... AND ONE OF ANOTHER CLASS THAT NOTHING CONVERTS (1.6.152; [dcl.init.ref]/5.4.1): `S &&r = t;' and `const S &c = t;' over a class T
%% that is no S, derives from none, has no conversion to S and that no constructor of S takes, are clang++'s `no viable conversion from
%% 'T' to 'S'' and `... to 'const S''; they built, the reference bound to t's bytes. A non-const lvalue reference has words of its own
cpp_decl_pieces(Ctx, L, Sto, _, [var(N, T0, I)|_], _) :- Sto \== extern, atom(N), nb_getval('$cpp_in_lib', no), I \= ctor(_), I \= init(_), I \== none,
    catch(( cpp_type(T0, T1), ( T1 = rref(_, _) ; T1 = ref(_, _) ), cpp_unevaluated(cpp_expr(Ctx, I, A)), cpp_class_ref_unmet(T1, A, W) ), _, fail), !, cpp_refuse(L, W).
cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T0, I0)|Vs], Pieces) :-
    Sto \== static, Sto \== extern, atom(N), cpp_type(T0, T1), cpp_size_by_init(T1, I0, T2), ccl_resolve_type(T2, arr(_, ET)),
    cpp_elem_class(ET, EC), cpp_elem_made(EC), !,                        % AN ARRAY OF ARRAYS OF OBJECTS TOO (0.117): each outer element is an array the member road builds (cpp_member_from, cpp_value_init) and the destruction walks (cpp_member_dtor)
    ccl_declare(N, T2), cpp_elem_values(Ctx, ET, T1, T2, I0, Es0, T), ( T \== T2 -> ccl_declare(N, T) ; true ), cpp_note_const_array(B, N, T, I0), ccl_resolve_type(T, arr(Bd, _)), cpp_array_bound_n(arr(Bd, ET), K), K1 is K - 1,
    (   I0 = init(_) -> Es = Es0
    ;   I0 == none -> Es = []
    ;   cpp_refuse(L, array_of_objects_initialized(N)) ),
    ( cpp_dtor(EC, _) -> cpp_elems_unwind(0, K1, ET, id(N), Es, L, Inits0, []), Inits = [block(Inits0)] ; cpp_elems_from(0, K1, ET, id(N), Es, L, Inits, []) ),
    Pieces = [declaration(L, Sto, B, [var(N, T, none)])|P1], append(Inits, P2, P1),
    ( cpp_dtor(EC, _) -> cpp_member_dtor(T, id(N), L, Ds), P2 = [defer(L, [], block(Ds))|P3] ; P2 = P3 ),
    cpp_decl_pieces(Ctx, L, Sto, B, Vs, P3).
cpp_decl_pieces(Ctx, L, static, B, [var(N, T00, init([]))|Vs], Pieces) :- atom(N), cpp_ref_written(T00, T0), cpp_static_ref(Ctx, T0, init([]), _, same(Z)), !, cpp_decl_pieces(Ctx, L, static, B, [var(N, T00, Z)|Vs], Pieces).   % (1.6.214)
cpp_decl_pieces(Ctx, L, static, B, [var(N, T00, I0)|Vs], Pieces) :- atom(N), nonvar(I0), ( I0 = ccast(static, _, X) ; I0 = cast(_, X) ), cpp_ref_written(T00, T0), cpp_static_ref(Ctx, T0, I0, T, How), How = same(X1), X1 == X, !, cpp_decl_pieces(Ctx, L, static, B, [var(N, T, X)|Vs], Pieces).   % (1.6.245)
cpp_decl_pieces(Ctx, L, static, B, [var(N, T, '$cpp_walked'(C))|Vs], Pieces) :- nonvar(C), cpp_ref_cast_of(C, stmt_expr(block([expr(_, assign('=', id(X), V)), _])), V, _), nb_current('$cpp_temps', Ts), is_list(Ts), select(tmp(X, _, _), Ts, Ts1), !,   % ... `static auto &&r = static_cast<S &&>(mk(9));', walked for its type
    nb_setval('$cpp_temps', Ts1), cpp_decl_pieces(Ctx, L, static, B, [var(N, T, '$cpp_walked'(V))|Vs], Pieces).
cpp_decl_pieces(Ctx, L, static, B, [var(N, T00, I0)|Vs], Pieces) :- atom(N), I0 \== none, cpp_ref_written(T00, T0), \+ cpp_thread_local_q(B), cpp_static_ref(Ctx, T0, I0, T, How), !,   % A STATIC LOCAL THAT IS A REFERENCE THE RUN TIME BINDS (1.6.196, cpp_static_ref/5), under its guard; a temporary's object a static local of its own
    cpp_ref_init_check(T, I0), cpp_static_ref_value(I0, E),
    (   How = static(E2) -> ccl_declare(N, T), Pieces = [declaration(L, static, B, [var(N, T, E2)])|P1]
    ;   ( How = temp(XT) -> E3 = E ; How = listed(XT) -> E3 = I0 ) -> ccl_gensym('$rt', X), cpp_decl_pieces(Ctx, L, static, XT, [var(X, XT, E3)], P0), ccl_declare(N, T), append(P0, [declaration(L, static, B, [var(N, T, id(X))])|P1], Pieces)
    ;   cpp_expr(Ctx, E, E1), ccl_declare(N, T), cpp_static_guard(L, N, G, GT, Acq, Rel), cpp_guard_abort(L, G, GT, Abort),
        Pieces = [declaration(L, static, B, [var(N, T, none)]), declaration(L, static, GT, [var(G, GT, none)]), if(L, Acq, block([Abort, expr(L, bind_ref(id(N), E1)), Rel]), none)|P1] ),
    cpp_decl_pieces(Ctx, L, static, B, Vs, P1).
cpp_decl_pieces(Ctx, L, Sto, B, [var(N, T0, I)|Vs], Pieces) :-
    cpp_type(T0, T1), cpp_size_by_init(T1, I, T),
    (   Sto \== static, Sto \== extern, cpp_class_of_type(T, C), ( cpp_has_ctors(C) -> cpp_ctor_args(Ctx, I, C, ArgsW) ; cpp_cloned_from(Ctx, I, C, ArgsW) ), cpp_copy_init_conv(I, T, C, ArgsW, Args)
    ->  ( cpp_ctor_copies(C, Args) -> true ; cpp_check_access(Ctx, C, '$ctor') ), cpp_copy_init_void(I, T, Args, L), length(Args, NA), ccl_declare(N, T), cpp_list_ctor(I, C),
        %% C++17: A PRVALUE OF THE CLASS IS THE OBJECT, elided -- no constructor runs and none is looked for.
        %% `auto __guard = std::__make_scope_guard(f);' hands a `__scope_guard' to the only constructor
        %% `__scope_guard(_Func)' has, which takes the closure, and LLVM refused the store; the temporary that
        %% built it is the object too, so the statement must not destroy it (cpp_temp_elide, as a by-value
        %% parameter and a return already do).
        (   Args = [E0], cpp_class_of_type_of(E0, C), \+ cpp_lvalue(E0), \+ ( E0 = move(X0), cpp_lvalue(X0) ), \+ cpp_xvalue_object(E0)   % ... and a CALL RETURNING `T &&' names an object too (0.132: `std::string t = take(s);' over `std::string &&take(std::string &)' made t the bytes of s; the move constructor takes it) ... but `std::move(q)' NAMES AN OBJECT and is no temporary to elide ([basic.lval]: an xvalue, not a prvalue): elided, `auto r = std::move(q)' made r the bytes of q, both unique_ptrs held the pointer and both freed it
        ->  ( B = base(QB9, _), memberchk(constexpr, QB9), nb_getval('$cpp_in_lib', no), catch(( cpp_eval_effect(E0, [], _, AV9), AV9 = obj(_), cpp_eval_init_term(AV9, IV9) ), _, fail) -> cpp_note_local_agg(N, T, IV9) ; true ),   % a constexpr object of a call's value, for the evaluator (1.6.214)
            cpp_temp_elide(E0, E1), Pieces = [declaration(L, Sto, B, [var(N, T, E1)])|P1]
        ;   cpp_init_ctor(I, C, Args, CName), '$cpp_consteval'(CName)   % A CONSTEVAL CONSTRUCTOR runs at compile time (0.112): the object's value is the local's initializer
        ->  cpp_fill_defaults(CName, Args, Args0), cpp_ref_args_of(CName, Args0, Args1),
            ( catch(cpp_eval_construct(T, CName, Args1, AV), _, fail), cpp_eval_init_term(AV, IV) -> ( B = base(QC, _), memberchk(constexpr, QC) -> cpp_note_constexpr_object(N, T, CName, Args1) ; true ), Pieces = [declaration(L, Sto, B, [var(N, T, IV)])|P1] ; cpp_consteval_refuse(L, CName, CName, '$construct'(T, Args1)) )
        ;   cpp_ambig_to(T, cpp_init_ctor(I, C, Args, CName))
        ->  cpp_fill_defaults(CName, Args, Args0), cpp_ref_args_of(CName, Args0, Args1),
            nb_setval('$cpp_ice_asked', no), ( B = base(QB, _), memberchk(constexpr, QB) -> cpp_note_constexpr_object(N, T, CName, Args1) ; true ),   % a constexpr object's value for the evaluator (0.257)
            cpp_copies(call(id(CName), [addr(id(N))|Args1]), Call),   % THE COPY PASS ON A LOCAL'S CONSTRUCTOR CALL (0.112), as a temporary's has had it since 0.83: `H h(v, pred)' over `H(V x, P q)' with V a ref_view handed the vector itself to the ref_view parameter, where its converting constructor template is meant -- LLVM refused the store
            (   nb_getval('$cpp_ice_asked', yes), nb_getval('$cpp_in_lib', no), catch(cpp_with_ce(cpp_eval_construct(T, CName, Args1, AVc)), _, fail), cpp_eval_init_term(AVc, IVc) -> Pieces = [declaration(L, Sto, B, [var(N, T, IVc)])|P1]   % one whose constructor asks whether the evaluation is a constant's (1.6.218): the value is that evaluation's
            ;   I == init([]), cpp_value_zeroes(C)   % `T t{}' VALUE-INITIALIZES ([dcl.init.list]/3.5; 0.127): zeroed before a constructor that is not user-provided
            ->  Pieces = [declaration(L, Sto, B, [var(N, T, none)])|Zs], cpp_zero_stmts(L, T, id(N), Zs, [expr(L, Call)|P1])
            ;   Pieces = [declaration(L, Sto, B, [var(N, T, none)]), expr(L, Call)|P1] )
        ;   I == init([]), cpp_trivial_default(C), cpp_value_zeroes(C) -> Pieces = [declaration(L, Sto, B, [var(N, T, none)])|Zs], cpp_zero_stmts(L, T, id(N), Zs, P1)   % `S s{};' of a defaulted default constructor beside others: its bytes zero (1.6.214)
        ;   Args == [], cpp_trivial_default(C) -> Pieces = [declaration(L, Sto, B, [var(N, T, none)])|P1]        % nothing to construct
        ;   Args = [E], cpp_class_of_type_of(E, C), \+ cpp_dtor(C, _) -> Pieces = [declaration(L, Sto, B, [var(N, T, E)])|P1]   % the implicit copy, bitwise
        ;   cpp_no_init_ctor(L, I, T, C, Args, NA) )
    ;   cpp_trace(plain_init(N, T, I)), ( compound(I), atom(N), ck_sub_term(id(N1), I), N1 == N -> ccl_declare(N, T) ; true ),   % in scope in its own initializer (1.6.214; [basic.scope.pdecl]/1): `N b = { &b, sizeof b };' narrowed a size that no type gave
        cpp_list_sans_empty(keep, T, I, Il), cpp_plain_init(Il, T, I0), cpp_expr(Ctx, I0, I0wa), ( cpp_sliced(T, I0wa, I0w) -> true ; I0w = I0wa ), cpp_enum_written_call(T0, ( cpp_direct_null_bool(I, T) -> true ; cpp_value_init_braces(I) -> true ; I = init([item([], _)]), \+ cpp_copy_listed(N, L) -> cpp_enum_list_call(cpp_init_int_ptr(N, T, I0w)) ; cpp_enum_raw_call(I0, cpp_init_int_ptr(N, T, I0w)) )), ( cpp_copy_listed(N, L) -> cpp_braced_narrow(I, T, I0w) ; cpp_narrow_direct(cpp_braced_narrow(I, T, I0w)) ), cpp_plain_copy_check(T, I0w), cpp_enum_written_call(T0, cpp_raw_items_call(I0, cpp_init_convs(T, I0w, I00))), cpp_init_conv_to(I, N, L, I00, T, I10), cpp_static_value_check(Sto, I, N, L, T, I10), ccl_declare(N, T), cpp_note_const(B, N, T, I10, I1),   % a scalar from a class value: its conversion operator
        cpp_ref_init_check(T, I0), cpp_ref_call_value_check(T, I0w),
        ( cpp_binds_const_lvalue(T, I1) -> cpp_refuse(L, binds_const(N)) ; true ),
        (   cpp_class_of_type(T, C0), cpp_dtor(C0, _), ( cpp_lvalue(I1) -> CpX = I1, CpK = ref ; I1 = move(CpX), cpp_lvalue(CpX) -> CpK = rref ; cpp_xvalue_arg(I1, CpX) -> CpK = rref )   % two owners of one buffer, but by the class's own copy or
        ->  ( Sto \== extern, catch(cpp_class_of_type_of(CpX, C0c), _, fail), C0c == C0, cpp_copy_ctor(C0, _) -> cpp_copied_value(C0, CpK, CpX, I1c)                                    % its implicit one, each member by its own (1.6.196; [class.copy.ctor]/14): `struct Ag { M m; int k = 4; }; Ag h = g;'
            ; CpK == rref, nb_getval('$cpp_in_lib', no), catch(cpp_class_of_type_of(CpX, C0d), _, fail), C0d == C0, \+ cpp_lib_class(C0), catch(cpp_holds_owners(base([], [typedef(C0)])), _, fail) -> I1c = I1   % one that holds an owner is moved whole (cpp_deep_copied/1)
            ; cpp_dtor(C0, _) -> cpp_refuse(L, copy_of_a_class_with_destructor(C0)) ; I1c = I1 )
        ;   I1c = I1 ),
        (   cpp_ref_ext_pieces(L, Sto, B, N, T, I1c, P1, Pieces) -> true
        ;   ( cpp_class_of_type(T, C1), cpp_dtor(C1, _) -> cpp_temp_elide(I1c, I2) ; Sto == static, cpp_static_constant(none, static, N, T, I1c, I2) -> true ; I2 = I1c ),   % a temporary of a class without constructors -- a closure built member by member -- IS the local ([class.copy.elision]), destroyed once, by the local's defer
            (   Sto == static, I2 = init(_), ccl_resolve_type(T, base(_, [R3])), compound(R3), functor(R3, K3, 2), memberchk(K3, [struct, union]),
                \+ ( cpp_class_of_type(T, C3), cpp_elem_made(C3) ), cpp_runtime_items(none, T, I2)   % A PLAIN RECORD'S BRACED LIST OF RUN-TIME ITEMS (1.6.157), the record a compound literal: `static O s = { f(), 5, 2 };' was `not lowered yet: expr(init(...))'
            ->  cpp_once_guard(B, T, L, N, G, GT, Acq, Rel, Abort),   % a thread's too, under its own guard (1.6.193)
                Pieces = [declaration(L, static, B, [var(N, T, none)]), declaration(L, static, GT, [var(G, GT, none)]), if(L, Acq, block([Abort, expr(L, assign('=', id(N), compound_lit(T, I2))), Rel]), none)|P1]
            ;   Sto == static, cpp_class_of_type(T, C4), \+ cpp_has_ctors(C4), I2 \== none, ( I2 = init(_) -> cpp_dtor(C4, _), cpp_runtime_init(I2) ; cpp_runtime_init(I2) )   % A CLASS WITH NO CONSTRUCTOR GIVEN A VALUE THAT THE RUN TIME MAKES (1.6.196; [stmt.dcl]/3): `static S a = mk(4);' over a class of a destructor alone was `not lowered yet: global_init(call(...))'; made under the guard where it stands, and destroyed at exit
            ->  cpp_once_guard(B, T, L, N, G, GT, Acq, Rel, Abort), ( I2 = init(_) -> cpp_member_from(T, id(N), I2, L, Bs, []) ; Bs = [expr(L, born(id(N), I2))] ),
                ( cpp_dtor(C4, DN4) -> cpp_once_atexit(B, T, L, N, DN4, R4), Reg4 = [R4, Rel] ; Reg4 = [Rel] ), append([Abort|Bs], Reg4, Once4),
                Pieces = [declaration(L, static, B, [var(N, T, none)]), declaration(L, static, GT, [var(G, GT, none)]), if(L, Acq, block(Once4), none)|P1]
            ;   Sto == static, ( cpp_thread_local_q(T) ; cpp_thread_local_q(B) ), \+ cpp_class_of_type(T, _), \+ ccl_resolve_type(T, arr(_, _)), \+ T = ref(_, _), \+ T = rref(_, _),
                cpp_runtime_init(I2)   % A THREAD'S STATIC SCALAR WITH A RUN-TIME INITIALIZER ([stmt.dcl]/3, [basic.stc.thread]; 1.6.172): zero, then given its value the first time its thread passes the declaration, under a guard that is the thread's own byte, set after the value -- an initializer that throws leaves it clear, and no lock is needed; `static thread_local int x = f();' was refused, `global_init(call(id(f), []))'
            ->  atom_concat('$tguard.', N, G), GT = base([thread_local], [char]), ccl_declare(G, GT),
                Pieces = [declaration(L, static, B, [var(N, T, none)]), declaration(L, static, GT, [var(G, GT, none)]), if(L, not(id(G)), block([expr(L, assign('=', id(N), I2)), expr(L, assign('=', id(G), int(1)))]), none)|P1]
            ;   Sto == static, \+ cpp_class_of_type(T, _), \+ ccl_resolve_type(T, arr(_, _)), \+ T = ref(_, _), \+ T = rref(_, _), \+ cpp_thread_local_q(T), \+ cpp_thread_local_q(B),
                cpp_runtime_items(none, T, I2)   % A FUNCTION-LOCAL STATIC SCALAR WITH A RUN-TIME INITIALIZER ([stmt.dcl]/3; 0.201): zero, then given its value the first time control passes its declaration, under the Itanium guard, aborted where the initializer throws -- `static int x = f();' was refused, `global_init(call(id(f), []))'
            ->  cpp_static_guard(L, N, G, GT, Acq, Rel), cpp_guard_abort(L, G, GT, Abort),
                Pieces = [declaration(L, static, B, [var(N, T, none)]), declaration(L, static, GT, [var(G, GT, none)]), if(L, Acq, block([Abort, expr(L, assign('=', id(N), I2)), Rel]), none)|P1]
            ;   Sto == static, I2 = init(_), ccl_resolve_type(T, arr(_, _)), cpp_runtime_items(none, T, I2)   % AN ARRAY WHOSE ITEMS THE RUN TIME MAKES (1.6.214; [stmt.dcl]/3): `static int a[2] = {two(), i};' was `not lowered yet: global_init(call(...))'; its elements given their items the first time control passes the declaration, under its guard, the elements past them zero
            ->  cpp_once_guard(B, T, L, N, G, GT, Acq, Rel, Abort), cpp_member_from(T, id(N), I2, L, Bs, []), append([Abort|Bs], [Rel], Once5),
                Pieces = [declaration(L, static, B, [var(N, T, none)]), declaration(L, static, GT, [var(G, GT, none)]), if(L, Acq, block(Once5), none)|P1]
            ;   Pieces = [declaration(L, Sto, B, [var(N, T, I2)])|P1] ) ) ),
    ( Sto \== static, Sto \== extern, cpp_class_of_type(T, C2), cpp_dtor(C2, DName) -> cpp_check_access(Ctx, C2, '$dtor'), cpp_scope_end(L, N, LE), P1 = [defer(L, [], block([expr(LE, call(id(DName), [addr(id(N))]))]))|P2] ; P1 = P2 ),   % THE DESTRUCTOR'S ACCESS where a local of the class ends (0.127; [class.dtor]/15)
    cpp_decl_pieces(Ctx, L, Sto, B, Vs, P2).
%% ... and a return's value for a scalar result (1.6.25): `return q;' in a function whose result is `long'
%% a class that may convert to another one: a conversion function of its own, or a base's (1.6.152); a class that a constructor
%% may make of any value: a constructor template, or a constructor whose parameters are not plain ones (an ellipsis); one of a
%% parameter of another class makes it of a D through a second user conversion, which a reference's initialization takes not
cpp_class_converts_any(D) :- cpp_class(D, cls(B, _, _, _, _, _)), B \== none, !.   % a base, whose conversion may make it; D's own to C or to a class derived from C is the clause above's (1.6.152). Until 1.6.155 it asked `Bs \== []' of the base's field, which is `none' where there is no base, so every class was taken as converting, and `const C &r = d;' over `operator int()' bound d's bytes
cpp_class_converts_any(D) :- catch('$cpp_mt'(D, operator(conv(_)), _, _), _, fail), !.   % ... and a conversion template, which conv_result does not ask
cpp_class_ctor_any(C) :- catch('$cpp_mt'(C, ctor, _, _), _, fail), !.
cpp_class_ctor_any(C) :- cpp_class(C, cls(_, _, Ms, _, _, _)), member(ctor(_, Qs, Ps, _, _), Ms), ( is_list(Qs), memberchk(ctor_va, Qs) -> true ; \+ ( is_list(Ps), forall(member(P, Ps), ( P = param(_, _) ; P = param(_, _, _) )) ) ), !.
%% a scalar's initializer converted (1.6.196; [over.match.conv]/1.1): `int n(x);' and `int n{x};' are direct-initializations, which an
%% explicit conversion function serves, `int n = x;' and `int n = {x};' copies, which it does not -- the first two were `no viable
%% conversion from 'X' to 'int''
cpp_init_conv_to(_, _, L, I0, T, I1) :- nb_getval('$cpp_in_lib', no), cpp_overload_marker(I0), !, ( cpp_conv_to(I0, T, I1), I1 \== I0, \+ cpp_set_ret_other(I1, T) -> true ; cpp_set_misfit(I0, T, W) -> cpp_refuse(L, W) ; cpp_conv_to(I0, T, I1) ).   % a set of functions, a class's among them, that has none of the type (1.6.214)
cpp_init_conv_to(I, N, L, I0, T, I1) :- nb_getval('$cpp_in_lib', no), ( I = ctor([_]) -> true ; I = init([item([], _)]), ccl_brinit(N, L, dir) ), !, cpp_conv_to(explicit, I0, T, I1).
cpp_init_conv_to(_, _, _, I0, T, I1) :- cpp_conv_to(I0, T, I1).
%% THE PIECES OF A REFERENCE'S DECLARATION WHOSE INITIALIZER MAKES THE OBJECT THAT IT NAMES, which lives as long as the reference (a predicate of its own since 1.6.279: the clause that holds
%% it was past a page of cocolog's store, cocolint's Z1)
cpp_ref_ext_pieces(L, Sto, B, N, T, I1c, P1, Pieces) :- Sto \== static, Sto \== extern,
    (   cpp_cond_exts(T, I1c, Es)   % ... AND EACH THAT AN ARM OF ITS CONDITIONAL MAKES (1.6.274, cpp_cond_exts/3), by its flag
    ->  cpp_scope_end(L, N, LX), cpp_temp_decls(Es, EDs), findall(defer(L, [], block([ES])), ( member(Et, Es), cpp_temp_dtor(Et, ES0), ( ES0 = expr(_, EC) -> ES = expr(LX, EC) ; ES = ES0 ) ), EFs),
        append([EDs, EFs, [declaration(L, Sto, B, [var(N, T, I1c)])|P1]], Pieces)
    ;   cpp_member_ext(T, I1c, X, XT, XD, Pre, I3)   % ... AND ONE WHOSE MEMBER IT BINDS (1.6.149; [class.temporary]/6.1): `const int &r = lit(7).v;', the call's value a temporary of the statement since 1.6.149 (cpp_prvalue_temp/5), lives as long as the reference, its slot the scope's
    ->  ccl_declare(X, XT), cpp_scope_end(L, N, LX),
        append([declaration(L, none, XT, [var(X, XT, none)])|Pre], [defer(L, [], block([expr(LX, call(id(XD), [addr(id(X))]))])), declaration(L, Sto, B, [var(N, T, I3)])|P1], Pieces)   % (its destructor waits from its construction on, 1.6.242: a constructor that threw left no object, and the destructor ran over its bytes, with no word)
    ;   cpp_ext_temp(T, I1c, X, XT, XD)   % A TEMPORARY BOUND TO A NAMED REFERENCE LIVES AS LONG AS THE REFERENCE ([class.temporary]/6; 0.112): it is a hidden local `$ext_K', the prvalue elided into it, destroyed by a defer at the scope's end where the statement's end had destroyed it (`const Tag &a = Tag(1)' dangled) or nothing had (`Tag &&b = make(2)')
    ->  cpp_temp_elide(I1c, I2), ccl_declare(X, XT),
        Pieces = [declaration(L, none, XT, [var(X, XT, I2)])|P0],
        ( XD \== none -> cpp_scope_end(L, N, LX), P0 = [defer(L, [], block([expr(LX, call(id(XD), [addr(id(X))]))])), declaration(L, Sto, B, [var(N, T, id(X))])|P1] ; P0 = [declaration(L, Sto, B, [var(N, T, id(X))])|P1] ) ), !.
%% ... a static's that nothing converts in an initialization's words (1.6.214): `static long k(s);' was an assignment's, `assigning to 'long' from incompatible type 'S''
cpp_static_value_check(static, I, N, L, T, X) :- nb_getval('$cpp_in_lib', no), nonvar(X), X \= init(_), catch(( cpp_braced_scalar_type(T), cpp_value_other(T, X, _) ), _, fail), !,
    ( ( I = ctor([_]) ; I = init([item([], _)]), ccl_brinit(N, L, dir) ) -> K = direct ; K = copy ), cpp_value_from(K, T, X, _).
cpp_static_value_check(_, _, _, _, _, _).
%% a static local's walked initializer, or what its value's conversion function to the class gives (1.6.196; cpp_copy_init_conv/5)
cpp_static_conv(_, _, _, C, E0, E) :- nonvar(E0), cpp_class_of_type_of(E0, C), !, E = E0.
cpp_static_conv(Ctx, I, T, C, _, E) :- nb_getval('$cpp_in_lib', no), ( I = '$cpp_walked'(A) -> F = copy ; ( I = ctor([X]) ; I = init([item([], X)]) ), X \= init(_), cpp_quiet_type(Ctx, X, _, AT), ccl_unref(AT, AT1), cpp_rec_tag(AT1, _), cpp_expr(Ctx, X, A), F = I ), cpp_copy_init_conv(F, T, C, [A], [E]), E \== A.
%% the temporary that a reference to a class takes of a value of no class, by the initializer's form: `= E' and `(E)' a value of a
%% scalar, a pointer, an array, a function or a null pointer that a converting constructor takes, `{E}' and `= {...}' a list
cpp_class_ref_temp(Ctx, T0, I0, X, I) :- cpp_maybe_ref(T0), catch(( cpp_type(T0, T1), ccl_resolve_type(T1, RT0), ( RT0 = rref(_, X) ; RT0 = ref(_, X), cpp_type_const(X) ), cpp_class_of_type(X, C), atom(C), cpp_class(C, _) ), _, fail),
    ( ( I0 = ctor([E]) ; I0 = init([item([], E)]) ) -> true ; I0 = init(_) -> E = none ; E = I0 ),
    ( E == none -> I = I0 ; E \= init(_), cpp_class_ref_scalar(Ctx, C, E), ( I0 = init(_) -> I = I0 ; I = E ) ).
cpp_class_ref_scalar(Ctx, C, E) :- catch(( cpp_quiet_type(Ctx, E, A, AT0), ccl_unref(AT0, AT),
        ( cpp_rec_tag(AT, D) -> D \== C, \+ cpp_derives(D, C), \+ catch(cpp_conv_result(D, base([], [typedef(C)]), _), _, fail) ; true ), cpp_converting_ctor(C, A) ), _, fail).   % ... and a value of another class that a constructor template takes: a closure for a `const std::function<int(int)> &'
cpp_maybe_ref(T) :- nonvar(T), ( T = ref(_, _) ; T = rref(_, _) ; T = base(_, [S]), nonvar(S), ( S = typedef(_) ; S = decltype(_) ) ), !.
%% the items of an aggregate's list that a reference member of class type binds, each a prvalue of a class, taken out as locals (1.6.196)
cpp_agg_ref_items(Ctx, T0, Items, Items1, Ts) :- \+ ( member(item(Ds, _), Items), Ds \== [] ), catch(( cpp_type(T0, T), cpp_agg_ref_members(T, Ms) ), _, fail), member(member(MT0, _, _), Ms), ( MT0 = ref(_, _) ; MT0 = rref(_, _) ), !,
    cpp_agg_ref_items_(Ms, Items, Ctx, Items1, Ts).
cpp_agg_ref_members(T, Ms) :- cpp_class_of_type(T, C), !, cpp_aggregate_class(C), cpp_class_l(C, cls(none, Ms0, _, _, _)), ccl_initialized_members(Ms0, Ms).   % an unnamed bit-field is no element ([dcl.init.aggr]/2; 1.6.196)
cpp_agg_ref_members(T, Ms) :- ccl_resolve_type(T, base(_, [struct(_, Ms0)])), is_list(Ms0), ccl_initialized_members(Ms0, Ms).
cpp_agg_ref_items_([member(MT, _, _)|Ms], [item([], E)|Is], Ctx, [item([], id(R))|Js], [R-(X-E)|Ts]) :- ( MT = ref(_, X) ; MT = rref(_, X) ), E \= init(_), E \= id(_),
    cpp_ref_init_check(MT, E), cpp_quiet_type(Ctx, E, A, AT), AT \= ref(_, _), AT \= rref(_, _), cpp_rec_tag(X, C), cpp_rec_tag(AT, C), \+ cpp_arg_lvalue(A), \+ cpp_xvalue_object(A), !,
    ccl_gensym('$rt', R), cpp_agg_ref_items_(Ms, Is, Ctx, Js, Ts).
cpp_agg_ref_items_([_|Ms], [I|Is], Ctx, [I|Js], Ts) :- \+ cpp_term_calls(I), !, cpp_agg_ref_items_(Ms, Is, Ctx, Js, Ts).
cpp_agg_ref_items_(_, Is, _, Is, []).
cpp_ext_items(_, _, [], Ps, Ps).
cpp_ext_items(Ctx, L, [R-(X-E)|Ts], Ps, P) :- cpp_decl_pieces(Ctx, L, none, X, [var(R, X, E)], P0), append(P0, P1, Ps), cpp_ext_items(Ctx, L, Ts, P1, P).
%% an expression walked for its type alone, and the walked form: no temporary of the walk stays with the statement
cpp_quiet_type(Ctx, E, A, T) :- ccl_global('$cpp_temps', Ts, none), ( catch(( cpp_unevaluated(cpp_expr(Ctx, E, A)), cpp_arg_type(A, T) ), _, fail) -> G = true ; G = fail ),
    ( Ts == none -> true ; nb_setval('$cpp_temps', Ts) ), G, T \== unknown, !.
cpp_term_calls(T) :- compound(T), ( functor(T, F, N), memberchk(F/N, [call/2, assign/3, preinc/1, predec/1, postinc/1, postdec/1, new/3, stmt_expr/1]) -> true ; T =.. [_|As], member(A, As), cpp_term_calls(A) ), !.
%% ... or a deleted constructor takes it, `const N &w = 1.5;' over `N(double) = delete' (1.6.214, cpp_del_conv/4)
cpp_ref_del_conv(Ctx, T0, I0, with_notes(W, Ns)) :- ( I0 = ctor([E0]) -> true ; I0 \= ctor(_), I0 \= init(_), E0 = I0 ), catch(( cpp_type(T0, T), cpp_quiet_type(Ctx, E0, E, _), cpp_del_conv(T, E, W, Ns) ), _, fail), !.
%% ... AND NONE THAT TAKES IT IS clang++'s `reference to type 'const A' could not bind to an lvalue of type 'const char[2]'', a plain
%% struct's too: the reference was bound to the value's bytes (1.6.196)
cpp_class_ref_misfit(Ctx, T0, I0, W) :- cpp_maybe_ref(T0), catch(( cpp_type(T0, T1), ccl_resolve_type(T1, RT0), ( RT0 = rref(_, X) ; RT0 = ref(_, X), cpp_type_const(X) ), cpp_rec_tag(X, _),
            ( I0 = ctor([E]) -> true ; I0 \= ctor(_), I0 \= init(_), E = I0 ), E \= init(_), cpp_quiet_type(Ctx, E, A, AT0), ccl_unref(AT0, AT),
            \+ cpp_rec_tag(AT, _), \+ cpp_class_of_type(AT, _), \+ ( cpp_class_of_type(X, C), ( cpp_class_ctor_any(C) ; cpp_converting_ctor(C, A) ) ), \+ ccl_void_typed(AT), ir_type_aka(X, RS), cpp_arg_words(A, AS) ), _, fail),
    ( ( cpp_arg_lvalue(A) ; cpp_string_literal(A, _) ) -> W = ref_lvalue_bind(RS, AS) ; W = ref_rvalue_bind(RS, AS) ).
%% A CONVERSION FUNCTION OF D TO A CLASS E DERIVED FROM C (1.6.152; [dcl.init.ref]/5.4.1, [over.match.ref]): `const C &r = d;' over
%% `operator E()' binds the C of an E temporary, `E(d)'; it bound d's bytes
cpp_conv_to_derived(D, C, E) :- cpp_class(D, cls(_, _, Ms, _, _, _)), member(method(_, _, _, operator(conv(T)), _, _, _), Ms),
    catch(( ccl_resolve_type(T, T1), cpp_conv_result_type(T1, T2), cpp_class_of_type(T2, E) ), _, fail), atom(E), E \== C, cpp_derives(E, C), !.
%% a constructor of C, not explicit, that takes one argument of the record D, a class's or a plain struct's
cpp_ctor_takes_rec(C, D) :- cpp_ctor_takes_class(C, D), !.
cpp_ctor_takes_rec(C, D) :- cpp_class(C, cls(_, _, Ms, _, _, _)), member(ctor(_, Qs, Ps, _, _), Ms), \+ cpp_is_explicit(C, Qs), cpp_arity_fits(Ps, 1),
    Ps = [P|_], ( P = param(PT0, _) ; P = param(PT0, _, _) ), catch(cpp_in_class(C, cpp_param_ref(PT0, PT1)), _, fail), ccl_unref(PT1, PT2), cpp_rec_tag(PT2, E), E == D, !.
%% a record's name: a class's, or a plain struct's or union's tag
cpp_rec_tag(T, C) :- cpp_class_of_type(T, C), !.
cpp_rec_tag(T, C) :- catch(ccl_resolve_type(T, base(_, Sp)), _, fail), ( memberchk(struct(C, _), Sp) ; memberchk(union(C, _), Sp) ), atom(C), !.
cpp_return_int_ptr(E) :- ( nb_current('$cpp_ret', Ret), Ret \== none, \+ Ret = ref(_, _), \+ Ret = rref(_, _), \+ cpp_class_of_type(Ret, _) -> ( cpp_fsig_now(fsig(_, _, _, R4, _, _, _, _)) -> true ; R4 = none ), cpp_enum_written_call(R4, cpp_int_ptr_check(returning, Ret, E)) ; true ).   % the result as the signature writes it (1.6.121)
%% ... a scalar's initializer of a pointer for an integer, or of an integer for a pointer (1.6.24, cpp_int_ptr_check/3)
cpp_value_init_braces(I) :- ( I == ctor([]) ; I == init([]) ), !.   % `U u{};' and `U u = {};' are a value-initialization, its zero no integer's (1.6.106)
cpp_init_int_ptr(N, T, E) :- ( atom(N), \+ T = ref(_, _), \+ T = rref(_, _), \+ cpp_class_of_type(T, _) -> nb_setval('$cpp_init_var', N), cpp_int_ptr_check(initializing, T, E), nb_setval('$cpp_init_var', none) ; true ).
%% a scalar's initializer in parentheses that is a braced list ([dcl.init.general]/16.1; 1.6.196): `C c({5});', `C({5})', `int n({1});'
cpp_paren_list_scalar(T) :- nb_getval('$cpp_in_lib', no), \+ cpp_class_of_type(T, _), catch(cpp_braced_scalar_type(T), _, fail), catch(ccl_resolve_type(T, RT), _, fail), ( ccl_is_arith(RT) ; RT = ptr(_, _) ; cpp_enum_place(RT, _) ), !, ir_type_aka(T, TS), cpp_refuse_prog(scalar_paren_list(TS)).
%% `E e = {5};' IS A COPY-LIST-INITIALIZATION, WHICH NO INTEGER GIVES AN ENUMERATION ([dcl.init.list]/3.8 takes the direct form alone, `E e{5};';
%% 1.6.196): the read gives both one tree and notes which each name's is (ccl_brinit/3); a return's, an argument's and an item's braces are
%% copies too. Each was taken as the direct form is
cpp_copy_listed(N, L0) :- nb_getval('$cpp_in_lib', no), ( integer(L0) -> L = L0 ; nb_current('$cpp_item_line', L) ), catch(ccl_brinit(N, L, K), _, fail), K == eq.
%% a bool directly initialized from `nullptr', `bool b(nullptr);' or `bool b{nullptr};', is false ([conv.bool]/1: direct-initialization
%% alone takes it; 1.6.74)
cpp_direct_null_bool(I, T) :- compound(I), ( I = ctor([X]) ; I = init([item([], X)]) ), X == nullptr, catch(ccl_resolve_type(T, base(_, S)), _, fail), is_list(S), memberchk(bool, S), !.
cpp_self_path(scoped(P, N0), N) :- N0 == N, !, cpp_ns_only(P).
cpp_self_path(X, N) :- compound(X), arg(_, X, A), cpp_self_path(A, N), !.
%% ... OR WITH THE NAME DECLARED FIRST, AS THE LANGUAGE HAS IT (1.6.214; [basic.scope.pdecl]/1): `int f = u::f(3);' over a using-declaration in u and
%% `long f = u::f(sizeof f);' were `not lowered yet: call(global_fn(f))'; the path's call chooses among the functions beside a local of the name, a reference's
%% as an object's (1.6.218): `const int &f = u::f(3);'
cpp_self_declared(I, Ctx, N, T0, I1) :- once(( ck_sub_term(C, I), compound(C), C = call(scoped(P, N0), _), N0 == N, cpp_ns_only(P) )), ( I = ctor([X]) -> true ; I = init([item([], X)]) -> true ; I \= ctor(_), I \= init(_), X = I ), X \= init(_),
    \+ cpp_has_auto(T0), ( catch(cpp_ns_key(P, N, K), _, fail) -> true ; K = N ), ( cpp_fn_template(K) -> true ; cpp_plain_fns(K, several) ), \+ ( catch(ccl_gdeclared(K, KT), _, fail), \+ catch(ccl_resolve_type(KT, fn(_, _, _)), _, fail) ),
    catch(cpp_type(T0, T), _, fail), ccl_declare(N, T), catch(cpp_expr(Ctx, X, Y), error(not_lowered(W), H), ( cpp_ambig_word(W), throw(error(not_lowered(W), H)) )), \+ ( ck_sub_term(G, Y), G == global_fn(N) ),
    ( I = ctor(_) -> I1 = ctor(['$cpp_walked'(Y)]) ; I = init(_) -> I1 = init([item([], '$cpp_walked'(Y))]) ; I1 = '$cpp_walked'(Y) ).
cpp_ambig_word(W) :- compound(W), ( W = with_notes(W1, _) -> cpp_ambig_word(W1) ; functor(W, F, _), sub_atom(F, 0, _, _, ambiguous) ), !.
cpp_self_init(X, _, _, X) :- \+ compound(X), !.
cpp_self_init(scoped(P, N0), Ctx, N, E) :- N0 == N, cpp_ns_only(P), !, ccl_scope_push, ccl_declare(N, base([], [int])), ( catch(cpp_expr(Ctx, scoped(P, N), E0), Err, ( ccl_scope_pop, throw(Err) )) -> E = E0 ; E = scoped(P, N) ), ccl_scope_pop.
cpp_self_init(X, Ctx, N, Y) :- X =.. [F|As], findall(A1, ( member(A, As), once(cpp_self_init(A, Ctx, N, A1)) ), Bs), Y =.. [F|Bs].
%% does an initializer call, by a path, a function template or one of several functions of the declared name N, which it names in no other way? One function alone
%% is the road's below, `global_fn'
cpp_self_calls(I, Ctx, N) :- ck_sub_term(C, I), compound(C), C = call(scoped(P, N0), _), N0 == N, cpp_self_init(scoped(P, N), Ctx, N, global_fn(_)), !,
    ( cpp_fn_template(N) -> true ; cpp_plain_fns(N, several) ), \+ ( ck_sub_term(X, I), compound(X), cpp_self_not(X, N) ).
cpp_self_not(id(N0), N) :- N0 == N, !.
cpp_self_not(scoped(P, N0), N) :- N0 == N, cpp_ns_only(P), \+ cpp_self_has(P, N), !.
cpp_self_not(call(scoped(_, N0), As), N) :- N0 == N, cpp_self_open(N, As).
%% ... is the function of the bare name the one of the path's namespace? Another scope's would be called, with no word
cpp_self_has(P, N) :- findall(S, ( member(S, P), atom(S), S \== global ), NP),
    (   NP == [] -> \+ catch('$cpp_type_ns'(N, _), _, fail)
    ;   catch('$cpp_type_ns'(N, NP), _, fail) -> true
    ;   catch('$cpp_ns_alias'(Al), _, fail), member(S1, NP), memberchk(S1, Al) -> true
    ;   catch('$cpp_own_ns_full'(N, FP), _, fail), last(NP, S2), memberchk(S2, FP) ), !.
%% ... and one plain function beside a template of as many parameters whose result or default argument is a type by a path, `typename T::type', stays the one that
%% is called: the choice does not ask whether that type is there
cpp_self_open(N, As) :- cpp_plain_fns(N, one), length(As, K), cpp_template(N, TPs, Item), cpp_fn_item(Item, function(_, _, R, _, Ps, _, _)), length(Ps, K), ck_sub_term(X, s(TPs, R)), compound(X), functor(X, scoped, _), !.
%% the plain functions of a name: none, one or several. One definition beside declarations of its parameters is one function, whose types a declaration may say by
%% other names, `int f(EE);' of a typedef; a declaration's default argument asks the choice
cpp_plain_fns(F, How) :- findall(D-Ps, catch('$cpp_fn'(F, _, Ps, D, _), _, fail), Fs),
    (   Fs == [] -> How = none
    ;   ( Fs = [_] -> true ; findall(Ps0, member(yes-Ps0, Fs), [Ps1]), \+ ( member(no-Ps2, Fs), \+ cpp_plain_same(Ps2, Ps1) ) ) -> How = one
    ;   How = several ).
cpp_plain_same([], []).
cpp_plain_same([param(T, _)|Ps], [Q|Qs]) :- arg(1, Q, U), catch(( cpp_plain_type(T, K), cpp_plain_type(U, K1) ), _, fail), K == K1, cpp_plain_same(Ps, Qs).
cpp_plain_type(ref(_, T), ref(K)) :- !, cpp_plain_type(T, K).
cpp_plain_type(rref(_, T), rref(K)) :- !, cpp_plain_type(T, K).
cpp_plain_type(T, K) :- cpp_type(T, T1), ccl_type_canon(T1, K).
cpp_self_walk(ctor(Xs), Ctx, N, ctor(Ys)) :- is_list(Xs), !, findall(Y, ( member(X, Xs), once(cpp_self_walk_(X, Ctx, N, Y)) ), Ys).
cpp_self_walk(init(Is), Ctx, N, init(Js)) :- is_list(Is), !, findall(J, ( member(I, Is), ( I = item(D, X) -> once(cpp_self_walk_(X, Ctx, N, Y)), J = item(D, Y) ; J = I ) ), Js).
cpp_self_walk(X, Ctx, N, Y) :- cpp_self_walk_(X, Ctx, N, Y).
cpp_self_walk_(X, Ctx, N, '$cpp_walked'(Y)) :- X \= init(_), cpp_self_path(X, N), !, cpp_expr(Ctx, X, Y0), cpp_self_global(Y0, N, Y).
cpp_self_walk_(X, _, _, X).
%% ... what the walk still names by the bare name is the one function that the call chose, no local (cpp_global_callee/2)
cpp_self_global(id(N0), N, global_fn(N)) :- N0 == N, !.
cpp_self_global(X, N, Y) :- compound(X), !, X =.. [F|As], findall(B, ( member(A, As), cpp_self_global(A, N, B) ), Bs), Y =.. [F|Bs].
cpp_self_global(X, _, X).
%% a declaration's written type that names `std::initializer_list' (0.206): its template-id, or an instance's name, the `auto' road's
%% A REFERENCE BOUND TO A BRACED LIST ([dcl.init.list]/3.9, /3.10; 1.6.214): a list of one item whose type is the referent's or a class
%% derived from it is that item; any other is a temporary of the referent, list-initialized, as `T{items}' is: `const L &r = {5};' over a
%% class with an initializer-list constructor called the one over an int, `const K &k = {1, 2};' was `not lowered yet: expr(init(...))', and at
%% file scope and of a static the item was bound as the object, `integer/byte constant must have integer/byte type'
cpp_ref_braced(T0, init(Items), E) :- is_list(Items), \+ ( member(item(D, _), Items), D \== [], D \== none ), ( T0 = ref(_, X0) -> true ; T0 = rref(_, X0) ), nonvar(X0), \+ cpp_has_auto(X0),
    catch(cpp_type(X0, X1), _, fail), cpp_strip_quals(X1, _, X), findall(V, member(item(_, V), Items), Vs),
    (   cpp_class_of_type(X, C) -> \+ '$cpp_inst'(C, inst(initializer_list, _)), ( Vs = [V1], cpp_value_related(V1, C) -> E = V1 ; cpp_ref_list_temp(T0, X0), E = braced_temp(call(id(C), Vs)) )
    ;   catch(ccl_resolve_type(X, R), _, fail), ( R = arr(_, _) -> cpp_size_by_init(X, init(Items), XT) ; R = base(_, [S]), compound(S), ( S = struct(_, _) ; S = union(_, _) ), XT = X ),
        ( Vs = [V1], V1 \= init(_), catch(cpp_arg_type(V1, VT), _, fail), VT \== unknown, ccl_unref(VT, VT1), catch(ccl_resolve_type(VT1, VR), _, fail), ( VR = arr(_, _), R = arr(_, _) ; VR = base(_, S), R = base(_, S) ) -> E = V1 ; cpp_ref_list_temp(T0, X0), ( X1 = base(_, [typedef(N)]), atom(N) -> E = braced_temp(call(id(N), Vs)) ; E = compound_lit(XT, init(Items)) ) )
    ;   Vs = [V1], ( V1 = int(_) ; V1 = float(_) ; V1 \= init(_), cpp_ref_new_temp(V1) ), cpp_ref_list_temp(T0, X0), fail ).
%% ... a temporary that a non-const lvalue reference does not bind, in clang++'s words
cpp_ref_list_temp(ref(_, _), X0) :- nb_getval('$cpp_in_lib', no), cpp_elem_of_all(X0, XE), \+ cpp_ref_const_target(XE), catch(ir_type_aka(X0, A), _, fail), !, cpp_refuse_prog(ref_list_temp(A)).
cpp_ref_list_temp(_, _).
cpp_elem_of_all(arr(_, E0), E) :- !, cpp_elem_of_all(E0, E).
cpp_elem_of_all(E, E).
cpp_value_related(V, C) :- V \= init(_), catch(( cpp_class_of_type_of(V, D) -> true ; cpp_arg_type(V, VT), VT \== unknown, ccl_unref(VT, VT1), cpp_class_of_type(VT1, D) ), _, fail), ( D == C -> true ; cpp_derives(D, C) ), !.
cpp_il_written(base(_, [typedef(X)])) :- cpp_il_written_(X).
cpp_il_written_(scoped(_, X)) :- !, cpp_il_written_(X).
cpp_il_written_(tmpl(initializer_list, _)) :- !.
cpp_il_written_(X) :- atom(X), '$cpp_inst'(X, inst(initializer_list, _)), !.
%% a local static's guard, the Itanium ABI's (`$guard.N', a static of its own; `__cxa_guard_acquire' answers non-zero once,
%% `__cxa_guard_release' marks it done), and its destructor's registration with `__cxa_atexit' (the destructor itself the
%% callback, the object its argument, a null DSO handle), for both roads of a local static of class type (0.112, 0.192)
%% ... AND UNDER -fno-threadsafe-statics THE GUARD IS READ AND SET BY THE FUNCTION ITSELF (1.6.214; clang's
%% LangOptions::ThreadsafeStatics): no call of the run time's, set after the object is made; the flag was taken and the calls stayed,
%% so a program with no C++ run time met them at the link
cpp_static_guard(L, N, G, GT, not(id(G)), expr(L, assign('=', id(G), int(1)))) :- ccl_fopt(safestatics, no), !,
    atom_concat('$guard.', N, G), GT = base([], [long]), ccl_declare(G, GT).
cpp_static_guard(L, N, G, GT, call(id('__cxa_guard_acquire'), [addr(id(G))]), expr(L, call(id('__cxa_guard_release'), [addr(id(G))]))) :-
    atom_concat('$guard.', N, G), GT = base([], [long]), ccl_declare(G, GT),
    cpp_math_declared('__cxa_guard_acquire', base([], [int]), [param(ptr([], GT), g)]),
    cpp_math_declared('__cxa_guard_release', base([], [void]), [param(ptr([], GT), g)]).
%% A THREAD'S OBJECT HAS A GUARD AND A DESTRUCTION OF ITS OWN (1.6.193; [basic.stc.thread]/2, [stmt.dcl]/3): `thread_local C c;' in a body took
%% the static's guard, one for all threads, so a second thread met its own c never constructed, zero bytes, and no thread's was destroyed
%% but the last one's, at the program's end. The guard is a byte of the thread's, set after the object is made -- an initialization
%% that throws leaves it clear --, and the destructor is registered with the thread's end, `__cxa_thread_atexit' (Darwin's `_tlv_atexit')
cpp_once_thread(B, T) :- ( cpp_thread_local_q(B) ; cpp_thread_local_q(T) ), !.
cpp_once_guard(B, T, L, N, G, GT, not(id(G)), expr(L, assign('=', id(G), int(1))), block([])) :- cpp_once_thread(B, T), !,
    atom_concat('$tguard.', N, G), GT = base([thread_local], [char]), ccl_declare(G, GT).
cpp_once_guard(_, _, L, N, G, GT, Acq, Rel, Abort) :- cpp_static_guard(L, N, G, GT, Acq, Rel), cpp_guard_abort(L, G, GT, Abort).
cpp_once_atexit(_, T, L, N, _, expr(L, cast(base([], [void]), int(0)))) :- cpp_no_destroy(N, T), !.   % (1.6.196)
cpp_once_atexit(B, T, L, N, DName, expr(L, call(id(F), [cast(FT, id(DName)), cast(VP, addr(id(N)))|As]))) :- cpp_once_thread(B, T), !,
    VP = ptr([], base([], [void])), FT = ptr([], fn(base([], [void]), [param(VP, p)], false)),
    (   pp_os(OS), OS == darwin -> F = '_tlv_atexit', As = [], cpp_math_declared(F, base([], [void]), [param(FT, f), param(VP, p)])
    ;   F = '__cxa_thread_atexit', As = [addr(id('__dso_handle'))], cpp_dso_handle, cpp_math_declared(F, base([], [int]), [param(FT, f), param(VP, p), param(VP, d)]) ).
cpp_once_atexit(_, _, L, N, DName, E) :- cpp_cxa_atexit(L, N, DName, E).
cpp_dso_handle :- '$cpp_math_decl'('__dso_handle'), !.
cpp_dso_handle :- assertz('$cpp_math_decl'('__dso_handle')), CT = base([], [char]), cpp_isolated(ccl_declare('__dso_handle', CT)),   % the C runtime's, which names the program or the library that the code is in: glibc reads it at the registration
    cpp_as_lib(yes, cpp_add_instance_items([declaration(0, extern, CT, [var('__dso_handle', CT, none)])])).
cpp_cxa_atexit(L, N, DName, expr(L, call(id('__cxa_atexit'), [cast(FT, id(DName)), cast(VP, addr(id(N))), nullptr]))) :-
    VP = ptr([], base([], [void])), FT = ptr([], fn(base([], [void]), [param(VP, p)], false)),
    cpp_math_declared('__cxa_atexit', base([], [int]), [param(FT, f), param(VP, p), param(VP, d)]).
%% AN INITIALIZATION THAT THROWS IS NOT COMPLETE, AND THE NEXT PASS TRIES AGAIN ([stmt.dcl]/4; 0.201): the guard aborted by a
%% cleanup that only the unwinding runs (eh_cleanup), `__cxa_guard_abort', which the Itanium ABI has for it -- left acquired,
%% the next call of the function met libc++abi's `recursive initialization' and aborted
cpp_guard_abort(_, _, _, block([])) :- ccl_fopt(safestatics, no), !.
cpp_guard_abort(L, G, GT, eh_cleanup(L, block([expr(L, call(id('__cxa_guard_abort'), [addr(id(G))]))]))) :-
    cpp_math_declared('__cxa_guard_abort', base([], [void]), [param(ptr([], GT), g)]).
cpp_thread_local_q(T) :- compound(T), T = base(Q, _), memberchk(thread_local, Q).
%% A FORWARDING REFERENCE, `auto &&x = e' (cv-unqualified), GIVEN AN LVALUE IS `T &' ([dcl.spec.auto.general]/4,
%% [temp.deduct.call]/3; 0.132): it was `T &&' whatever e was, so `std::forward<decltype(x)>(x)' moved from an lvalue,
%% and a call that returns a reference was taken for a temporary to extend -- join_view's `auto &&__inner = [this]() ->
%% auto && { ... }();' bound a bitwise COPY of the inner vector and destroyed it at the scope's end
cpp_fwd_auto(base(Q, [auto]), I, _, T) :- memberchk(decltype_auto, Q), !, ( cpp_decltype_auto_of(I, T) -> true ; cpp_refuse(0, decltype_auto_untyped) ).   % `decltype(auto) x = e' (0.132): e's decltype, as a result's
cpp_fwd_auto(rref(Q, base(QA, [auto])), I, rref(Q, T), ref(Q, T)) :- \+ memberchk(const, QA), \+ memberchk(volatile, QA), cpp_lvalue(I), \+ cpp_xvalue_object(I), !.
cpp_fwd_auto(_, _, T, T).
%% ... AND AN AUTO REFERENCE TO A MEMBER OF A CONST OBJECT IS A REFERENCE TO CONST ([expr.ref]/6.2, [dcl.type.auto.deduct]/4;
%% 1.6.133): `auto &c = cp.a;' over a `const P cp', `auto &f = pp->b;' over a pointer to const, `auto &&j = cp.a;' and the names
%% of `auto &[c, d] = cp;' deduce `const int &' -- the member's declared type shows no const of its object, so the reference
%% was `int &' and the rule of a const lvalue refused the declaration, which clang++ builds. A mutable member is not const, a
%% reference member's referent is its own, and a function is never const (cpp_obj_const/2)
cpp_auto_ref_const(I, ref(Q, X), ref(Q, X1)) :- cpp_const_member_place(I), \+ cpp_type_const(X),
    catch(ccl_resolve_type(X, R), _, fail), \+ cpp_type_const(R), !, ( R = arr(B, ET) -> ( cpp_type_const(ET) -> X1 = X ; ccl_add_quals([const], ET, ET1), X1 = arr(B, ET1) ) ; ccl_add_quals([const], X, X1) ).   % an array member's elements are const
cpp_auto_ref_const(_, T, T).
%% ... an array's of arrays the innermost (1.6.269): `auto &q = m;' over `int m[2][3];' in a const member function was `binds_const(q)'
cpp_const_innermost(E) :- ( cpp_type_const(E) -> true ; catch(ccl_resolve_type(E, arr(_, E1)), _, fail), cpp_const_innermost(E1) ).
%% a member of a const object, a member through a pointer to const, an element of an array member of one
cpp_const_member_place(I) :- ( I = member(_, _) ; I = arrow(_, _) ), !, catch(cpp_obj_const(I, const), _, fail).
cpp_const_member_place(index(A, _)) :- catch(( ccl_type_of(A, T), ccl_resolve_type(T, arr(_, _)) ), _, fail), cpp_const_member_place(A).
%% a place that is const: a member of a const object or an element of its array member, and a name or `*p' whose type is const
cpp_const_place(I) :- cpp_const_member_place(I), !.
cpp_const_place(I) :- catch(ccl_type_of(I, T), _, fail), T \== unknown, ccl_unref(T, T1), cpp_top_const(T1).
%% ... AND `auto' UNDER A REFERENCE OR A POINTER: `auto &__buffer = *__is.rdbuf()' takes the referent's type, nothing
%% decayed; `const auto *__first = __buffer.gptr()' the pointee's, its qualifiers kept -- libc++'s getline is written
%% in both, and only a plain `auto' was deduced: the reference local stayed `auto', and everything read through it
%% could not be typed
cpp_has_auto(base(_, [auto])) :- !.
cpp_has_auto(ref(_, T)) :- !, cpp_has_auto(T).
cpp_has_auto(rref(_, T)) :- !, cpp_has_auto(T).
cpp_has_auto(ptr(_, T)) :- !, cpp_has_auto(T).
%% a string literal under a reference keeps its array ([dcl.type.auto.deduct]/4; 1.6.214): `const auto &t = "abc";' and `auto &&u = "abc";' were references to a pointer,
%% `sizeof t' 8 for 4
cpp_auto_init_of(T0, I, IT) :- ( T0 = ref(_, _) ; T0 = rref(_, _) ), cpp_string_literal(I, IT), !.
cpp_auto_init_of(T0, I, IT) :- \+ T0 = ref(_, _), \+ T0 = rref(_, _), nb_getval('$cpp_in_lib', no), catch(cpp_const_place_type(I, IT), _, fail), !.   % a const object's place is const (1.6.218; [dcl.spec.auto]): `auto *p = &v;' in a const member function made an `S *', which the conversion's own rule then refused
cpp_auto_init_of(_, I, IT) :- ccl_type_of(I, IT).
cpp_auto_deduce(base(Q, [auto]), IT, T) :- !, cpp_decayed(IT, T1),                                   % `auto x = e': the decayed type, the qualifiers kept
    ( select(constrained(C, As), Q, Q1) -> cpp_constrained_ok(C, As, T1) ; Q1 = Q ), ccl_add_quals(Q1, T1, T).   % C++20's `Number auto x = e' ([dcl.spec.auto]/2): the type deduced must satisfy the concept
cpp_auto_deduce(ref(Q, X), IT, ref(Q, T)) :- !, ccl_unref(IT, IT1), cpp_auto_bind(X, IT1, T).             % `auto &r = e': the referent's type
cpp_auto_deduce(rref(Q, X), IT, rref(Q, T)) :- !, ccl_unref(IT, IT1), cpp_auto_bind(X, IT1, T).
cpp_auto_deduce(ptr(Q, X), IT, ptr(Q, T)) :- ccl_unref(IT, IT0), ccl_resolve_type(IT0, R), ( R = ptr(_, E) ; R = arr(_, E) ; R = fn(_, _, _), E = R ), !, cpp_auto_bind(X, E, T).   % `const auto *p = e': the pointee's
%% ... AND A DECLARATOR THAT A VOID INITIALIZER CANNOT FIT (1.6.14; [dcl.type.auto.deduct]/4) is refused in clang++'s words:
%% `auto *p = f();' is `variable 'p' with type 'auto *' has incompatible initializer of type 'void'', where the desugaring
%% failed without a word, `phase(desugaring)'
cpp_auto_deduce_or_refuse(L, N, T0, IT, T) :- ( cpp_auto_deduce(T0, IT, T) -> true ; ccl_void_typed(IT), T0 = ptr(_, _) -> cpp_refuse(L, void_auto(N, 'auto *'))
    ; T0 = ptr(_, base(_, [auto])), ccl_unref(IT, IT1), catch(ccl_resolve_type(IT1, base(_, _)), _, fail) -> cpp_strip_quals(IT1, _, IT2), ir_type_text(IT2, W), cpp_refuse(L, auto_misfit(N, 'auto *', W)) ; fail ).   % ... and a value that is no pointer (1.6.214)
cpp_auto_bind(base(Q, [auto]), IT, T) :- !, ( select(constrained(C, As), Q, Q1) -> cpp_constrained_ok(C, As, IT) ; Q1 = Q ), ccl_add_quals(Q1, IT, T).
cpp_auto_bind(P, IT, T) :- cpp_auto_deduce(P, IT, T).
cpp_constrained_ok(C, As, T) :- ( cpp_concept_holds(C, [T|As]) -> true ; nb_getval('$cpp_in_lib', no) -> cpp_unsat_with(tmpl(C, As), T, E), ( catch(cpp_unsat(E, E, at(line(0), []), 0, because, [_|Ns]), _, fail) -> nb_setval('$ir_fail_note', gnotes(Ns)) ; true ), ( As == [] -> S = C ; dr_as_text(tmpl(C, As), 0, S) ), ir_type_aka(T, TS), cpp_refuse_stmt(deduced_unsatisfied(TS, S)) ; cpp_refuse(0, constraint_not_satisfied(C)) ).   % `deduced type 'double' does not satisfy 'Small'' (1.6.214)
%% the template's name, bare or NAMESPACE-qualified (0.112): libc++ 18 writes `__format::__parse_number_result __r = ...'
cpp_ctad_name(TN, TN) :- atom(TN), !, \+ ( nb_getval('$cpp_in_lib', no), catch(ccl_tag(TN, Ms), _, fail), is_list(Ms), \+ ( member(M, Ms), \+ M = member(_, _, _) ), catch(cpp_lib_origin(TN, yes), _, fail) ).   % the program's plain struct of a library template's name is no template (1.6.218): `struct vector { float x, y; }; vector v{1, 2};' beside <vector>
cpp_ctad_name(scoped(Path, TN), K) :- atom(TN), \+ cpp_scope_class(Path, _), ( nb_getval('$cpp_in_lib', no), catch(cpp_ns_key(Path, TN, K0), _, fail), atom(K0), catch(cpp_class_template(K0, _, _), _, fail) -> K = K0 ; K = TN ).   % by its namespace's key where two have the name (1.6.289): `n::W u('a');' beside a k::W was k's, with no word
cpp_init_args(ctor(As), As) :- !.
cpp_init_args(init(Items), As) :- !, findall(V, member(item(_, V), Items), As).
cpp_init_args(E, [E]) :- E \== none.
cpp_return_ref_check(Ret, E) :-
    (   ccl_std_at_least(23), cpp_return_movable(E, T)
    ->  (   catch(ccl_resolve_type(Ret, ref(_, X0)), _, fail), \+ cpp_type_const(X0), catch(ir_type_aka(X0, RS), _, fail), catch(( ccl_unref(T, T1), ir_type_aka(T1, AS) ), _, fail)
        ->  cpp_refuse_prog(ref_temp_bind('non-const', RS, AS))
        ;   true )
    ;   catch(cpp_ref_init_check(Ret, E), error(not_lowered(W0), CW), ( cpp_returning(W0, W1) -> throw(error(not_lowered(W1), CW)) ; throw(error(not_lowered(W0), CW)) )) ).
cpp_returning(cpp_no_conversion(initializing, A, B), cpp_no_conversion(returning, A, B)).
cpp_returning(with_notes(cpp_no_conversion(initializing, A, B), Ns), with_notes(cpp_no_conversion(returning, A, B), Ns)).
%% an object of automatic storage, or an rvalue reference, named: its declared type is the frame's, since an expression's type
%% shows no reference
cpp_return_movable(paren(E), T) :- !, cpp_return_movable(E, T).
cpp_return_movable(id(N), T) :- atom(N), ccl_locals(Fs), member(F, Fs), memberchk(N-T, F), !, \+ memberchk('$sl'(N)-_, F), catch(ccl_resolve_type(T, RT), _, fail), RT \= ref(_, _).
%% A REFERENCE'S INITIALIZER IS JUDGED AS A CALL'S ARGUMENT IS (1.6.132; [dcl.init.ref]/5; the rules of 1.6.49 and 1.6.51,
%% cpp_lref_misfit/5), a local's and a namespace's: `int &y = 4;' and `decltype((x)) y = 4;' built, the reference bound to a
%% temporary, and `double &d = i;' over an int bound the int's bytes as a double -- clang++'s `non-const lvalue reference to type
%% 'int' cannot bind to a temporary of type 'int'' and `... cannot bind to a value of unrelated type 'int''; `int &r = ci;' over
%% a const int is `binding reference of type 'int' to value of type 'const int' drops 'const' qualifier', where it was `not
%% lowered yet: binds_const(r)'. AN RVALUE REFERENCE BINDS NO LVALUE OF ITS OWN TYPE ([dcl.init.ref]/5.4.4): `int &&e = x;' is
%% `rvalue reference to type 'int' cannot bind to lvalue of type 'int''; it built. A function's lvalue binds, and an lvalue of
%% another type makes a temporary. The program's code alone; a class's value is not asked, as a call's is not -- a scalar for a
%% class's reference is, `S &r = x;' over an int, clang++'s `... cannot bind to a value of unrelated type 'int''
%% ... A CALL OF ONE OF SEVERAL FUNCTIONS OF ITS NAME IS JUDGED BY THE ONE THAT IT CHOSE (1.6.193; cpp_ref_init_form/2): `double &r = h('c');' over
%% `int &h(int)' and `double &h(char)' was refused by the first one's result, `cannot bind to a value of unrelated type 'int''
cpp_ref_init_form(I, I1) :- I = call(id(F), _), atom(F), \+ cpp_local(F), ( cpp_class_ctx(Cx) -> true ; Cx = none ), catch(cpp_unevaluated(cpp_expr(Cx, I, I0)), _, fail), I0 = call(id(G), _), G \== F, !, I1 = I0.   % in its class ([basic.lookup.unqual]/8): `int &M::g = f();' of M's `static int &f()' was judged by the file's `int f()'
cpp_ref_init_form(I, I1) :- I = call(scoped(P, F), _), atom(F), is_list(P), P = [N0|_], atom(N0), N0 \== global, \+ catch(cpp_scope_class(P, _), _, fail), catch(ccl_gdeclared(F, FT), _, fail), FT = fn(_, _, _), ( cpp_class_ctx(Cx) -> true ; Cx = none ), catch(cpp_unevaluated(cpp_expr(Cx, I, I1)), _, fail), I1 \== I, !.   % ... a library's function by its path beside C's of the name (1.6.290): `return std::getline(i, s);' of an istream & was judged by <stdio.h>'s getline
%% ... AND A NAME THAT A LAMBDA CAPTURED IS ITS CLOSURE'S MEMBER (1.6.214): `int &&r = p;' and `S &r = q;' in a lambda's body built, the name of no type there.
%% A CLASS'S OWN MEMBER NAMED BARE, OR WITH ITS CLASS, IS THAT TOO (1.6.219; [expr.prim.id.general]): `int &g() { return a; }' of a member `a' beside a
%% file's enumerator `a' was `cannot bind to a value of unrelated type 'F'', the enumerator's, and `int &n() { return c; }' of a const member built
cpp_ref_init_form(I, I1) :- ( I = id(N), \+ cpp_local(N) -> true ; I = scoped(P, N), cpp_scope_class(P, _) ), atom(N), cpp_fsig_now(fsig(member, C, _, _, _, _, _, _)), atom(C), catch(cpp_data_member(C, N, _), _, fail),
    catch(cpp_unevaluated(cpp_expr(C, I, I1)), _, fail), I1 \= id(_), !.
cpp_ref_init_form(I, I1) :- cpp_ref_op_form(I), ( cpp_class_ctx(Cx) -> true ; Cx = none ), catch(cpp_unevaluated(cpp_expr(Cx, I, I1)), _, fail), I1 \== I, !.   % ... AN OPERATOR OVER AN OBJECT BY ITS FUNCTION (1.6.284): `T &g(int v) { return *this, v; }' over `T &operator,(int)' was `cannot bind to a value of unrelated type 'int''
cpp_ref_init_form(I, I).
cpp_ref_op_form(I) :- compound(I), I =.. [F|As], ccl_auto_op(F, As, Xs), member(X, Xs), nonvar(X), ( cpp_ref_op_form(X) -> true ; catch(cpp_op_operand(X), _, fail) ), !.
%% THE NAMESPACE'S OR THE FILE'S OBJECT OR REFERENCE that a path names, by its key, where no local has the name (1.6.194): `int &w = n::v;'
%% was `cannot bind to a temporary of type 'int'', a qualified name taken for no lvalue
cpp_ns_object(P, N, K) :- atom(N), cpp_ns_only(P), ( catch(cpp_ns_key(P, N, K0), _, fail) -> K = K0 ; K = N ), \+ cpp_local(K), catch(ccl_gdeclared(K, T), _, fail), \+ ccl_enum_value(K, _), \+ catch(ccl_resolve_type(T, fn(_, _, _)), _, fail), !.   % a function's name has its own road (cpp_rvalue_lref_pair/2)
%% ... the place that a reference binds, the object that a path names at its base: `n::v', `n::m[1]', `n::s.k', `*n::p', `*(n::a + 1)'
cpp_ref_place(_, I, _) :- var(I), !, fail.
cpp_ref_place(_, scoped(P, N), int(V)) :- atom(N), cpp_ns_only(P), ( catch(cpp_ns_key(P, N, K), _, fail) -> true ; K = N ), ccl_enum_value(K, V), integer(V), \+ cpp_ns_enum_tag(P, N, _, _), \+ catch(ccl_gdeclared(K, _), _, fail), !.   % an unnamed enumeration's enumerator by a path, `const int &a = n::A;' (1.6.196): a value, to which the reference binds a temporary
cpp_ref_place(Ctx, scoped(P, N), E) :- cpp_ref_object(Ctx, P, N, E).
cpp_ref_place(Ctx, index(X, I), index(E, I)) :- cpp_ref_place(Ctx, X, E).
cpp_ref_place(Ctx, member(X, F), member(E, F)) :- cpp_ref_place(Ctx, X, E).
cpp_ref_place(Ctx, deref(X), deref(E)) :- cpp_ref_place(Ctx, X, E).
cpp_ref_place(Ctx, deref(bin(Op, X, I)), deref(bin(Op, E, I))) :- cpp_ref_place(Ctx, X, E).
%% ... as a reference's initializer: its name, or where a class's member has the name the unit's own reference to it (cpp_glob_alias/3)
cpp_ref_object(Ctx, P, N, id(G)) :- cpp_ns_object(P, N, K), ( Ctx \== none, catch(cpp_data_member(Ctx, K, _), _, fail) -> ccl_gdeclared(K, T), \+ cpp_glob_through(T), cpp_glob_alias(K, T, G) ; G = K ).
cpp_ref_init_check(T, I) :- nb_getval('$cpp_in_lib', no), compound(I), ( I = ctor([I1]) -> true ; I \= ctor(_), I \= init(_), I1 = I ), \+ cpp_generated_init(I), cpp_cref_unmet(T, I1), !, cpp_cref_words(T, I1, W), cpp_refuse_prog(W).   % `const int &r = p;' (1.6.214)
cpp_ref_init_check(T, I) :- nb_getval('$cpp_in_lib', no), compound(I), ( I = ctor([I1]) -> true ; I1 = I ), compound(I1), functor(I1, F, _), memberchk(F, [id, member, arrow, deref, index]), \+ cpp_generated_init(I), cpp_cref_volatile(T, I1, W), !, cpp_refuse_prog(W).
cpp_ref_init_check(T, I) :- nb_getval('$cpp_in_lib', no), compound(I), I \= ctor(_), I \= init(_), \+ cpp_generated_init(I), catch(( cpp_type(T, T1), ( T1 = rref(_, _) ; T1 = ref(_, _) ), cpp_ref_init_form(I, I1), cpp_class_ref_unmet(T1, I1, W) ), _, fail), !, cpp_refuse_prog(W).
cpp_ref_init_check(T, I) :-
    (   nb_getval('$cpp_in_lib', no), I \== none, cpp_ref_init_asked(T), \+ cpp_generated_init(I)
    ->  ccl_global('$cpp_temps', Ts, none),   % the typing of the initializer makes no temporary of the declaration's (cpp_deduce_type/2 has the same care)
        cpp_ref_init_form(I, I1),
        (   ( catch(cpp_ref_init_words(T, I1, W), _, fail) -> true ; catch(cpp_ref_init_called(T, I1, W), _, fail) ) -> ( Ts == none -> true ; nb_setval('$cpp_temps', Ts) ), cpp_refuse_prog(W)
        ;   ( Ts == none -> true ; nb_setval('$cpp_temps', Ts) ) )
    ;   true ).
%% ... A CLASS'S REFERENCE, A CONST ONE OR AN RVALUE'S, OVER ANOTHER CLASS'S VALUE THAT NOTHING CONVERTS ([dcl.init.ref]/5.4.1), as a call's argument is judged, with the constructors' notes (1.6.300): `const C &k = d;' of a
%% class D with a base and `const B &g() { return a; }' over an A were built with no word, the reference bound to the other class's bytes
cpp_class_ref_unmet(T, A, W) :- ( T = rref(_, RT) ; T = ref(_, RT), cpp_type_const(RT) ), cpp_rec_tag(RT, C), cpp_arg_type(A, AT0), AT0 \== unknown, ccl_unref(AT0, AT), cpp_rec_tag(AT, D), D \== C, \+ cpp_derives(D, C), \+ ( cpp_ics_closure(D), cpp_place_of_this(A) ),   % (a lambda's `*this' is its holder's, [expr.prim.lambda.closure]/8)
    (   catch(cpp_ics_misfit([A], [param(T, none)], B), _, fail) -> B == yes
    ;   \+ cpp_ctor_takes_class(C, D), \+ catch(cpp_conv_result(D, base([], [typedef(C)]), _), _, fail), \+ cpp_class_converts_any(D), \+ cpp_class_ctor_any(C) ),
    ir_type_aka(AT, AS), ir_type_aka(RT, RS), ( catch(cpp_ctor_notes(copy, C, [A], Ns), _, fail) -> true ; Ns = [] ), cpp_noted(cpp_no_conversion(initializing, AS, RS), Ns, W).
%% ... A CONST LVALUE REFERENCE TO A VOLATILE OBJECT OF ITS TYPE ([dcl.init.ref]/5.1.1, /5.4.1; 1.6.219): `const int &r = v;' over `volatile int v' is clang++'s `binding
%% reference of type 'const int' to value of type 'volatile int' drops 'volatile' qualifier'; it was bound to the object with no word
cpp_cref_volatile(T, I, W) :- catch(( ccl_resolve_type(T, ref(_, X0)), cpp_type_const(X0), cpp_cv_quals(X0, Q1), \+ memberchk(volatile, Q1), ccl_type_of(I, AT0), AT0 \== unknown, ccl_unref(AT0, AT1), cpp_cref_through(I, AT1, AT), cpp_cv_quals(AT, Q2), memberchk(volatile, Q2),
        ccl_resolve_type(X0, X), ccl_resolve_type(AT, U), ( cpp_lref_related(X, U) -> true ; cpp_rec_tag(X, C1), cpp_rec_tag(U, C2), cpp_derives(C2, C1) ) ), _, fail), ir_type_aka(X0, RS), ir_type_aka(AT, AS), cpp_lref_words(drops([volatile]), none, RS, AS, W).
cpp_cref_through(I, T0, T) :- ( ( I = member(X, _), Y = X ; I = arrow(X, _), Y = deref(X) ), cpp_obj_vol(Y, vol) -> ( cpp_obj_const(Y, const) -> Q = [const, volatile] ; Q = [volatile] ), ccl_add_quals(Q, T0, T) ; T = T0 ).   % a member of a volatile object
%% AN LVALUE REFERENCE THAT IS NOT CONST IS ASKED, AND AN RVALUE ONE: a const lvalue reference binds a temporary, a const one
%% through a typedef of an array too (`const A2 &q = A2{7, 8};' -- the net's arrayprvalues.cpp, whose const the resolved
%% array's element does not show). The typing of the initializer leaves the declaration's list of temporaries as it was: a
%% class's value is typed with temporaries of its own, which the declaration then destroyed (the net's lifeext.cpp, a second
%% `drop' of nothing). THE DESUGARING'S OWN DECLARATIONS ARE NOT ASKED: a structured binding over the tuple protocol is `auto
%% &b = get<0>($bind)' here, bound to what the call gives (the net's bindsubrange.cpp, whose get gives a value)
cpp_ref_init_asked(T) :- catch(ccl_resolve_type(T, RT), _, fail), ( RT = rref(_, X0) -> true ; RT = ref(_, X0), \+ cpp_type_const(X0) ), \+ cpp_ref_init_unasked(X0), !.
%% ... NOT A REFERENCE TO VOID (1.6.135; [dcl.ref]/1: a reference to void is no type): `auto &r = f();' over a void f had the
%% words of a temporary, where clang++ says `cannot form a reference to 'void''. A reference to a function is asked, and a
%% function's name, qualified too, is no rvalue of the misfit's pair (cpp_rvalue_lref_pair/2)
cpp_ref_init_unasked(X0) :- catch(ccl_resolve_type(X0, X), _, fail), X = base(_, S), memberchk(void, S), !.
cpp_generated_init(deref(id(X))) :- atom(X), sub_atom(X, 0, 3, _, '$it'), !, fail.   % a range-based for's variable binds what its iterator gives (1.6.291): `for (bool &x : v)' over a vector<bool> and `for (std::pair<std::string, int> &p : m)' over a map were built
cpp_generated_init(T) :- compound(T), ( T = id(X), atom(X), sub_atom(X, 0, 1, _, '$') -> true ; T =.. [_|As], member(A, As), cpp_generated_init(A) ), !.   % a name that the desugaring made stands in it
cpp_ref_init_words(T, I, W) :- \+ nb_current('$cpp_lam_this', yes), ck_sub_term(Y, I), Y == this, catch(ccl_type_of(id(this), ptr(_, base(_, [typedef(Cx)]))), _, fail), atom(Cx), cpp_closure_class(Cx), !, cpp_quiet_type(Cx, I, I1, _), nb_setval('$cpp_lam_this', yes), ( catch(cpp_ref_init_words(T, I1, W), _, fail) -> nb_setval('$cpp_lam_this', no) ; nb_setval('$cpp_lam_this', no), fail ).   % the captured this, in a lambda's body (1.6.285): `[this]() -> A & { return *this; }' was the closure's
cpp_ref_init_words(T, I, W) :- cpp_lref_misfit([param(T, '$r')], [I], K, RT, AT), \+ cpp_auto_result(AT), ir_type_aka(RT, RS), cpp_null_aka(AT, AS), !, cpp_lref_words(K, RT, RS, AS, W).   % an initializer's undeduced `auto' says nothing (1.6.135): `double &l = t5(a);' over an `auto &&t5(A &&)' was `... unrelated type 'auto''
cpp_ref_init_words(T, I, W) :- cpp_rref_lvalue(T, I, W), !.
cpp_ref_init_words(T, I, W) :- cpp_ref_class_prvalue(T, I, W), !.
cpp_ref_init_words(T, I, W) :- cpp_ref_class_lvalue(T, I, W), !.
cpp_ref_init_words(T, I, W) :- cpp_ref_class_unrelated(T, I, W), !.
cpp_ref_init_words(T, I, ref_drops_bind(RS, AS, const, qualifier)) :- nb_getval('$cpp_in_lib', no), cpp_type_or_self(T, rref(_, X)), \+ cpp_top_const(X), cpp_rec_tag(X, D), cpp_const_xvalue(I, Y), cpp_arg_type(Y, AT0), AT0 \== unknown, ccl_unref(AT0, AT), cpp_rec_tag(AT, C), ( C == D -> true ; cpp_derives(C, D) ),   % an rvalue reference over a const class's value (1.6.284): `X &&r = cmk();' was bound
    ( cpp_top_const(AT) -> AT1 = AT ; ccl_add_quals([const], AT, AT1) ), ir_type_aka(X, RS), ir_type_aka(AT1, AS).
%% ... AND A CALL OF AN OVERLOADED NAME, A MEMBER FUNCTION'S OR AN OPERATOR'S BY THE FUNCTION THAT IT CHOOSES (1.6.196; cpp_ref_call_value/3), the
%% initializer walked for that alone: a constructor's `r(mk(1))' over `A mk(int)' and `A &mk(long)', a default member initializer's, a default
%% argument's, an aggregate's item, a new-expression's and an array's; each built, the reference bound to the temporary. 1.6.134 asked a
%% declaration and a return. AN RVALUE REFERENCE TAKES NO LVALUE THAT A CALL GIVES: `A &&x = mk(1L);' built at each site, a declaration too
cpp_ref_init_called(T, I, W) :- cpp_term_calls_fn(I), ( cpp_class_ctx(Cx) -> true ; Cx = none ), cpp_quiet_type(Cx, I, E, _), cpp_ref_call_value(T, E, W), !.
cpp_term_calls_fn(I) :- compound(I), functor(I, F, N), memberchk(F/N, [call/2, bin/3, index/2, cond/3, neg/1, pos/1, not/1, bitnot/1, deref/1, comma/2, paren/1]), !.
%% A CLASS'S PRVALUE BY ITS FORM FOR A NON-CONST LVALUE REFERENCE TO ITS CLASS (1.6.133; [dcl.init.ref]/5.1: a prvalue of a
%% class that is the reference's or derives from it binds no lvalue reference that is not const, and no conversion function
%% is asked for a reference-related type): `S &a = S();', `S &b = S{1};' and `S &c = make();' over `S make()' built, the
%% reference bound to the temporary; clang++'s `non-const lvalue reference to type 'S' cannot bind to a temporary of type
%% 'S''. The form says it, with no typing that makes a temporary: a class's name called or braced, and a call of the one
%% function of a name whose call is no lvalue
cpp_ref_class_prvalue(T, I, ref_temp_bind('non-const', RS, AS)) :-
    ccl_resolve_type(T, ref(_, X0)), \+ cpp_type_const(X0), ccl_resolve_type(X0, X), cpp_record_type(X), \+ cpp_type_const(X), cpp_ref_class_name(X0, C),
    cpp_prvalue_class(I, C1, AT), ( cpp_derives(C1, C) -> true ; \+ cpp_conv_to_lref(C1) ), !, ir_type_aka(X, RS), ir_type_aka(AT, AS).   % ... of another class too (1.6.134), unless its conversion function gives an lvalue
%% the class of a record's type: a class's, or a plain struct's or union's tag, which is no class of the desugaring's
%% AN LVALUE OF ANOTHER CLASS FOR A NON-CONST LVALUE REFERENCE TO A CLASS (1.6.134; [dcl.init.ref]/5.1.2): `S &r = t;' over a `T
%% t' that neither is an S nor derives from one is clang++'s `non-const lvalue reference to type 'S' cannot bind to a value of
%% unrelated type 'T'', whether T converts to an S's value or not; it built, the reference bound to a temporary of the
%% conversion or to the object's bytes. A class with a conversion function to an lvalue reference binds what it gives
cpp_ref_class_unrelated(T, I, ref_unrelated_bind('non-const', RS, AS)) :-
    ccl_resolve_type(T, ref(_, X0)), \+ cpp_type_const(X0), ccl_resolve_type(X0, X), cpp_record_type(X), \+ cpp_type_const(X), cpp_ref_class_name(X0, C),
    ccl_lvalue_form(I),   % a name's, a member's, an element's and `*p''s form alone: a call is judged by the function that it chose (cpp_ref_call_value/3)
    ccl_type_of(I, T0), T0 \== unknown, ccl_unref(T0, T1a), cpp_ref_scoped_type(I, T1a, T1), ccl_resolve_type(T1, U), cpp_record_type(U), cpp_ref_class_name(T1, C1), C1 \== C, \+ cpp_derives(C1, C),
    \+ cpp_conv_to_lref(C1), !,
    ir_type_aka(X, RS), ir_type_aka(U, AS).
%% ... an object that a path names has its type in the path's scope (1.6.279): `std::ostream &o = std::cout;' was refused, a valid program, the `ostream' of cout's declaration a name of no class
cpp_ref_scoped_type(scoped(P, _), base(Q, [typedef(X)]), T) :- atom(X), is_list(P), catch(cpp_type(base(Q, [typedef(scoped(P, X))]), T), _, fail), T \== base(Q, [typedef(X)]), cpp_class_of_type(T, _), !.
cpp_ref_scoped_type(cond(_, A, B), T0, T) :- ( X = A ; X = B ), nonvar(X), cpp_ref_scoped_type(X, T0, T), T \== T0, !.   % (an arm's)
cpp_ref_scoped_type(comma(_, A), T0, T) :- nonvar(A), cpp_ref_scoped_type(A, T0, T), T \== T0, !.
cpp_ref_scoped_type(_, base(Q, [typedef(X)]), T) :- compound(X), catch(cpp_type(base(Q, [typedef(X)]), T), _, fail), !.   % (a cast's type by a path, 1.6.282: `a::S &r = static_cast<b::Q &>(u);')
cpp_ref_scoped_type(_, T, T).
%% a class with a conversion function to an lvalue reference, written so or through the class's own alias of a reference type
%% ... its own, a base's ([class.conv.fct]/1; [class.member.lookup]) or a conversion template of either, which may give one (1.6.214): `S &r = d;' over a D
%% whose base has `operator S &' was refused, a valid program
cpp_conv_to_lref(C1) :- catch(cpp_class(C1, cls(_, _, Ms, _, _, _)), _, fail), member(method(_, _, _, operator(conv(CT)), _, _, _), Ms), nonvar(CT),
    ( CT = ref(_, R) -> true ; catch(cpp_in_class(C1, cpp_type(CT, CT1)), _, fail), catch(ccl_resolve_type(CT1, ref(_, R)), _, fail) ), \+ cpp_type_const(R), !.
cpp_conv_to_lref(C1) :- catch('$cpp_mt'(C1, operator(conv(CT)), _, _), _, fail), nonvar(CT), \+ CT = ptr(_, _), !.
cpp_conv_to_lref(C1) :- catch(( cpp_base_scope(C1, B) ; '$cpp_base_slot'(C1, B, _) ), _, fail), B \== C1, cpp_conv_to_lref(B), !.
%% ... one to a const class's lvalue is none for a reference that is not const, `no viable conversion from 'G' to 'S'', its declaration noted (1.6.214): it built
cpp_conv_const_lref(C, n(in(C, L), ['candidate function'])) :- catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail), findall(L0, ( member(method(L0, _, _, operator(conv(CT)), _, _, _), Ms), nonvar(CT), CT = ref(_, R), cpp_type_const(R) ), [L]), integer(L), L > 0.
%% A CALL'S VALUE OF A CLASS FOR A NON-CONST LVALUE REFERENCE, BY THE FUNCTION THAT THE CALL CHOSE (1.6.134; [dcl.init.ref]/5.1,
%% [expr.call]/14): the desugared call names its one function -- an overload's, a member function's, an operator's --, whose
%% declared result says the value's category, so `S &r = pick(1.5);' over `S &pick(int)' and `S pick(double)', `S &r =
%% s.make();' and `S &r = a + b;' are clang++'s `non-const lvalue reference to type 'S' cannot bind to a temporary of type 'S'';
%% they built, the reference bound to the temporary. A result that is a reference binds
cpp_ref_call_value_check(T, E) :- ( nb_getval('$cpp_in_lib', no), catch(cpp_ref_call_value(T, E, W), _, fail) -> cpp_refuse_prog(W) ; true ).
cpp_ref_call_value(T, call(id(F), _), ref_temp_bind('non-const', RS, AS)) :- atom(F),
    ccl_resolve_type(T, ref(_, X0)), \+ cpp_type_const(X0), ccl_resolve_type(X0, X), cpp_record_type(X), \+ cpp_type_const(X), cpp_ref_class_name(X0, C),
    ccl_declared(F, fn(R0, _, _)), ccl_resolve_type(R0, R), cpp_record_type(R),   % a record's value: a result that is a reference is none
    cpp_ref_class_name(R0, C1), ( cpp_derives(C1, C) -> true ; \+ cpp_conv_to_lref(C1) ), !,   % of the class, of one derived from it, or of another class that gives no lvalue by a conversion function
    ir_type_aka(X, RS), ir_type_aka(R, AS).
cpp_ref_call_value(T, cond(_, A, B), W) :- cpp_ref_call_value(T, A, W), cpp_ref_call_value(T, B, _), !.   % a conditional of two such values (1.6.196)
cpp_ref_call_value(T, comma(_, B), W) :- cpp_ref_call_value(T, B, W), !.
cpp_ref_call_value(T, call(id(F), _), W) :- atom(F), ccl_resolve_type(T, rref(_, X0)), ccl_resolve_type(X0, X), X \= fn(_, _, _), ccl_declared(F, fn(R0, _, _)), ccl_resolve_type(R0, ref(_, Y0)), ccl_resolve_type(Y0, Y),   % an lvalue for an rvalue reference (1.6.196)
    ( cpp_record_type(X) -> cpp_record_type(Y), cpp_ref_class_name(X0, C), cpp_ref_class_name(Y0, C1), ( C1 == C -> true ; cpp_derives(C1, C) ) ; \+ cpp_record_type(Y), cpp_lref_related(X, Y) ), !, cpp_rref_words(X0, X, Y0, Y, W).
cpp_ref_class_name(T, C) :- ( cpp_class_of_type(T, C0) -> C = C0 ; ccl_resolve_type(T, base(_, [S])), ( S = struct(C, _) ; S = union(C, _) ), atom(C) ), !.
%% ... AND A CLASS'S LVALUE BY ITS FORM FOR AN RVALUE REFERENCE TO ITS CLASS (1.6.133; [dcl.init.ref]/5.4.4): `S &&r = s;' over
%% an object, a dereference, an element and a member through a pointer, of the class or of one that derives from it, is
%% clang++'s `rvalue reference to type 'S' cannot bind to lvalue of type 'S''; it built
cpp_ref_class_lvalue(T, I, W) :-
    ccl_resolve_type(T, rref(_, X0)), ccl_resolve_type(X0, X), cpp_record_type(X), cpp_ref_class_name(X0, C),
    ( I = id(N), atom(N) ; I = deref(_) ; I = index(_, _) ; I = arrow(_, _) ; ( I = cast(CT, _) ; I = ccast(_, CT, _) ), CT = ref(_, _) ), ccl_type_of(I, T0), T0 \== unknown, ccl_unref(T0, T1), ccl_resolve_type(T1, U),
    cpp_record_type(U), cpp_ref_class_name(T1, C1), cpp_derives(C1, C), !, cpp_rref_words(X, X, U, U, W).
cpp_prvalue_class(braced_temp(E), C, T) :- !, cpp_prvalue_class(E, C, T).
cpp_prvalue_class(call(id(N), _), N, base([], [typedef(N)])) :- atom(N), ( cpp_class_known(N) -> true ; catch(ccl_resolve_type(base([], [typedef(N)]), R), _, fail), cpp_record_type(R) ), !.
cpp_prvalue_class(call(id(F), As), C, T) :- atom(F), \+ cpp_class_known(F), \+ catch(ccl_typedef_of(F, _), _, fail), \+ cpp_local(F), findall(K, '$cpp_fn'(F, K, _, _, _), [_]),   % one function of the name, whose call is no lvalue: a call's inferred type shows no reference
    \+ cpp_lvalue(call(id(F), As)), ccl_type_of(call(id(F), As), T0), T0 \== unknown, T0 \= ref(_, _), T0 \= rref(_, _), ccl_resolve_type(T0, T), cpp_record_type(T), cpp_ref_class_name(T0, C).
cpp_prvalue_class(call(global_fn(F), As), C, T) :- atom(F), \+ cpp_lvalue(call(global_fn(F), As)), ccl_type_of(call(global_fn(F), As), T0), T0 \== unknown, ccl_resolve_type(T0, T), cpp_record_type(T), cpp_ref_class_name(T0, C).   % ... the file's function by a path, beside a local of its name (1.6.211; cpp_lvalue/1)
cpp_rref_lvalue(T, I, W) :- ccl_resolve_type(T, rref(_, X0)), ccl_resolve_type(X0, X), \+ cpp_record_type(X), X \= fn(_, _, _),
    cpp_arg_type(I, AT0), AT0 \== unknown, ccl_unref(AT0, AT1), ccl_resolve_type(AT1, U), \+ cpp_record_type(U), cpp_arg_lvalue(I), \+ cpp_forward_xvalue(I), cpp_lref_related(X, U), cpp_rref_words(X, X, U, U, W).
%% ... which drops a qualifier of the lvalue is said for that first ([dcl.init.ref]/5.4.3; 1.6.214): `int &&r = c;' over a `const int c'
cpp_rref_words(X0, X, U0, U, W) :- cpp_cv_quals(X, Q1), cpp_cv_quals(U, Q2), findall(Q, ( member(Q, [const, volatile]), memberchk(Q, Q2), \+ memberchk(Q, Q1) ), Ds), ir_type_aka(X0, RS), ir_type_aka(U0, AS), ( Ds == [] -> W = rref_lvalue_bind(RS, AS) ; cpp_lref_words(drops(Ds), none, RS, AS, W) ).
%% ... AND `std::forward<T>(x)' WITH T NO LVALUE REFERENCE IS AN XVALUE, AND SO IS A MEMBER OF IT (1.6.135; [forward]/2,
%% [expr.ref]/6.2): an instance's `return std::forward<A>(a).val;' for an `auto &&' or a `decltype(auto)' result was refused
%% `rvalue reference to type 'double' cannot bind to lvalue of type 'double'', the source's form read as an lvalue's
cpp_forward_xvalue(member(E, _)) :- !, cpp_forward_xvalue(E).
cpp_forward_xvalue(call(F, [_])) :- ( F = scoped(_, tmpl(forward, [T])) ; F = tmpl(forward, [T]) ), !, \+ catch(ccl_resolve_type(T, ref(_, _)), _, fail).
%% ... at namespace scope, where a deduced reference's type is not deduced yet, and is not asked
cpp_global_ref_check(Vs) :- forall(( member(var(N, T0, I), Vs), atom(N), nonvar(T0), \+ cpp_auto_result(T0) ), ( ( catch(cpp_type(T0, T), _, fail) -> true ; T = T0 ), cpp_ref_init_check(T, I) )).
%% A NON-CONST LVALUE REFERENCE BINDS NO CONST LVALUE ([dcl.init.ref]/5; 0.127): `const int c = 1; int &r = c;' compiled and wrote into the
%% const, and so did `int &r = x;' over a by-value capture inside a lambda that is not mutable
cpp_binds_const_lvalue(ref(Q, RT), E) :- \+ memberchk(const, Q), \+ cpp_type_const(RT), \+ ( catch(ccl_resolve_type(RT, R), _, fail), cpp_type_const(R) ),
    \+ ( catch(ccl_resolve_type(RT, arr(_, AE)), _, fail), cpp_const_innermost(AE) ),   % a reference to an array of const elements is a reference to const (1.6.133): `auto &ar = cq.arr;' over a const object
    \+ ( catch(ccl_resolve_type(RT, ptr(PQ, _)), _, fail), memberchk(const, PQ) ),   % ... and to a const pointer (1.6.186): `auto &q = cp.p;' over a const object's `int *' member is `int *const &', refused as binds_const(q)
    \+ ( catch(ccl_resolve_type(RT, R2), _, fail), R2 = fn(_, _, _) ), cpp_lvalue(E), cpp_obj_const(E, const), !.
%% a type with no constructor direct-initialized, `_Tp __t(std::move(__x))', `int n{}', `S s(t)': the value itself, or
%% the type's zero for an empty one
%% A `const' LOCAL OF INTEGRAL TYPE WITH A CONSTANT INITIALIZER IS A CONSTANT EXPRESSION, as C++ has had it since
%% C++98 (C gained it at C23, ccl_note_own_constant): its name may stand where a template argument or an array's bound
%% does. libc++'s `__recommend' writes `const size_type __boundary = ...;' and then `__align_it<__boundary>(...)'.
%% Noted after the initializer is DESUGARED, since the class constants in it fold only then.
%% an unbounded array whose initializer held a pack expansion at the read is SIZED HERE, the pack expanded (0.104)
%% (cpp_stmts/3's rewriting: +Initializer, +Ctx, -Left operands, -Initializer)
cpp_ext_rewrite(paren(I), Ctx, As, I1) :- !, cpp_ext_rewrite(I, Ctx, As, I1).
cpp_ext_rewrite(comma(A, B), Ctx, [A|As], B1) :- ( cpp_ext_rewrite(B, Ctx, As, B1) -> true ; cpp_ext_member(Ctx, B), As = [], B1 = B ).
cpp_ext_rewrite(cond(C, A, B), Ctx, [], M) :- cpp_ext_unparen(A, A1), cpp_ext_unparen(B, B1), cpp_ext_member(Ctx, A1), cpp_ext_member(Ctx, B1), cpp_ext_join(A1, B1, X, Y, cond(C, X, Y), M), cpp_ext_class(Ctx, X, K), cpp_ext_class(Ctx, Y, K).
cpp_ext_rewrite(ccast(static, rref(_, T), X), Ctx, [], X1) :- cpp_ext_unparen(X, X1), cpp_ext_member(Ctx, X1), catch(( cpp_unevaluated(cpp_expr(Ctx, X1, X2)), ccl_type_of(X2, T1), cpp_type(T, T2), cpp_same_type(T1, T2) ), _, fail).
cpp_ext_unparen(paren(X), Y) :- !, cpp_ext_unparen(X, Y).
cpp_ext_unparen(X, X).
%% a member of a class's value, whose class has a destructor
cpp_ext_member(Ctx, member(X, F)) :- atom(F), cpp_ext_unparen(X, Y), ( Y = member(_, _) -> cpp_ext_member(Ctx, Y) ; cpp_ext_class(Ctx, Y, _) ).
cpp_ext_class(Ctx, X, C) :- nonvar(X), ( X = call(_, _) ; X = braced_temp(_) ; X = ccast(functional, _, _) ), catch(( cpp_unevaluated(cpp_expr(Ctx, X, X1)), \+ cpp_lvalue(X1), \+ cpp_xvalue_object(X1), cpp_class_of_type_of(X1, C), cpp_dtor(C, _) ), _, fail), !.
cpp_ext_join(member(X, F), member(Y, F), X1, Y1, B, member(M, F)) :- !, cpp_ext_unparen(X, X2), cpp_ext_unparen(Y, Y2), cpp_ext_join(X2, Y2, X1, Y1, B, M).
cpp_ext_join(X, Y, X, Y, B, B).
%% the prvalue a reference extends: of a class with a destructor (a class without one leaves nothing to run, and the
%% lowering's materialized slot lives as long as the function), never an lvalue, a `move' of one or an xvalue call
cpp_ext_temp(T, I, X, XT, XD) :- ( T = ref(_, _) ; T = rref(_, _) ), cpp_class_of_type_of(I, C), cpp_dtor(C, XD),
    \+ cpp_lvalue(I), \+ I = move(_), \+ cpp_xvalue_call(I), \+ I = ccast(_, _, _), \+ ( ( I = cond(_, _, _) ; I = comma(_, _) ), cpp_xvalue_object(I) ), !,   % an xvalue's object itself (1.6.214)
    XT = base([], [typedef(C)]), ccl_gensym('$ext', X).
%% the temporary of a call's class value whose member a reference binds (1.6.149): taken out of the statement's list, the scope's
cpp_member_ext(T, I, X, XT, XD, Pre, M) :- cpp_member_hoist(I, I1), !, cpp_member_ext(T, I1, X, XT, XD, Pre, M).   % ... a member of its member too (1.6.260): `const int &q = mk(16).b.v;' ended the value with the statement
cpp_member_ext(T, I, X, XT, XD, [expr(0, S)], M) :- I = comma(S, M), S = assign('=', id(X), _), ( T = ref(_, _) ; T = rref(_, _) ), cpp_member_base(M, id(X)),
    nb_current('$cpp_temps', Ts), is_list(Ts), select(tmp(X, XT, XD), Ts, Ts1), atom(XD), !, nb_setval('$cpp_temps', Ts1).
cpp_member_ext(T, M, X, XT, XD, Pre, M1) :- ( T = ref(_, _) ; T = rref(_, _) ), M = member(_, _), cpp_member_base(M, stmt_expr(block(Is))), is_list(Is),   % ... AND A FUNCTIONAL CAST'S,
    append(Pre, [expr(_, Last)], Is), nonvar(Last), Last = id(X), atom(X), nb_current('$cpp_temps', Ts), is_list(Ts),                          % `const int &s = Q(8).v;' (1.6.150): its
    select(tmp(X, XT, XD), Ts, Ts1), atom(XD), !, nb_setval('$cpp_temps', Ts1), cpp_member_rebase(M, id(X), M1).   % statements before the reference,
cpp_member_ext(T, M, X, XT, XD, [if(0, C, block(B1), block(B2))], M1) :- ( T = ref(_, _) ; T = rref(_, _) ), M = member(_, _), cpp_member_base(M, cond(C, A1, A2)),   % ... AND A
    nb_current('$cpp_temps', Ts), is_list(Ts), ccl_gensym('$tmp', X), cpp_ext_arm(A1, X, Ts, XT, XD, Y1, B1), cpp_ext_arm(A2, X, Ts, XT, XD, Y2, B2), !,   % CONDITIONAL'S
    exclude(cpp_ext_taken([Y1, Y2]), Ts, Ts1), nb_setval('$cpp_temps', Ts1), cpp_member_rebase(M, id(X), M1).   % (1.6.152): one object, each arm's construction into it
cpp_member_ext(T, M, X, XT, XD, Pre, M1) :- ( T = ref(_, _) ; T = rref(_, _) ), cpp_ref_cast_of(M, stmt_expr(block(Is)), id(X), M1), is_list(Is), append(Pre, [expr(_, Last)], Is), nonvar(Last), Last = id(X), atom(X),   % ... AND ONE
    nb_current('$cpp_temps', Ts), is_list(Ts), select(tmp(X, XT, XD), Ts, Ts1), atom(XD), !, nb_setval('$cpp_temps', Ts1).   % CAST TO A REFERENCE (1.6.245): `S &&r = static_cast<S &&>(mk(3));' lives as long as r
%% ... where one before the last may make an object, and the declaration defines no type and deduces none (cpp_stmts/3)
cpp_decls_apart(base(_, Sp), Vs) :- is_list(Sp), \+ ( member(S, Sp), ( S == auto ; compound(S), arg(_, S, X), X = [_|_] ; compound(S), S = typedef(N), atom(N), catch(cpp_template(N, _, _), _, fail) ) ), append(Vs1, [_], Vs), member(var(_, _, I), Vs1), nonvar(I), ck_sub_term(C, I), compound(C), ( C = call(_, _) ; C = ccast(_, _, _) ; C = cast(_, _) ; C = braced_temp(_) ), !.
cpp_decl_alone(L, Sto, B, V, declaration(L, Sto, B, [V])).
%% THE TEMPORARIES THAT THE ARMS OF A REFERENCE'S CONDITIONAL MAKE LIVE AS LONG AS IT ([class.temporary]/6; 1.6.274): `S &&r = c ? static_cast<S &&>(mk(1)) : static_cast<S &&>(q);' and
%% `const int &i = c ? mk(1).v : q.v;' ended the arm's value with the statement, and r named a dead object with no word. Each is taken out of the statement's list with the flag that says that it was made
cpp_cond_exts(T, I, Es) :- ( T = ref(_, _) ; T = rref(_, _) ), nb_current('$cpp_temps', Ts), is_list(Ts), findall(X, cpp_arm_temp(I, value, X), Xs), Xs \== [], findall(tmp(X, XT, D), ( member(tmp(X, XT, D), Ts), memberchk(X, Xs) ), Es), member(tmp(_, _, D1), Es), nonvar(D1), D1 = flag(_, _), !,
    exclude(cpp_ext_taken(Xs), Ts, Ts1), nb_setval('$cpp_temps', Ts1).
%% ... reached through a cast to a reference, a member or an element, since an arm that is a value is elided into the reference's object (cpp_ext_temp/5)
cpp_arm_temp(E, _, _) :- var(E), !, fail.
cpp_arm_temp(cond(_, A, B), G, X) :- !, ( cpp_arm_temp(A, G, X) ; cpp_arm_temp(B, G, X) ).
cpp_arm_temp(member(B, _), _, X) :- !, cpp_arm_temp(B, part, X).
cpp_arm_temp(comma(_, B), G, X) :- !, cpp_arm_temp(B, G, X).
cpp_arm_temp(stmt_expr(block(Is)), G, X) :- !, is_list(Is), append(_, [expr(_, B)], Is), cpp_arm_temp(B, G, X).
cpp_arm_temp(E, _, X) :- ( E = ccast(_, T, B) ; E = cast(T, B) ), !, nonvar(T), ( T = ref(_, _) ; T = rref(_, _) ), cpp_arm_temp(B, part, X).
cpp_arm_temp(id(X), part, X) :- atom(X).
cpp_member_hoist(member(I, F), comma(S, member(M, F))) :- nonvar(I), ( I = comma(S, M) -> true ; cpp_member_hoist(I, comma(S, M)) ), !.
cpp_ref_cast_of(M, X, Y, M1) :- ( M = ccast(K, T, A), M1 = ccast(K, T, B) ; M = cast(T, A), M1 = cast(T, B) ), !, nonvar(T), ( T = ref(_, _) ; T = rref(_, _) ), ( nonvar(A), ( A = ccast(_, _, _) ; A = cast(_, _) ) -> cpp_ref_cast_of(A, X, Y, B) ; A = X, B = Y ).
cpp_member_rebase(member(B0, F), New, member(B1, F)) :- !, cpp_member_rebase(B0, New, B1).                                                       % which binds the temporary's member
cpp_member_rebase(_, New, New).
cpp_member_base(member(B0, _), B) :- !, cpp_member_base(B0, B).
cpp_member_base(B, B).
%% A CONDITIONAL'S ARM WHOSE MEMBER A REFERENCE BINDS (1.6.152; [class.temporary]/6.1, [expr.cond]/7): `(c ? Q(1) : Q(2)).v' -- the
%% arm's temporary of the statement, a functional cast's `$tmp_K', is the extended object, its flag gone, or a call's class value is
%% assigned to it; the arm's statements run in an `if', and one destructor runs at the reference's scope's end, as clang++'s
cpp_ext_arm(stmt_expr(block(Is)), X, Ts, XT, XD, Y, Is1) :- is_list(Is), append(Pre, [expr(_, Last)], Is), nonvar(Last), Last = id(Y), atom(Y),
    memberchk(tmp(Y, XT, D), Ts), ( nonvar(D), D = flag(F, XD) -> true ; F = none, XD = D ), atom(XD), !,
    exclude(cpp_ext_flag_set(F), Pre, Pre1), cpp_replace_ids(Pre1, [Y-id(X)], Is1).
cpp_ext_arm(A, X, _, XT, XD, none, [expr(0, assign('=', id(X), A))]) :- cpp_dtor_prvalue(A, XT, XD), !.
cpp_ext_flag_set(F, expr(_, assign('=', id(F1), int(1)))) :- F1 == F.
cpp_ext_taken(Ys, tmp(Y, _, _)) :- memberchk(Y, Ys).
cpp_size_by_init(arr(none, E), init(Items), arr(int(K), E)) :- \+ member(item(_, pack(_)), Items), !, findall(V, member(item(_, V), Items), Vs), cpp_elems_braced(E, Vs, Es), length(Es, K).
cpp_size_by_init(T, _, T).
%% THE ITEMS OF AN ARRAY OF AGGREGATES WHOSE ELEMENTS' BRACES ARE ELIDED, EACH IN BRACES (1.6.196; [dcl.init.aggr]/16): `R r[2] = {1, 2, 3, 4};' over
%% `struct R { W w; int k; }' and a W that constructs is `{{1, 2}, {3, 4}}', element by element, and the bound of `R r[] = {1, 2, 3, 4}' is 2
cpp_items_braced(ET, Items0, Items) :- \+ ( member(item(D, _), Items0), D \== [], D \== none ), findall(V, member(item(_, V), Items0), Vs0), cpp_vals_braced(ET, Vs0, Vs), Vs \== Vs0, !, findall(item([], V), member(V, Vs), Items).
cpp_items_braced(_, Items, Items).
cpp_vals_braced(ET, Vs0, Vs) :- cpp_class_of_type(ET, C), cpp_aggregate_class(C), member(V, Vs0), cpp_val_elided(ET, V), !, cpp_vals_braced_(Vs0, ET, Vs).
cpp_vals_braced(ET, Vs0, Vs) :- cpp_elems_braced(ET, Vs0, Vs).   % ... an array's elements that are arrays, `Q e[2][2] = {1, 2, 3, 4};' (1.6.214)
cpp_vals_braced_([], _, []).
cpp_vals_braced_([V|Vs0], ET, [init(Sub)|Vs]) :- cpp_val_elided(ET, V), findall(item([], X), member(X, [V|Vs0]), Is), catch(ccl_elide_record(ET, Is, Sub, Rest0), _, fail), !, cpp_elided_none(Rest0, Is), findall(X, member(item(_, X), Rest0), Rest), cpp_vals_braced_(Rest, ET, Vs).
cpp_vals_braced_([V|Vs0], ET, [V|Vs]) :- cpp_vals_braced_(Vs0, ET, Vs).
cpp_val_elided(ET, V) :- V \= init(_), ( cpp_class_of_type_of(V, D) -> cpp_class_of_type(ET, C), D \== C, \+ cpp_derives(D, C), \+ catch(cpp_conv_result(D, ET, _), _, fail) ; ccl_record_elided(ET, V) ).   % a class's value that is none of the element's, its first member's
%% ... the array's type by those items, where the declaration gives no bound
cpp_elem_values(Ctx, ET, T1, T2, init(Items), Es, T) :- !, findall(V, member(item(_, V), Items), Vs0), cpp_exprs(Ctx, Vs0, Es0), cpp_vals_braced(ET, Es0, Es), cpp_braced_bound(T1, T2, Es, T), cpp_bound_excess(T, Es).
cpp_elem_values(_, _, _, T, _, [], T).
cpp_braced_bound(arr(none, E), _, Vs, arr(int(K), E)) :- !, length(Vs, K).
cpp_braced_bound(_, T, _, T).
%% ... MORE ITEMS THAN THE ARRAY OF OBJECTS HAS ELEMENTS ([dcl.init.aggr]/19; 1.6.214): `T t[2] = {1, 2, 3};' over a class T made the third object past the array, with no word
%% (a constructor's own member initializer has its word elsewhere)
cpp_elems_held(B, Vs0, Vs) :- ( catch(ccl_const_eval(B, N), _, fail), integer(N), length(Vs0, K), K > N, length(Vs1, N), append(Vs1, _, Vs0) -> Vs = Vs1 ; Vs = Vs0 ).
cpp_place_of_this(P) :- ck_sub_term(X, P), nonvar(X), ( X = id(this) ; X == this ), !.
cpp_bound_excess(T, Vs) :- nb_getval('$cpp_in_lib', no), catch(( ccl_resolve_type(T, arr(NE, _)), NE \== none, ccl_const_eval(NE, N), integer(N) ), _, fail), length(Vs, K), K > N, !, cpp_refuse_prog(excess_elements(array)).
cpp_bound_excess(_, _).
%% ITS INITIALIZER IS MANIFESTLY CONSTANT-EVALUATED ([expr.const]/20; 0.197): a `const' integral local initialized by a
%% constant expression is usable in constant expressions, so its call is folded with std::is_constant_evaluated() true
%% (cpp_with_ce/1) and the folded value IS the initializer -- `constexpr bool ce = std::is_constant_evaluated();' was 0
cpp_note_const(B, N, T, I, I1) :- ccl_resolve_type(T, R), R = base(Q, _), memberchk(const, Q), \+ ccl_is_float(R),
    (   ccl_const_eval(I, V) -> I1 = I, cpp_constexpr_scalar(0, B, N, I, T)
    ;   ( B = base(BQ, _), memberchk(constexpr, BQ) -> BU = yes ; BU = no ), cpp_init_folds(BU, T, I, Ic), cpp_ub_watched(B, 0, [var(N, T, I)], catch(cpp_with_ce(cpp_const_value(Ic, V0)), _, fail)) -> ( V0 = bool(B) -> ( B == true -> V = 1 ; V = 0 ) ; V = V0 ),   % a CONSTEXPR CALL folds through the evaluator (0.104): libc++'s `constexpr _CCC __cat = __compute_comp_type(__type_kinds);'
        ( integer(V) -> I1 = int(V) ; V = big(_) -> I1 = int(V) ; I1 = I ), cpp_folded_words(I, I1)
    ;   cpp_trace(const_not_folded(N, I)), cpp_constexpr_folds(0, B, N, I, T), fail ), !,   % a constexpr local over a call that is not constexpr, refused (1.6.22)
    ccl_declare('$cv'(N), V), ( R = base(_, RS0) -> ( RS0 = [En], ( En = enum(Tg, _) ; En = enum_class(Tg, _) ), atom(Tg), Tg \== anon -> RS = [typedef(Tg)] ; RS = RS0 ), cpp_lconst_push('$cvt'(N)-base([], RS)) ; true ), cpp_lconst_push(N-V).   % ... with its type (1.6.214): `f(c)' in a lambda over a `const long c = 5;' called f(int); an enumeration's by its name: `ke == C::h' of a namespace's `enum class C' was `invalid operands to binary expression ('enum C' and 'l13::C')'
%% A `const' LOCAL AGGREGATE WITH A CONSTANT INITIALIZER IS A VALUE TO THE CONSTEXPR EVALUATOR (0.104), as a file-scope
%% one has been since 0.97 (cpp_note_local_agg/3): libc++'s `__get_comp_type' writes `constexpr _CCC __type_kinds[] =
%% {_StrongOrd, __type_to_enum<_Ts>()...};' and hands it to a constexpr function by reference
cpp_note_const(B, N, T, I, I) :- I \== none, atom(N), cpp_agg_usable(B), cpp_cx_value(T, I, Ic), cpp_eval_note_flt(T, Ic, V), !, ccl_declare('$cvf'(N), V), cpp_lconst_push('$cvf'(N)-V).   % A CONSTEXPR FLOATING LOCAL's value (0.258, cpp_eval_flt_const/2)
cpp_note_const(B, N, T, I, I1) :- I \== none, atom(N), cpp_agg_usable(B), nb_current('$cpp_in_lib', no), cpp_cx_pointer(T, I, V), !, nb_setval('$cpp_cx_seen', yes), cpp_note_local_agg(N, T, '$value'(V)),
    ( cpp_runtime_init(I), \+ cpp_eval_ref_type(T), cpp_eval_init_term(V, I1) -> true ; I1 = I ).   % a constexpr pointer's or reference's value (1.6.196, cpp_cx_pointer/3)
cpp_note_const(B, N, T, I, I1) :- I \== none, atom(N), cpp_const_agg_type(T), cpp_agg_usable(B), !, nb_setval('$cpp_ice_asked', no),
    (   catch(cpp_ce_goal(cpp_eval_init(T, I, [], _, AV)), Err, ( cpp_trace(const_agg_error(N, Err)), fail ))
    ->  ( nb_getval('$cpp_ice_asked', yes), nb_getval('$cpp_in_lib', no), cpp_eval_init_term(AV, I1) -> true ; I1 = I ), cpp_note_local_agg(N, T, I1), ( nb_current('$cpp_in_lib', no) -> nb_setval('$cpp_cx_seen', yes) ; true ), cpp_trace(const_local_agg(N))   % ... and the value itself where the evaluation asked whether it is a constant's (1.6.218)
    ;   I1 = I, cpp_trace(const_agg_not_folded(N, I)), cpp_agg_items_trace(I) ).
cpp_note_const(B, N, T, I, I) :- atom(N), cpp_agg_usable(B), cpp_const_pointer(T, I, V), !, cpp_note_local_agg(N, T, '$value'(V)).   % a constexpr pointer (1.6.196)
cpp_note_const(_, _, _, I, I).
%% AN AGGREGATE OF THE PROGRAM'S IS USABLE IN CONSTANT EXPRESSIONS ONLY WHERE IT IS `constexpr' ([expr.const]/4; 0.258): `const A a =
%% {3, 4}; static_assert(a.x == 3);' built where clang++ refuses it, at file scope too (cpp_fold_const_inits/5). A `const' one is no
%% value to the evaluator, and its name hides an outer one still; the declaration's specifiers say it (the declarator's type has
%% lost the word, ccl_constexpr_fold/2). The library's `const' tables stay values, as they were
cpp_agg_usable(_) :- nb_current('$cpp_in_lib', yes), !.
cpp_agg_usable(base(Q, _)) :- memberchk(constexpr, Q).
%% A CONSTEXPR LOCAL OF CLASS TYPE IS A VALUE TO THE EVALUATOR (0.257; [dcl.constexpr]/10: its initialization is a constant
%% expression): its constructor run by the evaluator where it is declared, manifestly constant-evaluated (cpp_eval_construct/4),
%% and the VALUE itself noted as a const local aggregate's initializer is (`'$value'(V)': a union's value has no initializer's
%% spelling); the program still builds the object at run time. `constexpr OptBool none, yes(true);' had no value, so
%% `static_assert(!none.has_value() && yes.has_value())' did not fold (within.cpp, libc++ 22) -- it passed unasked until a
%% condition that does not fold was refused
cpp_note_constexpr_object(N, T, CName, Args) :- atom(N), cpp_eval_watch, ( nb_current('$cpp_warns', Ws) -> true ; Ws = [] ), ( catch(cpp_with_ce(cpp_eval_construct(T, CName, Args, AV)), _, fail) -> nb_setval('$cpp_warns', Ws) ; nb_setval('$cpp_warns', Ws), fail ), !,   % (the object's own evaluation said its words, 1.6.294)
    cpp_note_local_agg(N, T, '$value'(AV)), ( nb_current('$cpp_in_lib', no) -> nb_setval('$cpp_cx_seen', yes) ; true ).
cpp_note_constexpr_object(N, _, _, _) :- ( atom(N), nb_current('$cpp_in_lib', no) -> cpp_object_faulted(N) ; true ).
%% ... and a constexpr array of class objects, `constexpr S loc[2] = {1, 2}; static_assert(loc[1].a == 2);' (1.6.196, cpp_const_array/3)
cpp_note_const_array(B, N, T, I0) :- ( I0 = init(_), cpp_agg_usable(B), cpp_const_array(T, I0, V) -> cpp_note_local_agg(N, T, '$value'(V)) ; true ).
%% ... and an aggregate class whose members construct (1.6.214): `constexpr H l{{7}, 8}; static_assert(l.d.v == 14);' was `not an integral constant expression'
cpp_note_const_object(B, N, T, I) :- ( nb_getval('$cpp_in_lib', no), atom(N), cpp_agg_usable(B), cpp_const_object(T, I, V) -> cpp_note_local_agg(N, T, '$value'(V)) ; true ).
%% A LOCAL'S NOTED AGGREGATE IS AN ENTRY OF THE FRAME THAT DECLARES IT, `'$lagg'(N)-agg(T, Init)' (0.257), as a local integral
%% constant's value is, `'$cv'(N)': the innermost open frame that holds the name decides (cpp_global_agg/2), so a parameter or a
%% local of the name hides it, in an inner block or in a body walked in the middle of its own, and it leaves with its block. It
%% was a global keyed by the name, `'$cpp_gagg:N'' marked `local', and read wherever ANY local of the name was in scope:
%% `int g(P p) { const int y = sq(p.x); ... }' after `constexpr P p(3, 4);' -- or `const P p = {3, 4};' since 0.104 -- in an
%% earlier function folded y from that object, 9 where it is 25; and a local note overwrote a file-scope constant's of the name
cpp_note_local_agg(N, T, Init) :- ccl_declare('$lagg'(N), agg(T, Init)), cpp_lconst_push('$lagg'(N)-agg(T, Init)).   % ... and the walk's, for a closure's body (0.258, cpp_encl_agg_member/4)
%% THE EVALUATION OF A CONSTANT EXPRESSION, std::is_constant_evaluated() and __libcpp_is_constant_evaluated() true in it
%% ('$cpp_eval_ce', cpp_eval_reduce/3), the flag put back as it was on success, failure and throw (0.197)
cpp_with_ce(G) :- ( nb_current('$cpp_eval_ce', W) -> true ; W = off ), nb_setval('$cpp_eval_ce', on),
    (   catch(G, X, ( nb_setval('$cpp_eval_ce', W), throw(X) )) -> nb_setval('$cpp_eval_ce', W) ; nb_setval('$cpp_eval_ce', W), fail ).
%% A LOCAL CONSTANT IS ITS BLOCK'S (0.195): the first clause above put it in the file's table of enumerators, before every
%% entry, and it stayed there when its body ended -- after `void f() { const int K = 3; }' a file-scope `int b[K];' over
%% `const int K = 8;' had 3 elements. It is an entry of the frame that declares it, `'$cv'(N)-V' (ccl_frame_constant/3),
%% and of the walk's own list ('$cpp_lconsts', ccl_body_constant/2), which a lambda's body reads, its frames set aside;
%% both leave where the block's walk ends, however it ends (cpp_in_frame/1, cpp_with_fsig/2).
cpp_lconst_push(P) :- cpp_lconsts_now(L), nb_setval('$cpp_lconsts', [P|L]).
cpp_note_encl_consts(C) :- cpp_lconsts_now(LC), ( LC == [] -> true ; retractall('$cpp_encl_consts'(C, _)), assertz('$cpp_encl_consts'(C, LC)) ).   % a closure's or a local class's (0.258, cpp_in_class/2)
cpp_agg_items_trace(init(Items)) :- !, forall(member(item(_, E), Items), ( catch(cpp_eval_effect(E, [], _, V), Err, ( V = error(Err) )) -> cpp_trace(agg_item(E, V)) ; cpp_trace(agg_item(E, failed)) )).   % under the trace: which item of a const aggregate the evaluator cannot take
cpp_agg_items_trace(_).
cpp_hidden_copy(T, V) :- nonvar(T), nonvar(V), V \= init(_), cpp_agg_one_own([item([], V)]), catch(cpp_class_of_type(T, C), _, fail), atom(C), cpp_agg_hidden_part(C), cpp_aggregate_shape(C), \+ cpp_has_ctors(C).
cpp_const_agg_type(T) :- catch(cpp_eval_agg_kind(T, _), _, fail), ccl_resolve_type(T, R), ( R = arr(_, ET) -> ( ccl_resolve_type(ET, arr(_, _)) -> cpp_const_agg_type(ET) ; ccl_resolve_type(ET, base(Q, _)), memberchk(const, Q) ) ; R = base(Q, _), memberchk(const, Q) ).   % an array of arrays too (1.6.196)
cpp_plain_init('$cpp_walked'(X), _, '$cpp_walked'(X)) :- !.
cpp_plain_init(ctor([init([_|_])]), T, _) :- cpp_paren_list_scalar(T).   % `C c({5});' (1.6.196)
cpp_plain_init(ctor([X]), _, X) :- !.
cpp_plain_init(ctor([]), T, Z) :- !, ( cpp_braced_scalar_type(T) -> cpp_zero_of(T, Z) ; Z = init([]) ).   % `int arr[9] = {}', `S s{}': an aggregate's empty list is value-initialization of every element (0.99: it had been the scalar zero, `sext i32 0 to [9 x i32]')
cpp_plain_init(init([item(_, X0)]), T, X) :- cpp_braced_scalar_type(T), !, cpp_brace_strip(X0, X).   % a braced SCALAR; a plain one-member struct, `S s = {7}', is the aggregate it looks like (0.99: it had been taken as its one item, `sext i32 7 to %struct.S')
cpp_plain_init(init([item([], X)]), T, X) :- nb_getval('$cpp_in_lib', no), cpp_hidden_copy(T, X), !.
cpp_plain_init(init([]), T, Z) :- cpp_braced_scalar_type(T), !, cpp_zero_of(T, Z).
cpp_plain_init(init(Items), T, init(Items1)) :- cpp_class_of_type(T, C), cpp_aggregate_class(C), cpp_agg_skip_bases(C, Items, Items1), Items1 \== Items, !.   % AN AGGREGATE WITH EMPTY BASES (0.121), below
cpp_plain_init(I, _, I).
%% A CLASS VALUE AS AN AGGREGATE'S ITEM converts to its member's or its element's scalar type through its conversion
%% function ([dcl.init.aggr]/4.2: the member is copy-initialized from the item; 0.168): `H h{[](int &x) { x = 7; }}'
%% over `struct H { void (*fp)(int &); }' takes the closure's invoker, where the closure's bytes reached the lowering
%% (`inttoptr %struct.lambda.1', which LLVM refused). The items are paired with the members by position, a nested list
%% with its own member or element; a list with a designator, or over a struct with an array member (whose brace
%% elision moves the positions), is left as it is, and so is a class with constructors, whose items are its
%% constructor's arguments. A local (cpp_decl_pieces), a global (cpp_vars), a braced return and a braced argument to a
%% plain struct or union parameter (cpp_copies_) ask it.
cpp_init_convs(T, I, I) :- I = init([item([], S)]), catch(ir_char_array_lit(T, S), _, fail), !.   % a character array's literal in braces of its own is no element (1.6.214; [dcl.init.string]/1): `struct S { char a[3]; }; S t = { { "ab" } };' was refused
cpp_init_convs(T, init(Items0), init(Items1)) :- once(ccl_resolve_type(T, R)), R = arr(_, ET), !, cpp_take_raw(Items0, Rs0), cpp_convs_elided(elems(ET), Items0, Rs0, Items, Rs),   % the written items, a literal's own (1.6.121)
    forall(nth0(K, Items, item(_, V)), cpp_item_at(V, ( cpp_raw_item(K, Rs, cpp_elem_int_ptr(ET, V)), cpp_narrow_item(ET, V) ))), findall(item(D, V1), ( nth0(K, Items, item(D, V)), once(cpp_raw_sub(K, Rs, cpp_init_conv(ET, V, V1))) ), Items1).   % each item asked as an element's (1.6.74, cpp_elem_int_ptr/2); a nested list with its own written items (1.6.122, cpp_raw_sub/3)
cpp_init_convs(T, init(Items), init(Items1)) :- once(ccl_resolve_type(T, RT)), ( RT = base(_, [struct(_, _)]) ; RT = base(_, [union(_, _)]) ), \+ ( cpp_class_of_type(T, C), \+ cpp_aggregate_class(C) ), \+ ( member(item(D, _), Items), D \== [], D \== none ),
    ccl_members_of(RT, Ms0), ccl_initialized_members(Ms0, Ms), findall(MT, member(member(MT, _, _), Ms), MTs), ( member(MT, MTs), ccl_resolve_type(MT, arr(_, _)) -> Arr = yes, ( cpp_agg_all_braced(MTs, Items) -> true ; \+ cpp_item_whole(Items) ) ; Arr = no ), !,   % AN ARRAY MEMBER WHOSE ITEMS ARE BRACED moves no position (1.6.122, cpp_agg_all_braced/2)
    cpp_take_raw(Items, Rs0), ( Arr == yes, cpp_agg_all_braced(MTs, Items) -> ItemsE = Items, Rs = Rs0 ; cpp_convs_elided(record(RT), Items, Rs0, ItemsE, Rs) ),   % a record member's items braced first, as the lowering takes them (1.6.69), and an array member's (1.6.196)
    forall(( nth0(K, ItemsE, item(_, V)), nth0(K, MTs, MT), Rs \== none ), cpp_raw_item(K, Rs, cpp_agg_written_call(T, K, cpp_item_int_ptr(MT, V)))),   % a literal's own (1.6.121)
    cpp_init_convs_(MTs, ItemsE, T, 0, Rs, Items1).
cpp_init_convs(T, I, I1) :- I \= init(_), cpp_sliced(T, I, I1), !.
%% ... A DESIGNATED ITEM NARROWS AS ANOTHER DOES ([dcl.init.list]/7; 1.6.279): `K y = {.a = 2.5};' was taken with a warning alone, in every place of such a list
cpp_init_convs(T, init(Items), _) :- nb_getval('$cpp_in_lib', no), Items = [item([field(_)|_], _)|_], cpp_narrow_designated(T, Items), fail.
cpp_init_convs(T, init(Items), init(Items1)) :- nb_getval('$cpp_in_lib', no), member(item([field(_)], V0), Items), ( cpp_overload_marker(V0) -> true ; cpp_list_converts(init([item([], V0)])) ), once(ccl_resolve_type(T, RT)), ccl_members_of(RT, Ms), !,   % `S d = {.f = g, .k = 2};', the set by its member's type (1.6.214)
    findall(item(D, V1), ( member(item(D, V), Items), ( D = [field(F)], once(member(member(MT, F, _), Ms)) -> ( cpp_list_converts(init([item([], V)])) -> cpp_init_conv(MT, V, V1) ; cpp_set_value(V, MT, V1) ) ; V1 = V ) ), Items1).
cpp_init_convs(_, I, I).
%% A DERIVED CLASS'S OBJECT WHERE A RECORD WITH NO CONSTRUCTOR IS INITIALIZED IS ITS BASE SUB-OBJECT ([dcl.init.general]/16.6.2, [class.copy.ctor]/14;
%% 1.6.196): `I b = e;', `I a[2] = {e, E(6)};' and `O o = {e, 3};' over `struct E : I' were `no viable conversion from 'E' to 'I'', programs
%% that clang++ builds
cpp_sliced(T, V, V1) :- cpp_class_of_type(T, TC), nonvar(V), ( V = move(X) -> Mv = yes ; X = V, Mv = no ), cpp_class_of_type_of(X, C), C \== TC, cpp_class_fits(C, TC),
    cpp_base_sub(C, TC, X, Sub), ( Mv == yes, \+ Sub = ccast(_, _, _) -> V1 = move(Sub) ; V1 = Sub ).
%% THE ITEMS OF A LIST THAT ELIDES BRACES, EACH AT ITS MEMBER OR ELEMENT (1.6.196; [dcl.init.aggr]/14 to 16; ccl_elide_record/4, ccl_arr_elide/3): over `struct
%% V { Dir d[2]; int n; }', `V b = {l, 1, 2};' and `V a[2] = {l, r, 3, 1, 2, 3};' built, an int for a Dir, since such a list was asked nothing; and
%% the written list goes with it, its items at their new places. A list that holds an array's own value is left as it is
cpp_convs_elided(K, Is0, Rs0, Is, Rs) :- \+ ( member(item(D, _), Is0), D \== [], D \== none ), member(item(_, V), Is0), V \= init(_), \+ ( K = elems(_), cpp_item_whole(Is0) ),
    ( K = elems(ET) -> catch(ccl_arr_elide(Is0, ET, Is), _, fail) ; K = record(RT), catch(ccl_elide_record(RT, Is0, Sub, Rest), _, fail), append(Sub, Rest, Is) ), Is \== Is0, !,
    ( Rs0 == none -> Rs = none ; cpp_elide_raw(Is, Is0, Rs0, Rs, _, _) -> true ; Rs = none ).
cpp_convs_elided(_, Is, Rs, Is, Rs).
cpp_elide_raw([], Is, Rs, [], Is, Rs).
cpp_elide_raw([item(_, W)|Es], [item(D, V)|Is0], [R|Rs0], [R1|Out], Is, Rs) :- ( W == V -> R1 = R, Is1 = Is0, Rs1 = Rs0 ; W = init(Sub), cpp_elide_raw(Sub, [item(D, V)|Is0], [R|Rs0], Sub1, Is1, Rs1), R1 = item([], init(Sub1)) ),
    cpp_elide_raw(Es, Is1, Rs1, Out, Is, Rs).
cpp_item_whole(Is) :- member(item(_, V), Is), V \= init(_), \+ ccl_string_item(V), catch(( ccl_type_of(V, T0), ccl_unref(T0, T), ccl_resolve_type(T, R) ), _, fail), R = arr(_, _), !.
cpp_init_convs_([MT|MTs], [item(D, V0)|Is], T, K, Rs, Is1) :- nb_getval('$cpp_in_lib', no), cpp_ref_made(MT, V0, V), !, cpp_init_convs_([MT|MTs], [item(D, V)|Is], T, K, Rs, Is1).   % a reference member's array (1.6.214)
cpp_init_convs_([MT|MTs], [item(D, V)|Is], T, K, Rs, [item(D, V1)|Is1]) :- !, cpp_item_at(V, ( cpp_ref_init_check(MT, V), cpp_item_int_ptr(MT, V), cpp_narrow_item(MT, V) )),   % at the item's own line (1.6.122); a reference member's item judged as a declaration's initializer is (1.6.133, cpp_ref_init_check/2)
    ( V = init(_), catch(ccl_resolve_type(MT, arr(_, _)), _, fail) -> once(cpp_agg_written_call(T, K, cpp_raw_sub(K, Rs, cpp_init_conv(MT, V, V1)))) ; once(cpp_raw_sub(K, Rs, cpp_init_conv(MT, V, V1))) ),
    K1 is K + 1, cpp_init_convs_(MTs, Is, T, K1, Rs, Is1).
cpp_init_convs_(_, Is, _, _, _, Is).
%% ... A NESTED LIST HAS ITS OWN WRITTEN ITEMS (1.6.122): the written list of the level above holds the nested one at its place, and
%% the nested level takes it (cpp_take_raw/2), so that a literal in an array member's list is told from a class's enumerator there
%% too -- `S s = {{S::A, 1}, 3};' over `E arr[2]' built, the 1 a B, where clang++ says `cannot initialize an array element of type
%% 'E' with an rvalue of type 'int'', the type as the member's declaration writes it (cpp_agg_written_call/3)
cpp_raw_sub(K, Rs, G) :- ( Rs \== none, nth0(K, Rs, item(_, R)), compound(R), R = init(RIs) -> nb_setval('$cpp_raw_items', RIs) ; nb_setval('$cpp_raw_items', none) ),
    ( catch(G, X, ( nb_setval('$cpp_raw_items', none), throw(X) )) -> nb_setval('$cpp_raw_items', none) ; nb_setval('$cpp_raw_items', none), fail ).
%% ... A STRUCT WITH AN ARRAY MEMBER IS ASKED WHERE NO BRACE IS ELIDED (1.6.122; [dcl.init.aggr]/15): each item at an array's or a
%% record's member is a list of its own, so that the items stand at their members' places -- `S s = {{1, 2}};' over `E arr[2]' of
%% a class's enumeration built, clang++'s `cannot initialize an array element of type 'E' with an rvalue of type 'int'', and
%% `{{300, 1}, 2}' over `char a[2]' narrowed with no word. A list that elides a brace is left as it is, as it was
cpp_agg_all_braced([], _) :- !.
cpp_agg_all_braced(_, []) :- !.
cpp_agg_all_braced([MT|MTs], [item(_, V)|Is]) :- ( catch(ccl_resolve_type(MT, RT), _, fail), ( RT = arr(_, _) ; RT = base(_, [struct(_, _)]) ; RT = base(_, [union(_, _)]) ) -> V = init(_) ; true ), cpp_agg_all_braced(MTs, Is).
%% ... AN ITEM THAT IS A LITERAL FOR A CLASS'S ENUMERATION IS NO ENUMERATOR (1.6.121; [dcl.init.aggr]/4.2, [conv.integral]): the
%% desugared items hold a class's enumerators as their values (cpp_enum_kept/3), and the written list's items, of the same count,
%% tell `{Up, 1}' from `{Up, Down}' (cpp_enum_raw_call/2): `Dir a[2] = {Up, 1};' in a member was taken, the 1 a Down. The local's
%% and the global's written list (cpp_raw_items_call/2) serves its own level; a nested list's is none
cpp_raw_items_call(I, G) :- ( compound(I), I = init(Items) -> R = Items ; R = none ), ( nb_current('$cpp_raw_items', R0) -> true ; R0 = none ), nb_setval('$cpp_raw_items', R),
    ( catch(G, X, ( nb_setval('$cpp_raw_items', R0), throw(X) )) -> nb_setval('$cpp_raw_items', R0) ; nb_setval('$cpp_raw_items', R0), fail ).
cpp_take_raw(Items, Rs) :- ( nb_current('$cpp_raw_items', Rs0), is_list(Rs0), length(Rs0, N), length(Items, N) -> Rs = Rs0 ; Rs = none ), nb_setval('$cpp_raw_items', none).
cpp_raw_item(K, Rs, G) :- Rs \== none, nth0(K, Rs, item(_, R)), R \= init(_), !, cpp_enum_raw_call(R, G).
cpp_raw_item(_, _, G) :- call(G).
cpp_agg_written_call(T, K, G) :- cpp_class_of_type(T, C), atom(C), catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail),
    findall(T0, ( member(member(T0, N0, _), Ms), N0 \== anon, \+ cpp_static_type(T0, _) ), RTs), nth0(K, RTs, RT0), !, cpp_enum_written_call(RT0, G).   % the member's written type (1.6.121)
cpp_agg_written_call(_, _, G) :- call(G).
cpp_init_conv(MT, init(Is), V) :- !, cpp_init_convs(MT, init(Is), V).
%% ... AN ITEM OF PARENTHESIZED VALUES IS ITS VALUE AGAIN ONCE THE NARROWING IS ASKED (1.6.196; [dcl.init.general]/16.6.2.2): the cast that
%% cpp_paren_items/3 wrote kept the lowering's words of the conversion back, `P p(300, 1);' of C++20 said none where clang++ says
%% `implicit conversion from 'int' to 'signed char' changes value from 300 to 44'
cpp_init_conv(MT, cast(base(Q, _), A), V) :- is_list(Q), memberchk(paren_item, Q), !, cpp_init_conv(MT, A, V).
cpp_init_conv(MT, V, V1) :- ( V = id(_) ; V = scoped(_, _) ; V = addr(_) ; V = '$staticfn'(_, _) ; V = '$memaddr'(_, _) ), cpp_set_value(V, MT, V1), V1 \== V, !.   % an item that names an overload set or a function template, by its element's or its member's type (1.6.214)
cpp_init_conv(MT, V, V1) :- cpp_sliced(MT, V, V1), !.
cpp_init_conv(MT, V, V1) :- \+ ( cpp_class_of_type(MT, TC), cpp_has_ctors(TC) ), cpp_class_of_type_of(V, C), !, ( cpp_closure_constant(V, C, MT, Inv) -> V1 = addr(id(Inv)) ; cpp_conv_to(V, MT, V1) ).
cpp_init_conv(_, V, V).
%% ... AND AN ITEM OF A POINTER FOR A SCALAR MEMBER, OR OF A SCALAR FOR A POINTER MEMBER, IS clang++'S WORDS OF A MEMBER
%% SUBOBJECT (1.6.67; [dcl.init.aggr]/4.2, [conv.ptr]; cpp_int_ptr_check/3's site of a member's initializer): `S s{d};'
%% over `struct S { int *m; }' and a double d was the lowering's `no viable conversion from 'double' to 'int *''
cpp_item_int_ptr(MT, init([item([], V)])) :- V \= init(_), MT \= ref(_, _), MT \= rref(_, _), catch(cpp_braced_scalar_type(MT), _, fail), !, cpp_item_int_ptr(MT, V).
cpp_item_int_ptr(MT, V) :- ( V \= init(_), \+ MT = ref(_, _), \+ MT = rref(_, _), \+ cpp_class_of_type(MT, _) -> cpp_int_ptr_check(member_init, MT, V) ; true ).
%% ... AND AN ARRAY'S ITEM IS AN ARRAY ELEMENT'S (1.6.74; [dcl.init.aggr]/4.2): `long a[2] = {1, &v};' built, the address's bits the
%% element; clang++'s `cannot initialize an array element of type 'long' with an rvalue of type 'int *''
cpp_elem_int_ptr(ET, init([item([], V)])) :- V \= init(_), catch(cpp_braced_scalar_type(ET), _, fail), !, cpp_elem_int_ptr(ET, V).   % a scalar's item in braces of its own (1.6.196)
cpp_elem_int_ptr(ET, V) :- ( V \= init(_), \+ ET = ref(_, _), \+ cpp_class_of_type(ET, _), \+ catch(ccl_resolve_type(ET, arr(_, _)), _, fail) -> cpp_int_ptr_check(element, ET, V) ; true ).
%% A NARROWING CONVERSION IN A BRACED LIST IS REFUSED IN CLANG++'S WORDS ([dcl.init.list]/7; 1.6.75): `int x{2.5};', `char c{300};',
%% `unsigned u{-1};', `S s{2.5};', `int a[2] = {1, 2.5};', `f({2.5})', `return {2.5};', `x = {2.5};', `new int{2.5}', a default
%% member initializer `int m{2.5};', a global's and `float f{d}' over a double built, the value converted. The words are clang++'s
%% three: `type 'double' cannot be narrowed to 'int' in initializer list' for a floating value to an integer type and a pointer
%% to bool; `constant expression evaluates to 300 which cannot be narrowed to type 'char'' for a constant that the target does not
%% hold -- an integer out of its range, one that a floating type does not hold exactly, a floating value out of a narrower
%% floating type's range --; and `non-constant-expression cannot be narrowed from type 'long' to 'int' in initializer list'
%% otherwise. A floating constant is one of literals and operators alone. The program's C++ alone (cpp_cxx_strict/0)
cpp_braced_narrow(I, T, X) :- ( compound(I), I = init([item(_, V)]), cpp_braced_scalar_type(T) -> cpp_narrow_entity(T, X, T1), cpp_item_at(V, cpp_narrow_check(T1, X)) ; true ).   % at the value's own line (1.6.122): `int x{' over `2.5};' on the next line said the statement's
cpp_narrow_item(T, init([item([], X)])) :- X \= init(_), cpp_braced_scalar_type(T), !, cpp_narrow_entity(T, X, T1), cpp_narrow_check(T1, X).   % a scalar's braced item, `{ 1, {d} }' (1.6.100; [dcl.init.aggr]/4.2, it was taken)
cpp_narrow_item(T, V) :- ( V \= init(_), cpp_braced_scalar_type(T) -> cpp_narrow_check(T, V) ; true ).
cpp_narrow_check(T, X) :- ( nb_getval('$cpp_in_lib', no), cpp_cxx_strict, cpp_narrow_told(T, X, W) -> cpp_refuse_stmt(W) ; true ).
%% ... WHAT THE VALUE INITIALIZES (1.6.295; clang 23's DiagnoseNarrowingInInitList): a reference's own item -- a constructor's parameter, an aggregate's member, and a class's value in braces -- has the flag `-Wc++11-narrowing-const-reference';
%% another value in braces initializes the temporary that the reference binds
cpp_narrow_entity(T, X, T1) :- ( cpp_narrow_refd(T), \+ catch(cpp_class_of_type_of(X, _), _, fail) -> ccl_unref(T, T1) ; T1 = T ).
cpp_narrow_refd(T) :- ( T = ref(_, _) ; T = rref(_, _) ; catch(once(ccl_resolve_type(T, R)), _, fail), ( R = ref(_, _) ; R = rref(_, _) ) ), !.
cpp_narrow_told(T, X, W) :- catch(cpp_narrow_words(T, X, W0), _, fail), ( catch(( ccl_unref(T, T1), ccl_resolve_type(T1, RT), cpp_enum_place(RT, _) ), _, fail) -> W = narrow_enum(W0) ; W = W0 ), !.
cpp_enum_underlying(RT, X, U) :- cpp_enum_place(RT, EA), cpp_enum_fixed(RT), \+ ( catch(ccl_type_of(X, XT), _, fail), XT \== unknown, catch(ccl_resolve_type(XT, RX), _, fail), cpp_enum_source(X, RX, EA) ),
    RT = base(_, [E]), arg(1, E, Tag), arg(2, E, Ms0), ( catch(ccl_enum_tag_members(Tag, Ms0, Ms), _, fail), is_list(Ms), memberchk(enum_base(B), Ms) -> ccl_resolve_type(B, U) ; U = base([], [int]) ), !.
cpp_narrow_words(T0, X, W) :- ccl_unref(T0, T), catch(ccl_resolve_type(T, RT0), _, fail), \+ cpp_class_of_type(T, _), ( cpp_enum_type(RT0, _) -> cpp_enum_underlying(RT0, X, RT) ; RT = RT0 ), ( ccl_is_arith(RT) ; cpp_bool_res(RT) ),   % an enumeration of a fixed type narrows as its type does (1.6.196)
    catch(ccl_type_of(X, XT0), _, fail), nonvar(XT0), XT0 \== unknown, ccl_unref(XT0, XT), catch(ccl_resolve_type(XT, RX), _, fail), \+ cpp_class_of_type(XT, _),
    cpp_narrow_kind(RX, RT, X, K), ( cpp_string_literal(X, LT) -> XT1 = LT ; XT1 = XT ), ( cpp_narrow_refd(T0) -> T2 = ref([], T) ; T2 = T ), cpp_narrow_term(K, XT1, T2, W), !.
%% ... A CLASS'S VALUE by the result of the conversion function that is chosen ([dcl.init.list]/7, [over.ics.user]/1; 1.6.295): `int i{p};' over `operator unsigned()' built with no word
cpp_narrow_words(T0, X, W) :- nb_getval('$cpp_in_lib', no), X \= init(_), cpp_ics_arg(X, V), V = v(b(_, class(_)), _, _, _, _), ccl_unref(T0, T), \+ cpp_narrow_explicit(X, T), cpp_ics_type(T, N), N \= b(_, class(_)), cpp_ics_of(N, T, V, user, S), S = user(cv(_, R, _, _), _), ccl_unref(R, R1), \+ cpp_class_of_type(R1, _),
    cpp_narrow_words(T0, deref(cast(ptr([], R1), int(0))), W), !.
%% ... `double d{a};' asks the explicit conversion functions too, and one to the type itself is the best ([over.match.conv]/1; 1.6.300): it was narrowed from the implicit one's int since 1.6.295, a valid program refused
cpp_narrow_explicit(X, T) :- nb_current('$cpp_narrow_how', direct), cpp_class_of_type_of(X, D), catch(ccl_resolve_type(T, RT), _, fail), cpp_conv_member_(exact, explicit, D, RT, _, _, _), !.
cpp_narrow_direct(G) :- ( nb_current('$cpp_narrow_how', H) -> true ; H = copy ), nb_setval('$cpp_narrow_how', direct), ( catch(G, E, true) -> R = yes ; R = no ), nb_setval('$cpp_narrow_how', H), ( nonvar(E) -> throw(E) ; R == yes ).
cpp_narrow_kind(RX, RT, _, type) :- ccl_is_float(RX), \+ ccl_is_float(RT), !.
cpp_narrow_kind(RX, RT, _, type) :- ( RX = ptr(_, _) ; RX = arr(_, _) ; RX = memptr(_, _, _) ), cpp_bool_res(RT), !.
cpp_narrow_kind(RX, RT, X, K) :- ccl_is_float(RX), ccl_is_float(RT), !, ccl_size_of(RX, SX), ccl_size_of(RT, ST), SX > ST, ( cpp_fp_const(X, F) -> \+ cpp_fp_fits(F, ST), format(atom(V), '~6e', [F]), K = const(V) ; K = nonconst ).
cpp_narrow_kind(RX, RT, X, K) :- cpp_int_like(RX), ccl_is_float(RT), !, ( cpp_int_const(X, V) -> ccl_size_of(RT, ST), \+ cpp_int_exact_in_float(V, ST), K = const(V) ; K = nonconst ).
cpp_narrow_kind(RX, RT, X, _) :- ccl_is_integer(RX), ccl_is_integer(RT), cpp_bitfield_width(X, W), cpp_bits_fit(RX, W, RT), !, fail.   % A BIT-FIELD WHOSE WIDTH THE TARGET HOLDS (1.6.97; [dcl.init.list]/7.4) narrows not
cpp_narrow_kind(RX, RT, X, K) :- cpp_int_like(RX), ( ccl_is_integer(RT) ; cpp_bool_res(RT) ), \+ cpp_int_subset(RX, RT), !, ( catch(ccl_const_eval(X, big(A)), _, fail) -> ( cpp_bool_res(RT) -> true ; ccl_size_of(RT, ST), ( ST < 8 -> true ; ST =:= 8, ir_signed(RT) ) ), K = const(A) ; cpp_int_const(X, V) -> \+ cpp_int_in(V, RT), K = const(V) ; K = nonconst ).
cpp_narrow_term(type, XT0, T, narrow_type(SX, ST)) :- cpp_top_unqual(XT0, XT), ir_type_aka(XT, SX), cpp_narrow_spell(T, ST).   % the source's type as an rvalue's, its top-level qualifiers off: `double' for a `const double'
cpp_narrow_term(nonconst, XT0, T, narrow_nonconst(SX, ST)) :- cpp_top_unqual(XT0, XT), ir_type_aka(XT, SX), cpp_narrow_spell(T, ST).
cpp_narrow_term(const(V), _, T, narrow_const(V, ST)) :- cpp_narrow_spell(T, ST).
cpp_narrow_spell(ref(_, T), cref(ST)) :- !, cpp_narrow_spell(T, ST).
cpp_narrow_spell(T, ST) :- T = base([], [decltype(_)]), catch(cpp_written_words(T, T, ST0), _, fail), !, ST = ST0.   % `decltype(v){d}' by its written type and its aka (1.6.80)
cpp_narrow_spell(T, ST) :- cpp_top_unqual(T, T1), ir_type_aka(T1, ST).   % (with no qualifier of its own, 1.6.295: `const int i{d};' was `to 'const int'')
cpp_bool_res(R) :- R = base(_, S), is_list(S), ( memberchk(bool, S) ; memberchk('_Bool', S) ), !.
cpp_int_like(R) :- ( ccl_is_integer(R) ; cpp_enum_type(R, _) ), !.
%% ... a bit-field's width: a member named through an object or a pointer, whose declaration in its record gives a width that folds
cpp_bitfield_width(X, W) :- ( X = member(O, F) -> catch(ccl_type_of(O, OT0), _, fail) ; X = arrow(P, F), catch(ccl_type_of(P, PT), _, fail), catch(ccl_resolve_type(PT, ptr(_, OT0)), _, fail) ),
    atom(F), ccl_unref(OT0, OT), catch(ccl_members_of(OT, Ms), _, fail), cpp_member_width(Ms, F, W0), W0 \== none, catch(ccl_const_eval(W0, W), _, fail), integer(W).
%% ... one of an anonymous struct or union in it too (1.6.196)
cpp_member_width(Ms, F, W) :- memberchk(member(_, F, W0), Ms), !, W = W0.
cpp_member_width(Ms, F, W) :- member(member(base(_, [S]), A, _), Ms), atom(A), sub_atom(A, 0, _, _, '$anon'), compound(S), S =.. [_, _, Ms1], is_list(Ms1), cpp_member_width(Ms1, F, W), !.
%% ... and whether the target holds every value of an integer of that width and of the source's sign
cpp_bits_fit(RX, W, RT) :- ccl_size_of(RX, SX), W < 8 * SX, ccl_size_of(RT, ST), N is 8 * ST, ( ir_signed(RX) -> ir_signed(RT), W =< N ; ir_signed(RT) -> W =< N - 1 ; W =< N ).
cpp_int_const(X, V) :- catch(ccl_const_eval(X, V0), _, fail), integer(V0), V = V0.
cpp_int_const(X, V) :- \+ catch(ccl_const_eval(X, _), _, fail), once(( ck_sub_term(Y, X), nonvar(Y), ( Y = call(_, _) ; Y = construct(_, _) ) )), catch(cpp_const_value(X, V0), _, fail), integer(V0), !, V = V0.   % a constexpr function's call and a lambda's, `char c{f(3)}' (1.6.218): refused, a program that clang++ builds
cpp_int_in(V, RT) :- cpp_bool_res(RT), !, ( V =:= 0 ; V =:= 1 ).
cpp_int_in(V, RT) :- ccl_size_of(RT, ST), B is 8 * ST, ( B >= 64 -> ( ir_signed(RT) -> true ; V >= 0 ) ; ir_signed(RT) -> Lo is -(2 ** (B - 1)), Hi is 2 ** (B - 1) - 1, V >= Lo, V =< Hi ; Hi is 2 ** B - 1, V >= 0, V =< Hi ).   % a 64-bit type's bounds are cocolog's own, whose integers stop there
cpp_int_exact_in_float(V, ST) :- ( ST =:= 4 -> M = 24 ; ST =:= 8 -> M = 53 ; M = 64 ), ( M >= 63 -> true ; A is abs(V), cpp_mantissa_fits(A, M) ).
cpp_mantissa_fits(A, M) :- ( A < 2 ** M -> true ; A mod 2 =:= 0, A1 is A // 2, cpp_mantissa_fits(A1, M) ).
cpp_fp_const(X, F) :- catch(cpp_fp_fold(X, F0), _, fail), number(F0), !, F is float(F0).
cpp_fp_const(X, F) :- catch(cpp_eval_expr(X, [], flt(_, F0)), _, fail), number(F0), F is float(F0).   % a constexpr object of a block or of a class, a constexpr function's call (1.6.196): `constexpr double d = 2.0; float x{d};' was refused, a program that clang++ builds
cpp_fp_fold(float(F), F) :- !, number(F).
cpp_fp_fold(ldbl(F0), F) :- !, ( number(F0) -> F = F0 ; atom(F0), atom_number(F0, F) ).   % a long double literal, `1.5L', its text kept, `ldbl('1.5')'
cpp_fp_fold(X, F) :- compound(X), X =.. [K, V], memberchk(K, [int, long, llong, uint, ulong, ullong]), integer(V), !, F = V.
cpp_fp_fold(neg(X), F) :- !, cpp_fp_fold(X, F0), F is -F0.
cpp_fp_fold(id(N), F) :- atom(N), \+ cpp_local(N), ccl_consts_float(N, E), !, cpp_fp_fold(E, F).   % a constexpr floating object of the program's, by its initializer (1.6.89): `float f{cd};' over `constexpr double cd = 1.5;' is a constant that fits
cpp_fp_fold(pos(X), F) :- !, cpp_fp_fold(X, F).
cpp_fp_fold(bin(Op, A, B), F) :- memberchk(Op, ['+', '-', '*', '/']), !, cpp_fp_fold(A, FA), cpp_fp_fold(B, FB), FA1 is float(FA), FB1 is float(FB), ( Op == '+' -> F is FA1 + FB1 ; Op == '-' -> F is FA1 - FB1 ; Op == '*' -> F is FA1 * FB1 ; FB1 =\= 0.0, F is FA1 / FB1 ).
cpp_fp_fold(cast(T, X), F) :- catch(ccl_resolve_type(T, R), _, fail), ccl_is_float(R), !, cpp_fp_fold(X, F).   % `long double' too, which ccl_is_float/1 names (1.6.83: a second test of double and float, beside it, changed nothing)
cpp_fp_fits(F, ST) :- ( F =\= F -> true ; A is abs(F), ( A =:= inf -> true ; ST =:= 4 -> A =< 3.4028234663852886e38 ; A =< 1.7976931348623157e308 ) ).
%% A CAPTURELESS LAMBDA'S CONVERSION TO A POINTER TO FUNCTION is the address of its static invoker `lambda.K.fn', which
%% its conversion function returns (cpp_lambda_'s `Conv'): a constant, so an aggregate's item that is one calls nothing
%% at run time, and a global that holds one is constant-initialized, as clang has it (0.168)
cpp_closure_constant(compound_lit(_, init([])), C, MT, Inv) :- atom(C), atom_concat(C, '.fn', Inv), '$cpp_out'(Inv, function(_, _, _, Inv, _, _, _)), cpp_closure_class(C),
    once(ccl_resolve_type(MT, ptr(_, F))), once(ccl_resolve_type(F, fn(_, _, _))).
cpp_braced_scalar_type(T) :- \+ cpp_class_of_type(T, _), ( ccl_resolve_type(T, R) -> true ; R = T ),   % the resolver's FIRST answer (it has more on backtracking, and `R \= arr(_, _)' had backtracked into one that was not the array)
    R \= arr(_, _), R \= base(_, [struct(_, _)]), R \= base(_, [union(_, _)]), R \= base(_, [class(_, _, _, _)]), R \= base(_, [vec(_, _, _)]).   % a VECTOR's braced list is its lanes, the rest zero, as clang has it (0.162): `v4 a{5}' is {5, 0, 0, 0}, never the splat
cpp_zero_of(T, Z) :- ( nb_getval('$cpp_in_lib', no), catch(ccl_resolve_type(T, RT), _, fail), cpp_enum_place(RT, _) -> Z = cast(T, int(0)) ; ccl_resolve_type(T, ptr(_, _)) -> Z = nullptr ; ccl_nullptr_type(T) -> Z = nullptr ; ccl_is_float(T) -> Z = float(0.0) ; Z = int(0) ).
%% THE DEFAULT MEMBER INITIALIZERS of the aggregate's class come along (0.112): from the caller that knows the class
%% (cpp_member_from), else from the object's type; a member with no item takes its own ([dcl.init.aggr]/5.1)
%% BRACES AROUND A VALUE OF THE AGGREGATE'S OWN CLASS, or of one derived from it, COPY IT ([dcl.init.list]/3.2; 1.6.196): `P b{ a };' over `struct P { int n; std::string s; }' was `assigning to 'int' from incompatible type 'P'',
%% `R g2{ g };' of a plain struct at file scope `no viable conversion from 'R' to 'int''. An object's, a member's and a temporary's
cpp_own_braces(T, I, E) :- nonvar(I), I = init([item(Ds, E)]), ( Ds == [] ; Ds == none ), nonvar(E), E \= init(_), !, cpp_own_t(T, T1), cpp_own_class_value(T1, E).
%% ... the type as the scope has it: `dd::B<int> b = { 3 };' beside a class B of the file's own asked the instance by its bare name, `template_without_body('B')' (1.6.215)
cpp_own_t(T, T1) :- nonvar(T), ( catch(cpp_type(T, T0), error(not_lowered(_), _), fail) -> T1 = T0 ; T1 = T ).
cpp_own_class_value(T, E) :- cpp_class_of_type(T, C), !, cpp_aggregate_class(C), ( cpp_own_named(E, T1) -> cpp_class_of_type(T1, D) ; cpp_class_of_type_of(E, D) ), ( D == C -> true ; cpp_derives(D, C) ), !.
cpp_own_class_value(T, E) :- catch(once(ccl_resolve_type(T, T0)), _, fail), T0 = base(_, [struct(N, _)]), ( cpp_own_named(E, T1) -> true ; catch(ccl_type_of(E, T1), _, fail) ), T1 \== unknown, ccl_unref(T1, T2), catch(once(ccl_resolve_type(T2, T3)), _, fail), T3 = base(_, [struct(N1, _)]), N1 == N.   % the type first, the pattern after (1.6.215): asked by the pattern, an enumeration's name answered a struct, and `return {C::y};' lost its word of a scalar's braces
cpp_own_named(braced_temp(call(id(N), _)), base([], [typedef(N)])) :- atom(N), ( catch(ccl_typedef_of(N, _), _, fail) -> true ; catch(ccl_tag(N, _), _, fail) ), !.   % `R{ 3, 4 }', a type's name and braces
%% ... of a base that is not public, or of one of several, by a static_cast to the reference that a copy binds, whose access the lowering asks (1.6.214; ir_base_conv/4)
cpp_base_sub(D, C, E, X) :- ( cpp_slice_asked(D, C, E, X) -> true ; X = deref(cast(ptr([], base([], [typedef(C)])), addr(E))) ).
cpp_slice_asked(D, C, E, ccast(static, RT, E)) :- nb_getval('$cpp_in_lib', no), atom(D), atom(C), findall(P, ir_base_paths(D, C, P), Ps), ( Ps = [_, _|_] -> true ; Ps = [P1], member(h(X, Y), P1), cpp_base_access(X, Y, A), A \== (public) ), !,
    ( ( cpp_arg_lvalue(E) ; cpp_sdecl(C, copy_ctor, _), \+ cpp_sdecl(C, move_ctor, _) ) -> RT = ref([], base([const], [typedef(C)])) ; RT = rref([], base([], [typedef(C)])) ).
%% ... and those of a list's items, an array's elements' and a record's members', inside it: `R ar[2] = { { g }, g };', `Z z{ 1, { g } };'
cpp_own_lists(T, I, I1) :- nonvar(I), I = init(Is), is_list(Is), member(item(_, V), Is), nonvar(V), V = init(_), !, cpp_own_t(T, T1), cpp_own_list(T1, I, I1), I1 \== I.
cpp_own_list(T, I, E) :- cpp_own_braces(T, I, E0), !, E = E0.
cpp_own_list(T, init(Is), init(Js)) :- ( cpp_class_of_type(T, C) -> cpp_aggregate_class(C), cpp_class_l(C, cls(_, Ms, _, _, _)), K = ms(Ms) ; catch(once(ccl_resolve_type(T, R)), _, fail), ( R = arr(_, E) -> K = el(E) ; ccl_members_of(R, Ms), K = ms(Ms) ) ), !, cpp_own_items(Is, K, Js).
cpp_own_list(_, I, I).
cpp_own_items([item(Ds, V)|Is], K, [item(Ds, W)|Js]) :- ( Ds == [] ; Ds == none ), ( K = el(E) -> T = E, K1 = K ; K = ms([member(T, _, _)|Ms]), K1 = ms(Ms) ), !, cpp_own_list(T, V, W), cpp_own_items(Is, K1, Js).
cpp_own_items(Is, _, Is).
cpp_aggregate_inits(_, [E], Obj, L, Inits) :- E \= init(_), E \= '$anon_item'(_, _), E \== '$no_item', cpp_agg_obj_class(Obj, OC), cpp_class_of_type_of(E, D), ( D == OC -> true ; cpp_derives(D, OC) ), !,
    cpp_member_from(base([], [typedef(OC)]), Obj, E, L, Inits, []).
cpp_aggregate_inits(Data0, Es00, Obj, L, Inits) :- cpp_agg_obj_class(Obj, OC), cpp_agg_empty_made(OC), cpp_direct_bases(OC, Bs), cpp_agg_with_bases(OC, Data0, Data1), !,
    cpp_paren_values(Es00, Es0), ( cpp_agg_defaults(Obj, Defs0) -> true ; Defs0 = [] ), ( Defs0 \== [] -> cpp_agg_dmis(OC, Obj, Defs0, Defs) ; Defs = Defs0 ),
    cpp_agg_listed(Es00, Es0, ( cpp_agg_base_inits(Bs, OC, Es0, Data1, Defs, Obj, L, Data, Es, Inits0), cpp_agg_inits(Data, Es, Defs, Obj, L, Inits1) )), append(Inits0, Inits1, Inits).
cpp_aggregate_inits(Data0, Es00, Obj, L, Inits) :- cpp_paren_values(Es00, Es0), ( cpp_agg_defaults(Obj, Defs0) -> true ; Defs0 = [] ),
    ( cpp_agg_obj_class(Obj, OC) -> cpp_agg_skip_bases(OC, Es0, Es1), cpp_agg_with_bases(OC, Data0, Data1) ; Es1 = Es0, Data1 = Data0 ),
    ( atom(OC), Defs0 \== [] -> cpp_agg_dmis(OC, Obj, Defs0, Defs) ; Defs = Defs0 ),
    ( atom(OC), '$cpp_union'(OC) -> cpp_union_agg(Data1, Es1, Defs, Data, Es) ; Data = Data1, Es = Es1 ),
    cpp_agg_listed(Es00, Es0, cpp_agg_inits(Data, Es, Defs, Obj, L, Inits)).
%% ... WHOSE ITEMS NARROW NOT, WHERE THEY ARE A LIST'S ([dcl.init.list]/7; 1.6.295): `D d{1, 2.5};' over `struct B { int a, b; }; struct D : B { };' was built, with the warning of the constant alone, and so was each object with a
%% base that a member, an argument, a return or an element made; a parenthesized value's conversion may narrow
cpp_agg_listed(Es00, Es0, G) :- ( nb_current('$cpp_agg_list', K0) -> true ; K0 = no ), ( nb_current('$cpp_agg_asked', yes) -> nb_setval('$cpp_agg_asked', no), K = no ; Es00 == Es0 -> K = yes ; K = no ), nb_setval('$cpp_agg_list', K),
    ( catch(G, E, ( nb_setval('$cpp_agg_list', K0), throw(E) )) -> nb_setval('$cpp_agg_list', K0) ; nb_setval('$cpp_agg_list', K0), fail ).
%% ... and `P(301, 2)' and `new P(301, 2)' of C++20 (1.6.300): these narrow, and a list in braces has been asked before its values come here; they were `constant expression evaluates to 301 which cannot be narrowed' since 1.6.295
cpp_agg_asked_vals(Data, Vs, Obj, L, Inits) :- nb_setval('$cpp_agg_asked', yes), ( catch(cpp_aggregate_vals(Data, Vs, Obj, L, Inits0), E, true) -> nb_setval('$cpp_agg_asked', no), ( nonvar(E) -> throw(E) ; Inits = Inits0 ) ; nb_setval('$cpp_agg_asked', no), fail ).
cpp_agg_narrow(MT, E) :- ( nb_getval('$cpp_in_lib', no), nb_current('$cpp_agg_list', yes), E \== '$no_item', E \= '$anon_item'(_, _) -> ( E = init(_) -> ( cpp_class_of_type(MT, _) -> true ; cpp_narrow_list(MT, E) ) ; cpp_item_at(E, cpp_narrow_item(MT, E)) ) ; true ).
%% ... AND THOSE OF ONE THAT A MEMBER TAKES END WITH ITS INITIALIZER (1.6.214; [class.temporary]/4, [class.base.init]/9): `int k = T(4).g();' in an aggregate was
%% `undeclared('$tmp_3')'. The statement that names a temporary has it declared before it and destroyed after it
cpp_dmi_ends(Tb, Ta, Inits0, Inits) :- nb_getval('$cpp_temps', Ts0), findall(X, ( member(X, Ts0), X = tmp(N, _, _), memberchk(tmp(N, _, _), Ta), \+ memberchk(tmp(N, _, _), Tb), findall(S, ( member(S, Inits0), cpp_mentions(S, id(N)) ), [_]) ), Xs), Xs \== [], !,
    findall(X, ( member(X, Ts0), \+ memberchk(X, Xs) ), Ts), nb_setval('$cpp_temps', Ts), cpp_dmi_ends_(Inits0, Xs, Inits).
cpp_dmi_ends(_, _, Inits, Inits).
cpp_dmi_ends_([], _, []).
cpp_dmi_ends_([S|Ss], Xs, Js) :- findall(X, ( member(X, Xs), X = tmp(N, _, _), cpp_mentions(S, id(N)) ), Ts0),
    ( Ts0 == [] -> Js = [S|Js1] ; cpp_cond_flags(Ts0, S, S1, Ts1), cpp_temps_built_order(Ts1, S1, Ts), reverse(Ts, Order), cpp_temp_scope_parts(Order, Ts, Pre, Post), append(Pre, [S1|Post], Js2), append(Js2, Js1, Js) ), cpp_dmi_ends_(Ss, Xs, Js1).
%% ... an EMPTY BASE of the program that constructs is made from its item (1.6.196; [dcl.init.aggr]/4.2), or from none, at its place in the object, the bases in
%% their order: `A a{{3}, {}, 2};' over `struct A : M, E { int z; };' and an empty E with a constructor dropped the item, and the destructor alone ran
cpp_agg_empty_made(C) :- atom(C), \+ '$cpp_union'(C), \+ '$cpp_vbase'(C), cpp_direct_bases(C, Bs), member(B, Bs), cpp_empty_class(B), \+ cpp_lib_class(B), \+ '$cpp_lvb'(C, B, _), cpp_has_ctors(B), \+ cpp_closure_class(B), !.
cpp_agg_based(C) :- \+ '$cpp_union'(C), \+ '$cpp_vbase'(C), cpp_direct_bases(C, Bs), Bs \== [], \+ ( member(B, Bs), '$cpp_lvb'(C, B, _) ), !.
cpp_agg_base_inits([], _, Es, Data, _, _, _, Data, Es, []).
cpp_agg_base_inits([B|Bs], C, Es00, Data0, Defs, Obj, L, Data, Es, Inits) :- cpp_base_elided(B, Es00, Es0), ( Es0 = [E|Es1] -> true ; E = '$no_item', Es1 = [] ),
    (   cpp_empty_class(B) -> Data1 = Data0, ( cpp_has_ctors(B), \+ cpp_lib_class(B) -> cpp_agg_empty_init(C, B, E, Obj, L, Is1) ; Is1 = [] )
    ;   Data0 = [D|Data1], ( E == '$no_item' -> Ds1 = [] ; Ds1 = [E] ), cpp_agg_inits([D], Ds1, Defs, Obj, L, Is1) ),
    cpp_agg_base_inits(Bs, C, Es1, Data1, Defs, Obj, L, Data, Es, Is2), append(Is1, Is2, Inits).
%% ... a base given no braces of its own takes the items that its members need (1.6.295; [dcl.init.aggr]/16): `D d[2] = {{1, 2, 3}, {4, 5, 6}};' over `struct B { int a = 0, b = 0; }; struct D : B { int c; };' was `excess
%% elements in struct initializer', a valid program refused, the first item alone the base's
cpp_base_elided(B, [E|Es], Es1) :- nb_getval('$cpp_in_lib', no), E \= init(_), E \== '$no_item', E \= '$anon_item'(_, _), \+ ( member(X, Es), ( X == '$no_item' ; X = '$anon_item'(_, _) ) ), T = base([], [typedef(B)]), \+ cpp_empty_class(B), cpp_aggregate_class(B), cpp_val_elided(T, E),
    findall(item([], V), member(V, [E|Es]), Its), catch(ccl_elide_record(T, Its, Sub, Rest0), _, fail), !, findall(V1, member(item(_, V1), Rest0), Rest), Es1 = [init(Sub)|Rest].
cpp_base_elided(B, [E|_], _) :- nb_getval('$cpp_in_lib', no), E \= init(_), E \== '$no_item', E \= '$anon_item'(_, _), cpp_empty_class(B), cpp_aggregate_class(B), cpp_val_elided(base([], [typedef(B)]), E), !, cpp_elided_none(x, x).
cpp_base_elided(_, Es, Es).
%% ... AN ITEM FOR AN AGGREGATE WITH NO ELEMENTS (1.6.295; clang's InitListChecker::CheckImplicitInitList, the lowering's ir_elided_none/3): `struct P { }; struct T : P { int d; }; T t{1};', whose item the base took with no word, d zero
cpp_elided_none(Rest, Is) :- ( Rest == Is, nb_getval('$cpp_in_lib', no) -> cpp_refuse_stmt(fault(['initializer for aggregate with no elements requires explicit braces'])) ; true ).
cpp_agg_empty_init(_, B, E, _, _, []) :- ( E == '$no_item' ; E == init([]) ), cpp_trivial_default(B), !.   % `Z() = default;' beside another constructor has nothing to do (1.6.294): `C x{};' over `struct C : Z { };' was `no matching constructor for initialization of 'Z''
cpp_agg_empty_init(C, B, E, Obj, L, [expr(L, call(id(Name), [P|As1]))]) :-
    ( ( E == '$no_item' ; E == init([]) ) -> As = [] ; E = init(Is) -> findall(V, member(item(_, V), Is), As) ; As = [E] ),
    ( cpp_base_ctor(B, As, Name) -> true ; length(As, N), cpp_refuse_noctor(B, As, N) ), cpp_fill_defaults(Name, As, As0), cpp_ref_args_of(Name, As0, As1), cpp_empty_base_place(C, B, addr(Obj), P).
%% parenthesized values, each item its value (1.6.196, cpp_init_conv/3)
cpp_paren_values(Es0, Es) :- ( is_list(Es0), member(E0, Es0), nonvar(E0), E0 = cast(base(Q0, _), _), is_list(Q0), memberchk(paren_item, Q0) -> findall(E, ( member(X, Es0), ( nonvar(X), X = cast(base(Q, _), A), is_list(Q), memberchk(paren_item, Q) -> E = A ; E = X ) ), Es) ; Es = Es0 ).
%% A UNION'S BRACED LIST INITIALIZES ONE MEMBER ([dcl.init.aggr]/5, /18; 1.6.55): the first, or the one a designator names, from its
%% item; an empty list the member that a default member initializer gives, else the first. Each member took its item or its
%% default in turn, and `U w = {7}' over `union U { int a; float f = 2.5f; }' kept f's 2.5 over a's 7
cpp_union_agg([member(_, anon, W)|Data], Es, Defs, Data1, Es1) :- W \== none, !, cpp_union_agg(Data, Es, Defs, Data1, Es1).
cpp_union_agg(Data, [], Defs, [D], []) :- !, ( member(D, Data), D = member(_, M, _), memberchk(M-_, Defs) -> true ; Data = [D|_] ).
cpp_union_agg([_|Data], ['$no_item'|Es], Defs, Data1, Es1) :- !, cpp_union_agg(Data, Es, Defs, Data1, Es1).
cpp_union_agg([D|_], [E|_], _, [D], [E]).
%% ... AND A BASE WITH STORAGE TAKES ITS ITEM BEFORE THE MEMBERS (0.127): the class record's data are its own members, the base
%% sub-objects `$base' and `$base$K' are the layout's (cpp_base_layout_), and the items were matched against the members alone --
%% `D d{}' of `struct D : Q { int b; }' never ran Q's constructor and `D d2{{}, 4}' gave b the base's `{}'
cpp_agg_with_bases(C, Data, Data1) :- \+ memberchk(member(_, '$base', _), Data), cpp_class_l(C, cls(B, _, _, _, _)), B \== none, \+ '$cpp_vbase'(C),
    catch(cpp_base_layout_(C, B, Data, Data1), _, fail), !.
cpp_agg_with_bases(_, Data, Data).
%% THE ITEMS A CLASS'S EMPTY BASES TAKE ([dcl.init.aggr]/4.2; 0.121): C++17 lets an aggregate have public bases, each initialized
%% from the next item of the list in order, before the members -- `overloaded o{ [](int) {...}, [](double) {...} }' over
%% `overloaded : Ts...' (the idiom of std::visit). A base with no sub-object (cpp_empty_class: a closure with no capture)
%% keeps no value, so its item is dropped here; a base with storage is the member `$base' / `$base$K', which the member
%% road below takes in place, its item where the order puts it.
cpp_agg_skip_bases(C, Es0, Es) :- cpp_direct_bases(C, Bs), Bs \== [], cpp_agg_skip(Bs, Es0, Es), !.
cpp_agg_skip_bases(_, Es, Es).
cpp_agg_skip([], Es, Es).
cpp_agg_skip([_|_], [], []) :- !.
cpp_agg_skip([B|Bs], [E|Es], Out) :- ( cpp_empty_class(B) -> Out = Out1 ; Out = [E|Out1] ), cpp_agg_skip(Bs, Es, Out1).
%% ... AT EVERY LEVEL OF A LIST, A GLOBAL'S TOO (1.6.214): `Im g{{}, {1}};' and `M m{{{}, {1}}, 3};' over `struct Im : L0, L1 { };' and an empty L0 were `excess elements in
%% struct initializer'. An aggregate's member whose braces are elided takes the literals of its elements; any other item with no braces there ends the walk
cpp_list_sans_empty(Top, T, init(Is0), init(Is)) :- nb_getval('$cpp_in_lib', no), is_list(Is0), Is0 \== [], catch(cpp_lse(Top, T, Is0, Is), B, true), ( B == '$cpp_lse_past' -> cpp_refuse_prog(excess_elements(struct)) ; nonvar(B), B = '$cpp_lse_none'(V0) -> cpp_item_at(V0, cpp_refuse_prog(fault(['initializer for aggregate with no elements requires explicit braces']))) ; var(B) ), Is \== Is0, !.
cpp_list_sans_empty(_, _, I, I).
%% ... Top is keep where the list's own empty bases are dropped elsewhere (cpp_plain_init/3)
cpp_lse(Top, T, Is0, Is) :- cpp_class_of_type(T, C), !, cpp_aggregate_class(C), cpp_direct_bases(C, Bs), cpp_class_l(C, cls(_, Data, _, _, _)), cpp_lse_bases(Bs, Top, Is0, Js, Rest), findall(g(K, N), '$cpp_anon_grp'(C, N, K), Gs0), sort(0, @>=, Gs0, Gs), cpp_lse_mem(Data, Gs, Rest, no, Ks), append(Js, Ks, Is).
cpp_lse(_, T, Is0, Is) :- ccl_resolve_type(T, arr(_, ET)), !, cpp_lse_some(ET, Is0), findall(I, ( member(I0, Is0), cpp_lse_item(ET, I0, I) ), Is).
cpp_lse(_, T, Is0, Is) :- ccl_resolve_type(T, base(_, [Sp])), ( Sp = struct(_, Ms) -> true ; Sp = union(_, Ms) ), is_list(Ms), findall(M, ( member(M, Ms), M = member(_, _, _) ), Ds), cpp_lse_mem(Ds, [], Is0, no, Is).   % a union's first member (1.6.196)
cpp_lse_item(T, item(D, init(Sub)), item(D, I)) :- !, cpp_list_sans_empty(drop, T, init(Sub), I).
cpp_lse_item(_, I, I).
cpp_lse_bases([], _, Is, [], Is).
cpp_lse_bases([_|_], _, [], [], []) :- !.
cpp_lse_bases([B|Bs], Top, [I0|Is0], Js, Rest) :- I0 = item(D, _), ( D == [] ; D == none ), !, cpp_lse_some(base([], [typedef(B)]), [I0]), ( Top == drop, cpp_empty_class(B) -> Js = Js1 ; cpp_lse_item(base([], [typedef(B)]), I0, I1), Js = [I1|Js1] ), cpp_lse_bases(Bs, Top, Is0, Js1, Rest).
%% ... the members past the bases, Gs the anonymous structs among them, the widest first ('$cpp_anon_grp'/3): one's own braces hold its members' items, and the item after them
%% names its member, since they may be fewer
cpp_lse_mem(_, _, [], _, []) :- !.
cpp_lse_mem([member(_, anon, _)|Ms], Gs, Is0, P, Is) :- !, cpp_lse_mem(Ms, Gs, Is0, P, Is).
cpp_lse_mem([member(T, N, A)|Ms], Gs, [item(D, init(Sub))|Is0], P, Is) :- ( D == [] ; D == none ), select(g(K, N), Gs, Gs1), !,
    cpp_lse_split(K, [member(T, N, A)|Ms], G, Ms1), append(G, ['$end'], G1), cpp_lse_mem(G1, Gs1, Sub, P, Js), cpp_lse_mem(Ms1, Gs1, Is0, yes, Ks), append(Js, Ks, Is).
cpp_lse_mem(['$end'], _, _, _, _) :- !, throw('$cpp_lse_past').   % an item past the anonymous struct's own members (1.6.196): `{ 1, { 2, 3, 4 }, 5 }' over `int a; struct { int b, c; }; int d;' had the 4 as d's, then the 5, with no word
cpp_lse_mem([member(T, N, _)|Ms], Gs, Is0, P, Is) :- cpp_lse_take(T, Is0, Js0, Rest), !, ( P == yes, Js0 = [item(_, V)|Js1] -> Js = [item([field(N)], V)|Js1] ; Js = Js0 ), cpp_lse_mem(Ms, Gs, Rest, no, Ks), append(Js, Ks, Is).
cpp_lse_mem(_, _, Is, _, Is).
cpp_lse_split(0, Ms, [], Ms) :- !.
cpp_lse_split(K, [member(T, N, A)|Ms], [member(T, N, A)|Gs], Rest) :- ( N == anon -> K1 = K ; K1 is K - 1 ), cpp_lse_split(K1, Ms, Gs, Rest).
%% ... a member's own item, or the literals of its elements where its braces are elided
cpp_lse_take(_, [], [], []) :- !.
cpp_lse_take(T, [I0|Is], [I], Is) :- cpp_lse_some(T, [I0]), I0 = item(D, V), ( D == [] ; D == none ), ( V = init(_) -> true ; \+ cpp_agg_member_type(T) ), !, cpp_lse_item(T, I0, I).
cpp_lse_take(T, Is0, Js, Rest) :- Is0 = [item(_, int(_))|_], ccl_resolve_type(T, R),
    ( R = arr(B, ET) -> ccl_const_eval(B, N), N > 0, N =< 256, length(Ts, N), maplist(=(ET), Ts) ; R = base(_, [struct(_, Ms)]), findall(MT, member(member(MT, _, _), Ms), Ts) ), cpp_lse_takes(Ts, Is0, Js, Rest).
cpp_lse_takes([], Is, [], Is).
cpp_lse_takes([T|Ts], Is0, Js, Rest) :- cpp_lse_take(T, Is0, Js1, Is1), cpp_lse_takes(Ts, Is1, Js2, Rest), append(Js1, Js2, Js).
%% ... a scalar whose elided braces lead to an aggregate with no elements is refused ([dcl.init.aggr]/16; 1.6.295, clang's CheckImplicitInitList): `T t{1};' over `struct T : P { int d; };' and an empty P gave d the 1
cpp_lse_some(T, Is) :- ( Is = [item(D, V)|_], ( D == [] ; D == none ), nonvar(V), V \= init(_), cpp_lse_first(T), cpp_lse_scalar(V) -> throw('$cpp_lse_none'(V)) ; true ).
cpp_lse_first(T) :- cpp_bad_kind(T, parts(_, Ts)), ( Ts == [] -> true ; Ts = [T1|_], cpp_lse_first(T1) ).
cpp_lse_scalar(V) :- cpp_past_type(V, VT0), VT0 \== unknown, ccl_unref(VT0, VT), catch(once(ccl_resolve_type(VT, R)), _, fail), ( ccl_is_arith(R) ; R = ptr(_, _) ; cpp_enum_type(R, _) ), !.
cpp_agg_member_type(T) :- ( catch(cpp_class_of_type(T, C), _, fail) -> cpp_aggregate_class(C) ; catch(ccl_resolve_type(T, R), _, fail), ( R = arr(_, _) ; R = base(_, [struct(_, _)]) ; R = base(_, [union(_, _)]) ) ), !.
cpp_direct_bases(C, Bs) :- cpp_class_l(C, cls(B, _, _, _, _)), ( B == none -> Bs0 = [] ; Bs0 = [B] ), ( '$cpp_extra'(C, Ex) -> true ; Ex = [] ), append(Bs0, Ex, Bs).
cpp_agg_defaults(Obj, Defs) :- cpp_agg_obj_class(Obj, C), catch(cpp_class_l(C, cls(_, _, _, Defs, _)), _, fail).
%% the class of the object that an aggregate's list makes, an element of a member array too (1.6.241), whose place in a constructor is written over the bare `this': the
%% defaults of `struct C1 { T a; C0 b = {{51}}; }' were lost in `P() : q{{10}} {}' over `C1 q[2]', b default-constructed with no word
cpp_agg_obj_class(Obj, C) :- ( catch(( ccl_type_of(Obj, T), T \== unknown, cpp_class_of_type(T, C) ), _, fail) -> true ; cpp_this_is(Obj, id(this), O1), O1 \== Obj, catch(( ccl_type_of(O1, T1), T1 \== unknown, cpp_class_of_type(T1, C) ), _, fail) ), !.
%% AN AGGREGATE'S DEFAULT MEMBER INITIALIZERS ARE DESUGARED IN ITS CLASS, ITS `this' THE OBJECT'S ADDRESS (1.6.56;
%% [class.mem.general]/12, [expr.prim.this]/2: a default member initializer may name the class's members): the items beside them
%% are desugared already, and the class's record holds them as the reader wrote them, so `int c = a + 1;' reached the lowering
%% as `a', `use of undeclared identifier 'a'', and `Y y = Y(5);' as a call of `Y'. The global's road desugars them so
%% (cpp_agg_default/3); a constructor's are its body's statements
%% each where its member takes no item (1.6.196, cpp_agg_no_item/7): walked beside a member that has one, `S b = S(7);' registered a temporary
%% that nothing made, and the statement's end destroyed its garbage with no word
cpp_agg_dmis(C, Obj, Defs0, Defs) :- findall(M-'$dmi_of'(C, Obj, D0), member(M-D0, Defs0), Defs).
cpp_agg_dmi(C, Obj, D0, D) :- cpp_dflt_unhide(D0, C, D00), ccl_scope_push, ccl_declare(this, ptr([], base([], [typedef(C)]))),   % `this' has its type there: `int n = v.size();' over a class member had no type to ask (1.6.196)
    ( catch(cpp_in_class(C, cpp_agg_default(C, D00, D1)), error(not_lowered(_), _), fail) -> cpp_dmi_leave ; ccl_scope_pop, fail ), !, cpp_this_is(D1, addr(Obj), D).
cpp_agg_dmi(_, _, D, D).
cpp_dmi_leave :- nb_getval('$ccl_scope', [F|_]), ccl_fr_list(F, Es), ccl_scope_pop, forall(( member(N-T, Es), N \== this, atom(N) ), ccl_declare(N, T)).   % the temporaries that it made are the function's
%% A MEMBER'S NAME IN A DEFAULT MEMBER INITIALIZER IS THE MEMBER, WHATEVER LOCAL THE FUNCTION HAS OF THAT NAME (1.6.133;
%% [basic.scope.class]/1, [class.mem.general]/12): the initializer is desugared where the aggregate is made, among the function's
%% locals, so `int &r = x;' in `struct A { int x; int &r = x; }' bound r to the local `x' of the function that wrote `A a{1};' --
%% each name that a local hides is written as the class's or the file's first (cpp_dflt_unhide/3, 1.6.196)
cpp_this_is(X, _, X) :- var(X), !.
cpp_this_is(this, P, P) :- !.
cpp_this_is(id(this), P, P) :- !.
cpp_this_is(X, P, Y) :- compound(X), !, X =.. [F|As], cpp_this_are(As, P, Bs), Y =.. [F|Bs].
cpp_this_is(X, _, X).
cpp_this_are([], _, []).
cpp_this_are([A|As], P, [B|Bs]) :- cpp_this_is(A, P, B), cpp_this_are(As, P, Bs).
%% AN AGGREGATE'S ITEM WHOSE CONSTRUCTION THROWS DESTROYS THE MEMBERS BUILT BEFORE IT, the last first (1.6.214; [except.ctor]/3, [dcl.init.aggr]/9),
%% as an array's elements are (cpp_elems_unwind/8): `struct H { A a; B b; }; H h{A(2), B(3)};' over a B whose constructor throws left the A
%% built, with no word. Each member with a destructor is followed by its destruction as a cleanup that only the unwinding runs, where what
%% follows calls something, and the members' construction is a block of its own then
cpp_agg_inits(Data, Es, Defs, Obj, L, Inits) :- cpp_agg_inits_(Data, Es, Defs, Obj, L, Is), ( memberchk(eh_cleanup(_, _), Is) -> Inits = [block(Is)] ; Inits = Is ).
cpp_agg_next(MT, M, Ds, Es, Defs, Obj, L, Inits) :- cpp_agg_inits_(Ds, Es, Defs, Obj, L, Is),
    ( Is \== [], cpp_member_dtor(MT, member(Obj, M), L, Ss), Ss \== [], ck_sub_term(X, Is), nonvar(X), X = call(F, _), F \== id(memset), F \== id(memcpy) -> Inits = [eh_cleanup(L, block(Ss))|Is] ; Inits = Is ), !.
cpp_agg_inits_([], [E|_], _, Obj, _, _) :- nb_getval('$cpp_in_lib', no), E \== '$no_item', catch(( ccl_type_of(Obj, OT), cpp_class_of_type(OT, OC) ), _, fail), !, ( '$cpp_union'(OC) -> K = union ; K = struct ), cpp_refuse_prog(excess_elements(K)).   % ... and more items than an aggregate's members take (1.6.214): the rest was dropped, with no word
cpp_agg_inits_([], _, _, _, _, []).
cpp_agg_inits_([member(_, '$vptr', _)|Ds], Es, Defs, Obj, L, Inits) :- !, cpp_agg_inits_(Ds, Es, Defs, Obj, L, Inits).
cpp_agg_inits_([member(_, anon, W)|Ds], Es, Defs, Obj, L, Inits) :- W \== none, !, cpp_agg_inits_(Ds, Es, Defs, Obj, L, Inits).   % an unnamed bit-field takes no item ([dcl.init.aggr]/8; 1.6.196)
%% FEWER ITEMS THAN MEMBERS: the rest are VALUE-INITIALIZED ([dcl.init.aggr]/5) -- an array zeroed, a class default-
%% constructed, a scalar zero -- where they were left as garbage; `Grid2 g2{}' names nothing and gets all three
cpp_agg_inits_([member(MT, M, _)|Ds], [], Defs, Obj, L, Inits) :- !,
    cpp_agg_no_item(MT, M, Defs, Obj, L, Inits, Inits1), cpp_agg_next(MT, M, Ds, [], Defs, Obj, L, Inits1).
cpp_agg_inits_([member(MT, M, _)|Ds], ['$no_item'|Es], Defs, Obj, L, Inits) :- !,   % a member a designated list skips (cpp_agg_values)
    cpp_agg_no_item(MT, M, Defs, Obj, L, Inits, Inits1), cpp_agg_next(MT, M, Ds, Es, Defs, Obj, L, Inits1).
cpp_agg_inits_([member(MT, M, _)|Ds], ['$anon_item'(F, V)|Es], Defs, Obj, L, Inits) :- !,   % a member of an anonymous union named by a designator: that member, through the union (cpp_agg_slots)
    cpp_anon_field(MT, F, FT), cpp_member_from(FT, member(member(Obj, M), F), V, L, Inits, Inits1), cpp_agg_next(MT, M, Ds, Es, Defs, Obj, L, Inits1).
%% BRACE ELISION ([dcl.init.aggr]/15): an ARRAY member whose item is no braced list of its own takes as
%% many of the items that FOLLOW as it has elements. `std::array<int, 4> a = {1, 2, 3, 4}' is the struct
%% `{ int __elems_[4]; }' -- ONE member and four items -- and libc++ writes every `std::array' so. The
%% guard is that more items than members REMAIN, which is what tells this from 0.84's array member taken
%% from an array VALUE (`S s = {arr}': one item, one member, and its bytes are meant).
cpp_agg_inits_([member(MT, M, _)|Ds], [E|Es], Defs, Obj, L, Inits) :- E \= '$anon_item'(_, _), catch(ccl_resolve_type(MT, arr(B, ET)), _, fail), cpp_item_elided(ET, E), catch(ccl_const_eval(B, K), _, fail), \+ ( member(X, Es), ( X == '$no_item' ; X = '$anon_item'(_, _) ) ), !,   % ... an array's of aggregates or of arrays, each element its own members' (1.6.196, cpp_elems_braced/3)
    findall(item([], X), member(X, [E|Es]), Its), ccl_elide_elems(K, ET, Its, Sub, Rest0), findall(X, member(item(_, X), Rest0), Rest),
    cpp_agg_narrow(MT, init(Sub)), cpp_elems_guarded(MT, member(Obj, M), init(Sub), L, Inits, Inits1), cpp_agg_next(MT, M, Ds, Rest, Defs, Obj, L, Inits1).
cpp_agg_inits_([member(MT, M, _)|Ds], [E|Es], Defs, Obj, L, Inits) :- E \= init(_), E \== '$no_item',
    ccl_resolve_type(MT, arr(B, ET)), catch(ccl_const_eval(B, K), _, fail), K >= 1,
    ( K > 1, length(Ds, ND), length(Es, NE), NE > ND -> true ; ccl_elided_item(E, ET) -> true ; cpp_elem_value(ET, E) -> true ; cpp_elem_converted(ET, E) ), !,   % ... or the item is a SCALAR for an array of scalars, never the array's value (0.164)
    cpp_elide_take(K, [E|Es], Take, Rest), findall(item(none, V), member(V, Take), Items),
    cpp_agg_narrow(MT, init(Items)), cpp_elems_guarded(MT, member(Obj, M), init(Items), L, Inits, Inits1), cpp_agg_next(MT, M, Ds, Rest, Defs, Obj, L, Inits1).
%% ... OR IT IS A VALUE OF THE ELEMENTS' OWN CLASS (1.6.214), the one item of `P<1> p{I{0}};' over `struct I { int op; int arg = 0; }; template <int N> struct P
%% { I code[N]; };', the array's first element: it was read as the array's value, `not lowered yet: member_not_constructed('I',1)'
%% ... AND A MEMBER OF AN AGGREGATE CLASS (1.6.69; [dcl.init.aggr]/16): given an item that is no braced list and that is no
%% value of a class -- a scalar for the class -- it takes the items that its own members need, as C's do (ccl_elide_record/4):
%% `O o = { 1, &i, 2 };' over `struct O { R a; int z; }' and `struct R { int k; int *p; }' was `cannot initialize a member
%% subobject of type 'int' with an rvalue of type 'int *'', where clang++ builds it. A list with a hole of a designator keeps
%% its road
cpp_agg_inits_([member(MT, M, _)|Ds], [E|Es], Defs, Obj, L, Inits) :- E \= init(_), E \== '$no_item', E \= '$anon_item'(_, _),
    \+ ( member(X, Es), ( X == '$no_item' ; X = '$anon_item'(_, _) ) ), ( cpp_class_of_type(MT, MC) -> cpp_aggregate_class(MC) ; true ),   % a class, or the reader's plain struct
    cpp_val_elided(MT, E), findall(item([], X), member(X, [E|Es]), Its),
    catch(ccl_elide_record(MT, Its, Sub, Rest0), _, fail), !, cpp_elided_none(Rest0, Its), findall(X, member(item(_, X), Rest0), Rest),
    cpp_agg_narrow(MT, init(Sub)), cpp_member_from(MT, member(Obj, M), init(Sub), L, Inits, Inits1), cpp_agg_next(MT, M, Ds, Rest, Defs, Obj, L, Inits1).
cpp_agg_inits_([member(MT, M, _)|Ds], [init([])|Es], Defs, Obj, L, Inits) :- cpp_anon_parts(MT, Ns), cpp_anon_dmi(Ns), !,   % an ANONYMOUS UNION'S EMPTY BRACES are its member's default member initializer, as no item is (1.6.55)
    cpp_agg_no_item(MT, M, Defs, Obj, L, Inits, Inits1), cpp_agg_next(MT, M, Ds, Es, Defs, Obj, L, Inits1).
cpp_agg_inits_([member(MT, M, _)|Ds], [E|Es], Defs, Obj, L, Inits) :- cpp_agg_narrow(MT, E), cpp_elems_guarded(MT, member(Obj, M), E, L, Inits, Inits1), cpp_agg_next(MT, M, Ds, Es, Defs, Obj, L, Inits1).
%% ... or a value that the elements' class converts, which is no array (1.6.241): `C0 c = {51};' over `struct C0 { T m[2]; }' and `T(int)' was `subscripted value is not an array, pointer, or vector'
cpp_elem_converted(ET, E) :- nb_getval('$cpp_in_lib', no), cpp_class_of_type(ET, _), catch(ccl_type_of(E, T0), _, fail), T0 \== unknown, ccl_unref(T0, T1), \+ catch(ccl_resolve_type(T1, arr(_, _)), _, fail).
cpp_elem_value(ET, E) :- cpp_class_of_type(ET, C), catch(cpp_class_of_type_of(E, D), _, fail), ( D == C -> true ; cpp_derives(D, C) ), !.
cpp_agg_dmi_line(Obj, M, _, ML) :- nb_current('$cpp_in_lib', no), catch(( ccl_type_of(Obj, OT), cpp_class_of_type(OT, C), atom(C), \+ '$ir_hfile'(C, _), '$cpp_dmi_line'(C, M, ML) ), _, fail), integer(ML), ML > 0, !.
cpp_agg_dmi_line(_, _, L, L).
%% a member with no item takes its DEFAULT MEMBER INITIALIZER ([dcl.init.aggr]/5.1; 0.112): libc++'s `__code_point<char>'
%% writes `char __data[4] = {' '}', std::format's fill; else it is value-initialized
cpp_agg_no_item(_, M, Defs, _, _, Inits, Inits) :- memberchk(M-D, Defs), ( D == '$dflt_none' ; D = '$dmi_of'(_, _, D1), D1 == '$dflt_none' ), !.   % an initializer that was an error (cpp_dflt_drop/4)
cpp_agg_no_item(MT, M, Defs, Obj, L, Inits, Inits1) :-
    (   memberchk(M-D0, Defs) -> ccl_global('$cpp_temps', Tb, none), ( D0 = '$dmi_of'(C, O, D1) -> cpp_agg_dmi(C, O, D1, D) ; D = D0 ), ccl_global('$cpp_temps', Ta, none), cpp_agg_dmi_line(Obj, M, L, L1), cpp_elems_guarded(MT, member(Obj, M), D, L1, Is0, []), ( is_list(Tb), Ta \== Tb -> cpp_dmi_ends(Tb, Ta, Is0, Is) ; Is = Is0 ), append(Is, Inits1, Inits)   % its words at the member's own line (1.6.196)
    ;   MT = base(_, [union(anon, Ns)]), member(default_init(F, D), Ns), cpp_anon_field(MT, F, FT)   % AN ANONYMOUS UNION BY ITS MEMBER'S DEFAULT MEMBER INITIALIZER (1.6.55): `S t{}' zeroed it
    ->  cpp_member_from(FT, member(member(Obj, M), F), D, L, Inits, Inits1)
    ;   cpp_anon_parts(MT, Ns0), cpp_anon_dmi(Ns0) -> MT = base(_, [U0]), cpp_value_init(MT, member(Obj, M), L, Inits, Inits2), cpp_anon_member_inits(Ns0, U0, Ns0, member(Obj, M), [], L, Inits2, Inits1)   % ... and by an anonymous struct's in it (1.6.214)
    ;   cpp_agg_member_fault(MT, W) -> cpp_refuse(L, W)
    ;   cpp_elems_guarded(MT, member(Obj, M), '$value', L, Inits, Inits1) ).
%% ... A MEMBER OF CLASS TYPE IS COPY-INITIALIZED FROM `{}' THERE ([dcl.init.aggr]/5.2; 1.6.56): a class that is no aggregate
%% at the level needs its default constructor, which 1.6.55's rule asks (cpp_default_ctor_fault/3) -- `Z z{};' over `struct
%% Z { Y y; }' with Y's constructors all taking arguments built, the member its bytes; clang++'s `no matching constructor for
%% initialization of 'Y''. The program's code alone
cpp_agg_member_fault(MT, W) :- nb_getval('$cpp_in_lib', no), cpp_default_ctor_fault(MT, init([]), W).
%% A DESIGNATED LIST IS MADE POSITIONAL over the class's data members ([dcl.init.aggr]/3.1; 0.112): `.f = v' at f's
%% place, an item without a designator at the next one, a member the list skips the hole `'$no_item'', trailing holes
%% dropped. A list without designators is as written. Why: the values were taken in order with their designators
%% dropped, so `F l{.b_ = true}' set the FIRST member (`aggconst.cpp').
cpp_agg_values(Data0, Items, Vs) :- member(item(Ds, _), Items), Ds \== [], Ds \== none, ccl_initialized_members(Data0, Data), cpp_agg_slots(Items, Data, 0, [], Slots), !, cpp_reorder_check(Items, Data),   % C++'s order (1.6.122)
    findall(I, member(I-_, Slots), Is), max_list(Is, Max), cpp_agg_holes(0, Max, Slots, Vs).
cpp_agg_values(Data0, Items, Vs) :- findall(V, member(item(_, V), Items), Vs0), cpp_grp_values(Data0, Vs0, Vs).
%% ... AN ANONYMOUS STRUCT'S OWN BRACES among a class's values (1.6.214, cpp_note_anon_grps/2), where cpp_agg_values/3 or the values' own maker asks it, once
cpp_aggregate_vals(Data, Vs0, Obj, L, Inits) :- cpp_grp_values(Data, Vs0, Vs), cpp_aggregate_inits(Data, Vs, Obj, L, Inits).
cpp_grp_values(Data0, Vs0, Vs) :- nb_getval('$cpp_in_lib', no), memberchk(init(_), Vs0), \+ memberchk('$no_item', Vs0), '$cpp_anon_grp'(C, _, _), cpp_class_l(C, cls(_, Data, _, _, _)), Data == Data0,
    cpp_direct_bases(C, Bs), length(Bs, NB), length(Bv, NB), append(Bv, Vs1, Vs0), findall(g(K, N), '$cpp_anon_grp'(C, N, K), Gs), cpp_grp_vals(Data, Gs, Vs1, Vs2), !, append(Bv, Vs2, Vs).
cpp_grp_values(_, Vs, Vs).
%% ... by the members they hold, a hole at each that has no item, the widest struct first where two begin at one member; a value of an aggregate's elided braces ends the walk
cpp_grp_vals(_, _, [], []) :- !.
cpp_grp_vals([member(_, anon, _)|Ms], Gs, Vs0, Vs) :- !, cpp_grp_vals(Ms, Gs, Vs0, Vs).
cpp_grp_vals([member(T, N, A)|Ms], Gs, [init(Sub)|Vs0], Vs) :- findall(K0, member(g(K0, N), Gs), Ks0), Ks0 \== [], !, max_list(Ks0, K), select(g(K, N), Gs, Gs1), !,
    cpp_lse_split(K, [member(T, N, A)|Ms], G, Ms1), findall(V, member(item(_, V), Sub), Sv), length(Sv, KS), KS =< K, cpp_grp_vals(G, Gs1, Sv, Js0), length(Js0, KJ), KH is K - KJ, KH >= 0, length(Hs, KH), maplist(=('$no_item'), Hs), append(Js0, Hs, Js),
    cpp_grp_vals(Ms1, Gs1, Vs0, Ks), append(Js, Ks, Vs).
cpp_grp_vals([member(T, _, _)|Ms], Gs, [V|Vs0], [V|Vs]) :- ( V = init(_) -> true ; \+ cpp_agg_member_type(T) ), !, cpp_grp_vals(Ms, Gs, Vs0, Vs).
cpp_grp_vals(_, _, Vs, Vs).
cpp_agg_holes(I, Max, _, []) :- I > Max, !.
cpp_agg_holes(I, Max, Slots, [V|Vs]) :- ( memberchk(I-V0, Slots) -> V = V0 ; V = '$no_item' ), I1 is I + 1, cpp_agg_holes(I1, Max, Slots, Vs).
cpp_designated(Items) :- member(item(Ds, _), Items), Ds \== [], Ds \== none, !.
%% ... DESIGNATORS OUT OF THE DECLARATION'S ORDER, where the desugaring places the items (1.6.122; the lowering's ir_reorder_warn/4
%% for a plain record's): `D e = { .c = 1, .b = 2 };' over a class with default member initializers. THE DESUGARING'S OWN
%% WARNINGS (cpp_warn/1): w(What, none, Line) in '$cpp_warns', at the statement's line, the program's code alone; the driver
%% says each once among the others by its line (dr_ir_warnings/1), a walk that a candidate's check runs again adding none
cpp_reorder_check(Items, Data) :- findall(M, ( member(member(_, M, _), Data), atom(M), M \== anon, \+ sub_atom(M, 0, 1, _, '$') ), Ms), cpp_reorder_walk(Items, Ms, 0).
cpp_reorder_walk([], _, _).
cpp_reorder_walk([item(Ds, _)|Is], Ms, I) :-
    ( Ds = [field(F)|_], nth0(I0, Ms, F) -> ( I0 < I - 1, nth1(I, Ms, Prev) -> cpp_warn(reorder_init(Prev, F)) ; true ), I1 is I0 + 1 ; I1 is I + 1 ), cpp_reorder_walk(Is, Ms, I1).
%% ... BRACES AROUND A SCALAR PARAMETER'S ARGUMENT AND A SCALAR'S RESULT (1.6.122; clang's warn_braces_around_init): `f({7})' over
%% `int f(char)', a member's and a closure's, and `return {3};' from a scalar function, each at its statement's line; a template's
%% instance says none, as clang says none of a dependent list ('$cpp_making'). The lowering says a sub-object's (ir_gbraced/3)
%% each list in a scalar's list is one brace too many (1.6.196; clang's warn_many_braces_around_init): `int x{{4}};' and an argument `s.m({{2}})'
cpp_brace_strip(X, Y) :- ( nonvar(X), X = init([item([], X1)]) -> cpp_warn(many_braces), cpp_brace_strip(X1, Y) ; Y = X ).
cpp_braced_warn(_, init(_)) :- !.   % `return {{1}};' is the lowering's `too many braces' alone, and an argument's its list's (1.6.196)
cpp_braced_warn(K, X) :- ( nb_current('$cpp_making', Ms), Ms \== [] -> true ; cpp_warn(braced_scalar(K, X)) ).
cpp_warn(W) :- ( nb_current('$cpp_in_lib', no), nb_current('$cpp_line', L), integer(L), L > 0 -> ( nb_current('$cpp_warns', Ws) -> true ; Ws = [] ), ( cpp_warn_fn(P) -> W1 = inst(P, W) ; W1 = W ), nb_setval('$cpp_warns', [w(W1, none, L)|Ws]) ; true ).
cpp_warn_nth(W0) :- W0 =.. As0, ( nb_current('$cpp_line', L) -> true ; L = 0 ), ( nb_current('$cpp_warns', Ws) -> true ; Ws = [] ), append(As0, [_], As1), W1 =.. As1, ( cpp_warn_fn(P) -> X = inst(P, W1) ; X = W1 ), findall(x, member(w(X, none, L), Ws), Xs), length(Xs, N0), N is N0 + 1,
    append(As0, [N], As), W =.. As, cpp_warn(W).   % the N-th of its form at its line, which the file's tokens confirm (dr_token_line/4)
%% ... the template's instance or the template's own text whose body is walked (1.6.196): its word stands among its own (ir_tdef_cpp/3)
cpp_warn_fn(P) :- ( nb_current('$cpp_tdef_now', P0), P0 \== none -> P = P0 ; nb_current('$cpp_making', Ms), is_list(Ms), member(P, Ms), atom(P), catch('$cpp_inst_at'(P, _, _), _, fail) ), !.
%% A DESIGNATED TEMPORARY OF AN AGGREGATE CLASS, `T{.a = 1}' (0.112): built member by member over its zero bytes
%% (cpp_aggregate_inits: a hole from its default member initializer or value-initialized, a member that constructs
%% through its constructors), destroyed with the statement where the class has a destructor, or elided into what it
%% initializes (cpp_temp_elide), as cpp_temporary's own aggregate road
cpp_agg_temp(T, C, Data, Vs, stmt_expr(block(Ss))) :-
    ccl_gensym('$tmp', Tmp), ccl_declare(Tmp, T), cpp_aggregate_vals(Data, Vs, id(Tmp), 0, Inits0),
    cpp_zero_stmts(0, T, id(Tmp), Inits, Inits0),
    (   cpp_dtor(C, Dtor), ccl_global('$cpp_temps', Ts, none), is_list(Ts) -> nb_getval('$cpp_temps', Ts1), nb_setval('$cpp_temps', [tmp(Tmp, T, Dtor)|Ts1]), Ss0 = Inits
    ;   Ss0 = [declaration(0, none, T, [var(Tmp, T, none)])|Inits] ),
    append(Ss0, [expr(0, id(Tmp))], Ss).
cpp_elide_take(0, Es, [], Es) :- !.
cpp_elide_take(_, [], [], []) :- !.
cpp_elide_take(K, [E|Es], [E|Take], Rest) :- K1 is K - 1, cpp_elide_take(K1, Es, Take, Rest).
%% ONE MEMBER FROM ITS ITEM: an array from a nested braced list element by element (the rest zero) or from an array
%% value as its bytes; a nested aggregate from its own braced list; a class with constructors through them (the
%% initializer_list one first); a scalar assigned
%% A CHARACTER ARRAY FROM A STRING LITERAL, bare or in braces ([dcl.init.string]; 1.6.196): the array of the literal, zeros past it,
%% copied into the member. `struct U { int i; M m; char s[6]; } u = { 5, M(2), "hello" };' was `not lowered yet: lvalue(str(...))', a
%% constructor's `s("xyz")' and a default member initializer `char s[6] = "ab";' beside it
cpp_member_from(MT, Place, E0, L, [expr(L, call(id(memcpy), [addr(Place), compound_lit(MT, init([item([], E)])), sizeof_type(MT)]))|Rest], Rest) :- ( E0 = init([item(_, E)]) -> true ; E = E0 ),
    nonvar(E), ccl_string_item(E), catch(ir_char_array_lit(MT, E), _, fail), !.
cpp_member_from(MT, Place, init(Items00), L, [expr(L, call(id(memset), [addr(Place), int(0), sizeof_type(MT)]))|Inits], Rest) :- ccl_resolve_type(MT, arr(B9, ET)), !, cpp_items_seated(Items00, Items0), ( \+ ( member(item(Ds, _), Items0), Ds \== [] ), \+ cpp_elem_class(ET, _), catch(ccl_arr_elide(Items0, ET, Items1), _, fail) -> Items = Items1 ; Items = Items0 ),   % `int m[2][2] = {1, 2, 3, 4};' of a member, its elements' braces elided (1.6.214): it was refused
    cpp_own_zero(Place),
    findall(V, member(item(_, V), Items), Vs0), cpp_elems_braced(ET, Vs0, Vs1), ( ( cpp_class_of_type(ET, _) -> true ; cpp_warn_fn(_) -> true ; \+ cpp_place_of_this(Place) ) -> cpp_at_line(L, cpp_bound_excess(arr(B9, ET), Vs1)), Vs2 = Vs1 ; cpp_elems_held(B9, Vs1, Vs2) ), cpp_elems_filled(MT, ET, Vs2, Vs), cpp_array_items(Vs, 0, ET, Place, L, Inits, Rest).
cpp_member_from(MT, Place, init([item(_, E)]), L, Inits, Rest) :- nonvar(E), E \= init(_), cpp_class_of_type(MT, MC), cpp_aggregate_class(MC), cpp_class_of_type_of(E, C1), C1 == MC, !, cpp_member_from(MT, Place, E, L, Inits, Rest).   % ... braces around one value of the class itself (1.6.196)
cpp_member_from(MT, Place, init(Items), L, Inits, Rest) :- cpp_class_of_type(MT, MC), cpp_aggregate_class(MC), cpp_agg_based(MC), !,   % ... one with bases by its own rules, the empty ones among them (1.6.196): `H h{{{2}, 3}, 4};' over `struct H { A a; int h; }' and `struct A : E { int z; }' gave z the 2 of E's braces, with no word
    cpp_class_l(MC, cls(_, Data0, _, Defs0, _)), cpp_agg_with_bases(MC, Data0, Data1), cpp_agg_values(Data0, Items, Vs), ( Defs0 \== [], \+ cpp_raw_place(Place) -> cpp_agg_dmis(MC, Place, Defs0, Defs) ; Defs = Defs0 ), cpp_direct_bases(MC, Bs),
    cpp_agg_base_inits(Bs, MC, Vs, Data1, Defs, Place, L, Data, Es, Sub0), cpp_agg_inits(Data, Es, Defs, Place, L, Sub1), append(Sub0, Sub1, Sub), append(Sub, Rest, Inits).
cpp_member_from(MT, Place, init(Items), L, Inits, Rest) :- cpp_class_of_type(MT, MC), cpp_aggregate_class(MC), cpp_sub_agg(MC, Data), !, cpp_agg_values(Data, Items, Vs), cpp_aggregate_inits(Data, Vs, Place, L, Sub), append(Sub, Rest, Inits).   % a program's class of a base or of defaults, as an object of it (1.6.214)
cpp_member_from(MT, Place, init(Items), L, Inits, Rest) :- cpp_class_of_type(MT, MC), cpp_aggregate_class(MC), !,
    cpp_class_l(MC, cls(_, Data0, _, Defs, _)), cpp_agg_values(Data0, Items, Vs0), ( '$cpp_union'(MC) -> cpp_union_agg(Data0, Vs0, Defs, Data, Vs) ; Data = Data0, Vs = Vs0 ),   % a union's one member (1.6.55)
    cpp_agg_inits(Data, Vs, Defs, Place, L, Sub), append(Sub, Rest, Inits).
cpp_member_from(MT, Place, init(Items), L, Inits, Rest) :- cpp_class_of_type(MT, MC), \+ cpp_has_ctors(MC), !,   % A CLASS OF NO CONSTRUCTOR THAT IS NO AGGREGATE (1.6.196), a private member's: `{}' its bytes zero ([dcl.init]/8), one item a copy
    ( Items == [] -> cpp_zero_fill(MT, Place, L, Inits, Rest) ; Items = [item(_, V)], cpp_member_from(MT, Place, V, L, Inits, Rest) ).
cpp_member_from(MT, Place, init([]), L, Inits, Rest) :- cpp_class_of_type(MT, MC), cpp_has_ctors(MC), cpp_trivial_default(MC), !, cpp_zero_fill(MT, Place, L, Inits, Rest).   % `m{}' OF A CLASS WHOSE DEFAULT CONSTRUCTOR IS DEFAULTED AND HAS NOTHING TO DO is value-initialized, its bytes zero ([dcl.init.list]/3.5, [dcl.init]/8; 0.201): the constructor road named an implicit constructor that is never made -- <mdspan>'s `__extents_{}' -- and an empty class's byte is no byte to write (cpp_zero_fill)
cpp_member_from(MT, Place, init(Items), L, Inits, Rest) :- cpp_class_of_type(MT, MC), '$cpp_inst'(MC, inst(initializer_list, [_])), \+ ( Items = [item(_, V1)], cpp_class_of_type_of(V1, MC) ), !, cpp_il_item(MT, init(Items), E1), cpp_member_from(MT, Place, E1, L, Inits, Rest).   % A LIST OF LISTS' ELEMENT, a list with an array of its own (1.6.214; [dcl.init.list]/3.6): `std::initializer_list<std::initializer_list<int>> b = {{1, 2}, {3}};' was `not lowered yet: member_not_constructed(...)'
cpp_member_from(MT, Place, init([]), L, Inits, Rest) :- nb_getval('$cpp_in_lib', no), cpp_class_of_type(MT, MC), cpp_has_ctors(MC), cpp_value_zeroes(MC), catch(cpp_ctor(MC, [], _), _, fail), !, cpp_value_init(MT, Place, L, Inits, Rest).   % empty braces and a member left out value-initialize ([dcl.init.list]/3.5; 1.6.214): `O o{1, {}}' over a member of a class with a virtual function and an `int k;' had garbage in k, with no word
cpp_member_from(MT, Place, init(Items), L, [S|Rest], Rest) :- cpp_class_of_type(MT, MC), cpp_has_ctors(MC), !,
    ( cpp_il_ctor_for(MC, Items, ET) -> cpp_il_of(MC, cpp_init_list(ET, Items, IL)), Args = [IL] ; findall(V, member(item(_, V), Items), Args), ( Args \== [], nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(MC) -> cpp_at_line(L, cpp_braced_ctor_narrow(MC, Args)) ; true ) ),   % (its items narrow not, 1.6.214)
    length(Args, NA), ( cpp_ctor(MC, Args, CName) -> true ; cpp_refuse(L, member_not_constructed(MC, NA)) ), cpp_fill_defaults(CName, Args, Args1), S = expr(L, call(id(CName), [addr(Place)|Args1])).
%% A PRVALUE OF THE MEMBER'S OWN CLASS IS CONSTRUCTED IN THE MEMBER ([dcl.init.aggr]/4.2, [class.copy.elision]/1, C++17; 0.121): `Wrap<S>{S(9)}' runs S's constructor once, over the member's address -- no copy or
%% move constructor runs for it (it moved, and a program that counts its moves printed one more than C++17 does). The constructor call that built the temporary (cpp_temporary) is retargeted from the temporary to the
%% member and the temporary is no more (cpp_prvalue_in_place): the object is never moved, so a class that holds its own address (std::list's sentinel, std::function's small buffer) stays whole -- a bitwise copy of
%% the temporary was this rule's first form, and `Wrap<std::list<int>>{std::list<int>{1, 2}}' freed an invalid pointer. A call that returns the class keeps the constructor road below.
cpp_member_from(MT, Place, E, L, Inits, Rest) :- E \= init(_), cpp_via_derived(MT, E, E1), !, cpp_member_from(MT, Place, E1, L, Inits, Rest).   % (1.6.296)
cpp_member_from(MT, Place, E, L, [S|Rest], Rest) :- E \= init(_), cpp_class_of_type(MT, MC), cpp_class_of_type_of(E, MC), cpp_prvalue_in_place(E, Place, S), !.   % an aggregate class's too (0.206)
cpp_member_from(MT, Place, E, L, [expr(L, born(P1, E1))|Rest], Rest) :- cpp_class_of_type(MT, MC), ( cpp_has_ctors(MC) -> true ; cpp_dtor(MC, _) ), cpp_born_elided(E, MC, E1), !, cpp_init_place(MT, Place, P1).   % a call's prvalue is the member (1.6.196), and a conditional's of a class with a destructor alone (1.6.214)
cpp_member_from(MT, Place, E, L, Inits, Rest) :- E \= init(_), cpp_class_of_type(MT, MC), \+ cpp_has_ctors(MC), cpp_sliced(MT, E, E1), !, cpp_member_from(MT, Place, E1, L, Inits, Rest).
cpp_member_from(MT, Place, E, L, [expr(L, born(Place, E1))|Rest], Rest) :- nb_getval('$cpp_in_lib', no), E \= init(_), cpp_class_of_type(MT, MC), \+ cpp_has_ctors(MC), cpp_class_of_type_of(E, D), D \== MC, \+ cpp_derives(D, MC),
    catch(cpp_conv_to(E, MT, E0), _, fail), E0 \== E, cpp_born_elided(E0, MC, E1), !.   % ... made by the value's conversion function (1.6.196)
cpp_member_from(MT, Place, E, L, [S|Rest], Rest) :- cpp_class_of_type(MT, MC), ( cpp_has_ctors(MC) -> true ; cpp_cloned_value(MC, E) ), !, cpp_void_init_check(conversion, MT, E, L), cpp_copy_init_users(initializing, MT, E, L),   % an element's or a member's item is copy-initialization's (1.6.14), never through two user conversions (1.6.114)
    (   nb_getval('$cpp_in_lib', no), catch(cpp_member_conv_fits(copy, MT, MC, E), _, fail)   % ... the value's own conversion function where no constructor takes it as it is (1.6.115)
    ,   catch(cpp_conv_to(E, MT, E1), _, fail), E1 \== E   % the item is walked already: its conversion made here
    ->  (   cpp_arg_lvalue(E1) -> ( cpp_ctor(MC, [E1], CName) -> true ; cpp_no_item_ctor(L, MT, MC, E) ), S = expr(L, call(id(CName), [addr(Place), E1]))   % a reference's, copied (1.6.196)
        ;   cpp_init_place(MT, Place, P1), cpp_temp_elide(E1, E2), S = expr(L, born(P1, E2)) )
    ;   cpp_implicit_ctor(MC, [E], CName) -> cpp_fill_defaults(CName, [E], Args0), cpp_ref_args_of(CName, Args0, Args), S = expr(L, call(id(CName), [addr(Place)|Args]))
    ;   cpp_no_item_ctor(L, MT, MC, E) ).
cpp_member_from(MT, Place, E0, L, Inits, Rest) :- ccl_resolve_type(MT, arr(B, ET)), !, ( E0 = move(E) -> true ; E = E0 ),
    (   ( cpp_elem_class(ET, EC), ( cpp_has_ctors(EC) -> true ; cpp_agg_member_constructs(EC) ) ; nb_current('$cpp_memberwise', yes), cpp_holds_owners(ET) )                                                   % an array of objects: element by element, through their constructors
    ->  cpp_array_bound_n(arr(B, ET), N), N1 is N - 1, cpp_array_elems(0, N1, ET, Place, E0, L, Inits, Rest)
    ;   Inits = [expr(L, call(id(memcpy), [addr(Place), addr(E), sizeof_type(MT)]))|Rest] ).
cpp_member_from(MT, Place, E0, L, [expr(L, assign('=', P1, Src))|Rest], Rest) :- nb_current('$cpp_memberwise', yes), E0 \= init(_), ( E0 = move(E) -> Kind = move ; E = E0, Kind = copy ), cpp_instance_src(Kind, MT, E, Src), !, cpp_init_place(MT, Place, P1).   % an array's element that is an instance's object, in its class's implicit copy or move (1.6.214)
cpp_member_from(MT, Place, E0, L, [expr(L, bind_ref(Place, E))|Rest], Rest) :- ( MT = ref(_, _) ; MT = rref(_, _) ), !, ( E0 = init([item(_, E1)]) -> E = E1 ; E = E0 ).   % A REFERENCE MEMBER IS BOUND, never assigned (0.61's rule, here for an aggregate's member: a closure's reference capture); an rvalue reference member too (1.6.133): `int &&rr = 6;' in an aggregate was assigned through the member's garbage
cpp_member_from(MT, Place, init([]), L, Inits, Rest) :- cpp_scalar_member_type(MT), !, cpp_value_init(MT, Place, L, Inits, Rest).   % a scalar from `{}': its zero
cpp_member_from(MT, Place, init([item(_, X)]), L, [expr(L, assign('=', Place, X1))|Rest], Rest) :- cpp_scalar_member_type(MT), !, ( nb_getval('$cpp_in_lib', no), cpp_class_of_type_of(X, _), catch(cpp_init_conv(MT, X, X1), error(not_lowered(_), _), fail) -> true ; X1 = X ).   % a scalar from `{v}': its one item (0.112: `uint16_t __sign_ : 1 {false}' was assigned the braced list)
cpp_member_from(MT, Place, init(Items0), L, [expr(L, assign('=', P1, compound_lit(MT, I1)))|Rest], Rest) :- ( cpp_plain_aggregate(MT) ; cpp_vector_member(MT) ), !, cpp_list_sans_empty(keep, MT, init(Items0), I1), cpp_init_place(MT, Place, P1).   % A PLAIN STRUCT OR UNION MEMBER from a braced list (0.117) is a compound literal of its type, assigned: `__libcpp_mutex_t __m_ = PTHREAD_MUTEX_INITIALIZER' is `{ { 0, 0, 0, 0, PTHREAD_MUTEX_TIMED_NP, 0, 0, { 0, 0 } } }' over glibc's union, and `std::mutex' reached the lowering as a bare braced expression
cpp_member_from(MT, Place, E, L, [S|Rest], Rest) :- nb_getval('$cpp_in_lib', no), E \= init(_), cpp_rec_tag(MT, MC), \+ cpp_has_ctors(MC), catch(( cpp_class_of_type_of(E, D), D \== MC, \+ cpp_derives(D, MC), cpp_conv_to(E, MT, E1) ), _, fail), E1 \== E, !,   % ... A CLASS WITH NO CONSTRUCTOR FROM A VALUE THAT ITS OWN CONVERSION FUNCTION CONVERTS (1.6.196; [over.match.copy]): `Q q = {c, 5};' over `Cv::operator R()' was `no viable overloaded '=''
    cpp_init_place(MT, Place, P1), ( cpp_arg_lvalue(E1) -> S = expr(L, assign('=', P1, E1)) ; cpp_temp_elide(E1, E2), S = expr(L, born(P1, E2)) ).
cpp_member_from(MT, Place, E, L, [S9|Rest], Rest) :- cpp_init_place(MT, Place, P1), ( cpp_raw_place(Place) -> cpp_init_set(MT, P1, E1, L, S9) ; S9 = expr(L, assign('=', P1, E1)) ), ( nb_getval('$cpp_in_lib', no), cpp_overload_marker(E) -> cpp_set_value(E, MT, E1) ; nb_getval('$cpp_in_lib', no), cpp_scalar_member_type(MT), cpp_class_of_type_of(E, _), catch(cpp_init_conv(MT, E, E1), error(not_lowered(_), _), fail) -> true ; E1 = E ).   % ... an overload set's name by the member's type (1.6.214), and a closure and a class's value by their conversion
%% ... a member's array whose items GNU's designators place, a place that none names made from `{}' (1.6.214): `G g = {.a = {[2] = f()}};' over `struct G { T t; int a[3]; }', T
%% a class, gave a[0] the value of a[2], with no word
cpp_items_seated(Items0, Items) :- nb_getval('$cpp_in_lib', no), member(item([at(_)|_], _), Items0), !, cpp_items_placed(Items0, Items1), findall(item(D, V), ( member(item(D, V0), Items1), ( V0 == '$hole' -> V = init([]) ; V = V0 ) ), Items).
cpp_items_seated(Items, Items).
%% A NESTED AGGREGATE'S OWN BASE AND DEFAULTS (1.6.214; [dcl.init.aggr]/4.2, /5.1): `P p = {1, {}};' over `struct K { int v[2] = {4, 1}; int w = v[1] + v[0]; }; struct P {
%% int z; K k; };' was `use of undeclared identifier 'v'', the default walked in no class; the item of a nested one's base was no one's, and each temporary of
%% a default that the list replaces was destroyed, both with no word
cpp_sub_agg(C, Data) :- \+ cpp_lib_class(C), cpp_class_l(C, cls(B, Data, _, Defs, _)), ( B \== none -> true ; member(_-D, Defs), \+ cpp_plain_default(D) ), !.
%% ... AND AN ELEMENT PAST THE ITEMS IS MADE OF AN EMPTY LIST ([dcl.init.aggr]/5.2), its class's defaults with it: a member `K k[2]' given one item had a second of zeros
cpp_elems_filled(MT, ET, Vs0, Vs) :- nb_getval('$cpp_in_lib', no), cpp_elem_class(ET, C), \+ cpp_lib_class(C), cpp_fills(C, 5), ccl_resolve_type(MT, arr(B, _)), catch(ccl_const_eval(B, K), _, fail), integer(K), length(Vs0, N), M is K - N, M > 0, M =< 65536, !,
    length(Es, M), cpp_eval_all(Es, init([])), append(Vs0, Es, Vs).
cpp_elems_filled(_, _, Vs, Vs).
cpp_fills(C, D) :- D > 0, ( cpp_has_ctors(C) -> \+ cpp_trivial_default(C) ; cpp_class_l(C, cls(_, Data, _, Defs, _)), ( Defs = [_|_] -> true ; member(member(MT0, _, _), Data), cpp_elem_type(MT0, MT), cpp_class_of_type(MT, C1), D1 is D - 1, cpp_fills(C1, D1) ) ), !.
%% ... an item that no converting constructor takes (1.6.196): clang++'s `no viable conversion from 'int' to 'A'', the copy-initialization's
cpp_no_item_ctor(L, MT, MC, E) :- nb_getval('$cpp_in_lib', no), cpp_arg_words(E, AS), !, ir_type_aka(MT, TS), cpp_ctor_notes(copy, MC, [E], Ns), cpp_noted(cpp_no_conversion(initializing, AS, TS), Ns, W), cpp_refuse(L, W).
cpp_no_item_ctor(L, _, MC, _) :- cpp_refuse(L, member_not_constructed(MC, 1)).
%% A MEMBER'S INITIALIZATION THAT THE DESUGARING WRITES AS A STORE (1.6.137): one of a type with a drop -- an instance's,
%% or a struct's that holds one -- is marked `'$init'(Place)', which the lowering stores and the check takes as no
%% assignment over an old value: the program's own assignment drops the old value first (library(ccl_ir)'s
%% ir_place_drop/2), and a member that a constructor makes holds none
cpp_init_place(MT, Place, '$init'(Place)) :- cpp_elem_drop(MT), !.
cpp_init_place(_, Place, Place).
%% AN OBJECT OF A CLASS THAT WRITES ITS ASSIGNMENT AND COPIES AS ITS BYTES IS COPIED WHERE IT IS INITIALIZED, NEVER ASSIGNED (1.6.294; [class.base.init]/9, [dcl.init.general]/16.6.2): `D(const C &c) : m(c) { }', `C m = C();' and an item of
%% `new B[2]{{x}, {x}}' over `struct C { int k; C &operator=(const C &) { ... } };' ran the assignment, whose effects C++ has not there, with no word
cpp_init_set(MT, P, E, L, S) :- ( nonvar(E), E \= init(_), cpp_class_of_type(MT, C), \+ cpp_dtor(C, _), ( cpp_written_copy_assign(C) -> true ; cpp_assigns_parts(C) ) -> S = expr(L, '$own_init'(P, E)) ; S = expr(L, assign('=', P, E)) ).
%% a place in a constructor's prologue, which is walked after it is written: its base is the raw `this'
cpp_raw_place(P) :- compound(P), ( P = arrow(this, _) -> true ; arg(1, P, P1), cpp_raw_place(P1) ).
cpp_plain_aggregate(MT) :- \+ cpp_class_of_type(MT, _), ccl_resolve_type(MT, base(_, [S])), compound(S), ( S = struct(_, _) ; S = union(_, _) ), !.
%% a member of a VECTOR type, resolved in the class's words: its braced list is its lanes, the rest zero (0.162: `v4 r{7};'
%% is {7, 0, 0, 0} as clang has it, and it reached the lowering as a bare braced expression)
cpp_vector_member(MT) :- ( ccl_resolve_type(MT, base(_, [vec(_, _, _)])) -> true ; catch(( cpp_type(MT, T), ccl_resolve_type(T, base(_, [vec(_, _, _)])) ), _, fail) ), !.
cpp_elems_from(I, K1, _, _, _, _, Inits, Inits) :- I > K1, !.
cpp_elems_from(I, K1, ET, Arr, Es, L, Inits, Rest) :- Place = index(Arr, int(I)),
    ( Es = [E|Es1] -> cpp_elem_from(ET, Place, E, L, Inits, Inits1) ; Es1 = [], cpp_value_init(ET, Place, L, Inits, Inits1) ),
    I1 is I + 1, cpp_elems_from(I1, K1, ET, Arr, Es1, L, Inits1, Rest).
%% A LOCAL ARRAY WHOSE ELEMENT'S CONSTRUCTION THROWS DESTROYS THE ELEMENTS BUILT, the last first ([except.ctor]/3,
%% [dcl.init.aggr]/9; 0.201): each element built is followed by its destructor as a cleanup that only the unwinding runs
%% (eh_cleanup, the lowering's eh_only defer), the elements' construction a block of its own, so that the cleanups end
%% with it and the array's defer at the scope's end takes over -- `T arr[5];' over a constructor that throws at the
%% fourth left three elements built. A static local array's alike, under its guard (cpp_guard_abort/4).
cpp_elems_unwind(I, K1, _, _, _, _, Inits, Inits) :- I > K1, !.
cpp_elems_unwind(I, K1, ET, Arr, Es, L, Inits, Rest) :- nb_getval('$cpp_in_lib', no), catch(ccl_resolve_type(ET, arr(_, _)), _, fail), !,   % an element that is an array: its own elements each by itself (1.6.300; a row was destroyed whole or not at all)
    Place = index(Arr, int(I)), cpp_with_unwind(yes, ( Es = [E|Es1] -> cpp_elem_from(ET, Place, E, L, Inits, Inits1) ; Es1 = [], cpp_value_init(ET, Place, L, Inits, Inits1) )),
    I1 is I + 1, cpp_elems_unwind(I1, K1, ET, Arr, Es1, L, Inits1, Rest).
cpp_elems_unwind(I, K1, ET, Arr, Es, L, Inits, Rest) :- Place = index(Arr, int(I)),
    ( Es = [E|Es1] -> cpp_elem_from(ET, Place, E, L, Inits, Inits1) ; Es1 = [], cpp_value_init(ET, Place, L, Inits, Inits1) ),
    ( cpp_member_dtor(ET, Place, L, Ds), Ds \== [] -> Inits1 = [eh_cleanup(L, block(Ds))|Inits2] ; Inits2 = Inits1 ),
    I1 is I + 1, cpp_elems_unwind(I1, K1, ET, Arr, Es1, L, Inits2, Rest).
%% THE ELIDED BRACES OF AN ARRAY OF OBJECTS ([dcl.init.aggr]/14 to /16; 1.6.196): `struct Q { int id; ~Q(); }; Q b[2] = {5, 6};', `P c[] = {1, 2,
%% 3, 4};' and `Q e[2][2] = {1, 2, 3, 4};' in a block, and such a member's items, were `no viable overloaded '='': each element that is an
%% aggregate or an array takes the items that its own members need, where no conversion makes the item the element (ccl_elide_elems/5)
cpp_elems_braced(ET, Es0, Es) :- member(E, Es0), cpp_item_elided(ET, E), !, length(Es0, K), findall(item([], V), member(V, Es0), Is), ccl_elide_elems(K, ET, Is, Js, _), findall(V, member(item(_, V), Js), Es).
cpp_elems_braced(_, Es, Es).
cpp_item_elided(ET, E) :- nonvar(E), E \== '$no_item', ccl_elem_elided(ET, E), \+ ( catch(ccl_type_of(E, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, arr(_, _)), _, fail), \+ ccl_string_item(E) ).
cpp_elem_from(ET, Place, '$raw'(A), L, [expr(L, '$cpp_make'(Place, ET, A))|Rest], Rest) :- !.   % ... and one in a constructor's list, no word of it walked yet (cpp_raw_items/3)
cpp_elem_from(ET, Place, E, _, [S|Rest], Rest) :-   % A PRVALUE OF THE ELEMENT'S CLASS IS BUILT IN THE ELEMENT (0.206; [dcl.init.aggr]/4.2, [class.copy.elision]/1), as a member's is: it was its temporary's bytes, and a list's sentinel pointed into it
    cpp_class_of_type(ET, C), cpp_class_of_type_of(E, C), \+ cpp_lvalue(E), \+ ( E = move(X), cpp_lvalue(X) ), cpp_prvalue_in_place(E, Place, S), !.
cpp_elem_from(ET, Place, E, L, [expr(L, born(Place, E1))|Rest], Rest) :-   % A CALL'S VALUE TOO, and a conditional's arms (1.6.196): `S a[2] = {mk(1), c ? mk(2) : mk(3)};' were the bytes of the calls' own slots, so an object that holds its own address named a dead one, with no word
    cpp_class_of_type(ET, C), cpp_class_of_type_of(E, C), \+ cpp_lvalue(E), \+ ( E = move(X), cpp_lvalue(X) ), \+ cpp_xvalue_object(E), !, cpp_temp_elide(E, E1).   % (an xvalue is moved from, 1.6.214)
cpp_elem_from(ET, Place, E, L, Inits, Rest) :- cpp_member_from(ET, Place, E, L, Inits, Rest).
cpp_array_items([], _, _, _, _, Inits, Inits).
cpp_array_items([V|Vs], I, ET, Place, L, Inits, Rest) :- cpp_elem_from(ET, index(Place, int(I)), V, L, Inits, Inits0), cpp_elem_undo(ET, index(Place, int(I)), L, Inits0, Inits1), I1 is I + 1, cpp_array_items(Vs, I1, ET, Place, L, Inits1, Rest).   % an element that is a prvalue of its class is the element ([dcl.init.aggr]/4.2, C++17's elision), also in a nested list: `N g[2][2] = {{N(1), N(2)}, {N(3), N(4)}}' destroyed four temporaries at once (0.117)
cpp_array_elems(I, N1, _, _, _, _, Inits, Inits) :- I > N1, !.
cpp_array_elems(I, N1, ET, Place, Src0, L, Inits, Rest) :- ( Src0 = move(Src) -> SrcI = move(index(Src, int(I))) ; SrcI = index(Src0, int(I)) ),
    cpp_member_from(ET, index(Place, int(I)), SrcI, L, Inits, Inits0), cpp_elem_undo(ET, index(Place, int(I)), L, Inits0, Inits1), I1 is I + 1, cpp_array_elems(I1, N1, ET, Place, Src0, L, Inits1, Rest).
%% ... an element's cleanup, where the array is a member's (1.6.240, cpp_elems_guarded/6): the innermost elements' alone
cpp_elem_undo(ET, Place, L, [eh_cleanup(L, block(Ds))|Rest], Rest) :- nb_current('$cpp_unwinds', yes), \+ catch(ccl_resolve_type(ET, arr(_, _)), _, fail), cpp_member_dtor(ET, Place, L, Ds), Ds \== [], !.
cpp_elem_undo(_, _, _, Rest, Rest).
%% VALUE-INITIALIZATION of one member ([dcl.init]/8): a class with constructors through its default one, one whose
%% default constructor is not user-provided zero-filled, an array of objects element by element, else zero
cpp_value_init(MT, _, _, Inits, Inits) :- ( MT = ref(_, _) ; MT = rref(_, _) ), !.
cpp_value_init(MT, Place, L, Inits, Rest) :- ccl_resolve_type(MT, arr(B, ET)), cpp_elem_class(ET, EC), cpp_has_ctors(EC), !,
    cpp_array_bound_n(arr(B, ET), N), N1 is N - 1, findall(I, between(0, N1, I), Is), cpp_value_inits(Is, ET, Place, L, Inits, Rest).
cpp_value_init(MT, Place, L, Inits, Rest) :- cpp_class_of_type(MT, MC), cpp_has_ctors(MC), !,
    (   cpp_ctor(MC, [], CName) -> cpp_fill_defaults(CName, [], Args), S = expr(L, call(id(CName), [addr(Place)|Args])),
        ( cpp_value_zeroes(MC) -> cpp_zero_stmts(L, MT, Place, Inits, [S|Rest]) ; Inits = [S|Rest] )   % zeroed before an implicit constructor (0.127)
    ;   cpp_trivial_default(MC) -> cpp_zero_fill(MT, Place, L, Inits, Rest)   % an empty class's byte is no byte to write (0.201): a `[[no_unique_address]]' member of one owns no byte, and a memset of it wrote over the member that shares its address
    ;   cpp_refuse(L, member_not_constructed(MC, 0)) ).
cpp_value_init(MT, Place, L, Inits, Rest) :- cpp_class_of_type(MT, MC), cpp_empty_class(MC), !, cpp_zero_fill(MT, Place, L, Inits, Rest).
cpp_value_init(MT, Place, L, Inits, Rest) :-
    ( \+ ccl_resolve_type(MT, arr(_, _)), ( cpp_scalar_type(MT) -> cpp_zero_of(MT, Z) ; nb_getval('$cpp_in_lib', no), cpp_enum_type(MT) -> Z = cast(MT, int(0)) ) -> Inits = [expr(L, assign('=', Place, Z))|Rest] ;   % (an enumeration's, whose bit-field has no address, 1.6.283)
      cpp_zero_stmts(L, MT, Place, Inits, Rest) ).
cpp_value_inits([], _, _, _, Inits, Inits).
cpp_value_inits([I|Is], ET, Place, L, Inits, Rest) :- cpp_value_init(ET, index(Place, int(I)), L, Inits, Inits0), cpp_elem_undo(ET, index(Place, int(I)), L, Inits0, Inits1), cpp_value_inits(Is, ET, Place, L, Inits1, Rest).
%% A CLASS WITH NO BYTES OF ITS OWN IS ZERO-FILLED BY NOTHING, and copied by nothing: it holds no state, its one
%% byte ([class]/4, since 0.89) is PADDING as a complete object, and as a `[[no_unique_address]]' member it owns no
%% byte at all -- its address may be one past its holder's own bytes. libc++'s basic_string writes `: __alloc_()'
%% over a marked allocator, and a `memset' of sizeof -- zero before 0.89 and one after -- wrote that byte OUTSIDE
%% the string: `a + ", "' came back empty and `substr' aborted on out_of_range.
cpp_zero_fill(MT, _, _, Ss, Ss) :- cpp_class_of_type(MT, MC), cpp_empty_class(MC), !.
cpp_zero_fill(MT, Place, L, Ss, Rest) :- cpp_zero_stmts(L, MT, Place, Ss, Rest).
%% the bytes of Place zeroed, then, for a type that holds a pointer to a data member, its zero stored over them (0.161; cpp_zero_not_null/3)
cpp_zero_stmts(L, MT, Place, [expr(L, call(id(memset), [addr(Place), int(0), sizeof_type(MT)]))|Ss0], Ss) :- cpp_own_zero(Place),
    ( cpp_zero_not_null(MT, Place, expr(_, Null)) -> Ss0 = [expr(L, Null)|Ss] ; Ss0 = Ss ).
%% AN INITIALIZER ALREADY WALKED, marked by the `auto' clause above: the pieces must not walk it a second time --
%% a statement expression that builds a temporary would have its declaration desugared again and the temporary
%% constructed twice (`no_constructor(C, 0)' where the second walk found it bare), and a lambda would make a
%% second closure class for nothing.
cpp_ctor_args(_, '$cpp_walked'(E), _, [E]) :- !.
cpp_ctor_args(_, none, _, []) :- !.
cpp_ctor_args(Ctx, ctor(As), C, As1) :- !, cpp_exprs(Ctx, As, As0), ( cpp_list_copy_args(C, As0, As1) -> true ; As1 = As0 ).   % (a list that the class's own move takes, 1.6.250)
cpp_ctor_args(Ctx, init(Items), C, [IL]) :- cpp_il_ctor_for(C, Items, ET), !, cpp_il_of(C, cpp_init_list(Ctx, ET, Items, IL)).   % the initializer_list constructor first
cpp_ctor_args(Ctx, init(Items), _, As1) :- !, findall(E, member(item(_, E), Items), As), cpp_exprs(Ctx, As, As1).
cpp_ctor_args(Ctx, E, C, [E2]) :- cpp_expr(Ctx, E, E10), cpp_xvalue_move(E10, E1),
    (   \+ cpp_class_of_type_of(E1, C) -> E2 = E1
    ;   cpp_lvalue(E1), cpp_copy_ctor(C, ref) -> E2 = E1                                          % a copy, through the copy constructor
    ;   E1 = move(X), cpp_lvalue(X), cpp_copy_ctor(C, rref) -> E2 = E1                            % a move, through the move constructor: the MOVE KEPT, by which cpp_ctor chooses it (cpp_ref_args_of passes the address) -- stripped here, `M b = std::move(a)' chose the COPY constructor for the plain lvalue left (0.112)
    ;   cpp_lvalue(E1), \+ cpp_written_copy_ctor(C), cpp_implicit_copy_here(C), \+ cpp_holds_owners(base([], [typedef(C)])), cpp_copy_not_deleted(C), cpp_implicit_copy_ctor(C, copy, _) -> E2 = E1   % THE IMPLICIT COPY, made on demand ([class.copy.ctor]) for a local of THE PROGRAM'S OWN class: `Grid2 g4 = g3' over a promoted struct; never for a class holding owners, whose copy the safe part refuses below; for a LIBRARY class only where it has a destructor (cpp_implicit_copy_here/1, 0.201), whose copy is never bitwise -- any other comes through its own lazy road (made here, basic_string's `__rep' got a copy constructor while its union had not been emitted: a load of `[0 x i8]'); and asked of the WRITTEN copy and move constructors, never the implicit ones made already (0.201: the implicit copy made first kept the implicit move from being made, and the reverse)
    ;   E1 = move(X), cpp_lvalue(X), \+ cpp_written_copy_ctor(C), cpp_implicit_copy_here(C), \+ cpp_holds_owners(base([], [typedef(C)])), cpp_implicit_rvalue_kind(C, K), cpp_implicit_copy_ctor(C, K, _) -> ( K == move -> E2 = E1 ; E2 = X )   % ... and the implicit move, or the copy where the class declares no implicit move ([class.copy.ctor]/8, cpp_implicit_rvalue_kind/2)
    ;   \+ cpp_lvalue(E1), \+ ( E1 = move(X1), cpp_lvalue(X1) ) -> E2 = E1                     % A PRVALUE IS THE OBJECT (C++17 elides the copy), the caller's elision takes it -- where this FAILED, after its walk had registered the initializer's temporaries, and the caller walked it again: `Tag t = plus(Tag(1), 5)' destroyed a second, never-built temporary (0.112)
    ;   ( cpp_lvalue(E1) -> cpp_copy_not_deleted(C) ; E1 = move(X2), cpp_lvalue(X2) -> cpp_move_not_deleted(C) ; true ), fail ).                            % an lvalue with no copy constructor is refused below -- one whose copy is deleted refused here (0.257): it fell to a C struct's copy
%% A LOCAL OF AN AGGREGATE THAT HOLDS AN INSTANCE'S OBJECT, MADE FROM AN OBJECT OF ITS CLASS (1.6.214; cpp_cloned_class/1): `Bag d = a;', `Bag d(a);' and
%% `Bag d{a};' take the implicit copy, whose instance the type macro's clone makes; any other initializer of one is C's
cpp_cloned_from(Ctx, I, C, [E]) :- nonvar(I), ( I = ctor([X]) -> true ; I = init([item([], X)]) -> true ; I \= init(_), I \= ctor(_), X = I ), nonvar(X), X \== none, cpp_cloned_class(C), cpp_ctor_args(Ctx, X, C, [E]), cpp_cloned_value(C, E).
%% AN XVALUE NAMES AN OBJECT, as `std::move(x)' does ([basic.lval]): `static_cast<T &&>(x)' over an lvalue is the move
%% node for the constructor's choice (0.112) -- read as a prvalue it was elided, the local made the bytes of x, and a
%% vector so initialized freed its buffer twice
cpp_xvalue_move(ccast(_, rref(_, _), X), move(X)) :- cpp_lvalue(X), !.
cpp_xvalue_move(E, E).
%% A LIBRARY CLASS TAKES ITS IMPLICIT COPY HERE where it has a destructor (0.201): such a class never copies bitwise, and
%% <regex>'s `std::__state<_CharT>' -- a struct with a written default constructor and vector members, no copy
%% constructor -- was refused `copy_of_a_class_with_destructor' at `__state __snext = __s;'. Any other library class's
%% special members come through its own lazy road, as before.
cpp_implicit_copy_here(C) :- \+ cpp_lib_class(C), !.
cpp_implicit_copy_here(C) :- cpp_dtor(C, _).
%% ... AND IN A RETURN (1.6.196; [class.copy.ctor]/6, /8): `P id(P p) { return p; }' over `struct P { int n; std::string s; }' was `not lowered yet: return_of_a_class_with_destructor('P')' where no copy of P stood before it
cpp_copies_made(C, How) :- ( \+ cpp_written_copy_ctor(C), cpp_implicit_copy_here(C), \+ cpp_holds_owners(base([], [typedef(C)])), ( How == move -> cpp_implicit_rvalue_kind(C, Kind) ; Kind = copy ), cpp_implicit_copy_ctor(C, Kind, _) -> true ; true ).
%% a constructor from the class itself: Kind ref for `C(const C &)', rref for `C(C &&)'
cpp_copy_ctor(C, Kind) :- cpp_class(C, cls(_, _, Ms, _, _, _)), member(ctor(_, _, [P], _, _), Ms), ( P = param(RT, _) ; P = param(RT, _, _) ), RT =.. [Kind, _, base(_, [typedef(C)])], !.
cpp_copy_ctor(C, K) :- '$cpp_implicit_copy'(C, Kind, _), ( Kind == copy -> K = ref ; K = rref ).   % the implicit one, once made (cpp_implicit_copy_ctor)
cpp_copy_ctor(C, K) :- cpp_class(C, cls(_, _, Ms, _, _, _)), member(ctor(_, _, [P], _, _), Ms), cpp_named_self(C, P, K), !.   % ... and one whose parameter names the class otherwise than by its plain name (0.198, cpp_named_self/3)
cpp_copy_ctor(C, ref) :- cpp_cloned_class(C), cpp_special_there(C, copy), cpp_implicit_copy_ctor(C, copy, _), !.   % ... one that holds an instance's object, by its clone (1.6.214, cpp_clone_of/2)
cpp_copy_ctor(C, K) :- ( cpp_deep_copied(C) -> true ; cpp_plain_copied(C) ), ( K = rref, cpp_move_kind(C, ok), cpp_implicit_copy_ctor(C, move, _) ; K = ref, cpp_special_there(C, copy), cpp_implicit_copy_ctor(C, copy, _) ), !.   % ... and the implicit one made where it is asked (1.6.196, cpp_deep_copied/1)
%% a copy or move constructor the class WRITES (0.201), never an implicit one made already: the implicit copy and the
%% implicit move are made apart, and the one made first must not stand for the other
cpp_written_copy_ctor(C) :- cpp_class(C, cls(_, _, Ms, _, _, _)), member(ctor(_, _, Ps, _, _), Ms), cpp_copy_or_move(C, Ps), !.
%% THE CONSTRUCTOR AN RVALUE OF THE CLASS TAKES where the class writes neither ([class.copy.ctor]/8; 0.201): the implicit
%% move, unless the class declares a copy constructor, a copy or move assignment or a destructor, where no implicit move
%% is declared and the rvalue takes the copy -- it was the move whatever the class declared
cpp_implicit_rvalue_kind(C, K) :- ( catch(cpp_move_kind(C, none), _, fail) -> K = copy ; K = move ).
%% a by-value parameter of a class with a destructor takes a copy: the copy constructor's, in a temporary the callee owns
cpp_copies(call(id(Name), [This|Args]), E) :- atom(Name), '$cpp_consteval'(Name), catch('$cpp_ncew'(Name, constructor, _), _, fail), !, cpp_copies_call(call(id(Name), [This|Args]), C), ( cpp_consteval_ctor(C, E0) -> E = E0 ; E = C ).   % a consteval constructor's (1.6.196)
cpp_copies(E0, E) :- cpp_copies_call(E0, E).
cpp_copies_call(call(id(Name), Args), call(id(Name), Args1)) :- ccl_declared(Name, fn(_, Ps, _)), !, ( Args == [] -> Args1 = [] ; nb_getval('$cpp_in_lib', no), cpp_listed_arg(Args) -> cpp_il_fn_class(Ps, C), cpp_il_of(C, cpp_ambig_arg(Name, Ps, Args, cpp_copies_(Ps, Args, Args1))) ; cpp_ambig_arg(Name, Ps, Args, cpp_copies_(Ps, Args, Args1)) ).
cpp_copies_call(call(F, Args), call(F, Args1)) :- Args \== [], cpp_callee_params(F, Ps), !, cpp_copies_(Ps, Args, Args1).   % a call through a pointer or a reference to function takes the copy pass by the FUNCTION TYPE (cpp_callee_params)
cpp_copies_call(E, E).
%% ... AN ARGUMENT OF ANOTHER CLASS THAT THE PARAMETER'S CLASS CONVERTS IS CONVERTED FIRST (1.6.290; [dcl.init.ref]/5.4): `f(mk())' over `int f(const V &)', a V(const std::string &) and a mk() that gives a
%% string bound the string's own bytes as a V, a wrong value with no word, and `v.push_back(std::make_shared<int>(5))' of a vector of optionals an empty element
cpp_arg_converts(PT, A) :- cpp_param_takes_class(PT, C), \+ cpp_class_of_type_of(A, C), \+ cpp_arg_derives(A, C), catch(cpp_converting_ctor(C, A), error(not_lowered(_), _), fail), !.
cpp_copies_([], As, As).
cpp_copies_(_, [], []).
%% A BRACED ARGUMENT TO A SCALAR PARAMETER is its one item, or the type's zero when empty ([dcl.init.list]/3; 0.93):
%% `int p = {}' is how libc++'s ranges write a defaulted count or predicate at C++20, and as an argument `init([])'
%% reached the lowering as an aggregate of nothing -- garbage where C++ has 0
cpp_copies_([P|Ps], [A|As], Bs) :- nonvar(A), A \= init(_), nb_getval('$cpp_in_lib', no), ( P = param(PT, _) ; P = param(PT, _, _) ), cpp_via_derived(PT, A, A1), !, cpp_copies_([P|Ps], [A1|As], Bs).   % (1.6.296)
cpp_copies_([P|Ps], [I|As], Bs) :- nonvar(I), I = init([item(_, _)]), ( P = param(PT, _) ; P = param(PT, _, _) ), ccl_unref(PT, PT1), cpp_own_braces(PT1, I, E), !, cpp_copies_([P|Ps], [E|As], Bs).   % `f({ a })' of the parameter's own aggregate (1.6.196)
cpp_copies_([P|Ps], [init(Items)|As], [A1|Bs]) :- ( P = param(PT, _) ; P = param(PT, _, _) ), cpp_scalar_braced(PT, Items, A1), !, ( Items = [item(_, X)] -> length(Ps, NPs), ( ( PT = ref(_, R0) ; PT = rref(_, R0) ) -> ir_unqual(R0, PN) ; PN = PT ), cpp_item_at(X, cpp_narrow_check(PN, X)),   % (the narrowing before the braces' own word, 1.6.219, cpp_rc_braces/5)
        ( ( PT = ref(_, _) ; PT = rref(_, _) ) -> true ; cpp_braced_warn(arg(NPs), X) ) ; true ),   % a reference's temporary says none (1.6.196)
        cpp_copies_(Ps, As, Bs).   % ... narrowing refused (1.6.75), at its value's line (1.6.122)
cpp_copies_([P|Ps], [init(Items)|As], [A1|Bs]) :- ( P = param(PT, _) ; P = param(PT, _, _) ), cpp_param_takes_class(PT, C), !,   % A BRACED ARGUMENT to a class-typed parameter list-initializes a temporary of the class ([over.ics.list]): `m.insert({4, 40})' builds the pair; an initializer_list<T> the compiler alone can build (not done)
    findall(E, member(item(_, E), Items), Es),
    (   cpp_designated(Items), catch(cpp_aggregate_class(C), _, fail), cpp_class_l(C, cls(_, Data9, _, _, _)) -> cpp_agg_values(Data9, Items, Vs9), cpp_agg_temp(base([], [typedef(C)]), C, Data9, Vs9, A10)   % a designated one by its members (1.6.283): `f({.a = 1, .b = 4})' over `struct P { int a; int m = 1; int b; };' gave m the 4, with no word
    ;   '$cpp_inst'(C, inst(initializer_list, [ET])) -> cpp_init_list(ET, Items, A10)
    ;   cpp_il_braced(C, Items, ET2) -> cpp_il_of(C, cpp_init_list(ET2, Items, IL)), cpp_temporary(base([], [typedef(C)]), C, [IL], A10)   % a class WITH an initializer_list constructor takes the braced argument through it first ([over.match.list]; 0.117): `f({"a", "b"})' over a vector<string>
    ;   cpp_list_temporary(base([], [typedef(C)]), C, Es, A10) ),
    ( cpp_param_ref(PT, PTr), PTr \= ref(_, _), PTr \= rref(_, _) -> cpp_byval_arg(C, A10, A1) ; A1 = A10 ),   % BY VALUE THE TEMPORARY IS THE PARAMETER (0.206), the caller's to destroy (0.207, cpp_byval_arg/3): `g({5, 6})' over `int g(std::vector<int>)' freed the buffer twice when the callee destroyed it too
    cpp_copies_(Ps, As, Bs).
%% A BRACED ARGUMENT TO A PLAIN STRUCT OR UNION PARAMETER, by value or bound to a reference to const, is a compound
%% literal of its type ([dcl.init.list]/3.4, [over.ics.list]; 0.168), its class items converted to its scalar members:
%% `sum({3, 4})' over `int sum(P)' reached the lowering as a bare braced list
%% A BRACED ARGUMENT TO A REFERENCE TO AN ARRAY OF SCALARS binds a temporary array of its items ([dcl.init.list]/3.10,
%% [dcl.init.ref]/5.3; 0.206): `std::to_array({7, 8, 9})' over `to_array(_Tp (&&)[_Size])' reached the lowering as a bare
%% braced list
cpp_copies_([P|Ps], [init(Items)|As], [A1|Bs]) :- ( P = param(PT, _) ; P = param(PT, _, _) ), ( PT = ref(_, AT0) ; PT = rref(_, AT0) ), catch(ccl_resolve_type(AT0, arr(_, ET0)), _, fail), catch(cpp_type(ET0, ET), _, fail), \+ ( cpp_elem_class(ET, EC), ( nb_getval('$cpp_in_lib', yes) -> true ; cpp_elem_made(EC) ) ), !,   % (a class of data alone too, 1.6.285: `f({{1, true}, {2, false}})' over `const P<int, bool> (&)[2]' reached the lowering as a list)
    length(Items, N), AT = arr(int(N), ET), ccl_gensym('$tmp', Tmp), ccl_declare(Tmp, AT), ( cpp_elem_class(ET, _) -> cpp_init_convs(AT, init(Items), I1) ; I1 = init(Items) ),
    A1 = stmt_expr(block([declaration(0, none, AT, [var(Tmp, AT, I1)]), expr(0, id(Tmp))])), cpp_copies_(Ps, As, Bs).
%% ... AND ONE TO A REFERENCE TO AN ARRAY OF OBJECTS a temporary array of objects (0.208; cpp_obj_array/5, an initializer_list's
%% array's road): each element built in place from its item, in order, and destroyed at the end of the full-expression, the last
%% first -- `std::to_array<std::string>({"x", "yy"})' was refused, `not lowered yet: expr(init(...))'
cpp_copies_([P|Ps], [init(Items)|As], [stmt_expr(block(Ss))|Bs]) :- ( P = param(PT, _) ; P = param(PT, _, _) ), ( PT = ref(_, AT0) ; PT = rref(_, AT0) ), catch(ccl_resolve_type(AT0, arr(_, ET0)), _, fail),
    catch(cpp_type(ET0, ET), _, fail), cpp_elem_class(ET, EC), cpp_elem_made(EC), ccl_global('$cpp_temps', Ts, none), is_list(Ts), !,   % the element's type as the desugaring names it: a declared `std::string (&&)[2]' holds the written name
    findall(E2, ( member(item(_, E1), Items), once(cpp_il_item(ET, E1, E2)) ), Es), cpp_obj_array(ET, Es, Arr, _, Ss0), append(Ss0, [expr(0, id(Arr))], Ss), cpp_copies_(Ps, As, Bs).
cpp_copies_([P|Ps], [init(Items)|As], [A1|Bs]) :- ( P = param(PT, _) ; P = param(PT, _, _) ), cpp_plain_struct_param(PT, ST), !,
    cpp_list_sans_empty(keep, ST, init(Items), I9), cpp_init_convs(ST, I9, I8), cpp_ref_items_held(ST, I8, I0), cpp_held_list(ST, I0, A0), ( cpp_drop_temp(PT, A0, A1) -> true ; A1 = A0 ), cpp_copies_(Ps, As, Bs).
cpp_copies_([P|Ps], [A|As], [A1|Bs]) :- ( P = param(PT, _) ; P = param(PT, _, _) ), cpp_drop_temp(PT, A, A1), !, cpp_copies_(Ps, As, Bs).
cpp_copies_([P|Ps], [A|As], [A1|Bs]) :-
    ( P = param(PT, _) ; P = param(PT, _, _) ), !,
    cpp_plain_uncopy_check(PT, A), cpp_arg_copied_check(P, A),   % a plain struct by value whose copy is deleted (1.6.134), a class's (1.6.214)
    (   cpp_param_ref(PT, PTr), ( PTr = ref(_, _) ; PTr = rref(_, _) ), cpp_dtor_prvalue(A, T, Dtor), \+ cpp_arg_converts(PT, A), ccl_global('$cpp_temps', Ts, none), is_list(Ts)   % A CLASS PRVALUE BOUND TO A REFERENCE PARAMETER is a temporary of the statement, destroyed at its end ([class.temporary]/4; 0.197): the slot the lowering materialized for it was never destroyed, `cref(make(1))' ran no `~V' and a string it held leaked
    ->  ccl_gensym('$tmp', Tmp), ccl_declare(Tmp, T), nb_setval('$cpp_temps', [tmp(Tmp, T, Dtor)|Ts]), A1 = stmt_expr(block([expr(0, assign('=', id(Tmp), A)), expr(0, id(Tmp))]))
    ;   cpp_param_ref(PT, PTr), ( PTr = ref(_, _) ; PTr = rref(_, _) ), ( A = cond(_, _, _) ; A = comma(_, _) ), cpp_cond_made(A, T, Dtor), ccl_global('$cpp_temps', Ts, none), is_list(Ts)   % ... AND A CONDITIONAL OF TWO (1.6.115):
    ->  cpp_byval_arg_(A, Dtor, A1)   % each arm's a flagged temporary, as a by-value argument's (cpp_byval_arm/3); `use(b ? mk(2) : mk(3))' destroyed none
    ;   cpp_param_takes_class(PT, C), ccl_type_of(A, AT), AT \== unknown, \+ cpp_class_of_type_of(A, C), \+ cpp_arg_derives(A, C), cpp_converting_ctor(C, A)   % the argument's type KNOWN and not the parameter's own class: what cannot be typed is never converted -- nor A DERIVED CLASS's (0.201), which binds its base sub-object ([dcl.init.ref]/5.1.1) and copies by its base's copy (the slicing below): a base's converting template that takes it, `template <class U> Al(const Al<U> &)', built a temporary from it whose constructor's parameter took it again, without end (scoped_allocator_adaptor)
    ->  cpp_implicit_temp(base([], [typedef(C)]), C, A, A10),                                   % A CONVERTING CONSTRUCTOR at a call: libc++ hands a `__long' where a `__rep' is wanted, and `__rep(__long)' is how a string becomes long
        ( cpp_param_ref(PT, PTr), PTr \= ref(_, _), PTr \= rref(_, _) -> cpp_byval_arg(C, A10, A1) ; A1 = A10 )   % ... and BY VALUE the temporary IS the parameter ([class.copy.elision]/1; 0.112), the caller's to destroy (0.207, cpp_byval_arg/3)
    ;   cpp_class_of_type(PT, C), cpp_ret_constructs(C), A = move(X), cpp_lvalue(X), cpp_copies_made(C, move), cpp_copy_ctor(C, _)   % (a class with a copy or a move constructor of its own too, 0.197: its effects were lost to a bitwise copy) `f(std::move(s))' with `f(string)': the MOVE constructor into the callee's copy, else the copy one over the object; a class with NEITHER (Cicili's own, over own pointers) keeps the lowering's move, which nulls the source's owners
    ->  ( cpp_copy_ctor(C, rref) -> cpp_move_temp(C, X, A01) ; cpp_copy_temp(C, X, A01) ), cpp_byval_arg(C, A01, A1)
    ;   A = move(X0), \+ PT = ref(_, _), \+ PT = rref(_, _), \+ cpp_lvalue(X0), cpp_class_of_type(PT, C), cpp_class_of_type_of(X0, C), cpp_ret_constructs(C), cpp_copies_made(C, move), cpp_copy_ctor(C, _)   % ... AND OF A TEMPORARY, `f(std::move(make()))' (1.6.214): the parameter is move-constructed from it; it was `type(unknown)'
    ->  ( cpp_dtor_prvalue(X0, T, Dtor), ccl_global('$cpp_temps', Ts, none), is_list(Ts) -> ccl_gensym('$tmp', Tmp), ccl_declare(Tmp, T), nb_setval('$cpp_temps', [tmp(Tmp, T, Dtor)|Ts]), X = stmt_expr(block([expr(0, assign('=', id(Tmp), X0)), expr(0, id(Tmp))])) ; X = X0 ),
        ( cpp_copy_ctor(C, rref) -> cpp_move_temp(C, X, A01) ; cpp_copy_temp(C, X, A01) ), cpp_byval_arg(C, A01, A1)
    ;   cpp_derived_prvalue(PT, A, C) -> cpp_slice_made(C, A, A01), cpp_byval_arg(C, A01, A1)   % ... AND OF ONE OF A DERIVED CLASS, `f(Y(2))' over `int f(X)' (1.6.214)
    ;   A = move(X0), \+ PT = ref(_, _), \+ PT = rref(_, _), \+ cpp_lvalue(X0), cpp_same_record(PT, X0), \+ ( cpp_class_of_type(PT, C), cpp_ret_constructs(C) ) -> A1 = X0   % ... of a plain struct the value itself
    ;   cpp_class_of_type(PT, C), cpp_ret_constructs(C), cpp_xvalue_arg(A, X), cpp_copies_made(C, move), cpp_copy_ctor(C, _)   % AN XVALUE NAMES ITS OBJECT AS `std::move(x)' does ([basic.lval], [dcl.init]/17.6.2; 0.201): `static_cast<R &&>(x)', and `std::forward<R>(x)', a call declared to return `R &&', which libc++'s std::invoke and std::thread hand a by-value parameter: the callee's copy is MOVE-constructed from it, where it was the object itself, bitwise, and destroyed with the caller's own -- a stop_token's shared state freed early, every std::jthread whose function takes one
    ->  ( cpp_copy_ctor(C, rref) -> cpp_move_temp(C, X, A01) ; cpp_copy_temp(C, X, A01) ), cpp_byval_arg(C, A01, A1)
    ;   cpp_class_of_type(PT, C), cpp_ret_constructs(C), cpp_lvalue(A)
    ->  cpp_copies_made(C, copy), ( cpp_copy_ctor(C, ref) -> cpp_copy_temp(C, A, A01), cpp_byval_arg(C, A01, A1) ; cpp_uncopied_arg(C, W) -> cpp_refuse_prog(W) ; cpp_refuse(0, class_with_destructor_by_value(C)) )   % its implicit copy too (1.6.196): `f(p)' over `struct P { int n; std::string s; }' where no copy of P stood before it
    ;   cpp_class_of_type(PT, C), cpp_class_of_type_of(A, D), D \== C, cpp_base_hops(D, C, Hops)   % A DERIVED OBJECT WHERE ITS BASE IS TAKEN BY VALUE is SLICED to the base sub-object ([conv.ptr]/[class.copy]): libc++'s `__priority_tag<1>()' handed to the `__priority_tag<0>' fallback of __try_key_extraction_impl
    ->  (   A = compound_lit(_, init([])) -> A1 = compound_lit(base([], [typedef(C)]), init([]))
        ;   ( Hops == [] -> true ; catch(ccl_members_of(base([], [typedef(C)]), []), _, fail) )   % (an empty base two levels below, whose hops end at the class between, 1.6.295: `f(t)' over `f(P)' of `struct T : Q' and `struct Q : P' was `no conversion from 'Q' to 'P'') ... AND WITH NO HOPS every base on the path is EMPTY (0.89's rule: such a base has no sub-object, so the object IS it): the value carries nothing but its TYPE must still be the base's, and the guard `Hops \== []' left `__priority_tag<1>' where `__priority_tag<0>' was wanted -- LLVM refused the store. The evaluation is kept beside the base's own empty aggregate, since A may have effects.
        ->  B1 = compound_lit(base([], [typedef(C)]), init([])), ( cpp_term_calls(A) -> A1 = comma(cast(base([], [void]), A), B1) ; A1 = B1 )   % ... with no word of a value thrown away: `sl(r)' over a tag's derived object said `left operand of comma operator has no effect' (1.6.214)
        ;   cpp_slice_asked(D, C, A, A1) -> true
        ;   cpp_hops(A, Hops, A1) )
    ;   cpp_class_of_type(PT, C) -> cpp_byval_arg(C, A, A1)                                   % a prvalue IS the parameter, the caller's to destroy (0.207)
    ;   A1 = A ),
    cpp_copies_(Ps, As, Bs).
cpp_copies_([_|Ps], [A|As], [A|Bs]) :- cpp_copies_(Ps, As, Bs).
%% ... an arm that is an object of the class made there, `rf(c ? f.g(2) : D(9))' (1.6.214): the call's value was never destroyed, with no word
cpp_cond_made(A, T, Dtor) :- cpp_cond_leaves(A, Ls, []), member(L, Ls), cpp_dtor_prvalue(L, T, Dtor), !, cpp_class_of_type(T, C), forall(member(L1, Ls), ( ( cpp_elidable_arm(L1) -> true ; L1 = comma(_, _), cpp_dtor_prvalue(L1, _, _) ), catch(cpp_class_of_type_of(L1, D), _, fail), D == C )).
cpp_cond_leaves(cond(_, A, B), Ls0, Ls) :- !, cpp_cond_leaves(A, Ls0, Ls1), cpp_cond_leaves(B, Ls1, Ls).
cpp_cond_leaves(comma(_, B), Ls0, Ls) :- nb_getval('$cpp_in_lib', no), !, cpp_cond_leaves(B, Ls0, Ls).   % (1.6.300): `pass(c ? (f(), d ? mk(2) : T(3)) : T(4))' never destroyed mk's value
cpp_cond_leaves(A, [A|Ls], Ls).
%% AN LVALUE OF A CLASS WITH NO COPY FOR A PARAMETER BY VALUE (1.6.214; [dcl.init.general]/16.6.2, [class.copy.ctor]/6): `f(p)' over `void f(std::unique_ptr<int>)' and
%% over a class of the program that declares a move alone are clang++'s `call to implicitly-deleted copy constructor of 'std::unique_ptr<int>'', with its reason and
%% the parameter; they were `not lowered yet: class_with_destructor_by_value(...)'
cpp_uncopied_arg(C, W) :- ( cpp_sdecl(C, copy_ctor, delete) -> cpp_del_special(C, ref), W = deleted_call(ctor, C, none) ; ( cpp_sdecl(C, move_ctor, _) -> true ; cpp_sdecl(C, move_assign, _) -> true ; \+ catch(cpp_special_there(C, copy), _, fail) ), cpp_gone_note(implicit_copy, copy, C, C), W = deleted_call(implicit_copy, C, none) ), !.
%% A MOVE OF A CLASS'S OBJECT AS THE CAST THAT std::move IS, for a reference's initializer, and wherever a conditional or a comma has it (1.6.214;
%% [expr.cond]/4, [expr.comma]/1: an xvalue where its arms are): `Tr d = c ? std::move(a) : std::move(b);' was the safe part's `move of a non-owner'
cpp_moved_cast(paren(I), I1) :- !, cpp_moved_cast(I, I1).
cpp_moved_cast('$cpp_walked'(I), '$cpp_walked'(I1)) :- !, cpp_moved_cast(I, I1).   % ... an `auto &&' or a `const auto &', whose initializer is walked (1.6.259): `auto &&r = std::move(t);' over a class was `move of a non-owner'
cpp_moved_cast(cond(C, A, B), cond(C, A1, B1)) :- !, cpp_moved_cast(A, A1), cpp_moved_cast(B, B1).
cpp_moved_cast(comma(A, B), comma(A, B1)) :- !, cpp_moved_cast(B, B1).
cpp_moved_cast(I, ccast(static, rref([], XT), X)) :- ( I = move(X) ; I = call(scoped(_, move), [X]) ), cpp_lvalue(X), catch(ccl_type_of(X, XT0), _, fail), XT0 \== unknown, ccl_unref(XT0, XT), cpp_class_of_type(XT, _), \+ cpp_holds_owners(XT), !.
%% A PRVALUE OF A DERIVED CLASS WHERE AN OBJECT OF A BASE THAT A CONSTRUCTOR COPIES IS MADE ([dcl.init.general]/16.6.2; 1.6.214): a temporary, its base sub-object moved or copied, and the
%% temporary's own end: `X h() { return Y(7); }' gave Y's bits and never ran ~Y, `f(Y(2))' over `f(X)' ran no copy, and `static_cast<X>(mk())' was `no conversion from 'Y' to 'X''
cpp_derived_prvalue(T, A, C) :- nb_getval('$cpp_in_lib', no), \+ T = ref(_, _), \+ T = rref(_, _), cpp_class_of_type(T, C), nonvar(A), A \= init(_), A \= move(_), catch(cpp_class_of_type_of(A, D), _, fail), D \== C, cpp_derives(D, C), \+ cpp_arg_lvalue(A), \+ cpp_xvalue_object(A), cpp_ret_constructs(C).
cpp_slice_made(C, A, stmt_expr(block([declaration(0, none, T, [var(Tmp, T, none)]), expr(0, call(id(CName), [addr(id(Tmp)), X])), expr(0, id(Tmp))]))) :-
    (   cpp_dtor_prvalue(A, TA, Dtor), ccl_global('$cpp_temps', Ts, none), is_list(Ts) -> ccl_gensym('$tmp', Tmp0), ccl_declare(Tmp0, TA), nb_setval('$cpp_temps', [tmp(Tmp0, TA, Dtor)|Ts]), X = stmt_expr(block([expr(0, assign('=', id(Tmp0), A)), expr(0, id(Tmp0))])) ; X = A ),
    cpp_ctor(C, [move(X)], CName), T = base([], [typedef(C)]), ccl_gensym('$copy', Tmp).
cpp_xvalue_arg(ccast(_, rref(_, _), X), X) :- cpp_lvalue(X), !.   % the object an xvalue names: a cast's lvalue operand, else the xvalue itself, whose reference the constructor's parameter binds
cpp_xvalue_arg(A, A) :- A \= move(_), cpp_xvalue_object(A), !.
%% A VALUE OF AN INSTANCE OR OF A PLAIN STRUCT THAT HOLDS ONES, BOUND TO A REFERENCE PARAMETER, IS A TEMPORARY OF THE STATEMENT TOO (1.6.214;
%% [class.temporary]/4): `ref(mk(2));' over `struct two { int k; vector<int> v; };' and `void ref(const two &)', `ref({1, row(2, 3)})', a
%% member function's, a constructor's and an operator's argument, and a template's `const T &' over a vector<int> leaked the object, with no
%% word: the read's drop is no destructor of the desugaring's (ccl_drop_known/2), which ends it as a class's now
cpp_drop_temp(PT, A, A1) :- ccl_inst_any_drop, cpp_param_ref(PT, PTr), ( PTr = ref(_, _) ; PTr = rref(_, _) ), !, cpp_drop_object(A, A1, _).
cpp_drop_object(A, comma(assign('=', id(Tmp), A), id(Tmp)), Tmp) :- cpp_drop_prvalue(A, T, D), ccl_global('$cpp_temps', Ts, none), is_list(Ts), ccl_gensym('$tmp', Tmp), ccl_declare(Tmp, T), nb_setval('$cpp_temps', [tmp(Tmp, T, D)|Ts]).
cpp_drop_prvalue(compound_lit(T0, _), T, D) :- !, cpp_drop_known(T0, T, D).
cpp_drop_prvalue(stmt_expr(block(Is)), T, D) :- !, append(_, [expr(_, E)], Is), E = compound_lit(_, _), cpp_drop_prvalue(E, T, D).   % a list whose items are made first (cpp_held_list/3)
cpp_drop_prvalue(cond(_, A, B), T, D) :- !, cpp_drop_prvalue(A, T, D), cpp_drop_prvalue(B, _, _).
cpp_drop_prvalue(call(F, _), T, D) :- ( F = id(N), atom(N), ccl_declared(N, fn(R0, _, _)) -> R = R0 ; catch(ccl_type_of(F, T0), _, fail), ir_callee_fn(T0, R, _) ), \+ R = ref(_, _), \+ R = rref(_, _), cpp_drop_known(R, T, D).
%% ... AND THE ITEMS OF A BRACED LIST THAT OWN, WHERE MORE THAN ONE ITEM CALLS (1.6.214; [except.ctor]/3): each is a temporary of the statement until the
%% last one is made, and they are moved into the object then; `u = {word("z"), row(9, 6)};', `return {word("mk"), row(k, 2)};' and `show({word("a"),
%% row(9, 5)});' leaked the first where row throws. Each item with a call is made first, in the list's order. A block's declaration's list has its
%% objects from the read (ccl_held_items/5)
cpp_held_list(T, init(Is), stmt_expr(block(Ss))) :- ccl_inst_any_drop, ccl_global('$cpp_temps', Ts, none), is_list(Ts), ccl_calls_of(Is, 0, K), K > 1, cpp_held_owns(Is), cpp_held_items(Is, Js, Ss, [expr(0, compound_lit(T, init(Js)))]), !.
cpp_held_list(T, I, compound_lit(T, I)).
cpp_held_owns(Is) :- member(item(_, E), Is), ( E = init(Js) -> is_list(Js), cpp_held_owns(Js) ; cpp_drop_prvalue(E, _, _) ), !.
cpp_held_items([], [], Ss, Ss).
cpp_held_items([item(D, E)|Is], [item(D, F)|Js], Ss, Rs) :-
    ( E = init(Is1) -> is_list(Is1), cpp_held_items(Is1, Js1, Ss, Ss1), F = init(Js1) ; ccl_item_calls(E) -> cpp_held_item(E, F, S), Ss = [S|Ss1] ; F = E, Ss = Ss1 ), cpp_held_items(Is, Js, Ss1, Rs).
cpp_held_item(E, move(id(Tmp)), expr(0, A)) :- cpp_drop_object(E, comma(A, _), Tmp), !.
cpp_held_item(E, id(X), declaration(0, none, T, [var(X, T, E)])) :- catch(ccl_type_of(E, T0), _, fail), T0 \== unknown, T0 \= ref(_, _), T0 \= rref(_, _), ccl_strip_quals(T0, T), ccl_gensym('$hv', X), ccl_declare(X, T).
cpp_drop_known(T0, T, D) :- ccl_drop_known(T0, D), ccl_strip_quals(T0, T), !.
cpp_dtor_prvalue(call(id(F), _), base([], [typedef(C)]), Dtor) :- atom(F), ccl_declared(F, fn(R, _, _)), \+ R = ref(_, _), \+ R = rref(_, _), cpp_class_of_type(R, C), cpp_dtor(C, Dtor), !.
cpp_dtor_prvalue(call(F, _), base([], [typedef(C)]), Dtor) :- nb_getval('$cpp_in_lib', no), \+ ( F = id(N), atom(N), ccl_declared(N, fn(_, _, _)) ), catch(( ccl_type_of(F, FT0), ccl_unref(FT0, FT), ccl_resolve_type(FT, FT1) ), _, fail),
    ( FT1 = fn(R, _, _) -> true ; FT1 = ptr(_, FT2), ccl_resolve_type(FT2, fn(R, _, _)) ), \+ R = ref(_, _), \+ R = rref(_, _), cpp_class_of_type(R, C), cpp_dtor(C, Dtor), !.   % ... through a pointer to a function, a table's slot too (1.6.196)
cpp_dtor_prvalue(stmt_expr(block(Ss)), T, Dtor) :- append(_, [declaration(_, none, T, [var(V, _, _)])|Rs], Ss), atom(V), sub_atom(V, 0, _, _, '$sv'), append(_, [expr(_, id(V1))], Rs), V1 == V, !, cpp_class_of_type(T, C), cpp_dtor(C, Dtor).   % ... and the value of GNU's own (cpp_value_once/4)
cpp_dtor_prvalue(stmt_expr(block(Ss)), T, Dtor) :- append(_, [expr(_, E)], Ss), E = stmt_expr(_), !, cpp_dtor_prvalue(E, T, Dtor).
cpp_dtor_prvalue(stmt_expr(block(Ss)), base([], [typedef(C)]), Dtor) :- nb_getval('$cpp_in_lib', no), append(_, [expr(_, E)], Ss), E = call(F, _), ( cpp_dtor_prvalue(E, base([], [typedef(C)]), Dtor) -> true ; cpp_called_fn(F, Ss, fn(R, _, _)), \+ R = ref(_, _), \+ R = rref(_, _), cpp_class_of_type(R, C), cpp_dtor(C, Dtor) ), !.   % ... of a call that a statement expression makes, a virtual one's object held or a pointer to member's (1.6.214): `(b.*pc)().k' never destroyed the value
cpp_dtor_prvalue(call(F, _), base([], [typedef(C)]), Dtor) :- ( compound(F), F \= id(_), F \= member(_, _) -> true ; F = id(N), atom(N), cpp_local(N) ), catch(ccl_type_of(F, T0), _, fail), ir_callee_fn(T0, R, _), \+ R = ref(_, _), \+ R = rref(_, _), cpp_class_of_type(R, C), cpp_dtor(C, Dtor), !.   % ... through a pointer and a class's table (1.6.196)
cpp_dtor_prvalue(comma(_, P), T, Dtor) :- nb_getval('$cpp_in_lib', no), cpp_dtor_prvalue(P, T, Dtor), !.   % a comma's own right value (1.6.219; [expr.comma]/1): `f((nop(), g(1)))' and `t = (nop(), g(2))' never destroyed it
%% a call through a pointer to member function is cpp_memptr_call/4's block, whose last expression is the call; a call's value is one of either form
cpp_memptr_block(Is, R) :- append(_, [expr(0, call(_, _))], Is), member(declaration(0, none, memptr(_, _, fn(R, _, _)), [var(M, _, _)]), Is), atom(M), sub_atom(M, 0, _, _, '$pm'), !.
cpp_called_value(call(_, _)) :- !.
cpp_called_value(stmt_expr(block(Is))) :- cpp_memptr_block(Is, _).
%% ... of a lambda where it is written, and a copy that such a one's block makes (1.6.247): `f(c ? [](S &x) { return x; }(s) : mk(2))' never destroyed the value
cpp_called_value(stmt_expr(block(Is))) :- nb_getval('$cpp_in_lib', no), is_list(Is), append(_, [expr(_, E)], Is), ( E = call(_, _) -> \+ cpp_lvalue(stmt_expr(block(Is))), \+ cpp_xvalue_call(stmt_expr(block(Is))) ; E = stmt_expr(_), catch(cpp_dtor_prvalue(E, _, _), _, fail) ), !.
%% A CALL'S CLASS VALUE THAT IS THROWN AWAY IS A TEMPORARY OF THE STATEMENT, WHICH ITS DESTRUCTOR ENDS ([class.temporary]/4, [expr.context]/2;
%% 1.6.196): `g(4);' of `T g(int);' over a class with a destructor -- a lock_guard's maker, a string's --, `(void)g(4);', `g(4), f();', `c ? g(1) :
%% g(2);' and a for's first and last part never ran it, with no word, whatever the block held leaked. Each such value is given a
%% temporary of the statement, as a member's object is (cpp_prvalue_temp/5); a comma's left operand is thrown away wherever the comma stands
cpp_discard(E, E1) :- ccl_global('$cpp_temps', Ts, none), is_list(Ts), cpp_discard_(E, E1), !.
cpp_discard(E, E).
cpp_discard_(comma(A, B0), comma(A, B)) :- !, cpp_discard_(B0, B).
cpp_discard_(cast(T, X0), cast(T, X)) :- !, ccl_void_typed(T), cpp_discard_(X0, X).
cpp_discard_(ccast(K, T, X0), ccast(K, T, X)) :- !, ccl_void_typed(T), cpp_discard_(X0, X).
cpp_discard_(X, assign('=', id(Tmp), X)) :- catch(cpp_member_prvalue(X, T, Dtor), error(not_lowered(_), _), fail), !, ccl_gensym('$tmpd', Tmp), ccl_declare(Tmp, T), nb_getval('$cpp_temps', Ts), nb_setval('$cpp_temps', [tmp(Tmp, T, Dtor)|Ts]).
cpp_discard_(cond(C, A0, B0), cond(C, A, B)) :- cpp_discard(A0, A), cpp_discard(B0, B), \+ ( A == A0, B == B0 ).
%% an expression that a full expression is, or one whose value a for's part throws away
cpp_full_expr(cpp_discarded(Ctx), E, E1) :- !, cpp_expr(Ctx, E, E0), cpp_discard(E0, E1).
cpp_full_expr(Ctx, E, E1) :- cpp_expr(Ctx, E, E1).
%% THE ARGUMENT OF A BY-VALUE PARAMETER OF A CLASS WITH A DESTRUCTOR IS THE CALLER'S OBJECT (0.207; the Itanium C++ ABI's 3.1.2.3, as
%% clang and gcc have it): a temporary of the statement, built where the callee reads it (the lowering's ir_arg_in_place/4) and
%% destroyed at the end of the full-expression, and on unwinding where it was built (its cleanup flag, cpp_stmt/3). A temporary the
%% roads above registered stays registered, where it was elided before and the callee destroyed it; a copy or a move into `$copy'
%% is registered, its block's declaration the statement's; a call returning the class is materialized into a `$tmp'; a conditional's
%% arms each so, flagged where they are built. Outside a statement walk the argument is as it was.
cpp_byval_arg(C, A0, A) :- cpp_dtor(C, Dtor), ccl_global('$cpp_temps', Ts, none), is_list(Ts), !, cpp_byval_arg_(A0, Dtor, A).
cpp_byval_arg(_, A, A).
cpp_byval_arg_(stmt_expr(block([declaration(0, none, T, [var(Tmp, T, none)])|Is])), Dtor, stmt_expr(block(Is))) :- atom(Tmp), sub_atom(Tmp, 0, _, _, '$copy'), !,
    ccl_declare(Tmp, T), nb_getval('$cpp_temps', Ts), nb_setval('$cpp_temps', [tmp(Tmp, T, Dtor)|Ts]).
cpp_byval_arg_(A, Dtor, A1) :- cpp_dtor_prvalue(A, T, _), !,
    ccl_gensym('$tmp', Tmp), ccl_declare(Tmp, T), nb_getval('$cpp_temps', Ts), nb_setval('$cpp_temps', [tmp(Tmp, T, Dtor)|Ts]),
    A1 = stmt_expr(block([expr(0, assign('=', id(Tmp), A)), expr(0, id(Tmp))])).
cpp_byval_arg_(cond(C, A0, B0), Dtor, cond(C, A, B)) :- !, cpp_byval_arm(A0, Dtor, A), cpp_byval_arm(B0, Dtor, B).
cpp_byval_arg_(comma(I, A0), Dtor, comma(I, A)) :- !, cpp_byval_arg_(A0, Dtor, A).   % (1.6.242)
cpp_byval_arg_(A, _, A).
%% a conditional's arm: a call materialized into a `$tmp' FLAGGED, built only where the arm is taken (cpp_cond_branch/4's rule)
cpp_byval_arm(A, Dtor, stmt_expr(block([expr(0, assign('=', id(Tmp), A)), expr(0, assign('=', id(F), int(1))), expr(0, id(Tmp))]))) :- cpp_dtor_prvalue(A, T, _), !,
    ccl_gensym('$tmp', Tmp), ccl_declare(Tmp, T), ccl_gensym('$tf', F), ccl_declare(F, base([], [int])),
    nb_getval('$cpp_temps', Ts), nb_setval('$cpp_temps', [tmp(Tmp, T, flag(F, Dtor))|Ts]).
cpp_byval_arm(cond(C, A0, B0), Dtor, cond(C, A, B)) :- !, cpp_byval_arm(A0, Dtor, A), cpp_byval_arm(B0, Dtor, B).   % (1.6.214)
cpp_byval_arm(comma(I, A0), Dtor, comma(I, A)) :- !, cpp_byval_arm(A0, Dtor, A).
cpp_byval_arm(A, _, A).
cpp_plain_struct_param(PT0, ST) :- cpp_param_ref(PT0, PT), cpp_param_takes_(PT, ST), \+ cpp_class_of_type(ST, _), once(ccl_resolve_type(ST, RT)), ( RT = base(_, [struct(_, _)]) ; RT = base(_, [union(_, _)]) ), !.
%% AN initializer_list<T> IS THE COMPILER'S TO BUILD ([dcl.init.list]/6): a backing array of the items, which lives
%% as long as the full expression -- here a local of the function, since the lowering allocates every block's
%% locals at its entry -- and the list object through the class's own two-argument constructor over it (private in
%% libc++, `initializer_list(const _Ep *, size_t)'; access is not checked here). `s.insert({5, 2, 9})',
%% `std::vector<int> v = {7, 4, 7}', `std::set<int> s = {1, 2, 3}'. The items are desugared as any argument is.
%% ... OUTSIDE A STATEMENT WALK A LIST OF OBJECTS WAITS FOR ONE (1.6.214), `compound_lit(initializer_list<ET>, init('$il'(ET, Items)))', which
%% cpp_expr/3 builds: a constructor's prologue is written before its body is walked, and there the backing array of a default member
%% initializer's `std::vector<S> v{1, 2};' was an array of default-made objects, `no matching constructor for initialization of 'S''
cpp_init_list(ET, Items, IL) :- cpp_elem_class(ET, EC), ( cpp_has_ctors(EC) ; cpp_dtor(EC, _) ), ccl_global('$cpp_temps', Ts, none), \+ is_list(Ts), !,
    cpp_instantiate_type(initializer_list, [ET], ILT), IL = compound_lit(ILT, init('$il'(ET, Items))).
cpp_init_list(ET, Items, IL) :- cpp_init_list(none, ET, Items, IL).
%% ... AN ARRAY OF OBJECTS IS BUILT ELEMENT BY ELEMENT IN PLACE ([dcl.init.list]/5: each element copy-initialized from its
%% item, a prvalue of the class being the element, C++17's elision; 0.206), as a local array of objects is
%% (cpp_decl_pieces/6), and destroyed at the end of the full expression as a temporary is, the last first, where it was
%% built (its cleanup flag, set once the elements are): it was an aggregate of the items' values, each the bytes of a
%% temporary destroyed at the statement's end -- a list's sentinel pointed into the dead temporary, and `std::vector<
%% std::list<int>> v{{1, 2}, {3}}' aborted. Outside a statement walk (no register of temporaries) it keeps that road.
cpp_init_list(Ctx, ET, Items, stmt_expr(block(Ss))) :- cpp_elem_class(ET, EC), cpp_elem_made(EC), ccl_global('$cpp_temps', Ts0, none), is_list(Ts0), !,
    findall(E2, ( member(item(_, E0), Items), once(( cpp_expr(Ctx, E0, E1), cpp_il_item(ET, E1, E2) )) ), Es), cpp_obj_array(ET, Es, Arr, N, Ss0),
    cpp_instantiate_type(initializer_list, [ET], ILT), cpp_class_of_type(ILT, ILC), cpp_temporary(ILT, ILC, [id(Arr), int(N)], IL),
    append(Ss0, [expr(0, IL)], Ss).
cpp_init_list(Ctx, ET, Items, stmt_expr(block([declaration(0, none, ET, [var(Arr, arr(int(N), ET), init(Items1))]), expr(0, IL)]))) :-
    findall(item(D, E2), ( member(item(D, E0), Items), once(( cpp_expr(Ctx, E0, E1), cpp_il_item(ET, E1, E2a), cpp_list_sans_empty(drop, ET, E2a, E2) )) ), Items1), cpp_il_typed(ET, Items, ETw), cpp_il_narrow(ETw, Items1), length(Items1, N),   % ONCE: a second answer would register a second temporary (nb_setval survives backtracking) and the array would hold both
    ccl_gensym('$il', Arr), ccl_declare(Arr, arr(int(N), ET)),
    cpp_instantiate_type(initializer_list, [ET], ILT), cpp_class_of_type(ILT, ILC), cpp_temporary(ILT, ILC, [id(Arr), int(N)], IL).
%% ... AN ITEM THAT NARROWS IS AN ERROR THERE TOO ([dcl.init.list]/5 and /7; 1.6.291): `std::vector<int> v{1.5};', `v = {1, k}' over a long k and `f({1, 2.5})' over `f(std::initializer_list<int>)' were built, the value cut to an int. A list of items that an int's literal
%% is asks nothing. The element is clang++'s `value_type' where a container's own function takes the list (cpp_il_named/2), in the words alone
cpp_il_typed(ET0, Items, ET) :- ( nb_getval('$cpp_in_lib', no), \+ ( cpp_arith_elem(ET0), \+ ( member(item(_, X), Items), \+ cpp_il_plain(X) ) ), cpp_arith_elem(ET0) -> ( cpp_il_named(ET0, ET1) -> true ; ET1 = ET0 ), ET = ET1 ; ET = ET0 ).
cpp_il_plain(int(V)) :- integer(V), V >= 0, V < 128.
cpp_il_plain(X) :- nonvar(X), functor(X, F, 1), memberchk(F, [chr, bool]).
cpp_il_named(ET, base(Q, [typedef(K)])) :- nb_current('$cpp_il_for', C), atom(C), cpp_lib_class(C), \+ catch('$cpp_inst'(C, inst(basic_string, _)), _, fail), cpp_class(C, cls(_, _, Ms, _, _, _)), once(( member(typedef(_, Vs), Ms), is_list(Vs), memberchk(var(value_type, _, _), Vs) )), ( ET = base(Q, S) -> T = base([], S) ; Q = [], T = ET ), cpp_src_key(value_type, T, value_type, K).
%% the class whose function takes the list, `$cpp_il_for', while G makes it
cpp_il_of(C, G) :- ( nb_current('$cpp_il_for', O) -> true ; O = none ), nb_setval('$cpp_il_for', C), ( catch(G, E, ( nb_setval('$cpp_il_for', O), throw(E) )) -> nb_setval('$cpp_il_for', O) ; nb_setval('$cpp_il_for', O), fail ).
cpp_il_fn_class(Ps, C) :- ( Ps = [P|_], ( P = param(T, this) ; P = param(T, this, _) ), catch(ccl_resolve_type(T, ptr(_, X)), _, fail), catch(cpp_class_of_type(X, C0), _, fail) -> C = C0 ; C = none ).
cpp_il_narrow(ET, Items) :- ( nb_getval('$cpp_in_lib', no), cpp_arith_elem(ET), member(item(_, Xo), Items), \+ cpp_il_plain(Xo) -> nb_setval('$cpp_il_last', il(ET, Items)), forall(( member(item(_, X), Items), \+ cpp_il_plain(X) ), cpp_item_at(X, cpp_narrow_item(ET, X))), nb_setval('$cpp_il_last', none) ; true ).   % (`$cpp_il_last', the list whose item was refused, for the recovery's words of each item)
%% the temporary array of objects of the class ET from the element values Es, `$il': its statements, the elements built in place
%% in order and, where the class has a destructor, the array registered with the statement, flagged once the elements are built
cpp_obj_array(ET, Es, Arr, N, Ss) :- cpp_elem_class(ET, EC), length(Es, N), ccl_gensym('$il', Arr), AT = arr(int(N), ET), ccl_declare(Arr, AT), K1 is N - 1,
    ( cpp_dtor(EC, _) -> cpp_elems_unwind(0, K1, ET, id(Arr), Es, 0, Inits0, []), Inits = [block(Inits0)] ; cpp_elems_from(0, K1, ET, id(Arr), Es, 0, Inits, []) ),
    (   cpp_member_dtor(AT, id(Arr), 0, Ds), Ds \== []
    ->  ccl_gensym('$tf', F), ccl_declare(F, base([], [int])), nb_getval('$cpp_temps', Ts1), nb_setval('$cpp_temps', [tmp(Arr, AT, flag(F, stmts(Ds)))|Ts1]),
        Decl = [], Built = [expr(0, assign('=', id(F), int(1)))]
    ;   Decl = [declaration(0, none, AT, [var(Arr, AT, none)])], Built = [] ),
    append([Decl, Inits, Built], Ss).
%% ... and a class WITH an initializer_list constructor takes a braced initializer through it, before any other
%% constructor over the items ([over.match.list]): `vector(initializer_list<value_type>)' beside `vector(size_type,
%% const value_type &)', which three ints would otherwise have gone to
%% an item of another type converts through the element class's converting constructor, as a call's argument does
%% (0.66): `std::set<std::string> names = {"bob", "amy"}' builds its backing array of strings from literals, and
%% taken raw the lowering cast a pointer to a string. The temporary dies with the statement, as the array does in C++.
cpp_il_item(ET, init(Items), E2) :- cpp_class_of_type(ET, C), '$cpp_inst'(C, inst(initializer_list, [ET2])), !, ( Items == [] -> cpp_temporary(ET, C, [], E2) ; cpp_init_list(ET2, Items, E2) ).   % A LIST OF LISTS (1.6.214; [dcl.init.list]/3.6): `Mat a{{1, 2}, {3, 4}};' over `Mat(std::initializer_list<std::initializer_list<T>>)' was `no matching constructor for initialization of 'std::initializer_list<int>''
cpp_il_item(ET, init(Items), E2) :- cpp_class_of_type(ET, C), cpp_has_ctors(C), cpp_il_braced(C, Items, ET2), !,   % ... through its initializer_list constructor where it has one (0.117): `std::vector<std::vector<int>> v = {{1, 2}, {3}}'
    cpp_il_of(C, cpp_init_list(ET2, Items, IL)), cpp_temporary(ET, C, [IL], E2).
cpp_il_item(ET, init(Items), E2) :- cpp_class_of_type(ET, C), cpp_has_ctors(C), !,   % a BRACED item of a class with constructors list-initializes a temporary through them ([dcl.init.list]): `std::map<std::string, int> m = {{"a", 1}, {"b", 2}}' builds each `pair<const string, int>' from `{"a", 1}', which as an aggregate of the backing array stored the literal's pointer into the string
    findall(V, member(item(_, V), Items), Vs), cpp_list_temporary(ET, C, Vs, E2).
cpp_il_item(ET, E1, E2) :- cpp_class_of_type(ET, C), ccl_type_of(E1, AT), AT \== unknown, \+ cpp_class_of_type_of(E1, C), cpp_converting_ctor(C, E1), !, cpp_implicit_temp(ET, C, E1, E2).
cpp_il_item(_, E, E).
%% ... AND IT IS CHOSEN ONLY WHERE EVERY ITEM FITS ITS ELEMENT TYPE ([over.match.list]/1.1: else the constructors are
%% tried over the items; 0.112): `std::string tag{"t"}' took `basic_string(initializer_list<char>)' for a `const char *'
%% and the string came out empty. An item the inference cannot type, or a braced one, is let through as before.
%% ... an empty list is the default constructor's where the class has one (1.6.283; [dcl.init.list]/3.5): `L a[2]{{1, 2, 3}, {}};' gave the second element to the initializer_list one
cpp_il_ctor_for(C, Items, _) :- Items == [], nb_getval('$cpp_in_lib', no), cpp_class(C, cls(_, _, Ms, _, _, _)), member(ctor(_, _, Ps, _, _), Ms), \+ ( member(P, Ps), P \= param(_, _, _) ), !, fail.   % (a library class's too, 1.6.294: `Node t{1, {}};' over a `std::vector<std::unique_ptr<int>>' member copied the empty list's elements, `call to implicitly-deleted copy constructor of 'std::unique_ptr<int>'')
%% ... and of two such constructors the one whose element type its items fit best ([over.match.list]/1.1, [over.ics.list]/6; 1.6.294): `V b{"x", "y"};' over V's lists of int and of const char * was `no matching constructor'
cpp_il_ctor_for(C, Items, ET) :- Items = [_|_], nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), cpp_il_ctors(C, ETs), ETs = [_, _|_], !, findall(N-ET1, ( member(ET1, ETs), cpp_il_items_score(Items, ET1, S), N is -S ), L0), keysort(L0, [_-ET|_]).
cpp_il_ctor_for(C, Items, ET) :- cpp_il_ctor(C, ET),
    \+ ( cpp_arith_elem(ET), member(item(_, E), Items), E \= init(_), cpp_arg_type(E, AT), AT \== unknown, cpp_arg_fit(ET, E, 0) ), \+ cpp_il_item_misfits(ET, Items).   % only an ARITHMETIC element type refuses: a class one converts its items (`Names{"x", "yy"}' over `initializer_list<std::string>')
%% ... A CONSTRUCTOR TEMPLATE'S AMONG THEM (1.6.290; [over.match.list]/1.1, [temp.deduct.call]/1): `std::seed_seq q{1, 2, 3};' over `template <class _Tp, ...> seed_seq(initializer_list<_Tp>)' was `no matching constructor'
cpp_il_ctor_for(C, Items, ET) :- Items = [_|_], \+ cpp_il_ctor(C, _), catch('$cpp_mt'(C, ctor, TPs, ctor(_, _, [P0|Rest], _, _)), _, fail), ( P0 = param(PT0, _) ; P0 = param(PT0, _, _) ), \+ ( member(R0, Rest), R0 \= param(_, _, _) ),
    cpp_il_param(PT0, EPT), catch(cpp_deduce_items(Items, EPT, TPs, [], B), _, fail), B \== [], cpp_subst(EPT, B, ET), \+ ( member(TP, TPs), arg(2, TP, TN), atom(TN), cpp_term_mentions(ET, TN) ), !.
%% ... and of a CLASS element, an item that no constructor of the element takes (1.6.214; [over.match.list]/1.1: a list constructor that is
%% not viable gives way to the others, over the items): a list itself, `D(std::initializer_list<S> l) : V{l}', whose l was read as one S,
%% `member_not_constructed('S', 1)', and a braced item of a length that none has, `V v{{1, 2}};' over `S(int)', V's list in braces of
%% its own, `no matching constructor for initialization of 'S''
%% ... and a list of two items or more, or one in the list, for a scalar (1.6.284): `A e{{1, 2}, 7}' over `A(std::initializer_list<int>, int = 0)' was `excess elements in scalar initializer', where the constructor takes the two
cpp_il_item_misfits(ET, Items) :- nb_getval('$cpp_in_lib', no), member(item(_, init(Is)), Items), ( Is = [_, _|_] -> true ; Is = [item(_, init(_))] ), catch(cpp_braced_scalar_type(ET), _, fail), \+ cpp_class_of_type(ET, _), !.
cpp_il_item_misfits(ET, Items) :- cpp_class_of_type(ET, EC), '$cpp_inst'(EC, inst(initializer_list, [ET2])), !, member(item(_, init(Is)), Items), cpp_il_item_misfits(ET2, Is), !.   % a list of lists by the inner lists' items (1.6.284): `M a{{1, 2, 3}, {4}}' was refused by the count that the list's own constructor takes
cpp_il_item_misfits(ET, Items) :- cpp_class_of_type(ET, EC), member(item(_, E), Items),
    ( E = init(Is) -> cpp_has_ctors(EC), \+ cpp_aggregate_class(EC), Is = [_, _|_], length(Is, N), \+ cpp_ctor_of_count(EC, N), \+ cpp_il_ctor_for(EC, Is, _)
    ; cpp_class_of_type_of(E, D), '$cpp_inst'(D, inst(initializer_list, _)), D \== EC, \+ cpp_converting_ctor(EC, E) ), !.
cpp_ctor_of_count(C, N) :- cpp_class(C, cls(_, _, Ms, _, _, _)), member(M, Ms), ( M = ctor(_, _, Ps, _, _) -> true ; M = template(_, _, ctor(_, _, Ps, _, _)) ), ( member(pack(_), Ps) ; member(param(pack(_), _), Ps) ; cpp_arity_fits(Ps, N) ), !.
cpp_arith_elem(ET) :- catch(ccl_resolve_type(ET, R), _, fail), ( ccl_is_integer(R) ; ccl_is_float(R) ), !.
%% THE CLASS A BRACED TEMPORARY NAMES, through the type hook as a declaration's type goes: a name, a template-id, a qualified name. What is
%% no class, or does not resolve, is no braced class here, and the call road takes the form as it always did
cpp_braced_class(F, T, C) :- cpp_braced_spec(F, Spec), \+ cpp_raw_type(base([], [Spec])),   % a name over a template's own, unbound parameter is no class to ask: an instance by its spelling can run to the budget
    catch(cpp_type(base([], [Spec]), T), error(not_lowered(_), _), fail), cpp_class_of_type(T, C), cpp_class_l(C, _).
cpp_braced_spec(id(N), typedef(N)) :- atom(N).
cpp_braced_spec(tmpl(N, As), typedef(tmpl(N, As))).
cpp_braced_spec(scoped(P, N), typedef(scoped(P, N))).
%% a braced temporary named by a class template's bare name, and the callee that names its deduced instance
cpp_braced_ctad(id(N), N, Args, tmpl(N, Args)) :- atom(N), \+ cpp_local(N), cpp_ctad_name(N, N).
cpp_braced_ctad(scoped(P, N), N, Args, scoped(P, tmpl(N, Args))) :- atom(N), \+ catch(cpp_scope_class(P, _), _, fail).
%% THE INITIALIZER_LIST CONSTRUCTOR OF A BRACED LIST: a list of items, one that does not come from the class itself or a class derived from it
%% ([dcl.init.list]/3.2: `std::vector<int>{v}' of a vector copies it), and items the element type takes (cpp_il_class_items_fit)
cpp_il_braced(C, Items, ET) :- Items \== [], cpp_il_ctor_for(C, Items, ET), \+ cpp_il_copy(C, Items), cpp_il_class_items_fit(ET, Items).
cpp_il_copy(C, [item(_, E)]) :- E \= init(_), cpp_arg_type(E, AT), AT \== unknown, cpp_class_of_type_of(E, D), ( D == C ; cpp_derives(D, C) ), !.
%% ... AND FOR A CLASS ELEMENT TYPE every item of a known type is one of a class, or one the element's constructors convert: `std::vector<std::string>{3, "x"}'
%% has no list constructor to take it (an int is no string) and is the (count, value) one
cpp_il_class_items_fit(ET, Items) :- cpp_class_of_type(ET, EC), !, \+ ( member(item(_, E), Items), E \= init(_), ccl_type_of(E, AT), AT \== unknown, \+ cpp_class_of_type_of(E, _), \+ cpp_converting_ctor(EC, E) ).   % the INFERENCE's type only: an item it cannot type is let through, and nothing is desugared twice
cpp_il_class_items_fit(_, _).
%% AN ITEM FITS AN initializer_list<T> ELEMENT when it fits T, or T is a class whose converting constructor takes it (0.117): `std::vector<std::string>({"x", "y"})'
%% has the list conversion ([over.ics.rank]/3.1, the better one) though each literal is converted to a string; scored 0 for that, the list constructor was no
%% candidate and the arity alone chose `vector(const allocator_type &)', handing the allocator three strings
cpp_il_elem_fits(T, E) :- cpp_arg_fit(T, E, Sk), Sk > 0, !.
cpp_il_elem_fits(T, E) :- E \= init(_), cpp_class_of_type(T, TC), ccl_type_of(E, AT), AT \== unknown, \+ cpp_class_of_type_of(E, _), cpp_converting_ctor(TC, E).
%% ... its first parameter may have a default, and each other has one ([dcl.init.list]/2; 1.6.284): `P q{1, 2}' over `P(std::initializer_list<int> l = {})' was `no matching constructor'
cpp_il_ctor(C, ET) :- cpp_class(C, cls(_, _, Ms, _, _, _)), member(ctor(_, _, Ps, _, _), Ms), cpp_il_ctor_params(C, Ps, ET), !.
cpp_il_ctors(C, ETs) :- cpp_class(C, cls(_, _, Ms, _, _, _)), findall(ET, ( member(ctor(_, _, Ps, _, _), Ms), cpp_il_ctor_params(C, Ps, ET) ), ETs).
cpp_il_items_score(Items, ET, S) :- findall(S1, ( member(item(_, E), Items), once(cpp_il_item_score(ET, E, S1)) ), Ss), length(Items, N), length(Ss, N), msort(Ss, [S|_]).
cpp_il_item_score(_, E, 0.5) :- E \= init(_), cpp_arg_type(E, AT), AT == unknown.
cpp_il_item_score(ET, E, S) :- cpp_arg_fit(ET, E, S), S > 0.
cpp_il_item_score(ET, E, 0.25) :- E \= init(_), cpp_il_elem_fits(ET, E).
cpp_il_ctor_params(C, [P0|Rest], ET) :- ( P0 = param(PT0, _) ; P0 = param(PT0, _, _) ), ( Rest == [] -> true ; nb_getval('$cpp_in_lib', yes) -> true ; cpp_lib_class(C) -> true ; \+ ( member(R0, Rest), R0 \= param(_, _, _) ) ),
    cpp_in_class(C, cpp_param_ref(PT0, PT)), ccl_unref(PT, PT1), cpp_class_of_type(PT1, ILC), '$cpp_inst'(ILC, inst(initializer_list, [ET])).
%% a class with a constructor whose ONE parameter takes the argument -- checked in the class, whose words it is
%% written in, and by the fit rather than the arity, since every class with a one-argument constructor would pass
%% THE CLASS A PARAMETER TAKES: by value, or through a reference that may bind a TEMPORARY -- a const lvalue
%% reference or an rvalue one, which C++ materializes one for. `v.push_back("alpha")' on a vector of strings takes
%% `const_reference', and with only the by-value test the `const char *' went straight through as if it were one.
cpp_param_takes_class(PT0, C) :- cpp_param_ref(PT0, PT), cpp_param_takes_(PT, T), cpp_class_of_type(T, C).
cpp_param_takes_(ref(Q, T), T) :- !, ( memberchk(const, Q) -> true ; T = base(Q2, _), memberchk(const, Q2) ).
cpp_param_takes_(rref(_, T), T) :- !.
cpp_param_takes_(T, T).
%% EXPLICIT(BOOL) ([dcl.fct.spec]/4, C++20; 0.197): a constructor or a conversion function is explicit where its specifier is
%% `explicit', or `explicit(E)' with E true where the member is asked -- desugared in its class, a template's own
%% parameters bound first (cpp_explicit_under/3) -- and E that does not fold is no explicit specifier, as before. The
%% reader kept `explicit(E)' and no road asked it, so every such member converted implicitly: `is_convertible_v<int,
%% std::optional<A>>' over `explicit A(int)' was true, and libc++'s pair and optional write their constructors so at C++20
cpp_is_explicit(_, Qs) :- memberchk(explicit, Qs), !.
cpp_is_explicit(C, Qs) :- memberchk(explicit(E), Qs), !, \+ cpp_explicit_open(C, E), cpp_explicit_true(C, E).
%% A CONSTRUCTOR TEMPLATE'S CONDITION THAT NAMES ITS OWN PARAMETERS SAYS NOTHING BEFORE THEY ARE DEDUCED (1.6.218): `explicit(!is_convertible_v<U, T>)' asked with U free is a trait over no type, false,
%% and `std::expected<int, std::string> f() { return 1; }' and `std::optional<int &> r = x;' found no converting constructor; cpp_explicit_under/3 asks it under the deduced bindings
cpp_explicit_open(C, E) :- atom(C), '$cpp_mt'(C, _, TPs, M), arg(2, M, Qs), is_list(Qs), memberchk(explicit(E1), Qs), E1 == E, member(tparam(_, P, _), TPs), cpp_term_mentions(E, P), !.
cpp_explicit_under(_, Qs, _) :- memberchk(explicit, Qs), !.
cpp_explicit_under(C, Qs, B) :- memberchk(explicit(E), Qs), !, cpp_subst(E, B, E1), cpp_explicit_true(C, E1).
cpp_explicit_true(C, E) :- catch(cpp_in_class(C, ( cpp_expr(none, E, E1), cpp_ce_bool(E1, V) )), _, fail), !, V == true.
cpp_converting_ctor(C, A) :- cpp_text_apart(C, A), !, fail.
cpp_converting_ctor(C, A) :- cpp_ics_ctor_makes(C, A, R), !, memberchk(R, [yes, amb]).   % by the implicit conversion sequences (1.6.295)
cpp_converting_ctor(C, A) :- cpp_class(C, cls(_, _, Ms, _, _, _)), member(ctor(_, Qs, Ps, _, _), Ms), \+ cpp_is_explicit(C, Qs),   % never an EXPLICIT one ([class.conv.ctor]: no implicit conversion through it; libc++'s `explicit basic_string(const _Tp &)' from a string_view)
    cpp_arity_fits(Ps, 1), \+ cpp_own_class_param(C, Ps),   % and never the COPY or the MOVE constructor, which converts nothing: `__self_view(__str)' fitted string_view's defaulted copy constructor THROUGH the string's conversion operator (0.80 synthesizes such constructors), and the copy took the string's bytes for a string_view's -- the conversion operator is the road (cpp_temporary's conversion clause)
    catch(cpp_in_class(C, cpp_args_fit(Ps, [A])), error(not_lowered(_), _), fail), !.   % the fit test resolves types and may REFUSE: a refusal here is no conversion, never the caller's error
cpp_converting_ctor(C, A) :- '$cpp_mt'(C, ctor, TPs, ctor(_, Qs, Ps, _, _)), \+ cpp_is_explicit(C, Qs), cpp_arity_fits(Ps, 1),
    Ps = [P1|_], ( P1 = param(PT0, _) ; P1 = param(PT0, _, _) ), \+ ( member(tparam(_, TP, _), TPs), cpp_names_in(PT0, TP) ),   % ... but never a parameter written over the template's OWN parameters, which the fit would RESOLVE and instantiate on the free name: `reverse_iterator(const reverse_iterator<_Up> &)' made `reverse_iterator<_Up>', whose registration looped (146,000 flattens to the cap); the template road below deduces it
    catch(cpp_in_class(C, cpp_args_fit(Ps, [A])), error(not_lowered(_), _), fail), !.   % ... or a constructor TEMPLATE, which is how libc++ writes `basic_string(const _CharT *, const _Allocator & = _Allocator())' -- the one every `v.push_back("alpha")' needs
cpp_converting_ctor(C, A) :- '$cpp_mt'(C, ctor, TPs, ctor(_, Qs, Ps, _, _)), \+ memberchk(explicit, Qs), cpp_arity_fits(Ps, 1),
    ( memberchk(explicit(_), Qs), nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), cpp_arg_type(A, AT), AT \== unknown -> cpp_ctor_tmpl_takes(C, TPs, Qs, Ps, AT) ; true ), !,   % (its condition asked under what the value deduces, 1.6.284: `explicit(sizeof(U) > sizeof(T))' made `g(S<short>)' a candidate for an S<int>)
      % ... or one whose parameter is written over its OWN template parameters, `pair(const pair<_U1, _U2> &)': no fit can be read off the raw type, so the template road decides (deduced, its signature checked in the class); libc++'s map::insert returns the tree's pair<__tree_iterator, bool> where its own pair<iterator, bool> is the result
    (   nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C) -> findall(T1-M1, ( '$cpp_mt'(C, ctor, T1, M1), M1 = ctor(_, Q1, P1, _, _), \+ memberchk(explicit, Q1), cpp_arity_fits(P1, 1) ), Cs), catch(cpp_ctor_holding(Cs, C, [A], Hs), error(not_lowered(_), _), fail), Hs \== []   % by its declaration, never by its body (1.6.284; [temp.deduct]/8): `f(3)' over `f(O<int>)' and `f(O<const char *>)', whose constructor template's `v(u)' takes no int, is ambiguous
    ;   catch(cpp_member_template_ctor(C, [A], _), error(not_lowered(_), _), fail) ).
%% ... A STRING OF THE LIBRARY, OR A VIEW OF ONE, CONVERTS FROM NO TEXT OF OTHER CHARACTERS (1.6.218): `k(L"a")' over `const std::string &' beside `const std::wstring &' took the first
%% declared with no word, and `std::stoi(L"1234")' was 1, the wide text's first byte
cpp_text_apart(C, A) :- atom(C), '$cpp_inst'(C, inst(K, [CT|_])), memberchk(K, [basic_string, basic_string_view]), catch(( cpp_arg_type(A, AT0), AT0 \== unknown, ccl_unref(AT0, AT), ccl_resolve_type(AT, R), ( R = ptr(_, B) ; R = arr(_, B) ),
        ccl_resolve_type(B, base(_, K1)), cpp_text_kind(K1), ccl_resolve_type(CT, base(_, K0)), cpp_text_kind(K0) ), _, fail), !, K1 \== K0.
cpp_text_kind([W]) :- memberchk(W, [char, wchar_t, char8_t, char16_t, char32_t]).
%% an explicit constructor that takes one value of this type, a template's too (1.6.196)
cpp_explicit_takes(C, A) :- cpp_class(C, cls(_, _, Ms, _, _, _)), member(ctor(_, Qs, Ps, _, _), Ms), cpp_is_explicit(C, Qs), cpp_arity_fits(Ps, 1), catch(cpp_in_class(C, cpp_args_fit(Ps, [A])), error(not_lowered(_), _), fail), !.
cpp_explicit_takes(C, A) :- '$cpp_mt'(C, ctor, _, ctor(_, Qs, Ps, _, _)), memberchk(explicit, Qs), cpp_arity_fits(Ps, 1), !, catch(cpp_member_template_ctor(C, [A], _), error(not_lowered(_), _), fail).
%% ... and one whose parameter's class a converting constructor or the value's conversion function makes, `static_cast<Par>(q)' of `explicit Par(std::string_view)' over a `const char *q' (1.6.214)
cpp_explicit_takes(C, A) :- cpp_class(C, cls(_, _, Ms, _, _, _)), member(ctor(_, _, Ps, _, _), Ms), cpp_arity_fits(Ps, 1), Ps = [P|_], cpp_param_type_of(P, PT0), cpp_param_ref(PT0, PT1), ccl_unref(PT1, PT), cpp_class_of_type(PT, CP), CP \== C,
    ( catch(cpp_converting_ctor(CP, A), error(not_lowered(_), _), fail) -> true ; cpp_class_of_type_of(A, CA), cpp_conv_by_any_(implicit, CA, PT) ), !.
cpp_arg_derives(A, C) :- cpp_class_of_type_of(A, AC), AC \== C, cpp_derives(AC, C), !.
cpp_own_class_param(C, [P|_]) :- ( P = param(PT0, _) ; P = param(PT0, _, _) ), catch(cpp_in_class(C, cpp_param_ref(PT0, PT1)), error(not_lowered(_), _), fail), ccl_unref(PT1, PT2), cpp_class_of_type(PT2, C), !.
%% a value of a class made by its copy or its move constructor from an object: the statement's temporary where the class has a destructor, which the
%% object that it initializes takes over (cpp_temp_elide/2)
cpp_copied_value(C, K, X, E) :- ( K == rref, cpp_copy_ctor(C, rref) -> cpp_move_temp(C, X, E0) ; cpp_copy_temp(C, X, E0) ),
    (   cpp_dtor(C, D), ccl_global('$cpp_temps', Ts, none), is_list(Ts), E0 = stmt_expr(block([declaration(_, _, T, [var(Tmp, T, none)])|Is])) -> nb_setval('$cpp_temps', [tmp(Tmp, T, D)|Ts]), E = stmt_expr(block(Is))
    ;   E = E0 ).
cpp_copy_temp(C, A, stmt_expr(block([declaration(0, none, T, [var(Tmp, T, none)]), expr(0, call(id(CName), [addr(id(Tmp)), A])), expr(0, id(Tmp))]))) :-
    T = base([], [typedef(C)]), cpp_implicit_ctor(C, [A], CName), ccl_gensym('$copy', Tmp).
cpp_move_temp(C, X, stmt_expr(block([declaration(0, none, T, [var(Tmp, T, none)]), expr(0, call(id(CName), [addr(id(Tmp)), X])), expr(0, id(Tmp))]))) :-   % the move constructor chosen over `move(x)', the object itself handed to its reference parameter
    T = base([], [typedef(C)]), cpp_ctor(C, [move(X)], CName), ccl_gensym('$copy', Tmp).
%% a call's declared result, read with no walk of the call (1.6.159, the range-for over a call's array): a member function's by its
%% object's class, a function's by its name where one function has it
cpp_call_ret_type(call(member(O, M), As), Ret) :- !, atom(M), ccl_type_of(O, OT), cpp_class_of_type(OT, C), cpp_method(C, M, As, Fn, _), ccl_declared(Fn, fn(Ret, _, _)).
cpp_call_ret_type(call(id(F), _), Ret) :- atom(F), findall(T, ccl_declared(F, T), [fn(Ret, _, _)]).
