%% library(ccl_wextra) -- the warnings that clang keeps off until a flag asks for them (1.6.214), C's
%%
%%   wx_on(+Group)              a flag of the command turns the group on: -Wall, -Wextra, -Wunused, -WGROUP or -Weverything, the last
%%                              flag that covers it deciding (dr_wact/3 over an ignored start, clang's DefaultIgnore)
%%   wx_block(+Items)           at the end of a block that the lowering walked: its variables that nothing names, or that only
%%                              assignments thrown away name, and the function's labels at its outermost block
%%   wx_params(+Ps, +Body)      at a function's end: its parameters that the body does not name
%%   wx_unit(+Items)            at the unit's end: its static functions and variables that nothing uses, and the blocks' typedefs
%%   wx_uninit(+Body)           at a function's end: its variables that are read before anything is stored in them
%%   wx_sign_cmp(+Op, +A, +TA, +B, +TB)   a comparison of integers of different signs
%%
%% THE RULES ARE CLANG'S SEMA'S (ActOnPopScope, ShouldDiagnoseUnusedDecl, DiagnoseUnusedButSetDecl, DiagnoseUnusedParameters,
%% ActOnEndOfTranslationUnit and AnalyzeComparison), in its order: a scope's words by their lines where the scope ends. A
%% declaration whose lines hold the attribute `unused', `maybe_unused' or `used' says none ('$ccl_unused_at', wx_note_attrs/1, off
%% the run's tokens, so that a macro's attribute counts); two declarations on one line share it, which says less, never more.
%% C++ says those of its last part. The driver loads this file where a flag turns one of the groups on (dr_wextra/0).

wx_on(G) :- nb_current('$dr_wacts', As), As \== [], ( nb_current('$wx_memo', Ms) -> true ; Ms = [] ),
    ( memberchk(G-R, Ms) -> true ; foldl(dr_wact(G), As, s(ignored, false, false), s(Sv, _, _)), ( Sv == ignored -> R = no ; R = yes ), nb_setval('$wx_memo', [G-R|Ms]) ), R == yes.
wx_groups(['logical-op-parentheses', 'bitwise-op-parentheses', 'unterminated-string-initialization', uninitialized, 'sometimes-uninitialized', 'missing-field-initializers', 'missing-designated-field-initializers', 'missing-braces', 'self-assign', 'char-subscripts', 'unused-variable', 'unused-but-set-variable', 'unused-parameter', 'unused-but-set-parameter', 'unused-function', 'unused-label', 'unused-local-typedef', 'sign-compare', 'unused-but-set-global', 'unneeded-internal-declaration', 'unused-const-variable',
    'ignored-qualifiers', 'unknown-pragmas', 'infinite-recursion', 'misleading-indentation', 'for-loop-analysis', 'gnu-null-pointer-arithmetic', 'null-pointer-arithmetic', 'null-pointer-subtraction',
    'cast-function-type-mismatch', 'bitwise-instead-of-logical', 'int-in-bool-context', 'frame-address', 'tautological-overlap-compare', 'tautological-bitwise-compare', comment,
    shadow, 'implicit-fallthrough', 'strict-prototypes', 'missing-prototypes', 'missing-variable-declarations', 'declaration-after-statement', vla, 'vla-cxx-extension', 'switch-enum', 'switch-default',
    'cast-qual', 'cast-align', 'gnu-pointer-arith', 'float-equal', undef, 'format-nonliteral',
    'reorder-ctor', 'unused-lambda-capture', 'unused-private-field', 'overloaded-virtual', 'non-virtual-dtor', 'suggest-override', 'suggest-destructor-override', 'pessimizing-move', 'redundant-move', 'self-move', 'self-assign-overloaded', 'old-style-cast', 'range-loop-construct', 'mismatched-tags', 'delete-non-abstract-non-virtual-dtor',
    'implicit-int-conversion', 'implicit-int-conversion-on-negation', 'shorten-64-to-32', 'sign-conversion', 'implicit-float-conversion', 'float-conversion', 'implicit-int-float-conversion', 'double-promotion',
    'deprecated-copy', 'deprecated-copy-with-user-provided-copy', 'deprecated-copy-with-dtor', 'deprecated-copy-with-user-provided-dtor', 'zero-as-null-pointer-constant', 'extra-semi', 'c++98-compat-extra-semi', 'c++11-extra-semi', 'array-parameter', 'shadow-uncaptured-local', 'shadow-field-in-constructor', 'shadow-field-in-constructor-modified']).
%% ---- the attributes' lines of the program's text
wx_note_attrs(Ts) :- ( nb_current('$ccl_file', F) -> true ; F = none ), ( nb_current('$ccl_unused_at', U0) -> true ; U0 = [] ), wx_attr_lines(Ts, F, U0, U), nb_setval('$ccl_unused_at', U).
wx_attr_lines([], _, U, U).
wx_attr_lines([tok(id, A, _), tok(p, '(', _)|Ts], F, U0, U) :- memberchk(A, ['__attribute__', '__attribute']), !, wx_attr_in(Ts, 1, '(', ')', F, U0, U1, R), wx_attr_lines(R, F, U1, U).
wx_attr_lines([tok(p, '[', _), tok(p, '[', _)|Ts], F, U0, U) :- !, wx_attr_in(Ts, 2, '[', ']', F, U0, U1, R), wx_attr_lines(R, F, U1, U).
wx_attr_lines([T|Ts], F, U0, U) :- ( T = tok(pragma, own(E, P), _) -> ccl_stream_toks(E, _, Es), wx_attr_lines(Es, P, U0, U1) ; U1 = U0 ), wx_attr_lines(Ts, F, U1, U).
wx_attr_in([], _, _, _, _, U, U, []).
wx_attr_in([tok(K, W, L)|Ts], D, O, C, F, U0, U, R) :- ( K == p, W == O -> D1 is D + 1 ; K == p, W == C -> D1 is D - 1 ; D1 = D ),
    ( K == id, memberchk(W, [unused, '__unused__', maybe_unused, '__maybe_unused__', used, '__used__', cleanup, '__cleanup__', constructor, '__constructor__', destructor, '__destructor__', nonstring, '__nonstring__']) -> U1 = [F-L|U0] ; U1 = U0 ), ( D1 =:= 0 -> U = U1, R = Ts ; wx_attr_in(Ts, D1, O, C, F, U1, U, R) ).
wx_attr_at(L, L1) :- nb_current('$ccl_unused_at', U), U \== [], member(_-A, U), A >= L, A =< L1, !.
%% ---- a name's own line: the first token of it from its declaration's line on
wx_line(L, N, L1) :- wx_toks(Ts), member(tok(id, N, L0), Ts), integer(L0), L0 >= L, !, L1 = L0.
wx_line(L, _, L).
%% THE LINE OF A BINARY OPERATOR IN A STATEMENT OF SEVERAL LINES (1.6.219; clang's getExprLoc of a BinaryOperator): `if (a < b &&' and `c < u)' a line later is said at
%% the second line. Among the file's names and the operator's tokens it is the one between the left operand's last name and the right one's first, an operand of no name
%% asking the other's alone; one that a macro writes stays at the statement's line
wx_op_line(Op, A, B, L) :- ir_word_line(L0), ( wx_op_from(L0, Op, A, B, L1) -> L = L1 ; L = L0 ).
wx_op_from(L0, Op, A, B, L) :- integer(L0), L0 > 0, ( wx_name_end(A, last, NA) -> true ; NA = '' ), ( wx_name_end(B, first, NB) -> true ; NB = '' ), \+ ( NA == '', NB == '' ), wx_op_toks(Op, Ts), wx_op_find(Ts, L0, NA, NB, '', L), L =< L0 + 40.
wx_op_find([tok(id, N, _)|Ts], L0, NA, NB, _, L) :- !, wx_op_find(Ts, L0, NA, NB, N, L).
wx_op_find([tok(p, _, LO)|Ts], L0, NA, NB, P, L) :- ( LO >= L0, ( NA == '' -> true ; NA == P ), ( NB == '' -> true ; Ts = [tok(id, NB, _)|_] ) -> L = LO ; wx_op_find(Ts, L0, NA, NB, '', L) ).
%% ... the file's names and one operator's tokens, kept for the next word of the operator
wx_op_toks(Op, Ts) :- wx_src(Q), ( nb_current('$wx_optoks', t(Q, Op, Ts0)) -> Ts = Ts0 ; catch(dr_file_tokens(Q, Ts0), _, fail), findall(T, ( member(T, Ts0), ( T = tok(id, _, _) ; T = tok(p, Op, L), integer(L) ) ), Ts), nb_setval('$wx_optoks', t(Q, Op, Ts)) ).
%% ... the first or the last name of an expression, in the text's order
wx_name_end(id(N), _, N) :- !, atom(N).
wx_name_end(E, W, N) :- compound(E), E =.. [_|As0], ( W == last -> reverse(As0, As) ; As = As0 ), member(A, As), wx_name_end(A, W, N), !.
wx_src(Q) :- nb_current('$ccl_src_file', F), ( nb_current('$wx_in', P0), P0 \== none -> Q = P0 ; nb_current('$ir_fn', D), D \== file, catch('$ir_hfile'(D, P), _, fail), atom(P) -> Q = P ; Q = F ).   % the function's file, or the item's at the unit's end
wx_toks(Ts) :- wx_src(Q),
    ( nb_current('$wx_toks', t(Q, Ts0)) -> Ts = Ts0 ; catch(dr_file_tokens(Q, Ts0), _, Ts0 = []), findall(tok(id, N, L), member(tok(id, N, L), Ts0), Ts), nb_setval('$wx_toks', t(Q, Ts)) ).
wx_say(_, G, _) :- \+ wx_on(G), !.
wx_say(L, G, Parts) :- atomic_list_concat(Parts, W), atomic_list_concat([' [-W', G, ']'], Fl), ( nb_current('$ir_fn', file), nb_current('$ir_gline', G0) -> nb_setval('$ir_gline', L), ir_warn(say(W, Fl, [])), nb_setval('$ir_gline', G0) ; ir_warn_at(L, say(W, Fl, [])) ).
%% ---- the references of a name in a stretch of the tree: how many, and how many of them an assignment thrown away makes; the stretch
%% ends for it where a declaration of the name hides it
wx_refs(N, T, R, A) :- wx_r(T, N, 0, R, 0, A).
wx_r(T, _, R, R, A, A) :- var(T), !.
wx_r(id(M), N, R0, R, A, A) :- !, ( M == N -> R is R0 + 1 ; R = R0 ).
wx_r(T, _, R, R, A, A) :- atomic(T), !.
wx_r(sizeof_pack(M), N, R0, R, A, A) :- !, ( M == N -> R is R0 + 1 ; R = R0 ).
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
wx_block(IsW) :- \+ nb_current('$ir_quiet', yes), !, ( ccl_lang(cpp) -> wx_flat(IsW, Is) ; Is = IsW ), findall(L-W, ( append(Pre, [I|Rest], Is), wx_block_word(I, Pre, Rest, L, W) ), Ws00), ( Ws00 \== [], wx_erred(IsW) -> Ws0 = [] ; Ws0 = Ws00 ), ( nb_current('$wx_outer', o(Is0, Ps, Body)), Is0 == IsW -> nb_setval('$wx_outer', none), findall(L-W, wx_fn_word(Ps, Body, L, W), Ws1), append(Ws1, Ws0, Ws2) ; Ws2 = Ws0 ),
    keysort(Ws2, Ws), wx_say_all(Ws).
wx_block(_).
%% ... none of a block that has an error, a stop of the read among them, or in one of its own blocks (1.6.214; clang's Scope::hasUnrecoverableErrorOccurred): by
%% the lines of its statements, a function's by its own up to its `}'
wx_erred(Is) :- findall(L, ( ck_sub_term(X, Is), compound(X), functor(X, F, _), memberchk(F, [declaration, expr, return, if, while, for, do, switch]), arg(1, X, L), integer(L), L > 0 ), Ls), Ls = [L0|_], foldl(wx_max, Ls, L0, Hi0),
    ( nb_current('$wx_outer', o(Is0, _, _)), Is0 == Is, nb_current('$ir_fn_line', FL), integer(FL), FL > 0 -> Lo = FL, wx_src(PF), catch(dr_fn_close(PF, FL, C), _, C = Hi0), Hi is max(C, Hi0) ; Lo = L0, Hi = Hi0 ),
    ( nb_getval('$ir_warnings', Ws), member(w(err(_, _), _, L), Ws) ; nb_current('$ir_pend', Es), member(pe(_, _, L, _, _, _), Es) ), integer(L), L >= Lo, L =< Hi, !.
wx_say_all([]).
wx_say_all([L-w(G, Ps)|Ws]) :- wx_say(L, G, Ps), wx_say_all(Ws).
wx_block_word(declaration(DL, Sto, _, Vs), _, Rest, L, W) :- Sto \== extern, append(_, [var(N, T, I)|Vs1], Vs), wx_var_word(DL, N, T, [declaration(DL, none, base([], []), [var('$own', none, I)|Vs1])|Rest], L, W).
%% ... a structured binding that no name of it is named, `'[a, b]'': the names' declarations, off the source's own ('$wx_binds'), and the hidden object's
wx_block_word(declaration(DL, _, _, [var(N1, _, I1)]), Pre, Rest0, L, w(G, ['unused variable \'[', Tx, ']\''])) :- G = 'unused-variable', nb_current('$wx_binds', Bs), Bs \== [], wx_on(G), Ns = [N1|_], memberchk(b(DL, Ns), Bs),
    ( ck_sub_term(id(H), I1), atom(H), sub_atom(H, 0, 5, _, '$bind'), append(_, [declaration(_, _, _, [var(H, _, _)])|Rest1], Pre) -> Ds = [H], append(Rest1, Rest0, Rest2) ; Ds = [], Rest2 = Rest0 ), wx_bind_rest(Rest2, Ns, Rest),
    \+ ( ( member(N, Ns) ; member(N, Ds) ), \+ wx_items(Rest, N, 0, 0, 0, _) ), wx_line(DL, N1, L), \+ wx_attr_at(DL, L), atomic_list_concat(Ns, ', ', Tx).
%% ... C++'s items in one list, and a class's object whose constructor runs no code of its own: a copy that is trivial, a constant's
%% (clang's ShouldDiagnoseUnusedDecl: CD->isTrivial(), VD->evaluateValue())
wx_flat(Is, Os) :- wx_spliced(Is, Js), wx_made(Js, Os).
wx_unsplice(T, T) :- ( var(T) ; atomic(T) ), !.
wx_unsplice(block(Is), block(Os)) :- is_list(Is), !, wx_spliced(Is, Js), wx_unsplices(Js, Os).
wx_unsplice(T, U) :- T =.. [F|As], wx_unsplices(As, Bs), U =.. [F|Bs].
wx_unsplices([], []).
wx_unsplices([A|As], [B|Bs]) :- wx_unsplice(A, B), wx_unsplices(As, Bs).
wx_spliced([], []).
wx_spliced([I|Is], Os) :- ( nonvar(I), I = '$splice'(Js), is_list(Js) -> wx_spliced(Js, Ks), append(Ks, Os1, Os) ; Os = [I|Os1] ), wx_spliced(Is, Os1).
wx_made([], []).
wx_made([D, expr(_, call(id(C), [addr(id(N1))|As]))|Is], Os) :- D = declaration(L, S, B, [var(N, T, none)]), N == N1, atom(C), wx_made_quiet(T, C, As), !, Os = [declaration(L, S, B, [var(N, T, '$made'(As))])|Os1], wx_made(Is, Os1).
wx_made([I|Is], [I|Os]) :- wx_made(Is, Os).
wx_made_quiet(T, _, [X]) :- catch(( ccl_type_of(X, T1), ccl_unref(T1, T2), cpp_class_of_type(T2, C), cpp_class_of_type(T, C), ccl_strip_quals(T, U), cpp_special_triv(copy, U) ), _, fail), !.
wx_made_quiet(T, C, As) :- \+ '$cpp_nce'(C), ( catch(cpp_with_ce(cpp_eval_construct(T, C, As, _)), _, fail) -> true ; catch(( cpp_class_of_type(T, D), cpp_lib_class(D), \+ cpp_has_dtor(D) ), _, fail), \+ ( member(A, As), \+ wx_lit(A) ) ), !.   % the library's constructors of such classes are constexpr
wx_bind_rest([], _, []).
wx_bind_rest([I|Is], Ns, Rest) :- ( I = declaration(_, _, _, [var(N, _, _)]), memberchk(N, Ns) -> Rest = Rest1 ; Rest = [I|Rest1] ), wx_bind_rest(Is, Ns, Rest1).
%% ... a for's own variables, at its end
wx_for(decl(_, Vs), L, Rest) :- !, findall(L1-W, ( append(_, [var(N, T, I)|Vs1], Vs), wx_var_word(L, N, T, [for(L, decl(base([], []), [var('$own', none, I)|Vs1]), none, none, block([]))|Rest], L1, W) ), Ws0), keysort(Ws0, Ws), wx_say_all(Ws).
wx_for(_, _, _).
%% ... a name that a _Generic of the function's file holds is used, though the read has taken its choice
wx_in_generic(N) :- wx_src(Q), ( nb_current('$wx_gens', g(Q, Ns)) -> true ; wx_file_toks(Ts), findall(M, wx_generic_name(Ts, M), Ns0), sort(Ns0, Ns), nb_setval('$wx_gens', g(Q, Ns)) ), memberchk(N, Ns).
wx_generic_name(Ts, M) :- append(_, [tok(_, '_Generic', _), tok(p, '(', L)|R], Ts), wx_past_paren(R, 1, B), append(In, B, R), member(tok(id, M, _), In), integer(L).
%% ... a name that the source has beside its declaration, in a lambda's operand that is not evaluated or folded away; of two declarations of a name, neither
wx_src_named(DL, N) :- nb_current('$wx_items', Is), findall(L-I, ( member(I, Is), compound(I), I =.. [_, L|_], integer(L), L =< DL ), Ks), last(Ks, _-J), findall(x, ( ck_sub_term(D, J), compound(D), D = var(M, _, _), M == N ), [_]), ck_sub_term(X, J), compound(X), X = id(M1), M1 == N, !.
wx_var_word(DL, N, T, Region, L, w(G, Ws)) :- atom(N), \+ wx_in_generic(N), \+ ( nb_current('$wx_binds', Bs), member(b(DL, Ns), Bs), memberchk(N, Ns) ), \+ sub_atom(N, 0, 1, _, '$'), \+ catch(ccl_resolve_type(T, fn(_, _, _)), _, fail), \+ ck_sub_term(cleanup(_), T),
    ( ck_sub_term(volatile, T) -> nb_setval('$wx_volatile', yes) ; nb_setval('$wx_volatile', no) ), wx_items(Region, N, 0, R0, 0, A), nb_setval('$wx_volatile', no), ( R0 =:= A + 1, ccl_lang(cpp), wx_cond_ref(Region, N), wx_scalar(T), wx_cond_at(DL, N) -> R is R0 - 1, A0 = 0 ; R = R0, A0 = R0 ),
    (   A0 =:= 0, R0 =:= 0 -> G = 'unused-variable', wx_on(G), \+ ( ccl_lang(cpp), wx_src_named(DL, N) ), wx_line(DL, N, L), Ws = ['unused variable \'', N, '\'']
    ;   R =:= A, \+ ( ccl_lang(cpp), ( T = ref(_, _) ; T = rref(_, _) ) ) -> G = 'unused-but-set-variable', wx_on(G), wx_line(DL, N, L), Ws = ['variable \'', N, '\' set but not used'] ), \+ wx_attr_at(DL, L).
%% ... A CONDITION'S OWN VARIABLE, `if (int k = f())', which the condition reads: a name that nothing else says is `set but not used'
wx_cond_ref([_, S|_], N) :- ( S = if(_, C, _, _) ; S = switch(_, C, _) ), ( C = id(N) ; C = not(id(N)) ), !.
wx_cond_at(L, N) :- wx_file_toks(Ts0), wx_from(Ts0, L, Ts), append(_, [tok(_, K, L0), tok(p, '(', _)|R], Ts), ( integer(L0), L0 > L -> !, fail ; memberchk(K, [if, while, switch, for]) ), wx_past_paren(R, 1, B), append(In, B, R), wx_semis(In, 0, [], Ss), ( K == for -> Ss = [_, C, _] ; last(Ss, C) ), append([_|_], [tok(id, N, _), tok(p, Q, _)|_], C), memberchk(Q, ['=', '{']), !.
wx_semis([], _, Cur, [C]) :- reverse(Cur, C).
wx_semis([T|Ts], D, Cur, Ss) :- ( T = tok(p, ';', _), D =:= 0 -> reverse(Cur, C), Ss = [C|Ss1], wx_semis(Ts, D, [], Ss1) ; ( T = tok(p, '(', _) -> D1 is D + 1 ; T = tok(p, '{', _) -> D1 is D + 1 ; T = tok(p, ')', _) -> D1 is D - 1 ; T = tok(p, '}', _) -> D1 is D - 1 ; D1 = D ), wx_semis(Ts, D1, [T|Cur], Ss) ).
wx_scalar(T) :- ( T = ptr(_, _) -> true ; T = ref(_, E) -> wx_scalar(E) ; T = arr(_, E) -> wx_scalar(E) ; T = base(_, S), catch(cpp_mangle_basic(S, _), _, fail) -> true ; catch(ccl_resolve_type(T, R), _, fail), R \== T -> wx_scalar(R) ; T = base(_, [enum(_, _)]) ), !.
%% ... the words of the function's own scope: a label that no goto and no `&&' names, and a parameter that is only assigned
wx_fn_word(_, Body, L, w('unused-label', ['unused label \'', N, '\''])) :- wx_on('unused-label'), ck_sub_term(label(L, N, _), Body), atom(N), \+ ( ck_sub_term(G, Body), compound(G), functor(G, F, Ar), memberchk(F, [goto, label_addr, asm_goto, asm]), arg(Ar, G, X), ck_sub_term(N, X) ), \+ wx_attr_at(L, L).
wx_fn_word(Ps, Body, L, w('unused-but-set-parameter', ['parameter \'', N, '\' set but not used'])) :- wx_on('unused-but-set-parameter'), wx_param(Ps, N, T), wx_refs(N, Body, R, A), R > 0, R =:= A, \+ ( ccl_lang(cpp), ( T = ref(_, _) ; T = rref(_, _) ; \+ wx_scalar(T) ) ),   % C++'s class is assigned by a call, and a reference is another object
    nb_getval('$ir_fn_line', FL), wx_line(FL, N, L), \+ wx_attr_at(FL, L).
wx_param(Ps, N, T) :- member(P, Ps), ( P = param(T, N) ; P = param(T, N, _) ), atom(N), N \== anon, N \== none, N \== this, \+ sub_atom(N, 0, 1, _, '$'), \+ sub_atom(N, 0, _, _, '__tdef_').
%% ---- a function's end
wx_params(Ps, Body) :- ( wx_on('unused-parameter'), \+ nb_current('$ir_quiet', yes) -> nb_getval('$ir_fn_line', FL), forall(( wx_param(Ps, N, _), wx_refs(N, Body, 0, _), \+ wx_in_generic(N), \+ ( member(P, Ps), ( P = param(PT, _) ; P = param(PT, _, _) ), ck_sub_term(id(N), PT) ) ), ( wx_line(FL, N, L), ( wx_attr_at(FL, L) -> true ; wx_say(L, 'unused-parameter', ['unused parameter \'', N, '\'']) ) )) ; true ).
%% ---- the unit's end: what is static and nobody names, a function's own body and an operand that is not evaluated apart; the variables; the
%% blocks' typedefs
wx_unit(_) :- nb_current('$ir_quiet', yes), !.
wx_unit(Us) :- nb_setval('$ir_fn', file), wx_timed_say(1000000000), findall(it(P, I), ir_ut_own_item(Us, none, P, I), Ps), findall(I, member(it(_, I), Ps), Is), findall(X, wx_unit_word(Ps, Is, X), Ws0), wx_unit_once(Ws0, [], Ws), forall(( member(w(_, L, G, W, P), Ws), G \== 'unused-but-set-global' ), wx_say_in(P, L, G, W)),
    ( wx_on('unused-local-typedef') -> forall(( member(it(P, function(_, _, _, _, _, _, B)), Ps), B \== none, nb_setval('$wx_in', P), wx_typedef_word(B, L, N) ), wx_say_in(P, L, 'unused-local-typedef', ['unused typedef \'', N, '\''])) ; true ), nb_setval('$wx_in', none),
    forall(member(w(_, L, 'unused-but-set-global', W, P), Ws), wx_say_in(P, L, 'unused-but-set-global', W)), wx_tentatives(Ps).   % the last, as clang says them
wx_say_in(P, L, G, Ps) :- atomic_list_concat(Ps, W), atomic_list_concat([' [-W', G, ']'], Fl), ( nb_current('$ir_warnings', Ws) -> true ; Ws = [] ), nb_setval('$ir_warnings', [w(uend(say(W, Fl, [])), P, L)|Ws]).
wx_unit_once([], _, []).
wx_unit_once([W|Ws], Seen, Out) :- W = w(N, _, _, _, _), ( memberchk(N, Seen) -> Out = Out1 ; Out = [W|Out1] ), wx_unit_once(Ws, [N|Seen], Out1).
%% ... a variable of a header is its own business
wx_unit_word(Ps, Is, w(N, L, G, Ws, P)) :- member(it(P, I), Ps), \+ ( I = function(_, _, _, VN, _, _, _), atom(VN), sub_atom(VN, _, _, _, '.') ), nb_setval('$wx_in', P),
    (   ( I = function(_, static, _, N, _, _, _) ; I = declaration(_, static, _, Vs), member(var(N, T0, _), Vs), catch(ccl_resolve_type(T0, fn(_, _, _)), _, fail) ), atom(N), \+ sub_atom(N, 0, 1, _, '$'),
        ( member(function(DL, _, _, N, _, _, B), Is), B \== none -> Def = yes ; I =.. [_, DL|_], Def = no ), \+ ( P \== none, wx_inline_at(DL, N) ), wx_line(DL, N, L), \+ wx_attr_any(Is, N),
        wx_uses(Is, N, U, All), U =:= 0, ( All =:= 0, \+ wx_in_generic(N) -> G = 'unused-function', Ws = ['unused function \'', N, '\''] ; G = 'unneeded-internal-declaration', Ws = ['function \'', N, '\' is not needed and will not be emitted'] ), wx_on(G)
    ;   P == none, I = declaration(DL, static, _, Vs), member(var(N, T, _), Vs), atom(N), \+ sub_atom(N, 0, 1, _, '$'), \+ catch(ccl_resolve_type(T, fn(_, _, _)), _, fail), wx_line(DL, N, L), \+ wx_attr_at(DL, L), wx_unit_refs(Is, N, R, A),
        (   R =:= 0 -> ( wx_const(T) -> G = 'unused-const-variable' ; G = 'unused-variable' ), Ws = ['unused variable \'', N, '\'']
        ;   wx_uses(Is, N, U, All), All > 0, U =:= 0 -> G = 'unneeded-internal-declaration', Ws = ['variable \'', N, '\' is not needed and will not be emitted']
        ;   R =:= A, G = 'unused-but-set-global', \+ ck_sub_term(volatile, T), Ws = ['variable \'', N, '\' set but not used'] ), wx_on(G) ).
%% ... an inline function of a header, which clang leaves alone
wx_inline_at(DL, N) :- wx_file_toks(Ts), wx_from(Ts, DL, Ts1), append(Ts2, [tok(id, N, _)|_], Ts1), !, reverse(Ts2, Rs), append(Rs, [tok(p, ';', 0)], Rs1), append(Ds, [tok(p, X, _)|_], Rs1), memberchk(X, [';', '}', '{']), !, member(tok(_, I, _), Ds), memberchk(I, [inline, '__inline', '__inline__']), !.
wx_attr_any(Is, N) :- member(I, Is), ( I = function(L, _, _, N, _, _, _) ; I = declaration(L, _, _, Vs), member(var(N, _, _), Vs) ), wx_line(L, N, L1), wx_attr_at(L, L1), !.
wx_const(T) :- catch(ccl_resolve_type(T, R), _, fail), ( R = base(Q, _) ; R = ptr(Q, _) ; R = arr(_, E), wx_const(E), Q = [const] ), is_list(Q), memberchk(const, Q), !.
wx_unit_refs(Is, N, R, A) :- findall(R0-A0, ( member(I, Is), ( I = function(_, _, _, _, Ps, _, B) -> \+ ( B \== none, wx_param(Ps, N, _) ), wx_refs(N, f(Ps, B), R0, A0) ; I = declaration(_, _, _, Vs), member(var(_, T, V), Vs), wx_refs(N, v(T, V), R0, A0) ) ), Rs), wx_sum(Rs, 0, R, 0, A).
wx_sum([], R, R, A, A).
wx_sum([R1-A1|Xs], R0, R, A0, A) :- R2 is R0 + R1, A2 is A0 + A1, wx_sum(Xs, R2, R, A2, A).
%% ... a function's uses outside its own body, where it is evaluated, and all that name it
wx_uses(Is, N, U, All) :- findall(R-S, ( member(I, Is), ( I = function(_, _, _, F, Ps, _, B) -> B \== none, \+ wx_param(Ps, N, _), wx_refs(N, B, R, _), R > 0, ( F == N -> S = 0 ; wx_evaluated(N, B, S) ) ; I = function(_, _, _, _, _, _, B), ck_sub_term(cleanup(N), B), R = 1, S = 1 ; I = declaration(_, _, _, Vs), member(var(_, _, V), Vs), wx_refs(N, V, R, _), R > 0, S = R ) ), Rs), wx_sum(Rs, 0, All, 0, U).
wx_evaluated(N, B, S) :- findall(1, ( ck_sub_term(X, B), compound(X), functor(X, F, _), memberchk(F, [sizeof, sizeof_expr, alignof, typeof, generic]), wx_refs(N, X, R, _), R > 0 ), Us), length(Us, K), wx_refs(N, B, R0, _), ( R0 > K -> S = 1 ; S = 0 ).
wx_typedef_word(B, L, N) :- ck_sub_term(block(Is), B), append(_, [typedef(DL, Vs)|Rest], Is), member(var(N, _, _), Vs), atom(N), \+ ck_sub_term(typedef(N), Rest), wx_line(DL, N, L), \+ wx_attr_at(DL, L).
%% ---- A COMPARISON OF INTEGERS OF DIFFERENT SIGNS (clang's AnalyzeComparison): the type that the comparison is made in is unsigned, one
%% operand alone is a constant or none, and the operand of a signed type may be negative by its range (GetExprRange, approximate); under
%% `==' and `!=' none where the unsigned operand is narrower than the comparison
wx_sign_cmp(Op, A, TA, B, TB) :- wx_on('sign-compare'), memberchk(Op, ['==', '!=', '<', '>', '<=', '>=']), wx_int(A, TA, SA, WA), wx_int(B, TB, SB, WB), SA \== SB,
    \+ ( wx_const_val(A, _), wx_const_val(B, _) ), ( SA == s -> S = A, WS = WA, WU = WB, U = B ; S = B, WS = WB, WU = WA, U = A ), W is max(WS, 32), WU >= W,   % the usual conversions end at the unsigned type
    wx_range(S, r(_, neg)), ( memberchk(Op, ['==', '!=']) -> wx_range(U, r(UW, _)), UW >= WU ; \+ wx_decided(Op, A, S, U, WU), \+ wx_decided(Op, A, U, S, WU) ),
    wx_type_text(A, TA, TxA), wx_type_text(B, TB, TxB), atomic_list_concat(['comparison of integers of different signs: \'', TxA, '\' and \'', TxB, '\''], M), W9 = held(M, ' [-Wsign-compare]'), wx_op_line(Op, A, B, L9), ir_warn_at(L9, W9), wx_last_first(W9).
%% ... the words of one full expression, the last operand's first, as clang's worklist comes to them; over a conditional, whose arms it walks in order, as they stand
wx_last_first(W) :- ( nb_current('$ir_warnings', [N|Ws]), N = w(W0, _, _), W0 == W -> ( nb_current('$wx_fx', on(P)), P \== none, append(A, [Q|R], Ws), Q == P -> append(A, [Q, N|R], Ws1), nb_setval('$ir_warnings', Ws1) ; true ), ( nb_current('$wx_fx', on(_)) -> nb_setval('$wx_fx', on(N)) ; true ) ; true ).
wx_fx(S) :- ( compound(S), functor(S, F, _), memberchk(F, [expr, return, if, while, switch, declaration, for, do]), ( F == if -> arg(2, S, E) ; F == while -> arg(2, S, E) ; F == for -> S = for(_, A, B, C, _), E = f(A, B, C) ; E = S ), \+ ( ck_sub_term(X, E), compound(X), functor(X, cond, 3) ) -> nb_setval('$wx_fx', on(none)) ; nb_setval('$wx_fx', off) ).
%% ... a constant that decides an ordered comparison with every value of the other side, `-1 < u' and `i < 0u': clang's other rule, off by default
wx_decided(Op0, A, S, _, W) :- W >= 60, !, wx_const_val(S, V), ( A == S -> memberchk(Op0-Op, ['<'-'>', '>'-'<', '<='-'>=', '>='-'<=']) ; Op = Op0 ), ( V =:= -1 -> memberchk(Op, ['>', '<=']) ; V =:= 0, memberchk(Op, ['<', '>=']) ), !.   % a 64-bit type's ends, past the arithmetic here
wx_decided(Op0, A, S, U, W) :- wx_const_val(S, V), C is V mod (1 << W), wx_range(U, r(UW0, K)), ( K == neg -> UW = W ; UW = UW0 ), Max is (1 << UW) - 1, ( A == S -> Op = Op0 ; memberchk(Op0-Op, ['<'-'>', '>'-'<', '<='-'>=', '>='-'<=']) ),
    ( Op == '<' -> ( C >= Max ; C < 0 ) ; Op == '>' -> ( C =:= 0 ; C > Max ) ; Op == '<=' -> ( C =:= 0 ; C > Max ) ; ( C >= Max ; C < 0 ) ), !.
%% ... a type's words: sizeof's, _Alignof's and a library builtin's size_t is clang's own `__size_t'
wx_type_text(E, T, Tx) :- wx_written_of(E, M), !, ir_fmt_tx('$mty'(M, T), Tx).
wx_type_text(E, T, Tx) :- ir_src_aka(E, T, Tx0), ( sub_atom(Tx0, 0, 6, _, size_t), wx_sizeish(E) -> atom_concat('__', Tx0, Tx1), Tx = Tx1 ; Tx0 == 'unsigned long', wx_sizeish(E) -> ir_fmt_tx('$size_t', Tx) ; Tx = Tx0 ).
%% ... `s.size() - 1' is of the operand's type that the usual conversions end at, the left one's where both are of it
wx_written_of(E, M) :- ir_member_written(E, M), !.
wx_written_of(bin(Op, A, B), M) :- memberchk(Op, ['+', '-', '*', '/', '%', '&', '|', '^']), catch(( ccl_type_of(bin(Op, A, B), T0), ccl_resolve_type(T0, base(_, S)), member(X, [A, B]), ccl_type_of(X, T1), ccl_unref(T1, T2), ccl_resolve_type(T2, base(_, S1)), msort(S, Ss), msort(S1, Ss) ), _, fail), !, wx_written_of(X, M).
wx_sizeish(E) :- compound(E), functor(E, F, _), ( memberchk(F, [sizeof, sizeof_type, alignof, alignof_type]) -> true ; E = call(id(N), _), atom(N), ccl_lang(c), catch(dr_lib_fn(N, _, _), _, fail) -> true ; ( E = bin(_, A, B) ; E = cond(_, A, B) ), ( wx_sizeish(A) ; wx_sizeish(B) ), \+ ( member(X, [A, B]), \+ wx_sizeish(X), ir_src_aka(X, none, T), sub_atom(T, 0, 6, _, size_t) ) ), !.
wx_int(E, _, S, W) :- wx_bitfield(E, BW, BS), BW < 32, !, W = 32, ( BS == u, BW =:= 32 -> S = u ; S = s ).   % promoted to an int
wx_int(E, _, s, 32) :- wx_enum_bits(E, P, _), P < 32, !.   % C++'s enum promotes to an int that holds its values ([conv.prom]/3)
wx_int(E, _, s, 64) :- wx_enum_bits(E, P, Ng), ( Ng =:= 0 -> P > 32, P < 64 ; P + 1 > 32 ; Ng > 32 ), !.   % ... or to a long
wx_int(E, T0, S, W) :- ( catch(ccl_type_of(E, T1), _, fail), T1 \== unknown -> true ; T1 = T0 ), ccl_unref(T1, T), ccl_resolve_type(T, R), ccl_is_integer(R), R = base(_, Ss), \+ memberchk('_Bool', Ss), \+ memberchk(bool, Ss), ccl_size_of(R, Z), W is Z * 8, ( ir_signed(R) -> S = s ; S = u ).
wx_enum_bits(E, P, Ng) :- ccl_lang(cpp), catch(( ccl_type_of(E, T0), ccl_unref(T0, T1), ccl_resolve_type(T1, base(_, [S])), compound(S), ccl_enum_spec_members(S, Ms), is_list(Ms), \+ memberchk(enum_base(_), Ms), ir_enum_bits(Ms, P, Ng) ), _, fail), !.
wx_const_val(E, V) :- catch(ccl_const_eval(E, V), _, fail), integer(V).
wx_range(E, R) :- ( wx_const_val(E, V) -> wx_bits(V, R) ; wx_range_(E, R0) -> R = R0 ; wx_type_range(E, R) ).
wx_bits(V, r(W, K)) :- ( V >= 0 -> K = nn, X = V ; K = neg, X is -V - 1 ), wx_width(X, 0, W0), ( K == neg -> W is W0 + 1 ; W = W0 ).
wx_width(0, W, W) :- !.
wx_width(X, W0, W) :- X1 is X >> 1, W1 is W0 + 1, wx_width(X1, W1, W).
wx_bitfield(E, W, S) :- ( E = member(X, N) -> true ; E = arrow(X, N) ), catch(( ccl_type_of(X, T0), ccl_unref(T0, T1), ccl_resolve_type(T1, T2) ), _, fail), ( T2 = ptr(_, T3) -> ccl_resolve_type(T3, T4) ; T4 = T2 ),
    T4 = base(_, [R]), compound(R), arg(2, R, Ms), is_list(Ms), member(member(MT, N, WE), Ms), WE \== none, !, ccl_const_eval(WE, W), integer(W), ccl_resolve_type(MT, MR), ( ir_signed(MR) -> S = s ; S = u ).
wx_type_range(E, r(W, K)) :- ( wx_bitfield(E, BW, BS) -> W = BW, ( BS == s -> K = neg ; K = nn ) ; wx_int(E, none, S, W0) -> ( S == s -> K = neg, W = W0 ; K = nn, W = W0 ) ; W = 1, K = nn ).
wx_range_(E, r(W, K)) :- wx_enum_bits(E, P, Ng), !, ( Ng =:= 0 -> W = P, K = nn ; W is max(P + 1, Ng), K = neg ).
wx_range_(E, r(W, K)) :- E = cast(T, X), wx_int(E, T, S, W1), wx_range(X, r(W0, K0)), ( W0 < W1 -> W = W0, K = K0 ; W = W1, ( S == u -> K = nn ; K = neg ) ).
wx_range_(cond(_, A, B), R) :- wx_range(A, RA), wx_range(B, RB), wx_join(RA, RB, R).
wx_range_(not(_), r(1, nn)).
wx_range_(comma(_, B), R) :- wx_range(B, R).
wx_range_(assign('=', _, B), R) :- wx_range(B, R).
wx_range_(bin(Op, _, _), r(1, nn)) :- memberchk(Op, ['==', '!=', '<', '>', '<=', '>=', '&&', '||']).
wx_range_(bin('&', A, B), r(W, K)) :- wx_range(A, r(WA, KA)), wx_range(B, r(WB, KB)), ( KA == nn, KB == nn -> K = nn, W is min(WA, WB) ; KA == nn -> K = nn, W = WA ; KB == nn -> K = nn, W = WB ; K = neg, W is max(WA, WB) ).
wx_range_(bin(Op, A, B), R) :- memberchk(Op, ['|', '^']), wx_range(A, RA), wx_range(B, RB), wx_join(RA, RB, R).
wx_range_(bin('<<', A, _), r(W, nn)) :- A == int(1), wx_int(A, none, _, W).
wx_range_(bin('>>', A, B), r(W, K)) :- wx_range(A, r(W0, K)), ( wx_const_val(B, N), N >= 0 -> W is max(W0 - N, 0) ; W = W0 ).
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
wx_decl(DL, Vs) :- ( wx_on('missing-field-initializers') ; wx_on('missing-designated-field-initializers') ; wx_on('missing-braces') ; wx_on('unterminated-string-initialization') ), !, forall(member(var(N, T, I), Vs), wx_decl_one(DL, N, T, I)).
wx_decl(_, _).
wx_decl_one(DL, N, T, I0) :- ( ccl_lang(cpp) -> nb_current('$wx_inits', Ins), member(i(DL, N, I), Ins), I = init(_), ! ; I = I0 ), ( I = init(Is), Is \== [] ; wx_string(I, _) ), wx_decl_toks(DL, N, Run), !, ( I = init(Is), \+ ( Is = [item([], S)], wx_string(S, _), catch(ccl_resolve_type(T, arr(_, _)), _, fail) ) -> wx_list(T, Is, Run) ; ( I = init([item([], S)]) -> true ; S = I ), wx_str_end(T, S, Run) ).
wx_decl_one(_, _, _, _).
%% ... a string that fills its array and leaves no place for its zero, C's `char a[3] = "abc"', but one of a `nonstring' object
wx_string(str(S), N) :- is_list(S), length(S, N), ccl_lang(c).
wx_string(wstr(S), N) :- is_list(S), length(S, N).
wx_string(wstr(_, S), N) :- is_list(S), length(S, N).
wx_str_end(T, V, Tk) :- ( ccl_lang(c), wx_on('unterminated-string-initialization'), ccl_resolve_type(T, arr(N0, E)), \+ catch(ccl_resolve_type(E, arr(_, _)), _, fail), catch(ccl_const_eval(N0, N), _, fail), wx_string(V, K), K =:= N, member(tok(SK, _, L), Tk), \+ memberchk(SK, [p, id, kw]), !, \+ wx_attr_at(L, L) ->
      K1 is K + 1, wx_say(L, 'unterminated-string-initialization', ['initializer-string for character array is too long, array size is ', N, ' but initializer has size ', K1, ' (including the null terminating character); did you mean to use the \'nonstring\' attribute?']) ; true ).
wx_decl_toks(DL, N, Run) :- nb_current('$ccl_src_file', F), ( nb_current('$ir_fn', D), D \== file, catch('$ir_hfile'(D, P), _, fail), atom(P) -> true ; P = F ), catch(dr_file_tokens(P, Ts), _, fail),
    append(_, [tok(id, N, L)|R], Ts), integer(L), L >= DL, !, append(_, [tok(p, '=', _)|R1], R), !, Run = R1.
%% ... an own list: its items beside theirs, its closing brace's line, whether it is `{0}'
wx_list(T, Is, [tok(p, '{', _)|After]) :- ccl_lang(cpp), Is = [item([field(_)], _)|_], !, dr_ex_items(After, 0, [], [], Its), length(Is, K), length(Its, K), wx_close(After, 0, CL), wx_pairs(Is, Its, Ps), wx_designated(T, Ps, CL).
wx_list(T, Is, [tok(p, '{', _)|After]) :- dr_ex_items(After, 0, [], [], Its), length(Is, K), length(Its, K), wx_close(After, 0, CL), wx_pairs(Is, Its, Ps), ( ccl_lang(c), Is = [item([], int(0))] -> Z = yes ; Z = no ), wx_fill(T, Ps, _, c(CL, Z), own), !.
wx_list(_, _, _).
%% ... C++20's designated list (clang's HasDesignatedInit): the items' own words, then the first member that no item names and that has no default
%% member initializer
wx_designated(T, Ps, CL) :- ccl_resolve_type(T, R), wx_members(R, K, Ms), forall(( member(item([field(N)|Ds], V)-Tk, Ps), Ds == [], memberchk(m(N, MT), Ms) ), ( wx_sub(MT, no, [item([], V)-Tk], _, c(CL, no)) -> true ; true )),
    ( K == struct, member(m(N, MT), Ms), atom(N), N \== anon, \+ member(item([field(N)|_], _)-_, Ps), \+ wx_dmi(T, N), \+ ( catch(ccl_resolve_type(MT, arr(none, _)), _, fail) ) -> wx_say(CL, 'missing-designated-field-initializers', ['missing field \'', N, '\' initializer']) ; true ).
wx_dmi(T, N) :- ccl_lang(cpp), catch(( cpp_class_of_type(T, C), cpp_class_l(C, cls(_, _, _, Defs, _)) ), _, fail), member(N-_, Defs), !.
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
    ;   ccl_resolve_type(T, R), ( R = arr(_, _) ; wx_members(R, _, _) ), \+ ( V = str(_), R = arr(_, _) ), \+ V = wstr(_), \+ ( ccl_lang(cpp), wx_cpp_made_val(V) ), \+ ( catch(ccl_type_of(V, VT0), _, fail), VT0 \== unknown, ccl_resolve_type(VT0, VR), wx_members(VR, _, _) )
    ->  C = c(CL, Z), wx_fill(T, [item([], V)-Tk|Ps0], Ps, c(CL, Z), elided), ( Z == no, One == no, wx_on('missing-braces'), Tk = [tok(_, _, L)|_] -> wx_say(L, 'missing-braces', ['suggest braces around initialization of subobject']) ; true )
    ;   wx_str_end(T, V, Tk), Ps = Ps0 ).
