%% ccl_cpp_library.pl -- the library's functions and classes: the overload sets of a header's free functions, a call
%% qualified by the library's namespace, an instance's key, what the shipped library defines, a header's free
%% functions and inline variables, the lazy instances. A part of the C++ desugaring that ccl_cpp.pl loads (0.223):
%% its rules as they stood there, in their order.

%% ONE DEFINITION BESIDE A DECLARATION OF OTHER PARAMETERS IS AN OVERLOAD TOO (0.181): the name had one definition, kept
%% the plain name, and the table holds one type a name, the first declared -- `int g(const Inc &);' before `int g(const
%% char *s) { ... }' made `g("abc")' call the definition with the literal's address taken for the reference (it printed
%% 8 where clang++ prints 97), and a declared `int g(double)' gave LLVM a pointer converted to a double. The definition
%% is `g.const_char_p' now and the declaration keeps `g'. Only a SURE difference counts: another count of parameters, or
%% at one place a reference against no reference, a pointer against no pointer, or two builtin types of other
%% spellings; a name that only the tables resolve (a typedef, a class) agrees with anything, so a declaration
%% `f(size_t)' and a definition `f(unsigned long n)' stay one function, called by its one name
cpp_params_surely_differ(Ps1, Ps2) :- length(Ps1, N1), length(Ps2, N2), N1 =\= N2, !.
cpp_params_surely_differ([P|Ps], [Q|Qs]) :-
    (   cpp_param_shape(P, S1), cpp_param_shape(Q, S2), S1 \== other, S2 \== other, S1 \== S2 -> true
    ;   cpp_params_surely_differ(Ps, Qs) ).
