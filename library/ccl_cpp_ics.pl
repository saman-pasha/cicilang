%% ccl_cpp_ics.pl -- implicit conversion sequences as the standard has them (1.6.295; [over.best.ics], [over.ics.rank], [over.match.best], [dcl.init.ref]): what a parameter makes of an argument, which of two is
%% the better, and the best function of a set, for the program's calls whose types are all told here. A type is a term of its own, its qualifiers a sorted list at each level: `b(CV, K)' with K a canonical arithmetic
%% type `arith(Specs)', `void', `nullptr', `enum(E)', `scoped(E)' or `class(C)'; `p(CV, T)'; `lr(T)', `rr(T)'; `a(N, T)'; `f(R, Ps, Variadic, Noexcept)'; `m(CV, C, T)'. A call with an argument or a parameter that
%% is not told -- a braced list, a name of several functions, a library's class that the argument is not of -- is unknown here (the predicates fail), and the older roads stand.
%% A part of the C++ desugaring that ccl_cpp.pl loads.

cpp_ics_type(T0, N) :- cpp_type_or_self(T0, T1), catch(once(ccl_resolve_type(T1, T)), _, fail), cpp_ics_norm(T, N), !.
cpp_ics_cv(Q, CV) :- ( is_list(Q) -> findall(X, ( member(X, [const, volatile]), memberchk(X, Q) ), CV) ; CV = [] ).
cpp_ics_norm(ref(_, T), lr(N)) :- !, cpp_ics_type(T, N0), ( N0 = lr(_) -> N0 = lr(N) ; N0 = rr(N1) -> N = N1 ; N = N0 ).
cpp_ics_norm(rref(_, T), R) :- !, cpp_ics_type(T, N0), ( N0 = lr(_) -> R = N0 ; N0 = rr(_) -> R = N0 ; R = rr(N0) ).
cpp_ics_norm(ptr(Q, T), p(CV, N)) :- !, cpp_ics_cv(Q, CV), cpp_ics_type(T, N).
cpp_ics_norm(arr(K0, E), a(K, N)) :- !, ( K0 == none -> K = none ; catch(ccl_const_eval(K0, K1), _, fail), integer(K1) -> K = K1 ; fail ), cpp_ics_type(E, N).
cpp_ics_norm(memptr(C0, Q, M), m(CV, C, N)) :- !, atom(C0), ( cpp_class_of_type(base([], [typedef(C0)]), C) -> true ; C = C0 ), cpp_ics_cv(Q, CV), cpp_ics_type(M, N).
cpp_ics_norm(fn(R, Ps, V), f(NR, NPs, Va, Nx)) :- !, cpp_ics_type(R, NR), findall(NP, ( member(P, Ps), cpp_ics_ptype(P, NP0), cpp_ics_decay(NP0, NP1), cpp_ics_top(NP1, _, NP) ), NPs), length(Ps, K), length(NPs, K),
    ( cpp_fn_type_nx(fn(R, Ps, V)) -> Nx = y ; Nx = n ), ( ( V == true ; compound(V), V = q(true, _) ) -> Va0 = y ; Va0 = n ), ( compound(V), cpp_fn_q(V, _, Qs0), cpp_quals_no_nx(Qs0, Qs1), sort(Qs1, Qs), Qs \== [] -> Va1 = q(Va0, Qs) ; Va1 = Va0 ), ( ccl_gattr_of(R, cc(CC)), CC \== sysv_abi -> Va = cc(CC, Va1) ; Va = Va1 ).   % (a calling convention is of the type, 1.6.300)
