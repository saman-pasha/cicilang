%% ccl_cpp_namespace.pl -- namespaces: the program's -- two of its namespaces declaring one name, a name of its
%% namespace that a library header declares too, an unnamed namespace, a definition by a name that begins with
%% namespaces, the usings, two namespaces' enums -- and the library's: a header's items loaded, indexed and keyed by
%% their namespace path, the bare uses inside a deeper namespace, the names across the headers' reads. A part of the
%% C++ desugaring that ccl_cpp.pl loads (0.223): its rules as they stood there, in their order.

%% TWO NAMESPACES OF THE PROGRAM'S OWN DECLARING ONE NAME (0.100; 0.88's rule was a header's): the outermost keeps
%% the bare name, a deeper namespace's item is renamed `<innermost named namespace>.<name>' (cpp_qualify_item), the
%% bare uses inside that namespace go to the key (cpp_qualify_body), and a use QUALIFIED by the namespace resolves
%% to it wherever a name is read (cpp_ns_key, through '$cpp_ns_own'). The units are rewritten before anything is
%% registered, and the symbol table is built again from them, since the first build held the two under one name --
%% `R::cpo(3)' and `cpo(3)' had both gone to whichever was noted last. A program's own raw header is part of the program.
cpp_ns_resolve(Units000, Units) :-
    cpp_anon_ns_units(Units000, Units00),      % an unnamed namespace is its unit's own, a using-directive after it (0.192, below)
    cpp_qual_members_in_ns(Units00, Units0a),  % a definition by a namespace-qualified name is moved into its namespace first (0.166, below)
    cpp_anon_reopen_units(Units0a, Units0b),   % a namespace's unnamed namespace's directive in the namespace's later blocks too (1.6.165, below)
    cpp_ns_declarators_units(Units0b, Units0c), cpp_lit_units(Units0c, Units0), % (the literal operators of one suffix in two namespaces, 1.6.295) each declarator of a declaration is a declaration of its own (1.6.172, below)
    cpp_reset('$cpp_ns_own'/1), cpp_reset('$cpp_ns_tag'/1), cpp_reset('$cpp_ns_td'/1),
    findall(F, ( member(unit(Is), Units0), cpp_own_flat([], Is, F) ), Fs), append(Fs, Flat0), ccl_flat_quals(Flat0, Flat),   % a qualified declarator's namespace is the item's (ccl_flat_quals)
    cpp_ns_members_note(Flat0), cpp_reset('$cpp_ns_path'/1), findall(NPx, ( member(in(Px, _), Flat0), Px \== c, cpp_ns_named_path(Px, NPx0), append(NPx, _, NPx0), NPx \== [] ), NPs0), sort(NPs0, NPs), forall(( member(NPx1, NPs), \+ cpp_ns_of_class(NPx1, Flat0) ), assertz('$cpp_ns_path'(NPx1))),
    findall(S, ( member(in(P0, _), Flat0), P0 \== c, member(S, P0), atom(S) ; member(unit(Is1), Units0), cpp_ns_blocks(Is1, S) ), NsL0), sort(NsL0, NsL), cpp_reset('$cpp_ns_names'/1), assertz('$cpp_ns_names'(NsL)),
    findall(A, ( member(in(_, AI), Flat0), cpp_alias_name_in(AI, A) ), As0), sort(As0, As), cpp_reset('$cpp_ns_alias'/1), assertz('$cpp_ns_alias'(As)),   % the namespace aliases' names, a block's too (1.6.193, cpp_ns_only/1)
    findall(N-NP, ( member(in(Path, I), Flat), ( catch(once(cpp_own_index_name(I, N)), _, fail) ; cpp_ns_enum_name(I, N) ; cpp_ns_union_name(I, N) ), atom(N), cpp_ns_named_path(Path, NP) ), Pairs00a), cpp_lk_friend_pairs(Flat, Pairs00a, Pairs00),   % an ENUM's tag and an unscoped enum's enumerators are names of the namespace too (0.127)
    cpp_ns_c_names(Units0, Pairs00, Pairs0), sort(Pairs0, Pairs), findall(TyN-[], ( member(in([], typedef(_, TyVs)), Flat), member(var(TyN, _, _), TyVs), atom(TyN), member(TyN-TyP, Pairs), TyP \== [] ), TyPs), cpp_ns_named_as_ns(Flat, NsPs), cpp_ns_td_beside(Flat, Pairs, TdPs), append(NsPs, TyPs, TyPs0), append(TyPs0, TdPs, TyPs1), append(TyPs1, Pairs, PairsT0), sort(PairsT0, PairsT),   % ... a file's typedef of the name of a namespace's function, object or class too (1.6.196): `typedef ns::S twice;' beside `ns::twice(int)', and `twice{k + 1}' called the function
    cpp_ns_short_first(PairsT, PairsS), cpp_ns_quals_(PairsS, Qs0), cpp_anon_quals(Pairs, Qs0, Qs00), cpp_lib_quals(Units0, Pairs, Qs00, Qs1), cpp_ns_typedef_quals(Flat, Pairs, Qs1, TQs), append(Qs1, TQs, Qs),   % ... and a name a library header declares too (0.221, cpp_lib_quals/4), and the typedefs of one name in two namespaces (1.6.196), as a header's are (0.201): `typedef int T; namespace n { typedef long T; ... sizeof(T) }' was the int's
    cpp_reset('$cpp_ns_barecls'/1), forall(( member(q(bare, BcN, BcP), Qs), memberchk(BcN, NsL), append(BcP, [BcN], BcF), \+ '$cpp_ns_path'(BcF) ), ( '$cpp_ns_barecls'(BcN) -> true ; assertz('$cpp_ns_barecls'(BcN)) )),   % a class that keeps the bare name, which a path begins with, where a namespace elsewhere has it (1.6.300)
    cpp_reset('$cpp_ns_nkey'/2), forall(( member(q(NkS, NkN, NkP), Qs), NkS \== bare, append(NkP, [NkN], NkF), '$cpp_ns_path'(NkF) ), ( atomic_list_concat([NkS, '.', NkN], NkK), assertz('$cpp_ns_nkey'(NkK, NkF)) )),
    cpp_reset('$cpp_ns_ekey'/2), forall(( member(q(EkS, EkN, EkP), Qs), EkS \== bare ), ( atomic_list_concat([EkS, '.', EkN], EkK), assertz('$cpp_ns_ekey'(EkK, EkP)) )),   % an entity's key and its namespace's whole path (1.6.300)
    cpp_reset('$cpp_dbg_ns'/2), cpp_reset('$cpp_dbg_targs'/2), cpp_reset('$cpp_dbg_tnamed'/2),                                       % -g: the namespaces of the program's own names, a function template instance's arguments (0.130)
    cpp_reset('$cpp_amb'/3), nb_setval('$cpp_amb_any', no), cpp_reset('$cpp_ns_kind'/4), ( Qs == [] -> true ; forall(( member(in(FnP, FnI), Flat), FnP \== c, cpp_ns_kind_item(FnI, FnN, FnK, FnL), memberchk(q(_, FnN, _), Qs), cpp_ns_named_path(FnP, FnNP), \+ '$cpp_ns_kind'(FnN, FnNP, FnK, _) ), assertz('$cpp_ns_kind'(FnN, FnNP, FnK, FnL))) ),   % what the names are that two namespaces have (1.6.282, cpp_dir_sets/6)
    cpp_reset('$cpp_using_had'/3), cpp_reset('$cpp_using_join'/2), cpp_reset('$cpp_udecl'/2), cpp_reset('$cpp_ns_seen'/2),   % a using-declaration's key beside its scope's own overloads of the name (1.6.71)
    cpp_reset('$cpp_own_ns'/2), forall(( member(N-NP, Pairs), NP \== [] ), assertz('$cpp_own_ns'(N, NP))),   % the namespace of each of the program's own names, where argument-dependent lookup looks (cpp_adl_fn, 0.134)
    cpp_reset('$cpp_inline_ns'/1), findall(IP, ( member(in(IPath, _), Flat), IPath \== c, append(IPre, [inline(IN)|_], IPath), cpp_ns_plain(IPre, IP0), append(IP0, [IN], IP) ), IPs0), sort(IPs0, IPs), forall(member(IP1, IPs), assertz('$cpp_inline_ns'(IP1))),   % the inline namespaces' paths (cpp_ns_canon/2)
    cpp_reset('$cpp_own_ns_full'/2), forall(( member(in(FPath, FI), Flat), FPath \== c, memberchk(inline(_), FPath), ( catch(once(cpp_own_index_name(FI, FN)), _, fail) ; cpp_ns_enum_name(FI, FN) ), atom(FN), cpp_ns_plain(FPath, FP) ),
        ( ( '$cpp_own_ns_full'(FN, _) -> true ; assertz('$cpp_own_ns_full'(FN, FP)) ), cpp_ns_named_path(FPath, FNP), append(FNP, [FN], FKs), atomic_list_concat(FKs, '.', FK), ( '$cpp_own_ns_full'(FK, _) -> true ; assertz('$cpp_own_ns_full'(FK, FP)) ) )),   % by its key too (1.6.196): a class of an inline namespace in an unnamed one, `_ZN12_GLOBAL__N_12v21S1gEv';
          % ... and its whole path where an inline namespace is in it, which a local name spells (0.236: `ZN2ns2in2nfEvE1L')
    cpp_reset('$cpp_type_ns'/2), forall(( member(N-NP, Pairs), NP \== [], cpp_ns_final_name(N, NP, Qs, K) ), assertz('$cpp_type_ns'(K, NP))),   % ... and by the name it has once a collision is keyed (0.180), which the type information's names read (cpp_prog_scope/2)
    ( nb_current('$ccl_debug', file(_)) -> forall(( member(N-NP, Pairs), NP \== [], cpp_ns_final_name(N, NP, Qs, DK), \+ '$cpp_dbg_ns'(DK, _) ), assertz('$cpp_dbg_ns'(DK, NP))) ; true ),   % ... by the name that it has once a collision is keyed (1.6.196): the file's own `b' beside `n::b' was described in n
    ( As == [] -> Units0d = Units0 ; cpp_al_units(Units0, Flat0, Qs, Units0d) ), nb_setval('$cpp_nsrw_at', none), cpp_ns_classes_note(Flat), cpp_lk_units(Units0d, Flat, Qs, Units0e),   % (each name of a function of two namespaces by its own place, 1.6.299)
      % an alias that a namespace declares, named through that namespace (1.6.290)
    (   Qs == []
    ->  ( As == [] -> UnitsA = Units0e ; cpp_ns_classes_note(Flat), nb_setval('$cpp_nsrw_at', none), nb_setval('$cpp_ns_bared', no), cpp_ns_rewrite_units(Units0e, [], UnitsA), nb_setval('$cpp_nsrw_at', none) ), cpp_nd_units(Flat, UnitsA, UnitsZ), cpp_lk_finish(UnitsZ, Units)   % a namespace's alias is its path where no name collides too (1.6.288): `rv::reverse' of `namespace rv = std::views;' was std::reverse
    ;   ( nb_current('$cpp_trace', yes) -> cpp_trace(ns_collisions(Qs)) ; true ),   % before cpp_register_units has set the trace global
        forall(( member(q(Ns, N, _), Qs), Ns \== bare ), ( atomic_list_concat([Ns, '.', N], K), assertz('$cpp_ns_own'(K)) )),
        forall(( member(q(Ns, N, NP), Qs), Ns \== bare, member(in(TP, TI), Flat), ( cpp_ns_tag_item(TI, N), Kd = tag ; TI = typedef(_, TVs), member(var(N1, _, _), TVs), N1 == N, Kd = td ), cpp_ns_named_path(TP, NP) ), ( atomic_list_concat([Ns, '.', N], K), ( Kd == tag -> assertz('$cpp_ns_tag'(K)) ; assertz('$cpp_ns_td'(K)) ) )),   % the keys that a class or an enumeration has, which an elaborated name finds (cpp_rename_names/3)
        cpp_ns_classes_note(Flat), nb_setval('$cpp_nsrw_at', none), nb_setval('$cpp_ns_bared', no), cpp_ns_rewrite_units(Units0e, Qs, Units1), nb_setval('$cpp_nsrw_at', none), cpp_nd_units(Flat, Units1, UnitsZ), cpp_lk_finish(UnitsZ, Units),
        ccl_scope_init, forall(member(unit(Is1), Units), ccl_items_note_program(Is1)) ).
%% THE LITERAL OPERATORS OF ONE SUFFIX IN TWO NAMESPACES (1.6.295; [over.literal]/8, [lex.ext]/2, [basic.lookup.unqual]): each namespace's are a suffix of their own, `_m$lit$a', whose symbol and words have the
%% written one (cpp_lit_real/2), and a literal is the operator's that its place finds: a block's using-declaration's, else the nearest enclosing namespace's that has the suffix, its inline namespaces' and what a
%% using-directive brings there with it, several a set that the literal's kind tells apart. `operator""_m' in two namespaces was LLVM's `invalid redefinition of function', and two templates of one suffix `call to '0' is ambiguous'
cpp_lit_units(Us0, Us) :- findall(S-P, ( member(unit(Is), Us0), cpp_lit_decl(Is, [], S, P) ), Ds0), sort(Ds0, Ds), findall(S, ( member(S-P1, Ds), member(S-P2, Ds), P1 @< P2 ), Ss0), sort(Ss0, Ss),
    (   Ss == [] -> Us = Us0
    ;   findall(S-P, ( member(S-P, Ds), memberchk(S, Ss) ), Ds1), findall(n(Q), ( member(unit(Is1), Us0), cpp_lit_ns(Is1, [], Q) ), Ns0), sort(Ns0, Ns), nb_setval('$cpp_lit_dirs', []),
        findall(U, ( member(U0, Us0), ( U0 = unit(Is0) -> cpp_lit_walk(Is0, lit([], ns, [], Ds1, Ns), Is2), U = unit(Is2) ; U = U0 ) ), Us) ).
cpp_lit_decl(Is, P, S, D) :- is_list(Is), member(I, Is), nonvar(I), cpp_lit_decl_(I, P, S, D).
cpp_lit_decl_(namespace(_, N, Is), P, S, D) :- !, cpp_lit_into(P, N, P1), cpp_lit_decl(Is, P1, S, D).
cpp_lit_decl_(extern_c(_, Is), P, S, D) :- !, cpp_lit_decl(Is, P, S, D).
cpp_lit_decl_(include(_, _, file(_, raw, unit(Is))), P, S, D) :- !, cpp_lit_decl(Is, P, S, D).
cpp_lit_decl_(template(_, _, I), P, S, D) :- !, cpp_lit_decl_(I, P, S, D).
cpp_lit_decl_(function(_, _, _, operator(literal(S)), _, _, _), P, S, D) :- atom(S), sub_atom(S, 0, 1, _, '_'), cpp_lit_canon(P, D).
cpp_lit_decl_(declaration(_, _, _, Vs), P, S, D) :- is_list(Vs), member(var(operator(literal(S)), _, _), Vs), atom(S), sub_atom(S, 0, 1, _, '_'), cpp_lit_canon(P, D).
cpp_lit_into(P, N, P1) :- ( N = inline(M), atom(M) -> append(P, [inline(M)], P1) ; atom(N), N \== anon, \+ cpp_anon_seg(N) -> append(P, [N], P1) ; P1 = P ).
cpp_lit_canon(P, D) :- findall(N, ( member(N, P), atom(N) ), D).
cpp_lit_ns(Is, P, Q) :- is_list(Is), member(I, Is), nonvar(I), ( I = namespace(_, N, Js) -> cpp_lit_into(P, N, P1), ( Q = P1 ; cpp_lit_ns(Js, P1, Q) ) ; ( I = extern_c(_, Js) ; I = include(_, _, file(_, raw, unit(Js))) ), cpp_lit_ns(Js, P, Q) ).
cpp_lit_key(S, [], S) :- !.
cpp_lit_key(S, P, K) :- atomic_list_concat([S, '$lit'|P], '$', K).   % (`_m$$lit$a')
cpp_lit_real(K, S) :- ( atom(K), sub_atom(K, B, _, _, '$$lit$') -> sub_atom(K, 0, B, _, S) ; S = K ), !.
%% ... the walk: lit(Path, Dirs, Decls, All, Names), the namespace, the block's directives (`ns' outside any block, where a directive is the namespace's for the rest of the unit) and using-declarations; a list's item sees those before it
cpp_lit_walk(T, _, T) :- ( var(T) ; atomic(T) ), !.
cpp_lit_walk([I|Is], E, [J|Js]) :- !, cpp_lit_item(I, E, J, E1), cpp_lit_walk(Is, E1, Js).
cpp_lit_walk(block(Is), lit(P, ns, Us, Al, Ns), block(Js)) :- !, cpp_lit_walk(Is, lit(P, [], Us, Al, Ns), Js).
cpp_lit_walk(udl(S, X), E, udl(K, X1)) :- atom(S), !, cpp_lit_walk(X, E, X1), cpp_lit_pick(S, E, K).
cpp_lit_walk(scoped(P, operator(literal(S))), E, scoped(P, operator(literal(K)))) :- atom(S), is_list(P), !, cpp_lit_at(P, S, E, K).
cpp_lit_walk(scoped(P, tmpl(operator(literal(S)), As)), E, scoped(P, tmpl(operator(literal(K)), As))) :- atom(S), is_list(P), !, cpp_lit_at(P, S, E, K).
cpp_lit_walk(operator(literal(S)), E, operator(literal(K))) :- atom(S), !, cpp_lit_pick(S, E, K0), ( K0 = any([K|_]) -> true ; K = K0 ).
cpp_lit_walk(T, E, T1) :- T =.. [F|As], findall(B, ( member(A, As), cpp_lit_walk(A, E, B) ), Bs), length(As, N), length(Bs, N), T1 =.. [F|Bs].
cpp_lit_item(namespace(L, N, Is), E, namespace(L, N, Js), E) :- !, E = lit(P, _, _, Al, Ns), cpp_lit_into(P, N, P1), cpp_lit_walk(Is, lit(P1, ns, [], Al, Ns), Js).
cpp_lit_item(function(L, Q, R, operator(literal(S)), Ps, V, B), E, function(L, Q, R1, operator(literal(K)), Ps1, V, B1), E) :- atom(S), !, cpp_lit_own(S, E, K), cpp_lit_walk(R, E, R1), cpp_lit_walk(Ps, E, Ps1), cpp_lit_walk(B, E, B1).
cpp_lit_item(template(L, TPs, I), E, template(L, TPs1, J), E) :- !, cpp_lit_walk(TPs, E, TPs1), cpp_lit_item(I, E, J, _).
cpp_lit_item(declaration(L, Q, B, Vs), E, declaration(L, Q, B1, Ws), E) :- is_list(Vs), member(var(operator(literal(_)), _, _), Vs), !, cpp_lit_walk(B, E, B1),
    findall(W, ( member(V, Vs), ( V = var(operator(literal(S)), T, I), atom(S) -> cpp_lit_own(S, E, K), cpp_lit_walk(T, E, T1), W = var(operator(literal(K)), T1, I) ; cpp_lit_walk(V, E, W) ) ), Ws).
cpp_lit_item(using(L, namespace(Q)), E, using(L, namespace(Q)), E1) :- !, E = lit(P, Ds, Us, Al, Ns), ( \+ cpp_lit_space(Q, P, Ns, _) -> E1 = E ; cpp_lit_space(Q, P, Ns, D), ( Ds == ns -> cpp_lit_canon(P, CP), nb_getval('$cpp_lit_dirs', G), nb_setval('$cpp_lit_dirs', [d(CP, D)|G]), E1 = E ; E1 = lit(P, [D|Ds], Us, Al, Ns) ) ).
cpp_lit_item(using(L, name(scoped(Q, operator(literal(S))))), E, using(L, name(scoped(Q, operator(literal(K))))), E1) :- atom(S), is_list(Q), !, cpp_lit_at(Q, S, E, K), E = lit(P, Ds, Us, Al, Ns), E1 = lit(P, Ds, [S-K|Us], Al, Ns).
cpp_lit_item(I, E, J, E) :- cpp_lit_walk(I, E, J).
cpp_lit_own(S, lit(P, _, _, Al, _), K) :- cpp_lit_canon(P, D), ( memberchk(S-D, Al) -> cpp_lit_key(S, D, K) ; K = S ).
%% ... a path's namespace from the place P, the nearest; its segments as written, an inline one named or not
cpp_lit_space(Q00, P, Ns, D) :- ( nonvar(Q00), Q00 = scoped(QP, QN) -> append(QP, [QN], Q0) ; Q0 = Q00 ), ( is_list(Q0) -> findall(X, ( member(X, Q0), atom(X), X \== global ), Q) ; atom(Q0), Q = [Q0] ), cpp_lit_canon(P, CP), length(CP, N), between(0, N, I), K is N - I, length(Pre, K), append(Pre, _, CP), append(Pre, Q, W), member(n(Segs), Ns), cpp_lit_match(Segs, W), !, cpp_lit_canon(Segs, D).
cpp_lit_match([], []).
cpp_lit_match([inline(N)|Ss], Q) :- ( Q = [N|R], cpp_lit_match(Ss, R) -> true ; cpp_lit_match(Ss, Q) ).
cpp_lit_match([N|Ss], [N|Q]) :- atom(N), cpp_lit_match(Ss, Q).
cpp_lit_at(Q, S, E, K) :- E = lit(P, _, _, Al, Ns), ( memberchk(S-_, Al) -> ( ( Q == [global] -> D = [] ; cpp_lit_space(Q, P, Ns, D) ), memberchk(S-D, Al) -> cpp_lit_key(S, D, K) ; cpp_lit_pick(S, E, K0), ( K0 = any([K|_]) -> true ; K = K0 ) ) ; K = S ).
%% ... the suffix's operators that the place finds, one or a set
cpp_lit_pick(S, lit(_, _, _, Al, _), S) :- \+ memberchk(S-_, Al), !.
cpp_lit_pick(S, lit(_, _, Us, _, _), K) :- memberchk(S-K0, Us), !, findall(K1, member(S-K1, Us), Ks0), sort(Ks0, Ks), ( Ks = [_] -> K = K0 ; K = any(Ks) ).
cpp_lit_pick(S, lit(P, Ds0, _, Al, _), K) :- ( Ds0 == ns -> Ds = [] ; Ds = Ds0 ), cpp_lit_canon(P, CP), nb_getval('$cpp_lit_dirs', G), findall(d(CP, D), member(D, Ds), G1), findall(d(Q, D), ( member(d(Q, D), G), append(Q, _, CP) ), G2), append(G1, G2, G3), length(CP, N),
    (   between(0, N, I), M is N - I, length(Pre, M), append(Pre, _, CP), findall(D, ( member(S-D, Al), ( D == Pre -> true ; member(d(Q, R), G3), cpp_lit_reach(R, G, 4, D), cpp_lit_common(Q, D, Pre) ) ), Ts0), sort(Ts0, Ts), Ts \== [] -> true
    ;   findall(D, member(S-D, Al), Ts) ), findall(K1, ( member(T, Ts), cpp_lit_key(S, T, K1) ), Ks), ( Ks = [K] -> true ; K = any(Ks) ).
cpp_lit_reach(R, _, _, R).
cpp_lit_reach(R, G, N, D) :- N > 0, member(d(R, R1), G), N1 is N - 1, cpp_lit_reach(R1, G, N1, D).
cpp_lit_common([A|As], [A|Bs], [A|Cs]) :- !, cpp_lit_common(As, Bs, Cs).
cpp_lit_common(_, _, []).
%% ... AND A NAME OF THE PROGRAM'S LINKAGE SPECIFICATION AT FILE SCOPE, WHICH KEEPS ITS SYMBOL ([dcl.link]/1, [basic.scope.namespace]; 1.6.294): `extern "C" { int w = 2; } namespace c { int w = 5; }' was one
%% object, A WRONG VALUE WITH NO WORD in every version, and two functions of the name were LLVM's `invalid redefinition of function'
cpp_ns_c_names(Units, Ps0, Ps) :- findall(N-[], ( member(unit(Is), Units), member(extern_c(_, Js), Is), is_list(Js), member(I, Js), ( catch(once(cpp_own_index_name(I, N)), _, fail) ; cpp_ns_enum_name(I, N) ), atom(N), once(( member(N-NP, Ps0), NP \== [] )) ), Cs), append(Cs, Ps0, Ps).
%% ... a member of a nested class defined out of it is no name of the nested class's own in the namespace (1.6.290): `int path::iterator::g() const { ... }' in two namespaces made `iterator' a name of each, and the
%% class's own `iterator b() const;' was renamed to it, `no matching constructor for initialization of 'b::path::iterator''
cpp_own_index_name(I, C) :- cpp_own_nested_def(I, C), !.
cpp_own_index_name(I, N) :- cpp_index_name(I, N).
cpp_own_nested_def(template(_, _, I), C) :- !, cpp_own_nested_def(I, C).
cpp_own_nested_def(function(_, _, _, scoped([S, _|_], _), _, _, B), C) :- B \== none, ( S = tmpl(C, _) -> true ; C = S ), atom(C).
cpp_own_nested_def(declaration(_, _, _, [var(scoped([S, _|_], _), _, _)|_]), C) :- ( S = tmpl(C, _) -> true ; C = S ), atom(C).
cpp_own_nested_def(ctor_def(_, scoped([S, _|_], _), _, _, _, _), C) :- ( S = tmpl(C, _) -> true ; C = S ), atom(C).
cpp_own_nested_def(dtor_def(_, scoped([S, _|_], _), _, _), C) :- ( S = tmpl(C, _) -> true ; C = S ), atom(C).
%% AN ALIAS THAT A NAMESPACE DECLARES, NAMED THROUGH THAT NAMESPACE ([namespace.alias]/1, [basic.lookup.qual]; 1.6.290): `n4::q::f()' over `namespace n4 { namespace fs { int f(); } namespace q = fs; }' beside another
%% namespace's fs::f called that one's, a wrong value with no word, for the path [n4,q] is no namespace's. Each such path is its target's, before the names take their keys: al(Path, Name, Target), the
%% nearest to the place where the path stands; an alias named bare is its block's own walk's (cpp_ns_alias_subst/4)
cpp_al_units(Units0, Flat, Qs, Units) :- findall(al(NP, N, Segs), ( member(in(P, using(_, namespace_alias(N, Q))), Flat), P \== c, cpp_ns_named_path(P, NP), NP \== [], cpp_alias_segs(Q, NP, Qs, Segs0), cpp_al_abs(Segs0, NP, Segs) ), Al),
    ( Al == [] -> Units = Units0 ; findall(U, ( member(U0, Units0), ( U0 = unit(Is0) -> cpp_al_term(Is0, [], Al, Is), U = unit(Is) ; U = U0 ) ), Units) ).
