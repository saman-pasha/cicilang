%% library(ccl_tbuiltin) -- clang's builtins of a machine by a table (1.6.214): x86-64's `__builtin_ia32_*', aarch64's NEON ones and its
%% `__builtin_arm_*'
%%
%%   ccl_tb_row(+Name, -Row)        the builtin's row, tb(Result, Parameters, Features, Constants, Bodies), where the target has it
%%   ccl_tb_type(+Name, -Type)      its result's type, ccl_type_of/2's
%%   ir_tb_call(+Name, +Row, +Args, -V, -T)   the call lowered: clang's own IR for it, from the table
%%
%% clang's intrinsics headers are C over these builtins: `_mm_max_ps(a, b)' is `__builtin_ia32_maxps(a, b)', and each of the 2,000 was
%% `use of unknown builtin'. The tables are clang's answers, written by module/gen-tbuiltins.pl: library/ccl_ia32.pl for SSE to AVX2 and its
%% kin, library/ccl_ia32x.pl for the 512 bit and the masked forms, and library/ccl_neon.pl, each loaded at a run's first name that asks it. A body's line
%% is LLVM IR with %aI for the operand I, %tJ for a value of its own and {C,B,W,...} for a number that the constant arguments
%% give: C and the weight W of each bit B that is set of the constants' number, the first one's value and 256 times the second's.

ccl_tb_row(B, tb(R, Ps, F, Cs, Bs)) :- atom(B), ( sub_atom(B, 0, _, _, '__builtin_neon_') ; sub_atom(B, 0, _, _, '__builtin_arm_') ), !, \+ dr_cpu_x86, ccl_tb_load(ccl_neon), ccl_neon(B, R, Ps, F, Cs, Bs), !.
ccl_tb_row(B, tb(R, Ps, F, Cs, Bs)) :- atom(B), dr_cpu_x86,
    (   ccl_tb_load(ccl_ia32), ccl_ia32(B, R, Ps, F, Cs, Bs) -> true
    ;   ccl_tb_load(ccl_ia32x), ccl_ia32x(B, R, Ps, F, Cs, Bs) -> true ).
ccl_tb_load(L) :- ( nb_current('$ccl_tb_loaded', Ls) -> true ; Ls = [] ), ( memberchk(L, Ls) -> true ; ensure_loaded(library(L)), nb_setval('$ccl_tb_loaded', [L|Ls]) ).
ccl_tb_type(B, T) :- ccl_tb_row(B, tb(R, _, _, _, _)), !, ccl_tb_ctype(R, T).
%% ... the table's types
ccl_tb_ctype(v(N, E), base([], [vec(size, N, T)])) :- !, ccl_tb_ctype(E, T).
ccl_tb_ctype(p(E), ptr([], T)) :- !, ccl_tb_ctype(E, T).
ccl_tb_ctype(pc(E), ptr([], base([const], S))) :- !, ccl_tb_ctype(E, base([], S)).
ccl_tb_ctype(W, base([], S)) :- ccl_tb_word(W, S), !.
ccl_tb_ctype(W, base([], [W])).
ccl_tb_word(schar, [signed, char]).
ccl_tb_word(uchar, [unsigned, char]).
ccl_tb_word(ushort, [unsigned, short]).
ccl_tb_word(uint, [unsigned, int]).
ccl_tb_word(ulong, [unsigned, long]).
ccl_tb_word(llong, [long, long]).
ccl_tb_word(ullong, [unsigned, long, long]).
ccl_tb_word(int128, ['__int128']).
ccl_tb_word(uint128, [unsigned, '__int128']).