%% ... a value that a class's name makes, `M(1)', is whole
wx_cpp_made_val(V) :- compound(V), ( V = call(F, _) -> true ; V = braced_temp(call(F, _)) ), ( F = id(N) -> true ; F = scoped(_, N) ), atom(N), catch(wx_class_t(base([], [typedef(N)]), _), _, fail), !.
%% ---- A VARIABLE READ BEFORE ANYTHING IS STORED IN IT (clang's UninitializedValues.cpp and UninitValsDiagReporter): a scalar local declared with no
%% value, followed over the function's paths. Its state is u, nothing stored on any path, i, stored on each, or m(Cs), stored on some: Cs
%% are the branches b(Kind, Line, TF, D, Order) at whose edge it was u and from which the use is reached whatever follows (D of 0; a region that
%% one more branch guards adds one, taken back where both its arms meet again). A use in u is `variable 'a' is uninitialized when used
%% here [-Wuninitialized]', one in m(Cs) `variable 'a' is used uninitialized whenever 'if' condition is false [-Wsometimes-uninitialized]'
%% for each such branch, each with its notes; the first use of the surest kind alone, the variables in the order that clang meets their
%% uses, its blocks from the last to the first. A loop's and a switch's edges name no branch, as clang names none there; a function with a
%% label or a setjmp says nothing.
wx_uninit(Body0) :- ( wx_on(uninitialized) -> true ; wx_on('sometimes-uninitialized') ), !, ( ccl_lang(cpp) -> wx_unsplice(Body0, Body) ; Body = Body0 ),
    (   ( ck_sub_term(label(_, _, _), Body) ; ck_sub_term(goto(_, _), Body) ; ck_sub_term(call(id(F), _), Body), memberchk(F, [setjmp, '_setjmp', sigsetjmp, '__sigsetjmp', vfork]) ) -> true
    ;   nb_setval('$wx_uses', []), nb_setval('$wx_self', none), nb_setval('$wx_blk', 0), nb_setval('$wx_ln', 0), nb_setval('$wx_mute', 0), nb_setval('$wx_key', 0), nb_setval('$wx_sw', none), wu_s(Body, l([]), _, k([], []), _), nb_getval('$wx_uses', Us0), wu_report(Us0) ).
wx_uninit(_).
%% ... the states: `dead' where no path comes, l(Vs) with v(Name, Key, Value) each; Key tells two variables of one name
wu_get(l(Vs), N, V) :- member(v(N, _, V0), Vs), !, V = V0.
wu_set(l(Vs0), N, V, l(Vs)) :- wu_set_(Vs0, N, V, Vs), !.
wu_set(S, _, _, S).
wu_set_([v(N, K, _)|Vs], N, V, [v(N, K, V)|Vs]) :- !.
wu_set_([X|Vs0], N, V, [X|Vs]) :- wu_set_(Vs0, N, V, Vs).
wu_block :- nb_getval('$wx_blk', B0), B is B0 + 1, nb_setval('$wx_blk', B).
%% ... entering a region that a branch guards, and two arms that meet: How is h(As, Bs), the edges of each arm's side (wu_edges/6), or none
%% (wu_in/3 has the state before the branch's condition too: an edge that the condition's own `&&' or `||' made leads straight to the arm)
wu_in(_, dead, dead) :- !.
wu_in(S, l(Vs0), l(Vs)) :- findall(v(N, K, V), ( member(v(N, K, V0), Vs0), ( S = l(Ws), memberchk(v(N, K, m(Old)), Ws) -> true ; Old = [] ), wu_deeper(V0, Old, V) ), Vs).
wu_deeper(m(Cs0), Old, m(Cs)) :- !, findall(b(K, L, T, D, Q), ( member(b(K, L, T, D0, Q), Cs0), ( memberchk(b(K, L, T, D0, Q), Old) -> D is D0 + 1 ; D = D0 ) ), Cs).
wu_deeper(V, _, V).
wu_join(dead, S0, _, S) :- !, wu_strand(S0, S).
wu_join(S0, dead, _, S) :- !, wu_strand(S0, S).
wu_join(l(As), l(Bs), How, l(Vs)) :- findall(v(N, K, V), ( member(v(N, K, A), As), memberchk(v(N, K, B), Bs), wu_meet(A, B, How, V) ), Vs).
wu_strand(dead, dead) :- !.   % one arm alone goes on: the branches before it lead no more to what follows for sure
wu_strand(l(Vs0), l(Vs)) :- findall(v(N, K, V), ( member(v(N, K, V0), Vs0), ( V0 = m(Cs0) -> findall(b(Kd, L, T, 0, Q), member(b(Kd, L, T, 0, Q), Cs0), Cs), V = m(Cs) ; V = V0 ) ), Vs).
wu_meet(i, i, _, i) :- !.
wu_meet(u, u, _, u) :- !.
wu_meet(A, B, How, m(Cs)) :- wu_causes(A, How, 1, Ca), wu_causes(B, How, 2, Cb), findall(b(K, L, T, 0, Q), ( member(b(K, L, T, 0, Q), Ca) ; member(b(K, L, T, 0, Q), Cb) ), C0),
    findall(b(K, L, T, D, Q), ( member(b(K, L, T, D1, Q), Ca), D1 > 0, memberchk(b(K, L, T, D1, Q), Cb), D is D1 - 1 ), C1), append(C0, C1, Cs).
wu_causes(i, _, _, []).
wu_causes(m(Cs), _, _, Cs).
wu_causes(u, h(Ta, Tb), W, Es) :- !, ( W =:= 1 -> Es = Ta ; Es = Tb ).
wu_causes(u, _, _, []).
wu_plain(S, S) :- S == dead, !.   % past a loop: no branch before it is named
wu_plain(l(Vs0), l(Vs)) :- findall(v(N, K, V), ( member(v(N, K, V0), Vs0), ( V0 = m(_) -> V = m([]) ; V = V0 ) ), Vs).
wu_use(N, S, How) :- ( nb_getval('$wx_mute', 0), S = l(Vs), member(v(N, K, V), Vs) -> ( V == u -> R = always ; V = m([_|_]) -> V = m(Cs), findall(Q-b(Kd, L, T), member(b(Kd, L, T, 0, Q), Cs), R0), ( R0 == [] -> R = none ; R = R0 ) ; R = none ),
      ( R == none -> true ; nb_getval('$wx_blk', B), nb_getval('$wx_ln', L1), nb_getval('$wx_uses', Us), nb_setval('$wx_uses', [use(N, K, How, R, B, L1)|Us]) ) ; true ).
%% ---- the statements: wu_s(Statement, State, State after, k(Breaks, Continues) before and after)
wu_s(_, dead, dead, K, K) :- !.
wu_s(block(Is), S0, S, K0, K) :- !, wu_is(Is, S0, S1, K0, K), wu_leave(S0, S1, S).
wu_s(expr(L, E), S0, S, K, K) :- !, wu_ln(L), wu_e(E, S0, S).
wu_s(return(L, E), S0, dead, K, K) :- !, wu_ln(L), wu_e(E, S0, S1), wu_ret(S1), wu_block.
wu_s(return(_), S0, dead, K, K) :- !, wu_ret(S0), wu_block.
wu_s(break(_), S, dead, k(Bs, Cs), k([S|Bs], Cs)) :- !, wu_block.
wu_s(continue(_), S, dead, k(Bs, Cs), k(Bs, [S|Cs])) :- !, wu_block.
wu_s(if(L, C, A, B), S0, S, K0, K) :- !, wu_ln(L), wu_edges(C, 'if', L, Ets, Efs), wu_c(C, S0, T0, F0), wu_block, wu_in(S0, T0, T1), wu_in(S0, F0, F1), wu_arm(A, T1, T2, K0, K1), wu_block, ( B == none -> F2 = F1, K = K1 ; wu_arm(B, F1, F2, K1, K), wu_block ),
    ( T0 == dead -> wu_out(F2, S) ; F0 == dead -> wu_out(T2, S) ; wu_join(T2, F2, h(Ets, Efs), S) ).
wu_s(while(L, C, B), S0, S, K0, K0) :- !, wu_loop(L, C, none, B, pre, S0, S).
wu_s(for(L, I, C, St, B), S0, S, K0, K0) :- !, wu_ln(L), ( I = decl(_, Vs) -> wu_vars(L, Vs, S0, S1) ; I == none -> S1 = S0 ; I = expr(_, IE) -> wu_e(IE, S0, S1) ; wu_e(I, S0, S1) ), wu_loop(L, C, St, B, pre, S1, S2), wu_leave(S0, S2, S).
wu_s(do(L, B, C), S0, S, K0, K0) :- !, wu_loop(L, C, none, B, post, S0, S).
wu_s(switch(L, E, B), S0, S, K0, K) :- !, wu_ln(L), wu_e(E, S0, S1), wu_block, wu_plain(S1, S2), K0 = k(Bs0, Cs0), nb_getval('$wx_sw', Sw0), nb_setval('$wx_sw', S2), wu_s(B, S2, S3, k([], Cs0), k(Bs, Cs)), nb_setval('$wx_sw', Sw0), K = k(Bs0, Cs), wu_block,
    ( wu_has_default(B) -> Js = [S3|Bs] ; Js = [S3, S2|Bs] ), wu_joins(Js, dead, S4), wu_plain(S4, S).
wu_s(case(_, _, X), S0, S, K0, K) :- !, wu_label(S0, S1), wu_s(X, S1, S, K0, K).
wu_s(case_range(_, _, _, X), S0, S, K0, K) :- !, wu_label(S0, S1), wu_s(X, S1, S, K0, K).
wu_s(default(_, X), S0, S, K0, K) :- !, wu_label(S0, S1), wu_s(X, S1, S, K0, K).
wu_s(declaration(L, Sto, _, Vs), S0, S, K, K) :- !, wu_ln(L), ( memberchk(Sto, [static, extern]) -> S = S0 ; wu_vars(L, Vs, S0, S) ).
wu_s(gnu_asm(_, X), S0, S, K, K) :- !, wu_asm(X, S0, S).
wu_s(typedef(_, _), S, S, K, K) :- !.
wu_s(empty, S, S, K, K) :- !.
wu_s(goto(_, _), _, dead, K, K) :- !, wu_block.
wu_s(X, S0, S, K, K) :- wu_e(X, S0, S).
wu_ret(S) :- ( nb_current('$wx_self', N), N \== none -> nb_getval('$wx_rets', Rs), nb_setval('$wx_rets', [S|Rs]) ; true ).   % (wx_recursion/2)
wu_ln(L) :- ( integer(L) -> nb_setval('$wx_ln', L) ; true ).
wu_is([], S, S, K, K).
wu_is([I|Is], S0, S, K0, K) :- ( S0 == dead, \+ wu_labelled(I) -> S1 = dead, K1 = K0 ; S0 == dead -> wu_s_at(I, S1, K0, K1) ; wu_s(I, S0, S1, K0, K1) ), wu_is(Is, S1, S, K1, K).
wu_labelled(I) :- compound(I), functor(I, F, _), memberchk(F, [case, default, case_range]).
wu_s_at(I, S, K0, K) :- wu_label(dead, S0), I =.. As, last(As, X), wu_s(X, S0, S, K0, K).
wu_label(S0, S) :- nb_current('$wx_sw', Sw), Sw = l(_), !, wu_block, ( S0 == dead -> S = Sw ; wu_grow(S0, Sw, S0a, Sw1), wu_join(S0a, Sw1, none, S1), wu_plain(S1, S) ).
wu_label(S, S).
wu_grow(l(As), l(Bs), l(As1), l(Bs)) :- findall(v(N, K, V), ( member(v(N, K, V), As), memberchk(v(N, K, _), Bs) ), As1).
%% ... the variables of a scope go at its end
wu_leave(_, dead, dead) :- !.
wu_leave(l(Vs0), l(Vs1), l(Vs)) :- length(Vs0, N), length(Vs1, N1), D is N1 - N, ( D > 0 -> length(Pre, D), append(Pre, Vs, Vs1) ; Vs = Vs1 ).
wu_vars(_, [], S, S).
wu_vars(L, [var(N, T, I)|Vs], S0, S) :- ( I == none -> S1 = S0, V = u ; I = id(M), M == N -> S1 = S0, V = i, ( wu_scalar(T) -> wu_self(N, L) ; true ) ; wu_e(I, S0, S1), V = i ),
    ( S1 = l(As), atom(N), wu_scalar(T), \+ ck_sub_term(cleanup(_), T) -> nb_getval('$wx_key', K0), K is K0 + 1, nb_setval('$wx_key', K), S2 = l([v(N, K-L, V)|As]) ; S1 = l(As), atom(N) -> S2 = l([v(N, 0-L, i)|As]) ; S2 = S1 ), wu_vars(L, Vs, S2, S).
wu_vars(L, [_|Vs], S0, S) :- wu_vars(L, Vs, S0, S).
wu_scalar(T) :- catch(ccl_resolve_type(T, R), _, fail), ( R = ptr(_, _) -> true ; R = base(_, Ss), \+ ( member(X, Ss), compound(X), functor(X, F, _), memberchk(F, [struct, union]) ) ).
wu_self(N, L) :- ( nb_getval('$wx_mute', 0) -> nb_getval('$wx_blk', B), nb_getval('$wx_uses', Us), nb_setval('$wx_uses', [use(N, self-L, self, always, B, L)|Us]) ; true ).
%% ... a loop: its body walked once with no word for what it leaves, then over the join of the two
wu_loop(L, C, St, B, Kd, S0, S) :- wu_plain(S0, S1), nb_getval('$wx_mute', M0), M1 is M0 + 1, nb_setval('$wx_mute', M1), wu_pass(L, C, St, B, Kd, S1, Bk0, _), nb_setval('$wx_mute', M0),
    wu_join2(S1, Bk0, S2), wu_pass(L, C, St, B, Kd, S2, _, S3), wu_plain(S3, S).
wu_join2(S, dead, S) :- !.
wu_join2(l(As), S, l(Vs)) :- S = l(Bs), findall(v(N, K, V), ( member(v(N, K, A), As), ( memberchk(v(N, K, X), Bs) -> wu_meet(A, X, none, V) ; V = A ) ), Vs).
wu_pass(L, C, St, B, pre, S0, Back, Out) :- wu_ln(L), wu_block, ( C == none -> T = S0, F = dead ; wu_c(C, S0, T, F) ), wu_block, wu_arm(B, T, S1, k([], []), k(Bs, Cs)), wu_block, wu_joins([S1|Cs], dead, S2), ( S2 == dead -> Back = dead ; St == none -> Back = S2 ; wu_ln(L), wu_e(St, S2, Back) ), wu_joins([F|Bs], dead, Out), wu_block.
wu_pass(_, C, _, B, post, S0, Back, Out) :- wu_block, wu_arm(B, S0, S1, k([], []), k(Bs, Cs)), wu_joins([S1|Cs], dead, S2), wu_block, ( S2 == dead -> Back = dead, F = dead ; wu_c(C, S2, Back, F) ), wu_joins([F|Bs], dead, Out), wu_block.
wu_joins([], S, S).
wu_joins([X|Xs], S0, S) :- ( X == dead -> S1 = S0 ; S0 == dead -> S1 = X ; wu_trim(X, S0, X1, S01), wu_join(X1, S01, none, S1) ), wu_joins(Xs, S1, S).
wu_trim(l(As), l(Bs), l(As1), l(Bs1)) :- findall(v(N, K, V), ( member(v(N, K, V), As), memberchk(v(N, K, _), Bs) ), As1), findall(v(N, K, V), ( member(v(N, K, V), Bs), memberchk(v(N, K, _), As) ), Bs1).
wu_arm(X, S0, S, K0, K) :- ( S0 == dead -> S = dead, K = K0 ; wu_s(X, S0, S, K0, K) ).
wu_out(dead, dead) :- !.
wu_out(l(Vs0), l(Vs)) :- findall(v(N, K, V), ( member(v(N, K, V0), Vs0), ( V0 = m(Cs0) -> findall(b(Kd, L, T, D, Q), ( member(b(Kd, L, T, D0, Q), Cs0), ( D0 > 0 -> D is D0 - 1 ; D = 0 ) ), Cs), V = m(Cs) ; V = V0 ) ), Vs).
wu_has_default(B) :- B = block(Is), member(I, Is), wu_default_in(I), !.
wu_default_in(default(_, _)).
wu_default_in(case(_, _, X)) :- wu_default_in(X).
%% ---- the expressions, in C's order of clang's CFG: the operands from the left, a name's value a use of it
%% ... the edges of a condition to its two sides, each by the operator or the statement that ends its block: `if (k && m)' is false by the
%% `&&' after k and by the `if' after m, a later one in the text the first in clang's words
wu_edges(C, K, L, Ts, Fs) :- nb_getval('$wx_blk', B), wu_ed(C, K, p, L, B, _, Ts, Fs).
wu_ed(not(X), K, Sg, L, Q0, Q, Ts, Fs) :- !, ( Sg == p -> S1 = n ; S1 = p ), wu_ed(X, K, S1, L, Q0, Q, Fs, Ts).   % the side is the statement's own: `!k' false
wu_ed(bin('&&', A, B), K, Sg, L, Q0, Q, Ts, Fs) :- !, wu_ed(A, '&&', p, L, Q0, Q1, _, F1), wu_ed(B, K, Sg, L, Q1, Q, Ts, F2), append(F1, F2, Fs).
wu_ed(bin('||', A, B), K, Sg, L, Q0, Q, Ts, Fs) :- !, wu_ed(A, '||', p, L, Q0, Q1, T1, _), wu_ed(B, K, Sg, L, Q1, Q, T2, Fs), append(T1, T2, Ts).
wu_ed(_, K, Sg, L, Q0, Q, [b(K, L, T, 0, Q0)], [b(K, L, F, 0, Q0)]) :- ( Sg == p -> T = true, F = false ; T = false, F = true ), Q is Q0 + 1.
wu_c(E, S0, T, F) :- ( S0 == dead -> T = dead, F = dead ; wx_const_val(E, V) -> wu_e(E, S0, S1), ( V =\= 0 -> T = S1, F = dead ; T = dead, F = S1 )
    ;   E = not(X) -> wu_c(X, S0, F, T) ; E = bin('&&', A, B) -> nb_getval('$wx_ln', L), wu_edges(A, '&&', L, _, Ea), wu_c(A, S0, T1, F1), wu_block, wu_in(S0, T1, T2), wu_in(S0, F1, F2), wu_c(B, T2, T3, F3), wu_block, ( T1 == dead -> T = dead, F = F1 ; wu_out(T3, T), wu_join(F3, F2, h([], Ea), F) )
    ;   E = bin('||', A, B) -> nb_getval('$wx_ln', L), wu_edges(A, '||', L, Eb, _), wu_c(A, S0, T1, F1), wu_block, wu_in(S0, T1, T2), wu_in(S0, F1, F2), wu_c(B, F2, T3, F3), wu_block, ( F1 == dead -> F = dead, T = T1 ; wu_out(F3, F), wu_join(T2, T3, h(Eb, []), T) )
    ;   wu_e(E, S0, S1), T = S1, F = S1 ).