cpp_param_shape(P, S) :- ( cpp_param_t(P, T) -> cpp_type_shape(T, S) ; S = other ).
cpp_type_shape(ref(_, _), ref) :- !.
cpp_type_shape(rref(_, _), ref) :- !.
cpp_type_shape(ptr(_, _), ptr) :- !.
cpp_type_shape(arr(_, _), ptr) :- !.
cpp_type_shape(fn(_, _, _), ptr) :- !.
cpp_type_shape(base(_, Ss), arith(C)) :- Ss = [_|_], forall(member(X, Ss), ( atom(X), cpp_builtin_word(X) )), !, cpp_canon_specs(Ss, C).
cpp_type_shape(_, other).
cpp_builtin_word(W) :- memberchk(W, [void, char, short, int, long, float, double, signed, unsigned, bool, '_Bool', wchar_t, char8_t, char16_t, char32_t, '__int128', '_Float16', nullptr_t]).
%% the overload an argument list names: one whose parameters take it EXACTLY (C++ prefers such a non-template
%% to any template), else the one whose parameters fit best (cpp_pick, the methods')
cpp_fn_exact(F, As, Ps, D) :- cpp_fn_ready(F), length(As, N),
    findall(Ps0, ( '$cpp_fn'(F, _, Ps0, _, O), \+ cpp_fn_hidden(F, O, As), \+ cpp_blk_hidden(F, Ps0), cpp_exact_count(Ps0, N, O, Ps1), \+ cpp_raw_params(Ps0), cpp_exact_params(Ps1, As) ), Cs00), cpp_seen_cands(F, As, Cs00, Cs01), cpp_enif_cands(Cs01, As, Cs), Cs = [C1|Cs1],   % ... of those the call saw (1.6.72)   % AMONG THE EXACT OVERLOADS an rvalue argument takes the `T &&' one (0.122; [over.ics.rank]/3.2.3): `f(const S &)' beside `f(S &&)' for `f(S{2})' and `f(std::move(s))' -- the first declared won
    ( cpp_exact_ranked(F, As, Cs, Ps1) -> Ps = Ps1 ; cpp_prefer_rvalue(Cs1, C1, As, Ps) ), cpp_fn_defined(F, As, Ps, D), !.
%% A PLAIN OVERLOAD'S PARAMETERS NAME NO FREE TEMPLATE PARAMETER (0.136): a template's raw signature among the noted
%% overloads of a name (`duration<_Rep, _Period> abs(duration<_Rep, _Period>)' beside `int abs(int)') is the template's
%% to deduce; resolved here, it instantiated `duration' over the free names, and ratio's arithmetic over `_Period::num'
%% made `__static_gcd' instances without end -- the chrono formatter's `std::abs(__t.tm_year + 1900)'
cpp_raw_params(Ps) :- member(P, Ps), ( P = param(T, _) ; P = param(T, _, _) ), cpp_raw_type(T), !.
%% an overload that a block's declarations of its name do not name, in the rest of that block (1.6.22, '$cpp_blkfns'):
%% the parameters' types as a call sees them, the top-level qualifiers off and an array or a function a pointer
cpp_blk_hidden(F, Ps0) :- nb_current('$cpp_blkfns', B), B \== [], memberchk(F-_, B), \+ ( member(F-Ps, B), cpp_same_params(Ps, Ps0) ).
%% ... whose default arguments are that declaration's ([dcl.fct.default]/4: a declaration in another scope has a set of its own; 1.6.196): `{ int f(int a, int b = 11); f(1); }' was `too few arguments'
cpp_blk_defaults(F, As, As1) :- nb_current('$cpp_blkfns', B), B \== [], length(As, N), member(F-Ps, B), length(Ps, M), M > N, cpp_arity_fits(Ps, N), !, cpp_defaults_of(Ps, Ds), cpp_drop(N, Ds, Rest), cpp_exprs(none, Rest, Tail), append(As, Tail, As1).
cpp_same_params([], []).
cpp_same_params([P|Ps], [Q|Qs]) :- arg(1, P, T), arg(1, Q, U), cpp_param_core(T, K), cpp_param_core(U, K1), K == K1, cpp_same_params(Ps, Qs).
cpp_param_core(T, K) :- catch(ccl_resolve_type(T, R), _, fail), !, ( R = base(_, S) -> K = base([], S) ; R = ptr(_, X) -> K = ptr([], X) ; R = arr(_, X) -> K = ptr([], X) ; R = fn(_, _, _) -> K = ptr([], R) ; K = R ).
cpp_param_core(T, T).
cpp_prefer_rvalue([], Best, _, Best).
cpp_prefer_rvalue([C|Cs], Best, As, Out) :- ( cpp_rvalue_binds(C, As, K1), cpp_rvalue_binds(Best, As, K0), K1 > K0 -> cpp_prefer_rvalue(Cs, C, As, Out) ; cpp_prefer_rvalue(Cs, Best, As, Out) ).
cpp_rvalue_binds([], [], 0).
cpp_rvalue_binds([P|Ps], [A|As], K) :- ( P = param(T, _) ; P = param(T, _, _) ), !, ( T = rref(_, _), \+ cpp_arg_lvalue(A) -> K1 = 1 ; K1 = 0 ), cpp_rvalue_binds(Ps, As, K0), K is K0 + K1.
cpp_rvalue_binds(_, _, 0).
%% OF THE PROGRAM'S OWN OVERLOADS THAT TAKE THE ARGUMENTS EXACTLY, THE BEST BY [over.ics.rank]/3.2, OR NONE (1.6.52): each
%% conversion is the identity, and one binding is better than another only where both bind references -- an rvalue
%% reference to an rvalue beside an lvalue reference (/3.2.3), and a reference to the less qualified of one type
%% (/3.2.6). `f(const int &)' declared before `f(int &)' took an `int' by the first, where clang++ takes the second; `f(int)'
%% beside `f(int &)', `f(const int &)' or `f(int &&)', and `f(S)' beside `f(const S &)', took the first declared or the
%% rvalue reference, where clang++ says `call to 'f' is ambiguous'. A key noted twice, a prototype and its definition, is
%% one function; a set whose every key the program defines is asked, the library's sets as they were
cpp_exact_ranked(F, As, Cs, Ps) :- nb_getval('$cpp_in_lib', no), cpp_exact_keyed(Cs, [], Ks), Ks = [_, _|_],
    cpp_fn_of_program(F),
    (   member(_-X, Ks), forall(( member(_-Y, Ks), Y \== X ), cpp_exact_better(X, Y, As)) -> Ps = X
    ;   findall(X1, member(_-X1, Ks), Xs), cpp_refuse_tied(fn([F]), Xs, As) ).
cpp_exact_keyed([], Ks, Ks).
cpp_exact_keyed([C|Cs], Ks0, Ks) :- cpp_params_key(C, K), ( ( memberchk(K-_, Ks0) ; member(_-C0, Ks0), length(C0, N0), length(C, N0), \+ ( nth1(I, C0, P0), nth1(I, C, P1), ccl_ool_ptype(P0, A0), ccl_ool_ptype(P1, A1), \+ catch(cpp_same_type(A0, A1), _, fail) ) ) -> Ks1 = Ks0 ;   % (by their types: `int f(my_int)' and its definition `int f(int)' are one, 1.6.214; an array's reference and a pointer are two, 1.6.219)
    append(Ks0, [K-C], Ks1) ), cpp_exact_keyed(Cs, Ks1, Ks).
%% ... an array for a reference to a pointer binds the pointer that it decays to, an rvalue ([dcl.init.ref]/5.4.4; 1.6.214): `v.push(b)' over `void push(const T &)' and `void push(T &&)', T a
%% `char *' and b a `char [4]', was ambiguous
cpp_arg_decays(R, A) :- catch(ccl_resolve_type(R, ptr(_, _)), _, fail), catch(ccl_type_of(A, T), _, fail), T \== unknown, ccl_unref(T, T1), catch(ccl_resolve_type(T1, arr(_, _)), _, fail).
cpp_exact_better(X, Y, As) :- cpp_ics_cmps(X, Y, As, Rs), \+ memberchk(worse, Rs), memberchk(better, Rs), !.
cpp_ics_cmps([P|Ps], [Q|Qs], [A|As], [R|Rs]) :- !, ( P = param(PT, _) ; P = param(PT, _, _) ), !, ( Q = param(QT, _) ; Q = param(QT, _, _) ), !,
    cpp_ics_cmp(PT, QT, A, R), cpp_ics_cmps(Ps, Qs, As, Rs).
cpp_ics_cmps(_, _, _, []).
cpp_ics_cmp(PT, QT, A, R) :- nb_getval('$cpp_in_lib', no), cpp_class_cmp(PT, QT, A, R), !.   % (before the references' own rules, which tell one type's qualifiers and categories, 1.6.254)
cpp_ics_cmp(PT, QT, A, R) :- cpp_ics_ref(PT, KP, RP), cpp_ics_ref(QT, KQ, RQ), !,
    (   KP == rref, KQ == ref, ( \+ cpp_arg_lvalue(A) -> true ; cpp_arg_decays(RP, A) ) -> R = better
    ;   KP == ref, KQ == rref, ( \+ cpp_arg_lvalue(A) -> true ; cpp_arg_decays(RQ, A) ) -> R = worse
    ;   KP == KQ, cpp_cv_quals(RP, QP), cpp_cv_quals(RQ, QQ), cpp_cv_fewer(QP, QQ) -> R = better
    ;   KP == KQ, cpp_cv_quals(RP, QP), cpp_cv_quals(RQ, QQ), cpp_cv_fewer(QQ, QP) -> R = worse
    ;   R = same ).
%% ... AN ARGUMENT OF A CLASS IS BETTER AT ITS NEARER BASE, AND A POINTER AT ANY BUT A POINTER TO void ([over.ics.rank]/4.1, /4.4; 1.6.219): `pt(1, &c)' over `template <class T,
%% class U> int pt(T, U *)' and `pt(T, void *)' called the second, which is the more specialized but converts, with no word
cpp_ics_cmp(PT, QT, A, R) :- nb_getval('$cpp_in_lib', no), cpp_ics_void(PT, VP), cpp_ics_void(QT, VQ), VP \== VQ, catch(cpp_arg_type(A, AT), _, fail), cpp_ics_void(AT, no), !, ( VQ == yes -> R = better ; R = worse ).
cpp_ics_cmp(_, _, _, same).
cpp_ics_void(T0, V) :- ccl_unref(T0, T1), cpp_type_or_self(T1, T2), catch(once(ccl_resolve_type(T2, T)), _, fail), ( T = ptr(_, E) -> true ; T = arr(_, E) ), catch(once(ccl_resolve_type(E, E1)), _, fail), ( E1 = base(_, [void]) -> V = yes ; V = no ).
cpp_ics_ref(T0, K, R) :- cpp_type_or_self(T0, T1), catch(once(ccl_resolve_type(T1, T)), _, fail),
    ( T = ref(_, R0) -> K = ref ; T = rref(_, R0) -> K = rref ), catch(once(ccl_resolve_type(R0, R)), _, fail).
cpp_cv_fewer(Q1, Q2) :- forall(member(Q, Q1), memberchk(Q, Q2)), member(Q, Q2), \+ memberchk(Q, Q1), !.
cpp_fn_best(F, As, Ps, D) :- cpp_fn_ready(F), length(As, N),
    findall(Ps0, ( '$cpp_fn'(F, _, Ps0, _, O), \+ cpp_fn_hidden(F, O, As), \+ cpp_blk_hidden(F, Ps0), cpp_fn_arity_fits(Ps0, O, N), \+ cpp_raw_params(Ps0), cpp_args_no_clash(Ps0, As) ), Cands00), cpp_seen_cands(F, As, Cands00, Cands01), cpp_enif_cands(Cands01, As, Cands0), Cands0 \== [],   % the arity alone is the last resort, never a clash (as the members' is)
    cpp_viable_cands(Cands0, As, Cands), cpp_pick(Cands, As, Ps), cpp_twin_ambiguous(F, Cands, Ps, As), cpp_rank_ambiguous(F, Cands, Ps, As), cpp_fn_defined(F, As, Ps, D).
%% ... THOSE THAT CLANG'S `enable_if' LEAVES (1.6.196; clang's Attributes in Clang, Sema's compareEnableIfAttrs): one whose
%% conditions do not hold over the arguments is none, and of two of the same parameters the one of the more conditions
cpp_enif_cands(Cs0, As, Cs) :- member(C, Cs0), ccl_enif_of(C, _), !, findall(X, ( member(X, Cs0), ( ccl_enif_of(X, Es) -> ccl_enif_holds(Es, X, As) ; true ) ), Cs1),
    findall(X-B-N, ( member(X, Cs1), cpp_enif_core(X, B, N) ), KCs), findall(X, ( member(X-B-N, KCs), \+ ( member(_-B1-N1, KCs), B1 == B, N1 > N ) ), Cs).
cpp_enif_cands(Cs, _, Cs).
%% ... of a class's members, each Qualifiers-Parameters: two of one qualification
cpp_enif_mcands(Cs0, C, As, Cs) :- member(_-P, Cs0), ccl_enif_of(P, _), !, cpp_enif_args(As, As1), cpp_as_callee(C, findall(Q-X, ( member(Q-X, Cs0), ( ccl_enif_of(X, Es) -> ccl_enif_holds(Es, X, As1) ; true ) ), Cs1)),
    findall(Q-X-B-N, ( member(Q-X, Cs1), cpp_enif_core(X, B, N) ), KCs), findall(Q-X, ( member(Q-X-B-N, KCs), \+ ( member(Q1-_-B1-N1, KCs), Q1 == Q, B1 == B, N1 > N ) ), Cs).
cpp_enif_mcands(Cs, _, _, Cs).
cpp_enif_args([], []).
cpp_enif_args([A|As], [B|Bs]) :- ( catch(cpp_const_value(A, V), _, fail), integer(V) -> B = int(V) ; B = A ), cpp_enif_args(As, Bs).
cpp_enif_core(Ps, K, N) :- cpp_params_key(Ps, K0), ( ccl_enif_of(Ps, Es) -> length(Es, N), sub_atom(K0, B, _, _, '.ei'), !, sub_atom(K0, 0, B, _, K) ; N = 0, K = K0 ).
%% ... THE DECLARATIONS THAT THE CALL SAW (1.6.72; [basic.lookup.unqual]/4, ccl_call_seen/2): where the reader kept the call at this
%% line, the overloads that only a later declaration gives, by their parameters' keys, are no candidates of it; a hidden friend,
%% which no table of the reader's holds, stays
cpp_seen_cands(F, As, Cs0, Cs) :- cpp_seen_later(F, D, Later), \+ ( D == dep, cpp_adl_reaches_own(F, As) ), !, findall(C, ( member(C, Cs0), cpp_params_key(C, K), \+ memberchk(K, Later) ), Cs).
cpp_seen_cands(_, _, Cs, Cs).
cpp_seen_later(F, Later) :- cpp_seen_later(F, call, Later).
cpp_seen_later(F, call, Later) :- atom(F), atom_concat('op.', W0, F), !, atom_concat(W1, N0, W0), atom_concat(W, '.', W1), \+ sub_atom(N0, _, _, _, '.'), cpp_word_op(W, Op), findall(K, ( '$cpp_fn'(F, K, Ps, _, _), cpp_op_unseen(Op, F, K, Ps) ), Later), Later \== [], !.
cpp_seen_later(F, D, Later) :- \+ catch('$lk_nm'(F), _, fail), nb_getval('$cpp_in_lib', no), nb_current('$ccl_call_sees', CS), CS \== [], nb_current('$cpp_line', L), ( memberchk(F-L-PsL-All, CS), D = call ; memberchk(dep(F)-L-PsL-All, CS), D = dep ),
    findall(K1, ( member(P1, PsL), catch(cpp_params_key(P1, K1), _, fail) ), Ks), findall(K2, ( member(P2, All), catch(cpp_params_key(P2, K2), _, fail), \+ memberchk(K2, Ks) ), Later), Later \== [],
    forall(member(K3, Later), ( '$cpp_fn'(F, K3, _, _, _) -> true ; '$cpp_fn'(G, K3, _, _, _), G \== F, atom(G), cpp_bare_name(G, F) )), !.   % each later key one of the name's, or of a namespace's function of the name (1.6.282)
%% ... AND AN OPERATOR THAT ONLY A LATER DECLARATION GIVES (1.6.280; [basic.lookup.unqual]/4, [basic.scope.namespace]/1): `return a < 3;' before `bool operator<(V, int)' called it, and before
%% a better one the later one, with no word. One of a namespace or of the file is seen once its item was walked; a friend that its class declares is, and in a template's instance each is
cpp_op_unseen(Op, F, K, Ps) :- nb_getval('$cpp_in_lib', no), \+ ( nb_current('$cpp_making', Ms), Ms \== [] ), catch('$cpp_op_ns'(F, K, _), _, fail), cpp_decl_key(Ps, K1, _), \+ cpp_decl_seen(d(operator(Op), K1, _, _, _)), \+ cpp_decl_seen(d(friend(Op), K1, _, _, _)), !.
cpp_op_unseen_call(Op, N, F) :- nb_getval('$cpp_in_lib', no), \+ ( nb_current('$cpp_making', Ms), Ms \== [] ),
    (   catch('$cpp_op_ns'(N, K, _), _, fail), ( F == N -> true ; atomic_list_concat([N, '.', K], F) ) -> '$cpp_fn'(N, K, Ps, _, _), cpp_op_unseen(Op, N, K, Ps)
    ;   catch('$cpp_fninst'(F, N, TPs, _, _, Ps, _), _, fail), catch('$cpp_op_ns'(tmpl(N), L-Ps, _), _, fail), '$cpp_tmpl'(N, TPs, _), \+ cpp_decl_seen(d(tmpl(L), _, _, _, _)) ), !.
cpp_enif_left(F) :- nb_getval('$cpp_in_lib', no), '$cpp_fn'(F, _, Ps, _, _), ccl_enif_of(Ps, _), !.
cpp_seen_left(F) :- nb_getval('$cpp_in_lib', no), nb_current('$ccl_call_sees', CS), CS \== [], nb_current('$cpp_line', L), memberchk(F-L-_-_, CS), !.   % ... where none that it saw takes the arguments: `no matching function'
%% TWO OF THE PROGRAM'S OVERLOADS WHOSE PARAMETERS DIFFER ONLY BY A VALUE AND A CONST LVALUE REFERENCE OF ONE TYPE RANK ALIKE
%% (1.6.56; [over.ics.rank]/3.2.3 and /3.2.6 compare two reference bindings alone, and a reference bound to a temporary of
%% the converted value is the conversion's rank, [over.ics.ref]/2): `f(i)' of `f(long)' beside `f(const long &)' over an
%% `int i' took the first declared, where clang++ says `call to 'f' is ambiguous'. Asked where the best one has such a twin
%% of its score; each overload of the name the program's, the program's code alone
cpp_twin_ambiguous(F, Cands, Ps, As) :- nb_getval('$cpp_in_lib', no), cpp_fn_of_program(F),
    cpp_params_key(Ps, K0), member(Q, Cands), cpp_params_key(Q, K1), K1 \== K0, \+ cpp_same_params(Ps, Q), cpp_twins_alike(Ps, Q),   % one declared again through a typedef is one function (1.6.214): `int mine(size_t n);' beside `int mine(unsigned long n) { ... }'
    cpp_score(Q, As, S1), cpp_score(Ps, As, S0), S1 =:= S0, !, cpp_refuse_tied(fn([F]), Cands, As).
cpp_twin_ambiguous(_, _, _, _).
%% ... each overload of the name the program's, one that it only declares too (1.6.214): `int f(long); int f(unsigned long);' and `f(3)' took the first
cpp_fn_of_program(F) :- forall('$cpp_fn'(F, K, _, _, O), ( O = own(_) ; O = decl(_, _), once('$cpp_fn_at'(F, K, _, _, _)), \+ '$cpp_hdr_decl'(F, K) )).
%% ... parameter by parameter of one core, a value's, a `const T &''s, or a value's beside a `T &&' ([over.ics.rank]/3.2.3 orders two references alone; 1.6.247): `f('c')' over
%% `f(int &&)' and `f(int)' took the first
cpp_twins_alike([], []).
cpp_twins_alike([P|Ps], [Q|Qs]) :- cpp_twin_core(P, Q, T, U), ( cpp_twin_core(T, K) -> true ; K = none ), ( cpp_twin_core(U, K1) -> true ; K1 = none ),
    ( K \== none, K1 == K -> true ; K == none, cpp_twin_rv(T, U, K1) -> true ; K1 == none, cpp_twin_rv(U, T, K) ), cpp_twins_alike(Ps, Qs).
%% a parameter's core and how it takes it: a value, a `const T &', a `T &&'
cpp_core_kind(T0, W, K) :- cpp_type_or_self(T0, T), catch(once(ccl_resolve_type(T, R)), _, fail), ( R = rref(_, X) -> W = rv, cpp_param_core(X, K) ; cpp_twin_core(T0, K), ( R = ref(_, _) -> W = cr ; W = val ) ).
cpp_twin_core(P, Q, T, U) :- ( P = param(T, _) ; P = param(T, _, _) ), !, ( Q = param(U, _) ; Q = param(U, _, _) ), !.
cpp_twin_rv(T0, U, K) :- K \== none, cpp_type_or_self(T0, T), catch(once(ccl_resolve_type(T, rref(_, X0))), _, fail), cpp_type_or_self(U, U1), catch(once(ccl_resolve_type(U1, R)), _, fail), R \= ref(_, _), cpp_param_core(X0, K2), K2 == K.
cpp_twin_cores([], []).
cpp_twin_cores([P|Ps], [K|Ks]) :- ( P = param(T, _) ; P = param(T, _, _) ), !, cpp_twin_core(T, K), cpp_twin_cores(Ps, Ks).
cpp_twin_core(T0, K) :- cpp_type_or_self(T0, T), catch(once(ccl_resolve_type(T, R)), _, fail),   % a class's own typedef that hides a file's of the name: `typedef int N; struct A { typedef long N; int a(N); int a(int); }' called a(1L) was `ambiguous' (1.6.214)
    (   R = ref(_, X0) -> catch(once(ccl_resolve_type(X0, X)), _, fail), ( X = arr(B, _) -> ( catch(ccl_const_eval(B, BV), _, fail) -> true ; BV = none ), cpp_param_core(X, K0), K = array(BV, K0) ; cpp_cv_quals(X, Qs), Qs == [const], cpp_param_core(X, K) )
    ;   R \= rref(_, _), cpp_param_core(R, K) ).
%% ... AND TWO WHOSE ARITHMETIC CONVERSIONS OF AN ARGUMENT ARE OF ONE RANK, OR EACH BETTER AT ANOTHER ARGUMENT, RANK ALIKE TOO
%% (1.6.61; [over.match.best]/2, [over.ics.rank]/4: an integral, a floating, a floating-integral and a boolean conversion are
%% of one rank, which a promotion is better than): `f(3)' of `f(long)' beside `f(unsigned long)', of `f(float)' beside
%% `f(double)' and of `f(bool)' beside `f(long)', `f(3.5)' of `f(float)' beside `f(long)', and `f(3, 4)' of `f(long, int)'
%% beside `f(int, long)', took the first declared or the higher sum, where clang++ says `call to 'f' is ambiguous'. Asked of
%% the best one and each other candidate whose arguments are each of one core type in both, by value or by a const lvalue
%% reference, or arithmetic in both over an arithmetic argument; the best one is to be better at one and worse at none.
%% Each overload of the name the program's, the program's code alone
%% the sum of the fits is no ranking: where another is better at an argument and worse at none, it is the best (1.6.248): `f(c)' over `f(long)' and `f(int)' of a class with an
%% `operator bool()' took the first, and was `ambiguous' since the ranks were asked
cpp_rank_ambiguous(F, Cands, Ps, As) :- nb_getval('$cpp_in_lib', no), cpp_fn_of_program(F), cpp_params_key(Ps, K0),
    member(Q, Cands), cpp_params_key(Q, K1), K1 \== K0, \+ cpp_same_params(Ps, Q), cpp_arith_cmps(Ps, Q, As, Rs), \+ ( \+ memberchk(worse, Rs), memberchk(better, Rs) ), !,
    cpp_refuse_tied(fn([F]), Cands, As).
cpp_rank_ambiguous(_, _, _, _).
cpp_arith_cmps(_, _, [], []) :- !.
cpp_arith_cmps([P|Ps], [Q|Qs], [A|As], [R|Rs]) :- ( P = param(PT, _) ; P = param(PT, _, _) ), !, ( Q = param(QT, _) ; Q = param(QT, _, _) ), !,
    (   cpp_class_cmp(PT, QT, A, R0) -> R = R0
    ;   cpp_user_convs(PT, QT, A) -> R = same
    ;   cpp_std_over_user(PT, QT, A) -> R = better
    ;   cpp_std_over_user(QT, PT, A) -> R = worse
    ;   cpp_twin_core(PT, KP), cpp_twin_core(QT, KQ), KP == KQ -> R = same
    ;   cpp_core_kind(PT, WP, KP1), cpp_core_kind(QT, WQ, KQ1), KP1 == KQ1 -> ( WP == rv, WQ == cr -> R = better ; WP == cr, WQ == rv -> R = worse ; R = same )
    ;   cpp_null_constant(A), cpp_null_rank(PT, A, SP), cpp_null_rank(QT, A, SQ), \+ ( ccl_is_arith(KP), ccl_is_arith(KQ) ) -> ( SP > SQ -> R = better ; SP < SQ -> R = worse ; R = same )
    ;   cpp_core_kind(PT, _, KP), cpp_core_kind(QT, _, KQ), ccl_is_arith(KP), ccl_is_arith(KQ), cpp_arith_arg(A, A1), cpp_arg_fit(PT, A1, SP), cpp_arg_fit(QT, A1, SQ), SP > 0, SQ > 0
    ->  ( SP > SQ -> R = better ; SP < SQ -> R = worse ; R = same ) ),
    cpp_arith_cmps(Ps, Qs, As, Rs).
%% ... AN ARGUMENT OF A CLASS FOR TWO OF ITS BASES, OR FOR ITSELF AND A BASE, IS BETTER AT THE NEARER ([over.ics.rank]/4.4; 1.6.214), by value, by a reference and by a
%% pointer, a pointer to void the last: `adv(r, 1)' of `adv(in_t, int)' beside `adv(fw_t, long)' over an object of a class derived from fw_t, itself derived from in_t,
%% took the nearer base's, where clang++ says `call to 'adv' is ambiguous'. Two bases of which neither is the other's rank alike,
%% and the class itself or a base is better than a class that a constructor or a conversion function gives (/2.2)
cpp_class_cmp(PT, QT, A, R) :- cpp_ics_class(PT, W, CP), cpp_ics_class(QT, W, CQ), CP \== CQ, catch(cpp_arg_type(A, AT), _, fail), cpp_ics_class(AT, W, D),
    ( cpp_ics_std(D, CP) -> ( cpp_ics_std(D, CQ) -> ( cpp_ics_nearer(CP, CQ) -> R = better ; cpp_ics_nearer(CQ, CP) -> R = worse ; R = same ) ; cpp_uc_by(CQ, A, _), R = better ) ; cpp_ics_std(D, CQ), cpp_uc_by(CP, A, _), R = worse ).
%% a class by value or by a reference, `val', and one that a pointer names, `ptr'
cpp_ics_class(T0, W, C) :- ccl_unref(T0, T1), cpp_type_or_self(T1, T2), catch(once(ccl_resolve_type(T2, T)), _, fail),
    ( T = ptr(_, B) -> W = ptr, catch(once(ccl_resolve_type(B, B1)), _, fail), ( B1 = base(_, [void]) -> C = void ; catch(cpp_set_class(B, C), _, fail) ) ; W = val, catch(cpp_set_class(T1, C), _, fail) ).
cpp_ics_std(D, C) :- ( C == D ; C == void ; cpp_derives(D, C) ), !.
cpp_ics_nearer(C1, C2) :- ( C2 == void ; cpp_derives(C1, C2) ), !.
%% ... A NULL POINTER CONSTANT'S CONVERSION TO A POINTER IS OF THE RANK OF AN INTEGER'S CONVERSIONS ([over.ics.scs], [conv.ptr]/1; 1.6.214): `f(0)' of `f(long)' beside
%% `f(char *)', of two pointers' and `f(NULL)' of `f(int)' beside `f(char *)' took the first declared, where clang++ says `call to 'f' is ambiguous'
cpp_null_rank(T0, A, S) :- cpp_type_or_self(T0, T1), catch(once(ccl_resolve_type(T1, T2)), _, fail), ( T2 = ref(_, X) -> cpp_type_const(X), catch(once(ccl_resolve_type(X, T)), _, fail) ; T = T2 ),
    ( ( T = ptr(_, _) ; T = memptr(_, _, _) ) -> S = 2 ; ccl_is_arith(T), A \== nullptr, cpp_arg_fit(T, A, S), S > 0 ).
%% ... AND TWO USER-DEFINED CONVERSIONS BY TWO FUNCTIONS, EACH TO A CLASS OF ITS OWN, ARE OF ONE RANK (1.6.196; [over.ics.rank]/3.3):
%% `f(3)' of `f(X)' beside `f(Y)' over `X(int)' and `Y(int)', an inherited constructor's class among them, took the first declared, where clang++
%% says `call to 'f' is ambiguous'. The argument is of neither class nor of one derived from it, which a standard conversion takes
cpp_user_convs(PT, QT, A) :- cpp_uc_class(PT, CP), cpp_uc_class(QT, CQ), CP \== CQ, cpp_uc_by(CP, A, B1), cpp_uc_by(CQ, A, B2), B1 \== B2.
%% ... and a class argument whose conversion functions give a scalar parameter's type, beside another of them or a class's constructor (1.6.214): `f(d)' of `f(long)' beside
%% `f(B)' over `operator int()' and `B(const A &)', and of `f(int)' beside `f(const char *)' over a conversion function to each, took one with no word
cpp_user_convs(PT, QT, A) :- \+ cpp_uc_own(PT, A), \+ cpp_uc_own(QT, A), cpp_uc_any(PT, A, B1), cpp_uc_any(QT, A, B2), B1 \== B2.
cpp_uc_own(T, A) :- cpp_ics_class(T, val, C), catch(cpp_class_of_type_of(A, D), _, fail), atom(D), cpp_ics_std(D, C), !.   % the argument's own class or a base of it, which no function converts it to
cpp_uc_any(T, A, By) :- ( cpp_uc_class(T, C) -> cpp_uc_by(C, A, By) ; A \= init(_), catch(cpp_class_of_type_of(A, D), _, fail), atom(D), \+ cpp_lib_class(D), cpp_type_or_self(T, T1), \+ T1 = ref([], _), ccl_unref(T1, T2), catch(ccl_resolve_type(T2, RT), _, fail),
    catch(cpp_conv_member(implicit, D, RT, CT, _), _, fail), By = conv(CT) ).
cpp_std_over_user(PT, QT, A) :- cpp_uc_class(QT, CQ), cpp_twin_core(PT, KP), ccl_is_arith(KP), cpp_uc_by(CQ, A, _), catch(cpp_arg_type(A, AT0), _, fail), ccl_unref(AT0, AT), ccl_is_arith(AT), cpp_arg_fit(PT, A, S), S > 0.   % ... and a standard conversion is better than one (/2.2)
cpp_uc_class(T0, C) :- catch(( cpp_type_or_self(T0, T1), once(ccl_resolve_type(T1, T)) ), _, fail), ( T = ref(_, X) -> cpp_type_const(X) ; T = rref(_, X) -> true ; X = T1 ), cpp_class_of_type(X, C), atom(C).
%% the function that converts the argument to the class: a constructor of the class that is not explicit, or the argument's conversion function
cpp_uc_by(C, A, By) :- ( A = init([item([], X)]) -> X \= init(_), \+ cpp_aggregate_class(C) ; A \= init(_), X = A ), catch(cpp_arg_type(X, XT0), _, fail), XT0 \== unknown, ccl_unref(XT0, XT),
    ( catch(cpp_class_of_type(XT, D), _, fail) -> true ; D = none ),
    (   D \== none, catch(cpp_conv_result(D, base([], [typedef(C)]), R), _, fail) -> By = conv(R)
    ;   ( cpp_lib_class(C) -> cpp_uc_text(C, XT) ; cpp_converting_ctor(C, X), \+ cpp_ctor_none(copy, C, [X]) ), By = ctor(C) ).
%% ... the library's classes that are asked, a string and a string's view of a character pointer, of char alone: a wide one's made `std::stoi("1")' ambiguous, a valid call (1.6.218)
cpp_uc_text(C, XT) :- '$cpp_inst'(C, inst(K, [CT|_])), memberchk(K, [basic_string, basic_string_view]), catch(ccl_resolve_type(CT, base(_, K)), _, fail), catch(ccl_resolve_type(XT, R), _, fail), ( R = ptr(_, B) ; R = arr(_, B) ), catch(ccl_resolve_type(B, base(_, K1)), _, fail), K1 == K, !.   % by the characters of both (1.6.218): `std::stoi(L"56")' took the narrow overload, 5
%% an arithmetic argument, or A CLASS'S OF ONE CONVERSION FUNCTION TO AN ARITHMETIC TYPE as that type (1.6.69; [over.ics.rank]/3.3:
%% two user-defined conversions of one function rank by their second standard conversions): `f(c)' of `f(long)' beside `f(unsigned
%% long)' over a class with `operator int()' took the first declared, where clang++ says `call to 'f' is ambiguous'
cpp_arith_arg(A, A1) :- catch(cpp_arg_type(A, AT0), _, fail), ccl_unref(AT0, AT),
    (   ccl_is_arith(AT) -> A1 = A
    ;   catch(cpp_class_of_type(AT, C), _, fail), atom(C), findall(CT, ( catch(cpp_class_method(C, operator(conv(CT)), _, _, _, _), _, fail), catch(ccl_is_arith(CT), _, fail) ), CTs),
        sort(CTs, [CT]), A1 = cast(CT, A) ).
%% A CANDIDATE THAT AN ARGUMENT MISFITS IS NO CANDIDATE (1.6.53; [over.match.viable]/3): its fit of 0 tied with an
%% ellipsis's, whose extra arguments score 0, and the first declared won -- `f(a)' of `f(double &)' beside `f(...)' over an
%% `int a', `f(0)' of `f(int &)' beside it, where clang++ takes the ellipsis. The misfits are cpp_no_overload_fits/2's,
%% which a call refuses where every candidate misfits; where each does, the set is as it was, for that rule. The program's
%% code alone
cpp_viable_cands(Cs, As, Vs) :- ( nb_getval('$cpp_in_lib', no), exclude(cpp_cand_misfits(As), Cs, Vs0), Vs0 \== [] -> Vs = Vs0 ; Vs = Cs ).
%% ... AND AN ELLIPSIS IS THE WORST OF ALL ([over.best.ics]/3.3 [over.ics.rank]/2; 1.6.247): `f(1)' over `f(...)' and `f(C)' of a `C(int)' took the ellipsis where it was declared
%% first, each score 0; one whose ellipsis takes an argument goes out where another, of its own parameters before, takes the rest by a class's conversion
cpp_cand_misfits(As, Ps) :- nb_getval('$cpp_in_lib', no), cpp_ics_misfit(As, Ps, B), !, B == yes.   % (1.6.295)
cpp_cand_misfits(As, Ps) :- catch(cpp_int_ptr_misfit(Ps, As), _, fail).
cpp_cand_misfits(As, Ps) :- nb_getval('$cpp_in_lib', no), catch(cpp_cand_bad(Ps, As, 1, call, none, fn, _, _), _, fail), !.   % ... by the candidates' notes' test (1.6.247): `f(s)' over an lvalue s took `f(S &&)' beside `template <class T> int f(T &&)' and beside `f(...)', with no word
%% A CALL QUALIFIED BY THE LIBRARY'S NAMESPACE FINDS NONE OF THE PROGRAM'S OWN FUNCTIONS OF THE NAME (0.221; [namespace.qual]/2):
%% the program's global names keep the bare name beside the library's, one overload set (cpp_lib_quals/4 keys its named
%% namespaces' alone), so `std::max(2, 3)' beside the program's `int max(int, int)' called it, 5 for clang's 3, and the
%% qualified `std::swap(a, b)' the program's `swap(S &, S &)'. The qualified call marks its name and the depth it is chosen
%% at (cpp_lib_qualified/3, `'$cpp_libq''), and the program's own overloads of the name are no candidates there -- not in
%% the bodies it instantiates, where argument-dependent lookup can find them -- unless the program declares the name in
%% namespace std itself
cpp_fn_hidden(F, own(_)) :- nb_current('$cpp_libq', F-D), nb_getval('$cpp_depth', D), \+ catch('$cpp_own_ns'(F, [std|_]), _, fail).
%% TWO-PHASE LOOKUP (0.233; [temp.dep.candidate], [basic.lookup.argdep]): a call in a LIBRARY function's body -- libc++'s
%% unqualified `swap(*__a, *__b)' in `iter_swap' -- finds the program's own functions of the bare name only by
%% argument-dependent lookup, where an argument has a class of the function's own namespace among its associated classes
%% (cpp_adl_reaches_own/2): the program's global `swap(int &, int &)' took the library's two ints, where clang++'s `iter_swap'
%% and `reverse' leave it uncalled and its `swap(G &, G &)' is found for G (`twophase.cpp'). A keyed name (`ns.swap') is
%% one argument-dependent lookup or a qualifier found (cpp_call_adl/4), never ordinary lookup's
cpp_fn_hidden(F, O, _) :- cpp_fn_hidden(F, O), !.
cpp_fn_hidden(F, own(_), As) :- nb_current('$cpp_in_lib', yes), \+ sub_atom(F, _, _, _, '.'), \+ catch('$cpp_own_ns'(F, [std|_]), _, fail),
    \+ cpp_adl_reaches_own(F, As).
%% an ELLIPSIS takes any number past the named parameters: `__libcpp_verbose_abort(const char *, ...)' is
%% called with a format and its arguments, and the plain arity test found no candidate for those calls
cpp_fn_arity_fits(Ps, O, N) :- cpp_fn_variadic(O), !, cpp_required(Ps, Min), N >= Min.
cpp_fn_arity_fits(Ps, _, N) :- cpp_arity_fits(Ps, N).
cpp_fn_variadic(decl(_, true)).
cpp_fn_variadic(own(true)).
cpp_fn_variadic(lazy(function(_, _, _, _, _, true, _))).
cpp_fn_ready(F) :- atom(F), cpp_hdr_join(F), '$cpp_fn'(F, _, _, _, _), !.   % the header's overloads of the name join the program's (cpp_hdr_join)   % a LIBRARY header's functions of the name, registered on the first ask: `std::__throw_length_error'
%% is defined inline in the header and emitted where it is called, so the name must be loaded here. A load that
%% REFUSES throws through (it marks the name loaded before it registers it, so a refusal swallowed here would
%% leave the name marked and its templates unregistered ever after -- std::swap linked to nothing for a turn).
%% ... AND THE LIBRARY'S FUNCTION BESIDE THE PROGRAM'S OF THE SAME PARAMETERS, WHERE THE PROGRAM'S IS NO CANDIDATE (1.6.218; [namespace.qual]/2, cpp_fn_hidden/3): the program's
%% `std::string to_string(int x) { return "<" + std::to_string(x) + ">"; }' called itself without end, with no word, the two being one key of one set. A function that the library
%% only declares is called by its own symbol (D no), and one that a header defines is made under a name of its own (D twin, cpp_fn_name/4)
cpp_fn_defined(F, As, Ps, D) :- cpp_params_key(Ps, K), '$cpp_fn'(F, K, _, _, own(_)), cpp_fn_hidden(F, own(false), As), !, ( '$cpp_fn'(F, K, _, yes, lazy(_)) -> D = twin ; D = no ).
cpp_fn_defined(F, _, Ps, D) :- cpp_fn_defined(F, Ps, D).
cpp_fn_defined(F, Ps, D) :- ( '$cpp_fn'(F, _, Ps, yes, _) -> D = yes ; cpp_fn_own_def_of(F, Ps) -> D = yes ; D = no ).
cpp_fn_twin_name(F, Ps, Name) :- atom(F), cpp_params_key(Ps, K), '$cpp_fn'(F, K, _, _, own(_)), \+ cpp_c_name(F), '$cpp_fn'(F, K, _, yes, lazy(function(_, _, _, _, _, V, _))), cpp_hdr_ns(F, Path), Path = [_|_], once(catch(cpp_resolved_params(Ps, Ps1), _, fail)), cpp_ita_function(Path, [], F, [], Ps1, V, Name), !.
%% A PROTOTYPE OF THE PROGRAM'S OWN IS ITS DEFINITION'S FUNCTION, by the parameters' key (1.6.38): `int g(int);' and `int
%% g(double);' before `main', defined after it, `g(4)' named the bare `g' -- the call took the prototype's parameters, which
%% name nothing, and no definition has them whole --, where the definitions were `g.int' and `g.double', a link error
cpp_fn_own_def_of(F, Ps) :- cpp_params_key(Ps, K), '$cpp_fn'(F, K, _, yes, own(_)), !.
%% ... AND OF THE PROGRAM'S OVERLOADS ONE WHOSE ARGUMENTS PAST THE CALL'S ARE ALL DEFAULTS (1.6.56; [over.match.viable]/2.3: a
%% default takes no part in the ranking): `f(a)' of `f(int x, int y = 0)' beside `f(int &)' took the reference, where clang++
%% says `call to 'f' is ambiguous'. Its first parameters, one an argument, are asked; the library's sets as they were
cpp_exact_count(Ps, N, _, Ps) :- length(Ps, N), !.
cpp_exact_count(Ps, N, own(_), Ps1) :- nb_getval('$cpp_in_lib', no), length(Ps1, N), append(Ps1, Rest, Ps), Rest \== [], forall(member(R, Rest), R = param(_, _, _)).
cpp_exact_params([], []).
cpp_exact_params([P|Ps], [A|As]) :- ( P = param(T, _) ; P = param(T, _, _) ), cpp_arg_exact(T, A), cpp_exact_params(Ps, As).
cpp_arg_exact(PT, A) :- cpp_fn_template_ref(A, F), !, cpp_fn_target(PT, FnT), cpp_target_deduces(F, FnT).   % a template's name the target deduces is exact
cpp_arg_exact(PT, A) :- ccl_type_of(A, AT), ccl_resolve_type(AT, fn(R2, Ps2, V2)), !, ccl_unref(PT, PT1), ccl_resolve_type(PT1, ptr(_, PF)), ccl_resolve_type(PF, fn(R1, Ps1, V1)), cpp_fn_types_agree(fn(R1, Ps1, V1), fn(R2, Ps2, V2)).   % a function DECAYS to the pointer: `std::hex' is exact for `ios_base &(*)(ios_base &)'
cpp_arg_exact(PT0, A) :- cpp_ref_array_arg(PT0, A, V), !, V \== misfit, \+ cpp_category_mismatch(PT0, A).   % a reference to an array (1.6.214)
cpp_arg_exact(PT0, A) :- nb_getval('$cpp_in_lib', no), cpp_exact_type(A, AT), AT \== unknown, PT0 \= ref(_, _), PT0 \= rref(_, _), ccl_unref(AT, AT0), ccl_resolve_type(AT0, arr(_, E)), !,   % an array is the pointer to its first element, an exact match ([conv.array], [over.ics.scs]; 1.6.196): `f(char *)' for a char array beside `f(const char *)'
    cpp_type_or_self(PT0, PT), ccl_resolve_type(PT, ptr(_, P)), ccl_resolve_type(P, RP), ccl_resolve_type(E, RE), cpp_type_key(RP, KP), cpp_type_key(RE, KE), KP == KE, cpp_pointee_quals(RP, QP), cpp_pointee_quals(RE, QE), findall(X, ( member(X, [const, volatile]), memberchk(X, QP) ), Xs), findall(X, ( member(X, [const, volatile]), memberchk(X, QE) ), Xs).
cpp_arg_exact(PT0, A) :- cpp_exact_type(A, AT), AT \== unknown,
    cpp_type_or_self(PT0, PT),                                                              % the parameter as WRITTEN, resolved: a program's `operator<<(std::ostream &, const P &)' is noted raw, and `std::ostream' is nothing to the inference
    ccl_unref(PT, PT1), ccl_unref(AT, AT1), ccl_resolve_type(PT1, R1), ccl_resolve_type(AT1, R20), cpp_arr_decay(R1, R20, R2),
    cpp_bare_type(R1, B1), cpp_bare_type(R2, B2), ( B1 == B2 -> true ; cpp_memptr_key_same(B1, B2) -> true ; cpp_ptr_top_same(R1, R2) ),
    \+ cpp_category_mismatch(PT, A),                                                          % an rvalue reference takes no lvalue ([dcl.init.ref]/5; 0.122)
    \+ cpp_lref_drops_cv(PT, R1, R2, A).                                                      % ... and a non-const one no object of more qualifiers, a const object's member among them (1.6.51)
cpp_exact_type(A, T) :- ( nb_getval('$cpp_in_lib', no), cpp_const_place_type(A, T0) -> T = T0 ; ccl_type_of(A, T) ).
%% A REFERENCE TO AN ARRAY TAKES AN ARRAY OF ITS BOUND AND ELEMENT, EXACTLY, AND NOTHING ELSE (1.6.214; [dcl.init.ref]/4, [conv.array]): `c(const int (&)[3])' beside `c(const int
%% (&)[4])' was `call to 'c' is ambiguous', a valid program, and `cr("abc")' over `cr(const char (&)[4])' and `cr(const char *)' called the second with no word, where
%% clang++ finds the two exact. The program's code alone; an argument whose type is not known, and a class's, are not told
cpp_ref_array_arg(PT0, A, V) :- nb_getval('$cpp_in_lib', no), ( PT0 = ref(_, X) ; PT0 = rref(_, X) ), cpp_type_or_self(X, X1), catch(ccl_resolve_type(X1, arr(B, E)), _, fail), !,
    ( cpp_string_literal(A, AT) -> true ; catch(cpp_exact_type(A, AT0), _, fail), AT0 \== unknown, cpp_unref_all(AT0, AT) ), \+ cpp_class_of_type(AT, _),
    (   catch(ccl_resolve_type(AT, arr(B2, E2)), _, fail), ( B == none -> true ; catch(( ccl_const_eval(B, K), ccl_const_eval(B2, K2) ), _, fail) -> K == K2 ; true ),
        ccl_resolve_type(E, RE), ccl_resolve_type(E2, RE2), cpp_strip_quals(RE, Q, RE0), cpp_strip_quals(RE2, Q2, RE20), cpp_type_key(RE0, KE), cpp_type_key(RE20, KE2), KE == KE2, \+ ( member(W, [const, volatile]), memberchk(W, Q2), \+ memberchk(W, Q) ) -> ( member(W1, [const, volatile]), memberchk(W1, Q), \+ memberchk(W1, Q2) -> V = quals ; V = exact ) ; V = misfit ).   % one of more qualifiers after the array's own ([over.ics.rank]/3.2.6): `w(const int (&)[2])' declared before `w(int (&)[2])' took an `int[2]'
%% A NON-CONST LVALUE REFERENCE IS NO EXACT MATCH FOR AN OBJECT OF MORE QUALIFIERS (1.6.51; [dcl.init.ref]/5): `r(a)' of
%% `void r(int &)' over a `const int a' took the exact road, the bare types alike, and built, and so did `const int &' over a
%% `volatile int'; the general road's misfit
%% (cpp_lvalue_lref_pair/2) is clang++'s `no matching function for call to 'r''. The program's code alone
cpp_lref_drops_cv(PT, R1, R2, _) :- nb_getval('$cpp_in_lib', no), ( PT = ref(_, _) -> true ; PT = rref(_, _), cpp_rec_tag(R2, _) ), cpp_lref_dropped(R1, R2, [_|_]), !.   % (and an rvalue one no class's value of more, 1.6.284: `f(cmk())' over `const X cmk()' took `f(X &&)' beside `f(const X &&)')
%% ... A MEMBER OF A CONST OBJECT IS CONST ([expr.ref]/6.2), which the inference's type is not: `r(p.v)' of `void r(int &)'
%% over a `const P p' took the exact road and built (cpp_obj_const/2, as cpp_arg_type/2 reads it; a mutable member is not)
cpp_lref_drops_cv(PT, R1, R2, A) :- nb_getval('$cpp_in_lib', no), PT = ref(_, _), ( A = member(_, _) ; A = arrow(_, _) ), \+ cpp_type_const(R2),
    catch(cpp_obj_const(A, const), _, fail), catch(ccl_add_quals([const], R2, R2c), _, fail), cpp_lref_dropped(R1, R2c, [_|_]), !.
%% ... AND A POINTER IS ITS TYPE, ITS OWN QUALIFIERS ASIDE (1.6.52; [over.ics.ref]/1 binds `int *const &' to an `int *'
%% directly): the program's `f(int *)' beside `f(int *const &)' took an `int *' by the first alone, where clang++ says
%% `call to 'f' is ambiguous'; the qualifiers that a reference would drop are cpp_lref_drops_cv/3's
%% AN ARRAY FOR A POINTER IS AN EXACT MATCH ([over.ics.scs], the array-to-pointer conversion an lvalue transformation; 1.6.196): of `int g(const
%% char *)' and `int g(char *)' over a `char mm[4]' the second, as clang++; the first declared was called, with no word. In the
%% program's code, as the pointers' rule below
cpp_arr_decay(ptr(Q, _), arr(_, E), ptr(Q, E)) :- nb_getval('$cpp_in_lib', no), !.
cpp_arr_decay(_, R, R).
cpp_ptr_top_same(ptr(_, P1), ptr(_, P2)) :- nb_getval('$cpp_in_lib', no), P1 == P2, !.
cpp_bare_type(base(_, S), base([], S1)) :- !, cpp_canon_specs(S, S1).   % `unsigned' IS `unsigned int', `long' `long int': one spelling, or the member `operator<<(unsigned int)' was no exact match for an `unsigned' and the free `unsigned char' template took it
cpp_bare_type(T, T).
cpp_canon_specs(S, S1) :- ( cpp_int_spelling(S, S0) -> S1 = S0 ; msort(S, S1) ).
%% AN INTEGER TYPE HAS ONE SPELLING, the shortest ([basic.fundamental]/2: `signed int', `int' and `signed' are one
%% type, as are `long int' and `long', `unsigned int' and `unsigned'), in a comparison (cpp_canon_specs) and in the
%% KEY an instance is named by (cpp_type_key): libc++ specializes `__libcpp_is_signed_integer' over `signed int',
%% `signed long' and `signed short', and keyed by the words as written those specializations never matched `int',
%% `long' or `short' -- `__libcpp_signed_integer<int>' was false and std::format took an int for a `__handle'
%% (test/cpp/run/intspell.cpp). `signed char' stays a type of its own beside `char'.
cpp_int_spelling(S, S1) :- S = [_|_], forall(member(W, S), ( atom(W), memberchk(W, [int, signed, unsigned, long, short, char, '__int128']) )),
    msort(S, Ss), cpp_int_spelling_(Ss, S1), !.
cpp_int_spelling_([int], [int]).
cpp_int_spelling_([signed], [int]).
cpp_int_spelling_([int, signed], [int]).
cpp_int_spelling_([unsigned], [unsigned]).
cpp_int_spelling_([int, unsigned], [unsigned]).
cpp_int_spelling_([short], [short]).
cpp_int_spelling_([int, short], [short]).
cpp_int_spelling_([short, signed], [short]).
cpp_int_spelling_([int, short, signed], [short]).
cpp_int_spelling_([short, unsigned], [unsigned, short]).
cpp_int_spelling_([int, short, unsigned], [unsigned, short]).
cpp_int_spelling_([long], [long]).
cpp_int_spelling_([int, long], [long]).
cpp_int_spelling_([long, signed], [long]).
cpp_int_spelling_([int, long, signed], [long]).
cpp_int_spelling_([long, unsigned], [unsigned, long]).
cpp_int_spelling_([int, long, unsigned], [unsigned, long]).
cpp_int_spelling_([long, long], [long, long]).
cpp_int_spelling_([int, long, long], [long, long]).
cpp_int_spelling_([long, long, signed], [long, long]).
cpp_int_spelling_([int, long, long, signed], [long, long]).
cpp_int_spelling_([long, long, unsigned], [unsigned, long, long]).
cpp_int_spelling_([int, long, long, unsigned], [unsigned, long, long]).
cpp_int_spelling_([char, signed], [signed, char]).
cpp_int_spelling_([char, unsigned], [unsigned, char]).
cpp_int_spelling_(['__int128'], ['__int128']).
cpp_int_spelling_(['__int128', signed], ['__int128']).   % `signed __int128' is __int128 (0.198): libc++'s make_signed_t<unsigned __int128> is `[signed, __int128]', and a static assertion of int128lib.cpp that it is __int128 failed once C++'s were checked
cpp_int_spelling_(['__int128', unsigned], [unsigned, '__int128']).
cpp_free_call(F, Ps, D, As, E) :- cpp_deleted_call(F, Ps, As), cpp_free_call_(F, Ps, D, As, E0),   % a deleted function chosen is refused (0.257): every road of a free call comes here
    (   E0 = call(id(Name), _), '$cpp_consteval'(Name)                                             % a consteval function is EVALUATED AT COMPILE TIME ([dcl.constexpr]/13; 0.99: it ran at run time like constexpr since 0.42)
    ->  ( ( cpp_const_fold(E0, V), cpp_eval_scalar(V) -> true ; cpp_consteval_args(E0, E2), cpp_const_fold(E2, V), cpp_eval_scalar(V) ) -> ( cpp_immediate_typed(Name, V, E) -> true ; integer(V) -> E = int(V) ; E = V ) ; cpp_immediate_context -> E = E0 ; cpp_immediate_value(E0, E) -> true ; cpp_consteval_args(E0, E2), cpp_immediate_value(E2, E) -> true ; cpp_consteval_refuse(0, Name, F, E0) )
    ;   E = E0 ).
%% ... its arguments converted to its parameters' classes ([over.best.ics]; 1.6.294): `consteval unsigned f(std::string_view s)' called with a literal was `call to consteval function 'f' is not a constant
%% expression', for the fold came before the conversions of the arguments (cpp_copies/2)
cpp_consteval_args(E0, E) :- E0 = call(_, [_|_]), nb_getval('$cpp_in_lib', no), catch(cpp_unevaluated(cpp_copies(E0, E)), error(not_lowered(_), _), fail), E \== E0.
%% more arguments than named parameters name the overload with the ellipsis (1.6.38, cpp_fn_name_va/5); as many or fewer
%% fit both alike, and the call is ambiguous, as clang++ says ([over.ics.rank]: no conversion of an argument tells them apart)
cpp_free_call_(F, Ps, D, As, call(id(Name), As2)) :-
    ( length(As, NA), length(Ps, NP), NA > NP -> V = true ; V = false ),
    ( V == false, D == yes, cpp_fn_va_twin(F, Ps) -> cpp_refuse_tied(fn([F]), [Ps], As) ; true ),
    cpp_fn_name_va(F, Ps, V, D, Name), cpp_use_fn(F, Ps, Name), cpp_use_mangled(F, Ps, Name),
    cpp_fill_defaults(Name, As, As1), cpp_ref_args(Name, As1, As2).
%% a mangled name is nothing this compiler defines, so the unit needs its PROTOTYPE: the item the lowering
%% takes a `declare' line from, emitted once, and the symbol table's entry so the call has a type
cpp_use_mangled(F, _, Name) :- Name == F, !, cpp_use_cdecl(F).
cpp_use_mangled(F, Ps, Name) :-
    (   '$cpp_fn'(F, _, Ps, no, decl(Ret0, V)), \+ cpp_instance_done(Name)
    ->  cpp_instance_note(Name, mangled), cpp_resolved_type(Ret0, Ret), cpp_resolved_params(Ps, Ps1),   % ITS TYPES RESOLVED, as a header's inline function's are (0.58): libc++ declares `string to_string(int)' and the passes rebuild the tables from the summary, where `string' is the raw alias -- `std::to_string(x) + "!"' then deduced nothing for `operator+(const basic_string<_CharT, _Traits, _Allocator> &, const _CharT *)', and the concatenation stayed a raw `+' on a struct
        cpp_params_bare(Ps1, Ps2), ccl_gdeclare([Name-fn(Ret, Ps2, V)]), ( '$cpp_dflt'(Name, _) -> true ; cpp_note_defaults(Name, Ps) ),   % DECLARED AT FILE SCOPE (0.117), not in the innermost frame -- an instance's body walk is one, and the name was noted done: the second function that called `__thread_local_data()' met a call of no type, and `.set_pointer(...)' on it no_member. Its DEFAULT ARGUMENTS under the symbol it is called by (0.108): stoi's `size_t *__idx = nullptr, int __base = 10'
        cpp_as_lib(yes, cpp_add_instance_items([function(0, extern, Ret, Name, Ps2, V, none)]))
    ;   true ).
%% A C FUNCTION A HEADER DECLARES IN C++'S WORDS (0.227): libc++ 22 declares `void *__cxa_allocate_exception(std::size_t)
%% throw();' in `extern "C"' inside namespace __cxxabiv1, and the table held the type as the reader left it, `typedef(scoped([std],
%% size_t))', which the lowering cannot type -- std::make_exception_ptr was refused. Where it is first called (here, and on the
%% plain call's road, cpp_call/4) its types are resolved and it is declared again, as a mangled declaration is above; its name
%% stays its own. A name with a definition is left as it is: its definition declares it (cpp_item/2, cpp_use_fn/3)
cpp_use_cdecl(F) :- atom(F), \+ '$cpp_fn'(F, _, _, yes, _), ccl_declared(F, fn(Ret0, Ps, V)), cpp_mentions_scoped(fn(Ret0, Ps)), \+ cpp_instance_done(F), !,
    cpp_instance_note(F, cdecl), cpp_resolved_type(Ret0, Ret), cpp_resolved_params(Ps, Ps1), cpp_params_bare(Ps1, Ps2), ccl_gdeclare([F-fn(Ret, Ps2, V)]),
    cpp_as_lib(yes, cpp_add_instance_items([function(0, extern, Ret, F, Ps2, V, none)])).   % the item too, which the table is built again from after the desugaring
cpp_use_cdecl(_).
cpp_mentions_scoped(T) :- compound(T), ( T = scoped(_, _) -> true ; T =.. [_|As], member(A, As), cpp_mentions_scoped(A) ), !.
%% A LIBRARY HEADER'S FREE FUNCTION IS EMITTED WHERE IT IS CALLED, as its classes and its templates already are:
%% libc++ writes ten `__convert_to_integral' overloads, one per integer type, and a program calls one -- the others
%% would drag in what this compiler cannot lower (`__int128_t') for nothing.
cpp_use_fn(F, Ps, Name) :-
    (   '$cpp_fn'(F, _, Ps, yes, lazy(function(L, Sto, Ret, N0, Ps2, V, Body))), \+ cpp_instance_done(Name), \+ cpp_making(Name), ( cpp_fn_twin_name(F, Ps, TN) -> Name == TN, N = TN ; N = N0 )
    ->  cpp_trace(use_fn(Name, emit)), nb_getval('$cpp_making', M0), nb_setval('$cpp_making', [Name|M0]), cpp_lib_enter(Name, plain(F), L, AL),                % IN PROGRESS while it emits, NOTED after (0.69's rule, in its fourth place): noted first, an emission a candidate's check abandoned left the name behind, and the real call to `__convert_to_integral' had no declaration and no type
        ( '$cpp_friend_in'(F, Ps, FC) -> Walk = cpp_in_class(FC, cpp_item(function(L, Sto, Ret, N, Ps2, V, Body), Items)) ; Walk = cpp_item(function(L, Sto, Ret, N, Ps2, V, Body), Items) ),   % a hidden friend's body in its class (0.112)
        (   catch(\+ \+ cpp_as_lib(yes, ( cpp_isolated(Walk), cpp_add_instance_items(Items), cpp_declare_emitted(Items) )), E, ( nb_setval('$cpp_making', M0), cpp_lib_frame(E, plain(F), L, AL), throw(E) ))   % inside `\+ \+': the items go to the facts, the walk's intermediates are reclaimed
        ->  nb_setval('$cpp_making', M0), cpp_instance_note(Name, hdr)
        ;   nb_setval('$cpp_making', M0), cpp_refuse(0, function_not_emitted(Name)) )   % never silently: the call would be emitted and the definition not, and the linker would say so
    ;   ( cpp_instance_done(Name) -> cpp_trace(use_fn(Name, done)) ; cpp_making(Name) -> cpp_trace(use_fn(Name, making)) ; '$cpp_fn'(F, _, Ps, yes, O) -> cpp_trace(use_fn(Name, origin(O))) ; cpp_c_decl_current(F, Ps), cpp_trace(use_fn(Name, no_entry)) ) ).
%% ... DECLARED UNDER THE NAME IT IS EMITTED UNDER (0.202): the call names a header's overload by the parameters the pre-pass noted, raw, and the
%% registration declared it by the parameters it resolved -- `operator==(coroutine_handle<>, coroutine_handle<>)' is `op.eq.2.coroutine_handle...'
%% to the call and `...coroutine_handle.void...' to the table, so `h == nullptr' found its operator emitted and undeclared (`no_operator(==)')
cpp_declare_emitted(Items) :- forall(( member(function(_, _, R, FN, FPs, V, _), Items), atom(FN), \+ ccl_declared(FN, fn(_, _, _)) ), ccl_gdeclare([FN-fn(R, FPs, V)])).
%% THE TABLE HOLDS ONE TYPE PER NAME, so a C function that shares its name with a library template is called under whichever
%% declaration the table kept (0.117): `std::remove(path)' after <fstream> -- the algorithm's template, `remove(_ForwardIterator,
%% _ForwardIterator, const _Tp &)', came first in the summary and the lowering met `_ForwardIterator' in the call of stdio's
%% `remove(const char *)'. A plain C declaration that is the one CALLED is declared again, as the header wrote it, when the table's
%% entry is another overload's.
cpp_c_decl_current(F, Ps) :-
    (   cpp_header_c_name(F), '$cpp_fn'(F, _, Ps, no, decl(Ret0, V)), cpp_params_key(Ps, K),
        \+ ( cpp_c_decl_seen(F, T), T = fn(_, Ps0, _), cpp_params_key(Ps0, K0), K0 == K )
    ->  cpp_resolved_type(Ret0, Ret), cpp_resolved_params(Ps, Ps1), cpp_params_bare(Ps1, Ps2), cpp_c_decl_put(F, fn(Ret, Ps2, V)),   % for this walk, AND FOR EVERY WALK whose table holds the other overload (0.137: the mark kept it to the first, and the chrono formatter's `std::abs(y) % 100' in a later walk was typed by chrono::abs's raw `duration<_Rep, _Period>')
        atomic_list_concat([F, '.cdecl.', K], Mark),
        (   cpp_instance_done(Mark) -> true
        ;   cpp_instance_note(Mark, cdecl), cpp_as_lib(yes, cpp_add_instance_items([function(0, extern, Ret, F, Ps2, V, none)])) )   % the prototype item once: the passes rebuild the table from the items (the unit's own items come first and shadow the header's)
    ;   true ).
%% ... BUT A BLOCK'S OBJECT OF ITS NAME KEEPS ITS FRAME (1.6.68; [basic.lookup.qual]): `::puts("two")' beside `int puts = 4;'
%% put the function into the local's frame over it, and `puts - 4' after the call was arithmetic on a function to the
%% desugaring's operand rule; the function goes into the file's table then, where the qualified name finds it. A frame's
%% function of the name -- a block's declaration, an earlier call's -- keeps the frame's road (cpp_block_object/1)
cpp_c_decl_seen(F, T) :- ( cpp_block_object(F) -> ccl_gdeclared(F, T) ; ccl_declared(F, T) ).
cpp_c_decl_put(F, T) :- ( ( cpp_block_object(F) ; \+ ccl_fr_find('$ccl_scope', F, _) ) -> ccl_gdeclare([F-T]) ; ccl_declare(F, T) ).   % ... and one that no frame has the file's table (1.6.196): in a frame it hid its own overload set, whose value a later `size_t (*q)(const S &) = strlen' asks
cpp_register_([template(_, TPs, concept(L, N, E0))|Is]) :- !, ( nb_getval('$cpp_in_lib', no), cpp_self_concept(N, E0, L, _) -> E = bool(true) ; E = E0 ), asserta('$cpp_concept'(N, concept(TPs, E))), cpp_register_(Is).   % C++20 (one that names itself is an error, and holds for the words after it, 1.6.285)
cpp_register_([concept(_, N, E)|Is]) :- !, asserta('$cpp_concept'(N, concept([], E))), cpp_register_(Is).
%% A MEMBER OF AN EXPLICIT SPECIALIZATION OF A CLASS TEMPLATE DEFINED OUT OF ITS CLASS (1.6.214; [temp.expl.spec]/5: such a definition
%% has no `template <>'): `int V<int>::a() { return 55; }', `V<int>::V() : n(1) {}', `int V<int>::s = 56;' -- kept by the class template's
%% name with its arguments, as a member of the template defined out of it is, and the instance takes it (cpp_mdef_match/9). Each was
%% `not lowered yet: member_of_class(...)'
cpp_register_([I|Is]) :- compound(I), nb_getval('$cpp_in_lib', no), cpp_spec_member(I, C, Pat, Member), !, cpp_mdef_put(C, [], Pat, Member), cpp_register_(Is).
%% A FUNCTION TEMPLATE WITH AN `auto' PARAMETER BESIDE ITS WRITTEN HEAD ([dcl.fct]/22: the invented parameters follow
%% the written ones): libc++ 18's `template <contiguous_iterator _Iterator> ... __parse_arg_id(_Iterator, _Iterator, auto
%% &__parse_ctx)' kept its `auto' as a type, and std::format's replacement-field parser had no candidate (0.112;
%% test/cpp/run/autohead.cpp). The abbreviated function template with no head is the clause below (0.42).
cpp_register_([template(L, TPs0, function(FL, Sto, Ret, N, Ps, V, Body))|Is]) :- ( atom(N) -> true ; N = operator(_), nb_getval('$cpp_in_lib', no) ), cpp_auto_params(Ps, 0, Ps1, ATPs), ATPs \== [], !,
    append(TPs0, ATPs, TPs), cpp_register_([template(L, TPs, function(FL, Sto, Ret, N, Ps1, V, Body))|Is]).
cpp_register_([template(L, TPs, Item0)|Is]) :- !,
    ( nb_getval('$cpp_in_lib', no), cpp_deleted_fn_item(Item0, Item1) -> Item = Item1 ; Item = Item0 ),   % the program's deleted function template or explicit specialization, a candidate (0.258)
    (   nb_getval('$cpp_in_lib', no), cpp_deep_item(TPs, Item, H, NN, HPat, TPs2, Pat2, Dm) -> assertz('$cpp_mdefn'(H, NN, TPs, HPat, TPs2, Pat2, Dm))   % a member three templates deep (1.6.285, cpp_deep_item/8)
    ;   cpp_mct_def(Item, C, L1, K, N0, Bs, NMs), ( TPs == [] -> N0 = tmpl(_, _) ; true ) -> cpp_nested_template_put(C, L1, TPs, K, N0, Bs, NMs)   % a MEMBER CLASS TEMPLATE of a PLAIN class, defined out of it (0.201, cpp_mct_def/7)
    ;   TPs == [], Item = template(_, TPs2, Item2), nb_getval('$cpp_in_lib', no), cpp_mctn_spec(Item2, H, NN, HPat, Pat2, Mm) -> assertz('$cpp_mdefn'(H, NN, [], HPat, TPs2, Pat2, Mm))   % an explicit specialization of an instance's member class template (1.6.219)
    ;   TPs = [_|_], nb_getval('$cpp_in_lib', no), cpp_mdefn_item(Item, H, NN, HPat, TPs2, Pat2, Mm) -> assertz('$cpp_mdefn'(H, NN, TPs, HPat, TPs2, Pat2, Mm))   % a member of a class template's member class template (1.6.214, cpp_mdefn_item/7)
    ;   TPs = [_|_], cpp_mdef_item(Item, C, none, Member) -> cpp_mdef_put(C, [], none, template(L, TPs, Member)), cpp_refresh_mts(C)   % a MEMBER TEMPLATE of a PLAIN class, defined out of it (0.117): `template <class F> T::T(F f, int x) : v(f(x)) {}' -- kept as a member template of the class, its body given to the declaration already registered
    ;   TPs == [], cpp_mfspec_item(Item, C, Pattern, M, MArgs, MI) -> assertz('$cpp_mfspec'(C, M, Pattern, MArgs, MI))   % an explicit specialization of a MEMBER TEMPLATE (1.6.214, cpp_mfspec_for/8)
    ;   TPs == [], cpp_mdecl_item(Item, C, Pattern, K, Ps, CK) -> assertz('$cpp_mdecl'(C, K, Pattern, Ps, CK))   % ... of a member, declared alone: another unit defines it (1.6.214)
    ;   TPs = [_|_], cpp_mdef_item(Item, C, Pattern, Member), cpp_mdef_full(Pattern, TPs, Member) -> cpp_mdef_put(C, [], Pattern, template(L, TPs, Member))   % a MEMBER TEMPLATE of an EXPLICIT SPECIALIZATION (1.6.288, cpp_mdef_full/3)
    ;   cpp_mdef_item(Item, C, Pattern, Member) -> cpp_mdef_put(C, TPs, Pattern, Member), ( Member = static_def(SDN, _), nb_getval('$cpp_in_lib', no), arg(1, Item, SDL), integer(SDL) -> assertz('$cpp_sdef_line'(C, SDN, SDL)) ; true )                                           % a member DEFINED out of its class, by the class's name
    ;   TPs = [_|_], nb_getval('$cpp_in_lib', no), cpp_static_noinit_item(Item, C, Pattern, Member) -> cpp_mdef_put(C, TPs, Pattern, Member)   % the PROGRAM's static data member of a class template defined out of it with no initializer (0.218, cpp_static_noinit_item/4)
    ;   TPs == [], cpp_fspec_item(Item, FN, FArgs) -> assertz('$cpp_fspec'(FN, FArgs, Item))                                      % an EXPLICIT SPECIALIZATION of a function template (0.129): no candidate, the body of the instance it matches (cpp_fspec_for)
    ;   cpp_spec_name(Item, N, Pattern) -> ( TPs == [], catch('$cpp_spec'(N, [], Pattern, Item1), _, fail), Item1 == Item -> true ; cpp_spec_put(N, TPs, Pattern, Item) )                                                     % a partial or full specialization, by its pattern
    ;   cpp_template_name(Item, N) -> cpp_template_put(N, TPs, Item)
    ;   true ),
    cpp_register_(Is).
cpp_register_([deduction_guide(L, N, Ps, RT)|Is]) :- atom(N), !, cpp_template_name(deduction_guide(L, N, Ps, RT), G), cpp_template_put(G, [], deduction_guide(L, N, Ps, RT)), cpp_register_(Is).   % A GUIDE THAT IS NO TEMPLATE (1.6.111, cpp_ctad_args_/3)
cpp_register_([function(L, treq(R, Sto), Ret, N, Ps, V, Body)|Is]) :- atom(N), cpp_auto_params(Ps, 0, Ps1, TPs0), TPs0 \== [], !, ccl_add_requires(TPs0, R, TPs),   % ... with its trailing requires-clause (1.6.214): it was dropped, and the first of two that differ by it was called
    cpp_template_put(N, TPs, function(L, Sto, Ret, N, Ps1, V, Body)), cpp_register_(Is).
cpp_register_([function(L, Sto, Ret, N, Ps, V, Body)|Is]) :- atom(N), cpp_auto_params(Ps, 0, Ps1, TPs), TPs \== [], !,    % C++20: an abbreviated function template, a template of invented parameters
    cpp_template_put(N, TPs, function(L, Sto, Ret, N, Ps1, V, Body)), cpp_register_(Is).
cpp_register_([declaration(L, Sto, B, [var(N, fn(Ret, Ps, V), I)])|Is]) :- atom(N), nb_getval('$cpp_in_lib', no), cpp_auto_params(Ps, 0, Ps1, TPs), TPs \== [], !,    % ... declared alone (1.6.219): `int f(auto x);' and a call of it were `not lowered yet: auto'
    cpp_template_put(N, TPs, declaration(L, Sto, B, [var(N, fn(Ret, Ps1, V), I)])), cpp_register_(Is).
cpp_register_([include(_, _, file(P, preprocessed, unit(Js)))|Is]) :- !, ( cpp_read_now_summarized(P, F) -> cpp_load_ast(F) ; cpp_index_header(Js) ), cpp_register_(Is).   % a library header, flattened: indexed by name, each item registered when a name is first asked for -- from the AST its read wrote, where there is one (0.218, below)
cpp_register_([include(_, _, file(_, summary, summary(F)))|Is]) :- !, cpp_load_ast(F), cpp_register_(Is).              % served from its summary: its items from the AST file beside it (ccl_ast_write)
cpp_register_([include(_, _, file(_, _, unit(Js)))|Is]) :- !, cpp_register_header(Js), cpp_register_(Is).   % a header read whole (the program's own): its classes and templates
cpp_register_(I) :- \+ ( I == [] ; I = [_|_] ), !, cpp_register_([I]).
cpp_register_([]).
cpp_register_([extern_template(_, I)|Is]) :- !, cpp_note_extern(I), cpp_register_(Is).
cpp_register_([declare(L, base(Q, [S]))|Is]) :- compound(S), nb_getval('$cpp_in_lib', no), cpp_qd_split(S, [_|_], T, _), atom(T), cpp_nested_def(L, Q, S), !, cpp_register_(Is).   % a nested class's definition that stands at its own place (1.6.283, cpp_qd_stays/5)
cpp_register_([declare(L, base(_, [class(K, C0, Bases, Ms)]))|Is]) :- !,
    ( cpp_class_item_name(C0, C) -> cpp_class_encloses(C0, C), cpp_at_line(L, cpp_register_class(K, L, C, Bases, Ms)) ; true ), cpp_register_(Is).
cpp_register_([function(L, Sto, Ret, operator(Op), Ps, V, Body)|Is]) :- nb_getval('$cpp_in_lib', no), cpp_auto_params(Ps, 0, Ps1, TPs), TPs \== [], !, cpp_register_([template(L, TPs, function(L, Sto, Ret, operator(Op), Ps1, V, Body))|Is]).   % ... and an operator function (1.6.284): `int operator+(S a, auto b)' was no candidate
cpp_register_([function(L, _, Ret0, operator(Op), Ps, V, Body)|Is]) :- !,
    cpp_free_operator(Op, Ps, N), cpp_fn_put(N, Ps, Body, own(false)), cpp_at_line(L, cpp_fn_name(N, Ps, yes, Name)),   % A FREE OPERATOR IS AN OVERLOAD SET like a function's (0.56): noted by its word, named by its parameters where two definitions share the word -- two classes' friend inserters are both `operator<<(ostream &, ...)', and the first took the second's argument
    cpp_plain_params(Ps, Ps1), cpp_type_or_self(Ret0, Ret), ccl_declare(Name, fn(Ret, Ps1, V)), cpp_note_defaults(Name, Ps),
    cpp_register_(Is).
%% ... AND ONE THAT THE UNIT DECLARES AND ANOTHER DEFINES (1.6.147; [over.match.oper]/3.2): `Q operator-(const Q &, const Q &);'
%% was in no table, so `c - a' over two Q's converted both by `operator int()' and subtracted the ints, where clang++ calls the
%% declared operator; its symbol is the Itanium one (cpp_note_op_ita/5). A deleted one is 0.257's (cpp_note_op_del/3)
cpp_register_([declaration(_, _, _, Vs)|Is]) :- is_list(Vs), member(var(operator(_), fn(_, _, _), _), Vs), !,
    forall(( member(var(operator(Op), fn(Ret0, Ps, V), I), Vs), is_list(Ps), ( ccl_deleted_body(I, Why) -> nb_getval('$cpp_in_lib', no) ; Why = '$none' ), \+ cpp_alloc_op(Op), Op \= conv(_), cpp_free_operator(Op, Ps, N) ),
           ( ( Why == '$none' -> true ; catch(cpp_params_key(Ps, DK), _, fail), member(DN, [N, operator(Op)]), \+ '$cpp_fn_del'(DN, DK, _), assertz('$cpp_fn_del'(DN, DK, Why)), fail ; true ),   % (a deleted one is a candidate as any other, [over.match.general]/2; 1.6.300)
             cpp_fn_put(N, Ps, none, decl(Ret0, V)), cpp_fn_name(N, Ps, no, Name), cpp_plain_params(Ps, Ps1), cpp_type_or_self(Ret0, Ret),
             ( catch(ccl_declared(Name, _), _, fail) -> true ; ccl_declare(Name, fn(Ret, Ps1, V)) ), cpp_note_defaults(Name, Ps) )),
    cpp_register_(Is).
cpp_register_([function(L, _, Ret, N, Ps, V, Body)|Is]) :- atom(N), !,
    cpp_fn_body_mark(Body, D), cpp_at_line(L, cpp_fn_name_va(N, Ps, V, D, Name)), cpp_note_join_defaults(N, Ps, Name),
    ( Name == N -> true ; ccl_declare(Name, fn(Ret, Ps, V)) ),                                     % an overload's own name is not in the table the reader built
    cpp_register_(Is).
cpp_register_([declaration(_, _, _, Vs)|Is]) :- is_list(Vs), member(var(N0, fn(_, Ps0, _), _), Vs), atom(N0), member(param(_, _, _), Ps0), !,   % a function's declaration with default arguments (1.6.196, cpp_note_join_defaults/3)
    forall(( member(var(N, fn(_, Ps, V), _), Vs), atom(N), member(param(_, _, _), Ps) ), ( cpp_fn_defined(N, Ps, D), cpp_fn_name_va(N, Ps, V, D, Name), cpp_note_join_defaults(N, Ps, Name) )), cpp_register_(Is).
cpp_register_([dtor_def(_, C, _, _)|Is]) :- !, asserta('$cpp_dtor_def'(C)), cpp_register_(Is).
cpp_register_([namespace(_, _, Js)|Is]) :- !, cpp_register_(Js), cpp_register_(Is).
cpp_register_([extern_c(_, Js)|Is]) :- !, cpp_register_(Js), cpp_register_(Is).
%% A PLAIN STRUCT WHOSE MEMBER IS A CLASS IS A CLASS. The reader keeps a C++ `struct' of data members as C's struct
%% (ccl_make_class: no base, no method), and `struct Rec { std::string name; int n; }' then had a member type the
%% tables never resolved (`no_member(name, ...)') and no constructor, destructor or copy for the string it holds.
%% Promoted at registration ('$cpp_promoted', by a member whose type -- or whose array's element type -- names a
%% class), it goes a class's whole road: the implicit constructor, destructor and copy, the aggregate initialization
%% member by member. A struct of plain members stays C's, its member types resolved in place (cpp_item's clause).
cpp_register_([declare(L, base(Q, [struct(N, Ms)]))|Is]) :- atom(N), Ms \== none, \+ '$cpp_promoted'(N), cpp_members_own([], Ms, Ms1), cpp_struct_promotes(N, Ms1), !,
    assertz('$cpp_promoted'(N)), cpp_trace(promoted(N)), cpp_register_([declare(L, base(Q, [class(struct, N, [], Ms)]))|Is]).
%% A UNION AT NAMESPACE SCOPE WITH A CONSTRUCTOR, A DESTRUCTOR OR A METHOD IS A UNION CLASS (0.121), as a nested one (cpp_nested_class) and a
%% union template's instance are: a class's whole road over the storage of a union ('$cpp_union'). The reader keeps it `union(N, Ms)', which the
%% lowering took for a plain union and refused at its first use, `class(U)'. A union of data members alone stays C's -- ONE WITH A DEFAULT
%% MEMBER INITIALIZER IS A CLASS TOO (1.6.55; [class.default.ctor]/2: its default constructor gives that member its value): `union U { int
%% a = 5; float f; };' was `not lowered yet: class('U')' (cpp_union_class_decl/1)
cpp_register_([declare(L, base(_, [union(N, Ms)]))|Is]) :- atom(N), N \== anon, cpp_union_class_decl(Ms), \+ cpp_class_l(N, _), !,
    ( '$cpp_union'(N) -> true ; assertz('$cpp_union'(N)) ), cpp_trace(union_class(N)), cpp_register_class(union, L, N, [], Ms), cpp_register_(Is).
cpp_register_([_|Is]) :- cpp_register_(Is).
%% ... noted under the symbol that a call of the function names, joined over its declarations (cpp_params_join/3)
cpp_note_join_defaults(N, Ps, Name) :- cpp_params_key(Ps, K), findall(Qs, ( '$cpp_fn'(N, K, Qs, _, _), length(Ps, L), length(Qs, L) ), Qss), cpp_join_all(Qss, Ps, Ps1), cpp_note_defaults(Name, Ps1).
cpp_join_all([], Ps, Ps).
cpp_join_all([Qs|Qss], Ps0, Ps) :- cpp_params_join(Ps0, Qs, Ps1), cpp_join_all(Qss, Ps1, Ps).
%% THE PROGRAM'S DELETED FUNCTION TEMPLATE IS A CANDIDATE (0.258; [over.match]/2, [dcl.fct.def.delete]/2): its declaration is the function
%% item whose body is `'$deleted'(Why)', deduced and ranked as any template's, and refused where it is chosen
%% (cpp_deleted_body_check/3) -- so is an explicit specialization `= delete', which an instance takes as its body (cpp_fspec_for/6).
%% It was no candidate (a deleted declaration is in no table, reader 152) but in 0.257's idiom of its own type parameters:
%% `template <class T> void h(T *) = delete;' beside `void h(int *)' let `h(&d)' of a double build, and `template <> int
%% p<int>(int) = delete;' ran the primary's body. The library's are left as they were: its poison pills steer its own lookups
cpp_deleted_fn_item(declaration(L, Sto, _, [var(N, fn(Ret, Ps, V), I)]), function(L, Sto, Ret, N, Ps, V, '$deleted'(Why))) :- nonvar(I), ccl_deleted_body(I, Why), !.
%% A HEADER READ IN THE BUILD'S OWN PROCESS IS REGISTERED AS ONE SERVED FROM ITS SUMMARY IS (0.218): its read wrote the summary
%% and the AST beside it (ccl_read_unit/3), and its items come from that AST, in the include's order among the headers served
%% from theirs. Indexed apart, as '$cpp_hdr' facts that cpp_hdr_item/2 asks first, its items took a flattened name from a
%% header included before it: `<system_error>' read cold after `<charconv>' was served warm gave `__traits' to `<variant>'s
%% `__variant_detail::__traits<_Types...>' over `<charconv>'s `__itoa::__traits<_Tp>', and `std::from_chars' was refused,
%% `instance_refused(..., no_member_type('__traits.unsigned', type))', where a warm build and a build of every header cold
%% in turn compiled it. A read that wrote no summary is indexed as before; the read notes what it wrote (ccl_note_read_wrote/2)
cpp_read_now_summarized(P, F) :- atom(P), nb_current('$ccl_read_wrote', L), memberchk(P-F, L), ccl_ast_file(F, A), exists_file(A), !.
%% A MEMBER CLASS TEMPLATE OF A PLAIN CLASS DEFINED OUT OF IT (0.201): `template <class _Extents> class layout_left::mapping
%% { ... };' of libc++'s <mdspan>, the class declaring `template <class _Extents> class mapping;' -- registered as the member
%% class template it is (cpp_nested_template_put/7), where the road of a member template defined out of a plain class kept
%% it as a member's body and `layout_left::mapping<E>' had no template
cpp_mct_def(declare(L, base(_, [class(K, scoped(Path, N0), Bs, Ms)])), C, L, K, N0, Bs, Ms) :- Ms \== none, cpp_mct_owner(Path, N0, C).
%% ... of data members alone, which the reader gives as C's struct, and AN EXPLICIT SPECIALIZATION OF ONE (1.6.219; [temp.expl.spec]/2, [temp.class.spec]/5): `template <> struct Sp::Q<int> {
%% static int v() { return 5; } };' was passed over with no word, and the template's own v ran; `template <class T> struct Sp::R { T t; };' was `implicit instantiation of undefined template'
cpp_mct_def(declare(L, base(_, [struct(scoped(Path, N0), Ms)])), C, L, struct, N0, [], Ms) :- Ms \== none, cpp_mct_owner(Path, N0, C).
%% ... of an instance's, `template <> template <> struct Sp<char>::Q<int> { ... };', which the instance takes (cpp_nested_mdefs/3)
cpp_mctn_spec(declare(L, base(_, [S])), H, N, HPat, Pat, spec(L, K, Bs, Ms)) :- ( S = class(K, scoped(Path, tmpl(N, Pat)), Bs, Ms) ; S = struct(scoped(Path, tmpl(N, Pat)), Ms), K = struct, Bs = [] ), Ms \== none, atom(N), ccl_last(Path, tmpl(H, HPat)), atom(H), !.
cpp_mct_owner(Path, N0, C) :- cpp_mdef_class(Path, C, none), ( N0 = tmpl(N, _) -> true ; N = N0 ), atom(N), '$cpp_nested_tmpl'(C, N, _), !.
%% the declaration of a member template of a plain class, registered with the class and bodyless, takes the body of its out-of-class definition
%% (the same merge an instance of a class template makes: the declaration's default arguments and template-parameter defaults stay)
cpp_refresh_mts(C) :-
    findall(K-TPs-M, ( '$cpp_mt'(C, K, TPs, M), cpp_member_shape(M, _, _, none) ), Rows),   % the row's key is `ctor' where the member's shape key is `$ctor'
    nb_setval('$cpp_mdef_types', []),
    forall(( member(K-TPs-M, Rows), catch(cpp_member_def(C, C, [], template(0, TPs, M), template(_, TPs1, M1)), error(not_lowered(_), _), fail), M1 \== M ),
           ( retract('$cpp_mt'(C, K, TPs, M)), assertz('$cpp_mt'(C, K, TPs1, M1)) )).
%% AN EXPLICIT SPECIALIZATION OF A FUNCTION TEMPLATE IS NO CANDIDATE ([temp.expl.spec], [over.match.funcs]/7: overload resolution
%% sees the templates; the chosen one's instance for those arguments IS the specialization; 0.129). `template <> int f(unsigned
%% long, int)' was registered as one more template with no parameter, it tied with the primary (both exact), and the first
%% declared -- the primary -- won; `template <> int f<char>(char, int)' went to the class specializations and was read by
%% nothing. Every explicit specialization of a function was silently ignored: libc++'s `__to_chars_itoa(char *, char *,
%% __uint128_t, false_type)', its 128-bit road, printed `42' as twenty digits. Kept apart, '$cpp_fspec'(Template, Args | none,
%% Item), by the name it specializes, its explicit template arguments where it writes them.
%% AN EXPLICIT SPECIALIZATION OF A MEMBER TEMPLATE ([temp.expl.spec]/1, /15; 1.6.214): `template <> int P::conv(double u) { ... }',
%% `template <> int P::st<int>() { ... }' of a plain class, and `template <> template <> int Q<int>::conv(double u) { ... }' of a class
%% template's instance -- '$cpp_mfspec'(Class, Member, Pattern | none, Args | none, method(L, Qs, Ret, M, Ps, V, Body)), its body none
%% where it is declared alone. The instance that a call or a template-id makes of the member template takes its body
%% (cpp_mfspec_for/8); each was passed over with no word, and the template's own body ran
cpp_mfspec_item(template(_, [], I), C, Pat, M, Args, MI) :- !, cpp_mfspec_scoped(I, Path, M, Args, MI), \+ cpp_mdef_nested_path(Path), cpp_mdef_class(Path, C, Pat).
cpp_mfspec_item(I, C, Pat, M, Args, MI) :- cpp_mfspec_scoped(I, Path, M, Args, MI), \+ cpp_mdef_nested_path(Path), cpp_mdef_class(Path, C, Pat), ( Args \== none -> true ; Pat == none ), !.
cpp_mfspec_scoped(function(L, Sto, Ret, scoped(Path, N), Ps, V, Body), Path, M, Args, method(L, Qs, Ret, M, Ps, V, Body)) :- cpp_mfspec_name(N, M, Args), cpp_sto_quals(Sto, Qs).
cpp_mfspec_scoped(declaration(L, Sto, _, [var(scoped(Path, N), fn(Ret, Ps, V), none)]), Path, M, Args, method(L, Qs, Ret, M, Ps, V, none)) :- cpp_mfspec_name(N, M, Args), cpp_sto_quals(Sto, Qs).
cpp_mfspec_name(tmpl(M, Args), M, Args) :- cpp_mdef_name(M), !.
cpp_mfspec_name(M, M, none) :- cpp_mdef_name(M).
cpp_mfspec_for(C, M, TPs, B, Ret1, Ps1, Qs1, method(L, Qs2, Ret, M, Ps, V, Body)) :-
    ( '$cpp_mfspec'(C, M, _, _, _) -> N = C, CArgs = none ; '$cpp_iname'(N, CArgs, C), '$cpp_mfspec'(N, M, _, _, _) -> true ),
    length(Ps1, NP), findall(Q-I, ( '$cpp_mfspec'(N, M, Pat, Args, I), ( Pat == none -> CArgs == none ; CArgs \== none, cpp_mdef_bind(Pat, CArgs, [], _) ),
        I = method(_, Qs, Ret0, _, Ps0, _, B0), ( memberchk(const, Qs1) -> memberchk(const, Qs) ; \+ memberchk(const, Qs) ), length(Ps0, NP),
        catch(cpp_in_class(C, ( cpp_fspec_args_match(Args, TPs, B), cpp_fspec_params_match(Ps1, Ps0), cpp_fspec_ret_match(Ret1, Ret0) )), _, fail), ( B0 == none -> Q = 1 ; Q = 0 ) ), Is),
    keysort(Is, [_-method(L, Qs2, Ret, _, Ps, V, Body)|_]), !.
%% ... AND OF A MEMBER THAT IS NO TEMPLATE, DECLARED ALONE ([temp.expl.spec]/14): `template <> int N<int>::id();', whose definition is
%% another unit's: the instance's member has no body (cpp_member_def_key/6), and a call names its symbol; the generic body ran
cpp_mdecl_item(declaration(_, Sto, _, [var(scoped(Path, M), fn(_, Ps, _), none)]), C, Pat, M, Ps, CK) :- cpp_mdef_name(M), cpp_sto_quals(Sto, Qs), ( memberchk(const, Qs) -> CK = const ; CK = nonconst ), cpp_mdef_class(Path, C, Pat), Pat \== none, !.
cpp_mdecl_item(declaration(_, _, _, [var(scoped(Path, M), _, none)]), C, Pat, static_def(M), [], any) :- atom(M), cpp_mdef_class(Path, C, Pat), Pat \== none.
cpp_fspec_item(function(_, _, _, N, _, _, _), N, none) :- atom(N), !.
cpp_fspec_item(function(_, _, _, tmpl(N, Args), _, _, _), N, Args) :- atom(N), !.
cpp_fspec_item(function(_, _, _, operator(Op), Ps, _, _), N, none) :- cpp_free_operator(Op, Ps, N), !.
cpp_fspec_item(declaration(_, _, _, [var(N, fn(_, _, _), none)]), N, none) :- atom(N), !.
cpp_fspec_item(declaration(_, _, _, [var(tmpl(N, Args), fn(_, _, _), none)]), N, Args) :- atom(N), !.
%% ... and an instance of the template takes the body of the DEFINED specialization whose parameter types are the instance's,
%% resolved, by-value top-level cv dropped ([dcl.fct]/5), whose explicit arguments are the instance's bindings, and whose result
%% is the instance's unless either is deduced ([temp.deduct.decl]: a specialization's own arguments are deduced from its function
%% type, the result included). A specialization declared and not defined here leaves the primary's body, as before.
cpp_fspec_for(F, LT, TPs, B, Ret1, Ps1, function(L, Sto, Ret, N, Ps, V, Body)) :-
    \+ \+ '$cpp_fspec'(F, _, _), length(Ps1, NP),
    '$cpp_fspec'(F, Args, function(L, Sto, Ret, N, Ps, V, Body)), Body \== none, length(Ps, NP), \+ cpp_fspec_others(F, LT, L, Ret, Ps),
    catch(cpp_fspec_args_match(Args, TPs, B), _, fail),
    catch(cpp_fspec_params_match(Ps1, Ps), _, fail),
    catch(cpp_fspec_ret_match(Ret1, Ret), _, fail), !.
%% ... AND ONE THAT THE PROGRAM DECLARES ALONE, `template <> int f<int>(int);', is another unit's ([temp.expl.spec]/14; 1.6.214): the instance
%% is declared, and a call names its symbol; the template's own body ran
cpp_fspec_for(F, LT, TPs, B, Ret1, Ps1, function(L, Sto, Ret, N, Ps, V, none)) :- cpp_lib_origin(F, no), length(Ps1, NP),
    '$cpp_fspec'(F, Args, declaration(L, Sto, _, [var(N, fn(Ret, Ps, V), none)])), length(Ps, NP), \+ cpp_fspec_others(F, LT, L, Ret, Ps),
    catch(( cpp_fspec_args_match(Args, TPs, B), cpp_fspec_params_match(Ps1, Ps), cpp_fspec_ret_match(Ret1, Ret) ), _, fail), !.
%% ... A SPECIALIZATION IS OF ONE TEMPLATE, OF THOSE OF THE NAME DECLARED BEFORE IT THE MOST SPECIALIZED THAT IT FITS ([temp.expl.spec]/12, [temp.deduct.decl]; 1.6.214): `template <class T>
%% int two(T); template <> int two(int *) { return 2; } template <class T> int two(T *); template <> int two(int *) { return 4; }' -- `two(p)' is the second template's, and took the first's body
cpp_fspec_others(F, LT, LS, R, Ps) :- cpp_lib_origin(F, no), integer(LT), integer(LS), findall(t(TPs, L, I, K), ( '$cpp_tmpl'(F, TPs, I0), cpp_fn_item(I0, I), arg(1, I, L), integer(L), cpp_fspec_key(TPs, I, K) ), Ts), Ts = [_, _|_], memberchk(t(TPT, LT, IT, KT), Ts),
    member(t(TP2, L2, I2, K2), Ts), K2 \== KT, L2 < LS, I2 = function(_, _, R2, _, Ps2, _, _), length(Ps, N), length(Ps2, N), cpp_fspec_types(Ps2, Us2), cpp_fspec_types(Ps, Us), catch(cpp_spec_matches([R2|Us2], [R|Us], TP2, []), _, true),
    ( \+ ( member(t(_, L0, _, K0), Ts), K0 == KT, L0 < LS ) -> true ; catch(cpp_fn_more_special(h(L2, TP2, I2, [], []), h(LT, TPT, IT, [], [])), _, fail) ), !.
cpp_fspec_types(Ps, Us) :- findall(U, ( member(P, Ps), arg(1, P, U) ), Us).
%% ... a template declared alone and defined later is one, by its head's kinds and its types: `template <> int h<int>(int x) { ... }' before the definition took its body
cpp_fspec_key(TPs0, function(_, _, R, _, Ps, _, _), K) :- findall(X, ( member(X, TPs0), X = tparam(_, _, _) ), TPs), cpp_fspec_types(Ps, Us), ccl_cr_head_key(fn([R|Us]), TPs, K).
cpp_fspec_args_match(none, _, _) :- !.
cpp_fspec_args_match(Args, TPs, B) :- findall(P, member(tparam(_, P, _), TPs), Names), cpp_fspec_args_(Args, Names, B), length(Args, NA), cpp_fspec_rest(TPs, NA, B).
%% ... AND A PARAMETER THAT THE SPECIALIZATION'S LIST LEAVES IS ITS DEFAULT, where no parameter of the function deduces it (1.6.214): `template <> int f<int>()'
%% of `template <class T, class U = T> int f()' was the body of f<int, char> too, with no word
cpp_fspec_rest(TPs, NA, B) :- \+ ( nth1(I, TPs, tparam(_, P, D)), I > NA, atom(P), D \== none, memberchk(P-V, B), catch(( cpp_subst(D, B, D1), cpp_type_or_value(D1, E) ), _, fail), \+ cpp_fspec_arg_same(E, V),
    \+ ( '$cpp_tmpl'(_, TPs, I0), cpp_fn_item(I0, function(_, _, _, _, Ps, _, _)), cpp_term_mentions(Ps, P) ) ).
cpp_fspec_args_([], _, _).
cpp_fspec_args_([A|As], [P|Ps], B) :- memberchk(P-V, B), cpp_fspec_arg_same(A, V), cpp_fspec_args_(As, Ps, B).
cpp_fspec_arg_same(A, V) :- ( cpp_targ_value(A, AV) -> true ; AV = A ), ( AV == V -> true ; cpp_fspec_same(AV, V) ), !.
cpp_fspec_params_match([], []).
cpp_fspec_params_match([P|Ps], [Q|Qs]) :- cpp_param_t(P, T0), cpp_param_t(Q, U0), cpp_param_fn_type(T0, T1), cpp_param_fn_type(U0, U1),
    cpp_type(T1, T), cpp_type(U1, U), cpp_fspec_same(T, U), cpp_fspec_params_match(Ps, Qs).
cpp_fspec_ret_match(R1, R) :- ( ( R1 = base(_, [auto]) ; R = base(_, [auto]) ) -> true ; cpp_type(R1, T), cpp_type(R, U), cpp_fspec_same(T, U) ).
cpp_fspec_same(T, U) :- T == U, !.
cpp_fspec_same(T, U) :- cpp_type_key(T, K), cpp_type_key(U, K), !.
cpp_fspec_same(T, U) :- ccl_resolve_type(T, RT), ccl_resolve_type(U, RU), RT == RU, !.
cpp_spec_name(declare(_, base(_, [class(_, tmpl(N, P), _, _)])), N, P).
cpp_spec_name(declare(_, base(_, [class(_, scoped(_, tmpl(N, P)), _, _)])), N, P).   % a specialization named with its namespace, `template <class... A> struct std::coroutine_traits<R, A...>' (0.110; the namespaces flatten)
cpp_spec_name(declare(_, base(_, [struct(scoped(_, tmpl(N, P)), _)])), N, P).
cpp_spec_name(declare(_, base(_, [struct(tmpl(N, P), _)])), N, P).
cpp_spec_name(declare(_, base(_, [union(scoped(_, tmpl(N, P)), _)])), N, P).   % a UNION template's specialization (0.121): libc++ 18's std::variant stores its alternatives in `union __union<_Trait::_TriviallyAvailable, _Index, _Tp, _Types...>'
cpp_spec_name(declare(_, base(_, [union(tmpl(N, P), _)])), N, P).
cpp_spec_name(declaration(_, _, _, [var(tmpl(N, P), _, _)]), N, P).
cpp_spec_name(declaration(_, _, _, [var(scoped(_, tmpl(N, P)), _, _)]), N, P).   % ... a VARIABLE template's, named with its namespace: libc++'s `__format::__enable_insertable<basic_string<_CharT>>' (0.112)
cpp_spec_name(function(_, _, _, tmpl(N, P), _, _, _), N, P).
%% ... the member of an explicit specialization is kept by the specialization's own arguments, where the definition leaves one by default or names one by a typedef: `long
%% Q<char *>::k = 9;' of `template <> struct Q<char *, 3> { ... };' (1.6.214)
cpp_spec_member_pat(C, Pat, Pat1) :- '$cpp_spec'(C, [], Pat1, It), cpp_template_class_def(It), ( Pat == Pat1 -> true ; catch(cpp_spec_pattern(C, Pat, Pat1, [], Pat2), _, fail), length(Pat2, K), length(Pat1, K), catch(cpp_fspec_all_same(Pat2, Pat1), _, fail) ), !.
cpp_spec_member_pat(_, Pat, Pat).
cpp_fspec_all_same([], []).
cpp_fspec_all_same([A|As], [B|Bs]) :- cpp_fspec_arg_same(A, B), cpp_fspec_all_same(As, Bs).
%% the out-of-class definitions of the batch, noted BEFORE any class of it registers (the class item comes first in
%% the header, its members' bodies after it), so the class takes them as its members' bodies (cpp_lazy_class)
cpp_note_hdr_mdefs([]).
cpp_note_hdr_mdefs([I|Is]) :- ( I \= template(_, _, _), cpp_mdef_item(I, C, Pat, Member) -> cpp_mdef_put(C, [], Pat, Member) ; true ), cpp_note_hdr_mdefs(Is).
%% THE LIBRARY'S FUNCTIONS ARE COMPILED AS C++ HAS THEM, NOT CHECKED: libc++'s bodies keep raw pointers by their own
%% discipline (a vector's begin, end and capacity; a swap of two pointers through references), which the safe part
%% would refuse at every line -- so a function that comes from a library header (an inline one, a lazy class's
%% member, an instance of the header's template, whatever such a walk emits) is marked '$cpp_libfn'(Name) and the
%% check skips it, while the program's own functions, its own templates' instances included, wherever they are
%% instantiated from, are checked as always. The lowering lowers both.
cpp_as_lib(Flag, Goal) :- nb_getval('$cpp_in_lib', Was), cpp_lib_depth_in(Flag, D0), nb_setval('$cpp_in_lib', Flag),
    ( catch(Goal, E, ( cpp_lib_back(Was, D0), throw(E) )) -> cpp_lib_back(Was, D0) ; cpp_lib_back(Was, D0), fail ).
%% THE DEPTH OF THE LIBRARY'S WALKS (0.258): the outermost one keeps the line of the program's statement it starts from
%% ('$cpp_prog_line'), where a refusal over the program's class in the library's body is said (cpp_refuse_prog/1); a walk of the
%% program's class made inside the library's is no program statement, and named the library's line 305
cpp_lib_depth_in(yes, D0) :- !, ( nb_current('$cpp_lib_depth', D0) -> true ; D0 = 0 ), ( D0 =:= 0, nb_current('$cpp_line', PL) -> nb_setval('$cpp_prog_line', PL) ; true ), D1 is D0 + 1, nb_setval('$cpp_lib_depth', D1).
cpp_lib_depth_in(_, none).
cpp_lib_back(Was, D0) :- nb_setval('$cpp_in_lib', Was), ( D0 == none -> true ; nb_setval('$cpp_lib_depth', D0) ).
%% THE ROAD OF AN ERROR OUT OF THE LIBRARY'S BODIES (1.6.214), for clang++'s place and notes: `std::make_unique<N>()' over a deleted `N()' is an error at the
%% header's line, `unique_ptr.h:708: error: call to deleted constructor of 'N'', with a note of each instance that asked the body, `in instantiation of function template
%% specialization 'std::make_unique<N, 0>' requested here'. Each body that the error leaves is a frame, f(What, Line, AskLine), the innermost first; no body is entered
%% between the frames of one error, which the tick tells from an earlier error of the same words that a candidate's check took. Where the road reaches the program's
%% statement it is noted, '$cpp_lib_err'(Word, Line, HeaderLine, Frames, Said), which the driver asks (dr_lib_error/5), Said the word with an operator's operands
cpp_lib_enter(Name, D, L, AL) :- ( nb_current('$cpp_lib_tick', T) -> true ; T = 0 ), T1 is T + 1, nb_setval('$cpp_lib_tick', T1), nb_setval('$cpp_err_line', none), ( nb_current('$cpp_line', AL0), integer(AL0) -> AL = AL0 ; AL = 0 ),
    (   ( nb_getval('$cpp_in_lib', yes) -> true ; cpp_lib_frame_of([f(D, L, AL)]) ) -> nb_getval('$cpp_making', [_|M0]), ( member(P, M0), atom(P) -> true ; P = none ), assertz('$cpp_lib_at'(Name, L, AL, P, D)) ; true ).   % ... and what the lowering refuses in a body, whose road is asked by its name (dr_lib_made/4)
cpp_lib_frame(E, D, L, AL) :- ( nonvar(E), E = error(not_lowered(W0), _), nonvar(W0), nb_current('$cpp_err_line', EL0), integer(EL0) -> cpp_lib_core(W0, W), nb_getval('$cpp_lib_tick', T),
        ( nb_current('$cpp_lib_fr', fr(W1, EL, T1, Fs0)), T1 == T, W1 =@= W -> true ; EL = EL0, Fs0 = [] ),
        append(Fs0, [f(D, L, AL)], Fs), nb_setval('$cpp_lib_fr', fr(W, EL, T, Fs)),
        ( nb_getval('$cpp_in_lib', no), cpp_lib_frame_of(Fs), \+ ( '$cpp_lib_err'(W9, AL, EL, Fs9, _), W9 =@= W, Fs9 =@= Fs ) -> cpp_trace(lib_err(W, AL, EL)), ( nonvar(W), W = no_operator(Op), nb_current('$cpp_lib_opnds', o(Op, Ts)), catch(cpp_lib_said(Op, Ts, Wd), _, fail) -> true ; Wd = W ), assertz('$cpp_lib_err'(W, AL, EL, Fs, Wd)) ; true )
    ;   true ).
cpp_lib_frame_of([f(D, _, _)|_]) :- ( ( D = fn(F, _, _) ; D = fn(F, _) ; D = plain(F) ) -> catch('$cpp_lib'(F), _, fail) ; arg(1, D, C), cpp_lib_class(C) ), !.   % the body of the error is the library's
cpp_lib_said(_, [A, B], binary_operands(SA, SB)) :- ccl_unref(A, A1), ccl_unref(B, B1), ir_type_aka(A1, SA), ir_type_aka(B1, SB).
cpp_lib_said(Op, [A], W) :- ccl_unref(A, A1), ir_type_aka(A1, SA), ( Op == '*' -> W = pointer_operand(indirection, SA) ; Op == '++' -> W = step_record(add, SA) ; Op == '--' -> W = step_record(sub, SA) ; W = unary_operand(SA) ).
%% an operator's operands' types, at the refusal, whose locals are gone where the word is made
cpp_lib_opnds(Op, As) :- ( nb_getval('$cpp_in_lib', yes), catch(cpp_lib_types(As, Ts), _, fail) -> nb_setval('$cpp_lib_opnds', o(Op, Ts)) ; true ).
cpp_lib_types([], []).
cpp_lib_types([A|As], [T|Ts]) :- cpp_arg_type(A, T), T \== unknown, cpp_lib_types(As, Ts).
cpp_lib_core(instance_refused(_, W0), W) :- !, cpp_lib_core(W0, W).
cpp_lib_core(W, W).
cpp_lib_origin(N, Flag) :- ( '$cpp_lib'(N) -> Flag = yes ; '$cpp_nested_tmpl'(EC, _, N), cpp_lib_class(EC) -> Flag = yes ; Flag = no ).   % a MEMBER class template of a library class is the library's (0.113): transform_view's `__iterator<_Const>', checked as the program's, refused its `__parent_(std::addressof(__parent))'
cpp_lib_class(C) :- ( '$cpp_lazy_c'(C) -> true ; '$cpp_lib'(C) -> true ; '$cpp_inst'(C, inst(N, _)), '$cpp_lib'(N) ).   % a LIBRARY class is lazy; a lazy class is not always the library's (0.127: the program's instances are lazy too, '$cpp_lazy_p')
cpp_lib_class(C) :- '$cpp_lib_closure'(C), !.   % A CLOSURE MADE IN A LIBRARY'S WALK (0.201): a generic lambda's call operator template is instantiated where it is called, and its instance took the class's origin -- the program's, for a closure made in a free function template of a header: libc++ 18's `__pstl_transform_reduce' makes `[__transform, __reduce](auto __brick_first, auto __brick_last, _Tp __brick_init) { ... std::move(__transform) ... }', checked as the program's, `move of a non-owner'
cpp_lib_class(C) :- cpp_enclosing(C, E), E \== C, cpp_lib_class(E).   % a NESTED class of a library class is the library's: basic_string's `__rep', whose implicit move constructor was emitted as the program's and checked (`move of a non-owner')
cpp_library_function(Name) :- catch('$cpp_libfn'(Name), _, fail).
cpp_register_lazy([]).
cpp_register_lazy([declare(L, base(_, [class(K, C0, Bases, Ms)]))|Is]) :- !,
    ( cpp_class_item_name(C0, C) -> cpp_class_encloses(C0, C), cpp_lazy_class(L, K, C, Bases, Ms) ; true ), cpp_register_lazy(Is).
cpp_register_lazy([declare(L, base(_, [struct(C, Ms)]))|Is]) :- !, cpp_lazy_class(L, struct, C, [], Ms), cpp_register_lazy(Is).
cpp_register_lazy([function(_, _, _, scoped(_, _), _, _, Body)|Is]) :- Body \== none, !, cpp_register_lazy(Is).   % a member defined out of its class: noted already (cpp_note_hdr_mdefs)
cpp_register_lazy([declaration(_, _, _, [var(scoped([_], _), _, _)])|Is]) :- !, cpp_register_lazy(Is).   % a static data member defined out of its class: the class's static declarations carry its initializer (cpp_static_constructed, 0.101)
cpp_register_lazy([ctor_def(_, _, _, _, _, _)|Is]) :- !, cpp_register_lazy(Is).
cpp_register_lazy([dtor_def(_, _, _, _)|Is]) :- !, cpp_register_lazy(Is).
%% A FREE OPERATOR of a header (a literal operator, <string>'s `operator""s'; a class's `operator==', <thread>'s -- 0.117) is an inline function under its free operator name, declared now and emitted where it is called
cpp_register_lazy([function(L, Sto, Ret, operator(Op), Ps, V, Body)|Is]) :- Body \== none, Op \= conv(_), cpp_free_operator(Op, Ps, N0), !,
    cpp_register_lazy([function(L, Sto, Ret, N0, Ps, V, Body)|Is]).
cpp_register_lazy([function(L, Sto, Ret, N, Ps, V, Body)|Is]) :- atom(N), Body \== none, !,      % an inline function of the header: declared now, emitted (linkonce) where it is called
    cpp_resolved_params(Ps, Ps1), ( Ret = base(_, [auto]) -> Ret1 = Ret ; cpp_type_or_self(Ret, Ret1) ),   % ... DECLARED WITH ITS TYPES RESOLVED: `setiosflags(ios_base::fmtflags)' declared raw, the lowering converted the call's argument to `ios_base::fmtflags' and could not
    cpp_register_([function(L, Sto, Ret1, N, Ps1, V, Body)]), cpp_register_lazy(Is).
cpp_register_lazy([declaration(L, extern, _, Vs)|Is]) :- forall(( member(var(N, T, none), Vs), \+ T = fn(_, _, _) ), cpp_lazy_var(L, N, T)), !, cpp_register_lazy(Is).
cpp_register_lazy([declaration(L, Sto, _, Vs)|Is]) :- Sto \== extern, member(var(_, T, Init), Vs), Init \== none, \+ T = fn(_, _, _), !,
    forall(( member(var(N, T0, Init0), Vs), Init0 \== none ), cpp_lazy_inline_var(L, N, T0, Init0)), cpp_register_lazy(Is).
%% ... AND ONE WITH NO INITIALIZER, which C++ VALUE-INITIALIZES ([dcl.init]/8; a `constexpr' object must be
%% initialized, and none written is that): `inline constexpr __ignore_type ignore;' is `std::ignore', an
%% EMPTY class with nothing to construct, and left a declaration it reached the lowering as an `external
%% global' the link could not find. Only an empty class is taken -- a class with a constructor would have to
%% be constructed, and nothing here is evaluated at compile time.
cpp_register_lazy([declaration(L, Sto, _, Vs)|Is]) :- Sto \== extern, member(var(_, T, none), Vs), \+ T = fn(_, _, _),
    once(catch(cpp_type(T, T1), _, fail)), cpp_class_of_type(T1, C), cpp_empty_class(C), !,   % a refusal in the type is no such variable, and must not take the header's load down with it
    forall(member(var(N, T0, none), Vs), cpp_lazy_inline_var(L, N, T0, init([]))), cpp_register_lazy(Is).
cpp_register_lazy([extern_template(_, I)|Is]) :- !, cpp_note_extern(I), cpp_register_lazy(Is).
cpp_register_lazy([template(L, TPs, concept(L2, N, E))|Is]) :- !, cpp_register_([template(L, TPs, concept(L2, N, E))]), cpp_register_lazy(Is).   % a header's concept joins the concepts ('$cpp_concept'/2, by name)
cpp_register_lazy([I|Is]) :- cpp_register_(I), cpp_register_lazy(Is).
cpp_resolved_params([], []).
cpp_resolved_params([param(T0, N, D)|Ps], [param(T, N, D)|Qs]) :- !, cpp_type_or_self(T0, T), cpp_resolved_params(Ps, Qs).
cpp_resolved_params([param(T0, N)|Ps], [param(T, N)|Qs]) :- !, cpp_type_or_self(T0, T), cpp_resolved_params(Ps, Qs).
cpp_resolved_params([P|Ps], [P|Qs]) :- cpp_resolved_params(Ps, Qs).
%% A HEADER'S INLINE VARIABLE -- C++17's, DEFINED in the header with its initializer, which no shipped library
%% exports: libc++'s digit tables, `__digits_base_10', `__pow10_64' -- is emitted by the program that names it, a
%% `linkonce' global as a header's inline function is emitted where it is called, under its own name; the
%% initializer's items desugared (constants, folded). Named through the summary alone it was an `external global'
%% and the link named five of them.
cpp_lazy_inline_var(L, N, T0, Init0) :- \+ cpp_instance_done(N), !, cpp_instance_note(N, inline_var),
    cpp_type(T0, T1),
    (   cpp_has_auto(T1) -> cpp_init_expr(Init0, Init1), ( cpp_auto_init_of(T1, Init1, IT), IT \== unknown -> cpp_auto_deduce(T1, IT, T) ; cpp_refuse(L, auto_inline_var(N)) )   % C++20's customization points, `inline constexpr auto iter_move = __iter_move::__fn{}': the auto deduced from the initializer, where it reached the lowering as `auto'
    ;   T = T1, Init1 = none ),
    (   cpp_class_of_type(T, C), cpp_empty_class(C) -> Init = init([])   % A GLOBAL OF AN EMPTY CLASS IS ITS ZERO BYTES, its constructor not run: a TAG -- `inline constexpr nullopt_t nullopt{nullopt_t::__secret_tag{}, nullopt_t::__secret_tag{}}', `in_place', `piecewise_construct' -- has nothing to construct, and this compiler runs no dynamic initialization
    ;   Init1 \== none -> Init = Init1
    ;   cpp_init_expr(Init0, Init2), ( Init2 = init(_), cpp_class_of_type(T, C2), cpp_agg_constant(C2, Init2, Init3) -> Init = Init3 ; cpp_inline_const(T, Init2, Init) -> true ; Init = Init2 ) ),   % an aggregate's list completed by its defaults (cpp_agg_constant)
    ccl_declare(N, T), nb_getval('$cpp_gvar', G), nb_setval('$cpp_gvar', [N-N|G]),
    ( atom(N), Init \== none, T = base(Qs, _), memberchk(const, Qs), catch(cpp_eval_agg_kind(T, _), _, fail) -> atom_concat('$cpp_gagg:', N, GK), nb_setval(GK, agg(T, Init, global)) ; true ),   % A HEADER'S CONSTANT AGGREGATE is a value for the evaluator (0.164), as the program's own is (cpp_fold_const_inits_): `inline constexpr __fields __fields_integral{...}', which every integer's format spec is parsed against
    ( atom(N), T = base(Qf, _), ( memberchk(const, Qf) ; memberchk(constexpr, Qf) ), ( Init = init([item([], FI)]) -> true ; FI = Init ), FI \== none, FI \= init(_), catch(cpp_eval_float_kind(T, _), _, fail), cpp_eval_note_flt(T, FI, FV) -> atom_concat('$cpp_gflt:', N, FK), nb_setval(FK, FV) ; true ),   % a floating one's value (1.6.300): `constexpr double tau = 2 * std::numbers::pi;' was no constant in every version
    cpp_as_lib(yes, cpp_add_instance_items([declaration(L, linkonce, T, [var(N, T, Init)])])).
cpp_lazy_inline_var(_, _, _, _).
%% ... a constexpr integer's that a call gives (1.6.289): `inline constexpr size_t dynamic_extent = numeric_limits<size_t>::max();' was `not lowered yet: global_init(call(...))' where a program named it
cpp_inline_const(T, E, int(V)) :- compound(E), cpp_term_mentions_functor(E, call), catch(( ccl_resolve_type(T, RT), RT = base(Q, Ss), ( memberchk(const, Q) ; memberchk(constexpr, Q) ), \+ ( member(S, Ss), compound(S) ), ccl_is_arith(RT), \+ ir_fp_global(RT, _) ), _, fail), catch(cpp_ce_value(cast(T, E), V), _, fail), ( integer(V) ; V = big(_) ), !.
cpp_init_expr(init(Items), init(Items1)) :- !, findall(item(D, V1), ( member(item(D, V0), Items), once(cpp_init_expr(V0, V1)) ), Items1).   % ONE walk per item (0.112): a template-id's call has two answers, and the list of a static `array' was doubled
cpp_init_expr(E0, E) :- cpp_expr(none, E0, E).
%% A LIBRARY HEADER'S EXTERN GLOBAL is DEFINED IN THE SHIPPED BINARY and reached by the symbol that binary
%% exports, as a declared-only function has been since 0.61: `extern ostream cout;' inside `std::__1' is
%% `_ZNSt3__14coutE' -- `_ZN', the namespace path, the length-prefixed name, `E', and no parameters. Its name HERE
%% is that symbol, so nothing has to rewrite the call; the declaration is emitted once and the linker finds it.
cpp_lazy_var(L, N, T0) :- cpp_mangled_var(N, Name), \+ cpp_instance_done(Name), !,
    cpp_instance_note(Name, mangled),
    ( catch(cpp_type(T0, T), _, fail) -> true ; T = T0 ),
    ( catch(cpp_class_of_type(T, _), _, fail) -> true ; true ),   % ITS CLASS REGISTERED, its struct emitted (0.202): `std::nothrow' handed to `operator new(std::size_t, const std::nothrow_t &)' calls no member of its class, and the lowering met the raw class
    ccl_declare(Name, T), nb_getval('$cpp_gvar', G), nb_setval('$cpp_gvar', [N-Name|G]),
    cpp_as_lib(yes, cpp_add_instance_items([declaration(L, extern, T, [var(Name, T, none)])])).
cpp_lazy_var(_, _, _).
cpp_mangled_var(N, Name) :- atom(N), \+ cpp_c_name(N), cpp_hdr_ns(N, Path), Path = [_|_], ccl_byte_length(N, NL),
    (   Path == [std] -> atomic_list_concat(['_ZSt', NL, N], Name)   % DIRECTLY IN std an unscoped name, `_ZSt7nothrow' (0.202; the Itanium ABI's <unscoped-name>): libc++ declares `std::nothrow' in the unversioned namespace, and `_ZNSt7nothrowE' named nothing at the link
    ;   cpp_mangle_ns(Path, NsText), atomic_list_concat(['_ZN', NsText, NL, N, 'E'], Name) ).
%% ... and the name a program writes is that symbol, the header's items loaded on the first ask as a function's are
cpp_global_var(N, Name) :- nb_getval('$cpp_gvar', G), memberchk(N-Name, G), !.
cpp_global_var(N, Name) :- atom(N), cpp_hdr_item(N, _), cpp_hdr_load(N), nb_getval('$cpp_gvar', G), memberchk(N-Name, G), !.
cpp_global_var(N, N) :- atom(N), catch('$cpp_ns_own'(N), _, fail), ccl_gdeclared(N, _), !.   % the program's own, renamed by cpp_ns_resolve
%% a namespace-scope object whose class has an operator(): a header's (loaded on the first ask) or the program's own
cpp_callable_global(F, Name, C) :- atom(F), \+ cpp_local(F),
    ( cpp_global_var(F, Name) -> true ; ccl_gdeclared(F, T0), \+ T0 = fn(_, _, _) -> Name = F ),
    ccl_type_of(id(Name), T), T \== unknown, cpp_class_of_type(T, C), cpp_has_member(C, operator('()')), !.
cpp_object_call(Name, C, As, E) :- cpp_method_on(id(Name), C, operator('()'), As, MN, Hops), !, cpp_op_call(id(Name), C, MN, Hops, As, E).   % 1.6.56's rule of its references (cpp_object_lref_check/3); a reference's by the table (1.6.214)
cpp_object_call(Name, _, As, _) :- cpp_object_call_words(id(Name), As, W), cpp_refuse_prog(W).   % none takes the call (1.6.214): `gd("z")' over a base's operator()(int) was `not lowered yet: phase(desugaring)'
%% a lazy class: registered, its struct emitted, its members emitted as they are first used (the standard's rule for a
%% template's members; a library class's methods are hundreds, a program uses three)
cpp_lazy_class(_, _, _, _, none) :- !.                                                   % `class bad_alloc;': nothing to register or emit
cpp_lazy_class(L, K, C, Bases, Ms0) :-
    ( cpp_class_l(C, _) -> true
    ; asserta('$cpp_lazy_c'(C)),
      cpp_member_defs(C, C, [], Ms0, Ms),                                                 % the members DEFINED out of the class: their bodies, as an instance takes them
      ( cpp_isolated(( cpp_register_class(K, L, C, Bases, Ms), cpp_item(declare(L, base([], [class(K, C, Bases, Ms)])), Items) )) -> true ; cpp_refuse(L, class_not_emitted(C)) ),
      cpp_add_instance_items(Items), cpp_load_member_classes(Items) ).
%% A LAZY CLASS'S MEMBER OF A HEADER'S CLASS LOADS THAT CLASS (1.6.68; [class.mem]/9, a member's type is complete): a header's
%% class is registered where it is first named (cpp_class/2, cpp_hdr_load/1), and a member's type named it in no walk, so the
%% layout found no size for it and laid the member nowhere (ccl_members_layout_/8 skips one that has none) -- libc++'s
%% `std::runtime_error' and `std::logic_error', whose `__imp_' is a `std::__libcpp_refstring', were 8 bytes where clang++ lays
%% 16, and a local object of one overran its slot: `std::runtime_error r("x");' died of SIGSEGV. The class of each member that
%% the class's struct lays by value, an array's element too, is asked as a class now, which loads it and emits its struct
cpp_load_member_classes(Items) :-
    forall(( member(declare(_, base(_, [struct(_, Ms)])), Items), is_list(Ms), member(member(T, _, _), Ms), cpp_member_class_name(T, X) ),
           ( catch(cpp_class(X, _), _, true) -> true ; true )).
cpp_member_class_name(arr(_, T), X) :- !, cpp_member_class_name(T, X).
cpp_member_class_name(base(_, [typedef(X)]), X) :- atom(X), \+ catch('$cpp_cls'(X, _), _, fail).
%% ... and so does a type that sizeof or alignof names (cpp_expr/3)
cpp_load_type_class(T) :- cpp_inst_wanted(T), ( cpp_member_class_name(T, X), catch(cpp_class(X, _), _, true) -> true ; true ).
cpp_is_lazy(C) :- ( '$cpp_lazy_c'(C) ; '$cpp_lazy_p'(C) ), !.
cpp_lazy_lib(C, Lib) :- ( cpp_lib_class(C) -> Lib = yes ; Lib = no ).   % what a lazy class's member is emitted as: the library's (unchecked) or the program's (checked)
%% A LIBRARY TEMPLATE'S INSTANCE IS LAZY. A class instance used to emit every member function it has, so
%% `std::vector<int> v; v.push_back(1);' compiled vector's hundred members and stopped at the first one this compiler
%% could not take -- `__swap_allocator', reached through a `swap' the program never calls. A library header's plain
%% class already emitted members only as they were named (cpp_use_member); an instance of a library template does so
%% too now, which is what the standard says a template instantiates. THE PROGRAM'S OWN TEMPLATES ARE LAZY TOO (0.127,
%% [temp.inst]/3: a member is instantiated where it is used), marked apart ('$cpp_lazy_p') so their members are emitted and
%% CHECKED as the program's: eager, a member nothing called was walked over every argument, and `D<Q>::sum()' naming
%% `this->x' over a Q without x, or `T::no_such_function()' in a member never called, refused the program.
cpp_lazy_instance(yes, Name) :- \+ cpp_is_lazy(Name), !, asserta('$cpp_lazy_c'(Name)).
cpp_lazy_instance(prog, Name) :- \+ cpp_is_lazy(Name), !, asserta('$cpp_lazy_p'(Name)).
cpp_lazy_instance(_, _).
cpp_incomplete_arg(base(_, [typedef(X)])) :- atom(X), ( '$cpp_inst'(X, _) ; '$cpp_iname'(_, _, X) ), \+ '$cpp_cls'(X, _).
%% a member of a lazy class, first used: its function emitted now
cpp_use_member(C, Name) :- cpp_unev_off(Name),
    (   cpp_is_lazy(C), \+ cpp_instance_done(Name), \+ cpp_making(Name),
        cpp_class(C, cls(Base, _, Ms, _, Defaults, _)), cpp_lazy_pick(C, Ms, Name, M)   % THE ONE WHOSE REQUIRES-CLAUSE HOLDS (0.136): two constructors of one signature share a name
    ->  ( cpp_body_waits(C, Name, M) -> true ; cpp_make_lazy(Name, C, Base, Defaults, M) )                    % lazy: a header's
    ;   true ).
%% ... and NOTED only once it is EMITTED, as a member template's instance is (cpp_make_member): the emission can
%% run inside another candidate's signature check, whose catch rejects that candidate and leaves the note behind.
%% `std::vector<std::string>' lost `basic_string''s move constructor exactly so.
%% ... AND A MEMBER OF AN INSTANCE OVER A CLASS THAT IS DEFINED FURTHER DOWN WAITS FOR IT (1.6.267; [temp.inst]/4, [temp.point]/8): `class Tok; struct Pr { std::map<int, Tok> mp; ... };' before Tok's
%% definition asked for the tree's functions as Pr was registered, and their bodies destroyed no Tok, since none was known to have a destructor: each value of the map stayed, with no word. A function whose
%% result is deduced is made at once
cpp_body_waits(C, Name, M) :- cpp_pends(C), nb_getval('$cpp_fns_walked', no), \+ ( M = method(_, _, Ret, _, _, _, _), cpp_has_auto(Ret) ), ccl_declared(Name, fn(_, _, _)), !,
    ( '$cpp_use_wait'(C, Name) -> true ; assertz('$cpp_use_wait'(C, Name)) ).
%% ... an instance over a class that is to come
cpp_pends(C) :- '$cpp_fwd_def'(X), \+ '$cpp_cls'(X, _), atom(C), sub_atom(C, _, _, _, X), !.
%% ... those that wait for no other class, once a class is registered
cpp_uses_waited(X) :- findall(C-N, ( '$cpp_use_wait'(C, N), sub_atom(C, _, _, _, X) ), Ws), forall(( member(C-N, Ws), retract('$cpp_use_wait'(C, N)) ), cpp_use_member(C, N)).
cpp_make_lazy(Name, C, Base, Defaults, M) :-
    cpp_trace(make_lazy(Name)),                                                                             % which member, for the loop: what a program pulls in is read off these
    nb_getval('$cpp_making', M0), ( cpp_class_spec_own(C) -> nb_setval('$cpp_spec_own', yes) ; true ), cpp_inst_asked(Name, M0), nb_setval('$cpp_making', [Name|M0]), arg(1, M, ML), ( M = method(_, _, _, MN, _, _, _) -> MK = MN ; functor(M, MK, _) ), cpp_lib_enter(Name, m(C, MK), ML, AL),
    cpp_lazy_lib(C, Lib),
    (   catch(\+ \+ cpp_rc_inst(lib(Lib), cpp_lazy_emit(C, MK, M0, cpp_as_lib(Lib, ( cpp_isolated(cpp_in_class(C, cpp_member_fns([M], C, Base, Defaults, Fns))), cpp_add_instance_items(Fns) )))),   % inside `\+ \+': the member's items go to the facts, its walk is reclaimed
              E, ( nb_setval('$cpp_making', M0), ( cpp_lazy_typed(Name, M0, M, E) -> true ; cpp_lib_frame(E, m(C, MK), ML, AL), throw(E) ) ))
    ->  nb_setval('$cpp_making', M0), ( nonvar(E) -> true ; cpp_instance_note(Name, C), cpp_note_unev(Lib, Name) )
    ;   nb_setval('$cpp_making', M0), cpp_refuse(0, member_not_emitted(Name)) ).
%% ... a class template's member, whose instances ask one another without end too (1.6.285, cpp_fn_deep/2)
cpp_lazy_emit(C, MK, M0, G) :- ( cpp_lib_class(C) -> true ; ( catch('$cpp_inst'(C, inst(N, _)), _, fail) -> true ; N = C ), cpp_fn_deep(m(N, MK), M0) ), call(G).
%% ... in an unevaluated operand its declared type is all that is asked, whatever its body does (1.6.214, cpp_typed_only/3)
cpp_lazy_typed(Name, M0, M, E) :- nonvar(E), E = error(not_lowered(_), _), cpp_only_typed(M0), \+ ( M = method(_, _, Ret, _, _, _, _), cpp_has_auto(Ret) ), ccl_declared(Name, FT), FT = fn(_, _, _), !, ( '$cpp_typed'(Name, _) -> true ; assertz('$cpp_typed'(Name, FT)) ), retractall('$cpp_inst_at'(Name, _, _)), cpp_trace(typed_only(Name)).
cpp_member_mangled(C, method(_, Qs, _, M, Ps, _, _), Name) :- cpp_mangle_q(C, M, Qs, Ps, Name).
cpp_member_mangled(C, ctor(_, _, Ps, _, _), Name) :- cpp_mangle(C, C, Ps, Name).
cpp_member_mangled(C, dtor(_, _, Body), Name) :- cpp_dtor_name(C, Body, Name).
%% A DESTRUCTOR A LIBRARY HEADER DECLARES AND THE SHIPPED LIBRARY DEFINES -- `virtual ~ios_base();', `~locale();' --
%% is called by its Itanium name, as a declared-only function is (0.61): `_ZN', the namespace path, the class's
%% nested name (a nested class by its segments, locale::facet), `D1Ev' -- the complete-object destructor, the one a
%% delete calls before its free, and the same code as the base-object one for a class without virtual bases. A
%% template instance's keeps its own name: its body is in the header and compiled here. Two symbols short of a
%% running `std::cout << "hello"', the link named exactly these.
cpp_dtor_name(C, none, Name) :- atom(C), cpp_lib_class(C), cpp_class_scope(C, Path, Chain), catch(cpp_ita_function(Path, Chain, '$dtor', [], [], false, Name), _, fail), !.
cpp_dtor_name(C, _, Name) :- atomic_list_concat([C, '.dtor.0'], Name).
%% ... AND A BASE SUB-OBJECT IS DESTROYED BY THE BASE-OBJECT DESTRUCTOR, the Itanium ABI's `D2' (0.252): the same code
%% as `D1' where the class has no virtual base, and on ELF one symbol, clang's alias -- but a Mach-O library keeps two, and
%% the complete-object one of an ABSTRACT class, which no complete object can call, is a trap there: `ud2'. libc++'s
%% `__assoc_sub_state' destroyed its `__shared_count' base, and `monotonic_buffer_resource' its `memory_resource', through
%% `D1', and on the Mac each died of SIGILL (stdfuture.cpp, stdpmr.cpp). A class with a virtual base keeps its `D1': its
%% `D2' takes the VTT (cpp_nv_dtor/4 names its base-variant form).
cpp_base_dtor_name(C, N1, N2) :- atom(N1), sub_atom(N1, 0, _, _, '_ZN'), atom_concat(P, 'D1Ev', N1), cpp_vbases_of(C, Vs), Vs == [], !, atom_concat(P, 'D2Ev', N2).
cpp_base_dtor_name(_, N, N).
%% a header's items: its templates registered, its classes registered AND emitted into the unit (once), as an instance is
%% (a library header's summary carries names, not bodies: libc++'s templates do not instantiate yet)
cpp_register_header([]).
cpp_register_header([declare(L, base(_, [class(K, C0, Bases, Ms)]))|Is]) :- cpp_class_item_name(C0, C), !,
    (   cpp_class_l(C, _) -> true
    ;   cpp_class_encloses(C0, C),
        cpp_hdr_pre_apart(C, cpp_isolated(( cpp_register_class(K, L, C, Bases, Ms), cpp_item(declare(L, base([], [class(K, C, Bases, Ms)])), Items) ))), cpp_add_instance_items(Items) ),
    cpp_register_header(Is).
cpp_register_header([namespace(_, _, Js)|Is]) :- !, cpp_register_header(Js), cpp_register_header(Is).
cpp_register_header([declare(L, base(Q, [struct(N, Ms)]))|Is]) :- atom(N), Ms \== none, \+ '$cpp_promoted'(N), \+ cpp_class_l(N, _), cpp_struct_promotes(N, Ms), !,   % a header's plain struct promoted (cpp_struct_promotes): emitted with the header's classes
    assertz('$cpp_promoted'(N)), cpp_trace(promoted(N)), cpp_register_header([declare(L, base(Q, [class(struct, N, [], Ms)]))|Is]).
cpp_register_header([I|Is]) :- cpp_note_fns([I]), cpp_register_([I]), cpp_register_header(Is).
%% A HEADER CLASS'S STATIC MEMBERS ARE INITIALIZED AT THE CLASS'S PLACE among the header's variables (0.192), as clang
%% orders a unit's inline variables by their definitions: the class is emitted at its registration, and the guarded
%% initializations its emission adds are set apart, `'$cpp_hdr_pre'(C, Ss)', until cpp_header_fns meets the class
cpp_hdr_pre_apart(C, G) :- nb_getval('$cpp_ginit_pre', P0), nb_setval('$cpp_ginit_pre', []),
    (   catch(G, E, ( nb_setval('$cpp_ginit_pre', P0), throw(E) ))
    ->  nb_getval('$cpp_ginit_pre', Ps), nb_setval('$cpp_ginit_pre', P0), ( Ps == [] -> true ; assertz('$cpp_hdr_pre'(C, Ps)) )
    ;   nb_setval('$cpp_ginit_pre', P0), fail ).
%% a function the program's own header DEFINES (a body, no template): emitted with the header's classes, linkonce, once
%% -- an included unit's items are not the includer's, so an inline `int twelve() { return 12; }' was declared and never
%% defined, and the link named it
cpp_header_fns([]).
cpp_header_fns([namespace(_, _, Js)|Is]) :- !, cpp_header_fns(Js), cpp_header_fns(Is).
cpp_header_fns([declare(_, base(_, [S]))|Is]) :- ( S = class(_, C0, _, _), cpp_class_item_name(C0, C) ; S = struct(C, _), atom(C) ), retract('$cpp_hdr_pre'(C, Ps)), !,   % a class's static members at its place (cpp_hdr_pre_apart/2)
    cpp_ginit_pre_put(Ps), cpp_header_fns(Is).
cpp_header_fns([I|Is]) :- I = function(_, _, _, N, _, _, B), atom(N), B \== none, \+ '$cpp_hdrfn'(N), !,
    assertz('$cpp_hdrfn'(N)),
    ( cpp_isolated(cpp_item(I, Items)) -> cpp_add_instance_items(Items) ; cpp_trace(header_fn_not_emitted(N)) ),
    cpp_header_fns(Is).
cpp_header_fns([I|Is]) :- cpp_hdr_member_def(I), !,   % ... A MEMBER IT DEFINES OUT OF ITS CLASS (1.6.149): `inline int Ink::a() const { ... }' and `inline
    ( cpp_isolated(cpp_item(I, Items)) -> cpp_add_instance_items(Items) ; cpp_trace(header_fn_not_emitted(I)) ),   % Ink::Ink(int k) : c(k) {}' were never emitted, and
    cpp_header_fns(Is).                                                                                            % a call of one or the class's table named a symbol that no unit defined
cpp_header_fns([I|Is]) :- I = declaration(_, Sto, _, [var(N, T, _)|_]), Sto \== extern, T \= fn(_, _, _), \+ '$cpp_hdrfn'(var(N)), !,   % ... AND A VARIABLE IT DEFINES (0.192): an inline one linkonce, initialized and destroyed once (cpp_ginit_add/3), a const one the unit's own -- it was defined nowhere, and `inline Cnt gc(5);' in a header was an undefined symbol at the link
    assertz('$cpp_hdrfn'(var(N))),
    ( cpp_isolated(cpp_item(I, Items)) -> cpp_add_instance_items(Items) ; cpp_trace(header_var_not_emitted(N)) ),
    cpp_header_fns(Is).
cpp_header_fns([static_assert(L, E, Msg)|Is]) :- !, cpp_static_assert(none, L, E, Msg), cpp_header_fns(Is).   % ... AND ITS static_assert (1.6.196; [dcl.pre]/6): one that fails in the program's own header stops the build at its line; it was passed over, the program's own check of a size with no word
cpp_header_fns([_|Is]) :- cpp_header_fns(Is).
cpp_hdr_member_def(function(_, _, _, scoped(_, _), _, _, B)) :- B \== none.
cpp_hdr_member_def(ctor_def(_, _, _, _, _, B)) :- B \== none.
cpp_hdr_member_def(dtor_def(_, _, _, B)) :- B \== none.
cpp_ginit_pre_put(Ps) :- nb_getval('$cpp_ginit_pre', P0), append(P0, Ps, P1), nb_setval('$cpp_ginit_pre', P1).
