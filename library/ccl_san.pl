%% library(ccl_san) -- the checks of -fsanitize=undefined, written into the IR as clang writes them (1.6.214)
%%
%%   san_on(+Kind)                 the check is on for the function being lowered: alignment, null, shift-base ...
%%   san_check(+Conds, +Handler, +Data, +Vals)
%%                                 a check: Conds is a list of Kind-Cond, each an i1 that is true where the program is right; Data the
%%                                 fields of the handler's static data after its place, Vals its values
%%   san_arith/6, san_shift/7, san_step/5, san_neg/4, san_gep/6, san_bounds/6, san_access/4, san_float_int/6, san_load/4 ...
%%                                 each check at its operation, called by the lowering where '$san' is `on'
%%
%% clang's CodeGenFunction::EmitCheck: the condition, a branch weighted to the right road, and on the other a call of
%% `__ubsan_handle_NAME(static data, values)', from which the program goes on, or of its `_abort' form under -fno-sanitize-recover,
%% or `llvm.ubsantrap' under -fsanitize-trap. The runtime is the one that clang has beside it, linked by the driver (dr_san_link/1).
%% A check's line and column are the expression's own, by the columns that -g finds (ir_xbegin/1).

san_on(K) :- nb_current('$san_set', Ks), memberchk(K, Ks), \+ ( nb_current('$san_off', Os), ( memberchk(K, Os) ; memberchk(all, Os) ) ).
%% ... the groups' members (clang's Sanitizers.def)
san_group(undefined, [alignment, bool, builtin, 'array-bounds', enum, 'float-cast-overflow', 'integer-divide-by-zero', 'nonnull-attribute', null, 'object-size', 'pointer-overflow', return, 'returns-nonnull-attribute', 'shift-base', 'shift-exponent', 'signed-integer-overflow', unreachable, 'vla-bound', function]).
san_group('undefined-trap', Ks) :- san_group(undefined, Ks).
san_group(shift, ['shift-base', 'shift-exponent']).
san_group(bounds, ['array-bounds', 'local-bounds']).
san_group(integer, ['signed-integer-overflow', 'unsigned-integer-overflow', 'shift-base', 'shift-exponent', 'integer-divide-by-zero', 'implicit-unsigned-integer-truncation', 'implicit-signed-integer-truncation', 'implicit-integer-sign-change', 'unsigned-shift-base']).
san_group('implicit-integer-truncation', ['implicit-unsigned-integer-truncation', 'implicit-signed-integer-truncation']).
san_group('implicit-integer-arithmetic-value-change', ['implicit-integer-sign-change', 'implicit-signed-integer-truncation']).
san_group('implicit-conversion', ['implicit-unsigned-integer-truncation', 'implicit-signed-integer-truncation', 'implicit-integer-sign-change', 'implicit-bitfield-conversion']).
san_group(nullability, ['nullability-arg', 'nullability-assign', 'nullability-return']).
san_kinds(N, Ks) :- ( san_group(N, Ks) -> true ; Ks = [N] ).

%% ... those that are done, and those of them that the lowering writes
san_ub(K) :- memberchk(K, [alignment, bool, builtin, 'array-bounds', enum, 'float-cast-overflow', 'float-divide-by-zero', function, 'integer-divide-by-zero', 'nonnull-attribute', null, 'object-size', 'pointer-overflow', return, 'returns-nonnull-attribute', 'shift-base', 'shift-exponent', 'signed-integer-overflow', unreachable, 'unsigned-integer-overflow', 'unsigned-shift-base', 'vla-bound']).
san_done(K) :- ( san_ub(K) -> true ; memberchk(K, [leak, 'safe-stack']) ).

%% ---- a check's branch and its handler's call
san_check(Cs0, H, Data, Vs) :- findall(K-C, ( member(K-C, Cs0), C \== true, san_on(K) ), Cs), ( Cs == [] -> true ; san_checks(Cs, H, Data, Vs) ).
san_checks(Cs, H, Data, Vs) :-
    findall(C, ( member(K-C, Cs), san_fate(K, trap) ), Ts), ( Ts == [] -> true ; san_all(Ts, T), san_trap(T, H) ),
    findall(C, ( member(K-C, Cs), san_fate(K, fatal) ), Fs), findall(C, ( member(K-C, Cs), san_fate(K, recover) ), Rs),
    ( Fs == [] -> true ; san_all(Fs, F), san_call(F, H, Data, Vs, fatal) ), ( Rs == [] -> true ; san_all(Rs, R), san_call(R, H, Data, Vs, recover) ).
san_all([C], C) :- !.
san_all([C|Cs], R) :- san_all(Cs, R0), ir_fresh(R), ir_ins([R, ' = and i1 ', C, ', ', R0]).
san_fate(K, F) :- ( nb_current('$san_trap', Ts), memberchk(K, Ts) -> F0 = trap ; memberchk(K, [unreachable, return]) -> F0 = fatal ; nb_current('$san_fatal', Fs), memberchk(K, Fs) -> F0 = fatal ; F0 = recover ), F = F0.
san_branch(C, LH, LC) :- ir_label(LH), ir_label(LC), san_weights(W), ir_end(['br i1 ', C, ', label %', LC, ', label %', LH, ', !prof !', W]), ir_block(LH).
%% ... the right road's weight, a node of the unit's metadata
san_weights('{!"branch_weights", i32 1048575, i32 1}').
san_trap(C, H) :- san_trap_number(H, N), ir_note_extern('llvm.ubsantrap', raw('declare void @llvm.ubsantrap(i8 immarg)')), san_branch(C, _, LC), ir_ins(['call void @llvm.ubsantrap(i8 ', N, ') noreturn nounwind']), ir_end(['unreachable']), ir_block(LC).
san_call(C, H, Data, Vs, Fate) :-
    ( C == false -> true ; san_branch(C, _, LC) ), san_handler_name(H, Fate, F),
    ( nb_current('$san_minimal', yes) -> As = [], Ds = [] ; san_data(Data, D), findall(A, ( member(V, Vs), atom_concat('i64 ', V, A) ), As1), atom_concat('ptr ', D, A0), As = [A0|As1], findall(i64, member(_, Vs), Ds1), Ds = [ptr|Ds1] ),
    atomic_list_concat(As, ', ', AT), atomic_list_concat(Ds, ', ', DT), ( ( Fate == fatal ; san_never(H) ) -> Q = ' noreturn nounwind' ; Q = ' nounwind' ),
    atomic_list_concat(['declare void @', F, '(', DT, ')'], Dc), ir_note_extern(F, raw(Dc)), ir_ins(['call void @', F, '(', AT, ')', Q]),
    ( ( Fate == fatal ; san_never(H) ) -> ir_end(['unreachable']) ; ir_end(['br label %', LC]) ), ( C == false -> true ; ir_block(LC) ).
san_never(builtin_unreachable).
san_never(missing_return).
san_handler_name(H, Fate, F) :- ( nb_current('$san_minimal', yes) -> M = '_minimal' ; M = '' ), ( Fate == fatal, \+ san_never(H) -> A = '_abort' ; A = '' ),
    ( M == '', memberchk(H, [type_mismatch, nonnull_return]) -> V = '_v1' ; V = '' ), atomic_list_concat(['__ubsan_handle_', H, V, M, A], F).
%% ... the trap's number, clang's SanitizerHandler
san_trap_number(H, N) :- memberchk(H-N, [add_overflow-0, builtin_unreachable-1, divrem_overflow-3, dynamic_type_cache_miss-4, float_cast_overflow-5, function_type_mismatch-6, implicit_conversion-7, invalid_builtin-8, load_invalid_value-10, missing_return-11, mul_overflow-12, negate_overflow-13,
    nonnull_arg-16, nonnull_return-17, out_of_bounds-18, pointer_overflow-19, shift_out_of_bounds-20, sub_overflow-21, type_mismatch-22, alignment_assumption-23, vla_bound_not_positive-24]).

%% ---- the static data: the check's place, then its fields -- type(T), i8(N), i32(N), place(L, C)
san_data([only(F)], G) :- !, san_glob([F], G).
san_data(Fs, G) :- san_loc(L), san_glob([L|Fs], G).
san_glob(Fs, G) :- san_fields(Fs, Ts, Vs), atomic_list_concat(Ts, ', ', TT), atomic_list_concat(Vs, ', ', VT), san_next(N), atom_concat('.san.', N, G0), atom_concat('@', G0, G),
    atomic_list_concat([G, ' = private unnamed_addr global { ', TT, ' } { ', VT, ' }'], D), ir_note_extern(G0, raw(D)).
san_fields([], [], []).
san_fields([F|Fs], [T|Ts], [V|Vs]) :- san_field(F, T, X), atomic_list_concat([T, ' ', X], V), san_fields(Fs, Ts, Vs).
san_field(loc(F, L, C), '{ ptr, i32, i32 }', X) :- atomic_list_concat(['{ ptr ', F, ', i32 ', L, ', i32 ', C, ' }'], X).
san_field(type(T), ptr, X) :- san_type(T, X).
san_field(i8(N), i8, N).
san_field(i32(N), i32, N).
san_next(N) :- ( nb_current('$san_n', N0), integer(N0) -> true ; N0 = 0 ), N is N0 + 1, nb_setval('$san_n', N).
%% ... the place of the expression that is being lowered, its file by its name as the program gave it
san_loc(loc(F, L, C)) :- nb_getval('$ir_line', L0), ( nb_current('$san_line', L1), integer(L1) -> true ; L1 = L0 ), ( integer(L1) -> true ; L1 = 0 ),
    ( catch(ccl_line_plain(L1, P, L), _, fail) -> true ; L = L1, san_file(P) ), ( nb_current('$ir_col', C0), integer(C0), nb_current('$ir_xcols', on), \+ nb_current('$san_al', no) -> C = C0 ; C = 0 ), san_text(P, F).   % (a macro's text has no column)
san_file(P) :- nb_current('$ir_fn', D), atom(D), D \== file, ( catch('$ir_hfile'(D, P0), _, fail), atom(P0) -> P = P0 ; ccl_lang(cpp), catch(cpp_library_function(D), _, fail) -> P = '<libc++>' ), !.
san_file(P) :- nb_current('$ccl_src_file', P), !.
san_file(unknown).
san_text(P, F) :- ( nb_current('$san_files', Fs) -> true ; Fs = [] ), ( memberchk(P-F0, Fs) -> F = F0 ; length(Fs, N), atom_concat('.san.src.', N, G), atom_concat('@', G, F), nb_setval('$san_files', [P-F|Fs]), san_cstring(P, T, K), atomic_list_concat([F, ' = private unnamed_addr constant [', K, ' x i8] c"', T, '\\00", align 1'], D), ir_note_extern(G, raw(D)) ).
san_cstring(A, T, K) :- atom_codes(A, Cs), length(Cs, N), K is N + 1, ir_dbg_mesc(A, T), nonvar(Cs).
%% ... a type's descriptor: its kind and its width, and the text that a message shows of it, quoted
san_type(T, G) :- ( nb_current('$san_types', Ts) -> true ; Ts = [] ), san_type_text(T, S), san_type_info(T, K, I), ( memberchk(t(S, K, I)-G0, Ts) -> G = G0
    ;   length(Ts, N), atom_concat('.san.type.', N, G1), atom_concat('@', G1, G), nb_setval('$san_types', [t(S, K, I)-G|Ts]), san_cstring(S, X, Z), atomic_list_concat([G, ' = private unnamed_addr constant { i16, i16, [', Z, ' x i8] } { i16 ', K, ', i16 ', I, ', [', Z, ' x i8] c"', X, '\\00" }'], D), ir_note_extern(G1, raw(D)) ).
san_type_text(T, S) :- ( catch(ir_type_aka(T, S1), _, fail), atom(S1) -> true ; S1 = '?' ), san_bounds_text(T, S1, S0), ( sub_atom(S0, _, _, _, '\' (aka ') -> atomic_list_concat(['\'', S0, '\')'], S) ; atomic_list_concat(['\'', S0, '\''], S) ).
%% ... a variable length array's bounds as its declaration wrote them, `'int[n]''
san_bound_note(V, E) :- ( nb_current('$san_vlas', Vs) -> true ; Vs = [] ), nb_setval('$san_vlas', [V-E|Vs]).
san_bounds_text(T, S0, S) :- san_vla_dims(T, Es), Es \== [], atomic_list_concat(Ps, '[]', S0), length(Ps, N), length(Es, M), N =:= M + 1, !, san_weave(Ps, Es, Ts), atomic_list_concat(Ts, S).
san_bounds_text(_, S, S).
san_vla_dims(arr(vla(V), E), [X|Xs]) :- !, ( nb_current('$san_vlas', Vs), memberchk(V-B, Vs), san_expr_text(B, X) -> true ; X = '' ), san_vla_dims(E, Xs).
san_vla_dims(_, []).
san_weave([P], [], [P]).
san_weave([P|Ps], [E|Es], [P, '[', E, ']'|Ts]) :- san_weave(Ps, Es, Ts).
san_expr_text(id(N), N) :- atom(N).
san_expr_text(int(N), N).
san_expr_text(cast(_, E), T) :- san_expr_text(E, T).
san_expr_text(bin(Op, A, B), T) :- san_expr_text(A, X), san_expr_text(B, Y), atomic_list_concat([X, ' ', Op, ' ', Y], T).
san_type_info(T, K, I) :- catch(ccl_resolve_type(T, R), _, fail), catch(ir_type(R, LL), _, fail), ( ir_fp_ll(LL) -> K = 1, san_fp_bits(LL, I) ; R \= ptr(_, _), san_int_width(R, W) -> K = 0, san_log2(W, 0, Lg), ( ir_signed(R) -> Sg = 1 ; Sg = 0 ), I is Lg * 2 + Sg ), !.
san_type_info(_, -1, 0).
san_int_width(R, W) :- ( ccl_is_integer(R) -> true ; R = base(_, [enum(_, _)]) ), ccl_size_of(R, B), W is B * 8.
san_log2(1, L, L) :- !.
san_log2(W, L0, L) :- W1 is W // 2, L1 is L0 + 1, san_log2(W1, L1, L).
san_fp_bits(half, 16).
san_fp_bits(bfloat, 16).
san_fp_bits(float, 32).
san_fp_bits(double, 64).
san_fp_bits(x86_fp80, 128).
san_fp_bits(fp128, 128).
%% ... a value as the handler takes it, an i64: a wider one by its address
san_value(V, LL, W) :- ( LL == i64 -> W = V ; ir_bits(LL, N), N < 64 -> ir_op1(zext, LL, V, i64, W) ; LL == ptr -> ir_op1(ptrtoint, ptr, V, i64, W) ; LL == double -> ir_op1(bitcast, double, V, i64, W) ; memberchk(LL-I, [float-i32, half-i16, bfloat-i16]) -> ir_op1(bitcast, LL, V, I, W0), ir_op1(zext, I, W0, i64, W)
    ;   ir_tmp(LL, P), ir_ins(['store ', LL, ' ', V, ', ptr ', P]), ir_op1(ptrtoint, ptr, P, i64, W) ).

