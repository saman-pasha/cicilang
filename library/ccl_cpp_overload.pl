%% ccl_cpp_overload.pl -- the candidates of a call and their ranking: the last resorts, the implicit copy and move
%% assignment, the abstract class, the object of a member call, promotions and conversions, aggregates, a member's
%% name and its default arguments. A part of the C++ desugaring that ccl_cpp.pl loads (0.223): its rules as they
%% stood there, in their order.

%% a method by its name and the ARGUMENTS: the overloads whose arity fits, the
%% one whose parameter types fit the arguments' best (cpp_pick/3); the base's
%% when the class has none
%% A CANDIDATE WHOSE ARGUMENT DOES NOT FIT IS TRIED LAST, after every template: libc++ writes
%% `explicit basic_string(const allocator_type &)' beside the constructor TEMPLATE that takes a `const char *', and
%% the plain one -- alone in fitting the ARITY -- won every `std::string s = "abc"', which came out empty. The
%% arity-only set is still the last resort, so nothing that resolved before resolves differently.
cpp_args_fit([], _) :- !.
cpp_args_fit(_, []) :- !.
cpp_args_fit([P|Ps], [A|As]) :- ( ( P = param(PT, _) ; P = param(PT, _, _) ) -> cpp_arg_fit(PT, A, S), S > 0 ; true ), cpp_args_fit(Ps, As).
%% a const reference to a scalar and an rvalue one are held to the value that they bind (1.6.214): `f(&i, 2)' over `f(const int &, int)' beside a base's `f(int *, int)' that a
%% using-declaration names was `no matching member function'
cpp_param_value(PT0, PT) :- cpp_param_ref(PT0, PT1), ( nb_getval('$cpp_in_lib', no), ( PT1 = ref(_, X) ; PT1 = rref(_, X) ), catch(ccl_resolve_type(X, RX), _, fail), ( RX = ptr(_, _) ; RX = base(_, _), \+ cpp_record_type(RX) ), ( PT1 = rref(_, _) -> true ; cpp_binds_rvalue(RX) ) -> PT = RX ; PT = PT1 ).
%% THE ARITY ALONE IS THE LAST RESORT, but never a CLASS-typed parameter for an argument of ANOTHER known class:
%% that is no conversion this compiler makes, and libc++'s copy constructor writes `__rep_(__str.__rep_)', whose
%% `__rep' argument took `__rep(__short)' by arity and stored a union into a byte.
%% ... the parameter read IN ITS OWN CLASS'S WORDS (cpp_param_ref, the door cpp_arg_fit uses since 0.66) and the
%% argument's class through a move and, where the raw form cannot tell, the desugared one. libc++'s union-class
%% writes `__rep(__short __r)' with its holder's nested names, which the INFERENCE cannot resolve, so the clash
%% went unseen and `__rep_(std::move(__str.__rep_))' took `__rep(__short)' by arity -- a union into a byte.
cpp_args_no_clash([], _) :- !.
cpp_args_no_clash(_, []) :- !.
cpp_args_no_clash([P|Ps], [A|As]) :-
    \+ ( ( P = param(PT0, _) ; P = param(PT0, _, _) ), cpp_nullptr_param(PT0), \+ cpp_null_arg(A) ),   % a `nullptr_t' parameter takes a null pointer constant or a `nullptr_t' value only
    \+ ( ( P = param(PT0, _) ; P = param(PT0, _, _) ), cpp_param_ref(PT0, PT1), ccl_unref(PT1, PT), cpp_class_of_type(PT, C), cpp_init_arg_class(A, AC), AC \== C, \+ cpp_derives(AC, C),   % a DERIVED class is no clash (0.112); a REFERENCE to a class too (0.115, [over.ics.ref]): read with its reference, the class was never found, and `iota_view<int, int>::__iterator''s hidden friend `operator-' took two filter iterators, so filter_view was a sized_range after `views::iota'
         ( \+ cpp_converting_ctor(C, A) ; nb_getval('$cpp_in_lib', no), cpp_copy_init_misfit(C, A) ), \+ cpp_conv_result(AC, PT, _) ),   % ... never two user conversions, the argument's own and the constructor's ([over.best.ics]/4; 1.6.114): `h(Tag{6})' over `void h(Plain)', `Plain(int)' and `Tag::operator int()'   % ... unless a CONVERTING CONSTRUCTOR bridges it, which cpp_copies_ then builds: `__reset_internal_buffer(__long)' is `__rep(__long)' -- or a CONVERSION OPERATOR of the argument's class (cpp_ref_args_)
    \+ ( ( P = param(PT0, _) ; P = param(PT0, _, _) ), cpp_param_ref(PT0, PT), \+ cpp_class_of_type(PT, _), ccl_resolve_type(PT, RT), ( ccl_is_arith(RT) ; RT = ptr(_, _) ),
         cpp_init_arg_class(A, AC), \+ cpp_method(AC, operator(conv(_)), [], _, _), \+ cpp_generic_takes(AC, PT) ),
    \+ ( ( P = param(PT0, _) ; P = param(PT0, _, _) ), cpp_scalar_param_plain_arg(PT0, A) ),   % ... nor for a PLAIN struct or union argument, which has no conversion at all (0.127): `requires(F &&f, P &p, char &c) { f(p, c); }' held for `bool operator()(char, char)'   % and NEVER A SCALAR PARAMETER FOR A CLASS ARGUMENT without a conversion operator: `__s = std::copy(...)' on an ostreambuf_iterator took its `operator=(char)' by 
    \+ ( ( P = param(PT0, _) ; P = param(PT0, _, _) ), cpp_param_value(PT0, PT), \+ cpp_null_to_pointer(PT, A), ccl_resolve_type(PT, RT), cpp_arg_type(A, AT), ccl_unref(AT, AT1), cpp_scalar_mismatch(RT, AT1) ),
    \+ ( ( P = param(PT0, _) ; P = param(PT0, _, _) ), cpp_param_ref(PT0, PT), cpp_param_takes_class(PT, C), cpp_arg_type(A, AT), AT \== unknown, ccl_unref(AT, AT1), \+ cpp_class_of_type(AT1, _),
         ( \+ cpp_converting_ctor(C, A) ; cpp_ctor_none(copy, C, [A]) ) ),   % (... nor one whose plain constructors none takes it, its templates explicit, 1.6.218)   % and NEVER A CLASS PARAMETER FOR A SCALAR ARGUMENT without a converting constructor: a program's friend `operator<<(ostream &, const P &)' took every `cout << x' the members were not exact for   % and NO POINTER FOR AN ARITHMETIC PARAMETER, nor the reverse (0.73's rule, here too): `__str.append(__first, __last)' took `append(const char *, size_type)' by arity, the pointer as the SIZE, and the library asked for a string the size of an address -- C++ takes the member template `append(_InputIterator, _InputIterator)'arity, and the struct was sign-extended to a byte
    cpp_args_no_clash(Ps, As).
cpp_method(C, M, Args, Name, Hops) :- cpp_ics_member(C, M, Args, V), !, cpp_ics_method(V, C, M, Args, Name), Hops = [].   % by the implicit conversion sequences, each type told (1.6.295)
cpp_method(C, M, Args, Name, Hops) :- nb_getval('$cpp_in_lib', no), atom(C), \+ cpp_lib_class(C), \+ catch('$cpp_mem_del'(C, M, _, _, _), _, fail), \+ catch(cpp_deleted_mt(C, M, _, _), _, fail), once(( cpp_listed_arg(Args) ; cpp_ell_members(C, M, Args) )), catch(cpp_member_lists(C, M, Args, V), _, fail), !, Hops = [],   % braced arguments ranked, as a free function's (1.6.249)
    ( V = word(W0, L, PN) -> cpp_param_note(PN, NW), ( W0 = with_notes(W1, Ns1) -> findall(n(P1, X1), ( member(n(P0, X1), Ns1), ( P0 == here -> P1 = in(C, L) ; P1 = P0 ) ), Ns0) ; W1 = W0, Ns0 = [] ), append(Ns0, [n(in(C, L), NW)], Ns), cpp_noted(W1, Ns, W), cpp_refuse_prog(W) ; V = best(c(plain, Ps))-Qs -> ( memberchk(static, Qs) -> Kd = function ; Kd = method ), cpp_ell_list_check(Ps, Args, Kd), cpp_mangle_q(C, M, Qs, Ps, Name), cpp_use_member(C, Name) ; V = best(_)-_ -> cpp_member_template_call(C, M, [], Args, Name) ; V = tie(Ts)-Qs -> cpp_lists_tied(member(C, M, Qs), C, Ts, Args) ; V = none-Qs, ( memberchk(static, Qs), \+ cpp_obj_expr_now(_) -> Obj = no ; Obj = yes ), cpp_refuse_nomember(C, M, Args, Obj) ).
cpp_method(C, M, Args, Name, Hops) :-
    cpp_class(C, cls(B, _, Ms, _, _, _)), length(Args, N),
    findall(Qs-Ps, ( member(method(_, Qs, _, M, Ps, _, _), Ms), cpp_arity_fits(Ps, N), \+ memberchk(deleted, Qs), cpp_const_viable(Qs), cpp_method_viable(C, Qs, Ps), \+ cpp_rev_barred(M, C, Ps, none, Args) ), Cands00), cpp_enif_mcands(Cands00, C, Args, Cands0),   % a member whose trailing requires-clause is unmet is no candidate, nor a non-const one on a const object
    cpp_deleted_member_check(C, M, Args, Cands0),   % ... and a deleted member that the arguments choose is refused (0.257)
   
    %% IN ITS OWN CLASS: a candidate's parameter type is written in the class's words and read at the CALL SITE,
    %% where the context is the caller's or none at all -- libc++ gives `operator+=' an overload taking
    %% `initializer_list<value_type>', and scoring it outside the class made an instance keyed by the free name
    %% `value_type'. The rule a member template's signature has had since 0.51, for the plain overloads too.
    (   nb_getval('$cpp_in_lib', no), atom(C), ( \+ cpp_lib_class(C) -> true ; cpp_op_of_rvalue(M, Args) ), Cands0 = [Q9-_|_], \+ ( member(_-P9, Cands0), \+ cpp_as_callee(C, cpp_cand_misfits(Args, P9)) )
    ->  (   once(catch('$cpp_mt'(C, M, _, _), _, fail)) -> ( atom(M) -> Only = no ; Only = optmpl )   % (an operator that no plain one takes is a template's or none, 1.6.277)
        ;   atom(M), \+ ( member(U9, Ms), nonvar(U9), functor(U9, using, _) ) -> ( Cands0 = [_], findall(x, member(method(_, _, _, M, _, _, _), Ms), [_]) -> Only = no ; Only = none(Q9) ) ; M = operator(Op9), nonvar(Op9), Op9 \= conv(_) -> Only = opnone ; Only = no )
    ;   Only = no ),   % each plain one misfits: a template's or none (1.6.249)
    (   Only == opnone -> fail
    ;   Only == optmpl -> cpp_member_template_call(C, M, [], Args, Name), Hops = []
    ;   Only = none(Q7) -> ( memberchk(static, Q7), \+ cpp_obj_expr_now(_) -> Obj = no ; Obj = yes ), cpp_refuse_nomember(C, M, Args, Obj)
    ;   cpp_as_callee(C, ( findall(Q-Ps, ( member(Q-Ps, Cands0), cpp_args_fit(Ps, Args) ), Fit1), cpp_fit_left(C, Args, Cands0, Fit1, Fit0), cpp_viable_mcands(M, Ms, N, Fit0, Args, [C1|Cs]), cpp_pick_q([C1|Cs], Args, Qs0-Ps0) )), \+ cpp_member_template_wins(C, M, [C1|Cs], Args, Qs0-Ps0)
    ->  cpp_member_va_ambiguous(C, M, [C1|Cs], Args, Qs0-Ps0), cpp_member_cv_ambiguous(C, M, [C1|Cs], Args, Qs0-Ps0), cpp_as_callee(C, cpp_member_exact_ranked(C, M, [C1|Cs], Args, Qs0-Ps0, Qs1-Ps1)), cpp_as_callee(C, cpp_member_rank_ambiguous(C, M, [C1|Cs], Args, Qs1-Ps1)),
        cpp_mangle_q(C, M, Qs1, Ps1, Name), Hops = [], cpp_use_member(C, Name)
    ;   cpp_member_template_call(C, M, [], Args, Name) -> Hops = []                              % a member template, deduced from the arguments
    ;   cpp_as_callee(C, ( findall(Q-Ps, ( member(Q-Ps, Cands0), cpp_args_no_clash(Ps, Args) ), Clash0), cpp_viable_mcands(M, Ms, N, Clash0, Args, [C1|Cs]), cpp_pick_q([C1|Cs], Args, Qs1-Ps1) )), cpp_member_va_ambiguous(C, M, [C1|Cs], Args, Qs1-Ps1), cpp_as_callee(C, cpp_member_rank_ambiguous(C, M, [C1|Cs], Args, Qs1-Ps1))   % THE ARITY ALONE IS THE LAST RESORT, after every template (0.63's rule, which cpp_ctor had and this road did not): basic_string's `compare(const _Tp &)' template takes a string_view, and the arity-only `compare(const basic_string &)' took it first and called itself
    ->  cpp_mangle_q(C, M, Qs1, Ps1, Name), Hops = [], cpp_use_member(C, Name)
    ;   cpp_as_callee(C, ( findall(Q-Ps, ( member(method(_, Q, _, M, Ps, true, _), Ms), length(Ps, Mx), Mx =< N ), [C1|Cs]), cpp_pick_q([C1|Cs], Args, Qs1-Ps1) ))   % AN ELLIPSIS IS C++'S WORST MATCH ([over.ics.ellipsis]), tried after every other overload and every template, which is how a detection's `static void __find_base(...)' answers where the template beside it deduces nothing -- the rule 0.47 gave a member TEMPLATE, for the plain overloads too
    ->  cpp_mangle_q(C, M, Qs1, Ps1, Name), Hops = [], cpp_use_member(C, Name)
    ;   cpp_hides_base(C, M) -> fail
    ;   cpp_dominating(C, M, D) -> cpp_method(D, M, Args, Name, Hops1), cpp_base_hops(C, D, Hops0), append(Hops0, Hops1, Hops)
    ;   cpp_hiding(C, M, cpp_base_method(C, B, M, Args, Name, Hops)) ).   % a primary virtual base moved first after the bases written after it (0.176; cpp_base_scope/2)
cpp_ics_ctor_go(best(p(Ps)), C, As, Name) :- cpp_ics_listed(ctor(C, direct), p(Ps), As), cpp_not_abstract(C), nb_setval('$cpp_copy_init', none), cpp_class(C, cls(_, _, Ms, _, _, _)), cpp_ctor_acc_ok(C, Ps), cpp_inherited_pick_check(C, Ms, Ps), cpp_list_ctor_narrow(C, Ps, As), cpp_mangle(C, C, Ps, Name), cpp_use_member(C, Name).
cpp_ics_ctor_go(best(t(H)), C, As, Name) :- cpp_not_abstract(C), ( nb_current('$cpp_copy_init', C) -> How = copy ; How = direct ), cpp_ctor_held(H, C, How, As, Name).
cpp_ics_ctor_go(ellist, _, _, _) :- cpp_refuse_prog(fault(['cannot pass initializer list to variadic constructor'])).
cpp_ics_ctor_go(amb(Id), C, As, _) :- cpp_tied_word(ctor(C, direct), As, W0), cpp_as_callee(C, cpp_ics_amb_said(ctor(C, direct), Id, As, W0, W)), cpp_refuse_prog(W).
cpp_ics_ctor_go(none, C, As, _) :- cpp_ctor_notes(call, C, As, Ns), cpp_noted(no_matching_ctor(C), Ns, W), cpp_refuse_prog(W).
cpp_ics_ctor_go(tie(Ws), C, As, _) :- ( nb_current('$cpp_copy_init', C) -> How = copy ; How = direct ), cpp_as_callee(C, cpp_ics_tied(ctor(C, How), Ws, As)).
cpp_ics_method(best(m(Qs, Ps)), C, M, As, Name) :- cpp_as_callee(C, cpp_ics_listed(member(C, M, Qs), m(Qs, Ps), As)), cpp_mangle_q(C, M, Qs, Ps, Name), cpp_use_member(C, Name).
cpp_ics_method(best(t(H)), C, M, As, Name) :- cpp_where(member(C, M), cpp_member_held(H, C, As, Name)).
cpp_ics_method(ellist, C, M, _, _) :- ( cpp_class(C, cls(_, _, Ms, _, _, _)), member(method(_, Qs, _, M, _, _, _), Ms), memberchk(static, Qs) -> K = function ; K = method ), cpp_refuse_prog(fault(['cannot pass initializer list to variadic ', K])).
cpp_ics_method(amb(Id), C, M, As, _) :- cpp_as_callee(C, cpp_ics_amb_said(member(C, M, []), Id, As, ambiguous_call(M), W)), cpp_refuse_prog(W).
cpp_ics_method(none, _, operator(_), _, _) :- !, fail.   % an operator's words are its site's (1.6.296): `no matching function for call to object of type 'V5''
cpp_ics_method(none, C, M, _, _) :- atom(M), cpp_obj_const_now(const), findall(Qs, cpp_class_method(C, M, Qs, _, _, _), [Qs1]), \+ memberchk(const, Qs1), \+ memberchk(static, Qs1), \+ memberchk(explicit_this(_, _), Qs1), \+ catch('$cpp_mt'(C, M, _, _), _, fail), !, cpp_const_this_refuse(M, C).   % (one function of the name, whose object a lambda has, 1.6.300)
cpp_ics_method(none, C, M, As, _) :- cpp_class(C, cls(_, _, Ms, _, _, _)), ( member(method(_, Qs, _, M, _, _, _), Ms), memberchk(static, Qs), \+ cpp_obj_expr_now(_) -> Obj = no ; Obj = yes ), ( cpp_obj_expr_now(O), cpp_obj_cat_now(Cat) -> nb_setval('$cpp_rc_obj', o(M, Cat, O)) ; true ), cpp_refuse_nomember(C, M, As, Obj).   % (its notes know the object's category)
cpp_ics_method(tie(Ws), C, M, As, _) :- ( member(w(m(Qs, _), _, _), Ws) -> true ; member(w(t(H), _, _), Ws), H = h(_, _, method(_, Qs, _, _, _, _, _), _, _) ), cpp_as_callee(C, cpp_ics_tied(member(C, M, Qs), Ws, As)).
%% ... AND A LIBRARY CLASS'S OPERATOR OVER A NUMBER'S VALUE (1.6.279): `std::cin >> 5' bound the 5 to a `bool &', the first of its count, with no word
cpp_op_of_rvalue(operator(Op), [A]) :- atom(Op), \+ memberchk(Op, ['()', '[]']), nonvar(A), A \= init(_), \+ cpp_arg_lvalue(A), catch(( cpp_arg_type(A, T0), T0 \== unknown, T0 \= ref(_, _), ccl_unref(T0, T1), ccl_resolve_type(T1, T) ), _, fail), ccl_is_arith(T).
cpp_base_method(C, B, M, Args, Name, Hops) :-
    (   B \== none, \+ '$cpp_vprim'(C, B), cpp_method(B, M, Args, Name, Hops1), cpp_base_hop(B, ['$base'|Hops1], Hops)
    ;   cpp_extra_method(C, M, Args, Name, Hops)
    ;   B \== none, '$cpp_vprim'(C, B), \+ '$cpp_vprim_ind'(C, B), cpp_method(B, M, Args, Name, Hops1), cpp_base_hop(B, ['$base'|Hops1], Hops) ), !.
%% ... the bases under a using-declaration of the name asked with nothing hidden: `using A::f;' of a class over D over A, whose own f hides A's
cpp_hiding(C, M, G) :- ( catch('$cpp_mused'(C, U), _, fail), U == M -> ( nb_current('$cpp_unhidden', H0) -> true ; H0 = none ), nb_setval('$cpp_unhidden', M),
    ( catch(G, E, ( nb_setval('$cpp_unhidden', H0), throw(E) )) -> nb_setval('$cpp_unhidden', H0) ; nb_setval('$cpp_unhidden', H0), fail ) ; call(G) ).
%% A MEMBER FUNCTION OF A CLASS HIDES EACH OF ITS NAME IN THE CLASS'S BASES (1.6.214; [class.member.lookup]/4): `d.f(1, 2)' over `struct D : A { int f(int); }' and A's `f(int, int)', `d.g(1)'
%% over `g(const char *)' and A's `g(int)', and a const D's `c.m(1)' over `int m(int)' and A's `m(int) const' called A's, with no word in every version. A using-declaration of the name joins the two
cpp_method_hides(C, M) :- nb_getval('$cpp_in_lib', no), ( atom(M) -> true ; M = operator(Op), Op \== '=', \+ Op = conv(_) ), \+ cpp_lib_class(C), cpp_class(C, cls(_, _, Ms, _, _, _)),
    ( member(method(_, _, _, M1, _, _, _), Ms), M1 == M -> true ; catch('$cpp_mt'(C, M2, _, _), _, fail), M2 == M ), \+ ( catch('$cpp_mused'(C, U), _, fail), U == M ), \+ ( nb_current('$cpp_unhidden', H), H == M ), !.
%% A CLASS'S OWN MEMBER OF THE NAME HIDES ITS BASES' (1.6.214; [class.member.lookup]/4): `a.f(3)' over `struct B { int f(int); }; struct A : B { int f(); };' called B's f, where clang++ has A's alone; a
%% using-declaration of the class brings the base's
cpp_hides_base(C, operator('=')) :- nb_getval('$cpp_in_lib', no), atom(C), \+ cpp_lib_class(C), \+ ( catch('$cpp_cls_use'(C, U), _, fail), ( U == any ; U == operator('=') ) ), !.   % the implicit ones hide a base's
cpp_hides_base(C, M) :- nb_getval('$cpp_in_lib', no), atom(M), atom(C), \+ cpp_lib_class(C), catch('$cpp_acc'(C, M, _), _, fail), \+ ( catch('$cpp_cls_use'(C, U), _, fail), ( U == any ; U == M ) ), \+ ( nb_current('$cpp_unhidden', H), H == M ), !.
cpp_hides_base(C, M) :- cpp_method_hides(C, M).
%% ... a call of a base's member that no argument, count or object fits, asked of the base's part of the object; its words name the object's class
cpp_home_call(Ctx, C, D, X, M, As, E0) :- ( cpp_obj_const(X, const) -> Q = [const] ; Q = [] ), Y0 = deref(cast(ptr([], base(Q, [typedef(D)])), addr(X))), ( cpp_obj_cat(X, rvalue) -> Y = move(Y0) ; Y = Y0 ), catch(cpp_call_member_(Ctx, Y, M, As, E0), E, true), ( var(E) -> true ; E = error(not_lowered(W), Wh), nonvar(W), ( W = const_this(M, D) ; W = const_this_as(M, _) ) -> throw(error(not_lowered(const_this(M, C)), Wh)) ; throw(E) ).
%% A MEMBER FUNCTION OF A VIRTUAL BASE THAT ANOTHER BASE HIDES ([class.member.lookup]/6; 1.6.214): `o.cost()' of `struct Bot : Mid, Oth' over a virtual Base, whose `cost' Oth declares
%% again, was the Base's, found down the first base, with its default arguments and with no word: the class whose declaration hides every other one's is looked in
cpp_dominating(C, M, D) :- nb_getval('$cpp_in_lib', no), \+ \+ '$cpp_vbase'(_), \+ cpp_lib_class(C), catch(cpp_vbases_of(C, Vs), _, fail), Vs = [_|_], \+ cpp_declares_name(C, M),
    findall(X, ( cpp_conv_base(C, X), cpp_declares_name(X, M) ), Xs0), sort(Xs0, Xs), Xs = [_, _|_], member(D, Xs), \+ ( member(E, Xs), E \== D, \+ cpp_derives(D, E) ), member(F, Xs), F \== D, memberchk(F, Vs), !.
cpp_declares_name(C, M) :- cpp_class_method(C, M, _, _, _, _), !.
cpp_declares_name(C, M) :- catch('$cpp_mt'(C, M, _, _), _, fail), !.
cpp_declares_name(C, M) :- atom(M), '$cpp_ctype'(C, M, _), !.
cpp_declares_name(C, M) :- atom(M), cpp_class_l(C, cls(_, Data, Ss, _, _)), ( memberchk(member(_, M, _), Data) ; memberchk(M-_, Ss) ), !.
cpp_declares_name(C, M) :- atom(M), cpp_class(C, cls(_, _, Ms, _, _, _)), member(X, Ms), nonvar(X), X = nested(base(_, [E])), nonvar(E), E =.. [K, _, Es], memberchk(K, [enum]), is_list(Es), memberchk(enumerator(M, _), Es), !.
%% A MEMBER TEMPLATE THAT TAKES THE ARGUMENTS WINS OVER THE PLAIN MEMBERS THAT CONVERT ONE (1.6.196; [over.match.best]/2.1, /2.4), as a free function's does (cpp_call/4): `s.m('x')' of `template <class T>
%% int m(T)' beside `int m(int)' called the second. The program's own class's; a plain member that takes them exactly stands before every template
%% ... AND THE TWO SETS ARE RANKED AS ONE (1.6.219), as a free function's are (cpp_set_ranked/3): `s.m(n, 1.f)' of `int m(N, int)' beside `template <class T> int m(T, double)'
%% is the template's, and `s.f(m, 1)' of `int f(N, int)' beside `f(T, char)', each better at an argument, was the plain one's with no word
%% ... and of the program's class that the library calls (1.6.294): `std::invoke(F{}, std::string("x"))' and std::visit over `int operator()(const C &) const' beside `template <class T> int operator()(T &&) const' called the first
cpp_member_template_wins(C, M, Cands, Args, K) :- nb_getval('$cpp_in_lib', yes), atom(C), \+ cpp_lib_class(C), Args \== [], catch('$cpp_mt'(C, M, _, _), _, fail), !, cpp_as_lib(no, cpp_member_template_wins(C, M, Cands, Args, K)).
cpp_member_template_wins(C, M, _, Args, Q0-P0) :- nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), Args \== [], findall(X, ( catch('$cpp_mt'(C, M, TPs, Mem), _, fail), X = TPs-Mem ), Ts), Ts \== [],
    cpp_member_holding(Ts, C, [], Args, Hs), Hs \== [], cpp_ics_left(Hs, Args, Hs2), cpp_most_special_member(C, Hs2, H), H = h(_, _, method(L, QT, _, _, _, _, _), _, _),
    cpp_class_cmps(C, P0, H, Args, Rs0), ( memberchk(static, Q0) -> Rs = Rs0 ; memberchk(static, QT) -> Rs = Rs0 ; cpp_cv_set(Q0, S0), cpp_cv_set(QT, S1), ( S0 == S1 -> Rs = Rs0 ; subtract(S0, S1, []) -> Rs = [better|Rs0] ; subtract(S1, S0, []) -> Rs = [worse|Rs0] ) ), !,
    memberchk(worse, Rs), ( memberchk(better, Rs) -> cpp_class_tied(member(C, M, Q0), C, L, P0, H, Args) ; true ).
cpp_member_template_wins(C, M, Cands, Args, _) :- nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), Args \== [], catch('$cpp_mt'(C, M, _, _), _, fail), \+ ( member(_-P, Cands), cpp_as_callee(C, cpp_exact_params(P, Args)) ),
    findall(X, ( '$cpp_mt'(C, M, TPs, Mem), X = TPs-Mem, \+ cpp_variadic_member(X) ), Ts), cpp_member_holding(Ts, C, [], Args, Hs), member(h(_, _, _, _, 0-0), Hs), !.
%% ... a plain member's parameters and a held template's, argument by argument, in their class's words
cpp_class_cmps(C, P0, H, Args, Rs) :- cpp_tie_fn(H, h(_, _, F, B, _)), cpp_tie_ps(F, Qs0), cpp_as_callee(C, ( cpp_subst(Qs0, B, Qs), cpp_set_cmps(P0, Qs, Args, Rs) )).
cpp_class_tied(Who, C, LT, P0, H, Args) :- cpp_tmpl_with(H, BS), ( Who = ctor(_, _) -> Wd = constructor ; Wd = function ), NT = n(in(C, LT), ['candidate ', Wd, ' [with ', BS, ']']), cpp_params_key(P0, K0), cpp_class(C, cls(_, _, Ms, _, _, _)),
    ( member(X, Ms), ( Who = member(_, M, _) -> X = method(L, _, _, M, P, _, _) ; X = ctor(L, _, P, _, _) ), integer(L), L > 0, cpp_params_key(P, K0) -> true ; L = 0 ), NP = n(in(C, L), ['candidate ', Wd]),
    ( cpp_tied_static(Who) -> Ns = [NP, NT] ; cpp_as_callee(C, cpp_tied_two(P0, H, Args, L-NP, LT-NT, Ns)) ), cpp_tied_word(Who, Args, W0), cpp_noted(W0, Ns, W), cpp_refuse_prog(W).
%% a static member's call that names no object: its notes stand by their lines, a plain one's first
cpp_tied_static(member(_, _, Qs)) :- memberchk(static, Qs), \+ cpp_obj_expr_now(_).
%% ... the two notes in clang's order, by the conversions' ranks and then by their lines
cpp_tied_two(P0, H, Args, X, Y, [N1, N2]) :- cpp_tie_fn(H, h(_, _, F, B, _)), cpp_tie_ps(F, Qs0), cpp_subst(Qs0, B, Qs), cpp_tied_ranks(P0, Args, R0), cpp_tied_ranks(Qs, Args, R1), msort([R0-X, R1-Y], [_-(_-N1), _-(_-N2)]).
%% a member with an ellipsis and its plain twin both among the candidates that a call fits: no conversion of an argument tells
%% them apart, and clang++ says `call to member function 'm' is ambiguous' (1.6.38, cpp_mark_va_twins/2)
cpp_member_va_ambiguous(C, M, Cands, Args, Qs1-Ps1) :- cpp_params_key(Ps1, K), member(Q2-P2, Cands), cpp_params_key(P2, K),
    ( memberchk(ellipsis_twin, Qs1) -> \+ memberchk(ellipsis_twin, Q2) ; memberchk(ellipsis_twin, Q2) ), !, cpp_refuse_tied(member(C, M, Qs1), [Ps1], Args).
cpp_member_va_ambiguous(_, _, _, _, _).
%% ... AND TWO MEMBERS OF ONE PARAMETER LIST WHOSE QUALIFIERS NEITHER HOLDS THE OTHER'S (1.6.155; [over.ics.rank]/3.2.6, the
%% implicit object parameter): `int f() const; int f() volatile;' over a plain object binds each by a qualification that the
%% other's is not a part of, and clang++ says `call to member function 'f' is ambiguous'; the const one was called. The
%% program's own class
cpp_member_cv_ambiguous(C, M, Cands, Args, Q1-P1) :- nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), \+ memberchk(static, Q1), cpp_params_key(P1, K),
    cpp_cv_set(Q1, S1), member(Q2-P2, Cands), \+ memberchk(static, Q2), cpp_params_key(P2, K), cpp_cv_set(Q2, S2),
    \+ subtract(S1, S2, []), \+ subtract(S2, S1, []), !, cpp_refuse_tied(member(C, M, Q1), [P1], Args).
cpp_member_cv_ambiguous(_, _, _, _, _).
cpp_cv_set(Qs, S) :- findall(W, ( member(W, [const, volatile]), memberchk(W, Qs) ), S).
%% ... AND A MEMBER THAT AN ARGUMENT MISFITS IS NO CANDIDATE WHERE AN ELLIPSIS MEMBER OF THE NAME TAKES THE CALL, or where
%% another candidate is left (1.6.53, cpp_viable_cands/3): `s.m(a)' of `m(double &)' beside `m(...)' over an `int a' took the
%% first, and 1.6.51's rule refused it, `no matching member function for call to 'm'', where clang++ takes the ellipsis. Where
%% no other candidate is there, the set is as it was, for 1.6.51's words. The program's code alone. A MEMBER TEMPLATE OF THE NAME
%% IS ANOTHER CANDIDATE TOO (1.6.64): `o.g(&l)' over a `long' of `template <class T> int g(T *)' beside `int g(int *)' called
%% the second with the long's address, where clang++ deduces the template
cpp_viable_mcands(M, Ms, N, Cs, Args, Vs) :-
    (   nb_getval('$cpp_in_lib', no), exclude(cpp_qcand_misfits(Args), Cs, Vs0),
        ( Vs0 \== [] -> true ; member(method(_, _, _, M, Ps, true, _), Ms), length(Ps, Mx), Mx =< N -> true ; member(template(_, _, TM), Ms), cpp_mt_named(TM, M) )
    ->  Vs = Vs0
    ;   Vs = Cs ).
cpp_qcand_misfits(Args, _-Ps) :- catch(cpp_int_ptr_misfit(Ps, Args), _, fail).
cpp_mt_named(method(_, _, _, M, _, _, _), M) :- !.
cpp_mt_named(template(_, _, X), M) :- cpp_mt_named(X, M).
%% ... AND OF THE PROGRAM'S OWN CLASS'S MEMBERS OF ONE QUALIFICATION THAT TAKE THE ARGUMENTS EXACTLY, THE BEST BY
%% [over.ics.rank]/3.2 OR NONE (1.6.52, cpp_exact_ranked/4): `s.m(a)' beside `int m(int)' and `int m(int &)' took the first,
%% where clang++ says `call to member function 'm' is ambiguous' (`call to 'm' is ambiguous' of a static one), and `m(const
%% int &)' declared before `m(int &)' took an `int' by the first
cpp_member_exact_ranked(C, M, Cands, Args, Q0-P0, Best) :- nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), length(Args, N),
    \+ memberchk(ellipsis_twin, Q0), cpp_mq(Q0, MQ0),
    findall(K-(Q-P), ( member(Q-P, Cands), \+ memberchk(ellipsis_twin, Q), cpp_mq(Q, MQ0), length(P, N), cpp_exact_params(P, Args), cpp_params_key(P, K) ), KQs0),
    cpp_mexact_keyed(KQs0, [], KQs), KQs = [_, _|_], memberchk(_-(Q0-P0), KQs), !,
    (   member(_-(QX-X), KQs), forall(( member(_-(_-Y), KQs), Y \== X ), cpp_exact_better(X, Y, Args)) -> Best = QX-X
    ;   findall(Z, member(_-(_-Z), KQs), Zs), cpp_refuse_tied(member(C, M, Q0), Zs, Args) ).
%% ... and one that takes them exactly is better than any that converts one (1.6.196): `s.a(buf)' of `a(const char *)' beside `a(char *)' over a char array took the first declared
cpp_member_exact_ranked(C, _, Cands, Args, Q0-P0, Q1-P1) :- nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), Cands = [_, _|_], length(Args, N), \+ cpp_exact_params(P0, Args), cpp_mq(Q0, MQ0),
    findall(Q-P, ( member(Q-P, Cands), \+ memberchk(ellipsis_twin, Q), cpp_mq(Q, MQ0), length(P, N), cpp_exact_params(P, Args) ), [Q1-P1]), !.
cpp_member_exact_ranked(_, _, _, _, Best, Best).
%% ... AND OF THE PROGRAM'S OWN CLASS'S MEMBERS OF ONE QUALIFICATION WHOSE ARITHMETIC CONVERSIONS OF AN ARGUMENT ARE OF ONE RANK,
%% NONE (1.6.61, cpp_rank_ambiguous/4): `o.m(3)' of `m(long)' beside `m(unsigned long)' took the first declared
cpp_member_rank_ambiguous(C, M, Cands, Args, Q0-P0) :- nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), \+ memberchk(ellipsis_twin, Q0), cpp_mq(Q0, MQ0), cpp_params_key(P0, K0),
    member(Q-P, Cands), \+ memberchk(ellipsis_twin, Q), cpp_mq(Q, MQ0), cpp_params_key(P, K1), K1 \== K0, cpp_arith_cmps(P0, P, Args, Rs), \+ ( \+ memberchk(worse, Rs), memberchk(better, Rs) ), !,
    findall(Z, member(_-Z, Cands), Zs), cpp_refuse_tied(member(C, M, Q0), Zs, Args).
%% ... AND OF TWO QUALIFICATIONS, ONE BETTER FOR THE OBJECT AND THE OTHER AT AN ARGUMENT (1.6.214; [over.match.best]/2, [over.ics.rank]/3.2.6): `s.f(1L)' of `f(int)' beside `f(long) const'
%% over an S that is not const took the const one, where clang++ says `call to member function 'f' is ambiguous'
cpp_member_rank_ambiguous(C, M, Cands, Args, Q0-P0) :- nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), \+ memberchk(static, Q0),
    findall(P, ( member(Q-P, Cands), \+ memberchk(static, Q), cpp_member_cross(Q0-P0, Q-P, Args) ), Ts), Ts \== [], !, cpp_refuse_tied(member(C, M, Q0), these([P0|Ts]), Args).
cpp_member_rank_ambiguous(_, _, _, _, _).
cpp_member_cross(Q0-P0, Q-P, Args) :- cpp_cv_set(Q0, S0), cpp_cv_set(Q, S), S \== S0, ( subtract(S0, S, []) -> O = better ; subtract(S, S0, []), O = worse ), cpp_params_key(P0, K0), cpp_params_key(P, K), K \== K0,
    cpp_arith_cmps(P0, P, Args, Rs), \+ ( \+ memberchk(worse, [O|Rs]), memberchk(better, [O|Rs]) ).
cpp_mq(Q, MQ) :- findall(X, ( member(X, Q), ( X == const ; X == 'volatile' ; X == 'static' ; X = refq(_) ) ), MQ0), msort(MQ0, MQ).
cpp_mexact_keyed([], Ks, Ks).
cpp_mexact_keyed([K-QP|Cs], Ks0, Ks) :- ( memberchk(K-_, Ks0) -> Ks1 = Ks0 ; append(Ks0, [K-QP], Ks1) ), cpp_mexact_keyed(Cs, Ks1, Ks).
%% A DELETED MEMBER THAT THE ARGUMENTS CHOOSE IS REFUSED (0.257; [dcl.fct.def.delete]/2, [over.match]/2): the class's record drops a
%% member `= delete' (cpp_norm_members_/3), so a call chose among the others -- `s.f(1)' over `void f(int) = delete; int f(long)'
%% called f(long) and ran. Its deleted members of the name, noted with the class ('$cpp_mem_del'), are ranked beside the
%% candidates, and a call that one wins is refused in clang's words: a member function's, a static one's as a function's, an
%% operator's. Asked in the program's own code alone, as a free function's is (cpp_deleted_call/3)
cpp_deleted_member_check(C, M, Args, Cands0) :-
    (   nb_getval('$cpp_in_lib', no), ( '$cpp_mem_del'(C, M, _, _, _) ; cpp_deleted_mt(C, M, _, _) ), !, cpp_deleted_members(C, M, Args, Ds), Ds \== [],
        findall(Qs-Ps, member(Qs-Ps-_, Ds), DCands), append(Cands0, DCands, All),
        cpp_as_callee(C, ( findall(Q-Ps, ( member(Q-Ps, All), cpp_args_fit(Ps, Args) ), [C1|Cs]), cpp_pick_q([C1|Cs], Args, Qs1-Ps1) )),
        \+ memberchk(Qs1-Ps1, Cands0), memberchk(Qs1-Ps1-Why, Ds)   % a live member of the chosen signature is the non-template a tie prefers
    ->  (   M = operator(conv(CT0)) -> cpp_conv_del_refuse(C, CT0)
        ;   M \= operator(_), cpp_member_deleted_alone(C, M) -> cpp_del_mark(use, C, M, Ps1), cpp_refuse_stmt(deleted_use)   % ... THE ONE DECLARATION OF ITS NAME, which clang++ names alone, no overload resolved: `attempt to use a deleted function' (1.6.55)
        ;   ( M = operator(Op) -> Kind = operator(Op) ; memberchk(static, Qs1) -> Kind = function ; Kind = member ), cpp_del_chosen(Kind, C, M, Ps1, Args), cpp_refuse_stmt(deleted_call(Kind, M, Why)) )
    ;   true ).
cpp_conv_del_refuse(C, CT0) :- cpp_conv_ct(C, CT0, CT), dr_class_spelled(C, CS), ir_type_aka(CT, S), ( catch('$cpp_del_line'(C, operator(conv(CT0)), _, L), _, fail) -> true ; L = 0 ), cpp_refuse_stmt(with_notes(fault(['conversion function from \'', CS, '\' to \'', S, '\' invokes a deleted function']), [n(in(C, L), ['\'operator ', S, '\' has been explicitly marked deleted here'])])).   % (1.6.284)
cpp_member_deleted_alone(C, M) :- findall(x, '$cpp_mem_del'(C, M, _, _, _), [_]), \+ catch('$cpp_mt'(C, M, _, _), _, fail),
    cpp_class(C, cls(_, _, Ms, _, _, _)), \+ ( member(method(_, Q, _, M, _, _, _), Ms), \+ memberchk(deleted, Q) ).
%% the deleted members of the name that take so many arguments, `Qs-Ps-Why': the plain ones the record dropped, and ITS DELETED MEMBER
%% TEMPLATES' INSTANCES, each deduced from the arguments and its parameters substituted (0.258) -- after the live ones in the ranking,
%% so that a non-template ties first ([over.match.best]/2.4): `s.f(1.5)' over `template <class T> void f(T) = delete; void f(int)'
%% chooses the template's f<double>, an exact match, and is refused
cpp_deleted_members(C, M, Args, Ds) :- length(Args, N),
    findall(Qs-Ps-Why, ( '$cpp_mem_del'(C, M, Qs, Ps, Why), cpp_arity_fits(Ps, N), cpp_const_viable(Qs) ), Ds1),
    findall(Qs1-Ps1-Why, ( cpp_deleted_mt(C, M, TPs, Mem), Mem = method(_, Qs, _, _, Ps, _, '$deleted'(Why)), cpp_arity_fits(Ps, N), cpp_const_viable(Qs),
                           cpp_member_holding([TPs-Mem], C, [], Args, [h(_, _, _, B, _)]), cpp_subst(fn(Qs, Ps), B, fn(Qs1, Ps1)) ), Ds2),
    append(Ds1, Ds2, Ds).
%% ... the notes of the one chosen, a template's with its arguments
cpp_del_chosen(K, C, M, Ps1, As) :- \+ ( '$cpp_mem_del'(C, M, _, Ps, _), Ps =@= Ps1 ), cpp_deleted_mt(C, M, TPs, Mem), Mem = method(L, _, _, _, Ps0, _, Body), cpp_member_holding([TPs-Mem], C, [], As, [h(_, _, _, B, _)]), cpp_subst(Ps0, B, Ps2), Ps2 =@= Ps1, !, cpp_del_mtmpl(Body, K, C, M, L, TPs, B, As).
cpp_del_chosen(K, C, M, Ps, As) :- cpp_del_member(K, C, M, Ps, As).
cpp_deleted_mt(C, M, TPs, Mem) :- catch('$cpp_mt'(C, M, TPs, Mem), _, fail), Mem = method(_, _, _, _, _, _, B), nonvar(B), B = '$deleted'(_).
%% ... AND A CONSTRUCTOR (0.257): a constructor declared deleted that the arguments choose, `S s(42)' over `S(int) = delete; S(long)';
%% and the copy of an lvalue of the class whose copy constructor is deleted, `S b = a' -- declared so, it was dropped from the
%% record and the class's own value took the implicit memberwise copy; implicitly so ([class.copy.ctor]/6, /10: the class
%% declares a move constructor or a move assignment, or a part does not copy; cpp_special_there/2, the traits' rule), the
%% same; and DEFAULTED where a part does not copy ([class.copy.ctor]/10: defined as deleted; `DefCopy(const DefCopy &) = default'
%% over a std::unique_ptr member, clang's "call to implicitly-deleted copy constructor"). A prvalue of the class copies nothing
%% ([dcl.init]/17.6.1), a base sub-object's construction is its class's, and a defaulted copy's own body asks nothing of its parts
%% (cpp_memberwise_making/1)
cpp_deleted_ctor_check(C, Args) :-
    (   cpp_deleted_asked(C), \+ nb_current('$cpp_base_ctor', yes), \+ nb_current('$cpp_memberwise', yes) -> true ; fail ), !,
    (   \+ cpp_class_prvalue_arg(C, Args), '$cpp_mem_del'(C, '$ctor', _, _, _), cpp_class(C, cls(_, _, Ms, _, _, _)), length(Args, N),
        findall(Qs-Ps-Why, ( '$cpp_mem_del'(C, '$ctor', Qs, Ps, Why), cpp_arity_fits(Ps, N) ), Ds), Ds \== [],
        findall(Qs-Ps, ( member(ctor(_, Qs, Ps, _, _), Ms), cpp_arity_fits(Ps, N), cpp_method_viable(C, Qs, Ps) ), Live),
        findall(Qs-Ps, member(Qs-Ps-_, Ds), DCands), append(Live, DCands, All),
        cpp_as_callee(C, ( findall(Q-Ps, ( member(Q-Ps, All), cpp_args_fit(Ps, Args) ), [C1|Cs]), cpp_pick_q([C1|Cs], Args, Qs1-Ps1) )),
        memberchk(Qs1-Ps1-Why, Ds)
    ->  ( nb_current('$cpp_copy_init', C0), C0 == C, Args = [A1], \+ cpp_class_of_type_of(A1, C), cpp_arg_words(A1, AS) -> dr_class_spelled(C, CS), nb_setval('$ir_fail_note', gone([del(C, ctor)])), cpp_refuse_prog(fault(['conversion function from \'', AS, '\' to \'', CS, '\' invokes a deleted function'])) ; true ),   % a conversion's (1.6.214)
        cpp_del_mark(ctor, C, '$ctor', Ps1), cpp_refuse_prog(deleted_call(ctor, C, Why))
    ;   Args = [E0], cpp_own_value(E0, C, lvalue), \+ ( cpp_sdecl(C, copy_ctor, B0), B0 \== default ), \+ cpp_special_there(C, copy)
    ->  cpp_gone_note(implicit_copy, copy, C, C), cpp_refuse_prog(deleted_call(implicit_copy, C, none))
    ;   Args = [E0], \+ cpp_class_prvalue_arg(C, Args), cpp_own_value(E0, C, rvalue), \+ cpp_special_there(C, move), cpp_move_kind(C, MK), MK \== deleted,
        \+ ( cpp_sdecl(C, copy_ctor, B1), B1 \== default )
    ->  cpp_gone_note(implicit_copy, copy, C, C), cpp_refuse_prog(deleted_call(implicit_copy, C, none))   % ... AND AN XVALUE WHOSE MOVE IS NO CANDIDATE (0.258; [over.match.funcs]/8: a defaulted move defined as deleted is none), so that the copy it falls to is implicitly deleted: `S b = std::move(a)' over a member whose move is deleted -- the record dropped both, and the safe part refused a move of a non-owner, or the class's bytes were copied
    ;   true ).
cpp_deleted_ctor_check(_, _).
%% THE DEFAULT CONSTRUCTOR THAT AN OBJECT OF THE PROGRAM'S CLASS IS DEFAULT- OR VALUE-INITIALIZED BY (1.6.55; [dcl.init]/7, /9,
%% [class.default.ctor]/1, /2, [dcl.fct.def.delete]/2): the record drops a constructor `= delete' and keeps `= default' as the
%% implicit one, and a class whose record holds no constructor was built as C builds a struct -- `X x;' over `X() = delete'
%% ran, as did `Y y;' over a member of such a class, of a class with no default constructor, a reference or a const scalar
%% member with no initializer. F is the fault: `deleted(Why)', a deleted constructor that takes no argument where no live one
%% does; `none', a class that declares a constructor and none takes no argument; `implicit(W)', a class that declares none,
%% or `C() = default', whose default constructor is defined as deleted, W the part that deletes it (cpp_default_gone/2). Asked
%% of the program's classes alone, never a union or a closure: a library class's part is taken as it was
cpp_default_fault(C, none) :- cpp_closure_bare(C), !.
cpp_default_fault(C, F) :- atom(C), \+ cpp_lib_class(C), \+ '$cpp_union'(C), \+ cpp_closure_class(C), catch(cpp_default_fault_(C, F), error(not_lowered(_), _), fail), !.
cpp_default_fault(C, implicit(variant)) :- atom(C), '$cpp_union'(C), \+ cpp_lib_class(C), ( '$cpp_default_ctor'(C) -> true ; \+ '$cpp_udecl_ctor'(C) ),   % ... AND A UNION'S OF THE PROGRAM (1.6.62), its variant members by their rules
    catch(( cpp_class(C, cls(_, Data, _, _, Defaults, _)), findall(default_init(N, I), member(N-I, Defaults), Ds), append(Data, Ds, Ms), cpp_union_default_gone(Ms) ), error(not_lowered(_), _), fail), !.
cpp_default_fault_(C, F) :-
    (   '$cpp_default_ctor'(C) -> cpp_default_gone(C, W), F = implicit(W)
    ;   cpp_default_live(C) -> fail
    ;   '$cpp_mem_del'(C, '$ctor', _, Ps, Why), cpp_arity_fits(Ps, 0) -> F = deleted(Why)
    ;   '$cpp_udecl_ctor'(C), cpp_own_ctor_declared(C) -> \+ cpp_inherited_default(C), F = none   % ... an inherited one that may take no argument is the call's (1.6.66)
    ;   cpp_default_gone(C, W), F = implicit(W) ).
%% a constructor that the class declares, its own and no inherited one (1.6.65, cpp_mark_inherited/3)
cpp_own_ctor_declared(C) :- cpp_class(C, cls(_, _, Ms, _, _, _)), member(ctor(_, Qs, _, I, _), Ms), I \= memberwise(_, _), \+ memberchk(inherited, Qs), !.
cpp_own_ctor_declared(C) :- '$cpp_mt'(C, ctor, _, ctor(_, Qs, _, _, _)), \+ memberchk(inherited, Qs), !.
cpp_own_ctor_declared(C) :- ( '$cpp_dctor'(C, _) ; '$cpp_sdecl'(C, ctor, _, _) ), !.   % one that the record drops, deleted, or keeps as the implicit one, defaulted (cpp_note_specials/2)
%% AN INHERITED CONSTRUCTOR THAT MAY TAKE NO ARGUMENT DEFAULT-CONSTRUCTS A CLASS THAT DECLARES ITS OWN (1.6.66; [namespace.udecl]/16,
%% [over.match.ctor], [over.match.best]/2.7): the class has no implicit default constructor then, and the inherited one is the only
%% candidate -- `D d;' over `using B::B;', `B(int = 4)' and `D(double)' was refused, `no matching constructor for initialization of
%% 'D''. Where the class declares none, its implicit one is the better candidate, a constructor of its own (1.6.65)
cpp_inherited_default(C) :- cpp_class(C, cls(_, _, Ms, _, _, _)), member(ctor(_, Qs, Ps, I, _), Ms), memberchk(inherited, Qs), I \= memberwise(_, _), cpp_params_no_args(Ps), !.
%% a live constructor of the class that may take no argument, written in it or a template -- a template's pack among what takes none
cpp_default_live(C) :- '$cpp_udecl_ctor'(C), cpp_class(C, cls(_, _, Ms, _, _, _)), member(ctor(_, Qs, Ps, I, _), Ms), I \= memberwise(_, _), \+ memberchk(inherited, Qs), cpp_params_no_args(Ps), !.
cpp_default_live(C) :- '$cpp_mt'(C, ctor, _, ctor(_, _, Ps, _, _)), cpp_params_no_args(Ps), !.
%% THE PART THAT DELETES AN IMPLICIT OR DEFAULTED DEFAULT CONSTRUCTOR ([class.default.ctor]/2): a base whose default constructor or
%% destructor is not there, `base(B)'; a data member with no default member initializer of reference type, `ref(N)', of a const
%% type that is not const-default-constructible, `const(N)' (cpp_const_constructible/1, 1.6.50), or of a class -- or an array of
%% one -- whose default constructor is not there, `member(N)'; and a data member of a class whose destructor is not there,
%% `member(N)' too. A union's own rules, its variant members', are not asked here: no union is
cpp_default_gone(C, W) :- cpp_class(C, cls(_, Data, _, _, Defaults, _)),
    (   cpp_direct_bases(C, Bs), member(B, Bs), atom(B), \+ cpp_abstract_vbase(C, B), ( cpp_default_fault(B, _) -> true ; cpp_default_hidden(B, 1) -> true ; cpp_part_dtor_gone(B, 1) ) -> W = base(B)
    ;   \+ cpp_abstract_class(C), cpp_vbases_of(C, Vs), member(V, Vs), atom(V), ( cpp_default_fault(V, _) -> true ; cpp_default_hidden(V, 1) -> true ; cpp_part_dtor_gone(V, 1) ) -> W = base(V)   % AN INDIRECT VIRTUAL BASE TOO ([class.default.ctor]/2, [special]/7; 1.6.62): the complete object constructs each, an abstract class none
    ;   member(member(MT, N, _), Data), atom(N), sub_atom(N, 0, 1, _, '$'), MT = base(_, [union(anon, Ns)]), is_list(Ns), cpp_union_default_gone(Ns) -> W = member(N)   % AN ANONYMOUS UNION'S VARIANT MEMBERS by a union's rules (1.6.62)
    ;   member(member(MT, N, _), Data), atom(N), \+ sub_atom(N, 0, 1, _, '$'), \+ memberchk(N-_, Defaults), cpp_part_default_gone(MT, N, W0) -> W = W0
    ;   member(member(MT, N, _), Data), atom(N), \+ sub_atom(N, 0, 1, _, '$'), cpp_part_class(MT, MC), cpp_part_dtor_gone(MC) -> W = member(N)
    ;   member(K, [default, dtor]), cpp_inacc_part(C, K, Part) -> ( Part = base(_) -> W = Part ; Part = field(N), W = member(N) ) ), !.   % ... or that the class cannot reach (1.6.214)
%% A VIRTUAL BASE OF AN ABSTRACT CLASS IS NO SUBOBJECT IT CONSTRUCTS ([special]/7, [class.default.ctor]/2; 1.6.62): the complete
%% object's class does -- `struct B2 : virtual A2 { virtual int f() = 0; }' over `A2(int)' alone has a default constructor,
%% which `C2() : A2(15) {}' runs; 1.6.55's rule refused it, `call to implicitly-deleted default constructor of 'B2''
cpp_abstract_vbase(C, B) :- cpp_abstract_class(C), cpp_bases_written(C, BKs), memberchk(B-virtual, BKs), !.
cpp_part_default_gone(MT, N, ref(N)) :- catch(once(ccl_resolve_type(MT, R)), _, fail), ( R = ref(_, _) ; R = rref(_, _) ), !.
cpp_part_default_gone(MT, N, const(N)) :- catch(once(ccl_resolve_type(MT, R)), _, fail), ( R = arr(_, E0) -> catch(once(ccl_resolve_type(E0, E)), _, fail) ; E = R ),
    (   cpp_const_scalar(E) -> true
    ;   E = base(Q, _), memberchk(const, Q), cpp_class_of_type(E, _), \+ catch(cpp_const_constructible(E), error(not_lowered(_), _), true) ), !.
cpp_part_default_gone(MT, N, member(N)) :- cpp_part_class(MT, MC), ( cpp_default_fault(MC, _) -> true ; cpp_default_hidden(MC, 0) -> true ; cpp_lib_default_none(MC) ), !.
cpp_part_default_gone(MT, N, member(N)) :- cpp_part_struct(MT, Ms), cpp_struct_default_gone(Ms), !.
cpp_part_default_gone(MT, N, member(N)) :- cpp_part_union(MT, Ms), ( cpp_union_default_gone(Ms) -> true ; cpp_union_dtor_gone(Ms) ), !.   % ... and of a plain union (1.6.62)
%% ... AND A PLAIN STRUCT'S, no class of the registry (cpp_const_constructible/1's road): its data members by their default
%% member initializers, `default_init(N, I)' among its members
cpp_struct_default_gone(Ms) :- member(member(MT, N, _), Ms), atom(N), \+ memberchk(default_init(N, _), Ms), cpp_part_default_gone(MT, N, _), !.
cpp_struct_default_gone(Ms) :- cpp_struct_dtor_gone(Ms).
cpp_struct_dtor_gone(Ms) :- member(member(MT, N, _), Ms), atom(N), ( cpp_part_class(MT, MC), cpp_part_dtor_gone(MC) -> true ; cpp_part_struct(MT, Ms1), cpp_struct_dtor_gone(Ms1) -> true ; cpp_part_union(MT, Ns), cpp_union_dtor_gone(Ns) ), !.
cpp_part_struct(MT, Ms) :- catch(once(ccl_resolve_type(MT, R)), _, fail), ( R = arr(_, E0) -> catch(once(ccl_resolve_type(E0, E)), _, fail) ; E = R ),
    \+ catch(cpp_class_of_type(E, _), error(not_lowered(_), _), fail), E = base(_, S), member(struct(_, Ms), S), is_list(Ms), !.
%% ... and of a plain union, no class of the registry (1.6.62)
cpp_part_union(MT, Ms) :- catch(once(ccl_resolve_type(MT, R)), _, fail), ( R = arr(_, E0) -> catch(once(ccl_resolve_type(E0, E)), _, fail) ; E = R ),
    \+ catch(cpp_class_of_type(E, _), error(not_lowered(_), _), fail), E = base(_, S), member(union(_, Ms), S), is_list(Ms), !.
%% A UNION'S DEFAULT CONSTRUCTOR AND DESTRUCTOR THAT ARE NOT THERE ([class.default.ctor]/2.1, /2.2, /2.5, /2.6, /2.7, [class.dtor]/7.1;
%% 1.6.62), Ms its members and their default member initializers, `default_init(N, I)': where none has one, a variant member of
%% a class -- or an array of one -- whose default constructor is not trivial or is not there, or a plain struct that has a
%% default member initializer or such a member; where every variant member is const; and a variant member whose destructor is
%% not trivial, which deletes the destructor of the union and of a class that holds it as an anonymous union. A union of the
%% program, a plain one and a registered class alike, an anonymous one in a class -- a struct that holds one is a class, as
%% the reader writes it (ccl_make_class/5) --, and a named one as a member of a class or of a plain struct. Each built where clang++ says `call to implicitly-deleted default constructor of 'U'' or, of the destructor,
%% `attempt to use a deleted function'
cpp_union_default_gone(Ms) :- member(member(base(_, [struct(anon, Ns)]), _, _), Ms), is_list(Ns), memberchk(default_init(_, _), Ns), !, fail.   % an anonymous struct's default member initializer is the union's (1.6.214)
cpp_union_default_gone(Ms) :- \+ memberchk(default_init(_, _), Ms), member(member(MT, N, _), Ms), atom(N), cpp_variant_default_gone(MT), !.
cpp_union_default_gone(Ms) :- findall(MT, ( member(member(MT, N, _), Ms), atom(N) ), Ts), Ts \== [], forall(member(MT, Ts), cpp_const_part(MT)), !.
cpp_variant_default_gone(MT) :- cpp_variant_class(MT, MC), ( \+ cpp_trivial_default(MC) -> true ; cpp_default_fault(MC, _) ), !.
cpp_variant_default_gone(MT) :- cpp_part_struct(MT, Ms), ( memberchk(default_init(_, _), Ms) -> true ; member(member(T, N, _), Ms), atom(N), cpp_variant_default_gone(T) ), !.
cpp_const_part(MT) :- catch(once(ccl_resolve_type(MT, R)), _, fail), ( R = arr(_, E0) -> catch(once(ccl_resolve_type(E0, E)), _, fail) ; E = R ), ( E = base(Q, _) ; E = ptr(Q, _) ), memberchk(const, Q), !.
cpp_union_dtor_gone(Ms) :- member(member(MT, N, _), Ms), atom(N), cpp_variant_dtor_kept(MT), !.
cpp_variant_dtor_kept(MT) :- cpp_variant_class(MT, MC), ( cpp_dtor(MC, _) -> true ; cpp_part_dtor_gone(MC) ), !.
cpp_variant_dtor_kept(MT) :- cpp_part_struct(MT, Ms), member(member(T, N, _), Ms), atom(N), cpp_variant_dtor_kept(T), !.
%% A VARIANT MEMBER OF A LIBRARY'S CLASS (1.6.156): `std::string s;', whose type the reader's table does not resolve, by the
%% desugaring's name of its instance (cpp_type/2): `union U { std::string s; int i; }; U u;' built, where clang++ says `call to
%% implicitly-deleted default constructor of 'U''
cpp_variant_class(MT, MC) :- cpp_part_class(MT, MC), !.
cpp_variant_class(MT, MC) :- cpp_term_mentions_functor(MT, scoped), catch(cpp_type(MT, R), _, fail), ( R = arr(_, E0) -> catch(cpp_type(E0, E), _, fail) ; E = R ),
    catch(cpp_class_of_type(E, MC), error(not_lowered(_), _), fail), atom(MC).
%% the class of a data member, or of an array member's element
cpp_part_class(MT, MC) :- catch(once(ccl_resolve_type(MT, R)), _, fail), ( R = arr(_, E0) -> catch(once(ccl_resolve_type(E0, E)), _, fail) ; E = R ), catch(cpp_class_of_type(E, MC), error(not_lowered(_), _), fail), atom(MC).
%% THE DESTRUCTOR OF THE PROGRAM'S CLASS THAT IS NOT THERE (1.6.55; [class.dtor]/7, [dcl.fct.def.delete]/2): declared deleted, or
%% implicit or defaulted where a base or a data member of class type has none; the record drops `~X() = delete', and the object was
%% destroyed as one with nothing to destroy
cpp_dtor_fault(C, F) :- atom(C), \+ cpp_lib_class(C), \+ '$cpp_union'(C), catch(cpp_dtor_fault_(C, F), error(not_lowered(_), _), fail), !.
cpp_dtor_fault(C, F) :- atom(C), '$cpp_union'(C), \+ cpp_lib_class(C),   % ... AND A UNION'S OF THE PROGRAM (1.6.62): declared deleted, or implicit or defaulted over a variant member whose destructor is not trivial
    (   '$cpp_sdecl'(C, dtor, none, delete) -> F = deleted
    ;   \+ ( '$cpp_sdecl'(C, dtor, none, K), K \== default ), catch(( cpp_class(C, cls(_, Data, _, _, _, _)), cpp_union_dtor_gone(Data) ), error(not_lowered(_), _), fail) -> F = implicit ), !.
%% ... AND A LIBRARY CLASS'S, AS A PART OF A PROGRAM'S CLASS (1.6.196): `std::pair<int, NoD> p;' over `~NoD() = delete' or a private one, whose own
%% destructor is defaulted, deletes the holder's destructor and default constructor, as a member of a library class that no constructor makes with no
%% argument does the latter, `std::reference_wrapper<int> r;' (cpp_lib_default_none/1)
cpp_part_dtor_gone(C) :- cpp_part_dtor_gone(C, 0).
cpp_part_dtor_gone(C, K) :- ( cpp_dtor_fault(C, _) -> true ; atom(C), cpp_dtor_hidden(C, K) -> true ; atom(C), cpp_lib_class(C), \+ '$cpp_union'(C), catch(cpp_lib_dtor_gone(C, 0), error(not_lowered(_), _), fail) ), !.
cpp_lib_dtor_gone(C, K) :- K < 6, \+ ( '$cpp_sdecl'(C, dtor, none, Kd), Kd \== default ), catch(cpp_class(C, cls(_, Data, Ms, _, _, _)), _, fail), \+ ( member(dtor(_, _, B), Ms), B \== default ), K1 is K + 1,
    ( member(member(MT, N, _), Data), atom(N), cpp_part_class(MT, MC) ; cpp_direct_bases(C, Bs), member(MC, Bs), atom(MC) ), ( cpp_lib_class(MC) -> cpp_lib_dtor_gone(MC, K1) ; cpp_dtor_fault(MC, _) -> true ; cpp_dtor_hidden(MC, 0) ), !.
%% a destructor that is private or protected, of a class with no friend; a base's protected one is its derived class's to call
%% ... and one whose default constructor its class keeps from it (1.6.214; [class.default.ctor]/2.6): `struct D { C c; };' over a C whose `C()' is private is a class with none, which nothing
%% refuses before an object asks it; its implicit one was made with the class, `field of type 'C' has private constructor'
cpp_default_hidden(C, K) :- atom(C), catch('$cpp_ctor_acc'(C, Ps, A), _, fail), cpp_params_no_args(Ps), cpp_acc_rank(A, R), R > K, \+ catch('$cpp_afriend'(C, _), _, fail), !.
cpp_dtor_hidden(C, K) :- catch('$cpp_acc'(C, '$dtor', A), _, fail), cpp_acc_rank(A, R), R > K, \+ catch('$cpp_afriend'(C, _), _, fail), !.
cpp_dtor_fault_(C, deleted) :- '$cpp_sdecl'(C, dtor, none, delete), !.
cpp_dtor_fault_(C, implicit) :- \+ ( '$cpp_sdecl'(C, dtor, none, K), K \== default ), cpp_class(C, cls(_, Data, _, _, _, _)),
    (   ( cpp_direct_bases(C, Bs), member(B, Bs), atom(B) ; cpp_vbase_below(C, B) ), cpp_part_dtor_gone(B, 1) -> true
    ;   member(member(MT, N, _), Data), atom(N), \+ sub_atom(N, 0, 1, _, '$'), cpp_part_class(MT, MC), cpp_part_dtor_gone(MC)
    ;   cpp_inacc_part(C, dtor, _)
    ;   member(member(MT, N, _), Data), atom(N), \+ sub_atom(N, 0, 1, _, '$'), cpp_part_union(MT, Ns), cpp_union_dtor_gone(Ns)   % a plain union's member, and an anonymous union's variant members (1.6.62)
    ;   member(member(MT, N, _), Data), atom(N), sub_atom(N, 0, 1, _, '$'), MT = base(_, [union(anon, Ns)]), is_list(Ns), cpp_union_dtor_gone(Ns) ), !.
%% A VOID ARGUMENT FITS NO CONSTRUCTOR (1.6.14; [over.match.ctor]): `M a(f())', `M a{f()}' and `new M(f())' are `no matching
%% constructor for initialization of 'M'', clang++'s words (cpp_void_value/1), at the constructor's line for a member's
cpp_void_ctor_check(C, Args) :- cpp_void_ctor_check(C, Args, prog).
cpp_void_ctor_check(C, Args, At) :- ( member(A, Args), cpp_void_value(A) -> ( At == prog -> cpp_refuse_prog(no_matching_ctor(C)) ; cpp_refuse(At, no_matching_ctor(C)) ) ; true ).   % a member's at its constructor's line
%% ... AND A SCALAR FOR A CLASS THAT HAS NO CONSTRUCTOR fits no constructor that takes such a class (1.6.59; cpp_scalar_for_plain_class/2):
%% `K k(3);' over `K(S)' alone is `no matching constructor for initialization of 'K'', clang++'s words, where every written
%% constructor of a count that takes the arguments misfits them so; it was the lowering's `no conversion from 'int' to 'S''. A
%% constructor template is asked not
cpp_plain_ctor_check(C, Args) :- cpp_plain_ctor_check(C, Args, prog).
cpp_plain_ctor_check(C, Args, At) :- ( nb_current('$cpp_copy_init', C) -> true ; cpp_plain_ctors_misfit(C, Args) -> cpp_refuse_ctor_del_conv(C, Args), cpp_ctor_notes(call, C, Args, Ns), cpp_noted(no_matching_ctor(C), Ns, W), ( At == prog -> cpp_refuse_prog(W) ; cpp_refuse(At, W) ) ; true ).   % a member's at its constructor's line, as a void value's
%% ... the one that would take them were its parameter's class's deleted constructor not (1.6.214): `M m(1.5)' over `M(N)' and `N(double) = delete' is the conversion's fault, as a call's
cpp_refuse_ctor_del_conv(C, As) :- nb_getval('$cpp_in_lib', no), atom(C), catch(cpp_ctor_cands(C, Cs), _, fail), !, cpp_refuse_del_conv(Cs, As).
cpp_refuse_ctor_del_conv(_, _).
cpp_plain_ctors_misfit(C, Args) :- nb_getval('$cpp_in_lib', no), atom(C), catch(cpp_del_ctor_takes(C, Args), _, fail), !, fail.   % ... a deleted one that takes them has its own words (1.6.214)
cpp_plain_ctors_misfit(C, Args) :- nb_getval('$cpp_in_lib', no), atom(C), \+ cpp_lib_class(C), catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail), length(Args, N), member(ctor(_, Qs, Ps, _, _), Ms), cpp_ctor_takes(Qs, Ps, N), \+ cpp_arity_fits(Ps, N), \+ cpp_cand_misfits(Args, Ps), !, fail.   % ... one whose ellipsis takes the rest (1.6.249)
cpp_plain_ctors_misfit(C, [A]) :- cpp_conv_to_class(A, C), !, fail.   % ... a value whose class converts to this one is the implicit copy's or move's argument ([over.match.copy], [dcl.init.general]/16.6.1; 1.6.294): `S u{C()}' over a class whose copy is defaulted was `no matching constructor'
cpp_plain_ctors_misfit(C, Args) :- member(A, Args), nonvar(A), A = init(_), cpp_ics_ctor(C, Args, V), V = best(_), !, fail.   % ... a list that the implicit conversion sequences take, `{{1, 2}, {3, 4}}' for a `const int (&)[2][2]' (1.6.300)
cpp_plain_ctors_misfit(C, Args) :- cpp_ctor_none(call, C, Args), !.
%% ... AND EACH MISFIT OF A FUNCTION'S ARGUMENT (1.6.214; cpp_int_ptr_misfit/2), a reference that its argument does not bind among them: `K k(cs);' of `K(S &)'
%% over a `const S cs' and `K g(3);' of `K(int &)' built, the reference bound to the const object or to a temporary. The class's own object, a derived one
%% and one that converts are the implicit copy's and the conversion's
cpp_plain_ctors_misfit(C, Args) :- nb_getval('$cpp_in_lib', no), atom(C), \+ cpp_lib_class(C), \+ catch('$cpp_mt'(C, ctor, _, _), _, fail), length(Args, N), \+ cpp_own_value_args(Args, C),
    catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail), findall(Ps, ( member(ctor(_, _, Ps, _, _), Ms), cpp_arity(Ps, Min, Max), N >= Min, ( Max == any ; N =< Max ) ), PsL), PsL \== [],
    forall(member(Ps, PsL), ( cpp_plain_class_misfit(Ps, Args, _, _) -> true ; \+ cpp_ctor_arg_own(C, Args), catch(cpp_in_class(C, cpp_int_ptr_misfit(Ps, Args)), _, fail) )).
cpp_conv_to_class(A0, C) :- cpp_conv_to_class(explicit, A0, C).
cpp_conv_to_class(How, A0, C) :- nb_getval('$cpp_in_lib', no), atom(C), \+ cpp_lib_class(C), A0 \= init(_), cpp_value_class(A0, A, D), D \== C, cpp_converts_out(D), catch(cpp_conv_op(How, A, D, base([], [typedef(C)]), _, _), _, fail), !.
%% ... the class of a value, one that is not desugared yet too
cpp_value_class(A, A, D) :- catch(cpp_class_of_type_of(A, D), _, fail), !.
cpp_value_class(A0, A, D) :- ( cpp_class_ctx(Cx) -> true ; Cx = none ), cpp_quiet_type(Cx, A0, A, T), cpp_class_of_type(T, D), !.
cpp_ctor_arg_own(C, [A]) :- cpp_arg_type(A, AT0), ccl_unref(AT0, AT), cpp_static_class(AT, D), ( D == C -> true ; cpp_derives(D, C) -> true ; cpp_converts_out(D) ), !.
%% ... an object of the class itself is its implicit copy's or move's (1.6.196): `Hd r = q;' over `struct Hd { Ag a; Hd(const Ag &); };' of a plain `Ag' was
%% `no matching constructor for initialization of 'Hd''
cpp_own_value_args([A0], C) :- ( A0 = move(A) -> true ; A = A0 ), catch(cpp_class_of_type_of(A, D), _, fail), ( D == C -> true ; catch(cpp_derives(D, C), _, fail) ), !.
%% A DELETED CONSTRUCTOR OF THE PROGRAM'S CLASS IS ASKED IN THE LIBRARY'S BODY TOO (0.258): `v.push_back(a)' over a std::vector<NC>
%% whose element's copy is deleted copied a's bytes through std::__construct_at, where clang++ refuses the call (`no matching function
%% for call to __construct_at', its SFINAE over the construction). A library class's own deleted members steer libc++'s lookups, and
%% this compiler makes instances clang++ does not: they are asked in the program's code alone, as before
cpp_deleted_asked(C) :- ( nb_getval('$cpp_in_lib', no) -> true ; atom(C), \+ cpp_lib_class(C) ).
%% one argument, a prvalue of the class: a temporary, a call's value -- no lvalue, no `std::move', no cast to a reference
cpp_class_prvalue_arg(C, [E]) :- cpp_class_of_type_of(E, C), \+ cpp_arg_lvalue(E), E \= move(_), \+ E = ccast(_, rref(_, _), _), \+ E = ccast(_, ref(_, _), _).
%% ... AND A LOCAL'S COPY FROM AN LVALUE, which makes the implicit copy itself (cpp_ctor_args/4): refused where the class's copy is
%% deleted, implicitly or as declared (cpp_special_there/2) -- `S b = a' over `struct S { S(S &&); };' copied a's members
cpp_copy_not_deleted(C) :-
    (   cpp_deleted_asked(C), \+ nb_current('$cpp_memberwise', yes), \+ cpp_special_there(C, copy)
    ->  (   cpp_sdecl(C, copy_ctor, delete)   % declared deleted: clang's `call to deleted constructor', its reason after
        ->  ( '$cpp_mem_del'(C, '$ctor', _, [P], Why0), cpp_sdecl_param(ctor, P, C, ref) -> Why = Why0 ; Why = none ), cpp_del_special(C, ref), cpp_refuse_prog(deleted_call(ctor, C, Why))
        ;   cpp_gone_note(implicit_copy, copy, C, C), cpp_refuse_prog(deleted_call(implicit_copy, C, none)) )
    ;   true ).
%% ... AND IN A BODY OF THE LIBRARY'S, WHERE THE CLASS DECLARES A MOVE AND NO COPY, OR A COPY AS DELETED (1.6.196; [class.copy.ctor]/6): `std::vector<
%% std::unique_ptr<D>> w = v;' and `v.push_back(p);' of an lvalue built, the elements' bytes copied, two owners of one block
cpp_lib_copy_gone(C) :- nb_getval('$cpp_in_lib', yes), atom(C), \+ nb_current('$cpp_memberwise', yes), ( cpp_sdecl(C, copy_ctor, B) -> B == delete ; cpp_sdecl(C, move_ctor, _) -> true ; cpp_sdecl(C, move_assign, _) ), !.
%% ... AND FROM AN XVALUE (0.258): the move where it is a candidate, else the copy it falls to ([over.match.funcs]/8: a defaulted move
%% defined as deleted is none) -- refused where the move is declared deleted, or the copy is deleted as declared or implicitly: `S b =
%% std::move(a)' over `struct S { M m; }' with M's move deleted lowered a's bytes, and the safe part refused a move of a non-owner
cpp_move_not_deleted(C) :-
    (   cpp_deleted_asked(C), \+ nb_current('$cpp_memberwise', yes), \+ cpp_special_there(C, move)
    ->  (   cpp_move_kind(C, deleted) -> cpp_del_special(C, rref), cpp_refuse_prog(deleted_call(ctor, C, none))
        ;   cpp_copy_not_deleted(C) )
    ;   true ).
%% ... AND A CLASS WHOSE RECORD HOLDS NO CONSTRUCTOR, initialized by the plain road from an object of its own (0.258): `= default'
%% and `= delete' leave no constructor in the record, so `M b = std::move(a)' over `M(M &&) = delete' and `S b = a' over a member of
%% such a class were C's copies of the bytes -- the first refused by the safe part as a move of a non-owner, the second built
cpp_plain_copy_check(T, E) :-
    (   cpp_class_of_type(T, C), cpp_class_of_type_of(E, C)
    ->  ( cpp_lvalue(E) -> cpp_copy_not_deleted(C) ; E = move(X), cpp_lvalue(X) -> cpp_move_not_deleted(C) ; true )
    ;   cpp_plain_uncopy_check(T, E) ).
%% ... AND A VALUE THAT A RETURN, AN ARGUMENT BY VALUE OR A throw COPIES (1.6.214; [stmt.return]/5, [expr.call]/5, [except.throw]/3): `S f() { S t; return t; }', `g(s)' over `void g(S)' and `throw s;'
%% over `S(const S &) = delete' or a private one were built, the bytes copied. A local named in a return or a throw is moved first ([class.copy.elision]/3)
cpp_value_copied_check(T, E, local) :- cpp_rc_plain_obj(E), !, cpp_value_copied_check(T, E, copy).
cpp_value_copied_check(T, E, How) :- nb_getval('$cpp_in_lib', no), \+ cpp_class_of_type(T, _), !, ( How == local -> true ; cpp_plain_uncopy_check(T, E) ).   % a plain struct's (1.6.219): `A3 h(A3 &m) { return m; }' and `throw m;' over a member `int &&rr' were built
cpp_value_copied_check(T, E, How) :- nb_getval('$cpp_in_lib', no), cpp_class_of_type(T, C), \+ cpp_lib_class(C), ( E = move(X) -> true ; X = E ), cpp_class_of_type_of(X, D), ( D == C -> true ; cpp_derives(D, C) ), !,
    (   ( E = move(_) ; How == local ) -> ( cpp_lvalue(X) -> cpp_move_not_deleted(C), ( cpp_sdecl(C, move_ctor, _) -> A = move(X) ; A = X ), cpp_ctor_access_check(C, [A]) ; true )
    ;   cpp_lvalue(X) -> cpp_copy_not_deleted(C), cpp_ctor_access_check(C, [X]) ; true ).
cpp_value_copied_check(_, _, _).
%% ... the argument's, with clang++'s note at the parameter (cpp_ambig_param/5)
cpp_arg_copied_check(P, A) :- cpp_param_type_of(P, PT0), cpp_param_ref(PT0, PT), \+ PT = ref(_, _), \+ PT = rref(_, _), nb_getval('$cpp_in_lib', no), cpp_class_of_type(PT, _), !, ( arg(2, P, N) -> nb_setval('$cpp_copied_param', N) ; true ), cpp_value_copied_check(PT, A, copy).
cpp_arg_copied_check(_, _).
%% ... AND A PLAIN STRUCT WITH A MEMBER OF RVALUE REFERENCE TYPE, COPIED FROM AN LVALUE OF ITS OWN (1.6.134; cpp_plain_uncopyable/1):
%% `A3 o = m;', `H g(h);' over a member of such a struct and `take(m)' for a parameter by value are clang++'s `call to
%% implicitly-deleted copy constructor of 'A3''; they built, two objects holding one reference. A move binds it
cpp_plain_uncopy_check(T, E) :-
    (   nb_getval('$cpp_in_lib', no), \+ cpp_class_of_type(T, _), nonvar(E), cpp_lvalue(E), cpp_plain_uncopyable(T), cpp_plain_tag(T, Tag),
        catch(cpp_arg_type(E, ET), _, fail), ET \== unknown, ccl_unref(ET, ET1), cpp_plain_tag(ET1, Tag)
    ->  cpp_gone_note(implicit_copy, copy, Tag, Tag), cpp_refuse_prog(deleted_call(implicit_copy, Tag, none))
    ;   true ).
%% A DEFAULTED COPY'S OWN BODY IS MADE WITH ITS CLASS, deleted or not (cpp_ctor_body/7 of `memberwise'): it asks no check of its parts,
%% since a defaulted copy whose part does not copy is DEFINED AS DELETED ([class.copy.ctor]/10), no error where nothing calls it --
%% `struct DefCopy { std::unique_ptr<int> p; DefCopy(const DefCopy &) = default; ... }', which clang++ takes, was refused at the
%% unique_ptr's copy (valtraitsspecial.cpp, 0.257); a call of it is refused instead (cpp_deleted_ctor_check/2)
cpp_memberwise_making(G) :- ( nb_current('$cpp_memberwise', W) -> true ; W = no ), nb_setval('$cpp_memberwise', yes),
    (   catch(G, X, ( nb_setval('$cpp_memberwise', W), throw(X) )) -> nb_setval('$cpp_memberwise', W) ; nb_setval('$cpp_memberwise', W), fail ).
%% ... AND AN ASSIGNMENT whose deleted operator= the source chooses (cpp_expr/3 of `='): the class's record has no operator= left, so
%% `a = b' over `S &operator=(const S &) = delete' assigned as C's struct does
cpp_deleted_assign_check(A1, B1) :-
    (   nb_current('$cpp_assign_ask', no) -> true   % an initialization the desugaring writes as an assignment: no assignment of the program's (0.258, cpp_assign_ask/2)
    ;   nb_getval('$cpp_in_lib', no), cpp_class_of_type_of(A1, C), cpp_closure_bare(C), cpp_class_of_type_of(B1, C), cpp_closure_spelled(C, CS) -> ( '$cpp_closure_at'(C, _, CL), integer(CL) -> nb_setval('$ir_fail_note', gnotes([n(line(CL), ['lambda expression begins here'])])) ; true ), cpp_refuse_stmt(fault(['object of type \'', CS, '\' cannot be assigned because its copy assignment operator is implicitly deleted']))
    ;   nb_getval('$cpp_in_lib', no), cpp_class_of_type_of(A1, C), '$cpp_mem_del'(C, operator('='), _, _, _), cpp_class(C, cls(_, _, Ms, _, _, _))
    ->  findall(Qs-Ps, ( member(method(_, Qs, _, operator('='), Ps, _, _), Ms), cpp_arity_fits(Ps, 1), cpp_const_viable(Qs), cpp_method_viable(C, Qs, Ps) ), Cands0),
        cpp_deleted_member_check(C, operator('='), [B1], Cands0)
    ;   nb_getval('$cpp_in_lib', no), cpp_class_of_type_of(A1, C), cpp_class_of_type_of(B1, C), cpp_arg_lvalue(B1), \+ ( cpp_sdecl(C, copy_assign, B0), B0 \== default ), \+ cpp_assign_special(C, copy)
    ->  cpp_gone_note(implicit_assign, assign, C, C), cpp_refuse_stmt(deleted_call(implicit_assign, C, none))   % ... and from an lvalue where the copy assignment is implicitly deleted ([class.copy.assign]/2, /7): `a = b' of two unique_ptrs moved from b; a defaulted one whose part does not assign, alike
    ;   nb_getval('$cpp_in_lib', no), cpp_class_of_type_of(A1, C), cpp_class_of_type_of(B1, C), \+ cpp_arg_lvalue(B1), \+ cpp_assign_special(C, move), cpp_move_assign_kind(C, MK), MK \== deleted,
        \+ ( cpp_sdecl(C, copy_assign, B2), B2 \== default )
    ->  cpp_gone_note(implicit_assign, assign, C, C), cpp_refuse_stmt(deleted_call(implicit_assign, C, none))   % ... and from an rvalue whose move assignment is no candidate, the copy assignment it falls to implicitly deleted (0.258; [over.match.funcs]/8): `a = std::move(b)' over a defaulted move assignment whose member's is deleted
    ;   nb_getval('$cpp_in_lib', no), \+ cpp_class_of_type_of(A1, _), catch(ccl_type_of(A1, TA), _, fail), TA \== unknown, cpp_plain_unassignable(TA), cpp_plain_tag(TA, Tag)
    ->  cpp_gone_note(implicit_assign, assign, Tag, Tag), cpp_refuse_stmt(deleted_call(implicit_assign, Tag, none))   % ... and A PLAIN STRUCT whose data member is a reference or a const object (0.258; [class.copy.assign]/7, cpp_plain_unassignable/1): `a = b' over `struct R { int &r; };' was C's copy of the struct, where clang refuses it
    ;   true ).
cpp_plain_tag(T, Tag) :- catch(ccl_resolve_type(T, base(_, [S])), _, fail), compound(S), arg(1, S, Tag), atom(Tag), Tag \== anon.
%% AN INITIALIZATION THE DESUGARING WRITES AS AN ASSIGNMENT ASKS NO DELETED ASSIGNMENT (0.258; [class.base.init], [dcl.init]: it
%% constructs, which no copy assignment does): a constructor's prologue -- its bases, its tables, each member from its initializer or
%% its default, a zero -- is walked with the asking off ('$cpp_assign_ask', cpp_ctor_body/7's `'$inits'(Pre)'), and an isolated
%% walk inside it, an instance's or a closure's body, with it on (cpp_isolated_/1): `: cb_(c)' over a closure that captures by
%% reference was refused as the assignment of a struct with a reference member (cpp_plain_unassignable/1), and so was `: a(x)'
%% over `struct R { int &r; }' -- a method's `a = y' is refused still
cpp_assign_ask(Ask, G) :- ( nb_current('$cpp_assign_ask', W) -> true ; W = yes ), nb_setval('$cpp_assign_ask', Ask),
    ( catch(G, E, ( nb_setval('$cpp_assign_ask', W), throw(E) )) -> nb_setval('$cpp_assign_ask', W) ; nb_setval('$cpp_assign_ask', W), fail ).
cpp_implicit_copy_ctor(C, Kind, Name) :- '$cpp_implicit_copy'(C, Kind, Name), !.
%% ... IN PROGRESS WHILE IT IS MADE ('$cpp_making', as every emission is; 0.206): a member's copy may copy the class again --
%% `struct Node { int v; std::vector<Node> kids; };' copies its vector, whose copy constructs each element by the class's
%% copy -- and the copy, noted after it is emitted, was made twice, which LLVM refused (`invalid redefinition')
cpp_implicit_copy_ctor(C, Kind, Name) :- cpp_making(icopy(C, Kind, Name0)), !, Name = Name0.
cpp_implicit_copy_ctor(C, Kind, Name) :- catch(cpp_type(base([], [typedef(C)]), _), _, true), fail.   % THE CLASS'S OWN DECLARATION FIRST (the type hook registers and emits a nested one, 0.63): basic_string's `__rep' got an implicit copy constructor while its union was never emitted, and the lowering read the source as `[0 x i8]'
cpp_implicit_copy_ctor(C, Kind, Name) :- cpp_class_l(C, cls(Base, _, _, Defaults, _)),
    ( Kind == copy -> cpp_copy_src_ref(C, PT) ; PT = rref([], base([], [typedef(C)])) ),   % the program's class by its const source (1.6.283): a member's `Q(Q &)' was taken beside its `Q(const Q &)', and a constructor template's `Y(Y &)' had its name
    Ps = [param(PT, '$src')], M = ctor(0, [implicit], Ps, memberwise('$src', Kind), block([])), cpp_mangle(C, C, Ps, Name),
    ( cpp_lib_class(C) -> Lib = yes ; Lib = no ),
    nb_getval('$cpp_making', K0), nb_setval('$cpp_making', [icopy(C, Kind, Name)|K0]),
    (   catch(\+ \+ cpp_as_lib(Lib, ( cpp_isolated(cpp_in_class(C, ( cpp_declare_members([M], C), cpp_member_fns([M], C, Base, Defaults, Fns) ))), cpp_add_instance_items(Fns) )), E, ( nb_setval('$cpp_making', K0), throw(E) ))
    ->  nb_setval('$cpp_making', K0)
    ;   nb_setval('$cpp_making', K0), fail ),
    assertz('$cpp_implicit_copy'(C, Kind, Name)), cpp_trace(implicit_copy(C, Kind)).   % NOTED WHEN EMITTED, NOT BEFORE (0.69's rule, in its fifth place, 0.93): the fact was asserted first, so a walk abandoned by a throw -- SFINAE, a candidate rejected -- left the name with no definition behind it, and libc++ 18's allocator<Rec>::construct met `undeclared(Rec.Rec.Rec_rr)' for a program's own struct
%% THE IMPLICIT COPY AND MOVE ASSIGNMENT ([class.copy.assign]): a class that writes no `operator=' assigns
%% MEMBERWISE, each member through its own -- a string member takes basic_string's, an array its bytes or its
%% elements, a base its sub-object -- and the move form moves each. Made once per class and kind
%% ('$cpp_implicit_assign') as a method written out would be, so the method road serves it; only a class with a
%% destructor asks (a plain aggregate assigns as C's struct does), and never one holding owners of its own, whose
%% plain copy the safe part refuses as ever. `vm[1] = Val{"alpha", 1}' on a map of the program's own struct.
cpp_implicit_assign(C, B, Name) :- ( B \= move(_), cpp_lvalue(B) -> Kind = copy ; catch(cpp_move_assign_kind(C, none), _, fail) -> Kind = copy ; Kind = move ), cpp_implicit_assign_(C, Kind, Name).   % (the assignment's own kind, 1.6.294: one of `operator=(T &&) = default' in a class with a written copy constructor copied)
%   % A CLASS THAT DECLARES A DESTRUCTOR OR A COPY HAS NO
%% IMPLICIT MOVE ASSIGNMENT (1.6.267; [class.copy.assign]/4): `a = I("one");' and `a = std::move(b);' over `struct I { std::string n; ~I(); };' moved the string out of the source, whose destructor read it empty, with no word
%% ... which a class has wherever it writes no copy or move assignment of its own ([class.copy.assign]/1): an
%% `operator=' over another type, or a template, is no such operator, and the implicit one is the exact match for a
%% value of the class ([over.match.best]). libc++ 18's back_insert_iterator writes `operator=(const value_type &)', and
%% `__out_it_ = std::move(__it)' -- basic_format_context::advance_to -- pushed the iterator's low byte into the output,
%% around every value std::format wrote (`implicitassign.cpp').
cpp_written_copy_assign(C) :- cpp_class(C, cls(_, _, Ms, _, _, _)), member(method(_, _, _, operator('='), [param(PT, _)], _, _), Ms),
    catch(cpp_in_class(C, cpp_type(PT, T)), _, fail), ccl_unref(T, T1), cpp_class_of_type(T1, C), !.
%% A CLASS THAT WRITES ONE OF ITS TWO AND DEFAULTS THE OTHER (1.6.294; [class.copy.assign]/6, /12, [over.match.best]): `A &operator=(const A &) { ... } A &operator=(A &&) = default;' copied an rvalue by the written one, and the
%% other way round an lvalue was copied as its bytes, a member's own assignment never run, each A WRONG VALUE WITH NO WORD; `a = std::move(b)' of a std::variant, whose classes are written so, copied
cpp_assign_defaulted(C, B, Kind) :- ( B = move(_) -> true ; cpp_arg_lvalue(B) -> Kind = copy ; true ), ( Kind == copy -> cpp_sdecl(C, copy_assign, default) ; Kind = move, cpp_sdecl(C, move_assign, default), cpp_move_assign_kind(C, ok) ), !.
cpp_assign_from_own(B, C, B0) :- ( B = move(B0) -> true ; B0 = B ), cpp_class_of_type_of(B0, C), !.
cpp_own_assigns(C) :- \+ catch('$cpp_mt'(C, operator('='), _, _), _, fail), cpp_class(C, cls(_, _, Ms, _, _, _)), \+ ( member(method(_, _, _, operator('='), Ps, _, _), Ms), \+ cpp_own_class_param(C, Ps) ).
%% AN OBJECT OF A DERIVED CLASS ASSIGNED TO A BASE'S IS ITS BASE SUB-OBJECT, the slicing copy ([class.copy.assign]: the implicit
%% `C &operator=(const C &)' binds the derived object's C part, [over.ics.ref]; 0.163) -- `sd2 = se' over `SE : SD' was refused
%% `assignment_to_a_class_with_destructor(SD)', the implicit memberwise assignment taking SD's own value only. Where the class
%% writes its copy or move `operator=', that road chooses as before.
cpp_assign_sliced(A1, B1, B) :- cpp_class_of_type_of(A1, C), ( B1 = move(X) -> Mv = yes ; X = B1, ( nb_getval('$cpp_in_lib', no), \+ cpp_arg_lvalue(X) -> Mv = yes ; Mv = no ) ), cpp_class_of_type_of(X, DC), DC \== C,   % (an rvalue's part is one, 1.6.294: `C1::operator=(mv(o))' of a base with no copy assignment was refused)
   
    cpp_class_fits(DC, C), ( \+ cpp_written_copy_assign(C) -> true ; cpp_assign_defaulted(C, B1, _) ), !,
    cpp_base_sub(DC, C, X, Sub), ( Mv == yes -> B = move(Sub) ; B = Sub ).
cpp_assign_sliced(_, B, B).
%% ... AND A PLAIN STRUCT MADE OF AN OBJECT OF A CLASS THAT DERIVES FROM IT (1.6.214; [dcl.init.general]/16.6.1, [dcl.init.list]/3.1, [class.copy.ctor]):
%% `P p = d;', `P p(d);', `P p{d};' over `struct P { int a; }; struct D : P { int b; };' were refused, `no viable conversion from 'D' to 'P'', no
%% constructor standing to take the object: its P part is the value. A class with constructors takes its copy constructor's road as before
cpp_slice_of(Ctx, T0, I, X, X1, C) :- nb_getval('$cpp_in_lib', no), compound(I), ( I = init(Is) -> Is = [item([], X)] ; I = ctor(As) -> As = [X] ; X = I ), nonvar(X), X \= init(_), \+ T0 = ref(_, _), \+ T0 = rref(_, _), \+ T0 = ptr(_, _), \+ T0 = arr(_, _),
    catch(cpp_type(T0, T), _, fail), cpp_class_of_type(T, C), \+ cpp_has_ctors(C), catch(cpp_unevaluated(cpp_expr(Ctx, X, X1)), error(not_lowered(_), _), fail), cpp_class_of_type_of(X1, D), D \== C, cpp_class_fits(D, C), !.
%% A REFERENCE TO A CLASS OVER A VALUE OF NO CLASS IS BOUND TO THE TEMPORARY THAT A CONVERTING CONSTRUCTOR MAKES OF IT (1.6.214; [dcl.init.ref]/5.4.1,
%% [class.temporary]/6): `const K &k = x;' over a `K(int)' was bound to the int itself, its members read out of the int's bytes with no word, and
%% `K &&k = 5;', a pointer's, an element's and a range-for's as well. The initializer is the constructor's call, whose temporary lives as long as the reference
cpp_ref_made(Ctx, T, I, E) :- cpp_ref_class_value(Ctx, T, I, X, X1, T2, C, _), \+ cpp_class_arg_none(T2, X1), ( I = init(_) -> E = braced_temp(call(id(C), [X])) ; E = call(id(C), [X]) ).   % a list's constructor first, `const L &r = {5};' ([over.match.list]/1)
%% ... and one that no converting constructor takes, clang++'s `reference to type 'const Kx' could not bind to an lvalue of type 'int''; it was bound too
cpp_ref_unmade(Ctx, T, I, ['reference to type \'', A, '\' could not bind to an ', K, ' of type \'', B, '\'']) :- nb_getval('$cpp_in_lib', no), T = ref(_, T0), cpp_ref_class_value(Ctx, T, I, _, X1, T2, C, XT), cpp_class_arg_none(T2, X1), \+ ( I = init(_), cpp_aggregate_class(C) ),   % (a list makes an aggregate, `const A &l{x};')
     ( cpp_lvalue(X1) -> K = lvalue ; K = rvalue ), ir_type_aka(T0, A), ir_type_aka(XT, B).
cpp_ref_class_value(Ctx, T, I, X, X1, T2, C, XT) :- ( T = ref(_, T1), T1 = base(Q, _), is_list(Q), memberchk(const, Q), \+ memberchk(volatile, Q) ; T = rref(_, T1) ), !, compound(I), I \= '$cpp_walked'(_), ( I = init(Is) -> Is = [item([], X)] ; I = ctor(As) -> As = [X] ; X = I ), nonvar(X), X \= init(_),
    catch(cpp_type(T1, T2), _, fail), T2 = base(_, _), cpp_class_of_type(T2, C), atom(C), cpp_has_ctors(C), catch(cpp_unevaluated(cpp_expr(Ctx, X, X1)), error(not_lowered(_), _), fail), \+ cpp_class_of_type_of(X1, _),
    catch(ccl_type_of(X1, XT0), _, fail), XT0 \== unknown, ccl_unref(XT0, XT), catch(ccl_resolve_type(XT, R), _, fail), \+ ccl_void_typed(R), \+ ( R = base(_, [S]), compound(S) ).
%% ... and a file's object, `P gp = d;', the declaration's text made the base's place before the walk
cpp_slice_vars([], []).
cpp_slice_vars([var(N, T, I)|Vs], [var(N, T, I1)|Ws]) :- ( atom(N), cpp_slice_of(none, T, I, X, X1, C), cpp_lvalue(X1) -> I1 = deref(cast(ptr([], base([], [typedef(C)])), addr(X))) ; I1 = I ), cpp_slice_vars(Vs, Ws).
cpp_slice_vars([V|Vs], [V|Ws]) :- V \= var(_, _, _), cpp_slice_vars(Vs, Ws).
%% AN OVERLOADED ASSIGNMENT'S RIGHT OPERAND IS EVALUATED FIRST (C++17, [expr.ass]/1, [over.match.oper]/2: the operands of an
%% operator function are sequenced as the built-in operator's; 0.197): the call `F(&a, b)' of `a = b' or `a += b' evaluates
%% the object first, so where both operands can do something the right one is bound first, to a local of the parameter's
%% type -- a reference, or a scalar's value -- and handed on from it: `({ const T &$rhs = b; F(&a, $rhs); })'. A parameter
%% by value of a class keeps the call's order (Not done). `vs[next()] = std::to_string(next())' stored into `vs[1]', where
%% clang++ stores into `vs[2]', and `ms[next()] = std::to_string(ms.size())' read the size after the new element was made.
%% ... AND A PARAMETER BY VALUE OF A CLASS (0.198): the argument, the temporary the call's argument pass built (a copy, a
%% prvalue), is built first and the object bound after it, a reference `$lhs', the temporary handed on in place (the lowering's
%% ir_arg_in_place/4, its statement expression's own name): `left() = right();' over `S &operator=(S)' called left() first.
cpp_rhs_first(call(F, [A, B]), E) :- \+ cpp_fixed_operand(A), \+ cpp_fixed_operand(B), F = id(Name), atom(Name),
    ccl_declared(Name, fn(_, [_, P2|_], _)), ( P2 = param(PT0, _) ; P2 = param(PT0, _, _) ), once(ccl_resolve_type(PT0, PT)),
    ( PT = ref(_, _) ; PT = rref(_, _) ; PT = ptr(_, _) ; ccl_is_arith(PT) ), !,
    ccl_gensym('$rhs', N), ccl_declare(N, PT0),
    E = stmt_expr(block([declaration(0, none, PT0, [var(N, PT0, B)]), expr(0, call(F, [A, id(N)]))])).
cpp_rhs_first(call(F, [addr(X), B]), E) :- \+ cpp_fixed_operand(X), F = id(Name), atom(Name),
    ccl_declared(Name, fn(_, [_, P2|_], _)), ( P2 = param(PT0, _) ; P2 = param(PT0, _, _) ), once(ccl_resolve_type(PT0, PT)), cpp_class_of_type(PT, _),
    (   B = stmt_expr(block(Is)), append(Ss, [expr(L, id(T))], Is), Ss \== [], atom(T), ( sub_atom(T, 0, _, _, '$tmp') ; sub_atom(T, 0, _, _, '$copy') ) -> true
    ;   B = call(_, _), L = 0, ccl_gensym('$tmp', T), ccl_declare(T, PT0), Ss = [declaration(0, none, PT0, [var(T, PT0, B)])] ),   % a call's value, built in a local of its own through the hidden pointer
    catch(ccl_type_of(X, XT0), _, fail), XT0 \== unknown, ccl_unref(XT0, XT), !,
    ccl_gensym('$lhs', N), RT = ref([], XT), ccl_declare(N, RT),
    append(Ss, [declaration(0, none, RT, [var(N, RT, X)]), expr(0, call(F, [addr(id(N)), stmt_expr(block([expr(L, id(T))]))]))], Js), E = stmt_expr(block(Js)).
cpp_rhs_first(E, E).
%% an operand whose place or value nothing else that is evaluated can change: a name, a literal, `*this', a member, a cast or
%% the address of one of these
cpp_fixed_operand(E) :- atomic(E), !.
cpp_fixed_operand(id(_)) :- !.
cpp_fixed_operand(deref(id(this))) :- !.
cpp_fixed_operand(arrow(id(this), _)) :- !.
cpp_fixed_operand(addr(X)) :- !, cpp_fixed_operand(X).
cpp_fixed_operand(member(X, _)) :- !, cpp_fixed_operand(X).
cpp_fixed_operand(move(X)) :- !, cpp_fixed_operand(X).
cpp_fixed_operand(cast(_, X)) :- !, cpp_fixed_operand(X).
cpp_fixed_operand(ccast(_, _, X)) :- !, cpp_fixed_operand(X).
cpp_fixed_operand(E) :- functor(E, F, 1), memberchk(F, [int, uint, long, ulong, big, float, ldbl, chr, wchr, u8chr, u16chr, u32chr, str, wstr, u8str, u16str, u32str, sizeof_type, alignof_type, alignof_expr, imag, imagf, imagl]), !.
cpp_implicit_assign_(C, Kind, Name) :- '$cpp_implicit_assign'(C, Kind, Name), !.
cpp_implicit_assign_(C, Kind, Name) :- cpp_class_l(C, cls(Base, Data, _, Defaults, _)), ( \+ cpp_written_copy_assign(C) -> true ; Kind == copy -> cpp_sdecl(C, copy_assign, default) ; cpp_sdecl(C, move_assign, default) ),
    \+ cpp_holds_uncloned(base([], [typedef(C)])),
    ( Kind == copy -> cpp_copy_src_ref(C, PT) ; PT = rref([], base([], [typedef(C)])) ),   % (1.6.283, as the copy constructor's)
    cpp_assign_part_stmts(C, Base, Data, Kind, '$src', Stmts),   % THE BASE SUB-OBJECTS FIRST, each through its own assignment (0.135; [class.copy.assign]/12): the memberwise assignment took the class's own members alone, and a base's string was never copied
    Ps = [param(PT, '$src')], M = method(0, [implicit], ref([], base([], [typedef(C)])), operator('='), Ps, false, block(Stmts0)), append(Stmts, [return(0, deref(id(this)))], Stmts0),
    cpp_mangle(C, operator('='), Ps, Name),
    assertz('$cpp_implicit_assign'(C, Kind, Name)), cpp_trace(implicit_assign(C, Kind)),
    ( cpp_lib_class(C) -> Lib = yes ; Lib = no ),
    \+ \+ cpp_as_lib(Lib, ( cpp_isolated(cpp_in_class(C, ( cpp_declare_members([M], C), cpp_member_fns([M], C, Base, Defaults, Fns) ))), cpp_add_instance_items(Fns) )).
cpp_assign_part_stmts(C, Base, Data, Kind, S, Stmts) :-
    findall(BC-expr(0, assign('=', Dst, Src)), ( cpp_assign_base_slot(C, Base, BN, BC), cpp_assign_base_dst(C, BC, BN, Dst), ( BN == '$none' -> cpp_empty_base_src(BC, Kind, S, Src) ; cpp_memberwise_base_src(C, BC, Kind, S, member(id(S), BN), Src) ) ), BPs),
    ( catch(cpp_bases_written(C, WBs), _, fail) -> findall(DB, member(DB-_, WBs), DBs) ; DBs = [] ), findall(St, ( member(B1, DBs), member(B2-St, BPs), B2 == B1 ), BS1), findall(St, ( member(B2-St, BPs), \+ memberchk(B2, DBs) ), BS2), append(BS1, BS2, BStmts),   % in the order of their declaration (1.6.294; [class.copy.assign]/12), not the table's base first
    findall(St, ( member(member(MT, N, _), Data), N \== '$vptr', N \== anon, cpp_memberwise_assign(MT, arrow(this, N), member(id(S), N), Kind, St) ), MStmts), append(BStmts, MStmts, Stmts).
%% AN ARRAY MEMBER IS ASSIGNED ELEMENT BY ELEMENT (1.6.196; [class.copy.assign]/12: "if the member is an array, each element is
%% assigned, in the manner appropriate to the element type"), its bytes where the element's assignment is trivial: `struct P { M arr[2]; };'
%% copied the bytes whatever M's operator= does, and with a destructor `p = q' was `array type 'M[2]' is not assignable'
cpp_memberwise_assign(MT, D, S, Kind, St) :- catch(ccl_resolve_type(MT, arr(NE, ET)), _, fail), catch(ccl_const_eval(NE, K), _, fail), integer(K), !,
    (   ( cpp_elem_class(ET, EC), ( cpp_dtor(EC, _) ; cpp_written_copy_assign(EC) ; cpp_assigns_parts(EC) ) ; cpp_holds_owners(ET) )
    ->  ccl_gensym('$i', I), SzT = base([], [unsigned, long]), cpp_memberwise_assign(ET, index(D, id(I)), index(S, id(I)), Kind, St1),
        St = for(0, decl(SzT, [var(I, SzT, int(0))]), bin('<', id(I), int(K)), preinc(id(I)), block([St1]))
    ;   St = expr(0, call(id('__builtin_memcpy'), [addr(D), addr(S), sizeof_type(MT)])) ).
cpp_memberwise_assign(MT, D, S, Kind, expr(0, assign('=', D, Src))) :- cpp_instance_src(Kind, MT, S, Src), !.   % an instance's object (1.6.214)
cpp_memberwise_assign(_, D, S, Kind, expr(0, assign('=', D, Src))) :- cpp_memberwise_src(Kind, S, Src).
%% ... AND A CLASS ONE OF WHOSE PARTS WRITES ITS OWN ASSIGNMENT IS ASSIGNED PART BY PART (1.6.196; [class.copy.assign]/9 and /12: the implicit
%% assignment is trivial only where each base's and each member's is), a base, a member or an array's element, at any depth: `struct W {
%% M m; int k; };' with no destructor was copied by its bytes, and M's operator= never ran. The program's classes alone: a library class
%% whose parts assign writes its own
%% ... and a library class's (1.6.294): std::variant's two are `= default' over bases that write theirs, and `a = b' over one of a class with no destructor copied the bytes
cpp_assigns_parts(C) :- atom(C), ( cpp_lib_class(C) -> ( '$cpp_asparts'(C, V) -> true ; ( cpp_assigns_parts_(C) -> V = yes ; V = no ), assertz('$cpp_asparts'(C, V)) ), V == yes ; cpp_assigns_parts_(C) ).
cpp_assigns_parts_(C) :- cpp_class_l(C, cls(B, Data, _, _, _)),
    (   B \== none, P = B ; '$cpp_extra'(C, Es), member(P, Es) ; member(member(MT, N, _), Data), N \== '$vptr', N \== anon, ( cpp_class_of_type(MT, P) -> true ; catch(ccl_resolve_type(MT, arr(_, ET)), _, fail), cpp_elem_class(ET, P) ) ),
    P \== C, ( cpp_written_copy_assign(P) ; cpp_assigns_parts(P) ), !.
%% the base sub-objects a memberwise assignment assigns: the first base's where it has one (a virtual one where the table puts
%% it), each later base's with storage
cpp_assign_base_slot(_, Base, '$base', Base) :- Base \== none, \+ cpp_empty_class(Base).
cpp_assign_base_slot(_, Base, '$none', Base) :- Base \== none, cpp_empty_assigns(Base).   % an EMPTY one that writes its assignment (1.6.196)
cpp_assign_base_slot(C, _, Slot, B) :- cpp_extra_slots(C, ESs), member(B-Slot, ESs), ( Slot == '$none' -> cpp_empty_assigns(B) ; true ).
cpp_empty_assigns(B) :- cpp_empty_class(B), \+ cpp_lib_class(B), ( cpp_written_copy_assign(B) -> true ; cpp_assigns_parts(B) ), !.   % (or one over such a base, 1.6.294)
cpp_assign_base_dst(C, B, Slot, ccast(static, ref([], base([], [typedef(B)])), deref(id(this)))) :- ( Slot == '$none' -> true ; '$cpp_nv_base'(C, B) ), !.   % a diamond's path: the object as the base (its slot is the `.nv' struct)
cpp_assign_base_dst(_, _, Slot, arrow(this, Slot)).
%% A CLASS WITH A TABLE POINTER, its own or a base's, or a virtual base, has no trivial copy assignment ([class.copy.assign]/9):
%% its implicit one copies the members and leaves the table pointer alone (0.135). Assigned as its bytes, `B &r = d; r = b;'
%% gave d the table of B and `r.f()' called B::f, a defect since 0.34; the byte copy now writes the data size alone, too.
cpp_dynamic_class(C) :- ( cpp_polymorphic(C) -> true ; '$cpp_vbase'(C) -> true ; '$cpp_lvb'(C, _, _) ).   % a later virtual base too (0.172)
cpp_extra_method(C, M, Args, Name, Hops) :- '$cpp_extra'(C, Es), member(E, Es), cpp_method(E, M, Args, Name, Hops0), !,   % an EMPTY base has no sub-object: the object's own address is the base's; one WITH storage is reached through its slot
    ( '$cpp_base_slot'(C, E, Slot) -> Hops = [Slot|Hops0] ; Hops = Hops0 ).
%% an abstract class (a pure virtual method no class of the chain overrides) is declared, never constructed
cpp_not_abstract(C) :- ( nb_current('$cpp_base_ctor', yes) -> true   % a BASE sub-object of an abstract class is constructed by every derived class ([class.abstract]/6: only a complete object of it is ill-formed) -- libc++'s __shared_ptr_emplace over __shared_weak_count
    ; cpp_abstract_class(C) -> ( nb_getval('$cpp_in_lib', no) -> cpp_refuse_prog(abstract_new(C)) ; cpp_refuse(0, pure_virtual(C)) ) ; true ).   % the program's, in clang++'s words (1.6.76)
%% ONE TEST for an abstract class, asked by the construction above and by the trait `__is_abstract' (0.112: the trait
%% asked only for a slot nothing implements, and the pure declaration counts as its implementation since 0.99, so
%% `std::is_abstract_v' was false for every class -- test/cpp/run/abstracttrait.cpp)
cpp_abstract_class(C) :- cpp_class_l(C, cls(_, _, _, _, Slots)), member(slot(M, K, _, _, _), Slots), ( \+ cpp_slot_impl(C, M, K, _) ; cpp_slot_pure(C, M, K) ), !.
%% ... AND A PURE FUNCTION OF A LATER OR A VIRTUAL BASE, which no slot of the class's own table holds ([class.abstract]/4; 1.6.214): `struct Y { virtual void y() =
%% 0; }; struct D : X, Y { }; D d;' and `struct W : virtual V' were made with no word, their table's place null; the program's classes
cpp_abstract_class(C) :- atom(C), catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail), memberchk(dtor(_, _, pure), Ms), !.   % `virtual ~S() = 0;' alone, which each derived class overrides ([class.abstract]/3; 1.6.214)
cpp_abstract_class(C) :- nb_getval('$cpp_in_lib', no), atom(C), \+ cpp_lib_class(C), cpp_virtual_later(C, 12), cpp_virtuals(C, 12, Es), memberchk(e(_, _, _, pure), Es), !.
cpp_virtual_later(C, D) :- D > 0, ( '$cpp_vbase'(C) -> true ; '$cpp_extra'(C, [_|_]) -> true ; cpp_class_l(C, cls(B, _, _, _, _)), atom(B), B \== none, D1 is D - 1, cpp_virtual_later(B, D1) ), !.
%% the virtual functions of a class with their final overriders, e(Key, Name, Line, pure or impl): its bases' in their order, each replaced where
%% the class declares it again ([class.virtual]/2), then its own; one whose types have no key is one of its name, its count and its qualifier
cpp_virtuals(C, D, Es) :- D > 0, D1 is D - 1, cpp_class(C, cls(_, _, Ms, _, _, _)), !, ( catch(cpp_direct_bases(C, Bs), _, fail) -> true ; Bs = [] ), cpp_virtuals_of(Bs, D1, [], Es0),
    findall(m(k(N, A, K, Q), L, V, P), ( member(method(L, Qs, _, N, Ps, Va, _), Ms), length(Ps, A), ( catch(cpp_in_class(C, cpp_slot_key_of(N, Qs, Ps, Va, K0)), _, fail) -> K = K0 ; K = Ps ), ( memberchk(const, Qs) -> Q = const ; Q = plain ),
                                                  ( memberchk(virtual, Qs) -> V = yes ; V = no ), ( memberchk(pure, Qs), \+ memberchk(deleted, Qs) -> P = pure ; P = impl ) ), Os), cpp_virtuals_own(Os, Es0, Es).
cpp_virtuals(_, _, []).
cpp_virtuals_of([], _, Es, Es).
cpp_virtuals_of([B|Bs], D, Es0, Es) :- ( atom(B) -> cpp_virtuals(B, D, Es1) ; Es1 = [] ), findall(E, ( member(E, Es1), \+ memberchk(E, Es0) ), Es2), append(Es0, Es2, Es3), cpp_virtuals_of(Bs, D, Es3, Es).
cpp_virtuals_own([], Es, Es).
cpp_virtuals_own([m(K, L, V, P)|Os], Es0, Es) :- K = k(N, _, _, _),
    ( memberchk(e(K, _, _, _), Es0) -> K1 = K ; K1 = none ),   % by its signature alone (1.6.214, cpp_slot_key_of/5)
    (   K1 == none -> ( ( V == yes ; P == pure ) -> append(Es0, [e(K, N, L, P)], Es1) ; Es1 = Es0 )
    ;   findall(E, ( member(E0, Es0), ( E0 = e(K4, _, _, _), K4 == K1 -> E = e(K, N, L, P) ; E = E0 ) ), Es1) ),
    cpp_virtuals_own(Os, Es1, Es).
cpp_base_ctor(B, BArgs, BName) :- nb_setval('$cpp_base_ctor', yes),
    ( catch(cpp_ctor(B, BArgs, BName), E, ( nb_setval('$cpp_base_ctor', no), throw(E) )) -> nb_setval('$cpp_base_ctor', no) ; nb_setval('$cpp_base_ctor', no), fail ).
%% ... and a data member's, whose words name the field (1.6.214, cpp_ctor_open/2)
cpp_field_ctor(C, Args, Name) :- ( nb_current('$cpp_base_ctor', B0) -> true ; B0 = no ), nb_setval('$cpp_base_ctor', field),
    ( catch(cpp_ctor(C, Args, Name), E, ( nb_setval('$cpp_base_ctor', B0), throw(E) )) -> nb_setval('$cpp_base_ctor', B0) ; nb_setval('$cpp_base_ctor', B0), fail ).
cpp_slot_pure(C, M, K) :- cpp_class(C, cls(B, _, Ms, _, _, _)),   % the slot's implementation is the PURE declaration itself ([class.abstract]; 0.99: cpp_slot_impl answered it as an implementation, so an abstract class was constructed and the link named nothing)
    ( cpp_slot_method(C, Ms, M, K, Qs, _) -> memberchk(pure, Qs), \+ memberchk(deleted, Qs) ; B \== none, cpp_slot_pure(B, M, K) ).
cpp_slot_deleted(C, M, K) :- cpp_class(C, cls(B, _, Ms, _, _, _)), ( cpp_slot_method(C, Ms, M, K, Qs, _) -> memberchk(deleted, Qs) ; B \== none, cpp_slot_deleted(B, M, K) ).   % (1.6.284)
cpp_ctor(C, Args, _) :- cpp_deleted_ctor_check(C, Args), cpp_ctor_access_check(C, Args), cpp_void_ctor_check(C, Args), cpp_plain_ctor_check(C, Args), fail.   % a deleted constructor the arguments choose, or a deleted copy, is refused first (0.257); a void argument fits none (1.6.14)
cpp_ctor(C, _, _) :- \+ nb_current('$cpp_base_ctor', yes), '$cpp_bad_layout'(C, V), !, cpp_refuse(0, empty_virtual_base_moved(C, V)).   % A COMPLETE OBJECT OF A CLASS THIS MODEL LAYS OTHERWISE than the ABI (0.235; cpp_empty_vbases_laid/3): refused by name where it is built
cpp_ctor(C, Args, Name) :- cpp_ics_ctor(C, Args, V), V \= best(own(_)), \+ ( V == none, \+ nb_current('$cpp_uneval', yes) ), !, cpp_ics_ctor_go(V, C, Args, Name).   % by the implicit conversion sequences, each type told (1.6.295)
cpp_ctor(C, Args, Name) :- nb_getval('$cpp_in_lib', no), atom(C), \+ cpp_lib_class(C), once(( cpp_listed_arg(Args) ; cpp_ell_ctors(C, Args) )), \+ nb_current('$cpp_copy_init', C), cpp_not_abstract(C), catch(cpp_ctor_lists(C, Args, V), _, fail), !,   % braced arguments ranked, as a function's (1.6.250)
    ( V = best(c(plain, Ps)) -> cpp_ell_list_check(Ps, Args, constructor), cpp_class(C, cls(_, _, Ms, _, _, _)), nb_setval('$cpp_copy_init', none), cpp_ctor_acc_ok(C, Ps), cpp_inherited_pick_check(C, Ms, Ps), cpp_list_ctor_narrow(C, Ps, Args), cpp_mangle(C, C, Ps, Name), cpp_use_member(C, Name) ; V = best(_) -> cpp_member_template_ctor(C, Args, Name) ; V = tie(Ts) -> cpp_lists_tied(ctor(C, direct), C, Ts, Args) ; V = own(Ts) -> cpp_list_copy_tied(C, Ts, Args)
    ; cpp_ctor_notes(call, C, Args, Ns), cpp_noted(no_matching_ctor(C), Ns, W), cpp_refuse_prog(W) ).
cpp_ctor(C, [E0], Name) :- cpp_own_by_tmpl(C, E0), catch(( nb_current('$cpp_own_init', C) -> cpp_as_copy_init(C, cpp_member_template_ctor(C, [E0], Name)) ; cpp_member_template_ctor(C, [E0], Name) ), error(not_lowered(_), _), fail), !.   % ... but where a constructor template serves it better (1.6.283)
cpp_ctor(C, [E0], Name) :- ( E0 = move(E) -> true ; E = E0 ), cpp_own_value(E, C, Cat), !,   % THE CLASS'S OWN VALUE takes its COPY or MOVE constructor, written or implicit, and never another constructor taking a class ([over.best.ics]): `ostreambuf_iterator(ostream_type &)' had taken an ostreambuf_iterator in the copy road's aggregate, and the stream buffer's pointer was the iterator's bytes
    cpp_not_abstract(C), ( Cat == lvalue, E0 \= move(_), cpp_lib_copy_gone(C) -> cpp_gone_note(implicit_copy, copy, C, C), cpp_refuse_prog(deleted_call(implicit_copy, C, none)) ; true ),
    (   cpp_class(C, cls(_, _, Ms, _, _, _)), cpp_copy_cands(C, Ms, Cands0), Cands0 \== [], cpp_copy_order(E0, Cands0, Cands)
    ->  cpp_as_callee(C, cpp_pick(Cands, [E0], Ps)), cpp_ctor_acc_ok(C, Ps), cpp_mangle(C, C, Ps, Name), cpp_use_member(C, Name)
    ;   ( ( E0 = move(_) ; Cat == rvalue ) -> cpp_implicit_rvalue_kind(C, Kind) ; Kind = copy ), cpp_implicit_copy_ctor(C, Kind, Name) ).
cpp_ctor(C, Args, Name) :- cpp_ctor_tmpl_asked(C, Args), cpp_ctor_set_tmpl(C, Args), catch(cpp_member_template_ctor(C, Args, Name), error(not_lowered(_), _), fail), !.   % ... the constructors and the constructor templates ranked as one set (1.6.219)
cpp_ctor(C, Args, Name) :- cpp_ctor_tmpl_asked(C, Args),
    length(Args, N),   % A CONSTRUCTOR TEMPLATE WHOSE INSTANCE TAKES THE ARGUMENTS EXACTLY IS BETTER THAN A CONSTRUCTOR THAT CONVERTS THEM (1.6.214; [over.match.best]/2.1): `Bx<double> d = b;' of a Bx<int> over `Bx(T)' and `template <class U> Bx(const Bx<U> &)' was made of b's conversion to int, with no word
    cpp_class(C, cls(_, _, Ms, _, _, _)), once(( member(ctor(_, Qs0, Ps0, _, _), Ms), cpp_ctor_takes(Qs0, Ps0, N) )), \+ ( member(ctor(_, Qs1, Ps1, _, _), Ms), cpp_ctor_open(C, Qs1), cpp_exact_count(Ps1, N, none, Ps2), cpp_as_callee(C, cpp_exact_params(Ps2, Args)) ),
    catch(cpp_member_template_ctor(C, Args, exact, Name), error(not_lowered(_), _), fail), !.
cpp_ctor(C, Args, Name) :- \+ cpp_derived_by_conv(C, Args),
    cpp_not_abstract(C), cpp_class(C, cls(_, _, Ms, _, _, _)), length(Args, N),
    cpp_as_callee(C, findall(Ps, ( member(ctor(_, Qs, Ps, _, _), Ms), cpp_ctor_takes(Qs, Ps, N), cpp_ctor_open(C, Qs), cpp_method_viable(C, Qs, Ps), cpp_args_fit(Ps, Args) ), Cands0)), Cands0 \== [], !, cpp_ctor_left(C, Args, Cands0, Cands), ( nb_current('$cpp_copy_init', C) -> How = copy ; How = direct ), nb_setval('$cpp_copy_init', none),   % in its own class, as above; a constructor whose trailing requires-clause is unmet is no candidate (0.112, 0.110's rule for a method)
    cpp_as_callee(C, cpp_ctor_pick(C, How, Cands, Args, Ps)), cpp_ctor_acc_ok(C, Ps), cpp_inherited_pick_check(C, Ms, Ps), cpp_list_ctor_narrow(C, Ps, Args), cpp_mangle(C, C, Ps, Name), cpp_use_member(C, Name).
cpp_ctor(C, Args, Name) :- \+ ( Args = [E], cpp_class_of_type_of(E, C) ), cpp_member_template_ctor(C, Args, Name), !.   % a constructor template, deduced -- never for the class's own value: that is the copy (implicit, or the class's own), as C++ prefers the non-template
cpp_ctor(C, [E0], Name) :- ( E0 = move(E) -> cpp_implicit_rvalue_kind(C, Kind) ; E = E0, Kind = copy ), cpp_class_of_type_of(E, C), \+ cpp_written_copy_ctor(C), !,   % THE IMPLICIT COPY (OR MOVE) CONSTRUCTOR, memberwise, made on demand ([class.copy.ctor]): optional's `__optional_iterator_base' inherits its base's constructors, which brings no copy constructor, and the memberwise copy of `optional' asked its base for one
    cpp_implicit_copy_ctor(C, Kind, Name).
%% ... AND A DERIVED OBJECT COPIES ITS BASE SUB-OBJECT through it ([dcl.init]/17.6.2, the reference binding to the base;
%% 0.135): `B b = d;' over a D derived from B, where B writes no copy constructor (a written one takes it above, by the fit),
%% was `no_constructor(B, 1)' -- the implicit copy asked the argument to be of the class itself. The copy stores B's own table.
cpp_ctor(C, [E0], Name) :- ( E0 = move(E) -> true ; E = E0 ), ( cpp_class_of_type_of(E, D) -> true ; cpp_init_arg_class(E, D) ), D \== C, cpp_derives(D, C),   % (as written too, 1.6.214: `struct D { V m = U(); };')
    \+ ( cpp_class(C, cls(_, _, Ms, _, _, _)), member(ctor(_, _, Ps, _, _), Ms), cpp_copy_or_move(C, Ps) ), !,
    cpp_not_abstract(C), ( E0 = move(_) -> cpp_implicit_rvalue_kind(C, Kind) ; cpp_arg_lvalue(E) -> Kind = copy ; cpp_implicit_rvalue_kind(C, Kind) ), cpp_implicit_copy_ctor(C, Kind, Name).
cpp_ctor(C, Args, Name) :-                                                                      % nothing fitted, no template held: the arity alone, as it always was
    cpp_not_abstract(C), cpp_class(C, cls(_, _, Ms, _, _, _)), length(Args, N),
    cpp_as_callee(C, findall(Ps, ( member(ctor(_, Qs, Ps, _, _), Ms), cpp_ctor_takes(Qs, Ps, N), cpp_ctor_open(C, Qs), cpp_method_viable(C, Qs, Ps), cpp_args_no_clash(Ps, Args) ), Cands0)), Cands0 \== [], !, cpp_ctor_left(C, Args, Cands0, Cands), ( nb_current('$cpp_copy_init', C) -> How = copy ; How = direct ), nb_setval('$cpp_copy_init', none),
    cpp_as_callee(C, cpp_ctor_pick(C, How, Cands, Args, Ps)), cpp_inherited_pick_check(C, Ms, Ps), cpp_mangle(C, C, Ps, Name), cpp_use_member(C, Name).
cpp_ctor(C, [], Name) :- cpp_implicit_ctor_needed(C), cpp_dctor_said(C), cpp_mangle(C, C, [], Name), cpp_impl_made(C, ctor).
%% A PLAIN CLASS'S IMPLICIT DEFAULT CONSTRUCTOR AND DESTRUCTOR OVER AN INSTANCE OF THE PROGRAM'S CLASS TEMPLATE ARE MADE WHERE THEY ARE FIRST USED (1.6.285; [class.default.ctor]/4, [class.dtor]/12): made with the
%% class, they made the instance's members too, so `struct X : B<int> {};' over a B whose constructor cannot be compiled for an int was refused where nothing makes an X, and a registry's object that only
%% B<X>'s constructor names was made in a program with no X. A class with a table, whose slots are made with it, and one of a library stay as they were
%% ... and a library instance's over a class of the program with no default constructor (1.6.288; [class.default.ctor]/5): `std::vector<int, CA<int>> v(CA<int>{&n});' was `member_not_constructed', since the split
%% buffer's `= default' constructor was made with its class and asked its layout's
cpp_impl_waits(ctor, L, C, Base, Defaults) :- cpp_lib_class(C), catch('$cpp_inst'(C, inst(_, As)), _, fail), member(A, As), compound(A), catch(cpp_class_of_type(A, AC), _, fail), atom(AC), \+ cpp_lib_class(AC), catch(( cpp_has_ctors(AC), \+ cpp_default_ctor_exists(AC) ), _, fail), !,
    assertz('$cpp_impl_wait'(C, ctor, L, Base, Defaults)).
cpp_impl_waits(K, L, C, Base, Defaults) :- nb_getval('$cpp_in_lib', no), \+ '$cpp_inst'(C, _), \+ cpp_lib_class(C), \+ cpp_has_table(C), \+ '$cpp_vb_holder'(C, _), \+ '$cpp_vbase'(C), cpp_impl_part(C), !, assertz('$cpp_impl_wait'(C, K, L, Base, Defaults)).
%% ... and a library's nested class's that holds an object of the class around it, which is registered after it (1.6.290): `std::filesystem::path::iterator' holds a path, and `~iterator() = default' was needed by no one
%% then, so a named iterator of a path, and a range-based for over one, was `not lowered yet: undeclared('path.iterator.dtor.0')'
cpp_impl_enclosed(K, L, C, Base, Defaults) :- cpp_lib_class(C), catch(cpp_enclosing(C, E), _, fail), cpp_class_l(C, cls(_, Data, _, _, _)), member(member(T, _, _), Data), ( T = arr(_, T1) -> true ; T1 = T ), T1 = base(_, [typedef(M)]), M == E, !, assertz('$cpp_impl_wait'(C, K, L, Base, Defaults)).
cpp_impl_part(C) :- catch(cpp_direct_bases(C, Bs), _, fail), member(B, Bs), atom(B), cpp_impl_part_(B), !.
cpp_impl_part(C) :- cpp_class_l(C, cls(_, Data, _, _, _)), member(member(T, _, _), Data), cpp_elem_class(T, B), atom(B), cpp_impl_part_(B), !.
cpp_impl_part_(B) :- ( '$cpp_inst'(B, _) -> \+ cpp_lib_class(B) ; '$cpp_impl_wait'(B, _, _, _, _) ), !.
%% ... AND ONE OF A LIBRARY CLASS THAT CANNOT BE MADE WHERE THE CLASS IS REGISTERED (1.6.290): std::filesystem::path is registered where a candidate of a std::string's call names it, in the middle of the string's own
%% members, and its destructor asked one that was being made: the class was left with no struct of its own, `no member named '__stashed_elem_' in 'path::iterator''. It is made where a use asks it
cpp_impl_left(K, L, C, Base, Defaults, Fns) :- cpp_lib_class(C), \+ '$cpp_inst'(C, _), catch(( cpp_in_class(C, cpp_impl_fns(K, L, C, Base, Defaults, Fns0)) -> R = made(Fns0) ; R = none ), error(not_lowered(_), _), R = left), ( R = made(Fns) -> true ; R == left, assertz('$cpp_impl_wait'(C, K, L, Base, Defaults)), Fns = [] ), !.
cpp_impl_made(C, K) :- '$cpp_impl_wait'(C, K, L, Base, Defaults), !, retractall('$cpp_impl_wait'(C, K, _, _, _)), ( K == ctor -> cpp_mangle(C, C, [], N) ; atomic_list_concat([C, '.dtor.0'], N) ),
    nb_getval('$cpp_making', M0), nb_setval('$cpp_making', [implicit(N), N|M0]),   % (what it asks is asked at the class's line, by nothing: clang's notes)
    cpp_lazy_lib(C, Lib),
    (   catch(\+ \+ cpp_as_lib(Lib, cpp_at_line(L, ( cpp_isolated(cpp_in_class(C, cpp_impl_fns(K, L, C, Base, Defaults, Fns))), ( Lib == no -> cpp_note_inline_defs(Fns), cpp_own_fns(Fns) ; true ), cpp_add_instance_items(Fns) ))), E, ( nb_setval('$cpp_making', M0), assertz('$cpp_impl_wait'(C, K, L, Base, Defaults)), throw(E) )) -> nb_setval('$cpp_making', M0)
    ;   nb_setval('$cpp_making', M0), cpp_refuse(0, member_not_emitted(N)) ).
cpp_impl_made(_, _).
cpp_impl_fns(ctor, L, C, Base, Defaults, Fns) :- cpp_implicit_ctor(L, C, Base, Defaults, Fns), cpp_mangle(C, C, [], N), cpp_instance_note(N, C), assertz('$cpp_implicit_ctor'(N)).
cpp_impl_fns(dtor, L, C, _, _, Fns) :- cpp_implicit_dtor(L, C, Fns), cpp_nx_note_dtor(C, Fns).
%% A DEFAULT CONSTRUCTOR OF A CLASS TEMPLATE'S INSTANCE THAT NOTHING USES IS NEVER DEFINED (1.6.284; [class.default.ctor]/4, [temp.inst]/3): `template <class T> struct O { T v{}; O() = default; O(int t) : v(t) {} };'
%% over a T with no default constructor was refused where the instance was made, `no matching constructor for initialization of 'Ex''. The word is kept, and said where a use asks for the constructor
cpp_inst_dctor(L, C, Base, Defaults, Fns) :- nb_getval('$cpp_in_lib', no), '$cpp_inst'(C, _), \+ cpp_lib_class(C), !, ( '$cpp_sdecl_line'(C, ctor0, _, LC) -> true ; LC = L ), ( nb_current('$cpp_dctor_at', At) -> true ; At = none ), nb_setval('$cpp_dctor_at', LC),
    (   catch(cpp_implicit_ctor(L, C, Base, Defaults, Fns0), error(not_lowered(W), Wh), true) -> nb_setval('$cpp_dctor_at', At), ( var(W) -> Fns = Fns0 ; Wh = where(_, line(LW)) -> assertz('$cpp_dctor_bad'(C, LC, LW, W)), Fns = [] ; throw(error(not_lowered(W), Wh)) ) ; nb_setval('$cpp_dctor_at', At), fail ).
cpp_inst_dctor(L, C, Base, Defaults, Fns) :- cpp_implicit_ctor(L, C, Base, Defaults, Fns).
cpp_dctor_said(C) :- '$cpp_dctor_bad'(C, _, LW, _), cpp_class_spec_own(C), cpp_class(C, cls(_, _, Ms, _, _, _)), memberchk(dmi_line(_, LW), Ms), !.   % an explicit specialization's own, said where it is defined (1.6.285)
cpp_dctor_said(C) :- '$cpp_dctor_bad'(C, LC, LW, W0), !, ( W0 = with_notes(W, Ns0) -> true ; W = W0, Ns0 = [] ), dr_class_spelled(C, S), cpp_bare_name(S, B0), ( sub_atom(B0, I, 1, _, '<') -> sub_atom(B0, 0, I, _, B) ; B = B0 ),
    ( nb_current('$cpp_dctor_at', LU), integer(LU) -> true ; nb_current('$cpp_line', LU) -> true ; LU = 0 ), E = 'in evaluation of exception specification for \'',
    (   append(N1, Ns1, Ns0), last(N1, n(_, [E|_])), \+ member(n(_, [E|_]), Ns1) -> true   % ... a base's or a member's, which its own constructor's evaluation asked
    ;   cpp_class(C, cls(_, _, Ms, _, Ds, _)), member(M-_, Ds), ( memberchk(dmi_line(M, LW), Ms) -> true ; Ds = [_] ) -> N1 = [n(LC, ['in instantiation of default member initializer \'', S, '::', M, '\' requested here'])], Ns1 = Ns0
    ;   N1 = [], Ns1 = Ns0 ),
    append(N1, [n(LU, [E, S, '::', B, '\' needed here'])|Ns1], Ns), cpp_refuse(LW, with_notes(W, Ns)).
cpp_dctor_said(_).
%% A COPY-INITIALIZATION AND AN IMPLICIT CONVERSION ASK NO EXPLICIT CONSTRUCTOR ([over.match.copy]/1.1, [class.conv.ctor]/2; 1.6.196):
%% `A a = 1;', an argument, a return, a member's `= 7' and an item, over `explicit A(int)' beside `A(long)', take the second, as
%% clang++ does; each took the exact one, the explicit, with no word, and with the explicit one alone each was built. The class
%% whose constructor is asked so is '$cpp_copy_init', set around the choice alone (cpp_copy_ctor/3) and put back where a candidate is
%% chosen: a constructor template's body, made by the choice, has direct-initializations of its own
cpp_ctor_open(C, Qs) :- ( nb_current('$cpp_copy_init', C) -> \+ cpp_is_explicit(C, Qs) ; true ).
cpp_implicit_ctor(C, Args, Name) :- nb_getval('$cpp_in_lib', no), Args = [A], ( A = move(X) -> true ; X = A ), \+ catch(cpp_own_value(X, C, _), _, fail), !, \+ cpp_ctor_none(copy, C, Args),
    cpp_as_copy_init(C, cpp_ctor(C, Args, Name)).
cpp_implicit_ctor(C, Args, Name) :- nb_getval('$cpp_in_lib', no), !, ( nb_current('$cpp_own_init', W) -> true ; W = none ), nb_setval('$cpp_own_init', C),   % the class's own value for a copy-initialization, which no explicit constructor template serves (1.6.283, cpp_own_by_tmpl/2)
    ( catch(cpp_ctor(C, Args, Name), E, ( nb_setval('$cpp_own_init', W), throw(E) )) -> nb_setval('$cpp_own_init', W) ; nb_setval('$cpp_own_init', W), fail ).
cpp_implicit_ctor(C, Args, Name) :- cpp_ctor(C, Args, Name).
cpp_as_copy_init(C, G) :- ( nb_current('$cpp_copy_init', W) -> true ; W = none ), nb_setval('$cpp_copy_init', C),
    ( catch(G, E, ( nb_setval('$cpp_copy_init', W), throw(E) )) -> nb_setval('$cpp_copy_init', W) ; nb_setval('$cpp_copy_init', W), fail ).
%% ... an object's constructor by its initializer's form: `= E' is a copy-initialization, `(...)' and `{...}' a direct one
cpp_init_ctor(I, C, Args, Name) :- ( I \= ctor(_), I \= init(_), I \== none -> cpp_implicit_ctor(C, Args, Name) ; cpp_ctor(C, Args, Name) ).
%% A COPY-LIST-INITIALIZATION THAT CHOOSES AN EXPLICIT CONSTRUCTOR IS ILL-FORMED ([over.match.list]/1; 1.6.214): `A a = {"x"};', `return {"x"};', an element's `{"x"}' and
%% `a = {"x"};' over `explicit A(const char *)' were built, with no word: `chosen constructor is explicit in copy-initialization' with the constructor's note. Asked of a class of
%% the program's that has an explicit constructor alone. Items are walked unevaluated; an array's and an aggregate's items that are lists are copy-initialized each
cpp_explicit_vars(_, L, Sto, Vs) :- nb_getval('$cpp_in_lib', no), \+ memberchk(Sto, [extern, typedef]), member(var(N0, T, none), Vs), catch(once(ccl_resolve_type(T, R)), _, fail), ( R = ref(_, _) ; R = rref(_, _) ), !,   % A REFERENCE WITH NO INITIALIZER ([dcl.init.ref]/3; 1.6.214)
    ( N0 = scoped(_, N) -> true ; N = N0 ), cpp_refuse(L, ref_var_no_init(N)).
cpp_explicit_vars(Ctx, L, Sto, Vs) :- ( nb_getval('$cpp_in_lib', no), Sto \== typedef, member(var(N, T, I), Vs), nonvar(I), I = init(Is), ( atom(N), cpp_copy_listed(N, L) -> H = copy ; H = direct ), cpp_explicit_list(Ctx, H, T, Is, W) -> cpp_refuse(L, W) ; true ).
cpp_explicit_list(Ctx, H, T0, Is, W) :- catch(( cpp_type(T0, T), once(ccl_resolve_type(T, R)) ), _, fail),
    (   R = arr(NE, ET) -> ( member(item(_, init(Js)), Is), cpp_explicit_list(Ctx, copy, ET, Js, W) ; \+ ( member(item([_|_], _), Is) ), \+ Is = [item([], str(_))], length(Is, LI), catch(cpp_const_value(NE, KE), _, fail), integer(KE), LI < KE, cpp_explicit_list(Ctx, copy, ET, [], W0), ( nb_current('$cpp_line', LN) -> true ; LN = 0 ),
            cpp_explicit_noted(W0, n(LN, ['in implicit initialization of array element ', LI, ' with omitted initializer']), W) )   % ... an element that the list leaves out (1.6.284)
    ;   cpp_desig_twice(R, Is) -> ( nb_current('$cpp_line', LN) -> true ; LN = 0 ), W = with_notes(fault(['initializer partially overrides prior initialization of this subobject [-Winitializer-overrides]']), [n(LN, ['previous initialization is here'])])   % ([dcl.init.aggr]/20; 1.6.284)
    ;   member(item([field(_)|_], _), Is), \+ T = ref(_, _), \+ T = rref(_, _), cpp_class_of_type(T, CD), \+ cpp_lib_class(CD), cpp_not_aggregate(CD) -> dr_class_spelled(CD, SD), W = fault(['initialization of non-aggregate type \'', SD, '\' with a designated initializer list'])   % ([dcl.init.list]/3.1; 1.6.284)
    ;   \+ T = ref(_, _), \+ T = rref(_, _), cpp_class_of_type(T, C), ( cpp_has_ctors(C) -> \+ cpp_aggregate_class(C) ; '$cpp_sdecl_line'(C, ctor0x, _, _) ) -> H == copy, cpp_explicit_ctor_of(Ctx, C, Is, L, _), dr_class_spelled(C, _), W = with_notes(explicit_copy_list, [n(in(C, L), ['explicit constructor declared here'])])
    ;   catch(( cpp_class_of_type(T, C1) -> cpp_class_l(C1, cls(none, Ms0, _, _, _)) ; ccl_members_of(R, Ms0) ), _, fail), ccl_initialized_members(Ms0, Ms), \+ ( member(item([_|_], _), Is) ), ( nth1(K, Is, item([], init(Js))), nth1(K, Ms, member(MT, _, _)), cpp_explicit_list(Ctx, copy, MT, Js, W)
            ; length(Is, LI), nth1(K, Ms, member(MT, MN, _)), K > LI, atom(MN), cpp_class_of_type(T, C2), \+ cpp_dmi_given(C2, MN), cpp_explicit_list(Ctx, copy, MT, [], W0), cpp_explicit_noted(W0, n(member(C2, MN), ['in implicit initialization of field \'', MN, '\' with omitted initializer']), W) ) ), !.
%% ... two members of one union by their designators, the union's own or an anonymous one's of a record
cpp_desig_twice(R, Is) :- findall(F, member(item([field(F)|_], _), Is), Fs), Fs = [_, _|_], ccl_members_of(R, Ms0), ( R = base(_, [union(_, _)]) -> Ms = Ms0 ; member(member(UT, _, _), Ms0), UT = base(_, [union(anon, Ms)]) ; R = base(_, [struct(C, _)]), atom(C), cpp_class_l(C, cls(_, Data, _, _, _)), member(member(base(_, [union(anon, Ms)]), _, _), Data) ),
    is_list(Ms), findall(x, ( member(F1, Fs), memberchk(member(_, F1, _), Ms) ), [_, _|_]), !.
cpp_explicit_noted(with_notes(W, Ns), N, with_notes(W, Ns1)) :- append(Ns, [N], Ns1).
cpp_dmi_given(C, N) :- cpp_class_l(C, cls(_, _, _, _, Ds)), is_list(Ds), memberchk(N-_, Ds), !.
cpp_dmi_given(C, N) :- cpp_class(C, cls(_, _, _, _, Ds, _)), is_list(Ds), memberchk(N-_, Ds), !.
cpp_not_aggregate(C) :- cpp_class_l(C, _), \+ catch(cpp_agg_at_level(C), _, fail).
cpp_explicit_ctor_of(_, C, [], L, []) :- atom(C), \+ cpp_lib_class(C), '$cpp_sdecl_line'(C, ctor0x, _, L), !.   % `explicit D() = default;' (1.6.284)
%% ... and where an initializer_list constructor takes the items it is the one that the list chooses ([over.match.list]/1.1; 1.6.294): `B c = {5, 6};' over `explicit B(int, int)' beside `B(std::initializer_list<int>)' was refused by the first one's word
cpp_explicit_ctor_of(_, C, Is, L, Ps) :- Is = [_|_], atom(C), \+ cpp_lib_class(C), '$cpp_cls'(C, cls(_, _, Ms, _, _, _)), catch(cpp_il_braced(C, Is, ET), _, fail), !, member(ctor(L, Qs, Ps, _, _), Ms), catch(cpp_il_ctor_params(C, Ps, ET1), _, fail), ET1 == ET, !, cpp_is_explicit(C, Qs).
cpp_explicit_ctor_of(Ctx, C, Is, L, Ps) :- atom(C), \+ cpp_lib_class(C), '$cpp_cls'(C, cls(_, _, Ms, _, _, _)), \+ \+ ( member(ctor(_, Qs0, _, _, _), Ms), cpp_is_explicit(C, Qs0) ), \+ ( member(item(D, _), Is), D \== [] ),
    findall(E, member(item(_, E), Is), Es), catch(cpp_unevaluated(( cpp_exprs(Ctx, Es, As), cpp_ctor(C, As, Name) )), _, fail), member(ctor(L, Qs, Ps, _, _), Ms), cpp_mangle(C, C, Ps, Name1), Name1 == Name, !, cpp_is_explicit(C, Qs).
%% ... and the temporary that an implicit conversion makes of a value (cpp_temporary/4)
cpp_implicit_temp(T, C, A, E) :- nb_getval('$cpp_in_lib', no), !, cpp_as_copy_init(C, cpp_temporary(T, C, [A], E)).
cpp_implicit_temp(T, C, A, E) :- cpp_temporary(T, C, [A], E).
%% ... and where none is left, a copy-initialization's words are of the conversion, `no viable conversion from 'int' to 'A'', a
%% direct one's `no matching constructor for initialization of 'A'' (1.6.196)
cpp_no_init_ctor(L, _, _, C, As, _) :- cpp_at_line(L, cpp_deleted_ctor_check(C, As)), fail.   % (1.6.214)
cpp_no_init_ctor(L, I, T, C, [A], _) :- I \= ctor(_), I \= init(_), I \== none, nb_getval('$cpp_in_lib', no), ( I = str(_), catch(ccl_literal_bytes(I, NB), _, fail) -> atomic_list_concat(['const char[', NB, ']'], AS) ; cpp_arg_words(A, AS) ), !, ir_type_aka(T, TS), cpp_ctor_notes(copy, C, [A], Ns), cpp_noted(cpp_no_conversion(initializing, AS, TS), Ns, W), cpp_refuse(L, W).
cpp_no_init_ctor(L, _, _, C, As, NA) :- cpp_ctor_notes(call, C, As, Ns), cpp_noted(no_constructor(C, NA), Ns, W), cpp_refuse(L, W).
%% an argument's type in clang++'s words: a string literal's is its array, `const char[2]', and a null pointer's `std::nullptr_t'
cpp_arg_words(A, S) :- ( cpp_string_literal(A, T) -> true ; cpp_src_asked(A, T) -> true ; catch(cpp_arg_type(A, T0), _, fail), T0 \== unknown, \+ cpp_auto_result(T0), ccl_unref(T0, T) ), cpp_null_aka(T, S), atom(S), !.
%% A BRACED LIST'S ITEM THAT NARROWS TO ITS CONSTRUCTOR'S PARAMETER (1.6.196; [dcl.init.list]/3.7 and /7): `Q q{303};', a global's and
%% `new Q{303}' over `Q(signed char)' were taken, with a warning, where clang++ says `constant expression evaluates to 303 which
%% cannot be narrowed to type 'signed char''. The caller names the class of the list that it hands to the constructor
%% ('$cpp_list_ctor', cpp_list_ctor/2), and the constructor that the arguments choose asks each item, once
cpp_list_ctor(I, C) :- ( nb_getval('$cpp_in_lib', no), nonvar(I), ( I = init([_|_]) -> true ; I = braced_temp(call(_, [_|_])) ) -> nb_setval('$cpp_list_ctor', C) ; nb_setval('$cpp_list_ctor', none) ).
cpp_list_ctor_narrow(C, Ps, Args) :- nb_current('$cpp_list_ctor', C0), C0 == C, C0 \== none, !, nb_setval('$cpp_list_ctor', none),
    forall(( nth0(K, Args, A), nth0(K, Ps, P), arg(1, P, PT) ), cpp_item_at(A, cpp_narrow_item(PT, A))).
cpp_list_ctor_narrow(_, _, _).
%% ... AND ONE OF A LIST THAT IS NO DECLARATION'S (1.6.214): `return Q{n, 'a'};', `g({n, 'a'})', `a = {n, 'a'}', an array's element and a value thrown away were built,
%% each a constructor's call that the narrowing makes ill-formed; the constructor that the arguments choose asks each item
cpp_braced_ctor_narrow(C, Args) :- ( catch(cpp_braced_pick(C, Args, Ps), _, fail) -> nb_setval('$cpp_list_ctor', C), cpp_list_ctor_narrow(C, Ps, Args) ; true ).
cpp_braced_pick(C, Args, Ps) :- cpp_ics_ctor(C, Args, V), !, ( V = best(p(Ps)) -> true ; V = best(t(h(_, _, Fn, B, _))), cpp_ics_ps(Fn, B, Ps) ).   % the one that the whole set chooses, a template's too (1.6.295): `f({1.5})' over `f(G)' and `template <class T> G(T)' beside `G(unsigned long)' was `type 'double' cannot be narrowed'
cpp_braced_pick(C, Args, Ps) :- cpp_has_ctors(C), \+ cpp_aggregate_class(C), cpp_class(C, cls(_, _, Ms, _, _, _)), length(Args, N),
    cpp_as_callee(C, findall(Ps0, ( member(ctor(_, Qs, Ps0, _, _), Ms), cpp_ctor_takes(Qs, Ps0, N), cpp_ctor_open(C, Qs), cpp_method_viable(C, Qs, Ps0), cpp_args_fit(Ps0, Args) ), Cands)), Cands \== [], cpp_as_callee(C, cpp_ctor_pick(C, direct, Cands, Args, Ps)), !.
cpp_list_temporary(T, C, Es, E) :- ( Es \== [], nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C) -> ( catch(cpp_aggregate_class(C), _, fail) -> findall(item([], X), member(X, Es), Is), cpp_narrow_list(T, init(Is)) ; cpp_braced_ctor_narrow(C, Es) ) ; true ), cpp_temporary(T, C, Es, E).
%% A CONSTRUCTOR WITH AN ELLIPSIS ([dcl.fct]/3, [over.match.viable]/2.2; 1.6.155): `W(...)' and `X(int c, ...)' take as
%% many arguments as their named parameters ask and more; its function is variadic, `va_start' reads its arguments, and its
%% symbol is clang++'s, `_ZN1XC1Eiz'. `W b(1, 2.0);' was `no matching constructor for initialization of 'W''
cpp_ctor_takes(Qs, Ps, N) :- cpp_ctor_va_q(Qs), !, cpp_required(Ps, Min), Min =< N.
cpp_ctor_takes(_, Ps, N) :- cpp_arity_fits(Ps, N).
cpp_ctor_va_q(Qs) :- is_list(Qs), memberchk(ctor_va, Qs).
%% ... the constructor of the class's record whose parameters' key is these, by its qualifiers
cpp_ctor_va_of(C, Ps, V) :- catch(cpp_params_key(Ps, K), _, fail), catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail), member(ctor(_, Qs, Ps1, _, _), Ms), cpp_ctor_va_q(Qs), catch(cpp_params_key(Ps1, K), _, fail), !, V = true.
cpp_ctor_va_of(C, Ps, true) :- catch('$cpp_ctor_va'(C, _), _, fail), catch(cpp_params_key(Ps, K), _, fail), '$cpp_ctor_va'(C, K), !.   % ... a constructor template's instance (1.6.272)
cpp_ctor_va_of(_, _, false).
cpp_ctor_va_note(C, Ps) :- cpp_params_key(Ps, K), ( '$cpp_ctor_va'(C, K) -> true ; assertz('$cpp_ctor_va'(C, K)) ).
%% AN INHERITED CONSTRUCTOR THAT A PART OF THE CLASS LEAVES UNINITIALIZED IS DELETED (1.6.65; [class.inhctor.init]/1,
%% [class.default.ctor]/2): `B b(3);' over `using A::A;' with `A(int)' and a const member is clang++'s `constructor inherited by
%% 'B' from base class 'A' is implicitly deleted' at the object's line, where it was `constructor for 'B' must explicitly
%% initialize the const member 'c'' at the class's line; such a constructor is made nowhere (cpp_member_fns/5). The program's
%% classes alone
cpp_inherited_pick_check(C, Ms, Ps) :- ( member(ctor(_, Qs, Ps1, Inits, _), Ms), Ps1 == Ps, memberchk(inherited, Qs), cpp_inherited_gone(C, Inits, Base, _) -> ( Ps == [] -> cpp_gone_note(implicit_default, default, C, C), cpp_refuse_prog(deleted_call(implicit_default, C, none)) ; true ), ( catch(cpp_inherited_gone_notes(C, Inits, Ns), _, fail) -> true ; Ns = [] ), cpp_noted(inherited_ctor_deleted(C, Base), Ns, W), cpp_refuse_prog(W) ; true ).
cpp_inherited_gone(C, Inits, Base, W) :- nb_getval('$cpp_in_lib', no), atom(C), \+ cpp_lib_class(C), Inits = [init(Base, _)|_], cpp_class(C, cls(B, _, _, _, _, _)), catch(cpp_ctor_part_fault(C, B, Inits, W), _, fail), !.
%% ... and why, at the member or the class (1.6.214): the first part that the inherited constructor leaves without a value
cpp_inherited_gone_notes(C, Inits, [n(At, ['constructor inherited by \'', S, '\' is implicitly deleted because '|Ps])|Ns]) :- dr_class_spelled(C, S), cpp_class(C, cls(B, Data, _, _, Defaults, _)),
    (   cpp_direct_bases(C, Bs), member(P, Bs), atom(P), cpp_base_named(C, P, B, Inits, Nd), Nd \== args, cpp_default_fault(P, _) -> At = class(C), dr_class_spelled(P, SB), cpp_inherited_part_why(P, Y, Ns), Ps = ['base class \'', SB, '\' ', Y]
    ;   member(member(MT, N, _), Data), atom(N), \+ sub_atom(N, 0, 1, _, '$'), \+ memberchk(init(N, _), Inits), \+ memberchk(N-_, Defaults), At = member(C, N),
        (   cpp_part_default_gone(MT, N, W), ( W = ref(_), Q = 'reference type' ; W = const(_), Q = 'const-qualified type' ) -> Ns = [], ir_type_aka(MT, TS), Ps = ['field \'', N, '\' of ', Q, ' \'', TS, '\' would not be initialized']
        ;   cpp_part_class(MT, MC), cpp_default_fault(MC, _) -> cpp_inherited_part_why(MC, Y, Ns), Ps = ['field \'', N, '\' ', Y]
        ;   \+ cpp_part_class(MT, _), cpp_part_default_gone(MT, N, member(N)), cpp_object_class(MT, _, _, Cl), arg(1, Cl, SN) -> cpp_gone_next(of(default, SN), 6, Ns), Ps = ['field \'', N, '\' has a deleted corresponding constructor'] ) ), !.
cpp_inherited_part_why(P, Y, Ns) :- cpp_rc_part_gone(P, Y0, Ns0), ( Ns0 = [n(gone(ctor, P1), _)] -> cpp_gone_next(at(P1, ctor0), 6, Ns) ; Ns = Ns0 ), ( Y0 == 'has a deleted default constructor' -> Y = 'has a deleted corresponding constructor' ; Y = Y0 ).
%% the class's own value, and its category: read off the raw form where the inference types it, else off the
%% DESUGARED one (0.66's rule for a member initialized from a call): pair's piecewise constructor hands
%% `std::forward<_Args2>(std::get<_I2>(__second_args))' -- a `Val &&' -- to Val's member initializer
cpp_own_value(E, C, Cat) :- cpp_class_of_type_of(E, C), !, ( cpp_arg_lvalue(E) -> Cat = lvalue ; Cat = rvalue ).   % A MEMBER OF AN XVALUE is an xvalue ([expr.ref]/6; 0.121): `std::forward<A>(x).value' of an rvalue is moved from, the copy constructor took it before
cpp_own_value(E, C, Cat) :- cpp_init_arg_class(E, C), ( cpp_arg_lvalue(E) -> Cat = lvalue ; Cat = rvalue ).
%% ... AND BY THE OBJECT'S CONSTNESS, where the parameters tie: a non-const object takes the non-const overload, a
%% const one the const overload ([over.match.best], the implicit object parameter), the caller having said which
%% through cpp_method_on; unsaid, the first declared, as before
cpp_pick_q([Q-Ps], _, Q-Ps) :- !.
cpp_pick_q(Cands0, Args, Best) :- cpp_pick_unwritable(Cands0, Args, Cands), cpp_best_q(Cands, Args, none, -1, Best).
cpp_best_q([], _, Best, _, Best).
cpp_best_q([Q-Ps|Cs], Args, B0, S0, Best) :- cpp_score(Ps, Args, S1), cpp_const_bonus(Q, Bonus), cpp_ref_bonus(Q, RB), cpp_vol_bonus(Q, VB), cpp_constr_weight(Q, CB), S is ((S1 * 2 + Bonus + RB) * 2 + VB) * 64 + CB, ( S > S0 -> cpp_best_q(Cs, Args, Q-Ps, S, Best) ; S =:= S0, B0 = _-Ps0, cpp_tie_better(Ps, Ps0, Args) -> cpp_best_q(Cs, Args, Q-Ps, S, Best) ; cpp_best_q(Cs, Args, B0, S0, Best) ).
%% ... AND, LAST, BY ITS CONSTRAINTS ([over.match.best]/2.6; 0.112): of two members that tie, the one whose trailing
%% requires-clause holds -- the only kind still a candidate -- is the more constrained, counted by conjuncts as a partial
%% specialization's are (cpp_constraint_count). libc++'s iota_view writes `constexpr auto end() const' beside
%% `constexpr __iterator end() const requires same_as<_Start, _BoundSentinel>', and the first declared answered a
%% __sentinel the range-for's `__e' could not hold beside `__b'
%% ... AND BY THE OBJECT'S VALUE CATEGORY ([over.match.funcs]/5): an lvalue takes `&' (never `&&'), an rvalue `&&' (never `&'); an unqualified member takes both
cpp_ref_bonus(Qs, B) :- cpp_obj_cat_now(Cat), Cat \== none, memberchk(refq(R), Qs), !, ( R == Cat -> B = 1 ; R == lvalue, memberchk(const, Qs), \+ memberchk(volatile, Qs), nb_getval('$cpp_in_lib', no) -> B = 0 ; B = -100 ).   % (`const &' binds an rvalue too, after `&&', 1.6.247)
cpp_ref_bonus(Qs, 1) :- memberchk(explicit_this(_, T0), Qs), nb_getval('$cpp_in_lib', no), cpp_obj_cat_now(rvalue), cpp_type_or_self(T0, rref(_, _)), !.   % (1.6.281; [over.ics.rank]/3.2.3)
cpp_ref_bonus(_, 0).
cpp_obj_cat_now(K) :- ( nb_current('$cpp_obj_cat', K0) -> K = K0 ; K = none ).
cpp_with_obj_cat(K, Goal) :- cpp_obj_cat_now(K0), nb_setval('$cpp_obj_cat', K),
    ( catch(Goal, E, ( nb_setval('$cpp_obj_cat', K0), throw(E) )) -> nb_setval('$cpp_obj_cat', K0) ; nb_setval('$cpp_obj_cat', K0), fail ).
cpp_obj_cat(move(_), rvalue) :- !.
cpp_obj_cat(id(N), rvalue) :- nb_getval('$cpp_in_lib', no), atom(N), sub_atom(N, 0, _, _, '$tmp'), ccl_declared(N, T), T \= ref(_, _), T \= rref(_, _), !.   % a call's value of a class with a destructor, held for the statement (1.6.247): `mk(1).q()' chose `q() &' beside `q() &&', with no word
cpp_obj_cat(call(scoped(_, move), _), rvalue) :- !.
cpp_obj_cat(Obj, rvalue) :- nb_getval('$cpp_in_lib', no), cpp_xvalue_object(Obj), !.   % ([over.match.funcs]/5; 1.6.214): `static_cast<B &&>(r).f()' called `f() &', and a member of `std::move(o)' one's `f() &', with no word
cpp_obj_cat(Obj, lvalue) :- cpp_lvalue(Obj), !.
cpp_obj_cat(stmt_expr(_), rvalue) :- !.
cpp_obj_cat(cond(_, _, _), rvalue) :- nb_getval('$cpp_in_lib', no), !.   % (two lvalues' are one, above)
cpp_obj_cat(compound_lit(_, _), rvalue) :- !.
cpp_obj_cat(call(id(F), _), rvalue) :- atom(F), ccl_declared(F, fn(R, _, _)), \+ R = ref(_, _), !.
cpp_obj_cat(_, none).
%% A NON-CONST MEMBER IS NO CANDIDATE ON A CONST OBJECT ([over.match.funcs]/5: its implicit object parameter, `C &',
%% does not bind a const lvalue) -- a static member and one with an explicit object parameter excepted. It was only
%% scored lower (cpp_const_bonus), so a class whose const member's requires-clause is unmet still answered through
%% the non-const one: `range<const transform_view<filter_view<...>>>' held by transform_view's `begin()', and
%% take_view's `end() const requires range<const _View>' was walked and refused no_constructor (0.113). `constmember.cpp'.
cpp_const_viable(Qs) :- ( cpp_obj_const_now(const) -> ( memberchk(const, Qs) ; memberchk(static, Qs) ; memberchk(explicit_this(_, _), Qs) ; memberchk(closure, Qs), ( nb_getval('$cpp_in_lib', yes) ; \+ memberchk(mutcap, Qs) ) ), ! ; true ), cpp_vol_viable(Qs), \+ cpp_this_misfit(Qs, _).   % a closure's operator() is const unless `mutable' ([expr.prim.lambda.closure]/5), a mutable one's none of a const object's (1.6.291): `f()' of a `const F &f' over `[x]() mutable { ... }' was built
%% ... NOR ONE WHOSE REF-QUALIFIER, OR WHOSE EXPLICIT OBJECT PARAMETER, THE OBJECT DOES NOT FIT (1.6.281; [over.match.funcs.general]/4 and /5, [over.ics.ref]/3): `V{}.f()' of `int f() &', `v.h()' of
%% `int h() &&', `v.f()' of `int f(this V &)' over a const v and `V{}.f()' each built, with no word, where the category only ranked the candidates. What the object should be: const, lvalue or rvalue
cpp_this_misfit(Qs, K) :- nb_getval('$cpp_in_lib', no), ( memberchk(explicit_this(_, T), Qs) -> \+ memberchk(closure, Qs), cpp_obj_expr_now(O), cpp_xobj_misfit(T, O, K, _) ; memberchk(refq(R), Qs), cpp_obj_cat_now(Cat), ( R == lvalue -> Cat == rvalue, \+ ( memberchk(const, Qs), \+ memberchk(volatile, Qs) ), K = lvalue ; Cat == lvalue, K = rvalue ) ), !.
cpp_xobj_misfit(T0, O, K, X) :- cpp_type_or_self(T0, T), ( T = ref(_, X), R = lvalue ; T = rref(_, X), R = rvalue ), !, catch(once(ccl_resolve_type(X, RX)), _, fail), ( RX = base(Q, _) -> true ; Q = [] ),
    ( memberchk(const, Q) -> R == rvalue, cpp_obj_cat(O, lvalue), K = rvalue ; cpp_obj_const(O, const) -> K = const ; cpp_obj_cat(O, C), C \== none, C \== R, K = R ).
%% ... the one member of the name in the object's class, whose words are of the object
cpp_this_alone(O, C, M, W) :- nb_getval('$cpp_in_lib', no), atom(C), atom(M), \+ cpp_lib_class(C), findall(m(Qs, Ps, L), ( cpp_class(C, cls(_, _, Ms, _, _, _)), member(method(L, Qs, _, M, Ps, _, _), Ms) ), [m(Q, Ps1, L1)]), \+ catch('$cpp_mt'(C, M, _, _), _, fail),
    cpp_obj_const(O, Kc), \+ ( Kc == const, \+ memberchk(const, Q), \+ memberchk(explicit_this(_, _), Q) ), cpp_obj_cat(O, Cat), cpp_with_obj_expr(O, cpp_with_obj_cat(Cat, cpp_with_obj_const(Kc, cpp_this_misfit(Q, K)))), !,
    (   memberchk(explicit_this(N, T), Q) -> cpp_xobj_misfit(T, O, _, X), ir_type_aka(X, R), cpp_src_words(cpp_arg_words(O, A)),
        ( K == const -> W0 = ref_drops_bind(R, A, const, qualifier) ; K == rvalue -> W0 = rref_lvalue_bind(R, A) ; cpp_lref_word(X, V), W0 = ref_temp_bind(V, R, A) ), cpp_out_shown(C, M, L1, Ps1, L, _), cpp_param_note(N, Nw), W = with_notes(W0, [n(in(C, L), Nw)])
    ;   W = ref_this(M, K) ).
cpp_const_bonus(Qs, 1) :- cpp_obj_const_now(K), K \== none, ( K == const -> cpp_takes_const(Qs) ; \+ cpp_takes_const(Qs) ), !.
cpp_const_bonus(_, 0).
cpp_takes_const(Qs) :- ( memberchk(const, Qs) -> true ; memberchk(explicit_this(_, T0), Qs), nb_getval('$cpp_in_lib', no), cpp_type_or_self(T0, T), ( T = ref(_, X) ; T = rref(_, X) ), catch(once(ccl_resolve_type(X, base(Q, _))), _, fail), memberchk(const, Q) ), !.   % (an explicit object parameter's, 1.6.281)
%% ... AND A NON-VOLATILE MEMBER IS NO CANDIDATE ON A VOLATILE OBJECT of the program (1.6.152; [over.match.funcs]/4, its implicit
%% object parameter `C &' binds no volatile lvalue), and of two, the one whose `volatile' is the object's ranks first, below the
%% arguments and the const: `int f(); int f() volatile;' over a plain object calls the first, over a volatile one the second.
%% Until 1.6.152 the pair was refused by name, `volatile_overload(f)'; a library's keeps its first, as before
cpp_vol_viable(Qs) :- ( nb_getval('$cpp_in_lib', no), cpp_obj_vol_now(vol) -> ( memberchk(volatile, Qs) ; memberchk(static, Qs) ; memberchk(explicit_this(_, _), Qs) ), ! ; true ).
cpp_vol_bonus(Qs, 1) :- cpp_obj_vol_now(K), K \== none, ( K == vol -> memberchk(volatile, Qs) ; \+ memberchk(volatile, Qs) ), !.
cpp_vol_bonus(_, 0).
cpp_obj_vol_now(K) :- ( nb_current('$cpp_obj_vol', K0) -> K = K0 ; K = none ).
cpp_with_obj_vol(K, Goal) :- cpp_obj_vol_now(K0), nb_setval('$cpp_obj_vol', K),
    ( catch(Goal, E, (nb_setval('$cpp_obj_vol', K0), throw(E))) -> nb_setval('$cpp_obj_vol', K0) ; nb_setval('$cpp_obj_vol', K0), fail ).
cpp_obj_vol(arrow(P, _), K) :- !, cpp_ptr_vol(P, K).
cpp_obj_vol(Obj, K) :- ( ccl_type_of(Obj, T), T \== unknown -> ( cpp_type_vol(T) -> K = vol ; K = plain ) ; K = none ).
cpp_ptr_vol(P, K) :- ( ccl_type_of(P, T), T \== unknown, ccl_resolve_type(T, ptr(_, PT)) -> ( cpp_type_vol(PT) -> K = vol ; K = plain ) ; K = none ).
cpp_type_vol(base(Q, _)) :- memberchk(volatile, Q), !.
cpp_type_vol(base(Q, [typedef(N)])) :- nb_getval('$cpp_in_lib', no), atom(N), catch(ccl_resolve_type(base(Q, [typedef(N)]), base(RQ, _)), _, fail), is_list(RQ), memberchk(volatile, RQ), !.
cpp_type_vol(ref(_, T)) :- !, cpp_type_vol(T).
cpp_type_vol(rref(_, T)) :- !, cpp_type_vol(T).
cpp_method_on(Obj, C, M, Args, Name, Hops) :- cpp_obj_const(Obj, K), cpp_obj_vol(Obj, VK), cpp_obj_cat(Obj, Cat), nb_setval('$cpp_rc_obj', none), ( cpp_with_obj_expr(Obj, cpp_with_obj_cat(Cat, cpp_with_obj_const(K, cpp_with_obj_vol(VK, cpp_method(C, M, Args, Name, Hops))))) -> true ; nb_setval('$cpp_rc_obj', o(M, Cat, Obj)), fail ).
cpp_obj_state(Obj, G) :- cpp_obj_const(Obj, K), cpp_obj_vol(Obj, VK), cpp_obj_cat(Obj, Cat), cpp_with_obj_expr(Obj, cpp_with_obj_cat(Cat, cpp_with_obj_const(K, cpp_with_obj_vol(VK, G)))).   % (1.6.285)
cpp_method_on_ptr(P, C, M, Args, Name, Hops) :- cpp_ptr_const(P, K), cpp_ptr_vol(P, VK), nb_setval('$cpp_rc_obj', none), ( cpp_with_obj_expr(deref(P), cpp_with_obj_cat(lvalue, cpp_with_obj_const(K, cpp_with_obj_vol(VK, cpp_method(C, M, Args, Name, Hops))))) -> true ; nb_setval('$cpp_rc_obj', o(M, lvalue, deref(P))), fail ).
%% THE OBJECT EXPRESSION A MEMBER CALL IS MADE ON (0.117), for a member with an explicit object parameter ([dcl.fct]/6, C++23's
%% `this Self &&self'): the object is the call's first argument, and the template parameter of its type is deduced from it
%% as from any argument -- an lvalue gives `Self = D &', a prvalue `D', the DERIVED class the call was made on, which is what
%% makes the explicit object parameter the CRTP's replacement
cpp_obj_expr_now(O) :- nb_current('$cpp_obj_expr', O0), O0 \== none, !, O = O0.
cpp_with_obj_expr(O, Goal) :- ( nb_current('$cpp_obj_expr', O0) -> true ; O0 = none ), nb_setval('$cpp_obj_expr', O),
    ( catch(Goal, E, (nb_setval('$cpp_obj_expr', O0), throw(E))) -> nb_setval('$cpp_obj_expr', O0) ; nb_setval('$cpp_obj_expr', O0), fail ).
cpp_obj_const_now(K) :- ( nb_current('$cpp_obj_const', K0) -> K = K0 ; K = none ).
cpp_with_obj_const(K, Goal) :- cpp_obj_const_now(K0), nb_setval('$cpp_obj_const', K),
    ( catch(Goal, E, (nb_setval('$cpp_obj_const', K0), throw(E))) -> nb_setval('$cpp_obj_const', K0) ; nb_setval('$cpp_obj_const', K0), fail ).
cpp_obj_const(arrow(P, M), K) :- cpp_ptr_const(P, K0), K0 \== none, cpp_member_own_const(ptr(P), M, K1), !, ( K1 == inherit -> K = K0 ; K = K1 ).   % A MEMBER OF A CONST OBJECT IS CONST ([dcl.type.cv]): `__table_.begin()' inside `unordered_map::begin() const' is the const begin, where the member's own type -- no const of its own -- chose the non-const one and a `__hash_iterator' was stored as a const one
cpp_obj_const(member(O, M), K) :- cpp_obj_const(O, K0), K0 \== none, cpp_member_own_const(obj(O), M, K1), !, ( K1 == inherit -> K = K0 ; K = K1 ).
cpp_obj_const(index(A, _), K) :- cpp_array_place(A), cpp_obj_const(A, K), K == const, !.   % AN ELEMENT OF A CONST OBJECT'S ARRAY MEMBER IS CONST (1.6.214; [basic.type.qualifier]/5): `f[0].m()' in a const member function, `h.f[1]()' over a const h
cpp_obj_const(X, const) :- X = cond(_, A, B), nb_getval('$cpp_in_lib', no), ( cpp_lvalue(X) -> ( cpp_obj_const(A, const) ; cpp_obj_const(B, const) ) ; cpp_const_xvalue(X, _) ), !.   % ... of a conditional of which one arm is const (1.6.247)
cpp_obj_const(comma(_, B), K) :- nb_getval('$cpp_in_lib', no), !, cpp_obj_const(B, K).   % (1.6.247): `f(cmp(1).a)' of a const value's member chose `f(S &&)'
cpp_obj_const(Obj, K) :- ( ccl_type_of(Obj, T), T \== unknown -> ( cpp_type_const(T) -> K = const ; K = nonconst ) ; K = none ).
cpp_array_place(A) :- catch(ccl_type_of(A, T), _, fail), T \== unknown, ccl_unref(T, T1), catch(ccl_resolve_type(T1, arr(_, _)), _, fail).
%% ... unless the member is a REFERENCE, whose referent keeps its own constness; a member the class's own list does not hold (a base's) inherits
cpp_member_own_const(ptr(P), M, K) :- !, ( ccl_type_of(P, T), T \== unknown, ccl_resolve_type(T, ptr(_, PT)), cpp_class_of_type(PT, C) -> cpp_member_own_const_(C, M, K) ; cpp_ref_member_of(deref(P), M, X) -> ( cpp_type_const(X) -> K = const ; K = nonconst ) ; K = inherit ).
cpp_member_own_const(obj(O), M, K) :- ( cpp_class_of_type_of(O, C) -> cpp_member_own_const_(C, M, K) ; cpp_ref_member_of(O, M, X) -> ( cpp_type_const(X) -> K = const ; K = nonconst ) ; K = inherit ).
%% ... AND A PLAIN STRUCT'S REFERENCE MEMBER (1.6.134; [dcl.ref]/1, [expr.ref]/6.1): its referent has its own const, whatever its
%% object's -- `const R cr{z, 1}; cr.r = 5;' over `struct R { int &r; int v; }' was `cannot assign to variable 'cr' with
%% const-qualified type 'const R'', and `auto &a = cr.r;' the rule of a const lvalue's; clang++ builds both
cpp_ref_member_of(O, M, X) :- atom(M), catch(( ccl_type_of(O, OT), OT \== unknown, ccl_unref(OT, OT1), ccl_members_of(OT1, Ms) ), _, fail), memberchk(member(MT, M, _), Ms), nonvar(MT), ( MT = ref(_, X) ; MT = rref(_, X) ), !.
cpp_member_own_const_(C, M, nonconst) :- nb_getval('$cpp_in_lib', no), catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail), memberchk(mutable(M), Ms), !.   % a MUTABLE member is no const object's ([dcl.stc]/10; 1.6.51): 1.6.51's rule refused `r(p.v)' of `void r(int &)' over a `const P p' and a `mutable int v'
cpp_member_own_const_(C, M, const) :- cpp_class_l(C, cls(_, Data, _, _, _)), member(member(T, M, _), Data), T \= ref(_, _), T \= rref(_, _), ( nb_getval('$cpp_in_lib', no) -> true ; T = base(_, [typedef(TN)]), atom(TN), cpp_const_td(TN) ), cpp_type_const(T), !.   % A CONST MEMBER IS CONST IN ANY OBJECT ([dcl.type.cv]; 1.6.83): `t.m.get()' over `const S m;' in a T that is no const took the non-const get, where clang++ refuses it
cpp_member_own_const_(C, M, K) :- ( cpp_class_l(C, cls(_, Data, _, _, _)), member(member(T, M, _), Data), ( T = ref(_, _) ; T = rref(_, _) ) -> ( cpp_type_const(T) -> K = const ; K = nonconst ) ; K = inherit ).
cpp_ptr_const(P, K) :- ( ccl_type_of(P, T), T \== unknown, ccl_resolve_type(T, ptr(_, PT)) -> ( cpp_type_const(PT) -> K = const ; K = nonconst ) ; K = none ).
cpp_type_const(base(Q, _)) :- memberchk(const, Q), !.
cpp_type_const(base(Q, [typedef(N)])) :- atom(N), ( nb_getval('$cpp_in_lib', no) -> true ; cpp_const_td(N) ), catch(ccl_resolve_type(base(Q, [typedef(N)]), base(RQ, _)), _, fail), is_list(RQ), memberchk(const, RQ), !.   % A TYPEDEF'S OR AN ALIAS'S CONST (1.6.83): `CS s{}; s.get()' over `using CS = const S' took the non-const get, where clang++ refuses it
cpp_type_const(memptr(_, Q, _)) :- !, memberchk(const, Q).   % (1.6.285)
cpp_type_const(ref(_, T)) :- !, cpp_type_const(T).
cpp_type_const(rref(_, T)) :- !, cpp_type_const(T).
%% ... A NAME THAT THE PROGRAM DECLARES IS SO IN THE LIBRARY'S BODIES TOO (1.6.214; [dcl.typedef]/1): over `typedef const F CF;' `std::invoke(cf)',
%% `std::ref(cf)()', `std::apply(cf, ...)' and a pair's `p.first' over CF called F's first operator(), and `std::begin(v)' over `typedef const
%% std::vector<int> CV;' gave an iterator, each with no word. The library's own typedefs are read in their classes' words, and are not asked
cpp_note_const_td(N, T) :- ( atom(N), nonvar(T), \+ cpp_const_td(N), catch(ccl_resolve_type(T, base(Q, _)), _, fail), is_list(Q), memberchk(const, Q) -> assertz('$cpp_const_td'(N)) ; true ).
cpp_const_td(N) :- catch('$cpp_const_td'(N), _, fail), !.
cpp_pick([Ps], _, Ps) :- !.
cpp_pick(Cands0, Args, Ps) :- cpp_pick_unwritable(Cands0, Args, Cands), cpp_best(Cands, Args, none, -1, Ps).
%% ... A CANDIDATE THAT WANTS A STRING LITERAL FOR A POINTER TO WHAT IS NOT CONST IS WORSE THAN ANY OTHER (1.6.214; clang's OverloadCandidateSet, BadConversion of a
%% writable string): `f("a", 1)' over `f(char *, int)' and `f(const char *, long)' is the second's; the first was called
cpp_pick_unwritable(Cands, Args, Cands1) :- ( member(A, Args), nonvar(A), ( A = str(_) ; A = wstr(_) ) -> exclude(cpp_wants_writable(Args), Cands, Cands2), ( Cands2 == [] -> Cands1 = Cands ; Cands1 = Cands2 ) ; Cands1 = Cands ).
cpp_wants_writable(Args, C) :- ( C = _-Ps0, is_list(Ps0) -> Ps = Ps0 ; Ps = C ), is_list(Ps), cpp_wants_writable_(Ps, Args), !.
cpp_wants_writable_([P|Ps], [A|As]) :- ( ( P = param(T, _) ; P = param(T, _, _) ), catch(cpp_type(T, T1), _, fail), ir_writable_lit(A, T1, _) -> true ; cpp_wants_writable_(Ps, As) ).
cpp_best([], _, Best, _, Best).
cpp_best([Ps|Cs], Args, B0, S0, Best) :- cpp_score(Ps, Args, S), ( S > S0 -> cpp_best(Cs, Args, Ps, S, Best) ; S =:= S0, B0 \== none, cpp_tie_better(Ps, B0, Args) -> cpp_best(Cs, Args, Ps, S, Best) ; cpp_best(Cs, Args, B0, S0, Best) ).
%% ... AND OF TWO THAT TIE, THE ONE WHOSE `T &&' TAKES THE TEMPORARY THAT THE OTHER'S `const T &' TAKES ([over.ics.rank]/3.2.3, /3.3: one
%% constructor or conversion function makes both; 1.6.196): `f(11)' beside `int f(const T &)' and `int f(T &&)' over `T(int)', a member's, an
%% operator's and a constructor's took the first declared, so `v.push_back("abc")' copied the string that it had made
cpp_tie_better(Ps, Ps0, Args) :- ( cpp_nearer_bases(Ps, Ps0, Args) -> true ; cpp_rref_better(Ps, Ps0, Args, no) ).
cpp_rref_better([P|Ps], [P0|Ps0], [A|As], K) :- !, arg(1, P, T0), arg(1, P0, U0),
    (   catch(( cpp_param_ref(T0, T), cpp_param_ref(U0, U) ), _, fail), T = rref(_, T1), U = ref(_, U1), ( cpp_type_const(U1), cpp_class_of_type(T1, C) -> cpp_class_of_type(U1, C), \+ cpp_arg_of_class(A, C) ; cpp_scalar_temp(T1, U1, A) ) -> K1 = yes
    ;   cpp_param_core(T0, X), cpp_param_core(U0, Y), X == Y, K1 = K ),
    cpp_rref_better(Ps, Ps0, As, K1).
cpp_rref_better(_, _, [], yes).
%% ... a scalar's too (1.6.214): `f(i)' of an int beside `f(const long &)' and `f(long &&)', and a `char [4]' for `const char *const &' beside `const char *&&', each took the first declared
cpp_scalar_temp(T1, U1, A) :- \+ cpp_class_of_type(T1, _), cpp_param_core(T1, X), cpp_param_core(U1, Y), X == Y, catch(ccl_type_of(A, AT), _, fail), AT \== unknown, ccl_unref(AT, AT1), cpp_param_core(AT1, Z), Z \== X.
cpp_arg_of_class(A, C) :- catch(cpp_arg_type(A, AT), _, fail), ccl_unref(AT, AT1), cpp_class_of_type(AT1, D), ( D == C -> true ; cpp_derives(D, C) ), !.
%% OF TWO THAT TIE, THE ONE TAKING A DERIVED CLASS AS A NEARER BASE ([over.ics.rank]/4.4.4; 0.206), the template road's demerit per step
%% (cpp_base_steps_demerit/2): the steps summed over the arguments, fewer wins -- `f(input_iterator_tag)' beside
%% `f(forward_iterator_tag)' took a `random_access_iterator_tag' through the first declared
cpp_nearer_bases(Ps, Ps0, Args) :- cpp_base_steps_sum(Ps, Args, 0, K), cpp_base_steps_sum(Ps0, Args, 0, K0), K < K0.
cpp_base_steps_sum([], _, K, K) :- !.
cpp_base_steps_sum(_, [], K, K) :- !.
cpp_base_steps_sum([P|Ps], [A|As], K0, K) :-
    (   ( P = param(PT, _) ; P = param(PT, _, _) ), catch(cpp_param_ref(PT, PT1), _, fail), ccl_unref(PT1, PT2), cpp_step_class(PT2, K1a, C),
        catch(cpp_arg_type(A, AT), _, fail), ccl_unref(AT, AT1), cpp_step_class(AT1, K1a, D), D \== C, cpp_base_steps(D, C, 0, N)
    ->  K1 is K0 + N ; K1 = K0 ),
    cpp_base_steps_sum(Ps, As, K1, K).
cpp_step_class(T, object, C) :- cpp_class_of_type(T, C), !.
cpp_step_class(T, pointer, C) :- nb_getval('$cpp_in_lib', no), ccl_resolve_type(T, ptr(_, P)), cpp_class_of_type(P, C).   % a pointer to a derived class too (1.6.214; [over.ics.rank]/4.4.1): `f(&d2)' beside `f(Base *)' and `f(Der *)' called the first declared
cpp_score([], _, 0) :- !.
cpp_score(_, [], 0) :- !.
cpp_score([P|Ps], [A|As], S) :- ( P = param(PT, _) ; P = param(PT, _, _) ), !, cpp_arg_fit(PT, A, S1), cpp_score(Ps, As, S2), S is S1 + S2.
%% how an argument fits a parameter: the same class 3, both pointers 2, both arithmetic 2, unknown 1, else 0
%% THROUGH AN ALIAS TO ITS REFERENCE first: libc++ writes `push_back(const_reference)' beside
%% `push_back(value_type &&)', and no value category can be read off the alias's own name -- the const lvalue
%% overload won a temporary, which then had to be COPIED into it, and a class with an owner had two holders.
cpp_arg_fit(PT0, A, S) :- cpp_nullptr_param(PT0), !, ( cpp_null_arg(A) -> S = 3 ; S = 0 ).   % `nullptr_t' takes a null pointer constant, or a value of its own type (0.206), and nothing else ([conv.ptr]): unique_ptr's `reset(nullptr_t = nullptr)' sits beside its `reset(_Pp)' template, and resolved to `void *' it took every pointer
cpp_arg_fit(PT0, A, S) :- cpp_param_ref(PT0, PT), cpp_arg_fit_(PT, A, S).
cpp_nullptr_param(base(_, [typedef(nullptr_t)])).
cpp_nullptr_param(base(_, [typedef(scoped(_, nullptr_t))])).
cpp_nullptr_param(base(_, [nullptr_t])).   % ... and the type resolved, a template parameter bound to it (0.206)
cpp_null_constant(E) :- ( E == nullptr -> true ; ccl_null_constant(E) ).   % `0L' and `__null' too (1.6.214): `g(0L)' of `int g(int *)' was `no matching function'
%% A NULL POINTER VALUE AS AN ARGUMENT: a null pointer constant, or a value of `std::nullptr_t' (0.206; [conv.ptr]/1: a prvalue of
%% the type is one, and an lvalue converts to it) -- `std::nullptr_t n; f(n)' took no `f(std::nullptr_t)'
cpp_null_arg(A) :- cpp_null_constant(A), !.
cpp_null_arg(A) :- catch(cpp_arg_type(A, T), _, fail), ccl_unref(T, T1), ccl_nullptr_type(T1).
%% A NULL POINTER CONSTANT CONVERTS TO ANY POINTER ([conv.ptr]/1), which only `nullptr_t' knew: libc++'s
%% stable_partition writes `pair<value_type *, ptrdiff_t> __p(0, 0);' and the pair's `(const _T1 &, const _T2 &)'
%% constructor was refused for the literal 0, no constructor of arity two was left, and every algorithm that
%% buffers -- stable_partition, inplace_merge, stable_sort -- stopped at `no_constructor(pair..., 2)'
cpp_null_to_pointer(PT, A) :- cpp_null_constant(A), ccl_unref(PT, PT1), ccl_resolve_type(PT1, RP), ( RP = ptr(_, _) ; RP = memptr(_, _, _) ; RP = arr(_, _) ), !.   % AN ARRAY PARAMETER IS A POINTER ([dcl.fct]/5; 1.6.44): `ar(0)' of `int ar(int a[3])' was `no matching function'
%% ... AND THROUGH THE CLASS'S OWN WORDS: a parameter type is written there (`__rep(__long __r)' names two of
%% `basic_string''s nested classes by their short names), and the fit test resolves with the INFERENCE, which knows
%% typedefs and tags but no class scope. cpp_type/2 is the door that does, and the caller has put us in the class.
%% A REFERENCE TO A CONST NUMBER, OR AN RVALUE REFERENCE TO ONE, TAKES NO POINTER, AND ONE TO A POINTER NO NUMBER AND NO POINTER OF ANOTHER TYPE (1.6.214; [dcl.init.ref]/5.4.2: the
%% temporary that it binds to is made by an implicit conversion): `f(p)' over a `f(const int &)' and an `int *p', a member's, a constructor's and `const int &r = p;' were built, the
%% pointer's bits the number's
cpp_cref_unmet(PT, A) :- catch(( ( PT = ref(_, X0), K = lref ; PT = rref(_, X0), K = rref ), once(ccl_resolve_type(X0, X)), compound(X), arg(1, X, Q), ( K == rref -> true ; is_list(Q), memberchk(const, Q) ),
    ( cpp_string_literal(A, RA) -> true ; A \== nullptr, \+ A = init(_), cpp_arg_type(A, AT0), AT0 \== unknown, ccl_unref(AT0, AT), once(ccl_resolve_type(AT, RA)) ), cpp_cref_apart(X, RA, A) ), _, fail), !.
%% ... NOR A SCOPED ENUMERATION'S VALUE FOR A NUMBER'S REFERENCE (1.6.269; [dcl.init.ref]/5.4.2, [conv.prom]/3): `const int &q = e;' over `enum class EC { b } e', `int &&r = EC::b;', a member `const int &'
%% in a braced list and a member function's argument each built, with no word
cpp_cref_unmet(PT, A) :- nb_getval('$cpp_in_lib', no), ( PT = ref(_, X0), cpp_type_const(X0) ; PT = rref(_, X0) ), !, catch(once(ccl_resolve_type(X0, X)), _, fail), ccl_is_arith(X), \+ cpp_enum_place(X0, _), \+ cpp_enum_place(X, _), cpp_scoped_enum_typed(A, _), !.
cpp_cref_apart(X, RA, A) :- RA = base(_, _), A \= lambda(_, _, _, _), ( ccl_is_arith(X) ; X = ptr(_, _) ), cpp_record_type(RA), !, ( ( cpp_class_of_type_of(A, C) -> true ; RA = base(_, [struct(C, _)]), atom(C), catch(cpp_class_l(C, _), _, fail) ) -> \+ cpp_closure_class(C), \+ cpp_conv_any(C, scalar), \+ cpp_generic_closure(C) ; true ).   % a class's value that converts to no scalar, `const int &r = s;' (1.6.214): it built
cpp_cref_apart(X, RA, _) :- ( ccl_is_integer(X) ; ccl_is_float(X) ), \+ ir_bool_type(X), !, ( RA = ptr(_, _) ; RA = arr(_, _) ; RA = fn(_, _, _) ), !.
cpp_cref_apart(ptr(_, P), RA, A) :- \+ cpp_null_arg(A), ( ccl_is_arith(RA) -> true ; \+ cpp_lit_own(A, P), ( RA = ptr(_, A0) ; RA = arr(_, A0) ), ccl_resolve_type(P, PP), ccl_resolve_type(A0, AA), ( cpp_pointees_misfit(PP, AA) -> true ; cpp_strict_misfit(PP, AA, _) ) ), !.
cpp_cref_words(PT, A, cpp_no_conversion(initializing, AS, RS)) :- catch(( cpp_arg_type(A, AT0), ccl_unref(AT0, AT), cpp_record_type(AT) ), _, fail), !, ccl_unref(PT, X), ir_type_aka(X, RS), cpp_src_words(cpp_arg_words(A, AS)).
cpp_cref_words(PT, A, W) :- ccl_unref(PT, X), ir_type_aka(X, RS), cpp_arg_words(A, AS), ( ( cpp_arg_lvalue(A) ; cpp_string_literal(A, _) ) -> W = ref_lvalue_bind(RS, AS) ; W = ref_rvalue_bind(RS, AS) ).
cpp_param_ref(T0, T) :- ( catch(cpp_type(T0, T1), _, fail) -> true ; T1 = T0 ), cpp_param_ref_(T1, T).
cpp_param_ref_(T0, T) :- \+ ( T0 = ref(_, _) ; T0 = rref(_, _) ), ccl_resolve_type(T0, R), ( R = ref(_, _) ; R = rref(_, _) ), !, T = R.
cpp_param_ref_(T, T).
cpp_arg_fit_(PT, A, 0) :- cpp_ref_array_arg(PT, A, misfit), !.   % a reference to an array of another bound (1.6.214)
%% AN OVERLOAD SET'S NAME FITS A POINTER'S OR A REFERENCE'S FUNCTION TYPE THAT ONE OF ITS FUNCTIONS HAS, AND NO OTHER SCALAR ([over.over]/1, [over.best.ics];
%% 1.6.214): `s(g)' of `int s(int (&)(long))' was refused by the first function's type, and `f(g)' of `int f(int (*)(char))', which none has, was built
cpp_arg_fit_(PT, A, S) :- compound(A), nb_getval('$cpp_in_lib', no), cpp_fn_set_src(A), ccl_unref(PT, PT1), \+ cpp_class_of_type(PT1, _), !, ( cpp_set_takes(A, PT) -> S = 3 ; S = 0 ).
cpp_arg_fit_(PT, A, 0) :- cpp_category_mismatch(PT, A), !.                                    % an rvalue reference binds no lvalue, a plain one no rvalue
cpp_arg_fit_(PT, A, 2.95) :- cpp_ref_array_arg(PT, A, quals), !.   % ... and one that adds a qualifier, better still than a pointer to its element that adds one (1.6.214)
cpp_arg_fit_(PT, A, 0) :- nb_getval('$cpp_in_lib', no), cpp_cref_unmet(PT, A), !.   % ... and a reference to a const number no pointer (1.6.214)
cpp_arg_fit_(PT, A, 0) :- nb_getval('$cpp_in_lib', no), cpp_scoped_unmet(PT, A), !.   % ... and a number's parameter no scoped enumeration (1.6.214; [conv.integral]/1): `g(EC::A)' over a `g(int)' was called
cpp_arg_fit_(PT, A, 0) :- nb_getval('$cpp_in_lib', no), ( catch(cpp_rvalue_lref_pair(PT, A), _, fail) ; catch(cpp_lvalue_lref_pair(PT, A), _, fail) ), !.   % ... a non-const lvalue reference no rvalue, and an lvalue reference no lvalue of another type or of more qualifiers (1.6.51): `f(a)' over a `const int a' took `f(int &)' before `f(long)', and `f(0)' `f(int *&)'
cpp_arg_fit_(PT, A, S) :- cpp_fn_template_ref(A, F), !, ( cpp_fn_target(PT, FnT), cpp_target_deduces(F, FnT) -> S = 3 ; S = 0 ).   % a template's name: exact where the parameter's target type deduces it, no fit otherwise
cpp_arg_fit_(PT, init([item([], X)]), 0) :- nb_getval('$cpp_in_lib', no), catch(cpp_cand_arg(call, fn, PT, init([item([], X)]), _, _), _, fail), !.   % an integer in braces for an enumeration (1.6.196)
cpp_arg_fit_(PT, init([item([], X)]), S) :- nb_getval('$cpp_in_lib', no), X \= init(_), ccl_unref(PT, PT1), catch(( cpp_braced_scalar_type(PT1), ccl_resolve_type(PT1, RT), ( ccl_is_arith(RT) ; RT = ptr(_, _) ; cpp_enum_place(RT, _) ) ), _, fail), !, cpp_arg_fit_(PT1, X, S).   % a scalar from one item in braces is that item's conversion ([over.ics.list]/10; 1.6.196): `o({5})' beside `o(E)' and `o(int)' took the first declared
cpp_arg_fit_(PT, init(Items), 0) :- nb_getval('$cpp_in_lib', no), Items = [item([field(_)|_], _)|_], ccl_unref(PT, PT0), catch(cpp_class_of_type(PT0, C0), _, fail), \+ cpp_lib_class(C0), cpp_not_aggregate(C0), !.   % a designated list, for a class that is no aggregate (1.6.284)
cpp_arg_fit_(PT, init(Items), 0) :- nb_getval('$cpp_in_lib', no), Items \== [], ccl_unref(PT, PT0), catch(cpp_class_of_type(PT0, C0), _, fail), cpp_has_ctors(C0), cpp_explicit_ctor_of(none, C0, Items, _, _), !.   % ... one that an explicit constructor alone takes (1.6.214)
cpp_arg_fit_(PT, init(Items), S) :- !, ccl_unref(PT, PT1),                                   % A BRACED LIST fits a class it constructs (an aggregate, or a constructor over its items) and an initializer_list<T> whose every item fits T; nothing else ([over.ics.list])
    (   cpp_class_of_type(PT1, C)
    ->  findall(E, member(item(_, E), Items), Es),
        (   '$cpp_inst'(C, inst(initializer_list, [T])) -> ( forall(member(E, Es), cpp_il_elem_fits(T, E)) -> S = 3 ; S = 0 )   % the BETTER list conversion ([over.ics.rank]/3.1; 0.112): `vector(initializer_list<int>)' over `vector(const vector &)' for `{1, 2, 3}', which had tied at 2 and gone to the first declared
        ;   Es = [E1], nb_getval('$cpp_in_lib', no), catch(cpp_class_of_type_of(E1, C1), _, fail), ( C1 == C -> true ; cpp_derives(C1, C) ) -> cpp_arg_fit_(PT, E1, S)   % ... of a value of the class, the value's own ([over.best.ics.general]/4, [over.ics.list]/2; 1.6.214)
        ;   ( nb_getval('$cpp_in_lib', no) -> SU = 1 ; SU = 2 ), ( cpp_aggregate_class(C) -> true ; catch(cpp_ctor(C, Es, _), _, fail) ) -> S = SU   % ... a user-defined conversion, below a scalar's `{7}' for a double ([over.ics.list]/7, /8; 1.6.214)
        ;   S = 0 )
    ;   S = 0 ).
cpp_arg_fit_(PT, A, S) :-
    (   cpp_arg_type(A, AT)
    ->  ccl_unref(PT, PT1), ccl_unref(AT, AT1),
        (   cpp_class_of_type(PT1, C), cpp_class_of_type(AT1, C) -> ( PT = rref(_, _), \+ cpp_arg_lvalue(A) -> S = 4 ; S = 3 )   % an rvalue takes the move constructor first; so does a member of an xvalue (0.121)
        ;   cpp_class_of_type(PT1, C), cpp_class_of_type(AT1, AC), AC \== C, cpp_derives(AC, C) -> ( PT = rref(_, _), \+ cpp_arg_lvalue(A) -> S = 2.2 ; S = 2 )   % (an rvalue's rvalue reference before its const one, a derived class's too: [over.ics.rank]/3.2.3, 1.6.214)               % A DERIVED OBJECT for a base's reference or value ([over.ics.ref]/1, [over.best.ics]/6; 0.112): a derived-to-base Conversion, worse than the class itself. Scored 0, libc++'s `__save_flags<_CharT, _Traits> __sf(__is)' over an istream took the PRIVATE copy constructor, declared and never defined, where `explicit __save_flags(basic_ios &)' is meant -- the link named it
        ;   cpp_class_of_type(PT1, C), cpp_class_of_type(AT1, AC), AC \== C, cpp_conv_result(AC, PT1, _) -> S = 1.5              % a class with a conversion operator to the parameter's class: a USER-DEFINED conversion, below every standard one ([over.ics.rank]/2.2; 1.6.114)
        ;   ccl_resolve_type(PT1, RT1), ccl_resolve_type(AT1, RT20), cpp_arr_decay(RT1, RT20, RT2), cpp_bare_type(RT1, BT), cpp_bare_type(RT2, BT) -> ( PT = rref(_, _), \+ cpp_arg_lvalue(A) -> S = 4 ; S = 3 )   % the SAME type, registered class or not, in one spelling (`unsigned' is `unsigned int'): two plain structs alike fit each other
        ;   cpp_class_of_type(AT1, AC), \+ cpp_class_of_type(PT1, _), cpp_conv_result(AC, PT1, RCT)   % a class with a conversion operator to the parameter's kind
        ->  ( ccl_resolve_type(PT1, RP), cpp_bare_type(RP, B1), cpp_bare_type(RCT, B2), B1 == B2 -> S = 1.5 ; S = 1 )   % ... and to the parameter's own scalar type 1.5 (1.6.114): `f(d)' of a class derived from Base with `operator int()' calls `f(const Base &)' beside `f(int)', as clang++ does; both were 2, and the first declared won
        ;   cpp_pointerish(PT1), cpp_null_constant(A) -> S = 2                        % a literal 0 IS a pointer's value
        ;   cpp_pointerish(PT1), ccl_nullptr_type(AT1) -> S = 2                       % ... and so is a `std::nullptr_t' (0.206)
        ;   ccl_resolve_type(PT1, PM), PM = memptr(_, _, _), ccl_resolve_type(AT1, AM), AM = memptr(_, _, _) -> cpp_memptr_fit(PM, AM, S)
        ;   cpp_ptr_quals_fit(PT1, AT1, S0) -> S = S0
        ;   cpp_pointerish(PT1), cpp_pointerish(AT1) -> ( cpp_pointer_fit(PT1, AT1) -> ( cpp_void_for_class(PT1, AT1) -> S = 1 ; S = 2 ) ; S = 0 )   % B * to A * is a better conversion than B * to void * ([over.ics.rank]/4.2; 0.117): `cout << in.rdbuf()' took the member over `const void *', declared first, and printed the filebuf's address
        ;   ccl_is_arith(PT1), ccl_is_arith(AT1) -> cpp_arith_fit(PT1, AT1, S)
        ;   cpp_class_of_type(AT1, GC), cpp_generic_takes(GC, PT1) -> S = 1.5             % a captureless generic lambda's conversion (1.6.214, cpp_generic_takes/2)
        ;   S = 0 )
    ;   S = 1 ).
%% A CAPTURELESS GENERIC LAMBDA'S CLOSURE CONVERTS TO A POINTER TO A FUNCTION OF AS MANY PARAMETERS, a pack among its own any number ([expr.prim.lambda.closure]/9; 1.6.214)
cpp_generic_takes(C, T) :- cpp_generic_closure(C), cpp_fn_target(T, fn(_, Ps, _)), cpp_class(C, cls(_, _, Ms, _, _, _)), member(template(_, _, method(_, _, _, operator('()'), Qs, V, _)), Ms),
    length(Ps, N), length(Qs, K), ( N =:= K -> true ; N >= K - 1, ( V == yes -> true ; last(Qs, Q), arg(1, Q, pack(_)) ) ), !.
%% A PROMOTION IS BETTER THAN A CONVERSION ([over.ics.rank]/4.2, [conv.prom], [conv.fpprom]; 0.127): 2.5 against 2, so
%% `p(short)' beside `p(long)' and `p(int)' calls `p(int)', and `std::cout << c' of an enum is the int inserter. Both
%% were 2, the first declared won -- `p(long)', and for an enum basic_ostream's FIRST member, `operator<<(bool)'. A
%% SCOPED enum converts to no other arithmetic type ([dcl.enum]/10): no fit.
cpp_arith_fit(PT, AT, 0) :- ccl_resolve_type(AT, base(_, [E])), compound(E), ( E = enum(Tag, _) ; E = enum_class(Tag, _) ), ccl_scoped_enum(Tag), !.
cpp_arith_fit(PT, AT, S) :- ( cpp_promotes_to_underlying(AT, PT) -> S = 2.75 ; cpp_promotes_to(AT, PT) -> S = 2.5 ; S = 2 ).   % an enum with a FIXED underlying type promotes better to that type than to its promoted type ([over.ics.rank]/4.2): `std::cout << e' of an `enum : unsigned char' is the unsigned char inserter
cpp_promotes_to_underlying(AT, PT) :- ccl_resolve_type(AT, base(_, [E])), compound(E), ccl_enum_spec_members(E, Ms), is_list(Ms), memberchk(enum_base(B), Ms), !,
    ccl_resolve_type(B, RB), cpp_bare_type(RB, BB), ccl_resolve_type(PT, RP), cpp_bare_type(RP, BB).
cpp_promotes_to(AT, PT) :- ccl_resolve_type(PT, RP), cpp_bare_type(RP, BP), cpp_promotion_target(AT, T), ccl_resolve_type(T, RT), cpp_bare_type(RT, BP), !.
cpp_promotion_target(AT, T) :- ccl_resolve_type(AT, RA), RA = base(_, S),
    (   S == [float] -> T = base([], [double])                                                                        % [conv.fpprom]
    ;   S = [E], compound(E), ccl_enum_spec_members(E, Ms) -> ccl_enum_underlying(Ms, U), ( T = U ; ccl_promote(U, T) )   % an enum: its underlying type, and that promoted ([conv.prom]/4)
    ;   ccl_is_integer(RA), \+ ccl_is_bitint(RA), ccl_promote(RA, T), T \== RA ).                                        % the integral promotions
%% A POINTER TO MEMBER FOR ONE (0.181): the same type is exact whatever its parameters are named (`int (A::*)(int)'
%% written names its parameter `anon', `&A::f' has the member's own names), and a member function type of other
%% qualifiers converts to none ([conv.mem]): `g(&A::cf)' is `g(int (A::*)(int) const)', where every pointer to member fit
%% every other at 2 and the first `g' declared took it. Any other pair keeps that fit.
cpp_memptr_fit(PM, AM, S) :- ( cpp_memptr_key_same(PM, AM) -> S = 3 ; cpp_memptr_quals_differ(PM, AM) -> S = 0 ; nb_getval('$cpp_in_lib', no), catch(cpp_memptr_misfit(PM, AM, none, _), _, fail) -> S = 0 ; S = 2 ).
cpp_memptr_key_same(memptr(PC, _, PT), memptr(AC, _, AT)) :- catch(( cpp_type_key(memptr(PC, [], PT), K), cpp_type_key(memptr(AC, [], AT), K) ), _, fail), !.
cpp_memptr_quals_differ(memptr(_, _, PT), memptr(_, _, AT)) :- ccl_resolve_type(PT, fn(_, _, PV)), ccl_resolve_type(AT, fn(_, _, AV)), cpp_fn_q(PV, _, PQs0), cpp_fn_q(AV, _, AQs0), cpp_quals_no_nx(PQs0, PQs), cpp_quals_no_nx(AQs0, AQs), PQs \== AQs.   % ... but the function pointer conversion, which takes a noexcept away ([conv.fctptr]; 1.6.214): `int (D::*p)(int) const = &D::h;' over `int h(int) const noexcept' was refused
cpp_quals_no_nx(Qs0, Qs) :- findall(Q, ( member(Q, Qs0), Q \== noexcept ), Qs1), sort(Qs1, Qs).
cpp_void_for_class(P, A) :- ccl_resolve_type(P, ptr(_, PE)), ccl_resolve_type(PE, base(_, [void])), ccl_resolve_type(A, ptr(_, AE)), cpp_pointee_kind(AE, class(_)), !.
cpp_pointerish(T) :- ccl_resolve_type(T, R), ( R = ptr(_, _) ; R = arr(_, _) ; R = fn(_, _, _) ; R = memptr(_, _, _) ), !.   % a function decays to a pointer; a pointer to member takes a null pointer constant ([conv.mem]/1: `_CmpUnspecifiedParam(int _CmpUnspecifiedParam::*)' is how <compare> takes the literal 0 of `o < 0')
%% ... BY WHAT THEY POINT TO: `void *' takes any object pointer, a FUNCTION pointer takes only a function, a pointer
%% to a class one to a class; the rest -- the scalars, `char *' to `const char *' -- fit as they always did. Scored
%% as any two pointers, basic_ostream's manipulator inserter, `operator<<(basic_ostream &(*)(basic_ostream &))',
%% took `cout << "hello"' and the literal was CALLED.
%% A QUALIFICATION CONVERSION IS OF THE EXACT MATCH'S RANK ([over.ics.scs], Table; [over.ics.rank]/3.2.1 and 3.2.5; 1.6.196): `char *' for `const
%% char *' is better than for `const void *', which was called where it was declared first, and `void *' takes a `char *' before
%% `const void *'. In the program's code
cpp_ptr_quals_fit(PT, AT, S) :- nb_getval('$cpp_in_lib', no), ccl_resolve_type(PT, ptr(_, P0)), ccl_resolve_type(AT, AR), ( AR = ptr(_, A0) ; AR = arr(_, A0) ), !, ccl_resolve_type(P0, P), ccl_resolve_type(A0, A), P \= fn(_, _, _), A \= fn(_, _, _),
    cpp_ptr_top(P, QP, X), cpp_ptr_top(A, QA, Y), \+ ( member(Q, QA), memberchk(Q, [const, volatile]), \+ memberchk(Q, QP) ), member(Q1, QP), memberchk(Q1, [const, volatile]), \+ memberchk(Q1, QA), !,
    ( X == Y -> S = 2.9 ; X = base([], [void]) -> ( cpp_void_for_class(PT, AT) -> S = 0.95 ; S = 1.95 ) ).
cpp_ptr_top(base(Q, Sp), Q, B) :- cpp_bare_type(base(Q, Sp), B).
cpp_ptr_top(ptr(Q, X), Q, ptr([], X)).
cpp_ptr_top(arr(K, E), Q, arr(K, X)) :- ccl_resolve_type(E, R), cpp_ptr_top(R, Q, X).   % (1.6.214): `f(&s)' of `char s[4]' calls f(void *) beside f(const void *)
cpp_pointer_fit(P, A) :- ccl_resolve_type(P, ptr(_, PE)), ccl_resolve_type(A, AR), ( AR = ptr(_, AE) ; AR = arr(_, AE) ; AR = fn(_, _, _), AE = AR ), !, cpp_pointee_fit(PE, AE).
cpp_pointer_fit(_, _).
cpp_pointee_fit(PE, AE) :- ccl_resolve_type(AE, fn(_, _, _)), !, ccl_resolve_type(PE, fn(R1, Ps1, V1)), ccl_resolve_type(AE, fn(R2, Ps2, V2)), cpp_fn_types_agree(fn(R1, Ps1, V1), fn(R2, Ps2, V2)).   % A FUNCTION FITS ONLY A FUNCTION POINTER: `cout << std::hex' went to the character-string inserter and printed the manipulator's code bytes; `cin >> std::noskipws' to the char extractor, writing into code
cpp_pointee_fit(PE, AE) :- ccl_resolve_type(PE, base(_, [void])), !, \+ ccl_resolve_type(AE, fn(_, _, _)).
cpp_pointee_fit(PE, AE) :- ccl_resolve_type(PE, fn(R1, Ps1, V1)), !, ccl_resolve_type(AE, fn(R2, Ps2, V2)), cpp_fn_types_agree(fn(R1, Ps1, V1), fn(R2, Ps2, V2)).   % a function pointer takes only a function OF ITS TYPE: `std::hex' is `ios_base &(ios_base &)', and the inserter over `basic_ostream &(*)(basic_ostream &)' would call it on the wrong sub-object
cpp_pointee_fit(PE, AE) :- cpp_pointee_kind(PE, K1), K1 \== other, !, cpp_pointees_agree(PE, AE).
cpp_pointee_fit(_, _).
%% two function types agree parameter for parameter and in their result, whatever the parameters are named
cpp_fn_types_agree(fn(R1, Ps1, V1), fn(R2, Ps2, V2)) :- cpp_fn_nx_off(V1, V), cpp_fn_nx_off(V2, V), cpp_types_agree(R1, R2), cpp_param_types_agree(Ps1, Ps2).   % noexcept aside (0.198): a function pointer conversion, and a noexcept function's declared type has no mark
cpp_param_types_agree([], []).
cpp_param_types_agree([P|Ps], [Q|Qs]) :- cpp_param_type_of(P, T1), cpp_param_type_of(Q, T2), cpp_types_agree(T1, T2), cpp_param_types_agree(Ps, Qs).
cpp_param_type_of(param(T, _), T).
cpp_param_type_of(param(T, _, _), T).
cpp_types_agree(T1, T2) :- cpp_type_or_self(T1, R1), cpp_type_or_self(T2, R2), ccl_resolve_type(R1, S1), ccl_resolve_type(R2, S2), cpp_bare_type(S1, B1), cpp_bare_type(S2, B2), B1 == B2.
cpp_type_or_self(T, R) :- ( catch(cpp_type(T, R0), _, fail) -> R = R0 ; R = T ).
%% the pointees agree where both are settled -- a class or a struct tag on each side, the same or the argument's derived from the parameter's; an arithmetic type on each side -- and where either is not
cpp_pointees_agree(PE, AE) :- cpp_pointee_kind(PE, K1), cpp_pointee_kind(AE, K2), cpp_pointee_kinds_agree(K1, K2).
cpp_pointee_kinds_agree(other, _) :- !.
cpp_pointee_kinds_agree(_, other) :- !.
cpp_pointee_kinds_agree(arith, arith) :- !.
cpp_pointee_kinds_agree(class(C), class(D)) :- ( D == C -> true ; cpp_class_fits(D, C) ), !.
cpp_pointee_kind(T, class(C)) :- cpp_class_of_type(T, C), !.
cpp_pointee_kind(T, class(N)) :- ccl_resolve_type(T, base(_, [struct(N, _)])), atom(N), !.
cpp_pointee_kind(T, class(N)) :- ccl_resolve_type(T, base(_, [union(N, _)])), atom(N), !.
cpp_pointee_kind(T, arith) :- ccl_resolve_type(T, R), ccl_is_arith(R), !.
cpp_pointee_kind(_, other).   % A POINTER TO A CLASS TAKES A POINTER TO THAT CLASS OR A CLASS DERIVED FROM IT ([conv.ptr]; 0.94): any class pointer took any, so libc++ 18's `__has_destroy<allocator<__tree_node>, string *>' held, `allocator<__tree_node>::destroy(__tree_node *)' ran the NODE's destructor on the string's address, and the string it destroyed lay eight bytes past the block (stdset3, a set of strings, nondeterministic)
cpp_category_mismatch(rref(_, T), A) :- cpp_arg_lvalue(A), \+ ( nb_getval('$cpp_in_lib', no), ( catch(cpp_class_of_type(T, C), _, fail) -> \+ cpp_arg_of_class(A, C) ; catch(cpp_rref_converts(T, A), _, fail) ) ), !.   % an lvalue by its desugared form too, a member of an xvalue none (0.121)
cpp_category_mismatch(rref(_, T), A) :- cpp_const_xvalue(A, X), \+ cpp_top_const(T), ( cpp_class_of_type(T, C) -> cpp_arg_of_class(X, C) ; cpp_arg_type(X, AT0), AT0 \== unknown, ccl_unref(AT0, AT), catch(cpp_lref_related(T, AT), _, fail) ), !.   % ... NOR A CONST XVALUE ([over.ics.ref], [dcl.init.ref]/5; 1.6.214): `M b = std::move(x);' of a `const M x' and `f(static_cast<const M &&>(x))' took `M(M &&)' and `f(M &&)', which wrote the const object, with no word
cpp_category_mismatch(ref(Q, base(Q2, _)), A) :- \+ memberchk(const, Q), ( \+ memberchk(const, Q2) ; memberchk(volatile, Q2), nb_getval('$cpp_in_lib', no) ), \+ cpp_lvalue(A), \+ A = move(_), !.   % a `const volatile' one binds no rvalue either ([dcl.init.ref]/5; 1.6.51): `r(0)' of `void r(const volatile int &)' took the exact road
cpp_category_mismatch(ref(Q, T), A) :- T = arr(_, _), \+ cpp_const_ref_to(Q, T), nb_getval('$cpp_in_lib', no), \+ cpp_lvalue(A), !.   % ... nor does one to an array (1.6.218): `w(std::move(a))' over `w(int (&)[3])' and `w(int (&&)[3])' was `call to 'w' is ambiguous'
%% ... BUT ONE OF ANOTHER ARITHMETIC TYPE IS CONVERTED, and the reference binds the temporary ([dcl.init.ref]/5.4; 1.6.214): `f(i)' of an int beside `f(int &&)' and
%% `f(char &&)' is the second's, and an array's for a pointer's; both were out, and the first declared took i itself
cpp_rref_converts(T, A) :- ccl_resolve_type(T, RT), cpp_arg_type(A, AT0), AT0 \== unknown, ccl_unref(AT0, AT), ccl_resolve_type(AT, RA), ( ccl_is_arith(RT) -> ccl_is_arith(RA), \+ cpp_lref_related(RT, RA) ; RT = ptr(_, _), RA = arr(_, _) ).
cpp_const_xvalue(A, X) :- ( A = move(X) ; A = call(scoped(_, move), [X]) ; ( A = member(_, _) ; ( A = comma(_, _) ; A = index(_, _) ), nb_getval('$cpp_in_lib', no) ), X = A, cpp_xvalue_object(A) ), !, ( catch(( cpp_arg_type(X, T0), T0 \== unknown, ccl_unref(T0, T) ), _, fail), cpp_top_const(T) -> true ; catch(cpp_obj_const(X, const), _, fail) ).
cpp_const_xvalue(A, A) :- A = call(F, _), ( F = tmpl(_, _) ; F = scoped(_, tmpl(_, _)) ), nb_getval('$cpp_in_lib', no), !, cpp_deep_form(A, A1), A1 = call(id(F1), _), atom(F1), catch(ccl_declared(F1, fn(rref(_, T), _, _)), _, fail), cpp_top_const(T).   % `a(fwd<const S>(x))', a member's initializer as written (1.6.247): it moved from the const object
cpp_const_xvalue(A, A) :- A = comma(_, B), !, nb_getval('$cpp_in_lib', no), \+ cpp_lvalue(A), cpp_const_xvalue(B, _).
cpp_const_xvalue(A, A) :- A = cond(_, P, Q), !, nb_getval('$cpp_in_lib', no), \+ cpp_lvalue(A), ( X = P ; X = Q ), catch(ccl_type_of(X, T), _, fail), T \== unknown, cpp_type_const(T), cpp_class_of_type(T, _), !.   % (1.6.247)
%% ... and one cast to its const class (1.6.274), the temporary that the cast is (cpp_const_shed/3)
cpp_const_xvalue(A, A) :- A = stmt_expr(block(Is)), nb_getval('$cpp_in_lib', no), is_list(Is), append(_, [expr(_, id(N))], Is), atom(N), sub_atom(N, 0, _, _, '$tmp'), !, catch(ccl_type_of(A, T), _, fail), T \== unknown, cpp_top_const(T), cpp_class_of_type(T, _).
cpp_const_xvalue(A, A) :- ( A = ccast(_, T0, _) -> cpp_type_or_self(T0, rref(_, T)) ; A = call(_, _), catch(cpp_call_ret_type(A, T1), _, fail), ( T1 = rref(_, T) -> true ; T1 \= ref(_, _), T = T1, ( cpp_class_of_type(T, _) -> true ; nb_getval('$cpp_in_lib', no), cpp_rec_tag(T, _) ) ) ), cpp_top_const(T).   % a const prvalue of a class too, `u = cmk(11)' over `const Tr cmk(int)'
%% a reference parameter takes the object: `move(x)' handed to `C &&' is x itself (its address), the move being the callee's
cpp_ref_args(Name, As, _) :- nb_current('$cpp_uneval', yes), nb_getval('$cpp_in_lib', no), ( ccl_declared(Name, fn(_, Ps, _)) -> true ; atom(Name), cpp_callee_params(id(Name), Ps) ), cpp_args_way_bad(Ps, As), !, cpp_refuse_stmt(base_way).   % (1.6.294)
cpp_ref_args(Name, As, As1) :- ccl_declared(Name, fn(_, Ps, _)), !, ( cpp_raw_params(Ps) -> As1 = As ; cpp_ambig_arg(Name, Ps, As, cpp_ref_args_(Ps, As, As1)) ).   % the table's ONE type of a name may be a template's raw signature (`abs' after <chrono>): no pass is read off it (0.136)
cpp_ref_args(Name, As, As1) :- atom(Name), cpp_callee_params(id(Name), Ps), !, cpp_ref_args_(Ps, As, As1).   % a pointer or a reference to function named by a local, a parameter or a global
cpp_ref_args(_, As, As).
cpp_ref_args_of(Name, As, _) :- nb_current('$cpp_uneval', yes), nb_getval('$cpp_in_lib', no), ccl_declared(Name, fn(_, [_|Ps], _)), cpp_args_way_bad(Ps, As), !, cpp_refuse_stmt(base_way).
cpp_ref_args_of(Name, As, As1) :- ccl_declared(Name, fn(_, [_|Ps], _)), !, cpp_ambig_arg(Name, Ps, As, cpp_ref_args_(Ps, As, As1)).   % a method's or constructor's: the object apart
cpp_ref_args_of(_, As, As).
%% ... an argument of a requirement or a decltype whose way to the parameter's class no conversion takes (1.6.294; cpp_way_barred/3): the lowering, which says it of a call that runs, never sees one
cpp_args_way_bad(Ps, As) :- ( cpp_class_ctx(Cx) -> true ; Cx = none ), cpp_args_way_bad_(Ps, As, Cx).
cpp_args_way_bad_([P|Ps], [A|As], Cx) :- ( ( P = param(PT, _) ; P = param(PT, _, _) ), cpp_val_way_bad(PT, A, Cx) -> true ; cpp_args_way_bad_(Ps, As, Cx) ).
cpp_val_way_bad(PT, A, Cx) :- catch(( cpp_arg_type(A, AT), AT \== unknown, ( cpp_way_classes(AT, PT, D, B) -> true ; cpp_way_object(AT, PT, D, B) ) ), _, fail), cpp_way_barred(D, B, Cx), !.
cpp_way_object(AT, PT, D, B) :- cpp_class_of_type(PT, B), ccl_unref(AT, AT1), cpp_class_of_type(AT1, D), D \== B, cpp_derives(D, B), \+ cpp_converting(B, AT1).   % ... a parameter's own object, made by its copy or its move
cpp_ref_args_([], As, As).
cpp_ref_args_(_, [], []).
cpp_ref_args_([P|Ps], [A|As], [id(Inst)|Bs]) :- ( P = param(PT, _) ; P = param(PT, _, _) ), cpp_fn_template_ref(A, F), cpp_fn_target(PT, FnT), cpp_deduce_target(F, FnT, Inst), !, cpp_ref_args_(Ps, As, Bs).   % A TEMPLATE'S NAME TAKES ITS INSTANCE from the parameter's target type, here where the candidate is chosen
cpp_ref_args_([P|Ps], [A|As], [cast(PT1, A)|Bs]) :- ( P = param(PT, _) ; P = param(PT, _, _) ),   % ... and ACCEPTING a null pointer constant is not CONVERTING it: bound to a `const _T1 &' the literal materialized an INT temporary whose address went out as the pointer, so `pair<int *, ptrdiff_t> p(0, 0)' held a non-null first
    ( PT = ref(_, _) ; PT = rref(_, _) ), \+ cpp_nullptr_param(PT), cpp_null_to_pointer(PT, A), ccl_unref(PT, PT1), !, cpp_ref_args_(Ps, As, Bs).
cpp_ref_args_([P|Ps], [A|As], Bs) :- nonvar(A), A \= init(_), nb_getval('$cpp_in_lib', no), ( P = param(PT, _) ; P = param(PT, _, _) ), cpp_via_derived(PT, A, A1), !, cpp_ref_args_([P|Ps], [A1|As], Bs).   % (1.6.296)
cpp_ref_args_([P|Ps], [A0|As], [A1|Bs]) :- nonvar(A0), A0 = init(Is), ( Is == [] -> A = nullptr ; Is = [item([], A)] ), ( P = param(PT, _) ; P = param(PT, _, _) ), nb_getval('$cpp_in_lib', no), ccl_unref(PT, PT1), catch(ccl_resolve_type(PT1, memptr(_, _, _)), _, fail), !,   % braces for a pointer to member (1.6.295; [dcl.init.list]/3.9): `f({})' over `f(int S::*)' was `not lowered yet: expr(init([]))'
    ( cpp_null_arg(A) -> Bs0 = [cast(PT1, nullptr)] ; Bs0 = [A] ), ( Is = [_], PT \= ref(_, _), PT \= rref(_, _) -> length(Ps, NPs), cpp_braced_warn(arg(NPs), A) ; true ), cpp_ref_args_([P], Bs0, [A1]), cpp_ref_args_(Ps, As, Bs).
cpp_ref_args_([P|Ps], [A0|As], Bs) :- nonvar(A0), A0 = init([item([], A)]), nonvar(A), A \= init(_), nb_getval('$cpp_in_lib', no), ( P = param(PT, _) ; P = param(PT, _, _) ), cpp_braced_through(PT, A), !, cpp_ref_args_([P|Ps], [A|As], Bs).
cpp_ref_args_([P|Ps], [A|As], [A1|Bs]) :- ( P = param(PT, _) ; P = param(PT, _, _) ), cpp_ref_made(PT, A, A1), !, cpp_ref_args_(Ps, As, Bs).
cpp_ref_args_([P|Ps], [A|As], [A1|Bs]) :- ( P = param(PT, _) ; P = param(PT, _, _) ), cpp_conv_to(A, PT, A1), A1 \== A, !, cpp_ref_args_(Ps, As, Bs).   % a class value through its conversion operator
cpp_ref_args_([P|Ps], [A|As], [A1|Bs]) :- ( P = param(PT, _) ; P = param(PT, _, _) ), !, ( ( PT = rref(_, _) ; PT = ref(_, _) ), cpp_unmoved(A, X), \+ cpp_made_of_moved(PT, X) -> A1 = X ; A1 = A ), cpp_ref_args_(Ps, As, Bs).
cpp_ref_args_([_|Ps], [A|As], [A|Bs]) :- cpp_ref_args_(Ps, As, Bs).
%% ... A LIST OF ONE ITEM THAT IS THE ITEM ([dcl.init.list]/3.9; 1.6.295): an object that the reference binds to itself, `f({p})' over `f(P &)', and a class's value that a conversion function makes a scalar, `f({p})' over `f(int)',
%% were `not lowered yet: expr(init(...))' and `no conversion from 'P' to 'int'', valid programs
cpp_braced_through(PT, A) :- ( PT = ref(_, X) ; PT = rref(_, X) ), cpp_ics_type(X, N), cpp_ics_arg(A, v(U, _, _, _, _)), cpp_ics_related(N, U), !.
cpp_braced_through(PT0, A) :- ccl_unref(PT0, PT), cpp_braced_scalar_type(PT), cpp_ics_arg(A, v(b(_, class(_)), _, _, _, _)), cpp_narrow_check(PT0, A).
%% ... of an item that no walk has met, by its type
cpp_braced_through(Ctx, PT, A) :- cpp_quiet_type(Ctx, A, _, T0), T0 \== unknown, ccl_unref(T0, T), ( ( PT = ref(_, X) ; PT = rref(_, X) ) -> cpp_ics_type(X, N), cpp_ics_type(T, U), cpp_ics_related(N, U) ; cpp_class_of_type(T, _), cpp_braced_through(PT, deref(cast(ptr([], T), int(0)))) ), !.
%% ... and of a temporary that the read made of the value, `gt(row(3, 4))' over a vector<int>, the temporary, not what a move takes out of it (1.6.214): the reference bound a copy that nothing dropped
%% ... BUT WHERE THE REFERENCE IS BOUND TO A TEMPORARY OF ANOTHER CLASS THAT THE MOVED VALUE MAKES (1.6.295; [dcl.init.ref]/5.4.1): `f(std::move(b))' over `f(G &&)' and `G(B &&)' handed b's own bytes for a G, in every
%% version, since the constructor was asked with b an lvalue and none took it
cpp_made_of_moved(PT, X) :- nb_getval('$cpp_in_lib', no), ccl_unref(PT, T), catch(cpp_class_of_type(T, C), _, fail), atom(C), \+ cpp_lib_class(C), catch(cpp_class_of_type_of(X, D), _, fail), atom(D), D \== C, \+ cpp_derives(D, C).
cpp_unmoved(move(X), X) :- !.
cpp_unmoved(comma(P, move(X)), comma(P, X)) :- P = assign('=', '$init'(id(V)), _), X == id(V).
%% A REFERENCE TO A CONST POINTER BINDS THE POINTER THAT AN ARRAY BECOMES (1.6.214; [dcl.init.ref]/5.4.2, [conv.array]): the temporary is the converted value's; `f(arr)' over a
%% `const int *const &' handed the array's own address as the pointer's, a segmentation fault. A bool's is the lowering's, with its conversion's words (ir_ref_converts/3)
cpp_ref_made(PT, A, cast(X1, A)) :- catch(( ( PT = ref(_, X0) ; PT = rref(_, X0) ), ccl_strip_quals(X0, X1), ccl_resolve_type(X1, X), X = ptr(_, _), \+ cpp_string_literal(A, _),
    A \= init(_), cpp_arg_type(A, AT0), AT0 \== unknown, ccl_unref(AT0, AT), ccl_resolve_type(AT, arr(_, _)) ), _, fail), !.
%% THE PARAMETERS OF A CALL'S CALLEE WHERE IT IS NO NAME OF A FUNCTION BUT AN EXPRESSION OF FUNCTION TYPE (0.117): a pointer to function, a
%% reference to one (libc++'s `__invoke' writes `static_cast<_Fp &&>(__f)(static_cast<_Args &&>(__args)...)' with `_Fp' a function
%% reference), a function pointer member or element. Its arguments take the passes a call by name gives them -- the reference
%% parameters their objects, the conversion operators, the copies of a class taken by value -- read off the FUNCTION TYPE; they
%% took none, so `std::invoke(bump, std::ref(c), 5)' over `void bump(Counter &, int)' passed the reference_wrapper's address as the
%% Counter, and every `std::thread t(bump, std::ref(c), 500)' ran the callee on the thread block's bytes
cpp_callee_params(F, Ps) :-
    catch(ccl_type_of(F, T0), _, fail), T0 \== unknown, ccl_unref(T0, T1), ccl_resolve_type(T1, T2),
    (   T2 = ptr(_, FT) -> true ; FT = T2 ),
    ccl_resolve_type(FT, fn(_, Ps, _)).
%% a type that holds an owner: an own pointer, an own array, a struct with one inside
cpp_holds_owners(T) :- ck_own_type(T), !.
cpp_holds_owners(T) :- ccl_resolve_type(T, base(_, [struct(_, Ms)])), Ms \== none, member(member(MT, _, _), Ms), cpp_holds_owners(MT), !.
cpp_holds_owners(T) :- catch(ccl_inst_drop_of(T, _), _, fail), !.   % AN INSTANCE WITH A DROP HOLDS OWNERS (1.6.142): `array<string, 3>', its strings in an array member, moves as a vector does
cpp_holds_owners(T) :- catch(ccl_resolve_type(T, arr(_, ET)), _, fail), cpp_holds_owners(ET), !.   % an array of such (1.6.214): `struct P { vector<int> vs[2]; };' copied the vectors' bytes, a double free with no word
%% ... AND ONE THAT NOTHING COPIES (1.6.214): an own pointer or an own array, an instance's object whose type macro has no clone, and
%% what holds one; an instance that has a clone is copied by it (cpp_clone_of/2), a class by its own copy constructor
cpp_holds_uncloned(T) :- ck_own_type(T), !.
cpp_holds_uncloned(T) :- cpp_clone_of(T, _), !, fail.
cpp_holds_uncloned(T) :- catch(ccl_resolve_type(T, arr(_, ET)), _, fail), !, cpp_holds_uncloned(ET).
cpp_holds_uncloned(T) :- cpp_class_of_type(T, C), !, \+ cpp_written_copy_ctor(C), catch(ccl_resolve_type(T, base(_, [struct(_, Ms)])), _, fail), is_list(Ms), member(member(MT, _, _), Ms), cpp_holds_uncloned(MT), !.
cpp_holds_uncloned(T) :- cpp_holds_owners(T).
cpp_clone_of(T, F) :- catch(ccl_inst_drop_of(T, _), _, fail), ccl_clone_known(T, F).
cpp_cloned_class(C) :- atom(C), nb_getval('$ccl_instances', Is), Is = [_|_], \+ cpp_lib_class(C), \+ '$cpp_union'(C), \+ cpp_written_copy_ctor(C), T = base([], [typedef(C)]), cpp_holds_owners(T), \+ cpp_holds_uncloned(T).
%% ... and an object of it, or of a class derived from it, which its implicit copy takes though it has no constructor
cpp_cloned_value(C, E) :- cpp_cloned_class(C), cpp_lvalue(E), cpp_class_of_type_of(E, D), cpp_class_fits(D, C), !.
cpp_has_ctors(C) :- cpp_class(C, cls(_, _, Ms, _, _, _)), memberchk(ctor(_, _, _, _, _), Ms), !.
cpp_has_ctors(C) :- '$cpp_mt'(C, ctor, _, _), !.                                              % a constructor template
cpp_has_ctors(C) :- cpp_implicit_ctor_needed(C).
cpp_has_ctors(C) :- cpp_deep_copied(C).
cpp_has_ctors(C) :- cpp_closure_class(C), cpp_cloned_class(C).   % ... or an instance's object that its clone copies (1.6.214)
%% ... none but the memberwise copy that a member's copy gives it: braces make it, item by item (1.6.214)
cpp_ctorless(C) :- \+ ( cpp_class(C, cls(_, _, Ms, _, _, _)), memberchk(ctor(_, _, _, _, _), Ms) ), \+ '$cpp_mt'(C, ctor, _, _), \+ cpp_implicit_ctor_needed(C).
%% the class of a member's type, or of an array member's element
cpp_elem_or_self_class(MT, MC) :- ( catch(ccl_resolve_type(MT, arr(_, ET)), _, fail) -> cpp_elem_or_self_class(ET, MC) ; cpp_class_of_type(MT, MC) ), atom(MC), !.
%% A CLASS OF THE PROGRAM THAT HOLDS AN OBJECT WHOSE COPY IS A FUNCTION'S HAS A MEMBERWISE COPY OF ITS OWN (1.6.196; [class.copy.ctor]/14):
%% `struct K { C c; int z; };' over a class with a copy constructor and no destructor was copied as its bytes, `K k2 = k;', `f(k)', `return
%% k;', a member, an element and a capture, the copy constructor never run, with no word; and `K g(const K &k) { return k; }' over a
%% std::string was refused, `return_of_a_class_with_destructor'. A closure is one ([expr.prim.lambda.closure]/15): `auto m = l;' and
%% `f(l)' over `[c] {...}' copied the bytes, and over a std::string were refused, `copy_of_a_class_with_destructor'. One that holds an owner is moved whole, never copied, as the safe part has it. A class that writes its copy or its move constructor has its own
cpp_deep_copied(C) :- atom(C), '$cpp_deepc'(C, V), !, V == yes.
cpp_deep_copied(C) :- atom(C), ( \+ cpp_lib_class(C) -> true ; cpp_aggregate_class(C) ), \+ '$cpp_union'(C),   % (a library's aggregate too, 1.6.294: `std::array<C, 2> z = x;' over a class C with a copy constructor and no destructor copied the bytes)
    cpp_class(C, cls(_, Data, _, _, _, _)), ( cpp_deep_copied_(C, Data), \+ catch(cpp_holds_owners(base([], [typedef(C)])), _, fail) -> V = yes ; V = no ), assertz('$cpp_deepc'(C, V)), V == yes.
%% ... AND ONE WITH A TABLE ([class.copy.ctor]/11.1, /14; 1.6.214): its copy is an object of the class, whatever the class of the object that it is copied from, and the bits
%% hold the derived class's table -- `int f(V v) { return v.a(); }' of a U, or of a `V &' to one, called U's a, with no word, and so did a returned, a cast and a thrown copy
cpp_deep_copied_(C, _) :- \+ ( member(K, [copy_ctor, move_ctor]), catch(cpp_sdecl(C, K, B), _, fail), B \== default ), cpp_polymorphic(C), !.
cpp_deep_copied_(C, Data) :- \+ ( member(K, [copy_ctor, move_ctor]), catch(cpp_sdecl(C, K, B), _, fail), B \== default ),   % (a defaulted one is the memberwise one, 1.6.294: `T give(T x) { return x; }' over `C(const C &) = default;' copied the bytes)
   
    ( cpp_direct_bases(C, Bs), member(MC, Bs), atom(MC) ; member(member(MT, N, _), Data), atom(N), \+ sub_atom(N, 0, 2, _, '$v'), MT \= ref(_, _), MT \= rref(_, _), catch(cpp_elem_or_self_class(MT, MC), _, fail) ), MC \== C, cpp_ret_constructs(MC), !.
%% ... AND ONE WITH A DESTRUCTOR OF ITS OWN THAT HOLDS NO POINTER (1.6.283; [class.copy.ctor]/6): `G h = g;' of `struct G { int a; ~G() { } };' and `k = 7;' over a converting constructor were refused, `copy_of_a_class_with_destructor'. One that holds a pointer
%% is refused still: its two copies would each free what it points to
cpp_plain_copied(C) :- atom(C), nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), cpp_dtor(C, _), \+ '$cpp_union'(C), \+ catch(cpp_sdecl(C, copy_ctor, _), _, fail), \+ catch(cpp_sdecl(C, move_ctor, _), _, fail), \+ cpp_closure_class(C), \+ cpp_holds_pointer(C, 8), \+ catch(cpp_holds_owners(base([], [typedef(C)])), _, fail), !.
cpp_holds_pointer(_, 0) :- !.
cpp_holds_pointer(C, K) :- ( cpp_class_l(C, cls(_, Data, _, _, _)) -> true ; catch(ccl_tag(C, Data), _, fail), is_list(Data) ), !, K1 is K - 1, ( member(member(MT, _, _), Data), cpp_pointer_in(MT, K1) ; cpp_direct_bases(C, Bs), member(B, Bs), cpp_holds_pointer(B, K1) ), !.
cpp_holds_pointer(_, _).
cpp_pointer_in(T, K) :- catch(ccl_resolve_type(T, R), _, fail), !, ( R = ptr(_, P) -> \+ catch(ccl_resolve_type(P, fn(_, _, _)), _, fail) ; R = arr(_, E) -> cpp_pointer_in(E, K) ; ccl_is_arith(R) -> fail ; ( R = ref(_, _) ; R = rref(_, _) ; R = memptr(_, _, _) ) -> fail ; cpp_rec_tag(R, X), atom(X) -> cpp_holds_pointer(X, K) ; true ).
cpp_pointer_in(_, _).
%% AN AGGREGATE ([dcl.init.aggr]): no constructor WRITTEN OUT -- the defaulted copy and move (memberwise markers)
%% and the implicit constructor made for a member that constructs do not count -- no constructor template, no
%% virtual function or base. `Val{"beta", 2}' over a promoted struct holding a string list-initializes member by
%% member; taken for a class with constructors it asked for `Val(const char *, int)' and refused.
%% ... AND NO DATA MEMBER THAT IS PRIVATE OR PROTECTED, NOR SUCH A BASE (1.6.196; [dcl.init.aggr]/1.2, /1.4): `P p{1, 2}' over `class P { int
%% a; public: int b; };' stored the 1 into the private a, where clang++ says `no matching constructor for initialization of 'P''. A class of the
%% program's, whose accesses are noted ('$cpp_acc'/3)
cpp_aggregate_class(C) :- cpp_aggregate_shape(C), \+ cpp_agg_hidden_part(C).
cpp_agg_hidden_part(C) :- '$cpp_acc'(C, N, A), cpp_acc_rank(A, R), R > 0, atom(N), cpp_class_l(C, cls(_, Data, _, _, _)), memberchk(member(_, N, _), Data), !.
cpp_agg_hidden_part(C) :- '$cpp_bacc'(C, _, A), cpp_acc_rank(A, R), R > 0, !.
cpp_aggregate_shape(C) :- cpp_class(C, cls(_, _, Ms, _, _, _)), \+ ( member(ctor(_, _, _, I, _), Ms), I \= memberwise(_, _) ), \+ '$cpp_mt'(C, ctor, _, _), \+ cpp_polymorphic(C), \+ '$cpp_vbase'(C), \+ '$cpp_lvb'(C, _, _).
%% AN AGGREGATE WHOSE MEMBER CONSTRUCTS (1.6.56): a data member of a class with constructors, or an array of them. Such a
%% member whose class has no default constructor deletes the implicit one (cpp_members_default/2), so the class is none of
%% cpp_implicit_ctor_needed/1's, and a local's and a global's braces went on as C's: `Z z = {1, 2}' over `struct Z { int a; Y
%% y; }' with `Y(int j) : v(j * 10)' stored the 2 into y's bytes, a SILENT WRONG ANSWER, and an empty Y was `excess elements
%% in struct initializer'. A temporary's road asked this already (cpp_temporary/4)
cpp_agg_member_constructs(C) :- cpp_aggregate_class(C), cpp_class_l(C, cls(_, Data, _, _, _)), member(member(MT, _, _), Data), cpp_elem_class(MT, MC), ( cpp_has_ctors(MC) -> true ; cpp_dtor_there(MC) -> true ; cpp_agg_member_constructs(MC) ), !.   % at any depth, and one that is destroyed (1.6.196)
cpp_agg_member_constructs(C) :- cpp_direct_bases(C, Bs), member(B, Bs), atom(B), ( cpp_has_ctors(B) -> true ; cpp_dtor_there(B) -> true ; cpp_agg_member_constructs(B) ), cpp_aggregate_class(C), !.   % ... and a base (1.6.214): `D d{{22}, 4};' of `struct D : Q { int z; }' over a Q with a destructor
%% an array's element that its initializer makes: a class with constructors, one with a destructor, and an aggregate that holds a member which
%% constructs (1.6.196): `A a[2] = {{5}, {"z"}};' over `struct A { W w; int k = 4; };' and a W of `W(long)' and `W(const char *)' took the items' bytes --
%% W's constructor never run, the literal's address in the long, k zero -- with no word
cpp_elem_made(C) :- ( cpp_has_ctors(C) -> true ; cpp_dtor_there(C) -> true ; cpp_agg_member_constructs(C) ).
cpp_implicit_ctor_needed(C) :- cpp_class(C, cls(B, Data, Ms, _, Defaults, _)), ( memberchk(ctor(_, _, _, _, _), Ms) -> '$cpp_default_ctor'(C) ; '$cpp_mt'(C, ctor, _, _) -> '$cpp_default_ctor'(C) ; true ), \+ cpp_closure_class(C),   % ... AND A CONSTRUCTOR TEMPLATE IS A USER-DECLARED CONSTRUCTOR ([class.default.ctor]/1): it suppresses the implicit default constructor as a written one does. libc++ 18's `__compressed_pair' has ONLY templates -- `template <bool _Dummy = true, class = __enable_if_t<...>> explicit __compressed_pair() : _Base1(__value_init_tag()), _Base2(__value_init_tag()) {}' -- and the implicit one made beside it took the SAME NAME (`C.C.0'), was emitted first, and constructed neither base: the tree's end node was garbage and `std::map' walked it   % `C() = default' BESIDE OTHER CONSTRUCTORS is the implicit default constructor too ([class.default.ctor]): it constructs the base and the members -- optional's chain ends in a storage whose default constructor nulls the pointer, and `std::optional<int &> none;' was left as garbage, `has_value()' true   % a CLOSURE has no default constructor: it is built from its captures (the compound literal), and libc++'s `[this, __p]' captures an iterator BY VALUE, a class with constructors
    ( Defaults \== [] ; B \== none, cpp_has_ctors(B) ; cpp_extra_made(C) ; cpp_has_table(C) ; '$cpp_vb_holder'(C, _) ; member(member(MT, _, _), Data), cpp_elem_class(MT, MC), cpp_has_ctors(MC) ; member(member(AT, _, _), Data), cpp_anon_parts(AT, Ns), cpp_anon_dmi(Ns) ), !,   % ... an anonymous union's default member initializer among them (1.6.55)
    cpp_members_default(Data, Defaults),
    \+ ( B \== none, \+ cpp_abstract_vbase(C, B), ( cpp_no_default_ctor(B) -> true ; cpp_default_hidden(B, 1) ) ),                     % ... and a BASE with no default constructor deletes it too ([class.default.ctor]/2): made, its body would refuse the base (0.112)
    \+ ( \+ cpp_lib_class(C), catch(cpp_direct_bases(C, DBs), _, fail), member(E, DBs), atom(E), E \== B, \+ '$cpp_lvb'(C, E, _), cpp_no_default_ctor(E) ),   % ... and a LATER base (1.6.214): `struct G : M, A { using A::A; };' over an A with no default constructor had one made, whose body refused A
    \+ ( \+ cpp_abstract_class(C), cpp_vbases_of(C, Vs), member(V, Vs), atom(V), V \== B, cpp_no_default_ctor(V) ).   % ... and so does a VIRTUAL BASE, an indirect one too, which the complete object constructs (1.6.62): made, its body refused it, `base_constructor('A')' at the class's line
%% ... over a later base of the program that constructs (1.6.196; [class.default.ctor]/3): `struct A : P, Z { int a; };' over `Z() : z(3)' made none, and z was the stack's
cpp_extra_made(C) :- cpp_extra_slots(C, ESs), member(E-_, ESs), \+ cpp_lib_class(E), \+ '$cpp_lvb'(C, E, _), cpp_has_ctors(E), !, \+ ( member(E1-_, ESs), \+ '$cpp_lvb'(C, E1, _), cpp_no_default_ctor(E1) ).
%% ... unless C++ DELETES it: a member whose class has no default constructor leaves its holder without one too, and
%% the class stays the AGGREGATE it was written as -- libc++'s `__in_out_result' holds an `ostreambuf_iterator',
%% which takes a stream, and is built `return { a, b }'; making the implicit constructor refused the whole class
%% (member_not_constructed). The test asks no constructor to be emitted: a zero-argument one declared, or none at all.
cpp_default_parts(C) :- cpp_class(C, cls(B, Data, _, _, Defaults, _)), ( cpp_lib_class(C) -> cpp_members_default(Data, Defaults), \+ ( B \== none, cpp_no_default_ctor(B) ) ; true ).   % a class of the program is asked at its use (cpp_default_fault/2)
cpp_members_default([], _).
cpp_members_default([member(MT, N, _)|Ds], Defs) :-
    ( memberchk(N-_, Defs) -> true ; cpp_elem_class(MT, MC), cpp_has_ctors(MC) -> cpp_default_ctor_exists(MC), \+ cpp_default_hidden(MC, 0) ; true ),   % an array's element's class too (1.6.69): `struct H { M a[2]; };' over `M(int)' was `member_not_constructed('M', 0)' at its definition, which clang++ takes where nothing default-constructs H
    cpp_members_default(Ds, Defs).
cpp_default_ctor_exists(C) :- '$cpp_default_ctor'(C), !.   % `C() = default' beside other constructors, dropped at registration and noted (0.108): libc++'s coroutine_handle, `__handle_ = nullptr'
cpp_default_ctor_exists(C) :- '$cpp_mt'(C, ctor, TPs, ctor(_, Qs, Ps, _, _)), cpp_params_no_args(Ps), cpp_tparams_defaulted(TPs),
    catch(cpp_in_class(C, ( cpp_bind_defaults(TPs, [], B), cpp_constraints_hold(ctor, TPs, B), cpp_member_tmpl_req(C, Qs, [], B) )), _, fail), !.   % ... where its defaults BIND and its constraints hold: the default of `__enable_if_t<_And<is_default_constructible<_Tp>...>::value, int>' is the SFINAE, and a tuple of ref_views has no default constructor (`views::zip' over two vectors, `viewsmore.cpp')
cpp_default_ctor_exists(C) :- cpp_class(C, cls(_, _, Ms, _, _, _)),
    ( member(ctor(_, Q0, Ps, _, _), Ms), cpp_arity_fits(Ps, 0), \+ cpp_unmet_member(C, Q0, Ps, C) -> true ; \+ memberchk(ctor(_, _, _, _, _), Ms), \+ ( '$cpp_mt'(C, ctor, _, ctor(_, Qs, _, _, _)), \+ memberchk(inherited, Qs), \+ ( cpp_lib_class(C), '$cpp_mt'(C, ctor, _, ctor(_, _, Ps2, _, _)), cpp_params_no_args(Ps2) ) ) ).   % (the library's too where none of them takes no argument, std::reference_wrapper's; 1.6.214)
    % ... nor one whose requires-clause is not met (1.6.214): `is_default_constructible_v<V<char>>' over `V() requires (sizeof(T) == 4) {}' was true
    % ... nor a constructor template alone (1.6.196; [class.default.ctor]/1): `struct Hd { Opt<int> o; };' over one was refused at its definition
%% A CONSTRUCTOR TEMPLATE CALLABLE WITH NO ARGUMENT IS A DEFAULT CONSTRUCTOR (0.133; [class.default.ctor]/1 counts any
%% constructor that can be called with no argument): std::tuple's is `template <template <class...> class _And = _And,
%% __enable_if_t<_And<is_default_constructible<_Tp>...>::value, int> = 0> tuple()', its parameters none and its template
%% parameters all defaulted. Counted as none, it deleted the implicit default constructor of every class holding a tuple
%% (cpp_members_default), and a local of such a class was left as the stack had it: libc++ 21's `__formatter_tuple' holds
%% the elements' formatters in a tuple, and `std::format("{}", std::pair{1, 2})' parsed an int formatter of garbage
%% ("The type option contains an invalid value for an integer formatting argument").
cpp_tparams_defaulted([]).
cpp_tparams_defaulted([requires(_)|TPs]) :- !, cpp_tparams_defaulted(TPs).
cpp_tparams_defaulted([ttp(_, _)|TPs]) :- !, cpp_tparams_defaulted(TPs).
cpp_tparams_defaulted([tparam(K, _, D)|TPs]) :- ( cpp_pack_kind(K) -> true ; D \== none ), cpp_tparams_defaulted(TPs).
%% an implicit destructor: none of its own, a member with one to destroy
cpp_implicit_dtor_needed(C) :- '$cpp_vbase'(C), cpp_class(C, cls(B, _, Ms, _, _, _)), \+ memberchk(dtor(_, _, _), Ms), \+ ( cpp_dtor_def(C) ), B \== none, cpp_dtor_there(B), !.   % over a virtual base: the base's destructor runs on the sub-object where it lies, never on `this' as if at offset 0
cpp_implicit_dtor_needed(C) :- cpp_class_l(C, cls(B, Data, _, _, _)), B \== none, memberchk(member(_, '$vptr', _), Data), \+ '$cpp_vbase'(C), \+ cpp_empty_class(B),
    cpp_no_dtor_member(C), \+ cpp_dtor_def(C), cpp_dtor_there(B), !.   % ... and over a first base that is no longer at offset 0, behind the class's own table pointer (0.135): the base's destructor runs on the base where it lies, never on `this'
cpp_implicit_dtor_needed(C) :- '$cpp_vb_holder'(C, _), cpp_no_dtor_member(C), \+ ( cpp_dtor_def(C) ), !.   % a diamond's holder destroys its paths and the shared base itself
cpp_implicit_dtor_needed(C) :- cpp_class_l(C, cls(_, Data, _, _, _)), cpp_no_dtor_member(C), \+ ( cpp_dtor_def(C) ),
    member(member(MT, _, _), Data), cpp_elem_class(MT, MC), cpp_dtor_there(MC), !.
cpp_implicit_dtor_needed(C) :- \+ '$cpp_union'(C), cpp_class_l(C, cls(_, Data, _, _, _)), cpp_no_dtor_member(C), \+ ( cpp_dtor_def(C) ),
    member(member(MT, _, _), Data), cpp_elem_drop(MT), !.   % ... and over a member that holds an instance's object, dropped (1.6.137, cpp_member_dtor/4)
cpp_implicit_dtor_needed(C) :- cpp_extra_slots(C, ESs), member(E-_, ESs), \+ '$cpp_lvb'(C, E, _), cpp_dtor_there(E), cpp_no_dtor_member(C), \+ cpp_dtor_def(C), !.   % ... and over a LATER base with a destructor (0.177; [class.dtor]/8): the implicit destructor destroys it where it lies -- `struct T : P, Q {}' over `~Q()' had none, a local T never ran ~Q, a delete through a T * freed the bytes alone, and std::tuple<int, std::string> never destroyed its string (a leaf per element)
%% ... a destructor there, asked with none made (1.6.285): `cpp_dtor/2' makes an instance's, whose body may have an error that no use asks
cpp_dtor_there(C) :- cpp_class_l(C, _), ( \+ cpp_no_dtor_member(C) ; cpp_dtor_def(C) ; cpp_implicit_dtor_needed(C) ), !.
cpp_dtor_there(C) :- cpp_class_l(C, cls(B, _, _, _, _)), B \== none, cpp_dtor_there(B).
cpp_implicit_dtor(L, C, Fs) :- cpp_implicit_dtor_(L, C, F), cpp_nv_twin(C, F, cpp_implicit_dtor_(L, C, F2), F2, Fs, []).
cpp_implicit_dtor_(L, C, function(L, none, base([], [void]), Name, Params, false, Body1)) :-
    atomic_list_concat([C, '.dtor.0'], Name), cpp_this_type(C, [], [dying], ThisT), cpp_vtt_params(C, [param(ThisT, this)], Params),
    ( cpp_nv_body(C) -> true ; ccl_declare(Name, fn(base([], [void]), Params, false)) ),   % the base variant is declared under its own name (cpp_nv_twin)
    cpp_with_fsig(fsig(dtor, C, C, none, [], false, [], none), ( cpp_dtor_body(L, C, block([]), Body0), cpp_method_body(C, Params, Body0, Body1) )).
cpp_dtor(C, Name) :- cpp_own_dtor(C, Name), !.
cpp_dtor(C, Name) :- cpp_class_l(C, cls(B, _, _, _, _)), B \== none, cpp_dtor(B, Name0), cpp_base_dtor_name(C, Name0, Name).      % none of its own: the base's runs on it (the base at offset 0), the base-object one where the library ships it (0.252)
cpp_own_dtor(C, Name) :- cpp_class_l(C, _), ( \+ cpp_no_dtor_member(C) ; cpp_dtor_def(C) ; cpp_implicit_dtor_needed(C) ), !,
    ( cpp_class(C, cls(_, _, Ms, _, _, _)), memberchk(dtor(_, _, Body), Ms) -> true ; Body = implicit ), cpp_dtor_name(C, Body, Name), cpp_use_member(C, Name), ( Body == implicit -> cpp_impl_made(C, dtor) ; true ).
cpp_arity_fits(Ps, N) :- length(Ps, Max), Max >= N, cpp_required(Ps, Min), Min =< N.
cpp_required([], 0).
cpp_required([param(_, _, _)|_], 0) :- !.
cpp_required([_|Ps], N) :- cpp_required(Ps, N0), N is N0 + 1.

%% ---- names ----------------------------------------------------------------------
%% A MEMBER A LIBRARY HEADER DECLARES AND THE SHIPPED LIBRARY DEFINES is called by its Itanium name, at the one door
%% every member's name comes through -- the emission of its declaration, the call, the table's slot: `__num_put_base::
%% __identify_padding', `ctype<char>::do_narrow'. A constructor is `C1', a destructor `D1' (0.72's cpp_dtor_name,
%% folded in). Where the encoder has no spelling the member keeps its own name, and the link names it.
%% A CONST METHOD IS ANOTHER FUNCTION ([over.match.funcs]: the implicit object parameter differs): libc++ declares
%% `iterator find(const key_type &)' beside `const_iterator find(const key_type &) const', and under ONE name the
%% const one's result type was declared last and won every `auto it = m.find(3)' while the body emitted was the
%% other's -- a const_iterator cast from an iterator, which LLVM refused. Its name ends `.c'; a member the shipped
%% library defines keeps its Itanium symbol, which spells the const itself (`K').
%% A MEMBER WITH A TRAILING REQUIRES-CLAUSE IS ANOTHER FUNCTION ([dcl.decl]/4, [over.match.best]/2.6; 0.112): `.rq' and a
%% fold of the clause's text after the rest of the name, so `end() const' and `end() const requires same_as<...>'
%% (libc++'s iota_view) are two definitions and two declarations -- under one name the program's own class template
%% emitted both (`invalid redefinition') and a lazy library class took whichever was found first by that name
cpp_mangle_q(C, M, Qs, Ps, Name) :- select(ellipsis_twin, Qs, Qs1), !, cpp_mangle_q(C, M, Qs1, Ps, N0), atom_concat(N0, '.z', Name).   % a member with an ellipsis beside its plain twin (1.6.38, cpp_mark_va_twins/2)
cpp_mangle_q(C, M, Qs, Ps, Name) :- \+ M = operator(conv(_)), select(requires(R), Qs, Qs1), \+ cpp_shipped_member_q(C, M, Ps, Qs), !,
    cpp_mangle_q(C, M, Qs1, Ps, N0), cpp_req_key(R, K), atomic_list_concat([N0, '.rq', K], Name).
cpp_mangle_q(C, M, Qs, Ps, Name) :- select(explicit_this(_, T), Qs, Qs1), \+ cpp_lib_class(C), \+ memberchk(closure, Qs), !, cpp_mangle_q(C, M, Qs1, Ps, N0), cpp_params_key([param(T, anon)], K), atomic_list_concat([N0, '.x.', K], Name).   % (1.6.281): `g(this V &)' beside `g(this V &&)' were one name, LLVM's `invalid redefinition'
cpp_mangle_q(C, M, Qs, Ps, Name) :- ( memberchk(const, Qs) ; memberchk(refq(_), Qs) ; memberchk(volatile, Qs), \+ cpp_lib_class(C) ), \+ ( M = operator(conv(CT)), \+ cpp_conv_twin(C, CT) ), \+ cpp_shipped_member_q(C, M, Ps, Qs), !,
    cpp_mangle(C, M, Ps, N0), ( memberchk(const, Qs) -> Cq0 = '.c' ; Cq0 = '' ), ( memberchk(volatile, Qs), \+ cpp_lib_class(C) -> atom_concat(Cq0, '.v', Cq) ; Cq = Cq0 ),   % a VOLATILE member of the program's is another function (1.6.152), `.v' after the `.c'
    ( memberchk(refq(lvalue), Qs) -> Rq = '.r' ; memberchk(refq(rvalue), Qs) -> Rq = '.rr' ; Rq = '' ),   % A REF-QUALIFIED MEMBER IS ANOTHER FUNCTION too ([over.match.funcs]): `.r' for `&', `.rr' for `&&', after the `.c' -- optional's storage writes `__get() &', `const &', `&&' and `const &&', and on one name the last declared won
    atomic_list_concat([N0, Cq, Rq], Name).
cpp_mangle_q(C, M, _, Ps, Name) :- cpp_mangle(C, M, Ps, Name).
%% a conversion function beside another of one type and other qualifiers, in the program's own class (1.6.214): each has its own name
cpp_conv_twin(C, CT) :- atom(C), nonvar(CT), \+ cpp_lib_class(C), catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail), findall(Qs, ( member(method(_, Qs, _, operator(conv(CT1)), _, _, _), Ms), \+ CT1 \= CT ), [_, _|_]).
cpp_shipped_member_q(C, M, Ps, Qs) :- cpp_shipped_member(C, M, Ps, Qs0, _), cpp_same_constness(Qs, Qs0).
cpp_req_key(R, K) :- ground(R), term_to_atom(R, A), atom_codes(A, Cs), !, cpp_req_fold(Cs, 7, K0), K is K0 mod 1000003.
cpp_req_key(_, v).   % a clause still holding a free variable is named alike wherever it is met, never by its variables' print names
cpp_req_fold([], S, S).
cpp_req_fold([C|Cs], S0, S) :- S1 is (S0 * 131 + C) mod 2147483647, cpp_req_fold(Cs, S1, S).
cpp_same_constness(Q1, Q2) :- ( memberchk(const, Q1) -> memberchk(const, Q2) ; \+ memberchk(const, Q2) ).
cpp_mangle(C, M, Ps, Name) :- cpp_shipped_member(C, M, Ps, Qs, Kind), cpp_class_scope(C, Path, Chain),
    catch(( cpp_in_class(C, cpp_plain_params(Ps, Ps1)), cpp_ita_function(Path, Chain, Kind, Qs, Ps1, false, Name) ), _, fail), !,   % the parameters RESOLVED IN THE CLASS first: `do_narrow(char_type, char)' is written in ctype's own words
    ( '$cpp_shipped_name'(Name, _, _, _) -> true ; cpp_params_key(Ps, PK), assertz('$cpp_shipped_name'(Name, C, Kind, PK)) ).   % the symbol's member, where the constant evaluator finds its kept definition (0.257; cpp_note_shipped_def/4)
cpp_mangle(C, operator(Op), Ps, Name) :- !, cpp_op_word(Op, W), cpp_params_key(Ps, K), atomic_list_concat([C, '.op.', W, '.', K], Name).
cpp_mangle(_, M, _, _) :- \+ atom(M), !, cpp_refuse(0, member_name(M)).   % never a raw type_error out of atomic_list_concat: say which name could not be mangled
cpp_mangle(C, M, Ps, Name) :- cpp_params_key(Ps, K), atomic_list_concat([C, '.', M, '.', K], Name).
cpp_shipped_member(C, M, Ps, Qs, Kind) :- ( atom(M) -> true ; M = operator(_) ), cpp_lib_class(C), cpp_class_l(C, _), cpp_params_key(Ps, K),   % an operator member too: `cin >> n' is the shipped `rs'
    (   M == C -> '$cpp_decl'(C, ctor, Qs, Ps0), cpp_params_key(Ps0, K), Kind = '$ctor'   % the members the class only DECLARES, by their facts (0.153: its whole record was copied here)
    ;   '$cpp_decl'(C, method(M), Qs, Ps0), \+ memberchk(pure, Qs), cpp_params_key(Ps0, K), Kind = M ),
    \+ cpp_defined_out_of_class(C, Kind, K), !.
%% ... and not DEFINED OUT OF ITS CLASS in the header (`inline ios_base::fmtflags ios_base::flags() const { ... }'),
%% whose body the class's own member list does not hold: that one is compiled here, under its own name
cpp_defined_out_of_class(C, Kind, K) :- '$cpp_mdef'(C, Kind, _, _, Item), cpp_member_shape(Item, Kind, Ps1, B), B \== none, cpp_params_key(Ps1, K), !.
cpp_defined_out_of_class(C, Kind, K) :- cpp_last_segment(C, Last), Last \== C, '$cpp_mdef'(Last, Kind, _, _, Item), cpp_member_shape(Item, Kind, Ps1, B), B \== none, cpp_params_key(Ps1, K), !.   % a nested class's, keyed by its bare name (the reader's spelling of `X<T>::sentry::sentry')
%% the parameters' types, keyed (cpp_type_key): overloads by type get names of their own; none is `0'
%% A MEMBER DEFINED OUT OF ITS CLASS WITH THE SAME TYPES BY OTHER WORDS (1.6.196; [dcl.fct]/5, [class.mfct]/1: a typedef's name is its type): `int S::m(int a)
%% { ... }' over `typedef int value; int m(value);', a constructor's, an operator's, and a class template's `T D<T>::h(T a)' over `T h(vt);' took a name of their own by the
%% parameters' words, and each call of the declared one was an undefined reference at the link. The definition's parameters take the declaration's types
cpp_ool_written(C, What, Ps0, Ps) :- Ps0 \== [], nb_getval('$cpp_in_lib', no), length(Ps0, A), findall(D, ( '$cpp_decl'(C, What, _, D), length(D, A) ), Ds), Ds \== [],
    catch(cpp_in_class(C, cpp_params_key(Ps0, K0)), _, fail), \+ ( member(D1, Ds), catch(cpp_in_class(C, cpp_params_key(D1, K1)), _, fail), K1 == K0 ), member(D2, Ds), cpp_same_ptypes(C, D2, Ps0), !, cpp_ptypes_put(Ps0, D2, Ps).
cpp_same_ptypes(C, Ps, Qs) :- Ps = [_|_], catch(cpp_in_class(C, cpp_same_ptypes_(Ps, Qs)), _, fail).
%% ... a class template's own typedef, whose instance has no record yet: by the template's member and the instance's arguments, in the declaration and in the definition.
%% Each is written as its type before the types are resolved, one over another one and one among a template-id's arguments too (1.6.208; until then a bare one alone):
%% `int f(S<ct, tt> *p, vt q);' asked for an instance of S over the two names, a class of its own, which every later `S<ct, tt>' was then given
cpp_same_tptypes(N, Name, Args, Ps0, Qs0) :- Ps0 = [_|_],
    ( cpp_class_template(N, TPs, declare(_, base(_, [class(_, _, _, Ms)]))), cpp_bind_targs(TPs, Args, B0) -> cpp_ptypes_own(Ms, [N-base([], [typedef(Name)])|B0], B), cpp_subst(Ps0, B, Ps), cpp_subst(Qs0, B, Qs) ; Ps = Ps0, Qs = Qs0 ),
    cpp_same_ptypes(Name, Ps, Qs).
cpp_ptypes_own(Ms, B0, B) :- findall(V-T, ( member(typedef(_, Vs), Ms), member(var(V, T, _), Vs), atom(V) ), VTs), cpp_ptypes_own_(VTs, B0, B).
cpp_ptypes_own_([], B, B).
cpp_ptypes_own_([V-T0|VTs], B0, B) :- cpp_subst(T0, B0, T), cpp_ptypes_own_(VTs, [V-T|B0], B).
cpp_same_ptypes_([], []).
cpp_same_ptypes_([P|Ps], [Q|Qs]) :- cpp_param_t(P, T), cpp_param_t(Q, U), ( T == U -> true ; cpp_ptype_canon(T, K, B), cpp_ptype_canon(U, K1, B1), K == K1, B == B1 ), cpp_same_ptypes_(Ps, Qs).
cpp_ptype_canon(T0, K, B) :- ( T0 = ref(_, E0) -> F = ref ; T0 = rref(_, E0), F = rref ), !, cpp_ptype_canon(ptr([], E0), K0, B), K =.. [F, K0].
cpp_ptype_canon(T0, K, B) :- cpp_type(T0, T1), ( T1 = base(_, S) -> T2 = base([], S) ; T1 = ptr(_, E) -> T2 = ptr([], E) ; T1 = arr(_, E) -> T2 = ptr([], E) ; T2 = T1 ), ccl_type_canon(T2, K), ccl_redef_ptr_quals(T2, B).
cpp_ptypes_put([], _, []).
cpp_ptypes_put([P|Ps], [Q|Qs], [P1|Ps1]) :- cpp_param_t(Q, T), ( P = param(_, N) -> P1 = param(T, N) ; P = param(_, N, D) -> P1 = param(T, N, D) ; P1 = P ), cpp_ptypes_put(Ps, Qs, Ps1).
cpp_params_key([], '0') :- !.
cpp_params_key(Ps, K) :- ccl_enif_of(Ps, Cs), !, ccl_enif_off(Ps, Ps2), cpp_params_key(Ps2, K0), findall(E, member(c(E, _, _), Cs), Es), term_to_atom(Es, A), atom_codes(A, As), ccl_fold(As, 7, 31, H), atomic_list_concat([K0, '.ei', H], K).   % clang's enable_if tells two functions apart (1.6.196)
cpp_params_key(Ps, K) :- member(P, Ps), cpp_param_t(P, T), cpp_has_decltype(T), !, cpp_params_keys_seq(Ps, [], Ks), atomic_list_concat(Ks, '.', K).   % A PARAMETER'S NAME IS IN SCOPE IN THE LATER PARAMETERS' TYPES ([basic.scope.param]; 0.109): libc++'s `__rewrap(_Iter __orig_iter, decltype(std::__unwrap_iter(__orig_iter)) __iter)'
cpp_params_key(Ps, K) :- findall(TK, ( member(P, Ps), ( P = param(T0, _) ; P = param(T0, _, _) ), cpp_param_fn_type(T0, T), cpp_type_key(T, TK) ), Ks), atomic_list_concat(Ks, '.', K).
cpp_param_t(param(T, _), T).
cpp_param_t(param(T, _, _), T).
cpp_params_keys_seq([], _, []).
cpp_params_keys_seq([P|Ps], Prev, [TK|Ks]) :- cpp_param_t(P, T0), !, cpp_param_fn_type(T0, T),
    ( Prev == [] -> cpp_type_key(T, TK) ; cpp_params_in_scope(Prev, cpp_type_key(T, TK)) ), append(Prev, [P], Prev1), cpp_params_keys_seq(Ps, Prev1, Ks).
cpp_params_keys_seq([_|Ps], Prev, Ks) :- cpp_params_keys_seq(Ps, Prev, Ks).
cpp_params_in_scope(Ps, Goal) :- cpp_in_frame(( forall(( member(P, Ps), cpp_param_t(P, T), arg(2, P, N), atom(N) ), ccl_declare(N, T)), Goal )).
%% ... a by-value parameter's TOP-LEVEL qualifiers are no part of the function's type ([dcl.fct]/5): `f(int)' declared
%% and `f(const int x)' defined are one function, and their keys must agree (the keys carry qualifiers since 0.95)
cpp_param_fn_type(base(Q, S), base(Q1, S)) :- !, cpp_no_cv(Q, Q1).
cpp_param_fn_type(ptr(Q, T), ptr(Q1, T)) :- !, cpp_no_cv(Q, Q1).
cpp_param_fn_type(memptr(C, Q, T), memptr(C, Q1, T)) :- !, cpp_no_cv(Q, Q1).   % (1.6.285)
cpp_param_fn_type(arr(_, E), ptr([], E)) :- !.   % an array parameter is a pointer to its element (1.6.171; [dcl.fct]/5): `int d(int a[]);' and `int d(int *a) { ... }' are one function, where they were two, one with a plain name; a parameter of function type is a pointer from the read on (ccl_param_adjust/2)
cpp_param_fn_type(T, T).
cpp_no_cv(Q, Q1) :- findall(X, ( member(X, Q), X \== const, X \== volatile ), Q1).
cpp_cv_key(Q, CV) :- findall(X, ( member(X, [const, volatile]), cpp_q_in(X, Q) ), CV).
%% A QUALIFIER OF A LIST THAT MAY BE OPEN, asked without binding it (0.254): cocolog 3.0.0's memberchk/2 binds an open tail,
%% as swipl's does, where 2.x failed there -- a conversion function looked up by a type whose qualifiers are unbound,
%% `operator bool', was keyed `op.conv_const_volatile_bool', where its declaration is `op.conv_bool' (ldouble.cpp's
%% sentry, cogenerator.cpp's coroutine_handle: undeclared)
cpp_q_in(X, Q) :- nonvar(Q), Q = [Y|T], ( Y == X -> true ; cpp_q_in(X, T) ).
cpp_free_operator(Op, Ps, Name) :- cpp_alloc_op(Op), cpp_alloc_shape(Ps, Sh), cpp_alloc_sym(Op, Sh, Name), !.   % A REPLACEABLE ALLOCATION OR DEALLOCATION FUNCTION IS ITS ITANIUM SYMBOL (0.202; [replacement.functions]): the program's `void *operator new(std::size_t)' is `_Znwm', which replaces the library's at the link
cpp_free_operator(Op, Ps, Name) :- length(Ps, K), cpp_op_word(Op, W), atomic_list_concat(['op.', W, '.', K], Name).
cpp_op_word('+', plus) :- !.        cpp_op_word('-', minus) :- !.       cpp_op_word('*', times) :- !.       cpp_op_word('/', divide) :- !.     cpp_op_word('%', modulo) :- !.
cpp_op_word('==', eq) :- !.         cpp_op_word('!=', ne) :- !.         cpp_op_word('<', lt) :- !.          cpp_op_word('>', gt) :- !.         cpp_op_word('<=', le) :- !.        cpp_op_word('>=', ge) :- !.
cpp_op_word('+=', plus_assign) :- !. cpp_op_word('-=', minus_assign) :- !. cpp_op_word('*=', times_assign) :- !. cpp_op_word('/=', divide_assign) :- !. cpp_op_word('%=', modulo_assign) :- !.
cpp_op_word('[]', index) :- !.      cpp_op_word('()', call) :- !.       cpp_op_word('<<', shl) :- !.        cpp_op_word('>>', shr) :- !.       cpp_op_word('!', not) :- !.
cpp_op_word('&&', and) :- !.        cpp_op_word('||', or) :- !.         cpp_op_word('&', bitand) :- !.      cpp_op_word('|', bitor) :- !.      cpp_op_word('^', bitxor) :- !.     cpp_op_word('~', bitnot) :- !.
cpp_op_word('++', inc) :- !.        cpp_op_word('--', dec) :- !.        cpp_op_word('=', assign) :- !.      cpp_op_word('->', arrow) :- !.
cpp_op_word('<<=', shl_assign) :- !. cpp_op_word('>>=', shr_assign) :- !. cpp_op_word('&=', bitand_assign) :- !. cpp_op_word('|=', bitor_assign) :- !. cpp_op_word('^=', bitxor_assign) :- !.
cpp_op_word(co_await, co_await) :- !.
cpp_op_word(new, new) :- !.         cpp_op_word('new[]', new_array) :- !. cpp_op_word(delete, delete) :- !. cpp_op_word('delete[]', delete_array) :- !.   % `op.new.2', `C.op.delete.void_p' (0.202), where the word was the codes of the name
cpp_op_word(conv(T), W) :- !, cpp_type_key(T, K), atomic_list_concat([conv, K], '_', W).                 % operator bool(): op.conv_bool
cpp_op_word(literal(S), W) :- !, atom_concat(literal_, S, W).                                          % operator"" _km: op.literal__km.1 (0.117)
cpp_op_word(Op, W) :- atom_codes(Op, Cs), atomic_list_concat([op|Cs], '_', W).
%% ... and the operator that a word names, a conversion function's and a literal operator's none (1.6.196)
cpp_word_op(W, Op) :- atom_concat('op_', R, W), !, atomic_list_concat(Ns, '_', R), findall(C, ( member(N, Ns), atom_number(N, C) ), Cs), atom_codes(Op, Cs).
cpp_word_op(W, Op) :- ( cpp_op_syms(Os), member(Op, Os) ; member(Op, [co_await, new, 'new[]', delete, 'delete[]']) ), cpp_op_word(Op, W), !.   % (each name asked: a free operator went into cpp_type_key/2, 1.6.207)
cpp_op_syms(['+', '-', '*', '/', '%', '==', '!=', '<', '>', '<=', '>=', '+=', '-=', '*=', '/=', '%=', '[]', '()', '<<', '>>', '!', '&&', '||', '&', '|', '^', '~', '++', '--', '=', '->', '<<=', '>>=', '&=', '|=', '^=', '<=>', ',', '->*']).
%% the default arguments of a function, by its (mangled) name: '$cpp_dflt'(Name, [none | E ...]) (0.119: a fact, as a global list it was copied at every call)
cpp_note_defaults(Name, Ps) :- ( member(param(_, _, _), Ps) -> cpp_defaults_of(Ps, Ds0), length(Ds0, N), cpp_defaults_ctx(Ds0, N, Name, Ds), asserta('$cpp_dflt'(Name, Ds)) ; true ).
%% ... each lambda in one marked with its parameter's place, counted from the last (1.6.196, cpp_dctx_mark/3)
cpp_defaults_ctx([], _, _, []).
cpp_defaults_ctx([D0|Ds0], N, Name, [D|Ds]) :- K is N - 1, cpp_dctx_mark(darg(Name, K), D0, D), cpp_defaults_ctx(Ds0, K, Name, Ds).
cpp_defaults_of([], []).
cpp_defaults_of([param(T, _, D0)|Ps], [D|Ds]) :- !, ( ir_writable_lit(D0, T, _) -> D = cast(T, D0) ; D = D0 ), cpp_defaults_of(Ps, Ds).   % a literal for a `char *' has its word at the declaration alone (1.6.214, cpp_dflt_str/2)
cpp_defaults_of([_|Ps], [none|Ds]) :- cpp_defaults_of(Ps, Ds).
%% A DEFAULT ARGUMENT IS DESUGARED WHERE IT IS FILLED IN, which is where C++ evaluates it: it is kept raw from the
%% declaration, and a default that BUILDS something -- libc++'s `const _Allocator & __a = _Allocator()' on the
%% constructor template every `std::string s = "abc"' goes through -- reached the lowering as a call to a type.
cpp_fill_defaults(Name, As, As1) :- '$cpp_dflt'(Name, Ds), !, length(As, N), cpp_drop(N, Ds, Rest), cpp_take_defaults(Rest, Tail000), cpp_dflt_told(Tail000, Tail000, Tail00), ( cpp_default_ctx(Name, DC) -> true ; DC = none ), cpp_dflt_later(DC, Tail00), cpp_dflt_unhide(Tail00, DC, Tail0), cpp_dflt_inst_refs(Name, DC, As, Tail0),
    cpp_with_dflt_site(Name, Tail0, (   DC = C, C \== none -> ( cpp_in_class(C, cpp_exprs(C, Tail0, Tail1)) -> true ; Tail1 = Tail0 )   % A MEMBER'S DEFAULT ARGUMENT IS DESUGARED IN ITS CLASS, where C++ looks its names up: `__reset_internal_buffer(__rep __new_rep = __short())' names the string's nested __short, and filled inside a lambda (no class at all) it named nothing
    ;   cpp_exprs(none, Tail0, Tail1) -> true
    ;   Tail1 = Tail0 )),   % the call's place, while its defaults are desugared (0.166): a source location's (cpp_srcloc)
    cpp_braced_defaults(Name, N, Tail1, Tail2), cpp_dflt_told(Tail00, Tail2, Tail),
    append(As, Tail, As1).
cpp_fill_defaults(_, As, As).
%% ... AN INSTANCE'S DEFAULT ARGUMENT FOR A REFERENCE IS JUDGED WHERE A CALL TAKES IT (1.6.214; [temp.inst]/14, [dcl.fct.default]/5): `template <class T> int k(T &r = 5);' and a class template's member's, at the
%% template's line with the call that asked it, `in instantiation of default function argument expression for 'k<int>' required here'; the declaration was refused where each call gave its argument
cpp_dflt_inst_refs(Name, C, As, Tail) :- Tail = [_|_], nb_getval('$cpp_in_lib', no), atom(Name), ( C \== none -> cpp_class_is_inst(C), \+ cpp_lib_class(C) ; catch('$cpp_fninst'(Name, _, _, _, _, _, _), _, fail) ), ccl_declared(Name, fn(_, Ps, _)), length(Tail, K), append(_, Rest, Ps), length(Rest, K),
    nth1(I, Rest, P), nth1(I, Tail, D), nonvar(D), D \== none, ( P = param(T0, N) ; P = param(T0, N, _) ), catch(cpp_type(T0, T), _, fail), ( T = ref(_, X) ; T = rref(_, X) ), \+ cpp_rec_tag(X, _),
    ( C == none -> G = cpp_ref_init_check(T, D) ; G = cpp_in_class(C, cpp_ref_init_check(T, D)) ), catch(G, error(not_lowered(W), _), true), nonvar(W), !,
    ( nb_current('$cpp_line', L) -> true ; L = 0 ), ( catch(cpp_callee_place(Name, Pl), _, fail), ( Pl = fn(_, DL) ; Pl = in(_, DL) ) -> true ; DL = L ), ( length(As, _), cpp_dflt_inst_name(Name, C, S) -> Ns = [n(L, ['in instantiation of default function argument expression for \'', S, '\' required here'])] ; Ns = [] ),
    cpp_param_note(N, Ws), append(Ns, [n(DL, Ws)], Ns1), throw(error(not_lowered(with_notes(W, Ns1)), where(file, line(DL)))).
cpp_dflt_inst_refs(_, _, _, _).
cpp_dflt_inst_name(Name, none, S) :- ir_inst_text(Name, T), sub_atom(T, B, _, _, ' \''), !, B1 is B + 2, sub_atom(T, B1, _, 1, S0), sub_atom(S0, E, 1, _, '<'), !, sub_atom(S0, 0, E, _, F0), sub_atom(S0, E, _, 0, As), atomic_list_concat(Fs, '::', F0), last(Fs, F), atom_concat(F, As, S).
cpp_dflt_inst_name(Name, C, S) :- dr_class_spelled(C, CS), sub_atom(CS, E, 1, _, '<'), !, sub_atom(CS, E, _, 0, As), cpp_class(C, cls(_, _, Ms, _, _, _)), member(M, Ms), compound(M), catch(cpp_member_mangled(C, M, Name), _, fail), !,
    ( M = method(_, _, _, F0, _, _, _) -> ( F0 = operator(O) -> atom_concat(operator, O, F) ; F = F0 ) ; cpp_class_bare(C, F) ), atom(F), atom_concat(F, As, S).
%% A DEFAULT ARGUMENT THAT ITS DECLARATION WAS REFUSED FOR SAYS NOTHING AT A CALL (1.6.214; clang marks the parameter's default invalid): `k.m()' over `struct K { void m(const Plain &p = Tag{6}); };'
%% said `no viable conversion' again at the call; a free function's name is poisoned whole, a member's class stands
cpp_dflt_told(Ds, Es, Rs) :- catch('$cpp_dflt_bad'(_), _, fail), length(Ds, K), length(Es, K), !, findall(R, ( nth1(I, Ds, D), nth1(I, Es, E), ( '$cpp_dflt_bad'(D1), D1 == D -> R = '$refused'(silent) ; R = E ) ), Rs).
cpp_dflt_told(_, Es, Es).
%% ... AND ONE THAT ANOTHER DEFAULT OF ITS CLASS TAKES BEFORE THE CLASS DECLARES IT, its own among them ([class.mem.general]/6; clang's CXXUnparsedDefaultArgExpr): `static int s(int a, int b = s(1));' went on for ever.
%% '$cpp_dflt_now' is the default that is walked, now(Class, Default, Its parameters)
cpp_dflt_later(none, Ds) :- nb_current('$cpp_dflt_now', now(none, D0, _)), member(D, Ds), D == D0, !, cpp_dflt_bad_note(D), cpp_refuse(0, dflt_self).   % a file's function, whose name nothing declares there yet
cpp_dflt_later(C, Ds) :- ( Ds = [_|_], nb_current('$cpp_dflt_now', now(C, D0, Ps0)), catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail), findall(d(M, L, Ps, D), ( member(X, Ms), ( X = method(L, _, _, M, Ps, _, _) ; X = ctor(L, _, Ps, _, _), M = C ), is_list(Ps), member(param(_, _, D), Ps) ), As),
        append(_, [B|Bs], As), B = d(_, _, Ps1, D1), D1 == D0, Ps1 == Ps0, member(d(N, L2, _, D2), [B|Bs]), member(D3, Ds), D3 == D2 -> cpp_refuse(0, dflt_later(N, C, L2)) ; true ).
%% ... ITS NAMES THE DECLARATION'S, NOT THE CALLER'S ([dcl.fct.default]/5; 1.6.196): `int x = 5; int f(int a = x) { ... }' called beside a local `x' passed the local, and `s.m()' of `int m(int a = k)' a local `k' for
%% the class's static member. A name that a local at the call has is the class's static member, the file's enumerator or the file's own object or function (cpp_hidden_global/3's roads); a lambda's body is not walked
cpp_dflt_unhide(E, _, E) :- \+ compound(E), !.
cpp_dflt_unhide(id(N), C, E) :- atom(N), !, ( cpp_local_object(N), \+ cpp_local_enumerator(N) -> ( C \== none, cpp_dflt_member(C, N, E0) -> E = E0 ; ccl_enum_value(N, V) -> E = int(V) ; catch(ccl_gdeclared(N, _), _, fail) -> E = scoped([global], N) ; E = id(N) ) ; E = id(N) ).
cpp_dflt_unhide(E, _, E) :- functor(E, lambda, _), !.
cpp_dflt_unhide(call(id(M), As0), C, call(scoped([D], M), As)) :- C \== none, atom(M), catch(cpp_method_at(C, M, D), _, fail), D \== C, \+ ( cpp_class_method(D, M, Qs, _, _, _), \+ memberchk(static, Qs) ), !, cpp_dflt_unhide_all(As0, C, As).   % a base's static function, which no object calls: `int f(int b = bs());' was `use of undeclared identifier 'this'' at a call of f (1.6.214)
cpp_dflt_unhide(E0, C, E) :- E0 =.. [F|As0], cpp_dflt_unhide_all(As0, C, As), E =.. [F|As].
%% ... an enumerator of a function's own enumeration is hidden by nothing: `enum G { AA = 11 }; struct L { G e; int f(G x = AA); };' (1.6.214)
cpp_local_enumerator(N) :- ccl_fr_find('$ccl_scope', N, LT), catch(ccl_resolve_type(LT, base(_, [En])), _, fail), compound(En), arg(2, En, Es), is_list(Es), memberchk(enumerator(N, _), Es), !.
%% ... the class's member of the name: a data member or a function is `this->N', a static one and an enumerator `C::N' (a default member initializer names each)
cpp_dflt_member(C, N, E) :- ( catch(cpp_data_member(C, N, _), _, fail) -> E = arrow(this, N) ; catch(cpp_static_member(C, N, _), _, fail) -> E = scoped([C], N) ; catch('$cpp_sinit'(C, N, _), _, fail) -> E = scoped([C], N) ; catch(cpp_has_member(C, N), _, fail) -> E = arrow(this, N) ).
cpp_dflt_unhide_all([], _, []).
cpp_dflt_unhide_all([A0|As0], C, [A|As]) :- cpp_dflt_unhide(A0, C, A), cpp_dflt_unhide_all(As0, C, As).
cpp_with_dflt_site(Name, Tail0, Goal) :-
    (   Tail0 == [] -> call(Goal)
    ;   nb_current('$cpp_dflt_site', site(_, _)) -> call(Goal)                                % the OUTERMOST call's: a default's own defaults are filled at it
    ;   ( nb_current('$cpp_line', L) -> true ; L = 0 ), ( nb_current('$cpp_dflt_site', S0) -> true ; S0 = none ), nb_setval('$cpp_dflt_site', site(L, Name)), ( nb_current('$cpp_site_no', SN0) -> true ; SN0 = 0 ), SN1 is SN0 + 1, nb_setval('$cpp_site_no', SN1),   % (its number tells two calls of one line, 1.6.287, cpp_srcloc_nth/4)
        ( catch(Goal, E, ( nb_setval('$cpp_dflt_site', S0), throw(E) )) -> nb_setval('$cpp_dflt_site', S0) ; nb_setval('$cpp_dflt_site', S0), fail ) ).
%% A BRACED DEFAULT ON A SCALAR PARAMETER is its value where the default is filled in (0.93): the defaults are recorded
%% by the function's name as bare expressions, and `int __n = {}' (libc++'s ranges at C++20, `adv(I, S, int p = {})'
%% in the fixture) went out as `init([])', which the lowering took for an aggregate of nothing -- garbage where C++
%% has 0; the parameter's type is read off the function's declaration, position by position
%% ... read off the declaration's LAST ones (1.6.196): a member's has its `this' first, so `int m(S a, int b = {})' took S for b's type and
%% b was what the register held
cpp_braced_defaults(Name, _, Ds, Es) :- Ds = [_|_], ccl_declared(Name, fn(_, Ps, _)), length(Ds, K), append(_, Rest, Ps), length(Rest, K), !, cpp_braced_defaults_(Rest, Ds, Es).
cpp_braced_defaults(_, _, Ds, Ds).
cpp_braced_defaults_([P|Ps], [init(Items)|Ds], [E|Es]) :- ( P = param(PT, _) ; P = param(PT, _, _) ), cpp_scalar_braced(PT, Items, E), !, cpp_braced_defaults_(Ps, Ds, Es).
%% ... AND ONE WHOSE CONVERSION CLANG SAYS AT THE PARAMETER IS CONVERTED WITH NO WORD AT THE CALL (1.6.196, cpp_ce_params_in/3)
cpp_braced_defaults_([P|Ps], [D|Ds], [cast(PT2, D)|Es]) :- nb_getval('$cpp_in_lib', no), ( P = param(PT, _) ; P = param(PT, _, _) ), cpp_dflt_word(PT, D, PT2, _), !, cpp_braced_defaults_(Ps, Ds, Es).
cpp_braced_defaults_([_|Ps], [D|Ds], [E|Es]) :- compound(D), nb_getval('$cpp_in_lib', no), cpp_dflt_said(D, E), !, cpp_braced_defaults_(Ps, Ds, Es).
cpp_braced_defaults_([_|Ps], [D|Ds], [D|Es]) :- !, cpp_braced_defaults_(Ps, Ds, Es).
cpp_braced_defaults_(_, Ds, Ds).
cpp_dflt_word(PT, D, T, W) :- compound(D), D \= init(_), catch(( cpp_type(PT, T), ccl_resolve_type(T, RT), ccl_is_arith(RT), ccl_type_of(D, ET), ET \== unknown, ir_const_conv_word(D, ET, T, W) ), _, fail), nonvar(W), !.
%% ... AND ONE WHOSE OTHER WORDS THE READ SAID IS ITS VALUE (1.6.214, ccl_dflt_notes/4)
cpp_dflt_said(D, cast(T, int(V))) :- cpp_dflt_folded(D, V), once(( ccl_comma_walk(D, live, _) ; ccl_cfg_word(D, _) ; ccl_ovf_word(D, _) ; ccl_sizeof_word(D, _) )), catch(ccl_type_of(D, T), _, fail), T \== unknown, !.
cpp_dflt_folded(D, V) :- D \= init(_), catch(ccl_const_eval(D, V), _, fail), integer(V).
cpp_scalar_braced(PT, Items, E) :- cpp_type(PT, PT1), ccl_unref(PT1, PT2), ccl_resolve_type(PT2, RT), ( RT = base(_, S), \+ ccl_members_of(base([], S), _) ; RT = ptr(_, _) ),
    ( Items = [] -> E = cast(PT2, int(0)) ; Items = [item([], V0)] -> cpp_brace_strip(V0, V), cpp_expr(none, V, E) ; cpp_refuse(0, braced_scalar_argument(PT2)) ).
cpp_default_ctx(Name, C) :- ccl_declared(Name, fn(_, [param(PT, this)|_], _)), PT = ptr(_, base(_, [typedef(C)])), atom(C).
cpp_params_bare([], []).
cpp_params_bare([P|Ps], [param(T, N)|Qs]) :- ( P = param(T, N, _) -> true ; P = param(T, N) ), !, cpp_params_bare(Ps, Qs).
cpp_params_bare([P|Ps], [P|Qs]) :- cpp_params_bare(Ps, Qs).
cpp_drop(0, L, L) :- !.
cpp_drop(_, [], []) :- !.   % MORE ARGUMENTS THAN RECORDED DEFAULTS: a method's defaults do not count `this', and a call the desugaring has already built carries it -- `SC(static_cast<long>(r) - 1)' in a derived class's initializer list walked as call(id('SC.SC.long'), [addr(this->$base), ...]), where the drop ran off the end and the whole walk FAILED, silently
cpp_drop(N, [_|L], R) :- N1 is N - 1, cpp_drop(N1, L, R).
cpp_take_defaults([], []).
cpp_take_defaults([none|_], []) :- !.
cpp_take_defaults([D|Ds], [D|Es]) :- cpp_take_defaults(Ds, Es).
cpp_plain_params(Ps, Qs) :- Ps = [_, _|_], member(P, Ps), cpp_param_t(P, T), cpp_has_decltype(T), !,   % A PARAMETER'S NAME IS IN SCOPE IN THE LATER ONES' TYPES ([basic.scope.param]; 0.109): libc++'s `__rewrap(_Iter __orig_iter, decltype(std::__unwrap_iter(__orig_iter)) __iter)'
    ccl_scope_push, ( catch(cpp_plain_params_seq(Ps, Qs), E, ( ccl_scope_pop, throw(E) )) -> ccl_scope_pop ; ccl_scope_pop, fail ).
cpp_plain_params([], []).
cpp_plain_params([param(T0, N, _)|Ps], [param(T, N)|Qs]) :- !, cpp_type(T0, T), cpp_plain_params(Ps, Qs).
cpp_plain_params([param(T0, N)|Ps], [param(T, N)|Qs]) :- !, cpp_type(T0, T), cpp_plain_params(Ps, Qs).
cpp_plain_params([P|Ps], [P|Qs]) :- cpp_plain_params(Ps, Qs).
cpp_plain_params_seq([], []).
cpp_plain_params_seq([P|Ps], [param(T, N)|Qs]) :- cpp_param_t(P, T0), !, arg(2, P, N), cpp_type(T0, T), ( atom(N) -> ccl_declare(N, T) ; true ), cpp_plain_params_seq(Ps, Qs).
cpp_plain_params_seq([P|Ps], [P|Qs]) :- cpp_plain_params_seq(Ps, Qs).
cpp_this_type(C, Quals, T) :- cpp_this_type(C, Quals, [], T).
%% a constructor's this is marked fresh, a destructor's dying: the check reads the marks (ck_this_marker/2), and the walk of the body sees none (1.6.294): a template that a constructor called with `this'
%% had its argument's `fresh C1', whose `__is_convertible_to(T *, C0 *)' was false for every later call too, and `auto p = this;' was no C1 *
cpp_declare_params(Ps) :- findall(P1, ( member(P, Ps), ( P = param(ptr(Q, base(Qs, S)), this), is_list(Qs), member(Mk, [fresh, dying]), memberchk(Mk, Qs) -> findall(X, ( member(X, Qs), X \== fresh, X \== dying ), Qs1), P1 = param(ptr(Q, base(Qs1, S)), this) ; P1 = P ) ), Ps1), ccl_declare_params(Ps1).
cpp_this_type(C, Quals, Marks, ptr([], base(Q, [typedef(C)]))) :- ( memberchk(volatile, Quals), nb_getval('$cpp_in_lib', no) -> Q1 = [volatile|Marks] ; Q1 = Marks ), ( memberchk(const, Quals) -> Q = [const|Q1] ; Q = Q1 ).   % a volatile method's this points to a volatile object ([class.this]/1, 1.6.152): its calls of the class's members choose the volatile overloads
cpp_refuse(L0, What0) :- cpp_xline_of(L0, What0, L), cpp_xline_both(What0, L0, L, What), ( nb_getval('$cpp_in_lib', yes), nb_current('$cpp_line', EL) -> nb_setval('$cpp_err_line', EL) ; true ), ( nb_getval('$cpp_trace', yes) -> ( nb_current('$cpp_wstack', W), W \== off -> true ; nb_current('$cpp_where', W) -> true ; W = top ), cpp_trace(refuse(What, in(W))) ; true ), ( cpp_pure_word(What, C) -> cpp_pure_note(C) ; true ), throw(error(not_lowered(What), where(file, line(L)))).   % the breadcrumb STACK (0.87's, eight frames) where it is kept, not the innermost frame alone: `in(class(__base))' named the class being loaded where the constraint that refused was two headers away (0.93)
%% ... at the line of the part that the walk is in (1.6.270, ccl_sub_note/3), a call's fewer arguments at its closing parenthesis
cpp_xline_of(L0, W, L) :- nb_getval('$cpp_in_lib', no), nb_current('$cpp_xline', x(L0, L1, E)), !, ccl_sub_place(L0, L1, E, W, L), nb_setval('$ir_xfrom', f(L, L0)).
cpp_xline_of(L0, ref_var_no_init(N), L) :- ccl_sub_at(L0, '$var'(N), L), !, nb_setval('$ir_xfrom', f(L, L0)).   % (asked over the whole declaration)
cpp_xline_of(L, _, L) :- nb_setval('$ir_xfrom', none).
cpp_xline_both(both(A, B0), L0, L, both(A, B)) :- cpp_xline_of(L0, B0, LB), cpp_xline_of(L0, A, _), ( LB == L -> B = B0 ; B = at(LB, B0) ), !.
cpp_xline_both(W, _, _, W).
cpp_sub_in(E, O) :- nb_current('$cpp_line', SL), ccl_sub_at(SL, E, L), ( nb_current('$cpp_xline', O) -> O \= x(SL, _, E) ; O = none ), !, b_setval('$cpp_xline', x(SL, L, E)).
%% ... an abstract class's with the pure functions that make it one, for clang's notes (1.6.214, dr_en/3): the class is gone where the error is said
cpp_pure_word(W, C) :- compound(W), functor(W, F, _), memberchk(F, [abstract_var, abstract_array, abstract_field, abstract_param, abstract_new, throw_abstract]), nb_getval('$cpp_in_lib', no), ( W = abstract_field(_, C) -> true ; arg(1, W, C) ), atom(C).
cpp_pure_note(C) :- ( cpp_pure_term(C, P) -> nb_setval('$ir_fail_note', P) ; true ).
cpp_pure_term(C, pure(C, N, Ps)) :- catch(( cpp_pure_class_name(C, N), cpp_virtuals(C, 12, Es), findall(p(Mt, L), ( member(e(_, M, L, pure), Es), dr_method_name(M, Mt) ), Ps0), cpp_class(C, cls(_, _, Ms, _, _, _)),
    (   member(dtor(L1, _, pure), Ms) -> atom_concat('~', N, Dt), ( append(A, [p(Mt2, L2)|B], Ps0), member(method(L2, _, _, _, _, _, _), Ms), L2 > L1 -> append(A, [p(Dt, L1), p(Mt2, L2)|B], Ps) ; append(Ps0, [p(Dt, L1)], Ps) )   % the destructor among the class's own functions
    ;   Ps = Ps0 ) ), _, fail).
cpp_pure_class_name(C, N) :- dr_class_spelled(C, S0), ( sub_atom(S0, B, 1, _, '<') -> sub_atom(S0, 0, B, _, S1) ; S1 = S0 ), atomic_list_concat(Ps, '::', S1), last(Ps, N).
%% a refusal at the line of the statement being walked ('$cpp_line', cpp_stmt/3), 0 outside one (0.257)
cpp_refuse_stmt(What) :- ( nb_current('$cpp_line', L) -> true ; L = 0 ), cpp_refuse(L, What).
%% A REFUSAL MET IN THE LIBRARY'S BODY OVER THE PROGRAM'S CLASS IS SAID AT THE PROGRAM'S LINE (0.258): the line of the program's
%% statement whose walk entered the library ('$cpp_prog_line', cpp_as_lib/2), where clang++ notes `in instantiation of ... requested
%% here' -- the library's own line named the program's file (cpp_deleted_asked/1)
cpp_refuse_prog(What) :- ( nb_getval('$cpp_in_lib', yes), nb_current('$cpp_prog_line', L), integer(L), L > 0 -> cpp_refuse(L, What) ; cpp_refuse_stmt(What) ).
%% THE CANDIDATES THAT A CALL OR AN INITIALIZATION DOES NOT TAKE, EACH A NOTE (1.6.196; [over.match]; clang's CompareOverloadCandidatesForDisplay
%% and DiagnoseBadConversion): `no viable conversion', `no matching constructor', `no matching function', `no matching member function'
%% have a note a candidate, `candidate constructor (the implicit copy constructor) not viable: no known conversion from 'Tag' to
%% 'const Plain &' for 1st argument', `candidate function not viable: requires 2 arguments, but 1 was provided', at the candidate's
%% line. The order is clang's: the candidates whose argument misfits, one that a `&' or a `*' would mend first, then the explicit
%% constructors of a copy, then those of another count, the nearest first; and among equals the order of the file. A candidate is
%% cand(Place, Word, Params, Variadic, Kind), its parameters read in its class's words; one whose verdict is not known here -- a
%% template's -- has no note. Mode is copy (a class's copy-initialization, whose constructors take no user conversion) or call
cpp_noted(W, [], W) :- !.
cpp_noted(W, Ns, with_notes(W, Ns)).
cpp_cand_notes(Mode, C, Cands, As, Ns) :- catch(cpp_cand_keyed(Cands, 1, Mode, C, As, KNs9), _, KNs9 = []), cpp_so_keyed(Cands, KNs9, KNs0),
    (   \+ cpp_obj_expr_now(_), member(cand(P9, _, Ps9, _, fn), Cands), cpp_cand_static(P9, Ps9) -> cpp_cand_statics(KNs0, Cands, KNs), cpp_note_sorted(KNs, S) ; msort(KNs0, S) ), findall(N, ( member(_-N, S), N \== none ), Ns).
%% ... a member that the object fits not, whose words are the object's before any argument's (1.6.285; clang's DiagnoseBadConversion of the first bad conversion): `c.k(1, 1)' over `int k(B, int)' of a const c
cpp_cand_obj_bad(C, L, Ps, T) :- catch(cpp_obj_expr_now(O), _, fail), catch('$cpp_cls'(C, cls(_, _, Ms, _, _, _)), _, fail), is_list(Ms), member(method(L9, Qs, _, M9, Ps9, _, _), Ms), cpp_cand_named(M9), cpp_cand_shown(C, M9, L9, Ps9, L, Ps), !, \+ memberchk(static, Qs),
    (   cpp_this_misfit(Qs, K), K \== const -> atomic_list_concat(['expects an ', K, ' for object argument'], T)
    ;   \+ cpp_const_viable(Qs), cpp_obj_const_now(const), cpp_src_words(cpp_arg_words(O, S0)), ( ( sub_atom(S0, 0, _, _, 'const ') ; sub_atom(S0, _, _, _, ''' (aka ''const ') ) -> S = S0 ; atom_concat('const ', S0, S) ), atomic_list_concat(['''this'' argument has type ''', S, ''', but method is not marked const'], T) ).
cpp_cand_static(in(C, L), Ps) :- catch('$cpp_cls'(C, cls(_, _, Ms, _, _, _)), _, fail), is_list(Ms), member(method(L9, Qs, _, M9, Ps9, _, _), Ms), cpp_cand_named(M9), cpp_cand_shown(C, M9, L9, Ps9, L, Ps), !, memberchk(static, Qs).
%% ... by its definition out of the class too, which the note shows (1.6.300)
cpp_cand_shown(C, M, L0, Ps0, L, Ps) :- ( L0 == L, Ps0 == Ps -> true ; catch(cpp_out_shown(C, M, L0, Ps0, L1, Ps1), _, fail), L1 == L, Ps1 == Ps ).
%% ... the member of the name that the call has, of several on one line (1.6.295)
cpp_cand_named(M) :- ( nb_current('$cpp_cand_name', N), N \== none -> M == N ; true ).
cpp_cand_statics(KNs, Cs, Out) :- msort(KNs, Ks0), findall(I-(K1-N), ( member(K-N, Ks0), N \== none, ( K = k(1, F, Wn, I), is_list(Wn) -> N = n(P, _), ( member(cand(P, _, Ps, _, fn), Cs), cpp_cand_static(P, Ps) -> W1 = static(Wn) ; W1 = Wn ), K1 = k(1, F, W1) ; K = k(X1, X2, X3, I), K1 = k(X1, X2, X3) ) ), Ks1), keysort(Ks1, Ks2), findall(X, member(_-X, Ks2), Out).
%% ... AND OF THE CANDIDATES THAT MISFIT ALIKE THE ONE WHOSE FIRST CONVERSION IS THE BETTER ONE FIRST (1.6.251, by the argument since 1.6.280; clang's CompareConversions): `f(b, 1)' over
%% `f(S, ...)' and `f(int *, int)' notes the second before the first, whose ellipsis takes the 1. cpp_note_wins(+Ps, +As, -W): each argument's kind and rank in their order, a standard
%% conversion's before a user's, an ellipsis's and a misfit's, the exact one's before a promotion's and that before a conversion's
cpp_note_wins(Ps, As, W) :- ( nb_getval('$cpp_in_lib', no), As = [_, _|_] -> cpp_note_ranks(Ps, As, W) ; W = [] ).
cpp_note_ranks(Ps, As, W) :- ( catch(cpp_list_vector(As, Ps, V), _, fail) -> findall(R, ( member(r(T, A, K), V), once(cpp_note_rank(K, T, A, R)) ), W) ; W = [] ).
%% ... IN clang's OWN SORT, WHOSE COMPARISON IS NO ORDER WHERE A CANDIDATE IS A STATIC MEMBER (1.6.285): CompareConversions takes each conversion of the second of the two as an exact one where that is a static
%% member, so that two of them keep the file's order whatever their arguments need; the insertion sort that a set of sixteen or fewer has
cpp_note_sorted(Ks0, Ks) :- ( member(k(_, _, W)-_, Ks0), nonvar(W), W = static(_) -> findall(e(K, I, X), nth1(I, Ks0, K-X), Es0), cpp_note_insert(Es0, [], Es), findall(K-X, member(e(K, _, X), Es), Ks) ; keysort(Ks0, Ks) ).
cpp_note_insert([], Es, Es).
cpp_note_insert([E|Es], Done, Out) :- ( Done = [F|_], cpp_note_less(E, F) -> Done1 = [E|Done] ; reverse(Done, Rs), cpp_note_shift(Rs, E, Rs1), reverse(Rs1, Done1) ), cpp_note_insert(Es, Done1, Out).
cpp_note_shift([R|Rs], E, [R|Rs1]) :- cpp_note_less(E, R), !, cpp_note_shift(Rs, E, Rs1).
cpp_note_shift(Rs, E, [E|Rs]).
cpp_note_less(e(k(A1, B1, W1), I1, _), e(k(A2, B2, W2), I2, _)) :- ( W1 = static(V1) -> true ; V1 = W1 ), ( W2 = static(X2) -> findall(0, member(_, X2), V2) ; V2 = W2 ), k(A1, B1, V1, I1) @< k(A2, B2, V2, I2).
cpp_note_rank(bad, _, _, 30).
cpp_note_rank(ell, _, _, 20).
cpp_note_rank(4, _, _, 10).
cpp_note_rank(item(X), T, _, R) :- cpp_note_rank(plain, T, X, R).
cpp_note_rank(plain, T, A, R) :- catch(cpp_set_rank(T, A, K), _, fail), ( K =:= 4 -> cpp_note_conv(T, A, R) ; K =:= 1 -> R = 0 ; K < 3 -> R = 1 ; R = 2 ).
cpp_note_rank(_, _, _, 0).
%% ... by a class's conversion function, what its result needs to be the parameter's
cpp_note_conv(T0, A, R) :- cpp_type_or_self(T0, T1), ccl_unref(T1, T), \+ cpp_set_class(T, _), catch(( cpp_class_of_type_of(A, D), cpp_conv_result(D, T, RC), ccl_resolve_type(T, RT) ), _, fail), !, ( cpp_conv_mode(exact, RT, RC) -> R = 10 ; cpp_conv_rank(RT, RC, X), R is 10 + X ).
cpp_note_conv(_, _, 10).
cpp_cand_keyed([], _, _, _, _, []).
cpp_cand_keyed([cand(P, inh(W, N2), Ps, V, K)|Cs], I, Mode, C, As, Ns) :- !, I1 is I + 1,   % an inherited constructor, its base's, with the using-declaration's note, before the class's own (1.6.214)
    ( catch(cpp_cand_verdict(cand(P, W, Ps, V, K), I, Mode, C, As, Key, N), _, fail) -> ( Key = k(X1, X2, X3, X40) -> ( X40 > 999 -> X4 is X40 - 1100 ; X4 is X40 - 100 ), X5 is X4 + 0.5, Ns = [k(X1, X2, X3, X4)-N, k(X1, X2, X3, X5)-N2|Ns1] ; Ns = [Key-N|Ns1] ) ; Ns = Ns1 ), cpp_cand_keyed(Cs, I1, Mode, C, As, Ns1).
cpp_cand_keyed([Cd|Cs], I, Mode, C, As, Ns) :- I1 is I + 1,
    ( catch(cpp_cand_verdict(Cd, I, Mode, C, As, Key0, N), _, fail) -> ( Key0 = k(1, F, Wn, _), Cd = cand(in(_, L), _, _, _, _) -> X is L * 1000 + I, Key = k(1, F, Wn, X) ; Key = Key0 ), Ns = [Key-N|Ns1] ; Ns = Ns1 ), cpp_cand_keyed(Cs, I1, Mode, C, As, Ns1).   % (of misfits of one kind by their places)
cpp_cand_verdict(cand(P, _, _, _, explicit), I, copy, _, _, k(3, 0, 0, I), n(P, ['explicit constructor is not a candidate'])) :- !.
cpp_cand_verdict(cand(P, _, _, _, explicit_true), I, copy, _, _, k(3, 0, 0, I), n(P, ['explicit constructor is not a candidate (explicit specifier evaluates to true)'])) :- !.
cpp_cand_verdict(cand(_, _, Ps, V, K), _, copy, _, As, none, none) :- K \== fn, cpp_required(Ps, Min), length(Ps, Max), length(As, N), ( N < Min -> true ; N > Max, V \== true ), !.   % a converting constructor takes one argument: another count is no candidate of a copy-initialization
cpp_cand_verdict(cand(P, W, Ps, V, _), I0, _, _, As, k(4, D, S, I), n(P, [W, ' not viable: ', T])) :- cpp_required(Ps, Min), length(Ps, Max), length(As, N),
    ( N < Min -> S = 1 ; N > Max, V \== true -> S = 0 ), !, D is abs(Max - N), ( P = class(_) -> I is I0 + 1000 ; I = I0 ), cpp_cand_count(Ps, Min, Max, V, N, T).   % the implicit constructors after the written ones, which clang adds first
cpp_cand_verdict(cand(P, W, Ps, _, fn), I, _, _, As, k(1, 9, [30|Wn], I), n(P, [W, ' not viable: ', T])) :- P = in(C, L), cpp_cand_obj_bad(C, L, Ps, T), !, cpp_note_ranks(Ps, As, Wn).
cpp_cand_verdict(cand(P, W, Ps, _, K), I, Mode, C, As, k(1, F, Wn, I), n(P, [W, ' not viable: ', T])) :- cpp_cand_bad(Ps, As, 1, Mode, C, K, T0, F), cpp_note_wins(Ps, As, Wn0), ( P = in(_, _), K == fn -> Wn = [0|Wn0] ; Wn = Wn0 ), ( P = class(D), cpp_cand_bare(D, T0, T1) -> T = T1 ; T = T0 ).
cpp_cand_verdict(cand(P, _, Ps, _, _), I, _, _, As, k(2, 0, 0, I), n(P, ['candidate disabled: ', M])) :- is_list(Ps), ccl_enif_of(Ps, Es), cpp_enif_args(As, As1), ( P = in(D, _) -> cpp_as_callee(D, ccl_enif_miss(Es, Ps, As1, M)) ; ccl_enif_miss(Es, Ps, As1, M) ), !.   % clang's enable_if (1.6.300)
%% ... an implicit member's parameter by the class's own name, with no scope, `const In &' of S's nested In and of a namespace's (1.6.214), as clang++ writes it
cpp_cand_bare(C, T0, T) :- ir_type_aka(base([], [typedef(C)]), S), atom(S), ( sub_atom(S, B, _, _, '<') -> true ; atom_length(S, B) ), findall(I, ( sub_atom(S, I, 2, _, '::'), I < B ), Is), Is \== [], last(Is, I1), I2 is I1 + 2, sub_atom(S, I2, _, 0, N),
    member(Q, ['', 'const ']), atomic_list_concat([' to \'', Q, S], X), sub_atom(T0, B0, _, A0, X), !, sub_atom(T0, 0, B0, _, H), sub_atom(T0, _, A0, 0, R), atomic_list_concat([H, ' to \'', Q, N, R], T).
cpp_cand_count(Ps, Min, Max, V, N, T) :- ( N < Min, ( Min \== Max ; V == true ) -> A = 'requires at least', K = Min ; N < Min -> A = requires, K = Min ; Min \== Max -> A = 'requires at most', K = Max ; A = requires, K = Max ),
    (   K =:= 1, Ps = [P1|_], P1 =.. [param, _, PN|_], atom(PN), PN \== anon, PN \== none, \+ sub_atom(PN, 0, 1, _, '$')
    ->  ( A == requires -> A1 = 'requires single' ; A == 'requires at most' -> A1 = 'allows at most single' ; A1 = A ), ( N =:= 0 -> G = no ; G = N ), atomic_list_concat([A1, ' argument ''', PN, ''', but ', G, ' arguments were provided'], T)
    ;   ( K =:= 1 -> S = argument ; S = arguments ), ( N =:= 1 -> G = '1 was' ; atomic_list_concat([N, ' were'], G) ), atomic_list_concat([A, ' ', K, ' ', S, ', but ', G, ' provided'], T) ).
%% the first argument that its parameter does not take, clang's words of why, and whether a `&' or a `*' mends it
cpp_cand_bad([P|Ps], [A|As], I, Mode, C, K, T, F) :- cpp_param_type_of(P, PT0), ( catch(cpp_in_class(C, cpp_type(PT0, PT)), _, fail) -> true ; PT = PT0 ),   % a free function's too (1.6.214): `S::vt *' was a term where its text stands
    (   cpp_src_words(cpp_cand_arg(Mode, K, PT, A, W0, F0)) -> cpp_ordinal(I, O), ( W0 = known(X, Y0, Z) -> ( cpp_src_shown(PT0, C, Y0, Y) -> true ; Y = Y0 ), ( cpp_cand_incomplete(A) -> W1 = incomplete(X, Y, Z) ; W1 = known(X, Y, Z) ) ; W1 = W0 ), cpp_cand_words(W1, O, T), F = F0
    ;   I1 is I + 1, cpp_cand_bad(Ps, As, I1, Mode, C, K, T, F) ).
cpp_cand_words(known(A, B, Fix), O, T) :- !, atomic_list_concat(['no known conversion from ''', A, ''' to ''', B, ''' for ', O, ' argument', Fix], T).
cpp_cand_words(incomplete(A, B, Fix), O, T) :- !, atomic_list_concat(['cannot convert argument of incomplete type ''', A, ''' to ''', B, ''' for ', O, ' argument', Fix], T).
cpp_cand_words(set(F0, B), O, T) :- !, ( cpp_uj_keys(F0, _) -> cpp_bare_name(F0, F) ; F = F0 ), atomic_list_concat(['no overload of ''', F, ''' matching ''', B, ''' for ', O, ' argument'], T).
cpp_cand_words(lvalue, O, T) :- atomic_list_concat(['expects an lvalue for ', O, ' argument'], T).
cpp_cand_words(list(B), _, T) :- atomic_list_concat(['cannot convert initializer list argument to ''', B, ''''], T).
cpp_cand_words(rvalue, O, T) :- atomic_list_concat(['expects an rvalue for ', O, ' argument'], T).
cpp_cand_words(lose(A, Q, N), O, T) :- atomic_list_concat([O, ' argument (''', A, ''') would lose ', Q, ' ', N], T).
cpp_cand_words(basep(A, B), O, T) :- atomic_list_concat(['cannot convert from base class pointer ''', A, ''' to derived class pointer ''', B, ''' for ', O, ' argument'], T).
cpp_cand_words(baseo(A, B), O, T) :- atomic_list_concat(['cannot bind base class object of type ''', A, ''' to derived class reference ''', B, ''' for ', O, ' argument'], T).
cpp_cand_arg(_, _, PT, init([item([], X)]), known(AS, BS, ''), 9) :- X \= init(_), ccl_unref(PT, B), catch(ccl_resolve_type(B, RB), _, fail), cpp_enum_place(RB, EA), cpp_arg_type(X, XT0), XT0 \== unknown, ccl_unref(XT0, XT), ccl_resolve_type(XT, RX), cpp_enum_misfit(X, RX, EA, XT, XT1), !, ir_type_aka(XT1, AS), ir_type_aka(B, BS).   % `f({5})' of an enumeration's parameter, a copy (1.6.196)
cpp_cand_arg(_, _, PT, init(Items), list(BS), 9) :- Items = [item([field(_)|_], _)|_], ccl_unref(PT, B), catch(cpp_class_of_type(B, C), _, fail), atom(C), \+ cpp_lib_class(C), cpp_not_aggregate(C), !, ir_type_aka(B, BS).   % (1.6.284)
cpp_cand_arg(_, _, PT, init(Items), list(BS), 9) :- catch(cpp_param_ref(PT, RT), _, fail), ccl_unref(RT, B), cpp_class_of_type(B, C), atom(C), \+ cpp_lib_class(C), \+ cpp_aggregate_class(C), \+ catch(cpp_il_braced(C, Items, _), _, fail), \+ ( member(item(D, V), Items), ( D \== [] ; V = init(_) ) ), findall(V, member(item(_, V), Items), Vs), Vs \== [],
    ( cpp_ctor_none(call, C, Vs) -> true ; cpp_explicit_ctor_of(none, C, Items, _, _) ), !, ir_type_aka(B, BS).   % ... for a class that no constructor of makes of the items, or an explicit one (1.6.214)
cpp_cand_arg(_, _, PT, A, set(F, BS), 9) :- compound(A), nb_getval('$cpp_in_lib', no), ( cpp_fn_set_src(A) -> true ; cpp_overload_marker(A) ), !, \+ cpp_set_takes(A, PT), ( A = addr(A1) -> true ; A1 = A ), ( A1 = id(F) -> true ; A1 = scoped(_, F) -> true ; arg(2, A1, F) ), ccl_unref(PT, PT1), ( cpp_class_of_type(PT1, _) -> ir_type_aka(PT1, BS) ; ir_type_aka(PT, BS) ).
cpp_cand_arg(M, K, PT, init([item([], X)]), W, F) :- cpp_braced_lvalue(PT, X), !, cpp_cand_arg(M, K, PT, X, W, F).
cpp_cand_arg(M, K, PT, A, W, F) :- cpp_braced_scalar_arg(param(PT, none), A, X), !, cpp_cand_arg(M, K, PT, X, W, F).   % a scalar's one value in braces, as the value (1.6.214)
cpp_cand_arg(_, _, PT, A, list(BS), 9) :- nonvar(A), A = init([_|_]), nb_getval('$cpp_in_lib', no), ccl_unref(PT, B), cpp_rec_tag(B, _), cpp_ics_arg(A, V), cpp_ics(B, V, S), S == none, !, ir_type_aka(B, BS).   % a list that makes no object of the class (1.6.295)
cpp_cand_arg(_, _, PT, A, list(BS), 9) :- A == init([]), nb_getval('$cpp_in_lib', no), ccl_unref(PT, B), catch(cpp_default_ctor_fault(B, A, _), _, fail), !, ir_type_aka(B, BS).   % ... empty braces of a class that they do not make, `h({})' over `struct R { int &r; }' (1.6.214)
cpp_cand_arg(_, _, PT, init(Is), W, 9) :- nb_getval('$cpp_in_lib', no), is_list(Is), cpp_list_rank(PT, Is, K), !, K == bad, cpp_type_or_self(PT, T1), ccl_unref(T1, B),   % ... by its rank (1.6.248)
    (   catch(ccl_resolve_type(T1, ref(_, Y)), _, fail), \+ cpp_type_const(Y), cpp_list_rank(Y, Is, KY), KY \== bad -> W = lvalue   % (a list that makes the type, 1.6.250)
    ;   Is = [item(_, X)], X \= init(_), \+ cpp_rec_tag(B, _) -> cpp_cand_arg(call, fn, B, X, W, _)
    ;   catch(ccl_resolve_type(B, arr(_, E)), _, fail), member(item(_, V), Is), V \= init(_), cpp_cand_arg(call, fn, E, V, W0, _) -> W = W0 ; ( ccl_nullptr_type(B) -> BS = 'std::nullptr_t' ; ir_type_aka(B, BS) ), W = list(BS) ).
cpp_cand_arg(_, _, _, A, _, _) :- A = init(_), !, fail.   % a braced list is not judged here
%% AN OBJECT THAT ITS SCOPE DROPS, NAMED FOR A REFERENCE, IS THE OBJECT (1.6.214): the read writes the moves of such objects before a
%% call's function is chosen, `ins(move(v))' for `ins(v)', and `int ins(vector<int> &v)' was `no matching function for call to 'ins''
cpp_cand_arg(Mode, K, PT, move(X), W, F) :- cpp_read_move(PT, X), !, cpp_cand_arg(Mode, K, PT, X, W, F).
cpp_cand_arg(Mode, _, PT0, A, W, F) :- cpp_type_or_self(PT0, PT), cpp_arg_words(A, AS), ( cpp_string_literal(A, AT) -> true ; cpp_arg_type(A, AT0), ccl_unref(AT0, AT) ), ( ( cpp_arg_lvalue(A) ; cpp_string_literal(A, _) ) -> Cat = lvalue ; Cat = rvalue ),
    ccl_unref(PT, B), catch(once(ccl_resolve_type(PT, RP)), _, fail), catch(once(ccl_resolve_type(B, RB)), _, fail), ( cpp_rec_tag(B, PC) -> true ; PC = none ), ( cpp_rec_tag(AT, AC) -> true ; AC = none ),
    cpp_cand_arg_(Mode, RP, PT, B, RB, PC, A, AT, AC, Cat, AS, W, F).
%% ... whether none of the class's constructor templates makes one of the value by an implicit conversion (1.6.284): `g(x)' of an S<int> over `g(S<short>)' and `g(...)' was `no conversion from 'S<int>' to 'S<short>'', its template explicit
cpp_ctor_tmpls_none(C, A) :- nb_getval('$cpp_in_lib', no), atom(C), \+ cpp_lib_class(C), catch(cpp_arg_type(A, AT), _, fail), AT \== unknown, \+ ( cpp_class(C, cls(_, _, Ms, _, _, _)), member(ctor(_, Qs0, _, _, _), Ms), is_list(Qs0), memberchk(ctor_va, Qs0) ),   % (a plain one may take it by its ellipsis, 1.6.285)
    \+ ( '$cpp_mt'(C, ctor, TPs, ctor(_, Qs, Ps, _, _)), \+ memberchk(explicit, Qs), cpp_arity_fits(Ps, 1), catch(cpp_ctor_tmpl_takes(C, TPs, Qs, Ps, AT), _, true) ).
cpp_read_move(PT, X) :- catch(( ccl_resolve_type(PT, ref(_, _)), cpp_lvalue(X), cpp_arg_type(X, T0), T0 \== unknown, ccl_unref(T0, T), ccl_autodrop_type(T, _) ), _, fail), !.
cpp_cand_arg_(_, RP, PT, B, _, PC, A, AT, AC, Cat, AS, W, 9) :- PC \== none, AC \== none, ( AC == PC -> true ; cpp_derives(AC, PC) ), !,   % the class's own value, or a derived one: its reference alone may not bind
    ( RP = ref(_, _) -> cpp_cv_missing(B, AT, Q), ( Q \== none, AC == PC -> W = lose(AS, Q1, N), cpp_lose_words(Q, Q1, N) ; Q \== none, \+ ( Cat == rvalue, \+ cpp_type_const(B), nb_getval('$cpp_in_lib', no) ) -> ir_type_aka(PT, BS), W = known(AS, BS, '') ; Cat == rvalue, \+ cpp_type_const(B), W = lvalue ) ; RP = rref(_, _), Cat == rvalue -> nb_getval('$cpp_in_lib', no), \+ cpp_type_const(B), cpp_const_xvalue(A, _), ( AC == PC -> W = lose(AS, const, qualifier) ; ir_type_aka(PT, BS), W = known(AS, BS, '') ) ; RP = rref(_, _), Cat == lvalue, cpp_cand_rref(B, AT, AS, W0), ( W0 = lose(_, _, _), AC \== PC -> ir_type_aka(PT, BS), W = known(AS, BS, '') ; W = W0 ) ), PT = PT.
cpp_cand_arg_(Mode, RP, PT, B, _, PC, _, AT, AC, _, AS, baseo(AS, BS), 9) :- PC \== none, AC \== none, ( RP = ref(_, B1), ( Mode == copy -> true ; cpp_ref_keeps(B1) ) ; Mode == copy, RP = rref(_, _) ),   % (a reference that binds a temporary asks for the class's own conversion, but where none of a user's is taken, 1.6.214)
    cpp_derives(PC, AC), cpp_cv_missing(B, AT, none), !, ir_type_aka(PT, BS).
cpp_cand_arg_(copy, RP, PT, B, _, PC, A, _, AC, _, AS, known(AS, BS, Fix), F) :- ( PC \== none ; AC \== none ), !, ir_type_aka(PT, BS), ( ( PC == none ; AC == none, \+ RP = rref(_, _) ) -> cpp_cand_fix(B, A, PT, Fix, F) ; Fix = '', F = 9 ).
cpp_cand_arg_(_, RP, PT, B, _, PC, A, _, AC, _, AS, known(AS, BS, Fix), F) :- PC \== none, !, ( RP = ref(_, B1), cpp_ref_keeps(B1) -> true ; \+ ( cpp_class(PC, _), cpp_converting_ctor(PC, A), \+ cpp_ctor_none(copy, PC, [A]) ), \+ ( cpp_class(PC, _), cpp_class_ctor_any(PC), \+ cpp_ctor_tmpls_none(PC, A) ) ),   % (a constructor's temporary binds to no lvalue reference to what is not const, 1.6.214)
    \+ ( AC \== none, \+ ( RP = ref(_, B2), cpp_ref_keeps(B2), \+ cpp_conv_to_lref(AC) ), ( catch(cpp_conv_result(AC, base([], [typedef(PC)]), _), _, fail) -> true ; cpp_cand_converts(RP, A, AC, B) ) ), ( RP = ref(_, B0), cpp_ref_keeps(B0) -> ir_type_aka(PT, BS) ; ir_type_aka(B, BS) ), cpp_cand_fix(B, A, PT, Fix, F).
cpp_cand_arg_(_, RP, PT, B, _, _, A, _, AC, _, AS, known(AS, BS, Fix), F) :- AC \== none, !, cpp_arg_fit(PT, A, S), ( S =:= 0 -> true ; nb_getval('$cpp_in_lib', no), cpp_obj_const(A, const) ), \+ cpp_cand_converts(RP, A, AC, B), ( RP = ref(_, B0), cpp_ref_keeps(B0) -> ir_type_aka(PT, BS) ; ir_type_aka(B, BS) ), cpp_cand_fix(B, A, PT, Fix, F).   % ... a class's value too, whose address the parameter takes (1.6.196)
cpp_cand_arg_(_, RP, PT, B, RB, _, A, AT, _, Cat, AS, W, F) :-
    (   cpp_cref_unmet(PT, A) -> (   RB = ptr(_, BP0), catch(ccl_resolve_type(AT, ptr(_, AP0)), _, fail), catch(( ccl_strip_quals(AP0, AP1), ccl_strip_quals(BP0, BP1), cpp_same_type(AP1, BP1) ), _, fail), cpp_cv_missing(BP0, AP0, Q0), Q0 \== none -> cpp_lose_words(Q0, Q1, N), W = lose(AS, Q1, N), F = 9
        ;   ir_type_aka(B, BS), W = known(AS, BS, Fix), cpp_cand_fix(B, A, PT, Fix, F) )
    ;   RP = ref(_, _), cpp_string_literal(A, _), cpp_lit_ref_misfit(PT, B, RB, AT, AS, W0) -> W = W0, F = 9
    ;   RP = ref(_, _), cpp_lvalue_lref_kind(PT, A, K), \+ cpp_string_literal(A, _) -> ( K = drops(Q) -> W = lose(AS, Q1, N), cpp_lose_words(Q, Q1, N), F = 9 ; ir_type_aka(PT, BS), W = known(AS, BS, Fix), cpp_cand_fix(B, A, PT, Fix, F) )
    ;   RP = ref(_, _), Cat == rvalue, cpp_rvalue_lref_pair(PT, A) -> F = 9, ( catch(( ccl_resolve_type(AT, RA), cpp_lref_related(RB, RA) ), _, fail) -> W = lvalue ; ir_type_aka(PT, BS), W = known(AS, BS, '') )
    ;   RP = rref(_, _), Cat == lvalue, catch(( ccl_resolve_type(AT, RA), cpp_lref_related(RB, RA) ), _, fail) -> F = 9, cpp_cand_rref(RB, RA, AS, W)
    ;   cpp_scalar_value_misfit(PT, B, RB, A, AT) -> ccl_resolve_type(AT, RA),
        (   RA = ptr(_, AP), RB = ptr(_, BP), catch(( ccl_strip_quals(AP, AP1), ccl_strip_quals(BP, BP1), cpp_same_type(AP1, BP1) ), _, fail), cpp_cv_missing(BP, AP, Q), Q \== none -> cpp_lose_words(Q, Q1, N), W = lose(AS, Q1, N), F = 9
        ;   RA = ptr(_, AP), RB = ptr(_, BP), cpp_rec_tag(AP, AC1), cpp_rec_tag(BP, BC1), cpp_derives(BC1, AC1) -> ir_type_aka(B, BS), W = basep(AS, BS), F = 9
        ;   ir_type_aka(B, BS), W = known(AS, BS, Fix), cpp_cand_fix(B, A, PT, Fix, F) ) ).
%% ... an lvalue for an rvalue reference, which drops a qualifier of it before (1.6.214)
cpp_cand_rref(B, AT, AS, W) :- cpp_cv_missing(B, AT, Q), ( Q == none -> W = rvalue ; cpp_lose_words(Q, Q1, N), W = lose(AS, Q1, N) ).
%% ... a string literal for an lvalue reference (1.6.214): an array of another bound, one of its own bound to what is not const, and what is no array of characters
cpp_lit_ref_misfit(PT, B, arr(N, E), arr(M, F), AS, W) :- !, catch(( ccl_resolve_type(E, E1), ccl_resolve_type(F, F1), ir_unqual(E1, U), ir_unqual(F1, U1) ), _, fail), N = int(_),
    ( \+ ( N == M, cpp_same_type(U, U1) ) -> ( cpp_ref_keeps(B) -> ir_type_aka(PT, BS) ; ir_type_aka(B, BS) ), W = known(AS, BS, '') ; cpp_ref_keeps(B), W = lose(AS, const, qualifier) ).
cpp_lit_ref_misfit(PT, B, RB, _, AS, known(AS, BS, '')) :- \+ RB = arr(_, _), cpp_ref_keeps(B), ir_type_aka(PT, BS).
%% a reference that binds no temporary: its referent is not const, or is volatile ([dcl.init.ref]/5.4)
cpp_ref_keeps(B) :- catch(ccl_resolve_type(B, T), _, fail), \+ cpp_binds_rvalue(T).
%% ... unless the argument's class converts to it, by a base's conversion function or a conversion template of either (1.6.214), an lvalue reference's by one that gives an lvalue
cpp_cand_converts(RP, A, AC, B) :- ( RP = ref(_, B0), \+ cpp_type_const(B0) -> cpp_conv_to_lref(AC) ; true ), catch(cpp_conv_op(implicit, A, AC, B, _, _), _, fail), !.
cpp_scalar_value_misfit(PT, _, _, A, _) :- catch(cpp_int_ptr_pair(PT, A), _, fail), !.
cpp_scalar_value_misfit(PT, _, _, A, _) :- catch(cpp_type_misfit_pair(PT, A), _, fail), !.
cpp_scalar_value_misfit(_, _, RB, A, _) :- cpp_string_literal(A, arr(_, E0)), !, RB = ptr(_, BP0), catch(( ccl_resolve_type(BP0, BP), ccl_resolve_type(E0, E), ccl_strip_quals(BP, BU), ccl_strip_quals(E, EU) ), _, fail),
    \+ cpp_same_type(BU, EU), \+ ( ccl_void_typed(BU), cpp_type_const(BP0) ).
cpp_scalar_value_misfit(_, _, RB, _, AT) :- RB = ptr(_, BP0), catch(( ccl_resolve_type(AT, RA), ( RA = ptr(_, AP0) ; RA = arr(_, AP0) ), ccl_resolve_type(BP0, BP), ccl_resolve_type(AP0, AP) ), _, fail), cpp_pointee_depth(BP, N), cpp_pointee_depth(AP, K), N \== K, \+ ccl_void_typed(BP), !.
cpp_scalar_value_misfit(_, _, RB, _, AT) :- catch(ccl_resolve_type(AT, RA), _, fail), cpp_scoped_enum_value(RA), ( cpp_scoped_enum_value(RB) -> cpp_enum_place(RA, EA), cpp_enum_place(RB, EB), EA \== EB ; true ).   % by their tags, whatever qualifiers the value has (1.6.214): `f(j.s)' of a const j was `no matching function'
cpp_pointee_depth(T, N) :- ( catch(ccl_resolve_type(T, ptr(_, P)), _, fail) -> cpp_pointee_depth(P, K), N is K + 1 ; N = 0 ).
%% a pointer to void or to a class that is declared only
cpp_cand_incomplete(A) :- catch(( cpp_arg_type(A, AT), ccl_unref(AT, AU), ccl_resolve_type(AU, ptr(_, P0)), ccl_resolve_type(P0, P) ), _, fail), ( ccl_void_typed(P) -> true ; cpp_inc_side(P, inc(_)) -> true ; cpp_rec_tag(P, C), \+ catch(cpp_class_l(C, _), _, fail), \+ ( catch(ccl_tag(C, Ms), _, fail), Ms \== none ) ).
%% the qualifiers of the argument's type that the parameter's lacks, `none' where it has each
cpp_cv_missing(B, A, Q) :- catch(once(ccl_resolve_type(B, RB)), _, fail), catch(once(ccl_resolve_type(A, RA)), _, fail), cpp_cv_quals(RB, QB0), cpp_cv_quals(RA, QA0),
    findall(X, ( member(X, [const, volatile]), ( memberchk(X, QA0) ; X == const, cpp_type_const(A) ), \+ memberchk(X, QB0), \+ ( X == const, cpp_type_const(B) ) ), Q0), sort(Q0, Q1), ( Q1 == [] -> Q = none ; Q = Q1 ).
cpp_lose_words([X], X, qualifier) :- !.
cpp_lose_words(_, 'const and volatile', qualifiers).
%% what clang proposes: `*' for a pointer to the parameter's type, `&' for an lvalue of the pointee's, the two taken off where written
cpp_cand_fix(B, A, PT, Fix, F) :- \+ cpp_string_literal(A, _), cpp_arg_type(A, AT0), ccl_unref(AT0, AT), catch(once(ccl_resolve_type(AT, RA)), _, fail), catch(once(ccl_resolve_type(B, RB)), _, fail),
    (   RA = ptr(_, AP), \+ cpp_null_arg(A), ( cpp_fix_fits(AP, B) -> true ; cpp_fix_arith(AP), cpp_fix_arith(RB) ) -> ( A = addr(_) -> Fix = '; remove &' ; Fix = '; dereference the argument with *' )
    ;   RB = ptr(_, BP), ( cpp_fix_fits(AT, BP) -> true ; catch(ccl_resolve_type(BP, base(_, [void])), _, fail), RA \= ptr(_, _), cpp_cv_missing(BP, AT, none) ), \+ ( PT = ref(_, X), \+ cpp_list_const(X) ), cpp_arg_lvalue(A) -> ( A = deref(_) -> Fix = '; remove *' ; Fix = '; take the address of the argument with &' ) ), !, F = 1.
cpp_cand_fix(_, _, _, '', 9).
cpp_fix_fits(X, Y) :- cpp_cv_missing(Y, X, none), catch(( ccl_strip_quals(X, X1), ccl_strip_quals(Y, Y1), ccl_resolve_type(X1, X2), ccl_resolve_type(Y1, Y2) ), _, fail),
    ( cpp_same_type(X2, Y2) ; X2 = ptr(_, XP), Y2 = ptr(_, YP), ccl_strip_quals(XP, XP1), ccl_strip_quals(YP, YP1), cpp_same_type(XP1, YP1) ; cpp_rec_tag(X2, CX), cpp_rec_tag(Y2, CY), cpp_derives(CX, CY) ), !.
cpp_fix_arith(T0) :- ccl_resolve_type(T0, T), ( ccl_is_arith(T) ; ir_bool_type(T) ), !.   % a number for another, which an implicit conversion makes (1.6.214)
%% A CLASS'S CONSTRUCTORS, THE IMPLICIT ONES FIRST, which stand at the class's name: a default one where the class writes no constructor, a
%% copy one unless it writes its own, and a move one where it writes none of the five. A constructor declared deleted or defaulted has left
%% the record: the class then has no notes, and one that inherits constructors has none -- but a default one written `= default' stands at its place among the
%% written ones (1.6.214): without it `struct H { H() = default; H(int); }; struct In { H h; };' was `no matching constructor for initialization of 'H'', a valid
%% program. A library's class has none
cpp_ctor_cands(C, Cands) :- atom(C), \+ cpp_lib_class(C), \+ ( '$cpp_sdecl'(C, ctor, P0, K), P0 \= dflt(_), memberchk(K, [default, delete]), \+ '$cpp_sdecl_line'(C, ctor, _, _) ), \+ ( catch('$cpp_mem_del'(C, '$ctor', _, _, _), _, fail), \+ '$cpp_del_line'(C, '$ctor', _, _) ),
    ( catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail) -> true ; Ms = [] ), findall(c(L, Qs, Ps), ( member(ctor(L, Qs, Ps, _, _), Ms), integer(L), L > 0 ), Cs1),
    findall(c(L, [], Ps), '$cpp_del_line'(C, '$ctor', Ps, L), Cs2),   % ... one declared deleted at its line, which the class's record drops (1.6.214)
    findall(X, ( member(X, Cs2), \+ ( X = c(_, _, Ps9), cpp_params_key(Ps9, K9), member(c(_, _, Ps8), Cs1), cpp_params_key(Ps8, K8), K8 == K9 ) ), Cs3), append(Cs1, Cs3, Cs4),
    ( catch('$cpp_default_ctor_at'(C, DL, DK), _, fail) -> cpp_ctor_put_default(DK, DL, Cs4, Cs5) ; Cs5 = Cs4 ), findall(L-c(L, Qs, Ps), member(c(L, Qs, Ps), Cs5), LCs0), keysort(LCs0, LCs), findall(X, member(_-X, LCs), Cs0),
    T = base([], [typedef(C)]), P = class(C),
    ( \+ ( member(c(_, Qs2, _), Cs0), \+ memberchk(inherited, Qs2) ), \+ catch('$cpp_mt'(C, ctor, _, _), _, fail) -> I0 = [cand(P, 'candidate constructor (the implicit default constructor)', [], false, ctor)] ; I0 = [] ),
    ( cpp_sdecl(C, copy_ctor, _) -> I1 = [] ; I1 = [cand(P, 'candidate constructor (the implicit copy constructor)', [param(ref([], base([const], [typedef(C)])), none)], false, ctor)] ),
    ( member(X, [copy_ctor, move_ctor, copy_assign, move_assign, dtor]), cpp_sdecl(C, X, _) -> I2 = [] ; I2 = [cand(P, 'candidate constructor (the implicit move constructor)', [param(rref([], T), none)], false, ctor)] ),
    findall(cand(Pl, W, Ps, V, K), ( member(c(L, Qs, Ps), Cs0), ( memberchk(inherited, Qs), member(ctor(L, Qs, Ps, Is, _), Ms), cpp_tied_ctor(C, L, Qs, Ps, Is, _, [n(Pl, _), N2]) -> W = inh('candidate inherited constructor', N2) ; Pl = in(C, L), W = 'candidate constructor' ), ( cpp_ctor_va_q(Qs) -> V = true ; V = false ), ( cpp_is_explicit(C, Qs) -> K = explicit ; K = ctor ) ), I30), cpp_ctor_inh_copies(I30, Ms, C, none, I3),
    findall(X2, ( member(X1, I3), ( X1 = cand(in(C, L9), W9, Ps9, V9, K9) -> cpp_out_shown(C, C, L9, Ps9, L8, Ps8), X2 = cand(in(C, L8), W9, Ps8, V9, K9) ; X2 = X1 ) ), I4), append([I0, I1, I2, I4], Cands).
%% ... after the last inherited one the base's implicit copy and move, which the using-declaration names too
cpp_ctor_inh_copies(I3, Ms, C, _, Is) :- member(ctor(L, Qs, _, [init(B, _)|_], _), Ms), memberchk(inherited, Qs), !, ir_type_aka(base([], [typedef(B)]), S), N2 = n(in(C, L), ['constructor from base class ''', S, ''' inherited here']), T = base([], [typedef(B)]),
    ( cpp_sdecl(B, copy_ctor, _) -> J1 = [] ; J1 = [cand(class(B), inh('candidate constructor (the implicit copy constructor)', N2), [param(ref([], base([const], [typedef(B)])), none)], false, ctor)] ),
    ( member(X, [copy_ctor, move_ctor, copy_assign, move_assign, dtor]), cpp_sdecl(B, X, _) -> J2 = [] ; J2 = [cand(class(B), inh('candidate constructor (the implicit move constructor)', N2), [param(rref([], T), none)], false, ctor)] ),
    append(J1, J2, J), cpp_inh_after(I3, J, Is).
cpp_ctor_inh_copies(I3, _, _, _, I3).
cpp_inh_after(Is, J, Js) :- append(A, [X|B], Is), X = cand(_, inh(_, _), _, _, _), \+ ( member(Y, B), Y = cand(_, inh(_, _), _, _, _) ), !, append(A, [X|J], K), append(K, B, Js).
cpp_inh_after(Is, J, Js) :- append(J, Is, Js).
cpp_ctor_put_default(0, L, Cs, [c(L, [], [])|Cs]) :- !.
cpp_ctor_put_default(K, L, [C|Cs], [C|Ds]) :- !, K1 is K - 1, cpp_ctor_put_default(K1, L, Cs, Ds).
cpp_ctor_put_default(_, L, [], [c(L, [], [])]).
cpp_ctor_notes(call, _, [A], []) :- nonvar(A), A = init(_), nb_getval('$cpp_in_lib', no), !.   % a braced list's are the recovery's too, which says the class's own copy's and move's (1.6.250)
cpp_ctor_notes(call, C, _, []) :- nb_getval('$cpp_in_lib', no), catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail), member(M, Ms), nonvar(M), M = template(_, _, ctor(_, _, _, _, _)), !.   % a class with a constructor template: the notes are the recovery's, which knows both kinds (1.6.214, cpp_rc_cands/3)
cpp_ctor_notes(Mode, C, As, Ns) :- ( catch(cpp_ctor_cands(C, Cands00), _, fail) -> ( As = [_] -> findall(X, ( member(X, Cands00), \+ X = cand(class(_), inh(_, _), _, _, _) ), Cands0) ; Cands0 = Cands00 ),   % a base's copy for one argument is noted by none
     ( Mode == copy, catch(cpp_ctor_tmpl_explicits(C, As, Ts), _, fail) -> append(Cands0, Ts, Cands) ; Cands = Cands0 ), cpp_cand_notes(Mode, C, Cands, As, Ns0), ( Mode == copy, As = [A], ( catch(cpp_conv_all_notes(C, A, Ns1), _, fail) -> true ; catch(cpp_conv_explicit_notes(C, A, Ns1), _, fail) ) -> append(Ns0, Ns1, Ns) ; Ns = Ns0 ) ; Ns = [] ).
%% ... and each conversion function of the value's class and of its bases, which are the copy-initialization's candidates beside the constructors (1.6.214; [over.match.copy]/1.2):
%% `Plain p = Tag{1};' over `Plain(int)' and `Tag::operator int()' has clang++ 23's note `candidate function' at the operator, after the constructors'
cpp_conv_all_notes(C, A, Ns) :- cpp_class_of_type_of(A, D), D \== C, \+ cpp_lib_class(D), ir_conv_fn_notes(D, base([], [typedef(C)]), Ns).
%% ... and each explicit conversion function of the value's class that gives the class, or a template of one, which a copy-initialization takes not
%% (1.6.214; [over.match.copy]/1.2): `P p = c;' over `explicit operator P() const' is clang++'s `no viable conversion', with the note
%% `explicit conversion function is not a candidate' at the function
cpp_conv_explicit_notes(C, A, Ns) :- cpp_class_of_type_of(A, D), D \== C, \+ cpp_lib_class(D), cpp_class(D, cls(_, _, Ms, _, _, _)),
    findall(L, ( member(method(L, Qs, _, operator(conv(CT)), _, _, _), Ms), cpp_is_explicit(D, Qs), catch(( cpp_in_class(D, cpp_type_or_self(CT, CT1)), cpp_rec_tag(CT1, C) ), _, fail) ), Ls1),
    findall(L, ( '$cpp_mt'(D, operator(conv(_)), _, method(L, Qs, _, _, _, _, _)), cpp_is_explicit(D, Qs) ), Ls2), append(Ls1, Ls2, Ls0), sort(Ls0, Ls), findall(n(in(D, L), ['explicit conversion function is not a candidate']), ( member(L, Ls), integer(L), L > 0 ), Ns).
%% ... a constructor template's too, that a copy-initialization cannot take (1.6.196): one that is explicit, and one whose condition holds over the deduced parameters
cpp_ctor_tmpl_explicits(C, As, Ts) :- findall(TPs-M, ( '$cpp_mt'(C, ctor, TPs, M), M = ctor(L, Qs, _, _, _), integer(L), L > 0, \+ memberchk(inherited, Qs) ), Cs), Cs \== [], ( catch(cpp_ctor_holding(Cs, C, As, Hs), _, fail) -> true ; Hs = [] ),
    findall(cand(in(C, L), 'candidate constructor', [], false, K), ( member(_-ctor(L, Qs, _, _, _), Cs), ( memberchk(explicit, Qs) -> K = explicit ; member(h(_, _, ctor(L, Qs1, _, _, _), B, _), Hs), cpp_explicit_under(C, Qs1, B) -> K = explicit_true ) ), Ts).
%% ... and none of them takes the arguments: each has a verdict (1.6.196). `Plain p(e);' of an `enum class' for an int, `DB y(&b);' of a
%% base's pointer for a derived class's, `Cp c(5);' of an rvalue for an `int &', `Dt e(&ip);' of an `int **' and `Plain p = t;' over
%% `Plain(Mid)' and `Mid(Tag)', two conversions, took the constructor of the count, and the value was built wrong with no word. A class
%% with a constructor template is asked not, but where each is explicit and the value is copied (1.6.218): `f("1")' of `f(const W<char> &)' beside
%% `f(const W<wchar_t> &)', whose template is explicit, was `ambiguous', a valid call, and `f(const W<wchar_t> &)' alone took it with no word
cpp_ctor_none(copy, C, [A]) :- \+ cpp_aggregate_class(C), cpp_ics_ctor_makes(C, A, R), !, R == no.
cpp_ctor_none(Mode, C, As) :- nb_getval('$cpp_in_lib', no), atom(C), \+ ( As == [], '$cpp_default_ctor'(C) ), \+ cpp_lib_class(C), \+ cpp_aggregate_class(C), \+ ( catch('$cpp_mt'(C, ctor, _, ctor(_, QT, _, _, _)), _, fail), \+ ( Mode == copy, memberchk(explicit, QT) ) ), \+ ( As = [A0], ( A0 = move(A1) -> true ; A1 = A0 ), cpp_class_of_type_of(A1, D), ( D == C ; cpp_derives(D, C) ) ), catch(cpp_ctor_cands(C, Cands), _, fail), Cands \== [],   % the class's own value is its copy's, whose rules are others
    \+ ( member(Cd, Cands), \+ catch(cpp_cand_verdict(Cd, 1, Mode, C, As, _, _), _, fail) ), \+ catch(cpp_del_ctor_takes(C, As), _, fail).   % ... nor one declared deleted, whose choice is its own refusal (1.6.214)
cpp_del_ctor_takes(C, As) :- length(As, N), '$cpp_mem_del'(C, '$ctor', _, Ps, _), cpp_arity_fits(Ps, N), cpp_args_fit(Ps, As), !.
%% WHAT CLANG++ SAYS UNDER A DELETED FUNCTION'S ERROR (1.6.214; DiagnoseUseOfDecl, OverloadCandidateSet::NoteCandidates): of a constructor, a destructor and
%% a name of one declaration `'N' has been explicitly marked deleted here', and of a function that a call chose among its overloads `candidate function has
%% been explicitly deleted' and a note of each other, the viable ones first. No deleted function's error had a note. They are kept by the error's kind,
%% the name and the line, '$cpp_del_note'(Kind, Name, Line, Notes), which the driver asks (dr_deleted_say/4)
cpp_del_note(K, S, Ns) :- ( Ns \== [], ( nb_getval('$cpp_in_lib', yes), nb_current('$cpp_prog_line', L), integer(L) -> true ; nb_current('$cpp_line', L), integer(L) -> true ; L = 0 ), \+ ( catch('$cpp_del_note'(K, S, L, Ns0), _, fail), ( Ns0 =@= Ns -> true ; Ns0 = [n(_, [Fd|_])|_], Fd == 'default constructed field ''' ) ) -> assertz('$cpp_del_note'(K, S, L, Ns)) ; true ).   % (another call of the name on the line has its own, 1.6.219: `s.f(); s.f(1);', dr_deleted_noted/4)
cpp_del_mark(K, C, M, G) :- ( atom(C), '$cpp_del_line'(C, M, Ps, L), \+ \+ G = Ps, ( M == '$ctor' -> cpp_class_bare(C, S) ; M == '$dtor' -> cpp_class_bare(C, S0), atom_concat('~', S0, S) ; M = operator(Op) -> ( memberchk(Op, [new, delete, 'new[]', 'delete[]']) -> atom_concat('operator ', Op, S) ; atom_concat(operator, Op, S) ) ; S = M )
    -> cpp_del_note(K, S, [n(in(C, L), ['''', S, ''' has been explicitly marked deleted here'])]) ; true ).
cpp_class_bare(C, S) :- dr_class_spelled(C, S0), ( sub_atom(S0, B, _, _, '<') -> sub_atom(S0, 0, B, _, S1) ; S1 = S0 ), atomic_list_concat(Ps, '::', S1), last(Ps, S).
%% ... a destructor that is not there, declared deleted or implicitly deleted by a part
cpp_del_dtor(C) :- ( cpp_dtor_fault(C, F) -> ( F == deleted -> cpp_del_mark(use, C, '$dtor', []) ; cpp_gone_note(use, dtor, C, C) ) ; true ).
%% ... a type's text with no scope at all, as clang names a base class there, `B<N>' of n::B<n::N>
cpp_scopes_off(S0, S) :- ( sub_atom(S0, B, 2, A, '::') -> sub_atom(S0, 0, B, _, H), sub_atom(S0, _, A, 0, T), atom_codes(H, Hs), reverse(Hs, Rs), cpp_word_off(Rs, Rs1), reverse(Rs1, Hs1), atom_codes(H1, Hs1), atom_concat(H1, T, S1), cpp_scopes_off(S1, S) ; S = S0 ).
cpp_word_off([C|Cs], R) :- ( C >= 97, C =< 122 ; C >= 65, C =< 90 ; C >= 48, C =< 57 ; C =:= 95 ), !, cpp_word_off(Cs, R).
cpp_word_off(Cs, Cs).
%% ... a class as clang names a declaration, with its arguments and no scope
cpp_class_own_name(C, S) :- dr_class_spelled(C, S0), atomic_list_concat([K, P], ' (unnamed at ', S0), !, atomic_list_concat(['(unnamed ', K, ' at ', P], S).   % the declaration of one of no name, where the type is `struct (unnamed at F:L:C)' (1.6.219)
cpp_class_own_name(C, S) :- dr_class_spelled(C, S0), ( sub_atom(S0, B, _, _, '<') -> sub_atom(S0, 0, B, _, S1), sub_atom(S0, B, _, 0, T) ; S1 = S0, T = '' ), atomic_list_concat(Ps, '::', S1), last(Ps, S2), atom_concat(S2, T, S).
%% ... the default constructor, whose parameters are none or have defaults
cpp_del_default(C) :- ( atom(C), '$cpp_del_line'(C, '$ctor', Ps, _), cpp_arity_fits(Ps, 0) -> cpp_del_mark(ctor, C, '$ctor', Ps) ; true ).
cpp_del_special(C, Ref) :- ( '$cpp_del_line'(C, '$ctor', [P], _), cpp_sdecl_param(ctor, P, C, Ref) -> cpp_del_mark(ctor, C, '$ctor', [P]) ; true ).
cpp_del_fn(F, Ps, As) :- ( nb_getval('$cpp_in_lib', no), cpp_params_key(Ps, K), findall(cand(fn(F, L), 'candidate function', Ps1, V, fn), cpp_fn_cand(F, L, Ps1, V), Cs), cpp_del_split(Cs, K, D, Rs0) -> findall(R, ( member(R0, Rs0), R0 = cand(_, _, Ps2, _, _), ( cpp_params_key(Ps2, K2), catch('$cpp_fn_del'(F, K2, _), _, fail) -> cpp_del_worded(none, As, R0, R) ; R = R0 ) ), Rs), cpp_del_cands(function, F, none, D, Rs, As) ; true ).
%% ... a free operator's, among those of its name (1.6.300)
cpp_del_op(Op, K, As) :- ( findall(cand(fn(operator(Op), L), 'candidate function', Ps1, V, fn), cpp_fn_cand(operator(Op), L, Ps1, V), Cs), cpp_del_split(Cs, K, D, Rs0) -> findall(R, ( member(R0, Rs0), R0 = cand(_, _, Ps2, _, _), ( cpp_params_key(Ps2, K2), catch('$cpp_fn_del'(operator(Op), K2, _), _, fail) -> cpp_del_worded(none, As, R0, R) ; R = R0 ) ), Rs), cpp_del_cands(operator(Op), Op, none, D, Rs, As) ; true ).
cpp_del_member(K, C, M, Ps, As) :- ( nb_getval('$cpp_in_lib', no), atom(C), '$cpp_del_line'(C, M, Ps1, L), Ps1 =@= Ps, cpp_class(C, cls(_, _, Ms, _, _, _))
    ->  findall(cand(in(C, L2), 'candidate function', Ps2, V, fn), ( member(method(L2, _, _, M, Ps2, V0, _), Ms), integer(L2), L2 > 0, ( V0 == true -> V = true ; V = false ) ), Cs), findall(D, ( '$cpp_del_line'(C, M, Ps3, L3), \+ ( L3 == L, Ps3 =@= Ps ), cpp_del_worded(C, As, cand(in(C, L3), 'candidate function', Ps3, false, fn), D) ), Ds),
        append(Ds, Cs, Rs), cpp_del_cands(K, M, C, in(C, L), Rs, As)
    ;   true ).
%% ... a deleted template that the call chose, with its arguments, `candidate function [with T = double] has been explicitly deleted'
cpp_del_tmpl(F, L, TPs, B, As) :- ( nb_getval('$cpp_in_lib', no), atom(F), \+ catch('$cpp_lib'(F), _, fail), findall(X, ( member(tparam(_, P, _), TPs), memberchk(P-A, B), ir_inst_args([tparam(type, P, none)], [P-A], AS), atomic_list_concat([P, ' = ', AS], X) ), Xs), atomic_list_concat(Xs, ', ', BS)
    ->  findall(cand(fn(F, L1), 'candidate function', Ps1, V, fn), ( cpp_fn_cand(F, L1, Ps1, V), L1 \== L ), Rs), partition(cpp_cand_viable(none, As), Rs, Vs, Ns), findall(n(P1, [W1]), member(cand(P1, W1, _, _, _), Vs), N1), cpp_cand_notes(call, none, Ns, As, N2), append(N1, N2, N3),
        cpp_del_note(function, F, [n(fn(F, L), ['candidate function [with ', BS, '] has been explicitly deleted'])|N3])
    ;   true ).
%% ... a member template's and a specialization's of one, with its class's other functions of the name, and a constructor template's, `'N<int>' has been explicitly marked deleted here' (1.6.214)
cpp_del_mtmpl(Body, K, C, M, L, TPs, B, As) :- ( nonvar(Body), Body = '$deleted'(_), nb_getval('$cpp_in_lib', no), atom(C), \+ cpp_lib_class(C), integer(L), cpp_del_binds(TPs, B, _, BS)
    ->  ( is_list(As), catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail) -> findall(cand(in(C, L2), 'candidate function', Ps2, V, fn), ( member(method(L2, _, _, M, Ps2, V0, _), Ms), integer(L2), L2 > 0, ( V0 == true -> V = true ; V = false ) ), Rs), partition(cpp_cand_viable(C, As), Rs, Vs, Ns), findall(n(P1, [W1]), member(cand(P1, W1, _, _, _), Vs), N1), cpp_cand_notes(call, C, Ns, As, N2), append(N1, N2, N3) ; N3 = [] ),
        cpp_del_note(K, M, [n(in(C, L), ['candidate function [with ', BS, '] has been explicitly deleted'])|N3])
    ;   true ).
cpp_del_binds(TPs, B, As, BS) :- findall(P-S, ( member(tparam(_, P, _), TPs), memberchk(P-A, B), ir_inst_args([tparam(type, P, none)], [P-A], S0), ( A = pack(_) -> S = p(S0) ; S = S0 ) ), PSs), findall(S, ( member(_-S1, PSs), ( S1 = p(S) -> true ; S = S1 ) ), Ss), atomic_list_concat(Ss, ', ', As), findall(X, ( member(P-S, PSs), ( S = p(S2) -> atomic_list_concat([P, ' = <', S2, '>'], X) ; atomic_list_concat([P, ' = ', S], X) ) ), Xs), atomic_list_concat(Xs, ', ', BS).
cpp_del_ctmpl(Body, C, L, TPs, B, How, As) :- ( nonvar(Body), Body = '$deleted'(_), nb_getval('$cpp_in_lib', no), atom(C), \+ cpp_lib_class(C), integer(L), cpp_del_binds(TPs, B, AS, _)
    ->  cpp_class_bare(C, S), N = n(in(C, L), ['\'', S, '<', AS, '>\' has been explicitly marked deleted here']),
        ( How == copy, As = [A], \+ cpp_class_of_type_of(A, C), cpp_arg_words(A, FS) -> dr_class_spelled(C, CS), cpp_refuse_prog(with_notes(fault(['conversion function from \'', FS, '\' to \'', CS, '\' invokes a deleted function']), [N])) ; cpp_del_note(ctor, C, [N]) )
    ;   true ).
%% ... AND WHY A SPECIAL MEMBER IS IMPLICITLY DELETED (1.6.214; Sema::ShouldDeleteSpecialMember's notes): the class's own move member, else its first base or
%% field that stops it, a chain down to the function that is declared deleted. Kinds default, copy and assign
cpp_gone_note(K0, K, S, C) :- ( atom(C), catch(cpp_gone_notes(K, C, 6, Ns), _, fail), ( cpp_lib_class(C) -> Ns = [n(in(C, _), [_, ' is implicitly deleted because '''|_])] ; true )
    ->  ( Ns \== [], cpp_defaulted_at(C, K, L) -> Ns1 = [n(in(C, L), ['explicitly defaulted function was implicitly deleted here'])|Ns] ; Ns1 = Ns ), cpp_del_note(K0, S, Ns1) ; true ).
cpp_gone_notes(cmp(Op, L), C, _, Ns) :- !, cpp_cmp_notes(C, Op, L, Ns).
cpp_gone_notes(_, _, 0, []) :- !.
cpp_gone_notes(K, C, _, [n(in(C, L), [W, ' is implicitly deleted because ''', S, ''' has a user-declared move ', X])]) :- memberchk(K-W, [copy-'copy constructor', assign-'copy assignment operator']),
    \+ cpp_defaulted_at(C, K, _), '$cpp_sdecl_line'(C, K1, P, L), memberchk(K1-X, [ctor-constructor, assign-'assignment operator']), cpp_sdecl_param(K1, P, C, rref), !,   % (one that the class writes and defaults is no implicit one, [class.copy.ctor]/6)
    cpp_class_own_name(C, S).
%% ... a move that the class has not declared is its copy, which its own other move member deletes (1.6.294)
cpp_gone_notes(K, C, D, Ns) :- memberchk(K-K1-S, [move-copy-move_ctor, massign-assign-move_assign]), \+ cpp_sdecl(C, S, _), cpp_gone_notes(K1, C, D, Ns), Ns = [n(_, [_, _, _, ''' has a user-declared move ', _])], !.
cpp_gone_notes(K, C, D, Ns) :- cpp_gone_parts(K, C, D, Ns).
cpp_gone_parts(default, C, _, [n(class(C), ['default constructor of ''', S, ''' is implicitly deleted because all data members are const-qualified'])]) :- cpp_union_all_const(C), !, cpp_class_own_name(C, S).
cpp_gone_parts(K, C, D, Ns) :- cpp_special_words(K, W), cpp_class_own_name(C, S), cpp_gone_part(C, Pl, Part, T, Q), ( cpp_gone_why(K, Part, T, Q, Y, Next) ; cpp_gone_inacc(C, K, Part, T, Q, Y), Next = none ), !,
    ( Part = base(B) -> dr_class_spelled(B, BS0), cpp_scopes_off(BS0, BS), atomic_list_concat(['base class ''', BS, ''''], PS) ; Part = field(M), atomic_list_concat(['field ''', M, ''''], PS) ),
    D1 is D - 1, cpp_gone_next(Next, D1, Ns1), Ns = [n(Pl, [W, ' of ''', S, ''' is implicitly deleted because ', PS, Y])|Ns1].
%% ... a union's variant member, an anonymous union's in its class too, whose own special member is there and not trivial ([class.default.ctor]/2.1, [class.dtor]/7.1)
cpp_gone_parts(K, C, _, Nts) :- memberchk(K, [default, dtor]), ( catch(cpp_class(C, cls(_, Ds, _, _, _, _)), _, fail) -> true ; ccl_tag(C, Ds) ), is_list(Ds), ( member(member(base(_, [union(anon, Ns)]), _, _), Ds), is_list(Ns) ; Ns = Ds ), ( Ns == Ds -> cpp_union_named(C) ; true ), cpp_gone_variant(K, C, Ns, Nts), !.
cpp_gone_variant(K, C, Ms, [n(member(C, M), [W, ' of ''', S, ''' is implicitly deleted because variant field ''', M, ''' has a non-trivial ', X])]) :- memberchk(K-W-X, [default-'default constructor'-'default constructor', dtor-destructor-destructor]),
    member(member(T, M, _), Ms), atom(M), \+ sub_atom(M, 0, 1, _, '$'), ( K == default -> cpp_variant_default_gone(T) ; cpp_variant_dtor_kept(T) ), !, cpp_class_own_name(C, S).
cpp_union_named(C) :- ( '$cpp_union'(C) -> true ; catch(once(ccl_resolve_type(base([], [typedef(C)]), base(_, [union(_, _)]))), _, fail) ).
%% A PART WHOSE SPECIAL MEMBER THE CLASS CANNOT REACH (1.6.214; [class.default.ctor]/2.8, [class.copy.ctor]/10, [class.copy.assign]/7, [class.dtor]/7.2): the default
%% constructor, the copy, the move, an assignment or the destructor of a base or a field that is private, or protected in a field, deletes the class's implicit or defaulted one, `field 'd'
%% has an inaccessible default constructor'; the class nested in the part's and a friend class reach it. Each built, and ran the private function
cpp_inacc(C, K, Part, P, L, A) :- atom(P), '$cpp_sacc'(P, W, Q, L, A), cpp_inacc_kind(K, W, Q, P), \+ ( A == protected, Part = base(_) ), cpp_access_scopes(C, Ss), \+ memberchk(P, Ss), \+ ( '$cpp_afriend'(P, F), F \= fn(_), cpp_friend_match(F, Ss) ), !.
cpp_inacc_kind(default, ctors, Q, _) :- cpp_params_no_args(Q).
cpp_inacc_kind(dtor, dtor, _, _).
cpp_inacc_kind(copy, ctor, Q, P) :- cpp_sdecl_param(ctor, Q, P, ref).
cpp_inacc_kind(move, ctor, Q, P) :- ( cpp_sdecl_param(ctor, Q, P, rref) -> true ; \+ cpp_sdecl(P, move_ctor, _), cpp_sdecl_param(ctor, Q, P, ref) ).
cpp_inacc_kind(assign, assign, Q, P) :- cpp_sdecl_param(assign, Q, P, ref).
cpp_inacc_kind(massign, assign, Q, P) :- ( cpp_sdecl_param(assign, Q, P, rref) -> true ; \+ cpp_sdecl(P, move_assign, _), cpp_sdecl_param(assign, Q, P, ref) ).
cpp_inacc_kind(args(N), ctors, Q, _) :- cpp_arity_fits(Q, N).
cpp_inacc_part(C, K, Part) :- '$cpp_sacc'(_, _, _, _, _), !, cpp_gone_part(C, _, Part, T, D), \+ ( K == default, D == yes ), cpp_part_class(T, P), cpp_inacc(C, K, Part, P, _, _), !.
cpp_inacc_copies(C, K) :- member(K1, [K, dtor]), cpp_inacc_part(C, K1, _), !.
cpp_unreached(C, K, M, W) :- nb_getval('$cpp_in_lib', no), once('$cpp_sacc'(C, _, _, _, _)), '$cpp_sacc'(C, X, Q, L-N, A), cpp_inacc_kind(K, X, Q, C), cpp_body_ctx(BC), \+ cpp_may_access(BC, C, A, M, none), !, cpp_noted(access(A, C, M), [n(in(C, L), [N])], W).
%% ... and an assignment that names one the code cannot reach (1.6.214; [class.access.general]/4): `a = b;' over a private `operator=(const M &)' is `'operator=' is a private member of 'M''
cpp_assign_access(A0, A1, B1) :- nb_getval('$cpp_in_lib', no), \+ A0 = ccast(static, ref([], _), deref(id(this))), \+ ( A0 = arrow(this, S0), sub_atom(S0, 0, 1, _, '$') ), once('$cpp_sacc'(_, assign, _, _, _)), catch(cpp_class_of_type_of(A1, C), _, fail), '$cpp_sacc'(C, assign, Q, L-N, A),
    (   catch(cpp_class_of_type_of(B1, D), _, fail), cpp_class_fits(D, C) -> ( cpp_arg_lvalue(B1) -> K = assign ; K = massign ), cpp_inacc_kind(K, assign, Q, C) ; '$cpp_acc'(C, operator('='), A9), A9 \== (public) ),
    cpp_body_ctx(BC), \+ cpp_may_access(BC, C, A, operator('='), obj(C)), !, cpp_noted(access(A, C, operator('=')), [n(in(C, L), [N])], W), cpp_refuse_prog(W).
cpp_assign_access(_, _, _).
cpp_gone_inacc(C, K0, Part, T, Q, Y) :- cpp_part_class(T, P), member(K, [K0, dtor]), \+ ( K == dtor, memberchk(K0, [assign, massign]) ), \+ ( K == default, Q == yes ), cpp_inacc(C, K, Part, P, _, _), !, cpp_special_words(K, W), atomic_list_concat([' has an inaccessible ', W], Y).
cpp_special_words(K, W) :- memberchk(K-W, [default-'default constructor', copy-'copy constructor', assign-'copy assignment operator', dtor-destructor, move-'move constructor', massign-'move assignment operator', args(_)-constructor]).
cpp_union_all_const(C) :- catch(once(ccl_resolve_type(base([], [typedef(C)]), base(_, [union(_, Ms)]))), _, fail), is_list(Ms), findall(T, ( member(member(T, N, _), Ms), atom(N) ), Ts), Ts \== [], forall(member(T, Ts), cpp_const_part(T)).
%% A SPECIAL MEMBER THAT THE CLASS DEFAULTS AND WHOSE PARTS DELETE IT (1.6.214; [dcl.fct.def.default]/5, clang's warn_defaulted_method_deleted): `struct A { A() = default; const int
%% k; };' is `explicitly defaulted default constructor is implicitly deleted [-Wdefaulted-function-deleted]' at its declaration, with the reason and `replace 'default' with
%% 'delete'', whether it is used or not; a template's instance says none. The destructor is asked first, then each in the class's order. No such word was said
cpp_defaulted_check(C0) :- nb_getval('$cpp_in_lib', no), ( cpp_class_item_name(C0, C) -> true ; C = C0 ), atom(C), \+ catch('$cpp_inst'(C, inst(_, _)), _, fail), \+ cpp_lib_class(C), !,
    findall(d(O, L, K), ( cpp_defaulted_at(C, K, L), ( K == dtor -> O = 0 ; O = 1 ) ), Ds0), ( Ds0 == [] -> true ; cpp_defaulted_order(Ds0, Ds), forall(( member(d(_, L, K), Ds), catch(cpp_defaulted_gone(C, K), _, fail), catch(cpp_gone_notes(K, C, 6, Ns), _, fail) ), cpp_at_line(L, cpp_warn(defaulted(K, Ns)))) ).
cpp_defaulted_check(_).
cpp_defaulted_order(Ds0, Ds) :- findall(O-D, ( member(D, Ds0), arg(1, D, O) ), Ks), keysort(Ks, Ks1), findall(D, member(_-D, Ks1), Ds).
cpp_defaulted_at(C, K, L) :- '$cpp_sdecl_line'(C, W, P, L), ( W == ctor0 -> K = default ; '$cpp_sdecl'(C, W, P, default), ( W == dtor -> K = dtor ; member(W-R-K, [ctor-ref-copy, ctor-rref-move, assign-ref-assign, assign-rref-massign]), cpp_sdecl_param(W, P, C, R) ) ).
cpp_defaulted_at(C, cmp(Op, L), L) :- catch('$cpp_cmpdef'(C, Op, L, _, _, R), _, fail), R \== implicit.
cpp_defaulted_gone(C, cmp(Op, L)) :- cpp_cmp_gone(C, Op, L, _).
cpp_defaulted_gone(C, default) :- cpp_default_fault(C, implicit(_)).
cpp_defaulted_gone(C, copy) :- \+ cpp_special_there(C, copy).
cpp_defaulted_gone(C, move) :- \+ cpp_move_kind(C, ok).
cpp_defaulted_gone(C, assign) :- \+ cpp_assign_special(C, copy).
cpp_defaulted_gone(C, massign) :- \+ cpp_move_assign_kind(C, ok).
cpp_defaulted_gone(C, dtor) :- cpp_dtor_fault(C, implicit).
%% A SPECIAL MEMBER DEFAULTED OUT OF ITS CLASS (1.6.214; [dcl.fct.def.default]/5) is the user's own whose body is the implicit one's: `N::N() = default;' the members'
%% initializers and an empty body, a copy and a move memberwise, a destructor's an empty body, an assignment's memberwise, and C++20's comparison of the class's members, a
%% friend's too. One that its parts delete is `defaulting this default constructor would delete it after its first declaration' with the reason, and any other function `only special
%% member functions may be defaulted'. Each was `not lowered yet: phase(desugaring) (function file)' and the unit built nothing
cpp_ool_default(ctor_def(L, C0, Qs, Ps, _, default), ctor_def(L, C0, Qs, Ps1, Is, block([]))) :- !, cpp_class_item_name(C0, C), cpp_class_l(C, _), ( cpp_ool_ctor(Ps, K, Ps1, Is) -> cpp_ool_gone(L, C, K) ; cpp_ool_no_default(L, C, Ps) ).
cpp_ool_default(dtor_def(L, C0, Qs, default), dtor_def(L, C0, Qs, block([]))) :- !, cpp_class_item_name(C0, C), cpp_class_l(C, _), cpp_ool_gone(L, C, dtor).
cpp_ool_default(function(L, Sto, R, scoped(Path, Op), Ps, V, default), function(L, Sto, R1, scoped([C], Op), Ps1, V, Body)) :- !, ( cpp_member_path_class(Path, C) -> true ; Path = [C] ), cpp_class_l(C, cls(Base, Data, _, _, _)),
    (   Op == operator('='), Ps = [param(T, _)], cpp_ref_kind(T, Kd) -> ( Kd == copy -> K = assign ; K = massign ), cpp_ool_gone(L, C, K), R1 = R, Ps1 = [param(T, '$src')],
        ( '$cpp_union'(C) -> Stmts = [expr(L, call(id(memcpy), [cast(ptr([], base([], [void])), id(this)), addr(id('$src')), sizeof_type(base([], [typedef(C)]))]))] ; cpp_in_class(C, cpp_assign_part_stmts(C, Base, Data, Kd, '$src', Stmts)) ), append(Stmts, [return(L, deref(id(this)))], Ss), Body = block(Ss)
    ;   Op = operator(O), memberchk(O, ['==', '<=>']), '$cpp_cmp_parts'(C, Bs, All) -> nb_setval('$cpp_norm_bases', Bs), cpp_in_class(C, cpp_defaulted_cmp(O, L, [], R, Ps, V, All, method(_, _, R1, _, Ps1, _, Body)))
    ;   cpp_ool_only(L) ).
cpp_ool_default(function(L, _, R, operator(O), Ps, V, default), I) :- !, ( O == '==', Ps = [param(T, _), param(_, _)], catch(cpp_type(T, T1), _, fail), ccl_unref(T1, T2), cpp_class_of_type(T2, C), '$cpp_cmp_parts'(C, Bs, All) -> nb_setval('$cpp_norm_bases', Bs), cpp_friend_item(method(L, [], R, operator(O), Ps, V, default), All, I) ; cpp_ool_only(L) ).
cpp_ool_default(declaration(L, _, _, [var(_, fn(_, _, _), D)]), _) :- D == default, cpp_ool_only(L).
cpp_ool_ctor([], default, [], []).
cpp_ool_ctor([param(T, S0)], K, [param(T, S)], memberwise(S, K)) :- cpp_ref_kind(T, K), ( S0 == anon -> S = '$src' ; S = S0 ).
cpp_ref_kind(ref(_, _), copy).
cpp_ref_kind(rref(_, _), move).
cpp_ool_only(L) :- ( ccl_std_at_least(20) -> W = 'only special member functions and comparison operators may be defaulted' ; W = 'only special member functions may be defaulted' ), cpp_refuse(L, defaulted_fn(W)).
cpp_ool_no_default(L, C, Ps) :- cpp_params_key(Ps, K), ( cpp_class(C, cls(_, _, Ms, _, _, _)), member(ctor(_, _, Ps2, _, _), Ms), cpp_params_no_args(Ps2), cpp_params_key(Ps2, K) -> cpp_refuse(L, defaulted_fn('an explicitly-defaulted default constructor cannot have default arguments')) ; cpp_ool_only(L) ).
cpp_ool_gone(L, C, K) :- nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), catch(cpp_gone_parts(K, C, 6, Ns), _, fail), !, cpp_special_words(K, W),
    atomic_list_concat(['defaulting this ', W, ' would delete it after its first declaration'], T), cpp_noted(defaulted_fn(T), Ns, X), cpp_refuse(L, X).
cpp_ool_gone(_, _, _).
%% A DEFAULTED COMPARISON THAT ITS PARTS DELETE (1.6.281; [class.compare.default]/3, [class.eq]/2, [class.spaceship]/3; clang's DefaultedComparisonAnalyzer): of a union, over a reference
%% member, or over a base or a member whose own comparison is not there, deleted, ambiguous or out of reach. It is no error where nothing calls it, `struct D { A a; bool operator==(const D &)
%% const = default; };' over an A with no `==' was `invalid operands to binary expression', a valid program refused; the declaration warns with the reason and a use of it is
%% `object of type 'D' cannot be compared because its 'operator==' is implicitly deleted'
cpp_cmp_gone(C, Op, L, Why) :- ( catch('$cpp_cmpgone'(C, Op, L, W0), _, fail) -> true
    ; catch('$cpp_cmpdef'(C, Op, L, _, Ps, R), _, fail), assertz('$cpp_cmpgone'(C, Op, L, none)), ( cpp_cmp_seen(C, cpp_at_line(L, cpp_cmp_fault(C, Op, Ps, R, W0))) -> true ; W0 = none ), retractall('$cpp_cmpgone'(C, Op, L, _)), assertz('$cpp_cmpgone'(C, Op, L, W0)) ), W0 \== none, Why = W0.
%% ... by what stands before the class, an instance's by what its use sees
cpp_cmp_seen(C, G) :- ( nb_current('$cpp_making', Ms) -> true ; Ms = [] ), ( catch('$cpp_inst'(C, _), _, fail) -> true ; nb_setval('$cpp_making', []) ), ( catch(G, E, ( nb_setval('$cpp_making', Ms), throw(E) )) -> nb_setval('$cpp_making', Ms) ; nb_setval('$cpp_making', Ms), fail ).
cpp_cmp_fault(C, _, Ps, _, parts(union, C)) :- Ps \== self, '$cpp_union'(C), !.
cpp_cmp_fault(C, _, Ps, _, parts(unionlike, C)) :- Ps \== self, cpp_class(C, cls(_, Ds, _, _, _, _)), member(member(T, N, _), Ds), atom(N), sub_atom(N, 0, 5, _, '$anon'), catch(once(ccl_resolve_type(T, base(_, [union(_, _)]))), _, fail), !.
cpp_cmp_fault(C, _, Ps, _, parts(ref, C)) :- Ps \== self, member(pc(_, _, T), Ps), T \== none, catch(once(ccl_resolve_type(T, RT)), _, fail), ( RT = ref(_, _) ; RT = rref(_, _) ), !.
cpp_cmp_fault(C, Op, self, _, W) :- !, ( Op == '!=' -> O = '==' ; O = '<=>' ), cpp_cmp_viable(C, O, base([], [typedef(C)]), R), R \== ok, W = own(R, O, C).
cpp_cmp_fault(C, Op, Ps, R, W) :- member(pc(A, _, T), Ps), T \== none, cpp_cmp_viable(C, Op, T, R0), R0 \== ok, \+ ( Op == '<=>', R \= base(_, [auto]), ( R0 == none -> true ; R0 = none(_) ), cpp_cmp_viable(C, '==', T, ok), cpp_cmp_viable(C, '<', T, ok) ), !, W = part(R0, Op, P), cpp_cmp_part(A, T, P).
cpp_cmp_part(id(N), _, member(N)) :- !.
cpp_cmp_part(index(A, _), T, P) :- !, cpp_cmp_part(A, T, P).
cpp_cmp_part(member(X, N), _, member(N)) :- X = id(_), N \== '$base', !.
cpp_cmp_part(_, T, base(B)) :- cpp_rec_tag(T, B).
%% ... whether two const objects of a type can be compared so in the class: `ok', `none' and what else the attempt says. A library's class is taken for one that can
cpp_cmp_viable(C, Op, T0, R) :- ( catch(cpp_rec_tag(T0, X), _, fail) -> ( cpp_lib_class(X) -> R = ok ; ccl_add_quals([const], T0, T), Y = deref(cast(ptr([], T), int(4096))), catch(( cpp_quiet_walk(C, bin(Op, Y, Y), _) -> R1 = ok ; R1 = none ), error(not_lowered(W), _), cpp_cmp_reason(W, R1)), ( R1 = deleted([]), catch('$cpp_del_line'(X, operator(Op), _, DL), _, fail) -> atomic_list_concat(['\'operator', Op, '\' has been explicitly marked deleted here'], DW), R = deleted([n(in(X, DL), [DW])]) ; R1 = access(A1, D1, O1, []), nb_current('$ccl_src_file', F1), catch(( dr_tok_file(F1, Ts1), dr_acc_at(Ts1, D1, operator(O1), A1, AL, H1) ), _, fail) -> ( H1 == implicit -> AW = 'implicitly declared ' ; AW = 'declared ' ), R = access(A1, D1, O1, [n(in(D1, AL), [AW, A1, ' here'])]) ; R = R1 ) ) ; R = ok ), !.
cpp_cmp_reason(with_notes(W, Ns), R) :- !, ( W = access(A, D, operator(O)) -> R = access(A, D, O, Ns) ; W = cmp_deleted(_, _) -> R = deleted(Ns) ; cpp_cmp_reason(W, R0), ( R0 == none, W = binary_operands(_, _) -> R = none(Ns) ; R = R0 ) ).
cpp_cmp_reason(W, deleted([])) :- ( W = deleted_call(_, _, _) ; W = cmp_deleted(_, _) ), !.
cpp_cmp_reason(access(A, D, operator(O)), access(A, D, O, [])) :- !.
cpp_cmp_reason(W, ambiguous) :- functor(W, F, _), sub_atom(F, 0, _, _, ambiguous), !.
cpp_cmp_reason(_, none).
cpp_cmp_notes(C, Op, L, Ns) :- cpp_cmp_gone(C, Op, L, W), atomic_list_concat(['defaulted \'operator', Op, '\' is implicitly deleted because '], H), cpp_class_bare(C, CS), cpp_cmp_said(W, C, CS, L, H, Ns), !.
cpp_cmp_said(parts(union, _), C, CS, L, H, [n(in(C, L), [H, '\'', CS, '\' is a union with variant members'])]).
cpp_cmp_said(parts(unionlike, _), C, CS, L, H, [n(in(C, L), [H, '\'', CS, '\' is a union-like class with variant members'])]).
cpp_cmp_said(parts(ref, _), C, CS, _, H, [n(P, [H, 'class \'', CS, '\' has a reference member'])]) :- catch('$cpp_cmpdef'(C, _, _, _, Ps, _), _, fail), Ps \== self, member(pc(A, _, T), Ps), T \== none, catch(once(ccl_resolve_type(T, RT)), _, fail), ( RT = ref(_, _) ; RT = rref(_, _) ), cpp_cmp_part(A, T, Pt), cpp_cmp_place(Pt, C, P), !.
cpp_cmp_said(own(R, Op, _), C, CS, L, H, [n(in(C, L), [H|T])|Ns]) :- atomic_list_concat(['\'', CS, '\''], W), cpp_cmp_text(R, Op, W, T, Ns).
cpp_cmp_said(part(R, Op, Pt), C, _, _, H, [n(P, [H|T])|Ns]) :- cpp_cmp_place(Pt, C, P), ( Pt = member(N) -> atomic_list_concat(['member \'', N, '\''], W) ; Pt = base(B), cpp_class_bare(B, BS), atomic_list_concat(['base class \'', BS, '\''], W) ), cpp_cmp_text(R, Op, W, T, Ns).
cpp_cmp_place(member(N), C, member(C, N)).
cpp_cmp_place(base(B), C, base(C, B)).
cpp_cmp_text(none, '<=>', W, ['there is no viable three-way comparison function for ', W], []) :- !.
cpp_cmp_text(none(Ns), Op, W, T, Ns) :- !, cpp_cmp_text(none, Op, W, T, _).   % the candidates' notes too
cpp_cmp_text(none, Op, W, ['there is no viable \'operator', Op, '\' for ', W], []).
cpp_cmp_text(ambiguous, Op, W, ['implied \'', Op, '\' comparison for ', W, ' is ambiguous'], []).
cpp_cmp_text(deleted(Ns), _, W, ['it would invoke a deleted comparison function for ', W], Ns).
cpp_cmp_text(access(A, _, Op, Ns), _, W, ['it would invoke a ', A, ' \'operator', Op, '\' to compare ', W], Ns) :- sub_atom(W, 0, _, _, 'base class'), !.
cpp_cmp_text(access(A, D, Op, Ns), _, W, ['it would invoke a ', A, ' \'operator', Op, '\' member of \'', DS, '\' to compare ', W], Ns) :- cpp_class_bare(D, DS).
%% ... a use of one, a member's by its symbol and a friend's
cpp_cmp_used(Op, A, E) :- nb_getval('$cpp_in_lib', no), catch('$cpp_cmpdef'(_, _, _, _, _, _), _, fail), E = call(id(Name), _), atom(Name), '$cpp_cmpdef'(C, Op, L, Pm, _, _), cpp_cmp_symbol(C, Op, Pm, Name), !,
    ( cpp_cmp_gone(C, Op, L, _) -> cpp_src_words(cpp_arg_words(A, S)), ( cpp_cmp_notes(C, Op, L, Ns0) -> true ; Ns0 = [] ), cpp_refuse_prog(with_notes(cmp_deleted(S, Op), [n(in(C, L), ['explicitly defaulted function was implicitly deleted here'])|Ns0])) ; true ).
cpp_cmp_used(_, _, _).
cpp_cmp_symbol(C, Op, [P], Name) :- !, cpp_op_word(Op, W), cpp_params_key([P], K), atomic_list_concat([C, '.op.', W, '.', K], N), sub_atom(Name, 0, _, _, N), !.
cpp_cmp_symbol(_, Op, Pm, Name) :- cpp_free_operator(Op, Pm, F), ( Name == F -> true ; cpp_params_key(Pm, K), atomic_list_concat([F, '.', K], Name) ).
%% ... a function that one of them is, a friend's, and those of a class's friends that are there
cpp_cmp_fn_gone(function(L, _, _, operator(Op), _, _, _)) :- nb_getval('$cpp_in_lib', no), catch('$cpp_cmpdef'(C, Op, L, [_, _], _, _), _, fail), cpp_cmp_gone(C, Op, L, _).
cpp_cmp_fns_left(Fs0, Fs) :- findall(F, ( member(F, Fs0), \+ cpp_cmp_fn_gone(F) ), Fs).
%% the parts that a defaulted comparison compares, of a class that declares one with no body
cpp_note_cmp_parts(C, Bs, Ms) :- ( nb_getval('$cpp_in_lib', no), ( member(M, Ms) ; member(friend(_, Fs), Ms), member(M, Fs) ), M = method(_, _, _, operator(O), _, _, none), memberchk(O, ['==', '<=>']) -> retractall('$cpp_cmp_parts'(C, _, _)), assertz('$cpp_cmp_parts'(C, Bs, Ms)) ; true ).
%% the parts in their order, a field with whether the class gives it a default
cpp_gone_part(C, base(C, B), base(B), base([], [typedef(B)]), no) :- catch(cpp_direct_bases(C, Bs), _, fail), member(B, Bs), atom(B).
cpp_gone_part(C, base(D, V), base(V), base([], [typedef(V)]), no) :- cpp_vbase_below(C, V), cpp_vbase_holder(C, V, D).   % ... then a virtual base of a base, at its place in the class that writes it (1.6.219; [class.default.ctor]/2.7): the note was at the head of the class itself
cpp_gone_part(C, member(C, M), field(M), T, Q) :- ( cpp_class(C, cls(_, Ds, _, _, Df, _)) -> true ; ccl_tag(C, Ds), Df = [] ), is_list(Ds), member(member(T, M, _), Ds), atom(M), M \== anon, \+ sub_atom(M, 0, 1, _, '$'), ( ( memberchk(M-_, Df) ; memberchk(default_init(M, _), Ds) ) -> Q = yes ; Q = no ).
%% a virtual base that no base clause of the class itself names, which its complete object constructs, copies and destroys all the same ([special]/7), an abstract class none
cpp_vbase_below(C, V) :- \+ cpp_abstract_class(C), catch(cpp_vbases_of(C, Vs), _, fail), member(V, Vs), atom(V), catch(cpp_direct_bases(C, Bs), _, fail), \+ memberchk(V, Bs).
%% the class that writes V as its virtual base, the first in the order of clang's CXXRecordDecl::setBases, a base's own virtual bases before the base
cpp_vbase_holder(C, V, D) :- cpp_bases_written(C, Bs), member(B-K, Bs), ( catch(cpp_vbases_of(B, Vs), _, fail), memberchk(V, Vs) -> cpp_vbase_holder(B, V, D) ; K == virtual, B == V, D = C ), !.
cpp_gone_why(default, field(_), T, no, Y, none) :- catch(once(ccl_resolve_type(T, R)), _, fail), ( R = ref(_, _) ; R = rref(_, _) ), !, ir_type_aka(T, A), atomic_list_concat([' of reference type ''', A, ''' would not be initialized'], Y).
cpp_gone_why(default, field(_), T, no, Y, none) :- \+ cpp_part_class(T, _), cpp_type_const(T), !, ir_type_aka(T, A), atomic_list_concat([' of const-qualified type ''', A, ''' would not be initialized'], Y).
cpp_gone_why(copy, field(_), T, _, Y, none) :- catch(once(ccl_resolve_type(T, rref(_, _))), _, fail), !, ir_type_aka(T, A), atomic_list_concat([' is of rvalue reference type ''', A, ''''], Y).
cpp_gone_why(assign, field(_), T, _, Y, none) :- catch(once(ccl_resolve_type(T, R)), _, fail), ( R = ref(_, _) ; R = rref(_, _) ), !, ir_type_aka(T, A), atomic_list_concat([' is of reference type ''', A, ''''], Y).
cpp_gone_why(assign, field(_), T, _, Y, none) :- \+ cpp_part_class(T, _), cpp_type_const(T), !, ir_type_aka(T, A), atomic_list_concat([' is of const-qualified type ''', A, ''''], Y).
cpp_gone_why(default, Part, T, Q, Y, Next) :- ( Q == no ; Part = base(_) ), cpp_part_class(T, P), cpp_default_fault(P, F), !, ( F == none -> Y = ' has no default constructor', Next = none ; Y = ' has a deleted default constructor', ( F = deleted(_) -> Next = at(P, ctor0) ; Next = of(default, P) ) ).
cpp_gone_why(default, Part, T, Q, ' has no default constructor', none) :- ( Q == no ; Part = base(_) ), cpp_part_class(T, P), cpp_lib_default_none(P), !.   % a library class's
cpp_gone_why(copy, _, T, _, ' has a deleted copy constructor', Next) :- cpp_part_class(T, P), \+ catch(cpp_special_there(P, copy), _, fail), !, ( cpp_sdecl(P, copy_ctor, delete) -> Next = at(P, copy) ; Next = of(copy, P) ).
cpp_gone_why(copy, field(_), T, _, ' has a deleted copy constructor', of(copy, SN)) :- cpp_part_plain(T, SN, _), ( catch(once(ccl_resolve_type(T, arr(_, E))), _, fail) -> true ; E = T ), cpp_plain_uncopyable(E), !.   % a plain struct's, an array's of them (1.6.219)
cpp_gone_why(assign, _, T, _, ' has a deleted copy assignment operator', Next) :- cpp_part_class(T, P), \+ catch(cpp_assign_special(P, copy), _, fail), !, ( cpp_sdecl(P, copy_assign, delete) -> Next = at(P, assign) ; Next = of(assign, P) ).
cpp_gone_why(move, field(_), T, _, ' has a deleted move constructor', Next) :- cpp_part_class(T, P), \+ catch(cpp_special_there(P, move), _, fail), !, ( cpp_gone_line(move, P, _, _) -> Next = at(P, move) ; Next = of(move, P) ).
cpp_gone_why(move, base(_), T, _, ' has a deleted move constructor', Next) :- cpp_gone_why(move, field(x), T, no, _, Next).
cpp_gone_why(massign, field(_), T, _, Y, none) :- catch(once(ccl_resolve_type(T, R)), _, fail), ( R = ref(_, _) ; R = rref(_, _) ), !, ir_type_aka(T, A), atomic_list_concat([' is of reference type ''', A, ''''], Y).
cpp_gone_why(massign, field(_), T, _, Y, none) :- \+ cpp_part_class(T, _), cpp_type_const(T), !, ir_type_aka(T, A), atomic_list_concat([' is of const-qualified type ''', A, ''''], Y).
cpp_gone_why(massign, _, T, _, ' has a deleted move assignment operator', Next) :- cpp_part_class(T, P), \+ catch(cpp_assign_special(P, move), _, fail), !, ( cpp_gone_line(massign, P, _, _) -> Next = at(P, massign) ; Next = of(massign, P) ).
cpp_gone_why(K, _, T, _, ' has a deleted destructor', Next) :- \+ memberchk(K, [assign, massign]), cpp_part_class(T, P), cpp_dtor_fault(P, F), ( F == deleted -> Next = at(P, dtor) ; Next = of(dtor, P) ).
cpp_gone_why(default, field(_), T, no, ' has a deleted default constructor', Nx) :- cpp_part_plain(T, SN, Cls), arg(2, Cls, Ms), ( Cls = struct(_, _) -> cpp_struct_default_gone(Ms), Nx = of(default, SN) ; cpp_union_default_gone(Ms), Nx = of_union(default, SN, Ms) ).   % a plain struct's or union's
cpp_gone_why(K, field(_), T, _, ' has a deleted destructor', Nx) :- \+ memberchk(K, [assign, massign]), cpp_part_plain(T, SN, Cls), arg(2, Cls, Ms), ( Cls = struct(_, _) -> cpp_struct_dtor_gone(Ms), Nx = of(dtor, SN) ; cpp_union_dtor_gone(Ms), Nx = of_union(dtor, SN, Ms) ).
cpp_part_plain(T, SN, Cls) :- catch(cpp_object_class(T, _, _, Cls), _, fail), Cls \= class(_), arg(1, Cls, SN), atom(SN).
cpp_gone_next(none, _, []) :- !.
cpp_gone_next(of(K, P), D, Ns) :- ( cpp_gone_notes(K, P, D, Ns) -> true ; Ns = [] ).
cpp_gone_next(of_union(K, P, Ms), D, Ns) :- ( cpp_gone_notes(K, P, D, Ns0) -> Ns = Ns0 ; cpp_gone_variant(K, P, Ms, Ns0) -> Ns = Ns0 ; Ns = [] ).   % a union that a class defines, `struct H { union N { M m; } n; };' (1.6.219)
cpp_gone_next(at(P, K), _, Ns) :- ( cpp_gone_line(K, P, L, S) -> Ns = [n(in(P, L), ['''', S, ''' has been explicitly marked deleted here'])] ; Ns = [] ).
cpp_gone_line(ctor0, P, L, S) :- '$cpp_del_line'(P, '$ctor', Ps, L), cpp_arity_fits(Ps, 0), !, cpp_class_bare(P, S).
cpp_gone_line(copy, P, L, S) :- '$cpp_del_line'(P, '$ctor', [Q], L), cpp_sdecl_param(ctor, Q, P, ref), !, cpp_class_bare(P, S).
cpp_gone_line(assign, P, L, 'operator=') :- '$cpp_del_line'(P, operator('='), [Q], L), cpp_sdecl_param(assign, Q, P, ref), !.
cpp_gone_line(move, P, L, S) :- '$cpp_del_line'(P, '$ctor', [Q], L), cpp_sdecl_param(ctor, Q, P, rref), !, cpp_class_bare(P, S).
cpp_gone_line(massign, P, L, 'operator=') :- '$cpp_del_line'(P, operator('='), [Q], L), cpp_sdecl_param(assign, Q, P, rref), !.
cpp_gone_line(dtor, P, L, S) :- '$cpp_del_line'(P, '$dtor', _, L), !, cpp_class_bare(P, S0), atom_concat('~', S0, S).
cpp_del_split(Cs, K, D, Rs) :- append(A, [cand(D, _, Ps, _, _)|B], Cs), cpp_params_key(Ps, K1), K1 == K, !, append(A, B, Rs).
cpp_del_cands(K, N, C, D, Rs, As) :- partition(cpp_cand_viable(C, As), Rs, Vs, Ns), findall(n(P, [W]), member(cand(P, W, _, _, _), Vs), N1), cpp_cand_notes(call, C, Ns, As, N2), append(N1, N2, N3), cpp_del_note(K, N, [n(D, ['candidate function has been explicitly deleted'])|N3]).
%% ... another one that is deleted too, at its line or the same (1.6.219): `candidate function has been explicitly deleted' where the arguments fit it, its reason where they do not
cpp_del_worded(C, As, Cd, Cd1) :- ( cpp_cand_viable(C, As, Cd) -> Cd = cand(P, W, Ps, V, K), atom_concat(W, ' has been explicitly deleted', W1), Cd1 = cand(P, W1, Ps, V, K) ; Cd1 = Cd ).
cpp_cand_viable(C, As, Cd) :- \+ catch(cpp_cand_verdict(Cd, 1, call, C, As, _, _), _, fail).
%% a function's overloads by its name, each at its line ('$cpp_fn_at'/4, the program's file), and a class's member functions of a name
cpp_fn_notes(F, As, Ns) :- ( nb_getval('$cpp_in_lib', no), findall(cand(fn(F, L), 'candidate function', Ps, V, fn), ( cpp_fn_cand(F, L, Ps, V), \+ cpp_friend_elsewhere(F, L, Ps, As) ), Cs), Cs \== [] -> cpp_cand_notes(call, none, Cs, As, Ns) ; Ns = [] ).
%% ... a friend that its class alone declares is one where an argument is of that class ([basic.lookup.argdep]/4; 1.6.280)
cpp_friend_elsewhere(F, L, Ps, As) :- findall(C, ( catch('$cpp_friend_inst'(C, Fs), _, fail), member(function(L, _, _, F, Qs, _, _), Fs), length(Qs, N), length(Ps, N), cpp_friend_same(C, Qs, Ps) ), Cs), Cs \== [], cpp_params_key(Ps, K), \+ ( catch('$cpp_fn_at'(F, K, _, _, L2), _, fail), L2 \== L ), \+ ( member(A, As), cpp_adl_arg_class(A, C1), memberchk(C1, Cs) ).
%% ... by its parameters too, where a line declares several (1.6.296)
cpp_friend_same(C, Qs, Ps) :- catch(cpp_params_key(Ps, K), _, fail), ( catch(cpp_in_class(C, ( cpp_plain_params(Qs, Qs1), cpp_params_key(Qs1, K1) )), _, fail) -> true ; catch(cpp_params_key(Qs, K1), _, fail) ), !, K1 == K.
cpp_friend_same(_, _, _).
cpp_fn_cand(F, L, Ps, V) :- findall(K-(L0-Ps0-V0), catch('$cpp_fn_at'(F, K, Ps0, V0, L0), _, fail), Ks), ( nb_current('$cpp_line', At), integer(At), At > 0 -> true ; At = none ), member(K-(L-Ps1-V), Ks), \+ ( member(K-(L2-_-V2), Ks), V2 == V, cpp_cand_later(At, L, L2) ),   % (one with an ellipsis is another function)
    findall(P, ( nth1(I, Ps1, P1), ( P1 = param(T, N), member(K-(L3-Ps3-V3), Ks), V3 == V, L3 \== L, nth1(I, Ps3, param(_, _, D)) -> P = param(T, N, D) ; P = P1 ) ), Ps).   % ... with the default arguments that its other declarations give ([dcl.fct.default]/4; 1.6.214)
%% ... at the last of its declarations that stands before the error (1.6.214): the definition after it was named
cpp_cand_later(At, L, L2) :- integer(At), ( L > At, L2 =< At ; L =< At, L2 =< At, L2 > L ; L > At, L2 > L ), !.
cpp_cand_later(none, L, L2) :- L2 > L.
%% A MEMBER'S NOTES ARE AT ITS LAST DECLARATION BEFORE THE ERROR, its definition out of the class with that one's parameters' names (1.6.214; clang's getMostRecentDecl): `a.m()' of `void A::m(int b) { }'
%% was `single argument 'a' was not specified', 'm' declared in the class. '$cpp_out'(Class, Name, Line, Parameters) of the file's own definitions, a template's none
cpp_outs_note(Units) :- cpp_reset('$cpp_out'/4), forall(( member(unit(Is), Units), cpp_outs_in(Is, P, N, L, Ps), findall(X, ( member(X, P), atom(X) ), P1), P1 == P, append(_, Q, P), Q = [_|_], atomic_list_concat(Q, '.', C) ), ( N == ctor -> assertz('$cpp_out'(C, C, L, Ps)) ; assertz('$cpp_out'(C, N, L, Ps)) )).
cpp_outs_in(Is, P, N, L, Ps) :- member(I, Is), ( I = namespace(_, _, Js), is_list(Js) -> cpp_outs_in(Js, P, N, L, Ps) ; I = function(L, _, _, scoped(P, N), Ps, _, _) -> is_list(P) ; I = ctor_def(L, C, _, Ps, _, _) -> N = ctor, ( atom(C) -> P = [C] ; C = scoped(P0, X), append(P0, [X], P) ) ).
cpp_out_shown(C, M, L, Ps, L1, Ps1) :- nb_getval('$cpp_in_lib', no), atom(C), \+ \+ catch('$cpp_out'(C, M, _, _), _, fail), \+ catch('$ir_hfile'(C, _), _, fail), nb_current('$cpp_line', At), integer(At), length(Ps, K),
    findall(LD-Qs, ( catch('$cpp_out'(C, M, LD, Qs), _, fail), LD =< At, length(Qs, K), \+ catch(ccl_ool_params_differ(Ps, Qs, _), _, fail) ), [L1-Qs1]), cpp_out_named(Ps, Qs1, Ps1), !.
cpp_out_shown(_, _, L, Ps, L, Ps).
cpp_out_named([], [], []).
cpp_out_named([P|Ps], [Q|Qs], [R|Rs]) :- arg(2, Q, N), ( P = param(T, _) -> R = param(T, N) ; P = param(T, _, D) -> R = param(T, N, D) ; R = P ), cpp_out_named(Ps, Qs, Rs).
cpp_member_notes(C, M, As, Ns) :- nb_setval('$cpp_cand_name', M), ( catch(cpp_member_notes_(C, M, As, Ns0), E, ( nb_setval('$cpp_cand_name', none), throw(E) )) -> nb_setval('$cpp_cand_name', none), Ns = Ns0 ; nb_setval('$cpp_cand_name', none), fail ).
cpp_member_notes_(C, M, As, Ns) :- ( nb_getval('$cpp_in_lib', no), atom(C), \+ cpp_lib_class(C), findall(cand(in(C, L1), 'candidate function', Ps1, V, fn), ( cpp_class(C, cls(_, _, Ms, _, _, _)), member(method(L, _, _, M, Ps, V0, _), Ms), integer(L), L > 0, cpp_out_shown(C, M, L, Ps, L1, Ps1), ( ( V0 == true ; nonvar(V0), V0 = q(true, _) ) -> V = true ; V = false ) ), Cs), Cs \== []
    -> ( M = operator(_) -> findall(Ns1, ( member(Cd, Cs), cpp_cand_notes(call, C, [Cd], As, Ns1) ), Nss), append(Nss, Ns) ; cpp_cand_notes(call, C, Cs, As, Ns) ) ; Ns = [] ).   % (an operator's in the class's order, 1.6.214)
%% THE OVERLOADS OF A CALL THAT NONE IS BETTER THAN, IN CLANG++'S WORDS (1.6.196; [over.match.best]/2; clang's BestViableFunction and
%% CompareConversions): the error has a note of each overload that the best one does not beat, and of each that such a one does not. The
%% order is by the first argument whose conversions differ, a standard one before a user-defined, the better rank first, then the file's. A
%% constructor's words are of the site: `call to constructor of 'W' is ambiguous', a copy-initialization's `conversion from 'int' to 'W' is
%% ambiguous', a cast's `ambiguous conversion for C-style cast from 'int' to 'W''. Who is fn(Names), member(Class, Name, Qualifiers) or ctor(Class, How)
%% ... and where each of them misfits, the call has none (1.6.214): `m.k("abc")' over `k(const char (&)[2])' and `k(const char (&)[3])' was ambiguous
cpp_refuse_tied(Who, these(Ts), As) :- !, ( catch(cpp_tied_notes(Who, these(Ts), As, Ns), _, fail) -> true ; Ns = [] ), cpp_tied_word(Who, As, W0), cpp_noted(W0, Ns, W), cpp_refuse_prog(W).   % the tied ones known (1.6.214)
cpp_refuse_tied(Who, Cands, As) :- nb_getval('$cpp_in_lib', no), \+ ( member(X, Cands), \+ cpp_cand_misfits(As, X) ), cpp_untied_word(Who, As, W), !, cpp_refuse_prog(W).
cpp_refuse_tied(Who, Cands, As) :- ( nb_getval('$cpp_in_lib', no), catch(cpp_tied_notes(Who, Cands, As, Ns), _, fail) -> true ; Ns = [] ), cpp_tied_word(Who, As, W0), cpp_noted(W0, Ns, W), cpp_refuse_prog(W).
cpp_untied_word(fn([F|_]), As, W) :- cpp_fn_notes(F, As, Ns), cpp_noted(no_matching_call(F), Ns, W).
cpp_untied_word(member(C, M, Qs), As, W) :- atom(M), ( cpp_tied_static(member(C, M, Qs)) -> Obj = no ; Obj = yes ), cpp_member_none_word(C, M, As, Obj, W).
cpp_untied_word(ctor(C, _), As, W) :- cpp_ctor_notes(call, C, As, Ns), cpp_noted(no_matching_ctor(C), Ns, W).
cpp_tied_word(fn([F|_]), _, ambiguous_call(F)).
cpp_tied_word(joined(F, _), _, ambiguous_call(F)).
cpp_tied_word(member(_, operator('()'), _), _, ambiguous_object(S)) :- cpp_obj_expr_now(O), cpp_arg_words(O, S), !.
cpp_tied_word(member(_, operator(Op), _), As, ambiguous_operator(Op, Ss)) :- Op \= conv(_), cpp_obj_expr_now(O), cpp_tied_texts([O|As], Ss), !.
cpp_tied_word(member(C, M, Qs), _, W) :- ( cpp_tied_static(member(C, M, Qs)) -> W = ambiguous_call(M) ; W = ambiguous_member(M) ).   % (a static one's through an object is a member's, 1.6.219)
cpp_tied_word(ctor(C, copy), [A], ambiguous_conversion(S, CS)) :- cpp_arg_words(A, S), !, ir_type_aka(base([], [typedef(C)]), CS).
cpp_tied_word(ctor(C, _), As, ambiguous_ctor(C, S)) :- ( As = [A], cpp_arg_words(A, S) -> true ; S = none ).
cpp_tied_texts([], []).
cpp_tied_texts([A|As], [S|Ss]) :- cpp_arg_words(A, S), cpp_tied_texts(As, Ss).
cpp_tied_notes(Who, Cands, As, Ns) :- cpp_tied(Cands, As, Ts), findall(K, ( member(T, Ts), cpp_params_key(T, K) ), Ks), cpp_tied_places(Who, Ps0),
    findall(p(L, NsP, X), ( member(p(L, NsP, X), Ps0), cpp_params_key(X, K1), memberchk(K1, Ks) ), Ps1), msort(Ps1, Ps2), ( Who = ctor(C0, _), member(p(_, _, X0), Ps2), cpp_copy_or_move(C0, X0) -> Fl = yes ; Fl = no ), findall(R-NsP, ( member(p(_, NsP, X), Ps2), ( ( Fl == yes ; cpp_tied_static(Who) ) -> R = [] ; cpp_tied_ranks(X, As, R) ) ), RNs), keysort(RNs, S), findall(N, ( member(_-NsP, S), member(N, NsP) ), Ns).
cpp_tied_places(fn(Fs), Ps) :- findall(p(L, [n(fn(F, L), ['candidate function'])], X), ( member(F, Fs), cpp_fn_cand(F, L, X, _) ), Ps).
cpp_tied_places(member(C, M, _), Ps) :- cpp_class(C, cls(_, _, Ms, _, _, _)), findall(p(L1, [n(in(C, L1), ['candidate function'])], X1), ( member(method(L, _, _, M, X, _, _), Ms), integer(L), L > 0, cpp_out_shown(C, M, L, X, L1, X1) ), Ps).
cpp_tied_places(ctor(C, _), Ps) :- cpp_class(C, cls(_, _, Ms, _, _, _)), findall(p(L1, NsP, X), ( member(ctor(L, Qs, X, I, _), Ms), integer(L), L > 0, cpp_tied_ctor(C, L, Qs, X, I, L1, NsP) ), Ps).
cpp_tied_ctor(C, L, Qs, X, [init(B, _)|_], L1, [n(in(B, L1), ['candidate inherited constructor']), n(in(C, L), ['constructor from base class ''', S, ''' inherited here'])]) :- memberchk(inherited, Qs), cpp_params_key(X, K), cpp_class(B, cls(_, _, Ms, _, _, _)),
    member(ctor(L1, _, X1, _, _), Ms), integer(L1), cpp_params_key(X1, K), !, ir_type_aka(base([], [typedef(B)]), S).   % an inherited one at the base's line, with the using-declaration's
cpp_tied_ctor(C, L, _, _, _, L, [n(in(C, L), ['candidate constructor'])]).
%% ... a derived object that a constructor of the class takes by a user's conversion alone is copied by the implicit constructor (1.6.283; [over.ics.rank]/2): `A x = b;' of `struct B : A' over `A(int)' and `operator int() const' was made of the int
cpp_derived_by_conv(C, [E0]) :- nb_getval('$cpp_in_lib', no), ( E0 = move(E) -> true ; E = E0 ), cpp_class_of_type_of(E, D), D \== C, cpp_derives(D, C), cpp_class(C, cls(_, _, Ms, _, _, _)),
    \+ ( member(ctor(_, Qs, Ps, _, _), Ms), cpp_ctor_takes(Qs, Ps, 1), Ps = [P|_], cpp_param_type_of(P, T0), ccl_unref(T0, T1), catch(cpp_in_class(C, cpp_class_of_type(T1, X)), _, fail), ( X == D -> true ; cpp_derives(D, X) ) ), !.
%% THE CONSTRUCTORS THAT TAKE THE CLASS'S OWN VALUE (1.6.283; [class.copy.ctor]/1): a reference to the class and default arguments after it, `S(S &, int = 0)' beside `S(const S &)', which a non-const object took. AND A CONSTRUCTOR TEMPLATE IS
%% BETTER WHERE ITS INSTANCE BINDS THE OBJECT WITH FEWER QUALIFIERS ([over.match.best]/2.1): `template <class U> Big(U &&)' of a non-const lvalue is `Big(Big &)', better than `Big(const Big &)', the implicit one too; of a const one and of an
%% rvalue it is the plain one's equal, which wins. A template's instance that takes the class by value copies nothing (/5)
%% ... for an object that is not const the one over `A &' before the one over `const A &', whichever is declared first (1.6.284; [over.ics.rank]/3.2.6)
cpp_copy_order(E, Cands, Ds) :- nb_getval('$cpp_in_lib', no), Cands = [_, _|_], E \= move(_), cpp_arg_lvalue(E), \+ catch(cpp_obj_const(E, const), _, fail), findall(P, ( member(P, Cands), cpp_copy_unconst(P) ), Xs), Xs \== [], !, findall(P, ( member(P, Cands), \+ cpp_copy_unconst(P) ), Ys), append(Xs, Ys, Ds).
cpp_copy_order(_, Cands, Cands).
cpp_copy_unconst([P|_]) :- cpp_param_type_of(P, T0), cpp_type_or_self(T0, ref(Q, T)), \+ memberchk(const, Q), \+ cpp_type_const(T).
cpp_copy_cands(C, Ms, Cands) :- findall(Ps, ( member(ctor(_, Qs, Ps, _, _), Ms), ( cpp_copy_or_move(C, Ps) -> true ; nb_getval('$cpp_in_lib', no), Ps = [P|Rs], Rs = [_|_], \+ ( member(R, Rs), R \= param(_, _, _) ), cpp_copy_or_move(C, [P]) ), cpp_method_viable(C, Qs, Ps) ), Cands).
cpp_own_by_tmpl(C, E0) :- nb_getval('$cpp_in_lib', no), atom(C), \+ \+ catch('$cpp_mt'(C, ctor, _, _), _, fail), \+ cpp_lib_class(C), ( E0 = move(E) -> cpp_own_value(E, C, _), Cat = rvalue ; cpp_own_value(E0, C, Cat) ), cpp_class(C, cls(_, _, Ms, _, _, _)), cpp_copy_cands(C, Ms, Cands),
    ( Cands \== [] -> cpp_as_callee(C, cpp_pick(Cands, [E0], P0)) ; Cat == rvalue, cpp_implicit_rvalue_kind(C, move) -> P0 = [param(rref([], base([], [typedef(C)])), none)] ; P0 = [param(ref([], base([const], [typedef(C)])), none)] ),
    findall(TPs-Mem, ( '$cpp_mt'(C, ctor, TPs, Mem), Mem = ctor(_, Q1, _, _, _), \+ ( ( nb_current('$cpp_copy_init', C) ; nb_current('$cpp_own_init', C) ), memberchk(explicit, Q1) ) ), Ts), Ts \== [], cpp_ctor_holding(Ts, C, [E0], Hs0),
    findall(H0, ( member(H0, Hs0), \+ cpp_own_by_value(C, H0) ), Hs), Hs \== [], cpp_ics_left(Hs, [E0], Hs2), cpp_most_special_ctor(C, Hs2, H), cpp_class_cmps(C, P0, H, [E0], Rs), memberchk(worse, Rs), \+ memberchk(better, Rs), !.
cpp_own_by_value(C, h(_, _, ctor(_, _, [P0|_], _, _), B, _)) :- cpp_subst([P0], B, [P]), cpp_param_type_of(P, T), catch(cpp_in_class(C, cpp_type(T, T1)), _, fail), \+ catch(ccl_resolve_type(T1, ref(_, _)), _, fail), \+ catch(ccl_resolve_type(T1, rref(_, _)), _, fail), cpp_class_of_type(T1, C1), C1 == C.
%% (an argument as it is read, `E(vtag())', whose type is none yet, matched the template: a valid program refused)
cpp_ctor_tmpl_asked(C, Args) :- nb_getval('$cpp_in_lib', no), Args = [_|_], \+ \+ catch('$cpp_mt'(C, ctor, _, _), _, fail), \+ cpp_lib_class(C), \+ ( Args = [E], cpp_class_of_type_of(E, C) ), \+ ( member(call(id(Tn), _), Args), atom(Tn), \+ cpp_local(Tn), ( catch(cpp_class_l(Tn, _), _, fail) ; catch(ccl_tag(Tn, _), _, fail) ), \+ cpp_names_function(Tn) ).
%% ... where the best constructor template is better at an argument than the best constructor and worse at none: `S s(n, 1.f)' of `S(N, int)' beside `template <class T> S(T, double)'
cpp_ctor_set_tmpl(C, Args) :- length(Args, N), ( nb_current('$cpp_copy_init', C) -> How = copy ; How = direct ), cpp_class(C, cls(_, _, Ms, _, _, _)),
    cpp_as_callee(C, findall(Ps, ( member(ctor(_, Qs, Ps, _, _), Ms), cpp_ctor_takes(Qs, Ps, N), cpp_ctor_open(C, Qs), cpp_method_viable(C, Qs, Ps), cpp_args_fit(Ps, Args) ), Cands)), Cands \== [], cpp_as_callee(C, cpp_pick(Cands, Args, P0)),
    findall(TPs-Mem, ( '$cpp_mt'(C, ctor, TPs, Mem), Mem = ctor(_, Q1, _, _, _), \+ ( How == copy, memberchk(explicit, Q1) ) ), Ts), cpp_ctor_holding(Ts, C, Args, Hs0), ( How == copy -> findall(H0, ( member(H0, Hs0), H0 = h(_, _, ctor(_, Q9, _, _, _), B9, _), \+ cpp_explicit_under(C, Q9, B9) ), Hs) ; Hs = Hs0 ), Hs \== [],
    cpp_ics_left(Hs, Args, Hs2), cpp_most_special_ctor(C, Hs2, H), H = h(_, _, ctor(L, _, _, _, _), _, _), cpp_class_cmps(C, P0, H, Args, Rs),
    memberchk(worse, Rs), ( memberchk(better, Rs) -> cpp_class_tied(ctor(C, How), C, L, P0, H, Args) ; true ).
%% the rank of each argument's conversion, as clang sorts its notes by: 0 to 2 a standard conversion's, 3 a user-defined one
cpp_tied_ranks([P|Ps], [A|As], [R|Rs]) :- nonvar(A), A = init(Is), cpp_param_type_of(P, T), catch(once(cpp_list_rank(T, Is, K)), _, fail), ( K == 1 -> R = 0 ; K = item(X) -> cpp_tied_ranks([P], [X], [R]) ; K == 4, R = 3 ), !, cpp_tied_ranks(Ps, As, Rs).   % a braced list's (1.6.250)
cpp_tied_ranks([P|Ps], [A|As], [R|Rs]) :- !, cpp_param_type_of(P, T), ( cpp_uc_class(T, C), catch(cpp_uc_by(C, A, _), _, fail) -> R = 3 ; cpp_arg_fit(T, A, S), ( S >= 3 -> R = 0 ; S > 2 -> R = 1 ; R = 2 ) ), cpp_tied_ranks(Ps, As, Rs).   % a namespace's own type by its bare name fits nothing where the call stands: `n::f(S)' lost its note (1.6.214)
cpp_tied_ranks(_, _, []).
%% the best one and what is tied with it, with each tied one's own
cpp_tied(these(Ts), _, Ts) :- !.
cpp_tied(Cs, As, Ts) :- ( member(X, Cs), \+ ( member(Y, Cs), Y \== X, cpp_beats(Y, X, As) ) -> true ; Cs = [X|_] ), cpp_tied_from([X], Cs, As, [X], Ts).
cpp_tied_from([], _, _, Ts, Ts).
cpp_tied_from([X|Xs], Cs, As, T0, Ts) :- findall(Y, ( member(Y, Cs), \+ ( member(Z, T0), Z == Y ), \+ cpp_beats(X, Y, As) ), Ys), append(T0, Ys, T1), append(Xs, Ys, Xs1), cpp_tied_from(Xs1, Cs, As, T1, Ts).
cpp_beats(X, Y, As) :- cpp_exact_params(X, As), cpp_exact_params(Y, As), !, cpp_exact_better(X, Y, As).
cpp_beats(X, Y, As) :- cpp_arith_cmps(X, Y, As, Rs), !, \+ memberchk(worse, Rs), memberchk(better, Rs).
cpp_beats(X, Y, As) :- cpp_score(X, As, SX), cpp_score(Y, As, SY), SX > SY.
%% A CLASS'S CONSTRUCTOR IS CHOSEN AS A FUNCTION IS, OR NONE (1.6.196): `W w(3);' of `W(long)' beside `W(unsigned long)', `W(1, 2)' of `W(int, long)'
%% beside `W(long, int)', and `V v(i);' of `V(int)' beside `V(int &)' took the first declared, with no word. The program's classes alone
cpp_ctor_pick(C, How, Cands0, As, Ps) :- Cands0 = [_, _|_], nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), !, length(As, N), cpp_own_first(C, N, Cands0, Cands),
    findall(X, ( member(X0, Cands), cpp_exact_count(X0, N, own(C), X), cpp_exact_params(X, As) ), Ex), cpp_exact_keyed(Ex, [], Ks),
    (   Ks = [_, _|_], \+ ( member(_-X, Ks), forall(( member(_-Y, Ks), Y \== X ), cpp_exact_better(X, Y, As)) ) -> cpp_refuse_tied(ctor(C, How), Cands, As) ; true ),
    cpp_pick(Cands, As, Ps), cpp_params_key(Ps, K0),
    (   member(Q, Cands), cpp_params_key(Q, K1), K1 \== K0, cpp_arith_cmps(Ps, Q, As, Rs), \+ ( \+ memberchk(worse, Rs), memberchk(better, Rs) ) -> cpp_refuse_tied(ctor(C, How), Cands, As) ; true ).
cpp_ctor_pick(_, _, Cands, As, Ps) :- cpp_pick(Cands, As, Ps).
%% ... A CLASS'S OWN CONSTRUCTOR IS BETTER THAN AN INHERITED ONE WHOSE PARAMETERS HAVE THE SAME TYPES FOR THE ARGUMENTS ([over.match.best]/2.7; 1.6.214): `E e;' of `struct E : A {
%% using A::A; E(); };' over `A(int v = 5)' was `call to constructor of 'E' is ambiguous', a valid program
cpp_own_first(C, N, Cands0, Cands) :- cpp_class(C, cls(_, _, Ms, _, _, _)), member(ctor(_, Q0, _, _, _), Ms), memberchk(inherited, Q0), !, findall(X-K, ( member(X, Cands0), cpp_firsts(N, X, X1), cpp_params_key(X1, K) ), XKs),
    findall(K, ( member(X-K, XKs), \+ cpp_inherited_params(Ms, X) ), Os), findall(X, ( member(X-K, XKs), \+ ( memberchk(K, Os), cpp_inherited_params(Ms, X) ) ), Cands).
cpp_own_first(_, _, Cands, Cands).
cpp_inherited_params(Ms, X) :- member(ctor(_, Qs, Y, _, _), Ms), Y == X, !, memberchk(inherited, Qs).
cpp_firsts(0, _, []) :- !.
cpp_firsts(_, [], []) :- !.
cpp_firsts(N, [X|Xs], [X|Ys]) :- N1 is N - 1, cpp_firsts(N1, Xs, Ys).
%% ... at a cast the words are the cast's
cpp_ambig_cast(K, G) :- nb_getval('$cpp_in_lib', no), !, catch(G, error(not_lowered(W0), Wh), ( ( W0 = with_notes(ambiguous_ctor(C, S), Ns), S \== none -> W = with_notes(ambiguous_cast(K, S, C), Ns) ; W0 = with_notes(ambiguous_conversion(S, C), Ns) -> W = with_notes(ambiguous_cast(K, S, C), Ns) ; W = W0 ), throw(error(not_lowered(W), Wh)) )).
cpp_ambig_cast(_, G) :- call(G).
%% ... at a const reference's initializer the class with its qualifiers, at an argument a note of the parameter, and at an assignment of the
%% class's implicit operators the operator's words
cpp_ambig_to(T, G) :- nb_getval('$cpp_in_lib', no), !, catch(G, error(not_lowered(W0), Wh), ( ( W0 = with_notes(ambiguous_conversion(S, _), Ns) -> ir_type_aka(T, TS), W = with_notes(ambiguous_conversion(S, TS), Ns) ; W = W0 ), throw(error(not_lowered(W), Wh)) )).
cpp_ambig_to(_, G) :- call(G).
cpp_ambig_arg(Name, Ps, As, G) :- nb_getval('$cpp_in_lib', no), !, catch(G, error(not_lowered(W0), Wh), ( ( catch(cpp_ambig_param(W0, Name, Ps, As, W), _, fail) -> true ; W = W0 ), throw(error(not_lowered(W), Wh)) )).
cpp_ambig_arg(_, _, _, G) :- call(G).
cpp_ambig_param(W0, Name, Ps, As, with_notes(W0, [n(Pl, Ws)])) :- W0 = deleted_call(K, C, _), memberchk(K, [implicit_copy, ctor]), !, cpp_uncopied_param(Ps, As, C, N), cpp_callee_place(Name, Pl), ( atom(N), N \== anon, N \== none, \+ sub_atom(N, 0, 1, _, '$') -> Ws = ['passing argument to parameter ''', N, ''' here'] ; Ws = ['passing argument to parameter here'] ).   % (1.6.214, cpp_uncopied_arg/2)
cpp_ambig_param(with_notes(W0, Ns), Name, Ps, As, with_notes(W0, Ns1)) :- W0 = ambiguous_conversion(_, TS), nth0(I, As, A), nth0(I, Ps, P), \+ \+ cpp_class_of_type_of(A, _), cpp_param_type_of(P, T0), ( catch(cpp_type(T0, T), _, fail) -> true ; T = T0 ), \+ T = ref(_, _), \+ cpp_class_of_type(T, _), ir_type_aka(T, TS), !,   % a scalar parameter's (1.6.214, cpp_conv_tied/5)
    cpp_callee_place(Name, Pl), arg(2, P, N), ( atom(N), N \== anon, N \== none, \+ sub_atom(N, 0, 1, _, '$') -> Ws = ['passing argument to parameter ''', N, ''' here'] ; Ws = ['passing argument to parameter here'] ), append(Ns, [n(Pl, Ws)], Ns1).
cpp_ambig_param(with_notes(W0, Ns), Name, Ps, As, with_notes(W0, Ns1)) :- ( W0 = no_matching_ctor(C) ; W0 = no_constructor(C, _) ), nth0(I, As, A), nonvar(A), A = init(_), nth0(I, Ps, P), cpp_param_type_of(P, T0), ( catch(cpp_type(T0, T), _, fail) -> true ; T = T0 ), cpp_class_of_type(T, C1), C1 == C, !,   % ... and a list's for a class's parameter (1.6.214): `r.f({"a"})' over `f(Q)' and `Q(int)'
    cpp_callee_place(Name, Pl), arg(2, P, N), cpp_param_note(N, Ws), append(Ns, [n(Pl, Ws)], Ns1).
cpp_ambig_param(with_notes(W0, Ns), Name, Ps, As, W) :- ( W0 = ambiguous_conversion(S, _) ; W0 = ambiguous_ctor(C0, S) ), !, cpp_uc_param(Ps, As, PT, N, A), ( PT = ref(_, X) -> true ; PT = rref(_, X) -> true ; X = PT ),
    (   A = init(_) -> C0 = C0, ir_type_aka(PT, TS), W1 = ambiguous_ctor(text(TS), S) ; ir_type_aka(X, TS), W1 = ambiguous_conversion(S, TS) ),
    (   ( X == PT ; A = init(_) ), '$cpp_fn_at'(F, K, Ps0, V0, L), ( F == Name -> true ; atomic_list_concat([F, '.', K], Name) -> true ; catch(cpp_program_ita([], F, Ps0, V0, Name), _, fail) )   % a reference's says none
    ->  ( atom(N), N \== anon, N \== none, \+ sub_atom(N, 0, 1, _, '$') -> Ws = ['passing argument to parameter ''', N, ''' here'] ; Ws = ['passing argument to parameter here'] ), append(Ns, [n(fn(F, L), Ws)], Ns1) ; Ns1 = Ns ),
    W = with_notes(W1, Ns1).
cpp_ambig_param(W0, Name, _, _, with_notes(W0, [n(L, Ws)])) :- W0 = deleted_call(_, _, _), nb_current('$cpp_copied_param', N), cpp_named_fn_line(Name, L), cpp_param_note(N, Ws).
%% ... the line that declares the function of the name that a call gives, a template's its own
cpp_named_fn_line(Name, L) :- catch('$cpp_fninst'(Name, F, _, _, _, _, _), _, fail), !, catch('$cpp_tmpl'(F, _, I0), _, fail), cpp_fn_item(I0, I), arg(1, I, L), integer(L), !.
cpp_named_fn_line(Name, L) :- '$cpp_fn_at'(F, K, Ps0, V0, L), ( F == Name -> true ; atomic_list_concat([F, '.', K], Name) -> true ; catch(cpp_program_ita([], F, Ps0, V0, Name), _, fail) ), !.
cpp_named_fn_line(Name, L) :- catch(ccl_declared(Name, fn(_, [P|_], _)), _, fail), arg(1, P, ptr(_, T)), cpp_class_of_type(T, C), catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail), member(X, Ms), nonvar(X), ( X = method(L, _, _, _, _, _, _) ; X = ctor(L, _, _, _, _) ), integer(L), catch(cpp_member_mangled(C, X, Name), _, fail), !.
cpp_param_note(N, Ws) :- ( atom(N), N \== anon, N \== none, \+ sub_atom(N, 0, 1, _, '$') -> Ws = ['passing argument to parameter \'', N, '\' here'] ; Ws = ['passing argument to parameter here'] ).
cpp_uncopied_param([P|Ps], [A|As], C, N) :- ( cpp_param_type_of(P, T0), ( catch(cpp_type(T0, T), _, fail) -> true ; T = T0 ), ( cpp_class_of_type(T, C0) -> true ; cpp_plain_tag(T, C0) ), C0 == C, cpp_lvalue(A) -> arg(2, P, N) ; cpp_uncopied_param(Ps, As, C, N) ).
%% ... where the function that a call names stands: a free function's last declaration, a member function's or a constructor's in its class
cpp_callee_place(Name, fn(F, L)) :- '$cpp_fn_at'(F, K, Ps0, V0, L), ( F == Name -> true ; F = operator(Op) -> atom(K), catch(cpp_free_operator(Op, Ps0, F1), _, fail), atom(F1), ( F1 == Name -> true ; atomic_list_concat([F1, '.', K], Name) -> true ; catch('$cpp_ita'(F1, K, Name), _, fail) ) ; \+ atom(F) -> fail ; atom(K), atomic_list_concat([F, '.', K], Name) -> true ; catch(cpp_program_ita([], F, Ps0, V0, Name), _, fail) ), !.
cpp_callee_place(Name, fn(F, L)) :- catch('$cpp_fninst'(Name, F, TPs, _, _, _, _), _, fail), '$cpp_tmpl'(F, TPs, I), I = function(L, _, _, _, _, _, _), integer(L), !.   % a template's instance
cpp_callee_place(Name, fn(F, L)) :- atom_concat('_Z', R, Name), findall(F0-L0, ( '$cpp_fn_at'(F0, _, _, _, L0), atom(F0), atom_length(F0, N), atom_concat(N, F0, S), atom_concat(S, _, R) ), Fs0), sort(Fs0, [F-L]), !.   % the one function of the name, over a library's class
cpp_callee_place(Name, in(C, L)) :- atom(Name), sub_atom(Name, B, 1, _, '.'), sub_atom(Name, 0, B, _, C), \+ cpp_lib_class(C), catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail), member(M, Ms), compound(M), catch(cpp_member_mangled(C, M, Name), _, fail), arg(1, M, L), integer(L), L > 0, !.
cpp_uc_param([P|Ps], [A|As], PT, N, B) :- (   cpp_param_type_of(P, T), cpp_uc_class(T, C), cpp_class(C, _), \+ cpp_class_of_type_of(A, C), ( A = init(Is) -> findall(E, member(item(_, E), Is), Es) ; Es = [A] ),
        findall(X, ( cpp_class(C, cls(_, _, Ms, _, _, _)), member(ctor(_, _, X, _, _), Ms), length(Es, NE), cpp_arity_fits(X, NE), cpp_args_no_clash(X, Es) ), [_, _|_]) -> arg(2, P, N), PT = T, B = A ; cpp_uc_param(Ps, As, PT, N, B) ).
cpp_ambig_assign(C, A, G) :- nb_getval('$cpp_in_lib', no), \+ cpp_sdecl(C, copy_assign, _), \+ cpp_sdecl(C, move_assign, _), !, catch(G, error(not_lowered(W0), Wh), ( ( ( W0 = with_notes(ambiguous_ctor(C, S), _), S \== none ; W0 = with_notes(ambiguous_conversion(S, _), _) ), cpp_arg_words(A, AS)
        -> W = with_notes(ambiguous_operator('=', [AS, S]), [n(class(C), ['candidate function (the implicit copy assignment operator)']), n(class(C), ['candidate function (the implicit move assignment operator)'])]) ; W = W0 ), throw(error(not_lowered(W), Wh)) )).
cpp_ambig_assign(_, _, G) :- call(G).
%% ... and the refusals that carry them
cpp_refuse_nofn(F, _) :- atom(F), catch('$cpp_tmpl'(F, _, _), _, fail), \+ catch('$cpp_lib'(F), _, fail), !, cpp_refuse_prog(no_matching_call(F)).   % a set with a template: its notes are the recovery's, which knows both kinds (1.6.214, cpp_rc_cands/3)
cpp_refuse_nofn(F, As) :- findall(cand(fn(F, L), 'candidate function', Ps, V, fn), cpp_fn_cand(F, L, Ps, V), Cs), cpp_refuse_del_conv(Cs, As), cpp_fn_notes(F, As, Ns), cpp_noted(no_matching_call(F), Ns, W), cpp_refuse_prog(W).
%% ... and the constructors that take them (1.6.249): `K(3)' over `K(S &)' and `K(S)' of an `S(int)' bound the temporary to the reference
cpp_ctor_left(C, Args, Cs, Ds) :- nb_getval('$cpp_in_lib', no), atom(C), \+ cpp_lib_class(C),
    findall(Ps, ( member(Ps, Cs), \+ cpp_as_callee(C, cpp_cand_misfits(Args, Ps)) ), Ds), Ds \== [], !.
cpp_ctor_left(_, _, Cs, Cs).
%% ... of those whose count fits, the ones that take the arguments, where one does (1.6.249): `f(s)' over `f(std::nullptr_t)' and `f(...)' took the first
cpp_fit_left(C, Args, Cs, Fs0, Fs) :- nb_getval('$cpp_in_lib', no), atom(C), \+ cpp_lib_class(C), ( L = Fs0 ; L = Cs ), findall(Q-Ps, ( member(Q-Ps, L), \+ cpp_cand_misfits(Args, Ps) ), Fs), Fs \== [], !.   % (a converting constructor's too, which the fit does not know)
cpp_fit_left(_, _, _, Fs, Fs).
%% a class's members of a name, or its constructors, of which one's ellipsis takes an argument (1.6.250, cpp_ell_set/2)
cpp_ell_members(C, M, As) :- atom(M), As = [_|_], cpp_class(C, cls(_, _, Ms, _, _, _)), member(method(_, _, _, M, Ps, _, _), Ms), !, once(( member(method(_, _, _, M, Qs, _, _), Ms), Qs \== Ps ; catch('$cpp_mt'(C, M, _, _), _, fail) )).
cpp_ell_ctors(C, As) :- As = [A1|As1], \+ ( As1 == [], cpp_arg_type(A1, AT0), ccl_unref(AT0, AT), cpp_static_class(AT, D), ( D == C -> true ; cpp_derives(D, C) -> true ; catch(cpp_conv_result(D, base([], [typedef(C)]), _), _, fail) ) ), cpp_class(C, cls(_, _, Ms, _, _, _)), member(ctor(_, _, Ps, _, _), Ms), !, once(( member(ctor(_, _, Q, _, _), Ms), Q \== Ps ; catch('$cpp_mt'(C, ctor, _, _), _, fail) )).
%% the member functions of one name in the class itself, no template of it among them (cpp_lists_ranked/3's rule)
cpp_member_lists(C, M, As, V) :- cpp_class(C, cls(_, _, Ms, _, _, _)), length(As, N), \+ ( member(method(_, Q1, _, M, P1, _, _), Ms), \+ ( is_list(Q1), is_list(P1) ) ),
    findall(Qs-Ps, ( member(method(_, Qs, _, M, Ps, Va, _), Ms), ( cpp_arity_fits(Ps, N) -> true ; Va == true, cpp_arity(Ps, Min, _), N >= Min ), cpp_const_viable(Qs), cpp_method_viable(C, Qs, Ps) ), Cs), \+ ( member(_-Pe, Cs), ccl_enif_of(Pe, _) ), Cs = [Q0-_|_], \+ ( member(Q2-_, Cs), Q2 \== Q0 ),
    findall(X, ( catch('$cpp_mt'(C, M, TPs, Mem), _, fail), X = TPs-Mem ), Mts), cpp_member_holding(Mts, C, [], As, Hs), \+ ( member(h(_, _, method(_, Q3, _, _, _, _, _), _, _), Hs), Q3 \== Q0 ),
    findall(c(plain, Ps), member(_-Ps, Cs), PsL), cpp_as_callee(C, ( cpp_list_held(Hs, Ts), append(PsL, Ts, Cands), cpp_lists_pick(Cands, As, V0) )),
    ( V0 == none, Mts == [], findall(L-P, member(method(L, _, _, M, P, _, _), Ms), [L1-P1]) -> cpp_as_callee(C, cpp_one_list_word(P1, As, N1, W)), V = word(W, L1, N1) ; V = V0-Q0 ).
%% ... the one member of the name says what the argument's initialization says ([over.call]; 1.6.250): `m.l({1})' over `int l(S &)' is no overload's misfit, `non-const lvalue reference to
%% type 'S' cannot bind to an initializer list temporary' beside the parameter's note; an aggregate's list stays the older roads'
cpp_one_list_word([P|Ps], [A|As], N, W) :- cpp_param_type_of(P, T0), ( nonvar(A), A = init(Is), cpp_type_or_self(T0, T), cpp_list_rank(T, Is, K), K == bad -> arg(2, P, N), ccl_unref(T, B),
        (   T = ref(_, Y), \+ cpp_type_const(Y), cpp_list_rank(Y, Is, KY), KY \== bad -> ir_type_aka(Y, S), W = ref_list_temp(S)
        ;   cpp_class_of_type(B, C), \+ cpp_aggregate_class(C) -> findall(X, member(item(_, X), Is), Xs), cpp_ctor_notes(call, C, Xs, Ns), ir_type_aka(T, S), cpp_noted(no_matching_ctor(S), Ns, W)
        ;   \+ cpp_rec_tag(B, _), Is = [_, _|_] -> W = fault(['excess elements in scalar initializer'])
        ;   \+ cpp_rec_tag(B, _), Is = [item(_, X)], cpp_arg_misfit_word(param(B, none), X, W1) -> cpp_param_note(N, NW), W = with_notes(W1, [n(here, NW)])   % (clang says the parameter's twice)
        ;   ( cpp_class_of_type(B, C) -> cpp_class(C, cls(none, Ds, _, _, _, _)) ; ccl_members_of(B, Ds) ), length(Ds, ND), length(Is, NI), NI > ND -> W1 = fault(['excess elements in struct initializer']),
            ( T == B -> W = W1 ; ir_type_aka(T, S0), ( member(Sf, [' &', ' &&']), atom_concat(S, Sf, S0) -> true ; S = S0 ), W = with_notes(W1, [n(here, ['in initialization of temporary of type ''', S, ''' created to list-initialize this reference'])]) )
        ;   throw(cpp_list_unranked) )
    ;   cpp_one_list_word(Ps, As, N, W) ).
%% the constructors that take braced arguments, the class's copy and move among them (1.6.250; [over.match.ctor]): `K({1, 2})' over `K(T *)', `K(B &)' and `K(unsigned)', which no one takes, was the first's,
%% and `K({}, 1)' the first that its count fitted
cpp_ctor_lists(C, As, V) :- cpp_ctor_lists_(C, As, V0), cpp_ctor_own_copy(C, As, V0, V), ( ( V = best(c(copy, _)) ; V = tie(Tc), memberchk(c(copy, _), Tc) ) -> throw(cpp_list_unranked) ; true ).
%% THE CLASS'S OWN COPY OF AN ARGUMENT THAT IS NONE OF ITS OBJECTS (1.6.277; [over.match.ctor]/1, [class.copy.elision]/1): the argument reaches it by the class's own converting constructor, an ellipsis's
%% among them. Chosen, it makes no copy, as clang makes none: `F f(3)' over `F(...)' and `F(const F &)' ran both; beside a constructor of another class's value the call is ambiguous: `F f('c')' of
%% `F(const S &)' and `F(...)' took the first with no word
cpp_ctor_own_copy(C, [A], best(c(plain, Ps)), V) :- nonvar(A), A \= init(_), cpp_copy_or_move(C, Ps), catch(cpp_arg_type(A, AT), _, fail), AT \== unknown, ccl_unref(AT, AT1), \+ cpp_class_of_type(AT1, C), !, nb_setval('$cpp_no_own_copy', C), ( catch(cpp_ctor_lists_(C, [A], V1), E, ( nb_setval('$cpp_no_own_copy', none), throw(E) )) -> nb_setval('$cpp_no_own_copy', none), V = V1 ; nb_setval('$cpp_no_own_copy', none), fail ).
cpp_ctor_own_copy(C, [A], best(c(W, [P|Ps])), own([c(W, [P|Ps])])) :- nonvar(A), A \= init(_), cpp_class(C, cls(_, _, Ms, _, _, _)), \+ ( member(ctor(_, _, Q, _, _), Ms), cpp_copy_or_move(C, Q) ), cpp_set_va_ctor(C, Ms), cpp_param_type_of(P, T), catch(cpp_set_rank(T, A, 4), _, fail), !.
cpp_ctor_own_copy(_, _, V, V).
cpp_set_va_ctor(C, Ms) :- member(ctor(_, Qs, [], _, _), Ms), \+ cpp_is_explicit(C, Qs), cpp_ctor_takes(Qs, [], 1), !.
cpp_ctor_lists_(C, As, V) :- cpp_class(C, cls(_, _, Ms, _, _, _)), length(As, N), cpp_as_callee(C, findall(c(plain, Ps), ( member(ctor(_, Qs, Ps, _, _), Ms), cpp_ctor_takes(Qs, Ps, N), cpp_ctor_open(C, Qs), cpp_method_viable(C, Qs, Ps), \+ ( nb_current('$cpp_no_own_copy', C), cpp_copy_or_move(C, Ps) ) ), Cs0)), \+ ( member(c(_, Pe), Cs0), ccl_enif_of(Pe, _) ), findall(P0, member(c(_, P0), Cs0), PsL0), cpp_own_first(C, N, PsL0, PsL), findall(c(plain, P1), member(P1, PsL), Cs), ( Cs \== [] -> true ; N =:= 1 ),
    findall(X, ( catch('$cpp_mt'(C, ctor, TPs, Mem), _, fail), X = TPs-Mem ), Mts), cpp_ctor_holding(Mts, C, As, Hs), ( N =:= 1, cpp_listed_arg(As) -> cpp_list_copies(Cs, C, Cs1) ; Cs1 = Cs ),
    cpp_as_callee(C, ( cpp_list_held(Hs, Ts), append(Cs1, Ts, Cands), cpp_lists_pick(Cands, As, V) )).
%% ... that ties with another constructor (1.6.251): `F f({1})' of `F(const S &)' and an `S(int)' was the constructor's, with no word
cpp_list_copy_tied(C, Ts, As) :- cpp_class(C, cls(_, _, Ms, _, _, _)), findall(P, ( member(c(plain, P), Ts) ; member(ctor(_, _, P, _, _), Ms), cpp_copy_or_move(C, P) ), Ps), cpp_tied_notes(ctor(C, direct), these(Ps), As, Ns0),
    ( member(ctor(_, _, P1, _, _), Ms), cpp_copy_or_move(C, P1) -> Ns = Ns0 ; findall(n(class(C), ['candidate constructor (the implicit ', K, ' constructor)']), member(K, [copy, move]), Ns1), append(Ns1, Ns0, Ns) ),
    cpp_tied_word(ctor(C, direct), As, W0), cpp_noted(W0, Ns, W), cpp_refuse_prog(W).
%% ... the class's own copy and move, the implicit ones where it writes none; an object that a list makes through them is made of the list's items, no copy between ([dcl.init.general]/16.6.1):
%% `K k({1, 2})' of `K(int, int)' was `no matching constructor', a valid program refused
cpp_no_own_copy(C, G) :- ( nb_current('$cpp_no_own_copy', W) -> true ; W = none ), nb_setval('$cpp_no_own_copy', C), ( catch(G, E, ( nb_setval('$cpp_no_own_copy', W), throw(E) )) -> nb_setval('$cpp_no_own_copy', W) ; nb_setval('$cpp_no_own_copy', W), fail ).   % (a list's one list is no copy's, [over.best.ics]/4.5)
cpp_list_copy_args(C, _, _) :- nb_current('$cpp_no_own_copy', C0), C0 == C, !, fail.
cpp_list_copy_args(C, As, Vs) :- As = [A], nonvar(A), A = init(Is), is_list(Is), cpp_ics_ctor(C, As, V), !, ( V = tie(Ws) -> cpp_as_callee(C, cpp_ics_tied(ctor(C, direct), Ws, As)) ; cpp_ics_own_best(C, V) ), findall(X, member(item(_, X), Is), Vs), cpp_braced_ctor_narrow(C, Vs).   % (1.6.295)
cpp_list_copy_args(C, As, Vs) :- nb_getval('$cpp_in_lib', no), As = [A], nonvar(A), A = init(Is), is_list(Is), atom(C), \+ cpp_lib_class(C), catch(cpp_ctor_lists_(C, As, V0), _, fail), ( V0 = best(c(copy, _)) -> true ; V0 = tie(Ts), memberchk(c(copy, _), Ts), cpp_list_copy_tied(C, Ts, As) ), findall(V, member(item(_, V), Is), Vs), cpp_braced_ctor_narrow(C, Vs).
cpp_list_copies(Cs, C, [c(copy, [param(rref([], base([], [typedef(C)])), none)])|Ds]) :- findall(c(plain, P), ( member(c(_, P), Cs), \+ cpp_copy_or_move(C, P) ), Ds).
cpp_lists_tied(Who, C, Ts, As) :- ( Ts = [c(plain, Ps), c(H, _)], H \== plain -> cpp_tie_fn(H, h(_, _, function(L, _, _, _, _, _, _), _, _)), cpp_class_tied(Who, C, L, Ps, H, As) ; findall(P, member(c(_, P), Ts), Pss), cpp_refuse_tied(Who, these(Pss), As) ).
cpp_refuse_nomember(C, M, As, Obj) :- ( ( \+ \+ catch('$cpp_mt'(C, M, _, _), _, fail) -> true ; cpp_class(C, cls(_, _, Ms, _, _, _)), \+ \+ ( member(method(_, Qs, _, M, _, _, _), Ms), \+ cpp_const_viable(Qs), \+ cpp_obj_const_now(const), \+ cpp_this_misfit(Qs, _) ) ) -> Ns = [] ; cpp_member_notes(C, M, As, Ns) ), ( Obj == no -> W0 = no_matching_call(M) ; W0 = no_matching_member(M) ), cpp_noted(W0, Ns, W), cpp_refuse_prog(W).   % a static one's set named with its class, no object at hand (1.6.214)
cpp_refuse_noctor(C, As, _) :- cpp_deleted_ctor_check(C, As), fail.   % ... a deleted one that the arguments choose has its own words (1.6.214)
cpp_refuse_noctor(C, As, _) :- As = [A], nb_current('$cpp_noctor_how', copy(C, T, A1)), A1 == A, nb_getval('$cpp_in_lib', no), cpp_arg_words(A, AS), !, ir_type_aka(T, TS), cpp_ctor_notes(copy, C, [A], Ns), cpp_noted(cpp_no_conversion(initializing, AS, TS), Ns, W), cpp_refuse_stmt(W).   % a global's `= E' (1.6.196): it had a direct initialization's words, `no matching constructor for initialization of 'A''
cpp_refuse_noctor(C, As, N) :- cpp_refuse_ctor_del_conv(C, As), cpp_ctor_notes(call, C, As, Ns), cpp_noted(no_constructor(C, N), Ns, W), cpp_refuse_stmt(W).
