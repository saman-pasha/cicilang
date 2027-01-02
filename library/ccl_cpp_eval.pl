%% ccl_cpp_eval.pl -- the constant evaluator: constant expressions and constexpr functions over cells and values,
%% aggregates and addresses in a constexpr body, a library consteval constructor's check. A part of the C++
%% desugaring that ccl_cpp.pl loads (0.223): its rules as they stood there, in their order.

%% A CONSTANT IS A CONSTANT EXPRESSION, OR A CONSTEXPR FUNCTION OF ONE `return' CALLED ON CONSTANTS -- the one
%% compile-time evaluation this compiler makes, and the shape libc++'s pair chooses its constructors by:
%% `__enable_if_t<_CheckArgsDep::template __is_pair_constructible<_U1, _U2>(), int> = 0', a static constexpr
%% member function template whose body is `return is_constructible<_T1, _U1>::value && ...'. The instance is
%% emitted as any member template's is, at the call; its body is read back from the emitted item ('$cpp_out'),
%% already desugared in its class's words so the traits in it are constants, its parameters bound to the call's
%% arguments (`this' to the null it was passed), and the return's expression folds -- or does not, and the
%% call stays a call. A body of more than one statement, or a loop, is not evaluated: it is a function.
%% The depth is bounded, since a constexpr function may call itself on an argument that never folds.
cpp_const_value(E, V) :- ccl_const_eval(E, V), !.
cpp_const_value(E, V) :- cpp_const_fold(E, V), !.
%% ... and a form the one evaluator cannot take -- a constexpr CALL, an INDEX into a constant array -- is folded
%% to its literal WHEREVER IT SITS and the arithmetic left to that evaluator (the owner's rule: the table is
%% written once), since libc++ writes its search as `__i == _Nx ? __not_found : __find_idx_return(__i,
%% __find_idx(__i + 1, __matches), __matches[__i])' -- a conditional whose arms hold the recursive call, so
%% ccl_const_eval failed on the whole expression and nothing here reached the call.
cpp_const_value(E0, V) :- cpp_const_reduce(E0, E), E \== E0, !, cpp_const_value(E, V).
%% ... AND ONE OVER A CONSTEXPR POINTER, REFERENCE OR UNION BY THE EVALUATOR, which holds its value (1.6.196): `int arr[*m]', `case rr:', `T<u.i>'
cpp_const_value(E, V) :- nb_current('$cpp_cx_seen', yes), compound(E), nb_current('$cpp_in_lib', no), cpp_fold_depth(0), \+ nb_current('$cpp_cx_asked', yes), nb_setval('$cpp_cx_asked', yes),
    ( catch(cpp_eval_expr(E, [], V0), X, ( nb_setval('$cpp_cx_asked', no), throw(X) )) -> nb_setval('$cpp_cx_asked', no) ; nb_setval('$cpp_cx_asked', no), fail ), cpp_eval_scalar(V0), V = V0.
%% ... AN INTEGRAL CONSTANT'S PLACE CONVERTS A CLASS'S OBJECT BY ITS CONVERSION FUNCTION ([expr.const]/10, [conv.integral]; 1.6.214): `constexpr C cc{}; int a[cc];' over `struct C { constexpr operator
%% int() const { return 3; } };' was `variable length array declaration not allowed at file scope', and a case's value, an enumerator's and a bit-field's width so. A bound, a case, an enumerator, a width
cpp_const_int(E, V) :- cpp_ce_value(E, V), !.
cpp_const_int(E, V) :- nb_getval('$cpp_in_lib', no), catch(( cpp_scalar_conv(E, E1), cpp_const_value(E1, V) ), _, fail).
%% A CONSTANT'S PLACE IS MANIFESTLY CONSTANT-EVALUATED ([expr.const]/20; 1.6.218): a bound, a case's value, an enumerator, a bit-field's width, a template's argument, `if constexpr''s
%% condition, a static data member and an object of static storage are folded with std::is_constant_evaluated() true, as a constexpr object has been since 0.197. `int a[std::
%% is_constant_evaluated() ? 2 : 3];' had 3 elements, and `enum { B = std::is_constant_evaluated() ? 3 : 4 };' was 4, with no word. The library's own keep the run time's answer
cpp_ce_value(E, V) :- ( nb_getval('$cpp_in_lib', no) -> cpp_with_ce(cpp_const_value(E, V)) ; cpp_const_value(E, V) ).
%% ... AND A CALL THAT SUCH A PLACE WRITES ITSELF IS CLANG++'S -Wconstant-evaluated (1.6.218): `'std::is_constant_evaluated' will always evaluate to 'true' in a manifestly
%% constant-evaluated expression' of `if constexpr (std::is_constant_evaluated())', `static_assert(...)', a bound, a case's value, an enumerator and the initializer of an object of
%% static storage, a constexpr one and a const integral local. Of an operator that the value of its left operand decides, the operand that is evaluated alone
cpp_ice_said(L, E) :- cpp_ice_said(L, here, E).
cpp_ice_said(L, K, E) :- integer(L), L > 0, nb_getval('$cpp_in_lib', no), compound(E), \+ cpp_ice_dependent(E), \+ \+ ( ck_sub_term(X, E), compound(X), cpp_ice_call(X, _) ), !, findall(W, cpp_ice_in(E, W), Ws),
    ( nb_current('$cpp_warns', Ws0) -> true ; Ws0 = [] ), findall(w(ice_true(W, K), none, L), member(W, Ws), Ns), reverse(Ns, Rs), append(Rs, Ws0, Ws1), nb_setval('$cpp_warns', Ws1).
cpp_ice_said(_, _, _).
cpp_ice_call(call(F, []), W) :- nonvar(F), ( F == id('__builtin_is_constant_evaluated') -> W = '__builtin_is_constant_evaluated' ; ( F = scoped(P, is_constant_evaluated), is_list(P), last(P, std) ; F == id(is_constant_evaluated), \+ '$cpp_ownfn'(is_constant_evaluated, _) ) -> W = 'std::is_constant_evaluated' ).
cpp_ice_in(E, _) :- \+ compound(E), !, fail.
cpp_ice_in(E, W) :- cpp_ice_call(E, W0), !, W = W0.
cpp_ice_in(E, _) :- functor(E, F, _), memberchk(F, [sizeof, sizeof_type, alignof_expr, alignof_type, noexcept, lambda, stmt_expr, decltype]), !, fail.
cpp_ice_in(bin(Op, A, B), W) :- memberchk(Op-V, ['&&'-true, '||'-false]), !, ( cpp_ice_in(A, W) ; cpp_ice_truth(A, V), cpp_ice_in(B, W) ).
cpp_ice_in(cond(C, A, B), W) :- !, ( cpp_ice_in(C, W) ; cpp_ice_truth(C, V), ( V == true -> cpp_ice_in(A, W) ; cpp_ice_in(B, W) ) ).
cpp_ice_in(E, W) :- E =.. [_|As], member(A, As), cpp_ice_in(A, W).
cpp_ice_truth(E, V) :- once(catch(cpp_unevaluated(( cpp_expr(none, E, E1), cpp_with_ce(cpp_const_bool(E1, V0)) )), _, fail)), V = V0.
cpp_ice_vars(L, K, Sto, B, Vs) :- ( nb_getval('$cpp_in_lib', no), \+ \+ ( ck_sub_term(X, Vs), compound(X), cpp_ice_call(X, _) ) -> forall(member(var(_, T, I), Vs), ( cpp_ice_bounds(T, Es), append(Es, Is, Ls), ( cpp_ice_placed(K, Sto, B, T) -> Is = [I] ; Is = [] ), forall(member(E, Ls), cpp_ice_said(L, E)) )) ; true ).
%% ... a class's members': a static data member's initializer at its line, a bit-field's width, a bound, an enumerator, a function's noexcept
%% of a template's own class, K def, where it is read and they name no parameter of it, an initializer, a bound and a width, and of an instance's, K inst, a width and an enumerator
cpp_ice_members(K, L, Ms) :- ( nb_getval('$cpp_in_lib', no), is_list(Ms), \+ \+ ( ck_sub_term(X, Ms), compound(X), cpp_ice_call(X, _) ) -> forall(member(M, Ms), ( findall(L1-E, cpp_ice_member(K, L, M, Ms, L1, E), Es), forall(member(L2-E1, Es), ( E1 = en(EM, E2) -> cpp_ice_said(L2, enum(EM), E2) ; cpp_ice_said(L2, E1) )) )) ; true ).
cpp_ice_member(K, L, default_init(N, E), Ms, DL, E) :- K \== inst, member(member(T, N, _), Ms), cpp_static_typed(T), !, ( memberchk(dmi_line(N, DL0), Ms) -> DL = DL0 ; DL = L ).
cpp_ice_member(K, L, member(T, N, W), _, ML, E) :- ( K == inst -> Es = [] ; cpp_ice_bounds(T, Es) ), member(E, [W|Es]), compound(E), cpp_member_line(L, N, T, ML).
cpp_ice_member(K, L, nested(base(_, [S])), _, ML, en(EM, E)) :- K \== def, compound(S), S = enum(_, Es), is_list(Es), member(enumerator(EM, E), Es), ( nb_current('$ccl_src_file', F), catch(dr_ice_line(F, L, enum(EM), 'std::is_constant_evaluated', ML), _, fail) -> true ; ML = L ).
cpp_ice_member(K, L, nested(base(_, [S])), _, ML, E) :- cpp_ice_record(S, _, Ms1), member(M, Ms1), cpp_ice_member(K, L, M, Ms1, ML, E).
cpp_ice_member(plain, _, method(ML, Qs, _, _, _, _, _), _, ML, E) :- is_list(Qs), member(noexcept(E), Qs).
cpp_ice_template(TPs, I) :- nb_getval('$cpp_in_lib', no), is_list(TPs), I = declare(L, base(_, [S])), cpp_ice_record(S, _, Ms), \+ \+ ( ck_sub_term(X, Ms), compound(X), cpp_ice_call(X, _) ),
    findall(P, ( member(tparam(_, P, _), TPs), atom(P) ), Ps), nb_setval('$cpp_ice_dep', Ps), cpp_ice_members(def, L, Ms), forall(member(static_assert(SL, SE, _), Ms), cpp_ice_said(SL, SE)), nb_setval('$cpp_ice_dep', []).
cpp_ice_record(S, C, Ms) :- compound(S), ( S = class(_, C, _, Ms) ; S = struct(C, Ms) ; S = union(C, Ms) ), !, is_list(Ms).
cpp_ice_dependent(E) :- nb_current('$cpp_ice_dep', Ps), Ps = [_|_], ck_sub_term(X, E), atom(X), memberchk(X, Ps), !.
cpp_ice_bounds(T, Es) :- ( nonvar(T), T = arr(E, T1) -> Es = [E|Es1], cpp_ice_bounds(T1, Es1) ; Es = [] ).
cpp_ice_placed(K, Sto, B, T) :- ( K == file ; Sto == static ; B = base(Q, _), memberchk(constexpr, Q) ; nonvar(T), ( T = ref(_, _) ; T = rref(_, _) ) ; catch(( ccl_resolve_type(T, R), R = base(Q1, _), memberchk(const, Q1), ( ccl_is_integer(R) -> true ; memberchk(auto, Q1) ) ), _, fail) ; T = base(Q2, S2), memberchk(const, Q2), memberchk(auto, S2) ), !.
cpp_ce_goal(G) :- ( nb_getval('$cpp_in_lib', no) -> cpp_with_ce(G) ; call(G) ).
cpp_ce_bool(E, B) :- ( nb_getval('$cpp_in_lib', no) -> cpp_with_ce(cpp_const_bool(E, B)) ; cpp_const_bool(E, B) ).
%% ... an object of the program's class: where the constant evaluation asked it and stopped, the run time's answer is tried as before
cpp_ce_object(C, G) :- ( nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C) -> nb_setval('$cpp_ice_asked', no), ( cpp_with_ce(G) -> true ; nb_getval('$cpp_ice_asked', yes), call(G) ) ; call(G) ).
cpp_ice_fold(F, K) :- atom(F), ( nb_current('$cpp_eval_ce', on) -> memberchk(F, [is_constant_evaluated, '__libcpp_is_constant_evaluated', '__builtin_is_constant_evaluated']), nb_setval('$cpp_ice_asked', yes), K = 1 ; F == '__builtin_is_constant_evaluated', K = 0 ).
cpp_const_fold(call(id(F), []), K) :- cpp_ice_fold(F, K), !.   % A CONSTANT EVALUATION'S OWN CALL (0.197): the evaluator answers it inside a call, cpp_eval_reduce/3
cpp_const_fold(call(id(F), Args), V) :- atom(F), ( cpp_fold_depth(0) -> nb_setval('$cpp_eval_faulted', no) ; true ), cpp_eval_fn(F, Params, Ss),   % the evaluator (0.96, 0.98, 0.99): statements, aggregates, pointers, cells; a SCALAR answer here
    cpp_eval_args(Params, Args, [], Args1), cpp_eval_call_of(Args, F, Params, Ss, Args1, V0),
    ( cpp_eval_ref_fn(F), V0 = ptr(_, _) -> cpp_eval_load(V0, V1) ; V1 = V0 ), cpp_eval_scalar(V1), !, V = V1.   % A REFERENCE'S CALL ANSWERS ITS PLACE, and its value is what the place holds (0.257), as cpp_eval_reduce/3 reads it: `squares()[3]' and `r[3]' over std::array's operator[] answered the element's address, no scalar, and did not fold
cpp_const_fold(call(id(F), Args), V) :- atom(F), \+ nb_current('$cpp_eval_faulted', yes), \+ cpp_eval_nce(F), ( '$cpp_out'(F, function(_, _, _, F, Params, _, block([return(_, E0)]))) ; '$cpp_ownfn'(F, function(_, _, _, F, Params, _, block([return(_, E0)]))) ), !,   % an emitted instance's, or the program's own (0.95): 0.72's road, the arguments bound as WRITTEN, each of its parameter's type (1.6.22, cpp_param_conv/3)
    cpp_fold_depth(D), cpp_eval_depth_ok(D), D1 is D + 1, nb_setval('$cpp_fold_depth', D1),
    (   cpp_param_binds(Params, Args, B0), cpp_road_args(B0, B), cpp_replace_ids(E0, B, E), cpp_eval_body_scope(cpp_const_value(E, V))   % the body's free names the file's, not the caller's (0.258), each argument folded where the caller wrote it
    ->  nb_setval('$cpp_fold_depth', D)
    ;   nb_setval('$cpp_fold_depth', D), fail ).
cpp_const_fold(call(id(B), [A]), V) :- memberchk(B, ['__builtin_strlen', '__builtin_wcslen']), cpp_eval_reduce(call(id(B), [A]), [], int(V)), integer(V), !.   % `static_assert(__builtin_strlen("ab") < 3)' (1.6.196)
cpp_const_fold(call(id(F), Args), V) :- memberchk(F, [strlen, wcslen, memcmp, wmemcmp, strcmp]), nb_current('$cpp_in_lib', no), !, cpp_eval_reduce(call(id(F), Args), [], int(V)), integer(V).   % a builtin of the characters' (1.6.196)
%% A REDUCTION THAT CHANGED NOTHING IS NO VALUE (0.121): the evaluator leaves an expression it cannot take as it was, and cpp_eval_value hands that back to cpp_const_value -- which came here again with the same
%% term, for ever (no depth limit covers a member): `const bool v = as(b).vl();' over a derived class's object and a template that returns its argument's reference compiled for 20 minutes (the std::visit prologue).
cpp_const_fold(member(E, F), V) :- compound(E), E \= id(_), cpp_eval_reduce(member(E, F), [], R), R \== member(E, F), cpp_eval_value(R, V), cpp_eval_scalar(V), !.   % `make(5).y': a member of a call's aggregate answer (0.98)
cpp_const_fold(index(E, I), V) :- compound(E), E \= id(_), cpp_eval_reduce(index(E, I), [], R), R \== index(E, I), cpp_eval_value(R, V), cpp_eval_scalar(V), !.
cpp_const_fold(bin(Op, A, B), V) :- cpp_float_cmp(Op, A, B), cpp_eval_reduce(bin(Op, A, B), [], int(V)), integer(V), !.   % A COMPARISON OF FLOATING VALUES (0.258, cpp_eval_fbin/4): `static_assert(area(2.0) > 12.5)', `static_assert(0.1 + 0.2 != 0.3)'
cpp_const_fold(X, V) :- ( X = cast(T, E0) ; X = ccast(_, T, E0) ), cpp_eval_int_type(T), cpp_float_operand_in(E0), cpp_eval_reduce(X, [], int(V)), integer(V), !.   % A FLOATING VALUE CONVERTED TO AN INTEGER TYPE (1.6.193; [conv.fpint]/1): `static_assert((int)sum(5) == 7)' over a `double sum(int)', and a constexpr object's `(int)(k * 4)'
cpp_const_fold(bin(Op, A, B), V) :- memberchk(Op, ['&&', '||']), cpp_float_truth(bin(Op, A, B)), cpp_eval_reduce(bin(Op, A, B), [], int(V)), integer(V), !.   % (1.6.193, cpp_float_truth/1)
cpp_const_fold(cond(C, A, B), V) :- cpp_float_typed(C), cpp_eval_reduce(not(C), [], int(N)), integer(N), !, ( N =:= 0 -> cpp_const_value(A, V) ; cpp_const_value(B, V) ).   % a conditional's floating condition (1.6.193)
cpp_const_fold(not(E), V) :- cpp_float_typed(E), cpp_eval_reduce(not(E), [], int(V)), integer(V), !.   % the evaluator's literal itself: a comparison it leaves as it was came back here through cpp_const_value/2, for ever
cpp_const_fold(stmt_expr(B), V) :- cpp_eval_reduce(stmt_expr(B), [], R), R \== stmt_expr(B), cpp_eval_value(R, V), cpp_eval_scalar(V), !.   % a statement expression's value, an immediately invoked lambda's (0.257, cpp_init_call/1)
%% A PLACE THROUGH A CONSTEXPR POINTER, `*q', `q[2]' AND `p->n' (1.6.196; [expr.const]/5.9): the evaluator's own read of it
cpp_const_fold(E, V) :- cpp_const_through(E), cpp_eval_reduce(E, [], R), R \== E, cpp_eval_value(R, V), cpp_eval_scalar(V), !.
%% AN INDEX INTO A CONSTANT ARRAY ([expr.const]): a static member array with an in-class initializer of constants,
%% subscripted by a constant -- `__matches[__i]', the array libc++'s get<T> searches
cpp_const_fold(index(id(Name), I0), V) :- cpp_const_value(I0, K), '$cpp_sinit'(C, N, init(_)), cpp_static_name(C, N, Name), !,
    cpp_static_aggregate(C, N, init(Items)), K1 is K + 1, ccl_nth(K1, Items, item(_, E)), cpp_const_value(E, V).
%% A CLASS'S STATIC CONSTANT FOLDS WHEREVER IT SITS, as a constexpr call and an array index do (0.90) and as
%% a WHOLE template argument already did (0.60): libc++ guards its two-range algorithms with
%% `__enable_if_t<is_same<...>::value && !is_volatile<_Tp>::value && ..., int>', and with the fold only at the
%% top the conjunction stayed an EXPRESSION -- so the instance was keyed by that term spelled letter by letter,
%% `enable_if<binbinbin...notscopedtmplisvolatile...' had no `type', the candidate was refused, and every such
%% argument built another enormous atom. `std::equal', `std::mismatch' and `std::lexicographical_compare' each
%% cost over 180 s where the same file without them costs 28.
cpp_const_fold(index(id(N), I0), V) :- cpp_global_agg(N, arr(L)), cpp_const_value(I0, K), integer(K), K >= 0, nth0(K, L, V), cpp_eval_scalar(V), !.   % a file-scope constant array's element (0.97)
cpp_const_fold(member(id(N), F), V) :- cpp_global_agg(N, obj(Ps)), memberchk(F-V, Ps), cpp_eval_scalar(V), \+ ( nb_current('$ccl_mut_any', yes), nb_current('$cpp_in_lib', no), cpp_eval_mutable_part(member(id(N), F), [], _, _) ), !.                                 % a file-scope constant struct's member
cpp_const_fold(member(id(Name), F), V) :- nb_getval('$cpp_in_lib', no), atom(Name), '$cpp_sinit'(C, N, init(_)), cpp_static_name(C, N, Name), cpp_static_aggregate(C, N, I), cpp_class_l(C, cls(_, _, Ss, _, _)), memberchk(N-T, Ss),
    catch(cpp_in_class(C, cpp_type(T, T1)), _, fail), cpp_agg_value(T1, I, obj(Ps)), memberchk(F-V, Ps), cpp_eval_scalar(V), !.   % ... a class's static constant record's, where its global is not made yet (1.6.214): `static constexpr P p{ 3, 4 }; char a[p.y];'
%% ... a part of a class's static constant that a constructor makes (1.6.300): `static constexpr Pt c = Pt(5); static constexpr int k[] = {c.y, c.in.v};'
cpp_const_fold(E, V) :- cpp_static_part(E, N), cpp_eval_static_cell(N, _), cpp_eval_reduce(E, [], R), R \== E, cpp_eval_value(R, V), cpp_eval_scalar(V), !.
%% A CONSTEXPR FUNCTION WITH STATEMENTS ([dcl.constexpr] since C++14: locals, assignments, if, loops, several
%% returns; 0.96 -- 0.72's fold took one `return' and nothing else) is EVALUATED where a constant is wanted: the
%% body's statements run over an environment of Name-Value (the parameters bound to the arguments' values, the
%% locals declared as they are met, a block's own dropped at its end), every expression folded by ccl_const_eval
%% with the names replaced by their values, under a step budget (`'$cpp_eval_steps'`: 200000 statements) so a loop
%% that does not end is a failure and not a hang. What it does not take -- an aggregate, a pointer, a call to a
%% function it cannot fold, a form below -- FAILS, and the caller's answer is what it was: the call stays a call.
cpp_eval_fn(F, Params, Ss) :- ( '$cpp_out'(F, function(_, _, _, F, Params, _, block(Ss))) ; '$cpp_ownfn'(F, function(_, _, _, F, Params, _, block(Ss))) ; '$cpp_kept'(F, function(_, _, _, F, Params, _, block(Ss))) ), !.   % FOUND BY ITS NAME (0.165): the two tables are keyed by it
cpp_eval_fn(F, Params, Ss) :- atom(F), catch('$cpp_shipped_name'(F, C, K, PK), _, fail), '$cpp_shipped_def'(C, K, PK, M), !, cpp_eval_shipped_fn(F, C, M, Params, Ss).
cpp_eval_fn(F, Params, Ss) :- '$cpp_early'(F, function(_, _, _, F, Params, _, block(Ss))), !.
%% A CONSTEXPR FUNCTION OF ARITHMETIC ALONE IS EVALUATED WHILE THE CLASSES ARE REGISTERED (1.6.214; [expr.const]/5): every class is registered before a function is walked, and what the class
%% asks then of `constexpr int f(int)' had no body to run -- `static_assert(f(1) == 2, "");' and `alignas(f(7))' in a class were refused, `T<f(2)> t;' and `T<k + 1>' over a static constant that f
%% makes named instances of unfolded terms. Such a function -- constexpr, of the unit's one function of its name, its result, its parameters and its locals of arithmetic types, its statements and
%% operators the evaluator's own, its calls of such functions -- means before its walk what it means after it, and stands in '$cpp_early'/2 as it is written, asked where no walked body is there.
%% Any other's member waits for the walk (cpp_note_late/2)
cpp_early_fns(Units) :- cpp_reset('$cpp_early'/2), findall(n(N, I), ( member(unit(Is), Units), cpp_early_item(Is, N, I) ), Fs), findall(N, member(n(N, _), Fs), Ns), msort(Ns, Ns1),
    forall(( member(n(N, I), Fs), I = function(L, _, R, N, Ps, false, block(Ss)), cpp_early_one(Ns1, N), ccl_fn_key(N, K), \+ catch('$ccl_plainfn'(L, K), _, fail), \+ catch('$ccl_plainfn'(decl, K), _, fail), cpp_early_type(R), forall(member(P, Ps), ( P = param(T, _), cpp_early_type(T) )), cpp_early_stmts(Ss), cpp_early_form(I, J) ), assertz('$cpp_early'(N, J))).
%% ... a for's declaration a declaration before it, as the walk writes it (cpp_stmt_/3)
cpp_early_form(X, X) :- \+ compound(X), !.
cpp_early_form(for(L, I, C, S, B0), Y) :- !, cpp_early_form(B0, B), ( I = decl(T, Vs) -> Y = block([declaration(L, none, T, Vs), for(L, none, C, S, B)]) ; I == none -> Y = for(L, none, C, S, B) ; Y = block([expr(L, I), for(L, none, C, S, B)]) ).
cpp_early_form(X, Y) :- X =.. [F|As], cpp_early_forms(As, Bs), Y =.. [F|Bs].
cpp_early_forms([], []).
cpp_early_forms([A|As], [B|Bs]) :- cpp_early_form(A, B), cpp_early_forms(As, Bs).
cpp_early_one(Ns, N) :- append(_, [N|R], Ns), !, \+ R = [N|_].
cpp_early_item(Is, N, I) :- is_list(Is), member(X, Is), ( X = function(_, _, _, N, _, _, _), atom(N), I = X ; X = declaration(_, _, _, Vs), member(var(N, fn(_, _, _), _), Vs), atom(N), I = none ; X = template(_, _, Y), cpp_early_item([Y], N, _), I = none ; X = namespace(_, _, Js), cpp_early_item(Js, N, I) ; X = extern_c(_, Js), cpp_early_item(Js, N, I) ; X = include(_, _, file(F, raw, unit(Js))), catch(ccl_own_header(F), _, fail), cpp_early_item(Js, N, I) ).
cpp_early_type(base(Q, S)) :- is_list(S), S \== [void], ccl_ool_plain(base([], S)), \+ ( member(X, Q), X \== const ).
cpp_early_stmts([]).
cpp_early_stmts([S|Ss]) :- cpp_early_stmt(S), cpp_early_stmts(Ss).
cpp_early_stmt(block(Ss)) :- !, cpp_early_stmts(Ss).
cpp_early_stmt(return(_, E)) :- !, cpp_early_expr(E).
cpp_early_stmt(expr(_, E)) :- !, cpp_early_expr(E).
cpp_early_stmt(if(_, C, A, B)) :- !, cpp_early_expr(C), cpp_early_stmt(A), cpp_early_stmt(B).
cpp_early_stmt(if(_, C, A)) :- !, cpp_early_expr(C), cpp_early_stmt(A).
cpp_early_stmt(while(_, C, B)) :- !, cpp_early_expr(C), cpp_early_stmt(B).
cpp_early_stmt(do(_, B, C)) :- !, cpp_early_expr(C), cpp_early_stmt(B).
cpp_early_stmt(for(_, I, C, S, B)) :- !, ( I = decl(T, Vs) -> cpp_early_decl(T, Vs) ; cpp_early_expr(I) ), cpp_early_expr(C), cpp_early_expr(S), cpp_early_stmt(B).
cpp_early_stmt(switch(_, E, B)) :- !, cpp_early_expr(E), cpp_early_stmt(B).
cpp_early_stmt(case(_, E, S)) :- !, cpp_early_expr(E), cpp_early_stmt(S).
cpp_early_stmt(default(_, S)) :- !, cpp_early_stmt(S).
cpp_early_stmt(declaration(_, none, T, Vs)) :- !, cpp_early_decl(T, Vs).
cpp_early_stmt(S) :- ( S == none ; S = break(_) ; S = continue(_) ; S = empty(_) ), !.
cpp_early_decl(T, Vs) :- cpp_early_type(T), is_list(Vs), forall(member(V, Vs), ( V = var(N, VT, I), atom(N), cpp_early_type(VT), I \== none, cpp_early_expr(I) )).
%% ... an expression: numbers, names, the operators and the calls of a function by its name alone
cpp_early_expr(E) :- ( E == none ; number(E) ), !.
cpp_early_expr(id(N)) :- !, atom(N).
cpp_early_expr(call(id(F), As)) :- !, atom(F), is_list(As), forall(member(A, As), cpp_early_expr(A)).
cpp_early_expr(cast(T, E)) :- !, cpp_early_type(T), cpp_early_expr(E).
cpp_early_expr(sizeof_type(T)) :- !, cpp_early_type(T).
cpp_early_expr(E) :- compound(E), E =.. [F|As], memberchk(F, [int, uint, long, ulong, chr, char, bool]), !, \+ ( member(A, As), compound(A) ).
cpp_early_expr(E) :- compound(E), E =.. [F|As], ( memberchk(F, [bin, assign]) -> As = [_|Es] ; memberchk(F, [cond, neg, pos, not, bitnot, preinc, predec, postinc, postdec, comma, paren]), Es = As ), forall(member(A, Es), cpp_early_expr(A)).
%% A SHIPPED MEMBER IN A CONSTANT EVALUATION (0.257): the library's binary defines it and the program calls its symbol, so no body
%% was made -- its kept definition (cpp_note_shipped_def/4) is desugared in its class as the library's, under the symbol, where the
%% evaluator alone finds it ('$cpp_ownfn'): basic_string<char>'s `__init', `append', `__grow_by_and_replace' in `std::string s = "hello";
%% s += " world";'. A definition the desugaring refuses leaves the call no constant, as before
cpp_eval_shipped_fn(F, C, M, Params, Ss) :- cpp_class_l(C, cls(Base, _, _, Defaults, _)),
    catch(cpp_eval_only(cpp_as_lib(yes, cpp_isolated(cpp_in_class(C, cpp_member_fns([M], C, Base, Defaults, Fns))))), E, ( cpp_trace(shipped_body_refused(F, E)), fail )),
    member(function(L, Sto, Ret, _, Params, V, block(Ss)), Fns), !,
    assertz('$cpp_ownfn'(F, function(L, Sto, Ret, F, Params, V, block(Ss)))), cpp_ask_anew.
%% ... ITS INSTANCES ARE THE EVALUATOR'S (0.258): each function the desugaring of the body makes is marked '$cpp_evonly', and one that
%% nothing of the unit names is no item of it (cpp_drop_evonly/3) -- `std::string s = "hello"; s += " world";' in a static assertion
%% emitted 107 functions of basic_string's internals that no code calls, 286 where the program without the assertion has 179
cpp_eval_only(G) :- ( nb_current('$cpp_evonly_mode', W) -> true ; W = no ), nb_setval('$cpp_evonly_mode', yes),
    (   catch(G, X, ( nb_setval('$cpp_evonly_mode', W), throw(X) )) -> nb_setval('$cpp_evonly_mode', W) ; nb_setval('$cpp_evonly_mode', W), fail ).
%% A FUNCTION THAT RETURNS A REFERENCE answers the ADDRESS of its referent (0.168): its returns are evaluated as places
%% (`'$retref'' in the environment), its call is that place (cpp_eval_addr) and, as a value, what the place holds. It
%% answered the referent's value, a copy: `std::get<0>(t).parse()' over a constexpr tuple changed a temporary and the
%% tuple kept its 0, a silent wrong answer once the base cast of 0.168 let `std::get' through
cpp_eval_ref_fn(F) :- atom(F), ( '$cpp_out'(F, function(_, _, Ret, F, _, _, _)) ; '$cpp_ownfn'(F, function(_, _, Ret, F, _, _, _)) ; '$cpp_kept'(F, function(_, _, Ret, F, _, _, _)) ), !, cpp_eval_ref_type(Ret).
%% WHAT MAKES AN EVALUATION NO CONSTANT EXPRESSION IS NOTED WHERE IT STOPS (1.6.196; [expr.const]/5): the kind, the line of the statement that
%% runs and the calls that it runs in ('$cpp_eval_why', the first of an evaluation), for clang++'s words and its notes -- a division by zero,
%% an overflow of a signed type, a shift by a count that its type has not, an element that an array has not, a value that nothing wrote, a null
%% pointer read through, a body that ends with no value, a throw, a block that nothing freed, a call of a function that is not constexpr, a
%% trap. A constexpr variable of such an initializer was made at run time with no word (cpp_constexpr_folds/5), and 0.72's road folded an overflow
cpp_eval_fault(K) :- nb_setval('$cpp_eval_faulted', yes),
    ( nb_current('$cpp_eval_why', none), nb_current('$cpp_eval_soft', why(_, _, _)), compound(K), functor(K, KF, _), memberchk(KF, [index, beyond, overflow, shift, shift_neg, flt_range, enum_span]) -> cpp_eval_soft_first   % (clang keeps the first of two that a fold goes past)
    ; nb_current('$cpp_eval_why', none) -> ( nb_current('$cpp_eval_line', L) -> true ; L = 0 ), ( nb_current('$cpp_eval_callers', Fs) -> true ; Fs = [] ), nb_setval('$cpp_eval_why', why(K, L, Fs)) ; true ), fail.
%% a goal whose faults are none of the evaluation's: an arm that an unknown condition leaves
cpp_eval_unfaulted(G) :- ( nb_current('$cpp_eval_why', W) -> true ; W = none ), ( nb_current('$cpp_eval_faulted', Q) -> true ; Q = no ), nb_setval('$cpp_eval_why', off),
    ( catch(G, X, ( cpp_eval_why_back(W, Q), throw(X) )) -> cpp_eval_why_back(W, Q) ; cpp_eval_why_back(W, Q), fail ).
cpp_eval_why_back(W, Q) :- nb_setval('$cpp_eval_why', W), nb_setval('$cpp_eval_faulted', Q).
%% A CONSTANT EVALUATION'S CALLS NEST 512 DEEP (1.6.214; clang's -fconstexpr-depth, [implimits]): the program's constexpr recursion of 32 calls and more was no constant,
%% `static assertion expression is not an integral constant expression' of a sum to 40, and a conditional's was tried again at each level, a build with no end; past
%% the limit the whole evaluation is at fault. The library's stays at 32
cpp_eval_depth_ok(D) :- D < 32, !.
cpp_eval_depth_ok(D) :- nb_current('$cpp_in_lib', no), ( D < 512 -> true ; cpp_eval_fault(depth) ).
cpp_eval_call_of(As, F, Params, Ss, Args, V) :- nb_setval('$cpp_eval_cargs', As), cpp_eval_call(F, Params, Ss, Args, V).
%% the frame of a body: its function, the call's written arguments and their values, and the line of the call
cpp_eval_in_frame(F, Ps, Vs0, Env, G) :- findall(V, ( nth0(I, Vs0, V1), ( nth0(I, Ps, P), arg(2, P, PN), memberchk(PN-'$cell'(Id), Env) -> V = '$cellv'(Id) ; V = V1 ) ), Vs), ( nb_current('$cpp_eval_callers', Fs0) -> true ; Fs0 = [] ), ( nb_current('$cpp_eval_line', L0) -> true ; L0 = 0 ), ( nb_current('$cpp_eval_cargs', As) -> true ; As = [] ),
    nb_setval('$cpp_eval_cargs', []), nb_setval('$cpp_eval_callers', [fr(F, Ps, As, Vs, L0)|Fs0]),
    ( catch(G, X, ( cpp_eval_frame_back(Fs0, L0), throw(X) )) -> cpp_eval_frame_back(Fs0, L0) ; cpp_eval_frame_back(Fs0, L0), fail ).