%% ---- the arithmetic (EmitOverflowCheckedBinOp, EmitDiv, EmitShl): the operator's instruction with its check
san_arith(Op, T, LL, A, B, V) :- memberchk(Op, ['+', '-', '*']), ir_bits(LL, _), !, san_over(Op, T, H, _), san_overflow(H, T, LL, A, B, V, [A, B]).
san_arith(Op, T, LL, A, B, V) :- memberchk(Op, ['/', '%']), ir_bits(LL, N), !, ir_fresh(Z), ir_ins([Z, ' = icmp ne ', LL, ' ', B, ', 0']),
    ( ir_signed(T), san_on('signed-integer-overflow') -> san_int_min(N, LL, Mn), ir_fresh(X), ir_ins([X, ' = icmp ne ', LL, ' ', A, ', ', Mn]), ir_fresh(Y), ir_ins([Y, ' = icmp ne ', LL, ' ', B, ', -1']), ir_fresh(O), ir_ins([O, ' = or i1 ', X, ', ', Y]), Cs = ['signed-integer-overflow'-O] ; Cs = [] ),
    san_value(A, LL, VA), san_value(B, LL, VB), san_check(['integer-divide-by-zero'-Z|Cs], divrem_overflow, [type(T)], [VA, VB]), ir_arith_op(Op, T, LL, Ins), ir_fresh(V), ir_ins([V, ' = ', Ins, ' ', LL, ' ', A, ', ', B]).
