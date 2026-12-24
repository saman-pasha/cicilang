%% library(ccl_mv) -- FUNCTION MULTIVERSIONING (1.6.214; GCC's manual, Function Multiversioning; clang's Attributes in Clang, target, target_clones and
%% target_version; the Arm C Language Extensions, Function Multi Versioning)
%%
%%   ccl_mv_units(+Units0, -Units)   the units' functions of several versions as functions of their own, with a resolver and an ifunc: the form
%%                                   that clang's code generation gives them, by the forms that the lowering has
%%   ccl_mv_drop(+Item)              the read's: a version that a target without multiversioning never makes
%%   ccl_mv_key(+Ret, +Name, -Key)   the read's: the name by which a definition is asked for a second one, a version's its own
%%
%% ON X86-64 two declarations of one function with two target() strings are its versions: the default's symbol is the function's, `f', another's
%% `f.avx2', its features by clang's priorities, and a call takes `f.ifunc', whose resolver, `f.resolver', asks __builtin_cpu_supports and
%% __builtin_cpu_is of each version from the highest priority to the lowest. target_clones makes the versions of one definition, `f.avx2.0' and
%% `f.default.1', the default's the last, and the function's own symbol is the ifunc. ON AARCH64 target_version's versions are `f._Msve2' and
%% `f.default' and `f' the ifunc, where the runtime library is compiler-rt; elsewhere the default version alone is made, as clang makes it.
%% They were `redefinition of 'f'', and target_clones was dropped.

%% the names that ask for a version, from clang 23's own resolver of them all, the highest priority first
ccl_mv_ranks(x86, [
    'arch=knm', apxf, 'arch=diamondrapids', 'avx10.2', 'avx10.1', 'arch=tigerlake', 'arch=znver5', avx512vp2intersect, 'arch=cooperlake', avx512bf16,
    avx512bitalg, 'arch=cascadelake', avx512vnni, vpclmulqdq, gfni, 'arch=icelake-client', 'arch=rocketlake', 'arch=icelake-server', 'arch=znver4',
    'arch=c86-4g-m7', 'arch=c86-4g-m8', avx512vbmi2, avx512vpopcntdq, avx512ifma, 'arch=cannonlake', avx512vbmi, avx512cd, avx512dq, avx512bw,
    avx512vl, 'arch=skylake-avx512', 'arch=knl', avx512f, 'arch=haswell', 'arch=broadwell', 'arch=skylake', 'arch=alderlake', 'arch=raptorlake',
    'arch=meteorlake', 'arch=arrowlake', 'arch=arrowlake-s', 'arch=lunarlake', 'arch=gracemont', 'arch=pantherlake', 'arch=wildcatlake',
    'arch=novalake', 'arch=sierraforest', 'arch=grandridge', 'arch=clearwaterforest', 'arch=bdver4', 'arch=znver1', 'arch=znver2', 'arch=znver3',
    'arch=c86-4g-m4', 'arch=c86-4g-m6', avx2, bmi2, 'arch=bdver2', 'arch=bdver3', fma, 'arch=bdver1', xop, fma4, 'arch=btver2', bmi,
    'arch=sandybridge', 'arch=ivybridge', avx, 'arch=westmere', pclmul, aes, popcnt, 'arch=silvermont', 'arch=slm', 'arch=goldmont',
    'arch=goldmont-plus', 'arch=tremont', 'arch=nehalem', 'arch=corei7', 'sse4.2', 'sse4.1', 'arch=amdfam10', 'arch=barcelona', 'arch=btver1', sse4a,
    'arch=core2', 'arch=bonnell', 'arch=atom', ssse3, sse3, sse2, sse, mmx, 'arch=sapphirerapids', 'arch=graniterapids', 'arch=graniterapids-d',
    'arch=emeraldrapids', 'arch=znver6']).
ccl_mv_ranks(aarch64, [
    cssc, mops, sme2, 'sme-i16i64', 'sme-f64f64', wfxt, bti, ssbs, sb, memtag, sme, 'sve2-sm4', 'sve2-sha3', 'sve2-bitperm', 'sve2-aes', sve2, f64mm,
    f32mm, sve, bf16, i8mm, frintts, rcpc3, rcpc2, rcpc, fcma, jscvt, dpb2, dpb, dit, fp16fml, fp16, aes, sha3, sha2, crc, rdm, sm4, dotprod, simd,
    fp, lse, flagm2, flagm, rng]).
ccl_mv_rank(A, F, R) :- ccl_mv_ranks(A, Fs), length(Fs, N), ( nth0(I, Fs, F) -> R is N - I ; R = 0 ).

ccl_mv_arch(A) :- ( dr_cpu_x86 -> A = x86 ; catch(pp_arch(P), _, fail), memberchk(P, [arm64, aarch64]) -> A = aarch64 ).
ccl_mv_fmv :- catch(pp_fmv, _, fail).
%% ---- the read's
ccl_mv_gattr(T, K, S) :- nonvar(T), member(K, [target, target_version, target_clones]), G =.. [K, S], ccl_gattr_of(T, G), !.
ccl_mv_key(T, N, K) :- ( ccl_mv_gattr(T, G, S), G \== target_clones, ccl_mv_arch(A), ( A == x86 -> G == target ; G == target_version ), ( A == aarch64, S == default -> fail ; true ) -> atomic_list_concat([N, '.', S], K) ; K = N ).
ccl_mv_drop(I) :- ( I = function(_, _, T, _, _, _, _) ; I = declaration(_, _, _, [var(_, T, _)]) ), ccl_mv_gattr(T, target_version, S), S \== default, ccl_mv_arch(aarch64), \+ ccl_mv_fmv.
%% ---- the units'
ccl_mv_units(Us0, Us) :- findall(v(N, K, S), ( ir_ut_own_item(Us0, none, _, I), ccl_mv_keyed(I, N, T), ccl_mv_gattr(T, K, S) ), Vs0), Vs0 \== [], ccl_mv_arch(A),
    ccl_mv_uniq(Vs0, Vs), findall(N, member(v(N, _, _), Vs), Ns0), sort(Ns0, Ns), findall(M, ( member(N, Ns), ccl_mv_set(A, N, Vs, Us0, M) ), Ms), Ms \== [], !,
    ( member(m(k(DN, c), _, _, no, _), Ms), ir_ut_own_item(Us0, none, UP, UI), ir_first_uses(UI, [DN], UL, DN) -> ( UP == none -> nb_getval('$ccl_src_file', UF) ; UF = UP ), atomic_list_concat(['no matching function for call to \'', DN, '\''], UW), throw(error(refusal(UW, here(UF, UL)), _)) ; true ),   % no default to fall back on
    findall(X, ( member(M, Ms), ccl_mv_symbol(M, X) ), MNs), nb_setval('$ccl_mv_names', MNs),   % C++'s symbols (cpp_program_ita/5)
    findall(N-I2, ( member(m(k(N, c), target, _, _, _), Ms), atom_concat(N, '.ifunc', I2) ), Rs),
    ccl_mv_walk(Us0, A, Ms, Rs, [], Done, Us1), findall(F, ( member(M, Ms), ccl_mv_resolver(A, M, Done, F) ), Fs), append(Us2, [unit(Is)], Us1), append(Is, Fs, Is1), append(Us2, [unit(Is1)], Us), forall(member(F, Fs), ccl_mv_note(F)).
ccl_mv_units(Us, Us).
ccl_mv_item(function(_, _, T, N, _, _, _), N, T) :- atom(N).
ccl_mv_item(declaration(_, _, _, Vs), N, T) :- member(var(N, T, _), Vs), atom(N), T = fn(_, _, _).
%% ... the function that an item declares: its name, and in C++ its parameters' types beside it
ccl_mv_keyed(I, k(N, S), T) :- ccl_mv_item(I, N, T), ( ccl_lang(cpp) -> ( I = function(_, _, _, _, Ps, _, _) -> true ; T = fn(_, Ps, _) ), findall(P, ( member(X, Ps), arg(1, X, P) ), S) ; S = c ).
%% ... the name in the tree of a version, and in C++ its symbol, `_Z1fv.avx2' for `f.avx2' (cpp_program_ita/5): there the function's own name is the
%% ifunc's, `_Z1fv.ifunc', which each call finds among the overloads, and the default version is `f.dflt', whose symbol is `_Z1fv'
ccl_mv_tree(k(N, c), X, NV) :- !, atom_concat(N, X, NV).
ccl_mv_tree(k(N, _), '', NV) :- !, atom_concat(N, '.dflt', NV).
ccl_mv_tree(k(N, _), X, NV) :- atom_concat(N, X, NV).
ccl_mv_symbol(m(k(N, S), Kd, Xs, _, d(_, _, _, Ps, V)), Y) :- S \== c,
    (   member(X-_, Xs), ccl_mv_tree(k(N, S), X, NV), Y = NV-mv(N, X, same) ; Kd == target, Y = N-mv(N, '.ifunc', sig(Ps, V)) ; atom_concat(N, '.resolver', R), Y = R-mv(N, '.resolver', of(Ps, V)) ).
