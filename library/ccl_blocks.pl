%% library(ccl_blocks) -- CLANG'S BLOCKS (1.6.214; Clang's Block Language Specification and its Block Implementation Specification, the ABI)
%%
%%   ccl_blocks_units(+Units0, -Units)   the units' block literals, their calls and their __block variables as the C that the ABI says, over the
%%                                       tree as it was read: block_lit(L, R, Ps, V, Body), a call of a block(Q, fn(R, Ps, V)), a declaration
%%                                       whose base holds `$byref'
%%   ccl_block_encoding(+T, -Atom)       a type in Objective-C's encoding, which a block's signature is written in
%%
%% A LITERAL is a record -- the class's address, _NSConcreteStackBlock's or _NSConcreteGlobalBlock's, flags, a zero, the function and a
%% descriptor, then the captured values -- whose address is the block. Its function is static, takes the record first and reads a
%% captured name out of it. A name of the enclosing function that the body uses is captured by a const copy; a __block one is a record of its
%% own, with a pointer to where it lives now, so that a copy of the block and the function share it. A literal that captures nothing is
%% one static record. The descriptor holds the record's size, the signature and, where a captured value is a block or a __block variable's
%% record, the functions that _Block_copy and _Block_release call. A call takes the function out of the record.

ccl_blocks_units(Us0, Us) :- nb_setval('$blk_n', 0), nb_setval('$blk_items', []), nb_setval('$blk_ext', []), nb_setval('$blk_ret', none), nb_setval('$blk_dls', []), nb_setval('$blk_fn', file), nb_setval('$blk_owner', none), nb_setval('$blk_tmpl', no), nb_setval('$blk_pre', []), ( nb_current('$ccl_src_file', F) -> true ; F = none ), nb_setval('$blk_file', F), blk_units(Us0, Us).
%% a program of blocks: the read met one, or an own header that the store served holds one
ccl_blocks_needed(_) :- nb_current('$ccl_blocks_used', yes), !, nb_setval('$ccl_blocks_used', no).
ccl_blocks_needed(Us) :- ccl_blocks_on, member(unit(Is), Us), member(include(_, _, file(H, _, unit(Js))), Is), catch(ccl_own_header(H), _, fail), ck_sub_term(X, Js), compound(X), ( functor(X, block, 2) ; functor(X, block_lit, 5) ), !.
blk_units([], []).
blk_units([unit(Is0)|Us0], [unit(Is)|Us]) :- !, blk_items(Is0, Is1), nb_getval('$blk_ext', Xs), nb_setval('$blk_ext', []), blk_externs(Xs, Is0, Es), append(Es, Is1, Is), blk_units(Us0, Us).
blk_units([U|Us0], [U|Us]) :- blk_units(Us0, Us).
%% the runtime's names that the unit's literals took and that the program declares not
blk_externs(Xs0, Is, Es) :- sort(Xs0, Xs), findall(E, ( member(X, Xs), \+ blk_declares(Is, X), blk_extern(X, E) ), Es).
blk_declares(Is, X) :- member(I, Is), ( I = declaration(_, _, _, Vs), member(var(X, _, _), Vs) ; I = function(_, _, _, X, _, _, _) ; compound(I), functor(I, F, 2), memberchk(F, [extern_c, linkage]), arg(2, I, Js), is_list(Js), blk_declares(Js, X) ), !.
blk_extern(X, D) :- blk_vp(VP), ( memberchk(X, ['_NSConcreteStackBlock', '_NSConcreteGlobalBlock']) -> D0 = declaration(0, extern, base([], [void]), [var(X, VP, none)])
    ; X == '_Block_object_assign' -> D0 = declaration(0, none, base([], [void]), [var(X, fn(base([], [void]), [param(VP, anon), param(ptr([], base([const], [void])), anon), param(base([], [int]), anon)], false), none)])
    ; D0 = declaration(0, none, base([], [void]), [var(X, fn(base([], [void]), [param(ptr([], base([const], [void])), anon), param(base([], [int]), anon)], false), none)]) ), ( ccl_lang(cpp) -> D = extern_c(0, [D0]) ; D = D0 ).
blk_need(X) :- nb_getval('$blk_ext', Xs), ( memberchk(X, Xs) -> true ; nb_setval('$blk_ext', [X|Xs]) ).
blk_vp(ptr([], base([], [void]))).
blk_new(N) :- nb_getval('$blk_n', N0), N is N0 + 1, nb_setval('$blk_n', N).
%% ---- the unit's items: what a literal makes stands before the item that writes it
blk_items([], []).
blk_items([I0|Is0], Is) :- blk_item(I0, I), nb_getval('$blk_items', Ms0), nb_setval('$blk_items', []), reverse(Ms0, Ms), append(Ms, [I|Is1], Is), blk_items(Is0, Is1).
blk_item(declare(L, base(Q, [class(K, N, Bs, Ms0)|Ss])), declare(L, base(Q, [class(K, N, Bs, Ms)|Ss]))) :- is_list(Ms0), blk_marks(Ms0), !, nb_getval('$blk_owner', O), blk_owner(Bs, Ms0, W), nb_setval('$blk_owner', W), blk_methods(Ms0, Ms), nb_setval('$blk_owner', O).
blk_item(template(L, TPs, I0), template(L, TPs, I)) :- blk_marks(I0), !, nb_getval('$blk_tmpl', O), nb_setval('$blk_tmpl', yes), blk_item(I0, I), nb_setval('$blk_tmpl', O).
blk_item(function(L, Sto, R, scoped(P, N), Ps, V, B0), function(L, Sto, R, scoped(P, N), Ps, V, B)) :- B0 \== none, !, nb_getval('$blk_owner', O), nb_setval('$blk_owner', any), blk_item(function(L, Sto, R, N, Ps, V, B0), function(L, Sto, R, N, Ps, V, B)), nb_setval('$blk_owner', O).
blk_item(function(L, Sto, R, N, Ps, V, B0), function(L, Sto, R, N, Ps, V, B)) :- B0 \== none, !, nb_setval('$blk_fn', N), ( ck_sub_term(BL, B0), compound(BL), functor(BL, block_lit, 5) -> nb_setval('$blk_lits', yes) ; nb_setval('$blk_lits', no) ), nb_setval('$blk_line', L), nb_setval('$blk_ret', R), ccl_scope_push, blk_env_params(Ps, Env), blk_s(B0, Env, B), ccl_scope_pop.
blk_item(declaration(L, Sto, Bt, Vs0), declaration(L, Sto, Bt, Vs)) :- blk_marks(Vs0), !, ( Vs0 = [var(N, _, _)|_] -> true ; N = file ), nb_setval('$blk_fn', N), blk_vars(Vs0, [], Vs, _).
blk_item(include(L, S, file(H, K, unit(Is0))), include(L, S, file(H, K, unit(Is)))) :- is_list(Is0), catch(ccl_own_header(H), _, fail), !, nb_getval('$blk_file', F), nb_setval('$blk_file', H), blk_items(Is0, Is), nb_setval('$blk_file', F).   % the program's own header
blk_item(extern_c(L, Is0), extern_c(L, Is)) :- is_list(Is0), !, blk_items(Is0, Is).
blk_item(linkage(L, Is0), linkage(L, Is)) :- is_list(Is0), !, blk_items(Is0, Is).
blk_item(namespace(L, N, Is0), namespace(L, N, Is)) :- is_list(Is0), !, blk_items(Is0, Is).
blk_item(I, I).
%% ... C++'s member functions: a literal in one names no member of the class (blk_free/2)
blk_owner([], Ms, names(Ns)) :- !, findall(N, ( member(M, Ms), ( M = member(_, N, _) ; M = method(_, _, _, N, _, _, _) ; M = template(_, _, method(_, _, _, N, _, _, _)) ) ), Ns).
blk_owner(_, _, any).
blk_methods([], []).
blk_methods([M0|Ms0], [M|Ms]) :- ( blk_method(M0, M1) -> M = M1 ; M = M0 ), blk_methods(Ms0, Ms).
blk_method(method(L, Q, R, N, Ps, V, B0), method(L, Q, R, N, Ps, V, B)) :- B0 \== none, blk_marks(B0), blk_item(function(L, none, R, N, Ps, V, B0), function(_, _, _, _, _, _, B)).
blk_method(ctor(L, Q, Ps, Is, B0), ctor(L, Q, Ps, Is, B)) :- B0 \== none, blk_marks(B0), blk_item(function(L, none, none, ctor, Ps, false, B0), function(_, _, _, _, _, _, B)).
blk_method(dtor(L, Q, B0), dtor(L, Q, B)) :- B0 \== none, blk_marks(B0), blk_item(function(L, none, none, dtor, [], false, B0), function(_, _, _, _, _, _, B)).
blk_method(template(L, TPs, M0), template(L, TPs, M)) :- nb_getval('$blk_tmpl', O), nb_setval('$blk_tmpl', yes), ( blk_method(M0, M1) -> M = M1 ; M = M0 ), nb_setval('$blk_tmpl', O).
%% a tree that holds a literal, a call that may be a block's or a __block variable
blk_marks(T) :- ck_sub_term(X, T), compound(X), ( functor(X, block_lit, 5) ; functor(X, call, 2) ; X = '$byref' ; X = base(Q, _), is_list(Q), memberchk('$byref', Q) ), !.
%% ---- the environment: v(Name, Type, Kind), Kind auto, static, other or byref(Record's name, its type); a barrier b(Id) where a literal begins
blk_env_params(Ps, Env) :- findall(v(N, T, auto), ( member(P, Ps), ( P = param(T, N) ; P = param(T, N, _) ), atom(N), N \== anon ), Env0), reverse(Env0, Env), ccl_declare_params(Ps).
blk_find([v(N0, T, K)|_], N, Bs, Bs, T, K) :- N0 == N, !.
blk_find([b(I)|Env], N, Bs0, Bs, T, K) :- !, blk_find(Env, N, [I|Bs0], Bs, T, K).
blk_find([_|Env], N, Bs0, Bs, T, K) :- blk_find(Env, N, Bs0, Bs, T, K).
%% ---- statements: a block's items in their order, a declaration's names in scope after it
blk_s(T, _, T) :- ( var(T) ; atomic(T) ), !.
blk_s(block(Is0), Env, block(Is)) :- is_list(Is0), !, ccl_scope_push, blk_is(Is0, Env, Is), ccl_scope_pop.
blk_s(for(L, decl(B, Vs0), C0, S0, D0), Env, for(L, decl(B, Vs), C, S, D)) :- !, ccl_scope_push, blk_vars(Vs0, Env, Vs, Env1), blk_s(C0, Env1, C), blk_s(S0, Env1, S), blk_s(D0, Env1, D), ccl_scope_pop.
blk_s(id(N), Env, E) :- !, blk_name(N, Env, E).
blk_s(block_lit(L, R, Ps, V, B), Env, E) :- !, blk_literal(L, R, Ps, V, B, Env, E).
blk_s(call(F0, As0), Env, E) :- !, blk_call_type(F0, Env, BT), blk_s(F0, Env, F), blk_l(As0, Env, As1), ( BT = fn(R, Ps, V) -> blk_call_count(Ps, V, As1, As), blk_call(F, R, Ps, V, As, E) ; E = call(F, As1) ).
blk_s(expr(L, X), Env, S) :- !, nb_setval('$blk_line', L), blk_x(X, Env, E, Bad), ( Bad == yes -> S = '$splice'([]) ; S = expr(L, E) ).
blk_s(return(L, X), Env, return(L, E)) :- !, nb_setval('$blk_line', L), nb_getval('$blk_ret', RT), blk_clash(RT, X, return), blk_x(X, Env, E0, Bad), ( Bad == yes -> E = int(0) ; E = E0 ), ( E = cast(_, addr(compound_lit(_, _))) -> blk_refuse(L, ['returning block that lives on the local stack']) ; true ).
blk_s(T, _, T) :- functor(T, F, _), memberchk(F, [base, ptr, arr, fn, struct, union, enum, str]), !.
blk_s(T0, Env, T) :- ( blk_written(T0, X), blk_captured(X, Env) -> blk_stmt_line(L), blk_refuse(L, ['variable is not assignable (missing __block type specifier)']) ; true ), ( functor(T0, F, Ar), Ar > 1, arg(1, T0, L1), integer(L1), L1 > 0 -> nb_setval('$blk_line', L1) ; true ), ( T0 = assign('=', AX, AY), blk_value(AX, AT) -> blk_clash(AT, AY, assign) ; blk_op_word(T0) ), T0 =.. [F|As0], blk_l(As0, Env, As), T =.. [F|As].
%% an expression of a statement, and whether an error was said of it: no word of the rest is said over it
blk_x(X, Env, E, Bad) :- ( nb_current('$blk_bad', B0) -> true ; B0 = no ), nb_setval('$blk_bad', no), blk_s(X, Env, E), nb_getval('$blk_bad', Bad), nb_setval('$blk_bad', B0).
blk_l([], _, []).
blk_l([A0|As0], Env, [A|As]) :- blk_s(A0, Env, A), blk_l(As0, Env, As).
blk_stmt_line(L) :- ( nb_current('$blk_line', L) -> true ; L = 0 ).
blk_is([], _, []).
blk_is([I0|Is0], Env, Is) :- nb_getval('$blk_pre', P0), nb_setval('$blk_pre', []), blk_i(I0, Env, Is2, Is1, Env1), nb_getval('$blk_pre', Ps), nb_setval('$blk_pre', P0), append(Ps, Is2, Is), blk_is(Is0, Env1, Is1).
blk_i('$splice'(Js0), Env, [ '$splice'(Js)|Is], Is, Env1) :- is_list(Js0), !, blk_splice(Js0, Env, Js, Env1).
blk_i(declaration(L, static, B, Vs0), Env, ['$splice'([])|Is], Is, Env1) :- nb_current('$blk_lits', yes), \+ ( member(V, Vs0), \+ ( V = var(N, _, _), atom(N) ) ), !, blk_statics(Vs0, L, B, Env, Env1).   % a static object that a literal of the function may name: the file's, `f.st.1'
blk_i(declaration(L, Sto, B0, Vs0), Env, Is, Is1, Env1) :- !, nb_setval('$blk_line', L),
    (   B0 = base(Q0, S), select('$byref', Q0, Q) -> blk_byrefs(Vs0, L, base(Q, S), Env, Ds, Env1), append(Ds, Is1, Is)
    ;   blk_vars_sto(Sto, Vs0, Env, Vs, Env1), Is = [declaration(L, Sto, B0, Vs)|Is1] ).