san_arith('/', T, LL, A, B, _) :- ir_fp_ll(LL), san_on('float-divide-by-zero'), ir_fresh(Z), ir_ins([Z, ' = fcmp une ', LL, ' ', B, ', 0.0']), san_value(A, LL, VA), san_value(B, LL, VB), san_check(['float-divide-by-zero'-Z], divrem_overflow, [type(T)], [VA, VB]), fail.
san_int_min(N, LL, Mn) :- ( N < 64 -> Mn is -(1 << (N - 1)) ; N1 is N - 1, ir_fresh(Mn), ir_ins([Mn, ' = shl ', LL, ' 1, ', N1]) ).
san_over(Op, T, H, K) :- ( ir_signed(T) -> K = 'signed-integer-overflow', S = s, \+ ccl_fopt(wrap, yes) ; K = 'unsigned-integer-overflow', S = u ), san_on(K), memberchk(Op-N, ['+'-add, '-'-sub, '*'-mul]), H = h(S, N, K).
san_overflow(h(S, N, K), T, LL, A, B, V, Vs) :- san_with_overflow(S, N, LL, A, B, V, O), ir_fresh(C), ir_ins([C, ' = xor i1 ', O, ', true']), san_values(Vs, LL, Ws), ( Vs = [_] -> H = negate_overflow ; atom_concat(N, '_overflow', H) ), san_check([K-C], H, [type(T)], Ws).
san_with_overflow(S, N, LL, A, B, V, O) :- atomic_list_concat(['llvm.', S, N, '.with.overflow.', LL], I), atomic_list_concat(['{', LL, ', i1}'], P), atomic_list_concat(['declare ', P, ' @', I, '(', LL, ', ', LL, ')'], D), ir_note_extern(I, raw(D)),
    ir_fresh(R), ir_ins([R, ' = call ', P, ' @', I, '(', LL, ' ', A, ', ', LL, ' ', B, ')']), ir_fresh(V), ir_ins([V, ' = extractvalue ', P, ' ', R, ', 0']), ir_fresh(O), ir_ins([O, ' = extractvalue ', P, ' ', R, ', 1']).