cpp_al_abs(Segs0, NP, Segs) :- length(NP, Len), between(0, Len, J), K0 is Len - J, length(Pre, K0), append(Pre, _, NP), append(Pre, Segs0, Segs), '$cpp_ns_path'(Segs), !.
cpp_al_abs(Segs, _, Segs).
cpp_al_term(T, _, _, T) :- \+ compound(T), !.
cpp_al_term(namespace(L, N, Js0), P, Al, namespace(L, N, Js)) :- !, ( atom(N), N \== anon -> append(P, [N], P1) ; P1 = P ), cpp_al_term(Js0, P1, Al, Js).
cpp_al_term(using(L, U0), P, Al, using(L, U)) :- ( U0 = namespace(Q0), U = namespace(Q) ; U0 = namespace_alias(M, Q0), U = namespace_alias(M, Q) ), cpp_using_ns_segs(Q0, Segs0), !, ( cpp_al_path(Segs0, P, Al, 8, Segs) -> cpp_segs_qname(Segs, Q) ; Q = Q0 ).
cpp_al_term(scoped(Path0, X0), P, Al, scoped(Path, X)) :- is_list(Path0), !, cpp_al_term(Path0, P, Al, Path1), cpp_al_term(X0, P, Al, X), ( cpp_al_path(Path1, P, Al, 8, Path) -> true ; Path = Path1 ).
cpp_al_term([X0|Xs0], P, Al, [X|Xs]) :- !, cpp_al_term(X0, P, Al, X), cpp_al_term(Xs0, P, Al, Xs).
cpp_al_term(T0, P, Al, T) :- T0 =.. [F|As0], cpp_al_term(As0, P, Al, As), T =.. [F|As].
cpp_al_path(Path0, P, Al, K, Path) :- K > 0, ( Path0 = [global|P0] -> true ; P0 = Path0 ), P0 = [A0, _|_], atom(A0), findall(N1-(Segs-R), ( member(al(NP, N, Segs), Al), append(W, [N|R], P0), W \== [], append(Pre, W, NP), ( Path0 \= [global|_], cpp_al_near(W, P, F) -> F == NP ; true ), ( P0 == Path0 -> true ; Pre == [] ), ( append(Pre, _, P) -> length(Pre, N1) ; N1 = -1 ) ), Cs), Cs \== [], keysort(Cs, Cs1), last(Cs1, _-(Sg-Rs)), append(Sg, Rs, P1),
    K1 is K - 1, ( cpp_al_path(P1, P, Al, K1, P2) -> Path = P2 ; Path = P1 ).
%% ... the namespace that the segments before an alias's name are from the place, the innermost around it that has them (1.6.300): `e::n::f()' over e's typedef n, beside another namespace's `namespace e { namespace n = a::n; }', called a::n's f with no word
cpp_al_near(W, P, F) :- length(P, N), between(0, N, J), K is N - J, length(Pre, K), append(Pre, _, P), append(Pre, W, F), catch('$cpp_ns_path'(F), _, fail), !.
%% A CLASS OR A TYPEDEF OF A NAMESPACE THAT HAS THE NAME OF A NAMESPACE, ITS OWN THE FIRST (1.6.214; [basic.lookup.qual]/1: before `::' the namespace that the
%% use's scope sees is meant): `namespace n { struct n { int k; }; n s; } n::n &w = n::s;' was `no_member_type(n,n)', the class n taken for the path's
%% first name. The namespace's name counts as declared where the namespace stands, and the class takes its key, `n.n'
cpp_ns_named_as_ns(Flat, Ps) :- findall(S-Pre, ( member(in(P, _), Flat), P \== c, cpp_ns_named_path(P, NP), append(Pre, [S|_], NP) ), Ns0), sort(Ns0, Ns),
    findall(S-Pre, ( member(S-Pre, Ns), once(( member(in(P, I), Flat), P \== c, ( I = typedef(_, Vs) -> memberchk(var(S, _, _), Vs) ; cpp_ns_tag_item(I, S) ), cpp_ns_named_path(P, NP), NP \== Pre, NP \== [] )) ), Ps).
%% ... a class's member that is defined out of it stands as a block of the class's name, `int n::s = 3;' after `struct n' in a namespace n, and that is no namespace (1.6.300): `n::n::f()' was `no member named 'f' in namespace 'n::n''
cpp_ns_of_class(NP, Flat) :- append(Pre, [S], NP), member(in(P, I), Flat), P \== c, cpp_ns_tag_item(I, S), cpp_ns_named_path(P, Pre), !.
cpp_ns_tag_item(template(_, _, I), N) :- cpp_ns_tag_item(I, N).
cpp_ns_tag_item(I, N) :- ( I = declare(_, base(_, [S])) ; I = declaration(_, _, base(_, [S]), _), \+ ( compound(S), arg(2, S, none) ) ), compound(S), S =.. [F, A|As], memberchk(F, [struct, union, class, enum, enum_class]), ( As = [_] -> N0 = A ; As = [N0|_] ), atom(N0), N0 == N.
cpp_ns_final_name(N, NP, Qs, K) :- ( memberchk(q(Ns, N, NP), Qs), Ns \== bare -> atomic_list_concat([Ns, '.', N], K) ; K = N ).   % a deeper namespace's item of a collided name is `<suffix>.<name>'
%% A NAME OF THE PROGRAM'S NAMESPACE THAT A LIBRARY HEADER DECLARES TOO (0.221; [namespace.qual]/2, [basic.lookup.unqual]):
%% the library keeps the bare name, and each named namespace of the program's that declares it is keyed as a deeper namespace
%% of the program's own is (above), by the shortest suffix of its path that no other path declaring the name ends with, the
%% library's paths among them -- `ns.max', `ns.abs'. Flattened bare, the program's function joined the library's overloads of
%% the name (cpp_fn_ready/1): `std::max(1, 2)' called the program's `ns::max(int, int)' and printed 3 for clang's 2, and
%% `ns::abs(-4)' beside <cstdlib> was `undeclared('abs.int')'. The program's global names and its names in a namespace of the
%% library's (`namespace std { template <> struct hash<K> {...}; }') keep the bare name, as before; an operator's name is no
%% atom here, and operators stay one set, found by their arguments. The headers' ASTs are loaded first, in the include's
%% order, as the registration would (cpp_lib_names_load/1). An unqualified call finds a keyed function through its arguments'
%% classes (cpp_call_adl/4), and a bare use in a namespace nested in the keyed one goes to the key (cpp_lib_outer_body/4)
cpp_lib_quals(Units, Pairs, Qs0, Qs) :-
    cpp_reset('$cpp_ns_libkeyed'/1),
    findall(N, ( member(N-P0, Pairs), P0 \= [std|_] ), Ns0), sort(Ns0, Ns1),
    (   Ns1 == [] -> Qs = Qs0
    ;   cpp_lib_names_load(Units),
        findall(N, ( member(N, Ns1), cpp_lib_declares(N), ( member(N-[_|_], Pairs) -> true ; cpp_lib_entity(N), cpp_glob_plain(Units, N) ) ), Ns),
        (   Ns == [] -> Qs = Qs0
        ;   findall(Q, ( member(Q, Qs0), Q = q(_, QN, _), \+ memberchk(QN, Ns) ), Qs1),
            findall(Q, ( member(N, Ns), cpp_lib_name_quals(N, Pairs, Q0), ( Q0 = q('$own', _, _), \+ cpp_glob_plain(Units, N) -> Q = q(bare, N, []) ; Q = Q0 ) ), Qs2), append(Qs1, Qs2, Qs),
            forall(member(N, Ns), assertz('$cpp_ns_libkeyed'(N))) ) ).
%% each of the program's paths of the name: keyed, or bare where it is global, the library's namespace, or no suffix of it is unique
cpp_lib_name_quals(N, Pairs, Q) :- findall(P, member(N-P, Pairs), PPs), cpp_lib_paths(N, LPs), append(PPs, LPs, All0), sort(All0, All),
    member(P, PPs), ( P = [S|_], S \== std, cpp_ns_unique_suffix(P, All, K) -> Q = q(K, N, P) ; P == [], cpp_lib_entity(N) -> Q = q('$own', N, []) ; Q = q(bare, N, P) ).
%% ... AND A GLOBAL NAME OF THE PROGRAM WHERE THE LIBRARY'S BARE ONE IS AN OBJECT, A CLASS OR AN ALIAS OF A NAMESPACE (1.6.288; [basic.scope.namespace]/1): `int all(std::vector<int> v)'
%% beside <vector> called libc++'s object `std::views::all', a wrong value with no word. Functions of one name join, by their arguments and their origin, as before
%% ... a name that the file declares with no path: `template <> struct std::hash<K>' is the library's
cpp_glob_plain(Units, N) :- member(unit(Is), Units), cpp_own_flat([], Is, F), member(in([], I), F), cpp_glob_named(I, N), !.
cpp_glob_named(template(_, _, I), N) :- cpp_glob_named(I, N).
cpp_glob_named(function(_, _, _, N0, _, _, _), N) :- N0 == N.
cpp_glob_named(declaration(_, _, B, Vs), N) :- ( member(var(N0, _, _), Vs), N0 == N -> true ; cpp_glob_tag(B, N) ).
cpp_glob_named(typedef(_, Vs), N) :- member(var(N0, _, _), Vs), N0 == N.
cpp_glob_named(declare(_, B), N) :- cpp_glob_tag(B, N).
cpp_glob_tag(base(_, [S]), N) :- compound(S), ( S = class(_, N0, _, _) -> true ; S =.. [K, N0|_], memberchk(K, [struct, union, enum, enum_class]) ), ( N0 == N -> true ; N0 = tmpl(N1, _), N1 == N ).
cpp_lib_entity(N) :- cpp_lib_std_typedef(N), !.
cpp_lib_entity(N) :- catch('$cpp_hdr_ast_ns'(N, P), _, fail), P \== c, cpp_ns_named_path(P, [_|_]), catch('$cpp_hdr_ast'(N, I0), _, fail), ( I0 = template(_, _, I) -> true ; I = I0 ), ( I = declaration(_, _, _, [var(_, T, _)|_]), \+ T = fn(_, _, _) ; I = declare(_, _) ; I = typedef(_, _) ), !.
cpp_lib_paths(N, LPs) :- findall(NP, ( catch('$cpp_hdr_ast_ns'(N, P), _, fail), ( P == c -> NP = [] ; cpp_ns_named_path(P, NP) ) ), L0),
    findall(NP, catch('$cpp_ns_libname'(N, NP), _, fail), L1), append(L0, L1, L2), sort(L2, LPs).
cpp_lib_declares(N) :- ( catch('$cpp_hdr_ast_ns'(N, _), _, fail) ; catch('$cpp_ns_libname'(N, _), _, fail) ; cpp_lib_std_typedef(N) ), !.
%% ... A TYPEDEF OF std'S FOR AN INSTANCE OF A TEMPLATE OF ITS OWN, `string', `string_view', `ostream' (1.6.296): the index has no typedefs, and the file's own `struct string { int k; };' beside <string> was `field has incomplete type 'string''
cpp_lib_std_typedef(N) :- atom(N), catch(ccl_typedef_of(N, T), _, fail), nonvar(T), T = base(_, [typedef(X)]), cpp_template_id(X, M, _), atom(M), catch('$cpp_hdr_ast_ns'(M, _), _, fail), !.
%% the names the units' library headers declare: a served or a summarized header's AST loaded, a header flattened in the process
%% and not summarized read for its names ('$cpp_ns_libname')
cpp_lib_names_load(Units) :- cpp_reset('$cpp_ns_libname'/2), forall(member(unit(Is), Units), cpp_lib_names_items(Is)).
cpp_lib_names_items([]).
cpp_lib_names_items([I|Is]) :- cpp_lib_names_item(I), cpp_lib_names_items(Is).
cpp_lib_names_item(include(_, _, file(_, summary, summary(F)))) :- !, cpp_load_ast(F).
cpp_lib_names_item(include(_, _, file(P, preprocessed, unit(Js)))) :- !,
    (   cpp_read_now_summarized(P, F) -> cpp_load_ast(F)
    ;   cpp_own_flat([], Js, Fl), forall(( member(in(Path, I), Fl), catch(once(cpp_index_name(I, N)), _, fail), atom(N), cpp_ns_named_path(Path, NP) ), assertz('$cpp_ns_libname'(N, NP))) ).
cpp_lib_names_item(include(_, _, file(_, raw, unit(Js)))) :- !, cpp_lib_names_items(Js).
cpp_lib_names_item(namespace(_, _, Js)) :- is_list(Js), !, cpp_lib_names_items(Js).
cpp_lib_names_item(_).
%% THE UNIT'S TAG (0.192): a name that is one unit's own -- a closure's (`lambda.K'), a local class's (`N.local_K'), an unnamed
%% namespace's -- carries it, so that two units linked together never share one: a fold of the main file's absolute path, the
%% command line's macros, the configuration and the target, in base 36. The names were the same in every unit and emitted
%% linkonce_odr, so the link kept one unit's `lambda.1' for both, and one unit ran the other's body.
cpp_unit_tag(T) :- ( nb_current('$ccl_src_file', F), atom(F) -> true ; F = '' ),
    (   nb_current('$cpp_utag', tag(F0, T0)), F0 == F -> T = T0
    ;   F == '' -> T = ''
    ;   ( catch(absolute_file_name(F, A), _, fail) -> true ; A = F ), ccl_cmdline_key(CK), ccl_config_key(GK), ccl_target_key(TK),
        atomic_list_concat([A, CK, GK, TK], K), atom_codes(K, Cs), ccl_fold(Cs, 7, 131, S), cpp_tag_digits(S, Ds), atom_codes(T, Ds),
        nb_setval('$cpp_utag', tag(F, T)) ).
cpp_tag_digits(S, [C]) :- S < 36, !, cpp_tag_digit(S, C).
cpp_tag_digits(S, Cs) :- D is S mod 36, S1 is S // 36, cpp_tag_digits(S1, Cs0), cpp_tag_digit(D, C), append(Cs0, [C], Cs).
cpp_tag_digit(D, C) :- ( D < 10 -> C is 48 + D ; C is 87 + D ).
%% AN UNNAMED NAMESPACE IS ITS UNIT'S OWN ([namespace.unnamed]/1: `inline namespace unique {} using namespace unique; namespace
%% unique { body }'; 0.192): it is named `_GLOBAL__N_<tag>' (the unit's tag), a using-directive of it stands after its block, and
%% every name it declares is keyed by its path (cpp_anon_quals/3), so two units' names never meet at the link. It was flattened
%% into its enclosing namespace: two units that each define `namespace { int helper(); }' did not link, two strong definitions.
%% The mangler spells the segment as clang does, `12_GLOBAL__N_1', and such a type's information is internal (ir_rtti_link/2).
%% ONE IN A HEADER OF THE PROGRAM'S OWN has its using-directive after the header's `#include' too (1.6.44): it stood in the
%% header's own items, which the file's lookup does not reach, and a function, an object or a class of it was `use of
%% undeclared identifier' in the file, unless the file had an unnamed namespace of its own
cpp_anon_ns_units(Us0, Us) :- \+ ( member(unit(Is), Us0), cpp_anon_ns_in(Is) ), !, Us = Us0.
cpp_anon_ns_units(Us0, Us) :- cpp_unit_tag(T), ( T == '' -> AN = '_GLOBAL__N_1' ; atom_concat('_GLOBAL__N_', T, AN) ),
    findall(unit(Is1), ( member(unit(Is), Us0), cpp_anon_ns_items(Is, AN, Is1) ), Us).
cpp_anon_ns_in(Is) :- member(I, Is), ( I = namespace(_, anon, _) -> true ; I = namespace(_, _, Js) -> cpp_anon_ns_in(Js) ; I = include(_, _, file(_, raw, unit(Js))) -> cpp_anon_ns_in(Js) ), !.
cpp_anon_ns_items([], _, []).
cpp_anon_ns_items([namespace(L, anon, Js)|Is], AN, [namespace(L, AN, Js1), using(L, namespace(AN))|Is1]) :- !, cpp_anon_ns_items(Js, AN, Js1), cpp_anon_ns_items(Is, AN, Is1).
cpp_anon_ns_items([namespace(L, N, Js)|Is], AN, [namespace(L, N, Js1)|Is1]) :- !, cpp_anon_ns_items(Js, AN, Js1), cpp_anon_ns_items(Is, AN, Is1).
cpp_anon_ns_items([include(L, S, file(F, raw, unit(Js)))|Is], AN, [include(L, S, file(F, raw, unit(Js1)))|Is2]) :- !, cpp_anon_ns_items(Js, AN, Js1), cpp_anon_ns_items(Is, AN, Is1),
    ( cpp_anon_ns_in(Js) -> Is2 = [using(L, namespace(AN))|Is1] ; Is2 = Is1 ).
cpp_anon_ns_items([I|Is], AN, [I|Is1]) :- cpp_anon_ns_items(Is, AN, Is1).
%% EACH DECLARATOR OF A DECLARATION IS A NAME OF ITS NAMESPACE (1.6.172; [dcl.pre]/3, [basic.scope.namespace]/1): an item is
%% indexed by its first declarator's name (cpp_index_name/2), so `namespace n { int a = 1, b = 2; }' keyed `a' alone -- `n::b' was
%% the bare `b', its symbol `b' where clang++'s is `_ZN1n1bE', and one object with the file's own `b'; and the file's `int s1 =
%% 71, u2 = 75;' gave `u2' no name that a namespace's `u2' collides with. A declaration of two declarators or more, at file scope
%% or in a namespace, is one declaration a declarator, in their order, before the names are gathered -- an unnamed type's too, whose
%% text is one type in each, as a named struct's, union's and enumeration's is. One of `auto' that the reader left
%% whole keeps its form: its declarators are compared (cpp_auto_decl_check/3, cpp_auto_ptrs_same/3)
cpp_ns_declarators_units(Us0, Us) :- cpp_reset('$cpp_split'/3), findall(unit(Is1), ( member(unit(Is), Us0), cpp_ns_declarators(Is, Is1) ), Us).
cpp_ns_declarators([], []).
cpp_ns_declarators([namespace(L, N, Js)|Is], [namespace(L, N, Js1)|Is1]) :- !, cpp_ns_declarators(Js, Js1), cpp_ns_declarators(Is, Is1).
cpp_ns_declarators([include(L, S, file(F, raw, unit(Js)))|Is], [include(L, S, file(F, raw, unit(Js1)))|Is1]) :- !, cpp_ns_declarators(Js, Js1), cpp_ns_declarators(Is, Is1).
cpp_ns_declarators([declaration(L, Sto, B, [V1, V2|Vs])|Is], Out) :- cpp_ns_declarators_apart(B, [V1, V2|Vs]), !,
    ( V1 = var(N1, base(_, [typedef(TN)]), _), atom(TN) -> assertz('$cpp_split'(L, N1, [V2|Vs])) ; true ),   % a class template's name among them, which deduces one type (cpp_ctad_one/5)
    findall(declaration(L, Sto, B, [V]), member(V, [V1, V2|Vs]), Ds), append(Ds, Is1, Out), cpp_ns_declarators(Is, Is1).
cpp_ns_declarators([I|Is], [I|Is1]) :- cpp_ns_declarators(Is, Is1).
cpp_ns_declarators_apart(base(_, Ws), Vs) :- is_list(Ws), \+ memberchk(auto, Ws), forall(member(V, Vs), ( V = var(N, _, _), atom(N) )).
%% ... AND IN EACH LATER BLOCK OF ITS NAMESPACE (1.6.165; [namespace.udir]/1, [namespace.unnamed]/1: the directive is a member
%% of the enclosing namespace, in force in its later extensions): `namespace n { namespace { struct Y ... } } namespace n { int
%% use() { Y y; ... } }' and `int n::use() { Y y; ... }' were `variable has incomplete type 'Y'' -- the directive stood after the
%% unnamed block alone and covered the rest of that block's items. Each later block of the namespace begins with it.
cpp_anon_reopen_units(Us0, Us) :- \+ ( member(unit(Is), Us0), cpp_anon_nested_in(Is) ), !, Us = Us0.
cpp_anon_reopen_units(Us0, Us) :- findall(unit(Is1), ( member(unit(Is), Us0), cpp_anon_reopen(Is, [], [], _, Is1) ), Us).
cpp_anon_nested_in(Is) :- member(I, Is),
    (   I = namespace(_, N, Js), is_list(Js) -> ( \+ cpp_anon_seg(N), member(namespace(_, A, _), Js), cpp_anon_seg(A) -> true ; cpp_anon_nested_in(Js) )
    ;   I = include(_, _, file(_, raw, unit(Js))), is_list(Js) -> cpp_anon_nested_in(Js) ), !.
cpp_anon_reopen([], _, S, S, []).
cpp_anon_reopen([namespace(L, N, Js)|Is], P, S0, S, [namespace(L, N, Js2)|Is2]) :- is_list(Js), !, append(P, [N], P1),
    cpp_anon_reopen(Js, P1, S0, S1, Js1),
    ( memberchk(P1-AN, S0) -> Js2 = [using(L, namespace(AN))|Js1] ; Js2 = Js1 ),
    ( \+ memberchk(P1-_, S1), member(namespace(_, A, _), Js), cpp_anon_seg(A) -> S2 = [P1-A|S1] ; S2 = S1 ),
    ( N = inline(_), cpp_anon_inner(Js, IA) -> ( memberchk(P-_, S2) -> S3 = S2 ; S3 = [P-IA|S2] ), Is2 = [using(L, namespace(IA))|Is1] ; S3 = S2, Is2 = Is1 ),   % an inline namespace's (1.6.196)
    cpp_anon_reopen(Is, P, S3, S, Is1).
cpp_anon_reopen([include(L, Sy, file(F, raw, unit(Js)))|Is], P, S0, S, [include(L, Sy, file(F, raw, unit(Js1)))|Is1]) :- is_list(Js), !,
    cpp_anon_reopen(Js, P, S0, S1, Js1), cpp_anon_reopen(Is, P, S1, S, Is1).
cpp_anon_reopen([I|Is], P, S0, S, [I|Is1]) :- cpp_anon_reopen(Is, P, S0, S, Is1).
%% ... AND ONE OF AN INLINE NAMESPACE IN THE SCOPE THAT HOLDS THAT ONE (1.6.196; [namespace.def]/7, the inline namespace's names are the enclosing
%% one's): `namespace w { inline namespace v4 { namespace { struct S { ... }; } } int u() { S s; ... } }' was `variable has incomplete type 'S''
cpp_anon_inner(Js, A) :- member(namespace(_, N, Ks), Js), ( cpp_anon_seg(N) -> A = N ; N = inline(_), is_list(Ks), cpp_anon_inner(Ks, A) ), !.
cpp_anon_quals(Pairs, Qs0, Qs) :-
    findall(Q, ( member(Q, Qs0), \+ ( Q = q(bare, _, P), cpp_anon_ns_path(P) ) ), Qs1),
    findall(q(Ns, N, P), ( member(N-P, Pairs), cpp_anon_ns_path(P), \+ ( member(q(X, N, P), Qs1), X \== bare ), atomic_list_concat(P, '.', Ns) ), Qs2),
    append(Qs1, Qs2, Qs).
cpp_anon_ns_path(P) :- member(S, P), cpp_anon_seg(S), !.
cpp_anon_seg(S) :- atom(S), sub_atom(S, 0, 11, _, '_GLOBAL__N_').
%% A DEFINITION BY A NAME THAT BEGINS WITH NAMESPACES (0.166; [namespace.memdef]/2, [class.mfct]/2): `int n::f() {...}',
%% `int n::g = 5;', `int n::C::m() const {...}', `n::C::C() : v(4) {}', `n::C::~C() {}', `int n::C::count = 3;' written
%% outside namespace n are members of n (and of its class C), their names looked up in n. Each such item is moved into a
%% block of its namespaces, the qualifier's namespace segments taken off (`namespace n { int C::m() const {...} }'), so
%% that the namespaces' paths, the index, the keys and the desugaring take it as the definition it is. The qualifier was
%% taken whole: a function or a variable reached the lowering as `member_of_class(scoped([n], f))', and a member's
%% definition was noted under its class's name at file scope beside n's class, the two collided, n's class was keyed
%% `n.C' and the definitions named a class nothing defined. A class's or a variable template's specialization keeps its
%% road (qualspec.cpp, ccl_flat_quals); a segment is a namespace where the program's units open one of that name.
cpp_qual_members_in_ns(Units0, Units) :-
    findall(S, ( member(unit(Is), Units0), cpp_own_flat([], Is, F), member(in(P, _), F), P \== c, member(S, P), ( atom(S) ; S = inline(_) ) ), Ns0), sort(Ns0, Ns),
    ( Ns == [] -> Units = Units0 ; findall(N-P, ( member(unit(Is), Units0), cpp_own_flat([], Is, F), member(in(P, template(_, [_|_], I)), F), cpp_tmpl_names(I, N) ), NPs0), sort(NPs0, NPs), findall(N, ( append(_, [N-_, N-_|_], NPs) ), Cs), nb_setval('$cpp_qual_twice', Cs),
        findall(R, ( member(unit(Is), Units0), cpp_own_flat([], Is, F), member(in(P, I), F), P \== c, cpp_qual_tag(I, S), ( memberchk(S, Ns) ; memberchk(inline(S), Ns) ), ( R = c(S, P) ; cpp_qual_enum(I), R = e(S, P) ) ), Ts0), sort(Ts0, Ts),
        ( Ts == [] -> nb_setval('$cpp_qual_tags', []) ; findall(n(P, S), ( member(unit(Is), Units0), cpp_own_flat([], Is, F), member(in(P1, _), F), P1 \== c, append(P, [S|_], P1) ), Ps0), sort(Ps0, Ps), append(Ts, Ps, TPs), nb_setval('$cpp_qual_tags', TPs) ), nb_setval('$cpp_qual_at', []),
        findall(unit(Is1), ( member(unit(Is), Units0), cpp_qual_items(Is, Ns, Is1) ), Units) ).
%% ... A CLASS OF THE PLACE, OR OF A NAMESPACE AROUND IT, THAT HAS A NAMESPACE'S NAME IS WHAT A QUALIFIED DECLARATOR BEGINS WITH (1.6.300; [basic.lookup.unqual]/1): `int n::s = 3;' after b's own `struct n' beside an a::n was
%% a name of a namespace b::n, `undefined reference to `b.n.s'', in every version. The innermost scope that has the name tells
cpp_qual_enum(I) :- ( I = declare(_, B) ; I = declaration(_, _, B, _) ), nonvar(B), B = base(_, [X]), ( X = enum(_, _) ; X = enum_class(_, _) ), !.
cpp_qual_tag(declare(_, B), S) :- cpp_lk_tag_name(B, S), atom(S).
cpp_qual_tag(declaration(_, _, B, _), S) :- cpp_lk_tag_name(B, S), atom(S).
cpp_qual_tag(template(_, _, I), S) :- cpp_qual_tag(I, S).
cpp_qual_tag(typedef(_, Vs), S) :- is_list(Vs), member(var(S, _, _), Vs), atom(S).
cpp_qual_hidden(S) :- nb_current('$cpp_qual_tags', Ts), Ts = [_|_], memberchk(c(S, _), Ts), nb_getval('$cpp_qual_at', P), length(P, N), between(0, N, J), K is N - J, length(Pre, K), append(Pre, _, P), ( memberchk(c(S, Pre), Ts) -> ! ; ( memberchk(n(Pre, S), Ts) ; memberchk(n(Pre, inline(S)), Ts) ) -> !, fail ).
%% a class's or a variable template's name, which another namespace may have too: a qualified specialization of such a one is its namespace's (1.6.214): `template <> struct n::A<char> {
%% ... };' beside the file's own A specialized that one, with no word, in every version
cpp_tmpl_names(declare(_, base(_, [S])), N) :- compound(S), ( S = class(_, N, _, _) ; S = struct(N, _) ; S = union(N, _) ), atom(N), !.
cpp_tmpl_names(declaration(_, _, _, [var(N, T, _)]), N) :- atom(N), T \= fn(_, _, _).
cpp_qual_twice(tmpl(N, _)) :- atom(N), nb_current('$cpp_qual_twice', Cs), memberchk(N, Cs).
cpp_qual_items([], _, []).
cpp_qual_items([namespace(L, N, Js)|Is], Ns, [namespace(L, N, Js1)|Is1]) :- !, nb_getval('$cpp_qual_at', P), append(P, [N], P1), nb_setval('$cpp_qual_at', P1), cpp_qual_items(Js, Ns, Js1), nb_setval('$cpp_qual_at', P), cpp_qual_items(Is, Ns, Is1).
cpp_qual_items([include(L, S, file(F, raw, unit(Js)))|Is], Ns, [include(L, S, file(F, raw, unit(Js1)))|Is1]) :- !, cpp_qual_items(Js, Ns, Js1), cpp_qual_items(Is, Ns, Is1).
cpp_qual_items([I|Is], Ns, [I1|Is1]) :- ( cpp_qual_item(I, Ns, Pre, I0), Pre \== [], arg(1, I, L), integer(L) -> cpp_ns_wrap(Pre, L, I0, I1) ; I1 = I ), cpp_qual_items(Is, Ns, Is1).
cpp_qual_item(template(L, TPs, I), Ns, Pre, template(L, TPs, I1)) :- ( I = declare(L1, base(B, [S])), compound(S), S =.. [K|As0], append(As1, [scoped(Q, T)|As2], As0), length(As1, NA), NA < 2 ; I = declaration(L1, Sto, VT, [var(scoped(Q, T), VT1, V)]) ), nonvar(T), ( cpp_qual_twice(T) -> true ; atom(T), I = declare(_, _) ), !, cpp_ns_split(Q, Ns, Pre, []),
    ( I = declare(_, _) -> append(As1, [T|As2], As3), S1 =.. [K|As3], I1 = declare(L1, base(B, [S1])) ; I1 = declaration(L1, Sto, VT, [var(T, VT1, V)]) ).