%% ... a function's versions: m(Name, target | version | clones, [Symbol's suffix - Its string, ...] by priority, Has a default, Its declaration)
ccl_mv_set(A, N, Vs, Us, m(N, Kd, Sorted, Def, d(L, Sto, RT, Ps, V))) :-
    (   member(v(N, target_clones, Ss0), Vs) -> \+ ( member(S9, Ss0), ccl_mv_clone_fault(A, S9, _) ), ( A == aarch64, \+ ccl_mv_fmv -> fail ; Kd = clones ), ccl_mv_nodef(Ss0, Ss1), ccl_mv_uniq(Ss1, Ss2), append(Ss2, [default], Ss), findall(X-S, ( nth0(I, Ss, S), ccl_mv_clone_name(A, S, I, X) ), Xs), Def = yes
    ;   A == x86 -> findall(S, member(v(N, target, S), Vs), Ss), Ss = [_, _|_], Kd = target, findall(X-S, ( member(S, Ss), ccl_mv_name(A, S, X) ), Xs), ( memberchk(default, Ss) -> Def = yes ; Def = no )
    ;   ccl_mv_fmv, findall(S, member(v(N, target_version, S), Vs), Ss1), Ss1 \== [], Kd = version, findall(y, ( ir_ut_own_item(Us, none, _, I), ccl_mv_keyed(I, N, T), \+ ccl_mv_gattr(T, target_version, _) ), Ys), ( Ys \== [], \+ memberchk(default, Ss1) -> append(Ss1, [default], Ss) ; Ss = Ss1 ), Ss = [_, _|_],
        findall(X-S, ( member(S, Ss), ccl_mv_name(A, S, X) ), Xs), ( memberchk(default, Ss) -> Def = yes ; Def = no ) ),
    findall(K-(X-S), ( member(X-S, Xs), ccl_mv_priority(A, S, P), K is -P ), Ks0), keysort(Ks0, Ks), findall(X, member(_-X, Ks), Sorted),
    once(( ir_ut_own_item(Us, none, _, I0), ccl_mv_keyed(I0, N, T0), ( T0 = fn(RT, Ps, V), I0 = declaration(L, Sto, _, _) ; I0 = function(L, Sto, RT, _, Ps, V, _) ) )).