ir_tb_call(B, tb(R, Ps, F, Cs, Bs), Args, V, T) :-
    ccl_tb_ctypes(Ps, Ts), ccl_tb_params(Ts, Fps), ir_arg_count(callee(B), Fps, false, Args),
    ir_tb_consts(Cs, Args, B, 0, 0, Key), ir_tb_args(Args, Ts, Cs, 0, Vs),
    ( member(b(Ns, Ls), Bs), ccl_tb_in(Key, Ns) -> true ; ir_fail(builtin_const_arg(B)) ),
    ccl_tb_ctype(R, T), ir_tb_needs(B, F), ir_tb_lines(Ls, Key, Vs, [], Vr), ( R == void -> V = 0 ; ir_type(T, TL), ir_tb_result(Vr, TL, V) ).
%% ... the result, whose LLVM type NEON's `_v' builtins have by their type code and not by their C type
ir_tb_result(Vr, TL, V) :- atom_concat(TL, ' ', TP), atom_concat(TP, V, Vr), !.
ir_tb_result(Vr, TL, V) :- atomic_list_concat(Ws, ' ', Vr), append(Ts, [V0], Ws), !, atomic_list_concat(Ts, ' ', T0), ir_fresh(V), ir_ins([V, ' = bitcast ', T0, ' ', V0, ' to ', TL]).
ccl_tb_ctypes([], []).
ccl_tb_ctypes([P|Ps], [T|Ts]) :- ccl_tb_ctype(P, T), ccl_tb_ctypes(Ps, Ts).
ccl_tb_params([], []).
ccl_tb_params([T|Ts], [param(T, none)|Ps]) :- ccl_tb_params(Ts, Ps).
%% ... the constants: clang's words of an argument that is none, or that the instruction does not take
ir_tb_consts([], _, _, _, K, K).
ir_tb_consts([c(I, Ns)|Cs], As, B, Sh, K0, K) :- nth0(I, As, A),
    ( catch(ccl_const_eval(A, N0), _, fail), integer(N0) -> true ; ir_fail(builtin_const_arg(B)) ),
    ( ccl_tb_in(N0, Ns) -> N = N0 ; N0 < 0, N0 >= -128, N is N0 + 256, ccl_tb_in(N, Ns) -> true ; ccl_tb_range(Ns, Lo, Hi), ( dr_cpu_x86 -> ir_fail(arg_range_w(N0, Lo, Hi)) ; ir_fail(arg_range(N0, Lo, Hi)) ) ),
    K1 is K0 + (N << Sh), Sh1 is Sh + 8, ir_tb_consts(Cs, As, B, Sh1, K1, K).
ccl_tb_in(N, Ns) :- member(X, Ns), ( X = A-B -> N >= A, N =< B ; N =:= X ), !.
ccl_tb_range(Ns, Lo, Hi) :- Ns = [A|_], last(Ns, Z), ( A = Lo-_ -> true ; Lo = A ), ( Z = _-Hi -> true ; Hi = Z ).
%% ... the operands, each of its parameter's type; a constant has none
ir_tb_args([], [], _, _, []).
ir_tb_args([A|As], [T|Ts], Cs, I, [V|Vs]) :-
    (   memberchk(c(I, _), Cs) -> V = none
    ;   ir_expr(A, V0, T0, L0), ( ir_vec_ll(L0) -> true ; ir_builtin_param(A, T0, T) ), ir_type(T, L), ir_convert(V0, T0, L0, T, L, V) ),
    I1 is I + 1, ir_tb_args(As, Ts, Cs, I1, Vs).
%% ... the lines
ir_tb_lines([], _, _, _, none).
ir_tb_lines([Ln|Ls], K, Vs, Ns0, R) :- ir_tb_numbers(Ln, K, Ln1), atomic_list_concat([P0|Ps], '%', Ln1), ir_tb_names(Ps, Vs, Ns0, Ns, Qs), atomic_list_concat([P0|Qs], X),
    (   sub_atom(X, 0, 2, _, '= ') -> sub_atom(X, 2, _, 0, R)
    ;   ir_tb_declare(X), ir_ins([X]), ir_tb_lines(Ls, K, Vs, Ns, R) ).