wu_e(_, dead, dead) :- !.
wu_e(E, S, S) :- var(E), !.
wu_e(id(N), S, S) :- !, wu_use(N, S, value).
wu_e(E, S, S) :- atomic(E), !.
wu_e(assign('=', id(N), V), S0, S) :- !, wu_e(V, S0, S1), wu_set(S1, N, i, S).
wu_e(assign(_, id(N), V), S0, S) :- !, wu_e(V, S0, S1), wu_use(N, S1, value), wu_set(S1, N, i, S).
wu_e(addr(id(N)), S0, S) :- !, wu_set(S0, N, i, S).
wu_e(cast(T, id(N)), S, S) :- catch(ccl_resolve_type(T, base(_, [void])), _, fail), atom(N), !.
wu_e(E, S, S) :- functor(E, F, _), memberchk(F, [sizeof, sizeof_type, sizeof_expr, alignof, alignof_type, typeof, generic, str, int, chr, float]), !.
wu_e(comma(A, B), S0, S) :- !, wu_e(A, S0, S1), wu_e(B, S1, S).
wu_e(cond(C, A, B), S0, S) :- !, nb_getval('$wx_ln', L), wu_edges(C, '?:', L, Ets, Efs), wu_c(C, S0, T0, F0), wu_block, wu_in(S0, T0, T1), wu_in(S0, F0, F1), wu_e(A, T1, T2), wu_block, wu_e(B, F1, F2), wu_block, ( T0 == dead -> wu_out(F2, S) ; F0 == dead -> wu_out(T2, S) ; wu_join(T2, F2, h(Ets, Efs), S) ).
wu_e(bin(Op, A, B), S0, S) :- memberchk(Op, ['&&', '||']), !, wu_c(bin(Op, A, B), S0, T, F), wu_joins([T, F], dead, S).
wu_e(stmt_expr(B), S0, S) :- !, nb_getval('$wx_ln', L), wu_s(B, S0, S, k([], []), _), nb_setval('$wx_ln', L).
wu_e(call(F, As), S0, S) :- !, ( F = id(_) -> S1 = S0 ; wu_e(F, S0, S1) ), wu_args(As, F, 0, S1, S20), ( F = id(FN), nb_current('$wx_self', Me), FN == Me -> wu_set(S20, '$self', i, S2) ; S2 = S20 ), ( F = id(N), atom(N), catch(( ccl_declared(N, FT), ccl_noreturn_type(FT) ), _, fail) -> S = dead ; S = S2 ).
wu_e(init(Is), S0, S) :- !, wu_items(Is, S0, S).
wu_e(compound_lit(_, I), S0, S) :- !, wu_e(I, S0, S).
wu_e(E, S0, S) :- is_list(E), !, wu_l(E, S0, S).
wu_e(E, S0, S) :- E =.. [F|Xs], ( memberchk(F, [cast]) -> Xs = [_|Ys] ; Ys = Xs ), wu_l(Ys, S0, S).
wu_l([], S, S).
wu_l([X|Xs], S0, S) :- wu_e(X, S0, S1), wu_l(Xs, S1, S).
wu_items([], S, S).
wu_items([I|Is], S0, S) :- ( I = item(_, V) -> wu_e(V, S0, S1) ; S1 = S0 ), wu_items(Is, S1, S).
%% ... an argument `&x' of a parameter that points to a const object reads x, clang's word of its own
wu_args([], _, _, S, S).
wu_args([A|As], F, I, S0, S) :- ( A = addr(id(N)), F = id(Fn), atom(Fn), wu_const_param(Fn, I) -> wu_use(N, S0, const), wu_set(S0, N, i, S1) ; wu_e(A, S0, S1) ), I1 is I + 1, wu_args(As, F, I1, S1, S).
wu_const_param(Fn, I) :- catch(( ccl_declared(Fn, T), ccl_resolve_type(T, fn(_, Ps, _)), nth0(I, Ps, P), arg(1, P, PT), ccl_resolve_type(PT, ptr(_, E0)), ( ccl_resolve_type(E0, base(Q, S0)) -> S0 \== [void] ; fail ), ( memberchk(const, Q) -> true ; E0 = base(Q0, _), memberchk(const, Q0) ) ), _, fail), !.
wu_asm(X, S0, S) :- findall(N, ( ck_sub_term(op(_, C, id(N)), X), atom(C), sub_atom(C, 0, 1, _, O), memberchk(O, ['=', '+']) ), Ns), wu_inits(Ns, S0, S).
wu_inits([], S, S).
wu_inits([N|Ns], S0, S) :- wu_set(S0, N, i, S1), wu_inits(Ns, S1, S).
%% ---- the words
wu_report(Us0) :- reverse(Us0, Us1), findall(k(B1, I)-U, ( nth1(I, Us1, U), U = use(_, _, _, _, B, _), B1 is -B ), Ks0), keysort(Ks0, Ks), findall(K, member(_-use(_, K, _, _, _, _), Ks), Vs0), wu_uniq(Vs0, [], Vs), forall(member(K, Vs), wu_var(K, Us1)).
wu_uniq([], _, []).
wu_uniq([X|Xs], Seen, Ys) :- ( memberchk(X, Seen) -> Ys = Ys1 ; Ys = [X|Ys1] ), wu_uniq(Xs, [X|Seen], Ys1).
wu_var(K, Us) :- ( member(U, Us), U = use(N, K, H, always, _, L), H \== const -> true ; member(U, Us), U = use(N, K, H, always, _, L) -> true ; member(U, Us), U = use(N, K, H, _, _, L) ), U = use(_, _, _, R, _, _), K = _-DL, wx_line(DL, N, DL1),
    (   H == self -> wu_word(L, uninitialized, ['variable \'', N, '\' is uninitialized when used within its own initialization'], [])
    ;   R == always -> wu_note(N, DL1, Nt), wu_word(L, uninitialized, ['variable \'', N, '\' is uninitialized when used here'], Nt)
    ;   sort(R, R0), reverse(R0, R2), findall(X, member(_-X, R2), R1), wu_branches(R1, N, L, DL1, yes) ).
wu_note(N, L, [n(L, W)]) :- atomic_list_concat(['initialize the variable \'', N, '\' to silence this warning'], W).
wu_branches([], _, _, _, _).
wu_branches([b(K, BL, T)|Bs], N, L, DL, _) :- ( T == true -> F = false ; F = true ), atomic_list_concat(['remove the \'', K, '\' if its condition is always ', F], W2), ( Bs == [] -> wu_note(N, DL, Nt) ; Nt = [] ),
    wu_word(BL, 'sometimes-uninitialized', ['variable \'', N, '\' is used uninitialized whenever \'', K, '\' condition is ', T], [n(L, 'uninitialized use occurs here'), n(BL, W2)|Nt]), wu_branches(Bs, N, L, DL, no).
wu_word(L, G, Ps, Ns) :- ( wx_on(G) -> atomic_list_concat(Ps, W), atomic_list_concat([' [-W', G, ']'], Fl), ir_warn_at(L, held(W, Fl, Ns)) ; true ).
%% ---- THE QUALIFIERS OF A RETURN TYPE (clang's diagnoseRedundantReturnTypeQualifiers, `const int f(void);'): of each function type that the
%% program writes, at the first qualifier's line, but one that a typedef gives
wx_item(I) :- ( ccl_lang(cpp) -> true ; nb_current('$wx_timed', [_|_]) ), compound(I), arg(1, I, TL), integer(TL), wx_timed_say(TL), fail.
wx_item(declare(L, _)) :- ccl_lang(cpp), wx_class_words(L), fail.
wx_item(I) :- ccl_lang(c), wx_on('array-parameter'), wx_ap(I), fail.
wx_item(function(L, _, RT, N, Ps, V, _)) :- atom(N), !, ( ck_library_fn(N) -> true ; ir_dep_file(L, ( ( V == q(false, [noproto]), Ps == [] -> wx_line(L, N, L1), wx_say(L1, 'strict-prototypes', ['a function declaration without a prototype is deprecated in all versions of C']) ; true ), wx_ret_quals(L, RT), wx_type_quals(L, Ps), wx_vla_words(L, N, fn(RT, Ps, V)) )) ).
wx_item(declaration(L, Sto, B, Vs)) :- !, ( member(var(N, _, _), Vs), atom(N), ck_library_fn(N) -> true ; ir_dep_file(L, wx_quals(L, B, Vs)) ), ( Sto == none, wx_on('missing-variable-declarations') -> forall(( member(var(N1, T, I), Vs), I \== none, atom(N1), \+ catch(ccl_resolve_type(T, fn(_, _, _)), _, fail) ), ( nb_setval('$ir_gname', N1), wx_no_extern(N1, none, L, now) )), nb_setval('$ir_gname', none) ; true ).
wx_item(declare(L, B)) :- !, ir_dep_file(L, wx_quals(L, B, [])).
wx_item(typedef(L, Vs)) :- !, ( member(var(N, _, _), Vs), atom(N), ck_library_fn(N) -> true ; ir_dep_file(L, wx_quals(L, none, Vs)) ).
wx_item(_).
%% ... an object of the file that other units see with no `extern' declaration before it: one with an initializer at its place, a tentative one at the
%% unit's end, after every other word
wx_no_extern(N, P, L, How) :- nb_getval('$wx_globals', Gs), reverse(Gs, Rs), ( append(Bf, [g(N, _, L, none)|_], Rs), \+ memberchk(g(N, _, _, extern), Bf) -> wx_line(L, N, L1), atomic_list_concat(['no previous extern declaration for non-static variable \'', N, '\''], W), Nt = [n(L, 'declare \'static\' if the variable is not intended to be used outside of this translation unit')],
      X = say(W, ' [-Wmissing-variable-declarations]', Nt), ( How == now -> nb_setval('$ir_gline', L1), ir_warn(X) ; nb_getval('$ir_warnings', Ws), nb_setval('$ir_warnings', [w(uend(X), P, L1)|Ws]) ) ; true ).
wx_tentatives(Ps) :- ( wx_on('missing-variable-declarations') -> findall(N-t(P, L), ( member(it(P, declaration(L, none, _, Vs)), Ps), member(var(N, T, none), Vs), atom(N), \+ catch(ccl_resolve_type(T, fn(_, _, _)), _, fail), \+ ( member(it(_, declaration(_, _, _, Vs2)), Ps), member(var(N, _, I2), Vs2), I2 \== none ) ), Ts), wx_firsts(Ts, [], Ns), forall(member(N, Ns), ( findall(X, member(N-X, Ts), Xs), last(Xs, t(P, L)), nb_setval('$wx_in', P), wx_no_extern(N, P, L, end) )), nb_setval('$wx_in', none) ; true ).
wx_firsts([], _, []).
wx_firsts([N-_|Ts], Seen, Ns) :- ( memberchk(N, Seen) -> Ns = Ns1 ; Ns = [N|Ns1] ), wx_firsts(Ts, [N|Seen], Ns1).
wx_quals(L, B, Vs) :- ( wx_on('ignored-qualifiers') -> true ; wx_on('strict-prototypes') -> true ; wx_on(vla) -> true ; ccl_lang(cpp), wx_on('vla-cxx-extension') ), !, forall(member(var(VN, VT, _), Vs), wx_vla_words(L, VN, VT)), ( B = base(_, _), ck_sub_term(member(_, _, _), B) -> findall(MT, ( ck_sub_term(M, B), compound(M), M = member(MT, _, _) ), MTs), forall(member(MT, MTs), wx_type_quals(L, MT)) ; true ), forall(member(var(N, T, _), Vs), ( ( atom(N) -> wx_line(L, N, L1) ; L1 = L ), nb_setval('$wx_nl', L1), wx_type_quals(L, T) )), nb_setval('$wx_nl', none).
wx_quals(_, _, _).
wx_type_quals(_, T) :- ( var(T) ; atomic(T) ), !.
wx_type_quals(L, fn(RT, Ps, V)) :- !, ( V == q(false, [noproto]) -> ( nb_current('$wx_nl', L1), integer(L1) -> true ; L1 = L ), wx_say(L1, 'strict-prototypes', ['a function declaration without a prototype is deprecated in all versions of C']) ; true ), wx_ret_quals(L, RT), wx_type_quals(L, Ps).
wx_type_quals(L, [X|Xs]) :- !, wx_type_quals(L, X), wx_type_quals(L, Xs).
wx_type_quals(L, ptr(_, T)) :- !, wx_type_quals(L, T).
wx_type_quals(L, arr(_, T)) :- !, wx_type_quals(L, T).
wx_type_quals(L, P) :- ( P = param(T, _) ; P = param(T, _, _) ), !, wx_type_quals(L, T).
wx_type_quals(_, _).
wx_ret_quals(L, RT) :- ( wx_on('ignored-qualifiers'), ( RT = base(Q, _) ; RT = ptr(Q, _) ), is_list(Q), \+ ( ccl_lang(cpp), RT = base(_, _), catch(ccl_resolve_type(RT, base(_, [S])), _, fail), compound(S), functor(S, SF, _), memberchk(SF, [struct, union, class]) ), findall(W, ( member(W, [const, volatile, restrict, '_Atomic']), memberchk(W, Q), \+ ( W == '_Atomic', wx_atomic_spec(L) ) ), Ws), Ws \== []
    -> ( member(W0, [const, '__const', '__const__', volatile, '__volatile__', restrict, '__restrict', '_Atomic']), wx_line(L, W0, L1), wx_toks(Ts), memberchk(tok(id, W0, L1), Ts) -> true ; L1 = L ),
       atomic_list_concat(Ws, ' ', WT), ( Ws = [_] -> S = '\' type qualifier on return type has no effect' ; S = '\' type qualifiers on return type have no effect' ), wx_say(L1, 'ignored-qualifiers', ['\'', WT, S]) ; true ),
    wx_type_quals(L, RT).
%% ... `_Atomic(T)' is a specifier and no qualifier
wx_atomic_spec(L) :- wx_file_toks(Ts), wx_from(Ts, L, Ts1), append(_, [tok(_, '_Atomic', _)|R], Ts1), !, R = [tok(p, '(', _)|_].
%% ---- AN EXPRESSION'S OWN WORDS, at its lowering
wx_expr(bin(Op, A, B)) :- memberchk(Op, ['+', '-']), ( wx_null_ptr(A, TA) -> true ; TA = none ), ( wx_null_ptr(B, TB) -> true ; TB = none ), \+ ( TA == none, TB == none ), !,   % arithmetic on a null pointer (checkArithmeticNull's kin)
    (   Op == '-', ( TA \== none, ( TB \== none ; wx_pointer(B) ) ; TA == none, wx_pointer(A) ) -> ( ccl_lang(cpp) -> \+ ( TA \== none, TB \== none ), H = 'may have' ; H = has ), forall(( member(T, [TA, TB]), T \== none ), ( nb_getval('$ir_line', L), wu_word(L, 'null-pointer-subtraction', ['performing pointer subtraction with a null pointer ', H, ' undefined behavior'], []) ))   % null less null is C++'s ([expr.add]/7)
    ;   ( TA \== none -> T = TA, X = B ; T = TB, X = A ), \+ ( ccl_lang(cpp), wx_const_val(X, 0) ), ( Op == '+', T = ptr(_, E), ccl_resolve_type(E, base(_, [char])) -> wx_say1('gnu-null-pointer-arithmetic', ['arithmetic on a null pointer treated as a cast from integer to pointer is a GNU extension'])
        ;   ( ccl_lang(cpp) -> Q = ' if the offset is nonzero' ; Q = '' ), wx_say1('null-pointer-arithmetic', ['performing pointer arithmetic on a null pointer has undefined behavior', Q]) ) ).
wx_expr(bin(Op, A, B)) :- memberchk(Op, ['&', '|']), wx_on('bitwise-instead-of-logical'), ir_known_bool(A), ir_known_bool(B), wx_effect(A), wx_effect(B), !, nb_getval('$ir_line', L), atomic_list_concat(['use of bitwise \'', Op, '\' with boolean operands'], W), ir_warn(say(W, ' [-Wbitwise-instead-of-logical]', [n(L, 'cast one or both operands to int to silence this warning')])).
wx_expr(E) :- ccl_lang(cpp), ( E = assign('=', _, _) ; E = call(_, _) ), nb_getval('$ir_line', L), wx_dc_expr(E, L), fail.
wx_expr(cast(T, X)) :- wx_on('cast-function-type-mismatch'), ccl_resolve_type(T, ptr(_, F0)), ccl_resolve_type(F0, F), F = fn(_, _, _), ccl_type_of(X, XT), ( ccl_resolve_type(XT, ptr(_, G0)) -> ccl_resolve_type(G0, G) ; ccl_resolve_type(XT, G) ), G = fn(_, _, _), !,
    ( wx_fn_fits(G, F) -> true ; ( XT = fn(_, _, _) -> ST0 = ptr([], XT) ; ST0 = XT ), ir_type_aka(ST0, ST), ir_type_aka(T, TT), wx_say1('cast-function-type-mismatch', ['cast from \'', ST, '\' to \'', TT, '\' converts to incompatible function type']) ).
wx_expr(E) :- wx_expr_more(E), !.
wx_expr(_).
%% ... a cast that takes a qualifier of the pointee away, or asks more alignment than the pointee's
wx_expr_more(cast(T, X)) :- ( wx_on('cast-qual') -> true ; wx_on('cast-align') ), ccl_resolve_type(T, ptr(_, TP)), ccl_type_of(X, XT0), ( ccl_resolve_type(XT0, arr(_, XP)) -> XT = ptr([], XP) ; ccl_resolve_type(XT0, ptr(_, XP)), XT = XT0 ), ccl_resolve_type(TP, TR), ccl_resolve_type(XP, XR),
    ( TR \= fn(_, _, _), XR \= fn(_, _, _), wx_quals_of(XR, Q0), wx_quals_of(TR, Q1), subtract(Q0, Q1, Ds), Ds \== [] -> ( Ds = [D] -> atom_concat(D, ' qualifier', DT) ; DT = 'const and volatile qualifiers' ), wx_cast_texts(XT, T, ST, TT), wx_say1('cast-qual', ['cast from \'', ST, '\' to \'', TT, '\' drops ', DT]) ; true ),
    ( X \= addr(_), \+ ccl_null_constant(X), TR \= fn(_, _, _), XR \= fn(_, _, _), XR \= base(_, [void]), TR \= base(_, [void]), catch(ccl_size_align(TR, _, A1), _, fail), catch(ccl_size_align(XR, _, A0), _, fail), integer(A0), integer(A1), A1 > A0
      -> wx_cast_texts(XT, T, ST1, TT1), wx_say1('cast-align', ['cast from \'', ST1, '\' to \'', TT1, '\' increases required alignment from ', A0, ' to ', A1]) ; true ).
wx_expr_more(bin(Op, A, B)) :- memberchk(Op, ['+', '-']), !, ( wx_odd_pointee(A, W0) -> ( wx_odd_pointee(B, W1) -> N = 'pointers to ', ( W0 == W1 -> W = W0 ; atom_concat('the function type ', F1, W1), atomic_list_concat([W0, ' and ', F1], W2), atom_concat('the function type', R2, W2), atom_concat('the function types', R2, W) ) ; N = 'a pointer to ', W = W0 ) ; wx_odd_pointee(B, W), N = 'a pointer to ' ), wx_say1('gnu-pointer-arith', ['arithmetic on ', N, W, ' is a GNU extension']).
wx_expr_more(E) :- ( E =.. [F, A], memberchk(F, [preinc, predec, postinc, postdec]) ; E = assign(Op, A, _), memberchk(Op, ['+=', '-=']) ), wx_odd_pointee(A, W), wx_say1('gnu-pointer-arith', ['arithmetic on a pointer to ', W, ' is a GNU extension']).
%% ... a floating comparison (CheckFloatComparison), at its operands' lowering (ir_cmp_more/5)
wx_float_eq(Op, A, TA, B, TB) :- ( memberchk(Op, ['==', '!=']), wx_on('float-equal'), ( ccl_is_float(TA) -> true ; ccl_is_float(TB) ), \+ A == B, \+ wx_exact_float(A), \+ wx_exact_float(B) -> wx_say1('float-equal', ['comparing floating point with == or != is unsafe']) ; true ).
wx_cast_texts(XT, T, ST, TT) :- ir_type_aka(XT, ST), ir_type_aka(T, TT).
wx_quals_of(arr(_, E), Q) :- !, wx_quals_of(E, Q).
wx_quals_of(T, Q) :- ( T = base(Q0, _) ; T = ptr(Q0, _) ), is_list(Q0), findall(X, ( member(X, [const, volatile]), memberchk(X, Q0) ), Q).
wx_odd_pointee(A, W) :- ccl_type_of(A, T), ccl_resolve_type(T, ptr(_, P0)), ccl_resolve_type(P0, P), ( P = base(_, [void]) -> W = void ; P = fn(_, _, _), ir_type_aka(P, F), atomic_list_concat(['the function type \'', F, '\''], W) ).
wx_exact_float(E) :- wx_strip_paren(E, X), ( X = float(F) -> number(F), ( F =:= integer(F) -> true ; Y is F * 1048576, Y =:= integer(Y) ) ; X = cast(base([], _), Y1), Y1 = float(_) -> wx_exact_float(Y1) ; compound(X), X = neg(Z) -> wx_exact_float(Z) ; wx_lit(X), X \= floatl(_), X \= floatf(_) ).
%% ... clang's __builtin_return_address and __builtin_frame_address of an outer frame
wx_frame(B, K) :- ( integer(K), K =\= 0 -> wx_say1('frame-address', ['calling \'', B, '\' with a nonzero argument is unsafe']) ; true ).
wx_say1(G, Ps) :- ( wx_on(G) -> atomic_list_concat(Ps, W), atomic_list_concat([' [-W', G, ']'], Fl), ir_warn(say(W, Fl, [])) ; true ).
wx_pointer(E) :- ccl_type_of(E, T), ccl_resolve_type(T, R), ( R = ptr(_, _) ; R = arr(_, _) ), !.
wx_null_ptr(E, R) :- E = cast(T, _), ccl_resolve_type(T, R), R = ptr(_, _), wx_strip(E, X), ( ccl_null_constant(X) -> true ; wx_const_val(X, 0), \+ wx_pointer(X) ), !.
wx_strip(cast(_, X), Y) :- !, wx_strip(X, Y).
wx_strip(X, X).
wx_effect(E) :- ck_sub_term(X, E), compound(X), functor(X, F, _), memberchk(F, [call, assign, preinc, predec, postinc, postdec]), !.
%% ... two function types that a cast takes for one another (checkCastFunctionType): `void (*)(void)' fits every one, a type of no prototype each
%% list of parameters, and else the results and the parameters are of one type, two integers of one size or two pointers
wx_fn_fits(G, F) :- ( member(X, [G, F]), X = fn(R, [], V), \+ ir_variadic(V), V \= q(false, [noproto]), ccl_resolve_type(R, base(_, [void])) -> true
    ;   G = fn(RG, PG, VG), F = fn(RF, PF, VF), wx_abi_like(RG, RF), ( VG = q(false, [noproto]) -> true ; VF = q(false, [noproto]) -> true ; wx_params_fit(PG, PF, VG, VF) ) ).
wx_params_fit([], [], _, _) :- !.
wx_params_fit([], [_|_], VG, _) :- !, ir_variadic(VG).
wx_params_fit([_|_], [], _, VF) :- !, ir_variadic(VF).
wx_params_fit([P|Ps], [Q|Qs], VG, VF) :- arg(1, P, TP), arg(1, Q, TQ), wx_abi_like(TP, TQ), wx_params_fit(Ps, Qs, VG, VF).
wx_abi_like(A, B) :- ccl_resolve_type(A, RA), ccl_resolve_type(B, RB), ( RA = ptr(_, _), RB = ptr(_, _) -> true ; wx_inty(RA), wx_inty(RB) -> ccl_size_of(RA, S), ccl_size_of(RB, S) ; wx_unq(RA, UA), wx_unq(RB, UB), UA == UB ), !.
wx_inty(R) :- ( ccl_is_integer(R) -> true ; R = base(_, [E]), compound(E), functor(E, enum, _) ).
wx_unq(base(_, S), base([], S)) :- !.
wx_unq(T, T).
%% ... a shift where a truth value stands, `if (a << 1)'
wx_shl_bool(E) :- ( wx_on('int-in-bool-context'), ccl_type_of(E, T), ccl_resolve_type(T, R), ir_signed(R) -> wx_say1('int-in-bool-context', ['converting the result of \'<<\' to a boolean; did you mean to compare with \'0\'?']) ; true ).
%% ---- A for WHOSE CONDITION'S VARIABLES THE LOOP CHANGES NOT (clang's CheckForLoopConditionalStatement): a condition of locals and constants alone,
%% none of them volatile or static, which the condition, the step and the body only read, with no break, return and goto in the body
wx_loop(L, C, St, B) :- ( wx_on('for-loop-analysis'), C \== none, wx_cond_vars(C, [], Vs0), reverse(Vs0, Vs), Vs \== [], length(Vs, K), \+ ( member(V, Vs), \+ wx_loop_local(V) ), \+ ck_sub_term_of([break, return, goto], B), \+ ( member(V, Vs), member(X, [C, St, B]), wx_changed(V, X) )
    -> wx_loop_names(K, Vs, Ns), atomic_list_concat(['variable', Ns, ' used in loop condition not modified in loop body'], W), ir_warn_at(L, say(W, ' [-Wfor-loop-analysis]', [])) ; true ).