ccl_mv_uniq([], []).
ccl_mv_uniq([X|Xs], [X|Ys]) :- exclude(==(X), Xs, Xs1), ccl_mv_uniq(Xs1, Ys).
ccl_mv_nodef(Ss0, Ss) :- exclude(==(default), Ss0, Ss).
ccl_mv_priority(_, default, -1) :- !.
ccl_mv_priority(aarch64, S, P) :- sub_atom(S, _, _, B, ';priority='), !, sub_atom(S, _, B, 0, NA), ( catch(atom_number(NA, N), _, fail), integer(N) -> P is 1000 * N ; P = 0 ).   % one that the program gives
ccl_mv_priority(A, S, P) :- ccl_mv_parts(A, S, Fs), findall(R, ( member(F, Fs), ccl_mv_rank(A, F, R) ), Rs), msort([0|Rs], Rs1), last(Rs1, P).
ccl_mv_parts(A, S0, Fs) :- ( A == aarch64, sub_atom(S0, B0, _, _, ';') -> sub_atom(S0, 0, B0, _, S) ; S = S0 ), ( A == x86 -> atomic_list_concat(Fs0, ',', S) ; atomic_list_concat(Fs0, '+', S) ), findall(F, ( member(F0, Fs0), atom_codes(F0, C0), ccl_mv_trim(C0, C), atom_codes(F, C), F \== '' ), Fs).
ccl_mv_trim(C0, C) :- exclude(==(32), C0, C).
%% ... clang's suffix of a version: `.arch_haswell_bmi', its CPU first and its features by priority, and `._Mbf16Msve', by name
ccl_mv_name(x86, default, '') :- !.
ccl_mv_name(x86, S, X) :- !, ccl_mv_parts(x86, S, Fs), findall(B, ( member(F, Fs), atom_concat('arch=', C, F), atom_concat('arch_', C, B) ), As), findall(K-F, ( member(F, Fs), \+ sub_atom(F, _, _, _, '='), ccl_mv_rank(x86, F, R), K is -R ), Ks0), keysort(Ks0, Ks), findall(F, member(_-F, Ks), Bs),
    append(As, Bs, Cs), atomic_list_concat(Cs, '_', T), atom_concat('.', T, X).
ccl_mv_name(aarch64, default, '.default') :- !.
ccl_mv_name(aarch64, S, X) :- ccl_mv_parts(aarch64, S, Fs0), sort(Fs0, Fs), findall(M, ( member(F, Fs), atom_concat('M', F, M) ), Ms), atomic_list_concat(['._'|Ms], X).
ccl_mv_clone_name(x86, default, I, X) :- !, atom_concat('.default.', I, X).
ccl_mv_clone_name(x86, S, I, X) :- !, ccl_mv_name(x86, S, X0), atomic_list_concat([X0, '.', I], X).
ccl_mv_clone_name(aarch64, S, _, X) :- ccl_mv_name(aarch64, S, X).
%% ---- the walk: each version by its own name, a definition of clones once a clone, the ifunc declared ahead of the function's first item, and
%% each use of a target's function its ifunc's
ccl_mv_walk([], _, _, _, D, D, []).
ccl_mv_walk([unit(Is0)|Us0], A, Ms, Rs, D0, D, [unit(Is)|Us]) :- ccl_mv_items(Is0, A, Ms, Rs, D0, D1, Is), ccl_mv_walk(Us0, A, Ms, Rs, D1, D, Us).
ccl_mv_items([], _, _, _, D, D, []).
ccl_mv_items([I0|Is0], A, Ms, Rs, D0, D, Is) :-
    (   I0 = include(L, Sp, file(H, X, unit(Js0))), catch(ccl_own_header(H), _, fail) -> ccl_mv_items(Js0, A, Ms, Rs, D0, D1, Js1), partition(ccl_mv_is_ifunc, Js1, Fs, Js), append([include(L, Sp, file(H, X, unit(Js)))|Fs], Is1, Is)   % a header's ifuncs after it, in the file
    ;   I0 = declaration(L, Sto, B, [D1x, D2x|Dsx]), ccl_mv_keyed(I0, N, _), memberchk(m(N, _, _, _, _), Ms) -> findall(declaration(L, Sto, B, [Dx]), member(Dx, [D1x, D2x|Dsx]), Js0), append(Js0, Is0, Is2), ccl_mv_items(Is2, A, Ms, Rs, D0, D, Is), D1 = done   % each declarator an item of its own
    ;   ccl_mv_keyed(I0, N, _), member(M, Ms), M = m(N, _, _, _, _) -> ( memberchk(N, D0) -> D1 = D0, Is = Vs ; D1 = [N|D0], ccl_mv_ifunc(M, F), append(F, Vs, Is) ), findall(V, ccl_mv_version(A, M, I0, V), Vs1), findall(V, ( member(V0, Vs1), ccl_mv_uses(V0, Rs, V) ), Vs2), forall(member(V, Vs2), ccl_mv_note(V)), append(Vs2, Is1, Vs)
    ;   ccl_mv_uses(I0, Rs, I), D1 = D0, Is = [I|Is1] ),
    ( D1 == done -> true ; ccl_mv_items(Is0, A, Ms, Rs, D1, D, Is1) ).
ccl_mv_is_ifunc(declaration(_, _, _, [var(_, fn(R, _, _), _)])) :- ccl_gattr_of(R, ifunc(_)).
ccl_mv_version(A, m(N, Kd, Xs, _, _), I0, I) :- N = k(N0, _), ccl_mv_keyed(I0, N, T), ( T = fn(R, _, _) -> true ; R = T ),
    (   Kd == clones -> I0 = function(_, _, _, _, _, _, _), member(X-S, Xs)
    ;   ( ccl_mv_gattr(T, K, S0), K \== target_clones -> true ; S0 = default ), member(X-S, Xs), S == S0 ),
    ccl_mv_tree(N, X, NV), ( S == default -> R1 = R ; A == x86 -> ( Kd == clones -> ccl_add_gattr(target(S), R, R1) ; R1 = R ) ; ccl_mv_parts(A, S, Es), atomic_list_concat(Es, '+', S1), ccl_add_gattr(fmv(S1), R, R1) ), ccl_add_gattr(mv(N0), R1, R3), ( Kd == clones -> ccl_add_gattr(mvc(N), R3, R2) ; R2 = R3 ), ccl_mv_rename(I0, NV, R2, I).
ccl_mv_rename(function(L, Sto, _, _, Ps, V, B), N, R, function(L, Sto, R, N, Ps, V, B)).
ccl_mv_rename(declaration(L, Sto, B, [var(_, fn(_, Ps, V), I)]), N, R, declaration(L, Sto, B, [var(N, fn(R, Ps, V), I)])).
%% ... the ifunc, where a default can end its resolver
ccl_mv_ifunc(m(k(N, Sg), Kd, _, yes, d(L, Sto, RT0, Ps, V)), [I]) :- !, ( Kd == target, Sg == c -> atom_concat(N, '.ifunc', F) ; F = N ), atom_concat(N, '.resolver', R), ccl_mv_plain(RT0, RT1), ( Sto == static -> G = internal_linkage, Sto1 = static ; G = weak, Sto1 = none ), ccl_add_gattrs([ifunc(R), G], RT1, RT),
    I = declaration(L, Sto1, RT, [var(F, fn(RT, Ps, V), none)]), ccl_mv_note(I).
ccl_mv_ifunc(_, []).
ccl_mv_plain(base(Q0, S), base(Q, S)) :- !, exclude(ccl_mv_mark, Q0, Q).
ccl_mv_plain(ptr(Q0, T), ptr(Q, T)) :- !, exclude(ccl_mv_mark, Q0, Q).
ccl_mv_plain(T, T).
ccl_mv_mark(gattr(G)) :- functor(G, F, _), memberchk(F, [target, target_version, target_clones, weak]).
ccl_mv_resolver(A, m(k(N, Sg), _, Xs, yes, d(L, Sto, _, _, _)), _, function(L, Sto1, RT, R, [], false, block([expr(L, call(id('$mv_init'), []))|Ss]))) :- atom_concat(N, '.resolver', R), V = ptr([], base([], [void])), ( Sto == static -> Sto1 = static, RT = V ; Sto1 = none, ccl_add_gattr(weak, V, RT) ),
    findall(S, ( member(X-T, Xs), ccl_mv_tree(k(N, Sg), X, NV), Rt = return(L, cast(V, id(NV))), ( T == default -> S = Rt ; ccl_mv_test(A, T, C), S = if(L, C, Rt, none) ) ), Ss).
ccl_mv_test(aarch64, S, call(id('__builtin_cpu_supports'), [str(Cs)])) :- !, ccl_mv_parts(aarch64, S, Fs), atomic_list_concat(Fs, '+', T), atom_codes(T, Cs).
ccl_mv_test(x86, S, C) :- ccl_mv_parts(x86, S, Fs), findall(E, ( member(F, Fs), ( atom_concat('arch=', Cpu, F) -> B = '__builtin_cpu_is', W = Cpu ; \+ sub_atom(F, _, _, _, '='), B = '__builtin_cpu_supports', W = F ), atom_codes(W, Cs), E = call(id(B), [str(Cs)]) ), Es), ccl_mv_all(Es, C).
ccl_mv_all([E], E) :- !.
ccl_mv_all([E|Es], bin('&&', E, C)) :- ccl_mv_all(Es, C).
%% ... a new function among the file's names
ccl_mv_note(function(_, _, R, N, Ps, V, _)) :- !, ccl_gdeclare([N-fn(R, Ps, V)]).
ccl_mv_note(declaration(_, _, _, Vs)) :- forall(( member(var(N, T, _), Vs), T = fn(_, _, _) ), ccl_gdeclare([N-T])).
%% ... an item's uses of the names, but in a function that declares the name itself
ccl_mv_uses(I, [], I) :- !.
ccl_mv_uses(I0, Rs0, I) :- findall(N-M, ( member(N-M, Rs0), \+ ccl_mv_hidden(I0, N) ), Rs), ( Rs == [] -> I = I0 ; ccl_mv_subst(I0, Rs, I) ).
ccl_mv_hidden(function(_, _, _, _, Ps, _, B), N) :- ( member(P, Ps), arg(2, P, N) ; ck_sub_term(V, B), nonvar(V), V = var(N, T, _), T \= fn(_, _, _) ), !.
ccl_mv_subst(T, _, T) :- ( var(T) ; atomic(T) ), !.
ccl_mv_subst(id(N), Rs, id(M)) :- !, ( memberchk(N-M0, Rs) -> M = M0 ; M = N ).
ccl_mv_subst([X0|Xs0], Rs, [X|Xs]) :- !, ccl_mv_subst(X0, Rs, X), ccl_mv_subst(Xs0, Rs, Xs).
ccl_mv_subst(T0, Rs, T) :- T0 =.. [F|Xs0], ccl_mv_subst(Xs0, Rs, Xs), T =.. [F|Xs].
%% ---- what clang says of target_clones' strings (checkTargetClonesAttr): the first name that is no version's, and the attribute goes, else a version
%% that stands twice, commas beside several strings, and the lack of a default
ccl_mv_clone_word(Ss, M, Fl) :- ccl_mv_arch(A), ( A == x86 -> true ; ccl_mv_fmv ), ccl_mv_clone_word_(Ss, A, [], no, Ss, M, Fl).
ccl_mv_clone_word_([], _, Seen, Cm, Ss, M, Fl) :- ( Cm == yes, Ss = [_, _|_], M = 'mixing \'target_clones\' specifier mechanisms is permitted for GCC compatibility; use a comma separated sequence of string literals, or a string literal containing a comma-separated list of versions', Fl = ' [-Wtarget-clones-mixed-specifiers]'
    ; \+ memberchk(default, Seen), M = '\'target_clones\' multiversioning requires a default target', Fl = error ).
ccl_mv_clone_word_([S|Ss], A, Seen0, Cm0, All, M, Fl) :- atomic_list_concat(Ps0, ',', S), findall(P, ( member(P0, Ps0), atom_codes(P0, C0), ccl_mv_trim(C0, C), atom_codes(P, C) ), Ps), ( Ps = [_, _|_] -> Cm = yes ; Cm = Cm0 ),
    (   member(P, Ps), ccl_mv_clone_fault(A, P, T) -> atom_concat(T, ' in the \'target_clones\' attribute string; \'target_clones\' attribute ignored', M), Fl = ' [-Wignored-attributes]'
    ;   ( append(Bf, [P|_], Ps), ( memberchk(P, Seen0) ; memberchk(P, Bf) ) -> D = yes ; D = no ), append(Seen0, Ps, Seen),
        ( D == yes, M = 'version list contains duplicate entries', Fl = ' [-Wfunction-multiversion]' ; ccl_mv_clone_word_(Ss, A, Seen, Cm, All, M, Fl) ) ).
ccl_mv_clone_fault(_, default, _) :- !, fail.
ccl_mv_clone_fault(x86, S, T) :- atom_concat('arch=', C, S), !, \+ dr_cpu_known(x86_64, march, C), atomic_list_concat(['unsupported CPU \'', C, '\''], T).
ccl_mv_clone_fault(x86, S, T) :- !, ccl_mv_rank(x86, S, 0), atomic_list_concat(['unsupported \'', S, '\''], T).
ccl_mv_clone_fault(aarch64, S, T) :- ccl_mv_parts(aarch64, S, Fs), \+ ( Fs \== [], \+ ( member(F, Fs), ccl_mv_rank(aarch64, F, 0) ) ), atomic_list_concat(['unsupported \'', S, '\''], T).