san_values([], _, []).
san_values([V|Vs], LL, [W|Ws]) :- san_value(V, LL, W), san_values(Vs, LL, Ws).
%% ... the negation, `-x', and a step of one
san_neg(T, LL, A, V) :- ir_bits(LL, _), san_over('-', T, H, _), san_overflow(H, T, LL, 0, A, V, [A]).
san_step(Op, T, LL, Cur, New) :- ir_bits(LL, _), \+ ir_step_wraps(T, LL), ( Op == add -> O = '+' ; O = '-' ), san_over(O, T, H, _), san_overflow(H, T, LL, Cur, 1, New, [Cur, 1]).
%% ... a shift: the count within the width, and in C the bits that a signed left operand loses, its sign among them; C++20 loses none
san_shift(Op, T, LL, A, VB, TB, LB) :- ir_bits(LL, N), ccl_promote(TB, TC), ir_type(TC, LC), ir_convert(VB, TB, LB, TC, LC, B), M is N - 1, ir_fresh(X), ir_ins([X, ' = icmp ule ', LC, ' ', B, ', ', M]),
    (   Op == '<<', ( ir_signed(T) -> K = 'shift-base', \+ ccl_fopt(wrap, yes), \+ ( ccl_lang(cpp), ccl_std_at_least(20) ) ; K = 'unsigned-shift-base' ), san_on(K)
    ->  ir_convert(B, TC, LC, T, LL, B1), ir_fresh(S), ir_ins([S, ' = sub ', LL, ' ', M, ', ', B1]), ir_fresh(S1), ir_ins([S1, ' = select i1 ', X, ', ', LL, ' ', S, ', ', LL, ' 0']), ir_fresh(R0), ir_ins([R0, ' = lshr ', LL, ' ', A, ', ', S1]),
        ( ( ccl_lang(cpp) ; K == 'unsigned-shift-base' ) -> ir_fresh(R), ir_ins([R, ' = lshr ', LL, ' ', R0, ', 1']) ; R = R0 ), ir_fresh(E), ir_ins([E, ' = icmp eq ', LL, ' ', R, ', 0']), ir_fresh(NX), ir_ins([NX, ' = xor i1 ', X, ', true']), ir_fresh(P), ir_ins([P, ' = or i1 ', E, ', ', NX]), Cs = [K-P]
    ;   Cs = [] ),
    san_value(A, LL, WA), san_value(B, LC, WB), san_check(['shift-exponent'-X|Cs], shift_out_of_bounds, [type(T), type(TC)], [WA, WB]).

%% ---- an address computed from a pointer (EmitCheckedInBoundsGEP): no wrap, and null only from null by nothing; I a count of elements of Sz
%% bytes, its sign Sg, Sub where it is taken away
san_gep(P, E0, I, Sg, Sub, G) :- ( I \== 0, san_on('pointer-overflow'), san_elem_bytes(E0, Sz) -> san_gep_check(P, Sz, I, Sg, Sub, G) ; true ).
san_elem_bytes(T, 1) :- catch(ccl_resolve_type(T, R), _, fail), ( R = base(_, [void]) ; R = fn(_, _, _) ), !.
san_elem_bytes(T, N) :- catch(ccl_size_of(T, N), _, fail), integer(N), N > 0.
san_gep_check(P, Sz, I, Sg, Sub, G) :- san_with_overflow(s, mul, i64, Sz, I, O, F), ir_op1(ptrtoint, ptr, P, i64, B), nonvar(G), ir_fresh(E), ir_ins([E, ' = add i64 ', B, ', ', O]),
    ir_fresh(N1), ir_ins([N1, ' = icmp ne i64 ', B, ', 0']), ir_fresh(N2), ir_ins([N2, ' = icmp ne i64 ', E, ', 0']), ir_fresh(NN), ir_ins([NN, ' = icmp eq i1 ', N1, ', ', N2]),
    ( Sg == no, Sub == no -> san_cmp(uge, E, B, W) ; Sg == no -> san_cmp(ule, E, B, W) ; san_cmp(uge, E, B, W1), san_cmp(ult, E, B, W2), san_cmp(sge, O, 0, S), ir_fresh(W), ir_ins([W, ' = select i1 ', S, ', i1 ', W1, ', i1 ', W2]) ),
    ir_fresh(NF), ir_ins([NF, ' = xor i1 ', F, ', true']), san_all([NN, W, NF], C), san_check(['pointer-overflow'-C], pointer_overflow, [], [B, E]).
san_cmp(Op, A, B, C) :- ir_fresh(C), ir_ins([C, ' = icmp ', Op, ' i64 ', A, ', ', B]).
%% ... an index over an array whose bound is known (EmitBoundsCheck): a trailing member's array is a flexible one but under -fstrict-flex-arrays
san_bounds(A, V, T, LL, Acc, Neg) :- san_on('array-bounds'), san_bound_of(A, AT, N), !, ( ir_signed(T) -> X = sext ; X = zext ), ( LL == i64 -> I0 = V ; ir_op1(X, LL, V, i64, I0) ), ( Neg == yes -> ir_fresh(I), ir_ins([I, ' = sub i64 0, ', I0]) ; I = I0 ),
    ( Acc == yes -> Op = ult ; Op = ule ), san_cmp(Op, I, N, C), san_check(['array-bounds'-C], out_of_bounds, [type(AT), type(T)], [I]).
san_bounds(_, _, _, _, _, _).
san_bound_of(A, AT, N) :- catch(ccl_type_of(A, AT), _, fail), AT \== unknown, catch(ccl_resolve_type(AT, arr(B, _)), _, fail), \+ san_flexible(A), ( B = vla(N) -> true ; B \== none, catch(ccl_const_eval(B, N), _, fail), integer(N) ), !.
san_flexible(E) :- ( E = member(S, F), catch(ccl_type_of(S, T), _, fail) ; E = arrow(S, F), catch(ccl_type_of(S, T0), _, fail), catch(ccl_resolve_type(T0, ptr(_, T)), _, fail) ), catch(ccl_resolve_type(T, R), _, fail), catch(ccl_members_of(R, Ms), _, fail), last(Ms, M), arg(2, M, F), !.

%% ... `a[i]', the place read or written, and `&a[i]', which may be one past the end; and `a + i' and `a - i'
san_index(A, I, V, T, LL) :- ( nb_current('$ir_in_addr', index(A, I)) -> Acc = no ; Acc = yes ), san_bounds(A, V, T, LL, Acc, no).
san_ptr_bounds(Op, A, _, _, LA, _, VB, TB, LB) :- LA == ptr, LB \== ptr, !, ( Op == '-' -> Neg = yes ; Neg = no ), san_bounds(A, VB, TB, LB, no, Neg).
san_ptr_bounds('+', _, VA, TA, LA, B, _, _, LB) :- LB == ptr, LA \== ptr, !, san_bounds(B, VA, TA, LA, no, no).
san_ptr_bounds(_, _, _, _, _, _, _, _, _).

%% ---- an object reached through an address (EmitTypeCheck): not null, aligned as its type asks and, where the code is optimized, large enough
san_access(P, T, K, A0) :- atom(P), \+ ir_volatile_q(T), \+ catch(ccl_resolve_type(T, fn(_, _, _)), _, fail), catch(( ccl_size_of(T, S), ir_type_ll_align(T, A1) ), _, fail), integer(A1), !, ( integer(A0) -> A = A0 ; A = A1 ), san_objsize(P, S, OC),
    ir_fresh(NC), ir_ins([NC, ' = icmp ne ptr ', P, ', null']), ir_op1(ptrtoint, ptr, P, i64, I), ( A =< 1 -> AC = true, Lg = 0 ; san_log2(A, 0, Lg), M is A - 1, ir_fresh(X), ir_ins([X, ' = and i64 ', I, ', ', M]), san_cmp(eq, X, 0, AC) ),
    san_check([null-NC, alignment-AC, 'object-size'-OC], type_mismatch, [type(T), i8(Lg), i8(K)], [I]).
