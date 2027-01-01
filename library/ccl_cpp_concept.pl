%% ccl_cpp_concept.pl -- C++20 concepts and the function's own name: satisfaction, requires-expressions, __func__ and
%% std::source_location. A part of the C++ desugaring that ccl_cpp.pl loads (0.223): its rules as they stood there,
%% in their order.

%% ---- C++20 concepts: satisfaction ----------------------------------------------------------
%% a constraint holds when its concept's expression holds under the arguments: `&&', `||', `!',
%% a requires-expression whose requirements type-check under its parameters (an expression has a
%% type, a type resolves, a compound's type satisfies its concept, a nested one holds), else a
%% constant expression that is not 0; a trait of libc++'s has no body here and is refused
cpp_satisfied(bin('&&', A, B)) :- !, cpp_satisfied(A), cpp_satisfied(B).
cpp_satisfied(bin('||', A, B)) :- !, ( cpp_satisfied(A) -> true ; cpp_satisfied(B) ).
cpp_satisfied(not(E)) :- !, \+ ( b_setval('$cpp_atom_off', yes), cpp_satisfied(E) ).
cpp_satisfied(bool(true)) :- !.
cpp_satisfied(bool(false)) :- !, fail.
cpp_satisfied(tmpl(N, Args0)) :- atom(N), cpp_nested_template(N, MN), cpp_variable_template(MN), !, cpp_targ_values(Args0, Args), cpp_instantiate_variable(MN, Args, E), ( ccl_const_eval(E, V) -> V =\= 0 ; cpp_refuse(0, constraint_unknown(tmpl(N, Args))) ).   % ... and the class's own member's, `requires ok<T>' (1.6.196)
cpp_satisfied(tmpl(N, Args0)) :- cpp_variable_template(N), !, cpp_targ_values(Args0, Args), cpp_instantiate_variable(N, Args, E),   % a VARIABLE template in a requires-clause is its value: `requires (!is_same_v<...> && is_constructible_v<_Tp &, _Up>)' on optional<T &>, taken for a concept-id
    ( ccl_const_eval(E, V) -> V =\= 0 ; cpp_refuse(0, constraint_unknown(tmpl(N, Args))) ).
cpp_satisfied(tmpl(C, Args)) :- !, cpp_concept_holds(C, Args).
cpp_satisfied(id(C)) :- atom(C), '$cpp_concept'(C, _), !, cpp_concept_holds(C, []).
cpp_satisfied(requires_expr(Ps0, Reqs)) :- !,
    cpp_plain_params(Ps0, Ps), ( nb_getval('$cpp_making', []) -> G = cpp_requirements_hold(Reqs) ; G = cpp_softly(cpp_requirements_hold(Reqs)) ), cpp_in_frame(( ccl_declare_params(Ps), catch(G, error(not_lowered(_), _), fail) )).   % a refusal inside a requirement is the requirement not met (SFINAE), never the program's error
cpp_satisfied(E) :- nb_getval('$cpp_in_lib', no), cpp_void_sized(E, _), !, fail.   % a void's or a function's size (1.6.219): `sizeof(T) <= 4' of a void was GNU's 1, and the concept held
%% ... AN ATOM OF ANOTHER TYPE THAN bool IS ILL-FORMED, NO ANSWER ([temp.constr.atomic]/3; 1.6.291): `concept E = T::v;' over a `static constexpr int v = 1' held
cpp_satisfied(E) :- nb_getval('$cpp_in_lib', no), \+ nb_current('$cpp_atom_off', yes), catch(cpp_atom_unbool(E, T), _, fail), !, throw(error(not_lowered(atomic_not_bool(T)), _)).
cpp_satisfied(E) :- ( ccl_const_eval(E, V) -> V =\= 0 ; cpp_req_ctx(X), catch(cpp_expr(X, E, E1), _, fail), cpp_with_ce(cpp_const_bool(E1, V1)) -> V1 == true ; nb_getval('$cpp_in_lib', no), catch(cpp_req_fault(expr(E), _), _, fail) -> fail ; cpp_refuse(0, constraint_unknown(E)) ).   % a nested requirement `requires _IsSame<...>::value;' is a static's value, folded through the desugaring (0.44's `X<T>::value')
%% ... AND A CONSTEXPR CALL IN IT through the evaluator (0.200; [temp.constr.atomic]/3, an atomic constraint is a constant
%% expression, and its evaluation is manifestly constant-evaluated, [expr.const]/20): libc++ 18's chrono inserter of a
%% `sys_time<_Duration>' requires `_Duration{1} < days{1}', a call of duration's `operator<' over two temporaries, which
%% ccl_const_eval/2 alone does not fold, so the constraint was refused and no inserter took a time point of seconds
%% ... A SUBSTITUTION'S CONTEXT (1.6.296; [temp.deduct]/8): what clang warns of elsewhere as an extension of its own makes the substitution fail there (a word marked SFINAEFailure)
cpp_softly(G) :- ( nb_current('$cpp_soft', S0) -> true ; S0 = no ), nb_setval('$cpp_soft', yes), ( catch(G, E, ( nb_setval('$cpp_soft', S0), throw(E) )) -> nb_setval('$cpp_soft', S0) ; nb_setval('$cpp_soft', S0), fail ).
cpp_concept_known(N) :- atom(N), ( '$cpp_concept'(N, _) -> true ; cpp_hdr_join_concept(N) ).
cpp_hdr_join_concept(N) :- cpp_hdr_join(N), '$cpp_concept'(N, _), !.
cpp_concept_holds(C, Args) :-
    ( cpp_concept_known(C) -> true ; nb_getval('$cpp_in_lib', no), Args \= [_, _|_], catch('$cpp_tmpl'(C, _, declaration(VL, _, _, [var(_, VT, _)])), _, fail), VT \= fn(_, _, _) -> nb_setval('$ir_fail_note', gnotes([n(line(VL), ['template is declared here'])])), cpp_refuse_stmt(fault(['use of variable template ''', C, ''' requires template arguments'])) ; cpp_refuse(0, concept_without_body(C)) ),
    cpp_types(Args, Args1),
    (   ground(Args1), '$cpp_ccm'(C, A0, R0), A0 == Args1 -> R0 == yes                              % A CONCEPT'S SATISFACTION IS REMEMBERED (0.112), as C++ caches it ([temp.constr.atomic]: one answer per arguments, a second one ill-formed): libc++'s ranges asked 3463 concept-ids of 97 kinds in one build -- `same_as<I &, I &>' 552 times
    ;   once('$cpp_concept'(C, concept(TPs, E))), cpp_bind_targs(TPs, Args1, B), cpp_subst(E, B, E1),
        ( cpp_softly(cpp_concept_asked(C, Args1, E1)) -> R = yes ; cpp_trace(concept_unsatisfied(C, Args1)), R = no ),   % a concept's body is at namespace scope, never the asking class's -- nor the asking function's (0.182, above)
        ( ground(Args1) -> assertz('$cpp_ccm'(C, Args1, R)) ; true ),
        R == yes ).   % the concept that failed is named under the trace (0.109)
cpp_concept_asked(C, Args, E) :- ( nb_current('$cpp_atom_off', O) -> true ; O = no ), b_setval('$cpp_atom_off', no), cpp_concept_asked_(C, Args, E), b_setval('$cpp_atom_off', O).
cpp_concept_asked_(C, Args, E) :- catch(cpp_with_req_ctx(none, cpp_isolated(cpp_satisfied(E))), error(not_lowered(atomic_not_bool(T)), P), ( var(P), nb_current('$ccl_src_file', F), catch(dr_en_part_line(ctok(concept(C), none, 0), F, CL), _, fail), nb_getval('$cpp_line', L), integer(L), findall(AT, ( member(A, Args), catch(dr_ci_arg(A, AT), _, fail) ), ATs), atomic_list_concat(ATs, ', ', AS), atomic_list_concat([C, '<', AS, '>'], S)
    -> ( nb_current('$ccl_constr_bad', Bs), memberchk(CL, Bs) -> true ; Er = with_notes(fault(['atomic constraint must be of type \'bool\' (found \'', T, '\')']), [n(L, ['while checking the satisfaction of concept \'', S, '\' requested here'])]), nb_setval('$cpp_atom_err', e(CL, Er)), cpp_refuse(CL, Er) ) ; throw(error(not_lowered(atomic_not_bool(T)), P)) )).
cpp_atom_unbool(E, S) :- compound(E), E \= requires_expr(_, _), E \= tmpl(_, _), cpp_req_ctx(X), ( catch(cpp_expr(X, E, E1), _, fail) -> true ; E1 = E ), catch(ccl_type_of(E1, T0), _, fail), T0 \== unknown, ccl_unref(T0, T), ccl_resolve_type(T, R), ccl_is_arith(R), \+ ccl_is_bool_type(R), ir_type_aka(T, S0), ( ( E = scoped(_, _) ; E = id(_) ), \+ sub_atom(S0, 0, _, _, 'const ') -> atom_concat('const ', S0, S) ; S = S0 ).
%% OF TWO TEMPLATES OF ONE SIGNATURE THE MORE CONSTRAINED IS THE BETTER ([temp.constr.order], [temp.func.order]/6.4; 1.6.214): `int pick(auto)', `int pick(Integral auto)' and
%% `int pick(Signed auto)' over `concept Signed = Integral<T> && ...' answered the first declared, with no word, and so did two partial specializations of one pattern. A
%% constraint is its normal form ([temp.constr.normal]): the conjunctions and the disjunctions of its atoms, each concept-id its concept's own expression, an atom known by the
%% concept and the place in it where it stands and by its arguments; the template's parameters are named by their places. One subsumes another where each clause of
%% its disjunctive form has an atom of each clause of the other's conjunctive one
cpp_more_constrained(Y, H) :- cpp_constr_nf(y, Y, NY), NY \== none, cpp_constr_nf(h, H, NH), cpp_constr_subsumes(NY, NH), \+ cpp_constr_subsumes(NH, NY).
cpp_constr_nf(Side, c(TPs, Qs), N) :- findall(R, ( member(requires(R), TPs) ; is_list(Qs), member(requires(R), Qs) ), Rs), ( Rs == [] -> N = none ; findall(T, ( member(T, TPs), T = tparam(_, _, _) ), Ts), cpp_constr_names(Ts, 1, B), cpp_constr_all(Rs, 1, B, Side, N) ).
cpp_constr_names([], _, []).
cpp_constr_names([tparam(K, P, _)|Ts], I, [P-A|B]) :- atomic_list_concat(['$cp', I], N), I1 is I + 1,
    ( K == type -> A = base([], [typedef(N)]) ; K == template -> A = tname(N) ; cpp_pack_kind(K) -> A = pack([base([], [typedef(N)])]) ; A = id(N) ), cpp_constr_names(Ts, I1, B).
cpp_constr_all([R], I, B, Side, N) :- !, cpp_subst(R, B, R1), cpp_constr_norm(R1, own(Side, I), 0, N).
cpp_constr_all([R|Rs], I, B, Side, and(N1, N2)) :- cpp_constr_all([R], I, B, Side, N1), I1 is I + 1, cpp_constr_all(Rs, I1, B, Side, N2).
cpp_constr_norm(bin('&&', A, B), K, D, and(N1, N2)) :- !, cpp_constr_norm(A, l(K), D, N1), cpp_constr_norm(B, r(K), D, N2).
cpp_constr_norm(bin('||', A, B), K, D, or(N1, N2)) :- !, cpp_constr_norm(A, l(K), D, N1), cpp_constr_norm(B, r(K), D, N2).
cpp_constr_norm(paren(E), K, D, N) :- !, cpp_constr_norm(E, K, D, N).
cpp_constr_norm(E, _, D, N) :- ( E = tmpl(C, As) ; E = scoped(_, tmpl(C, As)) ; E = id(C), As = [] ), atom(C), D < 64, catch(cpp_concept_known(C), _, fail), !, once('$cpp_concept'(C, concept(TPs, X))),
    ( catch(cpp_bind_targs(TPs, As, B), _, fail) -> true ; cpp_constr_bind(TPs, As, B) ), cpp_subst(X, B, X1), D1 is D + 1, cpp_constr_norm(X1, c(C), D1, N).
cpp_constr_norm(E, K, _, atom(K, E)).
cpp_constr_bind([tparam(_, P, _)|TPs], [A|As], [P-A|B]) :- !, cpp_constr_bind(TPs, As, B).
cpp_constr_bind(_, _, []).
cpp_constr_subsumes(_, none) :- !.
cpp_constr_subsumes(none, _) :- !, fail.
cpp_constr_subsumes(P, Q) :- cpp_constr_form(dnf, P, Ds), cpp_constr_form(cnf, Q, Cs), \+ ( member(X, Ds), member(Y, Cs), \+ ( member(A, X), member(A1, Y), A == A1 ) ).
cpp_constr_form(_, atom(K, E), [[K-E]]) :- !.
cpp_constr_form(F, N, Cs) :- ( N = and(A, B), F == cnf ; N = or(A, B), F == dnf ), !, cpp_constr_form(F, A, C1), cpp_constr_form(F, B, C2), append(C1, C2, Cs).
cpp_constr_form(F, N, Cs) :- ( N = and(A, B) ; N = or(A, B) ), !, cpp_constr_form(F, A, C1), cpp_constr_form(F, B, C2), length(C1, L1), length(C2, L2), L1 * L2 =< 4096, findall(C, ( member(X, C1), member(Y, C2), append(X, Y, C) ), Cs).
%% ... the weight of a member function's own clause among its overloads (cpp_best_q/5): one that subsumes another has more atoms, a disjunction fewer than each of its sides
cpp_constr_weight(Qs, W) :- ( nb_getval('$cpp_in_lib', no), is_list(Qs), memberchk(requires(_), Qs), catch(cpp_constr_nf(y, c([], Qs), N), _, fail), N \== none -> cpp_constr_atoms(N, W0), W is max(1, min(63, W0 + 1)) ; cpp_constraint_count(Qs, W) ).
cpp_constr_atoms(atom(_, _), 1).
cpp_constr_atoms(and(A, B), W) :- cpp_constr_atoms(A, WA), cpp_constr_atoms(B, WB), W is WA + WB.
cpp_constr_atoms(or(A, B), W) :- cpp_constr_atoms(A, WA), cpp_constr_atoms(B, WB), W is min(WA, WB) - 1.
%% THE CONTEXT a requirement is walked in: none for a template's head, the CLASS for a member's trailing requires-clause
%% ([temp.inst]/11: a member function whose constraints are not satisfied is no candidate and is not instantiated) --
%% `bool empty() const requires requires { ranges::empty(*__range_); }' names a data member, `this->__range_'
cpp_req_ctx(X) :- ( nb_current('$cpp_req_ctx', X0) -> X = X0 ; X = none ).
%% ... and a MEMBER template's or constructor template's own constraints are in its class too ([temp.constr]; 0.110):
%% ref_view's `template <__different_from<ref_view> _Tp> requires ... && requires { __fun(declval<_Tp>()); }' names the
%% class's static `__fun', and walked with no class a free `__fun' of another header was found
cpp_with_req_ctx(C, Goal) :- cpp_req_ctx(X0), nb_setval('$cpp_req_ctx', C),
    ( catch(Goal, E, ( nb_setval('$cpp_req_ctx', X0), throw(E) )) -> nb_setval('$cpp_req_ctx', X0) ; nb_setval('$cpp_req_ctx', X0), fail ).
cpp_lazy_pick(C, Ms, Name, M) :- findall(M0, ( member(M0, Ms), cpp_member_mangled(C, M0, Name) ), Cs), Cs = [M1|_],
    ( Cs = [M] -> true ; member(M, Cs), catch(cpp_lazy_viable(C, M), _, true) -> true ; M = M1 ).
cpp_lazy_viable(C, ctor(_, Qs, Ps, _, _)) :- !, cpp_method_viable(C, Qs, Ps).
cpp_lazy_viable(C, method(_, Qs, _, _, Ps, _, _)) :- !, cpp_method_viable(C, Qs, Ps).
cpp_lazy_viable(_, _).
cpp_method_viable(C, Qs, Ps) :- ( memberchk(requires(R), Qs) -> cpp_member_req_holds(C, Qs, Ps, R) ; true ).
cpp_member_req_holds(C, Qs, Ps, R) :- cpp_this_type(C, Qs, ThisT), cpp_in_class(C, cpp_plain_params(Ps, Ps1)), cpp_req_ctx(X0),   % (its parameters' types are its class's, 1.6.296: `S(S<!C> s) requires C' of a member template)
    nb_setval('$cpp_req_ctx', C),
    ( catch(cpp_isolated(cpp_in_class(C, ( ccl_scope_push, ccl_declare_params([param(ThisT, this)|Ps1]), cpp_satisfied(R), ccl_scope_pop ))), E, ( nb_setval('$cpp_req_ctx', X0), cpp_trace(member_req_error(C, E)), fail ))
    ->  nb_setval('$cpp_req_ctx', X0)
    ;   nb_setval('$cpp_req_ctx', X0), cpp_trace(member_req_unmet(C, R)), fail ).