cpp_qual_item(template(L, TPs, I), Ns, Pre, template(L, TPs, I1)) :- !, cpp_qual_item(I, Ns, Pre, I1), I1 \= declaration(_, _, _, _).
%% ... AND A CLASS OR AN ENUMERATION, `struct a::W { ... };' and `template <class T> struct a::W { ... };' of one that a declares (1.6.282; [class.pre]/3): `no struct named 'W' in namespace 'a'', and `implicit
%% instantiation of undefined template', valid programs
cpp_qual_item(declare(L1, base(B, [S])), Ns, Pre, declare(L1, base(B, [S1]))) :- compound(S), S =.. [K|As0], append(As1, [scoped(Q, T)|As2], As0), length(As1, NA), NA < 2, atom(T), !,
    cpp_ns_split(Q, Ns, Pre, Rest), ( Rest == [] -> T1 = T ; T1 = scoped(Rest, T) ), append(As1, [T1|As2], As3), S1 =.. [K|As3].
cpp_qual_item(function(L, Sto, Ret, scoped(Q, M), Ps, V, B), Ns, Pre, function(L, Sto, Ret, M1, Ps, V, B)) :- !, cpp_ns_split(Q, Ns, Pre, Rest), ( Rest == [] -> M1 = M ; M1 = scoped(Rest, M) ).
cpp_qual_item(declaration(L, Sto, T, [var(scoped(Q, N), VT, I)]), Ns, Pre, declaration(L, Sto, T, [var(N1, VT, I)])) :- !, atom(N), cpp_ns_split(Q, Ns, Pre, Rest), ( Rest == [] -> N1 = N ; N1 = scoped(Rest, N) ).
cpp_qual_item(ctor_def(L, scoped(Q, C), Qs, Ps, In, B), Ns, Pre, ctor_def(L, C1, Qs, Ps, In, B)) :- !, cpp_ns_split(Q, Ns, Pre, Rest), ( Rest == [] -> C1 = C ; C1 = scoped(Rest, C) ).
cpp_qual_item(dtor_def(L, scoped(Q, C), Qs, B), Ns, Pre, dtor_def(L, C1, Qs, B)) :- cpp_ns_split(Q, Ns, Pre, Rest), ( Rest == [] -> C1 = C ; C1 = scoped(Rest, C) ).
%% the leading segments that name the program's namespaces, each as its namespace was opened (`inline(N)' for an inline one)
cpp_ns_split([S|Ss], Ns, [G|Pre], Rest) :- atom(S), \+ cpp_qual_hidden(S), ( memberchk(S, Ns) -> G = S ; memberchk(inline(S), Ns) -> G = inline(S) ), !, cpp_ns_split_(Ss, Ns, Pre, Rest).
cpp_ns_split(Rest, _, [], Rest).
cpp_ns_split_([S|Ss], Ns, [G|Pre], Rest) :- atom(S), ( memberchk(S, Ns) -> G = S ; memberchk(inline(S), Ns) -> G = inline(S) ), !, cpp_ns_split_(Ss, Ns, Pre, Rest).
cpp_ns_split_(Rest, _, [], Rest).
cpp_ns_wrap([], _, I, I).
cpp_ns_wrap([G|Gs], L, I, namespace(L, G, [I1])) :- cpp_ns_wrap(Gs, L, I, I1).
cpp_alias_name_in(T, A) :- compound(T), ( T = using(_, namespace_alias(A0, _)) -> A = A0 ; T =.. [_|Xs], member(X, Xs), cpp_alias_name_in(X, A) ).
cpp_own_flat(_, [], []).
cpp_own_flat(P, [include(_, _, file(_, raw, unit(Js)))|Is], Flat) :- !, cpp_own_flat(P, Js, F1), cpp_own_flat(P, Is, F2), append(F1, F2, Flat).
cpp_own_flat(P, [namespace(_, N, Js)|Is], Flat) :- !, cpp_ns_path(P, N, P1), cpp_own_flat(P1, Js, F1), cpp_own_flat(P, Is, F2), append(F1, F2, Flat).
cpp_own_flat(P, [extern_c(_, _)|Is], Flat) :- !, cpp_own_flat(P, Is, Flat).
cpp_own_flat(P, [I|Is], [in(P, I)|Flat]) :- cpp_own_flat(P, Is, Flat).
cpp_ns_path(P, N, P1) :- ( atom(N), N \== anon -> append(P, [N], P1) ; N = inline(_) -> append(P, [N], P1) ; P1 = P ).
cpp_ns_item_path(P, I, PI) :- ( '$cpp_ns_names'(Ns) -> ccl_item_ns_path(P, I, Ns, PI) ; PI = P ).
cpp_ns_rewrite_units([], _, []).
cpp_ns_rewrite_units([unit(Is)|Us], Qs, [unit(Is1)|Us1]) :- cpp_reset('$cpp_ns_seen'/2), cpp_reset('$cpp_dir_had'/5), cpp_reset('$cpp_dir_cur'/3), cpp_reset('$cpp_ns_dir'/2), cpp_ns_dirs(Is, []), cpp_ns_rewrite_items(Is, [], Qs, Is1), cpp_ns_rewrite_units(Us, Qs, Us1).
cpp_ns_rewrite_items([], _, _, []).
cpp_ns_rewrite_items([namespace(L, N, Js)|Is], P, Qs, [namespace(L, N, Js1)|Is1]) :- !, cpp_ns_opened(N, P), cpp_ns_path(P, N, P1), cpp_ns_rewrite_items(Js, P1, Qs, Js1), cpp_ns_rewrite_items(Is, P, Qs, Is1).
cpp_ns_rewrite_items([include(L, S, file(F, raw, unit(Js)))|Is], P, Qs, [include(L, S, file(F, raw, unit(Js1)))|Is1]) :- !, cpp_ns_rewrite_items(Js, P, Qs, Js1), cpp_ns_rewrite_items(Is, P, Qs, Is1).
cpp_ns_rewrite_items([using(L, namespace_alias(N, Q))|Is], P, Qs, [using(L, namespace_alias(N, Q))|Is1]) :- cpp_ns_named_path(P, NP), cpp_alias_segs(Q, NP, Qs, Segs), !,
    cpp_ns_alias_subst(Is, N, Segs, Is0), cpp_ns_rewrite_items(Is0, P, Qs, Is1).   % a namespace alias at file or namespace scope: the items after it (1.6.21)
%% ... BUT A USING-DECLARATION OF A NAME THAT ITS SCOPE DECLARES TOO JOINS THE TWO SETS (1.6.71; [namespace.udecl]/1, [over.match]/1):
%% `using N::f;' beside the file's `int f(int, int)' renamed every later `f' to N's key, so `f(1, 2)' was refused `no matching
%% function for call to 'f'', where clang++ calls the file's; the scope's own key and the declaration's are one set at a bare call
%% ('$cpp_using_join'/2, which cpp_adl_joined/4 ranks as it ranks an argument's namespace's)
cpp_ns_rewrite_items([using(L, U)|Is], P, Qs, [using(L, U)|Is1]) :- U = name(scoped(_, N)), atom(N), cpp_ns_named_path(P, NP), memberchk(q(Ns0, N, NP), Qs),
    cpp_using_map(U, NP, Qs, [N-K0]), !, cpp_ns_unbare(K0, K), ( Ns0 == bare -> KS = N ; atomic_list_concat([Ns0, '.', N], KS) ),
    cpp_uj_join(N, KS, K), ( '$cpp_udecl'(KS, K) -> true ; assertz('$cpp_udecl'(KS, K)) ), cpp_ns_rewrite_items(Is, P, Qs, Is1).
%% ... AND SO DOES A FILE'S USING-DIRECTIVE OF A NAME THAT THE FILE DECLARES TOO (1.6.196; [namespace.udir]/6, /7): `using namespace a; int h(int);' beside
%% `namespace a { int h(); }' has both at `h()', which was refused `no matching function for call to 'h''
cpp_ns_rewrite_items([using(L, U)|Is], P, Qs, [using(L, U)|Is1]) :- U = namespace(_), cpp_ns_named_path(P, []), cpp_using_map(U, [], Qs, Map0), findall(N-K, ( member(N-K, Map0), memberchk(q(bare, N, []), Qs) ), Js), Js \== [], !, subtract(Map0, Js, Map),
    forall(member(N-K, Js), cpp_uj_join(N, N, K)),
    cpp_ns_using_seen(U, [], Qs), cpp_dir_sets(U, [], Qs, Map, MapS, Own), ( MapS == [] -> Is7 = Is ; cpp_using_rename(Is, MapS, P, Qs, Is7) ), cpp_dir_own_uses(Own, Is7, P, Qs, Is0), cpp_ns_rewrite_items(Is0, P, Qs, Is1).
%% ... AND TWO USING-DECLARATIONS OF ONE FUNCTION'S NAME IN ONE SCOPE ARE ONE SET (1.6.214, cpp_using_sets/4): the items between them have the first's, those
%% after the second the two. '$cpp_using_had'(Path, Name, Keys) holds what the scope's using-declarations brought so far
cpp_ns_rewrite_items([using(L, U)|Is], P, Qs, [using(L, U)|Is1]) :- U = name(scoped(P0, N)), atom(N), cpp_ns_named_path(P, NP), cpp_using_fn_key(P0, N, NP, Qs, K),
    ( retract('$cpp_using_had'(NP, N, Ks0)) -> true ; Ks0 = [] ), ( memberchk(K, Ks0) -> Ks = Ks0 ; append(Ks0, [K], Ks) ), assertz('$cpp_using_had'(NP, N, Ks)),
    ( append(Is2, [I2|Is3], Is), I2 = using(_, name(scoped(_, N2))), N2 == N -> true ; Is2 = Is, Is3 = none ), ( Ks = [_, _|_] -> true ; Is3 \== none ), !,
    (   Ks = [K1, _|_] -> cpp_uj_name(Ks, N, SN), cpp_using_rename(Is2, [N-SN], P, Qs, Is5) ; Ks = [K1], ( K1 == N -> Is5 = Is2 ; cpp_using_rename(Is2, [N-K1], P, Qs, Is5) ) ),
    ( Is3 == none -> Is6 = Is5 ; append(Is5, [I2|Is3], Is6) ), cpp_ns_rewrite_items(Is6, P, Qs, Is1).
cpp_ns_rewrite_items([using(L, U)|Is], P, Qs, [using(L, U)|Is1]) :- cpp_ns_named_path(P, NP), cpp_using_map(U, NP, Qs, Map0), ( Map0 \== [] -> true ; U = namespace(Qd), cpp_dir_brings(Qd, NP, Qs, [_|_]) ), !,
    findall(N-K, ( member(N-K, Map0), cpp_dir_hidden(U, NP, N, K, Qs) ), Hs), subtract(Map0, Hs, MapH), cpp_dir_sets(U, NP, Qs, MapH, Map, Own), cpp_dir_before(Hs, Is, P, Qs, Is9),
    cpp_ns_using_seen(U, NP, Qs), ( Map == [] -> Is7 = Is9 ; cpp_using_rename(Is9, Map, P, Qs, Is7) ), cpp_dir_own_uses(Own, Is7, P, Qs, Is0), cpp_ns_rewrite_items(Is0, P, Qs, Is1).   % a using-declaration or -directive at file or namespace scope: the items after it (0.139)
cpp_ns_rewrite_items([I|Is], P, Qs0, [I3|Is1]) :- cpp_ns_seen_note(I, P), ( I = using(_, U), cpp_ns_named_path(P, UP) -> cpp_ns_using_seen(U, UP, Qs0) ; true ), cpp_ns_not_late(P, Qs0, Qs),
    (   I = typedef(TL0, TVs0), ( cpp_ns_union_name(I, _) -> true ; cpp_ns_enum_name(I, _) ) -> cpp_ns_item_path(P, I, PI), cpp_ns_td_vars(TVs0, Qs, PI, TVs1), I1 = typedef(TL0, TVs1)
    ;   catch(once(cpp_index_name(I, N)), _, fail), cpp_ns_item_path(P, I, PI), cpp_index_key(Qs, PI, N, K), K \== N, cpp_qualify_item(N, K, I, I1) -> true
    ;   cpp_ns_guide_name(I, N), cpp_index_key(Qs, P, N, K), K \== N, cpp_qualify_item(N, K, I, I1) -> true
    ;   cpp_ns_enum_name(I, _), cpp_ns_item_path(P, I, PI), cpp_qualify_enum(Qs, PI, I, I1) -> true
    ;   cpp_ns_union_name(I, N), cpp_ns_item_path(P, I, PI), cpp_index_key(Qs, PI, N, K), K \== N, cpp_qualify_item(N, K, I, I1) -> true
    ;   I = typedef(TL, [var(TN, TT, TX)]), atom(TN), cpp_index_key(Qs, P, TN, TK), TK \== TN -> I1 = typedef(TL, [var(TK, TT, TX)])
    ;   I1 = I ),
    ( cpp_ns_named_path(P, NP0) -> nb_setval('$cpp_nsrw_at', at(NP0)), cpp_using_blocks(I1, NP0, Qs, I10) ; I10 = I1 ),   % ... and in a block, the statements after it (0.139); before the namespace's own names (1.6.214): `namespace o { int v = 1; int use() { using in::v; return v; } }' was o's v
    cpp_qualify_body(Qs, P, I10, I20), cpp_lib_outer_body(Qs, P, I20, I30), ( nb_getval('$cpp_ns_bared', yes) -> cpp_ns_unbare(I30, I3) ; I3 = I30 ),
    cpp_ns_rewrite_items(Is, P, Qs0, Is1).
%% ... A DEDUCTION GUIDE IS ITS NAMESPACE'S CLASS TEMPLATE'S (1.6.289; [temp.deduct.guide]/3): `template <class T> W(T, int) -> W<long>;' in one namespace and another W's guide in another were one set,
%% and the first of them gave each W its type, with no word
cpp_ns_guide_name(template(_, _, I), N) :- !, cpp_ns_guide_name(I, N).
cpp_ns_guide_name(deduction_guide(_, N, _, _), N) :- atom(N).
%% ... the names that such a using brought, bare again once the namespaces' own are written
cpp_ns_unbare(A, B) :- atom(A), !, ( sub_atom(A, 0, 6, _, '$bare.') -> sub_atom(A, 6, _, 0, B) ; B = A ).
cpp_ns_unbare(T, T) :- \+ compound(T), !.
cpp_ns_unbare(T, T1) :- T =.. [F|As], cpp_ns_unbare_l(As, Bs), T1 =.. [F|Bs].
cpp_ns_unbare_l([], []).
cpp_ns_unbare_l([A|As], [B|Bs]) :- cpp_ns_unbare(A, B), cpp_ns_unbare_l(As, Bs).
%% A NAME THAT ITS NAMESPACE DECLARES FURTHER ON IS THE OUTER ONE (1.6.196; [basic.lookup.unqual]/4: declared before its use): `enum { A = 1 };
%% int v = 2; namespace n { int k() { return A * 100 + v; } enum { A = 9 }; int v = 7; }' was 907 for clang++'s 102, with no word --
%% each bare use in the namespace was its own name's key, wherever the declaration stood. '$cpp_ns_seen'(Name, Path) holds what the
%% unit's items declared up to this one, itself among them; an enumerator's, an object's or a type's key is left out for an item
%% before its declaration where an enclosing scope's name is declared already (cpp_ns_not_late/3). A function's name keeps the
%% road of the calls (1.6.72, cpp_seen_cands/3), and a name that no outer scope has, its key
%% ... a typedef that defines its tag (1.6.214): the tag and the typedef's name each by its key, `typedef struct { int v; } P;' in two namespaces
cpp_ns_td_vars([], _, _, []).
cpp_ns_td_vars([var(N0, T0, X)|Vs0], Qs, P, [var(N, T, X)|Vs]) :- ( atom(N0), cpp_index_key(Qs, P, N0, N1) -> N = N1 ; N = N0 ),
    cpp_ns_td_tag(T0, Qs, P, T), cpp_ns_td_vars(Vs0, Qs, P, Vs).
cpp_ns_td_tag(T, _, _, T) :- \+ compound(T), !.
cpp_ns_td_tag(T0, Qs, P, T) :- T0 =.. [F, N0, B0], memberchk(F, [struct, union, enum]), !, ( atom(N0), N0 \== anon, cpp_index_key(Qs, P, N0, N1) -> N = N1 ; N = N0 ),
    ( F == enum, is_list(B0) -> findall(X, ( member(X0, B0), cpp_qualify_enumerator(Qs, P, X0, X) ), B) ; cpp_ns_td_tag(B0, Qs, P, B) ), T =.. [F, N, B].
cpp_ns_td_tag(T0, Qs, P, T) :- T0 =.. [F|As0], cpp_ns_td_tags(As0, Qs, P, As), T =.. [F|As].
cpp_ns_td_tags([], _, _, []).
cpp_ns_td_tags([A0|As0], Qs, P, [A|As]) :- cpp_ns_td_tag(A0, Qs, P, A), cpp_ns_td_tags(As0, Qs, P, As).
cpp_ns_seen_note(I, P) :- cpp_ns_named_path(P, NP), findall(N, cpp_ns_declares_now(I, N), Ns), forall(( member(N, Ns), \+ '$cpp_ns_seen'(N, NP) ), assertz('$cpp_ns_seen'(N, NP))), !.
cpp_ns_seen_note(_, _).
%% ... a namespace's name, from its first block on (1.6.283; [basic.scope.pdecl]/12): `p::f()' in p::r before r's own `struct p' or `namespace p' is the outer p's
cpp_ns_opened(N0, P) :- ( N0 = inline(N) -> true ; N = N0 ), ( atom(N), N \== anon, cpp_ns_named_path(P, NP), \+ '$cpp_ns_seen'(N, NP) -> assertz('$cpp_ns_seen'(N, NP)) ; true ).
cpp_ns_using_seen(U, NP, Qs) :- ( cpp_using_names(U, NP, Qs, Ns) -> forall(( member(N, Ns), \+ '$cpp_ns_seen'(N, NP) ), assertz('$cpp_ns_seen'(N, NP))) ; true ).   % ... and what a using-directive or -declaration brings into its scope (1.6.196)
cpp_ns_declares_now(I, N) :- catch(once(cpp_index_name(I, N)), _, fail), atom(N).
cpp_ns_declares_now(I, N) :- cpp_ns_enum_name(I, N), atom(N).
cpp_ns_declares_now(declaration(_, _, _, Vs), N) :- member(var(N, _, _), Vs), atom(N).
cpp_ns_declares_now(typedef(_, Vs), N) :- member(var(N, _, _), Vs), atom(N).
cpp_ns_declares_now(declare(_, base(_, [S])), N) :- compound(S), arg(1, S, N), atom(N).
cpp_ns_declares_now(template(_, _, I), N) :- cpp_ns_declares_now(I, N).
cpp_ns_not_late(P, Qs0, Qs) :- cpp_ns_named_path(P, NP), NP \== [], findall(N-P0, ( member(q(Ns, N, P0), Qs0), Ns \== bare, append(P0, _, NP), P0 \== [], \+ '$cpp_ns_seen'(N, P0), cpp_ns_outer_seen(P0, N) ), Ls), Ls \== [], !,
    findall(Q, ( member(Q, Qs0), Q = q(_, N, P1), \+ memberchk(N-P1, Ls) ), Qs).
cpp_ns_not_late(_, Qs, Qs).
cpp_ns_outer_seen(P0, N) :- append(P1, [_|_], P0), '$cpp_ns_seen'(N, P1), !.
%% A BARE USE OF A KEYED NAME IN A NAMESPACE NESTED IN ONE THAT DECLARES IT (0.221; [basic.lookup.unqual]/4, cpp_lib_quals/4):
%% C++'s search goes from the use's namespace out, and the innermost enclosing namespace that declares the name is the one found
%% -- `max(a, b)' inside `ns::detail' is `ns::max', which was the library's bare one. Since 0.233 a name two of the program's
%% namespaces declare too: `helper(5)' inside `b::c' is `b::helper', which was the global one, keeping the bare name. A name
%% declared in the use's own namespace is cpp_qualify_body/4's
cpp_lib_outer_body(Qs, P, I, I1) :- cpp_ns_named_path(P, NP), NP \== [], findall(N-K, cpp_lib_outer_key(Qs, NP, N, K), Map0), sort(Map0, Map), Map \== [], !, cpp_rename_names(I, Map, I1).
cpp_lib_outer_body(_, _, I, I).
cpp_lib_outer_key(Qs, NP, N, K) :- member(q(_, N, _), Qs), \+ memberchk(q(_, N, NP), Qs),
    findall(L-Ns, ( member(q(Ns, N, P0), Qs), P0 \== NP, append(P0, _, NP), length(P0, L) ), LNs), LNs \== [],
    msort(LNs, S), last(S, _-Ns), Ns \== bare, atomic_list_concat([Ns, '.', N], K).
%% A USING-DECLARATION OR A USING-DIRECTIVE OVER COLLIDED NAMES (0.139; [namespace.udecl], [namespace.udir]): two namespaces of
%% the program declare one name, the outermost keeps it bare and the other's is keyed `<ns>.<name>' (above), so a bare use is the
%% bare one's. `using b::f;' and `using namespace b;' make b's names the ones a bare use finds in the rest of their scope: the
%% names they bring that were keyed are renamed to their keys in the items or statements that follow (cpp_using_map/4: the
%% declaration's or the directive's namespace found from the scope's own outwards, as a qualified name is, cpp_abs_ns_path).
%% `using b::f; ... f()' called a::f, and `using namespace b; S s; g(2)' was a's S and a's g, silent wrong answers.
%% ... A DIRECTIVE'S NAME IS HIDDEN BY ONE OF THE NAMESPACE THAT IT STANDS IN, OR OF ONE AROUND THAT DOES NOT HOLD THE OTHER ([namespace.udir]/6, [basic.lookup.unqual]/1; 1.6.214): `namespace k { using
%% namespace n; int x = 9; int u() { return x; } }' read n's x, WITH NO WORD. Its names are as if declared in the nearest namespace that encloses both. Those of the items before the declaration keep the other's
cpp_dir_hidden(namespace(_), NP, N, K, Qs) :- NP \== [], member(q(Ns, N, C), Qs), Ns \== bare, atomic_list_concat([Ns, '.', N], K), !, member(q(_, N, P0), Qs), append(P0, _, NP), P0 \== [], \+ append(P0, _, C), !.
cpp_dir_declares(I, N) :- catch(cpp_index_name(I, N0), _, fail), N0 == N, !.
cpp_dir_declares(typedef(_, Vs), N) :- is_list(Vs), member(var(N0, _, _), Vs), N0 == N, !.
cpp_dir_declares(I, N) :- ( I = declare(_, base(_, [E])) ; I = declaration(_, _, base(_, [E]), _) ; I = typedef(_, [var(_, base(_, [E]), _)|_]) ), compound(E), E =.. [enum, _, Es], is_list(Es), member(enumerator(N0, _), Es), N0 == N, !.
cpp_dir_before([], Is, _, _, Is).
cpp_dir_before([N-K|Hs], Is, P, Qs, Js) :- ( append(Pre, [I|Post], Is), cpp_dir_declares(I, N) -> ( Pre == [] -> Is1 = Is ; cpp_using_rename(Pre, [N-K], P, Qs, Pre1), append(Pre1, [I|Post], Is1) ) ; cpp_ns_named_path(P, NP), '$cpp_ns_seen'(N, P0), P0 \== [], append(P0, _, NP) -> Is1 = Is ; cpp_using_rename(Is, [N-K], P, Qs, Is1) ), cpp_dir_before(Hs, Is1, P, Qs, Js).
cpp_using_map(name(scoped(Path, N)), NP, Qs, [N-K]) :- atom(N), cpp_abs_ns_path(Path, N, NP, Qs, Cand), memberchk(q(Ns, N, Cand), Qs), Ns \== bare, !, atomic_list_concat([Ns, '.', N], K).
cpp_using_map(name(scoped(Path, N)), NP, Qs, [N-K]) :- atom(N), NP \== [], ( Path == [global] -> memberchk(q(bare, N, []), Qs) ; cpp_abs_ns_path(Path, N, NP, Qs, Cand), memberchk(q(bare, N, Cand), Qs) ), member(q(Ns, N, P0), Qs), Ns \== bare, append(P0, _, NP), !, atom_concat('$bare.', N, K), nb_setval('$cpp_ns_bared', yes).   % one that keeps the bare name, brought where a namespace around has a name of it (1.6.214): `namespace o { int v; int m() { using ::v; return v; } }' was o's
cpp_using_map(namespace(Q), NP, Qs, Map) :- cpp_using_ns_segs(Q, Segs), Segs \== [], cpp_using_cand(Segs, NP, Qs, Cand),
    cpp_dir_closure([Cand], [], Cs), findall(N-K, ( member(C, Cs), member(q(Ns, N, C), Qs), Ns \== bare, atomic_list_concat([Ns, '.', N], K) ), Map0), cpp_dir_spaces(Cs, NP, Map1), append(Map0, Map1, Map), !.
cpp_using_map(_, _, _, []).
%% ... AND THE NAMESPACES THAT IT HOLDS ([namespace.udir]/2: the names of the nominated namespace, a nested namespace's among them; 1.6.218): `using namespace n2;
%% in::f()' over an n1::in and an n2::in called n1's f, with no word. A path that begins with such a name begins with its whole path, '$nsp'(Name)-Path, where another
%% namespace of the name stands elsewhere, and none in the scopes around the directive
cpp_dir_spaces(Cs, NP, Map) :- findall('$nsp'(S)-P, ( member(C, Cs), '$cpp_ns_path'(P), append(C, [S], P), \+ \+ ( '$cpp_ns_path'(P2), last(P2, S), P2 \== P ), \+ ( append(Pre, _, NP), append(Pre, [S], P3), '$cpp_ns_path'(P3) ) ), Map).
%% ... BUT NOT INSIDE A LATER NAMESPACE THAT DECLARES THE NAME ITSELF (1.6.196; [basic.lookup.unqual]/1: the search ends at the first scope that
%% declares it): `namespace { int f(int) { return 2; } } namespace out { namespace { int f(int) { return 12; } } int go() { return f(1); } }' and
%% `using namespace lib;' before a `namespace out' of its own `f' gave lib's `f' in `out', silent wrong answers. Such a namespace, one whose
%% unnamed or inline namespace declares the name or whose own using-directive or using-declaration brings it, keeps the name for itself
%% from its declaration on: a use before it, in the namespace's items above, is the directive's name still ([basic.lookup.unqual]/4), so the
%% names it declares later wait in Own until the item that declares them; Sn holds what the walk saw declared, a path and a name each
cpp_using_rename(Is, Map, P, Qs, Is1) :- cpp_using_rename(Is, Map, [], P, Qs, [], _, Is1).
cpp_using_rename([], _, _, _, _, Sn, Sn, []).
cpp_using_rename([namespace(L, N, Js)|Is], Map, Own, P, Qs, S0, S, [namespace(L, N, Js1)|Is1]) :- is_list(Js), !, cpp_ns_path(P, N, P1), cpp_ns_named_path(P1, NP1), append(Map, Own, Map0),
    findall(M-K, ( member(M-K, Map0), \+ cpp_ns_own_item(N, M, NP1, Js, Qs) ), Map1),
    findall(M-K, ( member(M-K, Map0), \+ memberchk(M-K, Map1), \+ cpp_using_seen(M, NP1, S0) ), Own1),
    cpp_using_rename(Js, Map1, Own1, P1, Qs, S0, S1, Js1), findall(M-K, ( member(M-K, Own), \+ ( cpp_ns_named_path(P, NP), cpp_using_seen(M, NP, S1) ) ), Own2), cpp_using_rename(Is, Map, Own2, P, Qs, S1, S, Is1).