cpp_eval_frame_back(Fs, L) :- nb_setval('$cpp_eval_callers', Fs), nb_setval('$cpp_eval_line', L).
cpp_eval_returned(next, Env, F) :- memberchk('$ret'-RT, Env), \+ RT = base(_, [void]), !, cpp_eval_fault(no_return(F)).   % a body that ends with no value ([stmt.return]/4); a constructor's result is void
cpp_eval_returned(_, _, _).
cpp_eval_leaked(Id) :- ( nb_current('$cpp_eval_heap_at', at(Id, L)) -> true ; L = 0 ), nb_setval('$cpp_eval_line', L), cpp_eval_fault(leak).
cpp_eval_call(F, _, _, _, _) :- nb_current('$cpp_in_lib', no), catch('$cpp_cxfn_bad'(F), _, fail), !, nb_setval('$cpp_cxfn_hit', yes), fail.   % (1.6.214, a function with a fault of its own, cpp_static_assert/4)
cpp_eval_call(F, Params, _, Args, _) :- nb_current('$cpp_in_lib', no), catch('$cpp_cxfn_stat'(F, SL, SK), _, fail), !, cpp_eval_in_frame(F, Params, Args, [], ( nb_setval('$cpp_eval_line', SL), cpp_eval_fault(stat(SK)) )).
%% ... whose arguments are evaluated first ([expr.call]/8; clang's EvaluateArgs before its CheckConstexprFunction): where one reads a value that the evaluation of a
%% potential constant does not see -- a parameter's, a member's -- it says nothing (1.6.264): `constexpr int f(int t) { return g(t); }' over an `int g(int)' was
%% `constexpr function never produces a constant expression', where clang++ builds it
cpp_eval_call(F, _, _, Args, _) :- nb_current('$cpp_eval_potential', yes), ( cpp_eval_nce(F) ; cpp_eval_ncl(F) ), member(A, Args), ( A = '$val'('$unseen'(_)) -> true ; cpp_eval_reads_unseen(F, Args) ), !, fail.
cpp_eval_call(F, Params, Ss, Args, V) :-
    ( cpp_eval_nce(F) -> cpp_eval_fault(nce(F)) ; cpp_eval_ncl(F) -> cpp_eval_fault(nce(F)) ; true ),   % a function of the program's that is not constexpr is no call a constant evaluation makes (0.258, cpp_note_nce/4), noted (1.6.22)
    cpp_fold_depth(D), cpp_eval_depth_ok(D), \+ ( D > 0, nb_current('$cpp_eval_potential', yes) ), D1 is D + 1,   % (a potential constant's evaluation makes no call further, cpp_cxfn_never/7)
    nb_setval('$cpp_fold_depth', D1), ( nb_current('$cpp_eval_line', CL) -> true ; CL = 0 ), ( nb_current('$ccl_cv_ub', none) -> Wt = yes ; Wt = no ),
    (   cpp_eval_bind_params(Params, Args, Env01), ( cpp_eval_ret_type(F, RT) -> ( cpp_eval_ref_type(RT) -> Env0 = ['$retref'-yes, '$ret'-RT|Env01] ; Env0 = ['$ret'-RT|Env01] ) ; Env0 = Env01 ), ( D == 0 -> ( nb_current('$cpp_eval_from', Fr) -> true ; Fr = 0 ), nb_setval('$cpp_eval_steps', Fr), nb_setval('$cpp_eval_heap', []), nb_setval('$cpp_eval_soft', none) ; true ),   % the result type, for a return's conversion (0.258), and a reference's return (0.168), from one look at the item; one budget for the whole fold, a nested constexpr call included; and one heap
        cpp_eval_in_fn(F, cpp_eval_in_frame(F, Params, Args, Env01, ( cpp_eval_body_scope(cpp_eval_stmts(Ss, Env0, _, R)), cpp_eval_returned(R, Env0, F) ))), ( R = ret(V0) -> true ; R == next, V0 = 0 ),   % a void function falls off its end: a constructor, `fill(a, 4, 5)'
        ( D == 0 -> cpp_eval_ended(F) ; true )   % every block the evaluation allocated is freed where it ends ([expr.const]/5.19; 0.257)
    ->  nb_setval('$cpp_fold_depth', D), ( Wt == yes -> ( cpp_eval_params_kept(Params, Args, Env01) -> cpp_eval_ub_frame(F, Params, Args, CL) ; cpp_eval_ub_frame(F, Params, changed, CL) ) ; true ), V = V0
    ;   nb_setval('$cpp_fold_depth', D), ( D == 0, nb_current('$cpp_eval_why', none) -> cpp_eval_soft_first ; true ), fail ).
%% ... an evaluation's end: none that a new-expression was a step of below C++20 is a constant (1.6.214; [expr.const]/5), whose note stands where no other fault does, and first of a constexpr object
cpp_eval_ended(_) :- nb_current('$cpp_eval_soft', why(_, _, _)), !, cpp_eval_soft_first, nb_setval('$cpp_eval_faulted', yes), fail.
cpp_eval_ended(F) :- ( nb_getval('$cpp_eval_heap', [HId-_|_]) -> cpp_cxfn_name([F]), cpp_eval_leaked(HId) ; true ).
%% ... the functions that a constant evaluation's notes name, by their file: the safe part has no word of one (ck_fn_checked/5)
cpp_cxfn_name(Fs) :- ( nb_current('$cpp_cxfn_named', Ns0) -> true ; Ns0 = [] ), ( nb_current('$ccl_src_file', Sf) -> true ; Sf = none ), findall(Sf-F, member(F, Fs), Ns), append(Ns, Ns0, Ns1), nb_setval('$cpp_cxfn_named', Ns1).
cpp_eval_softly(K) :- ( nb_current('$cpp_in_lib', no), nb_current('$cpp_eval_soft', none) -> ( nb_current('$cpp_eval_line', L) -> true ; L = 0 ), ( nb_current('$cpp_eval_callers', Fs) -> true ; Fs = [] ), nb_setval('$cpp_eval_soft', why(K, L, Fs)) ; true ).
cpp_eval_soft_first :- ( nb_current('$cpp_eval_soft', W), W = why(_, _, _), \+ nb_current('$cpp_eval_why', off) -> nb_setval('$cpp_eval_why', W) ; true ).
%% ... a call's arguments as its note writes them, the parameters' values where the step is met: none where the body changed one
cpp_eval_params_kept([], _, _).
cpp_eval_params_kept([P|Ps], [A|As], Env) :- ( ( P = param(_, N) ; P = param(_, N, _) ), memberchk(N-'$cell'(Id), Env) -> cpp_ec_get(Id, V), cpp_eval_value(A, V0), V == V0 ; true ), cpp_eval_params_kept(Ps, As, Env).
cpp_eval_nce(F) :- atom(F), catch('$cpp_nce'(F), _, fail), !.
%% ... a library's, called by the program's expression or by its function (1.6.196, cpp_note_ncl/5)
cpp_eval_ncl(F) :- atom(F), nb_current('$cpp_in_lib', no), catch('$cpp_ncl'(F), _, fail), cpp_eval_prog_frame.
cpp_eval_prog_frame :- ( nb_current('$cpp_eval_callers', [fr(G, _, _, _, _)|_]) -> catch('$cpp_ncew'(G, _, _), _, fail) ; true ), !.
%% A BODY'S FREE NAMES ARE THE FILE'S (0.257; [basic.scope.block], [basic.lookup.unqual]: a function's body sees its own scopes,
%% its class's and its namespaces', never its caller's): the walk's open frames and its own constants ('$ccl_scope',
%% '$cpp_lconsts') are set aside while a body runs, its parameters and locals being cells of its environment, and put back
%% however it ends. They were the walk's: `constexpr int gk() { return K; }' folded to a caller's local `const int K = 5;' --
%% `const int z = gk();' was 5 where the file's K is 1, and 0.256 built it so -- and under a plain `int K' to no constant,
%% a static assertion of the caller's refused. A scope already empty is a body's within the run
cpp_eval_body_scope(G) :- ( nb_current('$ccl_scope', S0) -> true ; S0 = [] ), cpp_lconsts_now(LC0),
    (   S0 == [], LC0 == [] -> call(G)
    ;   nb_setval('$ccl_scope', []), nb_setval('$cpp_lconsts', []),
        (   catch(G, X, ( cpp_eval_scope_back(S0, LC0), throw(X) )) -> cpp_eval_scope_back(S0, LC0) ; cpp_eval_scope_back(S0, LC0), fail ) ).
cpp_eval_scope_back(S0, LC0) :- nb_setval('$ccl_scope', S0), nb_setval('$cpp_lconsts', LC0).
%% THE BODY THE EVALUATOR RUNS, by its function's name ('$cpp_eval_cur', 0.258), put back however the body ends: what a constant
%% evaluation allows may depend on whose body asks (cpp_eval_allocator_body/0)
cpp_eval_in_fn(F, G) :- ( nb_current('$cpp_eval_cur', F0) -> true ; F0 = none ), nb_setval('$cpp_eval_cur', F),
    (   catch(G, X, ( nb_setval('$cpp_eval_cur', F0), throw(X) )) -> nb_setval('$cpp_eval_cur', F0) ; nb_setval('$cpp_eval_cur', F0), fail ).
%% THE CELLS (0.99): every local and every parameter lives in a CELL, a global of its own (`'$cpp_ec:K'`), and the
%% environment maps the name to it (`N-'$cell'(K)`) beside the declared type (`'$t'(N)-T`, for `sizeof(a)'); a reference
%% parameter or local is an ALIAS of an address (`N-'$alias'(Ptr)`). A POINTER is `ptr(cell(K), Path)': the cell and the
%% path into its value -- `[]` the whole, `[2]` an element, `[x]` a member, `[1, y]` nested -- so a store through one,
%% `*p = v', `p[i] = v', `q->x = v', `this->x *= k' in a non-const member function, `a[i] = v' through a callee's pointer
%% parameter, `r += 100' through a reference, writes the cell the pointer names, whichever function holds it. A cell
%% is never freed inside a fold (a fold is small and the store compacts an overwrite), and the counter never restarts.
cpp_ec_new(V, Id) :- ( nb_current('$cpp_ec_n', N) -> true ; N = 0 ), Id is N + 1, nb_setval('$cpp_ec_n', Id), cpp_ec_put(Id, V).
cpp_ec_get(Id, V) :- atom_concat('$cpp_ec:', Id, K), nb_getval(K, V).
cpp_ec_put(Id, V) :- atom_concat('$cpp_ec:', Id, K), nb_setval(K, V).
cpp_ec_str(Id) :- cpp_ec_lit(Id, str).
cpp_ec_lit(Id, Kind) :- atom_concat('$cpp_ecs:', Id, K), once(nb_current(K, V)), ( V == yes -> Kind = str ; V = wide(Kind) ).
cpp_eval_bind_params([], _, []) :- !.
cpp_eval_bind_params(_, [], []) :- !.
cpp_eval_bind_params([param(T, N)|Ps], [A|As], [N-B, '$t'(N)-T|E]) :- !, cpp_eval_bind_one(T, A, B), cpp_eval_bind_params(Ps, As, E).
cpp_eval_bind_params([param(T, N, _)|Ps], [A|As], [N-B, '$t'(N)-T|E]) :- !, cpp_eval_bind_one(T, A, B), cpp_eval_bind_params(Ps, As, E).
cpp_eval_bind_params([_|Ps], [_|As], E) :- cpp_eval_bind_params(Ps, As, E).
cpp_eval_bind_one(T, '$val'(P), '$alias'(P)) :- cpp_eval_ref_type(T), P = ptr(_, _), !.
cpp_eval_bind_one(_, A, '$cell'(Id)) :- cpp_eval_value(A, V), cpp_ec_new(V, Id).
cpp_eval_ref_type(T) :- ( T = ref(_, _) ; T = rref(_, _) ), !.
%% the arguments, by the parameters: a reference parameter takes the ADDRESS of a place, or a fresh cell holding a value
%% that is no place (a temporary bound to a const reference); any other the value
cpp_eval_args([], As, Env, Vs) :- !, cpp_eval_reduce_list(As, Env, Vs).
cpp_eval_args(_, [], _, []) :- !.
cpp_eval_args([param(T, _)|Ps], [A|As], Env, [V|Vs]) :- !, cpp_eval_arg(T, A, Env, V0), cpp_eval_conv_val(T, A, Env, V0, V), cpp_eval_args(Ps, As, Env, Vs).
cpp_eval_args([param(T, _, _)|Ps], [A|As], Env, [V|Vs]) :- !, cpp_eval_arg(T, A, Env, V0), cpp_eval_conv_val(T, A, Env, V0, V), cpp_eval_args(Ps, As, Env, Vs).
cpp_eval_args([_|Ps], [A|As], Env, [V|Vs]) :- cpp_eval_reduce(A, Env, V), cpp_eval_args(Ps, As, Env, Vs).
cpp_eval_arg(T, A, Env, '$val'(P)) :- cpp_eval_ref_type(T), !,
    (   A = init(_), nb_getval('$cpp_in_lib', no), ccl_unref(T, T1), catch(ccl_resolve_type(T1, AT), _, fail), AT = arr(_, _) -> cpp_eval_reduce(compound_lit(AT, A), Env, R), cpp_eval_value(R, V), cpp_ec_new(V, Id), P = ptr(cell(Id), [])   % a braced list for a reference to an array, a constructor's too (1.6.214): `constexpr M m({1, 2});' over `M(const int (&x)[2])' was no constant
    ;   cpp_eval_addr(A, Env, P0) -> P = P0
    ;   A = id(N), cpp_eval_scalar_cell(N, Env, P0) -> P = P0   % the scalar's own cell, one a name (1.6.214): `prx == px' over `constexpr const int &rx = x, *px = &x, *prx = &rx;' was false
    ;   cpp_eval_reduce(A, Env, R), cpp_eval_value(R, V) -> cpp_ec_new(V, Id), P = ptr(cell(Id), [])
    ;   cpp_eval_unseen(A, Env), cpp_eval_unseen_cell(A, Id), P = ptr(cell(Id), []) ).
cpp_eval_arg(_, A, Env, V) :- cpp_eval_reduce(A, Env, V).
%% AN OBJECT THE EVALUATION DOES NOT SEE IS BOUND TO A REFERENCE, AND NEVER READ (0.258; [expr.const]/5.9, P2280's unknown reference): `int x
%% = 2; static_assert(gk3(x) == 1);' over `constexpr int gk3(const int &) { return K; }' is a constant expression, the reference
%% bound and never read -- clang++ takes it, and the evaluator found no address for the caller's plain local, and failed. The cell
%% holds `'$unseen'(E)': a read of it or a store into it fails (cpp_eval_load/2, cpp_eval_store_ptr/2), as clang++ refuses them
cpp_eval_unseen(id(N), Env) :- atom(N), \+ memberchk(N-_, Env), catch(ccl_type_of(id(N), T), _, fail), T \== unknown, \+ catch(ccl_resolve_type(T, fn(_, _, _)), _, fail),
    \+ ( catch(cpp_eval_reduce(id(N), Env, R), _, fail), R \== id(N), cpp_eval_value(R, _) ).   % AN OBJECT WHOSE VALUE THE EVALUATOR KNOWS IS SEEN: a constexpr local's, a constant's -- its address a cell of that value, as before 0.258 (`none.has_value()' over `constexpr OptBool none' read an unseen object, and std::is_within_lifetime answered false)
cpp_eval_unseen_cell(id(N), Id) :- atom_concat('$cpp_unseen:', N, K), ( nb_current(K, Id0), catch(cpp_ec_get(Id0, '$unseen'(_)), _, fail) -> Id = Id0 ; cpp_ec_new('$unseen'(id(N)), Id), nb_setval(K, Id) ).   % one cell a name: `&x == &x' holds
%% ... A STATIC ARRAY WHOSE ITEMS ARE NO CONSTANTS IS ITS ADDRESS STILL (1.6.214; [expr.const]/5.9): `static int a[3]; constexpr S s(a, 3);' over a
%% constexpr constructor of a pointer and a count, `S u(a + 1, 2)' and `S t(&a[1], 2)' were made at run time, and `static_assert(s.n == 3)' refused
cpp_eval_unseen_array(N, Env, Id) :- atom(N), \+ memberchk(N-_, Env), catch(ccl_declared(N, T), _, fail), nonvar(T), catch(ccl_resolve_type(T, arr(_, _)), _, fail), cpp_eval_unseen_cell(id(N), Id).
cpp_eval_budgeted(K, G) :- nb_setval('$cpp_eval_budget', K), ( catch(G, X, ( nb_setval('$cpp_eval_budget', 200000), throw(X) )) -> nb_setval('$cpp_eval_budget', 200000) ; nb_setval('$cpp_eval_budget', 200000), fail ).   % (1.6.218)
cpp_eval_step :- ( nb_current('$cpp_eval_steps', K) -> true ; K = 0 ), ( nb_current('$cpp_eval_budget', Bu) -> true ; Bu = 200000 ), K < Bu, K1 is K + 1, nb_setval('$cpp_eval_steps', K1).   % unset where the evaluator is entered below 0.72's road (a fold's depth above 0): the count starts here
%% the statements of a block: the outcome is `next' (fell through), `ret(V)', `break' or `continue'
cpp_eval_stmts([], Env, Env, next).
cpp_eval_stmts(['$splice'(Ss1)|Ss], Env0, Env, R) :- !, append(Ss1, Ss, Ss2), cpp_eval_stmts(Ss2, Env0, Env, R).   % A SPLICE'S STATEMENTS ARE ITS BLOCK'S (0.257), as the lowering runs them (ir_stmt_/1): a `defer' among them is the block's
cpp_eval_stmts([defer(_, _, D)|Ss], Env0, Env, R) :- !, cpp_eval_stmts(Ss, Env0, Env, R), cpp_eval_block(D, Env, _, next).   % A DEFER RUNS WHERE ITS BLOCK ENDS (0.257), after what follows it however that ends -- a return's value taken first: a local's destructor, `Der d;''s
cpp_eval_stmts([S|Ss], Env0, Env, R) :- cpp_eval_step, cpp_eval_at(S), ( nb_current('$cpp_eval_potential', yes) -> ( cpp_eval_stmt(S, Env0, Env1, R1) -> true ; cpp_eval_passed(S, Env0, Env1), R1 = next ) ; cpp_eval_stmt(S, Env0, Env1, R1) ), ( R1 == next -> cpp_eval_stmts(Ss, Env1, Env, R) ; Env = Env1, R = R1 ).
cpp_eval_block(block(Ss), Env0, Env, R) :- length(Env0, N0), cpp_eval_stmts(Ss, Env0, Env1, R), length(Env1, N1), K is N1 - N0, cpp_eval_drop(K, Env1, Env).   % the block's own locals are at the front: dropped, the outer ones keep their values
cpp_eval_block(S, Env0, Env, R) :- S \= block(_), cpp_eval_stmts([S], Env0, Env, R).
cpp_eval_drop(0, E, E) :- !.
cpp_eval_drop(K, [_|E0], E) :- K1 is K - 1, cpp_eval_drop(K1, E0, E).
%% A STATEMENT THAT READS A PARAMETER, WHERE NO CALL IS SEEN, IS PASSED (1.6.276, as clang's checkingPotentialConstantExpression keeps on): `constexpr int f(int t) { int k = t; return g(2); }' is never a constant,
%% whatever t is, and had no word. A declaration, its constructor's call and a plain assignment are passed so; what they give has a value that is not seen, and a later read of it stops the evaluation with no word
cpp_eval_passed(S, Env0, Env) :- ( nb_current('$cpp_eval_why', Y) -> Y == none ; true ), ( S = declaration(_, _, _, Vs), is_list(Vs) ; S = expr(_, assign('=', _, _)) ; S = expr(_, call(id(_), [addr(id(_))|_])) ), !, cpp_eval_unseen_in(S), cpp_eval_passed_names(S, Ns),
    ( nb_current('$cpp_eval_passed', Ns0) -> true ; Ns0 = [] ), append(Ns, Ns0, Ns1), nb_setval('$cpp_eval_passed', Ns1), ( S = expr(_, E9) -> Env = Env0, cpp_eval_passed_objs(Ns, Env0), ( E9 = assign('=', P9, _), \+ P9 = id(_), cpp_eval_unfaulted(cpp_eval_store(P9, '$unseen'(param), Env0, _)) -> true ; true ) ; cpp_eval_passed_vars(Vs, Env0, Env) ).   % (a member's value too, which the constructor's later initializers read, 1.6.300: `constexpr A(int i) : v(i), w(v ? v : throw 1) {}' was refused)
cpp_eval_unseen_in(S) :- ( nb_current('$cpp_eval_callers', [fr(_, Ps, _, _, _)|_]) -> true ; Ps = [] ), ( nb_current('$cpp_eval_passed', Ns0) -> true ; Ns0 = [] ), ck_sub_term(X, S), nonvar(X), X = id(N1), ( memberchk(N1, Ns0) -> true ; member(P, Ps), arg(2, P, N2), N2 == N1 ), !.
cpp_eval_passed_objs([], _).
cpp_eval_passed_objs([N|Ns], Env) :- ( N \== this, memberchk(N-'$cell'(Id), Env) -> cpp_ec_put(Id, '$unseen'(param)) ; true ), cpp_eval_passed_objs(Ns, Env).
cpp_eval_passed_names(declaration(_, _, _, Vs), Ns) :- !, findall(N, ( member(var(N, _, _), Vs), atom(N) ), Ns).
cpp_eval_passed_names(expr(_, E), Ns) :- findall(N, ( ck_sub_term(X, E), nonvar(X), X = id(N), atom(N) ), Ns).
cpp_eval_passed_vars([], Env, Env).
cpp_eval_passed_vars([V|Vs], Env0, Env) :- ( V = var(N, _, _), atom(N) -> cpp_ec_new('$unseen'(param), Id), Env1 = [N-'$cell'(Id)|Env0] ; Env1 = Env0 ), cpp_eval_passed_vars(Vs, Env1, Env).
cpp_eval_stmt(block(Ss), Env0, Env, R) :- !, cpp_eval_block(block(Ss), Env0, Env, R).
cpp_eval_stmt('$splice'(Ss), Env0, Env, R) :- !, cpp_eval_stmts(Ss, Env0, Env, R).
cpp_eval_stmt(empty, Env, Env, next) :- !.
cpp_eval_stmt('$value'(E), Env, Env, ret(V)) :- !, cpp_eval_expr(E, Env, V).   % a statement expression's last expression (0.257)
cpp_eval_stmt(declare(_, _), Env, Env, next) :- !.   % a type a body declares, a local struct's (0.201): its tag is in the table, no effect
cpp_eval_stmt(eh_cleanup(_, _), Env, Env, next) :- !.   % a constructor's cleanup of what it built (0.201): run only while an exception unwinds, which a constant evaluation never does
cpp_eval_stmt(eh_drop(_, _), Env, Env, next) :- !.   % ... and a statement's temporary's (1.6.196): `R(x).v();' over a constexpr destructor was no constant
cpp_eval_stmt(try(_, B, _), Env0, Env, R) :- !, cpp_eval_block(B, Env0, Env, R).   % A TRY BLOCK (C++20's P1002; 0.257): its block runs, and a handler never does -- a throw is no step the evaluator takes (C++26's P3068 is not done), so a throw in the block fails the evaluation
cpp_eval_stmt(static_assert(_, _, _), Env, Env, next) :- !.
cpp_eval_stmt(using(_, _), Env, Env, next) :- !.   % A USING-DECLARATION OR -DIRECTIVE IN A BODY (1.6.21) names, and does nothing: libc++ 23's __split_buffer swaps by `using std::swap; swap(__begin_, __begin);', and every push_back that grows a vector was no constant (as the check's and the lowering's using(_, _))
cpp_eval_stmt(assume(_, _), Env, Env, next) :- !.
cpp_eval_stmt(declaration(_, _, _, Vars), Env0, Env, next) :- !, cpp_eval_decls(Vars, Env0, Env).
cpp_eval_stmt(expr(_, bind_ref(P, E)), Env, Env, next) :- !, cpp_eval_arg(ref([], none), E, Env, '$val'(A)), cpp_eval_store(P, A, Env, _).   % A REFERENCE MEMBER BOUND in a constructor (0.257): its slot holds the referent's address, as the lowering binds it (ir_bind_ref/2) -- std::vector's `__destroy_vector(vector &__vec) : __vec_(__vec)'
cpp_eval_stmt(expr(L, born(P, E)), Env0, Env, R) :- !, cpp_eval_stmt(expr(L, assign('=', P, E)), Env0, Env, R).   % an object's birth (1.6.196)
cpp_eval_stmt(expr(_, E), Env0, Env, next) :- !, cpp_eval_effect(E, Env0, Env, _).
cpp_eval_stmt(return(_, E), Env, Env, ret(V)) :- memberchk('$retref'-yes, Env), !, cpp_eval_arg(ref([], none), E, Env, '$val'(V0)), cpp_eval_conv_ret(Env, E, V0, V).   % a reference's return: the place (0.168)
cpp_eval_stmt(return(_, E), Env, Env, ret(V)) :- !, cpp_eval_expr(E, Env, V0), cpp_eval_conv_ret(Env, E, V0, V).
cpp_eval_stmt(return(_), Env, Env, ret(0)) :- !.
cpp_eval_stmt(break(_), Env, Env, break) :- !.
cpp_eval_stmt(goto(_, _), Env, Env, _) :- !, cpp_eval_fault(trap(goto)).   % A GOTO REACHED is no constant expression ([expr.const]/5; 1.6.294), a label passed is its statement: `constexpr int k = f();' over one built at C++23 with no word
cpp_eval_stmt(label(_, _, S), Env0, Env, R) :- !, cpp_eval_stmt(S, Env0, Env, R).
cpp_eval_stmt(continue(_), Env, Env, continue) :- !.
cpp_eval_stmt(if(_, C, T, E), Env0, Env, R) :- !, cpp_eval_effect(C, Env0, Env1, CV),
    ( \+ cpp_eval_false(CV) -> cpp_eval_block(T, Env1, Env, R) ; ( E == none ; E == empty ) -> Env = Env1, R = next ; cpp_eval_block(E, Env1, Env, R) ).
cpp_eval_stmt(if_constexpr(L, C, T, E), Env0, Env, R) :- !, cpp_eval_stmt(if(L, C, T, E), Env0, Env, R).
cpp_eval_stmt(ifce(_, CT, _), Env0, Env, R) :- !, cpp_eval_block(CT, Env0, Env, R).   % constant evaluation takes `if consteval''s own branch (0.108)
cpp_eval_stmt(while(_, C, S), Env0, Env, R) :- !, cpp_eval_while(C, S, Env0, Env, R).
cpp_eval_stmt(do(_, S, C), Env0, Env, R) :- !, cpp_eval_do(C, S, Env0, Env, R).
cpp_eval_stmt(for(_, Init, C, Step, S), Env0, Env, R) :- !, length(Env0, N0),
    ( Init == none -> Env1 = Env0 ; cpp_eval_effect(Init, Env0, Env1, _) ),   % an expression, `for (i = 0; ...)' (1.6.196): none was a constant, a declaration being its block's before (cpp_stmt_)
    cpp_eval_for(C, Step, S, Env1, Env2, R), length(Env2, N2), K is N2 - N0, cpp_eval_drop(K, Env2, Env).
cpp_eval_stmt(switch(_, E, S), Env0, Env, R) :- !, cpp_eval_effect(E, Env0, Env1, V),
    ( S = block(Is) -> true ; Is = [S] ), cpp_eval_switch_flat(Is, Flat), cpp_eval_nested_hit(Is, Env1, V, Hit),
    (   append(_, [label(C)|Rest], Flat), C \== default, cpp_eval_case(C, Env1, V) -> true
    ;   append(_, [label(default)|Rest], Flat) -> true
    ;   Rest = [] ),
    length(Env1, N0), ( Hit \== none -> cpp_eval_enter(Is, Hit, Env1, Env2, R1) ; cpp_eval_switch_run(Rest, Env1, Env2, R1) ), length(Env2, N2), K is N2 - N0, cpp_eval_drop(K, Env2, Env),
    ( R1 == break -> R = next ; R = R1 ).
cpp_eval_stmt(case(_, _, S), Env0, Env, R) :- !, cpp_eval_stmt(S, Env0, Env, R).   % a nested label that the evaluation passes (1.6.196)
cpp_eval_stmt(default(_, S), Env0, Env, R) :- !, cpp_eval_stmt(S, Env0, Env, R).
cpp_eval_stmt(for_each(_, var(N, _, _), Range, S), Env0, Env, R) :- !, cpp_eval_place(Range, Env0, arr(L)), cpp_eval_foreach(L, N, S, Env0, Env, R).
%% A LOOP THAT CHANGES NOTHING AND WHOSE CONDITION HOLDS NEVER ENDS (1.6.291; clang's step limit): `while (true) ;' and `for (;;) ;' in a constant evaluation
cpp_eval_endless(C, Step, S) :- cpp_eval_prog_frame, Step == none, cpp_eval_idle(S), ( C == none -> true ; \+ cpp_eval_side_effects(C), \+ ( ck_sub_term(X, C), compound(X), functor(X, call, _) ) ), cpp_eval_fault(steps).
cpp_eval_idle(S) :- ( S == none ; S == empty ; S = expr(_, none) ; S = expr(_, int(_)) ; S = block(Ss), is_list(Ss), \+ ( member(S1, Ss), \+ cpp_eval_idle(S1) ) ), !.
cpp_eval_while(C, S, Env0, _, _) :- cpp_eval_idle(S), cpp_eval_prog_frame, ( C == none -> true ; \+ cpp_eval_side_effects(C), cpp_eval_effect(C, Env0, _, CV), \+ cpp_eval_false(CV) ), cpp_eval_endless(C, none, S).
cpp_eval_while(C, S, Env0, Env, R) :- cpp_eval_step,
    ( C == none -> CV = 1 ; cpp_eval_effect(C, Env0, Env1, CV) ), ( C == none -> Env1 = Env0 ; true ),
    (   cpp_eval_false(CV) -> Env = Env1, R = next
    ;   cpp_eval_block(S, Env1, Env2, R1),
        ( R1 = ret(_) -> Env = Env2, R = R1 ; R1 == break -> Env = Env2, R = next ; cpp_eval_while(C, S, Env2, Env, R) ) ).
cpp_eval_do(C, S, Env0, Env, R) :- cpp_eval_step, cpp_eval_block(S, Env0, Env1, R1),
    (   R1 = ret(_) -> Env = Env1, R = R1 ; R1 == break -> Env = Env1, R = next
    ;   cpp_eval_effect(C, Env1, Env2, CV), ( cpp_eval_false(CV) -> Env = Env2, R = next ; cpp_eval_do(C, S, Env2, Env, R) ) ).
cpp_eval_for(C, Step, S, Env0, _, _) :- Step == none, cpp_eval_idle(S), cpp_eval_prog_frame, ( C == none -> true ; \+ cpp_eval_side_effects(C), cpp_eval_effect(C, Env0, _, CV), \+ cpp_eval_false(CV) ), cpp_eval_endless(C, Step, S).
cpp_eval_for(C, Step, S, Env0, Env, R) :- cpp_eval_step,
    ( C == none -> Env1 = Env0, CV = 1 ; cpp_eval_effect(C, Env0, Env1, CV) ),
    (   cpp_eval_false(CV) -> Env = Env1, R = next
    ;   cpp_eval_block(S, Env1, Env2, R1),
        (   R1 = ret(_) -> Env = Env2, R = R1 ; R1 == break -> Env = Env2, R = next
        ;   ( Step == none -> Env3 = Env2 ; cpp_eval_effect(Step, Env2, Env3, _) ), cpp_eval_for(C, Step, S, Env3, Env, R) ) ).
cpp_eval_decls([], Env, Env).
cpp_eval_decls([var(N, T, Init)|Vs], Env0, Env) :- atom(N), cpp_eval_ref_type(T), !,                          % a reference: an alias of the place it binds (0.99)
    ( Init = init([item([], E)]) -> true ; E = Init ), cpp_eval_arg(T, E, Env0, '$val'(P0)), cpp_eval_conv_ptr(T, E, Env0, P0, P), cpp_eval_decls(Vs, [N-'$alias'(P), '$t'(N)-T|Env0], Env).
cpp_eval_decls([var(N, T, Init)|Vs], Env0, Env) :- atom(N), cpp_eval_agg_kind(T, _), !, cpp_eval_init(T, Init, Env0, Env1, V),   % an array or a struct: a value (0.97)
    cpp_ec_new(V, Id), cpp_eval_decls(Vs, [N-'$cell'(Id), '$t'(N)-T|Env1], Env).
cpp_eval_decls([var(N, T, Init)|Vs], Env0, Env) :- atom(N), \+ ccl_resolve_type(T, arr(_, _)), \+ T = fn(_, _, _),
    ( Init == none -> cpp_eval_unwritten(N, V) ; Init = init([item([], E)]) -> cpp_eval_effect(E, Env0, Env1, V0), cpp_eval_conv_ptr(T, E, Env0, V0, V) ; Init = init([]) -> V = 0 ; Init \= init(_), cpp_eval_effect(Init, Env0, Env1, V0), cpp_eval_conv_ptr(T, Init, Env0, V0, V) ),
    ( var(Env1) -> Env1 = Env0 ; true ), cpp_ec_new(V, Id), cpp_eval_decls(Vs, [N-'$cell'(Id), '$t'(N)-T|Env1], Env).
%% A SCALAR WITH NO INITIALIZER HOLDS NO VALUE (1.6.196; [basic.indet]/2): a read of it is no constant expression, where it was 0 with no word
cpp_eval_unwritten(N, V) :- ( sub_atom(N, 0, 1, _, '$') -> V = 0 ; ( nb_current('$cpp_eval_line', L) -> true ; L = 0 ), V = '$undef'(N, L) ).
%% an expression with its effects: the assignments and the increments change the environment, the rest folds
cpp_eval_effect(assign('=', P, E), Env0, Env, V) :- cpp_eval_placeish(P), !, cpp_eval_effect(E, Env0, Env1, V0), cpp_eval_place_conv(P, E, Env1, Env0, V0, V), cpp_eval_store(P, V, Env1, Env).
cpp_eval_effect(assign(Op, P0, E), Env0, Env, V) :- cpp_eval_placeish(P0), atom_concat(BinOp, '=', Op), !, cpp_eval_effect(E, Env0, Env1, RV), ( cpp_eval_moves(P0) -> cpp_eval_once(P0, Env1, P) ; P = P0 ), cpp_eval_place(P, Env1, LV), cpp_eval_binop(BinOp, P, LV, E, RV, Env1, V0), cpp_eval_place_conv(P, E, Env1, Env0, V0, V), cpp_eval_store(P, V, Env1, Env).
cpp_eval_effect(S, Env0, Env, V) :- ( S = preinc(P), S1 = preinc(P1) ; S = predec(P), S1 = predec(P1) ; S = postinc(P), S1 = postinc(P1) ; S = postdec(P), S1 = postdec(P1) ), cpp_eval_placeish(P), cpp_eval_moves(P), !, cpp_eval_once(P, Env0, P1), cpp_eval_effect(S1, Env0, Env, V).
cpp_eval_effect(preinc(P), Env0, Env, V) :- cpp_eval_placeish(P), !, cpp_eval_place(P, Env0, V0), cpp_eval_add(V0, 1, V1), cpp_eval_stepped(P, Env0, V1, V), cpp_eval_store(P, V, Env0, Env).
cpp_eval_effect(predec(P), Env0, Env, V) :- cpp_eval_placeish(P), !, cpp_eval_place(P, Env0, V0), cpp_eval_add(V0, -1, V1), cpp_eval_stepped(P, Env0, V1, V), cpp_eval_store(P, V, Env0, Env).
cpp_eval_effect(postinc(P), Env0, Env, V) :- cpp_eval_placeish(P), !, cpp_eval_place(P, Env0, V), cpp_eval_add(V, 1, V1), cpp_eval_stepped(P, Env0, V1, V2), cpp_eval_store(P, V2, Env0, Env).
cpp_eval_effect(postdec(P), Env0, Env, V) :- cpp_eval_placeish(P), !, cpp_eval_place(P, Env0, V), cpp_eval_add(V, -1, V1), cpp_eval_stepped(P, Env0, V1, V2), cpp_eval_store(P, V2, Env0, Env).
cpp_eval_effect(comma(A, B), Env0, Env, V) :- !, cpp_eval_effect(A, Env0, Env1, _), cpp_eval_effect(B, Env1, Env, V).
cpp_eval_effect(stmt_expr(block(Ss)), Env, Env, 0) :- \+ append(_, [expr(_, _)], Ss), !, cpp_eval_stmts(Ss, Env, _, next).   % a for's init or step whose temporaries end with it (cpp_temps_around/5; 1.6.196)
cpp_eval_effect(cond(C, A, B), Env0, Env, V) :- !, cpp_eval_effect(C, Env0, Env1, CV), ( \+ cpp_eval_false(CV) -> cpp_eval_effect(A, Env1, Env, V) ; cpp_eval_effect(B, Env1, Env, V) ).
cpp_eval_effect(bin('&&', A, B), Env0, Env, V) :- !, cpp_eval_effect(A, Env0, Env1, AV), ( cpp_eval_false(AV) -> Env = Env1, V = 0 ; cpp_eval_effect(B, Env1, Env, BV), ( cpp_eval_false(BV) -> V = 0 ; V = 1 ) ).
cpp_eval_effect(bin('||', A, B), Env0, Env, V) :- !, cpp_eval_effect(A, Env0, Env1, AV), ( \+ cpp_eval_false(AV) -> Env = Env1, V = 1 ; cpp_eval_effect(B, Env1, Env, BV), ( cpp_eval_false(BV) -> V = 0 ; V = 1 ) ).
cpp_eval_effect(bin(Op, A, B), Env0, Env, V) :- cpp_eval_side_effects(A), !, cpp_eval_effect(A, Env0, Env1, AV), cpp_eval_effect(B, Env1, Env, BV), cpp_eval_values_op(Op, A, AV, B, BV, Env, V).   % an increment inside an operand, `n-- > 1': its effect is kept
cpp_eval_effect(bin(Op, A, B), Env0, Env, V) :- cpp_eval_side_effects(B), !, cpp_eval_effect(A, Env0, Env1, AV), cpp_eval_effect(B, Env1, Env, BV), cpp_eval_values_op(Op, A, AV, B, BV, Env, V).
cpp_eval_effect(cast(T, E), Env0, Env, V) :- cpp_eval_side_effects(E), !, cpp_eval_effect(E, Env0, Env, V0), ( T = base(_, [void]) -> V = V0 ; cpp_eval_conv_ptr(T, E, Env0, V0, V) ).   % ... of the cast's type (1.6.196): `(unsigned char)(x += 300)' was the whole value
cpp_eval_effect(E, Env, Env, V) :- cpp_eval_expr(E, Env, V).
%% ... A PLACE WHOSE EVALUATION DOES SOMETHING IS EVALUATED ONCE ([expr.ass]/7; 1.6.300): `a[i++] += x' and `a[next(n)]++' found the element twice, for the read and for the write, and wrote another than the run time's, with no word
cpp_eval_moves(P) :- ( compound(P), functor(P, F, _), memberchk(F, [cond, comma, preinc, predec, assign, call]) -> true ; cpp_eval_side_effects(P) -> true ; ck_sub_term(X, P), compound(X), X = call(_, _) ), P \= '$at'(_, _), !.
cpp_eval_once(P, Env, '$at'(A, T)) :- cpp_eval_addr(P, Env, A), !, ( cpp_eval_type_of(P, Env, T0) -> T = T0 ; T = none ).
%% A STORED VALUE IS OF ITS PLACE'S TYPE, A STEP'S AND A BIT-FIELD'S TOO (1.6.196; [expr.pre.incr]/1, [class.bit]/1): `v--' over an unsigned 0 kept -1,
%% `s++' over a signed char 127 kept 128, and `v.a = 9' over `unsigned a : 3' was 9 in a constant and 1 at run time
cpp_eval_stepped(_, _, V, V) :- integer(V), V >= 0, V < 2, !.
cpp_eval_stepped(P, Env, V0, V) :- ( cpp_eval_scalar(V0), cpp_eval_type_of(P, Env, PT), cpp_eval_shape_of(PT, Bits, true), Bits >= 32, ccl_w_wrap(V0, Bits, true, W), W \== V0 -> cpp_eval_store(P, W, Env, _), cpp_eval_fault(overflow(V0, PT)) ; cpp_eval_scalar(V0) -> cpp_eval_ub_step(P, Env, V0), cpp_eval_place_conv(P, P, Env, Env, V0, V) ; V = V0 ).
%% ... and one past a signed type's end is an undefined step ([expr.pre.incr]/1, [expr.pre]/4; cpp_ub_watched/4)
cpp_eval_ub_step(P, Env, V) :- ( nb_current('$ccl_cv_ub', none), integer(V), cpp_eval_type_of(P, Env, T0), cpp_eval_unref(T0, T1), catch(ccl_resolve_type(T1, base(_, S)), _, fail), T = base([], S), catch(ccl_is_integer(T), _, fail), \+ ccl_cv_unsigned(T), catch(ccl_size_of(T, Sz), _, fail), Sz >= 4, ccl_w_cast(T, V, V1), V1 \== V -> ccl_cv_ub(range(V, T)) ; true ).
cpp_eval_place_conv(P, E, Env, Env0, V0, V) :- ( cpp_eval_type_of(P, Env, PT) -> cpp_eval_conv_ptr(PT, E, Env0, V0, V1) ; V1 = V0 ), ( cpp_eval_scalar(V1), cpp_eval_bit_place(P, Env, MT, W) -> cpp_eval_bits(MT, W, V1, V) ; V = V1 ).
cpp_eval_bit_place(P, Env, MT, W) :- ( P = member(E, F) -> cpp_eval_type_of(E, Env, T0), cpp_eval_unref(T0, T) ; P = arrow(E, F), cpp_eval_type_of(E, Env, T0), ccl_resolve_type(T0, ptr(_, T)) ), cpp_eval_agg_kind(T, K), arg(1, K, Ms), is_list(Ms), memberchk(member(MT, F, W), Ms), W \== none, !.
cpp_eval_bits(MT, W, V0, V) :- cpp_eval_scalar(V0), catch(ccl_const_eval(W, N), _, fail), integer(N), catch(ccl_resolve_type(MT, RT), _, fail), ccl_cast_shape(RT, Bs, Sg), !, ( Sg == bool -> ccl_w_wrap(V0, 1, bool, V) ; N >= Bs -> V = V0 ; ccl_w_wrap(V0, N, Sg, V) ).
cpp_eval_bits(_, _, V, V).
%% an operation over two values that the operands' effects gave, of the operands' types
cpp_eval_values_op(Op, A, AV, B, BV, Env, V) :- cpp_eval_lit(AV, A1), cpp_eval_lit(BV, B1), cpp_eval_bin(Op, A, A1, B, B1, Env, R), cpp_eval_value(R, V).
cpp_eval_side_effects(E) :- compound(E), ( E = assign(_, _, _) ; E = preinc(_) ; E = predec(_) ; E = postinc(_) ; E = postdec(_) ), !.
cpp_eval_side_effects(E) :- compound(E), \+ cpp_eval_inert(E), E =.. [_|As], member(A, As), cpp_eval_side_effects(A), !.
cpp_eval_inert(str(_)).  cpp_eval_inert(u8str(_)).   % a literal, a name or a value holds no effect, and a string's codes were walked a code at a time (0.165)
cpp_eval_inert(int(_)).
cpp_eval_inert(id(_)).
%% ... A TEMPORARY MADE MEMBER BY MEMBER WRITES ITS OWN OBJECT ALONE (1.6.214): `V{1}.cmp(V{2}).v' over a class with a default member initializer and a result of
%% class type was no constant, `static assertion expression is not an integral constant expression'
cpp_eval_inert(stmt_expr(block([declaration(_, _, _, [var(N, _, none)])|Ss]))) :- atom(N), sub_atom(N, 0, _, _, '$tmp'), \+ ( member(S, Ss), \+ cpp_eval_own_write(S, N) ).
cpp_eval_inert('$val'(_)).
cpp_eval_own_write(expr(_, assign('=', member(id(N0), F), V)), N) :- N0 == N, atom(F), !, \+ cpp_eval_side_effects(V).
cpp_eval_own_write(expr(_, E), _) :- \+ cpp_eval_side_effects(E).
%% THE VALUES (0.98): an integer, `big(A)', `arr(L)', `obj(Ps)', and a POINTER `ptr(Base, Off)' -- its base an `arr(L)' (a string
%% literal's codes with their zero, an array named, a pointer's own) or an `obj(Ps)' (`&q', `this') -- a COPY read through
%% and never written: `s[n]', `*s', `s++', `p - s', `p->x', a pointer compared with another, where a store through one
%% FAILS and the call stays a call. An expression is REDUCED bottom up over the environment (`cpp_eval_reduce': a name
%% to its value, a place to what it holds, a string literal to a pointer, a call of a constexpr function to its answer,
%% pointer arithmetic to a pointer, everything else rebuilt) into a term whose leaves are `int(V)' and `'$val'(Agg)', and
%% what is left -- the scalar arithmetic -- is the one evaluator's (`cpp_eval_value' through cpp_const_value).
cpp_eval_expr(E, Env, V) :- cpp_eval_reduce(E, Env, R), cpp_eval_value(R, V).
cpp_eval_value('$val'(V), V) :- !.
cpp_eval_value(int(V), V) :- !.
cpp_eval_value(nullptr, 0) :- !.   % a null pointer: the null `this' a static member function is called with (0.112), `p != nullptr'
cpp_eval_value(R, V) :- cpp_const_value(R, V), !.
cpp_eval_value(R, flt(K, X)) :- cpp_eval_fconst(R, K, X), !.   % a floating constant, its kind's value (0.258, cpp_eval_fbin/4)
cpp_eval_value(R, _) :- cpp_eval_open_read(R, N), ( N = call(F) -> cpp_eval_fault(nce(F)) ; cpp_eval_fault(nonconst(N)) ).   % a read of an object that is not const (1.6.196), below
%% A READ OF THE PROGRAM'S OBJECT OF ARITHMETIC TYPE THAT IS NOT CONST ([expr.const]/5.9), an operand of the operations that the value needs
cpp_eval_open_read(E, _) :- \+ compound(E), !, fail.
cpp_eval_open_read(id(N), N) :- atom(N), nb_current('$cpp_in_lib', no), \+ sub_atom(N, 0, 1, _, '$'), \+ ccl_enum_value(N, _), catch(ccl_declared(N, T), _, fail), T = base(Q, S), \+ memberchk(const, Q), \+ memberchk(constexpr, Q), \+ S = [auto], catch(cpp_dyn_scalar_type(T), _, fail), ( ccl_is_integer(T) ; ccl_is_float(T) ), !.
cpp_eval_open_read(id(N), N) :- !, atom(N), nb_current('$cpp_in_lib', no), catch(ccl_declared(N, T), _, fail), T = base(Q, _), memberchk(const, Q), catch(ccl_is_integer(T), _, fail), nb_current('$ccl_src_file', F), nb_current('$cpp_line', L), integer(L), catch(ccl_nc(id(N), F, L, [n(_, _, W)|_]), _, fail), W = ['function parameter \''|_].   % a const parameter, whose value no evaluation knows (1.6.196)
cpp_eval_open_read(call(G, As), N) :- ( G = id(F) ; G = '$val'(fn(F)) ), atom(F), nb_current('$cpp_in_lib', no), ( catch(ccl_gdeclared(F, fn(_, Gs, _)), _, fail) -> true ; Gs = [] ),   % its arguments first (1.6.264; [expr.call]/8)
    nth0(I, As, A), \+ ( nth0(I, Gs, P), arg(1, P, T), cpp_eval_ref_type(T) ), cpp_eval_open_read(A, N), !.