san_access(_, _, _, _).
san_objsize(P, S, C) :- ( san_on('object-size'), integer(S), S > 0 -> ir_note_extern('llvm.objectsize.i64.p0', raw('declare i64 @llvm.objectsize.i64.p0(ptr, i1, i1, i1)')), ir_fresh(Z), ir_ins([Z, ' = call i64 @llvm.objectsize.i64.p0(ptr ', P, ', i1 false, i1 false, i1 false)']), san_cmp(uge, Z, S, C) ; C = true ).
%% ... a place read or written by its form, a name none
san_place(E, Slot, T, K) :- ( atom(Slot), E \= id(_), E \= arrow(this, _), E \= arrow(id(this), _), \+ catch(ccl_resolve_type(T, arr(_, _)), _, fail) -> san_known(E, A), san_access(Slot, T, K, A) ; true ).
%% ... a member's record
san_member(E, P, T) :- ( ( E = id(_) ; E = deref(this) ; E = deref(id(this)) ) -> true ; atom(P) -> san_known(E, A), san_access(P, T, 3, A) ; true ).
%% ... the alignment that is known of a place: its type's, or for a part of an object the object's, as the part's offset has it
san_known(member(E, F), A) :- catch(( ccl_type_of(E, T), ccl_offsetof(T, id(F), O) ), _, fail), !, san_known(E, A0), san_part(A0, T, O, A).
san_known(arrow(E, F), A) :- catch(( ccl_type_of(E, PT), ccl_resolve_type(PT, ptr(_, T)), ccl_offsetof(T, id(F), O) ), _, fail), !, san_part(none, T, O, A).
san_known(index(X, I), A) :- catch(( ccl_type_of(X, T), ccl_resolve_type(T, arr(_, E)), ccl_size_of(E, S) ), _, fail), !, san_known(X, A0), ( catch(ccl_const_eval(I, K), _, fail), integer(K) -> O is K * S ; O = S ), san_part(A0, T, O, A).
san_known(_, none).
san_part(A0, T, O, A) :- ( integer(A0) -> A1 = A0 ; catch(ir_type_ll_align(T, A1), _, fail) -> true ; A1 = 1 ), ( integer(O), integer(A1) -> ir_place_align(A1, O, A) ; A = none ).

%% ---- a floating value converted to an integer that does not hold it (EmitFloatConversionCheck)
san_float_int(V, FT, FL, T, TL) :- san_on('float-cast-overflow'), ir_bits(TL, N), !, ( memberchk(FL, [half, bfloat, float]) -> ir_op1(fpext, FL, V, double, W), WL = double ; W = V, WL = FL ),
    ( ir_signed(T) -> N1 is N - 1, Mx is 2.0 ** N1, Mn is -Mx ; Mn = 0.0, Mx is 2.0 ** N ), ( ( N =< 53 ; Mn =:= 0.0 ) -> B is Mn - 1.0, Op = ogt ; B = Mn, Op = oge ),
    ir_fp_const(B, WL, CB), ir_fp_const(Mx, WL, CX), ir_fresh(G), ir_ins([G, ' = fcmp ', Op, ' ', WL, ' ', W, ', ', CB]), ir_fresh(L), ir_ins([L, ' = fcmp olt ', WL, ' ', W, ', ', CX]), ir_fresh(C), ir_ins([C, ' = and i1 ', G, ', ', L]),
    san_value(V, FL, X), san_check(['float-cast-overflow'-C], float_cast_overflow, [type(FT), type(T)], [X]).
san_float_int(_, _, _, _, _).

%% ... whose place is the cast's parenthesis, or the first token of the value that is converted with no cast
san_conv_at(P) :- nb_current('$ir_xcols', on), !, ( nb_current('$ir_conv_site', site(_, _)) -> ( nb_current('$san_rpos', P0), P0 \== none -> P = P0 ; san_begin(P) ) ; nb_current('$ir_xnode', cast(x(L, C))) -> P = p(L, C) ; P = none ).
san_conv_at(none).
san_begin(P) :- ( nb_current('$ir_xlast', l(P0, B)) -> ( ( B = x(L, C) ; B = p(x(L, C)) ) -> P = p(L, C) ; P = P0 ) ; P = none ).
san_right :- ( nb_current('$ir_xcols', on) -> san_begin(P) ; P = none ), nb_setval('$san_rpos', P).

%% ---- a bool or an enumeration read (EmitScalarRangeCheck)
san_load(T, LL, V) :- ir_bits(LL, N), N > 1, san_range(T, N, K, Mx), san_on(K), !, ir_fresh(C), ir_ins([C, ' = icmp ule ', LL, ' ', V, ', ', Mx]), san_value(V, LL, W), san_check([K-C], load_invalid_value, [type(T)], [W]).
san_load(_, _, _).
san_range(T, _, bool, 1) :- ir_is_bool(T), !.
san_range(T, N, enum, Mx) :- ccl_lang(cpp), catch(ir_switch_enum(T, _, Ps), _, fail), \+ ( catch(ccl_resolve_type(T, base(_, [enum(_, Ms)])), _, fail), Ms = [enum_base(_)|_] ), findall(V, member(_-V, Ps), Vs), \+ ( member(V, Vs), ( \+ integer(V) ; V < 0 ) ), max_list([1|Vs], M), san_bits(M, 0, B), B < N, Mx is (1 << B) - 1.
san_bits(0, B, B) :- !.
san_bits(M, B0, B) :- M1 is M >> 1, B1 is B0 + 1, san_bits(M1, B1, B).

%% ---- the rest: a bound of a variable length array, a builtin that nothing defines for its value, what is not reached
san_vla(E, T, LL, V) :- san_on('vla-bound'), ir_signed(T), ir_bits(LL, _), !, nonvar(E), ir_fresh(C), ir_ins([C, ' = icmp sgt ', LL, ' ', V, ', 0']), san_value(V, LL, W), san_check(['vla-bound'-C], vla_bound_not_positive, [type(T)], [W]).
san_vla(_, _, _, _).
san_builtin(V, LL, K) :- san_on(builtin), !, ir_fresh(C), ir_ins([C, ' = icmp ne ', LL, ' ', V, ', 0']), san_check([builtin-C], invalid_builtin, [i8(K)], []).
san_builtin(_, _, _).
san_unreachable(K, H) :- san_on(K), !, ( san_fate(K, trap) -> san_trap_number(H, N), ir_note_extern('llvm.ubsantrap', raw('declare void @llvm.ubsantrap(i8 immarg)')), ir_ins(['call void @llvm.ubsantrap(i8 ', N, ') noreturn nounwind']), ir_end(['unreachable']) ; san_call(false, H, [], [], fatal) ).
san_unreachable(_, _).