cpp_using_rename([include(L, Y, file(F, raw, unit(Js)))|Is], Map, Own, P, Qs, S0, S, [include(L, Y, file(F, raw, unit(Js1)))|Is1]) :- is_list(Js), !,
    cpp_using_rename(Js, Map, Own, P, Qs, S0, S1, Js1), findall(M-K, ( member(M-K, Own), \+ ( cpp_ns_named_path(P, NP), cpp_using_seen(M, NP, S1) ) ), Own2), cpp_using_rename(Is, Map, Own2, P, Qs, S1, S, Is1).
cpp_using_rename([I|Is], Map, Own, P, Qs, S0, S, [I1|Is1]) :- cpp_ns_named_path(P, NP),
    ( I = using(_, U) -> ( cpp_using_names(U, NP, Qs, Ds) -> true ; Ds = [] ) ; findall(D, cpp_ns_declares_now(I, D), Ds) ),
    findall(NP-D, ( member(D, Ds), memberchk(q(_, D, _), Qs) ), Sn), append(Sn, S0, S1), findall(M-K, ( member(M-K, Own), \+ memberchk(M, Ds) ), Own1),
    append(Map, Own1, Map1), ( Map1 == [] -> I1 = I ; cpp_rename_names(I, Map1, I1) ), cpp_using_rename(Is, Map, Own1, P, Qs, S1, S, Is1).
cpp_using_seen('$nsp'(_), _, _) :- !.
cpp_using_seen(M, NP, S) :- ( member(Q-M, S) ; '$cpp_ns_seen'(M, Q) ), append(NP, Segs, Q), \+ ( member(X, Segs), \+ cpp_anon_seg(X) ), !.
%% ... an inline namespace's own are those that its items declare (1.6.294): its path is that of the namespace around it, whose unnamed namespace's names were taken for its own -- `namespace a { namespace { int n(); } inline
%% namespace v1 { int f() { return n(); } } }' was `use of undeclared identifier 'n''
cpp_ns_own_item(inline(_), M, NP, Js, Qs) :- atom(M), !, ( cpp_ns_items_declare(Js, M) -> true ; member(using(_, U), Js), cpp_using_names(U, NP, Qs, Ms), memberchk(M, Ms) ), !.
cpp_ns_own_item(_, M, NP, Js, Qs) :- cpp_ns_own_name(M, NP, Js, Qs).
cpp_ns_items_declare(Js, M) :- member(I, Js), ( cpp_ns_declares_now(I, M) -> true ; I = namespace(_, A, Ks), is_list(Ks), ( A = inline(_) ; cpp_anon_seg(A) ), cpp_ns_items_declare(Ks, M) ), !.
cpp_ns_own_name('$nsp'(S), NP, _, _) :- append(NP, [S], P), '$cpp_ns_path'(P), !.
cpp_ns_own_name(M, NP, _, Qs) :- member(q(_, M, Q), Qs), append(NP, Segs, Q), \+ ( member(S, Segs), \+ cpp_anon_seg(S) ), !.
cpp_ns_own_name(M, NP, Js, Qs) :- member(using(_, U), Js), cpp_using_names(U, NP, Qs, Ms), memberchk(M, Ms), !.
cpp_using_names(name(scoped(_, N)), _, _, [N]) :- atom(N), !.
cpp_using_names(namespace(Q), NP, Qs, Ns) :- cpp_using_ns_segs(Q, Segs), Segs \== [], cpp_using_cand(Segs, NP, Qs, Cand), cpp_dir_closure([Cand], [], Cs), findall(N, ( member(C, Cs), member(q(_, N, C), Qs) ), Ns).
cpp_using_cand([global|Abs], _, _, Abs) :- !.
cpp_using_cand(Segs, NP, Qs, Cand) :- length(NP, Len), between(0, Len, J), K0 is Len - J, length(Pre, K0), append(Pre, _, NP), append(Pre, Segs, Cand0), ( ( memberchk(q(_, _, Cand0), Qs) -> true ; '$cpp_ns_path'(Cand0) ) -> Cand = Cand0 ; cpp_ns_canon(Cand0, Cand1), memberchk(q(_, _, Cand1), Qs) -> Cand = Cand1 ; cpp_anon_in(Cand0, _, Qs, Cand) ), !.   % ... a namespace in an unnamed one too (1.6.172, cpp_anon_in/4)
%% A USING-DIRECTIVE IS TRANSITIVE ([namespace.udir]/4; 1.6.204): the directives that the nominated namespace holds, an unnamed namespace's own
%% among them ([namespace.unnamed]/1), are in force too: `namespace q { namespace { int qh; } } namespace o { using namespace q; } using
%% namespace o;' brings qh, and `namespace { namespace deep { int dd; } using namespace deep; }' dd, each refused `use of undeclared
%% identifier'. '$cpp_ns_dir'(Path, Q) holds each namespace's directives
cpp_ns_dirs([], _).
cpp_ns_dirs([I|Is], P) :-
    (   I = namespace(_, N, Js), is_list(Js) -> cpp_ns_path(P, N, P1), cpp_ns_dirs(Js, P1)
    ;   I = include(_, _, file(_, raw, unit(Js))), is_list(Js) -> cpp_ns_dirs(Js, P)
    ;   I = using(_, namespace(Q)), P \== [], cpp_ns_named_path(P, NP) -> assertz('$cpp_ns_dir'(NP, Q))
    ;   true ),
    cpp_ns_dirs(Is, P).
cpp_dir_closure([], Seen, Cs) :- reverse(Seen, Cs).
cpp_dir_closure([C|Cs0], Seen, Cs) :-
    (   memberchk(C, Seen) -> cpp_dir_closure(Cs0, Seen, Cs)
    ;   findall(D, ( '$cpp_ns_dir'(C, Q), cpp_using_ns_segs(Q, Segs), cpp_dir_names(Segs, C, D) ), Ds), append(Cs0, Ds, Cs1), cpp_dir_closure(Cs1, [C|Seen], Cs) ).
%% ... the namespace that a directive in C names, from C's own scope outwards; one that holds no name is every candidate
cpp_dir_names([global|D], _, D) :- !.
cpp_dir_names(Segs, C, D) :- length(C, Len), between(0, Len, J), K0 is Len - J, length(Pre, K0), append(Pre, _, C), append(Pre, Segs, D).
%% THE FUNCTIONS OF ONE NAME THAT SEVERAL USING-DIRECTIVES BRING ARE ONE SET (1.6.282; [namespace.udir]/2, /6, [over.match]/1): `using namespace x; using namespace y; f(1); f(1.5);' over
%% `int f(int)' of x and `int f(double)' of y called y's alone, in a block too, where the file's own `f' was left out as well, each with no word. A directive's names are those of the
%% nearest namespace that encloses it and the nominated one, A: the other functions of the name there are A's own and those that the directives in force brought. '$cpp_dir_had'(Scope, A,
%% Name, Key, Path) holds these, '$cpp_dir_cur'(Scope, Name, Use) the names that the uses after them have, and '$cpp_ns_fn'(Name, Path) which names are functions'
%% ... AND A NAME THAT TWO OF THEM GIVE AND THAT IS NOT A FUNCTION IN EACH IS AMBIGUOUS WHERE IT IS USED ([namespace.udir]/6): `using namespace a; using namespace b; f = 1;' over two
%% objects took b's with no word. Its uses are named '$amb+...', '$cpp_amb'(Use, Name, Paths), which the walk refuses (cpp_amb_refuse/1); two typedefs of one type are none
cpp_ns_kind_item(function(L, _, _, N, _, _, _), N, fn, L) :- atom(N).
cpp_ns_kind_item(declaration(L, _, _, Vs), N, K, L) :- is_list(Vs), member(var(N, T, _), Vs), atom(N), ( T = fn(_, _, _) -> K = fn ; K = obj ).
cpp_ns_kind_item(typedef(L, Vs), N, td(T), L) :- is_list(Vs), member(var(N, T, _), Vs), atom(N).
cpp_ns_kind_item(I, N, K, L) :- ( I = declare(L, base(_, [S])) ; I = declaration(L, _, base(_, [S]), _) ; I = typedef(L, [var(_, base(_, [S]), _)|_]) ), compound(S), S =.. [F, A|As], memberchk(F, [struct, union, class, enum, enum_class]),
    ( As = [B] -> N0 = A ; As = [N0|_], last(As, B) ), ( atom(N0), N0 \== anon, ( B \== none ; I = declare(_, _) ), N = N0, K = tag ; F == enum, is_list(B), member(enumerator(N, _), B), K = obj ).
cpp_ns_kind_item(template(L, _, I), N, K, L) :- cpp_ns_kind_item(I, N, K0, _), ( K0 == fn -> K = fn ; K0 == tag, I = declaration(_, _, _, _) -> fail ; K = tmpl ).
cpp_dir_brings(Q, NP, Qs, Bs) :- cpp_using_ns_segs(Q, Segs), Segs \== [], cpp_using_cand(Segs, NP, Qs, Cand), cpp_dir_closure([Cand], [], Cs),
    findall(b(N, K, C), ( member(C, Cs), \+ append(C, _, NP), member(q(Ns, N, C), Qs), '$cpp_ns_kind'(N, C, _, _), cpp_dir_key(Ns, N, K) ), Bs0), sort(Bs0, Bs).
cpp_dir_key(bare, N, N) :- !.
cpp_dir_key(Ns, N, K) :- atomic_list_concat([Ns, '.', N], K).
cpp_common_path([X|Xs], [X|Ys], [X|Zs]) :- !, cpp_common_path(Xs, Ys, Zs).
cpp_common_path(_, _, []).
%% ... what several namespaces' declarations of one name are to a use that finds them all: one set of functions, ambiguous, or not told
cpp_dir_verdict(N, Cs, V) :- findall(C-K, ( member(C, Cs), findall(K0, '$cpp_ns_kind'(N, C, K0, _), Ks0), sort(Ks0, [K]) ), CKs), length(Cs, L), length(CKs, L), ( \+ ( member(_-K1, CKs), K1 \== fn ) -> V = set ; member(C1-K1, CKs), member(C2-K2, CKs), C1 @< C2, cpp_dir_differ(K1, K2) -> V = amb ), !.
cpp_dir_differ(fn, fn) :- !, fail.
cpp_dir_differ(td(T), td(U)) :- !, cpp_dir_builtin(T), cpp_dir_builtin(U), T \== U.
cpp_dir_differ(td(T), tag) :- !, cpp_dir_builtin(T).
cpp_dir_differ(tag, td(T)) :- !, cpp_dir_builtin(T).
cpp_dir_differ(_, _).
cpp_dir_builtin(base(_, Ss)) :- is_list(Ss), Ss \== [], forall(member(S, Ss), ( atom(S), S \== auto )).
%% ... one hidden by a scope between the directive and A
cpp_dir_nearer(N, NP, A, Qs) :- member(q(_, N, P0), Qs), append(P0, _, NP), append(A, [_|_], P0), !.
%% ... the name that the uses have
cpp_dir_use(set, N, Ks, _, SN) :- cpp_uj_name(Ks, N, SN).
cpp_dir_use(amb, N, Ks, Cs, SN) :- atomic_list_concat(['$amb'|Ks], '+', X), atomic_list_concat([X, '.', N], SN), ( '$cpp_amb'(SN, _, _) -> true ; assertz('$cpp_amb'(SN, N, Cs)) ), nb_setval('$cpp_amb_any', yes).
cpp_dir_sets(namespace(Q), NP, Qs, Map0, Map, Own) :- cpp_dir_brings(Q, NP, Qs, Bs), Bs \== [], !, cpp_dir_sets_(Bs, NP, Qs, Map0, Map, Own).
cpp_dir_sets(_, _, _, Map, Map, []).
cpp_dir_sets_([], _, _, Map, Map, []).
cpp_dir_sets_([b(N, K, C)|Bs], NP, Qs, Map0, Map, Own) :- cpp_common_path(NP, C, A),
    findall(C2-K2, ( '$cpp_dir_had'(S, A, N, K2, C2), append(S, _, NP), C2 \== C ), Hd0), sort(Hd0, Hd), ( memberchk(q(Ns, N, A), Qs), '$cpp_ns_kind'(N, A, _, _) -> cpp_dir_key(Ns, N, KA), Hs = [A-KA|Hd] ; KA = none, Hs = Hd ),
    findall(C3, member(C3-_, Hs), Cs3), append(Cs3, [C], Cs), findall(K3, member(_-K3, Hs), Ks3), append(Ks3, [K], Ks4), sort(Ks4, Ks),
    (   ( Hs == [] ; cpp_dir_nearer(N, NP, A, Qs) ; \+ cpp_dir_verdict(N, Cs, _) ) -> Map1 = Map0, Own = Own1, ( K == N -> true ; assertz('$cpp_dir_cur'(NP, N, K)) )
    ;   cpp_dir_verdict(N, Cs, set), KA \== none -> cpp_uj_join(N, KA, K), findall(X-Y, ( member(X-Y, Map0), \+ ( X == N, Y == K ) ), Map1), Own = Own1
    ;   cpp_dir_verdict(N, Cs, V), cpp_dir_use(V, N, Ks, Cs, SN), findall(X, ( X = N ; '$cpp_dir_cur'(S1, N, X), append(S1, _, NP) ), Xs0), sort(Xs0, Xs),
        findall(X-Y, ( member(X-Y, Map0), \+ memberchk(X, Xs) ), Map2), ( KA == none -> findall(X-SN, member(X, Xs), Map3), Own = Own1 ; Map3 = [], findall(o(X, N, A, SN), member(X, Xs), Own0), append(Own0, Own1, Own) ), append(Map2, Map3, Map1), assertz('$cpp_dir_cur'(NP, N, SN)) ),
    ( '$cpp_dir_had'(NP, A, N, K, C) -> true ; assertz('$cpp_dir_had'(NP, A, N, K, C)) ), cpp_dir_sets_(Bs, NP, Qs, Map1, Map, Own1).
%% ... the uses, after both declarations, of a name that A declares itself, whose declarations keep it
cpp_dir_own_uses([], Is, _, _, Is).
cpp_dir_own_uses([o(X, N, A, SN)|Os], Is, P, Qs, Js) :- ( '$cpp_ns_seen'(N, A) -> cpp_dir_own_runs(Is, X, N, SN, P, Qs, Is1) ; append(Pre, [I|Post], Is), cpp_ns_declares_now(I, N) -> cpp_dir_own_runs(Post, X, N, SN, P, Qs, Post1), append(Pre, [I|Post1], Is1) ; Is1 = Is ), !, cpp_dir_own_uses(Os, Is1, P, Qs, Js).
cpp_dir_own_runs([], _, _, _, _, _, []).
cpp_dir_own_runs([I|Is], X, N, SN, P, Qs, [I1|Is1]) :- ( cpp_ns_declares_now(I, N) -> I1 = I ; cpp_using_rename([I], [X-SN], P, Qs, [I1]) ), !, cpp_dir_own_runs(Is, X, N, SN, P, Qs, Is1).
%% ... in a block, whose directives before it stand among the names of the scopes around as h(Name, A, Key, Path, Use); a name that one of them declares is not brought
cpp_dir_block(namespace(Q), NP, Ls, Qs, Map0, Map, Hs) :- cpp_dir_brings(Q, NP, Qs, Bs), Bs \== [], !, cpp_dir_block_(Bs, NP, Ls, Qs, Map0, Map, Hs).
cpp_dir_block(_, _, _, _, Map, Map, []).
cpp_dir_block_([], _, _, _, Map, Map, []).
cpp_dir_block_([b(N, K, C)|Bs], NP, Ls, Qs, Map0, Map, Hs) :- cpp_common_path(NP, C, A),
    findall(C2-K2, ( '$cpp_dir_had'(S, A, N, K2, C2), append(S, _, NP), C2 \== C ; member(h(N, A, K2, C2, _), Ls), C2 \== C ), Hd0), sort(Hd0, Hd), ( memberchk(q(Ns, N, A), Qs), '$cpp_ns_kind'(N, A, _, _), '$cpp_ns_seen'(N, A) -> cpp_dir_key(Ns, N, KA), Ps = [A-KA|Hd] ; Ps = Hd ),
    findall(C3, member(C3-_, Ps), Cs3), append(Cs3, [C], Cs), findall(K3, member(_-K3, Ps), Ks3), append(Ks3, [K], Ks4), sort(Ks4, Ks),
    (   ( memberchk(N, Ls) ; cpp_dir_nearer(N, NP, A, Qs) ) -> Map1 = Map0, Hs = Hs1
    ;   Ps \== [], cpp_dir_verdict(N, Cs, V) -> cpp_dir_use(V, N, Ks, Cs, SN), findall(X, ( X = N ; '$cpp_dir_cur'(S1, N, X), append(S1, _, NP) ; member(h(N, _, _, _, X), Ls) ), Xs0), sort(Xs0, Xs),
        findall(X-Y, ( member(X-Y, Map0), \+ memberchk(X, Xs) ), Map2), findall(X-SN, member(X, Xs), Map3), append(Map2, Map3, Map1), Hs = [h(N, A, K, C, SN)|Hs1]
    ;   Map1 = Map0, Hs = [h(N, A, K, C, K)|Hs1] ),
    cpp_dir_block_(Bs, NP, Ls, Qs, Map1, Map, Hs1).
%% ... said where it is used
cpp_amb_refuse(SN) :- '$cpp_amb'(SN, N, Cs), findall(L-C, ( member(C, Cs), once('$cpp_ns_kind'(N, C, _, L)) ), LCs), ( select(L0-[], LCs, LCs1) -> keysort(LCs1, LCs2), LCs3 = [L0-[]|LCs2] ; keysort(LCs, LCs3) ),
    findall(n(L1, ['candidate found by name lookup is \'', Q, '\'']), ( member(L1-C1, LCs3), findall(X, ( member(X0, C1), ( cpp_anon_seg(X0) -> X = '(anonymous namespace)' ; X = X0 ) ), Xs), append(Xs, [N], Ys), atomic_list_concat(Ys, '::', Q) ), Ns), cpp_refuse_prog(with_notes(fault(['reference to \'', N, '\' is ambiguous']), Ns)).
cpp_amb_in(T, SN) :- ck_sub_term(X, T), nonvar(X), ( X = typedef(SN) ; X = tmpl(SN, _) ; X = id(SN) ), atom(SN), '$cpp_amb'(SN, _, _), !.
%% ... and by a path, `z::f(1)' of a z that declares no f and nominates both ([namespace.qual]/2)
cpp_qual_set(P, N, NP, Qs, SN) :- atom(N), P \== [], P \== [global], forall(member(S, P), atom(S)), once('$cpp_ns_kind'(N, _, fn, _)), once(catch('$cpp_ns_dir'(_, _), _, fail)), cpp_qual_path(P, NP, Cand),
    \+ memberchk(q(_, N, Cand), Qs), cpp_dir_closure([Cand], [], [_|Cs]), findall(K, ( member(C, Cs), once('$cpp_ns_kind'(N, C, fn, _)), memberchk(q(Ns, N, C), Qs), cpp_dir_key(Ns, N, K) ), Ks0), sort(Ks0, Ks), Ks = [_, _|_], cpp_uj_name(Ks, N, SN).
%% ... and one that z declares beside its using-declaration's (1.6.282; [namespace.qual]/2): `s::pr(1, 9)' of `namespace s { using f::pr; int pr(double); }' asked s's own alone
cpp_qual_set(P, N, NP, Qs, SN) :- atom(N), P \== [], forall(member(S, P), atom(S)), once(catch('$cpp_udecl'(_, _), _, fail)), cpp_qual_path(P, NP, Cand), memberchk(q(Ns, N, Cand), Qs), cpp_dir_key(Ns, N, KS),
    findall(K, '$cpp_udecl'(KS, K), Ks0), Ks0 \== [], sort([KS|Ks0], Ks), Ks = [_, _|_], cpp_uj_name(Ks, N, SN).