blk_i(typedef(L, Vs), Env, [typedef(L, Vs)|Is], Is, Env1) :- !, forall(member(var(N, T, _), Vs), ( atom(N) -> catch(ccl_note_typedef(N, T), _, true) ; true )), findall(v(N, T, other), ( member(var(N, T, _), Vs), atom(N) ), Es), append(Es, Env, Env1).
blk_i(I0, Env, [I|Is], Is, Env) :- blk_s(I0, Env, I).
blk_statics([], _, _, Env, Env).
blk_statics([var(N, T, I0)|Vs], L, B, Env, Env2) :- nb_getval('$blk_fn', Fn), blk_new(K), blk_fn_part(Fn, F), atomic_list_concat([F, N, K], '.', M), ccl_declare(N, T), ccl_declare(M, T), Env1 = [v(N, T, renamed(M))|Env], blk_s(I0, Env1, I), blk_put(declaration(L, static, B, [var(M, T, I)])), blk_statics(Vs, L, B, Env1, Env2).
blk_splice([], Env, [], Env).
blk_splice([J0|Js0], Env, Js, Env2) :- blk_i(J0, Env, Js, Js1, Env1), blk_splice(Js0, Env1, Js1, Env2).
blk_vars(Vs0, Env, Vs, Env1) :- blk_vars_sto(none, Vs0, Env, Vs, Env1).
blk_vars_sto(_, [], Env, [], Env).
blk_vars_sto(Sto, [var(N, T, I0)|Vs0], Env, [var(N, T, I)|Vs], Env2) :- ( atom(N) -> ccl_declare(N, T), nb_getval('$blk_dls', DLs), blk_stmt_line(DL), nb_setval('$blk_dls', [N-DL|DLs]) ; true ), ( memberchk(Sto, [static, extern]) -> K = static ; catch(ccl_resolve_type(T, fn(_, _, _)), _, fail) -> K = static ; K = auto ), Env1 = [v(N, T, K)|Env], blk_clash(T, I0, init), blk_x(I0, Env1, I1, Bad), ( Bad == yes -> I = none ; I = I1 ), blk_vars_sto(Sto, Vs0, Env1, Vs, Env2).
%% ---- a __block variable: its record, `x.br', declared in its place, and disposed of where its scope ends
blk_byrefs([], _, _, Env, [], Env).
blk_byrefs([var(N, T, I0)|Vs], L, B, Env, [D, Df|Ds], Env2) :- ccl_declare(N, T), blk_new(K), atom_concat(N, '.br', RN0), atomic_list_concat([RN0, K], RN), atomic_list_concat(['__block_byref_', N, '.', K], Tag), blk_vp(VP), RPT = ptr([], base([], [struct(Tag, none)])),
    ( blk_object(T) -> blk_byref_helpers(Tag, N, CN, DN), Hm = [member(VP, '__copy_helper', none), member(VP, '__destroy_helper', none)], Hi = [item([], cast(VP, id(CN))), item([], cast(VP, id(DN)))], Fl is 1 << 25 ; Hm = [], Hi = [], Fl = 0 ),
    append([[member(VP, '__isa', none), member(RPT, '__forwarding', none), member(base([], [int]), '__flags', none), member(base([], [int]), '__size', none)], Hm, [member(T, N, none)]], Ms), RT = base([], [struct(Tag, Ms)]),
    blk_tag_item(L, RT), Env1 = [v(N, T, byref(RN, Tag))|Env], blk_s(I0, Env1, I), blk_size(Ms, Sz),
    blk_hidden(RPT, addr(id(RN)), Fwd), append([item([], int(0)), item([], Fwd), item([], int(Fl)), item([], int(Sz))|Hi], Xi, Its), RR = base([], [struct(Tag, none)]),
    ( I0 == none -> Xi = [], D0 = [] ; blk_plain_init(I) -> Xi = [item([], I)], D0 = [] ; Xi = [], D0 = [expr(L, assign('=', member(id(RN), N), I))] ),
    D1 = declaration(L, none, RR, [var(RN, RR, init(Its))]), ( D0 == [] -> D = D1 ; D = '$splice'([D1|D0]) ), ccl_declare(RN, RR), blk_need('_Block_object_dispose'), B = B,
    Df = defer(L, ['$cleanup'(RN)], block([expr(L, call(id('_Block_object_dispose'), [addr(id(RN)), int(8)]))])), blk_byrefs(Vs, L, B, Env1, Ds, Env2).
%% ... an address in the record that the safe part is not asked of: the ABI's own
blk_hidden(T, A, cast(T, cast(base([], [unsigned, long]), A))).
blk_plain_init(I) :- \+ ck_sub_term('.fwd', I), !.
blk_object(T) :- catch(ccl_resolve_type(T, block(_, _)), _, fail).
%% the functions that move a __block variable that holds a block
blk_byref_helpers(Tag, N, CN, DN) :- atomic_list_concat(['__Block_byref_object_copy.', Tag], CN), atomic_list_concat(['__Block_byref_object_dispose.', Tag], DN), blk_vp(VP), P = ptr([], base([], [struct(Tag, none)])), V = base([], [void]),
    X = arrow(cast(P, id(dst)), N), Y = arrow(cast(P, id(src)), N), CV = ptr([], base([const], [void])),
    blk_put_after(function(0, static, V, CN, [param(VP, dst), param(VP, src)], false, block([expr(0, call(id('_Block_object_assign'), [cast(VP, addr(X)), cast(CV, Y), int(135)]))]))),
    blk_put_after(function(0, static, V, DN, [param(VP, src)], false, block([expr(0, call(id('_Block_object_dispose'), [cast(CV, Y), int(135)]))]))), blk_need('_Block_object_assign'), blk_need('_Block_object_dispose').
%% ---- a name: what it is where it stands. Past a literal's barrier an automatic one is captured
blk_name(N, Env, E) :- atom(N), blk_find(Env, N, [], Bs, T, K), !,
    (   K = byref(RN, Tag) -> ( Bs == [] -> R = id(RN), E = arrow(member(R, '__forwarding'), N) ; blk_capture(Bs, N, T, K, A), E = arrow(arrow(A, '__forwarding'), N), Tag = Tag )
    ;   K == auto, Bs \== [] -> blk_capture(Bs, N, T, K, E)
    ;   K = renamed(M) -> E = id(M)
    ;   E = id(N) ).
blk_name(N, Env, id(N)) :- blk_free(N, Env).
%% ... what no function declares: in a literal of C++'s, no member
blk_free(N, Env) :- ccl_lang(cpp), memberchk(b(_), Env), nb_getval('$blk_owner', O), ( N == this -> true ; O = names(Ns), memberchk(N, Ns) -> true ; O == any, \+ ( atom(N), sub_atom(N, 0, _, _, '__builtin_') ) ), !, blk_own('a block that names a member of its class').
blk_free(_, _).
%% what is not done yet
blk_own(W) :- blk_stmt_line(L), nb_getval('$blk_fn', Fn), throw(error(not_lowered(W), where(Fn, line(L)))).
%% ... each literal between the name and its use holds it; the use reads the innermost one's record
blk_capture(Bs, N, T, K, arrow(id(SN), N)) :- forall(member(B, Bs), blk_captures(B, N, T, K)), last(Bs, B1), blk_self(B1, SN).
blk_captures(B, N, T, K) :- nb_getval('$blk_caps', Cs), ( memberchk(c(B, N, _, _), Cs) -> true ; catch(ccl_resolve_type(T, arr(_, _)), _, fail), K == auto -> blk_stmt_line(L), nb_getval('$blk_dls', DLs), memberchk(N-DL, DLs), Ws = ['cannot refer to declaration with an array type inside block'], nb_getval('$blk_file', F), ccl_ref_note(F, L, Ws, [n(F, DL, ['\'', N, '\' declared here'])]), blk_refuse(L, Ws), nb_setval('$blk_caps', [c(B, N, ptr([], base([], [void])), K)|Cs]) ; ( ccl_lang(cpp), blk_class(T) -> blk_own('a block that captures an object of a class') ; true ), nb_setval('$blk_caps', [c(B, N, T, K)|Cs]) ).
blk_class(T) :- catch(( ccl_unref(T, T1), ( cpp_class_of_type(T1, _) ; ccl_resolve_type(T1, base(_, [S])), compound(S), functor(S, class, _) ; ccl_resolve_type(T1, base(_, [typedef(_)])) ) ), _, fail), !.
blk_self(B, SN) :- atom_concat('.block', B, SN).
%% an assignment, a step or an address given away of a captured copy
blk_written(assign(_, X, _), X).
blk_written(preinc(X), X).
blk_written(predec(X), X).
blk_written(postinc(X), X).
blk_written(postdec(X), X).
blk_captured(id(N), Env) :- atom(N), blk_find(Env, N, [], Bs, _, K), K == auto, Bs \== [], !.
blk_captured(member(X, _), Env) :- blk_captured(X, Env).
%% ---- a call through a block: the function that its record holds, the record first
blk_call_type(F, _, FT) :- F \= id('__builtin_va_arg'), catch(ccl_type_of(F, T0), _, fail), T0 \== unknown, catch(( ccl_unref(T0, T1), ccl_resolve_type(T1, block(_, FT0)), ccl_resolve_type(FT0, FT) ), _, fail), FT = fn(_, _, _), !.
blk_call_type(_, _, none).
blk_call(F, R, Ps, V, As, E) :- blk_vp(VP), blk_generic(GT), ( blk_simple(F) -> X = F, E = C ; blk_new(K), atom_concat('.blkcall', K, T), BT = block([], fn(R, Ps, V)), X = id(T), E = stmt_expr(block([declaration(0, none, BT, [var(T, BT, F)]), expr(0, C)])) ),
    C = call(cast(ptr([], fn(R, [param(VP, anon)|Ps1], V1)), arrow(cast(GT, X), '__FuncPtr')), [cast(VP, X)|As]), ( V = q(false, _) -> ( Ps == [], As \== [] -> V1 = V, Ps1 = Ps ; V1 = false, Ps1 = Ps ) ; V1 = V, Ps1 = Ps ).
blk_simple(id(_)).
blk_simple(member(X, N)) :- atom(N), blk_simple(X).
blk_simple(arrow(X, N)) :- atom(N), blk_simple(X).
blk_generic(ptr([], base([], [struct('__block_literal_generic', Ms)]))) :- blk_head(Ms).
blk_head([member(VP, '__isa', none), member(I, '__flags', none), member(I, '__reserved', none), member(VP, '__FuncPtr', none), member(VP, '__descriptor', none)]) :- blk_vp(VP), I = base([], [int]).
%% ---- a literal
blk_literal(L, R, Ps, V, B0, Env, E) :- ( nb_getval('$blk_tmpl', yes) -> blk_own('a block in a template') ; true ), ( R == unknown -> blk_own('a block whose result type needs the classes') ; true ), ( ccl_lang(cpp), ck_sub_term(LX, B0), compound(LX), functor(LX, lambda, 4) -> blk_own('a lambda in a block') ; true ), blk_new(K), nb_getval('$blk_fn', Fn), ( nb_current('$blk_caps', Cs0) -> true ; Cs0 = [], nb_setval('$blk_caps', []) ), blk_self(K, SN), atomic_list_concat(['__block_literal_', K], Tag), blk_vp(VP),
    nb_getval('$blk_ret', RT0), nb_setval('$blk_ret', R), ccl_scope_push, blk_env_params(Ps, PEnv), append(PEnv, [b(K)|Env], Env1), blk_s(B0, Env1, B1), ccl_scope_pop, nb_setval('$blk_ret', RT0),
    nb_getval('$blk_caps', Cs1), findall(c(N, T, Kd), member(c(K, N, T, Kd), Cs1), Cr), reverse(Cr, Cs2), findall(C, ( member(C, Cs1), arg(1, C, K1), K1 \== K ), CsR), nb_setval('$blk_caps', CsR), Cs0 = Cs0,
    findall(A-m(N, FT, Kd, T), ( member(c(N, T, Kd), Cs2), ( Kd = byref(_, BTg) -> FT = ptr([], base([], [struct(BTg, none)])) ; ccl_strip_quals(T, FT) ), blk_align(FT, A0), A is -A0 ), Fs0), keysort(Fs0, Fs1), findall(F, member(_-F, Fs1), Fs),
    blk_head(Hd), findall(member(FT, N, none), member(m(N, FT, _, _), Fs), CMs), append(Hd, CMs, Ms), LT = base([], [struct(Tag, Ms)]), blk_tag_item(L, LT), blk_size(Ms, Sz),
    ( K =:= 1 -> Sfx = '' ; atom_concat('_', K, Sfx) ), blk_fn_part(Fn, FnP), atomic_list_concat(['__', FnP, '_block_invoke', Sfx], IN),
    LP = ptr([], base([], [struct(Tag, none)])), Fd = declaration(0, none, LP, [var(SN, LP, cast(LP, id('.block_descriptor')))]), ( Cs2 == [] -> B = B1 ; B1 = block(Is1), B = block([Fd|Is1]) ),
    ( V = q(false, _) -> V1 = false ; V1 = V ), blk_put(function(L, static, R, IN, [param(VP, '.block_descriptor')|Ps], V1, B)),
    findall(m(N, Kd, FT), ( member(m(N, FT, Kd, _), Fs), ( Kd = byref(_, _) -> true ; blk_object(FT) ) ), Os), blk_helpers(Os, K, LP, Hs), blk_descriptor(K, Sz, R, Ps, Hs, DN),
    ( Os == [] -> F1 = 0 ; F1 is 1 << 25 ), ( blk_stret(R) -> F2 is 1 << 29 ; F2 = 0 ), ( Cs2 == [] -> F3 is 1 << 28, Cls = '_NSConcreteGlobalBlock' ; F3 = 0, Cls = '_NSConcreteStackBlock' ), Fl is (1 << 30) + F1 + F2 + F3, blk_need(Cls),
    findall(item([], X), ( member(m(N, _, Kd, _), Fs), blk_init(N, Kd, Env, X) ), CIs), append([item([], addr(id(Cls))), item([], int(Fl)), item([], int(0)), item([], cast(VP, id(IN))), item([], cast(VP, addr(id(DN))))], CIs, Its),
    (   Cs2 == [] -> atom_concat('__block_literal_global.', K, GN), blk_put(declaration(L, static, base([], [struct(Tag, none)]), [var(GN, base([], [struct(Tag, none)]), init(Its))])), Ob = addr(id(GN)) ; ccl_lang(cpp) -> blk_temp(K, Tag, Its, Ob) ; Ob = addr(compound_lit(base([], [struct(Tag, none)]), init(Its))) ),
    E = cast(block([], fn(R, Ps, V)), Ob).
%% ... in C++, whose compound literal is a temporary, an object that the block declares before the statement
blk_temp(K, Tag, Its, comma(assign('=', id(N), compound_lit(T, init(Its))), addr(id(N)))) :- atom_concat('.blklit', K, N), T = base([], [struct(Tag, none)]), ccl_declare(N, T), nb_getval('$blk_pre', Ps), nb_setval('$blk_pre', [declaration(0, none, T, [var(N, T, none)])|Ps]).
blk_fn_part(N, N) :- atom(N), !.
blk_fn_part(_, block).
%% ... a captured value where the literal is made: the name there, itself captured where that place is in another literal
blk_init(N, Kd, Env, X) :- ( Kd = byref(RN, _) -> blk_find(Env, N, [], Bs, T, K), ( Bs == [] -> K = byref(_, Tg), blk_hidden(ptr([], base([], [struct(Tg, none)])), addr(id(RN)), X) ; blk_capture(Bs, N, T, K, X) ) ; blk_name(N, Env, X) ).
%% ... the functions that copy and release what the record holds of blocks and of __block variables
blk_helpers([], _, _, none) :- !.
blk_helpers(Os, K, LP, h(CN, DN)) :- blk_vp(VP), atom_concat('__copy_helper_block_.', K, CN), atom_concat('__destroy_helper_block_.', K, DN), CV = ptr([], base([const], [void])), VT = base([], [void]),
    findall(expr(0, call(id('_Block_object_assign'), [cast(VP, addr(arrow(cast(LP, id(dst)), N))), cast(CV, arrow(cast(LP, id(src)), N)), int(Fg)])), ( member(m(N, Kd, _), Os), blk_field_flag(Kd, Fg) ), S1),
    findall(expr(0, call(id('_Block_object_dispose'), [cast(CV, arrow(cast(LP, id(src)), N)), int(Fg)])), ( member(m(N, Kd, _), Os), blk_field_flag(Kd, Fg) ), S2),
    blk_put(function(0, static, VT, CN, [param(VP, dst), param(VP, src)], false, block(S1))), blk_put(function(0, static, VT, DN, [param(VP, src)], false, block(S2))), blk_need('_Block_object_assign'), blk_need('_Block_object_dispose').
blk_field_flag(Kd, F) :- ( Kd = byref(_, _) -> F = 8 ; F = 7 ).
blk_descriptor(K, Sz, R, Ps, Hs, DN) :- atom_concat('__block_descriptor_tmp.', K, DN), blk_vp(VP), UL = base([], [unsigned, long]), blk_signature(R, Ps, Sg), CP = ptr([], base([const], [char])),
    ( Hs = h(C, D) -> Hm = [member(VP, copy_helper, none), member(VP, destroy_helper, none)], Hi = [item([], cast(VP, id(C))), item([], cast(VP, id(D)))] ; Hm = [], Hi = [] ),
    append([[member(UL, reserved, none), member(UL, 'Block_size', none)], Hm, [member(CP, signature, none), member(VP, layout, none)]], Ms), atom_concat('__block_descriptor_', K, Tag),
    append([[item([], int(0)), item([], int(Sz))], Hi, [item([], str(Sg)), item([], int(0))]], Its), T = base([const], [struct(Tag, Ms)]), blk_put(declaration(0, static, T, [var(DN, T, init(Its))])).
blk_put(I) :- nb_getval('$blk_items', Is), nb_setval('$blk_items', [I|Is]).
blk_put_after(I) :- blk_put(I).
blk_tag_item(L, T) :- blk_put(declare(L, T)), ( T = base(_, [S]) -> catch(ccl_note_tags(base([], [S])), _, true) ; true ).
blk_align(T, A) :- blk_shape(T, _, A).
blk_shape(T, S, A) :- ( catch(( ccl_resolve_type(T, R), ccl_size_align(R, S0, A0) ), _, fail) -> S = S0, A = A0 ; S = 8, A = 8 ).
%% the end of the last member: clang's record has no tail
blk_size(Ms, Sz) :- blk_ends(Ms, 0, Sz).
blk_ends([], Z, Z).
blk_ends([member(T, _, _)|Ms], Z0, Z) :- blk_shape(T, S, A), Z1 is ((Z0 + A - 1) // A) * A + S, blk_ends(Ms, Z1, Z).
blk_stret(R) :- catch(( ccl_resolve_type(R, base(_, [S])), compound(S), functor(S, F, _), memberchk(F, [struct, union, class]), ccl_size_of(R, Z) ), _, fail), Z > 16.
%% ---- the signature, `i12@?0i8': the result, the bytes of the arguments, the block, then each argument with its place
blk_signature(R, Ps, Cs) :- ccl_block_encoding(R, RE), findall(E-Z, ( member(P, Ps), ( P = param(T0, _) ; P = param(T0, _, _) ), blk_decayed(T0, T), ccl_block_encoding(T0, E), blk_arg_size(T, Z) ), Es), blk_places(Es, 8, Tot, Ts), atomic_list_concat([RE, Tot, '@?0'|Ts], A), atom_codes(A, Cs).
blk_places([], Z, Z, []).
blk_places([E-Z|Es], At, Tot, [E, At|Ts]) :- At1 is At + Z, blk_places(Es, At1, Tot, Ts).
blk_decayed(T0, T) :- ( catch(ccl_resolve_type(T0, R), _, fail), ( R = arr(_, _) ; R = fn(_, _, _) ) -> blk_vp(T) ; T = T0 ).
blk_arg_size(T, Z) :- ( catch(ccl_size_of(T, Z0), _, fail) -> true ; Z0 = 8 ), ( Z0 < 4 -> Z = 4 ; Z = Z0 ).
ccl_block_encoding(T, E) :- blk_enc(T, top, E), !.
ccl_block_encoding(_, '?').
blk_enc(T, How, E) :- ccl_resolve_type(T, R), blk_enc_(R, How, E).
blk_enc_(ptr(_, T), How, E) :- !, ccl_resolve_type(T, P), ( P = base(Q, S), blk_char(S) -> ( memberchk(const, Q) -> E = 'r*' ; E = '*' ) ; P = fn(_, _, _) -> E = '^?' ; ( How == top -> H1 = ptr ; H1 = deep ), blk_enc_(P, H1, E1), ( ( P = base(Q1, _) ; P = ptr(Q1, _) ), memberchk(const, Q1) -> atom_concat('^r', E1, E) ; atom_concat('^', E1, E) ) ).
blk_enc_(block(_, _), _, '@?') :- !.
blk_enc_(arr(N, T), How, E) :- !, blk_enc(T, How, E1), ( How == top -> atom_concat('^', E1, E) ; ( catch(ccl_const_eval(N, K), _, fail) -> true ; K = 0 ), atomic_list_concat(['[', K, E1, ']'], E) ).
blk_enc_(fn(_, _, _), _, '^?') :- !.
blk_enc_(base(_, [S]), How, E) :- compound(S), S =.. [K, N0, Ms|_], memberchk(K, [struct, union]), !, ( atom(N0), N0 \== anon -> N = N0 ; N = '?' ), ( K == struct -> O = '{', C = '}' ; O = '(', C = ')' ),
    ( How == deep -> atomic_list_concat([O, N, C], E) ; ( is_list(Ms) -> Ms1 = Ms ; catch(ccl_members_of(base([], [S]), Ms1), _, Ms1 = []) ), findall(X, ( member(member(MT, _, W), Ms1), ( W \== none, catch(ccl_const_eval(W, WK), _, fail) -> atomic_list_concat(['b', WK], X) ; ( How == top -> H = field ; H = deep ), blk_enc_field(MT, H, X) ) ), Xs), atomic_list_concat(Xs, B), atomic_list_concat([O, N, '=', B, C], E) ).