%% ---- a function's own file, whose tokens give its columns (ir_xbegin/1): a header's of the program's own
san_source(N) :- nb_current('$ccl_debug_kind', columns), !, ( nb_current('$san_main', F0) -> true ; nb_current('$ccl_debug', file(F0)), nb_setval('$san_main', F0) ), ( catch('$ir_hfile'(N, P), _, fail), atom(P) -> F = P ; F = F0 ), nb_setval('$ccl_debug', file(F)).
san_source(_).
%% ---- a function: the checks that its no_sanitize leaves out; and the end of one that returns a value, C++'s, at its name
san_function(N, Ret) :- findall(K, ( ir_gattr_any(N, Ret, no_san(Ss)), member(S, Ss), san_kinds(S, Ks), member(K, Ks) ), Os), nb_setval('$san_off', Os), nb_setval('$san', on).
san_fall_off(N, L) :- nb_getval('$ir_line', L0), nb_setval('$san_line', L), ( nb_current('$ir_col', C0) -> true ; C0 = 1 ), san_shown_name(N, N1), ir_dbg_name_col(L, N1, C), nb_setval('$ir_col', C), san_unreachable(return, missing_return), nb_setval('$ir_col', C0), nb_setval('$san_line', none), nb_setval('$ir_line', L0), ir_end(['unreachable']).
%% ... the bounds of a declared array aligned with their tokens (ir_xvars/4), for their own columns
san_dims(arr(B, E), P0, P, F, F1) :- ir_xp(P0, '[', P1), ( ir_xa(B, P1, P2, N), ir_xp(P2, ']', P3) -> F = [B-N|F2] ; ir_xskip(P1, [']'], 200, P3), F = F2 ), !, san_dims(E, P3, P, F2, F1).
san_dims(_, P, P, F, F).

%% ---- an argument that the function's nonnull names, and the result of one that returns_nonnull marks
san_nn_call(F, As, G) :- ( nb_current('$san_nn', N0) -> true ; N0 = [] ), ( san_on('nonnull-attribute'), san_nn_args(F, As, N) -> true ; N = [] ), nb_setval('$san_nn', N), call(G), nb_setval('$san_nn', N0).
san_nn_args(F, As, N) :- F = id(Nm), atom(Nm), catch(ir_nn_callee(F, Q, Ps, _), _, fail), findall(a(A, I, L), ( nth1(I, As, A), san_nn_at(Nm, Q, Ps, I, L) ), N).
san_nn_at(N, Q, Ps, I, L) :- member(gattr(nnull(L0, Is)), Q), ( Is == [] -> ir_nn_ptr_param(Ps, I) ; memberchk(I, Is) ), !, ( san_from_lib(N) -> L = lib(N, L0) ; L = L0 ).
san_nn_at(_, _, Ps, I, L) :- nth1(I, Ps, P), arg(1, P, PT), nonvar(PT), ccl_gattr_of(PT, nnull(L, _)), !.
san_nn_at(_, Q, Ps, I, 0) :- member(gattr(nonnull(Is)), Q), ( Is == [] -> ir_nn_ptr_param(Ps, I) ; memberchk(I, Is) ), !.
san_nn_at(N, _, _, I, 0) :- ( atom_concat('__builtin_', N1, N) -> true ; N1 = N ), ( memberchk(N1, [memcpy, memmove, memcmp, strcpy, strncpy, strcat, strncat, strcmp, strncmp, stpcpy, strstr, strcspn, strspn, strpbrk]) -> memberchk(I, [1, 2]) ; memberchk(N1, [memset, memchr, strlen, strnlen, strchr, strrchr, strdup, strndup]), I =:= 1 ), \+ ( nb_current('$ir_unit_defs', Ds), memberchk(N, Ds) ).
san_from_lib(N) :- ( ck_library_fn(N) -> true ; ccl_lang(c), \+ ( nb_current('$ir_unit_defs', Ds), memberchk(N, Ds) ), \+ ( ccl_nm_get('$ir_seen_fns', N, Ss), Ss \== [] ), catch(ir_lib_known(N), _, fail) ).
san_nn_arg(A, V) :- ( nb_current('$san_nn', N), member(a(A0, I, L), N), A0 == A -> san_begin(P), san_last(P, san_nn_check(V, I, L)) ; true ).
san_nn_check(V, I, L) :- ir_fresh(C), ir_ins([C, ' = icmp ne ptr ', V, ', null']), san_attr_loc(L, nonnull, AL), san_check(['nonnull-attribute'-C], nonnull_arg, [AL, i32(I)], []).
san_attr_loc(L, W, loc(F, L1, C)) :- integer(L), L > 0, !, ( catch(ccl_line_plain(L, P, L1), _, fail) -> true ; L1 = L, san_file(P) ), ( ir_dbg_src_line(L, _) -> ir_dbg_name_col(L, W, C) ; C = 0 ), san_text(P, F).
san_attr_loc(lib(N, L), W, Loc) :- ( nb_current('$san_lib', Ls) -> true ; Ls = [] ), ( memberchk(N-Loc0, Ls) -> true ; san_lib_loc(N, L, W, Loc0), nb_setval('$san_lib', [N-Loc0|Ls]) ), !, Loc = Loc0.
san_attr_loc(_, _, loc(null, 0, 0)).
%% ... the C library's own: the word on its line of the header that declares the function
san_lib_loc(N, L, W, loc(F, L, C)) :- integer(L), nb_current('$dr_inc_chains', Cs), member(P-_, Cs), catch(dr_en_lib(P, N, _), _, fail), dr_file_lines(P, Ls), nth1(L, Ls, S), string_codes(S, Sc), atom_codes(A, Sc), member(X, ['__nonnull', W]), sub_atom(A, B, _, _, X), !, C is B + 1, san_text(P, F).
san_lib_loc(_, _, _, loc(null, 0, 0)).
san_returned(V, LL) :- LL == ptr, san_on('returns-nonnull-attribute'), nb_getval('$ir_fn', N), nb_getval('$ir_ret', R), ( catch(ir_nn_callee(id(N), Q, _, _), _, fail), member(gattr(rnnull(L)), Q) -> true ; ir_type_quals(R, Q1), is_list(Q1), member(gattr(rnnull(L)), Q1) ), !,
    ir_fresh(C), ir_ins([C, ' = icmp ne ptr ', V, ', null']), san_loc(P), san_glob([P], G), atomic_list_concat(['ptrtoint (ptr ', G, ' to i64)'], W), san_attr_loc(L, returns_nonnull, AL), san_check(['returns-nonnull-attribute'-C], nonnull_return, [only(AL)], [W]).
san_returned(_, _).

%% ---- a function called through a pointer of another type (-fsanitize=function): the hash of the type's Itanium name stands before each
%% function's code, after clang's mark, and the call compares it
san_fn_mark(Ret, Ps, V, T) :- ( san_on(function), \+ Ps = [param(_, this)|_], san_fn_hash(fn(Ret, Ps, V), H) -> atomic_list_concat([' !func_sanitize !{i32 -1056584962, i32 ', H, '}'], T) ; T = '' ).
san_fn_call(FV, Ret, Ps, V) :- san_on(function), atom(FV), \+ V = q(_, [noproto]), san_fn_hash(fn(Ret, Ps, V), H), !,
    ir_fresh(P), ir_ins([P, ' = getelementptr i8, ptr ', FV, ', i64 -8']), ir_fresh(S), ir_ins([S, ' = load i32, ptr ', P, ', align 4']), ir_fresh(C), ir_ins([C, ' = icmp eq i32 ', S, ', -1056584962']), ir_label(L1), ir_label(L2), ir_end(['br i1 ', C, ', label %', L1, ', label %', L2]), ir_block(L1),
    ir_fresh(P1), ir_ins([P1, ' = getelementptr i8, ptr ', FV, ', i64 -4']), ir_fresh(X), ir_ins([X, ' = load i32, ptr ', P1, ', align 4']), ir_fresh(D), ir_ins([D, ' = icmp eq i32 ', X, ', ', H]), ir_op1(ptrtoint, ptr, FV, i64, W), san_check([function-D], function_type_mismatch, [type(ptr([], fn(Ret, Ps, V)))], [W]), ir_end(['br label %', L2]), ir_block(L2).
