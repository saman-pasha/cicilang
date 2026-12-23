%% library(ccl_recover) -- the build goes on after an error, as clang's Sema does (1.6.196)
%%
%% clang says EVERY error of a unit: an expression that is refused is a RecoveryExpr, whose uses say nothing more, a
%% declaration whose initializer is refused declares its name with its type, and the walk goes on at the next statement. This
%% compiler threw at the first error and said it alone. The refusals are thrown still, where they were; what goes on is here,
%% and it acts AFTER A FIRST ERROR ALONE: a unit that has none is checked and lowered as it was, by the same calls.
%%
%% The driver sets '$ir_goon' over a build (dr_c/5); a door's caller has the first error, as before. Under it:
%%
%%   the check     each function is checked (ck_fn_checked/5), its refusal pending ('$ir_pend'), and the unit's own faults each
%%   the lowering  a function that throws is lowered again with '$ir_rec' set (ir_rc_function/4): each statement is a unit of
%%                 recovery (ir_rc_stmt/1), its error noted among the lowering's words as w(err(E), P, L), in its place
%%   the end       the unit's words, its errors among them, are the driver's to say (error(ir_errors, _))
%%
%% THE WORDS ARE CLANG'S OR THEY ARE NOT SAID: an error whose words are the compiler's own -- a form that is not done, the safe
%% part's -- is said where the unit has no error of clang's, alone and as before ('$ir_rc_first'); beside one of clang's a
%% form that is not done says nothing, and the safe part's word is said of a function that has no error of its own.
%% clang's parser and its Sema go on alike, so an undeclared name in each operand is an error each, and an expression over
%% one that is refused is silent (ir_rc_rx/2). WHERE CLANG'S OWN CASCADE IS NOT KNOWN LESS IS SAID, NEVER MORE.