cpp_eval_open_read(call(G, As), call(F)) :- !, ( G = id(F) ; G = '$val'(fn(F)) ), !, atom(F), \+ cpp_eval_reads_unseen(F, As), nb_current('$cpp_in_lib', no), cpp_eval_prog_frame, \+ sub_atom(F, 0, _, _, '__'), \+ '$cpp_biname'(F), \+ cpp_eval_fn(F, _, _), catch(ccl_gdeclared(F, fn(_, _, _)), _, fail), !.   % a function that the program calls and no text defines, the C library's `std::sqrt(4.0)' among them
cpp_eval_open_read(bin(Op, A, B), N) :- !, ( cpp_eval_open_read(A, N) -> true ; \+ memberchk(Op, ['&&', '||']), cpp_eval_open_read(B, N) ).
cpp_eval_open_read(cast(T, E), N) :- !, \+ cpp_eval_ref_type(T), \+ T = base(_, [void]), cpp_eval_open_read(E, N).
cpp_eval_open_read(ccast(_, T, E), N) :- !, \+ cpp_eval_ref_type(T), \+ T = base(_, [void]), cpp_eval_open_read(E, N).
cpp_eval_open_read(E, N) :- ( E = neg(A) ; E = bitnot(A) ; E = not(A) ; E = pos(A) ; E = cond(A, _, _) ), !, cpp_eval_open_read(A, N).
%% an argument of a call in a potential constant's evaluation that reads what it does not see: a parameter's value, or a member's, handed by value; a reference binds the place
cpp_eval_reads_unseen(_, As) :- nb_current('$cpp_eval_potential', yes), nb_current('$cpp_eval_passed', [N0|Ns]), ck_sub_term(X, As), nonvar(X), X = id(N), memberchk(N, [N0|Ns]), !.
cpp_eval_reads_unseen(F, As) :- nb_current('$cpp_eval_potential', yes), nb_current('$cpp_eval_callers', [fr(_, Ps, _, _, _)|_]), findall(N, ( member(P, Ps), arg(2, P, N), atom(N) ), Ns0), Ns = [this|Ns0], ( catch(ccl_gdeclared(F, fn(_, Gs, _)), _, fail) -> true ; Gs = [] ),
    nth0(I, As, A), \+ ( nth0(I, Gs, G), arg(1, G, T), cpp_eval_ref_type(T), functor(A, K, _), memberchk(K, [id, member, arrow, index, deref]) ), cpp_eval_reads(A, Ns), !.
