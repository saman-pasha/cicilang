%% ccl_cpp_init.pl -- the initialization of globals, static members and bases: a function's deduced result, an object
%% constructed at compile time or dynamically, the inline variables, the constructors' initializers, a
%% function-try-block, a union's and an array member's construction. A part of the C++ desugaring that ccl_cpp.pl
%% loads (0.223): its rules as they stood there, in their order.

%% A PLAIN FUNCTION'S DEDUCED RESULT, `auto f()', `auto &f()', `const auto &f()' (C++14, [dcl.spec.auto]; the lvalue reference forms 0.117): by value the first return's type
%% decayed, by reference that type itself under the reference -- `auto &gr() { return g; }' was `not lowered yet: auto' at its first call. `auto &&' (a forwarding reference) stays as it was
cpp_auto_result(base(_, [auto])).
cpp_auto_result(ref(_, base(_, [auto]))).
cpp_auto_result(rref(_, base(_, [auto]))).   % a FORWARDING REFERENCE result (0.121): `auto &&' is `T &' for an lvalue return, `T &&' for any other
cpp_auto_result(ptr(_, T)) :- cpp_auto_pointee(T).   % ... and a pointer's (1.6.219, cpp_auto_ptr_ret/3)
%% A FREE FUNCTION'S TRAILING `decltype' OVER ITS PARAMETERS IS ITS RESULT (0.127; the reader keeps it, ccl_trailing_ret), resolved with the
%% parameters declared as a member's is (cpp_method_ret)
cpp_decltype_ret(Ret0, Ps, Ret) :- cpp_has_decltype(Ret0), cpp_with_params(Ps, [], cpp_type(Ret0, Ret)), !.
cpp_fn_auto_ret(base(Q, [auto]), Ps, Body, Ret) :- memberchk(decltype_auto, Q), !, cpp_decltype_auto_ret(none, Ps, Body, Ret).
cpp_fn_auto_ret(base(_, [auto]), Ps, Body, Ret) :- !, cpp_lambda_ret(Ps, Body, Ret).
cpp_fn_auto_ret(ptr(Q, P), Ps, Body, Ret) :- !, cpp_lambda_ret(Ps, Body, R), ( ck_sub_term(return(L, _), Body), integer(L) -> true ; L = 0 ), cpp_at_line(L, cpp_auto_ptr_ret(ptr(Q, P), R, Ret)).
cpp_fn_auto_ret(Ret0, Ps, Body, Ret) :- Ret0 =.. [K, Q, base(QA, [auto])], cpp_lambda_ret_mode(none, Ps, Body, keep, T0, Lv), ccl_unref(T0, T1), cpp_merge_quals(QA, T1, T), cpp_ref_auto_result(K, Q, T, Lv, Ret).
%% ... the reference a deduced result is: `auto &' always an lvalue reference, `auto &&' one for an lvalue return and an rvalue reference for the rest ([dcl.spec.auto]/[temp.deduct.call]/3)
cpp_ref_auto_result(ref, Q, T, _, ref(Q, T)).
cpp_ref_auto_result(rref, Q, T, Lv, R) :- ( Lv == yes -> R = ref(Q, T) ; R = rref(Q, T) ).
%% A POINTER'S PATTERN OVER auto IS THE RETURNED VALUE'S TYPE UNDER IT ([dcl.type.auto.deduct]/4; 1.6.219): `auto *f(int *x) { return x; }', `const auto *q() { return i; }' and `auto **r()',
%% a member's, a lambda's and a template's too, were `cannot initialize return object of type 'auto *'', valid programs refused in every version
cpp_auto_pointee(T) :- nonvar(T), ( T = base(_, [auto]) -> true ; T = ptr(_, T1), cpp_auto_pointee(T1) ).
cpp_auto_ptr_ret(Pat, R, Ret) :- ( cpp_auto_ptr_as(Pat, R, Ret0) -> Ret = Ret0 ; ir_type_aka(Pat, PS), ir_type_aka(R, RS), cpp_refuse_prog(fault(['cannot deduce return type \'', PS, '\' from returned value of type \'', RS, '\''])) ).
cpp_auto_ptr_as(base(Q, [auto]), T, T1) :- cpp_merge_quals(Q, T, T1).
cpp_auto_ptr_as(ptr(Q, P), T, ptr(Q, E1)) :- ( T = ptr(_, E) -> true ; catch(ccl_resolve_type(T, ptr(_, E)), _, fail) ), cpp_auto_ptr_as(P, E, E1).
cpp_plain_members(Ms0, Ms) :- cpp_members_own([], Ms0, Ms1), cpp_plain_members_(Ms1, Ms).   % a decltype over a member before it, a plain struct's too (1.6.219): `struct Z { int *a; decltype(*a) c; };' was `decltype_unknown'
cpp_plain_members_([], []).
cpp_plain_members_([member(T, A, W)|Ms], [member(T1, A, W1)|Ms1]) :- !, ( cpp_type(T, T2) -> cpp_fold_aligned(T2, T1) ; T1 = T ), cpp_own_width(W, W1), cpp_plain_members_(Ms, Ms1).
cpp_plain_members_([M|Ms], [M|Ms1]) :- cpp_plain_members_(Ms, Ms1).
%% (a bit-field's width by the block's constants, whose names the lowering's tables have not, 1.6.219: `constexpr int k = 5; struct B { unsigned lo : k; };' was `no member named 'lo' in 'B'')
cpp_own_width(W, int(V)) :- compound(W), W \= int(_), nb_getval('$cpp_in_lib', no), ( cpp_class_ctx(Cx) -> true ; Cx = none ), catch(( cpp_expr(Cx, W, W1), cpp_const_int(W1, V) ), _, fail), integer(V), !.
cpp_own_width(W, W).
%% A FILE-SCOPE OBJECT IS DECLARED UNDER ITS RESOLVED TYPE (0.112): the table holds the type as the reader wrote it,
%% `std::string_view' -- a scoped name the inference cannot resolve -- so `g.size()' on `constexpr std::string_view
%% g{"hello"}' found no class and stayed a raw member call; resolved here, the method road takes it
cpp_redeclare_globals([], []).
cpp_redeclare_globals([var(N, T0, _)|Vs], [var(_, T, _)|Ws]) :-
    ( atom(N), ( T \== T0 -> true ; catch(ccl_gdeclared(N, DT), _, fail), DT \== T, cpp_anon_class_in(DT) ), \+ T = fn(_, _, _), ccl_locals([]) -> ccl_gdeclare([N-T]), ccl_tables_changed ; true ),
    cpp_redeclare_globals(Vs, Ws).
%% ... an object of an unnamed class, whose type the read's table holds with no name (1.6.193, cpp_sco_items/2)
cpp_anon_class_in(base(_, [C])) :- !, compound(C), ( C = class(_, anon, _, _) -> true ; C = union(_, Ms), is_list(Ms), cpp_union_class_decl(Ms) ).   % ... and a union's with a member function, named or not
cpp_anon_class_in(T) :- compound(T), ( T = arr(_, X) ; T = ptr(_, X) ), !, cpp_anon_class_in(X).
%% ... AND A STATIC DATA MEMBER'S DEFINITION OUT OF ITS CLASS (1.6.214; [expr.const]/4, [class.static.data]/4): after `const int S::k = 5;' and
%% `constexpr O O::less{-1};' the member is a constant as a namespace's object is; `static_assert(S::k == 5)', a bound and a case over one were `static
%% assertion expression is not an integral constant expression' in every version, the idiom of a class's constants of its own type
cpp_static_def_const(L, C, Sto, B, N, T, I0, I) :- nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), I0 \== none, B = base(Q, _), memberchk(const, Q), !,
    (   cpp_class_of_type(T, TC), cpp_has_ctors(TC)
    ->  I = I0, ( cpp_agg_usable(B), nb_current('$cpp_ctor_av', av(AV)) -> atom_concat('$cpp_gagg:', N, GK), nb_setval(GK, agg(T, '$value'(AV), global)), nb_setval('$cpp_cx_seen', yes) ; true )
    ;   cpp_fold_const_inits(B, Sto, [var(N, T, I0)], [var(N, T, I0)], [var(_, _, I)]), ccl_note_own_constant(declaration(L, Sto, B, [var(N, T, I)])) ).
cpp_static_def_const(_, _, _, _, _, _, I, I).
%% A FILE-SCOPE `const' OBJECT INITIALIZED BY A CONSTEXPR CALL TAKES ITS VALUE ([expr.const]; 0.95): `constexpr int N =
%% twice(21);' reached the lowering as a call in a global's initializer (0.88's cpp_global_const folds such a name
%% where a CONSTANT is asked for, and the lowering never asks). Only where the fold answers: any other initializer
%% stays what it was.
cpp_fold_const_inits(base(Q, S), Sto, Rs, Vs, Ws) :- memberchk(const, Q), !, ( cpp_agg_usable(base(Q, S)) -> U = yes ; U = no ), cpp_fold_const_inits_(U, Sto, Rs, Vs, Ws).
cpp_fold_const_inits(_, Sto, Rs, Vs, Ws) :- cpp_fold_ctor_inits_(Sto, Rs, Vs, Ws).
%% A GLOBAL OF A CLASS WITH A CONSTRUCTOR IS CONSTRUCTED AT COMPILE TIME ([basic.start.static]: constant initialization
%% where the constructor is constexpr and its arguments constant; 0.99): the constructor runs in the evaluator over a
%% cell holding the class's zero, and the cell's value is the global's initializer. This compiler runs no dynamic
%% initialization, so a constructor the evaluator cannot run is refused by name, where the lowering met `global_init(ctor(...))'.
cpp_fold_ctor_inits_(_, _, [], []).
cpp_fold_ctor_inits_(Sto, [R|Rs], [var(N, T, I)|Vs], [var(N, T, I1)|Ws]) :-
    ( cpp_global_object(Sto, N, T, I, C) -> cpp_global_ctor_init(Sto, R, N, T, C, I, I1), cpp_folded_words(I, I1) ; I1 = I ),
    cpp_fold_ctor_inits_(Sto, Rs, Vs, Ws).
%% ... A VALUE THAT THE EVALUATOR MAKES SAYS THE WORDS OF THE INITIALIZER THAT IT REPLACES (1.6.214; clang's Sema checks the operator as it is written): `constexpr
%% std::string_view tail{"hello, world" + 7};' is a pointer into the literal and a count, and clang's `adding 'int' to a string does not append to the string' was lost.
%% A value that keeps the sum, and an initializer that the run time runs, are the lowering's to say (ir_str_plus_warn/2)
cpp_folded_words(I0, I1) :- nb_current('$cpp_in_lib', no), compound(I0), I0 \== I1, I1 \== none, \+ cpp_lit_plus_in(I1, _), !,
    (   I0 \= init(_), I0 \= ctor(_) -> ( nb_current('$cpp_line', L) -> true ; L = 0 ), ( nb_current('$ir_line', L0) -> true ; L0 = 0 ), nb_setval('$ir_line', L), ( catch(ir_dry_words(I0, Ws), _, fail) -> true ; Ws = [] ), nb_setval('$ir_line', L0), forall(( member(W, Ws), ir_parse_word(W) ), cpp_warn(W))   % every word of the parse (1.6.218), a conversion's being the value's (cpp_ce_word/5): `constexpr bool c = f(0) || f(3);', `constexpr int k = f(1) << 2 + 1;'
    ;   forall(cpp_lit_plus_in(I0, S), cpp_warn(str_plus(S))) ).
cpp_folded_words(_, _).
cpp_lit_plus_in(E, S) :- ck_sub_term(X, E), compound(X), X = bin('+', A, B), ( ccl_string_item(A) -> K = B ; ccl_string_item(B), K = A ), catch(( ccl_type_of(K, T), ccl_resolve_type(T, R), ccl_is_integer(R), ir_type_aka(T, S) ), _, fail).
%% a global of a class with constructors, given an initializer of another type -- or none, where its default
%% construction is no trivial one (0.112: `Tag g;' had been its zero bytes, the constructor never run)
cpp_global_object(Sto, N, T, I, C) :- atom(N), cpp_class_of_type(T, C), ( cpp_has_ctors(C) -> true ; I = init(_), cpp_agg_member_constructs(C) ),   % ... and an aggregate whose member constructs, given its braces (1.6.56)
    ( I \== none -> true ; Sto \== extern, \+ cpp_trivial_default(C) ), !.   % a value of the class itself too (0.112): `static Tag t = Tag(3)' constructs t, `T h = g' copies g
%% ... AND A GLOBAL OF A CLASS WITH NO CONSTRUCTOR, GIVEN A VALUE THAT THE RUN TIME MAKES ([basic.start.dynamic]/1; 1.6.72): `P p2 =
%% p1;' over a global `P p1{1};', `P p3 = mk();' and a closure's copy, `decltype(lam) l2 = lam;', reached the lowering raw,
%% `not lowered yet: global_init(id(p1))', where clang++ copies the value before main
cpp_global_object(Sto, N, T, I, C) :- atom(N), Sto \== extern, I \== none, I \= init(_), \+ ( T = base(Q0, _), ( memberchk(const, Q0) ; memberchk(constexpr, Q0) ) ), cpp_class_of_type(T, C), \+ cpp_has_ctors(C),   % a const or constexpr one keeps its fold ([dcl.constexpr]/10): `constexpr P origin = make(7);' is a constant
    cpp_unbrace(I, IV), cpp_runtime_init(IV), !.
%% A STATIC DATA MEMBER OF A CLASS WITH CONSTRUCTORS, DEFINED OUT OF ITS CLASS, IS CONSTRUCTED AS A NAMESPACE-SCOPE OBJECT
%% IS (0.186; [class.static.data]/4): at compile time where the evaluator runs its constructor, else before main, in the
%% class's words and access. The road was a scalar's: `const O O::low(3);' and `const O O::low = O(3);' reached the
%% lowering raw (`global_init(ctor(...))'), and `const O O::low{3};' over `O(int x) : v(x * 2)' was the aggregate {3},
%% where clang++ gives 6 -- a silent wrong answer. A library class's such statics take its class's road (`'$cpp_sinit'',
%% cpp_static_constructed/4). `qualparam.cpp', `globalprvalue.cpp'.
cpp_static_object_init(Cx, Sto, N, T, Raw, I, I1) :-
    (   cpp_global_object(Sto, N, T, I, C) -> cpp_with_access_scope(Cx, cpp_global_ctor_init(Cx, Sto, var(N, T, Raw), N, T, C, I, I1))
    ;   I1 = I ).
cpp_fold_ctor_init(N, T, C, I, I1) :- ( cpp_ce_object(C, cpp_fold_ctor_value(T, C, I, I0)) -> I1 = I0 ; cpp_refuse(0, dynamic_initialization_of_global(N, C)) ).
%% the compile-time attempt with no trace left behind: its walk may register temporaries in the statement's register,
%% which a failed attempt must not leave there to be destroyed unconstructed
cpp_fold_quietly(T, C, I, IV) :- ccl_global('$cpp_temps', B, none),
    ( catch(cpp_ce_object(C, cpp_fold_ctor_value(T, C, I, IV0)), _, fail) -> nb_setval('$cpp_temps', B), IV = IV0 ; nb_setval('$cpp_temps', B), fail ).
cpp_fold_ctor_value(T, C, '$walked'(I), I1) :- !,   % A DIRECT INITIALIZATION'S ARGUMENTS ARE WALKED ONCE (1.6.214): `H h(I(2));' at file scope over a class I with no default constructor walked I(2)'s temporary again, a declaration with no initializer, `no matching constructor for initialization of 'I''; and so did a value that holds one, `Pt far = org + Pt(3, 4);'
    cpp_walked_temps(I, I9), cpp_fold_ctor_value(T, C, I9, I1).
cpp_fold_ctor_value(T, C, ctor([init(Is)]), I1) :- nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), cpp_il_braced(C, Is, _), !, cpp_fold_ctor_value(T, C, init(Is), I1).   % `constexpr V a({1, 2});' over `V(std::initializer_list<int>)' (1.6.294)
cpp_fold_ctor_value(T, C, I, I1) :- \+ ( I = init(_), nb_getval('$cpp_in_lib', no), cpp_dtor(C, _), cpp_holds_table(C) ),
    (   I = init(_), cpp_agg_constant(C, I, I0), \+ ( nb_getval('$cpp_in_lib', no), cpp_runtime_init(I0) ) -> I1 = I0   % an aggregate: its braced list completed by the class's defaults (below); where the run time makes an item, the whole object is made before main (1.6.214): `A g{x};' over `struct A { int a; int b = 4; int s(); };' had 0 in g.b, with no word
    ;   I = init(_), cpp_class_with_members(C) -> cpp_unwalk(I, Iu), catch(cpp_const_obj(T, Iu, AV), _, fail), nb_setval('$cpp_ctor_av', av(AV)), cpp_eval_init_term(AV, I1)   % ... whose members construct (1.6.196, below)
    ;   true,   % an aggregate's braces run none of its constructors (1.6.196): `N g{S(9), 1};' over `struct N { S a; int k; }' asked N's default constructor, which S has none for
        cpp_ctor_args(none, I, C, Args), cpp_list_ctor(I, C), cpp_fold_ctor_args(T, C, I, Args, I1) ).
%% ... an aggregate with a destructor that holds a member or a base with a pointer to its table is made before main (1.6.214): `Q q{};' over `struct Q { B b; int z; };' and a B with a virtual destructor
%% had no pointer, and a virtual call through it stopped with a segmentation fault
cpp_holds_table(C) :- cpp_class_l(C, cls(B, Data, _, _, _)), ( B \== none, D = B ; member(member(MT, N, _), Data), N \== '$base', cpp_elem_class(MT, D) ), ( cpp_dynamic_class(D) -> true ; cpp_holds_table(D) ), !.
cpp_fold_ctor_args(T, C, I, Args, I1) :- cpp_ambig_to(T, cpp_init_ctor(I, C, Args, CName)), cpp_fill_defaults(CName, Args, Args0), cpp_ref_args_of(CName, Args0, Args1),
    catch(cpp_eval_construct(T, CName, Args1, AV), _, fail), nb_setval('$cpp_ctor_av', av(AV)), cpp_eval_init_term(AV, I1), cpp_dmi_use(CName).
%% A CONSTANT ARRAY OF CLASS OBJECTS AND A CONSTANT AGGREGATE WHOSE MEMBERS CONSTRUCT ([dcl.init.aggr]/3 and /5, [expr.const]/5; 1.6.196):
%% `constexpr S ks[2] = {1, S(2)};' and `constexpr T t = {{S(5), 6}, 7};' over a constexpr `S(int)' were made by the run time, or refused,
%% so `ks[1].a' was no constant of a static assertion, a bound or a case. Each element's and each member's value is the evaluator's, by
%% position: a class with constructors constructed of its item, C's data and an array by their own lists, an item left out by the member's
%% default or its default construction. A list of any other shape -- braces elided, a designator -- and a class that a destructor ends keep
%% the run time's road
cpp_const_obj(T, I, V) :- ccl_resolve_type(T, arr(B, ET)), !, I = init(Is), ( cpp_const_items(Is, ET, Vs0) -> true ; B \== none, ccl_const_eval(B, KE), ccl_elide_elems(KE, ET, Is, IsE, []), IsE \== Is, cpp_const_items(IsE, ET, Vs0) ), length(Vs0, N0),   % (... its elements' braces elided, 1.6.294)
    ( B == none -> K = N0 ; ccl_const_eval(B, K) ), K >= N0,
    M is K - N0, length(Rs, M), ( M =:= 0 -> true ; cpp_const_none(ET, D), cpp_eval_all(Rs, D) ), append(Vs0, Rs, Vs), V = arr(Vs).
cpp_const_obj(T, I, V) :- cpp_class_of_type(T, C), ( cpp_dtor(C, _) -> nb_getval('$cpp_in_lib', no) ; true ), !,   % one with a destructor too (1.6.214): `const B b{{3}};' over a member of such a class had the 3 for its data, no constructor run, with no word
    (   I \= init(_), I \= ctor(_), catch(cpp_class_of_type_of(I, C1), _, fail), C1 == C -> cpp_eval_effect(I, [], _, V), V = obj(_)   % a value of the class itself, `S(5)'
    ;   I = init(Is), cpp_class_with_members(C) -> cpp_class_l(C, cls(none, Data0, _, Defs, _)), ccl_initialized_members(Data0, Data), ( cpp_const_members(Data, Is, C, Defs, Ps) -> true ; ccl_elide_members(Data, Is, IsE, []), IsE \== Is, cpp_const_members(Data, IsE, C, Defs, Ps) ), V = obj(Ps)   % ... and a member's (1.6.294): `constexpr std::array<std::pair<char, int>, 2> e{std::pair{'a', 1}, std::pair{'b', 2}};' had no value, `static_assert(e[1].second == 2)' no constant
    ;   cpp_has_ctors(C) -> cpp_ctor_args(none, I, C, As0), cpp_ctor(C, As0, CName), cpp_fill_defaults(CName, As0, As1), cpp_ref_args_of(CName, As1, As), cpp_eval_construct(T, CName, As, V)
    ;   cpp_eval_init(T, I, [], _, V) ).
cpp_const_obj(T, I, V) :- cpp_eval_init(T, I, [], _, V).
cpp_const_items([], _, []).
cpp_const_items([item([], X)|Is], ET, [V|Vs]) :- cpp_const_part(ET, X), cpp_const_obj(ET, X, V), cpp_const_items(Is, ET, Vs).
%% ... an item that is the element's whole initializer: an array's a list
cpp_const_part(T, X) :- ( ccl_resolve_type(T, arr(_, _)) -> X = init(_) ; cpp_class_of_type(T, C), cpp_aggregate_class(C) -> ( X = init(_) -> true ; catch(cpp_class_of_type_of(X, C1), _, fail), C1 == C ) ; true ).
cpp_const_none(T, V) :- ( cpp_class_of_type(T, C), cpp_has_ctors(C), \+ cpp_aggregate_class(C) -> I = ctor([]) ; I = init([]) ), cpp_const_obj(T, I, V).
cpp_const_members([], [], _, _, []).
cpp_const_members([member(MT, N, _)|Ds], Is0, C, Defs, [N-V|Ps]) :- \+ sub_atom(N, 0, 1, _, '$'), \+ cpp_eval_ref_type(MT),
    (   Is0 = [item([], X)|Is] -> cpp_const_part(MT, X), cpp_const_obj(MT, X, V)
    ;   Is0 == [], Is = [], ( memberchk(N-D, Defs) -> once(cpp_in_class(C, cpp_agg_default(C, D, D1))), cpp_const_obj(MT, D1, V) ; cpp_const_none(MT, V) ) ),
    cpp_const_members(Ds, Is, C, Defs, Ps).
%% ... an array's value of its raw list, the braces elided, each element walked and made where its place is (cpp_global_elems/5)
cpp_const_array(T, init(Items0), V) :- ccl_global('$cpp_temps', Ts, none), nb_setval('$cpp_temps', none),   % (an item `D(1)' its own temporary, 1.6.214)
    (   catch(( cpp_items_placed(Items0, Items), cpp_global_elems(T, id('$const'), Items, [], Es), cpp_inner_elem(T, ET), cpp_const_elems(Es, ET, Vs), cpp_const_nest(T, Vs, [], V0) ), _, fail) -> nb_setval('$cpp_temps', Ts), V = V0
    ;   nb_setval('$cpp_temps', Ts), fail ).
cpp_const_object(T, I, V) :- ccl_global('$cpp_temps', Ts, none), nb_setval('$cpp_temps', none), ( catch(( cpp_const_walk(I, I1), cpp_const_obj(T, I1, V0) ), _, fail) -> nb_setval('$cpp_temps', Ts), V = V0 ; nb_setval('$cpp_temps', Ts), fail ).
cpp_inner_elem(T, ET) :- ( ccl_resolve_type(T, arr(_, T1)) -> cpp_inner_elem(T1, ET) ; ET = T ).
cpp_const_elems([], _, []).
cpp_const_elems([_-X|Es], ET, [V|Vs]) :- ( X = some(X0) -> cpp_const_walk(X0, X1), cpp_const_obj(ET, X1, V) ; cpp_const_none(ET, V) ), cpp_const_elems(Es, ET, Vs).
cpp_const_walk(init(Is0), init(Is)) :- !, findall(item(D, X), ( member(item(D, X0), Is0), cpp_const_walk(X0, X) ), Is).
cpp_const_walk(X0, X) :- cpp_expr(none, X0, X).
cpp_const_nest(T, Vs0, Vs, V) :- ( ccl_resolve_type(T, arr(B, ET)) -> ccl_const_eval(B, K), cpp_const_nests(K, ET, Vs0, Vs, L), V = arr(L) ; Vs0 = [V|Vs] ).
cpp_const_nests(0, _, Vs, Vs, []) :- !.
cpp_const_nests(K, ET, Vs0, Vs, [V|L]) :- cpp_const_nest(ET, Vs0, Vs1, V), K1 is K - 1, cpp_const_nests(K1, ET, Vs1, Vs, L).
%% an aggregate class of C's data and of members that construct, at any depth: C's own aggregates keep their lists' road
cpp_class_with_members(C) :- cpp_aggregate_class(C), cpp_class_l(C, cls(none, Data, _, Defs, _)), ( Defs = [_|_] -> true ; member(member(MT, _, _), Data), cpp_const_made(MT) ), !.
cpp_const_made(T) :- ccl_resolve_type(T, R), ( R = arr(_, ET) -> cpp_const_made(ET) ; cpp_class_of_type(T, C), ( cpp_has_ctors(C) -> true ; cpp_class_with_members(C) ) ).
%% ... AN AGGREGATE'S TEMPORARY that holds an array of a class that constructs, or an aggregate that does (1.6.294): `f(A{1, 2})' over `struct A { C e[2]; };' and a C(int), and over std::array<C, 2>, was `no viable conversion from 'int' to 'C''
cpp_temp_elems(C, Data) :- \+ '$cpp_union'(C), member(member(MT, N, _), Data), N \== '$vptr', N \== anon, catch(ccl_resolve_type(MT, R), _, fail), ( R = arr(_, _) -> true ; \+ cpp_has_ctors_of(MT) ), catch(cpp_const_made(MT), _, fail), !.
cpp_has_ctors_of(T) :- cpp_class_of_type(T, C), cpp_has_ctors(C).
%% A GLOBAL WHOSE CONSTRUCTOR THE EVALUATOR CANNOT RUN IS INITIALIZED DYNAMICALLY ([basic.start.dynamic]; 0.112; refused
%% as `dynamic_initialization_of_global' since 0.99): constant initialization where the evaluator constructs it, else
%% the global is zero bytes and the unit's one initialization function, `$cpp_ginit' -- run before main through
%% `llvm.global_ctors' -- constructs it where it stands (a placement new over its address, the RAW initializer walked
%% as any statement is) and registers its destructor with `atexit' (a wrapper `$cpp_gdtor.N'), in declaration order,
%% so the globals die in the reverse order. `std::string g = "x";' at file scope.
cpp_global_ctor_init(Sto, Raw, N, T, C, I, I1) :- cpp_global_ctor_init(none, Sto, Raw, N, T, C, I, I1).
cpp_global_ctor_init(Cx, Sto, var(V, T0, ctor([A])), N, T, C, _, I1) :- cpp_list_copy_args(C, [A], As), !, cpp_global_ctor_init(Cx, Sto, var(V, T0, ctor(As)), N, T, C, ctor(As), I1).   % a list that the class's own move takes (1.6.250)
cpp_global_ctor_init(Cx, Sto, var(_, T0, I00), N, T, C, I, I1) :-   % Cx: the class whose static data member N is, else none
    ( I00 \= ctor(_), I00 \= init(_), I00 \== none, \+ cpp_prvalue_init(T0, I00, _), \+ cpp_prvalue_of_class(C, I00, _) -> ( nb_current('$cpp_line', GL) -> true ; GL = 0 ), cpp_copy_init_users(initializing, T, I, GL), cpp_global_class_none(GL, T, C, I) ; true ),   % a global's copy-initialization too (1.6.113)
    ( cpp_prvalue_init(T0, I00, IP) -> IF = IP, ID = IP ; cpp_prvalue_of_class(C, I00, IP) -> IF = IP, ID = IP ; IF = '$walked'(I), ID = I00 ),
    (   \+ ( cpp_lib_class(C), cpp_il_object(C, ID) ), cpp_ce_object(C, cpp_fold_ctor_value(T, C, IF, I0)) -> I1 = I0, ( Sto \== extern, cpp_dtor(C, DName) -> cpp_gdtor_reg(N, DName, Reg), cpp_ginit_put(Sto, N, T0, [Reg]) ; true )   % ... AND DESTROYED AT EXIT (0.192), below
    ;   Sto \== extern -> cpp_dynamic_init(Cx, Sto, N, T0, C, ID), I1 = none
    ;   cpp_refuse(0, dynamic_initialization_of_global(N, C)) ).
%% ... A BRACED LIST THAT AN INITIALIZER-LIST CONSTRUCTOR TAKES IS THAT CONSTRUCTOR'S ([over.match.list]/1.1; 1.6.214), run by the evaluator for a class of the program's (1.6.294): `constexpr V a = {1, 2}; static_assert(a.n == 3);' was no constant: `L g = {5};' and `const L &r = {5};' at file scope over `L(int)' and
%% `L(std::initializer_list<int>)' were made by the first, folded, with no word, where a local's was right
cpp_il_object(C, init(Items)) :- nb_getval('$cpp_in_lib', no), is_list(Items), \+ ( member(item(D, _), Items), D \== [], D \== none ), cpp_il_braced(C, Items, _), !.
cpp_il_arg(C, init(Items), compound_lit(ILT, init('$il'(ET, Items)))) :- cpp_il_object(C, init(Items)), cpp_il_braced(C, Items, ET), cpp_instantiate_type(initializer_list, [ET], ILT), !.
%% ... the evaluator's own form of it, with no mark
cpp_unwalk(X, X) :- \+ compound(X), !.
cpp_unwalk('$cpp_walked'(X), Y) :- !, cpp_unwalk(X, Y).
cpp_unwalk(X, Y) :- X =.. [F|As], findall(B, ( member(A, As), once(cpp_unwalk(A, B)) ), Bs), Y =.. [F|Bs].
%% A GLOBAL'S INITIALIZER IS WALKED BEFORE ITS CONSTRUCTOR IS CHOSEN (1.6.214): the temporaries that the walk made are declared in it, and a second walk of it declared each again with no
%% initializer: `constexpr M a = M(3) ^ 4;' and `M d = M(3).tw();' over `constexpr M(int)' were `no matching constructor for initialization of 'M'', valid programs
cpp_walked_temps(X, X) :- \+ compound(X), !.
cpp_walked_temps(X, '$cpp_walked'(X)) :- X = stmt_expr(block([D|_])), ( D = declaration(0, _, _, _) ; D = '$splice'(_) ), !.
cpp_walked_temps(X, X) :- ( X = lambda(_, _, _) ; X = stmt_expr(_) ), !.
cpp_walked_temps(X, Y) :- X =.. [F|As], findall(B, ( member(A, As), once(cpp_walked_temps(A, B)) ), Bs), Y0 =.. [F|Bs], ( Y0 == X -> Y = X ; Y = Y0 ).
%% A CALL'S VALUE OF THE GLOBAL'S OWN CLASS IS THE GLOBAL (1.6.196; [dcl.init.general]/16.6.1, [class.copy.elision]/1): `S g = mk(5);' over
%% `S mk(int)' and a class with a destructor made a temporary, copied it into g and destroyed both, `c5 d5 d5' for clang++'s `c5 d5',
%% with no word; the call builds its value in the global (cpp_new_at/5's clause of a prvalue, `born/2'), and in a member or an element
cpp_made_by(Cx, I0, C) :- catch(cpp_unevaluated(cpp_expr(Cx, I0, E)), error(not_lowered(_), _), fail), cpp_born_value(E, C), !.   % ... an aggregate's own temporary too, `Q q = Q{9};' (cpp_temp_ends/1)
%% BRACES AROUND ONE VALUE OF THE AGGREGATE ITSELF ([dcl.init.list]/3.2, CWG 1467; 1.6.196): `B q{p};', `B q = {p};' and `P q{mk()};' over `struct B
%% { int x; int y = 4; };' and a plain struct are the value's copy, or the value; it was the first member's item, `assigning to 'int' from
%% incompatible type 'B''. The declaration goes on as `B q = p;', an object's, a global's and a static's alike
cpp_own_brace_vars(Ctx, Vs0, Vs) :- cpp_own_brace_vars_(Vs0, Ctx, no, F, Vs), F == yes.
cpp_own_brace_vars_([], _, F, F, []).
cpp_own_brace_vars_([var(N, T0, init([item(D, E)]))|Vs], Ctx, _, F, [var(N, T0, E)|Ws]) :- ( D == [] ; D == none ), nonvar(E), E \= init(_), E \= int(_), E \= str(_), cpp_own_brace(Ctx, T0, E), !, cpp_own_brace_vars_(Vs, Ctx, yes, F, Ws).
cpp_own_brace_vars_([var(N, T0, I)|Vs], Ctx, _, F, [var(N, T0, E)|Ws]) :- cpp_conv_one(T0, I, E), !, cpp_own_brace_vars_(Vs, Ctx, yes, F, Ws).
cpp_own_brace_vars_([V|Vs], Ctx, F0, F, [V|Ws]) :- cpp_own_brace_vars_(Vs, Ctx, F0, F, Ws).
cpp_class_casts(Vs0, Vs) :- nb_getval('$cpp_in_lib', no), cpp_class_casts_(Vs0, Vs), Vs \== Vs0, !.
cpp_class_casts_([], []).
cpp_class_casts_([V0|Vs0], [V|Vs]) :- ( V0 = var(N, T0, I), cpp_class_casted(T0, I, C, A) -> V = var(N, T0, call(id(C), [A])) ; V = V0 ), cpp_class_casts_(Vs0, Vs).
cpp_class_casted(T0, I, C, A) :- nonvar(I), ( I = cast(T1, A) ; I = ccast(static, T1, A) ), !, catch(( cpp_type(T0, T), cpp_type(T1, T2) ), _, fail), cpp_class_of_type(T, C), cpp_class_of_type(T2, C1), C1 == C, cpp_conv_to_class(A, C).
%% ... AND A BRACED TEMPORARY OF ANOTHER CLASS THAT CONVERTS TO IT (1.6.294): `P g = Q{3};' over `struct Q { int k; operator P() const; }' took Q's item for P's first member, A WRONG VALUE WITH NO WORD
cpp_class_casted(T0, I, C, I) :- nonvar(I), ( I = braced_temp(_) ; I = compound_lit(_, _) ), catch(cpp_type(T0, T), _, fail), cpp_rec_tag(T, C), cpp_conv_to_class(implicit, I, C).
%% ... AND ONE VALUE WHOSE CLASS CONVERTS TO THE CLASS IS THE ARGUMENT OF ITS IMPLICIT COPY OR MOVE ([over.match.copy]/1, [dcl.init.general]/16.6.1; 1.6.294), `S x(C{});' over any class with no constructor of its
%% own, `S u{C()};' over one that is no aggregate for a constructor that it declares: it was the item of the first member, `assigning to 'int' from incompatible type 'C''
cpp_conv_one(T0, I, cast(T, A)) :- nb_getval('$cpp_in_lib', no), ( I = ctor([A]) -> B = no ; I = init([item(D, A)]), ( D == [] ; D == none ), B = yes ), nonvar(A), A \= init(_), A \= int(_), A \= str(_), catch(cpp_type(T0, T), _, fail), cpp_class_of_type(T, C), cpp_aggregate_class(C),
    ( B == no -> true ; catch(ccl_resolve_type(T, R), _, fail), cpp_agg_barred(C, R) ), cpp_conv_to_class(A, C), !.
cpp_own_brace(Ctx, T0, E) :- nb_getval('$cpp_in_lib', no), catch(cpp_type(T0, T), _, fail),
    (   cpp_class_of_type(T, C) -> cpp_aggregate_class(C), cpp_quiet_type(Ctx, E, _, T1), ccl_unref(T1, T2), cpp_class_of_type(T2, D), ( D == C -> true ; cpp_derives(D, C) )
    ;   cpp_plain_aggregate(T), ccl_record_tag(T, A), cpp_quiet_type(Ctx, E, _, T1), ccl_unref(T1, T2), ccl_record_tag(T2, B), A == B ), !.
%% ... a raw value of the class C itself, a prvalue or not
cpp_arg_class_is(Ctx, X, C, K) :- cpp_quiet_type(Ctx, X, _, T), ccl_unref(T, T1), cpp_class_of_type(T1, C1), C1 == C, ( cpp_prvalue_same(Ctx, X, C) -> K = prvalue ; K = place ).
cpp_prvalue_same(Cx, I0, C) :- catch(cpp_unevaluated(cpp_expr(Cx, I0, E)), error(not_lowered(_), _), fail), cpp_class_of_type_of(E, C1), C1 == C, \+ cpp_lvalue(E), \+ cpp_xvalue_object(E), !.   % a prvalue of the class C itself, a temporary's among them
%% ... a walked expression that is a prvalue of the class C which a call makes, or a conditional whose arms are prvalues of it, a call's
%% among them ([class.copy.elision], [dcl.init.general]/16.6.1): the member, the element or the new object that it initializes is it, and no
%% copy or move constructor runs. `W w = {mk(1), 5};', `: s(mk(x))', `S s = mk(30);' of a member and `new S(mk(6))' over a class with a
%% copy constructor of its own copied it and destroyed the call's, with no word
cpp_born_value(E, C) :- nonvar(E), ( cpp_called_value(E), \+ E = call(id('__cxa_throw'), _) -> true ; E = stmt_expr(_), cpp_dtor_prvalue(E, _, _) -> true ; E = cond(_, A, B), cpp_born_arm(A, C), cpp_born_arm(B, C) ; E = comma(_, B), nb_getval('$cpp_in_lib', no), cpp_born_arm(B, C) ),   % (a comma's own right value, 1.6.219)
    cpp_class_of_type_of(E, C1), C1 == C, \+ cpp_lvalue(E), \+ cpp_xvalue_object(E), catch(ccl_type_of(E, T), _, fail), T \== unknown, \+ T = ref(_, _), \+ T = rref(_, _), !.
%% ... or one that a statement expression makes, `R(5)'
cpp_own_prvalue(E, C) :- nonvar(E), ( cpp_born_value(E, C) -> true ; E = stmt_expr(B), \+ ( B = block(Is0), append(_, [expr(_, call(_, _))], Is0), ( cpp_lvalue(E) ; cpp_xvalue_call(E) ) ), ( cpp_class_of_type_of(E, C1), C1 == C -> true ; B = block(Is), last(Is, expr(_, id(T))), atom(T), sub_atom(T, 0, _, _, '$tmp'), cpp_class_of_type_of(id(T), C) ) ).
%% ... E taken out of the statement's temporaries, as the elision takes it: its temporary, `$tmp = f()', is the object's place (E1)
cpp_born_elided(E, C, E1) :- ccl_global('$cpp_temps', Ts, none), ( cpp_temp_elide(E, E1), cpp_born_value(E1, C) -> true ; nb_setval('$cpp_temps', Ts), fail ).
cpp_born_arm(E, C) :- ( cpp_born_value(E, C) -> true ; E = stmt_expr(block(Is)), cpp_class_of_type_of(E, C1), C1 == C, ( Is = [declaration(0, none, _, [var(N, _, none)])|Is1], last(Is1, expr(_, id(N1))), N1 == N -> true ; cpp_elidable_arm(E) ) ).   % ... one that the elision has made already (1.6.214): `S e = {c ? Q{4} : mk(5), 6};' destroyed both
cpp_dynamic_init(Cx, Sto, N, T0, C, init(Items)) :- cpp_own_item(Items, C), !, Items = [item(_, A)], cpp_dynamic_init(Cx, Sto, N, T0, C, ctor([A])).   % `N g{N{S{3}}};': the one item of the class itself is the object (1.6.196; [dcl.init.list]/3.2)
cpp_dynamic_init(Cx, Sto, N, T0, C, I0) :-
    ( I0 == none -> As = [] ; cpp_il_arg(C, I0, A1) -> As = [A1] ; I0 = init(Items0), cpp_il_ctor_for(C, Items0, _) -> As = [I0] ; cpp_init_args(I0, As) ),   % a braced list for a class with an initializer_list constructor is ONE argument, the list (`std::vector<int> v = {1, 2, 3}')
    ( T0 = base(_, TS0), memberchk(auto, TS0) -> TN = base([], [typedef(C)]) ; TN = T0 ),   % `auto w = B(7);' constructs its class (1.6.113): it was `not lowered yet: auto'
    ( nb_getval('$cpp_in_lib', no), As = [_], I0 \= init(_), I0 \= ctor(_) -> TW = '$copied'(TN) ; TW = TN ), cpp_decl_line(GL),
    ( I0 = init(ItemsD), ( cpp_designated(ItemsD) -> true ; nb_getval('$cpp_in_lib', no), ItemsD \== [] ), cpp_aggregate_class(C) -> S0 = expr(GL, '$agg_at'(id(N), C, ItemsD)) ; S0 = expr(GL, new_at([addr(id(N))], new(TW, As))) ),   % a designated list by its members (1.6.196), whose designators were dropped; a copy-initialization by the value's own conversion function too (1.6.115; since 1.6.196 by cpp_new_at/5)
    ( Cx == none -> S1 = S0 ; S1 = '$in_class'(Cx, S0) ),   % a static member's in its class's words and access (0.186)
    ( cpp_dtor(C, DName) -> cpp_gdtor_reg(N, DName, Reg), Ss = [S1, Reg] ; Ss = [S1] ),
    cpp_ginit_put(Sto, N, T0, Ss), cpp_trace(dynamic_init(N, C)).
%% ... a value of another class that no constructor takes and no conversion function makes the class, in a local's words (1.6.214): `Plain p = Tag{};' over `Plain(int *)' and
%% `Tag::operator int()' at file scope was `no conversion from 'Tag' to 'int *'', the constructor's parameter's
cpp_global_class_none(L, T, C, A) :- nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), cpp_class_of_type_of(A, D), D \== C, \+ cpp_derives(D, C), \+ '$cpp_mt'(C, ctor, _, _), \+ '$cpp_mt'(D, operator(conv(_)), _, _), \+ catch(cpp_conv_result(D, base([], [typedef(C)]), _), _, fail),
    \+ catch(cpp_implicit_ctor(C, [A], _), _, fail), !, cpp_no_init_ctor(L, A, T, C, [A], _).
cpp_global_class_none(_, _, _, _).
%% A GLOBAL OF GCC'S `init_priority(P)' (1.6.103; GCC's manual, C++ attributes; clang's CodeGenModule): its statements stand in an
%% initialization function of their priority, `$cpp_ginit.P', an entry of `llvm.global_ctors' at P of its own, which runs before
%% the unit's `$cpp_ginit' (65535) and the lower priority first, as clang orders them (cpp_ginit_items/2, ir_item/1). The
%% attribute was dropped, and the globals were constructed in the order of their definitions
cpp_ginit_put(Sto, N, T0, Ss0) :- nb_current('$cpp_ginit_class', C), atom(C), C \== none, !, nb_setval('$cpp_ginit_class', none), findall('$in_class'(C, S), member(S, Ss0), Ss), cpp_ginit_put(Sto, N, T0, Ss).
cpp_ginit_put(_, N, T0, Ss) :- cpp_thread_typed(T0), !, cpp_tinit_add(N, Ss).   % a thread's object (1.6.196, below)
cpp_ginit_put(Sto, N, T0, Ss) :- \+ cpp_once_storage(Sto), catch(ccl_gattr_of(T0, init_priority(P)), _, fail), integer(P), !,
    ( nb_current('$cpp_ginit_prio', Ps0) -> true ; Ps0 = [] ), append(Ps0, [P-Ss], Ps1), nb_setval('$cpp_ginit_prio', Ps1), cpp_trace(init_priority(N, P)).
cpp_ginit_put(Sto, N, _, Ss) :- cpp_ginit_add(Sto, N, Ss).
%% AN OBJECT CONSTRUCTED AT COMPILE TIME IS DESTROYED AT EXIT TOO ([basic.start.term]/1, /3: one initialized statically is destroyed as
%% if it had been initialized dynamically, in its declaration's place; 0.192): its destructor is registered with `atexit' where the
%% unit's initialization function reaches the declaration, as a dynamically initialized one's is, a wrapper `$cpp_gdtor.N' that
%% destroys it. It registered nothing, and `~K' of a namespace-scope `K k(2);' over a constexpr constructor never ran.
cpp_gdtor_reg(N, DName, Reg) :- cpp_gdtor_reg_stmts(N, [expr(0, call(id(DName), [addr(id(N))]))], Reg).
cpp_gdtor_reg_stmts(N, _, expr(0, cast(base([], [void]), int(0)))) :- cpp_no_destroy(N, none), !.   % an object that is not destroyed (1.6.196)
cpp_gdtor_reg_stmts(N, Ss, expr(0, call(id(atexit), [id(W)]))) :-   % the wrapper's statements: one destructor's call, or an array's elements in reverse (1.6.172, cpp_global_plain_dtors/3)
    atom_concat('$cpp_gdtor.', N, W), Void = base([], [void]), ccl_declare(W, fn(Void, [], false)),
    cpp_math_declared(atexit, base([], [int]), [param(ptr([], fn(Void, [], false)), f)]),
    nb_getval('$cpp_ginit_fns', Fs0), append(Fs0, [function(0, static, Void, W, [], false, block(Ss))], Fs1), nb_setval('$cpp_ginit_fns', Fs1).
%% ... the line of the program's declaration that is walked, for the words of its initializer (1.6.196); 0 in a library's
cpp_decl_line(L) :- ( nb_getval('$cpp_in_lib', no), nb_current('$cpp_line', L0), integer(L0) -> L = L0 ; L = 0 ).
%% AN OBJECT OF STATIC OR THREAD STORAGE THAT IS NOT DESTROYED (1.6.196; clang's no_destroy and always_destroy, and
%% -fno-c++-static-destructors, under which each object that has not always_destroy is one): `[[clang::no_destroy]] S a;' registers
%% no destructor. The attribute was dropped, and ~S ran after main
cpp_no_destroy(N, T0) :- ( nonvar(T0), T0 \== none, catch(ccl_gattr_of(T0, destroy(K)), _, fail) -> true ; atom(N), catch(ccl_declared(N, T), _, fail), nonvar(T), catch(ccl_gattr_of(T, destroy(K)), _, fail) -> true ; K = default ),
    ( K == no -> true ; K == default, nb_current('$ccl_no_static_dtors', yes) ).
cpp_ginit_add(Ss) :- nb_getval('$cpp_ginit', G0), append(G0, Ss, G1), nb_setval('$cpp_ginit', G1).
%% ... AND AN OBJECT OF A CLASS WITH A DESTRUCTOR THAT NO CONSTRUCTOR MAKES (1.6.172; [basic.start.term]/1): `struct Dt { int v; ~Dt(); };
%% Dt g = {3};', `Dt gz;' and `Hd h = {{5}, 1};' over a member of such a class are made by their braces or by nothing, so the
%% constructor's road (cpp_global_object/5) took none of them and no destructor was registered -- `~Dt' never ran, where clang++'s
%% program destroys each after main. The registration stands where the unit's initialization function reaches the declaration
cpp_global_plain_dtors(Sto, _, _) :- ( Sto == extern ; Sto == typedef ; nb_current('$cpp_in_lib', yes) ), !.
cpp_global_plain_dtors(Sto, Raw, Vs) :- forall(( nth1(K, Vs, var(N, T, I)), atom(N), catch(cpp_class_of_type(T, C), _, fail), cpp_dtor(C, DName), \+ cpp_global_object(Sto, N, T, I, _) ),
    ( nth1(K, Raw, var(_, T0, _)), cpp_gdtor_reg(N, DName, Reg), cpp_ginit_put(Sto, N, T0, [Reg]) )),
    forall(( nth1(K, Vs, var(N, T, _)), atom(N), catch(ccl_resolve_type(T, arr(_, ET)), _, fail), catch(cpp_elem_class(ET, EC), _, fail), cpp_dtor(EC, _), \+ cpp_has_ctors(EC) ),   % ... and an array of them, its elements in reverse
    ( nth1(K, Raw, var(_, T0, _)), cpp_member_dtor(T, id(N), 0, Ds), cpp_gdtor_reg_stmts(N, Ds, Reg), cpp_ginit_put(Sto, N, T0, [Reg]) )).
%% ... and a static data member that is an array of objects of a class with constructors, defined out of its class (1.6.172): `K
%% W::sk[2] = {20, 21};' registered no destruction; a file's or a namespace's such array registers its own (cpp_global_decl/5)
cpp_static_array_dtor(Sto, N, T0, T) :- Sto \== extern, atom(N), nb_getval('$cpp_in_lib', no), catch(ccl_resolve_type(T, arr(_, ET)), _, fail), catch(cpp_elem_class(ET, EC), _, fail),
    cpp_dtor(EC, _), cpp_has_ctors(EC), !, cpp_member_dtor(T, id(N), 0, Ds), cpp_gdtor_reg_stmts(N, Ds, Reg), cpp_ginit_put(Sto, N, T0, [Reg]).
cpp_static_array_dtor(_, _, _, _).
%% A VARIABLE THAT EVERY UNIT MAY DEFINE -- an inline one, a static data member initialized in its class -- IS INITIALIZED AND
%% REGISTERED ONCE (0.192): its statements stand under a guard of its own, `$gv.N', linkonce as the variable is, which the first
%% unit's initialization function tests and sets, and they run before the unit's ordered initializations, as clang runs them (the
%% partially-ordered and unordered initialization of [basic.start.dynamic]/1, each in a `llvm.global_ctors' entry of its own ahead
%% of the unit's). Two units that include one header's `inline Cnt gc(5);' each constructed the one object and registered it.
%% The guard is the Itanium ABI's (1.6.196; 5.1.6 <special-name> ::= GV <object name>, 3.3.3: eight bytes, the first the mark): `_ZGV2iv' and
%% `_ZGVN1S2siE' (cpp_member_itas/0), which clang++'s unit of the same header tests and sets too; under this compiler's name
%% each compiler's first unit made the object, `inline C c(5);' constructed twice and destroyed twice in a program of the two
cpp_ginit_add(Sto, N, Ss) :- cpp_once_storage(Sto), !, atom_concat('$gv.', N, G), GT = base([], [long]), nb_getval('$cpp_ginit_fns', Fs0),
    (   memberchk(declaration(_, linkonce, _, [var(G, _, _)]), Fs0) -> true
    ;   ccl_gdeclare([G-GT]), ccl_tables_changed, assertz('$cpp_gvguard'(N, G)), append(Fs0, [declaration(0, linkonce, GT, [var(G, GT, none)])], Fs1), nb_setval('$cpp_ginit_fns', Fs1) ),
    nb_getval('$cpp_ginit_pre', P0), append(P0, [if(0, not(id(G)), block([expr(0, assign('=', id(G), int(1)))|Ss]), none)], P1), nb_setval('$cpp_ginit_pre', P1).
cpp_ginit_add(_, _, Ss) :- cpp_ginit_add(Ss).
cpp_once_storage(inline).
cpp_once_storage(linkonce).
%% ... and such a variable is DEFINED linkonce in every unit that has it ([basic.def.odr]/14), where `inline' was a strong `global' and
%% two units did not link, two definitions; a function's declaration keeps its word
cpp_inline_storage(inline, Vs, linkonce) :- \+ member(var(_, fn(_, _, _), _), Vs), !.
cpp_inline_storage(none, Vs, static) :- Vs \== [], forall(member(var(N, T, _), Vs), ( atom(N), \+ '$cpp_extern_var'(N), cpp_internal_const(T) )), !.
cpp_inline_storage(Sto, _, Sto).
%% ... AND A CONST ONE IS ITS UNIT'S OWN ([basic.link]/3.2: a variable of non-volatile const-qualified type that is not declared
%% `extern' or `inline', here or before, has internal linkage; 0.192): `const int k = 5;' in two units, and a header's
%% `constexpr int N = 8;' that two units include, were two strong definitions of one symbol, a link error. A name the
%% program declares `extern' anywhere keeps its external linkage (`'$cpp_extern_var'', cpp_note_extern_vars/1).
cpp_internal_const(T0) :- catch(ccl_resolve_type(T0, T), _, fail), cpp_internal_const_(T).
cpp_internal_const_(base(Q, _)) :- memberchk(const, Q), \+ memberchk(volatile, Q).
cpp_internal_const_(ptr(Q, _)) :- memberchk(const, Q), \+ memberchk(volatile, Q).
cpp_internal_const_(memptr(_, Q, _)) :- memberchk(const, Q), \+ memberchk(volatile, Q).   % (1.6.285)
cpp_internal_const_(arr(_, E)) :- cpp_internal_const_(E).
%% A PRVALUE OF THE CLASS WRITTEN AS ITS CONSTRUCTOR'S CALL IS THE OBJECT ([dcl.init.general]/16.6.1, C++17's elision):
%% `Tag(3)' and `Tag{3}' (a list, the initializer_list constructor first) give the RAW initializer of the global, folded
%% and constructed from its own arguments (0.186). The fold took the WALKED initializer and walked it again, and the
%% temporary's declaration that the first walk made was default-constructed: `const O g = O(3);' and `P g = P{3};' at
%% namespace scope, and `const O O::low = O(3);', were `no_constructor('O', 0)' where the class has no default
%% constructor, and a copy of a temporary where it has one. `globalprvalue.cpp'.
cpp_prvalue_init(base(_, [typedef(X)]), call(id(X), As), ctor(As)).
cpp_prvalue_init(base(_, [typedef(X)]), ccast(functional, base(_, [typedef(X)]), A), ctor(As)) :- ( A == none -> As = [] ; As = [A] ).
cpp_prvalue_init(base(_, [typedef(X)]), braced_temp(call(id(X), [])), ctor([])) :- !.   % `P g = P{};' as the reader wrote it before its version 224 (1.6.62)
cpp_prvalue_init(base(_, [typedef(X)]), braced_temp(call(id(X), Vs)), init(Items)) :- findall(item([], V), member(V, Vs), Items).
%% ... AND A CAST TO THE GLOBAL'S OWN CLASS THROUGH A CLASS TEMPLATE'S NAME, ITS TEMPLATE-ID OR ITS BRACES (1.6.113;
%% [dcl.type.class.deduct], [dcl.init]/17.6.1): `B w = B(5);', `B w = B<long>(6);', `auto w = B(7);' and `B w = B{9};' at namespace
%% scope, the cast's class the global's own, are constructed from the cast's arguments, as a local is. The cast was walked into a
%% temporary that the global copied, `no matching constructor for initialization of 'B<int>'' with no line
cpp_prvalue_of_class(C, call(F, As), ctor(As)) :- cpp_prvalue_cast_class(F, ctor(As), As, C1), C1 == C, !.
cpp_prvalue_of_class(C, braced_temp(call(F, Vs)), init(Items)) :- Vs \== [], findall(item([], V), member(V, Vs), Items), cpp_prvalue_cast_class(F, init(Items), Vs, C1), C1 == C, !.
cpp_prvalue_cast_class(id(X), I, As, C) :- atom(X), \+ cpp_class_l(X, _), catch(( cpp_ctad_init(X, I, As, Args), cpp_class_of_type(base([], [typedef(tmpl(X, Args))]), C) ), _, fail).
cpp_prvalue_cast_class(tmpl(X, Args), _, _, C) :- atom(X), catch(cpp_class_of_type(base([], [typedef(tmpl(X, Args))]), C), _, fail).
%% A FILE-SCOPE SCALAR WHOSE INITIALIZER NEEDS THE RUN TIME IS INITIALIZED DYNAMICALLY TOO ([basic.start.dynamic]; 0.117):
%% `int g = f() * 2;', `static int n = h + 4;', `int A::v = A::compute() * 2;' were refused by the lowering as
%% `global_init(...)', for the constant initialization of a global is all it spells. The global stays its zero, and the
%% RAW initializer is assigned in the unit's one initialization function (`$cpp_ginit', above), in declaration order, in
%% the class's words for a static member (`$in_class'). An initializer is run-time when it holds a call that did not fold, a
%% read of a variable, a dereference, a member, an index, an assignment, a `new' or the address of anything but a name
%% (cpp_runtime_init): all else stays what it was, a constant the lowering spells or refuses. Never for a `thread_local'
%% (it needs one initialization per thread), an `extern' declaration, a class, an array, a reference.
%% A REFERENCE OF STATIC STORAGE THAT THE RUN TIME MAKES (1.6.196; [basic.start.dynamic]/1, [stmt.dcl]/3, [class.temporary]/6):
%% `double &g = h('x');', `const S &r = mk(5);', `int &&rr = h();', `static int &w = hr();' in a function and `int &M::m = hr();' were
%% `not lowered yet: global_init(call(...))', and `static int &r = k;' over a local k named an object that the unit has not.
%% cpp_static_ref(+Ctx, +T0, +I0, -T, -How) says how one of type T0 (deduced where it is an auto's, T) is made of the initializer as
%% written: `place', the address of an object that the run time finds, which the unit's initialization function -- a local's
%% guard -- binds; temp(XT), a temporary, of static storage as the reference is, an object of its own that every rule of a
%% global object makes and destroys (`$rt.N'), to which the reference is bound for good. Each other initializer keeps its
%% road, a constant address or a constant temporary, and the clause fails
cpp_static_ref(Ctx, T0, I0, T, same(X)) :- nb_getval('$cpp_in_lib', no), nonvar(T0), ( T0 = ref(_, _) ; T0 = rref(_, _) ), nonvar(I0), ( I0 = ccast(static, CT, X) ; I0 = cast(CT, X) ), nonvar(CT), ( CT = ref(_, _) ; CT = rref(_, _) ),   % ... a call's value cast to a reference is
    catch(( cpp_quiet_type(Ctx, X, X1, XT), ( cpp_has_auto(T0) -> cpp_quiet_type(Ctx, I0, I1, _), cpp_auto_init_of(T0, I1, IA), cpp_auto_deduce(T0, IA, T1), cpp_fwd_auto(T0, I1, T1, T) ; cpp_type(T0, T) ) ), _, fail), \+ cpp_lvalue(X1), \+ cpp_xvalue_object(X1), cpp_class_of_type(XT, D), cpp_dtor(D, _), !.   % the value (1.6.245): `const S &r = static_cast<const S &>(mk(5));' at file scope ended at once
cpp_static_ref(Ctx, T0, I0, T, How) :- nonvar(T0), ( T0 = ref(_, _) ; T0 = rref(_, _) ), nonvar(I0), I0 \== none,
    ( I0 = ctor([X0]) -> true ; I0 = init([item([], X0)]), X0 \= init(_), \+ cpp_list_ref_target(T0) -> true ; I0 = '$cpp_walked'(X0) -> true ; X0 = I0 ), X0 \= init(_),
    ( I0 = '$cpp_walked'(_) -> I1 = X0 ; catch(cpp_unevaluated(cpp_expr(Ctx, X0, I1)), error(not_lowered(_), _), fail) ),
    ( cpp_has_auto(T0) -> cpp_auto_init_of(T0, I1, IA), IA \== unknown, cpp_auto_deduce(T0, IA, T1), cpp_fwd_auto(T0, I1, T1, T) ; catch(cpp_type(T0, T), _, fail) ),
    \+ cpp_enumerator_name(I1), ccl_type_of(I1, IT0), IT0 \== unknown, ccl_unref(IT0, IT1), ccl_resolve_type(IT1, IT), ccl_unref(T, TT0), ccl_resolve_type(TT0, TT),
    (   ( cpp_bitfield_width(I1, _) ; ir_string_literal(I1), TT = ptr(_, _) ) -> ccl_strip_quals(TT0, XT), How = temp(XT)   % a bit-field's value, a temporary's ([dcl.init.ref]/5.4)
    ;   cpp_prvalue_member(I1), \+ cpp_record_type(TT) -> ccl_strip_quals(TT0, XT), How = temp(XT)   % a member of a call's value: its value kept, `const int &m = mp().y;'
    ;   ( cpp_lvalue(I1) ; IT0 = rref(_, _) ; IT0 = ref(_, _) ; cpp_xvalue_object(I1) ), cpp_static_ref_binds(TT, IT) -> ( cpp_static_ref_moves(I1) -> How = place ; cpp_static_ref_named(I1, I2), I2 \== I1 -> How = static(I2) )
    ;   cpp_class_of_type(IT, C), cpp_static_ref_binds(TT, IT) -> How = temp(base([], [typedef(C)]))
    ;   ( cpp_record_type(TT) ; IT = arr(_, _) ; cpp_lvalue(I1) ; cpp_static_ref_moves(I1) ; cpp_static_ref_cast(I1) ) -> ccl_strip_quals(TT0, XT), How = temp(XT) ), !.
%% ... AND A BRACED LIST FOR A REFERENCE TO A CLASS IS A TEMPORARY THAT THE LIST MAKES (1.6.214; [dcl.init.list]/3.10), unless its one item is of the class
%% or of one derived from it (/3.9): `const T &r{x};' at file scope over `T(int)' was refused, `not lowered yet: global_init(id(x))'
cpp_static_ref(Ctx, T0, init(Items), T, How) :- nb_getval('$cpp_in_lib', no), nonvar(T0), ( T0 = ref(_, _) ; T0 = rref(_, _) ), \+ cpp_has_auto(T0), catch(cpp_type(T0, T1), _, fail), ccl_unref(T1, TT0), ccl_resolve_type(TT0, TT), cpp_record_type(TT),
    (   Items = [item(D, X0)], ( D == [] ; D == none ), X0 \= init(_), catch(cpp_quiet_type(Ctx, X0, _, AT), _, fail), ccl_unref(AT, AT1), ccl_resolve_type(AT1, IT), cpp_record_type(IT), cpp_static_ref_binds(TT, IT)
    ->  T = T1, How = same(X0) ; T = T1, ccl_strip_quals(TT0, XT), How = listed(XT) ), !.
%% ... a scalar's is its one item (1.6.214): `int &br{g};' at file scope and in a class was refused, `not lowered yet: global_init(id(g))'
cpp_static_ref(_, T0, init([]), T, same(Z)) :- nb_getval('$cpp_in_lib', no), nonvar(T0), ( T0 = ref(_, _) ; T0 = rref(_, _) ), \+ cpp_has_auto(T0), catch(cpp_type(T0, T), _, fail), ccl_unref(T, T1), cpp_braced_scalar_type(T1), cpp_zero_of(T1, Z), !.   % ... and with none its zero ([dcl.init.list]/3.11; 1.6.214): `const int &r{};' was a null reference, and its read stopped the program
cpp_static_ref(_, T0, init([item(D, X)]), T, same(X)) :- nb_getval('$cpp_in_lib', no), ( D == [] ; D == none ), X \= init(_), nonvar(T0), ( T0 = ref(_, _) ; T0 = rref(_, _) ), \+ cpp_has_auto(T0), catch(cpp_type(T0, T), _, fail), ccl_unref(T, TT0), catch(ccl_resolve_type(TT0, TT), _, fail), \+ cpp_record_type(TT), TT \= arr(_, _), !.
%% ... and one that a cast to a base's reference names, `B &r = static_cast<B &>(gd);' (1.6.219), is the object's own base
cpp_static_ref(Ctx, T0, ccast(static, CT, X), T, same(X)) :- nb_getval('$cpp_in_lib', no), nonvar(T0), T0 = ref(_, _), \+ cpp_has_auto(T0), nonvar(CT), CT = ref(_, _), catch(( cpp_type(T0, T), cpp_type(CT, T1), cpp_quiet_type(Ctx, X, I1, XT) ), _, fail), cpp_lvalue(I1),
    ccl_unref(T1, B0), cpp_class_of_type(B0, B), cpp_class_of_type(XT, D), cpp_derives(D, B), !.
%% ... a cast's value over what is no constant (1.6.238): `const long &b = (long)gi;' at file scope was `not lowered yet: global_init(cast(...))'
cpp_static_ref_cast(E) :- ( E = cast(T, X) ; E = ccast(_, T, X) ), nonvar(T), \+ T = ref(_, _), \+ T = rref(_, _), \+ catch(ccl_const_eval(X, _), _, fail).
cpp_enumerator_name(id(X)) :- atom(X), ccl_enum_value(X, _), \+ cpp_local(X), \+ ( catch(ccl_gdeclared(X, D), _, fail), \+ ( D = base([], [typedef(N)]), catch(ccl_en_find('$t'(X), N1), _, fail), N1 == N ) ).   % one of an enumeration that a typedef names is declared of it (ccl_typedef_enum/2; 1.6.214)
%% a declaration's type that is a reference as written, or by the name or the decltype that it is written with
cpp_ref_written(T0, T0) :- nonvar(T0), ( T0 = ref(_, _) ; T0 = rref(_, _) ), !.
cpp_ref_written(base(Q, [S]), T) :- nonvar(S), ( S = decltype(_) ; S = typedef(_) ), catch(cpp_type(base(Q, [S]), T), _, fail), ( T = ref(_, _) ; T = rref(_, _) ), !.
cpp_ref_written(base(_, [typedef(N)]), T) :- atom(N), catch(ccl_resolve_type(base([], [typedef(N)]), T), _, fail), ( T = ref(_, _) ; T = rref(_, _) ).
cpp_prvalue_member(member(E, _)) :- ( cpp_prvalue_member(E) -> true ; \+ cpp_lvalue(E), \+ cpp_xvalue_object(E) ), !.
cpp_prvalue_member(comma(_, member(E, F))) :- cpp_prvalue_member(member(E, F)), !.
cpp_list_ref_target(T0) :- ccl_unref(T0, T1), \+ cpp_has_auto(T1), catch(( cpp_type(T1, T2), ccl_resolve_type(T2, R) ), _, fail), ( R = arr(_, _) ; cpp_record_type(R) ).
%% the initializer's type is the reference's own but for its qualifiers, or a class derived from it: bound with no temporary
cpp_static_ref_binds(fn(_, _, _), fn(_, _, _)) :- !.
cpp_static_ref_binds(TT, IT) :- ( cpp_class_of_type(TT, C), cpp_class_of_type(IT, D) -> ( C == D -> true ; cpp_derives(D, C) ) ; TT = arr(_, E1), IT = arr(_, E2) -> cpp_static_ref_binds(E1, E2) ; TT = ptr(_, _), IT = ptr(_, _) -> cpp_lref_similar(TT, IT) ; ccl_strip_quals(TT, A), ccl_strip_quals(IT, B), A == B ), !.
%% it reads what the run time holds: a call, a pointer's object, an object of automatic storage or a reference bound so itself
%% ... a reference whose object the constant initialization knows not: one that the run time binds, and one that is declared alone so far (1.6.196;
%% [basic.start.static]/2): `extern int &rn; int &un = rn;' and `int *pn = &rn;' named the pointer that rn is, and a store through them wrote over it
cpp_rt_open_ref(X) :- ( '$cpp_rt_ref'(X, none) -> true ; \+ '$cpp_rt_ref'(X, _), catch(ccl_gdeclared(X, T), _, fail), ( T = ref(_, _) ; T = rref(_, _) ) ), !.
cpp_static_ref_moves(id(X)) :- !, atom(X), ( cpp_rt_open_ref(X) -> true ; nb_getval('$ccl_scope', Fs), ccl_frame_with(Fs, X, _) ).
cpp_static_ref_moves(member(E, M)) :- !, ( cpp_static_ref_moves(E) -> true ; cpp_static_ref_member(E, M) ).
cpp_static_ref_moves(arrow(addr(E), M)) :- !, cpp_static_ref_moves(member(E, M)).
cpp_static_ref_moves(deref(addr(E))) :- !, cpp_static_ref_moves(E).
cpp_static_ref_moves(index(E, K)) :- !, ( cpp_static_ref_moves(E) -> true ; catch(ccl_type_of(E, T), _, fail), T \== unknown, ccl_unref(T, T1), \+ catch(ccl_resolve_type(T1, arr(_, _)), _, fail) -> true ; \+ catch(ccl_const_eval(K, _), _, fail) ).
cpp_static_ref_moves(cast(_, E)) :- !, cpp_static_ref_moves(E).
cpp_static_ref_moves(ccast(_, _, E)) :- !, cpp_static_ref_moves(E).
cpp_static_ref_moves(paren(E)) :- !, cpp_static_ref_moves(E).
cpp_static_ref_moves(move(E)) :- !, cpp_static_ref_moves(E).
cpp_static_ref_moves(E) :- cpp_runtime_init(E), \+ catch(ccl_const_eval(E, _), _, fail).
%% ... a member that is a reference names the object that it is bound to, which the run time finds (1.6.214): `R o{gi, 3}; int &y = o.r;' over `struct R { int &r; int k; };' bound y to
%% the member's own slot, WRONG WITH NO WORD, `y = 7' the pointer's bits
cpp_static_ref_member(E, M) :- catch(( ccl_type_of(E, T0), ccl_unref(T0, T), ccl_members_of(T, Ms) ), _, fail), member(member(MT, M0, _), Ms), M0 == M, !, catch(( cpp_type(MT, MT1), ccl_resolve_type(MT1, R) ), _, fail), ( R = ref(_, _) ; R = rref(_, _) ), !.
%% ... A REFERENCE BOUND TO A CONSTANT ADDRESS NAMES ITS OBJECT IN THE NEXT ONE'S INITIALIZER: `int &r1 = o; int &r5 = r1;' bound r5
%% to r1's own slot, with no word, and r5 read an address for an int ('$cpp_rt_ref'(Name, Place), `none' where the run time binds it)
cpp_static_ref_named(member(E0, F), member(E, F)) :- !, cpp_static_ref_named(E0, E).
cpp_static_ref_named(index(E0, K), index(E, K)) :- !, cpp_static_ref_named(E0, E).
cpp_static_ref_named(deref(addr(E0)), E) :- !, cpp_static_ref_named(E0, E).
cpp_static_ref_named(X, E) :- ( X = ccast(_, T, E0) ; X = cast(T, E0) ), nonvar(T), ( T = ref(_, T1) ; T = rref(_, T1) ), catch(ccl_type_of(E0, IT0), _, fail), IT0 \== unknown, ccl_unref(IT0, IT), ccl_resolve_type(T1, A0), ccl_resolve_type(IT, B0), ccl_strip_quals(A0, A), ccl_strip_quals(B0, B), ( A == B -> true ; cpp_class_of_type(A, C), cpp_class_of_type(B, D), cpp_derives(D, C) ), !, cpp_static_ref_named(E0, E1), cpp_static_ref_base(A, B, E1, E).   % a cast to a reference to its own type or to a base's (1.6.218; [expr.static.cast]/3): `int &&rr = static_cast<int &&>(g);' was `not lowered yet: global_init(ccast(...))'
cpp_static_ref_named(X, deref(cast(ptr([], T1), addr(E)))) :- ( X = ccast(reinterpret, T, E0) ; X = cast(T, E0) ), nonvar(T), ( T = ref(_, T1) ; T = rref(_, T1) ), cpp_lvalue(E0), \+ cpp_class_of_type(T1, _), !, cpp_static_ref_named(E0, E).   % ... to another type, the same address ([expr.reinterpret.cast]/11)
cpp_static_ref_named(move(E0), E) :- !, cpp_static_ref_named(E0, E).
cpp_static_ref_named(E, E).
cpp_static_ref_note(N, T0, I0) :- ( atom(N), I0 \== none, cpp_ref_written(T0, T1), cpp_static_ref_value(I0, X0), X0 \= init(_), catch(cpp_unevaluated(cpp_expr(none, X0, I1)), error(not_lowered(_), _), fail), cpp_lvalue(I1),
      catch(cpp_type(T1, T), _, fail), ccl_unref(T, TT0), ccl_resolve_type(TT0, TT), ccl_type_of(I1, IT0), IT0 \== unknown, ccl_unref(IT0, IT1), ccl_resolve_type(IT1, IT), cpp_static_ref_binds(TT, IT), cpp_static_ref_named(I1, E0) -> cpp_static_ref_base(TT, IT, E0, E), assertz('$cpp_rt_ref'(N, E)) ; true ).
%% ... AND ONE TO A BASE NAMES THE BASE'S PLACE IN THE OBJECT (1.6.214; [dcl.init.ref]/5.1): `B &r = gd; int &e = r.arr[1];' at file scope over `struct D : A, B' was
%% `no member named 'arr' in 'D'', and `D &d = static_cast<D &>(r);' moved from gd's own address
cpp_static_ref_base(TT, IT, E0, E) :- cpp_class_of_type(TT, B), cpp_class_of_type(IT, D), D \== B, once(cpp_base_hops(D, B, Hops)), !, cpp_static_ref_hops(Hops, E0, E).
cpp_static_ref_base(_, _, E, E).
cpp_static_ref_hops([], E, E).
cpp_static_ref_hops([H|Hs], E0, E) :- cpp_static_ref_hops(Hs, member(E0, H), E).
%% the reference's binding, in the unit's initialization function
cpp_static_ref_bind(L, Ctx, Sto, N, T0, I0) :- assertz('$cpp_rt_ref'(N, none)), cpp_static_ref_value(I0, E),
    S0 = expr(L, bind_ref(id(N), E)), ( Ctx == none -> S = S0 ; S = '$in_class'(Ctx, S0) ), cpp_ginit_put(Sto, N, T0, [S]).
cpp_static_ref_value(I0, E) :- ( I0 = ctor([X]) ; I0 = init([item([], X)]) ), !, E = X.
cpp_static_ref_value(E, E).
cpp_static_ref_same(CT, E) :- ccl_unref(CT, T1), catch(( ccl_type_of(E, T0), T0 \== unknown, ccl_unref(T0, T2), ccl_strip_quals(T1, U1), ccl_strip_quals(T2, U2), ccl_type_canon(U1, K1), ccl_type_canon(U2, K2) ), _, fail), K1 == K2.
%% ... AND A FILE'S, A NAMESPACE'S OR A CLASS'S: the declarations that it is written as
cpp_global_ref_decls(L, Ctx, Sto, B, N, T0, I0, Ds) :- cpp_static_ref(Ctx, T0, I0, T, How),
    (   How = same(X0) -> ( cpp_has_auto(T0) -> T1 = T ; T1 = T0 ), ( cpp_global_ref_decls(L, Ctx, Sto, B, N, T1, X0, Ds) -> true ; cpp_global_decl(L, Sto, B, [var(N, T1, X0)], Ds) )
    ;   How == place -> cpp_static_ref_bind(L, Ctx, Sto, N, T0, I0), ccl_gdeclare([N-T]), ccl_tables_changed, cpp_inline_storage(Sto, [var(N, T, none)], Sto1), Ds = [declaration(L, Sto1, B, [var(N, T, none)])]
    ;   How = static(E) -> assertz('$cpp_rt_ref'(N, E)), ccl_gdeclare([N-T]), ccl_tables_changed, cpp_inline_storage(Sto, [var(N, T, none)], Sto1), Ds = [declaration(L, Sto1, B, [var(N, T, E)])]
    ;   ( How = temp(XT) -> cpp_static_ref_value(I0, E) ; How = listed(XT), E = I0 ), atom_concat('$rt.', N, X), ( cpp_once_storage(Sto) -> XSto = Sto ; XSto = static ), ccl_gdeclare([X-XT]), ccl_tables_changed,
        cpp_in_class_if(Ctx, cpp_global_decl(L, XSto, XT, [var(X, XT, E)], D1)), ccl_gdeclare([N-T]), ccl_tables_changed, cpp_inline_storage(Sto, [var(N, T, none)], Sto1),
        append(D1, [declaration(L, Sto1, B, [var(N, T, id(X))])], Ds) ), !.
cpp_dynamic_scalars(_, _, _, _, [], [], []).
cpp_dynamic_scalars(L, Ctx, Sto, B, [_|Rs], [var(N, T, I)|Vs], [var(N, T, I1)|Ws]) :- cpp_static_constant(Ctx, Sto, N, T, I, I1), !, cpp_dynamic_scalars(L, Ctx, Sto, B, Rs, Vs, Ws).
cpp_dynamic_scalars(L, Ctx, Sto, B, [R|Rs], [var(N, T, I)|Vs], [var(N, T, none)|Ws]) :- cpp_dyn_array(L, Ctx, Sto, B, R, N, T, I, Ss), !,   % an array's items (1.6.74, cpp_dyn_array/9)
    cpp_ginit_add(Sto, N, Ss), cpp_trace(dynamic_array_init(N)), cpp_dynamic_scalars(L, Ctx, Sto, B, Rs, Vs, Ws).
cpp_dynamic_scalars(L, Ctx, Sto, B, [R|Rs], [var(N, T, I)|Vs], [var(N, T, I1)|Ws]) :-
    (   cpp_dyn_scalar(Ctx, Sto, B, R, N, T, I, E) -> cpp_constexpr_folds(L, B, N, I, T), cpp_at_line(L, cpp_in_class_if(Ctx, cpp_dyn_init_fits(T, E))), ( ( cpp_thread_typed(T) ; cpp_thread_typed(B) ) -> TSto = thread ; TSto = Sto ), cpp_dynamic_assign(L, Ctx, TSto, N, E), I1 = none   % a class's value for a scalar (1.6.98)
    ;   cpp_term_mentions_functor(I, scoped) -> cpp_rt_names(I, I1)
    ;   I1 = I, cpp_constexpr_scalar(L, B, N, I, T) ),
    cpp_dynamic_scalars(L, Ctx, Sto, B, Rs, Vs, Ws).
%% AN OBJECT OF STATIC STORAGE WHOSE INITIALIZER IS A CONSTANT EXPRESSION HAS ITS VALUE BEFORE ANY CODE RUNS ([basic.start.static]/2, constant initialization; 1.6.218):
%% `extern int a; int b = a; int a = sq(3);' over a constexpr sq gives b 9, where a was made at run time after it and b was 0, with no word; a floating object, a pointer, a
%% record and a function's static object too. The evaluation has a budget of its own, less than a constexpr object's: one that it does not finish is made at run time as before
cpp_static_constant(Ctx, Sto, N, T, I, I1) :- nb_getval('$cpp_in_lib', no), atom(N), Sto \== extern, I \== none, \+ '$cpp_cxaddr'(N), ( I = init([item([], _)]), \+ cpp_in_class_if(Ctx, cpp_dyn_scalar_type(T)) -> IV = I ; cpp_unbrace(I, IV) ), ( IV = init(_) -> cpp_runtime_init(IV) ; cpp_init_call(IV) ),
    catch(( cpp_in_class_if(Ctx, cpp_const_init_type(T)), cpp_eval_budgeted(20000, cpp_with_ce(cpp_const_init_value(T, IV, I1))) ), _, fail), !, cpp_folded_words(IV, I1).
cpp_const_init_type(T) :- ( catch(ccl_resolve_type(T, arr(_, E)), _, fail) -> cpp_const_init_type(E) ; cpp_dyn_scalar_type(T) -> true ; cpp_dyn_record_type(T) ).
cpp_const_init_value(T, E, I1) :- E \= init(_), cpp_dyn_scalar_type(T), \+ ccl_resolve_type(T, ptr(_, _)), ccl_type_of(E, ET), ccl_is_integer(ET), !, cpp_const_value(E, K), integer(K), ( ccl_resolve_type(ET, base(_, [int])) -> I1 = int(K) ; ccl_strip_quals(ET, ET1), I1 = cast(ET1, int(K)) ).   % the value in its own type, whose conversion the lowering says
cpp_const_init_value(T, E, I1) :- cpp_eval_init(T, E, [], _, V), ( ( V = ptr(_, _) ; V = fn(_) ) -> ccl_resolve_type(T, ptr(_, _)) ; V = flt(_, X), number(X) -> X =:= X, abs(X) =< 1.7976931348623157e308 ; true ), cpp_eval_init_term(V, I1).   % (a pointer for a bool, an infinity and a NaN are the run time's)
%% A CONSTEXPR VARIABLE WHOSE INITIALIZER CALLS A FUNCTION THAT IS NOT CONSTEXPR IS REFUSED ([dcl.constexpr]/10: its
%% initialization's full-expression is a constant expression; 1.6.22), in clang++'s words, `constexpr variable 'g' must be
%% initialized by a constant expression': `constexpr int g = h();' over `int h()' built and ran h at run time; SO IS ONE WHOSE
%% EVALUATION REACHES A TRAP. The fold is asked again and refused only where the evaluator met such a call or a trap
%% ('$cpp_eval_why', cpp_eval_call/5, cpp_eval_reduce/3); any other fold
%% that fails keeps the run-time road, since the evaluator does not take every constant expression (a long double's)
cpp_constexpr_folds(L, base(Q, _), N, I, T) :- memberchk(constexpr, Q), !, cpp_eval_watch, cpp_cx_value(T, I, I0), cpp_cx_typed(T, I0, I1),
    ( catch(cpp_with_ce(cpp_const_value(I1, _)), _, fail) -> true ; cpp_eval_asked(I1) -> true
    ; cpp_eval_said(L, Ns) -> ( L == 0 -> cpp_refuse_stmt(with_notes(constexpr_not_constant(N), Ns)) ; cpp_refuse(L, with_notes(constexpr_not_constant(N), Ns)) ) ; true ).
cpp_constexpr_folds(_, _, _, _, _).
%% a class's value for a scalar is its conversion function's (1.6.196): `constexpr int a = s;' over an `operator int()' that is not constexpr
cpp_cx_value(T, I, I1) :- catch(cpp_class_of_type_of(I, _), _, fail), \+ catch(cpp_class_of_type(T, _), _, fail), catch(cpp_conv_to(I, T, I0), error(not_lowered(_), _), fail), !, I1 = I0.
cpp_cx_value(_, I, I).
%% ... a floating value for an integer at the object's own type, whose range it may pass (1.6.300)
cpp_cx_typed(T, I, cast(base([const], S), I)) :- nb_getval('$cpp_in_lib', no), T = base(_, S), cpp_eval_int_type(T), cpp_init_floating(I), !.
cpp_cx_typed(_, I, I).
%% AN EVALUATION THAT IS WATCHED, AND WHAT IT SAYS WHERE IT STOPS (1.6.196): the notes that clang++ writes under the error -- the cause at its
%% line, each call that it stands in, the innermost first, and the declaration that a note names (dr_eval_note/3)
cpp_eval_watch :- nb_setval('$cpp_cxfn_hit', no), nb_setval('$cpp_eval_soft', none), nb_setval('$cpp_eval_why', none), nb_setval('$cpp_eval_faulted', no), nb_setval('$cpp_eval_line', 0), nb_setval('$cpp_eval_callers', []).
%% A CONSTEXPR POINTER OR REFERENCE TO AN OBJECT OF AUTOMATIC STORAGE ([expr.const]/2, /13; 1.6.278): `constexpr int *p = &loc;' and `constexpr R r{loc};' over a reference member, whose
%% address no constant expression has, were taken with no word; clang++'s words, with the note of a constexpr object that is not static. The initializer is read as it is written
cpp_cxa_vars(Vs, L, _, base(Q, _)) :- nb_getval('$cpp_in_lib', no), is_list(Q), memberchk(constexpr, Q), member(var(N, T, I), Vs), atom(N), nonvar(I), I \== none, catch(cpp_cxa_fault(T, I, K, Sub, O), _, fail), !,
    ( Sub == init -> W = ['initializer of \'', O, '\' is not a constant expression'] ; Sub == yes -> W = [K, ' to subobject of \'', O, '\' is not a constant expression'] ; W = [K, ' to \'', O, '\' is not a constant expression'] ),
    ( ccl_fr_find('$ccl_scope', '$cxv'(O), _) -> W2 = ['address of non-static constexpr variable \'', O, '\' may differ on each invocation of the enclosing function; add \'static\' to give it a constant address'] ; W2 = ['declared here'] ),
    cpp_refuse(L, with_notes(constexpr_not_constant(N), [n(L, W), n(decl(O, L), W2)])).
cpp_cxa_vars(Vs, _, Sto, base(Q, _)) :- nb_getval('$cpp_in_lib', no), is_list(Q), is_list(Vs), member(var(N, T, _), Vs), atom(N),
    ( memberchk(constexpr, Q) -> ccl_declare('$cxv'(N), yes) ; Sto == extern -> ccl_declare('$cxe'(N), yes) ; ( T = ref(_, _) ; T = rref(_, _) ), ccl_declare('$cxr'(N), yes) ), fail.   % (what a later declaration asks of the name)
cpp_cxa_vars(_, _, _, _).
cpp_cxa_fault(T, I0, K, Sub, O) :- ( I0 = init([item([], I)]), \+ cpp_cxa_record(T, _), \+ catch(ccl_resolve_type(T, arr(_, _)), _, fail) -> true ; I = I0 ),
    (   ( T = ref(_, _) ; T = rref(_, _) ) -> K = reference, cpp_cxa_place(I, O, Sub)
    ;   I \= init(_), ( T = base(_, [auto]) -> true ; catch(ccl_resolve_type(T, ptr(_, _)), _, fail) ) -> K = pointer, cpp_cxa_ptr(I, O, Sub)
    ;   I = init(Is), catch(ccl_resolve_type(T, arr(_, E)), _, fail) -> member(item([], X), Is), cpp_cxa_fault(E, X, K, Sub, O)
    ;   I = init(Is), cpp_cxa_record(T, Ms), nth0(J, Is, item([], X)), nth0(J, Ms, MT), cpp_cxa_fault(MT, X, K, Sub, O) ), !.
%% ... an aggregate's members' types, in order
cpp_cxa_record(T, Ts) :- ( catch(cpp_class_of_type(T, C), _, fail) -> cpp_aggregate_class(C), cpp_class(C, cls(none, Ds, _, _, _, _)) ; ccl_members_of(T, Ds) ), is_list(Ds), findall(MT, ( member(member(MT, F, _), Ds), atom(F) ), Ts).
cpp_cxa_ptr(addr(E), O, Sub) :- !, cpp_cxa_place(E, O, Sub).
cpp_cxa_ptr(bin(Op, E, X), O, yes) :- memberchk(Op, ['+', '-']), !, ( Op == '+', catch(ccl_type_of(X, XT), _, fail), ( ccl_resolve_type(XT, ptr(_, _)) ; ccl_resolve_type(XT, arr(_, _)) ) -> cpp_cxa_ptr(X, O, _) ; cpp_cxa_ptr(E, O, _) ).
cpp_cxa_ptr(E, O, yes) :- catch(ccl_type_of(E, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, arr(_, _)), _, fail), cpp_cxa_place(E, O, _).
cpp_cxa_place(id(N), N, init) :- atom(N), cpp_local(N), ccl_fr_find('$ccl_scope', N, T), ( T = ref(_, _) ; T = rref(_, _) ), ccl_fr_find('$ccl_scope', '$cxr'(N), _), !.   % a reference's own
cpp_cxa_place(id(N), N, no) :- !, atom(N), cpp_local(N), \+ ccl_fr_find('$ccl_scope', '$cxe'(N), _), \+ ccl_static_local(N, _), ccl_declared(N, T), T \= ref(_, _), T \= rref(_, _), \+ catch(ccl_resolve_type(T, fn(_, _, _)), _, fail).
cpp_cxa_place(member(E, F), O, yes) :- !, atom(F), catch(ccl_type_of(member(E, F), T), _, fail), T \= ref(_, _), T \= rref(_, _), cpp_cxa_place(E, O, _), \+ ( catch(cpp_class_of_type_of(E, C), _, fail), catch(cpp_static_member(C, F, _), _, fail) ).
cpp_cxa_place(index(E, _), O, yes) :- catch(ccl_type_of(E, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, arr(_, _)), _, fail), cpp_cxa_place(E, O, _).
%% ... the whole expression by the evaluator, whose operations note what stops them where the fold of its parts said nothing
cpp_eval_asked(E) :- nb_getval('$cpp_eval_why', none), catch(cpp_with_ce(cpp_eval_expr(E, [], _)), _, fail).
cpp_eval_truth(E, B) :- nb_getval('$cpp_eval_why', none), catch(cpp_with_ce(cpp_eval_expr(E, [], V)), _, fail), ( cpp_eval_false(V) -> B = false ; B = true ).
%% A CALL OF A CONSTEVAL FUNCTION THAT IS NO CONSTANT EXPRESSION, IN CLANG++'S WORDS (1.6.196; [expr.const]/13): `call to consteval function 'CE::twice'
%% is not a constant expression' with the evaluation's notes, for a free function, a member, a constructor and a template's instance of the program's or
%% of a header of its own library; it was `not lowered yet: consteval_call_not_constant(...)'
cpp_consteval_refuse(L, Name, Shown, E) :- nb_current('$cpp_in_lib', no), cpp_consteval_text(Name, Shown, T), !, cpp_eval_watch,
    ( E = '$construct'(CT, Args) -> ( catch(cpp_eval_construct(CT, Name, Args, _), _, fail) -> true ; true ) ; catch(cpp_with_ce(cpp_eval_expr(E, [], _)), _, fail) -> true ; true ),
    ( L == 0, nb_current('$cpp_line', L1), integer(L1) -> true ; L1 = L ), ( cpp_eval_said(L1, Ns) -> true ; Ns = [] ), cpp_refuse(L1, with_notes(consteval_not_constant(T), Ns)).
cpp_consteval_refuse(L, _, Shown, _) :- cpp_refuse(L, consteval_call_not_constant(Shown)).
cpp_consteval_text(Name, _, T) :- catch('$cpp_consteval_of'(Name, C), _, fail), catch('$cpp_ncew'(Name, _, S), _, fail), !, ir_type_aka(base([], [typedef(C)]), A), atomic_list_concat([A, '::', S], T).
cpp_consteval_text(Name, _, T) :- cpp_eval_inst_text(Name, T0), !, ( catch('$cpp_fninst'(Name, F0, _, _, _, _, _), _, fail), catch(cpp_pf_free_name(F0, Q), _, fail), atomic_list_concat(Ps, '::', Q), last(Ps, S), atom_concat(P, S, Q), P \== '' -> atom_concat(P, T0, T) ; T = T0 ).
cpp_consteval_text(_, F, T) :- atom(F), catch(cpp_pf_free_name(F, T), _, fail), !.
%% ... a fold of the program's that is watched, and its refusal where it stopped at a fault (1.6.196): a template's argument, a case's label, an enumerator
cpp_watched_value(E, V) :- ( nb_current('$cpp_in_lib', no) -> cpp_eval_watch ; true ), cpp_ce_value(E, V).
cpp_unfolded_said(E, L, W) :- nb_current('$cpp_in_lib', no), compound(E), ( cpp_eval_asked(E) -> true ; true ), cpp_eval_said(L, Ns), ( L == 0 -> cpp_refuse_stmt(with_notes(W, Ns)) ; cpp_refuse(L, with_notes(W, Ns)) ).
%% A CONSTEXPR SCALAR WHOSE INITIALIZER THE FOLD TOOK, ASKED STILL ([expr.const]/5; 1.6.196): `constexpr int x = 1 << 33;' and `= arr[3]' past
%% the array's end built with a warning alone, and `= 1 / 0' was `not lowered yet: global_init(...)'
cpp_constexpr_scalar(L, base(Q, _), N, I, T) :- is_list(Q), memberchk(constexpr, Q), atom(N), nb_current('$cpp_in_lib', no), compound(I), I \= init(_), catch(cpp_dyn_scalar_type(T), _, fail), ( cpp_eval_lit_term(I) -> I = float(_), cpp_eval_int_type(T) ; true ), !,
    ( T = base(_, S), cpp_eval_int_type(T), ( \+ I = cast(_, _), cpp_eval_float_term(I) -> true ; cpp_init_floating(I) ) -> E = cast(base([const], S), I) ; E = I ),   % ... and a floating value is asked at the object's own type (1.6.214): `constexpr int c = 1e20;'
    cpp_eval_watch, ( cpp_eval_asked(E), \+ nb_current('$cpp_eval_soft', why(_, _, _)) -> true ; cpp_eval_soft_first, cpp_eval_said(L, Ns) -> ( L == 0 -> cpp_refuse_stmt(with_notes(constexpr_not_constant(N), Ns)) ; cpp_refuse(L, with_notes(constexpr_not_constant(N), Ns)) ) ; true ).
cpp_constexpr_scalar(_, _, _, _, _).
cpp_init_floating(I) :- catch(( ccl_type_of(I, T0), T0 \== unknown, ccl_unref(T0, T1), ccl_resolve_type(T1, R), ccl_is_float(R) ), _, fail), !.   % (a call's, an object's and a literal of a suffix, 1.6.300: `constexpr int k = f(1e30);' and `constexpr long t = big;' were taken, a value of no meaning)
cpp_eval_lit_term(I) :- functor(I, F, 1), memberchk(F, [int, uint, long, ulong, chr, bool, float, str, wstr, u8str, u16str, u32str]).
%% ... and a constexpr object's constructor that stopped at a fault
cpp_object_faulted(N) :- ( cpp_eval_said(0, Ns) -> cpp_refuse_stmt(with_notes(constexpr_not_constant(N), Ns)) ; true ).
cpp_eval_said(L0, Ns) :- nb_setval('$cpp_eval_said_none', no), nb_getval('$cpp_eval_why', why(K, L1, Fs)), findall(Fe, member(fr(Fe, _, _, _, _), Fs), Fes), cpp_cxfn_name(Fes),   % (the notes name these functions, and the safe part has no word of one, 1.6.214)
    nb_setval('$cpp_eval_why', none), ( L0 == 0, nb_current('$cpp_line', L), integer(L) -> true ; L = L0 ), ( L1 == 0 -> L2 = L ; L2 = L1 ),
    nb_setval('$cpp_eval_said_none', yes), ( K = no_return(RF), cpp_eval_fn_line(RF, RL) -> L3 = close(RL), Ws = ['control reached end of constexpr function'], Tail = [] ; cpp_eval_said_word(K, L2, Ws, Tail), L3 = L2 ), findall(n(FL, FWs), ( member(fr(F, Ps, As, Vs, FL0), Fs), ( FL0 == 0 -> FL = L ; FL = FL0 ), catch(cpp_eval_frame_word(F, Ps, As, Vs, FWs), _, fail) ), FNs0), cpp_eval_ten_frames(FNs0, FNs), append([n(L3, Ws)|FNs], Tail, Ns), !, nb_setval('$cpp_eval_said_none', no).
cpp_eval_said(_, []) :- nb_current('$cpp_eval_said_none', yes), nb_setval('$cpp_eval_said_none', no).   % an error whose cause has no text here: a library function's instance
%% ... of more than ten calls the first five and the last (1.6.214; clang's -fconstexpr-backtrace-limit)
cpp_eval_ten_frames(Fs0, Fs) :- length(Fs0, N), N > 10, !, length(A, 5), append(A, R, Fs0), K is N - 10, length(M, K), append(M, B, R), M = [n(L, _)|_], ( K =:= 1 -> Cw = ' call in backtrace;' ; Cw = ' calls in backtrace;' ), append(A, [n(L, ['(skipping ', K, Cw, ' use -fconstexpr-backtrace-limit=0 to see all)'])|B], Fs).
cpp_eval_ten_frames(Fs, Fs).
cpp_eval_said_word(depth, _, ['constexpr evaluation exceeded maximum depth of 512 calls'], []).
cpp_eval_said_word(div, _, ['division by zero'], []).
cpp_eval_said_word(overflow(V0, T), _, ['value ', V, ' is outside the range of representable values of type ''', S, ''''], []) :- ( V0 = big(V) -> true ; V = V0 ), ir_type_aka(T, S).
cpp_eval_said_word(shift(V0, T, W), _, ['shift count ', V, ' >= width of type ''', S, ''' (', W, ' bits)'], []) :- ( V0 = big(V) -> true ; V = V0 ), ir_type_aka(T, S).
cpp_eval_said_word(shift_neg(V0), _, ['negative shift count ', V], []) :- ( V0 = big(V) -> true ; V = V0 ).
cpp_eval_said_word(index(K, K), _, ['read of dereferenced one-past-the-end pointer is not allowed in a constant expression'], []) :- !.
cpp_eval_said_word(index(K, N), _, ['cannot refer to element ', K, ' of array of ', N, W], []) :- ( N =:= 1 -> W = ' element in a constant expression' ; W = ' elements in a constant expression' ).
cpp_eval_said_word(beyond(K, N), _, ['cannot refer to element ', K, ' of array of ', N, W], []) :- ( N =:= 1 -> W = ' element in a constant expression' ; W = ' elements in a constant expression' ).
cpp_eval_said_word(flt_range(K, X, T), _, Ws, []) :- ( K == float -> P = 8 ; P = 16 ), ir_lit_fp_text(X, P, D), dr_ub_words(range(D, T), Ws).
cpp_eval_said_word(uninit(_, DL), _, ['read of uninitialized object is not allowed in a constant expression'], [n(DL, ['declared here'])]).
cpp_eval_said_word(null, _, ['dereferencing a null pointer is not allowed in a constant expression'], []).
cpp_eval_said_word(null_field, _, ['cannot access field of null pointer'], []).
cpp_eval_said_word(inactive(F, Act), _, ['read of member ''', F, ''' of union with ', A, ' is not allowed in a constant expression'], []) :- ( Act = G-_ -> atomic_list_concat(['active member ''', G, ''''], A) ; A = 'no active member' ).   % (1.6.291)
cpp_eval_said_word(steps, _, ['constexpr evaluation hit maximum step limit; possible infinite loop?'], []).
cpp_eval_said_word(mutable_read(F, L), _, ['read of mutable member \'', F, '\' is not allowed in a constant expression'], Ns) :- ( integer(L), L > 0 -> Ns = [n(L, ['declared here'])] ; Ns = [] ).
cpp_eval_said_word(enum_span(V, Lo, Hi, N), _, ['integer value ', V, ' is outside the valid range of values [', Lo, ', ', Hi, '] for the enumeration type \'', N, '\''], []).
cpp_eval_said_word(lone(1), _, ['read of dereferenced one-past-the-end pointer is not allowed in a constant expression'], []) :- !.
cpp_eval_said_word(lone(K), _, ['cannot refer to element ', K, ' of non-array object in a constant expression'], []).
cpp_eval_said_word(const_mod(T), _, ['modification of object of const-qualified type ''', S, ''' is not allowed in a constant expression'], []) :- ir_type_aka(T, S).
cpp_eval_said_word(rcast, _, ['reinterpret_cast is not allowed in a constant expression'], []).
cpp_eval_said_word(recast, _, ['cast that performs the conversions of a reinterpret_cast is not allowed in a constant expression'], []).
cpp_eval_said_word(from_void, _, ['cast from ''void *'' is not allowed in a constant expression in C++ standards before C++2c'], []).
cpp_eval_said_word(unrelated(Op, A, B), _, [W, ' unrelated objects ''', A, ''' and ''', B, ''' has unspecified value'], []) :- ( Op == '-' -> W = 'arithmetic involving' ; W = 'comparison between pointers to' ).
cpp_eval_said_word(throw, _, ['subexpression not valid in a constant expression'], []).
cpp_eval_said_word(trap(_), _, ['subexpression not valid in a constant expression'], []).
cpp_eval_said_word(stat(K), _, ['control flows through the definition of a ', K, ' variable'], []).
cpp_eval_said_word(dfree, _, ['delete of pointer that has already been deleted'], []).
cpp_eval_said_word(uaf, _, ['read of heap allocated object that has been deleted'], []).
cpp_eval_said_word(rawnew, L, Ws, Ns) :- ccl_std_at_least(20) -> Ws = ['cannot allocate untyped memory in a constant expression; use \'std::allocator<T>::allocate\' to allocate memory of type \'T\''], Ns = [] ; cpp_eval_said_word(dyn, L, Ws, Ns).
cpp_eval_said_word(dyn, _, ['dynamic memory allocation is not permitted in constant expressions until C++20'], []).
cpp_eval_said_word(leak, _, ['allocation performed here was not deallocated'], []).

cpp_eval_said_word(nonconst(N), L, W, Ns) :- nb_current('$ccl_src_file', F), integer(L), catch(ccl_nc(id(N), F, L, [n(_, _, W)|Ns0]), _, fail), !, findall(n(DL, Ws), member(n(_, DL, Ws), Ns0), Ns).   % by its declaration: `function parameter 'a' with unknown value ...' (1.6.196)
cpp_eval_said_word(nonconst(N), L, ['read of non-const variable ''', N, ''' is not allowed in a constant expression'], [n(decl(N, L), ['declared here'])]).
cpp_eval_said_word(nce(F), _, ['undefined function ''', M, ''' cannot be used in a constant expression'], [n(L, ['declared here'])]) :- atom(F), \+ catch('$cpp_ncew'(F, _, _), _, fail), \+ catch('$cpp_ncl'(F), _, fail), cpp_eval_late_fn(F, M, L), !.   % (1.6.218)
cpp_eval_said_word(nce(F), _, Ws, Tail) :- ( catch('$cpp_ncl'(F), _, fail) -> catch('$cpp_nclw'(F, K, S, At), _, fail) ; cpp_eval_inst_text(F, S) -> K = function ; catch('$cpp_ncew'(F, K, S), _, fail) -> true ; sub_atom(F, B9, _, _, '.dtor.'), sub_atom(F, 0, B9, _, C9), catch(cpp_class_bare(C9, S9), _, fail) -> K = function, atom_concat('~', S9, S) ; cpp_ita_declared(F, F0, _) -> K = function, atomic_list_concat(FPs, '.', F0), last(FPs, S) ; K = function, S = F ), ( K == cxctor -> Ws = ['undefined constructor ''', S, ''' cannot be used in a constant expression'] ; Ws = ['non-constexpr ', K, ' ''', S, ''' cannot be used in a constant expression'] ),
    ( nonvar(At) -> ( At = at(HF, _), HF \== none -> Tail = [n(At, ['declared here'])] ; Tail = [] ) ; cpp_eval_fn_line(F, DL) -> Tail = [n(DL, ['declared here'])] ; Tail = [] ).   % a header's function in its header
%% ... a constexpr member function of the program's whose body no walk has met yet, by its C name `Class.member.parameters'
cpp_eval_late_fn(F, M, L) :- atomic_list_concat(Ps, '.', F), Ps = [_, _|_], append(Cs, [M|_], Ps), Cs = [_|_], atomic_list_concat(Cs, '.', C), catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail), \+ cpp_lib_class(C), member(method(L, Qs, _, M, _, _, block(_)), Ms), ( memberchk(constexpr, Qs) ; memberchk(consteval, Qs) ), integer(L), !.
cpp_eval_fn_line(F, L) :- ( '$cpp_ownfn'(F, function(L, _, _, _, _, _, _)) ; '$cpp_out'(F, function(L, _, _, _, _, _, _)) ), integer(L), L > 0, !.
cpp_eval_fn_line(F, L) :- catch('$cpp_ncel'(F, L), _, fail), !.
cpp_eval_fn_line(F, L) :- cpp_ita_declared(F, _, L), !.   % one that the unit declares alone, by its symbol (1.6.196): its words had the symbol, `'_Z4seedi'', and no place
cpp_ita_declared(Name, F, L) :- catch('$cpp_ita'(F, K, Name), _, fail), catch('$cpp_fn_at'(F, K, _, _, L), _, fail), !.
%% `in call to 'f(1, true)'': a free function of the program's, an instance with its arguments, and a member through a named object
cpp_eval_frame_word(F, Ps0, As0, Vs0, ['in call to ''', S, '(', Args, ')''']) :- cpp_eval_frame_name(F, Ps0, As0, Vs0, S, Ps, As, Vs), cpp_eval_frame_args(Ps, As, Vs, Ts), atomic_list_concat(Ts, ', ', Args).
cpp_eval_frame_name(F, [P|Ps], [A|As], [_|Vs], S, Ps, As, Vs) :- ( P = param(_, this) ; P = param(_, this, _) ), catch('$cpp_ncew'(F, K, S0), _, fail), ( K == constructor -> true ; cpp_eval_null_this(A) ), !, S = S0.   % a constructor, and a static member function, whose `this' is null
cpp_eval_frame_name(F, [P|Ps], [A|As], [_|Vs], S, Ps, As, Vs) :- ( P = param(_, this) ; P = param(_, this, _) ), !, catch('$cpp_ncew'(F, function, M), _, fail), ( A = addr(id(O)) -> \+ sub_atom(O, 0, _, _, '$'), atomic_list_concat([O, '.', M], S) ; A = id(O), O \== this, atomic_list_concat([O, '->', M], S) ).
cpp_eval_frame_name(F, Ps, As, Vs, S, Ps, As, Vs) :- ( cpp_eval_inst_text(F, S) -> true ; catch('$cpp_ncew'(F, function, S), _, fail) ).
cpp_eval_null_this(A) :- ( A == nullptr ; A == int(0) ; A = cast(_, int(0)) ; A = cast(_, nullptr) ), !.
%% a function template's instance with its arguments, `h<int>'
cpp_eval_inst_text(F, S) :- catch('$cpp_fninst'(F, F0, TPs, B, _, _, _), _, fail), !, findall(AS, ( member(tparam(K, X, _), TPs), memberchk(X-A, B), cpp_pf_arg(K, A, yes, AS) ), ASs), atomic_list_concat(ASs, ', ', In), ir_src_name(F0, F1), atomic_list_concat([F1, '<', In, '>'], S).
cpp_eval_frame_args([], _, _, []) :- !.
cpp_eval_frame_args([P|Ps], [A|As], [V|Vs], [T|Ts]) :- ( P = param(PT, _) ; P = param(PT, _, _) ), !, cpp_eval_frame_arg(PT, A, V, T), cpp_eval_frame_args(Ps, As, Vs, Ts).
cpp_eval_frame_arg(PT, A, '$cellv'(Id), T) :- !, cpp_ec_get(Id, V0), cpp_eval_lit(V0, V), cpp_eval_frame_arg(PT, A, V, T).   % a parameter's value where the evaluation stopped
cpp_eval_frame_arg(PT, _, int(V), T) :- catch(ccl_resolve_type(PT, R), _, fail), ccl_is_integer(R), !, ( ccl_is_bool_type(R) -> ( V == 0 -> T = false ; T = true ) ; V = big(T0) -> T = T0 ; T = V ).
cpp_eval_frame_arg(_, _, V0, T) :- ( V0 = '$val'(V) -> true ; V = V0 ), ( V = flt(_, X) ; V = float(X) ), number(X), !, format(atom(T), '~6e', [X]).   % a floating one as `%e' writes it (1.6.214): `in call to 'ff(3.000000e+10)''
%% ... a reference's object by its place, a record's value by its members' (1.6.291): `in call to 'g(a)'', `in call to 'k({1, 0})''
cpp_eval_frame_arg(PT, A0, _, T) :- ( PT = ref(_, _) ; PT = rref(_, _) ), !, ( A0 = addr(A) -> true ; A = A0 ), cpp_eval_place_text(A, T).
cpp_eval_frame_arg(PT, _, V0, T) :- ( V0 = '$val'(V) -> true ; V = V0 ), V = obj(_), !, cpp_eval_value_text(PT, V, T).
cpp_eval_frame_arg(PT, A, _, T) :- catch(ccl_resolve_type(PT, ptr(_, _)), _, fail), !, ( ( A == nullptr ; A == int(0) ) -> T = nullptr ; A = id(N), catch(ccl_type_of(A, AT), _, fail), catch(ccl_resolve_type(AT, arr(_, _)), _, fail) -> atomic_list_concat(['&', N, '[0]'], T) ; A = addr(id(N)) -> atom_concat('&', N, T) ; A = addr(index(id(N), int(K))), atomic_list_concat(['&', N, '[', K, ']'], T) ).
cpp_eval_place_text(id(N), N) :- atom(N), \+ sub_atom(N, 0, _, _, '$'), \+ sub_atom(N, 0, _, _, '__'), \+ sub_atom(N, _, _, _, '.').
cpp_eval_place_text(member(P, F), T) :- atom(F), \+ sub_atom(F, 0, _, _, '$'), cpp_eval_place_text(P, T0), atomic_list_concat([T0, '.', F], T).
cpp_eval_place_text(index(P, int(K)), T) :- integer(K), cpp_eval_place_text(P, T0), atomic_list_concat([T0, '[', K, ']'], T).
cpp_eval_value_text(T0, obj(Ps), T) :- \+ ( member(F-_, Ps), sub_atom(F, 0, _, _, '$') ), catch(ccl_resolve_type(T0, R), _, fail), ccl_members_of(R, Ms0), findall(MT-V, ( member(member(MT, N, _), Ms0), atom(N), memberchk(N-V, Ps) ), Fs), length(Fs, K), length(Ps, K), cpp_eval_value_texts(Fs, Ts), atomic_list_concat(Ts, ', ', In), atomic_list_concat(['{', In, '}'], T).
cpp_eval_value_text(T0, V, T) :- integer(V), catch(ccl_resolve_type(T0, R), _, fail), ccl_is_integer(R), ( ccl_is_bool_type(R) -> ( V == 0 -> T = false ; T = true ) ; T = V ).
cpp_eval_value_text(_, V, T) :- ( V = flt(_, X) ; V = float(X) ), number(X), format(atom(T), '~6e', [X]).
cpp_eval_value_texts([], []).
cpp_eval_value_texts([MT-V|Fs], [T|Ts]) :- cpp_eval_value_text(MT, V, T), !, cpp_eval_value_texts(Fs, Ts).
%% ... AND ONE WHOSE EVALUATION MEETS AN UNDEFINED STEP IN A FUNCTION THAT IT CALLS (1.6.196; [expr.const]/5.8): `constexpr int a = f(2147483647);' over
%% `return x + 1;' was built with -2147483648 for it. The fold is watched as a constant's is (ccl_const_ub/2), and the step's note stands at
%% the line of the function's statement, then the calls that it was evaluated in, clang++'s `in call to 'f(2147483647)''
cpp_ub_watched(base(Q, _), L, Vs, G) :- memberchk(constexpr, Q), nb_getval('$cpp_in_lib', no), !, cpp_ub_during(L, G, R, U),
    ( U = ub(K, Fs), member(var(N, _, I), Vs), I \== none, atom(N) -> W = constexpr_ub(N, K, Fs), ( L == 0 -> cpp_refuse_stmt(W) ; cpp_refuse(L, W) ) ; true ), R == yes.
cpp_ub_watched(_, _, _, G) :- call(G).
cpp_ub_during(L, G, R, U) :- ( nb_current('$ccl_cv_ub', Old) -> true ; Old = off ), nb_setval('$ccl_cv_ub', none), nb_setval('$cpp_eval_line', L), nb_setval('$cpp_eval_frames', none),
    ( catch(G, E, ( nb_setval('$ccl_cv_ub', Old), throw(E) )) -> R = yes ; R = no ), nb_getval('$ccl_cv_ub', K), nb_setval('$ccl_cv_ub', Old),
    ( K \== none, K \== off, nb_getval('$cpp_eval_frames', Fs), Fs \== none -> U = ub(K, Fs) ; U = none ).
%% ... an assertion's and an enumerator's, whose words the driver has with the notes that the read kept for its own (dr_refusal_notes/3)
cpp_ub_refused(ub(K, Fs), L, Ws) :- integer(L), nb_getval('$cpp_in_lib', no), nb_current('$ccl_src_file', F), catch(dr_eval_notes(K, Fs, F, L, Ns), _, fail), ccl_ref_note(F, L, Ws, Ns).
%% ... the step's line and each call around it, the innermost first
cpp_eval_ub_frame(F, Params, Args, CL) :- ( nb_current('$ccl_cv_ub', U), U \== none, U \== off, nb_current('$cpp_eval_frames', Fs0) -> ( Fs0 == none -> nb_getval('$cpp_eval_ub_at', SL), Fs = [at(SL)] ; Fs = Fs0 ), append(Fs, [fr(CL, F, Params, Args)], Fs1), nb_setval('$cpp_eval_frames', Fs1) ; true ), nb_setval('$cpp_eval_line', CL).
cpp_eval_at(S) :- ( compound(S), arg(1, S, L), integer(L), L > 0 -> nb_setval('$cpp_eval_line', L) ; true ).
cpp_dyn_scalar(Ctx, Sto, B, var(_, _, I0), N, T, I, E) :-
    atom(N), Sto \== extern, I \== none, \+ ( B = base(Q, _), memberchk(thread_local, Q), ( T = ref(_, _) ; T = rref(_, _) ) ), \+ '$cpp_cxaddr'(N),   % a constexpr pointer written as the address that it is (1.6.196)
    cpp_in_class_if(Ctx, cpp_dyn_scalar_type(T)),
    cpp_unbrace(I, IV), ( cpp_runtime_items(Ctx, T, IV) -> true ; IV = compound_lit(CT, _), catch(cpp_class_of_type(CT, CC), _, fail), ( cpp_closure_class(CC) -> true ; cpp_converts_out(CC) ) ), cpp_unbrace(I0, E0), ( \+ I0 = '$cpp_walked'(_), ( I0 = ctor([_]) ; I0 = init([item([], _)]), \+ cpp_copy_listed(N, item) ), catch(cpp_sub_conv_call(IV), _, fail), nb_getval('$cpp_in_lib', no) -> E = '$value_from'(direct, T, E0) ; E = E0 ).   % ... a class's literal value converted too (1.6.196): `int v = V{};' was the literal's zero bytes, and `int (*fp)() = []() { return 4; };' a null pointer
%% ... AND A PLAIN STRUCT OR UNION, C'S RECORD, GIVEN A VALUE OR A BRACED LIST THAT THE RUN TIME MAKES ([basic.start.dynamic]/1;
%% 1.6.72; cpp_dyn_record_type/1, cpp_dyn_record_value/3): `P p2 = p1;', `P p3 = mk();', `P p4(p1);' and `H h{e1, 3};' over a
%% global `e1' were `not lowered yet: global_init(id(p1))', where clang++ copies the value before main; the record is
%% assigned its value, a braced list as a compound literal of its type
cpp_dyn_scalar(Ctx, Sto, B, var(_, _, I0), N, T, I, E) :-
    atom(N), Sto \== extern, I \== none, \+ ( B = base(Q, _), memberchk(thread_local, Q) ), \+ '$cpp_cxaddr'(N),
    cpp_in_class_if(Ctx, cpp_dyn_record_type(T)),
    cpp_runtime_items(Ctx, T, I), ( I = init(_), cpp_init_has_conv(I) -> E = '$cpp_walked'(compound_lit(T, I)) ; cpp_dyn_record_value(T, I0, E) ).   % a list whose class values the walk converted, as walked (1.6.157, below)
%% ... THE LIST AS THE WALK CONVERTED IT (1.6.157; [dcl.init.aggr]/4.2): a class's value for a scalar member is the member's by the class's
%% conversion function (cpp_init_convs/3), so `I gs = {X(), 6};' and `O g = { X(), 6, 1 };' over `X::operator int()' take the walked list,
%% where the written one reached the lowering, `no viable conversion from 'X' to 'int''
cpp_init_has_conv(I) :- cpp_term_mentions_functor(I, call), cpp_sub_conv_call(I), !.
cpp_sub_conv_call(T) :- compound(T), ( T = call(id(F), _), atom(F), sub_atom(F, _, _, _, '.op.conv_') -> true ; T =.. [_|As], member(A, As), cpp_sub_conv_call(A) ), !.
%% A CLASS'S VALUE FOR A GLOBAL OF A SCALAR TYPE THAT NOTHING CONVERTS (1.6.196; [dcl.init.general]/16.7): `int w = S{3};' and `int y = [](int k) { return k; };'
%% at file scope built, the first member's bytes taken, with no word; a function's value was asked
cpp_global_record_scalar(L, Vs) :- ( nb_getval('$cpp_in_lib', no), member(var(N, T, I), Vs), atom(N), nonvar(I), compound(I), I \= init(_), I \= ctor(_), catch(cpp_dyn_scalar_type(T), _, fail),
        catch(( ccl_type_of(I, IT0), IT0 \== unknown, ccl_unref(IT0, IT), ( cpp_class_of_type(IT, C0) -> ( cpp_closure_class(C0) -> true ; \+ cpp_converts_out(C0) ) ; ccl_record_type(IT) ) ), _, fail), \+ ( nonvar(C0), cpp_closure_class(C0), catch(ccl_resolve_type(T, TR), _, fail), ( TR = base(_, [bool]) ; TR = ptr(_, TF), catch(ccl_resolve_type(TF, fn(_, _, _)), _, fail) ) )
    ->  ( cpp_class_of_type(IT, C), catch(cpp_closure_spelled(C, A0), _, fail) -> A = A0 ; ir_src_aka(I, IT, A) ), ir_type_aka(T, B), ( catch(ir_conv_notes_of(I, IT, T, Ns), _, fail) -> true ; Ns = [] ), cpp_refuse(L, with_notes(cpp_no_conversion(initializing, A, B), Ns)) ; true ).
cpp_dyn_record_type(T) :- \+ cpp_class_of_type(T, _), ( ccl_resolve_type(T, R) -> true ; R = T ), ( R = base(_, [struct(_, _)]) ; R = base(_, [union(_, _)]) ), !.
%% ... AND A CLASS OF PLAIN DATA THAT NO CONSTRUCTOR MAKES (1.6.172; [dcl.init.aggr]/1, [basic.start.dynamic]/1): a class with a member
%% function, a base, or one that another class derives from is a class to the desugaring and no record of C's, and `Pt g = {f(), 3};'
%% at namespace scope over `struct Pt { int x, y; int sum() const; };' was `not lowered yet: global_init(call(id(f),[]))', where a
%% block's object and a static local's built; the library's `std::array<int, 2> a = {f(), 2};' too. A class that the constructor's
%% road did not take (cpp_global_object/5), each of whose members is a scalar, an array of them or such a class again -- the base's
%% sub-object among them --, takes the record's road: nothing tells a copy of its value from the value made in place. Its
%% destructor, where it has one, is registered after it (cpp_global_plain_dtors/3)
cpp_dyn_record_type(T) :- catch(cpp_class_of_type(T, C), _, fail), cpp_data_aggregate(C, 6), !.
cpp_data_aggregate(C, D) :- D > 0, cpp_class_l(C, cls(_, Data, _, _, _)), D1 is D - 1,
    forall(member(member(MT, _, _), Data), cpp_data_part(MT, D1)).
cpp_data_part(MT, D) :- catch(ccl_resolve_type(MT, R), _, fail),
    (   R = arr(_, E) -> cpp_data_part(E, D)
    ;   catch(cpp_class_of_type(R, MC), _, fail) -> cpp_data_aggregate(MC, D)
    ;   ( R = base(_, [struct(_, _)]) ; R = base(_, [union(_, _)]) ) -> true
    ;   cpp_dyn_scalar_type(MT) ), !.
cpp_dyn_record_value(T, init(Is), '$cpp_dyn_record'(T, init(Is))) :- !.
cpp_dyn_record_value(_, ctor([X]), X) :- !.
cpp_dyn_record_value(_, X, X).
%% ... AND AN ARRAY OF SCALARS OR OF C'S RECORDS WHOSE BRACED ITEMS THE RUN TIME MAKES ([basic.start.dynamic]/1, [dcl.init.aggr]/4;
%% 1.6.74): `static int t[2] = { later(1), later(2) };' was `not lowered yet: global_init(call(...))'; the array stays its zero, its
%% bound where it has none the count of its items that the table took from the reader's, and each item is assigned to its element in the unit's initialization
%% function, in order. A designator, a nested list and more items than the bound keep the constant road
cpp_dyn_array(L, Ctx, Sto, B, var(_, _, I0), N, T, I, Ss) :-
    atom(N), Sto \== extern, I = init(_), \+ ( B = base(Q, _), memberchk(thread_local, Q) ), I0 = init(Raw), Raw \== [],
    cpp_in_class_if(Ctx, ( ccl_resolve_type(T, arr(Bd, ET)), ( cpp_dyn_scalar_type(ET) -> K = scalar ; cpp_dyn_record_type(ET) -> K = record ) )),
    cpp_runtime_items(Ctx, T, I), forall(member(It, Raw), ( compound(It), It = item([], X), \+ ( K == scalar, compound(X), X = init(_) ) )),
    cpp_in_class_if(Ctx, cpp_dyn_elements(K, ET, Raw, Es)), length(Es, Cnt),   % the items' elements, their braces elided (1.6.91)
    ( K == scalar -> forall(member(E1, Es), cpp_item_at(E1, cpp_in_class_if(Ctx, cpp_dyn_init_fits(ET, E1)))) ; true ),   % a class's item for a scalar (1.6.98), at its line (1.6.100)
    ( Bd == none -> true ; catch(ccl_const_eval(Bd, V), _, fail), integer(V), Cnt =< V ),
    findall(S, ( nth0(Ix, Es, E),
                 ( K == record, catch(cpp_class_of_type(ET, EC), _, fail), cpp_dtor(EC, _) -> S0 = expr(L, '$cpp_make'(index(id(N), int(Ix)), ET, E)) ; S0 = '$inits'([expr(L, assign('=', index(id(N), int(Ix)), E))]) ), ( Ctx == none -> S = S0 ; S = '$in_class'(Ctx, S0) ) ), Ss).
cpp_dyn_array(L, Ctx, Sto, B, var(_, _, init(Raw)), N, T, I, Ss) :-   % AN ARRAY OF ARRAYS (1.6.214; [dcl.init.aggr]/4, /13 to /16): `int z[2][2] = {{1, two()}, {two()}};' was `not lowered yet: global_init(call(...))'
    atom(N), Sto \== extern, I = init(_), Raw \== [], \+ ( B = base(Q, _), memberchk(thread_local, Q) ),
    cpp_in_class_if(Ctx, ( ccl_resolve_type(T, arr(_, ET)), ccl_resolve_type(ET, arr(_, _)), cpp_dyn_leaf(ET, LT), ( cpp_dyn_scalar_type(LT) -> K = scalar ; cpp_dyn_record_type(LT) -> K = record ) )),
    cpp_runtime_items(Ctx, T, I), cpp_in_class_if(Ctx, cpp_dyn_rows(T, K, id(N), Raw, [], PEs)), !,
    findall(S, ( member(P-E, PEs), ( K == record, catch(cpp_class_of_type(LT, EC), _, fail), cpp_dtor(EC, _) -> S0 = expr(L, '$cpp_make'(P, LT, E)) ; S0 = '$inits'([expr(L, assign('=', P, E))]) ), ( Ctx == none -> S = S0 ; S = '$in_class'(Ctx, S0) ) ), Ss).
cpp_dyn_leaf(T, L) :- ccl_resolve_type(T, arr(_, ET)), !, cpp_dyn_leaf(ET, L).
cpp_dyn_leaf(T, T).
%% cpp_dyn_rows(+Type, +Kind, +Place, +Items, -Rest, -PlaceValues): the elements that the items give, a row's braces written or elided; one past the items is zero
cpp_dyn_rows(T, K, P, Is, Rest, Es) :- ccl_resolve_type(T, arr(Bd, ET)), catch(ccl_const_eval(Bd, N), _, fail), integer(N), ( ccl_resolve_type(ET, arr(_, _)) -> G = rows ; G = leaf ), cpp_dyn_rows_(0, N, G, ET, K, P, Is, Rest, Es).
cpp_dyn_rows_(_, _, _, _, _, _, [], [], []) :- !.
cpp_dyn_rows_(N, N, _, _, _, _, Is, Is, []) :- !.
cpp_dyn_rows_(I, N, rows, ET, K, P, [item([], X)|Is], Rest, Es) :- !, ( compound(X), X = init(Ys) -> cpp_dyn_rows(ET, K, index(P, int(I)), Ys, [], Es0), Is1 = Is ; cpp_dyn_rows(ET, K, index(P, int(I)), [item([], X)|Is], Is1, Es0) ),
    I1 is I + 1, cpp_dyn_rows_(I1, N, rows, ET, K, P, Is1, Rest, Es1), append(Es0, Es1, Es).
cpp_dyn_rows_(I, N, leaf, ET, K, P, [item([], X)|Is], Rest, [index(P, int(I))-E|Es]) :-
    (   K == scalar -> \+ ( compound(X), X = str(_) , \+ ccl_resolve_type(ET, ptr(_, _)) ), cpp_unbrace(X, E), Is1 = Is
    ;   cpp_dyn_record_width(ET, W), \+ ( compound(X), X = init(_) ), cpp_dyn_scalar_item(X) -> cpp_dyn_take(W, [item([], X)|Is], Run, Is1), cpp_dyn_record_value(ET, init(Run), E)
    ;   cpp_dyn_record_value(ET, X, E), Is1 = Is ),
    I1 is I + 1, cpp_dyn_rows_(I1, N, leaf, ET, K, P, Is1, Rest, Es).
%% THE ITEMS' ELEMENTS, EACH A VALUE OF THE ELEMENT'S TYPE ([dcl.init.aggr]/16; 1.6.91): a scalar's item unbraced; for a record, a
%% braced item or a value of the record is one element, and a run of scalar items fills one element's members in order -- a
%% record whose members are scalars, a union's first --, its braces elided: `P t[2] = { { gv }, gv };' was `t[1] = gv', refused
%% `no viable overloaded '='', and `Q t[2] = { gv, 2, gv, 4 };' kept the constant road, its items past the bound. A record of
%% another record or of an array elides nothing (its items one to an element, as before)
cpp_dyn_elements(scalar, _, Raw, Es) :- !, findall(E, ( member(item([], X0), Raw), cpp_unbrace(X0, E) ), Es).
cpp_dyn_elements(record, ET, Raw, Es) :- ( cpp_dyn_record_width(ET, W) -> true ; W = 0 ), cpp_dyn_elide(Raw, ET, W, Es).
cpp_dyn_elide([], _, _, []) :- !.
cpp_dyn_elide([item([], X)|Is], ET, W, [E|Es]) :- W > 0, \+ ( compound(X), X = init(_) ), cpp_dyn_scalar_item(X), !,
    cpp_dyn_take(W, [item([], X)|Is], Run, Rest), cpp_dyn_record_value(ET, init(Run), E), cpp_dyn_elide(Rest, ET, W, Es).
cpp_dyn_elide([item([], X)|Is], ET, W, [E|Es]) :- cpp_dyn_record_value(ET, X, E), cpp_dyn_elide(Is, ET, W, Es).
cpp_dyn_take(0, Is, [], Is) :- !.
cpp_dyn_take(_, [], [], []) :- !.
cpp_dyn_take(K, [I|Is], [I|Run], Rest) :- K1 is K - 1, cpp_dyn_take(K1, Is, Run, Rest).
cpp_dyn_scalar_item(X) :- catch(( ccl_type_of(X, T), T \== unknown, cpp_dyn_scalar_type(T) ), _, fail).
cpp_dyn_record_width(ET, 1) :- catch(ccl_resolve_type(ET, base(_, [union(_, _)])), _, fail), !.
cpp_dyn_record_width(ET, W) :- catch(ccl_members_of(ET, Ms), _, fail), Ms \== [], forall(member(member(MT, _, _), Ms), cpp_dyn_scalar_type(MT)), length(Ms, W).
cpp_in_class_if(none, G) :- !, call(G).
cpp_in_class_if(C, G) :- cpp_in_class(C, G).
cpp_dyn_scalar_type(T) :- cpp_braced_scalar_type(T), ccl_resolve_type(T, R), \+ R = ref(_, _), \+ R = rref(_, _), \+ R = fn(_, _, _).
cpp_unbrace(init([item(_, X)]), X) :- !.
cpp_unbrace(ctor([X]), X) :- !.
cpp_unbrace(X, X).
cpp_dynamic_assign(L, Ctx, Sto, N, E) :-
    S0 = '$inits'([expr(L, assign('=', id(N), E))]), ( Ctx == none -> S = S0 ; S = '$in_class'(Ctx, S0) ),   % (an initialization, which asks no assignment, 1.6.214: `auto o = R{gi};' over a struct with a reference was refused)
    ( Sto == thread -> cpp_tinit_add(N, [S]) ; cpp_ginit_add(Sto, N, [S]) ), cpp_trace(dynamic_scalar_init(N)).
%% A CLASS'S VALUE FOR A SCALAR GLOBAL OR A SCALAR ELEMENT THAT THE RUN TIME INITIALIZES ([dcl.init]/17.7, [over.match.conv]; 1.6.98) is
%% clang++'s `no viable conversion from 'P' to 'int'' where the class converts to nothing: the initialization is made an
%% assignment in the unit's initialization function, and its words were an assignment's, `assigning to 'int' from incompatible
%% type 'P''. A class that has a conversion function goes on, its conversion the assignment's
%% ... AND A RECORD'S VALUE FOR A GLOBAL OF ANOTHER PLAIN RECORD (1.6.214), `Q q = s;' at file scope: `no viable conversion from 'S' to 'Q'' with the implicit constructors' notes; it had the assignment's words
cpp_dyn_init_fits(T, E) :- nb_getval('$cpp_in_lib', no), catch(( cpp_rec_tag(T, C), \+ cpp_lib_class(C), \+ cpp_has_ctors(C), \+ cpp_class_ctor_any(C), ccl_type_of(E, ET0), ET0 \== unknown, ccl_unref(ET0, ET), cpp_rec_tag(ET, D) ), _, fail), D \== C, \+ cpp_derives(D, C), \+ cpp_conv_any(D, class), !,
    ir_src_aka(E, ET, AS), ir_type_aka(T, TS), ( cpp_src_type(E, ET1) -> true ; ET1 = ET ), ( catch(ir_conv_notes_of(E, ET1, T, Ns), _, fail) -> true ; Ns = [] ), cpp_noted(cpp_no_conversion(initializing, AS, TS), Ns, W), cpp_refuse_prog(W).
cpp_dyn_init_fits(T, E) :- nb_getval('$cpp_in_lib', no), catch(( ccl_type_of(E, ET0), ET0 \== unknown, ccl_unref(ET0, ET) ), _, fail), cpp_record_type(ET),
    \+ ( catch(cpp_class_of_type(ET, C), _, fail), cpp_converts_implicitly(C) ),   % an explicit conversion is no copy-initialization's (1.6.100)
    catch(ccl_resolve_type(T, R), _, fail), \+ cpp_record_type(T), \+ R = ref(_, _), \+ R = rref(_, _), \+ R = arr(_, _),
    catch(( ir_src_aka(E, ET, AS), ir_type_aka(T, TS) ), _, fail), !, cpp_refuse_prog(cpp_no_conversion(initializing, AS, TS)).
cpp_dyn_init_fits(_, _).
%% ... an item's own line where the reader noted one (1.6.100, ccl_item_line_note/2)
cpp_item_at(E, G) :- nb_current('$cpp_line', CL), integer(CL), CL > 0, catch('$ccl_item_line'(E, CL, IL), _, fail), !, cpp_at_line(IL, G).   % the statement's own item (1.6.122)
cpp_item_at(_, G) :- call(G).
%% the test: a node that reads or computes at run time. A name is a constant when it is a function, an enumerator or a
%% constant that folds; an address is a constant when it is a name's (`&g', `&f'); a `sizeof' is never walked into.
cpp_runtime_init(I) :- compound(I), cpp_rt_node(I), !.
cpp_runtime_items(_, _, I) :- cpp_runtime_init(I), !.
cpp_runtime_items(Ctx, T, I) :- catch(cpp_in_class_if(Ctx, cpp_vbase_items(T, I)), _, fail), !.
%% ... and a pointer to a virtual base of the object whose address its item is, which the object's table gives
cpp_vbase_items(T0, I) :- nonvar(I), ccl_resolve_type(T0, T), cpp_vbase_item(T, I), !.
cpp_vbase_item(arr(_, ET), init(Is)) :- !, member(item(_, X), Is), cpp_vbase_items(ET, X).
cpp_vbase_item(base(_, [struct(Tg, Ms0)]), init(Is)) :- !, ccl_members_of(base([], [struct(Tg, Ms0)]), Ms), nth0(K, Is, item(_, X)), nth0(K, Ms, member(MT, _, _)), cpp_vbase_items(MT, X).
cpp_vbase_item(T, X) :- cpp_unbrace(X, E), compound(E), ir_class_pointee(T, A), ccl_type_of(E, ET0), ccl_resolve_type(ET0, ET), ( ET = ptr(_, Q) ; ET = arr(_, Q) ), !,
    ccl_resolve_type(Q, base(_, [struct(D, _)])), atom(D), D \== A, ir_base_path(D, A), \+ ir_down_offset(D, A, _).
%% ... AN ARRAY'S NAME AND THE ADDRESS OF AN ELEMENT OR A MEMBER OF AN OBJECT OF STATIC STORAGE are constants (1.6.196; [expr.const]/12):
%% `constexpr const char *t2 = tag;' and `&tab[1]' were made by the run time; a thread's object has no constant address
%% ... and a const floating object (1.6.214): `double r[2] = {pi, 1};' was made before main in the unit's order, zero in an earlier initializer
cpp_rt_const_float(X, T) :- T = base(Q, _), memberchk(const, Q), catch(( ccl_resolve_type(T, R), ir_fp_global(R, _), ir_fp_value(id(X), _) ), _, fail), !.
cpp_rt_static_array(T) :- catch(ccl_resolve_type(T, arr(_, E)), _, fail), \+ cpp_rt_thread(E).
cpp_rt_thread(T) :- ( T = base(Q, _) -> memberchk(thread_local, Q) ; T = arr(_, E) -> cpp_rt_thread(E) ; T = ptr(Q, _), memberchk(thread_local, Q) ).
cpp_rt_place(id(X)) :- atom(X), '$cpp_rt_ref'(X, E), E \== none, !.   % a reference whose object is known (cpp_static_ref_note/3)
cpp_rt_place(id(X)) :- ( atom(X), catch(ccl_declared(X, T), _, fail) -> \+ catch(ccl_resolve_type(T, ref(_, _)), _, fail), \+ catch(ccl_resolve_type(T, rref(_, _)), _, fail), \+ cpp_rt_thread(T) ; true ).
cpp_rt_place(scoped(P, N)) :- cpp_rt_key(P, N, K), cpp_rt_place(id(K)).
cpp_rt_place(index(A, K)) :- cpp_rt_array_place(A), catch(ccl_const_eval(K, V), _, fail), integer(V).
cpp_rt_place(member(A, F)) :- atom(F), cpp_rt_place(A), catch(ccl_type_of(A, T), _, fail), \+ catch(ccl_resolve_type(T, ref(_, _)), _, fail).
cpp_rt_key(P, N, K) :- atom(N), cpp_ns_only(P), ( catch(cpp_ns_key(P, N, K0), _, fail) -> K = K0 ; K = N ).
cpp_rt_array_place(S) :- ccl_string_item(S), !.   % a string literal is an array of static storage (1.6.214; [lex.string]/9): `V v{"hello" + 1};' over a constexpr `V(const char *)' was a run-time object of its raw braces, the constructor's other members 0, with no word
cpp_rt_array_place(E) :- cpp_rt_place(E), cpp_rt_type(E, T), cpp_rt_static_array(T).
%% ... a namespace's array and an object under `&' by the name that the lowering knows
cpp_rt_names(addr(scoped(P, N)), addr(id(K))) :- cpp_rt_key(P, N, K), catch(ccl_declared(K, _), _, fail), !.
cpp_rt_names(scoped(P, N), id(K)) :- cpp_rt_key(P, N, K), catch(ccl_declared(K, T), _, fail), cpp_rt_static_array(T), !.
cpp_rt_names(E, E1) :- compound(E), \+ E = str(_), E =.. [F|As], !, cpp_rt_names_(As, Bs), E1 =.. [F|Bs].
cpp_rt_names(E, E).
cpp_rt_names_([], []).
cpp_rt_names_([A|As], [B|Bs]) :- cpp_rt_names(A, B), cpp_rt_names_(As, Bs).
cpp_rt_type(E, T) :- ( E = scoped(P, N), cpp_rt_key(P, N, K) -> E1 = id(K) ; E1 = E ), catch(ccl_type_of(E1, T), _, fail), T \== unknown.
cpp_rt_node(call(_, _)) :- !.
cpp_rt_node(id(X)) :- !, atom(X), ccl_declared(X, T), \+ ccl_resolve_type(T, fn(_, _, _)), \+ catch(ccl_const_eval(id(X), _), _, fail), \+ cpp_rt_static_array(T), \+ cpp_rt_const_float(X, T).
cpp_rt_node(index(A, K)) :- !, \+ cpp_rt_array_place(index(A, K)).
cpp_rt_node(scoped(P, N)) :- atom(N), cpp_ns_only(P), !, ( catch(cpp_ns_key(P, N, K), _, fail) -> true ; K = N ), cpp_rt_node(id(K)).   % `int cy = n::x;' and `= ::x' of an object that is no constant, as the bare name's (1.6.193)
cpp_rt_node(addr(id(X))) :- !, atom(X), \+ cpp_local(X), ( cpp_rt_open_ref(X) -> true ; catch(ccl_declared(X, T), _, fail), cpp_rt_thread(T) ).
cpp_rt_node(addr(X)) :- !, \+ cpp_rt_place(X).
cpp_rt_node(sizeof_type(_)) :- !, fail.
cpp_rt_node(sizeof(_)) :- !, fail.
cpp_rt_node(alignof_type(_)) :- !, fail.
cpp_rt_node(alignof_expr(_)) :- !, fail.
cpp_rt_node(noexcept_expr(_)) :- !, fail.
cpp_rt_node(str(_)) :- !, fail.
cpp_rt_node(u8str(_)) :- !, fail.
cpp_rt_node(deref(_)) :- !.
cpp_rt_node(arrow(_, _)) :- !.
cpp_rt_node(member(A, F)) :- !, \+ cpp_rt_array_place(member(A, F)).
cpp_rt_node(assign(_, _, _)) :- !.
cpp_rt_node(preinc(_)) :- !.
cpp_rt_node(predec(_)) :- !.
cpp_rt_node(postinc(_)) :- !.
cpp_rt_node(postdec(_)) :- !.
cpp_rt_node(new(_, _)) :- !.
cpp_rt_node(new_brace(_, _)) :- !.
cpp_rt_node(new_default(_)) :- !.
cpp_rt_node(new_array(_, _)) :- !.
cpp_rt_node(stmt_expr(_)) :- !.
%% ... A DIVISION BY ZERO IS NO CONSTANT (1.6.214; [expr.mul]/4, [expr.const]/5): `int d = 1 / 0;' was `not lowered yet: global_init(bin(...))', where clang++
%% makes the object before main with its word; and a conditional of a constant condition is its arm's alone, `int m = 1 ? 3 : 1 / 0;' ([basic.start.static]/2)
cpp_rt_node(bin(Op, A, B)) :- memberchk(Op, [/, '%']), catch(ccl_const_eval(B, V), _, fail), integer(V), V =:= 0, catch(ccl_const_eval(A, W), _, fail), integer(W), !.
%% ... AND TWO ADDRESSES' DIFFERENCE AND COMPARISON, AND AN ADDRESS IN AN INTEGER THAT DOES NOT HOLD IT (1.6.214; [basic.start.dynamic]/1): `int d = &x - &y;' and `int k = (int)(long)&x;' at
%% file scope are the run time's in C++, and were `not lowered yet: global_init(...)'
cpp_rt_node(bin(Op, A, B)) :- memberchk(Op, ['-', '==', '!=', '<', '>', '<=', '>=']), cpp_rt_pointer(A), cpp_rt_pointer(B), \+ catch(ccl_const_eval(bin(Op, A, B), _), _, fail), !.
cpp_rt_node(cast(T, E)) :- catch(( ccl_is_integer(T), ccl_size_of(T, N), N < 8 ), _, fail), ck_sub_term(X, E), nonvar(X), X = addr(_), \+ catch(ccl_const_eval(E, _), _, fail), !.
cpp_rt_node(cond(C, A, B)) :- catch(ccl_const_eval(C, V), _, fail), number(V), !, ( V =:= 0 -> cpp_runtime_init(B) ; cpp_runtime_init(A) ).
cpp_rt_node(T) :- T =.. [_|As], member(A, As), compound(A), ( A = [_|_] -> member(X, A), cpp_runtime_init(X) ; cpp_runtime_init(A) ), !.
cpp_rt_pointer(E) :- catch(( ccl_type_of(E, T0), T0 \== unknown, ccl_resolve_type(T0, T) ), _, fail), ( T = ptr(_, _) ; T = arr(_, _) ), !.
%% the unit's initialization function, at its end: its statements walked as a body's are (temporaries, copies)
cpp_ginit_items(Is0, Is) :- ( nb_current('$cpp_ginit', Ss1) -> true ; Ss1 = [] ),
    ( nb_current('$cpp_ginit_pre', Ss0) -> true ; Ss0 = [] ), append(Ss0, Ss1, Ss),   % the guarded ones first (0.192, cpp_ginit_add/3)
    (   Ss == [] -> Fn = []
    ;   Void = base([], [void]), ccl_declare('$cpp_ginit', fn(Void, [], false)),
        cpp_ginit_walk(Ss, Void, Body1), Fn = [function(0, static, Void, '$cpp_ginit', [], false, Body1)] ),
    ( nb_current('$cpp_ginit_prio', PSs) -> true ; PSs = [] ), findall(P, member(P-_, PSs), Ps0), sort(Ps0, Ps),   % ... and one function of each init_priority (1.6.103, cpp_ginit_put/4)
    findall(function(0, static, base([], [void]), F, [], false, B), ( member(P, Ps), atom_concat('$cpp_ginit.', P, F), findall(S, ( member(P-PS, PSs), member(S, PS) ), PB),
        ccl_declare(F, fn(base([], [void]), [], false)), cpp_ginit_walk(PB, base([], [void]), B) ), PFns),
    ( nb_current('$cpp_ginit_fns', Fs) -> true ; Fs = [] ),                       % the wrappers a static local array registers (0.117) stand without the unit's initialization function; read after its walk
    cpp_tinit_items(TFs), append(Is0, Fs, Is0a), append(Is0a, TFs, Is1), append(Is1, PFns, Is2), append(Is2, Fn, Is), cpp_ginit_reset.   % ... and the lists emptied for the next unit (0.192)
%% A THREAD'S OBJECT OF NAMESPACE SCOPE THAT THE RUN TIME MAKES IS MADE IN EACH THREAD (1.6.196; [basic.start.dynamic]/7, [basic.stc.thread];
%% the Itanium ABI's 2.8 and clang's emitThreadLocalInitFuncs): `thread_local S s(4);' of a class was made once, before main, in the
%% first thread alone -- another thread's was zero bytes, no constructor's, and destroyed by nobody, with no word --, `thread_local
%% int t = h();' was `not lowered yet: global_init(...)', and an array of objects `undeclared('$tmp_1')'. The unit's such objects are
%% made in order by `$cpp_tls_init', under a guard that is the thread's own, and destroyed as the thread ends
%% (`__cxa_thread_atexit'); each use of one goes through its accessor, clang's `_ZTW1s', which asks for that first, and
%% another unit's use through its own accessor, which calls this unit's `_ZTH1s' where there is one
cpp_thread_typed(T) :- nonvar(T), ( T = arr(_, E) -> cpp_thread_typed(E) ; T = ptr(Q, E) -> ( memberchk(thread_local, Q) -> true ; cpp_thread_typed(E) ) ; cpp_thread_local_q(T) ), !.
cpp_tinit_add(N, Ss0) :- findall(S, ( member(S0, Ss0), cpp_tinit_stmt(S0, S) ), Ss), ( '$cpp_tls_dyn'(N) -> true ; assertz('$cpp_tls_dyn'(N)) ),
    ( nb_current('$cpp_tinit', T0) -> true ; T0 = [] ), append(T0, Ss, T1), nb_setval('$cpp_tinit', T1).
cpp_tinit_stmt(expr(L, call(id(atexit), [id(W)])), expr(L, call(id(F), [cast(FT, id(W)), cast(VP, int(0))|As]))) :- !,
    VP = ptr([], base([], [void])), FT = ptr([], fn(base([], [void]), [param(VP, p)], false)),
    (   pp_os(OS), OS == darwin -> F = '_tlv_atexit', As = [], cpp_math_declared(F, base([], [void]), [param(FT, f), param(VP, p)])
    ;   F = '__cxa_thread_atexit', As = [addr(id('__dso_handle'))], cpp_dso_handle, cpp_math_declared(F, base([], [int]), [param(FT, f), param(VP, p), param(VP, d)]) ).
cpp_tinit_stmt(S, S).
cpp_tinit_items([]) :- \+ ( nb_current('$cpp_tinit', Ss), Ss \== [] ), !.
cpp_tinit_items([declaration(0, static, GT, [var('$cpp_tls_guard', GT, none)]), function(0, static, Void, '$cpp_tls_init', [], false, block([if(0, not(id('$cpp_tls_guard')), block([expr(0, assign('=', id('$cpp_tls_guard'), int(1))), Body]), none)]))]) :-
    nb_getval('$cpp_tinit', Ss), GT = base([thread_local], [char]), Void = base([], [void]), ccl_gdeclare(['$cpp_tls_guard'-GT, '$cpp_tls_init'-fn(Void, [], false)]), ccl_tables_changed,
    cpp_ginit_walk(Ss, Void, Body), nb_setval('$cpp_tinit', []).
%% ... each use of such an object, and of one that another unit defines, through its accessor: the desugared units walked once, where the
%% program has any, a local or a parameter of the name left alone
cpp_tls_units(Us0, Us) :- findall(N-T-W, cpp_tls_object(Us0, N, T, W), Os0), sort(Os0, Os), ( Os == [] -> Us = Us0 ; findall(N, member(N-_-_, Os), Ns), maplist(cpp_tls_unit(Os, Ns), Us0, Us) ).
cpp_tls_object(Us, N, T, dyn(Sto)) :- '$cpp_tls_dyn'(N), once(( member(unit(Is), Us), cpp_tls_decl(Is, N, Sto, T), Sto \== extern )).
cpp_tls_object(Us, N, T, extern) :- member(unit(Is), Us), cpp_tls_decl(Is, N, extern, T), cpp_thread_typed(T), \+ '$cpp_tls_dyn'(N), \+ ( member(unit(Js), Us), cpp_tls_decl(Js, N, S2, _), S2 \== extern ).
cpp_tls_decl(Is, N, Sto, T) :- member(I, Is), ( I = declaration(_, Sto, _, Vs) -> member(var(N, T, _), Vs) ; I = namespace(_, _, Js) -> cpp_tls_decl(Js, N, Sto, T) ; I = extern_c(_, Js), is_list(Js) -> cpp_tls_decl(Js, N, Sto, T) ).
cpp_tls_unit(Os, Ns, unit(Is0), unit(Is)) :- !, cpp_tls_items(Is0, Ns, Is1), findall(A, ( member(O, Os), cpp_tls_accessor(O, As), member(A, As) ), As1), append(Is1, As1, Is).
cpp_tls_unit(_, _, U, U).
cpp_tls_items([], _, []).
cpp_tls_items([I0|Is0], Ns, [I|Is]) :-
    (   I0 = function(L, Sto, R, F, Ps, V, B0), B0 \== none, \+ F == '$cpp_tls_init', \+ ( atom(F), sub_atom(F, 0, _, _, '$cpp_gdtor.') ) -> findall(N, ( member(N, Ns), \+ member(param(_, N), Ps) ), Ns1), cpp_tls_subst(B0, Ns1, B), I = function(L, Sto, R, F, Ps, V, B)
    ;   I0 = namespace(L, N, Js0) -> cpp_tls_items(Js0, Ns, Js), I = namespace(L, N, Js)
    ;   I0 = extern_c(L, Js0), is_list(Js0) -> cpp_tls_items(Js0, Ns, Js), I = extern_c(L, Js)
    ;   I = I0 ), cpp_tls_items(Is0, Ns, Is).
cpp_tls_subst(X, _, X) :- \+ compound(X), !.
cpp_tls_subst(id(N), Ns, E) :- !, ( atom(N), memberchk(N, Ns) -> cpp_tls_name(N, A), E = call(id(A), []) ; E = id(N) ).
cpp_tls_subst(scoped(P, N), Ns, E) :- atom(N), catch(cpp_ns_only(P), _, fail), !, ( catch(cpp_ns_key(P, N, K), _, fail) -> true ; K = N ), ( memberchk(K, Ns) -> cpp_tls_name(K, A), E = call(id(A), []) ; E = scoped(P, N) ).
cpp_tls_subst(block(Ss0), Ns, block(Ss)) :- is_list(Ss0), !, cpp_tls_stmts(Ss0, Ns, Ss).
cpp_tls_subst(for(L, decl(B, Vs0), C0, S0, X0), Ns, for(L, decl(B, Vs), C, S, X)) :- !, cpp_tls_subst(Vs0, Ns, Vs), cpp_tls_less(Vs0, Ns, Ns1), cpp_tls_subst(C0, Ns1, C), cpp_tls_subst(S0, Ns1, S), cpp_tls_subst(X0, Ns1, X).
cpp_tls_subst(catch(K, T, N, B0), Ns, catch(K, T, N, B)) :- !, findall(M, ( member(M, Ns), M \== N ), Ns1), cpp_tls_subst(B0, Ns1, B).
cpp_tls_subst(X, Ns, Y) :- X =.. [F|As], cpp_tls_subst_l(As, Ns, Bs), Y =.. [F|Bs].
cpp_tls_subst_l([], _, []).
cpp_tls_subst_l([A|As], Ns, [B|Bs]) :- cpp_tls_subst(A, Ns, B), cpp_tls_subst_l(As, Ns, Bs).
cpp_tls_stmts([], _, []).
cpp_tls_stmts([S0|Ss0], Ns, [S|Ss]) :- ( S0 = declaration(_, _, _, Vs) -> cpp_tls_less(Vs, Ns, Ns1) ; S0 = '$splice'(Is) -> findall(V, ( member(declaration(_, _, _, Vs), Is), member(V, Vs) ), Vs1), cpp_tls_less(Vs1, Ns, Ns1) ; Ns1 = Ns ),
    cpp_tls_subst(S0, Ns1, S), cpp_tls_stmts(Ss0, Ns1, Ss).
cpp_tls_less(Vs, Ns, Ns1) :- findall(N, ( member(N, Ns), \+ member(var(N, _, _), Vs) ), Ns1).
%% the accessor's name, `_ZTW' and the object's mangled name, and the initialization's, `_ZTH'
cpp_tls_name(N, A) :- cpp_tls_suffix(N, S), atom_concat('_ZTW', S, A).
cpp_tls_suffix(N, S) :- ( catch(ccl_gdeclared(N, T), _, fail) -> true ; T = base([], [int]) ), ( catch(ir_gname(N, T, S0), _, fail) -> true ; S0 = N ), ( atom_concat('_Z', S1, S0) -> S = S1 ; atom_length(S0, K), atomic_list_concat([K, S0], S) ).
cpp_tls_accessor(N-T0-dyn(Sto), Fs) :- cpp_tls_name(N, A), cpp_tls_plain(T0, T), RT = ref([], T), ccl_gdeclare([A-fn(RT, [], false)]), ccl_tables_changed, Init = expr(0, call(id('$cpp_tls_init'), [])),
    ( Sto == static -> ASto = static, Fs = [F] ; ASto = linkonce, cpp_tls_suffix(N, S), atom_concat('_ZTH', S, H), Fs = [function(0, none, base([], [void]), H, [], false, block([Init])), F] ),
    F = function(0, ASto, RT, A, [], false, block([Init, return(0, id(N))])).
cpp_tls_accessor(N-T0-extern, [declaration(0, extern, base([], [void]), [var(H, fn(base([gattr(weak)], [void]), [], false), none)]), function(0, linkonce, RT, A, [], false, block([if(0, addr(id(H)), expr(0, call(id(H), [])), none), return(0, id(N))]))]) :-
    cpp_tls_name(N, A), cpp_tls_plain(T0, T), RT = ref([], T), cpp_tls_suffix(N, S), atom_concat('_ZTH', S, H), ccl_gdeclare([A-fn(RT, [], false), H-fn(base([], [void]), [], false)]), ccl_tables_changed.
cpp_tls_plain(base(Q0, S), base(Q, S)) :- !, findall(X, ( member(X, Q0), X \== thread_local ), Q).
cpp_tls_plain(ptr(Q0, E0), ptr(Q, E)) :- !, findall(X, ( member(X, Q0), X \== thread_local ), Q), cpp_tls_plain(E0, E).
cpp_tls_plain(arr(B, E0), arr(B, E)) :- !, cpp_tls_plain(E0, E).
cpp_tls_plain(T, T).
%% the walk of its statements marked (1.6.22): a const global's dynamic initialization is an assignment of the
%% desugaring's own, `ch = h()' for `const int ch = h();', which the rule of a const place (cpp_const_assign/2) passes over
cpp_ginit_walk(Ss, Void, Body) :- nb_setval('$cpp_in_ginit', yes),
    ( catch(cpp_method_body(none, Void, [], block(Ss), Body), X, ( nb_setval('$cpp_in_ginit', no), throw(X) )) -> nb_setval('$cpp_in_ginit', no) ; nb_setval('$cpp_in_ginit', no), fail ).
%% A GLOBAL AGGREGATE'S BRACED LIST IS COMPLETED BY THE CLASS'S DEFAULT MEMBER INITIALIZERS ([dcl.init.aggr]/5.1;
%% 0.112): every data member gets its item -- the one written (by position, or by a designator `.f = v'), else its
%% default member initializer desugared in the class's words, else `init([])', its zero -- and a member of an aggregate
%% class is completed the same way, given or not. A global is a constant here (nothing runs dynamic initialization), so
%% only scalars, arrays of scalars and such aggregates take this road; a class with constructors stays the
%% constructor's (cpp_fold_ctor_init). Why: libc++ 18's `inline constexpr __fields __fields_integral{.__sign_ = true,
%% ...}' lost the members it does not name, and a `{true}' default read 0 (`aggconst.cpp').
cpp_agg_constant(C, I, I) :- catch('$cpp_union'(C), _, fail), I = init([_|_]), !.   % a union's one item is its member's (1.6.283): `N o{2};' of `union N { int g = 8; float f; };' was `excess elements in union initializer', completed by g's default
cpp_agg_constant(C, init([]), init(Items)) :- catch('$cpp_union'(C), _, fail), cpp_class_l(C, cls(none, Data0, _, Defs, _)), ccl_initialized_members(Data0, Data), member(D, Data), D = member(_, N, _), memberchk(N-_, Defs), !, cpp_agg_fill([D], 0, [], C, Defs, [], [item(_, V)]), Items = [item([field(N)], V)].
cpp_agg_constant(C, init(Items0), init(Items)) :-
    cpp_aggregate_class(C), cpp_class_l(C, cls(none, Data0, _, Defs, _)), ccl_initialized_members(Data0, Data),   % an unnamed bit-field takes no item (1.6.196; [class.bit]/2)
    length(Items0, NI), length(Data, ND), NI =< ND,   % more items than members is BRACE ELISION, the lowering's (ir_gelide)
    \+ ( member(member(_, N, _), Data), sub_atom(N, 0, 1, _, '$') ),
    findall(item(Ds0, V2), ( member(item(Ds0, V0), Items0), cpp_paren_values([V0], [V2]) ), Items00), cpp_agg_slots(Items00, Data, 0, [], Slots), cpp_agg_fill(Data, 0, Slots, C, Defs, [], Items).   % a parenthesized value is its value (1.6.196)
cpp_agg_slots([], _, _, S, S).
cpp_agg_slots([item(Ds, V)|Is], Data, I0, S0, S) :-
    (   ( Ds == [] ; Ds == none ) -> I = I0, V1 = V
    ;   Ds = [field(F)], nth0(I, Data, member(_, F, _)) -> V1 = V
    ;   Ds = [field(F)], nth0(I, Data, member(UT, A, _)), cpp_anon_member(A), cpp_anon_field(UT, F, _) -> V1 = '$anon_item'(F, V) ), !,   % a nested designator `.a.b' is not this road
    I1 is I + 1, cpp_agg_slots(Is, Data, I1, [I-V1|S0], S).
%% A DESIGNATOR MAY NAME A MEMBER OF AN ANONYMOUS UNION ([class.union.anon]/1: its members are the class's for name
%% lookup; 0.112): the slot is the union's own (`$anonK', cpp_norm_members_) and its item `'$anon_item'(F, V)', which
%% cpp_agg_inits stores through the union. libc++'s `__parsed_specifications{.__std_ = __std{...}, ...}' (std::format)
%% had stored the whole `__std' into the union's bytes as a conversion LLVM refused.
cpp_anon_member(A) :- atom(A), atom_concat('$anon', _, A).
cpp_anon_field(UT, F, FT) :- ccl_members_of(UT, Ms), memberchk(member(FT, F, _), Ms).
cpp_agg_fill([], _, _, _, _, _, []).
cpp_agg_fill([member(MT, N, _)|Ds], I, Slots, C, Defs, Ks, [item([], V)|Is]) :-
    (   memberchk(I-V0, Slots) -> G = yes(V0)
    ;   memberchk(N-D0, Defs) -> cpp_dflt_unhide(D0, C, D), once(cpp_in_class(C, cpp_agg_default(C, D, D1))), cpp_agg_named(D1, Ks, D2), \+ cpp_mentions(D2, this), G = yes(D2)
    ;   G = no ),
    cpp_agg_member(MT, G, V), I1 is I + 1, ( V = init(_) -> Ks1 = Ks ; Ks1 = [N-V|Ks] ), cpp_agg_fill(Ds, I1, Slots, C, Defs, Ks1, Is).
%% a default member initializer that names a member before it, `int b = a + 1;' (1.6.196; [class.mem.general]/12), has that member's value where it is
%% a constant, else the object is made before main: `A g{7};' had 0 in b with no word
cpp_agg_named(X, _, X) :- var(X), !.
cpp_agg_named(arrow(P, N), Ks, V) :- ( P == this ; P == id(this) ), atom(N), memberchk(N-V, Ks), ( cpp_eval_lit_term(V) -> true ; catch(ccl_const_eval(V, _), _, fail) ), !.
cpp_agg_named(X, Ks, Y) :- compound(X), !, X =.. [F|As], findall(B, ( member(A, As), once(cpp_agg_named(A, Ks, B)) ), Bs), Y =.. [F|Bs].
cpp_agg_named(X, _, X).
cpp_agg_default(C, init(Items), init(Items1)) :- !, findall(item(Ds, V1), ( member(item(Ds, V0), Items), once(cpp_agg_default(C, V0, V1)) ), Items1).
cpp_agg_default(C, E0, E) :- compound(E0), \+ cpp_plain_default(E0), nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), !, cpp_with_this(C, cpp_expr(C, E0, E)).
cpp_agg_default(C, E0, E) :- cpp_expr(C, E0, E).
%% ... `this' DECLARED WHILE A DEFAULT IS WALKED (1.6.214; [expr.prim.this]/2): `struct S { P p; int k = p.sz(); }; S s{};' called a member function of no class,
%% `no member named 'sz' in 'P'', and in a member function of another class `this' was that class's. What the walk declares stays the statement's
cpp_with_this(C, G) :- ccl_scope_push, ccl_declare(this, ptr([], base([], [typedef(C)]))),
    ( catch(G, E, ( ccl_scope_pop, throw(E) )) -> ccl_locals([Es|_]), ccl_scope_pop, forall(( member(N-T, Es), N \== this ), ccl_declare(N, T)) ; ccl_scope_pop, fail ).
cpp_agg_member(MT, G, V) :- cpp_class_of_type(MT, MC), !,
    ( G = yes(init(Sub)) -> cpp_agg_constant(MC, init(Sub), V) ; G == no -> cpp_agg_constant(MC, init([]), V) ).
cpp_agg_member(MT, _, _) :- ccl_resolve_type(MT, arr(_, ET)), cpp_class_of_type(ET, _), !, fail.   % an array of objects: each element its own road
cpp_agg_member(MT, yes(init([item(_, X)])), X) :- \+ ccl_resolve_type(MT, arr(_, _)), cpp_scalar_member_type(MT), !.   % a braced scalar, `{true}': its one item (never an array's list: cpp_scalar_type answers yes for an array)
cpp_agg_member(_, yes(X), X) :- !.
cpp_agg_member(_, no, init([])).
cpp_eval_construct(T, CName, Args0, V) :- ( memberchk(init(_), Args0), catch(cpp_copies(call(id(CName), [addr(id('$obj'))|Args0]), call(id(CName), [_|Args9])), _, fail) -> Args = Args9 ; Args = Args0 ),   % (a braced argument is its parameter's value, 1.6.294: `constexpr M c({5});' was no constant)
    cpp_eval_agg_kind(T, K), cpp_eval_agg_init(K, none, [], _, Z), cpp_ec_new(Z, Id), Env = ['$obj'-'$cell'(Id), '$t'('$obj')-T],
    cpp_eval_reduce(call(id(CName), [addr(id('$obj'))|Args]), Env, R), R \= call(_, _), cpp_ec_get(Id, V).
cpp_fold_const_inits_(_, _, _, [], []).
%% A CONSTEXPR POINTER OR REFERENCE HOLDS ITS VALUE TO THE EVALUATOR, AND IS MADE AT COMPILE TIME (1.6.196; [expr.const]/4, [dcl.constexpr]/10):
%% `constexpr const int *m = big(k, k + 3);' was made at run time -- and refused by the safe part, `no owner behind: 'm'' --, and `static_assert(*m
%% == 1)', `m == &k[1]' and an integer constant over `*m' or over a constexpr reference were `static assertion expression is not an integral constant
%% expression'. The value is kept beside the constant aggregates' (cpp_global_agg/2), a reference's its referent's address (cpp_global_ref/2), and
%% a pointer that the run time would have made is written as the address that it is (cpp_eval_init_term/2)
cpp_fold_const_inits_(yes, Sto, [_|Rs], [var(N, T, I)|Vs], [var(N, T, I1)|Ws]) :- atom(N), I \== none, nb_current('$cpp_in_lib', no), cpp_cx_pointer(T, I, V), !, nb_setval('$cpp_cx_seen', yes),
    atom_concat('$cpp_gagg:', N, GK), nb_setval(GK, agg(T, '$value'(V), global)), ( \+ cpp_eval_ref_type(T), V \= obj(_), \+ integer(V), cpp_eval_init_term(V, I0) -> I1 = I0, ( '$cpp_cxaddr'(N) -> true ; assertz('$cpp_cxaddr'(N)) ) ; I1 = I ),
    cpp_folded_words(I, I1), cpp_fold_const_inits_(yes, Sto, Rs, Vs, Ws).
cpp_fold_const_inits_(U, Sto, [R|Rs], [var(N, T, I)|Vs], [var(N, T, I1)|Ws]) :-
    (   cpp_global_object(Sto, N, T, I, C) -> cpp_eval_watch, nb_setval('$cpp_ctor_av', none), cpp_global_ctor_init(Sto, R, N, T, C, I, I1), ( I1 == none, U == yes -> ( nb_current('$cpp_ctor_av', av(AV0)) -> atom_concat('$cpp_gagg:', N, GK0), nb_setval(GK0, agg(T, '$value'(AV0), global)), nb_setval('$cpp_cx_seen', yes) ; cpp_object_faulted(N) ) ; I1 \== none, nb_current('$cpp_ctor_av', av(_)), \+ '$cpp_cxaddr'(N) -> assertz('$cpp_cxaddr'(N)) ; true )   % a constexpr object whose value has no initializer's spelling -- a table's address -- holds it to the evaluator (1.6.196)   % `constexpr V g(3, 4);' (0.99); else at run time, before main (0.112)
    ;   cpp_init_call(I), catch(cpp_eval_agg_kind(T, _), _, fail), catch(cpp_ce_goal(cpp_eval_init(T, I, [], _, AV)), _, fail), cpp_eval_init_term(AV, I2) -> I1 = I2   % `constexpr P origin = make(7);': the aggregate the call answers, as its initializer (0.98)
    ;   U == yes, nb_current('$cpp_in_lib', no), I = init(_), cpp_runtime_init(I), catch(cpp_eval_agg_kind(T, _), _, fail), catch(cpp_with_ce(cpp_eval_init(T, I, [], _, AV)), _, fail), cpp_eval_init_term(AV, I2) -> I1 = I2, ( atom(N), \+ '$cpp_cxaddr'(N) -> assertz('$cpp_cxaddr'(N)) ; true )   % ... and a braced list with items that the evaluator makes, `N nn{skip(" x"), 3}' (1.6.196)
    ;   cpp_init_folds(U, T, I, Ic), \+ ccl_resolve_type(T, arr(_, _)), once(( between(1, 2, _), catch(cpp_with_ce(cpp_const_value(Ic, K)), _, fail) )) -> ( K = bool(_) -> I1 = K ; integer(K) -> I1 = int(K) ; K = big(_) -> I1 = int(K) ; I1 = I ) ; I1 = I ),   % TWICE: the first attempt EMITS the library instances the call runs through (`numeric_limits<size_t>::max()'), and only the second sees them -- `inline constexpr size_t dynamic_extent' was a run-time initialization, no constant for a pattern (0.117)
    ( U == yes, atom(N), I1 \== none, catch(cpp_eval_agg_kind(T, _), _, fail) -> atom_concat('$cpp_gagg:', N, GK), nb_setval(GK, agg(T, I1, global)), ( nb_current('$cpp_in_lib', no) -> nb_setval('$cpp_cx_seen', yes) ; true ) ; U == yes, atom(N), cpp_const_pointer(T, I1, PV) -> atom_concat('$cpp_gagg:', N, GK), nb_setval(GK, agg(T, '$value'(PV), global)) ; true ),
    ( U == yes, atom(N), I1 \== none, cpp_cx_value(T, I1, I1c), cpp_eval_note_flt(T, I1c, FV) -> atom_concat('$cpp_gflt:', N, FK), nb_setval(FK, FV) ; true ),   % a constexpr floating one's value (0.258, cpp_eval_flt_const/2)   % a constant aggregate: a value for the constexpr evaluator (0.97)
    cpp_folded_words(I, I1),
    cpp_fold_const_inits_(U, Sto, Rs, Vs, Ws).
cpp_cx_pointer(T, I0, V) :- catch(ccl_resolve_type(T, R), _, fail), ( I0 = init([item([], I)]) -> true ; I0 \= init(_), I = I0 ),
    (   ( R = ref(_, _) ; R = rref(_, _) ) -> catch(cpp_with_ce(( cpp_eval_arg(T, I, [], '$val'(V0)), cpp_eval_conv_ptr(T, I, [], V0, V) )), _, fail), V = ptr(cell(_), _)
    ;   R = ptr(_, _), catch(cpp_with_ce(( cpp_eval_expr(I, [], V0), cpp_eval_conv_ptr(T, I, [], V0, V) )), _, fail), ( V == 0 -> true ; V = ptr(_, _) -> true ; V = fn(_) )
    ;   R = memptr(_, _, _), catch(cpp_with_ce(cpp_eval_expr(I, [], V)), _, fail), ( integer(V) -> true ; V = mp(_, _) -> true ; V = obj([ptr-_, _]) ) ).
%% A CONSTEXPR POINTER'S VALUE (1.6.196; [expr.const]/4): into a string literal, a constant array or object, or null
cpp_const_pointer(T, I, V) :- I \== none, catch(ccl_resolve_type(T, ptr(_, _)), _, fail), catch(cpp_eval_init(T, I, [], _, V), _, fail), ( V = ptr(_, _) ; V == 0 ), !.
%% AN INITIALIZER THE EVALUATOR RUNS: a call, or an IMMEDIATELY INVOKED LAMBDA (0.257), `constexpr auto c = [] { return 3 + 4; }();',
%% which the desugaring makes a statement expression -- the closure a temporary, then its operator()'s call -- and which was no
%% constant, so a static assertion over c was refused once a condition that does not fold was (cpp_note_const/4 too)
cpp_init_call(call(_, _)).
cpp_init_call(stmt_expr(_)).
%% ... AND AN OPERATOR OVER ONE (1.6.196; [expr.const]): `constexpr int d = g(4) + 5; static_assert(d == 12);' was refused in every version, `static
%% assertion expression is not an integral constant expression', and d made before main, where `constexpr int d = g(4);' was a constant
cpp_init_call(E) :- compound(E), functor(E, F, _), memberchk(F, [bin, neg, not, bitnot, pos, cond, cast, ccast, member, index, comma]), arg(_, E, X), nonvar(X), cpp_init_call(X), !.
%% ... AND A CONSTEXPR SCALAR'S OF ANY FORM (1.6.196; [dcl.constexpr]/10): `constexpr int a = s;' over a constexpr `operator int()' is the conversion's
%% call, and `constexpr int c = (s + s).v;' a member of one's value; each was made at run time, and a static assertion or an array's bound over it was
%% refused, `static assertion expression is not an integral constant expression'
cpp_init_folds(U, T, I, J) :- cpp_init_folds_(U, T, I, I1), ( cpp_init_to_int(T, I1) -> J = cast(T, I1) ; J = I1 ).
%% ... an integer's of a floating value is converted ([conv.fpint]; 1.6.300): `constexpr int k = f(3.3);' over a `constexpr double f(double)' and `constexpr int k = tau;' were no constants in every version
cpp_init_to_int(T, I) :- nb_getval('$cpp_in_lib', no), compound(I), \+ cpp_fp_literal(I),   % (a literal, or one under a minus, has its own words, -1e30 for a long)
    catch(( ccl_resolve_type(T, RT), ccl_is_integer(RT), ccl_type_of(I, IT0), IT0 \== unknown, ccl_unref(IT0, IT), ccl_resolve_type(IT, RI), ccl_is_float(RI) ), _, fail), \+ ( ( catch(ccl_const_fp(I, X), _, fail) -> true ; catch(cpp_with_ce(cpp_eval_expr(I, [], V)), _, fail), catch(cpp_eval_fnum(V, _, X), _, fail) ), number(X), cpp_eval_flt_past(RT, X) ), !.
cpp_fp_literal(I) :- cpp_eval_lit_term(I), !.
cpp_fp_literal(cast(_, I)) :- nonvar(I), ( I = float(_) ; I = ldbl(_) ), !.
cpp_fp_literal(neg(I)) :- nonvar(I), cpp_fp_literal(I).
cpp_init_folds_(_, _, I, I) :- cpp_init_call(I), !.
cpp_init_folds_(yes, T, I, I1) :- compound(I), nb_current('$cpp_in_lib', no), I \= init(_), \+ cpp_eval_lit_term(I), \+ catch(ccl_const_eval(I, _), _, fail), catch(cpp_dyn_scalar_type(T), _, fail), cpp_cx_value(T, I, I1).
%% THE ARRAY BEHIND AN OBJECT OF std::initializer_list ([dcl.init.list]/6; 1.6.214): an object of the list's own scope and storage beside it, `$ila', and the
%% list over it by the class's two-argument constructor; an inner list's array one more of them, so that the objects of `std::initializer_list<std::
%% initializer_list<P>> q = {{1, 2}, {3}};' live as long as q. `static std::initializer_list<int> g = {1, 2};' at file scope and in a function was `no
%% matching constructor for initialization of 'std::initializer_list<int>'' in every version, and a list of lists `not lowered yet'
cpp_il_array(How, L, B0, C, Items0, [id(Arr), int(K)], Ps) :- '$cpp_inst'(C, inst(initializer_list, [ET])), length(Items0, K), cpp_il_inner(Items0, How, L, B0, ET, Items, P0), ccl_gensym('$ila', Arr),
    V = var(Arr, arr(int(K), ET), init(Items)), ( B0 = base(Q, _), memberchk(constexpr, Q) -> B = B0 ; B = ET ),
    ( How = local(Ctx, Sto) -> cpp_decl_pieces(Ctx, L, Sto, B, [V], P1) ; cpp_item(declaration(L, static, B, [V]), P1) ), append(P0, P1, Ps).
cpp_il_inner([], _, _, _, _, [], []).
cpp_il_inner([item(D, init([I|Is]))|Xs], How, L, B, ET, [item(D, call(id(C), As))|Ys], Ps) :- cpp_class_of_type(ET, C), '$cpp_inst'(C, inst(initializer_list, _)), !, cpp_il_array(How, L, B, C, [I|Is], As, P0), append(P0, P1, Ps), cpp_il_inner(Xs, How, L, B, ET, Ys, P1).
cpp_il_inner([X|Xs], How, L, B, ET, [X|Ys], Ps) :- cpp_il_inner(Xs, How, L, B, ET, Ys, Ps).
%% auto parameters become invented type parameters, in order: `$A1', `$A2' ...
cpp_auto_params(Ps, K, Ps1, TPs) :-
    cpp_auto_params_(Ps, K, Ps1, TPs0, Rs),
    ( Rs == [] -> TPs = TPs0 ; cpp_conj_reqs(Rs, R), append(TPs0, [requires(R)], TPs) ).   % the constraints as ONE requires entry, LAST, as the reader gathers a written head's (ccl_gather_requires)
cpp_auto_params_([], _, [], [], []).
cpp_auto_params_([P|Ps], K, [P1|Ps1], TPs, Rs) :-
    ( P = param(T0, N) -> D = none ; P = param(T0, N, D) ),
    (   cpp_auto_in(T0, K, T1, K1)
    ->  atom_concat('$A', K1, A), ( D == none -> P1 = param(T1, N) ; P1 = param(T1, N, D) ),
        ( T0 = pack(_) -> Kind = pack ; Kind = type ), TPs = [tparam(Kind, A, none)|TPs1],   % `auto... xs' invents a template parameter PACK ([dcl.fct]/22; 0.132): it invented nothing, and `[](auto... s) { return 1L; }' failed the desugaring without a word -- zip_view's `size()' is `std::apply([](auto... __sizes) {...}, ...)'
        (   cpp_auto_constraint(T0, C, As), ( '$cpp_concept'(C, _) -> true ; nb_getval('$cpp_in_lib', no), cpp_concept_known(C) )
        ->  R = tmpl(C, [base([], [typedef(A)])|As]), ( Kind == pack -> Rs = [fold('&&', R, dots)|Rs1] ; Rs = [R|Rs1] )   % `Number auto x' ([dcl.fct]/22): the invented parameter is constrained by it -- a concept the program declared, and the library's in the program's code (1.6.219): `f(std::integral auto)' took a double, with no word; `Number auto... xs' each element, a fold
        ;   Rs = Rs1 )
    ;   P1 = P, K1 = K, TPs = TPs1, Rs = Rs1 ),
    cpp_auto_params_(Ps, K1, Ps1, TPs1, Rs1).
cpp_conj_reqs([R], R) :- !.
cpp_conj_reqs([R|Rs], bin('&&', R, R1)) :- cpp_conj_reqs(Rs, R1).
cpp_auto_constraint(base(Q, [auto]), C, As) :- memberchk(constrained(C, As), Q), !.
cpp_auto_constraint(ptr(_, T), C, As) :- !, cpp_auto_constraint(T, C, As).
cpp_auto_constraint(pack(T), C, As) :- !, cpp_auto_constraint(T, C, As).
cpp_auto_constraint(ref(_, T), C, As) :- !, cpp_auto_constraint(T, C, As).
cpp_auto_constraint(rref(_, T), C, As) :- !, cpp_auto_constraint(T, C, As).
cpp_auto_in(base(Q0, [auto]), K, base(Q, [typedef(A)]), K1) :- !, K1 is K + 1, atom_concat('$A', K1, A), delete(Q0, constrained(_, _), Q).
cpp_auto_in(ptr(Q, T0), K, ptr(Q, T), K1) :- !, cpp_auto_in(T0, K, T, K1).
cpp_auto_in(pack(T0), K, pack(T), K1) :- !, cpp_auto_in(T0, K, T, K1).
cpp_auto_in(ref(Q, T0), K, ref(Q, T), K1) :- !, cpp_auto_in(T0, K, T, K1).
cpp_auto_in(rref(Q, T0), K, rref(Q, T), K1) :- !, cpp_auto_in(T0, K, T, K1).
%% AN ENUMERATOR THE READER COULD NOT FOLD IS THE DESUGARING'S (0.160; [dcl.enum]/5: its initializer is a converted constant
%% expression): `enum { A = f(), B };' over `constexpr int f() { return 7; }' took the value after the one before it, silently
%% -- A 0 and B 1 where clang++ has 7 and 8 -- since the reader runs no constexpr call. An initializer the one evaluator does not
%% fold is desugared and folded through the constexpr evaluator (cpp_const_value/2), the enumerators before it put in as their
%% values; the item goes on with that value as a literal, the table is told every value of the enum at once (newest first), and
%% one of the program's own that folds nowhere is refused by name, `enumerator_not_constant(N)'
cpp_enum_unfolded([enumerator(M, X0)|Es], K, Seen) :- !,
    (   X0 == none -> V = K
    ;   cpp_replace_ids(X0, Seen, X1), catch(ccl_const_eval(X1, V0), _, fail) -> V = V0
    ;   true ),
    ( var(V) -> true ; ccl_w_add(V, 1, K1), cpp_enum_unfolded(Es, K1, [M-int(V)|Seen]) ).
cpp_enum_unfolded([_|Es], K, Seen) :- cpp_enum_unfolded(Es, K, Seen).
%% (a body's, whose values may ask the size of a member of its class, 1.6.219)
cpp_enum_ctx(Cx) :- ( nb_current('$cpp_enum_ctx', Cx0) -> Cx = Cx0 ; Cx = none ).
cpp_fold_enumerators_in(Ctx, L, W, Es0, Es) :- nb_setval('$cpp_enum_ctx', Ctx), ( catch(cpp_fold_enumerators(L, W, Es0, 0, [], Es), E, ( nb_setval('$cpp_enum_ctx', none), throw(E) )) -> nb_setval('$cpp_enum_ctx', none) ; nb_setval('$cpp_enum_ctx', none), fail ).
cpp_fold_enumerators(_, _, [], _, _, []).
cpp_fold_enumerators(L, W, [enumerator(M, X0)|Es0], K, Seen, [enumerator(M, X)|Es]) :- !, cpp_ice_said(L, enum(M), X0), ( nb_current('$cpp_enum_fixed', yes) -> MW = fixed(M), UbW = 'enumerator value is not a constant expression' ; MW = M, UbW = 'expression is not an integral constant expression' ),   % of a fixed type a converted constant ([dcl.enum]/5; 1.6.214, ccl_enum_words/1)
    (   X0 == none -> V = K, X = none
    ;   cpp_replace_ids(X0, Seen, X1), catch(ccl_const_eval(X1, V0), _, fail) -> V = V0, ( cpp_names_local(X0) -> X = int(V) ; X = X0 )   % ... a block's constant by its value, which the lowering's table has not (1.6.219)
    ;   cpp_replace_ids(X0, Seen, X1), cpp_ub_during(L, catch(( cpp_enum_ctx(Cx), cpp_expr(Cx, X1, X2), ( cpp_watched_value(X2, V0) -> true ; cpp_const_int(X2, V0) -> true ; cpp_eval_asked(X2), fail ) ), _, fail), Rd, U), ( cpp_ub_refused(U, L, [UbW]) -> fail ; Rd == yes ), ( integer(V0) ; V0 = big(_) ) -> V = V0, X = int(V)
    ;   nb_getval('$cpp_in_lib', yes) -> V = K, X = X0
    ;   ck_sub_term(Y, X0), nonvar(Y), Y = call(id('__builtin_offsetof'), YAs), catch(cpp_trait('__builtin_offsetof', YAs, _), YE, true), nonvar(YE), YE = error(not_lowered(YW), _) -> cpp_refuse(L, YW)   % (1.6.214)
    ;   nb_current('$cpp_eval_why', why(_, _, _)), cpp_eval_said(L, ENs) -> cpp_refuse(L, with_notes(enumerator_not_constant(MW), ENs))
    ;   cpp_refuse(L, enumerator_not_constant(MW)) ),
    ( W = scoped(Tag), \+ ( ccl_en_find('$t'(M), Tag0), Tag0 == Tag ) -> true ; ccl_en_add([M-V]) ),   % a scoped enumeration's name is no other's (1.6.214): `enum class K { u = f() + 7 };' in a namespace gave the file's u its value
    ( nonvar(X1) -> ccl_enum_litkind(X1, V) ; true ), ( integer(V) -> ccl_enum_lit(V, VE) ; VE = int(V) ), ccl_w_add(V, 1, K1), cpp_fold_enumerators(L, W, Es0, K1, [M-VE|Seen], Es).
cpp_fold_enumerators(L, W, [E|Es0], K, Seen, [E|Es]) :- cpp_fold_enumerators(L, W, Es0, K, Seen, Es).
%% ... held to the enumeration's fixed type where the read could not (1.6.214, ccl_enum_fit/3): a constexpr function's value, `enum A : unsigned char { a = f() };', and an instance's, `enum E : unsigned char { v = N };'
cpp_enum_fits(L, _, Es, Ns) :- nb_getval('$cpp_in_lib', no), Es = [enum_base(T)|_], catch(once(ccl_resolve_type(T, R)), _, fail), catch(ir_int_range(R, Lo, Hi), _, fail), catch(cpp_enum_walk(Es, 0, [], Ps), _, fail),
    member(enumerator(M, X), Es), ( Ns == all -> true ; memberchk(M, Ns) ), memberchk(M-V0, Ps), ( compound(V0), catch(ccl_const_eval(V0, V), _, fail) -> true ; V = V0 ), integer(V), ( V > Hi -> true ; V < Lo ), !, ir_type_aka(T, S), cpp_enum_line(M, L, L1), ( X == none -> W0 = enum_past(V, S) ; W0 = enum_narrowed(V, S) ), cpp_refuse(L1, W0).
cpp_enum_fits(_, _, _, _).
%% (the enumerator's own line, by the file's tokens)
cpp_enum_line(M, L, L1) :- ( nb_current('$ccl_src_file', F), catch(dr_file_tokens(F, Ts), _, fail), append(_, [tok(kw, enum, _)|R], Ts), once(( append(H, [tok(p, P, _)|B], R), memberchk(P, ['{', ';', '(']) )), P == '{', once(append(Bd, [tok(p, '}', _)|_], B)), append(_, [tok(id, M, L1)|N], Bd), ( N == [] -> true ; N = [tok(p, X, _)|_], memberchk(X, ['=', ',']) ), L1 >= L -> true ; L1 = L ).
%% ... AND A BLOCK'S AND A CLASS'S, WHERE A VALUE NAMES AN ENUMERATOR BEFORE IT THAT THE READ HAS NOT (1.6.214): the read leaves such a value to
%% the desugaring (ccl_enum_asked/2's `$enum_val'), and only a file's enumeration was asked again: `enum { t = four(), u = t + g(1) };' over
%% `constexpr int four()' and a `g' that is not constexpr, and `u = 8 / (t - 4)', were built in a block with u the value after t's, with no word
cpp_enum_deferred(S) :- ( S = declare(L, B) -> true ; S = declaration(L, _, B, _) ), nb_getval('$cpp_in_lib', no), cpp_enum_deferred_in(nested(B), _, Es), !, cpp_enum_deferred(L, Es).
cpp_enum_deferred(L, Es) :- cpp_enum_fixed_note(Es), cpp_fold_enumerators(L, scoped('$none'), Es, 0, [], _), !.   % (no name of the file's table)
cpp_enum_deferred(_, _).
cpp_enum_fixed_note(Es) :- ( memberchk(enum_base(_), Es) -> K = yes ; K = no ), nb_setval('$cpp_enum_fixed', K).
cpp_enum_deferred_in(M, N1, Es) :- ( M = nested(base(_, Ss)) ; M = member(base(_, Ss), _, _) ), is_list(Ss), member(S, Ss), compound(S), ( S = enum(_, Es) ; S = enum_class(_, Es) ), is_list(Es),
    append(Pre, [enumerator(N1, X)|_], Es), compound(X), ccl_named_in(id(N), X), memberchk(enumerator(N, _), Pre), cpp_enum_unfolded(Es, 0, []), !.
%% ... each value the enumeration's own (1.6.214): `enum class H { u = four() }; enum class M { u = four() + 1 };' had the last one's u for both, with no word, the
%% values of an enumeration that a walk had asked before standing as the table's
cpp_enum_values_own(Tag, Es) :- ( atom(Tag), Tag \== anon, catch(cpp_enum_walk(Es, 0, [], Pairs), _, fail) -> retractall('$cpp_enumv'(Tag, _, _)), cpp_enum_remember(Pairs, Tag), assertz('$cpp_enumv'(Tag, '$walked', 0)) ; true ).
%% A FREE FUNCTION IS DECLARED UNDER ITS RESOLVED RESULT TYPE (0.132), as an `auto' one has been since 0.100: the table
%% held the reader's `std::string &', a scoped name the inference resolved to the bare C struct, so `get(s).size()' over
%% `std::string &get(std::string &)' found no member, and `std::string t = take(s);' over `std::string &&take(...)' typed
%% the argument as nothing and took the `const char *' constructor
cpp_declare_resolved(Name, Ret0, Ret, Ps1, V) :- ( Ret \== Ret0, atom(Name) -> ccl_declare(Name, fn(Ret, Ps1, V)) ; true ).
cpp_vars(_, [], []).
cpp_vars(Ctx, [var(N0, fn(R0, Ps, V), I0)|Vs], [var(N, fn(R, Ps1, V), I)|Ws]) :- !, ( nonvar(I0), I0 = deleted(_) -> I = delete ; I = I0 ), cpp_type(R0, R), cpp_plain_params(Ps, Ps1),   % a reason the C passes never see (0.257)
    ( N0 = operator(Op), Ctx == none, \+ cpp_alloc_op(Op), Op \= conv(_), catch(cpp_free_operator(Op, Ps, F), _, fail), atom(F) -> cpp_fn_name(F, Ps, no, N) ; N = N0 ), cpp_vars(Ctx, Vs, Ws).   % A FREE OPERATOR'S DECLARATION BY ITS OPERATOR'S NAME (1.6.148): `bool operator==(const H &, const H &);' before its definition reached the lowering as `operator(==)' -- `not lowered yet: member_of_class(operator(==))'
cpp_vars(Ctx, [var(N, T0, I00)|Vs], [var(N, T, I1)|Ws]) :- cpp_type(T0, T1a), cpp_list_sans_empty(drop, T1a, I00, I), cpp_expr(Ctx, I, I10c), cpp_auto_early(T1a, I, I10c, T1), cpp_scalar_ctor(I10c, T1, I10b), cpp_direct_value(I, N, T1, I10b, I10), cpp_var_fits(N, T0, T1, I, I10, I11), cpp_set_value(I11, T1, I1),   % an aggregate's class items converted to its scalar members (cpp_init_convs, 0.168); an overload set chosen by the type (cpp_set_value/3, 0.181)
    ( cpp_has_auto(T1), I1 \== none -> ( T1 = base(DQ, [auto]), memberchk(decltype_auto, DQ), cpp_decltype_auto_of(I1, T) -> true ; cpp_auto_init_of(T1, I1, IT), IT \== unknown -> cpp_auto_deduce(T1, IT, T) ; cpp_refuse(0, auto(N)) ), ( atom(N), ccl_locals([]) -> ccl_gdeclare([N-T]), ccl_tables_changed ; true ) ; T = T1 ),   % a namespace-scope `auto' object, `inline constexpr auto twice = fn{};' ([dcl.spec.auto]: deduced from its initializer), where the lowering met `auto'
    cpp_vars(Ctx, Vs, Ws).
%% ... the initializer against the object's type
cpp_var_fits(_, _, T1, I, I10, _) :- cpp_record_scalar(T1, I, I10, W), !, cpp_refuse_prog(W).
cpp_var_fits(N, T0, T1, I, I10, I11) :- cpp_var_item_fits(N, T0, T1, I, I10),
    ( I10 = init([item(_, X10)]) -> cpp_narrow_direct(cpp_braced_narrow(I10, T1, X10)) ; true ), cpp_enum_written_call(T0, cpp_raw_items_call(I, cpp_init_convs(T1, I10, I11))).
cpp_var_item_fits(N, T0, T1, I, I10) :- ( cpp_direct_null_bool(I, T1) -> true ; cpp_value_init_braces(I) -> true ; cpp_scalar_item(I10, T1, I10s), cpp_enum_written_call(T0, ( I = init([item([], _)]), \+ cpp_copy_listed(N, item) -> cpp_enum_list_call(cpp_init_int_ptr(N, T1, I10s)) ; cpp_enum_raw_call(I, cpp_init_int_ptr(N, T1, I10s)) )) ).
%% ... a scalar for a class that has no constructor of it, `Q w = 3;' at file scope (1.6.214; [dcl.init.general]/16.6.3): it built, the value taken for the first member
cpp_record_scalar(T, I, I1, W) :- nb_getval('$cpp_in_lib', no), I \== none, I \= init(_), I \= ctor(_), I \= '$raw'(_), catch(cpp_rec_tag(T, C), _, fail), \+ cpp_lib_class(C), \+ catch(cpp_has_ctors(C), _, fail), \+ catch(cpp_class_ctor_any(C), _, fail),
    catch(( cpp_arg_type(I1, IT0), IT0 \== unknown, ccl_unref(IT0, IT), ccl_resolve_type(IT, IR), ( ccl_is_arith(IR) ; IR = ptr(_, _) ; IR = arr(_, _) ), cpp_arg_words(I1, A), ir_type_aka(T, B) ), _, fail), !,
    ( cpp_string_literal(I1, IL) -> true ; IL = IT ), ( catch(ir_conv_notes_of(I1, IL, T, Ns), _, fail) -> true ; Ns = [] ), cpp_noted(cpp_no_conversion(initializing, A, B), Ns, W).
%% ... AND A STATIC DATA MEMBER'S IS HELD TO ITS TYPE AS A NAMESPACE'S OBJECT'S IS (1.6.214; [class.static.data], [dcl.init]): `int *B::w = 3;' and `static inline int *w = 3;' built with no word
cpp_static_fits(L, C, Name, T0, T, I, I1) :- nb_getval('$cpp_in_lib', no), I \== none, atom(Name), !, cpp_at_line(L, cpp_in_class(C, ( cpp_scalar_ctor(I1, T, I2), ( I = init(_) -> cpp_var_item_fits(Name, T0, T, I, I2), cpp_static_items_fit(T, I2) ; cpp_var_fits(Name, T0, T, I, I2, _) ) ))).   % (a list's narrowing is cpp_static_narrows/4's)
cpp_static_fits(_, _, _, _, _, _, _).
cpp_static_items_fit(T, I) :- ( nb_current('$cpp_warns', Ws) -> true ; Ws = [] ), ( nb_current('$ir_fail_note', Nt) -> true ; Nt = none ), catch(( cpp_init_convs(T, I, _) -> true ; true ), E, true), nb_setval('$cpp_warns', Ws),
    ( nonvar(E), E = error(not_lowered(W), _), functor(W, F, _), sub_atom(F, _, _, 0, mismatch) -> throw(E) ; nb_setval('$ir_fail_note', Nt) ).   % ... an item that is no value of its place
%% ... AND AN `auto' UNDER A POINTER IS DEDUCED BEFORE THE INITIALIZER IS HELD TO THE TYPE (1.6.172; [dcl.type.auto.deduct]/4): `auto *p =
%% &g;', `const auto *p = &g;', `auto **pp = &gp;', `auto *const p = &g;', `auto *p = arr;' and `auto *p = f;' at namespace scope
%% were `cannot initialize a variable of type 'auto *' with an rvalue of type 'int *'' -- the fit was asked of the written type --
%% where a block's built; a function's name is its pointer first. The declarators of one `auto' that deduce two pointees are
%% clang++'s `'auto' deduced as 'int' in declaration of 'p' and deduced as 'double' in declaration of 'q'' (cpp_auto_ptrs_same/3); and so
%% are a plain declarator's and a pointer's, a reference's and a closure's (1.6.196: `auto a = k, *p = &d;' built), at file scope and in a
%% block (cpp_autos_same/2, asked once the declaration's pieces are made, 1.6.209), and a pointee of other qualifiers, `auto *p = &g, *q = &cg;'
cpp_auto_early(T1, I, Iw, T) :- T1 = ptr(_, _), cpp_has_auto(T1), I \== none, catch(ccl_type_of(Iw, IT0), _, fail), IT0 \== unknown,
    ( catch(ccl_resolve_type(IT0, fn(_, _, _)), _, fail) -> IT = ptr([], IT0) ; IT = IT0 ), catch(cpp_auto_deduce(T1, IT, T), _, fail), !.
cpp_auto_early(T1, _, _, T1).
cpp_auto_ptrs_same(L, Vs, Vs1) :- findall(N-A, ( nth1(K, Vs, var(N, T0, _)), atom(N), cpp_has_auto(T0), nth1(K, Vs1, var(_, T, _)), T \== none, cpp_auto_bound(T0, T, A) ), [N1-A1|Rest]),
    member(N2-A2, Rest), catch(ccl_type_canon(A1, K1), _, fail), catch(ccl_type_canon(A2, K2), _, fail), K1 \== K2, !,
    ck_c_type_text(A1, S1), ck_c_type_text(A2, S2), cpp_refuse(L, auto_differs(S1, N1, S2, N2)).
cpp_auto_ptrs_same(_, _, _).
cpp_auto_bound(base(Q0, [auto]), T, A) :- !, ( T =.. [F, Q1, X], memberchk(F, [base, ptr]) -> findall(Q, ( member(Q, Q1), \+ memberchk(Q, Q0) ), Qs), A =.. [F, Qs, X] ; A = T ).
cpp_auto_bound(ref(_, X0), ref(_, X), A) :- !, cpp_auto_bound(X0, X, A).
cpp_auto_bound(rref(_, X0), T, A) :- !, ( T = rref(_, X) -> cpp_auto_bound(X0, X, A) ; A = T ).
cpp_auto_bound(ptr(_, X0), ptr(_, X), A) :- cpp_auto_bound(X0, X, A).
cpp_autos_same(L, Vs) :- Vs = [_, _|_], nb_getval('$cpp_in_lib', no), member(var(_, T0, _), Vs), cpp_has_auto(T0), !,
    findall(var(N, T, none), ( member(var(N, _, _), Vs), ( atom(N), catch(ccl_declared(N, T), _, fail) -> true ; T = none ) ), Vs1), cpp_auto_ptrs_same(L, Vs, Vs1).
cpp_autos_same(_, _).
%% ... a global's one item in parentheses or braces, of a scalar type, is the value that the rule asks (1.6.106): `U g(7);' and
%% `U g{7};' reached the lowering's `not lowered yet: global_init(ctor([int(7)]))'
cpp_scalar_item(I, T, X) :- ( I = ctor([X0]) ; I = init([item([], X0)]) ), catch(cpp_braced_scalar_type(T), _, fail), !, X = X0.
cpp_scalar_item(I, _, I).
%% ... and a global of a scalar type given its item in parentheses holds the item (1.6.106): `U g(two);' of an enumeration, which
%% the reader cannot tell from a function's declaration by its type's name, was `not lowered yet: global_init(ctor([id(two)]))'
cpp_scalar_ctor(ctor([init([_|_])]), T, _) :- cpp_paren_list_scalar(T).
cpp_scalar_ctor(ctor([X]), T, X) :- catch(cpp_braced_scalar_type(T), _, fail), !.
cpp_scalar_ctor(I, _, I).
%% ... a class's value among them by its conversion function, an explicit one's too (1.6.214, cpp_value_from/4): `constexpr int c(s);' and `int g{s};' at file scope
%% over `explicit operator int() const' were `no viable conversion from 'const S' to 'const int''; a braced one's result is asked its narrowing
cpp_direct_value(I, N, T, X, X1) :- nb_getval('$cpp_in_lib', no), nonvar(X), ( I = ctor([_]), X1 = X9, X0 = X ; I = init([item([], _)]), X = init([item([], X0)]), \+ cpp_copy_listed(N, item), X1 = init([item([], X9)]) ), X0 \= init(_),
    catch(( cpp_braced_scalar_type(T), cpp_value_other(T, X0, _) ), _, fail), !, cpp_value_from(direct, T, X0, X9).
cpp_direct_value(_, _, _, X, X).
%% AN OVERLOAD SET NAMED BY A NAMESPACE-SCOPE OBJECT'S INITIALIZER IS CHOSEN BY THE OBJECT'S TYPE ([over.over]; 0.181), as
%% a local's is (cpp_conv_to/3): `int (*pm)(int) = m;' beside a defined `int m(long)' was refused, `global_init(id(m))',
%% and beside a DECLARED one (cpp_fn_overloaded/1's third clause) it named the declaration
cpp_set_value(E0, T, E) :- ( E0 = id(F) ; E0 = addr(id(F)) ), atom(F), cpp_fn_valset(F), cpp_conv_to(E0, T, E), E \== E0, \+ cpp_set_ret_other(E, T), !.
cpp_set_value(E0, T, E) :- ( E0 = id(F) ; E0 = addr(id(F)) ), atom(F), cpp_fn_template_ref(id(F), _), cpp_conv_to(E0, T, E), E \== E0, !.   % a function template's name (1.6.214)
cpp_set_value(E0, T, E) :- ( E0 = scoped(_, F) ; E0 = addr(scoped(_, F)) ), atom(F), cpp_conv_to(E0, T, E), E \== E0, !.   % a namespace's set (1.6.39)
cpp_set_value(E0, T, E) :- ( E0 = '$staticfn'(_, _) ; E0 = '$memaddr'(_, _) ), cpp_conv_to(E0, T, E), E \== E0, !.   % a class's static functions of one name, at file scope (1.6.214)
cpp_set_value(E, T, _) :- nb_getval('$cpp_in_lib', no), cpp_overload_marker(E), cpp_set_misfit(E, T, W), !, cpp_refuse_stmt(W).
cpp_set_value(E, _, E).
%% ... and one of which no function is of the target's type is refused with a note of each ([over.over]/1; 1.6.214): `void (*v)(char) = g;' was `use of
%% undeclared identifier 'g'', and `double (*p)(int) = h;' over `template <class T> T h(T)' `cannot initialize ...'
cpp_set_ret_other(E, T) :- nb_getval('$cpp_in_lib', no), ( E = addr(id(N)) -> true ; E = id(N) ), cpp_fn_target(T, fn(R, _, V)), catch(ccl_declared(N, fn(R1, _, V1)), _, fail), ( \+ cpp_has_auto(R1), \+ cpp_same_type(R, R1) -> true ; cpp_fn_nx(V), \+ cpp_fn_nx(V1), \+ cpp_nx_source(E) ), !.   % the function that the parameters choose gives another type, or is not noexcept where the target is
cpp_set_nx_key(N) :- nb_current('$ccl_nxkeys', Ks), catch(ccl_declared(N, fn(_, Ps, _)), _, fail), findall(T, ( member(P, Ps), cpp_param_type_of(P, T) ), Ts), ( catch('$cpp_ita'(F, _, N), _, fail) -> true ; F = N ), cpp_bare_name(F, B), member(k(B, Ts, _), Ks), !.   % one whose prototype said noexcept
cpp_set_misfit(E, T, _) :- ( E = addr(E1) -> true ; E1 = E ), nonvar(E1), E1 = id(F), atom(F), cpp_fn_target(T, fn(_, Ps1, V1)), cpp_params_key(Ps1, K), cpp_fn_of_target(F, K, V1, Ps, Vt, D), cpp_fn_name_va(F, Ps, Vt, D, F), \+ cpp_set_ret_other(id(F), T), !, fail.   % the file's own function of a set that a using-directive joins (1.6.214): its chosen name is the name written, `int (*g)(int) = h;'
cpp_set_misfit(E, T, W) :- ( E = addr(E1) -> true ; E1 = E ), nonvar(E1), ( E1 = '$staticfn'(C, N), K = static, cpp_fn_target(T, X) ; E1 = '$memaddr'(C, N), K = member, cpp_type_or_self(T, T1), catch(once(ccl_resolve_type(T1, memptr(_, _, X))), _, fail) ), !,   % a class's static functions or member functions of one name, a template among them (1.6.214)
    ( catch(once(ccl_resolve_type(X, X2)), _, fail) -> true ; X2 = X ), ( catch(ir_desugar(X2, X1), _, fail) -> true ; X1 = X2 ), ir_type_text(X1, TS), findall(L-n(in(C, L), [S]), cpp_class_set_note(C, N, K, X1, L, S), Ns0), keysort(Ns0, Ns1), findall(Nt, member(_-Nt, Ns1), Ns), cpp_noted(overload_address(N, TS), Ns, W).
cpp_set_misfit(E, T, W) :- nonvar(T), \+ cpp_has_auto(T), catch(once(ccl_resolve_type(T, R)), _, fail), \+ cpp_class_of_type(T, _), \+ R = arr(_, _), \+ R = base(_, [struct(_, _)]), \+ R = base(_, [union(_, _)]),
    ( cpp_fn_target(T, X) -> true ; R = ptr(_, X) -> true ; R = ref(_, X) -> true ; R = rref(_, X) -> true ; X = R ), ( E = addr(E1) -> true ; E1 = E ), ( E1 = id(F) ; E1 = scoped(P, F0), ( cpp_ns_key(P, F0, F) -> true ; F = F0 ) ), !,
    ( catch(once(ccl_resolve_type(X, X2)), _, fail) -> true ; X2 = X ), ( catch(ir_desugar(X2, X1), _, fail) -> true ; X1 = X2 ), ir_type_text(X1, TS), cpp_set_notes(F, X1, Ns), cpp_noted(overload_address(F, TS), Ns, W).   % the wanted type is clang's canonical one, with no typedef's name
%% whether a set, named bare, by its address or by a path, has a function of a target's type, asked of an argument before one is chosen (1.6.214)
cpp_set_takes(E0, T) :- ( E0 = addr(E) -> true ; E = E0 ), nonvar(E), ( E = '$staticfn'(_, _) ; E = '$memaddr'(_, _) ), !, catch(cpp_conv_to(E, T, E1), error(not_lowered(_), _), fail), E1 \== E.   % a class's static functions or member functions of one name
cpp_set_takes(E, T) :- cpp_set_name(E, F), ( cpp_set_takes_(F, T) -> true ; nb_getval('$cpp_in_lib', no), catch('$cpp_using_join'(F, F1), _, fail), cpp_set_takes_(F1, T) ), !.   % ... or a joined set's part (1.6.214)
cpp_set_takes_(F, T) :- cpp_fn_target(T, FnT), ( cpp_fn_template(F), cpp_target_deduces(F, FnT) -> true ; FnT = fn(R, Ps, V), cpp_params_key(Ps, K), cpp_fn_of_target(F, K, V, Ps1, Vt, D), \+ ( cpp_fn_name_va(F, Ps1, Vt, D, N), ( '$cpp_fn'(F, _, Ps1, D, decl(R1, _)) -> true ; catch(ccl_declared(N, fn(R1, _, _)), _, fail) ), \+ cpp_has_auto(R1), \+ cpp_same_type(R, R1) ) -> true ; cpp_set_c_fits(F, FnT) ), !.
cpp_set_arg_misfit(PT, A) :- compound(A), nb_getval('$cpp_in_lib', no), ( cpp_fn_set_src(A) -> true ; cpp_overload_marker(A) ), ccl_unref(PT, PT1), \+ cpp_class_of_type(PT1, _), \+ cpp_set_takes(A, PT), !.
cpp_set_name(addr(E), F) :- !, cpp_set_name(E, F).
cpp_set_name(id(F0), F) :- atom(F0), ( cpp_using_key(F0, F) ; F = F0 ).
cpp_set_name(scoped(P, F0), F) :- atom(F0), ( cpp_ns_key(P, F0, F) -> true ; F = F0 ).
%% ... but the function of C linkage beside the set, whose own name is its symbol: `size_t (*p)(const char *) = strlen;' beside the program's `strlen(const S &)'
cpp_set_c_fits(F, fn(R, Ts, V)) :- catch(cpp_c_decl(F, Ps, V1), _, fail), is_list(Ts), is_list(Ps), length(Ts, K), length(Ps, K), ( ck_c_variadic(V) -> ck_c_variadic(V1) ; \+ ck_c_variadic(V1) ),
    \+ ( nth1(I, Ts, A0), nth1(I, Ps, B0), cpp_param_type_of(A0, A), cpp_param_type_of(B0, B), \+ cpp_same_type(A, B) ), \+ ( catch(ccl_declared(F, fn(R1, _, _)), _, fail), \+ cpp_same_type(R, R1) ), !.
cpp_set_notes(F, X, Ns) :- findall(c(K0, L, Ps, V), cpp_set_cand(F, K0, L, Ps, V), Cs0), cpp_so_set(Cs0, Cs1), findall(n(fn(K0, L), [N]), ( member(c(K0, L, Ps, V), Cs1), cpp_set_note(K0, X, Ps, V, N) ), Ns3), partition(cpp_set_clib_note, Ns3, NsC, NsP), append(NsP, NsC, Ns1),   % a library header's last, at its line there (dr_note_clib/4)
    cpp_set_tmpl_notes(F, X, Ns2), append(Ns1, Ns2, Ns).
cpp_set_clib_note(n(fn(F, L), _)) :- catch(cpp_c_decl(F, Ps, _), _, fail), cpp_fn_cand(F, L, Ps, _), !.
cpp_set_note(F, fn(R, Ts0, V), Ps0, V1, N) :- !, cpp_set_note_ps(Ts0, Ts), cpp_set_note_ps(Ps0, Ps), length(Ts, K), length(Ps, K1),
    (   K1 =\= K -> atomic_list_concat(['candidate function has different number of parameters (expected ', K, ' but has ', K1, ')'], N)
    ;   nth1(I, Ts, P1), nth1(I, Ps, P2), cpp_param_type_of(P1, A), cpp_param_type_of(P2, B), \+ cpp_same_type(A, B) -> cpp_ordinal(I, O), ir_type_aka(A, AS), ir_type_aka(B, BS), atomic_list_concat(['candidate function has type mismatch at ', O, ' parameter (expected ''', AS, ''' but has ''', BS, ''')'], N)
    ;   catch(cpp_params_key(Ps0, PK), _, fail), catch(ccl_tab_member('$ccl_gscope', F, fn(R1, Ps9, V1)), _, fail), ( Ps9 == Ps0 -> true ; catch(cpp_params_key(Ps9, PK9), _, fail), PK9 == PK ), \+ cpp_same_type(R, R1) ->   % (by its parameters' key, 1.6.300)
        ir_type_aka(R, RS), ir_type_aka(R1, RS1), atomic_list_concat(['candidate function has different return type (''', RS, ''' expected but has ''', RS1, ''')'], N)
    ;   V1 \== V -> N = 'candidate function has different exception specification' ; N = 'candidate function' ).
cpp_set_note(_, _, _, _, 'candidate function').
%% ... a parameter's type that a path names, as it is resolved (1.6.296): the words of `const c::U &' stopped the build, `type_error(text, ref(...))'
cpp_set_note_ps(Ps0, Ps) :- findall(P, ( member(P0, Ps0), ( cpp_param_type_of(P0, T0), catch(cpp_type(T0, T), _, fail) -> P = param(T, anon) ; P = P0 ) ), Ps).
cpp_class_set_note(C, N, K, X, L, S) :- cpp_class(C, cls(_, _, Ms, _, _, _)), member(method(L, Qs, R0, N, Ps0, V, _), Ms), integer(L), L > 0, ( memberchk(static, Qs) -> K == static ; K == member ), catch(cpp_in_class(C, ( cpp_plain_params(Ps0, Ps), cpp_type_or_self(R0, R1) )), _, fail),
    cpp_set_note('$none', X, Ps, V, S0), ( memberchk(S0, ['candidate function', 'candidate function has different exception specification']), K == member, X = fn(_, _, XV), cpp_fn_q(XV, _, XQs), cpp_note_cv(XQs, W1), cpp_note_cv(Qs, W2), W1 \== W2 -> atomic_list_concat(['candidate function has different qualifiers (expected ', W1, ' but found ', W2, ')'], S)   % (1.6.223)
    ; S0 == 'candidate function', X = fn(R, _, _), \+ cpp_same_type(R, R1) -> ir_type_aka(R, RS), ir_type_aka(R1, RS1), atomic_list_concat(['candidate function has different return type (''', RS, ''' expected but has ''', RS1, ''')'], S) ; S = S0 ).
cpp_class_set_note(C, N, K, X, L, S) :- '$cpp_mt'(C, N, TPs, method(L, Qs, R, _, Ps, V0, _)), integer(L), ( cpp_va_eq(V0, true) -> V = true ; V = false ), L > 0, ( memberchk(static, Qs) -> K == static ; K == member ), catch(cpp_in_class(C, cpp_target_why(TPs, fn(R, Ps, V), X, _, T)), _, fail), atomic_list_concat(['candidate template ignored: '|T], S).
cpp_note_cv(Qs, W) :- findall(Q, ( member(Q, [const, volatile]), memberchk(Q, Qs) ), Vs), ( Vs == [] -> W = unqualified ; atomic_list_concat(Vs, ' ', W0), atomic_list_concat(['''', W0, ''''], W) ).
%% ... WHY EACH TEMPLATE OF THE SET IS NONE FOR THE TARGET (1.6.214, by clang's match of the whole types since 1.6.300; [temp.deduct.type]): the result's types are matched before the parameters', each until one
%% misfits, and the count last; the notes stand as clang's sort leaves them, by the kind of the failure and, of one kind, by their lines (CompareTemplateSpecCandidatesForDisplay)
cpp_set_tmpl_notes(F, X, Ns) :- findall(c(K, L, tmpl, no), ( ( cpp_uj_keys(F, Ks) -> member(K, Ks) ; K = F ), catch('$cpp_tmpl'(K, _, I), _, fail), cpp_fn_item(I, function(L, _, _, _, _, _, _)), integer(L) ), Cs0), cpp_set_once(Cs0, [], Cs1), cpp_so_set(Cs1, Cs),
    findall(w(Kd, L1)-n(fn(K1, L1), ['candidate template ignored: '|T]), ( member(c(K1, L1, _, _), Cs), once(( catch('$cpp_tmpl'(K1, TPs, I1), _, fail), cpp_fn_item(I1, function(L1, _, R, _, Ps, V, _)), catch(cpp_target_why(TPs, fn(R, Ps, V), X, Kd, T), _, fail) )) ), Ws), cpp_target_sorted(Ws, [], Ns).
cpp_set_once([], _, []).
cpp_set_once([C|Cs], Seen, Ds) :- ( memberchk(C, Seen) -> Ds = Ds1 ; Ds = [C|Ds1] ), cpp_set_once(Cs, [C|Seen], Ds1).
cpp_target_sorted([], Done, Ns) :- reverse(Done, Ds), findall(N, member(_-N, Ds), Ns).
cpp_target_sorted([W|Ws], Done, Ns) :- ( last(Done, F), cpp_target_less(W, F) -> append(Done, [W], Done1) ; cpp_target_put(Done, W, Done1) ), cpp_target_sorted(Ws, Done1, Ns).   % (an insertion sort's, whose comparison is no order)
cpp_target_put([D|Ds], W, [D|Ds1]) :- cpp_target_less(W, D), !, cpp_target_put(Ds, W, Ds1).
cpp_target_put(Ds, W, [W|Ds]).
cpp_target_less(w(K1, L1)-_, w(K2, L2)-_) :- ( K1 == K2 -> L1 < L2 ; cpp_target_rank(K1, R1), cpp_target_rank(K2, R2), R1 < R2 ).
cpp_target_rank(K, R) :- ( K == none -> R = 1 ; memberchk(K, [conflict, under]) -> R = 2 ; R = 3 ).
cpp_target_why(TPs, P, X, Kd, T) :- cpp_tw(P, X, TPs, top, [], B, R), ( var(R) -> member(tparam(K, N, none), TPs), K \== pack, atom(N), \+ memberchk(N-_, B), !, Kd = none, T = ['couldn''t infer template argument ''', N, ''''] ; cpp_tw_words(R, Kd, T) ).
cpp_tw_words(misc, misc, ['failed template argument deduction']).
cpp_tw_words(shape(P, A), shape, ['could not match ''', S1, ''' against ''', S2, '''']) :- cpp_tw_text(P, S1), cpp_tw_text(A, S2).
cpp_tw_words(conflict(N, X, Y), conflict, ['deduced conflicting types for parameter ''', N, ''' (''', S1, ''' vs. ''', S2, ''')']) :- cpp_tw_text(X, S1), cpp_tw_text(Y, S2).
cpp_tw_words(values(N, X, Y), conflict, ['deduced conflicting values for parameter ''', N, ''' (', X, ' vs. ', Y, ')']).
cpp_tw_words(under(N, P, A), under, ['cannot deduce a type for ''', N, ''' that would make ''', S1, ''' equal ''', S2, '''']) :- cpp_tw_text(P, S1), cpp_tw_text(A, S2).
cpp_tw_text(T, S) :- ( atom(T) -> S = T ; cpp_rc_pattern_text(T, S0), atom(S0) -> S = S0 ; ir_type_aka(T, S) ).
%% ... P the template's type, A the target's; W top of a parameter's own type; R unbound where the two match
cpp_tw(P0, A, TPs, W, B0, B, R) :- ( W == param -> cpp_rc_unqual_top(P0, P) ; P = P0 ), cpp_tw_(P, A, TPs, W, B0, B, R), !.
cpp_tw(_, _, _, _, B, B, _).
cpp_tw_(base(Q, [typedef(N)]), A, TPs, _, B0, B, R) :- atom(N), memberchk(tparam(type, N, _), TPs), !, ( cpp_target_shed(Q, A, Z) -> ( memberchk(N-X, B0) -> B = B0, ( cpp_same_type(X, Z) -> true ; R = conflict(N, X, Z) ) ; B = [N-Z|B0] ) ; B = B0, R = under(N, base(Q, [typedef(N)]), A) ).
cpp_tw_(rref(_, base([], [typedef(N)])), A, TPs, param, B0, B, R) :- atom(N), memberchk(tparam(type, N, _), TPs), once(ccl_resolve_type(A, RA)), RA = ref(_, _), !, cpp_tw_(base([], [typedef(N)]), A, TPs, in, B0, B, R).
cpp_tw_(P, _, TPs, _, B, B, _) :- ck_sub_term(X, P), nonvar(X), X = scoped(Pt, _), is_list(Pt), cpp_path_dependent(Pt, TPs), !.   % a non-deduced context
cpp_tw_(P, A, TPs, _, B, B, R) :- \+ cpp_rc_names_param_any(P, TPs), !, ( cpp_same_type(P, A) -> true ; R = shape(P, A) ).
cpp_tw_(P, A, TPs, W, B0, B, R) :- ( P = ptr(_, P1), Y = ptr(_, A1) ; P = ref(_, P1), Y = ref(_, A1) ; P = rref(_, P1), Y = rref(_, A1) ), !, ( once(ccl_resolve_type(A, Y)), \+ ( W \== param, P = ptr(QP, _), Y = ptr(QA, _), \+ cpp_tw_quals(QP, QA) ) -> cpp_tw(P1, A1, TPs, in, B0, B, R) ; B = B0, R = shape(P, A) ).
cpp_tw_(arr(N, P1), A, TPs, _, B0, B, R) :- !, ( once(ccl_resolve_type(A, arr(M, A1))), \+ ( catch(ccl_const_eval(N, KN), _, fail), \+ ( catch(ccl_const_eval(M, KM), _, fail), KM == KN ) ) -> cpp_tw(P1, A1, TPs, in, B0, B1, R), ( nonvar(R) -> B = B1 ; N = id(V), memberchk(tparam(_, V, _), TPs), catch(ccl_const_eval(M, K), _, fail) -> ( memberchk(V-K0, B1) -> B = B1, ( K0 == K -> true ; R = values(V, K0, K) ) ; B = [V-K|B1] ) ; B = B1 ) ; B = B0, R = shape(arr(N, P1), A) ).
cpp_tw_(fn(R1, Ps1, V1), A, TPs, W, B0, B, R) :- !, ( once(ccl_resolve_type(A, fn(R2, Ps2, V2))), ( cpp_va_eq(V1, true) -> cpp_va_eq(V2, true) ; \+ cpp_va_eq(V2, true) ) -> ( W == top, cpp_has_auto(R1) -> B1 = B0 ; cpp_tw(R1, R2, TPs, in, B0, B1, R) ), ( nonvar(R) -> B = B1 ; cpp_tw_params(Ps1, Ps2, TPs, B1, B, R) ) ; B = B0, R = shape(fn(R1, Ps1, V1), A) ).
cpp_tw_(base(Q, [typedef(tmpl(C, As))]), A, TPs, _, B0, B, R) :- atom(C), \+ memberchk(tparam(_, C, _), TPs), \+ cpp_alias_template(C), \+ member(pack(_), As), !,
    ( cpp_instance_of(A, C1, Ys) -> ( C1 == C, length(As, K), length(Ys, K) -> cpp_tw_args(As, Ys, TPs, B0, B, R) ; B = B0, cpp_rc_bare(C, S1), cpp_rc_bare(C1, S2), R = shape(S1, S2) ) ; B = B0, R = shape(base(Q, [typedef(tmpl(C, As))]), A) ).
cpp_tw_params([], [], _, B, B, _).
cpp_tw_params([], [_|_], _, B, B, misc).
cpp_tw_params([P|Ps], Qs, TPs, B0, B, R) :- cpp_param_type_of(P, T), ( T = pack(PT) -> B = B0, findall(T1, ( member(T0, TPs), ( T0 = tparam(pack, N, D) -> T1 = tparam(type, N, D) ; T1 = T0 ) ), TPs1), ( member(Q, Qs), cpp_param_type_of(Q, U), cpp_tw(PT, U, TPs1, param, [], _, R), nonvar(R) -> true ; true ) ; Qs = [Q|Qs1] -> cpp_param_type_of(Q, U), cpp_tw(T, U, TPs, param, B0, B1, R), ( nonvar(R) -> B = B1 ; cpp_tw_params(Ps, Qs1, TPs, B1, B, R) ) ; B = B0, R = misc ).
cpp_tw_quals(QP, QA) :- findall(Q, ( member(Q, [const, volatile]), is_list(QP), memberchk(Q, QP) ), Q1), findall(Q, ( member(Q, [const, volatile]), is_list(QA), memberchk(Q, QA) ), Q2), Q1 == Q2.
cpp_tw_args([], [], _, B, B, _).
cpp_tw_args([P|Ps], [A|As], TPs, B0, B, R) :- ( cpp_is_type(P), cpp_is_type(A) -> cpp_tw(P, A, TPs, in, B0, B1, R) ; B1 = B0 ), ( nonvar(R) -> B = B1 ; cpp_tw_args(Ps, As, TPs, B1, B, R) ).
%% an overload set's name where nothing chooses among its functions, `g;', `!g', `g + 1' and `auto x = 1 ? g : f;' ([over.over]/1; 1.6.214)
cpp_set_unresolved(F, W) :- atom(F), \+ cpp_local(F), ( cpp_fn_valset(F) ; cpp_fn_template(F) ), !, ( nb_current('$ir_line', IL), integer(IL), IL > 0 -> nb_setval('$cpp_line', IL) ; true ),   % the lowering's line, for the declarations before it (cpp_fn_cand/4)
    findall(c(K, L, Ps, V), cpp_set_cand(F, K, L, Ps, V), Cs1), findall(L-c(K, L, tmpl, no), ( ( cpp_uj_keys(F, Ks) -> member(K, Ks) ; K = F ), catch('$cpp_tmpl'(K, _, I), _, fail), cpp_fn_item(I, function(L, _, _, _, _, _, _)), integer(L) ), Ts0),
    ( Ts0 == [] -> Cs = Cs1 ; findall(L1-C1, ( member(C1, Cs1), C1 = c(_, L1, _, _) ), Cs2), append(Cs2, Ts0, Cs3), keysort(Cs3, Cs4), findall(C4, member(_-C4, Cs4), Cs) ),   % ... and its templates
    cpp_so_set(Cs, Ds), findall(n(fn(K, L), ['possible target for call']), member(c(K, L, _, _), Ds), Ns), Ns \== [], cpp_noted(overload_unresolved, Ns, W).
%% ... each function of the set, by its own key where two using-declarations brought it (1.6.214)
cpp_set_cand(F, K, L, Ps, V) :- ( cpp_uj_keys(F, Ks) -> member(K, Ks) ; K = F ), cpp_fn_cand(K, L, Ps, V).
%% ... a class's functions of one name (1.6.214)
cpp_class_unresolved(C, N, W) :- findall(L-n(in(C, L), ['possible target for call']), ( cpp_class(C, cls(_, _, Ms, _, _, _)), member(method(L, _, _, N, _, _, _), Ms) ; catch('$cpp_mt'(C, N, _, method(L, _, _, _, _, _, _)), _, fail) ), Ks), keysort(Ks, Ks1), findall(X, member(_-X, Ks1), Ns), cpp_noted(overload_unresolved, Ns, W).
%% ... in the lowering, where the set's functions are declared alone and its name is the first one's: `p == g', `g + 1'. A chosen function has its own symbol
cpp_set_bare(F, W) :- '$cpp_fn_at'(F, _, _, _, _), \+ cpp_c_any(F), cpp_fn_valset(F), \+ '$cpp_ita_sym'(F, _), cpp_set_unresolved(F, W).
%% ... the items of a static data member's list, defined out of its class (1.6.214)
cpp_set_items(init(Items), T, I) :- nb_getval('$cpp_in_lib', no), cpp_set_in_items(Items), !, nb_setval('$cpp_raw_items', none), cpp_init_convs(T, init(Items), I).
cpp_set_items(I, _, I).
%% ... or a class's value that its own conversion function converts to the member's type (1.6.214; [over.match.copy]): `Q{c, 2}', `return {c, 7};', `q = {c, 4};' and
%% `new Q{c, 3}' of a plain struct whose first member is a struct that c converts to were `no viable conversion from 'Cv' to 'R''
cpp_list_converts(init(Items)) :- nb_getval('$cpp_in_lib', no), member(item(_, V), Items), ( V = init(_) -> cpp_list_converts(V) ; catch(cpp_class_of_type_of(V, D), _, fail), cpp_converts_out(D) ), !.
cpp_set_in_items(Items) :- member(item(_, V), Items), ( V = init(Is) -> cpp_set_in_items(Is) ; cpp_overload_marker(V) -> true ; cpp_closure_item(V) ), !.
%% ... and a closure, which a member that is a pointer to a function takes by its conversion (1.6.214): `new N{ [](void *p) { ... }, k }' was `no viable conversion', and any value of a class
%% that a conversion function makes a scalar, `new R{ c, c }'
cpp_closure_item(V) :- compound(V), functor(V, F, _), memberchk(F, [id, compound_lit, stmt_expr, call, member, arrow, deref, index]), catch(cpp_class_of_type_of(V, C), _, fail), atom(C), ( catch('$cpp_closure_made'(C, _), _, fail) -> true ; catch(cpp_conv_any(C, scalar), _, fail) ), !.
%% ... AND THE ONE VALUE OF A DECLARATION, as it was read (1.6.214; [over.over]/1.1): `FP p{g};', `FP p(g);' and `int (&r)(int) = h;', where the checks of a
%% pointer's and of a reference's initializer had asked the set's or the template's own type
cpp_set_vars(Vs0, Vs) :- nb_getval('$cpp_in_lib', no), member(var(_, _, I0), Vs0), cpp_set_one(I0, _, _), !, cpp_set_vars_(Vs0, Vs), Vs \== Vs0.
cpp_set_vars_([], []).
cpp_set_vars_([var(N, T0, I0)|Vs], [var(N, T0, I)|Ws]) :- cpp_set_one(I0, X0, X), catch(cpp_type(T0, T), _, fail), cpp_set_value(X0, T, X), X \== X0, !, ( T = ref(_, _), X = addr(X1) -> I = X1 ; I0 = X0 -> I = X ; I0 = init(_) -> I = init([item([], X)]) ; I = ctor([X]) ), cpp_set_vars_(Vs, Ws).
cpp_set_vars_([V|Vs], [V|Ws]) :- cpp_set_vars_(Vs, Ws).
cpp_set_one(I0, X0, _) :- nonvar(I0), ( I0 = init([item(D, X0)]), ( D == [] ; D == none ) ; I0 = ctor([X0]) ; I0 \= init(_), I0 \= ctor(_), X0 = I0 ), !, nonvar(X0), cpp_overload_marker(X0).
%% the static members: declared with the class, defined out of it (Counter::made, above) -- except one initialized in
%% the class (`static constexpr bool value = __v;', integral_constant's), which is its own definition, linkonce as the
%% class's functions are, since every unit that has the class has it
cpp_static_decls(_, _, [], []).
cpp_static_decls(L, C, [N-T0|Ss], Ds) :- nb_setval('$cpp_static_refused', []), cpp_with_gvar(gv(smem(C, N), inline), cpp_static_decl(L, C, N, T0, D)), nb_getval('$cpp_static_refused', Rs), append(Rs, [D|Ds1], Ds), cpp_static_decls(L, C, Ss, Ds1).   % its initializer's closures named under it (0.236): `N1K2siMUllE_E'
cpp_static_decl(L0, C, N, T0, D) :- cpp_static_name(C, N, Name), cpp_resolved_type(T0, T1), cpp_static_auto(C, N, T1, T2), cpp_static_sized(C, N, Name, T2, T),
    ( cpp_static_inst_note(C, N, Name, T0, IL) -> L = IL, Inst = yes ; L = L0, Inst = no ),
    ( cpp_sinit(C, N, E), ( catch('$cpp_dmi_line'(C, N, ML), _, fail) -> true ; catch(( '$cpp_inst'(C, inst(TN, _)), '$cpp_sdef_line'(TN, N, ML) ), _, fail) -> true ; ML = L ) -> cpp_static_enum_check(ML, T0, Name, T, E, E), cpp_static_inst_cx(Inst, C, N, ML, T0, E), ( nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), cpp_is_lazy(C), cpp_in_class(C, catch(cpp_unevaluated(cpp_expr(C, E, E1)), _, fail)) -> cpp_static_fits(ML, C, Name, T0, T, E, E1) ; true ), cpp_static_narrow(ML, C, T, E), ( Inst == yes -> cpp_static_inst_warn(Name, ML, T0, E) ; cpp_static_conv_warn(ML, T0, E) ) ; true ),   % a literal for its enumeration (1.6.121); its constant's conversion (1.6.122)
    (   cpp_il_written(T), \+ cpp_lib_class(C), cpp_sinit(C, N, init([I9|Is9])), cpp_class_of_type(T, C9) -> ( catch('$cpp_sinline'(C, N), _, fail) -> B9 = T ; B9 = base([constexpr, const], [int]) ), cpp_in_class(C, ( cpp_il_array(file, L, B9, C9, [I9|Is9], As9, Ds9), cpp_fold_ctor_init(N, T, C9, ctor(As9), I0) )), nb_setval('$cpp_static_refused', Ds9), D = declaration(L, linkonce, T, [var(Name, T, I0)])   % `static constexpr std::initializer_list<int> u = {8, 9};' (1.6.214, cpp_il_array/7)
    ;   cpp_static_reference(L, C, N, Name, T, D) -> true
    ;   cpp_static_memptr(C, N, T, V) -> D = declaration(L, linkonce, T, [var(Name, T, V)])   % a pointer to member, `&A::f' (1.6.214); a data member's at 0 was a null one
    ;   cpp_static_const(C, N, V) -> D = declaration(L, linkonce, T, [var(Name, T, V)])
    ;   cpp_static_scalar_const(C, N, T, V) -> D = declaration(L, linkonce, T, [var(Name, T, V)])
    ;   cpp_static_elem_items(C, N, T, I0), cpp_static_elems(L, linkonce, T, C, Name, T, I0, Out), append(_, [D], Out) -> true   % an array of a class with constructors, of an instance or inline (1.6.214)
    ;   \+ cpp_ctor_class_type(T), \+ ( \+ cpp_lib_class(C), cpp_sinit_one(C, N, _), cpp_static_scalar_type(T) ), cpp_static_aggregate(C, N, I) -> D = declaration(L, linkonce, T, [var(Name, T, I)]), ( catch(cpp_class_of_type(T, TC0), _, fail), \+ cpp_lib_class(TC0) -> cpp_static_dtor_reg(Name, T) ; true )   % the program's class with a destructor is destroyed at exit, once (1.6.172): `static inline Dt si = {21};'; never a class with constructors (0.112): `static constexpr basic_string_view<_CharT> __true{"true"}' is the constructor's, and as an aggregate its pointer took the literal and its size 0 -- std::format printed `true' as nothing
    ;   \+ cpp_ctor_class_type(T), cpp_static_temp_items(C, N, T, EA), once(catch(cpp_in_class(C, ( cpp_init_expr(EA, IA), cpp_fold_items(IA, I) )), error(not_lowered(_), _), fail)), \+ cpp_has_call(I) -> D = declaration(L, linkonce, T, [var(Name, T, I)]), ( catch(cpp_class_of_type(T, TC0), _, fail), \+ cpp_lib_class(TC0) -> cpp_static_dtor_reg(Name, T) ; true )
    ;   \+ cpp_ctor_class_type(T), cpp_static_agg_call(C, N, T, I) -> D = declaration(L, linkonce, T, [var(Name, T, I)])   % an aggregate from a call of its class's own constexpr function (0.201, below)
    ;   \+ cpp_ctor_class_type(T), cpp_static_copied(C, N, T, I) -> D = declaration(L, linkonce, T, [var(Name, T, I)]), cpp_static_dtor_reg(Name, T)
    ;   cpp_static_constructed(C, N, T, I) -> D = declaration(L, linkonce, T, [var(Name, T, I)]), cpp_static_dtor_reg(Name, T)
    ;   cpp_sinit(C, N, _), cpp_class_of_type(T, TC), cpp_empty_class(TC), ( cpp_lib_class(C) -> true ; cpp_lib_class(TC) -> true ; \+ cpp_has_ctors(TC) ) -> D = declaration(L, linkonce, T, [var(Name, T, init([]))])   % (never the program's class with a constructor, which runs: 1.6.285)
      % a static of an EMPTY class initialized in its class -- a customization point object copied, `static constexpr auto __iter_move = ranges::iter_move;' -- is its zero bytes, as a header's inline global of one is (0.82)   % a static of CLASS type constructed at compile time by its constexpr constructor (0.99's rule for a global; 0.101 for a member): `strong_ordering::less(_OrdResult::__less)'
    ;   cpp_static_floating(C, N, T, I) -> D = declaration(L, linkonce, T, [var(Name, T, I)])
    ;   cpp_static_evaluated(C, N, T, I) -> D = declaration(L, linkonce, T, [var(Name, T, I)])
    ;   cpp_static_floating_late(C, N, T, EF) -> D = declaration(L, linkonce, T, [var(Name, T, none)]), cpp_dynamic_assign(L, C, linkonce, Name, EF)
    ;   cpp_static_scalar_late(C, N, T, ES) -> D = declaration(L, linkonce, T, [var(Name, T, none)]), cpp_at_line(L, cpp_in_class_if(C, cpp_dyn_init_fits(T, ES))), cpp_dynamic_assign(L, C, linkonce, Name, ES)
    ;   cpp_static_dynamic(C, N, T, ED, TC) -> D = declaration(L, linkonce, T, [var(Name, T, none)]), cpp_dynamic_init(C, linkonce, Name, T, TC, ED)   % its own initializer's form, not the written one's (1.6.214): `static inline const D f = D(two());' was defined nowhere
    ;   \+ cpp_ctor_class_type(T), cpp_static_rt_value(C, N, T, ER) -> D = declaration(L, linkonce, T, [var(Name, T, none)]), cpp_dynamic_assign(L, C, linkonce, Name, ER), cpp_static_dtor_reg(Name, T)
    ;   \+ cpp_sinit(C, N, _), catch('$cpp_sinline'(C, N), _, fail) -> D = declaration(L, linkonce, T, [var(Name, T, none)]), cpp_static_default_init(C, Name, T)   % an inline one with no initializer (0.218, below)
    ;   cpp_static_late_items(L, C, N, Name, T, D) -> true
    ;   D = declaration(L, extern, T, [var(Name, T, none)]) ).
%% ... an instance's `static constexpr' member whose initializer is no constant expression, said where the member is used (1.6.300; [temp.inst]/3)
cpp_static_inst_cx(yes, C, N, ML, T0, E) :- nb_getval('$cpp_in_lib', no), \+ cpp_fns_early, \+ cpp_lib_class(C), compound(E), \+ cpp_fp_literal(E), integer(ML), catch(once(( cpp_static_spec_toks(N, ML, St), memberchk(tok(_, constexpr, _), St) )), _, fail),
    catch(cpp_in_class(C, cpp_static_cx(C, ML, T0, E, Ns)), _, fail), !, cpp_refuse(ML, with_notes(constexpr_not_constant(N), Ns)).
cpp_static_inst_cx(_, _, _, _, _, _).
%% A STATIC DATA MEMBER'S BOUND BY ITS DEFINITION, an instance's (1.6.214; [dcl.array]/8): `template <class T> int R<T>::k[] = {1, 2, 3};'
cpp_static_sized(C, N, Name, T0, T) :- T0 = arr(none, _), nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), cpp_sinit(C, N, E), ccl_sized_by_init(T0, E, T), T = arr(int(_), _), !, ccl_gdeclare([Name-T]), ccl_tables_changed.
cpp_static_sized(_, _, _, T, T).
%% ... AND ITS ITEMS THAT THE RUN TIME MAKES (1.6.214; [basic.start.dynamic]/1): `static inline int w[2] = {two(), 5};' and an instance's `T R<T>::v[2] =
%% {1, two()};' were declared and defined nowhere, the link's error; each is made as a namespace's are, in the class's scope and with its access
%% ... `static constexpr L v = L{3};' OVER AN AGGREGATE IS THE LIST THAT THE TEMPORARY'S BRACES HOLD ([dcl.init.general]/16.6.1, [class.copy.elision]/1; 1.6.294): the prvalue of the member's own type makes the
%% member. It was declared and defined nowhere, the link's error, in every version, where `= {3}' was right
cpp_static_temp_items(C, N, T, E) :- nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), cpp_sinit(C, N, E0), cpp_in_class(C, cpp_agg_temp_items(T, E0, E)).
cpp_agg_temp_items(T, E0, init(Is)) :- ( E0 = braced_temp(call(F, Vs)) -> cpp_value_called_type(F, TF), findall(item([], V), member(V, Vs), Is) ; E0 = compound_lit(TF0, init(Is)) -> cpp_type(TF0, TF) ; E0 = init([item([], E1)]), E1 = braced_temp(_), cpp_agg_temp_items(T, E1, init(Is)), TF = T ),
    cpp_strip_quals(T, _, T1), cpp_strip_quals(TF, _, T2), cpp_same_type(T1, T2), ( cpp_plain_record(T1) -> true ; cpp_class_of_type(T1, TC), cpp_aggregate_class(TC) ), \+ ( Is = [item(_, V1)], V1 \= init(_), cpp_past_type(V1, VT), cpp_list_copies(VT, T1) ), !.
%% ... and an aggregate's value that the run time makes, `static inline L v = mk(3);', stored before `main' (1.6.294), which was declared and defined nowhere too
cpp_static_rt_value(C, N, T, E) :- nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), cpp_sinit(C, N, E0), E0 \= init(_), E0 \= ctor(_), cpp_strip_quals(T, _, T1), ( cpp_plain_record(T1) -> true ; cpp_class_of_type(T1, TC), cpp_aggregate_class(TC) ), catch(cpp_in_class(C, cpp_quiet_type(C, E0, _, ET)), _, fail),
    ( cpp_list_copies(ET, T1) -> E = E0 ; cpp_rec_tag(T1, TC1), cpp_in_class(C, cpp_conv_to_class(implicit, E0, TC1)), E = call(id(TC1), [E0]) ).   % (the second: a value whose class converts to it, `static inline P p = Q{};')
%% ... and a copy of a constant object, a template parameter's among them (1.6.294): `static constexpr T v = V;' over `template <class T, T V>' and a class with no constructor
cpp_static_copied(C, N, T, I) :- nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), cpp_sinit(C, N, E), ( E = id(_) ; E = scoped(_, _) ; E = member(_, _) ; E = index(_, _) ), !, catch(cpp_in_class(C, ( cpp_with_access_scope(C, cpp_expr(C, E, E1)), cpp_eval_init(T, E1, [], _, V) )), error(not_lowered(_), _), fail), V = obj(_), cpp_eval_init_term(V, I), !.
cpp_static_late_items(L, C, N, Name, T, declaration(L, linkonce, T, [var(Name, T, I)])) :- nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), ( cpp_static_temp_items(C, N, T, E) -> true ; cpp_sinit(C, N, E), E = init(_) ),
    cpp_in_class(C, cpp_with_access_scope(C, cpp_expr(C, E, E1))), cpp_dynamic_scalars(L, C, linkonce, T, [var(Name, T, E)], [var(Name, T, E1)], [var(_, _, I)]).
%% ... AND A REFERENCE INITIALIZED IN ITS CLASS (1.6.214; [class.static.data]/4, [dcl.init.ref]): `static inline int &m = g;' and `static constexpr const int &k = g;' were
%% declared and defined nowhere, the link's error; each is made as a namespace's is (cpp_global_ref_decls/8), its other declarations before it
cpp_static_reference(L, C, N, Name, T, D) :- ( T = ref(_, _) ; T = rref(_, _) ), nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), cpp_sinit(C, N, E9), ( E9 = init([item([], E)]), E \= init(_) -> true ; E = E9 ),
    (   cpp_in_class(C, cpp_global_ref_decls(L, C, linkonce, T, Name, T, E, Ds)) -> append(Ds0, [D], Ds), nb_setval('$cpp_static_refused', Ds0)
    ;   cpp_static_ref_value(E, E0), cpp_in_class(C, cpp_with_access_scope(C, cpp_init_expr(E0, E1))), D = declaration(L, linkonce, T, [var(Name, T, E1)]) ).
cpp_static_memptr(C, N, T, V) :- nb_getval('$cpp_in_lib', no), catch(ccl_resolve_type(T, memptr(_, _, _)), _, fail), \+ cpp_lib_class(C), cpp_sinit(C, N, E), cpp_static_ref_value(E, E0), E0 \= init(_), !, cpp_in_class(C, cpp_with_access_scope(C, cpp_init_expr(E0, V))).
%% A STATIC DATA MEMBER THAT IS AN ARRAY OF A CLASS WITH CONSTRUCTORS (1.6.214; [dcl.init.aggr]/4, [class.static.data]/3): each item is its element's
%% argument, as a global's is, in the class's scope and with its access -- `const S H::u[2] = {8, 9};', `S Q<T>::a[2] = {7, 8};', `static inline S w[2] = {3, 4};'
cpp_static_elem_items(C, N, T, I) :- nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), cpp_sinit(C, N, I), I = init(_), ( catch(( ccl_resolve_type(T, arr(_, _)), cpp_elem_class(T, EC) ), _, fail), cpp_has_ctors(EC) -> I = init([_|_]) ; catch(cpp_in_class(C, cpp_fill_late(T, I)), _, fail) ).
cpp_static_elems(L, Sto, B, C, Name, T, I, Out) :- nb_setval('$cpp_ginit_class', C),
    (   catch(cpp_in_class(C, cpp_with_access_scope(C, cpp_global_decl(L, Sto, B, [var(Name, T, I)], Out))), E, ( nb_setval('$cpp_ginit_class', none), throw(E) )) -> nb_setval('$cpp_ginit_class', none)
    ;   nb_setval('$cpp_ginit_class', none), fail ).
%% A CLASS TEMPLATE'S INSTANCE'S STATIC DATA MEMBER HAS ITS INITIALIZER'S LINE AND ITS OWN WORDS (1.6.196): `template <class T> int A<T>::cnt =
%% 4.5;' said the constant's conversion at the use's line and again at the unit's last, for each instance, used or not. clang says it at the
%% definition, and once an instance: a const one's initializer defined out of the class at the use with no note, one written in the class
%% never, and another's at the unit's end with `in instantiation of static data member 'A<int>::cnt' requested here' (ir_static_words/3)
cpp_static_inst_warn(Name, ML, T0, E) :- ( nb_current('$cpp_tdef_now', P0) -> true ; P0 = none ), nb_setval('$cpp_tdef_now', Name), cpp_static_conv_warn(ML, T0, E), nb_setval('$cpp_tdef_now', P0).
%% AN INTEGRAL STATIC DATA MEMBER THAT IS NOT CONST HAS ITS CONSTANT IN THE OBJECT TOO ([basic.start.static]/2, constant initialization; 1.6.196):
%% `static inline int in = 5;' and `template <class T> int A<T>::o = 6;' were zero bytes and a store of the unit's initializer, so what
%% ran before it read 0, and the definition was not the one that clang++'s units hold; a floating constant is converted, a const one's too
cpp_static_scalar_const(C, N, T, int(V)) :- cpp_sinit(C, N, E0), ( E0 = init([item([], E)]) -> true ; E0 = ctor([E]) -> true ; E0 \= init(_), E = E0 ), catch(( ccl_resolve_type(T, RT), RT = base(_, Ss), \+ ( member(S, Ss), compound(S) ), ccl_is_arith(RT), \+ ir_fp_global(RT, _) ), _, fail),
    ( \+ cpp_shadowing_static(C, E), catch(cpp_ce_value(cast(T, E), V), _, fail) -> true ; catch(cpp_fold_static(C, N, E, V1), _, fail), ( V1 = bool(B) -> V = B ; cpp_const_value(cast(T, V1), V) ) ), integer(V), !.
%% ... AND ITS BRACED INITIALIZER NARROWS NOTHING ([dcl.init.list]/7; 1.6.196): `static inline signed char a[2] = {300, 1};', `static
%% inline int i{2.5};' and `int S::k[2] = {1, 3.5};' were taken, where a global's list is refused (cpp_init_convs/3)
cpp_static_narrow(L, C, T, E) :- catch(cpp_static_narrows(L, C, T, E), X, ( cpp_rc_on -> cpp_at_line(L, cpp_rc_err(X, [], K)), nb_setval('$cpp_static_refused', ['$refused'(L, K)]) ; throw(X) )).   % the build goes on from it, the class whole
cpp_static_narrows(L, C, T, E) :- nb_getval('$cpp_in_lib', no), E = init(_), !, cpp_at_line(L, cpp_in_class_if(C, cpp_narrow_list(T, E))).
cpp_static_narrows(_, _, _, _).
cpp_narrow_list(T, init([item([], V)])) :- V \= init(_), catch(cpp_braced_scalar_type(T), _, fail), !, cpp_narrow_entity(T, V, T1), cpp_narrow_list(T1, V).
cpp_narrow_list(T, init(Is)) :- catch(ccl_resolve_type(T, arr(_, ET)), _, fail), !, forall(member(item(_, V), Is), cpp_item_at(V, cpp_narrow_list(ET, V))).
cpp_narrow_list(T, init(Is)) :- catch(ccl_resolve_type(T, RT), _, fail), RT = base(_, [struct(_, _)]), \+ ( cpp_class_of_type(T, C), \+ cpp_aggregate_class(C) ), \+ ( member(item(D, _), Is), D \== [], D \== none ),
    ccl_members_of(RT, Ms0), ccl_initialized_members(Ms0, Ms), findall(MT, member(member(MT, _, _), Ms), MTs), cpp_agg_all_braced(MTs, Is), !, forall(( nth0(K, Is, item(_, V)), nth0(K, MTs, MT) ), cpp_item_at(V, cpp_narrow_list(MT, V))).
cpp_narrow_list(T, init(Is)) :- Is = [item([field(_)|_], _)|_], cpp_narrow_designated(T, Is), !.
cpp_narrow_list(T, V0) :- ( V0 \= init(_), \+ catch(ccl_const_eval(V0, _), _, fail), catch(( ccl_type_of(V0, ET), ET \== unknown, cpp_const_value(V0, I) ), _, fail), integer(I) -> V = cast(ET, int(I)) ; V = V0 ), cpp_narrow_item(T, V).   % a constexpr call's value
cpp_static_inst_note(C, N, Name, T0, L) :- nb_getval('$cpp_in_lib', no), cpp_is_lazy(C), atom(Name), catch('$cpp_dmi_line'(C, N, L), _, fail), integer(L), L > 0,
    ( T0 = base(Q, _), memberchk(const, Q) -> ( catch('$cpp_sdef_out'(C, N), _, fail) -> K = now ; K = never ) ; K = late ), assertz('$cpp_static_inst'(Name, K)).
%% ... A STATIC DATA MEMBER'S LITERAL FOR A CLASS'S ENUMERATION (1.6.121; [conv.integral]): `static const Dir cd = 1;' in its class,
%% `cannot initialize a variable of type 'const Dir' with an rvalue of type 'int'' at the member's line; `S::Dir S::sd = 1;' out
%% of it, `'S::Dir''; the type named as the declaration writes it, W (cpp_enum_written_call/2). A written literal alone, the type an
%% enumeration's: an enumerator, `= Down', is the class's value
cpp_static_enum_check(L, W, Name, T, E, E1) :- nb_getval('$cpp_in_lib', no), atom(Name), catch(( ccl_resolve_type(T, RT), cpp_enum_type(RT, _) ), _, fail), E \= init(_), !,
    G = cpp_enum_written_call(W, cpp_init_int_ptr(Name, T, E1)), cpp_enum_raw_call(E, ( cpp_enum_raw_literal -> cpp_at_line(L, G) ; true )).
cpp_static_enum_check(L, _, Name, T, E, E1) :- nb_getval('$cpp_in_lib', no), atom(Name), E \= init(_), E \== none, catch(( ccl_resolve_type(T, RT), ( RT = ptr(_, _) ; ccl_is_arith(RT) ) ), _, fail), !, cpp_at_line(L, cpp_init_int_ptr(Name, T, E1)).   % ... and a value for a scalar's type (1.6.214): `int *S::p = 5;' built
cpp_static_enum_check(_, _, _, _, _, _).
%% ... A STATIC DATA MEMBER'S CONSTANT THAT ITS TYPE DOES NOT HOLD (1.6.122; clang's -Wconstant-conversion): `static constexpr
%% unsigned char m = 303;' in its class is `implicit conversion from 'int' to 'const unsigned char' changes value from 303 to 47' at
%% the member's line, the words the lowering's (ir_const_conv_word/4); the desugaring folds the member to its value, and said none
cpp_static_conv_warn(L, T0, E0) :- nb_getval('$cpp_in_lib', no), ( E0 = init([item([], E)]) -> true ; E = E0 ), E \= init(_), catch(( cpp_type(T0, T), ccl_type_of(E, ET), ir_const_conv_word(E, ET, T, W) ), _, fail), !, cpp_at_line(L, cpp_warn(W)).
cpp_static_conv_warn(_, _, _).
%% A DEFAULT MEMBER INITIALIZER'S WORDS (1.6.196; clang's ActOnFinishCXXInClassMemberInitializer, then BuildCXXDefaultInitExpr at each use):
%% `struct A { signed char c = 300; };' says its conversion once where the class is parsed, again in each constructor that the
%% program defines and that names no value for the member, again where an aggregate's list leaves the member out, and once
%% where the class's implicit default constructor is made, at its first use, with clang's note `in implicit default constructor
%% for 'A' first required here'. The class's own are the desugaring's, each at its member's line; a constructor's are the
%% lowering's of its body; the implicit constructor's are set aside by its name (ir_warn_place/4) and said at its first use
%% (dr_ctor_words/8). '$cpp_dmi_ctor'(Symbol, Class, implicit or defaulted) names such a constructor of a class
%% with such a word, its members' and its bases' classes' among them. They were said once, in the constructor's body, at its
%% place after the class, and none of a class that nothing constructs
cpp_dmi_note(C, _, Data, Ms, Defaults) :- nb_current('$cpp_in_lib', no), atom(C), \+ cpp_is_lazy(C), \+ catch('$ir_hfile'(C, _), _, fail), !,
    ( nb_current('$cpp_warns', Ws0) -> true ; Ws0 = [] ), forall(( member(member(MT, N, _), Data), memberchk(N-E, Defaults), catch('$cpp_dmi_line'(C, N, ML), _, fail), integer(ML), ML > 0 ), cpp_static_conv_warn(ML, MT, E)),
    ( nb_current('$cpp_warns', Ws1) -> true ; Ws1 = [] ),
    (   ( Ws1 \== Ws0 ; member(member(MT1, _, _), Data), catch(cpp_member_elem_type(MT1, ET), _, fail), cpp_class_of_type(ET, K), '$cpp_dmi_ctor'(_, K, _) ), \+ ( member(ctor(_, _, Ps, _, B), Ms), cpp_ctor_no_args(Ps), B \== default )
    ->  cpp_mangle(C, C, [], Name), ( member(ctor(_, _, Ps1, _, default), Ms), cpp_ctor_no_args(Ps1) -> Kd = defaulted ; Kd = implicit ), assertz('$cpp_dmi_ctor'(Name, C, Kd))
    ;   true ).
cpp_dmi_note(C, _, Data, Ms, Defaults) :- nb_current('$cpp_in_lib', no), atom(C), cpp_is_lazy(C), \+ '$cpp_dmi_ctor'(_, C, _), member(member(_, N, _), Data), memberchk(N-_, Defaults), catch('$cpp_dmi_line'(C, N, ML), _, fail), integer(ML), ML > 0,
    \+ ( member(ctor(_, _, Ps, _, B), Ms), cpp_ctor_no_args(Ps), B \== default ), !, cpp_mangle(C, C, [], Name), assertz('$cpp_dmi_ctor'(Name, C, inst)).   % a class template's instance's, the program's (dr_ctor_words/8)
cpp_dmi_note(_, _, _, _, _).
cpp_member_elem_type(T0, T) :- ( catch(ccl_resolve_type(T0, arr(_, E)), _, fail) -> cpp_member_elem_type(E, T) ; T = T0 ).
%% a global's constructor that the fold ran: a use of it too
cpp_dmi_use(Name) :- ( nb_current('$cpp_in_lib', no), catch('$cpp_dmi_ctor'(Name, _, _), _, fail) -> cpp_warn(ctor_use(Name)) ; true ).
%% A STATIC DATA MEMBER OF CLASS TYPE INITIALIZED IN ITS CLASS (an inline variable, every unit's) IS DESTROYED AT EXIT, once (0.192):
%% one the evaluator constructs registers its destructor under its guard (cpp_ginit_add/3), and one it cannot construct is constructed
%% before main in its class's words and registered, under the guard too -- `static inline Loud l{3};' was declared `extern', defined
%% nowhere, and its first use failed at the link. Never an AGGREGATE, whose braced items are no constructor's arguments: libc++'s
%% `static constexpr array<__compile_time_handle<_CharT>, sizeof...(_Args)> __handles_{...}', which only the consteval check of a
%% format string names, stays declared and not defined, as 0.112 left it (`no_constructor('array.__compile_time_handle.char.2', 2)')
cpp_static_dtor_reg(Name, T) :- ( cpp_class_of_type(T, TC), cpp_dtor(TC, DName) -> cpp_gdtor_reg(Name, DName, Reg), cpp_ginit_add(linkonce, Name, [Reg]) ; true ).
cpp_static_dynamic(C, N, T, ID, TC) :- cpp_sinit(C, N, E), cpp_class_of_type(T, TC), cpp_has_ctors(TC), \+ cpp_aggregate_class(TC), ( cpp_prvalue_init(T, E, IP) -> ID = IP ; ID = E ).
%% AN INLINE STATIC DATA MEMBER WITH NO INITIALIZER IS ITS CLASS'S DEFINITION (0.218; [class.static.data]/4, [dcl.init]/7), every
%% unit's, linkonce, DEFAULT-INITIALIZED: a class with a constructor that is no trivial default one constructed before main in
%% its class's words under the variable's guard, its destructor registered (cpp_dynamic_init/6, no initializer: the default
%% constructor), as a namespace-scope one is (cpp_global_object/5); any other type its zero bytes, a destructor registered
%% all the same. `struct K { static inline std::vector<int> all; };' was declared `extern' and its first use failed at the link
cpp_static_default_init(C, Name, T) :- cpp_class_of_type(T, TC), cpp_has_ctors(TC), \+ cpp_trivial_default(TC), !, cpp_dynamic_init(C, linkonce, Name, T, TC, none).
cpp_static_default_init(_, Name, T) :- cpp_static_dtor_reg(Name, T).
%% A STATIC MEMBER DECLARED `auto' TAKES THE TYPE OF ITS INITIALIZER ([dcl.spec.auto]), desugared in its class's words:
%% libc++'s `_IterOps<_RangeAlgPolicy>' writes `static constexpr auto __iter_move = ranges::iter_move;', a customization
%% point object, and every ranges algorithm calls through it.
cpp_static_auto(C, N, base(Q, [auto]), T) :- nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), cpp_sinit(C, N, init(Items)), Items = [item(_, E0)|_], !,   % ... of a list too, `static constexpr auto k = {1, 2};' (1.6.214), which was `not lowered yet: auto_static'
    ( cpp_auto_var_fault(N, base(Q, [auto]), init(Items), W) -> cpp_refuse(0, W) ; true ),
    cpp_in_class(C, ( cpp_init_expr(E0, E1), ccl_type_of(E1, IT) )), cpp_il_elem(IT, ET), cpp_instantiate_type(initializer_list, [ET], ILT), ccl_add_quals(Q, ILT, T), cpp_static_name(C, N, Name), ccl_gdeclare([Name-T]), ccl_tables_changed.
cpp_static_auto(C, N, T0, T) :- cpp_has_auto(T0), cpp_sinit(C, N, E), !,
    (   once(catch(cpp_in_class(C, ( cpp_init_expr(E, E1), cpp_auto_init_of(T0, E1, IT), IT \== unknown, cpp_auto_deduce(T0, IT, T) )), error(not_lowered(_), _), fail)) -> cpp_static_name(C, N, Name), ccl_gdeclare([Name-T]), ccl_tables_changed
    ;   cpp_refuse(0, auto_static(C, N)) ).
cpp_static_auto(_, _, T, T).
%% ... AND A STATIC MEMBER WHOSE INITIALIZER IS AN AGGREGATE IS ITS OWN DEFINITION TOO, its items desugared in the
%% class's own words as a scalar's are (cpp_fold_static): libc++ writes `static constexpr bool
%% __matches[sizeof...(_Args)] = {is_same<_T1, _Args>::value...}', which is the array `get<T>' searches for a
%% type's place in a tuple, and only a FOLDING SCALAR was defined here -- the array was emitted `extern' and the
%% link named it.
cpp_static_constructed(C, N, T, I) :- cpp_sinit(C, N, E), cpp_class_of_type(T, TC), cpp_has_ctors(TC),
    once(catch(cpp_in_class(C, ( cpp_fold_ctor_init(N, T, TC, E, I0), cpp_eval_init_term_ok(I0) )), error(not_lowered(_), _), fail)), I = I0, ( catch('$cpp_dmi_line'(C, N, ML), _, fail) -> cpp_at_line(ML, cpp_folded_words(E, I)) ; cpp_folded_words(E, I) ).
cpp_eval_init_term_ok(I) :- I \== none.
cpp_ctor_class_type(T) :- cpp_class_of_type(T, TC), cpp_has_ctors(TC), !.
%% A FLOATING STATIC MEMBER INITIALIZED IN ITS CLASS IS ITS OWN DEFINITION (0.143), linkonce as an integral one is, where
%% its initializer, desugared in the class's words, is a floating constant the lowering folds (ir_fp_global/2,
%% ir_fp_value/2: a literal, an integer constant, a cast, a sign, the four operations). `static constexpr double half =
%% 0.5;', `static inline double c = 3.5;' and `static constexpr T v = T(0.25);' were declared `extern' and defined
%% nowhere, so every use named them at the link; an initializer the lowering cannot fold keeps that road
%% ... a scalar member's one value, in parentheses or in braces too (1.6.294): `template <class T> T G<T>::t(c);' was `not lowered yet: expr(ctor(..))'
cpp_sinit_one(C, N, E) :- cpp_sinit(C, N, E0), ( \+ cpp_lib_class(C), ( E0 = ctor([E1]) ; E0 = init([item([], E1)]) ), nonvar(E1), E1 \= init(_) -> E = E1 ; E0 \= init(_), E = E0 ).
cpp_static_floating(C, N, T, I) :- catch(ir_fp_global(T, _), _, fail), cpp_sinit_one(C, N, E),
    once(catch(cpp_in_class(C, cpp_init_expr(E, I)), error(not_lowered(_), _), fail)),
    catch(ir_fp_value(I, _), _, fail), !.
%% ... A SCALAR WHOSE INITIALIZER THE EVALUATOR GIVES IS THAT CONSTANT (1.6.300; [basic.start.static]/2): `static constexpr int (*p)(int) = sq;' and `static constexpr float f = p(6) + 2.25f;' were stored before `main', p
%% after what called through it, a null pointer's call, in every version
cpp_static_evaluated(C, N, T, I) :- nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), cpp_sinit_one(C, N, E), ( catch(ir_fp_global(T, _), _, fail) -> true ; cpp_static_scalar_type(T) ),
    once(catch(cpp_isolated(cpp_in_class(C, ( cpp_with_access_scope(C, cpp_unevaluated(cpp_expr(C, E, E1))), cpp_with_ce(cpp_eval_init(T, E1, [], _, V)), cpp_eval_init_term(V, I) ))), _, fail)).
%% ... and one whose initializer does not fold -- another floating static (`static constexpr double tau = 2 * pi;'), a
%% call of a constexpr function -- is its zero, assigned before main by the unit's `$cpp_ginit' in the class's words, as
%% a namespace-scope scalar is (0.117): the constexpr evaluator holds no floating value
cpp_static_floating_late(C, N, T, E) :- catch(ir_fp_global(T, _), _, fail), cpp_sinit_one(C, N, E), !.
%% ... AND AN INTEGRAL, ENUMERATION OR POINTER STATIC WHOSE INITIALIZER THIS COMPILER DOES NOT FOLD (0.160) -- one over a template
%% value argument kept as written (`targ_raw': `S<half(4.0)>' with `constexpr int half(double)', which the evaluator does not run,
%% since it holds no floating value) -- is its zero, assigned before main in the class's words, as a floating one is: it was
%% declared `extern', defined nowhere, and its first use failed at the link. An aggregate's initializer keeps the old road.
cpp_static_scalar_late(C, N, T, E) :- cpp_sinit_one(C, N, E), cpp_static_scalar_type(T).
cpp_static_scalar_type(T) :- catch(ccl_resolve_type(T, RT), _, fail),
    ( RT = base(_, [K|_]), atom(K), ccl_basic_type(K) ; RT = base(_, [X|_]), compound(X), ( X = enum(_, _) ; X = enum_class(_, _) ) ; RT = ptr(_, _) ), !.
cpp_static_aggregate(C, N, I) :- cpp_sinit(C, N, E), E = init(_),
    once(catch(cpp_in_class(C, ( cpp_init_expr(E, I0), cpp_fold_items(I0, I) )), error(not_lowered(_), _), fail)),
    \+ cpp_has_call(I).   % an item that does not fold is no constant: the static is DECLARED (cpp_static_decls' last road) -- libc++ 18's
                          % `__handles_', immediately invoked lambdas, serves only the consteval check this compiler drops (0.110)
%% ... and a character array's string literal (1.6.214; [dcl.init.string]/1): `static constexpr char tag[] = "abc";' was defined nowhere, the link's error
cpp_static_aggregate(C, N, E) :- cpp_sinit(C, N, E), nonvar(E), ccl_string_item(E), !.
%% A STATIC AGGREGATE MEMBER INITIALIZED BY A CALL, `T x{f()}' or `T x = f()', IS THE VALUE THE CALL ANSWERS (0.201): libc++'s
%% <mdspan> writes `static constexpr array<_Tp, sizeof...(_Values)> __result{__static_partial_sums_impl()};' over a static
%% constexpr function of its own class that fills an array through its `operator[]', and the static was declared and not
%% defined -- the link named it. The call is desugared in the class and run by the evaluator, TWICE: the first attempt emits
%% the instances the call runs through, and only the second sees them (as a file-scope constant's, cpp_fold_const_inits_/4).
cpp_static_agg_call(C, N, T, I) :- cpp_sinit(C, N, E), ( E = init([item(_, E0)]) -> true ; E0 = E ), E0 = call(_, _), catch(cpp_eval_agg_kind(T, _), _, fail),
    once(( between(1, 2, _), catch(cpp_in_class(C, ( cpp_expr(C, E0, E1), cpp_eval_init(T, E1, [], _, AV) )), _, fail) )),
    cpp_eval_init_term(AV, I), !.
cpp_has_call(call(_, _)) :- !.
cpp_has_call(stmt_expr(_)) :- !.
cpp_has_call(T) :- compound(T), T =.. [_|As], member(A, As), cpp_has_call(A), !.
cpp_names_static_part(V) :- compound(V), ck_sub_term(X, V), compound(X), cpp_static_part(X, _), !.
%% A CONSTANT'S ITEMS ARE FOLDED, a constexpr call through the evaluator (0.112): libc++ 18's `basic_format_string' holds
%% `static constexpr array<__arg_t, sizeof...(_Args)> __types_{__determine_arg_t<_Context, ...>()...}', and a call is no
%% constant to the lowering (`staticpack.cpp')
cpp_fold_items(init(Items), init(Items1)) :- !, findall(item(D, V1), ( member(item(D, V0), Items), once(cpp_fold_items(V0, V1)) ), Items1).
cpp_fold_items(V, F) :- V = call(_, _), catch(cpp_const_value(V, K), _, fail), !, ( integer(K) -> F = int(K) ; K = bool(_) -> F = K ; F = V ).
cpp_fold_items(V, F) :- cpp_names_static_part(V), catch(cpp_const_value(V, K), _, fail), ( integer(K) -> F = int(K) ; memberchk(K, [bool(_), float(_), big(_)]) -> F = K ), !.   % ... and a part of another static constant (1.6.300, cpp_static_part/2)
cpp_fold_items(V, V).
%% a type resolved where it can be, left as it stands where it cannot: a member's, a static's -- written in the
%% class's own words (`type', `pointer'), which nothing outside the class resolves, the global table's entry of
%% that name being some other class's
cpp_resolved_type(T0, T) :- ( catch(cpp_type(T0, T1), error(not_lowered(_), _), fail) -> T = T1 ; T = T0 ).
%% ... a constexpr member function's walked body where the next members' bodies find it (1.6.218; [class.mem.general]/7, the bodies compiled in their order): `static constexpr int f() { return
%% 1; } int g() { static_assert(f() == 1); ... }' was `non-constexpr function 'f' cannot be used in a constant expression', a valid program refused, the class's functions the evaluator's
%% once every body was walked; one that is written further on is not there, as clang++ says
cpp_member_early(Qs, F) :- ( nb_current('$cpp_in_lib', no), ( memberchk(constexpr, Qs) ; memberchk(consteval, Qs) ), F = function(_, _, _, N, _, _, block(_)), atom(N) -> assertz('$cpp_early'(N, F)) ; true ).
%% the members that are functions
cpp_member_fns([], _, _, _, []).
cpp_member_fns([M|Ms], C, B, Ds, Fs) :- nb_current('$cpp_rec', item), \+ nb_current('$cpp_rc_mfn', yes), !, cpp_rc_member_fn(M, C, B, Ds, Fs0), cpp_member_fns(Ms, C, B, Ds, Fs1), append(Fs0, Fs1, Fs).   % each member function a unit of recovery (1.6.214)
cpp_member_fns([method(_, Qs, _, _, Ps, _, _)|Ms], C, B, Ds, Fs) :- memberchk(requires(_), Qs), \+ cpp_method_viable(C, Qs, Ps), !, cpp_member_fns(Ms, C, B, Ds, Fs).   % its constraints unmet: not instantiated
cpp_member_fns([method(L, _, _, operator(Op), _, _, _)|Ms], C, B, Ds, Fs) :- nb_getval('$cpp_in_lib', no), catch('$cpp_cmpdef'(C, Op, L, _, _, _), _, fail), cpp_cmp_gone(C, Op, L, _), !, cpp_member_fns(Ms, C, B, Ds, Fs).   % a defaulted comparison that its parts delete is no function (1.6.281)
cpp_member_fns([method(L, Qs, Ret0, M, Ps, V, Body)|Ms], C, B, Ds, [F|Fs]) :- memberchk(explicit_this(N, T0), Qs), !,     % C++23: the object parameter as declared; the body has no implicit this
    cpp_mangle_q(C, M, Qs, Ps, Name), cpp_plain_params(Ps, Ps1), cpp_self_param(L, C, N, T0, Self), Params = [Self|Ps1],
    cpp_fsig_own(M, fsig(member, C, M, Ret0, Ps, V, Qs, none), Sig), cpp_with_fsig(Sig, cpp_method_ret(C, Ret0, Params, Body, Ret)),
    ( memberchk(closure, Qs) -> Ctx = self(C, N) ; Ctx = C ),                                                           % a lambda's captures are reached through it
    (   Body == none -> F = declaration(L, none, Ret, [var(Name, fn(Ret, Params, V), none)])
    ;   cpp_with_fsig(Sig, cpp_method_body(Ctx, Ret, Params, Body, Body1)), F = function(L, none, Ret, Name, Params, V, Body1) ),
    cpp_note_nce(C, Qs, Body, Name), cpp_note_fnword(C, M, Qs, Body, Name),
    cpp_member_fns(Ms, C, B, Ds, Fs).
cpp_member_fns([method(L, Qs, Ret0, M, Ps, V, Body)|Ms], C, B, Ds, [F|Fs]) :- !,
    cpp_mangle_q(C, M, Qs, Ps, Name), cpp_plain_params(Ps, Ps1), cpp_this_type(C, Qs, ThisT), Params = [param(ThisT, this)|Ps1],
    cpp_fsig_own(M, fsig(member, C, M, Ret0, Ps, V, Qs, none), Sig),                                   % what its own name says (0.166): a member template's instance, its pattern's
    ( cpp_with_fsig(Sig, cpp_method_ret(C, Ret0, Params, Body, Ret)) -> true ; cpp_trace(method_ret_failed(C, M)), fail ),
    (   Body == none -> F = declaration(L, none, Ret, [var(Name, fn(Ret, Params, V), none)])
    ;   ( cpp_qs_guarded(C, Qs, Params, Body) -> cpp_nx_wrap(L, Body, BodyG) ; BodyG = Body ), cpp_with_fsig(Sig, cpp_method_body(C, Ret, Params, BodyG, Body1)) -> F = function(L, none, Ret, Name, Params, V, Body1)
    ;   cpp_trace(method_body_failed(C, M)), fail ),
    cpp_note_consteval(C, Qs, Name), cpp_note_nce(C, Qs, Body, Name), cpp_note_fnword(C, M, Qs, Body, Name), cpp_nx_note_member(C, Qs, Ps, [F]), cpp_member_early(Qs, F),
    cpp_static_va_clone(C, M, Qs, F, Extra), cpp_member_fns(Ms, C, B, Ds, Fs0), append(Extra, Fs0, Fs).
cpp_member_fns([ctor(_, Qs, Ps, _, _)|Ms], C, B, Ds, Fs) :- memberchk(requires(_), Qs), \+ cpp_method_viable(C, Qs, Ps), !, cpp_member_fns(Ms, C, B, Ds, Fs).   % a constructor whose constraints are unmet is not instantiated ([temp.inst]/11; 0.112)
cpp_member_fns([ctor(L, Qs, Ps, _, none)|Ms], C, B, Ds, [F|Fs0]) :- !,                    % DECLARED, not defined: libc++'s bad_alloc() lives in the shipped binary -- a declaration, as a method and a destructor already were
    cpp_mangle(C, C, Ps, Name), cpp_plain_params(Ps, Ps1), cpp_this_type(C, [], [fresh], ThisT), Params = [param(ThisT, this)|Ps1],
    F = declaration(L, none, base([], [void]), [var(Name, fn(base([], [void]), Params, false), none)]), cpp_nx_note_member(C, Qs, Ps, [F]),
    cpp_nv_decl(C, F, NFs), append(NFs, Fs, Fs0),
    cpp_member_fns(Ms, C, B, Ds, Fs).
cpp_member_fns([ctor(L, Qs, Ps, Inits, Body0)|Ms], C, B, Ds, Fs) :- memberchk(consteval, Qs), Body0 \== block([]), cpp_lib_class(C), !,   % A LIBRARY CLASS'S CONSTEVAL CONSTRUCTOR: its body is a compile-time CHECK (basic_format_string parses the format string against the arguments' kinds) -- the run-time constructor initializes the members, and the whole body is kept as the CHECK TWIN the evaluator runs where the object is made (cpp_ce_twin, cpp_ce_check; 0.164)
    cpp_ce_twin(L, C, B, Ds, Ps, Inits, Body0), cpp_member_fns([ctor(L, Qs, Ps, Inits, block([]))|Ms], C, B, Ds, Fs).
cpp_member_fns([ctor(_, Qs, _, Inits, _)|Ms], C, B, Ds, Fs) :- memberchk(inherited, Qs), cpp_inherited_gone(C, Inits, _, _), !, cpp_member_fns(Ms, C, B, Ds, Fs).   % an inherited constructor that a part deletes is made nowhere (1.6.65, cpp_inherited_pick_check/3)
cpp_member_fns([ctor(L, Qs, Ps, Inits, Body)|Ms], C, B, Ds, Out) :- !,
    cpp_ctor_fn(L, C, B, Ds, Ps, Inits, Body, F), cpp_nv_twin(C, F, cpp_ctor_fn(L, C, B, Ds, Ps, Inits, Body, F2), F2, Out, Fs9), cpp_vbv_twin(C, F, cpp_ctor_fn(L, C, B, Ds, Ps, Inits, Body, F3), F3, Fs9, Fs),
    ( F = function(_, _, _, CName, _, _, _) -> cpp_note_consteval(C, Qs, CName), cpp_note_nce(C, Qs, Body, CName), cpp_note_fnword(C, ctor, Qs, Body, CName), cpp_member_early(Qs, F) ; true ), cpp_nx_note_member(C, Qs, Ps, [F]),
    cpp_member_fns(Ms, C, B, Ds, Fs).
cpp_member_fns([dtor(L, DQs, Body0)|Ms], C, B, Ds, Fs) :- !, ( Body0 == pure -> Body = none ; Body = Body0 ),   % a pure one is declared, `virtual ~S() = 0;', its definition the program's ([class.dtor]/12; 1.6.214): `not lowered yet: phase(desugaring)'
    cpp_dtor_body_check(L, C, Body),
    cpp_dtor_fn(L, C, Body, F), cpp_nv_twin(C, F, cpp_dtor_fn(L, C, Body, F2), F2, Fs, Fs0), cpp_base_dtor_decl(C, F, BFs), cpp_nv_decl(C, F, NFs), append(BFs, NFs, BNFs), append(BNFs, Fs1, Fs0), cpp_nx_note_dtor(C, [F|BFs]),
    ( F = function(_, _, _, DName, _, _, _), is_list(DQs) -> cpp_note_nce(C, DQs, Body, DName) ; true ),
    cpp_member_fns(Ms, C, B, Ds, Fs1).
cpp_member_fns([_|Ms], C, B, Ds, Fs) :- cpp_member_fns(Ms, C, B, Ds, Fs).
%% A DESTRUCTOR WRITTEN WITH A BODY OVER A PART WHOSE OWN IS NOT THERE ([class.dtor]/14, [dcl.fct.def.delete]/2; 1.6.196): `struct A { NoD p; ~A() {} };' is
%% clang++'s `attempt to use a deleted function' at the destructor's line, a library class's part too; it built
cpp_dtor_body_check(L, C, Body) :-
    (   nb_getval('$cpp_in_lib', no), compound(Body), Body = block(_), atom(C), \+ cpp_lib_class(C), \+ '$cpp_union'(C),
        (   cpp_direct_bases(C, Bs), member(Base, Bs), atom(Base), MC = Base, cpp_dtor_fault(Base, _)
        ;   cpp_class(C, cls(_, Data, _, _, _, _)), member(member(MT, N, _), Data), atom(N), \+ sub_atom(N, 0, 1, _, '$'), cpp_part_class(MT, MC), ( cpp_dtor_fault(MC, _) -> true ; cpp_lib_class(MC), catch(cpp_lib_dtor_gone(MC, 0), error(not_lowered(_), _), fail) ) )
    ->  ( cpp_dtor_fault(MC, deleted) -> nb_setval('$ir_fail_note', gone([del(MC, dtor)])) ; true ), cpp_refuse(L, deleted_use)
    ;   true ).
%% ... A BASE VARIANT DECLARED ONLY (1.6.151): a constructor or a destructor that another unit defines has its base-object form,
%% C2 or D2, declared beside it, its part of the VTT after `this'; a class whose base's were declared only was refused
%% `undeclared('YD.YD.0.nv')'
cpp_nv_decl(C, declaration(L, S, R, [var(N1, fn(R1, [P0|Ps], V1), I)]), [declaration(L, S, R, [var(N2, fn(R1, [P0, param(VttT, '$vtt')|Ps], V1), I)])]) :- cpp_has_nv_form(C), \+ cpp_lib_class(C), !,
    atom_concat(N1, '.nv', N2), cpp_vtt_type(VttT).
cpp_nv_decl(_, _, []).
%% THE PROGRAM'S CONSTEVAL MEMBER FUNCTION AND CONSTRUCTOR ARE IMMEDIATE ([dcl.constexpr]/13; 0.112), as its free one has
%% been since 0.99: a call of one folds (cpp_consteval_fold, cpp_decl_pieces' consteval constructor) or refuses
%% `consteval_call_not_constant'. A library class's constructor is checked through its twin since 0.164 (below,
%% cpp_ce_twin/7 and cpp_ce_check/3: basic_format_string's format parse); its other consteval members run at run time.
cpp_note_consteval(C, Qs, Name) :- ( memberchk(consteval, Qs), atom(Name), \+ '$cpp_consteval_of'(Name, _) -> assertz('$cpp_consteval_of'(Name, C)) ; true ), ( memberchk(consteval, Qs), \+ cpp_lib_class(C), \+ '$cpp_consteval'(Name) -> assertz('$cpp_consteval'(Name)) ; true ).
%% A FUNCTION OF THE PROGRAM'S THAT IS NOT CONSTEXPR (0.258; [expr.const]/5.2: an invocation of a function that is not constexpr is
%% no core constant expression) is noted by its C name, '$cpp_nce'(Name), and a constant evaluation does not call it
%% (cpp_eval_call/5, 0.72's road in cpp_const_fold/2): `int g() { return 3; } static_assert(g() == 3);' built where clang++ refuses
%% it, and so did a constexpr function's call of a plain member and a virtual call of a plain overrider. A member says so by its
%% qualifiers, and a free function or a member defined out of its class by the reader's note of its definition (ccl_note_plain_fn/3).
%% A lambda's call operator is constexpr ([expr.prim.lambda.closure]/5), and what the desugaring makes itself -- the implicit
%% members, the thunks, the tables' functions, the evaluator's bodies -- is noted nothing. A library's function is never noted:
%% the evaluator takes libc++'s run-time branches where its `__libcpp_is_constant_evaluated()' is false
cpp_note_nce(C, Qs, Body, Name) :- ( nonvar(Body), Body = block(_), \+ memberchk(constexpr, Qs), \+ memberchk(consteval, Qs), \+ ( ( memberchk(closure, Qs) ; atom(C), sub_atom(C, 0, _, _, 'lambda.') ), \+ cpp_static_in(Body) ), \+ memberchk(defaulted, Qs), \+ memberchk(implicit, Qs), \+ cpp_lib_class(C) -> cpp_nce_name(Name) ; true ).   % an implicit copy or move is constexpr where its members' are (1.6.214; [class.copy.ctor]/12)
%% a closure's call operator is no constexpr function where its body defines a static object, before C++23 ([dcl.constexpr]/3; 1.6.196)
cpp_static_in(Body) :- \+ ccl_std_at_least(23), ck_sub_term(D, Body), nonvar(D), D = declaration(_, static, _, _), !.
cpp_note_nce_free(L, N, Ps, Name) :- ( nb_current('$cpp_in_lib', no) -> ( cpp_plain_fn(L, N, Ps) -> cpp_nce_name(Name) ; true ) ; true ).
cpp_nce_name(Name) :- ( atom(Name), \+ '$cpp_nce'(Name) -> assertz('$cpp_nce'(Name)) ; true ).
%% A LIBRARY'S FUNCTION THAT IS NOT CONSTEXPR (1.6.196) is noted apart, '$cpp_ncl'(CName, Text): the library's own bodies call it as before -- the
%% evaluator takes libc++'s run-time branches --, and a call of it that the PROGRAM's expression or constexpr function makes is no constant expression
%% (cpp_eval_ncl/1): `constexpr int a = plain3(4);' over an -isystem header's inline function folded, and `std::to_string(3).size()' was made at run
%% time with no word. A free one by the note of its header's read ('$cpp_hdr_plain', ccl_ast_lines/3), a member by its declaration in the class
cpp_note_ncl(C, M, Qs, Body, Name) :- ( nonvar(Body), Body = block(_), atom(Name), \+ memberchk(constexpr, Qs), \+ memberchk(consteval, Qs), \+ memberchk(closure, Qs), \+ memberchk(defaulted, Qs), cpp_lib_class(C), \+ '$cpp_ncl'(Name),
        catch(findall(Q, cpp_ncl_declared(C, M, Q), Ds), _, fail), Ds \== [], \+ ( member(Q, Ds), ( Q == template ; memberchk(constexpr, Q) ; memberchk(consteval, Q) ) ) -> assertz('$cpp_ncl'(Name)), ( catch(cpp_fnword(C, M, K, S), _, fail) -> assertz('$cpp_nclw'(Name, K, S, none)) ; true ) ; true ).
%% ... as every pattern of the class in its header declares the name: a definition out of the class has not the word that the declaration has
cpp_ncl_declared(C, M, Q) :- ( '$cpp_inst'(C, inst(N, _)) -> ( '$cpp_tmpl'(N, _, I) ; '$cpp_spec'(N, _, _, I) ) ; cpp_hdr_item(C, I) ), nonvar(I), I = declare(_, base(_, [class(_, _, _, Ms)])), is_list(Ms), member(Mb, Ms),
    ( cpp_ncl_named(Mb, M, Q) ; Mb = template(_, _, T), cpp_ncl_named(T, M, _), Q = template ).
cpp_ncl_named(method(_, Qs, _, M, _, _, _), M, Qs).
cpp_ncl_named(ctor(_, Qs, _, _, _), ctor, Qs).
%% the name that the words give a function of the program's, '$cpp_ncew'(CName, function | constructor, Text) (1.6.196)
cpp_note_fnword(C, M, Qs, Body, Name) :- cpp_note_ncl(C, M, Qs, Body, Name), cpp_note_fnword(C, M, Name).
cpp_note_fnword(C, M, Name) :- ( nb_current('$cpp_in_lib', no), atom(Name), \+ '$cpp_ncew'(Name, _, _), catch(cpp_fnword(C, M, K, S), _, fail) -> assertz('$cpp_ncew'(Name, K, S)), ( atom(C), sub_atom(C, 0, _, _, 'lambda.'), nb_current('$cpp_line', L), integer(L), L > 0 -> assertz('$cpp_ncel'(Name, L)) ; true ) ; true ).   % a closure's members have its line
cpp_fnword(C, ctor, constructor, S) :- !, cpp_dbg_class_path(C, _, Chain), last(Chain, S).
cpp_fnword(_, scoped(_, M), K, S) :- !, cpp_fnword(none, M, K, S).
cpp_fnword(_, operator(Op), function, S) :- !, cpp_pf_op(Op, S).
cpp_fnword(_, M, function, S) :- atom(M), ir_src_name(M, S).
cpp_plain_fn(L, N, Ps) :- ccl_fn_key(N, K), catch(findall(W-P, '$ccl_fnword'(L, K, P, W), Ws), _, fail), memberchk(plain-_, Ws), \+ ( memberchk(cx-_, Ws), \+ cpp_plain_one(Ws, Ps) ), !.
%% of a constexpr and a plain definition of one name on one line the parameters tell (1.6.196)
cpp_plain_one(Ws, Ps) :- member(plain-P, Ws), P == Ps, !.
%% THE CHECK TWIN (0.164): the library's consteval constructor desugared WHOLE -- its member initializers and its body --
%% under the name `<CName>.ce', a function the evaluator finds ('$cpp_ownfn') and the lowering never sees, recorded as
%% `'$cpp_cecheck'(CName, Twin, C)'. A twin the desugaring refuses leaves the constructor unchecked, as it was until 0.163.
cpp_ce_twin(L, C, B, Ds, Ps, Inits, Body) :-
    (   catch(cpp_ctor_fn(L, C, B, Ds, Ps, Inits, Body, F), E, ( cpp_trace(consteval_ctor_twin_refused(C, E)), fail )),
        F = function(L1, S1, R1, CName, P1, V1, B1)
    ->  atom_concat(CName, '.ce', Twin), assertz('$cpp_ownfn'(Twin, function(L1, S1, R1, Twin, P1, V1, B1))),
        ( '$cpp_cecheck'(CName, _, _) -> true ; assertz('$cpp_cecheck'(CName, Twin, C)) )
    ;   cpp_trace(consteval_ctor_unchecked(C)) ).
cpp_ctor_fn(L, C, B, Ds, Ps, Inits, Body, F) :- cpp_ctor_va_of(C, Ps, V), cpp_with_fsig(fsig(ctor, C, C, none, Ps, V, [], none), cpp_ctor_fn_(L, C, B, Ds, Ps, V, Inits, Body, F)).   % its member initializers are its own (0.166); an ellipsis makes it variadic (1.6.155)
cpp_ctor_fn_(L, C, B, Ds, Ps, V, Inits, Body, F) :-
    cpp_mangle(C, C, Ps, Name), cpp_plain_params(Ps, Ps1), cpp_this_type(C, [], [fresh], ThisT), cpp_vtt_params(C, [param(ThisT, this)|Ps1], Params),
    ccl_scope_push, cpp_declare_params(Params),                                     % the parameters are in scope while the MEMBER INITIALIZERS are built: `a_(a)' has to type `a' to pick the member's constructor
    ( catch(cpp_ctor_body(L, C, B, Ds, Inits, Body, Body0), E0, (ccl_scope_pop, throw(E0))) -> ccl_scope_pop ; ccl_scope_pop, cpp_trace(ctor_body_failed(C)), fail ),
    ( cpp_method_body(C, Params, Body0, Body1) -> true ; cpp_trace(ctor_walk_failed(C, Body0)), fail ),
    F = function(L, none, base([], [void]), Name, Params, V, Body1), ( catch(cpp_unset_fields(L, C, Inits, Body1), _, fail) -> true ; true ).
%% A FIELD READ BEFORE THE CONSTRUCTOR SETS IT (1.6.196; clang's DiagnoseUninitializedFields, on by default): `A() : b(a), a(1) {}' over `int a, b;' in the order b, a, and
%% `B() : c(a + b) { a = 1; ... }'. The desugared initializers are walked in their order, each a statement over the member that it makes; what stands for a value
%% reads, an address and a reference's argument reads not, but a member function's object is read. An array's element is never said, nor a template's instance,
%% a union's or an anonymous member's, nor a base's member. A default member initializer is said at its line, with the constructor's note
cpp_unset_fields(L, C, Inits, block([S0|_])) :- is_list(Inits), nb_getval('$cpp_in_lib', no), \+ cpp_nv_body(C), \+ nb_current('$cpp_vbv', C), \+ '$cpp_union'(C), \+ cpp_of_instance(C), ( nb_current('$cpp_making', Ms) -> Ms == [] ; true ),
    cpp_class_l(C, cls(_, Data, _, _, _)), findall(N-K, ( member(member(T, N, _), Data), atom(N), N \== anon, \+ sub_atom(N, 0, 1, _, '$'), cpp_unset_kind(T, K) ), Fs), Fs \== [],
    (   S0 = expr(_, call(id(_), [id(this)|As])) -> member(init(B, _), Inits), atom(B), cpp_own_name(C, B), cpp_unset_vs(As, Fs, Hs, []), cpp_unset_say(Hs, L, C, Inits, B, [])
    ;   S0 = '$splice'(Pre), cpp_unset_stmts(Pre, Fs, Fs, L, C, Inits) ).
cpp_of_instance(C) :- ( catch('$cpp_inst'(C, _), _, fail) -> true ; catch(cpp_dbg_holder(C, E, _), _, fail), E \== C, cpp_of_instance(E) ), !.
cpp_unset_kind(T0, K) :- catch(cpp_type(T0, T1), _, fail), !, ccl_resolve_type(T1, T), ( ( T = ref(_, _) ; T = rref(_, _) ) -> K = ref ; T = arr(_, E) -> cpp_unset_kind(E, K0), K = arr(K0) ; cpp_class_of_type(T, X) -> K = class(X) ; ccl_record_type(T) -> K = class(plain(T)) ; K = val ).
cpp_unset_kind(_, val).
%% ... over the members in their order (Ds, those that no statement has reached), Us those that nothing has set
cpp_unset_stmts([], _, _, _, _, _).
cpp_unset_stmts([S|Ss], Ds, Us, L, C, Is) :-
    (   S = expr(_, E), cpp_unset_target(E, F, Deep, Vs, Ts), ( Deep == yes -> true ; memberchk(F-_, Us) ) -> ( append(Pre, [F-_|Ds1], Ds) -> true ; Pre = [], Ds1 = Ds ),
        findall(P-K, ( member(P-K, Us), \+ ( memberchk(P-K, Pre), ( K = class(_) ; K = arr(class(_)) ) ), \+ ( Deep == yes, P == F ) ), Us1), cpp_unset_as(Vs, Ts, Us1, Hs, []), cpp_unset_say(Hs, L, C, Is, F, []),
        findall(P-K, ( member(P-K, Us1), P \== F, \+ memberchk(set(P), Hs) ), Us2)
    ;   S = eh_cleanup(_, _) -> Ds1 = Ds, Us2 = Us
    ;   S = expr(_, call(id(_), [A0|As])), ( A0 = addr(_) ; A0 == id(this) ; A0 = cast(_, _) ) -> Ds1 = Ds, cpp_unset_vs(As, Us, Hs, []), cpp_unset_say(Hs, L, C, Is, none, []), Us2 = Us   % a base's, an empty and a virtual one among them (1.6.214)
    ;   Ds1 = Ds, Us2 = Us ),
    cpp_unset_stmts(Ss, Ds1, Us2, L, C, Is).
cpp_unset_target(assign('=', P, V), F, D, [V], [val]) :- cpp_unset_root(P, F, D).
cpp_unset_target(bind_ref(P, V), F, D, [V], [ref]) :- cpp_unset_root(P, F, D).
cpp_unset_target(born(P, V), F, D, [V], [val]) :- cpp_unset_root(P, F, D).
cpp_unset_target(call(id(N), [addr(P)|As]), F, D, As, Ts) :- cpp_unset_root(P, F, D), cpp_unset_params(N, As, [_|Ts0]), ( D == no, As = [_], cpp_unset_copies(N) -> Ts = [val] ; Ts = Ts0 ).
cpp_unset_root(arrow(id(this), F), F, no) :- atom(F).
cpp_unset_root(member(P, _), F, yes) :- cpp_unset_root(P, F, _).
cpp_unset_root(index(P, _), F, yes) :- cpp_unset_root(P, F, _).
%% a call's parameters, `ref' or `val' each; those of a function that no declaration gives are references
cpp_unset_params(N, As, Ts) :- ( catch(ccl_gdeclared(N, fn(_, Ps, _)), _, fail), is_list(Ps) -> findall(K, ( member(P, Ps), ( cpp_param_type_of(P, T), ( T = ref(_, _) ; T = rref(_, _) ) -> K = ref ; K = val ) ), Ts) ; findall(ref, member(_, [x|As]), Ts) ).
%% the copy constructor: its argument is read
cpp_unset_copies(N) :- catch(ccl_gdeclared(N, fn(_, [_, P|_], _)), _, fail), cpp_param_type_of(P, ref(_, T)), cpp_class_of_type(T, C), atom_concat(C, '.', C1), atomic_list_concat([C1, C, '.'], Pre), sub_atom(N, 0, _, _, Pre).
cpp_unset_as([], _, _) --> !.
cpp_unset_as([A|As], Ts0, U) --> { Ts0 = [K|Ts] -> true ; K = val, Ts = [] }, ( { K == val } -> cpp_unset_v(A, U) ; cpp_unset_p(A, U) ), cpp_unset_as(As, Ts, U).
cpp_unset_vs([], _) --> !.
cpp_unset_vs([A|As], U) --> cpp_unset_v(A, U), cpp_unset_vs(As, U).
%% a value: what it reads, hit(F, K), and what it assigns, set(F)
cpp_unset_v(X, _) --> { \+ compound(X) }, !.
cpp_unset_v(arrow(id(this), F), U) --> !, ( { memberchk(F-K, U), K \= arr(_) } -> [hit(F, K)] ; [] ).
cpp_unset_v(addr(P), U) --> !, cpp_unset_p(P, U).
cpp_unset_v(member(P, M), U) --> !, ( { cpp_unset_root(P, F, _), cpp_unset_scalar(P, M, F, U) } -> { memberchk(F-K, U) }, [hit(F, K)] ; cpp_unset_p(P, U) ).
cpp_unset_v(assign('=', P, V), U) --> !, ( { P = arrow(id(this), F), memberchk(F-K, U), K \== ref } -> [set(F)] ; cpp_unset_p(P, U) ), cpp_unset_v(V, U).
cpp_unset_v(bind_ref(_, V), U) --> !, cpp_unset_p(V, U).
cpp_unset_v(comma(A, B), U) --> !, cpp_unset_p(A, U), cpp_unset_v(B, U).
cpp_unset_v(call(id(N), As), U) --> !, { cpp_unset_params(N, As, Ts0), ( cpp_unset_copies(N), Ts0 = [T1|_] -> Ts = [T1, val] ; Ts = Ts0 ) },
    ( { As = [addr(P)|As1], cpp_unset_root(P, F, _), memberchk(F-K, U), atom(N), K = class(X), atom(X), atom_concat(X, '.', X1), sub_atom(N, 0, _, _, X1) } -> [hit(F, K)], { Ts = [_|Ts1] -> true ; Ts1 = [] }, cpp_unset_as(As1, Ts1, U) ; cpp_unset_as(As, Ts, U) ).
cpp_unset_v(X, _) --> { functor(X, F, _), memberchk(F, [sizeof, sizeof_type, sizeof_expr, alignof_type, alignof_expr, noexcept_expr, typeid, eh_cleanup, base, ptr, ref, rref, fn, arr, compound_lit_type]) }, !.
cpp_unset_v(cast(_, E), U) --> !, cpp_unset_v(E, U).
cpp_unset_v(X, U) --> { X =.. [_|As] }, cpp_unset_vs(As, U).
%% a place: a reference that is not bound yet is read all the same
cpp_unset_p(arrow(id(this), F), U) --> !, ( { memberchk(F-ref, U) } -> [hit(F, ref)] ; [] ).
cpp_unset_p(member(P, _), U) --> !, cpp_unset_p(P, U).
cpp_unset_p(cond(C, A, B), U) --> !, cpp_unset_v(C, U), cpp_unset_p(A, U), cpp_unset_p(B, U).
cpp_unset_p(comma(A, B), U) --> !, cpp_unset_p(A, U), cpp_unset_p(B, U).
cpp_unset_p(X, U) --> cpp_unset_v(X, U).
%% a member of a field's record that is no array, whose value is read
cpp_unset_scalar(P, M, F, U) :- memberchk(F-K, U), P == arrow(id(this), F), K = class(C), ( C = plain(R) -> ccl_member_type(R, M, T) ; cpp_class_l(C, cls(_, Data, _, _, _)), memberchk(member(T, M, _), Data) ), cpp_unset_kind(T, K1), K1 \= arr(_).
%% ... each at its line, the I-th read of the name in the initializer of M: a constructor's own, or a default member initializer's
cpp_unset_say([], _, _, _, _, _).
cpp_unset_say([set(_)|Hs], L, C, Is, M, Ds) :- !, cpp_unset_say(Hs, L, C, Is, M, Ds).
cpp_unset_say([hit(F, K)|Hs], L, C, Is, M, Ds) :- findall(x, member(F, Ds), Xs), length([x|Xs], I), ( K == ref -> W = unset_ref ; W = unset_field ), X =.. [W, F, How],
    ( M \== none, \+ memberchk(init(M, _), Is), catch('$cpp_dmi_line'(C, M, ML), _, fail), integer(ML), ML > 0 -> How = dmi(L), cpp_at_line(ML, cpp_warn(X)) ; How = init(M, I), cpp_at_line(L, cpp_warn(X)) ), cpp_unset_say(Hs, L, C, Is, M, [F|Ds]).
%% THE BASE-VARIANT CONSTRUCTOR AND DESTRUCTOR of a class with a table-reached virtual base (the Itanium ABI's C2 and
%% D2, 0.110): the same body without the virtual base's construction or destruction -- a diamond's path is built by it,
%% the complete object having built the shared base once -- and its tables those of the VTT it is handed (`$vtt', after
%% `this'; cpp_vtt_stores, 0.172). `C.C.k.nv', `C.dtor.0.nv', made beside the complete forms.
cpp_nv_twin(C, F, Goal, F2, [F, F3|Fs], Fs) :- cpp_has_nv_form(C), F = function(_, _, _, _, _, _, _), !,
    nb_setval('$cpp_nv', C), ( catch(Goal, E, (nb_setval('$cpp_nv', none), throw(E))) -> nb_setval('$cpp_nv', none) ; nb_setval('$cpp_nv', none), fail ),
    F2 = function(L2, S2, R2, N2, P2, V2, B2), atom_concat(N2, '.nv', N3), F3 = function(L2, S2, R2, N3, P2, V2, B2),
    ccl_declare(N3, fn(R2, P2, V2)).
cpp_nv_twin(_, F, _, _, [F|Fs], Fs).
cpp_nv_body(C) :- nb_current('$cpp_nv', X), X == C.
%% ... AND ITS CONSTRUCTOR OVER VIRTUAL BASES THAT ANOTHER HAS MADE (1.6.259; [class.base.init]/7, /13): a class over a virtual base that has virtual bases of its own, `A2 : virtual A1' over `A1 : virtual A0',
%% lays A1 whole, and made it by A1's complete constructor, which made A0 by A1's initializer: `A2(int a) : A0(a), A1(a + 2)' gave A0 `a + 3', a wrong value with no word. The most derived class makes
%% each virtual base itself, by its own initializers, in their order (cpp_vb_chain/6), then calls A1's third variant, `N.vbv', the complete one without the construction of A1's virtual bases, which keeps their destruction where the rest throws
cpp_vbv_class(C) :- atom(C), nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), cpp_vbases_of(C, [_|_]).
cpp_vbv_twin(C, F, Goal, F2, [F3|Fs], Fs) :- F = function(_, _, _, _, _, _, _), cpp_vbv_class(C), \+ nb_current('$cpp_rec', item), !,   % (an error of it is said by the first two)
    nb_setval('$cpp_vbv', C), ( catch(Goal, E, (nb_setval('$cpp_vbv', none), throw(E))) -> nb_setval('$cpp_vbv', none) ; nb_setval('$cpp_vbv', none), fail ),
    F2 = function(L2, _, R2, N2, P2, V2, B2), atom_concat(N2, '.vbv', N3), F3 = function(L2, static, R2, N3, P2, V2, B2), ccl_declare(N3, fn(R2, P2, V2)).
cpp_vbv_twin(_, _, _, _, Fs, Fs).
%% ... which another unit's constructor has not: a class of the program's with a constructor that this unit only declares is made by the ABI's base variant, `C2', over the class's own VTT, whose offsets
%% are the same, since the class lies whole; the names of the constructors that the unit defines out of their class ('$cpp_vbv_defs')
cpp_vbv_note(Units) :- findall(X, ( member(unit(Is), Units), cpp_vbv_def(Is, X) ), Xs), sort(Xs, Ys), nb_setval('$cpp_vbv_defs', Ys).
cpp_vbv_def(Is, X) :- member(I, Is), nonvar(I), ( I = ctor_def(_, C, _, _, _, _) -> ( C = scoped(_, X) -> true ; X = C ), atom(X) ; I = namespace(_, _, Js), is_list(Js), cpp_vbv_def(Js, X) ).
cpp_vbv_made(B) :- \+ ( cpp_class(B, cls(_, _, Ms, _, _, _)), member(ctor(_, _, _, _, none), Ms), \+ ( nb_current('$cpp_vbv_defs', Ds), ( sub_atom(B, P, 1, _, '.'), \+ ( sub_atom(B, P1, 1, _, '.'), P1 > P ) -> P2 is P + 1, sub_atom(B, P2, _, 0, S) ; S = B ), ( memberchk(S, Ds) -> true ; memberchk(B, Ds) ) ) ).
cpp_vbv_body(C) :- nb_current('$cpp_vbv', X), X == C.
cpp_vbv_calls(C, Ss, Ts) :- ( cpp_vbv_body(C) -> findall(S, ( member(S, Ss), S = eh_cleanup(_, _) ), Ts) ; Ts = Ss ).
%% the virtual bases inside C's virtual base B, laid whole: chained(C, V), and the calls that make them in their order, Pl B's place
cpp_vb_chained(C, V) :- '$cpp_vbase'(C), \+ '$cpp_nv_base'(C, _), cpp_class_l(C, cls(B, _, _, _, _)), B \== none, cpp_vbv_class(B), cpp_vbases_of(B, Vs), member(V, Vs).
cpp_vb_chain(B, Pl, L, Inits, Cln, Calls) :- cpp_class_l(B, cls(B0, _, _, _, _)), ( '$cpp_vb_holder'(B, _) -> cpp_vb_build_all(B, B0, Vs) ; '$cpp_vbase'(B), B0 \== none -> Vs = [B0] ; Vs = [] ), cpp_vb_chain_(Vs, B0, B, L, Inits, Cln, Calls0), cpp_vb_rebase(Calls0, Pl, Calls).
cpp_vb_chain_([], _, _, _, _, _, []).
cpp_vb_chain_([V|Vs], B0, B, L, Inits, Cln, Calls) :- ( V == B0, '$cpp_vbase'(B) -> cpp_first_base_call(L, B, V, Inits, Call) ; cpp_vb_calls([V], L, B, Inits, Call) ), ( Cln == yes -> cpp_vb_cleanup(V, L, B, B0, Cl) ; Cl = [] ), cpp_vb_chain_(Vs, B0, B, L, Inits, Cln, Calls1), append([Call, Cl, Calls1], Calls).   % (the base variant destroys none of them where it throws)
%% ... the calls written for B's own `this', over its place in C; the arguments are C's
cpp_vb_rebase([], _, []).
cpp_vb_rebase([S|Ss], Pl, [T|Ts]) :- ( S = expr(L, call(id(N), [P|As])) -> cpp_vb_replace(P, Pl, P1), T = expr(L, call(id(N), [P1|As])) ; S = block(Is) -> cpp_vb_rebase(Is, Pl, Js), T = block(Js) ; cpp_vb_replace(S, Pl, T) ), cpp_vb_rebase(Ss, Pl, Ts).
cpp_vb_replace(X, Pl, Y) :- cpp_subst_term(id(this), '$pl', X, X1), cpp_subst_term(this, '$pl', X1, X2), cpp_subst_term('$pl', Pl, X2, Y).
cpp_dtor_fn(L, C, Body, F) :-
    ( Body == none -> true ; cpp_dtor_parts_check(L, C) ), cpp_dtor_name(C, Body, Name), cpp_this_type(C, [], [dying], ThisT), cpp_vtt_params(C, [param(ThisT, this)], Params),
    (   Body == none -> F = declaration(L, none, base([], [void]), [var(Name, fn(base([], [void]), Params, false), none)])
    ;   cpp_with_fsig(fsig(dtor, C, C, none, [], false, [], none), ( cpp_dtor_body(L, C, Body, Body0), cpp_method_body(C, Params, Body0, Body1) )), F = function(L, none, base([], [void]), Name, Params, false, Body1) ).
%% a destructor the library ships is declared twice (0.252): its complete-object form, and its base-object form, `D2', which
%% a base sub-object's destruction calls (cpp_base_dtor_name/3); an unused declaration emits nothing
cpp_base_dtor_decl(C, declaration(L, S, R, [var(N1, FT, I)]), [declaration(L, S, R, [var(N2, FT, I)])]) :- cpp_base_dtor_name(C, N1, N2), N2 \== N1, !.
cpp_base_dtor_decl(_, _, []).
%% a constructor's body: the base's constructor, then every member from its
%% initializer, else its default, in the members' order; then the body
%% A FUNCTION-TRY-BLOCK ([except.pre]/1, [except.handle]/15; 0.201): `C() try : m(x) { ... } catch (...) { ... }' -- the
%% bases, the member initializers and the body under one try, what was built destroyed before a handler is entered (its
%% cleanups inside the try, cpp_member_cleanup/4), and the exception RETHROWN where a handler's end is reached
cpp_ctor_body(L, C, B, Defaults, Inits, fntry(Block, Cs), block([try(L, block(Pre), Cs1)])) :- !,
    cpp_ctor_body(L, C, B, Defaults, Inits, Block, block(Pre)), cpp_fntry_handlers(L, Cs, Cs1).
cpp_ctor_body(L, C, B, Defaults, memberwise(S, Kind), block([]), Out) :- !,                  % the memberwise copy or move (cpp_norm_members_): the initializers written out, then the usual road
    (   '$cpp_union'(C) -> Out = block([expr(L, call(id(memcpy), [cast(ptr([], base([], [void])), id(this)), addr(id(S)), sizeof_type(base([], [typedef(C)]))]))])   % A UNION'S IS ITS BYTES, copied as bytes (0.83's rule for an anonymous union member): as an assignment the two sides were typed by two roads -- basic_string's `__rep' loaded its source as `[0 x i8]' where the slot was `{ i64, [16 x i8] }', which LLVM refused
    ;   cpp_class_l(C, cls(_, Data, _, _, _)),
        findall(init(N, [Src]), ( member(member(MT0, N, _), Data), N \== '$base', N \== '$vptr', N \== anon, ( MT0 = ref(_, _) -> Src = member(id(S), N) ; cpp_instance_src(Kind, MT0, member(id(S), N), Src) -> true ; cpp_memberwise_src(Kind, member(id(S), N), Src) ) ), MInits),
        findall(init(Slot, [ESrc]), ( cpp_extra_slots(C, ESs), member(E-Slot0, ESs), \+ '$cpp_lvb'(C, E, _), ( Slot0 == '$none' -> cpp_written_copy_ctor(E), Slot = E, cpp_empty_base_src(E, Kind, S, ESrc) ; Slot = Slot0, cpp_memberwise_base_src(C, E, Kind, S, member(id(S), Slot), ESrc) ) ), EInits),   % an empty one by its own copy constructor (1.6.196)   % a later VIRTUAL base with the held ones, below (0.172)
        ( B \== none -> cpp_base_src(B, S, BPl), cpp_memberwise_base_src(C, B, Kind, S, BPl, BSrc), Inits0 = [init(B, [BSrc])|MInits] ; Inits0 = MInits ),
        findall(init(V, [VSrc]), ( ( '$cpp_vb_holder'(C, V) ; cpp_vb_chained(C, V) ), cpp_memberwise_base_src(C, V, Kind, S, _, VSrc0), cpp_vbase_src(V, Kind, S, VSrc0, VSrc) ), VInits),   % each of several (0.171) -- A DIAMOND'S SHARED BASE is copied from the source's (0.135), never default-built -- reached through the source's table (0.163): the source may be a sub-object of a larger class, whose virtual base lies where that class put it (`D d2 = e;')
        append(Inits0, EInits, Inits1), append(VInits, Inits1, Inits),
        cpp_memberwise_making(cpp_ctor_body(L, C, B, Defaults, Inits, block([]), Out)) ).   % its parts asked nothing: a defaulted copy whose part does not copy is deleted, no error (0.257)
cpp_ctor_body(L, C, _, _, Inits0, block(Body), block([expr(L, call(id(DName), [id(this)|DArgs1]))|Body1])) :-
    cpp_norm_inits(Inits0, Inits), member(init(N, DRaw), Inits), atom(N), cpp_own_name(C, N), \+ cpp_init_base_path(C, Inits0, N), \+ ( catch(cpp_class_l(C, cls(_, OwnMs, _, _, _)), _, fail), is_list(OwnMs), memberchk(member(_, N, _), OwnMs) ), !, ( cpp_il_marked(DRaw, DVs) -> ( cpp_il_items(C, DVs, Its, _) -> DArgs = [init(Its)] ; DArgs = DVs ) ; DArgs = DRaw ),   % A DELEGATING CONSTRUCTOR (C++11): the other constructor over this, and nothing else initialized -- pair's piecewise constructor delegates to its private one with the index sequences
    ( cpp_ctor(C, DArgs, DName) -> true ; length(DArgs, K), cpp_refuse(L, no_constructor(C, K)) ), ( nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), \+ '$cpp_deleg'(C, L, DName) -> assertz('$cpp_deleg'(C, L, DName)) ; true ), cpp_fill_defaults(DName, DArgs, DArgs0), cpp_ref_args_of(DName, DArgs0, DArgs1),
    ( cpp_dtor(C, Dt) -> Body1 = [eh_cleanup(L, block([expr(L, call(id(Dt), [id(this)]))]))|Body] ; Body1 = Body ).   % ... ITS BODY THAT THROWS DESTROYS THE OBJECT its target completed ([except.ctor]/4; 0.201): the class's destructor, by a cleanup only the unwinding runs
cpp_ctor_body(L, C, B, DefaultsU, Inits00, block(Body), block(['$inits'(PreX)|Body])) :- cpp_union_dflts(C, Inits00, DefaultsU, Defaults0), cpp_dflt_unhide(Defaults0, C, Defaults1), cpp_own_braces_in(C, Inits00, Defaults1, Inits0, Defaults),   % a default member initializer names no parameter (1.6.196)
      % THE PROLOGUE IS ONE STATEMENT (0.258), the program's body after it: the desugaring's own initializations, which ask no deleted assignment (cpp_assign_ask/2)
    cpp_norm_inits(Inits0, Inits1), cpp_injected_base_inits(C, Inits1, Inits2), nb_setval('$cpp_listed', []), cpp_at_line(L, cpp_il_inits(C, Inits2, Inits3)), cpp_inits_known(L, C, B, Inits3, Inits, PreX, Pre), cpp_rc_parts(L, C, B, Inits, PEnd),
    (   '$cpp_vb_holder'(C, _), \+ cpp_nv_body(C)                                          % A DIAMOND'S HOLDER builds the shared base first, where it lies, then stores its tables, so every path's base-variant constructor reaches it -- its own base variant builds none (0.163)
    ->  cpp_vb_build_all(C, B, Vs), ( nb_current('$cpp_rec', item), nb_current('$cpp_rc_parts', p) -> catch(cpp_vb_calls_all(Vs, L, C, B, Inits, VCall), error(not_lowered(_), _), VCall = []) ; cpp_vb_calls_all(Vs, L, C, B, Inits, VCall) ),   % (a part that cannot be made is said by the parts' own check, 1.6.219)
          % every held base, in the order the standard builds them (0.171, 0.173) -- the virtual first base in its place among them (0.175), where it was built first (0.172)
        cpp_vbv_calls(C, VCall, VCall1), cpp_vptr_store(L, C, VStore), append(VCall1, VStore, VPre), append(VPre, Pre00, Pre)
    ;   Pre = Pre00 ),
    (   B \== none, \+ ( cpp_nv_body(C), '$cpp_vbase'(C) ), \+ ( '$cpp_vbase'(C), '$cpp_vb_holder'(C, _) )   % the base variant builds no virtual base, nor does the complete object here that built it first (above)
    ->  cpp_rc_member_init(member(none, B, none), Inits, L, cpp_first_base_call(L, C, B, Inits, FirstCall0), FirstCall0, []), cpp_first_base_cleanup(L, C, B, FCl), ( cpp_vbv_body(C), '$cpp_vbase'(C) -> FirstCall = FCl ; append(FirstCall0, FCl, FirstCall) )   % ... and the base destroyed if what follows throws (0.201)
    ;   FirstCall = [] ),
    ( nb_current('$cpp_rec', item), nb_current('$cpp_rc_parts', p) -> catch(cpp_extra_init_groups(L, C, Inits, ExGs0), error(not_lowered(_), _), ExGs0 = []) ; cpp_extra_init_groups(L, C, Inits, ExGs0) ), cpp_extra_group_cleanups(L, C, ExGs0, ExGs),
    cpp_bases_in_order(C, FirstCall, ExGs, BaseCalls), append(BaseCalls, Pre1, Pre00),   % each base WITH storage of its own, in declaration order
    ( cpp_nv_body(C) -> cpp_vtt_stores(L, C, Store) ; cpp_vptr_store(L, C, Store) ), append(Store, Pre2, Pre1),   % the base variant stores the tables of the VTT it was handed, its bases built (0.172)
    cpp_class_l(C, cls(_, Data0, _, _, _)), cpp_ref_member_lists(L, Data0, Inits0), cpp_ref_member_binds(L, Data0, Inits), cpp_ref_member_temps(L, C, Data0, Inits), cpp_ref_default_temps(L, C, Data0, Inits, Defaults), cpp_part_default_temps(L, C, Data0, Inits, Defaults),
    (   '$cpp_union'(C) -> cpp_union_inits(Data0, Inits, Defaults, Data), cpp_member_inits(Data, Inits, Defaults, L, Pre2, [])
    ;   cpp_member_inits_cl(Data0, Inits, Defaults, L, Pre2, PEnd) ).   % each member destroyed if what follows throws (0.201); a union's members are no object's to destroy
%% a member's braces around a value of its own aggregate class (1.6.196, cpp_own_braces/3)
%% CONSTRUCTORS THAT DELEGATE TO ONE ANOTHER IN A CYCLE ([class.base.init]/6; 1.6.284; clang's CheckDelegatingCtorCycles, an error by its default, said at the unit's end): `A() : A(1) {} A(int) : A() {}' was taken with no
%% word. '$cpp_deleg'(Class, Line, Target) is noted where each is made, and the functions of the units give their names
cpp_deleg_units(Us, Us) :- \+ '$cpp_deleg'(_, _, _), !.
cpp_deleg_units(Us0, Us) :- findall(L-n(N, L, D, C), ( member(unit(Is), Us0), member(function(L, _, _, N, _, _, block([expr(_, call(id(D), [id(this)|_]))|_])), Is), '$cpp_deleg'(C, L, D) ), Ns0), keysort(Ns0, Ns1), findall(X, member(_-X, Ns1), Ns), cpp_deleg_all(Ns, Ns, [], [], Es),
    ( Es == [] -> Us = Us0 ; cpp_deleg_said(Es, Rs), append(Us1, [unit(Js0)], Us0), append(Js0, Rs, Js), append(Us1, [unit(Js)], Us) ), !.
cpp_deleg_units(Us, Us).
cpp_deleg_all([], _, _, _, []).
cpp_deleg_all([n(N, _, _, _)|Ns], All, V0, I0, Es) :- cpp_deleg_walk(N, All, V0, I0, [], V, I, E1), cpp_deleg_all(Ns, All, V, I, Es1), append(E1, Es1, Es).
cpp_deleg_walk(N, All, V0, I0, Cur, V, I, Es) :- memberchk(n(N, L, D, C), All), Cur1 = [N|Cur],
    (   ( \+ memberchk(n(D, _, _, _), All) ; memberchk(D, V0) ) -> append(Cur1, V0, V), I = I0, Es = []
    ;   ( memberchk(D, Cur1) ; memberchk(D, I0) ) -> append(Cur1, I0, I), V = V0, ( memberchk(D, I0) -> Es = [] ; D == N -> Es = [e(C, L, [])] ; memberchk(n(D, L1, _, _), All), cpp_deleg_chain(D, N, All, Cs), Es = [e(C, L, [n(L1, ['it delegates to'])|Cs])] )
    ;   cpp_deleg_walk(D, All, V0, I0, Cur1, V, I, Es) ).
cpp_deleg_chain(X, N, _, []) :- X == N, !.
cpp_deleg_chain(X, N, All, [n(L, ['which delegates to'])|Cs]) :- memberchk(n(X, _, D, _), All), memberchk(n(D, L, _, _), All), cpp_deleg_chain(D, N, All, Cs).
cpp_deleg_said([], []).
cpp_deleg_said([e(C, L, Ns)|Es], Rs) :- cpp_class_bare(C, B), W0 = fault(['constructor for \'', B, '\' creates a delegation cycle [-Wdelegating-ctor-cycles]']), ( Ns == [] -> W = W0 ; W = with_notes(W0, Ns) ),
    ( cpp_rc_on -> nb_setval('$ir_fail_note', none), cpp_rc_err(error(not_lowered(W), where(file, line(L))), [], K), Rs = ['$refused'(L, K)|Rs1] ; cpp_refuse(L, W) ), cpp_deleg_said(Es, Rs1).
cpp_own_braces_in(C, Is0, Ds0, Is, Ds) :- cpp_class_l(C, cls(_, Data, _, _, _)), cpp_own_inits(Is0, Data, Is), cpp_own_defaults(Ds0, Data, Ds).
cpp_own_inits([I0|Is0], Data, [I|Is]) :- !, ( I0 = init(N, [B]), member(member(T, N, _), Data), cpp_own_braces(T, B, E) -> I = init(N, [E]) ; I = I0 ), cpp_own_inits(Is0, Data, Is).
cpp_own_inits(Is, _, Is).
cpp_own_defaults([N-B|Ds0], Data, [N-D|Ds]) :- !, ( member(member(T, N, _), Data), cpp_own_braces(T, B, E) -> D = E ; D = B ), cpp_own_defaults(Ds0, Data, Ds).
cpp_own_defaults(Ds, _, Ds).
%% A CONSTRUCTOR THAT THROWS DESTROYS WHAT IT HAS BUILT ([except.ctor]/3; 0.201): each base and each member with a destructor, once
%% built, is followed by a cleanup that only an exception's unwinding runs, `eh_cleanup(L, Body)' (the lowering's eh_only defer,
%% ir_stmt_(eh_cleanup)), so a throw from a later member's initializer or from the body destroys the built ones in the reverse of
%% their construction, then propagates -- they were left, their destructors never run (`T() : a(1), b(boom(2))' leaked a's string).
%% The destructor called is the one the class's own destructor calls for that sub-object (cpp_dtor_body/4); a virtual base the
%% complete object built alike (cpp_vb_cleanup/4), and a delegating constructor's completed object by the class's destructor.
cpp_member_inits_cl([], _, _, _, Body, Body).
cpp_member_inits_cl([M|Ds], Inits, Defaults, L, Pre, Body) :- cpp_dmi_line_of(M, Inits, Defaults, L, LM), cpp_rc_member_init(M, Inits, LM, cpp_dmi_at(M, Inits, Defaults, cpp_member_inits([M], Inits, Defaults, LM, Pre, Pre1)), Pre, Pre1), cpp_member_cleanup(M, L, Pre1, Pre2),
    cpp_member_inits_cl(Ds, Inits, Defaults, L, Pre2, Body).
%% A DEFAULT MEMBER INITIALIZER OF TWO USER CONVERSIONS ([class.mem.general]/11, [over.best.ics]/4; 1.6.114): `struct M { Plain p =
%% Tag{1}; };' over `Plain(int)' and `Tag::operator int()' is clang++'s `no viable conversion from 'Tag' to 'Plain'' at the member's
%% line (cpp_copy_init_users/4). The initializer is the reader's, so it is walked, unevaluated, in the class; it built
cpp_dmi_users(MT, E, L) :- nb_getval('$cpp_in_lib', no), ( cpp_class_ctx(Cx) -> true ; Cx = none ), catch(cpp_unevaluated(cpp_expr(Cx, E, E1)), _, fail), !,
    cpp_copy_init_users(initializing, MT, E1, L).
cpp_dmi_users(_, _, _).
%% ... and the member's value that its conversion function alone makes (above): of another class, which no constructor of the member's
%% class takes as it is, nor a constructor template, nor -- the direct road -- a converting constructor through a conversion
cpp_member_conv_fits(K, MT, MC, A) :- \+ '$cpp_mt'(MC, ctor, _, _),   % ... a class with a copy constructor, an assignment or a destructor of its own too, the conversion's value the member itself (1.6.196)
    ( cpp_class_ctx(Cx) -> true ; Cx = none ), catch(cpp_unevaluated(cpp_expr(Cx, A, A1)), _, fail),
    cpp_class_of_type_of(A1, D), D \== MC, \+ cpp_derives(D, MC), \+ cpp_ctor_takes_class(MC, D),
    ( K == direct -> catch(cpp_no_ctor_converts(MC, A1, D), _, fail), How = explicit ; How = implicit ), cpp_conv_by_any_(How, D, MT), !.
%% ... AND A SCALAR'S OR A PLAIN STRUCT'S FROM A VALUE OF ANOTHER CLASS (1.6.214; [class.base.init]/7, [over.match.conv]/1.1): `: i(s)' and `int i{s};' are direct
%% initializations, which an explicit conversion function of the very type serves, `int i = s;' a copy, which it does not (cpp_value_from/4); the first two were
%% `assigning to 'int' from incompatible type 'S'', and so was a value that nothing converts
cpp_member_value(K, MT, E, '$value_from'(K, MT, E)) :- nb_getval('$cpp_in_lib', no), compound(E), \+ ( functor(E, F, _), memberchk(F, [int, uint, long, ulong, llong, ullong, chr, float, floatf, str, init, lambda, bool, neg, new]) ),
    ( cpp_class_ctx(Cx) -> true ; Cx = none ), catch(( cpp_unevaluated(cpp_expr(Cx, E, X)), cpp_value_other(MT, X, _) ), _, fail), !.
cpp_member_value(_, _, E, E).
%% A MEMBER THAT ITS DEFAULT MEMBER INITIALIZER INITIALIZES IS INITIALIZED AT THE INITIALIZER'S LINE (1.6.65; the reader's
%% `dmi_line(N, L)', '$cpp_dmi_line'/3): `X x{};' over `X() = delete' is clang++'s `call to deleted constructor of 'X'' at
%% the member's line, where its refusal named no line (the implicit constructor's statements have none)
cpp_dmi_at(member(_, N, _), Inits, Defaults, G) :- atom(N), \+ memberchk(init(N, _), Inits), memberchk(N-_, Defaults), nb_current('$cpp_class_ctx', C), atom(C),
    catch('$cpp_dmi_line'(C, N, ML), _, fail), !, ( nb_current('$cpp_line', L0) -> true ; L0 = 0 ), nb_setval('$cpp_line', ML),
    ( catch(G, E, ( nb_setval('$cpp_line', L0), throw(E) )) -> nb_setval('$cpp_line', L0) ; nb_setval('$cpp_line', L0), fail ).
cpp_dmi_at(_, _, _, G) :- call(G).
%% ... and its store's statement stands at that line (1.6.106): a bit-field's truncation that the initializer makes is clang++'s
%% warning at the member's line, where it stood at the class's or the constructor's
cpp_dmi_line_of(member(_, N, _), Inits, Defaults, _, ML) :- atom(N), \+ memberchk(init(N, _), Inits), memberchk(N-_, Defaults), nb_current('$cpp_class_ctx', C), atom(C),
    catch('$cpp_dmi_line'(C, N, ML0), _, fail), integer(ML0), ML0 > 0, !, ML = ML0.
cpp_dmi_line_of(_, _, _, L, L).
cpp_member_cleanup(member(MT, N, _), L, [eh_cleanup(L, block(Ss))|Rest], Rest) :- atom(N), N \== '$vptr', cpp_member_dtor(MT, arrow(this, N), L, Ss), Ss \== [], !.
cpp_member_cleanup(_, _, Rest, Rest).
cpp_first_base_cleanup(L, C, B, [eh_cleanup(L, block([expr(L, call(id(BName), BArgs))]))]) :- \+ ( cpp_nv_body(C), '$cpp_vbase'(C) ), cpp_dtor(B, BName0), cpp_nv_dtor(C, B, BName0, BName), BName \== '$no_dtor', !,   % a virtual first base too where this constructor built it, a complete object's (0.201)
    cpp_class_base_place(C, B, BPlace), cpp_vtt_pass(C, B, BName, [BPlace], BArgs).
cpp_first_base_cleanup(_, _, _, []).
cpp_extra_group_cleanups(L, C, Gs0, Gs) :- cpp_extra_slots(C, ESs), cpp_extra_group_cleanups_(ESs, Gs0, L, C, Gs).
cpp_extra_group_cleanups_([E-Slot|ESs], [G0|Gs0], L, C, [G|Gs]) :- !,
    findall(expr(L, call(id(EName), EArgs)), ( \+ '$cpp_lvb'(C, E, _), cpp_dtor(E, EName0), cpp_nv_dtor(C, E, EName0, EName), EName \== '$no_dtor', cpp_extra_place(C, E, Slot, EPl), cpp_vtt_pass(C, E, EName, [EPl], EArgs) ), Ds),
    ( Ds == [] -> G = G0 ; append(G0, [eh_cleanup(L, block(Ds))], G) ), cpp_extra_group_cleanups_(ESs, Gs0, L, C, Gs).
cpp_extra_group_cleanups_(_, Gs, _, _, Gs).
%% the handlers of a constructor's or a destructor's function-try-block: the exception rethrown at each one's end ([except.handle]/15)
cpp_fntry_handlers(_, [], []).
cpp_fntry_handlers(L, [catch(P, block(Bs))|Cs], [catch(P, block(Bs1))|Cs1]) :- !, append(Bs, [expr(L, throw(none))], Bs1), cpp_fntry_handlers(L, Cs, Cs1).
cpp_fntry_handlers(L, [C|Cs], [C|Cs1]) :- cpp_fntry_handlers(L, Cs, Cs1).
%% the first base's constructor over its place, from its initializer in the class, else by its default constructor
cpp_first_base_call(L, C, B, Inits, FirstCall) :-
    ( memberchk(init(B, BArgs), Inits) -> true ; cpp_alias_base_init(C, B, Inits, BArgs) -> true ; BArgs = [] ), ( BArgs = [_|_] -> cpp_listed_narrow(L, B, B, BArgs) ; true ),   % the base named through an ALIAS: `using __base = __optional_iterator_base<_Tp>; ... : __base(in_place, ...)' -- dropped, the base was default-constructed and the optional never engaged
    ( cpp_class_base_place(C, B, BPl00), ( BPl00 == id(this), nb_getval('$cpp_in_lib', no) -> BPl0 = cast(ptr([], base([], [typedef(B)])), cast(ptr([], base([], [void])), id(this))) ; BPl0 = BPl00 ),   % an empty base's place as the base's (1.6.214): `Leaf<0, Empty>{e}' beside `Leaf<1, int>{x}' was `member 'v' found in multiple base classes'
        cpp_base_agg(L, B, deref(BPl0), BArgs, Inits, FirstCall) -> true
    ; BArgs == [], cpp_abstract_vbase(C, B), cpp_no_default_ctor(B) -> FirstCall = []   % AN ABSTRACT CLASS'S COMPLETE CONSTRUCTOR NEVER RUNS ([class.abstract]/3; 1.6.62): its virtual base is the derived object's to build -- asked before the base's constructor, whose misfit is an error (1.6.214)
    ; cpp_at_line(L, cpp_base_ctor(B, BArgs, BName0)) -> ( '$cpp_nv_base'(C, B) -> atom_concat(BName0, '.nv', BName) ; BName = BName0 ), cpp_fill_defaults(BName0, BArgs, BArgs1), cpp_class_base_place(C, B, BPlace), cpp_vtt_pass(C, B, BName, [BPlace|BArgs1], CArgs), ( '$cpp_vbase'(C), \+ '$cpp_nv_base'(C, B), cpp_vbv_class(B) -> ( cpp_vbv_made(B) -> cpp_vb_chain(B, BPlace, L, Inits, no, Ch), atom_concat(BName, '.vbv', BV), append(Ch, [expr(L, call(id(BV), CArgs))], FirstCall) ; cpp_vb_chain(B, BPlace, L, Inits, yes, Ch), atom_concat(BName, '.nv', BV), cpp_vtt_name(B, VTT), cpp_vtt_declare(B, VTT), append(Ch, [expr(L, call(id(BV), [BPlace, addr(index(id(VTT), int(0)))|BArgs1]))], Ch1), FirstCall = [block(Ch1)] ) ; FirstCall = [expr(L, call(id(BName), CArgs))] )
    ; cpp_base_born(B, BArgs) -> cpp_class_base_place(C, B, BPl1), ( BPl1 = addr(BP) -> true ; BP = deref(BPl1) ), cpp_zero_fill(base([], [typedef(B)]), BP, L, FirstCall, [])
    ; BArgs == [], \+ cpp_no_default_ctor(B) -> FirstCall = []
    ; cpp_refuse(L, base_constructor(B)) ).
%% A BASE THAT NO CONSTRUCTOR MAKES AND THAT HOLDS AN INSTANCE'S OBJECT IS BORN ZERO, as such a member is (0.297; 1.6.214): `struct d : b {
%% int k; d() { k = 1; } };' over `struct b { vector<int> v; };' left its garbage
cpp_base_born(B, BArgs) :- BArgs == [], \+ nb_current('$cpp_memberwise', yes), ccl_holds_instance(base([], [typedef(B)])), \+ cpp_no_default_ctor(B).
%% THE VIRTUAL BASES IN THE ORDER THE STANDARD BUILDS THEM, the class's virtual first base among them (0.175): a nearly empty primary
%% written after another virtual base -- `XJ2 : virtual K, virtual I' -- is built after K and destroyed before it, though it lies first
cpp_vb_build_all(C, B, Vs) :- findall(V, '$cpp_vb_holder'(C, V), Hs0), ( '$cpp_vbase'(C), B \== none -> Hs = [B|Hs0] ; Hs = Hs0 ),
    cpp_vb_post(C, P), findall(V, ( member(V, P), memberchk(V, Hs) ), Vs1), findall(V, ( member(V, Hs), \+ memberchk(V, Vs1) ), Rest), append(Vs1, Rest, Vs).
cpp_vb_calls_all([], _, _, _, _, []).
cpp_vb_calls_all([V|Vs], L, C, B, Inits, Calls) :- ( V == B, '$cpp_vbase'(C) -> cpp_first_base_call(L, C, B, Inits, Call) ; cpp_vb_calls([V], L, C, Inits, Call) ),
    cpp_vb_cleanup(V, L, C, B, Cl), append(Call, Cl, Call1),   % ... each DESTROYED IF WHAT FOLLOWS THROWS ([except.ctor]/3; 0.201), as a base and a member are (cpp_member_cleanup/4)
    cpp_vb_calls_all(Vs, L, C, B, Inits, Calls0), append(Call1, Calls0, Calls).
cpp_vb_cleanup(V, L, C, B, Cl) :-
    (   V == B, '$cpp_vbase'(C) -> cpp_first_base_cleanup(L, C, B, Cl)   % the virtual first base where the destructor destroys it (cpp_dtor_body/4's FirstDtor)
    ;   findall(expr(L, call(id(VName), VArgs)), ( cpp_dtor(V, VName0), cpp_vb_place(C, V, VPl), cpp_vb_dtor_name(V, VName0, VName), VName \== '$no_dtor', cpp_vtt_vpass(C, V, VName, [VPl], VArgs) ), D),
        ( D == [] -> Cl = [] ; Cl = [eh_cleanup(L, block(D))] ) ).
cpp_vb_dtors([], _, _, _, _, []).
cpp_vb_dtors([V|Vs], L, C, B, FirstDtor, Out) :-
    (   V == B, '$cpp_vbase'(C) -> D = FirstDtor
    ;   findall(expr(L, call(id(VName), VArgs)), ( cpp_dtor(V, VName0), cpp_vb_place(C, V, VPl), cpp_vb_dtor_name(V, VName0, VName), VName \== '$no_dtor', cpp_vtt_vpass(C, V, VName, [VPl], VArgs) ), D) ),
    cpp_vb_dtors(Vs, L, C, B, FirstDtor, Out0), append(D, Out0, Out).
%% the held virtual bases built where they lie, each from its initializer in the class, else by its default constructor
cpp_vb_calls([], _, _, _, []).
cpp_vb_calls([V|Vs], L, C, Inits, Calls) :- cpp_vb_place(C, V, VPl),
    ( memberchk(init(V, VArgs), Inits) -> true ; VArgs = [] ),
    (   VArgs == [], cpp_abstract_class(C), catch(cpp_ctor_none(call, V, []), _, fail) -> Call = []   % ... a held one alike (1.6.214)
    ;   cpp_base_agg(L, V, deref(VPl), VArgs, Inits, Call) -> true
    ;   cpp_at_line(L, cpp_base_ctor(V, VArgs, VName0)) -> cpp_fill_defaults(VName0, VArgs, VArgs1),
        ( cpp_vb_nv(V) -> atom_concat(VName0, '.nv', VName), cpp_vtt_vpass(C, V, VName, [VPl|VArgs1], CArgs) ; VName = VName0, CArgs = [VPl|VArgs1] ),   % one with virtual bases of its own by its base variant and its part of the VTT (0.173)
        Call = [expr(L, call(id(VName), CArgs))]
    ;   VArgs == [], \+ cpp_no_default_ctor(V) -> Call = []
    ;   VArgs == [], cpp_abstract_class(C) -> Call = []   % ... nor does any held one's (1.6.62)
    ;   cpp_refuse(L, base_constructor(V)) ),
    cpp_vb_calls(Vs, L, C, Inits, Calls0), append(Call, Calls0, Calls).
%% where a held virtual base lies in the complete object: its member, an empty one the object's own address (0.172) -- by a cast
%% through `void *', which takes no base route: the base is built before any table is stored (0.173)
cpp_vb_place(C, V, addr(arrow(this, VN))) :- cpp_empty_held(C, V), !, cpp_vb_name(C, V, VN).   % an empty one the class holds at its member (0.235)
cpp_vb_place(C, V, P) :- cpp_empty_class(V), !, cpp_empty_vb_place(C, V, P).
cpp_vb_place(C, V, P) :- ( cpp_vb_at_self(C, V) -> P = cast(ptr([], base([], [typedef(V)])), cast(ptr([], base([], [void])), id(this))) ; '$cpp_vb_claim'(C, V, H) -> cpp_poly_access(H, Acc), P = cast(ptr([], base([], [typedef(V)])), cast(ptr([], base([], [void])), addr(Acc))) ; cpp_vb_name(C, V, VN), P = addr(arrow(this, VN)) ).   % ... a claimed one at its claimant's address (0.174), one at the class's own address there (0.178)
cpp_memberwise_src(copy, E, E).
cpp_memberwise_src(move, E, move(E)).
%% ... of a member that is an instance's object (1.6.214): its clone, and a move takes its bytes and leaves the zero, the empty object, behind, which the
%% source's destructor finds
cpp_instance_src(copy, MT, E, call(id(F), [addr(E)])) :- cpp_clone_of(MT, F), !.
cpp_instance_src(move, MT, E, stmt_expr(block([declaration(0, none, MT, [var(V, MT, E)]), expr(0, call(id(memset), [addr(E), int(0), sizeof_type(MT)])), expr(0, id(V))]))) :- cpp_clone_of(MT, _), !,
    ccl_gensym('$took', V), ccl_declare(V, MT).
%% THE SOURCE OF A BASE in a memberwise copy or move: its slot, or -- for a diamond's path, whose slot is the base-variant struct
%% `B.nv' -- the source itself cast to the base (0.135; the base's copy constructor takes a B, which `B.nv' is not:
%% `base_constructor(B)' refused the implicit copy of every diamond)
cpp_empty_base_src(B, Kind, S, Src) :- ( Kind == copy -> cpp_copy_src_ref(B, CR), Src = ccast(static, CR, id(S)) ; Src = move(ccast(static, ref([], base([], [typedef(B)])), id(S))) ).
cpp_memberwise_base_src(C, B, Kind, S, _, Src) :- '$cpp_nv_base'(C, B), !,
    ( Kind == copy -> cpp_copy_src_ref(B, CR), Src = ccast(static, CR, id(S)) ; Src = move(ccast(static, ref([], base([], [typedef(B)])), id(S))) ).
cpp_memberwise_base_src(_, _, Kind, _, Pl, Src) :- cpp_memberwise_src(Kind, Pl, Src).
cpp_vbase_src(V, Kind, S, _, Src) :- ( Kind == copy -> cpp_copy_src_ref(V, CR), Src = ccast(static, CR, id(S)) ; Src = move(ccast(static, ref([], base([], [typedef(V)])), id(S))) ).   % the source as its virtual base, a conversion the lowering takes through its table
%% ... a class as the source of a copy, const by its referent (1.6.283): the program's defaulted copy over a virtual base was `binding reference of type 'B0' to value of type 'const M' drops 'const' qualifier'
cpp_copy_src_ref(B, T) :- ( nb_getval('$cpp_in_lib', no), atom(B), \+ cpp_lib_class(B) -> T = ref([], base([const], [typedef(B)])) ; T = ref([const], base([], [typedef(B)])) ).
cpp_extra_inits(L, C, Inits, Ss) :- cpp_extra_slots(C, BSs), cpp_extra_inits_(BSs, L, C, Inits, Ss).
%% the bases after the first, in their order, each with its slot, or `$none' for an EMPTY one (1.6.196; [class.base.init]/13.2, [class.dtor]/8): it takes no bytes,
%% and its constructor and its destructor run all the same -- `struct A : M, Z {}' over an empty Z with both ran neither, with no word
cpp_extra_slots(C, BSs) :- ( '$cpp_extra'(C, Es) -> findall(E-Slot, ( member(E, Es), ( '$cpp_base_slot'(C, E, S) -> Slot = S ; cpp_empty_class(E), \+ cpp_lib_class(E), Slot = '$none' ) ), BSs) ; findall(B-Slot, '$cpp_base_slot'(C, B, Slot), BSs) ).
cpp_extra_place(C, E, '$none', P) :- !, cpp_empty_base_place(C, E, P).
cpp_extra_place(_, _, Slot, addr(arrow(this, Slot))).
cpp_empty_base_place(C, E, P) :- cpp_empty_base_place(C, E, id(this), P).
cpp_empty_base_place(C, E, Obj, cast(ptr([], base([], [typedef(E)])), P)) :-
    ( catch(( ccl_tag(C, Ms), ccl_members_layout(Ms, Lays, _, _), memberchk(lay('$empty'(E), _, O, empty), Lays) ), _, fail), O > 0 -> P = bin('+', cast(ptr([], base([], [char])), Obj), int(O)) ; P = cast(ptr([], base([], [void])), Obj) ).
cpp_extra_init_groups(L, C, Inits, Gs) :- cpp_extra_slots(C, BSs), cpp_extra_groups_(BSs, L, C, Inits, Gs).
cpp_extra_groups_([], _, _, _, []).
cpp_extra_groups_([BS|BSs], L, C, Inits, [G|Gs]) :- cpp_extra_inits_([BS], L, C, Inits, G), cpp_extra_groups_(BSs, L, C, Inits, Gs).
%% ... each named directly, by its slot, or THROUGH AN ALIAS as the first base may be (cpp_alias_base_init), and
%% never silently: libc++ 18's `__compressed_pair() : _Base1(__value_init_tag()), _Base2(__value_init_tag())' names
%% both bases through `using _Base2 = __compressed_pair_elem<_T2, 1>', and a findall that merely FAILED on the second
%% left it unconstructed -- a base with constructors and no default one given no initializer is refused now
%% (base_constructor), as the first base has been
cpp_extra_inits_([], _, _, _, []).
cpp_extra_inits_([B-_|BSs], L, C, Inits, Ss) :- '$cpp_lvb'(C, B, _), !, cpp_extra_inits_(BSs, L, C, Inits, Ss).   % a later VIRTUAL base: built by the complete object, first (cpp_vb_calls; 0.172)
cpp_extra_inits_([B-'$none'|BSs], L, C, Inits, Ss) :- !, ( memberchk(init(B, BArgs), Inits) -> true ; cpp_alias_base_init(C, B, Inits, BArgs) -> true ; BArgs = [] ),
    (   BArgs == [], nb_current('$cpp_memberwise', yes) -> Ss = Ss1   % a copy of one whose copy is its bytes, none
    ;   ( BArgs \== [] ; cpp_has_ctors(B) ), BArgs \= ['$braced'(_)], cpp_at_line(L, cpp_base_ctor(B, BArgs, BName)) -> cpp_fill_defaults(BName, BArgs, BArgs1), cpp_empty_base_place(C, B, P), Ss = [expr(L, call(id(BName), [P|BArgs1]))|Ss1]
    ;   BArgs == [], cpp_no_default_ctor(B) -> cpp_refuse(L, base_constructor(B))
    ;   Ss = Ss1 ),
    cpp_extra_inits_(BSs, L, C, Inits, Ss1).
cpp_extra_inits_([B-Slot|BSs], L, C, Inits, Ss) :-
    ( memberchk(init(B, BArgs), Inits) -> Wr = yes ; memberchk(init(Slot, BArgs), Inits) -> Wr = yes ; cpp_alias_base_init(C, B, Inits, BArgs) -> Wr = yes ; BArgs = [], Wr = no ),
    ( '$cpp_nv_base'(C, B), \+ cpp_nv_body(C) -> cpp_sec_store(L, C, Slot, St) ; St = [] ),   % a diamond's later path: this class's table for it first, so its base-variant constructor reaches the shared base -- in the base variant the complete object's, stored already (0.163)
    (   cpp_base_agg(L, B, arrow(this, Slot), BArgs, Inits, As) -> append(St, As, St1), append(St1, Ss1, Ss)
    ;   cpp_at_line(L, cpp_base_ctor(B, BArgs, BName0)) -> ( '$cpp_nv_base'(C, B) -> atom_concat(BName0, '.nv', BName) ; BName = BName0 ), cpp_fill_defaults(BName0, BArgs, BArgs1), cpp_vtt_pass(C, B, BName, [addr(arrow(this, Slot))|BArgs1], CArgs), append(St, [expr(L, call(id(BName), CArgs))|Ss1], Ss)
    ;   cpp_base_born(B, BArgs) -> cpp_zero_fill(base([], [typedef(B)]), arrow(this, Slot), L, Zs, Ss1), append(St, Zs, Ss)
    ;   BArgs == [], \+ cpp_no_default_ctor(B) -> append(St, Ss1, Ss)
    ;   cpp_refuse(L, base_constructor(B)) ),
    cpp_extra_inits_(BSs, L, C, Inits, Ss1).
%% A BASE WITH CONSTRUCTORS AND NO DEFAULT ONE MUST BE NAMED BY AN INITIALIZER ([class.base.init]/9: a base no
%% initializer names is default-initialized, and a class with a user-declared constructor, none of which takes no
%% argument, cannot be): refused by name (0.112), where the base was left unconstructed and the comment above said
%% refused. A base with no constructor at all is left alone, as C++ leaves it; a constructor whose parameters all
%% have defaults, a pack, a constructor template that may take nothing and `C() = default' are default constructors.
cpp_no_default_ctor(B) :- cpp_class(B, cls(_, _, Ms, _, _, _)),
    ( memberchk(ctor(_, _, _, _, _), Ms) -> true ; '$cpp_mt'(B, ctor, _, _) ), !,
    \+ '$cpp_default_ctor'(B),
    \+ ( member(ctor(_, _, Ps, _, _), Ms), cpp_arity_fits(Ps, 0) ),
    \+ ( '$cpp_mt'(B, ctor, _, ctor(_, _, Ps2, _, _)), cpp_arity_fits(Ps2, 0) ).
%% A USER-PROVIDED CONSTRUCTOR'S BASES AND MEMBERS THAT NO INITIALIZER NAMES ARE DEFAULT-INITIALIZED, `: m()' value-initializes
%% ([class.base.init]/9), and each part's destructor is potentially invoked ([class.base.init]/12; 1.6.55): a part whose default
%% constructor is not there (cpp_default_fault/2) was left as its bytes -- `Y() {}' over `X x;' with `X() = delete' built -- and
%% a base whose constructors all take arguments was `not lowered yet: base_constructor(B)'. clang++'s words at the constructor's
%% line: the deleted constructor's and the implicitly-deleted one's; `constructor for 'Y' must explicitly initialize the base
%% class 'X' which does not have a default constructor', `... the member 'x' which ...', `... the reference member 'r'' and `...
%% the const member 'c''; `no matching constructor for initialization of 'X'' of `: m()'; and of a part whose destructor is not
%% there, `attempt to use a deleted function'. The program's classes' own constructors alone: the implicit one's parts are asked
%% where its class is default-initialized, and a defaulted copy's are its source's
cpp_ctor_parts_check(L, C, B, Inits) :-
    (   nb_getval('$cpp_in_lib', no), \+ nb_current('$cpp_implicit_ctor', yes), \+ nb_current('$cpp_memberwise', yes), atom(C), \+ cpp_lib_class(C), \+ '$cpp_union'(C),
        ( nb_current('$cpp_line', L0) -> true ; L0 = 0 ), nb_setval('$cpp_line', L), ( nb_current('$cpp_rec', item) -> findall(L-W0, cpp_ctor_part_fault(C, B, Inits, W0), Ws), ( Ws = [_-W] -> true ; Ws = [_, _|_], W = faults(Ws) ) ; cpp_ctor_part_fault(C, B, Inits, W) -> true ; nb_setval('$cpp_line', L0), fail )
    ->  cpp_refuse(L, W)   % each part's in the build that goes on (1.6.219; clang's SetCtorInitializers), where the first alone was said
    ;   true ).
cpp_ctor_part_fault(C, B, Inits, W) :- cpp_direct_bases(C, Bs), ( cpp_vbase_below(C, Base) ; member(Base, Bs) ), atom(Base), cpp_base_named(C, Base, B, Inits, Named),
    (   Named \== args, cpp_default_fault(Base, F) -> cpp_part_fault_words(F, Named, base(C, Base), W)
    ;   cpp_dtor_fault(Base, _) -> cpp_del_dtor(Base), W = deleted_use
    ;   cpp_ctor_part_inacc(C, base(Base), Base, Named, Inits, W) -> true ).
cpp_ctor_part_fault(C, _, Inits, W) :- cpp_class(C, cls(_, Data, _, _, Defaults, _)), member(member(MT, N, _), Data), atom(N), \+ sub_atom(N, 0, 1, _, '$'),
    ( memberchk(init(N, As), Inits) -> ( As == [] -> Named = empty ; Named = args ) ; memberchk(N-_, Defaults) -> Named = args ; Named = no ),
    (   Named == no, cpp_part_default_gone(MT, N, ref(_)) -> cpp_noted(ctor_init_ref(C, N), [n(member(C, N), ['declared here'])], W)
    ;   Named == no, cpp_part_default_gone(MT, N, const(_)) -> cpp_noted(ctor_init_const(C, N), [n(member(C, N), ['declared here'])], W)
    ;   Named \== args, cpp_part_class(MT, MC), cpp_default_fault(MC, F) -> cpp_part_fault_words(F, Named, member(C, N, MC), W)
    ;   Named \== args, \+ cpp_part_class(MT, _), cpp_part_default_gone(MT, N, member(N)), cpp_object_class(MT, _, _, Cl), arg(1, Cl, MC), atom(MC) -> cpp_part_fault_words(implicit(none), Named, member(C, N, MC), W)   % ... a plain struct's or union's, no class of the registry (1.6.214): `Zr z;' of a reference member was built
    ;   Named == no, cpp_part_class(MT, MC), cpp_lib_default_none(MC) -> cpp_noted(ctor_init_member(C, N), [n(member(C, N), ['member is declared here'])], W)   % ... a library class's that no constructor of it makes with no argument (1.6.157)
    ;   cpp_part_class(MT, MC), cpp_dtor_fault(MC, _) -> cpp_del_dtor(MC), W = deleted_use
    ;   cpp_part_class(MT, MC), cpp_ctor_part_inacc(C, field(N), MC, Named, Inits, W) -> true
    ;   cpp_part_class(MT, MC), cpp_part_dtor_gone(MC) -> cpp_del_dtor(MC), W = deleted_use ).
%% ... AND A PART WHOSE CONSTRUCTOR OR DESTRUCTOR THE CLASS CANNOT REACH (1.6.214; [class.access]/6): `field of type 'D' has private default constructor' and `base class 'C' has private copy
%% constructor' at the constructor's line, by the function that the initializer chooses, with `declared private here'; a user's destructor asks its parts' destructors
cpp_ctor_part_inacc(C, Part, P, Named, Inits, W) :- once('$cpp_sacc'(_, _, _, _, _)),
    (   Named == args -> Part =.. [_, N], ( memberchk(init(N, As), Inits) -> true ; Part = base(_), cpp_alias_base_init(C, P, Inits, As) ), length(As, Len),
        ( As = [A], catch(cpp_class_of_type_of(A, D), _, fail), cpp_class_fits(D, P) -> ( cpp_arg_lvalue(A) -> K = copy ; K = move ) ; K = args(Len), \+ ( '$cpp_ctor_acc'(P, _, Ps1, A1, _), cpp_arity_fits(Ps1, Len), ( A1 == (public) ; A1 == protected, Part = base(_) ) ), \+ '$cpp_mt'(P, ctor, _, _) )
    ;   K = default ),
    cpp_inacc_words(C, K, Part, P, W), !.
cpp_ctor_part_inacc(C, Part, P, _, _, W) :- cpp_inacc_words(C, dtor, Part, P, W).
cpp_inacc_words(C, K, Part, P, W) :- cpp_inacc(C, K, Part, P, L-N, A), cpp_special_words(K, KW), ( Part = base(_), cpp_vbase_below(C, P) -> Part1 = vbase(P) ; Part1 = Part ), cpp_noted(part_access(Part1, P, A, KW), [n(in(P, L), [N])], W).
cpp_dtor_parts_check(L, C) :- nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), \+ '$cpp_union'(C), nb_setval('$cpp_line', L), cpp_gone_part(C, _, Part, T, _), cpp_part_class(T, P), ( catch(cpp_dtor_fault(P, _), _, fail) -> cpp_del_dtor(P), W = deleted_use ; cpp_inacc_words(C, dtor, Part, P, W) ), !, cpp_refuse(L, W).
cpp_dtor_parts_check(_, _).
%% A MEMBER OF A LIBRARY CLASS WITH NO DEFAULT CONSTRUCTOR ([class.base.init]/9, [class.default.ctor]; 1.6.157): a constructor of the
%% program's class that names no initializer of it, `struct W { std::reference_wrapper<int> r; W() {} };', is clang++'s `constructor
%% for 'W' must explicitly initialize the member 'r' which does not have a default constructor'. It was `not lowered yet:
%% member_not_constructed(r, 'reference_wrapper.int', 0)': a library class's own faults are not asked (cpp_default_fault/2), and
%% here its constructors are: none takes no argument, and it is no class of nothing to construct (cpp_member_inits/6's roads)
cpp_lib_default_none(MC) :- atom(MC), cpp_lib_class(MC), cpp_has_ctors(MC), \+ cpp_trivial_default(MC), \+ catch(cpp_ctor(MC, [], _), _, fail).
%% how an initializer names the base: `args', `empty' for `: B()', `no' for none -- by its name, an alias, or its slot
cpp_base_named(C, Base, B, Inits, Named) :-
    (   memberchk(init(Base, As), Inits) -> true
    ;   '$cpp_base_slot'(C, Base, Slot), memberchk(init(Slot, As), Inits) -> true
    ;   Base == B, cpp_alias_base_init(C, B, Inits, As) -> true
    ;   cpp_alias_base_init(C, Base, Inits, As) -> true
    ;   As = none ),
    ( As == none -> Named = no ; As == [] -> Named = empty ; Named = args ).
cpp_part_fault_words(deleted(Why), Nd, Part, deleted_call(ctor, A, Why)) :- cpp_part_of(Part, MC), cpp_part_words(Part, MC, A), cpp_del_default(MC), ( Nd == empty -> true ; cpp_del_field(Part) ).
cpp_part_fault_words(implicit(_), Nd, Part, deleted_call(implicit_default, A, none)) :- cpp_part_of(Part, MC), cpp_part_words(Part, MC, A), cpp_gone_note(implicit_default, default, A, MC), ( Nd == empty -> true ; cpp_del_field(Part) ).   % (a part that `z()' names has no field's note, and an array's word is the array's, 1.6.214)
cpp_part_fault_words(none, empty, Part, W) :- cpp_part_of(Part, MC), cpp_ctor_notes(call, MC, [], Ns), cpp_noted(no_matching_ctor(MC), Ns, W).
cpp_part_fault_words(none, no, base(C, Base), W) :- dr_class_spelled(Base, S), cpp_noted(ctor_init_base(C, Base), [n(class(Base), ['''', S, ''' declared here'])], W).
cpp_part_fault_words(none, no, member(C, N, MC), W) :- dr_class_spelled(MC, S), cpp_noted(ctor_init_member(C, N), [n(member(C, N), ['member is declared here']), n(class(MC), ['''', S, ''' declared here'])], W).
%% ... a deleted constructor's notes begin with the member that it would make (1.6.214)
cpp_del_field(member(C, N, _)) :- nb_current('$cpp_line', L), catch(( '$cpp_del_note'(K, S, L, Ns), \+ Ns = [n(_, ['default constructed field '''|_])|_] ), _, fail), !, retract('$cpp_del_note'(K, S, L, Ns)), assertz('$cpp_del_note'(K, S, L, [n(member(C, N), ['default constructed field ''', N, ''' declared here'])|Ns])).
cpp_del_field(_).
cpp_part_of(base(_, B), B).
cpp_part_of(member(_, _, MC), MC).
cpp_part_words(member(C, N, MC), _, A) :- cpp_rc_data(C, N, T), catch(once(ccl_resolve_type(T, R)), _, fail), R = arr(_, _), cpp_object_words(T, R, MC, A), !.
cpp_part_words(_, MC, MC).
%% the implicit default constructor's body, made with its class (cpp_implicit_ctor_/5)
cpp_implicit_making(G) :- ( nb_current('$cpp_implicit_ctor', W) -> true ; W = no ), nb_setval('$cpp_implicit_ctor', yes),
    (   catch(G, X, ( nb_setval('$cpp_implicit_ctor', W), throw(X) )) -> nb_setval('$cpp_implicit_ctor', W) ; nb_setval('$cpp_implicit_ctor', W), fail ).
%% AN INITIALIZER THAT NAMES NOTHING THE CLASS HAS IS REFUSED, never dropped (0.100): the base (by its name, its alias
%% or its slot), a data member (an anonymous union's through its hop), a class named as a base; anything else is
%% `unknown_initializer', where a silent drop left the object unconstructed and the defect surfaced as garbage at run time
%% -- IN CLANG++'S WORDS IN THE PROGRAM'S CODE (1.6.214; [class.base.init]/2), each a statement of the constructor's where the build goes on, before the initializations (S0 to S): a
%% name of no member and of no type, a class that is no base of its class, which was taken, and a type that is no class
cpp_inits_known(_, _, _, [], [], S, S).
cpp_inits_known(L, C, B, [init(N, As)|Is], Js, S0, S) :- atom(N), ( cpp_init_fault(C, B, N, W) -> true ; cpp_init_args_fault(C, N, As, W) ), !, ( sub_atom(C, _, _, _, '.local_') -> Fn = C ; Fn = file ), E = error(not_lowered(W), where(Fn, line(L))), ( nb_current('$cpp_rec', item) -> nb_setval('$ir_fail_note', none), cpp_rc_refused(L, none, E, [], R), S0 = [R|S1] ; cpp_refuse(L, W) ), cpp_inits_known(L, C, B, Is, Js, S1, S).
cpp_inits_known(L, C, B, [I|Is], [I|Js], S0, S) :- cpp_inits_known(L, C, B, Is, Js, S0, S).
%% ... a base's own member named by a derived class's initializer (1.6.214; [class.base.init]/2): `struct A : B { A() : k(3) { } };' over B's k gave k the 3
cpp_init_fault(C, _, N, fault(['member initializer \'', N, '\' does not name a non-static data member or base class'])) :- nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), catch(cpp_data_member(C, N, [H|_]), _, fail), ( H == '$base' -> true ; '$cpp_base_slot'(C, _, H) ), \+ '$cpp_base_slot'(C, N, _), !.
cpp_init_fault(C, B, N, W) :- nb_getval('$cpp_in_lib', no), N \== B, N \== C, \+ catch(cpp_data_member(C, N, _), _, fail), \+ '$cpp_base_slot'(C, N, _), \+ '$cpp_base_slot'(C, _, N), \+ '$cpp_vb_holder'(C, N), \+ cpp_lib_class(C),
    (   catch(cpp_class_l(N, _), _, fail) -> ( \+ cpp_derives(C, N) -> true ; catch(cpp_vb_post(C, Vbs), _, fail), \+ memberchk(N, Vbs), \+ ( catch(cpp_direct_bases(C, Dbs), _, fail), memberchk(N, Dbs) ) ), \+ catch(cpp_class_typedef(C, N, _, _), _, fail), dr_class_spelled(N, NS), dr_class_spelled(C, CS), W = fault(['type \'', NS, '\' is not a direct or virtual base of \'', CS, '\''])
    ;   \+ catch(cpp_class_typedef(C, N, _, _), _, fail), catch(ccl_typedef_of(N, T0), _, fail) -> catch(ccl_resolve_type(T0, T), _, fail), ( ccl_is_arith(T) ; T = ptr(_, _) ), !, ir_type_aka(base([], [typedef(N)]), A), atomic_list_concat([A0|As], ' (aka ', A), atomic_list_concat(As, ' (aka ', A1),
        ( As = [] -> Ws = ['\'', A, '\''] ; atom_concat(A2, ')', A1) -> Ws = ['\'', A0, '\' (aka \'', A2, '\')'] ; Ws = ['\'', A, '\''] ), append(['constructor initializer '|Ws], [' does not name a class'], Wf), W = fault(Wf)
    ;   \+ cpp_init_known(C, B, N), W = fault(['member initializer \'', N, '\' does not name a non-static data member or base class']) ), !.
cpp_init_fault(C, B, N, unknown_initializer(C, N)) :- \+ cpp_init_known(C, B, N).
%% ... and what a scalar and an array take between the parentheses (1.6.214): `k(a, 3)' took the a, and `a(3)' the first element
cpp_init_args_fault(C, N, As, fault([W])) :- nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), is_list(As), catch(cpp_class_l(C, cls(_, Data, _, _, _)), _, fail), memberchk(member(T0, N, _), Data), catch(cpp_in_class(C, cpp_type(T0, T1)), _, fail), catch(ccl_resolve_type(T1, T), _, fail),
    (   As = [A1, _|_], \+ A1 = '$braced'(_), ( ccl_is_arith(T) -> true ; T = ptr(_, _) ) -> W = 'excess elements in scalar initializer'
    ;   T = arr(_, E), As = [A], \+ ( nb_current('$cpp_listed', Lst), ck_sub_term(Nl, Lst), Nl == N ), compound(A), functor(A, F, _), memberchk(F, [int, float, chr, id, bin, neg, uint, long, ulong, call]), \+ ( A = id(P), catch(ccl_declared(P, PT), _, fail), catch(ccl_resolve_type(PT, arr(_, _)), _, fail) ), ( catch(ccl_resolve_type(E, base(_, [char])), _, fail) -> W = 'array initializer must be an initializer list or string literal' ; W = 'array initializer must be an initializer list' ) ), !.
cpp_init_known(_, B, N) :- N == B, !.
cpp_init_known(C, _, N) :- catch(cpp_data_member(C, N, _), _, fail), !.
cpp_init_known(C, _, N) :- ( '$cpp_base_slot'(C, N, _) ; '$cpp_base_slot'(C, _, N) ), !.
cpp_init_known(C, _, N) :- catch(cpp_class_typedef(C, N, _, _), _, fail), !.
cpp_init_known(C, _, N) :- '$cpp_vb_holder'(C, N), !.                                      % the most derived class names the virtual base it builds
cpp_init_known(_, _, N) :- catch(cpp_class_l(N, _), _, fail), !.
cpp_init_known(C, B, N) :- cpp_ns_typedef_class(N, K), ( K == B ; '$cpp_base_slot'(C, _, K) ; '$cpp_base_slot'(C, K, _) ; '$cpp_vb_holder'(C, K) ), !.   % a base named through a NAMESPACE's typedef (0.201, cpp_alias_base_init/4)
cpp_alias_base_init(C, B, Inits, Args) :- member(init(N, Args), Inits), atom(N), \+ cpp_data_member(C, N, _),
    catch(cpp_class_typedef(C, N, T0, Def), _, fail), catch(cpp_in_class(Def, cpp_type(T0, T)), _, fail), cpp_class_of_type(T, B), !.
%% ... AND THROUGH A NAMESPACE'S TYPEDEF ([class.base.init]/2: a mem-initializer-id names a base by any name of its type;
%% 0.201): libc++'s `class strstream : public iostream' writes `strstream() : iostream(&__sb_) {}' over `typedef
%% basic_iostream<char> iostream;', and the constructor was refused `unknown_initializer(strstream, iostream)'
cpp_alias_base_init(C, B, Inits, Args) :- member(init(N, Args), Inits), atom(N), \+ cpp_data_member(C, N, _),
    \+ catch(cpp_class_typedef(C, N, _, _), _, fail), cpp_ns_typedef_class(N, B), !.
cpp_ns_typedef_class(N, K) :- atom(N), catch(ccl_typedef_of(N, T0), _, fail), catch(cpp_type(T0, T), error(not_lowered(_), _), fail), cpp_class_of_type(T, K).
%% A UNION'S CONSTRUCTOR initializes AT MOST ONE member and leaves every other alone: they share the storage, and
%% default-constructing the rest would both overwrite it and demand a constructor none of them need. libc++'s
%% `__rep(__short __r) : __s(__r) {}' names one of two.
cpp_union_inits(Ds, Inits, Defaults, Ds1) :-
    findall(member(T, N, I), ( member(member(T, N, I), Ds), ( memberchk(init(N, _), Inits) -> true ; memberchk(N-_, Defaults) -> true ; cpp_anon_parts(T, Ns), ( cpp_anon_named(Ns, Inits) -> true ; \+ ( member(member(_, N1, _), Ds), memberchk(init(N1, _), Inits) ), cpp_anon_dmi(Ns) ) ) ), Ds1).   % ... and an anonymous struct's (1.6.214)
%% an initializer naming a base by its template-id names the instance
%% ... a union's default member initializer is ignored where the constructor names a member (1.6.283; [class.base.init]/9.1): `union W { const char *s; int kind = 0; W(const char *p) : s(p) { } };' set kind over s
cpp_union_dflts(C, Inits, Ds0, Ds) :- ( Ds0 \== [], catch('$cpp_union'(C), _, fail), is_list(Inits), member(init(N, _), Inits), atom(N), cpp_class_l(C, cls(_, Data, _, _, _)), memberchk(member(_, N, _), Data) -> Ds = [] ; Ds = Ds0 ).
%% a base of the class's own bare name that a path writes, `struct A : p::A { A(int v) : p::A(v * 2) { } };' in another namespace (1.6.282): it was held for the class's own name, a delegating constructor that calls itself
cpp_init_base_path(C, Inits, N) :- N \== C, member(init(N0, _), Inits), compound(N0), ( N0 = scoped(_, M), M == N -> true ; catch(cpp_base_name(N0, B0), _, fail), B0 == N ), catch(cpp_derives(C, N), _, fail), !.
cpp_norm_inits([], []).
cpp_norm_inits([init(N0, As0)|Is], [init(N, As)|Js]) :- ( atom(N0) -> N = N0 ; cpp_base_name(N0, N) ), cpp_braced_args(N, As0, As), cpp_norm_inits(Is, Js).
cpp_norm_inits([I|Is], [I|Js]) :- cpp_norm_inits(Is, Js).
%% A BRACED MEM-INITIALIZER OF A SCALAR MEMBER NARROWS NOT ([dcl.init.list]/7, [class.base.init]/7; 1.6.79): `S() : m{2.5} {}'
%% over `int m' built, the reader keeping it as `m(2.5)'; the reader marks `m{x}' (`'$braced'(X)') and its item is asked as a
%% braced scalar's is, clang++'s `type 'double' cannot be narrowed to 'int' in initializer list'. A base's or a class
%% member's braces keep their road, the mark taken off
cpp_braced_args(N, ['$braced'(X)], [A]) :- nb_current('$cpp_class_ctx', C), atom(C), cpp_class_l(C, cls(_, Data, _, _, _)), memberchk(member(MT, N, _), Data), cpp_scalar_member_type(MT), \+ cpp_braced_unscalar(MT), !, A = '$narrow_checked'(MT, X).
cpp_braced_args(N, ['$braced'(X)|Xs], As) :- !, ( cpp_braced_agg(N, [X|Xs]) -> findall(item([], A), member(A, [X|Xs]), Items0), ( nb_getval('$cpp_in_lib', no), nb_current('$cpp_class_ctx', C), cpp_class_l(C, cls(_, Data, _, _, _)), ( memberchk(member(MT, N, _), Data) -> true ; MT = base([], [typedef(N)]) ) -> cpp_narrow_marked(MT, Items0, Items) ; Items = Items0 ), As = ['$agg_list'(Items)] ; nb_getval('$cpp_in_lib', no), nb_current('$cpp_class_ctx', C), cpp_class_l(C, cls(_, Data, _, _, _)), memberchk(member(MT, N, _), Data), catch(ccl_resolve_type(MT, arr(_, _)), _, fail), findall(item([], A), member(A, [X|Xs]), Items0), cpp_narrow_marked(MT, Items0, Items) -> findall(V, member(item(_, V), Items), [Y|Ys]), As = ['$braced'(Y)|Ys] ; As = ['$braced'(X)|Xs] ).   % ... the mark kept for the initializer-list constructor (cpp_il_inits/3), which takes it off
%% ... A SCALAR'S BRACED LIST IN PARENTHESES (1.6.196; [dcl.init.general]/16, [class.base.init]/7): `B() : u({7}) {}' over a member
%% `unsigned char u' is clang++'s `cannot initialize non-class type 'unsigned char' with a parenthesized initializer list', at the
%% list; it was `not lowered yet: expr(init(...))'
cpp_braced_args(N, [I], ['$paren_list'(TX, I)]) :- nonvar(I), I = init(_), nb_getval('$cpp_in_lib', no), nb_current('$cpp_class_ctx', C), atom(C), cpp_class_l(C, cls(_, Data, _, _, _)), memberchk(member(MT, N, _), Data),
    cpp_scalar_member_type(MT), \+ cpp_braced_unscalar(MT), ir_type_aka(MT, TX), !.
cpp_braced_args(_, As, As).
%% ... each item at the member that its designator names (1.6.279)
cpp_narrow_designated(T, Is) :- catch(ccl_resolve_type(T, RT), _, fail), RT = base(_, [R]), compound(R), functor(R, F, 2), memberchk(F, [struct, union]), \+ ( cpp_class_of_type(T, C), \+ cpp_aggregate_class(C) ), ccl_members_of(RT, Ms),
    forall(( member(item([field(N)], V), Is), memberchk(member(MT, N, _), Ms) ), cpp_item_at(V, cpp_narrow_list(MT, V))).
%% ... each scalar's item of an aggregate's list is asked as a braced scalar's is (1.6.214; [dcl.init.list]/7): `R(int n) : p{n, 1.5} { }' over `struct P { char c; int k; };' built
cpp_narrow_marked(MT, Is, Js) :- catch(ccl_resolve_type(MT, R), _, fail), R = arr(_, ET), !, ( ( member(item(D, _), Is), D \== [], D \== none ; Is = [item(_, V0)], compound(V0), functor(V0, F, _), memberchk(F, [str, wstr, u8str, u16str, u32str]) ) -> Js = Is ; findall(member(ET, e, none), member(_, Is), Ms), cpp_narrow_marks(Is, Ms, Js) ).
cpp_narrow_marked(MT, Is, Js) :- ( catch(( ccl_resolve_type(MT, R), R = base(_, [struct(_, _)]), \+ ( cpp_class_of_type(MT, C), \+ cpp_aggregate_class(C) ), \+ ( member(item(D, _), Is), D \== [], D \== none ), ccl_members_of(R, Ms) ), _, fail) -> cpp_narrow_marks(Is, Ms, Js) ; Js = Is ).
cpp_narrow_marks([item(D, V)|Is], [member(MT, _, _)|Ms], [item(D, V1)|Js]) :- !,
    ( nonvar(V), V = init(Sub) -> cpp_narrow_marked(MT, Sub, Sub1), V1 = init(Sub1) ; catch(cpp_braced_scalar_type(MT), _, fail), \+ cpp_braced_unscalar(MT) -> V1 = '$narrow_checked'(MT, V) ; V1 = V ), ( V1 == V, V \= init(_) -> Js = Is ; cpp_narrow_marks(Is, Ms, Js) ).
cpp_narrow_marks(Is, _, Is).
%% A BRACED MEM-INITIALIZER OF A CLASS WITH AN INITIALIZER-LIST CONSTRUCTOR ([over.match.list]/1.1, [class.base.init]/7; 1.6.214):
%% `struct A { std::vector<int> w; A() : w{3} {} };' made three zeros, clang++ one 3, `v{1, 2}' one 2, a base's `L{1, 2}' and a
%% delegating `L{1, 2}' the constructor over the items, and a string's `s{'a', 'b'}' a count and a character. The reader marks the
%% braces at the list's first item, `'$braced'(X)', and where an initializer-list constructor of the member's, the
%% base's or the class's own takes the items (cpp_il_braced/3) the one argument is their list; else the items are the arguments, as
%% parentheses' are, the marks taken off
cpp_il_inits(_, [], []).
cpp_il_inits(C, [init(N, As0)|Is], [init(N, As)|Js]) :- !, ( cpp_il_marked(As0, Vs) -> ( cpp_il_target(C, N, T) -> true ; T = none ), cpp_il_args(T, Vs, As), ( As == Vs -> cpp_listed_note(N, Vs) ; true ) ; As = As0 ), cpp_il_inits(C, Is, Js).
cpp_il_inits(C, [I|Is], [I|Js]) :- cpp_il_inits(C, Is, Js).
cpp_il_marked(['$braced'(X)|Xs], [X|Xs]).
%% ... a list that its class's constructor takes is kept with its name, for the narrowing that the constructor asks (1.6.214, cpp_braced_ctor_narrow/2)
cpp_listed_note(N, Vs) :- ( nb_current('$cpp_listed', Ls) -> true ; Ls = [] ), nb_setval('$cpp_listed', [N-Vs|Ls]).
cpp_listed_narrow(L, N, MC, As) :- ( nb_getval('$cpp_in_lib', no), nb_current('$cpp_listed', Ls), member(N1-Vs, Ls), N1 == N, Vs == As, \+ cpp_lib_class(MC) -> cpp_at_line(L, cpp_braced_ctor_narrow(MC, As)) ; true ).
cpp_il_target(C, N, T) :- cpp_class_l(C, cls(_, Data, _, _, _)), memberchk(member(MT, N, _), Data), !, cpp_class_of_type(MT, T).
cpp_il_target(C, N, B) :- cpp_direct_bases(C, Bs), ( member(B, Bs), B == N -> true ; member(B, Bs), cpp_alias_base_init(C, B, [init(N, [])], _) -> true ).
cpp_il_args(T, Vs, [IL]) :- cpp_il_items(T, Vs, Items, ET), !, ( atom(T) -> C = T ; catch(cpp_class_of_type(T, C), _, fail) -> true ; C = none ), cpp_il_of(C, cpp_init_list(ET, Items, IL)).
cpp_il_args(_, Vs, Vs).
cpp_il_items(T, Vs, Items, ET) :- T \== none, cpp_has_ctors(T), findall(item([], V), member(V, Vs), Items), cpp_il_braced(T, Items, ET).
%% AN AGGREGATE'S BRACES IN A MEM-INITIALIZER, A MEMBER'S OR A BASE'S (group F; [class.base.init]/7, [dcl.init.list]/3.4): `: n{3, 5}' and
%% `: B{3}' over `struct B { int x; int y = 4; };' are the aggregate's own list at every level, where the reader's arguments, the same as those of
%% parentheses, were C++20's alone, `no matching constructor' below it, and a base's were refused at every level. The reader marks the list's
%% first item, and the list goes on as `'$agg_list'(Items)'. Parentheses over an aggregate are C++20's (cpp_paren_agg_early/3).
cpp_braced_agg(N, As) :- nb_current('$cpp_class_ctx', C), atom(C), cpp_class_l(C, cls(_, Data, _, _, _)),
    ( memberchk(member(MT, N, _), Data) -> true ; atom(N), MT = base([], [typedef(N)]) ),
    catch(( ccl_resolve_type(MT, R), \+ R = arr(_, _), cpp_paren_aggregate(MT, As) ), _, fail), !.
%% ... a base's list, or its parentheses at C++20: the sub-object built from the items, as a member is; written empty, `S()' over a base with no
%% constructor is value-initialized, zero ([dcl.init.general]/8), which left the storage's garbage in it with no word
cpp_base_agg(L, B, Pl, ['$agg_list'(Items)], _, Ss) :- !, cpp_agg_in_place(base([], [typedef(B)]), Pl, Items, L, Ss, []).
cpp_base_agg(L, B, Pl, [init(Items)], _, Ss) :- nb_getval('$cpp_in_lib', no), cpp_aggregate_class(B), !, cpp_agg_in_place(base([], [typedef(B)]), Pl, Items, L, Ss, []).   % `: V({ "b", 2 })', the copy of the list's object (1.6.196): the list was the first member's, with no word
cpp_base_agg(L, B, Pl, Args, _, Ss) :- Args = [_|_], BT = base([], [typedef(B)]), cpp_paren_aggregate(BT, Args), !,
    ( ccl_std_at_least(20) -> true ; cpp_paren_init_line(B, L, PL), cpp_paren_agg_early(PL, BT, Args) -> true ; true ),
    findall(item([], A), member(A, Args), Items), cpp_member_from(BT, Pl, init(Items), L, Ss, []).
cpp_base_agg(L, B, Pl, [], Inits, Ss) :- memberchk(init(B, []), Inits), \+ cpp_empty_class(B), cpp_aggregate_class(B), cpp_agg_in_place(base([], [typedef(B)]), Pl, [], L, Ss, []).
%% ... built where it lies from its raw items: an aggregate that holds an object with a constructor or a destructor is the prvalue `P{...}' itself
%% (`'$cpp_make'(Place, T, E)'), its items walked as a local's are, so an item `D{63}' is the member and no temporary that dies at once
cpp_agg_in_place(MT, Pl, Items, L, [expr(L, '$cpp_make'(Pl, MT, A))|Rest], Rest) :- cpp_class_of_type(MT, MC), cpp_own_item(Items, MC), Items = [item(_, A)], !.   % `D f{D{32}}': the one item of the class itself (CWG1467)
cpp_agg_in_place(MT, Pl, Items, L, [expr(L, '$cpp_make'(Pl, MT, V))|Rest], Rest) :- nb_getval('$cpp_in_lib', no), cpp_class_of_type(MT, MC),
    ( cpp_dtor(MC, _) -> true ; cpp_agg_member_constructs(MC) -> true ; cpp_implicit_ctor_needed(MC) ), !,
    ( cpp_designated_items(Items) -> V = compound_lit(MT, init(Items)) ; findall(A, member(item(_, A), Items), As), V = braced_temp(call(id(MC), As)) ).   % (a designated list's too, 1.6.214: `: a{.k = K(5)}' moved K(5) out of a temporary)
cpp_agg_in_place(MT, Pl, Items, L, Ss, Rest) :- cpp_member_from(MT, Pl, init(Items), L, Ss, Rest).
cpp_own_item([item(D, A)], MC) :- ( D == [] ; D == none ), nb_getval('$cpp_in_lib', no), A \= init(_), ( nb_current('$cpp_class_ctx', Cx) -> true ; Cx = none ), cpp_prvalue_same(Cx, A, MC), !.
%% ... an array, a reference and a function are no scalars of one braced item (1.6.79, mended after its chain): `first_{0}'
%% zeroes the array (arraybrace.cpp, libc++'s __bitset), `r{x}' binds the reference; and a pack's expansion, `__vals{xs...}', is
%% not marked (the reader), its count known only once it expands (libc++'s mdspan)
cpp_braced_unscalar(MT) :- catch(( cpp_type(MT, T), ccl_resolve_type(T, R) ), _, fail), ( R = arr(_, _) ; R = ref(_, _) ; R = rref(_, _) ; R = fn(_, _, _) ), !.
%% ... AND ONE NAMING A BASE BY ITS TEMPLATE'S NAME, the injected-class-name that a base which is a template's instance declares
%% ([temp.local]/1, /3; 1.6.55): `D() : B(5)' over `struct D : B<int>' was `unknown_initializer(D, B)', where clang++ takes it --
%% a name that is no member, no class and no typedef of the class, and the template of one direct base alone
cpp_injected_base_inits(_, [], []).
cpp_injected_base_inits(C, [init(N, As)|Is], [init(N1, As)|Js]) :- !, ( cpp_injected_base(C, N, K) -> N1 = K ; N1 = N ), cpp_injected_base_inits(C, Is, Js).
cpp_injected_base_inits(C, [I|Is], [I|Js]) :- cpp_injected_base_inits(C, Is, Js).
cpp_injected_base(C, N, K) :- atom(N), \+ catch(cpp_data_member(C, N, _), _, fail), \+ catch(cpp_class_l(N, _), _, fail), \+ cpp_named_type_of(C, N),
    catch(cpp_direct_bases(C, Bs), _, fail), findall(B, ( member(B, Bs), atom(B), catch('$cpp_inst'(B, inst(TN, _)), _, fail), cpp_tmpl_short(TN, N) ), [K]).
%% ... AND A VIRTUAL BASE BY ITS OWN NAME, an indirect one too, where its namespace's path or its instance's name is the desugaring's (1.6.196):
%% `struct D : L, R { D() : Base(9) {} }' over virtual bases `Base' of an unnamed namespace was `unknown_initializer(D, Base)'
cpp_injected_base(C, N, K) :- atom(N), \+ catch(cpp_data_member(C, N, _), _, fail), \+ catch(cpp_class_l(N, _), _, fail), \+ cpp_named_type_of(C, N),
    findall(B, ( ( catch('$cpp_vb_holder'(C, B), _, fail) ; catch(cpp_direct_bases(C, Bs0), _, fail), member(B, Bs0) ), atom(B), ( catch('$cpp_inst'(B, inst(TN, _)), _, fail) -> true ; TN = B ), cpp_tmpl_short(TN, N) ), Bs), sort(Bs, [K]).
%% ... a type of the class by the name, an instance's injected name aside (1.6.214, cpp_class_typedef/4)
cpp_named_type_of(C, N) :- catch(cpp_class_typedef(C, N, T, D), _, fail), \+ T = base([], [typedef(D)]).
cpp_tmpl_short(TN, N) :- TN == N, !.
cpp_tmpl_short(TN, N) :- atom(TN), atomic_list_concat(Ps, '.', TN), last(Ps, N).
%% the class an initializer's argument has, on the RAW expression a constructor's initializer list carries (it is
%% desugared later, with the body): through a `std::move', which is how a guard takes its rollback
%% THE TYPE AN ARGUMENT HAS, wherever the raw form cannot say it: through a `move' in either spelling, and else
%% through the DESUGARED form. A member initializer and a call's arguments are both raw when they are scored, and
%% libc++ writes `__rep_(std::move(__str.__rep_))' -- whose type the inference cannot tell, so every candidate
%% scored the 1 that an unknown type earns and the FIRST constructor won, `__rep(__short)' for a `__rep'.
cpp_arg_type(move(X), T) :- !, cpp_arg_type(X, T).                       % THE MOVE FORMS FIRST: <utility> comes in with
cpp_arg_type(call(scoped(_, move), [X]), T) :- !, cpp_arg_type(X, T).   % every container, so `std::move' is a declared template whose RAW result type would otherwise win
cpp_arg_type(A, tmplfn(F)) :- cpp_fn_template_ref(A, F), !.               % A FUNCTION TEMPLATE'S NAME has no type of its own: a target type gives it one (cpp_deduce_target)
cpp_arg_type(A, T) :- nb_getval('$cpp_in_lib', no), cpp_const_place_type(A, T), !.
cpp_arg_type(A, T) :- ( A = member(_, _) ; A = arrow(_, _) ), ccl_type_of(A, T0), T0 \== unknown, \+ cpp_raw_type(T0), \+ cpp_type_const(T0), cpp_obj_const(A, const), !, ccl_add_quals([const], T0, T).   % A MEMBER OF A CONST OBJECT IS CONST (0.121): `std::forward<const V &>(v).__data' deduces `const _Vp' for the next call, where the inference's type lost the const -- libc++'s variant reached a const alternative through a non-const union
cpp_arg_type(A, T) :- \+ cpp_object_callee(A), \+ cpp_arity_clash(A), ccl_type_of(A, T0), T0 \== unknown, \+ cpp_raw_type(T0), \+ cpp_callee_param_type(A, T0), !, cpp_arg_untagged(T0, T).   % ... but never a type that names a template's own parameter: a call of a FUNCTION TEMPLATE is typed by the inference from the raw signature the summary declares it under (0.49), `std::exchange(__other.__alloc_, nullopt)' as `_T1', and optional's `optional(_Up &&)' then deduced `_Up' as that free name (an allocator built from a `_T1' in the node handle's move constructor); the desugaring below instantiates the call and types it
cpp_arg_type(A, T) :- cpp_walked(A, A1), A1 \== A, ccl_type_of(A1, T0), T0 \== unknown, T = T0.   % in the CALLER's words (cpp_as_callee)
%% ... AN OPERAND AS IT IS WRITTEN IS WALKED ONCE FOR ITS TYPE AND ITS CATEGORY WHILE NOTHING IS DECLARED (1.6.300): an operator asks them nine times of each operand, each a walk of the operand's own operators, so that a bound of
%% six `+' over a constant that is not known yet, `char m[((((((p.sum() + 1) + 2) + 3) + 4) + 5) + 6)];', had not ended after 20 s. The last sixteen, in the program's code
cpp_walked(A, A1) :- cpp_caller_ctx(Ctx, Class), ( cpp_walked_seen(Ctx, Class, A, R0) -> R = R0 ; ccl_global('$cpp_temps', Ts, none),
    ( catch(cpp_in_class(Class, cpp_expr(Ctx, A, A0)), E, ( cpp_trace(lvalue_deep_refused(E)), fail )) -> R = w(A0) ; R = none ), ( Ts == none -> true ; nb_setval('$cpp_temps', Ts) ), cpp_walked_note(Ctx, Class, A, R) ), R = w(A1).
cpp_walked_seen(Ctx, Class, A, R) :- compound(A), nb_current('$cpp_walked', Us), member(u(Ctx0, Class0, A0, G, Sc, R0), Us), A0 == A, Ctx0 == Ctx, Class0 == Class, cpp_ask_gen(G0), G0 == G, nb_getval('$ccl_scope', Sc0), Sc0 == Sc, !, R = R0.
cpp_walked_note(Ctx, Class, A, R) :- compound(A), nb_getval('$cpp_in_lib', no), !, cpp_ask_gen(G), nb_getval('$ccl_scope', Sc),
    ( nb_current('$cpp_walked', Us0) -> ( length(Us0, 16) -> append(Us1, [_], Us0) ; Us1 = Us0 ) ; Us1 = [] ), nb_setval('$cpp_walked', [u(Ctx, Class, A, G, Sc, R)|Us1]).
cpp_walked_note(_, _, _, _).
%% ... an elaborated enumeration's name is the enumeration (1.6.214): `enum E g; f(g);' chose f(int) over f(E); its words keep the key, as they are written
cpp_arg_untagged(base(Q, [enum(N, none)]), T) :- atom(N), nb_getval('$cpp_in_lib', no), catch(ccl_resolve_type(base([], [typedef(N)]), base(_, [E])), _, fail), nonvar(E), ( E = enum(N1, _) ; E = enum_class(N1, _) ), N1 == N, !, T = base(Q, [typedef(N)]).
%% ... and an instance of a member class template, named bare in its class, is the caller's class's (1.6.219): `h(new HT<int>(t))' in a constructor of the class that declares HT was asked in the
%% words of h's class, `not lowered yet: template_without_body('HT')', and of a std::unique_ptr `member_not_constructed(...)', valid programs
cpp_arg_untagged(T0, T) :- cpp_arg_nested(T0), cpp_caller_ctx(_, C), atom(C), C \== none, catch(cpp_in_class(C, cpp_type(T0, T1)), _, fail), !, T = T1.
cpp_arg_untagged(T, T).
cpp_arg_nested(ptr(_, T)) :- cpp_arg_nested(T).
cpp_arg_nested(base(_, [typedef(X)])) :- cpp_template_id(X, N, _), atom(N), catch('$cpp_nested_tmpl'(_, N, _), _, fail), !.
%% THE ADDRESS OF A MEMBER OF A CONST OBJECT POINTS TO A CONST, AN ARRAY MEMBER'S ELEMENTS ARE CONST, AND A VOLATILE OBJECT'S ARE VOLATILE (1.6.214; [expr.ref]/6.2, [basic.type.qualifier]/5): over `const C &r',
%% `a(&r.z)', `a(r.y)' and `b(r.y[1])' called the overloads of `int *' and `int &' with no word, in the program's code, where clang++ calls those of const
cpp_const_place_type(addr(X), ptr([], T)) :- !, cpp_const_place_type(X, T).
cpp_const_place_type(bin(Op, X, Y), ptr([], T)) :- !, ( Op == ('+') -> true ; Op == ('-'), \+ cpp_const_diff(Y) ), cpp_const_place_type(deref(X), T).   % ... less an integer: two pointers' difference is an integer, `&t.a[1] - &t.a[0]' (1.6.218)
cpp_const_place_type(cond(_, A, B), T) :- !, findall(Q, ( member(X, [A, B]), cpp_const_place_type(X, TX), ( TX = ptr(_, E) -> true ; E = TX ), cpp_level_cv(E, Qs0), member(Q, Qs0) ), Qs), Qs \== [],
    catch(ccl_type_of(cond(int(1), A, B), T0), _, fail), T0 \== unknown, ( ccl_resolve_type(T0, ptr(QP, P0)) -> cpp_cv_deep(Qs, P0, P), T = ptr(QP, P) ; cpp_cv_deep(Qs, T0, T) ).
cpp_const_place_type(deref(X), T) :- !, cpp_const_place_type(X, TX), ( TX = arr(_, T) -> true ; TX = ptr(_, T) ).
cpp_const_place_type(A, T) :- ( A = member(_, _) ; A = arrow(_, _) ; A = index(_, _) ), !, catch(ccl_type_of(A, T0), _, fail), T0 \== unknown, \+ cpp_raw_type(T0), findall(Q, cpp_place_cv(A, Q), Qs), Qs \== [], cpp_cv_deep(Qs, T0, T).
cpp_const_diff(Y) :- catch(ccl_type_of(Y, T0), _, fail), catch(ccl_resolve_type(T0, T), _, fail), nonvar(T), ( T = ptr(_, _) ; T = arr(_, _) ), !.
cpp_place_cv(A, const) :- cpp_obj_const(A, const).
cpp_place_cv(A, volatile) :- cpp_place_vol(A).
cpp_place_vol(member(O, N)) :- \+ cpp_member_is_ref(O, N), ( cpp_obj_vol(O, vol) -> true ; cpp_place_vol(O) ).
cpp_place_vol(arrow(P, N)) :- \+ cpp_member_is_ref(deref(P), N), cpp_ptr_vol(P, vol).
cpp_place_vol(index(X, _)) :- cpp_array_place(X), cpp_place_vol(X).
%% the type with these qualifiers too, an array's elements
cpp_cv_deep(Qs, T0, T) :- ccl_resolve_type(T0, R), ( R = arr(K, E0) -> T = arr(K, E), cpp_cv_deep(Qs, E0, E) ; ( cpp_level_cv(R, Q0) -> true ; Q0 = [] ), subtract(Qs, Q0, Q1), ccl_add_quals(Q1, T0, T) ).
%% ... the statement's temporaries as they were (1.6.196): the walk is asked for its type alone, and a temporary that it registered -- a default
%% member initializer's `D{7}' among them -- was destroyed at the statement's end, garbage that nothing had made, with no word
%% A CALL OF A NAMESPACE-SCOPE OBJECT, a customization point (`std::ranges::begin(r)'), is typed by the call the desugaring makes
%% of it, never by the inference (0.132): the table holds the flattened name's FUNCTIONS, libc++'s poison pill `void begin(auto &)
%% = delete;' among them, and the argument was `void' -- subrange's `subrange(ranges::begin(__r), ranges::end(__r))' chose no
%% constructor (lazy_split_view)
cpp_object_callee(call(scoped(Path, F), _)) :- atom(F), Path \== [], \+ catch(cpp_scope_class(Path, _), _, fail), ( catch(cpp_ns_key(Path, F, K), _, fail) -> true ; K = F ), catch(cpp_callable_global(K, _, _), _, fail), !.
%% THE TABLE'S ONE TYPE OF A NAME MAY BE ANOTHER OVERLOAD'S (0.201): a call with more arguments than a function of no ellipsis has
%% parameters is no call of it, and the call the desugaring makes is typed instead -- libc++'s poison pill `void make_error_code() =
%% delete;' (std::__adl_only) answered `std::make_error_code(e)' with void, and `std::error_code ec = std::make_error_code(
%% errc::invalid_argument)' chose no constructor
cpp_arity_clash(call(F, As)) :- ( F = id(N) ; F = scoped(_, N) ), atom(N), is_list(As), ccl_declared(N, fn(_, Ps, V)), is_list(Ps), V \== true, V \= q(true, _),
    length(As, NA), length(Ps, NP), NA > NP, !.
cpp_raw_type(base(_, [typedef(N)])) :- atom(N), \+ ccl_typedef_of(N, _), \+ ccl_tag(N, _), \+ cpp_class_l(N, _), \+ cpp_template(N, _, _), \+ cpp_declared_class(N), \+ catch('$cpp_inst'(N, _), _, fail), !.
cpp_raw_type(base(_, [typedef(X)])) :- cpp_template_id(X, _, Args), member(A, Args), cpp_free_arg(A), !.   % ... AND A TEMPLATE-ID OVER ONE IS RAW TOO, which only a bare name was
cpp_raw_type(base(_, [typedef(scoped(Path, _))])) :- member(S, Path), cpp_template_id(S, _, Args), member(A, Args), cpp_free_arg(A), !.   % ... and the template-id may sit in the PATH: `invoke_result_t<_Fn, _Args...>' is `typename invoke_result<_Fn, _Args...>::type', whose last name is `type' and whose scope carries the free one. A plain namespace segment is an atom and no template-id, so `std::x' is untouched
cpp_raw_type(ref(_, T)) :- cpp_raw_type(T).
cpp_raw_type(rref(_, T)) :- cpp_raw_type(T).
cpp_raw_type(ptr(_, T)) :- cpp_raw_type(T).
%% a template ARGUMENT that is a free name: a plain type naming no typedef, tag, class or template (a template parameter of
%% an enclosing template, unbound), through pointers and references; a value or a template-id is no such thing
cpp_free_arg(base(_, [typedef(N)])) :- atom(N), \+ ccl_typedef_of(N, _), \+ ccl_tag(N, _), \+ cpp_class_l(N, _), \+ cpp_template(N, _, _), \+ cpp_declared_class(N), \+ catch('$cpp_inst'(N, _), _, fail), !.   % (an instance that is being made is a name of its own, 1.6.294)
cpp_free_arg(ptr(_, T)) :- !, cpp_free_arg(T).
cpp_free_arg(ref(_, T)) :- !, cpp_free_arg(T).
cpp_free_arg(rref(_, T)) :- !, cpp_free_arg(T).
cpp_free_arg(pack(T)) :- !, cpp_free_arg(T).                                             % ... and through a PACK EXPANSION (0.93): `forward_as_tuple' is declared `tuple<_Tp &&...>', and typed by that raw result the compressed pair's piecewise constructor bound its `_Args1' to `_Tp &&' -- libc++ 18's `__alloc_func' is built so
%% a class DECLARED and never defined is a type, never a template's free name (0.201): the program's (`'$cpp_fwd'', cpp_note_fwd_classes/1)
%% and a header's, which keeps its namespace path (cpp_fwd_class_item/2)
cpp_declared_class(N) :- catch('$cpp_fwd'(N), _, fail), !.
cpp_declared_class(N) :- cpp_hdr_ns(N, _), !.
%% THE TYPE OF A CALL OF A FUNCTION TEMPLATE THAT NAMES THE TEMPLATE'S OWN PARAMETER IS RAW WHATEVER THE TABLES KNOW OF THAT NAME (0.126): `cpp_raw_type' calls a
%% name raw when no table holds it, and the tables hold `_Tp': libc++'s `__format_char' opens with `using _Tp = decltype(__value);', a typedef in a block joins the
%% unit's one table, and every instance the walk meets adds its own (`_Tp' as `int'). So `std::addressof(__max_output_size_)', typed by the signature the summary
%% declares, `_Tp *', became an `int *', fitted no `__max_output_size *' parameter, and libc++ 21's `__formatted_size_buffer', whose base is built from it, was refused
%% `base_constructor(__output_buffer.char)' -- only when `formatted_size' had walked a `_Tp' before. Inside the callee's own signature the name is its parameter
%% ([temp.local]), so the callee's parameter names decide, not the tables. `stdvformat.cpp' (libc++ 21), `rawparam.cpp'.
cpp_callee_param_type(call(F, _), T) :- ccl_call_name(F, N), ccl_fn_template(N), cpp_template(N, TPs, _),
    member(tparam(_, P, _), TPs), atom(P), cpp_mentions(T, typedef(P)), !.
cpp_init_arg_class(E, C) :- cpp_arg_type(E, T), ccl_unref(T, T1), cpp_class_of_type(T1, C), !.
cpp_init_arg_class(E, C) :- ( cpp_class_ctx(Cx) -> true ; Cx = none ), catch(cpp_expr(Cx, E, E1), _, fail), E1 \== E, cpp_class_of_type_of(E1, C).   % a type that is KNOWN but names no class -- a library template's raw result -- still leaves the DESUGARED form to ask. IN THE CLASS being built (0.117): a NESTED class's short name, `p_(param_type(a, b))' with `param_type' the class's own member type, is only a name there; with no context the call stayed as written and had no class, so `uniform_int_distribution::param_type __p_' was `member_not_constructed'
%% ... and where the RAW form cannot tell, the desugared one can: libc++'s copy constructor writes
%% `__alloc_(__alloc_traits::select_on_container_copy_construction(__str.__alloc_))', a static member call whose
%% result is the member's own class, and unasked it read as a member with no constructor to take it. Only the
%% CLASS is wanted here; the initializer itself is walked with the body, once, as it always was.
%% A REFERENCE MEMBER BOUND TO A TEMPORARY IN A MEM-INITIALIZER ([class.base.init]/8; 1.6.89): `R() : c{7} {}' and `c(7)' over
%% `const int &c' -- a literal, an arithmetic value, a braced one -- is clang++'s `reference member 'c' binds to a temporary
%% object whose lifetime would be shorter than the lifetime of the constructed object' at the constructor's line, in the
%% program's code; it built, the member dangling once the constructor returned
%% A MEMBER REFERENCE'S INITIALIZER IS JUDGED AS A DECLARATION'S IS (1.6.133; [dcl.init.ref]/5, [class.base.init]/7;
%% cpp_ref_init_check/2): `A(const int &c) : r(c) {}' over `int &r' and `A(int &c) : r(c) {}' over `double &r' built, the
%% reference bound to the const object and to the int's bytes -- clang++'s `binding reference of type 'int' to value of type
%% 'const int' drops 'const' qualifier' and `... cannot bind to a value of unrelated type 'int''; a literal for a reference that
%% is not const, `r(4)', has the binding's words where it had the lifetime's of a const one
cpp_ref_member_binds(L, Data, Inits) :-
    ( nb_getval('$cpp_in_lib', no), \+ nb_current('$cpp_memberwise', yes) -> forall(( member(member(MT, N, _), Data), atom(N), memberchk(init(N, [A]), Inits) ), cpp_at_line(L, cpp_ref_init_check(MT, A))) ; true ).   % a memberwise copy's or move's initializers are the desugaring's own
cpp_ref_member_temps(L, C, Data, Inits) :- nb_getval('$cpp_in_lib', no), member(member(MT, N, _), Data), atom(N), catch(ccl_resolve_type(MT, RT), _, fail), ( RT = ref(_, _) ; RT = rref(_, _) ),
    memberchk(init(N, [A]), Inits), ( cpp_ref_temp_arg(A) ; cpp_ref_decayed(RT, A) ; cpp_ref_scalar_temp(RT, A) ), !, cpp_refuse(L, with_notes(ref_member_temp(N), [n(member(C, N), ['reference member declared here'])])).
cpp_ref_member_temps(_, _, _, _).
%% ... and an array for a reference to a pointer, whose temporary holds its first element's address (1.6.214)
%% ... AND ANY VALUE OF A SCALAR TYPE, OR AN OBJECT OF ANOTHER (1.6.214): `r(x + 1)', `r(f())' and `l(i)' of a `const long &l' over an int were taken, the member read the stack
%% of the constructor that had returned
cpp_ref_scalar_temp(RT, A) :- A \= move(_), ( RT = ref(_, T) ; RT = rref(_, T) ), catch(( ccl_resolve_type(T, U0), cpp_ref_scalar(U0), cpp_arg_type(A, AT), AT \== unknown, ccl_unref(AT, AT1), ccl_resolve_type(AT1, U), cpp_ref_scalar(U) ), _, fail),
    ( \+ cpp_lref_related(U0, U), \+ cpp_lref_similar(U0, U) -> true ; AT \= ref(_, _), AT \= rref(_, _), cpp_ref_value_form(A), \+ cpp_arg_lvalue(A) ), !.
cpp_ref_scalar(U) :- ( U = ptr(_, _) -> true ; ccl_is_arith(U) ).
cpp_ref_value_form(A) :- ( ( A = cast(T, _) ; A = ccast(_, T, _) ) -> T \= ref(_, _), T \= rref(_, _) ; cpp_prvalue_scalar_form(A) -> true ; compound(A), functor(A, F, _), memberchk(F, [postinc, postdec, addr, call, sizeof, sizeof_t]) ).
cpp_ref_decayed(RT, A) :- ( RT = ref(_, T) ; RT = rref(_, T) ), catch(( ccl_resolve_type(T, ptr(_, _)), ( cpp_string_literal(A, AT0) -> true ; cpp_arg_type(A, AT0) ), ccl_unref(AT0, AT), ccl_resolve_type(AT, arr(_, _)) ), _, fail), !.
%% ... AND A DEFAULT MEMBER INITIALIZER THAT A CONSTRUCTOR TAKES (1.6.133; [class.base.init]/11, CWG 1696): `const int &c = 5;' and
%% `int &&rr = 6;' beside `A() : x(1) {}', which names no initializer for the member, is the same clang++ error at the
%% constructor's line -- it built, the member dangling once the constructor returned. An aggregate's object extends the
%% temporary's life, and is not asked; an implicit constructor is made with its class, whether the program uses it or not:
%% its fault is noted, '$cpp_default_temp'(Class, Member, Line), and an object that the implicit constructor makes is refused
%% at the class's line, as clang++ has it (1.6.134; cpp_default_ctor_fault/3's clause, cpp_implicit_default_temp/3)
cpp_ref_default_temps(L, C, Data, Inits, Defaults) :- nb_getval('$cpp_in_lib', no), is_list(Defaults), member(member(MT, N, _), Data), atom(N), catch(ccl_resolve_type(MT, RT), _, fail), ( RT = ref(_, _) ; RT = rref(_, _) ),
    \+ memberchk(init(N, _), Inits), memberchk(N-E, Defaults), cpp_ref_temp_arg(E), !,
    (   nb_current('$cpp_implicit_ctor', yes) -> ( atom(C), \+ catch('$cpp_default_temp'(C, _, _), _, fail) -> assertz('$cpp_default_temp'(C, N, L)) ; true )   % AN IMPLICIT ONE IS NOTED, and refused where an object takes it (1.6.134, cpp_implicit_default_temp/3)
    ;   cpp_refuse(L, with_notes(ref_member_temp(N), [n(member(C, N), ['initializing field ''', N, ''' with default member initializer'])])) ).
cpp_ref_default_temps(_, _, _, _, _).
%% ... AND A MEMBER OR A BASE THAT A WRITTEN CONSTRUCTOR LEAVES TO ITS CLASS'S IMPLICIT CONSTRUCTOR (1.6.196; cpp_implicit_default_temp/4): `H() :
%% z(1) {}' over a member `M m;' whose `const int &r = 1;' the implicit constructor of M binds to a temporary is the same error, at M's line; it built
cpp_part_default_temps(L, C, Data, Inits, Defaults) :- nb_getval('$cpp_in_lib', no), \+ nb_current('$cpp_implicit_ctor', yes), is_list(Defaults),
    (   catch(cpp_direct_bases(C, Bs), _, fail), member(MC, Bs), atom(MC), ( memberchk(init(MC, As), Inits) -> As == [] ; true )
    ;   member(member(MT, M, _), Data), cpp_part_class(MT, MC), ( memberchk(init(M, As), Inits) -> As == [] ; \+ memberchk(M-_, Defaults) ) ), MC \== C, cpp_implicit_default_temp(MC, N, CL, Ch), !,
    cpp_default_temp_word(N, CL, Ch, L, W), cpp_refuse(L, W).
cpp_part_default_temps(_, _, _, _, _).
cpp_ref_temp_arg('$braced'(X)) :- !, cpp_ref_temp_arg(X).
cpp_ref_temp_arg(X) :- compound(X), functor(X, F, 1), memberchk(F, [int, uint, long, ulong, float, ldbl, chr]), !.
cpp_ref_temp_arg(X) :- atom(X), memberchk(X, [true, false, nullptr]), !.
cpp_ref_temp_arg(neg(X)) :- !, cpp_ref_temp_arg(X).
cpp_ref_temp_arg(bin(Op, A, B)) :- memberchk(Op, ['+', '-', '*', '/', '%']), cpp_ref_temp_arg(A), cpp_ref_temp_arg(B).
%% A LIST OR A CAST FOR A REFERENCE MEMBER, ITS MEM-INITIALIZER AS WRITTEN (1.6.92; [dcl.init.ref]/5): `c({7})', a parenthesized braced
%% list, is clang++'s `cannot initialize reference type 'const int &' with a parenthesized initializer list'; a braced list inside the
%% braces, `c{{7}}', makes a temporary, which a non-const lvalue reference cannot take, `non-const lvalue reference to type 'int'
%% cannot bind to an initializer list temporary'; a functional cast of a scalar, `c(int{7})', and `c{true}' make one for a const or
%% an rvalue reference. The lists were `not lowered yet' and the casts built. The raw form tells `c{{7}}' from `c({7})', which the
%% desugaring's braces taken off (cpp_braced_args/3) do not
cpp_ref_member_lists(L, Data, Inits) :- nb_getval('$cpp_in_lib', no), member(member(MT, N, _), Data), atom(N), catch(ccl_resolve_type(MT, RT), _, fail), ( RT = ref(_, _) ; RT = rref(_, _) ),
    ( memberchk(init(N, [A]), Inits) -> true ; memberchk(init(N, []), Inits), cpp_ref_empty_kind(L, N, K), A = '$empty'(K) ), cpp_ref_init_fault(RT, N, A, F), !, cpp_refuse(L, F).
cpp_ref_member_lists(_, _, _).
cpp_ref_init_fault(RT, _, init(_), ref_paren_list(A)) :- !, ir_type_aka(RT, A).
cpp_ref_init_fault(RT, N, '$empty'(K), F) :- !, ( RT = ref(_, T) ; RT = rref(_, T) ), !, cpp_ref_empty_words(K, RT, T, N, F).
cpp_ref_init_fault(ref(_, T), _, '$braced'(init(_)), ref_list_temp(A)) :- \+ cpp_ref_const_target(T), !, ir_type_aka(T, A).
cpp_ref_init_fault(_, N, '$braced'(init(_)), ref_member_temp(N)) :- !.
cpp_ref_init_fault(RT, N, X, ref_member_temp(N)) :- ( RT = rref(_, _) ; RT = ref(_, T), cpp_ref_const_target(T) ), cpp_ref_new_temp(X), !.
cpp_ref_const_target(T) :- catch(ccl_resolve_type(T, base(Q, _)), _, fail), is_list(Q), memberchk(const, Q).
%% AN EMPTY MEM-INITIALIZER OF A REFERENCE MEMBER (1.6.98; [dcl.init.ref]/1, [dcl.init.list]/3.10): `c()' is clang++'s `reference to
%% type 'const int' requires an initializer'; `c{}' makes a temporary, which a const or an rvalue reference binds,
%% `reference member 'c' binds to a temporary object ...', and a non-const lvalue reference cannot, `non-const lvalue reference
%% to type 'int' cannot bind to an initializer list temporary'. Both built. The reader's note says which was written, the one
%% nearest the constructor's line (ccl_einit_note/4)
cpp_ref_empty_kind(L, N, K) :- integer(L), nb_current('$ccl_einits', Es), findall(X-K0, ( member(e(N, X, K0), Es), X >= L ), Ps), Ps \== [], keysort(Ps, [_-K|_]).
cpp_ref_empty_words(paren, _, T, _, ref_requires_init(A)) :- !, ir_type_aka(T, A).
cpp_ref_empty_words(brace, ref(_, T), T, _, ref_list_temp(A)) :- \+ cpp_ref_const_target(T), !, ir_type_aka(T, A).
cpp_ref_empty_words(brace, _, _, N, ref_member_temp(N)).
cpp_ref_new_temp('$braced'(X)) :- !, cpp_ref_new_temp(X).
cpp_ref_new_temp(bool(_)) :- !.
cpp_ref_new_temp(ccast(functional, T, _)) :- catch(ccl_resolve_type(T, base(_, S)), _, fail), is_list(S), \+ ( member(E, S), compound(E) ), !.
cpp_member_inits([], _, _, _, Body, Body).
cpp_member_inits([member(_, '$vptr', _)|Ds], Inits, Defaults, L, Pre, Body) :- !, cpp_member_inits(Ds, Inits, Defaults, L, Pre, Body).
cpp_member_inits([member(_, N, _)|Ds], Inits, Defaults, L, Pre, Body) :- Defaults \== [], memberchk(N-D, Defaults), D == '$dflt_none', \+ memberchk(init(N, _), Inits), !, cpp_member_inits(Ds, Inits, Defaults, L, Pre, Body).   % its initializer was an error (cpp_dflt_drop/4)
%% AN ANONYMOUS UNION'S MEMBER INITIALIZED BY NAME: optional's storage writes `union { char __null_state_; value_type
%% __val_; }; ... : __val_(std::forward<_Args>(__args)...), __engaged_(true)', and `__val_' named no member of the
%% class itself, so the initializer was dropped and the value read back was garbage. The place is reached through
%% the member the union became (cpp_data_member's hop); a class constructs, a scalar is assigned, `m()' zeroes.
cpp_member_inits([member(MT, A, _)|Ds], Inits, Defaults, L, [expr(L, call(id(memcpy), [addr(arrow(this, A)), addr(Src), sizeof_type(MT)]))|Pre], Body) :-
    MT = base(_, [union(anon, _)]), memberchk(init(A, [Src]), Inits), Src \= '$agg_list'(_), Src \= init(_), !,   % the memberwise copy of an ANONYMOUS UNION is its bytes (the union of optional's storage, copied by the implicit copy constructor): as an assignment the lowering converted the union's bytes as a pointer
    cpp_member_inits(Ds, Inits, Defaults, L, Pre, Body).
cpp_member_inits([member(base(_, [union(anon, Ns)]), A, _)|Ds], Inits, Defaults, L, Pre, Body) :-
    cpp_anon_inits(A, Inits, IsA), member(member(MT, N, _), Ns), memberchk(init(N, Args), IsA), !,
    cpp_union_member_init(L, member(arrow(this, A), N), MT, Args, Pre, Pre1), cpp_member_inits(Ds, Inits, Defaults, L, Pre1, Body).
%% ... AND A MEMBER OF AN ANONYMOUS STRUCT, IN AN ANONYMOUS UNION OR IN A UNION THAT IS A CLASS (1.6.214): `union W { struct { float x, y; }; float v[2]; W() : x(1), y(2) {} };'
%% and `struct S { union { int i; struct { short a, b; }; }; S() : a(3), b(4) {} };' dropped each initializer, with no word; the struct's members in their order, one that no
%% initializer names by its default
cpp_member_inits([member(T, A, _)|Ds], Inits, Defaults, L, Pre, Body) :- cpp_anon_parts(T, Ns), T = base(_, [U]), \+ memberchk(init(A, _), Inits), cpp_anon_inits(A, Inits, IsA), ( cpp_anon_named(Ns, IsA) -> true ; U = struct(_, _) -> cpp_anon_dmi(Ns) ; \+ memberchk(default_init(_, _), Ns), cpp_anon_dmi(Ns) ), !,
    cpp_anon_member_inits(Ns, U, Ns, arrow(this, A), IsA, L, Pre, Pre1), cpp_member_inits(Ds, Inits, Defaults, L, Pre1, Body).
%% ... AND BY ITS DEFAULT MEMBER INITIALIZER where no initializer names one of its members (1.6.55; [class.base.init]/9.1, [class.union.anon]):
%% `struct S { union { int a = 9; float f; }; };' left `a' as its storage held it -- the holder's defaults are its own members' alone
cpp_member_inits([member(base(_, [union(anon, Ns)]), A, _)|Ds], Inits, Defaults, L, Pre, Body) :-
    \+ memberchk(init(A, _), Inits), cpp_anon_inits(A, Inits, IsA), \+ ( member(member(_, N0, _), Ns), memberchk(init(N0, _), IsA) ), member(default_init(N, E), Ns), memberchk(member(MT, N, _), Ns), !,
    cpp_union_member_init(L, member(arrow(this, A), N), MT, [E], Pre, Pre1), cpp_member_inits(Ds, Inits, Defaults, L, Pre1, Body).
%% A REFERENCE MEMBER IS BOUND, never constructed and never assigned: its slot takes the object's ADDRESS, and
%% every later use reads through it (ir_ref_member). libc++'s `__destroy_vector' holds a `vector &' and binds it
%% in its constructor -- taken as a member of a class with constructors, that became `operator=' into an
%% uninitialized reference, which ran and crashed. With no initializer the member is left alone, as a closure's
%% captures are (an aggregate fills them item by item).
cpp_member_inits([member(MT, N, _)|Ds], Inits, Defaults, L, Pre, Body) :- ( MT = ref(_, _) ; MT = rref(_, _) ), !,
    (   ( memberchk(init(N, [E0]), Inits) -> true ; memberchk(N-E0, Defaults) ) -> ( nb_getval('$cpp_in_lib', no), cpp_set_one(E0, X0, _) -> cpp_set_value(X0, MT, E) ; E = E0 ), Pre = [expr(L, bind_ref(arrow(this, N), E))|Pre1]   % an overload set's function (1.6.214)
    ;   cpp_trace(reference_member_unbound(N)), Pre = Pre1 ),
    cpp_member_inits(Ds, Inits, Defaults, L, Pre1, Body).
cpp_member_inits([member(MT, N, _)|Ds], Inits, Defaults, L, Pre, Body) :- nb_getval('$cpp_in_lib', no), atom(N), cpp_class_of_type(MT, MC), cpp_has_ctors(MC),   % ... a value whose conversion function to the member's class makes it: the member is the conversion's value, or its copy where the function gives a reference (1.6.196, cpp_new_at/5)
    ( memberchk(init(N, Args0), Inits) -> Args0 = [A0], K = direct ; memberchk(N-A0, Defaults) -> true ), ( A0 = init([item([], A)]) -> K = direct ; A = A0, ( K = copy -> true ; true ) ), cpp_member_conv_fits(K, MT, MC, A), !,
    ( K == copy -> MW = '$copied'(MT) ; MW = MT ), Pre = [expr(L, new_at([addr(arrow(this, N))], new(MW, [A])))|Pre1],   % a default member initializer's `= E' is a copy-initialization (1.6.214)
    cpp_member_inits(Ds, Inits, Defaults, L, Pre1, Body).
cpp_member_inits([member(MT, N, _)|Ds], Inits, Defaults, L, Pre, Body) :- \+ memberchk(init(N, _), Inits), memberchk(N-init(Items), Defaults), cpp_class_of_type(MT, _), !,   % A BRACED DEFAULT MEMBER INITIALIZER OF A CLASS MEMBER IS LIST-INITIALIZATION (0.112): an aggregate from its items, its own default member initializers for the rest; a class with constructors through them. Handed over as ONE argument, the braced list itself, libc++'s `__code_point<_CharT> __fill_{}' left std::format's spec parser unregistered (member_not_constructed)
    ( cpp_class_of_type(MT, MC), ( cpp_aggregate_class(MC) -> true ; cpp_own_item(Items, MC) ) -> cpp_agg_in_place(MT, arrow(this, N), Items, L, Pre, Pre1) ; cpp_member_from(MT, arrow(this, N), init(Items), L, Pre, Pre1) ), cpp_member_inits(Ds, Inits, Defaults, L, Pre1, Body).
cpp_member_inits([member(MT, N, _)|Ds], Inits, Defaults, L, Pre, Body) :- memberchk(init(N, [init(Items)]), Inits), cpp_designated_items(Items), !,   % A DESIGNATED BRACED LIST, `: m{.a = x, .b = y}' (C++20; the reader's one argument, ccl_designated_list//1, 0.201): the aggregate road, each designator naming its member's place (cpp_agg_values/3)
    ( nb_getval('$cpp_in_lib', no) -> cpp_agg_in_place(MT, arrow(this, N), Items, L, Pre, Pre1) ; cpp_member_from(MT, arrow(this, N), init(Items), L, Pre, Pre1) ), cpp_member_inits(Ds, Inits, Defaults, L, Pre1, Body).   % (its prvalues the members, 1.6.214)
cpp_member_inits([member(MT, N, _)|Ds], Inits, Defaults, L, Pre, Body) :- memberchk(init(N, ['$agg_list'(Items)]), Inits), !,   % an aggregate's braces, at every level (cpp_braced_agg/2)
    cpp_agg_in_place(MT, arrow(this, N), Items, L, Pre, Pre1), cpp_member_inits(Ds, Inits, Defaults, L, Pre1, Body).
cpp_member_inits([member(MT, N, _)|Ds], Inits, Defaults, L, Pre, Body) :- memberchk(init(N, [init(Items)]), Inits), nb_getval('$cpp_in_lib', no), ( cpp_class_of_type(MT, MC), cpp_aggregate_class(MC) -> true ; cpp_plain_aggregate(MT) ), !,   % `n({S{9}, 1})': the class's object of the list, which its move constructor's parameter is
    cpp_agg_in_place(MT, arrow(this, N), Items, L, Pre, Pre1), cpp_member_inits(Ds, Inits, Defaults, L, Pre1, Body).
cpp_member_inits([member(MT, N, _)|_], Inits, _, L, _, _) :- \+ ccl_std_at_least(20), nb_getval('$cpp_in_lib', no), memberchk(init(N, Args), Inits), Args = [_|_], cpp_paren_init_line(N, L, PL), cpp_paren_agg_early(PL, MT, Args), !.   % ... and its parentheses below C++20, which take the class's own value alone
cpp_member_inits([member(MT, N, _)|Ds], Inits, Defaults, L, Pre, Body) :- memberchk(init(N, Args), Inits), Args = [_|_], ccl_std_at_least(20), cpp_class_of_type(MT, _), cpp_paren_aggregate(MT, Args), !,   % AN AGGREGATE CLASS MEMBER FROM PARENTHESES (C++20; cpp_paren_aggregate/2, 0.197): `: q(3, P(4, 5))', and `: p(6)' of a struct a base clause promoted, which was ASSIGNED its one value (`sext i32 6 to %struct.P')
    findall(item([], A), member(A, Args), Items), cpp_member_from(MT, arrow(this, N), init(Items), L, Pre, Pre1), cpp_member_inits(Ds, Inits, Defaults, L, Pre1, Body).
%% A MEMBER THAT ONLY ITS VALUE'S CONVERSION FUNCTION MAKES ([dcl.init]/17.6.2, [over.match.copy]/1.2; 1.6.114): `N(Conv c) : p(c)',
%% `O() : p(Conv{8})' and the default member initializer `Plain p = Conv{};' over `Plain(int)' and `Conv::operator Plain()' are the
%% conversion's result, elided into the member; no constructor of the class takes the value, and the int's was
%% chosen, `no conversion from 'Conv' to 'int''. A class with a destructor, a copy constructor or an assignment of its own keeps the road
cpp_member_inits([member(MT, N, _)|Ds], Inits, Defaults, L, Pre, Body) :- atom(N), cpp_class_of_type(MT, MC), ( cpp_dtor(MC, _) -> true ; nb_getval('$cpp_in_lib', no), cpp_has_ctors(MC) ),   % a member of a class with a destructor or a constructor: a prvalue of the class is the member (1.6.196; `: d(D{30})', `D e = D{31};'), whose temporary was copied and destroyed at once
    ( memberchk(init(N, Args0), Inits) -> Args0 = [A0] ; memberchk(N-A0, Defaults) ), nonvar(A0), ( A0 = init([item([], A)]) -> true ; A = A0 ), nonvar(A), A \= init(_),
    cpp_own_item([item([], A)], MC), !,
    Pre = [expr(L, '$cpp_make'(arrow(this, N), MT, A))|Pre1], cpp_member_inits(Ds, Inits, Defaults, L, Pre1, Body).
cpp_member_inits([member(MT, N, _)|Ds], Inits, Defaults, L, Pre, Body) :- cpp_class_of_type(MT, MC), ( cpp_has_ctors(MC) -> true ; memberchk(init(N, [IE]), Inits), cpp_cloned_value(MC, IE) ), !,   % a member of a class with constructors: constructed; an aggregate that holds an instance's object from an object of its class too (1.6.214, cpp_cloned_class/1)
    ( memberchk(init(N, Args00), Inits) -> ( \+ ( nb_current('$cpp_listed', Ls0), memberchk(N-_, Ls0) ), cpp_at_line(L, cpp_list_copy_args(MC, Args00, Args0)) -> true ; Args0 = Args00 ), cpp_void_ctor_check(MC, Args0, L), cpp_plain_ctor_check(MC, Args0, L), cpp_listed_narrow(L, N, MC, Args0) ; memberchk(N-E, Defaults) -> cpp_copy_init_void(E, MT, [E], L), cpp_dmi_users(MT, E, L), Args0 = [E], How = E ; Args0 = [] ),   % a void value at the constructor's line; `M m = f();' copy-initializes (1.6.14)
    ( Args0 = [call(id(TN), TArgs)], atom(TN), cpp_class_of_type(base([], [typedef(TN)]), MC) -> cpp_at_line(L, cpp_functional_del_check(MC, TArgs)), Args = TArgs ; Args = Args0 ),   % A PRVALUE OF THE MEMBER'S OWN CLASS INITIALIZES THE MEMBER IN PLACE ([class.copy.elision]/1; 0.122): `H() : m_(S(5))' is `m_(5)', the S constructed once in the member -- no move constructor runs, and a class that holds its own address stays whole
    length(Args, NA),
    (   cpp_at_line(L, ( nonvar(How), Args = [_] -> cpp_init_ctor(How, MC, Args, CName) ; cpp_field_ctor(MC, Args, CName) )) -> cpp_fill_defaults(CName, Args, Args1),
        ( Args == [], memberchk(init(N, []), Inits), cpp_value_zeroes(MC) -> cpp_zero_fill(MT, arrow(this, N), L, Pre, Pre0) ; Pre = Pre0 ),   % `m()' of a class whose default constructor is not user-provided: zeroed, then constructed (0.127)
        Pre0 = [expr(L, call(id(CName), [addr(arrow(this, N))|Args1]))|Pre1]
    ;   Args == [], cpp_trivial_default(MC)                                                        % nothing to construct: libc++'s allocator, `allocator() = default' and a converting template
    ->  ( memberchk(init(N, []), Inits) -> cpp_zero_fill(MT, arrow(this, N), L, Pre, Pre1) ; Pre = Pre1 )   % ... but `m()' WRITTEN OUT is VALUE-initialization, which ZEROES a class whose default constructor is not user-provided: basic_string's `: __rep_()', and left as garbage the union's `__is_long_' bit read long, `clear()' wrote through a null pointer
    ;   Args = [E], cpp_init_arg_class(E, MC)                                                      % the implicit copy or move: bitwise, as a struct copies; a class with a destructor keeps the rule
    ->  ( cpp_dtor(MC, _) -> cpp_refuse(L, copy_of_a_class_with_destructor(MC)) ; cpp_empty_class(MC) -> Pre = Pre1 ; Pre = [expr(L, assign('=', arrow(this, N), E))|Pre1] )   % ... and a member with NO BYTES copies none (cpp_zero_fill's rule, from the other side)
    ;   ( Args \== Args0 ; ccl_std_at_least(20) ), cpp_paren_aggregate(MT, Args)                % AN AGGREGATE MEMBER FROM PARENTHESES (C++20; cpp_paren_aggregate/2, 0.197), or from a prvalue of its class handed on above
    ->  findall(item([], A), member(A, Args), Items), cpp_member_from(MT, arrow(this, N), init(Items), L, Pre, Pre1)
    ;   nonvar(How) -> cpp_no_item_ctor(L, MT, MC, E)
    ;   cpp_ctor_notes(call, MC, Args, Ns), cpp_noted(member_not_constructed(N, MC, NA), Ns, W), cpp_refuse(L, W) ),
    cpp_member_inits(Ds, Inits, Defaults, L, Pre1, Body).
%% AN ARRAY MEMBER (0.41's "array member of objects"): `: cells()' zeroes it (it was `cells = 0', an int into an
%% array), a memberwise copy or move takes the source's element by element where the element constructs (a
%% `std::string names[2]') and as its bytes otherwise, a nested braced list fills it, a default initializer likewise,
%% and with nothing said an array of objects default-constructs each element
cpp_member_inits([member(MT, N, _)|Ds], Inits, Defaults, L, Pre, Body) :- ccl_resolve_type(MT, arr(_, ET)), cpp_elem_class(ET, EC), \+ cpp_has_ctors(EC), cpp_dtor(EC, _),   % an array of such objects from its list, each item walked and made in its element (1.6.196)
    ( memberchk(init(N, Es), Inits) -> ( Es = [E] -> cpp_array_item(E, E1) ; Es = [_, _|_], cpp_array_items(Es, Is), E1 = init(Is) ) ; memberchk(N-E1, Defaults) ), nonvar(E1), E1 = init([_|_]), !,
    Pre = [expr(L, '$cpp_fill'(arrow(this, N), MT, E1))|Pre1], cpp_member_inits(Ds, Inits, Defaults, L, Pre1, Body).
cpp_member_inits([member(MT, N, _)|Ds], Inits, Defaults, L, Pre, Body) :- ccl_resolve_type(MT, arr(_, ET)), !,
    (   memberchk(init(N, [E]), Inits) -> ( nb_getval('$cpp_in_lib', no), E \= init(_), cpp_class_of_type(ET, EC1), ( E = call(id(EC2), _), EC2 == EC1 -> true ; catch(cpp_own_prvalue(E, EC1), _, fail) -> true ; catch(( ccl_type_of(E, T1), T1 \== unknown, ccl_unref(T1, T2), cpp_class_of_type(T2, EC3) ), _, fail), EC1 == EC3 ) -> E10 = init([item([], E)]) ; cpp_array_item(E, E10) ), cpp_raw_items(MT, E10, E1), cpp_elems_guarded(MT, arrow(this, N), E1, L, Pre, Pre1)
    ;   memberchk(init(N, Es), Inits), Es = [_, _|_] -> cpp_array_items(Es, Is), cpp_raw_items(MT, init(Is), I1), cpp_elems_guarded(MT, arrow(this, N), I1, L, Pre, Pre1)   % `n_{5, 6}': several items, the elements in order (0.117)
    ;   memberchk(init(N, []), Inits), \+ ( cpp_elem_class(ET, EC0), cpp_has_ctors(EC0) ) -> cpp_zero_fill(MT, arrow(this, N), L, Pre, Pre1)   % (`arr()' of objects is their default construction, 1.6.240: no constructor ran, with no word)
    ;   memberchk(N-D, Defaults), \+ memberchk(init(N, []), Inits) -> cpp_raw_items(MT, D, D1), cpp_elems_guarded(MT, arrow(this, N), D1, L, Pre, Pre1)
    ;   cpp_elem_class(ET, EC), cpp_has_ctors(EC) -> cpp_elems_guarded(MT, arrow(this, N), '$value', L, Pre, Pre1)
    ;   ccl_holds_instance(MT) -> cpp_zero_fill(MT, arrow(this, N), L, Pre, Pre1)   % an array of objects that hold an instance's: zero (0.297)
    ;   Pre = Pre1 ),
    cpp_member_inits(Ds, Inits, Defaults, L, Pre1, Body).
cpp_member_inits([member(MT, N, _)|Ds], Inits, Defaults, L, Pre, Body) :- memberchk(init(N, Args), Inits), Args = [_|_], cpp_plain_aggregate(MT), cpp_aggregate_args(Args, MT), !,   % A PLAIN STRUCT OR UNION MEMBER INITIALIZED BY PARENTHESES from values that are not its own type is aggregate initialization ([dcl.init.general]/16.6.2.2, C++20): the first member from the first value, a union's the first member alone. libc++ 21's `basic_string() : __rep_(__short())' sets the union `__rep' to a short string; assigned, the value reached the lowering as `sext %struct.__short to %struct.__rep'. `unionparen.cpp'
    findall(item([], A), member(A, Args), Items), cpp_member_from(MT, arrow(this, N), init(Items), L, Pre, Pre1),
    cpp_member_inits(Ds, Inits, Defaults, L, Pre1, Body).
cpp_member_inits([member(MT, N, _)|Ds], Inits, Defaults, L, Pre, Body) :-
    (   memberchk(init(N, [E0]), Inits) -> cpp_direct_bool(MT, E0, E00), cpp_void_init_check(member, MT, E00, L), ( E00 == '$direct_null' -> E = E00 ; cpp_member_value(direct, MT, E00, E) ), ( cpp_scalar_member_type(MT) -> E1 = '$member_init'(E) ; E1 = E ), cpp_init_place(MT, arrow(this, N), P1), cpp_init_set(MT, P1, E1, L, S1), Pre = [S1|Pre1]   % a void value refused in clang++'s words (1.6.14); a scalar's value marked an initializer's (1.6.29, cpp_assign_int_ptr/3)
    ;   memberchk(init(N, []), Inits)                                                        % `second()' -- an EMPTY initializer VALUE-INITIALIZES ([dcl.init]/8): a scalar's zero, a class without constructors zero-filled (libc++'s __map_value_compare writes `: __comp_()' over an empty less<int>); left alone it was the member's garbage (7 32759 for pair<int, int>(piecewise_construct, forward_as_tuple(7), forward_as_tuple()))
    ->  ( cpp_scalar_member_type(MT) -> cpp_zero_of(MT, Z), Pre = [expr(L, assign('=', arrow(this, N), Z))|Pre1]
        ; cpp_zero_fill(MT, arrow(this, N), L, Pre, Pre1) )
    ;   memberchk(N-init([]), Defaults)                                                     % `T cur{};' -- a braced EMPTY default member initializer value-initializes as `m()' does (0.108)
    ->  ( cpp_scalar_member_type(MT) -> cpp_zero_of(MT, Z), Pre = [expr(L, assign('=', arrow(this, N), Z))|Pre1]
        ; cpp_zero_fill(MT, arrow(this, N), L, Pre, Pre1) )
    ;   memberchk(N-init([item([], E0)]), Defaults), cpp_scalar_member_type(MT) -> ( cpp_copy_listed(N, L) -> cpp_member_value(copy, MT, E0, E9) ; cpp_direct_bool(MT, E0, E8), ( E8 == '$direct_null' -> E9 = E8 ; cpp_member_value(direct, MT, E8, E), E9 = '$narrow_checked'(MT, E) ) ), Pre = [expr(L, assign('=', arrow(this, N), '$member_init'(E9)))|Pre1]   % ... narrowing refused (1.6.75)   % `int n{3};' on a scalar: its one item
    ;   memberchk(N-init(Items), Defaults), ( cpp_plain_aggregate(MT) ; cpp_vector_member(MT) ) -> cpp_member_from(MT, arrow(this, N), init(Items), L, Pre, Pre1)   % a plain struct or union from its braced list (0.117), a vector from its lanes (0.162): a compound literal of its type
    ;   memberchk(N-E0, Defaults) -> cpp_void_init_check(member, MT, E0, L), cpp_member_value(copy, MT, E0, E), ( cpp_scalar_member_type(MT) -> E1 = '$member_init'(E) ; E1 = E ), cpp_init_place(MT, arrow(this, N), P1), cpp_init_set(MT, P1, E1, L, S1), Pre = [S1|Pre1]   % a default member initializer marked a member's initializer too (1.6.74)
    ;   ccl_holds_instance(MT) -> cpp_zero_fill(MT, arrow(this, N), L, Pre, Pre1)   % A MEMBER THAT HOLDS AN INSTANCE'S OBJECT, named by no initializer, is born zero (0.297, ccl_holds_instance/1), as a block's object is: `H() : n(7) {}' over `vector<int> items;' left its garbage
    ;   Pre = Pre1 ),
    cpp_member_inits(Ds, Inits, Defaults, L, Pre1, Body).
%% the initializers that name the members of the member A: a member with a name of its own, `union { int x; } un;', holds none that the class's
%% list can name (1.6.214): `struct A { union { int x; } un; int x; A() : x(5) {} };' set un.x beside x, WRONG WITH NO WORD
cpp_anon_inits(A, Is, Js) :- ( atom(A), sub_atom(A, 0, _, _, '$anon') -> Js = Is ; Js = [] ).
cpp_anon_parts(base(_, [U]), Ns) :- ( U = union(anon, Ns) ; U = struct(anon, Ns) ), is_list(Ns), !.
cpp_anon_named(Ns, Inits) :- member(member(T, N, _), Ns), ( memberchk(init(N, _), Inits) -> true ; cpp_anon_parts(T, Ms), cpp_anon_named(Ms, Inits) ), !.
%% ... a default member initializer of its own or of an anonymous one's in it
cpp_anon_dmi(Ns) :- ( memberchk(default_init(_, _), Ns) -> true ; member(member(T, _, _), Ns), cpp_anon_parts(T, Ms), cpp_anon_dmi(Ms) ), !.
cpp_anon_member_inits([], _, _, _, _, _, Rest, Rest).
cpp_anon_member_inits([member(T, N, _)|Ms], U, Ns, Place, Inits, L, Pre, Rest) :- atom(N),
    (   memberchk(init(N, Args), Inits) -> cpp_union_member_init(L, member(Place, N), T, Args, Pre, Pre1)
    ;   cpp_anon_parts(T, Ns2), cpp_anon_named(Ns2, Inits) -> T = base(_, [U2]), cpp_anon_member_inits(Ns2, U2, Ns2, member(Place, N), Inits, L, Pre, Pre1)
    ;   U = struct(_, _), memberchk(default_init(N, E), Ns) -> cpp_union_member_init(L, member(Place, N), T, [E], Pre, Pre1)
    ;   cpp_anon_parts(T, Ns3), cpp_anon_dmi(Ns3), ( U = struct(_, _) -> true ; \+ cpp_anon_named(Ns, Inits) ) -> T = base(_, [U3]), cpp_anon_member_inits(Ns3, U3, Ns3, member(Place, N), Inits, L, Pre, Pre1) ), !,
    cpp_anon_member_inits(Ms, U, Ns, Place, Inits, L, Pre1, Rest).
cpp_anon_member_inits([_|Ms], U, Ns, Place, Inits, L, Pre, Rest) :- cpp_anon_member_inits(Ms, U, Ns, Place, Inits, L, Pre, Rest).
cpp_designated_items(Items) :- member(item(Ds, _), Items), Ds \== [], Ds \== none, !.   % a braced list with a designator (0.201)
cpp_union_member_init(L, Place, MT, Args, Pre, Pre1) :- ( ccl_std_at_least(20) -> true ; Args = [_, _|_] ), cpp_paren_aggregate(MT, Args), !,   % AN AGGREGATE FROM VALUES (cpp_paren_aggregate/2, 0.197): `std::optional<P> o(std::in_place, 1, 2)' builds `__val_(std::forward<_Args>(__args)...)' over a plain struct
    findall(item([], A), member(A, Args), Items), cpp_member_from(MT, Place, init(Items), L, Pre, Pre1).
cpp_union_member_init(L, Place, MT, [E], Pre, Pre1) :- E = init(_), catch(ccl_resolve_type(MT, arr(_, _)), _, fail), !, cpp_member_from(MT, Place, E, L, Pre, Pre1).   % an array's default member initializer (1.6.214): `union { int a[2] = {1, 2}; };'
cpp_union_member_init(L, Place, MT, Args, [S|Pre], Pre) :-
    (   cpp_class_of_type(MT, MC), cpp_has_ctors(MC)
    ->  length(Args, NA), ( cpp_field_ctor(MC, Args, CName) -> cpp_fill_defaults(CName, Args, Args1), S = expr(L, call(id(CName), [addr(Place)|Args1])) ; cpp_refuse(L, member_not_constructed(MC, NA)) )
    ;   Args = [E] -> S = expr(L, assign('=', Place, E))
    ;   Args == [] -> cpp_own_zero(Place), S = expr(L, call(id(memset), [addr(Place), int(0), sizeof_type(MT)]))
    ;   cpp_refuse(L, member_init_arity(Args)) ).
%% `: __first_{0}' IS AN ARRAY MEMBER'S BRACED LIST (0.117), read as the one-item `init(__first_, [0])' that `__first_(0)' reads as: a SCALAR
%% item for an array member is the first element of a braced list (an array has no other initializer here), the rest zero --
%% libc++'s `__bitset' zeroes its words so, and it was `lvalue(int(0))' (a program's own) or an uninitialized array
%% A MEMBER ARRAY WHOSE ELEMENT'S CONSTRUCTION THROWS DESTROYS THE ELEMENTS BUILT (1.6.240; [except.ctor]/3), as a local's does (cpp_elems_unwind/8): `C() : arr{T(1), T(99)} {}'
%% over a T(99) that throws left the first one, with no word. The elements' cleanups stand in a block of their own, and the member's own cleanup takes over after it
cpp_elems_guarded(MT, Place, E, L, Pre, Rest) :- nb_getval('$cpp_in_lib', no), catch(ccl_resolve_type(MT, arr(_, ET)), _, fail), cpp_elem_class(ET, EC), cpp_dtor(EC, _), !, cpp_with_unwind(yes, cpp_elems_made(MT, Place, E, L, Ss, [])), Pre = [block(Ss)|Rest].
cpp_elems_guarded(MT, Place, E, L, Pre, Rest) :- cpp_elems_made(MT, Place, E, L, Pre, Rest).
cpp_elems_made(MT, Place, E, L, Pre, Rest) :- ( E == '$value' -> cpp_value_init(MT, Place, L, Pre, Rest) ; cpp_member_from(MT, Place, E, L, Pre, Rest) ).
cpp_with_unwind(U, G) :- ( nb_current('$cpp_unwinds', U0) -> true ; U0 = no ), nb_setval('$cpp_unwinds', U), ( catch(G, E, ( nb_setval('$cpp_unwinds', U0), throw(E) )) -> nb_setval('$cpp_unwinds', U0) ; nb_setval('$cpp_unwinds', U0), fail ).
cpp_array_item(E, init([item([], E)])) :- ( E = int(_) ; E = uint(_) ; E = long(_) ; E = ulong(_) ; E = bool(_) ; E = chr(_) ; E = float(_) ), !.
cpp_array_item(E, init([item([], E)])) :- catch(( ccl_type_of(E, T), T \== unknown, ccl_resolve_type(T, R), \+ R = arr(_, _), ( nb_getval('$cpp_in_lib', no) -> true ; \+ cpp_class_of_type(R, _) ) ), _, fail), !.   % a class's value too (1.6.219): `C() : arr{mk(1)} {}' over `A arr[1]' was `no matching constructor for initialization of 'A''
cpp_array_item(E, init([item([], E)])) :- nb_getval('$cpp_in_lib', no), E = call(F, _), ( F = tmpl(_, _) ; F = scoped(_, _) ), cpp_init_arg_class(E, _), !.   % ... and a template-id's (1.6.267): `two(const T &t) : a{pr<int, T>(7, t)} {}' over `pr<int, T> a[1]'
cpp_array_item(E, init([item([], E)])) :- E = init(_), nb_getval('$cpp_in_lib', no), !.   % ... one braced element (1.6.241; [dcl.init.aggr]/4): `C() : a{{1, {2, 3}, 4}} {}' over an `Ag a[2]' of three members was the array's own list, `excess elements in array initializer'
cpp_array_item(E, E).
%% AN ARRAY MEMBER'S ITEM THAT IS A PRVALUE OF THE ELEMENT'S CLASS IS THE ELEMENT ([class.copy.elision]/1; 1.6.196): `H() : arr{ T(3), 4 } { }' and `T arr[2] = { T(1), T(2) };' made a temporary and moved it. The
%% constructor's words are walked where its body is, so each such item goes as '$cpp_make' does (cpp_elem_from/6)
cpp_raw_items(T, init(Is0), init(Is)) :- catch(once(ccl_resolve_type(T, arr(_, E))), _, fail), !, cpp_raw_items_(Is0, E, Is).
cpp_raw_items(_, I, I).
cpp_raw_items_([], _, []).
cpp_raw_items_([item(Ds, V0)|Is0], E, [item(Ds, V)|Is]) :-
    ( V0 = init(Is9), nb_getval('$cpp_in_lib', no), cpp_class_of_type(E, C9), ( cpp_designated_items(Is9) -> true ; cpp_aggregate_class(C9), cpp_raw_inner(Is9) ) -> V = '$raw'(compound_lit(E, V0)) ; V0 = init(_) -> cpp_raw_items(E, V0, V) ; cpp_class_of_type(E, C), cpp_has_ctors(C), ( nb_current('$cpp_class_ctx', Cx) -> true ; Cx = none ), cpp_raw_made(Cx, V0, C) -> V = '$raw'(V0) ; V = V0 ), cpp_raw_items_(Is0, E, Is).
%% ... an aggregate's list that holds an object made in it (1.6.240): `C() : arr{{T(2), 2}} {}' over `struct Ag { T t; int k; }' moved each T once more than clang++
cpp_raw_inner(Is) :- member(item(_, X), Is), ( X = init(Js) -> cpp_raw_inner(Js) ; ( nb_current('$cpp_class_ctx', Cx) -> true ; Cx = none ), catch(cpp_quiet_type(Cx, X, _, T), _, fail), T \== unknown, cpp_class_of_type(T, C), cpp_has_ctors(C), cpp_raw_made(Cx, X, C) ), !.
cpp_raw_made(Cx, V0, C) :- catch(cpp_unevaluated(cpp_expr(Cx, V0, E)), error(not_lowered(_), _), fail), ( cpp_born_value(E, C) -> true ; E = stmt_expr(block(Is)), last(Is, expr(_, id(T))), atom(T), sub_atom(T, 0, _, _, '$tmp'), member(declaration(_, _, DT, [var(T, _, none)]), Is), cpp_class_of_type(DT, C1), C1 == C ), !.
cpp_array_items([], []).
cpp_array_items([E|Es], [item([], E)|Is]) :- cpp_array_items(Es, Is).
%% a class default-initialized with nothing to do: no constructor of its own written out (a `= default' one is dropped
%% as the implicit one; a constructor TEMPLATE counts the class as constructible but takes arguments), and no implicit
%% constructor needed -- no defaults, no base or member that constructs, no vtable
cpp_trivial_default(C) :- cpp_class(C, cls(_, _, Ms, _, _, _)), \+ memberchk(ctor(_, _, _, _, _), Ms), \+ '$cpp_mt'(C, ctor, _, _), \+ cpp_implicit_ctor_needed(C).   % a constructor TEMPLATE is a user-declared constructor: with one and no `= default', default-initialization goes through the template road or is refused, never left uninitialized
cpp_trivial_default(C) :- '$cpp_default_ctor'(C), \+ cpp_implicit_ctor_needed(C).     % `C() = default' beside other constructors: the implicit one, with nothing to do
%% VALUE-INITIALIZATION ZEROES THE OBJECT FIRST where the default constructor is not USER-PROVIDED ([dcl.init]/8; 0.127): the
%% implicit one, or `C() = default' in the class (dropped as the implicit one, '$cpp_default_ctor'). `R()', `new R()', `new (p)
%% R()' and a member's `r()' of `struct R { int a; Q q; }' ran R's implicit constructor alone, which builds q and leaves a: a
%% garbage a where clang++ gives 0. A constructor the class writes, or a constructor template that takes no argument, is
%% user-provided, and value-initialization is that constructor alone. A class with no bytes of its own is zeroed by nothing.
cpp_value_zeroes(C) :- \+ cpp_empty_class(C), \+ cpp_user_default_ctor(C).
cpp_user_default_ctor(C) :- cpp_class(C, cls(_, _, Ms, _, _, _)), member(M, Ms), M = ctor(_, _, Ps, _, _), cpp_user_ctor(M), cpp_params_no_args(Ps), !.
cpp_user_default_ctor(C) :- '$cpp_mt'(C, ctor, _, M), ( M = ctor(_, _, Ps, _, _) -> cpp_params_no_args(Ps) ; true ), !.
cpp_params_no_args([]).
cpp_params_no_args([P|Ps]) :- ( P = param(_, _, _) -> true ; P = param(pack(_), _) ), cpp_params_no_args(Ps).
%% C++20'S PARENTHESIZED AGGREGATE INITIALIZATION ([dcl.init.general]/16.5, /16.6.2.2; P0960; 0.197): where no constructor is
%% viable and the destination is an AGGREGATE -- a class no constructor of which is written (cpp_aggregate_class), a plain struct or
%% union, an array -- a parenthesized expression-list initializes it as a braced list of its values does: each element
%% copy-initialized from its value in order, the rest from their default member initializers or value-initialized, an array of
%% unknown bound as many elements as values. An aggregate's only constructors are the implicit copy and move, viable for ONE value
%% of its own class or of a class derived from it (cpp_aggregate_args, cpp_derived_value): that value is a copy, as before. Before,
%% `P p(1, 2);' reached the lowering as `ctor([1, 2])', `Q q(3, P(4, 5));' over an aggregate class (a default member initializer
%% makes one) was refused `no_constructor(Q, 2)', `new Q(1)' and the placement new of `v.emplace_back(14)' alike (`new Q{1}' too:
%% braces and parentheses are one node after `new'), `int a[](9, 10, 11);' a VLA initialized, and `is_constructible_v<P, int, int>'
%% false. A value that cannot be typed is no aggregate's (a copy is meant, or nothing is known).
cpp_paren_aggregate(T, As) :- As = [_|_], once(ccl_resolve_type(T, R)), \+ R = ref(_, _), \+ R = rref(_, _),
    (   cpp_class_of_type(T, C) -> cpp_aggregate_class(C), cpp_aggregate_args(As, T), \+ cpp_derived_value(As, C), \+ cpp_conv_value(As, C, T)
    ;   R = arr(_, _) -> true
    ;   cpp_plain_aggregate(T), cpp_aggregate_args(As, T) ), !.
%% ... nor one value of another class that converts to it, a conversion template's too, which the implicit copy constructor takes (1.6.214): `A<double> z(x);'
cpp_conv_value([A], C, T) :- nb_getval('$cpp_in_lib', no), A \= init(_), cpp_value_class(A, _, D), D \== C, cpp_conv_by_any_(explicit, D, T).
%% ... BELOW C++20 ([dcl.init.general]/16.6.2.2 is C++20's, P0960): an aggregate class's object from parenthesized values is a
%% construction that no constructor takes, clang++'s `no matching constructor for initialization of 'B'' at the declaration's
%% line, in the program's code (1.6.89; it was `not lowered yet: expr(ctor(...))'); a copy from the class's own value is a
%% constructor's, as cpp_paren_aggregate/2 has it
cpp_paren_agg_none(K, Wr, T0, As, W) :- \+ member(init(_), As), catch(cpp_type(T0, T), _, fail), cpp_paren_aggregate(T, As), cpp_agg_name(T, C), ( As = [A], K \== new -> cpp_arg_words(A, AS), ( catch(( ccl_resolve_type(T, RT), cpp_written_class_words(Wr, RT, B0) ), _, fail) -> B = B0 ; ( T0 = base(_, [typedef(X)]), atom(X) -> T1 = T0 ; T1 = T ), ir_type_aka(T1, B) ), W0 = class_cast_no_ctor(K, AS, B) ; W0 = no_matching_ctor(C) ),
    cpp_ctor_notes(call, C, As, Ns), cpp_noted(W0, Ns, W).
cpp_paren_agg_early(L, T0, As) :- As = [_|_], \+ As = [init(_)], \+ ccl_std_at_least(20), nb_getval('$cpp_in_lib', no), catch(cpp_type(T0, T), _, fail), cpp_paren_aggregate(T, As), cpp_agg_name(T, C), !, ( atom(C) -> cpp_deleted_ctor_check(C, As) ; true ), cpp_ctor_notes(call, C, As, Ns), cpp_noted(no_matching_ctor(C), Ns, W), cpp_refuse(L, W).
%% ... AND A BRACED LIST FOR A CLASS THAT IS NO AGGREGATE, one with a data member or a base that is not public, or from C++20 with a constructor that it declares
%% ([dcl.init.aggr]/1, [dcl.init.list]/3; 1.6.214): `struct B { int a; private: int b; }; B b{1, 2};' was the list of an aggregate and wrote b, where clang++ says that no
%% constructor takes it; `B b{}' and a list of one value of the class itself are constructors'
cpp_braces_barred(L, T0, init(Is)) :- Is = [_|_], nb_getval('$cpp_in_lib', no), catch(cpp_type(T0, T), _, fail), catch(ccl_resolve_type(T, R), _, fail), cpp_sl_class(R, C), \+ cpp_lib_class(C), ( cpp_class_of_type(R, C) -> cpp_aggregate_class(C) ; true ), cpp_agg_barred(C, R),
    findall(A, member(item([], A), Is), As), length(As, N), length(Is, N), \+ ( As = [A1], ( A1 = init(_) ; cpp_derived_value(As, C) ; cpp_conv_to_class(A1, C) ; \+ cpp_aggregate_args(As, T) ) ), !, cpp_ctor_notes(call, C, As, Ns), cpp_noted(no_matching_ctor(C), Ns, W), ( L == prog -> cpp_refuse_prog(W) ; cpp_refuse(L, W) ).
%% ... at the line of its parentheses, a mem-initializer's on a later line than its constructor's (1.6.196; the reader's note, ccl_einit_note/4)
cpp_paren_init_line(N, L, PL) :- integer(L), nb_current('$ccl_minits', Es), findall(X, ( member(m(N, X), Es), X >= L ), Xs), Xs \== [], !, min_list(Xs, PL).
cpp_paren_init_line(_, L, L).
cpp_paren_list_vars([var(N, T0, ctor([init(Is)]))|Vs], [var(N, T0, init(Is))|Vs]) :- cpp_paren_list_agg(T0, Is), !.
cpp_paren_list_vars([V|Vs], [V|Ws]) :- cpp_paren_list_vars(Vs, Ws).
cpp_paren_list_agg(T0, _) :- nb_getval('$cpp_in_lib', no), catch(cpp_type(T0, T), _, fail), cpp_class_of_type(T, C), cpp_aggregate_class(C), !.
cpp_paren_list_agg(T0, Is) :- cpp_paren_list(T0, Is).   % ... a plain struct's too (1.6.196)
cpp_agg_name(T, C) :- cpp_class_of_type(T, C0), !, C = C0.   % a class's, or a plain struct's or union's tag
cpp_agg_name(T, C) :- catch(ccl_resolve_type(T, base(_, [S])), _, fail), compound(S), S =.. [K, C|_], memberchk(K, [struct, union]), atom(C), C \== anon.
cpp_paren_agg_vars([], []).
cpp_paren_agg_vars([var(N, T0, ctor(As))|Vs], [var(N, T0, init(Items))|Ws]) :- As = [_|_], catch(cpp_type(T0, T), error(not_lowered(_), _), fail), cpp_paren_aggregate(T, As), !,
    cpp_paren_items(T, As, Items), cpp_paren_agg_vars(Vs, Ws).
cpp_paren_agg_vars([var(N, T0, ctor([A]))|Vs], [var(N, T0, cast(T, A))|Ws]) :- nb_getval('$cpp_in_lib', no), catch(cpp_type(T0, T1), error(not_lowered(_), _), fail), ir_unqual(T1, T), cpp_agg_value(A, T), !, cpp_paren_agg_vars(Vs, Ws).   % the conversion's value
cpp_paren_agg_vars([V|Vs], [V|Ws]) :- cpp_paren_agg_vars(Vs, Ws).
%% ... ITS ITEMS NARROW NOT ([dcl.init.general]/16.6.2.2: each element copy-initialized from its value, no list-initialization;
%% 1.6.75, mended after its chain): an arithmetic value for an arithmetic element of a plain struct, a union or an array is
%% the conversion the copy makes, written out, so that the braced list's narrowing (cpp_narrow_item/2) does not refuse it --
%% `P p(1.5, 2.7);', `int a[](1.5, 2);', `U u(1.5);' were refused; a nested braced list keeps its own narrowing
cpp_paren_items(T, As, Items) :- ( catch(cpp_paren_elem_types(T, As, MTs), _, fail) -> true ; MTs = [] ), cpp_paren_items_(As, MTs, Items).
cpp_paren_items_([], _, []).
cpp_paren_items_([A|As], MTs0, [item([], A1)|Is]) :- ( MTs0 = [MT|MTs] -> true ; MT = none, MTs = [] ), ( MT \== none, cpp_paren_arith(MT, A) -> ( MT = base(Q, S) -> A1 = cast(base([paren_item|Q], S), A) ; A1 = cast(MT, A) ) ; A1 = A ), cpp_paren_items_(As, MTs, Is).   % marked, for cpp_init_conv/3 (1.6.196)
cpp_paren_elem_types(T, As, MTs) :- once(ccl_resolve_type(T, R)), ( R = arr(_, ET) -> findall(ET, member(_, As), MTs)
    ; cpp_class_of_type(T, C), cpp_list_based(T) -> \+ '$cpp_vbase'(C), cpp_direct_bases(C, Bs), cpp_class(C, cls(_, Ds, _, _, _, _)), findall(MT, ( member(B, Bs), MT = base([], [typedef(B)]) ; member(member(MT, N, _), Ds), N \== '$base', N \== '$vptr' ), MTs)   % ... its bases, then its members (1.6.300): `R x = R(P(8, 2), 2.5);' was narrowed
    ; cpp_class_of_type(T, C) -> cpp_class_l(C, cls(none, Data, _, _, _)), \+ '$cpp_extra'(C, _), findall(MT, ( member(member(MT, N, _), Data), N \== '$base', N \== '$vptr' ), MTs)   % a class of no base: its members in order
    ; ( R = base(_, [struct(_, _)]) ; R = base(_, [union(_, _)]) ), ccl_members_of(R, Ms), findall(MT, member(member(MT, _, _), Ms), MTs) ).
cpp_paren_arith(MT, A) :- catch(( ccl_resolve_type(MT, base(_, [K|_])), atom(K), K \== void, ccl_basic_type(K), cpp_arg_type(A, AT), AT \== unknown, ccl_resolve_type(AT, base(_, [K2|_])), atom(K2), K2 \== void, ccl_basic_type(K2) ), _, fail), !.
cpp_derived_value([E], C) :- catch(( cpp_aggregate_arg_type(E, AT0), ccl_unref(AT0, AT1), cpp_class_of_type(AT1, D) ), _, fail), cpp_derives(D, C), !.
cpp_aggregate_args([_, _|_], _).                                                          % several values: the list of an aggregate
cpp_aggregate_args([E], MT) :- catch(( cpp_aggregate_arg_type(E, AT0), ccl_unref(AT0, AT1), cpp_strip_quals(AT1, _, AT), \+ cpp_same_type(AT, MT), \+ cpp_agg_converts(AT, MT) ), _, fail).   % ... one value of ANOTHER type, known (a value of the member's own type is its copy)
cpp_aggregate_args([E], _) :- nonvar(E), E = init(_).   % ... and ONE BRACED LIST (1.6.132): the first member's own list, never a copy -- `new V{ { 6, 7 } }' over a union whose first member is a struct was `not lowered yet: expr(init(...))', the list stored as a value
%% ... NOR ONE THAT CONVERTS TO THE AGGREGATE (1.6.214; [dcl.init.general]/16.6.2.1: its copy constructor takes the conversion's value): `S s(b);' and `S(b)' of a plain
%% S and a class with `operator S', its own or its base's, were `no matching constructor for initialization of 'S'', a valid program
cpp_agg_converts(AT, MT) :- nb_getval('$cpp_in_lib', no), cpp_class_of_type(AT, D), cpp_plain_aggregate(MT), cpp_conv_op(explicit, ccast(static, AT, int(0)), D, MT, _, _), !.
cpp_agg_value(A, T) :- catch(( cpp_aggregate_arg_type(A, AT0), ccl_unref(AT0, AT1), cpp_strip_quals(AT1, _, AT), cpp_agg_converts(AT, T) ), _, fail), !.
cpp_aggregate_arg_type(E, T) :- cpp_arg_type(E, T), T \== unknown, !.
cpp_aggregate_arg_type(E, T) :- ( cpp_class_ctx(Cx) -> true ; Cx = none ), cpp_expr(Cx, E, E1), E1 \== E, ccl_type_of(E1, T), T \== unknown.   % IN THE CLASS BEING BUILT, as cpp_init_arg_class asks: `__rep_(__short())' names a type nested in the class, which the raw form cannot tell
%% a SCALAR member, its type resolved first (0.112): libc++'s basic_format_args writes `size_t __size_{0};', and the type
%% as written, `typedef(size_t)', is no spelled base type -- the braced list reached the lowering as the value assigned
%% A bool FROM nullptr BY A DIRECT INITIALIZATION (1.6.214; [conv.bool], [dcl.init.general]/16.8): `b(nullptr)' and `b{nullptr}' of a constructor's initializers and
%% `bool b{nullptr};' of a member are false, with clang++'s word; each was refused, `cannot initialize a member subobject of type 'bool'', as `bool b = nullptr;' is
cpp_direct_bool(MT, E, E1) :- ( ( E == nullptr -> true ; E = '$narrow_checked'(_, X), X == nullptr ), nb_getval('$cpp_in_lib', no), catch(( cpp_type(MT, T), ccl_resolve_type(T, RT) ), _, fail), ir_bool_type(RT) -> E1 = '$direct_null' ; E1 = E ).
cpp_scalar_member_type(MT) :- ( cpp_scalar_type(MT) -> true ; catch(( cpp_type(MT, T), ccl_resolve_type(T, RT) ), _, fail), cpp_scalar_type(RT) ).
%% a class with no constructor of its own but defaults to set, or a base to construct: C.C.0
cpp_implicit_ctor(L, C, B, Defaults, Fs) :- cpp_with_fsig(fsig(ctor, C, C, none, [], false, [], none), cpp_implicit_ctor_5(L, C, B, Defaults, Fs)).   % (its own name, which a source location in a default member initializer gives, 1.6.287)
cpp_implicit_ctor_5(L, C, B, Defaults, Fs) :- cpp_implicit_ctor_(L, C, B, Defaults, F), cpp_nv_twin(C, F, cpp_implicit_ctor_(L, C, B, Defaults, F2), F2, Fs, Fs1), cpp_vbv_twin(C, F, cpp_implicit_ctor_(L, C, B, Defaults, F3), F3, Fs1, []).
cpp_implicit_ctor_(L, C, B, Defaults, function(L, none, base([], [void]), Name, Params, false, Body1)) :-
    cpp_mangle(C, C, [], Name), cpp_this_type(C, [], [fresh], ThisT), cpp_vtt_params(C, [param(ThisT, this)], Params),
    ( cpp_nv_body(C) -> true ; ccl_declare(Name, fn(base([], [void]), Params, false)) ),   % the base variant is declared under its own name (cpp_nv_twin)
    ccl_scope_push, cpp_declare_params(Params),   % `this' is in scope while the DEFAULT MEMBER INITIALIZERS are built, as a written constructor's parameters are (0.115): libc++ 18's `__output_buffer<_CharT> __output_{__storage_.__begin(), __storage_.__buffer_size, this};' deduces its constructor template's `_Tp' from `this' (std::formatted_size)
    ( catch(cpp_implicit_making(cpp_ctor_body(L, C, B, Defaults, [], block([]), Body0)), E0, (ccl_scope_pop, throw(E0))) -> ccl_scope_pop ; ccl_scope_pop, fail ),   % its parts asked by its class's default construction, never here (cpp_ctor_parts_check/4, 1.6.55)
    cpp_method_body(C, Params, Body0, Body1).
%% a body under its parameters, the class's members in reach
cpp_method_body(Ctx, Params, Body, Body1) :- cpp_method_body(Ctx, none, Params, Body, Body1).
cpp_body_ctx(C) :- ( nb_current('$cpp_body_ctx', C0) -> C = C0 ; C = none ).
cpp_method_body(Ctx, Ret, Params, Body, Body1) :- cpp_where(body(Ctx), cpp_method_body_(Ctx, Ret, Params, Body, Body1)).
cpp_method_body_(Ctx, Ret, Params, Body, Body1) :-
    ( nb_current('$cpp_ret', R0) -> true ; R0 = none ), nb_setval('$cpp_ret', Ret),
    cpp_body_ctx(BC0), nb_setval('$cpp_body_ctx', Ctx),   % the context of the body being walked, for what asks it without a Ctx of its own (an operator's access, 0.127)
    (   catch(( ccl_scope_push, cpp_declare_params(Params), cpp_coro_skeleton(Ret, Params, Body, BodyK0), cpp_nrvo(Ret, BodyK0, BodyK), cpp_rc_body(Ctx, BodyK, Body9), cpp_coro_body(BodyK, Body9, Body0), ccl_scope_pop ),
              Err, ( nb_setval('$cpp_ret', R0), nb_setval('$cpp_body_ctx', BC0), throw(Err) ))
    ->  nb_setval('$cpp_ret', R0), nb_setval('$cpp_body_ctx', BC0)
    ;   nb_setval('$cpp_ret', R0), nb_setval('$cpp_body_ctx', BC0), fail ),   % THE RESULT TYPE IS RESTORED ON EVERY EXIT (0.115): a body whose walk threw (a refusal inside an instance that a candidate check catches) left its own result type behind, and `return 0;' in main converted through `vector(size_type)' after `v | views::reverse'
    Body1 = Body0, cpp_param_classes(Params).   % A BY-VALUE PARAMETER IS THE CALLER'S TO DESTROY (0.207; the Itanium C++ ABI's 3.1.2.3, as clang and gcc have it, at the end of the caller's full-expression, cpp_copies_/3): the callee destroyed it at every exit, so a call from clang's code destroyed it twice and a call into clang's code never
%% EACH PARAMETER'S CLASS IS ASKED, so the unit knows it (0.207): the lowering lays a by-value parameter's class out, and a header's
%% class is loaded when it is first asked (cpp_class/2) -- the callee's destructor defers asked it of every parameter, and with them
%% gone `void operator delete(D *, std::destroying_delete_t)' was `class(destroying_delete_t)', the tag's class never loaded
cpp_param_classes(Ps) :- forall(( member(P, Ps), ( P = param(T, N) ; P = param(T, N, _) ), N \== this ), ( cpp_class_of_type(T, _) -> true ; true )).
%% A DEFAULT ARGUMENT FOR A REFERENCE PARAMETER IS JUDGED AS A DECLARATION'S INITIALIZER IS (1.6.133; [dcl.fct.default]/5,
%% [dcl.init.ref]/5; cpp_ref_init_check/2): `int f(int &x = 5)' built, the reference bound to a temporary at each call that
%% gave no argument; clang++'s `non-const lvalue reference to type 'int' cannot bind to a temporary of type 'int''. A function
%% of the program's at file or namespace scope is asked, a definition and a declaration, at its line (cpp_item/2)
cpp_param_default_refs(Ps) :- ( nb_getval('$cpp_in_lib', no) -> forall(( member(param(T, N, D), Ps), N \== this, nonvar(D), D \== none ), ( catch(cpp_ref_init_check(T, D), error(not_lowered(W), Wh), ( cpp_param_noted(N, W, W1), throw(error(not_lowered(W1), Wh)) )), cpp_dep_default(D), cpp_dflt_str(T, D) )) ; true ).
cpp_dflt_str(T, D) :- ( \+ cpp_c_built_as_cpp, ir_writable_lit(D, T, A) -> cpp_warn(writable_str(A, D)) ; true ).   % (1.6.214, ir_writable_str/2)
%% ... with clang++'s note at the parameter (1.6.196)
cpp_param_noted(N, W, W1) :- ( W = with_notes(W0, Ns) -> true ; W0 = W, Ns = [] ), ( cpp_closure_line(L) -> true ; L = 0 ), ( atom(N), N \== anon, N \== none, \+ sub_atom(N, 0, 1, _, '$') -> S = ['passing argument to parameter ''', N, ''' here'] ; S = ['passing argument to parameter here'] ),
    append(Ns, [n(L, S)], Ns1), W1 = with_notes(W0, Ns1).
%% UNDER -g A DESTRUCTOR RUN AT A SCOPE'S END HAS THE LINE OF THE SCOPE'S CLOSING BRACE, on every exit (0.139), as clang's
%% has: the reader recorded it against the declaration's line and name (ccl_note_scope_end/2); without the record (no -g,
%% or a library's code) the declaration's own line, as before
cpp_scope_end(L, N, LE) :- ( nb_current('$ccl_scope_ends', Es), Es \== [], memberchk(v(L, N, E), Es) -> LE = E ; LE = L ).
%% the unnamed parameters take a name by position, `$argK' (0.134), in the function's own list, every function of the unit's
%% output, in a namespace or an `extern "C"' block too
cpp_name_anon_items([], []).
cpp_name_anon_items([I|Is], [J|Js]) :- cpp_name_anon_item(I, J), cpp_name_anon_items(Is, Js).
cpp_name_anon_item(function(L, Sto, R, N, Ps, V, B), function(L, Sto, R, N, Ps1, V, B)) :- B \== none, memberchk(param(_, anon), Ps), !, cpp_name_anon_ps(Ps, 1, B, Ps1).
cpp_name_anon_item(namespace(L, N, Is), namespace(L, N, Js)) :- !, cpp_name_anon_items(Is, Js).
cpp_name_anon_item(extern_c(L, Is), extern_c(L, Js)) :- !, cpp_name_anon_items(Is, Js).
cpp_name_anon_item(I, I).
cpp_name_anon_ps([], _, _, []).
cpp_name_anon_ps([param(T, anon)|Ps], K, B, [param(T, N)|Qs]) :- atom_concat('$arg', K, N), cpp_mentions(B, id(N)), !, K1 is K + 1, cpp_name_anon_ps(Ps, K1, B, Qs).
cpp_name_anon_ps([P|Ps], K, B, [P|Qs]) :- K1 is K + 1, cpp_name_anon_ps(Ps, K1, B, Qs).