cpp_qual_path([global|P0], _, Cand) :- !, Cand = P0.
cpp_qual_path(P, NP, Cand) :- length(NP, Len), between(0, Len, J), K0 is Len - J, length(Pre, K0), append(Pre, _, NP), append(Pre, P, Cand), '$cpp_ns_path'(Cand), !.
cpp_using_ns_segs(Q, [Q]) :- atom(Q), !.
cpp_using_ns_segs(scoped(P, X), Segs) :- atom(X), is_list(P), forall(member(S, P), atom(S)), append(P, [X], Segs).
%% THE NAMES THAT A BLOCK'S USING BRINGS ARE THOSE THAT NOTHING NEARER DECLARES (1.6.214; [basic.lookup.unqual]/1, /2, [namespace.udir]/2): Ls are the names
%% that the scopes around declare, a function's and a lambda's parameters, a block's objects, types and using-declarations before the place, a
%% for's and a class's members -- a using-directive's names are the namespace's, looked up after every block, so one of Ls is not brought --, and
%% the statements after are renamed scope by scope, a name that one of them declares its own from there on (cpp_hid_list/3): `using namespace o;
%% int z = 100; return z;' gave o's z, and `int z = 5; { using namespace o; a += z; }' too, with no word
cpp_using_blocks(T, NP, Qs, T1) :- cpp_using_blocks(T, [], NP, Qs, T1).
cpp_using_blocks(T, _, _, _, T) :- \+ compound(T), !.
cpp_using_blocks(block(Ss), Ls, NP, Qs, block(Ss1)) :- is_list(Ss), !, cpp_using_sets(Ss, NP, Qs, Ss0), cpp_using_stmts(Ss0, Ls, NP, Qs, Ss1).
cpp_using_blocks(T, Ls, NP, Qs, T1) :- cpp_using_scope(T, Ds), append(Ds, Ls, Ls1), T =.. [F|As], cpp_using_blocks_l(As, Ls1, NP, Qs, As1), T1 =.. [F|As1].
cpp_using_blocks_l([], _, _, _, []).
cpp_using_blocks_l([A|As], Ls, NP, Qs, [A1|As1]) :- cpp_using_blocks(A, Ls, NP, Qs, A1), cpp_using_blocks_l(As, Ls, NP, Qs, As1).
cpp_using_stmts([], _, _, _, []).
cpp_using_stmts([S|Ss], Ls, NP, Qs, [S1|Ss1]) :-
    (   S = using(_, U), cpp_using_map(U, NP, Qs, Map00), cpp_dir_block(U, NP, Ls, Qs, Map00, Map0, Hd), ( Map0 \== [] -> true ; Hd \== [] )
    ->  findall(X-K, ( member(N-K, Map0), \+ ( U = namespace(_), memberchk(N, Ls) ), \+ ( cpp_dir_hidden(U, NP, N, K, Qs), '$cpp_ns_seen'(N, P9), P9 \== [], append(P9, _, NP) ), ( X = N ; X = utag(N) ) ), Map), cpp_hid_list(Ss, Map, Ss0)
    ;   S = using(_, namespace_alias(N, Q)), cpp_alias_segs(Q, NP, Qs, Segs) -> Hd = [], cpp_ns_alias_subst(Ss, N, Segs, Ss0)
    ;   Hd = [], Ss0 = Ss ),
    ( S = using(_, name(scoped(_, UN))), atom(UN) -> Ds = [UN] ; cpp_hid_declares(S, Ds0), findall(D, ( member(D0, Ds0), ( D0 = tag(D) -> true ; D = D0 ) ), Ds) ), append(Ds, Ls, Ls2), append(Hd, Ls2, Ls1),
    cpp_using_blocks(S, Ls1, NP, Qs, S1), cpp_using_stmts(Ss0, Ls1, NP, Qs, Ss1).
%% TWO USING-DECLARATIONS OF ONE FUNCTION'S NAME IN A BLOCK ARE ONE SET ([namespace.udecl]/1, [over.match]/1; 1.6.214): `using a::f; using b::f; f(1); f(1.5);' called a's
%% alone, with no word, since the first had renamed the uses. The uses after the second are calls of a name of their own, `$uj.N.f', whose functions are the two
%% keys' ('$cpp_using_join'/2, ranked by cpp_adl_joined/4); Us holds each name's keys so far and the name of its uses; a use that is no call,
%% `int (*p)(double) = f;', is an overload set's name, whose function its target chooses among the keys' (cpp_uj_pick/3)
cpp_using_sets(Ss, NP, Qs, Ss1) :- findall(N, ( member(using(_, name(scoped(_, N))), Ss), atom(N) ), Ns), ( append(_, [N|R], Ns), memberchk(N, R) -> cpp_using_sets_(Ss, [], NP, Qs, Ss1) ; Ss1 = Ss ).
cpp_using_sets_([], _, _, _, []).
cpp_using_sets_([S|Ss], Us, NP, Qs, [S|Ss2]) :- S = using(_, U), U = name(scoped(P0, N)), atom(N), cpp_using_fn_key(P0, N, NP, Qs, K), !,
    ( selectchk(N-u(Ks0, Cur), Us, Us0) -> true ; Ks0 = [], Cur = N, Us0 = Us ), ( memberchk(K, Ks0) -> Ks = Ks0 ; append(Ks0, [K], Ks) ),
    (   Ks = [_, _|_], Ks \== Ks0 -> cpp_uj_name(Ks, N, SN),
        ( Cur == N -> M = [N-SN, utag(N)-SN] ; M = [Cur-SN, N-SN, utag(Cur)-SN, utag(N)-SN] ), cpp_hid_list(Ss, M, Ss1)
    ;   SN = Cur, Ss1 = Ss ),
    cpp_using_sets_(Ss1, [N-u(Ks, SN)|Us0], NP, Qs, Ss2).
cpp_using_sets_([S|Ss], Us, NP, Qs, [S|Ss1]) :- cpp_using_sets_(Ss, Us, NP, Qs, Ss1).
cpp_uj_name(Ks, N, SN) :- atomic_list_concat(['$uj'|Ks], '+', X), atomic_list_concat([X, '.', N], SN), forall(member(K, Ks), ( '$cpp_using_join'(SN, K) -> true ; assertz('$cpp_using_join'(SN, K)) )).
%% ... two keys one set at each use of the first; a name that the lookup of ccl_cpp_lookup.pl finds by its place has its sets from it (1.6.299)
cpp_uj_join(N, _, _) :- '$lk_nm'(N), !.
cpp_uj_join(_, KS, K) :- ( '$cpp_using_join'(KS, K) -> true ; assertz('$cpp_using_join'(KS, K)) ).
%% ... the key of a function that a using names: the file's by its bare name
cpp_using_fn_key([global], N, _, Qs, N) :- !, memberchk(q(bare, N, []), Qs).
cpp_using_fn_key(P0, N, NP, Qs, K) :- cpp_abs_ns_path(P0, N, NP, Qs, Cand), memberchk(q(Ns, N, Cand), Qs), ( Ns == bare -> K = N ; atomic_list_concat([Ns, '.', N], K) ).
cpp_using_scope(T, Ds) :- functor(T, F, _),
    (   memberchk(F, [function, method, ctor, ctor_def, lambda]) -> T =.. [_|As], findall(D, ( member(A, As), is_list(A), cpp_hid_param_names(A, Ds0), member(D, Ds0) ), Ds)
    ;   T = class(_, _, _, Ms), is_list(Ms) -> cpp_hid_member_names(Ms, Ds0), findall(D, ( member(D0, Ds0), ( D0 = tag(D) -> true ; D = D0 ) ), Ds)
    ;   T = for(_, I, _, _, _) -> cpp_hid_declares(I, Ds)
    ;   T = for_each(_, V, _, _) -> ( V = var(D, _, _) -> Ds = [D] ; cpp_hid_declares(bindings(0, no, [], V), Ds) )
    ;   cpp_hid_inner(T, Ds) -> true ; Ds = [] ).
%% A NAMESPACE ALIAS ([namespace.alias]; 1.6.21): `namespace x = b::in;' at file or namespace scope, or in a block, makes `x::'
%% in the items or the statements after it `b::in::', its namespace found from the scope's own outwards as a using-directive's is
%% (cpp_alias_segs/4), and a qualified name resolves through it (cpp_ns_key/3). An alias was an item that did nothing (0.109), and
%% where two of the program's namespaces declare one name `x::v()' was the bare one's -- `namespace z = b::in; z::v()' called
%% a::in::v, a silent wrong answer
cpp_alias_segs(Q, NP, Qs, Cand) :- cpp_using_ns_segs(Q, Segs), Segs \== [],
    (   Segs = [global|Cand] -> true
    ;   length(NP, Len), between(0, Len, J), K0 is Len - J, length(Pre, K0), append(Pre, _, NP), append(Pre, Segs, Cand), memberchk(q(_, _, Cand), Qs) -> true
    ;   Cand = Segs ), !.
cpp_ns_alias_subst(T, _, _, T) :- \+ compound(T), !.
cpp_ns_alias_subst(using(L, namespace_alias(M, N)), N, Segs, using(L, namespace_alias(M, Q))) :- !, cpp_segs_qname(Segs, Q).   % an alias of the alias, `namespace gb = fb;'
cpp_ns_alias_subst(using(L, namespace(N)), N, Segs, using(L, namespace(Q))) :- !, cpp_segs_qname(Segs, Q).                   % ... and a using-directive over it
cpp_ns_alias_subst(scoped([N|R], X), N, Segs, scoped(P1, X1)) :- !, cpp_ns_alias_subst(R, N, Segs, R1), append(Segs, R1, P1), cpp_ns_alias_subst(X, N, Segs, X1).
cpp_ns_alias_subst(T, N, Segs, T1) :- T =.. [F|As], cpp_ns_alias_subst_l(As, N, Segs, As1), T1 =.. [F|As1].
cpp_ns_alias_subst_l([], _, _, []).
cpp_ns_alias_subst_l([A|As], N, Segs, [A1|As1]) :- cpp_ns_alias_subst(A, N, Segs, A1), cpp_ns_alias_subst_l(As, N, Segs, As1).
cpp_segs_qname(Segs, Q) :- append(P, [X], Segs), !, ( P == [] -> Q = X ; Q = scoped(P, X) ).
%% TWO NAMESPACES' ENUMS OF ONE NAME, OR OF ONE ENUMERATOR NAME (0.127): `namespace n1 { enum { x = 7 }; }' beside `namespace n2 { enum { x = 8 }; }'
%% read n1's 7 inside n2 and through `n2::x', and two enums `Mode' were one tag. The tag and an unscoped enum's enumerators are keyed and renamed as a
%% function's or a class's name is (the uses inside the namespace by cpp_qualify_body, a qualified one by cpp_ns_key)
cpp_ns_enum_name(declare(_, base(_, [E])), N) :- compound(E), ( E = enum(Tag, Es) ; E = enum_class(Tag, Es) ), is_list(Es),
    ( atom(Tag), Tag \== anon, N = Tag ; E = enum(_, _), member(enumerator(N, _), Es), atom(N) ).
%% ... and those of an enumeration that a typedef defines (1.6.214): `f(b::r)' over `namespace b { typedef enum Col { x, r = 7 } ColT; }' was a's r
cpp_ns_enum_name(typedef(_, Vs), N) :- is_list(Vs), member(var(_, base(_, [enum(_, Es)]), _), Vs), is_list(Es), !, member(enumerator(N, _), Es), atom(N).
%% ... and a plain union's tag, a class's and a struct's being index names (1.6.214): `union U { int i; }; namespace n { union U { double d; }; U v = { 1.5 }; }' had
%% one union U, the file's, `no member named 'd' in 'U''
cpp_ns_union_name(declare(_, base(_, [union(N, Ms)])), N) :- atom(N), N \== anon, is_list(Ms).
cpp_ns_union_name(typedef(_, Vs), N) :- is_list(Vs), member(var(_, base(_, [S]), _), Vs), compound(S), S =.. [K, N, Ms], memberchk(K, [struct, union, enum]), atom(N), N \== anon, is_list(Ms), !.   % ... and the tag of a typedef (1.6.214): `f(y)' of an `a::R' over `namespace a { typedef struct R { int v; } R; int f(R); }' beside the file's own f
cpp_qualify_enum(Qs, PI, declare(L, base(Q, [E0])), declare(L, base(Q, [E]))) :-
    E0 =.. [F, Tag0, Es0], ( atom(Tag0), Tag0 \== anon, cpp_index_key(Qs, PI, Tag0, Tag1) -> true ; Tag1 = Tag0 ),
    ( F == enum -> findall(X, ( member(X0, Es0), cpp_qualify_enumerator(Qs, PI, X0, X) ), Es) ; Es = Es0 ),
    E =.. [F, Tag1, Es], E \== E0.