cpp_eval_reads(A, _) :- \+ compound(A), !, fail.
cpp_eval_reads(id(N), Ns) :- !, memberchk(N, Ns).
cpp_eval_reads(addr(_), _) :- !, fail.
cpp_eval_reads(A, Ns) :- functor(A, K, _), \+ memberchk(K, [sizeof, sizeof_type, '$val']), arg(_, A, X), cpp_eval_reads_arg(X, Ns), !.
cpp_eval_reads_arg(X, Ns) :- is_list(X), !, member(Y, X), cpp_eval_reads(Y, Ns).
cpp_eval_reads_arg(X, Ns) :- cpp_eval_reads(X, Ns).
cpp_eval_lit(V, int(V)) :- cpp_eval_scalar(V), !.
cpp_eval_lit(V, '$val'(V)).
cpp_eval_reduce(nullptr, _, int(0)) :- !.   % THE NULL POINTER IS 0 (0.257), as cpp_eval_value/2 reads it: a null dynamic_cast compared with `nullptr' was no constant
cpp_eval_reduce(E, _, E) :- \+ compound(E), !.
cpp_eval_reduce(int(N), _, int(N)) :- !.
cpp_eval_reduce('$val'(V), _, '$val'(V)) :- !.
cpp_eval_reduce(id(G), _, R) :- atom(G), atom_concat('$glob.', N, G), !, cpp_eval_reduce(id(N), [], R).   % `::tab' beside a parameter tab: the object that the reference of the unit's own names, no parameter in sight (1.6.193, cpp_glob_alias/3)
cpp_eval_reduce(id(N), Env, '$val'(F)) :- atom(N), nb_current('$cpp_flt_seen', yes), \+ memberchk(N-_, Env), cpp_eval_flt_const(N, F), !.   % a constexpr floating object's value (0.258, cpp_note_const/5)
cpp_eval_reduce(id(N), Env, R) :- !, ( cpp_eval_addr(id(N), Env, A), cpp_eval_load(A, V) -> cpp_eval_decay(V, A, R) ; memberchk(N-'$cell'(Id), Env), cpp_ec_get(Id, '$undef'(_, _)) -> fail ; cpp_eval_function(N) -> R = '$val'(fn(N)) ; cpp_eval_unseen_array(N, Env, Id) -> R = '$val'(ptr(cell(Id), [0])) ; R = id(N) ).   % a name: its cell's value, an array DECAYED to a pointer to its first element, one that the evaluation does not see too (1.6.214)
cpp_eval_reduce(W, _, '$val'(ptr(cell(Id), [0]))) :- ( W = str(Cs0) ; W = u8str(Cs0) ), !, ( member(C, Cs0), C > 127, catch(ccl_type_of(index(W, int(0)), ET), _, fail), ET \== unknown -> cpp_eval_text_units(Cs0, ET, Cs) ; Cs = Cs0 ), append(Cs, [0], L), cpp_ec_new(arr(L), Id), atom_concat('$cpp_ecs:', Id, SK), nb_setval(SK, yes).   % the cell is a literal's: a pointer into it may be a global's constant
%% ... A WIDE LITERAL is its code units (0.115): `L"true"' and `U"..."' the code points, `u"..."' UTF-16 units
%% (ir_utf8_decode, ir_wide_units: the lowering's own doors), the cell marked with its kind so a pointer into it spells
%% back as that literal. Why: `__bool_strings<wchar_t>::__true{L"true"}' did not fold, the static stayed an undefined
%% symbol, and std::format(L"...") did not link (`widesv.cpp').
cpp_eval_reduce(W, _, '$val'(ptr(cell(Id), [0]))) :- compound(W), W =.. [Kind, Cs], memberchk(Kind-LL, [wstr-i32, u32str-i32, u16str-i16]), is_list(Cs), !,
    ir_utf8_decode(Cs, Us), ir_wide_units(LL, Us, Ws), append(Ws, [0], L), cpp_ec_new(arr(L), Id), atom_concat('$cpp_ecs:', Id, SK), nb_setval(SK, wide(W)).
cpp_eval_reduce(sizeof(E), Env, int(S)) :- cpp_eval_sizeof(E, Env, S), !.                                     % `sizeof(a)', `sizeof(a) / sizeof(a[0])' over a local (0.99)
cpp_eval_reduce(sizeof(E), Env, int(S)) :- cpp_eval_stype(E, Env, T), catch(ccl_size_of(T, S), _, fail), integer(S), !.   % ... and over what no local holds, a file's array's (1.6.196): its operand was reduced to a pointer
cpp_eval_reduce(index(P, I), Env, R) :- cpp_eval_addr(index(P, I), Env, A), cpp_eval_load(A, V), !, cpp_eval_decay(V, A, R).   % a place: through its address
cpp_eval_reduce(member(P, F), Env, R) :- cpp_eval_addr(member(P, F), Env, A), cpp_eval_mutable_read(member(P, F), Env, A, Mu), ( Mu == none -> true ; !, cpp_eval_fault(Mu) ), cpp_eval_load(A, V), !, cpp_eval_decay(V, A, R).
%% A VIRTUAL CALL IN A CONSTANT EVALUATION (C++20's P1064; 0.257): the slot the call names in the table the object's `$vptr' holds
%% -- `(*(Base.vt *) b->$vptr).f.0' -- is the function its entry names (cpp_note_vtab/3); it was no value, and every virtual call
%% failed the fold
cpp_eval_reduce(arrow(cast(PT, X), SN), Env, '$val'(fn(Impl))) :- cpp_eval_vt_type(PT), cpp_eval_reduce(X, Env, '$val'(vt(G))), !,
    catch('$cpp_vtab'(G, Ns, Is), _, fail), nth0(K, Ns, SN), nth0(K, Is, item(_, id(Impl))).
%% DYNAMIC_CAST IN A CONSTANT EVALUATION (C++20's P1327; 0.257): the operand's dynamic class is its table's, its complete object the
%% outermost down the `$base' chain (a primary table's; a later base's table is not done); the cast's class is that object where it
%% is the dynamic class, else its base sub-object where it is a base, else the null pointer
cpp_eval_reduce(dyncast(E, _, _, T), Env, R) :- !, cpp_eval_expr(E, Env, P),
    (   P == 0 -> R = int(0)
    ;   P = ptr(Cell, Path), cpp_eval_dynamic(Cell, Path, D, Top), catch(( ccl_resolve_type(T, ptr(_, TT)), cpp_class_of_type(TT, TC) ), _, fail),
        (   TC == D -> R = '$val'(ptr(Cell, Top))
        ;   catch(once(cpp_base_hops(D, TC, Hops0)), _, fail) -> cpp_eval_trim_base(Hops0, Hops), append(Top, Hops, Path1), R = '$val'(ptr(Cell, Path1))
        ;   R = int(0) ) ).
cpp_eval_reduce(arrow(P, F), Env, R) :- cpp_eval_addr(arrow(P, F), Env, A), cpp_eval_mutable_read(arrow(P, F), Env, A, Mu), ( Mu == none -> true ; !, cpp_eval_fault(Mu) ), cpp_eval_load(A, V), !, cpp_eval_decay(V, A, R).
cpp_eval_reduce(deref(X), Env, R) :- cpp_eval_memptr_addr(X, Env, A), !, cpp_eval_load(A, V), cpp_eval_decay(V, A, R).   % (1.6.196)
cpp_eval_reduce(deref(P), Env, R) :- \+ cpp_eval_side_effects(P), !, cpp_eval_reduce(P, Env, P1),   % AN OPERAND WITH NO EFFECT REDUCED ONCE (0.165), then its value decides: a pointer's place, a function's value (0.164), else the rest
    (   P1 = '$val'(A), A = ptr(_, _), cpp_eval_load(A, V) -> cpp_eval_decay(V, A, R)
    ;   P1 = '$val'(fn(F)) -> R = '$val'(fn(F))
    ;   P1 == int(0) -> cpp_eval_fault(null)   % a null pointer read through (1.6.196)
    ;   R = deref(P1) ).
cpp_eval_reduce(deref(P), Env, R) :- cpp_eval_addr(deref(P), Env, A), cpp_eval_load(A, V), !, cpp_eval_decay(V, A, R).   % an operand with an effect: once, through its address
cpp_eval_reduce(index(P, I), Env, R) :- \+ cpp_eval_side_effects(index(P, I)), cpp_eval_reduce(P, Env, '$val'(PV)), cpp_eval_reduce(I, Env, IR), cpp_eval_value(IR, K), integer(K), cpp_eval_elem(PV, K, V), !, cpp_eval_lit(V, R).   % a value that is no place: `make_arr()[2]'
cpp_eval_reduce(member(P, F), Env, R) :- \+ cpp_eval_side_effects(P), cpp_eval_reduce(P, Env, '$val'(obj(Ps))), memberchk(F-V, Ps), !, cpp_eval_lit(V, R).
cpp_eval_reduce(addr(member(id(G), '$vt')), _, '$val'(vt(G))) :- atom(G), catch('$cpp_vtab'(G, _, _), _, fail), !.   % A TABLE'S ADDRESS IS THE VALUE vt(Table) (0.257): its class's constructor stores it in the object's `$vptr'
cpp_eval_reduce(addr(P), Env, '$val'(A)) :- cpp_eval_addr(P, Env, A), !.
cpp_eval_reduce(addr(id(N)), Env, '$val'(A)) :- cpp_eval_scalar_cell(N, Env, A), !.   % a constexpr scalar's address (1.6.196)
cpp_eval_reduce(addr(P), Env, '$val'(ptr(cell(Id), []))) :- cpp_eval_unseen(P, Env), !, cpp_eval_unseen_cell(P, Id).   % THE ADDRESS OF AN OBJECT THE EVALUATION DOES NOT SEE (0.258, cpp_eval_unseen/2): a lambda's `this' over a closure that is no constexpr object, `l()', which reads nothing of it                                        % the address of a place
cpp_eval_reduce(addr(P), Env, R) :- \+ cpp_eval_side_effects(P), !, cpp_eval_reduce(P, Env, P1),   % of a value no place holds: a temporary's cell, a function's address (0.164), else the rest -- the operand reduced ONCE (0.165)
    (   P1 = '$val'(V), ( V = obj(_) ; V = arr(_) ) -> cpp_ec_new(V, Id), R = '$val'(ptr(cell(Id), []))
    ;   P1 = '$val'(fn(F)) -> R = '$val'(fn(F))
    ;   R = addr(P1) ).
%% WHAT A LIBRARY CONSTEVAL CONSTRUCTOR'S CHECK RUNS INTO (0.164): a FUNCTION'S ADDRESS is the value `fn(F)', stored, loaded
%% and called through (a handle's `__parse_' holds a lambda's invoker); `std::move' and a cast to a reference name their
%% operand (`std::forward' is `static_cast<_Tp &&>(__t)'); an assignment or an increment inside an operand is done where
%% it is reduced, once (`*__out_it++ = *__begin++'), and no road below reduces it again; `?:', `&&' and `||' evaluate the
%% operands C++ evaluates, no more -- an arm not taken may call what is no constant expression (`__throw_format_error')
cpp_eval_reduce(move(E), Env, R) :- !, cpp_eval_reduce(E, Env, R).
%% ... BUT A reinterpret_cast, AND A CAST THAT DOES WHAT ONE DOES, IS NO CONSTANT ([expr.const]/5.15; 1.6.291): `(void *)1', `(long)&x' and `reinterpret_cast<int *>(4)' were taken
cpp_eval_reduce(ccast(reinterpret, T, _), _, _) :- cpp_eval_prog_frame, nb_current('$cpp_in_lib', no), \+ T = ref(_, _), \+ T = rref(_, _), !, cpp_eval_fault(rcast).
cpp_eval_reduce(cast(T, E), Env, _) :- cpp_eval_prog_frame, nb_current('$cpp_in_lib', no), cpp_eval_recast(T, E, Env, K), !, cpp_eval_fault(K).
%% ... A VALUE OUT OF THE RANGE OF AN ENUMERATION WHOSE UNDERLYING TYPE IS NOT FIXED ([expr.static.cast]/10, [dcl.enum]/8; 1.6.291): `constexpr E e = static_cast<E>(5);' over `enum E { A, B };' was taken. A fold goes past it, as clang's does
cpp_eval_reduce(C, Env, cast(T, E1)) :- ( C = cast(T, E) -> true ; C = ccast(_, T, E) ), cpp_eval_prog_frame, nb_current('$cpp_in_lib', no), cpp_eval_enum_span(T, N, Lo, Hi), !, cpp_eval_reduce(E, Env, E1), ( cpp_eval_value(E1, V), integer(V), ( V < Lo ; V > Hi ) -> cpp_eval_softly(enum_span(V, Lo, Hi, N)) ; true ).
cpp_eval_reduce(ccast(_, T, E), Env, R) :- cpp_eval_ref_type(T), !, cpp_eval_reduce(E, Env, R).
cpp_eval_reduce(cast(T, E), Env, R) :- cpp_eval_ref_type(T), !, cpp_eval_reduce(E, Env, R).
cpp_eval_reduce(cast(T, E), Env, R) :- cpp_eval_float_kind(T, K), !, cpp_eval_reduce(E, Env, E1), cpp_eval_fnum_for(K, E1, X0), cpp_eval_round(K, X0, X), R = '$val'(flt(K, X)).   % A CAST TO `float' OR `double' MAKES A FLOATING VALUE (0.258, cpp_eval_fbin/4) -- `u.f = 1.5f' stores one in a union's member, which `u.i = 4' replaces, 0.257's held value
cpp_eval_reduce(ccast(_, T, E), Env, R) :- cpp_eval_float_kind(T, K), !, cpp_eval_reduce(E, Env, E1), cpp_eval_fnum_for(K, E1, X0), cpp_eval_round(K, X0, X), R = '$val'(flt(K, X)).
cpp_eval_reduce(cast(T, E), Env, R) :- cpp_eval_int_type(T), !, cpp_eval_reduce(E, Env, E1), ( cpp_eval_float_term(E1), cpp_eval_fnum(E1, K, X), K \== int -> cpp_eval_fint(T, K, X, V), R = int(V) ; R = cast(T, E1) ).   % ... and a floating value to an integer type, truncated toward zero ([conv.fpint]/1; 0.258)
cpp_eval_reduce(ccast(C, T, E), Env, R) :- cpp_eval_int_type(T), !, cpp_eval_reduce(E, Env, E1), ( cpp_eval_float_term(E1), cpp_eval_fnum(E1, K, X), K \== int -> cpp_eval_fint(T, K, X, V), R = int(V) ; R = ccast(C, T, E1) ).
cpp_eval_reduce(cast(base(_, [void]), E), Env, int(0)) :- !, ( E = id(_) -> true ; cpp_eval_reduce(E, Env, R), cpp_eval_value(R, _) ).   % A CAST TO VOID DISCARDS ITS OPERAND ([expr.static.cast]/6, [expr.context]/2): a NAME is not read -- `(void)__first' over a pointer, `(void)__comp' over an object, as clang takes them; anything else is evaluated and must give a value, a null pointer's `(void)*p' refused as clang refuses it. libc++ 18's __check_strict_weak_ordering_sorted is `(void)__first; (void)__last; (void)__comp;', the last call of every constexpr std::sort and std::sort_heap, and the pointer's value, no integer, failed the whole fold (0.257)
cpp_eval_reduce(E, Env, R) :- cpp_eval_effect_place(E, P), cpp_eval_placeish(P), !, cpp_eval_effect(E, Env, _, V), cpp_eval_lit(V, R).
cpp_eval_reduce(cond(C, A, B), Env, R) :- !, cpp_eval_reduce(C, Env, C1),   % THE CONDITION REDUCED ONCE (0.165): one that did not fold went down the generic road and was reduced again, 2^n down a chain of n
    (   cpp_eval_value(C1, CV) -> ( \+ cpp_eval_false(CV) -> cpp_eval_reduce(A, Env, R) ; cpp_eval_reduce(B, Env, R) )
    ;   cpp_eval_unfaulted(( cpp_eval_reduce(A, Env, A1), cpp_eval_reduce(B, Env, B1) )), R = cond(C1, A1, B1) ).
%% ... A COMMA IS ITS SECOND OPERAND, THE FIRST ONE'S VALUE DISCARDED ([expr.comma]/1; 1.6.300): `constexpr Q h = (f(1), f(2)).neg();' over a class's values was no constant in every version
cpp_eval_reduce(comma(A, B), Env, R) :- !, cpp_eval_reduce(A, Env, A1), ( cpp_eval_value(A1, _) -> cpp_eval_reduce(B, Env, R) ; cpp_eval_unfaulted(cpp_eval_reduce(B, Env, B1)), R = comma(A1, B1) ).
cpp_eval_reduce(bin('&&', A, B), Env, R) :- !, cpp_eval_reduce(A, Env, A1),
    (   cpp_eval_value(A1, AV) -> ( cpp_eval_false(AV) -> R = int(0) ; cpp_eval_expr(B, Env, BV), ( cpp_eval_false(BV) -> R = int(0) ; R = int(1) ) )
    ;   cpp_eval_unfaulted(cpp_eval_reduce(B, Env, B1)), cpp_eval_bin_rest('&&', A1, B1, R) ).
cpp_eval_reduce(bin('||', A, B), Env, R) :- !, cpp_eval_reduce(A, Env, A1),
    (   cpp_eval_value(A1, AV) -> ( \+ cpp_eval_false(AV) -> R = int(1) ; cpp_eval_expr(B, Env, BV), ( cpp_eval_false(BV) -> R = int(0) ; R = int(1) ) )
    ;   cpp_eval_unfaulted(cpp_eval_reduce(B, Env, B1)), cpp_eval_bin_rest('||', A1, B1, R) ).
cpp_eval_reduce(compound_lit(T, I), Env, R) :- cpp_eval_init(T, I, Env, _, V), !, cpp_eval_lit(V, R).
cpp_eval_reduce(stmt_expr(block(Ss)), Env, R) :- append(Ss0, [expr(_, Last)], Ss), append(Ss0, ['$value'(Last)], Ss1), cpp_eval_stmts(Ss1, Env, _, ret(V)), !, cpp_eval_lit(V, R).   % its last expression's value, taken before its block's defers run (0.257)
%% TRANSIENT ALLOCATION ([expr.const]/5.18, /5.19; C++20's P0784; 0.257): a new-expression's block from a replaceable global
%% allocation function is a CELL OF THE HEAP'S -- one object, or an array of the count its size gives -- and so is std::allocator's
%% in a constant evaluation, `static_cast<T *>(::operator new(n * sizeof(T)))', an array of n; a delete-expression, or
%% `::operator delete(p)' (std::allocator's deallocate), runs the destructor and frees it. A block freed twice or not at its start,
%% a class's own allocation function, and a block the evaluation still holds where it ends (cpp_eval_call/5) make it no constant
%% expression: the evaluation fails. Every `new' and `delete' in a constexpr body did, `int *p = new int(6)' among them
%% AN ARRAY NEW'S COOKIE (0.258; the Itanium ABI's 2.7): an array of a class with a destructor is a char block of the cookie and the
%% elements, `_Znam(8 + n * sizeof(T))', its count written at the block's start through an `unsigned long *' and its elements from
%% `start + 8'; delete[] reads the count at `(char *)p - 8' and frees that start. The block is ONE CELL of two parts,
%% `obj(['$cookie'-N, '$ck'-8, '$elems'-arr(Ts)])': the start's pointer names the count, `start + 8' the first element and
%% `(char *)first - 8' the start again (cpp_eval_padd/3). The bytes were no value, and `new T[3]' with a destructor was no constant
cpp_eval_reduce(eh_alloc(_), _, _) :- !, cpp_eval_fault(throw).   % A THROW IS NO STEP OF A CONSTANT EVALUATION ([expr.const]/5; 1.6.196)
cpp_eval_reduce(alloc(_, CT, call(id(F), [bin('+', int(Ck), bin('*', NE, sizeof_type(ET)))|_])), Env, '$val'(ptr(cell(Id), ['$cookie']))) :-
    cpp_eval_new_fn(F, array), integer(Ck), Ck > 0, catch(ccl_resolve_type(CT, base(_, [char])), _, fail), !,
    cpp_eval_expr(NE, Env, K), integer(K), K >= 0, cpp_eval_zero(ET, Z), length(L, K), cpp_eval_all(L, Z),
    cpp_ec_new(obj(['$cookie'-0, '$ck'-Ck, '$elems'-arr(L)]), Id), cpp_eval_heap_note(Id, F).
cpp_eval_reduce(alloc(_, T, call(id(F), [S|_])), Env, '$val'(P)) :- cpp_eval_new_fn(F, Kind), !, cpp_eval_expr(S, Env, Size), integer(Size), cpp_eval_new_block(Kind, T, Size, P, F).
cpp_eval_reduce(alloc(_, _, E), Env, R) :- !, cpp_eval_reduce(E, Env, R).   % a placement form's block is the pointer it is given (std::construct_at's `::new (p) T(...)')
cpp_eval_reduce(ccast(_, PT, call(id(F), [S])), Env, '$val'(P)) :- cpp_eval_new_fn(F, _), cpp_eval_typed_block(PT, T), !, ( cpp_eval_allocator_body -> true ; cpp_eval_fault(rawnew) ), cpp_eval_expr(S, Env, Size), integer(Size), cpp_eval_new_block(array, T, Size, P, F).
cpp_eval_reduce(cast(PT, call(id(F), [S])), Env, '$val'(P)) :- cpp_eval_new_fn(F, _), cpp_eval_typed_block(PT, T), !, ( cpp_eval_allocator_body -> true ; cpp_eval_fault(rawnew) ), cpp_eval_expr(S, Env, Size), integer(Size), cpp_eval_new_block(array, T, Size, P, F).
cpp_eval_reduce(dealloc(D, Free, X), Env, int(0)) :- !, cpp_eval_expr(X, Env, P),
    ( P == 0 -> true ; P = ptr(cell(Id), _), ( ( D == none ; D == '$elems' ) -> true ; cpp_eval_expr(D, Env, _) ), cpp_eval_free_call(Free, Id, P) ).
cpp_eval_reduce(call(id(F), [X|_]), Env, int(0)) :- atom(F), cpp_eval_delete_fn(F), !, cpp_eval_allocator_body, cpp_eval_expr(X, Env, P), ( P == 0 -> true ; P = ptr(cell(Id), _), cpp_eval_free(Id, P, F) ).
cpp_eval_reduce(call(id(F), _), _, _) :- memberchk(F, ['__builtin_trap', '__builtin_verbose_trap', '__builtin_unreachable']), !, cpp_eval_fault(trap(F)).   % A TRAP REACHED is no constant expression (1.6.22), noted for a constexpr variable's words (cpp_constexpr_folds/4)
cpp_eval_reduce(call(id(F), Args), Env, _) :- atom(F), cpp_eval_abort_fn(F, How), !, cpp_eval_abort(How, Args, Env), fail.   % a library THROW HELPER, or its abort: no constant expression (0.164), its message kept for the refusal (cpp_ce_check)
cpp_eval_reduce(call(id(F), []), _, int(K)) :- cpp_ice_fold(F, K), !.   % IN A CONSTEVAL CHECK the evaluation is a constant one (0.164); the desugaring answered false for the run time
cpp_eval_reduce(call(id(memset), [P, X, sizeof_type(_)]), Env, '$val'(A)) :- cpp_eval_reduce(P, Env, '$val'(A)), A = ptr(_, _), cpp_eval_expr(X, Env, 0), cpp_eval_load(A, W), !, cpp_eval_zeroed(W, Z), cpp_eval_store_ptr(A, Z).   % THE DESUGARING'S OWN ZEROING of a whole object or member, value-initialization (0.164): its value zeroed
cpp_eval_reduce(call(id(memset), [P, X, sizeof_type(MT)]), Env, '$val'(A)) :- cpp_eval_reduce(P, Env, '$val'(A)), A = ptr(cell(Id), Path), cpp_eval_expr(X, Env, 0), append(Pre, [F], Path), atom(F), cpp_ec_get(Id, W0), cpp_eval_shape_at(W0, Pre, uni(_, _)), !, cpp_eval_zero(MT, Z), cpp_eval_store_ptr(A, Z).   % ... of a union's member that is not active yet, which its zeroing begins (1.6.196): the empty std::optional's
%% CLANG'S BUILTINS OF A FLOATING VALUE (1.6.290): `std::numeric_limits<double>::infinity()' and `quiet_NaN()', an absolute value, a copied sign, the larger and the smaller one in a constexpr function's
%% body were no constant, `static assertion expression is not an integral constant expression'
cpp_eval_reduce(call(id(B), Args), Env, '$val'(flt(K, X))) :- atom(B), sub_atom(B, 0, 10, _, '__builtin_'), cpp_eval_fp_builtin(B, K), !, cpp_eval_fp_args(Args, Env, Ts), catch(ir_fp_builtin_value(B, Ts, X0), _, fail), cpp_eval_round(K, X0, X).
cpp_eval_reduce(call(id(B), Args), Env, int(V)) :- atom(B), sub_atom(B, 0, 10, _, '__builtin_'), Args = [_|_], cpp_eval_fp_class(B), !, cpp_eval_fp_args(Args, Env, Ts), catch(ir_fp_fold(B, Ts, V), _, fail).
cpp_eval_reduce(call(id(memcpy), [addr(id(R)), addr(id(S)), sizeof_type(T)]), Env, '$val'(A)) :- atom(R), atom(S), sub_atom(R, 0, 4, _, '$bcr'), memberchk('$t'(S)-ST, Env), !, cpp_eval_addr(id(R), Env, A), cpp_eval_addr(id(S), Env, P), cpp_eval_load(P, W), cpp_eval_bit_cast(ST, T, W, V), cpp_eval_store_ptr(A, V).   % __builtin_bit_cast's own copy, the bytes read as the other type (1.6.290)
cpp_eval_reduce(call(id(memcpy), [D, Src, sizeof_type(_)]), Env, '$val'(A)) :- cpp_eval_reduce(D, Env, '$val'(A)), A = ptr(_, _), cpp_eval_reduce(Src, Env, '$val'(S)), S = ptr(_, _), cpp_eval_load(S, W), !, cpp_eval_store_ptr(A, W).   % ... and its copy of a whole object as its bytes
cpp_eval_reduce(call(id(F), [D, S, N]), Env, '$val'(DP)) :- memberchk(F, [memmove, memcpy, '__builtin_memmove', '__builtin_memcpy']), cpp_eval_elem_count(N, Env, K),   % MEMMOVE AND MEMCPY OF ELEMENTS (0.257), as clang folds `__builtin_memmove' in a constant evaluation: libc++ 21's __constexpr_memmove copies a string's characters by `__builtin_memmove(__dest, __src, __count * sizeof(_Tp))' -- the count is the size's factor beside the element's size, every value read before any is stored (an overlap is memmove's)
    cpp_eval_reduce(D, Env, '$val'(DP)), DP = ptr(_, _), cpp_eval_reduce(S, Env, '$val'(SP)), SP = ptr(_, _), cpp_eval_copy_elems(SP, DP, K), !.
cpp_eval_reduce(call(id(F), Args), Env, R) :- atom(F), cpp_eval_fn(F, Params, Ss), cpp_eval_args(Params, Args, Env, Args1), cpp_eval_call_of(Args, F, Params, Ss, Args1, V), !,
    ( cpp_eval_ref_fn(F) -> V = ptr(_, _), cpp_eval_load(V, W), cpp_eval_decay(W, V, R) ; cpp_eval_lit(V, R) ).   % a reference's call, as a value: what its place holds (0.168)
cpp_eval_reduce(call(P, Args), Env, R) :- ( P = id(X) -> ( memberchk(X-_, Env) -> true ; nb_current('$cpp_cx_seen', yes), cpp_global_agg(X, fn(_)) -> true ; cpp_static_fnptr(X) ) ; true ), cpp_eval_reduce(P, Env, '$val'(fn(F))), cpp_eval_fn(F, Params, Ss),   % THROUGH A FUNCTION POINTER (0.164)
    cpp_eval_args(Params, Args, Env, Args1), cpp_eval_call_of(Args, F, Params, Ss, Args1, V), !, cpp_eval_lit(V, R).
%% THE C LIBRARY'S `strlen' OVER A STRING THE EVALUATOR HOLDS (0.112): libc++'s `char_traits<char>::length' is
%% `__builtin_strlen', and `basic_string_view(const char *)' -- every constant string_view, `__bool_strings''s
%% `__true{"true"}' among them -- counts its literal through it
cpp_eval_reduce(call(id(B), [A]), Env, R) :- memberchk(B-F, ['__builtin_strlen'-strlen, '__builtin_wcslen'-wcslen]), !, cpp_eval_reduce(call(id(F), [A]), Env, R), R = int(_).   % ... by the builtin's own name (1.6.196)
cpp_eval_reduce(call(id(strlen), [A]), Env, int(N)) :- cpp_eval_folded_fn(strlen, [A]), cpp_eval_reduce(A, Env, '$val'(P)), P = ptr(_, _), cpp_eval_strlen(P, 0, N), !.
cpp_eval_reduce(call(id(wcslen), [A]), Env, int(N)) :- cpp_eval_folded_fn(wcslen, [A]), cpp_eval_reduce(A, Env, '$val'(P)), P = ptr(_, _), cpp_eval_strlen(P, 0, N), !.   % ... and `wcslen', `char_traits<wchar_t>::length' (0.115)
%% ... `memcmp', `memchr' and `strcmp' OVER THE CHARACTERS THAT IT HOLDS (1.6.196), wide ones too, as clang folds their builtins: std::string_view's `==',
%% `<', `compare' and `find' are libc++'s char_traits' over them, and `static_assert(v == "a message")' was no constant
cpp_eval_reduce(call(id(F), [A, B, N]), Env, int(R)) :- memberchk(F-W, [memcmp-byte, '__builtin_memcmp'-byte, wmemcmp-elem, '__builtin_wmemcmp'-elem]), cpp_eval_folded_fn(F, [A, B, N]), cpp_eval_reduce(A, Env, '$val'(P)), P = ptr(_, _), cpp_eval_reduce(B, Env, '$val'(Q)), Q = ptr(_, _),
    cpp_eval_expr(N, Env, K), integer(K), K >= 0, K < 1000000, !, cpp_eval_memcmp(P, Q, W, 0, K, R).
cpp_eval_reduce(call(id(F), [A, C, N]), Env, R) :- memberchk(F, [memchr, '__builtin_memchr', '__builtin_char_memchr', wmemchr, '__builtin_wmemchr']), cpp_eval_folded_fn(F, [A, C, N]), cpp_eval_reduce(A, Env, '$val'(P)), P = ptr(_, _), cpp_eval_expr(C, Env, Ch0), integer(Ch0),
    cpp_eval_expr(N, Env, K), integer(K), K >= 0, K < 1000000, !, ( ( F == wmemchr ; F == '__builtin_wmemchr' ) -> Ch = Ch0 ; Ch is Ch0 /\ 255 ), cpp_eval_memchr(P, F, Ch, 0, K, V), cpp_eval_lit(V, R).
cpp_eval_reduce(call(id(F), [A, B]), Env, int(R)) :- memberchk(F, ['__builtin_strcmp', strcmp]), cpp_eval_folded_fn(F, [A, B]), cpp_eval_reduce(A, Env, '$val'(P)), P = ptr(_, _), cpp_eval_reduce(B, Env, '$val'(Q)), Q = ptr(_, _), !, cpp_eval_strcmp(P, Q, 0, R).
cpp_eval_reduce(cast(_, bin(StepOp, cast(CT, X), StepE)), Env, '$val'(ptr(C, P0))) :- ( StepOp == '+' -> StepE = bin('-', int(0), offsetof(_, Des)) ; StepOp == '-', StepE = offsetof(_, Des) ), cpp_eval_des_path(Des, [], Hops), catch(ccl_resolve_type(CT, ptr(_, base(_, [char]))), _, fail),
    cpp_eval_expr(X, Env, ptr(C, P)), cpp_eval_trim_base(Hops, Hops1), cpp_eval_trim_base(P, P1), append(P0, Hops1, P1), !.   % A THUNK'S STEP BACK TO ITS OBJECT (0.258), at any depth and as the thunks write it since 1.6.196 (1.6.290): `(D *)((char *)this + (0 - offsetof(D, $base$2)))' over a pointer into the sub-object `$base$2' is the object the path names without it -- a virtual call through a later base's table runs the thunk the table holds
cpp_eval_reduce(cast(T, E), Env, R) :- cpp_eval_ptr_cast(T, E, Env, R), !.   % A CAST TO A POINTER TYPE keeps the pointer the evaluator holds (0.126): libc++ 21's `__constexpr_strlen' counts through `__builtin_strlen(reinterpret_cast<const char *>(__str))' where the evaluator's `__libcpp_is_constant_evaluated()' is false, and a pointer wrapped in a cast was none to `strlen' above -- `std::string_view s{"true"}' of a constant did not fold, the static member stayed undefined (constsv.cpp, staticsv.cpp)
cpp_eval_reduce(ccast(_, T, E), Env, R) :- cpp_eval_ptr_cast(T, E, Env, R), !.   % ... by a C++ NAMED cast too, which the desugaring keeps as `ccast(reinterpret, T, E)': the evaluator saw none of the two forms until 0.126's second clause
cpp_eval_reduce(ccast(K, T, E), Env, R) :- \+ E = int(_), cpp_eval_agg_kind(T, _), !, cpp_eval_reduce(E, Env, E1), ( E1 = '$val'(_) -> R = E1 ; R = ccast(K, T, E1) ).   % a class's value cast to its class is the value (1.6.196): `static_cast<_Comp>(__lhs.compare(__rhs) <=> 0)'
cpp_eval_reduce(cast(T, E), Env, R) :- \+ E = int(_), cpp_eval_agg_kind(T, _), !, cpp_eval_reduce(E, Env, E1), ( E1 = '$val'(_) -> R = E1 ; R = cast(T, E1) ).
cpp_eval_reduce(call(id('__builtin_is_within_lifetime'), [P]), Env, int(R)) :- cpp_eval_expr(P, Env, A), A = ptr(C, _), !, \+ ( C = cell(Id), cpp_ec_get(Id, '$unseen'(_)) ), ( cpp_eval_alive(A) -> R = 1 ; R = 0 ).   % C++26's std::is_within_lifetime (0.234)
cpp_eval_reduce(call(id(F), [X|Rest]), Env, int(R)) :- cpp_bitcount(F, Dir, W0), cpp_eval_bitcount(Dir, W0, X, Rest, Env, R), !.   % THE BIT COUNTS (0.126): libc++ 21 writes `__countl_zero' as `__builtin_clzg(__t, numeric_limits<_Tp>::digits)' and its radix sort's `static constexpr auto __radix_size = std::__bit_log2<uint64_t>(...)' folds through the evaluator -- the desugaring folded a count of a CONSTANT argument alone (cpp_builtin_call), and the argument here is the callee's parameter (stdalgorithm6.cpp)
cpp_eval_reduce(call(id(F), [X]), Env, int(R)) :- ccl_bswap_builtin(F, W, _), W =< 32, cpp_eval_reduce(X, Env, XR), cpp_eval_value(XR, V), integer(V), !, U is V /\ ((1 << W) - 1), cpp_bswap_bits(U, W, R).   % A BYTE SWAP of 16 or 32 bits (0.206): a constant expression, as std::byteswap is
cpp_eval_reduce(bin(Op, A, B), Env, R) :- !, cpp_eval_reduce(A, Env, A1), cpp_eval_reduce(B, Env, B1), cpp_eval_bin(Op, A, A1, B, B1, Env, R).
cpp_eval_reduce(neg(E), Env, R) :- !, cpp_eval_reduce(E, Env, E1), ( cpp_eval_float_term(E1), cpp_eval_fnum(E1, K, X), K \== int -> ir_fp_neg(X, Y), R = '$val'(flt(K, Y)) ; cpp_eval_leaf(E, E1, Env, E2), ( E1 = int(X1), \+ ccl_cv_small(X1), cpp_eval_past('-', int(0), 0, E, X1, Env, K1) -> cpp_eval_fault(K1) ; R = neg(E2) ) ).   % a floating value's negation (0.258)
cpp_eval_reduce(bitnot(E), Env, R) :- !, cpp_eval_reduce(E, Env, E1), cpp_eval_leaf(E, E1, Env, E2), R = bitnot(E2).   % (1.6.196, cpp_eval_leaf/4)
cpp_eval_reduce(not(E), Env, R) :- !, cpp_eval_reduce(E, Env, E1), ( cpp_eval_float_term(E1), cpp_eval_fnum(E1, K, X), K \== int -> ( cpp_eval_fzero(X) -> R = int(1) ; R = int(0) ) ; E1 = '$val'(P), ( P = ptr(_, _) ; P = fn(_) ; P = mp(_, _) ) -> R = int(0) ; R = not(E1) ).   % `!gp' of a pointer that is not null (1.6.219): it was no constant
cpp_eval_reduce(E, Env, R) :- \+ ( cpp_eval_tried(E), cpp_eval_side_effects(E) ), E =.. [F|Xs], cpp_eval_reduce_list(Xs, Env, Ys), R =.. [F|Ys].   % never again a term whose own clauses above reduced its effect once (0.164)
%% the replaceable global allocation functions, one object's or an array's, and their deallocation functions ([new.delete])
cpp_eval_new_fn('_Znwm', single).
cpp_eval_new_fn('_ZnwmSt11align_val_t', single).
cpp_eval_new_fn('_Znam', array).
cpp_eval_new_fn('_ZnamSt11align_val_t', array).
cpp_eval_delete_fn(F) :- ( sub_atom(F, 0, _, _, '_ZdlPv') ; sub_atom(F, 0, _, _, '_ZdaPv') ), !.
%% A DIRECT CALL OF `::operator new' OR `::operator delete' IS std::allocator's ALONE in a constant evaluation (0.258; [expr.const]/5.18:
%% the storage is std::allocator<T>'s, its `allocate' and `deallocate'), as clang allows it; a new- or delete-expression is anyone's.
%% `static_cast<int *>(::operator new(sizeof(int)))' in the program's own constexpr function folded, where clang refuses it
cpp_eval_allocator_body :- nb_current('$cpp_eval_cur', F), atom(F), ( sub_atom(F, 0, _, _, 'allocator.'), ( sub_atom(F, _, _, _, '.allocate.') ; sub_atom(F, _, _, _, '.deallocate.') ) ; sub_atom(F, _, _, _, 'dtor_del') ), !.   % ... and the desugaring's own deleting destructor, which a delete-expression of a polymorphic object runs
cpp_eval_typed_block(PT, T) :- catch(( ccl_resolve_type(PT, ptr(_, T)), \+ ccl_resolve_type(T, base(_, [void])) ), _, fail).
%% a block of Size bytes of T: one object (its pointer the cell's whole) or an array (its pointer the first element), zeroed
cpp_eval_new_block(Kind, T, Size, P, F) :- catch(ccl_size_of(T, ST), _, fail), integer(ST), ST > 0, Size >= 0, Size mod ST =:= 0, K is Size // ST, cpp_eval_zero(T, Z),
    ( Kind == single -> K =:= 1, V = Z, P = ptr(cell(Id), []) ; length(L, K), cpp_eval_all(L, Z), V = arr(L), P = ptr(cell(Id), [0]) ),
    cpp_ec_new(V, Id), cpp_eval_heap_note(Id, F).
%% A BLOCK HELD, by its allocation function's family (0.258): `operator new''s or `operator new[]''s, which its deallocation must
%% match ([expr.delete]/2: a delete of the other form is undefined) -- `delete p' over `new T[2]' freed it
cpp_eval_heap_note(Id, F) :- ( \+ ccl_std_at_least(20) -> cpp_eval_softly(dyn) ; true ),   % (a step that no constant expression below C++20 makes, and a fold does, cpp_eval_ended/1)
    cpp_eval_alloc_family(F, Fam), ( nb_current('$cpp_eval_heap', H) -> true ; H = [] ), nb_setval('$cpp_eval_heap', [Id-Fam|H]), ( nb_current('$cpp_eval_line', L) -> true ; L = 0 ), nb_setval('$cpp_eval_heap_at', at(Id, L)).
cpp_eval_alloc_family(F, Fam) :- ( sub_atom(F, 0, _, _, '_Zna') ; sub_atom(F, 0, _, _, '_ZdaPv') ), !, Fam = array.
cpp_eval_alloc_family(_, single).
cpp_eval_free_call(none, _, _) :- !.   % the deleting destructor's own `operator delete' freed it (cpp_delete_expr/3 of a virtual destructor)
cpp_eval_free_call(call(id(F), _), Id, P) :- atom(F), cpp_eval_delete_fn(F), cpp_eval_free(Id, P, F).
%% a block freed: the pointer at its start, the block one the evaluation holds; what it held is gone, so a read through it fails
cpp_eval_free(Id, ptr(cell(Id), Path), F) :- ( Path == [] ; Path == [0] ; Path == ['$cookie'] ; Path == ['$elems', 0], cpp_eval_cookie(Id, _) ), cpp_eval_alloc_family(F, Fam), nb_current('$cpp_eval_heap', H), selectchk(Id-Fam, H, H1), !, nb_setval('$cpp_eval_heap', H1), cpp_ec_put(Id, freed).   % ... a cookie block by its start or its first element (0.258)
cpp_eval_free(Id, ptr(cell(Id), _), _) :- cpp_ec_get(Id, W), W == freed, cpp_eval_fault(dfree).   % (1.6.214)
%% the count of elements a copy's size names, `n * sizeof(T)'; a size of any other shape is no constant here
cpp_eval_elem_count(bin('*', X, sizeof_type(_)), Env, K) :- !, cpp_eval_expr(X, Env, K), integer(K), K >= 0.
cpp_eval_elem_count(bin('*', sizeof_type(_), X), Env, K) :- cpp_eval_expr(X, Env, K), integer(K), K >= 0.
cpp_eval_copy_elems(SP, DP, K) :- K1 is K - 1, findall(V, ( between(0, K1, I), cpp_eval_padd(SP, I, Q), cpp_eval_load(Q, V) ), Vs), length(Vs, K),
    forall(nth0(I, Vs, V), ( cpp_eval_padd(DP, I, Q), cpp_eval_store_ptr(Q, V) )).
cpp_bswap_bits(U, 16, R) :- !, R is ((U /\ 255) << 8) \/ ((U >> 8) /\ 255).
cpp_bswap_bits(U, 32, R) :- R is ((U /\ 255) << 24) \/ (((U >> 8) /\ 255) << 16) \/ (((U >> 16) /\ 255) << 8) \/ ((U >> 24) /\ 255).
cpp_eval_reduce_list([], _, []).
cpp_eval_reduce_list([X|Xs], Env, [Y|Ys]) :- cpp_eval_reduce(X, Env, Y), cpp_eval_reduce_list(Xs, Env, Ys).
%% two reduced operands: pointer arithmetic or a comparison of pointers where one is a value, else the operation rebuilt
%% AN OPERATION OF THE EVALUATOR'S IS OF ITS OPERANDS' TYPES (1.6.196; [expr.arith.conv]/1, [basic.fundamental]/2): a value is held as its number
%% alone, so `(v - 4) / 2' over `unsigned v = 3' was -1 / 2, 0, where the subtraction wraps and clang++ gives 2147483647: a wrong constant
%% with no word, in an array's bound, a template's argument and a case too. An operation whose operands and result are small and not negative is
%% the same in every type and is done at once; any other keeps each operand under a cast to the type that its text has
%% (cpp_eval_stype/3), and the one evaluator's rule converts and wraps (ccl_cv_binary/7)
cpp_eval_bin(Op, _, int(X), _, int(Y), _, R) :- ccl_cv_small(X), ccl_cv_small(Y), ccl_const_op(Op, X, Y, V), ccl_cv_small(V), \+ ( Y > 31, ( Op == '>>' ; Op == '<<' ) ), !, R = int(V).
cpp_eval_bin(Op, _, A1, _, int(0), _, _) :- ( Op == '/' ; Op == '%' ), \+ cpp_eval_open(A1), A1 \= '$val'(fn(_)), !, cpp_eval_fault(div).   % (the left operand is evaluated first: one that has no value here is the evaluation's end, 1.6.219)
cpp_eval_bin(Op, A, int(X), B, int(Y), Env, _) :- cpp_eval_past(Op, A, X, B, Y, Env, K), !, cpp_eval_fault(K).
cpp_eval_bin(Op, A, A1, B, B1, Env, R) :- b_setval('$cpp_eval_penv', Env), cpp_eval_bin_rest(Op, A1, B1, R0), ( R0 = bin(_, _, _) -> cpp_eval_leaf(A, A1, Env, A2), cpp_eval_leaf(B, B1, Env, B2), R = bin(Op, A2, B2) ; R = R0 ).
cpp_eval_open(A) :- ck_sub_term(X, A), nonvar(X), ( X = '$unseen'(_) ; X = id(_) ; X = deref(_) ; X = member(_, _) ; X = arrow(_, _) ; X = index(_, _) ; X = call(_, _) ), !.
%% ... AND A RESULT THAT ITS SIGNED TYPE DOES NOT HOLD, OR A SHIFT BY A COUNT THAT ITS TYPE HAS NOT, IS NO CONSTANT ([expr.pre]/4, [expr.shift]/1;
%% 1.6.196). The rule notes the fault alone; an operation of no known type is as it was
cpp_eval_past(Op, A, X, _, Y, Env, K) :- ( Op == '<<' ; Op == '>>' ), !, cpp_eval_scalar(X), cpp_eval_scalar(Y), cpp_eval_stype(A, Env, TA), catch(ccl_promoted_or_unknown(TA, T), _, fail), cpp_eval_shape_of(T, Bits, _),
    ( ccl_w_cmp(Y, 0, <) -> K = shift_neg(Y) ; \+ ccl_w_cmp(Y, Bits, <), K = shift(Y, T, Bits) ).
cpp_eval_past(Op, A, X, B, Y, Env, overflow(V, T)) :- memberchk(Op, ['+', '-', '*', '/']), cpp_eval_scalar(X), cpp_eval_scalar(Y), cpp_eval_stype(A, Env, TA), cpp_eval_stype(B, Env, TB), catch(ccl_usual(TA, TB, T), _, fail),
    cpp_eval_shape_of(T, Bits, true), ccl_const_op(Op, X, Y, V), ccl_w_wrap(V, Bits, true, W), W \== V.
cpp_eval_shape_of(T, Bits, Sg) :- catch(ccl_resolve_type(T, RT), _, fail), ccl_cast_shape(RT, Bits, Sg).
%% a value's literal as an operand, of the type that the written operand E has where that is an integer type other than int
cpp_eval_leaf(E, int(X), Env, R) :- \+ E = int(_), cpp_eval_stype(E, Env, T0), catch(ccl_resolve_type(T0, T), _, fail), ccl_is_integer(T), \+ T = base(_, [int]), !, R = cast(T, int(X)).
cpp_eval_leaf(_, E1, _, E1).
%% THE TYPE THAT AN EXPRESSION OF A BODY HAS: a place's by its declaration, and any other's by the inference over the expression with each name of
%% the body as a value of its type (cpp_eval_shadow/3)
cpp_eval_stype(E, Env, T) :- cpp_eval_shadow(E, Env, E1), ( E1 = cast(T0, int(0)) -> true ; catch(ccl_type_of(E1, T0), _, fail), T0 \== unknown ), cpp_eval_unref(T0, T).
cpp_eval_shadow(E, _, E) :- \+ compound(E), !.
cpp_eval_shadow(E, _, E) :- ( E = int(_) ; E = uint(_) ; E = long(_) ; E = ulong(_) ; E = str(_) ; E = chr(_) ; E = sizeof_type(_) ), !.
cpp_eval_shadow(cast(T, _), _, cast(T, int(0))) :- !.
cpp_eval_shadow(ccast(_, T, _), _, cast(T, int(0))) :- !.
cpp_eval_shadow(E, Env, cast(T, int(0))) :- cpp_eval_type_of(E, Env, T0), !, cpp_eval_unref(T0, T).
cpp_eval_shadow(call(id(F), _), _, cast(T, int(0))) :- cpp_eval_ret_type(F, T0), !, cpp_eval_unref(T0, T).
cpp_eval_shadow(E, Env, E1) :- cpp_eval_effect_place(E, P), !, cpp_eval_shadow(P, Env, E1).
cpp_eval_shadow(comma(_, B), Env, B1) :- !, cpp_eval_shadow(B, Env, B1).
cpp_eval_shadow(E, Env, E1) :- E =.. [F|Xs], cpp_eval_shadow_l(Xs, Env, Ys), E1 =.. [F|Ys].
cpp_eval_shadow_l([], _, []).
cpp_eval_shadow_l([X|Xs], Env, [Y|Ys]) :- cpp_eval_shadow(X, Env, Y), cpp_eval_shadow_l(Xs, Env, Ys).
cpp_eval_bin_rest(Op, A1, B1, R) :- ( cpp_eval_float_term(A1) ; cpp_eval_float_term(B1) ), cpp_eval_fbin(Op, A1, B1, V), !, cpp_eval_lit(V, R).   % an operation over a floating value (0.258)
cpp_eval_bin_rest(Op, A1, B1, R) :- ( ( A1 = '$val'(_) ; B1 = '$val'(_) ), cpp_eval_ptr_bin(Op, A1, B1, V) -> cpp_eval_lit(V, R) ; R = bin(Op, A1, B1) ).
cpp_eval_tried(index(_, _)).
cpp_eval_tried(member(_, _)).
cpp_eval_tried(arrow(_, _)).
cpp_eval_tried(deref(_)).
cpp_eval_tried(addr(_)).
cpp_eval_tried(call(_, _)).
cpp_eval_function(F) :- atom(F), ccl_declared(F, T), nonvar(T), T = fn(_, _, _), !.
cpp_eval_function(F) :- atom(F), cpp_eval_fn(F, _, _), !.   % an invoker made in a frame since closed (`lambda.K.fn')
cpp_eval_effect_place(assign(_, P, _), P).
cpp_eval_effect_place(preinc(P), P).
cpp_eval_effect_place(predec(P), P).
cpp_eval_effect_place(postinc(P), P).
cpp_eval_effect_place(postdec(P), P).
%% THE THROW HELPERS: `__throw_format_error(Msg)' (its message), any other library `__throw_*' (its name and its string
%% arguments: `__throw_invalid_type_format_error: a floating-point', which builds its message at run time), and the
%% verbose abort they end in; the first one met is kept, '$cpp_eval_abort'
cpp_eval_abort_fn(F, How) :- cpp_eval_short_name(F, B), cpp_eval_abort_short(F, B, How).   % asked of every call the evaluator meets: the name split ONCE (0.165), where each dot and each suffix were searched
cpp_eval_abort_short(_, '__throw_format_error', message) :- !.
cpp_eval_abort_short(_, B, named(B)) :- atom_concat('__throw_', _, B), !.
cpp_eval_abort_short(F, _, message) :- atomic_list_concat(Ps, '__libcpp_verbose_abort', F), Ps = [_, _|_], !.
cpp_eval_short_name(F, B) :- atomic_list_concat(Ps, '.', F), last(Ps, B).   % the last segment of a dotted name, the name itself without one
cpp_eval_abort(How, Args, Env) :-
    (   nb_current('$cpp_eval_abort', abort(_)) -> true
    ;   findall(Cs, ( member(A, Args), catch(cpp_eval_reduce(A, Env, '$val'(P)), _, fail), P = ptr(_, _), cpp_eval_cstr(P, 0, Cs) ), Css),
        (   How == message -> ( append(_, [Cs], Css) -> atom_codes(Msg, Cs) ; Msg = abort )
        ;   How = named(B), findall(T, ( member(Cs, Css), atom_codes(T, Cs) ), Ts), atomic_list_concat([B|Ts], ': ', Msg) ),
        nb_setval('$cpp_eval_abort', abort(Msg)) ).
cpp_eval_cstr(P, K, Cs) :- K < 10000, cpp_eval_padd(P, K, Q), cpp_eval_load(Q, C), integer(C), ( C =:= 0 -> Cs = [] ; Cs = [C|Cs1], K1 is K + 1, cpp_eval_cstr(P, K1, Cs1) ).
cpp_eval_pointer_cast(T) :- catch(ccl_resolve_type(T, ptr(_, _)), _, fail).
cpp_eval_ptr_cast(T, E, Env, '$val'(obj([ptr-fn(F), adj-0]))) :- catch(ccl_resolve_type(T, memptr(_, _, FT)), _, fail), catch(ccl_resolve_type(FT, fn(_, _, _)), _, fail), !, cpp_eval_reduce(E, Env, '$val'(fn(F))).   % A POINTER TO A MEMBER FUNCTION is the pair that the ABI has, its function and no adjustment (1.6.196)
%% A POINTER TO A DATA MEMBER IS mp(Offset, Type) (1.6.285; [conv.mem]/1), so that the first member's, at 0, is no null one: `constexpr auto g = mk(&U::n);' over a constructor that keeps it was the null pointer
%% to member at the run, and `m == nullptr' of it true in a constant
cpp_eval_ptr_cast(T, E, Env, '$val'(mp(K, T))) :- compound(E), ( E = long(K), integer(K) -> true ; E \= int(_), E \= bool(_) ), catch(ccl_resolve_type(T, memptr(_, _, MT)), _, fail), \+ catch(ccl_resolve_type(MT, fn(_, _, _)), _, fail), ( integer(K) -> true ; cpp_eval_reduce(E, Env, '$val'(mp(K, _))) ), !.
cpp_eval_ptr_cast(T, E, Env, '$val'(P)) :- cpp_eval_pointer_cast(T), cpp_eval_reduce(E, Env, '$val'(P0)), ( P0 = ptr(_, _) ; P0 = vt(_) ; P0 = fn(_) ), !, cpp_eval_conv_ptr(T, E, Env, P0, P).   % ... and a table's address (0.257); to a base's or a derived class's pointer, converted (0.258)
%% ... a mutable member of an object that the evaluation did not make has no value in it ([expr.const]/5.9; 1.6.291)
cpp_eval_mutable_read(E, Env, ptr(cell(Id), _), Mu) :- ( nb_current('$ccl_mut_any', yes), nb_current('$cpp_in_lib', no), atom_concat('$cpp_gcell_of:', Id, K), nb_current(K, _), cpp_eval_mutable_part(E, Env, F, L) -> Mu = mutable_read(F, L) ; Mu = none ).
cpp_eval_mutable_part(arrow(P, F), Env, N, L) :- !, cpp_eval_mutable_part(member(deref(P), F), Env, N, L).
cpp_eval_mutable_part(member(P, F), Env, N, L) :- ( atom(F), ( P = deref(P1) -> ( catch(cpp_eval_type_of(P1, Env, PT0), _, fail) -> true ; PT0 = none ), PT0 \== none, catch(ccl_resolve_type(PT0, ptr(_, T0)), _, fail) ; cpp_eval_stype(P, Env, T0) ), catch(ccl_resolve_type(T0, T), _, fail), ( catch(cpp_class_of_type(T, C), _, fail), cpp_class(C, cls(_, _, Ms, _, _, _)) -> true ; T = base(_, [struct(C, _)]), catch(ccl_tag(C, Ms), _, fail) ), is_list(Ms), memberchk(mutable(F), Ms) -> N = F, ( member(member(MT, F, _), Ms), cpp_member_line(1, F, MT, L) -> true ; L = 0 ) ; cpp_eval_mutable_part(P, Env, N, L) ).
%% ... the values that an unscoped enumeration of no fixed type holds: of as many bits as its enumerators ask
cpp_eval_enum_span(T, N, Lo, Hi) :- T = base(_, _), catch(ccl_resolve_type(T, base(_, [enum(N, Es0)])), _, fail), atom(N), N \== anon, ( is_list(Es0) -> Es = Es0 ; catch(ccl_tag(N, Es), _, fail), is_list(Es) ), \+ memberchk(enum_base(_), Es), cpp_eval_enum_values(Es, -1, Vs),
    max_list([0|Vs], M), min_list([0|Vs], K), cpp_eval_bits(M, 0, Pb), ( K >= 0 -> Lo = 0, B is max(Pb, 1), Hi is (1 << B) - 1 ; Kn is -K - 1, cpp_eval_bits(Kn, 0, Kb), B is max(Kb, Pb), Lo is -(1 << B), Hi is (1 << B) - 1 ).
cpp_eval_enum_values([], _, []).
cpp_eval_enum_values([enumerator(_, X)|Es], P, [V|Vs]) :- ( X == none -> V is P + 1 ; catch(ccl_const_eval(X, V), _, fail), integer(V) ), cpp_eval_enum_values(Es, V, Vs).
cpp_eval_bits(0, B, B) :- !.
cpp_eval_bits(X, B0, B) :- X1 is X >> 1, B1 is B0 + 1, cpp_eval_bits(X1, B1, B).
cpp_eval_recast(T, E, _, recast) :- compound(E), E = int(K), integer(K), K =\= 0, catch(ccl_resolve_type(T, ptr(_, _)), _, fail), !.
cpp_eval_recast(T, E, Env, recast) :- cpp_eval_int_type(T), catch(ccl_resolve_type(T, RT), _, fail), \+ ir_bool_type(RT), cpp_eval_static_ptr(E, Env, _), !.
cpp_eval_recast(T, E, Env, K) :- catch(ccl_resolve_type(T, ptr(_, X)), _, fail), cpp_eval_scalar_pointee(X, XK), cpp_eval_static_ptr(E, Env, Y), ( catch(ccl_resolve_type(Y, base(_, [void])), _, fail) -> \+ ccl_std_at_least(26), K = from_void ; cpp_eval_scalar_pointee(Y, YK), XK \== YK, K = recast ), !.
cpp_eval_static_ptr(E, Env, X) :- E = addr(P), !, cpp_eval_type_of(P, Env, T0), cpp_eval_unref(T0, X).
cpp_eval_static_ptr(addr(id(N)), _, X) :- atom(N), catch(ccl_declared(N, X), _, fail), !.
cpp_eval_static_ptr(id(N), Env, X) :- atom(N), ( cpp_eval_type_of(id(N), Env, T0) -> true ; catch(ccl_declared(N, T0), _, fail) ), cpp_eval_unref(T0, T1), catch(ccl_resolve_type(T1, ptr(_, X)), _, fail).
cpp_eval_scalar_pointee(X, K) :- catch(ccl_resolve_type(X, R), _, fail), ccl_is_arith(R), R = base(_, S), msort(S, K).
cpp_eval_vt_type(PT) :- compound(PT), PT = ptr(_, base(_, [struct(VT, _)])), atom(VT), atom_concat(_, '.vt', VT).   % a table's slots, `struct Base.vt'
%% the dynamic class of the object a pointer names: the class whose table its `$vptr' holds, the object the outermost down the `$base' chain
cpp_eval_dynamic(Cell, Path, D, Top) :- cpp_eval_top(Path, Top), cpp_eval_load(ptr(Cell, Top), W), cpp_eval_vptr_of(W, vt(G)), atomic_list_concat([D, ''], '.vtable', G), D \== ''.
cpp_eval_top(Path, Top) :- append(Top0, [F], Path), atom(F), sub_atom(F, 0, _, _, '$base'), !, cpp_eval_top(Top0, Top).   % down every base's step, a later base's `$base$K' too (0.258)
cpp_eval_top(Path, Path).
cpp_eval_vptr_of(obj(Ps), V) :- ( memberchk('$vptr'-V0, Ps) -> V = V0 ; memberchk('$base'-W, Ps), cpp_eval_vptr_of(W, V) ).
cpp_bitcount(F, Dir, W) :- ccl_bit_builtin(F, I), ccl_bit_dir(I, Dir), ( ccl_bit_param(F, PT) -> ccl_size_of(PT, S), W is S * 8 ; W = any ).   % the inference's tables (1.6.89): the width of a typed count is its parameter's
%% the count of the argument WRAPPED TO ITS WIDTH, unsigned: the width is the builtin's own (clz, ctz, popcount are `unsigned', `l' and `ll' 64 bits) or, for the `g' forms, the argument's type;
%% zero has no leading or trailing bit: the `g' forms answer their second argument, the others are undefined and do not fold
cpp_eval_bitcount(Dir, W0, X, Rest, Env, R) :-
    cpp_eval_reduce(X, Env, XR), cpp_eval_value(XR, V), ( integer(V) ; V = big(_) ),
    ( W0 == any -> cpp_eval_width(X, Env, W) ; W = W0 ),
    (   Dir \== pop, ccl_bit_zero(V, W) -> Rest = [Fb], cpp_eval_reduce(Fb, Env, FR), cpp_eval_value(FR, R), integer(R)
    ;   ccl_bit_count(Dir, W, V, R) ).   % the count written once (1.6.89)
cpp_eval_width(X, Env, W) :- ( cpp_eval_type_of(X, Env, T0) -> true ; X = cast(T0, _) -> true ; ccl_type_of(X, T0), T0 \== unknown ),
    ccl_unref(T0, T), ccl_size_of(T, S), S > 0, W is S * 8, !.
cpp_eval_elem(arr(L), K, V) :- K >= 0, nth0(K, L, V).
cpp_eval_elem(ptr(C, Path), K, V) :- cpp_eval_padd(ptr(C, Path), K, A), cpp_eval_load(A, V).
cpp_eval_strlen(P, K, N) :- K < 1000000, cpp_eval_padd(P, K, Q), cpp_eval_load(Q, C), integer(C), ( C =:= 0 -> N = K ; K1 is K + 1, cpp_eval_strlen(P, K1, N) ).
%% the C library's function folded: by its builtin's name, in the library's own bodies, which call the builtins alone, never the program's plain call
cpp_eval_folded_fn(F, _) :- ( sub_atom(F, 0, _, _, '__builtin_') ; \+ cpp_eval_prog_frame ; nb_current('$cpp_in_lib', yes) ), !.
cpp_eval_folded_fn(F, As) :- catch('$cpp_bicall'(F, As0), _, fail), As0 == As, !.
cpp_eval_memcmp(_, _, _, K, K, 0) :- !.
cpp_eval_memcmp(P, Q, W, I, K, R) :- cpp_eval_unit(P, I, W, X), cpp_eval_unit(Q, I, W, Y), ( X < Y -> R = -1 ; X > Y -> R = 1 ; I1 is I + 1, cpp_eval_memcmp(P, Q, W, I1, K, R) ).
cpp_eval_unit(P, I, W, X) :- cpp_eval_padd(P, I, A), cpp_eval_load(A, X0), integer(X0), ( W == byte -> X0 >= -128, X0 =< 255, X is X0 /\ 255 ; X = X0 ).
cpp_eval_memchr(_, _, _, K, K, 0) :- !.
cpp_eval_memchr(P, F, Ch, I, K, V) :- ( ( F == wmemchr ; F == '__builtin_wmemchr' ) -> W = elem ; W = byte ), cpp_eval_unit(P, I, W, X), ( X =:= Ch -> cpp_eval_padd(P, I, V) ; I1 is I + 1, cpp_eval_memchr(P, F, Ch, I1, K, V) ).
cpp_eval_strcmp(P, Q, I, R) :- I < 1000000, cpp_eval_unit(P, I, byte, X), cpp_eval_unit(Q, I, byte, Y), ( X < Y -> R = -1 ; X > Y -> R = 1 ; X =:= 0 -> R = 0 ; I1 is I + 1, cpp_eval_strcmp(P, Q, I1, R) ).
cpp_eval_deref(ptr(C, Path), V) :- cpp_eval_load(ptr(C, Path), V).
cpp_eval_deref(arr(L), V) :- nth0(0, L, V).
cpp_eval_ptr_bin(Op, A, B, V) :- memberchk(Op, ['==', '!=']), ( A = '$val'(mp(_, _)) -> true ; B = '$val'(mp(_, _)) ), !, cpp_eval_value(A, X0), cpp_eval_value(B, Y0), ( X0 = mp(X, _) -> true ; X = null ), ( Y0 = mp(Y, _) -> true ; Y = null ), ( X == Y -> E = 1 ; E = 0 ), ( Op == '==' -> V = E ; V is 1 - E ).
cpp_eval_ptr_bin(Op, A, B, _) :- memberchk(Op, ['-', '<', '>', '<=', '>=']), cpp_eval_ptrish(A, ptr(C1, P1)), cpp_eval_ptrish(B, ptr(C2, P2)), C1 \== C2, cpp_eval_prog_frame, nb_current('$cpp_eval_penv', Env), is_list(Env),   % pointers to two objects (1.6.291; [expr.add]/5.3, [expr.rel]/4)
    cpp_eval_ptr_text(C1, P1, Env, T1), cpp_eval_ptr_text(C2, P2, Env, T2), !, cpp_eval_fault(unrelated(Op, T1, T2)).
cpp_eval_ptr_bin(Op, A, B, V) :- cpp_eval_ptrish(A, P), cpp_eval_ptrish(B, Q), !, cpp_eval_poff(P, Q, O1, O2),
    ( Op == '-' -> V is O1 - O2 ; memberchk(Op, ['==', '!=', '<', '>', '<=', '>=']), ccl_const_op(Op, O1, O2, V) ).
cpp_eval_ptr_bin('+', A, B, V) :- cpp_eval_ptrish(A, P), cpp_eval_value(B, K), integer(K), !, cpp_eval_padd_in(P, K, V).
cpp_eval_ptr_bin('+', A, B, V) :- cpp_eval_ptrish(B, P), cpp_eval_value(A, K), integer(K), !, cpp_eval_padd_in(P, K, V).
cpp_eval_ptr_bin('-', A, B, V) :- cpp_eval_ptrish(A, P), cpp_eval_value(B, K), integer(K), !, K1 is -K, cpp_eval_padd_in(P, K1, V).
cpp_eval_ptr_bin(Op, A, B, V) :- memberchk(Op, ['==', '!=']), ( cpp_eval_ptrish(A, _), cpp_eval_value(B, 0) ; cpp_eval_ptrish(B, _), cpp_eval_value(A, 0) ), !,   % a pointer against null: never null here
    ( Op == '==' -> V = 0 ; V = 1 ).
cpp_eval_ptrish('$val'(ptr(B, P)), ptr(B, P)).
%% ... a pointer as clang writes it, `&a[0]', by the name that the body gives its object
cpp_eval_ptr_text(cell(Id), Path, Env, T) :- member(N-'$cell'(Id0), Env), Id0 == Id, atom(N), \+ sub_atom(N, 0, _, _, '$'), !, findall(S, ( member(X, Path), ( integer(X) -> atomic_list_concat(['[', X, ']'], S) ; X == '$past' -> S = ' + 1' ; \+ sub_atom(X, 0, _, _, '$'), atom_concat('.', X, S) ) ), Ss), atomic_list_concat(['&', N|Ss], T).
%% two pointers compared or subtracted: into the same array, the last step of their paths; else equal or not
cpp_eval_poff(ptr(C, P1), ptr(C, P2), O1, O2) :- append(Pre, [O1], P1), append(Pre, [O2], P2), integer(O1), integer(O2), !.
cpp_eval_poff(ptr(C, P1), ptr(C, P2), 0, 0) :- P1 == P2, !.
cpp_eval_poff(ptr(C, P1), ptr(C, P2), O1, O2) :- ( append(P2, ['$past'], P1) -> O1 = 1, O2 = 0 ; append(P1, ['$past'], P2), O1 = 0, O2 = 1 ), !.
cpp_eval_poff(_, _, 0, 1).
%% a pointer moved past its array's end or before its first element is no constant ([expr.add]/4.3, [expr.const]/5.8; 1.6.214): `constexpr const int *p = ar + 4;' over three elements was taken
cpp_eval_padd_in(P, K, V) :- cpp_eval_padd(P, K, V0), ( K =\= 0, cpp_eval_ptr_past(V0, I, N) -> cpp_eval_fault(beyond(I, N)) ; V = V0 ).
cpp_eval_ptr_past(ptr(C, Path), I, N) :- append(Pre, [I], Path), !, integer(I), cpp_eval_unfaulted(catch(cpp_eval_load(ptr(C, Pre), arr(L)), _, fail)), length(L, N), ( I < 0 -> true ; I > N ).
cpp_eval_padd(ptr(cell(Id), ['$cookie']), K, P) :- cpp_eval_cookie(Id, Ck), !, ( K =:= 0 -> P = ptr(cell(Id), ['$cookie']) ; K =:= Ck -> P = ptr(cell(Id), ['$elems', 0]) ).   % a cookie block's start: itself, or its first element past the cookie (0.258)
cpp_eval_padd(ptr(cell(Id), ['$elems', 0]), K, ptr(cell(Id), ['$cookie'])) :- K < 0, cpp_eval_cookie(Id, Ck), K =:= -Ck, !.   % ... and back from the first element, `(char *)p - 8'
cpp_eval_padd(P, 0, P) :- P = ptr(_, _), !.
%% ... A SINGLE OBJECT IS AN ARRAY OF ONE ([basic.compound]/3, [expr.add]/4; 1.6.291): `&x + 1' is a place past it, which no read takes, and `&x + 2' none
cpp_eval_padd(ptr(C, Path), K, ptr(C, Path1)) :- append(Path1, ['$past'], Path), !, ( K =:= -1 -> true ; cpp_eval_prog_frame, K1 is K + 1, cpp_eval_fault(lone(K1)) ).
cpp_eval_padd(ptr(C, Path), K, P) :- \+ ( append(_, [L], Path), integer(L) ), \+ memberchk('$cookie', Path), cpp_eval_prog_frame, !, ( K =:= 1 -> append(Path, ['$past'], Path1), P = ptr(C, Path1) ; cpp_eval_fault(lone(K)) ).
cpp_eval_padd(ptr(C, Path), K, ptr(C, Path1)) :- append(Pre, [Last], Path), integer(Last), !, L1 is Last + K, append(Pre, [L1], Path1).
cpp_eval_padd(ptr(C, []), 0, ptr(C, [])).                                                                     % `p + 0', `p[0]' on a pointer to a scalar
cpp_eval_cookie(Id, Ck) :- cpp_ec_get(Id, W), W = obj(Ps), memberchk('$ck'-Ck, Ps), !.
cpp_eval_add(P, K, V) :- P = ptr(_, _), !, ( cpp_eval_prog_frame -> cpp_eval_padd_in(P, K, V) ; cpp_eval_padd(P, K, V) ).
cpp_eval_add(flt(FK, X), K, V) :- !, cpp_eval_fbin('+', flt(FK, X), K, V).   % `x++' over a floating x (0.258)
cpp_eval_add(A, K, V) :- ccl_const_op('+', A, K, V).
cpp_eval_binop(Op, _, L, _, RV, _, V) :- L = ptr(_, _), !, ( Op == '+' -> K = RV ; Op == '-' -> K is -RV ), ( cpp_eval_prog_frame -> cpp_eval_padd_in(L, K, V) ; cpp_eval_padd(L, K, V) ).
cpp_eval_binop(Op, _, L, _, RV, _, V) :- ( L = flt(_, _) ; RV = flt(_, _) ), !, cpp_eval_fbin(Op, L, RV, V).   % `x += 0.5' (0.258)
cpp_eval_binop(Op, P, L, E, RV, Env, V) :- cpp_eval_values_op(Op, P, L, E, RV, Env, V).
cpp_eval_scalar(V) :- ( integer(V) ; V = big(_) ), !.
%% AGGREGATES IN A CONSTEXPR BODY (0.97): a local ARRAY or STRUCT is a VALUE of the environment -- `arr(Elems)' of
%% values, `obj([Name-Value ...])' over the struct's data members in order -- built from its braced initializer (an
%% item by position, `.f = e' by name, a nested brace for a nested aggregate, what is left value-initialized to zero),
%% read and written through a PLACE (`a[i]', `p.x', `g[1][2]', `ps[i].y': cpp_eval_place, cpp_eval_store), and a
%% file-scope `const' aggregate with a constant initializer is such a value too (`'$cpp_gagg:N'', recorded where its
%% declaration item is walked), so `table[i]' folds inside a body and `table[2]' as a template argument or a bound.
%% A `switch' runs from the matching case label -- or default -- through the fallthrough to a `break'; a range-for
%% over an array binds each element in turn. A POINTER stays outside: the call stays a call (named, not done).
cpp_eval_init_term(V, int(V)) :- cpp_eval_scalar(V), !.
cpp_eval_init_term(flt(K, nan(S)), T) :- !, memberchk(K-Ty, [double-[double], float-[float], half-['_Float16'], wide-[long, double]]), T0 = cast(base([], Ty), call(id('__builtin_nan'), [str([])])), ( S =:= 1 -> T = neg(T0) ; T = T0 ).   % a NaN (1.6.290)
cpp_eval_init_term(flt(double, X), float(X)) :- !.   % a floating member's value as its literal (0.258)
cpp_eval_init_term(flt(float, X), cast(base([], [float]), float(X))) :- !.
cpp_eval_init_term(flt(wide, X), T) :- !, cpp_eval_wide_term(X, T).   % (1.6.193)
cpp_eval_init_term(arr(L), init(Items)) :- !, cpp_eval_init_items(L, Items).
cpp_eval_init_term(obj(Ps), init(Items)) :- !, findall(X, member(_-X, Ps), Xs), cpp_eval_init_items(Xs, Items).
cpp_eval_init_term(uni(F-V, Ms), init([item(Ds, T)])) :- !, cpp_eval_init_term(V, T), ( Ms = [member(_, F, _)|_] -> Ds = [] ; Ds = [field(F)] ).   % a union by its active member (1.6.196)
cpp_eval_init_term(ptr(cell(Id), [K]), T) :- integer(K), cpp_ec_str(Id), cpp_ec_get(Id, arr(L)), append(Cs0, [0], L), !, ( member(C0, Cs0), C0 < 0 -> findall(C, ( member(C1, Cs0), C is C1 /\ 255 ), Cs) ; Cs = Cs0 ),   % A POINTER INTO A STRING LITERAL is the literal, at its offset (0.112): `constexpr string_view g{"hello"}'
    ( K =:= 0 -> T = str(Cs) ; T = addr(index(str(Cs), int(K))) ).   % an element's address, so that no word of an integer added to a string is said (1.6.196)
cpp_eval_init_term(ptr(cell(Id), [K]), T) :- integer(K), cpp_ec_lit(Id, W), W \== str, !,   % ... and into a wide one, as that literal (0.115)
    ( K =:= 0 -> T = W ; T = bin('+', W, int(K)) ).
%% ... AN ADDRESS WITHIN A NAMED OBJECT OF STATIC STORAGE is written by the object's name (1.6.196): `big(k, k + 3)' over a constexpr array k is
%% `k + 1', and a member's or an element's the path to it; a local's object is no constant's address. A function pointer is its function
cpp_eval_init_term(ptr(cell(Id), Path), T) :- atom_concat('$cpp_gcell_of:', Id, OK), nb_current(OK, ON), ( ON = local(N) -> ccl_locals_hold(N) ; N = ON, \+ ccl_locals_hold(N) ), !, ( append(P0, [K], Path), integer(K) -> cpp_eval_path_term(P0, id(N), B), ( K =:= 0 -> T = B ; T = bin('+', B, int(K)) ) ; cpp_eval_path_term(Path, id(N), B), T = addr(B) ).
cpp_eval_init_term(fn(F), id(F)) :- !.
cpp_eval_init_term(mp(K, T), cast(T, long(K))) :- !.   % (1.6.285)
%% every value is spelled, or the whole fails: a value it cannot spell -- a pointer to a local's cell -- had been DROPPED,
%% and the items after it moved up a member (`{ ptr 4, i64 0 }' for a string_view whose size is 4)
cpp_eval_init_items([], []).
cpp_eval_init_items([X|Xs], [item([], T)|Ts]) :- cpp_eval_init_term(X, T), !, cpp_eval_init_items(Xs, Ts).
cpp_eval_path_term([], E, E).
cpp_eval_path_term([S|Ss], E0, E) :- ( integer(S) -> E1 = index(E0, int(S)) ; E1 = member(E0, S) ), cpp_eval_path_term(Ss, E1, E).
ccl_locals_hold(N) :- nb_getval('$ccl_scope', Fs), ccl_frame_with(Fs, N, _).
cpp_eval_agg_kind(T, arr(B, ET)) :- ccl_resolve_type(T, arr(B, ET)), !.
cpp_eval_agg_kind(T, obj(Ms)) :- ccl_resolve_type(T, T1), ( T1 = base(_, [struct(_, Ms0)]), Ms0 \== none ; T1 = base(_, [class(_, _, _, _)]) ), !, ccl_members_of(T1, Ms).
cpp_eval_agg_kind(T, uni(Ms)) :- ccl_resolve_type(T, base(_, [union(_, Ms0)])), is_list(Ms0), !, ccl_data_members(Ms0, Ms).   % A UNION (0.234): its value the ACTIVE member, `uni(F-V, Members)', or none -- its data members alone, a union class's `union_tag' mark dropped (0.257: libc++ 22's `__rep', the mark taken for its first member)
cpp_eval_init(T, Init, Env0, Env, V) :- cpp_eval_agg_kind(T, K), !, cpp_eval_agg_init(K, Init, Env0, Env, V).
cpp_eval_init(T, Init, Env, Env, P) :- cpp_eval_ref_type(T), ( Init = init([item(_, E)]) -> true ; E = Init ), E \= init(_), E \== none, \+ cpp_eval_address_item(E, T, Env), !, cpp_eval_arg(T, E, Env, '$val'(P)).   % A REFERENCE MEMBER BINDS ITS ITEM (0.168): its slot holds the item's address (a prvalue's in a cell of its own), as the lowering binds it (ir_init_sub); a closure's item is that address already
cpp_eval_init(_, none, Env, Env, 0) :- !.
cpp_eval_init(_, init([]), Env, Env, 0) :- !.
cpp_eval_init(T, init([item(_, E)]), Env0, Env, V) :- !, cpp_eval_effect(E, Env0, Env, V0), cpp_eval_simple(V0), cpp_eval_num_to(T, V0, V).   % a braced scalar
cpp_eval_init(T, E, Env0, Env, V) :- cpp_eval_effect(E, Env0, Env, V0), cpp_eval_simple(V0), cpp_eval_num_to(T, V0, V).
cpp_eval_num_to(T, V0, V) :- ( V0 = flt(_, _) -> true ; catch(cpp_eval_float_kind(T, _), _, fail) ), !, cpp_eval_conv_ptr(T, none, [], V0, V).   % an item of its member's type: `{1.5, 2}' into two doubles (0.258)
cpp_eval_num_to(T, V0, V) :- ( integer(V0) ; V0 = big(_) ), nb_getval('$cpp_in_lib', no), catch(cpp_eval_int_type(T), _, fail), !, ccl_w_cast(T, V0, V).   % ... an integer to its item's integer type (1.6.300)
cpp_eval_num_to(_, V, V).
%% AN ADDRESS ITEM of a reference member -- the item a closure gives a capture by reference, `&x' or `this' -- is a
%% pointer to the referent's type, as the lowering tells it (ir_address_item/2): the slot takes the pointer as it is.
%% Where a type is not known, `&x' for a reference to no pointer is one (no valid initializer is). (0.168)
cpp_eval_address_item(V, T, Env) :- T =.. [_, _, R], cpp_eval_item_pointee(V, Env, E), cpp_eval_core(E, U), cpp_eval_core(R, U1), !, U == U1.
cpp_eval_address_item(addr(_), T, _) :- T =.. [_, _, R], \+ ccl_resolve_type(R, ptr(_, _)).
cpp_eval_item_pointee(addr(X), Env, E) :- !, cpp_eval_type_of(X, Env, XT), ( cpp_eval_ref_type(XT) -> XT =.. [_, _, E] ; E = XT ).
cpp_eval_item_pointee(V, Env, E) :- cpp_eval_type_of(V, Env, VT), ccl_resolve_type(VT, ptr(_, E)).
cpp_eval_core(T, U) :- catch(ccl_type_canon(T, K), _, fail), cpp_eval_core_(K, U).
cpp_eval_core_(base(_, S), base([], S)) :- !.
cpp_eval_core_(ptr(K), ptr(K1)) :- !, cpp_eval_core_(K, K1).
cpp_eval_core_(K, K).
cpp_eval_simple(V) :- ( cpp_eval_scalar(V) ; V = ptr(_, _) ; V = fn(_) ; V = flt(_, _) ; V = mp(_, _) ), !.   % a scalar, a POINTER or a FUNCTION POINTER (0.164): `__parse_number_result{__begin, __value}' holds a pointer
cpp_eval_zeroed(arr(L), arr(Z)) :- !, findall(Y, ( member(X, L), cpp_eval_zeroed(X, Y) ), Z).
cpp_eval_zeroed(obj(Ps), obj(Zs)) :- !, findall(N-Y, ( member(N-X, Ps), cpp_eval_zeroed(X, Y) ), Zs).
cpp_eval_zeroed(uni(_, Ms), uni(F-Z, Ms)) :- Ms = [member(MT, F, _)|_], !, cpp_eval_zero(MT, Z).   % A ZEROED UNION'S FIRST MEMBER IS ZERO AND ACTIVE ([dcl.init]/6.4; 0.257): libc++ 22's `__rep_ = __rep()' through the desugaring's zeroing made the union 0, and no member of it could be stored
cpp_eval_zeroed(_, 0).
cpp_eval_agg_init(arr(B, ET), Init, Env0, Env, arr(L)) :- ( Init == none ; Init == init([]) ), !, Env = Env0, cpp_eval_expr(B, Env0, K), integer(K), cpp_eval_zero(ET, Z), length(L, K), cpp_eval_all(L, Z).
%% AN ARRAY OF CHARACTERS MADE OF A LITERAL (1.6.196; [dcl.init.string]/1, /3), its bound's rest zero: `constexpr char buf[] = "text";' was no value
cpp_eval_agg_init(arr(B, ET), init([item([], S)]), Env0, Env, V) :- cpp_eval_text_lit(S, _), catch(ccl_is_integer(ET), _, fail), !, cpp_eval_agg_init(arr(B, ET), S, Env0, Env, V).
cpp_eval_agg_init(arr(B, ET), S, Env, Env, arr(L)) :- cpp_eval_text_lit(S, Us1), !, cpp_eval_text_units(Us1, ET, Us0), append(Us0, [0], Us), length(Us, N0),
    ( B == none -> L = Us ; cpp_eval_expr(B, Env, K), integer(K), ( K >= N0 -> P is K - N0, length(Pad, P), cpp_eval_all(Pad, 0), append(Us, Pad, L) ; length(L, K), append(L, _, Us) ) ).
cpp_eval_agg_init(arr(B, ET), init(Items0), Env0, Env, arr(L)) :- !, cpp_eval_items(Items0, ET, Env0, Env, L0), length(L0, N0),
    ( B == none -> K = N0 ; cpp_eval_expr(B, Env0, K), integer(K), K >= N0 ), P is K - N0, cpp_eval_zero(ET, Z), length(Pad, P), cpp_eval_all(Pad, Z), append(L0, Pad, L).
cpp_eval_agg_init(arr(B, ET), E, Env0, Env, arr(L)) :- cpp_eval_effect(E, Env0, Env, V), !,   % ... and a string literal, an array of characters' ([dcl.init.string]/1; 1.6.196): `constexpr char c[3] = "ab"; static_assert(c[1] == 'b');'
    V = arr(L0), length(L0, N0), ( B == none -> K = N0 ; cpp_eval_expr(B, Env0, K), integer(K) ),
    ( K =< N0 -> length(L, K), append(L, _, L0) ; P is K - N0, length(Pad, P), cpp_eval_all(Pad, 0), append(L0, Pad, L) ).
cpp_eval_agg_init(obj(Ms), Init, Env, Env, obj(Ps)) :- ( Init == none ; Init == init([]) ), !, cpp_eval_members_zero(Ms, Ps).
cpp_eval_agg_init(uni(Ms), Init, Env, Env, uni(none, Ms)) :- ( Init == none ; Init == init([]) ), !.   % A UNION'S VALUE IS ITS ACTIVE MEMBER (0.234; [class.union]/2): none until one is written,
cpp_eval_agg_init(uni(Ms), init([item([], E)]), Env0, Env, uni(F-V, Ms)) :- Ms = [member(MT, F, _)|_], !, cpp_eval_init(MT, E, Env0, Env, V).   % ... a braced item the first member's
cpp_eval_agg_init(uni(Ms), init([item([field(F)], E)]), Env0, Env, uni(F-V, Ms)) :- !, memberchk(member(MT, F, _), Ms), cpp_eval_init(MT, E, Env0, Env, V).   % ... a designated one the member it names (0.257; [dcl.init.aggr]/3.1: `UU u{.i = 3}')
%% ONE ITEM OF THE RECORD ITSELF IN THE BRACES IS THE RECORD'S VALUE ([dcl.init.list]/3.2; 1.6.218): `static constexpr A r{make()};' in a class template gave `r.v[3]' 0, where the call was the first member's item
cpp_eval_agg_init(obj(Ms), init([item([], E)]), Env0, Env, V) :- compound(E), memberchk(E, [call(_, _), id(_), member(_, _), index(_, _), deref(_), cond(_, _, _)]), catch(( ( E = call(id(F), _), atom(F), cpp_eval_ret_type(F, ET) -> true ; cpp_eval_type_of(E, Env0, ET) ), ET \== unknown, ccl_unref(ET, ET1), cpp_eval_agg_kind(ET1, obj(Ms1)), Ms1 == Ms ), _, fail),
    cpp_eval_effect(E, Env0, Env, V0), ( V0 = obj(_) -> V = V0 ; V0 = ptr(_, _), cpp_eval_load(V0, V), V = obj(_) ), !.
cpp_eval_agg_init(obj(Ms), init(Items), Env0, Env, obj(Ps)) :- !, cpp_eval_members_zero(Ms, Ps0), cpp_eval_fields(Items, Ms, 0, Ps0, Env0, Env, Ps).
cpp_eval_agg_init(obj(Ms), compound_lit(_, I), Env0, Env, V) :- !, cpp_eval_agg_init(obj(Ms), I, Env0, Env, V).
cpp_eval_agg_init(obj(_), E, Env0, Env, V) :- cpp_eval_effect(E, Env0, Env, V), V = obj(_).
cpp_eval_text_lit(S, Us) :- nonvar(S), ( S = str(_) ; S = u8str(_) ; S = wstr(_) ; S = u16str(_) ; S = u32str(_) ), ccl_lit_units(S, Us).
%% ... EACH UNIT AS ITS ELEMENT'S TYPE HOLDS IT (1.6.214): a plain char's `\xff' is -1 where the target's char is signed
cpp_eval_text_units(Us, ET, Vs) :- ( member(U, Us), U > 127 -> findall(V, ( member(U1, Us), ccl_w_cast(ET, U1, V) ), Vs) ; Vs = Us ), !.
cpp_eval_items([], _, Env, Env, []).
cpp_eval_items([item([], E)|Is], ET, Env0, Env, [V|Vs]) :- cpp_eval_init(ET, E, Env0, Env1, V), cpp_eval_items(Is, ET, Env1, Env, Vs).
cpp_eval_fields([], _, _, Ps, Env, Env, Ps).
cpp_eval_fields([item([], E)|Is], Ms, I, Ps0, Env0, Env, Ps) :- E \= init(_), nth0(I, Ms, member(MT, F, _)), cpp_eval_agg_kind(MT, arr(B, ET)), \+ ( cpp_eval_text_lit(E, _), catch(ccl_is_integer(ET), _, fail) ),   % a character array's literal is the array's own (1.6.214): `constexpr E e{4, "IV"}' over a `char s[3]' held the literal's address as s[0], and a loop over it was computed so, with no word
    cpp_eval_effect(E, Env0, Env1, V0), V0 \= arr(_), !,   % BRACE ELISION (0.164): `array<T, N>{a, b}' -- an array member given an item that is no braced list and no array takes the items that follow
    cpp_eval_expr(B, Env1, K), integer(K), K1 is K - 1, cpp_eval_take(K1, Is, Taken, Rest), cpp_eval_items(Taken, ET, Env1, Env2, Vs0),
    cpp_eval_zero(ET, Z), length(Vs0, N0), Pad is K - 1 - N0, length(PadL, Pad), cpp_eval_all(PadL, Z), append([V0|Vs0], PadL, L),
    cpp_eval_put_field(F, arr(L), Ps0, Ps1), I1 is I + 1, cpp_eval_fields(Rest, Ms, I1, Ps1, Env2, Env, Ps).
cpp_eval_fields([item(Ds, E)|Is], Ms, I0, Ps0, Env0, Env, Ps) :-
    ( Ds = [field(F)|_] -> nth0(I, Ms, member(MT, F, _)) ; Ds == [], I = I0, nth0(I, Ms, member(MT, F, _)) ),
    cpp_eval_init(MT, E, Env0, Env1, V0), ( nth0(I, Ms, member(_, _, W)), W \== none -> cpp_eval_bits(MT, W, V0, V) ; V = V0 ), cpp_eval_put_field(F, V, Ps0, Ps1), I1 is I + 1, cpp_eval_fields(Is, Ms, I1, Ps1, Env1, Env, Ps).   % a bit-field's item of its width (1.6.196)
cpp_eval_take(0, Is, [], Is) :- !.
cpp_eval_take(_, [], [], []) :- !.
cpp_eval_take(K, [I|Is], [I|Ts], Rest) :- K1 is K - 1, cpp_eval_take(K1, Is, Ts, Rest).
cpp_eval_members_zero([], []).
cpp_eval_members_zero([member(MT, N, _)|Ms], [N-Z|Ps]) :- cpp_eval_zero(MT, Z), cpp_eval_members_zero(Ms, Ps).
cpp_eval_zero(T, V) :- cpp_eval_agg_kind(T, K), !, cpp_eval_agg_init(K, none, [], _, V).
cpp_eval_zero(_, 0).
cpp_eval_all([], _).
cpp_eval_all([Z|L], Z) :- cpp_eval_all(L, Z).
cpp_eval_placeish(id(_)).
%% ... AN ELEMENT AND A MEMBER THROUGH ANY POINTER ([expr.sub]/2, [expr.ref]/2; 1.6.214): `m[i][j] = 1' over a class whose operator[] gives a row's address,
%% `at(p)[0]++' and `self()->n = 4' were no assignments, and the function no constant, `static assertion expression is not an integral constant expression'
cpp_eval_placeish(index(_, _)).
cpp_eval_placeish(member(P, _)) :- cpp_eval_placeish(P).
cpp_eval_placeish(arrow(_, _)).
cpp_eval_placeish(ccast(_, ref(_, _), P)) :- cpp_eval_placeish(P).   % `const_cast<int &>(a) = 2' (1.6.291)
cpp_eval_placeish(cast(ref(_, _), P)) :- cpp_eval_placeish(P).
cpp_eval_placeish(deref(_)).   % EVERY `*p' IS A PLACE (0.258; [expr.unary.op]/1), its address the pointer's value: `*(unsigned long *)(raw + 0) = n', an array new's cookie, and `*(p + 1) = v' were no assignment
%% ... a conditional of two places, a comma's right side, an assignment and a prefix step ([expr.cond]/4, [expr.comma]/1, [expr.ass]/1, [expr.pre.incr]/1; 1.6.300): `int &q = c ? x : y; q = 9;' and `return c ? a : b;' of a function that returns a
%% reference bound a copy of the value, so a write through it was lost, and the constant was another value than the run time's, with no word
cpp_eval_placeish(cond(_, A, B)) :- cpp_eval_placeish(A), cpp_eval_placeish(B).
cpp_eval_placeish(comma(_, B)) :- cpp_eval_placeish(B).
cpp_eval_placeish(preinc(P)) :- cpp_eval_placeish(P).
cpp_eval_placeish(predec(P)) :- cpp_eval_placeish(P).
cpp_eval_placeish(assign(_, P, _)) :- cpp_eval_placeish(P).
cpp_eval_placeish('$at'(_, _)).
cpp_eval_placeish(call(id(F), _)) :- cpp_eval_ref_fn(F).   % A CALL OF A FUNCTION THAT RETURNS A REFERENCE IS A PLACE TO STORE THROUGH (0.201): `__partial_sums[__i] = __running_sum;' over a std::array in <mdspan>'s `__static_partial_sums', and `constexpr std::array<int, 3> r = f();' over such a store was a run-time initialization
%% THE ADDRESS OF A PLACE (0.99): a name's cell (an alias: what it aliases; a const global: a cell holding its value, one
%% per fold), an element (the array's address one step deeper, or a pointer's value stepped), a member, `p->f', `*p'
cpp_eval_addr(id(N), Env, A) :- memberchk(N-B, Env), !, ( B = '$cell'(Id) -> A = ptr(cell(Id), []) ; B = '$alias'(A) ).
cpp_eval_addr(id(N), _, A) :- nb_current('$cpp_cx_seen', yes), cpp_global_ref(N, A0), !, A = A0.   % a constexpr reference's referent (1.6.196)
cpp_eval_addr(id(N), _, ptr(cell(Id), [])) :- cpp_global_agg(N, V), ( ccl_locals_hold(N) -> atom_concat('$cpp_lcell:', N, GK), ON = local(N) ; atom_concat('$cpp_gcell:', N, GK), ON = N ),
    ( nb_current(GK, Id0), cpp_ec_get(Id0, V0), V0 == V -> Id = Id0 ; cpp_ec_new(V, Id), nb_setval(GK, Id), atom_concat('$cpp_gcell_of:', Id, OK), nb_setval(OK, ON) ).
cpp_eval_addr(index(P, I), Env, A) :- cpp_eval_expr(I, Env, K), integer(K),
    (   cpp_eval_addr(P, Env, ptr(C, Path)), cpp_eval_shape(ptr(C, Path), arr(_)) -> append(Path, [K], Path1), A = ptr(C, Path1)
    ;   cpp_eval_expr(P, Env, PV), PV = ptr(_, _), cpp_eval_padd(PV, K, A) ).
cpp_eval_addr(member(P, F), Env, A) :- cpp_eval_addr(P, Env, ptr(C, Path)), cpp_eval_shape(ptr(C, Path), W), cpp_eval_has_members(W), cpp_eval_member_path(W, Path, F, Path1), cpp_eval_ref_through(member(P, F), Env, ptr(C, Path1), A).
cpp_eval_addr(arrow(P, F), Env, A) :- cpp_eval_expr(P, Env, A0), ( A0 == 0 -> cpp_eval_fault(null_field) ; A0 = ptr(C, Path) ), cpp_eval_shape(ptr(C, Path), W), cpp_eval_has_members(W), cpp_eval_member_path(W, Path, F, Path1), cpp_eval_ref_through(arrow(P, F), Env, ptr(C, Path1), A).
%% `x.*pm' AND `p->*pm' OVER A POINTER TO A DATA MEMBER (1.6.196; [expr.mptr.oper]/4, [expr.const]): the desugaring's address, the object's bytes and
%% the member's offset, is the member that the class has there (cpp_eval_offset_path/4): `constexpr int mv = pp.*mp;' was no constant
cpp_eval_addr(deref(X), Env, A) :- cpp_eval_memptr_addr(X, Env, A0), !, A = A0.
cpp_eval_addr(deref(P), Env, A) :- cpp_eval_expr(P, Env, A), ( A == 0 -> cpp_eval_fault(null) ; A = ptr(_, _) ).
cpp_eval_addr(move(E), Env, A) :- cpp_eval_addr(E, Env, A).
cpp_eval_addr('$at'(A, _), _, A).
cpp_eval_addr(cond(C, X, Y), Env, A) :- cpp_eval_placeish(X), cpp_eval_placeish(Y), !, cpp_eval_effect(C, Env, Env1, CV), ( \+ cpp_eval_false(CV) -> cpp_eval_addr(X, Env1, A) ; cpp_eval_addr(Y, Env1, A) ).
cpp_eval_addr(comma(X, Y), Env, A) :- cpp_eval_placeish(Y), !, cpp_eval_effect(X, Env, Env1, _), cpp_eval_addr(Y, Env1, A).
cpp_eval_addr(E, Env, A) :- ( E = preinc(P), E1 = preinc(P1) ; E = predec(P), E1 = predec(P1) ; E = assign(Op, P, R), E1 = assign(Op, P1, R) ), cpp_eval_placeish(P), !, ( cpp_eval_moves(P) -> cpp_eval_once(P, Env, P1) ; P1 = P ), cpp_eval_effect(E1, Env, Env1, _), cpp_eval_addr(P1, Env1, A).
cpp_eval_addr(ccast(_, T, E), Env, ptr(C, Path1)) :- cpp_eval_ref_type(T), cpp_eval_addr(E, Env, ptr(C, Path)), cpp_eval_base_path(T, E, Env, Hops), !, append(Path, Hops, Path1).   % A CAST TO A BASE'S REFERENCE names the base sub-object (0.168): libc++'s `std::get<I>(t)' is `static_cast<__tuple_leaf<I, T> &>(t.__base_).get()', the I-th leaf a later base of `__tuple_impl', and the cast named the whole object, which has no `__value_' of its own
cpp_eval_addr(ccast(_, T, E), Env, A) :- cpp_eval_ref_type(T), cpp_eval_addr(E, Env, A).
cpp_eval_addr(ccast(_, T, E), Env, A) :- cpp_eval_ref_type(T), cpp_eval_temp_type(E, _), cpp_eval_arg(T, E, Env, V0), cpp_eval_conv_val(T, E, Env, V0, '$val'(A)).   % a temporary's base (1.6.214): `static_cast<const B &>(mk()).b'
cpp_eval_addr(cast(T, E), Env, A) :- cpp_eval_ref_type(T), cpp_eval_addr(E, Env, A).
cpp_eval_addr(id(N), Env, ptr(cell(Id), [])) :- \+ memberchk(N-_, Env), cpp_eval_static_cell(N, Id).
cpp_eval_addr(stmt_expr(block(Ss)), Env, A) :- append(Ss0, [expr(_, id(N))], Ss), !, cpp_eval_stmts(Ss0, Env, Env1, next), cpp_eval_addr(id(N), Env1, A).   % a temporary that its statement expression builds and names (1.6.196): `R(x).v()' in a constexpr body, over a class with a constexpr destructor, whose flag is set there, was no constant
cpp_eval_addr(call(id(F), Args), Env, A) :- cpp_eval_ref_fn(F), cpp_eval_fn(F, Params, Ss), !, cpp_eval_args(Params, Args, Env, Args1), cpp_eval_call_of(Args, F, Params, Ss, Args1, A), A = ptr(_, _).   % a call of a function that returns a reference: its referent (0.168)
cpp_eval_char_ptr(CT) :- catch(ccl_resolve_type(CT, ptr(_, base(_, [char]))), _, fail).
cpp_eval_memptr_addr(cast(PT, bin('+', cast(CT, O), cast(_, PM))), Env, ptr(C, Path1)) :- cpp_eval_char_ptr(CT), cpp_eval_stype(PM, Env, PMT), catch(ccl_resolve_type(PMT, memptr(_, _, _)), _, fail), cpp_eval_expr(O, Env, ptr(C, Path)), cpp_eval_expr(PM, Env, K0), ( K0 = mp(K, _) -> true ; K = K0 ), integer(K),
    cpp_eval_stype(O, Env, OT), ccl_resolve_type(OT, ptr(_, ObT)), ccl_resolve_type(PT, ptr(_, MT)), cpp_eval_offset_path(ObT, K, MT, P1), append(Path, P1, Path1).
cpp_eval_offset_path(T, K, MT, [F|P]) :- cpp_eval_agg_kind(T, obj(Ms)), member(member(T1, F, none), Ms), atom(F), catch(ccl_offsetof(T, id(F), O), _, fail), integer(O), O =< K, ccl_size_of(T1, S), K < O + S,
    (   O =:= K, catch(ccl_type_canon(T1, C1), _, fail), cpp_eval_core_(C1, U), catch(ccl_type_canon(MT, C2), _, fail), cpp_eval_core_(C2, U2), U == U2 -> P = []
    ;   K1 is K - O, cpp_eval_offset_path(T1, K1, MT, P) ), !.
%% an object whose members an address goes into: a class's, and a union's, through its active member or one written next (0.234)
cpp_eval_has_members(obj(_)).
cpp_eval_has_members(uni(_, _)).
%% A FIRST BASE'S MEMBER THROUGH THE DERIVED OBJECT (0.257): the desugaring writes no cast to a first base, which lies at the object's
%% own address, so a pointer of the base's type may name the derived object -- `Base *b = &d' is `&d' -- and its member, `b->$vptr',
%% is the base's, down the `$base' chain
cpp_eval_member_path(obj(Ps), Path, F, Path1) :- \+ memberchk(F-_, Ps), memberchk('$base'-W, Ps), !, append(Path, ['$base'], Path0), cpp_eval_member_path(W, Path0, F, Path1).
cpp_eval_member_path(_, Path, F, Path1) :- append(Path, [F], Path1).
%% AN OBJECT WITHIN ITS LIFETIME (0.234; C++26 [meta.const.eval], `__builtin_is_within_lifetime'): a union's member is
%% where it is the active one; any other object the pointer reaches is
cpp_eval_alive(ptr(cell(Id), Path)) :- append(Pre, [F], Path), atom(F), cpp_eval_load(ptr(cell(Id), Pre), uni(U, _)), !, U = G-_, G == F.
cpp_eval_alive(ptr(cell(Id), Path)) :- cpp_ec_get(Id, W), W \= '$unseen'(_), cpp_eval_at(W, Path, _).
%% A CLASS'S STATIC CONSTANT AS A PLACE (0.164): `basic_format_string's `__types_' and `__handles_', whose `.data()' the
%% check hands its context -- the static's initializer desugared in its class, its type resolved there, its value built
%% by the evaluator (the handles by the lambdas called in place) into a cell once per unit (`'$cpp_scell'(Name, Id)'),
%% the statement's register of temporaries set aside while it is desugared
cpp_eval_static_cell(N, Id) :- '$cpp_scell'(N, Id0), !, Id = Id0.
cpp_eval_static_cell(N, Id) :- atom(N), cpp_static_split(N, C, SN), '$cpp_sinit'(C, SN, Init), ccl_declared(N, T0), nonvar(T0), !, cpp_asked_once(cell(N), cpp_eval_static_made(N, C, Init, T0, Id)).
cpp_eval_static_made(N, C, Init, T0, Id) :-
    ccl_global('$cpp_temps', Ts, none), nb_setval('$cpp_temps', none),
    (   Init = init(_), cpp_static_cell_ctor(C, T0), cpp_static_cell_made(C, T0, Init, V) -> nb_setval('$cpp_temps', Ts)   % braces over a class that has constructors are one's call (1.6.300): `static constexpr std::string_view v{"char"};' had the size 0 in a constant, with no word
    ;   Init = init(_), cpp_static_cell_ctor(C, T0) -> nb_setval('$cpp_temps', Ts), fail   % ... and no list of its members where the constructor is not walked yet (1.6.300): `int z[m];' over `static const int m = K::p.in.v;' had the bound 0 and m the value 0, WITH NO WORD, in every version
    ;   Init = init(_), once(catch(cpp_isolated(cpp_in_class(C, ( cpp_type(T0, T9), cpp_size_by_init(T9, Init, T), cpp_elem_class(T, EC), ( cpp_has_ctors(EC) -> true ; cpp_class_with_members(EC) ), cpp_const_array(T, Init, V) ))), error(not_lowered(_), _), fail)) -> nb_setval('$cpp_temps', Ts)   % an array of class objects (1.6.196)
    ;   once(catch(cpp_isolated(cpp_in_class(C, ( cpp_type(T0, T), cpp_static_init_walk(C, Init, I0) ))), error(not_lowered(_), _), fail)) -> nb_setval('$cpp_temps', Ts), ( cpp_eval_init(T, I0, [], _, V) -> true ; cpp_static_cell_made(C, T0, Init, V) )
    ;   nb_setval('$cpp_temps', Ts), fail ),
    cpp_ec_new(V, Id), assertz('$cpp_scell'(N, Id)).
%% ... its names are the class's (1.6.300): `static constexpr int r = pf(2);' calls the class's own pointer
cpp_static_init_walk(C, E, E1) :- nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), E \= init(_), cpp_static_calls_own(C, E), !, cpp_expr(C, E, E1).
cpp_static_init_walk(_, E, E1) :- cpp_init_expr(E, E1).
cpp_static_calls_own(C, E) :- ck_sub_term(X, E), compound(X), X = call(F0, _), ( F0 = id(F) ; F0 = deref(id(F)) ; F0 = paren(deref(id(F))) ), atom(F), catch('$cpp_sinit'(D, F, _), _, fail), ( D == C -> true ; catch(cpp_derives(C, D), _, fail) ), !.
cpp_static_cell_ctor(C, T0) :- nb_getval('$cpp_in_lib', no), catch(cpp_in_class(C, ( cpp_type(T0, T), cpp_class_of_type(T, TC) )), _, fail), cpp_has_ctors(TC), \+ cpp_aggregate_class(TC), !.
%% ... one that a converting constructor makes (1.6.300): `static constexpr std::string_view sv = "hello"; static constexpr std::size_t n = sv.size();' was no constant to a static assertion, in every version
cpp_static_cell_made(C, T0, Init, V) :- nb_getval('$cpp_in_lib', no), once(catch(cpp_isolated(cpp_in_class(C, ( cpp_type(T0, T), cpp_class_of_type(T, TC), cpp_has_ctors(TC), nb_setval('$cpp_ctor_av', none), cpp_fold_quietly(T, TC, Init, _), nb_current('$cpp_ctor_av', av(V)) ))), error(not_lowered(_), _), fail)).
%% ... a class's static constexpr pointer to a function, called (1.6.300): `static_assert(U::pf(2) == 4)' over `static constexpr int (*pf)(int) = sq;'
cpp_static_fnptr(N) :- nb_getval('$cpp_in_lib', no), atom(N), \+ catch(cpp_eval_fn(N, _, _), _, fail), cpp_static_split(N, C, SN), catch('$cpp_sinit'(C, SN, _), _, fail), cpp_eval_static_cell(N, Id), cpp_ec_get(Id, fn(_)), !.
%% the class's static object whose part an expression names
cpp_static_part(member(E, _), N) :- cpp_static_part_of(E, N).
cpp_static_part(index(E, _), N) :- cpp_static_part_of(E, N).
cpp_static_part_of(id(N), N) :- !, nb_getval('$cpp_in_lib', no), atom(N), sub_atom(N, _, _, _, '.'), cpp_static_split(N, C, SN), catch('$cpp_sinit'(C, SN, _), _, fail), \+ cpp_lib_class(C), !.
cpp_static_part_of(E, N) :- cpp_static_part(E, N).
cpp_static_split(N, C, SN) :- atomic_list_concat(Ps, '.', N), Ps = [_, _|_], append(CPs, [SN], Ps), SN \== '', !, atomic_list_concat(CPs, '.', C).   % the name SPLIT ONCE (0.165): it searched the name for each dot and each suffix for another, a million times in a std::visit build
cpp_eval_load(ptr(cell(Id), Path), V) :- cpp_ec_get(Id, W), W \= '$unseen'(_), ( W == freed -> cpp_eval_fault(uaf) ; true ), cpp_eval_at(W, Path, V), V \= '$unseen'(_), ( V = '$undef'(N, L) -> cpp_eval_fault(uninit(N, L)) ; true ).
%% THE SHAPE AT A PLACE, for its address alone (0.257): what it holds, or -- down an inactive union member, which a store begins
%% (cpp_eval_upd/4) -- that member's type's zero value; a read of it is no constant expression still (cpp_eval_at/3)
cpp_eval_shape(ptr(cell(Id), Path), V) :- cpp_ec_get(Id, W), cpp_eval_shape_at(W, Path, V).
cpp_eval_shape_at(V, [], V) :- !.
cpp_eval_shape_at(uni(Act, Ms), [F|P], V) :- atom(F), \+ Act = F-_, !, memberchk(member(MT, F, _), Ms), cpp_eval_zero(MT, Z), cpp_eval_shape_at(Z, P, V).
cpp_eval_shape_at(W, [K|P], V) :- cpp_eval_at(W, [K], X), cpp_eval_shape_at(X, P, V).
cpp_eval_at(V, [], V) :- !.
cpp_eval_at(_, ['$past'|_], _) :- !, cpp_eval_prog_frame, cpp_eval_fault(lone(1)).
cpp_eval_at(arr(L), [K|P], V) :- integer(K), ( K >= 0, nth0(K, L, X) -> cpp_eval_at(X, P, V) ; length(L, N), cpp_eval_fault(index(K, N)) ).   % an element past the array's (1.6.196)
cpp_eval_at(obj(Ps), [F|P], V) :- atom(F), memberchk(F-X, Ps), cpp_eval_at(X, P, V).
cpp_eval_at(uni(G-X, _), [F|P], V) :- atom(F), F == G, cpp_eval_at(X, P, V).   % the active member alone is read: another's read is no constant expression (0.234)
cpp_eval_at(uni(Act, _), [F|_], _) :- atom(F), \+ Act = F-_, cpp_eval_prog_frame, cpp_eval_fault(inactive(F, Act)).   % (1.6.291)
cpp_eval_upd(_, [], V, V) :- !.
cpp_eval_upd(arr(L), [K|P], V, arr(L1)) :- integer(K), K >= 0, nth0(K, L, X), cpp_eval_upd(X, P, V, X1), cpp_eval_put(K, L, X1, L1).
cpp_eval_upd(obj(Ps), [F|P], V, obj(Ps1)) :- atom(F), memberchk(F-X, Ps), cpp_eval_upd(X, P, V, X1), cpp_eval_put_field(F, X1, Ps, Ps1).
cpp_eval_upd(uni(G-X, Ms), [F|P], V, uni(F-X1, Ms)) :- atom(F), F == G, !, cpp_eval_upd(X, P, V, X1).
cpp_eval_upd(uni(_, Ms), [F], V, uni(F-V, Ms)) :- atom(F), !.   % a member written whole is the active one (0.234; [class.union]/6)
cpp_eval_upd(uni(_, Ms), [F|P], V, uni(F-X1, Ms)) :- atom(F), memberchk(member(MT, F, _), Ms), cpp_eval_zero(MT, Z), cpp_eval_upd(Z, P, V, X1).   % A STORE INTO A MEMBER OF AN INACTIVE MEMBER BEGINS ITS LIFETIME ([class.union.general]/6; 0.257): `__r_.first().__s.__size_ = n' makes `__s' the active member, its other parts zero where they were indeterminate
cpp_eval_store_ptr(ptr(cell(Id), Path), V) :- cpp_ec_get(Id, W0), W0 \= '$unseen'(_), cpp_eval_upd(W0, Path, V, W1), cpp_ec_put(Id, W1).
cpp_eval_decay(arr(_), ptr(C, Path), '$val'(ptr(C, Path1))) :- !, append(Path, [0], Path1).                   % an array is a pointer to its first element
cpp_eval_decay(V, _, R) :- cpp_eval_lit(V, R).
%% A VALUE'S BYTES READ AS ANOTHER TYPE ([bit.cast]/1; 1.6.290): `std::bit_cast<unsigned>(1.5f)' in a constant kept the float, and its conversion gave 1, a wrong value with no word. An integer's, a
%% floating value's, an array's and a record's bytes, the low one first; a byte of padding is `undef', which no type but a byte's reads; a pointer's bytes, a union's and a bit-field's are no constant
cpp_eval_fp_builtin(B, K) :- member(N, [inf, huge_val, nan, nans, fabs, copysign, fmax, fmin, fmaximum_num, fminimum_num]), atom_concat('__builtin_', N, P), atom_concat(P, S, B), member(S-K, [''-double, f-float, l-wide]), !.
cpp_eval_fp_class(B) :- ( memberchk(B, ['__builtin_isnan', '__builtin_isinf', '__builtin_isfinite', '__builtin_isnormal', '__builtin_issubnormal', '__builtin_iszero', '__builtin_isinf_sign', '__builtin_signbit', '__builtin_signbitf', '__builtin_signbitl', '__builtin_isfpclass', '__builtin_fpclassify']) -> true ; ccl_fp_compare(B, _) ).
cpp_eval_fp_args([], _, []).
cpp_eval_fp_args([A|As], Env, [T|Ts]) :- ( A = str(_) -> T = A ; cpp_eval_expr(A, Env, V), ( V = flt(_, _) -> cpp_eval_init_term(V, T) ; integer(V) -> T = int(V) ; V = big(X), T = int(big(X)) ) ), cpp_eval_fp_args(As, Env, Ts).
cpp_eval_bit_cast(ST, T, W, V) :- ( catch(( ccl_resolve_type(ST, R1), ccl_resolve_type(T, R2), cpp_strip_quals(R1, _, R), cpp_strip_quals(R2, _, R) ), _, fail) -> V = W ; cpp_eval_bytes(ST, W, Bs), ccl_size_of(T, N), length(Bs, N), cpp_eval_of_bytes(T, Bs, V) ).
cpp_eval_bytes(T, V, Bs) :- cpp_eval_float_kind(T, K), !, cpp_eval_fmt(K, MB, Bias, NB), ( V = flt(_, X) -> true ; V == 0, X = 0.0 ), ( X = nan(S) -> H is (S + 1) * (2 * Bias + 2) - 1, F is 1 << (MB - 1) ; float(X), cpp_eval_float_fields(MB, Bias, X, H, F) ), NF is MB // 8, NR is NB - NF, cpp_eval_split(NF, F, Hi, Bs, Bs1), X2 is (H << (MB mod 8)) \/ Hi, cpp_eval_split(NR, X2, _, Bs1, []).
cpp_eval_bytes(T, V, Bs) :- cpp_eval_agg_kind(T, K), !, cpp_eval_agg_bytes(K, T, V, Bs).
cpp_eval_bytes(T, V, Bs) :- cpp_eval_int_type(T), ( integer(V) ; V = big(_) ), !, ccl_size_of(T, N), Bits is 8 * N, ccl_w_wrap(V, Bits, false, U), cpp_eval_split(N, U, _, Bs, []).
cpp_eval_agg_bytes(arr(_, ET), _, arr(L), Bs) :- findall(B, ( member(V, L), cpp_eval_bytes(ET, V, B) ), Bss), length(L, N), length(Bss, N), append(Bss, Bs).
cpp_eval_agg_bytes(obj(Ms), T, obj(Ps), Bs) :- ccl_members_layout(Ms, Lays, _, _), ccl_size_of(T, N), \+ ( member(member(_, F, W), Ms), W \== none, \+ W = vt_init(_), memberchk(F-_, Ps) ),
    findall(O-B, ( member(F-V, Ps), memberchk(lay(F, MT, O, _), Lays), cpp_eval_bytes(MT, V, B) ), OBs), length(Ps, K), length(OBs, K), length(Bs, N), cpp_eval_bytes_put(OBs, Bs), cpp_eval_undef(Bs).
cpp_eval_bytes_put([], _).
cpp_eval_bytes_put([O-B|Os], Bs) :- length(P, O), append(P, R, Bs), append(B, _, R), !, cpp_eval_bytes_put(Os, Bs).
cpp_eval_undef([]).
cpp_eval_undef([B|Bs]) :- ( var(B) -> B = undef ; true ), cpp_eval_undef(Bs).
cpp_eval_of_bytes(T, Bs, V) :- cpp_eval_float_kind(T, K), !, cpp_eval_fmt(K, MB, Bias, _), NF is MB // 8, length(Lo, NF), append(Lo, Up, Bs), cpp_eval_join(Lo, F0), cpp_eval_join(Up, X2), R is MB mod 8, F is F0 \/ ((X2 /\ ((1 << R) - 1)) << (8 * NF)), H is X2 >> R, cpp_eval_of_fields(MB, Bias, H, F, X), V = flt(K, X).
cpp_eval_of_bytes(T, Bs, arr(Vs)) :- cpp_eval_agg_kind(T, arr(_, ET)), !, ccl_size_of(ET, N), N > 0, cpp_eval_of_elems(Bs, N, ET, Vs).
cpp_eval_of_bytes(T, Bs, obj(Ps)) :- cpp_eval_agg_kind(T, obj(Ms)), !, ccl_members_layout(Ms, Lays, _, _), \+ ( member(member(_, F, W), Ms), W \== none, \+ W = vt_init(_), atom(F) ), cpp_eval_members_zero(Ms, Ps0), cpp_eval_of_members(Ps0, Lays, Bs, Ps).
cpp_eval_of_bytes(T, [B], '$undef'(none, 0)) :- B == undef, catch(ccl_resolve_type(T, base(_, S)), _, fail), ( memberchk(unsigned, S) ; memberchk(std_byte, S) ), !.
cpp_eval_of_bytes(T, Bs, V) :- cpp_eval_int_type(T), \+ memberchk(undef, Bs), cpp_eval_join(Bs, U), ( ccl_w_cast(T, U, V0), integer(V0) -> V = V0 ; ccl_w_cast(T, U, V) ).
cpp_eval_of_elems([], _, _, []) :- !.
cpp_eval_of_elems(Bs, N, ET, [V|Vs]) :- length(B, N), append(B, Bs1, Bs), cpp_eval_of_bytes(ET, B, V), cpp_eval_of_elems(Bs1, N, ET, Vs).
cpp_eval_of_members([], _, _, []).
cpp_eval_of_members([F-_|Ps0], Lays, Bs, [F-V|Ps]) :- memberchk(lay(F, MT, O, _), Lays), ccl_size_of(MT, N), length(P, O), append(P, R, Bs), length(B, N), append(B, _, R), !, cpp_eval_of_bytes(MT, B, V), cpp_eval_of_members(Ps0, Lays, Bs, Ps).
%% ... a format's fraction bits, its exponent's bias and its bytes; a value's sign and exponent together, and its fraction
cpp_eval_fmt(float, 23, 127, 4).
cpp_eval_fmt(double, 52, 1023, 8).
cpp_eval_fmt(half, 10, 15, 2).
cpp_eval_float_fields(MB, Bias, X, H, F) :- EMax is 2 * Bias + 1, ccl_float_parts(X, M0, E0), ( M0 == inf -> ( E0 < 0 -> S = 1 ; S = 0 ), E = EMax, F = 0 ; M0 =:= 0 -> ( ir_neg_zero(X) -> S = 1 ; S = 0 ), E = 0, F = 0
    ; ( M0 < 0 -> S = 1 ; S = 0 ), M is abs(M0), cpp_eval_bit_length(M, 0, L), Ev is E0 + L - 1, ( Ev >= 1 - Bias -> E is Ev + Bias, F is (M << (MB - L + 1)) - (1 << MB) ; E = 0, F is M << (E0 - 1 + Bias + MB) ) ), H is S * (EMax + 1) + E.
cpp_eval_of_fields(MB, Bias, H, F, X) :- EMax is 2 * Bias + 1, E is H mod (EMax + 1), ( E =:= EMax, F =\= 0 -> F =:= 1 << (MB - 1), ( H > EMax -> X = nan(1) ; X = nan(0) ) ; cpp_eval_of_number(MB, Bias, H, E, F, X) ).   % (a NaN of a payload is no value here)
cpp_eval_of_number(MB, Bias, H, E, F, X) :- EMax is 2 * Bias + 1, ( E =:= EMax -> ccl_float_infinity(X0) ; E =:= 0 -> X0 is F * 2.0 ** (1 - Bias - MB) ; X0 is (F + (1 << MB)) * 2.0 ** (E - Bias - MB) ), ( H > EMax -> X is -X0 ; X = X0 ).
cpp_eval_bit_length(0, L, L) :- !.
cpp_eval_bit_length(M, L0, L) :- M1 is M >> 1, L1 is L0 + 1, cpp_eval_bit_length(M1, L1, L).
cpp_eval_split(0, Q, Q, Bs, Bs) :- !.
cpp_eval_split(N, U, Q, [B|Bs], T) :- ccl_w_divmod(U, 256, Q0, B), N1 is N - 1, cpp_eval_split(N1, Q0, Q, Bs, T).
cpp_eval_join([], 0).
cpp_eval_join([B|Bs], V) :- integer(B), cpp_eval_join(Bs, V0), ccl_w_mul(V0, 256, V1), ccl_w_add(V1, B, V).
%% `sizeof' over a local or a parameter: its declared type, an unbounded array's from its value
cpp_eval_sizeof(E, Env, S) :- cpp_eval_type_of(E, Env, T0), ( cpp_eval_ref_type(T0) -> T0 =.. [_, _, T] ; T = T0 ),
    (   ccl_resolve_type(T, arr(B, ET)), \+ ( B \== none, ccl_const_eval(B, _) ) -> cpp_eval_place(E, Env, arr(L)), length(L, K), ccl_size_of(ET, S1), S is K * S1
    ;   ccl_size_of(T, S) ).
cpp_eval_type_of(id(N), Env, T) :- memberchk('$t'(N)-T, Env), !.
cpp_eval_type_of(index(E, _), Env, ET) :- cpp_eval_type_of(E, Env, T), ( ccl_resolve_type(T, arr(_, ET)) ; ccl_resolve_type(T, ptr(_, ET)) ), !.
cpp_eval_type_of(deref(E), Env, ET) :- cpp_eval_type_of(E, Env, T), ( ccl_resolve_type(T, ptr(_, ET)) ; ccl_resolve_type(T, arr(_, ET)) ), !.
cpp_eval_type_of(member(E, F), Env, MT) :- cpp_eval_type_of(E, Env, T0), ( cpp_eval_ref_type(T0) -> T0 =.. [_, _, T] ; T = T0 ), cpp_eval_agg_kind(T, K), arg(1, K, Ms), is_list(Ms), memberchk(member(MT, F, _), Ms), !.   % a reference's member is its referent's (0.168)
cpp_eval_type_of(arrow(E, F), Env, MT) :- cpp_eval_type_of(E, Env, T), ccl_resolve_type(T, ptr(_, PT)), cpp_eval_agg_kind(PT, K), arg(1, K, Ms), is_list(Ms), memberchk(member(MT, F, _), Ms), !.
cpp_eval_type_of(id(N), Env, T) :- atom(N), nb_getval('$cpp_in_lib', no), \+ memberchk(N-_, Env), ( nb_getval('$ccl_scope', Fs), ccl_frame_with(Fs, N, F), ccl_fr_in(F, '$lagg'(N), agg(T0, _)) -> T = T0 ; atom_concat('$cpp_gagg:', N, K), nb_current(K, G), arg(1, G, T0) -> T = T0 ; ccl_type_of(id(N), T), T \== unknown ), !.   % the file's or the block's own object (1.6.214), whose base's part a reference binds
cpp_eval_type_of('$at'(_, T), _, T) :- T \== none, !.
cpp_eval_type_of(cond(_, A, B), Env, T) :- cpp_eval_placeish(A), cpp_eval_placeish(B), cpp_eval_type_of(A, Env, T), !.
cpp_eval_type_of(comma(_, B), Env, T) :- cpp_eval_type_of(B, Env, T), !.
cpp_eval_type_of(E, Env, T) :- ( E = preinc(P) ; E = predec(P) ; E = assign(_, P, _) ), cpp_eval_type_of(P, Env, T), !.
cpp_eval_type_of(call(id(F), _), _, T) :- cpp_eval_ref_fn(F), cpp_eval_ret_type(F, T0), cpp_eval_unref(T0, T), !.
cpp_eval_place(P, Env, V) :- cpp_eval_addr(P, Env, A), cpp_eval_load(A, V).
%% A REFERENCE MEMBER NAMES ITS REFERENT (0.168): its slot holds the address it was bound to -- a closure's `$this' and its
%% captures by reference, built as a compound literal of addresses -- so the place `x.r' is that address; the tuple
%% formatter's `[&]<size_t _Index> { auto &__formatter = std::get<_Index>(__underlying_); ... }' reads `this->$this.__underlying_'
cpp_eval_ref_through(E, Env, A0, A) :- cpp_eval_shape(A0, V), V = ptr(_, _),   % by its shape, which is no read (1.6.293): `u.f = 1.5f;' of a union whose active member is another was `read of member 'f' of union with active member 'i'', a valid program that 1.6.291 refused
    cpp_eval_type_of(E, Env, MT), cpp_eval_ref_type(MT), !, A = V.
cpp_eval_ref_through(_, _, A, A).
%% the hops from an object's class down to a base's sub-object, as the desugaring names them (cpp_base_hops/3: `$base',
%% `$base$K'), where the cast's class is a base of the operand's
cpp_eval_base_path(T, E, Env, Hops) :- T =.. [_, _, BT], catch(cpp_class_of_type(BT, B), _, fail), ( cpp_eval_type_of(E, Env, ET0) -> true ; cpp_eval_temp_type(E, ET0) ),
    ( cpp_eval_ref_type(ET0) -> ET0 =.. [_, _, ET] ; ET = ET0 ), catch(cpp_class_of_type(ET, D), _, fail), D \== B,
    catch(once(cpp_base_hops(D, B, Hops)), _, fail), Hops \== [].
%% A POINTER OR A REFERENCE TO A CLASS CONVERTED TO ITS BASE'S OR ITS DERIVED CLASS'S, as the lowering converts it (0.258, ir_convert/6):
%% up, the base sub-object's path added; down, taken off. A first base's step is dropped where it ends a path: its sub-object is
%% the object's own address, which the desugaring writes no cast for (cpp_eval_member_path/4 finds its members). The evaluator
%% kept every pointer as it came, so `B *pb = &d' over `struct D : A, B' named the whole D: `pb->b' found no `b', and a
%% dynamic_cast's base answered `$base' where `&d' is the object -- `pa == &d' was false
cpp_eval_conv_ptr(T, _, _, V0, V) :- cpp_eval_float_kind(T, K), !, cpp_eval_fnum_for(K, V0, X0), cpp_eval_round(K, X0, X), V = flt(K, X).   % TO A FLOATING TYPE, the value of that type (0.258), a long double's too (1.6.193)
cpp_eval_conv_ptr(T, _, _, flt(K, X), V) :- cpp_eval_int_type(T), !, cpp_eval_fint(T, K, X, V).   % ... and a floating value to an integer type, truncated (0.258)
cpp_eval_conv_ptr(T, _, _, X, V) :- ( integer(X) ; X = big(_) ), cpp_eval_int_type(T), !, ccl_w_cast(T, X, V).   % ... AND AN INTEGER TO AN INTEGER TYPE, of its width (1.6.22): `return x;' of a `signed char' over 200 is -56; one past 2^60 too (1.6.300): `unsigned long a = -97; int b = a;' in a constexpr function was `constexpr function never produces a constant expression' in every version
cpp_eval_conv_ptr(T, E, Env, V0, V) :- V0 = ptr(_, _), cpp_eval_target_class(T, B), cpp_eval_static_class(E, Env, D), D \== B, !, cpp_eval_conv_class(D, B, V0, V).
cpp_eval_conv_ptr(_, _, _, V, V).
cpp_eval_conv_class(D, B, ptr(Cell, Path), V) :- catch(once(cpp_base_hops(D, B, Hops0)), _, fail), !, cpp_eval_trim_base(Hops0, Hops), append(Path, Hops, Path1), V = ptr(Cell, Path1).
cpp_eval_conv_class(D, B, ptr(Cell, Path), V) :- catch(once(cpp_base_hops(B, D, Hops0)), _, fail), cpp_eval_trim_base(Hops0, Hops), append(Path1, Hops, Path), !, V = ptr(Cell, Path1).
cpp_eval_conv_class(_, _, V, V).
cpp_eval_conv_val(T, A, Env, '$val'(P0), '$val'(P)) :- !, cpp_eval_conv_ptr(T, A, Env, P0, P).
cpp_eval_conv_val(T, A, Env, V0, '$val'(V)) :- cpp_eval_float_kind(T, _), !, cpp_eval_value(V0, X0), cpp_eval_conv_ptr(T, A, Env, X0, V).   % an argument of a floating parameter, of the parameter's type (0.258)
cpp_eval_conv_val(T, _, _, V0, int(V)) :- cpp_eval_float_term(V0), cpp_eval_int_type(T), cpp_eval_value(V0, flt(K, X)), !, cpp_eval_fint(T, K, X, V).
cpp_eval_conv_val(T, _, _, int(X), int(V)) :- integer(X), cpp_eval_int_type(T), !, ccl_w_cast(T, X, V).   % AN INTEGER ARGUMENT OF AN INTEGER PARAMETER is of the parameter's width (1.6.22): `f8(200)' over a `signed char' is -56
cpp_eval_conv_val(T, _, _, V0, int(V)) :- V0 \= int(_), cpp_eval_int_type(T), cpp_eval_value(V0, X), cpp_eval_scalar(X), !, ccl_w_cast(T, X, V).   % ... AND ONE THAT ITS REDUCTION LEFT AN OPERATION (1.6.196), `g(-2)' over an unsigned parameter, `neg(int(2))': it was bound as -2, and `v / 2' gave -1
cpp_eval_conv_val(_, _, _, V, V).
%% a floating value that its integer type holds not is no constant ([conv.fpint]/1; 1.6.214): `constexpr int c = (int) 1e20;' was the nearest, with no word
cpp_eval_fint(T, K, X, V) :- ( cpp_eval_flt_past(T, X) -> cpp_eval_fault(flt_range(K, X, T)) ; ccl_w_cast(T, X, V) ).
cpp_eval_flt_past(T, X) :- nb_current('$cpp_in_lib', no), number(X), cpp_eval_shape_of(T, Bits, Sg), \+ ( catch(ccl_resolve_type(T, RT), _, fail), ir_bool_type(RT) ), ( Sg == true -> H is 2.0 ** (Bits - 1), Lo is -H - 1.0 ; H is 2.0 ** Bits, Lo = -1.0 ), ( X >= H -> true ; Sg == true, Bits >= 53 -> X < -H ; X =< Lo ), !.
cpp_eval_conv_ret(Env, E, V0, V) :- ( memberchk('$ret'-RT, Env) -> cpp_eval_conv_ptr(RT, E, Env, V0, V) ; V = V0 ).
cpp_eval_ret_type(F, Ret) :- atom(F), ( '$cpp_out'(F, function(_, _, Ret, F, _, _, _)) ; '$cpp_kept'(F, function(_, _, Ret, F, _, _, _)) ; '$cpp_ownfn'(F, function(_, _, Ret, F, _, _, _)) ; '$cpp_early'(F, function(_, _, Ret, F, _, _, _)) ), !.
%% the hops of an offset's designator, each a base's step
cpp_eval_des_path(id(F), Fs, [F|Fs]) :- atom(F), sub_atom(F, 0, _, _, '$base').
cpp_eval_des_path(member(D, F), Fs, P) :- atom(F), sub_atom(F, 0, _, _, '$base'), cpp_eval_des_path(D, [F|Fs], P).
%% the hops with the first bases' steps that end them dropped
cpp_eval_trim_base(Hops0, Hops) :- append(Hops, Tail, Hops0), \+ ( member(H, Tail), H \== '$base' ), !.
%% the class a pointer type or a reference type names, or a class type's own
cpp_eval_target_class(T0, C) :- cpp_eval_unref(T0, T1), ( catch(ccl_resolve_type(T1, ptr(_, T)), _, fail) -> true ; T = T1 ), catch(cpp_class_of_type(T, C), _, fail).
cpp_eval_unref(T0, T) :- ( cpp_eval_ref_type(T0) -> T0 =.. [_, _, T] ; T = T0 ).
%% THE STATIC CLASS OF AN EXPRESSION (0.258): what its pointer or its reference names, or an object's class -- a local's or a
%% parameter's declared type, an address's operand, a cast's target
cpp_eval_static_class(addr(X), Env, C) :- !, cpp_eval_type_of(X, Env, T0), cpp_eval_unref(T0, T), catch(cpp_class_of_type(T, C), _, fail).
cpp_eval_static_class(cast(T, _), _, C) :- !, cpp_eval_target_class(T, C).
cpp_eval_static_class(ccast(_, T, _), _, C) :- !, cpp_eval_target_class(T, C).
cpp_eval_static_class(dyncast(_, _, _, T), _, C) :- !, cpp_eval_target_class(T, C).
cpp_eval_static_class(E, Env, C) :- ( cpp_eval_type_of(E, Env, T) -> true ; cpp_eval_temp_type(E, T) ), cpp_eval_target_class(T, C).
%% A TEMPORARY'S TYPE (1.6.214): a call's by its function, a braced value's and that of the statement expression that a constructor's temporary is.
%% `static_assert(g(D(3, 'c')) == 'c')' over `g(const B &)', B the second base of D, read the first base's bytes, and a tuple's `get<2>(mk())' the first
%% leaf's value, with no word
cpp_eval_temp_type(E, T) :- nb_getval('$cpp_in_lib', no), cpp_eval_temp_type_(E, T).
cpp_eval_temp_type_(compound_lit(T, _), T).
cpp_eval_temp_type_(call(id(F), _), T) :- cpp_eval_ret_type(F, T).
cpp_eval_temp_type_(stmt_expr(block(Ss)), T) :- append(_, [expr(_, id(N))], Ss), member(declaration(_, _, _, Vs), Ss), member(var(N, T, _), Vs), !.
%% FLOATING ARITHMETIC IN A CONSTANT EVALUATION (0.258; [expr.const], [conv.fpint], [expr.arith.conv]): a `float' or a `double' value
%% is flt(Kind, X), X the double it is (a float's rounded to its 24 bits). A literal, a cast and a parameter, a local, a return or a
%% store of a floating type make one; the four operations, the comparisons, `-', `!' and the conversions take them -- the operands
%% converted to their common type, the operation exact and rounded to that type (the lowering's own fold: ir_fp_op/4, ir_fp_to/3),
%% a floating value to an integer truncated toward zero (ccl_w_cast/3), a floating zero false. A division by zero and a NaN are no
%% constant, as clang++ refuses them, and an overflow is the infinity clang++ folds; a `long double' is no value here (`wide'), and a
%% fold over one fails. 0.257 held a floating value and computed with none: `constexpr double area(double r) { return 3.14159 * r * r;
%% }' did not fold, a static assertion over it was refused, and a double parameter bound to `2' kept the integer
cpp_eval_float_kind(T, K) :- catch(ccl_resolve_type(T, base(_, S)), _, fail), \+ memberchk('_Complex', S),
    ( memberchk(float, S) -> K = float ; memberchk(double, S) -> ( memberchk(long, S) -> K = wide ; K = double ) ; memberchk('_Float16', S) -> K = half ), !.   % a _Float16 a value since 1.6.157, below
cpp_eval_int_type(T) :- catch(ccl_resolve_type(T, RT), _, fail), ccl_cast_shape(RT, _, _), !.
cpp_eval_float_term('$val'(flt(_, _))) :- !.
cpp_eval_float_term(E) :- ccl_float_shaped(E).
cpp_eval_fnum('$val'(V), K, X) :- !, cpp_eval_fnum(V, K, X).
cpp_eval_fnum(flt(K, X), K, X) :- !.
cpp_eval_fnum(V, int, X) :- integer(V), !, X is float(V).
cpp_eval_fnum(V, int, X) :- V = big(_), !, ccl_w_float(V, X).
cpp_eval_fnum(R, K, X) :- cpp_eval_fconst(R, K, X), !.
cpp_eval_fnum(R, int, X) :- cpp_eval_value(R, V), ( integer(V) -> X is float(V) ; V = big(_) -> ccl_w_float(V, X) ).
%% a floating constant the reader spells -- `float(X)', a double; `cast(float, float(X))', a float; a sign or an operation over them --
%% its value through the folding the lowering gives a constant (ccl_float_operand/2), rounded to its kind
cpp_eval_fconst(float(X0), double, X) :- !, float(X0), X = X0.
cpp_eval_fconst(R, wide, X) :- ccl_float_shaped(R), catch(ccl_type_of(R, T), _, fail), cpp_eval_float_kind(T, wide), !, catch(ir_fp_value(R, X0), _, fail), cpp_eval_round(wide, X0, X).
cpp_eval_fconst(R, K, X) :- ccl_float_shaped(R), catch(ccl_type_of(R, T), _, fail), cpp_eval_float_kind(T, K), catch(ccl_float_operand(R, X0), _, fail), float(X0), cpp_eval_round(K, X0, X).
%% A `long double' VALUE (1.6.193; [expr.const], x87's 64 bits of precision, the quad's 113 on aarch64 Linux) is flt(wide, X), X the exact
%% form that the lowering's own fold has, bv(Sign, M, E), or a float where the type is a double (Apple's arm64) or the value an infinity:
%% its operations are exact, then rounded once (ir_ld_op/4), an integer and a double convert to it without a double between them
%% (cpp_eval_fnum_for/3), and it converts to a double or a float by one rounding. `constexpr long double k = 1.5L; static_assert(k * 2 ==
%% 3);' was refused, `static assertion expression is not an integral constant expression'
cpp_eval_round(_, nan(S), X) :- !, X = nan(S).   % a NaN converted stays one (1.6.290)
cpp_eval_round(_, snan(S), X) :- !, X = nan(S).
cpp_eval_round(wide, X0, X) :- !, ir_type(base([], [long, double]), LL), catch(( ir_fp_exact(X0, X1), ir_fp_round_to(LL, X1, X) ), _, fail), cpp_eval_number(X).
cpp_eval_round(K, X0, X) :- X0 = bv(_, _, _), !, ( K == int -> LL = double ; LL = K ), catch(( ir_fp_exact(X0, X1), ir_fp_round_to(LL, X1, X) ), _, fail), cpp_eval_number(X).
cpp_eval_round(float, X0, X) :- !, catch(ir_fp_to(float, X0, X), _, fail), cpp_eval_number(X).
cpp_eval_round(half, X0, X) :- !, catch(ir_fp_to(half, X0, X), _, fail), cpp_eval_number(X).
cpp_eval_round(double, X0, X) :- !, ( float(X0) -> X = X0 ; X is float(X0) ), cpp_eval_number(X).
cpp_eval_round(int, X0, X) :- cpp_eval_round(double, X0, X).
cpp_eval_number(bv(_, _, _)) :- !.
cpp_eval_number(X) :- float(X), X =:= X.   % an infinity is a value, as clang++ takes `1e308 * 10'; a NaN is none
cpp_eval_fkind(KA, KB, wide) :- ( KA == wide ; KB == wide ), !.
cpp_eval_fkind(KA, KB, K) :- ( ( KA == double ; KB == double ) -> K = double ; K = float ).
%% A `_Float16' VALUE (1.6.157; clang's x86-64 default, -ffloat16-excess-precision=standard): flt(half, X), X the double it is, rounded to
%% its 11 bits where a _Float16 is made -- a cast, an initialization, a parameter; its arithmetic is a float's, as clang folds it, its
%% operands promoted and its result rounded to a _Float16 where it is stored. `constexpr _Float16 h = 2; static_assert(h + h == 4);' was
%% refused, `static assertion expression is not an integral constant expression'
cpp_eval_fbin(Op, A, B, V) :- cpp_eval_fnum(A, KA, XA0), cpp_eval_fnum(B, KB, XB0), ( KA \== int ; KB \== int ), !, ( Op == '/', cpp_eval_fzero(XB0) -> cpp_eval_softly(div) ; true ),   % (a division by a floating zero has a value and is no constant expression, 1.6.214)
    cpp_eval_fkind(KA, KB, K),
    cpp_eval_fwide(K, A, XA0, XA1), cpp_eval_fwide(K, B, XB0, XB1), cpp_eval_round(K, XA1, XA), cpp_eval_round(K, XB1, XB),
    (   ( XA = nan(_) ; XB = nan(_) ) -> \+ memberchk(Op, ['+', '-', '*', '/']), ( Op == '!=' -> V = 1 ; V = 0 )   % A NaN compares unequal to each value, and no operation over one is a constant, as clang has it (1.6.290)
    ;   K == wide -> ( memberchk(Op, ['+', '-', '*', '/']) -> \+ ( Op == '/', cpp_eval_fzero(XB) ), catch(ir_ld_op(Op, XA, XB, X), _, fail), cpp_eval_number(X), V = flt(wide, X) ; cpp_eval_wide_cmp(XA, XB, O), cpp_eval_fcmp(Op, O, 0, V) )
    ;   memberchk(Op, ['+', '-', '*', '/']) -> \+ ( Op == '/', XB =:= 0.0 ), catch(ir_fp_op(Op, XA, XB, X0), _, fail), X0 \= nan(_), cpp_eval_round(K, X0, X), V = flt(K, X)   % a division by zero is no constant
    ;   cpp_eval_fcmp(Op, XA, XB, V) ).
%% an operand's number for a value of kind K: an integer itself where K is wide, the double it is else
cpp_eval_fnum_for(K, V0, X) :- cpp_eval_fnum(V0, _, X0), cpp_eval_fwide(K, V0, X0, X).
cpp_eval_fwide(wide, V0, _, X) :- \+ cpp_eval_float_term(V0), V0 \= flt(_, _), cpp_eval_wint(V0, X), !.
cpp_eval_fwide(_, _, X, X).
cpp_eval_wint('$val'(V), X) :- !, cpp_eval_wint(V, X).
cpp_eval_wint(V, V) :- ( integer(V) ; V = big(_) ), !.
cpp_eval_wint(R, X) :- cpp_eval_value(R, X), ( integer(X) ; X = big(_) ).
cpp_eval_fzero(X) :- X \= nan(_), ( X = bv(_, M, _) -> M == 0 ; X =:= 0.0 ).
%% the order of two long doubles, -1, 0 or 1: the sign of their difference, which no rounding makes zero where they differ
cpp_eval_wide_cmp(A, B, 0) :- A == B, !.
cpp_eval_wide_cmp(A, B, O) :- ir_ld_op('-', A, B, D), ( D = bv(S, M, _) -> ( M == 0 -> O = 0 ; S =:= 1 -> O = -1 ; O = 1 ) ; float(D), ( D > 0 -> O = 1 ; D < 0 -> O = -1 ; O = 0 ) ).
cpp_eval_wide_term(X, cast(base([], [long, double]), ldbl(A))) :- X = bv(S, M, E), S =:= 0, !, ir_w_hex(M, 32, H), atomic_list_concat(['0x', H, 'p', E], A).
cpp_eval_wide_term(bv(1, M, E), neg(T)) :- cpp_eval_wide_term(bv(0, M, E), T).
cpp_eval_wide_term(X, cast(base([], [long, double]), float(X))) :- float(X).
cpp_eval_fcmp('==', A, B, V) :- !, ( A =:= B -> V = 1 ; V = 0 ).
cpp_eval_fcmp('!=', A, B, V) :- !, ( A =\= B -> V = 1 ; V = 0 ).
cpp_eval_fcmp('<', A, B, V) :- !, ( A < B -> V = 1 ; V = 0 ).
cpp_eval_fcmp('>', A, B, V) :- !, ( A > B -> V = 1 ; V = 0 ).
cpp_eval_fcmp('<=', A, B, V) :- !, ( A =< B -> V = 1 ; V = 0 ).
cpp_eval_fcmp('>=', A, B, V) :- ( A >= B -> V = 1 ; V = 0 ).
cpp_eval_false(V) :- ( V == 0 -> true ; V = flt(_, X), cpp_eval_fzero(X) ).
%% A CONSTEXPR FLOATING OBJECT'S VALUE (0.258): a local's is its frame's entry `'$cvf'(N)-flt(K, X)', which the innermost frame that
%% holds the name decides, a file-scope one's the global `'$cpp_gflt:N'' (cpp_note_const/5, cpp_fold_const_inits_/5); a `const'
%% one that is not constexpr is no value ([expr.const]/4), as clang++ refuses a read of it
cpp_eval_flt_const(N, F) :- nb_getval('$ccl_scope', Fs), ccl_frame_with(Fs, N, Fr), !, ccl_fr_in(Fr, '$cvf'(N), F).
cpp_eval_flt_const(N, F) :- atom_concat('$cpp_gflt:', N, K), nb_current(K, F).
%% the cell of a constexpr scalar of the file, whose address a constexpr pointer takes: one a name, while its value is there
cpp_eval_scalar_cell(N, Env, ptr(cell(Id), [])) :- atom(N), \+ memberchk(N-_, Env), catch(ccl_gdeclared(N, T), _, fail), nb_getval('$ccl_scope', Fs), \+ ccl_frame_with(Fs, N, _), catch(ccl_resolve_type(T, R), _, fail), ccl_is_arith(R), R = base(Q, _), memberchk(const, Q),
    ( cpp_eval_flt_const(N, V) -> true ; ccl_const_eval(id(N), V) ), atom_concat('$cpp_gcell:', N, GK),
    ( nb_current(GK, Id0), cpp_ec_get(Id0, V0), V0 == V -> Id = Id0 ; cpp_ec_new(V, Id), nb_setval(GK, Id) ).
cpp_eval_note_flt(T, I, V) :- catch(cpp_eval_float_kind(T, _), _, fail), catch(cpp_eval_expr(I, [], V0), _, fail), catch(cpp_eval_conv_ptr(T, I, [], V0, V), _, fail), V = flt(_, _), !, nb_setval('$cpp_flt_seen', yes).
cpp_eval_store(P, V, Env, Env) :- cpp_eval_addr(P, Env, A), cpp_eval_const_kept(A, Env), cpp_eval_store_ptr(A, V).
%% A CONST OBJECT OF THE BODY IS NOT WRITTEN ([dcl.type.cv]/4; 1.6.291): `const_cast<int &>(a) = 2' over `const int a = 1;'
cpp_eval_const_kept(ptr(cell(Id), Path), Env) :- ( cpp_eval_prog_frame, member(N-'$cell'(Id0), Env), Id0 == Id, atom(N), memberchk('$t'(N)-T, Env), cpp_eval_const_at(T, Path, no, CT) -> cpp_eval_fault(const_mod(CT)) ; true ).
cpp_eval_const_at(T0, Path, K0, CT) :- catch(ccl_resolve_type(T0, T), _, fail),
    (   T = arr(_, E), Path = [I|P] -> integer(I), cpp_eval_const_at(E, P, K0, CT)
    ;   ( T = base(Q, _) ; T = ptr(Q, _) ), ( is_list(Q), memberchk(const, Q) -> K = yes ; K = K0 ),
        ( Path == [] -> K == yes, ccl_add_quals([const], T0, CT) ; Path = [F|P], atom(F), catch(ccl_members_of(T, Ms), _, fail), memberchk(member(MT, F, _), Ms), \+ memberchk(mutable(F), Ms), cpp_eval_const_at(MT, P, K, CT) ) ).
cpp_eval_put(0, [_|L], V, [V|L]) :- !.
cpp_eval_put(K, [X|L0], V, [X|L]) :- K > 0, K1 is K - 1, cpp_eval_put(K1, L0, V, L).
cpp_eval_put_field(F, V, [F-_|Ps], [F-V|Ps]) :- !.
cpp_eval_put_field(F, V, [X|Ps0], [X|Ps]) :- cpp_eval_put_field(F, V, Ps0, Ps).
%% ... AND A COMPARISON OF POINTERS, a difference of two and a pointer's truth (1.6.196): `static_assert(p != nullptr)'
cpp_const_ptrs(bin(Op, A, B)) :- memberchk(Op, ['==', '!=', '<', '>', '<=', '>=', '-']), ( cpp_const_ptr_typed(A) ; cpp_const_ptr_typed(B) ), !.
cpp_const_ptrs(not(E)) :- cpp_const_ptr_typed(E).
cpp_const_ptr_typed(E) :- compound(E), E \= int(_), catch(ccl_type_of(E, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, R), _, fail), ( R = ptr(_, _) ; R = arr(_, _) ), !.
cpp_const_through(E) :- cpp_const_ptrs(E).
cpp_const_through(deref(_)).
cpp_const_through(arrow(_, _)).
cpp_const_through(index(id(N), _)) :- cpp_global_agg(N, ptr(_, _)).
%% a LOCAL's noted aggregate, from the innermost open frame that holds its name (0.257, cpp_note_local_agg/3): a local of the name
%% with no note there is no constant, and hides a file-scope one
cpp_global_agg(N, V) :- atom(N), nb_getval('$ccl_scope', Fs), ccl_frame_with(Fs, N, F), !, ccl_fr_in(F, '$lagg'(N), agg(T, Init)), cpp_agg_value(T, Init, V).
%% a file-scope `const' aggregate with a constant initializer, as a value (recorded by cpp_fold_const_inits_)
cpp_global_agg(N, V) :- atom(N), atom_concat('$cpp_gagg:', N, K), nb_current(K, agg(T, Init, global)), cpp_agg_value(T, Init, V).
%% ... a constexpr reference's, a local's by its frame or a file's: its value is its referent's address (1.6.196)
cpp_global_ref(N, P) :- atom(N), nb_getval('$ccl_scope', Fs), ( ccl_frame_with(Fs, N, F) -> ccl_fr_in(F, '$lagg'(N), agg(T, '$value'(P))) ; atom_concat('$cpp_gagg:', N, K), nb_current(K, agg(T, '$value'(P), global)) ), cpp_eval_ref_type(T), P = ptr(_, _).
cpp_agg_value(_, '$value'(V0), V) :- !, V = V0.   % a constexpr local object's VALUE itself (0.257)
cpp_agg_value(T, Init, V) :- cpp_eval_init(T, Init, [], _, V).
%% A LABEL IN A NESTED STATEMENT OF THE SWITCH'S BODY (1.6.196; [stmt.switch]/4): `constexpr int d(int c) { ... switch (c % 4) { case
%% 0: do { n++; case 3: n++; ... } while (--k > 0); }' is a constant expression, the evaluation going on from the label, in the
%% middle of the block, the branch or the loop that holds it: Hit the label that the value takes where it is a nested one,
%% `none' where the body's own level holds it or no nested label is there
cpp_eval_nested_hit(Is, Env, V, Hit) :- findall(X, ck_nested_label(Is, X), Xs), Xs \== [], !, ck_case_flat(Is, Fl),
    ( member(H, Fl), H = case(_, C, _), cpp_eval_case(C, Env, V) -> true ; member(H, Fl), H = default(_, _) -> true ; H = none ), ( memberchk(H, Xs) -> Hit = H ; Hit = none ).
cpp_eval_nested_hit(_, _, _, none).
cpp_eval_enter([I|Is], H, Env0, Env, R) :- ( I = '$splice'(Ss) -> append(Ss, Is, Is1), cpp_eval_enter(Is1, H, Env0, Env, R) ; ck_own_label(I, H) -> cpp_eval_into(I, H, Env0, Env1, R1), ( R1 == next -> cpp_eval_switch_flat(Is, Flat), cpp_eval_switch_run(Flat, Env1, Env, R) ; Env = Env1, R = R1 ) ; cpp_eval_enter(Is, H, Env0, Env, R) ).
cpp_eval_into(case(L, C, S), H, Env0, Env, R) :- !, ( H == case(L, C, empty) -> cpp_eval_stmt(S, Env0, Env, R) ; cpp_eval_into(S, H, Env0, Env, R) ).
cpp_eval_into(default(L, S), H, Env0, Env, R) :- !, ( H == default(L, empty) -> cpp_eval_stmt(S, Env0, Env, R) ; cpp_eval_into(S, H, Env0, Env, R) ).
cpp_eval_into(label(_, _, S), H, Env0, Env, R) :- cpp_eval_into(S, H, Env0, Env, R).
cpp_eval_into(block(Ss), H, Env0, Env, R) :- length(Env0, N0), cpp_eval_enter(Ss, H, Env0, Env1, R), length(Env1, N1), K is N1 - N0, cpp_eval_drop(K, Env1, Env).
cpp_eval_into(if(_, _, T, E), H, Env0, Env, R) :- ( ck_own_label(T, H) -> cpp_eval_into(T, H, Env0, Env, R) ; cpp_eval_into(E, H, Env0, Env, R) ).
cpp_eval_into(while(_, C, S), H, Env0, Env, R) :- cpp_eval_into(S, H, Env0, Env1, R1), ( R1 = ret(_) -> Env = Env1, R = R1 ; R1 == break -> Env = Env1, R = next ; cpp_eval_while(C, S, Env1, Env, R) ).
cpp_eval_into(do(_, S, C), H, Env0, Env, R) :- cpp_eval_into(S, H, Env0, Env1, R1), ( R1 = ret(_) -> Env = Env1, R = R1 ; R1 == break -> Env = Env1, R = next ; cpp_eval_while(C, S, Env1, Env, R) ).
cpp_eval_into(for(_, _, C, Step, S), H, Env0, Env, R) :- cpp_eval_into(S, H, Env0, Env1, R1),
    ( R1 = ret(_) -> Env = Env1, R = R1 ; R1 == break -> Env = Env1, R = next ; ( Step == none -> Env2 = Env1 ; cpp_eval_effect(Step, Env1, Env2, _) ), cpp_eval_for(C, Step, S, Env2, Env, R) ).
%% GNU'S CASE RANGE in a constant evaluation (1.6.214): `case 3 ... 5:' was never the value's label
cpp_eval_case(gnu_range(A, B), Env, V) :- !, integer(V), cpp_eval_expr(A, Env, AV), cpp_eval_expr(B, Env, BV), integer(AV), integer(BV), V >= AV, V =< BV.
cpp_eval_case(C, Env, V) :- cpp_eval_expr(C, Env, CV), CV == V.
cpp_eval_switch_flat([], []).
cpp_eval_switch_flat([case(_, C, S)|Is], [label(C)|Flat]) :- !, cpp_eval_switch_flat([S|Is], Flat).
cpp_eval_switch_flat([default(_, S)|Is], [label(default)|Flat]) :- !, cpp_eval_switch_flat([S|Is], Flat).
cpp_eval_switch_flat([S|Is], [S|Flat]) :- cpp_eval_switch_flat(Is, Flat).
cpp_eval_switch_run([], Env, Env, next).
cpp_eval_switch_run([label(_)|Ss], Env0, Env, R) :- !, cpp_eval_switch_run(Ss, Env0, Env, R).
cpp_eval_switch_run([S|Ss], Env0, Env, R) :- cpp_eval_step, cpp_eval_stmt(S, Env0, Env1, R1), ( R1 == next -> cpp_eval_switch_run(Ss, Env1, Env, R) ; Env = Env1, R = R1 ).
cpp_eval_foreach([], _, _, Env, Env, next).
cpp_eval_foreach([X|Xs], N, S, Env0, Env, R) :- cpp_eval_step, cpp_ec_new(X, Id), cpp_eval_block(S, [N-'$cell'(Id)|Env0], [_|Env2], R1),
    ( R1 = ret(_) -> Env = Env2, R = R1 ; R1 == break -> Env = Env2, R = next ; cpp_eval_foreach(Xs, N, S, Env2, Env, R) ).
cpp_const_reduce(E, int(V)) :- compound(E), ( E = call(_, _) ; E = index(_, _) ; E = member(_, _) ; E = deref(_) ; E = arrow(_, _) ; E = bin(Op, A, B), cpp_float_cmp(Op, A, B) ; cpp_const_ptrs(E) ), cpp_const_fold(E, V), !.
cpp_const_reduce(E, int(V)) :- compound(E), ( E = cast(_, _) ; E = ccast(_, _, _) ; E = not(_) ; cpp_float_truth(E) ), cpp_const_fold(E, V), !.
%% ... A CALL'S CONDITIONAL BY ITS CONDITION, AND LEFT WHERE THAT DOES NOT FOLD (1.6.214): `b ? gcd(b, a % b) : a' of a template's own values, not known yet, was unfolded to the evaluation's
%% depth, 512 calls of terms that double, a build with no end
cpp_const_reduce(cond(C, A, B), E) :- \+ cpp_fold_depth(0), A \== none, !, ( cpp_const_value(C, V) -> ( V == 0 -> cpp_const_reduce(B, E) ; cpp_const_reduce(A, E) ) ; E = cond(C, A, B) ).
cpp_const_reduce(E, E1) :- compound(E), !, E =.. [F|Xs], cpp_const_reduce_list(Xs, Ys), E1 =.. [F|Ys].
cpp_const_reduce(E, E).
cpp_const_reduce_list([], []).
cpp_const_reduce_list([X|Xs], [Y|Ys]) :- cpp_const_reduce(X, Y), cpp_const_reduce_list(Xs, Ys).
cpp_float_cmp(Op, A, B) :- memberchk(Op, ['==', '!=', '<', '>', '<=', '>=']), ( cpp_float_typed(A) -> true ; cpp_float_typed(B) ).
%% ... AND A FLOATING VALUE AS A TRUTH VALUE (1.6.193; [conv.bool], [expr.cond]/1, [expr.log.and]/1): the condition of `?:' and an operand of `&&' and `||'
cpp_float_truth(cond(C, _, _)) :- cpp_float_typed(C), !.
cpp_float_truth(bin(Op, A, B)) :- memberchk(Op, ['&&', '||']), ( cpp_float_typed(A) -> true ; cpp_float_typed(B) ), !.
cpp_has_float_truth(E) :- compound(E), ( cpp_float_truth(E) -> true ; E =.. [_|As], member(A, As), cpp_has_float_truth(A) ), !.
cpp_has_float_cmp(bin(Op, A, B)) :- cpp_float_cmp(Op, A, B), !.   % a condition that compares floating values: the evaluator decides it (cpp_const_bool/2)
cpp_has_float_cmp(not(E)) :- cpp_float_typed(E), !.
cpp_has_float_cmp(E) :- compound(E), E =.. [_|As], member(A, As), compound(A), cpp_has_float_cmp(A), !.
cpp_float_operand_in(E) :- ( cpp_float_typed(E) -> true ; E = bin(Op, A, B), memberchk(Op, ['+', '-', '*', '/']) -> ( cpp_float_operand_in(A) -> true ; cpp_float_operand_in(B) ) ; ( E = neg(A) ; E = pos(A) ; E = paren(A) ), cpp_float_operand_in(A) ).
cpp_float_typed(E) :- ( ccl_float_shaped(E) -> true ; ( E = call(_, _) ; E = id(_) ; E = member(_, _) ; E = index(_, _) ; E = arrow(_, _) ) -> catch(ccl_type_of(E, T), _, fail), T \== unknown, ccl_is_float(T) ).
cpp_fold_depth(D) :- ( nb_current('$cpp_fold_depth', D0) -> true ; D0 = 0 ), D = D0.   % its value read before it is compared (1.6.214): cpp_fold_depth(0) was true at every depth
cpp_param_binds([], _, []) :- !.
cpp_param_binds(_, [], []) :- !.
cpp_param_binds([param(T, N)|Ps], [A|As], [N-A1|B]) :- !, cpp_param_conv(T, A, A1), cpp_param_binds(Ps, As, B).
cpp_param_binds([param(T, N, _)|Ps], [A|As], [N-A1|B]) :- !, cpp_param_conv(T, A, A1), cpp_param_binds(Ps, As, B).
cpp_param_binds([_|Ps], [_|As], B) :- cpp_param_binds(Ps, As, B).
%% AN ARGUMENT IS ITS PARAMETER'S TYPE ([expr.call]/7, [dcl.init]/17.9; 1.6.22): 0.72's road bound it as written, so
%% `constexpr double de = kd(3);' over `constexpr double kd(double x) { return x / 4; }' folded `3 / 4', 0, where clang++
%% gives 0.75, and `f8(200)' over a `signed char' parameter 201, not -55: an argument of an integer or a floating
%% parameter is bound as its cast to that type, which ccl_const_eval/2 wraps and converts as C does (ccl_w_cast/3)
cpp_param_conv(T, A, cast(R, A)) :- catch(ccl_resolve_type(T, R), _, fail), ( ccl_is_integer(R) ; ccl_is_float(R) ), !.
%% ... and a reference to a base is that base's sub-object (1.6.214): `constexpr double z = get<2>(Tup<int, char, double>(1, 'b', 4.5))' was the first leaf's 1
cpp_param_conv(T, A, ccast(static, T, A)) :- nb_getval('$cpp_in_lib', no), cpp_eval_ref_type(T), cpp_eval_target_class(T, B), cpp_eval_static_class(A, [], D), D \== B, !.
cpp_param_conv(_, A, A).
%% 0.72'S ROAD BINDS AN ARGUMENT AS ITS VALUE where it folds in the caller's scope, as written where it does not (0.258): the body is
%% then folded with the caller's scope set aside (cpp_eval_body_scope/1), its free names the file's -- `return K;' read a caller's
%% local `const int K = 5;' where the file's K is 1, the one place 0.257 left the caller's names in a callee's body
cpp_road_args([], []).
cpp_road_args([P-A|Bs], [P-A1|Cs]) :- ( catch(cpp_const_value(A, K), _, fail) -> ( integer(K) -> A1 = int(K) ; K = big(_) -> A1 = int(K) ; K = bool(_) -> A1 = K ; A1 = A ) ; A1 = A ), cpp_road_args(Bs, Cs).
cpp_replace_ids(id(N), B, A) :- memberchk(N-A, B), !.
cpp_replace_ids(T, B, T1) :- compound(T), !, T =.. [F|Xs], cpp_replace_ids_list(Xs, B, Ys), T1 =.. [F|Ys].
cpp_replace_ids(T, _, T).
cpp_replace_ids_list([], _, []).
cpp_replace_ids_list([X|Xs], B, [Y|Ys]) :- cpp_replace_ids(X, B, Y), cpp_replace_ids_list(Xs, B, Ys).
cpp_type_or_value(D, A) :- ( cpp_is_type(D) -> cpp_type(D, A) ; cpp_targ_value(D, A) ).
%% THE CONVERSIONS OF A CONSTANT CALL'S ARGUMENTS (1.6.196; clang's CheckImplicitConversion): `constexpr int f8(signed char); constexpr int d
%% = f8(200);' and `const int c = f8(400);' fold here, and the call was gone before the lowering, which says an argument's word. A walk of
%% the program's tree says them: in an initializer that is no constexpr object's every word, and in a constant expression -- a constexpr
%% object's initializer, a static assertion, a scoped enumerator, a template's argument, a case's label, an `if constexpr' -- the
%% word of a value as wide as its signed target alone and a floating literal's, which clang says at once, where DiagRuntimeBehavior says
%% nothing there. '$cpp_ce' holds each, ce(Function's line or file, Kind, Word, Line): `now', `late' for what a function's body holds to its
%% end, `not' for one that the lowering would say of a call that it lowers (ir_ce_fn/5, ir_ce_file/0)
cpp_ce_words(Units) :- nb_setval('$cpp_ce', []), ( member(unit(Is), Units), ( cpp_ce_param_fn(Is) ; cpp_ce_nx_in(Is, _) ) -> findall(C, ( member(unit(Js), Units), cpp_ce_in(Js, C) ), Cs), nb_setval('$cpp_ce', Cs) ; true ).
cpp_ce_words(_).
%% ... only a unit that has a constexpr function's or constructor's parameter is walked
cpp_ce_param_fn(Is) :- member(I, Is), ( I = namespace(_, _, Js), is_list(Js) -> cpp_ce_param_fn(Js) ; I \= template(_, _, _), ck_sub_term(param(_, _, D), I), D \== none -> true ; I = function(_, _, _, _, [_|_], _, block([return(_, _)])) -> true ; I = declare(_, base(_, Ss)), member(class(_, _, _, Ms), Ss), is_list(Ms), member(M, Ms), ( M = ctor(_, Qs, [_|_], _, _) ; M = method(_, Qs, _, _, [_|_], _, _) ), memberchk(constexpr, Qs) ), !.
cpp_ce_in(Is, C) :- member(I, Is), cpp_ce_item(I, C).
cpp_ce_item(namespace(_, _, Js), C) :- is_list(Js), cpp_ce_in(Js, C).
cpp_ce_item(extern_c(_, Js), C) :- is_list(Js), cpp_ce_in(Js, C).
cpp_ce_item(declaration(L, _, B, Vs), C) :- ( cpp_ce_decl(file, L, B, Vs, C) ; member(var(_, _, I), Vs), cpp_ce_nx_in(I, E), cpp_ce_say(file, L, all, E, C) ).
cpp_ce_item(static_assert(L, E, _), C) :- cpp_ce_say(file, L, same, E, C).
cpp_ce_item(declare(L, base(_, Ss)), C) :- member(S, Ss), ( S = enum_class(_, Es), is_list(Es), member(enumerator(_, E), Es), E \== none, cpp_ce_say(file, L, same, E, C) ; S = class(_, _, _, Ms), is_list(Ms), cpp_ce_member(Ms, C) ).
cpp_ce_item(function(L, _, _, _, Ps, _, Body), C) :- ( cpp_ce_params_in(L, Ps, C) ; compound(Body), cpp_ce_body(L, Body, C) ).
cpp_ce_item(template(_, _, function(L, _, _, _, Ps, _, _)), C) :- cpp_ce_params_in(L, Ps, C).
%% ... a member's default argument's own conversion, which clang says at the parameter once (Sema::ActOnParamDefaultArgument), another's the read's word (1.6.214, ccl_dflt_notes/4);
%% and each one's calls
cpp_ce_param_conv(L, Ps, ce(file, now, W, L)) :- is_list(Ps), member(param(T, _, D), Ps), compound(D), cpp_dflt_word(T, D, _, W).
cpp_ce_params_in(L, Ps, C) :- is_list(Ps), member(param(_, _, D), Ps), compound(D), cpp_ce_say(file, L, all, D, C).
cpp_ce_member(Ms, C) :- member(M, Ms), ( M = method(L, _, _, _, Ps, _, Body), ( cpp_ce_param_conv(L, Ps, C) ; cpp_ce_params_in(L, Ps, C) ; compound(Body), cpp_ce_body(L, Body, C) )
    ; M = ctor(L, _, Ps, _, _), ( cpp_ce_param_conv(L, Ps, C) ; cpp_ce_params_in(L, Ps, C) )
    ; M = default_init(N, E), member(member(base(Q, _), N1, _), Ms), N1 == N, is_list(Q), memberchk(static, Q), memberchk(const, Q), memberchk(dmi_line(N, L), Ms), ( memberchk(constexpr, Q) -> Md = same ; Md = all ), cpp_ce_say(file, L, Md, E, C) ).
%% ... the operand of `noexcept', which nothing evaluates and clang converts (1.6.214): `bool b = noexcept(g(300));' of `int g(signed char)'
cpp_ce_nx_in(X, E) :- compound(X), X \= lambda(_, _, _, _), ( X = noexcept_expr(E0) -> E = E0 ; X =.. [_|As], member(A, As), cpp_ce_nx_in(A, E) ).
cpp_ce_body(FL, B, C) :- ck_sub_term(S, B), compound(S), ( S = expr(L, X) ; S = return(L, X) ; S = declaration(L, _, _, Vs), member(var(_, _, X), Vs) ), integer(L), cpp_ce_nx_in(X, E), cpp_ce_say(FL, L, all, E, C).
cpp_ce_body(FL, B, C) :- ck_sub_term(S, B), compound(S), ( S = declaration(L, _, T, Vs), cpp_ce_decl(FL, L, T, Vs, C) ; S = static_assert(L, E, _), cpp_ce_say(FL, L, same, E, C) ; S = case(L, E, _), cpp_ce_say(FL, L, same, E, C) ; S = if_constexpr(L, E, _, _), cpp_ce_say(FL, L, same, E, C) ).
cpp_ce_decl(FL, L, B, Vs, C) :- is_list(Vs), B = base(Q, Ss),
    (   member(tmpl(_, As), [B|Ss]), is_list(As), member(E, As), cpp_ce_say(FL, L, same, E, C)
    ;   member(typedef(tmpl(_, As)), Ss), is_list(As), member(E, As), compound(E), cpp_ce_say(FL, L, same, E, C)
    ;   member(var(_, fn(_, Ps, _), _), Vs), cpp_ce_params_in(L, Ps, C)
    ;   member(var(_, T, E0), Vs), E0 \== none, ( memberchk(constexpr, Q), FL == file -> Md = same ; T = base(TQ, _), is_list(TQ), memberchk(const, TQ), catch(( ccl_resolve_type(T, RT), ccl_is_arith(RT) ), _, fail), Md = all ),
        ( ( E0 = ctor(As) ; cpp_ce_record(T), E0 \= init(_), As = [E0] ) -> cpp_ce_ctor(T, As, Ps), cpp_ce_args(FL, L, Md, As, Ps, C) ; cpp_ce_say(FL, L, Md, E0, C) ) ).
cpp_ce_record(T) :- catch(cpp_class_of_type(T, _), _, fail), !.
cpp_ce_ctor(T, As, Ps) :- length(As, K), catch(cpp_class_of_type(T, Cl), _, fail), catch(cpp_class(Cl, cls(_, _, Ms, _, _, _)), _, fail), findall(P1, ( member(ctor(_, _, P1, _, _), Ms), length(P1, K) ), [Ps]).
%% ... an expression's calls in the order of clang++'s walk (1.6.214; Sema's AnalyzeImplicitConversions, whose list of what is to be asked is taken from its end): a call's
%% arguments from the right, each one's own conversion before what it holds, an operator's operands from the right, a conditional's parts from the left
cpp_ce_say(FL, L, Md, E, C) :- compound(E), \+ E = lambda(_, _, _, _),
    (   E = call(F, As), is_list(As) -> ( As \== [], cpp_ce_params(F, As, Ps0) -> Ps = Ps0 ; Ps = none ), cpp_ce_args(FL, L, Md, As, Ps, C)
    ;   E =.. [_|Ts], ( E = cond(_, _, _) -> Rs = Ts ; reverse(Ts, Rs) ), member(A, Rs), cpp_ce_say(FL, L, Md, A, C) ).
cpp_ce_args(FL, L, Md, As, Ps, C) :- ( is_list(Ps) -> length(As, K), append(Ps1, _, Ps), length(Ps1, K), !, reverse(Ps1, RPs) ; RPs = none ), reverse(As, RAs), nth0(I, RAs, A),
    ( RPs \== none, nth0(I, RPs, P), arg(1, P, T), cpp_ce_word(FL, L, Md, A, T, C) ; cpp_ce_say(FL, L, Md, A, C) ).
cpp_ce_params(id(F), As, Ps) :- atom(F), length(As, K), findall(P1, ( catch('$cpp_fn'(F, _, P1, _, _), _, fail), length(P1, K) ), Pss0), sort(Pss0, [Ps]), \+ catch(cpp_template(F, _, _), _, fail), !.
cpp_ce_params(member(X, M), As, Ps) :- atom(M), length(As, K), catch(( ccl_type_of(X, T), T \== unknown, cpp_class_of_type(T, Cl), cpp_class(Cl, cls(_, _, Ms, _, _, _)) ), _, fail), findall(P1, ( member(method(_, _, _, M, P1, _, _), Ms), length(P1, K) ), [Ps]).
cpp_ce_word(FL, L, Md, A0, T, ce(FL, K, W, L)) :- \+ ( A0 = init(_) ), catch(( cpp_type(T, T1), ccl_type_of(A0, ET), ET \== unknown, ( catch(ccl_const_eval(A0, _), _, fail) -> A = A0 ; cpp_const_value(A0, V), integer(V) -> A = cast(ET, int(V)) ; A = A0 ), ir_const_conv_word(A, ET, T1, W) ), _, fail), nonvar(W),
    ( cpp_ce_at_once(W, A, ET, T1) -> K = now ; Md == same -> K = not ; FL == file -> K = now ; K = late ), !.
cpp_ce_at_once(W, A, ET, T) :- ( functor(W, lit_conv, _) -> true ; ccl_const_eval(A, V), integer(V), V > 0, ccl_resolve_type(ET, ER), ccl_cast_shape(ER, _, true), ccl_resolve_type(T, TR), ccl_cast_shape(TR, N, true), V >= 1 << (N - 1), V < 1 << N ), !.
%% ---- a constexpr function's own words (1.6.214; [dcl.constexpr]/3, /4, clang's CheckConstexprFunctionDefinition and isPotentialConstantExpr) ----
%% A CONSTEXPR FUNCTION BEFORE C++23 HAS A LITERAL RESULT, LITERAL PARAMETERS AND LITERAL LOCALS, AND SOME CALL OF IT IS A CONSTANT: `constexpr int f() { S s(3); return s.v; }' over a class with
%% no constexpr constructor was built with no word, and so was `constexpr int g() { return nc(); }' of a function that is not constexpr. Each function of the program with a body, a free one, a member
%% and a constructor, no template and no instance, is asked once it is made: its result, its parameters and its declarations in clang++'s order, the first fault alone, the extensions'
%% warnings on the way; then a body with no `return'; then its evaluation with its parameters unseen, whose fault is `constexpr function never produces a constant expression' with the
%% evaluation's note, a function still. One that has the first kind of fault is none that a constant expression's own error is said of ('$cpp_cxfn_bad'). At C++23 only a virtual base's word is left
cpp_cxfn_after(I, Js0, Js) :- nb_getval('$cpp_in_lib', no), nb_setval('$cpp_cxfn_rs', []), catch(cpp_cxfn_item(I, Js0), E, true), !, ( nonvar(E) -> throw(E) ; true ), nb_getval('$cpp_cxfn_rs', Rs0), findall(R, member(first(R), Rs0), Fs), findall(R, ( member(R, Rs0), R \= first(_) ), Rs1), reverse(Rs1, Rs), append(Fs, Js0, Js1), append(Js1, Rs, Js).
cpp_cxfn_after(_, Js, Js).
cpp_cxfn_item(function(L, _, Ret, N, Ps, _, Body), Js) :- atom(N), compound(Body), Body = block(_), \+ catch('$cpp_inst_at'(N, _, _), _, fail), cpp_cxfn_word(L, N, Ret, W), \+ ( cpp_auto_params(Ps, 0, _, TPs), TPs \== [] ), !,
    ( member(function(_, _, _, Nm, Ps1, _, block(_)), Js) -> true ; Nm = none ),
    (   ccl_std_at_least(23) -> cpp_cxfn_mark(Nm, Body) ; cpp_cxfn_ask(none, L, fn(function, W), Ret, Ps, Body, Bad), ( Nm == none -> true ; Bad == yes -> assertz('$cpp_cxfn_bad'(Nm)), assertz('$cpp_cxfn_err'(Nm)) ; cpp_cxfn_never(L, function, W, none, Nm, Ps1, Body), cpp_cxfn_mark(Nm, Body) ) ).
cpp_cxfn_item(function(L, _, Ret, scoped(P, M), Ps, V, Body), _) :- compound(Body), Body = block(_), is_list(P), ( catch(cpp_member_path_class(P, C), _, fail) -> true ; P = [C1], catch(cpp_class_item_name(C1, C), _, fail) ), !, cpp_class(C, cls(_, _, Ms, _, _, _)), cpp_params_key(Ps, Key),
    member(method(_, Qs, _, M1, Ps1, _, _), Ms), M1 == M, cpp_cxfn_quals_word(Qs, W), cpp_params_key(Ps1, Key1), Key1 == Key, !, cpp_cxfn_member(struct, C, method(L, Qs, Ret, M, Ps, V, Body), Qs, W).
cpp_cxfn_item(ctor_def(L, C0, Qs, Ps, Is, Body), _) :- is_list(Qs), cpp_cxfn_quals_word(Qs, W), !, catch(cpp_class_item_name(C0, C), _, fail), cpp_cxfn_member(struct, C, ctor(L, Qs, Ps, Is, Body), Qs, W).
cpp_cxfn_item(declare(_, base(_, [S])), _) :- cpp_cxfn_class(S, K, C0, Ms), !, ( catch(cpp_class_item_name(C0, C), _, fail) -> true ; C = C0 ), atom(C), \+ cpp_class_is_inst(C), \+ cpp_lib_class(C), cpp_cxfn_members(Ms, K, C).
cpp_cxfn_item(template(_, _, declare(_, base(_, [S]))), _) :- \+ ccl_std_at_least(20), cpp_cxfn_class(S, _, _, Ms), forall(( member(M, Ms), M = dtor(_, Qs, _), is_list(Qs), cpp_cxfn_quals_word(Qs, W) ), cpp_cxfn_member(struct, none, M, Qs, W)).   % a class template's, at its own line (1.6.219)
cpp_cxfn_class(class(K, C, _, Ms), K, C, Ms) :- is_list(Ms).
cpp_cxfn_class(union(C, Ms), union, C, Ms) :- is_list(Ms).
cpp_cxfn_members(Ms, K, C) :- forall(( member(M, Ms), cpp_cxfn_quals(M, Qs), cpp_cxfn_quals_word(Qs, W) ), cpp_cxfn_member(K, C, M, Qs, W)),
    forall(( member(nested(base(_, [S])), Ms), cpp_cxfn_class(S, K1, N1, Ms1), atom(N1) ), ( atomic_list_concat([C, '.', N1], C1), ( catch(cpp_class(C1, _), _, fail) -> cpp_cxfn_members(Ms1, K1, C1) ; true ) )).
cpp_cxfn_quals_word(Qs, W) :- ( memberchk(consteval, Qs) -> W = consteval ; memberchk(constexpr, Qs) -> W = constexpr ).
cpp_cxfn_quals(method(_, Qs, _, _, _, _, _), Qs) :- is_list(Qs).
cpp_cxfn_quals(ctor(_, Qs, _, _, _), Qs) :- is_list(Qs).
cpp_cxfn_quals(dtor(_, Qs, _), Qs) :- is_list(Qs).
%% ... whether the function is one: the reader's set of the names declared so, and of an overloaded name the words before it on its line
cpp_cxfn_word(_, _, base(Q, _), consteval) :- is_list(Q), memberchk(consteval, Q), !.
cpp_cxfn_word(L, N0, _, constexpr) :- atomic_list_concat(Np, '.', N0), last(Np, N), catch(ccl_set_has('$ccl_cxfns', N), _, fail), ( ( N0 \== N ; cpp_fn_overloaded(N) ) -> nb_getval('$ccl_src_file', F), ( ccl_line_plain(L, F, L1) -> true ; L1 = L ), catch(dr_en_toks(F, Ts), _, fail), append(Pre, [tok(id, N, L2), tok(p, '(', _)|_], Ts), integer(L2), L2 >= L1, !, reverse(Pre, Rs), cpp_cxfn_words(Rs) ; true ).
cpp_cxfn_words([T|Ts]) :- \+ ( T = tok(p, P, _), memberchk(P, [';', '{', '}']) ), ( T = tok(_, constexpr, _) -> true ; cpp_cxfn_words(Ts) ).
%% ... a member's: a virtual one below C++20, a class with a virtual base, a destructor below C++20, and what every function is asked
cpp_cxfn_member(_, _, dtor(L, _, _), _, W) :- !, ( ccl_std_at_least(20) -> true ; cpp_cxfn_said(L, fault(['destructor cannot be declared ', W])) ).
cpp_cxfn_member(K, C, M, Qs, _) :- arg(1, M, L), ( M = ctor(_, _, _, _, Bd) -> KW = constructor ; M = method(_, _, _, _, _, _, Bd), KW = 'member function' ), Bd \== default, Bd \== none, Bd \= '$deleted'(_), \+ memberchk(static, Qs),
    catch(cpp_vbases_of(C, Vs), _, fail), Vs = [_|_], !, length(Vs, N), ( N =:= 1 -> S = '' ; S = es ), findall(n(class(C), ['virtual base class declared here']), member(_, Vs), Ns), cpp_cxfn_said(L, with_notes(fault(['constexpr ', KW, ' not allowed in ', K, ' with virtual base class', S]), Ns)).
cpp_cxfn_member(_, C, M, _, _) :- ccl_std_at_least(23), !, ( ( M = method(_, _, _, _, _, _, Bd) ; M = ctor(_, _, _, _, Bd) ), nonvar(Bd), Bd = block(_), catch(cpp_member_mangled(C, M, Name), _, fail) -> cpp_cxfn_mark(Name, Bd) ; true ).
cpp_cxfn_member(_, C, method(L, _, _, M, Ps, _, _), Qs, _) :- \+ ccl_std_at_least(20), \+ memberchk(virtual, Qs), catch(cpp_cxfn_overridden(C, M, Ps, Ns), _, fail), !, cpp_cxfn_said(L, with_notes(fault(['virtual function cannot be constexpr']), Ns)).
cpp_cxfn_member(_, C, M, Qs, W) :- ( M = method(L, _, Ret, _, Ps, _, Bd), K = function ; M = ctor(L, _, Ps, _, Bd), K = constructor, Ret = none, \+ memberchk(inherited, Qs) ), nonvar(Bd), Bd = block(_), !, cpp_cxfn_ask(C, L, fn(K, W), Ret, Ps, Bd, Bad),
    ( K == constructor, Bad \== yes -> cpp_cxfn_unset(C, L, M) ; true ),
    (   catch(cpp_member_mangled(C, M, Name), _, fail), '$cpp_ownfn'(Name, function(_, _, _, Name, Ps1, _, block(_))) -> ( Bad == yes -> assertz('$cpp_cxfn_bad'(Name)), assertz('$cpp_cxfn_err'(Name)) ; ( M = ctor(_, _, [_|_], [_|_], _) -> Bd1 = none ; Bd1 = Bd ), cpp_cxfn_never(L, K, W, C, Name, Ps1, Bd1), cpp_cxfn_mark(Name, Bd) ) ; true ).
cpp_cxfn_member(_, _, _, _, _).
%% ... below C++20 a constructor that leaves a scalar with no value: neither an initializer nor a default member initializer names it
cpp_cxfn_unset(_, _, _) :- ccl_std_at_least(20), !.
cpp_cxfn_unset(C, L, ctor(_, _, _, Is, _)) :- '$cpp_union'(C), !, cpp_class(C, cls(_, Data, _, _, Ds, _)), ( Is \== [], Is \== none -> true ; Ds \== [] -> true ; member(member(_, N, _), Data), atom(N) -> cpp_cxfn_warn(L, 'constexpr union constructor that does not initialize any member', 20, []) ; true ).
cpp_cxfn_unset(C, L, ctor(_, _, _, Is, _)) :- ( is_list(Is) -> Is1 = Is ; Is1 = [] ), \+ ( member(init(N0, _), Is1), atom(N0), cpp_own_name(C, N0) ), cpp_class(C, cls(_, Data, _, _, Ds, _)),
    nb_getval('$ccl_src_file', F),
    findall(n(ML, 'member not initialized by constructor'), ( member(member(T, N, _), Data), atom(N), \+ sub_atom(N, 0, 1, _, '$'), \+ memberchk(init(N, _), Is1), \+ memberchk(N-_, Ds), cpp_cxfn_scalar(C, T), catch(dr_member_line(F, C, N, ML), _, fail) ), Ns), Ns \== [], !,
    cpp_cxfn_warn(L, 'constexpr constructor that does not initialize all members', 20, Ns).
cpp_cxfn_unset(_, _, _).
cpp_cxfn_overridden(C, M, Ps, [n(in(B, LB), ['overridden virtual function is here'])]) :- length(Ps, N), cpp_cxfn_ancestor(C, 8, B), cpp_class(B, cls(_, _, Ms, _, _, _)), member(method(LB, Qs, _, M, Ps1, _, _), Ms), length(Ps1, N), is_list(Qs), memberchk(virtual, Qs), !.
cpp_cxfn_ancestor(C, D, B) :- D > 0, cpp_direct_bases(C, Bs), member(B0, Bs), atom(B0), ( B = B0 ; D1 is D - 1, cpp_cxfn_ancestor(B0, D1, B) ).
%% ... the faults of the declaration and of the body; Bad is bound where one is said that leaves no function to a constant expression
cpp_cxfn_ask(C, L, fn(K, W), Ret, Ps, Body, Bad) :- nb_setval('$cpp_cxfn_wl', []), ( cpp_cxfn_sig(C, K, W, Ret, Ps, Fl) -> cpp_cxfn_said(L, Fl), Bad = yes ; cpp_cxfn_body(C, L, K, W, Ret, Body, Bad) ).
cpp_cxfn_sig(C, K, W, Ret, _, Fl) :- Ret \== none, cpp_cxfn_nonlit(C, Ret, A, N), !, Fl = with_notes(fault([W, ' ', K, '\'s return type \'', A, '\' is not a literal type']), N).
cpp_cxfn_sig(C, K, W, _, Ps, with_notes(fault([W, ' ', K, '\'s ', O, ' parameter type \'', A, '\' is not a literal type']), N)) :- nth1(I, Ps, P), compound(P), functor(P, param, _), arg(1, P, T), cpp_cxfn_nonlit(C, T, A, N), !, cpp_ordinal(I, O).
cpp_cxfn_nonlit(C, T0, A, N) :- nonvar(T0), \+ cpp_has_auto(T0), catch(( C == none -> cpp_type(T0, T) ; cpp_in_class(C, cpp_type(T0, T)) ), _, fail), catch(cpp_literal_class(T, RC), _, fail), catch(cpp_nonliteral_notes(RC, N), _, fail), catch(ir_type_aka(T, A), _, fail), !.
cpp_cxfn_body(C, L, K, W, Ret, Body, Bad) :- findall(E, cpp_cxfn_ev(Body, L, E), Es0), cpp_cxfn_events(Es0, C, K, B),
    (   B == yes -> Bad = yes
    ;   ( member(old(LG, V), Es0), V == 23 -> Lv = 23, LS = LG ; \+ ccl_std_at_least(20), member(old(LG, 20), Es0) -> Lv = 20, LS = LG ; Lv = none ), ( Lv == none -> true ; atom_concat('use of this statement in a constexpr ', K, T), cpp_cxfn_warn(LS, T, Lv, []) ),
        (   K == function, \+ cpp_has_auto(Ret), \+ memberchk(ret, Es0), \+ ( nb_current('$cpp_tdef_now', TN), TN \== none, nb_current('$cpp_tdef_ret', yes) ), \+ ( catch(( C == none -> cpp_type(Ret, RT) ; cpp_in_class(C, cpp_type(Ret, RT)) ), _, fail), ccl_resolve_type(RT, base(_, [void])) ) -> cpp_cxfn_said(L, fault(['no return statement in ', W, ' function'])), Bad = yes ; true ) ).
%% ... what the body holds, in its order: a declaration, a statement of a later level, a return; what an expression holds is none of its
cpp_cxfn_ev(T, _, _) :- \+ compound(T), !, fail.
cpp_cxfn_ev([X|Xs], L, E) :- !, ( cpp_cxfn_ev(X, L, E) ; cpp_cxfn_ev(Xs, L, E) ).
cpp_cxfn_ev(return(_, _), _, E) :- !, E = ret.
cpp_cxfn_ev(declaration(L, Sto, B, Vs), _, E) :- !, is_list(Vs), member(V, Vs), E = var(L, Sto, B, V).
cpp_cxfn_ev(decl(B, Vs), L, E) :- !, is_list(Vs), member(V, Vs), E = var(L, none, B, V).
cpp_cxfn_ev(T, L0, E) :- functor(T, F, _), \+ memberchk(F, [expr, lambda, stmt_expr, typedef, using, declare, static_assert, var, bin, call, assign]), ( arg(1, T, L), integer(L) -> true ; L = L0 ),
    (   F == try, E = old(L, 20) ; memberchk(F, [gnu_asm, asm, asm_goto]), E = old(L, 20) ; memberchk(F, [goto, label, igoto]), E = old(L, 23) ; arg(_, T, X), cpp_cxfn_ev(X, L, E) ).
cpp_cxfn_events([], _, _, _).
cpp_cxfn_events([var(L, Sto, B, var(N, T, I))|Es], C, K, Bad) :- atom(N), Sto \== extern, !,
    ( Sto == static -> D = 'a static' ; ( cpp_cxfn_has(B, thread_local) ; cpp_cxfn_has(T, thread_local) ) -> D = 'a thread_local' ; D = none ),
    ( D == none -> true ; atomic_list_concat(['definition of ', D, ' variable in a constexpr ', K], T1), cpp_cxfn_warn(L, T1, 23, []) ),
    (   cpp_cxfn_nonlit(C, T, A, Nt) -> cpp_cxfn_said(L, with_notes(fault(['variable of non-literal type \'', A, '\' cannot be defined in a constexpr ', K, ' before C++23']), Nt)), Bad = yes
    ;   ( I == none, \+ ccl_std_at_least(20), cpp_cxfn_scalar(C, T) -> atom_concat('uninitialized variable in a constexpr ', K, T2), cpp_cxfn_warn(L, T2, 20, []) ; true ), cpp_cxfn_events(Es, C, K, Bad) ).
cpp_cxfn_events([_|Es], C, K, Bad) :- cpp_cxfn_events(Es, C, K, Bad).
cpp_cxfn_has(base(Q, _), W) :- is_list(Q), memberchk(W, Q).
cpp_cxfn_scalar(C, T0) :- catch(( C == none -> cpp_type(T0, T) ; cpp_in_class(C, cpp_type(T0, T)) ), _, fail), cpp_cxfn_scalar_(T).
cpp_cxfn_scalar_(T) :- catch(once(ccl_resolve_type(T, R)), _, fail), ( R = arr(_, E) -> cpp_cxfn_scalar_(E) ; R = ptr(_, _) -> true ; ccl_is_arith(R) -> true ; cpp_enum_place(R, _) ).
%% ... an extension's word, before the function's error in the order of the words, which stands at the function's line ('$cpp_cxfn_ord', dr_merge_by_line/3)
cpp_cxfn_warn(L, T0, V, Ns) :- atomic_list_concat([T0, ' is a C++', V, ' extension'], T), atomic_list_concat([' [-Wc++', V, '-extensions]'], Fg), cpp_at_line(L, cpp_warn(say(T, Fg, Ns))), ( nb_current('$cpp_cxfn_wl', Ls) -> true ; Ls = [] ), nb_setval('$cpp_cxfn_wl', [L|Ls]).
%% ... an error that leaves the function's code as it is: thrown by a build that stops at its first, else kept beside the item
cpp_cxfn_said(L, W) :- ( nb_current('$cpp_cxfn_wl', [Lw|Lws]) -> assertz('$cpp_cxfn_ord'(W, [Lw|Lws])) ; true ), E = error(not_lowered(W), where(file, line(L))), ( cpp_rc_on -> cpp_at_line(L, cpp_rc_err(E, [], N)), nb_getval('$cpp_cxfn_rs', Rs), nb_setval('$cpp_cxfn_rs', ['$refused'(L, N)|Rs]) ; throw(E) ).
%% ... AND WHETHER ANY CALL OF IT IS A CONSTANT: its body evaluated over parameters that are not seen, in ten thousand steps; what stops it with a cause is clang++'s note, and a parameter's value is none
cpp_cxfn_never(L, K, W, C, Name, Ps, Body) :- '$cpp_ownfn'(Name, function(_, _, _, Name, _, _, block(Ss))), !, cpp_eval_watch, nb_setval('$cpp_eval_potential', yes), nb_setval('$cpp_eval_passed', []), ( nb_current('$cpp_eval_from', F0) -> true ; F0 = 0 ), nb_setval('$cpp_eval_from', 190000),
    ( K == constructor -> Ps = [_|Ps1], cpp_cxfn_unseen(Ps1, As), G = cpp_eval_construct(base([], [typedef(C)]), Name, As, _) ; cpp_cxfn_unseen(Ps, As), G = cpp_eval_call(Name, Ps, Ss, As, _) ), ( catch(cpp_with_ce(G), _, fail) -> true ; true ), nb_setval('$cpp_eval_from', F0), nb_setval('$cpp_eval_potential', no), cpp_eval_soft_first,
    (   nb_getval('$cpp_eval_why', why(Kd, L1, Fs0)), cpp_cxfn_cause(Kd, Ps), append(Fs, [_], Fs0) -> nb_setval('$cpp_eval_why', why(Kd, L1, Fs)), ( cpp_eval_said(L, Ns) -> true ; Ns = [] )
    ;   Kd = none, cpp_cxfn_first(Body, Ns) -> true ; Ns = [] ), nb_setval('$cpp_eval_why', none),
    ( Ns == [] -> true ; assertz('$cpp_cxfn_err'(Name)), cpp_cxfn_said(L, with_notes(fault([W, ' ', K, ' never produces a constant expression [-Winvalid-constexpr]']), Ns)), ( ( Kd == div ; compound(Kd), functor(Kd, KF, _), memberchk(KF, [overflow, shift, shift_neg, index, beyond]) ), nb_getval('$cpp_cxfn_rs', [R|Rs]) -> nb_setval('$cpp_cxfn_rs', [first(R)|Rs]) ; true ) ).   % (before the code's own warning of the same fault, which clang++ says last)
cpp_cxfn_never(_, _, _, _, _, _, _).
%% ... a static object that every call of it defines is a step that no constant evaluation makes, where the desugaring has it as the file's
cpp_cxfn_mark(Name, Body) :- atom(Name), Name \== none, cpp_cxfn_first(Body, _), Body = block(Ss), member(S, Ss), \+ cpp_cxfn_passes(S), !, ( S = declaration(L, Sto, _, _) -> ( Sto == static -> K = static ; K = thread_local ), assertz('$cpp_cxfn_stat'(Name, L, K)) ; true ).
cpp_cxfn_mark(_, _).
cpp_cxfn_unseen([], []).
cpp_cxfn_unseen([_|Ps], ['$val'('$unseen'(param))|As]) :- cpp_cxfn_unseen(Ps, As).
cpp_cxfn_cause(K, Ps) :- compound(K), !, functor(K, F, _), memberchk(F, [nce, overflow, shift, shift_neg, index, beyond, flt_range, uninit, trap, nonconst, inactive, lone, const_mod, unrelated]), \+ ( K = nonconst(N), member(P, Ps), arg(2, P, N) ).
cpp_cxfn_cause(K, _) :- memberchk(K, [div, null, null_field, throw, dyn, dfree, uaf, steps, rcast, recast, from_void]).
%% ... a statement that the evaluation of every call meets and that is no step of one: a static object that is no constant, a goto, an asm
cpp_cxfn_first(block(Ss), Ns) :- member(S, Ss), \+ cpp_cxfn_passes(S), !, cpp_cxfn_stops(S, Ns).
cpp_cxfn_first(block(_), []) :- fail.
cpp_cxfn_passes(declaration(_, Sto, B, _)) :- Sto \== static, \+ cpp_cxfn_has(B, thread_local).
cpp_cxfn_passes(declaration(_, static, B, Vs)) :- ( cpp_cxfn_has(B, constexpr) -> true ; cpp_cxfn_has(B, const), \+ ( member(var(_, _, I), Vs), I == none ) ).
cpp_cxfn_passes(expr(_, X)) :- \+ ( ck_sub_term(Y, X), compound(Y), functor(Y, F, _), memberchk(F, [call, new, new_at, throw, lambda, stmt_expr]) ).
cpp_cxfn_passes(empty).
cpp_cxfn_passes(typedef(_, _)).
cpp_cxfn_stops(declaration(L, Sto, _, _), [n(L, ['control flows through the definition of a ', W, ' variable'])]) :- ( Sto == static -> W = static ; W = thread_local ).
cpp_cxfn_stops(goto(L, _), [n(L, ['subexpression not valid in a constant expression'])]).
cpp_cxfn_stops(S, [n(L, ['subexpression not valid in a constant expression'])]) :- functor(S, F, _), memberchk(F, [gnu_asm, asm, asm_goto, igoto]), arg(1, S, L).
