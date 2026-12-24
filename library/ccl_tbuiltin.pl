%% library(ccl_tbuiltin) -- clang's builtins of a machine by a table (1.6.214): x86-64's `__builtin_ia32_*'
%%
%%   ccl_tb_row(+Name, -Row)        the builtin's row, tb(Result, Parameters, Features, Constants, Bodies), where the target has it
%%   ccl_tb_type(+Name, -Type)      its result's type, ccl_type_of/2's
%%   ir_tb_call(+Name, +Row, +Args, -V, -T)   the call lowered: clang's own IR for it, from the table
%%
%% clang's intrinsics headers are C over these builtins: `_mm_max_ps(a, b)' is `__builtin_ia32_maxps(a, b)', and each of the 2,000 was
%% `use of unknown builtin'. The tables are clang's answers, written by module/gen-ia32.pl: library/ccl_ia32.pl for SSE to AVX2 and its
%% kin and library/ccl_ia32x.pl for the 512 bit and the masked forms, each loaded at a run's first name that asks it. A body's line
%% is LLVM IR with %aI for the operand I, %tJ for a value of its own and {C,B,W,...} for a number that the constant arguments
%% give: C and the weight W of each bit B that is set of the constants' number, the first one's value and 256 times the second's.

ccl_tb_row(B, tb(R, Ps, F, Cs, Bs)) :- atom(B), sub_atom(B, 0, 15, _, '__builtin_ia32_'), dr_cpu_x86,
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

ir_tb_call(B, tb(R, Ps, _, Cs, Bs), Args, V, T) :-
    ccl_tb_ctypes(Ps, Ts), ccl_tb_params(Ts, Fps), ir_arg_count(callee(B), Fps, false, Args),
    ir_tb_consts(Cs, Args, B, 0, 0, Key), ir_tb_args(Args, Ts, Cs, 0, Vs),
    ( member(b(Ns, Ls), Bs), ccl_tb_in(Key, Ns) -> true ; ir_fail(builtin_const_arg(B)) ),
    ccl_tb_ctype(R, T), ir_tb_lines(Ls, Key, Vs, [], Vr), ( R == void -> V = 0 ; ir_type(T, TL), atom_concat(TL, ' ', TP), atom_concat(TP, V, Vr) ).
ccl_tb_ctypes([], []).
ccl_tb_ctypes([P|Ps], [T|Ts]) :- ccl_tb_ctype(P, T), ccl_tb_ctypes(Ps, Ts).
ccl_tb_params([], []).
ccl_tb_params([T|Ts], [param(T, none)|Ps]) :- ccl_tb_params(Ts, Ps).
%% ... the constants: clang's words of an argument that is none, or that the instruction does not take
ir_tb_consts([], _, _, _, K, K).
ir_tb_consts([c(I, Ns)|Cs], As, B, Sh, K0, K) :- nth0(I, As, A),
    ( catch(ccl_const_eval(A, N0), _, fail), integer(N0) -> true ; ir_fail(builtin_const_arg(B)) ),
    ( ccl_tb_in(N0, Ns) -> N = N0 ; N0 < 0, N0 >= -128, N is N0 + 256, ccl_tb_in(N, Ns) -> true ; ccl_tb_range(Ns, Lo, Hi), ir_fail(arg_range(N0, Lo, Hi)) ),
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
ir_tb_declare(X) :- ( sub_atom(X, B, 6, _, '@llvm.') -> S is B + 1, sub_atom(X, S, _, 0, Y), sub_atom(Y, E, 1, _, '('), !, sub_atom(Y, 0, E, _, N), ( ( ccl_tb_loaded(ccl_ia32), ccl_ia32_decl(N, D) ; ccl_tb_loaded(ccl_ia32x), ccl_ia32x_decl(N, D) ) -> ir_note_extern(N, raw(D)) ; true ) ; true ).
ccl_tb_loaded(L) :- nb_current('$ccl_tb_loaded', Ls), memberchk(L, Ls).