cpp_ics_norm(T, b(CV, K)) :- T = base(Q, _), cpp_ics_cv(Q, CV), cpp_ics_kind(T, K).
cpp_ics_ptype(P, N) :- ( P = param(T, _) ; P = param(T, _, _) ), !, T \= pack(_), cpp_ics_type(T, N).
cpp_ics_kind(T, nullptr) :- ccl_nullptr_type(T), !.
cpp_ics_kind(base(_, [void]), void) :- !.
cpp_ics_kind(T, K) :- ( T = base(_, [enum_class(E, _)]) -> K = scoped(E) ; cpp_enum_type(T, E), E \== anon, ( ccl_scoped_enum(E) -> K = scoped(E) ; K = enum(E) ) ), !.
cpp_ics_kind(T, arith(S)) :- ccl_is_arith(T), \+ cpp_enum_type(T, _), !, cpp_bare_type(T, base(_, S)).
cpp_ics_kind(T, class(C)) :- cpp_set_class(T, C), atom(C).
%% the top qualifiers of a type and the type without them, an array's its element's
cpp_ics_top(b(CV, K), CV, b([], K)).
cpp_ics_top(p(CV, T), CV, p([], T)).
cpp_ics_top(m(CV, C, T), CV, m([], C, T)).
cpp_ics_top(a(N, T), CV, a(N, T1)) :- cpp_ics_top(T, CV, T1).
cpp_ics_top(f(R, Ps, V, X), [], f(R, Ps, V, X)).
cpp_ics_decay(a(_, T), p([], T)) :- !.
cpp_ics_decay(f(R, Ps, V, X), p([], f(R, Ps, V, X))) :- !.
cpp_ics_decay(T, T).
cpp_ics_bare(T, T1) :- cpp_ics_top(T, _, T1).
cpp_ics_sub(A, B) :- \+ ( member(X, A), \+ memberchk(X, B) ).
%% SIMILAR TYPES, AND THE QUALIFICATION CONVERSION OF ONE TO THE OTHER ([conv.qual]/2, /3), the top level aside
cpp_ics_similar(T, U) :- cpp_ics_bare(T, T1), cpp_ics_bare(U, U1), cpp_ics_similar_(T1, U1).
cpp_ics_similar_(p(_, T), p(_, U)) :- !, cpp_ics_similar(T, U).
cpp_ics_similar_(m(_, C, T), m(_, D, U)) :- !, C == D, cpp_ics_similar(T, U).
cpp_ics_similar_(a(N, T), a(M, U)) :- !, N == M, cpp_ics_similar(T, U).
cpp_ics_similar_(T, U) :- T == U.
cpp_ics_qual(T, U) :- cpp_ics_similar(T, U), cpp_ics_levels(T, Ls), cpp_ics_levels(U, Ms), cpp_ics_qual_(Ls, Ms, yes).
%% ... the qualifiers under each pointer: each level's in the other's, and where one differs const at every level between
cpp_ics_levels(p(_, T), [CV|Ls]) :- !, cpp_ics_top(T, CV, _), cpp_ics_levels(T, Ls).
cpp_ics_levels(m(_, _, T), [CV|Ls]) :- !, cpp_ics_top(T, CV, _), cpp_ics_levels(T, Ls).
cpp_ics_levels(a(_, T), Ls) :- !, cpp_ics_levels(T, Ls).
cpp_ics_levels(_, []).
cpp_ics_qual_([], [], _).
cpp_ics_qual_([A|As], [B|Bs], C) :- cpp_ics_sub(A, B), ( A == B -> true ; C == yes ), ( C == yes, memberchk(const, B) -> C1 = yes ; C1 = no ), cpp_ics_qual_(As, Bs, C1).
%% a STANDARD CONVERSION of a value of From to To ([conv]), both with no reference and no top qualifiers, From's array and function their pointers: c(Rank, Kind), 1 exact, 2 a promotion, 3 a conversion; X is null
%% for an integer's zero; AT and PT the types as the tables have them, whose promotion they tell
cpp_ics_std(T, U, _, _, _, c(1, id)) :- T == U, !.
cpp_ics_std(b(_, nullptr), U, _, _, _, C) :- !, ( U = p(_, _) ; U = m(_, _, _) ), C = c(3, null).
cpp_ics_std(b(_, arith(_)), U, null, _, _, C) :- ( U = p(_, _) ; U = m(_, _, _) ; U = b(_, nullptr) ), !, C = c(3, null).
cpp_ics_std(b(_, K), b(_, arith(S)), _, AT, PT, C) :- !, ( K = arith(_) -> true ; K = enum(_) ), ( cpp_ics_bool(S) -> C = c(3, num) ; cpp_promotes_to_underlying(AT, PT) -> C = c(2, under) ; cpp_promotes_to(AT, PT) -> C = c(2, prom) ; C = c(3, num) ).
cpp_ics_std(T, b(_, arith(S)), _, _, _, c(3, ptrbool)) :- !, ( T = p(_, _) ; T = m(_, _, _) ), cpp_ics_bool(S).
cpp_ics_std(p(_, f(R, Ps, V, y)), p(_, f(R1, Ps1, V1, n)), _, _, _, c(1, fn)) :- R == R1, Ps == Ps1, V == V1, !.
cpp_ics_std(m(_, C, f(R, Ps, V, y)), m(_, D, f(R1, Ps1, V1, n)), _, _, _, K) :- R == R1, Ps == Ps1, V == V1, ( C == D -> K = c(1, fn) ; cpp_derives(D, C), K = c(3, mbase(C, D)) ), !.   % a member function's too ([conv.fctptr]; 1.6.296)
cpp_ics_std(T, U, _, _, _, c(1, qual)) :- cpp_ics_qual(T, U), !.
cpp_ics_std(p(_, T), p(_, b(CV, void)), _, _, _, c(3, ptrvoid)) :- T \= f(_, _, _, _), cpp_ics_top(T, CV0, _), cpp_ics_sub(CV0, CV), !.
cpp_ics_std(p(_, b(CV0, class(D))), p(_, b(CV, class(C))), _, _, _, c(3, ptrbase(D, C))) :- D \== C, cpp_derives(D, C), cpp_ics_sub(CV0, CV), !.
cpp_ics_std(m(_, C, T), m(_, D, U), _, _, _, c(3, mbase(C, D))) :- C \== D, cpp_derives(D, C), ( T == U -> true ; cpp_ics_qual(p([], T), p([], U)) ), !.
cpp_ics_bool(S) :- ( memberchk(bool, S) ; memberchk('_Bool', S) ), !.
%% AN ARGUMENT: v(T, Cat, X, AT, A), its type with its qualifiers, its category, `null' or a string literal's `str', the table's type and the expression
cpp_ics_arg(A, _) :- ( var(A) ; A = '$braced'(_) ), !, fail.
cpp_ics_arg(init(Is), v(list, prvalue, list(Vs), none, init(Is))) :- !, is_list(Is), findall(X, member(item([], X), Is), Xs), length(Is, N), length(Xs, N), cpp_ics_args(Xs, Vs).
cpp_ics_arg(nullptr, v(b([], nullptr), prvalue, null, base([], [nullptr_t]), nullptr)) :- !.
cpp_ics_arg(A, v(N, lvalue, str, AT, A)) :- cpp_string_literal(A, AT), !, cpp_ics_type(AT, N).
cpp_ics_arg(A, v(b([], class(C)), prvalue, none, base([], [typedef(C)]), A)) :- A = stmt_expr(block(Is)), last(Is, expr(_, id(T))), atom(T), sub_atom(T, 0, _, _, '$tmp'), ( ccl_declared(T, TT) -> true ; ccl_global('$cpp_temps', Ts, none), is_list(Ts), member(tmp(T, TT, _), Ts) ), \+ TT = ref(_, _), \+ TT = rref(_, _), cpp_class_of_type(TT, C), atom(C), !.   % a temporary that the walk made, which no second walk asks (it noted the compiler's own memset as the program's)
cpp_ics_arg(A, v(N, Cat, X, AT, A)) :- \+ cpp_ics_named_set(A), ( ( A == this ; A == id(this) ; cpp_ics_value_form(A) ) -> Cat0 = prvalue ; cpp_xvalue_object(A) -> Cat0 = xvalue ; cpp_arg_lvalue(A) -> Cat0 = lvalue ; Cat0 = prvalue ),
    ( A = comma(_, A9) -> true ; A9 = A ), catch(cpp_arg_type(A9, AT8), _, fail), AT8 \== unknown, \+ cpp_raw_type(AT8), cpp_ics_fn_type(A, AT8, AT0), ccl_unref(AT0, AT), cpp_ics_type(AT, N7), ( Cat0 == xvalue, catch(ccl_resolve_type(AT, fn(_, _, _)), _, fail) -> Cat = lvalue ; Cat = Cat0 ),   % (an rvalue reference to a function names an lvalue, [expr.call]/13; 1.6.300)
    ( A = cond(_, _, _), N7 = b(CV7, class(C7)), \+ memberchk(const, CV7), catch(cpp_obj_const(A, const), _, fail) -> N0 = b([const|CV7], class(C7)) ; N0 = N7 ), ( Cat == prvalue, N0 \= b(_, class(_)), N0 \= a(_, _) -> cpp_ics_bare(N0, N) ; N = N0 ),
    ( N = b(_, arith(_)), cpp_null_constant(A) -> X = null ; X = none ).   % (a class's value is not asked: the question walks it)
%% ... a number's or a pointer's expression whose type is told is a value, with no second walk of it (cpp_arg_lvalue/1 makes one of each form that is no lvalue, a sum's at each level)
cpp_ics_value_form(A) :- compound(A), functor(A, F, _), memberchk(F, [bin, neg, pos, bitnot, not, addr, cast, int, uint, long, ulong, float]), catch(ccl_type_of(A, T), _, fail), nonvar(T), T \== unknown, T \= ref(_, _), T \= rref(_, _), catch(once(ccl_resolve_type(T, R)), _, fail), ( R = ptr(_, _) -> true ; ccl_is_arith(R) ), !.
%% ... a function's name has the type of its declaration, its noexcept with it ([dcl.fct]/8)
cpp_ics_fn_type(A, _, T) :- ( A = addr(B) -> true ; B = A ), B = id(F), atom(F), \+ cpp_local(F), catch(cpp_decltype_of(B, T1), _, fail), ccl_unref(T1, T2), catch(once(ccl_resolve_type(T2, T4)), _, fail), T4 = fn(R4, Ps4, V4), !,
    ( \+ cpp_fn_type_nx(T4), cpp_nx_source(B) -> ( nonvar(V4), V4 = q(W4, Qs4) -> V5 = q(W4, [noexcept|Qs4]) ; V5 = q(V4, [noexcept]) ), T3 = fn(R4, Ps4, V5) ; T3 = T4 ), ( A = addr(_) -> T = ptr([], T3) ; T = T3 ).
cpp_ics_fn_type(_, T, T).
%% ... a name of several functions, or of a template, has no type of its own; one function's has
cpp_ics_named_set(A) :- ( A = addr(B) -> true ; B = A ), ( cpp_fn_template_ref(A, _) -> true ; B = id(F), atom(F), \+ cpp_local(F), findall(x, catch('$cpp_fn'(F, _, _, _, _), _, fail), [_, _|_]) -> true ; ( B = scoped(_, _) ; B = tmpl(_, _) ) ), !.
%% THE SEQUENCE OF A PARAMETER OF THE TYPE PT FOR THE ARGUMENT V: none, ell, amb, std(C, Ref, To) or user(F, std(C, Ref, To)), Ref `val' or r(Kind, Bound), what a reference of the kind lr or rr is bound to:
%% an lvalue, an rvalue or a function's lvalue
cpp_ics(PT, V, S) :- cpp_ics_type(PT, N), cpp_ics_of(N, PT, V, user, S).
cpp_ics_of(N, PT, v(list, _, list(Vs), _, A), M, S) :- !, cpp_ics_list(N, PT, Vs, A, M, S).
cpp_ics_of(lr(T), PT, V, M, S) :- !, V = v(U, Cat, _, _, _),
    (   cpp_ics_compat(T, U, C) -> ( Cat == lvalue -> cpp_ics_bound(U, B), S = std(C, r(lr, B), T) ; cpp_ics_const_only(T) -> S = std(C, r(lr, rvalue), T) ; S = none )
    ;   cpp_ics_related(T, U) -> ( cpp_ics_const_only(T), cpp_ics_remade(T, U) -> cpp_ics_temp(T, PT, V, M, r(lr, rvalue), S) ; S = none )   % less qualified than the argument, but where a temporary takes its value ([dcl.init.ref]/5.4.4)
    ;   cpp_ics_class_of(U, D), M == user, cpp_ics_convs(D, V, Cs), findall(S1, ( member(cf(F, R), Cs), R = lr(R1), cpp_ics_compat(T, R1, C1), S1 = user(F, std(C1, r(lr, lvalue), T)) ), Ss), Ss \== [] -> cpp_ics_one_of(Ss, S)
    ;   M == user, cpp_ics_class_of(U, D9), \+ cpp_ics_closure(D9), \+ cpp_ics_convs(D9, V, _) -> fail   % a class whose conversion functions are not told (1.6.296): a std::reference_wrapper for a `Counter &'
    ;   cpp_ics_const_only(T) -> cpp_ics_temp(T, PT, V, M, r(lr, rvalue), S)
    ;   S = none ).
cpp_ics_of(rr(T), PT, V, M, S) :- !, V = v(U, Cat, _, _, _),
    (   cpp_ics_compat(T, U, C) -> ( U = f(_, _, _, _) -> S = std(C, r(rr, fn), T) ; Cat == lvalue -> S = none ; S = std(C, r(rr, rvalue), T) )
    ;   cpp_ics_related(T, U) -> ( Cat \== lvalue, cpp_ics_remade(T, U) -> cpp_ics_temp(T, PT, V, M, r(rr, rvalue), S) ; S = none )
    ;   cpp_ics_class_of(U, D), M == user, cpp_ics_convs(D, V, Cs), findall(S1, ( member(cf(F, R), Cs), R \= lr(_), ( R = rr(R1) -> true ; R1 = R ), cpp_ics_compat(T, R1, C1), S1 = user(F, std(C1, r(rr, rvalue), T)) ), Ss), Ss \== [] -> cpp_ics_one_of(Ss, S)
    ;   cpp_ics_temp(T, PT, V, M, r(rr, rvalue), S0), ( S0 = user(cv(_, CT, _, _), _), cpp_ics_type(CT, lr(_)) -> S = none ; S = S0 ) ).   % (clang's: an rvalue's reference takes no conversion function's lvalue)
cpp_ics_of(T0, PT, V, M, S) :- cpp_ics_decay(T0, T1), cpp_ics_bare(T1, T), cpp_ics_value(T, PT, V, M, val, S).
cpp_ics_const_only(T) :- T \= f(_, _, _, _), cpp_ics_top(T, CV, _), CV == [const].
cpp_ics_remade(T, U) :- cpp_ics_top(T, CT, T1), cpp_ics_top(U, CU, _), T1 \= b(_, class(_)), cpp_ics_sub(CU, CT).
cpp_ics_bound(U, B) :- ( U = f(_, _, _, _) -> B = fn ; B = lvalue ).
cpp_ics_class_of(b(_, class(D)), D).
%% ... a reference's type T over the argument's type U: related, and compatible with the conversion that the binding is ([dcl.init.ref]/4, [over.ics.ref]/1)
cpp_ics_related(T, U) :- ( cpp_ics_similar(T, U) -> true ; cpp_ics_bare(T, b(_, class(C))), cpp_ics_bare(U, b(_, class(D))), cpp_derives(D, C) -> true ; cpp_ics_fn_drop(T, U) ), !.
cpp_ics_fn_drop(f(R, Ps, V, n), f(R1, Ps1, V1, y)) :- R == R1, Ps == Ps1, V == V1.
cpp_ics_compat(T, U, C) :- cpp_ics_top(T, CT, T1), cpp_ics_top(U, CU, U1),
    (   T1 == U1 -> cpp_ics_sub(CU, CT), C = c(1, id)
    ;   T1 = b(_, class(B)), U1 = b(_, class(D)) -> cpp_derives(D, B), cpp_ics_sub(CU, CT), C = c(3, base(D, B))
    ;   cpp_ics_fn_drop(T1, U1) -> C = c(1, id)
    ;   cpp_ics_qual(p([], U), p([], T)), C = c(1, qual) ), !.
%% ... a temporary of the reference's type, made of the argument as a parameter of that type is ([over.ics.ref]/2)
cpp_ics_temp(T, PT, V, M, B, S) :- ( T = f(_, _, _, _) ; T = a(_, _) ), !, ( V = v(b(_, class(_)), _, _, _, _), M == user -> cpp_ics_value(T, PT, V, M, B, S) ; S = none ).
cpp_ics_temp(T, PT, V, M, B, S) :- cpp_ics_bare(T, T1), cpp_ics_value(T1, PT, V, M, B, S0), ( S0 = std(C, _, _) -> S = std(C, B, T) ; S0 = user(F, std(C, _, _)) -> S = user(F, std(C, B, T)) ; S = S0 ).
%% A BRACED LIST'S ([over.ics.list], clang's TryListConversion): a reference is bound to its one related element or to a temporary that the list makes, `std::initializer_list<X>' and an array take the worst of their
%% elements, an aggregate is a user's conversion where the list initializes it, another class by the constructor that the list chooses, and a scalar takes its one element, or none
cpp_ics_list(lr(T), PT, Vs, A, M, S) :- !, ( cpp_ics_list_one(T, Vs, V) -> cpp_ics_of(lr(T), PT, V, M, S) ; cpp_ics_list(T, PT, Vs, A, M, S0), ( S0 == none -> S = none ; cpp_ics_const_only(T) -> cpp_ics_rebound(S0, r(lr, rvalue), T, S) ; S = none ) ).
cpp_ics_list(rr(T), PT, Vs, A, M, S) :- !, ( cpp_ics_list_one(T, Vs, V) -> cpp_ics_of(rr(T), PT, V, M, S) ; cpp_ics_list(T, PT, Vs, A, M, S0), ( S0 == none -> S = none ; cpp_ics_rebound(S0, r(rr, rvalue), T, S) ) ).
cpp_ics_list(b(_, class(C)), PT, Vs, A, M, S) :- !,
    (   Vs = [v(U, Ct, X, AT, A1)], U = b(_, class(D)), ( D == C -> true ; cpp_derives(D, C) ) -> cpp_ics_of(b([], class(C)), PT, v(U, Ct, X, AT, A1), M, S)
    ;   catch('$cpp_inst'(C, inst(initializer_list, [E])), _, fail) -> cpp_ics_type(E, NE), cpp_ics_each(Vs, NE, E, M, Ss), cpp_ics_worst(Ss, S0), ( S0 == none -> S = none ; S = il(S0) )
    ;   \+ cpp_lib_class(C), \+ cpp_ics_closure(C), ( M \== user -> S = none
        ; ( catch(cpp_aggregate_class(C), _, fail) -> true ; \+ catch(cpp_class(C, _), _, fail) ) -> A = init(Is), ( cpp_ics_agg_unfit(base([], [typedef(C)]), Is) -> S = none ; cpp_list_bad(base([], [typedef(C)]), value, Is, Fs), \+ cpp_ics_narrows(Fs) -> S = none ; catch(cpp_default_ctor_fault(base([], [typedef(C)]), init(Is), _), _, fail) -> S = none ; S = user(agg(C), std(c(1, id), val, b([], class(C)))) )
        ; cpp_ics_list_ctor(C, Vs, A, S) ) ).
cpp_ics_list(a(N, E), _, Vs, _, M, S) :- !, length(Vs, K), ( N == none -> true ; K =< N ), cpp_ics_each(Vs, E, none, M, Ss), cpp_ics_worst(Ss, S).
cpp_ics_list(T0, PT, Vs, _, M, S) :- cpp_ics_bare(T0, T), ( Vs == [] -> S = std(c(1, id), val, T) ; Vs = [V], V \= v(list, _, _, _, _) -> cpp_ics_of(T, PT, V, M, S) ; S = none ).
%% ... a list whose faults are narrowing conversions alone initializes the aggregate for the choice ([over.ics.list]/8, [dcl.init.list]/7): the function that is chosen is refused by them
cpp_ics_narrows(Fs) :- \+ ( member(F, Fs), \+ ( F = p(_, T, V), \+ catch(cpp_int_ptr_words(value, T, V, _), _, fail), \+ cpp_ics_unfit(T, V), catch(cpp_narrow_words(T, V, _), _, fail) ) ).
cpp_ics_unfit(T, V) :- nonvar(V), V \= init(_), cpp_ics_arg(V, X), cpp_ics_type(T, N), cpp_ics_of(N, T, X, user, S), !, S == none.
%% ... an item at its own member that the member's type is not made of: `{nullptr}' makes no aggregate of an int (an item whose braces are elided is not asked)
cpp_ics_agg_unfit(T, Is0) :- is_list(Is0), cpp_bad_kind(T, parts(_, Ts)), cpp_ics_grouped(T, Is0, Is), cpp_ics_agg_walk(Ts, Is).
%% ... an anonymous struct's own braces hold its members' items, `use({{2, 3}, "u"})' (1.6.300)
cpp_ics_grouped(T, Is0, Is) :- member(item(_, V9), Is0), nonvar(V9), V9 = init(_), \+ ( member(item(D0, _), Is0), D0 \== [], D0 \== none ), !, findall(V, member(item(_, V), Is0), Vs0), cpp_list_grouped(T, Vs0, Vs1), ( Vs1 == Vs0 -> Is = Is0 ; findall(item([], V1), member(V1, Vs1), Is) ).
cpp_ics_grouped(_, Is, Is).
cpp_ics_agg_walk([T|Ts], [item(D, V)|Is]) :- ( D == [] ; D == none ), !, cpp_bad_kind(T, K), ( V = init(Js) -> ( K = parts(_, _), cpp_ics_agg_unfit(T, Js) -> true ; cpp_ics_agg_walk(Ts, Is) ) ; K = parts(_, [_|_]) -> fail ; cpp_ics_unfit(T, V) -> true ; cpp_ics_agg_walk(Ts, Is) ).
cpp_ics_list_one(T, [V], V) :- V = v(U, _, _, _, _), U \== list, cpp_ics_related(T, U), !.
cpp_ics_rebound(std(C, _, _), B, T, std(C, B, T)) :- !.
cpp_ics_rebound(user(F, std(C, _, _)), B, T, user(F, std(C, B, T))) :- !.
cpp_ics_rebound(S, _, _, S).
cpp_ics_each([], _, _, _, []).
cpp_ics_each([V|Vs], N, E, M, [S|Ss]) :- ( E == none -> cpp_ics_scalar_type(N, PT) ; PT = E ), cpp_ics_of(N, PT, V, M, S), !, cpp_ics_each(Vs, N, E, M, Ss).
cpp_ics_scalar_type(b(_, arith(S)), base([], S)).
cpp_ics_scalar_type(b(_, class(C)), base([], [typedef(C)])).
cpp_ics_scalar_type(a(_, _), none).   % (an array of arrays, `{{1, 2}, {3, 4}}' for a `const int (&)[2][2]', 1.6.300)
cpp_ics_worst([], std(c(1, id), val, none)).
cpp_ics_worst(Ss, S) :- Ss = [_|_], ( memberchk(none, Ss) -> S = none ; member(S, Ss), \+ ( member(T, Ss), cpp_ics_cmp(S, T, better) ) ), !.
%% ... a class's by its constructors: one of an initializer list first, the whole list its argument, then each by the list's items ([over.match.list]/1), no explicit one among them, as clang has it
cpp_ics_list_ctor(C, Vs, A, S) :- length(Vs, N), Is = std(c(1, id), val, b([], class(C))),
    (   N =:= 0, \+ catch(cpp_default_fault(C, _), _, fail) -> ( cpp_ics_list_explicit(C, [], init([]), _) -> S = none ; S = user(ct(C, default, il), Is) )
    ;   cpp_ics_ctor_set(C, [A], copy, Ks0), findall(K0, ( member(K0, Ks0), K0 = k(_, [P|_], _, _), ( P = param(PT, _) ; P = param(PT, _, _) ), catch(cpp_in_class(C, cpp_type_or_self(PT, PT1)), _, fail), cpp_ics_type(PT1, N1), cpp_ics_il_param(N1) ), KL), KL \== [], cpp_as_callee(C, cpp_ics_best_of(KL, [v(list, prvalue, list(Vs), none, A)], V0)), V0 \== none -> cpp_ics_list_made(V0, C, Is, S)
    ;   findall(E, member(v(_, _, _, _, E), Vs), Es), cpp_ics_ctor_set(C, Es, copy, Ks1), ( Vs = [v(list, _, _, _, _)] -> findall(K1, ( member(K1, Ks1), \+ ( K1 = k(p(P1), _, _, _), cpp_copy_or_move(C, P1) ) ), Ks) ; Ks = Ks1 ), ( Ks == [] -> S = none   % (a list's one list makes no copy of the class, [over.best.ics]/4.5)
         ; cpp_as_callee(C, cpp_ics_best_of(Ks, Vs, V)), cpp_ics_list_made(V, C, Is, S) ) ).
%% ... and the explicit constructor that the list chooses where all are candidates, whose choice is ill-formed for an argument ([over.match.list]/1), its line
cpp_ics_list_explicit(C, Vs, A, L) :- cpp_ics_ctor_set(C, [A], direct, Ks0), findall(K0, ( member(K0, Ks0), K0 = k(_, [P|_], _, _), ( P = param(PT, _) ; P = param(PT, _, _) ), catch(cpp_in_class(C, cpp_type_or_self(PT, PT1)), _, fail), cpp_ics_type(PT1, N1), cpp_ics_il_param(N1) ), KL),
    (   KL \== [], cpp_as_callee(C, cpp_ics_best_of(KL, [v(list, prvalue, list(Vs), none, A)], V0)), V0 \== none -> V = V0
    ;   findall(E, member(v(_, _, _, _, E), Vs), Es), cpp_ics_ctor_set(C, Es, direct, Ks), cpp_as_callee(C, cpp_ics_best_of(Ks, Vs, V)) ),
    (   V = best(p(Ps)) -> cpp_class(C, cls(_, _, Ms, _, _, _)), member(ctor(L, Qs, P0, _, _), Ms), P0 == Ps, !, cpp_is_explicit(C, Qs)
    ;   V = best(t(h(_, _, ctor(L, Qs, _, _, _), B, _))), ( memberchk(explicit, Qs) -> true ; cpp_explicit_under(C, Qs, B) ) ).
%% ... said of a call's arguments, with the constructor's note and the parameter's
cpp_ics_listed(_, Id, As) :- cpp_ics_array_lists(Id, As), fail.
cpp_ics_listed(Who, Id, As) :- \+ \+ catch('$cpp_mem_del'(_, '$ctor', _, _, _), _, fail), cpp_ics_gone_conv(Who, Id, As), fail.
cpp_ics_listed(Who, Id, As) :-
    (   member(A0, As), nonvar(A0), A0 = init(_), ( Id = p(Ps) ; Id = m(_, Ps) ; Id = t(H), H = h(_, _, Fn, B, _), cpp_ics_ps(Fn, B, Ps) ), nth1(I, As, A), nonvar(A), A = init(_), nth1(I, Ps, P), cpp_ics_arg(A, v(list, _, list(Vs), _, _)), Vs \== [],
        ( P = param(PT, PN) ; P = param(PT, PN, _) ), cpp_ics_type(PT, N0), ( ( N0 = lr(N) ; N0 = rr(N) ) -> true ; N = N0 ), N = b(_, class(C)), \+ cpp_lib_class(C), \+ catch(cpp_aggregate_class(C), _, fail), catch(cpp_class(C, _), _, fail), \+ ( Vs = [v(U, _, _, _, _)], U = b(_, class(D)), ( D == C -> true ; cpp_derives(D, C) ) ), cpp_ics_list_explicit(C, Vs, A, L)
    ->  ( cpp_ics_note(Who, Id, _, n(Pl, _)) -> cpp_param_note(PN, NW), Ns = [n(Pl, NW)] ; Ns = [] ), cpp_refuse_prog(with_notes(explicit_copy_list, [n(in(C, L), ['explicit constructor declared here'])|Ns]))
    ;   true ).
%% ... NOR AN ARGUMENT WHOSE CONVERSION CHOOSES A DELETED CONSTRUCTOR ([dcl.fct.def.delete]/2; 1.6.214, with the parameter's note here since 1.6.300): by value `conversion function from 'double' to 'N' invokes a deleted
%% function' and the parameter, for a reference `attempt to use a deleted function'
cpp_ics_gone_conv(Who, Id0, As) :- ( Id0 = at(_, Id) -> true ; Id = Id0 ), once(cpp_ics_id_params(Id, Ps)), nth1(I, As, A), nonvar(A), A \= init(_), nth1(I, Ps, P), cpp_param_type_of(P, T0), cpp_ics_arg(A, V), cpp_ics_type(T0, N), cpp_ics_of(N, T0, V, user, S), S = user(ct(C, d(Ds), _), _), !,
    cpp_arg_words(A, AS), '$cpp_del_line'(C, '$ctor', Ds1, L), Ds1 =@= Ds, cpp_class_bare(C, CB), N1 = n(in(C, L), ['\'', CB, '\' has been explicitly marked deleted here']),
    ( ( T0 = ref(_, _) ; T0 = rref(_, _) ) -> cpp_refuse_prog(with_notes(deleted_use, [N1])) ; true ), dr_class_spelled(C, CS), arg(2, P, PN), cpp_param_note(PN, NW), ( Who = member(Cl, _, _), cpp_closure_place(Cl, _, LC, _) -> Ns = [N1, n(LC, NW)] ; cpp_ics_note(Who, Id0, _, n(Pl, _)) -> Ns = [N1, n(Pl, NW)] ; Ns = [N1] ),
    cpp_refuse_prog(with_notes(fault(['conversion function from \'', AS, '\' to \'', CS, '\' invokes a deleted function']), Ns)).
%% ... nor a list for an array's reference whose element narrows, which ranks no candidate and makes the call ill-formed ([over.ics.list]/6, [dcl.init.list]/7; 1.6.296): `test<int>({1.5})' of `test(D (&&)[1])'
cpp_ics_array_lists(Id, As) :- ( member(A0, As), nonvar(A0), A0 = init(_), ( Id = p(Ps) ; Id = m(_, Ps) ; Id = t(H), H = h(_, _, Fn, B, _), cpp_ics_ps(Fn, B, Ps) ) -> forall(( nth1(I, As, A), nonvar(A), A = init([_|_]), nth1(I, Ps, P), cpp_param_type_of(P, PT0), catch(cpp_type_or_self(PT0, PT1), _, fail), ccl_unref(PT1, PT), catch(ccl_resolve_type(PT, arr(_, _)), _, fail) ), cpp_narrow_list(PT, A)) ; true ).
cpp_ics_list_made(best(K), C, Is, user(ct(C, K, il), Is)) :- !.
cpp_ics_list_made(none, _, _, none) :- !.
cpp_ics_list_made(_, _, _, amb).
cpp_ics_il_param(N0) :- ( N0 = lr(N) ; N0 = rr(N) ; N = N0 ), N = b(_, class(C)), catch('$cpp_inst'(C, inst(initializer_list, _)), _, fail), !.
%% ... a parameter's own object
cpp_ics_value(b(_, class(C)), _, v(U, Cat, X, AT, A), M, B, S) :- !,
    (   cpp_ics_bare(U, b(_, class(D))), ( D == C -> K = c(1, id) ; cpp_derives(D, C) -> K = c(3, base(D, C)) ) -> S = std(K, B, b([], class(C)))
    ;   M \== user -> S = none
    ;   Ts = b([], class(C)), cpp_ics_made(C, v(U, Cat, X, AT, A), Ws1), ( cpp_ics_class_of(U, D1), \+ cpp_ics_closure(D1) -> cpp_ics_convs(D1, v(U, Cat, X, AT, A), Cs) ; Cs = [] ),
        findall(user(F, std(K1, B, Ts)), ( member(cf(F, R0), Cs), ( ( R0 = lr(R1) ; R0 = rr(R1) ) -> true ; R1 = R0 ), cpp_ics_bare(R1, b(_, class(E))), ( E == C -> K1 = c(1, id) ; cpp_derives(E, C), K1 = c(3, base(E, C)) ) ), Us),
        (   Ws1 == [] -> cpp_ics_one_of(Us, S)
        ;   findall(w(F2, [O2], plain), ( member(user(F2, _), Us), F2 = cv(_, _, _, O2) ), Ws2), append(Ws1, Ws2, Ws), cpp_ics_best_row(Ws, V),
            ( V = best(Id) -> ( member(user(Id1, S1), Us), Id1 == Id -> S = user(Id, S1) ; S = user(ct(C, Id, none), std(c(1, id), B, Ts)) ) ; V = tie(Wt), \+ ( member(w(I3, _, _), Wt), I3 \= cv(_, _, _, _) ) -> cpp_ics_one_of(Us, S) ; S = amb ) ) ).
cpp_ics_value(T, PT, v(b(CV, class(D)), Cat, X, AT, A), M, B, S) :- !,
    (   M \== user -> S = none
    ;   cpp_ics_closure(D), T \= p(_, f(_, _, _, _)), ( cpp_generic_closure(D) -> true ; \+ ( T = b(_, arith(Sb)), cpp_ics_bool(Sb) ) ) -> S = none   % a closure converts to a pointer to a function alone, which is a truth value
    ;   cpp_ics_convs(D, v(b(CV, class(D)), Cat, X, AT, A), Cs), findall(user(F, std(K, B, T)), ( member(cf(F, R0), Cs), cpp_ics_result(R0, R1), catch(cpp_ics_ret_type(F, RT), _, fail), cpp_ics_ptype_std(PT, PT1), cpp_ics_std(R1, T, none, RT, PT1, K) ), Us), cpp_ics_one_of(Us, S) ).
cpp_ics_value(p([], b([], arith(K))), _, v(a(_, b([const], arith(K))), _, str, _, A), _, _, S) :- ( A = str(_) ; A = wstr(_) ), !, S = strw.   % a literal's characters as no constants', clang's extension, worse than an ellipsis
cpp_ics_value(T, PT, v(U, _, X, AT, _), _, B, S) :- ( U = b(_, scoped(_)), T \== U -> cpp_ics_bare(U, U0), ( U0 == T -> S = std(c(1, id), B, T) ; S = none ) ; cpp_ics_decay(U, U1), cpp_ics_bare(U1, U2), ( cpp_ics_ptype_std(PT, PT1), cpp_ics_std(U2, T, X, AT, PT1, C) -> S = std(C, B, T) ; S = none ) ).
cpp_ics_ptype_std(PT, PT1) :- cpp_type_or_self(PT, PT0), ccl_unref(PT0, PT1).
cpp_ics_result(R0, R) :- ( ( R0 = lr(R1) ; R0 = rr(R1) ) -> true ; R1 = R0 ), cpp_ics_decay(R1, R2), cpp_ics_bare(R2, R).
%% the one of several user conversions: the best by its function's own object and then by the conversion of its result, else ambiguous ([over.best.ics]/10)
cpp_ics_one_of([], none) :- !.
cpp_ics_one_of([S], S) :- !.
cpp_ics_one_of(Ss, S) :- member(S0, Ss), \+ ( member(S1, Ss), S1 \== S0, \+ cpp_ics_user_better(S0, S1) ), !, S = S0.
cpp_ics_one_of(_, amb).
cpp_ics_user_better(user(F, S), user(G, T)) :- cpp_ics_fn_cmp(F, G, R0), ( R0 == better -> true ; R0 == same, cpp_ics_cmp_std(S, T, better) ).
%% ... a const member function is worse over an object that is not const; a constructor is ranked by its parameter's own sequence
cpp_ics_fn_cmp(cv(_, _, Q1, _), cv(_, _, Q2, _), R) :- !, ( Q1 == Q2 -> R = same ; cpp_ics_sub(Q1, Q2) -> R = better ; cpp_ics_sub(Q2, Q1) -> R = worse ; R = same ).
cpp_ics_fn_cmp(ct(_, _, S), ct(_, _, T), R) :- !, cpp_ics_cmp(S, T, R).
cpp_ics_fn_cmp(ct(_, _, S), cv(_, _, _, O), R) :- !, cpp_ics_cmp(S, O, R).
cpp_ics_fn_cmp(cv(_, _, _, O), ct(_, _, S), R) :- !, cpp_ics_cmp(O, S, R).
%% THE CONVERSION FUNCTIONS of a class that an argument V of it may call, no explicit one, a base's that the class does not write again: cf(cv(C, CT, Q, ObjectSequence), ResultType); a class with a conversion
%% template, and a library's, is not told
cpp_ics_convs(D, V, Cs) :- \+ cpp_lib_class(D), \+ ( cpp_ics_closure(D), cpp_generic_closure(D) ), \+ ( cpp_ics_scope(D, E), catch('$cpp_mt'(E, operator(conv(_)), _, _), _, fail) ), V = v(U, Cat, _, _, _), cpp_ics_top(U, CV, _),
    findall(k(E, CT, Qs), ( cpp_ics_scope(D, E), cpp_class(E, cls(_, _, Ms, _, _, _)), member(method(_, Qs, _, operator(conv(CT0)), [], _, _), Ms), \+ memberchk(deleted, Qs), cpp_method_viable(E, Qs, []), cpp_conv_ct(E, CT0, CT), ( \+ cpp_is_explicit(E, Qs) -> true ; nb_current('$cpp_ics_expl', yes), cpp_ics_type(CT, CTn), cpp_ics_result(CTn, b(_, arith(Sx))), cpp_ics_bool(Sx) ) ), Ks),
    findall(x, ( member(k(_, CT1, _), Ks), \+ cpp_ics_type(CT1, _) ), []),
    findall(cf(cv(E, CT, Q, std(OC, r(lr, lvalue), b(Q, class(E)))), R), ( member(k(E, CT, Qs), Ks), cpp_ics_cv(Qs, Q), cpp_ics_sub(CV, Q), \+ ( memberchk(refq(rvalue), Qs), Cat == lvalue ), \+ ( memberchk(refq(lvalue), Qs), Cat \== lvalue, Q \== [const] ), cpp_ics_type(CT, R), ( E == D -> OC = c(1, id) ; OC = c(3, base(D, E)),
        \+ ( member(k(E1, CT1, _), Ks), E1 \== E, cpp_derives(E1, E), cpp_ics_type(CT1, R1), R1 == R ) ) ), Cs).
cpp_ics_scope(D, D).
cpp_ics_scope(D, E) :- catch(cpp_direct_bases(D, Bs), _, fail), member(B, Bs), atom(B), cpp_ics_scope(B, E).
cpp_ics_closure(C) :- atom(C), sub_atom(C, _, _, _, 'lambda.'), !.
cpp_ics_ret_type(cv(E, CT, _, _), T) :- atom(E), cpp_type_or_self(CT, T0), ccl_unref(T0, T).
%% THE CONVERTING CONSTRUCTORS of a class that take V by a standard conversion ([over.best.ics]/4, [over.match.copy]), as rows of the one set, its templates and the deleted ones among them
cpp_ics_made(C, V, Ws) :- \+ cpp_lib_class(C), \+ cpp_ics_closure(C), V = v(_, _, _, _, A), cpp_ics_ctor_set(C, [A], copy, Ks1), findall(k(d(Ps), Ps, no, plain), ( catch('$cpp_mem_del'(C, '$ctor', Qd, Ps, _), _, fail), \+ ( is_list(Qd), memberchk(explicit, Qd) ), cpp_arity_fits(Ps, 1), \+ cpp_copy_or_move(C, Ps) ), Ks2), append(Ks1, Ks2, Ks),
    ( Ks == [] -> Ws = [] ; cpp_as_callee(C, cpp_ics_rows(Ks, [V], std, Ws0)), findall(W, ( member(W, Ws0), W = w(_, Ss, _), \+ memberchk(none, Ss) ), Ws) ).
%% the constructors of a class as the candidates of some arguments, How `direct' or `copy', which takes no explicit one
cpp_ics_ctor_set(C, As, How, Ks) :- ( catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail) -> true ; Ms = [] ), length(As, N),
    findall(k(p(Ps), Ps, Va, plain), ( member(ctor(_, Qs, Ps, _, _), Ms), cpp_ctor_takes(Qs, Ps, N), \+ memberchk(deleted, Qs), \+ ( How == copy, cpp_is_explicit(C, Qs) ), cpp_method_viable(C, Qs, Ps), ( cpp_ctor_va_q(Qs) -> Va = yes ; Va = no ) ), Ks0), cpp_ics_own_first(C, N, Ms, Ks0, Ks1),
    findall(TPs-Mem, ( catch('$cpp_mt'(C, ctor, TPs, Mem), _, fail), Mem = ctor(_, Q1, _, _, _), \+ ( How == copy, memberchk(explicit, Q1) ) ), Ts),
    ( Ts == [] -> Hs = [] ; cpp_ctor_holding(Ts, C, As, Hs0), ( How == copy -> findall(H0, ( member(H0, Hs0), H0 = h(_, _, ctor(_, Q9, _, _, _), B9, _), \+ cpp_explicit_under(C, Q9, B9) ), Hs) ; Hs = Hs0 ) ),
    findall(k(t(H), Ps3, Va3, H), ( member(H, Hs), H = h(_, _, Fn, B, _), cpp_ics_ps(Fn, B, Ps3), ( Fn = ctor(_, Q3, _, _, _), cpp_ctor_va_q(Q3) -> Va3 = yes ; Va3 = no ) ), Ks2), length(Hs, NH), length(Ks2, NH), append(Ks1, Ks2, Ks).
%% ... an inherited one behind the class's own of the same parameters ([over.match.best]/2.7, cpp_own_first/4)
cpp_ics_own_first(C, N, Ms, Ks0, Ks) :- member(ctor(_, Q, _, _, _), Ms), is_list(Q), memberchk(inherited, Q), !, findall(P0, member(k(_, P0, _, _), Ks0), Ps0), cpp_own_first(C, N, Ps0, Ps), findall(K, ( member(K, Ks0), K = k(_, P1, _, _), member(P2, Ps), P2 == P1 ), Ks).
cpp_ics_own_first(_, _, _, Ks, Ks).
%% WHETHER A CONSTRUCTOR of a class of the program makes it of a value implicitly ([over.match.copy], [class.conv.ctor]): yes, conv where a conversion function of the value does, amb or no; it fails where a type is not told, or where the value is of the class itself
cpp_ics_ctor_makes(C, A, R) :- nb_getval('$cpp_in_lib', no), atom(C), \+ cpp_lib_class(C), \+ cpp_ics_closure(C), nonvar(A), A \= init(_), cpp_ics_arg(A, V), V = v(U, _, _, _, _), \+ ( cpp_ics_class_of(U, D), ( D == C ; cpp_derives(D, C) ) ),
    cpp_ics_value(b([], class(C)), base([], [typedef(C)]), V, user, val, S), !, ( S = user(ct(_, _, _), _) -> R = yes ; S = user(_, _) -> R = conv ; S == amb -> R = amb ; R = no ).
%% WHICH OF TWO SEQUENCES IS THE BETTER ([over.ics.rank])
cpp_ics_cmp(S, T, same) :- S == T, !.
cpp_ics_cmp(any, _, same) :- !.
cpp_ics_cmp(_, any, same) :- !.
cpp_ics_cmp(il(S), T, R) :- !, ( T = il(T1) -> cpp_ics_cmp(S, T1, R) ; T = std(_, _, _) -> R = better ; T = user(_, _) -> R = better ; R = better ).
cpp_ics_cmp(_, il(_), worse) :- !.
cpp_ics_cmp(S, T, R) :- cpp_ics_class(S, K), cpp_ics_class(T, L), ( K < L -> R = better ; K > L -> R = worse ; K =:= 1 -> cpp_ics_cmp_std(S, T, R) ; K =:= 2, S = user(F, S1), T = user(G, T1), cpp_ics_same_fn(F, G) -> cpp_ics_cmp_std(S1, T1, R) ; R = same ).
cpp_ics_class(std(_, _, _), 1).
cpp_ics_class(user(_, _), 2).
cpp_ics_class(amb, 2).
cpp_ics_class(ell, 3).
cpp_ics_class(strw, 4).
cpp_ics_class(ellist, 3).
cpp_ics_same_fn(cv(C, T, Q, _), cv(D, U, P, _)) :- C == D, T == U, Q == P.
cpp_ics_same_fn(ct(C, K, _), ct(D, L, _)) :- C == D, K =@= L.
cpp_ics_same_fn(agg(_), agg(_)).   % two aggregates made of one list ([over.ics.rank]/3.3), of two classes too, as clang 23 compares them: `f(const P &)' and `f(P &&)' of `f({1, 2})' were a tie
cpp_ics_cmp_std(std(c(R1, K1), B1, T1), std(c(R2, K2), B2, T2), R) :-
    (   T1 \== none, T2 \== none, cpp_ics_bare(T1, a(N1, E1)), cpp_ics_bare(T2, a(N2, E2)), E1 == E2, N1 \== N2 -> ( N1 == none -> R = worse ; N2 == none -> R = better ; N1 < N2 -> R = better ; R = worse )   % a list's, the shorter array ([over.ics.rank]/3.1.2)
    ;   K1 == id, K2 \== id -> R = better ; K2 == id, K1 \== id -> R = worse   % a subsequence
    ;   R1 < R2 -> R = better ; R1 > R2 -> R = worse
    ;   cpp_ics_kind_cmp(K1, K2, T1, T2, R0), R0 \== same -> R = R0
    ;   B1 = r(rr, rvalue), B2 = r(lr, _) -> R = better ; B2 = r(rr, rvalue), B1 = r(lr, _) -> R = worse
    ;   B1 = r(lr, fn), B2 = r(rr, fn) -> R = better ; B2 = r(lr, fn), B1 = r(rr, fn) -> R = worse
    ;   K1 == K2, cpp_ics_less_cv(B1, B2, T1, T2, R0), R0 \== same, ( K1 \== null -> true ; cpp_ics_bare(T1, U), cpp_ics_bare(T2, U) ) -> R = R0   % (a null pointer's conversion is one, whatever its target's qualifiers, [conv.ptr]/1)
    ;   R = same ).
%% ... of one rank: no pointer to bool, an enumeration's own type, the nearer base ([over.ics.rank]/4)
cpp_ics_kind_cmp(K, L, _, _, R) :- ( K == ptrbool, L \== ptrbool -> R = worse ; L == ptrbool, K \== ptrbool -> R = better ; K == under, L == prom -> R = better ; L == under, K == prom -> R = worse ), !.
cpp_ics_kind_cmp(K, L, _, _, R) :- ( K = base(_, B), L = base(_, C) ; K = ptrbase(_, B), L = ptrbase(_, C) ), !, ( B == C -> R = same ; cpp_derives(B, C) -> R = better ; cpp_derives(C, B) -> R = worse ; R = same ).
cpp_ics_kind_cmp(mbase(_, D), mbase(_, E), _, _, R) :- !, ( D == E -> R = same ; cpp_derives(E, D) -> R = better ; cpp_derives(D, E) -> R = worse ; R = same ).
cpp_ics_kind_cmp(ptrbase(_, _), ptrvoid, _, _, better) :- !.
cpp_ics_kind_cmp(ptrvoid, ptrbase(_, _), _, _, worse) :- !.
cpp_ics_kind_cmp(_, _, _, _, same).
%% ... the less qualified: two similar pointers ([over.ics.rank]/3.2.5), and two references to one type (/3.2.6)
cpp_ics_less_cv(r(_, _), r(_, _), T, U, R) :- cpp_ics_top(T, CT, T1), cpp_ics_top(U, CU, U1), T1 == U1, !, ( CT == CU -> R = same ; cpp_ics_sub(CT, CU) -> R = better ; cpp_ics_sub(CU, CT) -> R = worse ; R = same ).
cpp_ics_less_cv(_, _, T0, U0, R) :- cpp_ics_bare(T0, T), cpp_ics_bare(U0, U), ( T \== U, cpp_ics_similar(T, U) -> ( cpp_ics_qual(T, U) -> ( cpp_ics_qual(U, T) -> R = same ; R = better ) ; cpp_ics_qual(U, T) -> R = worse ; R = same ) ; R = same ).
%% A FREE FUNCTION'S CALL by the set of its name, the program's plain functions and templates: the call made, or refused where none or several are the best. It fails where a type is not told
cpp_ics_free(F, As, V) :- nb_getval('$cpp_in_lib', no), atom(F), As = [_|_], \+ cpp_local(F), cpp_ics_named(F), \+ cpp_ctext_name(F), \+ cpp_ctext_fn_now, \+ sub_atom(F, 0, _, _, '_Z'), cpp_ics_args(As, _), cpp_ics_fn_rows(F, As, Ks), ( Ks == [] -> \+ ( catch('$cpp_fn'(F, _, C9, _, _), _, fail), cpp_raw_params(C9) ), V0 = none ; V0 = some ), !, ( V0 == none -> V = none ; cpp_ics_best(Ks, As, V) ), cpp_trace(ics(F, V)).   % (none whose count fits and no template that holds: no function, 1.6.295)
%% ... the candidates of one name, each with its parameters: the plain functions that the call saw and the templates that hold; it fails for a library's name
cpp_ics_fn_rows(F, As, Ks) :- length(As, N),
    ( once(catch('$cpp_fn'(F, _, _, _, _), _, fail)) -> cpp_fn_ready(F), cpp_fn_of_program(F),
        findall(C, ( '$cpp_fn'(F, _, C, _, O), \+ cpp_fn_hidden(F, O, As), \+ cpp_blk_hidden(F, C), cpp_fn_arity_fits(C, O, N), \+ cpp_raw_params(C), \+ cpp_ics_friend_hid(F, C, As) ), Cs0), cpp_seen_cands(F, As, Cs0, Cs1), cpp_enif_cands(Cs1, As, Cs)
    ; Cs = [] ),
    ( \+ \+ ( catch(cpp_template(F, _, I), _, fail), cpp_fn_item(I, _) ) -> \+ cpp_lib_origin(F, yes), cpp_held_quietly(F, [], As, Hs0), cpp_ics_tmpl_once(Hs0, Hs1), findall(H, ( member(H, Hs1), \+ cpp_ics_friend_tmpl_hid(F, H, As), cpp_ics_enif_open(H, As) ), Hs) ; Hs = [] ), cpp_ics_free_ks(F, Cs, Hs, Ks).
%% ... a candidate whose conditions of clang's enable_if fail is none (1.6.196's rule, which the sequences knew not for a template and for a member, 1.6.300)
cpp_ics_enif_open(h(_, _, Fn, B, _), As) :- arg(5, Fn, Ps), ( is_list(Ps), ccl_enif_of(Ps, _) -> cpp_enif_bound(Ps, B, Ps1), ccl_enif_of(Ps1, Es), ccl_enif_holds(Es, Ps1, As) ; true ).
cpp_ics_enif_member(C, Ps, As) :- ( ccl_enif_of(Ps, Es) -> cpp_enif_args(As, As1), cpp_as_callee(C, ccl_enif_holds(Es, Ps, As1)) ; true ).
%% ... and of two that are alike in all else, the one with the more conditions (clang's compareEnableIfAttrs)
cpp_ics_enif_more(I, J) :- cpp_ics_enif_ps(I, Ps), ccl_enif_of(Ps, Cs), cpp_ics_enif_ps(J, Qs), ( ccl_enif_of(Qs, Ds) -> findall(E, member(c(E, _, _), Cs), Es), findall(D, member(c(D, _, _), Ds), Fs), append(Fs, [_|_], Es) ; true ), !.
cpp_ics_enif_ps(p(Ps), Ps).
cpp_ics_enif_ps(m(_, Ps), Ps).
cpp_ics_enif_ps(t(h(_, _, Fn, _, _)), Ps) :- arg(5, Fn, Ps), is_list(Ps).
%% ... A FUNCTION THAT A CLASS ALONE DECLARES, ITS FRIEND, IS SEEN BY THE ARGUMENTS OF ITS CLASS, AND BY NO PATH ([namespace.memdef]/3, [basic.lookup.argdep]/4.2; 1.6.299): `f(1)' over `struct S { S(int); friend int f(const S &); };'
%% called the friend, and so did `::f(s)'
cpp_ics_friend_hid(F, Ps, As) :- once(catch('$cpp_friend_inst'(_, _), _, fail)), ( cpp_qualified_hides(F) -> As1 = [] ; As1 = As ), cpp_ics_friend_alone(F, Ps, As1).
cpp_ics_friend_alone(F, Ps, As) :- cpp_params_key(Ps, K), catch('$cpp_fn_at'(F, K, _, _, L), _, fail), cpp_friend_elsewhere(F, L, Ps, As), !.
cpp_ics_friend_tmpl_hid(F, H, As) :- once(catch('$cpp_friend_inst'(_, _), _, fail)), ( cpp_qualified_hides(F) -> As1 = [] ; As1 = As ), cpp_ics_friend_tmpl_alone(F, H, As1).
cpp_ics_friend_tmpl_alone(F, h(_, TPs, Fn, _, _), As) :- Fn = function(L, _, _, _, Ps, _, _), findall(C, ( '$cpp_friend_inst'(C, Fs), member(template(_, _, function(L, _, _, F, Qs, _, _)), Fs), length(Qs, N), length(Ps, N) ), Cs), Cs \== [], length(TPs, NT),
    \+ ( catch('$cpp_tmpl'(F, TPs2, function(L2, _, _, _, Ps2, _, _)), _, fail), L2 \== L, length(TPs2, NT), Ps2 == Ps ), \+ ( member(A, As), cpp_adl_arg_class(A, C1), memberchk(C1, Cs) ), !.
%% ... AND ONE THAT IS DECLARED AFTER THE CALL, OR AFTER THE USING-DECLARATION THAT BRINGS ITS NAMESPACE'S, IS NOT SEEN (1.6.299; [basic.lookup.unqual]/4, [namespace.udecl]/11): by the lines of its declarations, where the lookup's set has
%% those that it does not see (cpp_lk_hidden/4); and a path's set has no friend
cpp_ics_set_rows(F, K, As, Rs0, Rs) :- ( sub_atom(F, 0, _, _, '$uj') -> cpp_ics_set_roads(F, K, As, Rds), findall(R, ( member(R, Rs0), \+ cpp_ics_row_hidden(F, K, Rds, R) ), Rs) ; Rs = Rs0 ).
cpp_ics_set_roads(F, K, As, Rds) :- findall(Rd, ( catch('$cpp_using_join'(F, K), _, fail), Rd = own ; \+ sub_atom(F, 0, _, _, '$ujq'), cpp_bare_name(F, Fb), cpp_ics_arg_key(F, Fb, As, K), Rd = adl ), Rds0), sort(Rds0, Rds).
cpp_ics_row_hidden(F, K, Rds, k(Id, _, _, _)) :- ( Id = p(Ps) -> cpp_ics_set_hides(F, K, Rds, Ps) ; Id = t(H) -> ( sub_atom(F, 0, _, _, '$ujq'), cpp_ics_friend_tmpl_alone(K, H, []) -> true ; H = h(_, TPs, Fn, _, _),
    findall(A, ( catch('$cpp_tmpl'(K, TPs2, I2), _, fail), cpp_fn_item(I2, Fn2), Fn2 = function(L, _, _, _, _, _, _), cpp_fn_params_alike(h(0, TPs, Fn, [], 0), h(0, TPs2, Fn2, [], 0)), cpp_ics_tmpl_place(K, L, h(0, TPs, Fn, [], 0), A) ), Ls), cpp_lk_hidden(F, K, Rds, Ls) ) ), !.
%% ... the place of a function and of a template among those of its name on its line, as the lookup counted them (cpp_lk_at/5)
cpp_ics_tmpl_place(K, L, H, A) :- findall(h(0, TPs, Fn, [], 0), ( catch('$cpp_tmpl'(K, TPs, I), _, fail), cpp_fn_item(I, Fn), arg(1, Fn, L) ), Hs), ( nth0(J, Hs, H1), cpp_fn_params_alike(H, H1) -> true ; J = 0 ), cpp_lk_place(tmpl, L, J, A), !.
cpp_ics_fn_place(K, PK, L, A) :- findall(PK1, ( catch('$cpp_fn_at'(K, PK1, Ps, _, L), _, fail), \+ ( once(catch('$cpp_friend_inst'(_, _), _, fail)), cpp_ics_friend_alone(K, Ps, []) ) ), Ks0), ( Ks0 = [_] -> A = L ; cpp_ics_first_each(Ks0, [], Ks), ( nth0(J, Ks, PK2), PK2 == PK -> true ; J = 0 ), cpp_lk_place(plain, L, J, A) ), !.
cpp_ics_first_each([], _, []).
cpp_ics_first_each([X|Xs], Seen, Ys) :- ( memberchk(X, Seen) -> Ys = Ys1 ; Ys = [X|Ys1] ), cpp_ics_first_each(Xs, [X|Seen], Ys1).
cpp_ics_set_hides(F, K, _, Ps) :- once(catch('$cpp_friend_inst'(_, _), _, fail)), cpp_ics_friend_alone(K, Ps, []), !, sub_atom(F, 0, _, _, '$ujq').
cpp_ics_set_hides(F, K, Rds, Ps) :- cpp_params_key(Ps, PK), findall(A, ( catch('$cpp_fn_at'(K, PK, _, _, L), _, fail), cpp_ics_fn_place(K, PK, L, A) ), Ls), cpp_lk_hidden(F, K, Rds, Ls), !.
%% A CALL WHOSE ARGUMENTS BRING THE FUNCTIONS OF THEIR NAMESPACES IS ONE SET ([basic.lookup.argdep], [over.match.funcs.general]/2): the name's own, where the call's place sees them, those of each such namespace and those
%% of the block's using-declarations, each by its own key. It fails where the name's own functions are the whole set
cpp_ics_adl(F, As, V) :- cpp_ics_args(As, _), cpp_ics_adl_keys(F, As, Ks0), ( cpp_ics_named(F), \+ ( cpp_ics_unseen(F), \+ cpp_ics_by_adl(F, As) ) -> Ks1 = [F|Ks0] ; Ks1 = Ks0 ),
    findall(K-Rs, ( member(K, Ks1), cpp_ics_fn_rows(K, As, Rs0), cpp_ics_set_rows(F, K, As, Rs0, Rs) ), KRs), length(Ks1, L), length(KRs, L), findall(k(at(K, Id), Ps, Va, Kd), ( member(K-Rs, KRs), member(k(Id, Ps, Va, Kd), Rs) ), Ks),
    ( Ks == [] -> \+ ( member(K9, Ks1), catch('$cpp_fn'(K9, _, C9, _, _), _, fail), cpp_raw_params(C9) ), V = none(Ks1) ; cpp_ics_best(Ks, As, V0), ( V0 == none -> V = none(Ks1) ; V = V0 ) ), !, cpp_trace(ics_adl(F, Ks1, V)).
cpp_ics_arg_key(F, Fb, As, K0) :- member(A, As), cpp_adl_arg_class(A, C), cpp_own_class_path(C, CP), ( CP == [], cpp_bare_name(Fb, K0), \+ catch('$cpp_type_ns'(K0, _), _, fail) ; CP \== [], ( cpp_adl_key(CP, Fb, K0), \+ ( catch('$cpp_type_ns'(K0, P0), _, fail), P0 \== CP ) ; catch('$cpp_type_ns'(Fb, CP), _, fail), K0 = Fb ; catch('$cpp_lk_fr'(Fb, CP), _, fail), \+ cpp_adl_key(CP, Fb, _), K0 = Fb ) ; cpp_bare_name(Fb, Fn), catch('$cpp_lk_brings'(Fn, CP, K0), _, fail), \+ catch('$cpp_lk_unbrought'(F, CP, K0), _, fail) ).   % (not one of an unnamed namespace in it, [basic.lookup.argdep]/4.1)
cpp_ics_adl_keys(F, As, Ks) :- ( sub_atom(F, 0, _, _, '$uj') -> cpp_bare_name(F, Fb) ; Fb = F ), ( sub_atom(F, 0, _, _, '$ujq') -> Bs = [] ; Bs = As ),   % (a path's functions are its own, 1.6.299)
    findall(K0, ( ( cpp_ics_arg_key(F, Fb, Bs, K0) ; catch('$cpp_using_join'(F, K0), _, fail) ), K0 \== F, cpp_ics_named(K0) ), Ks0), sort(Ks0, Ks), Ks \== [].
cpp_ics_named(K) :- once(( catch('$cpp_fn'(K, _, _, _, _), _, fail) ; catch(cpp_template(K, _, I), _, fail), cpp_fn_item(I, _) )).
cpp_ics_by_adl(F, As) :- catch('$cpp_type_ns'(F, FP), _, fail), member(A, As), cpp_adl_arg_class(A, C), cpp_own_class_path(C, CP), CP == FP, !.
%% ... a name whose functions are another namespace's than those around the place, which no using names ([basic.lookup.unqual]/4): the flattened names give the first namespace of a name the bare one
cpp_ics_unseen(F) :- \+ sub_atom(F, _, _, _, '.'), \+ catch('$lk_nm'(F), _, fail), nb_getval('$cpp_making', []), \+ nb_current('$cpp_ci', [_|_]), catch('$cpp_type_ns'(F, FP), _, fail), ( nb_current('$cpp_ns_at', At), cpp_ns_named_path(At, Cur) -> true ; Cur = [] ), \+ append(FP, _, Cur),
    \+ ( nb_current('$ccl_nsh_used', Us), member(U, Us), ( U = ns(X), memberchk(X, FP) ; U = name(F) ) ), !.
cpp_ics_adl_go(best(at(K, Id)), _, As, E) :- !, cpp_ics_go(best(Id), K, As, E).
cpp_ics_adl_go(none(Ks), F, As, _) :- !, ( member(K, Ks), cpp_ics_tmpl_seen(F, K, As) -> Tm = yes ; Tm = no ),
    findall(cand(fn(K1, L), 'candidate function', Ps, V, fn), ( member(K1, Ks), cpp_fn_cand(K1, L, Ps, V), \+ cpp_friend_elsewhere(K1, L, Ps, As), \+ ( sub_atom(F, 0, _, _, '$uj'), cpp_ics_set_roads(F, K1, As, Rds), cpp_ics_set_hides(F, K1, Rds, Ps) ) ), Cs),
    ( Tm == no, Cs == [], sub_atom(F, 0, _, _, '$uj'), \+ catch('$cpp_using_join'(F, _), _, fail) -> cpp_bare_name(F, Fb), ( catch('$cpp_lk_sug'(F, Sg8), _, fail) -> true ; Sg8 = none ), cpp_lk_none(none, none, Fb, Sg8, As, _) ; true ),   % (nothing that the place or an argument sees, 1.6.299)
    ( Tm == yes -> Ns = [] ; catch(cpp_cand_notes(call, none, Cs, As, Ns), _, fail) -> true ; Ns = [] ),
    ( Ns == [] -> W = no_matching_call(F) ; cpp_noted(no_matching_call(F), Ns, W) ), cpp_refuse_prog(W).
cpp_ics_adl_go(V, F, As, E) :- cpp_ics_go(V, F, As, E).
%% ... a template of the key that the set sees
cpp_ics_tmpl_seen(F, K, As) :- catch('$cpp_tmpl'(K, TPs, Fn), _, fail), ( sub_atom(F, 0, _, _, '$uj') -> functor(Fn, function, _), cpp_ics_set_roads(F, K, As, Rds), \+ cpp_ics_row_hidden(F, K, Rds, k(t(h(0, TPs, Fn, [], 0)), [], no, none)) ; \+ cpp_ics_friend_tmpl_hid(K, h(0, TPs, Fn, [], 0), As) ), !.
%% ... the candidates of some plain functions and some templates that hold
cpp_ics_free_ks(F, Cs, Hs, Ks) :- cpp_ics_once_each(Cs, F, [], Cs9), findall(k(p(Ps), Ps, Va, plain), ( member(Ps, Cs9), ( '$cpp_fn'(F, _, Ps, _, O1), cpp_fn_variadic(O1) -> Va = yes ; Va = no ) ), Ks1),
    findall(k(t(H), Qs, Va, H), ( member(H, Hs), H = h(_, _, Fn, B, _), cpp_ics_ps(Fn, B, Qs), ( arg(6, Fn, true) -> Va = yes ; Va = no ) ), Ks2), length(Hs, NH), length(Ks2, NH), append(Ks1, Ks2, Ks).
%% ... a template once, its definition where it is declared before ([temp.over.link]): two heads alike but for their parameters' names, with one result and one constraint
cpp_ics_tmpl_once(Hs, Ds) :- findall(H, ( nth1(I, Hs, H), \+ ( nth1(J, Hs, H2), J =\= I, cpp_ics_tmpl_body(H, B1), cpp_ics_tmpl_body(H2, B2), ( B1 == no, B2 == yes -> true ; B1 == B2, J < I ), cpp_ics_tmpl_same(H, H2) ) ), Ds).
cpp_ics_tmpl_body(h(_, _, F, _, _), B) :- functor(F, _, N), arg(N, F, X), ( X == none -> B = no ; B = yes ).
cpp_ics_tmpl_same(h(_, TPs, F, _, _), h(_, TPs2, G, _, _)) :- F = function(_, _, R, _, _, V, _), G = function(_, _, R2, _, _, V2, _), V == V2, cpp_fn_params_alike(h(_, TPs, F, _, _), h(_, TPs2, G, _, _)), cpp_tparams_renamed(TPs2, TPs, B9), cpp_fn_pnames(G, Ms9), cpp_fn_pnames(F, Ns9), findall(M9-id(N9), ( nth1(I9, Ms9, M9), nth1(I9, Ns9, N9), M9 \== N9, atom(M9), atom(N9), M9 \== anon, N9 \== anon ), B8), append(B9, B8, B),
    findall(Q, member(requires(Q), TPs), Qs), findall(Q2, member(requires(Q2), TPs2), Qs2), ( B == [] -> R == R2, Qs == Qs2 ; cpp_subst(R2, B, R3), R3 == R, cpp_subst(Qs2, B, Qs3), Qs3 == Qs ).
cpp_fn_pnames(F, Ns) :- arg(5, F, Ps), findall(N, ( member(P, Ps), ( P = param(_, N) ; P = param(_, N, _) ) ), Ns).   % (`auto r(T t) -> decltype(t + 1)' declared again with another name, [temp.over.link]/5)
%% ... each function once, one that is declared again with more default arguments too
cpp_ics_once_each([C], _, [], [C]) :- !.
cpp_ics_once_each([], _, _, []).
cpp_ics_once_each([C|Cs], F, Ks, Ds) :- cpp_ics_row_key(C, K), ( memberchk(K, Ks) -> cpp_ics_once_each(Cs, F, Ks, Ds) ; cpp_ics_row_join(Cs, F, K, C, D), Ds = [D|Ds1], cpp_ics_once_each(Cs, F, [K|Ks], Ds1) ).
%% ... by its parameters' types, which two declarations may write by two names ([dcl.fct]/5; 1.6.300): `int f(size_t n); int f(unsigned long n) { ... }' were two candidates, and a call of f ambiguous since 1.6.295; the one that is defined stands for both, with each one's defaults
cpp_ics_row_key(C, k(Ns)) :- \+ ccl_enif_of(C, _), findall(N, ( member(P, C), cpp_ics_ptype(P, N0), cpp_ics_decay(N0, N1), cpp_ics_top(N1, _, N) ), Ns), length(C, L), length(Ns, L), !.
cpp_ics_row_key(C, K) :- cpp_params_key(C, K).
cpp_ics_row_join([], _, _, C, C).
cpp_ics_row_join([C2|Cs], F, K, C0, C) :- ( cpp_ics_row_key(C2, K2), K2 == K -> ( '$cpp_fn'(F, _, C2, yes, _) -> cpp_params_join(C2, C0, C1) ; cpp_params_join(C0, C2, C1) ) ; C1 = C0 ), cpp_ics_row_join(Cs, F, K, C1, C).
cpp_ics_go(best(p(Ps)), F, As, E) :- cpp_ics_listed(fn([F]), p(Ps), As), cpp_fn_defined(F, Ps, D), cpp_free_call(F, Ps, D, As, E).
cpp_ics_go(best(t(H)), F, As, E) :- cpp_ics_listed(fn([F]), t(H), As), nb_setval('$cpp_ics_held', F-H), cpp_tmpl_call(F, As, E).   % (of the template that the sequences chose, cpp_instantiate_function__/4)
cpp_ics_go(ellist, _, _, _) :- cpp_refuse_prog(fault(['cannot pass initializer list to variadic function'])).
cpp_ics_go(amb(Id), F, As, _) :- cpp_ics_amb_said(fn([F]), Id, As, ambiguous_call(F), W), cpp_refuse_prog(W).
cpp_ics_go(none, F, As, E) :- atom(F), \+ \+ catch('$cpp_tmpl'(F, _, _), _, fail), \+ cpp_ics_tmpl_seen(F, F, As), !, cpp_ics_adl_go(none([F]), F, As, E).   % (a template that is a class's hidden friend alone is no candidate, 1.6.299)
cpp_ics_go(none, F, As, _) :- cpp_refuse_nofn(F, As).
cpp_ics_go(tie(Ws), F, As, _) :- cpp_ics_tied(fn([F]), Ws, As).
%% ... A MEMBER FUNCTION'S, in its class's words; not where its candidates differ in the object that they take, nor where a using-declaration brings a base's
cpp_ics_member(C, M, As, V) :- nb_getval('$cpp_in_lib', no), atom(C), ( atom(M) -> true ; M = operator(Op), memberchk(Op, ['()', '[]']) ), \+ cpp_lib_class(C), is_list(As), ( As = [_|_] -> true ; cpp_obj_const_now(K9), K9 \== none ), cpp_ics_args(As, Vs), cpp_ics_member_rows(C, C, M, As, Vs, Ts, Rs), Rs \== [], !, cpp_ics_best_row(Rs, V),
    \+ ( V == none, Ts == [], \+ nb_current('$cpp_uneval', yes), cpp_class(C, cls(_, _, Ms, _, _, _)), findall(m(Qs5, Ps5), member(method(_, Qs5, _, M, Ps5, _, _), Ms), [Id5]), Id5 = m(Qs6, _), cpp_as_callee(C, cpp_ics_listed(member(C, M, Qs6), Id5, As)) ), cpp_trace(ics_member(C, M, V)).   % (one function of the name that does not take the call has words of its own)
%% ... the rows of a class's functions of one name for an object of the class OC, the class itself or one derived from it; [] where none takes the count
cpp_ics_member_rows(C, OC, M, As, Vs, Ts, Rs) :- length(As, N), cpp_class(C, cls(_, _, Ms, _, _, _)), \+ ( catch('$cpp_mused'(C, M1), _, fail), M1 == M ), \+ ( member(U, Ms), nonvar(U), U = using(_, Q9), \+ Q9 = name(_) ),
    \+ ( catch('$cpp_mem_del'(C, M2, _, _, _), _, fail), M2 == M ), \+ catch(cpp_deleted_mt(C, M, _, _), _, fail),
    findall(k(m(Qs, Ps), Ps, Va, plain), ( member(method(_, Qs, _, M0, Ps, Va0, _), Ms), M0 == M, ( Va0 == true -> Va = yes, cpp_required(Ps, Mn), N >= Mn ; Va = no, cpp_arity_fits(Ps, N) ), cpp_ics_enif_member(C, Ps, As) ), Ks1), \+ ( member(k(m(Q0, P0), _, _, _), Ks1), ( memberchk(requires(_), Q0) ; memberchk(deleted, Q0) ; \+ cpp_method_viable(C, Q0, P0) ) ),
    findall(X, ( catch('$cpp_mt'(C, M3, TPs, Mem), _, fail), M3 == M, X = TPs-Mem ), Ts), ( Ts == [] -> Hs = [] ; cpp_const_mcands(Ts, C, Ts1), cpp_member_holding(Ts1, C, [], As, Hs9), findall(H9, ( member(H9, Hs9), cpp_ics_enif_open(H9, As) ), Hs) ),
    findall(Q2, ( ( member(k(m(Q1, _), _, _, _), Ks1) ; member(_-method(_, Q1, _, _, _, _, _), Ts) ), cpp_ics_objq(Q1, Q2), Q2 \== static ), OQ0), sort(OQ0, OQ), ( ( OQ == [] ; OQ = [_] ) -> true ; cpp_obj_const_now(K0), K0 \== none ),
    findall(k(t(H), Qs3, Va3, H), ( member(H, Hs), H = h(_, _, Fn, B, _), cpp_ics_ps(Fn, B, Qs3), ( arg(6, Fn, true) -> Va3 = yes ; Va3 = no ) ), Ks2), length(Hs, NH), length(Ks2, NH), append(Ks1, Ks2, Ks),
    cpp_as_callee(C, cpp_ics_rows(Ks, Vs, user, Rs1)), findall(w(Id, [So|Ss], Kd), ( member(w(Id, Ss, Kd), Rs1), cpp_ics_object(C, Id, So0), cpp_ics_object_of(OC, C, So0, So) ), Rs), length(Rs1, NR), length(Rs, NR).
cpp_ics_object_of(OC, C, std(c(1, id), B, T), std(c(3, base(OC, C)), B, T)) :- OC \== C, !.   % (an object of a derived class, converted to its base)
cpp_ics_object_of(_, _, S, S).
%% ... the object's own sequence, the implicit object parameter a reference to the class with the function's qualifiers ([over.match.funcs.general]/4, /5): a function with no ref-qualifier binds an rvalue too, and a static
%% one's is no better and no worse than any; an explicit object parameter takes the object as any argument
cpp_ics_object(C, Id, S) :- ( Id = m(Qs, _), B = [] ; Id = t(h(_, _, method(_, Qs, _, _, _, _, _), B, _)) ), !,
    (   memberchk(static, Qs) -> S = any
    ;   memberchk(explicit_this(_, T0), Qs) -> cpp_obj_expr_now(O), cpp_ics_arg(O, V), ( B == [] -> T = T0 ; cpp_subst(T0, B, T) ), cpp_as_callee(C, cpp_ics(T, V, S))
    ;   cpp_ics_cv(Qs, Q), cpp_obj_const_now(K), cpp_obj_vol_now(Vk), cpp_obj_cat_now(Cat), ( memberchk(refq(R), Qs) -> true ; R = none ),
        (   ( K == const, \+ memberchk(const, Q) ; Vk == vol, \+ memberchk(volatile, Q) ; R == lvalue, Cat == rvalue, Q \== [const] ; R == rvalue, Cat == lvalue ) -> S = none
        ;   ( R == lvalue -> Rk = lr ; R == rvalue -> Rk = rr ; Rk = obj ), ( Cat == rvalue -> Bd = rvalue ; Bd = lvalue ), S = std(c(1, id), r(Rk, Bd), b(Q, class(C))) ) ).
%% ... A CONSTRUCTOR'S, but where the one argument is of the class itself, converts to it or is a braced list, and where a constructor is inherited
cpp_ics_ctor(C, As, V) :- nb_getval('$cpp_in_lib', no), atom(C), \+ cpp_lib_class(C), As = [_|_], cpp_class(C, cls(_, _, Ms, _, _, _)), once(( member(ctor(_, _, _, _, _), Ms) ; catch('$cpp_mt'(C, ctor, _, _), _, fail) )),
    cpp_ics_args(As, Vs), \+ ( Vs = [V1], V1 = v(U, _, _, _, _), cpp_ics_class_of(U, D), ( D == C -> true ; cpp_derives(D, C) -> true ; \+ cpp_ics_closure(D), ( \+ cpp_ics_convs(D, V1, _) -> true ; cpp_ics_convs(D, V1, Cs), member(cf(_, R0), Cs), ( ( R0 = lr(R) ; R0 = rr(R) ) -> true ; R = R0 ), cpp_ics_class_of(R, E), ( E == C -> true ; cpp_derives(E, C) ) ) ) ),
    length(As, N), ( nb_current('$cpp_copy_init', C) -> How = copy ; How = direct ),
    cpp_ics_ctor_set(C, As, How, Ks3), Ks3 = [_|_], !, cpp_ics_own(C, Ms, Vs, Ks3, Ks), ( How == copy, N =:= 1 -> Mo = std ; Mo = user ), cpp_as_callee(C, cpp_ics_best_of(Ks, Vs, Mo, V0)),
    ( cpp_ics_own_best(C, V0), Vs \= [v(list, _, _, _, _)] -> findall(Ko, ( member(Ko, Ks3), \+ ( Ko = k(p(Pc), _, _, _), cpp_copy_or_move(C, Pc) ) ), Ks4), cpp_as_callee(C, cpp_ics_best_of(Ks4, Vs, Mo, V)) ; V = V0 ), \+ ( V = tie(_), member(ctor(_, Q0, _, _, _), Ms), is_list(Q0), memberchk(requires(_), Q0) ), cpp_trace(ics_ctor(C, V)).
%% ... THE CLASS'S OWN COPY of an argument that is none of its objects, which a constructor with an ellipsis alone converts ([over.match.ctor]/1; cpp_ctor_own_copy/4's rule): chosen, it makes no copy, as clang makes none
cpp_ics_own(C, Ms, [V], Ks0, Ks) :- ( V = v(list, _, _, _, _) -> \+ nb_current('$cpp_no_own_copy', C) ; cpp_set_va_ctor(C, Ms) ), \+ ( member(ctor(_, _, Q, _, _), Ms), cpp_copy_or_move(C, Q) ), !, T = base([], [typedef(C)]), append(Ks0, [k(own(copy), [param(ref([], base([const], [typedef(C)])), none)], no, plain), k(own(move), [param(rref([], T), none)], no, plain)], Ks).
cpp_ics_own(_, _, _, Ks, Ks).
cpp_ics_own_best(_, best(own(_))) :- !.
cpp_ics_own_best(C, best(p(Ps))) :- cpp_copy_or_move(C, Ps), !.
cpp_ics_objq(Qs, K) :- ( memberchk(static, Qs) -> K = static ; findall(Q, ( member(Q, [const, volatile, refq(lvalue), refq(rvalue), explicit_this(_, _)]), memberchk(Q, Qs) ), K) ).
%% THE BEST OF A SET ([over.match.best]/2): each candidate k(Id, Params, Variadic, Kind), Kind `plain' or the template's holder; best(Id), tie(Ids) or none; it fails where a type is not told
cpp_ics_best(Ks, As, V) :- cpp_ics_args(As, Vs), cpp_ics_best_of(Ks, Vs, V).
cpp_ics_best_of(Ks, Vs, V) :- cpp_ics_best_of(Ks, Vs, user, V).
cpp_ics_best_of(Ks, Vs, M, V) :- cpp_ics_rows(Ks, Vs, M, Rs0), cpp_ics_best_row(Rs0, V).
cpp_ics_best_row(Rs0, V) :- findall(R, ( member(R, Rs0), R = w(_, Ss, _), \+ memberchk(none, Ss) ), Rs),
    (   Rs == [] -> V = none
    ;   member(w(Id, Ss1, Kd), Rs), \+ ( member(W2, Rs), W2 = w(Id2, _, _), Id2 \== Id, \+ cpp_ics_beats(w(Id, Ss1, Kd), W2) ) -> ( memberchk(amb, Ss1) -> V = amb(Id) ; memberchk(strw, Ss1), nb_current('$cpp_uneval', yes) -> V = none ; memberchk(ellist, Ss1) -> V = ellist ; V = best(Id) )   % (a literal's characters as no constants' fail a requirement)
    ;   Rs = [R1|Rs1], cpp_ics_winner(Rs1, R1, W3), cpp_ics_tied_set([W3], Rs, [W3], Ws0), findall(W4, ( member(W4, Rs), once(( member(W5, Ws0), W5 == W4 )) ), Ws), V = tie(Ws) ).
%% ... and of several that tie, clang's: the one that a walk of them leaves, and each that one of the set does not beat (OverloadCandidateSet::BestViableFunction)
cpp_ics_winner([], W, W).
cpp_ics_winner([R|Rs], W0, W) :- ( cpp_ics_beats(R, W0) -> cpp_ics_winner(Rs, R, W) ; cpp_ics_winner(Rs, W0, W) ).
cpp_ics_tied_set([], _, Ws, Ws).
cpp_ics_tied_set([C|Cs], Rs, Ws0, Ws) :- findall(R, ( member(R, Rs), \+ ( member(X, Ws0), X == R ), \+ cpp_ics_beats(C, R) ), Ns), append(Ws0, Ns, Ws1), append(Cs, Ns, Cs1), cpp_ics_tied_set(Cs1, Rs, Ws1, Ws).
%% ... OF THE BEST FUNCTION THE ARGUMENT WHOSE CONVERSION IS AMBIGUOUS IS SAID ([over.best.ics.general]/10; 1.6.300): `take(8)' over `void take(W)' and a W of a long and of an unsigned long is `conversion from 'int' to 'W'
%% is ambiguous' with its constructors and the parameter, and was `call to 'take' is ambiguous' since 1.6.295
cpp_ics_amb_said(Who0, Id0, As, _, W) :- ( Id0 = at(K, Id) -> Who = fn([K]) ; Id = Id0, Who = Who0 ), once(cpp_ics_id_params(Id, Ps)), nth1(I, As, A), nth1(I, Ps, P), cpp_param_type_of(P, T0), cpp_ics_arg(A, V), cpp_ics_type(T0, N), cpp_ics_of(N, T0, V, user, S), S == amb, !, ccl_unref(T0, T1), ( catch(cpp_type(T1, T), _, fail) -> true ; T = T1 ),
    ( cpp_class_of_type(T, C) -> catch(( cpp_as_copy_init(C, cpp_ctor(C, [A], _)), fail ), error(not_lowered(W0), _), true) ; catch(( cpp_conv_to(implicit, A, T, _), fail ), error(not_lowered(W0), _), true) ), W0 = with_notes(ambiguous_conversion(AS, _), Ns0), ir_type_aka(T, TS),
    arg(2, P, PN), cpp_param_note(PN, NW), ( T0 = ref(_, _) -> Ns = Ns0 ; ( Who = member(Cl, _, _), cpp_closure_place(Cl, _, LC, _) -> Pl = LC ; cpp_ics_note(Who, Id0, _, n(Pl, _)) ) -> append(Ns0, [n(Pl, NW)], Ns) ; Ns = Ns0 ), W = with_notes(ambiguous_conversion(AS, TS), Ns).
cpp_ics_amb_said(_, _, _, W, W).
cpp_ics_id_params(p(Ps), Ps).
cpp_ics_id_params(m(_, Ps), Ps).
cpp_ics_id_params(t(H), Ps) :- cpp_tie_fn(H, H1), H1 = h(_, _, Fn, B, _), cpp_ics_ps(Fn, B, Ps).
%% ... whose notes stand by the kinds and the ranks of their sequences, then by their lines
cpp_ics_tied(Who, Ws0, As) :- partition(cpp_ics_of_tmpl, Ws0, Ts, Ps), append(Ps, Ts, Ws), findall(e(K, L)-N, ( member(w(Id, Ss, _), Ws), findall(C-R, ( member(S, Ss), cpp_ics_sig(S, C, R) ), K0), ( cpp_ics_is_static(Id), \+ cpp_obj_expr_now(_) -> ( K0 = [_|K1] -> K = static([0-0|K1]) ; K = static([]) ) ; K = K0 ), cpp_ics_note(Who, Id, L, N) ), Ks0), cpp_ics_tie_sort(Ks0, [], Ks), findall(N1, member(_-N1, Ks), Ns), cpp_tied_word(Who, As, W0), cpp_noted(W0, Ns, W), cpp_refuse_prog(W).
%% ... in clang's own sort, an insertion sort over the functions and then the templates, whose comparison is no order where the second is a static member of a call by a path, each of whose conversions counts as an exact one (1.6.285, cpp_note_sorted/2; here since 1.6.300)
cpp_ics_of_tmpl(w(Id, _, _)) :- ( Id = at(_, Id1) -> true ; Id1 = Id ), Id1 = t(_).
cpp_ics_is_static(Id) :- ( Id = m(Qs, _) -> true ; Id = t(h(_, _, method(_, Qs, _, _, _, _, _), _, _)) ), is_list(Qs), memberchk(static, Qs).
cpp_ics_tie_sort([], Done, Es) :- reverse(Done, Es).
cpp_ics_tie_sort([E|Es], Done, Out) :- ( last(Done, F), cpp_ics_tie_less(E, F) -> append(Done, [E], Done1) ; cpp_ics_tie_put(Done, E, Done1) ), cpp_ics_tie_sort(Es, Done1, Out).
cpp_ics_tie_put([D|Ds], E, [D|Ds1]) :- cpp_ics_tie_less(E, D), !, cpp_ics_tie_put(Ds, E, Ds1).
cpp_ics_tie_put(Ds, E, [E|Ds]).
cpp_ics_tie_less(e(K1, L1)-_, e(K2, L2)-_) :- ( K1 = static(V1) -> true ; V1 = K1 ), ( K2 = static(X2) -> findall(0-0, member(_, X2), V2) ; V2 = K2 ), ( V1 == V2 -> L1 @< L2 ; V1 @< V2 ).
cpp_ics_sig(std(c(R, _), _, _), 0, R).
cpp_ics_sig(user(_, std(c(R, _), _, _)), 1, R).
cpp_ics_sig(amb, 1, 0).
cpp_ics_sig(any, 0, 1).
cpp_ics_sig(ell, 2, 0).
cpp_ics_sig(ellist, 2, 0).
cpp_ics_sig(il(S), K, R) :- cpp_ics_sig(S, K, R).
cpp_ics_sig(strw, 3, 0).
cpp_ics_note(_, at(K, Id), L, N) :- !, cpp_ics_note(fn([K]), Id, L, N).
cpp_ics_note(Who, t(H), L, n(Pl, ['candidate ', Kd, ' [with ', BS, ']'])) :- ( Who = ctor(_, _) -> Kd = constructor ; Kd = function ), cpp_tie_fn(H, H1), arg(3, H1, Fn), arg(1, Fn, L), cpp_ics_place(Who, L, Pl), cpp_tmpl_with(H1, BS), !.
cpp_ics_note(member(C, _, _), imp(K), 0, n(class(C), ['candidate function (the implicit ', K, ' assignment operator)'])) :- !.
cpp_ics_note(ctor(C, _), own(K), 0, n(class(C), ['candidate constructor (the implicit ', K, ' constructor)'])) :- !.
cpp_ics_note(member(C, M, _), m(Qs, Ps), L, n(in(C, L), ['candidate function'])) :- cpp_class(C, cls(_, _, Ms, _, _, _)), member(method(L, Q0, _, M, P0, _, _), Ms), Q0 == Qs, P0 == Ps, !.
cpp_ics_note(Who, Id, L, N) :- ( Id = p(Ps) ; Id = m(_, Ps) ), cpp_params_key(Ps, K), cpp_tied_places(Who, Pls), member(p(L, [N], X), Pls), cpp_params_key(X, K), !.
cpp_ics_place(fn([F|_]), L, fn(F, L)).
cpp_ics_place(member(C, _, _), L, in(C, L)).
cpp_ics_place(ctor(C, _), L, in(C, L)).
cpp_ics_args([], []).
cpp_ics_args([A|As], [V|Vs]) :- cpp_ics_arg(A, V), !, cpp_ics_args(As, Vs).
cpp_ics_rows([], _, _, []).
cpp_ics_rows([k(Id, Ps, Va, Kd)|Ks], Vs, M, [w(Id, Ss, Kd)|Rs]) :- cpp_ics_row(Vs, Ps, Va, M, Ss), !, cpp_ics_rows(Ks, Vs, M, Rs).
cpp_ics_row([], _, _, _, []).
cpp_ics_row([V|Vs], [], Va, M, [S|Ss]) :- !, ( Va == yes -> ( V = v(list, _, _, _, _) -> S = ellist ; S = ell ) ; S = none ), cpp_ics_row(Vs, [], Va, M, Ss).
cpp_ics_row([V0|Vs], [P|Ps], Va, M, [S|Ss]) :- ( P = param(PT, _) ; P = param(PT, _, _) ), !, cpp_ics_type(PT, N), ( V0 = v(_, _, _, _, A0), nonvar(A0), A0 = move(X), cpp_read_move(PT, X), cpp_ics_arg(X, V1) -> V = V1 ; V = V0 ), cpp_ics_of(N, PT, V, M, S),   % (the read's own move of an instance's object, whose place a reference binds, 1.6.300: a call over `vector<int> &' of ccllib was `no matching function' since 1.6.295)
    cpp_ics_row(Vs, Ps, Va, M, Ss).
%% A FUNCTION THAT WANTS A LITERAL'S CHARACTERS AS NO CONSTANTS' IS BEHIND EACH OTHER, WHATEVER THE OTHER ARGUMENTS SAY (clang's IsIllFormedConversion; 1.6.300): `f("a", 1)' over `f(char *, int)' and `f(const char *, long)' is the second, and was ambiguous since 1.6.295
cpp_ics_beats(w(_, Ss, _), w(_, Ts, _)) :- ( memberchk(strw, Ss) ; memberchk(strw, Ts) ), cpp_ics_ill(Ss, Ts, R), R \== same, !, R == better.
cpp_ics_beats(w(I, Ss, K), w(J, Ts, L)) :- cpp_ics_cmps(Ss, Ts, Rs), ( memberchk(worse, Rs) -> cpp_ics_rev_same(I, J), Bt = no ; memberchk(better, Rs) -> Bt = yes ; Bt = no ),
    (   Bt == yes -> true
    ;   K == plain, L \== plain -> true
    ;   K \== plain, L == plain -> fail
    ;   K \== plain, L \== plain, ( cpp_ics_packs(L) -> \+ cpp_ics_packs(K), Pk = yes ; cpp_ics_packs(K), Pk = no ) -> Pk == yes
    ;   K \== plain, cpp_ics_ordered_over(K, L, Ss) -> true
    ;   cpp_ics_rw_rank(I, X), cpp_ics_rw_rank(J, Y), X < Y, ( K == plain -> true ; \+ cpp_ics_ordered_over(L, K, Ss) ) -> true
    ;   cpp_ics_enif_more(I, J), ( K == plain -> true ; \+ cpp_ics_ordered_over(L, K, Ss) ) ).
cpp_ics_ill(Ss, Ts, R) :- ( nth0(I, Ss, strw), nth0(I, Ts, T), T \== strw -> R = worse ; nth0(I, Ts, strw), nth0(I, Ss, S), S \== strw -> R = better ; R = same ).
%% ... a template template parameter of no pack that stands for a template with one is behind each other template ([temp.arg.template]/3, as clang++ orders them; 1.6.300): `f(TT<T>)' of a `template <class> class TT' beside `f(W)', over a `Tu<int>' of
%% `template <class... Ts> struct Tu'
cpp_ics_packs(h(_, TPs, _, B, _)) :- member(ttp(N, _), TPs), memberchk(N-tname(N1), B), cpp_ttp_strict(N, N1, TPs), !.
cpp_ics_ordered_over(K, L, Ss) :- length(Ss, N0), ( K = h(_, _, method(_, _, _, _, _, _, _), _, _) -> N is N0 - 1 ; N = N0 ), cpp_ics_ordered(K, L, N).
%% ... the more specialized of two templates for a call of N arguments ([temp.deduct.partial]/3): by the parameters that the arguments have alone, and of two that are alike the one with no trailing pack that no argument has
%% ([temp.func.order]/6.1): `A(int, Ts *...)' beside `A(T)' for `A(1)', and `f(T *)' beside `f(T, int = 0)' for `f(&i)', were ambiguous
cpp_ics_ordered(K, L, N) :- cpp_tie_fn(K, K1), cpp_tie_fn(L, L1), cpp_ics_cut(K1, N, K2), cpp_ics_cut(L1, N, L2),
    (   cpp_fn_beats(K2, L2) -> true
    ;   \+ cpp_fn_beats(L2, K2), \+ cpp_ics_packed(K1), cpp_ics_packed(L1), \+ cpp_ics_packed(L2), once(cpp_fn_more_special(K2, L2)), once(cpp_fn_more_special(L2, K2)) ).
cpp_ics_cut(h(Z, TPs, function(Ln, Q, R, M, Ps, V, Bd), B, Cv), N, h(Z, TPs, function(Ln, Q, R, M, Qs, V, Bd), B, Cv)) :- ( length(Qs, N), append(Qs, _, Ps) -> true ; Qs = Ps ).
cpp_ics_packed(h(_, _, function(_, _, _, _, Ps, _, _), _, _)) :- last(Ps, P), ( P = param(pack(_), _) ; P = param(pack(_), _, _) ), !.
%% ... and by the older roads, where the types are told: whether the arguments misfit the parameters, how the sequences of two parameter lists compare, and the templates that no other's sequences beat
cpp_ics_misfit(As, Ps, B) :- cpp_ics_args(As, Vs), length(As, N), length(Ps, M), M >= N, cpp_ics_row(Vs, Ps, no, user, Ss), ( memberchk(none, Ss) -> B = yes ; B = no ).
cpp_ics_pair(Ps, Qs, As, Rs) :- cpp_ics_args(As, Vs), cpp_ics_row(Vs, Ps, yes, user, Ss), cpp_ics_row(Vs, Qs, yes, user, Ts), \+ memberchk(none, Ss), \+ memberchk(none, Ts), cpp_ics_cmps(Ss, Ts, Rs).
cpp_ics_undone(HPs, As, Bs) :- cpp_ics_args(As, Vs), findall(w(H, Ss, plain), ( member(H-Ps, HPs), cpp_ics_row(Vs, Ps, yes, user, Ss) ), Ws), length(HPs, N), length(Ws, N),
    findall(W, ( member(W, Ws), W = w(_, Ss1, _), \+ memberchk(none, Ss1) ), Ws1), findall(H1, ( member(W1, Ws1), W1 = w(H1, _, _), \+ ( member(W2, Ws1), W2 \== W1, cpp_ics_beats(W2, W1) ) ), Bs), Bs \== [].
%% ... whether a parameter of a template's candidate takes its argument, in the place of the older test
cpp_ics_accepts(PT, A, R) :- nb_getval('$cpp_in_lib', no), nb_current('$cpp_own_sig', yes), cpp_ics_arg(A, V), cpp_ics_type(PT, N), cpp_ics_of(N, PT, V, user, S), !, ( S == none -> R = no ; R = yes ).
cpp_ics_cmps([], [], []).
cpp_ics_cmps([S|Ss], [T|Ts], [R|Rs]) :- cpp_ics_cmp(S, T, R), !, cpp_ics_cmps(Ss, Ts, Rs).
%% AN OPERATOR OVER AN OPERAND OF A CLASS OR AN ENUMERATION OF THE PROGRAM IS ONE SET ([over.match.oper]; 1.6.296): the functions of the left operand's class, the free ones that the place and the operands' classes find, and the
%% built-in ones over the values that the operands convert to. V is best(mem(OC, C, Id)), best(free(Id)), best(bi(_)), amb(_), tie(Rows) or none. It fails where a type is not told, and the older roads stand
cpp_ics_op(Op, A, Args, F, V) :- nb_getval('$cpp_in_lib', no), atom(Op), \+ memberchk(Op, ['=', '->', '->*']), cpp_ics_args([A|Args], Vs), \+ ( member(v(T, _, _, _, _), Vs), cpp_ics_op_foreign(T) ), once(( member(v(T1, _, _, _, _), Vs), cpp_ics_op_own(T1) )), \+ cpp_ics_scalars(Vs),
    ( Args = [B], cpp_ics_cmp_op(Op) -> cpp_ics_cmp_set(Op, A, B, Vs, F, Rs1) ; cpp_ics_op_rows(Op, A, Args, Vs, F, Rs1) ), cpp_ics_op_builtin(Op, Vs, Rs1, Rs3), append(Rs1, Rs3, Rs), cpp_ics_best_row(Rs, V), \+ cpp_ics_relops(Op, V), cpp_ics_rev_warn(Op, A, Args, F, Rs, V), cpp_trace(ics_op(Op, V)).
%% ... operands whose own types are arithmetic, a file's `typedef int N8' by `::N8' in a class with a nested N8 (1.6.300): the class's name stood for both
cpp_ics_scalars(Vs) :- \+ ( member(v(_, _, _, AT, _), Vs), \+ ( nonvar(AT), catch(ccl_resolve_type(AT, R), _, fail), ccl_is_arith(R), \+ cpp_enum_type(R, _) ) ).
%% ... std::rel_ops's, which a using-directive brought, where the program's own give none (1.6.298; [operators]): the older road has them (cpp_relops_using/2)
cpp_ics_relops(Op, none) :- memberchk(Op, ['!=', '>', '<=', '>=']), nb_current('$cpp_relops', R), ( R == all -> true ; is_list(R), memberchk(Op, R) ).
cpp_ics_op_rows(Op, A, Args, Vs, F, Rs) :- Vs = [Va|Vbs], cpp_ics_op_members(Op, A, Va, Args, Vbs, Rs1), cpp_ics_op_free(Op, [A|Args], Vs, F, Rs2), append(Rs1, Rs2, Rs).
%% ... A COMPARISON'S WITH THE REWRITTEN CANDIDATES AND THOSE OF THE REVERSED ORDER ([over.match.oper]/3.4): each row rw(R, Operator, Free, Id), R 1 for another operator in the operands' order and 2 for the reversed one, its sequences in the operands' order
cpp_ics_cmp_op(Op) :- memberchk(Op, ['==', '!=', '<', '>', '<=', '>=', '<=>']).
cpp_ics_cmp_set(Op, A, B, [Va, Vb], F, Rs) :- cpp_ics_op_rows(Op, A, [B], [Va, Vb], F, Rs0),
    (   ccl_std_at_least(20), ( memberchk(Op, ['==', '!=']) -> O = '==' ; O = '<=>' )
    ->  ( O == Op -> Rs1 = [] ; cpp_ics_op_rows(O, A, [B], [Va, Vb], F1, R1), findall(w(rw(1, O, F1, Id), Ss, K), member(w(Id, Ss, K), R1), Rs1) ),
        cpp_ics_op_rows(O, B, [A], [Vb, Va], F2, R2), findall(w(rw(2, O, F2, Id), [S2, S1], K), ( member(w(Id, [S1, S2], K0), R2), cpp_ics_reversible(O, Id), cpp_ics_rev_head(K0, K) ), Rs2)
    ;   Rs1 = [], Rs2 = [] ), append([Rs0, Rs1, Rs2], Rs).
%% ... one of two parameters of one type is never better reversed, and a matching operator!= takes an operator==\'s reversed order away (cpp_rev_target/4; [over.match.oper]/4)
cpp_ics_reversible(O, Id) :- ( Id = mem(C, _, X) -> W = in(C) ; Id = free(X), W = free ), ( X = t(h(_, TPs, Fn, _, _)) -> ( Fn = method(_, _, _, _, Ps, _, _) ; Fn = function(_, _, _, _, Ps, _, _) ) ; TPs = none, ( X = m(_, Ps) ; X = p(Ps) ) ), !, cpp_rev_target(O, W, Ps, TPs).
cpp_ics_rev_head(h(Z, TPs, function(L, Q, R, M, [P1, P2], V, Bd), B, Cv), h(Z, TPs, function(L, Q, R, M, [P2, P1], V, Bd), B, Cv)) :- !.
cpp_ics_rev_head(K, K).
%% ... the kind of a candidate's rewriting, which ranks it behind another that nothing else tells apart ([over.match.best.general]/2.9, /2.10), and the function that it is
cpp_ics_rw_rank(rw(R, O, _, _), K) :- !, ( R =:= 1 -> K = 1 ; O == '==' -> K = 2 ; K = 2 ).
cpp_ics_rw_rank(_, 0).
cpp_ics_rw_core(rw(R, _, _, Id), R, Id) :- !.
cpp_ics_rw_core(Id, 0, Id).
%% ... clang's: one function in both orders, or two of the same parameters' types, each better at an argument, is no ambiguity but for a word of it
cpp_ics_rev_same(I, J) :- cpp_ics_rw_core(I, R, X), cpp_ics_rw_core(J, Q, Y), ( R =:= 2 -> Q =\= 2 ; Q =:= 2 ), ( X == Y -> true ; cpp_ics_core_types(X, Ts), cpp_ics_core_types(Y, Us), Ts == Us ), !.
cpp_ics_core_types(mem(_, D, m(Qs, Ps)), [T|Ts]) :- \+ memberchk(static, Qs), \+ memberchk(explicit_this(_, _), Qs), cpp_ics_cv(Qs, Q), U = b(Q, class(D)), ( memberchk(refq(rvalue), Qs) -> T = rr(U) ; T = lr(U) ), cpp_ics_param_types(Ps, Ts).
cpp_ics_core_types(free(p(Ps)), Ts) :- cpp_ics_param_types(Ps, Ts).
cpp_ics_param_types([], []).
cpp_ics_param_types([P|Ps], [T|Ts]) :- cpp_param_type_of(P, PT), cpp_ics_type(PT, T), cpp_ics_param_types(Ps, Ts).
cpp_ics_rev_warn(Op, A, [B], F0, Rs, best(I)) :- cpp_ics_rw_core(I, R, X), R =\= 2, member(w(I, Ss, _), Rs), findall(J, ( member(w(J, Ts, _), Rs), cpp_ics_rw_core(J, 2, _), cpp_ics_rev_same(I, J), \+ memberchk(none, Ts), cpp_ics_cmps(Ts, Ss, Cs), memberchk(better, Cs) ), Js), Js = [J1|_], !,
    ( nb_current('$cpp_soft', yes) -> cpp_refuse_prog(ambiguous_operator(Op, ['', ''])) ; \+ nb_current('$cpp_uneval', yes), cpp_src_words(( cpp_arg_words(A, TA), cpp_arg_words(B, TB) )), ( I = rw(_, O, F, _) -> true ; O = Op, F = F0 ), cpp_ics_op_line(O, F, X, L) ->
        ( Js = [_], cpp_ics_rw_core(J1, _, X) -> Tl = '' ; Tl = ' with non-reversed arguments' ),
        atomic_list_concat(['ISO C++20 considers use of overloaded operator \'', Op, '\' (with operand types \'', TA, '\' and \'', TB, '\') to be ambiguous despite there being a unique best viable function', Tl], W),
        (   Tl \== '' -> N1 = n(L, 'candidate function with non-reversed arguments'), findall(n(L2, 'ambiguous candidate function with reversed arguments'), ( member(rw(2, O2, F2, Y), Js), cpp_ics_op_line(O2, F2, Y, L2) ), Nt)
        ;   N1 = n(L, 'ambiguity is between a regular call to this operator and a call with the argument order reversed'), ( Op == '==', cpp_ics_unconst(X, [A, B]) -> Nt = [n(L, 'mark \'operator==\' as const or add a matching \'operator!=\' to resolve the ambiguity')] ; Nt = [] ) ),
        cpp_warn(say(W, ' [-Wambiguous-reversed-operator]', [N1|Nt])) ; true ).
cpp_ics_rev_warn(_, _, _, _, _, _).
cpp_ics_op_line(O, F, X, L) :- catch(cpp_ics_op_note(O, F, X, n(Pl, _)), _, fail), ( Pl = in(_, L) ; Pl = fn(_, L) ), !.
%% ... a member of no const over two objects of its class, whose mark clang asks for
cpp_ics_unconst(mem(_, D, m(Qs, [P])), As) :- \+ memberchk(const, Qs), \+ memberchk(explicit_this(_, _), Qs), cpp_param_type_of(P, PT), cpp_ics_type(PT, N0), ( ( N0 = lr(N) ; N0 = rr(N) ) -> true ; N = N0 ), N = b(_, class(D)), \+ ( member(A, As), \+ cpp_class_of_type_of(A, D) ).
cpp_ics_op_foreign(T) :- ( T == list -> true ; T = b(_, class(D)), ( cpp_lib_class(D) -> true ; cpp_ics_closure(D) -> true ; cpp_ics_scope(D, E), cpp_lib_class(E) ) -> true ; T = b(_, K), ( K = enum(D) ; K = scoped(D) ), cpp_ics_lib_enum(D) -> true ).
%% ... an enumeration that a library header declares, `std::byte', whose operators are the library's (1.6.297): `b |= std::byte{4}' had the built-in operator's words
cpp_ics_lib_enum(E) :- atom(E), ( cpp_lib_declares(E) -> true ; sub_atom(E, B, 1, _, '.'), sub_atom(E, 0, B, _, C), catch(cpp_lib_class(C), _, fail) ), !.
cpp_ics_op_own(b(_, class(_))).
cpp_ics_op_own(b(_, K)) :- ( K = enum(_) ; K = scoped(_) ).
%% ... the members, of the class itself or of the one base that declares the operator
cpp_ics_op_members(Op, A, v(T, _, _, _, _), Args, Vbs, Rs) :- ( T = b(_, class(C)), \+ cpp_bef_class(C) ->   % (a class that a later line completes has no members there, [over.match.oper]/3.2; 1.6.300)
    findall(D0, cpp_ics_op_home(C, operator(Op), D0), Ds0), sort(Ds0, Ds), ( Ds == [] -> Rs = [] ; Ds = [D], cpp_obj_state(A, cpp_ics_member_rows(D, C, operator(Op), Args, Vbs, _, Rs0)), findall(w(mem(C, D, Id), Ss, Kd), member(w(Id, Ss, Kd), Rs0), Rs) ) ; Rs = [] ).
cpp_ics_op_home(C, M, D) :- ( cpp_class(C, cls(_, _, Ms, _, _, _)), member(method(_, _, _, M0, _, _, _), Ms), M0 == M -> D = C ; catch('$cpp_mt'(C, M1, _, _), _, fail), M1 == M -> D = C ; catch('$cpp_mem_del'(C, M2, _, _, _), _, fail), M2 == M -> D = C ; catch(cpp_direct_bases(C, Bs), _, fail), member(B, Bs), atom(B), cpp_ics_op_home(B, M, D) ).
%% ... the free ones of the program, a library's found by no operand here
cpp_ics_op_free(Op, _, _, none, []) :- memberchk(Op, ['()', '[]']), !.
cpp_ics_op_free(Op, As, Vs, F, Rs) :- length(As, N), length(Qs, N), cpp_free_operator(Op, Qs, F),
    findall(C, ( catch('$cpp_fn'(F, K, C, _, O), _, fail), cpp_ics_op_program(Op, F, K, O), \+ cpp_fn_hidden(F, O, As), \+ cpp_blk_hidden(F, C), cpp_fn_arity_fits(C, O, N), \+ cpp_raw_params(C), atomic_list_concat([F, K], '.', FK), \+ cpp_op_hidden(F, FK, As), \+ cpp_op_unseen_call(Op, F, FK) ), Cs0), cpp_seen_cands(F, As, Cs0, Cs1), cpp_enif_cands(Cs1, As, Cs),
    ( \+ \+ ( catch('$cpp_op_ns'(tmpl(F), _, _), _, fail) ; cpp_ics_op_friend_tmpl(Op, _, Qs9), length(Qs9, N) ) -> cpp_held_quietly(F, [], As, Hs0), findall(H, ( member(H, Hs0), H = h(_, _, function(L, _, _, _, Ps, _, _), _, _), cpp_ics_op_tmpl_own(Op, F, L, Ps, Ps1), cpp_op_tmpl_found(Op, F, L, Ps1, As) ), Hs1), findall(D, ( member(H1, Hs1), cpp_ics_tmpl_def(H1, Hs0, D) ), Hs2), sort(Hs2, Hs) ; Hs = [] ),
    cpp_ics_free_ks(F, Cs, Hs, Ks0), cpp_ics_op_enumed(Vs, Ks0, Ks), cpp_ics_rows(Ks, Vs, user, Rs0), findall(w(free(Id), Ss, Kd), member(w(Id, Ss, Kd), Rs0), Rs).
%% ... the definition of a template that only a prototype gives there
cpp_ics_tmpl_def(H, Hs, D) :- ( cpp_ics_tmpl_body(H, no), member(D, Hs), cpp_ics_tmpl_body(D, yes), cpp_ics_tmpl_same(H, D) -> true ; D = H ).
%% ... a template of the program's, of a namespace's or a class's friend, an abbreviated one by its invented parameters
cpp_ics_op_tmpl_own(_, F, L, Ps, Ps1) :- catch('$cpp_op_ns'(tmpl(F), L-Ps1, _), _, fail), Ps1 =@= Ps, !.
cpp_ics_op_tmpl_own(Op, _, L, Ps, Ps) :- cpp_ics_op_friend_tmpl(Op, L, Ps1), Ps1 =@= Ps, !.
cpp_ics_op_friend_tmpl(Op, L, Ps) :- catch('$cpp_friend_inst'(_, Fs), _, fail), member(T, Fs), ( T = template(_, _, I) -> cpp_fn_item(I, function(L, _, _, operator(Op), Ps0, _, _)) ; T = function(L, _, _, operator(Op), Ps0, _, _), cpp_auto_params(Ps0, 0, _, [_|_]) ), ( cpp_auto_params(Ps0, 0, Ps, [_|_]) -> true ; Ps = Ps0 ).
%% ... where no operand is of a class, those alone with a parameter of an operand's enumeration, or of a reference to it, in its place ([over.match.oper]/3.2)
cpp_ics_op_enumed(Vs, Ks0, Ks) :- findall(U, ( member(v(T, _, _, _, _), Vs), cpp_ics_bare(T, U) ), Us), ( memberchk(b(_, class(_)), Us) -> Ks = Ks0 ; findall(K, ( member(K, Ks0), K = k(_, Ps, _, _), once(( nth1(I, Us, U1), U1 = b(_, K1), ( K1 = enum(_) ; K1 = scoped(_) ), nth1(I, Ps, P), cpp_param_type_of(P, PT), cpp_ics_type(PT, N0), ( ( N0 = lr(N) ; N0 = rr(N) ) -> true ; N = N0 ), cpp_ics_bare(N, U1) )) ), Ks) ).
cpp_ics_op_program(Op, F, K, O) :- ( O = own(_) -> true ; O = decl(_, _), once(( '$cpp_fn_at'(F, K, _, _, _) ; '$cpp_fn_at'(operator(Op), K, _, _, _) )), \+ '$cpp_hdr_decl'(F, K) ).
%% ... the built-in ones ([over.built]), by the types that each operand is or converts to, but where a free function that is no template has the same parameters ([over.match.oper]/3.3.4)
cpp_ics_op_builtin(Op, Vs, _, Rs) :- ( Vs = [Va, Vb], cpp_assign_op(Op) -> cpp_ics_bi_places(Va, Pls), cpp_ics_bi_assigns(Op, Pls, Vb, Rs) ; memberchk(Op, ['++', '--']) -> Vs = [Va|Vbs], cpp_ics_bi_places(Va, Pls), findall(w(bi([lr(Tp)|Ns]), [S|Ss], plain), ( member(pl(Tp, S), Pls), \+ ( Tp = b(_, arith(Sb)), cpp_ics_bool(Sb) ), ( Vbs == [] -> Ns = [], Ss = [] ; Ns = [b([], arith([int]))], Ss = [std(c(1, id), val, b([], arith([int])))] ) ), Rs) ), !.
cpp_ics_op_builtin(Op, Vs, Free, Rs) :- ( cpp_ics_bi_kind(Op, Vs, _) -> maplist(cpp_ics_bi_types, Vs, Tss), findall(Ts, ( cpp_ics_bi_pick(Tss, Ts0), cpp_ics_bi_kind(Op, Vs, Kd), \+ memberchk(Kd, [bool, bool1]), cpp_ics_bi_fits(Kd, Ts0, Ts) ; cpp_ics_bi_kind(Op, Vs, Kd), memberchk(Kd, [bool, bool1]), cpp_ics_bi_fits(Kd, _, Ts) ; cpp_ics_cmp_op(Op), member(Ts1, Tss), member(X1, Ts1), cpp_ics_bi_alike(X1), Ts = [X1, X1] ), TL0), sort(TL0, TL), findall(Ts, ( member(Ts, TL), \+ cpp_ics_bi_shadowed(Ts, Free) ), TL1), cpp_ics_bi_rows(TL1, Vs, Rs0), ( cpp_ics_bi_kind(Op, Vs, Ka), memberchk(Ka, [arith, integral, arith1, integral1]), cpp_ics_bi_amb(Vs, Ss9) -> Rs = [w(bi(amb), Ss9, plain)|Rs0] ; Rs = Rs0 ) ; Rs = [] ).
%% ... THE BUILT-IN COMPOUND ASSIGNMENTS AND STEPS ([over.built]/3 to /5, /18 to /21): the left operand a place of an arithmetic type or of a pointer, its own or the one that a conversion function to a reference gives
cpp_ics_bi_places(v(b(CV, class(D)), Cat, X, AT, A), Ps) :- !, cpp_ics_convs(D, v(b(CV, class(D)), Cat, X, AT, A), Cs), findall(pl(T, user(F, std(c(1, id), r(lr, lvalue), T))), ( member(cf(F, lr(T)), Cs), cpp_ics_bi_place(T) ), Ps).
cpp_ics_bi_places(v(T, lvalue, _, _, _), [pl(T, std(c(1, id), r(lr, lvalue), T))]) :- cpp_ics_bi_place(T), !.
cpp_ics_bi_places(_, []).
cpp_ics_bi_place(b(CV, arith(_))) :- \+ memberchk(const, CV).
cpp_ics_bi_place(p(CV, _)) :- \+ memberchk(const, CV).
cpp_ics_bi_assigns(Op, Pls, Vb, Rs) :- atom_concat(B, '=', Op), cpp_ics_bi_types(Vb, Ts0), ( memberchk(B, ['+', '-', '*', '/']) -> K = arith ; K = integral ),
    findall(pt(N, P), ( member(pt(N, P), Ts0), cpp_ics_bi_arith(N), ( K == arith -> true ; cpp_ics_bi_integral(N, P) ) ), Ts),
    findall(w(bi([lr(T), N]), [S, S2], plain), ( member(pl(T, S), Pls), ( T = p(_, _) -> memberchk(B, ['+', '-']), once(( member(pt(N1, P1), Ts), cpp_ics_bi_integral(N1, P1) )), N = b([], arith([long])), P = base([], [long]) ; ( K == arith -> true ; cpp_ics_shown_type(T, Tt), cpp_ics_bi_integral(T, Tt) ), member(pt(N, P), Ts) ), cpp_ics_of(N, P, Vb, user, S2) ), Rs0),
    (   Ts \== [], cpp_ics_bi_multi(Vb), member(pl(T9, S9), Pls), T9 = b(_, _) -> Rs = [w(bi(amb), [S9, amb], plain)|Rs0] ; Rs = Rs0 ).
%% ... A CLASS THAT CONVERTS TO TWO ARITHMETIC TYPES TAKES A BUILT-IN CANDIDATE OF A THIRD, whose conversion is ambiguous and ranks with each other user's conversion ([over.built], [over.best.ics]/10): `c | 1' over `operator long()' and `operator double()' is clang++'s ambiguity
cpp_ics_bi_multi(v(b(CV, class(D)), Cat, X, AT, A)) :- cpp_ics_convs(D, v(b(CV, class(D)), Cat, X, AT, A), Cs), findall(R, ( member(cf(F, R0), Cs), \+ ( member(cf(G, _), Cs), cpp_ics_fn_cmp(G, F, better) ), cpp_ics_result(R0, R), ( R = b(_, arith(_)) ; R = b(_, enum(_)) ) ), Rs0), sort(Rs0, [_, _|_]).   % (one that the object takes better is the only one, 1.6.300)
cpp_ics_bi_amb(Vs, Ss) :- once(( member(V0, Vs), cpp_ics_bi_multi(V0) )), cpp_ics_bi_ambs(Vs, Ss).
cpp_ics_bi_ambs([], []).
cpp_ics_bi_ambs([V|Vs], [S|Ss]) :- ( cpp_ics_bi_multi(V) -> S = amb ; cpp_ics_bi_types(V, Ts), member(pt(N, P), Ts), cpp_ics_bi_arith(N), cpp_ics_of(N, P, V, user, S) ), !, cpp_ics_bi_ambs(Vs, Ss).
cpp_ics_bi_kind(Op, [_, _], K) :- ( memberchk(Op, ['+', '-', '*', '/']) -> K = arith ; memberchk(Op, ['%', '&', '|', '^', '<<', '>>']) -> K = integral ; memberchk(Op, ['&&', '||']) -> K = bool ).
cpp_ics_bi_kind(Op, [_, _], arith) :- cpp_ics_cmp_op(Op), !.
cpp_ics_bi_kind('+', [_, _], ptrplus).
cpp_ics_bi_kind('-', [_, _], ptrminus).
cpp_ics_bi_kind('[]', [_, _], ptrplus).
cpp_ics_bi_kind(Op, [_], K) :- ( memberchk(Op, ['+', '-']) -> K = arith1 ; Op == '~' -> K = integral1 ; Op == '!' -> K = bool1 ; Op == '*' -> K = ptr1 ).
cpp_ics_bi_kind('+', [_], ptr1).
cpp_ics_bi_pick([], []).
cpp_ics_bi_pick([Ts|Tss], [T|Us]) :- member(T, Ts), cpp_ics_bi_pick(Tss, Us).
%% the types of an operand for a built-in operator, each with the table's
cpp_ics_bi_types(v(b(_, class(D)), Cat, X, AT, A), Ts) :- !, cpp_ics_convs(D, v(b([], class(D)), Cat, X, AT, A), Cs), findall(T, ( member(cf(F, R0), Cs), cpp_ics_result(R0, R), cpp_ics_ret_type(F, RT), cpp_ics_bi_type(R, RT, T) ), Ts0), sort(Ts0, Ts).
cpp_ics_bi_types(v(T0, _, _, AT, _), Ts) :- cpp_ics_decay(T0, T1), cpp_ics_bare(T1, T), findall(X, cpp_ics_bi_type(T, AT, X), Ts).
cpp_ics_bi_type(b(_, K), AT, pt(N, PT)) :- ( K = arith(_) ; K = enum(_) ), catch(ccl_promote(AT, PT0), _, fail), cpp_bare_type(PT0, PT), cpp_ics_type(PT, N).
cpp_ics_bi_type(b(_, K), AT, pt(b([], K), PT)) :- ( K = enum(_) ; K = scoped(_) ), cpp_strip_quals(AT, _, PT).   % (a comparison's two of one enumeration, [over.built]/16)
cpp_ics_bi_type(p(_, T), _, pt(p([], T), none)).
cpp_ics_bi_type(m(_, C, T), _, pt(m([], C, T), none)).
cpp_ics_bi_type(b(_, nullptr), _, pt(b([], nullptr), none)).
cpp_ics_bi_fits(arith, [pt(N, P), pt(M, Q)], [pt(N, P), pt(M, Q)]) :- cpp_ics_bi_arith(N), cpp_ics_bi_arith(M).
cpp_ics_bi_fits(integral, [pt(N, P), pt(M, Q)], [pt(N, P), pt(M, Q)]) :- cpp_ics_bi_integral(N, P), cpp_ics_bi_integral(M, Q).
cpp_ics_bi_fits(bool, _, [pt(B, P), pt(B, P)]) :- P = base([], [bool]), B = b([], arith([bool])).
cpp_ics_bi_fits(bool1, _, [pt(B, P)]) :- P = base([], [bool]), B = b([], arith([bool])).
cpp_ics_bi_fits(ptrplus, [pt(p(C, T), P), pt(M, Q)], [pt(p(C, T), P), pt(b([], arith([long])), base([], [long]))]) :- cpp_ics_bi_integral(M, Q).
cpp_ics_bi_fits(ptrplus, [pt(M, Q), pt(p(C, T), P)], [pt(b([], arith([long])), base([], [long])), pt(p(C, T), P)]) :- cpp_ics_bi_integral(M, Q).
cpp_ics_bi_fits(ptrminus, [pt(p(C, T), P), pt(M, Q)], [pt(p(C, T), P), pt(b([], arith([long])), base([], [long]))]) :- cpp_ics_bi_integral(M, Q).
cpp_ics_bi_fits(ptrminus, [pt(p(C, T), P), pt(p(_, _), _)], [pt(p(C, T), P), pt(p(C, T), P)]).
cpp_ics_bi_fits(ptrminus, [pt(p(_, _), _), pt(p(C, T), P)], [pt(p(C, T), P), pt(p(C, T), P)]).
cpp_ics_bi_fits(arith1, [pt(N, P)], [pt(N, P)]) :- cpp_ics_bi_arith(N).
cpp_ics_bi_fits(integral1, [pt(N, P)], [pt(N, P)]) :- cpp_ics_bi_integral(N, P).
cpp_ics_bi_fits(ptr1, [pt(p(C, T), P)], [pt(p(C, T), P)]).
%% ... two of one pointer's or one enumeration's type ([over.built]/14, /16)
cpp_ics_bi_alike(pt(p(_, _), _)).
cpp_ics_bi_alike(pt(b(_, K), _)) :- ( K = enum(_) ; K = scoped(_) ).
cpp_ics_bi_arith(b(_, arith(_))).
cpp_ics_bi_integral(b(_, arith(_)), P) :- \+ ccl_is_float(P).
cpp_ics_bi_shadowed(Ts, Free) :- member(w(Id0, _, _), Free), ( Id0 = free(p(Ps)) ; Id0 = rw(1, _, _, free(p(Ps))) ; Id0 = rw(2, _, _, free(p([P2, P1]))), Ps = [P1, P2] ), length(Ps, N), length(Ts, N), \+ ( nth1(I, Ps, P), nth1(I, Ts, pt(N1, _)), ( P = param(PT, _) ; P = param(PT, _, _) ), \+ ( cpp_ics_type(PT, M0), cpp_ics_bare(M0, M), M == N1 ) ), !.
cpp_ics_bi_rows([], _, []).
cpp_ics_bi_rows([Ts|TL], Vs, [w(bi(Ns), Ss, plain)|Rs]) :- findall(N, member(pt(N, _), Ts), Ns), cpp_ics_bi_row(Ts, Vs, Ss), !, cpp_ics_bi_rows(TL, Vs, Rs).
cpp_ics_bi_row([], [], []).
cpp_ics_bi_row([pt(N, P)|Ts], [V|Vs], [S|Ss]) :- ( N == b([], arith([bool])) -> cpp_ics_ctxbool(N, P, V, S) ; cpp_ics_of(N, P, V, user, S) ), !, cpp_ics_bi_row(Ts, Vs, Ss).
%% ... an operand of a logical operator is converted to bool by its context ([conv.general]/5): a null pointer's constant, and a class's by an explicit conversion function too
cpp_ics_ctxbool(N, _, v(b(_, nullptr), _, _, _, _), std(c(3, ptrbool), val, N)) :- !.
cpp_ics_ctxbool(N, P, V, S) :- nb_setval('$cpp_ics_expl', yes), ( catch(cpp_ics_of(N, P, V, user, S), E, ( nb_setval('$cpp_ics_expl', no), throw(E) )) -> nb_setval('$cpp_ics_expl', no) ; nb_setval('$cpp_ics_expl', no), fail ).
%% ... the notes of several that tie, each operator's place and the built-in ones' types
cpp_ics_op_tied(Op, F, Ws, As) :- cpp_tied_texts(As, Ss), findall((K-L)-N, ( member(w(Id, Ss1, _), Ws), findall(C-R, ( member(S, Ss1), cpp_ics_sig(S, C, R) ), K), once(catch(cpp_ics_op_note(Op, F, Id, N), _, fail)), ( N = n(in(_, L), _) -> true ; N = n(fn(_, L), _) -> true ; L = 0 ) ), Ks0), keysort(Ks0, Ks),
    findall(N1, member(_-N1, Ks), Ns), cpp_noted(ambiguous_operator(Op, Ss), Ns, W), cpp_refuse_prog(W).
cpp_ics_op_note(_, _, rw(R, O, F, Id), n(Pl, Ws)) :- !, cpp_ics_op_note(O, F, Id, n(Pl, Ws0)), ( R =:= 2, append(Ws1, [C|Ws2], Ws0), atom(C), sub_atom(C, _, _, 0, function) -> append(Ws1, [C, ' (with reversed parameter order)'|Ws2], Ws) ; Ws = Ws0 ).
cpp_ics_op_note(Op, _, mem(_, D, Id), N) :- ( Id = m(Qs, _) -> true ; Qs = [] ), cpp_ics_note(member(D, operator(Op), Qs), Id, _, N).
cpp_ics_op_note(Op, F, free(Id), N) :- cpp_ics_note(fn([F, operator(Op)]), Id, _, N).   % (a friend's place is its operator's)
cpp_ics_op_note(Op, _, bi(Ns), n(line(L), ['built-in candidate operator', Op, '(', T, ')'])) :- nb_current('$cpp_line', L), findall(S, ( member(N, Ns), cpp_ics_shown(N, S) ), Ss), atomic_list_concat(Ss, ', ', T).
cpp_ics_shown(N, S) :- cpp_ics_shown_type(N, T), ir_type_aka(T, S).
cpp_ics_shown_type(b(CV, K), base(CV, [X])) :- ( K = enum(E) ; K = scoped(E) ; K = class(E) ), !, X = typedef(E).
cpp_ics_shown_type(b(CV, arith(Ss)), base(CV, Ss)) :- !.
cpp_ics_shown_type(b(CV, void), base(CV, [void])) :- !.
cpp_ics_shown_type(p(CV, T), ptr(CV, T1)) :- cpp_ics_shown_type(T, T1).
%% A CLASS'S ASSIGNMENT OF A VALUE IS ONE SET ([over.match.oper]/3.1, [class.copy.assign]/2, /4): the operator='s of the class itself, which hide its bases', and the implicit ones that it has; V is best(m(Qs, Ps)), best(t(H)), best(imp(_)), amb(_), tie(Rows) or none
%% ... one that the class defaults, `A &operator=(A &&) = default;' beside a written copy assignment, which is the memberwise one too; a defaulted move that would be deleted is none ([over.match.funcs.general]/8)
cpp_ics_defaulted(C, Cs) :- findall(cand(none, none, [param(PT, none)], false, fn)-[], ( member(X-Ref, [copy_assign-ref, move_assign-rref]), cpp_sdecl(C, X, default), ( Ref == rref -> cpp_parts_assignable(C, move), PT = rref([], base([], [typedef(C)])) ; cpp_ics_default_copy(C, Q), PT = ref([], base(Q, [typedef(C)])) ) ), Cs).
cpp_ics_default_copy(C, Q) :- ( '$cpp_sdecl'(C, assign, P, default), cpp_param_type_of(P, ref(_, base(Q0, _))), \+ memberchk(const, Q0) -> Q = Q0 ; Q = [const] ).
cpp_ics_assigns(C) :- nb_getval('$cpp_in_lib', no), atom(C), M = operator('='), ( catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail), member(method(_, _, _, M0, _, _, _), Ms), M0 == M -> true ; catch('$cpp_mt'(C, M1, _, _), _, fail), M1 == M -> true ), !.
cpp_ics_assign(C, A, B, V) :- nb_getval('$cpp_in_lib', no), atom(C), \+ cpp_lib_class(C), nonvar(B), B \= init(_), \+ cpp_ics_closure(C), cpp_class(C, cls(_, _, Ms, _, _, _)), \+ ( member(U, Ms), nonvar(U), U = using(_, Q), \+ Q = name(_) ), cpp_ics_args([A, B], Vs), \+ ( member(v(T, _, _, _, _), Vs), cpp_ics_op_foreign(T) ), Vs = [_, Vb], M = operator('='),
    ( ( once(( member(method(_, _, _, M0, _, _, _), Ms), M0 == M )) -> true ; once(catch('$cpp_mt'(C, M, _, _), _, fail)) ; once(catch('$cpp_mem_del'(C, M, _, _, _), _, fail)) ) -> cpp_obj_state(A, cpp_ics_member_rows(C, C, M, [B], [Vb], _, Rs1)) ; Rs1 = [] ),
    cpp_op_implicit('=', A, Cs0), cpp_ics_defaulted(C, Cs1), append(Cs0, Cs1, Cs), findall(w(imp(K), [So, Sb], plain), ( member(cand(_, _, [P], _, _)-_, Cs), arg(1, P, PT), ( PT = rref(_, _) -> K = move ; catch(cpp_assign_special(C, copy), _, fail) -> K = copy ; K = gone ), cpp_obj_state(A, cpp_ics_object(C, m([], [P]), So)), cpp_as_callee(C, cpp_ics_row([Vb], [P], no, user, [Sb])) ), Rs2), length(Cs, N), length(Rs2, N),
    append(Rs1, Rs2, Rs), cpp_ics_best_row(Rs, V), cpp_trace(ics_assign(C, V)).