blk_enc_(base(_, S), _, E) :- ( S = [X], compound(X) -> E = i ; msort(S, Ss), blk_scalar(Ss, E) ).
blk_enc_field(T, H, E) :- ( catch(ccl_resolve_type(T, arr(_, _)), _, fail) -> blk_enc(T, field, E) ; H == deep, catch(ccl_resolve_type(T, ptr(_, _)), _, fail) -> blk_enc(T, ptr, E) ; blk_enc(T, H, E) ).
blk_char([char]).
blk_scalar(S, E) :- ( memberchk(void, S) -> E = v ; ( memberchk('_Bool', S) ; memberchk(bool, S) ) -> E = 'B' ; memberchk('_Complex', S) -> ( memberchk(float, S) -> E = jf ; memberchk(long, S) -> E = jD ; E = jd ) ; memberchk(float, S) -> E = f ; memberchk(double, S) -> ( memberchk(long, S) -> E = 'D' ; E = d )
    ; ( memberchk(unsigned, S) -> U = yes ; U = no ), ( memberchk(char, S) -> E0 = c, E1 = 'C' ; memberchk(short, S) -> E0 = s, E1 = 'S' ; memberchk('__int128', S) -> E0 = t, E1 = 'T' ; memberchk(long, S) -> E0 = q, E1 = 'Q' ; E0 = i, E1 = 'I' ), ( U == yes -> E = E1 ; E = E0 ) ).