ir_tb_names([], _, Ns, Ns, []).
ir_tb_names([P|Ps], Vs, Ns0, Ns, [N, R|Qs]) :- sub_atom(P, 0, 1, _, C), sub_atom(P, 1, _, 0, P1), ir_tb_number(P1, I, R),
    (   C == a -> nth0(I, Vs, N), Ns1 = Ns0
    ;   memberchk(I-N0, Ns0) -> N = N0, Ns1 = Ns0
    ;   ir_fresh(N), Ns1 = [I-N|Ns0] ), ir_tb_names(Ps, Vs, Ns1, Ns, Qs).
ir_tb_number(P, I, R) :- atom_codes(P, Cs), ir_tb_digits(Cs, Ds, Rs), number_codes(I, Ds), atom_codes(R, Rs).
ir_tb_digits([C|Cs], [C|Ds], R) :- C >= 0'0, C =< 0'9, !, ir_tb_digits(Cs, Ds, R).
ir_tb_digits(R, [], R).
ir_tb_numbers(Ln, _, Ln) :- \+ sub_atom(Ln, _, 1, _, '{'), !.
ir_tb_numbers(Ln, K, Ln1) :- atomic_list_concat([P0|Ps], '{', Ln), ir_tb_holes(Ps, K, Qs), atomic_list_concat([P0|Qs], Ln1).
ir_tb_holes([], _, []).
ir_tb_holes([P|Ps], K, [N, R|Qs]) :- sub_atom(P, B, 1, A, '}'), !, sub_atom(P, 0, B, _, H), sub_atom(P, _, A, 0, R),
    ( atomic_list_concat(As, ',', H), ir_tb_nums(As, [C|Ws]) -> ir_tb_sum(Ws, K, C, N) ; atomic_list_concat(['{', H, '}'], N) ),   % a brace that is LLVM's own, a struct's type
    ir_tb_holes(Ps, K, Qs).