cpp_qualify_enumerator(Qs, PI, enumerator(N, Ex), enumerator(K, Ex)) :- !, cpp_index_key(Qs, PI, N, K).
cpp_qualify_enumerator(_, _, X, X).
cpp_load_ast(F) :- ccl_ast_file(F, A), ( exists_file(A) -> ensure_loaded(A), cpp_ast_gen_next ; true ).
%% each load counted (0.219): the cross-read names' memos hold for the ASTs loaded when they were made (cpp_cross_table/1)
cpp_ast_gen_next :- ( nb_current('$cpp_ast_gen', G0), integer(G0) -> true ; G0 = 0 ), G is G0 + 1, nb_setval('$cpp_ast_gen', G).
cpp_hdr_item(N, I) :- '$cpp_hdr'(N, I).
cpp_hdr_item(N, I) :- '$cpp_hdr_ast'(N, I0), ccl_float_thaw(I0, I).   % a float kept exactly in the file (0.132; ccl_float_freeze/2)
%% '$cpp_hdr'(Name, Item): facts (found by name in microseconds; a global would copy the header at every read)
cpp_index_header(Js) :- ccl_flat_items([], Js, Flat), cpp_ns_quals(Flat, Qs), cpp_index_flat(Flat, Qs).
%% TWO NAMESPACES OF ONE FLATTENED NAME (0.32's open item, met at last): <functional> declares
%% `std::__maybe_derive_from_unary_function<_Tp, bool>' -- what __weak_result_type derives from, named
%% unqualified -- and `std::__function::__maybe_derive_from_unary_function<_Fp>' -- what std::function derives
%% from, written `__function::...' -- and flattened to one bare name the first won both, so function<int(int)>
%% took the two-parameter one, whose defaulted second argument asks a detection this compiler cannot answer.
%% THE OUTERMOST NAMESPACE KEEPS THE BARE NAME (an unqualified use from there is what C++ finds); every deeper
%% namespace's items are indexed under `<innermost namespace>.<name>', and a use QUALIFIED by that namespace
%% resolves to it (cpp_ns_key, in cpp_type). The decision is a function of the header's own items, so the index
%% and the AST beside the summary reach it alike without either telling the other. NOT DONE: an UNQUALIFIED use
%% from inside the deeper namespace still finds the outer name (libc++ qualifies every one of them).
cpp_ns_quals(Flat, Qs) :-
    findall(N-NP, ( member(in(Path, I), Flat), Path \== c, catch(once(cpp_index_name(I, N)), _, fail), atom(N), cpp_ns_named_path(Path, NP) ), Pairs0),   % by the NAMED path: `namespace std' and `namespace std { inline namespace __1' are one namespace (0.100), and libc++ declares `begin' in both
    sort(Pairs0, Pairs1),                                       % one entry per name and path, grouped by name, the outermost path first
    findall(q(rel_ops, N, NP), ( member(N-NP, Pairs1), cpp_relops_path(NP) ), RQs),   % std::rel_ops's names are ALWAYS keyed apart, `rel_ops.<name>' (0.136): found only through a using-directive, never bare
    findall(N-NP, ( member(N-NP, Pairs1), \+ cpp_relops_path(NP) ), Pairs),
    cpp_ns_quals_(Pairs, Qs0), append(RQs, Qs0, Qs1), cpp_ns_typedef_quals(Flat, Pairs1, Qs1, TQs), append(Qs1, TQs, Qs).
%% A NAMESPACE-SCOPE TYPEDEF THAT TWO NAMESPACES DECLARE IS KEYED APART TOO (0.201), the outermost keeping the bare name, as an
%% item's is -- only among such typedefs, for a name that no indexed item has, so no other item's key moves, and only where the two
%% name DIFFERENT types, each definition read in its own namespace (its colliding names gone to their keys, cpp_qualify_body/4): std's
%% `typedef basic_string<char> string;' and pmr's `using string = basic_string<char>;' were one name in the flat typedef table,
%% `basic_string' bare inside pmr was std's class template, and `std::pmr::string s("hello", &mr);' found no constructor of std::string.
%% The deeper one is indexed under its key (cpp_keyed_typedef_item/5), its bare uses in its namespace go to it, and `std::pmr::string'
%% resolves through cpp_ns_key/3 (cpp_hdr_keyed_typedef/2). An alias of the name itself, and two spellings of one builtin type, are
%% the same type and keep one name (cpp_typedefs_differ/2): libc++ 21's std writes `using size_t = decltype(sizeof(int));', the global
%% `size_t' is `unsigned long', and keyed apart, `std.size_t' was a name of its own in every body of std.
cpp_ns_typedef_quals(Flat, Pairs, Qs1, TQs) :-
    findall(N-NP-T, ( member(in(Path, typedef(_, Vs)), Flat), Path \== c, Vs = [var(N, T0, _)], atom(N), \+ memberchk(N-_, Pairs), cpp_ns_named_path(Path, NP),
                      ( catch(cpp_qualify_body(Qs1, Path, T0, TQ), _, fail) -> T = TQ ; T = T0 ) ), Ts),
    findall(N-NP, ( member(N-NP-_, Ts), cpp_typedefs_differ(N, Ts) ), Ks0), sort(Ks0, Ks), cpp_ns_quals_(Ks, TQs).
%% ... a namespace's typedef of the name of a class or an enumeration that another scope has (1.6.214): `struct N { int a; }; namespace n { typedef int N; }' made `::N' and a bare N of the file an int
cpp_ns_td_beside(Flat, Pairs, Ps) :- findall(N-NP, ( member(in(Path, typedef(_, Vs)), Flat), Path \== c, cpp_ns_named_path(Path, NP), NP \== [], member(var(N, T, _), Vs), atom(N), \+ cpp_names_itself(N, T), \+ ( T = base(_, [S]), compound(S), arg(_, S, X), X == N ),
    member(N-P, Pairs), P \== NP, \+ memberchk(N-NP, Pairs), cpp_ns_tag_at(Flat, N, P) ), Ps0), sort(Ps0, Ps).
cpp_ns_tag_at(Flat, N, P) :- member(in(Path, declare(_, base(_, [S]))), Flat), compound(S), S =.. [K|As], ( K == class -> As = [_, M|_] ; memberchk(K, [struct, union, enum, enum_class]), As = [M|_] ), M == N, Path \== c, cpp_ns_named_path(Path, P), !.
cpp_typedefs_differ(N, Ts) :- member(N-_-A, Ts), \+ cpp_names_itself(N, A), member(N-_-B, Ts), \+ cpp_names_itself(N, B), A \== B,
    cpp_typedef_type(A, TA), cpp_typedef_type(B, TB), TA \== TB, !.
cpp_names_itself(N, base(_, [typedef(X)])) :- ( X == N -> true ; X = scoped(_, Y), Y == N ).
%% TWO SPELLINGS OF ONE BUILTIN TYPE ARE ONE TYPEDEF (0.201): libc++ 21 writes `using size_t = decltype(sizeof(int));' and `using
%% ptrdiff_t = decltype(static_cast<int *>(nullptr) - static_cast<int *>(nullptr));' in std, where the global ones are `unsigned long'
%% and `long': keyed apart, std's bodies named `std.size_t', and `size_t(1)' in __next_hash_pow2 was undeclared (std::unordered_map
%% over libc++ 21). A decltype is its operand's type where that is a builtin one, and an integer type its one spelling.
cpp_typedef_type(base(Q, [decltype(E)]), base(Q, S)) :- catch(once(ccl_type_of(E, base([], S0))), _, fail), is_list(S0), S0 \== [],
    forall(member(W, S0), atom(W)), cpp_canon_specs(S0, S), !.
cpp_typedef_type(base(Q, S0), base(Q, S)) :- is_list(S0), S0 \== [], forall(member(W, S0), atom(W)), cpp_canon_specs(S0, S), !.
cpp_typedef_type(T, T).
%% STD::REL_OPS (0.136): its names are found only through a using-directive ([namespace.udir]) or a using-declaration of one
%% of them, so its items are indexed under `rel_ops.<name>' whatever else declares the name -- flattened bare, its `template
%% <class T> bool operator!=(const T &, const T &)' took every class (filter_view's iterator in a range-for), which is why
%% 0.112 left it out of the index
cpp_relops_path(NP) :- append(_, [rel_ops], NP), !.
%% ... the shortest path of each name before the others, and so the one that keeps the bare name (1.6.282): of `p::q' and `q' the first by its letters kept it, `q's names took the key `q', and
%% the path `p::q', which ends with it, named them: `q::f()' in p and by an alias of p::q called the global q's, with no word
cpp_ns_short_first(Ps, Qs) :- findall(k(N, K, P), ( member(N-P, Ps), length(P, K) ), Ks0), sort(Ks0, Ks), findall(N-P, member(k(N, _, P), Ks), Qs).
cpp_ns_quals_([], []).
cpp_ns_quals_([N-P0|Ps], Qs) :- cpp_ns_run(Ps, N, Rest, Later),
    (   Later == [] -> Qs1 = []
    ;   findall(q(Ns, N, P), ( member(P, Later), cpp_ns_own_suffix(P, [P0|Later], Ns) ), Qs0), Qs1 = [q(bare, N, P0)|Qs0] ),
    cpp_ns_quals_(Rest, Qs2), append(Qs1, Qs2, Qs).
%% A COLLIDED NAME IS KEYED BY THE SHORTEST SUFFIX OF ITS NAMESPACE PATH THAT NO OTHER PATH DECLARING IT ENDS WITH
%% (0.112; 0.88's key was the innermost namespace alone): libc++ has `ranges::__transform::__fn' (the algorithm) and
%% `ranges::views::__transform::__fn' (the view), both `__transform.__fn' -- `v | views::transform(f)' met the
%% algorithm's operator() (arity_mismatch) and `views::reverse' the algorithm's class (no_operator('|')); they are
%% `ranges.__transform.__fn' and `views.__transform.__fn' now. Where the innermost namespace is unique, as it mostly
%% is, the key is what it was. Every declaring path is listed, the outermost as `bare' (it keeps the bare name).
cpp_ns_unique_suffix(P, All, Ns) :- length(P, Len), between(1, Len, K), cpp_last_n(P, K, S), \+ ( member(P2, All), P2 \== P, cpp_last_n(P2, K, S) ), !, atomic_list_concat(S, '.', Ns).
cpp_last_n(L, K, S) :- length(L, Len), ( Len =< K -> S = L ; D is Len - K, length(Pre, D), append(Pre, S, L) ).
cpp_ns_run([N-P|Ps], N, Rest, [P|Later]) :- !, cpp_ns_run(Ps, N, Rest, Later).
cpp_ns_run(Ps, _, Ps, []).
%% ... AND A PATH THAT A DEEPER PATH OF THE NAME ENDS WITH IS KEYED BY ITS WHOLE (1.6.171): beside a global `f', `a::f' and
%% `c::a::f' -- no suffix of `[a]' is its own, since `[c, a]' ends with it --, the rule above gave `a::f' no key, so it kept the
%% bare name beside the global function: two definitions of one name, LLVM's `invalid redefinition of function', and where the
%% two were declared only, a call of the global `f' went to `a::f''s symbol. The deeper path's key is longer, `c.a.f'
cpp_ns_own_suffix(P, All, Ns) :- ( cpp_ns_unique_suffix(P, All, Ns0) -> Ns = Ns0 ; P \== [], atomic_list_concat(P, '.', Ns) ).
cpp_index_flat([], _).
cpp_index_flat([in(Path, I)|Fs], Qs) :-
    (   cpp_index_name(I, N)
    ->  cpp_index_key(Qs, Path, N, Key0),
        (   Key0 == N -> Key = N, I0 = I
        ;   cpp_qualify_item(N, Key0, I, Iq) -> Key = Key0, I0 = Iq
        ;   Key = N, I0 = I ),                                  % an item whose name cannot be rewritten keeps the bare one
        cpp_qualify_body(Qs, Path, I0, I1),                     % 0.88's not-done: an UNQUALIFIED use inside the deeper namespace finds its own (0.100)
        assertz('$cpp_hdr'(Key, I1)), cpp_note_hdr_ns(Key, Path)
    ;   cpp_enum_ns_name(I, EN) -> cpp_note_hdr_ns(EN, Path)
    ;   cpp_keyed_typedef_item(Qs, Path, I, Key, I1) -> assertz('$cpp_hdr'(Key, I1)), cpp_note_hdr_ns(Key, Path)   % a keyed namespace-scope typedef (0.201, cpp_ns_typedef_quals/3)
    ;   cpp_fwd_class_item(I, FN) -> cpp_note_hdr_ns(FN, Path)   % a class DECLARED, its namespace path alone (0.201, cpp_fwd_class_item/2)
    ;   true ),
    cpp_index_flat(Fs, Qs).
%% A CLASS A HEADER DECLARES AND NEVER DEFINES KEEPS ITS NAMESPACE PATH (0.201), as an enum does: it is a type, never a template's free name
%% (cpp_raw_type/1, cpp_declared_class/1), and a shipped function over a pointer to it is mangled with its namespace. libc++'s <barrier>
%% holds `unique_ptr<__barrier_algorithm_base, void (*)(__barrier_algorithm_base *)>' over `class __barrier_algorithm_base;', which the
%% compiled library defines: taken for a free name, the pointer deduced nothing for the compressed pair's constructor template, and
%% `std::barrier' was refused `member_not_constructed'.
cpp_fwd_class_item(declare(_, base(_, [S])), N) :- ( S = class(N, none) ; S = struct(N, none) ; S = union(N, none) ), atom(N), N \== anon, !.
%% a namespace-scope typedef keyed apart (cpp_ns_typedef_quals/3): its declarator named by its key, its body's bare uses
%% of its namespace's colliding names gone to their keys -- pmr's `basic_string<char>' is pmr's alias template
cpp_keyed_typedef_item(Qs, Path, typedef(L, [var(N, T, E)]), Key, I1) :- atom(N), cpp_index_key(Qs, Path, N, Key), Key \== N, cpp_qualify_body(Qs, Path, typedef(L, [var(Key, T, E)]), I1).
%% A HEADER'S ENUM KEEPS ITS NAMESPACE PATH TOO, without being an item to load (0.112): a function the shipped library
%% defines is called by its Itanium name, and an enum among its parameters is a nested name there --
%% `to_chars(char *, char *, double, chars_format)' is `_ZNSt3__18to_charsEPcS0_dNS_12chars_formatE' -- where the
%% mangler took it for a program's global enum (`12chars_format', cpp_ita_type_) and the link named six to_chars
cpp_enum_ns_name(declare(_, base(_, [E])), N) :- ( E = enum(N, Es) ; E = enum_class(N, Es) ), atom(N), N \== anon, Es \== none, !.
cpp_index_key(Qs, Path, N, Key) :- cpp_ns_named_path(Path, NP), memberchk(q(Ns, N, NP), Qs), Ns \== bare, !, atomic_list_concat([Ns, '.', N], Key).   % by the item's WHOLE named path
cpp_index_key(_, _, N, N).
%% the NAMED segments of a path: an inline namespace (`inline(N)', the reader's mark) is skipped, so libc++'s
%% `std::ranges::__cpo::iter_move' keys as `ranges.iter_move' and `ranges::iter_move' finds it
cpp_ns_named_path(Path, NP) :- Path \== c, findall(S, ( member(S, Path), atom(S) ), NP).
%% THE BARE USES INSIDE A DEEPER NAMESPACE GO TO THE KEY: `id(N)', `typedef(N)', `tmpl(N, As)' of a colliding name in
%% that namespace's items -- unless the item declares a parameter, a local, a member or a capture of the name, which
%% shadows it there (then that item's `id's are left alone; its types are still rewritten). A CLASS DECLARES ITS MEMBERS'
%% NAMES, a function its parameters' and its locals' (0.182): the search for a class's own stops at each method,
%% function, constructor, destructor and lambda, which shadow only inside themselves. libc++ 22's
%% `__adjacent_transform::__fn' has an `operator()(_Range &&, _Fn &&__fn)', the search went through that member's
%% parameters (an operator's name is no atom, and the method rule takes an atom), and the class's base
%% `__range_adaptor_closure<__fn<_Np>>' kept the bare `__fn', another namespace's: `template_without_body('__fn')' for
%% every `views::adjacent_transform'. A method named by an atom counts its own parameters inside it now too.
cpp_qualify_body(Qs, Path, I, I2) :- Qs \== [], cpp_ns_named_path(Path, NP), !,
    findall(N-K, ( member(q(Ns, N, NP), Qs), Ns \== bare, atomic_list_concat([Ns, '.', N], K) ), Map),
    ( Map == [] -> I1 = I ; cpp_blk_fn_keys(I, Map, I0), cpp_rename_names(I0, Map, I1) ),
    cpp_qualify_paths(I1, NP, Qs, I2).
cpp_qualify_body(_, _, I, I).
%% ... a block's declaration of a function is of the innermost namespace around (1.6.282; [basic.link]/6): `int t() { int g(); return g(); }' in s, beside a global g, called the global one
cpp_blk_fn_keys(I, Map, I1) :- \+ \+ ( ck_sub_term(B, I), nonvar(B), B = block(Ss), is_list(Ss), member(X, Ss), nonvar(X), cpp_blk_fn_decl(X, Map) ), !, cpp_blk_fn_put(I, no, Map, I1).
cpp_blk_fn_keys(I, _, I).
cpp_blk_fn_decl(declaration(_, _, _, Vs), Map) :- is_list(Vs), member(var(N, fn(_, _, _), none), Vs), atom(N), memberchk(N-_, Map).
cpp_blk_fn_put(T, _, _, T) :- \+ compound(T), !.
cpp_blk_fn_put(var(N, fn(R, Ps, V), none), yes, Map, var(K, fn(R, Ps, V), none)) :- atom(N), memberchk(N-K, Map), !.
cpp_blk_fn_put(T, In, Map, T1) :- T =.. [F|As], ( F == block -> In1 = yes ; In1 = In ), cpp_blk_fn_puts(As, In1, Map, Bs), T1 =.. [F|Bs].
cpp_blk_fn_puts([], _, _, []).
cpp_blk_fn_puts([A|As], In, Map, [B|Bs]) :- cpp_blk_fn_put(A, In, Map, B), cpp_blk_fn_puts(As, In, Map, Bs).
%% ... AND A NAME QUALIFIED RELATIVE TO THE ITEM'S NAMESPACE IS MADE ABSOLUTE (0.112), where the item's own namespace
%% is known: `__transform::__fn{}' written inside `namespace views' is `std::ranges::views::__transform::__fn', found by
%% C++'s rule, the enclosing namespaces searched from the innermost out ([namespace.qual]) -- the first that declares
%% the name wins, the outermost (bare) one included. cpp_ns_key then finds the key by the path's suffixes, longest
%% first. Only a collided name is looked at; anything else keeps the qualifier as written.
cpp_qualify_paths(T, _, _, T) :- \+ compound(T), !.
%% ... A CLASS, AND A BLOCK, THAT HAS A CLASS OF A NAMESPACE'S NAME HIDES THE NAMESPACE IN ITS PATHS ([basic.lookup.unqual]/8; 1.6.300): `n::f()' in an X with its own class n, beside a namespace n with an f, called the
%% namespace's f where another namespace had one too, with no word, in every version; such names stand before the rows, h(Name)
cpp_qualify_paths(scoped(P, X), NP, Qs, scoped(P, X1)) :- Qs = [h(_)|_], is_list(P), P = [S|_], memberchk(h(S), Qs), !, cpp_qualify_paths(X, NP, Qs, X1).
cpp_qualify_paths(T, NP, Qs, T2) :- cpp_path_hiders(T, Hs), Hs \== [], findall(h(H), ( member(H, Hs), \+ memberchk(h(H), Qs) ), Ns), Ns \== [], !, append(Ns, Qs, Qs1), T =.. [F|As], cpp_qualify_paths_l(As, NP, Qs1, As1), T2 =.. [F|As1].
%% ... a path that begins with an enumeration of the file's, beside a namespace of its name elsewhere, is the file's (1.6.300)
cpp_qualify_paths(scoped([S|P], X), NP, Qs, scoped([global|P1], X1)) :- atom(S), cpp_path_enum_first(S, NP, Pre), !, append(Pre, [S|P], P1), cpp_qualify_paths(X, NP, Qs, X1).
cpp_qualify_paths(scoped(P, X), NP, Qs, scoped([S1|P1], X1)) :- is_list(P), append(Pre, [S|P0], P), Pre = [_|_], Pre \== [global], ( S = tmpl(N, As) -> true ; atom(S), N = S ), cpp_path_key(Pre, N, NP, Qs, K), \+ catch('$cpp_ns_nkey'(K, _), _, fail), !,   % A PATH THROUGH A CLASS OF A NAMESPACE (1.6.214)
    ( S = tmpl(_, _) -> cpp_qualify_paths_l(As, NP, Qs, Bs), S1 = tmpl(K, Bs) ; S1 = K ), cpp_qualify_paths_l(P0, NP, Qs, P1), cpp_qualify_paths(X, NP, Qs, X1).
cpp_qualify_paths(scoped(P, X), NP, Qs, id(SN)) :- is_list(P), cpp_qual_set(P, X, NP, Qs, SN), !.   % (1.6.282)
cpp_qualify_paths(scoped(P, X), NP, Qs, scoped(P1, X1)) :- !, cpp_qualify_paths(X, NP, Qs, X1),
    ( cpp_scoped_last(X, N), cpp_abs_ns_path(P, N, NP, Qs, P2) -> P1 = P2 ; cpp_path_ns_abs(P, NP, P2) -> P1 = P2 ; P = [D|R], nonvar(D), D = decltype(_) -> cpp_qualify_paths(D, NP, Qs, D1), P1 = [D1|R] ; P1 = P ).
cpp_qualify_paths(T, NP, Qs, T2) :- T =.. [F|As], cpp_qualify_paths_l(As, NP, Qs, As1), T2 =.. [F|As1].
%% ... a path from its place to a namespace whose last name a class or an enumeration has elsewhere is written whole, so that no later pass takes the other (1.6.300): `c::b::v' of `namespace n1 { namespace c { namespace b { enum { v = 21 }; } } }' beside an `enum class b { v = 31 };' was 31
cpp_path_ns_abs([S|R], NP, [global|F]) :- atom(S), S \== global, \+ ( member(X, R), \+ atom(X) ), nb_current('$cpp_qual_tags', Ts), Ts = [_|_], ccl_last([S|R], E), memberchk(c(E, _), Ts), length(NP, N),
    between(0, N, J), K is N - J, length(Pre, K), append(Pre, _, NP), ( memberchk(c(S, Pre), Ts) -> !, fail ; append(Pre, [S], FS), catch('$cpp_ns_path'(FS), _, fail) ), !, append(Pre, [S|R], F), catch('$cpp_ns_path'(F), _, fail).
cpp_path_enum_first(S, NP, Pre) :- nb_current('$cpp_qual_tags', Ts), Ts = [_|_], memberchk(e(S, _), Ts), length(NP, N), between(0, N, J), K is N - J, length(Pre, K), append(Pre, _, NP), ( memberchk(c(S, Pre), Ts) ; memberchk(n(Pre, S), Ts) ; memberchk(n(Pre, inline(S)), Ts) ), !, memberchk(e(S, Pre), Ts).
cpp_path_hiders(T, Hs) :- ( T = class(_, _, _, Ms) ; T = struct(_, Ms) ; T = block(Ms) ), is_list(Ms), catch('$cpp_ns_names'(Nn), _, fail), Nn \== [], findall(H, ( member(M, Ms), nonvar(M), cpp_path_hider(M, H), atom(H), memberchk(H, Nn) ), Hs).
cpp_path_hider(nested(B), H) :- cpp_lk_tag_name(B, H).
cpp_path_hider(member(B, _, _), H) :- cpp_lk_tag_name(B, H), B = base(_, [S]), arg(2, S, X), X \== none.
cpp_path_hider(declare(_, B), H) :- cpp_lk_tag_name(B, H).
cpp_path_hider(declaration(_, _, B, _), H) :- cpp_lk_tag_name(B, H), B = base(_, [S]), \+ ( arg(2, S, X), X == none ).
cpp_path_hider(typedef(_, Vs), H) :- is_list(Vs), member(var(H, _, _), Vs).
cpp_path_hider(template(_, _, M), H) :- nonvar(M), cpp_path_hider(M, H).
cpp_qualify_paths_l([], _, _, []).
cpp_qualify_paths_l([A|As], NP, Qs, [A1|As1]) :- cpp_qualify_paths(A, NP, Qs, A1), cpp_qualify_paths_l(As, NP, Qs, As1).
%% ... the key of the class N that a path's namespaces have: `core::Tr<int>::id()', `typename core::Tr<T>::Ty' and `core::Cl::E' beside another Tr and Cl of the file were
%% the file's, with no word, since a path's last name alone was looked for in its namespace
cpp_path_key(Pre, N, NP, Qs, K) :- forall(member(S, Pre), atom(S)), ( cpp_abs_ns_path(Pre, N, NP, Qs, Cand) -> true ; findall(C, ( member(q(_, N, C), Qs), append(_, Pre, C) ), [Cand]) ), memberchk(q(Ns, N, Cand), Qs), Ns \== bare, atomic_list_concat([Ns, '.', N], K).
cpp_scoped_last(N, N) :- atom(N), !.
cpp_scoped_last(tmpl(N, _), N) :- atom(N).
cpp_abs_ns_path([global|P], N, _, Qs, Cand) :- !, forall(member(S, P), atom(S)), ( P \== [], memberchk(q(_, N, P), Qs) -> Cand = P ; cpp_anon_in(P, N, Qs, Cand) ).
cpp_abs_ns_path(P, N, NP, Qs, Cand) :- P \== [], forall(member(S, P), atom(S)), memberchk(q(_, N, _), Qs),
    length(NP, Len), between(0, Len, J), K is Len - J, length(Pre, K), append(Pre, _, NP), append(Pre, P, Cand0), \+ ( Pre \== [], P = [S1|_], \+ catch('$cpp_ns_seen'(S1, Pre), _, fail), cpp_ns_outer_seen(Pre, S1) ),
    ( memberchk(q(_, N, Cand0), Qs) -> Cand = Cand0 ; cpp_ns_canon(Cand0, Cand1), memberchk(q(_, N, Cand1), Qs) -> Cand = Cand1 ; cpp_anon_in(Cand0, N, Qs, Cand) -> true ; catch('$cpp_ns_dir'(Cand0, _), _, fail), cpp_dir_closure([Cand0], [], [_|Cs]), member(Cand, Cs), memberchk(q(_, N, Cand), Qs) ), !.    % ... or in a namespace that its using-directives nominate ([namespace.qual]/2; 1.6.204)
%% ... a path written through an inline namespace (1.6.196; [namespace.def]/7): `using namespace a::c;' and `using a::c::h;' of `namespace a { inline
%% namespace c { int h(); } }', whose names are a's, found none of them where the file declares one of their name
cpp_ns_canon(P, C) :- catch('$cpp_inline_ns'(_), _, fail), !, cpp_ns_canon_(P, [], C), C \== P.
cpp_ns_canon_([], _, []).
cpp_ns_canon_([S|Ss], Pre, C) :- append(Pre, [S], P1), ( '$cpp_inline_ns'(P1) -> C = C1 ; C = [S|C1] ), cpp_ns_canon_(Ss, P1, C1).
%% ... and a namespace's UNNAMED namespace where the namespace itself declares no such name ([namespace.qual]/2: the members of
%% the namespaces its using-directives nominate, the unnamed one's implicit directive among them; 0.192): `n::deep()' and `::helper()'
%% ... AND AN UNNAMED NAMESPACE ANYWHERE IN THE PATH (1.6.172): `deep::g' and `using namespace deep;' over `namespace { namespace
%% deep { ... } }' name the path `_GLOBAL__N_<tag>.deep', whose named segments are the written ones
cpp_anon_in(P, N, Qs, Cand) :- cpp_named_segs(P, Nm), member(q(_, N, Cand), Qs), cpp_anon_ns_path(Cand), cpp_named_segs(Cand, Nm), !.
cpp_named_segs(P, Nm) :- findall(S, ( member(S, P), \+ cpp_anon_seg(S) ), Nm).
cpp_rename_names(T, _, T) :- \+ compound(T), !.
cpp_rename_names(tparam(template, P, D), Map, tparam(template, P, K)) :- atom(D), memberchk(D-K, Map), !.   % a template parameter's default template (1.6.214)
cpp_rename_names(scoped(P, operator(conv(T))), Map, scoped(P1, operator(conv(T1)))) :- !, cpp_rename_names(T, Map, T1), cpp_rename_names(scoped(P, '$conv'), Map, scoped(P1, _)).   % the type of a conversion function's name (1.6.296): `C::operator A() const { ... }' out of its class beside another namespace's A was an undefined reference
cpp_rename_names(scoped([D|P], X), Map, scoped([D1|P], X1)) :- nonvar(D), D = decltype(_), Map \== [], !, cpp_rename_names(D, Map, D1), cpp_rename_targs([X], Map, [X1]).   % a decltype before `::' holds this place's names (1.6.300): `decltype(f<R<4>>())::num' beside another namespace's f was `template_without_body(f)'
cpp_rename_names(scoped([S0|P], X), Map, scoped(P1, X)) :- cpp_rename_qualifier(S0, Map, S), !, ( atom(S), catch('$cpp_ns_nkey'(S, Ps), _, fail) -> append(Ps, P, P1) ; P1 = [S|P] ).   % (a namespace's key, which it has where another namespace has an entity of its name, is its whole path, 1.6.300: `n::m k;' over an enumeration m of n8::n beside n10's `namespace n { typedef int n; }' was `unknown type name 'm'')
%%   % THE FIRST SEGMENT of a qualified name is looked up in the item's own scope ([basic.lookup.qual]/1): `__base::__visit_alt(...)' inside `namespace visitation' is visitation's class
cpp_rename_names(scoped(P, X), Map, scoped(P1, X1)) :- memberchk('$deep'-yes, Map), !, cpp_rename_path(P, Map, P1), cpp_rename_last(X, Map, X1).   % a LOCAL CLASS's name (0.121) is renamed in the template arguments of a qualified name too: `std::vector<P>' (cpp_stmts)
cpp_rename_names(scoped(P, X), Map, scoped(P1, X1)) :- is_list(P), cpp_anon_map(Map, AMap), AMap \== [], !, cpp_rename_path(P, AMap, P1), cpp_rename_last(X, AMap, X1).   % ... and an UNNAMED NAMESPACE's name (1.6.165): it is keyed by its path with no bare entry (cpp_anon_quals/3), so no later read finds it -- `T<X>::get()' and `T<&an>::get()' over an unnamed namespace's class and object made an instance over the bare name, `variable has incomplete type 'X'' and `use of undeclared identifier 'an''
cpp_rename_names(scoped([S|P], X), Map, scoped(P1, X)) :- atom(S), memberchk('$nsp'(S)-P0, Map), !, append(P0, P, P1).   % a namespace that a using-directive brings (cpp_dir_spaces/3)
cpp_rename_names(scoped(P, X), Map, scoped(P1, X1)) :- is_list(P), Map \== [], \+ nb_current('$cpp_in_lib', yes), ( X = tmpl(_, _) ; member(S1, P), nonvar(S1), S1 = tmpl(_, _) ), !, cpp_rename_targs(P, Map, P1), cpp_rename_targs([X], Map, [X1]).   % ... but the names in its template arguments are this place's (1.6.274): `same<decltype(pk().v), int>::v' beside another namespace's pk
cpp_rename_names(scoped(P, X), _, scoped(P, X)) :- !.                                    % the rest of a qualified name is resolved where it is read (cpp_ns_key), never rewritten here
cpp_rename_names(id(N), Map, id(K)) :- atom(N), memberchk(N-K, Map), !.
cpp_rename_names(friend_class(N), Map, friend_class(K)) :- atom(N), memberchk(N-K, Map), catch('$cpp_ns_tag'(K), _, fail), !.   % `friend struct S;' and `template <class T> friend struct S;' name the namespace's own S ([namespace.memdef]/3): beside another namespace's, the key's class was no friend, `calling a private constructor'
cpp_rename_names(typedef(N), Map, typedef(K)) :- atom(N), memberchk(N-K, Map), !.
cpp_rename_names(memptr(N, Q, T), Map, memptr(K, Q, T1)) :- atom(N), memberchk(N-K, Map), !, cpp_rename_names(T, Map, T1).   % a pointer to a member's class (1.6.282): `int P::*d = &P::e;' of a local class P was `different classes ('P' vs 'P')'
cpp_rename_names(tmpl(N, As), Map, tmpl(K, As1)) :- atom(N), memberchk(N-K, Map), !, cpp_rename_names(As, Map, As1).
cpp_rename_names(base(Acc, N), Map, base(Acc, K)) :- cpp_base_access(Acc), atom(N), memberchk(N-K, Map), !.            % a BASE CLAUSE naming the colliding name (0.101): `struct D : Base' inside the deeper namespace is that namespace's Base
cpp_rename_names(init(N, As), Map, init(K, As1)) :- atom(N), memberchk(N-K, Map), once(( catch('$cpp_ns_tag'(K), _, fail) ; catch('$cpp_ns_td'(K), _, fail) )), !, cpp_rename_names(As, Map, As1).   % ... AND ITS INITIALIZER (1.6.274): `struct D : S { D(int a) : S(a) {} };' beside another namespace's S was `type 'c0::S' is not a direct or virtual base of 'D''
cpp_rename_names(base(Acc, virtual(N)), Map, base(Acc, virtual(K))) :- cpp_base_access(Acc), atom(N), memberchk(N-K, Map), !.
cpp_rename_names(class(N, none), Map, class(K, none)) :- atom(N), memberchk('$deep'-yes, Map), memberchk(N-K, Map), !.   % ... `class U u;' of a local class (1.6.214)
cpp_rename_names(E, Map, E1) :- functor(E, F, 2), memberchk(F, [struct, union, class, enum]), arg(2, E, none), arg(1, E, N), atom(N), memberchk(N-K, Map), ( memberchk('$deep'-yes, Map) -> true ; catch('$cpp_ns_tag'(K), _, fail) ), !, E1 =.. [F, K, none].   % a LOCAL struct or union named by its ELABORATED specifier, `struct P p' and `sizeof(union U)' (0.201), and a namespace's class or enumeration of a collided name (1.6.214; [basic.lookup.elab]/2, `$cpp_ns_tag'/1): `namespace n { struct T { long b; }; struct T t; }' beside a file's T was the file's, `no member named 'b''
cpp_rename_names(template(L, TPs, I), Map, template(L, TPs1, I1)) :- nb_current('$cpp_nsrw_at', at(_)), is_list(TPs), Map \== [], !, findall(P, member(tparam(_, P, _), TPs), Ps), findall(N-K, ( member(N-K, Map), \+ memberchk(N, Ps) ), Map1), cpp_rename_names(TPs, Map1, TPs1), cpp_rename_names(I, ['$tps'-Ps|Map1], I1).   % a template's parameters hide the namespace's names too (1.6.214)
cpp_rename_names(var(scoped(P, N), T, I), Map, var(S1, T1, I1)) :- is_list(P), compound(I), cpp_rename_class_names(var(scoped(P, N), T, I), Map, Cs), Cs \== [], !,   % a static data member's initializer is in its class's scope ([class.static.data]/3; 1.6.294): `int K::s = v;' beside the namespace's own v took that one, with no word
    cpp_rename_names(scoped(P, N), Map, S1), cpp_rename_names(T, Map, T1), findall(N1-K, ( member(N1-K, Map), \+ memberchk(N1, Cs) ), Map1), cpp_rename_names(I, Map1, I1).
cpp_rename_names(T, Map, T2) :- functor(T, F, _), memberchk(F, [function, method, ctor, ctor_def, dtor_def, lambda, class, struct, requires_expr]), !,   % (a requirement's parameters too, 1.6.299: `requires(T f) { f(1); }' in a namespace with an f was true of an int, with no word)
   
    T =.. [F|As], cpp_declared_list(As, [], Ds), cpp_rename_class_names(T, Map, Cs), ( Ds == [], Cs == [] -> Map1 = Map ; findall(N-K, ( member(N-K, Map), \+ memberchk(N, Ds), \+ memberchk(N, Cs) ), Map1) ),
    (   F \== class, F \== struct, Ds \== [], nb_current('$cpp_nsrw_at', at(_)), findall(E, ( member(N-K, Map), memberchk(N, Ds), \+ memberchk(N, Cs), ( E = N-K ; E = utag(N)-K ) ), HM), HM \== [] -> cpp_hid(T, HM, T1), T1 =.. [F|As0]   % a local's name is the namespace's outside the local's scope (1.6.214)
    ;   As0 = As, T1 = T ),
    ( Map1 == [] -> T2 = T1 ; cpp_rename_list(As0, Map1, As1), T2 =.. [F|As1] ).
cpp_rename_names(T, Map, T2) :- T =.. [F|As], cpp_rename_list(As, Map, As1), T2 =.. [F|As1].
cpp_rename_targs([], _, []).
cpp_rename_targs([S|Ss], Map, [S1|Ss1]) :- ( nonvar(S), S = tmpl(N, As) -> cpp_rename_names(As, Map, As1), S1 = tmpl(N, As1) ; S1 = S ), cpp_rename_targs(Ss, Map, Ss1).
%% A DEPENDENT BASE'S MEMBER IS NO MEANING OF A TEMPLATE'S BARE NAME ([temp.dep]/3; 1.6.214): `int val = 50; int get(); template <class T> struct D : B<T> { int a() { return val + get();
%% } };' over a B with a member val and a get() names the file's two, which were declared before it; each instance took the base's, with no word, since it asks its bases
%% when they are known. The names that the template's own class and its bases that are not dependent do not have, that a dependent base has and that an enclosing
%% scope declared before the template are written by their path, scope by scope, in the class and in its members defined out of it. A name that no scope declares is
%% found in the base still, where clang++ refuses it
cpp_nd_units(Flat, Us0, Us) :- ( member(in(P, template(_, TPs, declare(_, base(_, [class(_, _, Bs, _)])))), Flat), P \== c, is_list(Bs), cpp_nd_dep_bases(Bs, TPs, [_|_])
    ->  findall(unit(Is1), ( member(unit(Is), Us0), cpp_reset('$cpp_nd_seen'/2), cpp_reset('$cpp_nd_cls'/3), cpp_reset('$cpp_nd_map'/2), cpp_nd_items(Is, [], Is1) ), Us) ; Us = Us0 ).
cpp_nd_dep_bases(Bs, TPs, Ds) :- findall(P, member(tparam(_, P, _), TPs), Ps), findall(N, ( member(base(_, B0), Bs), ( B0 = virtual(B) -> true ; B = B0 ), once(( member(P, Ps), cpp_mentions(B, P) )), ( B = scoped(_, X) -> true ; X = B ), X = tmpl(N, _), atom(N) ), Ds).
cpp_nd_items([], _, []).
cpp_nd_items([I|Is], NP, [J|Js]) :- cpp_nd_item(I, NP, J), cpp_nd_note(I, NP), cpp_nd_items(Is, NP, Js).
cpp_nd_item(namespace(L, N, Js), NP, namespace(L, N, Js1)) :- is_list(Js), !, ( cpp_ns_named_path([N], [M]) -> append(NP, [M], NP1) ; NP1 = NP ), cpp_nd_items(Js, NP1, Js1).
cpp_nd_item(include(L, S, file(F, raw, unit(Js))), NP, include(L, S, file(F, raw, unit(Js1)))) :- is_list(Js), !, cpp_nd_items(Js, NP, Js1).
cpp_nd_item(template(L, TPs, declare(L1, base(Q, [class(K, C, Bs, Ms)]))), NP, template(L, TPs, declare(L1, base(Q, [C1])))) :- atom(C), is_list(Bs), is_list(Ms), cpp_nd_dep_bases(Bs, TPs, Ds), Ds \== [], !,
    findall(P, member(tparam(_, P, _), TPs), Ps), cpp_nd_names(Ms, Own), cpp_ns_bases(Bs, Ps, Nd), cpp_nd_cls_names(Nd, 0, Ns1), append([Ps, Own, Ns1], Ex), cpp_nd_cls_names(Ds, 0, Ns2), sort(Ns2, Ns),
    findall(N-scoped(P1, N), ( member(N, Ns), \+ memberchk(N, Ex), cpp_nd_visible(N, NP, P1) ), Map), ( Map == [] -> true ; assertz('$cpp_nd_map'(C, Map)) ), cpp_hid(class(K, C, Bs, Ms), Map, C1).
cpp_nd_item(template(L, TPs, I), _, template(L, TPs, J)) :- ( I = function(_, _, _, scoped(P, _), _, _, _) -> true ; I = ctor_def(_, C, _, _, _, _), cpp_def_path(C, P) -> true ; I = dtor_def(_, C, _, _), cpp_def_path(C, P) ),
    member(S, P), ( S = tmpl(N, _) -> true ; N = S ), atom(N), '$cpp_nd_map'(N, Map), !, cpp_hid(I, Map, J).
cpp_nd_item(I, _, I).
cpp_nd_note(I, NP) :- forall(( cpp_ns_declares_now(I, N), \+ '$cpp_nd_seen'(N, NP) ), assertz('$cpp_nd_seen'(N, NP))),
    ( ( I = template(_, TPs, I1) -> findall(P, member(tparam(_, P, _), TPs), Ps) ; I1 = I, Ps = [] ), I1 = declare(_, base(_, [S])), compound(S), ( S = class(_, C, Bs, Ms) -> true ; S = struct(C, Ms), Bs = [] ), atom(C), is_list(Ms), is_list(Bs)
    ->  cpp_nd_names(Ms, Ns), cpp_ns_bases(Bs, [], Bs1), assertz('$cpp_nd_cls'(C, Ns, Bs1)) ; true ).
cpp_nd_names(Ms, Ns) :- cpp_declared_list(Ms, [], Ds0), cpp_hid_member_names(Ms, Ds1), findall(N, member(using(_, name(scoped(_, N))), Ms), Ds2), append([Ds0, Ds1, Ds2], Ns0), findall(N, ( member(N, Ns0), atom(N) ), Ns).
cpp_nd_cls_names(Bs, D, Ns) :- D < 12, D1 is D + 1, findall(N, ( member(B, Bs), once(catch('$cpp_nd_cls'(B, Ds, Bs1), _, fail)), ( member(N, Ds) ; cpp_nd_cls_names(Bs1, D1, Ns1), member(N, Ns1) ) ), Ns).
cpp_nd_visible(N, NP, P) :- findall(L-P0, ( '$cpp_nd_seen'(N, P0), append(P0, _, NP), length(P0, L) ), LPs), LPs \== [], msort(LPs, S), last(S, _-P1), ( P1 == [] -> P = [global] ; P = P1 ).
%% THE NAMES THAT A CLASS HAS BEFORE ITS NAMESPACE'S ([class.member.lookup], [basic.lookup.unqual]/8; 1.6.214): its bases' members, where the base is
%% no dependent one ([temp.dep]/3), and in a member defined out of the class the class's own. `struct D : B { int m() { return v; } };' over a B with a
%% member v, in a namespace with a v beside another scope's, read the namespace's, and `int M::m() { return v; }' too, with no word
cpp_rename_class_names(T, Map, Cs) :- nb_current('$cpp_nsrw_at', at(NP)), !,
    (   T = class(_, _, Bs, _), is_list(Bs), Bs \== [] -> ( memberchk('$tps'-Ps, Map) -> true ; Ps = [] ), cpp_ns_bases(Bs, Ps, Bs1), cpp_ns_cls_names(Bs1, NP, 0, Cs)
    ;   ( T = function(_, _, _, scoped(P, _), _, _, _) -> true ; T = ctor_def(_, C, _, _, _, _), cpp_def_path(C, P) ; T = dtor_def(_, C, _, _), cpp_def_path(C, P) ; T = var(scoped(P, _), _, _) ) -> findall(N, ( member(S, P), ( S = tmpl(N, _) -> true ; N = S ), atom(N) ), Bs1), cpp_ns_cls_names(Bs1, NP, 0, Cs)
    ;   Cs = [] ).
cpp_rename_class_names(_, _, []).
cpp_def_path(C, P) :- ( C = scoped(Fr, N) -> append(Fr, [N], P) ; P = [C] ).
%% THE TABLES OF THIS PART ARE DECLARED WHERE A HEADER'S ITEMS ARE WRITTEN (1.6.283; ccl_ast_write/2): the write qualifies each item with them before any desugaring has run, and
%% 1.6.282 asked one that nothing had declared yet, so no C++ header's read was kept: each build read libc++ again, 23 s for <algorithm> where the kept read takes 1. What a table holds stays
cpp_ns_tables :- forall(member(P, ['$cpp_amb'/3, '$cpp_ns_barecls'/1, '$cpp_ns_nkey'/2, '$cpp_ns_ekey'/2, '$cpp_dbg_ns'/2, '$cpp_dbg_targs'/2, '$cpp_dbg_tnamed'/2, '$cpp_dir_cur'/3, '$cpp_dir_had'/5, '$cpp_file_has'/1, '$cpp_inline_ns'/1, '$cpp_nd_cls'/3, '$cpp_nd_map'/2, '$cpp_nd_seen'/2, '$cpp_ns_alias'/1, '$cpp_ns_cls'/4, '$cpp_ns_dir'/2, '$cpp_ns_has'/2, '$cpp_ns_inl'/1, '$cpp_ns_kind'/4, '$cpp_ns_libkeyed'/1, '$cpp_ns_libname'/2, '$cpp_ns_names'/1, '$cpp_ns_open'/1, '$cpp_ns_own'/1, '$cpp_ns_path'/1, '$cpp_ns_seen'/2, '$cpp_ns_tag'/1, '$cpp_ns_td'/1, '$cpp_ns_ty'/2, '$cpp_ns_use'/3, '$cpp_own_ns'/2, '$cpp_own_ns_full'/2, '$cpp_split'/3, '$cpp_type_ns'/2, '$cpp_udecl'/2, '$cpp_using_had'/3, '$cpp_using_join'/2]), dynamic(P)).
%% ... each class of the program's namespaces with its members' names and the names of its bases, '$cpp_ns_cls'(Name, NsPath, Names, Bases)
cpp_ns_classes_note(Flat) :- cpp_reset('$cpp_ns_cls'/4), forall(( member(in(P, I), Flat), P \== c, cpp_ns_named_path(P, NP) ), cpp_ns_class_note(I, [], NP)).
cpp_ns_class_note(template(_, TPs, I), Ps0, NP) :- is_list(TPs), !, findall(P, member(tparam(_, P, _), TPs), Ps1), append(Ps1, Ps0, Ps), cpp_ns_class_note(I, Ps, NP).
cpp_ns_class_note(I, Ps, NP) :- ( I = declare(_, base(_, [S])) ; I = declaration(_, _, base(_, [S]), _) ; I = nested(base(_, [S])) ), compound(S), ( S = class(_, C, Bs, Ms) -> true ; S = struct(C, Ms), Bs = [] ), atom(C), is_list(Ms), is_list(Bs), !,
    cpp_lk_own([Ms], [Ms0]), cpp_declared_list(Ms0, [], Ds0), cpp_hid_member_names(Ms, Ds1),   % (a friend is no member, 1.6.299)
    findall(N, member(using(_, name(scoped(_, N))), Ms), Ds2), append([Ds0, Ds1, Ds2], Ds), cpp_ns_bases(Bs, Ps, Bs0), ( member(base(_, Bd), Bs), member(Pd, Ps), cpp_mentions(Bd, Pd) -> Bs1 = ['$unknown'|Bs0] ; Bs1 = Bs0 ), assertz('$cpp_ns_cls'(C, NP, Ds, Bs1)),   % (a dependent base's members are an instance's, which a class over it has, 1.6.300)
   
    forall(member(M, Ms), cpp_ns_class_note(M, Ps, NP)).
cpp_ns_class_note(_, _, _).
cpp_ns_bases(Bs, Ps, Ns) :- findall(N, ( member(base(_, B0), Bs), ( B0 = virtual(B) -> true ; B = B0 ), \+ ( member(P, Ps), cpp_mentions(B, P) ), ( B = scoped(Pt, X) -> true ; Pt = [], X = B ), ( X = tmpl(N, _) -> true ; memberchk(tmpl(_, _), Pt) -> N = '$unknown' ; N = X ), atom(N) ), Ns).   % (a class that a template's member type names, `H<B>::type', is not told here, 1.6.300)
cpp_ns_cls_names(Bs, NP, D, Ns) :- D < 12, D1 is D + 1, findall(N, ( member(B0, Bs), ( B0 == '$unknown' -> N = '$unknown' ; cpp_ns_cls_alias(B0, 0, B), cpp_ns_cls_near(B, NP, P, Ds, Bs1), ( member(N, Ds) ; cpp_ns_cls_names(Bs1, P, D1, Ns1), member(N, Ns1) ) ) ), Ns).
%% ... a base that a typedef or an alias names is its class (1.6.300)
cpp_ns_cls_alias(B, D, C) :- ( D < 8, \+ catch('$cpp_ns_cls'(B, _, _, _), _, fail), catch(ccl_typedef_of(B, T), _, fail), nonvar(T), T = base(_, [S]), ( S = typedef(X) -> true ; compound(S), ( S = class(_, X, _, _) -> true ; arg(1, S, X) ) ), ( X = tmpl(B1, _) -> true ; X = scoped(_, B1) -> true ; B1 = X ), atom(B1), B1 \== B -> D1 is D + 1, cpp_ns_cls_alias(B1, D1, C) ; C = B ).
cpp_ns_cls_near(B, NP, P, Ds, Bs) :- findall(L-c(P1, Ds1, Bs1), ( catch('$cpp_ns_cls'(B, P1, Ds1, Bs1), _, fail), ( append(P1, _, NP) -> length(P1, L) ; L = -1 ) ), Cs), Cs \== [], msort(Cs, S), last(S, _-c(P, Ds, Bs)).
%% the entries of a map whose key is an unnamed namespace's, `_GLOBAL__N_<tag>.N'
cpp_anon_map(Map, AMap) :- findall(N-K, ( member(N-K, Map), atom(K), sub_atom(K, _, 11, _, '_GLOBAL__N_') ), AMap0), !, AMap = AMap0.
cpp_rename_qualifier(N, Map, K) :- atom(N), memberchk(N-K, Map), \+ sub_atom(K, 0, _, _, '$amb+').
cpp_rename_qualifier(tmpl(N, As), Map, tmpl(K, As1)) :- atom(N), memberchk(N-K, Map), cpp_rename_names(As, Map, As1).
cpp_rename_list([], _, []).
cpp_rename_list([A|As], Map, [A1|As1]) :- cpp_rename_names(A, Map, A1), cpp_rename_list(As, Map, As1).
cpp_rename_path([], _, []).
cpp_rename_path([S|Ss], Map, [S1|Ss1]) :- cpp_rename_last(S, Map, S1), cpp_rename_path(Ss, Map, Ss1).
cpp_rename_last(tmpl(N, As), Map, tmpl(N, As1)) :- !, cpp_rename_names(As, Map, As1).
cpp_rename_last(X, _, X).
cpp_declared_names(T, Ds, Ds) :- \+ compound(T), !.
cpp_declared_names(param(_, N), Ds, [N|Ds]) :- atom(N), !.
cpp_declared_names(param(_, N, _), Ds, [N|Ds]) :- atom(N), !.
cpp_declared_names(var(N, _, _), Ds, [N|Ds]) :- atom(N), !.
cpp_declared_names(member(_, N, _), Ds, [N|Ds]) :- atom(N), !.
cpp_declared_names(method(_, _, _, N, _, _, _), Ds, Ds1) :- !, ( atom(N) -> Ds1 = [N|Ds] ; Ds1 = Ds ).   % a class's own method of the name shadows the namespace's: vector's `begin()' beside std::begin
cpp_declared_names(function(_, _, _, N, _, _, _), Ds, Ds1) :- !, ( atom(N) -> Ds1 = [N|Ds] ; Ds1 = Ds ).
cpp_declared_names(T, Ds, Ds) :- functor(T, F, _), memberchk(F, [ctor, dtor, ctor_def, dtor_def, lambda, requires_expr]), !.   % (above) their names shadow inside them only
cpp_declared_names(typedef(_, Vs), Ds0, Ds) :- !, findall(N, member(var(N, _, _), Vs), Ns), append(Ns, Ds0, Ds).
%% ... A TYPE DEFINED IN IT IS ITS NAME, AND AN ENUMERATION OF NO SCOPE ITS ENUMERATORS TOO; A CLASS'S MEMBERS ARE ITS OWN ([basic.scope.class]/1, [basic.lookup.unqual]/8; 1.6.294): `struct V { struct S {
%% static int z; }; int f() { return S::z; } };' in a namespace with an S beside the file's own read the namespace's, and a nested class's member `v' hid the namespace's v in the class about it, WRONG VALUES WITH NO WORD
cpp_declared_names(T, Ds0, Ds) :- ( T = class(_, N, _, Ms) ; T = struct(N, Ms) ; T = union(N, Ms) ; T = enum_class(N, Ms) ), atom(N), N \== anon, is_list(Ms), !, Ds = [N|Ds0].
cpp_declared_names(enum(N, Es), Ds0, Ds) :- is_list(Es), !, findall(E, member(enumerator(E, _), Es), Ns0), ( atom(N), N \== anon -> Ns = [N|Ns0] ; Ns = Ns0 ), append(Ns, Ds0, Ds).
cpp_declared_names(cap(_, N), Ds, [N|Ds]) :- atom(N), !.
cpp_declared_names(T, Ds0, Ds) :- T =.. [_|As], cpp_declared_list(As, Ds0, Ds).
cpp_declared_list([], Ds, Ds).
cpp_declared_list([A|As], Ds0, Ds) :- cpp_declared_names(A, Ds0, Ds1), cpp_declared_list(As, Ds1, Ds).
%% the name inside the item is rewritten with the key, so the class registers, specializes and instantiates under it
cpp_qualify_item(N, K, template(L, TPs, I0), template(L, TPs, I)) :- !, cpp_qualify_item(N, K, I0, I).
cpp_qualify_item(N, K, declare(L, base(Q, [class(Kd, C0, Bs, Ms)])), declare(L, base(Q, [class(Kd, C, Bs, Ms)]))) :- !, cpp_qualify_name(N, K, C0, C).
cpp_qualify_item(N, K, declare(L, base(Q, [struct(N, Ms)])), declare(L, base(Q, [struct(K, Ms)]))) :- !.
cpp_qualify_item(N, K, declare(L, base(Q, [union(N, Ms)])), declare(L, base(Q, [union(K, Ms)]))) :- !.
cpp_qualify_item(N, K, ctor_def(L, N, Ps, Is, V, B), ctor_def(L, K, Ps, Is, V, B)) :- !.
cpp_qualify_item(N, K, deduction_guide(L, N, Ps, base(Q, [typedef(R0)])), deduction_guide(L, K, Ps, base(Q, [typedef(R)]))) :- !, ( cpp_qualify_name(N, K, R0, R) -> true ; R = R0 ).
cpp_qualify_item(N, K, dtor_def(L, N, V, B), dtor_def(L, K, V, B)) :- !.
cpp_qualify_item(N, K, function(L, S, R, N, Ps, V, B), function(L, S, R, K, Ps, V, B)) :- B \== none, !.
cpp_qualify_item(N, K, function(L, S, R, operator(Op), Ps, V, B), function(L, S, R, K, Ps, V, B)) :- B \== none, atom_concat('rel_ops.', N, K), cpp_free_operator(Op, Ps, N), !.   % a REL_OPS operator under its key (0.136); any other collided operator keeps the bare name, where every operator expression looks   % a DEFINED function (0.100); a declared-only one is the shipped library's symbol and keeps its name
cpp_qualify_item(N, K, declaration(L, S, B, Vs), declaration(L, S, B, Vs1)) :- Vs = [var(N, _, _)|_], !, cpp_qualify_vars(N, K, Vs, Vs1).   % a namespace-scope object: libc++'s customization point objects, `ranges::iter_move'
cpp_qualify_item(N, K, typedef(L, Vs), typedef(L, Vs1)) :- Vs = [var(N, _, _)|_], !, cpp_qualify_vars(N, K, Vs, Vs1).   % AN ALIAS TEMPLATE (0.181): std::pmr::basic_string is `pmr.basic_string', apart from the class template std::basic_string (cpp_alias_args_fit/3)
cpp_qualify_vars(_, _, [], []).
cpp_qualify_vars(N, K, [var(N, T, I)|Vs], [var(K, T, I)|Vs1]) :- !, cpp_qualify_vars(N, K, Vs, Vs1).
cpp_qualify_vars(N, K, [V|Vs], [V|Vs1]) :- cpp_qualify_vars(N, K, Vs, Vs1).
cpp_qualify_name(N, K, N, K) :- !.
cpp_qualify_name(N, K, tmpl(N, As), tmpl(K, As)) :- !.
%% THE NAMES THAT EACH NAMESPACE OF THE UNIT DECLARES (1.6.214; [namespace.qual]/2): '$cpp_ns_has'(Path, Name), the file's own of the path [], and
%% '$cpp_ns_open'(Path) where a using-directive or a form that names nothing here stands. A name by a path of a namespace that has it not was looked for by its bare
%% name in the unit's one table: `n::f(3)' beside two functions ::f called one of them, `n::v' read ::v and `n::w' m's w, with no word, where clang++ says `no
%% member named 'f' in namespace 'n'; did you mean simply 'f'?'. A header's namespace is not of the unit's own, and a path that ends in no namespace noted here is let pass
cpp_ns_members_note(Flat) :- cpp_reset('$cpp_ns_has'/2), cpp_reset('$cpp_file_has'/1), cpp_reset('$cpp_ns_open'/1), cpp_reset('$cpp_ns_ty'/2), cpp_reset('$cpp_ns_inl'/1), cpp_reset('$cpp_ns_use'/3),
    forall(( member(in(P1, _), Flat), P1 \== c, member(inline(S), P1), \+ '$cpp_ns_inl'(S) ), assertz('$cpp_ns_inl'(S))),
    forall(( member(in(P, I), Flat), ( P == c -> Q = [] ; cpp_ns_plain_segs(P, Q) ) ), ( ( cpp_ns_item_open(I) -> ( '$cpp_ns_open'(Q) -> true ; assertz('$cpp_ns_open'(Q)) ) ; true ), forall(( cpp_ns_item_name(I, N), atom(N), \+ '$cpp_ns_has'(Q, N) ), assertz('$cpp_ns_has'(Q, N))),
        ( Q == [], I \= using(_, _) -> forall(( cpp_ns_item_name(I, N2), atom(N2), \+ '$cpp_file_has'(N2) ), assertz('$cpp_file_has'(N2))) ; true ),   % (the file's own declarations, no using-declaration's name, 1.6.214)
        ( I = using(_, name(scoped(PU, NU))), atom(NU), Q \== [] -> assertz('$cpp_ns_use'(Q, NU, PU)) ; true ),
        forall(( Q \== [], cpp_ns_item_type(I, N1), atom(N1), \+ '$cpp_ns_ty'(Q, N1) ), assertz('$cpp_ns_ty'(Q, N1))) )).
cpp_ns_item_type(typedef(_, Vs), N) :- !, member(var(N, _, _), Vs).
cpp_ns_item_type(declare(_, base(_, [S])), N) :- compound(S), ( S = class(_, N, _, _) ; S = struct(N, _) ; S = union(N, _) ; S = enum(N, _) ; S = enum_class(N, _) ).
cpp_ns_plain_segs([], []).
cpp_ns_plain_segs([S|P], Q) :- ( atom(S), S \== anon, \+ cpp_anon_seg(S) -> Q = [S|Q1] ; Q = Q1 ), cpp_ns_plain_segs(P, Q1).   % an inline namespace's names and an unnamed one's are the enclosing one's
cpp_ns_item_open(using(_, namespace(_))) :- !.
cpp_ns_item_open(I) :- functor(I, F, _), \+ memberchk(F, [function, template, declaration, typedef, declare, using, static_assert, empty]).
cpp_ns_item_name(template(_, _, I), N) :- !, cpp_ns_item_name(I, N).
cpp_ns_item_name(function(_, _, _, N0, _, _, _), N) :- !, ( N0 = tmpl(N, _) -> true ; N = N0 ).
cpp_ns_item_name(using(_, X), N) :- !, ( X = namespace_alias(N, _) -> true ; ck_sub_term(N, X), atom(N) ).
cpp_ns_item_name(typedef(_, Vs), N) :- !, member(var(N0, T, _), Vs), ( N = N0 ; cpp_ns_type_name(T, N) ).
cpp_ns_item_name(declaration(_, _, B, Vs), N) :- !, ( member(var(N0, _, _), Vs), ( N0 = tmpl(N, _) -> true ; N = N0 ) ; cpp_ns_type_name(B, N) ).
cpp_ns_item_name(declare(_, B), N) :- !, cpp_ns_type_name(B, N).
cpp_ns_item_name(_, _) :- fail.
cpp_ns_type_name(ptr(_, T), N) :- !, cpp_ns_type_name(T, N).
cpp_ns_type_name(base(_, Ss), N) :- is_list(Ss), member(S, Ss), compound(S), ( S = struct(N, _) ; S = union(N, _) ; S = class(_, N0, _, _), ( N0 = tmpl(N, _) -> true ; N = N0 ) ; S = enum(N, _) ; S = enum_class(N, _) ; S = enum(_, Es), is_list(Es), member(enumerator(N, _), Es) ).
%% ... each namespace that a block opens, one with nothing in it too (1.6.214): `n::m::y' over `namespace n { namespace m { } }' was asked of no namespace m
cpp_ns_blocks(Is, N) :- is_list(Is), member(I, Is), ( I = namespace(_, N0, Js) -> ( atom(N0), N0 \== anon, N = N0 ; N0 = inline(N), atom(N) ; cpp_ns_blocks(Js, N) ) ; ( I = extern_c(_, Js1) ; I = include(_, _, file(_, raw, unit(Js1))) ), cpp_ns_blocks(Js1, N) ).
%% ... the unit's namespace P, by its last segments, has no N, and Q is the path of one that has it
cpp_ns_lacks(P, N, Q) :- nb_current('$cpp_in_lib', no), atom(N), cpp_ns_only(P), findall(S, ( member(S, P), S \== global ), NP), NP \== [], \+ ( catch('$cpp_ns_alias'(Al), _, fail), member(S1, NP), memberchk(S1, Al) ),
    \+ ( NP = [LS|_], cpp_library_namespace(LS), cpp_lib_declares(N) ),   % (std, which the program opens again, has the library's names, 1.6.294: `std::size(a)' beside the file's own size was refused)
    catch('$cpp_ns_has'(_, N), _, fail), findall(R, ( '$cpp_ns_has'(R, _), append(_, NP, R) ), Rs0), sort(Rs0, Rs), Rs = [_|_], \+ ( member(R1, Rs), ( '$cpp_ns_has'(R1, N) ; '$cpp_ns_open'(R1) ) ), \+ '$cpp_ns_open'(NP), \+ catch(cpp_ns_key(P, N, _), _, fail),
    findall(Q0, '$cpp_ns_has'(Q0, N), Qs), ( memberchk([], Qs) -> Q = [] ; Qs = [Q|_] ), !.
%% ... and the global namespace, `::f(3)' where a namespace alone has the name, unkeyed: nothing else of the program or of a header has it
cpp_ns_lacks([global], N, Q) :- nb_current('$cpp_in_lib', no), atom(N), catch('$cpp_ns_has'(_, N), _, fail), \+ '$cpp_ns_has'([], N), \+ '$cpp_ns_open'([]), findall(R, '$cpp_ns_has'(R, N), Rs), Rs = [Q], \+ catch(cpp_ns_key(Q, N, _), _, fail), !.
%% a name QUALIFIED by a namespace whose items were indexed apart (above): `__function::__value_func<...>'
cpp_ns_key([global], N, K) :- atom(N), nb_current('$cpp_in_lib', no), atom_concat('$own.', N, K), catch('$cpp_ns_own'(K), _, fail), !.   % the file's own name beside a library's object (1.6.288, cpp_lib_entity/1)
cpp_ns_key(Path, N, K) :- Path \== c, findall(S, ( member(S, Path), atom(S), S \== global ), NP), length(NP, Len), between(0, Len, J), L1 is Len - J, L1 > 0, cpp_last_n(NP, L1, Sfx), atomic_list_concat(Sfx, '.', Ns),   % the path's SUFFIXES, longest first (0.112: a collided name's key may be longer than its innermost namespace)
    atomic_list_concat([Ns, '.', N], K), ( cpp_hdr_item(K, _) -> true ; catch('$cpp_ns_own'(K), _, fail) ), \+ cpp_key_elsewhere(Path, K), !.   % a header's key, or the program's own (cpp_ns_resolve)
cpp_ns_key(Path, N, K) :- Path \== c, atom(N), cpp_cross_obj_key(Path, N, K), !.   % ... an object that another header's read declares beside a function of its name (1.6.290)
%% ... AND A NAME OF A NAMESPACE THAT STANDS IN AN UNNAMED ONE, OR THAT HOLDS ONE (1.6.172; [namespace.unnamed]/1: the unnamed
%% namespace's names are its enclosing namespace's by its using-directive, a namespace's name among them): the key of such a
%% name is its whole path with the unit's segment in it (cpp_anon_quals/3), `_GLOBAL__N_<tag>.deep.g', and the written path has
%% no such segment -- `deep::g(2)' over `namespace { namespace deep { int g(int); } }' was `no member named 'g' in namespace
%% 'deep'', and so `deep::er::t(2)' and a class and an object of it. The key whose named segments the written path ends with,
%% else the one whose named segments end with the written path, `er::t(1)' after `using namespace deep;'
cpp_ns_key(Path, N, K) :- Path \== c, atom(N), findall(S, ( member(S, Path), atom(S), S \== global ), NP), NP \== [], atom_concat('.', N, DotN),
    findall(K0-Segs, ( catch('$cpp_ns_own'(K0), _, fail), sub_atom(K0, B, _, 0, DotN), sub_atom(K0, 0, B, _, Pre), sub_atom(Pre, _, 11, _, '_GLOBAL__N_'),
                       atomic_list_concat(Segs0, '.', Pre), findall(X, ( member(X, Segs0), \+ cpp_anon_seg(X) ), Segs), Segs \== [] ), KS), KS \== [],
    ( member(K-Sg, KS), append(_, Sg, NP) -> true ; member(K-Sg, KS), append(_, NP, Sg) -> true ), !.
%% ... AND ONE BY THE NAME OF AN INLINE NAMESPACE, `a::v1::h(1)', OR BY A USING-DECLARATION OF THE PATH'S NAMESPACE, `us::g(1)' over `namespace us { using
%% a::g; }' (1.6.214; [namespace.def.general]/7, [namespace.udecl]/1): beside a function of the name at file scope each called that one, with no word
cpp_ns_key(Path, N, K) :- Path \== c, atom(N), nb_current('$cpp_in_lib', no), catch('$cpp_ns_inl'(_), _, fail), findall(S, ( member(S, Path), \+ '$cpp_ns_inl'(S) ), P1), P1 \== Path, P1 \== [], P1 \== [global], cpp_ns_key(P1, N, K), !.
cpp_ns_key(Path, N, K) :- Path \== c, atom(N), nb_current('$cpp_in_lib', no), catch('$cpp_ns_use'(_, N, _), _, fail), findall(S, ( member(S, Path), S \== global ), NP), NP \== [], '$cpp_ns_use'(Q, N, P0), append(_, NP, Q), P0 \== [global], cpp_use_path(P0, Q, P1), ( nb_current('$cpp_nk_seen', Sn) -> true ; Sn = [] ), \+ memberchk(P1-N, Sn), b_setval('$cpp_nk_seen', [P1-N|Sn]), cpp_ns_key(P1, N, K), b_setval('$cpp_nk_seen', Sn), !.   % (each namespace once: using-declarations that name one another in a ring had no end, 1.6.299)
%% ... a path from the file's scope is no other namespace's that ends with its names (1.6.300): `::m::k' of the file's `enum m { k = 1 };' beside `namespace q { namespace m { enum { k = 3 }; } }' was 3, with no word, in every version
cpp_key_elsewhere([global|P], K) :- P = [_|_], nb_current('$cpp_in_lib', no), catch('$cpp_ns_ekey'(K, FP), _, fail), FP \== P, ( catch('$cpp_ns_path'(P), _, fail) -> true ; nb_current('$cpp_qual_tags', Ts), append(Pre, [E], P), memberchk(c(E, Pre), Ts) ), !.
%% ... found from the namespace that the using-declaration stands in, outwards (1.6.282): `using d::t;' in lib is lib::d's
cpp_use_path(P0, Q, P1) :- length(Q, Len), between(0, Len, J), K0 is Len - J, length(Pre, K0), append(Pre, _, Q), append(Pre, P0, P1), '$cpp_ns_path'(P1), !.
cpp_use_path(P0, _, P0).
%% A QUALIFIED CLASS NAME THAT TWO HEADERS' READS DECLARE IN TWO NAMESPACES (0.218): a read keys apart only the names that collide
%% in it (cpp_ns_quals/2), so `__traits' is bare in <string>'s read, std::__variant_detail's (<string> holds <variant>'s
%% implementation), and bare in <charconv>'s, std::__itoa's; the first header's item answered the bare name, and `#include
%% <string>' before `#include <charconv>' refused std::from_chars, `instance_refused(..., no_member_type('__traits.unsigned',
%% type))', where `__itoa::__traits<_Tp>' meant <charconv>'s. A qualified class name whose own key no read made (cpp_ns_key/3)
%% takes, where the bare name's items stand in two or more namespaces, the qualifier names one of them and the first item is
%% another's, that namespace's items under the key one read would have given them (cpp_ns_unique_suffix/3), renamed as such a
%% read renames them (cpp_qualify_item/4, cpp_rename_names/3). The AST beside a summary writes each item's namespace path after
%% it ('$cpp_hdr_ast_ns', ccl_ast_write), so the items and the paths pair one to one, or nothing is done; a header indexed in
%% the process ('$cpp_hdr') is left as it was. Classes and class templates only: a namespace's functions and objects overload
%% and are found by other roads (std::abs is std's and std::__math's). An UNQUALIFIED use inside a namespace is renamed where its
%% item registers (0.219, cpp_hdr_load_items/2). The first item's path is asked first, and a qualifier it ends with
%% (`std::vector', `std::basic_string', most names) stops there: the bare name is that namespace's already
cpp_cross_key(Path, N, K) :-
    findall(S, ( member(S, Path), atom(S), S \== global ), Q), Q \== [],
    once('$cpp_hdr_ast_ns'(N, P1)), cpp_ns_named_path(P1, First), \+ append(_, Q, First), \+ '$cpp_hdr'(N, _),
    findall(NP, ( '$cpp_hdr_ast_ns'(N, P), cpp_ns_named_path(P, NP) ), NPs), sort(NPs, Ds),
    findall(D, ( member(D, Ds), append(_, Q, D) ), [Dk]),
    cpp_cross_make(class, N, Dk, Ds, K).
%% A QUALIFIED CALL OF A FUNCTION THAT TWO HEADERS' READS DEFINE IN TWO NAMESPACES takes its namespace's functions (0.227;
%% [namespace.qual]/2: the lookup set of a qualified name is the namespace's own declarations): every item of a name is loaded
%% under the bare name, one overload set. libc++ 22's <algorithm> holds std's `__fill(first, last, value)', its second
%% parameter a deduced sentinel, and with <format> read before it `__formatter::__fill(out, n, c)' over a difference took it,
%% the closer match: its body compared two back_insert_iterators (`no_operator(!=)'), std::format's `__formattable_with'
%% answered false and `static assertion failed' (xreadupper.cpp, over 22 only: 21's std::__fill took a fourth argument, its
%% iterator tag). A qualifier that is not std, naming one of the name's namespaces where others have items too, takes that
%% namespace's functions under the key one read would have given them (cpp_cross_make/5); std's own set is its items and the
%% ones its using-declarations bring (std::abs is std::__math's), so std keeps the bare name
cpp_cross_fn_key(Path, N, K) :-
    findall(S, ( member(S, Path), atom(S), S \== global ), Q), Q \== [], Q \== [std], \+ '$cpp_hdr'(N, _),
    findall(NP, ( catch('$cpp_hdr_ast_ns'(N, P), _, fail), P \== c, cpp_ns_named_path(P, NP) ), NPs), sort(NPs, Ds), Ds = [_, _|_],
    findall(D, ( member(D, Ds), append(_, Q, D) ), [Dk]),
    cpp_cross_make(function, N, Dk, Ds, K).
%% AN OBJECT OF ONE NAMESPACE BESIDE A FUNCTION OF ANOTHER, IN TWO HEADERS' READS (1.6.290; [basic.lookup.unqual]/1, [namespace.qual]/2): <numeric>'s read has the object std::ranges::swap alone, by its bare name, and
%% <vector>'s std's function templates `swap'. Each item of a name is loaded under the bare name, so `using std::swap; swap(a, b);' called the object: `std::vector<int> v; v.push_back(1);' over <future>, <vector> and
%% <numeric> was `reference to overloaded function could not be resolved'. Such an object has the key that one read would have given it, and the bare name is the functions' alone. Asked once a name for the
%% ASTs loaded: the name's paths, and those whose items are objects where another path's are not
cpp_cross_mixed_objs(N, Ds, Qs) :- nb_getval('$cpp_ast_gen', G), ( catch('$cpp_cross_mobj'(N, G, Ds0, Qs0), _, fail) -> true ; ( cpp_cross_mobj_(N, Ds0, Qs0) -> true ; Ds0 = [], Qs0 = [] ), assertz('$cpp_cross_mobj'(N, G, Ds0, Qs0)) ), Ds = Ds0, Qs = Qs0.
cpp_cross_mobj_(N, Ds, Qs) :- \+ '$cpp_hdr'(N, _), findall(NP, ( catch('$cpp_hdr_ast_ns'(N, P), _, fail), P \== c, cpp_ns_named_path(P, NP) ), NPs), sort(NPs, Ds), Ds = [_, _|_],
    findall(I, '$cpp_hdr_ast'(N, I), Is), findall(P, '$cpp_hdr_ast_ns'(N, P), Ps), cpp_cross_zip(Is, Ps, IPs), findall(Q-O, ( member(I1-P1, IPs), P1 \== c, cpp_ns_named_path(P1, Q), ( cpp_cross_kind_item(object, I1) -> O = yes ; O = no ) ), QOs),
    findall(Q, ( member(Q, Ds), \+ memberchk(Q-no, QOs), memberchk(_-no, QOs) ), Qs).
cpp_cross_obj_key(Path, N, K) :- findall(S, ( member(S, Path), atom(S), S \== global ), Q0), ( Q0 = [std, views|Qr] -> Q = [std, ranges, views|Qr] ; Q = Q0 ), Q \== [], Q \== [std],   % (std::views is std::ranges::views, [range.syn]; 1.6.293: `std::views::transform' beside <algorithm> was `no matching function for call to 'transform'', a valid program that 1.6.290 refused)
    cpp_cross_mixed_objs(N, Ds, Qs), Qs \== [], findall(D, ( member(D, Qs), append(_, Q, D) ), [Dk]), cpp_cross_make(object, N, Dk, Ds, K).
%% THE KEY OF A NAMESPACE'S ITEMS OF A CROSS-READ NAME (0.218, 0.219): N's items whose path is Dk, kept under the key one read
%% would have given them, the shortest suffix of Dk that no other of N's paths Ds ends with (cpp_ns_unique_suffix/3), renamed as
%% such a read renames them, each with its path after it as the AST has it -- or the key a read made already. N's items and
%% paths pair one to one, and every item of Dk is of the Kind asked -- a class or a class template, or a defined function or
%% function template (0.227, above) -- or nothing is made, and the key is noted for that kind, so the next namespace that asks
%% for it does not copy N's items again ('$cpp_cross_none'). A key made already is taken, a read's or this road's, but one made
%% for the other kind ('$cpp_cross_made'): the class road's renames of a namespace's bare uses never go to a function key
cpp_cross_make(Kind, N, Dk, Ds, K) :-
    cpp_ns_unique_suffix(Dk, Ds, Ns), atomic_list_concat([Ns, '.', N], K),
    (   catch('$cpp_hdr_ast'(K, _), _, fail) -> \+ ( catch('$cpp_cross_made'(Other, K), _, fail), Other \== Kind )
    ;   catch('$cpp_cross_none'(Kind, K), _, fail) -> fail
    ;   cpp_cross_make_(Kind, N, Dk, K) -> assertz('$cpp_cross_made'(Kind, K))
    ;   assertz('$cpp_cross_none'(Kind, K)), fail ).
cpp_cross_make_(Kind, N, Dk, K) :-
    \+ '$cpp_hdr'(N, _), findall(I, '$cpp_hdr_ast'(N, I), Is), findall(P, '$cpp_hdr_ast_ns'(N, P), Ps), cpp_cross_zip(Is, Ps, IPs),
    findall(I-P, ( member(I-P, IPs), P \== c, cpp_ns_named_path(P, Dk) ), KIs), KIs \== [], forall(member(I-_, KIs), cpp_cross_kind_item(Kind, I)),
    forall(member(I0-P0, KIs), ( ( cpp_qualify_item(N, K, I0, I1) -> true ; cpp_cross_fwd_item(N, K, I0, I1) -> true ; I1 = I0 ), cpp_rename_names(I1, [N-K], I2), assertz('$cpp_hdr_ast'(K, I2)), assertz('$cpp_hdr_ast_ns'(K, P0)) )).
%% A CLASS DECLARED AND NOT DEFINED is renamed with the rest (0.219): libc++'s `template <class _Fp> class __base;', the
%% primary of std::__function's `__base<_Rp(_ArgTypes...)>', kept its bare name, and the key had a specialization and no
%% template (`template_without_body('__function.__base')' for <string> before <functional>)
cpp_cross_fwd_item(N, K, template(L, TPs, I0), template(L, TPs, I)) :- !, cpp_cross_fwd_item(N, K, I0, I).
cpp_cross_fwd_item(N, K, declare(L, base(Q, [S0])), declare(L, base(Q, [S]))) :- S0 =.. [F, N, none], memberchk(F, [class, struct, union]), S =.. [F, K, none].
cpp_cross_zip([], [], []).
cpp_cross_zip([I|Is], [P|Ps], [I-P|IPs]) :- cpp_cross_zip(Is, Ps, IPs).
cpp_cross_kind_item(Kind, template(_, _, I)) :- !, cpp_cross_kind_item(Kind, I).
cpp_cross_kind_item(class, declare(_, base(_, [S]))) :- functor(S, F, _), memberchk(F, [class, struct, union]).
cpp_cross_kind_item(object, declaration(_, _, _, [var(_, T, _)])) :- T \= fn(_, _, _).
cpp_cross_kind_item(function, function(_, _, _, _, _, _, B)) :- B \== none.   % a declared-only function is the shipped library's symbol, and keeps its name
%% a name the outer namespace also declares as a function (a plain overload or a function template): the fallback of a keyed qualified call
cpp_bare_fn(F) :- ( ccl_declared(F, fn(_, _, _)) ; catch('$cpp_fn'(F, _, _, _, _), _, fail) ; catch('$cpp_tmpl'(F, _, Item), _, fail), cpp_fn_item(Item, _) ), !.
%% ... a key of the program's own namespace, whose functions alone a qualified call finds (1.6.295; [namespace.qual]/2): the bare name is another namespace's, and `b::f(x)' that no f of b takes, or that two take alike, called `a::f' with no word
cpp_own_key(Path, K) :- nb_getval('$cpp_in_lib', no), catch('$cpp_ns_own'(K), _, fail), \+ ( member(S, Path), memberchk(S, [std, '__1']) ), !.
%% the NAMESPACE PATH is kept beside each indexed name ('$cpp_hdr_ns'), since a function a header only
%% DECLARES must be called by the symbol the shipped library exports, which is its qualified name mangled
%% (cpp_mangled_name/3); `extern "C"' is the path `c', which never mangles
cpp_note_hdr_ns(N, Path) :- ( '$cpp_hdr_ns'(N, _) -> ( Path == c, \+ '$cpp_hdr_ns'(N, c) -> assertz('$cpp_hdr_ns'(N, c)) ; true ) ; assertz('$cpp_hdr_ns'(N, Path)) ).
%% ... the first path is the mangler's, and a C declaration's `c' is kept beside it (0.160), as the AST beside a summary keeps
%% every item's path: a header flattened in this process noted the first only, so `abs', which libc++ 21's <__math/abs.h>
%% declares in std::__math before <stdlib.h>'s, had no `c' for cpp_header_c_name/1, and a cold build of `std::abs(-4)' over
%% <chrono> called glibc's abs as `_ZNSt3__16__math3absEi', a symbol no library has; served from the summary, it was `abs'
cpp_header_c_name(N) :- ( '$cpp_hdr_ns'(N, c) ; '$cpp_hdr_ast_ns'(N, c) ), !.
cpp_hdr_ns(N, P) :- ( '$cpp_hdr_ns'(N, P0) -> true ; '$cpp_hdr_ast_ns'(N, P0) ), !, cpp_ns_plain(P0, P).   % the mangler's path: an inline namespace's mark unwrapped (`std::__1' is `St3__1')
cpp_ns_plain(c, c) :- !.
cpp_ns_plain([], []).
cpp_ns_plain([inline(N)|Ps], [N|Qs]) :- !, cpp_ns_plain(Ps, Qs).
cpp_ns_plain([N|Ps], [N|Qs]) :- cpp_ns_plain(Ps, Qs).
cpp_index_name(template(_, _, I), N) :- !, ( cpp_mdef_item(I, N, _, _) -> true ; cpp_spec_name(I, N, _) -> true ; cpp_template_name(I, N) ).
cpp_index_name(declare(_, base(_, [class(_, N0, _, Ms)])), N) :- Ms \== none, cpp_class_item_name(N0, N).   % a forward declaration declares nothing to register: the DEFINITION carries the name (the struct clause below always said so)
cpp_index_name(declare(_, base(_, [struct(N, Ms)])), N) :- atom(N), Ms \== none.
cpp_index_name(declare(_, base(_, [union(N, Ms)])), N) :- atom(N), N \== anon, \+ nb_current('$cpp_in_lib', yes), cpp_union_class_members(Ms).   % a union with a member function, whose symbols two namespaces' unions of one name shared (1.6.193)
cpp_index_name(function(_, _, _, N, _, _, B), N) :- atom(N), B \== none.
cpp_index_name(function(_, _, _, operator(Op), Ps, _, B), N) :- ( Op = literal(_) ; B \== none, Op \= conv(_) ), cpp_free_operator(Op, Ps, N).   % A FREE OPERATOR FUNCTION a header DEFINES (0.117), by its free operator name -- <system_error>'s and <thread>'s `operator==' of a class, which no template names -- and a LITERAL OPERATOR it defines or declares: <chrono>'s `operator""ms', <string>'s `operator""s'
cpp_index_name(function(_, _, _, N, _, _, none), N) :- atom(N).                          % a DECLARATION: nothing to register, but its name, its parameters and its namespace are what a call must mangle
cpp_index_name(function(_, _, _, scoped(Path, _), _, _, B), C) :- B \== none, cpp_mdef_class(Path, C, _), atom(C).   % a member DEFINED OUT OF ITS CLASS, by the class's name: `inline ios_base::fmtflags ios_base::flags() const { ... }' -- its body is here, hidden from the ABI, and the class's own list holds only its declaration
cpp_index_name(declaration(_, _, _, [var(scoped([C], N), T, I)]), C) :- atom(C), atom(N), I \== none, \+ T = fn(_, _, _).   % a STATIC DATA MEMBER DEFINED OUT OF ITS CLASS, `inline constexpr strong_ordering strong_ordering::less(_OrdResult::__less);' (0.101): kept by the class's name, as its out-of-class member bodies are, and its own definition here
cpp_index_name(declaration(_, _, _, [var(N, fn(_, _, _), none)|_]), N) :- atom(N).
cpp_index_name(declaration(_, _, _, [var(N, fn(_, [], _), delete)|_]), N) :- atom(N).   % A POISON PILL, a function with NO parameter DELETED where it is declared, IS A DECLARATION OF ITS NAME (0.126; a deleted overload with parameters stays out: it is a candidate that must never be chosen, and `to_chars(char *, char *, bool, int = 10) = delete' would join the set of the real ones): libc++ 21 writes the poison pill of a customization point `void iter_move() = delete;' where libc++ 18 wrote `void iter_move();', and unindexed it made no namespace collision with the object `ranges::iter_move' -- the unqualified call in `__unqualified_iter_move' went to the OBJECT, whose operator() asks the same concept: an endless recursion (`std::reverse_iterator' at C++20, every `std::print', poison.cpp)
cpp_index_name(declaration(_, extern, _, [var(N, T, none)|_]), N) :- atom(N), \+ T = fn(_, _, _).   % an extern GLOBAL the shipped library defines: `extern ostream cout;'
cpp_index_name(declaration(_, Sto, _, [var(N, T, _)|_]), N) :- atom(N), Sto \== extern, \+ T = fn(_, _, _).   % an INLINE VARIABLE the header defines: `inline constexpr const char __base_2_lut[64] = { ... }', emitted by the program that names it -- and one with NO initializer, which C++ VALUE-INITIALIZES: `inline constexpr __ignore_type ignore;' is `std::ignore', and unindexed it was never registered and reached the lowering as an `external global' the link could not find
cpp_index_name(declaration(_, extern, _, [var(N, T, I)|_]), N) :- atom(N), I \== none, \+ T = fn(_, _, _).   % AN `extern' DEFINITION IS ITS NAMESPACE'S NAME TOO (1.6.172; [basic.def]/2): `namespace n { extern const int k = 3; }' had no index name, so `n::k' was the bare `k', its symbol `k' where clang++'s is `_ZN1n1kE', and a second namespace's `k' beside it one object
cpp_index_name(ctor_def(_, C, _, _, _, _), C) :- atom(C).
cpp_index_name(dtor_def(_, C, _, _), C) :- atom(C).
cpp_index_name(ctor_def(_, scoped(Path, _), _, _, _, _), C) :- cpp_mdef_class(Path, C, _), atom(C).   % a NESTED class's, by the enclosing class's name
cpp_index_name(dtor_def(_, scoped(Path, _), _, _), C) :- cpp_mdef_class(Path, C, _), atom(C).
cpp_index_name(extern_template(_, declare(_, base(_, [class(tmpl(N, _), none)]))), N) :- atom(N).   % AN EXTERN TEMPLATE, by the template's name: the instance the shipped library defines (cpp_note_extern)
cpp_index_name(extern_template(_, declaration(_, _, _, [var(scoped(Path, _), fn(_, _, _), none)])), N) :- ccl_last(Path, tmpl(N, _)), atom(N).   % ... and one member of an instance, declared alone (libc++'s string)
%% a name the registries do not have: the header's items of that name, registered now (a class as a lazy one)
cpp_hdr_load(N) :- atom(N), cpp_hdr_item(N, _), \+ ( nb_getval('$cpp_hdr_loaded', Ls), memberchk(N, Ls) ), !,
    cpp_spend(load(N)), nb_getval('$cpp_hdr_loaded', Ls0), nb_setval('$cpp_hdr_loaded', [N|Ls0]), assertz('$cpp_lib'(N)),
    \+ \+ ( cpp_hdr_load_items(N, Items), cpp_note_hdr_fns(Items), cpp_note_hdr_mdefs(Items),   % inside `\+ \+': the registrations are facts and globals, the items' copies are reclaimed
             cpp_where(load(N), cpp_as_lib(yes, cpp_isolated(cpp_register_lazy(Items)))) ).   % AT FILE SCOPE: a load met inside a function's body walk declared the header's functions into that function's open frame -- ccl_declare takes the innermost -- and they were gone with it: `__convert_to_integral.unsigned_long' declared in one walk, undeclared at the next call, its type unknown, and `_Size' undeducible
%% A HEADER'S ITEMS ARE REGISTERED IN THEIR OWN NAMESPACE'S WORDS (0.219): an UNQUALIFIED class name in an item, that two headers'
%% reads declare in two namespaces, names what C++'s lookup finds from the item's own namespace out ([basic.lookup.unqual]): the
%% innermost of its enclosing namespaces that declares the name. Where that is not the namespace of the bare name's first item,
%% the use goes to the key one read would have given that namespace's items (cpp_cross_make/4), as a read renames a deeper
%% namespace's bare uses (cpp_qualify_body/4). `#include <charconv>' before `#include <variant>' refused `std::variant<int>',
%% `base_not_registered('__copy_assignment.__traits.int.__traits.int.__copy_assignable_trait', '__impl.int')': <variant>'s
%% `__traits<_Types...>', named bare inside std::__variant_detail, took <charconv>'s `__itoa::__traits<_Tp>', the first item.
%% A header's items and their paths pair one to one in the AST ('$cpp_hdr_ast_ns' after each item), or the items go as they are
cpp_hdr_load_items(N, Items) :-
    findall(I, '$cpp_hdr'(N, I), Is1), findall(I0, '$cpp_hdr_ast'(N, I0), Is0),
    (   Is0 \== [], findall(P, '$cpp_hdr_ast_ns'(N, P), Ps), cpp_cross_zip(Is0, Ps, IPs0), cpp_cross_mixed_objs(N, _, MQs), ( MQs == [] -> IPs = IPs0 ; findall(I9-P9, ( member(I9-P9, IPs0), \+ ( P9 \== c, cpp_ns_named_path(P9, Q9), memberchk(Q9, MQs) ) ), IPs) ), cpp_cross_table(T), T \== []
    ->  findall(I2, ( member(I0-P, IPs), ( P \== c, cpp_ns_named_path(P, NP), cpp_cross_map(NP, T, Map), Map \== [] -> cpp_rename_names(I0, Map, I2) ; I2 = I0 ) ), Is2)
    ;   Is2 = Is0 ),
    findall(I, ( member(I2, Is2), ccl_float_thaw(I2, I) ), Is3), append(Is1, Is3, Items).
%% the names whose AST items stand in two or more named namespaces, each N-Ds-First (its paths, its first item's), made once for
%% the ASTs loaded (cpp_ast_gen_next/0); a name a header indexed in the process has ('$cpp_hdr') is left out
cpp_cross_table(T) :- nb_getval('$cpp_ast_gen', G), ( nb_current('$cpp_cross_table', G-T0) -> T = T0 ; cpp_cross_table_(T), nb_setval('$cpp_cross_table', G-T) ).
cpp_cross_table_(T) :-
    findall(N-NP, ( '$cpp_hdr_ast_ns'(N, P), P \== c, cpp_ns_named_path(P, NP) ), L0), msort(L0, L1), cpp_cross_group(L1, G0),
    findall(N-Ds-First, ( member(N-Ds, G0), Ds = [_, _|_], \+ '$cpp_hdr'(N, _), once('$cpp_hdr_ast_ns'(N, P1)), cpp_ns_named_path(P1, First) ), T).
cpp_cross_group([], []).
cpp_cross_group([N-P|L], [N-Ds|Gs]) :- cpp_cross_run(L, N, [P], Ds0, Rest), sort(Ds0, Ds), cpp_cross_group(Rest, Gs).
cpp_cross_run([N-P|L], N, Acc, Ds, Rest) :- !, cpp_cross_run(L, N, [P|Acc], Ds, Rest).
cpp_cross_run(L, _, Ds, Ds, L).
%% the renames in a namespace's items, NP-memoized for the ASTs loaded: each cross-read name whose innermost declaring namespace,
%% from NP out, is not its first item's, to that namespace's key -- a class's or a class template's (cpp_cross_make/4 fails else).
%% ... AND THE FIRST ITEM'S OWN NAMESPACE TOO WHERE ANOTHER NAMESPACE'S ITEM OF THE NAME IS A FUNCTION OR AN OBJECT (0.221;
%% [basic.lookup.unqual]/1, [basic.lookup.argdep]/3: the class that ordinary lookup finds hides them, and no argument's
%% namespace is asked): every item of the name is loaded under the bare name, so the bare name held both kinds and a call took
%% the function's road. libc++ 21's `inline constexpr auto transform = __transform{};' in std::ranges, read in <algorithm>
%% before <sstream> brought std::__formatter's function template `__transform(first, last, out, op)', called it with no
%% argument, `arity_mismatch', and every `std::ranges::transform' was refused; read after it, the class was keyed already.
%% Over libc++ 21's summaries, `__transform' at C++20 to C++26 and `__upper_bound' (std's function, ranges' class) at C++23 and
%% C++26; none over libc++ 18's
cpp_cross_map(NP, T, Map) :- nb_getval('$cpp_ast_gen', G), ( catch('$cpp_cross_map'(NP, G, Map0), _, fail) -> Map = Map0 ; cpp_cross_map_(NP, T, Map), assertz('$cpp_cross_map'(NP, G, Map)) ).
cpp_cross_map_(NP, T, Map) :- findall(N-K, ( member(N-Ds-First, T), cpp_ns_innermost(NP, Ds, Q), ( Q \== First -> true ; cpp_cross_mixed(N, Q) ), ( cpp_cross_make(class, N, Q, Ds, K) -> true ; ( cpp_cross_objects(N) -> true ; cpp_cross_mixed_objs(N, _, MQs), memberchk(Q, MQs) ), cpp_cross_make(object, N, Q, Ds, K) ) ), Map).
%% ... AND AN OBJECT (1.6.265; [basic.lookup.unqual]/1): a name that is an object in each of its namespaces. libc++'s <__format/escaped_output_table.h> and <__format/unicode.h> each hold a table
%% `__entries', and a file that includes the two had one, the first's: `std::__escaped_output_table::__needs_escape(U'a')' was true, and so was `{:?}' where the read of a class had loaded them in another order
cpp_cross_objects(N) :- forall('$cpp_hdr_ast'(N, I), cpp_cross_kind_item(object, I)).
cpp_cross_mixed(N, Q) :- findall(I, '$cpp_hdr_ast'(N, I), Is), findall(P, '$cpp_hdr_ast_ns'(N, P), Ps), cpp_cross_zip(Is, Ps, IPs), !,
    member(I-P, IPs), P \== c, cpp_ns_named_path(P, NP), NP \== Q, cpp_cross_value_item(I), !.
cpp_cross_value_item(template(_, _, I)) :- !, cpp_cross_value_item(I).
cpp_cross_value_item(function(_, _, _, _, _, _, _)).
cpp_cross_value_item(declaration(_, _, _, _)).
cpp_ns_innermost(NP, Ds, Q) :- findall(L-D, ( member(D, Ds), append(D, _, NP), length(D, L) ), LDs), LDs \== [], msort(LDs, S), last(S, _-Q).