blk_refuse(L, Ws) :- nb_setval('$blk_bad', yes), nb_getval('$blk_file', F), ( ir_rc_on -> atomic_list_concat(Ws, M), nb_getval('$blk_fn', Fn), ir_rc_pend(error(refusal(M, here(F, L)), _), Fn) ; ccl_refuse_at(F, L, Ws) ).
%% ... a call's count of arguments, and a block for a block of another signature
blk_call_count(Ps, false, As0, As) :- !, length(Ps, N), length(As0, M), ( N =:= M -> As = As0 ; ( M > N -> W = 'too many', length(As, N), append(As, _, As0) ; W = 'too few', K is N - M, length(Zs, K), blk_zeros(Zs), append(As0, Zs, As) ), blk_stmt_line(L), blk_refuse(L, [W, ' arguments to block call, expected ', N, ', have ', M]) ).
blk_call_count(_, _, As, As).
blk_zeros([]).
blk_zeros([int(0)|Zs]) :- blk_zeros(Zs).
blk_clash(T, E, How) :- ( nonvar(E), blk_object(T), blk_value(E, ET), \+ ck_sub_term(unknown, ET), \+ blk_alike(T, ET) -> ir_type_aka(T, A), ir_type_aka(ET, B), blk_stmt_line(L), blk_clash_words(How, A, B, Ws), blk_refuse(L, Ws) ; true ).
blk_clash_words(init, A, B, ['incompatible block pointer types initializing \'', A, '\' with an expression of type \'', B, '\'']).
blk_clash_words(assign, A, B, ['incompatible block pointer types assigning to \'', A, '\' from \'', B, '\'']).
blk_clash_words(return, A, B, ['incompatible block pointer types returning \'', B, '\' from a function with result type \'', A, '\'']).
blk_clash_words(pass, A, B, ['incompatible block pointer types passing \'', B, '\' to parameter of type \'', A, '\'']).
%% a block converts to `void *' and to a block of its type, and `void *' and the null pointer to a block; K none, an integer's the word of its own
blk_misfit(From, To, E, K) :- ( blk_object(From) -> F = yes ; F = no ), ( blk_object(To) -> G = yes ; G = no ), F-G \== no-no, F-G \== yes-yes, ( F == yes -> O = To ; O = From ),
    catch(ccl_resolve_type(O, OT), _, fail), \+ ( OT = ptr(_, P), catch(ccl_resolve_type(P, base(_, PS)), _, fail), memberchk(void, PS) ), \+ ccl_nullptr_type(O), \+ ( G == yes, catch(ccl_const_eval(E, Z), _, fail), Z =:= 0 ),
    ( G == yes, ccl_is_arith(O), \+ ( OT = base(_, FS), ( memberchk(float, FS) ; memberchk(double, FS) ) ) -> K = int ; K = none ).
