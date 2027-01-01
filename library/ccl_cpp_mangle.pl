%% ccl_cpp_mangle.pl -- the Itanium mangler: the names of what a library header only declares, the substitutions, the
%% nested names and the template instances, a function template's arguments by its parameters. A part of the C++
%% desugaring that ccl_cpp.pl loads (0.223): its rules as they stood there, in their order.

%% ---- ITANIUM NAME MANGLING, for what a library header only DECLARES --------------------------
%% libc++ declares `std::__libcpp_verbose_abort(const char *, ...)' and ships its definition in
%% libc++.dylib as `_ZNSt3__122__libcpp_verbose_abortEPKcz'. This compiler emits every name it DEFINES
%% unmangled -- its own C-shaped symbols, and nothing else knows them -- but a name it only CALLS must be
%% the one the library exports. So a function that a library header declares and never defines, and that
%% is not `extern "C"', is called by its Itanium name: _ZN, the namespace path (St for std), the name
%% length-prefixed, E, then the parameters.
%% WHAT IS NOT MANGLED, and stays its plain name so the linker says so rather than a wrong symbol: a
%% class-typed parameter (this compiler's class names are its own mangling, not C++'s), a type no code
%% below encodes, and ANY signature whose substitutable components repeat -- Itanium writes the second
%% occurrence of a component as S_, S0_ ... and a straight re-encoding would be a different symbol.
%% THE PROGRAM'S OWN FUNCTION'S ITANIUM NAME (1.6.140, cpp_note_itas/2): at file scope `_Z' and the unscoped name, in a
%% namespace `_ZN', the path, the name and `E'; then the parameters, as the library's names are spelled
cpp_program_ita(Path, F, Ps, V, Name) :- atom(F), nb_current('$ccl_mv_names', Ms), Ms \== [], member(F-mv(B, Sfx, Of), Ms),   % a version's, `_Z1fv.avx2' (1.6.214, library(ccl_mv))
    ( Of == same -> cpp_program_ita_(Path, B, Ps, V, N0) ; Of = of(Ps1, V1) -> cpp_program_ita_(Path, B, Ps1, V1, N0) ; Of = sig(Ps1, V1), cpp_program_ita_(Path, B, Ps, V, N0), cpp_program_ita_(Path, B, Ps1, V1, N1), N1 == N0 ), !, atom_concat(N0, Sfx, Name).
cpp_program_ita(Path, F, Ps, V, Name) :- cpp_program_ita_(Path, F, Ps, V, Name).
cpp_program_ita_([], F, Ps, V, Name) :- !, cpp_ita_member_text(F, Ps, MText), cpp_ita_params(Ps, V, [], PText, _), atomic_list_concat(['_Z', MText, PText], Name).
cpp_program_ita_(Path, F, Ps, V, Name) :- Path \= [std|_], cpp_ita_function(Path, [], F, [], Ps, V, Name).
cpp_mangled_name(F, Ps, Name) :-
    atom(F), \+ cpp_c_name(F), \+ cpp_header_c_name(F), '$cpp_fn'(F, _, Ps, no, decl(_, V)),   % ... NOR A NAME THE C LIBRARY DECLARES (0.117): the index lists a name's paths in the order the headers were read, `remove' as `[std, __1]' (the algorithm's template) before `c' (stdio.h's) when <fstream> comes before <cstdio>, and the plain declaration -- stdio's -- was called as `std::remove(const char *)', a symbol no library has
    cpp_hdr_ns(F, Path), Path = [_|_],
    ( cpp_ita_function(Path, [], F, [], Ps, V, Name) -> true
    ; once(catch(cpp_resolved_params(Ps, Ps1), _, fail)), cpp_ita_function(Path, [], F, [], Ps1, V, Name) ).   % A CLASS-TYPED PARAMETER spelled through its alias, resolved first (0.108): `std::stoi(const string &, size_t * = nullptr, int = 10)' is `_ZNSt3__14stoiERKNS_12basic_stringIcNS_11char_traitsIcEENS_9allocatorIcEEEEPmi', and unresolved the call kept the plain name the link could not find
%% ---- THE ITANIUM MANGLER, ITS SECOND HALF (0.73): substitutions, nested names, template instances ----------
%% What 0.61 spelled -- a free function's `_ZN' + namespace + name + `E' + builtin parameters, refusing any
%% repeat -- is spelled here with the ABI's SUBSTITUTION TABLE threaded through: every prefix, every nested name
%% and every non-builtin type is a candidate in the order it is met, and its second occurrence is `S_', `S0_',
%% `S1_' ... (base 36 past the first). A class is a NESTED NAME, `N <prefix> <len>name E' (`St' for std, never a
%% candidate itself; `St3__1' is one); a template instance a `<len>name I <args> E' whose template-name prefix and
%% whose template-id are candidates in turn; a member's own nested name is the class chain as a PREFIX, its levels
%% candidates, then the member. libc++'s own symbols are the test: `_ZNSt3__114__num_put_base18__identify_paddingE
%% PcS1_RKNS_8ios_baseE' (the second `Pc' is `S1_', the class-typed parameter `RKNS_8ios_baseE') and
%% `_ZNKSt3__15ctypeIcE9do_narrowEcc' (`K' for a const method, the specialization as a prefix). What this compiler
%% has no spelling for -- a function pointer, a non-type template argument, an operator, an array -- FAILS, and the
%% member keeps its own name for the linker to name.
cpp_ita_function([std], [], F, _, Ps, V, Name) :- !,                                       % a function directly in std is UNSCOPED: `_ZSt19uncaught_exceptionsv', no N...E
    cpp_ita_member_text(F, Ps, MText), cpp_ita_params(Ps, V, [], ParamText, _), atomic_list_concat(['_ZSt', MText, ParamText], Name).
cpp_ita_function(Path, Chain, F, Qs, Ps, V, Name) :-
    cpp_ita_cv(Qs, CV), cpp_ita_refq(Qs, RQ),   % ITS REF-QUALIFIER (1.6.146; <nested-name> ::= N [<CV-qualifiers>] [<ref-qualifier>]): `take() &&' is `_ZNO1W4takeEv' and `take() &' `_ZNR1W4takeEv', which 1.6.140 named both `_ZN1W4takeEv', LLVM's `invalid redefinition'
    cpp_ita_prefix(Path, Chain, [], PText, Subs1),
    cpp_ita_member_subs(F, Ps, Subs1, MText, Subs2),
    cpp_ita_params(Ps, V, Subs2, ParamText, _),
    atomic_list_concat(['_ZN', CV, RQ, PText, MText, 'E', ParamText], Name).
%% A CONVERSION FUNCTION'S NAME IS `cv' AND ITS TYPE (1.6.147; <operator-name> ::= cv <type>): `operator int() const' is
%% `_ZNK1PcviEv', its type a candidate of the substitutions after the prefix's
cpp_ita_member_subs(operator(conv(T)), _, Subs0, Text, Subs) :- !, cpp_ita_type(T, Subs0, _, TT, Subs), atom_concat(cv, TT, Text).
cpp_ita_member_subs(F, Ps, Subs, Text, Subs) :- cpp_ita_member_text(F, Ps, Text).
%% A MEMBER OF A LOCAL CLASS OR OF A CLOSURE (1.6.148; Itanium 5.1.6, <local-name> ::= Z <function encoding> E <entity name>):
%% the class's local name of 0.236 (cpp_lenc/4, cpp_lent/4), its entity the prefix of a nested name and a candidate of the
%% substitutions under its whole local name, as a parameter of its type names it -- `_ZZ1fiENK3Loc2eqERKS_', a closure's call
%% operator `_ZZ4mainENK3$_0clEi', a mutable one's no `K'; a class or a closure at file scope or in an inline variable none
%% ... and a closure's of an inline variable, of a default member initializer and of a default argument (1.6.196; cpp_lent_in/7)
cpp_ita_local_member(C, M, Qs, Ps, V, Sym) :- '$cpp_lname'(C, Encl, Ent), Encl \== none,
    cpp_ita_cv(Qs, CV), cpp_ita_refq(Qs, RQ), cpp_lent_in(C, Encl, Ent, [], Pre, NT, S3),
    cpp_ita_member_subs(M, Ps, S3, MText, S4), cpp_ita_params(Ps, V, S4, PT, _),
    atomic_list_concat(['_Z', Pre, 'N', CV, RQ, NT, MText, 'E', PT], Sym).
%% a local entity as the prefix of a nested name: what stands before the `N' -- `Z <encoding> E', a default argument's `d_' too -- and
%% the entity, after its variable's or member's prefix, the whole a candidate
cpp_lent_in(C, none, gnum(W), Subs0, '', NT, Subs) :- !, cpp_lgnum(C, W, Subs0, P, T, Subs1), atom_concat(P, T, NT), cpp_ita_note(NT, Subs1, Subs).
cpp_lent_in(C, none, Ent, Subs0, '', NT, Subs) :- !, cpp_lent(C, Ent, Subs0, NT, Subs1), cpp_ita_note(NT, Subs1, Subs).
cpp_lent_in(C, var(V), Ent, Subs0, '', NT, Subs) :- !, cpp_lvar_prefix(V, Subs0, PT, Subs1), cpp_lent(C, Ent, Subs1, T, Subs2), atom_concat(PT, T, NT), cpp_ita_note(NT, Subs2, Subs).
cpp_lent_in(C, Encl, Ent, Subs0, Pre, NT, Subs) :- cpp_lencl(Encl, Subs0, Pre, Subs1), cpp_lent(C, Ent, Subs1, NT, Subs2), atom_concat(Pre, NT, C0), cpp_ita_note(C0, Subs2, Subs).
%% `Z <encoding> E', and `d [<number>] _' of a default argument, its parameter counted from the last (<local-name>; 1.6.196)
cpp_lencl(darg(F, K), Subs0, Text, Subs) :- !, cpp_lenc(F, Subs0, ET, Subs), cpp_lnum(K, KT), atomic_list_concat(['Z', ET, 'Ed', KT, '_'], Text).
cpp_lencl(F, Subs0, Text, Subs) :- cpp_lenc(F, Subs0, ET, Subs), atomic_list_concat(['Z', ET, 'E'], Text).
%% ---- A FUNCTION TEMPLATE'S INSTANCE THE SHIPPED LIBRARY DEFINES (0.61's and 0.73's named not-done item) ----
%% libc++ declares `template <class _Comp, class _RandomAccessIterator> void __sort(_RandomAccessIterator,
%% _RandomAccessIterator, _Comp);' with NO BODY ANYWHERE and compiles the instances into libc++.dylib, listing
%% them `extern template ... __sort<__less<int>&, int*>' -- which is what every `std::sort' of an arithmetic type
%% calls. Such an instance is named by its Itanium symbol, and a function TEMPLATE's differs from a plain
%% function's in three places: the nested name carries the TEMPLATE-ID (`_ZN St3__1 6__sort I <args> E E', the
%% template-PREFIX a substitution candidate and the function's own template-args never one), the
%% bare-function-type that follows a template-id begins with the RETURN TYPE, and a parameter written as one of
%% the template's own parameters is `T_' for the first, `T0_' for the second (decimal, where a substitution is
%% base 36), each a candidate of its own: `_ZNSt3__16__sortIRNS_6__lessIiiEEPiEEvT0_S5_T_'.
cpp_ita_fn_instance(F, TPs, B, Ret, Ps, V, Name) :-
    atom(F), \+ cpp_c_name(F), cpp_hdr_ns(F, Path), Path = [_|_],
    cpp_ita_tparams(TPs, 0, Refs), cpp_ita_bound_args(TPs, B, Args),
    nb_setval('$cpp_ita_tps', Refs),
    (   cpp_ita_fn_inst_(Path, F, TPs, Args, Ret, Ps, V, Name0) -> nb_setval('$cpp_ita_tps', []), Name = Name0
    ;   nb_setval('$cpp_ita_tps', []), cpp_lenc_with_pattern(Refs, Ps, cpp_ita_fn_inst_(Path, F, TPs, Args, Ret, Ps, V, Name)) ).   % ... in the pattern's words where its types are template-ids over the parameters (1.6.290): `__from_chars_result<_Fp> __from_chars_floating_point(...)', `std::from_chars' of a double
cpp_ita_fn_inst_(Path, F, TPs, Args, Ret, Ps, V, Name) :-
    cpp_ita_ns(Path, '', '', [], C0, T0, Subs1),
    cpp_ita_fseg(F, Ps, L, F1), atomic_list_concat([C0, L, F1], C1),
    cpp_ita_level(C1, T0, L, F1, Subs1, T1, Subs2),                                          % the template-prefix, a candidate
    cpp_ita_fn_targs(TPs, Args, Subs2, AText, Subs3),                                       % each argument by its parameter (0.221)
    cpp_ita_type(Ret, Subs3, _, RText, Subs4),                                              % the RETURN TYPE, which only a template's encoding carries
    cpp_ita_params(Ps, V, Subs4, PText, _),
    atomic_list_concat(['_ZN', T1, 'I', AText, 'EE', RText, PText], Name).
%% ... AND THE PROGRAM'S OWN TEMPLATE'S INSTANCE (1.6.132), which this compiler emits under a name of its own: at file scope the
%% name is unscoped, `_Z5twiceIiET_S0_' -- the template's name a candidate, no `N ... E' --, in a namespace nested as above
cpp_ita_own_fn_instance(F, TPs, B, Ret0, Ps0, V, Name) :- atom(F), cpp_plain_ns_name(F, N, NP), cpp_ita_enif_inst(B, Ret0, Ps0, Ret, Ps),
    cpp_ita_tparams(TPs, 0, Refs), cpp_ita_bound_args(TPs, B, Args),
    cpp_lenc_with_pattern(Refs, Ps, cpp_ita_own_fn_inst_(NP, N, TPs, Args, Ret, Ps, V, Name)).   % in the pattern's words (1.6.171): a template-id over a value parameter, `Arr<T, N> &', is `R3ArrIT_XT0_EE'; the instance kept this compiler's name, `fd.int.4'
cpp_ita_own_fn_inst_([], F, TPs, Args, Ret, Ps, V, Name) :- !,
    cpp_ita_fseg(F, Ps, L, F1), atomic_list_concat([L, F1], C1), cpp_ita_level(C1, '', L, F1, [], T1, Subs2),
    cpp_ita_fn_targs(TPs, Args, Subs2, AText, Subs3), cpp_ita_type(Ret, Subs3, _, RText, Subs4), cpp_ita_params(Ps, V, Subs4, PText, _),
    atomic_list_concat(['_Z', T1, 'I', AText, 'E', RText, PText], Name).
cpp_ita_own_fn_inst_(Path, F, TPs, Args, Ret, Ps, V, Name) :- cpp_ita_fn_inst_(Path, F, TPs, Args, Ret, Ps, V, Name).
%% ... clang's enable_if of a template (1.6.196): `_Z1tIiEUa9enable_ifIXeqLm4ELi4EEEiT_', its conditions over the instance's arguments,
%% before the result
cpp_ita_enif_inst(B, Ret, Ps0, '$enif'(Cs, Ret), Ps) :- is_list(Ps0), ccl_enif_of(Ps0, Cs0), !, cpp_enif_bound(Ps0, B, Ps1), ccl_enif_of(Ps1, Cs1), findall(c(E, M, L), ( member(c(E0, M, L), Cs1), cpp_ita_res(E0, Ps1, E) ), Cs), length(Cs0, K), length(Cs, K), ccl_enif_off(Ps0, Ps).
cpp_ita_enif_inst(_, Ret, Ps, Ret, Ps).
%% ... the template's own segment: its length and its name, an operator's code alone (1.6.196; <operator-name>), one of one parameter the
%% unary's, a literal operator's `li' before its suffix: `template <class T> V operator+(V, T)' over int is `_ZplIiE1VS0_T_', which was
%% `_Z9op.plus.2IiE...', and in a namespace no symbol at all, `_ZN2n12IiEE...'; no unit that clang++ built found it
cpp_ita_fseg(F, Ps, '', Code) :- cpp_ita_fop(F, Ps, Code), !.
cpp_ita_fseg(F0, _, L, F) :- cpp_own_short(F0, F), ccl_byte_length(F, L).
%% the file's own name whose key stands beside a library's object (1.6.288, cpp_lib_entity/1)
cpp_own_short(N0, N) :- ( atom(N0), atom_concat('$own.', N1, N0) -> N = N1 ; N = N0 ).
cpp_ita_fop(F, Ps, Code) :- atom(F), atom_concat('op.', W0, F), ( sub_atom(W0, B, 1, _, '.') -> sub_atom(W0, 0, B, _, W) ; W = W0 ),
    ( atom_concat(literal_, S0, W) -> cpp_lit_real(S0, S), ccl_byte_length(S, LS), atomic_list_concat([li, LS, S], Code) ; cpp_word_op(W, Op), ( Ps = [_], cpp_ita_unary(Op, C0) -> Code = C0 ; cpp_ita_op(Op, Code) ) ).
%% ... AND A MEMBER TEMPLATE'S INSTANCE OF THE PROGRAM'S CLASS (1.6.171; <nested-name> ::= N [<CV-qualifiers>] [<ref-qualifier>]
%% <template-prefix> <template-args> E): the class's chain, then the member's name, a candidate with its prefix, its
%% arguments, and after the `E' the result and the parameters as the template writes them -- `template<class T> int a2(T, T *)'
%% of `K' over int is `_ZN1K2a2IiEEiT_PS1_', a const one `_ZNK1K...'. It kept this compiler's name, `K.a2.int.int.int_p', which no
%% unit that clang++ built finds
%% ... an operator's and a conversion function's too (1.6.196; <operator-name> ::= cv <type>), the last with no result in its encoding:
%% `template<class T> operator V<T>()' of `O' over int is `_ZN1Ocv1VIT_EIiEEv'
cpp_ita_member_instance(Path, Chain, M, Qs, TPs, B, Ret0, Ps0, V, Name) :- cpp_ita_enif_inst(B, Ret0, Ps0, Ret, Ps),
    cpp_ita_tparams(TPs, 0, Refs), cpp_ita_bound_args(TPs, B, Args),
    cpp_lenc_with_pattern(Refs, Ps, cpp_ita_member_inst_(Path, Chain, M, Qs, TPs, Args, Ret, Ps, V, Name)).
cpp_ita_member_inst_(Path, Chain, M, Qs, TPs, Args, Ret, Ps, V, Name) :-
    cpp_ita_cv(Qs, CV), cpp_ita_refq(Qs, RQ),
    cpp_ita_ns(Path, '', '', [], C0, T0, Subs1), cpp_ita_chain(Chain, C0, T0, Subs1, C1, T1, Subs2),
    cpp_ita_minst_tail(C1, T1, Subs2, M, TPs, Args, Ret, Ps, V, cpp_ita_params, T2, Tail, _), atomic_list_concat(['_ZN', CV, RQ, T2, Tail], Name).