ck_sub_term_of(Fs, T) :- ck_sub_term(X, T), nonvar(X), functor(X, F, _), memberchk(F, Fs), !.
wx_cond_vars(id(N), Vs0, Vs) :- !, atom(N), ( catch(ccl_enum_value(N, _), _, fail) -> Vs = Vs0 ; memberchk(N, Vs0) -> Vs = Vs0 ; Vs = [N|Vs0] ).
wx_cond_vars(bin(_, A, B), Vs0, Vs) :- !, wx_cond_vars(A, Vs0, Vs1), wx_cond_vars(B, Vs1, Vs).
wx_cond_vars(cond(A, B, C), Vs0, Vs) :- !, wx_cond_vars(A, Vs0, Vs1), wx_cond_vars(B, Vs1, Vs2), wx_cond_vars(C, Vs2, Vs).
wx_cond_vars(E, Vs0, Vs) :- E =.. [F, X], memberchk(F, [not, neg, bitnot, pos, paren]), !, wx_cond_vars(X, Vs0, Vs).
wx_cond_vars(E, Vs, Vs) :- wx_lit(E).
wx_lit(E) :- compound(E), functor(E, F, 1), memberchk(F, [int, uint, long, ulong, llong, ullong, chr, float, floatf, floatl]).
wx_loop_local(N) :- ir_lookup(N, loc(R, T)), atom(R), \+ sub_atom(R, 0, 1, _, '@'), \+ ck_sub_term(volatile, T).
%% ... a use of it that is no read of its value: a step, an assignment, its address and an operand that is not evaluated
wx_changed(N, T) :- compound(T), !, ( wx_change_of(T, N) -> true ; T =.. [_|Xs], member(X, Xs), wx_changed(N, X) ), !.
wx_change_of(assign(_, id(M), _), N) :- M == N.
wx_change_of(T, N) :- T =.. [F, X], memberchk(F, [preinc, predec, postinc, postdec, addr, sizeof, sizeof_expr, alignof_expr]), X = id(M), M == N.
wx_change_of(var(M, _, _), N) :- M == N.
wx_change_of(gnu_asm(_, _), _).
wx_change_of(op(_, _, id(M)), N) :- M == N.
wx_loop_names(1, [A], T) :- !, atomic_list_concat([' \'', A, '\''], T).
wx_loop_names(2, [A, B], T) :- !, atomic_list_concat(['s \'', A, '\' and \'', B, '\''], T).
wx_loop_names(3, [A, B, C], T) :- !, atomic_list_concat(['s \'', A, '\', \'', B, '\', and \'', C, '\''], T).
wx_loop_names(4, [A, B, C, D], T) :- !, atomic_list_concat(['s \'', A, '\', \'', B, '\', \'', C, '\', and \'', D, '\''], T).
wx_loop_names(_, _, s).
%% ---- COMPARISONS THAT TOGETHER FIX THEIR ANSWER (clang's CFGBuilder, checkIncorrectLogicOperator and checkIncorrectEqualityOperator), the function's from
%% the last to the first: `x > 5 && x < 3', `x != 1 || x != 2', `(x & 4) == 3', and `x | 1' as a truth value
wx_tauts(Body) :- ( ( wx_on('tautological-overlap-compare') ; wx_on('tautological-bitwise-compare') ) -> wx_ln_walk(Body, 0, _, [], Ws), wx_fn_first(member(t(L, G, W), Ws), wu_word(L, G, [W], [])) ; true ).
%% ... said before the words that the function holds to its end, as clang builds the function's graph before it says those
wx_fn_first(M, G) :- nb_current('$ir_warnings', Ws0), nb_current('$wx_fnw', K), length(Ws0, N), D is N - K, D > 0, !, length(New, D), append(New, Old, Ws0), nb_setval('$ir_warnings', Old), forall(M, G), nb_getval('$ir_warnings', Ws1), append(New, Ws1, Ws2), nb_setval('$ir_warnings', Ws2).
wx_fn_first(M, G) :- forall(M, G).
wx_ln_walk(T, L, L, Ws, Ws) :- ( var(T) ; atomic(T) ), !.
wx_ln_walk(T, L0, L, Ws0, Ws) :- T =.. [F|Xs], ( memberchk(F, [expr, return, if, while, do, for, switch, declaration]), Xs = [L1|_], integer(L1) -> true ; L1 = L0 ),
    ( catch(wx_taut(T, G, W), _, fail) -> Ws1 = [t(L1, G, W)|Ws0] ; Ws1 = Ws0 ),
    ( memberchk(F, [if, while]), Xs = [_, C|_], catch(wx_or_true(C), _, fail) -> Ws2 = [t(L1, 'tautological-bitwise-compare', 'bitwise or with non-zero value always evaluates to true')|Ws1] ; Ws2 = Ws1 ), wx_ln_walks(Xs, L1, L, Ws2, Ws).
wx_ln_walks([], L, L, Ws, Ws).
wx_ln_walks([X|Xs], L0, L, Ws0, Ws) :- wx_ln_walk(X, L0, L1, Ws0, Ws1), wx_ln_walks(Xs, L1, L, Ws1, Ws).
wx_or_true(bin('|', A, B)) :- ( wx_int_lit(A, V, _) ; wx_int_lit(B, V, _) ), V =\= 0, !.
wx_taut(bin(Op, A, B), 'tautological-overlap-compare', W) :- memberchk(Op, ['&&', '||']), wx_cmp_lit(A, OA, XA, KA, TA), wx_cmp_lit(B, OB, XB, KB, TB), XA == XB, TA == TB, !, wx_lit_span(TA, Lo, Hi), Mid is min(KA, KB) + 1, Vs = [Lo, KA, Mid, KB, Hi],
    findall(RA-RB, ( member(V, Vs), ( wx_cmp(OA, V, KA) -> RA = t ; RA = f ), ( wx_cmp(OB, V, KB) -> RB = t ; RB = f ) ), Rs), memberchk(t-_, Rs), memberchk(f-_, Rs), memberchk(_-t, Rs), memberchk(_-f, Rs),
    (   Op == '&&' -> \+ memberchk(t-t, Rs), W = 'non-overlapping comparisons always evaluate to false' ; \+ memberchk(f-f, Rs), W = 'overlapping comparisons always evaluate to true' ).
wx_taut(bin(Op, A, B), 'tautological-bitwise-compare', W) :- memberchk(Op, ['==', '!=']), ( wx_int_lit(A, K, _), X = B ; wx_int_lit(B, K, _), X = A ), !, wx_strip_paren(X, bin(BO, P, Q)), ( wx_int_lit(P, M, _) -> true ; wx_int_lit(Q, M, _) ),
    ( BO == '&' -> K /\ M =\= K ; BO == '|' -> K \/ M =\= K ), ( Op == '==' -> R = false ; R = true ), atom_concat('bitwise comparison always evaluates to ', R, W).
wx_strip_paren(paren(X), Y) :- !, wx_strip_paren(X, Y).
wx_strip_paren(X, X).
wx_cmp_lit(E0, Op, X, K, T) :- wx_strip_paren(E0, bin(O, A, B)), memberchk(O-O1, ['<'-'>', '>'-'<', '<='-'>=', '>='-'<=', '=='-'==', '!='-'!=']), ( wx_int_lit(B, K, T) -> Op = O, X = A ; wx_int_lit(A, K, T), Op = O1, X = B ), wx_plain_operand(X).
wx_plain_operand(id(_)).
wx_plain_operand(member(X, _)) :- wx_plain_operand(X).
wx_plain_operand(arrow(X, _)) :- wx_plain_operand(X).
wx_int_lit(E, V, T) :- ( E = neg(E1) -> wx_int_lit(E1, V1, T), V is -V1 ; wx_strip_paren(E, E1), E \== E1 -> wx_int_lit(E1, V, T) ; E = id(N) -> atom(N), catch(ccl_enum_value(N, V), _, fail), T = int ; compound(E), E =.. [T0, V], memberchk(T0-T, [int-int, chr-int, uint-uint, long-long, ulong-ulong]) ), integer(V).
wx_lit_span(int, -2147483648, 2147483647).
wx_lit_span(uint, 0, 4294967295).
wx_lit_span(long, -1152921504606846976, 1152921504606846975).
wx_lit_span(ulong, 0, 1152921504606846975).
wx_cmp('<', A, B) :- A < B.
wx_cmp('>', A, B) :- A > B.
wx_cmp('<=', A, B) :- A =< B.
wx_cmp('>=', A, B) :- A >= B.
wx_cmp('==', A, B) :- A =:= B.
wx_cmp('!=', A, B) :- A =\= B.
%% ---- A FUNCTION THAT CALLS ITSELF ON EACH OF ITS PATHS (clang's checkRecursiveFunction): the walk of the paths of wx_uninit/1, with a name that
%% the call stores in; every return that a path reaches, and the body's end, comes after such a call
wx_recursion(N, Body) :- ( wx_on('infinite-recursion'), atom(N), ck_sub_term(C, Body), nonvar(C), C = call(id(M), _), M == N, \+ ck_sub_term_of([label, goto, gnu_asm], Body)
    ->  nb_setval('$wx_uses', []), nb_setval('$wx_blk', 0), nb_setval('$wx_ln', 0), nb_setval('$wx_mute', 1), nb_setval('$wx_key', 0), nb_setval('$wx_sw', none), nb_setval('$wx_self', N), nb_setval('$wx_rets', []),
        ( wu_s(Body, l([v('$self', 0-0, u)]), S, k([], []), _) -> true ; S = l([v('$self', 0-0, u)]) ), nb_setval('$wx_self', none), nb_getval('$wx_rets', Rs0), findall(R, ( member(X, [S|Rs0]), X \== dead, wu_get(X, '$self', R) ), Rs),
        ( Rs \== [], \+ ( member(R, Rs), R \== i ) -> wx_body_line(N, L), wu_word(L, 'infinite-recursion', ['all paths through this function will call itself'], []) ; true )
    ;   true ).
wx_body_line(_, L) :- nb_getval('$ir_fn_line', FL), wx_file_toks(Ts), wx_from(Ts, FL, Ts1), wx_open_brace(Ts1, 0, L), !.
wx_body_line(_, L) :- nb_getval('$ir_fn_line', L).
wx_from([tok(K, V, L)|Ts], FL, Ts1) :- ( integer(L), L >= FL -> Ts1 = [tok(K, V, L)|Ts] ; wx_from(Ts, FL, Ts1) ).
wx_open_brace([tok(p, P, L0)|Ts], D, L) :- !, ( memberchk(P, ['(', '[']) -> D1 is D + 1, wx_open_brace(Ts, D1, L) ; memberchk(P, [')', ']']) -> D1 is D - 1, wx_open_brace(Ts, D1, L) ; P == '{', D =:= 0 -> L = L0 ; wx_open_brace(Ts, D, L) ).
wx_open_brace([_|Ts], D, L) :- wx_open_brace(Ts, D, L).
wx_file_toks(Ts) :- wx_src(Q), ( nb_current('$wx_ftoks', t(Q, Ts0)) -> Ts = Ts0 ; catch(dr_file_tokens(Q, Ts), _, Ts = []), nb_setval('$wx_ftoks', t(Q, Ts)) ).
%% ---- A STATEMENT THAT STANDS UNDER A BODY WITH NO BRACES AND IS NOT PART OF IT (clang's MisleadingIndentationChecker): the keyword, the body's first
%% token and the next statement's each first on its line, the last two at one column past the keyword's, and no directive between them.
%% Found over the file's tokens as the function's lowering begins, each said where the next statement is lowered
wx_indents(_) :- ( nb_current('$ir_warnings', Ws) -> length(Ws, K) ; K = 0 ), nb_setval('$wx_fnw', K), fail.
wx_indents(_) :- ( wx_on('misleading-indentation'), nb_getval('$ir_fn_line', FL), wx_file_toks(Ts), wx_from(Ts, FL, Ts1), wx_body_toks(Ts1, Ts2) -> findall(m(N, S, K), wx_mis(Ts2, FL, N, S, K), Ms), nb_setval('$wx_mis', Ms) ; nb_setval('$wx_mis', []) ).
wx_body_toks([tok(p, '{', _)|Ts], Bs) :- !, wx_upto_close(Ts, 1, Bs).
wx_body_toks([_|Ts], Bs) :- wx_body_toks(Ts, Bs).
wx_upto_close([T|Ts], D, Bs) :- ( T = tok(p, '{', _) -> D1 is D + 1 ; T = tok(p, '}', _) -> D1 is D - 1 ; D1 = D ), ( D1 =:= 0 -> Bs = [T] ; Bs = [T|Bs1], wx_upto_close(Ts, D1, Bs1) ).
wx_mis([tok(K0, V, L)|Ts], PL, N, S, K) :- ( memberchk(V, [if, for, while, else]), K0 \== str, L > PL, wx_mis_body(V, Ts, B), B = [tok(BK, BV, BL)|_], \+ ( BK == p, BV == '{' ), BL > L, wx_skip(B, [tok(NK, NV, NL), T2|_]), \+ ( NK == p, memberchk(NV, [';', '}']) ), V \== else ; fail ),
    \+ ( T2 = tok(p, ':', _), NK \== p ), wx_first_col(BL, B, CB), wx_first_col(NL, [tok(NK, NV, NL)], CN), CB =:= CN, wx_first_col(L, [tok(K0, V, L)], CS), CB > CS, \+ wx_directive_in(L, NL), N = NL, S = L, K = V.
wx_mis([tok(_, else, L)|Ts], PL, N, S, else) :- L > PL, Ts = [tok(BK, BV, BL)|_], \+ ( BK == p, BV == '{' ), BL > L, wx_skip(Ts, [tok(NK, NV, NL), T2|_]), \+ ( NK == p, memberchk(NV, [';', '}']) ), \+ ( T2 = tok(p, ':', _), NK \== p ),
    wx_first_col(BL, Ts, CB), wx_first_col(NL, [tok(NK, NV, NL)], CN), CB =:= CN, wx_first_col(L, [tok(id, else, L)], CS), CB > CS, \+ wx_directive_in(L, NL), N = NL, S = L.
wx_mis([tok(_, _, L)|Ts], _, N, S, K) :- wx_mis(Ts, L, N, S, K).
wx_mis_body(_, [tok(p, '(', _)|Ts], B) :- wx_past_paren(Ts, 1, B).
wx_past_paren([T|Ts], D, B) :- ( T = tok(p, '(', _) -> D1 is D + 1 ; T = tok(p, ')', _) -> D1 is D - 1 ; D1 = D ), ( D1 =:= 0 -> B = Ts ; wx_past_paren(Ts, D1, B) ).
%% ... past one statement
wx_skip([tok(p, '{', _)|Ts], R) :- !, wx_upto_close(Ts, 1, Bs), append(Bs, R, Ts).
wx_skip([tok(_, if, _)|Ts], R) :- !, wx_mis_body(if, Ts, B), wx_skip(B, R1), ( R1 = [tok(_, else, _)|R2] -> wx_skip(R2, R) ; R = R1 ).
wx_skip([tok(_, W, _)|Ts], R) :- memberchk(W, [for, while, switch]), !, wx_mis_body(W, Ts, B), wx_skip(B, R).
wx_skip([tok(_, do, _)|Ts], R) :- !, wx_skip(Ts, [tok(_, while, _)|R1]), wx_skip_semi(R1, 0, R).
wx_skip(Ts, R) :- wx_skip_semi(Ts, 0, R).
wx_skip_semi([tok(p, P, _)|Ts], D, R) :- !, ( P == ';', D =:= 0 -> R = Ts ; memberchk(P, ['(', '[', '{']) -> D1 is D + 1, wx_skip_semi(Ts, D1, R) ; memberchk(P, [')', ']', '}']) -> D > 0, D1 is D - 1, wx_skip_semi(Ts, D1, R) ; wx_skip_semi(Ts, D, R) ).
wx_skip_semi([_|Ts], D, R) :- wx_skip_semi(Ts, D, R).
%% ... the column of a line's first token, which the token is: its indentation in the file's text, a tab to the next eighth column
wx_first_col(L, [tok(_, _, L)|_], C) :- wx_src(F), dr_file_lines(F, Ls), nth1(L, Ls, S), string_codes(S, Cs), wx_col(Cs, 1, C), wx_line_first(L).
wx_col([32|Cs], C0, C) :- !, C1 is C0 + 1, wx_col(Cs, C1, C).
wx_col([9|Cs], C0, C) :- !, C1 is ((C0 - 1) // 8 + 1) * 8 + 1, wx_col(Cs, C1, C).
wx_col([C1|_], C, C) :- \+ memberchk(C1, [0'#, 0'/]).
wx_line_first(_).
wx_directive_in(L, N) :- wx_src(F), dr_file_lines(F, Ls), L1 is L + 1, between(L1, N, I), nth1(I, Ls, S), string_codes(S, Cs), pp_ws(Cs, [0'#|_]), !.
%% ... the function's words that its declarations and blocks have by their lines, in the text's order (wx_found/2), beside the indentation's
wx_founds(Ps, Body) :- nb_getval('$ir_fn_line', FL), findall(W, ( ccl_lang(c), ( wx_on(shadow) -> true ; wx_on('declaration-after-statement') ), ( wx_on(shadow), wx_param(Ps, N, _), wx_hidden(N, [mark], FL, W) ; wx_scope_params(Ps, FL, Sc), wx_sh(Body, Sc, W) ) ), Ws0), nb_getval('$wx_mis', Ms), findall(L-m(L, x(W, Fl, Ns), at), member(w(L, W, Fl, Ns), Ws0), Ks0), findall(L-m(L, S, K), member(m(L, S, K), Ms), Ks1), append(Ks0, Ks1, Ks2), keysort(Ks2, Ks), findall(M, member(_-M, Ks), Ms1), nb_setval('$wx_mis', Ms1).
%% ---- A DECLARATION THAT HIDES ANOTHER (clang's CheckShadow): the scopes are the names seen, s(Name, Line, Kind), the inner first; a variable of an outer
%% scope or of the file is hidden, and no function, enumerator or typedef
wx_scope_params(Ps, FL, [mark|Sc]) :- findall(s(N, L, local), ( wx_param(Ps, N, _), wx_line(FL, N, L) ), Sc).
wx_sh(T, _, _) :- ( var(T) ; atomic(T) ), !, fail.
wx_sh(block(Is), Sc, W) :- !, ( wx_sh_items(Is, [mark|Sc], W) ; wx_on('declaration-after-statement'), wx_mixed(block(Is), W) ).
wx_sh(for(L, I, C, S, B), Sc, W) :- !, ( I = decl(BT, Vs) -> ( wx_sh_vars(Vs, L, none, [mark|Sc], W) ; wx_sh_names(Vs, L, none, [mark|Sc], Sc1), ( wx_sh(C, Sc1, W) ; wx_sh(S, Sc1, W) ; wx_sh(B, Sc1, W) ) ; wx_sh(BT, Sc, W) ) ; member(X, [I, C, S, B]), wx_sh(X, Sc, W) ).
wx_sh(T, Sc, W) :- T =.. [_|Xs], member(X, Xs), wx_sh(X, Sc, W).
wx_sh_items([I|_], Sc, W) :- wx_on(shadow), ( I = declare(L, B) ; I = declaration(L, _, B, _) ; I = typedef(L, [var(_, B, _)|_]) ), nonvar(B), B = base(_, Ss), member(S, Ss), nonvar(S), S = enum(_, Es), member(enumerator(N, _), Es), wx_hidden(N, Sc, L, W).   % an enumerator hides a variable
wx_sh_items([I|Is], Sc, W) :- ( I = declaration(L, Sto, _, Vs) -> ( wx_sh_vars(Vs, L, Sto, Sc, W) ; wx_sh_names(Vs, L, Sto, Sc, Sc1), wx_sh_items(Is, Sc1, W) )
    ; I = typedef(_, Vs) -> findall(s(N, 0, other), member(var(N, _, _), Vs), Ns), append(Ns, Sc, Sc1), wx_sh_items(Is, Sc1, W)
    ; ( wx_sh(I, Sc, W) ; wx_sh_items(Is, Sc, W) ) ).
wx_sh_vars(Vs, L, Sto, Sc0, W) :- append(Pre, [var(N, T, I)|_], Vs), wx_sh_names(Pre, L, Sto, Sc0, Sc), ( atom(N), Sto \== extern, \+ catch(ccl_resolve_type(T, fn(_, _, _)), _, fail), wx_on(shadow), wx_hidden(N, Sc, L, W) ; wx_sh_names([var(N, T, I)], L, Sto, Sc, Sc1), wx_sh(I, Sc1, W) ).
wx_sh_names([], _, _, Sc, Sc).
wx_sh_names([var(N, T, _)|Vs], L, Sto, Sc0, Sc) :- ( atom(N) -> ( catch(ccl_resolve_type(T, fn(_, _, _)), _, fail) -> K = other ; Sto == extern -> K = global ; K = local ), wx_line(L, N, L1), Sc1 = [s(N, L1, K)|Sc0] ; Sc1 = Sc0 ), wx_sh_names(Vs, L, Sto, Sc1, Sc).
wx_hidden(N, Sc, L, w(L1, W, ' [-Wshadow]', [Nt])) :- append(_, [mark|Out], Sc), !, wx_line(L, N, L1),
    (   memberchk(s(N, L0, K), Out) -> K \== other, ( K == local -> W = 'declaration shadows a local variable' ; W = 'declaration shadows a variable in the global scope' ), Nt = n(L0, 'previous declaration is here')
    ;   nb_current('$wx_globals', Gs), memberchk(g(N, P, GL0, _), Gs), nb_getval('$ir_fn_line', FL), ( P \== none -> F = P ; GL0 =< FL, nb_getval('$ccl_src_file', F) ), W = 'declaration shadows a variable in the global scope', wx_name_line(F, GL0, N, GL), Nt = n(F, GL, 'previous declaration is here') ).
%% ... the file's objects, g(Name, File, Line, Storage), the last first, its own headers' among them; and a name's line in another file than the function's
wx_note_globals(_) :- ccl_lang(c), wx_xs_read(Ks), findall(W, member(_-W, Ks), Ws), nb_setval('$wx_timed', Ws), nb_setval('$wx_timed0', Ws), fail.
wx_note_globals(Us) :- ( ( wx_on(shadow) -> true ; wx_on('missing-variable-declarations') ) -> findall(g(N, P, L, Sto), ( ir_ut_own_item(Us, none, P, declaration(L, Sto, _, Vs)), member(var(N, T, _), Vs), atom(N), \+ catch(ccl_resolve_type(T, fn(_, _, _)), _, fail) ), Gs0), reverse(Gs0, Gs) ; Gs = [] ), nb_setval('$wx_globals', Gs).
wx_name_line(F, L, N, L1) :- ( nb_current('$wx_in', I0) -> true ; I0 = none ), nb_setval('$wx_in', F), wx_line(L, N, L1), nb_setval('$wx_in', I0).
%% ... a declaration after a statement, the first of its block (ActOnCompoundStmt)
wx_mixed(block(Is), w(L1, 'mixing declarations and code is incompatible with standards before C99', ' [-Wdeclaration-after-statement]', [])) :- append(_, [S, D|_], Is), \+ wx_decl_item(S), wx_decl_item(D), !, arg(1, D, L), ( D = declaration(_, _, _, [var(N, _, _)|_]) -> true ; D = typedef(_, [var(N, _, _)|_]) -> true ; N = none ), ( N == none -> L1 = L ; wx_line(L, N, L1) ).
wx_decl_item(I) :- compound(I), functor(I, F, _), memberchk(F, [declaration, typedef, declare, static_assert]).
%% ---- A FUNCTION OR AN OBJECT OF THE FILE WITH NO DECLARATION BEFORE IT (ShouldWarnAboutMissingPrototype): one that other units may call, no `main', no
%% inline or static one, and none that a prototype declared
wx_proto(Name, L, Sto, V) :- ( wx_on('missing-prototypes'), \+ memberchk(Sto, [static, inline, linkonce]), Name \== main, \+ ck_library_fn(Name), ( ccl_nm_get('$ir_seen_fns', Name, Ss) -> true ; Ss = [] ), findall(L0-V0, member(s(Name, fn(_, _, V0), L0, declaration), Ss), Ds), \+ ( member(_-V0, Ds), V0 \== q(false, [noproto]) ), \+ wx_inline_here(L, Name)
    ->  ( Ds = [DL-_|_] -> wx_line(DL, Name, DL1), Nt = n(DL1, 'this declaration is not a prototype; add \'void\' to make it a prototype for a zero-parameter function') ; Nt = n(L, 'declare \'static\' if the function is not intended to be used outside of this translation unit') ),
        wx_line(L, Name, L1), atomic_list_concat(['no previous prototype for function \'', Name, '\''], W), ir_warn_at(L1, say(W, ' [-Wmissing-prototypes]', [Nt])) ; true ), V = V.
wx_inline_here(L, N) :- wx_inline_at(L, N).
%% ---- a switch: its default, and an enumeration's enumerators beside one
wx_switch(L, E, T0, Is) :- ir_case_all(Is, Cs, Def), ( Def == no -> wx_say(L, 'switch-default', ['\'switch\' missing \'default\' label']) ; true ),
    ( Def \== no, wx_on('switch-enum'), ( ir_switch_enum(T0, _, Pairs) -> true ; ccl_type_of(E, TE), ir_switch_enum(TE, _, Pairs) ) -> findall(V-N, member(N-V, Pairs), VNs0), keysort(VNs0, VNs1), ir_first_of_value(VNs1, VNs), findall(Lo-Hi, member(c(_, Lo, Hi), Cs), Rs0), msort(Rs0, Rs), ir_uncovered(VNs, Rs, none, Ms), wx_unhandled(Ms, W), wx_say(L, 'switch-enum', W) ; true ).
wx_unhandled([A], ['enumeration value \'', A, '\' not explicitly handled in switch']) :- !.
wx_unhandled([A, B], ['enumeration values \'', A, '\' and \'', B, '\' not explicitly handled in switch']) :- !.
wx_unhandled([A, B, C], ['enumeration values \'', A, '\', \'', B, '\', and \'', C, '\' not explicitly handled in switch']) :- !.
wx_unhandled([A, B, C|Ms], [N, ' enumeration values not explicitly handled in switch: \'', A, '\', \'', B, '\', \'', C, '\'...']) :- length(Ms, K), N is K + 3.
%% ---- A CASE THAT THE ONE BEFORE IT FALLS INTO (clang's DiagnoseSwitchLabelsFallthrough): a section with statements whose end a path reaches, by the walk
%% of wx_uninit/1, and with no `fallthrough' among its tokens, a macro's that writes one too
wx_falls(Body) :- ( wx_on('implicit-fallthrough') -> nb_setval('$wx_uses', []), nb_setval('$wx_self', none), nb_setval('$wx_blk', 0), nb_setval('$wx_ln', 0), nb_setval('$wx_mute', 1), nb_setval('$wx_key', 0), nb_setval('$wx_sw', none),
      findall(f(L, B), ( ck_sub_term(S, Body), nonvar(S), S = switch(_, _, SB), wx_fall_in(SB, L, B) ), Fs), forall(member(f(L, B), Fs), wx_fall_say(L, B)) ; true ).
wx_fall_say(L, B) :- ( B == yes -> Ns = [] ; ( ccl_c_at_least(23) -> A = '[[fallthrough]]' ; A = '__attribute__((fallthrough))' ), atomic_list_concat(['insert \'', A, ';\' to silence this warning'], N1), Ns = [n(L, N1)] ), append(Ns, [n(L, 'insert \'break;\' to avoid fall-through')], Ns1),
    wu_word(L, 'implicit-fallthrough', ['unannotated fall-through between switch labels'], Ns1).
wx_fall_in(SB, L, B) :- ( SB = block(Is) -> true ; Is = [SB] ), wx_flat_labels(Is, Fs), append(Pre, [lab(L, X)|Po], Fs), Pre \== [], wx_section(Pre, Sec, L0), Sec \== [], wx_reaches(Sec), \+ wx_annotated(L0, L), ( X == yes, wx_next_break(Po) -> B = yes ; B = no ).
%% ... a switch's statements in one list, its labels apart, those in a nested block among them
wx_flat_labels([], []).
wx_flat_labels([I|Is], Fs) :- ( I = case(L, _, S) ; I = case_range(L, _, _, S) ; I = default(L, S) ), !, Fs = [lab(L, yes)|Fs1], wx_flat_labels([S|Is], Fs1).
wx_flat_labels([I|Is], Fs) :- I = block(Js), ck_sub_term(X, Js), nonvar(X), ( X = case(_, _, _) ; X = default(_, _) ), \+ ( ck_sub_term(Y, Js), nonvar(Y), Y = switch(_, _, _) ), !, append(['$open'|Js], Is, Ks), wx_flat_labels(Ks, Fs).   % ... whose brace stands between two labels
wx_flat_labels([empty|Is], Fs) :- !, Fs = [st(empty)|Fs1], wx_flat_labels(Is, Fs1).
wx_flat_labels([I|Is], [st(I)|Fs]) :- wx_flat_labels(Is, Fs).
wx_section(Pre, Sec, L0) :- reverse(Pre, Rs), append(Ss0, [lab(L0, _)|_], Rs), \+ memberchk(lab(_, _), Ss0), !, reverse(Ss0, Ss), findall(S, member(st(S), Ss), Sec).
wx_reaches(Sec) :- wu_is(Sec, l([]), S, k([], []), _), S \== dead, \+ ( last(Sec, X), X = break(_) ).
wx_next_break([st(break(_))|_]).
wx_annotated(L0, L) :- wx_file_toks(Ts), append(_, [tok(_, C0, L0)|R0], Ts), memberchk(C0, [case, default]), !, append(In, [tok(_, C1, L)|_], R0), memberchk(C1, [case, default]), !, member(tok(_, W, _), In), atom(W),
    ( memberchk(W, [fallthrough, '__fallthrough__']) -> true ; catch(pp_macro(W, _, T), _, fail), format(atom(A), '~q', [T]), sub_atom(A, _, _, _, fallthrough) ), !.
%% ... at a statement: the word of its line, once
wx_at_stmt(S) :- ccl_lang(cpp), ( compound(S), arg(1, S, TL), integer(TL) -> wx_timed_say(TL) ; true ), wx_src_say(S), fail.
wx_at_stmt(S) :- wx_mis_at(S).
wx_mis_at(S) :- nb_current('$wx_mis', Ms), Ms \== [], compound(S), arg(1, S, L), integer(L), Ms = [m(ML, SL, K)|Ms1], ML =< L, !, nb_setval('$wx_mis', Ms1), wx_mis_say(ML, SL, K), wx_mis_at(S).
wx_mis_at(_).
wx_mis_end :- ( nb_current('$wx_mis', Ms), Ms \== [] -> nb_setval('$wx_mis', []), forall(member(m(L, S, K), Ms), wx_mis_say(L, S, K)) ; true ).
wx_mis_say(L, x(W, Fl, Ns), _) :- !, ir_warn_at(L, say(W, Fl, Ns)).
wx_mis_say(L, SL, K) :- atomic_list_concat(['misleading indentation; statement is not part of the previous \'', K, '\''], W), ir_warn_at(L, say(W, ' [-Wmisleading-indentation]', [n(SL, 'previous statement is here')])).
%% ---- A #pragma THAT CLANG DOES NOT KNOW, `unknown pragma ignored': its names and those of its two spaces of names, as clang 23 answers them
wx_known_pragma([W|_]) :- memberchk(W, [pack, weak, unroll, nounroll, unroll_and_jam, nounroll_and_jam, ms_struct, redefine_extname, unused, message, region, endregion, mark, align, options, comment, float_control, omp, acc, push_macro, pop_macro, once]), !.
wx_known_pragma(['STDC'|_]).
wx_known_pragma(['GCC', W]) :- memberchk(W, [unroll, dependency, visibility, warning, error, poison, system_header, diagnostic]), !.
wx_known_pragma([clang, W]) :- memberchk(W, [loop, section, optimize, fp, attribute, assume_nonnull, arc_cf_code_audited, deprecated, restrict_expansion, final, max_tokens_here, max_tokens_total, unsafe_buffer_usage, '__debug', poison, dependency, system_header, diagnostic]).
%% ---- a variable length array, each bound that no constant gives
wx_vla_words(L, _, fn(_, Ps, _)) :- !, nb_setval('$wx_vps', v(Ps, L)), forall(( member(P, Ps), arg(1, P, PT), arg(2, P, PN) ), ( PN == anon -> wx_vla_words(L, none, PT) ; wx_vla_words(L, PN, PT) )), nb_setval('$wx_vps', none).
wx_vla_words(L, _, T) :- ccl_lang(cpp), !, ( wx_on('vla-cxx-extension') -> findall(B, wx_vla_bound(T, B), Bs), forall(member(B, Bs), wx_vla_cpp(L, B)) ; true ).
wx_vla_words(L, N, T) :- ( wx_on(vla), wx_vla_count(T, K), K > 0 -> ( atom(N) -> wx_line(L, N, L1) ; L1 = L ), forall(between(1, K, _), wx_say(L1, vla, ['variable length array used'])) ; true ).
%% ... C++'s, an extension of clang's (-Wvla-cxx-extension of -Wall): each variable bound, the inner first, with the evaluator's note of the first name that is no
%% constant and of its declaration; a sizeof's type is read twice, and says two
wx_vla_bound(arr(B, E), X) :- ( wx_vla_bound(E, X) ; B \== none, \+ wx_const_val(B, _), X = B ).
wx_vla_bound(ptr(_, E), X) :- wx_vla_bound(E, X).
wx_vla_cpp(L, B0) :- ( B0 = id(V), nb_current('$cpp_vtds', VBs), memberchk(V-B, VBs) -> true ; B = B0 ), ( wx_vla_why(B, L, Ns) -> true ; Ns = [] ),   % (a typedef's bound by what the program wrote, 1.6.218: cpp_td_bound/5)
    ir_warn_at(L, say('variable length arrays in C++ are a Clang extension', ' [-Wvla-cxx-extension]', Ns)).
wx_vla_why(B, L, [n(L, W), n(DL, 'declared here')]) :- wx_vla_leaf(B, X), ( X = fn(S) -> nb_getval('$wx_items', Is), member(I, Is), ( I = function(DL0, _, _, F, _, _, _) ; I = declaration(DL0, _, _, Vs), member(var(F, _, _), Vs) ), atom(F), ( F == S -> true ; atom_length(F, K), atomic_list_concat(['_Z', K, F], P), sub_atom(S, 0, _, _, P) ), !, wx_line(DL0, F, DL), atomic_list_concat(['non-constexpr function \'', F, '\' cannot be used in a constant expression'], W)
    ; X = N, ( ( nb_current('$wx_vps', v(Ps, FL)), wx_param(Ps, N, _) -> true ; nb_current('$wx_outer', o(_, Ps, _)), wx_param(Ps, N, _), nb_getval('$ir_fn_line', FL) ) -> wx_line(FL, N, DL), atomic_list_concat(['function parameter \'', N, '\' with unknown value cannot be used in a constant expression'], W)
      ; ir_decl_line(N, DL0), wx_line(DL0, N, DL), ( ccl_type_of(id(N), T), ck_sub_term(const, T) -> ( catch(( ccl_resolve_type(T, RT), ( RT = arr(_, _) ; RT = base(_, [struct(_, _)]) ) ), _, fail) -> atomic_list_concat(['read of non-constexpr variable \'', N, '\' is not allowed in a constant expression'], W) ; true ), ( nonvar(W) -> true ; atomic_list_concat(['initializer of \'', N, '\' is not a constant expression'], W) ) ; atomic_list_concat(['read of non-const variable \'', N, '\' is not allowed in a constant expression'], W) ) ) ).
wx_vla_leaf(id(N), N) :- !, atom(N), \+ wx_const_val(id(N), _).
wx_vla_leaf(call(id(F), _), fn(F)) :- !, atom(F).
wx_vla_leaf(E, X) :- compound(E), E =.. [_|As], member(A, As), wx_vla_leaf(A, X), !.
wx_vla_sizes(S) :- wx_on('vla-cxx-extension'), compound(S), functor(S, F, _), memberchk(F, [expr, return, declaration]), arg(1, S, L), integer(L), forall(( ck_sub_term(X, S), compound(X), X = sizeof_type(T), wx_vla_bound(T, B) ), ( wx_vla_cpp(L, B), wx_vla_cpp(L, B) )).
wx_vla_count(arr(B, E), K) :- !, wx_vla_count(E, K0), ( ( K0 > 0 ; B \== none, \+ wx_const_val(B, _) ) -> K is K0 + 1 ; K = K0 ).
wx_vla_count(ptr(_, E), K) :- !, wx_vla_count(E, K).
wx_vla_count(_, 0).

%% ---- C++ (1.6.214): the rules that are said of its functions as the desugaring leaves them -- the unused names, the comparisons of
%% different signs, a function that calls itself on each path -- and of no template's instance, whose words clang says of the pattern
wx_cpp(G) :- functor(G, F, _), ( nb_current('$ir_fn', D), atom(D), D \== file -> true ; D = file ),
    (   wx_in_tdef(D) -> memberchk(F, [wx_cv_at, wx_sign_cmp, wx_lam_mark, wx_lam_open, wx_lam_close])
    ;   D \== file, wx_cpp_made(D) -> memberchk(F, [wx_cv_at, wx_sign_cmp, wx_recursion, wx_tauts, wx_inst_vars, wx_inst_caps])
    ;   memberchk(F, [wx_cv_at, wx_block, wx_params, wx_sign_cmp, wx_recursion, wx_tauts, wx_for, wx_lam_mark, wx_lam_open, wx_lam_close, wx_ctor, wx_assign, wx_expr, wx_float_eq, wx_shl_bool, wx_frame, wx_index, wx_at_stmt, wx_decl, wx_quals, wx_loop, wx_switch, wx_item, wx_falls, wx_founds, wx_indents, wx_uninit, ir_prec_warn]) ).
wx_cpp_made(D) :- ( catch(ir_inst_lambda(D, _, _), _, fail) -> true ; nb_getval('$ir_fn_line', L), nb_current('$wx_friends', Fs), member(L-N, Fs), sub_atom(D, _, _, _, N) -> true ; catch('$cpp_fninst'(D, _, _, _, _, _, _), _, fail) -> true ; catch('$cpp_minst'(D, _, _, _, _, _, _, _, _), _, fail) -> true ; sub_atom(D, B, 1, _, '.'), sub_atom(D, 0, B, _, C), catch('$cpp_inst'(C, _), _, fail) -> true
    ; sub_atom(D, 0, _, _, 'lambda.'), ( sub_atom(D, _, _, _, '.conv_fn') ; sub_atom(D, _, _, _, '.fn') ) ), !.
wx_in_tdef(D) :- sub_atom(D, _, _, _, 'tdef.'), !.
%% ... what the source alone says, read before the desugaring: a constructor's initializers out of their order, a lambda's captures
wx_cpp_read(Us) :- ( wx_on('mismatched-tags'), nb_current('$ccl_src_file', TF), catch(dr_file_tokens(TF, TTs), _, fail), catch(wx_mm(TTs, [sc([], ns)], no, 0, [], TWs0), _, fail) -> TWs1 = TWs0 ; TWs1 = [] ),
    ( wx_on('old-style-cast') -> findall(KL-tw(KL, 'old-style-cast', 'use of old-style cast', []), ( wx_cx(Us, KP, _, KI), KP == none, ( KI = declaration(KL0, _, _, KT) ; KI = template(_, _, _), wx_pat(KI, no, [], [], f(KL0, _, KIn, KB, _)), KT = t(KIn, KB) ), wx_sx(KT, [], none, KL0, sw(KL, c_cast)) ), KWs0) ; KWs0 = [] ),
    ( ( wx_on(shadow) -> true ; wx_on('shadow-uncaptured-local') -> true ; wx_on('shadow-field-in-constructor') -> true ; wx_on('shadow-field-in-constructor-modified') ) -> wx_shc_unit(Us, KWs9) ; KWs9 = [] ),
    findall(TL-TW, ( member(TW, TWs1), arg(1, TW, TL) ), KWs10), wx_xs_read(KWs8), append(KWs8, KWs9, KWs7), append(KWs7, KWs10, KWs1), append(KWs1, KWs0, KWs2), keysort(KWs2, KWs3), findall(TW, member(_-TW, KWs3), TWs), nb_setval('$wx_timed', TWs), nb_setval('$wx_timed0', TWs),
    ( member(SG, ['pessimizing-move', 'redundant-move', 'self-move', 'self-assign-overloaded', 'old-style-cast', 'range-loop-construct']), wx_on(SG) -> findall(W, ( wx_cx(Us, _, _, SI), wx_src_fn(SI, FL, R, Ps, Ins, B), wx_src_env(Ps, param, Env), wx_sx(t(Ins, B), Env, R, FL, W0), W0 = sw(SL, SK), W = sw(FL, SL, SK) ), SWs) ; SWs = [] ), nb_setval('$wx_srcw', SWs),
    nb_setval('$wx_cls_said', []), ( ( wx_on('missing-field-initializers') -> true ; wx_on('missing-braces') ; wx_on('missing-designated-field-initializers') ) -> findall(i(L, N, I), ( wx_cx(Us, _, _, J), wx_plain_item(J), ck_sub_term(D, J), compound(D), D = declaration(L, _, _, Vs), member(var(N, _, I), Vs), nonvar(I), I = init([_|_]) ), Ins) ; Ins = [] ), nb_setval('$wx_inits', Ins),
    nb_setval('$wx_binds', []), findall(b(L, Ns), wx_cpp_bind(Us, L, Ns), Bs), nb_setval('$wx_binds', Bs), nb_setval('$wx_ctors', []), nb_setval('$wx_caps', []), nb_setval('$wx_lams', []), nb_setval('$wx_lam_at', none), findall(I, wx_cx(Us, _, _, I), Is), nb_setval('$wx_items', Is), findall(p(P, F), ( wx_cx(Us, P, _, I), wx_pat(I, no, [], Is, F) ), Fs), nb_setval('$wx_pats', Fs), nb_setval('$wx_pats0', Fs), nb_setval('$wx_ivs', none), findall(L-N, ( member(I, Is), I = template(_, _, _), ck_sub_term(friend(_, Fr), I), member(method(L, _, _, N, _, _, block(_)), Fr), atom(N) ), Frs), nb_setval('$wx_friends', Frs),
    ( wx_on('reorder-ctor') -> findall(W, wx_ctor_word(Is, W), Ws), nb_setval('$wx_ctors', Ws) ; true ), ( wx_on('unused-lambda-capture') -> findall(K, wx_cap_word(Is, K), Ks), nb_setval('$wx_caps', Ks), findall(K, wx_cap_tmpl(Is, K), Ts), nb_setval('$wx_tcaps', Ts) ; nb_setval('$wx_tcaps', []) ).
wx_cpp_bind(Us, L, Ns) :- wx_cx(Us, _, _, I), ck_sub_term(X, I), compound(X), ( X = bindings(L, _, Ns, _) ; X = for_each(L, bindings(_, Ns), _, _) ; ( X = block(Ds) ; X = '$splice'(Ds) ), is_list(Ds), append(Pre, ['$bind_names'(Ns, _)|_], Ds), once(( reverse(Pre, Per), member(declaration(L, _, _, [var(N, _, _)]), Per), memberchk(N, Ns) )) ), is_list(Ns), \+ ( member(K, Ns), \+ atom(K) ).
%% ... the program's own items, those of its namespaces and of its linkage specifications: a namespace with no name's are Internal
wx_cx(Us, P, An, I) :- ir_ut_own_item(Us, none, P, I0), wx_cx_in(I0, no, An, I).
wx_cx_in(namespace(_, N, Is), An0, An, I) :- is_list(Is), !, ( N == anon -> An1 = yes ; An1 = An0 ), member(J, Is), wx_cx_in(J, An1, An, I).
wx_cx_in(inline(J), An0, An, I) :- !, wx_cx_in(J, An0, An, I).
wx_cx_in(T, An0, An, I) :- compound(T), functor(T, F, 2), memberchk(F, [extern_c, linkage]), arg(2, T, Js), is_list(Js), !, member(J, Js), wx_cx_in(J, An0, An, I).
wx_cx_in(I, An, An, I).
wx_class(Is, L, C, Bs, Ms) :- member(declare(L, B), Is), wx_class_in(B, _, C, Bs, Ms).
wx_class_in(base(_, [class(K0, C0, Bs0, Ms0)]), K, C, Bs, Ms) :- is_list(Ms0), ( K = K0, C = C0, Bs = Bs0, Ms = Ms0 ; member(nested(B), Ms0), wx_class_in(B, K, C, Bs, Ms) ).
%% ---- -Wreorder-ctor (DiagnoseBaseOrMemInitializerOrder): the bases first, then the members as the class declares them
wx_ctor_word(Is, w(L, C, L1, W)) :- wx_class(Is, _, C, Bs, Ms), atom(C), ( member(ctor(L, _, _, Ins, B), Ms), B \== none ; member(ctor_def(L, C, _, _, Ins, _), Is) ), Ins = [_, _|_],
    findall(N, ( member(base(_, N0), Bs), ( N0 = tmpl(N, _) -> true ; N = N0 ) ; member(member(MT, N, _), Ms), \+ ( MT = base(Q, _), memberchk(static, Q) ) ; member(nested(base(_, [union(anon, Us)])), Ms), member(member(_, N, _), Us) ), Ord),
    findall(N, ( member(init(N0, _), Ins), ( N0 = tmpl(N, _) -> true ; N = N0 ) ), Ns), \+ ( member(N, Ns), \+ memberchk(N, Ord) ), \+ ( member(member(_, N, _), Ms), member(base(_, N), Bs) ),
    findall(K, ( member(N, Ns), once(nth1(K, Ord, N)) ), Ks), wx_out_of(Ks, 1, 0, Ps), Ps = [P1|_], nth1(P1, Ns, A), wx_line(L, A, L1),
    ( Ps = [_] -> wx_ctor_pair(Ns, Bs, P1, T), W = say(T, ' [-Wreorder-ctor]', []) ; findall(n(NL, T), ( member(P, Ps), nth1(P, Ns, X), wx_line(L, X, NL), wx_ctor_pair(Ns, Bs, P, T) ), Nts), W = say('initializer order does not match the declaration order', ' [-Wreorder-ctor]', Nts) ).
wx_ctor_pair(Ns, Bs, P, T) :- nth1(P, Ns, A), Q is P + 1, nth1(Q, Ns, B), wx_ctor_kind(A, Bs, KA0), ( KA0 == base -> KA = 'base class' ; KA = KA0 ), wx_ctor_kind(B, Bs, KB), atomic_list_concat([KA, ' \'', A, '\' will be initialized after ', KB, ' \'', B, '\''], T).
wx_ctor_kind(N, Bs, K) :- ( member(base(_, N0), Bs), ( N0 == N ; N0 = tmpl(N1, _), N1 == N ) -> K = base ; K = field ).
%% ... the places whose next one stands before it, by clang's scan of the ideal order
wx_out_of([], _, _, []).
wx_out_of([K|Ks], I, At, Ps) :- I1 is I + 1, ( K >= At -> Ps = Ps1 ; I0 is I - 1, Ps = [I0|Ps1] ), wx_out_of(Ks, I1, K, Ps1).
wx_ctor(N) :- nb_current('$wx_ctors', Ws), Ws \== [], nb_getval('$ir_fn_line', L), select(w(L, C, L1, W), Ws, Ws1), atom_concat(C, '.', C1), sub_atom(N, 0, _, _, C1), !, nb_setval('$wx_ctors', Ws1), ir_warn_at(L1, W).
wx_ctor(_).
%% ---- WHAT THE SOURCE'S STATEMENTS SAY, which the desugaring rewrites: std::move of a returned local or of a temporary (clang's CheckMoveOnConstruction),
%% an object moved or assigned to itself (DiagnoseSelfMove, DiagnoseSelfAssignment), a C-style cast, a loop's copy of an element
%% (DiagnoseForRangeConstVariableCopies). They are noted where the source is read, sw(Function's line, Line, What), and said where the lowering comes to
%% the statement, with the types known; a template's instance says none of them, and its text the casts alone
wx_src_fn(I, L, R, Ps, Ins, B) :- ( I = function(L, _, R, _, Ps, _, B), Ins = none ; I = ctor_def(L, _, Ps, _, Ins, B), R = none ; I = dtor_def(L, _, _, B), Ps = [], Ins = none, R = none ; I = declare(_, CB), wx_class_in(CB, _, _, _, Ms), member(M, Ms), wx_src_method(M, L, R, Ps, Ins, B) ), B = block(_).
wx_src_method(method(L, _, R, _, Ps, _, B), L, R, Ps, none, B).
wx_src_method(ctor(L, _, Ps, Ins, B), L, none, Ps, Ins, B).
wx_src_method(dtor(L, _, B), L, none, [], none, B).
wx_src_method(friend(_, Fs), L, R, Ps, none, B) :- is_list(Fs), member(F, Fs), wx_src_method(F, L, R, Ps, none, B).
wx_src_env(Ps, K, Env) :- findall(v(N, T, K), ( member(P, Ps), ( P = param(T, N) ; P = param(T, N, _) ), atom(N) ), Env).
wx_sx(T, _, _, _, _) :- ( var(T) ; atomic(T) ), !, fail.
wx_sx(block(Is), E, R, L, W) :- is_list(Is), !, wx_sx_items(Is, E, R, L, W).
wx_sx('$splice'(Is), E, R, L, W) :- is_list(Is), !, wx_sx_items(Is, E, R, L, W).
wx_sx(lambda(_, Ps, _, B), _, _, L, W) :- !, wx_src_env(Ps, param, E), wx_sx(B, E, base([], [auto]), L, W).
wx_sx(return(L, X), E, R, _, W) :- !, ( wx_sx(X, E, R, L, W) ; wx_move_of(X, Y), ( Y = id(V) -> memberchk(v(V, T, K), E), W = sw(L, ret_move(K, T, R)) ; W = sw(L, temp_move(Y, R)) ) ).
wx_sx(for_each(L, V, Rg, B), E, R, _, W) :- !, ( wx_sx(Rg, E, R, L, W) ; V = var(N, T, _), W = sw(L, range(N, T, Rg)) ; ( V = var(N, T, _) -> E1 = [v(N, T, local)|E] ; E1 = E ), wx_sx(B, E1, R, L, W) ).
wx_sx(assign(Op, A, B), E, R, L, W) :- !, ( wx_sx(A, E, R, L, W) ; wx_sx(B, E, R, L, W) ; wx_chain(A), wx_move_of(B, A1), A1 == A -> W = sw(L, self_move(A)) ; Op \== '%=', A = id(_), A == B -> W = sw(L, self_assign(Op, A)) ; wx_move_of(B, Y), \+ wx_chain(Y), W = sw(L, temp_move(Y, base([], [auto]))) ).
wx_sx(call(F, As), E, R, L, W) :- F \== scoped([std], move), is_list(As), !, ( wx_sx(F, E, R, L, W) ; member(A, As), ( wx_sx(A, E, R, L, W) ; wx_move_of(A, Y), \+ wx_chain(Y), W = sw(L, temp_move(Y, base([], [auto]))) ) ).
wx_sx(cast(T, X), E, R, L, W) :- !, ( wx_sx(X, E, R, L, W) ; T \= base(_, [void]), W = sw(L, c_cast) ).
wx_sx(T, E, R, L0, W) :- T =.. [F|As], ( As = [L1|_], integer(L1), L1 > 0, \+ memberchk(F, [int, uint, long, ulong, llong, ullong, chr, float, bool]) -> L = L1 ; L = L0 ), member(A, As), wx_sx(A, E, R, L, W).
wx_sx_items([I|Is], E, R, L0, W) :- ( wx_sx(I, E, R, L0, W) ; I = declaration(L, _, _, Vs), member(var(_, T, V), Vs), nonvar(V), ( V = init([item(_, V1)]) ; V = ctor([V1]) ; V1 = V ), wx_move_of(V1, Y), Y \= id(_), W = sw(L, temp_move(Y, T))
    ; ( I = declaration(_, _, _, Vs1) -> findall(v(N, T1, local), ( member(var(N, T1, _), Vs1), atom(N) ), E0), append(E0, E, E1) ; E1 = E ), wx_sx_items(Is, E1, R, L0, W) ).
wx_move_of(call(scoped([std], move), [X]), X).
wx_chain(id(N)) :- atom(N).
wx_chain(this).
wx_chain(member(A, N)) :- atom(N), wx_chain(A).
wx_chain(arrow(A, N)) :- atom(N), wx_chain(A).
wx_src_say(S) :- nb_current('$wx_srcw', Ws), Ws \== [], nb_getval('$ir_fn_line', FL), ( compound(S), arg(1, S, L), integer(L), L > 0 -> true ; fail ), partition(wx_src_due(FL, L, S), Ws, Now, Rest), Now \== [], nb_setval('$wx_srcw', Rest), forall(member(sw(_, L1, K), Now), ( catch(wx_src_word(K, S, G, T, Ns), _, fail) -> ( wx_on(G) -> atomic_list_concat([' [-W', G, ']'], Fl), findall(n(L1, N), member(N, Ns), Nl), ir_warn_at(L1, say(T, Fl, Nl)) ; true ) ; true )).
wx_src_due(FL, L, S, sw(FL, L1, K)) :- L1 =< L, ( K = range(N, _, _) -> ck_sub_term(var(N0, _, _), S), N0 == N ; true ).
wx_src_word(ret_move(K, T, R), _, G, W, ['remove std::move call here']) :- wx_class_t(T, C), ( ck_sub_term(auto, R) -> true ; wx_class_t(R, C) ), ( K == param -> G = 'redundant-move', W = 'redundant move in return statement' ; G = 'pessimizing-move', W = 'moving a local object in a return statement prevents copy elision' ).
wx_src_word(temp_move(Y, T), _, 'pessimizing-move', 'moving a temporary object prevents copy elision', ['remove std::move call here']) :- wx_made_of(Y, T1), wx_class_t(T1, C), ( ck_sub_term(auto, T) -> true ; wx_class_t(T, C) ).
wx_src_word(self_move(A), _, 'self-move', W, []) :- wx_typed_name(A, Tx), atomic_list_concat(['explicitly moving variable of type \'', Tx, '\' to itself'], W).
wx_src_word(self_assign(Op, A), _, 'self-assign-overloaded', W, []) :- memberchk(Op, ['=', '-=', '/=', '&=', '|=', '^=']), ccl_type_of(A, T0), wx_class_t(T0, _), wx_typed_name(A, Tx), atomic_list_concat(['explicitly assigning value of variable of type \'', Tx, '\' to itself'], W).
wx_src_word(c_cast, _, 'old-style-cast', 'use of old-style cast', []).
wx_src_word(range(N, T0, Rg), S, 'range-loop-construct', W, [Nt]) :- T0 = base(Q, _), memberchk(const, Q), ck_sub_term(var(N0, T1a, I1), S), N0 == N, !, ( ck_sub_term(auto, T1a) -> ccl_type_of(I1, T1b), ccl_unref(T1b, T1) ; T1 = T1a ), ccl_strip_quals(T1, T2), wx_class_t(T2, _), ( cpp_special_triv(copy, T2), ccl_size_of(T2, Z), Z =< 64 -> fail ; true ), wx_range_text(Rg, T2, Tx, Rx),
    atomic_list_concat(['loop variable \'', N, '\' creates a copy from type \'', Tx], W0), wx_quote_end(W0, W), atomic_list_concat(['use reference type \'', Rx], N0a), wx_quote_end2(N0a, Nt).
wx_quote_end(W0, W) :- atom_concat(W0, '\'', W).
wx_quote_end2(W0, W) :- atom_concat(W0, '\' to prevent copying', W).
%% ... the element's type as clang names it, by the range's: an array's, a vector's of a class of the program's
wx_range_text(Rg, T, Tx, Rx) :- ccl_type_of(Rg, RT0), ccl_unref(RT0, RT), ccl_resolve_type(RT, RR), ( RR = arr(_, _) -> true ; cpp_class_of_type(T, C), \+ cpp_lib_class(C) ), ir_type_aka(T, A), atom_concat('const ', A, Tx), atom_concat(Tx, ' &', Rx).
wx_class_t(T0, C) :- ( catch(cpp_type(T0, T), _, fail) -> true ; T = T0 ), T \= ref(_, _), T \= rref(_, _), T \= ptr(_, _), ( cpp_class_of_type(T, C) -> true ; ccl_resolve_type(T, base(_, [struct(C, _)])) ), !.
wx_made_of(call(id(F), _), T) :- atom(F), nb_getval('$wx_items', Is), ( member(I, Is), ( I = function(_, _, T, F, _, _, _) ; I = declaration(_, _, _, Vs), member(var(F, fn(T, _, _), _), Vs) ) -> true ; wx_class_t(base([], [typedef(F)]), _), T = base([], [typedef(F)]) ).
wx_made_of(braced_temp(X), T) :- wx_made_of(X, T).
wx_typed_name(A, Tx) :- ( catch(ccl_type_of(A, T0), _, fail), T0 \== unknown -> true ; ( A = id(M) ; A = arrow(this, M) ), nb_getval('$ir_fn', D), sub_atom(D, B, 1, _, '.'), sub_atom(D, 0, B, _, C), cpp_class_l(C, cls(_, Data, _, _, _)), member(member(T0, M, _), Data) ), T0 \== unknown, ccl_unref(T0, T), ir_type_aka(T, Tx).
%% ---- A CLASS NAMED WITH ANOTHER KEY, `class A; struct A { };' (clang's isAcceptableTagRedeclaration), off the file's tokens, since the read keeps no key:
%% each `struct N' and `class N' with its scope -- a definition, a declaration alone, a use that finds the nearest --, a specialization, a
%% qualified name and a template's parameter aside. The words wait for the lowering to come to their line
wx_timed_say(L) :- nb_current('$wx_timed', Ws), Ws = [tw(L1, _, _, _)|_], L1 =< L, !, wx_timed_pop(Ws, L, Rest), nb_setval('$wx_timed', Rest).
wx_timed_say(_).
%% ... those of a unit with an error, whose function the build left: each at its line among the words
wx_timed_back :- nb_current('$wx_timed0', Ts), Ts \== [], nb_getval('$ir_warnings', Ws0), wx_timed_in(Ts, Ws0, Ws), nb_setval('$ir_warnings', Ws).
wx_timed_in([], Ws, Ws).
wx_timed_in([tw(L, G, T, Ns)|Ts], Ws0, Ws) :- atomic_list_concat([' [-W', G, ']'], Fl), ( member(w(say(T, Fl, _), _, L), Ws0) -> Ws1 = Ws0 ; wx_timed_put(Ws0, w(say(T, Fl, Ns), none, L), L, Ws1) ), wx_timed_in(Ts, Ws1, Ws).
wx_timed_put([W|Ws0], X, L, [W|Ws]) :- W = w(Y, P, L1), integer(L1), ( L1 > L -> true ; L1 =:= L, \+ ( Y = say(T1, _, _), nb_getval('$wx_timed0', Ts0), memberchk(tw(L1, _, T1, _), Ts0) ) ), \+ ( atom(P), P \== none, \+ nb_current('$ccl_src_file', P) ), !, wx_timed_put(Ws0, X, L, Ws).
wx_timed_put(Ws, X, _, [X|Ws]).
wx_timed_pop([tw(L1, G, T, Ns)|Ws], L, Rest) :- L1 =< L, !, atomic_list_concat([' [-W', G, ']'], Fl), ( nb_current('$ir_fn', file) -> wx_class_say(L1, say(T, Fl, Ns)) ; ir_warn_at(L1, say(T, Fl, Ns)) ), wx_timed_pop(Ws, L, Rest).
wx_timed_pop(Ws, _, Ws).
wx_mm([], _, _, _, _, []) :- !.
wx_mm([tok(kw, template, _), tok(p, '<', _)|Ts], St, _, K, Db, Ws) :- !, wx_mm_angles(Ts, 1, Ts1), wx_mm(Ts1, St, tmpl, K, Db, Ws).
wx_mm([tok(kw, enum, _), tok(kw, _, _)|Ts], St, Tm, K, Db, Ws) :- !, wx_mm(Ts, St, Tm, K, Db, Ws).
wx_mm([tok(kw, namespace, _)|Ts], St, _, K, Db, Ws) :- wx_mm_ns(Ts, [], Ns, Ts1), !, St = [sc(P, _)|_], append(P, Ns, P1), wx_mm(Ts1, [sc(P1, ns)|St], no, K, Db, Ws).
wx_mm([tok(kw, Key, _)|Ts0], St, Tm, K, Db, Ws) :- memberchk(Key, [struct, class]), wx_mm_attrs(Ts0, Ts), Ts = [tok(id, N, L), X|_], !,
    (   ( X = tok(p, '::', _) ; X = tok(p, '<', _) ) -> Ts = [_|Ts1], wx_mm(Ts1, St, no, K, Db, Ws)
    ;   Ts = [_|Ts1], St = [sc(P, _)|_], ( ( X = tok(p, '{', _) ; X = tok(p, ':', _) ; X = tok(id, final, _) ) -> How = def, At = P ; X = tok(p, ';', _) -> How = decl, At = P ; How = use, wx_mm_find(St, N, Db, At) ),
        ( memberchk(t(At, N, Rs), Db) -> true ; Rs = [] ), wx_mm_word(How, Key, N, L, Rs, Tm, Ws, Ws1), Db1 = [t(At, N, [r(Key, L, How)|Rs])|Db],
        ( How == def, wx_mm_open(Ts1, Ts2) -> append(P, [N], P1), wx_mm(Ts2, [sc(P1, cls)|St], no, K, Db1, Ws1) ; wx_mm(Ts1, St, no, K, Db1, Ws1) ) ).
wx_mm([tok(p, '{', _)|Ts], St, _, K, Db, Ws) :- !, St = [sc(P, _)|_], K1 is K + 1, append(P, [K1], P1), wx_mm(Ts, [sc(P1, blk)|St], no, K1, Db, Ws).
wx_mm([tok(p, '}', _)|Ts], St, _, K, Db, Ws) :- !, ( St = [_, S|St1] -> St2 = [S|St1] ; St2 = St ), wx_mm(Ts, St2, no, K, Db, Ws).
wx_mm([tok(p, ';', _)|Ts], St, _, K, Db, Ws) :- !, wx_mm(Ts, St, no, K, Db, Ws).
wx_mm([_|Ts], St, Tm, K, Db, Ws) :- wx_mm(Ts, St, Tm, K, Db, Ws).
wx_mm_angles([T|Ts], D, R) :- ( T = tok(p, '<', _) -> D1 is D + 1 ; T = tok(p, '>', _) -> D1 is D - 1 ; T = tok(p, '>>', _) -> D1 is D - 2 ; D1 = D ), ( D1 =< 0 -> R = Ts ; wx_mm_angles(Ts, D1, R) ).
wx_mm_ns([tok(id, N, _)|Ts], A, Ns, R) :- !, append(A, [N], A1), wx_mm_ns(Ts, A1, Ns, R).
wx_mm_ns([tok(p, '::', _)|Ts], A, Ns, R) :- !, wx_mm_ns(Ts, A, Ns, R).
wx_mm_ns([tok(p, '{', _)|Ts], A, Ns, Ts) :- ( A == [] -> Ns = ['(anonymous)'] ; Ns = A ).
wx_mm_attrs([tok(p, '[', _), tok(p, '[', _)|Ts], R) :- !, append(_, [tok(p, ']', _), tok(p, ']', _)|R0], Ts), !, wx_mm_attrs(R0, R).
wx_mm_attrs([tok(_, A, _), tok(p, '(', _)|Ts], R) :- memberchk(A, ['__attribute__', alignas]), !, wx_past_paren(Ts, 1, R0), wx_mm_attrs(R0, R).
wx_mm_attrs(Ts, Ts).
wx_mm_open([tok(p, '{', _)|Ts], Ts) :- !.
wx_mm_open([T|Ts], R) :- \+ T = tok(p, ';', _), wx_mm_open(Ts, R).
wx_mm_find(St, N, Db, At) :- ( member(sc(P, _), St), memberchk(t(P, N, _), Db) -> At = P ; member(sc(P, K), St), K \== cls -> At = P ).
wx_mm_word(def, Key, N, L, Rs, Tm, Ws, Ws1) :- !, ( Tm == tmpl -> Tt = ' template' ; Tt = '' ), ( \+ memberchk(r(_, _, def), Rs), findall(ML-K, ( member(r(K, ML, _), Rs), K \== Key ), Ms0), Ms0 = [_-K0|_] -> atomic_list_concat(['\'', N, '\' defined as a ', Key, Tt, ' here but previously declared as a ', K0, Tt, '; this is valid, but may result in linker errors under the Microsoft C++ ABI'], T),
      atomic_list_concat(['did you mean ', Key, ' here?'], Nt), findall(n(ML, Nt), member(ML-_, Ms0), Ns), Ws = [tw(L, 'mismatched-tags', T, Ns)|Ws1] ; Ws1 = Ws ).
wx_mm_word(_, Key, N, L, Rs, Tm, Ws, Ws1) :- ( ( member(r(K, PL, def), Rs) -> D = yes ; Rs = [r(K, PL, _)|_], D = no ), K \== Key -> ( Tm == tmpl -> Tt = ' template' ; Tt = '' ), atomic_list_concat([Key, Tt, ' \'', N, '\' was previously declared as a ', K, Tt, '; this is valid, but may result in linker errors under the Microsoft C++ ABI'], T),
      ( D == yes -> atomic_list_concat(['did you mean ', K, ' here?'], Nt), Ns = [n(PL, 'previous use is here'), n(L, Nt)] ; Ns = [n(PL, 'previous use is here')] ), Ws = [tw(L, 'mismatched-tags', T, Ns)|Ws1] ; Ws1 = Ws ).
%% ---- A CLASS'S OWN WORDS where it is complete (clang's CheckCompletedCXXClass), over the class's record: a public destructor that is not virtual
%% beside virtual functions, a member function that hides the base's virtual ones (DiagnoseHiddenVirtualMethods: the first base on each path that
%% has the name, where the function overrides none there, and the using-declarations' aside), an overrider with no `override'
wx_class_words(L) :- ( wx_on('overloaded-virtual') -> true ; wx_on('non-virtual-dtor') -> true ; wx_on('suggest-override') -> true ; wx_on('suggest-destructor-override') ), nb_getval('$wx_items', Is),
    forall(( member(declare(L, CB), Is), wx_class_name(CB, C) ), ( nb_getval('$wx_cls_said', Sd), ( memberchk(C, Sd) -> true ; nb_setval('$wx_cls_said', [C|Sd]), catch(wx_class_word(C, L), _, fail) ) -> true ; true )).
wx_class_name(base(_, [class(_, C0, _, Ms0)]), C) :- is_list(Ms0), ( member(nested(B), Ms0), wx_class_name(B, C1), atom(C1), atom(C0), atomic_list_concat([C0, C1], '.', C) ; C = C0 ), atom(C).
wx_class_word(C, L) :- cpp_class(C, cls(_, _, Ms, _, _, _)), findall(m(ML, N, Qs, Ps, Ret), ( member(method(ML, Qs, Ret, N, Ps, _, _), Ms), \+ memberchk(static, Qs), integer(ML), ML > 0 ), Fs), dr_class_spelled(C, S),
    ( wx_on('non-virtual-dtor'), cpp_polymorphic(C), \+ '$cpp_final'(C), wx_dtor_plain(C, Ms, L, DL) -> atomic_list_concat(['\'', S, '\' has virtual functions but non-virtual destructor'], W0), wx_class_say(DL, say(W0, ' [-Wnon-virtual-dtor]', [])) ; true ),
    ( wx_on('overloaded-virtual') -> forall(( member(m(ML, N, Qs, Ps, Ret), Fs), atom(N), wx_hidden_of(C, N, sig(C, Ps, Qs, Ret), Hs), Hs \== [] ), ( wx_line(ML, N, NL), ( Hs = [_] -> E = '' ; E = s ), atomic_list_concat(['\'', S, '::', N, '\' hides overloaded virtual function', E], W), findall(n(HL, T), ( member(h(B, HL0, HPs, HQs, HRet), Hs), wx_line(HL0, N, HL), dr_class_spelled(B, BS), wx_sig_diff(sig(B, HPs, HQs, HRet), sig(C, Ps, Qs, Ret), DT), atomic_list_concat(['hidden overloaded virtual function \'', BS, '::', N, '\' declared here', DT], T) ), Ns), wx_class_say(NL, say(W, ' [-Woverloaded-virtual]', Ns)) )) ; true ),
    ( wx_on('suggest-override'), \+ ( member(m(_, _, Qs, _, _), Fs), memberchk(override, Qs) ) -> forall(( member(m(ML, N, Qs, Ps, Ret), Fs), atom(N), \+ memberchk(final, Qs), wx_overridden(C, N, sig(C, Ps, Qs, Ret), OL0) ), ( wx_line(ML, N, NL), wx_line(OL0, N, OL), atomic_list_concat(['\'', N, '\' overrides a member function but is not marked \'override\''], W), wx_class_say(NL, say(W, ' [-Wsuggest-override]', [n(OL, 'overridden virtual function is here')])) )) ; true ),
    ( wx_on('suggest-destructor-override'), member(dtor(DL1, DQs, _), Ms), \+ memberchk(override, DQs), cpp_direct_bases(C, Bs), member(B, Bs), wx_vdtor(B), cpp_class(B, cls(_, _, BMs, _, _, _)), member(dtor(BL, _, _), BMs) -> atomic_list_concat(['\'~', S, '\' overrides a destructor but is not marked \'override\''], W1), wx_class_say(DL1, say(W1, ' [-Wsuggest-destructor-override]', [n(BL, 'overridden virtual function is here')])) ; true ).
wx_class_say(L, W) :- nb_getval('$ir_gline', G0), nb_setval('$ir_gline', L), ir_warn(W), nb_setval('$ir_gline', G0).
wx_dtor_plain(C, Ms, L, DL) :- ( member(dtor(DL0, Qs, _), Ms) -> \+ memberchk(virtual, Qs), \+ ( cpp_direct_bases(C, Bs), member(B, Bs), wx_vdtor(B) ), wx_public(C, dtor), DL = DL0 ; \+ ( cpp_direct_bases(C, Bs), member(B, Bs), wx_vdtor(B) ), DL = L ).
wx_vdtor(C) :- catch(cpp_slot(C, '$dtor', 0, _), _, fail), !.
wx_public(C, dtor) :- nb_getval('$wx_items', Is), ( member(declare(_, CB), Is), wx_class_in(CB, K, C, _, Ms), ( K == class -> A0 = private ; A0 = public ), wx_dtor_access(Ms, A0, A) -> ( A == 'public' ) ; true ).
wx_dtor_access([M|Ms], A0, A) :- ( M = access(A1) -> wx_dtor_access(Ms, A1, A) ; M = dtor(_, _, _) -> A = A0 ; wx_dtor_access(Ms, A0, A) ).
%% ... the methods hidden: per path the first class that has the name
wx_hidden_of(C, N, Sig, Hs) :- wx_using_of(C, N, Us), cpp_direct_bases(C, Bs), findall(H, ( member(B, Bs), \+ memberchk(B, Us), wx_hidden_in(B, N, Sig, 8, Hs1), member(H, Hs1) ), Hs0), wx_uniq(Hs0, Hs).
wx_hidden_in(B, N, Sig, D, Hs) :- D > 0, cpp_class(B, cls(_, _, Ms, _, _, _)), findall(h(B, L, Ps, Qs, Ret), member(method(L, Qs, Ret, N, Ps, _, _), Ms), Fs),
    (   Fs \== [] -> ( member(h(_, _, Ps, Qs, Ret), Fs), wx_is_virtual(B, N, sig(B, Ps, Qs, Ret)), wx_same_sig(sig(B, Ps, Qs, Ret), Sig) -> Hs = [] ; findall(F, ( member(F, Fs), F = h(_, _, Ps, Qs, Ret), wx_is_virtual(B, N, sig(B, Ps, Qs, Ret)) ), Hs) )
    ;   D1 is D - 1, cpp_direct_bases(B, Bs), findall(H, ( member(B1, Bs), wx_hidden_in(B1, N, Sig, D1, Hs1), member(H, Hs1) ), Hs) ), !.
wx_using_of(C, N, Us) :- nb_getval('$wx_items', Is), ( member(declare(_, CB), Is), wx_class_in(CB, _, C, _, Ms) -> findall(B, ( member(using(_, name(P)), Ms), P = scoped(Pa, N), last(Pa, B0), ( B0 = tmpl(B, _) -> true ; B = B0 ) ), Us) ; Us = [] ).
wx_is_virtual(B, N, sig(_, Ps, Qs, Ret)) :- ( memberchk(virtual, Qs) -> true ; wx_overridden(B, N, sig(B, Ps, Qs, Ret), _) ), !.
wx_overridden(C, N, Sig, L) :- cpp_direct_bases(C, Bs), member(B, Bs), cpp_class(B, cls(_, _, Ms, _, _, _)), ( member(method(L0, Qs, Ret, N, Ps, _, _), Ms), wx_same_sig(sig(B, Ps, Qs, Ret), Sig), wx_is_virtual(B, N, sig(B, Ps, Qs, Ret)) -> L = L0 ; wx_overridden(B, N, Sig, L) ), !.
wx_same_sig(sig(B, Ps, Qs, _), sig(C, Ps1, Qs1, _)) :- wx_sig_types(B, Ps, Ts), wx_sig_types(C, Ps1, Ts1), Ts == Ts1, wx_cv(Qs, V), wx_cv(Qs1, V1), V == V1.
wx_sig_types(C, Ps, Ts) :- findall(T, ( member(P, Ps), ( P = param(T0, _) ; P = param(T0, _, _) ), T0 \== base([], [void]), cpp_in_class(C, cpp_type(T0, T1)), ( ccl_resolve_type(T1, R), R = base(Q, S) -> T = b(S), Q = Q ; ccl_resolve_type(T1, T) ) ), Ts).
wx_cv(Qs, V) :- findall(Q, ( member(Q, [const, volatile]), memberchk(Q, Qs) ), Vs), ( Vs == [] -> V = unqualified ; atomic_list_concat(Vs, ' ', V0), atomic_list_concat(['\'', V0, '\''], V) ).
%% ... what makes the two differ (clang's HandleFunctionTypeMismatch), the base's first
wx_sig_diff(sig(B, Ps, Qs, Ret), sig(C, Ps1, Qs1, Ret1), T) :- length(Ps, N), length(Ps1, N1), wx_sig_types(B, Ps, Ts), wx_sig_types(C, Ps1, Ts1),
    (   N =\= N1 -> atomic_list_concat([': different number of parameters (', N, ' vs ', N1, ')'], T)
    ;   nth1(I, Ts, X), nth1(I, Ts1, Y), X \== Y -> nth1(I, Ps, P), nth1(I, Ps1, P1), arg(1, P, PT), arg(1, P1, PT1), cpp_in_class(B, cpp_type(PT, QT)), cpp_in_class(C, cpp_type(PT1, QT1)), ir_type_aka(QT, A), ir_type_aka(QT1, A1), wx_ordinal(I, O), atomic_list_concat([': type mismatch at ', O, ' parameter (\'', A, '\' vs \'', A1, '\')'], T)
    ;   cpp_in_class(B, cpp_type(Ret, RT)), cpp_in_class(C, cpp_type(Ret1, RT1)), ccl_resolve_type(RT, RR), ccl_resolve_type(RT1, RR1), RR \== RR1 -> ir_type_aka(RT, A), ir_type_aka(RT1, A1), atomic_list_concat([': different return type (\'', A, '\' vs \'', A1, '\')'], T)
    ;   wx_cv(Qs, V), wx_cv(Qs1, V1), V \== V1 -> atomic_list_concat([': different qualifiers (', V, ' vs ', V1, ')'], T)
    ;   T = '' ), !.
wx_ordinal(I, O) :- J is I mod 10, K is I mod 100, ( K >= 11, K =< 13 -> S = th ; J =:= 1 -> S = st ; J =:= 2 -> S = nd ; J =:= 3 -> S = rd ; S = th ), atom_concat(I, S, O).
wx_uniq([], []).
wx_uniq([X|Xs], [X|Ys]) :- findall(Y, ( member(Y, Xs), Y \== X ), Zs), wx_uniq(Zs, Ys).
%% ---- -Wunused-lambda-capture: a name that the list writes and the body has not, one whose copy runs no code
wx_cap_word(Is, k(L, K, Ws)) :- member(I, Is), wx_plain_item(I), wx_cap_lambda(I, Cs, B, L, K), findall(L1-T, ( member(C, Cs), ( wx_cap_unused(C, B, I, N), wx_cap_text(L, N, L1, T) ; wx_cap_idle(C, B, I, N), wx_line(L, N, L1), atomic_list_concat(['lambda capture \'', N, '\' is not required to be captured for this use'], T) ) ), Ws).
wx_cap_lambda(I, Cs, B, L, K) :- ck_sub_term(X, I), compound(X), X = lambda(Cs, _, _, B), member(at(L, K), Cs).
wx_cap_text(L, N, L1, T) :- wx_line(L, N, L1), atomic_list_concat(['lambda capture \'', N, '\' is not used'], T).
%% ... in a template's text, said in each instance: whether a copy runs code is its type's there
wx_cap_tmpl(Is, k(L, K, Ws)) :- member(I, Is), \+ wx_plain_item(I), wx_cap_lambda(I, Cs, B, L, K), findall(c(L1, N, Kd, T), ( member(C, Cs), ( C = cap(ref, N), Kd = ref ; C = cap(val, N), Kd = val ), atom(N), wx_refs(N, B, 0, _), wx_cap_text(L, N, L1, T) ), Ws), Ws \== [].
wx_plain_item(I) :- I \= template(_, _), I \= template(_, _, _).
%% ... one that operands which are not evaluated name alone, `sizeof(x)'
wx_cap_idle(C, B, I, N) :- ( C = cap(ref, N) -> true ; C = cap(val, N) -> true ; C = cap(init, N, V), wx_lit(V) ), atom(N), wx_refs(N, B, R, _), R > 0, \+ wx_evaluated(B, N), ( C = cap(val, _) -> wx_cap_scalar(N, I) ; true ).
wx_evaluated(T, N) :- nonvar(T), ( T = id(M) -> M == N ; compound(T), functor(T, F, _), \+ memberchk(F, [sizeof, sizeof_type, alignof, alignof_type, noexcept, noexcept_expr, typeof, decltype, base]), T =.. [_|As], member(A, As), wx_evaluated(A, N) ), !.
wx_cap_unused(cap(ref, N), B, _, N) :- atom(N), wx_refs(N, B, 0, _).
wx_cap_unused(cap(val, N), B, I, N) :- atom(N), wx_refs(N, B, 0, _), wx_cap_scalar(N, I).
wx_cap_unused(cap(init, N, V), B, _, N) :- atom(N), wx_refs(N, B, 0, _), wx_lit(V).
%% ... `this' and `*this', where the body names no member that is not static, no `this' and no qualified name: each name of it is its own, a
%% static member or the file's, and each base of the class is the program's
wx_cap_unused(cap(K), B, I, this) :- memberchk(K, [this, star_this]), \+ ( ck_sub_term(X, B), ( X == this ; X == star_this ; compound(X), X = scoped(_, _) ) ), nb_getval('$wx_items', Is),
    ( I = declare(_, CB) -> findall(C, wx_class_in(CB, _, C, _, _), Cs) ; I = function(_, _, _, scoped(Pa, _), _, _, _), last(Pa, C0), Cs = [C0] ), Cs \== [],
    findall(N, ( ck_sub_term(id(N), B), atom(N) ), Ns0), sort(Ns0, Ns), findall(N, ( ck_sub_term(D, B), compound(D), ( D = var(N, _, _) ; D = param(_, N) ; D = param(_, N, _) ), atom(N) ), Os), \+ ( member(N, Ns), \+ memberchk(N, Os), \+ wx_no_member(N, Cs, I, Is) ).
wx_no_member(N, Cs, I, Is) :- \+ ( member(C, Cs), \+ wx_not_of(C, N, Is) ), ( ck_sub_term(D, I), compound(D), ( D = var(N, _, _) ; D = param(_, N) ; D = param(_, N, _) ) ; member(J, Is), ( J = function(_, _, _, N, _, _, _) ; J = declaration(_, _, _, Vs), member(var(N, _, _), Vs) ; ck_sub_term(enumerator(N, _), J) ) ; member(C, Cs), wx_class(Is, _, C, _, Ms), member(M, Ms), wx_static_of(M, N) ), !.
wx_not_of(C, N, Is) :- atom(C), wx_class(Is, _, C, Bs, Ms), !, \+ ( member(M, Ms), ( M = member(_, N, _) ; M = method(_, _, _, N, _, _, _) ), \+ wx_static_of(M, N) ), \+ ( member(M, Ms), \+ M = member(_, _, _), ck_sub_term(member(_, N, _), M) ), \+ ( member(base(_, B), Bs), \+ wx_not_of(B, N, Is) ).
wx_static_of(member(base(Q, _), N, _), N) :- memberchk(static, Q).
wx_static_of(method(_, Q, _, N, _, _, _), N) :- memberchk(static, Q).
wx_cap_scalar(N, I) :- ck_sub_term(D, I), compound(D), ( D = var(N, T, _) ; D = param(T, N) ; D = param(T, N, _) ), !, ( T = ptr(_, _) -> true ; T = base(_, S), catch(cpp_mangle_basic(S, _), _, fail) ), !.
%% ---- A LAMBDA'S WORDS ARE SAID WHERE IT STANDS (its body is read before its statement ends): a mark there, and at the unit's end the words
%% of its call operator, with those of its captures, in the mark's place
wx_lam_mark(S) :- wx_closures(S, Cs), nb_getval('$ir_fn', D), nb_getval('$ir_warnings', Ws), nb_getval('$ir_line', L),
    findall(w(say('$lam'(C), '', []), D, L), ( member(C, Cs), \+ memberchk(w(say('$lam'(C), _, _), _, _), Ws), \+ ( atom_concat(C, '.', C1), sub_atom(D, 0, _, _, C1) ) ), Ms), append(Ms, Ws, Ws1), nb_setval('$ir_warnings', Ws1).
wx_closures(S, Cs) :- functor(S, F, _), memberchk(F, [expr, declaration, return]), findall(C, ( ck_sub_term(T, S), compound(T), T = typedef(C), atom(C), catch('$cpp_closure_at'(C, _, _), _, fail) ), Cs0), Cs0 \== [], sort(Cs0, Cs).
%% ... the words of a call operator taken out of the unit's as its lowering ends, a group of the closure's
wx_lam_of(D, C) :- atom(D), sub_atom(D, 0, _, _, 'lambda.'), sub_atom(D, B, _, _, '.op.'), !, sub_atom(D, 0, B, _, C).
wx_lam_open(D) :- ( wx_lam_of(D, _), nb_current('$ir_warnings', Ws) -> length(Ws, K), nb_setval('$wx_lam_at', K) ; true ).
wx_lam_close(D) :- ( wx_lam_of(D, C), nb_current('$wx_lam_at', K), integer(K), nb_getval('$ir_warnings', Ws), length(Ws, N), M is N - K, M > 0 -> length(New, M), append(New, Old, Ws), nb_setval('$ir_warnings', Old), reverse(New, Gs), nb_getval('$wx_lams', Ls), nb_setval('$wx_lams', [C-Gs|Ls]) ; true ), nb_setval('$wx_lam_at', none).
wx_lam_place :- nb_getval('$ir_warnings', Ws0), ( nb_current('$cpp_warns', Lw0) -> true ; Lw0 = [] ), nb_getval('$wx_caps', Ks), nb_getval('$wx_lams', Gs), reverse(Ws0, Ws1), wx_lam_put(Ws1, Gs, Ks, Ws2), reverse(Lw0, Lw1), wx_lam_put(Lw1, Gs, Ks, Lw2), reverse(Lw2, Lw), nb_setval('$cpp_warns', Lw),   % (a mark that the desugaring's own asking of a global's initializer left, 1.6.218)
    findall(W, ( member(C-Xs, Gs), \+ ( ( member(w(say('$lam'(C1), _, _), _, _), Ws1) ; member(w(say('$lam'(C1), _, _), _, _), Lw1) ; member(_-Ys, Gs), member(w(say('$lam'(C1), _, _), _, _), Ys) ), C1 == C ), member(W, Xs) ), Ls0), wx_lam_put(Ls0, Gs, Ks, Ls), append(Ws2, Ls, Ws3), reverse(Ws3, Ws), nb_setval('$ir_warnings', Ws).
wx_lam_put([], _, _, []).
wx_lam_put([W|Ws], Gs, Ks, Out) :- ( W = w(say('$lam'(C), _, _), D, _) -> findall(X, ( member(C1-Xs0, Gs), C1 == C, member(X, Xs0) ), Xs), wx_lam_put(Xs, Gs, Ks, Ys), wx_lam_caps(C, D, Ks, Zs), append(Ys, Zs, Us), append(Us, Out1, Out) ; Out = [W|Out1] ), wx_lam_put(Ws, Gs, Ks, Out1).
wx_lam_caps(C, _, Ks, Zs) :- '$cpp_closure_at'(C, F, L), findall(C1, '$cpp_closure_at'(C1, F, L), Cs), findall(K, member(k(L, K, _), Ks), Is0), sort(Is0, Is), ( length(Cs, N), length(Is, N), nth1(I, Cs, C), nth1(I, Is, K), member(k(L, K, Ws), Ks) -> true ; Is = [K], Cs = [C], member(k(L, K, Ws), Ks) -> true ; Ws = [] ),
    findall(w(say(T, ' [-Wunused-lambda-capture]', []), none, L1), member(L1-T, Ws), Zs).
%% ---- A TEMPLATE'S OWN WORDS, off the text that the program wrote ([temp.res]; clang reads the definition once): its functions' unused
%% parameters, the variables and the lambdas' whose type names no parameter of it, and the labels. The definition that the lowering
%% walks (ir_tdefs/0) has not the statements that a parameter reaches, and `int y = 1; return a + y;' said y unused there
wx_pat(template(_, TPs, J), _, Dep0, Is, F) :- !, findall(P, ( member(TP, TPs), arg(2, TP, P), atom(P) ), Qs), append(Qs, Dep0, Dep), wx_pat(J, yes, Dep, Is, F).
wx_pat(declare(_, B), T, Dep, Is, F) :- !, wx_pat_class(B, T, Dep, Is, F).
wx_pat(nested(B), T, Dep, Is, F) :- !, wx_pat_class(B, T, Dep, Is, F).
wx_pat(friend(_, Fs), T, Dep, Is, F) :- !, member(M, Fs), wx_pat(M, T, Dep, Is, F).
wx_pat(function(L, _, _, N, Ps, _, B), yes, Dep, Is, f(L, Ps, none, B, Dep1)) :- B = block(_), ( N = scoped(Pa, _), last(Pa, C0), ( C0 = tmpl(C, _) ; C0 = C, atom(C) ), ck_sub_term(class(_, C, _, Ms), Is), is_list(Ms) -> cpp_tdef_members(Ms, Ns), append(Ns, [C|Dep], Dep1) ; Dep1 = Dep ).
wx_pat(method(L, _, _, _, Ps, _, B), yes, Dep, _, f(L, Ps, none, B, Dep)) :- B = block(_).
wx_pat(ctor(L, _, Ps, Ins, B), yes, Dep, _, f(L, Ps, Ins, B, Dep)) :- B = block(_).
wx_pat(ctor_def(L, _, Ps, _, Ins, B), yes, Dep, _, f(L, Ps, Ins, B, Dep)) :- B = block(_).
wx_pat(dtor(L, _, B), yes, Dep, _, f(L, [], none, B, Dep)) :- B = block(_).
wx_pat(dtor_def(L, _, _, B), yes, Dep, _, f(L, [], none, B, Dep)) :- B = block(_).
wx_pat_class(base(_, Ss), T, Dep0, Is, F) :- member(class(_, C, _, Ms), Ss), is_list(Ms), ( T == yes -> cpp_tdef_members(Ms, Ns), append(Ns, [C|Dep0], Dep) ; Dep = Dep0 ), member(M, Ms), wx_pat(M, T, Dep, Is, F).
%% ... each word with the line where its scope ends, in the order that clang says them
wx_pat_words(p(P, f(L, Ps, Ins, B, Dep0)), Ws) :- nb_setval('$wx_in', P), nb_setval('$ir_fn_line', L), cpp_tdef_params(Ps, Dep0, _, Dep), findall(L1-W, wx_fn_word(Ps, t(Ins, B), L1, W), Fs), B = block(Is), wx_pat_block(Is, Dep, Fs, Ws0), wx_last_line(B, L, E), wx_pat_params(Ps, t(Ins, B), L, E, Us), append(Ws0, Us, Ws), nb_setval('$wx_in', none).
wx_pat_params(Ps, B, L, E, Us) :- nb_getval('$wx_in', P0), ( wx_on('unused-parameter') -> findall(E-w(say(W, ' [-Wunused-parameter]', []), P0, L1), ( wx_param(Ps, N, _), wx_refs(N, B, 0, _), \+ wx_in_generic(N), \+ ( member(P, Ps), arg(1, P, PT), ck_sub_term(id(N), PT) ), wx_line(L, N, L1), \+ wx_attr_at(L, L1), atomic_list_concat(['unused parameter \'', N, '\''], W) ), Us) ; Us = [] ).
wx_pat_put(Ws0, E, Ws) :- nb_getval('$wx_in', P0), findall(E-w(say(T, Fl, []), P0, L), ( member(L-w(G, Ps), Ws0), atomic_list_concat(Ps, T), atomic_list_concat([' [-W', G, ']'], Fl) ), Ws).
wx_pat_s(S, _, []) :- ( var(S) ; atomic(S) ), !.
wx_pat_s(block(Is), Dep, Ws) :- !, wx_pat_block(Is, Dep, [], Ws).
wx_pat_s(lambda(_, Ps, _, B), Dep0, Ws) :- !, cpp_tdef_params(Ps, Dep0, _, Dep), wx_pat_s(B, Dep, Ws0), ( nb_current('$wx_pat_l', L), integer(L) -> true ; L = 0 ), wx_last_line(B, L, E), wx_pat_params(Ps, B, L, E, Us), append(Ws0, Us, Ws).
wx_pat_s(for(L, decl(BT, Vs), C, St, B), Dep, Ws) :- !, wx_pat_s([Vs, C, St, B], Dep, Ws0), findall(L1-W, ( append(_, [var(N, T, I)|Vs1], Vs), wx_pat_type(T, I, Dep), wx_var_word(L, N, T, [for(L, decl(BT, [var('$own', none, I)|Vs1]), C, St, B)], L1, W) ), Vw0), keysort(Vw0, Vw), wx_last_line(B, L, E), wx_pat_put(Vw, E, Vw1), append(Ws0, Vw1, Ws).
wx_pat_s(for_each(L, V, R, B), Dep, Ws) :- !, wx_pat_s([R, B], Dep, Ws0), wx_last_line(B, L, E), ( V = var(N, T, _), wx_pat_type(T, R, Dep), wx_var_word(L, N, T, [B], L1, W) -> wx_pat_put([L1-W], E, Vw) ; Vw = [] ), append(Ws0, Vw, Ws).
wx_pat_s(class(_, _, _, _), _, []) :- !.
wx_pat_s([X|Xs], Dep, Ws) :- !, wx_pat_s(X, Dep, W1), wx_pat_s(Xs, Dep, W2), append(W1, W2, Ws).
wx_pat_s(S, Dep, Ws) :- S =.. [_|Xs], ( Xs = [L|_], integer(L), L > 0 -> nb_setval('$wx_pat_l', L) ; true ), wx_pat_s(Xs, Dep, Ws).
wx_pat_block(Is, Dep, Fs, Ws) :- wx_pat_is(Is, Dep, Ws0, Dep1), findall(L-W, ( append(_, [I|Rest], Is), wx_pat_var(I, Rest, Dep1, L, W) ), Vs0), append(Fs, Vs0, Vs1), keysort(Vs1, Vs), wx_last_line(Is, 0, E), wx_pat_put(Vs, E, Vs2), append(Ws0, Vs2, Ws).
wx_pat_is([], Dep, [], Dep).
wx_pat_is([I|Is], Dep0, Ws, Dep) :- wx_pat_s(I, Dep0, W1), ( ( I = declaration(_, _, _, Vs) ; I = typedef(_, Vs) ) -> findall(N, ( member(var(N, T, V), Vs), ( cpp_tdef_dep(T, Dep0) -> true ; ck_sub_term(auto, T), cpp_tdef_dep(V, Dep0) ) ), Ns), append(Ns, Dep0, Dep1) ; Dep1 = Dep0 ), wx_pat_is(Is, Dep1, W2, Dep), append(W1, W2, Ws).
wx_pat_var(declaration(DL, Sto, _, Vs), Rest, Dep, L, W) :- Sto \== extern, append(_, [var(N, T, I)|Vs1], Vs), wx_pat_type(T, I, Dep), wx_var_word(DL, N, T, [declaration(DL, none, base([], []), [var('$own', none, I)|Vs1])|Rest], L, W), \+ ( W = w('unused-but-set-variable', _), ck_sub_term(assign(Op, id(N1), V), Rest), N1 == N, Op \== '=', cpp_tdef_dep(V, Dep) ).
wx_pat_var(bindings(DL, _, Ns, E), Rest, Dep, L, w(G, ['unused variable \'[', Tx, ']\''])) :- G = 'unused-variable', wx_on(G), \+ cpp_tdef_dep(E, Dep), Ns = [N1|_], \+ ( member(N, Ns), \+ ( atom(N), wx_items(Rest, N, 0, 0, 0, _) ) ),
    catch(( ( E = braced_temp(call(id(TN), _)), atom(TN) -> T = base([], [typedef(TN)]) ; ccl_type_of(E, T0), T0 \== unknown, ccl_unref(T0, T) ), ( cpp_class_of_type(T, C) -> \+ cpp_has_dtor(C) ; true ) ), _, fail), wx_line(DL, N1, L), \+ wx_attr_at(DL, L), atomic_list_concat(Ns, ', ', Tx).
%% ... a scalar type of no parameter's, an `auto' by its initializer's
wx_pat_type(T, I, Dep) :- \+ cpp_tdef_dep(T, Dep), ( ck_sub_term(auto, T) -> I \== none, \+ cpp_tdef_dep(I, Dep), catch(ccl_type_of(I, T1), _, fail), T1 \== unknown, wx_scalar(T1) ; wx_scalar(T) ).
wx_last_line(T, L0, L) :- findall(K, ( ck_sub_term(S, T), compound(S), functor(S, F, _), memberchk(F, [declaration, expr, return, if, for, while, do, switch, case, default, for_each, try, label, goto, break, continue, typedef]), arg(1, S, K), integer(K) ), Ks), foldl(wx_max, Ks, L0, L).
wx_max(A, B, C) :- C is max(A, B).
%% ... among the words that the walk of the definition says at once, each before the first past its scope's end; what has no such walk, by its line
wx_pat_take(L, Now0, Now) :- nb_current('$wx_pats', Fs), Fs = [_|_], partition(wx_pat_before(L), Fs, Es, Fs1), wx_pat_all(Es, Pre), ( select(p(none, F), Fs1, Fs2), arg(1, F, L) -> nb_setval('$wx_pats', Fs2), wx_pat_words(p(none, F), Ws), wx_pat_merge(Ws, Now0, Now1) ; nb_setval('$wx_pats', Fs1), Now1 = Now0 ), !, append(Pre, Now1, Now).
wx_pat_take(_, Now, Now).
wx_pat_before(L, p(none, F)) :- arg(1, F, L1), L1 < L.
wx_pat_all(Fs, Ws) :- findall(W, ( member(F, Fs), wx_pat_words(F, Ps), member(_-W, Ps) ), Ws).
%% ... and an instance's: the variables whose type a parameter of the template reaches and that the template's text names nowhere, each at its
%% declaration, with clang's note of what asked the instance; and the words of its flow and of its comparisons
wx_inst_vars(L, Vs) :- wx_ivs(Ks), Ks \== [], forall(( member(var(N, T, _), Vs), memberchk(iv(L, N, L1), Ks), wx_scalar(T) ), wx_say(L1, 'unused-variable', ['unused variable \'', N, '\''])).
wx_inst_caps(S) :- wx_on('unused-lambda-capture'), nb_current('$wx_tcaps', Ts), Ts \== [], wx_closures(S, Cs), forall(( member(C, Cs), '$cpp_closure_at'(C, _, L), member(k(L, _, Ks), Ts), member(c(L1, N, K, T), Ks), ( K == val -> catch(ccl_type_of(id(N), NT), _, fail), wx_scalar(NT) ; true ) ), ir_warn_at(L1, say(T, ' [-Wunused-lambda-capture]', []))).
wx_ivs(Ks) :- ( nb_current('$wx_ivs', Ks0), Ks0 \== none -> true ; nb_getval('$wx_pats0', Fs), findall(K, ( member(p(P, f(_, Ps, _, B, Dep0)), Fs), nb_setval('$wx_in', P), cpp_tdef_params(Ps, Dep0, _, Dep1), wx_iv_names(B, Dep1, Dep), wx_iv(B, Dep, K) ), Ks0), nb_setval('$wx_in', none), nb_setval('$wx_ivs', Ks0) ), Ks = Ks0.
wx_iv_names(B, Dep0, Dep) :- findall(v(N, T, I), ck_sub_term(var(N, T, I), B), Vs), foldl(wx_iv_name, Vs, Dep0, Dep).
wx_iv_name(v(N, T, I), Dep0, Dep) :- ( atom(N), wx_iv_dep(T, I, Dep0) -> Dep = [N|Dep0] ; Dep = Dep0 ).
wx_iv_dep(T, I, Dep) :- ( cpp_tdef_dep(T, Dep) -> true ; ck_sub_term(auto, T), cpp_tdef_dep(I, Dep) ), !.
wx_iv(B, Dep, iv(DL, N, L)) :- ck_sub_term(block(Is), B), append(_, [declaration(DL, Sto, _, Vs)|Rest], Is), Sto \== extern, append(_, [var(N, T, I)|Vs1], Vs), atom(N), wx_iv_dep(T, I, Dep), wx_items([declaration(DL, none, base([], []), [var('$own', none, I)|Vs1])|Rest], N, 0, 0, 0, _), wx_line(DL, N, L), \+ wx_attr_at(DL, L).
wx_pat_merge([], Now, Now).
wx_pat_merge([E-W|Ws], Now0, Now) :- ( append(Pre, [X|Post], Now0), X = w(_, _, XL), integer(XL), XL > E -> append(Pre, [W, X|Post], Now1) ; append(Now0, [W], Now1) ), wx_pat_merge(Ws, Now1, Now).
wx_pat_rest :- nb_current('$wx_pats', Fs), Fs = [_|_], !, nb_setval('$wx_pats', []), wx_pat_all(Fs, All), ( All == [] -> true ; nb_getval('$ir_warnings', Ws0), ( nb_current('$ir_wblocks', Bs) -> true ; Bs = [] ), reverse(Ws0, F0), ir_warn_globals(All, Bs, F0, F1), reverse(F1, Ws1), nb_setval('$ir_warnings', Ws1) ).
wx_pat_rest.
%% ---- the unit's end in C++: the functions and the variables that no other unit sees and nothing names, the blocks' typedefs, the private fields
wx_cpp_end(Us) :- nb_setval('$ir_fn', file), wx_timed_say(1000000000), ( wx_lam_place -> true ; true ), findall(c(P, An, I), wx_cx(Us, P, An, I), Cs), findall(I, member(c(_, _, I), Cs), Is), findall(w(N, L, G, Ws, P), wx_cpp_word(Cs, Is, N, L, G, Ws, P), Ws0), wx_unit_once(Ws0, [], Ws1), forall(member(w(_, L, G, W, P), Ws1), wx_say_in(P, L, G, W)),
    ( wx_on('unused-local-typedef') -> forall(( member(c(P, _, I), Cs), nb_setval('$wx_in', P), wx_cpp_typedef(I, L, N, K) ), wx_say_in(P, L, 'unused-local-typedef', ['unused ', K, ' \'', N, '\''])) ; true ),
    ( wx_on('unused-private-field') -> forall(( member(c(P, _, I), Cs), nb_setval('$wx_in', P), wx_field_word([I], Is, L, N) ), wx_say_in(P, L, 'unused-private-field', ['private field \'', N, '\' is not used'])) ; true ),
    ( wx_on('unused-but-set-global') -> forall(( member(c(none, An, I), Cs), nb_setval('$wx_in', none), wx_set_global(I, An, Is, L, N) ), wx_say_in(none, L, 'unused-but-set-global', ['variable \'', N, '\' set but not used'])) ; true ), nb_setval('$wx_in', none).
%% ... a static scalar that only assignments thrown away name, in the file's own functions
wx_set_global(declaration(DL, Sto, _, Vs), An, Is, L, N) :- Sto \== extern, member(var(N, T, V), Vs), atom(N), wx_plain_type(T), \+ ck_sub_term(volatile, T), ( Sto == static -> true ; An == yes ), \+ wx_runs(V), wx_line(DL, N, L), \+ wx_attr_at(DL, L),
    \+ ( member(I, Is), \+ I = function(_, _, _, _, _, _, _), \+ I = declaration(DL, _, _, _), ck_sub_term(X, I), X == N ), wx_unit_refs(Is, N, R, A), R > 0, R =:= A.
wx_cpp_word(Cs, Is, N, L, G, Ws, P) :- member(c(P, An, I), Cs), nb_setval('$wx_in', P),
    (   I = function(DL, Sto, _, N, _, _, _), atom(N), ( Sto == static -> true ; An == yes ), N \== main, \+ ( P \== none, wx_inline_at(DL, N) ), wx_line(DL, N, L), \+ wx_attr_cpp(Is, N), \+ wx_named(Is, N), G = 'unused-function', Ws = ['unused function \'', N, '\'']
    ;   I = declaration(DL, Sto, _, Vs), member(var(N, T, _), Vs), atom(N), T = fn(_, _, _), ( Sto == static -> true ; An == yes ), wx_line(DL, N, L), \+ wx_attr_at(DL, L), \+ wx_named(Is, N), \+ member(function(_, _, _, N, _, _, _), Is), G = 'unused-function', Ws = ['unused function \'', N, '\'']
    ;   P == none, I = declaration(DL, Sto, _, Vs), Sto \== extern, member(var(N, T, V), Vs), atom(N), wx_plain_type(T), ( Sto == static -> true ; An == yes -> true ; wx_const(T) ), \+ wx_runs(V), wx_line(DL, N, L), \+ wx_attr_at(DL, L), \+ wx_named(Is, N), ( wx_const(T) -> G = 'unused-const-variable' ; G = 'unused-variable' ), Ws = ['unused variable \'', N, '\''] ), wx_on(G).
wx_plain_type(T) :- ( T = ptr(_, _) -> true ; T = arr(_, E) -> wx_plain_type(E) ; T = base(_, S), catch(cpp_mangle_basic(S, _), _, fail) ), !.
%% ... an initializer that runs code, which keeps its object
wx_runs(V) :- ck_sub_term(X, V), compound(X), functor(X, F, _), memberchk(F, [call, new, assign, preinc, predec, postinc, postdec, lambda, throw]), !.
wx_attr_cpp(Is, N) :- member(function(L, _, _, N, _, _, _), Is), wx_line(L, N, L1), wx_attr_at(L, L1), !.
%% ... a name that an item says anywhere but as the one that it declares
wx_named(Is, N) :- member(I, Is), ( I = function(_, _, R, N, Ps, _, B) -> T = f(R, Ps, B) ; I = declaration(_, _, B, Vs), memberchk(var(N, _, _), Vs) -> findall(x(T1, V1), member(var(_, T1, V1), Vs), Xs), T = d(B, Xs) ; T = I ), ck_sub_term(X, T), X == N, !.
wx_cpp_typedef(I, L, N, K) :- ck_sub_term(block(Js), I), append(_, [typedef(DL, Vs)|Rest], Js), member(var(N, _, _), Vs), atom(N), \+ ( ck_sub_term(X, Rest), X == N ), wx_line(DL, N, L), \+ wx_attr_at(DL, L), ( wx_file_toks(Ts), append(_, [tok(_, using, L0), tok(id, N, L)|_], Ts), L0 >= DL -> K = 'type alias' ; K = typedef ).
%% ... a private field that no function of its class, of a class in it or of a friend names, each of them defined here
wx_field_word(Js, Is, L, N) :- member(declare(DL, CB), Js), wx_class_in(CB, K, C, _, Ms), atom(C), ( K == class -> A0 = private ; A0 = public ), wx_private_(Ms, A0, Ps), Ps \== [], wx_defined(C, Ms, Is, Ts), member(member(T, N, V), Ps), atom(N), T \= base(_, [auto]), \+ ( T = base(Q, _), memberchk(static, Q) ), \+ wx_runs(V), wx_field_type(T), \+ ( member(Tx, Ts), ck_sub_term(X, Tx), X == N ), wx_line(DL, N, L), \+ wx_attr_at(DL, L).
wx_field_type(T) :- ( wx_plain_type(T) -> true ; T = base(_, S), \+ S = [_, _|_], ( T = base(_, [typedef(M)]) -> catch(ccl_resolve_type(T, R), _, fail), R \== T, atom(M), wx_plain_type(R) ; fail ) ).
wx_private_([], _, []).
wx_private_([M|Ms], A, Ps) :- ( M = access(A1) -> Ps = Ps1 ; M = member(_, _, _), A == private -> A1 = A, Ps = [M|Ps1] ; A1 = A, Ps = Ps1 ), wx_private_(Ms, A1, Ps1).
wx_defined(C, Ms, Is, Ts) :- \+ ( member(M, Ms), wx_undefined(M, C, Is) ), findall(T, ( member(M, Ms), wx_class_text(M, T) ; member(I, Is), wx_out_text(I, C, Ms, T) ), Ts).
wx_undefined(method(_, _, _, N, Ps, _, none), C, Is) :- length(Ps, K), \+ ( member(I0, Is), ( I0 = template(_, _, I) -> true ; I = I0 ), I = function(_, _, _, scoped(Pa, N1), Ps1, _, _), last(Pa, C), N1 == N, length(Ps1, K) ).
wx_undefined(ctor(_, _, Ps, _, none), C, Is) :- length(Ps, K), \+ ( member(ctor_def(_, C, Ps1, _, _, _), Is), length(Ps1, K) ).
wx_undefined(dtor(_, _, none), C, Is) :- \+ member(dtor_def(_, C, _, _), Is).
wx_undefined(template(_, _, M), C, Is) :- wx_undefined(M, C, Is).
wx_undefined(friend(_, Fs), _, Is) :- member(M, Fs), \+ ( M = method(_, _, _, N, Ps, _, B), ( B \== none -> true ; length(Ps, K), member(function(_, _, _, N, Ps1, _, B1), Is), B1 \== none, length(Ps1, K) ) ), !.
wx_undefined(nested(base(_, [class(_, N, _, Js)])), _, Is) :- ( Js == none -> true ; is_list(Js), member(M, Js), wx_undefined(M, N, Is) ), !.
wx_undefined(nested(base(_, [S])), _, _) :- compound(S), functor(S, F, _), memberchk(F, [struct, union]), arg(2, S, none).
wx_class_text(method(_, _, _, _, _, _, B), B).
wx_class_text(ctor(_, _, Ps, Ins, B), t(Ps, Vs, B)) :- is_list(Ins), findall(V, ( member(init(_, V), Ins), \+ wx_quiet_init(V) ), Vs).
wx_class_text(dtor(_, _, B), B).
wx_class_text(member(T, _, V), t(T, V)).
wx_class_text(nested(B), B).
wx_class_text(template(_, _, M), T) :- wx_class_text(M, T).
wx_class_text(friend(_, Fs), T) :- member(M, Fs), wx_class_text(M, T).
wx_quiet_init(Vs) :- \+ ( ck_sub_term(X, Vs), compound(X), \+ ( X = id(_) ; wx_lit(X) ; X = [_|_] ) ).
wx_out_text(function(_, _, _, scoped(Pa, _), Ps, _, B), C, _, t(Ps, B)) :- memberchk(C, Pa).
wx_out_text(function(_, _, _, N, Ps, _, B), _, Ms, t(Ps, B)) :- atom(N), member(friend(_, Fs), Ms), member(method(_, _, _, N, _, _, _), Fs), !.
wx_out_text(ctor_def(_, C, Ps, _, Ins, B), C, _, t(Ps, Vs, B)) :- is_list(Ins), findall(V, ( member(init(_, V), Ins), \+ wx_quiet_init(V) ), Vs).
wx_out_text(dtor_def(_, C, _, B), C, _, B).
wx_out_text(template(_, _, I), C, Ms, T) :- wx_out_text(I, C, Ms, T).
%% ---- C++'S DECLARATION THAT HIDES ANOTHER (1.6.214; clang's Sema::CheckShadow, DiagnoseShadowingLambdaDecls and CheckShadowingDeclModification), over the
%% source's tree, since the desugaring renames: the scopes are one list, the inner first -- v(Name, Line, Kind), Kind a local, bind (a structured binding),
%% glob(Path) (a namespace's), field(C), sfield(C) (a static member), td(How, Where) (a typedef's or an alias's), en(Where), cpar(C, Line) (a constructor's
%% parameter that a field has the name of) or other --, with a mark fn(Kind) where a function begins, lam(Captures, Body) a lambda's. A lambda's
%% declaration hides a local that the lambda captures alone, and a field where it captures `this'; a local class's function hides no local of the
%% function around it. The words wait for the lowering to come to their line; an own header's function says none
wx_shc_unit(Us, Ws) :- nb_setval('$wx_shw', []), nb_setval('$wx_shn', []), nb_setval('$wx_shq', []), nb_setval('$wx_sht', none), nb_setval('$wx_shf', none), findall(I, ( ir_ut_own_item(Us, none, P, I0), ( P == none -> I = I0 ; I = hdr(P, I0) ) ), Is), nb_setval('$wx_shc', []),
    ( catch(wx_shc_top(Is, [], []), error(_, _), true) -> true ; true ), nb_getval('$wx_shw', Ws0), reverse(Ws0, Ws1), findall(L1-W, ( member(W, Ws1), arg(1, W, L1) ), Ws).
wx_shc_say(L, G, T, Ns) :- ( ( wx_on(G) -> true ; G == 'shadow-field-in-constructor-modified' ) -> nb_getval('$wx_shw', Ws), nb_setval('$wx_shw', [tw(L, G, T, Ns)|Ws]) ; true ).
%% ... the items of a namespace: what each declares is in scope for those after it, and in its later blocks; clang's look for a declaration of the name ends at
%% the innermost namespace and looks into no base (LookupName for a redeclaration)
wx_shc_top([], _, _).
wx_shc_top([I|Is], Pt, E) :- wx_shc_item(I, Pt, E, E1), wx_shc_top(Is, Pt, E1).
wx_shc_item(hdr(P, I), Pt, E, E1) :- !, findall(v(N, h(P, L), K), ( wx_shc_named(I, Pt, N, L, K) ), Vs), append(Vs, E, E1).
wx_shc_item(namespace(_, N0, Is), Pt, E, E1) :- is_list(Is), !, ( N0 = inline(N) -> true ; N = N0 ), append(Pt, [N], P1), nb_getval('$wx_shq', Q0), nb_setval('$wx_shq', P1), nb_getval('$wx_shn', Ns), ( memberchk(P1-Vs, Ns) -> true ; Vs = [] ), wx_shc_top(Is, P1, Vs),
    findall(v(M, L, K), ( member(J, Is), wx_shc_named(J, P1, M, L, K) ), Vs1), append(Vs1, Vs, Vs2), nb_getval('$wx_shn', Ns1), nb_setval('$wx_shn', [P1-Vs2|Ns1]), nb_setval('$wx_shq', Q0), ( ( N == anon ; N0 \== N ) -> append(Vs1, E, E1) ; E1 = E ).   % an unnamed or an inline namespace's are the outer's too
wx_shc_item(I, Pt, E, E1) :- compound(I), functor(I, F, 2), memberchk(F, [extern_c, linkage]), arg(2, I, Js), is_list(Js), !, wx_shc_seq(Js, Pt, E, E1).
wx_shc_item(inline(I), Pt, E, E1) :- !, wx_shc_item(I, Pt, E, E1).
wx_shc_item(I, Pt, E, E1) :- findall(v(N, L, K), wx_shc_named(I, Pt, N, L, K), Vs), append(Vs, E, E1), wx_shc_def(I, E1).
wx_shc_seq([], _, E, E).
wx_shc_seq([I|Is], Pt, E0, E) :- wx_shc_item(I, Pt, E0, E1), wx_shc_seq(Is, Pt, E1, E).
%% ... the names that an item of a namespace declares
wx_shc_named(declaration(L, _, _, Vs), Pt, N, L, K) :- member(var(N, T, _), Vs), atom(N), ( wx_shc_fn(T) -> K = other ; K = glob(Pt) ).
wx_shc_named(function(L, _, _, N, _, _, _), _, N, L, other) :- atom(N).
wx_shc_named(typedef(L, Vs), Pt, N, L, td(How, Pt)) :- member(var(N, _, _), Vs), atom(N), ( wx_shc_alias(L, N) -> How = 'type alias' ; How = typedef ).
wx_shc_named(template(_, _, I), Pt, N, L, other) :- wx_shc_named(I, Pt, N, L, _).
wx_shc_named(declare(L, base(_, Ss)), Pt, N, L, K) :- member(S, Ss), compound(S), ( S = enum(_, Es), is_list(Es), member(enumerator(N, _), Es), K = en(Pt) ; S =.. [F, A|_], ( memberchk(F, [struct, union, enum, enum_class]) -> N = A ; F == class, arg(2, S, N) ), atom(N), N \== anon, K = other ).
wx_shc_named(using(_, _), _, _, _, _) :- fail.
wx_shc_fn(T) :- nonvar(T), ( T = fn(_, _, _) -> true ; catch(ccl_resolve_type(T, fn(_, _, _)), _, fail) ).
wx_shc_alias(L, N) :- wx_src(F), catch(dr_file_tokens(F, Ts), _, fail), append(_, [tok(kw, using, L1), tok(id, N, _)|_], Ts), L1 >= L, !, L1 =:= L.
%% ... a definition: a function's body, a class's members'
wx_shc_def(function(L, _, _, N, Ps, _, B), E) :- !, ( B = block(_) -> ( N = scoped(P, M) -> ( wx_shc_scope(P, E, C, E1) -> true ; C = none, E1 = E ), ( C \== none, wx_shc_static(C, M) -> K = static ; K = method ) ; E1 = E, K = plain, nb_setval('$wx_shf', N) ), wx_shc_fun(L, K, Ps, none, B, E1) ; true ).
wx_shc_def(ctor_def(L, C, _, Ps, Ins, B), E) :- !, ( B = block(_) -> ( wx_shc_scope([C], E, _, E1) -> true ; E1 = E ), wx_shc_fun(L, ctor, Ps, Ins, B, E1) ; true ).
wx_shc_def(dtor_def(L, C, _, B), E) :- !, ( B = block(_) -> ( wx_shc_scope([C], E, _, E1) -> true ; E1 = E ), wx_shc_fun(L, method, [], none, B, E1) ; true ).
wx_shc_def(template(_, TPs, I), E) :- !, nb_getval('$wx_sht', O), nb_setval('$wx_sht', TPs), wx_shc_def(I, E), nb_setval('$wx_sht', O).
wx_shc_def(declare(L, base(_, Ss)), E) :- !, forall(( member(S, Ss), nonvar(S), S = class(_, C, Bs, Ms), is_list(Ms) ), wx_shc_class(L, C, Bs, Ms, E)).
wx_shc_def(declaration(L, _, B, Vs), E) :- !, wx_shc_def(declare(L, B), E), forall(( member(var(_, _, I), Vs), nonvar(I) ), wx_shc_x(I, L, E)).
wx_shc_def(_, _).
%% ... the scope of a member defined out of its class
wx_shc_scope(P, E, C, E1) :- last(P, C0), ( C0 = tmpl(C, _) -> true ; C = C0 ), nb_getval('$wx_shc', Cs), ( memberchk(C-_, Cs) -> wx_shc_frame(C, Fs), append(Fs, E, E1) ; nb_getval('$wx_shn', Ns), member(P1-Vs, Ns), append(_, P, P1), !, E1 = Vs ).
wx_shc_static(C, M) :- nb_getval('$wx_shc', Cs), member(C-cl(_, Ms, _), Cs), member(X, Ms), ( X = template(_, _, Y) -> true ; Y = X ), Y = method(_, Qs, _, M, _, _, _), memberchk(static, Qs), !.
%% ... the members of a class, no base's
wx_shc_frame(C, Fs) :- nb_getval('$wx_shc', Cs), ( memberchk(C-cl(X, Ms, L), Cs) -> wx_shc_members(C, X, Ms, L, Fs) ; Fs = [] ).
wx_shc_members(C, X, Ms, L, Fs) :- findall(v(N, m(C, L, N), K), ( member(M, Ms), wx_shc_member(M, X, N, K) ), Fs).
%% ... a class's name in clang's words: its scopes, a template's parameters
wx_shc_text(C, _) :- \+ atom(C), !, fail.
wx_shc_text(C, X) :- nb_getval('$wx_sht', TPs), ( is_list(TPs) -> findall(A, ( member(tparam(K, N, _), TPs), ( K == pack -> atom_concat(N, '...', A) ; A = N ) ), As), atomic_list_concat(As, ', ', S), atomic_list_concat([C, '<', S, '>'], X) ; X = C ).
wx_shc_member(member(T, N, _), C, N, K) :- atom(N), ( nonvar(T), wx_shc_base(T, Q), memberchk(static, Q) -> K = sfield(C) ; K = field(C) ).
wx_shc_member(method(_, _, _, N, _, _, _), _, N, other) :- atom(N).
wx_shc_member(template(_, _, M), C, N, other) :- wx_shc_member(M, C, N, _).
wx_shc_member(typedef(_, Vs), C, N, td(typedef, class(C))) :- member(var(N, _, _), Vs), atom(N).
wx_shc_member(nested(base(_, Ss)), C, N, K) :- member(S, Ss), compound(S), ( S = enum(_, Es), is_list(Es), member(enumerator(N, _), Es), K = en(class(C)) ; S =.. [F, anon, Ms], memberchk(F, [struct, union]), is_list(Ms), member(member(_, N, _), Ms), atom(N), K = other ; S = class(_, N, _, _), atom(N), K = other ).
wx_shc_base(base(Q, _), Q).
wx_shc_base(arr(_, T), Q) :- wx_shc_base(T, Q).
wx_shc_base(ptr(_, T), Q) :- wx_shc_base(T, Q).
wx_shc_class(L, C, _, Ms, E) :- wx_shc_text(C, X0), !, nb_getval('$wx_shq', Q0), findall(X1, ( member(X2, Q0), ( X2 == anon -> X1 = '(anonymous namespace)' ; X1 = X2 ) ), Q1), append(Q1, [X0], Q2), atomic_list_concat(Q2, '::', X), nb_getval('$wx_shc', Cs), nb_setval('$wx_shc', [C-cl(X, Ms, L)|Cs]), append(Q0, [C], Q), nb_setval('$wx_shq', Q), nb_getval('$wx_sht', O), nb_setval('$wx_sht', none),
    wx_shc_members(C, X, Ms, L, Fs), append(Fs, E, E1), forall(member(M, Ms), wx_shc_in(M, C, E1)), nb_setval('$wx_shq', Q0), nb_setval('$wx_sht', O).
wx_shc_class(_, _, _, _, _).   % ... a specialization's (its words are not said)
wx_shc_in(method(L, Qs, _, _, Ps, _, B), _, E) :- !, ( B = block(_) -> ( memberchk(static, Qs) -> K = static ; K = method ), wx_shc_fun(L, K, Ps, none, B, E) ; true ).
wx_shc_in(ctor(L, _, Ps, Ins, B), _, E) :- !, ( B = block(_) -> wx_shc_fun(L, ctor, Ps, Ins, B, E) ; true ).
wx_shc_in(dtor(L, _, B), _, E) :- !, ( B = block(_) -> wx_shc_fun(L, method, [], none, B, E) ; true ).
wx_shc_in(template(_, TPs, M), C, E) :- !, nb_getval('$wx_sht', O), nb_setval('$wx_sht', TPs), wx_shc_in(M, C, E), nb_setval('$wx_sht', O).
wx_shc_in(friend(_, Fs), C, E) :- is_list(Fs), !, forall(member(F, Fs), ( F = method(L, _, _, _, Ps, _, B), B = block(_) -> wx_shc_fun(L, static, Ps, none, B, E) ; true )), C = C.
wx_shc_in(nested(base(_, Ss)), _, E) :- !, forall(( member(S, Ss), nonvar(S), S = class(_, C1, Bs, Ms), is_list(Ms) ), wx_shc_class(1, C1, Bs, Ms, E)).
wx_shc_in(_, _, _).
%% ... a function: its parameters in a scope of their own, its body's block the same one in C++
wx_shc_fun(L, K, Ps, Ins, B, E) :- nb_getval('$wx_shq', Q0), nb_setval('$wx_shq', []), nb_getval('$wx_sht', O), nb_setval('$wx_sht', none), wx_shc_params(Ps, L, [fn(K)|E], E1), wx_shc_x(Ins, L, E1), B = block(Is), wx_shc_is(Is, L, E1), nb_setval('$wx_shq', Q0), nb_setval('$wx_sht', O), ( K == ctor -> wx_shc_unmod(E1) ; true ).
%% ... a constructor's parameter that hides a field and that the body writes not
wx_shc_unmod([v(N, L, K)|E]) :- !, wx_shc_unmod(E), ( K = cpar(C, L0), nb_getval('$wx_shw', Ws), \+ member(tw(_, 'shadow-field-in-constructor-modified', _, [n(L, _)|_]), Ws) -> atomic_list_concat(['constructor parameter \'', N, '\' shadows the field \'', N, '\' of \'', C, '\''], T), wx_shc_note(L0, N1), wx_shc_say(L, 'shadow-field-in-constructor', T, [N1]) ; true ).
wx_shc_unmod(_).
wx_shc_params([], _, E, E).
wx_shc_params([P|Ps], L, E0, E) :- ( ( P = param(_, N) ; P = param(_, N, _) ), atom(N), N \== anon -> wx_line(L, N, L1), wx_shc_new(param, N, L1, E0, K), E1 = [v(N, L1, K)|E0] ; E1 = E0 ), wx_shc_params(Ps, L, E1, E).
%% ... a block's items
wx_shc_is([], _, _).
wx_shc_is([I|Is], L, E) :- wx_shc_i(I, L, E, E1), wx_shc_is(Is, L, E1).
wx_shc_i(I, _, E, E) :- ( var(I) ; atomic(I) ), !.
wx_shc_i('$splice'(Is), L, E, E1) :- is_list(Is), !, ( member('$bind_names'(Ns, _), Is) -> true ; Ns = [] ), wx_shc_spl(Is, Ns, L, E, E1).
wx_shc_i(declaration(L, Sto, B, Vs), _, E, E1) :- !, wx_shc_i(declare(L, B), L, E, E0), wx_shc_vs(Vs, Sto, L, var, E0, E1).
wx_shc_i(bindings(L, _, Ns, X), _, E, E1) :- is_list(Ns), !, wx_shc_x(X, L, E), wx_shc_bind(Ns, L, E, E1).
wx_shc_i(typedef(L, Vs), _, E, E1) :- !, findall(N, ( member(var(N, _, _), Vs), atom(N) ), Ns), wx_shc_tds(Ns, L, E, E1).
wx_shc_i(declare(L, B), _, E, E1) :- !, ( nonvar(B), B = base(_, Ss), is_list(Ss) -> true ; Ss = [] ), forall(( member(S, Ss), nonvar(S), S = class(_, C, Bs, Ms), is_list(Ms) ), wx_shc_class(L, C, Bs, Ms, E)), findall(N, ( member(S, Ss), nonvar(S), S = enum(_, Es), is_list(Es), member(enumerator(N, _), Es) ), Ns), wx_shc_ens(Ns, L, E, E1).
wx_shc_i(I, L, E, E) :- wx_shc_x(I, L, E).
wx_shc_spl([], _, _, E, E).
wx_shc_spl([I|Is], Ns, L, E0, E) :- ( I = declaration(L1, _, _, [var(N, _, X)]), memberchk(N, Ns) -> ( nonvar(X) -> wx_shc_x(X, L1, E0) ; true ), wx_shc_bind([N], L1, E0, E1) ; wx_shc_i(I, L, E0, E1) ), wx_shc_spl(Is, Ns, L, E1, E).
wx_shc_bind([], _, E, E).
wx_shc_bind([N|Ns], L, E0, E) :- ( atom(N) -> wx_line(L, N, L1), wx_shc_new(bind, N, L1, E0, _), E1 = [v(N, L1, bind)|E0] ; E1 = E0 ), wx_shc_bind(Ns, L, E1, E).
wx_shc_tds([], _, E, E).
wx_shc_tds([N|Ns], L, E0, E) :- wx_line(L, N, L1), wx_shc_new(td, N, L1, E0, _), ( wx_shc_alias(L, N) -> How = 'type alias' ; How = typedef ), nb_getval('$wx_shf', Fn), wx_shc_tds(Ns, L, [v(N, L1, td(How, fn(Fn)))|E0], E).
wx_shc_ens([], _, E, E).
wx_shc_ens([N|Ns], L, E0, E) :- wx_line(L, N, L1), wx_shc_new(en, N, L1, E0, _), wx_shc_ens(Ns, L, [v(N, L1, en(fn))|E0], E).
wx_shc_vs([], _, _, _, E, E).
wx_shc_vs([var(N, T, X)|Vs], Sto, L, H, E0, E) :- !, ( atom(N), \+ sub_atom(N, 0, 1, _, '$') -> wx_line(L, N, L1), ( wx_shc_fn(T) -> K = other ; K = local, ( Sto == extern -> true ; wx_shc_new(H, N, L1, E0, _) ) ), E1 = [v(N, L1, K)|E0] ; E1 = E0 ), ( nonvar(X) -> wx_shc_x(X, L, E1) ; true ), wx_shc_vs(Vs, Sto, L, H, E1, E).
wx_shc_vs([_|Vs], Sto, L, H, E0, E) :- wx_shc_vs(Vs, Sto, L, H, E0, E).
%% ... statements and expressions
wx_shc_x(T, _, _) :- ( var(T) ; atomic(T) ), !.
wx_shc_x(block(Is), L, E) :- is_list(Is), !, wx_shc_is(Is, L, E).
wx_shc_x('$splice'(Is), L, E) :- is_list(Is), !, wx_shc_is(Is, L, E).
wx_shc_x(for(L, I, C, S, B), _, E) :- !, ( nonvar(I), I = decl(_, Vs) -> wx_shc_vs(Vs, none, L, var, E, E1) ; wx_shc_x(I, L, E), E1 = E ), wx_shc_x(C, L, E1), wx_shc_x(S, L, E1), wx_shc_x(B, L, E1).
wx_shc_x(for_each(L, V, R, B), _, E) :- !, wx_shc_x(R, L, E), ( V = bindings(_, Ns) -> wx_shc_bind(Ns, L, E, E1) ; V = var(_, _, _) -> wx_shc_vs([V], none, L, var, E, E1) ; E1 = E ), wx_shc_x(B, L, E1).
wx_shc_x(catch(P, B), L, E) :- !, ( ( P = param(_, N) ; P = param(_, N, _) ), atom(N), N \== anon -> E1 = [v(N, L, local)|E] ; E1 = E ), wx_shc_x(B, L, E1).
wx_shc_x(lambda(Cs, Ps, _, B), L0, E) :- !, ( memberchk(at(L, _), Cs), integer(L) -> true ; L = L0 ), forall(member(cap(init, _, X), Cs), wx_shc_x(X, L, E)), findall(v(N, L, local), ( member(C, Cs), ( C = cap(init, N, _) ; C = cap(init_ref, N, _) ) ), Is), append(Is, [fn(lam(Cs, L, B))|E], E1), wx_shc_params(Ps, L, E1, E2), ( B = block(Bs) -> wx_shc_is(Bs, L, E2) ; true ).
wx_shc_x(assign(_, A, B), L, E) :- !, wx_shc_mod(A, L, E), wx_shc_x(A, L, E), wx_shc_x(B, L, E).
wx_shc_x(T, L, E) :- functor(T, F, 1), memberchk(F, [preinc, postinc, predec, postdec]), !, arg(1, T, A), wx_shc_mod(A, L, E), wx_shc_x(A, L, E).
wx_shc_x(T, L0, E) :- T =.. [F|As], ( As = [L1|_], integer(L1), L1 > 0, \+ memberchk(F, [int, uint, long, ulong, llong, ullong, chr, float, bool]) -> L = L1 ; L = L0 ), ( As = [_, _|_] -> true ; true ), wx_shc_l(As, L, E).
wx_shc_l([], _, _).
wx_shc_l([A|As], L, E) :- wx_shc_x(A, L, E), wx_shc_l(As, L, E).
%% ... a declaration of the name N: the one that it finds in the scopes around it, by what lies between them
wx_shc_new(H, N, L, E, KN) :- ( wx_shc_find(E, N, [], Fs, L0, K0) -> ( wx_shc_hides(H, K0, Fs, N, E, How) -> true ; How = no ) ; How = no, K0 = none ),
    ( H == param, K0 = field(C0), Fs = [ctor|_] -> KN = cpar(C0, L0) ; KN = local ),
    ( How = word(G, Cn) -> wx_shc_words(K0, T), wx_shc_note(L0, N2), append(Cn, [N2], Nts), atom_concat('declaration shadows a ', T, T2), wx_shc_say(L, G, T2, Nts) ; true ).
wx_shc_find([fn(K)|E], N, Fs0, Fs, L, Kd) :- !, wx_shc_find(E, N, [K|Fs0], Fs, L, Kd).
wx_shc_find([v(N0, L0, K0)|_], N, Fs0, Fs, L, Kd) :- N0 == N, !, reverse(Fs0, Fs), L = L0, ( K0 = cpar(_, _) -> Kd = local ; Kd = K0 ).
wx_shc_find([_|E], N, Fs0, Fs, L, Kd) :- wx_shc_find(E, N, Fs0, Fs, L, Kd).
wx_shc_hides(td, td(_, _), _, _, _, word(shadow, [])) :- !.
wx_shc_hides(td, _, _, _, _, _) :- !, fail.
wx_shc_hides(H, en(_), _, _, _, word(shadow, [])) :- !, H == en.
wx_shc_hides(H, K, Fs, N, E, How) :- memberchk(H, [var, param, bind, en]), wx_shc_seen(K), ( Fs = [F|_] -> true ; F = plain ),
    (   K = field(_) -> ( append(_, [F1|_], Fs), F1 \= lam(_, _, _) -> F1 \== static ; true ), \+ ( H == param, F == ctor ), ( F = lam(Cs, _, B), H \== en -> ( wx_shc_this(Cs, B, E) -> How = word(shadow, []) ; How = word('shadow-uncaptured-local', []) ) ; How = word(shadow, []) )
    ;   F = lam(Cs, L, B), H \== en -> ( wx_shc_captured(Cs, L, H, B, N, Cn) -> How = word(shadow, Cn) ; How = word('shadow-uncaptured-local', []) )
    ;   memberchk(K, [local, bind]) -> \+ ( member(F2, Fs), F2 \= lam(_, _, _) ), How = word(shadow, [])
    ;   How = word(shadow, []) ).
wx_shc_seen(K) :- ( memberchk(K, [local, bind]) ; K = glob(_) ; K = field(_) ; K = sfield(_) ), !.
%% ... whether a lambda captures the name, by its list, or by its default where its body uses it
wx_shc_captured(Cs, L, _, _, N, [n(L1, T)]) :- ( member(cap(How, N), Cs), memberchk(How, [val, ref, copy]) -> true ; fail ), !, wx_line(L, N, L1), ( memberchk(cap(default, _), Cs) -> W = implicitly ; W = explicitly ), wx_shc_cap(N, W, T).
wx_shc_captured(Cs, L, H, B, N, [n(L1, T)]) :- H \== param, memberchk(cap(default, _), Cs), wx_shc_uses(B, N), !, wx_line(L, N, L1), wx_shc_cap(N, implicitly, T).
wx_shc_cap(N, W, T) :- atomic_list_concat(['variable \'', N, '\' is ', W, ' captured here'], T).
wx_shc_this(Cs, _, _) :- member(C, Cs), ( C == this ; C = cap(this) ; C = cap(_, this) ; C = cap(star_this) ), !.
wx_shc_this(Cs, B, E) :- memberchk(cap(default, _), Cs), ck_sub_term(X, B), ( X == this ; nonvar(X), X = id(N), atom(N), wx_shc_find(E, N, [], _, _, field(_)) ), !.
wx_shc_uses(T, N) :- nonvar(T), ( T = id(M), M == N -> true ; T = block(Is), is_list(Is) -> wx_shc_uses_is(Is, N) ; compound(T), T =.. [_|As], member(A, As), wx_shc_uses(A, N) ), !.
wx_shc_uses_is([I|Is], N) :- ( I = declaration(_, _, _, Vs), append(Pre, [var(M, _, _)|_], Vs), M == N -> member(var(_, _, X), Pre), wx_shc_uses(X, N) ; wx_shc_uses(I, N) -> true ; wx_shc_uses_is(Is, N) ), !.
%% ... what is hidden, in clang's words, and its line
wx_shc_words(local, 'local variable').
wx_shc_words(bind, 'structured binding').
wx_shc_words(glob(P), T) :- wx_shc_where(P, W), atom_concat('variable in ', W, T).
wx_shc_words(en(fn), 'local variable') :- !.
wx_shc_words(en(P), T) :- wx_shc_where(P, W), atom_concat('variable in ', W, T).
wx_shc_words(field(C), T) :- wx_shc_where(class(C), W), atom_concat('field of ', W, T).
wx_shc_words(sfield(C), T) :- wx_shc_where(class(C), W), atom_concat('static data member of ', W, T).
wx_shc_words(td(How, P), T) :- wx_shc_where(P, W), atomic_list_concat([How, ' in ', W], T).
wx_shc_where([], 'the global namespace') :- !.
wx_shc_where(class(C), W) :- !, atomic_list_concat(['\'', C, '\''], W).
wx_shc_where(fn(F), W) :- !, atomic_list_concat(['function \'', F, '\''], W).
wx_shc_where(P, W) :- findall(X, ( member(X0, P), ( X0 == anon -> X = '(anonymous)' ; X = X0 ) ), Xs), atomic_list_concat(Xs, '::', S), atomic_list_concat(['namespace \'', S, '\''], W).
wx_shc_note(L, n(L1, 'previous declaration is here')) :- integer(L), !, L1 = L.
wx_shc_note(h(P, L), n(P, L1, 'previous declaration is here')) :- !, L1 = L.
wx_shc_note(m(C, L, N), n(L1, 'previous declaration is here')) :- ( wx_shc_field_line(C, L, N, L1) -> true ; L1 = L ).
%% ... a member's line: its name in the class's braces, in no parentheses, before what ends a declarator
wx_shc_field_line(C, L, N, L1) :- wx_src(F), catch(dr_file_tokens(F, Ts), _, fail), append(_, [tok(kw, K, L0), tok(id, C, _)|R], Ts), integer(L0), L0 >= L, memberchk(K, [struct, class, union]), wx_mm_open(R, R1), !, wx_shc_fl(R1, 0, N, L1).
wx_shc_fl([tok(p, P, _)|Ts], D, N, L) :- memberchk(P, ['{', '(', '[']), !, D1 is D + 1, wx_shc_fl(Ts, D1, N, L).
wx_shc_fl([tok(p, P, _)|Ts], D, N, L) :- memberchk(P, ['}', ')', ']']), !, D > 0, D1 is D - 1, wx_shc_fl(Ts, D1, N, L).
wx_shc_fl([tok(id, N, L0), tok(p, P, _)|_], 0, N, L) :- memberchk(P, [';', ',', '=', '{', '[', ':']), !, L = L0.
wx_shc_fl([_|Ts], D, N, L) :- wx_shc_fl(Ts, D, N, L).
%% ... an assignment or a step of a constructor's parameter that a field has the name of, said once
wx_shc_mod(id(N), L, E) :- atom(N), member(X, E), ( X = v(N0, L1, K), N0 == N ), !, ( K = cpar(C, L0) -> nb_getval('$wx_shw', Ws), atomic_list_concat(['modifying constructor parameter \'', N, '\' that shadows a field of \'', C, '\''], T), wx_shc_note(L0, N1), atomic_list_concat(['variable \'', N, '\' is declared here'], T1), Nts = [n(L1, T1), N1], ( member(tw(_, _, T, Nts), Ws) -> true ; wx_shc_say(L, 'shadow-field-in-constructor-modified', T, Nts) ) ; true ).
wx_shc_mod(_, _, _).
%% ---- THE IMPLICIT CONVERSIONS OF C (1.6.214; clang's AnalyzeImplicitConversions and CheckImplicitConversion: -Wconversion's groups and
%% -Wdouble-promotion): each full expression is walked as clang's worklist walks it, a node's own conversion first and then its operands, the last one
%% first, and a conversion is judged by the range of the value (GetExprRange, approximate), which wx_cr/3 gives, r(Bits, nn) of a value that is not
%% negative, r(Bits, neg) else. A constant's own words are the lowering's (ir_const_conv_word/4)
wx_cv_on :- ( ccl_lang(cpp), wx_on('zero-as-null-pointer-constant') -> true ; wx_on('implicit-int-conversion') -> true ; wx_on('sign-conversion') -> true ; wx_on('shorten-64-to-32') -> true ; wx_on('float-conversion') -> true ; wx_on('implicit-float-conversion') -> true ; wx_on('implicit-int-float-conversion') -> true ; wx_on('double-promotion') -> true ; wx_on('implicit-int-conversion-on-negation') ).
wx_cv_stmt(expr(L, E)) :- !, wx_cv_full(L, E, none).
wx_cv_stmt(return(L, E)) :- !, E \== none, nb_getval('$ir_fn', F), ccl_type_of(id(F), T0), ccl_resolve_type(T0, fn(R, _, _)), wx_cv_full(L, E, R).
wx_cv_stmt(declaration(L, _, _, Vs)) :- !, wx_cv_vars(Vs, L).
wx_cv_stmt(if(L, C, _, _)) :- !, wx_cv_cond_of(L, C).
wx_cv_stmt(while(L, C, _)) :- !, wx_cv_cond_of(L, C).
wx_cv_stmt(switch(L, E, _)) :- !, wx_cv_full(L, E, none).
wx_cv_stmt(for(L, I, C0, S0, _)) :- !, ( nonvar(I), I = decl(_, Vs) -> wx_cv_vars(Vs, L), wx_cv_named(Vs, C0, C), wx_cv_named(Vs, S0, S) ; C = C0, S = S0, ( I == none -> true ; wx_cv_full(L, I, none) ) ), ( C == none -> true ; wx_cv_cond_of(L, C) ), ( S == none -> true ; wx_cv_full(L, S, none) ).
wx_cv_stmt(_).
%% ... a for's own names, which are in no scope yet, by their types
wx_cv_named([], E, E).
wx_cv_named([V|Vs], E0, E) :- ( V = var(N, T, _), atom(N) -> ccl_term_subst(id(N), cast(T, id(N)), E0, E1) ; E1 = E0 ), wx_cv_named(Vs, E1, E).
wx_cv_vars([], _).
wx_cv_vars([var(_, T, I0)|Vs], L) :- ( I0 == none -> true ; ( ccl_lang(cpp) -> T1 = keep(T) ; T1 = T ), ( I0 = ctor([I]), \+ wx_cv_class(T) -> true ; I = I0 ), wx_cv_full(L, I, T1) ), wx_cv_vars(Vs, L).
wx_cv_vars([_|Vs], L) :- wx_cv_vars(Vs, L).
wx_cv_class(T) :- ccl_resolve_type(T, base(_, [S])), compound(S), \+ functor(S, enum, _).   % C++'s class: its constructor's call has the conversions
wx_cv_full(L0, E, T) :- ( integer(L0), L0 =:= 0, nb_current('$ir_line_seen', L1), integer(L1) -> L = L1 ; L = L0 ), nb_setval('$wx_cvl', L), ( catch(wx_cvx(E, T), error(_, _), true) -> true ; true ).
wx_cv_do(L, C) :- ( nb_current('$ccl_do_lines', Ds), memberchk(L-LC, Ds) -> true ; LC = L ), wx_cv_on, wx_cv_cond_of(LC, C).   % a do's condition, after its body (1.6.218)
wx_cv_cond_of(L, C) :- ( ccl_lang(cpp) -> wx_cv_full(L, C, base([], [bool])) ; wx_cv_full(L, C, none), wx_cv_bool(C) ).
%% ... a floating value where C asks a truth value
wx_cv_bool(C) :- ( ccl_lang(c), wx_cv_type(C, T), wx_cv_fp(T, _), \+ catch(ir_fp_value(C, _), _, fail) -> wx_cv_say('float-conversion', ['implicit conversion turns floating-point number into integer: ', from(C, T), ' to \'_Bool\''], C) ; true ).
wx_cv_at(S) :- wx_fx(S), ( ccl_lang(cpp), wx_vla_sizes(S) -> true ; true ), ( ccl_lang(cpp), wx_dc_stmt(S) -> true ; true ), ( wx_cv_on, wx_cv_stmt(S) -> true ; true ).
%% ---- one expression, and the type that its place gives it, or none
wx_cvx(E, _) :- ( var(E) ; atomic(E) ), !.
wx_cvx(init(Is), T0) :- !, ( T0 = keep(T) -> true ; T0 = lv(_, T) -> true ; T = T0 ), wx_cv_items(Is, T, Ps), reverse(Ps, Rs), wx_cv_all(Rs).
wx_cvx(cond(C, A, B), T) :- !, ( ( T = lv(Lv, T1) ; T = lib(T1), Lv = lib ; T = keep(T1), Lv = keep ) -> true ; T1 = T, Lv = none ), nb_setval('$wx_cvto', Lv), wx_cv_cond(C, A, B, T1), nb_setval('$wx_cvto', none).
wx_cvx(E, T0) :- ( T0 == none -> true ; T0 = lv(Lv, T) -> nb_setval('$wx_cvto', Lv), wx_cv_conv(E, T, no), nb_setval('$wx_cvto', none) ; T0 = lib(T) -> nb_setval('$wx_cvto', lib), wx_cv_conv(E, T, no), nb_setval('$wx_cvto', none) ; T0 = keep(T) -> nb_setval('$wx_cvto', keep), wx_cv_conv(E, T, no), nb_setval('$wx_cvto', none) ; wx_cv_conv(E, T0, no) ), wx_cv_in(E).
wx_cv_all([]).
wx_cv_all([p(E, T)|Ps]) :- wx_cvx(E, T), wx_cv_all(Ps).
wx_cv_in(cast(T, X)) :- ccl_lang(cpp), wx_cv_zero(X), wx_cv_ptr(T), !, wx_cv_zero_say.
wx_cv_in(ccast(_, T, X)) :- !, wx_cv_in(cast(T, X)).
wx_cv_in(cast(_, X)) :- !, wx_cvx(X, none).
wx_cv_in(compound_lit(T, I)) :- !, wx_cvx(I, T).
wx_cv_in(E) :- functor(E, F, _), memberchk(F, [stmt_expr, sizeof, sizeof_type, alignof, alignof_type, generic, offsetof, str, int, uint, long, ulong, float, chr, id, label_addr, lambda, block_lit]), !.
wx_cv_in(assign('=', A, B)) :- !, wx_cvx(A, none), ( wx_cv_type(A, TA) -> wx_cvx(B, lv(A, TA)) ; wx_cvx(B, none) ).
wx_cv_in(assign(Op, A, B)) :- !, wx_cvx(A, none), ( wx_cv_type(A, TA), wx_cv_type(B, TB), ccl_is_arith(TA), ccl_is_arith(TB), \+ memberchk(Op, ['<<=', '>>=']) -> ccl_usual(TA, TB, CT0), wx_cv_sugar(CT0, TA, TB, CT), wx_cvx(B, CT), wx_cv_compound(A, B, TA, CT) ; wx_cvx(B, none) ).
wx_cv_in(bin(Op, A, B)) :- ccl_lang(cpp), memberchk(Op, ['&&', '||']), !, wx_cvx(B, base([], [bool])), wx_cvx(A, base([], [bool])).
wx_cv_in(not(A)) :- ccl_lang(cpp), !, wx_cvx(A, base([], [bool])).
wx_cv_in(bin(Op, A, B)) :- memberchk(Op, ['&&', '||']), !, wx_cv_bool(A), wx_cv_bool(B), wx_cvx(B, none), wx_cvx(A, none).
wx_cv_in(not(A)) :- !, wx_cv_bool(A), wx_cvx(A, none).
wx_cv_in(bin(Op, A, B)) :- wx_cv_otype(A, TA), wx_cv_otype(B, TB), ccl_is_arith(TA), ccl_is_arith(TB), !,
    (   memberchk(Op, ['<<', '>>']) -> wx_cvx(B, none), wx_cvx(A, none)
    ;   ccl_usual(TA, TB, CT0), wx_cv_sugar(CT0, TA, TB, CT1), ( ( wx_cv_madet(A, size) ; wx_cv_madet(B, size) ), wx_ct(CT1, r(64, nn)), wx_cv_madet(bin('+', A, B), size) -> CT = lib(CT1) ; CT = CT1 ), ( memberchk(Op, ['==', '!=', '<', '>', '<=', '>=']) -> ( wx_cv_mixed(TA, TB, CT1), \+ wx_cv_decided(Op, A, B, CT1) -> wx_cvx(A, none), wx_cvx(B, none) ; wx_cvx(A, CT), wx_cvx(B, CT) ) ; wx_cvx(B, CT), wx_cvx(A, CT) ) ).
wx_cv_in(call(F, As)) :- !, ( wx_cv_type(F, FT0), ( ccl_resolve_type(FT0, ptr(_, FT1)) -> true ; FT1 = FT0 ), ccl_resolve_type(FT1, fn(_, Ps, _)) -> true ; F = id(FN), wx_cv_bsig(FN, BT) -> Ps = [param(BT, anon)] ; Ps = [] ), wx_cv_args(As, Ps, Qs0), ( wx_cv_libfn(F) -> wx_cv_lib(Qs0, Qs) ; Qs = Qs0 ), reverse(Qs, Rs), wx_cv_all(Rs), wx_cvx(F, none).
wx_cv_in(bin(Op, A, B)) :- ccl_lang(cpp), memberchk(Op, ['==', '!=']), ( wx_cv_zero(B) -> X = B, Y = A ; wx_cv_zero(A), X = A, Y = B ), wx_cv_type(Y, T), wx_cv_ptr(T), !, wx_cv_conv(X, T, no), wx_cvx(Y, none).
wx_cv_in(E) :- E =.. [_|As0], findall(p(A, none), ( member(A, As0), compound(A) ), Ps), reverse(Ps, Rs), wx_cv_all(Rs).
%% ... the bit builtins' parameter
wx_cv_bsig(N, T) :- atom(N), member(B, [popcount, clz, ctz, parity]), member(X-S, [''-[unsigned, int], l-[unsigned, long], ll-[unsigned, long, long]]), atomic_list_concat(['__builtin_', B, X], N), !, T = base([], S).
%% ... a library builtin's size_t is clang's own `__size_t'
wx_cv_libfn(id(N)) :- atom(N), catch(dr_lib_fn(N, _, _), _, fail), !.
wx_cv_lib([], []).
wx_cv_lib([p(E, T)|Ps], [p(E, T1)|Qs]) :- ( T = base(_, [typedef(size_t)]) -> T1 = lib(T) ; T1 = T ), wx_cv_lib(Ps, Qs).
wx_cv_args([], _, []).
wx_cv_args([A|As], Ps0, [p(A, T)|Qs]) :- ( Ps0 = [P|Ps], P \= param(base([], [void]), anon), arg(1, P, T0) -> T = T0 ; Ps = [], wx_cv_type(A, TA), wx_cv_fp(TA, K), K < 53 -> T = base([], [double]) ; Ps = [], T = none ), wx_cv_args(As, Ps, Qs).
%% ... the type of a usual conversion's result keeps the typedef of the operand that has the type, where both have it the one that they share
wx_cv_sugar(CT, TA, TB, T) :- ( wx_cv_same(TA, TB) -> ( wx_cv_unqual(TA, UA), wx_cv_unqual(TB, UB), UA == UB -> T = UA ; ccl_resolve_type(CT, T) ) ; wx_cv_same(TA, CT) -> wx_cv_unqual(TA, T) ; wx_cv_same(TB, CT) -> wx_cv_unqual(TB, T) ; T = CT ).
wx_cv_unqual(T0, T) :- ( ir_unqual(T0, T1) -> T = T1 ; T = T0 ).
wx_cv_mixed(TA, TB, CT) :- ccl_is_integer(CT), \+ wx_cv_signed(CT), ( wx_cv_signed(TA) -> \+ wx_cv_signed(TB) ; wx_cv_signed(TB) ), !.
%% ... a comparison with a constant that the other operand's type decides keeps the conversions
wx_cv_decided(Op, A, B, CT) :- wx_ct(CT, r(W, _)), ( wx_cfold(B, V) -> \+ wx_cfold(A, _), C = B, O = A, Op1 = Op ; wx_cfold(A, V), C = A, O = B, memberchk(Op-Op1, ['<'-'>', '>'-'<', '<='-'>=', '>='-'<=']) ), \+ memberchk(Op, ['==', '!=']),
    ( W < 60 -> wx_decided(Op, A, C, O, W) ; V =:= -1 -> memberchk(Op1, ['>', '<=']) ; V =:= 0, memberchk(Op1, ['<', '>=']) ), !.
wx_cv_signed(T) :- ccl_resolve_type(T, R), ir_signed(R).
%% ... an operand's, a bit-field narrower than an int promoted
wx_cv_otype(E, T) :- ( wx_bitfield(E, W, S), ( W < 32 ; W =:= 32, S == s ) -> T = base([], [int]) ; wx_cv_type(E, T) ).
wx_cv_type(bin(Op, A, B), T) :- memberchk(Op, ['+', '-', '*', '/', '%', '&', '|', '^']), wx_cv_otype(A, TA), wx_cv_otype(B, TB), ccl_is_arith(TA), ccl_is_arith(TB), !, ccl_usual(TA, TB, CT), wx_cv_sugar(CT, TA, TB, T).
wx_cv_type(E, T) :- catch(ccl_type_of(E, T0), _, fail), T0 \== unknown, ccl_unref(T0, T).
%% ... the items of an initializer's list with their places' types; where a brace is left out no more is said
wx_cv_items(Is, T0, Ps) :- ( T0 \== none, ccl_resolve_type(T0, T) -> true ; T = none ), ( T = arr(_, ET) -> wx_cv_elems(Is, ET, Ps) ; T = base(_, [S]), compound(S), S =.. [K, _, _|_], memberchk(K, [struct, union]), ccl_members_of(T, Ms) -> wx_cv_membs(Is, Ms, Ms, Ps) ; Is = [item([], E)] -> Ps = [p(E, T0)] ; Ps = [] ).
wx_cv_elems([item(Ds, E)|Is], ET, [p(E, ET)|Ps]) :- ( Ds == [] -> true ; Ds = [D], functor(D, at, 1) ), wx_cv_fits(E, ET), !, wx_cv_elems(Is, ET, Ps).
wx_cv_elems(_, _, []).
wx_cv_membs([item(Ds, E)|Is], Ms0, All, [p(E, T)|Ps]) :- ( Ds == [] -> Ms0 = [member(T, _, _)|Ms1] ; Ds = [D], ( D = name(N) ; D = field(N) ; D = N ), atom(N), append(_, [member(T, N, _)|Ms1], All) ), wx_cv_fits(E, T), !, wx_cv_membs(Is, Ms1, All, Ps).
wx_cv_membs(_, _, _, []).
wx_cv_fits(E, T) :- ( E = init(_) ; E = str(_) ; E = compound_lit(_, _) ; ccl_resolve_type(T, R), \+ R = arr(_, _), \+ ( R = base(_, [S]), compound(S), functor(S, F, _), memberchk(F, [struct, union]), \+ ( wx_cv_type(E, ET), ccl_resolve_type(ET, base(_, [S1])), compound(S1) ) ) ), !.
%% ---- a conditional's arms as if each stood in its place
wx_cv_cond(C, A, B, T) :- ( ccl_lang(cpp) -> wx_cvx(C, base([], [bool])) ; wx_cv_bool(C), wx_cvx(C, none) ), nb_setval('$wx_cvs', no), wx_cv_arm(A, T), wx_cv_arm(B, T).
wx_cv_arm(cond(C, A, B), T) :- !, wx_cv_cond(C, A, B, T).
wx_cv_arm(E, T) :- wx_cvx(E, none), ( T == none -> true ; wx_cv_conv(E, T, yes) ).
wx_cv_compound(A, _, TA, CT) :- wx_cv_fp(CT, KC), !, ( wx_cv_fp(TA, KA) -> ( KA < KC -> wx_cv_say('implicit-float-conversion', ['implicit conversion when assigning computation result loses floating-point precision: ', ty(CT), ' to ', to(A, TA)], A) ; true ) ; ccl_is_integer(TA) -> wx_cv_say('float-conversion', ['implicit conversion turns floating-point number into integer: ', ty(CT), ' to ', to(A, TA)], A) ; true ).
wx_cv_compound(_, _, _, _).
%% ---- one conversion (CheckImplicitConversion)
%% ... C++'s literal zero for a pointer (-Wzero-as-null-pointer-constant)
wx_cv_zero(E) :- ( E = int(0) ; E = long(0) ), wx_on('zero-as-null-pointer-constant'), !.
%% ... no more of them than the line has zeros, since a default argument's is written elsewhere
wx_cv_zero_say :- nb_getval('$wx_cvl', L), ( nb_current('$wx_zeros', z(L, K0)) -> true ; K0 = 0 ), wx_src(F), catch(dr_file_tokens(F, Ts), _, fail), findall(x, ( member(tok(K1, V, L), Ts), ( memberchk(K1, [int, long]), V == 0 ; K1 == num, V = [0'0|Z], \+ ( member(C, Z), \+ memberchk(C, [0'l, 0'L, 0'u, 0'U]) ) ) ), Xs), length(Xs, N), !, ( K0 < N -> K is K0 + 1, nb_setval('$wx_zeros', z(L, K)), wx_cv_say('zero-as-null-pointer-constant', ['zero as null pointer constant'], int(0)) ; true ).
wx_cv_zero_say.
wx_cv_ptr(T) :- ccl_resolve_type(T, R), ( R = ptr(_, _) ; R = memptr(_, _, _) ), !.
wx_cv_conv(E, T, _) :- ccl_lang(cpp), wx_cv_zero(E), wx_cv_ptr(T), !, wx_cv_zero_say.
wx_cv_conv(E, T, Arm) :- wx_cv_type(E, S), ( wx_cv_same(S, T) -> true ; wx_cv_judge(E, S, T, Arm) ), !.
wx_cv_conv(_, _, _).
wx_cv_same(S, T) :- ccl_type_canon(S, K1), ccl_type_canon(T, K2), K1 == K2.
wx_cv_judge(E, S, T, _) :- ccl_is_complex(S), !, ( ccl_is_complex(T), ccl_complex_real(S, SR), ccl_complex_real(T, TR), wx_cv_fp(SR, KS) -> ( wx_cv_fp(TR, KT) -> ( KS > KT -> wx_cv_say('implicit-float-conversion', ['implicit conversion loses floating-point precision: ', from(E, S), ' to ', to(T)], E) ; KS < KT -> wx_cv_say('double-promotion', ['implicit conversion increases floating-point precision: ', from(E, S), ' to ', to(T)], E) ; true ) ; wx_cv_say('float-conversion', ['implicit conversion turns floating-point number into integer: ', from(E, S), ' to ', to(T)], E) ) ; true ).   % GNU's and C99's complex values by their elements
wx_cv_judge(E, S, T, _) :- wx_cv_fp(S, KS), !,
    (   wx_cv_fp(T, KT) -> ( KS > KT -> ( catch(ir_fp_value(E, V), _, fail), wx_cv_exact(V, KT) -> true ; wx_cv_say('implicit-float-conversion', ['implicit conversion loses floating-point precision: ', from(E, S), ' to ', to(T)], E) ) ; KS < KT -> wx_cv_say('double-promotion', ['implicit conversion increases floating-point precision: ', from(E, S), ' to ', to(T)], E) ; true )
    ;   ccl_is_integer(T), \+ catch(ir_fp_value(E, _), _, fail) -> wx_cv_say('float-conversion', ['implicit conversion turns floating-point number into integer: ', from(E, S), ' to ', to(T)], E) ; true ).
wx_cv_judge(E, S, T, _) :- wx_cv_fp(T, KT), !, ccl_is_integer(S), ( wx_cfold(E, _) -> true ; wx_ct(S, r(SW, _)), wx_cr(E, SW, r(W, _)), W > KT -> wx_cv_say('implicit-int-float-conversion', ['implicit conversion from ', from(E, S), ' to ', to(T), ' may lose precision'], E) ; true ).
wx_cv_judge(E, S, T, Arm) :- ccl_is_integer(S), ccl_is_integer(T), ccl_resolve_type(T, RT), \+ ( RT = base(_, Ss), ( memberchk('_Bool', Ss) ; memberchk(bool, Ss) ) ), wx_ct(S, r(SW, SK)), wx_cr(E, SW, r(LW, LK)), wx_ct(T, r(TW, TK)),
    (   LW > TW -> ( ( wx_cfold(E, _) ; wx_cbig(E, _) ) -> true ; E = neg(_) -> wx_cv_say('implicit-int-conversion-on-negation', ['implicit conversion loses integer precision: ', from(E, S), ' to ', to(T), ' on negation'], E) ; TW =:= 32, SW =:= 64 -> wx_cv_say('shorten-64-to-32', ['implicit conversion loses integer precision: ', from(E, S), ' to ', to(T)], E) ; wx_cv_say('implicit-int-conversion', ['implicit conversion loses integer precision: ', from(E, S), ' to ', to(T)], E) )
    ;   TW > SW, E = neg(_), SK == nn -> ( TK == nn -> wx_cv_say('implicit-int-conversion', ['higher order bits are zeroes after implicit conversion'], E) ; wx_cv_say('sign-conversion', ['the resulting value is always non-negative after implicit conversion'], E) )
    ;   TW =:= LW, TK == neg, LK == nn, SK == neg, wx_cfold(E, _) -> true
    ;   ( TK == nn, LK == neg ; TK == neg, LK == nn, LW =:= TW ), \+ ( SK == TK, \+ wx_cv_enum(S), \+ wx_cv_enum(T) ), \+ ( wx_cv_enum(S), wx_cv_enum(T) ) -> ( Arm == yes -> W1 = 'operand of ? changes signedness: ' ; W1 = 'implicit conversion changes signedness: ' ), wx_cv_say('sign-conversion', [W1, from(E, S), ' to ', to(T)], E)
    ;   true ).
wx_cv_enum(T) :- ccl_resolve_type(T, base(_, [E])), compound(E), functor(E, enum, _).
%% a floating type's precision, and whether a constant is the same in it
wx_cv_fp(T, K) :- ccl_resolve_type(T, base(_, S)), \+ ccl_decimal_kind(T, _), ( memberchk('_Complex', S) -> fail ; memberchk('_Float16', S) -> K = 11 ; memberchk(float, S) -> K = 24 ; memberchk(double, S) -> ( memberchk(long, S) -> ( ccl_size_of(T, 8) -> K = 53 ; pp_arch(arm64) -> K = 113 ; K = 64 ) ; K = 53 ) ; memberchk('__float128', S) -> K = 113 ), !.
wx_cv_exact(V, K) :- number(V), X is abs(float(V)), ( X =:= 0.0 -> true ; K >= 53 -> true ; ( K =:= 24 -> Hi = 3.4028235677973366e38, Lo = 1.1754943508222875e-38 ; Hi = 65520.0, Lo = 6.103515625e-05 ), X < Hi, X >= Lo, wx_cv_scaled(X, K, Y), Y =:= float(truncate(Y)) ).
wx_cv_scaled(X, K, Y) :- Top is 2.0 ** K, Low is 2.0 ** (K - 1), wx_cv_scale(X, Low, Top, Y).
wx_cv_scale(X, Low, Top, Y) :- ( X >= Top -> X1 is X / 2.0, wx_cv_scale(X1, Low, Top, Y) ; X < Low -> X1 is X * 2.0, wx_cv_scale(X1, Low, Top, Y) ; Y = X ).
%% ---- the range of a value (GetExprRange)
wx_cfold(E, V) :- ( catch(ccl_const_eval(E, V0), _, fail) -> true ; ir_cobj_any, catch(( ir_cobj_fold(E, 4, E1), E1 \== E, ccl_const_eval(E1, V0) ), _, fail) ), integer(V0), !, V = V0.
wx_cbig(cast(_, L), W) :- !, wx_cbig(L, W).   % LL's
wx_cbig(L, W) :- functor(L, F, 1), memberchk(F-W, [int-63, long-63, llong-63, uint-64, ulong-64, ullong-64]), arg(1, L, big(_)), !.
wx_ct(T0, r(W, K)) :- ccl_resolve_type(T0, T), ( T = base(_, S), ( memberchk('_Bool', S) ; memberchk(bool, S) ) -> W = 1, K = nn ; ccl_size_of(T, Z), W is Z * 8, ( ir_signed(T) -> K = neg ; K = nn ) ).
wx_cr(E, M, R) :- wx_cfold(E, V), !, wx_bits(V, r(W0, K)), W is min(W0, M), R = r(W, K).
wx_cr(E, M, R) :- wx_cr_(E, M, R0), !, R = R0.
wx_cr(E, _, r(W, K)) :- wx_bitfield(E, W, S), !, ( S == s -> K = neg ; K = nn ).
wx_cr(E, _, r(W, K)) :- wx_enum_bits(E, P, Ng), !, ( Ng =:= 0 -> W = P, K = nn ; W is max(P + 1, Ng), K = neg ).   % C++'s enumeration by its values
wx_cr(E, _, R) :- wx_cv_type(E, T), wx_ct(T, R).
wx_cr_(cond(C, A, B), M, R) :- ( wx_cfold(C, V) -> ( V =\= 0 -> wx_cr(A, M, R) ; wx_cr(B, M, R) ) ; wx_cv_type(cond(C, A, B), T), wx_crc(A, T, M, RA), wx_crc(B, T, M, RB), wx_cjoin(RA, RB, R) ).
wx_cr_(L, _, r(W, nn)) :- wx_cbig(L, W).   % a literal past 60 bits
wx_cr_(comma(_, B), M, R) :- wx_cr(B, M, R).
wx_cr_(assign('=', A, B), M, R) :- wx_cv_type(A, T), wx_crc(B, T, M, R).
wx_cr_(not(_), _, r(1, nn)).
wx_cr_(bin(Op, _, _), _, r(1, nn)) :- memberchk(Op, ['==', '!=', '<', '>', '<=', '>=', '&&', '||']).
wx_cr_(bin('<<', A, _), M, R) :- ( A == int(1) -> wx_cv_type(A, T), wx_ct(T, r(W, _)), R = r(W, nn) ; ccl_type_of(A, T0), ccl_promote(T0, T), wx_ct(T, r(W, K)), W1 is min(W, M), R = r(W1, K) ).
wx_cr_(bin('>>', A, B), M, r(W, K)) :- ccl_type_of(A, T0), ccl_promote(T0, T), wx_crc(A, T, M, r(W0, K)), ( wx_cfold(B, N), N >= 0 -> ( N >= W0 -> ( K == nn -> W = 0 ; W = 1 ) ; W is W0 - N ) ; W = W0 ).
wx_cr_(bin(Op, A, B), M, r(W, K)) :- memberchk(Op, ['+', '-', '*', '/', '%', '&', '|', '^']), wx_cv_otype(A, TA), wx_cv_otype(B, TB), ccl_is_integer(TA), ccl_is_integer(TB), ccl_usual(TA, TB, CT), wx_ct(CT, r(OW, OK)), wx_crc(A, CT, OW, RA),
    (   Op == '/', wx_cfold(B, D), D > 0 -> RA = r(LW, LK), wx_width(D, 0, LD0), LD is LD0 - 1, ( LD >= LW -> ( LK == nn -> W = 0 ; W = 1 ) ; W is min(LW - LD, M) ), K = LK
    ;   wx_crc(B, CT, OW, RB), ( Op == '/' -> RA = r(LW, LK), RB = r(_, RK), ( LK == nn, RK == nn -> K = nn ; K = neg ), W = LW ; wx_cop(Op, RA, RB, r(W0, K0)), ( OK == nn -> K = nn ; K = K0 ), W is min(W0, M) ) ).
wx_cr_(neg(A), M, r(W, K)) :- wx_cv_type(neg(A), T), wx_ct(T, r(_, TK)), wx_crc(A, T, M, r(W0, K0)), ( TK == nn -> W = W0, K = K0 ; W is min(W0 + 1, M), K = neg ).
wx_cr_(bitnot(A), M, r(W, K)) :- wx_cv_type(bitnot(A), T), wx_ct(T, r(_, TK)), wx_crc(A, T, M, r(W0, K0)), ( TK == nn -> W = W0, K = K0 ; ( K0 == nn -> W is min(W0 + 1, M) ; W = W0 ), K = neg ).
wx_cr_(T, M, R) :- functor(T, F, 1), memberchk(F, [pos, preinc, predec, postinc, postdec, paren]), arg(1, T, A), wx_cr(A, M, R).
%% ... an operand through its implicit conversion
wx_crc(A, CT, M, R) :- wx_ct(CT, r(OW, OK)), ( wx_cfold(A, V0) -> ( ( OW >= 60 ; V0 >= 0, OW > 31 ) -> ( V0 < 0, OK == nn -> R = r(OW, nn) ; wx_bits(V0, r(W0, K0)), W2 is min(W0, M), R = r(W2, K0) ) ; V1 is V0 mod (1 << OW), ( OK == neg, V1 >= (1 << (OW - 1)) -> V is V1 - (1 << OW) ; V = V1 ), wx_bits(V, r(W0, K0)), W2 is min(W0, M), R = r(W2, K0) ) ; wx_cv_type(A, TA), wx_cv_same(TA, CT) -> wx_cr(A, M, R) ; wx_cv_type(A, TA), \+ ccl_is_integer(TA) -> R = r(OW, OK) ; M1 is min(M, OW), wx_cr(A, M1, r(W, K)), ( W >= OW -> R = r(OW, OK) ; ( K == nn -> true ; OK == nn ) -> R = r(W, nn) ; R = r(W, neg) ) ).
wx_cjoin(r(WA, KA), r(WB, KB), r(W, K)) :- ( KA == nn -> VA = WA ; VA is WA - 1 ), ( KB == nn -> VB = WB ; VB is WB - 1 ), ( KA == nn, KB == nn -> K = nn, W is max(VA, VB) ; K = neg, W is max(VA, VB) + 1 ).
wx_cop('&', r(WA, KA), r(WB, KB), r(W, K)) :- !, W0 is max(WA, WB), ( KA == nn -> W1 is min(W0, WA) ; W1 = W0 ), ( KB == nn -> W is min(W1, WB) ; W = W1 ), ( ( KA == nn ; KB == nn ) -> K = nn ; K = neg ).
wx_cop('%', r(WA, KA), r(WB, KB), r(W, KA)) :- !, ( KA == nn -> VA = WA ; VA is WA - 1 ), ( KB == nn -> VB = WB ; VB is WB - 1 ), ( KA == nn -> W is min(VA, VB) ; W is min(VA, VB) + 1 ).
wx_cop(_, A, B, R) :- wx_cjoin(A, B, R).
%% ---- the words: the types in clang's, at the line of the value's name in its statement
wx_cv_say(G, _, _) :- \+ wx_on(G), !.
wx_cv_say(G, Ps0, E) :- wx_cv_parts(Ps0, Ps), atomic_list_concat(Ps, W), atomic_list_concat([' [-W', G, ']'], Fl), nb_getval('$wx_cvl', L0), ( E = bin(Op, A, B), wx_op_from(L0, Op, A, B, L) -> true ; wx_cv_name(E, N) -> wx_line(L0, N, L) ; L = L0 ), ir_warn_at(L, say(W, Fl, [])).
wx_cv_parts([], []).
wx_cv_parts([P|Ps], Qs) :- ( P = from(E, T) -> ( wx_cv_made(E, T, A) -> true ; ccl_lang(cpp), wx_written_of(E, M) -> ir_fmt_tx('$mty'(M, T), A) ; E = bin(_, _, _), \+ catch(ir_sugar(E, _), _, fail) -> ir_type_aka(T, A) ; ir_src_aka(E, T, A) ), Qs = ['\'', A, '\''|Qs1] ; P = ty(T) -> ir_type_aka(T, A), Qs = ['\'', A, '\''|Qs1] ; P = to(T) -> ( nb_current('$wx_cvto', Lv), Lv \== none -> ( Lv == lib -> ir_fmt_tx('$size_t', A) ; Lv == keep -> ir_type_aka(T, A) ; wx_cv_unqual(T, U), ir_type_aka(U, A) ) ; ( ir_unqual(T, U) -> true ; U = T ), ir_type_aka(U, A) ), Qs = ['\'', A, '\''|Qs1] ; P = to(Lv, T) -> ir_src_aka(Lv, T, A), Qs = ['\'', A, '\''|Qs1] ; Qs = [P|Qs1] ), wx_cv_parts(Ps, Qs1).
%% ... sizeof's and a pointer difference's type by clang's own names, through the arithmetic
wx_cv_made(E, T, A) :- wx_cv_madet(E, K), wx_ct(T, r(64, S)), ( K == size, S == nn -> ir_fmt_tx('$size_t', A) ; K == diff, S == neg -> char_code(C, 1), atom_concat('__ptrdiff_t\' (aka \'long', C, A) ).
wx_cv_madet(E, size) :- ( functor(E, F, 1), memberchk(F, [sizeof, sizeof_type, alignof, alignof_type]) ; E = call(F, _), ( F == id('__builtin_strlen') ; wx_cv_libfn(F), wx_cv_type(E, base(_, [typedef(size_t)])) ) ), !.
wx_cv_madet(bin('-', A, B), diff) :- wx_cv_type(A, TA), \+ ccl_is_arith(TA), wx_cv_type(B, TB), \+ ccl_is_arith(TB), !.
wx_cv_madet(bin(Op, A, B), K) :- memberchk(Op, ['+', '-', '*', '/', '%', '&', '|', '^']), ( wx_cv_madet(A, K) ; wx_cv_madet(B, K) ), !, \+ ( member(X, [A, B]), \+ wx_cv_madet(X, _), wx_cv_type(X, T), wx_ct(T, r(64, _)) ).
wx_cv_name(id(N), N) :- !, atom(N).
wx_cv_name(E, N) :- compound(E), E =.. [_|As], member(A, As), wx_cv_name(A, N), !.
%% ---- C'S ARRAY PARAMETER WITH ANOTHER BOUND than the declaration before it gave (1.6.214; -Warray-parameter, clang's mergeParamDeclTypes and
%% EquivalentArrayTypes): `argument 'a' of type 'int[4]' with mismatched bound', a pointer none, and an array of no bound equal to one of a star
wx_ap(function(L, _, _, N, Ps, _, _)) :- atom(N), !, wx_ap_one(N, L, Ps).
wx_ap(declaration(L, _, _, Vs)) :- forall(( member(var(N, T, _), Vs), atom(N), T = fn(_, Ps, _) ), wx_ap_one(N, L, Ps)).
wx_ap_one(N, L, Ps) :- ( nb_current('$wx_aps', As) -> true ; As = [] ), ( memberchk(ap(N, L0, Ps0), As) -> wx_ap_two(Ps, Ps0, L, L0) ; true ), nb_setval('$wx_aps', [ap(N, L, Ps)|As]).
wx_ap_two([P|Ps], [Q|Qs], L, L0) :- !, ( wx_ap_arr(P, B, E, N), wx_ap_arr(Q, B0, E0, N0), catch(ck_same_type(E, E0), _, fail), \+ wx_ap_equal(B, B0) -> wx_ap_at(P, N, L, L1, T), wx_ap_at(Q, N0, L0, L2, T0), atomic_list_concat(['argument \'', N, '\' of type \'', T, '\' with mismatched bound'], W), atomic_list_concat(['previously declared as \'', T0, '\' here'], W0), wx_class_say(L1, say(W, ' [-Warray-parameter]', [n(L2, W0)])) ; true ), wx_ap_two(Ps, Qs, L, L0).
wx_ap_two(_, _, _, _).
wx_ap_arr(P, B, E, N) :- arg(1, P, T0), arg(2, P, N0), ( atom(N0), N0 \== anon -> N = N0 ; N = '' ), ( T0 = arr(_, _) -> T = T0 ; ccl_resolve_type(T0, T) ), T = arr(B, E).
wx_ap_equal(B, B0) :- ( wx_ap_open(B), wx_ap_open(B0) -> true ; wx_ap_open(B) -> fail ; wx_ap_open(B0) -> fail ; wx_const_val(B, V) -> ( wx_const_val(B0, V0) -> V =:= V0 ; fail ) ; \+ wx_const_val(B0, _) ).
wx_ap_open(B) :- ( B == none ; B == '$star' ), !.
%% ... the parameter's line, and its type as it is written, `int[static 5]'
wx_ap_at(P, N, L, L1, T) :- ( N == '' -> L1 = L ; wx_line(L, N, L1) ), arg(1, P, T0), ( T0 = arr(_, _) -> T2 = T0 ; ccl_resolve_type(T0, T2) ), ir_type_text(T2, T1), ( N \== '', wx_src(F), catch(dr_file_tokens(F, Ts), _, fail), append(_, [tok(id, N, L1), tok(p, '[', _), tok(_, X, _), tok(_, Y, _)|_], Ts), ( X == static -> In = 'static ' ; X == '*', Y == ']', In = '*' ), sub_atom(T1, K, 1, _, '['), !, K1 is K + 1, sub_atom(T1, 0, K1, _, A), sub_atom(T1, K1, _, 0, Z) -> atomic_list_concat([A, In, Z], T) ; T = T1 ).
%% ---- A `;' THAT ENDS NOTHING (1.6.214; -Wextra-semi, clang's ConsumeExtraSemi), off the file's tokens, since the read keeps none: in a class or a C struct, after
%% a member function's definition or not, and outside of a function, where C++11 takes it (-Wc++98-compat-extra-semi). A brace is a class's, a namespace's,
%% a function's or a list's by the tokens of its declaration; those of a line that follow one another say one word
wx_xs_read(KWs) :- ( ( wx_on('extra-semi') -> true ; wx_on('c++98-compat-extra-semi') -> true ; wx_on('c++11-extra-semi') ), nb_current('$ccl_src_file', F), catch(dr_file_tokens(F, Ts), _, fail), wx_xs(Ts, [out], [], none, KWs) -> true ; KWs = [] ).
wx_xs([], _, _, _, []).
wx_xs([tok(p, ';', L)|Ts0], St, H, Last, Ws) :- !, ( H == [] -> wx_xs_word(St, Last, L, Ws, Ws1), wx_xs_same(Ts0, L, Ts), Last1 = none ; Ts = Ts0, Ws1 = Ws, ( H = [D, tok(p, '=', _)|_], ( D = tok(_, default, _) ; D = tok(_, delete, _) ) -> Last1 = fn ; Last1 = none ) ), wx_xs(Ts, St, [], Last1, Ws1).
wx_xs([tok(p, O, L)|Ts0], St, H, _, Ws) :- memberchk(O, ['(', '[']), !, ( ccl_scan_group(Ts0, 1, Ts) -> true ; Ts = [] ), wx_xs(Ts, St, [tok(g, O, L)|H], none, Ws).
wx_xs([tok(p, '{', L)|Ts0], St, H, _, Ws) :- !, wx_xs_kind(H, K), ( K = in(C) -> wx_xs(Ts0, [C|St], [], none, Ws) ; ( ccl_scan_group(Ts0, 1, Ts) -> true ; Ts = [] ), ( K == fn -> wx_xs(Ts, St, [], fn, Ws) ; wx_xs(Ts, St, [tok(g, '{', L)|H], none, Ws) ) ).
wx_xs([tok(p, '}', L)|Ts], St, _, _, Ws) :- !, ( St = [C, S|St1] -> St2 = [S|St1] ; St2 = St, C = out ), ( C == out -> H = [] ; H = [tok(g, '{', L)] ), wx_xs(Ts, St2, H, none, Ws).
wx_xs([tok(p, ':', _)|Ts], St, [tok(_, A, _)], _, Ws) :- memberchk(A, [public, private, protected]), !, wx_xs(Ts, St, [], none, Ws).
wx_xs([tok(kw, template, _), tok(p, '<', _)|Ts0], St, H, _, Ws) :- !, wx_mm_angles(Ts0, 1, Ts), wx_xs(Ts, St, H, none, Ws).
wx_xs([T|Ts], St, H, _, Ws) :- wx_xs(Ts, St, [T|H], none, Ws).
wx_xs_same([tok(p, ';', L)|Ts0], L, Ts) :- !, wx_xs_same(Ts0, L, Ts).
wx_xs_same(Ts, _, Ts).
%% ... a brace's kind, by the tokens before it, the last one first
wx_xs_kind(H, in(out)) :- ( member(tok(_, namespace, _), H) ; H = [tok(_, _, _), tok(_, extern, _)] ), !.
wx_xs_kind(H, list) :- ( member(tok(p, '=', _), H), \+ member(tok(_, operator, _), H) ; member(tok(_, enum, _), H) ), !.
wx_xs_kind(H, in(cls(K))) :- append(Pre, [tok(_, K, _)|_], H), memberchk(K, [struct, union, class]), \+ member(tok(g, '(', _), Pre), !.
wx_xs_kind(H, K) :- ( append(Pre, [tok(p, ':', _)|R], H), member(tok(g, '(', _), R), Pre = [tok(id, _, _)|_] -> K = list ; member(tok(g, '(', _), H) -> K = fn ; K = list ).
wx_xs_word([out|_], _, L, Ws0, Ws) :- !, ( ccl_lang(c) -> G = 'extra-semi', T = 'extra \';\' outside of a function' ; ccl_std_at_least(11) -> G = 'c++98-compat-extra-semi', T = 'extra \';\' outside of a function is incompatible with C++98' ; G = 'c++11-extra-semi', T = 'extra \';\' outside of a function is a C++11 extension' ), ( wx_on(G) -> Ws0 = [L-tw(L, G, T, [])|Ws] ; Ws0 = Ws ).
wx_xs_word([cls(K)|_], Last, L, Ws0, Ws) :- ( Last == fn -> T = 'extra \';\' after member function definition' ; atomic_list_concat(['extra \';\' inside a ', K], T) ), ( wx_on('extra-semi') -> Ws0 = [L-tw(L, 'extra-semi', T, [])|Ws] ; Ws0 = Ws ).
%% ---- AN IMPLICIT COPY OF A CLASS THAT DECLARES THE OTHER ONE (1.6.214; -Wdeprecated-copy of -Wextra, clang's diagnoseDeprecatedCopyOperation): the first use of a
%% class's implicit copy constructor where the class declares a copy assignment, of its implicit copy assignment where it declares a copy constructor, and of
%% either where it declares a destructor (-Wdeprecated-copy-with-dtor), said at that declaration with a note of the use, once a class and kind. The
%% uses are the lowering's: a class's value that is an lvalue at a declaration, an argument and a return, and an assignment that no operator took
wx_dc_on :- ( wx_on('deprecated-copy') -> true ; wx_on('deprecated-copy-with-user-provided-copy') -> true ; wx_on('deprecated-copy-with-dtor') -> true ; wx_on('deprecated-copy-with-user-provided-dtor') ).
wx_dc_stmt(declaration(L, _, _, Vs)) :- wx_dc_on, forall(( member(var(_, T, E), Vs), nonvar(E), wx_dc_class(T, C), wx_dc_lvalue(E, C) ), wx_dc_use(C, ctor, L)).
wx_dc_stmt(return(L, E)) :- wx_dc_on, compound(E), nb_getval('$ir_fn', F), ccl_type_of(id(F), FT0), ccl_resolve_type(FT0, fn(R, _, _)), \+ R = ref(_, _), \+ R = rref(_, _), wx_dc_value(E, C), wx_dc_use(C, ctor, L).
wx_dc_stmt(expr(L, E)) :- compound(E), E = call(_, _), wx_dc_expr(E, L).   % a statement's own call
wx_dc_expr(E, L) :- wx_dc_on, ( E = assign('=', A, _) -> ccl_type_of(A, T), wx_dc_class(T, C), wx_dc_use(C, assign, L) ; E = call(F, As), is_list(As), wx_cv_type(F, FT0), ( ccl_resolve_type(FT0, ptr(_, FT1)) -> true ; FT1 = FT0 ), ccl_resolve_type(FT1, fn(_, Ps, _)), forall(( wx_dc_pair(Ps, As, F, A), wx_dc_value(A, C) ), wx_dc_use(C, ctor, L)) ).
%% ... an argument by value, and what the implicit copy constructor's own call copies
wx_dc_pair([P|Ps], [A|As], F, X) :- ( arg(1, P, T), compound(A), ( T = ref(_, T1), F = id(N), As == [], wx_class_t(T1, C), atom(N), atom_concat(C, '.', C1), sub_atom(N, 0, K, _, C1), sub_atom(N, K, _, 0, N1), atomic_list_concat(Cs, '.', C), last(Cs, C2), atom_concat(C2, '.', C3), sub_atom(N1, 0, _, _, C3) -> true ; T \= ref(_, _), T \= rref(_, _) ), X = A ; wx_dc_pair(Ps, As, F, X) ).
wx_dc_value(E, C) :- ccl_type_of(E, T0), ccl_unref(T0, T), wx_dc_class(T, C), wx_dc_lvalue(E, C).
wx_dc_class(T0, C) :- \+ T0 = ref(_, _), \+ T0 = rref(_, _), \+ T0 = ptr(_, _), wx_class_t(T0, C), \+ cpp_lib_class(C).
wx_dc_lvalue(E, C) :- compound(E), functor(E, F, _), memberchk(F, [id, deref, member, arrow, index]), ccl_type_of(E, T0), ccl_unref(T0, T), wx_class_t(T, C).
wx_dc_use(C, K, _) :- nb_current('$wx_dcs', Ds), memberchk(C-K, Ds), !.
wx_dc_use(C, K, UL) :- ( nb_current('$wx_dcs', Ds) -> true ; Ds = [] ), nb_setval('$wx_dcs', [C-K|Ds]),
    (   wx_dc_source(C, Ms), \+ wx_dc_decl(Ms, K, C, _, _), ( member(dtor(L, _, B), Ms) -> D = dtor ; ( K == ctor -> D = assign ; D = ctor ), wx_dc_decl(Ms, D, C, L, B) ), integer(L), L > 0
    ->  ( ( B == default ; ccl_deleted_body(B, _) ) -> H = 'user-declared' ; H = 'user-provided' ), ( D == dtor -> ( B == default -> G = 'deprecated-copy-with-dtor' ; G = 'deprecated-copy-with-user-provided-dtor' ) ; B == default -> G = 'deprecated-copy' ; G = 'deprecated-copy-with-user-provided-copy' ),
        dr_class_spelled(C, S), wx_dc_name(K, KN), wx_dc_name(D, DN), ( wx_on(G) -> atomic_list_concat(['definition of implicit ', KN, ' for \'', S, '\' is deprecated because it has a ', H, ' ', DN], W), atomic_list_concat([' [-W', G, ']'], Fl), atomic_list_concat(['in implicit ', KN, ' for \'', S, '\' first required here'], NT), ir_warn_at(L, say(W, Fl, [n(UL, NT)])) ; true )
    ;   true ).
%% ... the class as the source writes it, a template's by its name: the record keeps no defaulted member
wx_dc_source(C, Ms) :- dr_class_spelled(C, S0), ( sub_atom(S0, B, _, _, '<') -> sub_atom(S0, 0, B, _, S1) ; S1 = S0 ), atomic_list_concat(Ps, '::', S1), last(Ps, N), nb_current('$wx_items', Is), member(I, Is), ( I = declare(_, X) ; I = template(_, _, declare(_, X)) ), wx_class_in(X, _, N, _, Ms), !.
wx_dc_name(ctor, 'copy constructor').
wx_dc_name(assign, 'copy assignment operator').
wx_dc_name(dtor, destructor).
wx_dc_decl(Ms, ctor, C, L, B) :- member(ctor(L, _, [P|Ps], _, B), Ms), \+ ( member(Q, Ps), \+ functor(Q, param, 3) ), arg(1, P, ref(_, T)), wx_dc_self(T, C), !.
wx_dc_decl(Ms, assign, C, L, B) :- member(method(L, _, _, operator('='), [P], _, B), Ms), arg(1, P, T0), ( T0 = ref(_, T) -> true ; T = T0 ), wx_dc_self(T, C), !.
wx_dc_self(T, C) :- ( wx_class_t(T, C1), C1 == C -> true ; T = base(_, [typedef(N)]), atom(N), dr_class_spelled(C, S), ( S == N ; atom_concat(N, '<', N1), sub_atom(S, 0, _, _, N1) ) ), !.