%% THE OPERATORS THAT A BLOCK HAS NOT: an arithmetic one, an ordered comparison, a step, `*', `[]' and a `switch'
blk_op_word(T0) :- ( blk_op_bad(T0, Ws) -> blk_stmt_line(L), blk_refuse(L, Ws) ; true ).
blk_op_bad(bin(Op, A, B), Ws) :- \+ memberchk(Op, ['&&', '||', ',']), blk_pair(A, B, TA, TB), ( memberchk(Op, ['==', '!=']) -> ( blk_object(TA), blk_object(TB) -> \+ blk_alike(TA, TB), blk_both(TA, TB, WA, WB), Ws = ['comparison of distinct block types (\'', WA, ' and \'', WB, ')'] ; ( blk_object(TA) -> O = TB, E = B ; O = TA, E = A ), blk_misfit(O, block([], fn(base([], [void]), [], false)), E, _), blk_both(TA, TB, WA, WB), Ws = ['invalid operands to binary expression (\'', WA, ' and \'', WB, ')'] )
    ; blk_both(TA, TB, WA, WB), Ws = ['invalid operands to binary expression (\'', WA, ' and \'', WB, ')'] ).
blk_op_bad(assign(Op, A, B), Ws) :- Op \== '=', blk_pair(A, B, TA, TB), blk_both(TA, TB, WA, WB), Ws = ['invalid operands to binary expression (\'', WA, ' and \'', WB, ')'].
blk_op_bad(T0, Ws) :- ( T0 = preinc(X) -> W = increment ; T0 = postinc(X) -> W = increment ; T0 = predec(X) -> W = decrement ; T0 = postdec(X), W = decrement ), blk_value(X, T), ir_type_aka(T, A), Ws = ['cannot ', W, ' value of type \'', A, '\''].
blk_op_bad(deref(X), Ws) :- blk_rvalue(X, T), ir_type_aka(T, A), Ws = ['indirection requires pointer operand (\'', A, '\' invalid)'].
blk_op_bad(T0, Ws) :- ( T0 = neg(X) ; T0 = plus(X) ; T0 = bitnot(X) ), !, blk_rvalue(X, T), ir_type_aka(T, A), Ws = ['invalid argument type \'', A, '\' to unary expression'].
blk_op_bad(index(X, _), ['subscripted value is not an array, pointer, or vector']) :- blk_value(X, _).
blk_op_bad(switch(_, X, _), Ws) :- blk_rvalue(X, T), ir_type_aka(T, A), Ws = ['statement requires expression of integer type (\'', A, '\' invalid)'].
blk_value(X, T) :- catch(ccl_type_of(X, T), _, fail), T \== unknown, blk_object(T).
%% ... as a value, by its unqualified type (1.6.214; C17 6.3.2.1/2): `*b' of a `void (^const b)(void)' is said of `void (^)(void)'
blk_rvalue(X, T) :- blk_value(X, T0), ir_unqual(T0, T).
blk_pair(A, B, TA, TB) :- catch(ccl_type_of(A, TA), _, fail), catch(ccl_type_of(B, TB), _, fail), TA \== unknown, TB \== unknown, ( blk_object(TA) -> true ; blk_object(TB) ).
%% ... the two types' words, an `(aka ...)' said once
blk_both(TA, TB, WA, WB) :- ir_type_aka(TA, A), ir_type_aka(TB, B), atom_concat(A, '\'', WA), ( A == B, sub_atom(B, P, _, _, '\' (aka ') -> sub_atom(B, 0, P, _, B1) ; B1 = B ), atom_concat(B1, '\'', WB).
blk_alike(T, U) :- catch(( ccl_resolve_type(T, block(_, F0)), ccl_resolve_type(F0, fn(R, Ps, _)), ccl_resolve_type(U, block(_, G0)), ccl_resolve_type(G0, fn(R1, Ps1, _)), ck_same_type(R, R1), blk_same(Ps, Ps1) ), _, fail), !.
blk_same([], []).
blk_same([P|Ps], [Q|Qs]) :- arg(1, P, T), arg(1, Q, U), ck_same_type(T, U), blk_same(Ps, Qs).