%% ---- the state -----------------------------------------------------------------------------------------------------------
ir_rc_on :- nb_current('$ir_goon', yes).
ir_rc_begin :- nb_setval('$ir_pend', []), nb_setval('$ir_errs', no), nb_setval('$ir_rc_first', none), nb_setval('$ir_rec', no), nb_setval('$ir_gpoison', []), nb_setval('$ir_mpoison', []).
%% an error that the recovery hands on: a run's end, a resource's, the driver's own stops
ir_rc_through(E) :- \+ E = error(_, _), !.
ir_rc_through(error(resource_error(_), _)).
%% AN ERROR'S CLASS: clang, whose words are clang's; safe, the safe part's; own, a form that the compiler does not do yet
ir_rc_class(E, K, T) :- E = error(_, _), catch(dr_dry(E, Ps), _, fail), !, ( Ps = [_, ' ''', _, ''' in ', _, ' (function ', _, ')'] -> K = safe ; Ps = ['not lowered yet: '|_] -> K = own ; K = clang ), catch(dr_parts_text(Ps, T), _, T = '').
ir_rc_class(_, own, '').
%% the words so far, kept as they stand for an error of the compiler's own, which is said as it was if no error of clang's comes
ir_rc_words(ws(Ws, Ds, Fs, Rs-Ls, P)) :- ir_rc_get('$ir_warnings', Ws), ir_rc_get('$ir_dead_warns', Ds), ir_rc_get('$ir_file_words', Fs), ir_rc_get('$ck_return_warns', Rs), ir_rc_get('$ir_late_warns', Ls), ( nb_current('$ir_fail_file', P) -> true ; P = none ).
ir_rc_words_back(ws(Ws, Ds, Fs, Rs-Ls, P)) :- nb_setval('$ir_warnings', Ws), nb_setval('$ir_late_warns', Ls), nb_setval('$ir_dead_warns', Ds), nb_setval('$ir_file_words', Fs), nb_setval('$ck_return_warns', Rs), nb_setval('$ir_fail_file', P).
ir_rc_get(K, V) :- ( nb_current(K, V0), V0 \== none -> V = V0 ; V = [] ).
ir_rc_keep_first(E) :- ( nb_current('$ir_rc_first', none) -> ir_rc_words(W), nb_setval('$ir_rc_first', f(E, W)) ; true ).
%% AN ERROR NOTED among the words, at its line in its file; one that the pass over the unit's names or the check gave already
%% and that waits ('$ir_pend') is that one, met at its place
ir_rc_note(E) :- ir_rc_class(E, K, T), ( K == clang -> ir_rc_note(E, T) ; ir_rc_keep_first(E) ).
ir_rc_note(E, T) :- ir_rc_place(E, P, L), nb_setval('$ir_errs', yes), nb_setval('$ir_fn_err', yes), ir_rc_met(P, L, T), ir_rc_put(w(err(E), P, L)).
ir_rc_put(W) :- ir_rc_get('$ir_warnings', Ws), nb_setval('$ir_warnings', [W|Ws]).
ir_rc_place(error(_, W), P, L) :- ( nb_current('$ir_fail_file', P0), atom(P0), P0 \== none -> P = P0 ; catch(ccl_where_hfile(W, P0), _, fail) -> P = P0 ; P = none ), nb_setval('$ir_fail_file', none),
    ( W = where(_, line(L0)), integer(L0) -> L = L0 ; L = 0 ).
ir_rc_met(P, L, T) :- nb_current('$ir_pend', Es), select(pe(P, _, L, T, _, _), Es, Es1), !, nb_setval('$ir_pend', Es1).
ir_rc_met(_, _, _).
%% an error that waits for its place: the pass over the unit's names' (ir_unknown_types/1) and the check's
ir_rc_pend(E, Fn) :- ir_rc_class(E, K, T), ( K == own -> ir_rc_keep_first(E) ; ( K == safe -> ir_rc_keep_first(E) ; nb_setval('$ir_errs', yes) ), ir_rc_place(E, P, L), nb_getval('$ir_pend', Es), append(Es, [pe(P, Fn, L, T, E, K)], Es1), nb_setval('$ir_pend', Es1) ).

%% THE UNIT'S NAMES THAT NAME NO TYPE (ir_unknown_types/1), each an error that waits, and what clang makes of each declaration
%% that names one: a file's object, a function and a record's member are invalid declarations, whose uses say nothing, and a
%% typedef is one of int
ir_rc_ut(Us, Units) :- findall(N, ( member(u(_, _, _, W), Us), arg(1, W, N) ), Ns0), sort(Ns0, Ns), nb_setval('$ir_ut_names', Ns),
    forall(member(u(P, F, L, W), Us), ( nb_setval('$ir_fail_file', P), ir_rc_pend(error(not_lowered(W), where(F, line(L))), F) )), nb_setval('$ir_fail_file', none),
    forall(( ir_ut_own_item(Units, none, _, I), ir_rc_ut_item(I, Ns) ), true).
ir_rc_ut_item(typedef(L, Vs), Ns) :- is_list(Vs), !, forall(( member(var(N, T, _), Vs), atom(N), ir_rc_unknown_in(T, Ns) ), ( ccl_tab_del('$ccl_typedefs', N), ccl_note_items([typedef(L, [var(N, base([], [int]), none)])]) )), ccl_tables_changed.
ir_rc_ut_item(declaration(_, _, B, Vs), Ns) :- !, forall(( member(var(N, T, _), Vs), atom(N), ir_rc_unknown_out(T, Ns) ), ir_rc_gpoison(N)), ir_rc_ut_members(B, Ns).
ir_rc_ut_item(function(_, _, R, N, Ps, _, B), Ns) :- !, ( ( ir_rc_unknown_out(R, Ns) ; member(P, Ps), ir_rc_unknown_out(P, Ns) ) -> ir_rc_gpoison(N) ; true ), ( B == none -> true ; ir_rc_ut_members(B, Ns) ).
ir_rc_ut_item(I, Ns) :- ir_rc_ut_members(I, Ns).
ir_rc_ut_members(X, Ns) :- nb_getval('$ir_mpoison', Ms0), findall(M, ( ck_sub_term(Y, X), compound(Y), Y = member(T, M, _), atom(M), ir_rc_unknown_out(T, Ns) ), Ms1), append(Ms1, Ms0, Ms2), sort(Ms2, Ms), nb_setval('$ir_mpoison', Ms).
ir_rc_unknown_in(T, Ns) :- ck_sub_term(X, T), compound(X), X = base(_, [typedef(N)]), memberchk(N, Ns), !.
ir_rc_unknown_out(T, Ns) :- ir_ut_outer(T, N), memberchk(N, Ns), !.

%% THE UNIT'S END: the errors that wait still, then every word is the driver's (error(ir_errors, _)); with no error of clang's
%% the first of the compiler's own is thrown, the words as they stood when it was met
ir_rc_finish :- ir_rc_flush(all), ( ( nb_current('$ir_errs', yes) ; ir_rc_get('$ir_warnings', Ws), member(H, Ws), H \= w(err(_), _, _), dr_hard_word(H) ) -> catch(ir_flush_tentatives, _, true), throw(error(ir_errors, none)) ; nb_current('$ir_rc_first', f(E, W)) -> ir_rc_words_back(W), throw(E) ; true ).

%% ---- the check -----------------------------------------------------------------------------------------------------------
%% a function that the check refuses is one whose error waits, and the check goes on at the next; the scope is the file's again
ck_fn_checked(L, Ret, Name, Params, Body) :- ir_rc_on, !, nb_getval('$ccl_scope', S0), length(S0, D),
    ( catch(\+ \+ ck_function(L, Ret, Name, Params, Body), E, true) -> true ; E = error(not_lowered(phase(check)), where(Name, line(L))) ),
    ( var(E) -> true ; ir_rc_through(E) -> throw(E) ; ir_rc_scope_to(D), ( ir_rc_class(E, _, T), ir_rc_place(E, P, L1), nb_getval('$ir_pend', Es), memberchk(pe(P, Name, L1, T, _, _), Es) -> true ; ir_rc_pend(E, Name) ) ).   % one that the function's form gave already is that one
ck_fn_checked(L, Ret, Name, Params, Body) :- \+ \+ ck_function(L, Ret, Name, Params, Body).
ir_rc_scope_to(D) :- nb_getval('$ccl_scope', S), length(S, N), ( N > D -> ccl_scope_pop, ir_rc_scope_to(D) ; true ).
%% the faults of a list Ln-W, each by the goal that throws its words: the first alone without the recovery
ck_faults(_, [], _).
ck_faults(G, [Ln-W|Ps], Fn) :- nb_setval('$ck_line', Ln), ( ir_rc_on -> catch(call(G, W), E, true), ( var(E) -> true ; ir_rc_through(E) -> throw(E) ; ir_rc_pend(E, Fn) ), ck_faults(G, Ps, Fn) ; call(G, W) ).

%% ---- the unit's items ---------------------------------------------------------------------------------------------------
%% an item under the recovery: a function that throws is lowered again, statement by statement; another item's error is noted,
%% its declarators each on its own; and the errors that wait up to the next item's line are said in their places
ir_rc_item(I, Is) :- ir_rc_words(W0), nb_setval('$ir_fn_err', no), ir_rc_get('$ir_implicit_lib', Ls), nb_setval('$ir_rc_lib', Ls),
    ( ir_rc_waits(I) -> E = error(not_lowered(waits), none) ; catch(\+ \+ ir_item(I), E, true) -> true ; ir_item_name(I, N), E = error(not_lowered(item(N)), where(file, line(0))) ),
    ( var(E) -> true ; ir_rc_through(E) -> throw(E) ; ir_rc_failed(I, E, W0) ),
    ir_rc_item_end(I, Is, W0).
%% a function whose own names wait as errors is walked by its statements at once: a pointer to an unknown type is lowered, and
%% the names that its declaration did not declare to clang are in its uses
ir_rc_waits(function(_, _, _, N, _, _, B)) :- B \== none, nb_getval('$ir_pend', Es), member(pe(_, N0, _, _, E, clang), Es), N0 == N, E = error(not_lowered(W), _), memberchk(W, [undeclared_use(_), unknown_type(_)]), !.
ir_rc_failed(I, E, W0) :- ( E \= error(not_lowered(waits), _), ir_rc_class(E, K, _), K \== clang, nb_current('$ir_errs', no) -> ir_rc_keep_first(E) ; true ), nb_setval('$ir_fail_file', none), ir_rc_again(I, E, W0), !.
ir_rc_failed(_, _, _).
ir_rc_again(I, _, W0) :- I = function(FL, _, _, Name, _, _, Body), Body \== none, !, ir_rc_words_back(W0), ir_rc_forget(Name, FL),
    nb_setval('$ir_rec', yes), ( catch(\+ \+ ir_item(I), E1, true) -> true ; E1 = none ), nb_setval('$ir_rec', no),
    ( var(E1) -> true ; E1 == none -> true ; ir_rc_through(E1) -> throw(E1) ; ir_rc_note(E1) ).
ir_rc_again(declaration(L, Sto, B, Vs), _, W0) :- Vs = [_, _|_], !, ir_rc_words_back(W0), nb_setval('$ir_fail_file', none), ir_rc_gvars(Vs, L, Sto, B).
ir_rc_again(declaration(_, _, _, [var(N, _, Init)]), E, _) :- !, ( compound(Init) -> ir_rc_ginit(E, Init) ; ir_rc_note(E), ir_rc_gpoison(N) ).
ir_rc_again(_, E, _) :- ir_rc_note(E).
ir_rc_gvars([], _, _, _).
ir_rc_gvars([V|Vs], L, Sto, B) :- ir_rc_words(W), ( catch(\+ \+ ir_item(declaration(L, Sto, B, [V])), E, true) -> true ; E = none ),
    ( var(E) -> true ; E == none -> true ; ir_rc_through(E) -> throw(E) ; ir_rc_again(declaration(L, Sto, B, [V]), E, W) ), ir_rc_gvars(Vs, L, Sto, base([], [int])).
%% the words of a function's first walk that its second says again: what it noted as said once
ir_rc_forget(Name, FL) :- ir_rc_get('$ir_seen_fns', Ss), ( select(s(Name, _, FL, definition), Ss, Ss1) -> nb_setval('$ir_seen_fns', Ss1) ; true ),
    ir_rc_get('$ir_kw_seen', Ks), exclude(ir_rc_key_of(Name), Ks, Ks1), nb_setval('$ir_kw_seen', Ks1), ir_rc_get('$ir_fmt_seen', Fs), exclude(ir_rc_key_of(Name), Fs, Fs1), nb_setval('$ir_fmt_seen', Fs1),
    ( nb_current('$ir_rc_lib', Ls) -> nb_setval('$ir_implicit_lib', Ls) ; true ), nb_getval('$ccl_scope', S0), ( S0 == [] -> true ; ir_rc_scope_to(0) ).
ir_rc_key_of(Name, K-_) :- arg(1, K, N), N == Name.
%% the undeclared names of a file's initializer, each an error, in the order of its text
ir_rc_ginit(E, Init) :- ir_rc_undeclared(Init, Ns), ( E = error(not_lowered(undeclared_use(N0)), W), Ns = [N0|_] -> forall(member(N, Ns), ir_rc_note(error(not_lowered(undeclared_use(N)), W))) ; ir_rc_note(E) ).
ir_rc_undeclared(X, Ns) :- findall(N, ( ck_sub_term(Y, X), nonvar(Y), Y = id(N), atom(N), catch(ir_ginit_undeclared(Y, _), _, fail) ), Ns).
ir_rc_gpoison(N) :- nb_getval('$ir_gpoison', Ns), ( memberchk(N, Ns) -> true ; nb_setval('$ir_gpoison', [N|Ns]) ).

%% ... THE ERRORS THAT WAIT, WHERE THE ITEM ENDS: a function's own among its words by their lines, before the first of its
%% parse's words of a later line, and an undeclared label's after them; the safe part's word is dropped where the function
%% has an error of clang's, whose flow analyses walk no such body. Those of the lines up to the next item's come after it
ir_rc_item_end(I, Is, ws(Ws0, _, _, _, _)) :- nb_getval('$ir_pend', Es), ( Es == [] -> true ; ir_rc_item_end_(I, Is, Ws0, Es) ).
ir_rc_item_end_(I, Is, Ws0, Es) :-
    (   I = function(FL, _, _, Name, _, _, B), B \== none, partition(ir_rc_pend_of(Name, FL), Es, Mine0, _), Mine0 \== []
    ->  ir_rc_get('$ir_warnings', Ws), length(Ws, N1), length(Ws0, N0), K is N1 - N0, ( K >= 0 -> length(New, K), append(New, Old, Ws) ; New = [], Old = Ws ),
        ( ( nb_current('$ir_fn_err', yes) ; memberchk(pe(_, _, _, _, _, clang), Mine0) ; member(H, New), dr_hard_word(H) ) -> exclude(ir_rc_pend_safe, Mine0, Mine) ; Mine = Mine0 ),
        reverse(New, Fwd), ir_rc_insert(Mine, Fwd, Fwd1), reverse(Fwd1, New1), append(New1, Old, Ws1), nb_setval('$ir_warnings', Ws1),
        subtract(Es, Mine0, Es1)
    ;   Es1 = Es ),
    nb_setval('$ir_pend', Es1), ( ir_rc_next_line(Is, NL) -> true ; NL = none ), ir_rc_flush(NL).
ir_rc_pend_of(Name, FL, pe(_, Fn, L, _, _, _)) :- Fn == Name, L >= FL.
ir_rc_pend_safe(pe(_, _, _, _, _, safe)).
ir_rc_insert([], Ws, Ws).
ir_rc_insert([pe(P, _, L, _, E, _)|Ps], Ws0, Ws) :- W = w(err(E), P, L), ( E = error(ownership(undeclared_label, _, _), _) -> Lb = yes ; Lb = no ),
    ( append(Pre, [X|Post], Ws0), ir_rc_after(X, L, Lb) -> append(Pre, [W, X|Post], Ws1) ; append(Ws0, [W], Ws1) ), !, ir_rc_insert(Ps, Ws1, Ws).
ir_rc_after(X, _, yes) :- !, \+ ir_warn_at_once(X).
ir_rc_after(X, L, _) :- ( X = w(_, _, L1), integer(L1), L1 > L -> true ; \+ ir_warn_at_once(X) ).
ir_rc_next_line([I|Is], L) :- ( compound(I), arg(1, I, L0), integer(L0), L0 > 0 -> L = L0 ; ir_rc_next_line(Is, L) ).
%% those of the program's file whose lines come before the line NL, in their order
ir_rc_flush(NL) :- nb_getval('$ir_pend', Es), partition(ir_rc_before(NL), Es, Now, Later), ( Now == [] -> true ; nb_setval('$ir_pend', Later), forall(member(pe(P, _, L, _, E, _), Now), ir_rc_put(w(err(E), P, L))) ).
ir_rc_before(NL, pe(P, _, L, _, _, _)) :- ( NL == all -> true ; P == none, integer(NL), L < NL ).

%% ---- a function, statement by statement ---------------------------------------------------------------------------------
%% a statement's refusal is noted and the walk goes on after it. The state of the walk is the statement's before it: the
%% scopes, the defers, the loops, and what a refused expression left set
ir_rc_stmt(S) :- ( S = declaration(L, Sto, B, Vs) ; S = typedef(L, Vs), Sto = typedef, B = base([], [int]) ), nb_current('$ir_ut_names', Ns), is_list(Ns), Ns \== [], ( member(var(_, T, _), Vs) ; T = B ), ir_rc_unknown_in(T, Ns), !, ir_rc_unknown_decl(Vs, L, Sto, B, Ns).
ir_rc_stmt(S) :- ir_rc_snap(Sn), ( catch(ir_stmt_x(S), E, true) -> true ; E = error(not_lowered(stmt(S)), where(none, line(0))) ),
    ( var(E) -> true ; ir_rc_through(E) -> throw(E) ; ir_rc_restore(Sn), ir_rc_redo(S, E, Sn) ).
ir_rc_keys(['$ir_env', '$ir_defers', '$ccl_scope', '$ir_bpath', '$ir_loops', '$ir_tries', '$ir_xroot', '$ir_ca_nest', '$ir_quiet', '$ir_dead', '$ir_unreached', '$ir_unwinding', '$ir_sret_into', '$us_again',
    '$ir_in_addr', '$ir_conv_site', '$ir_arg_note', '$ir_call_note', '$ir_init_of', '$ir_lit_inner', '$ir_vol_disc', '$ir_vcall', '$ir_szdiv', '$ir_fmt_unc', '$ir_line', '$ir_rec']).
ir_rc_snap(sn(KVs, M)) :- ir_rc_keys(Ks), findall(K-V, ( member(K, Ks), nb_current(K, V) ), KVs), ir_warn_mark(M).
ir_rc_restore(sn(KVs, _)) :- memberchk('$ccl_scope'-S0, KVs), length(S0, D), ir_rc_scope_to(D), forall(( member(K-V, KVs), K \== '$ccl_scope' ), nb_setval(K, V)).
%% the statement's words dropped, where it is walked again part by part
ir_rc_drop(sn(_, M)) :- ir_rc_get('$ir_warnings', Ws), length(Ws, N), K is N - M, ( K > 0 -> length(New, K), append(New, Old, Ws), nb_setval('$ir_warnings', Old) ; true ).
ir_rc_redo(declaration(L, Sto, B, Vs), _, Sn) :- Vs = [_, _|_], !, ir_rc_drop(Sn), ir_rc_vars(Vs, L, Sto, B).
ir_rc_redo(declaration(_, Sto, _, [var(N, T, I)]), E, _) :- !, ir_rc_bounds(T, Bs), ir_rc_head(E, [Bs, I]), ir_rc_declare(N, T, Sto).
ir_rc_redo(if(L, C, T, F), _, Sn) :- !, ir_rc_drop(Sn),
    ir_rc_part(( ir_line(L), ir_scalar_expr(statement, C), ir_cond(C, _), ir_cond_word(if, L, C), ir_unseq_stmt(if(L, C, T, F)), ( T == empty, F == none -> ir_kw_warn(empty_body(if), L) ; true ) ), [C]),
    ir_stmt(T), ( F == none -> true ; ir_stmt(F) ).
ir_rc_redo(while(L, C, S), _, Sn) :- !, ir_rc_drop(Sn),
    ir_rc_part(( ir_line(L), ir_scalar_expr(statement, C), ir_cond(C, _), ir_cond_word(while, L, C), ir_unseq_stmt(while(L, C, S)), ( S == empty -> ir_kw_warn(empty_body(while), L) ; true ) ), [C]), ir_rc_body(S, le).
ir_rc_redo(do(L, S, C), _, Sn) :- !, ir_rc_drop(Sn), ir_rc_body(S, le), ir_rc_part(( ir_line(L), ir_scalar_expr(statement, C), ir_cond(C, _), ir_cond_word(do, L, C), ir_unseq_stmt(do(L, S, C)) ), [C]).
ir_rc_redo(for(L, Init, C, Step, S), _, Sn) :- !, ir_rc_drop(Sn), ir_env_push,
    ( Init == none -> true ; Init = decl(B, Vs) -> ir_rc_vars(Vs, L, none, B) ; ir_stmt(expr(L, Init)) ),
    ( C == none -> true ; ir_rc_part(( ir_line(L), ir_scalar_expr(statement, C), ir_cond(C, _), ir_cond_word(for, L, C) ), [C]) ),
    ( Step == none -> true ; ir_stmt(expr(L, Step)) ), ir_rc_body(S, le), ir_env_pop.
ir_rc_redo(switch(L, X, S), _, Sn) :- !, ir_rc_drop(Sn), ( S = block(Is) -> true ; Is = [S] ),
    ir_rc_part(( ir_line(L), ir_expr(X, _, T0, L0), ir_switch_operand(T0, L0), ir_switch_type(T0, PT, _), ir_case_dups(Is, PT), ir_case_ranges(Is, PT) ), [X]),
    ir_env_push, ir_loop_push(le, none), ir_rc_cases(Is), ir_loop_pop, ir_env_pop.
ir_rc_redo(expr(_, X), E, _) :- !, ir_rc_head(E, [X]).
ir_rc_redo(return(_, X), E, _) :- !, ir_rc_head(E, [X]).
ir_rc_redo(igoto(_, X), E, _) :- !, ir_rc_head(E, [X]).
ir_rc_redo(_, E, _) :- ir_rc_note(E).
ir_rc_bounds(arr(B, T), init([item([], B)|Bs])) :- !, ir_rc_bounds(T, init(Bs)).
ir_rc_bounds(_, init([])).
ir_rc_vars([], _, _, _).
ir_rc_vars([V|Vs], L, Sto, B) :- ir_stmt(declaration(L, Sto, B, [V])), ir_rc_vars(Vs, L, Sto, base([], [int])).
ir_rc_body(S, LE) :- ir_loop_push(LE, lc), ir_stmt(S), ir_loop_pop.
ir_rc_cases([]).
ir_rc_cases([case(L, X, S)|Is]) :- !, ir_rc_part(( ir_line(L), ir_rc_case_label(X) ), [X]), ir_rc_cases([S|Is]).
ir_rc_cases([default(_, S)|Is]) :- !, ir_rc_cases([S|Is]).
ir_rc_cases([S|Is]) :- ir_stmt(S), ir_rc_cases(Is).
ir_rc_case_label(range(A, B)) :- !, ir_const_int(A, _), ir_const_int(B, _).
ir_rc_case_label(X) :- ir_const_int(X, _).
%% a part of a statement that is lowered again: its error noted, the walk's state its own again
ir_rc_part(G, Xs) :- ir_rc_snap(Sn), ( catch(G, E, true) -> true ; E = none ), ( var(E) -> true ; E == none -> ir_rc_restore(Sn) ; ir_rc_through(E) -> throw(E) ; ir_rc_restore(Sn), ir_rc_head(E, Xs) ).
%% A BLOCK'S DECLARATION THAT NAMES AN UNKNOWN TYPE: one that a storage class, a qualifier or a record leads is a declaration to
%% clang, its names invalid; `foo_t x;' is an expression, whose names are undeclared each -- `foo_t *y = z' the product of the
%% two --, and no name is declared by it
ir_rc_unknown_decl(Vs, L, Sto, B, Ns) :- Sto == none, B = base([], [typedef(N)]), memberchk(N, Ns), !, nb_setval('$ir_line', L), ir_where(W),
    ir_rc_note(error(not_lowered(undeclared_use(N)), W)),
    ( Vs = [var(_, T, _)|_], T = ptr(_, _) -> forall(( member(V, Vs), ir_rc_decl_name(V, X) ), ir_rc_note(error(not_lowered(undeclared_use(X)), W))) ; true ).
ir_rc_unknown_decl(Vs, L, Sto, B, Ns) :- nb_setval('$ir_line', L), nb_setval('$ir_rx', []),
    forall(member(var(N, T, I), Vs), ( ( Sto \== typedef, compound(I) -> ir_rc_part(( ir_expr(I, _, _, _), fail ; true ), [I]) ; true ), ( Sto == typedef -> ( ir_rc_unknown_in(T, Ns) -> T1 = base([], [int]) ; T1 = T ), ccl_block_typedefs([var(N, T1, none)]) ; ir_rc_unknown_out(T, Ns) -> ir_rc_poison(N, T) ; ir_rc_declare(N, T, Sto) ) )),
    ( B = base(_, _) -> true ; true ).
ir_rc_decl_name(var(N, _, _), N) :- atom(N), \+ catch(ir_lookup(N, _), _, fail), \+ ccl_enum_value(N, _).
ir_rc_decl_name(var(_, _, I), N) :- compound(I), ir_rc_undeclared(I, Ns), member(N, Ns).
%% A DECLARATION WHOSE INITIALIZER IS REFUSED DECLARES ITS NAME WITH ITS TYPE, and one whose type is refused is an invalid
%% declaration to clang, whose name's uses say nothing (`poison')
ir_rc_declare(N, T, Sto) :- atom(N), !, ir_rc_snap(Sn), nb_setval('$ir_quiet', yes), nb_setval('$ir_rec', no),
    ( catch(( Sto \== extern, ir_stmt_x(declaration(0, none, base([], [int]), [var(N, T, none)])) ), _, fail) -> ir_rc_restore_but(['$ir_env', '$ccl_scope', '$ir_defers'], Sn) ; ir_rc_restore(Sn), ir_rc_poison(N, T) ).
ir_rc_declare(_, _, _).
ir_rc_restore_but(Bs, sn(KVs, _)) :- forall(( member(K-V, KVs), \+ memberchk(K, Bs) ), nb_setval(K, V)).
ir_rc_poison(N, T) :- ( catch(ccl_resolve_type(T, R), _, fail), \+ ( R = base(_, [X]), compound(X) ), \+ R = arr(_, _) -> T1 = T ; T1 = base([], [int]) ),
    nb_getval('$ir_env', [F|Fs]), nb_setval('$ir_env', [[N-loc(poison, T1)|F]|Fs]), ccl_declare(N, T1).
ir_rc_poisoned(N) :- catch(ir_lookup(N, loc(A, _)), _, fail), !, ( A == poison -> true ; atom(A), sub_atom(A, 0, 1, _, '@'), nb_getval('$ir_gpoison', Ps), memberchk(N, Ps) ).
ir_rc_poisoned(N) :- nb_getval('$ir_gpoison', Ps), memberchk(N, Ps).

%% ---- an expression's errors -----------------------------------------------------------------------------------------------
%% THE ERRORS OF A STATEMENT'S EXPRESSIONS Xs, whose lowering threw E: each operand is asked on its own, from the leaves up, and one
%% that is refused leaves the expression over it silent, as clang's RecoveryExpr does. Where no part of the expressions is
%% refused, E is the statement's own -- a conversion at its site --, and it is silent where the expressions name an invalid
%% declaration. The walk gives the errors that an expression has wherever it stands, by the kind of the error (ir_rc_own/1)
ir_rc_head(E, Xs) :- nb_setval('$ir_rx', []), nb_setval('$ir_rx_poison', no), ir_rc_rxs(Xs, Q), nb_getval('$ir_rx', Rs0), reverse(Rs0, Rs), E = error(X, W),
    (   Rs == [] -> ( nb_getval('$ir_rx_poison', yes) -> true ; Q == bad, X = not_lowered(X1), ir_rc_own(X1), \+ ir_rc_class(E, clang, _) -> true ; ir_rc_note(E) )
    ;   member(e(_), Rs) -> forall(member(R, Rs), ir_rc_say(R, W))
    ;   forall(member(R, Rs), ir_rc_say(R, W)), ir_rc_note(E) ).
ir_rc_say(e(X), W) :- ir_rc_note(error(not_lowered(X), W)).
ir_rc_say(implicit(F), _) :- ir_implicit_note(F).
ir_rc_add(X) :- nb_getval('$ir_rx', Rs), nb_setval('$ir_rx', [X|Rs]).
ir_rc_rxs([], ok).
ir_rc_rxs([X|Xs], Q) :- ir_rc_rx(X, Q1), ir_rc_rxs(Xs, Q2), ( Q1 == ok, Q2 == ok -> Q = ok ; Q = bad ).
ir_rc_rx(X, ok) :- \+ compound(X), !.
ir_rc_rx(id(N), Q) :- atom(N), !, ( ir_rc_poisoned(N) -> nb_setval('$ir_rx_poison', yes), Q = bad ; ir_rc_try(id(N), E), nonvar(E), E = error(not_lowered(W), _), memberchk(W, [undeclared_use(_), undeclared_call(_)]) -> ir_rc_add(e(undeclared_use(N))), Q = bad ; Q = ok ).
ir_rc_rx(X, Q) :- X = call(id(F), As), atom(F), !, ( ir_rc_poisoned(F) -> nb_setval('$ir_rx_poison', yes), Q0 = bad ; Q0 = ok ), ( catch(ir_implicit_kind(F, _), _, fail) -> ir_rc_add(implicit(F)) ; true ),
    ir_rc_rxs(As, Q1), ir_rc_over(X, Q0, Q1, Q).
ir_rc_rx(X, Q) :- ( X = member(B, M) ; X = arrow(B, M) ), atom(M), nb_getval('$ir_mpoison', Ms), memberchk(M, Ms), !, ir_rc_rx(B, _), nb_setval('$ir_rx_poison', yes), Q = bad.
ir_rc_rx(X, Q) :- ir_rc_kids(X, Ks, How), !, ir_rc_rxs(Ks, Q1), ( How == list -> Q = Q1 ; ir_rc_over(X, ok, Q1, Q) ).
ir_rc_rx(_, ok).
%% an expression over its operands: silent where one is refused, else its own error where its lowering throws one of its own
ir_rc_over(_, Q0, Q1, bad) :- ( Q0 == bad ; Q1 == bad ), !.
ir_rc_over(X, _, _, ok) :- ck_sub_term(Y, X), compound(Y), Y = stmt_expr(_), !.
ir_rc_over(X, _, _, Q) :- ir_rc_try(X, E), ( var(E) -> Q = ok ; E = error(not_lowered(W), _), ir_rc_own(W), ir_rc_class(E, clang, _) -> ir_rc_add(e(W)), Q = bad ; Q = bad ).
%% the lowering of an expression asked for its error alone: no word, no state left
ir_rc_try(X, E) :- ir_rc_snap(Sn), nb_setval('$ir_quiet', yes), nb_setval('$ir_rec', no), ( catch(\+ \+ ir_expr(X, _, _, _), E0, true) -> true ; E0 = none ),
    ir_rc_restore(Sn), ( nonvar(E0), ir_rc_through(E0), E0 \== none -> throw(E0) ; true ), E = E0.
%% an expression's operands, in the order of the text; `list' where it is no expression of its own
ir_rc_kids(bin(_, A, B), [A, B], x).
ir_rc_kids(assign(_, A, B), [A, B], x).
ir_rc_kids(index(A, B), [A, B], x).
ir_rc_kids(comma(A, B), [A, B], x).
ir_rc_kids(cond(C, A, B), [C, A, B], x).
ir_rc_kids(call(F, As), [F|As], x).
ir_rc_kids(member(E, _), [E], x).
ir_rc_kids(arrow(E, _), [E], x).
ir_rc_kids(cast(_, E), [E], x).
ir_rc_kids(ccast(_, _, E), [E], x).
ir_rc_kids(sizeof(E), [E], x).
ir_rc_kids(alignof_expr(E), [E], x).
ir_rc_kids(va_arg(E, _), [E], x).
ir_rc_kids(compound_lit(_, I), [I], x).
ir_rc_kids(init(Is), Es, list) :- is_list(Is), findall(E, ( member(item(Ds, V), Is), ( member(at(E), Ds) ; E = V ) ), Es).
ir_rc_kids(X, [E], x) :- X =.. [F, E], memberchk(F, [neg, pos, bitnot, not, addr, deref, preinc, predec, postinc, postdec, real_part, imag_part, move]).
%% the errors that an expression has wherever it stands
ir_rc_own(W) :- functor(W, F, _), memberchk(F, [undeclared_use, undeclared_call, unknown_builtin, no_member_in, member_ref_base, member_ref_none, member_ref_ptr, binary_operands, unary_operand, pointer_operand, not_callable, too_many_args, too_many_args_one,
    too_few_args, too_few_args_one, too_few_args_at_least, too_few_args_at_least_one, knr_arg_count, c_int_conversion, ptr_conversion, site_conversion, const_var, const_member, const_data_member, read_only, not_assignable, lvalue_cast,
    step_record, scalar_required, incompatible_pointers, arr_assign, no_subscript, cast_operand, index_operand, address_of_rvalue, distinct_ptr_compare, ptr_int_compare, void_ptr_arith, fn_ptr_arith, incomplete_sizeof, no_conversion, void_value]).