%% the member's name after its class's, `I <arguments> E E', the result, the parameters
cpp_ita_minst_tail(C1, T1, Subs1, M, TPs, Args, Ret, Ps, V, PG, T2, Tail, Subs) :-
    cpp_ita_member_subs(M, Ps, Subs1, MText, Subs2), atom_concat(C1, MText, C2), cpp_ita_level(C2, T1, '', MText, Subs2, T2, Subs3),
    cpp_ita_fn_targs(TPs, Args, Subs3, AText, Subs4), ( ( M = operator(conv(_)) ; M == '$ctor' ; M == '$ctor2' ) -> RText = '', Subs5 = Subs4 ; cpp_ita_type(Ret, Subs4, _, RText, Subs5) ),
    ( PG == cpp_ita_params -> cpp_ita_params(Ps, V, Subs5, PText, Subs) ; cpp_ita_fparams(Ps, V, Subs5, _, PText, Subs) ),
    atomic_list_concat(['I', AText, 'EE', RText, PText], Tail).
%% ... AND OF A CLOSURE AND OF A LOCAL CLASS (1.6.196): a generic lambda's call operator over int in `gen()' is
%% `_ZZ3genvENK3$_0clIiEEDaT_', which what is local to it is named in
cpp_ita_local_instance(C, M, Qs, TPs, B, Ret0, Ps, V, Name) :- cpp_ita_tparams(TPs, 0, Refs), cpp_ita_bound_args(TPs, B, Args),
    ( memberchk(trailing(TT), Qs) -> Ret = TT ; Ret = Ret0 ),
    cpp_lenc_with_pattern(Refs, Ps, cpp_ita_local_inst_(C, M, Qs, TPs, Args, Ret, Ps, V, [], Text, _)), atom_concat('_Z', Text, Name).
cpp_ita_local_inst_(C, M, Qs, TPs, Args, Ret, Ps, V, Subs0, Text, Subs) :- '$cpp_lname'(C, Encl, Ent), Encl \== none,
    cpp_ita_cv(Qs, CV), cpp_ita_refq(Qs, RQ), cpp_lent_in(C, Encl, Ent, Subs0, Pre, NT, Subs1), atom_concat(Pre, NT, C1),
    cpp_ita_minst_tail(C1, NT, Subs1, M, TPs, Args, Ret, Ps, V, cpp_ita_fparams, T2, Tail, Subs), atomic_list_concat([Pre, 'N', CV, RQ, T2, Tail], Text).
%% A FUNCTION TEMPLATE'S ARGUMENTS BY ITS PARAMETERS (0.221; Itanium 5.1.5.4 and its <template-param-decl>, as clang 18 and 21
%% spell them): a type is its type and a type pack `J ... E'; a value is `L', its parameter's type, the number, `E' (0.137's
%% cpp_ita_value/3) -- and where the parameter's type is a placeholder or another parameter, the parameter's declaration
%% comes first and the value takes its literal's own type: `TnDa' for `auto' (its top-level const dropped, [temp.param]/5),
%% `TnDc' for `decltype(auto)', `TnPDa' for `auto *', `Tn' and the parameter's code for `T V' (`TnT_', a substitution
%% candidate as a parameter's code always is), `TpTnDa' before an `auto...' pack's `J ... E'. They were types alone, and an
%% instance with a value argument took this compiler's name: `std::__1::e<5>()' of `template <auto N>' is
%% `_ZNSt3__11eITnDaLi5EEEiv', `a<int, 3>(int, int)' of `template <class T, T V>' `_ZNSt3__11aIiTnT_Li3EEEiS1_S1_'. A value
%% that is an address or an object (`X...E', `L_Z...E') is spelled by no clause, and the instance keeps this compiler's name
cpp_ita_fn_targs([], [], Subs, '', Subs).
cpp_ita_fn_targs([TP|TPs], As, Subs0, Text, Subs) :- \+ TP = tparam(_, _, _), !, cpp_ita_fn_targs(TPs, As, Subs0, Text, Subs).
cpp_ita_fn_targs([tparam(K0, P, _)|TPs], [A|As], Subs0, Text, Subs) :- ( memberchk(K0, [template, pack]), memberchk(ttp(P, I), TPs) -> ( K0 == pack -> K = ttpack(I) ; K = ttp(I) ) ; K = K0 ), cpp_ita_fn_targ(K, A, Subs0, T1, Subs1), cpp_ita_fn_targs(TPs, As, Subs1, T2, Subs), atom_concat(T1, T2, Text).
cpp_ita_fn_targ(type, A, Subs0, T, Subs) :- !, cpp_ita_type(A, Subs0, _, T, Subs).
cpp_ita_fn_targ(pack, A, Subs0, T, Subs) :- !, ( A = pack(As) -> true ; is_list(A), As = A ), cpp_ita_targs(As, Subs0, _, T0, Subs), atomic_list_concat(['J', T0, 'E'], T).
cpp_ita_fn_targ(vpack(VT), A, Subs0, T, Subs) :- !, ( A = vpack(As) -> true ; A = pack(As) -> true ; is_list(A), As = A ),
    ( cpp_ita_pdecl(VT, Subs0, D, Subs1) -> atom_concat('Tp', D, P), VT1 = none ; P = '', VT1 = VT, Subs1 = Subs0 ), cpp_ita_values(As, VT1, Subs1, T0, Subs), atomic_list_concat([P, 'J', T0, 'E'], T).
cpp_ita_fn_targ(ttp(Inner), tname(N), Subs0, T, Subs) :- !, ( cpp_ita_ttp_same(Inner, N) -> D = '' ; cpp_ita_ttp_decl(Inner, D0), atomic_list_concat(['Tt', D0, 'E'], D) ), cpp_ita_tname(N, Subs0, _, T0, Subs), atom_concat(D, T0, T).
cpp_ita_fn_targ(ttpack(Inner), A, Subs0, T, Subs) :- !, ( A = pack(As) -> true ; is_list(A), As = A ), ( As = [tname(N)|_], cpp_ita_ttp_same(Inner, N) -> D = '' ; cpp_ita_ttp_decl(Inner, D0), atomic_list_concat(['TpTt', D0, 'E'], D) ),
    cpp_ita_targs_v(As, [], Subs0, _, T0, Subs), atomic_list_concat([D, 'J', T0, 'E'], T).   % a pack of templates (1.6.214): `_Z1gITpTtTyEJEEiv', the declaration before no argument and where the FIRST argument's list is another's, as clang has it
cpp_ita_fn_targ(template, tname(N), Subs0, T, Subs) :- !, cpp_ita_tname(N, Subs0, _, T, Subs).
cpp_ita_fn_targ(K, A, Subs0, T, Subs) :- cpp_ita_pdecl(K, Subs0, D, Subs1), !, ( ( K = ref(_, _) ; K = ptr(_, _), A == nullptr ) -> VT = K ; VT = none ), cpp_ita_value(A, VT, Subs1, _, V, Subs), atom_concat(D, V, T).
cpp_ita_fn_targ(K, A, Subs0, T, Subs) :- cpp_ita_value(A, K, Subs0, _, T, Subs).
%% a template template argument, the template's own name, a candidate (1.6.196; <template-arg> ::= <type>): `t1<V>(V<int>)' of `template
%% <template <class> class C> void t1(C<int>)' is `_Z2t1I1VEvT_IiE', one whose parameter's list is a pack's `TtTpTyE1W'
cpp_ita_tname(N, Subs0, C, T, Subs) :- atom(N), catch('$cpp_nested_tmpl'(C0, M, N), _, fail), !, cpp_ita_prog_class(C0, _, Path, Chain), cpp_ita_ns(Path, '', '', Subs0, C1, T1, Subs1), cpp_ita_chain(Chain, C1, T1, Subs1, C2, T2, Subs2),
    cpp_ita_src(M, [], Src), atom_concat(C2, Src, C3), cpp_ita_level(C3, T2, '', Src, Subs2, T3, Subs), atomic_list_concat(['N', C3, 'E'], C), ( cpp_ita_sub(C3, Subs2, _) -> T = T3 ; atomic_list_concat(['N', T3, 'E'], T) ).   % ... a class's member template (1.6.214): `_Z1gIN1OIiE2InEEiv'
cpp_ita_tname(N, Subs0, C, T, Subs) :- atom(N), cpp_prog_scope(N, Path), cpp_last_segment(N, L0), cpp_abi_tags(N, Ts), cpp_ita_src(L0, Ts, Src),
    cpp_ita_ns(Path, '', '', Subs0, C0, T0, Subs1), atom_concat(C0, Src, C1), cpp_ita_level(C1, T0, '', Src, Subs1, T1, Subs), !,
    ( Path == [] -> C = C1, T = T1 ; atomic_list_concat(['N', C1, 'E'], C), ( cpp_ita_sub(C1, Subs1, _) -> T = T1 ; atomic_list_concat(['N', T1, 'E'], T) ) ).
%% ... the parameter's own list is declared before it where the argument's list is another's (clang's TemplateArgManglingInfo): `Tt' <its
%% declarations> `E'
cpp_ita_ttp_same(Inner, N) :- catch('$cpp_tmplh'(N, TPs, _, _), _, fail), cpp_ita_ttp_kinds(Inner, Ks), cpp_ita_ttp_kinds(TPs, Ks1), Ks == Ks1, !.
cpp_ita_ttp_kinds(TPs, Ks) :- findall(K, member(tparam(K, _, _), TPs), Ks).
cpp_ita_ttp_decl([], '').
cpp_ita_ttp_decl([tparam(K, _, _)|Ps], T) :- !, cpp_lsig_decl(K, [], T1, _), cpp_ita_ttp_decl(Ps, T2), atom_concat(T1, T2, T).
cpp_ita_ttp_decl([_|Ps], T) :- cpp_ita_ttp_decl(Ps, T).
cpp_ita_values([], _, Subs, '', Subs).
cpp_ita_values([A|As], VT, Subs0, T, Subs) :- cpp_ita_value(A, VT, Subs0, _, T1, Subs1), cpp_ita_values(As, VT, Subs1, T2, Subs), atom_concat(T1, T2, T).
%% a value parameter's declaration where clang spells it: a placeholder's (`Da', `Dc', under `P', `R' and `O' each a candidate,
%% an inner const `K'), or a parameter's code where its type is another of the template's parameters
cpp_ita_pdecl(K, Subs0, D, Subs) :- cpp_has_auto(K), cpp_ita_auto_text(K, top, Subs0, X, Subs), !, atom_concat('Tn', X, D).
cpp_ita_pdecl(base(_, [typedef(N)]), Subs0, D, Subs) :- atom(N), cpp_ita_tparam(N, Code), !, cpp_ita_tp_use(Code, Subs0, T, Subs), atom_concat('Tn', T, D).
cpp_ita_pdecl(K, Subs0, D, Subs) :- compound(K), K \= vpack(_), cpp_ita_names_tparam(K), !, cpp_ita_type(K, Subs0, _, T, Subs), atom_concat('Tn', T, D).   % ... and any type that names one (1.6.196): `TnRKT_' of `const T &R', `TnMT_i' of `int T::*P'
cpp_ita_auto_text(base(Q, [auto]), Lvl, Subs0, X, Subs) :- !,
    ( memberchk(decltype_auto, Q) -> X = 'Dc', Subs = Subs0 ; Lvl == inner, memberchk(const, Q) -> X = 'KDa', cpp_ita_note(X, Subs0, Subs) ; X = 'Da', Subs = Subs0 ).
cpp_ita_auto_text(ptr(_, T), _, Subs0, X, Subs) :- !, cpp_ita_auto_text(T, inner, Subs0, X0, Subs1), atom_concat('P', X0, X), cpp_ita_note(X, Subs1, Subs).
cpp_ita_auto_text(ref(_, T), _, Subs0, X, Subs) :- !, cpp_ita_auto_text(T, inner, Subs0, X0, Subs1), atom_concat('R', X0, X), cpp_ita_note(X, Subs1, Subs).
cpp_ita_auto_text(rref(_, T), _, Subs0, X, Subs) :- cpp_ita_auto_text(T, inner, Subs0, X0, Subs1), atom_concat('O', X0, X), cpp_ita_note(X, Subs1, Subs).
cpp_ita_tparams([], _, []).
cpp_ita_tparams([requires(_)|TPs], I, Rs) :- !, cpp_ita_tparams(TPs, I, Rs).
cpp_ita_tparams([ttp(P, Inner)|TPs], I, Rs) :- !, ( cpp_ita_ttp_lead(Inner, 0, K) -> Rs = ['$ttpack'(P)-K|Rs1] ; Rs = Rs1 ), cpp_ita_tparams(TPs, I, Rs1).
cpp_ita_tparams([tparam(_, P, _)|TPs], I, [P-Code|Rs]) :- cpp_ita_tp_code(I, Code), I1 is I + 1, cpp_ita_tparams(TPs, I1, Rs).
%% the parameters before a template template parameter's pack (1.6.196): the arguments past them are `J ... E'
cpp_ita_ttp_lead([tparam(K, _, _)|Ps], K0, N) :- ( memberchk(K, [pack, vpack(_)]) -> N = K0 ; K1 is K0 + 1, cpp_ita_ttp_lead(Ps, K1, N) ).
cpp_ita_tp_code(0, 'T_') :- !.
cpp_ita_tp_code(I, Code) :- I1 is I - 1, atomic_list_concat(['T', I1, '_'], Code).
cpp_ita_bound_args([], _, []).
cpp_ita_bound_args([requires(_)|TPs], B, As) :- !, cpp_ita_bound_args(TPs, B, As).
cpp_ita_bound_args([ttp(_, _)|TPs], B, As) :- !, cpp_ita_bound_args(TPs, B, As).
cpp_ita_bound_args([tparam(_, P, _)|TPs], B, [A|As]) :- memberchk(P-A, B), cpp_ita_bound_args(TPs, B, As).
cpp_ita_tparam(N, Code) :- ( nb_current('$cpp_ita_tps', Refs) -> true ; Refs = [] ), memberchk(N-Code, Refs).
cpp_ita_tp_use(Code, Subs0, Text, Subs) :- ( cpp_ita_sub(Code, Subs0, S) -> Text = S, Subs = Subs0 ; Text = Code, cpp_ita_note(Code, Subs0, Subs) ).
cpp_ita_member_text(free_op(Op), Ps, Code) :- !, ( Ps = [_], cpp_ita_unary(Op, C) -> Code = C ; cpp_ita_member_name(operator(Op), Code) ).   % A FREE OPERATOR OF ONE PARAMETER IS THE UNARY ONE (1.6.147): `P operator-(const P &)' is `_ZngRK1P'
cpp_ita_member_text(operator(Op), [], Code) :- cpp_ita_unary(Op, Code), !.               % a member operator with no parameter is the unary one: `operator-()' is `ng'
cpp_ita_member_text(F, _, T) :- cpp_ita_member_name(F, T).
cpp_ita_member_name('$ctor', 'C1') :- !.
cpp_ita_member_name('$ctor2', 'C2') :- !.                                       % the BASE OBJECT constructor and destructor (1.6.147), an alias of the complete one where the class has no virtual base
cpp_ita_member_name('$dtor', 'D1') :- !.
cpp_ita_member_name('$dtor2', 'D2') :- !.
cpp_ita_member_name('$dtor_del', 'D0') :- !.                                    % the DELETING destructor (0.202)
cpp_ita_member_name(operator(literal(S0)), T) :- !, atom(S0), cpp_lit_real(S0, S), ccl_byte_length(S, L), atomic_list_concat([li, L, S], T).   % A LITERAL OPERATOR (1.6.147; <operator-name> ::= li <source-name>): `operator""_km' is `li3_km'
cpp_ita_member_name(operator(Op), Code) :- !, cpp_ita_op(Op, Code).                      % an operator by the ABI's two-letter code: `operator>>' is `rs'
cpp_ita_member_name(tagged(F, Ts), T) :- !, cpp_ita_src(F, Ts, T).                     % a function's ABI tags after its name (1.6.196)
cpp_ita_member_name(F, T) :- atom(F), ccl_byte_length(F, L), atomic_list_concat([L, F], T).
cpp_ita_op('+', pl).    cpp_ita_op('-', mi).    cpp_ita_op('*', ml).    cpp_ita_op('/', dv).    cpp_ita_op('%', rm).    cpp_ita_op('&', an).    cpp_ita_op('|', or).    cpp_ita_op('^', eo).
cpp_ita_op('=', 'aS').  cpp_ita_op('+=', 'pL'). cpp_ita_op('-=', 'mI'). cpp_ita_op('*=', 'mL'). cpp_ita_op('/=', 'dV'). cpp_ita_op('%=', 'rM'). cpp_ita_op('&=', 'aN'). cpp_ita_op('|=', 'oR'). cpp_ita_op('^=', 'eO').
cpp_ita_op('<<', ls).   cpp_ita_op('>>', rs).   cpp_ita_op('<<=', 'lS'). cpp_ita_op('>>=', 'rS'). cpp_ita_op('==', eq). cpp_ita_op('!=', ne). cpp_ita_op('<', lt). cpp_ita_op('>', gt). cpp_ita_op('<=', le). cpp_ita_op('>=', ge). cpp_ita_op('<=>', ss).
cpp_ita_op('!', nt).    cpp_ita_op('&&', aa).   cpp_ita_op('||', oo).   cpp_ita_op('++', pp).   cpp_ita_op('--', mm).   cpp_ita_op(',', cm).    cpp_ita_op('->*', pm).  cpp_ita_op('->', pt).
cpp_ita_op(co_await, aw). cpp_ita_op('()', cl).   cpp_ita_op('[]', ix).   cpp_ita_op('~', co).    cpp_ita_op(new, nw).    cpp_ita_op(delete, dl).   cpp_ita_op('new[]', na).   cpp_ita_op('delete[]', da).   % the array forms are other functions (0.202)
cpp_ita_unary('-', ng). cpp_ita_unary('+', ps). cpp_ita_unary('*', de). cpp_ita_unary('&', ad).
%% the prefix: the namespace path, then the class chain (plain(Name) or inst(Name, Args) per level), each level a
%% candidate once complete; a level already in the table replaces everything spelled so far by its code
cpp_ita_prefix(Path, Chain, Subs0, Text, Subs) :-
    cpp_ita_ns(Path, '', '', Subs0, C0, T0, Subs1),
    cpp_ita_chain(Chain, C0, T0, Subs1, _, Text, Subs).
cpp_ita_ns([], C, T, Subs, C, T, Subs).
cpp_ita_ns([std|Ns], '', '', Subs0, C, T, Subs) :- !, cpp_ita_ns(Ns, 'St', 'St', Subs0, C, T, Subs).   % `St' abbreviates std, and is no candidate
cpp_ita_ns([N0|Ns], C0, T0, Subs0, C, T, Subs) :- atom(N0), ( cpp_anon_seg(N0) -> N = '_GLOBAL__N_1' ; N = N0 ), ccl_byte_length(N, L), atomic_list_concat([C0, L, N], C1), cpp_ita_level(C1, T0, L, N, Subs0, T1, Subs1), cpp_ita_ns(Ns, C1, T1, Subs1, C, T, Subs).   % an unnamed namespace as clang spells it (0.192)
%% one level of a prefix: its canonical text C1 is the key; known, its code stands for the whole prefix so far
cpp_ita_level(C1, T0, L, N, Subs0, T1, Subs1) :-
    (   cpp_ita_sub(C1, Subs0, Code) -> T1 = Code, Subs1 = Subs0
    ;   atomic_list_concat([T0, L, N], T1), cpp_ita_note(C1, Subs0, Subs1) ).
cpp_ita_chain([], C, T, Subs, C, T, Subs).
cpp_ita_chain([plain(N)|Ls], C0, T0, Subs0, C, T, Subs) :- ccl_byte_length(N, L), atomic_list_concat([C0, L, N], C1), cpp_ita_level(C1, T0, L, N, Subs0, T1, Subs1), cpp_ita_chain(Ls, C1, T1, Subs1, C, T, Subs).
cpp_ita_chain([plain(N, Ts)|Ls], C0, T0, Subs0, C, T, Subs) :- cpp_ita_src(N, Ts, Src), atom_concat(C0, Src, C1), cpp_ita_level(C1, T0, '', Src, Subs0, T1, Subs1), cpp_ita_chain(Ls, C1, T1, Subs1, C, T, Subs).   % a class's ABI tags with its name (0.236)
cpp_ita_chain([inst(N, Args)|Ls], C0, T0, Subs0, C, T, Subs) :- cpp_ita_chain([inst(N, Args, [])|Ls], C0, T0, Subs0, C, T, Subs).
cpp_ita_chain([inst(N, Args, Ts)|Ls], C0, T0, Subs0, C, T, Subs) :-
    cpp_ita_src(N, Ts, Src), atom_concat(C0, Src, C1), cpp_ita_level(C1, T0, '', Src, Subs0, T1, Subs1),   % the template-name prefix, a candidate
    cpp_ita_targs_t(N, Args, Subs1, ACanon, AText, Subs2),
    atomic_list_concat([C1, 'I', ACanon, 'E'], C2),
    (   cpp_ita_sub(C2, Subs2, Code) -> T2 = Code, Subs3 = Subs2
    ;   atomic_list_concat([T1, 'I', AText, 'E'], T2), cpp_ita_note(C2, Subs2, Subs3) ),                 % the template-id, a candidate
    cpp_ita_chain(Ls, C2, T2, Subs3, C, T, Subs).
%% A VALUE TEMPLATE ARGUMENT (0.137; Itanium 5.1.5.4): `L', the template parameter's type (else the literal's), the number
%% (`n' before a negative one), `E' -- `ratio<1, 1000000000>' is `5ratioILl1ELl1000000000EE', a bool `Lb1E'
cpp_ita_targs_t(N, Args, Subs0, Canon, Text, Subs) :- ( atom(N), catch('$cpp_tmplh'(N, TPs, _, _), _, fail) -> cpp_ita_vtypes(TPs, VTs) ; VTs = [] ), cpp_ita_targs_v(Args, VTs, Subs0, Canon, Text, Subs).
cpp_ita_vtypes([], []).
cpp_ita_vtypes([requires(_)|TPs], VTs) :- !, cpp_ita_vtypes(TPs, VTs).
cpp_ita_vtypes([ttp(_, _)|TPs], VTs) :- !, cpp_ita_vtypes(TPs, VTs).
cpp_ita_vtypes([tparam(K, _, _)|TPs], [VT|VTs]) :- ( memberchk(K, [type, pack, template]) -> VT = none ; K = vpack(_) -> VT = vpack ; cpp_has_auto(K) -> VT = none ; VT = K ), cpp_ita_vtypes(TPs, VTs).   % a placeholder's value by the literal's own type (0.199)
cpp_ita_targs_v([], _, Subs, '', '', Subs).
cpp_ita_targs_v([pack(Es)|As], VTs, Subs0, Canon, Text, Subs) :- !, ( VTs = [VT|VTs1] -> true ; VT = none, VTs1 = [] ), cpp_ita_targs_v(Es, [VT], Subs0, C1, T1, Subs1), cpp_ita_targs_v(As, VTs1, Subs1, C2, T2, Subs), atomic_list_concat(['J', C1, 'E', C2], Canon), atomic_list_concat(['J', T1, 'E', T2], Text).   % (1.6.214, cpp_ita_packed/3)
cpp_ita_targs_v([A|As], VTs, Subs0, Canon, Text, Subs) :- ( VTs = [VT|VTs1] -> true ; VT = none, VTs1 = [] ),
    ( cpp_ita_value(A, VT, Subs0, C1, T1, Subs1) -> true ; A = tname(TN) -> cpp_ita_tname(TN, Subs0, C1, T1, Subs1) ; cpp_ita_type(A, Subs0, C1, T1, Subs1) ),
    ( VT == vpack -> VTs2 = VTs ; VTs2 = VTs1 ), cpp_ita_targs_v(As, VTs2, Subs1, C2, T2, Subs), atom_concat(C1, C2, Canon), atom_concat(T1, T2, Text).
%% AN ADDRESS AND AN OBJECT AS A TEMPLATE ARGUMENT (0.236; Itanium 5.1.5.4): `&g' is `XadL_Z1gEE', `&ns::h' `XadL_ZN2ns1hEEE', a function its
%% encoding `XadL_Z2fnvEE', the names within read against the symbol's own substitutions (1.6.196: `_ZN1WIL_ZN1nL1zEEE1hIL_ZNS0_L1zEEEEiv')
cpp_ita_value(id(G), ref(RQ, RT), Subs0, Canon, Text, Subs) :- cpp_ita_ref_cast(G, RT), cpp_ita_ext(g(G), [], X0, _), !,   % an object with fewer qualifiers than the reference's type is converted (1.6.196): `XcvRKiL_ZN1n2obEEE'
    cpp_ita_type(ref(RQ, RT), Subs0, RC, RTx, Subs1), cpp_ita_ext(g(G), Subs1, X, Subs), atomic_list_concat(['Xcv', RC, 'L_Z', X0, 'EE'], Canon), atomic_list_concat(['Xcv', RTx, 'L_Z', X, 'EE'], Text).
cpp_ita_value(A, VT, Subs0, Canon, Text, Subs) :- cpp_ita_vform(A, VT, F, G), cpp_ita_ext(G, [], X0, _), !, cpp_ita_ext(G, Subs0, X, Subs), cpp_ita_vtext(F, X0, Canon), cpp_ita_vtext(F, X, Text).
cpp_ita_value(A, VT, Subs, V, V, Subs) :- cpp_ita_value(A, VT, V).
cpp_ita_vtext(addr, X, T) :- atomic_list_concat(['XadL_Z', X, 'EE'], T).
cpp_ita_vtext(obj, X, T) :- atomic_list_concat(['L_Z', X, 'E'], T).
cpp_ita_vtext(elem(TT), X, T) :- atomic_list_concat(['Xadso', TT, 'L_Z', X, 'EEE'], T).
%% the form that an argument takes and what it names: g(Name), s(Path, Name) of a namespace, m(Class, Member, Type)
cpp_ita_vform(addr(id(G)), _, addr, g(G)) :- atom(G).
cpp_ita_vform(addr(scoped(P, G)), _, addr, s(P, G)) :- is_list(P), atom(G).   % a qualified one's, `XadL_ZN2ns1hEEE'
cpp_ita_vform(cast(memptr(C, Q, MT), _), _, addr, m(C, N, MT)) :- memberchk(mname(N), Q).   % A MEMBER'S (1.6.196; cpp_member_targ/3): `XadL_ZN1A1aEEE', `XadL_ZN1A1fEiEE'
cpp_ita_vform(E, VT, elem(TT), G) :- VT = ptr(_, _), ( E = id(X), atom(X), G = g(X) ; E = scoped(P, X), is_list(P), atom(X), G = s(P, X) ),   % AN ARRAY FOR A POINTER PARAMETER (1.6.159): its first element's address, a subobject of the array by its element's type, `t<arr>' `XadsoiL_Z3arrEEE', a namespace's `XadsolL_ZN1n2laEEEE'; the instance kept this compiler's name, `t.arr'
    catch(( ccl_type_of(E, AT), ccl_resolve_type(AT, arr(_, ET)) ), _, fail), catch(cpp_ita_type(ET, [], _, TT, _), _, fail), !.
cpp_ita_vform(id(G), VT, addr, g(G)) :- atom(G), VT \= ref(_, _), catch(ccl_type_of(id(G), fn(_, _, _)), _, fail), !.   % a function named bare, as its address
cpp_ita_vform(id(G), ref(_, _), obj, g(G)) :- atom(G).   % an object that a reference parameter names, `L_Z1gE'
cpp_ita_value(nullptr, VT, Text) :- ( VT = ptr(_, _) ; VT = memptr(_, _, _) ), catch(cpp_ita_type(VT, [], _, TT, _), _, fail), !, atomic_list_concat(['L', TT, '0E'], Text).   % a null pointer argument, its parameter's type: `LPi0E', `LM1Ai0E'
cpp_ita_value(nullptr, _, 'LDn0E') :- !.   % ... and of a placeholder's or a `decltype(nullptr)' parameter (1.6.196)
cpp_ita_value(id(N), _, Text) :- cpp_tpo_name(id(N)), !, cpp_ita_tpo(N, Text).
cpp_ita_value(compound_lit(T, init(Is)), _, Text) :- cpp_ita_agg(T, init(Is), T0), !, atomic_list_concat(['X', T0, 'E'], Text).   % a plain struct's, which stays its literal
cpp_ita_value(bool(B), _, Text) :- !, ( B == true -> Text = 'Lb1E' ; Text = 'Lb0E' ).
cpp_ita_value(cast(ET, X), VT, Text) :- ( VT == none ; VT == vpack ), cpp_ita_literal(X, _, V), integer(V), cpp_enum_type(ET), catch(cpp_ita_type(ET, [], _, TC, _), _, fail), !,   % an enumeration's value by its enum (0.203): `L5Color0E'
    ( V < 0 -> V1 is -V, atomic_list_concat(['L', TC, n, V1, 'E'], Text) ; atomic_list_concat(['L', TC, V, 'E'], Text) ).
cpp_ita_value(A, VT, Text) :- cpp_ita_literal(A, Kind, V), integer(V), !,
    ( VT \== none, VT \== vpack, catch(cpp_ita_type(VT, [], _, TC0, _), _, fail) -> TC = TC0 ; TC = Kind ),
    ( V < 0 -> V1 is -V, atomic_list_concat(['L', TC, n, V1, 'E'], Text) ; atomic_list_concat(['L', TC, V, 'E'], Text) ).
cpp_ita_literal(int(V), i, V).  cpp_ita_literal(uint(V), j, V).  cpp_ita_literal(long(V), l, V).  cpp_ita_literal(ulong(V), m, V).
cpp_ita_literal(V, i, V) :- integer(V).
cpp_ita_literal(chr(V), c, V).   % a typed value argument (0.199): a character's literal by its kind, a cast's by its type
cpp_ita_literal(wchr(V), w, V).
cpp_ita_literal(u16chr(V), 'Ds', V).
cpp_ita_literal(u32chr(V), 'Di', V).
cpp_ita_literal(cast(base(_, S), X), K, V) :- cpp_ita_literal(X, K0, V), ( cpp_canon_specs(S, Cs), cpp_ita_lit_code(Cs, K1) -> K = K1 ; K = K0 ).
cpp_ita_lit_code([long, long], x).
cpp_ita_lit_code([unsigned, long, long], y).
cpp_ita_lit_code([short], s).
cpp_ita_lit_code([unsigned, short], t).
cpp_ita_lit_code([signed, char], a).
cpp_ita_lit_code([unsigned, char], h).
cpp_ita_lit_code([char], c).
cpp_ita_lit_code([char8_t], 'Du').
cpp_ita_lit_code(['__int128'], n).
cpp_ita_lit_code([unsigned, '__int128'], o).
cpp_ita_lit_code([wchar_t], w).
cpp_ita_lit_code([char16_t], 'Ds').
cpp_ita_lit_code([char32_t], 'Di').
cpp_ita_targs([], Subs, '', '', Subs).
cpp_ita_targs([A|As], Subs0, Canon, Text, Subs) :- cpp_ita_type(A, Subs0, C1, T1, Subs1), cpp_ita_targs(As, Subs1, C2, T2, Subs), atom_concat(C1, C2, Canon), atom_concat(T1, T2, Text).
%% the parameters: `v' for none, `z' for the ellipsis
cpp_ita_params([], false, Subs, v, Subs) :- !.
cpp_ita_params(Ps, V, Subs0, Text, Subs) :- ccl_enif_of(Ps, Cs0), !, findall(c(E, M, L), ( member(c(E0, M, L), Cs0), cpp_ita_res(E0, Ps, E) ), Cs), length(Cs0, N), length(Cs, N), cpp_ita_enif(Cs, Subs0, T0, Subs1), ccl_enif_off(Ps, Ps1), cpp_ita_params(Ps1, V, Subs1, T1, Subs), atomic_list_concat(['Ua9enable_ifI', T0, 'E', T1], Text).   % clang's enable_if, `_Z1gUa9enable_ifIXgtfL0p_Li5EEEi' (1.6.196)
cpp_ita_params(Ps, V, Subs0, Text, Subs) :- cpp_ita_ptypes(Ps, Subs0, T0, Subs), ( V == true -> atom_concat(T0, z, Text) ; Text = T0 ).
%% ... its conditions, each a template argument's expression, a literal with no `X...E'; a parameter `fL0p_', the next `fL0p0_'
cpp_ita_enif([], Subs, '', Subs).
cpp_ita_enif([c(E, _, _)|Cs], Subs0, T, Subs) :- cpp_ita_expr(E, Subs0, _, T1, Subs1), ( sub_atom(T1, 0, 1, _, 'L') -> T2 = T1 ; atomic_list_concat(['X', T1, 'E'], T2) ), cpp_ita_enif(Cs, Subs1, T3, Subs), atom_concat(T2, T3, T).
%% ... its names as clang resolved them (1.6.196): the function that a call names `L_Z <encoding> E', a builtin by its own name, an object
%% `L_ZN1nL1KEE', an enumerator its value, a size its number, a floating literal its bits. One that is not told here fails, and
%% the function keeps this compiler's name
cpp_ita_res(paren(E0), Ps, E) :- !, cpp_ita_res(E0, Ps, E).
cpp_ita_res(call(F, As0), Ps, call(E, As)) :- !, cpp_ita_res_fn(F, As0, E), findall(A, ( member(A0, As0), cpp_ita_res(A0, Ps, A) ), As), length(As0, N), length(As, N).
cpp_ita_res(id(X), _, E) :- atom(X), \+ sub_atom(X, 0, _, _, '$fp'), !, cpp_ita_res_name(id(X), X, g(X), E).
cpp_ita_res(scoped(P, X), _, E) :- atom(X), !, ( catch(cpp_scope_class(P, C), _, fail) -> atomic_list_concat([C, '.', X], K), E = '$ext'(g(K)) ; catch(cpp_ns_key(P, X, K), _, fail) -> cpp_ita_res_name(scoped(P, X), K, s(P, X), E) ; cpp_ita_res_name(scoped(P, X), X, s(P, X), E) ).
cpp_ita_res(sizeof(E0), Ps, ulong(V)) :- !, cpp_ita_res_type(E0, Ps, T), catch(ccl_const_eval(sizeof_type(T), V), _, fail).
cpp_ita_res(sizeof_type(T), _, ulong(V)) :- !, catch(ccl_const_eval(sizeof_type(T), V), _, fail).
cpp_ita_res(cast(base([], [float]), float(F)), _, '$bits'(f, H)) :- number(F), !, cpp_ita_fbits(F, f, H).
cpp_ita_res(float(F), _, '$bits'(d, H)) :- number(F), !, cpp_ita_fbits(F, d, H).
cpp_ita_res(str(Cs), _, '$text'(T)) :- !, length(Cs, N), N1 is N + 1, atomic_list_concat(['LA', N1, '_KcE'], T).
cpp_ita_res(cast(T, E0), Ps, cast(T, E)) :- !, cpp_ita_res(E0, Ps, E).
cpp_ita_res(ccast(K, T, E0), Ps, ccast(K, T, E)) :- !, cpp_ita_res(E0, Ps, E).
cpp_ita_res(member(E0, F), Ps, member(E, F)) :- !, atom(F), cpp_ita_res(E0, Ps, E).
cpp_ita_res(arrow(E0, F), Ps, arrow(E, F)) :- !, atom(F), cpp_ita_res(E0, Ps, E).
cpp_ita_res(E0, Ps, E) :- E0 =.. [F|Xs], ( F == bin, Xs = [Op, A0, B0] -> cpp_ita_res(A0, Ps, A), cpp_ita_res(B0, Ps, B), E = bin(Op, A, B) ; memberchk(F, [neg, pos, not, bitnot, addr, deref, cond, index]) -> cpp_ita_res_l(Xs, Ps, Ys), E =.. [F|Ys] ; \+ ( member(X, Xs), compound(X) ), E = E0 ).
cpp_ita_res_l([], _, []).
cpp_ita_res_l([X|Xs], Ps, [Y|Ys]) :- cpp_ita_res(X, Ps, Y), cpp_ita_res_l(Xs, Ps, Ys).
cpp_ita_res_name(E0, K, G, E) :- ( catch(ccl_enum_value(K, V), _, fail) -> catch(ccl_type_of(E0, T), _, fail), T = base(_, S), E = '$enum'(base([], S), V) ; catch(ccl_gdeclared(K, _), _, fail) -> E = '$ext'(G) ; fail ).
cpp_ita_res_type(id(X), Ps, T) :- atom(X), atom_concat('$fp', I0, X), atom_number(I0, I), !, nth0(I, Ps, P), arg(1, P, T0), ccl_enif_bare(T0, T).
cpp_ita_res_type(E, _, T) :- catch(ccl_type_of(E, T), _, fail), T \== unknown.
cpp_ita_res_fn(id(F), _, '$text'(T)) :- atom(F), sub_atom(F, 0, _, _, '__builtin_'), !, ccl_byte_length(F, L), atomic_list_concat(['L_Z', L, F, 'E'], T).
cpp_ita_res_fn(scoped(P, F), _, '$ext'(m(C, F, fn(R, Ps, V)))) :- catch(cpp_scope_class(P, C), _, fail), !, findall(fn(R1, Ps1, V1), cpp_class_method(C, F, _, R1, Ps1, V1), [fn(R, Ps, V)]).
cpp_ita_res_fn(scoped(P, F), As, E) :- atom(F), !, ( catch(cpp_ns_key(P, F, K), _, fail) -> true ; K = F ), cpp_ita_res_fn_(K, As, E).
cpp_ita_res_fn(id(F), As, E) :- atom(F), cpp_ita_res_fn_(F, As, E).
cpp_ita_res_fn_(F, _, '$ext'(f(F, Ps, V))) :- findall(Ps1-O, '$cpp_fn'(F, _, Ps1, _, O), Cs0), sort(Cs0, Cs), findall(K, ( member(Ps1-_, Cs), cpp_params_key(Ps1, K) ), Ks0), sort(Ks0, [_]), Cs = [Ps-O|_], ( cpp_fn_variadic(O) -> V = true ; V = false ), \+ cpp_template(F, _, _).
%% ... a floating value's bits in hexadecimal, of its x87 form: the exponent's bias, the fraction's upper bits
cpp_ita_fbits(F, K, H) :- F =:= 0.0, !, ( K == f -> H = '00000000' ; H = '0000000000000000' ).
cpp_ita_fbits(F, K, H) :- ir_x87(F, A), atom_concat('0xK', X, A), cpp_ita_hexnum(X, 0, 4, SE), cpp_ita_hexnum(X, 4, 8, HH), cpp_ita_hexnum(X, 12, 8, HL), Sg is SE >> 15, E is (SE /\ 32767) - 16383, Fr is HH /\ 2147483647,
    (   K == f -> E > -127, E < 128, W is (Sg << 31) \/ ((E + 127) << 23) \/ (Fr >> 8), ir_hexn(W, 8, H0)
    ;   E > -1023, E < 1024, W1 is (Sg << 11) \/ (E + 1023), W2 is (Fr << 21) \/ (HL >> 11), ir_hexn(W1, 3, H1), ir_hexn(W2, 13, H2), atom_concat(H1, H2, H0) ), atom_codes(H0, Cs0), findall(C, ( member(C0, Cs0), ( C0 >= 0'A, C0 =< 0'F -> C is C0 + 32 ; C = C0 ) ), Cs), atom_codes(H, Cs).
cpp_ita_hexnum(X, B, L, N) :- sub_atom(X, B, L, _, S), atom_concat('0x', S, A), atom_number(A, N).
cpp_ita_ptypes([], Subs, '', Subs).
cpp_ita_ptypes([P|Ps], Subs0, Text, Subs) :- ( P = param(PTp, _) ; P = param(PTp, _, _) ), nonvar(PTp), ccl_pos_of(PTp, K, Dy, PT0), !, cpp_ita_ptype(PT0, PT), cpp_ita_type(PT, Subs0, _, T1, Subs1), cpp_ita_ptypes(Ps, Subs1, T2, Subs), ( Dy == true -> W = 'U25pass_dynamic_object_size' ; W = 'U17pass_object_size' ), atomic_list_concat([T1, W, K, T2], Text).   % clang's pass_object_size (1.6.196): `_Z2szPvU17pass_object_size0'
cpp_ita_ptypes([P|Ps], Subs0, Text, Subs) :- ( P = param(PT0, _) ; P = param(PT0, _, _) ), !, cpp_ita_ptype(PT0, PT), cpp_ita_type(PT, Subs0, _, T1, Subs1), cpp_ita_ptypes(Ps, Subs1, T2, Subs), atom_concat(T1, T2, Text).
cpp_ita_ptypes([_|Ps], Subs0, Text, Subs) :- cpp_ita_ptypes(Ps, Subs0, Text, Subs).
%% A PARAMETER OF THE VARIABLE ARGUMENT LIST'S TYPE IS THE TARGET ABI'S TYPE IN THE SYMBOL (1.6.170; the Itanium ABI's names as
%% clang++ 23 writes them): `void vlog(const char *, va_list)' is `_Z4vlogPKcP13__va_list_tag' on x86-64 SysV, whose list is an
%% array of one `__va_list_tag' that a parameter makes a pointer; `_Z4vlogPKcSt9__va_list' on AAPCS64 Linux, `std::__va_list';
%% and `_Z4vlogPKcPc' on Apple's arm64, a `char *'. The type is asked before its resolution, which keeps it as an array of words
%% (ccl_va_list_type/2): the symbol was `_Z4vlogPKcA3_m', which no object of clang++ defines or calls
cpp_ita_ptype(PT0, PT) :- cpp_ita_va_list(PT0, Q), cpp_ita_va_abi(Q, T), !, ( T = arr(_, E) -> PT = ptr([], E) ; PT = T ).
cpp_ita_ptype(PT0, PT) :- catch(cpp_ita_top_adjust(PT0, PT1), _, fail), !, PT = PT1.
cpp_ita_ptype(PT, PT).
%% A FUNCTION'S PARAMETER IN ITS SYMBOL IS THE ADJUSTED TYPE (1.6.171; [dcl.fct]/5, the Itanium ABI's <bare-function-type>): its
%% top-level cv-qualifiers are no part of the function's type, an array is a pointer to its element and a function a pointer to
%% it -- `int f(const int, int *const, int[3], int[2][3], int g(int))' is `_Z1fiPiS_PA3_iPFiiE'. A function type's parameters
%% were adjusted so since 0.236 (cpp_ita_param_type/2); a function's own were spelled as written, `_Z1fKiKPiA3_iA2_A3_iFiiE', a
%% name that no object of clang++ has, so a program of two compilers did not link where a declaration wrote `const' or `[]'.
%% The type as written is kept where it needs no change: a typedef's name may be a C struct's name for linkage (0.94)
cpp_ita_top_adjust(pack(_), _) :- !, fail.
cpp_ita_top_adjust(base(Q, S), base(Q1, S)) :- is_list(Q), ( memberchk(const, Q) ; memberchk(volatile, Q) ), !, subtract(Q, [const, volatile], Q1).
cpp_ita_top_adjust(ptr(Q, P), ptr(Q1, P)) :- is_list(Q), ( memberchk(const, Q) ; memberchk(volatile, Q) ), !, subtract(Q, [const, volatile], Q1).
cpp_ita_top_adjust(memptr(C, Q, P), memptr(C, Q1, P)) :- is_list(Q), ( memberchk(const, Q) ; memberchk(volatile, Q) ), !, subtract(Q, [const, volatile], Q1).   % (1.6.285)
cpp_ita_top_adjust(arr(_, E), ptr([], E)) :- !.
cpp_ita_top_adjust(fn(R, Ps, V), ptr([], fn(R, Ps, V))) :- !.
cpp_ita_top_adjust(T0, T) :- T0 = base(_, [typedef(N)]), atom(N), \+ cpp_ita_tparam(N, _), ccl_resolve_type(T0, T1), T1 \== T0, cpp_ita_top_adjust(T1, T).   % through a typedef: `typedef const int CI;', `typedef int A3[3];'
cpp_ita_va_abi(Q, T) :- ( once(catch(pp_arch(A), _, fail)) -> true ; A = x86_64 ), \+ ( A == arm64, once(catch(pp_os(darwin), _, fail)) ),
    ( A == arm64 -> T = base(Q, ['$std_va_list']) ; T = arr(int(1), base(Q, ['$va_list_tag'])) ).
cpp_ita_va_list(base(Q, [typedef(N)]), Q) :- atom(N), cpp_ita_va_name(N, 8).
cpp_ita_va_name('__builtin_va_list', _) :- !.
cpp_ita_va_name(N, D) :- D > 0, \+ cpp_ita_tparam(N, _), catch(ccl_typedef_of(N, base([], [typedef(M)])), _, fail), atom(M), D1 is D - 1, cpp_ita_va_name(M, D1).
%% ... a name of the ABI's own, a substitution candidate as a class's name is
cpp_ita_named(C0, Q, Subs0, Canon, Text, Subs) :- ( cpp_ita_sub(C0, Subs0, Code) -> T0 = Code, Subs1 = Subs0 ; T0 = C0, cpp_ita_note(C0, Subs0, Subs1) ),
    ( cpp_ita_cv(Q, CV), CV \== '' -> atom_concat(CV, C0, Canon), cpp_ita_wrap_cv(CV, Canon, T0, Subs1, Text, Subs) ; Canon = C0, Text = T0, Subs = Subs1 ).
%% a type: its canonical spelling (the key) and its spelling with substitutions; a builtin is no candidate, and
%% each layer over one -- pointer, reference, const -- is a candidate of its own, the inner first
%% A C STRUCT IN A MANGLED NAME IS ITS UNSCOPED NAME (0.94; [basic.link]: a typedef of an unnamed struct gives it its
%% name for linkage purposes -- the FIRST typedef that names it): `basic_streambuf<char>::seekpos(fpos<mbstate_t>, openmode)'
%% is shipped as `..7seekposENS_4fposI11__mbstate_tEEj', and glibc's `mbstate_t' is a typedef of `__mbstate_t', a typedef of an
%% anonymous struct, which the resolution walked straight through to the struct and could not spell; asked BEFORE the
%% resolution, the chain is walked one typedef at a time to the one that names the struct, and a NAMED C struct is its tag.
cpp_ita_type(base(Q, ['$va_list_tag']), Subs0, Canon, Text, Subs) :- !, cpp_ita_named('13__va_list_tag', Q, Subs0, Canon, Text, Subs).   % the ABI's types of a variable argument list (1.6.170, cpp_ita_ptype/2)
cpp_ita_type('$enif'(Cs, R), Subs0, Canon, Text, Subs) :- !, cpp_ita_enif(Cs, Subs0, T0, Subs1), cpp_ita_type(R, Subs1, C1, T1, Subs), atomic_list_concat(['Ua9enable_ifI', T0, 'E', C1], Canon), atomic_list_concat(['Ua9enable_ifI', T0, 'E', T1], Text).   % a template's conditions, then its result (1.6.196)
cpp_ita_type(base(Q, ['$c_tag'(N)]), Subs0, Canon, Text, Subs) :- !, ccl_byte_length(N, L), atom_concat(L, N, T), cpp_ita_named(T, Q, Subs0, Canon, Text, Subs).   % a record or an enumeration of C, an overloadable function's parameter (1.6.196, ccl_ovl_ctype/2)
cpp_ita_type(base(Q, ['$std_va_list']), Subs0, Canon, Text, Subs) :- !, cpp_ita_named('St9__va_list', Q, Subs0, Canon, Text, Subs).
cpp_ita_type(base(Q, [typedef(N)]), Subs0, Canon, Text, Subs) :- atom(N), cpp_ita_tparam(N, _), !, cpp_ita_type_(base(Q, [typedef(N)]), Subs0, Canon, Text, Subs).   % a template's own parameter, never a typedef of its name (0.236)
cpp_ita_type(base(Q, [decltype(E)]), Subs0, Canon, Text, Subs) :- cpp_ita_dependent, !, cpp_ita_expr(E, Subs0, C0, T0, Subs1), ( ( E = id(_) ; E = member(_, _) ; E = arrow(_, _) ) -> D = 'Dt' ; D = 'DT' ),   % IN A PATTERN'S WORDS (0.236): `decltype(e)' is `DT <expression> E', of a name or a member access `Dt'
    atomic_list_concat([D, C0, 'E'], C1), atomic_list_concat([D, T0, 'E'], T1),
    cpp_ita_whole(C1, T1, Subs1, T2, Subs2), ( cpp_ita_cv(Q, CV), CV \== '' -> atom_concat(CV, C1, Canon), cpp_ita_wrap_cv(CV, Canon, T2, Subs2, Text, Subs) ; Canon = C1, Text = T2, Subs = Subs2 ).
cpp_ita_type(base(Q, [typedef(tmpl(N, Args))]), Subs0, Canon, Text, Subs) :- atom(N), cpp_ita_tparam(N, Code), !, cpp_ita_tp_use(Code, Subs0, T00, Subs00), cpp_ita_ttp_args(N, Args, Subs00, AC, AT, Subs01),   % ... over a template template parameter (1.6.196): `C<int>' of `template <class> class C' is `T_IiE'
    atomic_list_concat([Code, 'I', AC, 'E'], C1), atomic_list_concat([T00, 'I', AT, 'E'], T01), cpp_ita_whole(C1, T01, Subs01, T1, Subs1),
    ( cpp_ita_cv(Q, CV), CV \== '' -> atom_concat(CV, C1, Canon), cpp_ita_wrap_cv(CV, Canon, T1, Subs1, Text, Subs) ; Canon = C1, Text = T1, Subs = Subs1 ).
cpp_ita_type(base(Q, [typedef(scoped([P|Ps], X))]), Subs0, Canon, Text, Subs) :- cpp_ita_dependent, atom(X), cpp_ita_dep_scope(P, Subs0, PC0, PT0, Subs01), forall(member(S, Ps), atom(S)), !,   % ... and a dependent member type (1.6.196; <unresolved-type>'s nested name): `typename T::type *' is `PNT_4typeE'
    cpp_ita_dep_path(Ps, PC0, PT0, Subs01, PC, PT, Subs02), ccl_byte_length(X, L), atomic_list_concat(['N', PC, L, X, 'E'], C1), atomic_list_concat(['N', PT, L, X, 'E'], T01), cpp_ita_whole(C1, T01, Subs02, T1, Subs1),
    ( cpp_ita_cv(Q, CV), CV \== '' -> atom_concat(CV, C1, Canon), cpp_ita_wrap_cv(CV, Canon, T1, Subs1, Text, Subs) ; Canon = C1, Text = T1, Subs = Subs1 ).
cpp_ita_type(base(Q, [typedef(scoped(P, X))]), Subs0, Canon, Text, Subs) :- cpp_ita_dependent, atom(X), is_list(P), append(NP, [tmpl(N, As)|Ps], P), NP \== [], \+ ( member(Sg, NP), \+ ( atom(Sg), \+ cpp_ita_tparam(Sg, _) ) ), cpp_ita_names_tparam(As),
    cpp_ita_nstype(NP, tmpl(N, As), K), !, cpp_ita_type(base(Q, [typedef(scoped([K|Ps], X))]), Subs0, Canon, Text, Subs).   % `typename n::Q<T>::in' (1.6.214)
cpp_ita_type(base(Q, [typedef(tmpl(N, Args))]), Subs0, Canon, Text, Subs) :- cpp_ita_dependent, atom(N), cpp_ita_dep_args(Args), !, cpp_ita_dep_tmpl(N, Args, Subs0, C1, T1, Subs1),   % ... a template-id over an expression, `1AIXplT_Li1EEE'
    ( cpp_ita_cv(Q, CV), CV \== '' -> atom_concat(CV, C1, Canon), cpp_ita_wrap_cv(CV, Canon, T1, Subs1, Text, Subs) ; Canon = C1, Text = T1, Subs = Subs1 ).
cpp_ita_type(base(Q, [typedef(tmpl(N, Args))]), Subs0, Canon, Text, Subs) :- cpp_ita_dependent, atom(N), \+ cpp_ita_dep_args(Args),   % ... and one over no parameter of the pattern is its instance (1.6.171): `template <class T> int f(T, B<int> &)'
    catch(cpp_type_or_self(base(Q, [typedef(tmpl(N, Args))]), T1), _, fail), T1 \= base(_, [typedef(tmpl(_, _))]), !, cpp_ita_type(T1, Subs0, Canon, Text, Subs).
cpp_ita_type(base(Q, [typedef(scoped(P, X))]), Subs0, Canon, Text, Subs) :- is_list(P), cpp_ita_nstype(P, X, K), !, cpp_ita_type(base(Q, [typedef(K)]), Subs0, Canon, Text, Subs).   % A TYPE NAMED THROUGH ITS NAMESPACES (1.6.171, below)
cpp_ita_type(T0, Subs0, Canon, Text, Subs) :- cpp_ita_va_list(T0, Q), cpp_ita_va_abi(Q, T1), !, cpp_ita_type(T1, Subs0, Canon, Text, Subs).   % ... and where it is no parameter, `va_list *' (1.6.170)
cpp_ita_type(base(Q, [typedef(N)]), Subs0, Canon, Text, Subs) :- atom(N), cpp_ita_c_struct(N, Name), !, cpp_ita_global(Name, Q, Subs0, Canon, Text, Subs).
%% A LIBRARY NAMESPACE'S KEYED TYPE THAT NO TABLE HOLDS IS ITS BARE NAME'S (1.6.174, the mac job over 1.6.171): over Apple's SDK
%% libc++'s `using size_t = decltype(sizeof(int));' is noted by its bare name, where no global `size_t' stood yet, and
%% `__next_prime(size_t)' names it `std.size_t' after <sys/_types/_size_t.h> defined one, so its symbol was
%% `_ZNSt3__112__next_primeENS_10std.size_tE', which libc++'s dylib has not; a key `NS.X' that is no typedef, no class and
%% no tag is spelled as X's type where X is a typedef
cpp_ita_type(base(Q, [typedef(K)]), Subs0, Canon, Text, Subs) :- cpp_ita_bare_key(K, N), cpp_ita_type(base(Q, [typedef(N)]), Subs0, Canon, Text, Subs).
cpp_ita_type(T0, Subs0, Canon, Text, Subs) :- ccl_resolve_type(T0, T), cpp_ita_type_(T, Subs0, Canon, Text, Subs).
cpp_ita_ttp_args(N, Args, Subs0, AC, AT, Subs) :- nb_current('$cpp_ita_tps', Refs), memberchk('$ttpack'(N)-K, Refs), length(As1, K), append(As1, As2, Args), !,
    cpp_ita_dep_targs(As1, Subs0, C1, T1, Subs1), cpp_ita_dep_targs(As2, Subs1, C2, T2, Subs), atomic_list_concat([C1, 'J', C2, 'E'], AC), atomic_list_concat([T1, 'J', T2, 'E'], AT).
cpp_ita_ttp_args(_, Args, Subs0, AC, AT, Subs) :- cpp_ita_dep_targs(Args, Subs0, AC, AT, Subs).
%% the scope of a dependent member type: a template parameter's code or a template-id, then the names between, each prefix a candidate
cpp_ita_dep_scope(P, Subs0, Code, T, Subs) :- atom(P), cpp_ita_tparam(P, Code), !, cpp_ita_tp_use(Code, Subs0, T, Subs).
cpp_ita_dep_scope(tmpl(N, As), Subs0, C, T, Subs) :- cpp_ita_names_tparam(As), atom(N), \+ cpp_ita_tparam(N, _), !, cpp_ita_dep_chain(N, As, Subs0, _, C, T2, Subs1), ( cpp_ita_sub(C, Subs1, Code) -> T = Code, Subs = Subs1 ; T = T2, cpp_ita_note(C, Subs1, Subs) ).   % the prefix, with no `N ... E' of its own
cpp_ita_dep_scope(tmpl(N, As), Subs0, C, T, Subs) :- cpp_ita_names_tparam(As), cpp_ita_type(base([], [typedef(tmpl(N, As))]), Subs0, C, T, Subs).
cpp_ita_dep_path([], C, T, Subs, C, T, Subs).
cpp_ita_dep_path([S|Ss], C0, T0, Subs0, C, T, Subs) :- ccl_byte_length(S, L), atomic_list_concat([C0, L, S], C1), cpp_ita_level(C1, T0, L, S, Subs0, T1, Subs1), cpp_ita_dep_path(Ss, C1, T1, Subs1, C, T, Subs).
cpp_ita_bare_key(K, N) :- atom(K), sub_atom(K, _, 1, _, '.'), \+ catch(ccl_typedef_of(K, _), _, fail), \+ cpp_class_known(K), \+ catch(ccl_tag(K, _), _, fail),
    atomic_list_concat([P|Ps], '.', K), Ps \== [], P \== '', last(Ps, N), N \== '', catch(ccl_typedef_of(N, _), _, fail), !.
%% A TYPE THAT A PATTERN NAMES THROUGH ITS NAMESPACES (1.6.171): `template <class T> int t2(T, n2::D &d)' in the namespace that
%% holds n2 is `_ZN2n12t2IiEEiT_RNS_2n21DE' -- the pattern's words are spelled as they are written, and a name with a scope had
%% no spelling, so every instance of a template whose parameters name a class, an enumeration or a template-id through a
%% namespace kept this compiler's name, `t2.int'. The name is the one that the scope's namespaces key (cpp_ns_key/3), or the
%% bare one; a scope that is a class or a template's parameter, `T::type', is spelled by no clause still
cpp_ita_nstype(P, tmpl(N, Args), tmpl(K, Args1)) :- !, atom(N), ( cpp_ita_nstype_name(P, N, K) -> Args1 = Args ; P = [std|_], cpp_hdr_ns(N, [std|_]), K = N, cpp_ita_lib_args(N, Args, Args1) ).   % ... and a library's template (1.6.214): `int f(std::vector<T>)' is `_Z1fIiEiNSt3__16vectorIT_NS0_9allocatorIS2_EEEE', and had this compiler's own name
cpp_ita_nstype(P, N, K) :- atom(N), cpp_ita_nstype_name(P, N, K).
%% ... the arguments that its parameters default, over those given
cpp_ita_lib_args(N, Args, Args1) :- cpp_template(N, TPs0, _), findall(TP, ( member(TP, TPs0), TP = tparam(_, _, _) ), TPs), ( length(Args, LA), length(TPs, LT), LA < LT, \+ ( member(tparam(K, _, _), TPs), cpp_pack_kind(K) ) -> cpp_ita_lib_args_(TPs, Args, [], Args1) ; Args1 = Args ), !.
cpp_ita_lib_args_([], _, _, []).
cpp_ita_lib_args_([tparam(_, P, _)|TPs], [A|As], B, [A|Bs]) :- !, cpp_ita_lib_args_(TPs, As, [P-A|B], Bs).
cpp_ita_lib_args_([tparam(_, P, D)|TPs], [], B, [A|Bs]) :- D \== none, cpp_subst(D, B, A), cpp_ita_lib_args_(TPs, [], [P-A|B], Bs).
cpp_ita_nstype_name(P, N, K) :- findall(Sg, ( member(Sg, P), Sg \== global ), NP), catch('$cpp_ns_names'(NsL), _, fail), forall(member(Sg, NP), ( atom(Sg), memberchk(Sg, NsL) )),
    ( catch(cpp_ns_key(P, N, K0), _, fail) -> K = K0 ; K = N ).
cpp_ita_c_struct(N, Name) :- \+ catch('$cpp_type_ns'(N, _), _, fail), \+ cpp_class_known(N), \+ catch('$cpp_inst'(N, _), _, fail), ccl_typedef_of(N, T), cpp_ita_c_struct_(N, T, Name).   % a type of the program in a namespace of its own is none (0.180)
cpp_ita_c_struct(N, N) :- \+ catch('$cpp_type_ns'(N, _), _, fail), \+ ccl_typedef_of(N, _), catch(ccl_tag(N, Ms), _, fail), Ms \== none, \+ ccl_is_enum_tag(Ms), cpp_ita_c_tag(N), \+ catch('$cpp_inst'(N, _), _, fail), !.   % A C STRUCT NAMED BY ITS TAG ALONE (0.134): <time.h>'s `struct tm', which no typedef names -- `time_put<char>::put(iter_type, ios_base &, char_type, const tm *, const char_type *, const char_type *)' is shipped as `..3putES4_RNS_8ios_baseEcPK2tmPKcSC_', the typedef road found no name for `tm', and the call kept this compiler's own: an undefined symbol at the link of every `std::put_time' and `std::get_time'
cpp_class_known(N) :- catch(cpp_class_l(N, _), _, fail).   % ... in a process WITHOUT the desugaring's registries too (the mangler's own check, test/cpp.pl's c34, spells its symbols with no class registered: an existence error there, 0.94's first gate)
cpp_ita_c_struct_(N, base(_, [struct(anon, _)]), N) :- !.
cpp_ita_c_struct_(N, base(_, [union(anon, _)]), N) :- !.
cpp_ita_c_struct_(_, base(_, [struct(S, _)]), S) :- atom(S), cpp_ita_c_tag(S), !.
cpp_ita_c_struct_(_, base(_, [union(S, _)]), S) :- atom(S), cpp_ita_c_tag(S), !.
cpp_ita_c_struct_(_, base(_, [typedef(N2)]), Name) :- atom(N2), cpp_ita_c_struct(N2, Name).
%% ... A TAG IS A C STRUCT'S where no class of that name is registered, or where the one registered stands in an
%% `extern "C"' scope (`c' in the header index; 0.115): glibc's `struct _IO_FILE' is a library class once a header
%% load registers it, and `__is_posix_terminal(FILE *)' kept its plain name -- an undefined symbol at the link of
%% every std::print (`_ZNSt3__119__is_posix_terminalEP8_IO_FILE').
cpp_ita_c_tag(S) :- \+ cpp_class_known(S), !.
cpp_ita_c_tag(S) :- catch(cpp_hdr_ns(S, c), _, fail).
cpp_ita_c_tag(S) :- catch(cpp_hdr_ns(S, []), _, fail).   % ... OR IN THE GLOBAL NAMESPACE (0.134): glibc's `struct tm' stands before <time.h>'s `extern "C"' and is a library class once a header load registers it; a class at global scope is its bare name, `2tm'
cpp_ita_global(Name, Q, Subs0, Canon, Text, Subs) :- cpp_abi_tags(Name, Ts), cpp_ita_src(Name, Ts, C0),   % its ABI tags too (0.236)
    ( cpp_ita_sub(C0, Subs0, Code) -> T0 = Code, Subs1 = Subs0 ; T0 = C0, cpp_ita_note(C0, Subs0, Subs1) ),
    ( cpp_ita_cv(Q, CV), CV \== '' -> atom_concat(CV, C0, Canon), cpp_ita_wrap_cv(CV, Canon, T0, Subs1, Text, Subs) ; Canon = C0, Text = T0, Subs = Subs1 ).
%% THE CV-QUALIFIERS OF A TYPE as the mangling spells them (0.117): `V' for volatile, then `K' for const -- the group is ONE substitution candidate with its type
%% (`PVKv' is `void const volatile *'). Dropped, libc++'s `__cxx_atomic_notify_one(void const volatile *)' was called by a symbol no library exports.
cpp_ita_cv(Q, CV) :- ( memberchk(volatile, Q) -> V = 'V' ; V = '' ), ( memberchk(const, Q) -> K = 'K' ; K = '' ), atom_concat(V, K, CV).
cpp_ita_wrap_cv(CV, Canon, Inner, Subs0, Text, Subs) :-
    (   cpp_ita_sub(Canon, Subs0, Code) -> Text = Code, Subs = Subs0
    ;   atom_concat(CV, Inner, Text), cpp_ita_note(Canon, Subs0, Subs) ).
%% A COMPLEX TYPE is `C' and its real type's code, a substitution candidate as a pointer is (0.136; clang's `nn(_Complex double,
%% _Complex double)' is `ECdS0_'); a bare `_Complex' is a double's
cpp_ita_type_(base(Q, S), Subs0, Canon, Text, Subs) :- memberchk('_Complex', S), !, ccl_delete_one(S, '_Complex', S0), ( S0 == [] -> S1 = [double] ; S1 = S0 ),
    cpp_ita_type(base([], S1), Subs0, C0, T0, Subs1), atom_concat('C', C0, C1), cpp_ita_wrap(C1, T0, Subs1, T1, Subs2),
    ( cpp_ita_cv(Q, CV), CV \== '' -> atom_concat(CV, C1, Canon), cpp_ita_wrap_cv(CV, Canon, T1, Subs2, Text, Subs) ; Canon = C1, Text = T1, Subs = Subs2 ).
%% A VECTOR TYPE is `Dv' its lanes `_' and its element's code, a substitution candidate (0.162; clang++'s `k(f2, f2)' is
%% `_Z1kDv2_fS_'), a `vector_size' one and an `ext_vector_type' one alike, a bool vector's element `b' -- two types still, neither the
%% other's substitution (1.6.196): `void u14(F4, E4)' is `_Z3u14Dv4_fDv4_f', so the key of an ext one is its own
cpp_ita_type_(base(Q, [vec(VK, N, E)]), Subs0, Canon, Text, Subs) :- !, cpp_ita_type(E, Subs0, C0, T0, Subs1), ( VK == ext -> VP = '$x' ; VP = '' ), atomic_list_concat([VP, 'Dv', N, '_', C0], C1),
    ( cpp_ita_sub(C1, Subs1, Code) -> T1 = Code, Subs2 = Subs1 ; atomic_list_concat(['Dv', N, '_', T0], T1), cpp_ita_note(C1, Subs1, Subs2) ),
    ( cpp_ita_cv(Q, CV), CV \== '' -> atom_concat(CV, C1, Canon), cpp_ita_wrap_cv(CV, Canon, T1, Subs2, Text, Subs) ; Canon = C1, Text = T1, Subs = Subs2 ).
cpp_ita_type_(base(Q, [auto]), Subs0, Canon, Text, Subs) :- !, ( memberchk(decltype_auto, Q) -> B = 'Dc' ; B = 'Da' ),   % A PLACEHOLDER (0.236): an instance's pattern's `auto' result `Da', `decltype(auto)' `Dc'
    ( cpp_ita_cv(Q, CV), CV \== '' -> atom_concat(CV, B, Canon), cpp_ita_wrap_cv(CV, Canon, B, Subs0, Text, Subs) ; Canon = B, Text = B, Subs = Subs0 ).
cpp_ita_type_(base(Q, S), Subs0, Canon, Text, Subs) :- cpp_mangle_basic(S, B), !,
    ( cpp_ita_cv(Q, CV), CV \== '' -> atom_concat(CV, B, Canon), cpp_ita_wrap_cv(CV, Canon, B, Subs0, Text, Subs) ; Canon = B, Text = B, Subs = Subs0 ).
cpp_ita_type_(base(Q, [typedef(N)]), Subs0, Canon, Text, Subs) :- atom(N), cpp_ita_tparam(N, Code), !,   % a parameter WRITTEN as the template's own parameter is `T_', `T0_' ..., each a substitution candidate of its own
    cpp_ita_tp_use(Code, Subs0, T0, Subs1),
    ( cpp_ita_cv(Q, CV), CV \== '' -> atom_concat(CV, Code, Canon), cpp_ita_wrap_cv(CV, Canon, T0, Subs1, Text, Subs) ; Canon = Code, Text = T0, Subs = Subs1 ).
cpp_ita_type_(base(Q, [typedef(N)]), Subs0, Canon, Text, Subs) :- atom(N), catch('$cpp_lname'(N, _, _), _, fail), once(cpp_local_canon(N, C0)), !,   % A LOCAL TYPE (0.236): its local name, one candidate
    ( cpp_ita_sub(C0, Subs0, Code) -> T0 = Code, Subs1 = Subs0 ; once(cpp_local_name(N, Subs0, T0, Subs10)), cpp_ita_note(C0, Subs10, Subs1), cpp_lown_note(N, T0) ),
    ( cpp_ita_cv(Q, CV), CV \== '' -> atom_concat(CV, C0, Canon), cpp_ita_wrap_cv(CV, Canon, T0, Subs1, Text, Subs) ; Canon = C0, Text = T0, Subs = Subs1 ).
cpp_ita_type_(base(Q, [typedef(N)]), Subs0, Canon, Text, Subs) :- atom(N), cpp_ita_class(N, Subs0, C0, T0, Subs1), !,
    ( cpp_ita_cv(Q, CV), CV \== '' -> atom_concat(CV, C0, Canon), cpp_ita_wrap_cv(CV, Canon, T0, Subs1, Text, Subs) ; Canon = C0, Text = T0, Subs = Subs1 ).
cpp_ita_type_(base(Q, [struct(N, _)]), Subs0, Canon, Text, Subs) :- atom(N), cpp_ita_type_(base(Q, [typedef(N)]), Subs0, Canon, Text, Subs).
cpp_ita_type_(base(Q, [union(N, _)]), Subs0, Canon, Text, Subs) :- atom(N), N \== anon, cpp_ita_type_(base(Q, [typedef(N)]), Subs0, Canon, Text, Subs).   % ... and a plain union's, which resolves to a union since 0.201: in a namespace of the program `N2ns1VE', as a struct is (the global clause below took it, `1V')
cpp_ita_type_(base(Q, [class(_, N, _, _)]), Subs0, Canon, Text, Subs) :- atom(N), cpp_ita_type_(base(Q, [typedef(N)]), Subs0, Canon, Text, Subs).
cpp_ita_type_(base(Q, [S]), Subs0, Canon, Text, Subs) :- cpp_unnamed_spec(S), cpp_unnamed_member_name(S, Subs0, T0, Subs1), !, cpp_unnamed_member_name(S, [], C0, _),   % AN UNNAMED TYPE OF A CLASS (0.236): `N1UUt_E'
    ( cpp_ita_cv(Q, CV), CV \== '' -> atom_concat(CV, C0, Canon), cpp_ita_wrap_cv(CV, Canon, T0, Subs1, Text, Subs) ; Canon = C0, Text = T0, Subs = Subs1 ).
cpp_ita_type_(base(Q, [E]), Subs0, Canon, Text, Subs) :- ( E = enum(N, _) ; E = enum_class(N, _) ), atom(N), \+ sub_atom(N, _, _, _, '.'), \+ catch(cpp_hdr_ns(N, _), _, fail), \+ catch('$cpp_type_ns'(N, _), _, fail), !, cpp_ita_global(N, Q, Subs0, Canon, Text, Subs).   % A GLOBAL ENUM OF THE PROGRAM is a global name, `1K' (0.110): taken to its name it resolved back to the enum and asked again without end -- libc++'s `__declval<K *&>' behind a std::array of an enum
cpp_ita_type_(base(Q, [enum(N, _)]), Subs0, Canon, Text, Subs) :- atom(N), cpp_ita_type_(base(Q, [typedef(N)]), Subs0, Canon, Text, Subs).   % A NESTED ENUM IS A NESTED NAME (0.94): `ios_base::seekdir' in `basic_streambuf<char>::seekoff', shipped as `NS_8ios_base7seekdirE'; the tag resolves to its enum spec, which no clause took, and the vtable named the slot by its plain name
cpp_ita_type_(base(Q, [enum_class(N, _)]), Subs0, Canon, Text, Subs) :- atom(N), cpp_ita_type_(base(Q, [typedef(N)]), Subs0, Canon, Text, Subs).
cpp_ita_type_(base(Q, [struct(N, _)]), Subs0, Canon, Text, Subs) :- atom(N), N \== anon, \+ cpp_class_known(N), \+ catch(cpp_hdr_ns(N, _), _, fail), !, cpp_ita_global(N, Q, Subs0, Canon, Text, Subs).   % a NAMED C struct reached through its tag: `struct tm' is `2tm'
cpp_ita_type_(base(Q, [union(N, _)]), Subs0, Canon, Text, Subs) :- atom(N), N \== anon, \+ cpp_class_known(N), \+ catch(cpp_hdr_ns(N, _), _, fail), !, cpp_ita_global(N, Q, Subs0, Canon, Text, Subs).
cpp_ita_type_(pack(T), Subs0, Canon, Text, Subs) :- !, cpp_ita_type(T, Subs0, C0, T0, Subs1), atom_concat('Dp', C0, Canon), atom_concat('Dp', T0, Text0), cpp_ita_whole(Canon, Text0, Subs1, Text, Subs).   % A PACK EXPANSION (0.236): `Dp <type>', `DpT_', a candidate
cpp_ita_type_(ptr(Q, T), Subs0, Canon, Text, Subs) :- cpp_ita_type(T, Subs0, C0, T0, Subs1), atom_concat('P', C0, C1), cpp_ita_wrap(C1, T0, Subs1, T1, Subs2),
    ( cpp_ita_cv(Q, CV), CV \== '' -> atom_concat(CV, C1, Canon), cpp_ita_wrap_cv(CV, Canon, T1, Subs2, Text, Subs) ; Canon = C1, Text = T1, Subs = Subs2 ).
cpp_ita_type_(ref(_, T), Subs0, Canon, Text, Subs) :- cpp_ita_type(T, Subs0, C0, T0, Subs1), atom_concat('R', C0, Canon), cpp_ita_wrap(Canon, T0, Subs1, Text, Subs).
cpp_ita_type_(rref(_, T), Subs0, Canon, Text, Subs) :- cpp_ita_type(T, Subs0, C0, T0, Subs1), atom_concat('O', C0, Canon), cpp_ita_wrap(Canon, T0, Subs1, Text, Subs).
%% A FUNCTION TYPE, AN ARRAY AND A POINTER TO MEMBER IN A MANGLED NAME (0.117): `F <result> <parameters> E' (`v' for none,
%% `z' for the ellipsis), `A <bound> _ <element>' and `M <class> <member type>' -- each a substitution candidate once
%% complete, as a pointer over it is. `std::set_terminate(void (*)())' is `_ZSt13set_terminatePFvvE', and without the
%% clause the type had no spelling, the name stayed this compiler's own and the link named `set_terminate'.
cpp_ita_type_(fn(Ret, Ps, V), Subs0, Canon, Text, Subs) :-
    cpp_ita_fn(Ret, Ps, V, Subs0, Canon, Text0, Subs2), cpp_ita_whole(Canon, Text0, Subs2, Text, Subs).
cpp_ita_type_(arr(NE, E), Subs0, Canon, Text, Subs) :-
    (   nonvar(NE), NE = id(X), atom(X), cpp_ita_tparam(X, Code) -> K = Code   % a bound that is the template's parameter (1.6.171; <array-type> ::= A <dimension expression> _ <type>): `T (&)[N]' is `RAT0__T_', where it was `RA_T_'
    ;   nonvar(NE), ccl_const_eval(NE, K) -> true ; K = '' ),
    cpp_ita_type(E, Subs0, EC, ET, Subs1),
    atomic_list_concat(['A', K, '_', EC], Canon), atomic_list_concat(['A', K, '_', ET], Text0), cpp_ita_whole(Canon, Text0, Subs1, Text, Subs).
cpp_ita_type_(memptr(C0, Q, T), Subs0, Canon, Text, Subs) :- is_list(Q), cpp_ita_cv(Q, CV), CV \== '', !, cpp_ita_type(memptr(C0, [], T), Subs0, C1, T1, Subs2), atom_concat(CV, C1, Canon), cpp_ita_wrap_cv(CV, Canon, T1, Subs2, Text, Subs).   % its own qualifiers (1.6.285): `void f(int U::*const &)' is `_Z1fRKM1Ui'
cpp_ita_type_(memptr(C0, _, T), Subs0, Canon, Text, Subs) :- cpp_ita_memptr_class(C0, C),
    cpp_ita_type(base([], [typedef(C)]), Subs0, CC, CT, Subs1),
    (   ccl_resolve_type(T, fn(R, Ps, V))   % THE FUNCTION TYPE OF A POINTER TO MEMBER takes a place in the table and is never substituted (0.181), as clang's mangler has it: `_Z2k1PFiiEM1AFiiE', `_Z2k8M1AKFiiEM1BKFiiE' -- it was `M1AS_'
    ->  cpp_ita_fn(R, Ps, V, Subs1, TC, TT, Subs1b), atomic_list_concat(['M', CC, TC], Canon), cpp_ita_note('$mfn'(Canon), Subs1b, Subs2)   % ... a place of its own, keyed by the whole: the same pointer to member again is the whole's substitution, and takes none
    ;   cpp_ita_type(T, Subs1, TC, TT, Subs2), atomic_list_concat(['M', CC, TC], Canon) ),
    atomic_list_concat(['M', CT, TT], Text0), cpp_ita_whole(Canon, Text0, Subs2, Text, Subs).
%% ... the class of a pointer to member: its name, and where a pattern names it through a scope, `T n2::D::*' in a template of
%% the namespace that holds n2, the class that the scope names (1.6.171): the instance kept this compiler's name, `tm.int'
cpp_ita_memptr_class(C, C) :- atom(C), !.
cpp_ita_memptr_class(scoped(P, N), K) :- is_list(P), cpp_ita_nstype(P, N, K), atom(K).
%% A FUNCTION TYPE'S SPELLING: `[V][K] F <result> <parameters> [R|O] E', a member function type's qualifiers among it (0.181;
%% the reader's q(V, Qs)): `M1AKFiiE' for `int (A::*)(int) const', `M1AFiiOE' for `&&' -- the qualified type ONE candidate
cpp_ita_fn(Ret, Ps, V0, Subs0, Canon, Text, Subs) :- cpp_fn_q(V0, V, Qs),
    cpp_ita_type(Ret, Subs0, RC, RT, Subs1), cpp_ita_fparams(Ps, V, Subs1, PC, PT, Subs), cpp_ita_cv(Qs, CV), cpp_ita_refq(Qs, RQ),
    ( memberchk(noexcept, Qs) -> DO = 'Do' ; DO = '' ),   % a noexcept function type (0.198): `[V][K] Do F ... E', `PDoFvvE' for `void (*)() noexcept'
    ( catch(ccl_gattr_of(Ret, cc(CK)), _, fail), memberchk(CK-VQ, [ms_abi-'U6ms_abi', swiftcall-'U9swiftcall', swiftasynccall-'U14swiftasynccall']) -> true ; VQ = '' ),   % a calling convention, the vendor's qualifier of the function type (1.6.196): `_Z2cbPU6ms_abiFiiEi'; clang spells these three
    atomic_list_concat([VQ, CV, DO, 'F', RC, PC, RQ, 'E'], Canon), atomic_list_concat([VQ, CV, DO, 'F', RT, PT, RQ, 'E'], Text).
cpp_ita_refq(Qs, R) :- ( memberchk(explicit_this(_, _), Qs) -> R = 'H' ; ( memberchk('&&', Qs) ; memberchk(refq(rvalue), Qs) ) -> R = 'O' ; ( memberchk('&', Qs) ; memberchk(refq(lvalue), Qs) ) -> R = 'R' ; R = '' ).   % a function type's words and a method's own refq/1 (1.6.146)
%% a function type's parameters: each as the function's own would be -- an array or a function is the pointer it
%% decays to and a by-value parameter has no top-level const ([dcl.fct]/5) -- the canonical spelling beside the text
cpp_ita_fparams([], false, Subs, v, v, Subs) :- !.
cpp_ita_fparams(Ps, V, Subs0, Canon, Text, Subs) :- cpp_ita_fps(Ps, Subs0, C0, T0, Subs), ( V == true -> atom_concat(C0, z, Canon), atom_concat(T0, z, Text) ; Canon = C0, Text = T0 ).
cpp_ita_fps([], Subs, '', '', Subs).
cpp_ita_fps([P|Ps], Subs0, Canon, Text, Subs) :- ( P = param(PT0, _) ; P = param(PT0, _, _) ), !,
    cpp_ita_param_type(PT0, PT), cpp_ita_type(PT, Subs0, C1, T1, Subs1), cpp_ita_fps(Ps, Subs1, C2, T2, Subs), atom_concat(C1, C2, Canon), atom_concat(T1, T2, Text).
cpp_ita_fps([_|Ps], Subs0, Canon, Text, Subs) :- cpp_ita_fps(Ps, Subs0, Canon, Text, Subs).
cpp_ita_param_type(pack(T), pack(T)) :- !.   % a pack's expansion stays one (0.236): `DpT_'
cpp_ita_param_type(base(Q, [S]), base(Q1, [S])) :- cpp_ita_dependent, ( S = decltype(_) ; S = typedef(N), atom(N), cpp_ita_tparam(N, _) ; S = typedef(tmpl(_, As)), cpp_ita_dep_args(As) ), !, subtract(Q, [const, volatile], Q1).   % ... and the pattern's own words, unresolved
cpp_ita_param_type(T0, T) :- ccl_resolve_type(T0, T1),
    (   T1 = arr(_, E) -> T = ptr([], E)
    ;   T1 = fn(_, _, _) -> T = ptr([], T1)
    ;   T1 = base(Q, S), ( memberchk(const, Q) ; memberchk(volatile, Q) ) -> subtract(Q, [const, volatile], Q1), T = base(Q1, S)
    ;   T1 = ptr(Q, P), ( memberchk(const, Q) ; memberchk(volatile, Q) ) -> subtract(Q, [const, volatile], Q1), T = ptr(Q1, P)
    ;   T = T1 ).
cpp_ita_whole(Canon, Text0, Subs0, Text, Subs) :- ( cpp_ita_sub(Canon, Subs0, Code) -> Text = Code, Subs = Subs0 ; Text = Text0, cpp_ita_note(Canon, Subs0, Subs) ).
%% a layer's spelling: the whole known -> its code; else the layer's letter over the inner spelling, and noted
cpp_ita_wrap(Canon, Inner, Subs0, Text, Subs) :-
    (   cpp_ita_sub(Canon, Subs0, Code) -> Text = Code, Subs = Subs0
    ;   sub_atom(Canon, 0, 1, _, Letter), atom_concat(Letter, Inner, Text), cpp_ita_note(Canon, Subs0, Subs) ).
%% a class as a TYPE: its nested name `N <prefix> <chain> E' (`St<len>name' for a name directly in std), the whole a
%% candidate; the class must be a library's, with a namespace path (cpp_class_scope)
cpp_ita_class(N, Subs0, Canon, Text, Subs) :-
    cpp_class_scope(N, Path, Chain),
    cpp_ita_ns(Path, '', '', Subs0, C0, T0, Subs1),
    (   Path == [std], Chain = [plain(Last)]
    ->  ccl_byte_length(Last, L), atomic_list_concat(['St', L, Last], Canon), ( cpp_ita_sub(Canon, Subs1, Code) -> Text = Code, Subs = Subs1 ; Text = Canon, cpp_ita_note(Canon, Subs1, Subs) )
    ;   Path == [], Chain = [L1]   % AN UNSCOPED NAME (0.180), a class of the program at file scope or its template's instance: `1A', `3BoxIiE', no `N ... E'
    ->  cpp_ita_last_level(L1, C0, T0, Subs1, Canon, T1, Subs2), ( cpp_ita_sub(Canon, Subs2, Code) -> Text = Code, Subs = Subs2 ; Text = T1, cpp_ita_note(Canon, Subs2, Subs) )
    ;   cpp_ita_chain_type(Chain, C0, T0, Subs1, C1, T1, Subs2),
        Canon = C1,                                                                                  % THE KEY IS THE CHAIN'S OWN, as a prefix level's is: the ABI counts `basic_istream<char>' the prefix and the type as ONE entity
        ( cpp_ita_sub(Canon, Subs2, Code) -> Text = Code, Subs = Subs2 ; atomic_list_concat(['N', T1, 'E'], Text), cpp_ita_note(Canon, Subs2, Subs) ) ).
%% ... a key with `N ... E' around it matched no prefix level, so `basic_istream<char>::sentry::sentry(basic_istream<char> &,
%% bool)' spelled its parameter afresh, `RNS0_IcS2_EE', where the library has `RS3_' -- the instance noted as the
%% constructor's own prefix; the sentry constructors were the two symbols the link named.
%% the chain of a TYPE: every level but the last is a prefix candidate; the last is the type's own (noted whole above)
cpp_ita_chain_type([L], C0, T0, Subs0, C, T, Subs) :- !, cpp_ita_last_level(L, C0, T0, Subs0, C, T, Subs).
cpp_ita_chain_type([L|Ls], C0, T0, Subs0, C, T, Subs) :- cpp_ita_chain([L], C0, T0, Subs0, C1, T1, Subs1), cpp_ita_chain_type(Ls, C1, T1, Subs1, C, T, Subs).
cpp_ita_last_level(plain(N), C0, T0, Subs, C, T, Subs) :- ccl_byte_length(N, L), atomic_list_concat([C0, L, N], C), atomic_list_concat([T0, L, N], T).
cpp_ita_last_level(plain(N, Ts), C0, T0, Subs, C, T, Subs) :- cpp_ita_src(N, Ts, Src), atom_concat(C0, Src, C), atom_concat(T0, Src, T).
cpp_ita_last_level(inst(N, Args), C0, T0, Subs0, C, T, Subs) :- cpp_ita_last_level(inst(N, Args, []), C0, T0, Subs0, C, T, Subs).
cpp_ita_last_level(inst(N, Args, Ts), C0, T0, Subs0, C, T, Subs) :-
    cpp_ita_src(N, Ts, Src), atom_concat(C0, Src, C1), cpp_ita_level(C1, T0, '', Src, Subs0, T1, Subs1),   % the template-name prefix IS a candidate
    cpp_ita_targs_t(N, Args, Subs1, ACanon, AText, Subs), atomic_list_concat([C1, 'I', ACanon, 'E'], C), atomic_list_concat([T1, 'I', AText, 'E'], T).
%% the substitution table: a key's code by its position, S_ then S0_ S1_ ... in base 36
cpp_ita_sub(Key, Subs, Code) :- cpp_ita_index(Subs, Key, 0, I), cpp_ita_code(I, Code).
cpp_ita_index([K|_], K, I, I) :- !.
cpp_ita_index([_|Ks], K, I0, I) :- I1 is I0 + 1, cpp_ita_index(Ks, K, I1, I).
cpp_ita_code(0, 'S_') :- !.
cpp_ita_code(I, Code) :- I1 is I - 1, cpp_base36(I1, D), atomic_list_concat(['S', D, '_'], Code).
cpp_base36(N, D) :- N < 36, !, cpp_digit36(N, D).
cpp_base36(N, D) :- Q is N // 36, R is N mod 36, cpp_base36(Q, D1), cpp_digit36(R, D2), atom_concat(D1, D2, D).
cpp_digit36(N, D) :- ( N < 10 -> C is 48 + N ; C is 55 + N ), atom_codes(D, [C]).
cpp_ita_note(Key, Subs0, Subs) :- ( memberchk(Key, Subs0) -> Subs = Subs0 ; append(Subs0, [Key], Subs) ).
%% WHERE A LIBRARY CLASS LIVES: its namespace path and its chain of classes from the outermost -- a plain class, a
%% nested one (through '$cpp_enclosing'), a template's instance or specialization by its template and arguments
cpp_class_scope(C, Path, Chain) :- atom(C), cpp_class_scope_(C, Path, Chain).
cpp_class_scope_(C, Path, Chain) :- cpp_enclosing(C, Enc), !, cpp_class_scope_(Enc, Path, Chain0),
    (   '$cpp_inst'(C, inst(N, Args)), '$cpp_nested_tmpl'(_, Short, N) -> cpp_ita_packed(N, Args, Args1), Lv = inst(Short, Args1)   % AN INSTANCE OF A MEMBER CLASS TEMPLATE by the template's name and its arguments (1.6.214): `Out::In<int>::h' and `Out::Jn<int>::h' were both `_ZN3Out3int1hEv', by the last word of the instance's own name
    ;   cpp_last_segment(C, Last), cpp_ita_plain(C, Last, Lv) ), append(Chain0, [Lv], Chain).
cpp_class_scope_(C, Path, Chain) :- ccl_tag(C, Ms), ccl_is_enum_tag(Ms), once('$cpp_ctype'(Enc, Last, base([], [typedef(C)]))), cpp_last_segment(C, Last), !,   % ... THE HOLDER'S TYPE OF THAT NAME (0.117): an alias is no holder -- `typedef _Tp value_type' of `__split_buffer<std::byte, ...>' made std::byte "__split_buffer<byte, ...>::value_type", and the mangler walked it for ever (`vector<std::byte>': 4 GB in ten seconds)   % a NESTED ENUM (0.94): recorded as a type of its holder (cpp_nested_names), never in '$cpp_enclosing'
    cpp_class_scope_(Enc, Path, Chain0), append(Chain0, [plain(Last)], Chain).
cpp_class_scope_(C, Path, [Lv]) :- '$cpp_inst'(C, inst(N, Args0)), !, cpp_ita_packed(N, Args0, Args), ( cpp_hdr_ns(N, P0) -> P0 = [_|_], Path = P0, L = N ; cpp_prog_scope(N, Path), cpp_last_segment(N, L) ),
    ( cpp_abi_tags(N, Ts), Ts \== [] -> Lv = inst(L, Args, Ts) ; Lv = inst(L, Args) ).   % its template's ABI tags (0.236)
cpp_class_scope_(C, Path, [Lv]) :- cpp_hdr_ns(C, Path), Path = [_|_], cpp_ita_plain(C, C, Lv).
cpp_class_scope_(C, Path, [Lv]) :- \+ catch(cpp_hdr_ns(C, _), _, fail), ( catch('$cpp_type_ns'(C, _), _, fail) -> true ; cpp_class_known(C), \+ cpp_lib_class(C) ), cpp_prog_scope(C, Path), cpp_last_segment(C, L), cpp_ita_plain(C, L, Lv).
%% A CLASS TEMPLATE'S ARGUMENTS FOR ITS PARAMETER PACK ARE ONE ARGUMENT, `J ... E' (Itanium 5.1.5.4; 1.6.214): `R<int, char>' of
%% `template <class... U> struct R' is `1RIJicEE' and std::tuple<int, char> `NSt3__15tupleIJicEEE'; each was `1RIicE', so a function
%% over one, or a member of one, that a unit of clang++ defines was an undefined symbol at the link. The instance keeps the
%% arguments in a row; the template's own list says where the pack begins
cpp_ita_packed(N, As0, As) :- atom(N), catch('$cpp_tmplh'(N, TPs0, _, _), _, fail), !, findall(K, member(tparam(K, _, _), TPs0), Ks),
    ( nth0(I, Ks, K1), ( K1 == pack ; K1 = vpack(_) ) -> length(Fs, I), ( append(Fs, Rs, As0), Rs \= [pack(_)] -> append(Fs, [pack(Rs)], As) ; As = As0 ) ; As = As0 ).
cpp_ita_packed(_, As, As).
%% A TYPE OF THE PROGRAM (0.180), for the type information's names, which clang spells: at file scope or in a namespace of
%% its own (`1A', `N2ns1AE', a plain struct's too, `N2ns1PE'), its template's instance (`3BoxIiE'), nested (above:
%% `N5Outer5InnerE'); a local class's or a closure's name, which has a dot, none; the program's functions keep this
%% compiler's names
cpp_prog_scope(N, Path) :- atom(N), catch('$cpp_own_ns_full'(N, P), _, fail), !, Path = P.   % an inline namespace is in the class's symbols (1.6.171): `lb::v1::S::m()' is `_ZN2lb2v11S1mEv'
cpp_prog_scope(N, Path) :- atom(N), catch('$cpp_type_ns'(N, P), _, fail), !, Path = P.
cpp_prog_scope(N, []) :- atom(N), \+ sub_atom(N, _, _, _, '.'), \+ catch('$cpp_lib'(N), _, fail).
cpp_last_segment(C, Last) :- atomic_list_concat(Segs, '.', C), ccl_last(Segs, Last).
cpp_mangle_ns([std|Rest], T) :- !, cpp_mangle_ns_(Rest, R), atom_concat('St', R, T).     % St is std's own abbreviation
cpp_mangle_ns(Path, T) :- cpp_mangle_ns_(Path, T).
cpp_mangle_ns_([], '').
cpp_mangle_ns_([N|Ns], T) :- atom(N), ccl_byte_length(N, L), cpp_mangle_ns_(Ns, R), atomic_list_concat([L, N, R], T).
%% the builtin types' codes (the Itanium mangler above spells a class, a pointer, a reference over them)
cpp_mangle_basic(S, v) :- memberchk(void, S), !.
cpp_mangle_basic(S, 'Dn') :- memberchk(nullptr_t, S), !.        % std::nullptr_t (0.206)
cpp_mangle_basic(S, 'DF16_') :- memberchk('_Float16', S), !.   % THE REST OF THE BUILTIN TYPES (0.136), clang's and gcc's codes: _Float16,
cpp_mangle_basic(S, 'Df') :- memberchk('_Decimal32', S), !.     % the decimal floating types (gcc's; clang has none),
cpp_mangle_basic(S, 'Dd') :- memberchk('_Decimal64', S), !.
cpp_mangle_basic(S, 'De') :- memberchk('_Decimal128', S), !.
cpp_mangle_basic(S, C) :- memberchk(bitint(E), S), !, ccl_bitint_width(E, W), ( memberchk(unsigned, S) -> P = 'DU' ; P = 'DB' ), atomic_list_concat([P, W, '_'], C).   % _BitInt(N): DB<N>_, unsigned DU<N>_
cpp_mangle_basic(S, b) :- ( memberchk(bool, S) ; memberchk('_Bool', S) ), !.
cpp_mangle_basic(S, w) :- memberchk(wchar_t, S), !.
cpp_mangle_basic(S, 'Ds') :- memberchk(char16_t, S), !.
cpp_mangle_basic(S, 'Di') :- memberchk(char32_t, S), !.
cpp_mangle_basic(S, 'Du') :- memberchk(char8_t, S), !.
cpp_mangle_basic(S, C) :- memberchk('__int128', S), !, ( memberchk(unsigned, S) -> C = o ; C = n ).   % GNU's 128-bit integer (0.117): `n' and `o'
cpp_mangle_basic(S, g) :- memberchk('__float128', S), !.   % GNU's quad (1.6.96): `g'
cpp_mangle_basic(S, C) :- memberchk(char, S), !, ( memberchk(signed, S) -> C = a ; memberchk(unsigned, S) -> C = h ; C = c ).
cpp_mangle_basic(S, C) :- memberchk(short, S), !, ( memberchk(unsigned, S) -> C = t ; C = s ).
cpp_mangle_basic(S, C) :- ccl_count(long, S, 2), !, ( memberchk(unsigned, S) -> C = y ; C = x ).
cpp_mangle_basic(S, C) :- memberchk(long, S), !,
    ( memberchk(double, S) -> ( ccl_fopt(ldbl, 128) -> C = g ; C = e ) ; memberchk(unsigned, S) -> C = m ; C = l ).   % `g' for x86's quad of -mlong-double-128 (1.6.214)
cpp_mangle_basic(S, f) :- memberchk(float, S), !.
cpp_mangle_basic(S, d) :- memberchk(double, S), !.
cpp_mangle_basic(S, C) :- ( memberchk(int, S) ; memberchk(signed, S) ; memberchk(unsigned, S) ), !,
    ( memberchk(unsigned, S) -> C = j ; C = i ).
cpp_fn_overloaded(F) :- atom(F), atomic_list_concat([op, _, K], '.', F), atom_number(K, _), !.   % A FREE OPERATOR SET'S NAME, `op.eq.2' exactly (an instance of one, `op.lt.2.c21.char...', is one function under its own name), IS ALWAYS AN OVERLOAD SET: every class's hidden friend `operator==' is `op.eq.2', and the first registered -- __tree_iterator's, alone at that moment -- was declared under the bare name, so once the others arrived the call's `op.eq.2.<keys>' named nothing and `__i == end()' stayed a comparison of two structs
cpp_fn_overloaded(F) :- cpp_uj_keys(F, _), !.   % two using-declarations' functions (1.6.214)
cpp_fn_overloaded(F) :- '$cpp_fn'(F, K1, _, yes, _), '$cpp_fn'(F, K2, _, yes, _), K1 \== K2, !.
cpp_fn_overloaded(F) :- catch('$cpp_friend_set'(F), _, fail), !.   % several classes' hidden friends of one name (1.6.196, cpp_note_friend_sets/1)
cpp_fn_overloaded(F) :- cpp_c_any(F), '$cpp_fn'(F, _, Ps, _, _), \+ cpp_c_keeps(F, Ps, any), !.   % beside a function of C linkage (1.6.196, cpp_c_any/1)
cpp_fn_overloaded(F) :- '$cpp_fn'(F, K, _, yes, O1), cpp_fn_variadic(O1), '$cpp_fn'(F, K, _, yes, O2), \+ cpp_fn_variadic(O2), !.   % one key with the ellipsis and without it (1.6.38, cpp_fn_name_va/5)
cpp_fn_overloaded(F) :- '$cpp_fn'(F, K1, _, yes, _), once(cpp_ita_noted(F, K1, S1)), cpp_ita_noted(F, K2, S2), K1 \== K2, \+ cpp_ita_one(S1, S2), !.   % ... by the program's own declarations (1.6.219): `int h(T1 t) { ... }' beside `int h(double);' was the symbol h, and `int h5(Tm<int> t) { ... }' beside `int h5(int);' that one's symbol
cpp_fn_overloaded(F) :- '$cpp_fn'(F, K1, Ps1, yes, _), '$cpp_fn'(F, K2, Ps2, no, _), K1 \== K2, cpp_params_surely_differ(Ps1, Ps2), !.   % ONE DEFINITION BESIDE A DECLARATION OF OTHER PARAMETERS (0.181, below)
%% (each key that the program's declarations of the name have, noted before the walk; `.z' of an ellipsis off)
cpp_ita_noted(F, K, S) :- ( catch('$cpp_ita'(F, K0, S0), _, fail), S = sym(S0) ; catch('$cpp_ita_late'(F, K0, _, Ps, _, _), _, fail), S = ps(Ps) ), ( atom_concat(K1, '.z', K0) -> K = K1 ; K = K0 ).
cpp_ita_one(sym(S), sym(S)).   % two keys of one symbol are one function, `Box mk(num_t);' and `Box mk(int n) { ... }': its call's words were said twice
cpp_ita_one(ps(Ps), ps(Qs)) :- \+ cpp_params_surely_differ(Ps, Qs).
%% ---- A CLASS'S ABI TAGS (0.236; the Itanium ABI's <abi-tags>, GCC's `abi_tag', as clang spells them) -----------------
%% `B <source-name>' after the class's name, each tag once and sorted (the reader's marker abi_tag(Tags)), the name with its
%% tags one level of the prefix: `1SB2v1', `N2ns1TB2t2E', libc++ 18's views `NSt3__16ranges11single_viewB10llvm18_nuaIiEE'.
%% They were dropped, and the type information named a tagged class as an untagged one
cpp_ita_src(N0, Ts, Src) :- cpp_own_short(N0, N), ccl_byte_length(N, L), findall(B, ( member(T, Ts), ccl_byte_length(T, TL), atomic_list_concat(['B', TL, T], B) ), Bs), atomic_list_concat([L, N|Bs], Src).
cpp_ita_plain(C, Last, Lv) :- ( cpp_abi_tags(C, Ts), Ts \== [] -> Lv = plain(Last, Ts) ; Lv = plain(Last) ).
cpp_abi_tags(C, Ts) :- atom(C), catch('$cpp_abi_tag'(C, Ts0), _, fail), !, Ts = Ts0.
cpp_abi_tags(C, Ts) :- atom(C), catch(ccl_tag(C, Ms), _, fail), is_list(Ms), memberchk(abi_tag(Ts0), Ms), !, Ts = Ts0.
cpp_abi_tags(N, Ts) :- atom(N), catch('$cpp_tmplh'(N, _, class_def, tags(Ts0)), _, fail), !, Ts = Ts0.   % a class template's, for its instances (the light record, 0.241)
cpp_abi_tags(_, []).
%% ---- LOCAL NAMES AND CLOSURES (0.236; Itanium 5.1.6 <local-name>, 5.1.8 <closure-type-name>, as clang 18 spells them) ----
%% A local class, a closure and an unnamed local class are named in their function: `Z <its encoding> E <entity>
%% [<discriminator>]' -- `Z4mainE1L', `ZN1K1fEvEUlvE_', `ZNK1C1mEiE1L', and a second local class of one name in one function
%% `Z3ilfvE1L_0'. The encoding is the function's own: its namespaces and class (`ZN2ns2in2nfEvE', a static one `ZL2sfvE', an
%% `extern "C"' one and `main' their names alone, `Z2cfE'), a constructor `C1', a destructor `D1', a closure's call operator
%% a local name of its own (`ZZ3ilfvENKUlvE_clEvE'), a function template's instance its arguments, its result and its
%% parameters as its pattern writes them (`Z2tfIiET_S0_E', a pack `DpT_', a decltype `DTplfp_Li1EE'). A closure where the
%% ABI asks one name in every unit -- an inline function, a member defined in its class, a template's instance, a closure's
%% call operator -- is `Ul <its parameters> E [n] _', numbered among the closures of those parameters there (`UliE_',
%% `UliE0_'); an unnamed local class there `Ut [n] _'. Elsewhere clang names either `$_N', numbered in its function in the
%% order the walk makes them, one at file scope by the count of all of them before its first name (`3$_3'). The names
%% were this compiler's (`14lambda3_hijdpb', `16L.local_1_hijdpb'), and three closures shared one.
%% The notes, made where the class is made: '$cpp_lname'(Name, Encl, Entity), Entity named(Src, D), ul(Ps, TPs, Sig, K),
%% anon(K), ut(K) or gnum (a closure at file scope, numbered at its first name)
cpp_local_note(_, Name, _) :- catch('$cpp_lname'(Name, _, _), _, fail), !.
cpp_local_note(_, _, _) :- nb_current('$cpp_in_lib', yes), !.   % the library's keep this compiler's names: they move no number of the program's
cpp_local_note(closure(Ps, TPs), Name, Encl) :- Encl \== none, cpp_lstable(Encl), catch(cpp_lsig(Ps, TPs, [], Sig, _), _, fail), !,
    cpp_lcount(Encl-ul(Sig), K), assertz('$cpp_lname'(Name, Encl, ul(Ps, TPs, Sig, K))).
cpp_local_note(closure(Ps, TPs), Name, Encl) :- ( Encl = var(V) -> Key = gv(V) ; Encl = darg(_, _), Key = Encl ), catch(cpp_lsig(Ps, TPs, [], Sig, _), _, fail), !,   % a default member initializer's and a default argument's (1.6.196, cpp_dctx_encl/2)
    cpp_lcount(Key-ul(Sig), K), assertz('$cpp_lname'(Name, Encl, ul(Ps, TPs, Sig, K))).
cpp_local_note(closure(Ps, TPs), Name, none) :- nb_current('$cpp_gvar_now', gv(V, Sto)), cpp_sto_word(Sto, inline), catch(cpp_lsig(Ps, TPs, [], Sig, _), _, fail), !,   % an inline variable's: `N3lamMUliE_E'
    cpp_lcount(gv(V)-ul(Sig), K), assertz('$cpp_lname'(Name, var(V), ul(Ps, TPs, Sig, K))).
cpp_local_note(closure(_, _), Name, none) :- !, ( nb_current('$cpp_gvar_now', gv(V, _)) -> W = var(V) ; W = none ), assertz('$cpp_lname'(Name, none, gnum(W))).   % any other at file scope, in its variable's namespaces: `N2ns3$_4E'
cpp_local_note(closure(_, _), Name, Encl) :- !, cpp_lcount(Encl-anon, K0), cpp_lcount(total, _), cpp_lorder_of(Encl, K0, K), assertz('$cpp_lname'(Name, Encl, anon(K))).
cpp_local_note(named(Src), Name, Encl) :- !, cpp_lcount(Encl-named(Src), D), assertz('$cpp_lname'(Name, Encl, named(Src, D))).
cpp_local_note(anon, Name, Encl) :- Encl \== none, cpp_lstable(Encl), !, cpp_lcount(Encl-ut, K), assertz('$cpp_lname'(Name, Encl, ut(K))).
cpp_local_note(anon, Name, Encl) :- cpp_lcount(Encl-anon, K0), cpp_lcount(total, _), cpp_lorder_of(Encl, K0, K), assertz('$cpp_lname'(Name, Encl, anon(K))).
cpp_lcount(Key0, K) :- cpp_lcount_key(Key0, Key), ( retract('$cpp_lcount'(Key, K0)) -> K = K0 ; K = 0 ), K1 is K + 1, assertz('$cpp_lcount'(Key, K1)).
cpp_lcount_key(F-X, C-X) :- !, cpp_lctx(F, C).
cpp_lcount_key(K, K).
%% a closure's call operator is its closure's, whichever walk describes it: the walk that deduces its result, or its body's
cpp_lctx(fsig(member, C, operator('()'), _, _, _, _, TA), K) :- atom(C), catch('$cpp_pf_closure'(C, _, _), _, fail), !, ( TA = ta(_, B) -> K = cl(C, B) ; K = cl(C) ).
cpp_lctx(F, F).
%% THE CLOSURES OF A FUNCTION OF ONE UNIT ARE NUMBERED AS CLANG NAMES THEM (1.6.196): `$_N' is given where clang's code generation
%% first writes the closure's name -- a call of it, `typeid' of it, an instance over it, its conversion --, not where it stands:
%% `auto a = [] { ... }; auto b = [] { ... }; b(); a();' has b `$_0'. The numbers were the walk's, so `typeid(a).name()' of two lambdas
%% used in the other order was the other's. The body is walked before the desugaring in the order in which the code is generated
%% -- the callee's name before its arguments, a constructor's after them, the right side of an assignment first, a `for's step
%% after its body --, each variable that holds a closure known by its declaration; those that the body names nowhere follow by
%% the bodies of the named ones, then as they stand. A lambda is known by its place, at(Line, I), and one that the body does
%% not show and an unnamed class take the numbers after them (cpp_lorder_of/3)
cpp_lorder(Sig, Body) :- nb_getval('$cpp_in_lib', no), \+ cpp_lstable(Sig), findall(At, cpp_lo_lambda(Body, At, _, _), Ats0), Ats0 = [_, _|_], sort(Ats0, S0), length(Ats0, N), length(S0, N), !,
    cpp_lctx(Sig, Key), nb_setval('$cpp_lo', []), nb_setval('$cpp_lo_env', []), nb_setval('$cpp_lo_all', []), ( Sig = fsig(_, _, _, R, _, _, _, _), nonvar(R), cpp_lo_auto(R) -> nb_setval('$cpp_lo_ret', auto) ; nb_setval('$cpp_lo_ret', no) ),
    cpp_lo(Body), cpp_lo_bodies(Body, []), nb_getval('$cpp_lo', T0), reverse(T0, T1), findall(A, ( member(A, Ats0), \+ memberchk(A, T1) ), T2), append(T1, T2, Ts),
    retractall('$cpp_lperm'(Key, _, _)), assertz('$cpp_lperm'(Key, N, Ts)).
cpp_lorder(_, _).
cpp_lorder_of(Encl, K0, K) :- cpp_lctx(Encl, Key), catch('$cpp_lperm'(Key, N, Ts), _, fail), !, ( nb_current('$cpp_lambda_at', At), At \== none, nth0(I, Ts, At) -> K = I ; K is N + K0 ).
cpp_lorder_of(_, K, K).
%% the lambdas of a body, those in a lambda's body left out, which are its call operator's
cpp_lo_lambda(T, At, Caps, B) :- compound(T), T \= str(_), ( T = lambda(Caps0, _, _, B0) -> ( is_list(Caps0), member(At0, Caps0), At0 = at(_, _), At = At0, Caps = Caps0, B = B0 ; is_list(Caps0), member(cap(init, _, E), Caps0), cpp_lo_lambda(E, At, Caps, B) ) ; T =.. [_|As], member(A, As), cpp_lo_lambda(A, At, Caps, B) ).
%% ... and the bodies of the named ones, in the order that they were named, for what the function itself does not name
cpp_lo_bodies(Body, Done) :- nb_getval('$cpp_lo', T0), reverse(T0, T1), member(At, T1), \+ memberchk(At, Done), !,
    ( cpp_lo_lambda(Body, At, _, B) -> nb_getval('$cpp_lo_all', E), nb_setval('$cpp_lo_env', E), nb_setval('$cpp_lo_ret', auto), cpp_lo(B) ; true ), cpp_lo_bodies(Body, [At|Done]).
cpp_lo_bodies(_, _).
cpp_lo(T) :- \+ compound(T), !.
cpp_lo(T) :- cpp_lo_leaf(T), !.
cpp_lo(lambda(Caps, _, _, _)) :- !, ( is_list(Caps) -> forall(member(cap(init, _, E), Caps), cpp_lo(E)) ; true ).
cpp_lo(block(Is)) :- !, nb_getval('$cpp_lo_env', E), cpp_lo_list(Is), nb_setval('$cpp_lo_env', E).
cpp_lo(declaration(_, _, _, Vs)) :- !, forall(member(V, Vs), cpp_lo_var(V)).
cpp_lo(for(_, I, C, S, B)) :- !, nb_getval('$cpp_lo_env', E), cpp_lo(I), cpp_lo(C), cpp_lo(B), cpp_lo(S), nb_setval('$cpp_lo_env', E).
cpp_lo(return(_, E)) :- !, ( nb_getval('$cpp_lo_ret', no) -> cpp_lo_conv(E) ; true ), cpp_lo(E).
cpp_lo(typeid(E)) :- !, ( E = type(base(_, [decltype(E1)])) -> true ; E1 = E ), cpp_lo_conv(E1), cpp_lo(E1).
cpp_lo(call(F, As)) :- !, ( F = member(O, _) -> cpp_lo(O), cpp_lo_conv(O) ; cpp_lo(F), cpp_lo_conv(F) ), forall(member(A, As), cpp_lo_conv(A)), cpp_lo_list(As).
cpp_lo(new(_, As)) :- !, cpp_lo_made(As).
cpp_lo(assign(_, L, R)) :- !, cpp_lo_conv(R), cpp_lo(R), cpp_lo(L).
cpp_lo(cast(_, E)) :- !, cpp_lo_conv(E), cpp_lo(E).
cpp_lo(ccast(_, _, E)) :- !, cpp_lo_conv(E), cpp_lo(E).
cpp_lo(pos(E)) :- !, cpp_lo_conv(E), cpp_lo(E).
cpp_lo(T) :- T =.. [_|As], cpp_lo_list(As).
cpp_lo_list([]) :- !.
cpp_lo_list([A|As]) :- !, cpp_lo(A), cpp_lo_list(As).
cpp_lo_list(_).
%% operands that are not evaluated, and what holds no expression
cpp_lo_leaf(str(_)). cpp_lo_leaf(id(_)). cpp_lo_leaf(int(_)). cpp_lo_leaf(sizeof(_)). cpp_lo_leaf(alignof(_)). cpp_lo_leaf(noexcept(_)). cpp_lo_leaf(base(_, _)).
%% a variable: an `auto' one holds the closure that it is made of, any other is made by a constructor or a conversion over it
cpp_lo_var(var(N, T, I)) :- !, ( cpp_lo_auto(T), cpp_lo_value(I, At) -> cpp_lo(I), cpp_lo_bind(N, At) ; cpp_lo_made([I]), cpp_lo_bind(N, none) ).
cpp_lo_var(V) :- cpp_lo(V).
cpp_lo_bind(N, At) :- nb_getval('$cpp_lo_env', E), nb_setval('$cpp_lo_env', [N-At|E]), nb_getval('$cpp_lo_all', E1), ( memberchk(N-_, E1) -> true ; nb_setval('$cpp_lo_all', [N-At|E1]) ).
%% a constructor's arguments, then its name
cpp_lo_made([I]) :- ( I = ctor(Es) ; I = init(Is), findall(E, ( member(X, Is), ( X = item(_, E) -> true ; E = X ) ), Es) ), is_list(Es), !, cpp_lo_list(Es), forall(member(E, Es), cpp_lo_conv(E)).
cpp_lo_made(Es) :- cpp_lo_list(Es), ( is_list(Es) -> forall(member(E, Es), cpp_lo_conv(E)) ; true ).
cpp_lo_auto(T) :- ck_sub_term(X, T), X == auto, !.
%% the closure that an expression is or points to; it is named here
cpp_lo_conv(E) :- ( cpp_lo_value(E, At), At \== none -> nb_getval('$cpp_lo', Ts), ( memberchk(At, Ts) -> true ; nb_setval('$cpp_lo', [At|Ts]) ) ; true ).
cpp_lo_value(lambda(Caps, _, _, _), At) :- !, is_list(Caps), member(At0, Caps), At0 = at(_, _), !, At = At0.
cpp_lo_value(id(N), At) :- !, nb_getval('$cpp_lo_env', E), memberchk(N-At0, E), At0 \== none, At = At0.
cpp_lo_value(addr(E), At) :- !, cpp_lo_value(E, At).
cpp_lo_value(deref(E), At) :- !, cpp_lo_value(E, At).
%% a function whose definition other units may hold, so its closures are named alike in each (Itanium 5.1.8)
cpp_lstable(fsig(free, _, _, _, _, _, Qs, TA)) :- !, ( TA \== none -> true ; memberchk(inline, Qs) ).
cpp_lstable(fsig(member, C, _, _, _, _, Qs, TA)) :- !,
    ( TA \== none -> true ; atom(C), catch('$cpp_pf_closure'(C, _, _), _, fail) -> true ; atom(C), catch('$cpp_lname'(C, _, _), _, fail) -> true ; atom(C), catch('$cpp_inst'(C, _), _, fail) -> true ; \+ memberchk(out_of_line, Qs) ).
cpp_lstable(fsig(K, _, _, _, _, _, Qs, _)) :- memberchk(K, [ctor, dtor]), \+ memberchk(out_of_line, Qs).
%% A LOCAL CLASS AND A CLOSURE THAT ANOTHER UNIT MAY HOLD TOO (1.6.196; [basic.link]/8, [basic.def.odr]/15): one of an inline function, of
%% a member defined in its class, of a template's instance, of an inline variable, of a default member initializer or of a default
%% argument in a class -- and one in such a one's own body, up to the outermost: a closure in a closure of a `static' function is that
%% unit's own, whatever name the ABI's numbering gives it. The ABI's names (cpp_lstable/1) ask the nearest function alone, and two
%% units' `static int late() { return [] { return [] { return 1; }(); }(); }' of two bodies shared the inner closure's one
cpp_lodr(C) :- catch('$cpp_lname'(C, Encl, _), _, fail), Encl \== none,
    ( Encl = var(smem(K, _)) -> cpp_lodr_class(K) ; Encl = var(_) -> true ; Encl = darg(F, _) -> cpp_lodr_fn(F) ; cpp_lodr_fn(Encl) ).
cpp_lodr_fn(fsig(free, _, _, _, _, _, Qs, TA)) :- !, \+ memberchk(static, Qs), ( TA \== none -> true ; memberchk(inline, Qs) ).
cpp_lodr_fn(fsig(_, C, _, _, _, _, Qs, TA)) :- cpp_lodr_class(C),
    ( TA \== none -> true ; atom(C), ( catch('$cpp_lname'(C, _, _), _, fail) ; catch('$cpp_inst'(C, _), _, fail) ) -> true ; \+ memberchk(out_of_line, Qs) ).
cpp_lodr_class(C) :- ( atom(C), catch('$cpp_lname'(C, _, _), _, fail) -> cpp_lodr(C) ; true ).
%% ... and its name in a symbol noted where it is none: an instance over it is its unit's own (ir_sym_unit_own/1)
cpp_lown_note(C, T) :- ( cpp_lodr(C) -> true ; catch('$cpp_ita_lref'(T), _, fail) -> true ; assertz('$cpp_ita_lref'(T)) ).
%% the name of a local type, for its type information and wherever the mangler meets it
cpp_local_type_name(C, N) :- atom(C), catch('$cpp_lname'(C, _, _), _, fail), once(cpp_local_name(C, [], N, _)),
    ( \+ cpp_lodr(C), \+ catch('$cpp_nolink'(N), _, fail) -> assertz('$cpp_nolink'(N)) ; true ).   % a local class of no linkage: its type information internal (ir_rtti_link/2)
cpp_local_name(C, Subs0, Text, Subs) :- '$cpp_lname'(C, Encl, Ent),
    (   Encl == none -> cpp_lent(C, Ent, Subs0, Text, Subs)
    ;   Encl = var(V) -> cpp_lvar_prefix(V, Subs0, PT, Subs1), cpp_lent(C, Ent, Subs1, NT, Subs), atomic_list_concat(['N', PT, NT, 'E'], Text)   % an inline variable's: its data member prefix, `3lamM'
    ;   cpp_lencl(Encl, Subs0, ET, Subs1), cpp_lent(C, Ent, Subs1, NT, Subs), atom_concat(ET, NT, Text) ).
%% ... and its key among the substitutions: the name with no `N ... E' about it, as its members' nested names note it
cpp_local_canon(C, C0) :- '$cpp_lname'(C, Encl, Ent), cpp_lent_in(C, Encl, Ent, [], Pre, NT, _), atom_concat(Pre, NT, C0).
%% the entity: a name and its discriminator, a closure, an unnamed class
cpp_lent(_, named(Src, D), Subs, Text, Subs) :- !, ccl_byte_length(Src, L), cpp_ldisc(D, DT), atomic_list_concat([L, Src, DT], Text).
cpp_lent(_, ul(Ps, TPs, _, K), Subs0, Text, Subs) :- !, cpp_lsig(Ps, TPs, Subs0, Sig, Subs), cpp_lnum(K, KT), atomic_list_concat(['Ul', Sig, 'E', KT, '_'], Text).
cpp_lent(_, ut(K), Subs, Text, Subs) :- !, cpp_lnum(K, KT), atomic_list_concat(['Ut', KT, '_'], Text).
cpp_lent(_, anon(K), Subs, Text, Subs) :- !, cpp_lanon(K, Text).
cpp_lent(C, gnum(W), Subs0, Text, Subs) :- cpp_lgnum(C, W, Subs0, P, T0, Subs), ( P == '' -> Text = T0 ; atomic_list_concat(['N', P, T0, 'E'], Text) ).
cpp_lgnum(C, W, Subs0, P, T, Subs) :- ( '$cpp_lgid'(C, K) -> true ; cpp_lcount(total, K), assertz('$cpp_lgid'(C, K)) ), cpp_lanon(K, T),
    ( W = var(V), cpp_lenc_path(V, Path, _), Path \== [] -> cpp_ita_ns(Path, '', '', Subs0, _, P, Subs) ; P = '', Subs = Subs0 ).
%% <data-member-prefix>: the variable's namespaces, its name, `M' -- one candidate
cpp_lvar_prefix(smem(C, N), Subs0, Text, Subs) :- !, cpp_class_scope(C, Path, Chain), cpp_ita_prefix(Path, Chain, Subs0, PT, Subs1),   % a static data member's: its class, its name, `1K2siM'
    ccl_byte_length(N, L), atomic_list_concat([L, N, 'M'], Src), atom_concat(PT, Src, Text), cpp_ita_note(Text, Subs1, Subs).
cpp_lvar_prefix(V, Subs0, Text, Subs) :- cpp_lenc_path(V, Path, S), ccl_byte_length(S, L), atomic_list_concat([L, S, 'M'], Src),
    cpp_ita_ns(Path, '', '', Subs0, C0, T0, Subs1), atom_concat(C0, Src, C1), cpp_ita_level(C1, T0, '', Src, Subs1, Text, Subs).
cpp_lanon(K, Text) :- atomic_list_concat(['$_', K], S), ccl_byte_length(S, L), atomic_list_concat([L, S], Text).
cpp_lnum(0, '') :- !.
cpp_lnum(K, T) :- K1 is K - 1, atom_number(T, K1).
cpp_ldisc(0, '') :- !.
cpp_ldisc(D, T) :- D1 is D - 1, ( D1 < 10 -> atomic_list_concat(['_', D1], T) ; atomic_list_concat(['__', D1, '_'], T) ).
%% a closure's <lambda-sig>: its explicit template parameters declared (`Ty', `Tn <type>', `Tp' before a pack), then its
%% parameters' types, an `auto' the template parameter it invents (`T_', the explicit ones first), `v' for none
cpp_lsig(Ps, TPs, Subs0, Text, Subs) :-
    cpp_lsig_decls(TPs, 0, N, Subs0, DT, Subs1, Refs),
    ( nb_current('$cpp_ita_tps', Old) -> true ; Old = [] ), nb_setval('$cpp_ita_tps', Refs),
    (   catch(cpp_lsig_params(Ps, N, Subs1, PT, Subs), E, ( nb_setval('$cpp_ita_tps', Old), throw(E) )) -> nb_setval('$cpp_ita_tps', Old)
    ;   nb_setval('$cpp_ita_tps', Old), fail ),
    atom_concat(DT, PT, Text).
cpp_lsig_decls([], N, N, Subs, '', Subs, []).
cpp_lsig_decls([tparam(K, P, _)|TPs], I, N, Subs0, Text, Subs, [P-Code|Rs]) :- !, cpp_ita_tp_code(I, Code), I1 is I + 1,
    cpp_lsig_decl(K, Subs0, D, Subs1), cpp_lsig_decls(TPs, I1, N, Subs1, T2, Subs, Rs), atom_concat(D, T2, Text).
cpp_lsig_decls([_|TPs], I, N, Subs0, Text, Subs, Rs) :- cpp_lsig_decls(TPs, I, N, Subs0, Text, Subs, Rs).
cpp_lsig_decl(type, Subs, 'Ty', Subs) :- !.
cpp_lsig_decl(pack, Subs, 'TpTy', Subs) :- !.
cpp_lsig_decl(vpack(VT), Subs0, D, Subs) :- !, cpp_ita_type(VT, Subs0, _, T, Subs), atom_concat('TpTn', T, D).
cpp_lsig_decl(VT, Subs0, D, Subs) :- VT \== template, cpp_ita_type(VT, Subs0, _, T, Subs), atom_concat('Tn', T, D).
cpp_lsig_params([], _, Subs, v, Subs) :- !.
cpp_lsig_params(Ps, N, Subs0, Text, Subs) :- cpp_lsig_ps(Ps, N, Subs0, Text, Subs).
cpp_lsig_ps([], _, Subs, '', Subs).
cpp_lsig_ps([P|Ps], I0, Subs0, Text, Subs) :- ( P = param(T, _) ; P = param(T, _, _) ), !,
    cpp_lsig_type(T, I0, I1, Subs0, _, T1, Subs1), cpp_lsig_ps(Ps, I1, Subs1, T2, Subs), atom_concat(T1, T2, Text).
cpp_lsig_ps([_|Ps], I, Subs0, Text, Subs) :- cpp_lsig_ps(Ps, I, Subs0, Text, Subs).
%% a parameter's type with its `auto's: each the next invented parameter, `T_' noted as a candidate where first met
cpp_lsig_type(base(Q, [auto]), I0, I, Subs0, Canon, Text, Subs) :- !, I is I0 + 1, cpp_ita_tp_code(I0, Code), cpp_ita_tp_use(Code, Subs0, T0, Subs1),
    ( cpp_ita_cv(Q, CV), CV \== '' -> atom_concat(CV, Code, Canon), cpp_ita_wrap_cv(CV, Canon, T0, Subs1, Text, Subs) ; Canon = Code, Text = T0, Subs = Subs1 ).
cpp_lsig_type(pack(T), I0, I, Subs0, Canon, Text, Subs) :- !, cpp_lsig_type(T, I0, I, Subs0, C0, T0, Subs1), atom_concat('Dp', C0, Canon), atom_concat('Dp', T0, Text0), cpp_ita_whole(Canon, Text0, Subs1, Text, Subs).
cpp_lsig_type(ptr(Q, T), I0, I, Subs0, Canon, Text, Subs) :- cpp_has_auto(T), !, cpp_lsig_type(T, I0, I, Subs0, C0, T0, Subs1), atom_concat('P', C0, C1), cpp_ita_wrap(C1, T0, Subs1, T1, Subs2),
    ( cpp_ita_cv(Q, CV), CV \== '' -> atom_concat(CV, C1, Canon), cpp_ita_wrap_cv(CV, Canon, T1, Subs2, Text, Subs) ; Canon = C1, Text = T1, Subs = Subs2 ).
cpp_lsig_type(ref(_, T), I0, I, Subs0, Canon, Text, Subs) :- cpp_has_auto(T), !, cpp_lsig_type(T, I0, I, Subs0, C0, T0, Subs1), atom_concat('R', C0, Canon), cpp_ita_wrap(Canon, T0, Subs1, Text, Subs).
cpp_lsig_type(rref(_, T), I0, I, Subs0, Canon, Text, Subs) :- cpp_has_auto(T), !, cpp_lsig_type(T, I0, I, Subs0, C0, T0, Subs1), atom_concat('O', C0, Canon), cpp_ita_wrap(Canon, T0, Subs1, Text, Subs).
cpp_lsig_type(T0, I, I, Subs0, Canon, Text, Subs) :- cpp_ita_param_type(T0, T), cpp_ita_type(T, Subs0, Canon, Text, Subs).
%% THE ENCODING OF THE FUNCTION a local entity is named in
cpp_lenc(fsig(free, _, N, Ret, Ps, V, Qs, TA), Subs0, Text, Subs) :- !, cpp_lenc_free(N, Ret, Ps, V, Qs, TA, Subs0, Text, Subs).
cpp_lenc(fsig(member, C, _, _, Ps, V, Qs, none), Subs0, Text, Subs) :- atom(C), catch('$cpp_pf_closure'(C, _, WPs), _, fail), !,   % a closure's call operator: a member of the closure, its parameters as written
    ( memberchk(const, Qs) -> K = 'K' ; K = '' ), ( WPs == none -> Ps1 = Ps ; Ps1 = WPs ),
    cpp_lenc_member(C, K, text(cl), Ps1, V, Subs0, Text, Subs).
cpp_lenc(fsig(member, C, M, _, Ps, V, Qs, none), Subs0, Text, Subs) :- !,
    ( memberchk(const, Qs), \+ memberchk(static, Qs) -> K0 = 'K' ; K0 = '' ), ( memberchk(volatile, Qs) -> V0 = 'V' ; V0 = '' ), atom_concat(V0, K0, K),
    cpp_lenc_member(C, K, M, Ps, V, Subs0, Text, Subs).
cpp_lenc(fsig(member, C, M, Ret0, Ps, V, Qs, ta(TPs, B)), Subs0, Text, Subs) :- atom(C), catch('$cpp_lname'(C, _, _), _, fail), !,   % a generic lambda's, a local class's member template's (1.6.196)
    cpp_ita_tparams(TPs, 0, Refs), cpp_ita_bound_args(TPs, B, Args), ( memberchk(trailing(TT), Qs) -> Ret = TT ; Ret = Ret0 ),
    cpp_lenc_with_pattern(Refs, Ps, cpp_ita_local_inst_(C, M, Qs, TPs, Args, Ret, Ps, V, Subs0, Text, Subs)).
cpp_lenc(fsig(member, C, M, Ret, Ps, V, Qs, ta(TPs, B)), Subs0, Text, Subs) :- atom(C), atom(M), \+ catch('$cpp_pf_closure'(C, _, _), _, fail), !,   % a member template's instance: `ZN1E2mtIdEEvT_E'
    ( memberchk(const, Qs), \+ memberchk(static, Qs) -> K = 'K' ; K = '' ), cpp_ita_tparams(TPs, 0, Refs), cpp_ita_bound_args(TPs, B, Args),
    cpp_lenc_with_pattern(Refs, Ps, cpp_lenc_minst(C, K, M, TPs, Args, Ret, Ps, V, Subs0, Text, Subs)).
cpp_lenc(fsig(ctor, C, _, _, Ps, V, _, _), Subs0, Text, Subs) :- !, cpp_lenc_member(C, '', text('C1'), Ps, V, Subs0, Text, Subs).
cpp_lenc(fsig(dtor, C, _, _, _, _, _, _), Subs0, Text, Subs) :- cpp_lenc_member(C, '', text('D1'), [], false, Subs0, Text, Subs).
%% a member: `N [K] <its class> <its name> E <parameters>', a member of a local class `Z <encoding> E N ... E' -- the
%% local class's own name inside the nested name
cpp_lenc_member(C, K, M, Ps, V, Subs0, Text, Subs) :- catch('$cpp_lname'(C, Encl, Ent), _, fail), !,
    cpp_lent_in(C, Encl, Ent, Subs0, Pre, CT, Subs3), cpp_lenc_mtext(M, Ps, Subs3, MT, Subs4),
    cpp_lenc_params(C, Ps, V, Subs4, PT, Subs), atomic_list_concat([Pre, 'N', K, CT, MT, 'E', PT], Text).
cpp_lenc_member(C, K, M, Ps, V, Subs0, Text, Subs) :- cpp_class_scope(C, Path, Chain), cpp_ita_prefix(Path, Chain, Subs0, PText, Subs1),
    cpp_lenc_mtext(M, Ps, Subs1, MT, Subs2), cpp_lenc_params(C, Ps, V, Subs2, PT, Subs), atomic_list_concat(['N', K, PText, MT, 'E', PT], Text).
%% a member's own name: an operator's code, a conversion function's `cv <type>', a constructor's `C1'
cpp_lenc_mtext(text(T), _, Subs, T, Subs) :- !.
cpp_lenc_mtext(operator(conv(T)), _, Subs0, Text, Subs) :- !, cpp_ita_type(T, Subs0, _, TT, Subs), atom_concat(cv, TT, Text).
cpp_lenc_mtext(M, Ps, Subs, Text, Subs) :- cpp_ita_member_text(M, Ps, Text).
cpp_lenc_params(C, Ps, V, Subs0, Text, Subs) :- ( atom(C), catch(cpp_in_class(C, cpp_plain_params(Ps, Ps1)), _, fail) -> true ; Ps1 = Ps ), cpp_ita_fparams(Ps1, V, Subs0, _, Text, Subs).
%% a free function: its C name alone where it has C's linkage (and `main'), else its namespaces, `L' for internal linkage,
%% its parameters; a template's instance its arguments, its result and its parameters in its pattern's words
cpp_lenc_free(N, _, _, _, Qs, none, Subs, Text, Subs) :- atom(N), ( memberchk(c_link, Qs) ; N == main ), !, cpp_last_segment(N, S), ccl_byte_length(S, L), atomic_list_concat([L, S], Text).
cpp_lenc_free(N, _, Ps, V, Qs, none, Subs0, Text, Subs) :- !, cpp_lenc_fname(N, Ps, Qs, Subs0, NT, Subs1),
    ( catch(cpp_resolved_params(Ps, Ps1), _, fail) -> true ; Ps1 = Ps ), cpp_ita_fparams(Ps1, V, Subs1, _, PT, Subs), atom_concat(NT, PT, Text).
cpp_lenc_free(N, Ret, Ps, V, _, ta(TPs, B), Subs0, Text, Subs) :- atom(N),
    cpp_ita_tparams(TPs, 0, Refs), cpp_ita_bound_args(TPs, B, Args),
    cpp_lenc_with_pattern(Refs, Ps, cpp_lenc_inst(N, TPs, Args, Ret, Ps, V, Subs0, Text, Subs)).   % the pattern's words: its parameters named `fp_' in an expression
cpp_lenc_minst(C, K, M, TPs, Args, Ret, Ps, V, Subs0, Text, Subs) :- cpp_class_scope(C, Path, Chain),
    cpp_ita_ns(Path, '', '', Subs0, C0, T0, Subs1), cpp_ita_chain(Chain, C0, T0, Subs1, C1, T1, Subs2),
    ccl_byte_length(M, L), atomic_list_concat([L, M], Src), atom_concat(C1, Src, C2), cpp_ita_level(C2, T1, '', Src, Subs2, T2, Subs3),   % the template-prefix, a candidate
    cpp_ita_fn_targs(TPs, Args, Subs3, AT, Subs4), cpp_ita_type(Ret, Subs4, _, RT, Subs5), cpp_ita_fparams(Ps, V, Subs5, _, PT, Subs),
    atomic_list_concat(['N', K, T2, 'I', AT, 'E', 'E', RT, PT], Text).
%% a goal in a pattern's words: its template parameters `T_' ..., its function parameters `fp_' ...
cpp_lenc_with_pattern(Refs, Ps, Goal) :- ( nb_current('$cpp_ita_tps', Old) -> true ; Old = [] ), nb_setval('$cpp_ita_tps', Refs), nb_setval('$cpp_ita_fps', fps(Ps)),
    (   catch(Goal, E, ( nb_setval('$cpp_ita_tps', Old), nb_setval('$cpp_ita_fps', none), throw(E) )) -> nb_setval('$cpp_ita_tps', Old), nb_setval('$cpp_ita_fps', none)
    ;   nb_setval('$cpp_ita_tps', Old), nb_setval('$cpp_ita_fps', none), fail ).
cpp_lenc_inst(N, TPs, Args, Ret, Ps, V, Subs0, Text, Subs) :-
    cpp_lenc_path(N, Path, S), ccl_byte_length(S, L), atomic_list_concat([L, S], Src),
    (   Path == [] -> cpp_ita_note(Src, Subs0, Subs1), T0 = Src                                   % an unscoped template name, a candidate
    ;   cpp_ita_ns(Path, '', '', Subs0, C0, T00, Subs00), atom_concat(C0, Src, C1), cpp_ita_level(C1, T00, '', Src, Subs00, T01, Subs1), atomic_list_concat(['N', T01], T0) ),
    cpp_ita_fn_targs(TPs, Args, Subs1, AT, Subs2),
    ( Path == [] -> atomic_list_concat([T0, 'I', AT, 'E'], NT) ; atomic_list_concat([T0, 'I', AT, 'EE'], NT) ),
    cpp_ita_type(Ret, Subs2, _, RT, Subs3), cpp_ita_fparams(Ps, V, Subs3, _, PT, Subs), atomic_list_concat([NT, RT, PT], Text).
cpp_lenc_fname(operator(Op), Ps, _, Subs, T, Subs) :- !, ( Ps = [_], cpp_ita_unary(Op, T0) -> T = T0 ; cpp_ita_op(Op, T) ).
cpp_lenc_fname(N, _, Qs, Subs0, T, Subs) :- cpp_lenc_path(N, Path, S), ccl_byte_length(S, L), ( memberchk(static, Qs) -> Lk = 'L' ; Lk = '' ), atomic_list_concat([Lk, L, S], Src),
    ( Path == [] -> T = Src, Subs = Subs0 ; cpp_ita_ns(Path, '', '', Subs0, _, T0, Subs), atomic_list_concat(['N', T0, Src, 'E'], T) ).
cpp_lenc_path(N, Path, S) :- atom(N), atomic_list_concat(Segs, '.', N), ccl_last(Segs, S), ( catch('$cpp_own_ns_full'(N, P0), _, fail) -> Path = P0 ; cpp_pf_ns_path(N, Segs, S, fn, Path) ).   % an inline namespace in it too
%% the marks of a free function's description for its local names: inline, static, C's linkage
cpp_fsig_marks(Sto, N, Ms) :- findall(W, ( member(W, [inline, static]), ( cpp_sto_word(Sto, W) -> true ; W == inline, cpp_cx_fn(N) ) ), Ms0), ( atom(N), cpp_c_name(N) -> Ms = [c_link|Ms0] ; Ms = Ms0 ).
cpp_sto_word(W, W) :- !.
cpp_sto_word(T, W) :- compound(T), T =.. [_|As], member(A, As), cpp_sto_word(A, W), !.
%% a function declared `constexpr' is inline ([dcl.constexpr]/1; 1.6.156): the reader takes the word off and keeps the name, asked of one
%% definition of it alone; its closures are `UlvE_' (1.6.196), as an inline function's
cpp_cx_fn(N) :- atom(N), catch(ccl_set_has('$ccl_cxfns', N), _, fail), \+ cpp_fn_overloaded(N).
%% where the description of a closure's call operator leads: the function the outermost closure is made in
cpp_fsig_root(fsig(member, C, _, _, _, _, _, none), F) :- atom(C), catch('$cpp_pf_closure'(C, E, _), _, fail), E \== none, !, cpp_fsig_root(E, F).   % a generic lambda's instance is a function of its own (1.6.196; [temp.inst]): a closure and a local class of `[](auto x) { ... }' were one over int and over double
cpp_fsig_root(F, F).
%% ---- AN EXPRESSION IN A PATTERN'S WORDS (0.236; Itanium 5.1.5.4 and 5.1.6 <expression>, as clang spells them) ---------
%% Where a function template's encoding names its pattern -- a local entity of its instance -- a `decltype(e)' result is `DT
%% <expression> E' and a template argument that is an expression `X <expression> E': an operator its code before its operands
%% (`plfp_Li1E'), the function's parameter `fp_', `fp0_' ..., a value template parameter `T_' (no candidate in an
%% expression), a literal `Li1E', a call `cl <callee> <arguments> E', `sizeof' `st <type>' or `sz <expression>', a name the
%% pattern leaves unresolved its source name. Any other form is spelled by no clause, and the local name keeps this
%% compiler's name.
cpp_ita_dependent :- nb_current('$cpp_ita_fps', fps(_)).
cpp_ita_dep_args(Args) :- member(A, Args), cpp_ita_dep_arg(A), !.
cpp_ita_dep_arg(A) :- \+ cpp_is_type(A), \+ ( cpp_ita_literal(A, _, V), integer(V) ), A \= bool(_), !.
cpp_ita_dep_arg(A) :- cpp_ita_names_tparam(A).
cpp_ita_names_tparam(typedef(N)) :- atom(N), cpp_ita_tparam(N, _), !.
cpp_ita_names_tparam(typedef(X)) :- compound(X), !, cpp_ita_names_tparam(X).   % `V<V<T>>' (1.6.196)
cpp_ita_names_tparam(id(N)) :- atom(N), cpp_ita_tparam(N, _), !.   % an array's bound, and the class of a pointer to member (1.6.196)
cpp_ita_names_tparam(memptr(C, _, _)) :- atom(C), cpp_ita_tparam(C, _), !.
cpp_ita_names_tparam(T) :- compound(T), T \= typedef(_), T =.. [_|As], member(A, As), cpp_ita_names_tparam(A), !.
%% a template-id over the pattern's words: its name a candidate, then the template-id; each argument a type, a literal, or `X
%% <expression> E'
cpp_ita_dep_tmpl(N, Args, Subs0, Canon, Text, Subs) :- cpp_ita_dep_chain(N, Args, Subs0, Path, Canon, T2, Subs2),   % ... the key the chain's own, as a class's is (1.6.214): `n::Q<T>' the type and the prefix of `n::Q<T>::in' are one entity
    ( Path == [] -> Text0 = T2 ; atomic_list_concat(['N', T2, 'E'], Text0) ), cpp_ita_whole(Canon, Text0, Subs2, Text, Subs).
cpp_ita_dep_chain(N, Args, Subs0, Path, C2, T2, Subs) :- ( cpp_hdr_ns(N, Path) -> Path = [_|_], L0 = N, ( cpp_abi_tags(N, Tgs) -> Tgs == [] ; true ) ; cpp_prog_scope(N, Path), cpp_last_segment(N, L0) ), ccl_byte_length(L0, K), atomic_list_concat([K, L0], Src),
    (   Path == [] -> C1 = Src, ( cpp_ita_sub(Src, Subs0, Code) -> T1 = Code, Subs1 = Subs0 ; T1 = Src, cpp_ita_note(Src, Subs0, Subs1) )   % the template's name a second time is its substitution (1.6.171): `Arr<T, N> *, Arr<T, 2> &' is `P3ArrIT_XT0_EERS0_IS1_Li2EE'
    ;   cpp_ita_ns(Path, '', '', Subs0, C0, T0, Subs00), atom_concat(C0, Src, C1), cpp_ita_level(C1, T0, '', Src, Subs00, T1, Subs1) ),
    cpp_ita_dep_packed(N, Args, Args1), cpp_ita_dep_targs(Args1, Subs1, AC, AT, Subs), atomic_list_concat([C1, 'I', AC, 'E'], C2), atomic_list_concat([T1, 'I', AT, 'E'], T2).
%% ... AND WHAT ITS PACK TAKES IS ONE ARGUMENT HERE TOO (1.6.214; cpp_ita_packed/3): `template <class... T> int f(Tup<T...>)' is `_Z1fIJicEEi3TupIJDpT_EE' where it
%% was `3TupIDpT_E', so clang++'s explicit instance of it was no symbol of ours. An expansion that begins before the pack makes the arguments a row, `2TpIDpT_E'.
%% A literal has its parameter's written type, `2UsIJLj0EXspT_EEE' over `unsigned...'
cpp_ita_dep_packed(N, As0, As) :- atom(N), catch('$cpp_tmplh'(N, TPs0, _, _), _, fail), findall(K, member(tparam(K, _, _), TPs0), Ks), cpp_ita_dep_typed(Ks, As0, As), !.
cpp_ita_dep_packed(_, As, As).
cpp_ita_dep_typed(_, [], []) :- !.
cpp_ita_dep_typed([], As, As).
cpp_ita_dep_typed([K|_], As0, ['$J'(As)]) :- cpp_pack_kind(K), !, ( K = vpack(T) -> true ; T = none ), findall(A, ( member(A0, As0), cpp_ita_dep_typed1(T, A0, A) ), As).
cpp_ita_dep_typed(_, As, As) :- As = [pack(_)|_], !.
cpp_ita_dep_typed([K|Ks], [A0|As0], [A|As]) :- cpp_ita_dep_typed1(K, A0, A), cpp_ita_dep_typed(Ks, As0, As).
cpp_ita_dep_typed1(base(_, Ws), A0, '$v'(base([], Ws), A0)) :- is_list(Ws), Ws \== [auto], \+ ( member(W, Ws), \+ atom(W) ), cpp_ita_literal(A0, _, V), integer(V), !.
cpp_ita_dep_typed1(_, A, A).
cpp_ita_dep_targs([], Subs, '', '', Subs).
cpp_ita_dep_targs(['$J'(Rs)|As], Subs0, Canon, Text, Subs) :- !, cpp_ita_dep_targs(Rs, Subs0, C1, T1, Subs1), cpp_ita_dep_targs(As, Subs1, C2, T2, Subs), atomic_list_concat(['J', C1, 'E', C2], Canon), atomic_list_concat(['J', T1, 'E', T2], Text).
cpp_ita_dep_targs([pack(E)|As], Subs0, Canon, Text, Subs) :- \+ cpp_is_type(E), !, cpp_ita_expr(E, Subs0, C1, T1, Subs1), cpp_ita_dep_targs(As, Subs1, C2, T2, Subs), atomic_list_concat(['Xsp', C1, 'E', C2], Canon), atomic_list_concat(['Xsp', T1, 'E', T2], Text).   % an expansion of values, `XspT_E'
cpp_ita_dep_targs([A|As], Subs0, Canon, Text, Subs) :-
    (   A = '$v'(VT, V) -> cpp_ita_value(V, VT, Subs0, C1, T1, Subs1)
    ;   A = pack(PT), cpp_is_type(PT) -> cpp_ita_type(A, Subs0, C1, T1, Subs1)   % `C<As...>', `T_IJDpT0_EE' (1.6.196)
    ;   cpp_is_type(A) -> cpp_ita_type(A, Subs0, C1, T1, Subs1)
    ;   cpp_ita_value(A, none, Subs0, C1, T1, Subs1) -> true
    ;   cpp_ita_expr(A, Subs0, C0, T0, Subs1), atomic_list_concat(['X', C0, 'E'], C1), atomic_list_concat(['X', T0, 'E'], T1) ),
    cpp_ita_dep_targs(As, Subs1, C2, T2, Subs), atom_concat(C1, C2, Canon), atom_concat(T1, T2, Text).
cpp_ita_expr(paren(E), Subs0, C, T, Subs) :- !, cpp_ita_expr(E, Subs0, C, T, Subs).
cpp_ita_expr(id(X), Subs, C, C, Subs) :- atom(X), atom_concat('$fp', I0, X), atom_number(I0, I), !, ( I == 0 -> C = 'fL0p_' ; I1 is I - 1, atomic_list_concat(['fL0p', I1, '_'], C) ).   % an enable_if's parameter (1.6.196)
cpp_ita_expr('$text'(T), Subs, T, T, Subs) :- !.   % the resolved names of an enable_if's condition (1.6.196, cpp_ita_res/3)
cpp_ita_expr('$bits'(K, H), Subs, T, T, Subs) :- !, atomic_list_concat(['L', K, H, 'E'], T).
cpp_ita_expr('$ext'(G), Subs0, C, T, Subs) :- !, ( G = f(F, Ps, V) -> ( cpp_c_keeps(F, Ps, V) -> Qs = [c_link] ; cpp_ita_internal_name(F) -> Qs = [static] ; Qs = [] ), cpp_lenc_free(F, none, Ps, V, Qs, none, Subs0, X, Subs) ; cpp_ita_ext(G, Subs0, X, Subs) ), atomic_list_concat(['L_Z', X, 'E'], T), C = T.
cpp_ita_expr('$enum'(Ty, V), Subs0, C, T, Subs) :- !, cpp_ita_type(Ty, Subs0, C1, T1, Subs), ( V < 0 -> V1 is -V, atom_concat(n, V1, VT) ; VT = V ), atomic_list_concat(['L', C1, VT, 'E'], C), atomic_list_concat(['L', T1, VT, 'E'], T).
cpp_ita_expr(nullptr, Subs, 'LDnE', 'LDnE', Subs) :- !.
cpp_ita_expr(cond(A, B, D), Subs0, C, T, Subs) :- !, cpp_ita_exprs([A, B, D], Subs0, C0, T0, Subs), atom_concat(qu, C0, C), atom_concat(qu, T0, T).   % a conditional, a cast, a member, an element (1.6.196)
cpp_ita_expr(index(A, B), Subs0, C, T, Subs) :- !, cpp_ita_exprs([A, B], Subs0, C0, T0, Subs), atom_concat(ix, C0, C), atom_concat(ix, T0, T).
cpp_ita_expr(member(A, F), Subs0, C, T, Subs) :- atom(F), !, cpp_ita_expr(A, Subs0, C0, T0, Subs), ccl_byte_length(F, L), atomic_list_concat([dt, C0, L, F], C), atomic_list_concat([dt, T0, L, F], T).
cpp_ita_expr(arrow(A, F), Subs0, C, T, Subs) :- atom(F), !, cpp_ita_expr(A, Subs0, C0, T0, Subs), ccl_byte_length(F, L), atomic_list_concat([pt, C0, L, F], C), atomic_list_concat([pt, T0, L, F], T).
cpp_ita_expr(ccast(K, Ty, A), Subs0, C, T, Subs) :- memberchk(K-W, [static-sc, reinterpret-rc, const-cc, dynamic-dc, functional-cv]), !, cpp_ita_type(Ty, Subs0, C1, T1, Subs1), cpp_ita_expr(A, Subs1, C2, T2, Subs), atomic_list_concat([W, C1, C2], C), atomic_list_concat([W, T1, T2], T).
cpp_ita_expr(id(X), Subs, C, C, Subs) :- atom(X), nb_current('$cpp_ita_fps', fps(Ps)), cpp_ita_fp_index(Ps, X, 0, I), !, ( I == 0 -> C = 'fp_' ; I1 is I - 1, atomic_list_concat([fp, I1, '_'], C) ).
cpp_ita_expr(id(X), Subs, C, C, Subs) :- atom(X), cpp_ita_tparam(X, Code), !, C = Code.
cpp_ita_expr(id(X0), Subs, C, C, Subs) :- atom(X0), !, cpp_bare_name(X0, X), ccl_byte_length(X, L), atomic_list_concat([L, X], C).   % (a name that a namespace keys is written as it is, 1.6.299: `DTcl1ffp_E' was `DTcl3b.ffp_E')
cpp_ita_expr(A, Subs, C, C, Subs) :- cpp_ita_value(A, none, C), !.
cpp_ita_expr(bin(Op, A, B), Subs0, C, T, Subs) :- !, cpp_ita_op(Op, Code), cpp_ita_expr(A, Subs0, CA, TA, Subs1), cpp_ita_expr(B, Subs1, CB, TB, Subs),
    atomic_list_concat([Code, CA, CB], C), atomic_list_concat([Code, TA, TB], T).
cpp_ita_expr(cast(Ty, A), Subs0, C, T, Subs) :- !, cpp_ita_type(Ty, Subs0, C1, T1, Subs1), cpp_ita_expr(A, Subs1, C2, T2, Subs), atomic_list_concat([cv, C1, C2], C), atomic_list_concat([cv, T1, T2], T).
cpp_ita_expr(E, Subs0, C, T, Subs) :- E =.. [F, A], cpp_ita_unop(F, Code), !, cpp_ita_expr(A, Subs0, CA, TA, Subs), atom_concat(Code, CA, C), atom_concat(Code, TA, T).
cpp_ita_expr(call(F, Args), Subs0, C, T, Subs) :- !, cpp_ita_expr(F, Subs0, CF, TF, Subs1), cpp_ita_exprs(Args, Subs1, CAs, TAs, Subs),
    atomic_list_concat([cl, CF, CAs, 'E'], C), atomic_list_concat([cl, TF, TAs, 'E'], T).
cpp_ita_expr(sizeof_type(Ty), Subs0, C, T, Subs) :- !, cpp_ita_type(Ty, Subs0, C0, T0, Subs), atom_concat(st, C0, C), atom_concat(st, T0, T).
cpp_ita_expr(sizeof(E), Subs0, C, T, Subs) :- cpp_ita_expr(E, Subs0, C0, T0, Subs), atom_concat(sz, C0, C), atom_concat(sz, T0, T).
cpp_ita_exprs([], Subs, '', '', Subs).
cpp_ita_exprs([A|As], Subs0, C, T, Subs) :- cpp_ita_expr(A, Subs0, C1, T1, Subs1), cpp_ita_exprs(As, Subs1, C2, T2, Subs), atom_concat(C1, C2, C), atom_concat(T1, T2, T).
cpp_ita_fp_index([P|_], X, I, I) :- ( P = param(_, N) ; P = param(_, N, _) ), N == X, !.
cpp_ita_fp_index([_|Ps], X, I0, I) :- I1 is I0 + 1, cpp_ita_fp_index(Ps, X, I1, I).
cpp_ita_unop(neg, ng).   cpp_ita_unop(pos, ps).   cpp_ita_unop(not, nt).   cpp_ita_unop(bitnot, co).   cpp_ita_unop(addr, ad).   cpp_ita_unop(deref, de).
%% the variable whose initializer the walk is in (0.236): its closures are named under it
cpp_gvar_walk(Sto, Vs, Goal) :- ( Vs = [var(N, _, _)|_], atom(N) -> G = gv(N, Sto) ; G = none ), cpp_with_gvar(G, Goal).
cpp_with_gvar(G, Goal) :- ( nb_current('$cpp_gvar_now', G0) -> true ; G0 = none ), nb_setval('$cpp_gvar_now', G),
    ( catch(Goal, E, ( nb_setval('$cpp_gvar_now', G0), throw(E) )) -> nb_setval('$cpp_gvar_now', G0) ; nb_setval('$cpp_gvar_now', G0), fail ).
%% AN UNNAMED CLASS OR ENUM OF A CLASS'S MEMBERS (0.236; Itanium 5.1.2 <unnamed-type-name>): `Ut [n] _' in its class, numbered
%% among the class's unnamed types in their order -- `N1UUt_E', `N1UUt0_E'; it was `4anon', every one of them
cpp_unnamed_spec(S) :- ( S = struct(anon, _) ; S = union(anon, _) ; S = enum(anon, _) ; S = enum_class(anon, _) ), !.
cpp_unnamed_member_name(Sp, Subs0, Text, Subs) :- cpp_unnamed_holder(Sp, C, K),
    ( cpp_class_scope(C, Path, Chain) -> true ; \+ sub_atom(C, _, _, _, '.'), Path = [], cpp_ita_plain(C, C, Lv), Chain = [Lv] ), !,   % a plain struct at file scope its own name
    cpp_ita_prefix(Path, Chain, Subs0, PT, Subs1), cpp_lnum(K, KT), atomic_list_concat(['N', PT, 'Ut', KT, '_E'], Text0), atomic_list_concat(['Ut', KT, '_'], Own),
    atom_concat(PT, Own, Key), cpp_ita_whole(Key, Text0, Subs1, Text, Subs).
%% the class that declares it: a class of the program's, else a plain struct of the tag table that no header declares
cpp_unnamed_holder(Sp, C, K) :- '$cpp_cls'(C, Cls), atom(C), \+ cpp_lib_class(C), arg(2, Cls, Data), is_list(Data), cpp_unnamed_types(Data, [], Us), nth0(K, Us, U), U == Sp, \+ cpp_unnamed_argued(C, Sp), !.
cpp_unnamed_holder(Sp, C, K) :- ccl_tab_member('$ccl_tags', C, Ms), atom(C), C \== anon, is_list(Ms), \+ catch(cpp_hdr_ns(C, _), _, fail), cpp_unnamed_types(Ms, [], Us), nth0(K, Us, U), U == Sp, \+ cpp_unnamed_argued(C, Sp), !.
%% ... no instance whose argument the type is (1.6.196): `struct { int a; } top; W<decltype(top)> wt;' over `template<class X> struct W { X x; };'
%% named the type by W's instance, whose own name asks the type's, and the build never ended
cpp_unnamed_argued(C, Sp) :- catch('$cpp_inst'(C, inst(_, As)), _, fail), member(A, As), ( cpp_sub_same(A, Sp) -> true ; catch(cpp_type(A, T), _, fail), cpp_sub_same(T, Sp) ), !.
cpp_sub_same(X, Y) :- X == Y, !.
cpp_sub_same(X, Y) :- compound(X), X =.. [_|As], member(A, As), cpp_sub_same(A, Y), !.
cpp_unnamed_types([], Us0, Us) :- reverse(Us0, Us).
cpp_unnamed_types([member(base(_, [S]), _, _)|Ms], Us0, Us) :- cpp_unnamed_spec(S), \+ ( member(U, Us0), U == S ), !, cpp_unnamed_types(Ms, [S|Us0], Us).
cpp_unnamed_types([_|Ms], Us0, Us) :- cpp_unnamed_types(Ms, Us0, Us).
%% the external name an address or a reference argument names (0.236): a variable's namespaces and name, a function's encoding
%% ... a name of internal linkage with clang++'s `L' before its own name, `L_ZL4sobjE' and `L_ZN1nL1sEE' (1.6.165,
%% cpp_note_internal_names/2); each such reference is noted, `'$cpp_ita_lref'', and a symbol that holds one is its unit's own
%% (ir_odr_link/2)
cpp_ita_extname(G, X) :- cpp_ita_ext(g(G), [], X, _).
cpp_ita_scoped_name(P, G, X) :- cpp_ita_ext(s(P, G), [], X, _).
%% ... each read against the symbol's substitutions (1.6.196), so a namespace or a class that the symbol named is its code again
cpp_ita_ext(g(G), Subs0, X, Subs) :- ( atom_concat('_Z', X0, G) -> '$cpp_ita'(N, _, G) ; N = G, \+ cpp_ita_internal_name(G), cpp_ita_ownsym(G, Sym), atom_concat('_Z', X0, Sym) ),   % a function's own symbol, spelled again against the symbol's substitutions: `XadL_ZN1n2fnENS0_1QEEE'
    catch(ccl_type_of(id(G), fn(_, Ps, V)), _, fail), cpp_lenc_free(N, none, Ps, V, [], none, [], X0, _), !, cpp_lenc_free(N, none, Ps, V, [], none, Subs0, X, Subs).
cpp_ita_ext(g(G), Subs, X, Subs) :- atom_concat('_Z', X, G), !.   % a declared function's symbol already (1.6.196): `t3<gf>' of `void gf(int);' was `XadL_Z6_Z2gfiiEE'
cpp_ita_ext(g(G), Subs0, X, Subs) :- \+ cpp_ita_internal_name(G), atomic_list_concat(Segs, '.', G), Segs = [_, _|_], append(CS, [SN], Segs), atomic_list_concat(CS, '.', C),   % a class's static data member, `N1C1mE', which was `1m'
    catch(cpp_class_l(C, cls(_, _, Ss, _, _)), _, fail), memberchk(SN-_, Ss), \+ cpp_lib_class(C),
    catch(cpp_class_scope(C, CNP, Chain), _, fail), !, cpp_ita_prefix(CNP, Chain, Subs0, PT, Subs), cpp_ita_member_name(SN, MT), atomic_list_concat(['N', PT, MT, 'E'], X).
cpp_ita_ext(g(G), Subs0, X, Subs) :- atom_concat(MN, '.fn', G), cpp_dctx_member(MN, _, F), !, cpp_lenc(F, Subs0, X, Subs).   % its static member function, `N1C1fEv', by the thunk that the argument names
cpp_ita_ext(g(G), Subs, X, Subs) :- \+ cpp_ita_internal_name(G), cpp_ita_ownsym(G, Sym), atom_concat('_Z', X, Sym), !.   % a name whose own Itanium symbol is known is that encoding (1.6.165, cpp_ita_ownsym/2)
cpp_ita_ext(g(G), Subs0, X, Subs) :- catch(ccl_type_of(id(G), T), _, fail), T = fn(_, Ps, V), !,
    ( cpp_ita_internal_name(G) -> Qs = [static], Lk = 'L' ; Qs = [], Lk = '' ),   % a static function's `L' before its own name, a namespace's too: `L3sfni', `N1nL2nfEv' (cpp_lenc_fname/6)
    ( cpp_c_name(G) -> cpp_last_segment(G, S), ccl_byte_length(S, L), atomic_list_concat([Lk, L, S], X), Subs = Subs0 ; cpp_lenc_free(G, none, Ps, V, Qs, none, Subs0, X, Subs) ),
    cpp_ita_lref(Lk, X).
cpp_ita_ext(g(G), Subs0, X, Subs) :- !, cpp_lenc_path(G, Path, S), ccl_byte_length(S, L), ( cpp_ita_internal_name(G) -> Lk = 'L' ; Lk = '' ),
    ( Path == [] -> atomic_list_concat([Lk, L, S], X), Subs = Subs0 ; cpp_ita_ns(Path, '', '', Subs0, _, T0, Subs), atomic_list_concat(['N', T0, Lk, L, S, 'E'], X) ), cpp_ita_lref(Lk, X).
cpp_ita_ext(s(P, G), Subs0, X, Subs) :- !, forall(member(S, P), atom(S)), ccl_byte_length(G, L), cpp_ita_lmark(P, G, Lk), cpp_ita_ns(P, '', '', Subs0, _, T0, Subs), atomic_list_concat(['N', T0, Lk, L, G, 'E'], X), cpp_ita_lref(Lk, X).
%% a member that a pointer to member names, in the class that declares it: `N1A1aE', a member function's encoding `NK1A1gEv'
cpp_ita_ext(m(C, N, MT), Subs0, X, Subs) :- cpp_member_holder(C, N, D), ( catch(cpp_class_scope(D, Path, Chain), _, fail) -> true ; cpp_prog_scope(D, Path), cpp_last_segment(D, DN), Chain = [plain(DN)] ),   % a plain union's and struct's by its tag
    cpp_ita_prefix(Path, Chain, Subs0, PT, Subs1), cpp_ita_member_subs(N, [], Subs1, NT, Subs2),
    (   MT = fn(_, Ps, V0) -> cpp_fn_q(V0, V, Qs), cpp_ita_cv(Qs, CV), cpp_ita_refq(Qs, RQ), cpp_ita_params(Ps, V, Subs2, PsT, Subs), atomic_list_concat(['N', CV, RQ, PT, NT, 'E', PsT], X)
    ;   Subs = Subs2, atomic_list_concat(['N', PT, NT, 'E'], X) ).
cpp_ita_ref_cast(G, RT) :- atom(G), catch(( ccl_type_of(id(G), T), ccl_resolve_type(T, T1), ccl_resolve_type(RT, R1) ), _, fail), T1 = base(Q1, _), R1 = base(Q2, _), member(X, [const, volatile]), memberchk(X, Q2), \+ memberchk(X, Q1), !.
cpp_member_holder(C, N, C) :- cpp_class(C, cls(_, Ds, Ms, _, _, _)), ( member(member(_, N, _), Ds) ; member(method(_, _, _, N, _, _, _), Ms) ), !.
cpp_member_holder(C, _, C) :- \+ cpp_class(C, _), !.
cpp_member_holder(C, N, D) :- cpp_class(C, cls(B, _, _, _, _, _)), B \== none, cpp_member_holder(B, N, D), !.
cpp_member_holder(C, _, C).
%% THE OBJECT OF A PARAMETER OF CLASS TYPE IS ITS VALUE (1.6.196; <template-arg> ::= X tl <type> <value>* E E, clang's mangleValueInTemplateArg):
%% `t7<K{4}>' is `_Z2t7IXtl1KLi4EEEEvv', the members from the last zero one on left out
cpp_ita_tpo(N, Text) :- atom_concat('$cpp_gagg:', N, GK), nb_current(GK, agg(CT, Init, _)), cpp_ita_agg(CT, Init, T), atomic_list_concat(['X', T, 'E'], Text).
cpp_ita_agg(T0, init(Items0), Text) :- cpp_unqual_type(T0, T1), catch(cpp_ita_type(T1, [], _, TT, _), _, fail), cpp_ita_agg_types(T1, Items0, Ts), cpp_ita_agg_trim(Items0, Items), cpp_ita_agg_vals(Items, Ts, Vs),
    atomic_list_concat(Vs, VT), atomic_list_concat([tl, TT, VT, 'E'], Text).
cpp_ita_agg_types(T, Items, Ts) :- ccl_resolve_type(T, arr(_, E)), !, findall(E, member(_, Items), Ts).
cpp_ita_agg_types(T, Items, Ts) :- ( cpp_class_of_type(T, C) -> \+ '$cpp_union'(C), cpp_class(C, cls(none, Ds0, _, _, _, _)) ; ccl_resolve_type(T, base(_, [struct(_, Ds0)])), is_list(Ds0) ),
    ccl_initialized_members(Ds0, Ds), findall(MT, member(member(MT, _, _), Ds), Ts), length(Items, N), length(Ts, NT), N =< NT.
cpp_ita_agg_vals([], _, []).
cpp_ita_agg_vals([item([], V)|Is], [T|Ts], [X|Xs]) :- ( V = init(_) -> cpp_ita_agg(T, V, X) ; \+ ccl_is_float(T), cpp_ita_agg_scalar(V, V1), cpp_ita_value(V1, T, X) ), cpp_ita_agg_vals(Is, Ts, Xs).
cpp_ita_agg_scalar(id(E), int(K)) :- atom(E), ccl_enum_value(E, K), integer(K), !.
cpp_ita_agg_scalar(neg(int(K)), int(K1)) :- integer(K), !, K1 is -K.
cpp_ita_agg_scalar(V, V).
%% ... the zeros at the end left out, one before another value spelled
cpp_ita_agg_trim(Is0, Is) :- ( append(Is1, [item(_, V)], Is0), cpp_ita_agg_zero(V) -> cpp_ita_agg_trim(Is1, Is) ; Is = Is0 ).
cpp_ita_agg_zero(init(Is)) :- !, forall(member(item(_, V), Is), cpp_ita_agg_zero(V)).
cpp_ita_agg_zero(id(E)) :- !, atom(E), ccl_enum_value(E, 0).
cpp_ita_agg_zero(V) :- cpp_nttp_value(V, 0).
%% the Itanium symbol of what a template's argument names: the name's own; a static member function's, whose thunk `C.f.0.fn' the
%% argument names; a static data member's, `C.m', by its class's scope -- the two written here, as their symbols are noted after
%% the instances are named
cpp_ita_ownsym(G, Sym) :- catch('$cpp_ita_sym'(G, Sym), _, fail), atom(Sym), !.
cpp_ita_ownsym(G, Sym) :- atom(G), atom_concat(MN, '.fn', G), catch('$cpp_ita_sym'(MN, Sym), _, fail), atom(Sym), !.
cpp_ita_ownsym(G, Sym) :- atom(G), atomic_list_concat(Segs, '.', G), Segs = [_, _|_], append(CS, [SN], Segs), atomic_list_concat(CS, '.', C),
    catch(cpp_class_l(C, cls(_, _, Ss, _, _)), _, fail), memberchk(SN-_, Ss), \+ cpp_lib_class(C),
    catch(cpp_class_scope(C, CNP, Chain), _, fail), cpp_ita_prefix(CNP, Chain, [], PT, _), cpp_ita_member_name(SN, MT), atomic_list_concat(['_ZN', PT, MT, 'E'], Sym).
cpp_ita_lmark(P, N, Lk) :- ( catch('$cpp_internal_name'(P, N), _, fail) -> Lk = 'L' ; Lk = '' ).
%% the name itself is the noted one -- its own name bare, as a namespace's name is where no other namespace declares it, or
%% its namespaces and its own name -- and no segment more: a static member function's thunk `C.f.0.fn' is no file's static `fn'
cpp_ita_internal_name(G) :- atom(G), catch(cpp_lenc_path(G, Path, S), _, fail), atomic_list_concat(Segs, '.', G), ( Segs == [S] -> true ; append(Path, [S], Segs) ),
    catch('$cpp_internal_name'(Path, S), _, fail), !.
cpp_ita_lref('', _) :- !.
cpp_ita_lref(_, X) :- atom_concat('L_Z', X, F), ( catch('$cpp_ita_lref'(F), _, fail) -> true ; assertz('$cpp_ita_lref'(F)) ).
%% A SYMBOL DEMANGLED AS LLVM'S DEMANGLER SPELLS IT (1.6.157; the Itanium ABI's 5.1, llvm::demangle): clang++'s back end names the
%% callee of GCC's `error' by its symbol demangled -- `call to 'h(std::__1::vector<int, std::__1::allocator<int>> const&, int)' declared
%% with 'error' attribute' --, where the desugaring's spelling named a library class `?' (cpp_ea_type/2). The forms the program's
%% functions take: a nested name and its qualifiers, a source name, a template's arguments and its literals, the builtin types, a
%% const, a volatile, a pointer, a reference, an rvalue reference, an array, a pointer to a function, and the substitutions -- each
%% prefix of a nested name but the last, each template name and each type that is no builtin one, in the order the symbol reads
%% them. A form past these (a template's parameter, a member pointer, a local name) fails, and the caller keeps
%% its own spelling
cpp_demangle(Sym, Text) :- atom(Sym), atom_codes(Sym, [0'_, 0'Z|Cs]), catch(cpp_dm_encoding(Cs, [], [], _, Text), _, fail), !.
cpp_dm_encoding(Cs, Rest, S0, S, Text) :- cpp_dm_name(Cs, C1, S0, S1, Name, Tm, CV),
    ( Tm == yes -> cpp_dm_type(C1, C2, S1, S2, RT), atom_concat(RT, ' ', Pre) ; C2 = C1, S2 = S1, Pre = '' ),   % a template's instance with its result first
    ( C2 = [0'v] -> Rest = [], S = S2, Ps = [] ; cpp_dm_params(C2, Rest, S2, S, Ps) ),
    atomic_list_concat(Ps, ', ', PT), atomic_list_concat([Pre, Name, '(', PT, ')', CV], Text).
cpp_dm_params([], [], S, S, []) :- !.
cpp_dm_params(Cs, Rest, S0, S, [T|Ts]) :- cpp_dm_type(Cs, C1, S0, S1, T), cpp_dm_params(C1, Rest, S1, S, Ts).
%% a name: nested, `std::' and an unqualified one, or an unqualified one, each with its template's arguments
cpp_dm_name([0'N|Cs], Rest, S0, S, Name, Tm, CV) :- !, cpp_dm_quals(Cs, C1, CV), cpp_dm_nested(C1, Rest, S0, S, '', Name, Tm).
cpp_dm_name([0'S, 0't|Cs], Rest, S0, S, Name, Tm, '') :- !, cpp_dm_unq(Cs, C1, U), atom_concat('std::', U, N0), cpp_dm_targs_opt(C1, Rest, S0, S, N0, Name, Tm).
cpp_dm_name(Cs, Rest, S0, S, Name, Tm, '') :- cpp_dm_unq(Cs, C1, U), cpp_dm_targs_opt(C1, Rest, S0, S, U, Name, Tm).
cpp_dm_targs_opt([0'I|Cs], Rest, S0, S, N0, Name, yes) :- !, cpp_dm_add(S0, N0, S1), cpp_dm_targs(Cs, Rest, S1, S, A), atom_concat(N0, A, Name).
cpp_dm_targs_opt(Cs, Cs, S, S, N, N, no).
cpp_dm_quals([0'K|Cs], R, CV) :- !, cpp_dm_quals(Cs, R, CV0), atom_concat(' const', CV0, CV).
cpp_dm_quals([0'V|Cs], R, CV) :- !, cpp_dm_quals(Cs, R, CV0), atom_concat(' volatile', CV0, CV).
cpp_dm_quals([0'R|Cs], Cs, ' &') :- !.
cpp_dm_quals([0'O|Cs], Cs, ' &&') :- !.
cpp_dm_quals(Cs, Cs, '').
%% a nested name's components: each prefix but the last a substitution, a template name too, then its arguments
cpp_dm_nested([0'E|Cs], Cs, S, S, P, P, no) :- !, P \== ''.
cpp_dm_nested(Cs, Rest, S0, S, P0, Name, Tm) :- cpp_dm_component(Cs, C1, S0, S1, P0, P1),
    (   C1 = [0'I|C2] -> cpp_dm_add(S1, P1, S2), cpp_dm_targs(C2, C3, S2, S3, A), atom_concat(P1, A, P2),
        ( C3 = [0'E|C4] -> Rest = C4, S = S3, Name = P2, Tm = yes ; cpp_dm_add(S3, P2, S4), cpp_dm_nested(C3, Rest, S4, S, P2, Name, Tm) )
    ;   C1 = [0'E|C2] -> Rest = C2, S = S1, Name = P1, Tm = no
    ;   Cs = [0'S|_] -> cpp_dm_nested(C1, Rest, S1, S, P1, Name, Tm)   % `St' and a substitution are no new candidates
    ;   cpp_dm_add(S1, P1, S2), cpp_dm_nested(C1, Rest, S2, S, P1, Name, Tm) ).
cpp_dm_component([0'S, 0't|Cs], Cs, S, S, '', std) :- !.
cpp_dm_component([0'S|Cs], Rest, S, S, '', P) :- !, cpp_dm_sub([0'S|Cs], Rest, S, P).
cpp_dm_component([0'C, D|Cs], Cs, S, S, P0, P) :- memberchk(D, [0'1, 0'2, 0'3]), !, cpp_dm_last(P0, L), atomic_list_concat([P0, '::', L], P).
cpp_dm_component([0'D, D|Cs], Cs, S, S, P0, P) :- memberchk(D, [0'0, 0'1, 0'2]), !, cpp_dm_last(P0, L), atomic_list_concat([P0, '::~', L], P).
cpp_dm_component([0'c, 0'v|Cs], Rest, S0, S, P0, P) :- !, cpp_dm_type(Cs, Rest, S0, S, T), atomic_list_concat([P0, '::operator ', T], P).
cpp_dm_component(Cs, Rest, S, S, P0, P) :- cpp_dm_unq(Cs, Rest, U), ( P0 == '' -> P = U ; atomic_list_concat([P0, '::', U], P) ).
cpp_dm_last(P, L) :- atomic_list_concat(Ps, '::', P), last(Ps, L0), ( sub_atom(L0, B, _, _, '<') -> sub_atom(L0, 0, B, _, L) ; L = L0 ).
%% ... an operator's name (1.6.196): its two letters, and a conversion function's `cv' and its type
cpp_dm_unq([A, B|Cs], Cs, U) :- A >= 0'a, A =< 0'z, atom_codes(K, [A, B]), K \== cv, !, ( cpp_ita_op(Op, K) -> true ; cpp_ita_unary(Op, K) ), ( sub_atom(Op, 0, 1, _, F), char_type(F, alpha) -> atom_concat('operator ', Op, U) ; atom_concat(operator, Op, U) ).
cpp_dm_unq(Cs, Rest, U) :- cpp_dm_digits(Cs, C1, Ds), Ds \== [], number_codes(N, Ds), length(Id, N), append(Id, Rest, C1), atom_codes(U, Id).
cpp_dm_unq([0'c, 0'v|Cs], Rest, U) :- !, cpp_dm_type(Cs, Rest, [], _, T), atom_concat('operator ', T, U).   % ... a conversion function and an operator (1.6.196)
cpp_dm_digits([D|Cs], R, [D|Ds]) :- code_type(D, digit), !, cpp_dm_digits(Cs, R, Ds).
cpp_dm_digits(Cs, Cs, []).
%% the substitutions: S_ the first, S<base 36>_ the later ones, and the ABI's abbreviations
cpp_dm_sub([0'S, 0'_|Cs], Cs, S, T) :- !, nth0(0, S, T).
cpp_dm_sub([0'S, 0'a|Cs], Cs, _, 'std::allocator') :- !.
cpp_dm_sub([0'S, 0'b|Cs], Cs, _, 'std::basic_string') :- !.
cpp_dm_sub([0'S, 0's|Cs], Cs, _, 'std::string') :- !.
cpp_dm_sub([0'S, 0'i|Cs], Cs, _, 'std::istream') :- !.
cpp_dm_sub([0'S, 0'o|Cs], Cs, _, 'std::ostream') :- !.
cpp_dm_sub([0'S, 0'd|Cs], Cs, _, 'std::iostream') :- !.
cpp_dm_sub([0'S|Cs], Rest, S, T) :- cpp_dm_seq(Cs, [0'_|Rest], 0, K), K1 is K + 1, nth0(K1, S, T).
cpp_dm_seq([C|Cs], R, A, K) :- ( code_type(C, digit) -> V is C - 0'0 ; C >= 0'A, C =< 0'Z -> V is C - 0'A + 10 ), !, A1 is A * 36 + V, ( Cs = [0'_|_] -> R = Cs, K = A1 ; cpp_dm_seq(Cs, R, A1, K) ).
cpp_dm_add(S0, T, S) :- append(S0, [T], S).
%% a template's arguments, `<a, b>', as LLVM closes them with no space between two `>'
cpp_dm_targs(Cs, Rest, S0, S, Text) :- cpp_dm_targ_list(Cs, Rest, S0, S, As), atomic_list_concat(As, ', ', A), atomic_list_concat(['<', A, '>'], Text).
cpp_dm_targ_list([0'E|Cs], Cs, S, S, []) :- !.
cpp_dm_targ_list([0'L|Cs], Rest, S0, S, [A|As]) :- !, cpp_dm_literal(Cs, C1, A), cpp_dm_targ_list(C1, Rest, S0, S, As).
cpp_dm_targ_list(Cs, Rest, S0, S, [A|As]) :- cpp_dm_type(Cs, C1, S0, S1, A), cpp_dm_targ_list(C1, Rest, S1, S, As).
cpp_dm_literal([0'b, 0'0, 0'E|Cs], Cs, false) :- !.
cpp_dm_literal([0'b, 0'1, 0'E|Cs], Cs, true) :- !.
cpp_dm_literal([K|Cs], Rest, A) :- memberchk(K-Sf, [0'i-'', 0'j-'u', 0'l-'l', 0'm-'ul', 0'x-'ll', 0'y-'ull']), ( Cs = [0'n|C1] -> Neg = '-' ; C1 = Cs, Neg = '' ),
    cpp_dm_digits(C1, [0'E|Rest], Ds), Ds \== [], atom_codes(N, Ds), atomic_list_concat([Neg, N, Sf], A).
%% a type
cpp_dm_type([C|Cs], Cs, S, S, T) :- cpp_dm_builtin(C, T), !.
cpp_dm_type([0'D, C|Cs], Cs, S, S, T) :- memberchk(C-T, [0'n-'std::nullptr_t', 0's-char16_t, 0'i-char32_t, 0'u-char8_t]), !.
cpp_dm_type([0'K|Cs], Rest, S0, S, T) :- !, cpp_dm_type(Cs, Rest, S0, S1, X), atom_concat(X, ' const', T), cpp_dm_add(S1, T, S).
cpp_dm_type([0'V|Cs], Rest, S0, S, T) :- !, cpp_dm_type(Cs, Rest, S0, S1, X), atom_concat(X, ' volatile', T), cpp_dm_add(S1, T, S).
cpp_dm_type([0'P, 0'F|Cs], Rest, S0, S, T) :- !, cpp_dm_fn(Cs, Rest, S0, S1, R, Ps), atomic_list_concat([R, ' (*)(', Ps, ')'], T), cpp_dm_add(S1, T, S).
cpp_dm_type([0'P|Cs], Rest, S0, S, T) :- !, cpp_dm_type(Cs, Rest, S0, S1, X), atom_concat(X, '*', T), cpp_dm_add(S1, T, S).
cpp_dm_type([0'R|Cs], Rest, S0, S, T) :- !, cpp_dm_type(Cs, Rest, S0, S1, X), cpp_dm_ref(X, '&', T), cpp_dm_add(S1, T, S).
cpp_dm_type([0'O|Cs], Rest, S0, S, T) :- !, cpp_dm_type(Cs, Rest, S0, S1, X), cpp_dm_ref(X, '&&', T), cpp_dm_add(S1, T, S).
cpp_dm_type([0'A|Cs], Rest, S0, S, T) :- !, cpp_dm_digits(Cs, [0'_|C1], Ds), Ds \== [], atom_codes(N, Ds), cpp_dm_type(C1, Rest, S0, S1, X), atomic_list_concat([X, ' [', N, ']'], T), cpp_dm_add(S1, T, S).
cpp_dm_type([0'N|Cs], Rest, S0, S, T) :- !, cpp_dm_nested(Cs, Rest, S0, S1, '', T, _), cpp_dm_add(S1, T, S).
cpp_dm_type([0'S, 0't|Cs], Rest, S0, S, T) :- !, cpp_dm_unq(Cs, C1, U), atom_concat('std::', U, N0), cpp_dm_type_targs(C1, Rest, S0, S, N0, T).
cpp_dm_type([0'S|Cs], Rest, S0, S, T) :- !, cpp_dm_sub([0'S|Cs], C1, S0, N0), ( C1 = [0'I|_] -> cpp_dm_type_targs(C1, Rest, S0, S, N0, T) ; Rest = C1, S = S0, T = N0 ).
cpp_dm_type([D|Cs], Rest, S0, S, T) :- code_type(D, digit), !, cpp_dm_unq([D|Cs], C1, U), cpp_dm_type_targs(C1, Rest, S0, S, U, T).
cpp_dm_ref(X, R, T) :- ( sub_atom(X, B, 2, _, ' ['), sub_atom(X, _, 1, 0, ']') -> sub_atom(X, 0, B, _, E), B1 is B + 1, sub_atom(X, B1, _, 0, D), atomic_list_concat([E, ' (', R, ') ', D], T) ; atom_concat(X, R, T) ).   % a reference to an array, `int (&) [3]'
cpp_dm_type_targs([0'I|Cs], Rest, S0, S, N0, T) :- !, cpp_dm_add(S0, N0, S1), cpp_dm_targs(Cs, Rest, S1, S2, A), atom_concat(N0, A, T), cpp_dm_add(S2, T, S).
cpp_dm_type_targs(Cs, Cs, S0, S, N0, N0) :- cpp_dm_add(S0, N0, S).
cpp_dm_fn(Cs, Rest, S0, S, R, PT) :- cpp_dm_type(Cs, C1, S0, S1, R), ( C1 = [0'v, 0'E|Rest] -> S = S1, PT = '' ; cpp_dm_fn_params(C1, Rest, S1, S, Ps), atomic_list_concat(Ps, ', ', PT) ).
cpp_dm_fn_params([0'E|Cs], Cs, S, S, []) :- !.
cpp_dm_fn_params(Cs, Rest, S0, S, [T|Ts]) :- cpp_dm_type(Cs, C1, S0, S1, T), cpp_dm_fn_params(C1, Rest, S1, S, Ts).
cpp_dm_builtin(0'v, void). cpp_dm_builtin(0'b, bool). cpp_dm_builtin(0'c, char). cpp_dm_builtin(0'a, 'signed char'). cpp_dm_builtin(0'h, 'unsigned char').
cpp_dm_builtin(0's, short). cpp_dm_builtin(0't, 'unsigned short'). cpp_dm_builtin(0'i, int). cpp_dm_builtin(0'j, 'unsigned int'). cpp_dm_builtin(0'l, long).
cpp_dm_builtin(0'm, 'unsigned long'). cpp_dm_builtin(0'x, 'long long'). cpp_dm_builtin(0'y, 'unsigned long long'). cpp_dm_builtin(0'n, '__int128').
cpp_dm_builtin(0'o, 'unsigned __int128'). cpp_dm_builtin(0'f, float). cpp_dm_builtin(0'd, double). cpp_dm_builtin(0'e, 'long double').
cpp_dm_builtin(0'g, '__float128'). cpp_dm_builtin(0'w, wchar_t). cpp_dm_builtin(0'z, '...').