san_fn_call(_, _, _, _).
san_fn_hash(T, H) :- ( ccl_lang(cpp) -> T1 = T ; ensure_loaded(library(ccl_cpp)), catch(ccl_ovl_ctype(T, T1), _, fail) ), catch(cpp_ita_type(T1, [], _, N0, _), _, fail), atom_concat('_ZTS', N0, N), ( nb_current('$san_hashes', Hs) -> true ; Hs = [] ),
    ( memberchk(N-H0, Hs) -> H = H0 ; atom_codes(N, Cs), length(Cs, K), K =< 240, xx_hash(Cs, K, u(_, Lo)), ( Lo >= 2147483648 -> H is Lo - 4294967296 ; H = Lo ), nb_setval('$san_hashes', [N-H|Hs]) ).

%% ---- XXH3 of 64 bits (the xxHash library's, seed 0) over a name of 240 bytes at the most; a word of 64 bits is u(High, Low), its halves
xx_hash(Cs, N, H) :- xx_secret(S), xx_hash_(N, Cs, S, H).
xx_hash_(0, _, S, H) :- !, xx_at(S, 56, A), xx_at(S, 64, B), xx_xor(A, B, C), xx_aval64(C, H).
xx_hash_(N, Cs, S, H) :- N =< 3, !, Cs = [A|_], I is N // 2, nth0(I, Cs, B), last(Cs, C), L is (A << 16) \/ (B << 24) \/ C \/ (N << 8), xx_at(S, 0, u(S1, S0)), F is S0 xor S1, K is L xor F, xx_aval64(u(0, K), H).
xx_hash_(N, Cs, S, H) :- N =< 8, !, xx_r32(Cs, I1), M is N - 4, xx_drop(M, Cs, D), xx_r32(D, I2), xx_at(S, 8, A), xx_at(S, 16, B), xx_xor(A, B, F), xx_xor(u(I1, I2), F, K), xx_rotl(K, 49, R1), xx_rotl(K, 24, R2), xx_xor(R1, R2, R), xx_xor(K, R, K1), xx_mx2(P), xx_mul(K1, P, K2), xx_shr(K2, 35, X0), xx_add(X0, u(0, N), X1), xx_xor(K2, X1, K3), xx_mul(K3, P, K4), xx_shr(K4, 28, X2), xx_xor(K4, X2, H).
xx_hash_(N, Cs, S, H) :- N =< 16, !, xx_at(Cs, 0, I0), M is N - 8, xx_at(Cs, M, I1), xx_at(S, 24, A), xx_at(S, 32, B), xx_xor(A, B, F1), xx_at(S, 40, C), xx_at(S, 48, D), xx_xor(C, D, F2), xx_xor(I0, F1, Lo), xx_xor(I1, F2, Hi), xx_swap(Lo, Sw), xx_fold(Lo, Hi, Fo), xx_add(u(0, N), Sw, A1), xx_add(A1, Hi, A2), xx_add(A2, Fo, A3), xx_aval(A3, H).
xx_hash_(N, Cs, S, H) :- N =< 128, !, xx_p1(P), xx_mul(u(0, N), P, A0), M16 is N - 16, findall(I-J, ( member(t(Mn, I, J0), [t(0, 0, 0), t(0, e(16), 16), t(32, 16, 32), t(32, e(32), 48), t(64, 32, 64), t(64, e(48), 80), t(96, 48, 96), t(96, e(64), 112)]), N > Mn, J = J0 ), Ps), M16 >= 0, xx_mixes(Ps, N, Cs, S, A0, A1), xx_aval(A1, H).
xx_hash_(N, Cs, S, H) :- xx_p1(P), xx_mul(u(0, N), P, A0), findall(I-I, ( between(0, 7, K), I is 16 * K ), Ps), xx_mixes(Ps, N, Cs, S, A0, A1), xx_aval(A1, A2), R is N // 16 - 1, findall(I-J, ( between(8, R, K), I is 16 * K, J is 16 * (K - 8) + 3 ), Qs), append(Qs, [e(16)-119], Qs1), xx_mixes(Qs1, N, Cs, S, A2, A3), xx_aval(A3, H).
xx_mixes([], _, _, _, A, A).
xx_mixes([I0-J|Ps], N, Cs, S, A0, A) :- ( I0 = e(K) -> I is N - K ; I = I0 ), xx_at(Cs, I, X0), I8 is I + 8, xx_at(Cs, I8, X1), xx_at(S, J, S0), J8 is J + 8, xx_at(S, J8, S1), xx_xor(X0, S0, L), xx_xor(X1, S1, R), xx_fold(L, R, F), xx_add(A0, F, A1), xx_mixes(Ps, N, Cs, S, A1, A).
xx_aval(H0, H) :- xx_shr(H0, 37, A), xx_xor(H0, A, H1), xx_mul(H1, u(0x16566791, 0x9E3779F9), H2), xx_shr(H2, 32, B), xx_xor(H2, B, H).
xx_aval64(H0, H) :- xx_shr(H0, 33, A), xx_xor(H0, A, H1), xx_mul(H1, u(0xC2B2AE3D, 0x27D4EB4F), H2), xx_shr(H2, 29, B), xx_xor(H2, B, H3), xx_mul(H3, u(0x165667B1, 0x9E3779F9), H4), xx_shr(H4, 32, C), xx_xor(H4, C, H).
xx_p1(u(0x9E3779B1, 0x85EBCA87)).
xx_mx2(u(0x9FB21C65, 0x1E98DF25)).
xx_drop(0, Cs, Cs) :- !.
xx_drop(N, [_|Cs], Ds) :- N1 is N - 1, xx_drop(N1, Cs, Ds).
xx_r32([A, B, C, D|_], V) :- V is A \/ (B << 8) \/ (C << 16) \/ (D << 24).
xx_at(Cs, I, u(H, L)) :- xx_drop(I, Cs, Ds), xx_r32(Ds, L), xx_drop(4, Ds, Es), xx_r32(Es, H).
xx_xor(u(A, B), u(C, D), u(E, F)) :- E is A xor C, F is B xor D.
xx_add(u(A, B), u(C, D), u(E, F)) :- L is B + D, F is L /\ 0xFFFFFFFF, E is (A + C + (L >> 32)) /\ 0xFFFFFFFF.
xx_shr(u(A, B), N, u(E, F)) :- ( N >= 32 -> E = 0, M is N - 32, F is A >> M ; M is 32 - N, E is A >> N, F is (B >> N) \/ ((A << M) /\ 0xFFFFFFFF) ).
xx_rotl(u(A, B), N, u(E, F)) :- ( N >= 32 -> X = B, Y = A, M is N - 32 ; X = A, Y = B, M = N ), R is 32 - M, E is ((X << M) /\ 0xFFFFFFFF) \/ (Y >> R), F is ((Y << M) /\ 0xFFFFFFFF) \/ (X >> R).
xx_swap(u(A, B), u(E, F)) :- xx_swap32(B, E), xx_swap32(A, F).
xx_swap32(X, Y) :- Y is ((X /\ 255) << 24) \/ (((X >> 8) /\ 255) << 16) \/ (((X >> 16) /\ 255) << 8) \/ (X >> 24).
%% ... a product of two halves, whole: no step passes 2^63
xx_mul32(A, B, u(H, L)) :- A1 is A >> 16, A0 is A /\ 65535, B1 is B >> 16, B0 is B /\ 65535, P is A0 * B0, Q is A0 * B1, R is A1 * B0, M is (P >> 16) + (Q /\ 65535) + (R /\ 65535), L is (P /\ 65535) \/ ((M /\ 65535) << 16), H is A1 * B1 + (Q >> 16) + (R >> 16) + (M >> 16).
xx_mul(u(A, B), u(C, D), u(H, L)) :- xx_mul32(B, D, u(H0, L)), xx_mul32(A, D, u(_, X)), xx_mul32(B, C, u(_, Y)), H is (H0 + X + Y) /\ 0xFFFFFFFF.
%% ... the product of two words, its high word upon its low one
xx_fold(u(A, B), u(C, D), u(H, L)) :- xx_mul32(B, D, u(P1, P0)), xx_mul32(B, C, u(Q1, Q0)), xx_mul32(A, D, u(R1, R0)), xx_mul32(A, C, u(S1, S0)), M is P1 + Q0 + R0, W1 is M /\ 0xFFFFFFFF, T is Q1 + R1 + S0 + (M >> 32), W2 is T /\ 0xFFFFFFFF, W3 is (S1 + (T >> 32)) /\ 0xFFFFFFFF, L is P0 xor W2, H is W1 xor W3.
xx_secret([0xb8,0xfe,0x6c,0x39,0x23,0xa4,0x4b,0xbe,0x7c,0x01,0x81,0x2c,0xf7,0x21,0xad,0x1c,0xde,0xd4,0x6d,0xe9,0x83,0x90,0x97,0xdb,0x72,0x40,0xa4,0xa4,0xb7,0xb3,0x67,0x1f,0xcb,0x79,0xe6,0x4e,0xcc,0xc0,0xe5,0x78,0x82,0x5a,0xd0,0x7d,0xcc,0xff,0x72,0x21,
    0xb8,0x08,0x46,0x74,0xf7,0x43,0x24,0x8e,0xe0,0x35,0x90,0xe6,0x81,0x3a,0x26,0x4c,0x3c,0x28,0x52,0xbb,0x91,0xc3,0x00,0xcb,0x88,0xd0,0x65,0x8b,0x53,0x2e,0xa3,0x71,0x64,0x48,0x97,0xa2,0x0d,0xf9,0x4e,0x38,0x19,0xef,0x46,0xa9,0xde,0xac,0xd8,0xa8,
    0xfa,0x76,0x3f,0xe3,0x9c,0x34,0x3f,0xf9,0xdc,0xbb,0xc7,0xc7,0x0b,0x4f,0x1d,0x8a,0x51,0xe0,0x4b,0xcd,0xb4,0x59,0x31,0xc8,0x9f,0x7e,0xc9,0xd9,0x78,0x73,0x64,0xea,0xc5,0xac,0x83,0x34,0xd3,0xeb,0xc3,0xc5,0x81,0xa0,0xff,0xfa,0x13,0x63,0xeb,0x17,0x0d,0xdd,0x51,0xb7,0xf0,0xda,0x49,0xd3,0x16,0x55,0x26,0x29,0xd4,0x68,0x9e,0x2b,0x16,0xbe,0x58,0x7d,0x47,0xa1,0xfc,0x8f,0xf8,0xb8,0xd1,0x7a,0xd0,0x31,0xce,0x45,0xcb,0x3a,0x8f,0x95,0x16,0x04,0x28,0xaf,0xd7,0xfb,0xca,0xbb,0x4b,0x40,0x7e]).

%% ... a function's name as the program writes it
san_shown_name(N, N1) :- ( ccl_lang(cpp), catch(ir_cpp_shown(N, cpp(_, N0)), _, fail), atom(N0) -> N1 = N0 ; ir_src_name(N, N1) ).
%% ---- C++: a reference bound to a place, a member function's object at its call and as the function begins
san_ref(E, P, T) :- ( E = id(_) -> true ; E = '$tmp'(_) -> true ; \+ atom(P) -> true ; ccl_unref(T, T1), san_known(E, A), san_access(P, T1, 2, A) ).
san_this_arg(A, V, PT) :- ( ( A = addr(id(_)) ; A = this ; A = id(this) ) -> true ; catch(ccl_resolve_type(PT, ptr(_, T0)), _, fail), atom(V) -> ( T0 = base(_, S) -> T = base([], S) ; T = T0 ), san_access(V, T, 4, none) ; true ).
san_this(N, L, T, Stores) :- ( Stores = [_|_], ir_local_loc(this, loc(A, _)), atom(A), catch(ccl_resolve_type(T, ptr(_, C)), _, fail), catch(ccl_size_of(C, _), _, fail)
    ->  nb_getval('$ir_line', L0), nb_setval('$san_line', L), ( nb_current('$ir_col', C0) -> true ; C0 = 1 ), san_shown_name(N, N1), ir_dbg_name_col(L, N1, Cl), nb_setval('$ir_col', Cl), ( nb_current('$san_al', Al) -> true ; Al = yes ), nb_setval('$san_al', yes),
        ir_fresh(V), ir_ins([V, ' = load ptr, ptr ', A]), san_this_check(V, T, C), nb_setval('$san_al', Al), nb_setval('$ir_col', C0), nb_setval('$san_line', none), nb_setval('$ir_line', L0) ; true ).
san_this_check(V, T, C) :- ir_type_ll_align(C, Al), ir_fresh(NC), ir_ins([NC, ' = icmp ne ptr ', V, ', null']), ir_op1(ptrtoint, ptr, V, i64, I), ( Al =< 1 -> AC = true, Lg = 0 ; san_log2(Al, 0, Lg), M is Al - 1, ir_fresh(X), ir_ins([X, ' = and i64 ', I, ', ', M]), san_cmp(eq, X, 0, AC) ), san_check([null-NC, alignment-AC], type_mismatch, [type(T), i8(Lg), i8(4)], [I]).