ir_tb_holes([P|Ps], K, ['{', P|Qs]) :- ir_tb_holes(Ps, K, Qs).
ir_tb_nums([], []).
ir_tb_nums([A|As], [N|Ns]) :- catch(atom_number(A, N), _, fail), integer(N), ir_tb_nums(As, Ns).
ir_tb_sum([], _, N, N).
ir_tb_sum([B, W|Ws], K, N0, N) :- ( K >> B /\ 1 =:= 1 -> N1 is N0 + W ; N1 = N0 ), ir_tb_sum(Ws, K, N1, N).
%% ... the declaration of the intrinsic that a line calls
ir_tb_declare(X) :- ( sub_atom(X, B, 6, _, '@llvm.') -> S is B + 1, sub_atom(X, S, _, 0, Y), sub_atom(Y, E, 1, _, '('), !, sub_atom(Y, 0, E, _, N), ( ( ccl_tb_loaded(ccl_ia32), ccl_ia32_decl(N, D) ; ccl_tb_loaded(ccl_neon), ccl_neon_decl(N, D) ; ccl_tb_loaded(ccl_ia32x), ccl_ia32x_decl(N, D) ) -> ir_note_extern(N, raw(D)) ; true ) ; true ).
ccl_tb_loaded(L) :- nb_current('$ccl_tb_loaded', Ls), memberchk(L, Ls).
%% THE FEATURES THAT A CALL NEEDS (1.6.214; clang's CodeGenFunction::checkTargetFeatures, C and C++ alike): a builtin whose features the
%% function has not is `'__builtin_ia32_phaddd256' needs target feature avx2', and a call of an `always_inline' function with a
%% target attribute from one that lacks a feature of it `always_inline function '_mm256_add_epi32' requires target feature 'avx2',
%% but would be inlined into function 'f' that is compiled without support for 'avx2'', the first of the attribute that is missing.
%% The function's features are the build's flags with its own attribute's. LLVM's words of it, `Cannot select', stopped the run
ir_tb_needs(_, '') :- !.
ir_tb_needs(_, _) :- \+ dr_cpu_x86, !.   % aarch64's features have no table of their macros here: LLVM's word of an instruction that is not there
ir_tb_needs(B, F) :- ( ir_tb_has(F) -> true ; atomic_list_concat(['\'', B, '\' needs target feature ', F], W), ir_tb_say(W) ).
%% ... the first function with such an error alone (clang's CodeGenerator::HandleTopLevelDecl, which makes no code after it); an ABI word stops nothing
ir_tb_say(W) :- nb_getval('$ir_fn', F), ( nb_current('$ir_tb_stop', F0), F0 \== none, F0 \== F -> true ; nb_setval('$ir_tb_stop', F), ir_warn(say(W, error, [])) ).
ir_tb_stopped :- nb_current('$ir_tb_stop', F0), F0 \== none, nb_getval('$ir_fn', F), F0 \== F.
ir_tb_target_call(N, T, Ps, RT) :- ( ir_gattr_any(N, T, target(S)) -> atomic_list_concat(Ws, ',', S) ; Ws = [] ),
    (   Ws \== [], ir_tb_inlined(N, T), member(W, Ws), ir_tb_positive(W), \+ ir_tb_has(W), !, nb_getval('$ir_fn', F), dr_short_name(N, N1), dr_short_name(F, F1),
        atomic_list_concat(['always_inline function \'', N1, '\' requires target feature \'', W, '\', but would be inlined into function \'', F1, '\' that is compiled without support for \'', W, '\''], M), ir_tb_say(M) ; true ),
    ( member(P, Ps), ( P = param(PT, _) ; P = param(PT, _, _) ), ir_tb_wide(PT, Fe), ir_tb_wide_said(argument, PT, Fe, Ws, N, T) -> true
    ; ir_tb_wide(RT, Fr), ir_tb_wide_said(return, RT, Fr, Ws, N, T) -> true ; true ).
ir_tb_positive(W) :- \+ ( member(P, ['no-', 'arch=', 'tune=']), sub_atom(W, 0, _, _, P) ), W \== default, W \== ''.
%% ... AND A VECTOR WIDER THAN 128 BITS CHANGES THE ABI WITH AVX (clang's X86_64TargetCodeGenInfo::checkFunctionCallABI): an argument or a result of
%% one, where the caller or the callee alone has AVX -- AVX-512 past 256 bits -- is an error, and where neither has and the callee is seen by other
%% units clang's warning [-Wpsabi]; the first such argument alone, then the result
ir_tb_wide(T, F) :- catch(ccl_resolve_type(T, R), _, fail), R = base(_, [vec(_, _, _)]), catch(ccl_size_of(R, S), _, fail), S > 16, ( S > 32 -> F = avx512f ; F = avx ).
ir_tb_wide_said(K, T, F, Ws, N, NT) :- \+ ir_tb_stopped, ( ir_tb_has(F) -> A = yes ; A = no ), ( ( findall(X, ( member(W, Ws), ir_tb_positive(W), X = W ), Xs), ir_tb_has_in(F, build, Xs) ) -> B = yes ; B = no ),
    (   A == yes, B == yes -> fail
    ;   A == no, B == no -> \+ ir_tb_inlined(N, NT), \+ ir_tb_internal(N), Kd = ' [-Wpsabi]'
    ;   Kd = error ),
    ( catch(ir_type_aka(T, TT), _, fail) -> true ; TT = '?' ), ( F == avx -> Av = 'AVX' ; Av = 'AVX512' ), ir_tb_vector_words(T, Vw),
    atomic_list_concat([Av, ' vector ', K, ' of type \'', TT, '\'', Vw, ' without \'', F, '\' enabled changes the ABI'], M), ir_warn(say(M, Kd, [])).
ir_tb_internal(N) :- nb_current('$ir_unit_defs', Ds), memberchk(N, Ds), !.
ir_tb_vector_words(T, W) :- ( ccl_vector_parts(T, size, K, E), catch(ir_type_text(E, ET), _, fail), \+ ( catch(ir_type_text(T, TT), _, fail), sub_atom(TT, _, _, _, vector_size) ) -> atomic_list_concat([' (vector of ', K, ' \'', ET, '\' values)'], W) ; W = '' ).
%% a feature expression of clang's, `avx512f,avx512vl', `sse4.2|crc32', `(avx512bf16,avx512vl)|avxneconvert', in the function that is lowered
ir_tb_has(F) :- nb_getval('$ir_fn', Fn), ( nb_current('$ir_feat_memo', m(Fn, Ms)) -> true ; Ms = [] ),
    ( memberchk(F-R, Ms) -> true ; ( ir_tb_has_in(F, fn(Fn), []) -> R = yes ; R = no ), nb_setval('$ir_feat_memo', m(Fn, [F-R|Ms])) ), R == yes.
ir_tb_has_in(F, Where, More) :- atom_codes(F, Cs), ir_tb_alts(As, Cs, []), !, ( Where = fn(Fn) -> ir_tb_fn_words(Fn, Ws) ; Ws = [] ), append(Ws, More, Ws1), ir_tb_with(Ws1, ir_tb_any(As)).
ir_tb_alts([A|As]) --> ir_tb_ands(A), ( "|" -> ir_tb_alts(As) ; { As = [] } ).
ir_tb_ands([X|Xs]) --> ir_tb_atom(X), ( "," -> ir_tb_ands(Xs) ; { Xs = [] } ).
ir_tb_atom(any(As)) --> "(", !, ir_tb_alts(As), ")".
ir_tb_atom(W) --> ir_tb_word(Cs), { Cs \== [], atom_codes(W, Cs) }.
ir_tb_word([C|Cs]) --> [C], { \+ memberchk(C, [0'(, 0'), 0',, 0'|]) }, !, ir_tb_word(Cs).
ir_tb_word([]) --> [].
ir_tb_any(As) :- member(A, As), \+ ( member(X, A), \+ ir_tb_one(X) ), !.
ir_tb_one(any(As)) :- !, ir_tb_any(As).
ir_tb_one(F) :- atom_concat('-m', F, X), findall(M, catch(ccl_cpu_flag_macro(x86_64, X, M, _), _, fail), Ms), \+ ( member(M, Ms), \+ pp_predef_macro(M, obj, _) ).
ir_tb_fn_words(Fn, Ws) :- ( atom(Fn), ( catch(ccl_declared(Fn, T), _, fail) -> true ; T = none ), ir_gattr_any(Fn, T, target(S)) -> atomic_list_concat(Ws, ',', S) ; Ws = [] ).
%% ... under a function's own words, the flags and the CPU that it names
ir_tb_with(Ws, G) :- catch(ensure_loaded(library(ccl_cpuflags)), _, true), ( nb_current('$ccl_cpu_flags', Fs0) -> true ; Fs0 = [] ), ( nb_current('$ccl_cpu_tab', Tab0) -> true ; Tab0 = none ),
    findall(x86(X), ( member(W, Ws), ( atom_concat('no-', N, W) -> atom_concat('-mno-', N, X) ; \+ sub_atom(W, _, _, _, '='), W \== default, atom_concat('-m', W, X) ) ), Fs1), append(Fs0, Fs1, Fs),
    ( member(W, Ws), atom_concat('arch=', C, W) -> catch(ensure_loaded(library(ccl_cpumacros)), _, true), Tab = cpu(x86_64, march, C) ; Tab = Tab0 ),
    nb_setval('$ccl_cpu_flags', Fs), nb_setval('$ccl_cpu_tab', Tab), ( catch(G, _, fail) -> R = yes ; R = no ), nb_setval('$ccl_cpu_flags', Fs0), nb_setval('$ccl_cpu_tab', Tab0), R == yes.
%% ... always_inline as the read keeps it: the program's among LLVM's words (ccl_llfn_plain/2), a library header's by its name
ir_tb_inlined(N, T) :- ( ir_gattr_any(N, T, always_inline) -> true ; ir_gattr_any(N, T, llfn(Ws)), memberchk(alwaysinline, Ws) ), !.
