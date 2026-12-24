%% library(ccl_wextra) -- the warnings that clang keeps off until a flag asks for them (1.6.214), C's
%%
%%   wx_on(+Group)              a flag of the command turns the group on: -Wall, -Wextra, -Wunused, -WGROUP or -Weverything, the last
%%                              flag that covers it deciding (dr_wact/3 over an ignored start, clang's DefaultIgnore)
%%   wx_block(+Items)           at the end of a block that the lowering walked: its variables that nothing names, or that only
%%                              assignments thrown away name, and the function's labels at its outermost block
%%   wx_params(+Ps, +Body)      at a function's end: its parameters that the body does not name
%%   wx_unit(+Items)            at the unit's end: its static functions and variables that nothing uses, and the blocks' typedefs
%%   wx_sign_cmp(+Op, +A, +TA, +B, +TB)   a comparison of integers of different signs
%%
%% THE RULES ARE CLANG'S SEMA'S (ActOnPopScope, ShouldDiagnoseUnusedDecl, DiagnoseUnusedButSetDecl, DiagnoseUnusedParameters,
%% ActOnEndOfTranslationUnit and AnalyzeComparison), in its order: a scope's words by their lines where the scope ends. A
%% declaration whose lines hold the attribute `unused', `maybe_unused' or `used' says none ('$ccl_unused_at', wx_note_attrs/1, off
%% the run's tokens, so that a macro's attribute counts); two declarations on one line share it, which says less, never more.
%% C++ says none of these yet. The driver loads this file where a flag turns one of the groups on (dr_wextra/0).

wx_on(G) :- nb_current('$dr_wacts', As), As \== [], ( nb_current('$wx_memo', Ms) -> true ; Ms = [] ),
    ( memberchk(G-R, Ms) -> true ; foldl(dr_wact(G), As, s(ignored, false, false), s(Sv, _, _)), ( Sv == ignored -> R = no ; R = yes ), nb_setval('$wx_memo', [G-R|Ms]) ), R == yes.
wx_groups(['missing-field-initializers', 'missing-braces', 'self-assign', 'char-subscripts', 'unused-variable', 'unused-but-set-variable', 'unused-parameter', 'unused-but-set-parameter', 'unused-function', 'unused-label', 'unused-local-typedef', 'sign-compare', 'unused-but-set-global', 'unneeded-internal-declaration', 'unused-const-variable']).
%% ---- the attributes' lines of the program's text
wx_note_attrs(Ts) :- ( nb_current('$ccl_file', F) -> true ; F = none ), ( nb_current('$ccl_unused_at', U0) -> true ; U0 = [] ), wx_attr_lines(Ts, F, U0, U), nb_setval('$ccl_unused_at', U).
wx_attr_lines([], _, U, U).
wx_attr_lines([tok(id, A, _), tok(p, '(', _)|Ts], F, U0, U) :- memberchk(A, ['__attribute__', '__attribute']), !, wx_attr_in(Ts, 1, '(', ')', F, U0, U1, R), wx_attr_lines(R, F, U1, U).
wx_attr_lines([tok(p, '[', _), tok(p, '[', _)|Ts], F, U0, U) :- !, wx_attr_in(Ts, 2, '[', ']', F, U0, U1, R), wx_attr_lines(R, F, U1, U).
wx_attr_lines([T|Ts], F, U0, U) :- ( T = tok(pragma, own(E, P), _) -> ccl_stream_toks(E, _, Es), wx_attr_lines(Es, P, U0, U1) ; U1 = U0 ), wx_attr_lines(Ts, F, U1, U).
wx_attr_in([], _, _, _, _, U, U, []).
wx_attr_in([tok(K, W, L)|Ts], D, O, C, F, U0, U, R) :- ( K == p, W == O -> D1 is D + 1 ; K == p, W == C -> D1 is D - 1 ; D1 = D ),
    ( K == id, memberchk(W, [unused, '__unused__', maybe_unused, '__maybe_unused__', used, '__used__', cleanup, '__cleanup__', constructor, '__constructor__', destructor, '__destructor__']) -> U1 = [F-L|U0] ; U1 = U0 ), ( D1 =:= 0 -> U = U1, R = Ts ; wx_attr_in(Ts, D1, O, C, F, U1, U, R) ).
wx_attr_at(L, L1) :- nb_current('$ccl_unused_at', U), U \== [], member(_-A, U), A >= L, A =< L1, !.
%% ---- a name's own line: the first token of it from its declaration's line on
wx_line(L, N, L1) :- wx_toks(Ts), member(tok(id, N, L0), Ts), integer(L0), L0 >= L, !, L1 = L0.
wx_line(L, _, L).
wx_toks(Ts) :- nb_current('$ccl_src_file', F), ( nb_current('$ir_fn', D), D \== file, catch('$ir_hfile'(D, P), _, fail), atom(P) -> Q = P ; Q = F ),
    ( nb_current('$wx_toks', t(Q, Ts0)) -> Ts = Ts0 ; catch(dr_file_tokens(Q, Ts0), _, Ts0 = []), findall(tok(id, N, L), member(tok(id, N, L), Ts0), Ts), nb_setval('$wx_toks', t(Q, Ts)) ).
wx_say(L, G, Parts) :- atomic_list_concat(Parts, W), atomic_list_concat([' [-W', G, ']'], Fl), ( nb_current('$ir_fn', file), nb_current('$ir_gline', G0) -> nb_setval('$ir_gline', L), ir_warn(say(W, Fl, [])), nb_setval('$ir_gline', G0) ; ir_warn_at(L, say(W, Fl, [])) ).
%% ---- the references of a name in a stretch of the tree: how many, and how many of them an assignment thrown away makes; the stretch
%% ends for it where a declaration of the name hides it
wx_refs(N, T, R, A) :- wx_r(T, N, 0, R, 0, A).
wx_r(T, _, R, R, A, A) :- var(T), !.
wx_r(id(M), N, R0, R, A, A) :- !, ( M == N -> R is R0 + 1 ; R = R0 ).
wx_r(T, _, R, R, A, A) :- atomic(T), !.
wx_r(block(Is), N, R0, R, A0, A) :- !, wx_items(Is, N, R0, R, A0, A).
wx_r(expr(_, E), N, R0, R, A0, A) :- !, wx_discard(E, N, R0, R, A0, A).
wx_r(for(_, I, C, S, B), N, R0, R, A0, A) :- !,
    (   I = decl(BT, Vs) -> wx_r(BT, N, R0, R1, A0, A1), wx_vars(Vs, N, R1, R2, A1, A2, Hid) ; I = expr(_, IE) -> wx_discard(IE, N, R0, R2, A0, A2), Hid = no ; compound(I), wx_exprish(I) -> wx_discard(I, N, R0, R2, A0, A2), Hid = no ; wx_items([I], N, R0, R2, A0, A2), Hid = no ),
    ( Hid == yes -> R = R2, A = A2 ; wx_r(C, N, R2, R3, A2, A3), wx_discard(S, N, R3, R4, A3, A4), wx_r(B, N, R4, R, A4, A) ).
wx_r(comma(X, Y), N, R0, R, A0, A) :- !, wx_discard(X, N, R0, R1, A0, A1), wx_r(Y, N, R1, R, A1, A).
wx_r(T, N, R0, R, A0, A) :- is_list(T), !, wx_l(T, N, R0, R, A0, A).
wx_r(T, N, R0, R, A0, A) :- T =.. [_|Xs], wx_l(Xs, N, R0, R, A0, A).
wx_l([], _, R, R, A, A).
wx_l([X|Xs], N, R0, R, A0, A) :- wx_r(X, N, R0, R1, A0, A1), wx_l(Xs, N, R1, R, A1, A).
wx_exprish(E) :- functor(E, F, _), memberchk(F, [assign, comma, postinc, postdec, preinc, predec, call, id, bin, cond, cast]).
%% ... an expression whose value is thrown away: an assignment to the name, `x = v', `x += v' and `x++', takes its reference back, but a
%% compound one and a step of a volatile object
wx_discard(assign(Op, id(M), V), N, R0, R, A0, A) :- M == N, !, R1 is R0 + 1, ( Op \== '=', nb_current('$wx_volatile', yes) -> A1 = A0 ; A1 is A0 + 1 ), wx_r(V, N, R1, R, A1, A).
wx_discard(S, N, R0, R, A0, A) :- compound(S), S =.. [F, id(M)], M == N, memberchk(F, [postinc, postdec, preinc, predec]), !, R is R0 + 1, ( nb_current('$wx_volatile', yes) -> A = A0 ; A is A0 + 1 ).
wx_discard(E, N, R0, R, A0, A) :- wx_r(E, N, R0, R, A0, A).
%% ... a block's items up to a declaration that hides the name
wx_items([], _, R, R, A, A).
wx_items([I|Is], N, R0, R, A0, A) :-
    (   I = declaration(_, _, B, Vs) -> wx_r(B, N, R0, R1, A0, A1), wx_vars(Vs, N, R1, R2, A1, A2, Hid), ( Hid == yes -> R = R2, A = A2 ; wx_items(Is, N, R2, R, A2, A) )
    ;   I = typedef(_, Vs) -> wx_vars(Vs, N, R0, R2, A0, A2, Hid), ( Hid == yes -> R = R2, A = A2 ; wx_items(Is, N, R2, R, A2, A) )
    ;   wx_r(I, N, R0, R1, A0, A1), wx_items(Is, N, R1, R, A1, A) ).
wx_vars([], _, R, R, A, A, no).
wx_vars([V|Vs], N, R0, R, A0, A, Hid) :- ( compound(V), arg(1, V, M), M == N -> Hid = yes, R = R0, A = A0 ; compound(V), V =.. [_, _|Xs] -> wx_l(Xs, N, R0, R1, A0, A1), wx_vars(Vs, N, R1, R, A1, A, Hid) ; wx_vars(Vs, N, R0, R, A0, A, Hid) ).
%% ---- a block's end
wx_block(Is) :- \+ nb_current('$ir_quiet', yes), !, findall(L-W, wx_block_word(Is, L, W), Ws0), ( nb_current('$wx_outer', o(Is0, Ps, Body)), Is0 == Is -> nb_setval('$wx_outer', none), findall(L-W, wx_fn_word(Ps, Body, L, W), Ws1), append(Ws1, Ws0, Ws2) ; Ws2 = Ws0 ),
    keysort(Ws2, Ws), wx_say_all(Ws).
wx_block(_).
wx_say_all([]).
wx_say_all([L-w(G, Ps)|Ws]) :- wx_say(L, G, Ps), wx_say_all(Ws).
wx_block_word(Is, L, W) :- append(_, [declaration(DL, Sto, _, Vs)|Rest], Is), Sto \== extern, append(_, [var(N, T, I)|Vs1], Vs), wx_var_word(DL, N, T, [declaration(DL, none, base([], []), [var('$own', none, I)|Vs1])|Rest], L, W).
%% ... a for's own variables, at its end
wx_for(decl(_, Vs), L, Rest) :- !, findall(L1-W, ( append(_, [var(N, T, I)|Vs1], Vs), wx_var_word(L, N, T, [for(L, decl(base([], []), [var('$own', none, I)|Vs1]), none, none, block([]))|Rest], L1, W) ), Ws0), keysort(Ws0, Ws), wx_say_all(Ws).
wx_for(_, _, _).
wx_var_word(DL, N, T, Region, L, w(G, Ws)) :- atom(N), \+ sub_atom(N, 0, 1, _, '$'), \+ catch(ccl_resolve_type(T, fn(_, _, _)), _, fail), \+ ck_sub_term(cleanup(_), T),
    ( ck_sub_term(volatile, T) -> nb_setval('$wx_volatile', yes) ; nb_setval('$wx_volatile', no) ), wx_items(Region, N, 0, R, 0, A), nb_setval('$wx_volatile', no),
    (   R =:= 0 -> G = 'unused-variable', wx_on(G), wx_line(DL, N, L), Ws = ['unused variable \'', N, '\'']
    ;   R =:= A -> G = 'unused-but-set-variable', wx_on(G), wx_line(DL, N, L), Ws = ['variable \'', N, '\' set but not used'] ), \+ wx_attr_at(DL, L).
%% ... the words of the function's own scope: a label that no goto and no `&&' names, and a parameter that is only assigned
wx_fn_word(_, Body, L, w('unused-label', ['unused label \'', N, '\''])) :- wx_on('unused-label'), ck_sub_term(label(L, N, _), Body), atom(N), \+ ( ck_sub_term(G, Body), compound(G), functor(G, F, Ar), memberchk(F, [goto, label_addr, asm_goto, asm]), arg(Ar, G, X), ck_sub_term(N, X) ), \+ wx_attr_at(L, L).
wx_fn_word(Ps, Body, L, w('unused-but-set-parameter', ['parameter \'', N, '\' set but not used'])) :- wx_on('unused-but-set-parameter'), wx_param(Ps, N, _), wx_refs(N, Body, R, A), R > 0, R =:= A, nb_getval('$ir_fn_line', FL), wx_line(FL, N, L), \+ wx_attr_at(FL, L).
wx_param(Ps, N, T) :- member(P, Ps), ( P = param(T, N) ; P = param(T, N, _) ), atom(N), N \== anon, N \== none, \+ sub_atom(N, 0, 1, _, '$').
%% ---- a function's end
wx_params(Ps, Body) :- ( wx_on('unused-parameter'), \+ nb_current('$ir_quiet', yes) -> nb_getval('$ir_fn_line', FL), forall(( wx_param(Ps, N, _), wx_refs(N, Body, 0, _), \+ ( member(P, Ps), ( P = param(PT, _) ; P = param(PT, _, _) ), ck_sub_term(id(N), PT) ) ), ( wx_line(FL, N, L), ( wx_attr_at(FL, L) -> true ; wx_say(L, 'unused-parameter', ['unused parameter \'', N, '\'']) ) )) ; true ).
%% ---- the unit's end: what is static and nobody names, a function's own body and an operand that is not evaluated apart; the variables; the
%% blocks' typedefs
wx_unit(Is) :- nb_current('$ir_quiet', yes), !, Is = Is.
wx_unit(Is) :- nb_setval('$ir_fn', file), findall(X, wx_unit_word(Is, X), Ws0), wx_unit_once(Ws0, [], Ws), forall(member(w(_, L, G, Ps), Ws), wx_say(L, G, Ps)),
    ( wx_on('unused-local-typedef') -> forall(( member(function(_, _, _, _, _, _, B), Is), B \== none, wx_typedef_word(B, L, N) ), wx_say(L, 'unused-local-typedef', ['unused typedef \'', N, '\''])) ; true ).
wx_unit_once([], _, []).
wx_unit_once([W|Ws], Seen, Out) :- W = w(N, _, _, _), ( memberchk(N, Seen) -> Out = Out1 ; Out = [W|Out1] ), wx_unit_once(Ws, [N|Seen], Out1).
wx_unit_word(Is, w(N, L, G, Ws)) :- member(I, Is),
    (   ( I = function(_, static, _, N, _, _, _) ; I = declaration(_, static, _, Vs), member(var(N, T0, _), Vs), catch(ccl_resolve_type(T0, fn(_, _, _)), _, fail) ), atom(N), \+ sub_atom(N, 0, 1, _, '$'),
        ( member(function(DL, _, _, N, _, _, B), Is), B \== none -> Def = yes ; I =.. [_, DL|_], Def = no ), wx_line(DL, N, L), \+ wx_attr_any(Is, N),
        wx_uses(Is, N, U, All), U =:= 0, ( All =:= 0 -> G = 'unused-function', Ws = ['unused function \'', N, '\''] ; Def == yes, G = 'unneeded-internal-declaration', Ws = ['function \'', N, '\' is not needed and will not be emitted'] ), wx_on(G)
    ;   I = declaration(DL, static, _, Vs), member(var(N, T, _), Vs), atom(N), \+ sub_atom(N, 0, 1, _, '$'), \+ catch(ccl_resolve_type(T, fn(_, _, _)), _, fail), wx_line(DL, N, L), \+ wx_attr_at(DL, L), wx_unit_refs(Is, N, R, A),
        (   R =:= 0 -> ( wx_const(T) -> G = 'unused-const-variable' ; G = 'unused-variable' ), Ws = ['unused variable \'', N, '\'']
        ;   R =:= A, G = 'unused-but-set-global', \+ ck_sub_term(volatile, T), Ws = ['variable \'', N, '\' set but not used'] ), wx_on(G) ).
wx_attr_any(Is, N) :- member(I, Is), ( I = function(L, _, _, N, _, _, _) ; I = declaration(L, _, _, Vs), member(var(N, _, _), Vs) ), wx_line(L, N, L1), wx_attr_at(L, L1), !.
wx_const(T) :- catch(ccl_resolve_type(T, R), _, fail), ( R = base(Q, _) ; R = ptr(Q, _) ; R = arr(_, E), wx_const(E), Q = [const] ), is_list(Q), memberchk(const, Q), !.
wx_unit_refs(Is, N, R, A) :- findall(R0-A0, ( member(I, Is), ( I = function(_, _, _, _, Ps, _, B) -> \+ ( B \== none, wx_param(Ps, N, _) ), wx_refs(N, f(Ps, B), R0, A0) ; I = declaration(_, _, _, Vs), member(var(_, T, V), Vs), wx_refs(N, v(T, V), R0, A0) ) ), Rs), wx_sum(Rs, 0, R, 0, A).
wx_sum([], R, R, A, A).
wx_sum([R1-A1|Xs], R0, R, A0, A) :- R2 is R0 + R1, A2 is A0 + A1, wx_sum(Xs, R2, R, A2, A).
%% ... a function's uses outside its own body, where it is evaluated, and all that name it
wx_uses(Is, N, U, All) :- findall(R-S, ( member(I, Is), ( I = function(_, _, _, F, Ps, _, B) -> B \== none, \+ wx_param(Ps, N, _), wx_refs(N, B, R, _), R > 0, ( F == N -> S = 0 ; wx_evaluated(N, B, S) ) ; I = declaration(_, _, _, Vs), member(var(_, _, V), Vs), wx_refs(N, V, R, _), R > 0, S = R ) ), Rs), wx_sum(Rs, 0, All, 0, U).
wx_evaluated(N, B, S) :- findall(1, ( ck_sub_term(X, B), compound(X), functor(X, F, _), memberchk(F, [sizeof, sizeof_expr, alignof, typeof, generic]), wx_refs(N, X, R, _), R > 0 ), Us), length(Us, K), wx_refs(N, B, R0, _), ( R0 > K -> S = 1 ; S = 0 ).
wx_typedef_word(B, L, N) :- ck_sub_term(block(Is), B), append(_, [typedef(DL, Vs)|Rest], Is), member(var(N, _, _), Vs), atom(N), \+ ck_sub_term(typedef(N), Rest), wx_line(DL, N, L), \+ wx_attr_at(DL, L).
%% ---- A COMPARISON OF INTEGERS OF DIFFERENT SIGNS (clang's AnalyzeComparison): the type that the comparison is made in is unsigned, one
%% operand alone is a constant or none, and the operand of a signed type may be negative by its range (GetExprRange, approximate); under
%% `==' and `!=' none where the unsigned operand is narrower than the comparison
wx_sign_cmp(Op, A, TA, B, TB) :- wx_on('sign-compare'), memberchk(Op, ['==', '!=', '<', '>', '<=', '>=']), wx_int(A, TA, SA, WA), wx_int(B, TB, SB, WB), SA \== SB,
    \+ ( wx_const_val(A, _), wx_const_val(B, _) ), ( SA == s -> S = A, WS = WA, WU = WB, U = B ; S = B, WS = WB, WU = WA, U = A ), W is max(WS, 32), WU >= W,   % the usual conversions end at the unsigned type
    wx_range(S, r(_, neg)), ( memberchk(Op, ['==', '!=']) -> wx_range(U, r(UW, _)), UW >= WU ; \+ wx_decided(Op, A, S, U, W) ),
    wx_type_text(A, TA, TxA), wx_type_text(B, TB, TxB), atomic_list_concat(['comparison of integers of different signs: \'', TxA, '\' and \'', TxB, '\''], M), ir_warn(held(M, ' [-Wsign-compare]')).
%% ... a constant that decides an ordered comparison with every value of the other side, `-1 < u': clang's other rule, off by default
wx_decided(Op0, A, S, U, W) :- wx_const_val(S, V), C is V mod (1 << W), wx_range(U, r(UW, _)), Max is (1 << UW) - 1, ( A == S -> Op = Op0 ; memberchk(Op0-Op, ['<'-'>', '>'-'<', '<='-'>=', '>='-'<=']) ),
    ( Op == '<' -> ( C >= Max ; C < 0 ) ; Op == '>' -> ( C =:= 0 ; C > Max ) ; Op == '<=' -> ( C =:= 0 ; C > Max ) ; ( C >= Max ; C < 0 ) ), !.
%% ... a type's words: sizeof's, _Alignof's and a library builtin's size_t is clang's own `__size_t'
wx_type_text(E, T, Tx) :- ir_src_aka(E, T, Tx0), ( sub_atom(Tx0, 0, 6, _, size_t), wx_sizeish(E) -> atom_concat('__', Tx0, Tx1), Tx = Tx1 ; Tx0 == 'unsigned long', wx_sizeish(E) -> Tx = '__size_t\' (aka \'unsigned long' ; Tx = Tx0 ).
wx_sizeish(E) :- compound(E), functor(E, F, _), ( memberchk(F, [sizeof, sizeof_type, alignof, alignof_type]) -> true ; E = call(id(N), _), atom(N), catch(dr_lib_fn(N, _, _), _, fail) -> true ; ( E = bin(_, A, B) ; E = cond(_, A, B) ), ( wx_sizeish(A) ; wx_sizeish(B) ), \+ ( member(X, [A, B]), \+ wx_sizeish(X), ir_src_aka(X, none, T), sub_atom(T, 0, 6, _, size_t) ) ), !.
wx_int(E, _, S, W) :- wx_bitfield(E, BW, BS), BW < 32, !, W = 32, ( BS == u, BW =:= 32 -> S = u ; S = s ).   % promoted to an int
wx_int(E, T0, S, W) :- ( catch(ccl_type_of(E, T1), _, fail), T1 \== unknown -> true ; T1 = T0 ), ccl_unref(T1, T), ccl_resolve_type(T, R), ccl_is_integer(R), R = base(_, Ss), \+ memberchk('_Bool', Ss), \+ memberchk(bool, Ss), ccl_size_of(R, Z), W is Z * 8, ( ir_signed(R) -> S = s ; S = u ).
wx_const_val(E, V) :- catch(ccl_const_eval(E, V), _, fail), integer(V).
wx_range(E, R) :- ( wx_const_val(E, V) -> wx_bits(V, R) ; wx_range_(E, R0) -> R = R0 ; wx_type_range(E, R) ).
wx_bits(V, r(W, K)) :- ( V >= 0 -> K = nn, X = V ; K = neg, X is -V - 1 ), wx_width(X, 0, W0), ( K == neg -> W is W0 + 1 ; W = W0 ).
wx_width(0, W, W) :- !.
wx_width(X, W0, W) :- X1 is X >> 1, W1 is W0 + 1, wx_width(X1, W1, W).
wx_bitfield(E, W, S) :- ( E = member(X, N) -> true ; E = arrow(X, N) ), catch(( ccl_type_of(X, T0), ccl_unref(T0, T1), ccl_resolve_type(T1, T2) ), _, fail), ( T2 = ptr(_, T3) -> ccl_resolve_type(T3, T4) ; T4 = T2 ),
    T4 = base(_, [R]), compound(R), arg(2, R, Ms), is_list(Ms), member(member(MT, N, WE), Ms), WE \== none, !, ccl_const_eval(WE, W), integer(W), ccl_resolve_type(MT, MR), ( ir_signed(MR) -> S = s ; S = u ).
wx_type_range(E, r(W, K)) :- ( wx_bitfield(E, BW, BS) -> W = BW, ( BS == s -> K = neg ; K = nn ) ; wx_int(E, none, S, W0) -> ( S == s -> K = neg, W = W0 ; K = nn, W = W0 ) ; W = 1, K = nn ).
wx_range_(E, r(W, K)) :- E = cast(T, X), wx_int(E, T, S, W1), wx_range(X, r(W0, K0)), ( W0 < W1 -> W = W0, K = K0 ; W = W1, ( S == u -> K = nn ; K = neg ) ).
wx_range_(cond(_, A, B), R) :- wx_range(A, RA), wx_range(B, RB), wx_join(RA, RB, R).
wx_range_(not(_), r(1, nn)).
wx_range_(comma(_, B), R) :- wx_range(B, R).
wx_range_(assign('=', _, B), R) :- wx_range(B, R).
wx_range_(bin(Op, _, _), r(1, nn)) :- memberchk(Op, ['==', '!=', '<', '>', '<=', '>=', '&&', '||']).
wx_range_(bin('&', A, B), r(W, K)) :- wx_range(A, r(WA, KA)), wx_range(B, r(WB, KB)), ( KA == nn, KB == nn -> K = nn, W is min(WA, WB) ; KA == nn -> K = nn, W = WA ; KB == nn -> K = nn, W = WB ; K = neg, W is max(WA, WB) ).
wx_range_(bin(Op, A, B), R) :- memberchk(Op, ['|', '^']), wx_range(A, RA), wx_range(B, RB), wx_join(RA, RB, R).
wx_range_(bin('<<', A, _), r(W, nn)) :- A == int(1), wx_int(A, none, _, W).
wx_range_(bin('>>', A, _), R) :- wx_range(A, R).
wx_range_(bin(Op, A, B), r(W, nn)) :- memberchk(Op, ['+', '*']), wx_range(A, r(WA, nn)), wx_range(B, r(WB, nn)), ( Op == '+' -> W is max(WA, WB) + 1 ; W is WA + WB ).
wx_range_(bin('/', A, B), r(W, nn)) :- wx_range(A, r(W, nn)), wx_range(B, r(_, nn)).
wx_range_(bin('%', A, B), r(W, K)) :- wx_range(A, r(WA, K)), wx_range(B, r(WB, _)), W is min(WA, WB).
wx_range_(paren(A), R) :- wx_range(A, R).
wx_join(r(WA, KA), r(WB, KB), r(W, K)) :- W is max(WA, WB), ( KA == nn, KB == nn -> K = nn ; K = neg ).
%% ---- AN ASSIGNMENT OF A NAME TO ITSELF (clang's DiagnoseSelfAssignment), `x = x', but of a volatile object, and AN INDEX OF
%% THE TYPE char (CreateBuiltinArraySubscriptExpr), but a constant that is not negative
wx_assign(N) :- wx_on('self-assign'), ccl_type_of(id(N), T), \+ ck_sub_term(volatile, T), !, ir_src_aka(id(N), T, S), atomic_list_concat(['explicitly assigning value of variable of type \'', S, '\' to itself'], W), ir_warn(say(W, ' [-Wself-assign]', [])).
wx_index(A, B) :- wx_on('char-subscripts'), member(I, [A, B]), ccl_type_of(I, T0), ccl_unref(T0, T1), ccl_resolve_type(T1, base(_, [char])), \+ ( wx_const_val(I, V), V >= 0 ), ir_warn(say('array subscript is of type \'char\'', ' [-Wchar-subscripts]', [])).
%% ---- AN INITIALIZER'S LISTS (clang's InitListChecker): a struct's list that ends before its members do is `missing field 'y' initializer', the
%% first of them, at its closing brace -- none for `{0}' and `{}', for a list with a designator, for a union, an unnamed bit-field and an
%% array of no bound --, and a subobject whose own list the program does not write `suggest braces around initialization of subobject' at
%% its first item, but in `{0}' and where a struct's one member is that subobject. The tree's lists have no lines: they are walked beside
%% the file's tokens, and a list whose braces a macro writes says nothing
wx_decl(DL, Vs) :- ( wx_on('missing-field-initializers') ; wx_on('missing-braces') ), !, forall(( member(var(N, T, I), Vs), I = init(Is), Is \== [] ), ( wx_decl_toks(DL, N, Run) -> wx_list(T, Is, Run) ; true )).
wx_decl(_, _).
wx_decl_toks(DL, N, Run) :- nb_current('$ccl_src_file', F), ( nb_current('$ir_fn', D), D \== file, catch('$ir_hfile'(D, P), _, fail), atom(P) -> true ; P = F ), catch(dr_file_tokens(P, Ts), _, fail),
    append(_, [tok(id, N, L)|R], Ts), integer(L), L >= DL, !, append(_, [tok(p, '=', _)|R1], R), !, R1 = [tok(p, '{', _)|_], Run = R1.
%% ... an own list: its items beside theirs, its closing brace's line, whether it is `{0}'
wx_list(T, Is, [tok(p, '{', _)|After]) :- dr_ex_items(After, 0, [], [], Its), length(Is, K), length(Its, K), wx_close(After, 0, CL), wx_pairs(Is, Its, Ps), ( Is = [item([], int(0))] -> Z = yes ; Z = no ), wx_fill(T, Ps, _, c(CL, Z), own), !.
wx_list(_, _, _).
wx_close([tok(p, '}', L)|_], 0, L) :- !.
wx_close([T|Ts], D, L) :- dr_tok_depth(T, D, D1), wx_close(Ts, D1, L).
wx_pairs([], [], []).
wx_pairs([I|Is], [T|Ts], [I-T|Ps]) :- wx_pairs(Is, Ts, Ps).
%% ... an object's subobjects out of the items: the array's elements up to its bound, the struct's members, the union's first
wx_fill(T, Ps0, Ps, C, How) :- ccl_resolve_type(T, R),
    (   R = arr(N0, E) -> ( N0 \== none, catch(ccl_const_eval(N0, N), _, fail), integer(N) -> true ; N = -1 ), wx_elems(N, E, Ps0, Ps, C)
    ;   wx_members(R, K, Ms), ( K == union -> ( Ms = [M|_] -> Ms1 = [M] ; Ms1 = [] ) ; Ms1 = Ms ), ( Ms = [_] -> One = yes ; One = no ), wx_fields(Ms1, One, K, Ps0, Ps, C, How) ).
wx_members(R, K, Ms) :- R = base(_, [S]), compound(S), S =.. [K, _, Ms0], memberchk(K, [struct, union]), is_list(Ms0), findall(m(N, MT), ( member(member(MT, N, W), Ms0), \+ ( W \== none, N == anon ) ), Ms).
wx_elems(_, _, [], [], _) :- !.
wx_elems(0, _, Ps, Ps, _) :- !.
wx_elems(N, E, [item(Ds, V)-Tk|Ps0], Ps, C) :- ( Ds = [] -> wx_sub(E, no, [item(Ds, V)-Tk|Ps0], Ps1, C) ; Ds = [index(_)] -> wx_sub(E, no, [item([], V)-Tk|Ps0], Ps1, C) ; Ps1 = Ps0 ), N1 is N - 1, wx_elems(N1, E, Ps1, Ps, C).
wx_fields(Ms, _, K, [], [], c(CL, Z), _) :- !, ( K == struct, Z == no, member(m(N, T), Ms), \+ ( catch(ccl_resolve_type(T, arr(none, _)), _, fail) ) -> ( atom(N), N \== anon, wx_on('missing-field-initializers') -> wx_say(CL, 'missing-field-initializers', ['missing field \'', N, '\' initializer']) ; true ) ; true ).
wx_fields([], _, _, Ps, Ps, _, _) :- !.
wx_fields(_, _, _, [item([_|_], _)-_|_], [], _, _) :- !.   % a designator: the list says no field missing in C
wx_fields([m(_, T)|Ms], One, K, Ps0, Ps, C, How) :- wx_sub(T, One, Ps0, Ps1, C), wx_fields_on(Ms, One, K, Ps1, Ps, C, How).
wx_fields_on([], _, _, Ps, Ps, _, _) :- !.
wx_fields_on(Ms, One, K, Ps0, Ps, C, How) :- wx_fields(Ms, One, K, Ps0, Ps, C, How).
%% ... one subobject: a braced list is its own, a value of its type or a string fills it, and else the items that follow are its subobjects'
wx_sub(T, One, [item(_, V)-Tk|Ps0], Ps, C) :-
    (   V = init(Is) -> ( append(_, [tok(p, '{', BL)|R], Tk) -> ( Is == [] -> true ; wx_list(T, Is, [tok(p, '{', BL)|R]) ) ; true ), Ps = Ps0
    ;   ccl_resolve_type(T, R), ( R = arr(_, _) ; wx_members(R, _, _) ), \+ ( V = str(_), R = arr(_, _) ), \+ V = wstr(_), \+ ( catch(ccl_type_of(V, VT0), _, fail), VT0 \== unknown, ccl_resolve_type(VT0, VR), wx_members(VR, _, _) )
    ->  C = c(CL, Z), wx_fill(T, [item([], V)-Tk|Ps0], Ps, c(CL, Z), elided), ( Z == no, One == no, wx_on('missing-braces'), Tk = [tok(_, _, L)|_] -> wx_say(L, 'missing-braces', ['suggest braces around initialization of subobject']) ; true )
    ;   Ps = Ps0 ).