cpp_requirements_hold([]).
cpp_requirements_hold([R|Rs]) :- ( cpp_requirement_holds(R) -> true ; cpp_trace(requirement_unmet(R)), fail ), cpp_requirements_hold(Rs).
cpp_requirement_holds(at(_, R)) :- !, cpp_requirement_holds(R).
cpp_requirement_holds(compound(E, nothrow(C))) :- !, cpp_requirement_holds(compound(E, none)), cpp_satisfied(noexcept_expr(E)), cpp_requirement_holds(compound(E, C)).   % (1.6.214; [expr.prim.req.compound]/1)
cpp_requirement_holds(expr(E)) :- cpp_req_ctx(X), cpp_quiet_walk(X, E, E1), \+ cpp_uneval_gone(E1), ccl_type_of(E1, T), T \== unknown, \+ cpp_bare_template_type(T).
cpp_requirement_holds(type(T0)) :- cpp_type(T0, T), ccl_resolve_type(T, R), \+ R = base(_, [typedef(_)]).
cpp_requirement_holds(compound(E, C)) :- cpp_req_ctx(X), cpp_quiet_walk(X, E, E1), \+ cpp_uneval_gone(E1), ccl_type_of(E1, T0), T0 \== unknown, \+ cpp_bare_template_type(T0), ( C == none -> true ; cpp_decltype_paren_src(E, E1, T), cpp_concept_of(C, T) ).
cpp_requirement_holds(nested(E)) :- cpp_satisfied(E).
%% WHY A CONSTRAINT DOES NOT HOLD (1.6.214; clang's DiagnoseUnsatisfiedConstraint): a call of a constrained template, a class template's name, a constrained `auto' and a
%% static assertion of a concept were `not lowered yet: constraint_not_satisfied(f)', or the error alone. Of a conjunction the first part that fails is told, of a disjunction
%% each, `because' and then `and'; a concept-id with its own expression after it, `because 'S' does not satisfy 'Number'', of several arguments `because 'Same<char, int>'
%% evaluated to false'; a requires-expression's first requirement that fails; and an atom as it stands under the arguments, a comparison of integers with its two values.
%% Each note stands at its token: At is at(From, Keys), the head of the template or the concept that holds the clause, and the first word of each of its atoms in order
cpp_unsat_notes(TPs, B, From, Ns) :- findall(R, member(requires(R), TPs), Rs), findall(K, ( member(R, Rs), cpp_unsat_keys(R, Ks0), member(K, Ks0) ), Ks), cpp_with_req_ctx(none, cpp_isolated(cpp_unsat_clauses(Rs, B, at(From, Ks), 0, Ns))).
cpp_unsat_clauses([R|Rs], B, At, I, Ns) :- cpp_subst(R, B, R1), ( cpp_unsat_holds(R1) -> cpp_unsat_keys(R, Ks), length(Ks, K), I1 is I + K, cpp_unsat_clauses(Rs, B, At, I1, Ns) ; cpp_unsat(R, R1, At, I, because, Ns) ).
cpp_unsat_holds(E) :- catch(cpp_satisfied(E), error(not_lowered(_), _), fail), !.
cpp_unsat_keys(paren(E), Ks) :- !, cpp_unsat_keys(E, Ks).
cpp_unsat_keys(bin(Op, A, B), Ks) :- memberchk(Op, ['&&', '||']), !, cpp_unsat_keys(A, K1), cpp_unsat_keys(B, K2), append(K1, K2, Ks).
cpp_unsat_keys(E, [K]) :- ( cpp_unsat_key(E, K) -> true ; K = none ).
cpp_unsat_key(E, K) :- ( E = tmpl(K, _) ; E = id(K) ), !, atom(K).
cpp_unsat_key(scoped(_, X), K) :- !, ( atom(X) -> K = X ; cpp_unsat_key(X, K) ).
cpp_unsat_key(E, K) :- functor(E, F, _), member(F-K, [requires_expr-requires, sizeof_type-sizeof, sizeof-sizeof, noexcept_expr-noexcept, alignof_type-alignof]), !.
cpp_unsat_key(fold(_, X, _), K) :- !, cpp_unsat_key(X, K).
cpp_unsat_key(bin(_, X, _), K) :- !, cpp_unsat_key(X, K).
cpp_unsat_key(E, K) :- compound(E), arg(1, E, X), cpp_unsat_key(X, K).
cpp_unsat_place(at(line(L), _), _, line(L)) :- !.
cpp_unsat_place(at(From, Ks), I, ctok(From, K, N)) :- length(Pre, I), append(Pre, [K|_], Ks), !, findall(x, ( member(K1, Pre), K1 == K ), Xs), length(Xs, N).
cpp_unsat_place(at(From, _), _, ctok(From, none, 0)).
cpp_unsat(E0, paren(E), At, I, F, Ns) :- !, ( E0 = paren(E1) -> true ; E1 = E0 ), cpp_unsat(E1, E, At, I, F, Ns).
cpp_unsat(E0, bin('&&', A, B), At, I, F, Ns) :- compound(E0), functor(E0, fold, _), !, ( cpp_unsat_holds(A) -> N1 = [] ; cpp_unsat(E0, A, At, I, F, N1) ), ( cpp_unsat_holds(B) -> N2 = [] ; ( N1 == [] -> F2 = F ; F2 = and ), cpp_unsat(E0, B, At, I, F2, N2) ), append(N1, N2, Ns).   % a pack's, each element that fails
cpp_unsat(E0, bin(Op, A, B), At, I, F, Ns) :- memberchk(Op, ['&&', '||']), !, ( E0 = bin(Op, A0, B0) -> cpp_unsat_keys(A0, Ks), length(Ks, K), I1 is I + K ; A0 = E0, B0 = E0, I1 = I ),
    ( Op == '||' -> cpp_unsat(A0, A, At, I, F, N1), cpp_unsat(B0, B, At, I1, and, N2), append(N1, N2, Ns) ; cpp_unsat_holds(A) -> cpp_unsat(B0, B, At, I1, F, Ns) ; cpp_unsat(A0, A, At, I, F, Ns) ).
cpp_unsat(_, E, At, I, F, Ns) :- cpp_unsat_id(E, C, As), !, cpp_unsat_place(At, I, P), cpp_types(As, As1), Ns = [n(P, [F|Ps])|Ns1],
    findall(S, ( member(A, As1), dr_ci_arg(A, S) ), Ss), ( Ss = [S1] -> Ps = [' ''', S1, ''' does not satisfy ''', C, ''''] ; atomic_list_concat(Ss, ', ', S2), cpp_unsat_scope(E, C, CS), Ps = [' ''', CS, '<', S2, '>'' evaluated to false'] ),
    once('$cpp_concept'(C, concept(TPs, X))), cpp_bind_targs(TPs, As1, B), cpp_subst(X, B, X1), cpp_unsat_keys(X, Ks), cpp_with_req_ctx(none, cpp_isolated(cpp_unsat(X, X1, at(concept(C), Ks), 0, because, Ns1))).
cpp_unsat(E0, requires_expr(Ps0, Rs), At, I, F, Ns) :- !, ( E0 = requires_expr(_, Rs0) -> true ; Rs0 = Rs ), cpp_unsat_place(At, I, P), cpp_plain_params(Ps0, Ps), cpp_in_frame(( ccl_declare_params(Ps), cpp_unsat_reqs(Rs0, Rs, P, F, Ns) )).
cpp_unsat(_, E, At, I, F, [n(P, [F|Ps])]) :- cpp_unsat_place(At, I, P),
    (   cpp_req_fault(expr(E), M) -> Ps = [' substituted constraint expression is ill-formed: ', M]
    ;   dr_as_text(E, 0, T), ( E = bin(Op, A, B), memberchk(Op, ['==', '!=', '<', '>', '<=', '>=']), cpp_unsat_int(A, X), cpp_unsat_int(B, Y) -> Ps = [' ''', T, ''' (', X, ' ', Op, ' ', Y, ') evaluated to false'] ; Ps = [' ''', T, ''' evaluated to false'] ) ).
cpp_unsat_id(scoped(_, X), C, As) :- !, cpp_unsat_id(X, C, As).
cpp_unsat_id(tmpl(C, As), C, As) :- cpp_concept_known(C).
%% ... the concept of several arguments by the name that is written, `std::same_as<int, long>' (1.6.285)
cpp_unsat_scope(scoped(P, _), C, S) :- is_list(P), \+ ( member(X, P), \+ atom(X) ), !, ( P = [global|P1] -> append(P1, [C], Q), atomic_list_concat(Q, '::', S0), atom_concat('::', S0, S) ; append(P, [C], Q), atomic_list_concat(Q, '::', S) ).
cpp_unsat_scope(_, C, C).
cpp_unsat_int(E, X) :- ( once(ccl_const_eval(E, X)) -> true ; catch(( cpp_expr(none, E, E1), cpp_with_ce(cpp_const_value(E1, X)) ), _, fail) ), integer(X).
cpp_unsat_reqs([R0|Rs0], [R|Rs], P, F, Ns) :- ( catch(cpp_requirement_holds(R), error(not_lowered(_), _), fail) -> cpp_unsat_reqs(Rs0, Rs, P, F, Ns) ; ( R = at(L, R1) -> R0 = at(_, R2), P1 = line(L) ; R1 = R, R2 = R0, P1 = P ), cpp_unsat_req(R2, R1, P1, F, Ns) ).
cpp_unsat_req(type(T0), type(T), P, F, [n(P, [F, ' ''typename ', S, ''' would be invalid: ', M])]) :- cpp_unsat_type_text(T0, S), cpp_unsat_type_msg(T, M).
cpp_unsat_req(expr(E0), expr(E), P, F, [n(P, [F, ' ''', S, ''' would be invalid: ', M])]) :- dr_as_text(E0, 0, S), cpp_unsat_msg(E, M).
cpp_unsat_req(nested(E0), nested(E), P, F, Ns) :- cpp_unsat(E0, E, at(P, []), 0, F, Ns).
cpp_unsat_req(compound(E0, C0), compound(E, C), P, F, Ns) :-
    (   \+ catch(cpp_requirement_holds(compound(E, none)), error(not_lowered(_), _), fail) -> cpp_unsat_req(expr(E0), expr(E), P, F, Ns)
    ;   C = nothrow(C1) -> ( cpp_unsat_holds(noexcept_expr(E)) -> C0 = nothrow(C2), cpp_unsat_req(compound(E0, C2), compound(E, C1), P, F, Ns) ; dr_as_text(E, 0, S), Ns = [n(P, [F, ' ''', S, ''' may throw an exception'])] )
    ;   cpp_req_ctx(X), cpp_unevaluated(cpp_expr(X, E, E1)), cpp_decltype_paren_src(E, E1, T), cpp_unsat_with(C, T, C3), cpp_unsat(C3, C3, at(P, []), 0, F, Ns) ).
cpp_unsat_with(scoped(_, X), T, E) :- !, cpp_unsat_with(X, T, E).
cpp_unsat_with(C, T, tmpl(C, [T])) :- atom(C), !.   % `-> std::integral' (1.6.285)
cpp_unsat_with(id(C), T, tmpl(C, [T])).
cpp_unsat_with(tmpl(C, As), T, tmpl(C, [T|As])).
cpp_unsat_type_text(base(_, [typedef(X)]), S) :- cpp_unsat_path(X, S), !.
cpp_unsat_type_text(T, S) :- ir_type_aka(T, S).
cpp_unsat_path(N, N) :- atom(N), !.
cpp_unsat_path(scoped(P, N), S) :- !, findall(Q, ( member(Y, P), cpp_unsat_path(Y, Q) ), Qs), length(P, K), length(Qs, K), cpp_unsat_path(N, S2), ( N = tmpl(_, _), last(P, PL), atom(PL), \+ ccl_known_template(PL), \+ catch(cpp_class_l(PL, _), _, fail) -> atom_concat('template ', S2, S1) ; S1 = S2 ), append(Qs, [S1], Xs), atomic_list_concat(Xs, '::', S).
cpp_unsat_path(tmpl(N, As), S) :- findall(Q, ( member(A, As), ( \+ cpp_is_type(A), catch(dr_as_text(A, 0, Q), _, fail) -> true ; catch(cpp_unsat_type_text(A, Q), _, fail) -> true ; dr_as_text(A, 0, Q) ) ), Qs), length(As, K), length(Qs, K), atomic_list_concat(Qs, ', ', S1), cpp_unsat_path(N, S0), atomic_list_concat([S0, '<', S1, '>'], S).
cpp_unsat_type_msg(base(_, [typedef(scoped(P, tmpl(N, _)))]), M) :- is_list(P), last(P, X), atom(N), ( X = nonclass(T1) -> ir_type_aka(T1, S), atomic_list_concat(['type \'', S, '\' cannot be used prior to \'::\' because it has no members'], M) ; atom(X), ( catch(cpp_class_l(X, _), _, fail) -> true ; catch(ccl_tag(X, _), _, fail) ), \+ catch('$cpp_nested_tmpl'(X, N, _), _, fail),
    ( ( catch(cpp_class_typedef(X, N, _), _, fail) -> true ; catch(cpp_has_member(X, N), _, fail) ) -> atomic_list_concat(['\'', N, '\' following the \'template\' keyword does not refer to a template'], M) ; dr_class_spelled(X, S), atomic_list_concat(['no member named \'', N, '\' in \'', S, '\''], M) ) ), !.   % `typename T::template X<1>' (1.6.285)
cpp_unsat_type_msg(base(Q, [typedef(scoped(P, _))]), M) :- is_list(P), P = [S1, S2|_], S2 \= nonclass(_), ( S1 = nonclass(_) -> cpp_unsat_type_msg(base(Q, [typedef(scoped([S1], S2))]), M) ; atom(S1), atom(S2), \+ catch(cpp_type(base([], [typedef(scoped([S1], S2))]), _), error(not_lowered(_), _), fail),   % a path's own part that is none (1.6.300)
    ( ( catch(cpp_has_member(S1, S2), _, fail) ; catch(ccl_tag(S1, Ms), _, fail), is_list(Ms), memberchk(member(_, S2, _), Ms) ) -> atomic_list_concat(['\'', S2, '\' is not a class, namespace, or enumeration'], M) ; cpp_unsat_type_msg(base(Q, [typedef(scoped([S1], S2))]), M) ) ), !.
cpp_unsat_type_msg(base(_, [typedef(scoped(P, N))]), M) :- is_list(P), last(P, X), atom(N), ( X = nonclass(T1) -> ir_type_aka(T1, S), atomic_list_concat(['type \'', S, '\' cannot be used prior to \'::\' because it has no members'], M) ; atom(X), dr_class_spelled(X, S), ( catch(cpp_type(base([], [typedef(scoped(P, N))]), _), error(not_lowered(Wp), _), true), nonvar(Wp), Wp = access(_, _, _), cpp_unsat_words(Wp, M0) -> M = M0 ; ( catch(cpp_has_member(X, N), _, fail) ; catch(ccl_tag(X, Ms), _, fail), is_list(Ms), memberchk(member(_, N, _), Ms) ), \+ catch(cpp_class_typedef(X, N, _), _, fail) -> atomic_list_concat(['typename specifier refers to non-type member \'', N, '\' in \'', S, '\''], M) ; atomic_list_concat(['no type named \'', N, '\' in \'', S, '\''], M) ) ), !.
cpp_unsat_type_msg(T, M) :- catch(( cpp_type(T, _), fail ), error(not_lowered(W), _), true), cpp_unsat_words(W, M).
%% A REQUIREMENT OUTSIDE A TEMPLATE IS THE PROGRAM'S OWN CODE ([expr.prim.req.general]/5; 1.6.219): `bool b = requires(S s) { s.foo(); };' of no template is ill-formed, clang++'s
%% `no member named 'foo' in 'S'', and was false with no word; one that names no concept that its type satisfies, and a nested one that does not hold, are false
cpp_req_hard(Ctx, Ps0, Rs) :- nb_getval('$cpp_in_lib', no), nb_getval('$cpp_making', []), \+ nb_current('$cpp_vt_now', yes), \+ ( atom(Ctx), Ctx \== none, catch('$cpp_inst'(Ctx, _), _, fail) ), cpp_plain_params(Ps0, Ps), cpp_in_frame(( ccl_declare_params(Ps), cpp_req_hard_(Rs, L, M) )), !, cpp_refuse(L, fault([M])).
cpp_req_hard(_, _, _).
cpp_req_hard_([at(L0, R)|Rs], L, M) :- ( cpp_req_fault(R, M0) -> L = L0, M = M0 ; cpp_req_hard_(Rs, L, M) ).
cpp_req_fault(type(T), M) :- \+ catch(cpp_requirement_holds(type(T)), error(not_lowered(_), _), fail), cpp_unsat_type_msg(T, M).
cpp_req_fault(R, M) :- ( R = expr(E) ; R = compound(E, _) ), \+ ( \+ cpp_void_sized(E, _), catch(cpp_requirement_holds(expr(E)), error(not_lowered(_), _), fail) ), cpp_unsat_msg(E, M).
cpp_void_sized(E, W-R) :- ck_sub_term(Y, E), nonvar(Y), ( Y = sizeof_type(T), W = sizeof ; Y = alignof_type(T), W = alignof ), catch(ccl_resolve_type(T, R), _, fail), ( R = base(_, [void]) ; R = fn(_, _, _) ), !.
%% ... an expression's error, by the words that the refusal has, else by its operands' types
cpp_unsat_msg(call(id(N), _), M) :- atom(N), \+ catch(ccl_declared(N, _), _, fail), \+ ccl_use_known(N), !, atomic_list_concat(['use of undeclared identifier ''', N, ''''], M).
cpp_unsat_msg(E, M) :- cpp_void_sized(E, W-T), !, ir_type_aka(T, S), ( T = fn(_, _, _) -> K = 'a function type' ; K = 'an incomplete type' ), atomic_list_concat(['invalid application of ''', W, ''' to ', K, ' ''', S, ''''], M).
cpp_unsat_msg(scoped(P, N), M) :- atom(N), is_list(P), last(P, nonclass(_)), !, cpp_unsat_type_msg(base([], [typedef(scoped(P, N))]), M).
cpp_unsat_msg(scoped(P, N), M) :- atom(N), is_list(P), last(P, X), atom(X), ( catch(cpp_class_l(X, _), _, fail) ; catch(ccl_tag(X, _), _, fail) ), \+ catch(cpp_has_member(X, N), _, fail), \+ catch(cpp_class_typedef(X, N, _), _, fail), !, dr_class_spelled(X, S), atomic_list_concat(['no member named \'', N, '\' in \'', S, '\''], M).   % (1.6.300)
cpp_unsat_msg(E, M) :- cpp_req_ctx(X), catch(( cpp_unevaluated(cpp_expr(X, E, _)), fail ), error(not_lowered(W), _), true), !, cpp_unsat_words(W, M).
cpp_unsat_msg(E, M) :- cpp_unsat_member(E, X, N), ccl_type_of(X, T0), T0 \== unknown, !, ccl_unref(T0, T), ir_member_words(N, T, W), cpp_unsat_words(W, M).   % `a.x.y' over an a with no x
cpp_unsat_msg(bin(Op, A, B), M) :- ccl_type_of(A, TA), ccl_type_of(B, TB), TA \== unknown, TB \== unknown, Op \== ',', !, ir_type_aka(TA, SA), ir_type_aka(TB, SB), atomic_list_concat(['invalid operands to binary expression (\'', SA, '\' and \'', SB, '\')'], M).
cpp_unsat_member(member(X, N), X1, N1) :- atom(N), ( ccl_type_of(X, T), T \== unknown -> X1 = X, N1 = N ; cpp_unsat_member(X, X1, N1) ).
cpp_unsat_words(W, M) :- dr_dry(error(not_lowered(W), where(file, line(1))), Ps), dr_parts_text(Ps, M), \+ sub_atom(M, 0, _, _, 'not lowered yet').
%% A DEDUCED RESULT IS HELD TO ITS CONCEPT ([dcl.spec.auto.general]/2, [dcl.type.auto.deduct]/4; 1.6.219): `Small auto k() { return 1.5; }', a member function's, an instance's
%% and a lambda's `-> Small auto' were taken with no word, a declaration's `Small auto x = 2.5;' alone was asked
cpp_ret_constrained(L, base(Q, [auto]), Ret) :- memberchk(constrained(C, As), Q), nb_getval('$cpp_in_lib', no), Ret \== none, cpp_concept_known(C), !, ( integer(L), L > 0 -> cpp_at_line(L, cpp_constrained_ok(C, As, Ret)) ; cpp_constrained_ok(C, As, Ret) ).
cpp_ret_constrained(_, _, _).
%% ... an unevaluated operand's walk, whose warnings clang says none of (1.6.214): `requires { t == t; }' was `self-comparison always evaluates to true', `decltype(delete p)' the delete's word
cpp_quiet_walk(X, E, E1) :- cpp_rc_warns(Ws), ( catch(cpp_unevaluated(cpp_expr(X, E, E1)), Er, ( nb_setval('$cpp_warns', Ws), throw(Er) )) -> nb_setval('$cpp_warns', Ws) ; nb_setval('$cpp_warns', Ws), fail ).
%% A COMPOUND REQUIREMENT'S TYPE IS decltype((e)) ([expr.prim.req.compound]; 0.109): an lvalue is `T &', a call its
%% declared reference -- `{ __lhs = std::forward<_Rhs>(__rhs) } -> same_as<_Lhs>' is assignable_from's, with _Lhs a
%% reference, and read as the plain type no iterator was weakly_incrementable, no vector a range
cpp_cond_glvalue(ref(_, X), ref(_, Y), ref([], Z)) :- cpp_cv_union(X, Y, Z).
cpp_cond_glvalue(rref(_, X), rref(_, Y), rref([], Z)) :- cpp_cv_union(X, Y, Z).
cpp_cv_union(base(QX, S), base(QY, S1), base(Q, S)) :- ( cpp_canon_specs(S, C), cpp_canon_specs(S1, C) -> true ; catch(cpp_same_type(base([], S), base([], S1)), _, fail) ), !,   % ONE TYPE UNDER TWO SPELLINGS is one type (0.112): libc++'s common_reference of `const unsigned &' and `uint32_t &' is __cond_res over the two, and compared by spelling it was a prvalue -- no reference, `__common_ref' unmet, no `const uint32_t *' indirectly_readable, and ranges::upper_bound over libc++'s grapheme table had no candidate
    findall(X, ( member(X, [const, volatile]), ( memberchk(X, QX) -> true ; memberchk(X, QY) ) ), Q).   % each qualifier ONCE: both arms const gave `const const'
cpp_cv_union(X, Y, X) :- X == Y.
cpp_fn_result(fn(R, _, _), R) :- !.
cpp_fn_result(ref(_, T), R) :- !, cpp_fn_result(T, R).
cpp_fn_result(rref(_, T), R) :- !, cpp_fn_result(T, R).
cpp_fn_result(ptr(_, T), R) :- cpp_fn_result(T, R).
cpp_decltype_paren(E, T) :- cpp_decltype_of(E, T0), ( T0 = ref(_, _) ; T0 = rref(_, X) ), !, ( T0 = rref(_, _), ( E = id(_) ; E = scoped(_, _) ; E = member(_, _) ; E = arrow(_, _) ) -> T = ref([], X) ; T = T0 ).   % a name of an rvalue reference is an lvalue (1.6.214): `decltype((o)) d = o;' over `int && o'
%% A MEMBER OF AN RVALUE IS AN XVALUE ([expr.ref]/6.2, [basic.lval]/4; 1.6.21): `decltype((std::move(a).val))' is `double &&', and
%% so is a member of a class prvalue, `decltype((f().val))'; an rvalue's const is the member's as an lvalue's is
cpp_decltype_paren(member(X, M), rref([], T)) :- cpp_rvalue_object(X), ccl_type_of(member(X, M), T0), T0 \== unknown, !,
    ( \+ cpp_type_const(T0), cpp_obj_const(member(X, M), const) -> ccl_add_quals([const], T0, T) ; T = T0 ).
cpp_decltype_paren(E, ref([], T)) :- ( E = id(N), atom(N), \+ ccl_enum_value(N, _) ; E = member(_, _) ; E = arrow(_, _) ; E = deref(_) ; E = index(_, _) ; E = assign(_, _, _) ; E = preinc(_) ; E = predec(_) ), ccl_type_of(E, T0), T0 \== unknown, !,
    ( ( E = member(_, _) ; E = arrow(_, _) ), \+ cpp_type_const(T0), cpp_obj_const(E, const) -> ccl_add_quals([const], T0, T) ; T = T0 ).   % A MEMBER OF A CONST OBJECT IS CONST ([expr.ref]/6.2; 0.206): `decltype((c.m))' was `int &'
cpp_decltype_paren(E, T) :- ccl_type_of(E, T0), cpp_prvalue_type(T0, T).
cpp_rvalue_object(X) :- cpp_xvalue_object(X), !.
cpp_rvalue_object(member(Y, _)) :- !, cpp_rvalue_object(Y).
cpp_rvalue_object(call(id(F), _)) :- atom(F), ccl_declared(F, fn(R, _, _)), \+ R = ref(_, _), \+ R = rref(_, _), \+ cpp_raw_type(R).   % a call whose declared result is no reference: a prvalue
cpp_rvalue_object(compound_lit(_, _)).                                       % `T{...}', a temporary: a prvalue, as clang++ takes a compound literal
cpp_rvalue_object(stmt_expr(B)) :- \+ cpp_lvalue(stmt_expr(B)).                % `T(...)' of a class, the temporary that the block builds
%% ... AND A MEMBER OF `std::move(x)' IS ONE WHERE THE DESUGARING DROPPED THE MOVE (1.6.21): the move of a const object is
%% the object itself by then, and `decltype((std::move(c).val))' was `const double &' where it is `const double &&'; the
%% operand as written says it (E), unless the member is itself a reference, whose access is an lvalue
cpp_decltype_paren_src(E, E1, T) :- cpp_decltype_paren(E1, T00), cpp_decltype_off(T00, T0),   % (a compound requirement's `{ i++ } -> same_as<I>' too, 1.6.218)
    ( T0 = ref(Q, TT), cpp_moved_member(E), \+ ( cpp_decltype_of(E1, DT), ( DT = ref(_, _) ; DT = rref(_, _) ) ) -> T = rref(Q, TT) ; T = T0 ).
cpp_moved_member(member(X, _)) :- ( cpp_std_move_call(X, _) -> true ; cpp_moved_member(X) ).
%% A PRVALUE OF NON-CLASS TYPE HAS NO TOP-LEVEL CV-QUALIFIER ([expr.type]/2): `__j + __n' over a `const char *const' is a
%% `const char *', which random_access_iterator's `{ __j + __n } -> same_as<_Ip>' asks -- typed with the operand's own
%% const it was unmet, no `const char *' was a contiguous iterator, and std::format's replacement-field parser had no
%% candidate (0.112; test/cpp/run/prvaluecv.cpp)
cpp_prvalue_type(ptr(_, T), ptr([], T)) :- !.
cpp_prvalue_type(base(Q, S), base(Q1, S)) :- \+ cpp_class_of_type(base(Q, S), _), !, findall(X, ( member(X, Q), X \== const, X \== volatile ), Q1).
cpp_prvalue_type(T, T).
%% AN UNEVALUATED OPERAND ([expr.context]/1: decltype's, a requirement's) MAKES NO TEMPORARY (0.132): walked with the
%% statement's register of temporaries set aside, a class temporary is declared where it stands, as outside a statement
%% walk, and no destructor is scheduled -- `decltype(_Container(std::declval<_Range>()))' of libc++'s ranges::to left
%% four `vector' temporaries in the statement that called it, never built and destroyed at its end (a loop through
%% garbage)
%% A TEMPLATE'S BARE NAME AS AN EXPRESSION'S TYPE is a deduction that failed (0.132): `ranges::ref_view{std::forward<_Tp>(__t)}'
%% of a char deduces nothing (the guide takes an lvalue), and typed as the bare `ref_view' the requirement of libc++'s
%% `views::all' held for a char
cpp_bare_template_type(T) :- ccl_unref(T, base(_, [typedef(N)])), atom(N), cpp_bare_template_name(N).
cpp_uneval_now :- nb_current('$cpp_uneval', yes), ccl_global('$cpp_temps', none, none).   % the walk stands in an unevaluated operand (1.6.214)
cpp_unevaluated(G) :- ccl_global('$cpp_temps', Ts, none), nb_setval('$cpp_temps', none),
    ( nb_current('$cpp_uneval', U0) -> true ; U0 = no ), ( nb_current('$cpp_uneval_mk', K0) -> true ; K0 = none ), nb_getval('$cpp_making', K), nb_setval('$cpp_uneval', yes), nb_setval('$cpp_uneval_mk', K),   % ... and the walk marked unevaluated (0.221, cpp_static_assert/4), with the instances in progress around it (1.6.214, cpp_only_typed/1)
    ( catch(G, Err, ( nb_setval('$cpp_temps', Ts), nb_setval('$cpp_uneval', U0), nb_setval('$cpp_uneval_mk', K0), throw(Err) )) -> nb_setval('$cpp_temps', Ts), nb_setval('$cpp_uneval', U0), nb_setval('$cpp_uneval_mk', K0)
    ; nb_setval('$cpp_temps', Ts), nb_setval('$cpp_uneval', U0), nb_setval('$cpp_uneval_mk', K0), fail ).
%% ... AND A FUNCTION'S BODY IS EVALUATED, WHEREVER ITS INSTANCE IS ASKED (1.6.71; [temp.inst]/5, [expr.context]/1): an operand
%% that is unevaluated asks its callee's instance, whose body is a definition, never an operand -- a generic lambda's
%% instance that an outer lambda's result deduction made was walked unevaluated and kept, so its member of the class was read
%% through a null object (cpp_make_member/9)
cpp_evaluated(G) :- ( nb_current('$cpp_uneval', U0) -> true ; U0 = no ), nb_setval('$cpp_uneval', no),
    ( catch(G, Err, ( nb_setval('$cpp_uneval', U0), throw(Err) )) -> nb_setval('$cpp_uneval', U0) ; nb_setval('$cpp_uneval', U0), fail ).
cpp_concept_of(id(C), T) :- cpp_concept_holds(C, [T]).
cpp_concept_of(tmpl(C, Args), T) :- cpp_concept_holds(C, [T|Args]).
cpp_concept_of(scoped(_, C), T) :- atom(C), !, cpp_concept_holds(C, [T]).   % `-> std::integral' (1.6.285): it was false for each type, with no word
cpp_concept_of(scoped(_, X), T) :- cpp_concept_of(X, T).   % a QUALIFIED type-constraint, `-> std::same_as<I>': the namespaces flatten (0.112)

%% a constant condition: a constant expression, or a constraint
cpp_const_bool(E, V) :- ccl_const_eval(E, N), !, ( N =\= 0 -> V = true ; V = false ).
cpp_const_bool(bool(B), B) :- !.
cpp_const_bool(E, V) :- E \= addr(_), cpp_const_ptr_typed(E), catch(( cpp_eval_reduce(E, [], R), cpp_eval_value(R, X) ), _, fail), ( X = ptr(_, _) -> V = true ; X == 0 -> V = false ), !.   % a constexpr pointer as a truth value (1.6.196)
cpp_const_bool(tmpl(C, Args), V) :- atom(C), '$cpp_concept'(C, _), !, ( cpp_concept_holds(C, Args) -> V = true ; V = false ).
cpp_const_bool(E, V) :- compound(E), ( cpp_has_call(E) -> true ; cpp_reads_member(E) -> true ; cpp_reads_place(E) -> true ; cpp_has_float_cmp(E) -> true ; cpp_has_float_truth(E) ), catch(cpp_const_value(E, K), _, fail), !, ( K = bool(V0) -> V = V0 ; integer(K), K =\= 0 -> V = true ; K = big(_) -> V = true ; V = false ).   % A CONSTEXPR CALL decides it too, through the evaluator (0.112): libc++ 18's `if constexpr (__format::__use_packed_format_arg_store(sizeof...(_Args)))' kept both branches, and the other one named a member the store does not have
%% ... AND ONE INSIDE THE CONDITION (0.197): cpp_const_value/2 folds each call where it sits; libc++ 21's pair writes `explicit(!_CheckArgs::template __is_implicit<_U1 const &, _U2 const &>())', and `!f()' was no constant, so the converting constructor was never explicit
%% ... AND A MEMBER OF A CONSTANT OBJECT, with no call (0.257): `static_assert(q.a + q.b == 7)' over `constexpr Q q{3, 4}' -- the evaluator
%% folds it (cpp_const_fold/2 of a member), but it was asked only where the condition held a call, so the assertion passed unasked,
%% and was refused once a condition that does not fold was (cpp_static_assert/4)
cpp_reads_member(member(_, F)) :- atom(F), !.
cpp_reads_member(T) :- compound(T), T =.. [_|As], member(A, As), cpp_reads_member(A), !.
%% ... AND A PLACE THAT AN INDEX, A `*' OR AN ARROW NAMES (1.6.196): `static_assert(arr[1] == 'b')' over `constexpr char arr[] = "abc";' was no constant
cpp_reads_place(E) :- compound(E), ( cpp_const_ptrs(E) ; E = index(_, _) ; E = deref(_) ; E = arrow(_, _) ; E =.. [_|As], member(A, As), cpp_reads_place(A) ), !.
%% a plain struct or union (no registered class) value that an lvalue names: the type of `std::move(x)'s cast, `S &&'
cpp_plain_xvalue(X, rref([], T)) :- cpp_lvalue(X), ccl_type_of(X, T0), T0 \== unknown, ccl_unref(T0, T1), cpp_pointee_unowned(T1, T), ccl_resolve_type(T, R), R = base(RQ, [Tag]), \+ memberchk(const, RQ), T = base(TQ, _), \+ memberchk(const, TQ), ( Tag = struct(_, _) ; Tag = union(_, _) ), \+ cpp_class_of_type(T, _), \+ cpp_holds_owners(T).
cpp_scalar_xvalue(X, rref([], T)) :- cpp_lvalue(X), ccl_type_of(X, T0), T0 \== unknown, ccl_unref(T0, T), catch(ccl_resolve_type(T, R), _, fail), ( R = ptr(_, _) ; ccl_is_arith(R) ; R = arr(_, _) ), !.   % an lvalue of arithmetic, enumeration or pointer type (0.201), and an array (1.6.218): `impl(std::move(a), ...)' over `T (&&a)[N]' handed the array as the lvalue that it is named by, which no `T (&&)[N]' takes -- libc++'s std::to_array of a braced list, `argument_mismatch' in <array>
%% ... and what an own pointer points to, whose type holds the pointer's own word (1.6.214): `d[i] = std::move(e[i]);' in a class template over `own T *d', T an int or a
%% plain struct, was `move of a non-owner'
cpp_pointee_unowned(base(Q, S), base(Q1, S)) :- memberchk(own, Q), catch(ccl_resolve_type(base(Q, S), R), _, fail), R \= ptr(_, _), !, delete(Q, own, Q1).
cpp_pointee_unowned(T, T).
%% -g'S NAMES AND SCOPES (0.130): what the lowering's debug information says of a C++ function, class or global, as the
%% source spells it; this compiler's own names (`Counter.bump.int') stay the symbols. A class is its namespaces and its chain
%% of classes (cpp_dbg_class_path/3: `ns::Outer::Inner', a template's instance `Buf<int, 4>'; the program's own namespaces from
%% '$cpp_dbg_ns', noted by cpp_ns_resolve under -g, a header's from cpp_hdr_ns/2). A method is `member(Class, Name)' -- a
%% constructor the class's own name, the destructor `~' and it, an operator `operator+' --, a free function or a function
%% template's instance `free(NsPath, Name)', a free operator `free([], operator<<)', a static data member `member(Class,
%% Name)' and a namespace-scope global `free(NsPath, Name)'. A name that no rule spells keeps its own (a thunk, an
%% invoker, `$cpp_ginit'), and so does a table or a type's information (`C.vtable'), which no rule answers.
cpp_dbg_fn(Name, Src) :- atom(Name), cpp_dbg_fn_(Name, Src), !.
cpp_dbg_fn_(Name, free([], Op)) :- atomic_list_concat([op, W|_], '.', Name), !, cpp_dbg_op_spell(W, Op).
cpp_dbg_fn_(Name, free(P, F2)) :- catch('$cpp_inst'(Name, F), _, fail), atom(F), \+ memberchk(F, [mangled, hdr, cdecl, thunk, inline_var]), \+ catch('$cpp_clsl'(F, _), _, fail), !,
    cpp_dbg_ns_of(F, P, F1),                                                                       % a function template's instance, with its arguments
    ( catch('$cpp_dbg_targs'(Name, As), _, fail), As \== [] -> cpp_dbg_args(As, AS), ( sub_atom(AS, _, 1, 0, '>') -> Sp = ' >' ; Sp = '>' ), atomic_list_concat([F1, '<', AS, Sp], F2) ; F2 = F1 ).
cpp_dbg_fn_(Name, member(C, M)) :- atomic_list_concat(Segs, '.', Name), cpp_dbg_class_prefix(Segs, C, Rest), !, cpp_dbg_member(C, Rest, M).
cpp_dbg_fn_(Name, free(P, F1)) :- sub_atom(Name, _, 1, _, '.'), cpp_dbg_keyed(Name, P, F1), !.
cpp_dbg_fn_(Name, free(P, F1)) :- atomic_list_concat([F|_], '.', Name), catch('$cpp_fn'(F, _, _, _, _), _, fail), !, cpp_dbg_ns_of(F, P, F1).   % a free function, an overload `F.<keys>'
cpp_dbg_global(N, member(C, M)) :- atom(N), atomic_list_concat(Segs, '.', N), Segs = [_, _|_], cpp_dbg_class_prefix(Segs, C, [M]),
    cpp_class_l(C, cls(_, _, Ss, _, _)), memberchk(M-_, Ss), !.                                 % a static data member: no table, no type's information
cpp_dbg_global(N, free(P, N1)) :- atom(N), \+ sub_atom(N, _, _, _, '.'), !, cpp_dbg_ns_of(N, P, N1).
cpp_dbg_global(N, free(P, N1)) :- atom(N), cpp_dbg_keyed(N, P, N1).
cpp_dbg_note_targs(Name, TPs, B) :-
    (   nb_current('$ccl_debug', file(_)), \+ catch('$cpp_dbg_targs'(Name, _), _, fail)
    ->  findall(A, ( member(TP, TPs), TP = tparam(_, P, _), memberchk(P-A, B) ), As), assertz('$cpp_dbg_targs'(Name, As)),
        findall(TP-A, ( member(TP, TPs), TP = tparam(_, P, _), memberchk(P-A, B) ), NAs), assertz('$cpp_dbg_tnamed'(Name, NAs))
    ;   true ).
%% ... a name that its namespace keys, `n.b' beside the file's own `b' and `n._GLOBAL__N_1.c' of an unnamed namespace, by its last segment (1.6.196)
cpp_dbg_keyed(N, P, N1) :- catch('$cpp_dbg_ns'(N, P), _, fail), !, atomic_list_concat(Segs, '.', N), ccl_last(Segs, N1).
%% a name's namespaces: the program's own, else a header's; a key of a deeper namespace's name (`inner.f') is that name
cpp_dbg_ns_of(F, P, F) :- catch('$cpp_dbg_ns'(F, P), _, fail), !.
cpp_dbg_ns_of(F, P, F) :- catch(cpp_hdr_ns(F, P0), _, fail), is_list(P0), !, findall(X, ( member(X, P0), atom(X) ), P).
cpp_dbg_ns_of(F, [], F).
%% the longest leading segments that name a registered class, and the rest
cpp_dbg_class_prefix(Segs, C, Rest) :- length(Segs, N), K is N - 1, K >= 1, cpp_dbg_split(Segs, K, C, Rest).
cpp_dbg_split(Segs, K, C, Rest) :- length(Pre, K), append(Pre, Rest, Segs), atomic_list_concat(Pre, '.', C), catch('$cpp_clsl'(C, _), _, fail), !.
cpp_dbg_split(Segs, K, C, Rest) :- K > 1, K1 is K - 1, cpp_dbg_split(Segs, K1, C, Rest).
cpp_dbg_member(C, [dtor|_], M) :- !, cpp_dbg_last(C, L), atom_concat('~', L, M).
cpp_dbg_member(_, [op, W|_], M) :- !, cpp_dbg_op_spell(W, M).
cpp_dbg_member(C, Rest, M) :- atomic_list_concat(CSegs, '.', C), append(CSegs, _, Rest), !, cpp_dbg_last(C, M).   % the constructor, `C.C.<keys>'
cpp_dbg_member(_, [M|_], M).
cpp_dbg_last(C, L) :- ( catch('$cpp_inst'(C, inst(N, _)), _, fail), atom(N) -> true ; N = C ), atomic_list_concat(Ss, '.', N), ccl_last(Ss, L).
%% a class's namespaces and its chain of classes, the outermost first: `Outer.Inner' is [Outer, Inner], an instance's own
%% name spelled with its arguments
cpp_dbg_class_path(C, P, Chain) :- atom(C), cpp_dbg_class_path_(C, P, Chain), !.
cpp_dbg_class_path_(C, P, Chain) :- catch('$cpp_inst'(C, inst(N, Args)), _, fail), atom(N), is_list(Args), !,
    cpp_dbg_args(Args, AS), ( sub_atom(AS, _, 1, 0, '>') -> Sp = ' >' ; Sp = '>' ),
    (   cpp_dbg_holder(N, E, Last) -> cpp_dbg_class_path(E, P, ChainE), atomic_list_concat([Last, '<', AS, Sp], Own), append(ChainE, [Own], Chain)
    ;   cpp_dbg_ns_of(N, P, N1), atomic_list_concat([N1, '<', AS, Sp], Own), Chain = [Own] ).
cpp_dbg_class_path_(C, P, Chain) :- cpp_dbg_holder(C, E, Last), !, cpp_dbg_class_path(E, P, ChainE), append(ChainE, [Last], Chain).
cpp_dbg_class_path_(C, P, [C1]) :- cpp_dbg_ns_of(C, P, C1).
cpp_dbg_holder(C, E, Last) :- atomic_list_concat(Segs, '.', C), Segs = [_, _|_], cpp_dbg_class_prefix(Segs, E, Rest), atomic_list_concat(Rest, '.', Last).
cpp_dbg_holder_tag(C, E) :- catch('$cpp_inst'(C, inst(N, _)), _, fail), atom(N), cpp_dbg_holder(N, E, _), !.
cpp_dbg_holder_tag(C, E) :- cpp_dbg_holder(C, E, _).
cpp_dbg_args(Args, AS) :- findall(S, ( member(A, Args), ( catch(cpp_dbg_spell(A, S0), _, fail) -> S = S0 ; S = '?' ) ), Ss), atomic_list_concat(Ss, ', ', AS).
cpp_dbg_spell(A, A) :- integer(A), !.
cpp_dbg_spell(cast(ET, X), S) :- cpp_enum_type(ET), cpp_pf_int_of(X, I), catch(ccl_resolve_type(ET, base(_, [E])), _, fail), compound(E), arg(1, E, Tag), atom(Tag), cpp_dbg_class_spelled(Tag, EN), !, atomic_list_concat(['(', EN, ')', I], S).   % an enumeration's value, `X<(Color)1>' as clang names a debug entry (0.203)
cpp_dbg_spell(V, S) :- cpp_pf_int_of(V, I), cpp_pf_lit_type(V, LT), !, cpp_pf_value(LT, I, yes, S).   % a value by its own type, shown, as clang names a debug entry (0.199: `g<4U>', `h<5LL>', `s<(short)9>', `k<'x'>')
cpp_dbg_spell(bool(B), B) :- !.
cpp_dbg_spell(pack(L), S) :- !, is_list(L), cpp_dbg_args(L, S).
cpp_dbg_spell(tname(X), S) :- !, atom(X), cpp_dbg_class_spelled(X, S).
cpp_dbg_spell(ptr(Q, E), S) :- !, cpp_dbg_spell(E, ES), ( memberchk(const, Q) -> atom_concat(ES, ' *const', S) ; atom_concat(ES, ' *', S) ).
cpp_dbg_spell(ref(_, E), S) :- !, cpp_dbg_spell(E, ES), atom_concat(ES, ' &', S).
cpp_dbg_spell(rref(_, E), S) :- !, cpp_dbg_spell(E, ES), atom_concat(ES, ' &&', S).
cpp_dbg_spell(base(Q, Sp), S) :- !, cpp_dbg_specs(Sp, S0), ( memberchk(const, Q) -> atom_concat('const ', S0, S1) ; S1 = S0 ), ( memberchk(volatile, Q) -> atom_concat('volatile ', S1, S) ; S = S1 ).
cpp_dbg_specs([typedef(N)], S) :- !, atom(N), ( catch('$cpp_clsl'(N, _), _, fail) -> cpp_dbg_class_spelled(N, S) ; S = N ).
cpp_dbg_specs([X], S) :- compound(X), functor(X, F, _), memberchk(F, [struct, union, enum, enum_class]), arg(1, X, N), atom(N), !, cpp_dbg_class_spelled(N, S).
cpp_dbg_specs(Sp, S) :- forall(member(X, Sp), atom(X)), atomic_list_concat(Sp, ' ', S).
cpp_dbg_class_spelled(C, S) :- cpp_dbg_class_path(C, P0, Chain), cpp_pf_anon(P0, P), append(P, Chain, All), atomic_list_concat(All, '::', S).
cpp_dbg_op_spell(W, S) :- atom_concat(conv_, K, W), !, atom_concat('operator ', K, S).
cpp_dbg_op_spell(W, S) :- cpp_op_syms(Os), member(Op, Os),
    catch(cpp_op_word(Op, W0), _, fail), W0 == W, !, atom_concat(operator, Op, S).
cpp_dbg_op_spell(W, S) :- atom_concat('operator_', W, S).
%% -g's MEMBER FUNCTIONS AS THE CLASS DECLARES THEM (1.6.196): m(Name, Emitted, Result, Params, Variadic, Quals, Access, Slot, Line)
%% each constructor, destructor and method of a class of the program, in their order: the name as the source spells it, the
%% emitted one, `none' for a constructor's and a destructor's result, the access by its word and the function's slot in the
%% class's table or `none'. A library's class has none: a debugger reads its members from the functions that the unit has
cpp_dbg_methods(C, Ds) :- atom(C), \+ cpp_lib_class(C), cpp_class(C, cls(_, _, Ms, _, _, Slots)), findall(D, ( member(M, Ms), catch(cpp_in_class(C, cpp_dbg_method(M, C, Slots, D)), _, fail) ), Ds).
cpp_dbg_method(ctor(L, Qs, Ps, _, _), C, _, m(Src, Em, none, Ts, false, Qs, A, none, L)) :- cpp_dbg_last(C, Src), cpp_dbg_params(Ps, Ts), cpp_mangle_q(C, C, Qs, Ps, Em), cpp_dbg_access(C, '$ctor', A).
cpp_dbg_method(dtor(L, Qs, _), C, Slots, m(Src, Em, none, [], false, Qs, A, K, L)) :- cpp_dbg_last(C, S0), atom_concat('~', S0, Src), atom_concat(C, '.dtor.0', Em), cpp_dbg_access(C, '$dtor', A), ( memberchk(slot('$dtor', _, _, _, _), Slots) -> K = pair ; K = none ).   % a destructor has two slots, and clang names neither
cpp_dbg_method(method(L, Qs, Ret, N, Ps, V, _), C, Slots, m(Src, Em, RT, Ts, V, Qs, A, K, L)) :-
    ( atom(N) -> Src = N ; N = operator(Op), cpp_op_word(Op, W), cpp_dbg_op_spell(W, Src) ), cpp_type(Ret, RT), cpp_dbg_params(Ps, Ts), cpp_mangle_q(C, N, Qs, Ps, Em), cpp_dbg_access(C, N, A), length(Ps, Ar),
    findall(I-SPs, ( nth0(I, Slots, slot(N, _, _, SPs, _)), length(SPs, Ar) ), Is),
    (   Is == [] -> K = none ; Is = [K-_] -> true
    ;   cpp_plain_params(Ps, Ps1), cpp_params_key(Ps1, PK), member(K-SP, Is), cpp_params_key(SP, PK) -> true
    ;   Is = [K-_|_] ).
cpp_dbg_params(Ps, Ts) :- findall(param(T1, anon), ( member(P, Ps), arg(1, P, T), ( catch(cpp_type(T, T1), _, fail) -> true ; T1 = T ) ), Ts).
cpp_dbg_access(C, N, A) :- ( '$cpp_acc'(C, N, A0) -> A = A0 ; A = public ).
%% ... and its bases as written, b(Class, Access, at) or, a virtual one's, b(Class, Access, virtual(Offset)) by its offset's place in
%% the table: a virtual base was a member at the class's own end, whatever object the class was in
cpp_dbg_bases(C, Bs) :- cpp_class_l(C, _), cpp_bases_written(C, Ws), ( catch(cpp_vb_slots(C, Vs0), _, fail) -> Vs = Vs0 ; Vs = [] ), findall(B, ( member(W, Ws), cpp_dbg_base(W, C, Vs, B) ), Bs).
cpp_dbg_base(B-K0, C, Vs, b(B, A, K)) :- atom(B), cpp_base_access(C, B, A), ( K0 == virtual -> ( nth0(I, Vs, B) -> Off is 24 + 8 * I ; Off = 24 ), K = virtual(Off) ; K = at ).
%% ... A TEMPLATE'S INSTANCE'S ARGUMENTS BY THEIR PARAMETERS' NAMES (1.6.196), t(Name, Type), v(Name, Type, Integer) or p(Name, [t|v ...])
cpp_dbg_targs(C, Rs) :- ( catch('$cpp_dbg_tnamed'(C, NAs), _, fail) -> true ; catch('$cpp_inst'(C, inst(N, As)), _, fail), atom(N), is_list(As), cpp_template(N, TPs, _), cpp_dbg_zip(TPs, As, NAs) ), findall(R, ( member(TP-A, NAs), cpp_dbg_targ(TP, A, R) ), Rs), Rs \== [].
cpp_dbg_zip([], _, []) :- !.
cpp_dbg_zip([TP|_], As, [TP-pack(L)]) :- TP = tparam(K, _, _), ( K == pack ; K = vpack(_) ), !, ( As = [pack(L0)], is_list(L0) -> L = L0 ; L = As ).
cpp_dbg_zip([TP|TPs], [A|As], [TP-A|Rs]) :- cpp_dbg_zip(TPs, As, Rs).
cpp_dbg_targ(tparam(K, P1, _), A, R) :- ( K == pack -> K1 = type ; K = vpack(K1) -> true ; K1 = K ),
    (   ( K == pack ; K = vpack(_) ) -> ( A = pack(L) -> true ; L = A ), is_list(L), findall(R1, ( member(X, L), cpp_dbg_targ(tparam(K1, '', none), X, R1) ), Rs), R = p(P1, Rs)
    ;   K1 == type -> cpp_type(A, T), R = t(P1, T)
    ;   ( integer(A) -> I = A ; A = bool(B) -> ( B == true -> I = 1 ; I = 0 ) ; catch(cpp_pf_int_of(A, I), _, fail) ), integer(I), ( K1 = base(_, [auto]) -> cpp_pf_lit_type(A, T) ; cpp_type(K1, T) ), R = v(P1, T, I) ).
%% ... whether a class is passed by a hidden reference, and the class that holds its table pointer: its first base's, of a base with one
cpp_dbg_pass(C, P) :- ( catch(cpp_nontrivial(C), _, fail) -> P = 'DIFlagTypePassByReference | DIFlagNonTrivial' ; P = 'DIFlagTypePassByValue' ).
cpp_dbg_table_holder(C, H) :- cpp_class_l(C, cls(B, Data, _, _, _)), ( memberchk(member(_, '$vptr', _), Data) -> H = C ; atom(B), B \== none, cpp_dbg_table_holder(B, H) ).
%% ---- THE FUNCTION'S OWN NAME (0.166) --------------------------------------------------------------------------------
%% `__func__' and `__FUNCTION__' are the function's own name and `__PRETTY_FUNCTION__' its signature, as clang spells them
%% ([dcl.fct.def.general]/8; clang's PredefinedExpr): `m', `K', `~K', `operator+=', `operator()'; `int main()', `static
%% long K::s(char)', `virtual void D::v()', `int K::c() const', `T tf(T) [T = int]', `void S<int, 4>::f() [T = int, N =
%% 4]', `auto f(int)::(anonymous class)::operator()() const'. They were the name this compiler gives the function, `K.m.0',
%% and `__PRETTY_FUNCTION__' the same. `__builtin_source_location()', which libc++'s std::source_location::current() reads
%% through its default argument, is the address of a constant `source_location::__impl': the file, that signature, the
%% line and the column of the call whose default argument it is ([support.srcloc.cons]/2); nothing answered it, and every
%% `std::source_location' was refused. The desugaring keeps what the names need in `'$cpp_fsig'', the function whose body
%% is walked -- `fsig(Kind, Class, Name, Result, Params, Variadic, Qualifiers, TemplateArgs)', its result and parameters as
%% written, a template instance's its pattern's -- set around each body's walk (cpp_with_fsig/2) and spelled only where a
%% name is used. A type is spelled as written; a template's bound argument as clang prints a canonical type, through its
%% namespaces (an inline one left out) and with its class template's defaulted arguments left out.
cpp_with_fsig(S, Goal) :- ( S = fsig(_, CS, _, _, PsS, _, _, _) -> cpp_src_note_params(CS, PsS) ; true ), ( nb_current('$cpp_fsig', S0) -> true ; S0 = none ), ( nb_current('$cpp_dflt_site', D0) -> true ; D0 = none ),
    cpp_lconsts_now(LC0), ( nb_current('$cpp_slk_n', SK0) -> true ; SK0 = [] ), nb_setval('$cpp_slk_n', []),   % the walk's static locals, counted from its first (cpp_static_id/4)
    nb_setval('$cpp_fsig', S), nb_setval('$cpp_dflt_site', none),                   % a body's own calls are their own places
    ( catch(Goal, E, ( cpp_fsig_back(S0, D0, LC0, SK0), throw(E) )) -> cpp_fsig_back(S0, D0, LC0, SK0)
    ; cpp_fsig_back(S0, D0, LC0, SK0), fail ).
%% ... and its local constants are its own (0.195, cpp_lconst_push/1)
cpp_fsig_back(S0, D0, LC0, SK0) :- nb_setval('$cpp_fsig', S0), nb_setval('$cpp_dflt_site', D0), nb_setval('$cpp_lconsts', LC0), nb_setval('$cpp_slk_n', SK0).
%% an instance's road names the description its body is walked under, `inst(Name, Sig)': its pattern's, with its arguments
cpp_fsig_own(Name, Default, Sig) :- ( nb_current('$cpp_fsig', inst(N0, S)), N0 == Name -> Sig = S ; Sig = Default ).
cpp_fsig_now(S) :- ( nb_current('$cpp_fsig', S0) -> cpp_fsig_unwrap(S0, S) ; S = none ).
cpp_fsig_unwrap(inst(_, S), S) :- !.
cpp_fsig_unwrap(S, S).
%% a member defined out of its class: `static' and `virtual' are its declaration's
cpp_pf_decl_quals(C, M, Ps, Qs, FQs) :- ( catch('$cpp_decl'(C, method(M), DQs, DPs), _, fail), length(DPs, A), length(Ps, A) -> append(Qs, DQs, FQs) ; FQs = Qs ).
%% `__func__' (func) or `__PRETTY_FUNCTION__' (pretty) in the function walked, a string literal; empty outside one
cpp_fsig_literal(N, str(Cs)) :- ( N == '__PRETTY_FUNCTION__' -> K = pretty ; K = func ), cpp_fsig_text(K, T0), ccl_name_shown(T0, T), ccl_atom_bytes(T, Cs).   % its bytes, a name past ASCII's UTF-8 (0.196)
cpp_fsig_text(K, T) :- cpp_fsig_now(S), ( S \== none, catch(cpp_pf(K, S, T0), _, fail), atom(T0) -> T = T0 ; T = '' ).
cpp_pf(func, fsig(Kind, C, Src, _, _, _, _, _), T) :- !, ( Kind == ctor -> cpp_pf_class_short(C, T) ; Kind == dtor -> cpp_pf_class_short(C, S), atom_concat('~', S, T) ; cpp_pf_short(Src, T) ).
cpp_pf(pretty, fsig(free, _, Src, Ret, Ps, V, _, TA), T) :- !,
    cpp_pf_free_name(Src, Ps, Q), cpp_pf_params(Ps, V, [], PT), cpp_pf_brackets(none, Ps, TA, Br), cpp_pf_ret(Ret, RT),
    atom_concat(Q, PT, D), cpp_pf_with_ret(RT, D, T0), atom_concat(T0, Br, T).
cpp_pf(pretty, fsig(member, C, _, _, _, V, Qs, TA), T) :- '$cpp_pf_closure'(C, Encl, WPs), !,   % a lambda: `auto', its context, its parameters as written
    cpp_pf_ctx(Encl, X), cpp_pf_params(WPs, V, [], PT), cpp_pf_mquals(Qs, MQ), cpp_pf_brackets(C, WPs, TA, Br),
    atomic_list_concat(['auto ', X, '::(lambda)::operator()', PT, MQ, Br], T).   % (clang 23's `(lambda)', 1.6.287; `(anonymous class)' before)
cpp_pf(pretty, fsig(member, C, Src, Ret0, Ps0, V, Qs, TA), T) :- !,
    cpp_pf_pattern(C, Src, Qs, Ret0, Ps0, Ret1, Ps), ( memberchk(trailing(TT), Qs) -> Ret = TT ; Ret = Ret1 ),
    cpp_pf_class(C, CS), cpp_pf_short(Src, MN), cpp_pf_params(Ps, V, [], PT), cpp_pf_mquals(Qs, MQ), cpp_pf_brackets(C, Ps, TA, Br),
    ( Src = operator(conv(CT)) -> cpp_pf_type(w([]), CT, RT) ; cpp_pf_ret(Ret, RT) ),   % a conversion function's result is its type, which clang prints
    cpp_pf_mprefix(C, Src, Qs, Ps, Pre), atomic_list_concat([CS, '::', MN, PT, MQ], D), cpp_pf_with_ret(RT, D, T0), atomic_list_concat([Pre, T0, Br], T).
cpp_pf(pretty, fsig(ctor, C, _, _, Ps0, V, _, _), T) :- !,
    cpp_pf_pattern(C, '$ctor', [], none, Ps0, _, Ps), cpp_pf_class(C, CS), cpp_pf_class_short(C, S),
    cpp_pf_params(Ps, V, [], PT), cpp_pf_brackets(C, Ps, none, Br), atomic_list_concat([CS, '::', S, PT, Br], T).
cpp_pf(pretty, fsig(dtor, C, _, _, _, _, _, _), T) :-
    cpp_pf_class(C, CS), cpp_pf_class_short(C, S), cpp_pf_brackets(C, [], none, Br),
    ( catch(cpp_class_l(C, cls(_, _, _, _, Sl)), _, fail), memberchk(slot('$dtor', _, _, _, _), Sl) -> Pre = 'virtual ' ; Pre = '' ),
    atomic_list_concat([Pre, CS, '::~', S, '()', Br], T).
%% a function as the context of its lambda or local class: its qualified name and its parameters, an instance's substituted
cpp_pf_ctx(none, '') :- !.
cpp_pf_ctx(fsig(free, _, Src, _, Ps, V, _, TA), S) :- !, cpp_pf_free_name(Src, Ps, Q), cpp_pf_binds(TA, B), cpp_pf_params(Ps, V, B, PT), atom_concat(Q, PT, S).
cpp_pf_ctx(fsig(member, C, _, _, _, V, _, TA), S) :- '$cpp_pf_closure'(C, Encl, WPs), !, cpp_pf_ctx(Encl, X), cpp_pf_binds(TA, B), cpp_pf_params(WPs, V, B, PT),
    atomic_list_concat([X, '::(lambda)::operator()', PT], S).
cpp_pf_ctx(fsig(member, C, Src, _, Ps, V, _, TA), S) :- !, cpp_pf_class(C, CS), cpp_pf_short(Src, MN), cpp_pf_binds(TA, B), cpp_pf_params(Ps, V, B, PT), atomic_list_concat([CS, '::', MN, PT], S).
cpp_pf_ctx(fsig(ctor, C, _, _, Ps, V, _, _), S) :- !, cpp_pf_class(C, CS), cpp_pf_class_short(C, N), cpp_pf_params(Ps, V, [], PT), atomic_list_concat([CS, '::', N, PT], S).
cpp_pf_ctx(fsig(dtor, C, _, _, _, _, _, _), S) :- cpp_pf_class(C, CS), cpp_pf_class_short(C, N), atomic_list_concat([CS, '::~', N, '()'], S).
cpp_pf_binds(ta(_, B), B) :- !.
cpp_pf_binds(_, []).
%% the result before the name: `T *tp(T *)', `int f()'
cpp_pf_with_ret('', D, D) :- !.
cpp_pf_with_ret(RT, D, T) :- ( ( sub_atom(RT, _, 1, 0, '*') ; sub_atom(RT, _, 1, 0, '&') ) -> atom_concat(RT, D, T) ; atomic_list_concat([RT, ' ', D], T) ).
cpp_pf_ret(none, '') :- !.
cpp_pf_ret(base(Q, [auto]), S) :- !, ( memberchk(decltype_auto, Q) -> S = 'decltype(auto)' ; S = auto ).
cpp_pf_ret(T, S) :- cpp_pf_type(w([]), T, S).
cpp_pf_mquals(Qs, S) :- findall(W, ( member(Q, [const, volatile]), memberchk(Q, Qs), atom_concat(' ', Q, W) ), Ws0),
    ( memberchk(refq(lvalue), Qs) -> append(Ws0, [' &'], Ws) ; memberchk(refq(rvalue), Qs) -> append(Ws0, [' &&'], Ws) ; Ws = Ws0 ), atomic_list_concat(Ws, S).
%% `virtual ' (by the word, or as the class's table holds the member: an override), `static '
cpp_pf_mprefix(C, Src, Qs, Ps, Pre) :-
    (   ( memberchk(virtual, Qs) ; memberchk(override, Qs) ; memberchk(pure, Qs) ) -> V = 'virtual '
    ;   atom(C), catch(cpp_class_l(C, cls(_, _, _, _, Sl)), _, fail), length(Ps, A), cpp_slots_of(Sl, Src, A, Same), Same \== [] -> V = 'virtual '
    ;   V = '' ),
    ( memberchk(static, Qs) -> St = 'static ' ; St = '' ), atom_concat(V, St, Pre).
%% `[T = int, N = 4]': the arguments of each class template instance the function is a member of, the outermost first,
%% then its own (a function template's, a member template's) -- none of an explicit specialization
cpp_pf_brackets(C, Ps, TA, Br) :-
    ( C == none -> P0 = [] ; cpp_pf_class_pairs(C, P0) ),
    ( TA = ta(TPs, B) -> cpp_pf_fn_pairs(TPs, B, Ps, P1) ; P1 = [] ),
    append(P0, P1, Prs), ( Prs == [] -> Br = '' ; atomic_list_concat(Prs, ', ', In), atomic_list_concat([' [', In, ']'], Br) ).
cpp_pf_class_pairs(C, Prs) :-
    (   '$cpp_pf_closure'(C, Encl, _) -> ( cpp_pf_sig_class(Encl, EC) -> cpp_pf_class_pairs(EC, Prs) ; Prs = [] )
    ;   '$cpp_pf_local'(C, _, Encl) -> ( cpp_pf_sig_class(Encl, EC) -> cpp_pf_class_pairs(EC, Prs) ; Prs = [] )
    ;   ( cpp_pf_holder(C, E) -> cpp_pf_class_pairs(E, P0) ; P0 = [] ), ( cpp_pf_own_pairs(C, P1) -> true ; P1 = [] ), append(P0, P1, Prs) ).
cpp_pf_sig_class(fsig(K, C, _, _, _, _, _, _), C) :- K \== free, atom(C).
cpp_pf_holder(C, E) :- '$cpp_inst'(C, inst(N, _)), atom(N), '$cpp_nested_tmpl'(E, _, N), !.
cpp_pf_holder(C, E) :- atom(C), cpp_dbg_holder(C, E, _), !.
cpp_pf_own_pairs(C, Prs) :- atom(C), '$cpp_inst'(C, inst(N, Args)), atom(N), is_list(Args),
    \+ ( catch(cpp_pick_spec(N, Args, SB, SI), _, fail), cpp_template_defined(SI), SB == [] ),     % an explicit specialization prints none
    catch(cpp_class_template(N, Args, TPs, _), _, fail), catch(cpp_bind_targs(TPs, Args, B), _, fail),
    findall(P, ( member(tparam(K, X, _), TPs), \+ sub_atom(X, 0, 1, _, '$'), memberchk(X-A, B), cpp_pf_arg(K, A, no, AS), atomic_list_concat([X, ' = ', AS], P) ), Prs).
cpp_pf_fn_pairs(TPs, B, Ps, Prs) :-
    findall(P, ( member(tparam(K, X, _), TPs), memberchk(X-A, B), cpp_pf_tparam_name(X, Ps, XN), cpp_pf_arg(K, A, yes, AS), atomic_list_concat([XN, ' = ', AS], P) ), Prs).
%% an `auto' parameter's invented template parameter `$A<k>' is named by the parameter, `x:auto', as clang names it
cpp_pf_tparam_name(X, Ps, XN) :- atom_concat('$A', KA, X), atom_number(KA, K), !,
    findall(N, ( member(P, Ps), arg(1, P, T), ( cpp_pf_has_auto(T) -> true ; ck_sub_term(X1, T), X1 == X -> true ), arg(2, P, N) ), Ns),
    ( nth1(K, Ns, N), atom(N), N \== anon -> atom_concat(N, ':auto', XN) ; atomic_list_concat(['auto:', K], XN) ).
cpp_pf_tparam_name(X, _, XN) :- \+ sub_atom(X, 0, 1, _, '$'), XN = X.
cpp_pf_has_auto(base(_, [auto])) :- !.
cpp_pf_has_auto(T) :- compound(T), T =.. [_|As], member(A, As), cpp_pf_has_auto(A), !.
%% a template argument: a type canonical, a pack `<int, double>', a value -- in a function template's with its type's
%% suffix (`4U', `-3L'), a character as itself (`'c''), a bool as `true'
cpp_pf_arg(K, pack(L), IT, S) :- !, is_list(L), ( compound(K), K = vpack(EK) -> true ; EK = any ), findall(E, ( member(A, L), cpp_pf_arg(EK, A, IT, E) ), Es), atomic_list_concat(Es, ', ', In), atomic_list_concat(['<', In, '>'], S).
cpp_pf_arg(_, tname(X), _, S) :- !, ( atom(X) -> cpp_pf_ns_name(X, tmpl, S) ; X = mt(C, N), cpp_pf_class(C, CS), atomic_list_concat([CS, '::', N], S) ).
cpp_pf_arg(_, bool(B), _, B) :- !.
cpp_pf_arg(K, A, IT, S) :- cpp_pf_int_of(A, I), !,
    (   compound(K), cpp_has_auto(K), cpp_pf_lit_type(A, LT) -> cpp_pf_value(LT, I, yes, S)       % a placeholder's value by its own type, the type shown (0.199: `S<5U>', `[N = (short)9]')
    ;   \+ cpp_pf_plain_kind(K), cpp_pf_lit_type(A, LT) -> cpp_pf_value(LT, I, IT, S)             % a parameter of a dependent type (`T V') by the argument's own
    ;   cpp_pf_value(K, I, IT, S) ).
cpp_pf_arg(_, A, _, S) :- cpp_is_type(A), !, ( catch(cpp_pf_canon(A, A1), _, fail) -> true ; A1 = A ), cpp_pf_type(c, A1, S).
cpp_pf_arg(_, scoped(Path, X), _, S) :- atom(X), !, cpp_pf_tname(no, scoped(Path, X), S).   % a pack's enumerator, `<S::z>' (1.6.214): the term was printed
cpp_pf_arg(K, id(X), _, S) :- atom(X), !, cpp_pf_object(X, S0), ( ( compound(K), ( K = ref(_, _) ; K = rref(_, _) ) ; catch(( ccl_type_of(id(X), T0), ccl_resolve_type(T0, arr(_, _)) ), _, fail) ) -> S = S0 ; atom_concat('&', S0, S) ).   % `&gx', a function by its address, an array and a reference's object by the name alone
cpp_pf_arg(_, addr(id(X)), _, S) :- atom(X), !, cpp_pf_object(X, S0), atom_concat('&', S0, S).
cpp_pf_arg(_, cast(memptr(C, [mname(M)|_], _), _), _, S) :- atom(C), atom(M), !, cpp_pf_class(C, CS), atomic_list_concat(['&', CS, '::', M], S).
cpp_pf_arg(_, A, _, S) :- term_to_atom(A, S).
cpp_pf_object(X, S) :- atomic_list_concat(Ss, '.', X), append(Ps, [M], Ss), Ps \== [], atomic_list_concat(Ps, '.', C), catch(cpp_class_l(C, _), _, fail), !, cpp_pf_class(C, CS), atomic_list_concat([CS, '::', M], S).   % a static data member
cpp_pf_object(X, S) :- cpp_pf_ns_name(X, fn, S).
%% ... THE CANONICAL TYPE of a template's argument (1.6.214): a typedef by what it names, a plain struct and an enumeration by their
%% namespaces, `W<n::A>' -- `__PRETTY_FUNCTION__' and the words said `W<A>', and `W<B>' of `typedef n::A B;'; a parameter's own
%% qualifiers are none, an array's and a function's the pointer
cpp_pf_canon(base(Q, [typedef(X)]), T) :- atom(X), ccl_lang(cpp), !,
    (   ( cpp_pf_made(X) ; catch(cpp_class_l(X, _), _, fail) ) -> T = base(Q, [canon(X)])
    ;   catch(ccl_resolve_type(base(Q, [typedef(X)]), T0), _, fail), T0 \= base(_, [typedef(_)]) -> ( T0 = base(Q1, [Tg]), compound(Tg), functor(Tg, F, _), memberchk(F, [struct, union, class, enum, enum_class]) -> ( cpp_pf_tag_name(Tg, N), N \== anon -> true ; N = X ), T = base(Q1, [canon(N)]) ; cpp_pf_canon(T0, T) )
    ;   T = base(Q, [typedef(X)]) ).
cpp_pf_canon(base(Q, [nullptr_t]), base(Q, [canon(nullptr_t)])) :- !.
cpp_pf_canon(ptr(Q, T0), ptr(Q, T)) :- !, cpp_pf_canon(T0, T).
cpp_pf_canon(ref(Q, T0), ref(Q, T)) :- !, cpp_pf_canon(T0, T).
cpp_pf_canon(rref(Q, T0), rref(Q, T)) :- !, cpp_pf_canon(T0, T).
cpp_pf_canon(arr(N, T0), arr(N, T)) :- !, cpp_pf_canon(T0, T).
cpp_pf_canon(memptr(C, Q, T0), memptr(C1, Q, T)) :- !, cpp_pf_canon(T0, T), ( atom(C) -> C1 = canon(C) ; C1 = C ).
cpp_pf_canon(fn(R0, Ps0, V), fn(R, Ps, V)) :- !, cpp_pf_canon(R0, R), findall(param(T, none), ( member(P, Ps0), compound(P), arg(1, P, T0), cpp_pf_param_type(T0, T1), cpp_pf_canon(T1, T2), ( T2 = base(_, Sp) -> T = base([], Sp) ; T2 = ptr(_, E) -> T = ptr([], E) ; T = T2 ) ), Ps).
cpp_pf_canon(T, T).
cpp_pf_int_of(I, I) :- integer(I), !.
cpp_pf_int_of(cast(base(_, _), X), I) :- !, cpp_pf_int_of(X, I).   % a typed value argument's cast (0.199: `long long', `short', `char8_t')
cpp_pf_int_of(V, I) :- compound(V), functor(V, F, 1), memberchk(F, [int, uint, long, ulong, chr, wchr, u16chr, u32chr]), arg(1, V, I), integer(I).
%% a parameter whose type is a plain arithmetic one, resolved
cpp_pf_plain_kind(K) :- compound(K), catch(ccl_resolve_type(K, R), _, fail), R = base(_, Sp), \+ ( member(X, Sp), compound(X) ).
%% a value literal's own type
cpp_pf_lit_type(cast(T, _), T) :- !.
cpp_pf_lit_type(I, base([], [int])) :- integer(I), !.
cpp_pf_lit_type(A, base([], Sp)) :- compound(A), functor(A, F, 1), cpp_pf_lit_specs(F, Sp).
cpp_pf_lit_specs(int, [int]).
cpp_pf_lit_specs(uint, [unsigned]).
cpp_pf_lit_specs(long, [long]).
cpp_pf_lit_specs(ulong, [unsigned, long]).
cpp_pf_lit_specs(chr, [char]).
cpp_pf_lit_specs(wchr, [wchar_t]).
cpp_pf_lit_specs(u16chr, [char16_t]).
cpp_pf_lit_specs(u32chr, [char32_t]).
%% A VALUE ARGUMENT AS CLANG PRINTS IT (clang's printIntegral; 0.199): a bool `true'; a character type as a character
%% literal, its prefix (`L', `u8', `u', `U') and C's escapes (`'\n'', `'\x00'', `'\''), a signed or an unsigned char
%% cast where the type is shown (`(unsigned char)'B''); where the type is shown -- a function template's arguments, a
%% placeholder's -- `5U', `5L', `5UL', `5LL', `5ULL', an int as its number and another type cast (`(short)9'); else the
%% number. An enumeration's value is the enumerator of that value, qualified as the source names it (`Color::Green', `P1',
%% `ns::K::b'), else its number cast to the enum, `(Color)7' (0.203; it was the number).
cpp_pf_value(K, I, _, S) :- compound(K), cpp_enum_type(K), catch(ccl_resolve_type(K, base(_, [E])), _, fail), compound(E), arg(1, E, Tag), atom(Tag), Tag \== anon, cpp_pf_class(Tag, EN), !,
    ( ccl_tag(Tag, Es), is_list(Es), member(enumerator(N, _), Es), atom(N), cpp_enum_value(Tag, N, V), integer(V), V =:= I -> cpp_pf_enumerator(Tag, EN, N, S) ; atomic_list_concat(['(', EN, ')', I], S) ).
cpp_pf_value(K, I, IT, S) :- ( compound(K), catch(ccl_resolve_type(K, R), _, fail), R = base(_, Sp), \+ ( member(X, Sp), compound(X) ) -> cpp_canon_specs(Sp, Cs) ; Cs = none ),
    cpp_pf_value_(Cs, I, IT, S), !.
cpp_pf_value_([bool], I, _, S) :- !, ( I =:= 0 -> S = false ; S = true ).
cpp_pf_value_(Cs, I, IT, S) :- cpp_pf_char_kind(Cs, Pfx, Cast), !, cpp_pf_char_lit(Cs, I, L), ( IT == yes -> atomic_list_concat([Cast, Pfx, L], S) ; atom_concat(Pfx, L, S) ).
cpp_pf_value_(Cs, I, yes, S) :- cpp_pf_int_suffix(Cs, Sfx), !, atomic_list_concat([I, Sfx], S).
cpp_pf_value_([int], I, _, S) :- !, atomic_list_concat([I], S).
cpp_pf_value_(Cs, I, yes, S) :- Cs \== none, forall(member(W, Cs), atom(W)), !, atomic_list_concat(Cs, ' ', TS), atomic_list_concat(['(', TS, ')', I], S).
cpp_pf_value_(_, I, _, S) :- atomic_list_concat([I], S).
cpp_pf_enumerator(Tag, EN, N, S) :- ( ccl_scoped_enum(Tag) -> atomic_list_concat([EN, '::', N], S) ; atomic_list_concat(Ps, '::', EN), append(Pre, [_], Ps), Pre \== [] -> append(Pre, [N], Ps1), atomic_list_concat(Ps1, '::', S) ; S = N ).
cpp_pf_int_suffix([unsigned], 'U').
cpp_pf_int_suffix([long], 'L').
cpp_pf_int_suffix([unsigned, long], 'UL').
cpp_pf_int_suffix([long, long], 'LL').
cpp_pf_int_suffix([unsigned, long, long], 'ULL').
cpp_pf_char_kind([char], '', '').
cpp_pf_char_kind([signed, char], '', '(signed char)').
cpp_pf_char_kind([unsigned, char], '', '(unsigned char)').
cpp_pf_char_kind([wchar_t], 'L', '').
cpp_pf_char_kind([char8_t], u8, '').
cpp_pf_char_kind([char16_t], u, '').
cpp_pf_char_kind([char32_t], 'U', '').
%% clang's CharacterLiteral::print: a narrow character's value taken as its byte, C's single escapes, a printable ASCII
%% character as itself, else `\xNN', `\uNNNN' or `\UNNNNNNNN' in lowercase hex
cpp_pf_char_lit(Cs, I0, L) :- ( memberchk(Cs, [[char], [signed, char], [unsigned, char]]) -> I is I0 /\ 255 ; I0 < 0 -> I is I0 + 4294967296 ; I = I0 ),
    (   cpp_pf_char_esc(I, E) -> true
    ;   I >= 32, I =< 126 -> char_code(E, I)
    ;   I < 256 -> cpp_pf_hex(I, 2, H), atom_concat('\\x', H, E)
    ;   I =< 65535 -> cpp_pf_hex(I, 4, H), atom_concat('\\u', H, E)
    ;   cpp_pf_hex(I, 8, H), atom_concat('\\U', H, E) ),
    atomic_list_concat(['\'', E, '\''], L).
cpp_pf_char_esc(92, '\\\\').
cpp_pf_char_esc(39, '\\\'').
cpp_pf_char_esc(7, '\\a').
cpp_pf_char_esc(8, '\\b').
cpp_pf_char_esc(12, '\\f').
cpp_pf_char_esc(10, '\\n').
cpp_pf_char_esc(13, '\\r').
cpp_pf_char_esc(9, '\\t').
cpp_pf_char_esc(11, '\\v').
%% I's lowercase hex digits, zeros before them up to W
cpp_pf_hex(I, W, H) :- cpp_pf_hexds(I, Ds), length(Ds, N), cpp_pf_hex_pad(N, W, Ds, Cs), atom_codes(H, Cs).
cpp_pf_hexds(I, [D]) :- I < 16, !, cpp_pf_hexd(I, D).
cpp_pf_hexds(I, Ds) :- Q is I >> 4, R is I /\ 15, cpp_pf_hexds(Q, Ds0), cpp_pf_hexd(R, D), append(Ds0, [D], Ds).
cpp_pf_hexd(V, D) :- ( V < 10 -> D is 0'0 + V ; D is 0'a + V - 10 ).
cpp_pf_hex_pad(N, W, Ds, Ds) :- N >= W, !.
cpp_pf_hex_pad(N, W, Ds, [0'0|Cs]) :- N1 is N + 1, cpp_pf_hex_pad(N1, W, Ds, Cs).
%% a class template instance's member is printed with its PATTERN's result and parameters, as clang prints them: the
%% class's member of that name, arity and constness in the specialization or the primary the instance was made from
cpp_pf_pattern(C, Src, Qs, _, Ps0, Ret, Ps) :- atom(C), '$cpp_inst'(C, inst(N, Args)), atom(N), is_list(Args),
    ( catch(cpp_pick_spec(N, Args, _, SI), _, fail), cpp_template_defined(SI) -> I = SI ; catch(cpp_class_template(N, Args, _, I), _, fail) ),
    cpp_instance_class(I, _, _, _, Ms), length(Ps0, A), ( memberchk(const, Qs) -> K = yes ; K = no ), cpp_pf_member_of(Ms, Src, A, K, Ret, Ps), !.
cpp_pf_pattern(_, _, _, Ret, Ps, Ret, Ps).
cpp_pf_member_of(Ms, '$ctor', A, _, none, Ps) :- !, member(ctor(_, _, Ps, _, _), Ms), length(Ps, A), !.
cpp_pf_member_of(Ms, M, A, K, Ret, Ps) :- member(X, Ms), ( X = method(_, MQs, Ret, M, Ps, _, _) ; X = template(_, _, method(_, MQs, Ret, M, Ps, _, _)) ), length(Ps, A),
    ( memberchk(const, MQs) -> K = yes ; K = no ), !.
%% the parameters, `(int, const char *, ...)': an array or a function as the pointer it decays to
cpp_pf_params(Ps, V0, B, PT) :- cpp_fn_q(V0, V, Qs), cpp_pf_param_list(Ps, B, Ss), ( V == true -> append(Ss, ['...'], Ss1) ; Ss1 = Ss ), atomic_list_concat(Ss1, ', ', In),
    findall(W, ( member(Q, Qs), atom_concat(' ', Q, W) ), Ws), atomic_list_concat(['(', In, ')'|Ws], PT).   % a member function type's qualifiers after its parameters (0.181), clang's `int (A::*)(int) const &'
cpp_pf_param_list([], _, []).
cpp_pf_param_list([P|Ps], B, [S|Ss]) :- ( compound(P), arg(1, P, T0), cpp_pf_param_type(T0, T), catch(cpp_pf_type(w(B), T, S0), _, fail) -> S = S0 ; S = '?' ), cpp_pf_param_list(Ps, B, Ss).
cpp_pf_param_type(this(T), T) :- !.
cpp_pf_param_type(arr(_, E), ptr([], E)) :- !.
cpp_pf_param_type(fn(R, Ps, V), ptr([], fn(R, Ps, V))) :- !.
cpp_pf_param_type(T, T).
%% A TYPE, as a declarator around nothing: `int *', `const char *const', `int (*)(int)', `int (&)[3]', `void (K::*)(int)';
%% written (w(Bindings): the names as written, a bound template parameter its argument) or canonical (c)
cpp_pf_type(M, T, S) :- cpp_pf_decl(M, T, '', S).
cpp_pf_decl(M, ptr(Q, T), In, S) :- !, cpp_pf_cv(Q, QS), cpp_pf_join_q('*', QS, In, I1), cpp_pf_paren(T, I1, I2), cpp_pf_decl(M, T, I2, S).
cpp_pf_decl(M, ref(_, T), In, S) :- !, atom_concat('&', In, I1), cpp_pf_paren(T, I1, I2), cpp_pf_decl(M, T, I2, S).
cpp_pf_decl(M, rref(_, T), In, S) :- !, atom_concat('&&', In, I1), cpp_pf_paren(T, I1, I2), cpp_pf_decl(M, T, I2, S).
cpp_pf_decl(M, memptr(C, Q, T), In, S) :- !, cpp_pf_tname(M, C, CS), cpp_pf_cv(Q, QS), atom_concat(CS, '::*', P0), cpp_pf_join_q(P0, QS, In, I1), cpp_pf_paren(T, I1, I2), cpp_pf_decl(M, T, I2, S).
cpp_pf_decl(M, arr(N, T), In, S) :- !, ( integer(N) -> NS = N ; catch(ccl_const_eval(N, NV), _, fail), integer(NV) -> NS = NV ; NS = '' ), atomic_list_concat([In, '[', NS, ']'], I1), cpp_pf_decl(M, T, I1, S).
cpp_pf_decl(M, fn(R, Ps, V), In, S) :- !, ( M = w(B) -> true ; B = [] ), cpp_pf_params(Ps, V, B, PT), atom_concat(In, PT, I1), cpp_pf_decl(M, R, I1, S).
cpp_pf_decl(M, pack(T), In, S) :- !, cpp_pf_decl(M, T, In, S0), atom_concat(S0, '...', S).
cpp_pf_decl(M, base(Q, Sp), In, S) :- !, ( Sp = [canon(X)] -> cpp_pf_cv(Q, QS), ( X == nullptr_t -> S1 = 'std::nullptr_t' ; cpp_pf_class(X, S1) ), ( QS == '' -> B0 = S1 ; atomic_list_concat([QS, ' ', S1], B0) ) ; cpp_pf_base(M, Q, Sp, B0) ),
    ( In == '' -> S = B0 ; sub_atom(In, 0, 1, _, '[') -> atom_concat(B0, In, S) ; atomic_list_concat([B0, ' ', In], S) ).   % `int[3]', as clang 23 spells it (1.6.214)
cpp_pf_decl(_, T, In, S) :- atom(T), ( In == '' -> S = T ; atomic_list_concat([T, ' ', In], S) ).
cpp_pf_join_q(P, QS, In, I) :- ( QS \== '', In \== '' -> atomic_list_concat([P, QS, ' ', In], I) ; atomic_list_concat([P, QS, In], I) ).
cpp_pf_paren(T, I, I2) :- ( compound(T), ( functor(T, fn, 3) ; functor(T, arr, 2) ) -> atomic_list_concat(['(', I, ')'], I2) ; I2 = I ).
cpp_pf_cv(Q, S) :- findall(W, ( member(W, [const, volatile]), memberchk(W, Q) ), Ws), atomic_list_concat(Ws, ' ', S).
cpp_pf_base(M, Q, Sp, S) :- cpp_pf_cv(Q, QS), cpp_pf_specs(M, Q, Sp, SS), ( QS == '' -> S = SS ; atomic_list_concat([QS, ' ', SS], S) ).
cpp_pf_specs(_, Q, [auto], S) :- !, ( memberchk(decltype_auto, Q) -> S = 'decltype(auto)' ; memberchk(constrained(C, _), Q), atom(C) -> atom_concat(C, ' auto', S) ; S = auto ).
cpp_pf_specs(M, _, [typedef(X)], S) :- !, cpp_pf_tname(M, X, S).
cpp_pf_specs(M, _, [X], S) :- compound(X), functor(X, F, _), memberchk(F, [struct, union, class, enum, enum_class]), cpp_pf_tag_name(X, N), !,
    ( M == c -> cpp_pf_class(N, S) ; ccl_lang(cpp), catch(cpp_class_l(N, _), _, fail) -> cpp_pf_class(N, S) ; cpp_pf_tag_kw(F, Kw), atomic_list_concat([Kw, ' ', N], S) ).
cpp_pf_specs(_, _, [bitint(N0)], S) :- ( cpp_pf_int_of(N0, N) -> true ; N = N0 ), !, atomic_list_concat(['_BitInt(', N, ')'], S).
cpp_pf_specs(_, _, [unsigned, bitint(N0)], S) :- ( cpp_pf_int_of(N0, N) -> true ; N = N0 ), !, atomic_list_concat(['unsigned _BitInt(', N, ')'], S).
cpp_pf_specs(_, _, Sp, S) :- forall(member(W, Sp), atom(W)), !, ( cpp_int_spelling(Sp, Cs) -> ( Cs == [unsigned] -> S = 'unsigned int' ; atomic_list_concat(Cs, ' ', S) ) ; cpp_pf_words(Sp, S) ).
cpp_pf_specs(_, Q, Sp, S) :- catch(cpp_type(base(Q, Sp), R), _, fail), R = base(_, Sp1), Sp1 \== Sp, !, cpp_pf_specs(c, [], Sp1, S).
cpp_pf_specs(_, _, _, '?').
cpp_pf_tag_name(X, N) :- ( X = class(_, N, _, _) -> true ; arg(1, X, N) ), atom(N).
cpp_pf_tag_kw(struct, struct).
cpp_pf_tag_kw(class, struct).
cpp_pf_tag_kw(union, union).
cpp_pf_tag_kw(enum, enum).
cpp_pf_tag_kw(enum_class, enum).
%% the other builtin types, as clang names them
cpp_pf_words(Sp, S) :- msort(Sp, Ss), ( cpp_pf_words_(Ss, S0) -> S = S0 ; atomic_list_concat(Sp, ' ', S) ).
cpp_pf_words_([double, long], 'long double').
cpp_pf_words_(['_Complex', double], '_Complex double').
cpp_pf_words_(['_Complex', float], '_Complex float').
cpp_pf_words_(['_Complex', double, long], '_Complex long double').
cpp_pf_words_(['__int128', unsigned], 'unsigned __int128').
cpp_pf_words_(['__int128', signed], '__int128').
cpp_pf_words_(['_Bool'], '_Bool').
%% a name as written (`std::string', `K', `vector<int>'), a bound template parameter its argument, a class this compiler
%% made (an instance, a key `inner.f') as its source spells it
cpp_pf_tname(w(B), X, S) :- atom(X), memberchk(X-A, B), !, cpp_pf_arg(type, A, no, S).
cpp_pf_tname(_, X, S) :- atom(X), cpp_pf_made(X), !, cpp_pf_class(X, S).
cpp_pf_tname(_, canon(X), S) :- atom(X), !, cpp_pf_class(X, S).
cpp_pf_tname(c, X, S) :- atom(X), ccl_lang(cpp), catch(cpp_class_l(X, _), _, fail), !, cpp_pf_class(X, S).
cpp_pf_tname(_, X, S) :- atom(X), !, atomic_list_concat(Ss, '.', X), ccl_last(Ss, S).
cpp_pf_tname(M, scoped(Path, Last), S) :- !, findall(PS, ( member(P, Path), cpp_pf_seg(M, P, PS) ), PSs), cpp_pf_tname(M, Last, LS), append(PSs, [LS], All), atomic_list_concat(All, '::', S).
cpp_pf_tname(M, tmpl(N, As), S) :- !, cpp_pf_tname(M, N, NS), findall(AS, ( member(A, As), cpp_pf_targ(M, A, AS) ), ASs), atomic_list_concat(ASs, ', ', In), atomic_list_concat([NS, '<', In, '>'], S).
cpp_pf_tname(_, X, S) :- term_to_atom(X, S).
cpp_pf_seg(_, global, '') :- !.
cpp_pf_seg(M, P, S) :- cpp_pf_tname(M, P, S).
%% a class this compiler named: an instance, a closure, a local class (C has none)
cpp_pf_made(X) :- ccl_lang(cpp), ( catch('$cpp_inst'(X, inst(_, _)), _, fail) -> true ; catch('$cpp_pf_closure'(X, _, _), _, fail) -> true ; catch('$cpp_pf_local'(X, _, _), _, fail) ).
cpp_pf_targ(M, A, S) :- cpp_is_type(A), !, cpp_pf_type(M, A, S).
cpp_pf_targ(_, A, S) :- cpp_pf_int_of(A, I), !, atomic_list_concat([I], S).
cpp_pf_targ(_, bool(B), B) :- !.
cpp_pf_targ(M, pack(X), S) :- !, cpp_pf_targ(M, X, S0), atom_concat(S0, '...', S).
cpp_pf_targ(M, id(X), S) :- !, cpp_pf_tname(M, X, S).
cpp_pf_targ(_, A, S) :- term_to_atom(A, S).
%% a class: its namespaces or its holder, its own name, an instance's arguments up to the defaulted ones (`U<int>' of
%% `template <class T, unsigned N = 3>'); a lambda's and a local class's through the function that holds it
cpp_pf_class(C, S) :- '$cpp_pf_closure'(C, Encl, _), !, cpp_pf_ctx(Encl, X), atom_concat(X, '::(lambda)', S).
cpp_pf_class(C, S) :- '$cpp_pf_local'(C, Src, Encl), !, cpp_pf_ctx(Encl, X), atomic_list_concat([X, '::', Src], S).
cpp_pf_class(C, S) :- atom(C), '$cpp_inst'(C, inst(N, Args)), atom(N), is_list(Args), !, cpp_pf_targs_shown(N, Args, AS),
    ( '$cpp_nested_tmpl'(EC, Short, N) -> cpp_pf_class(EC, ES), atomic_list_concat([ES, '::', Short, '<', AS, '>'], S) ; cpp_pf_ns_name(N, tmpl, NN), atomic_list_concat([NN, '<', AS, '>'], S) ).
cpp_pf_class(C, S) :- atom(C), cpp_dbg_holder(C, E, Last), !, cpp_pf_class(E, ES), atomic_list_concat([ES, '::', Last], S).
cpp_pf_class(C, S) :- atom(C), !, cpp_pf_ns_name(C, cls, S).
cpp_pf_class(C, S) :- term_to_atom(C, S).
cpp_pf_class_short(C, S) :- '$cpp_pf_local'(C, S0, _), !, S = S0.
cpp_pf_class_short(C, S) :- atom(C), '$cpp_inst'(C, inst(N, _)), atom(N), !, ( '$cpp_nested_tmpl'(_, Short, N) -> S = Short ; atomic_list_concat(Ss, '.', N), ccl_last(Ss, S) ).
cpp_pf_class_short(C, S) :- atom(C), atomic_list_concat(Ss, '.', C), ccl_last(Ss, S).
cpp_pf_targs_shown(N, Args, AS) :-
    ( catch(cpp_class_template(N, Args, TPs, _), _, fail) -> true ; TPs = [] ),
    findall(TP, ( member(TP, TPs), TP = tparam(_, _, _) ), TPs1), cpp_pf_drop_defaults(TPs1, Args, Shown),
    findall(S, ( nth1(I, Shown, A), ( nth1(I, TPs1, tparam(K, _, _)) -> true ; K = any ), cpp_pf_arg(K, A, no, S) ), Ss), atomic_list_concat(Ss, ', ', AS).   % each value by its parameter's type: `X<'c', true, 5>'
%% the trailing arguments equal to their parameters' defaults, under the arguments before them, are left out
cpp_pf_drop_defaults(TPs, Args, Shown) :- length(TPs, NT), length(Args, NA),
    (   NT =:= NA, append(_, [tparam(_, _, D)], TPs), D \== none, last(Args, A),
        K is NT - 1, length(TPs0, K), append(TPs0, [_], TPs), length(As0, K), append(As0, [_], Args),
        catch(cpp_bind_targs(TPs0, As0, B0), _, fail), catch(( cpp_subst(D, B0, D1), cpp_type_or_value(D1, DV) ), _, fail), cpp_pf_same_arg(DV, A)
    ->  cpp_pf_drop_defaults(TPs0, As0, Shown)
    ;   Shown = Args ).
cpp_pf_same_arg(X, Y) :- X == Y, !.
cpp_pf_same_arg(X, Y) :- cpp_pf_int_of(X, I), cpp_pf_int_of(Y, J), !, I =:= J.
cpp_pf_same_arg(X, Y) :- cpp_is_type(X), cpp_is_type(Y), catch(cpp_same_type(X, Y), _, fail).
%% a namespace's name and the name in it: the program's own (`'$cpp_own_ns''), a header's (an inline namespace left out);
%% a key `inner.f' is the `f' of the namespace that ends in `inner'
cpp_pf_ns_name(N, K, S) :- atomic_list_concat(Segs, '.', N), ccl_last(Segs, Short), cpp_pf_ns_path(N, Segs, Short, K, P0), cpp_pf_anon(P0, P), append(P, [Short], All), atomic_list_concat(All, '::', S).
%% an unnamed namespace's segment spelled as clang spells it in a function's description, `(anonymous namespace)' (0.192)
cpp_pf_anon([], []).
cpp_pf_anon([S0|Ss0], [S|Ss]) :- ( cpp_anon_seg(S0) -> S = '(anonymous namespace)' ; S = S0 ), cpp_pf_anon(Ss0, Ss).
%% ... A NAME THAT THE FILE DECLARES OUTSIDE EVERY NAMESPACE TOO: its key is the bare name, the namespaces' have their own (1.6.214):
%% `__PRETTY_FUNCTION__' of `struct A' beside `namespace n { struct A ...' was `void n::A::m()'
cpp_pf_ns_path(N, [N], _, _, []) :- catch('$cpp_file_has'(N), _, fail), !.
cpp_pf_ns_path(N, _, _, _, P) :- catch('$cpp_own_ns'(N, P), _, fail), !.
cpp_pf_ns_path(_, Segs, Short, _, P) :- Segs = [_, _|_], append(Pre, [Short], Segs), catch('$cpp_own_ns'(Short, P), _, fail), append(_, Pre, P), !.
cpp_pf_ns_path(N, _, _, K, P) :- cpp_pf_lib(K, N), ( catch('$cpp_hdr_ns'(N, P0), _, fail) -> true ; catch('$cpp_hdr_ast_ns'(N, P0), _, fail) ), is_list(P0), !, findall(X, ( member(X, P0), atom(X) ), P).
cpp_pf_ns_path(_, _, _, _, []).
%% a header's namespaces are a LIBRARY name's: the program's own `log' or `pair' at file scope is no std one
cpp_pf_lib(fn, _) :- nb_current('$cpp_in_lib', yes), !.
cpp_pf_lib(cls, C) :- catch(cpp_lib_class(C), _, fail), !.
cpp_pf_lib(tmpl, N) :- catch('$cpp_lib'(N), _, fail), !.
cpp_pf_free_name(operator(Op), S) :- !, cpp_pf_op(Op, S).
cpp_pf_free_name(Src, S) :- atom(Src), cpp_pf_ns_name(Src, fn, S).
%% ... an operator's function with its namespaces, a template's instance by its own name too (1.6.295): `int n::operator-(const S &, T) [T = char]' was `int n::2(const S &, T) [T = char]' and a plain one's had no namespace
cpp_pf_free_name(Src0, Ps, S) :- ( Src0 = operator(_) -> Src = Src0 ; atom(Src0), atomic_list_concat([op, W, K], '.', Src0), atom_number(K, _), ( atom_concat(literal_, L, W) -> Src = operator(literal(L)) ; cpp_op_word(Op0, W), atom(Op0), Src = operator(Op0) ) ), !, Src = operator(Op), cpp_pf_op(Op, S0),
    ( catch(cpp_free_operator(Op, Ps, N), _, fail), ( catch(cpp_params_key(Ps, K1), _, fail), ( catch('$cpp_op_path'(N, K1, P), _, fail) ; catch('$cpp_op_ns'(N, K1, P), _, fail) ) ; catch('$cpp_op_ns'(tmpl(N), _-Ps1, P), _, fail), Ps1 =@= Ps ) -> cpp_pf_anon(P, P1), append(P1, [S0], Ss), atomic_list_concat(Ss, '::', S) ; S = S0 ).
cpp_pf_free_name(Src, _, S) :- cpp_pf_free_name(Src, S).
cpp_pf_short(operator(Op), S) :- !, cpp_pf_op(Op, S).
cpp_pf_short(Src, S) :- atom(Src), atomic_list_concat(Ss, '.', Src), ccl_last(Ss, S).
cpp_pf_op(conv(T), S) :- !, cpp_pf_type(w([]), T, TS), atom_concat('operator ', TS, S).
cpp_pf_op(literal(Sfx0), S) :- !, cpp_lit_real(Sfx0, Sfx), atom_concat('operator""', Sfx, S).
cpp_pf_op(Op, S) :- memberchk(Op, [new, delete, co_await]), !, atom_concat('operator ', Op, S).
cpp_pf_op(Op, S) :- atom_concat(operator, Op, S).
%% A SOURCE LOCATION ([support.srcloc.cons]): `__builtin_source_location()' is the address of a constant of libc++'s
%% `source_location::__impl' -- the file named as the compiler was given it, the function's signature, the line and the
%% column -- one per place (`'$cpp_srcloc''). The place is the call whose default argument the builtin is, the OUTERMOST
%% one ('$cpp_dflt_site', set where cpp_fill_defaults fills a default and none is being filled): `log("x")' over `void
%% log(const char *, std::source_location = std::source_location::current())' is the place of `log', as clang has it.
%% The column is found in the line's text: the first whole-word callee, back over its qualifier (`std::') or its object
%% (`a.', `p->'), else the line's first character that is no blank; a statement that goes on past its line is followed
%% to the line where the callee is.
cpp_srcloc(addr(id(G))) :-
    cpp_srcloc_type(IT), cpp_fsig_text(pretty, Fn), cpp_srcloc_here(none, File, Line, Col),
    Key = loc(File, Line, Col, Fn),
    (   '$cpp_srcloc'(K0, G0), K0 == Key -> G = G0
    ;   ccl_gensym('$srcloc', G), assertz('$cpp_srcloc'(Key, G)), atom_codes(File, FCs), atom_codes(Fn, NCs),
        T = base([const], IT), ccl_gdeclare([G-T]),
        cpp_add_instance_items([declaration(0, static, T, [var(G, T, init([item([], str(FCs)), item([], str(NCs)), item([], uint(Line)), item([], uint(Col))]))])]) ).
%% the place: in a default argument the outermost call's, its callee's spelling found on its line; else the statement's
%% line and Own, a token to find there (none: the line's first character that is no blank)
cpp_srcloc_here(Own, File, Line, Col) :-
    ( nb_current('$cpp_dflt_site', site(L0, SN)) -> cpp_srcloc_token(SN, Tok) ; SN = none, ( nb_current('$cpp_line', L0) -> true ; L0 = 0 ), Tok = Own ),
    cpp_srcloc_file(L0, File, L), ( SN \== none, cpp_srcloc_nth(File, L, Tok, Line, Col) -> true ; cpp_srcloc_place(File, L, Tok, Line, Col) ).
%% ... AND OF SEVERAL CALLS ON ONE LINE EACH HAS ITS OWN COLUMN (1.6.287): `w(); w();' gave the first's for both. The fills of a default are numbered (cpp_at_dflt_site/2), the calls of the
%% name on the statement's lines counted in the text, and a walk that comes again finds them in the same order
cpp_srcloc_nth(File, L, tok(T, K), Line, Col) :- File \== '', integer(L), L > 0, atom(T), nb_current('$cpp_site_no', SN), atom_codes(T, TCs), cpp_srcloc_all(File, L, TCs, 0, Ps), Ps = [_, _|_],
    ( '$cpp_site_at'(File, L, T, SN, I) -> true ; findall(x, '$cpp_site_at'(File, L, T, _, _), Xs), length(Xs, I), assertz('$cpp_site_at'(File, L, T, SN, I)) ),
    length(Ps, N), J is I mod N, nth0(J, Ps, Line-P), cpp_src_line(File, Line, Text), atom_codes(Text, Cs), cpp_srcloc_at(K, Cs, P, TCs, P1), Col is P1 + 1.
cpp_srcloc_all(File, L, TCs, N, Ps) :- N =< 20, cpp_src_line(File, L, Text), !, atom_codes(Text, Cs), cpp_srcloc_words(Cs, TCs, 0, L, Ps0), ( cpp_srcloc_on(Cs) -> L1 is L + 1, N1 is N + 1, cpp_srcloc_all(File, L1, TCs, N1, Ps1), append(Ps0, Ps1, Ps) ; Ps = Ps0 ).
cpp_srcloc_all(_, _, _, _, []).
cpp_srcloc_words(Cs, TCs, P0, L, [L-P|Ps]) :- cpp_srcloc_word(Cs, TCs, P0, P), !, P1 is P + 1, cpp_srcloc_words(Cs, TCs, P1, L, Ps).
cpp_srcloc_words(_, _, _, _, []).
%% ... in a header of the program's own the header and its own line (1.6.218): a line of its text carries its file (ccl_line_code/3), and
%% `__builtin_LINE()', a source location's line() and glibc's `assert' there gave the carried number, 67108870, and the file the compiler was given
cpp_srcloc_file(L0, File, L) :- ( ccl_line_plain(L0, File, L) -> true ; L = L0, ( nb_current('$ccl_src_file', File), atom(File) -> true ; File = '' ) ).
%% CLANG'S SOURCE-LOCATION BUILTINS (0.201): `__builtin_FILE()', `__builtin_FILE_NAME()' (its base name), `__builtin_LINE()',
%% `__builtin_COLUMN()' and `__builtin_FUNCTION()' (the function's name, `__func__''s) answer the place a source location has --
%% in a default argument the outermost call's, else their own, the builtin's name found in its line's text -- a file and a
%% function as a `const char *' prvalue, a line and a column as an `unsigned int', as clang types them. glibc's `<assert.h>'
%% writes `assert' on the first two in C++, where `__has_builtin(__builtin_FILE)' (`__ASSERT_FILE', `__ASSERT_LINE'), and every
%% `assert' of a C++ program was refused, `undeclared('__builtin_FILE')'. In C the lowering answers them (ir_call/4).
%% `srcbuiltins.cpp', `cwrap.cpp'.
cpp_srcloc_builtin('__builtin_FILE', file).
cpp_srcloc_builtin('__builtin_FILE_NAME', file_name).
cpp_srcloc_builtin('__builtin_LINE', line).
cpp_srcloc_builtin('__builtin_COLUMN', column).
cpp_srcloc_builtin('__builtin_FUNCTION', function).
cpp_srcloc_value(K, B, E) :- cpp_srcloc_here(tok(B, call), File, Line, Col), cpp_srcloc_answer(K, File, Line, Col, E).
cpp_srcloc_answer(file, File0, _, _, E) :- !, pp_file_shown(File0, File), cpp_cstr_value(File, E).
cpp_srcloc_answer(file_name, File, _, _, E) :- !, atomic_list_concat(Parts, '/', File), last(Parts, Base), cpp_cstr_value(Base, E).
cpp_srcloc_answer(line, _, Line, _, uint(Line)) :- !.
cpp_srcloc_answer(column, _, _, Col, uint(Col)) :- !.
cpp_srcloc_answer(function, _, _, _, E) :- cpp_fsig_text(func, F), cpp_cstr_value(F, E).
cpp_cstr_value(A, cast(ptr([], base([const], [char])), str(Cs))) :- ccl_atom_bytes(A, Cs).   % a `const char *' prvalue of a text's bytes
%% the type the builtin answers, `const std::source_location::__impl *', for a decltype too
cpp_srcloc_ptr_type(ptr([], base([const], IT))) :- cpp_srcloc_type(IT).
cpp_srcloc_type(Sp) :- catch(cpp_type(base([], [typedef(scoped([source_location], '__impl'))]), base(_, Sp)), _, fail), !.
cpp_srcloc_type([typedef('source_location.__impl')]).
%% the callee a default is filled for, by its name: the token its call is spelled by, and whether it constructs
cpp_srcloc_token(Name, tok(T, K)) :- catch(cpp_dbg_fn(Name, Src), _, fail), cpp_srcloc_src(Src, T0, K), atom(T0), !,
    ( sub_atom(T0, B, _, _, '<') -> sub_atom(T0, 0, B, _, T) ; T = T0 ).
cpp_srcloc_token(Name, tok(T, call)) :- atom(Name), atomic_list_concat([T|_], '.', Name), T \== '', !.
cpp_srcloc_token(_, none).
cpp_srcloc_src(member(C, M), M, K) :- !, ( catch(cpp_pf_class_short(C, M), _, fail) -> K = ctor ; K = call ).
cpp_srcloc_src(free(_, F), F, call).
cpp_srcloc_place(File, L0, tok(T, K), Line, Col) :- File \== '', integer(L0), L0 > 0, atom(T), cpp_srcloc_find(File, L0, T, K, 0, Line, Col), !.
cpp_srcloc_place(File, L0, _, L0, Col) :- ( File \== '', integer(L0), cpp_src_line(File, L0, Text), atom_codes(Text, Cs), cpp_srcloc_nonblank(Cs, 0, P) -> Col is P + 1 ; Col = 1 ).
cpp_srcloc_find(File, L, T, K, N, Line, Col) :- N =< 20, cpp_src_line(File, L, Text), atom_codes(Text, Cs),
    (   atom_codes(T, TCs), cpp_srcloc_word(Cs, TCs, 0, P) -> cpp_srcloc_at(K, Cs, P, TCs, P1), Line = L, Col is P1 + 1
    ;   cpp_srcloc_on(Cs), L1 is L + 1, N1 is N + 1, cpp_srcloc_find(File, L1, T, K, N1, Line, Col) ).
%% ... a line whose last character ends no statement goes on (1.6.218: a `;' in the middle of it, `S s; f(1,', ended the look)
cpp_srcloc_on(Cs) :- ( append(P, [47, 47|_], Cs) -> true ; P = Cs ), reverse(P, R), cpp_srcloc_blanks(R, R1), \+ ( R1 = [C|_], memberchk(C, [59, 125]) ).
%% a constructor's place in a declaration is its declarator's, `a' of `Lg a(1);', as clang has it; any other call's
%% begins where its callee's spelling does
cpp_srcloc_at(ctor, Cs, P, TCs, P1) :- length(TCs, TL), Q is P + TL, length(Pre, Q), append(Pre, After, Cs), cpp_srcloc_blanks(After, A1),
    A1 = [C|_], cpp_srcloc_idc(C), \+ ( C >= 0'0, C =< 0'9 ), cpp_srcloc_ident(A1, A2), cpp_srcloc_blanks(A2, [D|_]), memberchk(D, [0'(, 0'{, 59]), !,
    length(A1, LA1), length(Cs, LC), P1 is LC - LA1.
cpp_srcloc_at(_, Cs, P, _, P1) :- cpp_srcloc_left(Cs, P, P1).
%% the first place of the word Tok in a line's codes, bounded by no identifier character on either side
cpp_srcloc_word(Cs, TCs, P0, P) :- append(Pre, Rest, Cs), append(TCs, After, Rest), length(Pre, P1), P1 >= P0,
    ( Pre == [] -> true ; last(Pre, B), \+ cpp_srcloc_idc(B) ), ( After = [A|_] -> \+ cpp_srcloc_idc(A) ; true ), !, P = P1.
cpp_srcloc_idc(C) :- ( C >= 0'a, C =< 0'z ; C >= 0'A, C =< 0'Z ; C >= 0'0, C =< 0'9 ; C =:= 0'_ ), !.
cpp_srcloc_nonblank([C|Cs], P0, P) :- ( C =:= 0'  ; C =:= 9 ) -> P1 is P0 + 1, cpp_srcloc_nonblank(Cs, P1, P) ; P = P0.
%% back over what spells the callee before its name: `std::source_location::' and a template-id's `<...>', `::' alone,
%% an object `a.' or `p->' and what it is made of (names, calls, subscripts, `(*p)')
cpp_srcloc_left(Cs, P, S) :- length(Pre, P), append(Pre, _, Cs), reverse(Pre, R), cpp_srcloc_back(R, R1), length(R1, S).
cpp_srcloc_back(R, R1) :- cpp_srcloc_blanks(R, Ra),
    (   Ra = [0':, 0':|Rb] -> cpp_srcloc_blanks(Rb, Rc), ( cpp_srcloc_operand(Rc, Rd) -> cpp_srcloc_back(Rd, R1) ; R1 = Rb )
    ;   Ra = [0'.|Rb] -> cpp_srcloc_blanks(Rb, Rc), ( cpp_srcloc_operand(Rc, Rd) -> cpp_srcloc_back(Rd, R1) ; R1 = R )
    ;   Ra = [0'>, 0'-|Rb] -> cpp_srcloc_blanks(Rb, Rc), ( cpp_srcloc_operand(Rc, Rd) -> cpp_srcloc_back(Rd, R1) ; R1 = R )
    ;   R1 = R ).
cpp_srcloc_blanks([C|Cs], R) :- ( C =:= 0'  ; C =:= 9 ), !, cpp_srcloc_blanks(Cs, R).
cpp_srcloc_blanks(R, R).
%% one operand, read backward: a name (a template-id's `<...>' before it), a balanced `(...)' or `[...]' and what precedes it
cpp_srcloc_operand([C|Cs], R) :- ( C =:= 0') ; C =:= 0'] ; C =:= 0'> ), !, ( C =:= 0') -> O = 0'( ; C =:= 0'] -> O = 0'[ ; O = 0'< ), cpp_srcloc_close(Cs, C, O, 1, R0),
    ( cpp_srcloc_blanks(R0, R1), cpp_srcloc_operand(R1, R2) -> R = R2 ; R = R0 ).
cpp_srcloc_operand([C|Cs], R) :- cpp_srcloc_idc(C), cpp_srcloc_ident(Cs, R).
cpp_srcloc_ident([C|Cs], R) :- cpp_srcloc_idc(C), !, cpp_srcloc_ident(Cs, R).
cpp_srcloc_ident(R, R).
cpp_srcloc_close([], _, _, _, []).
cpp_srcloc_close([C|Cs], Cl, O, D, R) :- ( C =:= O -> D1 is D - 1, ( D1 =:= 0 -> R = Cs ; cpp_srcloc_close(Cs, Cl, O, D1, R) ) ; C =:= Cl -> D1 is D + 1, cpp_srcloc_close(Cs, Cl, O, D1, R) ; cpp_srcloc_close(Cs, Cl, O, D, R) ).
%% a line of a file, each file read once
cpp_src_line(File, L, Text) :- ( nb_current('$cpp_srcf', Fs) -> true ; Fs = [] ), ( nth1(I, Fs, F), F == File -> true ; append(Fs, [File], Fs1), nb_setval('$cpp_srcf', Fs1), length(Fs1, I), cpp_src_load(File, I) ),
    atomic_list_concat(['$cpp_srcl:', I, ':', L], K), nb_current(K, Text).
cpp_src_load(File, I) :- ( catch(pp_read_text(File, Cs), _, fail) -> atom_codes(A, Cs), atomic_list_concat(Ls, '\n', A), cpp_src_lines(Ls, I, 1) ; true ).
cpp_src_lines([], _, _).
cpp_src_lines([T|Ts], I, N) :- atomic_list_concat(['$cpp_srcl:', I, ':', N], K), nb_setval(K, T), N1 is N + 1, cpp_src_lines(Ts, I, N1).
