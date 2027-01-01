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
%%                 recovery (ir_rc_stmt/1), its error noted among the lowering's words as w(err(E, Note), P, L), in its place
%%   the end       the unit's words, its errors among them, are the driver's to say (error(ir_errors, _))
%%
%% THE WORDS ARE CLANG'S OR THEY ARE NOT SAID: an error whose words are the compiler's own -- a form that is not done, the safe
%% part's -- is said where the unit has no error of clang's, alone and as before ('$ir_rc_first'); beside one of clang's a
%% form that is not done says nothing, and the safe part's word is said of a function that has no error of its own.
%% clang's parser and its Sema go on alike, so an undeclared name in each operand is an error each, and an expression over
%% one that is refused is silent (ir_rc_rx/2). WHERE CLANG'S OWN CASCADE IS NOT KNOWN LESS IS SAID, NEVER MORE.

%% ---- the state -----------------------------------------------------------------------------------------------------------
ir_rc_on :- nb_current('$ir_goon', yes).
ir_rc_begin :- nb_setval('$ir_rc_dbad', []), nb_setval('$dr_inst_last', []), nb_setval('$dr_abs_said', []), nb_setval('$cpp_rc_splitting', no),  nb_setval('$dr_typo_scopes', []), nb_setval('$dr_typo_called', none), nb_setval('$ir_rc_tmpl', []), nb_setval('$ir_rc_nl', none), nb_setval('$cpp_rc_outs', []), nb_setval('$ir_rc_tents', []), nb_setval('$ir_rc_end', no), nb_setval('$ir_pnotes', []), nb_setval('$ir_pend', []), nb_setval('$ir_errs', no), nb_setval('$ir_rc_first', none), nb_setval('$ir_rec', no), nb_setval('$ir_gpoison', []), nb_setval('$ir_gimplicit', []), nb_setval('$ir_ut_names', []), ir_rc_soft.
%% an error that the recovery hands on: a run's end, a resource's, the driver's own stops
ir_rc_through(E) :- \+ E = error(_, _), !.
ir_rc_through(error(resource_error(_), _)).
%% AN ERROR'S CLASS: clang, whose words are clang's; safe, the safe part's; own, a form that the compiler does not do yet
ir_rc_class(E, K, T) :- E = error(_, _), catch(dr_dry(E, Ps), _, fail), !, ( Ps = [_, ' ''', _, ''' in ', _, ' (function ', _, ')'] -> K = safe ; Ps = [P1|_], atom(P1), sub_atom(P1, 0, _, _, 'not lowered yet') -> K = own ; K = clang ), catch(dr_parts_text(Ps, T), _, T = '').
ir_rc_class(_, own, '').
%% the words so far, kept as they stand for an error of the compiler's own, which is said as it was if no error of clang's comes
ir_rc_words(ws(Ws, Ds, Fs, Rs-Ls, P)) :- ir_rc_get('$ir_warnings', Ws), ir_rc_get('$ir_dead_warns', Ds), ir_rc_get('$ir_file_words', Fs), ir_rc_get('$ck_return_warns', Rs), ir_rc_get('$ir_late_warns', Ls), ( nb_current('$ir_fail_file', P) -> true ; P = none ).
ir_rc_words_back(ws(Ws, Ds, Fs, Rs-Ls, P)) :- nb_setval('$ir_warnings', Ws), nb_setval('$ir_late_warns', Ls), nb_setval('$ir_dead_warns', Ds), nb_setval('$ir_file_words', Fs), nb_setval('$ck_return_warns', Rs), nb_setval('$ir_fail_file', P).
ir_rc_get(K, V) :- ( nb_current(K, V0), V0 \== none -> V = V0 ; V = [] ).
ir_rc_keep_first(E) :- ( nb_current('$ir_rc_first', none) -> ir_rc_words(W), nb_setval('$ir_rc_first', f(E, W)) ; true ).
%% AN ERROR NOTED among the words, at its line in its file; one that the pass over the unit's names or the check gave already
%% and that waits ('$ir_pend') is that one, met at its place
ir_rc_note(E) :- nb_current('$ir_trial', yes), \+ ir_trial_says(E), !.   % ... in an unused function of an own header (ir_rc_again/3)
ir_rc_note(E) :- ir_rc_macro_dead(E), !.
ir_rc_note(E) :- E = error(not_lowered(W), _), ir_soft(W), !, ir_rc_the_note(E, Nt), nb_setval('$ir_fail_note', none), ir_rc_place(E, P, L), ir_rc_put(w(soft(E, Nt), P, L)).
ir_rc_note(error(not_lowered(undeclared_use(Rc)), _)) :- atom(Rc), sub_atom(Rc, 0, _, _, '$rc'), !, nb_setval('$ir_errs', yes), nb_setval('$ir_fn_err', yes).   % an error that says nothing
ir_rc_note(error(not_lowered(typedef(Nm)), Wh)) :- atom(Nm), catch('$cpp_inst_fault'(Nm, _), _, fail), !, ( Wh = where(_, line(L)), integer(L) -> true ; L = 0 ), ir_rc_inst_note(Nm, L).
ir_rc_note(error(not_lowered(undeclared_use(Q)), P)) :- nb_getval('$ir_rc_tmpl', Ss), Ss \== [], ir_rc_place(error(not_lowered(undeclared_use(Q)), P), F, L), member(L0-Q, Ss), ( ccl_line_plain(L0, F, L) -> true ; L0 == L ), !.   % a template's definition said it (1.6.199, cpp_tmpl_names/1): its instances ask it not again
ir_rc_note(error(not_lowered(unknown_type(N)), _)) :- nb_current('$ir_errs', yes), ir_rc_inst_lost(N), !, nb_setval('$ir_fn_err', yes).   % (1.6.218)
ir_rc_note(E) :- ir_rc_class(E, K, T), ( K == clang -> ir_rc_note(E, T) ; ir_rc_keep_first(E) ).
ir_rc_held_of(N, A, E, Nm) :- '$cpp_iname'(N, A1, Nm), A1 == A, catch('$cpp_inst_fault'(Nm, E1), _, fail), E1 == E, !.
%% ... A USE OF AN INSTANCE WHOSE BODY WAS REFUSED says the body's faults, all of them and once, with the notes of what asked it first (1.6.214, cpp_instance_faults/4)
ir_rc_inst_note(Nm, _) :- catch('$cpp_inst_said'(Nm), _, fail), !, nb_setval('$ir_errs', yes), nb_setval('$ir_fn_err', yes).
ir_rc_inst_note(Nm, LU) :- '$cpp_inst_fault'(Nm, E0), E0 = error(not_lowered(W0), Wh), ( catch('$cpp_inst_fault_nt'(Nm, Nt0), _, fail) -> ir_rc_inst_asked(Nm, LU, Nt0, Nt) ; Nt = inst(Nm, LU) ), ( Wh = where(Fn, line(L0)) -> true ; Fn = file, L0 = 0 ),
    ( W0 = faults(Xs) -> findall(error(not_lowered(W), where(Fn, line(L))), member(L-W, Xs), Es) ; Es = [error(not_lowered(W0), where(Fn, line(L0)))] ),
    nb_setval('$ir_fail_note', Nt), forall(member(E, Es), ir_rc_note(E)), assertz('$cpp_inst_said'(Nm)).
%% ... at the line of the use that asked it, where a pointer's declaration had named it (1.6.219)
ir_rc_inst_asked(Nm, LU, insts(Cs, N, W), insts(Cs1, N, W)) :- integer(LU), LU > 0, ( nb_current('$cpp_line', L0) -> true ; L0 = 0 ), nb_setval('$cpp_line', LU), ( cpp_rc_pend_ci(Nm, Cs, Cs1) -> Ok = yes ; Ok = no ), nb_setval('$cpp_line', L0), Ok == yes, !.
ir_rc_inst_asked(_, _, Nt, Nt).
%% AN ERROR THAT CLANG MAKES OF A WARNING'S GROUP IS THE FLAGS' (1.6.214; Clang's DefaultError warnings): under `-Wno-int-conversion', `-Wno-error=int-conversion' and
%% `#pragma GCC diagnostic ignored "-Wint-conversion"' the value is converted and the program built, with the warning or with no word; each was refused. The word is kept
%% as soft(Error, Note), which the driver says by the flag's state (dr_soft_say/4)
ir_soft_flag(with_notes(W, _), Fl) :- nonvar(W), ir_soft_flag(W, Fl).
ir_soft_flag(c_int_conversion(_, _, _, _, _), ' [-Wint-conversion]').
ir_soft_flag(ptr_conversion(K, _, _, _), Fl) :- ( K == function -> Fl = ' [-Wincompatible-function-pointer-types]' ; Fl = ' [-Wincompatible-pointer-types]' ).
ir_soft_flag(atomic_member, ' [-Watomic-access]').
ir_soft_flag(ret_novalue(_), ' [-Wreturn-mismatch]').
ir_soft_flag(ret_value(_), ' [-Wreturn-mismatch]').
ir_soft_asked :- ccl_lang(c), ( nb_current('$dr_wacts', [_|_]) -> true ; nb_current('$pp_diags', [_|_]) ), !.
ir_soft(W) :- ir_soft_asked, compound(W), ir_soft_flag(W, Fl), ir_where(Wh), ir_rc_place(error(not_lowered(W), Wh), P, L), dr_soft_state(Fl, P, L, St), St \== error, !.
%% ... but what a global macro's text names, `printf' of println's, where the read said that nothing declares the macro's name yet
%% (1.6.199): the call is the program's own function's, and the text no part of the program
ir_rc_macro_dead(error(not_lowered(W), P)) :- ( W = undeclared_use(_) ; W = undeclared_call(_) ), nb_current('$ccl_soft', Ss), Ss = [_|_], nb_current('$dr_expansions', Es), Es = [_|_], ir_rc_place(error(not_lowered(W), P), _, L),
    member(expansion(L, N, _), Es), member(S, Ss), ir_rc_place(S, _, L), ir_rc_class(S, clang, T), member(X, ['use of undeclared identifier ''', 'call to undeclared function ''']), atomic_list_concat([X, N, ''''], X1), sub_atom(T, 0, _, _, X1), !.
ir_rc_note(E0, _) :- ir_rc_the_note(E0, inst(Nm, _)), catch('$cpp_inst_said'(Nm), _, fail), !, nb_setval('$ir_errs', yes), nb_setval('$ir_fn_err', yes).   % ... which another use said already, `sizeof(B<void>)' after `p->a' (1.6.214)
ir_rc_note(E0, _) :- ir_rc_the_note(E0, insts([c(N, A, _), _|_], _, _)), ir_rc_held_of(N, A, E0, Nm), catch('$cpp_inst_said'(Nm), _, fail), !, nb_setval('$ir_errs', yes), nb_setval('$ir_fn_err', yes).   % a member's class's own, said at its first use, `A1<void> v1;' before `A5<void> v5;' (1.6.219)
ir_rc_note(E0, T) :- ir_rc_the_note(E0, Nt), ( Nt = insts([c(N9, A9, _)|_], _, _), ir_rc_held_of(N9, A9, E0, Nm9), \+ catch('$cpp_inst_said'(Nm9), _, fail) -> assertz('$cpp_inst_said'(Nm9)) ; true ), ( Nt = insts(_, _, _) -> forall(( catch('$cpp_inst_fault_nt'(Nm, Nt1), _, fail), Nt1 == Nt, \+ '$cpp_inst_said'(Nm) ), assertz('$cpp_inst_said'(Nm))) ; true ), nb_setval('$ir_fail_note', none), ir_rc_place(E0, P, L9), ir_rc_name_line(E0, P, L9, L), ( L == L9 -> E = E0 ; E0 = error(X0, where(Fn, _)), E = error(X0, where(Fn, line(L))) ), nb_setval('$ir_errs', yes), nb_setval('$ir_fn_err', yes), ir_rc_met(P, L, T), ir_rc_typo_scope(E, L), ir_rc_put(w(err(E, Nt), P, L)).
%% ... the locals that an undeclared name's place sees, for clang's correction of it, which the words are written after the walk (1.6.196, dr_typo_locals/3)
ir_rc_typo_scope(error(not_lowered(undeclared_use(N)), _), L) :- ccl_lang(c), atom(N), !, dr_typo_locals(Ls), ( nb_current('$dr_typo_scopes', Ss) -> true ; Ss = [] ), nb_setval('$dr_typo_scopes', [s(N, L, Ls)|Ss]).
ir_rc_typo_scope(_, _).
%% an undeclared name of a statement of several lines is said at its own: its first token from the statement's line on, before the
%% statement's `;' or a brace, no member's
ir_rc_name_line(error(not_lowered(W), _), P, L0, L) :- ( W = undeclared_use(N) ; W = undeclared_call(N) ; W = undeclared_gcall(N) ), atom(N), integer(L0), L0 > 0, ( P == none -> nb_current('$ccl_src_file', F) ; F = P ), atom(F), catch(dr_en_toks(F, Ts), _, fail), ( W = undeclared_use(_), nb_current('$ir_rc_named', Ns), is_list(Ns) -> true ; Ns = none ), ( Ns \== none, memberchk(N-K0, Ns) -> K is K0 + 1 ; K = 1 ), ( ir_rc_name_at(Ts, L0, N, none, K, L) -> true ; K > 1, ir_rc_name_at(Ts, L0, N, none, 1, L) ), !, ( Ns == none -> true ; nb_setval('$ir_rc_named', [N-K|Ns]) ).   % the name's second use at its second token (1.6.270)
%% ... a call of what is no function at the parenthesis that calls it (1.6.214): `k = 3' with no `;' before `(*p)++;' on the next line
ir_rc_name_line(error(not_lowered(not_callable(_)), _), P, L0, L) :- ccl_lang(c), integer(L0), L0 > 0, ( P == none -> nb_current('$ccl_src_file', F) ; F = P ), atom(F), catch(dr_vp_tokens(F, L0, Xs), _, fail),
    findall(LT, ( append(Pre, [A, tok(p, '(', LT)|_], Xs), reverse(Pre, Rs), ir_rc_object_called(A, Rs) ), LTs), ( nb_current('$ir_rc_called', F-L0-K0) -> K is K0 + 1 ; K = 1 ), nth1(K, LTs, LT1), !, nb_setval('$ir_rc_called', F-L0-K), dr_line_file(LT1, L).
ir_rc_name_line(_, _, L, L).
ir_rc_object_called(tok(id, N, _), [tok(p, D, _)|_]) :- memberchk(D, ['.', '->']), !, nb_current('$ccl_src_file', F), catch(dr_file_tokens(F, Ts), _, fail), \+ append(_, [tok(p, '*', _), tok(id, N, _), tok(p, ')', _), tok(p, '(', _)|_], Ts).   % a member that the file declares no pointer to a function
ir_rc_object_called(tok(id, N, _), _) :- !, atom(N), catch(ccl_type_of(id(N), T), _, fail), T \== unknown, catch(ccl_resolve_type(T, R), _, fail), R \= fn(_, _, _), \+ ( R = ptr(_, X), catch(ccl_resolve_type(X, fn(_, _, _)), _, fail) ).
ir_rc_object_called(tok(p, ']', _), _) :- !.
ir_rc_object_called(tok(p, ')', _), Rs) :- !, dr_syn_past_open(Rs, 0, [B|Bs]), append(In, [tok(p, '(', _), B|Bs], Rs), last(In, I), \+ ( I = tok(kw, W, _), ( dr_syn_type_word(W) ; memberchk(W, [struct, union, enum, const, volatile]) ) ), \+ ( I = tok(id, W, _), dr_syn_typedef(W) ), \+ ( B = tok(kw, W, _), memberchk(W, [if, while, for, switch, sizeof]) ).
ir_rc_object_called(tok(K, _, _), _) :- dr_syn_lit(K).
ir_rc_name_at([tok(_, _, L)|Ts], L0, N, Pv, I, L1) :- integer(L), L < L0, !, ir_rc_name_at(Ts, L0, N, Pv, I, L1).
ir_rc_name_at([tok(K, V, L)|Ts], L0, N, Pv, I, L1) :- ( K == id, V == N, \+ memberchk(Pv, ['.', '->']) -> ( I =:= 1 -> L1 = L ; I1 is I - 1, ir_rc_name_at(Ts, L0, N, V, I1, L1) ) ; K == p, memberchk(V, [';', '{', '}']), L > L0 -> fail ; ir_rc_name_at(Ts, L0, N, V, I, L1) ).
ir_rc_put(w(err(E, N), P, L)) :- E = error(not_lowered(incomplete_tentative(_)), _), \+ nb_current('$ir_rc_end', yes), !, nb_getval('$ir_rc_tents', Ts), nb_setval('$ir_rc_tents', [w(err(E, N), P, L)|Ts]).   % a tentative definition's at the unit's end, as clang says it
ir_rc_put(w(err(E, _), _, _)) :- ir_rc_once(E, K), ir_rc_get('$ir_warnings', Ws), member(w(err(E1, _), _, _), Ws), ir_rc_once(E1, K1), K1 == K, !.
ir_rc_put(W) :- ir_rc_get('$ir_warnings', Ws), nb_setval('$ir_warnings', [W|Ws]).
%% an implicit default constructor's fault, which clang says once, where its class first makes one (1.6.196, cpp_default_temp_word/5)
ir_rc_once(error(not_lowered(with_notes(ref_member_temp_at(N, L), _)), _), N-L).
ir_rc_once(error(not_lowered(with_notes(this_not_captured, Ns)), where(_, line(L))), nothis(L, Ns)).   % a generic lambda's body, said with the first call that it fails (1.6.219)
ir_rc_once(error(not_lowered(with_notes(uncaptured(N, K), [_, n(LL, _)|Ns])), where(_, line(L))), uc(N, K, L, LL, Ns)).   % a use in a lambda whose body is walked more than once (1.6.214)
ir_rc_place(error(_, where(_, line(C))), P, L) :- ccl_line_plain(C, P0, L), !, nb_setval('$ir_fail_file', none), ( nb_current('$ccl_src_file', F), F == P0 -> P = none ; P = P0 ).   % a line that carries its file (ccl_line_code/3)
ir_rc_place(error(R, W), P, L) :- ( R = refusal(_, here(P0, L0)) ; R = refusal2(_, _, here(P0, L0)) ; R = said(Ws), memberchk(err(P0, L0, _, _), Ws) ; W = here(P0, L0) ), !, nb_setval('$ir_fail_file', none),
    ( ( \+ atom(P0) ; nb_current('$ccl_src_file', F), F == P0 ) -> P = none ; P = P0 ), ( integer(L0) -> L = L0 ; L = 0 ).   % the program's file is `none' among the words
ir_rc_place(error(_, W), P, L) :- ( nb_current('$ir_fail_file', P0), atom(P0), P0 \== none -> P = P0 ; catch(ccl_where_hfile(W, P0), _, fail) -> P = P0 ; P = none ), nb_setval('$ir_fail_file', none),
    ( W = where(_, line(L0)), integer(L0) -> L = L0 ; L = 0 ).
ir_rc_met(P, L, T) :- nb_current('$ir_pend', Es), select(pe(P, _, L, T, _, _), Es, Es1), !, nb_setval('$ir_pend', Es1).
ir_rc_met(_, _, _).
%% an error that waits for its place: the pass over the unit's names' (ir_unknown_types/1) and the check's
ir_rc_pend(E, _) :- ir_rc_once(E, K), ( nb_getval('$ir_pend', Es), member(pe(_, _, _, _, E1, _), Es) ; ir_rc_get('$ir_warnings', Ws), member(w(err(E1, _), _, _), Ws) ), ir_rc_once(E1, K1), K1 == K, !.
ir_rc_pend(E, Fn) :- ( nb_current('$ir_fail_note', Nt), Nt \== none -> nb_getval('$ir_pnotes', Ps), nb_setval('$ir_pnotes', [n(E, Nt)|Ps]), nb_setval('$ir_fail_note', none) ; true ), ir_rc_class(E, K, T), ( K == own -> ir_rc_keep_first(E) ; ( K == safe -> ir_rc_keep_first(E) ; nb_setval('$ir_errs', yes) ), ir_rc_place(E, P, L), nb_getval('$ir_pend', Es), append(Es, [pe(P, Fn, L, T, E, K)], Es1), nb_setval('$ir_pend', Es1) ).

%% THE UNIT'S NAMES THAT NAME NO TYPE (ir_unknown_types/1), each an error that waits, and what clang makes of each declaration
%% that names one: a file's object, a function and a record's member are invalid declarations, whose uses say nothing, and a
%% typedef is one of int
ir_rc_ut(Us, Units) :- findall(N, ( member(u(_, _, _, W), Us), arg(1, W, N) ), Ns0), sort(Ns0, Ns), nb_setval('$ir_ut_names', Ns), nb_getval('$ir_apoison', Ap), nb_getval('$ir_pend', Es0),
    forall(( member(u(P, F, L, W), Us), arg(1, W, N1), \+ memberchk(N1, Ap), \+ ir_rc_ut_read(error(not_lowered(W), where(F, line(L))), P, Es0) ), ( nb_setval('$ir_fail_file', P), ir_rc_pend(error(not_lowered(W), where(F, line(L))), F) )), nb_setval('$ir_fail_file', none),
    forall(( ir_ut_own_item(Units, none, _, I), ir_rc_ut_item(I, Ns) ), true).
%% ... and again where the unit's tables are noted anew (ir_block_tags/2; 1.6.300): a typedef of an unknown name was no int beside a block's struct that the tables hold, and a later error over it was lost
ir_rc_ut_again(Units) :- ( ir_rc_on, nb_current('$ir_ut_names', Ns), Ns = [_|_] -> forall(( ir_ut_own_item(Units, none, _, I), ir_rc_ut_item(I, Ns) ), true) ; true ).
%% ... none that the read said at its place already (1.6.208): `_Static_assert(sizeof(wchar_t) == 4, "");' had it twice
ir_rc_ut_read(E, P, Es) :- Es \== [], nb_setval('$ir_fail_file', P), ir_rc_class(E, _, T), ir_rc_place(E, P1, L1), E = error(not_lowered(W), _), arg(1, W, N), atomic_list_concat(['use of undeclared identifier \'', N, '\''], U),
    member(pe(P2, _, L2, T2, error(R, _), _), Es), P2 == P1, L2 == L1, ( R = refusal(M, _) ; R = refusal2(M, _, _) ), ( T2 == T ; M == U ), !.
ir_rc_ut_item(typedef(L, Vs), Ns) :- is_list(Vs), !, forall(member(var(_, T0, _), Vs), ir_rc_ut_members(T0, Ns)), forall(( member(var(N, T, _), Vs), atom(N), ir_rc_unknown_out(T, Ns) ), ( ccl_tab_del('$ccl_typedefs', N), ir_rc_ut_int(T, Ns, T1), ccl_note_items([typedef(L, [var(N, T1, none)])]) )), ccl_tables_changed.
ir_rc_ut_item(declaration(_, _, B, Vs), Ns) :- !, forall(( member(var(N, T, _), Vs), atom(N), ir_rc_unknown_out(T, Ns) ), ir_rc_gpoison(N)), ir_rc_ut_members(B, Ns).
ir_rc_ut_item(function(_, _, R, N, Ps, _, B), Ns) :- !, ( ( ir_rc_unknown_out(R, Ns) ; member(P, Ps), ir_rc_unknown_out(P, Ns) ) -> ir_rc_gpoison(N) ; true ), ( B == none -> true ; ir_rc_ut_members(B, Ns) ).
ir_rc_ut_item(I, Ns) :- ir_rc_ut_members(I, Ns).
ir_rc_ut_members(X, Ns) :- nb_getval('$ir_mpoison', Ms0), findall(M, ( ck_sub_term(Y, X), compound(Y), Y = member(T, M, _), atom(M), ir_rc_unknown_out(T, Ns) ), Ms1), append(Ms1, Ms0, Ms2), sort(Ms2, Ms), nb_setval('$ir_mpoison', Ms).
ir_rc_ut_named(N) :- ccl_lang(c), catch(ccl_typedef_of(N, _), _, fail), !.   % ... a typedef that the block around has (1.6.218)
ir_rc_ut_int(T, _, T) :- \+ compound(T), !.   % clang's int in the unknown name's place: `typedef Unk *T;' is a pointer to int (1.6.214)
ir_rc_ut_int(base(Q, [typedef(N)]), Ns, base(Q, [int])) :- memberchk(N, Ns), !.
ir_rc_ut_int(T0, Ns, T) :- T0 =.. [F|As0], ir_rc_ut_ints(As0, Ns, As), T =.. [F|As].
ir_rc_ut_ints([], _, []).
ir_rc_ut_ints([A0|As0], Ns, [A|As]) :- ir_rc_ut_int(A0, Ns, A), ir_rc_ut_ints(As0, Ns, As).
ir_rc_unknown_in(T, Ns) :- ck_sub_term(X, T), compound(X), X = base(_, [typedef(N)]), memberchk(N, Ns), !.
ir_rc_unknown_out(T, Ns) :- ir_ut_outer(T, N), memberchk(N, Ns), !.

%% THE UNIT'S END: the errors that wait still, then every word is the driver's (error(ir_errors, _)); with no error of clang's
%% the first of the compiler's own is thrown, the words as they stood when it was met
%% ... a phase that fails with no word of its own says the errors that the read and the phase have found before it (1.6.214): `Q::~Q() { }' over n's Q was `not lowered yet: phase(desugaring)' alone
ir_rc_phase(P) :- ( ir_rc_on, nb_current('$ir_pend', [_|_]) -> ir_rc_finish ; true ), ir_fail(phase(P)).
ir_rc_finish :- ir_rc_flush(all, 0), nb_setval('$ir_rc_end', yes), ( nb_current('$ir_rc_cut', yes) -> Tn = [] ; nb_getval('$ir_rc_tents', Tn0), reverse(Tn0, Tn) ),   % a unit that ends at a missing header has no end (dr_words_before/3)
    forall(member(T, Tn), ir_rc_put(T)), nb_setval('$ir_rc_end', no), ( ir_rc_failed -> ( ccl_lang(cpp), nb_current('$wx_caps', _), wx_lam_place -> true ; true ), ( ccl_lang(cpp), nb_current('$dr_wextra', yes), wx_timed_back -> true ; true ),   % the lambdas' words at their places (1.6.214): a mark of one was printed for them
     ( nb_current('$ir_rc_cut', yes) -> true ; catch(ir_flush_tentatives, _, true) ), ir_rc_get('$ir_warnings', Ws1), reverse(Ws1, Ws20), ir_rc_ndst_out(Ws20, Ws21), ir_rc_deduced_out(Ws21, Ws22), ir_rc_ci_out(Ws22, Ws23), ir_rc_safe_out(Ws23, Ws2), ir_rc_order(Ws2, Ws3), reverse(Ws3, Ws4), nb_setval('$ir_warnings', Ws4), throw(error(ir_errors, none)) ; nb_current('$ir_rc_first', f(E, W)) -> ir_rc_words_back(W), throw(E) ; true ).
%% ... AN ERROR OF A STATEMENT THAT DEPENDS ON NO PARAMETER OF ITS TEMPLATE IS THE TEMPLATE'S OWN TEXT'S (1.6.214; [temp.res.general]/6; cpp_rc_ndst/4): `return s->zz;'
%% of a class template's member said it under each instance, with the note of what asked it; clang++ says it once, where the text stands, with none
ir_rc_ndst_out(Ws0, Ws) :- ( ccl_lang(cpp), catch('$cpp_ndst'(_, _, _), _, fail) -> ir_rc_ndst_walk(Ws0, 0, [], Ws1, Os), ( Os == [] -> Ws = Ws0 ; ir_rc_ndst_put(Os, Ws1, Ws) ) ; Ws = Ws0 ).
ir_rc_ndst_put([], Ws, Ws).   % before the instances, which clang++ makes at the unit's end
ir_rc_ndst_put([S|Ss], Ws0, Ws) :- S = w(_, _, L), ( append(Pre, [W|Post], Ws0), W = w(W0, _, L1), ( W0 = '$inst'(on(_, _)) ; integer(L1), L1 > L ) -> append(Pre, [S, W|Post], Ws1) ; append(Ws0, [S], Ws1) ), ir_rc_ndst_put(Ss, Ws1, Ws).
ir_rc_ndst_walk([], _, Os, [], Rs) :- reverse(Os, Rs).
ir_rc_ndst_walk([W|Ws], D, Os0, Out, Os) :-
    (   W = w('$inst'(X), _, _) -> ( X == off -> D1 is D - 1 ; D1 is D + 1 ), Out = [W|Out1], Os1 = Os0
    ;   D1 = D, D > 0, W = w(err(error(not_lowered(N), where(_, Ln)), Nt), P, L), ir_rc_ndst_names(N, L) -> Out = Out1, W1 = w(err(error(not_lowered(N), where(file, Ln)), Nt), P, L), ( member(w(err(error(not_lowered(N1), _), _), P1, L1), Os0), N1 == N, P1 == P, L1 == L -> Os1 = Os0 ; Os1 = [W1|Os0] )
    ;   D1 = D, Out = [W|Out1], Os1 = Os0 ), ir_rc_ndst_walk(Ws, D1, Os1, Out1, Os).
ir_rc_ndst_names(member_ref_none(N, _), L) :- atom(N), '$cpp_ndst'(L, X, _), ck_sub_term(Y, X), compound(Y), ( Y = member(_, M) ; Y = arrow(_, M) ), M == N, !.
%% ... AN INSTANCE WHOSE RESULT IS DEDUCED IS MADE WHERE ITS CALL STANDS (1.6.214; [dcl.spec.auto.general]/13): its words, a generic lambda's among them, stand before the words of a later line of what called it, where the others'
%% are said at the unit's end
ir_rc_deduced_out(Ws0, Ws) :- ( ccl_lang(cpp) -> ir_rc_deduced_walk(Ws0, Ws1, Gs) ; Gs = [] ), ( Gs == [] -> Ws = Ws0 ; foldl(ir_rc_deduced_put, Gs, Ws1, Ws) ).
ir_rc_deduced_walk([], [], []).
ir_rc_deduced_walk([W|Ws], Out, Gs) :- W = w('$inst'(on(Ns, I)), _, _), ir_rc_inst_group(Ws, 0, In, Ws1), !, ( Ns = [_|_], last(Ns, n(L, _, _, _)), integer(L), ir_inst_deduced(I) -> Gs = [L-[W|In]|Gs1], Out = Out1 ; append([W|In], Out1, Out), Gs = Gs1 ), ir_rc_deduced_walk(Ws1, Out1, Gs1).
ir_rc_deduced_walk([W|Ws], [W|Out], Gs) :- ir_rc_deduced_walk(Ws, Out, Gs).
ir_rc_inst_group([W|Ws], D, [W|In], R) :- ( W = w('$inst'(off), _, _) -> ( D =:= 0 -> In = [], R = Ws ; D1 is D - 1, ir_rc_inst_group(Ws, D1, In, R) ) ; W = w('$inst'(on(_, _)), _, _) -> D1 is D + 1, ir_rc_inst_group(Ws, D1, In, R) ; ir_rc_inst_group(Ws, D, In, R) ).
ir_rc_deduced_put(L-G, Ws0, Ws) :- ( append(Pre, [W|Post], Ws0), W = w(W0, P, L1), ( W0 = '$inst'(on(Ns, I)) -> \+ ( ir_inst_deduced(I), last(Ns, n(L2, _, _, _)), integer(L2), L2 =< L ) ; W0 \= '$inst'(_), P == none, integer(L1), L1 > L, \+ ir_rc_in_group(Post) ) -> append(G, [W|Post], Post1), append(Pre, Post1, Ws) ; append(Ws0, G, Ws) ).
ir_rc_in_group(Ws) :- member(w('$inst'(X), _, _), Ws), !, X == off.
%% ... AND A CLASS TEMPLATE'S INSTANCE'S OWN, a false assertion and its members' faults, stand where the instance is asked, before the words of a later line and the functions' instances (1.6.214; [temp.inst]/2)
ir_rc_ci_out(Ws0, Ws) :- ( ccl_lang(cpp) -> partition(ir_rc_ci_word, Ws0, Is, Ws1) ; Is = [] ), ( Is == [] -> Ws = Ws0 ; foldl(ir_rc_ci_put, Is, Ws1, Ws) ).
ir_rc_ci_word(W) :- ir_rc_ci_use(W, _).
%% ... the safe part's word on the line of an error in clang's words is of what the error made (1.6.214): a lambda's body and an own header's had both
ir_rc_safe_out(Ws0, Ws) :- findall(P-L, ( member(w(err(E, _), P, L), Ws0), ir_rc_class(E, clang, _) ), Cs), ( Cs == [] -> Ws = Ws0 ; exclude(ir_rc_safe_beside(Cs), Ws0, Ws1), ir_rc_ungrouped(Ws1, Ws) ).
ir_rc_ungrouped([], []).
ir_rc_ungrouped([W|Ws], Out) :- ( W = w('$inst'(on(_, _)), _, _), Ws = [w('$inst'(off), _, _)|Ws1] -> ir_rc_ungrouped(Ws1, Out) ; Out = [W|Out1], ir_rc_ungrouped(Ws, Out1) ).   % (an instance with no word left)
ir_rc_safe_beside(Cs, w(err(E, _), P, L)) :- memberchk(P-L, Cs), ir_rc_class(E, safe, _).
ir_rc_ci_use(w(err(error(W, _), _), _, _), U) :- ( W = not_lowered(with_notes(_, [N|_])) -> ( N = at(U) -> true ; N = ci(Cs), last(Cs, c(_, _, U)) ) ; W = static_assert_of(_, _, _, Cs), Cs = [_|_], last(Cs, c(_, _, U)) ), integer(U), \+ ccl_line_plain(U, _, _), !.
ir_rc_ci_put(I, Ws0, Ws) :- ir_rc_ci_use(I, U), ( append(Pre, [W|Post], Ws0), W = w(W0, P, L1), ( W0 = '$inst'(on(_, _)) -> true ; W0 = err(error(static_assert_of(_, _, _, Cs), _), _), last(Cs, fi(_)) -> true ; W0 \= '$inst'(_), P == none, integer(L1), L1 > U, \+ ( ir_rc_ci_use(W, U1), U1 =< U ), \+ ir_rc_in_group(Post) ) -> append(Pre, [I, W|Post], Ws) ; append(Ws0, [I], Ws) ).
ir_rc_failed :- ( nb_current('$ir_errs', yes) ; ir_rc_get('$ir_warnings', Ws), member(H, Ws), H \= w(err(_, _), _, _), dr_hard_word(H) ), !.

%% the words of a unit with an error, those of the program's own headers, by their lines, before the file's of a later line than
%% the #include that brings them
%% (1.6.218: a header's of a header by its place in the text, dr_pos_key/4, not by its name: `h.h' that includes `in.h' said its own later line first)
ir_rc_order(Ws0, Ws1) :- ccl_lang(cpp), partition(ir_rc_inner_word, Ws0, In, Out), In \== [], !, ir_rc_inner_weave(In, Out, Ws), ir_rc_order_(Ws, Ws1).
ir_rc_order(Ws, Ws1) :- ir_rc_order_(Ws, Ws1).
ir_rc_order_(Ws, Ws1) :- ( nb_current('$ccl_src_file', F) -> true ; F = none ), findall(k(T, K, P)-W, ( member(W, Ws), ir_rc_hdr_word(W, T, P, L), dr_pos_key(F, P, L, K) ), KVs0), KVs0 \== [], !, exclude(ir_rc_is_hdr_word, Ws, Ms), keysort(KVs0, KVs), ir_rc_weave(KVs, Ms, Ws1).
ir_rc_order_(Ws, Ws).
%% ... in C++ those of a block's class's member functions, which stand after the function that holds the class, before its words of a later line (1.6.214)
ir_rc_inner_word(w(err(error(_, where(Fn, line(L))), _), none, _)) :- atom(Fn), integer(L), sub_atom(Fn, _, _, _, '.local_'), !.
ir_rc_inner_weave([], Ws, Ws).
ir_rc_inner_weave([W|In], Ws0, Ws) :- W = w(_, _, L), ( append(Pre, [X|Post], Ws0), X = w(_, none, L1), integer(L1), L1 > L -> append(Pre, [W, X|Post], Ws1) ; append(Ws0, [W], Ws1) ), !, ir_rc_inner_weave(In, Ws1, Ws).
ir_rc_is_hdr_word(W) :- ir_rc_hdr_word(W, _, _, _), !.
ir_rc_hdr_word(w(return_type(_, N, L0), none, _), T, P, L) :- atom(N), catch('$ir_hfile'(N, P), _, fail), atom(P), P \== none, !, ( ccl_line_plain(L0, _, L1) -> true ; L1 = L0 ), dr_fn_close(P, L1, L), catch(dr_top_include_line(P, T), _, fail), integer(T), !.   % a body's end, by its closing brace (1.6.208)
ir_rc_hdr_word(W, T, P, L) :- W = w(_, P0, C), ( ccl_line_plain(C, P, L) -> true ; P = P0, L = C ), atom(P), P \== none, \+ nb_current('$ccl_src_file', P), catch(dr_top_include_line(P, T), _, fail), integer(T), !.
ir_rc_weave([], Ms, Ms).
ir_rc_weave([k(T, _, _)-W|KVs], Ms, [W|Ws]) :- \+ ( Ms = [w(_, _, L)|_], integer(L), L < T ), !, ir_rc_weave(KVs, Ms, Ws).
ir_rc_weave(KVs, [M|Ms], [M|Ws]) :- ir_rc_weave(KVs, Ms, Ws).

%% ---- the check -----------------------------------------------------------------------------------------------------------
%% a function that the check refuses is one whose error waits, and the check goes on at the next; the scope is the file's again
ck_fn_checked(L, _, Name, Ps, Body) :- ir_rc_on, nb_current('$cpp_rc_errs', [_|_]), ck_sub_term(X, Body), nonvar(X), X = '$refused'(_), !,   % a body that the desugaring refused has clang's errors, and the safe part no word of it
    nb_setval('$ck_fn', Name), nb_setval('$ck_line', L), ( catch(\+ \+ ck_form_errors(Name, L, Ps, Body), E, true) -> true ; true ), ( nonvar(E), ir_rc_through(E) -> throw(E) ; true ).   % ... but its form is clang's own matter: a name declared twice, a jump, a label, a case (1.6.214)
ck_fn_checked(_, _, Name, _, _) :- ir_rc_on, atom(Name), ( catch('$cpp_cxfn_err'(Name), _, fail) -> true ; nb_current('$cpp_cxfn_named', Fs), nb_current('$ccl_src_file', Sf), memberchk(Sf-Name, Fs) ), !.   % ... nor of a constexpr function with a fault of its own (1.6.214, cpp_cxfn_said/2)
ck_fn_checked(_, _, '$cpp_ginit', _, _) :- ir_rc_on, nb_current('$cpp_rc_errs', [_|_]), !.   % ... nor of the function that makes the unit's globals, of which one that is refused is gone, its address a pointer that nothing is behind (1.6.214)
ck_fn_checked(L, Ret, Name, Params, Body) :- ir_rc_on, !, nb_getval('$ccl_scope', S0), length(S0, D),
    ( catch(\+ \+ ck_walked(L, Ret, Name, Params, Body), E, true) -> true ; E = error(not_lowered(phase(check)), where(Name, line(L))) ),
    ( var(E) -> true ; ir_rc_through(E) -> throw(E) ; ir_rc_scope_to(D), ( ir_rc_class(E, _, T), ir_rc_place(E, P, L1), nb_getval('$ir_pend', Es), memberchk(pe(P, Name, L1, T, _, _), Es) -> true ; ir_rc_pend(E, Name) ) ).   % one that the function's form gave already is that one
ck_fn_checked(L, Ret, Name, Params, Body) :- \+ \+ ck_walked(L, Ret, Name, Params, Body).
ir_rc_scope_to(D) :- nb_getval('$ccl_scope', S), length(S, N), ( N > D -> ccl_scope_pop, ir_rc_scope_to(D) ; true ).
%% the faults of a list Ln-W, each by the goal that throws its words: the first alone without the recovery
ck_faults(_, [], _).
ck_faults(G, [Ln-W|Ps], Fn) :- nb_current('$ir_tdef_fs', Es), is_list(Es), !, nb_setval('$ck_line', Ln), nb_setval('$ir_fail_note', none), catch(call(G, W), E, true), ( var(E) -> true ; ( nb_current('$ir_fail_note', Nt) -> true ; Nt = none ), nb_setval('$ir_tdef_fs', [E-Nt|Es]) ), ck_faults(G, Ps, Fn).   % a template's text (ir_tdef_forms/1)
ck_faults(G, [Ln-W|Ps], Fn) :- nb_setval('$ck_line', Ln), ( ir_rc_on -> catch(call(G, W), E, true), ( var(E) -> true ; ir_rc_through(E) -> throw(E) ; ir_rc_pend(E, Fn) ), ck_faults(G, Ps, Fn) ; call(G, W) ).

%% ---- the unit's items ---------------------------------------------------------------------------------------------------
%% an item under the recovery: a function that throws is lowered again, statement by statement; another item's error is noted,
%% its declarators each on its own; and the errors that wait up to the next item's line are said in their places
ir_rc_item(I, Is) :- nb_getval('$ir_rc_nl', O0), ( ir_rc_next_line(Is, O1) -> nb_setval('$ir_rc_nl', O1) ; true ), ( nb_getval('$ir_pend', [_|_]), ir_rc_next_line([I], L0) -> ir_rc_flush(L0, 1000000000) ; true ), ir_rc_words(W0),   % ... those that wait for a line before the item's first
    nb_getval('$ir_errs', Er0), nb_setval('$ir_errs0', Er0), nb_setval('$ir_fn_err', no), ir_rc_get('$ir_implicit_lib', Ls), nb_setval('$ir_rc_lib', Ls),
    ( ir_rc_waits(I) -> E = error(not_lowered(waits), none) ; catch(\+ \+ ir_item(I), E, true) -> true ; ir_item_name(I, N), E = error(not_lowered(item(N)), where(file, line(0))) ),
    ( var(E) -> true ; ir_rc_through(E) -> throw(E) ; ir_rc_failed(I, E, W0), ir_rc_late_in ),
    nb_setval('$ir_rc_nl', O0),   % the line of the item after a namespace's last is the next one's of the file
    ir_rc_item_end(I, Is, W0).
%% ... the words that stand after an object's error, `int x = 1 / 0;', are said there: a second such object took the first one's away (1.6.214)
ir_rc_late_in :- nb_current('$ir_late_warns', Ls), Ls = [_|_], !, nb_setval('$ir_late_warns', []), ir_rc_get('$ir_warnings', Ws), append(Ls, Ws, Ws1), nb_setval('$ir_warnings', Ws1).
ir_rc_late_in.
%% a function whose own names wait as errors is walked by its statements at once: a pointer to an unknown type is lowered, and
%% the names that its declaration did not declare to clang are in its uses
ir_rc_waits(function(_, _, _, N, _, _, B)) :- B \== none, nb_getval('$ir_pend', Es), member(pe(_, N0, _, _, E, clang), Es), N0 == N, E = error(not_lowered(W), _), memberchk(W, [undeclared_use(_), unknown_type(_)]), !.
ir_rc_failed(I, E, W0) :- ( E \= error(not_lowered(waits), _), ir_rc_class(E, K, _), K \== clang, nb_current('$ir_errs', no) -> ir_rc_keep_first(E) ; true ), nb_setval('$ir_fail_file', none), ir_rc_again(I, E, W0), !, ( I = declaration(_, _, _, _) -> ir_rc_late ; true ).
ir_rc_failed(_, _, _).
%% ... the words that a refused initializer says after its error stand there, not at the unit's end (1.6.214): `int z = 1 / 0;' had its division after the later functions' errors
ir_rc_late :- ( nb_current('$ir_late_warns', Ws), Ws = [_|_] -> nb_setval('$ir_late_warns', []), reverse(Ws, Ws1), forall(member(W, Ws1), ir_rc_put(W)) ; true ).
%% ... an unused definition of the program's own header (1.6.199, ir_item/1's `$hdr_trial'(I)): walked as any other for its errors, the
%% module's state put back after it, and a form that the compiler lowers not yet no error of the program's
ir_rc_again('$hdr_trial'(I), E, W0) :- !, ir_trial_keep(St), nb_setval('$ir_trial', yes), ir_rc_again(I, E, W0), nb_setval('$ir_trial', no), ir_trial_back(St).
ir_rc_again(I0, _, W0) :- I0 = function(FL, _, _, Name, _, _, Body), Body \== none, !, ir_rc_words_back(W0), ir_rc_forget(Name, FL), ir_rc_sig(I0, I),
    nb_setval('$ir_rec', yes), ( catch(\+ \+ ir_item(I), E1, true) -> true ; E1 = none ), nb_setval('$ir_rec', no), nb_setval('$ir_sig_bad', []),
    ( var(E1) -> true ; E1 == none -> true ; ir_rc_through(E1) -> throw(E1) ; ir_rc_note(E1) ).
ir_rc_again(declaration(L, Sto, B, Vs), _, W0) :- Vs = [_, _|_], !, ir_rc_words_back(W0), nb_setval('$ir_fail_file', none), ir_rc_gvars(Vs, L, Sto, B).
%% ... C's initializer that has a conversion's error is walked again to its end (1.6.214): each item's error is said, `struct P x = { "p", 3 };' two, and then
%% that an address in a narrow integer is no constant (ir_ginit_ptrs/2); the first item's alone was
ir_rc_again(I, error(not_lowered(X), _), W0) :- I = declaration(_, _, _, [var(_, _, Init)]), compound(Init), ( Init = init(_) ; ck_sub_term(Y, Init), compound(Y), Y = compound_lit(_, _) ), ccl_lang(c), compound(X), functor(X, F, _), memberchk(F, [c_int_conversion, ptr_conversion]), !, ir_rc_words_back(W0),
    nb_setval('$ir_rec', yes), ( catch(\+ \+ ir_item(I), E1, true) -> true ; E1 = none ), nb_setval('$ir_rec', no), ( var(E1) -> true ; E1 == none -> true ; ir_rc_through(E1) -> throw(E1) ; E1 = error(not_lowered(W1), _), W1 \= global_init(_) -> ir_rc_note(E1) ; true ).
ir_rc_again(I, E, _) :- I = declaration(_, _, _, [var(N, T, Init)]), !, ( E = error(_, W) -> ir_item_hfile(I, W) ; true ), ( compound(Init) -> ( ir_rc_ginit_site(E, T, Init) -> true ; ir_rc_ginit(E, Init), ir_rc_ginit_addr(E, T, Init) ) ; ir_rc_note(E), ir_rc_gpoison(N) ).
ir_rc_again(_, E, _) :- ir_rc_note(E).
%% ... A TYPE NAME THAT NOTHING DECLARES IS clang's int IN A FUNCTION'S SIGNATURE, C's too (1.6.214): `int g(Q x) { return zz; }' lost each error of the body, and `Q g(int k) { ... }' too. The parameter's uses say nothing
ir_rc_sig(function(L, S, R0, N, Ps0, V, B), function(L, S, R, N, Ps, V, B)) :- ccl_lang(c), nb_current('$ir_ut_names', Ns), is_list(Ns), Ns \== [], findall(M, ( member(P, Ps0), arg(1, P, T), ir_rc_unknown_out(T, Ns), arg(2, P, M), atom(M), M \== anon ), Ms), !,
    ( ir_rc_unknown_out(R0, Ns) -> Bad = ['$ret'|Ms] ; Bad = Ms ), nb_setval('$ir_sig_bad', Bad), ir_rc_ut_int(R0, Ns, R), ir_rc_ut_int(Ps0, Ns, Ps).
ir_rc_sig(I, I).
%% ... whose words come before the body's of the signature's line
ir_rc_of_sig(function(FL, _, R, _, Ps, _, _), pe(_, _, L, _, error(not_lowered(unknown_type(N)), _), _)) :- L == FL, ccl_lang(c), ( ir_rc_unknown_out(R, [N]) ; member(P, Ps), ir_rc_unknown_out(P, [N]) ), !.
ir_rc_sig_first([], Ws, Ws).
ir_rc_sig_first([pe(P, _, L, _, E, _)|Ps], Ws0, Ws) :- ir_rc_sig_first(Ps, Ws0, Ws1), ir_rc_pnote(E, Nt), W = w(err(E, Nt), P, L), ( append(Pre, [X|Post], Ws1), X = w(_, _, L1), integer(L1), L1 >= L -> append(Pre, [W, X|Post], Ws) ; append(Ws1, [W], Ws) ).
ir_rc_sig_noret :- nb_current('$ir_sig_bad', ['$ret'|_]).
ir_rc_sig_poison :- ( nb_current('$ir_sig_bad', Ms), Ms = [_|_] -> forall(( member(N, Ms), N \== '$ret' ), ir_rc_poison(N, base([], [int]))) ; true ).
ir_rc_gvars([], _, _, _).
ir_rc_gvars([V|Vs], L, Sto, B) :- ir_rc_words(W), ( catch(\+ \+ ir_item(declaration(L, Sto, B, [V])), E, true) -> true ; E = none ),
    ( var(E) -> true ; E == none -> true ; ir_rc_through(E) -> throw(E) ; ir_rc_again(declaration(L, Sto, B, [V]), E, W) ), ir_rc_gvars(Vs, L, Sto, base([], [int])).
%% the words of a function's first walk that its second says again: what it noted as said once
ir_rc_forget(Name, FL) :- ( ccl_nm_get('$ir_seen_fns', Name, Ss), select(s(Name, _, FL, definition), Ss, Ss1) -> ccl_nm_put('$ir_seen_fns', Name, Ss1) ; true ),
    ccl_nm_open('$ir_kw_seen'), ccl_nm_open('$ir_fmt_seen'),   % the counts are of a function's own words, and those before it are at their ends
    ( nb_current('$ir_rc_lib', Ls) -> nb_setval('$ir_implicit_lib', Ls) ; true ), nb_getval('$ccl_scope', S0), ( S0 == [] -> true ; ir_rc_scope_to(0) ).
%% the undeclared names of a file's initializer, each an error, in the order of its text
%% ... A CALL'S NAME IN C BELOW C23 (1.6.204; clang's ImplicitlyDefineFunction): `int j = 1 + Q(1);' was `use of undeclared identifier
%% 'Q'' where clang says `call to undeclared function 'Q'' and, where the call is evaluated, that the initializer is no constant; the
%% name is declared from there on, in the file's later initializers and functions ('$ir_gimplicit')
ir_rc_ginit(error(not_lowered(undeclared_use(_)), W), Init) :- \+ ccl_lang(cpp), \+ ccl_c_at_least(23), ir_rc_undeclared(Init, Ns), member(N0, Ns), ir_rc_called(N0, Init), !,
    forall(member(N, Ns), ( ir_rc_poisoned(N) -> true ; ir_rc_called(N, Init) -> ir_rc_gcall(N, W) ; ir_rc_note(error(not_lowered(undeclared_use(N)), W)) )),
    ( forall(member(N, Ns), ir_rc_called(N, Init)), ir_rc_live_call(Init) -> ir_rc_note(error(not_lowered(not_constant_init), W)) ; true ).
%% ... THE ERRORS THAT ITS OPERANDS HAVE WHEREVER THEY STAND, as a statement's (1.6.214): `int v = gf(1);' over `int gf(int, int)' was `initializer element is
%% not a compile-time constant', and `int v = 1.5 % 2;' `not lowered yet', where clang's Sema says the call's and the operator's own
ir_rc_ginit(E, Init) :- E = error(_, W), ir_rc_impl_mark, nb_setval('$ir_rc_mended', []), nb_setval('$ir_rx', []), nb_setval('$ir_rx_poison', no), ir_rc_rxs([Init], _), nb_getval('$ir_rx', Rs0), member(e(_, _), Rs0), !, reverse(Rs0, Rs), forall(member(R, Rs), ir_rc_say(R, W)).
ir_rc_ginit(E, Init) :- ir_rc_undeclared(Init, Ns), ( E = error(not_lowered(undeclared_use(N0)), W), Ns = [N0|_] -> forall(( member(N, Ns), \+ ir_rc_poisoned(N) ), ir_rc_note(error(not_lowered(undeclared_use(N)), W))) ; ir_rc_note(E) ).
%% A DEFAULT ARGUMENT'S FAULTS THAT THE LOWERING FINDS (1.6.214; [dcl.fct.default]/5), whether a call takes it or none: `int f(int a = A().n);' over a class with no member n was built. The desugaring keeps each that it
%% walked, '$cpp_dflt_walk'(Line, Its name, Expression), and the operands are asked before the items, whose lines the errors wait for
ir_rc_dflts :- ( ccl_lang(cpp), ir_rc_on -> forall(( catch('$cpp_dflt_walk'(L, _, E), _, fail), \+ ( ck_sub_term(T, E), T == this ) ), ir_rc_dflt(L, E)) ; true ).
%% ... AND WHAT A NESTED CLASS'S BODIES ARE LOWERED TO STANDS BEFORE EVERY ITEM, its holder's registration having walked them: in a unit with an error each goes to its line, and a fault of the class
%% waits for its own
ir_rc_placed(Us, Vs) :- ( ir_rc_on, member(unit(Is0), Us), member(I0, Is0), nonvar(I0), I0 = '$refused'(_, _) -> ir_rc_placed_units(Us, Vs) ; Vs = Us ).
ir_rc_placed_units([], []).
ir_rc_placed_units([unit(Is)|Us], [unit(Js)|Vs]) :- !, forall(( member(I, Is), nonvar(I), I = '$refused'(at(L), K) ), ( catch(ir_rc_refused(K), E, true), ( var(E) -> true ; ir_rc_through(E) -> throw(E) ; E = error(not_lowered(undeclared_use('$rc')), _) -> true
        ; ( E = error(W, where(_, line(0))) -> E1 = error(W, where(file, line(L))) ; E1 = E ), ir_rc_pend(E1, file) ) )),
    partition(ir_rc_nested_fn, Is, Ns, Is1), ir_rc_put_nested(Ns, Is1, Js), ir_rc_placed_units(Us, Vs).
ir_rc_placed_units([U|Us], [U|Vs]) :- ir_rc_placed_units(Us, Vs).
ir_rc_nested_fn(I) :- nonvar(I), I = function(L, _, _, N, _, _, _), integer(L), L > 0, L < 67108864, atom(N), catch('$cpp_encl'(C, _), _, fail), atom(C), atom_concat(C, '.', P), sub_atom(N, 0, _, _, P), \+ sub_atom(N, _, _, _, '.local_'), \+ sub_atom(N, 0, _, _, 'lambda.'), !.
ir_rc_put_nested([], Is, Is).
ir_rc_put_nested([N|Ns], Is, Js) :- arg(1, N, L), ( append(A, [I|B], Is), nonvar(I), I =.. [F, L1|_], F \== '$refused', integer(L1), L1 > L, L1 < 67108864 -> append(A, [N, I|B], Is1) ; append(Is, [N], Is1) ), ir_rc_put_nested(Ns, Is1, Js).
ir_rc_dflt(L, E) :- nb_getval('$ir_rc_dbad', Bs), ir_dry_names(Ns), findall(K, ( member(K, Ns), nb_current(K, _) ), Ks), ir_dry_values(Ks, Vs), ir_dry_undo(U),
    nb_setval('$ir_line', L), nb_setval('$ir_rx', []), nb_setval('$ir_rx_poison', no), nb_setval('$ir_rc_dbad', []), ( catch(ir_rc_rxs([E], _), _, fail) -> true ; true ), nb_getval('$ir_rx', Rs0),
    ir_dry_undone(U), forall(( member(K2, Ns), nb_current(K2, _), \+ memberchk(K2, Ks) ), nb_delete(K2)), ir_dry_restore(Ks, Vs),   % ... the lowering of the items keeps nothing of it, a type's definition or a string among it
    findall(R, ( member(R, Rs0), R = e(_, _) ), Rs1), reverse(Rs1, Rs), ( Rs == [] -> nb_setval('$ir_rc_dbad', Bs) ; nb_setval('$ir_rc_dbad', [E|Bs]), forall(member(e(X, Nt), Rs), ( nb_setval('$ir_arg_note', none), nb_setval('$ir_fail_note', Nt), ir_rc_pend(error(not_lowered(X), where(file, line(L))), file) )) ).   % (each waits for its line among the items' errors)
ir_rc_undeclared(X, Ns) :- findall(N, ( ck_sub_term(Y, X), nonvar(Y), Y = id(N), atom(N), catch(ir_ginit_undeclared(Y, _), _, fail) ), Ns).
%% ... and what its object's type refuses of the value, which clang's Sema asks before the constant: a local's declaration of the type tried over it
ir_rc_ginit_site(E, T, Init) :- \+ ccl_lang(cpp), E = error(not_lowered(not_constant_init), W), ir_rc_snap(Sn), nb_setval('$ir_quiet', yes), nb_setval('$ir_rec', no), ( catch(\+ \+ ir_stmt_x(declaration(0, none, base([], [int]), [var('$rc_g', T, Init)])), E0, true) -> true ; E0 = none ),
    ir_rc_restore(Sn), nonvar(E0), E0 = error(not_lowered(X), _), ir_rc_class(E0, clang, _), !, ir_rc_head(error(not_lowered(X), W), [Init]).
%% ... an address for an integer that is narrower than it, `int i = "x";', is no constant after its own word (1.6.204; clang's
%% CheckForConstantInitializer)
ir_rc_ginit_addr(error(not_lowered(c_int_conversion(ptr_int, initializing, _, _, _)), W), T, Init) :- \+ ccl_lang(cpp), catch(ccl_size_of(T, S), _, fail), S < 8, catch(ir_gaddr_true(Init), _, fail), !, ir_rc_note(error(not_lowered(not_constant_init), W)).
ir_rc_ginit_addr(_, _, _).
ir_rc_called(N, X) :- ck_sub_term(Y, X), compound(Y), Y = call(F, _), F == id(N), !.
ir_rc_gcall(N, W) :- nb_getval('$ir_gimplicit', Ns), ( memberchk(N, Ns) -> true ; nb_setval('$ir_gimplicit', [N|Ns]), ir_rc_note(error(not_lowered(undeclared_gcall(N)), W)) ).
ir_rc_live_call(X) :- compound(X), \+ X = sizeof(_), ( X = call(id(_), _) -> true ; X =.. [_|As], member(A, As), ir_rc_live_call(A) ), !.
ir_rc_gpoison(N) :- nb_getval('$ir_gpoison', Ns), ( memberchk(N, Ns) -> true ; nb_setval('$ir_gpoison', [N|Ns]) ).

%% ... THE ERRORS THAT WAIT, WHERE THE ITEM ENDS: a function's own among its words by their lines, before the first of its
%% parse's words of a later line, and an undeclared label's after them; the safe part's word is dropped where the function
%% has an error of clang's, whose flow analyses walk no such body. Those of the lines up to the next item's come after it
ir_rc_item_end(I, Is, ws(Ws0, _, _, _, _)) :- nb_getval('$ir_pend', Es), ( Es == [] -> true ; ir_rc_item_end_(I, Is, Ws0, Es) ).
ir_rc_item_end_(I, Is, Ws0, Es) :-
    ( ir_rc_next_line(Is, NL) -> true ; nb_getval('$ir_rc_nl', NL) ),
    (   I = function(FL0, _, _, Name, _, _, B), B \== none, ( ir_rc_of_header(I) -> ir_rc_in_header(Name, FL0, Is, FL), NLf = NL ; FL = FL0, ir_rc_fn_past(FL0, NL, NLf) ), partition(ir_rc_pend_of(Name, FL, NLf), Es, Mine0, _), Mine0 \== []
    ->  ( memberchk(pe(_, _, _, _, _, safe), Mine0), ir_rc_owns(I) -> nb_setval('$ir_warnings', Ws0), nb_getval('$ir_errs0', Er0), nb_setval('$ir_errs', Er0), nb_setval('$ir_fn_err', no), Mine1 = [] ; Mine1 = Mine0 ),
        ir_rc_get('$ir_warnings', Ws), length(Ws, N1), length(Ws0, N0), K is N1 - N0, ( K >= 0 -> length(New, K), append(New, Old, Ws) ; New = [], Old = Ws ),
        ( ( nb_current('$ir_fn_err', yes) ; nb_getval('$ir_apoison', Ap), Ap \== [], ck_sub_term(Y, I), nonvar(Y), Y = id(An), memberchk(An, Ap) ; memberchk(pe(_, _, _, _, _, clang), Mine1) ; member(H, New), dr_hard_word(H) ) -> exclude(ir_rc_pend_safe, Mine0, Mine) ; Mine = Mine0 ),
        partition(ir_rc_pe_end, Mine, Ends, MineE), reverse(New, Fwd00), ir_rc_inst_open(Name, Fwd00, Fwd, Grp), ir_rc_after_semi(MineE, [], Afts), exclude(ir_rc_is_after(Afts), MineE, Mine9), partition(ir_rc_of_read, Mine9, Rds, Oths), reverse(Rds, Rds1), partition(ir_rc_of_sig(I), Oths, Sigs, Oths1), append(Oths1, Rds1, Mine8), append(Mine8, Afts, Mine7), partition(ir_rc_of_label, Mine7, Lbs, Mine6), append(Mine6, Lbs, Mine2), ir_rc_insert(Mine2, Fwd, FwdE), ir_rc_insert(Ends, FwdE, Fwd0), ir_rc_sig_first(Sigs, Fwd0, Fwd01), ir_rc_inst_shut(Grp, Fwd01, Fwd02), ir_rc_value_first(Fwd02, Fwd1),   % the read's, each before the words of its line, the last of them first
        reverse(Fwd1, New1), append(New1, Old, Ws1), nb_setval('$ir_warnings', Ws1),
        subtract(Es, Mine0, Es1)
    ;   I = declaration(IL0, _, _, _), integer(IL0), ir_rc_get('$ir_warnings', Ws), length(Ws, N1), length(Ws0, N0), K is N1 - N0, K > 0, length(New, K), append(New, Old, Ws), partition(ir_rc_decl_stop(IL0, NL, New), Es, Mine3, Es1), Mine3 \== []
    ->  reverse(New, Fwd), reverse(Mine3, Mine4), ir_rc_insert(Mine4, Fwd, Fwd1), reverse(Fwd1, New1), append(New1, Old, Ws1), nb_setval('$ir_warnings', Ws1)   % a declaration's stop before the words that what is left of it gives (1.6.214)
    ;   Es1 = Es ),
    nb_setval('$ir_pend', Es1), ( I =.. [_, IL|_], integer(IL) -> true ; IL = 1000000000 ), ir_rc_flush(NL, IL).
%% ... the line after the function's `}': an error of the read past it comes after the function's words, its -Wreturn-type among them (1.6.214)
ir_rc_fn_past(L0, NL, NL1) :- ( integer(L0), L0 > 0, L0 < 67108864, nb_current('$ccl_src_file', F), catch(dr_close_line(F, L0, C), _, fail), integer(C), C >= L0, ( ccl_lang(cpp) -> NL \== C ; \+ ( integer(NL), NL =< C ) ) -> NL1 is C + 1 ; NL1 = NL ).   % (an item that the desugaring adds may stand on a line of the body, a block's typedef's, 1.6.214)
ir_rc_pend_of(Name, header(P, L0, NH), _, pe(P1, Fn, L, _, _, _)) :- !, ( Fn == Name -> true ; Fn == file, atom(P), P1 == P, L >= L0, ( integer(NH) -> L < NH ; true ) ).   % ... and the read's of its lines, a header's too (1.6.208)
ir_rc_pend_of(Name, FL, NL, pe(P, Fn, L, _, _, _)) :- L >= FL, ( Fn == Name -> true ; Fn == file, P == none, ( integer(NL) -> L < NL ; true ) ).   % ... and the read's of its lines
ir_rc_decl_stop(L0, NL, New, pe(none, file, L, _, error(said(Ws), _), _)) :- integer(L), L >= L0, ( integer(NL) -> L < NL ; true ), \+ memberchk(semi(_, _), Ws), member(w(_, _, L1), New), integer(L1), L1 >= L, !.
ir_rc_pend_safe(pe(_, _, _, _, _, safe)).
%% a header's function: its file, its line there and the next one of the header's items
ir_rc_in_header(Name, L, Is, header(P, L0, NH)) :- ( catch('$ir_hfile'(Name, P0), _, fail) -> P = P0 ; P = none ), ( ccl_line_plain(L, _, L1) -> L0 = L1 ; L0 = L ),
    ( member(I, Is), ir_rc_of_header(I), arg(1, I, L2), integer(L2), ( ccl_line_plain(L2, P2, L3) -> P2 == P, NH0 = L3 ; NH0 = L2 ), NH0 > L0 -> NH = NH0 ; NH = none ).
ir_rc_is_after(Afts, Pe) :- member(after(_, Pe1), Afts), Pe1 == Pe, !.
%% ... BUT A FUNCTION THAT OWNS, in cicilang's C, and that the safe part refuses has the safe part's word: the lowering of what it
%% refused calls the drains and the releases that the refusal is about, and its errors are none of clang's
ir_rc_owns(I) :- ck_sub_term(X, I), nonvar(X), ( X == own ; X = own(_) ; X = release(_) ; X = '$autodrop'(_) ; X = defer(_, _, _) ), !.
ir_rc_of_read(pe(_, _, _, _, error(R, _), _)) :- \+ ( R = refusal(M, _), atom(M), sub_atom(M, 0, _, _, 'constexpr variable') ), \+ R = not_lowered(_), \+ R = ownership(_, _, _), \+ ir_rc_semi(error(R, none)).
ir_rc_semi(error(R, _)) :- nonvar(R), R = said(Ws), \+ memberchk(semi(fndef(_), _), Ws), ( memberchk(semi(after(_), _), Ws) -> true ; memberchk(semi(eof, _), Ws) -> true ; memberchk(err(_, _, _, Ps), Ws), catch(dr_parts_text(Ps, M), _, fail), ( sub_atom(M, 0, _, _, 'expected \';\'') -> true ; memberchk(M, ['extraneous \')\' before \';\'', 'extraneous \']\' before \';\'']) ) ).   % ... but a `;' that is missing, after what stands before it
%% ... an error of a name that the expression before the `;' has not is another statement's of the line
ir_rc_file_end(error(said(Ws), _)) :- memberchk(semi(eof, _), Ws).
ir_rc_pe_end(pe(_, _, _, _, E, _)) :- ir_rc_file_end(E).
ir_rc_semi_other(error(said(Ws), _), X) :- memberchk(semi(_, Ns0), Ws), ( Ns0 = Ns-_ -> true ; Ns = Ns0 ), compound(X), X =.. [F, N|_], memberchk(F, [undeclared_use, undeclared_call, undeclared_fn]), \+ memberchk(N, Ns).
%% ... an instance's errors stand in its words' group, or in one of their own (1.6.214): `goto l;' past an initialization was said in f<int> before the errors of the functions after it
ir_rc_inst_open(Name, Ws, Ws1, G) :- ( ccl_lang(cpp), atom(Name), catch('$cpp_inst_at'(Name, _, _), _, fail) -> ( Ws == [] -> Ws1 = [], G = own(Name) ; Ws = [On|R], On = w('$inst'(on(_, _)), _, _), ir_rc_inst_group(R, 0, In0, []) -> append(Ws1, [Off], In0), G = grp(On, Off) ; Ws1 = Ws, G = none ) ; Ws1 = Ws, G = none ).
ir_rc_inst_shut(none, Ws, Ws).
ir_rc_inst_shut(own(Name), Ws0, Ws) :- ( catch(ir_inst_marked(Ws0, Name, Ws), _, fail) -> true ; Ws = Ws0 ).
ir_rc_inst_shut(grp(On, Off), Ws0, [On|Ws]) :- append(Ws0, [Off], Ws).
%% ... a label's word is the function's end's, after each error of its statements (1.6.214): `goto m; break;' said the label first
ir_rc_of_label(pe(_, _, _, _, E, _)) :- ir_rc_label(E).
ir_rc_label(error(ownership(undeclared_label, _, _), _)).
ir_rc_label(error(not_lowered(jump_bypass(_)), _)).
ir_rc_insert([], Ws, Ws).
ir_rc_insert([pe(P, _, L, _, E, _)|Ps], Ws0, Ws) :- E = error(refusal(_, _), At), nonvar(At), At = at(_, K), append(Pre, [X|Post], Ws0), ( X = w(err(error(refusal(_, _), At1), _), _, _), At1 == At -> true ; X = w(say('$lam'(N), _, _), _, _), catch('$cpp_closure_seq'(N, K), _, fail) ), !, ir_rc_pnote(E, Nt), append(Pre, [w(err(E, Nt), P, L), X|Post], Ws1), ir_rc_insert(Ps, Ws1, Ws).   % a word of a lambda's introducer or specifiers, before its body's (1.6.287)
ir_rc_insert([pe(_, _, L, _, E, _)|Ps], Ws0, Ws) :- ir_rc_semi(E), \+ ir_rc_semi_for(E), \+ ir_rc_file_end(E), member(w(err(E1, _), _, L1), Ws0), L1 == L, E1 = error(not_lowered(X1), _), ir_rc_nameless(X1), \+ ir_rc_semi_other(E, X1), \+ ir_rc_adl_call(X1, L), \+ ir_rc_corrected(X1, L), \+ ( E = error(said(EWs), _), memberchk(args(EAs), EWs), arg(1, X1, EN), memberchk(EN, EAs) ), !, exclude(ir_rc_chained(E), Ps, Ps1), ir_rc_insert(Ps1, Ws0, Ws).   % clang's parser asks no `;' after an expression that has an error, and leaves out what follows up to its `;'
ir_rc_insert([pe(P, _, L, _, E, _)|Ps], Ws0, Ws) :- ir_rc_semi(E), append(Pre, [X|Post], Ws0), ir_rc_semi_next(E, L, X), !, ir_rc_pnote(E, Nt), append(Pre, [w(err(E, Nt), P, L), X|Post], Ws1), ir_rc_insert(Ps, Ws1, Ws).
ir_rc_insert([pe(P, _, L, _, E, _)|Ps], Ws0, Ws) :- ir_rc_semi_for(E), E = error(said(Es), _), \+ memberchk(semi(forcmp, _), Es), append(Pre, [X|Post], Ws0), X = w(WX, _, L), ir_rc_unused_cmp(WX), !, ir_rc_pnote(E, Nt), append(Pre, [w(err(E, Nt), P, L), X|Post], Ws1), ir_rc_insert(Ps, Ws1, Ws).   % a for's `;' before what its condition says (1.6.214)
ir_rc_insert([after(E0, pe(P, _, L, _, E, _))|Ps], Ws0, Ws) :- append(Pre, [S|Post], Ws0), S = w(err(E1, _), P, L), E1 == E0, !, ir_rc_pnote(E, Nt), ir_rc_late(Post, L, Now, Late), append(Now, [w(err(E, Nt), P, L)|Late], Post1), append(Pre, [S|Post1], Ws1), ir_rc_insert(Ps, Ws1, Ws).
ir_rc_insert([after(_, Pe)|Ps], Ws0, Ws) :- !, ir_rc_insert([Pe], Ws0, Ws1), ir_rc_insert(Ps, Ws1, Ws).
ir_rc_insert([pe(P, _, L, _, E, _)|Ps], Ws0, Ws) :- ir_rc_pnote(E, Nt), W = w(err(E, Nt), P, L), ( ir_rc_label(E) -> Lb = yes ; Lb = no ),
    ( ( ir_rc_of_read(pe(P, _, L, _, E, _)) -> L0 is L - 1 ; L0 = L ), append(Pre, [X|Post], Ws0), \+ ( X = w(err(_, _), _, L), ir_rc_semi(E) ), \+ ir_rc_named_before(E, L, X), ir_rc_after(X, L0, Lb) -> append(Pre, [W, X|Post], Ws1) ; append(Ws0, [W], Ws1) ), !, ir_rc_insert(Ps, Ws1, Ws).
%% ... a word of a name that stands before the stop of its line is said first (1.6.214, ccl_rc_pre_mark/4)
ir_rc_named_before(error(said(Ws), _), L, w(err(error(not_lowered(X), _), _), _, L)) :- memberchk(pre(Ns), Ws), compound(X), X =.. [F, N|_], memberchk(F, [undeclared_use, undeclared_call, undeclared_fn, undeclared_lib]), memberchk(N, Ns), !.
ir_rc_named_before(error(said(Ws), _), L, w(X, _, L)) :- memberchk(pre(Ns), Ws), compound(X), ( X = undeclared_fn(N) ; X = undeclared_lib(N) ), memberchk(N, Ns), !.
ir_rc_semi_for(error(said(Es), _)) :- memberchk(err(_, _, _, Ps), Es), catch(dr_parts_text(Ps, M), _, fail), memberchk(M, ['expected \';\' in \'for\' statement specifier', 'expected \';\' after do/while statement']).   % (a head's `;', and a do's)
%% an error that leaves clang with no expression at all: a name that nothing declares; every other has a value of its own (RecoveryExpr)
ir_rc_nameless(X) :- compound(X), functor(X, F, _), memberchk(F, [undeclared_use, undeclared_fn]).
%% ... but C++'s call of it, which an argument's namespace may declare: a call to its parser (1.6.214)
ir_rc_corrected(X, L) :- arg(1, X, N), nb_current('$ccl_src_file', F), ( ccl_line_plain(L, F, L1) -> true ; L1 = L ), catch(dr_typo_use(F, L1, N, _, _), _, fail), !.   % ... nor one that clang corrects, `did you mean'
ir_rc_adl_call(X, L) :- ccl_lang(cpp), arg(1, X, N), nb_current('$ccl_src_file', F), catch(dr_tok_file(F, Ts), _, fail), append(_, [tok(id, N, L), tok(p, '(', _)|_], Ts), !.
ir_rc_unused_cmp(W) :- compound(W), ( W = unused_cmp(_, _) -> true ; W = pc(W1, _) -> ir_rc_unused_cmp(W1) ; W = mb(_, W1) -> ir_rc_unused_cmp(W1) ; W = noted(W1, _), ir_rc_unused_cmp(W1) ).
ir_rc_chained(E, after(E0, pe(_, _, _, _, error(said(Ws), _), _))) :- E0 == E, memberchk(err(_, _, _, ['expected expression']), Ws).
%% ... THE FIRST WORD OF WHAT FOLLOWS A `;' THAT IS MISSING, WHICH COMES AFTER THE `;''S (1.6.207; clang's parser says the `;' and goes on with the
%% token after it): `p = (struct P){1, 2} x;' names an `x' that nothing declares, no name of the line before the `;'
ir_rc_semi_next(error(said(Ws), _), L, w(err(error(not_lowered(X), _), _), _, L)) :- memberchk(semi(_, Xs-Ys), Ws), compound(X), X =.. [F, N|_], memberchk(F, [undeclared_use, undeclared_call, undeclared_fn]), \+ memberchk(N, Xs), \+ memberchk(N, Ys), !.
%% ... and a stop of the line that the parse met after a `;' that is missing comes after the `;''s word, past the words that clang says at once
ir_rc_late([], _, [], []).
ir_rc_late([X|Xs], L, Now, Late) :- ( ir_warn_at_once(X), \+ ( X = w(_, _, LX), integer(LX), integer(L), LX > L ) -> Now = [X|Now1], ir_rc_late(Xs, L, Now1, Late) ; Now = [], Late = [X|Xs] ).
%% ... each stop beside the `;' of its line that came before it, in the parse's order, and after such a stop each of its line's beside the one before (1.6.214)
ir_rc_after_semi([], _, []).
ir_rc_after_semi([Pe|Pes], Ss, Out) :- Pe = pe(P, _, L, _, E, _),
    (   ir_rc_semi(E) -> ( member(s(P, L, E0, C), Ss) -> true ; C = no ), ( C == yes -> Out = [after(E0, Pe)|Out1] ; Out = Out1 ), ir_rc_after_semi(Pes, [s(P, L, E, C)|Ss], Out1)
    ;   ir_rc_of_read(Pe), member(s(P, L, E0, _), Ss) -> Out = [after(E0, Pe)|Out1], ir_rc_after_semi(Pes, [s(P, L, E, yes)|Ss], Out1)
    ;   ir_rc_after_semi(Pes, Ss, Out) ).
ir_rc_after(X, _, yes) :- !, \+ ir_warn_at_once(X).
ir_rc_after(w(err(E, _), _, L), L, _) :- ir_rc_semi(E), !, fail.   % the token after a `;' that was put in comes after its word (1.6.204)
ir_rc_after(X, L, _) :- ( X = w(_, _, L1), integer(L1), L1 > L -> true ; \+ ir_warn_at_once(X) ).
%% an error of a warning's group (ir_fail_on/2)
ir_rc_next_line([extern_c(_, Js)|Is], L) :- is_list(Js), !, ( ir_rc_next_line(Js, L) -> true ; ir_rc_next_line(Is, L) ).
ir_rc_next_line([I|Is], L) :- ( compound(I), arg(1, I, L0), integer(L0), L0 > 0, \+ ir_rc_of_header(I) -> L = L0 ; ir_rc_next_line(Is, L) ).
ir_rc_of_header(I) :- ( I = function(_, _, _, N, _, _, _) ; I = declaration(_, _, _, [var(N, _, _)|_]) ), atom(N), catch('$ir_hfile'(N, P), _, fail), atom(P), P \== none, !.
%% those of the program's file whose lines come before the line NL, in their order
ir_rc_flush(NL, IL) :- nb_getval('$ir_pend', Es), partition(ir_rc_before(NL, IL), Es, Now, Later), ( Now == [] -> true ; nb_setval('$ir_pend', Later), forall(member(pe(P, _, L, _, E, _), Now), ( ir_rc_pnote(E, Nt), ir_rc_put(w(err(E, Nt), P, L)) )) ).
ir_rc_pnote(E, N) :- ( nb_getval('$ir_pnotes', Ps), member(n(E0, N0), Ps), E0 == E -> N = N0 ; N = none ).
ir_rc_before(NL, _, pe(_, _, _, _, E, _)) :- ir_rc_file_end(E), !, NL == all.   % the file's end comes after every item (1.6.218)
ir_rc_before(NL, IL, pe(P, Fn, L0, _, E, _)) :- ( NL == all -> true ; ccl_lang(cpp), atom(Fn), Fn \== file, catch('$cpp_inst_at'(Fn, _, _), _, fail) -> fail ;   % ... an instance's error waits for the instance (1.6.214)
          integer(NL), ( P == none -> L = L0 ; catch(dr_top_include_line(P, L), _, fail), integer(L) ), (   % ... a header's at its #include's line
         L < NL -> true ; L =:= NL, IL =:= L, E = error(said(_), _) ) ).   % ... and a stop of the item before the next one of its line
%% ... C's value of a name before the file declares it stands before a call of the name on its line (1.6.218; clang's ImplicitlyDefineFunction): after the call the name is declared, and its value no error
ir_rc_value_first(Ws0, Ws) :- ccl_lang(c), append(A, [V|B], Ws0), V = w(err(error(not_lowered(undeclared_use(N)), _), _), P, L), atom(N), atomic_list_concat(['call to undeclared function \'', N, '\';'], H),
    append(A1, [C|A2], A), C = w(err(error(refusal(M, _), _), _), P1, L1), P1 == P, L1 == L, atom(M), sub_atom(M, 0, _, _, H), !, append(A1, [V, C|A2], A3), append(A3, B, Ws1), ir_rc_value_first(Ws1, Ws).
ir_rc_value_first(Ws, Ws).

%% ---- a function, statement by statement ---------------------------------------------------------------------------------
%% a statement's refusal is noted and the walk goes on after it. The state of the walk is the statement's before it: the
%% scopes, the defers, the loops, and what a refused expression left set
ir_rc_stmt(expr(_, X)) :- nonvar(X), X = '$refused'(K), !, ir_rc_refused_stmt(K).
ir_rc_stmt(expr(L, X)) :- ccl_lang(c), ir_type_lead(X), !, ir_line(L), ir_where(Wh), ir_rc_note(error(not_lowered(type_name_lead), Wh)).   % `T = 5;' of a type T (1.6.196)
%% ... A NAME ALONE THAT CLANG CORRECTS TO A JUMP'S WORD IS THE JUMP (1.6.214; its ParseStatementOrDeclaration reads the statement again): `retunr;' in a function with a result has the word of a return with no value too
ir_rc_stmt(expr(L, id(N))) :- ccl_lang(c), atom(N), \+ catch(ir_lookup(N, _), _, fail), \+ catch(ccl_gdeclared(N, _), _, fail), nb_getval('$ccl_src_file', F), ( ccl_line_plain(L, F, L1) -> true ; L1 = L ), catch(dr_typo_use(F, L1, N, C, _), _, fail), memberchk(C, [return, break, continue]), !,
    nb_setval('$ir_line', L), ir_where(W), ir_rc_note(error(not_lowered(undeclared_use(N)), W)), S =.. [C, L], ir_rc_stmt(S).
%% ... AN OBJECT'S NAME BEFORE ANOTHER NAME IS ITS VALUE AND A STATEMENT WITH NO `;' (1.6.214; clang's isDeclarationStatement): `q y;' over a parameter q was `use of undeclared identifier 'q''; it is `expected ';' after expression', and y is what nothing declares
ir_rc_stmt(expr(L, bin('*', id(N), X))) :- ccl_lang(c), atom(N), B = base([], [typedef(N)]), ir_rc_star_var(X, ptr([], B), V), \+ ir_tname_known(N), \+ catch(ir_lookup(N, _), _, fail), \+ ccl_enum_value(N, _), nb_current('$ccl_src_file', F), ( ccl_line_plain(L, F, L1) -> true ; L1 = L ),
    catch(dr_typo_use(F, L1, N, _, td(_)), _, fail), !, ir_rc_unknown_decl([V], L, none, B, [N]).   % `persn *p;' of a type's name nearly spelled declares p (1.6.214): it was a product, and each use of p an undeclared name
ir_rc_stmt(declaration(L, none, base([], [typedef(N)]), [var(M, T, I)|_])) :- ccl_lang(c), atom(N), \+ T = ptr(_, _), \+ ir_tname_known(N), ( catch(ir_lookup(N, _), _, fail) -> true ; catch(ccl_gdeclared(N, _), _, fail) ), !, nb_setval('$ir_line', L),
    ( ccl_line_plain(L, P, L1) -> true ; nb_getval('$ccl_src_file', P), L1 = L ), ir_where(W), ir_rc_note(error(refusal('expected \';\' after expression', here(P, L1)), W)), ir_rc_stmt(expr(L, id(N))), ( ( I == none ; I = init(_) ) -> E = id(M) ; E = assign('=', id(M), I) ), ir_rc_stmt(expr(L, E)).
ir_rc_stmt(S) :- ( S = declaration(L, Sto, B, Vs) ; S = typedef(L, Vs), Sto = typedef, B = base([], [int]) ), nb_current('$ir_ut_names', Ns0), is_list(Ns0), Ns0 \== [], exclude(ir_rc_ut_named, Ns0, Ns), Ns \== [], ( member(var(_, T, _), Vs) ; T = B ), ir_rc_unknown_in(T, Ns), !, ir_rc_unknown_decl(Vs, L, Sto, B, Ns).
ir_rc_stmt(S) :- ir_rc_snap(Sn), ( catch(ir_stmt_x(S), E, true) -> true ; ir_where(Wh), E = error(not_lowered(stmt(S)), Wh) ),
    ( var(E) -> true ; ir_rc_through(E) -> throw(E) ; ir_rc_restore(Sn), ir_rc_undone(Sn), ir_rc_redo(S, E, Sn) ).
ir_rc_star_var(id(M), T, var(M, T, none)) :- atom(M).
ir_rc_star_var(deref(X), T, V) :- ir_rc_star_var(X, ptr([], T), V).
ir_rc_keys(['$ir_env', '$ir_defers', '$ccl_scope', '$ir_bpath', '$ir_loops', '$ir_tries', '$ir_xroot', '$ir_ca_nest', '$ir_quiet', '$ir_dead', '$ir_unreached', '$ir_unwinding', '$ir_sret_into', '$us_again',
    '$ir_in_addr', '$ir_conv_site', '$ir_call_note', '$ir_init_of', '$ir_lit_inner', '$ir_vol_disc', '$ir_vcall', '$ir_szdiv', '$ir_fmt_unc', '$ir_line', '$ir_rec']).
%% ... '$ir_quiet' has its value kept where nothing set it yet (1.6.214): it stayed `yes' after a file's object that was tried so, and no later object had its words
ir_rc_snap(sn(KVs, M)) :- ( nb_current('$ir_quiet', _) -> true ; nb_setval('$ir_quiet', no) ), ir_rc_keys(Ks), findall(K-V, ( member(K, Ks), nb_current(K, V) ), KVs), ir_warn_mark(M).
ir_rc_restore(sn(KVs, _)) :- memberchk('$ccl_scope'-S0, KVs), length(S0, D), ir_rc_scope_to(D), forall(( member(K-V, KVs), K \== '$ccl_scope' ), nb_setval(K, V)).
%% ... the errors that left their expression whole (ir_fail_on/1), which the walk of a refused statement says again in their places
ir_rc_undone(sn(_, M)) :- ir_rc_get('$ir_warnings', Ws), length(Ws, N), K is N - M, ( K > 0 -> length(New, K), append(New, Old, Ws), exclude(ir_rc_whole_err, New, New1), ( New1 == New -> true ; append(New1, Old, Ws1), nb_setval('$ir_warnings', Ws1) ) ; true ).
ir_rc_whole_err(w(err(error(not_lowered(W), _), _), _, _)) :- compound(W), functor(W, F, _), memberchk(F, [c_int_conversion, ptr_conversion]).
%% the words that were noted from the mark M0 to M1 taken out
ir_rc_unsay(M0, M1) :- ( M1 > M0 -> ir_rc_get('$ir_warnings', Ws), length(Ws, N), K is N - M1, D is M1 - M0, length(New, K), append(New, R, Ws), length(Out, D), append(Out, Old, R), append(New, Old, Ws1), nb_setval('$ir_warnings', Ws1) ; true ).
%% the statement's words dropped, where it is walked again part by part
ir_rc_drop(sn(_, M)) :- ir_rc_get('$ir_warnings', Ws), length(Ws, N), K is N - M, ( K > 0 -> length(New, K), append(New, Old, Ws), nb_setval('$ir_warnings', Old) ; true ).
ir_rc_redo(declaration(L, Sto, B, Vs), _, Sn) :- Vs = [_, _|_], !, ir_rc_drop(Sn), ir_rc_vars(Vs, L, Sto, B).
%% ... A `.' OVER A POINTER IS READ AS THE `->' THAT CLANG SUGGESTS (1.6.214; its fix-it recovery): `s.n.a = nosuch;' over a `struct S *s' has the word of
%% each `.', and the expression's own after it, where the first `.' made the whole of no value
%% ... and a `->' over a record as the `.', whose object clang has made a value (1.6.214): `e = e->nx;' over a `struct entry e' has the member's word, then the assignment's
ir_rc_redo(S, error(not_lowered(W0), _), Sn) :- ( W0 = member_ref_ptr(_) ; ccl_lang(c), W0 = pointer_operand(arrow(record), _) ), ir_rc_head_of(S, X, X1, S1), ( W0 = member_ref_ptr(_) -> true ; ir_rc_members_there(X) ), ir_rc_dots(X, X1, Ts, []), Ts \== [], !, ir_rc_drop(Sn), arg(1, S, L), ir_line(L), ir_where(Wh), forall(member(T, Ts), ( ( T = to_dot(TT) -> W1 = pointer_operand(arrow(record), TT) ; W1 = member_ref_ptr(T) ), ir_rc_note(error(not_lowered(W1), Wh)) )), ir_rc_stmt(S1).
ir_rc_redo(declaration(_, Sto, _, [var(N, T, I)]), E0, _) :- !, ir_rc_bounds(T, Bs), ir_rc_inc_site(initializing, I, T, E0, E), ir_rc_head(E, [Bs, I]), ir_rc_declare(N, T, Sto).
ir_rc_redo(if(L, C, T, F), _, Sn) :- !, ir_rc_drop(Sn),
    ir_rc_part(( ir_line(L), ir_scalar_expr(statement, C), ir_cond(C, _), ir_cond_word(if, L, C), ir_unseq_stmt(if(L, C, T, F)) ), [C]), ( T == empty, F == none -> ir_line(L), ir_kw_warn(empty_body(if), L) ; true ),   % clang says it of a refused condition too (1.6.196)
    ir_stmt(T), ( F == none -> true ; ir_stmt(F) ).
ir_rc_redo(while(L, C, S), _, Sn) :- !, ir_rc_drop(Sn),
    ir_rc_part(( ir_line(L), ir_scalar_expr(statement, C), ir_cond(C, _), ir_cond_word(while, L, C), ir_unseq_stmt(while(L, C, S)) ), [C]), ( S == empty -> ir_loop_empty(while, L) ; true ), ir_rc_body(S, le).
ir_rc_redo(do(L, S, C), _, Sn) :- !, ir_rc_drop(Sn), ir_rc_body(S, le), ir_rc_part(( ir_line(L), ir_scalar_expr(statement, C), ir_do_at(L, ir_cond(C, _)), ir_cond_word(do, L, C), ir_unseq_stmt(do(L, S, C)) ), [C]).
ir_rc_redo(for(L, Init, C, Step, S), _, Sn) :- !, ir_rc_drop(Sn), ir_env_push,
    ( Init == none -> true ; Init = decl(B, [var(_, T, _)|_]), T \= ptr(_, _), ir_rc_size_typo(B, L) -> true ; Init = decl(B, Vs) -> ir_rc_vars(Vs, L, none, B) ; ir_stmt(expr(L, Init)) ),
    ( C == none -> true ; ir_rc_part(( ir_line(L), ir_scalar_expr(statement, C), ir_cond(C, _), ir_cond_word(for, L, C) ), [C]) ),
    ( Step == none -> true ; ir_stmt(expr(L, Step)) ), ( S == empty, \+ ( C \== none, ir_rc_undeclared(C, [_|_]) ) -> ir_loop_empty(for, L) ; true ), ir_rc_body(S, le), ir_env_pop.   % (clang's for over a condition of no value is no statement)
ir_rc_redo(for_each(L, V, R, S), error(X, _), _) :- !, ir_line(L), ir_where(W), ir_rc_head(error(X, W), [R]), ( V = var(N, _, _) -> Ns = [N] ; V = bindings(_, Ns0), is_list(Ns0) -> Ns = Ns0 ; Ns = [] ), ir_env_push, forall(( member(N1, Ns), atom(N1) ), ir_rc_poison(N1, base([], [int]))), ir_rc_body(S, le), ir_env_pop.   % C++'s, over a range that has no type
ir_rc_redo(switch(L, X, S), _, Sn) :- !, ir_rc_drop(Sn), nb_setval('$ir_rc_sw', L), ( S = block(Is) -> true ; Is = [S] ),
    nb_setval('$ir_rc_pt', none), ir_rc_part(( ir_line(L), ( ccl_lang(c), ir_inc_value(X, n(XA, _, _)), ir_rc_try(X, XE), \+ ( nonvar(XE), ir_rc_class(XE, clang, _) ) -> ir_fail(switch_operand(XA)) ; true ), ir_expr(X, _, T0, L0), ir_switch_literal(X), ( ir_vec_ll(L0) -> ir_vec_shown(X, T0, TS) ; TS = T0 ), ir_switch_operand(X, TS, L0), ir_switch_type(T0, PT, _), nb_setval('$ir_rc_pt', PT), nb_setval('$ir_rc_pt0', T0) ), [X]),
    nb_getval('$ir_rc_pt', PT1), ( PT1 \== none, nb_getval('$ir_rc_pt0', T9) -> ir_switch_starts(L, X, T9) ; true ),
    ir_impl_in(Im), ir_env_push, ir_loop_push(le, none), ir_rc_cases(Is), ir_loop_pop, ir_env_pop, ir_impl_out(Im),   % its labels' duplicates at its end, as clang's ActOnFinishSwitchStmt says them (1.6.214)
    ( PT1 \== none -> nb_getval('$ir_rc_pt0', T9), ( ir_rc_labels_bad(Is, PT1) -> ir_rc_overflows(Is, T9) ; true ), ir_rc_case_dups(Is, PT1), ( ir_rc_labels_bad(Is, PT1) -> true ; ck_case_flat(Is, Fl9), ( catch(ir_switch_ends(L, X, T9, Fl9), _, fail) -> true ; true ) ), ( ir_rc_cases_fold(Is) -> ir_rc_part(ir_case_ranges(Is, PT1), []) ; true ) ; true ).
ir_rc_redo(expr(_, X), E, _) :- !, ir_rc_head(E, [X]).
ir_rc_redo(return(_, X), E0, _) :- !, ( nb_current('$ir_ret', RT), compound(RT) -> ir_rc_inc_site(returning, X, RT, E0, E) ; RT = none, E = E0 ), ir_rc_head(E, [X]),
    ( E == E0, ccl_lang(c), RT \== none, ccl_void_typed(RT), \+ ( nb_current('$ir_ret_inc', RI), RI \== none ), ir_inc_value(X, _), nb_getval('$ir_fn', Fn) -> ir_where(Wh), ir_rc_note(error(not_lowered(ret_value(Fn)), Wh)) ; true ).
ir_rc_redo(igoto(_, X), E, _) :- !, ir_rc_head(E, [X]), ( ccl_lang(c), E \= error(not_lowered(igoto_nolabels), _), nb_getval('$ir_addr_labels', []) -> ir_where(Wh), ir_rc_note(error(not_lowered(igoto_nolabels), Wh)) ; true ).
ir_rc_redo(_, E, _) :- ir_rc_note(E).
%% a statement's own expression, and the statement over another
ir_rc_head_of(expr(L, X), X, Y, expr(L, Y)).
ir_rc_head_of(return(L, X), X, Y, return(L, Y)).
ir_rc_head_of(declaration(L, S, B, [var(N, T, X)]), X, Y, declaration(L, S, B, [var(N, T, Y)])).
ir_rc_head_of(if(L, X, T, F), X, Y, if(L, Y, T, F)).
ir_rc_head_of(while(L, X, S), X, Y, while(L, Y, S)).
ir_rc_head_of(do(L, S, X), X, Y, do(L, S, Y)).
ir_rc_head_of(switch(L, X, S), X, Y, switch(L, Y, S)).
%% ... each member that the expression names is one of its record's: beside one that is not, the walk's order stands
ir_rc_members_there(X) :- \+ ( ck_sub_term(Y, X), compound(Y), ( Y = member(B, M) ; Y = arrow(B, M) ), catch(( ccl_type_of(B, T), T \== unknown, ccl_resolve_type(T, R), ( R = ptr(_, E0) -> ccl_resolve_type(E0, E) ; E = R ), ir_record_type(E) ), _, fail), \+ ir_has_member(E, M) ).
ir_rc_dots(X, X, Ts, Ts) :- ( \+ compound(X) ; functor(X, stmt_expr, _) ), !.
ir_rc_dots(member(B, M), X1, Ts0, Ts) :- !, ir_rc_dots(B, B1, Ts0, Ts1), ( catch(( ccl_type_of(B1, T), ccl_resolve_type(T, ptr(_, E)), ccl_resolve_type(E, R), ir_record_type(R), ir_type_aka(T, TT) ), _, fail) -> Ts1 = [TT|Ts], X1 = arrow(B1, M) ; Ts1 = Ts, X1 = member(B1, M) ).
ir_rc_dots(arrow(B, M), X1, Ts0, Ts) :- ccl_lang(c), !, ir_rc_dots(B, B1, Ts0, Ts1),
    ( catch(( ccl_type_of(B1, T), T \== unknown, ccl_resolve_type(T, R), ir_record_type(R), ir_has_member(R, M), ir_src_aka(B1, T, TT) ), _, fail) -> Ts1 = [to_dot(TT)|Ts], X1 = member(stmt_expr(block([expr(0, B1)])), M) ; Ts1 = Ts, X1 = arrow(B1, M) ).
ir_rc_dots(X, X1, Ts0, Ts) :- X =.. [F|As], ir_rc_dots_all(As, Bs, Ts0, Ts), X1 =.. [F|Bs].
ir_rc_dots_all([], [], Ts, Ts).
ir_rc_dots_all([A|As], [B|Bs], Ts0, Ts) :- ir_rc_dots(A, B, Ts0, Ts1), ir_rc_dots_all(As, Bs, Ts1, Ts).
ir_rc_bounds(arr(B, T), init([item([], B)|Bs])) :- !, ir_rc_bounds(T, init(Bs)).
ir_rc_bounds(_, init([])).
%% the switch's own warnings at its end, as its plain walk says them: the values that its type does not hold stand before a value twice, and a switch of which a label was refused or stands twice has no other (1.6.300; clang's CaseListIsErroneous)
ir_rc_overflows(Is0, T0) :- ( ccl_lang(c), ck_case_flat(Is0, Is), ir_case_all(Is, Cs, _), reverse(Cs, RCs) -> forall(member(c(CL, V, V), RCs), ir_switch_overflow(Is, T0, CL, V)) ; true ).
ir_rc_labels_bad(Is0, PT) :- ck_case_flat(Is0, Is), ir_case_list(Is, Ps), ( member(_-E, Ps), \+ ir_case_wide(E), \+ catch(ir_const_int(E, _), _, fail) -> true ; ir_case_srcs(Ps, Es), catch(ir_case_named(Es, PT, Cs), _, fail), ir_case_dup(Cs, _, _, _) ), !.
%% each value that two cases have, by its value, as clang sorts them
ir_rc_case_dups(Is0, PT) :- ck_case_flat(Is0, Is), ir_case_list(Is, Ps0), findall(L-E, ( member(L-E, Ps0), catch(ir_const_int(E, V), _, fail), ir_switch_num(V) ), Ps), ir_case_srcs(Ps, Es), ir_rc_default_twice(Is0),
    ( catch(ir_case_named(Es, PT, Cs), _, fail) -> true ; Cs = [] ),
    findall(V-L-L0-W, ( append(Pre, [L-C-V|_], Cs), reverse(Pre, Rs), memberchk(L0-P-V, Rs), ir_case_words(P, C, V, W) ), Ds0), keysort(Ds0, Ds1), findall(V-(L-L0-W), member(V-L-L0-W, Ds1), Ds2), keysort(Ds2, Ds),
    forall(member(_-(L-L0-W), Ds), ( ir_line(L), ir_where(Wh), nb_setval('$ir_fail_note', case(L0)), ir_rc_note(error(not_lowered(W), Wh)) )).
%% ... a second default's word before them, that alone of the errors that wait (1.6.214): a flush of all put those of the function's earlier lines after its labels' own
ir_rc_default_twice(Is) :- findall(L, ck_switch_default(block(Is), L), [L1, _|_]), nb_getval('$ir_pend', Es), select(pe(P, _, L1, _, E, _), Es, Es1), E = error(ownership(multi_default, _, _), _), !, nb_setval('$ir_pend', Es1), ir_rc_pnote(E, Nt), ir_rc_put(w(err(E, Nt), P, L1)).
ir_rc_default_twice(_).
ir_rc_vars([], _, _, _).
ir_rc_vars([V|Vs], L, Sto, B) :- ir_stmt(declaration(L, Sto, B, [V])), ir_rc_vars(Vs, L, Sto, base([], [int])).
ir_rc_body(S, LE) :- ir_loop_push(LE, lc), ir_stmt(S), ir_loop_pop.
ir_rc_cases([]).
ir_rc_cases([case(L, X, S)|Is]) :- !, ( integer(L) -> ir_rc_case_flush(L) ; true ), ( X = gnu_range(A, B) -> Xs = [A, B] ; Xs = [X] ), forall(member(Y, Xs), ir_rc_part(( ir_line(L), ir_rc_case_label(Y) ), [Y])), ir_rc_cases([S|Is]).   % each end of a range (1.6.214)
ir_rc_cases([default(_, S)|Is]) :- !, ir_rc_cases([S|Is]).
ir_rc_cases([S|Is]) :- ir_stmt(S), ir_rc_cases(Is).
%% ... the errors that wait for the switch's own lines before the label's; one of an earlier line waits still, for the words that stand after it are said
ir_rc_case_flush(L) :- nb_getval('$ir_pend', Es), ( nb_current('$ir_rc_sw', SL), integer(SL) -> true ; SL = 0 ), partition(ir_rc_pend_early(SL), Es, Es0, Es1), nb_setval('$ir_pend', Es1), ir_rc_flush(L, L), nb_getval('$ir_pend', Es2), append(Es0, Es2, Es3), nb_setval('$ir_pend', Es3).
ir_rc_pend_early(SL, pe(_, _, L, _, _, _)) :- integer(L), L < SL.
ir_rc_cases_fold(Is) :- ir_case_range_list(Is, Rs), \+ ( member(_-A-B, Rs), member(X, [A, B]), \+ ir_case_wide(X), \+ catch(ir_const_int(X, _), _, fail) ).
ir_rc_case_label(X) :- ( ir_case_wide(X) ; catch(ir_const_int(X, _), _, fail) ), !.
ir_rc_case_label(X) :- ( nb_current('$ir_rc_pt', PT) -> true ; PT = none ), ir_case_nonconst(X, PT, W0), ( W0 = undeclared_call(_) -> W = case_nonconst ; W = W0 ), ir_fail(W).   % clang's words of a value that is no constant, `not lowered yet: case(id(n))' here (1.6.196)
%% a part of a statement that is lowered again: its error noted, the walk's state its own again
ir_rc_part(G, Xs) :- ir_rc_snap(Sn), ( catch(G, E, true) -> true ; E = none ), ( var(E) -> true ; E == none -> ir_rc_restore(Sn) ; ir_rc_through(E) -> throw(E) ; ir_rc_restore(Sn), ir_rc_undone(Sn), ir_rc_head(E, Xs) ).
%% A BLOCK'S DECLARATION THAT NAMES AN UNKNOWN TYPE: one that a storage class, a qualifier or a record leads is a declaration to
%% clang, its names invalid; `foo_t x;' is an expression, whose names are undeclared each -- `foo_t *y = z' the product of the
%% two --, and no name is declared by it
%% ... BUT WHERE CLANG CORRECTS THE TYPE'S NAME, `uint_d x = 1;' over `typedef unsigned uint_t;' (1.6.196; its ClassifyName takes the
%% correction for the type), it is a declaration of the corrected type, whose initializer and names are walked as any other's
ir_rc_unknown_decl([var(M, T, none)], L, none, base([], [typedef(N)]), Ns) :- ccl_lang(c), memberchk(N, Ns), T = base(_, _), nb_current('$ccl_src_file', F), ( ccl_line_plain(L, F, L1) -> true ; L1 = L ), catch(dr_typo_use(F, L1, N, C, _), _, fail), ( C == return -> S = return(L, id(M)) ; C == goto, S = goto(L, M) ), !,   % ... or a keyword's (1.6.214)
    nb_setval('$ir_line', L), ir_where(W), ir_rc_note(error(not_lowered(undeclared_use(N)), W)), ir_rc_stmt(S).
%% ... AND `size_t n = 1;' WITH NO HEADER, which clang corrects to `sizeof' (1.6.218), is `sizeof n = 1;', whose n is undeclared too and whose value is assigned nothing; a for's
%% first part ends at the word (ir_rc_redo/3)
ir_rc_unknown_decl(Vs, L, none, B, _) :- ir_rc_size_typo(B, L), !,
    forall(( member(var(M, _, I), Vs), atom(M) ), ( X = id(M), ( compound(I) -> E = assign('=', X, I) ; E = X ), ir_rc_stmt(expr(L, E)) )).
ir_rc_unknown_decl(Vs, L, Sto, B, Ns) :- ccl_lang(c), Sto == none, B = base([], [typedef(N)]), memberchk(N, Ns), nb_getval('$ir_apoison', Ap), \+ memberchk(N, Ap), nb_current('$ccl_src_file', F), ( ccl_line_plain(L, F, L1) -> true ; L1 = L ),
    catch(dr_typo_use(F, L1, N, C, td(_)), _, fail), !, nb_setval('$ir_line', L), ir_where(W), ir_rc_note(error(not_lowered(undeclared_use(N)), W)), ir_rc_retyped(Vs, N, C, Vs1), ir_rc_stmt(declaration(L, none, base([], [typedef(C)]), Vs1)).
ir_rc_unknown_decl(Vs, L, Sto, B, Ns) :- Sto == none, B = base([], [typedef(N)]), memberchk(N, Ns), nb_getval('$ir_apoison', Ap), \+ memberchk(N, Ap), !, nb_setval('$ir_line', L), ir_where(W),
    ir_rc_note(error(not_lowered(undeclared_use(N)), W)),
    ( Vs = [var(_, T, _)|_], T = ptr(_, _) -> forall(( member(V, Vs), ir_rc_decl_name(V, X) ), ir_rc_note(error(not_lowered(undeclared_use(X)), W))) ; true ).
ir_rc_unknown_decl(Vs, L, Sto, B, Ns) :- nb_setval('$ir_line', L), nb_setval('$ir_rx', []),
    forall(member(var(N, T, I), Vs), ( ( Sto \== typedef, compound(I) -> ir_rc_part(( ir_expr(I, _, _, _), fail ; true ), [I]) ; true ), ( Sto == typedef -> ( ir_rc_unknown_in(T, Ns) -> T1 = base([], [int]) ; T1 = T ), ccl_block_typedefs([var(N, T1, none)]) ; ir_rc_unknown_out(T, Ns) -> ir_rc_poison(N, T) ; ir_rc_declare(N, T, Sto) ) )),
    ( B = base(_, _) -> true ; true ).
ir_rc_size_typo(base([], [typedef(N)]), L) :- ccl_lang(c), nb_current('$ir_ut_names', Ns), is_list(Ns), memberchk(N, Ns), nb_current('$ccl_src_file', F), ( ccl_line_plain(L, F, L1) -> true ; L1 = L ), catch(dr_typo_use(F, L1, N, C, _), _, fail), C == sizeof,
    nb_setval('$ir_line', L), ir_where(W), ir_rc_note(error(not_lowered(undeclared_use(N)), W)).
ir_rc_retyped(T, N, C, T1) :- ( var(T) -> T1 = T ; T == typedef(N) -> T1 = typedef(C) ; compound(T) -> T =.. [G|As], ir_rc_retyped_all(As, N, C, Bs), T1 =.. [G|Bs] ; T1 = T ).
ir_rc_retyped_all([], _, _, []).
ir_rc_retyped_all([A|As], N, C, [B|Bs]) :- ir_rc_retyped(A, N, C, B), ir_rc_retyped_all(As, N, C, Bs).
ir_rc_decl_name(var(N, _, _), N) :- atom(N), \+ catch(ir_lookup(N, _), _, fail), \+ ccl_enum_value(N, _).
ir_rc_decl_name(var(_, _, I), N) :- compound(I), ir_rc_undeclared(I, Ns), member(N, Ns).
%% A DECLARATION WHOSE INITIALIZER IS REFUSED DECLARES ITS NAME WITH ITS TYPE, and one whose type is refused is an invalid
%% declaration to clang, whose name's uses say nothing (`poison')
ir_rc_declare(N, T, Sto) :- atom(N), !, ir_rc_snap(Sn), nb_setval('$ir_quiet', yes), nb_setval('$ir_rec', no),
    ( catch(( Sto \== extern, ir_stmt_x(declaration(0, none, base([], [int]), [var(N, T, none)])) ), _, fail) -> ir_rc_restore_but(['$ir_env', '$ccl_scope', '$ir_defers'], Sn) ; ir_rc_restore(Sn), ir_rc_poison(N, T) ).
ir_rc_declare(_, _, _).
ir_rc_restore_but(Bs, sn(KVs, _)) :- forall(( member(K-V, KVs), \+ memberchk(K, Bs) ), nb_setval(K, V)).
ir_rc_poison(N, T) :- ( catch(ccl_resolve_type(T, R), _, fail), \+ ( R = base(_, [X]), compound(X) ), \+ R = arr(_, _) -> T1 = T ; T1 = base([], [int]) ),
    ccl_fr_add('$ir_env', N-loc(poison, T1)), ccl_declare(N, T1).
ir_rc_poisoned(N) :- nb_getval('$ir_apoison', Ps), Ps \== [], memberchk(N, Ps), !.   % a name that the read left out with its declaration (ccl_rc_names/1)
ir_rc_poisoned(N) :- ccl_lang(c), catch(ccl_type_of(id(N), T), _, fail), ck_sub_term(X, T), X == '$rc_bad', !.   % an array of a refused element (1.6.214, ccl_rows_open/3)
ir_rc_poisoned(N) :- catch(ir_lookup(N, loc(A, _)), _, fail), !, ( A == poison -> true ; atom(A), sub_atom(A, 0, 1, _, '@'), nb_getval('$ir_gpoison', Ps), memberchk(N, Ps) ).
ir_rc_poisoned(N) :- nb_getval('$ir_gpoison', Ps), memberchk(N, Ps), !.
ir_rc_poisoned(N) :- ir_rc_inst_lost(N).
%% ... A TYPE MACRO'S INSTANCE, OR A FUNCTION OF ONE, THAT THE READ LEFT OUT WITH A REFUSED ITEM (1.6.218): the program did not write the name. `const char *p = c_str(a + "z");' over
%% two strings said `call to undeclared function 'basic_string_char_of_ptr_const_char'' after its own error. One that the type macro has not, `nofn', is the program's fault, said
ir_rc_inst_lost(N) :- ir_rc_on, atom(N), nb_current('$ccl_instances', Is), Is = [_|_], ( nb_current('$ir_errs', yes) ; nb_current('$ccl_soft', [_|_]) ; nb_current('$ir_pend', [_|_]) ), !,   % (only after an error that was said: `len(m)' over a map with no len was built, broken, with no word)
    \+ memberchk(nofn(N), Is), member(inst(_, _, T, _), Is), ccl_inst_type_name(T, TN),
    ( N == TN -> true ; atom_concat(TN, '_', P), sub_atom(N, 0, _, _, P) ), \+ catch(ir_lookup(N, _), _, fail), \+ catch(ccl_gdeclared(N, _), _, fail), !.

%% ---- an expression's errors -----------------------------------------------------------------------------------------------
%% THE ERRORS OF A STATEMENT'S EXPRESSIONS Xs, whose lowering threw E: each operand is asked on its own, from the leaves up, and one
%% that is refused leaves the expression over it silent, as clang's RecoveryExpr does. Where no part of the expressions is
%% refused, E is the statement's own -- a conversion at its site --, and it is silent where the expressions name an invalid
%% declaration. The walk gives the errors that an expression has wherever it stands, by the kind of the error (ir_rc_own/1)
ir_rc_head(E, Xs) :- ir_rc_head_(E, Xs), nb_setval('$ir_rc_named', none).   % (the uses of a name are counted in one statement's words alone)
ir_rc_head_(E00, Xs) :- ( Xs = [Xv], ir_rc_inc(cast(base([], [void]), Xv), E00, E0x), E0x \== E00 -> E = E0x ; Xs = [Xv], E00 = error(not_lowered(W00), Wh0), ccl_lang(c), W00 =.. [Kw, _], memberchk(Kw, [scalar_statement, switch_operand]), \+ ccl_string_item(Xv), catch(ir_rc_src(Xv, Tx), _, fail) -> Wx =.. [Kw, Tx], E = error(not_lowered(Wx), Wh0) ; E = E00 ), ir_rc_the_note(E, Nt0), ir_rc_impl_mark, nb_setval('$ir_rc_mended', []), nb_setval('$ir_rx', []), nb_setval('$ir_rx_poison', no), nb_setval('$ir_rx_halt', no), E = error(X, W0), ir_rc_rx_from(W0, W), ir_rc_rxs(Xs, Q), nb_setval('$ir_rx_sl', none), nb_setval('$ir_rx_halt', no), nb_getval('$ir_rx', Rs0), reverse(Rs0, Rs),
    findall(R1, ( member(R1, Rs), R1 \= whole(_) ), Re),
    (   Re == [] -> ( nb_getval('$ir_rx_poison', yes) -> forall(member(R, Rs), ir_rc_say(R, W)) ; Q == bad, X = not_lowered(X1), ir_rc_own(X1), \+ ir_rc_class(E, clang, _) -> true ; nb_setval('$ir_arg_note', none), nb_setval('$ir_fail_note', Nt0), ir_rc_note(E) )
    ;   ( member(e(_, _), Rs) ; member(kept(_), Rs) ) -> forall(member(R, Rs), ir_rc_say(R, W)), ( Q == ok, ccl_lang(c), \+ member(kept(_), Rs), \+ ir_rc_said_so(X, Rs) -> nb_setval('$ir_arg_note', none), nb_setval('$ir_fail_note', Nt0), ir_rc_note(E) ; true )   % (1.6.214, ir_rc_mend/3)
    ;   forall(member(R, Rs), ir_rc_say(R, W)), ir_rc_note(E) ).
%% ... each at its own part's line where the statement has several (1.6.270, ccl_sub_note/3): the first error's line tells the statement's ('$ir_xfrom')
ir_rc_rx_from(W0, W) :- ( W0 = where(F, line(L)), nb_current('$ir_xfrom', f(L, SL)) -> W = where(F, line(SL)) ; W = W0, ( W0 = where(_, line(SL)) -> true ; SL = none ) ), nb_setval('$ir_rx_sl', SL), nb_setval('$ir_rx_lines', []), nb_setval('$ir_rc_named', []), nb_setval('$ir_xfrom', none), ( integer(SL), SL > 0 -> nb_setval('$ir_line', SL) ; true ).
ir_rc_rx_at(X, W, W1) :- ( W = where(F, line(_)), nb_current('$ir_rx_lines', Ls0), Ls0 \== [], append(Ls1, [Y-L|Ls2], Ls0), Y == X, \+ ( member(Z-_, Ls2), Z == X ) -> append(Ls1, Ls2, Ls), nb_setval('$ir_rx_lines', Ls), W1 = where(F, line(L)) ; W1 = W ).
ir_rc_say(e(X, Nt), W0) :- ir_rc_rx_at(X, W0, W), nb_setval('$ir_arg_note', none), nb_setval('$ir_fail_note', Nt), ir_rc_note(error(not_lowered(X), W)).
ir_rc_say(word(X), where(_, line(L))) :- ir_rc_put(w(X, none, L)).
ir_rc_say(implicit(F), Wh) :- nb_getval('$ir_rc_impl', Is), \+ memberchk(F, Is), !, nb_setval('$ir_rc_impl', [F|Is]), forall(( member(K, ['$ir_implicit_fns', '$ir_implicit_lib']), nb_current(K, Fs), memberchk(F, Fs) ), ( exclude(==(F), Fs, Fs1), nb_setval(K, Fs1) )),   % a try's lowering noted it, and said nothing (1.6.214)
    ( Wh = where(_, line(L)), integer(L), L > 0 -> nb_getval('$ir_line', L0), nb_setval('$ir_line', L), ir_implicit_note(F), nb_setval('$ir_line', L0) ; ir_implicit_note(F) ).
ir_rc_say(implicit(_), _).
ir_rc_say(kept(K), _) :- ir_rc_refused_stmt(K).
%% ... THE WORDS OF AN OPERAND THAT IS WHOLE, AFTER ONE THAT IS NOT (1.6.214): `nope + (p > 1)' said the pointer's comparison nothing, and `ex(nope, p = c)' not the qualifier that it drops; the
%% lowering ends at the first error, and what stands before it had its words. The greatest whole operands alone, each once
ir_rc_say(whole(X), where(_, line(L))) :- nb_getval('$ir_line', L0), nb_setval('$ir_line', L), catch(ir_dry(X, Ws, _), _, Ws = []), nb_setval('$ir_line', L0), forall(( member(W, Ws), ir_other_word(W, _), \+ ir_uneval_truth(X, W) ), ir_rc_put(w(W, none, L))).   % none of a full expression's, which an expression with an error has not
ir_rc_impl_mark :- findall(F, ( member(K, ['$ir_implicit_fns', '$ir_implicit_lib']), nb_current(K, Fs), member(F, Fs) ), Is), nb_setval('$ir_rc_impl', Is).
%% ... the parts of a statement that the desugaring refused, each asked for its errors
ir_rc_parts([]).
ir_rc_parts([X|Xs]) :- ( X = '$poison'(Ns) -> forall(member(N, Ns), ir_rc_poison(N, base([], [int]))) ; X = '$over'(Ks, R) -> nb_getval('$ir_rx', Rs0), ir_rc_parts(Ks), nb_getval('$ir_rx', Rs1), ( Rs1 == Rs0, R = '$refused'(K) -> ir_rc_add(kept(K)) ; true ) ; ir_rc_rx(X, _) ), ir_rc_parts(Xs).
ir_rc_add(X) :- ( nb_current('$ir_rx_halt', yes) -> true ; ( X = e(W, _), nb_current('$ir_rx_sl', SL), integer(SL) -> ( nb_current('$ir_xfrom', f(L, SL)) -> true ; L = SL ), nb_setval('$ir_xfrom', none), nb_getval('$ir_rx_lines', Ls), nb_setval('$ir_rx_lines', [W-L|Ls]) ; true ), nb_getval('$ir_rx', Rs), nb_setval('$ir_rx', [X|Rs]) ).
ir_rc_args([], ok).
ir_rc_args([A|As], Q) :- ( nb_current('$ir_rx_halt', H) -> true ; H = no ), ir_rc_rxs([A], Q1), nb_setval('$ir_rx_halt', H), ir_rc_args(As, Q2), ( Q1 == ok, Q2 == ok -> Q = ok ; Q = bad ).
ir_rc_rxs([], ok).
ir_rc_rxs([X|Xs], Q) :- ( ccl_lang(c), compound(X), ir_rc_rx_seen -> nb_getval('$ir_rx', S0), ir_rc_rx(X, Q1), ( Q1 == ok, ir_dry_asked(X) -> nb_getval('$ir_rx', S1), append(P0, S0, S1), !, findall(E, ( member(E, P0), E \= whole(_) ), P1), append([whole(X)|P1], S0, S2), nb_setval('$ir_rx', S2) ; true ) ; ir_rc_rx(X, Q1) ), ir_rc_rxs(Xs, Q2), ( Q1 == ok, Q2 == ok -> Q = ok ; Q = bad ).
ir_rc_rx_seen :- ( nb_getval('$ir_rx_poison', yes) -> true ; nb_getval('$ir_rx', Rs), member(R, Rs), ( R = e(_, _) ; R = kept(_) ) ), !.
ir_rc_rx(X, ok) :- \+ compound(X), !.
ir_rc_rx(X, bad) :- nb_current('$ir_rc_dbad', Bs), member(B, Bs), B == X, !, nb_setval('$ir_rx_poison', yes).   % a default argument whose error is said where it stands (1.6.214)
ir_rc_rx('$parts'(Ks), bad) :- !, ir_rc_parts(Ks), nb_setval('$ir_rx_poison', yes).   % (1.6.214, cpp_rc_split/4)
ir_rc_rx('$refused'(K), Q) :- !, ( cpp_rc_kept(K, silent, _, _) -> nb_setval('$ir_rx_poison', yes), Q = bad ; Q = ok ).
ir_rc_rx(stmt_expr(block(Is)), Q) :- ccl_lang(c), last(Is, expr(_, X)), \+ \+ ( ck_sub_term(Y, X), compound(Y), catch(ir_inc_node(Y, _), _, fail) ), !, ir_rc_rx(X, Q).   % a statement expression's value over a record declared only (1.6.214)
ir_rc_rx(id(N), Q) :- atom(N), !, ( ir_rc_poisoned(N) -> nb_setval('$ir_rx_poison', yes), Q = bad ; ir_rc_try(id(N), E), nonvar(E), E = error(not_lowered(W), _), memberchk(W, [undeclared_use(_), undeclared_call(_), type_name_value(_), with_notes(type_no_value(_), _)]) -> ( memberchk(W, [type_name_value(_), with_notes(_, _)]) -> ir_rc_add(e(W, none)) ; ir_rc_add(e(undeclared_use(N), none)) ), Q = bad ; Q = ok ).
ir_rc_rx(X, Q) :- X = call(id(F), As), atom(F), !, ( ir_rc_poisoned(F) -> nb_setval('$ir_rx_poison', yes), Q0 = bad ; ir_type_called(F) -> ir_rc_add(e(type_name_value(F), none)), Q0 = bad ; Q0 = ok ), ( catch(ir_implicit_kind(F, _), _, fail) -> ir_rc_add(implicit(F)) ; true ),
    ir_rc_args(As, Q1), ir_rc_over(X, Q0, Q1, Q).
%% ... A NAME THAT NOTHING DECLARES IN A CAST'S, sizeof's OR _Alignof's PARENTHESES (1.6.214): an undeclared identifier to clang's parser, whose `*' finds no expression; after the cast's it goes on past the statement's
%% `;', the list's `}' or the argument's `,': `(Q *)n + zz' said zz's error alone, and `(Q)yy' yy's
ir_rc_rx(X, bad) :- ( X = cast(T, _) ; X = sizeof_type(T) ; X = alignof_type(T) ), ccl_lang(c), ir_undeclared_tname(T, W), !, ir_rc_add(e(W, none)), ( functor(X, cast, _) -> nb_setval('$ir_rx_halt', yes) ; true ).
ir_rc_rx(X, Q) :- ( X = member(B, M) ; X = arrow(B, M) ), atom(M), nb_getval('$ir_mpoison', Ms), ( memberchk(M, Ms) -> true ; ccl_lang(cpp), nb_current('$cpp_rc_badmem', Bs), memberchk(_-M, Bs) ), !, ir_rc_rx(B, _), nb_setval('$ir_rx_poison', yes), Q = bad.
%% ... a store into `->' over a record in C says after its member's error that it is not assignable, where the value is refused by nothing (clang's
%% RecoveryExpr is no lvalue)
ir_rc_rx(X, bad) :- ir_rc_arrow_store(X, A, R), !, ir_rc_rx(A, _), ( R == none -> Q = ok ; ir_rc_rx(R, Q) ), ( Q == ok -> ir_rc_add(e(not_assignable, none)) ; true ).
ir_rc_rx(X, Q) :- ir_rc_kids(X, Ks, How), !, ( How == list -> ( nb_current('$ir_rx_halt', H) -> true ; H = no ), ir_rc_rxs(Ks, Q), nb_setval('$ir_rx_halt', H) ; ir_rc_rxs(Ks, Q1), ir_rc_over(X, ok, Q1, Q) ).
ir_rc_rx(X, Q) :- functor(X, K, _), memberchk(K, [sizeof_type, alignof_type, offsetof]), !, ir_rc_over(X, ok, ok, Q).
ir_rc_rx(_, ok).
ir_rc_arrow_store(X, arrow(B, M), R) :- \+ ccl_lang(cpp), ( X = assign(_, arrow(B, M), R) -> true ; functor(X, K, 1), memberchk(K, [preinc, predec, postinc, postdec]), arg(1, X, arrow(B, M)), R = none ),
    ir_rc_try(arrow(B, M), E), nonvar(E), E = error(not_lowered(pointer_operand(arrow(record), _)), _), \+ ir_rc_poisoned_in(B), ir_rc_try(B, EB), var(EB).
ir_rc_poisoned_in(B) :- ck_sub_term(Y, B), nonvar(Y), ( Y = id(N), atom(N), ir_rc_poisoned(N) ; ( Y = arrow(_, M) ; Y = member(_, M) ), atom(M), nb_getval('$ir_mpoison', Ms), memberchk(M, Ms) ), !.
%% an expression over its operands: silent where one is refused, else its own error where its lowering throws one of its own
ir_rc_over(_, Q0, Q1, bad) :- ( Q0 == bad ; Q1 == bad ), !.
ir_rc_over(X, _, _, ok) :- ck_sub_term(Y, X), compound(Y), Y = stmt_expr(_), !.
ir_rc_over(X, _, _, Q) :- ir_rc_try(X, E0), ( nonvar(E0), E0 = error(not_lowered(struct(_)), Wh), ( X = member(B, _), catch(ccl_type_of(B, T), _, fail) ; X = arrow(B, _), catch(( ccl_type_of(B, T0), ccl_resolve_type(T0, ptr(_, T)) ), _, fail) ), ir_incomplete_type(T, Tx0) -> ( catch(ir_type_aka(T, Tx), _, fail) -> true ; Tx = Tx0 ), E = error(not_lowered(incomplete_member(Tx)), Wh) ; ir_rc_inc(X, E0, E) ), ( var(E) -> Q = ok ; \+ ir_rc_class(E, clang, _), ir_inc_value(X, _) -> Q = ok
    ; ccl_lang(c), E = error(not_lowered(W), _), ir_rc_mended(X, Xm), ir_rc_mend(Xm, W, X1) -> ir_rc_the_note(E, Nt), ir_rc_texts(X, W, Wx), ir_rc_add(e(Wx, Nt)), ir_rc_abs(X, W), nb_getval('$ir_rc_mended', Md), nb_setval('$ir_rc_mended', [X-X1|Md]), ir_rc_over(X, ok, ok, Q)   % ... and what stands after it and around it has its words (1.6.214)
    ; E = error(not_lowered(W), _), ir_rc_own(W), ir_rc_class(E, clang, _) -> ir_rc_the_note(E, Nt), ir_rc_texts(X, W, Wx), ir_rc_operands_first(X, W), ir_rc_add(e(Wx, Nt)), ir_rc_abs(X, W), Q = bad ; Q = bad ).
%% ... AN ERROR THAT CLANG MAKES OF A WARNING'S GROUP LEAVES THE CALL AND THE ASSIGNMENT THEIR VALUE IN A STATEMENT THAT ANOTHER ERROR REFUSES (1.6.214; ir_fail_on/2 in one that none does): `g("a", 80, st)'
%% has both arguments' errors and `e = rd(3)' the argument's and the assignment's. The walk asks the expression again with a fit value in the argument's place; an error that
%% is no such one ends its call, as clang's does
ir_rc_mend(call(F, As), W, call(F, As1)) :- ir_rc_group_err(W), ir_rc_passing(W), nb_current('$ir_arg_note', A), ( A = a(_, _, I, _) ; A = lib(_, I) ), integer(I),
    catch(( ccl_type_of(F, T0), ccl_resolve_type(T0, T1), ( T1 = ptr(_, T2) -> ccl_resolve_type(T2, T3) ; T3 = T1 ), T3 = fn(_, Ps, _) ), _, fail), nth0(I, Ps, P), arg(1, P, PT), length(Pre, I), append(Pre, [_|Post], As), append(Pre, [cast(PT, int(0))|Post], As1).
ir_rc_mend(assign(_, L, _), W, L) :- ir_rc_group_err(W), W =.. [_|Ws], memberchk(assigning, Ws).
ir_rc_group_err(W) :- compound(W), functor(W, F, _), memberchk(F, [c_int_conversion, ptr_conversion]).
%% ... the statement's own error said already by the walk (1.6.214): a compound assignment's, `s += p' over an int and a pointer, which the lowering throws and the walk mends
ir_rc_said_so(not_lowered(W), Rs) :- ir_rc_group_err(W), functor(W, F, N), member(e(W1, _), Rs), compound(W1), functor(W1, F, N), member(S, [assigning, passing, returning, initializing]), arg(_, W, S0), S0 == S, arg(_, W1, S1), S1 == S, !.
ir_rc_mended(X, Y) :- ( nb_current('$ir_rc_mended', Md), is_list(Md), Md \== [], compound(X) -> ir_rc_mended(X, Md, Y) ; Y = X ).
ir_rc_mended(X, Md, Y) :- ( \+ compound(X) -> Y = X ; member(X0-X1, Md), X0 == X -> Y = X1 ; X =.. [F|As], findall(B, ( member(A, As), ir_rc_mended(A, Md, B) ), Bs), Y =.. [F|Bs] ).
%% ... the words of the operands that the lowering of such a form asks not before it refuses it (1.6.214): `a & b == 0 || a = b' has the precedence's word, then the assignment's error
ir_rc_operands_first(X, W) :- ( ccl_lang(c), ( memberchk(W, [not_assignable, lvalue_cast]) -> true ; W = address_of_rvalue(_) ), \+ ir_rc_rx_seen, ir_rc_kids(X, Ks, _) -> forall(( member(K, Ks), ir_dry_asked(K) ), ir_rc_add(whole(K))) ; true ).
%% ... THE TYPES OF AN ERROR'S OPERANDS AS THE PROGRAM WRITES THEM (1.6.196; clang's TypedefType in its diagnostics), in C: `'np' (aka 'struct node *')' of an object of the
%% typedef `np', whose value's type the lowering has resolved, `node *'; a type's second mention has no aka
ir_rc_texts(X, W, W1) :- ccl_lang(c), catch(ir_rc_text(X, W, W1), _, fail), !.
ir_rc_texts(_, W, W).
ir_rc_text(member(B, _), W, W1) :- W =.. [K, _], memberchk(K, [member_ref_ptr, member_ref_base]), ( ir_str_arr_text(B, T) -> true ; ir_rc_src(B, T) ), W1 =.. [K, T].
ir_rc_text(member(B, _), both(member_ref_ptr(_), W2), both(member_ref_ptr(T), W2)) :- ir_rc_src(B, T).
ir_rc_text(bin(_, A, B), binary_operands(_, _), binary_operands(TA, TB)) :- ir_rc_pair(A, B, TA, TB).
ir_rc_text(assign(_, A, B), binary_operands(_, _), binary_operands(TA, TB)) :- ir_rc_pair(A, B, TA, TB).
ir_rc_text(assign(_, A, _), arr_assign(_), arr_assign(T)) :- \+ ir_str_arr_text(A, _), ir_rc_src(A, T).
ir_rc_text(assign(_, A, _), c_int_conversion(D, assigning, S, _, H), c_int_conversion(D, assigning, S, T, H)) :- ir_rc_src(A, T).
ir_rc_text(assign(_, A, _), ptr_conversion(K, assigning, S, T0), ptr_conversion(K, assigning, S, T)) :- ir_rc_src(A, T1), ( T0 = fix(_, H) -> T = fix(T1, H) ; T = T1 ).
ir_rc_text(X, step_record(Op, _), step_record(Op, T)) :- functor(X, _, 1), arg(1, X, A), \+ ir_str_arr_text(A, _), ir_rc_operand(A, T).
ir_rc_text(X, unary_operand(_), unary_operand(T)) :- functor(X, _, 1), arg(1, X, A), \+ ir_str_arr_text(A, _), \+ ( catch(ccl_type_of(A, T0), _, fail), T0 \== unknown, catch(ccl_resolve_type(T0, R0), _, fail), ( R0 = arr(_, _) ; R0 = fn(_, _, _) ) ), ir_rc_src(A, T).
ir_rc_text(X, scalar_required(_), scalar_required(T)) :- X = cond(A, _, _), ir_rc_src(A, T).
ir_rc_src(E, A) :- ( ir_str_arr_text(E, A) ; ir_sized_text(E, A) ), !.   % a string literal's array, and a size's own name (1.6.214)
ir_rc_src(E, A) :- ccl_lang(c), E = deref(_), ccl_type_of(E, T), T = base([_|_], [void]), !, ck_c_type_text(T, A), atom(A).   % ... `*v' of a `const void *' keeps its const, no value being read (1.6.214)
ir_rc_src(E, A) :- catch(ir_sugar(E, S), _, fail), !, ( ir_unqual(S, U) -> true ; U = S ), ir_type_aka(U, A), atom(A).   % a value that clang types itself (1.6.214)
ir_rc_src(E, A) :- ccl_type_of(E, T0), T0 \== unknown, ( ir_unqual(T0, T) -> true ; T = T0 ), ( ir_has_typedef(T) -> ir_type_aka(T, A) ; \+ ir_anon_in(T), ck_c_type_text(T, A) ), atom(A).
ir_rc_pair(A, B, TA, TB) :- ir_rc_operand(A, TA), ir_rc_operand(B, TB0), ( TB0 == TA, ir_src_type(B, T), ir_has_typedef(T) -> ir_type_text(T, TB) ; TB = TB0 ).   % a member's and an element's with their object's qualifiers (1.6.214, ir_part_type/2): `2.0 * s->r' over a `const struct s *s' names a `'double *const''
ir_rc_operand(E, A) :- ir_literal_shown(E, T), !, ir_type_text(T, A), atom(A).   % (1.6.218)
ir_rc_operand(E, A) :- catch(ir_sugar(E, S), _, fail), !, ir_type_aka(S, A), atom(A).
ir_rc_operand(E, A) :- ir_src_type(E, T), ( ir_has_typedef(T) -> ir_type_aka(T, A) ; \+ ir_anon_in(T), ck_c_type_text(T, A) ), atom(A).
ir_anon_in(T) :- ck_sub_term(X, T), X == anon, !.
%% ... a record that is declared only, where the expression wants it whole, by the form that wants it (1.6.196, ir_inc_node/2)
ir_rc_inc(X, E0, E) :- nonvar(E0), ( E0 == none -> true ; \+ ir_rc_class(E0, clang, _) ), catch(ir_inc_node(X, W), _, fail), !, ir_where(Wh), E = error(not_lowered(W), Wh).
ir_rc_inc(addr(X), error(not_lowered(lvalue(_)), Wh), error(not_lowered(address_of_rvalue(A)), Wh)) :- \+ ccl_lang(cpp), ccl_c_no_lvalue(X), catch(( ccl_type_of(X, T0), T0 \== unknown, ( ir_sized_text(X, A) -> true ; ir_type_aka(T0, A) ) ), _, fail), !.   % ... a file's initializer, which the check walks not (1.6.214)
ir_rc_inc(_, E, E).
%% ... A VALUE OF SUCH A RECORD WHERE A VALUE OF ANOTHER TYPE IS WANTED (1.6.214; clang's CheckSingleAssignmentConstraints comes before the type is
%% asked whole): `return *p;' of an int function is `returning 'struct S' from a function with incompatible result type 'int'', an
%% initializer, an assignment and a prototype's argument alike; it was `incomplete type 'struct S' where a complete type is required'
ir_rc_inc_site(Site, X, T, E0, E) :- ccl_lang(c), nonvar(E0), \+ ir_rc_class(E0, clang, _), ir_inc_apart(Site, X, T, W), !, ir_where(Wh), E = error(not_lowered(W), Wh).
ir_rc_inc_site(_, _, _, E, E).
%% ... the absolute value of what is no number says so after its argument's error (clang's CheckAbsoluteValueFunction)
ir_rc_abs(call(id(F), [A]), W) :- ir_rc_abs_word(F, A, W, M), !, ir_rc_add(word(tokw(M, ' [-Wabsolute-value]'))).
ir_rc_abs(_, _).
ir_rc_abs_word(F, A, W, M) :- memberchk(F, [abs, labs, llabs, imaxabs, '__builtin_abs', '__builtin_labs', '__builtin_llabs']), W = c_int_conversion(_, passing, T, _, _), catch(ccl_type_of(A, T0), _, fail), catch(ccl_resolve_type(T0, R), _, fail),
    ( ( R = arr(_, _) ; catch(ir_string_literal(A), _, fail) ) -> K = array ; R = fn(_, _, _) -> K = function ; R = ptr(_, _) -> K = pointer ), !, atomic_list_concat(['taking the absolute value of ', K, ' type \'', T, '\' is suspicious'], M).
%% the lowering of an expression asked for its error alone: no word, no state left
ir_rc_try(X0, E) :- nb_setval('$ir_xfrom', none), ir_rc_mended(X0, X), nb_setval('$ir_fail_note', none), ir_rc_snap(Sn), ir_dry_undo(U), nb_setval('$ir_quiet', yes), nb_setval('$ir_rec', no), ( catch(\+ \+ ir_expr(X, _, _, _), E0, true) -> true ; E0 = none ),   % (the words that it counts are counted once more where they are said, 1.6.214)
    ir_dry_undone(U), ir_rc_restore(Sn), ( nonvar(E0), ir_rc_through(E0), E0 \== none -> throw(E0) ; true ), E = E0.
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
ir_rc_kids(generic(C, _), [C], x).
ir_rc_kids(compound_lit(_, I), [I], x).
ir_rc_kids(init(Is), Es, list) :- is_list(Is), findall(E, ( member(item(Ds, V), Is), ( member(at(E), Ds) ; E = V ) ), Es).
ir_rc_kids(X, [E], x) :- X =.. [F, E], memberchk(F, [neg, pos, bitnot, not, addr, deref, preinc, predec, postinc, postdec, real_part, imag_part, move]).
%% the errors that an expression has wherever it stands
ir_rc_own(both(W, _)) :- !, ir_rc_own(W).
ir_rc_own(W) :- functor(W, F, _), memberchk(F, [type_name_value, undeclared_use, undeclared_call, unknown_builtin, no_member_in, member_ref_base, member_ref_none, member_ref_ptr, binary_operands, unary_operand, pointer_operand, not_callable, too_many_args, too_many_args_one,
    designator_none, too_few_args, too_few_args_one, too_few_args_at_least, too_few_args_at_least_one, knr_arg_count, c_int_conversion, ptr_conversion, site_conversion, const_var, const_member, const_data_member, read_only, not_assignable, lvalue_cast,
    step_record, scalar_required, incompatible_pointers, arr_assign, no_subscript, fn_subscript, cast_operand, index_operand, address_of_rvalue, distinct_ptr_compare, ptr_int_compare, incomplete_member, void_ptr_arith, fn_ptr_arith, incomplete_sizeof, incomplete_elem, incomplete_use, no_conversion, void_value,
    record_no_conversion_operator, record_to_pointer_cast, named_cast_not_allowed]).   % (a class's cast beside another error, 1.6.270)

%% ---- the read ------------------------------------------------------------------------------------------------------------
%% THE READ GOES ON AFTER AN ERROR of the program's own C file (the driver's '$ccl_goon'): an error that leaves the item whole
%% -- a name defined twice, a member's fault, a static assertion that does not hold -- is kept ('$ccl_soft', ccl_soft/1), and
%% the item stands; an item that the reader stops in has its words, and its tokens are read again as clang's parser goes on over
%% them (ccl_rc_fix/5): the `;' or the `)' that is missing put in, the statement that has no expression left out up to its `;'.
%% The errors wait for their places in the lowering's words ('$ir_pend'). Where clang's own way on is not known, a function's
%% body is left out whole, and a declaration with its names, whose uses then say nothing
ccl_rc_on :- nb_current('$ccl_goon', yes), nb_current('$ccl_reading', Rd), ( Rd == [] -> true ; nb_current('$ccl_text_paths', Ps), ccl_rc_all_in(Rd, Ps) ), \+ nb_current('$ccl_in_ctext', yes).   % ... and of its own headers, whose tokens are the file's text (ccl_stream_item/5)
ccl_rc_all_in([], _).
ccl_rc_all_in([X|Xs], Ps) :- memberchk(X, Ps), ccl_rc_all_in(Xs, Ps).
ccl_rc_begin :- nb_setval('$ccl_rc_calls', []), nb_setval('$ccl_cut_fn', none), nb_setval('$ccl_rc_kept', []), nb_setval('$ccl_rc_kept_lib', []), nb_setval('$ccl_rc_eofd', none), nb_setval('$ccl_rc_eofn', none), nb_setval('$ccl_bare_friends', []), nb_setval('$pp_lib_missing', none), nb_setval('$dr_assert_notes', []), nb_setval('$ccl_soft', []), nb_setval('$ccl_rc_deep', no), nb_setval('$ccl_rc_ns', 0), nb_setval('$ccl_rc_names', []), nb_setval('$ccl_rc_members', []), nb_setval('$ccl_rc_n', 0), nb_setval('$ccl_rc_threw', no), nb_setval('$ccl_rc_again', no), nb_setval('$ccl_rc_last', none), nb_setval('$ccl_rc_own', none), nb_setval('$ccl_rc_left', none).
ccl_soft(E) :- nb_getval('$ccl_soft', Es), ( member(E0, Es), ( E0 =@= E ; E0 = error(R0, P0), nonvar(P0), P0 = unk(_, _), E = error(R, P), ( var(P), R0 == R ; R = said([err(F, L, _, [M])|_]), R0 == refusal(M, here(F, L)) ) ) -> true ; nb_setval('$ccl_soft', [E|Es]) ).   % (an unknown name before a type's word, which the walk over the tokens finds too, 1.6.219)
%% an error that the read goes on from, or its throw
ccl_rc_throw(E) :- ( ccl_rc_on -> ccl_soft(E) ; throw(E) ).
ccl_refuse_on(F, L, Parts) :- ccl_refuse_on(F, L, Parts, _).
ccl_refuse_on(F, L, Parts, Prev) :- ( ccl_rc_on -> atomic_list_concat(Parts, M), ccl_soft(error(refusal(M, here(F, L)), Prev)) ; ccl_refuse_at(F, L, Parts) ).
ccl_rc_member(N) :- ( ccl_rc_on, atom(N) -> nb_getval('$ccl_rc_members', Ms), nb_setval('$ccl_rc_members', [N|Ms]) ; true ).
%% C++'S FAULTS THAT THE READER ALONE SEES (1.6.214), each an error that the item stands with: a destructor named by another word than its class's
%% ([class.dtor]/1), `typename' before a name with no scope ([temp.res.general]/3), and a friend by a bare name, whose type the desugaring asks
ccl_rc_dtor_name(L, N) :- nb_getval('$ccl_file', F), ( catch(ccl_typedef_of(N, _), _, fail) -> P = ['expected the class name after \'~\' to name the enclosing class'] ; P = ['undeclared identifier \'', N, '\' in destructor name'] ), ccl_refuse_on(F, L, P).
ccl_rc_typename(_) :- nb_current('$ccl_req_type', yes), !.   % a type requirement may name one with no path, `requires { typename S; }' ([expr.prim.req.type]; 1.6.219): a valid program refused
ccl_rc_typename([tok(_, _, L)|_]) :- !, nb_getval('$ccl_file', F), ccl_refuse_on(F, L, ['expected a qualified name after \'typename\'']).
ccl_rc_typename(_).
ccl_rc_bare_friend(L, Q) :- ( nb_current('$ccl_bare_friends', Fs), is_list(Fs) -> true ; Fs = [] ), nb_setval('$ccl_bare_friends', [L-Q|Fs]).
%% an item's parse: a refusal of the reader ends the item alone
ccl_rc_parse(Ts0, G) :- ( nb_current('$ccl_rc_deep', yes) ; \+ ccl_rc_on ; Ts0 = [tok(pp, _, _), tok(pragma, own(_, _), _)|_] ), !, call(G).   % ... and the items of a namespace or of a linkage specification are the item's
ccl_rc_parse(Ts0, G) :- ccl_rc_holds_items(Ts0), !, nb_getval('$ccl_rc_ns', N0), N is N0 + 1, nb_setval('$ccl_rc_ns', N), ( catch(G, E, ( nb_setval('$ccl_rc_ns', N0), throw(E) )) -> nb_setval('$ccl_rc_ns', N0) ; nb_setval('$ccl_rc_ns', N0), fail ).   % a namespace's items, each read as the file's are
ccl_rc_parse(Ts0, G) :- nb_setval('$ccl_rc_deep', yes), ( catch(ccl_rc_parse_(Ts0, G), E, ( nb_setval('$ccl_rc_deep', no), throw(E) )) -> nb_setval('$ccl_rc_deep', no) ; nb_setval('$ccl_rc_deep', no), fail ).
ccl_rc_parse_(Ts0, G) :- nb_getval('$ccl_soft', Es0), ccl_rc_softs(Es0, N0), nb_setval('$ccl_rc_n0', N0), ( nb_current('$ccl_gnu_folds', Gf) -> true ; Gf = [] ), nb_setval('$ccl_rc_folds', Gf), nb_setval('$ccl_rc_threw', no), nb_getval('$ccl_scope', S0), length(S0, D),
        ( catch(G, E, ( ccl_rc_takes(E) -> ( nb_getval('$ccl_rc_again', left) -> true ; ccl_soft(E) ), nb_setval('$ccl_rc_threw', yes), fail ; throw(E) )) -> nb_setval('$ccl_rc_again', no) ; ir_rc_scope_to(D), ccl_rc_tmpl_back, fail ).
%% ... the errors that may be a stop's cause: an operator written for a declaration's `=' is none (1.6.214, ccl_var_init//1), `int v == ;' has the stop's words too
ccl_rc_softs(Es, N) :- findall(x, ( member(E, Es), \+ ( E = error(refusal(_, _), P), nonvar(P), ( P = eq(_) ; P = unk(_, _) ) ) ), Xs), length(Xs, N).
%% ... AN ITEM THAT A REFUSAL LEFT INSIDE A TEMPLATE closes the template's head (1.6.214): the names and the depth stood for the rest of the file, and the next template's own `T' was
%% `declaration of 'T' shadows template parameter'
ccl_rc_tmpl_back :- nb_setval('$ccl_tmpl_depth', 0), nb_setval('$ccl_tpnames', []), nb_setval('$ccl_tmpld', []), nb_setval('$ccl_tplines', []).
ccl_rc_takes(error(refusal(_, here(_, _)), _)).
ccl_rc_takes(error(refusal2(_, _, here(_, _)), _)).
%% ... C++'s item that holds items, whose own fault ends the read as before: clang's parser goes on inside it
ccl_rc_holds_items([tok(_, W, _)|Ts]) :- ccl_lang(cpp), \+ ( W == namespace, Ts = [tok(id, _, _), T|_], dr_syn_ns_bare(T) ), ( W == namespace -> \+ Ts = [_, tok(p, '=', _)|_] ; memberchk(W, [export, module, import]) -> true ; W == extern, Ts = [tok(str, _, _), tok(p, '{', _)|_] -> true ; W == inline, Ts = [tok(_, namespace, _)|_] ), !.
%% the item at Ts0 that no parse takes: its words, if none of its errors was said, and the tokens that the read goes on with
%% ... A NUMBER THAT IS NO CONSTANT WHERE A NAME IS WANTED, `int 3x;' (1.6.214; C17 6.4.8): clang's parser asks a number's own words where it reads its value alone, so the stop's
%% words stand, `expected identifier or '('', and the number's go; `invalid suffix 'x' on integer constant' was said, and the declaration was taken
ccl_rc_item_stop([tok(p, '}', _)|_], _) :- \+ nb_getval('$ccl_rc_ns', 0), !, fail.   % the end of a namespace: a program of one line, whose last line this is too, was refused (1.6.218)
ccl_rc_item_stop(Ts0, Ts) :- nb_current('$pp_cut', c(_, _, _, _)), \+ nb_current('$ccl_rc_deep', yes), nb_getval('$ccl_rc_eofd', none), ccl_rc_cut_end(Ts0, Ts), !.
ccl_rc_item_stop(Ts0, Ts) :- \+ nb_current('$ccl_rc_deep', yes), ccl_rc_file_end(Ts0, Ts), !.
ccl_rc_item_stop(Ts0, Ts) :- memberchk(tok(id, '$rc_num', _), Ts0), !, maplist(ccl_rc_num_lit, Ts0, Ts1), ccl_rc_item_stop(Ts1, Ts2), ( catch(ccl_rc_num_named(Ts1), _, fail) -> true ; true ), maplist(ccl_rc_num_id, Ts2, Ts).
%% ... a declaration of no type is an int's where the flags take it, `-Wno-implicit-int' (1.6.214, ccl_soft_group/4): the word is the read's note and the item is read again
ccl_rc_item_stop(Ts0, Ts) :- nb_getval('$ccl_rc_threw', no), Ts0 = [tok(_, _, L0)|_], nb_getval('$ccl_file', F), ccl_soft_group('implicit-int', F, L0, Fl), \+ nb_current('$ccl_rc_deep', yes), nb_getval('$ccl_rc_n', N0), N0 < 60,
    nb_setval('$dr_syn_left', none), ccl_farthest(Far), nb_setval('$ccl_stuck', Ts0), findall(X0, dr_collect(F, error(syntax_error(cicilang_ast(F, line(L0), near(Far))), cicilang_ast(F, none)), X0), [[err(_, L, _, Ps)]]),
    catch(dr_parts_text(Ps, M), _, fail), sub_atom(M, 0, _, _, 'type specifier missing'), nb_getval('$dr_syn_left', K), integer(K), length(R, K), append(Pre, R, Ts0), R = [tok(_, _, LT)|_], !, append(Pre, [tok(kw, int, LT)|R], Ts),
    N is N0 + 1, nb_setval('$ccl_rc_n', N), nb_getval('$ccl_rc_folds', Gf), nb_setval('$ccl_gnu_folds', Gf), atom_concat(M1, Fl, M), ccl_gnu_note(w(F, L, M1, hard(Fl), [])).
ccl_rc_item_stop(Ts0, Ts) :- \+ nb_current('$ccl_rc_deep', yes), \+ ccl_rc_holds_items(Ts0), nb_getval('$ccl_rc_n', N0), N0 < 60, N is N0 + 1, nb_setval('$ccl_rc_n', N), nb_setval('$dr_syn_left', none), nb_setval('$dr_stray', none),
    (   nb_getval('$ccl_rc_threw', yes) -> M = none
    ;   ( nb_getval('$ccl_rc_again', left) ; nb_getval('$ccl_rc_again', yes), ccl_rc_unworded(Ts0) ) -> M = none   % an item that was put right once and stops again, in no words of clang's: it is left out
    ;   nb_getval('$ccl_soft', Es), ccl_rc_softs(Es, K1), nb_getval('$ccl_rc_n0', K0), nb_getval('$ccl_file', F), Ts0 = [tok(_, _, L0)|_], ccl_farthest(Far), nb_setval('$ccl_stuck', Ts0),
        findall(X0, dr_collect(F, error(syntax_error(cicilang_ast(F, line(L0), near(Far))), cicilang_ast(F, none)), X0), [Ws0]), memberchk(err(_, L, _, Ps), Ws0), catch(dr_parts_text(Ps, M00), _, fail), ( M00 == 'expected unqualified-id' -> ( nb_getval('$dr_syn_left', Ku), integer(Ku), length(Fu, Ku), append(_, Fu, Ts0), Fu = [tok(p, Ou, _)|_], memberchk(Ou, ['->', '.', '::']) -> M0 = M00 ; M0 = 'expected identifier or \'(\'' ) ; M0 = M00 ), ccl_rc_semi_mark(M0, Ts0, Ws0, Ws01), ccl_rc_pre_mark(M0, Ts0, Ws01, Ws00), ( ( ccl_rc_args_bad(M0, Ts0) ; ccl_rc_no_loop(M0, Ts0) ) -> Ws = none ; ccl_rc_own_words(Ws00, Ws) ),
        ( sub_atom(M0, 0, _, _, 'syntax error') -> ( Es == [] -> nb_setval('$ccl_rc_n', 60) ; true ), Ow = own ; nb_getval('$ccl_rc_own', Ow) ), ( memberchk(Ow, [own, none]) -> nb_setval('$ccl_rc_own', error(syntax_error(cicilang_ast(F, line(L0), near(Far))), cicilang_ast(F, none))) ; true ),   % ... the first of the unit in any case: a unit that stopped once has an error
        ( sub_atom(M0, 0, _, _, 'use of undeclared identifier'), \+ nb_current('$dr_stray', name), \+ sub_atom(M0, _, _, _, 'did you mean'), nb_getval('$dr_syn_left', Kl), integer(Kl) -> Un = yes ; Un = no ), ( nb_getval('$ccl_rc_again', yes), nb_getval('$ccl_rc_last', L), \+ ccl_rc_past -> Sm = yes ; Sm = no ), ( nb_getval('$ccl_rc_n', 60) -> true ; sub_atom(M0, 0, _, _, 'syntax error') -> true ; K1 > K0, \+ ccl_rc_enum_said(M0), M0 \== 'function definition is not allowed here' -> true ; Un == yes -> true ; Sm == yes -> true ; Ws == none -> true ; ccl_rc_soft_words(Ws, L) ),
        ( Un == no, Sm == yes -> M = none ; sub_atom(M0, 0, _, _, 'syntax error') -> M = none ; M = M0 ), ( Un == yes -> true ; nb_setval('$ccl_rc_last', L) ) ),   % a second stop of the item at the line of the first says nothing
    (   nb_getval('$ccl_rc_n', 60) -> Ts = []   % a stop that has no words of clang's ends the read: what the reader does not read may be C
    ;   nb_getval('$dr_syn_left', K), ( M == 'expected expression' -> ccl_rc_open_groups(K, Ts0) ; true ), ccl_rc_note_past(K, Ts0), once(ccl_rc_fix(M, K, Ts0, Ts1)), ccl_rc_keep_names(M, K, Ts0, Ts1, Ts), Ts \== Ts0, ( nb_getval('$ccl_rc_again', out) -> nb_setval('$ccl_rc_again', no) ; M == none -> nb_setval('$ccl_rc_again', left) ; nb_setval('$ccl_rc_again', yes) ), nb_getval('$ccl_rc_folds', Gf), nb_setval('$ccl_gnu_folds', Gf) ).   % the notes of the item's next parse are its own
%% THE RUN'S END AT A FILE THAT NO DIRECTORY HOLDS IN THE MIDDLE OF AN ITEM (1.6.218, pp_cut/4): clang says no word of what is open there. What is not finished --
%% the tokens after the last `;', brace or list's comma -- is dropped and the braces are closed, so that the statements before the end have their words; an item with no brace is left out
ccl_rc_cut_end(Ts0, Ts) :- reverse(Ts0, Rs0), member(tok(VK, _, LV), Rs0), \+ memberchk(VK, [pp, pragma]), integer(LV), LV > 0, !, ccl_farthest(Far), Rs0 = [tok(_, _, LP)|_], memberchk(Far, [LV, LP]),
    ccl_rc_cut_walk(Ts0, 0, [], [], [], none, Cut), nb_setval('$ccl_cut_fn', none),
    (   Cut = Rv-Os, \+ last(Os, o(_, list)), \+ ( ccl_lang(cpp), member(o(_, rec(CK)), Os), CK \== enum ) -> reverse(Rv, Ts1), nb_getval('$ccl_file', F), ccl_rc_end_closes(Os, F, LV-LV, error, _, Cs), nb_getval('$ccl_rc_ns', Ns), findall(tok(p, '}', LV), between(1, Ns, _), Bs), append([Ts1, Cs, Bs], Ts),   % (the namespaces' that hold it too)
       
        ( append(_, [tok(id, N, _), tok(p, '(', _)|_], Ts0), last(Os, o(_, block)) -> nb_setval('$ccl_cut_fn', fn(N)) ; true )   % the function whose end clang never meets
    ;   Ts = [] ),
    nb_setval('$ccl_rc_eofd', done), nb_setval('$ccl_rc_again', no).
%% ... (a class of C++ is left out whole: the bodies of its functions are read after its brace)
%% ... the longest part of the item that ends outside parentheses at one of those tokens, turned round, and the braces that it leaves open
ccl_rc_cut_walk([], _, _, _, _, B, B).
ccl_rc_cut_walk([T|Ts], D, Os, Sg, Rv, B0, B) :- ( T = tok(p, X, L) -> true ; X = none ), ( X == '(' -> D1 is D + 1 ; X == ')' -> D1 is D - 1 ; D1 = D ),
    ( X == '{' -> ccl_rc_open_kind(Sg, Os, K), Os1 = [o(L, K)|Os], Sg1 = [] ; X == '}' -> ( Os = [_|Os1] -> true ; Os1 = [] ), Sg1 = [] ; X == ';' -> Os1 = Os, Sg1 = [] ; Os1 = Os, Sg1 = [T|Sg] ),
    ( D1 =:= 0, ( memberchk(X, [';', '{', '}']) ; X == ',', Os = [o(_, K1)|_], memberchk(K1, [list, rec(enum)]) ) -> B1 = [T|Rv]-Os1 ; B1 = B0 ),
    ccl_rc_cut_walk(Ts, D1, Os1, Sg1, [T|Rv], B1, B).
%% THE FILE'S END IN THE MIDDLE OF AN ITEM (1.6.218; clang's parser unwinds what is open): each brace that it leaves open has its error with its note, a record's and a list's the `;' after
%% it, and the item is read again with them closed, so that what its statements name is said, before them, and a value that is missing too; one item, `int a = 3', `struct s { ... }' or
%% `int f(int a)' alone, has the words of a `}' after it. `int f(void) { zz = 1;' said the missing brace alone, and most others `syntax error: could not read this item'
ccl_rc_file_end(Ts0, Ts) :- nb_getval('$ccl_rc_eofd', Ed), Ed \== done, \+ nb_getval('$ccl_rc_threw', yes), \+ ccl_rc_holds_items(Ts0),
    reverse(Ts0, Rs0), Rs0 = [tok(_, _, LP)|_], member(V, Rs0), V = tok(VK, _, LV), \+ memberchk(VK, [pp, pragma]), integer(LV), LV > 0, !, nb_getval('$ccl_file', F), dr_last_line(F, L),   % the last token (a `;' that was put in at the end has no line), and the file's end, where clang says what it wants there
    ccl_farthest(Far), memberchk(Far, [LV, LP, L]), Ts0 = [tok(_, _, L0)|_], ccl_rc_open_list(Ts0, [], [], Os),
    (   Os == []
    ->  V \= tok(p, ';', _), append(Ts0, [tok(p, '}', L)], Ts1), ( ccl_rc_end_alone(Ts0, W1) -> ccl_rc_end_words(F, L0, Far, Ts0, Ws9, _), memberchk(err(_, _, K9, _), Ws9), Ws0 = [err(F, L, K9, W1)], atomic_list_concat(W1, M) ; ccl_rc_end_words(F, L0, Far, Ts1, Ws0, M), nb_getval('$dr_syn_left', K), integer(K), K =< 2 ),
        ( M = 'expected function body after function declarator' -> Ws = [err(F, L, error, [M])], Ts = [] ; M = 'expected identifier or \'(\'' -> Ws = Ws0, Ts = [] ; M = 'expected unqualified-id' -> Ws = Ws0, Ts = [] ; sub_atom(M, 0, _, _, 'expected \';\' after '), ccl_rc_end_place(F, LV, error, [M], E1), Ws = [E1], append(Ts0, [tok(p, ';', L)], Ts) ), nb_setval('$ccl_rc_eofd', done)
    ;   Ed == none, ccl_rc_end_words(F, L0, Far, Ts0, Ws0, M), ( M == 'expected \'}\'' -> nb_getval('$dr_syn_left', 0) ; sub_atom(M, 0, _, _, 'syntax error') ), memberchk(err(_, _, K1, _), Ws0),
        ccl_rc_end_enum(Os, V, Pw), ( Pw == [] -> Ws1 = [] ; Pw = ['expected \';\' at end of declaration list'] -> ccl_rc_end_place(F, LV, K1, Pw, E1), Ws1 = [E1] ; Ws1 = [err(F, L, K1, Pw)] ), ccl_rc_end_closes(Os, F, L-LV, K1, Ws20, Cs), ( ccl_lang(cpp) -> ccl_rc_end_late(Os, [], OsW), ccl_rc_end_closes(OsW, F, L-LV, K1, Ws2, _) ; Ws2 = Ws20 ), append(Ws1, Ws2, Ws), ( Pw = ['expected \';\' at end of declaration list'] -> append(Ts0, [tok(p, ';', L)|Cs], Ts) ; append(Ts0, Cs, Ts) ), length(Cs, N), nb_setval('$ccl_rc_eofn', N), nb_setval('$ccl_rc_eofd', closed) ), !,
    append(Ws, [semi(eof, [])], Ws3), ( ccl_line_plain(LV, _, _) -> LW = LV ; LW = L ), ccl_soft(error(said(Ws3), where(file, line(LW)))), nb_setval('$ccl_rc_again', no),
    ( nb_getval('$ccl_rc_own', Ow), memberchk(Ow, [own, none]) -> nb_setval('$ccl_rc_own', error(syntax_error(cicilang_ast(F, line(L0), near(Far))), cicilang_ast(F, none))) ; true ).
%% ... a word at a token's own line, a header's in its file
ccl_rc_end_place(F, C, K, W, err(P, L, K, W)) :- ( ccl_line_plain(C, P, L) -> true ; P = F, L = C ).
ccl_rc_end_words(F, L0, Far, Ts, Ws, M) :- nb_setval('$dr_syn_left', none), nb_setval('$dr_stray', none), nb_setval('$ccl_stuck', Ts), findall(X, dr_collect(F, error(syntax_error(cicilang_ast(F, line(L0), near(Far))), cicilang_ast(F, none)), X), [Ws]), memberchk(err(_, _, _, Ps), Ws), catch(dr_parts_text(Ps, M), _, fail), !.
%% ... the braces that the tokens leave open, the innermost first, each its line and what it holds
ccl_rc_open_list([], _, Os, Os).
ccl_rc_open_list([T|Ts], Rv, Os0, Os) :-
    (   T = tok(p, '{', L) -> ccl_rc_open_kind(Rv, Os0, K), Rv1 = [], Os1 = [o(L, K)|Os0]
    ;   T = tok(p, '}', _) -> Rv1 = [], ( Os0 = [_|Os1] -> true ; Os1 = [] )
    ;   T = tok(p, ';', _) -> Rv1 = [], Os1 = Os0
    ;   Rv1 = [T|Rv], Os1 = Os0 ),
    ccl_rc_open_list(Ts, Rv1, Os1, Os).
ccl_rc_open_kind([tok(p, '=', _)|_], _, list) :- !.
ccl_rc_open_kind(Rv, _, rec(K)) :- \+ Rv = [tok(p, ')', _)|_], member(tok(kw, K, _), Rv), memberchk(K, [struct, union, enum, class]), !.
ccl_rc_open_kind(_, [o(_, list)|_], list) :- !.
ccl_rc_open_kind(_, _, block).
%% ... clang's word of an enumerator's or a list's next item before the brace
ccl_rc_end_alone(Ts0, W) :- append(Hd, [tok(p, '{', _)|Bd], Ts0), !, last(Bd, tok(p, '}', _)), \+ ( member(tok(p, P, _), Hd), memberchk(P, ['(', '=']) ), reverse(Hd, Rv), ccl_rc_open_kind(Rv, [], rec(K)), W = ['expected \';\' after ', K].
ccl_rc_end_alone([T|Ts], [W]) :- ( T = tok(kw, K, _), memberchk(K, [struct, union, enum, class]) -> Ts = [tok(id, _, _)] ; ccl_rc_decl_word(T), \+ ( member(X, Ts), \+ ccl_rc_decl_word(X) ) ), ( ccl_lang(cpp) -> W = 'expected unqualified-id' ; W = 'expected identifier or \'(\'' ).
ccl_rc_end_enum([o(_, rec(enum))|_], V, W) :- !, ( V = tok(id, _, _) -> W = ['expected \'= constant-expression\' or end of enumerator definition'] ; V = tok(p, _, _) -> W = ['expected identifier'] ; W = [] ).
ccl_rc_end_enum([o(_, rec(_))|_], V, ['expected \';\' at end of declaration list']) :- \+ V = tok(p, _, _), !.
ccl_rc_end_enum([o(_, list)|_], tok(p, ',', _), ['expected expression']) :- !.
ccl_rc_end_enum(_, _, []).
%% ... C++'s bodies of a class's functions are read after the class's brace ([class.mem.general]/7), and so are their words
ccl_rc_end_late([], Bs, Os) :- reverse(Bs, Os).
ccl_rc_end_late([O|Os0], Bs, Os) :- ( O = o(LO, rec(K)) -> reverse(Bs, Bs1), Os = [o(LO, block)|Os1], append(Bs1, [semi(K)|Os2], Os1), ccl_rc_end_late(Os0, [], Os2) ; ccl_rc_end_late(Os0, [O|Bs], Os) ).
ccl_rc_end_closes([], _, _, _, [], []).
ccl_rc_end_closes([semi(Key)|Os], F, L-LV, K, [E|Ws], Cs) :- !, ccl_rc_end_place(F, LV, K, ['expected \';\' after ', Key], E), ccl_rc_end_closes(Os, F, L-L, K, Ws, Cs).
ccl_rc_end_closes([o(LO, Kd)|Os], F, L-LV, K, [err(F, L, K, ['expected \'}\'']), note(PO, LN, ['to match this ''{''' ])|Ws], [tok(p, '}', L)|Cs]) :- ( ccl_line_plain(LO, PO, LN) -> true ; PO = F, LN = LO ),
    (   Kd = rec(Key) -> W = ['expected \';\' after ', Key]
    ;   Kd == list, \+ Os = [o(_, list)|_] -> ( Os == [] -> W = ['expected \';\' after top level declarator'] ; W = ['expected \';\' at end of declaration'] )
    ;   W = [] ),
    ( W == [] -> Ws = Ws1, Cs = Cs1 ; ccl_rc_end_place(F, LV, K, W, E), Ws = [E|Ws1], Cs = [tok(p, ';', L)|Cs1] ), ( W == [] -> LV1 = LV ; LV1 = L ), ccl_rc_end_closes(Os, F, L-LV1, K, Ws1, Cs1).   % (the first one after the last token, each other at the end)
%% ... an enumerator's word, by its value or its type (1.6.214): after `F = 1.5' the enumeration was lost
ccl_rc_enum_said(M) :- atom(M), ( M == 'expression is not an integer constant expression' -> true ; sub_atom(M, 0, _, _, 'integer constant expression must have integer type') ), !.
ccl_rc_num_lit(T, T1) :- ( T = tok(id, '$rc_num', L) -> T1 = tok(int, '$rc_num', L) ; T1 = T ).
ccl_rc_num_id(T, T1) :- ( T = tok(int, '$rc_num', L) -> T1 = tok(id, '$rc_num', L) ; T1 = T ).
ccl_rc_num_named(Ts) :- nb_getval('$dr_syn_left', K), integer(K), length(Ft, K), append(_, Ft, Ts), Ft = [_, tok(int, '$rc_num', L)|_], nb_getval('$ccl_soft', [E|Es]), E = error(said(Ws), _), memberchk(err(F, L, _, [W|_]), Ws),
    memberchk(W, ['expected identifier or \'(\'', 'expected unqualified-id', 'expected \')\'', 'expected member name or \';\' after declaration specifiers']), reverse(Es, Rs), append(A, [error(refusal(X, here(F, L)), _)|B], Rs), atom(X), ( sub_atom(X, 0, _, _, 'invalid ') -> true ; sub_atom(X, 0, _, _, 'exponent has') ), !,
    append(A, B, Rs1), reverse(Rs1, Es1), nb_setval('$ccl_soft', [E|Es1]).
%% (an item with no words of clang's after an error is left out, and the read goes on with the next one, 1.6.214: every later error of the file was lost)
%% ... a stop in a later statement of the line is another's: the tokens left where the stop before had its next `;' or `}' behind it
%% ... the part after the `;' put in: one that an operator begins is an error with it, and is left out up to its own `;'
ccl_rc_for_part(tok(p, O, L), R, _, R1) :- dr_syn_no_begin(O), nb_getval('$ccl_soft', [error(said(Ws), Wh)|Es]), memberchk(err(F, _, K, _), Ws), !, append(Ws, [err(F, L, K, ['expected expression'])], Ws1), nb_setval('$ccl_soft', [error(said(Ws1), Wh)|Es]), ccl_rc_to_semi(R, R1).
ccl_rc_for_part(T, R, _, [T|R]).
%% ... the for's second part: clang leaves out what stands before its `;' (1.6.207; ParseForStatement's SkipUntil, whose first part's token begins the second)
ccl_rc_for_second(Pre) :- reverse(Pre, Rs), ccl_rc_for_semi(Rs, 0).
ccl_rc_for_semi([tok(p, P, _)|Ts], D) :- !, ( P == ';', D =:= 0 -> true ; memberchk(P, [')', ']', '}']) -> D1 is D + 1, ccl_rc_for_semi(Ts, D1) ; memberchk(P, ['(', '[', '{']) -> D > 0, D1 is D - 1, ccl_rc_for_semi(Ts, D1) ; ccl_rc_for_semi(Ts, D) ).
ccl_rc_for_semi([_|Ts], D) :- ccl_rc_for_semi(Ts, D).
%% ... what stands before a token is in a for's parentheses past its second `;'
ccl_rc_for_third([tok(p, P, _)|Ts], D, N) :- memberchk(P, [')', ']', '}', '(', '[', '{', ';']), !, ( P == ';', D =:= 0 -> N1 is N + 1, ccl_rc_for_third(Ts, D, N1) ; P == ';' -> ccl_rc_for_third(Ts, D, N) ; memberchk(P, [')', ']', '}']) -> D1 is D + 1, ccl_rc_for_third(Ts, D1, N) ; D > 0 -> D1 is D - 1, ccl_rc_for_third(Ts, D1, N) ; P == '(', N =:= 2, Ts = [tok(kw, for, _)|_] ).
ccl_rc_for_third([_|Ts], D, N) :- ccl_rc_for_third(Ts, D, N).
ccl_rc_for_named(Pre, N, L) :- reverse(Pre, Rs), append(In, [tok(p, '(', _), tok(kw, for, _)|_], Rs), !, member(tok(id, N, L), In), !.
%% ... a declarator with no name, in C's words or in C++'s (1.6.214)
ccl_rc_unnamed(M) :- ( M == 'expected identifier or \'(\'' ; M == 'expected unqualified-id' ), !.
%% ... a stop at R's first token or after it is said, on the line of the one that its fix came from too
%% ... another error of the stop that was said last
ccl_rc_also(L, W) :- ccl_rc_also(L, W, []).
ccl_rc_also(L, W, Ns) :- ( nb_getval('$ccl_soft', [error(said(Ws), Wh)|Es]), memberchk(err(F, _, K, _), Ws) -> append(Ws, [err(F, L, K, [W])|Ns], Ws1), nb_setval('$ccl_soft', [error(said(Ws1), Wh)|Es]) ; true ).
%% ... one of a later line stands after the statements' words of the lines before it (1.6.214)
ccl_rc_also_later(L, W, Ns) :- ( nb_getval('$ccl_soft', Es), Es = [error(said(Ws), Wh)|_], memberchk(err(F, L0, K, _), Ws), integer(L0), L > L0 -> nb_setval('$ccl_soft', [error(said([err(F, L, K, [W])|Ns]), Wh)|Es]) ; ccl_rc_also(L, W, Ns) ).
ccl_rc_past_at(R) :- length(R, K), nb_setval('$ccl_rc_pastk', K).
ccl_rc_past :- nb_current('$ccl_rc_pastk', K0), integer(K0), nb_getval('$dr_syn_left', K), integer(K), K =< K0.
ccl_rc_note_past(K, Ts0) :- ( integer(K), length(Ts0, N), P is N - K, P >= 0, length(Pre, P), append(Pre, Ft, Ts0), ccl_rc_to_semi(Ft, [_|R]) -> length(R, K1) ; K1 = none ), nb_setval('$ccl_rc_pastk', K1).
%% ... a stop's words but those that a stop gave before: the words of an enumerator that is no constant go on over the file's later
%% ones, whose own stops have none left (`none'); each line's words are an error of their own, so that another item's come between
ccl_rc_own_words(Ws0, Ws) :- nb_getval('$ccl_soft', Es), findall(X, ( member(error(said(Xs), _), Es), member(X, Xs) ), Said), ( member(err(_, _, _, [Wn|_]), Ws0), ccl_rc_enum_said(Wn) -> maplist(ccl_rc_warns_once, Ws0, Ws00) ; Ws00 = Ws0 ), exclude(ccl_rc_said(Said), Ws00, Ws1), ( ( memberchk(err(_, _, _, _), Ws1) ; memberchk(semi(_, _), Ws1) ; memberchk(tokat(_), Ws1) ) -> ( ( memberchk(semi(_, _), Ws1) ; memberchk(tokat(_), Ws1) ) -> Ws = Ws0 ; Ws = Ws1 ) ; Ws = none ).
ccl_rc_said(Said, W) :- memberchk(W, Said).
%% ... a `;' that is missing, with its place and the names of the expression before it: two of one line are two errors
ccl_rc_semi_mark(M, Ts0, Ws0, Ws) :- M == 'function definition is not allowed here', !, length(Ts0, N), append(Ws0, [semi(fndef(N), [])], Ws).   % ... a function defined in a block, each an error, two on one line too (1.6.214)
ccl_rc_semi_mark(M, Ts0, Ws0, Ws) :- nb_current('$dr_stray', K), integer(K), M == 'expected expression', length(Ts0, N), P is N - K, length(Pre, P), append(Pre, [tok(other, 0, _)|_], Ts0), !, append(Ws0, [semi(after(K), [])], Ws).   % the token after a `;' that was put in: after the `;''s word (1.6.204, ccl_rc_stray/4)
ccl_rc_semi_mark(M, Ts0, Ws0, Ws) :- M == 'expected \';\' in \'for\' statement specifier', nb_getval('$dr_syn_left', K), integer(K), length(Ts0, N), P is N - K, P >= 0, length(Pre, P), append(Pre, _, Ts0), append(_, [tok(kw, for, _)|Hd], Pre), \+ memberchk(tok(kw, for, _), Hd),
    member(tok(p, Op, _), Hd), memberchk(Op, ['<', '>', '<=', '>=', '==', '!=']), !, append(Ws0, [semi(forcmp, [])], Ws).   % a comparison before the `;' that is missing in a for's head: its word is said first (1.6.214)
ccl_rc_semi_mark(M, Ts0, Ws0, Ws) :- sub_atom(M, 0, _, _, 'expected \';\''), M \== 'expected \';\' in \'for\' statement specifier', nb_getval('$dr_syn_left', K), integer(K), length(Ts0, N), P is N - K + 1, P > 0, P =< N, length(Pre, P), append(Pre, Ft, Ts0), !,
    ccl_rc_stmt_start(Pre, _, St0), ( last(St0, tok(kw, return, _)), Ft = [V|_] -> append(St0, [V], St) ; St = St0 ), findall(X, member(tok(id, X, _), St), Xs), ( last(Pre, tok(_, _, L)) -> findall(Y, member(tok(id, Y, L), Pre), Ys) ; Ys = [] ), ccl_rc_in_args(St, none, [], As), append(Ws0, [semi(K, Xs-Ys), args(As)], Ws).   % (Ys: the names of its line before it, 1.6.207)
ccl_rc_semi_mark(_, _, Ws0, Ws) :- nb_getval('$ccl_rc_again', yes), ccl_rc_past, !, nb_getval('$dr_syn_left', K), append(Ws0, [semi(K, [])], Ws).
ccl_rc_semi_mark(_, _, Ws, Ws).
%% ... A NAME THAT NOTHING DECLARES, BEFORE THE STOP OF ITS STATEMENT, IS SAID BEFORE IT (1.6.214; clang's ActOnIdExpression, at the name): `zq(1;' is the call's word and then `expected ')'', `x = zq + ;'
%% `use of undeclared identifier 'zq'' and then `expected expression'. The second was not said, the statement left out with its names, and the first came after. pre(Ns), the names before the stop
ccl_rc_named_stop(M) :- memberchk(M, ['expected identifier', 'expected unqualified-id', 'expected expression', 'expected \')\'', 'expected \']\'', 'expected \':\'']).
ccl_rc_pre_mark(M, Ts0, Ws0, Ws) :- ccl_rc_named_stop(M), nb_getval('$dr_syn_left', K), ccl_rc_to_fault(K, Ts0, Pre), last(Pre, tok(_, _, L)), findall(X, member(tok(id, X, L), Pre), [X1|Xs]), !, append(Ws0, [pre([X1|Xs])], Ws).   % (the names of its line)
ccl_rc_pre_mark(M, _, Ws0, Ws) :- ( M == 'a type specifier is required for all declarations' ; member(Wh, ['type specifier missing', 'unknown type name']), sub_atom(M, 0, _, _, Wh) ), nb_getval('$dr_syn_left', K), integer(K), !, append(Ws0, [tokat(K)], Ws).   % two of one line are two errors
ccl_rc_pre_mark(_, _, Ws, Ws).
%% ... the tokens up to the stop: its first one with them, an operator, but no `;'
ccl_rc_to_fault(K, Ts0, Pre) :- integer(K), length(Ts0, N), P0 is N - K, P0 >= 0, length(Pre0, P0), append(Pre0, [T|_], Ts0), ( T = tok(p, ';', _) -> Pre = Pre0 ; append(Pre0, [T], Pre) ), Pre \== [].
%% ... the tokens that the read goes on with keep each such name of a statement that they left out, `zq;' and `zq();', before what follows it
ccl_rc_keep_names(M, K, Ts0, Ts1, Ts) :- ccl_rc_named_stop(M), ccl_rc_to_fault(K, Ts0, Pre), ccl_rc_stmt_start(Pre, Pre1, St), Pre1 = [_|_], append(Pre1, Rest, Ts1),
    ccl_rc_unknown_ids(St, none, Pre1, Us0), ccl_rc_window(St, Rest, Win), exclude(ccl_rc_still(Win), Us0, Us), Us \== [], !, ccl_rc_name_stmts(Us, Ns), append(Ns, Rest, R1), append(Pre1, R1, Ts).
ccl_rc_keep_names(_, _, _, Ts, Ts).
ccl_rc_window(St, Rest, Win) :- length(Rest, KR), length(St, KS), KW is KS + 8, ( KR > KW -> length(Win, KW), append(Win, _, Rest) ; Win = Rest ).
ccl_rc_still(_, u(_, _, call)) :- ccl_lang(cpp), !.   % C++ says a callee's name where the call is whole, for an argument's namespace may declare it
ccl_rc_still(Win, u(N, L, _)) :- memberchk(tok(id, N, L), Win).
ccl_rc_unknown_ids([], _, _, []).
ccl_rc_unknown_ids([T|Ts], Pv, Pre1, Us) :- ( T = tok(id, N, L), ccl_rc_unknown_id(N, Pv, Ts, Pre1) -> ( Ts = [tok(p, '(', _)|Ts2] -> ( ccl_lang(cpp), \+ ccl_rc_to_close(Ts2, ')', 0, _) -> C = open ; C = call ) ; C = use ), Us = [u(N, L, C)|Us1], Pre2 = [T|Pre1] ; Us = Us1, Pre2 = Pre1 ), ccl_rc_unknown_ids(Ts, T, Pre2, Us1).
ccl_rc_unknown_id(N, Pv, Ts, Pre1) :- \+ memberchk(tok(id, N, _), Pre1), \+ sub_atom(N, 0, 2, _, '__'), \+ memberchk(N, [own, defer, tie, drop, move]), \+ ( Pv = tok(_, X, _), memberchk(X, ['.', '->', '::', goto, struct, union, enum, class, ':', typename]) ), \+ Ts = [tok(p, '::', _)|_], \+ Ts = [tok(id, _, _)|_], \+ Ts = [tok(p, '<', _)|_],
    \+ ( nonvar(Pv), Pv = tok(kw, W, _), ccl_rc_decl_word(tok(kw, W, 0)) ), \+ ( Pv = tok(id, _, _) ), \+ ( catch(ccl_type_of(id(N), Ty), _, fail), Ty \== unknown ), dr_tok_undeclared(N).
ccl_rc_name_stmts([], []).
ccl_rc_name_stmts([u(_, _, open)|Us], Ts) :- !, ccl_rc_name_stmts(Us, Ts).   % C++ says a callee's name where its call is whole (1.6.214)
ccl_rc_name_stmts([u(N, L, C)|Us], Ts) :- ( C == call, \+ ccl_lang(cpp) -> ( nb_current('$ccl_rc_calls', Cs) -> true ; Cs = [] ), nb_setval('$ccl_rc_calls', [N-L|Cs]), Ts = [tok(id, N, L), tok(p, '(', L), tok(p, ')', L), tok(p, ';', L)|Ts1]   % (a library function's count of arguments is not asked, 1.6.214)
    ; C == call -> Ts = [tok(id, N, L), tok(p, '(', L), tok(p, ')', L), tok(p, ';', L)|Ts1] ; Ts = [tok(id, N, L), tok(p, ';', L)|Ts1] ), ccl_rc_name_stmts(Us, Ts1).
%% ... AN OPERATOR'S RIGHT SIDE THAT IS MISSING BEFORE A `;' LEAVES THE EXPRESSION AN EXPRESSION (1.6.214; clang's CreateRecoveryExpr), and each group, condition and subscript that is open round it
%% wants its bracket, up to a call's: `x = ((3 + ;' has `expected ')'' twice, `a[3 + ;' `expected ']'', `f(3 + ;' none; a parenthesis of nothing, `(;', is no expression
ccl_rc_open_groups(K, Ts0) :- integer(K), length(Ts0, N), P is N - K + 1, P > 0, P < N, length(Pre, P), append(Pre, [tok(p, ';', L)|_], Ts0), !, reverse(Pre, Rs), ccl_rc_stmt_start(Pre, Pre1, St), ( ccl_rc_unknown_ids(St, none, Pre1, []), ccl_rc_miss(Rs, L) -> true ; true ).   % (a side that names nothing leaves none)
ccl_rc_open_groups(_, _).
ccl_rc_miss([tok(p, O, _), V|Rs], L) :- ( dr_syn_binop(O) -> true ; memberchk(O, ['<', '>', '>>', '*', '&', ',', ':']) ), ccl_rc_value_end(V), !, ccl_rc_goes_out([V|Rs], 0, L).
ccl_rc_miss([tok(p, O, _)|Rs], L) :- memberchk(O, ['*', '&', '+', '-', '!', '~']), !, ccl_rc_miss(Rs, L).
ccl_rc_miss([tok(p, '(', _), P|Rs], L) :- \+ ccl_rc_value_end(P), \+ P = tok(kw, _, _), !, ccl_rc_miss([P|Rs], L).
%% ... the innermost call that is open, and its callee's name
ccl_rc_call_around(St, N) :- reverse(St, Rs), ccl_rc_call_open(Rs, 0, R), append(_, [tok(p, '(', _), tok(id, N, _)|R1], Rs), R1 == R, !.
%% ... a break or a continue in no loop is no statement, and what follows it one of its own (clang's ActOnBreakStmt), `break 3;' (1.6.214)
ccl_rc_no_loop(M, Ts0) :- memberchk(M-Kw, ['expected \';\' after break statement'-break, 'expected \';\' after continue statement'-continue]), \+ ( member(tok(kw, W, _), Ts0), memberchk(W, [for, while, do]) ), \+ ( Kw == break, memberchk(tok(kw, switch, _), Ts0) ).
%% ... A CALL WHOSE ARGUMENTS NAME WHAT NOTHING DECLARES IS LEFT WITH NO WORD OF ITS `)' (1.6.214; clang's ParseExpressionList fails, and the parser skips to the bracket)
ccl_rc_args_bad(M, Ts0) :- M == 'expected \')\'', nb_getval('$dr_syn_left', K), integer(K), length(Ts0, N), P is N - K, P > 0, length(Pre0, P), append(Pre0, [T|_], Ts0), ( T = tok(p, ';', _) -> Pre = Pre0 ; append(Pre0, [T], Pre) ), reverse(Pre, Rs), ccl_rc_call_open(Rs, 0, Rs1), Rs1 = [_|_], reverse(Rs1, Pre1), append(Pre1, [_|As], Pre), ccl_rc_unknown_ids(As, none, Pre1, Us), ccl_rc_bad_ids(Us).
ccl_rc_args_bad(M, Ts0) :- M == 'expected \')\'', nb_getval('$dr_syn_left', K), integer(K), length(Ts0, N), P is N - K, P > 0, length(Pre0, P), append(Pre0, [T0|R0], Ts0), ( T0 = tok(p, _, _) -> Pre = Pre0, T = T0 ; append(Pre0, [T0], Pre), R0 = [T|_] ), ccl_rc_open_group(Pre, Pre1, Kd, In), ( T = tok(p, ';', _) -> memberchk(Kd, [group, cond]) ; Kd == cond ), \+ ( \+ ccl_lang(cpp), last(Pre1, tok(kw, Wt, _)), dr_syn_type_word(Wt) ), ccl_rc_uncall(In, In1), ccl_rc_unknown_ids(In1, none, Pre1, Us0), exclude(ccl_rc_declared_in(In1), Us0, Us), ccl_rc_bad_ids(Us),
    \+ ( T = tok(p, ';', _), ccl_rc_lhs_kept(In1, Pre1) ).   % ... and a group's, `int k = (zz;', and a condition's
%% ... an operator whose right operand is refused is its left one (clang's ParseRHSOfBinaryExpression): `(x + zz;' wants its `)', and `(x + zz + 1;' does not. A call's arguments leave its value
ccl_rc_declared_in(In, u(N, _, _)) :- append(_, [P, tok(id, N, _)|_], In), ( P = tok(kw, W, _), dr_syn_type_word(W) ; P = tok(id, _, _) ), !.   % (a for's own variable)
ccl_rc_uncall([V, tok(p, '(', L)|Ts], [V, tok(p, '(', L)|Us]) :- V = tok(id, _, _), ccl_rc_to_close(Ts, ')', 0, R), !, ccl_rc_uncall(R, Us).
ccl_rc_uncall([T|Ts], [T|Us]) :- ccl_rc_uncall(Ts, Us).
ccl_rc_uncall([], []).
ccl_rc_lhs_kept(In, Pre1) :- reverse(In, Rs), ccl_rc_last_op(Rs, 0, Ra), reverse(Ra, A), ccl_rc_unknown_ids(A, none, Pre1, Us), \+ ccl_rc_bad_ids(Us).
ccl_rc_last_op([T|Rs], D, R) :- ( T = tok(p, X, _), memberchk(X, [')', ']', '}']) -> D1 is D + 1, ccl_rc_last_op(Rs, D1, R) ; T = tok(p, X, _), memberchk(X, ['(', '[', '{']) -> D > 0, D1 is D - 1, ccl_rc_last_op(Rs, D1, R)
    ; D =:= 0, T = tok(p, X, _), ( dr_syn_binop(X) -> true ; memberchk(X, ['*', '&', '>', '>>', ',', '?', ':']) ), Rs = [V|_], ccl_rc_value_end(V) -> R = Rs ; ccl_rc_last_op(Rs, D, R) ).
%% the innermost `(' that is open before the stop: what stands up to it, its kind and what it holds
ccl_rc_open_group(Pre, Pre1, Kd, In) :- reverse(Pre, Rs), ccl_rc_innermost(Rs, 0, [tok(p, '(', LO)|Rs1]), Rs1 = [P|_], reverse(Rs1, Pre1), append(Pre1, [tok(p, '(', LO)|In], Pre), ( P = tok(kw, W, _), memberchk(W, [if, while, switch, for]) -> Kd = cond ; P = tok(id, _, _) -> Kd = call ; ccl_rc_value_end(P) -> Kd = call ; Kd = group ).
%% ... the names that leave an expression no value: C's call of what nothing declares has one
ccl_rc_bad_ids(Us) :- memberchk(u(_, _, use), Us).
ccl_rc_in_bracket(St) :- reverse(St, Rs), ccl_rc_innermost(Rs, 0, [tok(p, X, _)|_]), X \== '{'.
%% ... the innermost open bracket of tokens read backwards, and what stands before it
ccl_rc_innermost([T|Rs], D, R) :- ( T = tok(p, X, _), memberchk(X, [')', ']', '}']) -> D1 is D + 1, ccl_rc_innermost(Rs, D1, R) ; T = tok(p, X, _), memberchk(X, ['(', '[', '{']) -> ( D =:= 0 -> R = [T|Rs] ; D1 is D - 1, ccl_rc_innermost(Rs, D1, R) ) ; ccl_rc_innermost(Rs, D, R) ).
ccl_rc_value_end(tok(K, X, _)) :- ( K == id -> true ; dr_syn_lit(K) -> true ; K == p, memberchk(X, [')', ']']) ), !.
ccl_rc_goes_out([T|Rs], D, L) :-
    (   T = tok(p, X, _), memberchk(X, [')', ']', '}']) -> D1 is D + 1, ccl_rc_goes_out(Rs, D1, L)
    ;   T = tok(p, X, _), memberchk(X, ['(', '[', '{']), D > 0 -> D1 is D - 1, ccl_rc_goes_out(Rs, D1, L)
    ;   D > 0 -> ccl_rc_goes_out(Rs, D, L)
    ;   T = tok(p, '(', LO) -> Rs = [P|_], \+ ccl_rc_value_end(P), P \= tok(kw, for, _), \+ ( ccl_lang(cpp), P = tok(kw, W, _), memberchk(W, [if, switch]) ), nb_getval('$ccl_file', F), ccl_rc_also(L, 'expected \')\'', [note(F, LO, ['to match this ''(''' ])]), ccl_rc_goes_out(Rs, 0, L)
    ;   T = tok(p, '[', LO) -> nb_getval('$ccl_file', F), ccl_rc_also(L, 'expected \']\'', [note(F, LO, ['to match this ''[''' ])]), ccl_rc_goes_out(Rs, 0, L)
    ;   T = tok(p, X, _), memberchk(X, [';', '{', '}']) -> true
    ;   ccl_rc_goes_out(Rs, 0, L) ).
%% ... the names of a statement that stand in a call's parentheses: the call is an expression to clang whatever they are, `f(zq) 4;' (1.6.214)
ccl_rc_in_args([], _, _, []).
ccl_rc_in_args([T|Ts], Pv, D, As) :- ( T = tok(p, '(', _) -> ( nonvar(Pv), Pv = tok(id, _, _) -> D1 = [call|D] ; D1 = [grp|D] ), As = As1 ; T = tok(p, ')', _) -> ( D = [_|D1] -> true ; D1 = [] ), As = As1 ; T = tok(id, N, _), memberchk(call, D) -> D1 = D, As = [N|As1] ; D1 = D, As = As1 ), ccl_rc_in_args(Ts, T, D1, As1).
%% a fold that two readings of an enumerator's value noted is one
ccl_rc_warns_once(warns(Ws0, F), warns(Ws, F)) :- !, list_to_set(Ws0, Ws).
ccl_rc_warns_once(W, W).
ccl_rc_soft_words(Ws, L) :- ccl_rc_line_words(Ws, [], none, Gs), ( Gs = [_, _|_] -> forall(member(G-GL, Gs), ccl_soft(error(said(G), where(file, line(GL))))) ; ccl_soft(error(said(Ws), where(file, line(L)))) ).
ccl_rc_line_words([], Rs, L, Gs) :- ( Rs == [] -> Gs = [] ; reverse(Rs, G), Gs = [G-L] ).
ccl_rc_line_words([W|Ws], Rs, L, Gs) :- ( W = err(_, L1, _, _), integer(L1), L \== none, L1 =\= L -> reverse(Rs, Rs0), ccl_rc_lead(Rs, [], Ld, Rs2), ( Ld == [] -> G = Rs0 ; reverse(Rs2, G) ), Gs = [G-L|Gs1], reverse(Ld, Ld1), ccl_rc_line_words(Ws, [W|Ld1], L1, Gs1)
    ; ( W = err(_, L1, _, _) -> L2 = L1 ; L2 = L ), ccl_rc_line_words(Ws, [W|Rs], L2, Gs) ).
%% the warnings right before the next line's error are its line's
ccl_rc_lead([warns(X, F)|Rs], A, Ld, R) :- !, ccl_rc_lead(Rs, [warns(X, F)|A], Ld, R).
ccl_rc_lead(Rs, A, A, Rs).
ccl_rc_unworded(Ts0) :- nb_getval('$ccl_file', F), Ts0 = [tok(_, _, L0)|_], ccl_farthest(Far), nb_setval('$ccl_stuck', Ts0), dr_collect(F, error(syntax_error(cicilang_ast(F, line(L0), near(Far))), cicilang_ast(F, none)), Ws),
    \+ ( memberchk(err(_, _, _, Ps), Ws), catch(dr_parts_text(Ps, M), _, fail), \+ sub_atom(M, 0, _, _, 'syntax error') ).
%% THE TOKENS THAT THE PARSE GOES ON WITH after the words M, whose place is K tokens before the end: clang's parser, a form each
ccl_rc_fix(M, _, Ts0, Ts) :- ccl_rc_enum_said(M), append(Pre, [tok(kw, enum, L)|R0], Ts0), !, ccl_rc_enum(R0, R), append(Pre, [tok(kw, enum, L)|R], Ts).   % an enumerator's value left out
ccl_rc_fix(M, _, [tok(p, '}', _)|Ts], Ts) :- atom(M), sub_atom(M, 0, _, _, 'extraneous closing brace'), !.
ccl_rc_fix(M, _, [tok(id, _, _), T|Ts], [T|Ts]) :- atom(M), sub_atom(M, 0, _, _, 'unknown type name'), ccl_rc_decl_word(T), !.   % `x int f(void) { ... }': the name alone (1.6.214)
%% ... a function defined in a block is its declaration and the block goes on (1.6.199; clang's SkipMalformedDecl after it): each such
%% definition has its error, and the end of the file with the block open its own
ccl_rc_fix(M, _, Ts0, Ts) :- M == 'function definition is not allowed here', ccl_rc_fndef(Ts0, [], [], Ts), !, nb_setval('$ccl_rc_last', none).
%% ... a type in a call's place whose `)' an operand follows, `k = 3' and `(void) q;' on the next line: the call is left out, its `;' is an error too, and the operand's statement stands (1.6.214)
ccl_rc_fix(M, K, Ts0, Ts) :- M == 'expected expression', integer(K), ccl_lang(c), length(Ts0, N), P is N - K, P > 0, length(Pre, P), append(Pre, Ft0, Ts0), ( Ft0 = [tok(p, '(', _)|Ft] -> Prh = Pre ; Ft = Ft0, append(Prh, [tok(p, '(', _)], Pre) ), \+ ( last(Prh, tok(kw, Wh0, _)), memberchk(Wh0, [if, while, switch, for]) ), Ft = [tok(kw, _, _)|_], ccl_rc_to_close(Ft, ')', 0, [tok(p, ')', Lc), T|R]), ( T = tok(id, _, _) ; T = tok(Kt, _, _), dr_syn_lit(Kt) ),
    ccl_rc_stray_start(Pre, Pre1, _), nb_getval('$ccl_soft', [error(said(Ws), Wh)|Es]), memberchk(err(F, _, Kd, _), Ws), !, append(Ws, [err(F, Lc, Kd, ['expected \';\' after expression'])], Ws1), nb_setval('$ccl_soft', [error(said(Ws1), Wh)|Es]), append(Pre1, [T|R], Ts).
ccl_rc_fix(M, K, Ts0, Ts) :- atom(M), integer(K), nb_current('$dr_stray', K), length(Ts0, N), P is N - K, P >= 0, length(Pre, P), append(Pre, [_|R], Ts0), ccl_rc_stray(M, R, Pre, Ts), !.
ccl_rc_fix(M, K, Ts0, Ts) :- atom(M), integer(K), length(Ts0, N), P is N - K, P >= 0, length(Pre, P), append(Pre, Fault, Ts0), ccl_rc_at(M, Fault, Pre, Ts), !.
%% ... A STATEMENT OF A BLOCK THAT NO FORM PUTS RIGHT IS LEFT OUT ALONE (1.6.214; clang's parser skips an invalid statement up to its `;'), at the stop's token, or, where the reader
%% threw its refusal, at the last value of the refusal's line: `gf(1,);' took the rest of its function with it, whose errors were not said
ccl_rc_fix(M, K, Ts0, Ts) :- atom(M), integer(K), \+ sub_atom(M, 0, _, _, 'syntax error'), length(Ts0, N), P is N - K, P > 0, length(Pre, P), append(Pre, Ft, Ts0), ccl_rc_drop(Pre, Ft, Ts), !.
ccl_rc_fix(none, _, Ts0, Ts) :- nb_getval('$ccl_rc_threw', yes), nb_getval('$ccl_soft', [error(refusal(_, _), Prev)|_]), nonvar(Prev), Prev = stop_at(K), ccl_rc_to_fault(K, Ts0, Pre), append(Pre, Ft, Ts0), Ft = [_|_], ccl_rc_drop(Pre, Ft, Ts), !, nb_setval('$ccl_rc_again', out).   % ... a refusal that says its token (1.6.287)
ccl_rc_fix(none, _, Ts0, Ts) :- nb_getval('$ccl_rc_threw', yes), nb_getval('$ccl_soft', [E|_]), ( E = error(refusal(_, here(_, L)), _) -> true ; E = error(refusal2(_, _, here(_, L)), _) -> true ; E = error(said(Ws), _), memberchk(err(_, L, _, _), Ws) ), integer(L), ccl_rc_on_line(Ts0, L, Pre, Ft), ccl_rc_drop(Pre, Ft, Ts), !, nb_setval('$ccl_rc_again', out).
%% ... a stop in clang's words that no form tells, in a function's body: its statement is left out up to the `;', as clang's parser skips (1.6.214); the whole body was left out, and every later word of the function with it
ccl_rc_fix(M, K, Ts0, Ts) :- atom(M), M \== none, ccl_rc_to_fault(K, Ts0, Pre), length(Pre, P), length(Ts0, N), P < N, append(Pre, Z, Ts0), ccl_rc_stmt_start(Pre, Pre1, St), St \== [], Pre1 = [_, _|_], last(Pre1, tok(p, X, _)), memberchk(X, [';', '{', '}']), \+ ccl_rc_in_record(Pre), ccl_rc_in_body(Pre1), !,
    ( ccl_rc_declares(St) -> ccl_rc_names(St) ; true ), ccl_rc_to_semi(Z, R1), append(Pre1, R1, Ts), ccl_rc_past_at(R1).
ccl_rc_fix(_, _, Ts0, Ts) :- ccl_rc_leave(Ts0, Ts).
%% ... a condition of no value is a name whose uses say nothing, and its statement stands
ccl_rc_drop(Pre, [T|R], Ts) :- ccl_rc_whole(Pre, Pre1, St), ccl_rc_block_open(Pre1), T = tok(_, _, L),
    (   St = [K, O|In], K = tok(kw, W, _), memberchk(W, [if, while, switch]), O = tok(p, '(', _), ccl_rc_depth(In, 0, D0), ccl_rc_to_close_at([T|R], D0, R1) -> ccl_rc_names([tok(id, '$rc_num', L)]), append(Pre1, [K, O, tok(id, '$rc_num', L), tok(p, ')', L)|R1], Ts)
    ;   ( ccl_rc_declares(St) -> ccl_rc_names(St) ; true ), ( memberchk(T, [tok(p, ';', _), tok(p, '{', _)]) -> ccl_rc_to_semi([T|R], R1) ; ccl_rc_to_semi(R, R1) ), ( R1 = [tok(p, ';', _)|R2] -> true ; R2 = R1 ), append(Pre1, [tok(p, ';', L)|R2], Ts) ).
%% ... past the `)' that closes the D0 open ones and the one around them
ccl_rc_to_close_at([T|Ts], D, R) :- ( T = tok(p, X, _), memberchk(X, [';', '{', '}']) -> fail ; T = tok(p, '(', _) -> D1 is D + 1, ccl_rc_to_close_at(Ts, D1, R) ; T = tok(p, ')', _) -> ( D =:= 0 -> R = Ts ; D1 is D - 1, ccl_rc_to_close_at(Ts, D1, R) ) ; ccl_rc_to_close_at(Ts, D, R) ).
%% ... the last token of a value on the line
ccl_rc_on_line(Ts0, L, Pre, [T|R]) :- findall(I, ( nth0(I, Ts0, T0), ccl_rc_line_value(T0, L) ), Is), last(Is, I), length(Pre, I), append(Pre, [T|R], Ts0).
ccl_rc_line_value(tok(K, X, L0), L) :- L0 == L, \+ ( K == p, memberchk(X, [';', ')', '}', '{', ']']) ).
%% ... the whole statement that the tokens end in, a for's from its word on; and the innermost brace that they leave open is a block's
ccl_rc_whole(Pre, Pre1, St) :- ccl_rc_stmt_start(Pre, P1, S1), reverse(P1, Rs), ( ccl_rc_unclosed(Rs, 0, Bs) -> reverse(Bs, P2), ccl_rc_whole(P2, Pre1, S2), append(P2, S3, P1), append([S2, S3, S1], St) ; Pre1 = P1, St = S1 ).
ccl_rc_unclosed([tok(p, P, _)|Rs], D, Bs) :- memberchk(P, ['(', '[', '{', ')', ']', '}']), !, ( memberchk(P, [')', ']', '}']) -> D1 is D + 1, ccl_rc_unclosed(Rs, D1, Bs) ; D > 0 -> D1 is D - 1, ccl_rc_unclosed(Rs, D1, Bs) ; ( P \== '{' -> true ; Rs = [T|_], \+ ccl_rc_before_block(T) ), Bs = Rs ).
ccl_rc_unclosed([_|Rs], D, Bs) :- ccl_rc_unclosed(Rs, D, Bs).
ccl_rc_block_open(Pre) :- reverse(Pre, Rs), ccl_rc_open_brace(Rs, 0, [T|_]), ccl_rc_before_block(T).
ccl_rc_before_block(T) :- ( T = tok(p, P, _) -> memberchk(P, [')', ';', '{', '}', ':']) ; T = tok(_, W, _), memberchk(W, [else, do, try, const, noexcept, override, final]) ).
ccl_rc_open_brace([tok(p, P, _)|Rs], D, Bs) :- memberchk(P, ['{', '}']), !, ( P == '}' -> D1 is D + 1, ccl_rc_open_brace(Rs, D1, Bs) ; D > 0 -> D1 is D - 1, ccl_rc_open_brace(Rs, D1, Bs) ; Bs = Rs ).
ccl_rc_open_brace([_|Rs], D, Bs) :- ccl_rc_open_brace(Rs, D, Bs).
ccl_rc_fndef([T|Ts], St, Hd, [T|Out]) :- T = tok(p, P, _), memberchk(P, [';', '{', '}']), !,
    ( P == '{' -> ( dr_fd_nonblock(Hd) -> St1 = [o|St] ; St1 = [b|St] ) ; P == '}' -> ( St = [_|St1] -> true ; St1 = [] ) ; St1 = St ),
    ( St1 = [b|_], dr_fd_head(Ts, _) -> append(H, [tok(p, '{', L0)|R], Ts), !, ( ccl_rc_block(R, 1, R1) -> true ; R1 = [] ), ( append(B, R1, R), last(B, tok(_, _, L)) -> true ; L = L0 ), ( select(tok(kw, static, _), H, H1) -> true ; H1 = H ), append(H1, [tok(p, ';', L)|R1], Out) ; ccl_rc_fndef(Ts, St1, [], Out) ).
ccl_rc_fndef([T|Ts], St, Hd, [T|Out]) :- ccl_rc_fndef(Ts, St, [T|Hd], Out).
%% A TOKEN THAT FITS NO PLACE (1.6.204, dr_stray_stop/5), left out as clang's parser skips it: to the `)' or the `]' that closes what
%% it stands in; after an expression a `;' is put in and the token begins the next statement, `expected expression'; a declaration
%% ends before it, or before its `=', a return's and any other statement goes, a call's too, each up to its `;'
ccl_rc_stray(M, R, Pre, Ts) :- M == 'expected \']\'', !, ccl_rc_bracket(R, Pre, Ts).
ccl_rc_stray(M, R, Pre, Ts) :- M == 'expected \')\'', !, ccl_rc_stray_start(Pre, Pre1, St),
    ( St = [tok(kw, W, _), tok(p, '(', _)|In], memberchk(W, [if, while, switch]), ccl_rc_depth(In, 0, 0) -> ccl_rc_to_close(R, ')', 0, R1), append(Pre, R1, Ts)
    ; ccl_rc_declares(St), \+ memberchk(tok(p, '=', _), St) -> ccl_rc_stray_param(R, Pre, Ts)
    ; Pre1 \== [], \+ ccl_rc_declares(St), ccl_rc_past_semi(R, R1), last(Pre, tok(_, _, L)), append(Pre1, [tok(p, ';', L)|R1], Ts) ).
ccl_rc_stray(M, R, Pre, Ts) :- memberchk(M, ['expected \';\' after expression', 'expected \';\' after struct', 'expected \';\' after union', 'expected \';\' after enum']), !, last(Pre, tok(_, _, L)), nb_setval('$ccl_rc_last', none), append(Pre, [tok(p, ';', L), tok(other, 0, L)|R], Ts).
ccl_rc_stray(M, R, Pre, Ts) :- ( sub_atom(M, 0, _, _, 'expected \';\'') ; sub_atom(M, 0, _, _, 'expected function body') ), !, ccl_rc_past_semi(R, R1), last(Pre, tok(_, _, L)), append(Pre, [tok(p, ';', L)|R1], Ts).
ccl_rc_stray(M, R, Pre, Ts) :- sub_atom(M, 0, _, _, 'expected \':\' after'), !, last(Pre, tok(_, _, L)), nb_setval('$ccl_rc_last', none), append(Pre, [tok(p, ':', L), tok(other, 0, L)|R], Ts).
ccl_rc_stray(M, R, Pre, Ts) :- memberchk(M, ['expected expression', 'expected \':\'', 'expected \'}\'', 'expected identifier or \'(\'', 'expected unqualified-id']), ccl_rc_stray_start(Pre, Pre1, St), ccl_rc_stray_rest(St, R, R1),
    (   Pre1 == [], \+ ( append(D, [tok(p, '=', _)|_], St), \+ append(_, [tok(p, '[', _), tok(p, ']', _)|_], D) ) -> ccl_rc_names(St), Ts = R1
    ;   append(D, [tok(p, '=', L)|_], St), ccl_rc_declares(D), \+ append(_, [tok(p, '[', _), tok(p, ']', _)|_], D) -> append(Pre1, D, P2), append(P2, [tok(p, ';', L)|R1], Ts)
    ;   last(Pre, tok(_, _, L)), ( ccl_rc_declares(St) -> ccl_rc_names(St) ; true ), append(Pre1, [tok(p, ';', L)|R1], Ts) ).
ccl_rc_stray(M, R, Pre, Ts) :- M == 'expected identifier', last(Pre, tok(kw, goto, L)), !, ccl_rc_stmt_start(Pre, Pre1, _), nb_setval('$ccl_rc_last', none), append(Pre1, [tok(p, ';', L), tok(other, 0, L)|R], Ts).
ccl_rc_stray(M, R, Pre, Ts) :- M == 'expected parameter declarator', !, ccl_rc_stray_param(R, Pre, Ts).
ccl_rc_stray(M, R, Pre, Ts) :- ( sub_atom(M, 0, _, _, 'expected \'}\' or') ; sub_atom(M, 0, _, _, 'expected \'= constant') ), !, ccl_rc_to_sep(R, R1), append(Pre, R1, Ts).
ccl_rc_stray(M, R, Pre, Ts) :- ( M == 'type name requires a specifier or qualifier' ; sub_atom(M, 0, _, _, 'expected member name') ), !, ccl_rc_stmt_start(Pre, Pre1, _), ccl_rc_past_semi(R, R1), append(Pre1, R1, Ts).
%% ... a bound goes on at its `]', and a subscript's statement goes, whose value is none
ccl_rc_bracket(R, Pre, Ts) :- ccl_rc_stray_start(Pre, Pre1, St), ( ccl_rc_declares(St), \+ memberchk(tok(p, '=', _), St) -> ( ccl_rc_to_close(R, ']', 0, R1) -> true ; ccl_rc_to_semi(R, R0), last(Pre, tok(_, _, L0)), R1 = [tok(p, ']', L0)|R0] ), append(Pre, R1, Ts)   % ... or up to the `;', `char q[3 @;' (1.6.214)
    ;   ccl_rc_stray_rest(St, R, R1), last(Pre, tok(_, _, L)), ( ccl_rc_declares(St), append(D, [tok(p, '=', _)|_], St) -> append(Pre1, D, P2) ; P2 = Pre1 ), append(P2, [tok(p, ';', L)|R1], Ts) ).
%% ... a parameter list goes on at its `)', less a `,' before the token
ccl_rc_stray_param(R, Pre, Ts) :- ccl_rc_to_close(R, ')', 0, R1), ( append(P1, [tok(p, ',', _)], Pre) -> true ; P1 = Pre ), append(P1, R1, Ts).
%% ... the tokens past the statement's `;', out of an initializer's braces
ccl_rc_stray_rest(St, R, R1) :- findall(X, ( member(tok(p, P, _), St), ( P == '{' -> X = 1 ; P == '}' -> X = -1 ) ), Xs), sum_list(Xs, D), ( D > 0, ccl_rc_block(R, D, R0) -> true ; R0 = R ), ccl_rc_past_semi(R0, R1).
ccl_rc_to_sep([T|Ts], R) :- ( T = tok(p, X, _), memberchk(X, [',', '}']) -> R = [T|Ts] ; ccl_rc_to_sep(Ts, R) ).
%% ... the statement's start, a conditional's `:' no label's and an initializer's brace no block's
ccl_rc_stray_start(Pre, Pre1, St) :- ccl_rc_stmt_start(Pre, P1, S1), ( append(P2, [tok(p, ':', L)], P1), ccl_rc_stray_start(P2, P3, S3), memberchk(tok(p, '?', _), S3) -> Pre1 = P3, append(S3, [tok(p, ':', L)|S1], St)
    ;   append(P2, [tok(p, '{', L)], P1), last(P2, tok(p, X, _)), memberchk(X, ['=', '{', ',']), ccl_rc_stray_start(P2, P3, S3), memberchk(tok(p, '=', _), S3) -> Pre1 = P3, append(S3, [tok(p, '{', L)|S1], St)
    ;   Pre1 = P1, St = S1 ).
ccl_rc_to_close([T|Ts], C, D, R) :- ( T = tok(p, C, _), D =:= 0 -> R = [T|Ts] ; T = tok(p, X, _), memberchk(X, [';', '{', '}']) -> fail ; ccl_rc_depth([T], D, D1), ccl_rc_to_close(Ts, C, D1, R) ).
ccl_rc_no_block('templates can only be declared in namespace or class scope', template).
ccl_rc_no_block('function definition is not allowed here', template).
ccl_rc_no_block('expected \'<\' after \'template\'', template).
ccl_rc_no_block('namespaces can only be defined in global or namespace scope', W) :- memberchk(W, [namespace, inline]).
ccl_rc_no_block('expected expression', W) :- memberchk(W, [public, private, protected]).
%% ... past the first braces
ccl_rc_past_body(R, R1) :- append(_, [tok(p, '{', _)|R0], R), !, ( ccl_rc_block(R0, 1, R1) -> true ; R1 = [] ).
ccl_rc_past_semi(R, R1) :- ccl_rc_to_semi(R, R0), ( R0 = [tok(p, ';', _)|R1] -> true ; R1 = R0 ).
%% a `;' that is missing: put in before the next statement; what follows a declarator that begins no declaration is left out
%% ... A JUMP'S: clang skips to the next `;' or `}' (ParseStatementOrDeclaration's SkipUntil), so that the next statement is no statement (1.6.196)
%% ... A `)' THAT A DECLARATION'S INITIALIZER, A RETURN'S VALUE, A CONDITION OR A GROUP WANTS BEFORE ITS `;' (1.6.214): put where the second value stands, `if (f(n) n = 2;', else before the `;';
%% where the group names what nothing declares the value is none, `int k = foo(zz;'
ccl_rc_at(M, [tok(p, ';', L)|R], Pre, Ts) :- M == 'expected \')\'', ccl_rc_stray_start(Pre, Pre1, St), Pre1 = [_|_], ccl_rc_in_body(Pre1), ccl_rc_open_group(Pre, Pre2, Kd, In), last(In, Vz), ccl_rc_value_end(Vz), \+ ( Kd == group, In = [Tz|_], ccl_rc_type_first(Tz) ), ( ccl_rc_declares(St), \+ ( ccl_lang(cpp), St = [_, tok(p, '(', _)|_] ) -> once(append(Hz, [tok(p, '=', _)|_], St)), append(Pre1, Hz, Pz), append(Pz, [_|_], Pre2) ; Kd == cond -> true ; Kd == group -> true ; St = [tok(kw, return, _)|_] ), !,
    ccl_rc_unknown_ids(In, none, Pre2, Us0),
    (   ( Kd == call -> true ; Kd == group, ccl_rc_bad_ids(Us0) ) -> ccl_rc_unknown_ids(St, none, Pre1, Us), ccl_rc_name_stmts(Us, Ns), ccl_rc_names([tok(id, '$rc_val', L)]), V = [tok(id, '$rc_val', L)],
        ( St = [T0|_], T0 = tok(kw, return, _) -> S1 = [T0|V] ; ccl_rc_declares(St), append(Hd, [tok(p, '=', LE)|_], St) -> append(Hd, [tok(p, '=', LE)|V], S1) ; S1 = [] ), append([Pre1, Ns, S1, [tok(p, ';', L)|R]], Ts)
    ;   ccl_rc_second_value(In, 0, In1, In2) -> append(Pre2, [_|In], Pre), append(Pre2, [O|_], Pre), append([Pre2, [O|In1], [tok(p, ')', L)|In2], [tok(p, ';', L)|R]], Ts)
    ;   append(Pre, [tok(p, ')', L), tok(p, ';', L)|R], Ts) ), ccl_rc_past_at(R).
%% ... A FOR'S SECOND TYPE (1.6.214; clang's ParseForStatement): after a comma its declaration ends, what follows is the condition, and the condition the step, so that the step stands
%% after the loop: `for (int i = 0, int j = 1; i < 2; i++) { ... }' leaves `i++' out of i's scope, and the statement's body goes with the rest up to the next `;'
%% ... a declaration that no block has is left out whole (1.6.214; clang's SkipUntil), a function's and a namespace's to the end of its braces, and a name with a scope is none that the block knows
ccl_rc_at(M, [T|R], Pre, Ts) :- T = tok(_, W, _), ccl_rc_no_block(M, W), !, ( M == 'function definition is not allowed here' -> ccl_rc_past_body(R, R1), nb_setval('$ccl_rc_last', none) ; memberchk(W, [namespace, inline]) -> ccl_rc_past_body(R, R1) ; ccl_rc_past_semi(R, R1) ), append(Pre, R1, Ts).
ccl_rc_at(M, [T|R], Pre, Ts) :- T = tok(id, _, _), R = [tok(p, '::', _)|_], atom(M), ( M == 'function definition is not allowed here' -> ccl_rc_past_body(R, R1), nb_setval('$ccl_rc_last', none) ; member(W, ['definition or redeclaration of \'', 'use of undeclared identifier \'']), sub_atom(M, 0, _, _, W), ccl_rc_past_semi(R, R1), ccl_rc_to_semi(R, R2), append(Rn, R2, R), ccl_rc_names(Rn) ),
    ccl_rc_stmt_start(Pre, Pre1, _), !, append(Pre1, R1, Ts).
ccl_rc_at(M, [tok(p, ',', _), T|R], Pre, Ts) :- memberchk(M, ['expected identifier or \'(\'', 'expected unqualified-id']), reverse(Pre, Rs), ccl_rc_innermost(Rs, 0, [tok(p, '(', LO), tok(kw, for, _)|Rp]), T = tok(_, _, L),
    ccl_rc_part(R, ';', B, [_|R1]), ccl_rc_part(R1, ';', C, [tok(p, ';', L2)|R2]), ccl_rc_part(R2, ')', D, [tok(p, ')', L3)|R3]), !, reverse(Rp, P1), length(P1, N1), length(P2, N1), append(P2, [_, _|A], Pre), nb_getval('$ccl_file', F),
    ccl_rc_also(L, 'expected \';\' in \'for\' statement specifier'), ( ccl_lang(cpp) -> true ; ccl_rc_also(L, 'expected expression') ), ccl_rc_also_later(L2, 'expected \')\'', [note(F, LO, ['to match this ''(''' ])]),
    append([A, [tok(p, ',', L)], B], AB), findall(Nm, ( append(_, [tok(id, Nm, _), tok(p, Q, _)|_], AB), memberchk(Q, ['=', ',']) ), Ns), ( ( member(tok(id, Nd, _), D), memberchk(Nd, Ns) ; ccl_rc_unknown_ids(D, none, P1, [_|_]) ) -> true ; ( D == [] -> true ; ccl_rc_also(L3, 'expected \';\' after expression') ), ccl_rc_also(L3, 'expected expression') ),
    ccl_rc_past_semi(R3, R4), append([P1, [tok(p, '{', LO)|A], [tok(p, ';', L)|C], [tok(p, ';', L2), tok(p, '}', L2)|D], [tok(p, ';', L3)|R4]], Ts), ccl_rc_past_at(R4).
%% ... a type's word among a list's items, `{ int }' and `{ 1, int }' (1.6.214): the item has no value, and the list goes on
ccl_rc_at(M, [V, T|R], Pre, Ts) :- M == 'expected \'(\' for function-style cast or type construction', V = tok(p, Vo, _), memberchk(Vo, ['{', ',']), T = tok(kw, _, L), dr_syn_past_type([T|R], N), N = tok(p, C, _), memberchk(C, ['}', ',']), !, once(append(_, [N|R1], R)),
    ccl_rc_names([tok(id, '$rc_val', L)]), append(Pre, [V, tok(id, '$rc_val', L), N|R1], Ts), ccl_rc_past_at(R1).
ccl_rc_at(M, [V, T|R], Pre, Ts) :- memberchk(M, ['expected expression', 'expected \'(\' for function-style cast or type construction']), V = tok(p, ';', _), T = tok(kw, W, LT), dr_syn_type_word(W), reverse(Pre, Rs), ccl_rc_innermost(Rs, 0, [tok(p, '(', LO), tok(kw, for, _)|_]), !,
    ( ccl_rc_part([T|R], ';', _, R1) -> true ; ccl_rc_to_close([T|R], ')', 0, R1), nb_getval('$ccl_file', F), ( ccl_lang(cpp), R = [tok(_, _, L)|_] -> true ; L = LT ), ccl_rc_also(L, 'expected \')\'', [note(F, LO, ['to match this ''(''' ])]) ), append(Pre, [V|R1], Ts), ccl_rc_past_at(R1).
ccl_rc_at(M, [_, tok(p, ':', _)|R], Pre, Ts) :- M == 'expected identifier or \'(\'', \+ ccl_lang(cpp), append(Pre1, [tok(kw, K, _)], Pre), memberchk(K, [struct, union]), !, ccl_rc_past_semi(R, R1), append(Pre1, R1, Ts), ccl_rc_past_at(R1).   % C++'s base clause in C (1.6.214)
ccl_rc_at(M, [tok(p, ',', LC), T|R], Pre, Ts) :- M == 'expected \';\' at end of declaration', T = tok(_, _, LT), LT > LC, !, append(Pre, [tok(p, ';', LC), T|R], Ts), ccl_rc_past_at([T|R]).   % a declaration's comma that was a `;' (1.6.214)
ccl_rc_at(M, [tok(p, ',', LC), T|R], Pre, Ts) :- memberchk(M, ['expected identifier or \'(\'', 'expected unqualified-id']), T = tok(kw, W, LT), ( ccl_rc_decl_word(T) -> Go = yes ; dr_syn_stmt_word(W), Go = no ), !,
    ( ccl_rc_in_body(Pre) -> W2 = 'expected \';\' at end of declaration' ; W2 = 'expected \';\' after top level declarator' ), ccl_rc_also(LT, W2),
    ( Go == yes -> append(Pre, [tok(p, ';', LC), T|R], Ts), ccl_rc_past_at([T|R]) ; ccl_rc_to_semi(R, R1), append(Pre, R1, Ts), ccl_rc_past_at(R1) ).
ccl_rc_at(M, [tok(p, ',', LC), T|R], Pre, Ts) :- M == 'expected member name or \';\' after declaration specifiers', \+ T = tok(p, ';', _), !,
    ( T = tok(p, '}', _) -> R1 = [T|R], ( ccl_lang(cpp) -> ccl_rc_also(LC, 'expected \';\' at end of declaration list') ; true ) ; ( ccl_lang(cpp) -> true ; ccl_rc_also(LC, 'expected \';\' at end of declaration list') ), ccl_rc_to_semi([T|R], R1) ), append(Pre, R1, Ts), ccl_rc_past_at(R1).
ccl_rc_at(M, [V|R], Pre, Ts) :- M == 'expected \';\' after expression', append(Pre, [V], Pre2), ccl_rc_stmt_start(Pre2, Pre1, St), ccl_rc_undeclared(St, none, Pre1), !, ccl_rc_jump_end(R, 0, R0), ( R0 == [] -> V = tok(_, _, LV), R1 = [tok(p, ';', LV)] ; R1 = R0 ), append(Pre, [V|R1], Ts).   % ... and an expression's of a name that nothing declares, which is no expression to clang (1.6.214)
ccl_rc_at(M, [tok(kw, return, L1), V|R], Pre, Ts) :- M == 'expected \';\' after return statement', V \= tok(p, _, _), !, ccl_rc_jump_end(R, L1, R1), append(Pre, [tok(kw, return, L1), V|R1], Ts).
ccl_rc_at(M, [V|R], Pre, Ts) :- append(Pre, [V|R], Ts0), ccl_rc_no_loop(M, Ts0), !, V = tok(_, _, L), append(Pre, [V, tok(p, ';', L)|R], Ts), ccl_rc_past_at(R).
ccl_rc_at(M, [V|R], Pre, Ts) :- memberchk(M, ['expected \';\' after return statement', 'expected \';\' after break statement', 'expected \';\' after continue statement', 'expected \';\' after goto statement']), \+ ( V = tok(p, C, _), memberchk(C, [')', ']']), R = [tok(p, ';', _)|_] ), !, V = tok(_, _, L), ccl_rc_jump_end(R, L, R1), append(Pre, [V|R1], Ts).
ccl_rc_at(M, [V, tok(p, '{', L)|R], Pre, Ts) :- M == 'expected \';\' in \'for\' statement specifier', V \= tok(p, ')', _), ccl_rc_in_for(Pre, LO), !, nb_getval('$ccl_file', F), ( ccl_rc_for_second(Pre) -> true ; ccl_rc_also(L, 'expected expression') ),
    ccl_rc_block(R, 1, R0), ccl_rc_to_semi(R0, R1), ( R1 = [tok(p, ';', _), tok(p, '}', LE)|_] -> ccl_rc_also(LE, 'expected expression'), ccl_rc_also(LE, 'expected \')\'', [note(F, LO, ['to match this ''('''])]), ccl_rc_also(LE, 'expected statement') ; true ),
    ( ccl_rc_for_second(Pre) -> Z = [V, tok(p, ';', L), tok(p, ')', L)|R1] ; Z = [V, tok(p, ';', L), tok(p, ';', L), tok(p, ')', L)|R1] ), append(Pre, Z, Ts), ccl_rc_past_at(R1).
ccl_rc_at(M, [tok(p, ')', L)|R], Pre, Ts) :- M == 'expected \';\' in \'for\' statement specifier', !, append(Pre, [tok(p, ';', L), tok(p, ')', L)|R], Ts), ccl_rc_past_at(R).
ccl_rc_at(M, [tok(p, ':', L)|R], Pre, Ts) :- M == 'expected \';\' in \'for\' statement specifier', !, append(Pre, [tok(p, ';', L), tok(p, ':', L)|R], Ts), ccl_rc_past_at([tok(p, ':', L)|R]).
ccl_rc_at(M, [tok(id, N, L), T|R], Pre, Ts) :- M == 'expected \';\' in \'for\' statement specifier', append(Pre0, [tok(p, ',', _)], Pre), ccl_rc_for_named(Pre0, N, L0), !,   % ... a declarator that the for's declaration has already, clang's error before the stop's
    nb_getval('$ccl_file', F), ccl_ref_note(F, L, ['redefinition of \'', N, '\''], [n(F, L0, ['previous definition is here'])]), atomic_list_concat(['redefinition of \'', N, '\''], W), nb_getval('$ccl_soft', Es), ( Es = [E|Es1] -> nb_setval('$ccl_soft', [E, error(refusal(W, here(F, L)), _)|Es1]) ; true ),
    ccl_rc_for_part(T, R, L, R1), append(Pre0, [tok(p, ';', L)|R1], Ts), ccl_rc_past_at(R1).
ccl_rc_at(M, [V, T|R], Pre, Ts) :- M == 'expected \';\' in \'for\' statement specifier', ccl_rc_for_second(Pre), ccl_rc_to_paren([T|R], 0, R1), !, R1 = [tok(_, _, L)|_], append(Pre, [V, tok(p, ';', L)|R1], Ts), ccl_rc_past_at(R1).
ccl_rc_at(M, [V, T|R], Pre, Ts) :- M == 'expected \';\' in \'for\' statement specifier', ccl_rc_for_second(Pre), ccl_rc_to_semi([T|R], R1), R1 = [tok(p, ';', _)|_], !, append(Pre, [V|R1], Ts), ccl_rc_past_at(R1).
%% ... C's `for (int x : arr)', C++'s head, is one of no condition and no step (1.6.214; clang's ParseForStatement skips to its bracket): the body and what follows it are read; the rest of the function was lost
ccl_rc_at(M, [V, tok(p, ':', L)|R], Pre, Ts) :- M == 'expected \';\' in \'for\' statement specifier', \+ ccl_lang(cpp), \+ ccl_rc_for_second(Pre), ccl_rc_to_close(R, ')', 0, R1), !, ccl_rc_also(L, 'expected expression'), append(Pre, [V, tok(p, ';', L), tok(p, ';', L)|R1], Ts), ccl_rc_past_at(R1).
ccl_rc_at(M, [V, T|R], Pre, Ts) :- M == 'expected \';\' in \'for\' statement specifier', !, V = tok(_, _, L), ccl_rc_for_part(T, R, L, R1), append(Pre, [V, tok(p, ';', L)|R1], Ts), ccl_rc_past_at(R1).   % ... whose part may begin with what begins none, `for (int i = 0, i < 3; ...)'
%% ... C's declaration where a statement stands (1.6.214): the statement is none, `if (c) int y = 2; else ...'
ccl_rc_at(M, [V, T|R], Pre, Ts) :- M == 'expected expression', T = tok(_, _, L), dr_syn_body_decl(V, T, R), ccl_rc_to_semi(R, R1), ( R1 = [tok(p, ';', _)|R2] -> true ; R2 = R1 ), !, append(Pre, [V, tok(p, '{', L), tok(p, '}', L)|R2], Ts), ccl_rc_past_at(R2).
%% ... a type and a name in parentheses where a statement begins, `(int i = 0;': a cast that nothing closes, of nothing (1.6.214)
%% ... a cast whose `)' is missing, `x = (int y;' (1.6.214): its operand is none, and the statement goes
ccl_rc_at(M, [tok(p, ';', L)|R], Pre, Ts) :- M == 'expected \')\'', ccl_rc_open_group(Pre, PreO, group, [T1|_]), ccl_rc_type_first(T1), \+ ( last(PreO, tok(_, WO, _)), memberchk(WO, [sizeof, '_Alignof', alignof, '__alignof__', '__alignof']) ), !, ccl_rc_also(L, 'expected expression'), ccl_rc_stray_start(Pre, Pre1, _), append(Pre1, R, Ts), ccl_rc_past_at(R).
%% ... an enumeration that nothing closes: clang looks for the next `,' or `}' of its depth, and at the file's end says that it is open (1.6.214)
ccl_rc_at(M, [V, T|R], Pre, []) :- M == 'expected \'}\' or \',\'', ccl_rc_enum_sep([T|R], []), last([V, T|R], tok(_, _, LE)), append(_, [tok(p, '{', LO)], P0), append(P0, P1, Pre), \+ memberchk(tok(p, '{', _), P1), !,
    nb_getval('$ccl_file', F), ccl_rc_also(LE, 'expected \'}\'', [note(F, LO, ['to match this ''{'''])]), ccl_rc_also(LE, 'expected \';\' after enum'), nb_setval('$ccl_rc_again', out).
%% ... a for's step of nothing, `++)', which clang says twice, and its declaration with no name, `for (int = 0; ...' (1.6.214)
%% ... A `}' WHERE AN OPERAND STANDS IS SKIPPED (1.6.218; clang's SkipUntil takes an unmatched bracket that is its first token), up to the `;' or the `}' after it: `f(1, }' leaves its block open
ccl_rc_at(M, [V, tok(p, '}', _)|R], Pre, Ts) :- M == 'expected expression', V = tok(p, X, _), ( memberchk(X, ['(', ',']) -> true ; dr_syn_binop(X) ), append(Pre, [V], Pre2), ccl_rc_in_bracket(Pre2), ccl_rc_stmt_start(Pre2, Pre1, St), St \== [], \+ ( nb_getval('$ccl_rc_eofn', NE), integer(NE), length(R, NR), NR < NE ), !, ccl_rc_to_semi(R, R0), ( R0 = [tok(p, ';', _)|R1] -> true ; R1 = R0 ), append(Pre1, R1, Ts), ccl_rc_past_at(R1).
%% ... C's declaration as a statement's body is no statement (1.6.218): it is left out up to its `;', which stands
ccl_rc_at(M, [V, T|R], Pre, Ts) :- M == 'expected expression', \+ ccl_lang(cpp), V = tok(_, X, _), memberchk(X, [')', else, do]), ( T = tok(id, N, _) -> R = [tok(id, _, _)|_], dr_syn_type_name(N) ; ccl_rc_decl_word(T) ), ccl_rc_to_semi(R, R1), R1 = [tok(p, ';', _)|_], !, append(Pre, [V|R1], Ts), ccl_rc_past_at(R1).
ccl_rc_at(M, [tok(p, Op, L), tok(p, ')', L1)|R], Pre, Ts) :- M == 'expected expression', memberchk(Op, ['++', '--']), ccl_rc_stmt_start(Pre, _, []), ccl_rc_for_second(Pre), append(P0, P1, Pre), append(_, [tok(kw, for, _), tok(p, '(', LO)], P0), \+ memberchk(tok(kw, for, _), P1), !,
    nb_getval('$ccl_file', F), ccl_rc_also(L, 'expected \')\'', [note(F, LO, ['to match this ''('''])]), append(Pre, [tok(p, ')', L1)|R], Ts), ccl_rc_past_at(R).
ccl_rc_at(M, [tok(kw, _, _), tok(p, '=', L)|R], Pre, Ts) :- M == 'expected identifier or \'(\'', append(_, [tok(kw, for, _), tok(p, '(', _)], Pre), !, ccl_rc_also(L, 'expected \';\' in \'for\' statement specifier'), ccl_rc_to_semi(R, R1), append(Pre, R1, Ts), ccl_rc_past_at(R1).
%% ... the forms of 1.6.214's walk: a declarator with no name in its parentheses, a member's `;' that is missing, whose rest is left out up to the next, an enumerator with no name, a subscript of nothing
ccl_rc_at(M, [tok(p, '(', L0), T|R], Pre, Ts) :- M == 'expected identifier or \'(\'', T = tok(_, X, L), X \== '*', !, ( X == ')' -> true ; nb_getval('$ccl_file', F), ccl_rc_also(L, 'expected \')\'', [note(F, L0, ['to match this ''(''' ])]) ), ccl_rc_decl_skip([tok(p, '(', L0), T|R], R1), ccl_rc_stmt_start(Pre, Pre1, _), append(Pre1, R1, Ts), ( Pre1 == [] -> nb_setval('$ccl_rc_again', out) ; ccl_rc_past_at(R1) ).
ccl_rc_at(M, [V, T|R], Pre, Ts) :- M == 'expected \';\' at end of declaration list', !, ccl_rc_to_semi([T|R], R1), V = tok(_, _, L), ( R1 = [tok(p, ';', _)|_] -> R2 = R1 ; R2 = [tok(p, ';', L)|R1] ), append(Pre, [V|R2], Ts), ccl_rc_past_at(R1).
ccl_rc_at(M, [V|R], Pre, Ts) :- M == 'expected identifier', V = tok(p, B, _), memberchk(B, ['{', ',']), R = [tok(p, C, _)|_], memberchk(C, [',', '=', ';', ')', '(']), !, ccl_rc_enum_sep(R, R1), ( B == '{', R1 = [tok(p, '}', L)|_] -> length(R1, K), atomic_list_concat(['$rc_enum', K], N), S = [V, tok(id, N, L)|R1] ; S = [V|R1] ), append(Pre, S, Ts), ccl_rc_past_at(R1).   % (an enumeration that clang read no enumerator of is not empty to it)
ccl_rc_at(M, [tok(K, C, L)|R], Pre, Ts) :- M == 'type name requires a specifier or qualifier', dr_syn_no_member(K, C), !, ccl_rc_also(L, 'expected member name or \';\' after declaration specifiers'), ccl_rc_also(L, 'expected \';\' at end of declaration list'), ccl_rc_past_semi(R, R1), append(Pre, R1, Ts), ccl_rc_past_at(R1).   % what begins no member, `struct s { 3 int b; }'
%% ... two names after it: the first is what it declares, an int's where a typedef's, and what follows is left out unless a type begins it (1.6.214)
ccl_rc_at(M, [tok(id, _, _), tok(id, U, L), T|R], Pre, Ts) :- atom(M), sub_atom(M, 0, _, _, 'unknown type name'), T = tok(Kt, N, _), ( Kt == id -> true ; memberchk(N, ['*', '&', '&&']) ), !, ( ccl_rc_in_body(Pre) -> W = 'expected \';\' at end of declaration' ; W = 'expected \';\' after top level declarator' ), ccl_rc_also(L, W),
    ( append(Pre0, [tok(kw, typedef, LT)], Pre) -> Td = yes ; Pre0 = Pre, Td = no ), ( dr_lex_types(Pre, Tys), memberchk(U, Tys) -> D = [] ; Td == yes -> D = [tok(kw, typedef, LT), tok(kw, int, L), tok(id, U, L), tok(p, ';', L)] ; ccl_rc_names([tok(id, U, L)]), D = [] ),
    ( ( ccl_rc_type_first(T) ; Td == yes, N == U ) -> R1 = [T|R] ; ccl_rc_past_semi(R, R1) ), append([Pre0, D, R1], Ts), ccl_rc_past_at(R1).
%% ... a typedef goes on past its record's missing `;'
ccl_rc_at(M, [V, T|R], Pre, Ts) :- memberchk(M, ['expected \';\' after struct', 'expected \';\' after union', 'expected \';\' after enum', 'expected \';\' after class']), V = tok(p, '}', L), T = tok(id, _, _), reverse(Pre, Rs), ccl_rc_innermost(Rs, 0, [_|Bf]), ( Bf = [tok(id, _, _), _, tok(kw, typedef, LT)|_] ; Bf = [_, tok(kw, typedef, LT)|_] ), !, append(Pre, [V], Pre1), append(Pre1, [tok(p, ';', L), tok(kw, typedef, LT), T|R], Ts).
ccl_rc_at(M, [tok(id, _, _)|R], Pre, Ts) :- atom(M), sub_atom(M, 0, _, _, 'unknown type name'), R = [T|_], ccl_rc_decl_word(T), !, append(Pre, R, Ts), ccl_rc_past_at(R).
ccl_rc_at(M, [T|R], Pre, Ts) :- sub_atom(M, 0, _, _, 'type specifier missing'), T = tok(_, X, L), \+ X == auto, !, append(Pre, [tok(kw, int, L), T|R], Ts), ccl_rc_past_at(R).   % C's has the type int (1.6.214)
%% ... C++'s declaration that names no type (1.6.214, dr_no_type/6): an `int' is put in, as clang gives it; an object of it is an invalid declaration to clang, whose initializer meets no type --
%% `auto', a class's member with none -- and whose uses say nothing
ccl_rc_at(M, [T|R], Pre, Ts) :- M == 'a type specifier is required for all declarations', T = tok(_, _, L), append(_, [tok(id, N, L1), tok(p, P, _)|R1], [T|R]), !,
    (   P == '(', R1 = [F|_], ( F = tok(Kf, _, _), dr_syn_lit(Kf) -> true ; F = tok(p, Pf, _), memberchk(Pf, ['-', '+', '!', '~']) ), ccl_rc_to_paren(R1, 0, [tok(p, ')', _), tok(p, ';', L2)|R2]), append(In, [tok(p, ')', _), tok(p, ';', L2)|R2], R1)
    ->  ( ccl_rc_unknown_id(N, none, [], []) -> ccl_rc_names([tok(id, N, L1)]) ; true ), ( memberchk(tok(p, ',', _), In) -> append(Pre, R2, Ts) ; length(R2, KV), atom_concat('$rc_val', KV, VN), ccl_rc_names([tok(id, VN, L1)]), append([tok(kw, auto, L), tok(id, VN, L1), tok(p, '=', L1)|In], [tok(p, ';', L2)|R2], T2), append(Pre, T2, Ts) )   % `foo(3);' at file scope, an object that is invalid: its value alone is asked
    ;   P == '(' -> append(Pre, [tok(kw, int, L), T|R], Ts)
    ;   ccl_rc_names([tok(id, N, L1)]), P == '=', ccl_rc_in_record(Pre), ccl_rc_to_semi(R1, R2) -> append(Pre, [tok(kw, int, L), tok(id, N, L1)|R2], Ts)
    ;   P == '=', \+ R1 = [tok(p, '{', _)|_] -> ( ccl_rc_unknown_id(N, none, [], []) -> VN1 = N ; length(R1, KV1), atom_concat('$rc_val', KV1, VN1), ccl_rc_names([tok(id, VN1, L1)]) ), append(Pre, [tok(kw, auto, L), tok(id, VN1, L1), tok(p, P, L1)|R1], Ts)   % (`g1 = 3;' of an object that is declared, no second definition to clang)
    ;   append(Pre, [tok(kw, int, L), T|R], Ts) ), ccl_rc_past_at(R).
ccl_rc_at(M, [tok(id, N, L)|R], Pre, Ts) :- M == 'type name requires a specifier or qualifier', !, append(Pre, [tok(kw, int, L), tok(id, N, L)|R], Ts), ccl_rc_past_at(R).
ccl_rc_at(M, [tok(p, '[', _), tok(p, ']', _)|R], Pre, Ts) :- M == 'expected expression', ccl_rc_stmt_start(Pre, Pre1, _), !, ccl_rc_to_semi(R, R1), append(Pre1, R1, Ts), ccl_rc_past_at(R1).
%% ... a declarator's parenthesis that a `;' cuts, `int f(;', which clang says twice; and a list for a value in C, `x = {1, 2};', its statement left out (1.6.214)
ccl_rc_at(M, [tok(p, '(', LO), tok(p, ';', L)|R], Pre, Ts) :- M == 'expected parameter declarator', !, nb_getval('$ccl_file', F), ccl_rc_also(L, 'expected \')\'', [note(F, LO, ['to match this ''(''' ])]), append(Pre, [tok(p, '(', LO), tok(p, ')', L), tok(p, ';', L)|R], Ts), ccl_rc_past_at(R).
%% ... an operator's right side that is missing in brackets, `f(x, a +, b)' and `while (x == ) {': a value that says nothing is put in, and what stands round it goes on (1.6.214)
ccl_rc_at(M, [tok(p, O, L), tok(p, C, L1)|R], Pre, Ts) :- M == 'expected expression', memberchk(C, [')', ']', ',']), ( dr_syn_binop(O) -> true ; memberchk(O, ['<', '>', '>>', '*', '&', ':']) ), Pre = [_|_], last(Pre, V), ccl_rc_value_end(V), ccl_rc_stmt_start(Pre, Pre1, St), Pre1 = [_|_], ccl_rc_in_bracket(St), \+ ( ccl_lang(cpp), ccl_rc_call_around(St, _) ), !,
    ccl_rc_names([tok(id, '$rc_val', L)]), append(Pre, [tok(p, O, L), tok(id, '$rc_val', L), tok(p, C, L1)|R], Ts), ccl_rc_past_at(R).
%% ... C++'s call round it is no call to clang, whose overloads are not asked: the statement is left out, but its names that nothing declares; and so is C++'s call of such a name with no `)'
ccl_rc_at(M, Ft, Pre, Ts) :- ccl_lang(cpp), ( M == 'expected expression', Ft = [Op, tok(p, C, L1)|R], memberchk(C, [')', ']', ',']), append(Pre, [Op], Pre2), Z = [tok(p, C, L1)|R] ; M == 'expected \')\'', Ft = [tok(p, ';', _)|_], Pre2 = Pre, Z = Ft ),
    ccl_rc_stmt_start(Pre2, Pre1, St), Pre1 = [_|_], ccl_rc_call_around(St, N), ( M == 'expected expression' -> true ; dr_tok_undeclared(N), \+ memberchk(tok(id, N, _), Pre1) ), \+ ccl_rc_declares(St), !,
    ccl_rc_to_semi(Z, R1), append(Mid, R1, Z), append(St, Mid, St2), ccl_rc_unknown_ids(St2, none, Pre1, Us0), exclude(ccl_rc_still([]), Us0, Us), ccl_rc_name_stmts(Us, Ns), append(Pre1, Ns, P2), append(P2, R1, Ts), ccl_rc_past_at(R1).
%% ... an operator where a statement or a for's part begins, left out to its `;'; a for's fourth `;' (dr_syn_walk/7's forms of them)
ccl_rc_at(M, [tok(p, O, _)|R], Pre, Ts) :- M == 'expected expression', dr_syn_no_begin(O), last(Pre, tok(p, '(', L)), ccl_rc_stmt_start(Pre, Pre1, St), \+ St = [tok(kw, for, _)|_], !,
    ( append(_, [tok(kw, W, _), _], Pre), memberchk(W, [if, while, switch]), ccl_rc_to_paren(R, 0, R1) -> append(Pre, [tok(int, 1, L)|R1], Ts) ; ccl_rc_to_semi(R, R1), append(Pre1, R1, Ts) ), ccl_rc_past_at(R1).
ccl_rc_at(M, [tok(p, O, _)|R], Pre, Ts) :- M == 'expected expression', ( dr_syn_no_begin(O) -> ( memberchk(O, ['.', '->', ':']) -> Bin = no ; O == ',' -> Bin = comma ; Bin = yes ) ; memberchk(O, [')', ']', '...']), Bin = no ), last(Pre, tok(p, X, _)), ( memberchk(X, [';', '{', '(', '}']) -> true ; X == ')', ccl_rc_stmt_start(Pre, _, [tok(kw, Wc, _)|_]), memberchk(Wc, [if, while, for, switch]) ), !,
    ( Bin \== no, R = [T|_], T = tok(_, _, LT), \+ ( Bin == comma, T = tok(_, TW, _), memberchk(TW, ['}', '{', for, while, if, else, goto, static, extern, typedef, register]) ), ( T = tok(kw, W, _) -> dr_syn_stmt_word(W) ; T = tok(p, C, _), ( memberchk(C, [')', ']', ';', '}']) -> true ; dr_syn_no_begin(C) ) ) -> ccl_rc_also(LT, 'expected expression') ; true ),   % clang parses the operator's right side too (1.6.214)
    ccl_rc_to_semi(R, R1), append(Pre, R1, Ts), ccl_rc_past_at(R1).
%% ... a call or a subscript that nothing closes is no expression to clang: its statement is left out (1.6.214), but the names that nothing declares (ccl_rc_keep_names/5)
%% ... A DECLARATOR'S BOUND THAT ANOTHER TOKEN CUTS (1.6.214): the tokens up to its `]' go, or up to the `)' of its parameters or the `;' (clang's SkipUntil), `f(int b[3, int n)' one parameter
ccl_rc_at(M, [V, T|R], Pre, Ts) :- memberchk(M, ['expected \']\'', 'expected expression']), T = tok(_, X, L), V \= tok(p, ';', _), \+ memberchk(X, [';', '}']), ( M == 'expected expression' -> V = tok(p, '[', _), X == ',' ; true ), append(Pre, [V], P1), reverse(P1, Rs), dr_syn_past_bound(Rs, 0, [Vd|Rd]), dr_syn_declared(Vd, Rd), \+ ( X == ')', \+ ccl_rc_innermost(Rd, 0, [tok(p, '(', _)|_]) ), !,
    ( ccl_rc_to_close([T|R], ']', 0, R1) -> R2 = R1 ; ( ccl_rc_innermost(Rd, 0, [tok(p, '(', _)|_]), ccl_rc_to_close([T|R], ')', 0, R1) -> true ; ccl_rc_to_semi([T|R], R1) ), R2 = [tok(p, ']', L)|R1] ), append(P1, R2, Ts), ccl_rc_past_at(R1).
ccl_rc_at(M, [tok(p, '(', _), tok(p, ',', _)|R], Pre, Ts) :- M == 'expected expression', ccl_lang(cpp), reverse(Pre, [V|Rs]), V = tok(id, _, _), dr_syn_declared(V, Rs), ccl_rc_to_close(R, ')', 0, [_|R1]), !,   % C++'s is an initializer, and no function's (1.6.214)
    ( R = [T, tok(_, _, L)|_], ccl_rc_decl_word(T) -> ccl_rc_also(L, 'expected \'(\' for function-style cast or type construction') ; true ),
    ( R1 = [tok(p, '{', LB)|R2], \+ ccl_rc_in_body(Pre) -> ccl_rc_also(LB, 'expected \';\' after top level declarator'), ccl_rc_block(R2, 1, R3), R4 = [tok(p, ';', LB)|R3] ; R3 = R1, R4 = R1 ), append(Pre, R4, Ts), ccl_rc_past_at(R3).
ccl_rc_at(M, [_, tok(p, ']', L)|R], Pre, Ts) :- M == 'expected \')\'', \+ ccl_rc_in_body(Pre), ccl_rc_stmt_start(Pre, Pre1, St), \+ memberchk(tok(p, '=', _), St), ccl_rc_to_close(R, ')', 0, [tok(p, ')', L1)|R1]), !,   % ... a `]' that nothing opens among parameters: the function is none
    ( ccl_lang(cpp) -> W = 'expected unqualified-id' ; W = 'expected identifier or \'(\'' ), ccl_rc_also(L, 'expected function body after function declarator'), ccl_rc_also(L1, W), ccl_rc_names(St), ( R1 = [tok(p, '{', _)|R2] -> ccl_rc_block(R2, 1, R3) ; ccl_rc_past_semi(R1, R3) ), append(Pre1, R3, Ts), ccl_rc_past_at(R3).
ccl_rc_at(M, Ft, Pre, Ts) :- memberchk(M-O, ['expected \')\''-'(', 'expected \']\''-'[']), ( Ft = [tok(p, ';', _)|_], Pre2 = Pre, R = Ft ; Ft = [V|R], R = [tok(p, C, _)|_], memberchk(C, [')', ']', '}']), append(Pre, [V], Pre2) ), reverse(Pre2, Rs), ccl_rc_open_name(Rs, 0, O, _),
    ccl_rc_stmt_start(Pre2, Pre1, St), \+ ccl_rc_declares(St), \+ St = [tok(kw, _, _)|_], !, ccl_rc_to_semi(R, R1), append(Pre1, R1, Ts), ccl_rc_past_at(R1).
%% ... a type's word in a list of names, `int f(a, int b)', whose names are none; a `(' that nothing closes before the body: clang looks for its `)' past the body, up to a `;' (1.6.214)
ccl_rc_at(M, [tok(p, ',', _), tok(kw, W, L)|R], Pre, Ts) :- M == 'expected identifier', dr_syn_type_word(W), ccl_rc_to_paren([tok(kw, W, L)|R], 0, R1), append(P1, [tok(p, '(', L0)|_], Pre), !, append(P1, [tok(p, '(', L0)|R1], Ts), ccl_rc_past_at(R1).
ccl_rc_at(M, [_, tok(p, '{', L)|R], Pre, []) :- M == 'expected \')\'', ccl_rc_stmt_start(Pre, [], St), ccl_rc_declares(St), \+ memberchk(tok(p, '=', _), St), \+ ccl_rc_past_close([tok(p, '{', L)|R], [')'], _), !, last([tok(p, '{', L)|R], tok(_, _, LE)), ccl_rc_also(LE, 'expected function body after function declarator'), nb_setval('$ccl_rc_again', out).
%% ... A CONDITION WITH NO `)' BEFORE ITS BLOCK, `if (x > 3 {' (1.6.214; BalancedDelimiterTracker::diagnoseMissingClose): clang looks for the `)' past the block, up to a `;' or the `}' of the block round it, where a statement
%% is wanted; the block was read, and an `else' after it
%% ... a for's header that its block cuts (1.6.214): `for (;; {' has both words, and one with no second `;' is read on past the block to the next `;', where a `}' stands for its third part
ccl_rc_at(M, [tok(p, ';', LV), tok(p, '{', L)|R], Pre, Ts) :- M == 'expected expression', ccl_rc_in_for(Pre, LO), !, nb_getval('$ccl_file', F), ccl_rc_also(L, 'expected \')\'', [note(F, LO, ['to match this ''('''])]), ccl_rc_to_semi([tok(p, '{', L)|R], R1), append(Pre, [tok(p, ';', LV), tok(p, ')', L)|R1], Ts), ccl_rc_past_at(R1).
ccl_rc_at(M, [V, tok(p, '{', L)|R], Pre, Ts) :- M == 'expected \')\'', ( ccl_rc_stmt_start(Pre, _, [tok(kw, W, _)|_]), memberchk(W, [if, while, switch]) -> true ; ccl_rc_in_for(Pre, _) ), !, ccl_rc_to_semi([tok(p, '{', L)|R], R1),
    ( R1 = [tok(p, '}', LE)|_] -> ccl_rc_also(LE, 'expected statement'), R2 = [tok(p, ';', LE)|R1] ; R2 = R1 ), append(Pre, [V, tok(p, ')', L)|R2], Ts), ccl_rc_past_at(R1).
ccl_rc_at(M, [tok(p, ',', L), tok(p, '=', L1)|R], Pre, Ts) :- memberchk(M, ['expected identifier or \'(\'', 'expected unqualified-id']), !, ccl_rc_also(L1, 'expected \';\' at end of declaration'), ccl_rc_past_semi(R, R1), append(Pre, [tok(p, ';', L)|R1], Ts), ccl_rc_past_at(R1).   % `int t, = 3;'
%% ... an initializer with a subscript or a call that a `}' ends: clang looks for the `;' past that brace, its first token (SkipUntil of ParseDeclarationAfterDeclaratorAndAttributes, 1.6.214)
ccl_rc_at(M, [V, tok(p, '}', _)|R], Pre, Ts) :- memberchk(M-O, ['expected \']\''-'[', 'expected \')\''-'(']), ccl_rc_open_in(V, Pre, O), ccl_rc_stmt_start(Pre, Pre1, St), ccl_rc_declares(St), append(D, [tok(p, '=', LE)|_], St), \+ memberchk(tok(p, '=', _), D), !, ( V = tok(_, _, L) -> true ; L = LE ), ccl_rc_jump_end(R, L, R1), append(Pre1, D, P2), append(P2, R1, Ts), ccl_rc_past_at(R1).
%% ... and a return's is no statement, the brace its block's end
ccl_rc_at(M, [V, tok(p, '}', L)|R], Pre, Ts) :- memberchk(M-O, ['expected \']\''-'[', 'expected \')\''-'(']), ccl_rc_open_in(V, Pre, O), ccl_rc_stmt_start(Pre, Pre1, [tok(kw, return, _)|_]), !, append(Pre1, [tok(p, ';', L), tok(p, '}', L)|R], Ts), ccl_rc_past_at([tok(p, '}', L)|R]).
%% ... the bracket that is missing before one of another kind is put in, and the parse goes on at that one, as clang's (BalancedDelimiterTracker::diagnoseMissingClose, 1.6.214)
ccl_rc_at(M, [V, tok(p, C, L)|R], Pre, Ts) :- ( M == 'expected \')\'' -> memberchk(C, [']', '}']), X = ')' ; M == 'expected \']\'' -> memberchk(C, [')', '}']), X = ']' ; fail ), !, append(Pre, [V, tok(p, X, L), tok(p, C, L)|R], Ts), ccl_rc_past_at([V, tok(p, C, L)|R]).
%% ... a token that begins no declaration at file scope: clang leaves out what follows to its `;' or past the braces of a block (SkipMalformedDecl), the token alone after `expected external declaration' (1.6.214)
ccl_rc_at(M, [_|R], [], R) :- M == 'expected external declaration', !, nb_setval('$ccl_rc_again', out).
ccl_rc_at(M, [T|R], Pre, Ts) :- memberchk(M, ['expected identifier or \'(\'', 'while loop outside of a function']), memberchk(Pre, [[], [tok(p, '*', _)]]), dr_syn_no_decl(T, R, _, _), !, ccl_rc_decl_skip([T|R], Ts), nb_setval('$ccl_rc_again', out).
ccl_rc_at(M, [tok(kw, case, L), T|R], Pre, Ts) :- M == 'expected expression', T = tok(p, '}', L1), !, ccl_rc_also(L, 'expected \':\' after \'case\''), ccl_rc_also(L1, 'expected statement'), append(Pre, [T|R], Ts), ccl_rc_past_at([T|R]).   % `case }', which clang says three times (1.6.214)
ccl_rc_at(M, [tok(kw, _, L)|R], Pre, Ts) :- M == 'expected expression', \+ ccl_lang(cpp), append(_, [tok(kw, W, _), tok(p, '(', _)], Pre), memberchk(W, [if, while, switch]), ccl_rc_to_paren(R, 0, R1), !, append(Pre, [tok(int, 1, L)|R1], Ts), ccl_rc_past_at(R1).   % C's condition that a declaration begins (1.6.214): the body is read, its name undeclared there
ccl_rc_at(M, [T, tok(kw, _, L)|R], Pre, Ts) :- M == 'expected \'(\' for function-style cast or type construction', T = tok(p, '(', _), last(Pre, tok(kw, while, _)), ccl_rc_to_paren(R, 0, R1), !, append(Pre, [T, tok(int, 0, L)|R1], Ts), ccl_rc_past_at(R1).   % ... C++'s, a do's
ccl_rc_at(M, [V|R], Pre, Ts) :- memberchk(M, ['expected expression', 'expected identifier', 'expected identifier or \'{\'']), R = [T|_], \+ T = tok(p, _, _), ( V = tok(p, X, _), memberchk(X, [';', '{', '}']) -> append(Pre, [V], Pre1), St = [] ; ccl_rc_stmt_start(Pre, Pre1, St) ), !, ccl_rc_to_semi(R, R1),
    ( append(D, [tok(p, '=', _)|After], St), \+ memberchk(tok(p, '=', _), After), \+ memberchk(tok(p, ',', _), After), ccl_rc_declares(D) -> append(Pre1, D, P2) ; P2 = Pre1 ), append(P2, R1, Ts), ccl_rc_past_at(R1).   % a word where an expression is wanted: its statement is left out (1.6.214)
ccl_rc_at(M, [tok(p, ';', L), tok(p, ')', L1)|R], Pre, Ts) :- M == 'expected expression', last(Pre, tok(p, ';', _)), !, nb_getval('$ccl_file', F), ccl_soft(error(refusal('unexpected \';\' before \')\'', here(F, L)), _)), append(Pre, [tok(p, ')', L1)|R], Ts), ccl_rc_past_at(R).
ccl_rc_at(M, [V, tok(p, ';', _), tok(p, C, LC)|R], Pre, Ts) :- sub_atom(M, 0, _, _, 'unexpected \';\' before'), V \= tok(p, ';', _), !, append(Pre, [V, tok(p, C, LC)|R], Ts), ccl_rc_past_at(R).   % (1.6.214)
ccl_rc_at(M, [V, tok(p, ';', L), tok(p, ')', LC)|R], Pre, Ts) :- M == 'expected expression', ccl_lang(cpp), ( V = tok(p, Vp, _) -> memberchk(Vp, [')', ']']) ; true ), !, append(Pre, [V, tok(p, ';', L), tok(int, 1, LC), tok(p, ')', LC)|R], Ts), ccl_rc_past_at(R).   % `if (x;)'
%% ... C's call at file scope: its declarator of no parameters stays, and its missing type is asked next (1.6.214, dr_file_call/4)
ccl_rc_at(M, [F|R], Pre, Ts) :- memberchk(M, ['expected parameter declarator', 'expected identifier']), \+ ccl_lang(cpp), append(P1, [tok(p, '(', LO)|Ids], Pre), \+ ( member(X, Ids), X \= tok(id, _, _), X \= tok(p, ',', _) ), last(P1, tok(id, _, _)), \+ memberchk(tok(p, '{', _), P1), !,
    ( M == 'expected identifier' -> true ; F = tok(_, _, L), nb_getval('$ccl_file', File), ccl_rc_also(L, 'expected \')\'', [note(File, LO, ['to match this ''(''' ])]) ), ccl_rc_to_paren([F|R], 0, R1), append(P1, [tok(p, '(', LO)|R1], Ts), nb_setval('$ccl_rc_again', out).
ccl_rc_at(M, [tok(p, ';', _)|R], Pre, Ts) :- M == 'unexpected \';\' before \')\'', !, append(Pre, R, Ts), ccl_rc_past_at(R).
%% ... a for's third part, whose rest holds a `;' before the `)' (1.6.214; ParseForStatement's consumeClose): the `;' is its body, and what follows are statements, `for (int i = 1 2; i < 3 x; i++ x) { x++; }'
ccl_rc_at(M, [V, T|R], Pre, Ts) :- M == 'expected \')\'', V \= tok(p, ';', _), T \= tok(p, ')', _), reverse(Pre, Rs), ccl_rc_for_third(Rs, 0, 0), ( ccl_rc_to_paren([T|R], 0, R1) -> R2 = R1 ; ccl_rc_to_semi([T|R], R1), R1 = [tok(p, ';', _)|_], V = tok(_, _, L), R2 = [tok(p, ')', L)|R1] ), !, append(Pre, [V|R2], Ts), ccl_rc_past_at(R1).
%% ... a call's two values side by side: the call is an error to clang, a name whose uses say nothing
ccl_rc_at(M, [V, T|R], Pre, Ts) :- M == 'expected \')\'', T = tok(K, _, _), ( K == id -> true ; dr_syn_lit(K) ), V = tok(_, _, L), reverse(Pre, Rs), ccl_rc_call_open(Rs, 0, Rs1), ccl_rc_to_paren([T|R], 0, [tok(p, ')', _)|R1]), !, reverse(Rs1, Pre1), ccl_rc_names([tok(id, '$rc_val', L)]), append(Pre1, [tok(id, '$rc_val', L)|R1], Ts).
ccl_rc_at(M, [tok(p, '[', L0), tok(p, ';', L)|R], Pre, Ts) :- M == 'expected expression', ccl_rc_stmt_start(Pre, Pre1, St), St \== [], !,
    ( ccl_rc_declares(St) -> ccl_rc_names(St) ; nb_getval('$ccl_file', F), ccl_rc_also(L, 'expected \']\'', [note(F, L0, ['to match this ''['''])]) ), append(Pre1, [tok(p, ';', L)|R], Ts), ccl_rc_past_at(R).   % a bound or a subscript of nothing
ccl_rc_at(M, [tok(p, ':', _), tok(p, ';', L)|R], Pre, Ts) :- M == 'expected expression', last(Pre, tok(id, _, _)), !, append(Pre, [tok(p, ';', L)|R], Ts), ccl_rc_past_at(R).   % a bit-field's width of nothing
%% ... C++'s own pieces (1.6.214, dr_syn_walk/7): a handler with no parentheses is one of every exception; a do's condition of
%% nothing goes to its `;'; a namespace with no brace is left out alone, and a parameter list that a comma ends before a body
ccl_rc_at(M, [V, T|R], Pre, Ts) :- M == 'expected \'(\'', V = tok(kw, catch, L), !, append(Pre, [V, tok(p, '(', L), tok(p, '...', L), tok(p, ')', L), T|R], Ts), ccl_rc_past_at([T|R]).
ccl_rc_at(M, [V, T|R], Pre, Ts) :- M == 'expected \'(\' after \'do/while\'', !, V = tok(_, _, L), ccl_rc_to_semi([T|R], R1), append(Pre, [V, tok(p, '(', L), tok(int, 0, L), tok(p, ')', L)|R1], Ts), ccl_rc_past_at(R1).
ccl_rc_at(M, [_, T|R], Pre, Ts) :- M == 'expected \'{\'', append(P0, [tok(kw, namespace, _)], Pre), !, append(P0, [T|R], Ts), ccl_rc_past_at([T|R]).
ccl_rc_at(M, [tok(p, ',', _), tok(p, ';', L)|R], Pre, Ts) :- sub_atom(M, 0, _, _, 'expected member name or'), !, append(Pre, [tok(p, ';', L)|R], Ts), ccl_rc_past_at(R).
ccl_rc_at(M, [V, tok(p, '{', L)|R], Pre, Ts) :- M == 'expected \')\'', append(P0, [tok(p, '(', _)|P1], Pre), last(P0, tok(kw, catch, _)), \+ memberchk(tok(p, ')', _), P1), ccl_rc_block(R, 1, R0), !, ccl_rc_to_semi(R0, R1), append(Pre, [V, tok(p, ')', L), tok(p, '{', L), tok(p, '}', L)|R1], Ts), ccl_rc_past_at(R1).   % clang looks for the `)' past the braces, to a `;'
ccl_rc_at(M, [_, tok(p, '{', L)|R], Pre, []) :- M == 'expected parameter declarator', last([tok(p, '{', L)|R], tok(_, _, LE)), append(P0, [tok(p, '(', LO)|P1], Pre), \+ memberchk(tok(p, '(', _), P0), P1 \== [], !,
    nb_getval('$ccl_file', F), ccl_rc_also(L, 'expected \')\'', [note(F, LO, ['to match this ''('''])]), ccl_rc_also(LE, 'expected function body after function declarator'), nb_setval('$ccl_rc_again', out).
ccl_rc_at(M, [V, T|R], Pre, Ts) :- M == 'missing \',\' between enumerators', !, V = tok(_, _, L), append(Pre, [V, tok(p, ',', L), T|R], Ts), ccl_rc_past_at([V, T|R]).   % (1.6.214)
%% ... a condition or a call that a statement's or a declaration's word follows: clang looks for the `)' up to the `;' (1.6.214)
%% ... a second value in a condition, a for's step or a group: what stands up to its `)' is left out (1.6.214)
ccl_rc_at(M, [V, T|R], Pre, Ts) :- M == 'expected \')\'', V \= tok(p, ';', _), T = tok(K, _, _), K \== p, K \== kw, ccl_rc_to_paren([T|R], 0, R1), !, append(Pre, [V|R1], Ts), ccl_rc_past_at(R1).
%% ... a case's and a default's `:', and a choice's `:' whose arm is missing too
ccl_rc_at(M, [V, T|R], Pre, Ts) :- atom(M), memberchk(M, ['expected \':\' after \'case\'', 'expected \':\' after \'default\'']), !, V = tok(_, _, L), append(Pre, [V, tok(p, ':', L), T|R], Ts).
ccl_rc_at(M, [V, tok(p, ';', L), tok(p, C, LC)|R], Pre, Ts) :- M == 'expected \':\'', V = tok(_, _, L0), memberchk(C-O, [')'-'(', ']'-'[', '}'-'{']), reverse(Pre, Rs), ccl_rc_innermost(Rs, 0, [tok(p, O, _)|Rs1]), ( O == '{' -> Rs1 = [tok(p, '=', _)|_] ; true ), !, ccl_rc_also(L, 'expected expression'),
    ( O == '(', ccl_rc_call_open(Rs, 0, _) -> W2 = 'expected expression' ; atomic_list_concat(['unexpected \';\' before \'', C, '\''], W2) ), ccl_rc_also(L, W2), append(Pre, [V, tok(p, ':', L0), tok(int, 0, L), tok(p, C, LC)|R], Ts), ccl_rc_past_at(R).   % ... before the bracket that closes its group, `(x ? 1;)' (1.6.214)
ccl_rc_at(M, [V, tok(p, ';', L)|R], Pre, Ts) :- M == 'expected \':\'', V = tok(_, _, L0), !, nb_getval('$ccl_file', F), ccl_soft(error(refusal('expected expression', here(F, L)), _)), append(Pre, [V, tok(p, ':', L0), tok(int, 0, L), tok(p, ';', L)|R], Ts).
%% ... AFTER A NAME THAT NOTHING DECLARES clang says no `;' and leaves out the rest of the statement (1.6.214; ParseExprStatement's invalid expression): `i++ x) { x++; }'
ccl_rc_at(M, [V, T|R], Pre, Ts) :- M == 'expected \';\' after expression', append(Pre, [V], Pre0), ccl_rc_stmt_start(Pre0, Pre1, St), ccl_rc_nameless(St, Pre1), !, ccl_rc_to_semi([T|R], R1), append(Pre0, R1, Ts), ccl_rc_past_at(R1).
ccl_rc_at(M, [V, T|R], Pre, Ts) :- M == 'expected \':\'', !, V = tok(_, _, L), append(Pre, [V, tok(p, ':', L), T|R], Ts), ccl_rc_past_at(R).   % `x ? 1 2' and `public int a;' (1.6.214)
ccl_rc_at(M, [V, tok(p, ':', L)|R], Pre, Ts) :- M == 'expected \';\' after expression', !, append(Pre, [V, tok(p, ';', L)|R], Ts), ccl_rc_past_at(R).   % clang takes a `:' there for the `;' (IsCommonTypo, 1.6.214)
%% ... a `using' declaration's and a namespace's name's `;': clang skips to the next one
ccl_rc_at(M, [V, T|R], Pre, Ts) :- memberchk(M, ['expected \';\' after using declaration', 'expected \';\' after namespace name', 'expected \';\' after alias declaration']), !, V = tok(_, _, L), ccl_rc_to_semi([T|R], R1), ( R1 = [tok(p, ';', _)|_] -> R2 = R1 ; R2 = [tok(p, ';', L)|R1] ), append(Pre, [V|R2], Ts), ccl_rc_past_at(R1).
ccl_rc_at(M, [V, T|R], Pre, Ts) :- sub_atom(M, 0, _, _, 'expected \';\''), \+ ( V = tok(p, ')', _), T = tok(p, ';', _) ), !, V = tok(_, _, L),
    (   memberchk(M, ['expected \';\' at end of declaration', 'expected \';\' after top level declarator']), ( ccl_rc_type_first(T) -> ccl_rc_hidden_here(T, [V|Pre]) ; true ), \+ ( T = tok(_, WT, _), memberchk(WT, ['_Static_assert', static_assert, class, namespace, '_Noreturn', '_Thread_local', typename, friend, virtual, explicit]) ) -> ccl_rc_decl_skip([T|R], R1), append(Pre, [V, tok(p, ';', L)|R1], Ts), ccl_rc_past_at([V|R1])
    ;   append(Pre, [V, tok(p, ';', L), T|R], Ts), ( ( M == 'expected \';\' after expression' ; M == 'expected \';\' after top level declarator', \+ ccl_lang(cpp) ) -> ccl_rc_past_at([V, T|R]) ; true ) ).   % (what follows is a statement of its own, and its error is said, 1.6.214)
%% ... the forms of 1.6.196's walk: a comma of nothing left out, a bracket, a choice's `:' and a do's while put in, a type's words after sizeof in parentheses
ccl_rc_at(M, [tok(p, '(', LO), tok(p, ',', _)|R], Pre, Ts) :- M == 'expected parameter declarator', !, append(Pre, [tok(p, '(', LO)|R], Ts).   % `int h(, int n)' of C (1.6.214)
ccl_rc_at(M, [tok(p, ',', _), T|R], Pre, Ts) :- memberchk(M, ['expected identifier or \'(\'', 'expected parameter declarator']), T = tok(p, X, _), memberchk(X, [';', ')', ',']), !, append(Pre, [T|R], Ts).
ccl_rc_at(M, [V, T|R], Pre, Ts) :- ( M == 'expected statement' ; M == 'expected expression', V = tok(p, ')', _), T = tok(kw, else, _) ), !, T = tok(_, _, L), append(Pre, [V, tok(p, ';', L), T|R], Ts).
ccl_rc_at(M, [V, tok(p, _, L)|R], Pre, Ts) :- sub_atom(M, _, _, 0, '\' at end of declaration; did you mean \'=\'?'), !, append(Pre, [V, tok(p, '=', L)|R], Ts), ccl_rc_past_at(R).
ccl_rc_at(M, [V, T|R], Pre, Ts) :- M == 'expected function body after function declarator', !, T = tok(_, _, L), ccl_rc_to_semi(R, R1), ( R1 = [tok(p, ';', _)|R2] -> true ; R2 = R1 ), append(Pre, [V, tok(p, ';', L)|R2], Ts).
ccl_rc_at(M, [tok(p, ';', L)|R], Pre, Ts) :- M == 'expected \']\'', !, append(Pre, [tok(p, ']', L), tok(p, ';', L)|R], Ts).
ccl_rc_at(M, [V, T|R], Pre, Ts) :- M == 'expected \'while\' in do/while loop', !, V = tok(_, _, L), ( T = tok(p, '}', _) -> R00 = R ; R00 = [T|R] ), ccl_rc_to_semi(R00, R0),   % (a closing brace that is the first token skipped is skipped, clang's SkipUntil: `do x--; } while (x > 0);', 1.6.214)
    ( R0 = [tok(p, ';', _)|_] -> R1 = R0 ; R1 = [tok(p, ';', L)|R0] ), append(Pre, [V, tok(kw, while, L), tok(p, '(', L), tok(int, 0, L), tok(p, ')', L)|R1], Ts).   % what follows is skipped to its `;', `} whle (x);' (1.6.214; ParseDoStatement)
ccl_rc_at(M, [V, tok(kw, W, L)|R], Pre, Ts) :- M == 'expected parentheses around type name in sizeof expression', ccl_rc_stmt_start(Pre, _, [_|_]), !, ccl_rc_type_words([tok(kw, W, L)|R], Tw, R1), append(Tw, [tok(p, ')', L)|R1], R2), append(Pre, [V, tok(p, '(', L)|R2], Ts).
ccl_rc_at(M, [tok(p, ';', L)|R], Pre, Ts) :- M == 'expected \')\'', ccl_rc_stmt_start(Pre, _, St), ccl_rc_declares(St), \+ memberchk(tok(p, '=', _), St), !, append(Pre, [tok(p, ')', L), tok(p, ';', L)|R], Ts), ccl_rc_past_at(R).   % `int f(int a; int b) { ... }' (1.6.214)
ccl_rc_at(M, [V, T|R], Pre, Ts) :- M == 'expected \')\'', T = tok(kw, _, L), ccl_rc_stmt_start(Pre, _, St), ccl_rc_declares(St), \+ memberchk(tok(p, '=', _), St), !, ccl_rc_to_paren([T|R], 0, R1), append(Pre, [V|R1], Ts), integer(L).
ccl_rc_at(M, [_|R], Pre, Ts) :- ( ccl_rc_unnamed(M) -> true ; memberchk(M, ['expected identifier', 'expected parentheses around type name in sizeof expression']) ), !, ccl_rc_stmt_start(Pre, Pre1, _), ccl_rc_to_semi(R, R1), append(Pre1, R1, Ts).
ccl_rc_at(M, [tok(p, '(', L), tok(p, ')', L1)|R], Pre, Ts) :- M == 'expected expression', last(Pre, tok(kw, for, _)), !, ccl_rc_also(L1, 'expected '';'' in ''for'' statement specifier'), append(Pre, [tok(p, '(', L), tok(p, ';', L1), tok(p, ';', L1), tok(p, ')', L1)|R], Ts).   % `for ()' (1.6.218)
ccl_rc_at(M, [tok(p, '(', L), tok(p, ')', L1)|R], Pre, Ts) :- M == 'expected expression', last(Pre, tok(kw, W, _)), memberchk(W, [if, while, switch]), !, append(Pre, [tok(p, '(', L), tok(int, 1, L), tok(p, ')', L1)|R], Ts).
ccl_rc_at(M, [tok(p, ';', L)|R], Pre, Ts) :- M == 'expected \')\'', ccl_rc_stmt_start(Pre, _, St), \+ ( ccl_rc_declares(St), \+ memberchk(tok(p, '=', _), St) ), !, append(Pre, [tok(p, ')', L), tok(p, ';', L)|R], Ts).
%% ... an array's bound before its name goes after it; C++'s member that is none is left out to its `;', and a condition that declares nothing is one (1.6.214)
ccl_rc_at(M, [T|R], Pre, Ts) :- sub_atom(M, 0, _, _, 'brackets are not allowed'), dr_syn_past_bounds(R, [N|R1]), append(Bs, [N|R1], R), !, append(Bs, R1, R2), append(Pre, [T, N|R2], Ts), ccl_rc_past_at(R1).
ccl_rc_at(M, [_, T|R], Pre, Ts) :- \+ ccl_lang(cpp), sub_atom(M, 0, _, _, 'expected member name'), !, T = tok(_, _, L), ccl_rc_also(L, 'expected \';\' at end of declaration list'), ccl_rc_stmt_start(Pre, Pre1, _), ccl_rc_past_semi(R, R1), append(Pre1, R1, Ts), ccl_rc_past_at(R1).
ccl_rc_at(M, [T|R], Pre, Ts) :- ccl_lang(cpp), sub_atom(M, 0, _, _, 'expected member name'), !, ( R = [tok(p, '}', _)|_] -> ccl_rc_stmt_start(Pre, Pre1, _), append(Pre1, R, Ts), ccl_rc_past_at(R) ; ccl_rc_past_semi([T|R], R1), append(Pre, R1, Ts), ccl_rc_past_at(R1) ).
ccl_rc_at('expected expression', [V], Pre, Ts) :- \+ ccl_rc_in_body(Pre), memberchk(tok(p, '=', _), [V|Pre]), !, V = tok(_, _, L), ccl_rc_also(L, 'expected \';\' after top level declarator'), append(Pre, [V, tok(int, 0, L), tok(p, ';', L)], Ts), ccl_rc_past_at([]).
ccl_rc_at(M, [V], Pre, Ts) :- atom(M), ( sub_atom(M, 0, _, _, 'expected \';\' after ') -> true ; M == 'expected function body after function declarator' ), !, V = tok(_, _, L), append(Pre, [V, tok(p, ';', L)], Ts), ccl_rc_past_at([]).   % at the file's end (1.6.214)
ccl_rc_at(M, [tok(id, _, L), tok(id, N, L1)|R], Pre, Ts) :- \+ ccl_lang(cpp), sub_atom(M, 0, _, _, 'unknown type name'), !, append(Pre, [tok(kw, int, L), tok(id, N, L1)|R], Ts), ccl_rc_past_at(R).   % ... C's before the declarator's name is an int's (1.6.214)
ccl_rc_at(M, [tok(id, _, _), tok(id, N, L)|R], Pre, Ts) :- ccl_lang(cpp), sub_atom(M, 0, _, _, 'unknown type name'), reverse(Pre, Rs), ccl_rc_innermost(Rs, 0, [tok(p, '{', _)|_]), !, ccl_rc_names([tok(id, N, L)]),
    ( R = [tok(p, '=', _)|_] -> R1 = [tok(kw, auto, L), tok(id, N, L)|R] ; ccl_rc_past_semi(R, R1) ), append(Pre, R1, Ts), ccl_rc_past_at(R).   % `itn y = 0;' in a block before a later stop (1.6.214)
ccl_rc_at(M, [tok(id, _, _), tok(id, _, _)|R], Pre, Ts) :- ccl_lang(cpp), sub_atom(M, 0, _, _, 'unknown type name'), last(Pre, tok(p, X, L)), memberchk(X, ['(', ';']), !, ( X == '(', ccl_rc_to_paren(R, 0, R1) -> true ; ccl_rc_to_semi(R, R1) ), append(Pre, [tok(int, 1, L)|R1], Ts), ccl_rc_past_at(R1).
ccl_rc_at(M, [T|R], Pre, Ts) :- M == 'expected \']\'', append(Pre, [T], Pre1), !, ccl_rc_bracket(R, Pre1, Ts).   % ... two values (1.6.204)
ccl_rc_at(M, [V, tok(p, ';', L)|R], Pre, Ts) :- M == 'expected \'}\'', !, append(Pre, [V, tok(p, '}', L), tok(p, ';', L)|R], Ts).   % a list's that a `;' ends (1.6.196)
%% ... A LIST OF TWO VALUES WITH NO COMMA, `struct P p = { { 1 2 }, 3 };', IS NO INITIALIZER (1.6.196; clang's ParseBraceInitializer gives an invalid
%% one, and its object stays): the whole list is left out with its `=', so that nothing of its items is said; an argument's leaves its
%% statement out; an array's of no bound, and C++'s auto, const and reference, keep the list's first value, their declaration being none without it
%% ... AN `auto' AND A RANGE-FOR'S VARIABLE OF SUCH A LIST ARE NONE, with no word of their deduction and none at their uses (1.6.214): `auto x = { 1 2 };' said, with no <initializer_list>,
%% that its type is not deduced beside the list's word
ccl_rc_at(M, [V, T|R], Pre, Ts) :- M == 'expected \'}\'', reverse(Pre, Rs), ccl_rc_list_open(Rs, 0, 0, K, By, Rs1), memberchk(By, ['=', ':']), reverse(Rs1, P1), ccl_rc_stmt_start(P1, P0, St),
    ( By == ':' -> St = [tok(kw, for, L)|_] ; memberchk(tok(kw, auto, _), St) ), ( V = tok(p, '}', _) -> K1 is K - 1 ; K1 = K ), ccl_rc_block([T|R], K1, R1), R1 = [tok(p, X, L1)|R2], ( By == ':' -> X = ')', Mid = [tok(kw, while, L), tok(p, '(', L), tok(int, 0, L), tok(p, ')', L1)] ; X = ';', Mid = [tok(p, ';', L1)] ), !,
    ccl_rc_names(St), ( P0 == [], By == '=' -> Ts = R2 ; append(P0, Mid, P2), append(P2, R2, Ts) ).
ccl_rc_at(M, [V, T|R], Pre, Ts) :- M == 'expected \'}\'', reverse(Pre, Rs0), ( V = tok(p, '}', _) -> Rs = [V|Rs0] ; Rs = Rs0 ), ccl_rc_list_open(Rs, 0, 0, K, By, Rs1), reverse(Rs1, P1), ccl_rc_stmt_start(P1, P0, St),
    (   By == '=' -> \+ ( append(_, [tok(p, '[', _), tok(p, ']', _)|_], St) ; ccl_lang(cpp), member(X, [tok(kw, auto, _), tok(kw, const, _), tok(kw, constexpr, _), tok(p, '&', _), tok(p, '&&', _)]), memberchk(X, St) ), ccl_rc_block([T|R], K, R1), append(P1, R1, Ts)
    ;   St = [T0|_], \+ ccl_rc_declares(St), ccl_rc_block([T|R], K, R1), ccl_rc_to_semi(R1, [tok(p, ';', L)|R2]), ( T0 = tok(kw, return, _) -> S = [tok(id, '__builtin_unreachable', L), tok(p, '(', L), tok(p, ')', L), tok(p, ';', L)|R2] ; S = [tok(p, ';', L)|R2] ), append(P0, S, Ts) ), !.
ccl_rc_at(M, [V, T|R], Pre, Ts) :- M == 'expected \'}\'', ccl_rc_to_brace([T|R], R1), !, append(Pre, [V|R1], Ts).   % ... and one of two values, which goes on at its `}'
ccl_rc_at(M, [tok(kw, catch, L)|R], Pre, Ts) :- M == 'expected \'(\'', !, append(Pre, [tok(kw, catch, L), tok(p, '(', L), tok(p, '...', L), tok(p, ')', L)|R], Ts), ccl_rc_past_at(R).   % `catch { }', whose block clang reads
ccl_rc_at(M, [_|R], Pre, Ts) :- atom(M), sub_atom(M, 0, _, _, 'expected \'(\' after \''), !, ccl_rc_stmt_start(Pre, Pre1, _), ccl_rc_to_semi(R, R1), append(Pre1, R1, Ts).   % `if n > 2 ...;', a statement that is none
ccl_rc_at(M, [_|R], Pre, Ts) :- M == 'expected \')\'', ccl_rc_stmt_start(Pre, Pre1, St), St = [tok(kw, W, L)|_], memberchk(W, [if, while, switch]), !, ccl_rc_to_semi(R, R1), append(Pre1, [tok(p, ';', L)|R2], Ts), ( R1 = [tok(p, ';', _)|R2] -> true ; R2 = R1 ).
%% an expression that is missing: an enumerator's, whose name stands with the value after the last; an initializer's is left out with
%% its `=', a statement's with the statement up to its `;'
ccl_rc_at(M, [tok(p, '=', _)|R], Pre, Ts) :- M == 'expected expression', R = [tok(p, C, _)|_], memberchk(C, [',', '}']), ccl_rc_stmt_start(Pre, Pre1, _), append(Pre2, [tok(p, '{', _)], Pre1), ccl_rc_stmt_start(Pre2, _, Hd), memberchk(tok(kw, enum, _), Hd), !, append(Pre, R, Ts), length(R, K1), nb_setval('$ccl_rc_pastk', K1).
ccl_rc_at(M, [_|R], Pre, Ts) :- M == 'expected expression', R = [tok(p, C, L)|_], ccl_rc_stmt_start(Pre, Pre1, St), ccl_rc_depth(St, 0, 0),
    (   append(D, [tok(p, '=', _)|After], St), \+ memberchk(tok(p, '=', _), After), \+ memberchk(tok(p, ',', _), After), ccl_rc_declares(D) -> memberchk(C, [';', ',', '}']), append(Pre1, D, P2), append(P2, R, Ts)
    ;   last(Pre, _), append(_, [tok(p, '=', _)], St) -> fail
    ;   \+ ccl_rc_declares(St) -> ccl_rc_to_semi(R, R1), ( R1 = [tok(p, ';', _)|R2] -> true ; R2 = R1 ), append(Pre1, [tok(p, ';', L)|R2], Ts) ).
ccl_rc_at(M, [tok(p, '=', _)|R], Pre, Ts) :- M == 'expected expression', ccl_rc_stmt_start(Pre, _, St), ccl_rc_declares(St), ccl_rc_depth(St, 0, 0), R = [tok(p, C, _)|_], memberchk(C, [';', ',']), !, append(Pre, R, Ts).
ccl_rc_at(M, [tok(p, C, _)|R], Pre, Ts) :- memberchk(C, [')', ']']), sub_atom(M, 0, _, _, 'extraneous \''), \+ sub_atom(M, 0, _, _, 'extraneous closing'), !, append(Pre, R, Ts).
%% ... a statement that a name begins that nothing declares: the name alone, whose use the lowering says
ccl_rc_at(M, [tok(id, N, L)|R], Pre, Ts) :- sub_atom(M, 0, _, _, 'use of undeclared identifier'), nb_getval('$ccl_file', F), ( ccl_line_plain(L, F, L1) -> true ; L1 = L ), catch(dr_typo_use(F, L1, N, W, _), _, fail), memberchk(W, [return, goto, if, while, for, do, switch]), !,
    ( sub_atom(M, _, _, _, 'did you mean') -> true ; findall(X, dr_collect(F, error(not_lowered(undeclared_use(N)), where(file, line(L))), X), [Ws]), ccl_soft(error(said(Ws), where(file, line(L)))) ), append(Pre, [tok(kw, W, L)|R], Ts), ccl_rc_past_at(R).   % a name that clang corrects to a keyword is the keyword (1.6.214)
ccl_rc_at(M, [V|R], Pre, Ts) :- sub_atom(M, 0, _, _, 'use of undeclared identifier'), !, V = tok(_, _, L), ccl_rc_to_semi(R, R1), ( R1 = [tok(p, ';', _)|R2] -> true ; R2 = R1 ), ( sub_atom(M, _, _, _, 'did you mean') -> S = [tok(p, ';', L)|R2] ; S = [V, tok(p, ';', L)|R2] ), append(Pre, S, Ts).   % (a name that clang corrects is said by the stop)
%% ... the tokens before stand in a class's braces
%% ... a value and what begins another beside it, at the group's own depth
ccl_rc_second_value([A, B|Ts], 0, [A], [B|Ts]) :- ccl_rc_value_end(A), ( B = tok(id, _, _) ; B = tok(K, _, _), dr_syn_lit(K) ; B = tok(kw, W, _), dr_syn_stmt_word(W) ; B = tok(p, '{', _) ), !.
ccl_rc_second_value([A|Ts], D, [A|In1], In2) :- ( A = tok(p, X, _), memberchk(X, ['(', '[', '{']) -> D1 is D + 1 ; A = tok(p, X, _), memberchk(X, [')', ']', '}']) -> D1 is D - 1 ; D1 = D ),
    ( D1 =:= 0, D =:= 1, Ts = [B|_], ( B = tok(id, _, _) ; B = tok(K, _, _), dr_syn_lit(K) ; B = tok(kw, W, _), dr_syn_stmt_word(W) ; B = tok(p, '{', _) ) -> In1 = [], In2 = Ts ; ccl_rc_second_value(Ts, D1, In1, In2) ).
ccl_rc_in_record(Pre) :- reverse(Pre, Rs), ccl_rc_in_rec(Rs, 0).
ccl_rc_in_rec([tok(p, '}', _)|Rs], D) :- !, D1 is D + 1, ccl_rc_in_rec(Rs, D1).
ccl_rc_in_rec([tok(p, '{', _)|Rs], D) :- !, ( D > 0 -> D1 is D - 1, ccl_rc_in_rec(Rs, D1) ; ccl_rc_rec_head(Rs) ).
ccl_rc_in_rec([_|Rs], D) :- ccl_rc_in_rec(Rs, D).
ccl_rc_rec_head([tok(kw, W, _)|Rs]) :- memberchk(W, [class, struct, union]), !, \+ Rs = [tok(kw, enum, _)|_].
ccl_rc_rec_head([T|Rs]) :- \+ ( T = tok(p, X, _), memberchk(X, [';', '{', '}', ')', '=']) ), ccl_rc_rec_head(Rs).
%% ... they stand in a function's body: the outermost brace that is open has a parameter list before it
ccl_rc_in_body(Pre) :- append(Hd, [tok(p, '{', _)|_], Pre), !, memberchk(tok(p, '(', _), Hd), \+ memberchk(tok(p, '=', _), Hd), \+ ( member(tok(_, W, _), Hd), memberchk(W, [class, namespace]) ).
%% ... what no form tells: a function's body, or a declaration up to its `;', is left out, and its names say nothing
ccl_rc_leave(Ts0, Ts) :- ccl_rc_head(Ts0, 0, Head, R0), R0 = [tok(p, '{', L)|R], ccl_rc_fn_head(Head), !, ( ccl_rc_block(R, 1, Rest) -> true ; Rest = [] ), append(Head, [tok(p, '{', L), tok(id, '__builtin_unreachable', L), tok(p, '(', L), tok(p, ')', L), tok(p, ';', L), tok(p, '}', L)|Rest], Ts1),   % (no end of a body that a path reaches)
   
    ( ( nb_current('$ccl_rc_left', B), B == Head ; Ts1 == Ts0 ) -> ccl_rc_names(Head), Ts = Rest, nb_setval('$ccl_rc_again', out) ; nb_setval('$ccl_rc_left', Head), Ts = Ts1 ).
ccl_rc_leave(Ts0, Ts) :- ccl_rc_item_end(Ts0, 0, Left, Ts), ccl_rc_names(Left), nb_setval('$ccl_rc_again', out).   % the next item is one of its own
ccl_rc_head([], _, [], []).
ccl_rc_head([T|Ts], D, [], [T|Ts]) :- D =:= 0, T = tok(p, X, _), memberchk(X, ['{', ';', '=']), !.
ccl_rc_head([T|Ts], D, [T|Hs], R) :- ccl_rc_step(T, D, D1), ccl_rc_head(Ts, D1, Hs, R).
ccl_rc_step(tok(p, X, _), D, D1) :- memberchk(X, ['(', '[']), !, D1 is D + 1.
ccl_rc_step(tok(p, X, _), D, D1) :- memberchk(X, [')', ']']), !, D1 is max(0, D - 1).
ccl_rc_step(_, D, D).
ccl_rc_fn_head(Head) :- append(_, [tok(p, ')', _)], Head), \+ Head = [tok(kw, typedef, _)|_], !.
ccl_rc_block([tok(p, '{', _)|Ts], D, R) :- !, D1 is D + 1, ccl_rc_block(Ts, D1, R).
ccl_rc_block([tok(p, '}', _)|Ts], D, R) :- !, ( D =:= 1 -> R = Ts ; D1 is D - 1, ccl_rc_block(Ts, D1, R) ).
ccl_rc_block([_|Ts], D, R) :- ccl_rc_block(Ts, D, R).
%% a declaration's end: its `;' outside every brace, or the end of the file
ccl_rc_item_end([], _, [], []).
ccl_rc_item_end([T|Ts], D, [T|Ls], R) :- ( T = tok(p, '{', _) -> D1 is D + 1 ; T = tok(p, '}', _) -> D1 is max(0, D - 1) ; D1 = D ), ( D1 =:= 0, T = tok(p, ';', _) -> Ls = [], R = Ts ; ccl_rc_item_end(Ts, D1, Ls, R) ).
ccl_rc_names(Ts) :- findall(N, ( member(tok(id, N, _), Ts), \+ ccl_rc_unnamed_said(N) ), Ns0), nb_getval('$ccl_rc_names', Ns1), append(Ns0, Ns1, Ns2), sort(Ns2, Ns), nb_setval('$ccl_rc_names', Ns).
%% ... none that the read said nothing declares (1.6.214): `int j[zz];' of C took the word from each other use of zz in the file
ccl_rc_unnamed_said(N) :- nb_getval('$ccl_soft', Es), Es \== [], atomic_list_concat(['use of undeclared identifier \'', N, '\''], M), member(error(R, _), Es), compound(R), ( R = refusal(M0, _) -> M0 == M ; R = said(Ws), member(err(_, _, _, [M0]), Ws), M0 == M ), !.
ccl_rc_type_words([T|Ts], [T|Ws], R) :- ( ccl_rc_decl_word(T) ; T = tok(p, '*', _) ), !, ccl_rc_type_words(Ts, Ws, R).
ccl_rc_type_words(Ts, [], Ts).
%% ... the name before the innermost bracket of a kind that is open there
ccl_rc_open_name([T|Rs], D, O, N) :- ( T = tok(p, X, _) -> \+ memberchk(X, [';', '{', '}']), ( memberchk(X, [')', ']']) -> D1 is D + 1, ccl_rc_open_name(Rs, D1, O, N) ; memberchk(X, ['(', '[']) -> ( D =:= 0 -> X == O, Rs = [tok(id, N, _)|_] ; D1 is D - 1, ccl_rc_open_name(Rs, D1, O, N) ) ; ccl_rc_open_name(Rs, D, O, N) ) ; ccl_rc_open_name(Rs, D, O, N) ).
ccl_rc_open_in(V, Pre, O) :- append(Pre, [V], Pre2), reverse(Pre2, Rs), ccl_rc_open_name(Rs, 0, O, _).
%% ... the parenthesis that is open there, a named function's call: what stands before the call, the last first
ccl_rc_call_open([tok(p, '(', _), tok(id, _, _)|Rs], 0, Rs) :- !, \+ ( Rs = [T|_], ( T = tok(id, _, _) ; T = tok(p, '*', _) ; ccl_rc_decl_word(T) ) ).
ccl_rc_call_open([T|Rs], D, R) :- ( T = tok(p, X, _) -> \+ memberchk(X, [';', '{', '}']), ( X == ')' -> D1 is D + 1 ; X == '(' -> D1 is D - 1 ; D1 = D ) ; D1 = D ), ccl_rc_call_open(Rs, D1, R).
ccl_rc_to_paren([T|Ts], D, R) :- ( T = tok(p, ')', _), D =:= 0 -> R = [T|Ts] ; T = tok(p, '(', _) -> D1 is D + 1, ccl_rc_to_paren(Ts, D1, R) ; T = tok(p, ')', _) -> D1 is D - 1, ccl_rc_to_paren(Ts, D1, R) ; \+ T = tok(p, ';', _), ccl_rc_to_paren(Ts, D, R) ).
ccl_rc_jump_end(R, L, R2) :- ccl_rc_to_semi(R, R1), ( R1 = [tok(p, ';', _)|_] -> R2 = R1 ; R2 = [tok(p, ';', L)|R1] ).
%% ... a statement's tokens use a name, no call's and no member's, that nothing declares: the reader has it not, and no token before the statement is it
ccl_rc_undeclared([T|Ts], Pv, Pre1) :- ( T = tok(id, N, _), \+ memberchk(Pv, [tok(p, '.', _), tok(p, '->', _), tok(kw, goto, _)]), \+ Ts = [tok(p, '(', _)|_], \+ memberchk(tok(id, N, _), Pre1), \+ ( catch(ccl_type_of(id(N), Ty), _, fail), Ty \== unknown ) -> true ; ccl_rc_undeclared(Ts, T, Pre1) ).
ccl_rc_to_brace([T|Ts], R) :- ( T = tok(p, '}', _) -> R = [T|Ts] ; T = tok(p, X, _), memberchk(X, [';', '{']) -> fail ; ccl_rc_to_brace(Ts, R) ).
%% the outermost list that holds the fault: its braces, what opens it -- a `=' or a call's `(' -- and the tokens before
ccl_rc_list_open([T|Ts], D, K0, K, By, R) :- T = tok(p, X, _), ( memberchk(X, ['{', '(', '[', ')', ']', '}', ';', '=']) -> true ; X == ':', D =:= 0, K0 > 0 ), !,
    (   memberchk(X, [')', ']', '}']) -> D1 is D + 1, ccl_rc_list_open(Ts, D1, K0, K, By, R)
    ;   X == '=', D =:= 0, K0 > 0 -> K = K0, By = '=', R = Ts
    ;   X == ':' -> D =:= 0, K0 > 0, K = K0, By = ':', R = Ts
    ;   memberchk(X, [';', '=']) -> D > 0, ccl_rc_list_open(Ts, D, K0, K, By, R)
    ;   D > 0 -> D1 is D - 1, ccl_rc_list_open(Ts, D1, K0, K, By, R)
    ;   X == '{' -> K1 is K0 + 1, ccl_rc_list_open(Ts, 0, K1, K, By, R)
    ;   X == '(' -> K0 > 0, K = K0, By = '(', R = Ts ).
ccl_rc_list_open([_|Ts], D, K0, K, By, R) :- ccl_rc_list_open(Ts, D, K0, K, By, R).
%% an enumerator's rest left out, past the next `,' or to the `}'
ccl_rc_enum_sep([], []).
ccl_rc_enum_sep([T|Ts], R) :- ( T = tok(p, ',', _) -> R = Ts ; T = tok(p, '}', _) -> R = [T|Ts] ; T = tok(p, O, _), memberchk(O-C, ['('-')', '['-']', '{'-'}']) -> ( ccl_rc_past_close(Ts, [C], R1) -> true ; R1 = [] ), ccl_rc_enum_sep(R1, R) ; ccl_rc_enum_sep(Ts, R) ).
%% what stands past the bracket that closes an open one, those in it matched
ccl_rc_past_close([T|Ts], [C|Cs], R) :- ( T = tok(p, C, _) -> ( Cs == [] -> R = Ts ; ccl_rc_past_close(Ts, Cs, R) ) ; T = tok(p, O, _), memberchk(O-C1, ['('-')', '['-']', '{'-'}']) -> ccl_rc_past_close(Ts, [C1, C|Cs], R) ; ccl_rc_past_close(Ts, [C|Cs], R) ).
ccl_rc_decl_skip([], []).
ccl_rc_decl_skip([tok(p, O, _)|Ts], R) :- memberchk(O-C, ['('-')', '['-']']), !, ( ccl_rc_past_close(Ts, [C], R1) -> true ; R1 = [] ), ccl_rc_decl_skip(R1, R).
ccl_rc_decl_skip([T|Ts], R) :- ( T = tok(p, ';', _) -> R = Ts ; T = tok(p, '}', _) -> R = [T|Ts] ; T = tok(p, '{', _) -> ( ccl_rc_block(Ts, 1, R1) -> true ; R1 = [] ), ( R1 = [tok(p, X, _)|R2], memberchk(X, [',', '{', ';']) -> ( X == ';' -> R = R2 ; ccl_rc_decl_skip(R1, R) ) ; R = R1 ) ; ccl_rc_decl_skip(Ts, R) ).
%% ... a value's name of the statement that no file's declaration, no enumerator and no token before it in an open block has
ccl_rc_nameless(St, Pre) :- append(P0, [tok(id, N, _)|R0], St), atom(N), \+ ( last(P0, tok(p, O, _)), memberchk(O, ['.', '->']) ), \+ R0 = [tok(p, '(', _)|_], \+ sub_atom(N, 0, _, _, '__'), \+ sub_atom(N, 0, _, _, '$'),
    \+ ( member(G, [ccl_declared(N, _), ccl_enum_value(N, _), ccl_typedef_of(N, _)]), catch(G, _, fail) ), reverse(Pre, Rs), \+ ccl_rc_seen(Rs, N), !.
ccl_rc_seen([T|Rs], N) :- ( T = tok(id, N, _) -> true ; ccl_rc_over(T, Rs, Rs1) -> ccl_rc_seen(Rs1, N) ; ccl_rc_seen(Rs, N) ).
%% ... past a closed block, and a for that a `;' ends
ccl_rc_over(tok(p, '}', _), Rs, Rs1) :- ccl_rc_opening(Rs, 1, '{', '}', Rs1).
ccl_rc_over(tok(p, ';', _), [tok(p, ')', _)|Rs], Rs1) :- ccl_rc_opening(Rs, 1, '(', ')', [tok(kw, for, _)|Rs1]).
ccl_rc_opening([tok(p, P, _)|Rs], D, O, C, R) :- memberchk(P, [O, C]), !, ( P == C -> D1 is D + 1 ; D1 is D - 1 ), ( D1 =:= 0 -> R = Rs ; ccl_rc_opening(Rs, D1, O, C, R) ).
ccl_rc_opening([_|Rs], D, O, C, R) :- ccl_rc_opening(Rs, D, O, C, R).
%% (a parenthesis is passed whole, the `;'s of a for's head with it, as clang's SkipUntil does)
ccl_rc_paren_whole(Ts, R) :- append(In, [tok(p, ')', _)|R], Ts), \+ ( member(tok(p, X, _), In), memberchk(X, ['{', '}']) ), findall(1, member(tok(p, '(', _), In), Os), findall(1, member(tok(p, ')', _), In), Cs), Os == Cs, !.
ccl_rc_to_semi([], []).
ccl_rc_to_semi([T|Ts], R) :- ( T = tok(p, X, _), memberchk(X, [';', '}']) -> R = [T|Ts] ; T = tok(p, '(', _), ccl_rc_past_close(Ts, [')'], R1) -> ccl_rc_to_semi(R1, R) ; T = tok(p, '{', _) -> ( ccl_rc_block(Ts, 1, R1) -> true ; R1 = [] ), ccl_rc_to_semi(R1, R) ; ccl_rc_to_semi(Ts, R) ).
%% the tokens before the fault, cut where its statement or its declaration begins
ccl_rc_stmt_start(Pre, Pre1, St) :- reverse(Pre, Rs), ccl_rc_back(Rs, 0, [], St, Rs1), reverse(Rs1, Pre1).
ccl_rc_back([], _, St, St, []).
ccl_rc_back([T|Ts], D, St0, St, R) :- ( T = tok(p, X, _), memberchk(X, [')', ']', '}']) -> ( X == '}', D =:= 0 -> St = St0, R = [T|Ts] ; D1 is D + 1, ccl_rc_back(Ts, D1, [T|St0], St, R) )
    ; T = tok(p, X, _), memberchk(X, ['(', '[', '{']) -> ( D =:= 0, X == '{' -> St = St0, R = [T|Ts] ; D1 is max(0, D - 1), ccl_rc_back(Ts, D1, [T|St0], St, R) )
    ; T = tok(p, X, _), memberchk(X, [';', ':']), D =:= 0 -> St = St0, R = [T|Ts] ; ccl_rc_back(Ts, D, [T|St0], St, R) ).
%% the tokens up to one of a kind that no bracket of theirs holds, and what follows from it on
ccl_rc_part(Ts, C, As, R) :- ccl_rc_part(Ts, C, 0, As, R).
ccl_rc_part([T|Ts], C, D, As, R) :- ( T = tok(p, C, _), D =:= 0 -> As = [], R = [T|Ts] ; T = tok(p, X, _), memberchk(X, [')', ']', '}']), D =:= 0 -> fail ; ccl_rc_depth([T], D, D1), As = [T|As1], ccl_rc_part(Ts, C, D1, As1, R) ).
ccl_rc_depth([], D, D).
ccl_rc_depth([T|Ts], D0, D) :- ( T = tok(p, X, _), memberchk(X, ['(', '[', '{']) -> D1 is D0 + 1 ; T = tok(p, X, _), memberchk(X, [')', ']', '}']) -> D1 is D0 - 1 ; D1 = D0 ), ccl_rc_depth(Ts, D1, D).
%% the tokens begin a declaration: a type word, or a name and a name after its stars
ccl_rc_declares([T|_]) :- ccl_rc_decl_word(T), !.
ccl_rc_declares([tok(id, _, _)|Ts]) :- ccl_rc_stars(Ts, [tok(id, _, _)|_]).
ccl_rc_stars([tok(p, '*', _)|Ts], R) :- !, ccl_rc_stars(Ts, R).
ccl_rc_stars(Ts, Ts).
ccl_rc_in_for(Pre, LO) :- reverse(Pre, Rs), ccl_rc_innermost(Rs, 0, [tok(p, '(', LO), tok(kw, for, _)|_]), !.
ccl_rc_type_first(T) :- ( T = tok(kw, _, _) -> ccl_rc_decl_word(T) ; T = tok(id, W, _), nb_current('$dr_syn_types', Tys), memberchk(W, Tys) ).
%% ... but not a type's name that an object hides there (1.6.218): `int n4(int T) { int z = (T)T; ... }' under `typedef int T;' declares nothing after the `;' that is missing
ccl_rc_hidden_here(tok(id, W, _), [V|Pre]) :- reverse(Pre, Rs), dr_sh_back([V|Rs], 0, W).
ccl_rc_decl_word(tok(kw, W, _)) :- memberchk(W, [void, char, short, int, long, float, double, signed, unsigned, '_Bool', bool, static, extern, const, volatile, auto, register, struct, union, enum, typedef, inline, constexpr, thread_local]).
%% an enumeration's body with each value left out that is no literal
ccl_rc_enum(Ts0, Ts) :- append(Pre, [tok(p, '{', L)|R0], Ts0), \+ memberchk(tok(p, ';', _), Pre), !, ccl_rc_enum_(R0, R), append(Pre, [tok(p, '{', L)|R], Ts).
ccl_rc_enum(Ts, Ts).
ccl_rc_enum_([], []).
ccl_rc_enum_([tok(p, '}', L)|Ts], [tok(p, '}', L)|Ts]) :- !.
ccl_rc_enum_([tok(p, '=', L), tok(int, V, L1), T|Ts0], [tok(p, '=', L), tok(int, V, L1)|Ts]) :- T = tok(p, X, _), memberchk(X, [',', '}']), !, ccl_rc_enum_([T|Ts0], Ts).
ccl_rc_enum_([tok(p, '=', _)|Ts0], Ts) :- !, ccl_rc_enum_value(Ts0, 0, Ts1), ccl_rc_enum_(Ts1, Ts).
ccl_rc_enum_([T|Ts0], [T|Ts]) :- ccl_rc_enum_(Ts0, Ts).
ccl_rc_enum_value([T|Ts], D, R) :- ( D =:= 0, T = tok(p, X, _), memberchk(X, [',', '}']) -> R = [T|Ts] ; ccl_rc_step(T, D, D1), ccl_rc_enum_value(Ts, D1, R) ).
ccl_rc_enum_value([], _, []).
%% the read's errors wait for their places in the lowering's words, and its names left out say nothing
ir_rc_soft :- ( nb_current('$ccl_soft', Es0), is_list(Es0) -> true ; Es0 = [] ), reverse(Es0, Es00), maplist(dr_en_own_line, Es00, Es1), findall(L-E, ( member(E, Es1), ir_rc_place(E, P, L0), ( P == none -> L = L0 ; catch(dr_top_include_line(P, L), _, fail) -> true ; L = 0 ) ), LEs), keysort(LEs, Ss), forall(member(_-E, Ss), ir_rc_pend(E, file)),   % in the order of the text: the walk of the definitions comes at the read's end
    ( nb_current('$ccl_rc_own', Eo), Eo \== none -> ir_rc_words(W), nb_setval('$ir_rc_first', f(Eo, W)) ; true ),   % a stop with no words of clang's, said where no error of clang's is
    ( nb_current('$ccl_rc_names', Ns), is_list(Ns) -> true ; Ns = [] ), nb_setval('$ir_apoison', Ns), ( nb_current('$ccl_rc_members', Ms), is_list(Ms) -> true ; Ms = [] ), nb_setval('$ir_mpoison', Ms).

%% ... a header's stands at its #include, one of a second definition in a header included twice at the second #include
ir_rc_top_line(error(W, Pv), P, L) :- once(( nonvar(Pv), ( Pv = prev(_, _, _) ; Pv = sd(_, _, scope, _, _) ) ; W = not_lowered(redefinition(_)) )), findall(L1, ( nb_current('$dr_inc_chains', Cs), member(P-[_-L1|_], Cs) ), [_, L|_]), integer(L), !.
ir_rc_top_line(_, P, L) :- dr_top_include_line(P, L).

%% ---- clang's notes of an error -------------------------------------------------------------------------------------------
%% AN ERROR'S NOTE NAMES THE OTHER PLACE THAT IT IS ABOUT (1.6.196): the earlier definition or declaration of a name, the case that
%% has the value, the declaration of a const object, the parameter that an argument is passed to, the function that is called
%% with another count, the declaration of an incomplete tag. The refusal gives what only the lowering knows ('$ir_fail_note'):
%% the callee, the parameter, the earlier case; the place of a declaration is found among the file's tokens, once, after the
%% error (dr_en_decl/5). None is said where the place is not found
ir_fail_noted(What, Note) :- ir_where(What, W), nb_setval('$ir_fail_note', Note), throw(error(not_lowered(What), W)).
ir_rc_the_note(error(not_lowered(W), _), N) :- compound(W), ir_rc_passing(W), nb_current('$ir_arg_note', a(C, DL, I, PN)), !, N = param(C, DL, I, PN).
ir_rc_the_note(error(not_lowered(W), _), N) :- compound(W), ir_rc_the_lib(W, N0), !, N = N0.
ir_rc_the_note(_, N) :- nb_current('$ir_fail_note', N0), N0 \== none, !, ( N0 = callee(F) -> ( nb_current('$ccl_rc_kept_lib', KLs), memberchk(F, KLs) -> N = callee(F, lib) ; atom(F), \+ ir_block_declared(F), ccl_nm_get('$ir_fdecls', F, DL) -> N = callee(F, DL) ; atom(F), ir_block_declared(F) -> N = callee(F, block) ; atom(F), ccl_lang(c), \+ catch(dr_lib_fn(F, _, _), _, fail), \+ dr_lib_untyped(F) -> N = callee(F, lib) ; N = none ) ; N = N0 ).
ir_rc_the_note(_, none).
ir_rc_the_lib(W, lib(C, I)) :- ir_rc_passing(W), nb_current('$ir_arg_note', lib(C, I)).
ir_rc_passing(W) :- W =.. [F|As], memberchk(F, [c_int_conversion, ptr_conversion, site_conversion, block_conversion, void_value]), memberchk(passing, As), !.
%% the note of the error E said in the file F, of its own note N, else of its kind
dr_error_note(F0, E, N0) :- E = error(_, W), ( E = error(not_lowered(access(A, C, M)), _), catch(cpp_acc_noted(C, M, A, N1), _, fail) -> ( ( N0 = acc_on(S), AT9 = 'can only access this member on an object of type ''' ; N0 = acc_name(S), AT9 = 'must name member using the type of the current context ''' ), N1 = gnotes([n(Pl, _)]) -> dr_class_spelled(S, ST), N = gnotes([n(Pl, [AT9, ST, ''''])]) ; N = N1 ) ; N = N0 ),   % where a member has its access (1.6.214), or of which class the object may be (1.6.219)
    dr_where_file(F0, W, F), ( catch(dr_en(E, N, F), _, fail) -> true ; dr_en_macros(E, N, F) -> true ; true ), nb_setval('$ir_fail_note', none).
%% ... a definition before it that a macro of the file writes, `FN(a)' over `#define FN(name) int name(void) { ... }', is looked for in the tokens with the macros in place (1.6.214):
%% the note was not said
dr_en_macros(E, N, F) :- atom(F), dr_en_line(E, L0), integer(L0), catch(dr_xtok_file(F, _, _), _, fail), nb_setval('$dr_en_x', F), ( catch(dr_en(E, N, F), _, fail) -> true ; true ), nb_setval('$dr_en_x', none).
dr_en(E, param(C, DL, I, PN), F) :- !, dr_en_line(E, L), dr_warn_note(noted(none, param(C, DL, I, PN)), F, L).
dr_en(E, lib(C, I), F) :- !, dr_lib_decl(F, C, P, DL), !, dr_en_line(E, L), dr_warn_note(noted(none, param_in(P, C, DL, I)), F, L).
dr_en(E, callee(N, block), F) :- !, dr_en_line(E, L), dr_en_any(F, N, L, L0), dr_note_line(F, L0, ['''', N, ''' declared here']).
dr_en(_, callee(N, lib), F) :- !, dr_lib_decl(F, N, P, DL), !, dr_note_line(P, DL, ['''', N, ''' declared here']).   % a library function's, which no builtin of clang's is (1.6.214): `perror();' named its declaration nowhere
dr_en(_, callee(N, DL), F) :- !, \+ dr_lib_fn(N, _, _), ( catch('$ir_hfile'(N, P), _, fail), atom(P) -> PF = P ; PF = F ), ( catch(dr_name_line(PF, DL, N, L1), _, fail) -> true ; L1 = DL ), dr_note_line(PF, L1, ['''', N, ''' declared here']).
dr_en(_, cands(N, L, CN, Ws), F) :- !, dr_en_cands(F, N, L, CN, Ls), forall(( member(c(I, T), Ws), nth1(I, Ls, L0) ), ( dr_en_cand(T, Tx), dr_note_line(F, L0, Tx) )).
dr_en(E, both(N1, N2), F) :- !, ignore(dr_en(E, N1, F)), ignore(dr_en(E, N2, F)).
dr_en(_, absover, _) :- !, forall(dr_abs_decl(P, L), dr_note_line(P, L, ['candidate function'])).   % 1.6.196 (cpp_abs_ambiguous/1)
dr_en(_, inc(N, P), F) :- !, dr_en_toks(F, Ts), member(K, [struct, class, union]), dr_en_first_tag(Ts, K, N, 1000000000, L0), !,
    ( P == none -> dr_note_line(F, L0, ['\'', N, '\' is incomplete']) ; dr_note_line(F, L0, ['\'', N, '\' is not defined, but forward declared here; conversion would be valid if it was derived from \'', P, '\'']) ).   % a pointer to a class declared alone (1.6.214, cpp_inc_note/3)
dr_en(_, mcands(Ws), F) :- !, forall(member(c(L, T), Ws), ( ( T = disabled(_) -> dr_en_cand(T, Tx) ; Tx = [T] ), dr_note_line(F, L, Tx) )).
dr_en(_, tcands(N, L, CN, Ws), F) :- !, findall(LT, member(c(at(LT), _), Ws), LTs), dr_en_back(F, L, Rs0), exclude(dr_en_on(L), Rs0, Rs), dr_en_all(Rs, N, [], Ls0), findall(X, ( member(X, Ls0), \+ memberchk(X, LTs) ), Ls1), length(LTs, NT), length(Ls1, NP), ( NP =:= CN - NT -> Ls = Ls1 ; dr_en_less(LTs, Ls0, Ls3), length(Ls3, N0), N0 =:= CN - NT -> Ls = Ls3 ; Ls = [] ), forall(member(W, Ws), ( W = n(_, _) -> dr_en(none, gnotes([W]), F) ; W = c(P, T), ( P = at(L0) ; P = nth(I), nth1(I, Ls, L0) ) -> ( T = disabled(_) -> dr_en_cand(T, Tx) ; Tx = [T] ), dr_note_line(F, L0, Tx) ; true )).
dr_en(_, cands_at(Ws), F) :- !, forall(member(c(L0, T), Ws), dr_note_line(F, L0, ['candidate function not viable: ', T])).
dr_en(E, inst(C, L), F) :- catch('$cpp_nest_bad'(C), _, fail), !, dr_ci_notes([m(C, L)], F), dr_en_value(E, F).   % (1.6.214, cpp_nested_try/3)
dr_en(E, inst(C, L), F) :- !, dr_class_spelled(C, S), dr_note_line(F, L, ['in instantiation of template class \'', S, '\' requested here']).
dr_en(_, gone(Ns), F) :- !, forall(member(N, Ns), dr_en_gone(N, F)).
dr_en(_, ctors(C, Ws), F) :- !, dr_en_class_line(F, C, CL), forall(member(c(L0, K, T), Ws), ( ( L0 == class -> L = CL ; L = L0 ), ( K == copy -> Kw = ' (the implicit copy constructor)' ; K == move -> Kw = ' (the implicit move constructor)' ; K == default -> Kw = ' (the implicit default constructor)' ; Kw = '' ), ( K == whole -> dr_note_line(F, L, [T]) ; dr_note_line(F, L, ['candidate constructor', Kw, ' not viable: ', T]) ) )).
dr_en(E, insts(Cs, Nt, _), F) :- !, dr_ci_notes(Cs, F), ( E = error(not_lowered(W), _), cpp_pure_word(W, C1), cpp_pure_term(C1, P) -> dr_en(E, P, F) ; dr_en(E, Nt, F) ).   % an error of a class template's instance (1.6.214, cpp_instance_faults/4)
dr_en(_, gnotes(Ns), F) :- !, forall(member(n(At, Ps), Ns), ( dr_en_part_line(At, F, L) -> dr_note_line(F, L, Ps) ; At = ctok(concept(C), K, N), catch(dr_lib_concept(C, K, N, H, L), _, fail) -> dr_note_line(H, L, Ps) ; true )).
dr_en(_, math_using(N, TL, H), F) :- !, ccl_resolve_include(system(H), F, P), atom_concat(V, H, P), atomic_list_concat([V, '__math'], D), directory_files(D, Fs0), atom_concat(N, '(', NP), atomic_list_concat(['::', N, ';'], UN),
    member(F0, Fs0), sub_atom(F0, _, 2, 0, '.h'), atomic_list_concat([D, '/', F0], TF), dr_file_lines(TF, Ss), nth1(TL, Ss, S0), dr_en_holds(S0, NP), !, dr_file_lines(P, Us), nth1(UL, Us, S1), dr_en_holds(S1, 'using std::__math'), dr_en_holds(S1, UN), !,
    dr_note_line(TF, TL, ['target of using declaration']), dr_note_line(P, UL, ['using declaration']).   % (1.6.196, cpp_math_target/3)
dr_en(_, member_at(M, L), F) :- !, dr_note_line(F, L, ['''', M, ''' declared here']).
dr_en(error(not_lowered(redefinition(N)), where(_, line(L))), prev_at(definition, here(P, L)), F) :- P == F, dr_en_twice(def, N, L, P), !.   % C++'s own line, a header's twice (1.6.204)
dr_en(_, prev_at(K, here(F0, L)), F) :- !, ( F0 == none -> F1 = F ; F1 = F0 ), dr_note_line(F1, L, ['previous ', K, ' is here']).
dr_en(_, case(L), F) :- !, dr_note_line(F, L, ['previous case defined here']).
dr_en(error(refusal(_, here(_, _)), Pv), _, F) :- nonvar(Pv), Pv = prev(K, N, L), !, dr_en_prev(K, N, L, F).
dr_en(error(refusal(_, here(F, L)), Pv), _, _) :- nonvar(Pv), Pv = sd(N, here(F0, L0), Wh, Nt, Fl), !,   % a second declaration in a scope (1.6.204, ccl_scope_dups/3)
    ( F0 == F, L0 == L, Wh == scope, dr_en_many(F) -> dr_en_twice(sd, N, L, F) ; dr_note_line(F0, L0, [Nt]) ),
    ( Fl = nodecl -> dr_ir_warnings_([w(tokw('declaration does not declare anything', ' [-Wmissing-declarations]'), none, L)], F, F) ; true ).
dr_en(error(refusal(_, here(F0, L)), Pv), _, F) :- nonvar(Pv), Pv = nearest(C), !, ( ccl_lang(cpp) -> true ; dr_note_line(F0, L, ['did you mean ''', C, '''?']) ),   % clang's correction (1.6.199, ccl_use_nearest/6)
    ( ccl_lang(cpp) -> ccl_include_path(Ds), member(D, Ds), atom(D), \+ sub_atom(D, _, _, _, 'c++'), ccl_dir_file(D, 'stdio.h', P) ; nb_current('$dr_inc_chains', Cs), member(P-_, Cs), P \== F ), catch(dr_en_lib(P, C, DL), _, fail), !, dr_note_line(P, DL, ['''', C, ''' declared here']).   % in C++ the C library's own header, which libc++'s wrapper includes
dr_en(error(ownership(redefinition, N, _), where(_, line(L))), _, F) :- !, dr_en_same(F, N, L, L0), dr_note_line(F, L0, ['previous definition is here']).
dr_en(error(not_lowered(redef_type(redefinition, N, _, _)), where(Fn, line(L))), _, F) :- Fn \== file, !, dr_en_same(F, N, L, L0), dr_note_line(F, L0, ['previous definition is here']).
dr_en(error(ownership(redefinition_param, N, _), where(_, line(L0))), _, F) :- !, ( catch(dr_dup_lines(F, L0, N, _, L), _, fail) -> true ; L = L0 ),   % (its note is the error's own, dr_dup_param/3)
    ( ccl_lang(c), \+ ccl_c_at_least(23) -> dr_ir_warnings_([w(tokw('omitting the parameter name in a function definition is a C23 extension', ' [-Wc23-extensions]'), none, L)], F, F) ; true ).   % ... whose second name clang drops
dr_en(error(not_lowered(goto_into_vla(N)), where(_, line(L))), _, F) :- !, dr_en_vla(F, N, L, L0), dr_note_line(F, L0, ['jump bypasses initialization of variable length array']).
dr_en(error(not_lowered(jump_bypass(_)), _), jumps(Ns), F) :- !, forall(member(n(L, K), Ns), ( dr_en_jump_line(K, L, F, L1), memberchk(K-W, [target-'possible target of indirect goto statement', init-'jump bypasses variable initialization', dtor-'jump bypasses variable with a non-trivial destructor', cleanup-'jump bypasses initialization of variable with __attribute__((cleanup))', try-'jump bypasses initialization of try block', catch-'jump bypasses initialization of catch block', stmt_expr-'jump enters a statement expression', vla-'jump bypasses initialization of variable length array', vla_typedef-'jump bypasses initialization of VLA typedef']) -> ( K == vla_typedef, dr_en_toks(F, Ts), memberchk(tok(kw, using, L), Ts) -> W1 = 'jump bypasses initialization of VLA type alias' ; W1 = W ), dr_note_line(F, L1, [W1]) ; true )).
dr_en(error(not_lowered(jump_bypass(goto)), where(_, line(L))), _, F) :- !, dr_en_vla(F, _, L, L0), dr_note_line(F, L0, ['jump bypasses initialization of variable length array']).
dr_en(error(ownership(multi_default, _, _), where(_, line(_))), default(L0), F) :- !, dr_note_line(F, L0, ['previous case defined here']), ( catch(dr_text_mnotes(F, L0, 'multiple default labels', MNs), _, fail) -> dr_mnote_one(MNs) ; true ).
dr_en(error(ownership(label_twice, N, _), where(_, line(L))), _, F) :- !, dr_en_label(F, N, L, L0), dr_note_line(F, L0, ['previous definition is here']).
dr_en(error(not_lowered(const_var(N, _)), where(_, line(L))), _, F) :- !, dr_en_const(N, L, F).
dr_en(error(not_lowered(const_static(N, _)), where(_, line(L))), _, F) :- !, ( dr_en_scoped_const(F, N, L, L0) -> dr_note_line(F, L0, ['static data member ''', N, ''' declared const here']) ; true ).
dr_en(error(ownership(assign_to_const, N, const_type(_)), where(_, line(L))), _, F) :- !, dr_en_const(N, L, F).
dr_en(error(not_lowered(W), _), Nt, F) :- ( W = access(A, C, N) ; W = part_ctor_access(_, A, C), N = '$ctor' ; W = throw_dtor_access(A, C), N = '$dtor' ), !, dr_en_toks(F, Ts), dr_acc_note(Ts, A, C, N, Nt, F).
dr_en(error(not_lowered(const_data_member(_, Fs)), where(_, line(L))), _, F) :- is_list(Fs), !, dr_en_toks(F, Ts), forall(( member(f(M, Nd, C), Fs), dr_en_const_line(F, Ts, C, M, L, L1) ), ( ( Nd == nested -> NW = 'nested ' ; NW = '' ), dr_note_line(F, L1, [NW, 'data member ''', M, ''' declared const here']) )).   % each of them (1.6.214)
dr_en(error(not_lowered(X), where(_, line(L))), _, F) :- ( X = const_member(M, _), C = none ; X = const_member(M, _, C) ), !, dr_en_toks(F, Ts), dr_en_const_line(F, Ts, C, M, L, L1), dr_note_line(F, L1, ['non-static data member ''', M, ''' declared const here']).
dr_en(error(not_lowered(W), _), _, F) :- W =.. [K, A|_], memberchk(K, [incomplete_var, incomplete_new, incomplete_sizeof, incomplete_elem, incomplete_result, incomplete_field, incomplete_member, incomplete_base]), dr_spec_decl(A, SL), !, dr_note_line(F, SL, ['forward declaration of ''', A, '''']).   % an explicit specialization that is only declared (1.6.285)
dr_en(error(not_lowered(W), where(_, line(L))), _, F) :- W =.. [K, A|_], memberchk(K, [incomplete_var, incomplete_new, incomplete_sizeof, incomplete_elem, incomplete_result, incomplete_tentative, incomplete_field, incomplete_member, incomplete_base]), atom(A), \+ ( K == incomplete_sizeof, sub_atom(A, _, 1, 0, ']') ), dr_en_tag(A, Key, Tag), !,
    dr_en_toks(F, Ts), ( K == incomplete_field, member(Key1, [struct, class, union]), dr_en_inside(Ts, Key1, Tag, L, L0) -> dr_en_qualified(Ts, Key1, Tag, L0, Tq), dr_note_line(F, L0, ['definition of ''', Tq, ''' is not complete until the closing ''}''']) ; true ),
    \+ integer(L0), ( ccl_lang(cpp), dr_en_scoped_tag(Ts, A, L, L0, Tx) -> true ; dr_en_first_tag(Ts, Key, Tag, L, L0) ), ( nonvar(Tx) -> true ; ccl_lang(cpp) -> dr_en_qualified(Ts, _, Tag, L0, Tx) ; atomic_list_concat([Key, ' ', Tag], Tx) ), dr_note_line(F, L0, ['forward declaration of ''', Tx, '''']).
%% THE PURE VIRTUAL FUNCTIONS THAT MAKE A CLASS ABSTRACT (1.6.214; clang's note_pure_virtual_function, Sema::DiagnoseAbstractType): under a
%% class's first such error one note a function that has no overrider that is not pure, at its declaration, the bases' first: `note:
%% unimplemented pure virtual method 'f' in 'A'', the class the one that the error names. None had one
dr_en(error(not_lowered(W), _), pure(C, Cn, Ps), F) :- cpp_pure_word(W, C1), C1 == C, !,
    ( nb_current('$dr_pure_said', Sd) -> true ; Sd = [] ), \+ memberchk(F-C, Sd), ( nb_current('$dr_dry', yes) -> true ; nb_setval('$dr_pure_said', [F-C|Sd]) ),
    forall(member(p(M, L), Ps), ( ( catch(ccl_line_plain(L, P, L1), _, fail) -> true ; P = F, L1 = L ), dr_note_line(P, L1, ['unimplemented pure virtual method ''', M, ''' in ''', Cn, '''']) )).
%% ... and a final base's class (1.6.214)
dr_en(error(not_lowered(final_base(B)), _), _, F) :- !, dr_class_spelled(B, S), atomic_list_concat(Ps, '::', S), last(Ps, N), dr_en_class_line(F, N, L), dr_note_line(F, L, ['\'', N, '\' declared here']).
%% ... a member written in a const member function (1.6.196): the function's own place, by its class's scopes
dr_en(error(ownership(assign_to_const, _, const_method(M)), where(_, line(L))), _, F) :- !, dr_en_method(F, M, L).
dr_en(error(not_lowered(const_method_member(M)), where(_, line(L))), _, F) :- !, dr_en_method(F, M, L).
dr_en_value(E, F) :- ( E = error(not_lowered(static_assert_of(_, _, Nt, _)), where(_, line(L))), Nt \== none -> dr_note_line(F, L, ['expression evaluates to \'', Nt, '\'']) ; true ).
%% WHERE A MEMBER'S ACCESS IS DECLARED (1.6.214; clang's DiagnoseBadAccess): `note: declared private here' at the member's own line where an
%% access label stands before it in its class, `implicitly declared private here' where the class's key gives it; a member that a base's
%% own access closes is `constrained by private inheritance here' at the base's and `member is declared here' at its own; and a protected
%% one named through an object of another class says of which class one could be. Read off the class's own tokens: a data member's line is
%% in no tree. No note where the file has not the class's body, or where two constructors of one access stand on two lines
dr_acc_note(Ts, A, C, N, Nt, F) :- ( catch(dr_decl_class(C, N, D), _, fail) -> true ; D = C ),
    (   Nt = acc_on(S) -> dr_acc_at(Ts, D, N, _, L, _), dr_class_spelled(S, T), dr_note_line(F, L, ['can only access this member on an object of type ''', T, ''''])
    ;   D \== C -> dr_acc_at(Ts, D, N, _, L, _), dr_acc_head(Ts, C, Key, Bs, _), dr_acc_base(Bs, Key, none, A, BL, Hb), dr_note_line(F, BL, ['constrained by ', Hb, A, ' inheritance here']), dr_note_line(F, L, ['member is declared here'])
    ;   findall(L1-H1, dr_acc_at(Ts, C, N, A, L1, H1), Ls), sort(Ls, [L-H]), ( H == implicit -> W = 'implicitly declared ' ; W = 'declared ' ), dr_note_line(F, L, [W, A, ' here']) ).
dr_method_name(operator(conv(T)), S) :- !, ir_type_text(T, S0), atom_concat('operator ', S0, S).
dr_method_name(operator(O), S) :- !, atom_concat(operator, O, S).
dr_method_name(M, M).
dr_acc_name(C, N) :- ( catch('$cpp_inst'(C, inst(T, _)), _, fail) -> true ; T = C ), cpp_last_segment(T, N).
dr_acc_head(Ts, C, Key, Bs, Body) :- dr_acc_name(C, Nm), append(_, [tok(kw, Key, _), tok(id, Nm, _)|R0], Ts), memberchk(Key, [class, struct, union]), ( R0 = [tok(id, final, _)|R1] -> true ; R1 = R0 ),
    ( R1 = [tok(p, '{', _)|Body] -> Bs = [] ; R1 = [tok(p, ':', _)|R2], append(Bs, [tok(p, '{', _)|Body], R2) ), !.
dr_acc_base([], _, _, _, _, _) :- !, fail.
dr_acc_base([tok(kw, K, _)|Ts], Key, _, A, L, H) :- memberchk(K, [(public), protected, private]), !, dr_acc_base(Ts, Key, K, A, L, H).
dr_acc_base([tok(kw, virtual, _)|Ts], Key, W, A, L, H) :- !, dr_acc_base(Ts, Key, W, A, L, H).
dr_acc_base([tok(_, _, L0)|Ts], Key, W, A, L, H) :- ( ( W == A -> H = '' ; W == none, Key == class, A == private -> H = 'implicitly ' ) -> L = L0 ; append(_, [tok(p, ',', _)|R], Ts), dr_acc_base(R, Key, none, A, L, H) ), !.
%% each declaration of N of the access A in the class's body: its line, and whether a label gave the access
dr_acc_at(Ts, C, N, A, L, H) :- dr_acc_head(Ts, C, Key, _, Body), dr_acc_name(C, Nm), ( Key == class -> D = private ; D = (public) ), dr_acc_walk(Body, [], implicit(D), none, none, N, Nm, A0, L, H), ( var(A) -> true ; A == A0 ).
dr_acc_walk([tok(p, '}', _)|_], [], _, _, _, _, _, _, _, _) :- !, fail.
dr_acc_walk([T|Ts], St, Cur, Md, Pv, N, Nm, A, L, H) :- \+ member(block, St), Md == none, dr_acc_decl([T|Ts], Pv, N, Nm, L), Cur =.. [H, A].
dr_acc_walk([tok(kw, W, _), tok(p, ':', _)|Ts], [], _, _, _, N, Nm, A, L, H) :- memberchk(W, [(public), protected, private]), !, dr_acc_walk(Ts, [], explicit(W), none, none, N, Nm, A, L, H).
dr_acc_walk([tok(K, X, _)|Ts], St, Cur, Md, Pv, N, Nm, A, L, H) :- dr_acc_step(K, X, St, Md, Pv, St1, Md1), dr_acc_walk(Ts, St1, Cur, Md1, X, N, Nm, A, L, H).
dr_acc_step(p, '{', St, Md, Pv, St1, Md1) :- !, ( Md == enum -> St1 = [enum|St], Md1 = none ; Md == init, \+ memberchk(Pv, [')', '}']) -> St1 = [block|St], Md1 = init ; St1 = [block|St], ( Md == init -> Md1 = none ; Md1 = Md ) ).
dr_acc_step(p, X, St, Md, _, [block|St], Md) :- memberchk(X, ['(', '[']), !.
dr_acc_step(p, X, St, Md, _, St1, Md) :- memberchk(X, ['}', ')', ']']), !, ( St = [_|St1] -> true ; St1 = St ).
dr_acc_step(p, ':', [], _, ')', [], init) :- !.   % a constructor's initializers
dr_acc_step(p, '=', St, none, Pv, St, value) :- \+ member(block, St), Pv \== operator, !.   % a default member initializer, an enumerator's value
dr_acc_step(p, X, St, value, _, St, none) :- memberchk(X, [';', ',']), \+ member(block, St), !.
dr_acc_step(kw, enum, St, none, _, St, enum) :- !.
dr_acc_step(p, ';', St, enum, _, St, none) :- !.
dr_acc_step(_, _, St, Md, _, St, Md).
dr_acc_decl([tok(id, Nm, L), tok(p, '(', _)|_], Pv, '$ctor', Nm, L) :- !, Pv \== (~).
dr_acc_decl([tok(p, '~', _), tok(id, Nm, L)|_], _, '$dtor', Nm, L) :- !.
dr_acc_decl([tok(kw, operator, L), tok(p, A, _), tok(p, B, _)|_], _, operator(Op), _, L) :- memberchk(A-B, ['['-']', '('-')']), !, atom_concat(A, B, Op).   % (1.6.214)
dr_acc_decl([tok(kw, operator, L), tok(_, Op, _)|_], _, operator(Op), _, L) :- !.
dr_acc_decl([tok(id, N, L), tok(p, X, _)|_], Pv, N, _, L) :- memberchk(X, [';', ',', '=', '{', '[', '(', ':', '}']), \+ memberchk(Pv, ['.', '->', '::', '~', friend]).
dr_en_method(F, M, L) :- dr_en_back(F, L, Rs0), ( Rs = Rs0 ; append(_, [tok(_, _, L)|Rs], Rs0) ), dr_en_encl(Rs, 0, Es), append(_, [fn(M, L0, Ps)|Es1], Es), !, findall(N, member(scope(N), Es1), Ns0), append(Ps, Ns0, Ns1), \+ memberchk(none, Ns1), reverse(Ns1, Ns2), append(Ns2, [M], Ns), atomic_list_concat(Ns, '::', Q), dr_note_line(F, L0, ['member function ''', Q, ''' is declared const here']).
%% the functions, classes and namespaces around a place, the innermost first; a template's class is `none', whose name is its instance's
dr_en_encl([], _, []).
dr_en_encl([T|Rs], D, Es) :- ( T = tok(p, '}', _) -> D1 is D + 1, dr_en_encl(Rs, D1, Es) ; T = tok(p, '{', _), D > 0 -> D1 is D - 1, dr_en_encl(Rs, D1, Es) ; T = tok(p, '{', _) -> ( dr_en_opener(Rs, X) -> Es = [X|Es1] ; Es = Es1 ), dr_en_encl(Rs, 0, Es1) ; dr_en_encl(Rs, D, Es) ).
dr_en_opener([tok(_, W, _)|Rs], X) :- memberchk(W, [const, noexcept, override, final]), Rs = [T1|_], ( T1 = tok(p, ')', _) ; T1 = tok(_, W1, _), memberchk(W1, [const, noexcept, override]) ), !, dr_en_opener(Rs, X).
dr_en_opener([tok(p, ')', L1)|Rs], fn(M, L0, Ps)) :- !, dr_en_past([tok(p, ')', L1)|Rs], 0, [tok(id, M, L0)|R1]), dr_en_fn_path(R1, Ps).
dr_en_opener([tok(id, N, _), tok(kw, namespace, _)|_], scope(N)) :- !.
dr_en_opener(Rs, scope(N)) :- append(Pre, [tok(kw, W, _)|R2], Rs), memberchk(W, [struct, class, union]), !, \+ ( member(tok(p, X, _), Pre), memberchk(X, [';', '{', '}', '(', ')']) ), ( last(Pre, tok(id, N0, _)), \+ R2 = [tok(p, '>', _)|_] -> N = N0 ; N = none ).
dr_en_past([T|Rs], D, R) :- ( T = tok(p, ')', _) -> D1 is D + 1 ; T = tok(p, '(', _) -> D1 is D - 1 ; D1 = D ), ( D1 =:= 0 -> R = Rs ; dr_en_past(Rs, D1, R) ).
dr_en_fn_path([tok(p, '::', _), tok(id, S, _)|R], [S|Ps]) :- !, dr_en_fn_path(R, Ps).
dr_en_fn_path([tok(p, '::', _)|_], [none]) :- !.
dr_en_fn_path(_, []).
%% ... a structured binding's name, `const auto [a, b] = s;'
dr_en_binding(F, N, L, L0) :- dr_en_back(F, L, Rs), append(_, [tok(id, N, L0), tok(p, X, _)|R1], Rs), memberchk(X, ['[', ',']), dr_en_bind_head([tok(p, X, 0)|R1]), !.
dr_en_bind_head([tok(p, '[', _)|R]) :- !, ( R = [tok(kw, auto, _)|_] ; R = [tok(p, A, _), tok(kw, auto, _)|_], memberchk(A, ['&', '&&']) ), !.
dr_en_bind_head([tok(p, ',', _), tok(id, _, _)|R]) :- dr_en_bind_head(R).
%% the line where the header P declares the function C
dr_en_holds(S, A) :- string_codes(S, Cs), atom_codes(L, Cs), sub_atom(L, _, _, _, A), !.
%% ... the line where the header declares the function, none of a comment's
dr_en_lib_fn(P, C, DL) :- dr_file_tokens(P, Ts), dr_file_lines(P, Ss), append(_, [T0, tok(id, C, DL), tok(p, '(', _)|_], Ts), ( T0 = tok(id, _, _) ; T0 = tok(kw, K, _), K \== return ; T0 = tok(p, '*', _) ), integer(DL), \+ dr_cpp_only(P, Ss, DL), !.
%% ... IN THE HEADERS THAT THE FILE'S OWN #include LINES NAME, THEN IN THOSE THAT THEY INCLUDE (1.6.214): `sqrt(s)' is <bits/mathcalls.h>'s, `strcasecmp(3, s)' <strings.h>'s and `htons(s)'
%% <netinet/in.h>'s, which <math.h>, <string.h> and <arpa/inet.h> include, and the note was not said; each function's place is looked for once
dr_lib_decl(F, C, P, DL) :- ( nb_current('$dr_lib_decls', Ds), is_list(Ds) -> true ; Ds = [] ), memberchk(d(F, C, X), Ds), !, X = at(P, DL).
dr_lib_decl(F, C, P, DL) :- ( nb_current('$dr_lib_decls', Ds), is_list(Ds) -> true ; Ds = [] ), ( dr_lib_decl_(F, C, P0, DL0) -> X = at(P0, DL0) ; X = none ), nb_setval('$dr_lib_decls', [d(F, C, X)|Ds]), X = at(P, DL).
dr_lib_decl_(F, C, P, DL) :- nb_current('$dr_inc_chains', Cs), findall(H, ( member(H-_, Cs), atom(H), H \== F ), Hs), dr_hdrs_in(Hs, P), catch(dr_en_lib(P, C, DL), _, fail), !.
%% ... none of an `extern "C++" { ... }' block's nor of an `extern "C++" T f(...);' in C: <string.h> and <strings.h> declare strchr, strstr and index so for C++ first
dr_cpp_only(P, Ss, DL) :- ccl_lang(c), atom_concat('$dr_cpp_only:', P, K), ( nb_current(K, Rs) -> true ; dr_cpp_blocks(Ss, 1, Rs), nb_setval(K, Rs) ), member(A-B, Rs), DL >= A, DL =< B, !.
dr_cpp_blocks([], _, []).
dr_cpp_blocks([S|Ss], N, Rs) :- N1 is N + 1,
    (   string_codes(S, Cs), atom_codes(A, Cs), sub_atom(A, 0, _, _, 'extern "C++"') -> dr_cpp_block_end([S|Ss], N, 0, B, Rest), Rs = [N-B|Rs1], N2 is B + 1, dr_cpp_blocks(Rest, N2, Rs1)
    ;   dr_cpp_blocks(Ss, N1, Rs) ).
dr_cpp_block_end([], N, _, N, []).
dr_cpp_block_end([S|Ss], N, D, B, Rest) :- string_codes(S, Cs), findall(x, member(0'{, Cs), Os), findall(x, member(0'}, Cs), Es), length(Os, O), length(Es, E), D1 is D + O - E,
    ( D1 =:= 0, ( E > 0 ; memberchk(0';, Cs) ) -> B = N, Rest = Ss ; N1 is N + 1, dr_cpp_block_end(Ss, N1, D1, B, Rest) ).
%% ... the builtins of clang's whose type asks the header's own, FILE's and jmp_buf's, which have no note either
dr_lib_untyped(F) :- memberchk(F, ['_Exit', '__exp10', '__exp10f', '__finite', '__finitef', '__finitel', '__sigsetjmp', '_exit', '_longjmp', '_setjmp', fopen, fread, fwrite, fprintf, fscanf, getcontext, longjmp, setjmp, sigsetjmp, siglongjmp, umask, vfork, vfprintf, vfscanf]).
dr_en_lib(P, C, DL) :- dr_redirect_name(C, _), dr_file_tokens(P, Ts), dr_macro_decl(P, C, Ts, 1, [tok(_, _, DL)|_]), !.   % (1.6.214)
dr_en_lib(P, C, DL) :- catch(read_file_to_codes(P, Cs), _, fail), atom_codes(A, Cs), once(sub_atom(A, _, _, _, C)), dr_en_lib_fn(P, C, DL), !.
dr_en_lib(P, C, DL) :- atom_concat(_, '/mathcalls.h', P), dr_file_tokens(P, Ts), dr_macro_decl(P, C, Ts, 1, [tok(_, _, DL)|_]).   % (1.6.214)
dr_en_many(F) :- nb_current('$dr_inc_chains', Cs), append(_, [F0-_|R], Cs), F0 == F, memberchk(F-_, R), !.
dr_en_line(error(_, where(_, line(L))), L) :- !.
dr_en_line(_, 0).
dr_en_toks(F, Ts) :- ( nb_current('$dr_en_x', F) -> dr_xtok_file(F, _, Ts) ; dr_file_tokens(F, Ts) ).
dr_en_const(N, L, F) :- ( dr_en_any(F, N, L, L0) -> true ; dr_en_binding(F, N, L, L0) -> true ; dr_en_scoped_const(F, N, L, L0) ), dr_note_line(F, L0, ['variable ''', N, ''' declared const here']).
%% ... a class's static member's and a namespace's object's, whose braces are closed at the use (1.6.219): the first declaration that writes the name const or static
dr_en_scoped_const(F, N, L, L0) :- dr_en_toks(F, Ts), append(Pre, [tok(id, N, L0), tok(p, X, _)|_], Ts), integer(L0), L0 =< L, memberchk(X, [';', '=', '{', ',', '[', '(']), reverse(Pre, Rs), \+ Rs = [tok(p, '::', _)|_], ccl_nc_back(Rs, 0, _, St), member(tok(_, W, _), St), memberchk(W, [const, constexpr]), !.
%% the variable length array that a goto at the line L jumps over: the first declaration of one between it and its label
dr_en_vla(F, N, L, L0) :- dr_en_toks(F, Ts), append(_, [tok(kw, goto, L), tok(id, N, _)|R], Ts), append(Bt, [tok(id, N, _), tok(p, ':', _)|_], R), !,
    append(Pre, [tok(id, _, L0), tok(p, '[', _), tok(id, B, _)|_], Bt), \+ catch(ccl_enum_value(B, _), _, fail), reverse(Pre, Rs), dr_en_declares(Rs), !.
%% the line of a scope that a jump enters: a catch's is its keyword's, before the first line of its block
dr_en_jump_line(catch, S, F, L) :- !, once(( ck_sub_term(X, S), compound(X), functor(X, Fn, _), memberchk(Fn, [expr, return, declaration, label, goto, if, for, while, do, switch, break, continue]), arg(1, X, L0), integer(L0), L0 > 0 )), dr_en_toks(F, Ts), findall(Lc, ( member(tok(kw, catch, Lc), Ts), Lc =< L0 ), Lcs), last(Lcs, L).
dr_en_jump_line(_, L, _, L) :- integer(L), L > 0.
%% the tag that an incomplete type names, by its own name or its typedef's: `struct S', `T' (aka 'struct S''
dr_en_tag(A, Key, Tag) :- member(Key, [struct, union, class, enum]), atom_concat(Key, ' ', K1), sub_atom(A, B, _, _, K1), atom_length(K1, KL), B1 is B + KL, sub_atom(A, B1, _, 0, R), atom_codes(R, Cs), dr_en_ident(Cs, Is), Is \== [], !, atom_codes(Tag, Is).
dr_en_tag(A, class, A) :- ccl_lang(cpp), \+ sub_atom(A, _, _, _, ' ').
dr_en_tag(A, class, Tag) :- ccl_lang(cpp), sub_atom(A, _, _, R, ''' (aka '''), sub_atom(A, _, R, 0, A1), atom_codes(A1, Cs), dr_en_ident(Cs, Is), Is \== [], !, atom_codes(Tag, Is).   % `'B' (aka 'A')' (1.6.214)
dr_en_ident([C|Cs], [C|Is]) :- ( C >= 0'a, C =< 0'z ; C >= 0'A, C =< 0'Z ; C >= 0'0, C =< 0'9 ; C =:= 0'_ ), !, dr_en_ident(Cs, Is).
dr_en_ident(_, []).
%% the line of a record's key whose braces hold the line L
dr_en_inside(Ts, K, Tg, L, L1) :- append(_, [tok(kw, K, _), tok(id, Tg, L1), tok(p, '{', _)|R], Ts), L1 =< L, ccl_scan_group(R, 1, R1), ( R1 = [tok(_, _, L2)|_] -> L2 >= L ; true ), !.
dr_en_first_tag(Ts, Key, Tag, L, L0) :- \+ ccl_lang(cpp), L < 1000000000, catch(dr_tag_seen(Ts, Key, Tag, L, L0), _, fail), !.
dr_en_first_tag(Ts, Key, Tag, L, L0) :- append(_, [tok(kw, K, _), tok(id, Tag, L0)|_], Ts), ( K == Key ; ccl_lang(cpp), memberchk(K, [struct, class, union]) ), integer(L0), ( L0 =< L -> true ; ! , fail ), !.
%% ... in C++ the declaration alone that the name finds from the line L, the innermost of the scopes around it, by its whole name (1.6.214):
%% `note: forward declaration of 'Out::In'' of a member `In v;' in a class that Out nests, and of `R::S s;'; it was `'In'', or none
dr_en_scoped_tag(Ts, A, L, L0, W) :- atomic_list_concat(Ps, '::', A), append(Pf, [Tag], Ps), dr_en_upto(Ts, L, [], Bs), dr_en_scopes(Bs, Here),
    findall(N-c(L1, Sc), ( append(Pre, [tok(kw, K, _), tok(id, Tag, L1), tok(p, ';', _)|_], Ts), memberchk(K, [struct, class, union]), integer(L1), L1 =< L, reverse(Pre, Rs), dr_en_scopes(Rs, Sc),
                           append(X, Pf, Sc), append(X, _, Here), length(X, N) ), Cs),
    Cs \== [], keysort(Cs, Cs1), last(Cs1, M-_), member(M-c(L0, Sc0), Cs1), !, append(Sc0, [Tag], Ws), atomic_list_concat(Ws, '::', W).
%% ... a class's name with the scopes that its declaration at the line stands in, `definition of 'P::Q' is not complete ...' (1.6.214)
dr_en_qualified(Ts, K, Tag, L0, Q) :- append(Pre, [tok(kw, K, _), tok(id, Tag, L0)|_], Ts), memberchk(K, [struct, class, union]), !, reverse(Pre, Rs), ( \+ Rs = [tok(_, friend, _)|_], dr_en_scopes(Rs, Sc0) -> dr_en_elab_scopes(Sc0, Ts, Tag, L0, Sc), append(Sc, [Tag], Ps), atomic_list_concat(Ps, '::', Q) ; Q = Tag ).   % (a friend's declaration names no member of the class)
dr_en_qualified(_, _, Tag, _, Tag).
%% ... `struct B { struct A a; };' declares its A in the namespace around B ([basic.scope.pdecl]/7)
dr_en_elab_scopes(Sc0, Ts, Tag, L0, Sc) :- ( append(_, [tok(kw, _, _), tok(id, Tag, L0), T|_], Ts), \+ ( T = tok(p, P, _), memberchk(P, [';', '{', ':']) ) -> dr_en_no_class(Sc0, Ts, Sc) ; Sc = Sc0 ).
dr_en_no_class([], _, []).
dr_en_no_class([N|Ns], Ts, Sc) :- ( append(_, [tok(kw, K, _), tok(id, N, _)|_], Ts), memberchk(K, [struct, class, union]) -> Sc = [] ; Sc = [N|Sc1], dr_en_no_class(Ns, Ts, Sc1) ).
dr_en_first_scopes(Ts, L, Sc) :- append(Pre, [tok(K, X, L1)|R], Ts), L1 == L, !, append(In, [tok(p, '[', _)|_], [tok(K, X, L1)|R]), reverse(In, In1), reverse(Pre, Rs), append(In1, Rs, Bs), !, dr_en_scopes(Bs, Sc).   % up to the first `[' of the line L
dr_en_scopes(Rs, Sc) :- dr_en_encl(Rs, 0, Es), \+ member(scope(none), Es), findall(N, member(scope(N), Es), Ns), reverse(Ns, Sc).
%% the tokens up to the end of the line L, the last first, and the declaration of N before the last one that names it there
dr_en_back(F, L, Rs) :- dr_en_toks(F, Ts), dr_en_upto(Ts, L, [], Rs).
dr_en_upto([T|Ts], L, A, Rs) :- T = tok(_, _, L1), integer(L1), L1 =< L, !, dr_en_upto(Ts, L, [T|A], Rs).
dr_en_upto(_, _, Rs, Rs).
dr_en_same(F, N, L, L0) :- dr_en_back(F, L, Rs), dr_en_drop(Rs, none, N, R1), dr_en_decl(R1, N, 0, same, L1), !, dr_en_first(R1, N, L1, L0).
%% ... THE FIRST OF THE SCOPE (1.6.214): a refused declaration is not put in its scope (clang's PushOnScopeChains), and the third `double w;' after `int w; int w;' names the first
dr_en_first(Rs, N, L1, L0) :- ( append(_, [tok(id, N, L1)|R], Rs), \+ memberchk(tok(id, N, L1), R), dr_en_unparen(R, 0, R1), dr_en_decl(R1, N, 0, same, L2) -> dr_en_first(R1, N, L2, L0) ; L0 = L1 ).
dr_en_unparen([], _, []).
dr_en_unparen([T|Rs], D, Out) :- ( T = tok(p, ')', _) -> D1 is D + 1 ; T = tok(p, '(', _) -> D1 is D - 1 ; D1 = D ), ( D1 < 0 -> Out = [] ; Out = [T|Out1], dr_en_unparen(Rs, D1, Out1) ).   % ... a parameter's scope is its list
dr_en_any(F, N, L, L0) :- dr_en_back(F, L, Rs), ( append(_, [tok(id, N, L)|R0], Rs) -> R1 = R0 ; R1 = Rs ), dr_en_decl(R1, N, 0, any, L0), !.
dr_en_drop([T|Rs], Nx, N, R) :- T = tok(id, N, _), dr_en_after(Nx), R = [tok(p, ';', 0)|Rs].
dr_en_drop([T|Rs], _, N, R) :- dr_en_drop(Rs, T, N, R).
dr_en_after(tok(p, X, _)) :- ( memberchk(X, [';', ',', '=', '[', '(', ')', ':']) -> true ; X == '{', ccl_lang(cpp) ).   % (`const S c{1};', 1.6.214)
dr_en_after(tok(id, X, _)) :- memberchk(X, ['__attribute__', '__attribute']).
%% ... D the braces closed on the way back; `same' looks no further than the block, and the parameters of a body's function
dr_en_decl(Rs, N, D, M, L0) :- dr_en_decl(Rs, none, N, D, M, L0).
dr_en_decl([T|Rs], Nx, N, D, M, L0) :-
    (   T = tok(id, N, L1), D =:= 0, dr_en_after(Nx), dr_en_declares(Rs) -> L0 = L1
    ;   T = tok(p, '}', _) -> D1 is D + 1, dr_en_decl(Rs, T, N, D1, M, L0)
    ;   T = tok(p, '{', _), D > 0 -> D1 is D - 1, dr_en_decl(Rs, T, N, D1, M, L0)
    ;   T = tok(p, '{', _), M == same -> Rs = [tok(p, ')', _)|_], dr_en_params(Rs, 0, Ps), dr_en_decl(Ps, none, N, 0, params, L0)
    ;   dr_en_decl(Rs, T, N, D, M, L0) ).
dr_en_params([T|Rs], D, [T|Ps]) :- ( T = tok(p, ')', _) -> D1 is D + 1 ; T = tok(p, '(', _) -> D1 is D - 1 ; D1 = D ), ( D1 =:= 0 -> Ps = [] ; dr_en_params(Rs, D1, Ps) ).
%% the name before which Rs stands, the last token first, is a declarator's: its statement or its parameter begins a declaration; not a value's
%% operand, `int *q = &p;' (1.6.214)
dr_en_declares([P|Rs]) :- \+ ( P = tok(p, U, _), memberchk(U, ['*', '&']), Rs = [tok(p, '=', _)|_] ), ( P = tok(p, X, _) -> memberchk(X, ['*', '&', '&&', ',', '(', '}', '...']) ; P = tok(kw, W, _) -> ( ccl_rc_decl_word(P) -> true ; memberchk(W, [restrict, auto]) ) ; P = tok(id, _, _) ), dr_en_stmt([P|Rs], 0, [], St0), dr_en_noattr(St0, St), ( ccl_rc_declares(St) -> true ; dr_en_type_like(St) -> true ; append(_, [tok(p, ',', _)|S1], St), \+ memberchk(tok(p, ',', _), S1), ccl_rc_declares(S1) ), !.
%% ... a declarator in parentheses, `int (*const pf)(void)' and a block's `void (^b)(void)' (1.6.214; C17 6.7.6): the type stands before the `(', a word of
%% one or a typedef's name, where `f(*x)' is a call. The note of each such name, `variable 'pf' declared const here', was not found
dr_en_declares(Rs0) :- dr_en_ptr_paren(Rs0, no, Rs), dr_en_stmt(Rs, 0, [], St0), dr_en_noattr(St0, St), ( ccl_rc_declares(St) -> true ; St = [tok(id, T, _)|Ss], \+ ( member(S, Ss), S \= tok(p, '*', _) ), catch(ccl_typedef_of(T, _), _, fail) ), !.
dr_en_ptr_paren([tok(p, '(', _)|Rs], yes, Rs) :- !.
dr_en_ptr_paren([tok(p, X, _)|Rs0], _, Rs) :- memberchk(X, ['*', '^']), !, dr_en_ptr_paren(Rs0, yes, Rs).
dr_en_ptr_paren([tok(p, '::', _), tok(id, _, _)|Rs0], yes, Rs) :- !, dr_en_ptr_paren(Rs0, yes, Rs).   % `int (S::*const pf)(int)' (1.6.219)
dr_en_ptr_paren([tok(kw, W, _)|Rs0], S, Rs) :- memberchk(W, [const, volatile, restrict]), dr_en_ptr_paren(Rs0, S, Rs).
%% ... a name, or a path of names, of a type that nothing may declare, and its stars (1.6.214): `x9 *q; char *q;'; an object's is a value's operand
%% ... and no object's: `static_assert((a * b) == 6); static_assert(b == 3);' took the `* b' of the first assertion for a parameter's declaration, and refused the second, valid C++ (1.6.214)
dr_en_type_like([tok(id, H, _)|Ts]) :- ( Ts = [tok(p, '::', _)|Ts1] -> dr_en_type_like(Ts1) ; Ts == [] -> true ; \+ catch(ccl_declared(H, _), _, fail), \+ ( member(T, Ts), \+ ( T = tok(p, X, _), memberchk(X, ['*', '&', '&&']) ), \+ ( T = tok(kw, W, _), memberchk(W, [const, volatile, restrict]) ) ) ).
%% ... a statement without the attributes that lead it (1.6.214): `__attribute__((noinline)) int f(void) { ... }' was no declaration, and a second
%% definition had no note
dr_en_noattr([tok(_, A, _), tok(p, '(', _)|Ts], St) :- memberchk(A, ['__attribute__', '__attribute']), dr_en_close(Ts, 1, R), !, dr_en_noattr(R, St).
dr_en_noattr([tok(p, '[', _), tok(p, '[', _)|Ts], St) :- append(_, [tok(p, ']', _), tok(p, ']', _)|R], Ts), !, dr_en_noattr(R, St).
dr_en_noattr([T|Ts], St) :- ( T = tok(kw, W, _), memberchk(W, [case, default]) ; T = tok(id, _, _), Ts = [tok(p, ':', _)|_] ), append(_, [tok(p, ':', _)|R], Ts), !, dr_en_noattr(R, St).   % (after a label)
dr_en_noattr(St, St).
dr_en_close([T|Ts], D, R) :- ( T = tok(p, '(', _) -> D1 is D + 1 ; T = tok(p, ')', _) -> D1 is D - 1 ; D1 = D ), ( D1 =:= 0 -> R = Ts ; dr_en_close(Ts, D1, R) ).
dr_en_stmt([], _, St, St).   % (a `}' before a comma ends an initializer, not a body: `static const int p[2] = {1, 2}, q[2] = {5, 6};', 1.6.269)
dr_en_stmt([T|Rs], D, St0, St) :- ( T = tok(p, X, _), memberchk(X, [')', ']', '}']) -> ( X == '}', D =:= 0, St0 \== [], \+ St0 = [tok(p, ',', _)|_] -> St = St0 ; D1 is D + 1, dr_en_stmt(Rs, D1, [T|St0], St) )
    ; T = tok(p, X, _), memberchk(X, ['(', '[', '{']) -> ( D =:= 0 -> St = St0 ; D1 is D - 1, dr_en_stmt(Rs, D1, [T|St0], St) )
    ; T = tok(p, ';', _), D =:= 0 -> St = St0 ; dr_en_stmt(Rs, D, [T|St0], St) ).
dr_en_label(F, N, L, L0) :- dr_en_back(F, L, Rs0), dr_en_fn_toks(Rs0, 0, Rs), findall(L1, ( append(_, [tok(p, ':', _), tok(id, N, L1), tok(p, X, _)|_], Rs), memberchk(X, [';', '{', '}', ':', ')']) ), Ls), Ls = [_|Ls1], last(Ls1, L0), !.
%% ... the tokens of its function alone, back to the `{' of no block (1.6.214): the note named another function's label
dr_en_fn_toks(Rs, _, Fs) :- reverse(Rs, Ts), dr_en_fn_last(Ts, 0, [], Fs).
dr_en_fn_last([], _, Fs, Fs).
dr_en_fn_last([T|Ts], D, A, Fs) :- ( T = tok(p, '{', _) -> D1 is D + 1, A1 = [T|A] ; T = tok(p, '}', _) -> D1 is max(D - 1, 0), ( D1 =:= 0, member(tok(p, Q, _), Ts), memberchk(Q, ['{', ':']) -> A1 = [] ; A1 = [T|A] ) ; D1 = D, A1 = [T|A] ), dr_en_fn_last(Ts, D1, A1, Fs).
%% ... by its class where that is known (1.6.214), else where the file has one such member alone
dr_en_const_line(F, Ts, C, M, L, L1) :- ( C \== none, catch(dr_member_line(F, C, M, L1), _, fail) -> true ; findall(L0, dr_en_const_member(Ts, M, L, L0), Ls0), sort(Ls0, [L1]) ).
dr_en_const_member([tok(kw, const, _)|Ts], M, L, L0) :- append(Pre, [tok(id, M, L0), tok(p, X, _)|R], Ts), ( memberchk(X, [';', ',', '[', ':']) -> true ; X == ')', R = [tok(p, '(', _)|_] ), \+ ( member(tok(p, Y, _), Pre), memberchk(Y, [';', '{', '}', '(', ')', '=']) ), integer(L0), L0 =< L.
dr_en_const_member([_|Ts], M, L, L0) :- dr_en_const_member(Ts, M, L, L0).
%% THE LINE OF THE REFUSED NAME ITSELF, where its declaration begins on an earlier one: an enumerator of a body of several lines,
%% a typedef's name after its record, a function's under its result's type
dr_en_own_line(error(refusal(M, here(F, L)), Pv), error(refusal(M, here(F, L1)), prev(K, N, L1))) :- nonvar(Pv), Pv = prev(K, N, L), K \== member, K \= incomplete(_), catch(dr_file_tokens(F, Ts), _, fail), append(Pre, [tok(id, N, L1), Nx|_], Ts), integer(L1), L1 >= L,
    ( memberchk(K, [tag, use, incompatible]) -> last(Pre, tok(kw, W, _)), memberchk(W, [struct, union, enum]) ; Nx = tok(p, X, _), memberchk(X, [',', '=', '}', ';', '(', '[', ')']) ), !.
%% ... a second declaration's, its item's line in the tree and the earlier one's: each name's own line, the next one of the name after it where
%% one item, or a class, holds both
dr_en_own_line(error(refusal(M, here(F, L)), Pv), error(refusal(M, here(F, L1)), sd(N, here(F0, L01), Wh, Nt, Fl))) :- nonvar(Pv), Pv = sd(N, here(F0, L0), Wh, Nt, Fl), catch(dr_en_name_lines(F0, N, L0, Os), _, fail), Os = [L01|R],
    ( F0 == F, L0 == L -> ( R = [L1|_], \+ ( Wh == scope, dr_en_many(F) ) -> true ; L1 = L01 ) ; catch(dr_en_name_lines(F, N, L, [L1|_]), _, fail) ), !.
dr_en_own_line(E, E).
dr_en_name_lines(F, N, L, Ls) :- dr_file_tokens(F, Ts), findall(L1, ( append(Pr, [tok(id, N, L1), tok(p, X, _)|_], Ts), integer(L1), L1 >= L, ( memberchk(X, [',', '=', '}', '{', ';', '(', '[', ')', ':']) -> true ; X == ']', last(Pr, tok(p, ',', _)) ) ), Ls).   % `, h]', a structured binding's last name
%% ... a file scope's name defined or declared before, in the file or in a header of the program's own (ccl_redefinitions/3)
dr_en_prev(member, N, L, F) :- !, dr_en_same(F, N, L, L0), dr_note_line(F, L0, ['previous declaration is here']).
dr_en_prev(outer, N, L, F) :- !, dr_en_toks(F, Ts), findall(L0, ( append(_, [tok(id, N, L0), tok(p, X, _)|_], Ts), memberchk(X, [';', ',', ':', '[']), integer(L0), L0 =< L ), Ls), append(_, [L1, _], Ls), !, dr_note_line(F, L1, ['previous declaration is here']).   % ... an anonymous record's member's, the one before it (1.6.214)
dr_en_prev(library, N, _, F) :- !, dr_typo_place(header, F, N, 0, [], [], at(P, DL)), dr_note_line(P, DL, ['previous declaration is here']).   % ... in the library header that has it
dr_en_prev(incomplete(K), Tg, L, F) :- !, dr_en_toks(F, Ts), atomic_list_concat([K, ' ', Tg], Tx),
    ( dr_en_inside(Ts, K, Tg, L, L1) -> dr_note_line(F, L1, ['definition of ''', Tx, ''' is not complete until the closing ''}''']) ; dr_en_first_tag(Ts, K, Tg, L, L0), dr_note_line(F, L0, ['forward declaration of ''', Tx, '''']) ).   % (1.6.196)
dr_en_prev(K, N, L, F) :- ( nb_current('$dr_en_bad', Bs) -> true ; Bs = [] ), ( dr_en_many(F) -> true ; nb_setval('$dr_en_bad', [b(N, L, F)|Bs]) ), nb_setval('$dr_en_skip', Bs), nb_setval('$dr_en_in', F), dr_en_back(F, L, Rs0),
    ( dr_en_file(Rs0, none, own, N, L, _, R1) -> Rs = R1 ; Rs = Rs0 ),   % ... before the refused declaration itself, where the line names it
    (   K == use, dr_en_file(Rs, none, tag, N, L0, _, _) -> P = F, W = 'previous use is here'
    ;   dr_en_file(Rs, none, K, N, L0, W, _) -> P = F
    ;   ( nb_current('$dr_inc_chains', Cs0) -> true ; Cs0 = [] ), reverse(Cs0, Cs), member(P-_, Cs), P \== F, catch(ccl_own_header(P), _, fail), nb_setval('$dr_en_in', P), catch(dr_en_back(P, 1000000000, Hs), _, fail), dr_en_file(Hs, none, K, N, L0, W, _) ), !,
    ( K == kind -> W1 = 'previous definition is here' ; W1 = W ), dr_note_line(P, L0, [W1]).
dr_en_prev(K, N, L, F) :- dr_en_twice(K, N, L, F), !.
dr_en_prev(kind, N, _, F) :- dr_typo_place(header, F, N, 0, [], [], at(P, DL)), dr_note_line(P, DL, ['previous definition is here']).   % ... in a library header (1.6.218): `int rand;' after <stdlib.h>
%% ... A HEADER OF THE PROGRAM'S OWN WITH NO GUARD, INCLUDED TWICE (1.6.204; clang's Sema::notePreviousDefinition: the one place of the text
%% under two #includes): the definition is its own previous one, and clang names the two #include lines, `'./h.h' included multiple times,
%% additional include site here', and `unguarded header; consider using #ifdef guards or #pragma once' where the header has neither -- a
%% function's and a template's note is the plain one. No note was said in C, and in C++ the line itself as the previous definition
dr_en_twice(K, N, L, F) :- atom(F), findall(Ch, ( nb_current('$dr_inc_chains', Cs), member(F-Ch, Cs) ), [C1, C2|_]),
    (   ( K == fn ; dr_en_fn_line(F, N, L) ) -> dr_note_line(F, L, ['previous definition is here'])
    ;   dr_pre_display(F, DF), forall(member(C, [C1, C2]), ( last(C, IF-IL), dr_note_line(IF, IL, ['\'', DF, '\' included multiple times, additional include site here']) )),
        ( pp_whole_guard(F) -> true ; dr_note_line(F, L, ['unguarded header; consider using #ifdef guards or #pragma once']) ) ).
dr_en_fn_line(F, N, L) :- ccl_lang(cpp), atom(N), dr_en_toks(F, Ts), append(_, [tok(id, N, L), T|_], Ts), !, ( T = tok(p, '(', _) -> true ; T = tok(p, X, _), memberchk(X, ['{', ':']), append(_, [tok(kw, template, L)|R], Ts), memberchk(tok(id, N, L), R) ), !.
%% ... own: the refused one's own name, at its line, whatever it declares
dr_en_file([tok(_, _, L)|_], _, own, _, L0, _, _) :- integer(L), integer(L0), L < L0, !, fail.
dr_en_file([T|Rs], After, K, N, L0, W, R) :-
    (   T = tok(p, '}', _) -> dr_en_braces(Rs, 1, In, Rs1), dr_en_in(K, In, Rs1, N, L0, W, Rs2), ( var(Rs2) -> R = Rs1 ; dr_en_file(Rs2, [tok(p, '{', 0)], K, N, L0, W, R) )
    ;   T = tok(id, N, L1), \+ ( nb_getval('$dr_en_skip', Bs), nb_getval('$dr_en_in', Fi), member(b(N0, L2, F2), Bs), N0 == N, L2 == L1, F2 == Fi ), dr_en_kind(K, T, Rs, After, W0) -> L0 = L1, W = W0, R = Rs   % ... none that was refused itself: it merged with nothing
    ;   ( After == none -> A1 = [T] ; A1 = [T|After] ), dr_en_file(Rs, A1, K, N, L0, W, R) ).
dr_en_braces([T|Rs], D, In, R) :- ( T = tok(p, '}', _) -> D1 is D + 1 ; T = tok(p, '{', _) -> D1 is D - 1 ; D1 = D ), ( D1 =:= 0 -> In = [], R = Rs ; In = [T|In1], dr_en_braces(Rs, D1, In1, R) ).
%% ... an enumerator stands in its enumeration's braces, the last token first
dr_en_in(K, In, Rs, N, L0, 'previous definition is here', _) :- memberchk(K, [enumerator, any, kind, own]), ( Rs = [tok(kw, enum, _)|_] ; Rs = [tok(id, _, _), tok(kw, enum, _)|_] ), append(Pre, [tok(id, N, L0)|Po], In), ( Pre == [] ; last(Pre, tok(p, X, _)), memberchk(X, [',', '=']) ), ( Po == [] ; Po = [tok(p, ',', _)|_] ), !.
%% ... and so does a tag that a member's bound, an enumerator's value or a member's type defines, C's of the scope around (1.6.218; C17 6.2.1/4)
dr_en_in(tag, In, Rs, N, L0, 'previous definition is here', _) :- \+ ccl_lang(cpp), ( Rs = [tok(kw, K, _)|_] ; Rs = [tok(id, _, _), tok(kw, K, _)|_] ), memberchk(K, [enum, struct, union]), append(_, [tok(p, '{', _), tok(id, N, L0), tok(kw, W, _)|_], In), memberchk(W, [struct, union, enum]), !.
dr_en_in(_, _, Rs, _, _, _, Rs).
%% ... a declaration's kind by what follows its name: a body or an initializer defines, `extern' and a prototype declare
dr_en_kind(own, T, Rs, After, W) :- !, member(K, [any, typedef, use]), dr_en_kind(K, T, Rs, After, W), !.
dr_en_kind(tag, _, [tok(kw, W, _)|_], [tok(p, '{', _)|_], 'previous definition is here') :- !, memberchk(W, [struct, union, enum]).
dr_en_kind(use, _, [tok(kw, W, _)|_], _, 'previous use is here') :- !, memberchk(W, [struct, union, enum]).
dr_en_kind(incompatible, _, _, _, _) :- !, fail.
dr_en_kind(K, tok(_, N, _), Rs, After, W) :- \+ ( Rs = [tok(kw, X, _)|_], memberchk(X, [struct, union, enum]) ), After = [A|_], dr_en_after(A), dr_en_declares(Rs), dr_en_stmt(Rs, 0, [], St),
    ( append(Pal, [tok(p, ';', _)|_], After), member(tok(id, Al, _), Pal), memberchk(Al, [alias, '__alias__']) -> ( A = tok(p, '(', _) -> Df = body ; Df = init )   % GCC's alias defines (1.6.214)
    ; append(Pre, [tok(p, '{', _)|_], After), \+ memberchk(tok(p, ';', _), Pre), A = tok(p, '(', _) -> Df = body ; dr_en_knr(After) -> Df = body ; memberchk(tok(kw, extern, _), St), A \= tok(p, '=', _) -> Df = no ; A = tok(p, '(', _) -> Df = no ; A = tok(p, '=', _) -> Df = init
    ; ccl_lang(c), atom(N), catch(( ccl_gdeclared(N, DT), ccl_resolve_type(DT, fn(_, _, _)) ), _, fail) -> Df = no ; Df = tentative ),   % `fn f;', a function's typedef (1.6.218)
    ( K == fn -> Df == body ; K == obj -> Df == init ; K == typedef -> memberchk(tok(kw, typedef, _), St) ; memberchk(K, [any, kind, static]) ),   % ... `static' after a definition is after a definition (1.6.196)
    ( Df == no, \+ memberchk(tok(kw, typedef, _), St), K \== typedef -> W = 'previous declaration is here' ; W = 'previous definition is here' ).
%% ... an old-style definition's parameters stand between its `)' and its body (1.6.218)
dr_en_knr([tok(p, '(', _)|Ts]) :- ccl_lang(c), dr_en_past_open(Ts, 1, [T|_]), ( T = tok(kw, K, _) ; T = tok(id, K, _) ), \+ memberchk(K, ['__attribute__', '__attribute', asm, '__asm__', '__asm']), !.
dr_en_past_open([T|Ts], D, R) :- ( T = tok(p, '(', _) -> D1 is D + 1 ; T = tok(p, ')', _) -> D1 is D - 1 ; D1 = D ), ( D1 =:= 0 -> R = Ts ; dr_en_past_open(Ts, D1, R) ).

%% ---- the C++ desugaring --------------------------------------------------------------------------------------------------
%% THE DESUGARING OF C++ GOES ON AFTER AN ERROR as the lowering does (1.6.196): an item of the program that it refuses is
%% desugared again ('$cpp_rec' = item), its functions' bodies statement by statement (= yes, cpp_method_body_/5), and the
%% statement that throws is one in the desugared tree still, `$refused'(K), its error's number: the lowering gives the error in
%% its place among its own (ir_rc_refused/1). A declaration whose initializer is refused declares its name with its type, a
%% condition is the refused one over the statement's own parts, and a name whose declaration is refused is `poison', whose uses
%% say nothing. A body that an expression instantiates throws as it did: a candidate's check asks it
cpp_rc_on :- ir_rc_on, nb_getval('$cpp_in_lib', no).
cpp_rc_begin :- nb_setval('$cpp_rc_plains', []), nb_setval('$cpp_rc_softk', []), nb_setval('$cpp_rc_unmade', []), nb_setval('$cpp_tspecs', []), nb_setval('$cpp_rc_badmem', []), nb_setval('$cpp_rc_first', none), nb_setval('$cpp_rc_notype', []), nb_setval('$cpp_rc_objs', []), ccl_nm_open('$cpp_decls_seen'), nb_setval('$cpp_rc_bares', []), nb_setval('$cpp_rc_base', 0), nb_setval('$cpp_rc_ino', 0), nb_setval('$cpp_rc_ierrs', []), nb_setval('$cpp_rec', no), nb_setval('$cpp_rc_convs', []), nb_setval('$cpp_rc_cases', []), nb_setval('$cpp_rc_said', []), ( ir_rc_on, nb_current('$cpp_rc_outs', Os) -> true ; Os = [] ), nb_setval('$cpp_rc_errs', Os), findall(N, ( member(r(_, _, _, Ns), Os), member(N, Ns) ), Ps), nb_setval('$cpp_poison', Ps).
%% THE UNIT IS DESUGARED AGAIN WITHOUT THE ITEM THAT ITS OWN PASSES REFUSE -- the registration of its classes, its names, its
%% overloads --: the error's item is left out where another error comes, or none, without it: a function is its prototype, a
%% class loses the member of the error's line, and whatever else goes whole, its names poison. What names one of those is left
%% out with no word. An error that no item's absence moves ends the unit, after the errors before it
cpp_rc_units(U0, U) :- \+ ir_rc_on, !, cpp_deep_begin, ir_cpp_note_tags(U0), ( catch(ccl_cpp_units(U0, U), E, ( cpp_deep_fix, ( nb_current('$cpp_deep_hit', yes), nb_current('$cpp_fatal', f(_, Ef)) -> throw(Ef) ; throw(E) ) )) -> cpp_deep_fix, ( nb_current('$cpp_fatal', f(_, Ef1)) -> throw(Ef1) ; true ) ; fail ).   % (a template with no end, 1.6.285)
cpp_rc_units(U0, U) :- ( nb_current('$cpp_deep_fresh', no) -> true ; cpp_deep_begin ), nb_setval('$cpp_rc_insts', []), catch(cpp_rc_units_all(U0, U1), E, ( cpp_rc_insts_back, throw(E) )), cpp_rc_insts_back, cpp_rc_deep_end(U1, U).
%% ... the fatal error of a template with no end that no statement said, after what the unit's others say (1.6.285)
cpp_rc_deep_end(U1, U) :- cpp_deep_fix, nb_current('$cpp_fatal', f(_, E)), \+ cpp_deep_said, append(Us, [unit(Is)], U1), !, nb_setval('$cpp_deep_hit', no), nb_setval('$ir_fail_note', none), cpp_rc_err(E, [], K), append(Is, ['$refused'(0, K)], Is1), append(Us, [unit(Is1)], U).
cpp_rc_deep_end(U, U).
cpp_rc_units_all(U0, U) :- cpp_rc_run(U0, R), ( R = err(_, _) -> cpp_text_units(U0, U1) ; U1 = U0 ), cpp_rc_units_(R, U1, 0, U).   % ... over one list of the items, the program's own headers' in it
cpp_rc_run(U0, R) :- cpp_rc_warns(Ws), nb_setval('$ir_fail_note', none), catch(( ir_cpp_note_tags(U0), ( ccl_cpp_units(U0, U) -> R = ok(U) ; R = failed ) ), E, true),
    ( var(E) -> true ; ir_rc_through(E) -> throw(E) ; ( nb_current('$ir_fail_note', Nt) -> true ; Nt = none ), nb_setval('$cpp_warns', Ws), cpp_rc_insts_of(E), R = err(E, Nt) ).
%% ... the template's instances that the error names, for its words: the run without the item makes them not, and `Opt<int> b = 4;' of the unit's one `Opt<int>' was
%% `no matching constructor for initialization of 'int'', the notes lost (1.6.196)
cpp_rc_insts_of(E) :- nb_getval('$cpp_rc_insts', Is0), findall(K-I, ( ck_sub_term(K, E), atom(K), sub_atom(K, _, _, _, '.'), \+ memberchk(K-_, Is0), catch('$cpp_inst'(K, I), _, fail) ), Is1), sort(Is1, Is2), append(Is2, Is0, Is), nb_setval('$cpp_rc_insts', Is).
cpp_rc_insts_back :- nb_getval('$cpp_rc_insts', Is), forall(( member(K-I, Is), \+ catch('$cpp_inst'(K, _), _, fail) ), assertz('$cpp_inst'(K, I))).
cpp_rc_units_(ok(U), _, _, U) :- !.
cpp_rc_units_(failed, _, _, _) :- !, fail.
cpp_rc_units_(err(E, Nt), [unit(Is)|Us], N, U) :- ir_rc_class(E, Kc, _), memberchk(Kc, [clang, own]), cpp_rc_raw_line(E, L), L > 0, cpp_rc_apart(Is, L, Is1), !, cpp_rc_units_(err(E, Nt), [unit(Is1)|Us], N, U).   % each declarator an item of its own
cpp_rc_units_(err(E, Nt0), U0, N, U) :- nb_getval('$cpp_rc_outs', Os), length(Os, K), ( Nt0 == none, \+ ( nb_current('$ir_fail_file', P0), atom(P0), P0 \== none ), U0 = [unit(Is0)|_], catch(cpp_rc_prev(E, Is0, Nt), _, fail) -> true ; Nt0 == none, U0 = [unit(Is0)|_], cpp_rc_raw_line(E, L0), catch(cpp_rc_late_cands(E, L0, Is0, Nt), _, fail) -> true ; Nt = Nt0 ),
    (   N < 20, ir_rc_class(E, Kc, T), memberchk(Kc, [clang, own]), cpp_rc_raw_line(E, L), L > 0,   % (one of the desugaring's own words too, which hid the unit's other errors, 1.6.214)
        U0 = [unit(Is)|Us],
        ( E = error(not_lowered(default_const_init(_)), _), cpp_rc_zeroed(Is, L, K, Is1) -> Ns = [] ; nb_setval('$cpp_rc_uerr', E), cpp_rc_variant(Is, L, K, Ns0, Is1), ( E = error(not_lowered(W), _), functor(W, WF, _), memberchk(WF, [redefinition, static_after, redef_type, ret_only, deleted_late]) -> Ns = [] ; Ns = Ns0 ) ), findall(X, ( member(r(_, _, _, Xs), Os), member(X, Xs) ), Ps), cpp_rc_silent(Is, L, Ps, E, E1), nb_setval('$cpp_rc_outs', [r(K, E1, Nt, Ns)|Os]),
        U1 = [unit(Is1)|Us], cpp_rc_run_again(U1, R), ( cpp_rc_moved(R, T, L) -> true ; cpp_rc_own_fault(Is, Is1, L, T, Us) )
    ->  N1 is N + 1, cpp_rc_units_(R, U1, N1, U)
    ;   Os == [] -> throw(E)
    ;   nb_setval('$cpp_rc_outs', [r(K, E, Nt, [])|Os]), nb_setval('$cpp_rc_errs', [r(K, E, Nt, [])|Os]), numlist(0, K, Ks0), reverse(Ks0, Ks1), reverse(Ks1, Ks), findall('$refused'(0, X), member(X, Ks), Is2), U = [unit(Is2)] ).
%% ... a const object of the file that nothing initializes is one of its type still (1.6.214): `const int x;' is said, and `x = 2' after it too
cpp_rc_zeroed([I|Is], L, K, Js) :- ( I = declaration(L, Sto, B, Vs), is_list(Vs), member(var(_, _, none), Vs) -> findall(V1, ( member(V, Vs), ( V = var(N, T, none) -> V1 = var(N, T, init([])) ; V1 = V ) ), Vs1), Js = ['$refused'(L, K), declaration(L, Sto, B, Vs1)|Is] ; Js = [I|Js1], cpp_rc_zeroed(Is, L, K, Js1) ).
%% ... and the candidates of what the walk of the unit's own initialization or of a held result refused (1.6.196): `auto g() const { return [this] { f(); }; }' over an f of no const
cpp_rc_late_cands(E, L, Is, Nt) :- nb_setval('$ir_fail_note', none), cpp_rc_at(Is, L, I), cpp_rc_cands(E, L, I), nb_current('$ir_fail_note', Nt), Nt \== none.
%% the earlier declaration of the name that E says is declared again: the last before it, of a function's parameters where both are
cpp_rc_prev(error(not_lowered(W), where(file, line(L))), Is, prev_at(Kd, here(none, L0))) :- ( ( W = redefinition(N) ; W = static_after(N) ) -> Kd0 = definition ; W = redef_type(K, N, _, _) -> ( K == redefinition -> Kd0 = definition ; Kd0 = declaration ) ; ( W = ret_only(N) ; W = deleted_late(N) ), Kd0 = declaration ),
    cpp_rc_flat(Is, Fs), findall(L1-I, ( member(I, Fs), arg(1, I, L1), integer(L1), ( cpp_rc_item_names(I, Ns), memberchk(N, Ns) ; W = redefinition(_), I = declaration(_, _, base(_, Sps), _), member(Sp, Sps), cpp_redef_tag_def(Sp, N) ) ), Ds0), reverse(Ds0, Ds1), append(_, [L2-I0|Ds], Ds1), L2 =< L, L2 >> 26 =:= L >> 26, !,
    ( cpp_rc_sig(I0, S0) -> member(L0-I1, Ds), cpp_rc_sig(I1, S1), S1 == S0, ( ( W = redefinition(_) ; W = static_after(_) ) -> ( I1 = function(_, _, _, _, _, _, B1) -> B1 \== none ; I1 = declaration(_, _, _, Vs1), member(var(_, FT1, D1), Vs1), ( D1 == delete ; nonvar(D1), D1 = delete(_) ; ccl_gattr_of(FT1, alias(_)) ) ) ; true ) ; Ds = [L0-I1|_] ), !, ( W = ret_only(_), I1 = function(_, _, _, _, _, _, B2), B2 \== none -> Kd = definition ; Kd = Kd0 ).
cpp_rc_sig(function(_, _, _, _, Ps, V, _), S) :- cpp_redef_sig(Ps, V, S).
cpp_rc_sig(declaration(_, _, _, [var(_, fn(_, Ps, V), _)]), S) :- cpp_redef_sig(Ps, V, S).
cpp_rc_flat([], []).
cpp_rc_flat([I|Is], Fs) :- ( ( I = namespace(_, _, Js) ; I = extern_c(_, Js) ), is_list(Js) -> cpp_rc_flat(Js, Fs0) ; I = include(_, _, _) -> Fs0 = [] ; compound(I) -> Fs0 = [I] ; Fs0 = [] ), cpp_rc_flat(Is, Fs1), append(Fs0, Fs1, Fs).
cpp_rc_moved(ok(_), _, _).
cpp_rc_moved(err(E, _), T, L) :- \+ ( ir_rc_class(E, _, T1), T1 == T, cpp_rc_raw_line(E, L1), L1 == L ).
%% ... or the same words of another item of the line, `const int a; const int b;': the item left out is one at fault where the unit
%% without the line's others says them too
cpp_rc_own_fault(Is, Is1, L, T, Us) :- findall(J, ( member(J, Is), cpp_rc_line(J, L) ), Js), Js = [_, _|_], findall(J, ( member(J, Js), \+ memberchk(J, Is1) ), [J0]),
    findall(J, ( member(J, Is), ( \+ cpp_rc_line(J, L) ; J == J0 ) ), Is2), cpp_rc_run_again([unit(Is2)|Us], R), \+ cpp_rc_moved(R, T, L).
cpp_rc_run_again(U, R) :- ccl_scope_init, ir_note_units(U), cpp_rc_run(U, R).
cpp_rc_apart(Is, L, Is1) :- append(A, [declaration(L0, Sto, B, [V, V1|Vs])|C], Is), L0 == L, \+ cpp_type_unknown(B, _), !, findall(declaration(L0, Sto, B, [X]), member(X, [V, V1|Vs]), Ds), append(Ds, C, C1), append(A, C1, Is1).
%% the error's line as the unit's items have theirs
cpp_rc_raw_line(E, L) :- ( E = error(_, where(_, line(L0))) ; E = error(_, here(_, L0)) ; E = error(refusal(_, here(_, L0)), _) ), integer(L0), !, L = L0.
cpp_rc_silent(Is, L, Ps, E, E1) :- ( Ps \== [], cpp_rc_at(Is, L, I), cpp_rc_mentions(I, Ps) -> E1 = silent ; E1 = E ).
%% the item of the line L, the last that begins at it or before it, the later first where several do; a namespace's own among them
cpp_rc_at(Is, L, I) :- cpp_rc_split(Is, L, _, I, _).
cpp_rc_split(Is, L, Pre, I, Post) :- FC is L >> 26, findall(IL, ( member(J, Is), cpp_rc_line(J, IL), IL =< L, IL >> 26 =:= FC ), ILs), ILs \== [], max_list(ILs, ML), findall(s(A, J, B), ( append(A, [J|B], Is), cpp_rc_line(J, ML) ), Ss0), reverse(Ss0, Ss), member(s(Pre, I, Post), Ss).
cpp_rc_line(I, L) :- compound(I), \+ I = include(_, _, _), \+ I = '$refused'(_, _), arg(1, I, L), integer(L).
cpp_rc_variant(Is, L, K, Ns, Is1) :- cpp_rc_split(Is, L, Pre, I, Post), cpp_rc_variant_(I, L, K, Ns, Js), append(Pre, Js, Is0), append(Is0, Post, Is1).
cpp_rc_variant_(namespace(L0, N, Is), L, K, Ns, [namespace(L0, N, Js)]) :- !, cpp_rc_variant(Is, L, K, Ns, Js).
cpp_rc_variant_(extern_c(L0, Is), L, K, Ns, [extern_c(L0, Js)]) :- !, cpp_rc_variant(Is, L, K, Ns, Js).
cpp_rc_variant_(I, _, K, [], ['$refused'(L0, K), I1]) :- nb_getval('$cpp_rc_uerr', E), E = error(not_lowered(W), _), ( W = incomplete_field(_) ; W = auto_member(_) ; W = unknown_type(_) ), cpp_rc_field_bad(E, I, I1), !, arg(1, I, L0).   % a member of a type that no field has (1.6.214)
cpp_rc_variant_(function(L0, S, R, N, Ps, V, B), _, K, [], ['$refused'(L0, K), function(L0, S, R, N, Ps, V, none)]) :- B \== none.
cpp_rc_variant_(declare(L0, base(Q, [C])), L, K, Ns, ['$refused'(L0, K), declare(L0, base(Q, [C1]))]) :- C = class(Ky, N, Bs, Ms), is_list(Ms),
    findall(ML, ( member(M, Ms), cpp_rc_line(M, ML), ML =< L ), MLs), MLs \== [], max_list(MLs, X), append(A, [M|B], Ms), cpp_rc_line(M, X), append(A, B, Ms1), C1 = class(Ky, N, Bs, Ms1), ( M = method(_, _, _, MN, _, _, _), atom(MN) -> Ns = [MN] ; Ns = [] ).
cpp_rc_variant_(declare(L0, base(Q, [class(Ky, N, Bs, Ms)])), _, K, [], ['$refused'(L0, K), declare(L0, base(Q, [class(Ky, N, Bs1, Ms)]))]) :- nb_current('$cpp_rc_badbase', b(B)), nb_setval('$cpp_rc_badbase', none),   % a class whose base is at fault stands without it
    findall(X, ( member(X, Bs), \+ ( X = base(_, B0), ( catch(cpp_base_key(B0, B1), _, fail) -> true ; B1 = B0 ), ( B1 == B ; catch(cpp_base_name(B1, B), _, fail) ) ) ), Bs1), Bs1 \== Bs, !.
cpp_rc_variant_(I, _, K, Ns, ['$refused'(L0, K)]) :- arg(1, I, L0), cpp_rc_item_names(I, Ns).
cpp_rc_item(I, Js) :- \+ cpp_rc_on, !, cpp_item_friends(I), cpp_item_check(I), cpp_item_seen(I), cpp_item(I, Js), cpp_cxfn_after(I, Js, _).
cpp_rc_item(I, Js) :- cpp_item_friends(I), cpp_rc_asserts_in(I, Ks), !, findall('$refused'(L, K), member(L-K, Ks), Rs), cpp_rc_item(I, Js1), append(Rs, Js1, Js).   % (1.6.214, cpp_rc_class_asserts/2)
cpp_rc_item(I, ['$refused'(L, K)]) :- nb_getval('$cpp_in_lib', no), cpp_def_scope_fault(I, L, W), !, cpp_rc_lined(error(not_lowered(W), where(file, line(L))), L, E), cpp_rc_err(E, [], K).   % a definition out of no scope, with nothing of it said or made
cpp_rc_item(declaration(L, _, B, [var(N, T, I)]), Js) :- atom(N), nb_current('$cpp_rc_first', at(L0, B0, Sd)), L0 == L, B0 == B, cpp_rc_after_comma(L, N), !, cpp_rc_undeclare(N, T),   % ... a later name of the declaration that the item before this one refused, which is none (1.6.214)
    ( I == none -> Js = [] ; Sd == said -> Js = [] ; nb_setval('$cpp_rc_first', at(L, B, said)), cpp_rc_lined(error(not_lowered(fault(['expected '';'' after top level declarator'])), where(file, line(L))), L, E), cpp_rc_err(E, [], K), Js = ['$refused'(L, K)] ).
cpp_rc_item(declaration(L, _, B, Vs), ['$refused'(L, K)]) :- nb_getval('$cpp_in_lib', no), is_list(Vs), Vs = [var(_, T0, _)|_], T0 \= fn(_, _, _), cpp_type_unknown(T0, W), !, nb_setval('$cpp_rc_first', at(L, B, no)),   % objects of a type that nothing declares, whatever their initializers name
    findall(L-undeclared_use(M), ( member(var(_, _, I), Vs), I \== none, cpp_rc_free_names(I, Ms, []), member(M, Ms), \+ cpp_rc_known(M), \+ ( nb_getval('$cpp_poison', Ps), memberchk(M, Ps) ) ), Xs), findall(N, ( member(var(N, _, _), Vs), atom(N) ), Ns),
    ( Xs == [] -> W1 = W ; W1 = faults([L-W|Xs]) ), cpp_rc_lined(error(not_lowered(W1), where(file, line(L))), L, E), cpp_rc_err(E, Ns, K), cpp_rc_poison(Ns), ( Ns == [] -> true ; findall(N1-base([], [int]), member(N1, Ns), Ds), ccl_gdeclare(Ds) ).
cpp_rc_item(I, Js) :- cpp_rc_record(I, L, R, Ms), cpp_record_faults(L, R, Ms, Fs), Fs \== [], !, cpp_rc_record_said(Fs, Rs), cpp_record_mended(Fs, Ms, Ms1), cpp_subst_term(Ms, Ms1, I, I1), cpp_rc_record_put(R, Fs), cpp_rc_item(I1, Js1), append(Rs, Js1, Js).
cpp_rc_item(I, Js) :- cpp_rc_unk(I, [], I1, Fs, Ns), Fs \== [], !, cpp_rc_unk_fn(I, I1, Gs),
    findall('$refused'(L, K), ( member(L-W, Fs), cpp_rc_err(error(not_lowered(W), where(file, line(L))), Gs, K) ), Rs),
    cpp_rc_unk_registry(I, I1), nb_getval('$cpp_poison', Ps0), cpp_rc_poison(Ns),
    ( Ns \== [], I1 = function(L1, S1, R1, N1, Pz1, V1, block(Ss1)) -> cpp_rc_err(silent, Ns, K1), I2 = function(L1, S1, R1, N1, Pz1, V1, block([expr(L1, '$refused'(K1))|Ss1])) ; I2 = I1 ),   % (a parameter of one, in its function's body)
    ( Gs \== [], I1 = declaration(_, _, _, [var(Nf, Tf, _)]) -> Js1 = [], ( catch(ccl_gdeclared(Nf, _), _, fail) -> ccl_gdeclare([Nf-Tf]) ; true ) ; cpp_rc_item(I2, Js1) ), nb_getval('$cpp_poison', Ps1), subtract(Ns, Ps0, Nw), subtract(Ps1, Nw, Ps2), nb_setval('$cpp_poison', Ps2), cpp_rc_poison(Gs), append(Rs, Js1, Js).
cpp_rc_item(I, Js) :- cpp_rc_warns(Ws), ( catch(( cpp_item_check(I), cpp_item(I, Js00) ), E, true) -> true ; nb_current('$ccl_soft', [_|_]), Js00 = [] ), (   % (an item that fails with no word beside an error of the read's is left out, 1.6.214)
     var(E) -> cpp_cxfn_after(I, Js00, Js0) ; Js0 = Js00, nb_setval('$cpp_warns', Ws) ), cpp_rc_item_(E, I, Js0, Js1), ( cpp_rc_nested_in(I, Ks) -> cpp_rc_weave(Ks, Js1, Js2) ; Js2 = Js1 ), cpp_rc_nested_fns(I, Js2, Js), cpp_item_seen(I).
%% ... a record whose members are of a class that is not complete, or of an abstract one (1.6.214, cpp_record_faults/4), with each error and the record mended, in its registries too
cpp_rc_record(declare(L, base(_, [S])), L, R, Ms) :- !, compound(S), ( S = struct(R, Ms) ; S = union(R, Ms) ; S = class(_, R, _, Ms) ), is_list(Ms), !.
cpp_rc_record(declaration(L, _, B, _), L, none, Ms) :- !, cpp_decl_record_members(B, Ms).
cpp_rc_record(typedef(L, Vs), L, none, Ms) :- is_list(Vs), member(var(_, T, _), Vs), cpp_decl_record_members(T, Ms), !.
cpp_rc_record_said(Fs, Rs) :- findall('$refused'(L, K), ( member(f(L, W, Nt, _), Fs), nb_setval('$ir_fail_note', Nt), cpp_rc_err(error(not_lowered(W), where(file, line(L))), [], K) ), Rs).
cpp_rc_record_put(R0, Fs) :- ( catch(cpp_class_item_name(R0, R), _, fail) -> true ; R = R0 ), atom(R), R \== none, R \== anon, !, findall(R-N, member(f(_, _, _, member(_, N, _)), Fs), Bs), nb_getval('$cpp_rc_badmem', Bs0), append(Bs, Bs0, Bs1), nb_setval('$cpp_rc_badmem', Bs1),
    ( catch(ccl_tag(R, Ts), _, fail), is_list(Ts) -> cpp_record_mended(Fs, Ts, Ts1), ccl_note_tag(R, Ts1) ; true ),
    ( catch('$cpp_cls'(R, cls(B, Ds0, Ms0, Ss, Df, Tr)), _, fail) -> cpp_record_mended(Fs, Ds0, Ds), cpp_record_mended(Fs, Ms0, Ms), retract('$cpp_cls'(R, _)), assertz('$cpp_cls'(R, cls(B, Ds, Ms, Ss, Df, Tr))), ( retract('$cpp_clsl'(R, cls(B, _, Ss, Df, Tr))) -> assertz('$cpp_clsl'(R, cls(B, Ds, Ss, Df, Tr))) ; true ) ; true ), ccl_tables_changed.
cpp_rc_record_put(_, _).
cpp_rc_after_comma(L, N) :- nb_getval('$ccl_src_file', F), ( ccl_line_plain(L, F, L1) -> true ; L1 = L ), catch(dr_en_toks(F, Ts), _, fail), append(Pre, [tok(id, N, L2)|_], Ts), integer(L2), L2 >= L1, !, reverse(Pre, Rs), cpp_rc_past_stars(Rs, [tok(p, ',', _)|_]).
cpp_rc_past_stars([tok(p, X, _)|Rs], R) :- memberchk(X, ['*', '&', '&&']), !, cpp_rc_past_stars(Rs, R).
cpp_rc_past_stars(Rs, Rs).
cpp_rc_undeclare(N, T) :- ccl_tab_bucket(N, I), ccl_tab_g('$ccl_gscope', I, G), nb_getval(G, B), ( append(A, [N1-T1|C], B), N1 == N, T1 == T -> append(A, C, B1), nb_setval(G, B1), ccl_gdeclare_recheck([N-T]) ; true ).
%% EACH TYPE NAME THAT NOTHING DECLARES IN AN ITEM'S SIGNATURES (1.6.214; [basic.lookup.unqual], clang's ParseImplicitInt): `int f(nosuch a, nosuch2 b)' and `struct S { nosuch a; nosuch2 *b; }' said
%% the first alone, and a template that no use instantiates none. Each is said at its line and is an int from there on, as clang++ has it; a parameter of one is a name that its function asks nothing of
cpp_rc_unk(I, _, I, [], []) :- ( nb_getval('$cpp_in_lib', yes) ; \+ compound(I) ), !.
cpp_rc_unk(function(L, Sto, R0, N, Ps0, V, B), Ex, function(L, Sto, R, N, Ps, V, B), Fs, Ns) :- ( atom(N) ; N = operator(_) ), !, cpp_rc_unk_sig(L, Ex, R0, Ps0, R, Ps, Fs, Ns).
cpp_rc_unk(declaration(L, Sto, B, [var(N, fn(R0, Ps0, V), I)]), Ex, declaration(L, Sto, B, [var(N, fn(R, Ps, V), I)]), Fs, []) :- atom(N), !, cpp_rc_unk_sig(L, Ex, R0, Ps0, R, Ps, Fs, _).
cpp_rc_unk(declare(L, base(Q, [class(K, C, Bs, Ms0)])), Ex0, declare(L, base(Q, [class(K, C, Bs, Ms)])), Fs, []) :- is_list(Ms0), !, cpp_members_own_names(Ms0, Ex1), append([[C], Ex1, Ex0], Ex), cpp_rc_unk_ms(Ms0, L, Ex, Ms, Fs).
cpp_rc_unk(declare(L, base(Q, [struct(C, Ms0)])), Ex0, declare(L, base(Q, [struct(C, Ms)])), Fs, []) :- is_list(Ms0), !, cpp_members_own_names(Ms0, Ex1), append([[C], Ex1, Ex0], Ex), cpp_rc_unk_ms(Ms0, L, Ex, Ms, Fs).
cpp_rc_unk(typedef(L, Vs0), Ex, typedef(L, Vs), Fs, []) :- is_list(Vs0), !, cpp_rc_unk_vs(Vs0, Ex, L, Vs, Fs).
cpp_rc_unk(template(L, TPs, declaration(L1, Sto, B0, [var(N, T, I)])), Ex0, template(L, TPs, declaration(L1, Sto, B, [var(N, T, I)])), Fs, []) :- is_list(TPs), atom(N), compound(T), T \= fn(_, _, _), !,   % a variable template's (1.6.219): `template <class T> nosuch v = 1;', `concept' below C++20 among them
    findall(P, ( member(TP, TPs), compound(TP), arg(_, TP, P), atom(P) ), Ex1), append(Ex1, Ex0, Ex), ( cpp_rc_unk_t(B0, Ex, L1, B, Fs) -> true ; B = B0, Fs = [] ).
cpp_rc_unk(template(L, TPs, I0), Ex0, template(L, TPs, I), Fs, Ns) :- is_list(TPs), compound(I0), !, findall(P, ( member(TP, TPs), compound(TP), arg(_, TP, P), atom(P) ), Ex1), append(Ex1, Ex0, Ex), cpp_rc_unk(I0, Ex, I1, Fs0, Ns), ( TPs == [] -> I = I1, Fs = Fs0 ; cpp_rc_unk_body(I1, Ex, I, Fs1), append(Fs0, Fs1, Fs) ).
cpp_rc_unk(I, _, I, [], []).
%% ... a function whose result is one: a call of it says nothing more
cpp_rc_unk_fn(I, I1, Gs) :- ( ( I = function(_, _, R0, N, _, _, _), I1 = function(_, _, R, _, _, _, _) ; I = declaration(_, _, _, [var(N, fn(R0, _, _), _)]), I1 = declaration(_, _, _, [var(_, fn(R, _, _), _)]) ), atom(N), R \== R0 -> Gs = [N] ; Gs = [] ).
%% ... the declarations of a template's body, which no instance may walk: the names that the body and the class declare are none of them
cpp_rc_unk_body(function(L, Sto, R, N, Ps, V, B0), Ex0, function(L, Sto, R, N, Ps, V, B), Fs) :- compound(B0), cpp_rc_unk_scope(N, Ex00), !, append(Ex00, Ex0, Ex), cpp_rc_unk_own(B0, Ex, Ex1), cpp_rc_unk_text(B0, Ex1, B, Fs).
cpp_rc_unk_body(declare(L, base(Q, [class(K, C, Bs, Ms0)])), Ex0, declare(L, base(Q, [class(K, C, Bs, Ms)])), Fs) :- is_list(Ms0), \+ ( member(base(_, Bn), Bs), \+ atom(Bn) ), !, cpp_members_own_names(Ms0, Ex1), cpp_members_value_names(Ms0, Ex2), append([[C], Ex1, Ex2, Ex0], Ex), cpp_rc_unk_bodies(Ms0, Ex, Ms, Fs).
cpp_rc_unk_body(I, _, I, []).
cpp_rc_unk_bodies([], _, [], []).
cpp_rc_unk_bodies([M0|Ms0], Ex, [M|Ms], Fs) :- ( M0 = method(L, Qs, R, N, Ps, V, B0), compound(B0) -> cpp_rc_unk_own(B0, Ex, Ex1), cpp_rc_unk_text(B0, Ex1, B, F), M = method(L, Qs, R, N, Ps, V, B) ; M = M0, F = [] ), cpp_rc_unk_bodies(Ms0, Ex, Ms, Fs1), append(F, Fs1, Fs).
cpp_rc_unk_text(X, _, X, []) :- \+ compound(X), !.
cpp_rc_unk_text(declaration(L, Sto, B0, Vs0), Ex, declaration(L, Sto, B, Vs), [F]) :- integer(L), L > 0, is_list(Vs0), cpp_rc_unk_t(B0, Ex, L, B, [F|_]), !,
    findall(var(N2, T2, I2), ( member(var(N2, T0, I2), Vs0), cpp_rc_unk_t(T0, Ex, L, T2, _) ), Vs).
cpp_rc_unk_text([X0|Xs0], Ex, [X|Xs], Fs) :- !, cpp_rc_unk_text(X0, Ex, X, F), cpp_rc_unk_text(Xs0, Ex, Xs, Fs1), append(F, Fs1, Fs).
cpp_rc_unk_text(X0, Ex, X, Fs) :- X0 =.. [G|As0], cpp_rc_unk_text(As0, Ex, As, Fs), X =.. [G|As].
%% ... AND A MEMBER DEFINED OUT OF ITS CLASS TEMPLATE LOOKS ITS NAMES UP IN THE CLASS (1.6.218; [basic.lookup.unqual]/8): `template <class T> int Q<T>::o(int j) { vt v; ... }'
%% over `typedef T vt;' of Q was `unknown type name 'vt'', a valid program refused. The names are those of each class of the path, its
%% partial and full specializations' too; a class that is not found, or that has a template's instance as its base, has no word of its bodies
cpp_rc_unk_scope(scoped(P, _), Ex) :- !, cpp_rc_unk_path(P, Mss), Mss \== [], findall(E, ( member(Ms, Mss), ( cpp_members_own_names(Ms, Es) ; cpp_members_value_names(Ms, Es) ), member(E, Es) ), Ex).
cpp_rc_unk_scope(_, []).
cpp_rc_unk_path(P, Mss) :- append(_, [X|Rest], P), ( X = tmpl(C, _) -> true ; X = C, atom(C) ), atom(C), findall(Bs-Ms, ( ( catch('$cpp_tmpl'(C, _, I), _, fail) ; catch('$cpp_spec'(C, _, _, I), _, fail) ), cpp_rc_unk_class(I, C, Bs, Ms) ), Ds), Ds \== [], !,
    \+ ( member(Bs1-_, Ds), member(base(_, Bn), Bs1), \+ atom(Bn) ), findall(Ms1, member(_-Ms1, Ds), Mss0), cpp_rc_unk_inner(Rest, Mss0, Mss).
cpp_rc_unk_class(declare(_, base(_, [S])), C, Bs, Ms) :- ( S = class(_, C0, Bs, Ms) ; S = struct(C0, Ms), Bs = [] ), ( C0 = tmpl(C, _) -> true ; C0 == C ), is_list(Ms), !.
cpp_rc_unk_inner([], Mss, Mss).
cpp_rc_unk_inner([X|Xs], Mss0, Mss) :- ( X = tmpl(C, _) -> true ; X = C ), atom(C), findall(Bs-Ms, ( member(Ms0, Mss0), member(M0, Ms0), ( M0 = nested(B) ; M0 = template(_, _, M1), ( M1 = [nested(B)|_] ; M1 = nested(B) ) ), cpp_rc_unk_class(declare(0, B), C, Bs, Ms) ), Ds), Ds \== [],
    \+ ( member(Bs1-_, Ds), member(base(_, Bn), Bs1), \+ atom(Bn) ), findall(Ms1, member(_-Ms1, Ds), Mss1), cpp_rc_unk_inner(Xs, Mss1, Mss2), append(Mss0, Mss2, Mss).
%% ... the names that the body declares, a type's and a value's, a template's argument among their uses: `using T = decltype(a * 1); Mat<T> r;' and `constexpr int k = 2;
%% Mat<int, k> r;' in a function template were `use of undeclared identifier 'T''
cpp_rc_unk_own(B, Ex, Ex1) :- findall(N, ( ck_sub_term(Y, B), compound(Y), cpp_rc_unk_names(Y, N), atom(N) ), Ns0), sort(Ns0, Ns), append(Ns, Ex, Ex1).
cpp_rc_unk_names(Y, N) :- memberchk(Y, [var(N, _, _), param(_, N), param(_, N, _), struct(N, _), union(N, _), enum(N, _), enum_class(N, _), class(_, N, _, _), tparam(_, N, _), enumerator(N, _)]).
cpp_rc_unk_names(using(_, U), N) :- ck_sub_term(N, U), atom(N).
%% ... a typedef's: the name is an int's, and an alias-declaration's is no name at all, as clang++ has the two
cpp_rc_unk_vs([], _, _, [], []).
cpp_rc_unk_vs([var(N, T0, I)|Vs0], Ex, L, Vs, Fs) :- cpp_rc_unk_t(T0, Ex, L, T, F0), ( F0 = [Fz|_], atom(N) -> F = [Fz], ( cpp_rc_using_at(N) -> ( nb_current('$cpp_rc_notype', Us) -> true ; Us = [] ), nb_setval('$cpp_rc_notype', [N|Us]), Vs = Vs1 ; ccl_note_typedef(N, T), Vs = [var(N, T, I)|Vs1] ) ; F = F0, Vs = [var(N, T, I)|Vs1] ),
    cpp_rc_unk_vs(Vs0, Ex, L, Vs1, Fs1), ( Fs1 = [G|_], F = [G|_] -> Fs = Fs1 ; append(F, Fs1, Fs) ).
cpp_rc_using_at(N) :- nb_getval('$ccl_src_file', F), catch(dr_en_toks(F, Ts), _, fail), append(_, [tok(kw, using, _), tok(id, N, _), tok(p, '=', _)|_], Ts), !.
cpp_rc_class_of(typedef(_, Vs), C, Ms) :- !, cpp_rc_td_record(Vs, C, Ms, _), atom(C).
cpp_rc_class_of(declare(_, base(_, [S])), C, Ms) :- ( S = class(_, C, _, Ms) ; S = struct(C, Ms) ), is_list(Ms), !.
cpp_rc_td_record([var(_, T, _)|_], C, Ms, S) :- ck_sub_term(X, T), compound(X), X = base(_, [S]), compound(S), ( S = class(_, C, _, Ms) ; S = struct(C, Ms) ; S = union(C, Ms) ), is_list(Ms), !.
%% ... the class's record and the template's text too, whose members are made from them
cpp_rc_unk_registry(I0, I) :- cpp_rc_class_of(I0, C, Ms0), cpp_rc_class_of(I, _, Ms), findall(C-N, ( nth0(K, Ms0, member(T0, N, _)), nth0(K, Ms, member(T, _, _)), T \== T0 ), Bs), nb_getval('$cpp_rc_badmem', Bs0), append(Bs, Bs0, Bs1), nb_setval('$cpp_rc_badmem', Bs1), fail.
cpp_rc_unk_registry(I0, I) :-
    (   I0 = template(_, _, J0), I = template(_, _, J), '$cpp_tmpl'(N, TPs, It), It == J0 -> retract('$cpp_tmpl'(N, TPs, It)), assertz('$cpp_tmpl'(N, TPs, J))
    ;   I = declare(L, base(_, [class(_, C, _, Ms)])), catch('$cpp_cls'(C, cls(B, Ds0, Ms0, Ss, Df, Tr)), _, fail) -> cpp_members_own_names(Ms, Ex), cpp_rc_unk_ms(Ds0, L, [C|Ex], Ds, _), cpp_rc_unk_ms(Ms0, L, [C|Ex], Ms1, _), retract('$cpp_cls'(C, _)), assertz('$cpp_cls'(C, cls(B, Ds, Ms1, Ss, Df, Tr))), ( retract('$cpp_clsl'(C, cls(B, Ds0, Ss, Df, Tr))) -> assertz('$cpp_clsl'(C, cls(B, Ds, Ss, Df, Tr))) ; true )
    ;   true ), ccl_tables_changed.
%% ... the errors of a handler's or a closure's parameters as a statement at the head of the body, at the line where each name stands
cpp_rc_unk_said(Fs, Ns, expr(L, '$refused'(K))) :- findall(error(not_lowered(W), where(file, line(L1))), ( member(L0-W, Fs), cpp_rc_unk_line(W, L0, L1) ), Es), Es = [E0|Es1], E0 = error(_, where(_, line(L))), ( Es1 == [] -> E = E0 ; E = several(Es) ), cpp_rc_err(E, Ns, K).
cpp_rc_unk_line(W, L0, L) :- ( W = unknown_type(N) ; W = undeclared_use(N) ; W = no_type_in_ns(N, _) ; W = fault([_, N|_]) ), catch(( ccl_line_plain(L0, F, P0) -> true ; nb_getval('$ccl_src_file', F), P0 = L0 ), _, fail), catch(dr_en_toks(F, Ts), _, fail), member(tok(id, N, L1), Ts), integer(L1), L1 >= P0, !, L is L0 + L1 - P0.
cpp_rc_unk_line(_, L, L).
cpp_rc_unk_sig(L, Ex, R0, Ps0, R, Ps, Fs, Ns) :- cpp_rc_unk_t(R0, Ex, L, R, Fr), cpp_rc_unk_ps(Ps0, Ex, L, Ps, Fp, Ns), append(Fr, Fp, Fs).
cpp_rc_unk_ps([], _, _, [], [], []).
cpp_rc_unk_ps([P0|Ps0], Ex, L, [P|Ps], Fs, Ns) :- ( compound(P0), P0 =.. [param, T0, N|As] -> cpp_rc_unk_t(T0, Ex, L, T, F), P =.. [param, T, N|As] ; P = P0, F = [], N = anon ), cpp_rc_unk_ps(Ps0, Ex, L, Ps, Fs1, Ns1), append(F, Fs1, Fs), ( F \== [], atom(N), N \== anon -> Ns = [N|Ns1] ; Ns = Ns1 ).
cpp_rc_unk_ms([], _, _, [], []).
cpp_rc_unk_ms([M0|Ms0], L, Ex, [M|Ms], Fs) :- ( compound(M0), cpp_unknown_member_line(L, M0, ML), cpp_rc_unk_m(M0, ML, Ex, M, F0) -> true ; M = M0, F0 = [] ),
    ( F0 = [_-_], M0 = member(_, N, _), atom(N), F0 = [Lf-_], cpp_rc_after_comma(Lf, N) -> F = [] ; F = F0 ), cpp_members_value_names([M0], Vn), append(Vn, Ex, Ex1), cpp_rc_unk_ms(Ms0, L, Ex1, Ms, Fs1), append(F, Fs1, Fs).   % (a member's declaration of several names says its type once, 1.6.214)
cpp_rc_unk_m(member(T0, N, W), L, Ex, member(T, N, W), F) :- cpp_rc_unk_t(T0, Ex, L, T, F).
cpp_rc_unk_m(method(ML, Qs, R0, N, Ps0, V, B), L, Ex, method(ML, Qs, R, N, Ps, V, B), F) :- cpp_rc_unk_sig(L, Ex, R0, Ps0, R, Ps, F, _).
cpp_rc_unk_m(ctor(ML, Qs, Ps0, Is, B), L, Ex, ctor(ML, Qs, Ps, Is, B), F) :- cpp_rc_unk_ps(Ps0, Ex, L, Ps, F, _).
cpp_rc_unk_m(typedef(TL, Vs0), L, Ex, typedef(TL, Vs), F) :- is_list(Vs0), ( integer(TL), TL > 0 -> L1 = TL ; L1 = L ), cpp_rc_unk_vs(Vs0, Ex, L1, Vs, F).
cpp_rc_unk_m(template(TL, TPs, M0), L, Ex0, template(TL, TPs, M), F) :- is_list(TPs), findall(P, ( member(TP, TPs), compound(TP), arg(_, TP, P), atom(P) ), Ex1), append(Ex1, Ex0, Ex), ( cpp_unknown_member_line(L, M0, ML) -> true ; ML = L ), cpp_rc_unk_m(M0, ML, Ex, M, F).
cpp_rc_unk_t(T, _, _, T, []) :- \+ compound(T), !.
cpp_rc_unk_t(base(Q, [typedef(X)]), Ex, L, base(Q, [int]), [L-W]) :- cpp_spec_unknown(typedef(X), Ex, W), !.
cpp_rc_unk_t(ptr(Q, T0), Ex, L, ptr(Q, T), F) :- !, cpp_rc_unk_t(T0, Ex, L, T, F).
cpp_rc_unk_t(ref(Q, T0), Ex, L, ref(Q, T), F) :- !, cpp_rc_unk_t(T0, Ex, L, T, F).
cpp_rc_unk_t(rref(Q, T0), Ex, L, rref(Q, T), F) :- !, cpp_rc_unk_t(T0, Ex, L, T, F).
cpp_rc_unk_t(arr(N, T0), Ex, L, arr(N, T), F) :- !, cpp_rc_unk_t(T0, Ex, L, T, F).
cpp_rc_unk_t(fn(R0, Ps0, V), Ex, L, fn(R, Ps, V), F) :- is_list(Ps0), !, cpp_rc_unk_sig(L, Ex, R0, Ps0, R, Ps, F, _).
cpp_rc_unk_t(T, _, _, T, []).
cpp_rc_warns(Ws) :- ( nb_current('$cpp_warns', Ws0) -> Ws = Ws0 ; Ws = [] ).
cpp_rc_item_(E, _, Js, Js) :- var(E), !.
cpp_rc_item_(E, _, _, _) :- cpp_rc_note_fits(E), fail.
%% A MEMBER OF A TYPE THAT NO FIELD HAS IS AN INT OF ITS RECORD (1.6.214; clang's ActOnField makes an invalid field): `struct S { struct Q b; int c; };' over a Q that is declared only lost S, whose uses
%% were of an incomplete type. Its error is said, and the record stands with its other members
cpp_rc_item_(E, I, _, Js) :- ( nb_current('$ir_fail_note', Nt) -> true ; Nt = none ), cpp_rc_field_bad(E, I, I1), !, nb_setval('$ir_fail_note', Nt), arg(1, I, L), cpp_rc_lined(E, L, E1), cpp_rc_err(E1, [], K), cpp_rc_item(I1, Js1), Js = ['$refused'(L, K)|Js1].
%% (an error of the declaration whole, `auto *p = &g, *q = &d;' of two pointees, is none of a declarator's alone, and was lost, 1.6.209)
cpp_rc_item_(E, declaration(L, Sto, B, [V, V1|Vs]), _, Js) :- !, ( nb_current('$ir_fail_note', Nt) -> true ; Nt = none ), nb_getval('$cpp_rc_errs', Es0),
    findall(declaration(L, Sto, B, [X]), member(X, [V, V1|Vs]), Ds), cpp_rc_items(Ds, Js0), nb_getval('$cpp_rc_errs', Es1),
    ( Es1 == Es0, E \== none, \+ ir_rc_through(E) -> nb_setval('$ir_fail_note', Nt), cpp_rc_lined(E, L, E1), cpp_rc_err(E1, [], K), Js = ['$refused'(L, K)|Js0] ; Js = Js0 ).
cpp_rc_item_(E, I, _, Js) :- ( ir_rc_through(E) -> throw(E) ; true ), ( I =.. [_, L|_], integer(L) -> true ; L = 0 ), ( nb_current('$ir_fail_note', Nt) -> true ; Nt = none ), nb_getval('$cpp_rc_errs', Es0), nb_getval('$cpp_poison', Ps0), nb_getval('$cpp_rc_ierrs', Ie0), cpp_rc_warns(Ws), ir_rc_scope_to(0),
    nb_setval('$cpp_rec', item), nb_setval('$cpp_rc_front', []), ( catch(( cpp_item_check(I), cpp_dflt_unbrace(I, I9), cpp_dflt_mend(I9, Im), cpp_item(Im, Js10) ), E1, true) -> ( nonvar(E1) -> true ; nb_getval('$cpp_rc_front', Fr), cpp_rc_weave_item(I, Fr, Js10, Js1) ) ; E1 = none ), nb_setval('$cpp_rec', no), ir_rc_scope_to(0), nb_getval('$cpp_rc_errs', Es1), nb_setval('$cpp_poison', Ps0),
    (   var(E1), ( Es1 \== Es0 -> true ; E = error(not_lowered(lambda_result_type), _) -> true ; nb_getval('$cpp_rc_ierrs', Ie1), Ie1 \== Ie0 ) -> Js = Js1   % ... or an instance's that it asks (1.6.214)
    ;   nonvar(E1), E1 \== none, ir_rc_through(E1) -> throw(E1)
    ;   nb_setval('$cpp_rc_errs', Es0), nb_setval('$cpp_warns', Ws), nb_setval('$ir_fail_note', Nt), ( cpp_rc_mentions(I, Ps0) -> E2 = silent ; I = declaration(_, _, _, _), E \= error(not_lowered(faults(_)), _), cpp_rc_undeclared(E, L, I, E2) -> true ; I = declaration(_, _, _, [V9]), cpp_rc_narrows(E, L, V9, E2) -> true ; E2 = E ),   % ... each name of a declaration that nothing declares, `auto *v = nosuch;' (1.6.209)
        ( cpp_rc_bare_item(I, Js2) -> Ns = [] ; cpp_rc_bare_obj(E, I, Js2) -> Ns = [] ; Js2 = [], cpp_rc_item_names(I, Ns), cpp_rc_poison(Ns) ), nb_setval('$ir_fail_note', Nt), ( E2 \== silent, Nt == none -> cpp_rc_cands(E, L, I) ; true ), cpp_rc_lined(E2, L, E3), ( I = declaration(_, _, _, [X3]) -> true ; X3 = I ), ( E3 = error(_, _), cpp_rc_cands(E3, L, X3) -> true ; true ), cpp_rc_err(E3, Ns, K), ( I = declaration(_, _, _, [V8]) -> cpp_rc_convs(K, E, L, V8) ; true ), Js = ['$refused'(L, K)|Js2] ), !.
cpp_rc_field_bad(error(not_lowered(W), _), I, I1) :- compound(W), ck_sub_term(S0, I), compound(S0), S0 =.. [F|As0], memberchk(F, [struct, union, class]), append(As1, [Ms0], As0), is_list(Ms0), ( F == class -> arg(2, S0, C) ; arg(1, S0, C) ),
    append(Pre, [member(T, N, _)|Post], Ms0), atom(N), cpp_rc_field_says(C, T, N, W), !, append(Pre, [member(base([], [int]), N, none)|Post], Ms), append(As1, [Ms], As), S =.. [F|As], cpp_subst_term(S0, S, I, I1), cpp_rc_field_registry(C, N, Ms).
cpp_rc_field_says(_, T, _, auto_member(_)) :- !, T = base(Q, [auto]), \+ memberchk(static, Q).
cpp_rc_field_says(C, T, _, incomplete_field(A)) :- atom(C), ( T = arr(_, B) -> true ; B = T ), B = base(_, [K]), ( K = typedef(C) ; K = struct(C, _) ; K = union(C, _) ; K = class(_, C, _, _) ), sub_atom(A, _, _, _, C), !.   % the record itself
cpp_rc_field_says(C, T, N, W) :- Ms = [member(T, N, none)], catch(( cpp_unknown_members_check(1, Ms), cpp_incomplete_members_check(1, C, Ms), cpp_abstract_members_check(1, C, Ms) ), E, true), nonvar(E), E = error(not_lowered(W1), _), W1 == W.
cpp_rc_field_registry(C, N, Ms) :- nb_getval('$cpp_rc_badmem', Bs), nb_setval('$cpp_rc_badmem', [C-N|Bs]),
    (   catch('$cpp_cls'(C, cls(B, Ds0, Ms0, Ss, Df, Tr)), _, fail) -> cpp_rc_field_int(Ds0, N, Ds), cpp_rc_field_int(Ms0, N, Ms1), retract('$cpp_cls'(C, _)), assertz('$cpp_cls'(C, cls(B, Ds, Ms1, Ss, Df, Tr))), ( retract('$cpp_clsl'(C, cls(B, Ds0, Ss, Df, Tr))) -> assertz('$cpp_clsl'(C, cls(B, Ds, Ss, Df, Tr))) ; true )
    ;   atom(C), C \== anon -> ccl_note_tag(C, Ms) ; true ), ccl_tables_changed.
cpp_rc_field_int([], _, []).
cpp_rc_field_int([M0|Ms0], N, [M|Ms]) :- ( M0 = member(_, N0, _), N0 == N -> M = member(base([], [int]), N, none) ; M = M0 ), cpp_rc_field_int(Ms0, N, Ms).
%% a block's class under the recovery is an item too (1.6.214): its faults and its member functions' errors are said and it stands
cpp_rc_class_item(I, Its) :- cpp_rc_on, cpp_rc_asserts_in(I, Ks), !, cpp_rc_class_item(I, Its), ( nb_current('$cpp_rc_here', Fr) -> true ; Fr = [] ), append(Ks, Fr, Fr1), nb_setval('$cpp_rc_here', Fr1).
cpp_rc_class_item(I, Its) :- nb_current('$cpp_rc_loose', yes), cpp_rc_on, !, nb_getval('$cpp_rec', R), ( nb_current('$cpp_rc_front', Fr0) -> true ; Fr0 = [] ), nb_setval('$cpp_rec', item), nb_setval('$cpp_rc_front', []),
    ( catch(( cpp_item_check(I), cpp_dflt_unbrace(I, I9), cpp_dflt_mend(I9, Im), cpp_item(Im, Its0) ), E, true) -> true ; E = none ), nb_getval('$cpp_rc_front', Fr), nb_setval('$cpp_rec', R), nb_setval('$cpp_rc_front', Fr0), ( var(E) -> Its = Its0, nb_setval('$cpp_rc_here', Fr) ; E == none -> fail ; throw(E) ).
cpp_rc_class_item(I, Its) :- cpp_item(I, Its).
cpp_rc_local_item :- nb_current('$cpp_rc_loose', yes), cpp_rc_on.   % ... whose faults its own walk says then, each
%% ... a function whose later statement is refused is walked again, and its local class is made once: the class's faults are said again with it (1.6.214)
cpp_rc_note_faults(C) :- ( cpp_rc_on, nb_current('$cpp_rc_here', Fr), Fr = [_|_] -> forall(( member(L-K, Fr), cpp_rc_kept(K, E, Nt, _) ), assertz('$cpp_rc_lfault'(C, L, E, Nt))) ; true ).
cpp_rc_again_faults(C) :- ( catch('$cpp_rc_lfault'(C, _, _, _), _, fail), cpp_rc_on -> nb_getval('$cpp_rc_errs', Es), findall(L-K, ( '$cpp_rc_lfault'(C, L, E, Nt), ( memberchk(r(K, E, _, _), Es) -> true ; nb_setval('$ir_fail_note', Nt), cpp_rc_err(E, [], K) ) ), Ks), nb_setval('$cpp_rc_here', Ks) ; true ).
%% A NESTED CLASS'S MEMBER FUNCTIONS ARE UNITS OF RECOVERY TOO (1.6.214), as its holder's are: they are walked with the holder's registration, before any item, and the first error of them was the one that was said. Each error is
%% kept by its function's line and stands with the item that holds the class, among the holder's own by their lines
cpp_rc_nested_item(I, Its) :- cpp_rc_on, nb_getval('$cpp_in_lib', no), nb_current('$cpp_rec', R), memberchk(R, [no, item]), \+ nb_current('$cpp_nest_try', yes), \+ nb_current('$cpp_ci', [_|_]), !, ( nb_current('$cpp_rc_front', Fr0) -> true ; Fr0 = [] ), nb_setval('$cpp_rec', item), nb_setval('$cpp_rc_front', []),
    ( catch(cpp_item(I, Its0), E, true) -> true ; E = none ), nb_getval('$cpp_rc_front', Fr), nb_setval('$cpp_rec', R), nb_setval('$cpp_rc_front', Fr0),
    ( var(E) -> findall(L-K, ( member('$refused'(L, K), Its0) ; member(L-K, Fr) ), Ks), ( R == item -> keysort(Ks, Ks9), append(Fr0, Ks9, Fr1), nb_setval('$cpp_rc_front', Fr1), Kn = [] ; Kn = Ks ), findall(J, ( member(J, Its0), \+ J = '$refused'(_, _) ), Its), forall(member(L1-K1, Kn), assertz('$cpp_rc_nref'(L1, K1))), forall(( member(F, Its), F = function(L2, _, _, N, _, _, _), atom(N) ), assertz('$cpp_rc_nfn'(L2, N))) ; E == none -> fail ; throw(E) ).
cpp_rc_nested_item(I, Its) :- cpp_item(I, Its).
cpp_rc_nested_in(I, Ks) :- catch('$cpp_rc_nref'(_, _), _, fail), cpp_rc_record(I, _, _, _), findall(L-K, ( '$cpp_rc_nref'(L, K), cpp_rc_holds_fn(I, L) ), Ks0), Ks0 \== [], !, forall(member(L1-K1, Ks0), retract('$cpp_rc_nref'(L1, K1))), keysort(Ks0, Ks).
%% ... and the functions themselves stand there, for the errors that the lowering has of them
cpp_rc_nested_fns(I, Js0, Js) :- catch('$cpp_rc_nfn'(_, _), _, fail), cpp_rc_record(I, _, _, _), findall(L-N, ( '$cpp_rc_nfn'(L, N), cpp_rc_holds_fn(I, L) ), Ns0), Ns0 \== [], !, forall(member(L1-N1, Ns0), retract('$cpp_rc_nfn'(L1, N1))), keysort(Ns0, Ns), cpp_rc_nested_put(Ns, Js0, Js).
cpp_rc_nested_fns(_, Js, Js).
cpp_rc_nested_put([], Js, Js).
cpp_rc_nested_put([L-N|Ns], Js0, Js) :- ( append(Pre, [J|Post], Js0), compound(J), arg(1, J, L1), integer(L1), L1 > L -> append(Pre, ['$spec_here'([N]), J|Post], Js1) ; append(Js0, ['$spec_here'([N])], Js1) ), cpp_rc_nested_put(Ns, Js1, Js).
cpp_rc_holds_fn(I, L) :- ck_sub_term(Y, I), nonvar(Y), functor(Y, F, N), N > 0, memberchk(F, [method, ctor, dtor, template, class]), arg(1, Y, L1), L1 == L, !.
cpp_rc_holds_fn(I, L) :- nb_getval('$ccl_src_file', F), atom(F), catch(dr_tok_file(F, Ts), _, fail), append(_, [tok(kw, K, _), tok(id, N, L)|_], Ts), memberchk(K, [struct, class, union]), ck_sub_term(Y, I), compound(Y), Y = class(_, N0, _, _), N0 == N, !.   % ... a nested class's own line, a final base's (1.6.218)
%% ... its faults where it stands, statements that hold them
cpp_rc_here(Ts, Ts1) :- nb_current('$cpp_rc_here', Fr), Fr = [_|_], !, nb_setval('$cpp_rc_here', []), findall(expr(L, '$refused'(K)), member(L-K, Fr), Ss), append(Ss, Ts1, Ts).
cpp_rc_here(Ts, Ts).
%% the faults of an item that stands (cpp_item_check/1): each said, in its place among the item's own errors
cpp_rc_softs(Fs) :- cpp_rc_on, \+ nb_current('$cpp_named_only', yes), nb_current('$cpp_ci', Cs), Cs = [_|_], \+ ( member(_-(_-Nt), Fs), Nt \== none ), !, cpp_rc_inst_softs(Fs, ci(Cs)).   % a class template's instance, a class still (1.6.214); one that only a pointer names is asked again where a complete type is
cpp_rc_softs(Fs) :- nb_current('$cpp_rec', item), !, ( nb_current('$cpp_line', L9) -> true ; L9 = 0 ), forall(member(L-(W-Nt), Fs), ( nb_setval('$ir_fail_note', Nt), nb_setval('$cpp_line', L), cpp_rc_err(error(not_lowered(W), where(file, line(L))), [], K), nb_getval('$cpp_rc_front', Fr), append(Fr, [L-K], Fr1), nb_setval('$cpp_rc_front', Fr1), ( cpp_rc_body_word(W) -> true ; ( nb_current('$cpp_rc_softk', Sk) -> true ; Sk = [] ), nb_setval('$cpp_rc_softk', [K|Sk]) ) )), nb_setval('$cpp_line', L9).
cpp_rc_softs(Fs) :- Fs = [L-_, _|_], nb_current('$cpp_rec', R), R \== no, \+ ( member(_-(_-Nt), Fs), Nt \== none ), !, findall(L1-W1, member(L1-(W1-_), Fs), Xs), cpp_refuse(L, faults(Xs)).   % a block's class, several of one statement
cpp_rc_softs([L-(W-Nt)|_]) :- nb_setval('$ir_fail_note', Nt), cpp_refuse(L, W).
cpp_rc_inst_softs([], _).
cpp_rc_inst_softs([L-(W-_)|Fs], Cs) :- ( W == constexpr_virtual -> W1 = W ; W = with_notes(W0, Ns) -> W1 = with_notes(W0, [Cs|Ns]) ; W1 = with_notes(W, [Cs]) ), E = error(not_lowered(W1), where(file, line(L))), ( nb_current('$cpp_rc_ierrs', Is), member(r(_, E0, _, _), Is), E0 == E -> true ; cpp_rc_inst_say(L, E) ), ( Cs = ci(Cs0), last(Cs0, c(_, _, U)) -> Cs1 = at(U) ; Cs1 = Cs ), cpp_rc_inst_softs(Fs, Cs1).
%% ... a constructor's and a destructor's return is a word of its body, no fault of the class's own (1.6.221): it was said before the bodies that stand before it
cpp_rc_body_word(W) :- compound(W), functor(W, F, _), ( sub_atom(F, 0, 4, _, xtor) ; sub_atom(F, 0, 4, _, 'ret_') ), !.
%% ... A CLASS'S OWN FAULTS BEFORE THE BODIES OF ITS FUNCTIONS (1.6.219; [class.mem.general]/10, clang's ParseCXXMemberSpecification): its members' as they stand, then its default arguments', then its default member initializers', and a function's body is
%% read after them: `S3() {} int f() { return zz; } int m{2.5};' said the body's error first, and the constructor's conversion of the member before the member's own
cpp_rc_weave_item(I, Fr, Js0, Js) :- Fr = [_|_], I = declare(_, base(_, [class(_, _, _, Ms)])), is_list(Ms), nb_current('$cpp_rc_softk', Sk), findall(s(O, L, K), ( member(L-K, Fr), memberchk(K, Sk), cpp_rc_soft_order(Ms, L, O), O < 3 ), Ss), Ss \== [], findall(L-K, ( member(L-K, Fr), \+ memberchk(s(_, L, K), Ss) ), Rs), !, cpp_rc_weave(Rs, Js0, Js1),
   
    findall(O-'$refused'(L, K), member(s(O, L, K), Ss), Os0), keysort(Os0, Os), findall(R, member(_-R, Os), Rs1), cpp_rc_soft_split(Js1, Ds, Js2), append([Ds, Rs1, Js2], Js).
cpp_rc_weave_item(_, Fr, Js0, Js) :- cpp_rc_weave(Fr, Js0, Js).
cpp_rc_soft_order(Ms, L, O) :- ( member(dmi_line(_, L1), Ms), L1 == L -> O = 2 ; member(M, Ms), compound(M), ( M = method(L1, _, _, _, Ps, _, _) ; M = ctor(L1, _, Ps, _, _) ), L1 == L, member(param(_, _, D), Ps), D \== none -> O = 1 ; member(ctor(L, _, _, Ins, _), Ms), is_list(Ins), Ins \== [] -> O = 3 ; O = 0 ).   % (3: a constructor's initializer's, among its body's words)
cpp_rc_soft_split([J|Js], [J|Ds], Rs) :- compound(J), functor(J, declare, _), !, cpp_rc_soft_split(Js, Ds, Rs).
cpp_rc_soft_split(Js, [], Js).
cpp_rc_weave([], Js, Js).
cpp_rc_weave([L-K|Fr], Js0, Js) :- append(Pre, [J|Post], Js0), compound(J), arg(1, J, L1), integer(L1), L1 > L, !, append(Pre, ['$refused'(L, K), J|Post], Js1), cpp_rc_weave(Fr, Js1, Js).
cpp_rc_weave([L-K|Fr], Js0, Js) :- cpp_rc_weave_past(Js0, L, Rs, Js2), ( Js2 = [J|_], compound(J), functor(J, F, _), F \== declare -> append(Rs, ['$refused'(L, K)|Js2], Js1) ; append(Js0, ['$refused'(L, K)], Js1) ), cpp_rc_weave(Fr, Js1, Js).
%% ... after the faults of the item that stand before it there
cpp_rc_weave_past([J|Js], L, [J|Rs], Rest) :- compound(J), J = '$refused'(L0, _), integer(L0), L0 =< L, !, cpp_rc_weave_past(Js, L, Rs, Rest).
cpp_rc_weave_past(Js, _, [], Js).
%% an error that names no line is at its item's
cpp_rc_lined(error(not_lowered(faults(Xs)), Wh), _, several(Es)) :- !, ( Wh = where(Fn, _) -> true ; Fn = file ), findall(error(not_lowered(W), where(Fn, line(L))), member(L-W, Xs), Es).   % several of one item, an instance's (1.6.214)
cpp_rc_lined(error(W, where(Fn, line(0))), L, error(W, where(Fn, line(L)))) :- integer(L), L > 0, !.
cpp_rc_lined(E, _, E).
%% an object whose initializer is refused is one of its type still
cpp_rc_bare_item(declaration(L, _, B, [var(N, T, I)]), Js) :- I \== none, atom(N), cpp_rc_unconst(T, T1), \+ ( T1 = base(_, [typedef(TN0)]), cpp_ctad_name(TN0, TN), \+ cpp_class_l(TN, _), \+ ccl_typedef_of(TN, _), \+ ( catch(ccl_tag(TN, _), _, fail), \+ catch('$cpp_tmplh'(TN, _, _, _), _, fail) ) ), catch(cpp_item(declaration(L, none, B, [var(N, T1, none)]), Js), _, fail), !.   % (a class template's name that nothing deduced is no type, 1.6.214)
cpp_rc_items([], []).
cpp_rc_items([I|Is], Js) :- cpp_rc_item(I, Js0), cpp_rc_items(Is, Js1), append(Js0, Js1, Js).
cpp_rc_item_names(template(_, _, J), Ns) :- !, cpp_rc_item_names(J, Ns).
cpp_rc_item_names(I, Ns) :- findall(N, ( ( I = function(_, _, _, N0, _, _, _) ; I = declaration(_, _, _, Vs), member(var(N0, _, _), Vs) ; I = typedef(_, Vs), member(var(N0, _, _), Vs) ; I = declare(_, base(_, [S])), compound(S), ( S =.. [_, _, N0, _, _] ; S =.. [_, N0, _] ; S =.. [K, _, Ms], memberchk(K, [enum, enum_class]), is_list(Ms), member(enumerator(N0, _), Ms) ) ), ( atom(N0) -> N = N0 ; N0 = scoped(_, N), atom(N) ) ), Ns).
cpp_rc_poison(Ns) :- nb_getval('$cpp_poison', Ps), append(Ns, Ps, Ps1), nb_setval('$cpp_poison', Ps1).
%% an error of the tree, by its number: the error, its note and the names that it leaves without a declaration
%% AN INSTANCE OF THE PROGRAM'S TEMPLATE THAT A STATEMENT OF THE RECOVERY ASKS HAS A BODY OF ITS OWN (1.6.214; [temp.inst]): each statement of it that is
%% refused says its words in it, and the statement that asked it is right, where the first refusal was the asking statement's, `g<int>(3)', with no
%% `in instantiation of ...' and the rest of the body unsaid. Its errors are kept beside the walk's, which a refused statement takes back, each under a number
%% of the instance's own; the names that are no declarations are the asking body's, not its. An unevaluated operand's instance throws as before
cpp_rc_inst(Of, G) :- nb_current('$cpp_rc_loose', yes), ir_rc_on, \+ nb_current('$cpp_uneval', yes), cpp_rc_inst_own(Of), !,
    nb_getval('$cpp_rc_errs', Es0), nb_getval('$cpp_poison', Ps0), nb_getval('$cpp_rec', R0), ( nb_current('$cpp_rc_ino', N0) -> true ; N0 = 0 ), N is N0 + 1, nb_setval('$cpp_rc_ino', N), ( nb_current('$cpp_rc_base', B0) -> true ; B0 = 0 ), B is N * 100000,
    ( nb_current('$ir_fail_note', Nt) -> true ; Nt = none ), nb_setval('$cpp_rc_base', B), nb_setval('$cpp_rc_errs', []), ( nb_current('$cpp_rc_splitting', Sp0) -> true ; Sp0 = no ), ( Of == closure -> true ; nb_setval('$cpp_poison', []), nb_setval('$cpp_rc_splitting', yes) ), nb_setval('$cpp_rec', item),   % (an instance's statement ends at its first error, as clang++ rebuilds it: cpp_rc_split/4)
    ( catch(G, E, true) -> true ; E = fail ), nb_setval('$cpp_rc_splitting', Sp0), nb_getval('$cpp_rc_errs', Es1), nb_setval('$cpp_rc_base', B0), nb_setval('$cpp_rc_errs', Es0), nb_setval('$cpp_poison', Ps0), nb_setval('$cpp_rec', R0),
    (   var(E) -> nb_setval('$ir_fail_note', Nt), ( nb_current('$cpp_rc_ierrs', Is0) -> true ; Is0 = [] ), append(Es1, Is0, Is1), nb_setval('$cpp_rc_ierrs', Is1) ; E == fail -> fail ; throw(E) ).
cpp_rc_inst(_, G) :- call(G).
%% ... a specialization that an item defines among them, which no statement asks: its errors are its own functions'
cpp_rc_loosely(G) :- ( nb_current('$cpp_rc_loose', Lo) -> true ; Lo = no ), nb_setval('$cpp_rc_loose', yes), ( catch(G, E, ( nb_setval('$cpp_rc_loose', Lo), throw(E) )) -> nb_setval('$cpp_rc_loose', Lo) ; nb_setval('$cpp_rc_loose', Lo), fail ).
%% ... AND A CLASS TEMPLATE'S INSTANCE WHOSE STATIC ASSERTION IS FALSE IS A CLASS STILL (1.6.214; [dcl.pre]/10, [temp.inst]): each such assertion is said, once an
%% instance, and what names the class goes on; the assertion threw out of the statement or of the unit's own walk, whose second run left the template
%% out: `no template named 'B'' at each later use, and the assertions of the unit's other instances were lost
cpp_rc_member_asserts(C, Ms) :- cpp_rc_on, !, ignore(( member(static_assert(L, X, M), Ms), catch(cpp_in_class(C, cpp_static_assert(none, L, X, M)), E, true), ( var(E) -> fail ; E = error(W, here(_, _)), ( W = static_assert_failed(_) ; W = static_assert_unfolded(_) ; W == static_assert_unfolded ) -> cpp_rc_inst_said(C, L, E) ; throw(E) ) )).   % an instance ends at its first one (clang's InstantiateClass)
cpp_rc_member_asserts(C, Ms) :- cpp_member_asserts(C, Ms).
cpp_rc_inst_said(C, L, error(W, Wh)) :- ( nb_current('$cpp_ci', Cs0) -> cpp_ci_insts(Cs0, Cs) ; Cs = [] ), cpp_rc_assert_of(L, W, Wh, Cs, E),
    cpp_rc_inst_word([C], Cs, L, E).
cpp_rc_inst_word(Hs, Cs, L, E) :- ( nb_current('$cpp_named_only', yes) -> cpp_ci_named(Cs, Nms), append(Hs, Nms, Cs1), ( catch('$cpp_rc_pend'(_, L, E0), _, fail), E0 == E -> true ; assertz('$cpp_rc_pend'(Cs1, L, E)) )   % the instances that hold it with it
    ;   cpp_rc_inst_say(L, E) ).
%% an explicit specialization is no instance, and a class of it none (1.6.214; [temp.expl.spec]/1)
cpp_ci_insts([], []).
cpp_ci_insts([m(C, L)|Xs], [m(C, L)|Ys]) :- !, cpp_ci_insts(Xs, Ys).
cpp_ci_insts([c(N, A, _)|_], []) :- '$cpp_iname'(N, A1, C), A1 == A, cpp_class_spec_own(C), !.
cpp_ci_insts([X|Xs], [X|Ys]) :- cpp_ci_insts(Xs, Ys).
cpp_rc_assert_of(L, W, Wh, Cs, error(static_assert_of(W, Rq, Nt, Cs), Wh)) :- cpp_reset('$cpp_assert_failed'/2), ( W = static_assert_failed(T), nb_current('$dr_assert_notes', [a(L, T, Rq, Nt)|_]) -> true ; Rq = none, Nt = none ).
%% ... AND A CLASS OF THE PROGRAM'S OWN SO (1.6.214): each of its false assertions is said where the class stands, and the class is whole for what follows. The first ended its registration, and the unit was read again without
%% the member: a nested class's took the nested class with it, `static_assert(sizeof(A::I) == 4);' was no constant then, the errors of the class's functions were lost and a local class was incomplete
cpp_rc_class_asserts(C, Ms) :- nb_current('$cpp_nest_try', yes), !, cpp_member_asserts(C, Ms).   % an instance's member class: the refusal is the class's (cpp_nested_try/3)
cpp_rc_class_asserts(C, Ms) :- cpp_rc_on, nb_getval('$cpp_in_lib', no), \+ nb_current('$cpp_ci', [_|_]), !,
    forall(member(static_assert(L, X, M), Ms), ( catch(cpp_in_class(C, cpp_static_assert(none, L, X, M)), E, true), ( var(E) -> true ; E = error(W, here(_, _)), memberchk(W, [static_assert_failed(_), static_assert_unfolded(_), static_assert_unfolded]) -> cpp_rc_assert_of(L, W, here(none, L), [], E1), assertz('$cpp_rc_casrt'(L, X, E1)) ; throw(E) ) )).
cpp_rc_class_asserts(C, Ms) :- cpp_rc_member_asserts(C, Ms).
cpp_rc_asserts_in(I, Ks) :- catch('$cpp_rc_casrt'(_, _, _), _, fail), cpp_rc_record(I, _, _, _), findall(p(L, X, E), ( '$cpp_rc_casrt'(L, X, E), cpp_rc_holds_assert(I, L, X) ), Ps), Ps \== [], !, cpp_rc_asserts_said(Ps, Ks).
cpp_rc_holds_assert(I, L, X) :- ck_sub_term(Y, I), nonvar(Y), Y = static_assert(L1, X1, _), L1 == L, X1 =@= X, !.
cpp_rc_asserts_said(Ps0, Ks) :- findall(L-p(L, X, E), member(p(L, X, E), Ps0), Ps1), keysort(Ps1, Ps), findall(L-K, ( member(_-p(L, X, E), Ps), ( retract('$cpp_rc_casrt'(L, X, E)) -> true ; true ), cpp_rc_err(E, [], K) ), Ks).
%% ... of a class that no item of the unit's own walk is
cpp_rc_asserts_left([unit(Is)|Us], [unit(Js)|Us]) :- ( catch('$cpp_rc_casrt'(_, _, _), _, fail) -> true ; catch('$cpp_rc_nref'(_, _), _, fail) ), !, findall(p(L, X, E), '$cpp_rc_casrt'(L, X, E), Ps), cpp_rc_asserts_said(Ps, Ks0), findall(L1-K1, retract('$cpp_rc_nref'(L1, K1)), Ks1), append(Ks0, Ks1, Ks), findall('$refused'(L, K), member(L-K, Ks), Rs), append(Is, Rs, Js).
cpp_rc_asserts_left(Us, Us).
cpp_rc_inst_say(L, E) :- ( nb_current('$cpp_rc_ino', N0) -> true ; N0 = 0 ), N is N0 + 1, nb_setval('$cpp_rc_ino', N), K is N * 100000,
    ( nb_current('$cpp_rc_ierrs', Is) -> true ; Is = [] ), nb_setval('$cpp_rc_ierrs', [r(K, E, none, [])|Is]), cpp_add_instance_items(['$refused'(L, K)]).
%% ... where a complete type is asked: a pointer's or a reference's target asks none, and its assertion waits for the use that does (cpp_type_named/2)
cpp_rc_pend_say(C) :- ( nb_current('$cpp_named_only', yes) -> cpp_rc_pend_held(C) ; findall(p(Cs, L, E), ( catch('$cpp_rc_pend'(Cs, L, E), _, fail), memberchk(C, Cs) ), Ps), Ps \== [] -> forall(( member(P, Ps), P = p(Cs, L, E) ), ( retract('$cpp_rc_pend'(Cs, L, E)), cpp_rc_pend_at(C, E, E1), cpp_rc_inst_say(L, E1) )) ; true ).
%% ... and an instance that is only named and that asks it holds it too (1.6.219): `K2<K<A<long long>>> k;' over `T q;' in K and in K2 built, A's false assertion waiting for a use of
%% A alone. The instances that are made about the naming ask nothing of it, `template <class T> struct K2 { X<T> *p; };'
cpp_rc_pend_held(C) :- nb_current('$cpp_ci', S), is_list(S), cpp_ci_named(S, Ns), Ns \== [], findall(p(Cs, L, E), ( catch('$cpp_rc_pend'(Cs, L, E), _, fail), memberchk(C, Cs), \+ ( member(N, Ns), memberchk(N, Cs) ) ), Ps), !,
    forall(member(p(Cs1, L1, E1), Ps), ( retract('$cpp_rc_pend'(Cs1, L1, E1)), cpp_rc_pend_at(C, E1, E2), append(Cs1, Ns, Cs2), assertz('$cpp_rc_pend'(Cs2, L1, E2)) )).
cpp_rc_pend_held(_).
cpp_ci_named(Cs, Ns) :- ( nb_current('$cpp_named_ci', S0), is_list(S0) -> true ; S0 = [] ), length(S0, K0), length(Cs, K), D is K - K0, findall(Nm, ( nth1(I, Cs, c(N, A, _)), I =< D, '$cpp_iname'(N, A1, Nm), A1 == A ), Ns).
%% ... at the line of that use
cpp_rc_pend_at(C, error(static_assert_of(W, Rq, Nt, Cs), Wh), error(static_assert_of(W, Rq, Nt, Cs1), Wh)) :- cpp_rc_pend_ci(C, Cs, Cs1), !.
cpp_rc_pend_at(C, error(not_lowered(with_notes(W, [ci(Cs)|Ns])), Wh), error(not_lowered(with_notes(W, [ci(Cs1)|Ns])), Wh)) :- cpp_rc_pend_ci(C, Cs, Cs1), !.   % (a member's specifier's too: `D<P> *p;' asks nothing, and `sizeof(*p)' does)
cpp_rc_pend_at(_, E, E).
cpp_rc_pend_ci(C, Cs, Cs1) :- '$cpp_iname'(N, A, C), append(Pre, [c(N0, A0, L0)|_], Cs), N0 == N, A0 == A, !, ( nb_current('$cpp_line', L1), integer(L1), L1 > 0 -> true ; L1 = L0 ), append(Pre, [c(N, A, L0)], Cs2), findall(c(N2, A2, L3), ( member(c(N2, A2, L2), Cs2), ( L2 == L0 -> L3 = L1 ; L3 = L2 ) ), Cs3),
    ( nb_current('$cpp_ci', S0), is_list(S0) -> true ; S0 = [] ), cpp_ci_over(S0, S), append(Cs3, S, Cs1).   % ... under the instances that are being made there, `D<A<short>> d;' over `struct D : T' (1.6.219)
%% ... WHAT DEPENDS ON NO PARAMETER IS THE TEMPLATE'S OWN TEXT'S (1.6.214; [temp.res.general]/6): clang++ says its error once, at the definition, with no note
%% of an instance, and no instance says it again. The statements of each template's text that do not depend are noted before the walk (cpp_tdef_s/7's,
%% the return's kept with whether the result depends); a refused statement of an instance that is one of them says nothing there, and the word is an item
%% of the unit at the template's place
cpp_rc_ndsts(Units) :- nb_setval('$cpp_rc_defs', []), ( ir_rc_on -> forall(( member(unit(Is), Units), cpp_tdef_in(Is, [], Units, _, _, Ps, R, Body, Dep0, _) ), ( catch(cpp_rc_ndst(Ps, R, Body, Dep0), _, true) -> true ; true )) ; true ).
cpp_rc_ndst(Ps, R, Body, Dep0) :- cpp_tdef_params(Ps, Dep0, _, Dep), ( ( cpp_tdef_dep(R, Dep) ; ck_sub_term(auto, R) ) -> Rd = yes ; Rd = no ), cpp_tdef_s(Body, k(void), Dep, B, _, _, []),
    forall(( ck_sub_term(S, B), compound(S), cpp_rc_ndst_of(S, L, X, Rd, D) ), assertz('$cpp_ndst'(L, X, D))), findall(S2, ( ck_sub_term(S2, Body), compound(S2), functor(S2, SF, _), memberchk(SF, [declaration, for_each, for, bindings, typedef]) ), Ds2), foldl(cpp_rc_ndst_local, Ds2, Dep, Dep2),
    forall(( ck_sub_term(S1, Body), compound(S1), ( S1 = expr(L1, X1) ; S1 = return(L1, X1) ; S1 = declaration(L1, _, _, X1) ), integer(L1), ck_sub_term(Y, X1), compound(Y), ( Y = member(O, M) ; Y = arrow(O, M) ), atom(M), O \== this, O \== id(this), \+ cpp_tdef_dep(O, Dep2) ), assertz('$cpp_ndst'(L1, Y, sub))).   % ... and a member's object that does not, in one that does (1.6.214)
%% ... the locals whose type or whose deduced type depends, `const T c = t;', are no such object
cpp_rc_ndst_local(S, D0, D) :- ( S = declaration(_, _, B, Vs), is_list(Vs) -> true ; S = for(_, decl(B, Vs), _, _, _), is_list(Vs) -> true ; S = typedef(_, Vs), is_list(Vs) -> B = none ; S = for_each(_, V, R, _), V = var(N0, VT, _) -> B = R, Vs = [var(N0, VT, R)] ; S = for_each(_, bindings(_, Bs), R, _), is_list(Bs) -> B = R, findall(var(N1, auto, R), member(N1, Bs), Vs) ; S = bindings(_, _, Bs, X), is_list(Bs) -> B = X, findall(var(N1, auto, X), member(N1, Bs), Vs) ; B = none, Vs = [] ),
    findall(N, ( member(var(N, T, I), Vs), atom(N), ( cpp_tdef_dep(T, D0) -> true ; cpp_tdef_dep(B, D0) -> true ; ck_sub_term(A, T), A == auto, nonvar(I), cpp_tdef_dep(I, D0) ) ), Ns), append(Ns, D0, D).
cpp_rc_ndst_of(expr(L, cast(base([], [void]), E)), L, E, Rd, Rd).
cpp_rc_ndst_of(expr(L, E), L, expr(L, E), _, no).
cpp_rc_ndst_of(declaration(L, _, _, Vs), L, V, _, no) :- member(V, Vs), V = var(_, T, I), ( I \== none -> true ; catch(cpp_type_unknown(T, _), _, fail) ).
cpp_rc_ndst_of(S, L, C, _, no) :- ( S = if(L, C, _, _) ; S = while(L, C, _) ; S = do(L, _, C) ; S = switch(L, C, _) ), nonvar(C), \+ C = id(_).
cpp_rc_def_mark(L, X, K) :- nb_current('$cpp_rc_base', B), B > 0, nb_getval('$cpp_rc_errs', [r(K, E, Nt, Ns)|Es]), E \== silent, compound(X), '$cpp_ndst'(L, X0, D), X0 == X, \+ ( D == yes, cpp_rc_converts(E) ), \+ ( E = error(not_lowered(Rw), _), compound(Rw), functor(Rw, RF, _), memberchk(RF, [ret_novalue, ret_value]) ), !,   % a return's own is the instance's again
    cpp_rc_def_put(L, K, E, Nt, Ns, Es).
%% ... a member function of an object that does not depend, in a statement that does (1.6.214): `int y = c.f() + x;' over a `const S c'
cpp_rc_def_mark(L, _, K) :- nb_current('$cpp_rc_base', B), B > 0, nb_getval('$cpp_rc_errs', [r(K, E, Nt, Ns)|Es]), E = error(not_lowered(Wt), _), ( Wt = const_this_as(M, _) ; Wt = const_this(M, _) ), '$cpp_ndst'(L, Y, sub), ( Y = member(_, M) ; Y = arrow(_, M) ), !, cpp_rc_def_put(L, K, E, Nt, Ns, Es).
cpp_rc_def_mark(_, _, _).
cpp_rc_def_put(L, K, E, Nt, Ns, Es) :- nb_setval('$cpp_rc_errs', [r(K, silent, none, Ns)|Es]), nb_getval('$cpp_rc_defs', Ds), nb_getval('$cpp_rc_ierrs', Is),
    (   member(d(L, K0), Ds), memberchk(r(K0, E0, _, _), Is), E0 == E -> true ; K1 is K + 50000, nb_setval('$cpp_rc_ierrs', [r(K1, E, Nt, [])|Is]), nb_setval('$cpp_rc_defs', [d(L, K1)|Ds]) ).
%% ... the error W at the line L is one of those, no instance's (1.6.214): the first instance of the unit left it before the walk that says it, and `template <class T> int f(T) { int x = nullptr; return x; }'
%% had `in instantiation of function template specialization 'f<int>' requested here'
cpp_rc_def_said(W, L) :- nb_current('$cpp_rc_defs', Ds), member(d(L0, K), Ds), nb_current('$cpp_rc_ierrs', Is), member(r(K, error(not_lowered(W0), Wh), _, _), Is), W0 =@= W, ( Wh = where(_, line(L1)) -> true ; L1 = L0 ), L1 =:= L, !.
%% ... a static data member's whose definition depends on no parameter, once at its place (cpp_static_said/3)
cpp_rc_def_say(L, error(W, _)) :- nb_setval('$cpp_line', L), ( ccl_line_plain(L, H, L1) -> nb_setval('$ir_fail_file', H) ; L1 = L ), ir_rc_pend(error(W, where(file, line(L1))), file), nb_setval('$ir_fail_file', none).
cpp_rc_converts(error(not_lowered(W), _)) :- compound(W), ( arg(1, W, returning) ; functor(W, F, _), sub_atom(F, _, _, _, conver) ), !.
cpp_rc_defs_in(Us, Us) :- nb_getval('$cpp_rc_defs', []), !.
cpp_rc_defs_in([unit(Is)|Us], [unit(Js)|Us]) :- nb_getval('$cpp_rc_defs', Ds0), reverse(Ds0, Ds1), cpp_rc_defs_sorted(Ds1, Ds), cpp_rc_defs_put(Ds, Is, Js).
cpp_rc_defs_put([], Is, Is).
cpp_rc_defs_put([L-K|Ds], Is, Js) :- F is L >> 26, ( append(A, [I|B], Is), cpp_rc_line(I, L1), L1 >> 26 =:= F, L1 > L -> append(A, ['$refused'(L, K), I|B], Is1) ; append(A, [I, I2|B], Is), cpp_rc_line(I, L1), cpp_rc_line(I2, L2), L1 >> 26 =:= F, L2 >> 26 =:= F, L2 < L1, L1 =:= L -> append(A, [I, '$refused'(L, K), I2|B], Is1) ; append(Is, ['$refused'(L, K)], Is1) ), cpp_rc_defs_put(Ds, Is1, Js).   % ... on the file's last line, before the instances' items (1.6.214)
cpp_rc_defs_sorted(Ds, Ls) :- findall(L-K, member(d(L, K), Ds), Ls0), keysort(Ls0, Ls).
cpp_rc_inst_own(own) :- nb_getval('$cpp_in_lib', no).
cpp_rc_inst_own(closure) :- nb_getval('$cpp_in_lib', no).   % a lambda's body, whose first error ended it with the statement that it stands in
cpp_rc_inst_own(lib(no)) :- nb_getval('$cpp_in_lib', no).
cpp_rc_inst_own(F) :- atom(F), F \== own, F \== closure, nb_getval('$cpp_in_lib', no), cpp_lib_origin(F, no).
cpp_rc_kept(K, E, Nt, Ns) :- nb_getval('$cpp_rc_errs', Es), ( memberchk(r(K, E, Nt, Ns), Es) -> true ; nb_current('$cpp_rc_ierrs', Is), memberchk(r(K, E, Nt, Ns), Is) ).
cpp_rc_err(E0, Ns, K) :- cpp_deep_err(E0, E1), E1 \== E0, !, nb_setval('$ir_fail_note', none), cpp_rc_err(E1, Ns, K).
cpp_rc_err(E, Ns, K) :- ( E = error(Fl, here(_, _)), compound(Fl), functor(Fl, static_assert_failed, _) -> cpp_reset('$cpp_assert_failed'/2) ; E = error(static_assert_unfolded, here(_, _)) -> cpp_reset('$cpp_assert_failed'/2) ; E == silent -> cpp_reset('$cpp_assert_failed'/2) ; true ),   % ... an assertion's, which the unit kept for its end (cpp_kept_assert_failure/0): the function's later ones were not said; and one over a name that is refused already, which the whole unit was walked again for, with no end where a long sum of calls followed (1.6.300)
    cpp_rc_note_fits(E), ( nb_current('$ir_fail_note', Nt) -> true ; Nt = none ), nb_setval('$ir_fail_note', none), nb_getval('$cpp_rc_errs', Es), length(Es, K0), ( nb_current('$cpp_rc_base', KB) -> true ; KB = 0 ), K is KB + K0, nb_setval('$cpp_rc_errs', [r(K, E, Nt, Ns)|Es]), ( nb_current('$cpp_rc_convs', Cv0), memberchk(K-_, Cv0) -> findall(K1-C, ( member(K1-C, Cv0), K1 \== K ), Cv), nb_setval('$cpp_rc_convs', Cv) ; true ),
    ( nb_current('$cpp_line', L) -> true ; L = 0 ), cpp_rc_warns(Ws0), findall(W, ( member(w(W, _, L1), Ws0), L1 == L ), Ws), ( E = error(X, _) -> Ss1 = [s(X, L, Ws)] ; Ss1 = [] ), nb_getval('$cpp_rc_said', Ss), append(Ss1, Ss, Ss2), nb_setval('$cpp_rc_said', Ss2).   % ... with the desugaring's words that its line has said before it (dr_err_first/3)
%% ... the notes of an instance's faults are no other error's (1.6.214)
cpp_rc_note_fits(E) :- ( nb_current('$ir_fail_note', insts(_, _, W)), nonvar(E), \+ ( E = error(not_lowered(W1), _), ( W1 = W ; W1 = typedef(_) ) ), \+ E = several(_) -> nb_setval('$ir_fail_note', none) ; true ).
cpp_rc_mentions(S, Ps) :- Ps \== [], ck_sub_term(X, S), compound(X), cpp_rc_use_of(X, N), atom(N), memberchk(N, Ps), !.
%% ... or a member whose own declaration has a type that nothing declares (1.6.214): `struct S { x9 *m; int f() { return m; } };'
cpp_rc_mentions(S, _) :- nb_current('$cpp_rc_badmem', Bs), Bs \== [], ck_sub_term(X, S), compound(X), ( X = id(N), nb_current('$cpp_class_ctx', C) ; ( X = member(O, N) ; X = arrow(O, N) ), atom(N), memberchk(_-N, Bs), catch(( ccl_type_of(O, T0), ccl_unref(T0, T1), ( X = arrow(_, _) -> ccl_resolve_type(T1, ptr(_, T)) ; T = T1 ), ( cpp_class_of_type(T, C) -> true ; ccl_resolve_type(T, base(_, [R])), ( R = struct(C, _) ; R = union(C, _) ) ) ), _, fail) ), memberchk(C-N, Bs), !.   % (a plain struct's too, 1.6.214)
%% ... or a name that the read said undeclared on the statement's lines (1.6.214): `return t;' over `enum class E { t };' was `cannot initialize return object ...' beside it,
%% since the name has the enumerator's type
cpp_rc_mentions(S, _) :- nb_current('$ccl_soft', Es), Es \== [], nb_current('$cpp_line', L), integer(L), member(error(refusal(M, here(_, L1)), _), Es), integer(L1), L1 >= L, atom_concat('use of undeclared identifier \'', M1, M), atom_concat(N, '\'', M1),
    ck_sub_term(X, S), ( X == id(N) -> true ; compound(X), X = scoped([N0|_], _), N0 == N ), \+ cpp_local(N), cpp_rc_reaches(L, L1, S), !.
%% ... the statement that begins at line L reaches line L1: no line before L1 ends a statement (1.6.299). A later function's undeclared use silenced each fault of a statement before it that named another thing of the name, a member
cpp_rc_reaches(L, L, _) :- !.
cpp_rc_reaches(_, _, S) :- ck_sub_term(X, S), compound(X), functor(X, lambda, _), !.
cpp_rc_reaches(L, L1, _) :- nb_current('$ccl_src_file', F), catch(dr_file_lines(F, Ss), _, fail), \+ ( between(L, L1, K), K < L1, nth1(K, Ss, T), string_codes(T, Cs), reverse(Cs, Rs), cpp_rc_ends_stmt(Rs) ).
cpp_rc_ends_stmt([C|Cs]) :- ( memberchk(C, [32, 9, 13]) -> cpp_rc_ends_stmt(Cs) ; memberchk(C, [59, 123, 125]) ).   % a `;', a `{' or a `}', past the white space
%% ... a use of a name, and no name that the text declares or that a scope qualifies (1.6.214)
cpp_rc_use_of(id(N), N).
cpp_rc_use_of(typedef(N), N).
cpp_rc_use_of(tmpl(N, _), N).
cpp_rc_use_of(member(_, N), N).
cpp_rc_use_of(arrow(_, N), N).
%% a function's body, the item's own under the recovery and no other
cpp_rc_body(Ctx, B, B1) :- ( nb_current('$cpp_rec', R) -> true ; R = no ), ( R == item -> R1 = yes ; R1 = no ),
    ( R == no -> cpp_stmt(Ctx, B, B1) ; nb_setval('$cpp_rec', R1), ( catch(cpp_stmt(Ctx, B, B1), E, ( nb_setval('$cpp_rec', R), throw(E) )) -> nb_setval('$cpp_rec', R) ; nb_setval('$cpp_rec', R), fail ) ).
%% ... a constructor's initializer of a member, whose refusal is a statement of the body (1.6.214): the class stands, and what other constructors, its
%% methods and the functions after it have is said too
cpp_rc_member_init(M, Inits, L, G, Pre, Pre1) :- ( nb_current('$cpp_rec', item) -> catch(G, E, true) ; call(G) ), ( var(E) -> true ; ir_rc_through(E) -> throw(E) ; ( M = member(_, N, _), memberchk(init(N, As), Inits) -> X = ctor(As) ; X = none ), ( X == none, nb_current('$cpp_rc_parts', p) -> Pre = Pre1 ; cpp_rc_refused(L, X, E, [], S), Pre = [S|Pre1] ) ).
%% ... the constructor's parts that no initializer names (cpp_ctor_parts_check/4), an error where none of its own initializers has one, as clang's
%% SetCtorInitializers: asked after them, by a statement that ends them
cpp_rc_parts(L, C, B, Inits, End) :- nb_current('$cpp_rec', item), !, nb_setval('$ir_fail_note', none), catch(cpp_ctor_parts_check(L, C, B, Inits), E, true),
    ( var(E) -> nb_setval('$cpp_rc_parts', none), End = [] ; ir_rc_through(E) -> throw(E) ; nb_setval('$cpp_rc_parts', p), ( nb_current('$ir_fail_note', Nt) -> true ; Nt = none ), nb_getval('$cpp_rc_errs', Es), findall(A, ( member(init(_, As), Inits), member(A, As) ), Xs), ( cpp_nv_body(C) -> End = [] ; End = [expr(L, '$rc_parts'(E, Nt, Es, Xs))] ) ).   % (once, for the complete object, 1.6.219)
cpp_rc_parts(L, C, B, Inits, []) :- cpp_ctor_parts_check(L, C, B, Inits).
%% ... a class's member function whose refusal no statement of its body holds (1.6.214): it is its declaration, and the class's others are walked
cpp_rc_member_fn(M, C, B, Ds, Fs) :- nb_getval('$ccl_scope', Sc), length(Sc, D), nb_getval('$cpp_rc_errs', Es0), nb_setval('$cpp_rc_mfn', yes), ( catch(cpp_member_fns([M], C, B, Ds, Fs0), E, true) -> true ; E = none ), nb_setval('$cpp_rc_mfn', no),
    ( var(E) -> Fs = Fs0 ; E == none -> fail ; ir_rc_through(E) -> throw(E) ; ir_rc_scope_to(D), nb_setval('$cpp_rec', item), nb_setval('$cpp_rc_errs', Es0), arg(1, M, L), cpp_rc_refused(L, M, E, [], expr(_, '$refused'(K))), cpp_rc_undefined(M, M1),
        nb_setval('$cpp_rc_mfn', yes), ( catch(cpp_member_fns([M1], C, B, Ds, Fs1), _, fail) -> true ; Fs1 = [] ), nb_setval('$cpp_rc_mfn', no), Fs = ['$refused'(L, K)|Fs1] ).
cpp_rc_undefined(method(L, Qs, R, N, Ps, V, _), method(L, Qs, R, N, Ps, V, none)) :- !.
cpp_rc_undefined(ctor(L, Qs, Ps, _, _), ctor(L, Qs, Ps, [], none)) :- !.
cpp_rc_undefined(_, none(0)).
%% ... and a walk whose refusal another asks
cpp_rc_off(G) :- ( nb_current('$cpp_rec', R) -> true ; R = no ), nb_setval('$cpp_rec', no), ( catch(G, E, ( nb_setval('$cpp_rec', R), throw(E) )) -> nb_setval('$cpp_rec', R) ; nb_setval('$cpp_rec', R), fail ).
%% a statement or a list of them under the recovery: the first clause of cpp_stmt/3 and of cpp_stmts/3 asks it, and the walk
%% that it starts passes that clause once (`one')
cpp_rc_walks :- nb_current('$cpp_rec', R), ( R == yes -> true ; R == one, nb_setval('$cpp_rec', yes), fail ).
cpp_rc_stmt(Ctx, S, Out) :- ( functor(S, F, _), memberchk(F, [expr, return, declaration, bindings, typedef, declare, igoto]) -> R = no ; R = one ), cpp_rc_walk(R, cpp_stmt(Ctx, S, Out0), E), ( var(E) -> Out = Out0 ; nb_setval('$cpp_rc_ctx', Ctx), cpp_rc_redo(S, Ctx, E, Js), ( Js = [J] -> Out = J ; Out = '$splice'(Js) ) ).
cpp_rc_stmts(Ctx, [expr(L, '$rc_parts'(E, Nt, Es0, Xs))|Ss], Out) :- !, ( nb_getval('$cpp_rc_errs', Es0), cpp_rc_free_names(Xs, Ns, []), \+ ( member(N, Ns), \+ cpp_rc_known(N) ) -> nb_setval('$ir_fail_note', Nt), cpp_rc_refused(L, none, E, [], S), Out = [S|Out1] ; Out = Out1 ), cpp_stmts(Ctx, Ss, Out1).
cpp_rc_stmts(Ctx, [S|Ss], Out) :- cpp_rc_auto_poison(S), cpp_rc_walk(one, cpp_stmts(Ctx, [S|Ss], Out0), E), ( var(E) -> Out = Out0 ; nb_setval('$cpp_rc_ctx', Ctx), cpp_rc_redo(S, Ctx, E, Js), cpp_stmts(Ctx, Ss, Out1), append(Js, Out1, Out) ).
%% ... `auto y = f(x)' over an x that is no declaration deduces nothing
cpp_rc_auto_poison(S) :- nb_getval('$cpp_poison', Ps), ( Ps \== [], S = declaration(_, _, _, Vs), is_list(Vs) -> findall(N, ( member(var(N, T, I), Vs), atom(N), ck_sub_term(A, T), A == auto, cpp_rc_mentions(I, Ps) ), Ns), cpp_rc_poison(Ns) ; true ).
cpp_rc_walk(R, G, E) :- ( nb_current('$cpp_rc_loose', Lo) -> true ; Lo = no ), nb_setval('$cpp_rc_loose', yes), ( catch(cpp_rc_walk_(R, G, E), X, ( nb_setval('$cpp_rc_loose', Lo), throw(X) )) -> nb_setval('$cpp_rc_loose', Lo) ; nb_setval('$cpp_rc_loose', Lo), fail ).
%% a body whose first return's value has no type, `auto l = [=] { return nosuch; };' (1.6.214): under the recovery its result is an int, so that the body
%% is walked and says its own errors, and the refusal is the unit's where it has none; it was `not lowered yet: lambda_result_type'
cpp_rc_no_result(Why, Ps, Body, Ret) :- ( ( nb_current('$cpp_rc_loose', yes) -> true ; nb_current('$cpp_rec', item), \+ nb_current('$cpp_uneval', yes) ), cpp_rc_on
    -> cpp_rc_undecls(none, Ps, Body, Ns), ( Ns == [] -> cpp_ret_fault(Why) ; true ), ( nb_current('$cpp_line', L) -> true ; L = 0 ), ir_rc_keep_first(error(not_lowered(lambda_result_type), where(file, line(L)))), cpp_rc_lost_result(Body, Ns, Ret)
    ;  cpp_ret_fault(Why), cpp_refuse(0, lambda_result_type) ).   % (a return's own fault is thrown where a name of the body that nothing declares is not what took the result)
%% ... AND A MEMBER FUNCTION'S, deduced as its class is registered (1.6.214): where the body names what nothing declares the function is walked still, and `struct S { auto m() { return zz; }
%% };' has the name's word; it was `not lowered yet: auto_result(S)' at no line, and the unit's other errors were lost
cpp_rc_no_method_result(C, Ps, Body, Ret) :- ( cpp_rc_on, \+ nb_current('$cpp_uneval', yes), \+ catch('$cpp_friends_pending'(C), _, fail), cpp_rc_undecls(C, Ps, Body, Ns), Ns \== [] -> ir_rc_keep_first(error(not_lowered(auto_result(C)), where(file, line(0)))), cpp_rc_lost_result(Body, Ns, Ret) ; cpp_refuse(0, auto_result(C)) ).
%% ... the names of the body that nothing declares
cpp_rc_undecls(C, Ps, Body, Ns) :- findall(N, ( ck_sub_term(X, Body), compound(X), X = id(N), atom(N) ), Ns0), sort(Ns0, Ns1), findall(N1, ( member(N1, Ns1), \+ cpp_rc_known(N1), \+ catch('$cpp_acc'(C, N1, _), _, fail), \+ catch(cpp_has_member(C, N1), _, fail),
    \+ ( ck_sub_term(D, b(Ps, Body)), compound(D), ( D = var(N1, _, _) ; D = param(_, N1) ; D = param(_, N1, _) ; D = cap(_, N1, _) ; D = enumerator(N1, _) ; D =.. [F|As], sub_atom(F, _, _, _, bind), member(A, As), is_list(A), memberchk(N1, A) ) ) ), Ns).
%% ... AND WHERE EACH RETURN'S VALUE IS LOST BY SUCH A NAME THE RESULT IS void, as clang has it: `auto f() { return zz; } int g() { return f(); }' says `cannot initialize return object of
%% type 'int' with an rvalue of type 'void'' too; a call keeps its form, the name its callee or in an argument, and nothing is said of the use
cpp_rc_lost_result(Body, Ns, base([noresult], [T])) :- cpp_rc_returns(Body, Es, []), ( Es \== [], \+ ( member(E, Es), \+ cpp_rc_lost(E, Ns) ) -> T = void ; T = int ).
cpp_rc_returns(T, Es, Es) :- ( \+ compound(T) ; T = str(_) ; T = lambda(_, _, _, _) ; T = declare(_, _) ), !.
cpp_rc_returns(return(_, E), [E|Es], Es) :- !.
cpp_rc_returns(T, Es0, Es) :- T =.. [_|As], cpp_rc_returns_l(As, Es0, Es).
cpp_rc_returns_l([], Es, Es).
cpp_rc_returns_l([A|As], Es0, Es) :- cpp_rc_returns(A, Es0, Es1), cpp_rc_returns_l(As, Es1, Es).
cpp_rc_lost(id(N), Ns) :- !, memberchk(N, Ns).
cpp_rc_lost(call(F, _), Ns) :- !, F \= id(_), cpp_rc_lost(F, Ns).
cpp_rc_lost(E, Ns) :- compound(E), \+ E = str(_), \+ E = lambda(_, _, _, _), E =.. [_|As], member(A, As), cpp_rc_lost(A, Ns), !.
cpp_rc_walk_(R, G, E) :- nb_setval('$cpp_deep_hit', no), nb_getval('$ccl_scope', Sc), length(Sc, D), nb_getval('$cpp_rc_errs', Es0), nb_getval('$cpp_poison', Ps0), cpp_rc_warns(Ws), nb_setval('$cpp_rec', R),
    ( catch(G, E, true) -> true ; E = error(not_lowered(statement), where(none, line(0))) ), nb_setval('$cpp_rec', yes),
    ( var(E) -> true ; ir_rc_through(E) -> throw(E) ; ( R == one -> nb_setval('$cpp_warns', Ws) ; true ), nb_setval('$cpp_rc_errs', Es0), nb_setval('$cpp_poison', Ps0), ir_rc_scope_to(D) ).
%% an object whose initializer was refused, which no return of it moves (1.6.219; clang's getNamedReturnInfo, an invalid declaration)
cpp_rc_plain_obj(id(N)) :- atom(N), nb_current('$cpp_rc_plains', Ps), Ps \== [], ( nb_current('$cpp_cur_fn', Fn) -> true ; Fn = none ), memberchk(N-Fn, Ps).
cpp_rc_plain_note(N) :- ( nb_current('$cpp_cur_fn', Fn) -> true ; Fn = none ), nb_getval('$cpp_rc_plains', Ps), nb_setval('$cpp_rc_plains', [N-Fn|Ps]).
%% the statements that stand for a refused one
cpp_rc_redo(declaration(L, _, _, _), _, E, [S]) :- E = error(not_lowered(fault(['use of variable template '''|_])), _), !, cpp_rc_refused(L, none, E, [], S).   % nor does `Small auto x = 1;' of a Small that is no concept (1.6.219)
cpp_rc_redo(declaration(L, none, _, [var(_, T, _)|_]), _, E, [S]) :- E = error(not_lowered(faults(_)), _), cpp_tid_form(T, _), !, cpp_rc_refused(L, none, E, [], S).   % `std::vector<int> v;' read as an expression declares no v (1.6.214)
cpp_rc_redo(declaration(L, Sto, _, [var(N, T, ctor(As))]), _, error(not_lowered(vexing(L2, Fs)), W), [S]) :- !, Fs = [L3-_|_], ( memberchk(Sto, [static, thread_local]) -> append(Fs, [L-fault(['function declared in block scope cannot have ''', Sto, ''' storage class'])], Fs1) ; Fs1 = Fs ),
    cpp_rc_refused(L, none, error(not_lowered(faults(Fs1)), W), [N], S),   % (cpp_vexing_names/3)
    ( Sto == none, catch(ccl_resolve_type(T, R), _, fail), \+ ( R = base(_, [void]) ; R = ref(_, _) ; R = rref(_, _) ; As = [_, _|_], catch(cpp_braced_scalar_type(T), _, fail) ) -> cpp_at_line(L2, cpp_warn(say('parentheses were disambiguated as a function declaration', ' [-Wvexing-parse]', [n(L3, 'add a pair of parentheses to declare a variable')]))) ; true ).
cpp_rc_redo(declaration(L, Sto, B, [V, V1|Vs]), Ctx, E, Js) :- !, ( nb_current('$ir_fail_note', Nt) -> true ; Nt = none ), nb_getval('$cpp_rc_errs', Es0), cpp_stmts(Ctx, [declaration(L, Sto, B, [V])], JsV), nb_getval('$cpp_rc_errs', EsV),
    (   EsV \== Es0, EsV = [r(_, EV, _, _)|_], EV = error(not_lowered(unknown_type(_)), _), cpp_rc_no_type(B, EV)
    ->  ( member(var(_, _, I), [V1|Vs]), I \== none -> cpp_rc_refused(L, none, error(not_lowered(fault(['expected '';'' at end of declaration'])), where(file, line(L))), [], R), append(JsV, [R], Js) ; Js = JsV )   % a type that nothing declares gives the first name alone (1.6.214; clang's ParseDeclGroup): `x9 w, v;' leaves v undeclared, and `x9 w, v = 1;' ends at v
    ;   findall(declaration(L, Sto, B, [X]), member(X, [V1|Vs]), Ds), cpp_stmts(Ctx, Ds, Js1), append(JsV, Js1, Js0), nb_getval('$cpp_rc_errs', Es1),
        ( Es1 == Es0, E \== none -> nb_setval('$ir_fail_note', Nt), cpp_rc_refused(L, none, E, [], R), Js = [R|Js0] ; Js = Js0 ) ).   % (an error of the declaration whole, 1.6.209)
cpp_rc_redo(declaration(L, _, B, [var(N, T, I)]), Ctx, E, Js) :- !, ( I \== none, atom(N), \+ ( nb_current('$ccl_auto_names', AL), memberchk(N-L-_, AL) ), cpp_rc_unconst(T, T1),   % an `auto' of a refused initializer has no type, the reader's guess is none (1.6.214)
    cpp_rc_bare_ref(N, T1), nb_setval('$cpp_rec', no), ( cpp_rc_unfolded(E), T1 = base(_, _), catch(cpp_stmts(Ctx, [declaration(L, none, B, [var(N, T1, I)])], Ds0), _, fail) -> true ; catch(cpp_stmts(Ctx, [declaration(L, none, B, [var(N, T1, none)])], Ds0), _, fail) ) -> cpp_rc_plain_note(N), Ds = Ds0, Ns = [] ; atom(N), cpp_rc_plain_decl(L, E, N, T, D) -> Ds = [D], Ns = [] ; Ds = [], Ns = [N] ), nb_setval('$cpp_rec', yes),
    exclude(cpp_rc_in_scope(E), Ns, Ns1), cpp_rc_refused(L, var(N, T, I), E, Ns1, S), ( S = expr(_, '$refused'(Ko)), Ns1 == [N], \+ T = fn(_, _, _) -> nb_getval('$cpp_rc_objs', Os), nb_setval('$cpp_rc_objs', [Ko-N|Os]) ; true ), ( ( cpp_rc_unfolded(E) ; ck_sub_term(Y, I), Y == id(N) ) -> append(Ds, [S], Js) ; Js = [S|Ds] ).   % its own name is in scope in its initializer (1.6.270; [basic.scope.pdecl]/1): `int a = g(p) + a[1];' was `use of undeclared identifier 'a''
cpp_rc_redo(bindings(L, Q, Ns, X), _, E, [S]) :- !, cpp_rc_refused(L, bindings(L, Q, Ns, X), E, Ns, S).
cpp_rc_redo(for_each(L, V, R0, S), Ctx, E, Js) :- !, ( V = var(N, _, _) -> Ns = [N] ; V = bindings(_, Ns0), is_list(Ns0) -> Ns = Ns0 ; Ns = [] ), cpp_rc_refused(L, R0, E, Ns, J), cpp_stmts(Ctx, [for(L, none, none, none, S)], Js1), Js = [block([J|Js1])].
%% ... a name of its declaration that its body's block declares again (1.6.214): the loop stands without that second declaration, and its name ends with it -- the `i' of a
%% `return i;' after it, in the next functions too, was no error
cpp_rc_redo(for(L, I, C, St, block(Is)), Ctx, E, [J|Js1]) :- E = error(not_lowered(redef(N)), _), I = decl(_, Vs), memberchk(var(N, _, _), Vs), !, cpp_rc_refused(L, none, E, [], J),
    findall(D, ( member(D0, Is), ( D0 = declaration(Ln, Sto, B, Ws), Sto \== extern, memberchk(var(N, _, _), Ws) -> findall(W, ( member(W, Ws), \+ W = var(N, _, _) ), Ws1), Ws1 = [_|_], D = declaration(Ln, Sto, B, Ws1) ; D = D0 ) ), Is1), cpp_stmts(Ctx, [for(L, I, C, St, block(Is1))], Js1).
cpp_rc_redo(for(L, I, C, St, S), Ctx, E, Js) :- ( I \== none ; C \== none ; St \== none ), !, ( I = decl(_, Vs) -> findall(N, member(var(N, _, _), Vs), Ns) ; Ns = [] ), cpp_rc_refused(L, x(I, C, St), E, Ns, J), cpp_stmts(Ctx, [for(L, none, none, none, S)], Js1), Js = [block([J|Js1])].
cpp_rc_redo(expr(L, X), _, E, [R]) :- cpp_rc_decl_like(X, E, E1), !, cpp_rc_refused(L, none, E1, [], R).   % `n::zz(ar);' of a name that n has not is a declaration of `ar' to clang ([stmt.ambig]; 1.6.257), its word a type's
cpp_rc_redo(return(L), _, E, [R, expr(L, call(id('__builtin_unreachable'), []))]) :- !, cpp_rc_refused(L, none, E, [], R).   % (no path of the body goes past it, 1.6.214)
cpp_rc_redo(return(L, X), _, E, [return(L, R)]) :- !, cpp_rc_refused(L, X, E, [], expr(_, R)).
cpp_rc_redo(if(L, C, T, F), Ctx, E, Js) :- C \= '$refused'(_), !, cpp_rc_refused(L, C, E, [], expr(_, R)), cpp_rc_again(Ctx, if(L, R, T, F), Js).
cpp_rc_redo(while(L, C, S), Ctx, E, Js) :- C \= '$refused'(_), !, cpp_rc_refused(L, C, E, [], expr(_, R)), cpp_rc_again(Ctx, while(L, R, S), Js).
cpp_rc_redo(do(L, S, C), Ctx, E, Js) :- C \= '$refused'(_), !, cpp_rc_refused(L, C, E, [], expr(_, R)), cpp_rc_again(Ctx, do(L, S, R), Js).
cpp_rc_redo(switch(L, C, S), Ctx, E, Js) :- C \= '$refused'(_), !, cpp_rc_refused(L, C, E, [], expr(_, R)), cpp_rc_again(Ctx, switch(L, R, S), Js).
cpp_rc_redo(try(L, B, Cs), Ctx, E, Js) :- E = error(not_lowered(try_requires_exceptions), _), !,   % a try under -fno-exceptions (1.6.214): its body and its handlers are walked first, as clang++'s Sema acts on the statement at its end
    findall(S, ( S = B ; member(C, Cs), cpp_rc_handler(L, C, S) ), Ss), cpp_stmts(Ctx, Ss, Js1), cpp_rc_refused(L, none, E, [], R), append(Js1, [R], Js2), Js = [block(Js2)].
%% ... A NARROWED CASE KEEPS ITS LABEL (1.6.214): the error, then the case of the value that the type gives it, its body walked; the word of a signed value
%% of the type's own width comes with it, `implicit conversion from 'long' to 'int' changes value from 3000000000 to -1294967296'
cpp_rc_redo(case(L, E0, S), Ctx, E, [C]) :- E = error(not_lowered(W), _), ( W = case_narrow(_, _) ; W = both(case_narrow(_, _), _) ), nb_current('$cpp_switch_pt', sp(_, PT)), !,
    ( E0 = gnu_range(A, B) -> E1 = gnu_range(cast(PT, A), cast(PT, B)), Xs = [A, B] ; E1 = cast(PT, E0), Xs = [E0] ), forall(member(X, Xs), cpp_rc_case_conv(Ctx, L, X, PT)),
    cpp_rc_refused(L, none, E, [], R), cpp_stmt(Ctx, case(L, E1, S), C0), cpp_rc_in_case(C0, R, C).
cpp_rc_redo(case(_, _, _), _, _, _) :- nb_current('$cpp_switch_pt', sp(L, _)), ( nb_current('$cpp_rc_cases', Ls) -> true ; Ls = [] ), nb_setval('$cpp_rc_cases', [L|Ls]), fail.   % a case whose label is refused: clang says no word of a constant condition that no case matches then (ir_switch_warns_/4)
cpp_rc_redo(declare(L, base(Q, [C])), _, E, [R, declare(L, base(Q, [C1]))]) :- E = error(not_lowered(W), _), ( W = with_notes(enumerator_not_constant(_), _) ; W = enumerator_not_constant(_) ), C =.. [F, N, Es], memberchk(F, [enum, enum_class]), !,   % a block's enumeration of which a value is no constant is declared all the same (1.6.214): `u' after it was undeclared
    cpp_rc_refused(L, none, E, [], R), findall(X, ( member(X0, Es), ( X0 = enumerator(A, V), compound(V), \+ V = int(_) -> X = enumerator(A, none) ; X = X0 ) ), Es1), C1 =.. [F, N, Es1].
cpp_rc_redo(S, _, E, [R]) :- ( S =.. [_, L|_], integer(L) -> true ; L = 0 ), findall(N, ( ( S = typedef(_, Vs), member(var(N, _, _), Vs) ; S = declare(_, base(_, [C])), compound(C), ( C =.. [_, _, N, _, _] ; C =.. [_, N, _] ) ), atom(N) ), Ns), cpp_rc_refused(L, S, E, Ns, R).
%% ... a call by a path of one declarator, with what a declaration may have after it
cpp_rc_decl_like(X, error(not_lowered(W), P), error(not_lowered(W1), P)) :- ( W = no_member_in(F, ns(T)) -> W1 = no_type_in_ns(F, T) ; W = fault(['no member named \'', F|Ws]), W1 = fault(['no type named \'', F|Ws]) ), atom(F), cpp_rc_declr(X, F), !.
%% ... and of `&name', a reference with no initializer (1.6.278)
cpp_rc_decl_like(call(Y, [addr(id(N))]), error(not_lowered(W), P), error(not_lowered(faults([L-W1, L-fault(['declaration of reference variable \'', N, '\' requires an initializer'])])), P)) :- nonvar(Y), Y = scoped(_, F0), atom(N), P = where(_, line(L)),
    ( W = no_member_in(F, ns(T)) -> W1 = no_type_in_ns(F, T) ; W = fault(['no member named \'', F|Ws]), W1 = fault(['no type named \'', F|Ws]) ), F0 == F, !.
cpp_rc_declr(call(Y, As), F) :- nonvar(Y), ( Y = scoped(_, F0) -> F0 == F, As = [A], cpp_rc_declr_of(A) ; cpp_rc_declr(Y, F) ).
cpp_rc_declr(assign('=', Y, _), F) :- nonvar(Y), cpp_rc_declr(Y, F).
cpp_rc_declr(comma(Y, _), F) :- nonvar(Y), cpp_rc_declr(Y, F).
cpp_rc_declr_of(A) :- nonvar(A), ( A = id(_) ; A = deref(B), cpp_rc_declr_of(B) ; A = index(B, _), cpp_rc_declr_of(B) ), !.
cpp_rc_case_conv(Ctx, L, X, PT) :- ( catch(( cpp_unevaluated(cpp_expr(Ctx, X, X1)), ccl_type_of(X1, ET), ir_const_conv_word(X1, ET, PT, W) ), _, fail), W = const_conv(_, _, _, _, now) -> cpp_at_line(L, cpp_warn(W)) ; true ).
cpp_rc_in_case(case(L, E, S), R, case(L, E, S1)) :- !, cpp_rc_in_case(S, R, S1).
cpp_rc_in_case(default(L, S), R, default(L, S1)) :- !, cpp_rc_in_case(S, R, S1).
cpp_rc_in_case(label(L, N, S), R, label(L, N, S1)) :- !, cpp_rc_in_case(S, R, S1).
cpp_rc_in_case(S, R, '$splice'([R, S])).
cpp_rc_no_type(base(_, Ss), error(not_lowered(unknown_type(N)), _)) :- memberchk(typedef(N), Ss).
%% ... a declaration of no type whose name its scope has already declares nothing (1.6.214): a function's parameter in its outermost block, `int g(int i) { x9 * i; f(i, 2); }'
cpp_rc_in_scope(error(not_lowered(unknown_type(_)), _), N) :- nb_getval('$ccl_scope', [F|Fs]), ( ccl_fr_in(F, N, _) -> true ; Fs = [F1], ccl_fr_in(F1, N, _) ), !.
%% ... a constexpr object whose initializer is no constant has it still, whose words clang++ says (1.6.214): `constexpr int d = 1 / 0;'
cpp_rc_unfolded(error(not_lowered(W), _)) :- ( W = with_notes(constexpr_not_constant(_), _) ; W = constexpr_not_constant(_) ), !.
%% ... a reference whose initializer is refused is declared with none, which the lowering then says nothing of (1.6.214)
cpp_rc_bare_ref(N, T) :- ( ( T = ref(_, _) ; T = rref(_, _) ; T = base(_, [decltype(_)]), catch(cpp_type(T, T1), _, fail), ( T1 = ref(_, _) ; T1 = rref(_, _) ) ) -> nb_getval('$cpp_rc_bares', Ns), nb_setval('$cpp_rc_bares', [N|Ns]) ; true ).
%% ... an object of a class that no constructor makes is one of its class still, whose members the later statements name
%% ... AN OBJECT THAT NOTHING INITIALIZES, a const one, a reference with no initializer, one of a class with no default constructor or a deleted one, IS OF ITS TYPE STILL (1.6.214): clang asks its
%% uses, and each was silent
cpp_rc_plain_decl(L, E, N, T, declaration(L, none, base([], [int]), [var(N, T3, none)])) :- cpp_rc_uninit(E), cpp_rc_object_type(T, T1), !, ccl_declare(N, T1), cpp_rc_unconst(T1, T3).
cpp_rc_plain_decl(L, error(not_lowered(W), _), N, T, declaration(L, none, base([], [int]), [var(N, T1, none)])) :- functor(W, F, _), F \== undeclared_use, \+ sub_atom(F, _, _, _, incomplete), \+ sub_atom(F, _, _, _, abstract), \+ sub_atom(F, _, _, _, unknown),
    cpp_rc_unconst(T, T0), catch(cpp_type(T0, T1), _, fail), ( cpp_class_of_type(T1, _) -> true ; catch(( cpp_plain_tag(T1, Tg), ccl_tag(Tg, Tm), is_list(Tm) ), _, fail) ), ccl_declare(N, T1), cpp_rc_plain_note(N).   % (a plain struct's too, 1.6.219: `A3 o = m; return o;' over a copy that is deleted was silent of the second)
cpp_rc_uninit(error(not_lowered(W0), _)) :- ( W0 = with_notes(W, _) -> true ; W = W0 ), ( W == deleted_use ; compound(W), functor(W, F, _), memberchk(F, [default_const_class, default_const_init, ref_var_no_init, reference_unbound, no_matching_ctor]) ; W = deleted_call(implicit_default, _, _) ; W = access(_, _, ctor(_, _)) ), !.
cpp_rc_object_type(T, T1) :- catch(cpp_type(T, T0), _, fail), ( ( T0 = ref(_, X) ; T0 = rref(_, X) ) -> T1 = X ; T1 = T0 ).
cpp_rc_bare_obj(E, declaration(L, _, _, [var(N, T, none)]), [declaration(L, none, base([], [int]), [var(N, T3, none)])]) :- atom(N), cpp_rc_uninit(E), cpp_rc_object_type(T, T1), !, ccl_gdeclare([N-T1]), ccl_tables_changed, cpp_rc_unconst(T1, T3).
cpp_rc_handler(L, catch(P, S), block([declaration(L, none, T, [var(N, T, none)]), S])) :- ( P = param(T0, N) ; P = param(T0, N, _) ), atom(N), N \== anon, !, cpp_rc_unref(T0, T).
cpp_rc_handler(_, catch(_, S), S).
cpp_rc_unref(T0, T) :- ( T0 = ref(_, T) ; T0 = rref(_, T) ; T = T0 ), !.
cpp_rc_again(Ctx, S, [Out]) :- cpp_stmt(Ctx, S, Out).
%% ... A GENERIC LAMBDA'S BODY THAT NEEDS A `this' THAT IT CAPTURED NOT (1.6.219): clang++ says it at the body, with no instance's note, and at each call that no operator() takes it, its substitution
%% failed (cpp_rc_generic_unmade/3)
cpp_rc_refused(_, _, error(not_lowered(this_not_captured), Wh), Ns, S) :- nb_current('$ir_fail_note', gnotes(Nt)), cpp_fsig_now(fsig(member, C, operator('()'), _, _, _, _, _)), catch('$cpp_mt'(C, operator('()'), _, _), _, fail), !, nb_getval('$cpp_rc_unmade', Fs), findall(n(Ln, Wn), member(n(line(Ln), Wn), Nt), Nt1), W = with_notes(this_not_captured, Nt1), ( Wh = where(_, line(Lb)) -> true ; Lb = 0 ), nb_setval('$cpp_rc_unmade', [u(C, Lb, W)|Fs]), nb_setval('$ir_fail_note', none),
    cpp_rc_refused(none, none, error(not_lowered(W), Wh), Ns, S).
cpp_rc_refused(L, X, E, Ns, expr(L, '$parts'(Ks1))) :- nb_getval('$cpp_poison', Ps), cpp_rc_poison(Ns), ( cpp_rc_split(L, X, E, Ks) -> ( Ns == [] -> Ks1 = Ks ; Ks1 = ['$poison'(Ns)|Ks] ) ; nb_setval('$cpp_poison', Ps), fail ), !.
cpp_rc_refused(L, X, E, Ns, expr(L, '$refused'(K))) :- cpp_rc_note_fits(E), nb_getval('$cpp_poison', Ps), ( cpp_rc_mentions(X, Ps) -> ( cpp_rc_undeclared(error(not_lowered(statement), where(file, line(L))), L, X, several(Es2)), findall(E3, ( member(E3, Es2), E3 = error(not_lowered(undeclared_use(N3)), _), \+ memberchk(N3, Ps) ), Es3), Es3 \== [] -> E1 = several(Es3) ; E = error(not_lowered(unknown_type(Nu)), _), \+ memberchk(Nu, Ps) -> cpp_rc_lined(E, L, E1) ; E1 = silent ) ; E = error(not_lowered(both(WA, WB)), PA) -> cpp_rc_lined(error(not_lowered(WA), PA), L, EA), cpp_rc_lined(error(not_lowered(WB), PA), L, EB), E1 = several([EA, EB]) ; E = error(not_lowered(faults(Xs)), Wh) -> ( Wh = where(Fn, _) -> true ; Fn = file ), findall(error(not_lowered(W1), where(Fn, line(L1))), member(L1-W1, Xs), Es1), E1 = several(Es1) ; cpp_rc_undeclared(E, L, X, E1) -> nb_setval('$ir_fail_note', none) ; cpp_rc_novalues(E, L, X, E1) -> true ; cpp_rc_narrows(E, L, X, E1) -> true ; cpp_rc_lined(E, L, E1), ( cpp_rc_cands(E, L, X) -> true ; true ) ), cpp_rc_err(E1, Ns, K), cpp_rc_convs(K, E, L, X), cpp_rc_def_mark(L, X, K), cpp_rc_poison(Ns).   % (notes that are not found leave the error alone, 1.6.207)
%% THE OTHER ERRORS OF A REFUSED STATEMENT (1.6.214; clang's RecoveryExpr): the desugaring ends a statement at its first error, and `gf(s->zz, p.a)' said the second alone, which the
%% desugaring found, where the first is the lowering's. The statement's expression is asked again from its operands up: an operand that is refused is an error of its own and leaves
%% what stands over it silent; one that is right goes to the lowering, `'$parts'', which asks it for its errors, and the error of an expression over operands that the desugaring took
%% is said where the lowering takes them too, `'$over'' (ir_rc_rx/2). A closure's and a statement expression's are none, whose bodies have said their words
cpp_rc_split(L, X, E0, Ks) :- \+ nb_current('$cpp_rc_splitting', yes), nb_current('$cpp_rc_ctx', Ctx), cpp_rc_root(X, Y), \+ ( ck_sub_term(Z, Y), compound(Z), functor(Z, ZF, _), ( sub_atom(ZF, 0, _, _, lambda) ; memberchk(ZF, [stmt_expr, '$refused', requires]) ) ),
    nb_getval('$cpp_rc_errs', Es0), cpp_rc_warns(Ws), ( nb_current('$ir_fail_note', Nt) -> true ; Nt = none ), ( nb_current('$cpp_temps', Tm) -> true ; Tm = none ), ( nb_current('$cpp_rec', R0) -> true ; R0 = no ), nb_setval('$cpp_rec', no), nb_setval('$cpp_rc_splitting', yes), nb_setval('$cpp_rc_seen', []),
    ( catch(cpp_rc_parts_of(Ctx, L, Y, Ks0, Q), Ex, true) -> true ; Q = ok ), nb_setval('$cpp_rc_splitting', no), nb_setval('$cpp_rec', R0), nb_setval('$cpp_temps', Tm), nb_setval('$cpp_warns', Ws),
    (   var(Ex), Q == bad, ( Ks0 = [_, _|_] ; Ks0 = ['$over'([_|_], _)] ), once(( ck_sub_term(Z1, Ks0), nonvar(Z1), Z1 = '$refused'(_) )) -> Ks = Ks0
    ;   var(Ex), Q == bad, Ks0 \= ['$over'(_, _)|_], cpp_rc_call_word(E0) -> Ks = Ks0, cpp_rc_err(silent, [], _)   % a call whose argument names what nothing declares: the name alone, and no word of the call's (1.6.214; clang++ resolves no call over an invalid argument)
    ;   nb_setval('$cpp_rc_errs', Es0), nb_setval('$ir_fail_note', Nt), ( nonvar(Ex), ir_rc_through(Ex) -> throw(Ex) ; fail ) ).
cpp_rc_call_word(error(not_lowered(W0), _)) :- compound(W0), ( W0 = with_notes(W, _) -> true ; W = W0 ), functor(W, F, _), ( memberchk(F, [no_constructor, arity_mismatch, argument_mismatch]) ; member(P, [no_matching_, too_few_, too_many_]), sub_atom(F, 0, _, _, P) ), !.
cpp_rc_root(X, _) :- \+ compound(X), !, fail.
cpp_rc_root(expr(_, Y), Y) :- !, compound(Y).
cpp_rc_root(return(_, Y), Y) :- !, compound(Y).
cpp_rc_root(var(_, _, I), Y) :- !, compound(I), ( I = ctor(As) -> is_list(As), Y = '$args'(As) ; Y = I ).
cpp_rc_root(ctor(As), '$args'(As)) :- !, is_list(As).
cpp_rc_root(x(I, C, St), '$args'(Ks)) :- !, ( I = decl(_, Vs), is_list(Vs) -> findall(V, ( member(var(_, _, V), Vs), compound(V) ), Is) ; Is = [I] ), findall(K, ( member(K, [C, St]), compound(K) ), Ks0), append(Is, Ks0, Ks).   % a for's parts
cpp_rc_root(X, X) :- cpp_rc_xkids(X, _).
cpp_rc_parts_of(_, _, X, [], ok) :- \+ compound(X), !.
cpp_rc_parts_of(Ctx, L, id(N), ['$over'([], R)], bad) :- atom(N), cpp_rc_name_seen(N), nb_getval('$cpp_poison', Ps), \+ memberchk(N, Ps), catch(( cpp_expr(Ctx, id(N), _) -> fail ; fail ), E0, true), E0 = error(not_lowered(W), _), W \= undeclared_use(_), !, cpp_rc_name_line(E0, id(N), L, E), cpp_rc_refused(L, id(N), E, [], expr(_, R)).   % a member that has no object there
cpp_rc_parts_of(_, _, id(N), Ks, Q) :- atom(N), !, nb_getval('$cpp_poison', Ps), ( memberchk(N, Ps) -> Ks = [], Q = bad ; cpp_rc_known(N) -> Ks = [], Q = ok ; Ks = [id(N)], Q = bad ).
cpp_rc_parts_of(Ctx, L, X, Ks, Q) :- ( X = call(id(Nc), _), atom(Nc) -> cpp_rc_name_seen(Nc) ; true ), ( cpp_rc_xkids(X, Xs) -> true ; Xs = [] ), cpp_rc_parts_all(Xs, Ctx, L, Ks0, Q0),
    (   X = call(F, _), compound(F), F = scoped(_, _), catch(cpp_expr(Ctx, call(F, []), _), Ec, true), nonvar(Ec), Ec = error(not_lowered(We0), _), ( We0 = with_notes(We, _) -> true ; We = We0 ), compound(We), functor(We, Wf, _), memberchk(Wf, [no_member_in, undeclared_use]) -> cpp_rc_refused(L, F, Ec, [], expr(_, Rc)), Ks = ['$over'([], Rc)|Ks0], Q = bad   % a qualified callee that its scope has not, before the arguments (1.6.214); a class or a function that takes no empty list has no word here (1.6.218): `n::g(1, T(4).a)' was `too few arguments' too
    ;   Q0 == bad -> Ks = Ks0, Q = bad
    ;   ( functor(X, '$args', _) ; functor(X, init, _) ) -> Ks = Ks0, Q = ok
    ;   nb_setval('$cpp_temps', []), nb_setval('$ir_fail_note', none), catch(( cpp_expr(Ctx, X, X1) -> true ; X1 = none ), E9, true), ( nonvar(E9) -> cpp_rc_name_line(E9, X, L, E) ; true ),
        (   var(E) -> Q = ok, ( cpp_rc_quiet_part(X1) -> Ks = [] ; Ks = [X1] )
        ;   ir_rc_through(E) -> throw(E)
        ;   Q = bad, cpp_rc_refused(L, X, E, [], expr(_, R)), Ks = ['$over'(Ks0, R)] ) ).
%% ... the line of a member's name that stands alone or is called with no object, its K-th mention in the statement: the tree has the statement's line
cpp_rc_name_seen(N) :- nb_getval('$cpp_rc_seen', Ns), nb_setval('$cpp_rc_seen', [N|Ns]).
cpp_rc_name_line(error(W, where(Fn, line(_))), X, L, error(W, where(Fn, line(L1)))) :- W = not_lowered(W0), ( W0 = fault([H|_]), sub_atom(H, _, _, _, 'non-static') -> true ; W0 = static_member_use(_) -> true ; W0 == nonstatic_no_object ),
    ( X = id(N) -> true ; X = call(id(N), _) ), nb_getval('$cpp_rc_seen', Ns), findall(x, member(N, Ns), Es), length(Es, K), catch(( ( ccl_line_plain(L, F, L0) -> true ; nb_getval('$ccl_src_file', F), L0 = L ), dr_file_tokens(F, Ts) ), _, fail), cpp_rc_name_nth(Ts, N, L0, K, LK), LK >= L0, L1 is L + LK - L0, !.
cpp_rc_name_line(E, _, _, E).
cpp_rc_name_nth([tok(_, _, L)|Ts], N, L0, K, LK) :- ( \+ integer(L) ; L < L0 ), !, cpp_rc_name_nth(Ts, N, L0, K, LK).
cpp_rc_name_nth([tok(p, P, _), tok(id, _, _)|Ts], N, L0, K, LK) :- memberchk(P, ['.', '->']), !, cpp_rc_name_nth(Ts, N, L0, K, LK).
cpp_rc_name_nth([tok(id, N0, L)|Ts], N, L0, K, LK) :- N0 == N, !, ( K =:= 1 -> LK = L ; K1 is K - 1, cpp_rc_name_nth(Ts, N, L0, K1, LK) ).
cpp_rc_name_nth([_|Ts], N, L0, K, LK) :- cpp_rc_name_nth(Ts, N, L0, K, LK).
cpp_rc_parts_all([], _, _, [], ok).
cpp_rc_parts_all([X|Xs], Ctx, L, Ks, Q) :- cpp_rc_parts_of(Ctx, L, X, Ks1, Q1), cpp_rc_parts_all(Xs, Ctx, L, Ks2, Q2), append(Ks1, Ks2, Ks), ( Q1 == ok, Q2 == ok -> Q = ok ; Q = bad ).
%% ... an operand of which the lowering finds no error: no member, call, step or operator in it, or a temporary that the statement declares not
cpp_rc_quiet_part(X) :- ( \+ compound(X) ; ck_sub_term(id(N), X), atom(N), sub_atom(N, 0, _, _, '$') ), !.
cpp_rc_quiet_part(X) :- \+ ( ck_sub_term(Y, X), compound(Y), functor(Y, F, _), memberchk(F, [member, arrow, call, bin, assign, deref, index, addr, preinc, predec, postinc, postdec, neg, bitnot, not, cond, cast, ccast]) ).
cpp_rc_xkids(X, Ks) :- X = '$args'(Ks), !.
cpp_rc_xkids(init(Is), Ks) :- !, is_list(Is), findall(V, ( member(I, Is), ( I = item(_, V) -> true ; V = I ) ), Ks).
cpp_rc_xkids(call(id('__builtin_offsetof'), _), []) :- !.   % (its second argument names members)
cpp_rc_xkids(call(F, As), Ks) :- !, is_list(As), ( ( F = member(A, _) ; F = arrow(A, _) ) -> Ks = [A|As] ; Ks = As ).
cpp_rc_xkids(X, As) :- ( X = braced_temp(call(_, As)) ; X = new(_, As) ; X = construct(_, As) ), !, is_list(As).
cpp_rc_xkids(X, [A]) :- ( X = member(A, _) ; X = arrow(A, _) ; X = cast(_, A) ; X = ccast(_, _, A) ), !.
cpp_rc_xkids(X, [A, B]) :- ( X = bin(_, A, B) ; X = assign(_, A, B) ; X = comma(A, B) ; X = index(A, B) ), !.
cpp_rc_xkids(cond(C, A, B), [C, A, B]) :- !.
cpp_rc_xkids(addr(scoped(_, _)), []) :- !.   % a pointer to member names no object (1.6.214): `g(&S::k) + h(1.5)' said `invalid use of non-static data member' of the k too
cpp_rc_xkids(X, [A]) :- X =.. [F, A], memberchk(F, [neg, pos, not, bitnot, addr, deref, preinc, predec, postinc, postdec, paren, throw]).
%% ... a refusal of the compiler's own over names that nothing declares, `auto x = nosuch;', is clang++'s error of each: the type
%% of the name was asked before the name
cpp_rc_undeclared(E, L, X, several(Es)) :- \+ ir_rc_class(E, clang, _), E = error(_, W0), ( W0 = where(_, line(_)) -> true ; W0 = where(file, line(L)) ), W0 = where(Fn, line(L0)), ( integer(L0), L0 > 0 -> W = W0 ; W = where(Fn, line(L)) ),
    ( nb_current('$cpp_rec', R0) -> true ; R0 = no ), nb_setval('$cpp_rec', no), cpp_rc_free_names(X, Ns0, []), nb_setval('$cpp_rec', R0), findall(N, ( member(N, Ns0), \+ cpp_rc_known(N) ), Ns), Ns \== [], findall(error(not_lowered(undeclared_use(N)), W), member(N, Ns), Es).
%% ... and each class's and enumeration's name that stands for a value, `P + E', where the first alone was said (1.6.214, cpp_name_no_value/3)
cpp_rc_novalues(error(not_lowered(with_notes(fault([Q, M, '\' does not refer to a value']), _)), W0), L, X, several(Es)) :- Q == '\'', atom(M), ( W0 = where(Fn, line(L0)), integer(L0), L0 > 0 -> W = where(Fn, line(L0)) ; W = where(file, line(L)) ),
    findall(N, ( ck_sub_term(Y, X), nonvar(Y), Y = id(N), atom(N), \+ cpp_local(N) ), Ns0), findall(error(not_lowered(Wd), W), ( member(N, Ns0), catch(cpp_name_no_value(none, N, Wd), _, fail) ), Es), Es = [_, _|_].
%% ... EACH NARROWING OF A DECLARATION'S BRACED LIST (1.6.214; clang++'s Sema converts every item and goes on): `char c[] = { k, 300 };' said the first alone. The
%% items are taken as they are written, an array's and an aggregate's members', nested lists' too; where a list leaves an inner object's braces out the first stands alone
cpp_rc_narrows(E, L, X, Es) :- X \= var('$il', _, _), E = error(not_lowered(W0), _), cpp_rc_narrow_word(W0), cpp_rc_il(T, I), !, cpp_rc_narrows(E, L, var('$il', T, I), Es).   % an initializer_list's items (1.6.291, cpp_il_narrow/2)
cpp_rc_narrows(E, L, X, Es) :- X \= var('$il', _, _), E = error(not_lowered(W0), _), cpp_rc_narrow_word(W0), cpp_rc_list_of(X, T, I), !, cpp_rc_narrows(E, L, var(none, T, I), Es).
cpp_rc_narrows(error(not_lowered(W0), where(Fn, _)), L, var(_, T, I), several(Es)) :- cpp_rc_narrow_word(W0), compound(I), I = init(_),
    findall(L1-W, cpp_narrows(T, I, L, L1, W, _, _), Ws), Ws = [_-W1, _|_], W1 == W0, \+ member(_-elided, Ws), findall(error(not_lowered(W), where(Fn, line(L1))), member(L1-W, Ws), Es).
%% ... and of the one list that a statement holds: a returned one, a class's or a struct's by its name, an allocated object's (1.6.214)
cpp_rc_list_of(X, T, I) :- \+ X = var(_, _, _), nonvar(X), ( X = init([_|_]) -> nb_getval('$cpp_ret', T), T \== none, I = X ; cpp_rc_list_arg(X, T, I) -> true ; X = '$member_init'('$narrow_checked'(T, V)) -> I = init([item([], V)])
    ; findall(T0-Vs, ( ck_sub_term(Y, X), nonvar(Y), ( Y = braced_temp(call(F, Vs)), Vs = [_|_], catch(cpp_value_called_type(F, T0), _, fail), \+ catch(cpp_braced_scalar_type(T0), _, fail) ; Y = new_brace(N, Vs), Vs = [_|_], catch(cpp_type(N, T0), _, fail) ; Y = new_array_init(N, K, Vs), Vs = [_|_], catch(cpp_type(N, T1), _, fail), T0 = arr(K, T1)
          ; Y = compound_lit(N, init(Is0)), is_list(Is0), catch(cpp_type(N, T0), _, fail), findall(V2, member(item([], V2), Is0), Vs), length(Is0, N0), length(Vs, N0)
          ; Y = assign(_, A, init(Is0)), Is0 = [_|_], catch(ccl_type_of(A, T1), _, fail), T1 \== unknown, ccl_unref(T1, T0), ( catch(cpp_braced_scalar_type(T0), _, fail) -> Is0 = [item([], V0)], cpp_rc_unbrace_one(V0, V1), Vs = [V1] ; cpp_plain_record(T0), findall(V2, member(item([], V2), Is0), Vs), length(Is0, N0), length(Vs, N0) ) ) ), [T-Vs1]), findall(item([], V), member(V, Vs1), Is), I = init(Is) ).
cpp_rc_il(arr(int(N), T), init(Is)) :- nb_current('$cpp_il_last', il(T, Is)), is_list(Is), length(Is, N).
cpp_rc_unbrace_one(X, Y) :- ( nonvar(X), X = init([item([], X1)]) -> cpp_rc_unbrace_one(X1, Y) ; Y = X ).
cpp_rc_narrow_word(W0) :- compound(W0), ( W0 = narrow_enum(W) -> true ; W = W0 ), functor(W, F, _), memberchk(F, [narrow_type, narrow_nonconst, narrow_const]).
cpp_narrows(T, I, L, L1, W, X, XT) :- nonvar(I), I = init(_), ( T = ref(_, U) ; T = rref(_, U) ), !, cpp_narrows(U, I, L, L1, W, X, XT).   % (1.6.295)
cpp_narrows(T, init(Is), L, L1, W, X, XT) :- !, catch(ccl_resolve_type(T, R), _, fail),
    (   R = arr(_, ET) -> member(item(_, V), Is), ( V \= init(_), \+ catch(cpp_braced_scalar_type(ET), _, fail) -> W = elided, L1 = L ; cpp_narrows(ET, V, L, L1, W, X, XT) )
    ;   catch(cpp_braced_scalar_type(T), _, fail) -> Is = [item([], V)], cpp_narrows(T, V, L, L1, W, X, XT)
    ;   cpp_class_of_type(T, C), cpp_has_ctors(C), \+ cpp_aggregate_class(C) -> findall(V, member(item(_, V), Is), Vs), catch(( cpp_unevaluated(cpp_exprs(none, Vs, As)), cpp_braced_pick(C, As, Ps) ), _, fail),
        nth0(K, Vs, V), nth0(K, Ps, P), arg(1, P, PT0), ccl_unref(PT0, PT), V \= init(_), catch(cpp_braced_scalar_type(PT), _, fail), cpp_narrows(PT, V, L, L1, W, X, XT)
    ;   R = base(_, [struct(_, _)]), \+ ( cpp_class_of_type(T, C), \+ cpp_aggregate_class(C) ), ccl_members_of(R, Ms),
        ( \+ ( member(item(D0, _), Is), D0 \== [], D0 \== none ), member(item(_, V0), Is), V0 \= init(_), catch(ccl_elide_record(T, Is, Is1, []), _, fail) -> true ; Is1 = Is ),   % (the items whose braces are elided in braces of their own, 1.6.295)
        ( Is1 = [item([field(_)|_], _)|_] -> member(item([field(N)], V), Is1), memberchk(member(MT, N, _), Ms) ; \+ ( member(item(D, _), Is1), D \== [], D \== none ), nth0(K, Is1, item(_, V)), nth0(K, Ms, member(MT, _, _)) ), (   % (each designated item at its member, 1.6.279)
             V \= init(_), \+ catch(cpp_braced_scalar_type(MT), _, fail) -> W = elided, L1 = L ; cpp_narrows(MT, V, L, L1, W, X, XT) ) ).
cpp_narrows(T, V0, L, L1, W, V, T) :- ( catch('$ccl_item_line'(V0, L, L2), _, fail) -> L1 = L2 ; L1 = L ),
    ( \+ catch(ccl_const_eval(V0, _), _, fail), catch(( ccl_type_of(V0, ET), ET \== unknown, cpp_const_value(V0, I) ), _, fail), integer(I) -> V = cast(ET, int(I)) ; V = V0 ), cpp_narrow_told(T, V, W).
%% ... AND THE CONVERSION OF EACH, which clang++ says where it says a taken list's: at the function's end, from the last item, a floating literal's at once
%% ... the braces around a scalar before them (1.6.219; clang's InitListChecker, whose word each pair has whether its item narrows or not): `return {2.5};' and `h({2.5})' said the braces first, and `S4 u = { 2.5, {1} };' not at all
cpp_rc_convs(K, E, L, X) :- X \= var('$il', _, _), E = error(not_lowered(W0), _), cpp_rc_narrow_word(W0), cpp_rc_il(T, I), !, nb_setval('$cpp_il_last', none), cpp_rc_convs(K, E, L, var('$il', T, I)).
cpp_rc_convs(K, E, L, X) :- X \= var('$il', _, _), E = error(not_lowered(W0), _), cpp_rc_narrow_word(W0), ( X = var(_, _, I0) -> nonvar(I0), I0 \= init(_), cpp_rc_list_of(I0, T, I), Vn = none ; cpp_rc_list_of(X, T, I), ( ( X = init(_) ; cpp_rc_list_arg(X, _, _) ) -> Vn = '$sub' ; Vn = none ) ), !, cpp_rc_convs(K, E, L, var(Vn, T, I)).
cpp_rc_convs(K, error(not_lowered(W0), _), L, var(Vn, T, I)) :- cpp_rc_narrow_word(W0), nonvar(I), !, ( nb_getval('$cpp_in_lib', no), catch(cpp_rc_braces(Vn, T, I, L, Bs), _, fail) -> true ; Bs = [] ),
    findall(L1-CW, ( cpp_narrows(T, I, L, L1, W, V, VT), W \== elided, catch(( ccl_type_of(V, ET), ccl_unref(VT, VT1), ir_const_conv_word(V, ET, VT1, CW) ), _, fail), nonvar(CW), \+ ( catch(ccl_resolve_type(VT, RT), _, fail), ccl_is_float(RT) ) ), Cs0), reverse(Cs0, Cs1), append(Bs, Cs1, Cs),
    ( Cs == [] -> true ; ( nb_current('$cpp_rc_convs', Ks) -> true ; Ks = [] ), nb_setval('$cpp_rc_convs', [K-Cs|Ks]) ).
cpp_rc_convs(_, _, _, _).
cpp_rc_braces(Vn, T, I, L, Bs) :- ( T = ref(_, U) ; T = rref(_, U) ), !, ( catch(cpp_braced_scalar_type(U), _, fail) -> Bs = [] ; cpp_rc_braces(Vn, U, I, L, Bs) ).   % a reference's temporary says none (1.6.295)
cpp_rc_braces(Vn, T, init(Is), L, Bs) :- !, catch(ccl_resolve_type(T, R), _, fail),
    (   catch(cpp_braced_scalar_type(T), _, fail) -> ( Vn == '$sub', Is = [item([], V)], V \= init(_), \+ ( catch(cpp_class_of_type_of(V, _), _, fail) ) -> cpp_rc_item_line(V, L, L1), Bs = [L1-braced_scalar] ; Bs = [] )   % (a class's value is converted with no word of its braces, 1.6.295)
    ;   R = arr(_, ET) -> cpp_rc_braces_each(Is, arr(ET), L, Bs)
    ;   R = base(_, [struct(_, _)]), \+ ( cpp_class_of_type(T, C), \+ cpp_aggregate_class(C) ), \+ ( member(item(D, _), Is), D \== [], D \== none ), ccl_members_of(R, Ms) -> cpp_rc_braces_each(Is, Ms, L, Bs)
    ;   Bs = [] ).
cpp_rc_braces(_, _, _, _, []).
cpp_rc_braces_each([], _, _, []) :- !.
cpp_rc_braces_each([item(_, V)|Is], Ms, L, Bs) :- ( Ms = arr(MT) -> Ms1 = Ms ; Ms = [member(MT, _, _)|Ms1] ), !, cpp_rc_braces('$sub', MT, V, L, Bs1), cpp_rc_braces_each(Is, Ms1, L, Bs2), append(Bs1, Bs2, Bs).
cpp_rc_braces_each(_, _, _, []).
cpp_rc_item_line(V, L, L1) :- ( catch('$ccl_item_line'(V, L, L2), _, fail) -> L1 = L2 ; L1 = L ).
%% ... a function's one argument in braces, whose list is its parameter's
cpp_rc_list_arg(X, T, I) :- findall(F0-As0, ( ck_sub_term(Y, X), nonvar(Y), Y = call(id(F0), As0), atom(F0), is_list(As0), member(A0, As0), nonvar(A0), A0 = init([_|_]) ), [F-As]), findall(Ps0, catch('$cpp_fn'(F, _, Ps0, _, _), _, fail), Pss), ( Pss = [Ps] -> true ; Pss == [], catch(ccl_declared(F, fn(_, Ps, _)), _, fail) ), findall(K, ( nth0(K, As, A), nonvar(A), A = init([_|_]) ), [K]), nth0(K, As, I), nth0(K, Ps, P), cpp_param_type_of(P, T).
ir_rc_narrowed(K) :- nb_current('$cpp_rc_convs', Ks), memberchk(K-Cs, Ks), nb_getval('$cpp_rc_errs', Es), memberchk(r(K, E, Nt, Ns), Es), forall(member(N, Ns), ir_rc_gpoison(N)),
    ( E = several(Es1) -> forall(member(E1, Es1), ir_rc_note(E1)) ; nb_setval('$ir_fail_note', Nt), ir_rc_note(E) ), forall(member(L-W, Cs), ir_rc_put(w(W, none, L))).
ir_rc_convs(K) :- ( nb_current('$cpp_rc_convs', Ks), memberchk(K-Cs, Ks) -> forall(member(L-W, Cs), ir_warn_at(L, W)) ; true ).
cpp_rc_free_names(id(N), [N|R], R) :- atom(N), !.
cpp_rc_free_names(X, R, R) :- ( \+ compound(X) ; functor(X, F, _), ( sub_atom(F, 0, _, _, lambda) ; memberchk(F, [stmt_expr, scoped, tmpl, base, block, requires, sizeof_type]) ) ), !.
cpp_rc_free_names(X, R0, R) :- ( X = [_|_] -> X = [A|As], cpp_rc_free_names(A, R0, R1), cpp_rc_free_names(As, R1, R) ; X =.. [_|Xs], cpp_rc_free_names(Xs, R0, R) ).
cpp_rc_known(N) :- ( sub_atom(N, 0, _, _, '__') ; sub_atom(N, 0, _, _, '$') ; memberchk(N, [this, nullptr, format, print, println, clone, move, own, errno]) ), !.
cpp_rc_known(N) :- member(G, [cpp_local(N), cpp_walk_constant(N), ccl_declared(N, _), ccl_enum_value(N, _), cpp_names_function(N), ccl_typedef_of(N, _), cpp_class_l(N, _), ccl_tag(N, _), '$cpp_tmpl'(N, _, _), '$cpp_own_ns'(N, _), cpp_rc_member_of(N)]), catch(G, _, fail), !.
cpp_rc_member_of(N) :- '$cpp_cls'(_, cls(_, Ds, Ms, Ss, _, _)), ( ck_sub_term(X, Ds) ; ck_sub_term(X, Ss) ; member(M, Ms), nonvar(M), M =.. [_|As], ( member(X, As) ; member(base(_, [E]), As), compound(E), arg(2, E, Es), is_list(Es), member(enumerator(X, _), Es) ) ), X == N, !.   % (an enumerator of an enumeration of its own too)
cpp_rc_member_of(N) :- '$cpp_ctype'(_, N, _), !.   % ... and a type that a class declares, a nested class, an enumeration or a typedef (1.6.214): `struct A { struct N { int v; }; N q = N(); };' was `use of undeclared identifier 'N''
cpp_rc_unconst(base(Q, S), base(Q1, S)) :- is_list(Q), !, subtract(Q, [const, constexpr], Q1).
cpp_rc_unconst(ptr(Q, T), ptr(Q1, T)) :- is_list(Q), !, subtract(Q, [const, constexpr], Q1).
cpp_rc_unconst(T, T).
%% ... of several errors the notes are the last one's, those of an instance the first one's (1.6.214; Sema's PrintContextStack)
cpp_rc_first_note(Nt, Nt1) :- ( Nt = insts(_, _, _) -> nb_setval('$ir_fail_note', Nt), Nt1 = none ; Nt1 = Nt ).
%% ... an item that says nothing
ir_rc_silent(K) :- cpp_rc_kept(K, silent, _, Ns), forall(member(N, Ns), ir_rc_gpoison(N)).
%% the lowering's side: the error noted at its place, the names left without a declaration poison
ir_rc_refused(K) :- nb_current('$cpp_rc_convs', Ks), memberchk(K-[_|_], Ks), !, ir_rc_refused_stmt(K), throw(error(not_lowered(undeclared_use('$rc')), where(none, line(0)))).   % a value's narrowings and the conversions after them (1.6.214)
ir_rc_refused(K) :- cpp_rc_kept(K, E, Nt, Ns), forall(member(N, Ns), ir_rc_gpoison(N)), ( E == silent -> E1 = error(not_lowered(undeclared_use('$rc')), where(none, line(0))) ; E = several(Es2), append(Es1, [E1], Es2) -> cpp_rc_first_note(Nt, Nt1), forall(member(E2, Es1), ir_rc_note(E2)), nb_setval('$ir_fail_note', Nt1) ; E1 = E, nb_setval('$ir_fail_note', Nt) ), throw(E1).
ir_rc_refused_stmt(K) :- cpp_rc_kept(K, E, Nt, Ns), ( E == silent -> true ; E = several(Es1), append(Es2, [E2], Es1) -> cpp_rc_first_note(Nt, Nt1), forall(member(E1, Es2), ir_rc_note(E1)), nb_setval('$ir_fail_note', Nt1), ir_rc_note(E2) ; nb_setval('$ir_fail_note', Nt), ir_rc_note(E) ), ir_rc_convs(K), ( ir_rc_keyword(E) -> true ; forall(member(N, Ns), ir_rc_poison(N, base([], [int]))) ).
%% ... `retrun i;' declares no i: clang goes on with the keyword (1.6.214)
ir_rc_keyword(E) :- nonvar(E), E = error(not_lowered(unknown_type(N)), where(_, line(L0))), nb_current('$ccl_src_file', F), ( ccl_line_plain(L0, F, L) -> true ; L = L0 ), catch(dr_typo_use(F, L, N, _, none), _, fail), !.
%% THE CANDIDATES OF A CALL THAT NO FUNCTION TAKES, clang++'s note of each (1.6.196; clang's OverloadCandidateSet::NoteCandidates):
%% the count of its parameters, or its first argument that nothing converts, the conversions' before the counts' and those by
%% their distance. The program's own plain functions alone, each by a declaration of its own: where another is among them, a
%% template or a reason that is not known, no note is said
cpp_rc_cands(error(not_lowered(no_matching_call(F)), _), L, X) :- \+ ( nb_current('$ir_fail_note', Nt), Nt \== none ), atom(F), findall(As, ( ck_sub_term(Y, X), nonvar(Y), Y = call(Fn, As), nonvar(Fn), ( Fn = id(F0) ; Fn = scoped(_, F0) ), F0 == F ), [As00]), is_list(As00), cpp_rc_in_class(As00, As), \+ catch('$cpp_tmpl'(F, _, _), _, fail),
    findall(K-c(Ps, V), ( catch('$cpp_fn'(F, K, Ps, _, O), _, fail), ( O = decl(_, V) ; O = own(V) ) ), Cs0), cpp_rc_once(Cs0, [], Cs), Cs \== [], \+ ( catch('$cpp_fn'(F, _, _, _, O1), _, fail), \+ O1 = decl(_, _), \+ O1 = own(_) ),
    length(As, N), length(Cs, CN), findall(S-c(I, T), ( nth1(I, Cs, _-c(Ps1, V1)), cpp_rc_why(Ps1, V1, As, N, S, T) ), Ws0), length(Ws0, CN), !, keysort(Ws0, Ws1), findall(W, member(_-W, Ws1), Ws), nb_setval('$ir_fail_note', cands(F, L, CN, Ws)).
%% ... and an operator's, `b + b' over a class that no free operator function of the program takes: each that the lookup finds from there, where
%% the left operand's class has no member of the operator and no template is one
cpp_rc_cands(error(not_lowered(binary_operands(_, _)), _), L, X) :- \+ ( nb_current('$ir_fail_note', Nt), Nt \== none ), findall(Op-[A, B], ( ck_sub_term(Y, X), nonvar(Y), Y = bin(Op, A, B) ), [Op-As]), As = [A1|_], cpp_free_operator(Op, As, F), \+ catch('$cpp_tmpl'(F, _, _), _, fail),
    \+ ( catch(cpp_class_of_type_of(A1, C), _, fail), catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail), member(method(_, _, _, operator(Op), _, _, _), Ms) ),
    findall(K-c(Ps, V), ( catch('$cpp_fn'(F, K, Ps, _, O), _, fail), ( O = decl(_, V) ; O = own(V) ), cpp_rc_op_seen(F, K), atomic_list_concat([F, '.', K], FK), \+ catch(cpp_op_hidden(F, FK, As), _, fail) ), Cs0), cpp_rc_once(Cs0, [], Cs), Cs \== [],
    length(Cs, CN), findall(S-c(I, T), ( nth1(I, Cs, K1-c(Ps1, V1)), cpp_rc_why(Ps1, V1, As, 2, S, T1), cpp_rc_in_ns(F, K1, T1, T) ), Ws0), length(Ws0, CN), !, keysort(Ws0, Ws1), findall(W, member(_-W, Ws1), Ws), nb_setval('$ir_fail_note', cands(operator(Op), L, CN, Ws)).
%% ... a member's of the left operand's class, where no free one is there
cpp_rc_cands(error(not_lowered(binary_operands(_, _)), _), _, X) :- \+ ( nb_current('$ir_fail_note', Nt), Nt \== none ), findall(Op-[A, B], ( ck_sub_term(Y, X), nonvar(Y), Y = bin(Op, A, B) ), [Op-[A1, A2]]), cpp_free_operator(Op, [A1, A2], F), \+ catch('$cpp_tmpl'(F, _, _), _, fail), \+ catch('$cpp_fn'(F, _, _, _, _), _, fail),
    catch(cpp_class_of_type_of(A1, C), _, fail), \+ catch('$cpp_mt'(C, operator(Op), _, _), _, fail), catch(cpp_class(C, cls(none, _, Ms, _, _, _)), _, fail), findall(c(L0, Ps), member(method(L0, _, _, operator(Op), Ps, _, _), Ms), Cs), Cs \== [],
    findall(c(L1, T), ( member(c(L1, Ps1), Cs), integer(L1), cpp_rc_why(Ps1, false, [A2], 1, _, T) ), Ws), length(Cs, CN), length(Ws, CN), !, nb_setval('$ir_fail_note', cands_at(Ws)).
%% ... AND OF A SET WITH THE PROGRAM'S FUNCTION TEMPLATES (1.6.196): `candidate template ignored: ' where the arguments deduce none -- a
%% parameter of another shape, `could not match 'T *' against 'int'', two types for one, `deduced conflicting types for parameter 'T'
%% ('int' vs. 'double')', a parameter that no argument names, `couldn't infer template argument 'T'' --, `candidate function template not
%% viable: ' where the count is wrong; the conversions' first, then the deductions', then the counts'
cpp_rc_cands(error(not_lowered(no_matching_call(F)), _), L, X) :- \+ ( nb_current('$ir_fail_note', Nt), Nt \== none ), atom(F), \+ catch('$cpp_lib'(F), _, fail), findall(As0-Z0, ( ck_sub_term(Y, X), nonvar(Y), Y = call(Z0, As0), cpp_rc_callee_of(Z0, F) ), [As-Z]), is_list(As),
    findall(tm(L1, TPs0-TPs, Ps, V, Ps0), ( catch('$cpp_tmpl'(F, TPs0, I0), _, fail), cpp_fn_item(I0, function(L1, _, _, _, Ps0, V, _)), integer(L1), cpp_rc_given(Z, TPs0, Ps0, TPs, Ps) ), Ts), Ts \== [], findall(x, catch('$cpp_tmpl'(F, _, _), _, fail), Xs), length(Xs, NT), length(Ts, NT),
    findall(K-c(Ps, V), ( \+ Z = tmpl(_, _), \+ Z = scoped(_, tmpl(_, _)), catch('$cpp_fn'(F, K, Ps, _, O), _, fail), ( O = decl(_, V) ; O = own(V) ) ), Cs0), cpp_rc_once(Cs0, [], Cs), length(As, N), length(Cs, NC), CN is NC + NT,
    findall((S-LI)-c(nth(I), T), ( nth1(I, Cs, _-c(Ps1, V1)), cpp_rc_why(Ps1, V1, As, N, S, T0), cpp_rc_why_text(T0, T), ( catch(cpp_fn_cand(F, LI, Ps1, _), _, fail) -> true ; LI = 0 ) ), W1), findall((S-L2)-C, ( member(tm(L2, TP0-TP2, Ps2, V2, Ps0), Ts), ( \+ cpp_rc_why_count(Ps0, V2, As, N, _, _), cpp_rc_targs_why(X, F, TP0, T) -> S = k(0, 5, 2), C = c(at(L2), T) ; catch(cpp_rc_unsat(Z, TP0, Ps0, As, L2, T, Ns), _, fail) -> S = k(0, 5, 2), C = c(at(L2), T, Ns) ; nb_setval('$cpp_rc_tname', F-L2), ( once(cpp_rc_tmpl_why(TP2, Ps2, V2, As, N, S, T)) -> true ; nb_setval('$cpp_rc_tname', none), fail ), nb_setval('$cpp_rc_tname', none), C = c(at(L2), T) ) ), W2),
    append(W1, W2, Ws9), length(Ws9, CN), !, cpp_so_mixed(F, Cs, Ws9, Ws0), keysort(Ws0, Ws1), findall(W, ( member(_-W0, Ws1), ( W0 = c(P9, T9, Ns9) -> member(W, [c(P9, T9)|Ns9]) ; W = W0 ) ), Ws), nb_setval('$ir_fail_note', tcands(F, L, CN, Ws)).
%% ... WHY A CONSTRAINT DOES NOT HOLD (1.6.214, cpp_unsat_notes/4): a class template's; a constrained `auto''s is made where it is refused (cpp_constrained_ok/3)
cpp_rc_cands(error(not_lowered(W), _), _, _) :- ( W = constraints_unmet(_, N, _), nb_current('$cpp_unsat', u(N0, TPs, B)), N0 == N, F = head(tmpl(N)), G = cpp_unsat_notes(TPs, B, F, Ns) ), \+ ( nb_current('$ir_fail_note', Nt), Nt \== none ), !, ( catch(G, _, fail) -> nb_setval('$ir_fail_note', gnotes(Ns)) ; true ).
%% ... and a plain struct's, below C++20's parenthesized aggregates: its three implicit constructors (1.6.207)
cpp_rc_cands(error(not_lowered(W0), _), _, X) :- ( W0 = no_matching_ctor(C) ; W0 = class_cast_no_ctor(_, _, C) ), \+ ( nb_current('$ir_fail_note', Nt), Nt \== none ), atom(C), \+ sub_atom(C, _, _, _, '.'), \+ catch('$cpp_lib'(C), _, fail), \+ catch(cpp_class(C, _), _, fail), cpp_rc_made_of(X, C, As), As \== [], !,
    length(As, N), ( N =:= 1 -> B = was ; B = were ), atomic_list_concat(['requires 0 arguments, but ', N, ' ', B, ' provided'], T0), findall(c(class, K, T), ( member(K, [copy, move]), once(cpp_rc_ctor_why(K, C, false, As, N, _, T)) ), Ws), append(Ws, [c(class, default, T0)], Ws1), nb_setval('$ir_fail_note', ctors(C, Ws1)).
%% ... and a construction's, the implicit copy and move constructors, at the class's line, among them
cpp_rc_cands(error(not_lowered(W), _), _, X) :- ( W = no_constructor(C, N) ; W = member_not_constructed(_, C, N) ; W = base_constructor(C), N = none ; W = no_matching_ctor(C0), atom(C0), ( sub_atom(C0, B0, 1, _, '[') -> sub_atom(C0, 0, B0, _, C), N = 0 ; C = C0, N = none ) ; W = class_cast_no_ctor(_, _, C), N = none ), \+ ( nb_current('$ir_fail_note', Nt), Nt \== none ), atom(C), \+ sub_atom(C, _, _, _, '.'), \+ catch('$cpp_lib'(C), _, fail),
    ( N == 0 -> As = [] ; cpp_rc_made_of(X, C, As) -> true ; cpp_rc_braced_args(X, C, N, As) ), !, length(As, N1), ( N == none -> true ; N == N1 ), catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail),
    cpp_rc_ctor_cands(C, Ms, Cs), findall(S-c(L1, K, T),   % (clang adds a template last)
        ( nth1(I, Cs, c(L1, Ps1, V1)), ( memberchk(Ps1, [copy, move, default]) -> K = Ps1 ; Ps1 = tm(_, _) -> K = whole ; K = none ), ( Ps1 = tm(TPs1, Ps2) -> once(cpp_rc_tmpl_why(TPs1, Ps2, V1, As, N1, S0, T1)), ( atom_concat('candidate function ', T2, T1) -> atom_concat('candidate constructor ', T2, T) ; T = T1 ) ; cpp_rc_ctor_why(Ps1, C, V1, As, N1, S0, T) ), ( S0 = k(0, D0, Rk) -> ( D0 =:= 0 -> S = k(0, 0, I) ; D0 =:= 5 -> X9 is Rk * 1000 + I, S = k(0, 5, X9) ; L1 == class -> S = k(0, 1, I) ; S = k(0, 2, I) ) ; S0 = k(A1, A2, A3), S = k(A1, A2, A3, I) ) ), Ws0),
    length(Cs, CN), length(Ws0, CN), msort(Ws0, Ws1), findall(Wd, member(_-Wd, Ws1), Ws), nb_setval('$ir_fail_note', ctors(C, Ws)).
%% ... WHY A PART IS NOT THERE (1.6.214; clang's DiagnoseDeletedDefaultedFunction and its notes of a constructor's parts): the part that deletes the implicit
%% default constructor, a base before a member, and the part's own part where its constructor is implicit too; the base or the member that a
%% constructor must initialize, with its class; the declaration that a deleted constructor has
cpp_rc_cands(error(not_lowered(W), _), _, _) :- \+ ( nb_current('$ir_fail_note', Nt), Nt \== none ), catch(cpp_rc_gone(W, Ns), _, fail), !, nb_setval('$ir_fail_note', gnotes(Ns)).
%% ... and a member function's of one declaration, whose count is wrong
cpp_rc_cands(error(not_lowered(W), _), _, X) :- functor(W, F, _), sub_atom(F, 0, _, _, too_), \+ ( nb_current('$ir_fail_note', Nt), Nt \== none ), findall(M, ( ck_sub_term(Y, X), nonvar(Y), Y = call(Z, _), nonvar(Z), ( Z = member(_, M) ; Z = arrow(_, M) ) ), [M]), atom(M),
    findall(L, ( catch('$cpp_cls'(C, cls(_, _, Ms, _, _, _)), _, fail), \+ catch('$cpp_lib'(C), _, fail), is_list(Ms), member(method(L0, _, _, M, Ps0, _, _), Ms), cpp_out_shown(C, M, L0, Ps0, L, _) ), [L]), integer(L), !, nb_setval('$ir_fail_note', member_at(M, L)).
cpp_rc_written(X, M) :- ck_sub_term(Tm, X), nonvar(Tm), Tm = tmpl(M, _), !.
%% ... A MEMBER FUNCTION'S, by its class's own declarations of the name: each candidate's reason where none takes the call, and of
%% the one that is there the parameter that its argument misfits, `passing argument to parameter 'q' here', after the implicit
%% copy and move constructors of a class that no value makes (1.6.196)
cpp_rc_cands(error(not_lowered(W), _), _, X) :- ( W = no_matching_member(M0) -> true ; W = no_matching_call(M0) ), \+ ( nb_current('$ir_fail_note', Nt), Nt \== none ), cpp_rc_member_call(X, M, As), ( M0 == M -> true ; atom_concat('.', M, M1), sub_atom(M0, _, _, 0, M1) ), cpp_rc_methods_all(M, Cs0), ( cpp_rc_written(X, M) -> findall(Ct, ( member(Ct, Cs0), Ct = tm(_, _, _, _) ), Cs) ; Cs = Cs0 ), !,   % (of a call with written template arguments the templates alone, 1.6.280)
    length(As, N), length(Cs, CN), findall(S-c(I, L, T), ( nth1(I, Cs, C9), cpp_rc_xobj(M, C9, As, N, C1, As9, N9), ( C1 = tm(L, TPs, Ps, V) -> ( \+ cpp_rc_why_count(Ps, V, As9, N9, _, _), cpp_rc_targs_why(X, M, TPs, T) -> S = k(0, 5, 2) ; ( ck_sub_term(Tm, X), nonvar(Tm), Tm = tmpl(M, _) -> cpp_rc_given(Tm, TPs, Ps, TPs1, Ps1) ; TPs1 = TPs, Ps1 = Ps ), ( once(cpp_rc_tmpl_why(TPs1, Ps1, V, As9, N9, S9, T)) -> cpp_rc_obj_key(S9, M, L, Ps, S) ; W = no_matching_member(_), S = k(0, 1, [30]), cpp_rc_this_tmpl(X, M, L, T) ) ) ; C1 = c(L, Ps, V),( \+ cpp_rc_why_count(Ps, V, As9, N9, _, _), cpp_rc_this_first(M, L), cpp_rc_this_why(X, M, L, T0) -> cpp_note_ranks(Ps, As9, Wn), S = k(0, 1, [30|Wn]) ; cpp_rc_why(Ps, V, As9, N9, S9, T0) -> cpp_rc_obj_key(S9, M, L, Ps, S) ; W = no_matching_member(_), cpp_note_ranks(Ps, As9, Wn), S = k(0, 1, [30|Wn]), cpp_rc_this_why(X, M, L, T0) ), cpp_rc_why_text(T0, T) ) ), Ws8), ( cpp_rc_xset(M) -> findall(K8-c(I8, L8, T8), ( member(K8-c(I8, L8, T7), Ws8), cpp_obj_text(T7, T8) ), Ws0) ; Ws0 = Ws8 ), ( length(Ws0, CN) -> cpp_note_sorted(Ws0, Ws1), findall(c(L1, T1), member(_-c(_, L1, T1), Ws1), Ws), nb_setval('$ir_fail_note', mcands(Ws)) ; true ).
cpp_rc_cands(error(not_lowered(W), _), _, X) :- functor(W, WF, _), memberchk(WF, [param_mismatch, cpp_no_conversion, no_viable_conversion, ref_temp_bind, ref_drops_bind, ref_unrelated_bind, ref_rvalue_bind, ref_lvalue_bind]), \+ ( nb_current('$ir_fail_note', Nt), Nt \== none ), cpp_rc_member_call(X, M, As), cpp_rc_methods(M, [c(L, Ps, _)]), !,
    ( ( nth0(I, Ps, P), nth0(I, As, A), cpp_rc_arg_misfits(P, A) -> true ; Ps = [P], As = [A], I = 0 ) -> ( ( P = param(_, PN) ; P = param(_, PN, _) ) -> true ; PN = none ), Nt1 = param(M, L, I, PN), ( cpp_rc_made_notes(P, A, C, Ws) -> nb_setval('$ir_fail_note', both(ctors(C, Ws), Nt1)) ; nb_setval('$ir_fail_note', Nt1) ) ; true ).
%% ... a const object's member that is not const has the object's word before any argument's (1.6.285)
cpp_rc_this_first(M, L) :- nb_current('$cpp_rc_obj', o(M0, _, O)), M0 == M, nonvar(O), catch(cpp_obj_const(O, const), _, fail), catch('$cpp_cls'(C, cls(_, _, Ms, _, _, _)), _, fail), is_list(Ms), member(method(L0, Qs, _, M, Ps, _, _), Ms), cpp_out_shown(C, M, L0, Ps, L, _), !,
    \+ memberchk(static, Qs), \+ memberchk(const, Qs), \+ memberchk(explicit_this(_, _), Qs).
%% ... each with its object's conversion first, a static member's of no rank (1.6.285, cpp_note_sorted/2)
cpp_rc_obj_key(k(0, D, Wn), M, L, Ps, k(0, D, W1)) :- is_list(Wn), !, ( catch('$cpp_cls'(C, cls(_, _, Ms, _, _, _)), _, fail), is_list(Ms), member(method(L0, Qs, _, M, Ps9, _, _), Ms), Ps9 == Ps, cpp_out_shown(C, M, L0, Ps, L, _), memberchk(static, Qs) -> W1 = static([0|Wn]) ; catch('$cpp_mt'(_, M, _, method(L, Qt, _, _, _, _, _)), _, fail), memberchk(static, Qt) -> W1 = static([0|Wn]) ; W1 = [0|Wn] ).
cpp_rc_obj_key(K, _, _, _, K).
%% ... a const object's member that is not const: its declaration (1.6.76's words)
%% ... why an implicit default constructor is defined as deleted ([class.default.ctor]/2), clang++'s note of the part at its line, and that part's own
%% ... and the one instance of a class template whose body's fault it is, where the statement asked it complete
cpp_rc_cands(E, L, _) :- \+ ( nb_current('$ir_fail_note', Nt), Nt \== none ), \+ ( E = error(not_lowered(with_notes(_, [n(_, [Iw|_])|_])), _), atom(Iw), sub_atom(Iw, 0, _, _, 'in instantiation of template class') ), \+ ( E = error(not_lowered(Wd), _), Wd == constexpr_virtual ), integer(L), L > 0, findall(Nm, ( catch('$cpp_inst_fault'(Nm, E1), _, fail), E1 == E ), [Nm]), atom(Nm), \+ catch('$cpp_lib'(Nm), _, fail), !, nb_setval('$ir_fail_note', inst(Nm, L)).
cpp_rc_cands(error(not_lowered(W), _), _, _) :- ( W = const_this(M, _) ; W = const_this_as(M, _) ; W = vol_this(M, _) ; W = ref_this(M, _) ), \+ ( nb_current('$ir_fail_note', Nt), Nt \== none ), atom(M), ( nb_current('$cpp_rc_cls', c(M1, _)), M1 == M -> true ; nb_setval('$cpp_rc_cls', none) ), cpp_rc_methods(M, [c(L, _, _)]), !, nb_setval('$ir_fail_note', member_at(M, L)).
%% ... AN OBJECT'S CALL THAT NO operator() TAKES (1.6.214): each one's reason, and of a lambda that captures nothing, or a class that converts to a pointer to a
%% function, `conversion candidate of type 'void (*)(int &)''; a generic lambda's say none
cpp_rc_cands(error(not_lowered(no_matching_object_call(Sp)), _), _, X) :- \+ ( nb_current('$ir_fail_note', Nt), Nt \== none ), findall(C-As, ( ck_sub_term(Y, X), nonvar(Y), Y = call(Z, As), is_list(As), nonvar(Z), cpp_rc_callee_class(Z, Sp, C) ), [C1-As1]),
    catch(cpp_class(C1, cls(_, _, Ms, _, _, _)), _, fail), \+ ( member(M, Ms), nonvar(M), M = template(_, _, _) ), \+ catch('$cpp_mt'(C1, operator('()'), _, _), _, fail), ( atom(Sp), sub_atom(Sp, 0, _, _, '(lambda at '), cpp_closure_place(C1, _, LC, _) -> true ; LC = none ),
    findall(c(L, Ps, V), ( member(method(L0, _, _, operator('()'), Ps, V, _), Ms), cpp_rc_line_of(L0, LC, L) ), Cs), Cs = [_|_], length(As1, N), length(Cs, CN), findall(S-c(L1, T), ( member(c(L1, Ps1, V1), Cs), cpp_rc_why(Ps1, V1, As1, N, S, T0), cpp_rc_why_text(T0, T) ), Ws0), length(Ws0, CN), !, keysort(Ws0, Ws1), findall(W, member(_-W, Ws1), Ws2),
    findall(c(L2, T2), ( member(method(L3, _, _, operator(conv(CT)), _, _, _), Ms), nonvar(CT), catch(ccl_resolve_type(CT, ptr(_, FT)), _, fail), catch(ccl_resolve_type(FT, fn(_, _, _)), _, fail), cpp_rc_line_of(L3, LC, L2), ir_type_aka(CT, TS), atomic_list_concat(['conversion candidate of type \'', TS, '\''], T2) ), Ws3), append(Ws2, Ws3, Ws), nb_setval('$ir_fail_note', mcands(Ws)).
cpp_rc_cands(_, _, _).
%% ... the class of the object that a callee is: a name's, a lambda's own, and one that a class's name makes, `K()(1)' (1.6.214)
cpp_rc_callee_class(lambda(_, _, _, _), Sp, C) :- !, atom(Sp), findall(C0, ( '$cpp_closure_at'(C0, _, _), catch(cpp_closure_spelled(C0, S0), _, fail), S0 == Sp ), Cs), last(Cs, C).
cpp_rc_callee_class(Z, _, C) :- Z = call(id(K), _), atom(K), catch(cpp_class_l(K, _), _, fail), !, C = K.
cpp_rc_callee_class(Z, _, C) :- catch(cpp_class_of_type_of(Z, C), _, fail).
%% ... the arguments of the one construction of C in X: `K k(a)', `new K(a)', `K(a)', and `K k;' and `new K' of none (1.6.214)
cpp_rc_made_of(var(_, _, none), _, []) :- !.
cpp_rc_made_of(X, C, As) :- findall(As0, ( ck_sub_term(Y, X), nonvar(Y), cpp_rc_made(Y, C, As0) ), [As|Rs]), \+ ( member(R, Rs), R \== As ).
cpp_rc_generic_unmade(C, As, with_notes(no_matching_object_call(Sp), [n(LC, [T])])) :- once(( '$cpp_mt'(C, operator('()'), TPs, method(_, _, _, _, Ps, _, _)), cpp_rc_all_bound(TPs, Ps, As, B) )), cpp_closure_spelled(C, Sp), cpp_closure_place(C, _, LC, _),
    findall(S, ( member(P-A, B), ( once(( member(Q, Ps), arg(1, Q, QT), ck_sub_term(P0, QT), P0 == P, arg(2, Q, N), sub_atom(P, 0, 1, _, '$') )) -> atom_concat(N, ':auto', W) ; W = P ), ir_inst_args([tparam(type, P, none)], [P-A], AS), atomic_list_concat([W, ' = ', AS], S) ), Ss), atomic_list_concat(Ss, ', ', BS),
    atomic_list_concat(['candidate template ignored: substitution failure [with ', BS, ']'], T).
%% ... each note its place, a class, a member of one or a deleted constructor's or destructor's declaration, and its words
cpp_rc_gone(ctor_init_base(_, B), [N]) :- cpp_rc_declared(B, N).
cpp_rc_gone(ctor_init_member(C, M), [n(member(C, M), ['member is declared here'])|Ns]) :- ( cpp_rc_data(C, M, T), cpp_part_class(T, MC), cpp_rc_declared(MC, N) -> Ns = [N] ; Ns = [] ).
cpp_rc_gone(W, [n(member(C, M), ['declared here'])]) :- ( W = ctor_init_ref(C, M) ; W = ctor_init_const(C, M) ).
cpp_rc_gone(deleted_call(implicit_default, A, _), Ns) :- \+ ( catch('$cpp_del_note'(_, S, _, _), _, fail), S == A ), cpp_rc_object_class(A, C), cpp_rc_gone_chain(C, Ns).
cpp_rc_declared(B, n(class(B), ['\'', S, '\' declared here'])) :- dr_class_spelled(B, S).
cpp_rc_marked(K, C, n(gone(K, C), ['\'', P, S, '\' has been explicitly marked deleted here'])) :- dr_class_spelled(C, S), ( K == dtor -> P = '~' ; P = '' ).
cpp_rc_data(C, M, T) :- ( catch(cpp_class(C, cls(_, Data, _, _, _, _)), _, fail) -> true ; ccl_tag(C, Data), is_list(Data) ), member(member(T, M, _), Data), !.
cpp_rc_object_class(A, C) :- atom(A), sub_atom(A, _, _, _, '<'), ( atom_concat('const ', A1, A) -> true ; A1 = A ), catch('$cpp_inst'(C, _), _, fail), catch(dr_class_spelled(C, A2), _, fail), A2 == A1, catch(cpp_class(C, _), _, fail), !.   % an instance's (1.6.214)
cpp_rc_object_class(A, C) :- atom(A), ( atom_concat('const ', A1, A) -> true ; A1 = A ), ( sub_atom(A1, B, 1, _, '[') -> sub_atom(A1, 0, B, _, C) ; C = A1 ), ( catch(cpp_class(C, _), _, fail) -> true ; catch(ccl_tag(C, _), _, fail) ), !.
cpp_rc_gone_chain(C, [n(At, ['default constructor of \'', S, '\' is implicitly deleted because '|Ps])|Ns]) :- ( catch(cpp_class(C, _), _, fail) -> cpp_default_gone(C, W) ; ccl_tag(C, Ms), is_list(Ms), member(member(MT, N, _), Ms), atom(N), \+ memberchk(default_init(N, _), Ms), cpp_part_default_gone(MT, N, W) ), !, dr_class_spelled(C, S),
    (   W = base(B) -> At = class(C), dr_class_spelled(B, SB), cpp_rc_part_gone(B, Y, Ns), Ps = ['base class \'', SB, '\' ', Y]
    ;   W = member(M) -> At = member(C, M), cpp_rc_data(C, M, T), cpp_part_class(T, MC), cpp_rc_part_gone(MC, Y, Ns), Ps = ['field \'', M, '\' ', Y]
    ;   arg(1, W, M), At = member(C, M), Ns = [], cpp_rc_data(C, M, T), ir_type_aka(T, TS), ( W = ref(_) -> Q = 'reference type' ; W = const(_), Q = 'const-qualified type' ), Ps = ['field \'', M, '\' of ', Q, ' \'', TS, '\' would not be initialized'] ).
cpp_rc_part_gone(B, Y, Ns) :- cpp_default_fault(B, F), !, ( F == none -> Y = 'has no default constructor', Ns = [] ; Y = 'has a deleted default constructor', ( F = deleted(_) -> Ns = [N], cpp_rc_marked(ctor, B, N) ; cpp_rc_gone_chain(B, Ns) ) ).
cpp_rc_part_gone(B, 'has a deleted destructor', [N]) :- cpp_dtor_fault(B, deleted), cpp_rc_marked(dtor, B, N).
%% the class's constructors, the implicit copy and move at the class's line after its written ones, and its templates last
cpp_rc_ctor_cands(C, Ms, Cs) :-
    findall(c(L, Ps, V), ( member(M, Ms), nonvar(M), ( M = ctor(L0, Qs, Ps9, _, _), cpp_out_shown(C, C, L0, Ps9, L, Ps) ; M = template(_, TPs, ctor(L, Qs, Ps0, _, _)), Ps = tm(TPs, Ps0) ), integer(L),   % (a constructor template among them, 1.6.207)
        ( cpp_ctor_va_q(Qs) -> V = true ; V = false ) ), Us), ( member(c(_, [P], _), Us), cpp_rc_copies(P, C, K1), K1 == ref -> I1 = [] ; I1 = [c(class, copy, false)] ),
    ( ( member(c(_, [P2], _), Us), cpp_rc_copies(P2, C, _) ; member(D, Ms), nonvar(D), functor(D, dtor, _) ; member(method(_, _, _, operator('='), _, _, _), Ms) ) -> I2 = [] ; I2 = [c(class, move, false)] ),
    ( Us == [], \+ '$cpp_udecl_ctor'(C) -> I3 = [c(class, default, false)] ; I3 = [] ), partition(cpp_rc_is_tm, Us, Tms, Us1), append([Us1, I1, I2, I3, Tms], Cs).
%% ... an argument that names a member of the class whose member calls, `void g() const { tr(s); }', as the class has it (1.6.214)
cpp_rc_in_class(As0, As) :- cpp_class_ctx(Cx), Cx \== none, member(A, As0), ck_sub_term(id(N), A), atom(N), \+ cpp_local(N), catch(cpp_data_member(Cx, N, _), _, fail), catch(cpp_unevaluated(cpp_exprs(Cx, As0, As1)), _, fail), !, As = As1.
cpp_rc_in_class(As, As).
%% ... in each form that a construction is written, `K(a)', `K{a}', `new K(a)', `(K)a', `static_cast<K>(a)' and a declaration's braces (1.6.214)
cpp_rc_made(ctor(As), _, As) :- !, is_list(As).
cpp_rc_made(braced_temp(call(id(C0), As)), C, As) :- !, C0 == C, is_list(As).
cpp_rc_made(call(id(C0), As), C, As) :- !, C0 == C, is_list(As).
cpp_rc_made(construct(base(_, [typedef(C0)]), As), C, As) :- !, C0 == C, is_list(As).
cpp_rc_made(new(T, As), C, As) :- !, is_list(As), cpp_rc_is_class(T, C).
cpp_rc_made(new_brace(T, As0), C, As) :- !, cpp_rc_is_class(T, C), ( As0 = init(Is) -> true ; Is = As0 ), is_list(Is), findall(V, ( member(I, Is), ( I = item([], V) -> true ; V = I ) ), As).
cpp_rc_made(new_default(T), C, []) :- !, cpp_rc_is_class(T, C).
cpp_rc_made(new_array(T, _), C, []) :- !, cpp_rc_is_class(T, C).
cpp_rc_made(cast(T, A), C, [A]) :- !, cpp_rc_is_class(T, C).
cpp_rc_made(ccast(_, T, A), C, [A]) :- !, cpp_rc_is_class(T, C).
cpp_rc_made(var(_, T, init(Is)), C, As) :- cpp_rc_is_class(T, C), findall(V, member(item([], V), Is), As), length(Is, K), length(As, K).
cpp_rc_is_class(T, C) :- ( T = base(_, [typedef(C0)]) ; T = base(_, [struct(C0, _)]) ; T = base(_, [class(C0, _)]) ), !, C0 == C.
cpp_rc_line_of(L0, LC, L) :- ( integer(L0), L0 > 0 -> L = L0 ; integer(LC), L = LC ).   % a closure's member's line is the lambda's
%% the one member call of a statement's expression: its member's name and its arguments
cpp_rc_member_call(X, M, As) :- nb_setval('$cpp_rc_cls', none), forall(( ck_sub_term(Y0, X), nonvar(Y0), Y0 = call(Z0, _), nonvar(Z0), ( Z0 = member(O, Mt), O1 = O ; Z0 = arrow(O, Mt), O1 = deref(O) ), cpp_rc_callee_name(Mt, M0), catch(cpp_class_of_type_of(O1, C0), _, fail) ), nb_setval('$cpp_rc_cls', c(M0, C0))), ( nb_getval('$cpp_rc_cls', none), ck_sub_term(Y5, X), nonvar(Y5), Y5 = call(Z5, _), nonvar(Z5), ( Z5 = scoped(P5, M5), cpp_rc_callee_name(M5, M6), catch(cpp_scope_class(P5, C5), _, fail) ; ( Z5 = id(M5) ; Z5 = tmpl(_, _), M5 = Z5 ; Z5 = arrow(O5, M5), ( O5 == id(this) ; O5 == this ) ), nonvar(M5), cpp_rc_callee_name(M5, M6), cpp_class_ctx(C5) ), atom(C5), C5 \== none -> nb_setval('$cpp_rc_cls', c(M6, C5)) ; true ),   % its object's class, where two have the member (1.6.214)
    findall(M1-As1, ( ck_sub_term(Y, X), nonvar(Y), Y = call(Z, As1), nonvar(Z), ( Z = member(_, M3) ; Z = arrow(_, M3) ; Z = scoped(_, M3) ), cpp_rc_callee_name(M3, M1) ), Cs), ( Cs = [M-As] -> true ; Cs == [], findall(M2-As2, ( ck_sub_term(Y2, X), nonvar(Y2), Y2 = call(Z2, As2), nonvar(Z2), ( Z2 = id(M3) ; Z2 = tmpl(_, _), M3 = Z2 ), nonvar(M3), cpp_rc_callee_name(M3, M2) ), [M-As]), \+ catch('$cpp_fn'(M, _, _, _, _), _, fail) ), is_list(As).   % ... a member function's own, `k("b")', where no function has the name
cpp_rc_callee_name(M, N) :- ( M = tmpl(N0, _) -> true ; N0 = M ), atom(N0), N = N0.   % ... with its arguments written, `s.m<int>()'
%% the program's class that declares member functions of the name, each with its line, its parameters and its ellipsis; none where two
%% classes do, or where a member template has the name
cpp_rc_methods(M, Cs) :- cpp_rc_cls(M, C0), !, \+ catch('$cpp_mt'(C0, M, _, _), _, fail), cpp_class(C0, cls(_, _, Ms0, _, _, _)), findall(c(L, Ps, V), ( member(method(L0, _, _, M, Ps0, V, _), Ms0), cpp_out_shown(C0, M, L0, Ps0, L, Ps) ), Cs), Cs = [_|_], \+ ( member(c(L2, _, _), Cs), \+ integer(L2) ).
cpp_rc_methods(M, Cs) :- findall(C, ( catch('$cpp_cls'(C, cls(_, _, Ms, _, _, _)), _, fail), \+ catch(cpp_lib_class(C), _, fail), is_list(Ms), \+ \+ member(method(_, _, _, M, _, _, _), Ms) ), Os), sort(Os, [C1]), \+ catch('$cpp_mt'(C1, M, _, _), _, fail),
    cpp_class(C1, cls(_, _, Ms1, _, _, _)), findall(c(L, Ps, V), ( member(method(L0, _, _, M, Ps0, V, _), Ms1), cpp_out_shown(C1, M, L0, Ps0, L, Ps) ), Cs), Cs = [_|_], \+ ( member(c(L2, _, _), Cs), \+ integer(L2) ).
cpp_rc_this_why(_, M, L, T) :- catch('$cpp_cls'(C, cls(_, _, Ms, _, _, _)), _, fail), is_list(Ms), member(method(L0, Qs, _, M, Ps, _, _), Ms), cpp_out_shown(C, M, L0, Ps, L, _), cpp_rc_obj_unfit(M, Qs, U), U \== const, !, atomic_list_concat(['expects an ', U, ' for object argument'], T).   % (1.6.281)
cpp_rc_this_why(X, M, L, T) :- catch('$cpp_cls'(C, cls(_, _, Ms, _, _, _)), _, fail), is_list(Ms), member(method(L0, Qs, _, M, Ps, _, _), Ms), cpp_out_shown(C, M, L0, Ps, L, _), !, \+ memberchk(const, Qs), \+ ( memberchk(explicit_this(_, _), Qs), \+ cpp_rc_obj_unfit(M, Qs, const) ), ( ck_sub_term(Y, X), nonvar(Y), Y = member(O, M), catch(ccl_type_of(O, OT), _, fail), nonvar(OT), catch(ccl_unref(OT, base(_, [typedef(TN)])), _, fail), TN \== C, ir_type_aka(base([], [typedef(TN)]), S) -> true ; dr_class_spelled(C, Cs), atomic_list_concat(['const ', Cs], S) ),
    atomic_list_concat(['\'this\' argument has type \'', S, '\', but method is not marked const'], T).   % (a typedef's name kept, 1.6.214)
%% ... and a member template's that is not const, of a const object whose arguments it deduces (1.6.280)
cpp_rc_this_tmpl(_, M, L, T) :- catch('$cpp_mt'(_, M, _, method(L, Qs, _, _, _, _, _)), _, fail), cpp_rc_obj_unfit(M, Qs, U), U \== const, !, atomic_list_concat(['candidate function template not viable: expects an ', U, ' for object argument'], T).
cpp_rc_this_tmpl(X, M, L, T) :- catch('$cpp_mt'(_, M, _, method(L, Qs, _, _, _, _, _)), _, fail), !, \+ memberchk(const, Qs),
    ( ck_sub_term(Y, X), nonvar(Y), ( Y = member(O, M1) ; Y = arrow(P, M1), O = deref(P) ), ( M1 == M ; nonvar(M1), M1 = tmpl(M, _) ), catch(cpp_src_words(cpp_arg_words(O, S0)), _, fail) -> ( sub_atom(S0, 0, _, _, 'const ') -> S = S0 ; atom_concat('const ', S0, S) ) ; cpp_class_ctx(C), atom(C), dr_class_spelled(C, Cs), atom_concat('const ', Cs, S) ),
    atomic_list_concat(['candidate function template not viable: \'this\' argument has type \'', S, '\', but method is not marked const'], T).
%% ... a member template with an explicit object parameter has the object for its first argument (1.6.281)
cpp_rc_xobj(M, tm(L, TPs, Ps, V), As, _, tm(L, TPs, [param(T, N)|Ps], V), [O|As], K) :- nb_current('$cpp_rc_obj', o(M0, _, O)), M0 == M, catch('$cpp_mt'(_, M, _, method(L, Qs, _, _, _, _, _)), _, fail), memberchk(explicit_this(N, T), Qs), !, length([O|As], K).
cpp_rc_xobj(_, C, As, K, C, As, K).
cpp_rc_xset(M) :- nb_current('$cpp_rc_obj', o(M0, _, _)), M0 == M, catch('$cpp_mt'(_, M, _, method(_, Qs, _, _, _, _, _)), _, fail), memberchk(explicit_this(_, _), Qs), !.
%% ... what the object of the refused call should have been
cpp_rc_obj_unfit(M, Qs, U) :- nb_current('$cpp_rc_obj', o(M0, Cat, O)), M0 == M, cpp_with_obj_expr(O, cpp_with_obj_cat(Cat, cpp_this_misfit(Qs, U))).
%% ... of the classes that declare it, the object's own or the base of it that has the name
cpp_rc_cls(M, C) :- nb_current('$cpp_rc_cls', c(M0, C0)), M0 == M, ( B = C0 ; catch(cpp_conv_base(C0, B), _, fail) ), ( catch('$cpp_mt'(B, M, _, _), _, fail) -> true ; catch(cpp_class(B, cls(_, _, Ms, _, _, _)), _, fail), is_list(Ms), \+ \+ member(method(_, _, _, M, _, _, _), Ms) ), !, \+ catch(cpp_lib_class(B), _, fail), C = B.
cpp_rc_methods_all(M, Cs) :- findall(C, ( ( catch('$cpp_cls'(C, cls(_, _, Ms, _, _, _)), _, fail), is_list(Ms), \+ \+ member(method(_, _, _, M, _, _, _), Ms) ; catch('$cpp_mt'(C, M, _, _), _, fail) ), \+ catch(cpp_lib_class(C), _, fail) ), Os), ( cpp_rc_cls(M, C1) -> true ; sort(Os, [C1]) ),
    ( catch(cpp_class(C1, cls(_, _, Ms1, _, _, _)), _, fail) -> findall(c(L, Ps, V), ( member(method(L0, _, _, M, Ps0, V, _), Ms1), cpp_out_shown(C1, M, L0, Ps0, L, Ps) ), Cs1) ; Cs1 = [] ),
    findall(tm(L2, TPs, Ps2, V2), ( catch('$cpp_mt'(C1, M, TPs, I2), _, fail), I2 = method(L2, _, _, _, Ps2, V2, _) ), Cs2), findall(x, catch('$cpp_mt'(C1, M, _, _), _, fail), Xs), length(Xs, NX), length(Cs2, NX), append(Cs1, Cs2, Cs), Cs = [_|_], \+ ( member(D, Cs), arg(1, D, L3), \+ integer(L3) ).
cpp_rc_callee_of(id(F0), F) :- F0 == F, !.
cpp_rc_callee_of(Z, F) :- ( Z = tmpl(F0, _) ; Z = id(tmpl(F0, _)) ; Z = scoped(_, tmpl(N, _)), atom(N), F0 = N ), cpp_rc_callee_of(id(F0), F), !.   % with its arguments written (1.6.214)
cpp_rc_callee_of(Z, F) :- ( Z = member(_, tmpl(N, _)) ; Z = arrow(_, tmpl(N, _)) ), !, N == F.
cpp_rc_callee_of(scoped(_, N), F) :- atom(N), ( N == F -> true ; atom_concat('.', N, N1), sub_atom(F, _, _, 0, N1) ).
%% ... a call's written arguments, `id<4>(o)': the parameters that they bind are gone from the pattern (1.6.214)
cpp_rc_given(scoped(_, Z), TPs0, Ps0, TPs, Ps) :- nonvar(Z), Z = tmpl(_, _), !, cpp_rc_given(Z, TPs0, Ps0, TPs, Ps).
cpp_rc_given(tmpl(_, As), TPs0, Ps0, TPs, Ps) :- As \== [], catch(( cpp_call_targs(As, As1), cpp_bind_explicit(TPs0, As1, B0), select(P-pack([E|Es]), B0, B), cpp_subst(Ps0, B, Ps1), cpp_rc_opened(Ps1, P, [E|Es], Ps) ), _, fail), findall(Q, ( member(Q, TPs0), \+ ( Q = tparam(_, N, _), memberchk(N-_, B) ) ), TPs), !.
cpp_rc_given(tmpl(_, As), TPs0, Ps0, TPs, Ps) :- As \== [], catch(( cpp_call_targs(As, As1), cpp_bind_explicit(TPs0, As1, B), cpp_subst(Ps0, B, Ps) ), _, fail), \+ ( member(tparam(K, KN, _), TPs0), K \== type, memberchk(KN-V, B), \+ cpp_is_type(V), \+ catch(ccl_const_eval(V, _), _, fail) ), findall(P, ( member(P, TPs0), \+ ( P = tparam(_, N, _), memberchk(N-_, B) ) ), TPs), !.
cpp_rc_given(_, TPs, Ps, TPs, Ps).
%% ... a constrained one's, whose arguments deduce a type that its constraint takes not (1.6.214): `candidate template ignored: constraints not satisfied [with T = S]' and why
cpp_rc_unsat(Z, TPs, Ps, As, L, T, Ns) :- memberchk(requires(_), TPs), ( Z = tmpl(_, Es0) -> cpp_call_targs(Es0, Es) ; Es = [] ), cpp_bind_explicit(TPs, Es, B0), cpp_explicit_skip(Ps, As, TPs, B0, PsD), cpp_deduce_args_checked(PsD, As, TPs, B0, B1), cpp_bind_defaults(TPs, B1, B2), cpp_vbinds_typed(TPs, B2, B),
    ( member(tparam(_, P0, _), TPs), \+ sub_atom(P0, 0, 2, _, '$A') -> H = line(L) ; H = abbr(L) ), cpp_unsat_notes(TPs, B, head(H), Ns), cpp_pf_fn_pairs(TPs, B, Ps, Prs), atomic_list_concat(Prs, ', ', BT), atomic_list_concat(['candidate template ignored: constraints not satisfied [with ', BT, ']'], T).
%% ... a pack's own given arguments stand before what is left of it, `V<int, T...>' (1.6.214)
cpp_rc_opened([pack(X)|R], P, Es, L) :- cpp_names_in(X, P), !, findall(Y, ( member(E, Es), cpp_subst(X, [P-E], Y) ), Ys), append(Ys, [pack(X)|R], L).
cpp_rc_opened(T, P, Es, T1) :- compound(T), !, T =.. [F|As0], findall(A, ( member(A0, As0), cpp_rc_opened(A0, P, Es, A) ), As), T1 =.. [F|As].
cpp_rc_opened(T, _, _, T).
%% why a template of parameters TPs and Ps takes not the arguments
%% ... whose written arguments it does not take (1.6.214, cpp_explicit_misfits/4)
cpp_rc_targs_why(X, F, TPs, T) :- findall(Es, ( ck_sub_term(Y, X), nonvar(Y), Y = call(Z, _), ( Z = tmpl(_, Es) ; Z = id(tmpl(_, Es)) ; Z = scoped(_, tmpl(_, Es)) ; Z = member(_, tmpl(_, Es)) ; Z = arrow(_, tmpl(_, Es)) ), cpp_rc_callee_of(Z, F) ), [TAs]), is_list(TAs), catch(cpp_explicit_misfits(TPs, TAs, How, P), _, fail), !,
    ( How == many -> atomic_list_concat(['candidate template ignored: substitution failure: too many template arguments for function template \'', F, '\''], T) ; How = kind(Wk), atomic_list_concat(['candidate template ignored: ', Wk, ' for template parameter \'', P, '\''], T) ).
%% why a template of parameters TPs and Ps takes not the arguments, a pack that two parameters deduce two ways first (1.6.214, cpp_pack_joined/4)
cpp_rc_tmpl_why(TPs, Ps, _, As, _, k(0, 5, 1), T) :- append(Ps1, [param(pack(PT), PN)], Ps), Ps1 = [_|_], length(Ps1, K), length(As1, K), append(As1, As2, As), catch(( cpp_deduce_args_checked(Ps1, As1, TPs, [], B1), cpp_deduce_args([param(pack(PT), PN)], As2, TPs, [], B2) ), _, fail),
    member(P-pack(Es2), B2), memberchk(P-pack(Es1), B1), \+ cpp_packs_agree(Es1, Es2), !, cpp_rc_pack_text(Es1, S1), cpp_rc_pack_text(Es2, S2), ( length(Es1, N), length(Es2, N) -> W = 'conflicting types' ; W = 'packs of different lengths' ),
    atomic_list_concat(['candidate template ignored: deduced ', W, ' for parameter \'', P, '\' (', S1, ' vs. ', S2, ')'], T).
cpp_rc_tmpl_why(TPs, Ps, _, As, _, k(0, 5, 2), T) :- catch(cpp_deduce_args(Ps, As, TPs, ['$explicit'-[]], B1), _, fail), selectchk('$explicit'-_, B1, B), cpp_ded_vtype(Ps, TPs, [], B, T2, T1), !, ir_type_text(T2, S2), ir_type_text(T1, S1),   % (1.6.294, cpp_ded_vtype/6)
    findall(X, ( member(tparam(type, P, _), TPs), memberchk(P-BT, B), ir_type_text(BT, BS), atomic_list_concat([P, ' = ', BS], X) ), Xs), ( Xs == [] -> Wh = '' ; atomic_list_concat(Xs, ', ', XS), atomic_list_concat([' [with ', XS, ']'], Wh) ),
    atomic_list_concat(['candidate template ignored: substitution failure', Wh, ': deduced non-type template argument does not have the same type as the corresponding template parameter (\'', S2, '\' vs \'', S1, '\')'], T).
cpp_rc_tmpl_why(TPs, Ps, V, As, N, S, T) :- \+ cpp_rc_pack_takes(Ps, As, _), cpp_rc_why_count(Ps, V, As, N, S, T0), !, TPs = TPs, atom_concat('candidate function template not viable: ', T0, T).
cpp_rc_tmpl_why(TPs, Ps, _, As, _, k(0, 5, Rk), T) :- cpp_rc_deduced(TPs, Ps, As, [], R), cpp_rc_rank(R, Rk),
    (   R = conflict(P, A, B) -> atomic_list_concat(['candidate template ignored: deduced conflicting types for parameter \'', P, '\' (\'', A, '\' vs. \'', B, '\')'], T)
    ;   R = shape(P, A) -> atomic_list_concat(['candidate template ignored: could not match \'', P, '\' against \'', A, '\''], T)
    ;   R = values(P, A, B) -> atomic_list_concat(['candidate template ignored: deduced conflicting values for parameter \'', P, '\' (', A, ' vs. ', B, ')'], T)
    ;   R = quals(P, A, B) -> atomic_list_concat(['candidate template ignored: cannot deduce a type for \'', P, '\' that would make \'', A, '\' equal \'', B, '\''], T)
    ;   R = ambiguous -> T = 'candidate template ignored: failed template argument deduction'
    ;   R = none(P) -> atomic_list_concat(['candidate template ignored: couldn\'t infer template argument \'', P, '\''], T) ).
%% ... AND ONE WHOSE OWN DECLARATION IS NOT VALID WITH THE ARGUMENTS IN IT ([temp.deduct.general]/8; 1.6.214, made from the declaration since 1.6.300): `candidate template ignored: substitution failure [with T = N]: no type
%% named 'type' in 'N''. The defaults of the parameters that nothing deduces come first, then the result's type and the parameters', the result last where it names a parameter of the function
cpp_rc_tmpl_why(TPs, Ps, _, As, _, k(0, 5, 2), T) :- \+ cpp_rc_deduced(TPs, Ps, As, [], _), catch(cpp_rc_sfail(TPs, Ps, As, B, M), _, fail), findall(X, ( member(tparam(K, P, _), TPs), atom(P), memberchk(P-A, B), ( K == type -> ir_type_aka(A, S) ; catch(ccl_const_eval(A, V), _, fail) -> S = V ; fail ), atomic_list_concat([P, ' = ', S], X) ), Xs), Xs \== [], !,
    atomic_list_concat(Xs, ', ', BS), atomic_list_concat(['candidate template ignored: substitution failure [with ', BS, ']: ', M], T).
%% ... and one whose parameters are all given or deduced, by an argument that its parameter takes not (1.6.214)
cpp_rc_tmpl_why(TPs, Ps, V, As, N, S, T) :- \+ cpp_rc_deduced(TPs, Ps, As, [], _), cpp_rc_all_bound(TPs, Ps, As, B), ( cpp_rc_pack_takes(Ps, As, K) -> catch(cpp_rc_unpacked(Ps, K, B, Ps1), _, fail) ; catch(cpp_subst(Ps, B, Ps1), _, fail) ), cpp_rc_why(Ps1, V, As, N, S, T0),
    (   T0 = disabled(_) -> T = T0   % (1.6.300)
    ;   sub_atom(T0, 0, _, _, 'expects an lvalue for '), nth1(I, Ps1, P1), nth1(I, As, A1), cpp_rc_arg_misfits(P1, A1), !, ( nth1(I, Ps, P0) -> true ; last(Ps, P0) ), cpp_rc_names_param_any(P0, TPs), cpp_del_binds(TPs, B, _, BS), BS \== '' -> atomic_list_concat(['candidate function [with ', BS, '] not viable: ', T0], T)   % ... a parameter that the deduction itself typed misfits after it, with what it deduced (1.6.219)
    ;   atom_concat('candidate function template not viable: ', T0, T) ).
cpp_rc_sfail(TPs, Ps, As, B, M) :- findall(P-A, ( nth1(I, Ps, P), nth1(I, As, A), cpp_rc_names_param_any(P, TPs), cpp_param_type_of(P, PT), \+ ( ck_sub_term(X, PT), nonvar(X), X = scoped(Pt, _), is_list(Pt), cpp_path_dependent(Pt, TPs) ) ), PAs), findall(P, member(P-_, PAs), Qs), findall(A, member(_-A, PAs), As1), cpp_deduce_args_checked(Qs, As1, TPs, [], B), B \== [],
    ( nb_current('$cpp_rc_tname', F-L) -> true ; true ), once(( catch('$cpp_tmpl'(F, TPs0, I0), _, fail), TPs0 == TPs, cpp_fn_item(I0, function(L, _, R, _, Ps0, _, _)), Ps0 == Ps )),
    (   member(tparam(K, P1, D), TPs), nonvar(D), D \== none, \+ memberchk(P1-_, B), cpp_subst(D, B, D1), ( K == type -> cpp_rc_bad_type(D1, M) ; cpp_is_type(D1) -> cpp_rc_bad_type(D1, M) ; \+ catch(cpp_requirement_holds(expr(D1)), error(not_lowered(_), _), fail), cpp_unsat_msg(D1, M) ) -> true
    ;   \+ ( member(tparam(_, P2, D2), TPs), \+ memberchk(P2-_, B), D2 == none ), findall(P3-D3, ( member(tparam(_, P3, D0), TPs), nonvar(D0), D0 \== none, \+ memberchk(P3-_, B), cpp_subst(D0, B, D3) ), B3), append(B, B3, B4), cpp_subst(f(R, Ps), B4, f(R1, Ps1)), findall(T1, ( member(P5, Ps1), cpp_param_type_of(P5, T1) ), Ts1),
        ( ck_sub_term(id(N), R), atom(N), member(P6, Ps), arg(2, P6, N1), N1 == N -> append(Ts1, [R1], Ts) ; Ts = [R1|Ts1] ), findall(param(T6, N6), ( member(P7, Ps1), cpp_param_type_of(P7, T6), arg(2, P7, N6), catch(cpp_type(T6, _), _, fail) ), Ps6), cpp_in_frame(( ccl_declare_params(Ps6), once(( member(T7, Ts), cpp_rc_bad_type(T7, M) )) )) ).
cpp_rc_bad_type(T, M) :- ck_sub_term(X, T), nonvar(X), ( X = decltype(E) ; X = typeof_expr(E) ), !, \+ catch(cpp_requirement_holds(expr(E)), error(not_lowered(_), _), fail), cpp_unsat_msg(E, M).
cpp_rc_bad_type(T, M) :- \+ catch(cpp_type(T, _), error(not_lowered(_), _), fail), cpp_unsat_type_msg(T, M).
%% ... a deduction's failure by clang's rank of it (1.6.280; RankDeductionFailure): a parameter that nothing gives, then two values for one, then what does not match
cpp_rc_rank(none(_), 0) :- !.
cpp_rc_rank(R, 1) :- functor(R, F, _), memberchk(F, [conflict, values, quals]), !.
cpp_rc_rank(_, 2).
cpp_rc_pack_text(Es, T) :- findall(S, ( member(E, Es), ir_type_aka(E, S) ), Ss), atomic_list_concat(Ss, ', ', S0), atomic_list_concat(['<', S0, '>'], T).
cpp_rc_all_bound([], _, _, []) :- !.
cpp_rc_all_bound(TPs, Ps0, As0, B) :- findall(P-A, ( nth1(I, Ps0, P), nth1(I, As0, A), cpp_rc_names_param_any(P, TPs) ), PAs), findall(P, member(P-_, PAs), Ps), findall(A, member(_-A, PAs), As1), ( cpp_rc_pack_takes(Ps0, As0, K), K > 1 -> length(As2, K), append(_, As2, As0), As2 = [_|As3], append(As1, As3, As) ; As = As1 ), catch(cpp_deduce_args_checked(Ps, As, TPs, [], B0), _, fail),
    findall(P-A, ( member(tparam(_, P, D), TPs), \+ memberchk(P-_, B0), nonvar(D), D \== none, catch(cpp_subst(D, B0, A), _, fail) ), B1), append(B0, B1, B), \+ ( member(tparam(_, P, _), TPs), \+ memberchk(P-_, B) ), !.   % ... a parameter that nothing deduces by its default (1.6.219)
%% ... a last pack's parameters, one an argument (1.6.219): `v(i, 2)' over `Ts &...xs' was `requires single argument 'xs', but 2 arguments were provided'
cpp_rc_pack_takes(Ps, As, K) :- append(Ps1, [param(pack(_), _)], Ps), length(Ps1, K1), length(As, N), N > K1, K is N - K1.
cpp_rc_unpacked([param(pack(PT), PN)], K, B, Ps) :- !, numlist(1, K, Is), findall(P, ( member(I, Is), findall(X-A, ( member(X-A0, B), ( A0 = pack(L) -> nth1(I, L, A) ; A = A0 ) ), BI), cpp_subst(param(PT, PN), BI, P) ), Ps).
cpp_rc_unpacked([P0|Ps0], K, B, [P|Ps]) :- cpp_subst(P0, B, P), cpp_rc_unpacked(Ps0, K, B, Ps).
%% ... the qualifiers of a call's deduction ([temp.deduct.call]/2, /3; 1.6.249): none at the top of a value's, and of a reference's the const that the argument has: `could not match
%% 'Vt<T>' against 'S'' of a `const Vt<T> &' and an S that is not const
cpp_rc_call_quals(no, P0, A0, P, A) :- !, cpp_rc_unqual_top(P0, P), cpp_rc_unqual_top(A0, A).
cpp_rc_call_quals(_, base(Q, S), A, base(Q1, S), A) :- is_list(Q), memberchk(const, Q), \+ cpp_list_const(A), !, ccl_delete_one(Q, const, Q1).
cpp_rc_call_quals(_, ptr(Q, X), A, ptr(Q1, X), A) :- is_list(Q), memberchk(const, Q), \+ cpp_list_const(A), !, ccl_delete_one(Q, const, Q1).   % ... of a pointer and of an array's elements too (1.6.280): 'T[3]' of a `const T (&a)[3]'
cpp_rc_call_quals(_, arr(N, base(Q, S)), A, arr(N, base(Q1, S)), A) :- is_list(Q), memberchk(const, Q), \+ cpp_list_const(A), !, ccl_delete_one(Q, const, Q1).
cpp_rc_call_quals(_, P, A, P, A).
%% what the arguments deduce, by the forms T, T &, const T & and a pointer to a deduced type: the first conflict, the first argument that
%% is no pointer for one, the first parameter that none names; fails where another form is among them, or where all is deduced
cpp_rc_deduced(TPs, [], [], B, none(P)) :- member(tparam(_, P, none), TPs), atom(P), \+ memberchk(P-_, B), !.
cpp_rc_deduced(TPs, [P|Ps], [A|As], B, R) :- nonvar(A), A = init(_), !, cpp_param_type_of(P, T0), ccl_unref(T0, T), \+ T = arr(_, _), cpp_rc_deduced(TPs, Ps, As, B, R).   % a braced list deduces nothing ([temp.deduct.call]/1; 1.6.250)
cpp_rc_deduced(TPs, [P|Ps], [A|As], B0, R) :- cpp_param_type_of(P, PT0), ( ( PT0 = ref(_, PT1) ; PT0 = rref(_, PT1), ( PT1 = arr(_, _) ; PT1 = ptr(_, _) ; PT1 = fn(_, _, _) ) ) -> Rf = yes ; PT0 = rref(_, _) -> !, fail ; PT1 = PT0, Rf = no ), catch(( ( cpp_string_literal(A, AT0) -> true ; cpp_arg_type(A, AT0) ), ccl_unref(AT0, AT1) ), _, fail), ( Rf == no, catch(ccl_resolve_type(AT1, arr(_, E)), _, fail) -> AT2 = ptr([], E) ; AT2 = AT1 ), cpp_rc_call_quals(Rf, PT1, AT2, PT2, AT),
    cpp_rc_deduce1(TPs, PT2, AT, B0, B, R0), ( nonvar(R0) -> R = R0, ( R0 = shape(_, _) -> true ; true ) ; cpp_rc_deduced(TPs, Ps, As, B, R) ).
%% ... the types as the program wrote them, `'SP' (aka 'S *')', beside the texts that are compared (1.6.214)
cpp_rc_disp_note(T, TA, AT, Q) :- ( nb_current('$cpp_rc_inptr', Qi), is_list(Qi) -> ( AT = base(QA, S), is_list(QA), is_list(Q) -> subtract(QA, Q, QB), AT1 = base(QB, S) ; AT1 = AT ) ; cpp_rc_unqual_top(AT, AT1) ), ( catch(ir_type_aka(AT1, D0), _, fail), atom(D0), cpp_ctx_short(D0, D) -> true ; D = TA ),
    ( nb_current('$cpp_rc_disps', Ds) -> true ; Ds = [] ), ( catch(ccl_type_canon(AT1, K), _, fail) -> true ; K = TA ), b_setval('$cpp_rc_disps', [k(T, TA, D, K)|Ds]).
cpp_rc_disp(T, TA, D) :- ( nb_current('$cpp_rc_disps', Ds), is_list(Ds), findall(D0, member(k(T, TA, D0, _), Ds), Xs), last(Xs, D) -> true ; D = TA ).
%% ... two spellings of one type are the type that both name, `mx(p, &s, 1)' of an SP and an `S *' (clang's getCommonSugaredType)
cpp_rc_disp_join(T, TB, TA) :- nb_current('$cpp_rc_disps', Ds), Ds = [k(T, TA, D2, _)|_], cpp_rc_disp(T, TB, D1), D1 \== D2, !, ( \+ sub_atom(D2, _, _, _, '\' (aka \'') -> D = D2 ; sub_atom(D1, B, 8, _, '\' (aka \'') -> B1 is B + 8, sub_atom(D1, B1, _, 0, D) ; D = D1 ), append(Ds, [k(T, TB, D, none)], Ds1), b_setval('$cpp_rc_disps', Ds1).
cpp_rc_disp_join(_, _, _).
cpp_rc_disp_same(T, TA, TB) :- nb_current('$cpp_rc_disps', Ds), is_list(Ds), memberchk(k(T, TA, _, K), Ds), memberchk(k(T, TB, _, K), Ds), !.
cpp_rc_deduce1(TPs, PT, AT, B0, B, R) :-
    (   PT = base(Q, [typedef(T)]), memberchk(tparam(_, T, _), TPs) -> ( is_list(Q), \+ ( member(W, Q), W \== const ) ), ( Q = [_|_], AT = arr(_, _) -> cpp_strip_quals(AT, _, AT9) ; AT9 = AT ), cpp_rc_plain_text(AT9, TA9), ( nb_current('$cpp_rc_inptr', Qi), is_list(Qi), AT9 = base(QA, _), memberchk(const, QA), \+ memberchk(const, Q) -> atom_concat('const ', TA9, TA) ; TA = TA9 ), cpp_rc_disp_note(T, TA, AT9, Q),   % (a pointee's const is the parameter's, 1.6.214)
        (   memberchk(T-TB, B0) -> B = B0, ( ( TA == TB ; cpp_rc_disp_same(T, TA, TB) ) -> cpp_rc_disp_join(T, TB, TA) ; ( cpp_rc_said_text(TA), cpp_rc_said_text(TB) ; cpp_rc_bounds(TA, NA), cpp_rc_bounds(TB, NB), NA \== NB ) -> cpp_rc_disp(T, TB, TBd), cpp_rc_disp(T, TA, TAd), R = conflict(T, TBd, TAd) ) ; B = [T-TA|B0] )
    ;   PT = ptr(_, P1), cpp_rc_names_param(P1, TPs) -> catch(ccl_resolve_type(AT, RA), _, fail),
        (   RA = ptr(_, A1) -> b_setval('$cpp_rc_inptr', []), cpp_rc_deduce1(TPs, P1, A1, B0, B, R), b_setval('$cpp_rc_inptr', no), ( nonvar(R), R = shape(_, _) -> fail ; true ) ; ( ccl_is_arith(RA) ; RA = base(_, [_]) ), B = B0, cpp_rc_pattern_text(PT, TP), ir_type_aka(AT, TA0), cpp_ctx_short(TA0, TA), R = shape(TP, TA) )
    ;   ( PT = arr(_, _) ; PT = fn(_, _, _) ), cpp_rc_names_param_any(PT, TPs), catch(ccl_resolve_type(AT, RA), _, fail), ( ccl_is_arith(RA) ; RA = base(_, [_]) ; RA = ptr(_, _) ) -> B = B0, cpp_rc_pattern_text(PT, TP), ir_type_aka(AT, TA0), cpp_ctx_short(TA0, TA), R = shape(TP, TA)   % an array's and a function's reference (1.6.280): `could not match 'T[2]' against 'int''
    ;   PT = base(_, [typedef(tmpl(C, Sub))]), atom(C), cpp_rc_names_param_any(Sub, TPs), \+ cpp_alias_template(C) -> cpp_rc_deduce_inst(C, Sub, PT, AT, TPs, B0, B, R)
    ;   \+ cpp_rc_names_param(PT, TPs), B = B0 ).
%% ... a template-id of the parameters, `Box<T>', `Leaf<I, T>' (1.6.214): an object of no instance of it, `could not match 'Box<T>' against 'int'', of
%% another template's instance by the two names alone, `could not match 'Leaf' against 'Box'', and two bases that fit, `failed template argument deduction'
cpp_rc_deduce_inst(C, Sub, PT, AT, TPs, B0, B, R) :-
    (   cpp_instance_of(AT, C1, As1), C1 == C, nth1(I, Sub, P1), nth1(I, As1, A1), cpp_is_type(P1), cpp_is_type(A1), cpp_rc_inner(TPs, P1, A1, R1) -> R = R1, B = B0
    ;   cpp_instance_of(AT, C1, As1), C1 == C, nth1(I, Sub, P1), nth1(I, As1, A1), cpp_is_type(P1), cpp_is_type(A1), P1 = ptr(_, _), cpp_rc_inner(TPs, P1, A1, R1) -> R = R1, B = B0
    ;   append(Fr, [pack(P1)], Sub), cpp_is_type(P1), cpp_instance_of(AT, C1, As1), C1 == C, length(Fr, K), length(Fr1, K), append(Fr1, As2, As1), member(A1, As2), cpp_is_type(A1), cpp_rc_inner(TPs, P1, A1, R1) -> R = R1, B = B0   % an expansion of a pattern (1.6.214)
    ;   catch(cpp_match(PT, AT, TPs, [], B1), _, fail) -> cpp_rc_binds_join(B1, B0, B, R)
    ;   B = B0, catch(cpp_base_twice(AT, C, none, none, Sub, TPs, []), _, fail) -> R = ambiguous
    ;   B = B0, ( cpp_instance_of(AT, C2, _), C2 \== C -> cpp_rc_bare(C, S1), cpp_rc_bare(C2, S2), R = shape(S1, S2) ; cpp_rc_pattern_text(PT, TP), ir_type_aka(AT, TA0), cpp_ctx_short(TA0, TA), R = shape(TP, TA) ) ).
%% ... inside a template-id, where the types must be the same: another type of its own, `could not match 'int' against 'long'', no instance for a nested
%% template-id, its parameters by their places, and a parameter whose qualifiers the argument has not
cpp_rc_inner(TPs, P, A, shape(S1, S2)) :- \+ cpp_rc_names_param_any(P, TPs), !, cpp_targ_fixed_differs(P, A, TPs), cpp_rc_pattern_text(P, S1), ir_type_aka(A, S2).
cpp_rc_inner(TPs, base(_, [typedef(tmpl(C, Sub))]), A, shape(S1, S2)) :- !, \+ ( cpp_instance_of(A, C1, _), C1 == C ), findall(N-id(M), ( nth0(I, TPs, tparam(_, N, _)), atom_concat('type-parameter-0-', I, M) ), Ms),
    findall(X1, ( member(X, Sub), ( X = base(_, [typedef(N1)]) -> true ; X = id(N1) ), ( memberchk(N1-M1, Ms) -> X1 = M1 ; X1 = X ) ), Sub1), length(Sub, K), length(Sub1, K), cpp_rc_pattern_text(base([], [typedef(tmpl(C, Sub1))]), S1), ir_type_aka(A, S2).
cpp_rc_inner(TPs, P, A, R) :- ( P = ptr(_, X), Y = ptr(_, A1) ; P = ref(_, X), Y = ref(_, A1) ; P = rref(_, X), Y = rref(_, A1) ), !,   % a pointer, a reference: of its kind alone (1.6.214)
    ( catch(ccl_resolve_type(A, Y), _, fail) -> cpp_rc_inner(TPs, X, A1, R) ; cpp_rc_placed(P, TPs, P1), cpp_rc_pattern_text(P1, S1), ir_type_aka(A, S2), R = shape(S1, S2) ).
cpp_rc_inner(TPs, base(Q, [typedef(N)]), A, quals(N, S1, S2)) :- is_list(Q), memberchk(const, Q), memberchk(tparam(K, N, _), TPs), memberchk(K, [type, pack]), \+ cpp_type_const(A), atom_concat('const ', N, S1), ir_type_aka(A, S2).
%% ... a type's words with the parameters by their places
cpp_rc_placed(typedef(N), TPs, typedef(M)) :- atom(N), nth0(I, TPs, tparam(_, N1, _)), N1 == N, !, atom_concat('type-parameter-0-', I, M).
cpp_rc_placed(T, TPs, T1) :- compound(T), !, T =.. [F|As], findall(B, ( member(A, As), cpp_rc_placed(A, TPs, B) ), Bs), T1 =.. [F|Bs].
cpp_rc_placed(T, _, T).
cpp_rc_binds_join([], B, B, _).
cpp_rc_binds_join([P-X|Bs], B0, B, R) :- ( cpp_is_type(X) -> cpp_rc_plain_text(X, S) ; catch(ccl_const_eval(X, V), _, fail), integer(V) -> S = V ; S = X ), ( memberchk(P-S0, B0) -> ( S0 == S -> cpp_rc_binds_join(Bs, B0, B, R) ; atom(S), atom(S0), R = conflict(P, S0, S), B = B0 ; integer(S), integer(S0), R = values(P, S0, S), B = B0 ) ; cpp_rc_binds_join(Bs, [P-S|B0], B, R) ).
cpp_rc_bare(C, S) :- ( atom(C), findall(K, sub_atom(C, K, 1, _, '.'), Ks), Ks \== [] -> last(Ks, K1), K2 is K1 + 1, sub_atom(C, K2, _, 0, S) ; S = C ).
cpp_rc_names_param_any(T, TPs) :- ck_sub_term(X, T), nonvar(X), ( X = typedef(P) ; X = id(P) ), memberchk(tparam(_, P, _), TPs), !.
cpp_rc_pattern_text(base(Q, [typedef(tmpl(C, As))]), T) :- !, findall(S, ( member(A, As), cpp_rc_targ_text(A, S) ), Ss), atomic_list_concat(Ss, ', ', S0), ( is_list(Q), memberchk(const, Q) -> K = 'const ' ; K = '' ), atomic_list_concat([K, C, '<', S0, '>'], T).
cpp_rc_pattern_text(ptr(Q, X), T) :- \+ X = fn(_, _, _), \+ X = arr(_, _), cpp_rc_pattern_text(X, S), ( sub_atom(S, _, 1, 0, '*') -> atom_concat(S, '*', T0) ; atom_concat(S, ' *', T0) ), ( is_list(Q), memberchk(const, Q) -> atom_concat(T0, 'const', T) ; T = T0 ), !.
cpp_rc_pattern_text(P, T) :- ( P = ref(_, X), S = '&' ; P = rref(_, X), S = '&&' ), X \= arr(_, _), X \= fn(_, _, _), !, cpp_rc_pattern_text(X, S0), ( ( sub_atom(S0, _, 1, 0, '*') ; sub_atom(S0, _, 1, 0, ']') ) -> atom_concat(S0, S, T) ; atomic_list_concat([S0, ' ', S], T) ).
cpp_rc_pattern_text(PT, T) :- ir_type_text(PT, T).
cpp_rc_targ_text(pack(A), T) :- !, cpp_rc_targ_text(A, T0), atom_concat(T0, '...', T).
cpp_rc_targ_text(id(N), N) :- !.
cpp_rc_targ_text(A, T) :- cpp_is_type(A), !, cpp_rc_pattern_text(A, T).
cpp_rc_targ_text(A, V) :- ccl_const_eval(A, V).
%% ... and two arrays of other bounds, or an array and what is none, for a reference parameter: `same("ab", "abc")' (1.6.214)
cpp_rc_bounds(T, S) :- ( sub_atom(T, I, 1, _, '[') -> sub_atom(T, I, _, 0, S) ; S = '' ).
cpp_rc_names_param(T, TPs) :- ck_sub_term(X, T), nonvar(X), X = typedef(P), memberchk(tparam(_, P, _), TPs), !.
cpp_rc_plain_text(T0, S) :- cpp_rc_unqual_top(T0, T1), ( T1 = base(_, _), catch(ccl_resolve_type(T1, R), _, fail), ccl_is_arith(R), \+ R = base(_, [enum(_, _)]) -> cpp_rc_unqual_top(R, T) ; T = T1 ), ir_type_text(T, S).
cpp_rc_unqual_top(base(Q, S), base(Q1, S)) :- is_list(Q), !, findall(W, ( member(W, Q), \+ memberchk(W, [const, volatile, constexpr, static, extern, inline]), \+ W = gattr(_) ), Q1).
cpp_rc_unqual_top(ptr(_, T), ptr([], T)) :- !.
cpp_rc_unqual_top(T, T).
cpp_rc_said_text(T) :- atom(T), ( cpp_rc_arith_text(T) -> true ; T == 'std::nullptr_t' -> true ; catch('$cpp_cls'(T, _), _, fail) -> true ; catch(ccl_tag(T, Ms), _, fail), is_list(Ms) -> true ; atom_concat('const ', T1, T), cpp_rc_arith_text(T1) -> true ; ( sub_atom(T, _, _, 0, '*') -> true ; ( atom_concat('const ', T2, T) -> true ; T2 = T ), ( catch(ccl_tag(T2, _), _, fail) -> true ; catch(ccl_typedef_of(T2, _), _, fail) ) ) -> \+ ( member(C, ['.', '(', '$']), sub_atom(T, _, _, _, C) ) ; \+ sub_atom(T, _, _, _, '.'), \+ sub_atom(T, _, _, _, '('), sub_atom(T, _, _, 0, '>') ).   % ... a class template's instance too (1.6.214)
cpp_rc_arith_text(T) :- memberchk(T, [bool, char, 'signed char', 'unsigned char', short, 'unsigned short', int, 'unsigned int', long, 'unsigned long', 'long long', 'unsigned long long', float, double, 'long double', wchar_t, char8_t, char16_t, char32_t]).
cpp_rc_arg_misfits(P, A) :- ( catch(cpp_arg_misfit_word(P, A, _), _, fail) -> true ; cpp_rc_plain_misfit(P, A, _) ), !.
%% a class of the program's whose constructors each take none or two values and more, and which has both implicit copies
cpp_rc_no_one_ctor(C) :- atom(C), \+ cpp_lib_class(C), \+ catch('$cpp_mt'(C, ctor, _, _), _, fail), cpp_class(C, cls(_, _, Ms, _, _, _)), \+ ( member(M, Ms), nonvar(M), ( M = ctor(_, Qs, Ps, _, _), ( cpp_ctor_va_q(Qs) ; cpp_arity_fits(Ps, 1) ) ; M = dtor(_, _, _) ; M = method(_, _, _, operator('='), _, _, _) ) ).
%% the implicit constructors' notes of a plain record that no value makes
cpp_rc_made_notes(P, A, C, [c(class, copy, T1), c(class, move, T2)]) :- cpp_param_type_of(P, PT0), catch(cpp_type(PT0, PT), _, fail), ( cpp_class_of_type(PT, C) -> cpp_rc_no_one_ctor(C) ; catch(ccl_resolve_type(PT, base(_, [S])), _, fail), compound(S), S =.. [K, C, _], memberchk(K, [struct, union]), atom(C), C \== anon ),
    cpp_rc_arg_word(A, B), atomic_list_concat(['no known conversion from \'', B, '\' to \'const ', C, ' &\' for 1st argument'], T1), atomic_list_concat(['no known conversion from \'', B, '\' to \'', C, ' &&\' for 1st argument'], T2).
cpp_rc_gone(C0, K, [n(CN, P, T)|Ns]) :- K < 6, ( catch('$cpp_cls'(C0, _), _, fail) -> Ck = C0, C = C0 ; '$cpp_cls'(Ck, _), \+ catch('$cpp_lib'(Ck), _, fail), dr_class_spelled(Ck, C0) -> C = C0 ; Ck = C0, C = C0 ), ( catch('$cpp_inst'(Ck, inst(CN, _)), _, fail), atom(CN) -> true ; CN = C ), cpp_rc_gone_why(Ck, W, Data),   % (an instance by its template's name, 1.6.214)
    K1 is K + 1, atomic_list_concat(['default constructor of \'', C, '\' is implicitly deleted because '], H),
    (   ( W = member(N) ; W = const(N) ), memberchk(member(MT, N, _), Data), cpp_part_class(MT, MC), ( W = member(_) -> true ; cpp_default_fault(MC, _) ) -> P = N, cpp_rc_gone_part(MC, K1, X, Ns), atomic_list_concat([H, 'field \'', N, '\' ', X], T)
    ;   W = member(N), memberchk(member(MT, N, _), Data), cpp_part_struct(MT, _), catch(ccl_resolve_type(MT, base(_, [struct(ST, _)])), _, fail), atom(ST), ST \== anon -> P = N, X = 'has a deleted default constructor', ( cpp_rc_gone(ST, K1, Ns) -> true ; Ns = [] ), atomic_list_concat([H, 'field \'', N, '\' ', X], T)   % ... of a plain struct (1.6.214)
    ;   W = base(B), \+ sub_atom(B, _, _, _, '.') -> P = class, cpp_rc_gone_part(B, K1, X, Ns), atomic_list_concat([H, 'base class \'', B, '\' ', X], T)
    ;   ( W = ref(N), Q = reference ; W = const(N), Q = 'const-qualified' ), memberchk(member(MT, N, _), Data), ir_type_aka(MT, S), P = N, Ns = [], atomic_list_concat([H, 'field \'', N, '\' of ', Q, ' type \'', S, '\' would not be initialized'], T) ).
%% the class of an object's type as the words have it, `const X[2]'
cpp_rc_noted(A0) :- atom(A0), ( nb_current('$cpp_line', L) -> true ; L = 0 ), catch('$cpp_del_note'(_, S, L1, _), _, fail), ( S == A0 -> true ; L1 == L ), !.   % ... noted where it is asked (1.6.214, cpp_del_note/3)
cpp_rc_bare_class(A0, A) :- atom(A0), ( atom_concat('const ', A1, A0) -> true ; A1 = A0 ), A = A1.
cpp_rc_gone_why(C, W, Data) :- catch('$cpp_cls'(C, _), _, fail), !, cpp_default_fault(C, implicit(W)), cpp_class(C, cls(_, Data, _, _, _, _)).
cpp_rc_gone_part(C, _, 'has a deleted default constructor', [del(C, ctor)]) :- cpp_default_fault(C, deleted(_)), !.
cpp_rc_gone_part(C, _, 'has a deleted destructor', [del(C, dtor)]) :- \+ cpp_default_fault(C, _), cpp_dtor_fault(C, deleted), !.
cpp_rc_gone_part(C, K, X, Ns) :- ( ( cpp_default_fault(C, none) ; cpp_lib_default_none(C) ) -> X = 'has no default constructor', Ns = [] ; cpp_default_fault(C, implicit(_)) -> X = 'has a deleted default constructor', cpp_rc_gone(C, K, Ns)
    ; \+ cpp_default_fault(C, _), cpp_default_hidden(C, 0) -> X = 'has an inaccessible default constructor', Ns = []
    ; \+ cpp_default_fault(C, _), \+ cpp_dtor_fault(C, _), cpp_dtor_hidden(C, 0), X = 'has an inaccessible destructor', Ns = [] ).
cpp_rc_copies(P, C, K) :- cpp_param_type_of(P, T), ( T = ref(_, T1), K = ref ; T = rref(_, T1), K = rref ), T1 = base(_, [X]), ( X = typedef(C) ; X = class(C, none) ; X = struct(C, none) ), !.
cpp_rc_is_tm(c(_, Ps, _)) :- compound(Ps), Ps = tm(_, _).
cpp_rc_ctor_why(K, _, _, _, N, k(1, D, O), T) :- memberchk(K, [copy, move]), N =\= 1, !, ( N < 1 -> D = 1, O = 1 ; D is N - 1, O = 0 ), atomic_list_concat(['requires 1 argument, but ', N, ' were provided'], T).
cpp_rc_ctor_why(K, C, _, [A], _, k(0, 1, 0), T) :- memberchk(K, [copy, move]), nonvar(A), A = init(_), !, ( K == copy -> R = 'const ' ; R = '' ), atomic_list_concat(['cannot convert initializer list argument to \'', R, C, '\''], T).   % a braced list's (1.6.250)
cpp_rc_ctor_why(K, C, _, [A], _, k(0, 1, 0), T) :- memberchk(K, [copy, move]), !, cpp_rc_arg_word(A, B), ( K == copy -> R = 'const ' ; R = '' ), atomic_list_concat(['no known conversion from \'', B, '\' to \'', R, C, '\' for 1st argument'], T).
cpp_rc_ctor_why(default, _, _, _, N, k(1, N, 2), T) :- !, ( N =:= 1 -> Be = was ; Be = were ), atomic_list_concat(['requires 0 arguments, but ', N, ' ', Be, ' provided'], T).
cpp_rc_ctor_why(Ps, _, V, As, N, S, T) :- cpp_rc_why(Ps, V, As, N, S, T).
%% the one braced list of the statement that has the count of arguments that was refused (1.6.196): `P p = {1, 2};', `return {1, 2};'
cpp_rc_braced_args(X, C, N, As) :- integer(N), findall(As0, ( ck_sub_term(Y, X), nonvar(Y), ( Y = init(Is), is_list(Is), findall(V, member(item([], V), Is), As0) ; Y = braced_temp(call(_, As0)), is_list(As0) ; Y = new_brace(_, As0), is_list(As0) ), length(As0, N) ), Ls0), sort(Ls0, [As|Ls]),
    ( Ls == [] -> true ; N > 1, \+ '$cpp_udecl_ctor'(C) ), !.   % ... several lists of the count say one thing of the implicit constructors
%% an argument's type in clang's words, a string literal's its array
cpp_rc_arg_word(A, B) :- A = str(_), catch(ccl_literal_bytes(A, N), _, fail), !, atomic_list_concat(['const char[', N, ']'], B).
cpp_rc_arg_word(A, B) :- catch(( cpp_arg_type(A, AT0), ccl_unref(AT0, AT), ir_type_aka(AT, B0) ), _, fail), cpp_ctx_short(B0, B).
%% ... one that a namespace around the expression declares
cpp_rc_op_seen(F, K) :- ( catch('$cpp_op_ns'(F, K, NP), _, fail), NP \== [] -> nb_current('$cpp_ns_at', At), cpp_ns_named_path(At, Cur), append(NP, _, Cur) ; true ), !.
%% ... a parameter's class of the operator's own namespace is written there with no scope
cpp_rc_in_ns(F, K, T0, T) :- ( catch('$cpp_op_ns'(F, K, NP), _, fail), NP = [_|_], atomic_list_concat(NP, '::', S), atomic_list_concat([' to \'', S, '::'], X), atomic_list_concat([A, B], X, T0) -> atomic_list_concat([A, ' to \'', B], T) ; T = T0 ).
cpp_rc_once([], _, []).
cpp_rc_once([K-C|Cs], Seen, Out) :- ( memberchk(K, Seen) -> Out = Out1 ; Out = [K-C|Out1] ), cpp_rc_once(Cs, [K|Seen], Out1).
cpp_rc_why(Ps, V, As, N, S, T) :- cpp_rc_why_count(Ps, V, As, N, S, T), !.
cpp_rc_why(Ps, _, As, _, k(0, D, Wn), T) :- cpp_rc_why_arg(Ps, As, 1, T), cpp_note_wins(Ps, As, Wn), ( sub_atom(T, _, _, _, ' argument; ') -> D = 0 ; D = 1 ).   % ... those that a `&' or a `*' would mend first (1.6.214; clang's CompareOverloadCandidatesForDisplay, the count of the fixes)
cpp_rc_why(Ps, _, As, _, k(0, 1, 0), disabled(M)) :- ccl_enif_of(Ps, Es), ccl_enif_miss(Es, Ps, As, M), \+ cpp_rc_why_arg(Ps, As, 1, _), !.   % clang's enable_if (1.6.196)
cpp_rc_why_text(T0, T) :- ( T0 = disabled(_) -> T = T0 ; atom_concat('candidate function not viable: ', T0, T) ).   % a disabled candidate's words are its own (1.6.196, dr_en_cand/2)
cpp_rc_why_count(Ps, V, _, N, k(1, D, O), T) :- length(Ps, Max), findall(x, ( member(P, Ps), \+ P = param(_, _, _) ), Xs), length(Xs, Min), ( N < Min -> D is Min - N, O = 1 ; N > Max, V \== true, D is N - Max, O = 0 ), !,   % of one distance, those of too many arguments first (1.6.207)
    (   N < Min -> ( ( Min < Max ; V == true ) -> M = 'at least ' ; M = '' ), R = Min ; ( Min < Max -> M = 'at most ' ; M = '' ), R = Max ), ( N =:= 1 -> Be = was ; Be = were ),
    (   R =:= 1, Ps = [P1|_], ( P1 = param(_, PN) ; P1 = param(_, PN, _) ), atom(PN), PN \== none, PN \== anon, \+ sub_atom(PN, 0, 1, _, '$') -> ( M == 'at least ' -> M1 = 'at least' ; M == 'at most ' -> M1 = 'at most single' ; M1 = single ), ( N =:= 0 -> C = no ; C = N ), atomic_list_concat(['requires ', M1, ' argument \'', PN, '\', but ', C, ' arguments were provided'], T)
    ;   ( R =:= 1 -> S = '' ; S = s ), atomic_list_concat(['requires ', M, R, ' argument', S, ', but ', N, ' ', Be, ' provided'], T) ).
cpp_rc_why_arg([P|_], [A|_], I, T) :- cpp_braced_scalar_arg(P, A, X), cpp_braced_scalar_words(P, X, _), !, cpp_rc_why_arg([P], [X], I, T).   % ... a scalar's in braces (1.6.214)
cpp_rc_why_arg([P|_], [A|_], _, T) :- cpp_list_misfit([P], [A], PT, _), !, ir_type_aka(PT, R), atomic_list_concat(['cannot convert initializer list argument to \'', R, '\''], T).
cpp_rc_why_arg([P|_], [A|_], I, T) :- catch(cpp_cand_bad([P], [A], I, call, none, fn, T, _), _, fail), !.   % the overloads' own test and words (1.6.214): an lvalue reference's misfit, a class that nothing makes
cpp_rc_why_arg([P|Ps], [A|As], I, T) :- ( A \== nullptr, catch(cpp_arg_misfit_word(P, A, W), _, fail) -> cpp_rc_why_words(W, A, I, T) ; cpp_rc_plain_misfit(P, A, W) -> cpp_rc_why_words(W, A, I, T) ; A == nullptr, catch(cpp_arg_misfit_word(P, A, W), _, fail) -> cpp_rc_why_words(W, A, I, T) ; I1 is I + 1, cpp_rc_why_arg(Ps, As, I1, T) ).
cpp_rc_why_words(lvalue, _, I, T) :- !, cpp_rc_ordinal(I, O), atomic_list_concat(['expects an lvalue for ', O, ' argument'], T).
cpp_rc_why_words(W, A, I, T) :- ( W = cpp_no_conversion(_, B0, R) ; W = param_mismatch(R, _, B0) ; W = fn_mismatch(_, R, _, B0, _) ; W = nx_mismatch(_, R, _, B0) ), ( A = str(_), cpp_rc_arg_word(A, B1) -> B = B1 ; B = B0 ), cpp_rc_ordinal(I, O), ( cpp_rc_const_lost(B, R) -> atomic_list_concat([O, ' argument (\'', B, '\') would lose const qualifier'], T) ; cpp_rc_inc_source(B) -> atomic_list_concat(['cannot convert argument of incomplete type \'', B, '\' to \'', R, '\' for ', O, ' argument'], T) ; cpp_rc_fix_word(A, B, R, Fx), atomic_list_concat(['no known conversion from \'', B, '\' to \'', R, '\' for ', O, ' argument', Fx], T) ).
%% ... a number for a pointer and a pointer for a number, whose words the call's own rules do not need
%% ... a pointer to void or to a class that is declared alone (1.6.214; clang's note_ovl_candidate_bad_conv_incomplete)
cpp_rc_inc_source(B) :- atom(B), atom_concat(P0, ' *', B), ( member(Q, ['const volatile ', 'const ', 'volatile ']), atom_concat(Q, P1, P0) -> P = P1 ; P = P0 ), ( P == void -> true ; ( member(K, ['struct ', 'class ', 'union ']), atom_concat(K, N, P) -> true ; N = P ), catch(ir_cpp_incomplete_name(N), _, fail) ), !.
cpp_rc_plain_misfit(P, A, lvalue) :- cpp_param_type_of(P, PT0), catch(cpp_type(PT0, PT1), _, fail), PT1 = ref(_, T), \+ catch(cpp_type_const(T), _, fail), \+ catch(cpp_arg_lvalue(A), _, fail), A =.. [K, _], memberchk(K, [int, uint, long, ulong, float, chr]), !.
cpp_rc_plain_misfit(P, A, param_mismatch(RS, none, 'std::nullptr_t')) :- A == nullptr, cpp_param_type_of(P, ref(_, T0)), catch(( ccl_resolve_type(T0, R0), ccl_is_arith(R0) ), _, fail), !, ir_type_aka(T0, RS).   % a null pointer for a reference to a number
cpp_rc_plain_misfit(P, A, param_mismatch(RS, none, AS)) :- cpp_param_type_of(P, PT0), cpp_param_ref(PT0, PT), catch(( ccl_resolve_type(PT, RT), cpp_arg_type(A, AT0), ccl_unref(AT0, AT), ccl_resolve_type(AT, RA) ), _, fail), \+ ccl_null_constant(A),   % NULL and 0L too (1.6.264): `p(h, NULL)' through a pointer to a function
    ( RT = ptr(_, _), ccl_is_arith(RA) ; RA = ptr(_, _), ccl_is_arith(RT), \+ RT = base(_, ['_Bool']), \+ RT = base(_, [bool]) ), !, ir_type_aka(PT, RS0), ir_type_aka(AT, AS0), cpp_ctx_short(AS0, AS), cpp_ctx_short(RS0, RS).
%% ... AND A CLASS THAT NOTHING MAKES OF THE ARGUMENT (1.6.214; [over.best.ics]/4): another class that is no base of the argument's and
%% that no conversion function gives, or a class whose constructors of one argument take it not. The parameter's type stands with
%% its reference where that is a non-const lvalue's, and without it else
cpp_rc_plain_misfit(P, A, param_mismatch(RS, none, AS)) :- cpp_param_type_of(P, PT0), catch(( cpp_param_ref(PT0, PT1), ccl_unref(PT1, PT), cpp_record_type(PT), ccl_resolve_type(PT, RT), cpp_arg_type(A, AT0), AT0 \== unknown, ccl_unref(AT0, AT), ccl_resolve_type(AT, RA) ), _, fail),
    ( cpp_class_arg_none(PT0, A) -> true ; cpp_value_for_plain_class(RT, RA) ), !,
    ( PT1 = ref(_, PT2), \+ catch(cpp_type_const(PT2), _, fail) -> TT = PT1 ; TT = PT ), ir_type_aka(TT, RS0), ir_type_aka(AT, AS0), cpp_ctx_short(AS0, AS), cpp_ctx_short(RS0, RS).
%% ... and an object of another class than the parameter's, which nothing converts (1.6.214; cpp_value_for_plain_class/2)
cpp_rc_plain_misfit(P, A, cpp_no_conversion(initializing, AS, RS)) :- cpp_param_type_of(P, PT0), cpp_param_ref(PT0, PT1), catch(( ccl_resolve_type(PT1, PT2), ( PT2 = ref(_, PT) ; PT2 = rref(_, PT) ; PT = PT1 ), !, ccl_resolve_type(PT, RT), cpp_arg_type(A, AT0), AT0 \== unknown, ccl_unref(AT0, AT), ccl_resolve_type(AT, RA) ), _, fail),
    cpp_record_type(RT), cpp_record_type(RA), catch(cpp_value_for_plain_class(RT, RA), _, fail), ir_type_aka(PT, RS0), ir_type_aka(AT, AS0), cpp_ctx_short(AS0, AS), cpp_ctx_short(RS0, RS).
%% ... a record for another that neither derives from it nor converts to it, its bases' conversions not asked
cpp_rc_record_name(S, N) :- compound(S), arg(1, S, N0), ( S = class(_, N1, _, _) -> N = N1 ; N = N0 ), atom(N), N \== anon.
cpp_rc_const_lost(B, R) :- atom_concat('const ', B1, B), B1 == R, sub_atom(R, _, 1, 0, '*').
cpp_rc_fix_word(addr(_), B, R, '; remove &') :- cpp_rc_pointee(B, R), !.
cpp_rc_fix_word(A, B, R, '; take the address of the argument with &') :- cpp_rc_pointee(R, B), catch(cpp_lvalue(A), _, fail), !.
cpp_rc_fix_word(_, B, R, '; dereference the argument with *') :- ( cpp_rc_pointee(B, R) ; cpp_rc_pointee(B, P0), ( atom_concat('const ', P, P0) -> true ; P = P0 ), cpp_rc_number(P), cpp_rc_number(R) ), !.   % ... to a number that converts (1.6.214)
cpp_rc_fix_word(_, _, _, '').
cpp_rc_number(W) :- memberchk(W, [int, char, 'signed char', 'unsigned char', short, 'unsigned short', 'unsigned int', long, 'unsigned long', 'long long', 'unsigned long long', float, double, 'long double', bool, wchar_t, char8_t, char16_t, char32_t]).
cpp_rc_pointee(P, T) :- ( atom_concat(T, ' *', P) ; atom_concat(T, '*', P) ), !.
cpp_rc_ordinal(I, O) :- ( I mod 100 =\= 11, I mod 10 =:= 1 -> S = st ; I mod 100 =\= 12, I mod 10 =:= 2 -> S = nd ; I mod 100 =\= 13, I mod 10 =:= 3 -> S = rd ; S = th ), atom_concat(I, S, O).
dr_en_gone(n(C, P, T), F) :- dr_en_class_line(F, C, CL), ( P == class -> L = CL ; dr_en_member_line(CL, P, L) ), dr_note_line(F, L, [T]).
dr_en_gone(del(C, K), F) :- dr_en_toks(F, Ts), ( K == dtor -> append(_, [tok(p, '~', _), tok(id, C, L), tok(p, '(', _)|Rs], Ts), Tl = '~' ; append(_, [tok(PK, PV, _), tok(id, C, L), tok(p, '(', _)|Rs], Ts), PK-PV \== p-'~', Tl = '' ),
    append(As, [tok(p, ')', _), tok(p, '=', _), tok(kw, delete, _)|_], Rs), \+ memberchk(tok(p, ';', _), As), !, dr_note_line(F, L, ['\'', Tl, C, '\' has been explicitly marked deleted here']).
dr_en_member_line(CL, N, L) :- nb_current('$ccl_mlines', Ls), findall(X, ( member(m(N, _, X), Ls), X >= CL ), Xs), Xs \== [], min_list(Xs, L), !.
dr_en_member_line(L, _, L).
%% ... the first `template < ... > struct C' of the file, its head's tokens and the line of its name (1.6.214)
dr_en_tmpl_head(F, C, Hd, L) :- dr_en_toks(F, Ts), append(Pre, [tok(kw, K, _), tok(id, C, L)|_], Ts), memberchk(K, [struct, class, union, using]), last(Pre, tok(p, '>', _)), reverse(Pre, Rs), append(Hd0, [tok(kw, template, _)|_], Rs), reverse(Hd0, Hd), !.
dr_en_class_line(F, C0, L) :- dr_en_class_name(C0, C), dr_en_toks(F, Ts), append(_, [tok(kw, K, _), tok(id, C, L), tok(_, X, _)|_], Ts), memberchk(K, [struct, class, union]), memberchk(X, ['{', ':', final]), !.
%% ... the line of a class, of a data member in its braces, and of its deleted constructor or destructor (1.6.214)
dr_en_part_line(line(L), _, L) :- integer(L).
dr_en_part_line(ctok(A, K, N), F, L) :- !, dr_note_place(ctok(A, K, N), F, L).   % a constraint's atom (1.6.214)
dr_en_part_line(tmpl(C), F, L) :- dr_en_tmpl_head(F, C, _, L), !.   % a class template's place, and a parameter's in its head (1.6.214)
dr_en_part_line(tmpl_last(C), F, L) :- dr_en_toks(F, Ts), findall(L1, ( append(Pre, [tok(kw, K, _), tok(id, C, L1)|_], Ts), memberchk(K, [struct, class, union]), last(Pre, tok(p, '>', _)) ), Ls), last(Ls, L), !.   % ... its last declaration
dr_en_part_line(tparam(C, P), F, L) :- dr_en_tmpl_head(F, C, Hd, L0), !, ( append(_, [tok(id, P, L)|_], Hd) -> true ; L = L0 ).
dr_en_part_line(class(C), F, L) :- dr_en_class_line(F, C, L).
dr_en_part_line(member(C, M), F, L) :- dr_en_class_body(F, C, Ts), append(_, [tok(id, M, L), tok(p, X, _)|_], Ts), memberchk(X, [';', ',', '=', '[', ':', '{']), !.
dr_en_part_line(gone(K, C), F, L) :- dr_en_class_body(F, C, Ts), append(Pre, [tok(id, C, L), tok(p, '(', _)|R], Ts), ( last(Pre, tok(p, '~', _)) -> K == dtor ; K == ctor ), append(H, [tok(p, ';', _)|_], R), !, append(_, [tok(p, '=', _), tok(_, delete, _)], H), !.
%% ... an instance's class is its template
dr_en_class_name(C0, C) :- ( catch('$cpp_inst'(C0, inst(N, _)), _, fail), atom(N) -> atomic_list_concat(Ps, '.', N), last(Ps, C) ; C = C0 ).
dr_en_class_body(F, C0, Ts) :- dr_local_class(C0, _, _), !, dr_class_at(F, C0, _, _, _, R), append(_, [tok(p, '{', _)|R1], R), !, dr_en_to_close(R1, 0, Ts).
dr_en_class_body(F, C0, Ts) :- dr_en_class_name(C0, C), dr_en_toks(F, Ts0), append(_, [tok(kw, K, _), tok(id, C, _)|R], Ts0), memberchk(K, [struct, class, union]), append(Hd, [tok(p, '{', _)|R1], R), \+ memberchk(tok(p, ';', _), Hd), !, dr_en_to_close(R1, 0, Ts).
dr_en_to_close([T|Ts], D, Out) :- ( T = tok(p, '{', _) -> D1 is D + 1 ; T = tok(p, '}', _) -> D1 is D - 1 ; D1 = D ), ( D1 < 0 -> Out = [] ; Out = [T|Out1], dr_en_to_close(Ts, D1, Out1) ).
%% ... each at its own declaration, those before the call in the file's order
dr_en_cands(F, operator(Op), L, CN, Ls) :- !, dr_en_back(F, L, Rs), reverse(Rs, Ts), findall(L0, ( append(_, [tok(kw, operator, L0), tok(p, Op, _), tok(p, '(', _)|R], Ts), dr_en_commas(R, 1, 0, 1) ), Ls), length(Ls, CN).   % ... an operator's of two parameters: a member's has one
dr_en_cands(F, N, L, CN, Ls) :- dr_en_back(F, L, Rs0), exclude(dr_en_on(L), Rs0, Rs), dr_en_all(Rs, N, [], Ls), length(Ls, CN).
dr_en_cand(T, Tx) :- ( T = disabled(M) -> Tx = ['candidate disabled: ', M] ; Tx = ['candidate function not viable: ', T] ).
dr_en_on(L, tok(_, _, L)).
dr_en_commas([tok(K, X, _)|Ts], D, N0, N) :- ( K == p, memberchk(X, ['(', '[', '{']) -> D1 is D + 1 ; K == p, memberchk(X, [')', ']', '}']) -> D1 is D - 1 ; D1 = D ), ( K == p, X == ',', D =:= 1 -> N1 is N0 + 1 ; N1 = N0 ), ( D1 =:= 0 -> N = N1 ; dr_en_commas(Ts, D1, N1, N) ).
%% ... the lines of a function's declarations at any depth of the file's namespaces, a name before `(' after a type's last word (1.6.196)
%% ... the lines of the plain ones, a line that a template of the name is on too once less a template (1.6.251)
dr_en_less([], Ls, Ls).
dr_en_less([T|Ts], Ls0, Ls) :- ( length(Ls0, N), N > 1, ccl_delete_one(Ls0, T, Ls1) -> true ; Ls1 = Ls0 ), dr_en_less(Ts, Ls1, Ls).
dr_en_all(Rs, N, A, Ls) :- ( dr_en_decl(Rs, N, 0, any, L0) -> append(_, [tok(id, N, L0)|Rs1], Rs), !, dr_en_all(Rs1, N, [L0|A], Ls) ; Ls = A ).
%% A STATIC ASSERTION'S REQUIREMENT, AS CLANG WRITES IT (1.6.196; clang's findFailedBooleanCondition and DiagnoseStaticAssertDetails):
%% `static assertion failed due to requirement 'sizeof(int) == 8': no', the operand of `&&' that failed alone, printed from the tree
%% by the operators' precedences, and the note `expression evaluates to '4 == 8'' where an operand is more than a constant. A
%% condition that is a constant has the message alone, and so has one whose tree holds what this writes not. Kept by its line and
%% its message for the words (`'$dr_assert_notes'')
dr_assert_note(E, L, T) :- ( nb_current('$dr_assert_notes', As) -> true ; As = [] ), ( nb_current('$cpp_ci', [c(CN, CA, CL)|Ci]) -> assertz('$dr_assert_ci'(L, T, [c(CN, CA, CL)|Ci])) ; true ),
    ( catch(( dr_as_failed(E, E1), \+ ( E1 =.. [K, _], memberchk(K, [int, uint, long, ulong, bool]) ), ( dr_as_spelled(E, L, X) -> dr_as_failed_as(E, X, X1) ; X1 = E1 ), dr_as_text(X1, 0, Rq), ( dr_as_value(E1, Nt) -> true ; Nt = none ) ), _, fail) -> true ; Rq = none, Nt = none ), nb_setval('$dr_assert_notes', [a(L, T, Rq, Nt)|As]).
%% ... the notes of the class instances that hold it (1.6.214): `in instantiation of template class 'B<char>' requested here', each at the line that asked it
dr_assert_insts(F, L, T) :- ( catch(retract('$dr_assert_ci'(L, T, Cs)), _, fail) -> dr_ci_notes(Cs, F) ; true ).
dr_ci_notes(Cs, F) :- dr_ci_items(Cs, F, Is), dr_bt_say(Is).
dr_ci_items([], _, []).
dr_ci_items([fi(P)|_], F, Is) :- !, ( catch(ir_inst_chain(P, 2000, Ns), _, fail), Ns \== [] -> nb_setval('$dr_inst_last', Ns), dr_inst_items(Ns, F, Is) ; Is = [] ).
dr_ci_items([m(C, L)|Cs], F, Is) :- !, ( L > 0 -> dr_class_spelled(C, S), Is = [i(F, L, ['in instantiation of member class \'', S, '\' requested here'])|Is1] ; Is = Is1 ), dr_ci_items(Cs, F, Is1).   % (1.6.214, cpp_nested_try/3)
dr_ci_items([c(N, As, L0)|Cs], F, Is) :- ( Cs = [c(M, Bs, L0)|_], catch(dr_ci_within(M, Bs, N, As, L1), _, fail) -> true ; L1 = L0 ), ( L1 > 0, catch(( findall(T, ( member(A, As), dr_ci_arg(A, T) ), Ts), atomic_list_concat(Ts, ', ', TT) ), _, fail) -> dr_ci_name(N, N1), Is = [i(F, L1, ['in instantiation of template class \'', N1, '<', TT, '>\' requested here'])|Is1] ; Is = Is1 ), dr_ci_items(Cs, F, Is1).
%% ... one that a base clause or a member of another template's instance asks: that template's line, or the member's
dr_ci_within(M, MAs, N, As, L) :- cpp_class_template(M, TPs, I), ( I = declare(L0, base(_, [class(_, _, Bs, Ms)])) ; I = declare(L0, base(_, [struct(_, Ms)])), Bs = [] ), ( member(base(_, B), Bs), ( dr_ci_names(B, N) ; dr_ci_param(B, TPs, MAs, N, As) ) -> L = L0 ; is_list(Ms), member(member(T, F, _), Ms), ( dr_ci_names(T, N) ; dr_ci_param(T, TPs, MAs, N, As) ), cpp_member_line(L0, F, T, L) ), integer(L), !.
%% ... or its own parameter whose argument is the instance, `struct D : T' and `T q;' (1.6.219)
dr_ci_param(arr(_, T), TPs, MAs, N, As) :- !, dr_ci_param(T, TPs, MAs, N, As).
dr_ci_param(T, TPs, MAs, N, As) :- ( T = base(_, [typedef(P)]) -> true ; T = P ), atom(P), findall(Q, member(tparam(_, Q, _), TPs), Qs), nth0(I, Qs, P), nth0(I, MAs, base(_, [typedef(Nm)])), atom(Nm), '$cpp_iname'(N, A1, Nm), A1 == As, !.
dr_ci_names(X, N) :- ck_sub_term(Y, X), nonvar(Y), ( Y = tmpl(N0, _) ; Y = typedef(N0) ), N0 == N, !.
dr_ci_name(N, S) :- catch('$cpp_own_ns'(N, P), _, fail), is_list(P), \+ sub_atom(N, _, _, _, '.'), !, append(P, [N], Ps), atomic_list_concat(Ps, '::', S).   % (in the program's namespace, 1.6.214)
dr_ci_name(N, S) :- atomic_list_concat(Ps, '.', N), atomic_list_concat(Ps, '::', S).
dr_ci_arg(A, T) :- ( A = int(V), integer(V) -> T = V ; A = bool(B) -> T = B ; ir_type_aka(A, T), atom(T) ), !.
%% ... ITS PARENTHESES AS THE PROGRAM WRITES THEM (1.6.214): `(sizeof c) == 3', `(a * b) == 6' and `((K)) == 4' are the requirements as clang writes them, whose tree has each; the reader's has none, and `sizeof c' was
%% `sizeof(c)'. The condition's tokens, a macro's written out, are read once more with their parentheses kept where the read meets the assertion, and the failing condition, a template's instance's too, takes them
%% where the two trees are one but for them
dr_as_keep(L, S0, S1) :- \+ nb_current('$ccl_lib_unit', yes), integer(L), length(S0, N0), length(S1, N1), K is N0 - N1, K > 0, length(G, K), append(G, _, S0), member(tok(_, W, _), G), ( W == '(' ; W == sizeof ), !,
    ( nb_current('$ccl_gnu_folds', Gs) -> true ; Gs = [] ), ( nb_current('$ccl_soft', Es) -> true ; Es = [] ), nb_setval('$ccl_keep_parens', yes), ( catch(phrase(ccl_assign_expr(X0), G), _, fail) -> X = X0 ; X = none ),
    nb_setval('$ccl_keep_parens', no), nb_setval('$ccl_gnu_folds', Gs), nb_setval('$ccl_soft', Es), ( X == none -> true ; ( nb_current('$dr_as_xs', Xs) -> true ; Xs = [] ), nb_setval('$dr_as_xs', [x(L, X)|Xs]) ).
dr_as_keep(_, _, _).
dr_as_spelled(E, L, Y) :- nb_current('$dr_as_xs', Xs), reverse(Xs, Rs), member(x(L, X), Rs), dr_as_weave(X, E, Y), !.
dr_as_weave(paren(X), E, paren(Y)) :- \+ E = paren(_), !, dr_as_weave(X, E, Y).
dr_as_weave(X, E, E) :- ( X == E ; X = id(_) ; X = base(_, _) ; X = scoped(_, _) ; X = typedef(_) ), !.
dr_as_weave(X, E, Y) :- compound(X), compound(E), functor(X, F, N), functor(E, F, N), X =.. [_|As], E =.. [_|Bs], dr_as_weave_all(As, Bs, Cs), Y =.. [F|Cs].
dr_as_weave_all([], [], []).
dr_as_weave_all([X|Xs], [E|Es], [Y|Ys]) :- dr_as_weave(X, E, Y), dr_as_weave_all(Xs, Es, Ys).
%% ... the operand that failed, of the tree with the parentheses
dr_as_failed_as(paren(E), X, F) :- !, dr_as_failed_as(E, X, F).
dr_as_failed_as(E, paren(X), F) :- !, dr_as_failed_as(E, X, F).
dr_as_failed_as(bin('&&', A, B), bin(_, X, Y), F) :- !, ( dr_as_first(A) -> dr_as_failed_as(A, X, F) ; dr_as_failed_as(B, Y, F) ).
dr_as_failed_as(_, X, X).
dr_as_failed(paren(E), F) :- !, dr_as_failed(E, F).
dr_as_failed(bin('&&', A, B), F) :- !, ( dr_as_first(A) -> dr_as_failed(A, F) ; dr_as_failed(B, F) ).
dr_as_failed(E, E).
dr_as_first(A) :- ( once(ccl_const_eval(A, V)) -> V =:= 0 ; ccl_lang(cpp), ( cpp_quiet_value(none, A, V1) -> V1 =:= 0 ; \+ cpp_unsat_holds(A) ) ).   % the `&&''s first operand is the one that fails (an int's by its value, 1.6.294: a constraint's is a bool)
dr_as_value(paren(E), Nt) :- !, dr_as_value(E, Nt).
dr_as_value(bin(Op, A, B), Nt) :- Op \== '||', Op \== ',', \+ dr_as_plain_bool(A, B), ( dr_as_useful(A) -> true ; dr_as_useful(B) ), dr_as_shown(A, X), dr_as_shown(B, Y), atomic_list_concat([X, ' ', Op, ' ', Y], Nt).
%% ... EACH SIDE BY ITS TYPE (1.6.219; clang's ConvertAPValueToString): a boolean `true', a character `'a' (0x61, 97)' with its prefix, a floating value by its
%% type's digits, a null pointer `nullptr'; a pointer to an object, an aggregate and a pointer to member have none, and no comparison of a boolean with `true'
%% or `false'. `static_assert(p.c == 'b')', `(p.d == 1.5)', `(p.b == n.b)' and `(q != nullptr)' had no note, and the last two no requirement
dr_as_plain_bool(A, B) :- ( A = bool(_) -> X = B ; B = bool(_), X = A ), dr_as_kind(X, bool), !.
dr_as_shown(paren(E), X) :- !, dr_as_shown(E, X).
dr_as_shown(E, X) :- dr_as_kind(E, K), ( once(ccl_const_eval(E, V)) -> true ; ccl_lang(cpp) -> cpp_expr(none, E, E1), cpp_with_ce(( cpp_const_value(E1, V) -> true ; cpp_eval_reduce(E1, [], R), cpp_eval_value(R, V) )) ; ( K == null -> ccl_const_truth(E, V) ; ccl_float_operand(E, V0), V = flt(K, V0) ) ), dr_as_shown_as(K, V, X), !.
dr_as_kind(E, K) :- ( once(ccl_type_of(E, T0)), T0 \== unknown -> true ; ccl_lang(cpp), cpp_unevaluated(cpp_expr(none, E, E1)), once(ccl_type_of(E1, T0)) ), ccl_unref(T0, T), once(ccl_resolve_type(T, R)), ( R = ptr(_, _) -> K = null ; R = base(_, S), ( ( memberchk(bool, S) ; memberchk('_Bool', S) ) -> K = bool ; S = [C], memberchk(C-K0, [nullptr_t-null, char-char(''), char8_t-char(u8), char16_t-char(u), char32_t-char('U'), float-float, double-double, '_Float16'-half]) -> K = K0
    ; S == [long, double] -> K = wide ; ccl_lang(cpp), ir_wchar_words(S) -> K = char('L') ; K = int ) ).
dr_as_shown_as(bool, V, X) :- !, ( memberchk(V, [0, bool(false)]) -> X = false ; memberchk(V, [1, bool(true)]), X = true ).
dr_as_shown_as(null, 0, nullptr) :- !.
dr_as_shown_as(char(P), V, X) :- !, integer(V), ( V < 0 -> U is V /\ 255 ; U = V ), dr_as_char(P, U, C), dr_as_hex(U, 2, upper, H), atomic_list_concat([P, '''', C, ''' (0x', H, ', ', V, ')'], X).
dr_as_shown_as(int, V, X) :- !, ( V = big(X) -> true ; integer(V), X = V ).
dr_as_shown_as(_, flt(K, V), X) :- dr_as_float(K, V, X).
dr_as_useful(paren(E)) :- !, dr_as_useful(E).
dr_as_useful(E) :- E =.. [K, A], memberchk(K, [neg, pos, not, bitnot]), !, dr_as_useful(A).
dr_as_useful(E) :- ( E =.. [K, _], memberchk(K, [int, uint, long, ulong, chr, float, bool, wchr, u16chr, u32chr]) ; dr_as_suffixed(E, _) ), !, fail.
dr_as_useful(bin(Op, _, _)) :- !, memberchk(Op, [+, -, *, /, '%', '<<', '>>', '&', '|', '^']).
dr_as_useful(E) :- E \== nullptr.
dr_as_name(X, X) :- atom(X), !.
dr_as_name(tmpl(N, As), T) :- atom(N), is_list(As), findall(S, ( member(A, As), dr_as_targ(A, S) ), Ss), length(As, K), length(Ss, K), atomic_list_concat(Ss, ', ', S0), atomic_list_concat([N, '<', S0, '>'], T).
dr_as_targ(base(Q, [typedef(tmpl(N, As))]), S) :- !, dr_as_name(tmpl(N, As), S0), ( memberchk(const, Q) -> atom_concat('const ', S0, S) ; S = S0 ).
dr_as_targ(A, S) :- ( cpp_is_type(A) -> ( catch(dr_as_type(A, S), _, fail) -> true ; ir_type_aka(A, S) ) ; dr_as_text(A, 0, S) ), !.
%% the tree's text, in parentheses where the operator around it binds tighter (P)
dr_as_text(paren(E), _, T) :- !, dr_as_text(E, 0, T0), atomic_list_concat(['(', T0, ')'], T).
dr_as_text(paren_callee(E), P, T) :- !, dr_as_text(paren(E), P, T).   % (1.6.218)
dr_as_text(int(N), _, T) :- dr_as_int(N, T), !.
dr_as_text(uint(N), _, T) :- dr_as_int(N, V), !, atom_concat(V, 'U', T).
dr_as_text(long(N), _, T) :- dr_as_int(N, V), !, atom_concat(V, 'L', T).
dr_as_text(ulong(N), _, T) :- dr_as_int(N, V), !, atom_concat(V, 'UL', T).
dr_as_text(E, _, T) :- E =.. [K, C], memberchk(K-P, [chr-'', wchr-'L', u16chr-u, u32chr-'U']), integer(C), !, dr_as_char_lit(C, S), atomic_list_concat([P, '''', S, ''''], T).
dr_as_text(nullptr, _, nullptr) :- !.   % (1.6.219)
dr_as_text(E, _, T) :- dr_as_suffixed(E, T), !.
dr_as_text(bool(B), _, T) :- !, T = B.
dr_as_text(str(Cs), _, T) :- is_list(Cs), \+ ( member(C, Cs), \+ ( integer(C), C >= 32, C < 127, C =\= 34, C =\= 92 ) ), !, atom_codes(A, Cs), atomic_list_concat(['"', A, '"'], T).
dr_as_text(id(N), _, T) :- atom(N), !, T = N.
dr_as_text(scoped(P, N), _, T) :- is_list(P), !, append(P, [N], Xs), findall(X1, ( member(X, Xs), dr_as_name(X, X1) ), Ys), length(Xs, K), length(Ys, K), atomic_list_concat(Ys, '::', T).
dr_as_text(tmpl(N, As), _, T) :- !, dr_as_name(tmpl(N, As), T).   % ... a template-id, `Tr<char>::v', `std::is_same_v<double, int>', `std::is_same<double, int>{}' (1.6.214)
dr_as_text(braced_temp(call(F, As)), _, T) :- is_list(As), !, dr_as_text(F, 15, FT), findall(X, ( member(A, As), dr_as_text(A, 0, X) ), Xs), length(As, N), length(Xs, N), atomic_list_concat(Xs, ', ', XT), atomic_list_concat([FT, '{', XT, '}'], T).
dr_as_text(sizeof_type(Ty), _, T) :- !, dr_as_type(Ty, B), atomic_list_concat(['sizeof(', B, ')'], T).
dr_as_text(alignof_type(Ty), _, T) :- !, dr_as_type(Ty, B), ( ( ccl_lang(cpp) ; ccl_c_at_least(23) ) -> W = alignof ; W = '_Alignof' ), atomic_list_concat([W, '(', B, ')'], T).
dr_as_text(sizeof(E), _, T) :- !, dr_as_text(E, 0, B), atomic_list_concat(['sizeof ', B], T).
dr_as_text(offsetof(Ty, D0), _, T) :- dr_as_text(D0, 15, D), !, dr_as_type(Ty, B), atomic_list_concat(['__builtin_offsetof(', B, ', ', D, ')'], T).
dr_as_text(requires_expr(Ps, Rs), _, T) :- !, findall(S, ( member(P, Ps), dr_as_param(P, S) ), Ss), length(Ps, K), length(Ss, K), findall(X, ( member(R, Rs), dr_as_req(R, X) ), Xs), length(Rs, N), length(Xs, N), atomic_list_concat(Ss, ', ', S1), ( Ps == [] -> H = '' ; atomic_list_concat(['(', S1, ') '], H) ), atomic_list_concat(['requires ', H, '{ '|Xs], T0), atom_concat(T0, '}', T).   % (1.6.219)
dr_as_text(noexcept_expr(E), _, T) :- !, dr_as_text(E, 0, B), atomic_list_concat(['noexcept(', B, ')'], T).   % a constraint's (1.6.214, cpp_unsat/6)
dr_as_text(type(Ty), _, T) :- !, ir_type_aka(Ty, T).
dr_as_text(tmpl(N, As), _, T) :- atom(N), is_list(As), !, findall(S, ( member(A, As), dr_ci_arg(A, S) ), Ss), length(As, K), length(Ss, K), atomic_list_concat(Ss, ', ', S1), atomic_list_concat([N, '<', S1, '>'], T).
dr_as_text(index(A, I), _, T) :- !, dr_as_text(A, 15, X), dr_as_text(I, 0, Y), atomic_list_concat([X, '[', Y, ']'], T).   % (1.6.196) `kc[1].a == 3', `*p == 4', `p->v'
dr_as_text(arrow(A, M), _, T) :- atom(M), !, dr_as_text(A, 15, X), atomic_list_concat([X, '->', M], T).
dr_as_text(member(A, M), _, T) :- atom(M), !, dr_as_text(A, 15, X), atomic_list_concat([X, '.', M], T).
dr_as_text(call(F, As), _, T) :- is_list(As), !, dr_as_text(F, 15, FT), findall(X, ( member(A, As), dr_as_text(A, 0, X) ), Xs), length(As, N), length(Xs, N), atomic_list_concat(Xs, ', ', XT), atomic_list_concat([FT, '(', XT, ')'], T).
dr_as_text(ccast(functional, Ty, E0), _, T) :- !, dr_as_type(Ty, B), ( E0 = '$narrow_checked'(_, E) -> Op = '{', Cl = '}' ; E = E0, Op = '(', Cl = ')' ), ( E == none -> X = '' ; dr_as_text(E, 0, X) ), atomic_list_concat([B, Op, X, Cl], T).   % (1.6.214; `int{3}' and `int()', 1.6.219)
dr_as_text(ccast(K, Ty, E), _, T) :- ccl_cast_kw(KW, K), !, dr_as_type(Ty, B), dr_as_text(E, 0, X), atomic_list_concat([KW, '<', B, '>(', X, ')'], T).
dr_as_text(cast(Ty, E), P, T) :- !, dr_as_type(Ty, B), dr_as_text(E, 14, X), atomic_list_concat(['(', B, ')', X], T0), dr_as_close(P, 14, T0, T).
dr_as_text(cond(C, A, B), P, T) :- !, dr_as_text(C, 3, CT), dr_as_text(A, 0, AT), dr_as_text(B, 2, BT), atomic_list_concat([CT, ' ? ', AT, ' : ', BT], T0), dr_as_close(P, 2, T0, T).
dr_as_text(bin(Op, A, B), P, T) :- !, dr_as_prec(Op, Q), Q1 is Q + 1, dr_as_text(A, Q, AT), dr_as_text(B, Q1, BT), atomic_list_concat([AT, ' ', Op, ' ', BT], T0), dr_as_close(P, Q, T0, T).
dr_as_text(E, P, T) :- E =.. [K, A], memberchk(K-S, [neg-(-), pos-(+), not-'!', bitnot-(~), deref-(*), addr-(&)]), dr_as_text(A, 14, X), atom_concat(S, X, T0), dr_as_close(P, 14, T0, T).
%% ... a literal of a suffix or a floating one, its text as clang prints the literal, `2.', `1.0E+10', `0.699999988F', `2ULL' (1.6.219)
dr_as_suffixed(float(F), T) :- number(F), dr_as_float(double, F, X), dr_as_point(X, '', T).
dr_as_suffixed(cast(base([], S), E), T) :- ( S == [float], E = float(F0), number(F0) -> ir_single(F0, F), dr_as_float(float, F, X), dr_as_point(X, 'F', T)
    ; S == [long, double], ir_ld_lit(cast(base([], S), E), _, M, X0, _) -> ir_ld_text(no, M, X0, 21, X), dr_as_point(X, 'L', T)
    ; E = ulong(N), S = [_, _, _], msort(S, [long, long, unsigned]) -> dr_as_int(N, V), atom_concat(V, 'ULL', T) ; E = long(N), S == [long, long], dr_as_int(N, V), atom_concat(V, 'LL', T) ).
dr_as_int(N, V) :- ( N = big(V) -> true ; integer(N), V = N ).
dr_as_point(X, Sx, T) :- atom_codes(X, Cs), ( member(C, Cs), \+ ( C >= 0'0, C =< 0'9 ; C =:= 0'- ) -> P = '' ; P = '.' ), !, atomic_list_concat([X, P, Sx], T).
%% ... a floating value by LLVM's APFloat::toString of its type's digits
dr_as_float(wide, bv(S, T, E), X) :- !, ccl_wide(T, w(_, M)), ( S =:= 0 -> Ng = no ; Ng = yes ), ( ccl_long_double(quad) -> P = 36 ; P = 21 ), ir_ld_text(Ng, M, E, P, X).
dr_as_float(K, V, X) :- number(V), ( K == float -> P = 9 ; K == half -> P = 5 ; P = 17 ), ir_lit_fp_text(V, P, X).
%% ... a character: a literal's text of the requirement, and a value's of the note, whose controls and stray bytes clang's printing writes out
dr_as_char_lit(C, S) :- dr_as_escape(C, S), !.
dr_as_char_lit(C0, S) :- ( C0 < 0 -> C is C0 /\ 255 ; C = C0 ), ( C >= 32, C < 127 -> atom_codes(S, [C]) ; C < 256 -> dr_as_hex(C, 2, lower, H), atom_concat('\\x', H, S) ; C =< 65535 -> dr_as_hex(C, 4, lower, H), atom_concat('\\u', H, S) ; dr_as_hex(C, 8, lower, H), atom_concat('\\U', H, S) ).
dr_as_char(_, C, S) :- dr_as_escape(C, S), !.
dr_as_char(P, C, S) :- ( C >= 32, C < 127 -> atom_codes(S, [C]) ; C < 128 -> dr_as_hex(C, 4, upper, H), atomic_list_concat(['<U+', H, '>'], S) ; memberchk(P, ['', u8]) -> dr_as_hex(C, 2, upper, H), atomic_list_concat(['<0x', H, '>'], S)
    ; ( C > 1114111 ; C >= 55296, C =< 57343 ) -> ( P == u -> W = 4 ; W = 8 ), dr_as_hex(C, W, upper, H), atom_concat('\\x', H, S) ; dr_as_unprinted(C) -> dr_as_hex(C, 4, upper, H), atomic_list_concat(['<U+', H, '>'], S) ; atom_codes(S, [C]) ).
dr_as_hex(C, W, K, H) :- dr_hex_digits(C, Ds0), length(Ds0, N), findall(0'0, ( D is W - N, between(1, D, _) ), Zs), append(Zs, Ds0, Ds), atom_codes(H0, Ds), ( K == upper -> H = H0 ; downcase_atom(H0, H) ).
dr_as_unprinted(C) :- ( C < 160 ; C /\ 65534 =:= 65534 ; C >= 57344, C =< 63743 ; C >= 983040 ), !.   % a control, no character and private use
dr_as_escape(C, S) :- memberchk(C-S, [92-'\\\\', 39-'\\''', 7-'\\a', 8-'\\b', 12-'\\f', 10-'\\n', 13-'\\r', 9-'\\t', 11-'\\v']).
dr_as_param(param(T, N), S) :- ir_type_aka(T, A), ( N == anon -> S = A ; ( ( sub_atom(A, _, 1, 0, '*') ; sub_atom(A, _, 1, 0, '&') ) -> J = '' ; J = ' ' ), atomic_list_concat([A, J, N], S) ).
dr_as_req(at(_, R), S) :- !, dr_as_req(R, S).
dr_as_req(expr(E), S) :- dr_as_text(E, 0, T), atom_concat(T, '; ', S).
dr_as_req(type(Ty), S) :- cpp_unsat_type_text(Ty, T), atom_concat(T, '; ', S).
dr_as_req(nested(E), S) :- dr_as_text(E, 0, T), atomic_list_concat(['requires ', T, '; '], S).
dr_as_req(compound(E, C0), S) :- dr_as_text(E, 0, T), ( C0 = nothrow(C) -> W = ' noexcept' ; C = C0, W = '' ), ( C == none -> K = '' ; ( C = id(X) -> true ; X = C ), ( atom(X) -> KT = X ; dr_as_text(X, 0, KT) ), atom_concat(' -> ', KT, K) ), atomic_list_concat(['{ ', T, ' }', W, K, '; '], S).
dr_as_close(P, Q, T0, T) :- ( P > Q -> atomic_list_concat(['(', T0, ')'], T) ; T = T0 ).
dr_as_prec(Op, P) :- memberchk(Op-P, ['||'-3, '&&'-4, '|'-5, '^'-6, '&'-7, '=='-8, '!='-8, '<'-9, '>'-9, '<='-9, '>='-9, '<<'-10, '>>'-10, (+)-11, (-)-11, (*)-12, (/)-12, '%'-12]).
%% ... a type is written by what its typedefs name, as clang's canonical printing has it
%% ... IN C++ WITH THE SCOPES THAT HOLD IT (1.6.214): `sizeof(A::S)' of a class's own S, whose assertion had the message alone, `A::E' of its enumeration, `n::S' of a namespace's, whichever way the program names them
dr_as_type(Ty0, B) :- ( ccl_lang(cpp), catch(( cpp_type(Ty0, Ty1), dr_as_named(Ty1, Ty2) ), _, fail) -> Ty = Ty2 ; Ty = Ty0 ), ccl_resolve_type(Ty, R), ck_c_type_text(R, B0), ( ccl_lang(cpp), member(K, ['struct ', 'class ', 'union ', 'enum ']), atomic_list_concat(Xs, K, B0), Xs = [_, _|_] -> atomic_list_concat(Xs, '', B) ; B = B0 ).
dr_as_named(T0, T) :- compound(T0), T0 =.. [F, X, E0], memberchk(F, [ptr, ref, rref, arr]), !, dr_as_named(E0, E), T =.. [F, X, E].
dr_as_named(T0, base(Q, [S1])) :- catch(ccl_resolve_type(T0, base(Q, [S])), _, fail), compound(S), S =.. [K, N0, _], memberchk(K, [struct, union, enum, enum_class]),
    (   nb_current('$ccl_cls_typed', L), findall(C1-N1x, ( member(C1-Ts, L), sub_atom(C1, 0, _, _, '::'), member('$ty'(N1x)-base(_, [S2]), Ts), S2 == S ), Cs), Cs \== [], findall(X, ( member(X, Cs), X = C2-_, \+ ( member(C3-_, Cs), C3 \== C2, atom_concat(C3, '::', C4), sub_atom(C2, 0, _, _, C4) ) ), Ds), last(Ds, C-N) -> atomic_list_concat([C, '::', N], N2), ( atom_concat('::', N1, N2) -> true ; N1 = N2 ) ; atom(N0), N0 \== anon, dr_as_tag(N0, N1) ), !, ( K == enum_class -> K1 = enum ; K1 = K ), S1 =.. [K1, N1, none].
dr_as_named(T, T).
dr_as_tag(N, S) :- ( sub_atom(N, _, _, _, '.') -> catch(dr_class_spelled(N, S), _, fail) ; dr_ci_name(N, S) ), atom(S).
%% THE FILE'S CODES WITH EACH NUMBER THAT IS NO CONSTANT A NAME of its length (1.6.196), where the read noted one: the words of
%% the file's tokens and the notes' places are the driver's lexer's, which reads no such number
dr_number_codes(Cs, Cs1) :- ( nb_current('$ccl_rc_names', Ns), is_list(Ns), memberchk('$rc_num', Ns) -> dr_nc(Cs, Cs1) ; Cs1 = Cs ).
dr_nc([], []).
dr_nc([0'/, 0'/|Cs], [0'/, 0'/|Os]) :- !, dr_nc_to(Cs, [10], Os).
dr_nc([0'/, 0'*|Cs], [0'/, 0'*|Os]) :- !, dr_nc_to(Cs, [0'*, 0'/], Os).
dr_nc([Q|Cs], [Q|Os]) :- ( Q =:= 0'" ; Q =:= 0'' ), !, dr_nc_lit(Cs, Q, Os).
dr_nc([C|Cs], Os) :- ( C >= 0'0, C =< 0'9 ; C =:= 0'., Cs = [D|_], D >= 0'0, D =< 0'9 ), !, dr_nc_num([C|Cs], Ns, R),
    ( \+ pp_plain_int(Ns), pp_num_fault(Ns, _) -> findall(0'_, member(_, Ns), Us) ; Us = Ns ), append(Us, Os1, Os), dr_nc(R, Os1).
dr_nc([C|Cs], [C|Os]) :- dr_nc_word(C), !, dr_nc_id(Cs, Os).
dr_nc([C|Cs], [C|Os]) :- dr_nc(Cs, Os).
dr_nc_word(C) :- ( C >= 0'a, C =< 0'z ; C >= 0'A, C =< 0'Z ; C =:= 0'_ ), !.
dr_nc_id([C|Cs], [C|Os]) :- ( dr_nc_word(C) ; C >= 0'0, C =< 0'9 ), !, dr_nc_id(Cs, Os).
dr_nc_id(Cs, Os) :- dr_nc(Cs, Os).
dr_nc_num([E, S|Cs], [E, S|Ns], R) :- memberchk(E, [0'e, 0'E, 0'p, 0'P]), ( S =:= 0'+ ; S =:= 0'- ), !, dr_nc_num(Cs, Ns, R).
dr_nc_num([C|Cs], [C|Ns], R) :- ( dr_nc_word(C) ; C >= 0'0, C =< 0'9 ; C =:= 0'. ), !, dr_nc_num(Cs, Ns, R).
dr_nc_num(R, [], R).
dr_nc_to(Cs, End, Os) :- append(End, R, Cs), !, append(End, Os1, Os), dr_nc(R, Os1).
dr_nc_to([C|Cs], End, [C|Os]) :- dr_nc_to(Cs, End, Os).
dr_nc_to([], _, []).
dr_nc_lit([0'\\, C|Cs], Q, [0'\\, C|Os]) :- !, dr_nc_lit(Cs, Q, Os).
dr_nc_lit([C|Cs], Q, [C|Os]) :- ( ( C =:= Q ; C =:= 10 ) -> dr_nc(Cs, Os) ; dr_nc_lit(Cs, Q, Os) ).
dr_nc_lit([], _, []).
%% AN ERROR AND A WORD OF THE FILE'S TOKENS ON ONE LINE (1.6.196; clang's parser meets them in the line's order): the walks of the
%% tokens give a specifier written twice and an attribute that clang does not know, and stood before every error of their line:
%% `int k = nope; const const int a = 1;' said the `const' first. Each names a token: the error's, where the line holds it once,
%% stands before the word's, a `;' or a `}' between the two -- a declaration's attributes are asked at its end
ir_rc_before_tok(error(refusal(E, _), _), M, _) :- ( sub_atom(M, _, _, 0, 'ignored on this declaration') -> true ; M == 'typedef requires a name' ), ( sub_atom(E, 0, _, _, 'cannot combine with previous ') -> true ; sub_atom(E, 0, _, _, 'restrict requires a pointer') -> true ; sub_atom(E, _, _, 0, 'can only appear on functions') ), !.   % a specifier's error before the words of a declaration that declares nothing (1.6.196)
ir_rc_before_tok(E, M, L) :- dr_dry(E, Ps), dr_parts_text(Ps, M1), nb_current('$ir_rc_file', F), ir_rc_line_toks(F, L, Xs), once(ir_rc_tok_at(M1, Xs, I)), once(ir_rc_tok_at(M, Xs, J)), ir_rc_tok_before(I, J, Xs).
ir_rc_line_toks(F, L, Xs) :- dr_tok_file(F, Ts), findall(X, ( member(tok(_, X, L0), Ts), L0 == L ), Xs).
ir_rc_tok_before(I, J, Xs) :- I < J, once(( nth0(K, Xs, X), K > I, K < J, memberchk(X, [';', '}']) )).
%% ... the second of a specifier written twice, no `;' or `,' between the two; else the name where the line holds it once
ir_rc_tok_at(M, Xs, J) :- atomic_list_concat([D, N|_], '\'', M), findall(I, nth0(I, Xs, N), Is),
    ( D == 'duplicate ' -> append(_, [H, J|_], Is), length(Pre, J), append(Pre, _, Xs), length(P0, H), append(P0, [_|Q], Pre), \+ ( member(P, Q), memberchk(P, [';', ',', '(', ')', '{', '}']) ) ; Is = [J] ).
%% ... and two words of the tokens' walks, which stood a specifier's first; the K-th of several of one text has its K-th place
ir_rc_places(F, Ws0, Ws) :- nb_setval('$ir_rc_file', F), ir_rc_place_runs(Ws0, F, Ws).
ir_rc_place_runs([W|Ws0], F, Ws) :- W = w(tokw(_, _), _, L), integer(L), ir_rc_place_run(Ws0, L, Rn0, Rest), Rn0 = [_|_], !, Rn = [W|Rn0],
    ir_rc_line_toks(F, L, Xs), ir_rc_placed(Rn, Xs, [], Ps), foldl(ir_rc_place(Xs), Ps, [], Rv), findall(V, member(_-V, Rv), Vs), reverse(Vs, Us), append(Us, Ws1, Ws), ir_rc_place_runs(Rest, F, Ws1).
ir_rc_place_runs([W|Ws0], F, [W|Ws]) :- ir_rc_place_runs(Ws0, F, Ws).
ir_rc_place_runs([], _, []).
ir_rc_place_run([W|Ws], L, [W|Rn], Rest) :- W = w(tokw(_, _), _, L1), L1 == L, !, ir_rc_place_run(Ws, L, Rn, Rest).
ir_rc_place_run(Ws, _, [], Ws).
ir_rc_placed([], _, _, []).
ir_rc_placed([W|Ws], Xs, Seen, [J-W|Ps]) :- W = w(tokw(M, _), _, _), findall(I, ( catch(ir_rc_tok_at(M, Xs, I), _, fail), \+ memberchk(M-I, Seen) ), Is), ( Is = [J|_] -> true ; J = none ), ir_rc_placed(Ws, Xs, [M-J|Seen], Ps).
ir_rc_place(Xs, I-W, [J-V|Vs], [J-V|Us]) :- integer(I), integer(J), ir_rc_tok_before(I, J, Xs), !, ir_rc_place(Xs, I-W, Vs, Us).
ir_rc_place(_, P, Vs, [P|Vs]).
%% the declarations of `abs' that no template makes, in the order that clang++ gives them: the C library's `extern int abs (int __x)', then
%% libc++'s overloads in its own <stdlib.h>'s text, each at its line (1.6.196)
dr_abs_decl(P, L) :- ccl_include_path(Ds), findall(Q, ( member(D, Ds), atom(D), atom_concat(D, '/stdlib.h', Q), exists_file(Q) ), Qs), last(Qs, P), dr_abs_line(P, 'abs (int ', L).
dr_abs_decl(P, L) :- ccl_include_path(Ds), ( member(D, Ds), atom(D), member(N, ['/__math/abs.h', '/stdlib.h']), atom_concat(D, N, P), exists_file(P), dr_abs_line(P, ' abs(float ', _) -> true ; fail ), member(X, [' abs(float ', ' abs(double ', ' abs(long double ', ' abs(__int128_t ']), dr_abs_line(P, X, L).
dr_abs_line(P, X, L) :- pp_read_text(P, Cs), split_string(Cs, "\n", "", Ls), nth1(L, Ls, S), string_codes(S, SC), atom_codes(A, SC), sub_atom(A, _, _, _, X), !.
%% A TYPE'S NAME THAT IS USED BEFORE ANYTHING DECLARES IT AND DECLARED LATER IN THE FILE (1.6.214; C17 6.2.1/7, [basic.scope.pdecl]): `typedef A B; typedef int A;', `struct S { A a; }; typedef int A;', a
%% parameter's, a cast's, and C's `typedef struct { int v; N *next; } N;' were built with no word -- the passes know a type's name in the whole file --, and `typedef A B; typedef B A;' never
%% ended. The reader takes a name where a type alone can stand (ccl_typedef_name//3) and notes the one that it does not know then, `'$ccl_guess''; the item's own are pending
%% until an item declares one or an #include brings it. The name is `N-@late' then in the items before, which nothing declares, and `N' again in each word (ccl_name_shown/2)
ccl_late_guess(Env, N) :- ( ccl_known_typedef(Env, N) -> true ; nb_current('$ccl_lib_unit', yes) -> true ; \+ atom(N) -> true ; nb_current('$ccl_guess', Gs), \+ memberchk(N, Gs) -> nb_setval('$ccl_guess', [N|Gs]) ; true ).
%% ... and a name that stands for a value, `sizeof(A)' and `A + 1', is such a one too (ccl_uses_keep/0); a call's in C declares a function
ccl_late_use(Us) :- ( nb_current('$ccl_guess', _) -> forall(( member(use(K, N, _), Us), memberchk(K, [value, call]) ), ccl_late_guess(genv, N)) ; true ).
ccl_late_open(_, Ns) :- nb_current('$ccl_guess', Gs), nb_current('$ccl_pend', Ps0), ( Gs == [], Ps0 == [] ; nb_current('$ccl_lib_unit', yes) ), !, Ns = [].
ccl_late_open(I, Ns) :- nb_getval('$ccl_guess', Gs), nb_getval('$ccl_pend', Ps0), nb_setval('$ccl_guess', []), append(Gs, Ps0, Ns1), sort(Ns1, Ns2), ( Ns2 == [] -> Is = [] ; ccl_late_named(I, Is) ), include(ccl_late_in(Is, I), Ns2, Ns),
    append(Ns, Ps0, Ps1), sort(Ps1, Ps2), partition(ccl_late_declares(I), Ps2, Ls, Ps), nb_setval('$ccl_pend', Ps), ( Ls == [] -> true ; nb_getval('$ccl_late', Ls0), append(Ls, Ls0, Ls1), nb_setval('$ccl_late', Ls1) ).
%% ... one that the item holds as a type's name and that nothing inside the item declares: a class's member type, which its functions' bodies see from the class's end, a template's parameter; a class with bases may have it from them
%% ... the item's names, found in one walk (1.6.218): it was walked for each name that waits, 17 million parts over SWI-Prolog's pl-thread.c
ccl_late_in(Is, I, N) :- memberchk(N, Is), ( ccl_lang(cpp) -> \+ ccl_late_inner(I, N) ; true ).
ccl_late_named(I, Is) :- findall(N, ( ck_sub_term(X, I), compound(X), ( X = id(N) ; X = base(_, [Y]), nonvar(Y), Y = typedef(N) ), atom(N) ), Ns), sort(Ns, Is).
ccl_late_inner(I, N) :- ck_sub_term(X, I), compound(X), ccl_late_inner_(X, I, N), !.
ccl_late_inner_(class(_, N1, Bs, _), _, N) :- ( Bs \== [] -> true ; N1 == N ).
ccl_late_inner_(function(_, _, _, F, _, _, _), _, _) :- \+ atom(F).
ccl_late_inner_(typedef(L, Vs), I, N) :- \+ I = typedef(L, Vs), is_list(Vs), member(var(M, _, _), Vs), M == N.
ccl_late_inner_(X, _, N) :- functor(X, F, _), memberchk(F, [struct, union, enum, enum_class]), arg(1, X, M), M == N, \+ ccl_td_tag(M, _).   % (the typedef's own name, which it gives an unnamed record, is none in its braces)
ccl_late_declares(typedef(_, Vs), N) :- member(var(M, T, _), Vs), ( M == N -> true ; ccl_late_tag(T, N) ), !.
ccl_late_declares('$splice'(Is), N) :- member(I, Is), ccl_late_declares(I, N), !.
ccl_late_declares(declare(_, B), N) :- ccl_late_tag(B, N), !.
ccl_late_declares(declaration(_, _, B, _), N) :- ccl_late_tag(B, N), !.
ccl_late_declares(template(_, _, I), N) :- ccl_late_declares(I, N), !.
ccl_late_declares(using(_, name(Q)), N) :- ( Q = scoped(_, M) -> true ; M = Q ), M == N, !.
ccl_late_declares(include(_, _, _), N) :- ccl_known_typedef(genv, N), !.
ccl_late_tag(T, N) :- ccl_lang(cpp), ck_sub_term(X, T), compound(X), ( X = class(_, M, _, _) -> true ; functor(X, F, 2), memberchk(F, [struct, union, enum, enum_class]), arg(1, X, M) ), M == N, !.
ccl_late_item(Ns, I0, I) :- nb_getval('$ccl_late', Ls), include(ccl_late_is(Ls), Ns, Ms), ( Ms == [] -> I = I0 ; ccl_late_mark(I0, Ms, I) ).
ccl_late_is(Ls, N) :- memberchk(N, Ls).
ccl_late_mark(X, _, X) :- \+ compound(X), !.
ccl_late_mark(base(Q, [typedef(N)]), Ms, base(Q, [typedef(N1)])) :- atom(N), memberchk(N, Ms), !, atom_concat(N, '-@late', N1).
ccl_late_mark(id(N), Ms, id(N1)) :- atom(N), memberchk(N, Ms), !, atom_concat(N, '-@late', N1).
ccl_late_mark(X0, Ms, X) :- X0 =.. [F|As0], ccl_late_marks(As0, Ms, As), X =.. [F|As].
ccl_late_marks([], _, []).
ccl_late_marks([X0|Xs0], Ms, [X|Xs]) :- ccl_late_mark(X0, Ms, X), ccl_late_marks(Xs0, Ms, Xs).
%% ... the reader's table of a typedef: its own name inside its type is unknown there, `typedef int (*F)(F);', and one whose type is by others the name itself is clang's int, the first of them at fault
ccl_late_note(N, T0, T) :- atom(N), nb_current('$ccl_guess', Gs), Gs = [_|_], memberchk(N, Gs), !, ccl_late_mark(T0, [N], T).
ccl_late_note(N, T0, T) :- ( nb_current('$ccl_pend', Ps), memberchk(N, Ps), ccl_late_reaches(T0, N, 20) -> T = base([], [int]) ; T = T0 ).
ccl_late_reaches(T, N, K) :- K > 0, X = base(_, [typedef(M)]), ck_sub_term(X, T), atom(M), ( M == N -> true ; catch(ccl_typedef_find(M, T1), _, fail), K1 is K - 1, ccl_late_reaches(T1, N, K1) ), !.
%% C++'S CLASS THAT A LATER LINE COMPLETES IS INCOMPLETE BEFORE IT (1.6.214; [basic.types.general]/5, [basic.def.odr]/12): `struct A; struct B { A a; }; struct A { int k; };', `A x;', `sizeof(A)', a parameter's and a
%% result's of a definition, `p->k', `p++' and `new A' before the class's body were built with no word -- the desugaring knows each class of the file --, where a class that nothing defines had the words. The reader notes a tag
%% that is named before its body (cpp_bef_tag/2); the file's own classes of those names have the line of their body, lc(Name, Line), and the item that the desugaring walks its own ('$cpp_item_line'). An instance is
%% not asked, whose text may stand before the class and whose use after it, nor a namespace's item
cpp_bef_tag(N, P, L) :- nb_current('$ccl_tag_early', e(Ds, Es)), !, ( memberchk(P, ['{', ':', final]) -> ( memberchk(N, Ds) -> true ; nb_setval('$ccl_tag_early', e([N|Ds], Es)), ( memberchk(N, Es), nb_current('$ccl_inc_defs', Df) -> ccl_here(F, _), nb_setval('$ccl_inc_defs', [d(N, F, L)|Df]) ; true ) ) ; ( memberchk(N, Ds) ; memberchk(N, Es) ) -> true ; nb_setval('$ccl_tag_early', e(Ds, [N|Es])), ccl_inc_forward(N, P, L) ).
cpp_bef_tag(_, _, _).
%% ... AND IN A NAMESPACE, IN A CLASS AND IN A TEMPLATE, WHOSE ITEMS THE DESUGARING'S LINES DO NOT TELL (1.6.294; [basic.types.general]/5, [class.mem.general]/6, [temp.res.general]/6): the reader knows the
%% order of the tokens. A class that it has met declared only is not complete in a member access, under sizeof, alignof and new, as an object and in a function's definition; a use in a class's body waits for
%% the end of the outermost class, where its functions' bodies are complete ([class.mem.general]/6). The words are said at the end of the read, of a class whose body came later in the program's text alone: one
%% that a library's header completes is no such class. `namespace n { struct B; int f(B *p) { return p->x; } struct B { int x; }; }' built, and so did the same over a nested class and in a template
ccl_inc_forward(N, Pn, L) :- ( nb_current('$ccl_tag_fwd', Fs) -> true ; Fs = [] ), ccl_here(F, _), ccl_ns_path_now(P), nb_getval('$ccl_class', Cs0), findall(C, ( Pn == ';', member(C0, Cs0), ccl_class_bare(C0, C) ), Cs1),   % (a member's `struct A a;' declares A in the namespace, `struct A;' alone in the class, [basic.scope.pdecl]/7; 1.6.300)
        reverse(Cs1, Cs), nb_setval('$ccl_tag_fwd', [f(N, F, L, P, Cs)|Fs]).
ccl_inc_use(K, T0, L) :- ( nb_current('$ccl_tag_early', e(Ds, [E|Es])), nonvar(T0), T0 = base(_, [S]), ( S = typedef(C) ; S = struct(C, none) ; S = union(C, none) ; S = class(C, none) ), atom(C), ( S = typedef(_) -> Sp = C ; functor(S, Ky, _), atomic_list_concat([Ky, ' ', C], Sp) ), memberchk(C, [E|Es]), \+ memberchk(C, Ds), ccl_prog_text, nb_current('$ccl_tag_fwd', Fs), memberchk(f(C, F0, L0, P, Cs), Fs),
        ccl_ns_path_now(P1), append(P, _, P1), nb_getval('$ccl_class', Cn), \+ ( nb_current('$ccl_tpnames', Tn), member(Ns, Tn), is_list(Ns), memberchk(C, Ns) ), \+ ( S = typedef(_), catch(ccl_typedef_find(C, T1), _, fail), \+ ( T1 = base(_, [S1]), compound(S1), arg(1, S1, C) ) )
    -> ccl_here(F, _), ( P1 == [], P == [], Cs == [], nb_getval('$ccl_tmpl_depth', 0), \+ ccl_use_in_tmpl, \+ ccl_declared('$tmpld', _) -> Pl = plain ; Pl = apart ), W = w(K, C, F, L, F0, L0, P, Cs, Pl, Sp), ( K \== field, Cn = [_|_] -> V = '$ccl_inc_wait' ; V = '$ccl_inc_seen' ), ( nb_current(V, Ws) -> true ; Ws = [] ), ( memberchk(W, Ws) -> true ; nb_setval(V, [W|Ws]) ) ; true ).
ccl_inc_class_end :- ( nb_getval('$ccl_class', []), nb_current('$ccl_inc_wait', [W|Ws]) -> nb_current('$ccl_tag_early', e(Ds, _)), nb_setval('$ccl_inc_wait', []), findall(X, ( member(X, [W|Ws]), arg(2, X, C), \+ memberchk(C, Ds) ), Xs), nb_current('$ccl_inc_seen', Ss), append(Xs, Ss, Ss1), nb_setval('$ccl_inc_seen', Ss1) ; true ).
ccl_inc_say(File) :- ( ccl_lang(cpp), nb_current('$ccl_reading', []), nb_current('$ccl_inc_seen', [W|Ws]), nb_current('$ccl_tag_early', e(Ds, _)), nb_current('$ccl_inc_defs', Df) -> nb_setval('$ccl_inc_seen', []), reverse([W|Ws], Xs),
        forall(( member(w(K, C, F, L, F0, L0, P, Cs, Pl, Sp), Xs), memberchk(C, Ds), ( Pl == apart -> true ; memberchk(d(C, F, L), Df) ), ( F == File -> true ; ccl_own_header(F) ) ), ( ccl_inc_words(K, Sp, Ms), append(P, Cs, Q0), append(Q0, [C], Q), atomic_list_concat(Q, '::', S), ccl_refuse_noted_on(F, L, Ms, [n(F0, L0, ['forward declaration of \'', S, '\''])]) )) ; true ).
ccl_inc_words(new, C, ['allocation of incomplete type \'', C, '\'']) :- !.
ccl_inc_words(return, C, ['incomplete result type \'', C, '\' in function definition']) :- !.
ccl_inc_words(field, C, ['field has incomplete type \'', C, '\'']) :- !.
ccl_inc_words(K, C, Ws) :- dr_inc_words(K, C, Ws).
ccl_inc_object(T, L) :- ( nb_current('$ccl_tag_early', e(_, [_|_])), nonvar(T), T = base(_, _), nb_current('$ccl_inc_sto', Ws), \+ ( is_list(Ws), member(X, [extern, typedef]), memberchk(X, Ws) ) -> ccl_inc_use(variable, T, L) ; true ).
ccl_inc_field(T, L) :- ( nb_current('$ccl_tag_early', e(_, [_|_])), nonvar(T), T = base(_, _), ccl_lang(cpp), nb_current('$ccl_inc_sto', Ws), \+ ( is_list(Ws), memberchk(static, Ws) ) -> ccl_inc_use(field, T, L) ; true ).
ccl_inc_function(R, Ps, L) :- ( nb_current('$ccl_tag_early', e(_, [_|_])) -> forall(( member(P, Ps), ( P = param(T, _) ; P = param(T, _, _) ) ), ccl_inc_use(variable, T, L)), ccl_inc_use(return, R, L) ; true ).
ccl_inc_member(A, How, L, K) :- ( nb_current('$ccl_tag_early', e(_, [_|_])), ccl_inc_term(A, T0), ccl_unref(T0, T1), ( How == dot -> T = T1 ; nonvar(T1), ( T1 = ptr(_, T) ; T1 = arr(_, T) ) ) -> ccl_inc_use(K, T, L) ; true ).
ccl_inc_term(id(N), T) :- atom(N), ( catch(ccl_declared(N, T0), _, fail) -> T = T0 ; nb_current('$ccl_cls_types', f(_, Ts)), memberchk(N-T, Ts) ).
ccl_inc_term(deref(E), T) :- ccl_inc_term(E, T0), ccl_unref(T0, ptr(_, T)).
ccl_inc_term(index(E, _), T) :- ccl_inc_term(E, T0), ccl_unref(T0, T1), ( T1 = ptr(_, T) ; T1 = arr(_, T) ), !.
ccl_inc_term(addr(E), ptr([], T)) :- ccl_inc_term(E, T0), ccl_unref(T0, T).
ccl_inc_term(cast(T, _), T).
ccl_inc_term(member(E, M), T) :- ccl_inc_term(E, T0), ccl_unref(T0, T1), ccl_inc_field_type(T1, M, T).   % (a member's declared type, 1.6.300: `b.c->x' in a namespace was built with no word)
ccl_inc_term(arrow(E, M), T) :- ccl_inc_term(E, T0), ccl_unref(T0, T1), ( T1 = ptr(_, T2) ; T1 = arr(_, T2) ), !, ccl_inc_field_type(T2, M, T).
ccl_inc_field_type(base(_, [S]), M, T) :- atom(M), ( S = typedef(C) ; S = struct(C, _) ; S = union(C, _) ; S = class(C, none) ; S = class(_, C, _, _) ), !, atom(C), ( ccl_cls_typed_path(genv, [C], Ts), memberchk(M-T, Ts) -> true ; catch(ccl_tag(C, Ms), _, fail), is_list(Ms), memberchk(member(T, M, _), Ms) ), !.
cpp_bef_begin(Units) :- ( nb_current('$ccl_tag_early', e(_, Es)), Es \== [] -> findall(lc(N, L), ( member(unit(Is), Units), cpp_bef_def(Is, N, L), memberchk(N, Es) ), Ls) ; Ls = [] ), nb_setval('$cpp_bef_cls', Ls).
cpp_bef_def(Is, N, L) :- member(I, Is), ( I = extern_c(_, Js), is_list(Js) -> cpp_bef_def(Js, N, L) ; I = include(_, _, file(P, _, unit(Js))), is_list(Js) -> ccl_own_header(P), cpp_bef_def(Js, N, L)   % (a library header's class is complete, its line no line of the file's: `#include <sys/stat.h>' and `struct stat st;' over a cold cache was `variable has incomplete type 'struct stat'', 1.6.219)
    ;   ( I = declare(L, base(_, [S])) ; I = declaration(L, _, base(_, [S]), _) ), ( S = class(_, N, _, Ms) ; S = struct(N, Ms) ; S = union(N, Ms) ), is_list(Ms), atom(N), integer(L) ).
cpp_bef_class(N) :- nb_current('$cpp_bef_cls', Ls), Ls = [_|_], atom(N), memberchk(lc(N, Ld), Ls), nb_current('$cpp_in_lib', no), nb_getval('$cpp_making', []), \+ nb_current('$cpp_ci', [_|_]), \+ ( nb_current('$cpp_ns_at', At), At \== [], At \== none ), nb_current('$cpp_item_line', L), integer(L), L > 0, cpp_bef_before(L, Ld), !.
%% ... an instance's friend is walked where the instance is made, whatever line its template stands at (1.6.268)
cpp_bef_off(G) :- ( nb_current('$cpp_bef_cls', Ls) -> true ; Ls = [] ), nb_setval('$cpp_bef_cls', []), ( catch(G, E, ( nb_setval('$cpp_bef_cls', Ls), throw(E) )) -> nb_setval('$cpp_bef_cls', Ls) ; nb_setval('$cpp_bef_cls', Ls), fail ).
cpp_bef_before(L, Ld) :- ( ccl_line_plain(L, F, L1) -> true ; F = none, L1 = L ), ( ccl_line_plain(Ld, Fd, L2) -> true ; Fd = none, L2 = Ld ), ( F == Fd -> L1 < L2 ; cpp_bef_top(F, L1, A), cpp_bef_top(Fd, L2, B), A < B ).
cpp_bef_top(none, L, L) :- !.
cpp_bef_top(F, _, L) :- catch(dr_top_include_line(F, L), _, fail), integer(L).
%% ... a type of one, its name and as the program writes it
cpp_bef_type(base(_, [S]), N, W) :- ( S = typedef(N) -> W = N ; ( S = struct(N, _), K = struct ; S = union(N, _), K = union ), atom(N), atomic_list_concat([K, ' ', N], W) ), cpp_bef_class(N), !.
cpp_bef_vars(L, Sto, Vs) :- ( nb_current('$cpp_bef_cls', [_|_]), Sto \== extern, Sto \== typedef, is_list(Vs), member(var(_, T0, _), Vs), ( T0 = arr(_, T) -> true ; T = T0 ), cpp_bef_type(T, _, W) -> cpp_refuse(L, incomplete_var(W)) ; true ).
cpp_bef_sig(L, R, Ps) :- ( nb_current('$cpp_bef_cls', [_|_]), is_list(Ps), ( cpp_bef_type(R, _, W), X = incomplete_result(W) ; member(P, Ps), arg(1, P, T), cpp_bef_type(T, _, W), X = incomplete_var(W) ) -> cpp_refuse(L, X) ; true ).
%% ... in the bound of an array, and for a parameter that takes it by value, whether a later line completes it or none
cpp_inc_bounds(L, Vs) :- ( nb_current('$cpp_in_lib', no), is_list(Vs), member(var(_, arr(B, _), _), Vs), compound(B), ck_sub_term(X, B), compound(X), X = sizeof_type(T0), ( T0 = arr(_, T) -> true ; T = T0 ), catch(cpp_inc_class(T, C), _, fail) -> cpp_at_line(L, cpp_inc_refuse(sizeof, C)) ; true ).
cpp_args_inc_check(E) :- ( E = call(id(F), As), atom(F), As = [_|_], nb_current('$cpp_in_lib', no), catch(ccl_declared(F, fn(_, Ps, _)), _, fail), is_list(Ps), cpp_args_inc(Ps, As, C) -> cpp_inc_refuse(argument, C) ; true ).
cpp_args_inc([P|Ps], [A|As], C) :- ( arg(1, P, T), T = base(_, [_]), \+ A = '$refused'(_), catch(cpp_inc_class(T, C0), _, fail) -> C = C0 ; cpp_args_inc(Ps, As, C) ).
%% A NAME THAT ONLY A NAMESPACE NOT AROUND THE USE DECLARES (1.6.214; [basic.lookup.unqual]/4, [namespace.udir]/2): `namespace n { struct Q { }; int zz; } Q x; int f() { return zz; }' was built with no word -- the tables of the
%% types and of the names are flat --, where nothing at file scope declares Q or zz. The reader keeps for each name of a type (t) and of an object or a function (v) that the program's text declares in a namespace the paths
%% of the namespaces (cpp_nsh_put/3), and the names that something else declares too -- the file, a block, a class, a header -- apart (cpp_nsh_else/1). A use is such a name's (cpp_nsh/3) where no path is around it: the
%% namespaces of the place, those of the declarator or of the class's head that the place is in (`int n::f(Q a)', cpp_nsh_decl/2), and those that a using of the program names (cpp_nsh_used/1). A call whose argument may bring
%% its class's namespace is asked nothing (cpp_nsh_adl/1). It is a note of the item, as a name's before its declaration is (ccl_use_note/3), said at the file's end with clang's correction, `; did you mean 'n::Q'?'
cpp_nsh_tab(t, '$ccl_nsh_t').
cpp_nsh_tab(v, '$ccl_nsh_v').
cpp_nsh_tab(m, '$ccl_nsh_p').
cpp_nsh_tab(s, '$ccl_nsh_s').
cpp_nsh_tab(a, '$ccl_nsh_a').
cpp_nsh_open :- nb_setval('$ccl_nsh_adl', []), ccl_nm_open('$ccl_nsh_a'), ccl_nm_open('$ccl_nsh_tf'), ccl_nm_open('$ccl_nsh_t'), ccl_nm_open('$ccl_nsh_v'), ccl_nm_open('$ccl_nsh_e'), ccl_nm_open('$ccl_nsh_m'), ccl_nm_open('$ccl_nsh_b'), ccl_nm_open('$ccl_nsh_p'), ccl_nm_open('$ccl_nsh_s'), ccl_nm_open('$ccl_nsh_x'), ccl_nm_open('$ccl_nsh_f'), nb_setval('$ccl_nsh_any', []), nb_setval('$ccl_nsh_used', []), nb_setval('$ccl_nsh_dep', []), nb_setval('$ccl_nsq', d([])), nb_setval('$ccl_nsh_ta', a(no)).
cpp_nsh_text :- ccl_lang(cpp), \+ nb_current('$ccl_lib_unit', yes), ccl_prog_text.
cpp_nsh_put(_, N, _) :- sub_atom(N, 0, _, _, '$'), !.   % (the read's own, `$rc_num')
cpp_nsh_put(K, N, P) :- cpp_nsh_tab(K, T), ( ccl_nm_get(T, N, Ps) -> true ; Ps = [] ), ( memberchk(P, Ps) -> true ; ccl_nm_put(T, N, [P|Ps]), nb_getval('$ccl_nsh_any', A), ( memberchk(N, A) -> true ; nb_setval('$ccl_nsh_any', [N|A]) ) ).
cpp_nsh_else(N) :- ccl_nm_put('$ccl_nsh_e', N, yes).
%% ... a namespace's alias, which its block, its namespace or the file sees (1.6.290)
cpp_nsh_alias(N) :- ( atom(N), cpp_nsh_text -> ( ccl_in_block -> ccl_fr_add('$ccl_scope', '$nsa'(N)-yes) ; ccl_ns_path_now(P), ( P == [] -> cpp_nsh_else(N) ; cpp_nsh_put(a, N, P) ) ) ; true ).
%% ... a type's name that the program's text puts among the types, and whether something had it there before
cpp_nsh_env(N) :- ( cpp_nsh_text -> ccl_nm_put('$ccl_nsh_m', N, yes) ; true ).
%% ... a template's, whose set the next file of a command finds as the last one left it: the names of the program's text there are the program's again
cpp_nsh_tenv(N) :- ( cpp_nsh_text -> ccl_nm_put('$ccl_nsh_m', N, yes), ( nb_current('$ccl_nsh_ptm', Ns) -> true ; Ns = [] ), nb_setval('$ccl_nsh_ptm', [N|Ns]) ; true ).
cpp_nsh_left(N) :- ( cpp_nsh_text, nb_current('$ccl_nsh_ptm', Ns), memberchk(N, Ns) -> ccl_nm_put('$ccl_nsh_m', N, yes) ; true ).
cpp_nsh_note(K, N) :- ( atom(N), cpp_nsh_text -> ccl_ns_path_now(P), ( ( P == [] ; ccl_in_block ) -> cpp_nsh_else(N) ; cpp_nsh_put(K, N, P) ) ; true ).
%% ... a class's own names, whose path has the classes after the namespaces, c(Class): a member's type, an enumerator and a static member, `T x;' over `struct A { typedef int T; };'
%% ... a tag's or a template's at its head, before its body and its objects use it: `enum class F { X } f = F::X;' beside n's F
cpp_nsh_now(K, N) :- ( nb_getval('$ccl_class', []) -> cpp_nsh_note(K, N) ; true ).
cpp_nsh_class(K, N) :- ( cpp_nsh_text, atom(N), \+ ( K == v, ccl_current_class(N) ) -> ( K == v, \+ ccl_nm_get('$ccl_nsh_v', N, _), ccl_tab_find('$ccl_gscope', N, _) -> cpp_nsh_else(N) ; true ), ( cpp_nsh_here(P), \+ memberchk(c(anon), P), \+ ccl_in_block -> cpp_nsh_put(K, N, P) ; cpp_nsh_else(N) ) ; true ).
cpp_nsh_here(P) :- ccl_ns_path_now(P0), ( nb_current('$ccl_class', Cs) -> true ; Cs = [] ), findall(c(B), ( member(C, Cs), ccl_class_bare(C, B) ), Bs0), reverse(Bs0, Bs), append(P0, Bs, P).
%% ... from the class's body, Ns the names of its members: a friend is declared in the enclosing namespace, no name of the class ([dcl.meaning.general]/2.1), and a static function has the counts of its arguments, a call's correction
cpp_nsh_members(Ts, Ns) :- ( cpp_nsh_text -> cpp_nsh_marked(friend, Ts, 0, Fs), forall(member(N-_, Fs), cpp_nsh_else(N)), forall(member(N, Ns), cpp_nsh_class(v, N)), cpp_nsh_marked(static, Ts, 0, Ss), forall(( member(N-R, Ss), R = [_|_] ), ( ( ccl_nm_get('$ccl_nsh_f', N, Rs) -> true ; Rs = [] ), ccl_nm_put('$ccl_nsh_f', N, [R|Rs]) )) ; true ).
cpp_nsh_marked(_, [], _, []) :- !.
cpp_nsh_marked(_, [tok(p, '}', _)|_], 0, []) :- !.
cpp_nsh_marked(W, [tok(p, P, _)|Ts], D, Fs) :- memberchk(P-I, ['{'-1, '}'-(-1)]), !, D1 is D + I, cpp_nsh_marked(W, Ts, D1, Fs).
cpp_nsh_marked(W, [tok(kw, W, _)|Ts], 0, Fs) :- append(Hs, [tok(p, P, _)|R], Ts), memberchk(P, [';', '{', '(']), !, ( last(Hs, tok(id, N, _)) -> ( P == '(' -> cpp_nsh_commas(R, 0, 0, Rs) ; Rs = [] ), Fs = [N-Rs|Fs1] ; Fs = Fs1 ), cpp_nsh_marked(W, [tok(p, P, 0)|R], 0, Fs1).
cpp_nsh_marked(W, [_|Ts], D, Fs) :- cpp_nsh_marked(W, Ts, D, Fs).
%% ... the least and the most of a list in parentheses, of parameters or of arguments
cpp_nsh_commas([tok(p, ')', _)|_], 0, 0, [0, 0]) :- !.
cpp_nsh_commas([tok(kw, void, _), tok(p, ')', _)|_], 0, 0, [0, 0]) :- !.
cpp_nsh_commas(Ts, D, K, [Mn, Mx]) :- cpp_nsh_commas_(Ts, D, K, none, Mn, Mx).
cpp_nsh_commas_([tok(p, ')', _)|_], 0, K, M, Mn, Mx) :- !, Mx is K + 1, ( M == none -> Mn = Mx ; Mn = M ).
cpp_nsh_commas_([tok(p, ',', _)|Ts], 0, K, M, Mn, Mx) :- !, K1 is K + 1, cpp_nsh_commas_(Ts, 0, K1, M, Mn, Mx).
cpp_nsh_commas_([tok(p, '=', _)|Ts], 0, K, none, Mn, Mx) :- !, cpp_nsh_commas_(Ts, 0, K, K, Mn, Mx).
cpp_nsh_commas_([tok(p, P, _)|Ts], D, K, M, Mn, Mx) :- memberchk(P-I, ['('-1, '['-1, '{'-1, ')'-(-1), ']'-(-1), '}'-(-1)]), !, D1 is D + I, cpp_nsh_commas_(Ts, D1, K, M, Mn, Mx).
cpp_nsh_commas_([_|Ts], D, K, M, Mn, Mx) :- cpp_nsh_commas_(Ts, D, K, M, Mn, Mx).
%% ... what stands after a value's name: no call, or one of a static function that takes as many
cpp_nsh_fits([tok(p, '{', _)|_], _) :- !, fail.
cpp_nsh_fits([tok(p, '(', _)|Ts], N) :- !, ccl_nm_get('$ccl_nsh_f', N, Rs), cpp_nsh_commas(Ts, 0, 0, [_, K]), member([Mn, Mx], Rs), K >= Mn, K =< Mx, !.
cpp_nsh_fits(_, _).
%% ... an object's or a function's name that a header declared before
cpp_nsh_before(N) :- ( atom(N), cpp_nsh_text, ccl_ns_depth_now(D), D > 0, \+ ccl_nm_get('$ccl_nsh_v', N, _), ccl_tab_find('$ccl_gscope', N, _) -> cpp_nsh_else(N) ; true ).
%% ... and one that a header after it declares: the entries of the tables before and after
cpp_nsh_counts(Cs) :- ( ccl_lang(cpp), nb_current('$ccl_nsh_any', [A|As]) -> findall(N-C, ( member(N, [A|As]), cpp_nsh_count(N, C) ), Cs) ; Cs = [] ).
cpp_nsh_count(N, C) :- findall(x, ( member(T, ['$ccl_gscope', '$ccl_typedefs', '$ccl_tags']), ccl_tab_member(T, N, _) ), Xs), length(Xs, C).
cpp_nsh_counted(Cs) :- forall(( member(N-C, Cs), cpp_nsh_count(N, C1), C1 =\= C ), cpp_nsh_else(N)).
%% ... the namespaces of a declarator's or a class's head, and those that a using names
cpp_nsh_decl(Q, O) :- ( nb_current('$ccl_nsq', O) -> true ; O = d([]) ), ( Q = scoped(P, _), is_list(P), ccl_lang(cpp) -> O = d(P0), findall(X, ( member(X0, P), ccl_class_bare(X0, X) ), Px), append(Px, P0, P1), b_setval('$ccl_nsq', d(P1)) ; true ).
cpp_nsh_used(U) :- ( cpp_nsh_text -> ( U = namespace(Q) -> ( Q = scoped(P0, N) -> append(P0, [N], P1) ; P1 = [Q] ), ccl_nsalias_path(P1, P2), last(P2, X), W = ns(X) ; U = name(Q), ( Q = scoped(_, N) -> true ; N = Q ), W = name(N) ), nb_getval('$ccl_nsh_used', Us), ( memberchk(W, Us) -> true ; nb_setval('$ccl_nsh_used', [W|Us]) ) ; true ).
%% ... the name K's, t or v, that no place around declares, its paths
cpp_nsh(K, N, Ps) :- atom(N), ccl_lang(cpp), ccl_use_here(_), findall(P, ( ( K == v -> member(K1, [v, t, m]) ; K1 = K ), cpp_nsh_tab(K1, T), ccl_nm_get(T, N, Ps0), member(P, Ps0) ), Ps), Ps = [P1|_], \+ nb_current('$ccl_use_off', o(yes)),   % (a library's own text is asked nothing, before the tables, 1.6.224)
   
    ( ( K \== s, ccl_nm_get('$ccl_nsh_p', N, _) ; ccl_nm_get('$ccl_nsh_t', N, _) ) -> ccl_nm_get('$ccl_nsh_m', N, _) ; true ), \+ ccl_nm_get('$ccl_nsh_e', N, _), \+ ccl_nm_get('$ccl_prog_names', N, _), cpp_nsh_here(H0), \+ append(P1, _, H0), ccl_ns_open_path(H0, H), nb_getval('$ccl_nsh_used', Us), \+ memberchk(name(N), Us), ( nb_current('$ccl_nsq', d(D)) -> true ; D = [] ),
    \+ ( member(P, Ps), cpp_nsh_seen(P, H, D, Us) ), \+ cpp_nsh_inherits(D, N), \+ ccl_fr_find('$ccl_scope', N, _), \+ ccl_fr_find('$ccl_scope', '$nsa'(N), _), \+ ( ccl_nm_get('$ccl_nsh_a', N, As), member(A, As), cpp_nsh_seen(A, H, D, Us) ), \+ ccl_value_param(N), \+ ( nb_current('$ccl_cls_frame', f(Fs)), ( memberchk(N, Fs) ; Fs \== [], ccl_nm_get('$ccl_nsh_b', N, _) ) ), \+ ( nb_current('$ccl_use_pending', p(Pd)), memberchk(N, Pd) ), \+ ( nb_current('$ccl_tpnames', Tp), member(Ns, Tp), memberchk(N, Ns) ), \+ ( nb_current('$ccl_tp_open', o(To)), memberchk(N, To) ).   % (a template's own, in its head too: `template <class T, T V>' beside a class's enumeration T, 1.6.214)
%% ... a type that the place sees, which a path may begin with where another namespace has a namespace of its name (1.6.300): `n::f()' over b's class n beside an a::n was `use of undeclared identifier 'n'' in every version
cpp_nsh_type_here(N) :- ccl_nm_get('$ccl_nsh_t', N, Ps), cpp_nsh_here(H0), ccl_ns_open_path(H0, H), nb_getval('$ccl_nsh_used', Us), ( nb_current('$ccl_nsq', d(D)) -> true ; D = [] ), member(P, Ps), cpp_nsh_seen(P, H, D, Us), !.
%% ... or that the class of the declarator, or one around it, inherits (1.6.266; [basic.lookup.unqual]/8, [class.member.lookup]): `void B::go(Ver v) { ... }' over `struct A { enum Ver { X, Y }; };
%% struct B : A { void go(Ver); };' was `unknown type name 'Ver'; did you mean 'A::Ver'?': the class's body saw its base's names, and a member's declarator out of it saw the names of the class's own path alone
cpp_nsh_inherits(D, N) :- D = [_|_], ccl_cls_key_enc(E), append(P, _, D), P = [_|_], ccl_cls_known_path(E, P, Ns, _), memberchk(N, Ns), !.
cpp_nsh_seen(P, H, D, Us) :- ccl_ns_open_path(P, Q), ( Q == [] ; append(Q, _, H) ; last(Q, X0), ( X0 = c(X) -> true ; X = X0 ), ( memberchk(ns(X), Us) ; ccl_nsalias_path(D, D1), memberchk(X, D1) ) ), !.
%% ... clang's correction: the one namespace's, whose qualifiers count as edits
cpp_nsh_fix(N, Ps, at(W)) :- \+ nb_current('$dr_no_spell', yes), \+ ( member(P, Ps), member(c(C), P), ccl_known_template(C) ), findall(Q, ( member(P, Ps), \+ memberchk(anon, P), ccl_ns_open_path(P, Q) ), Qs0), sort(Qs0, Qs), cpp_nsh_here(H0), ccl_ns_open_path(H0, H),
    findall(K0-R0, ( member(Q, Qs), cpp_nsh_far(Q, H, K0, R0) ), KRs), keysort(KRs, [K-R|More]), \+ member(K-_, More), atom_length(N, NL), ( K =:= 0 -> true ; NL // K >= 3 -> true ; NL =< 2, K =< NL ), !, cpp_nsh_plain(R, R1), append(R1, [N], R2), atomic_list_concat(R2, '::', W).   % (the nearest of several, 1.6.299; NamespaceSpecifierSet)
cpp_nsh_fix(_, _, none).
%% ... how many names a path has past those of the place's own, written from the file's scope where the place is in a namespace of its first name
cpp_nsh_far(Q, H, K, R) :- cpp_nsh_rest(Q, H, R0), ( R0 = [X|_], \+ X = c(_), memberchk(X, H) -> length(Q, K), R = [''|Q] ; length(R0, K), R = R0 ).
cpp_nsh_plain(P, Q) :- findall(X, ( member(X0, P), ( X0 = c(X) -> true ; X = X0 ) ), Q).
cpp_nsh_rest([X|Q], [X|H], R) :- Q \== [], !, cpp_nsh_rest(Q, H, R).
cpp_nsh_rest(Q, _, Q).
%% ... a type's name among specifiers: its note, and one that has no correction is a name that nothing declares
cpp_nsh_spec(Sc, S0, N0, N) :- ( cpp_nsh(t, N0, Ps) -> cpp_nsh_fix(N0, Ps, X), ( ( Sc == typename, S0 = [_|S1], ( cpp_nsh_stars(S1) ; X == none, ( S1 = [tok(p, ')', _)|_] ; nb_current('$ccl_nsh_ta', a(yes)) ) ) ; X == none, member(Pd, Ps), memberchk(c(_), Pd) ) -> atom_concat(N0, '-@late', N) ; ( Ps = [Pc], memberchk(c(_), Pc) -> cpp_nsh_plain(Pc, Pp), N = scoped(Pp, N0) ; N = N0 ), ( S0 = [tok(_, _, L)|_] -> true ; ccl_here(_, L) ), cpp_nsh_add(type, X, N0, L) ) ; N = N0 ).
cpp_nsh_stars([tok(p, '*', _)|S]) :- ( S = [tok(p, ')', _)|_] -> true ; cpp_nsh_stars(S) ).   % `(Q *) p' and `sizeof(Q *)', an expression to clang, whose name it does not correct
cpp_nsh_add(K, X, N, L) :- cpp_nsh_use_add(nsh(K, X), N, L).
cpp_nsh_use_add(K, N, L) :- ccl_use_here(F), ( nb_current('$ccl_uses', u(Us)) -> true ; Us = [] ), ccl_line_code(F, L, C), b_setval('$ccl_uses', u([use(K, N, C)|Us])).
%% ... a value's that a class's member alone is, corrected to its path; a name that is called keeps the words of the desugaring
cpp_nsh_member([_|S], N, L, E) :- \+ nb_current('$ccl_in_trail', yes), \+ nb_current('$ccl_minit', yes), cpp_nsh_fits(S, N),   % (none in a trailing result's type and in a mem-initializer, whose names may be the parameters, which the read declares for the body: 1.6.219)
    cpp_nsh(v, N, Ps), \+ ( member(P, Ps), \+ memberchk(c(_), P) ), \+ ccl_tab_find('$ccl_gscope', N, _), \+ nb_current('$ccl_ue_any', yes),
    cpp_nsh_fix(N, Ps, X), ( X = at(_), Ps = [P1|_] -> cpp_nsh_plain(P1, Pp), E = scoped(Pp, N), cpp_nsh_add(value, X, N, L) ; atom_concat(N, '-@late', N1), E = id(N1) ).
%% ... a value's or a call's
cpp_nsh_value(K, N, As, L) :- cpp_nsh(v, N, Ps), \+ ( member(Pc, Ps), memberchk(c(_), Pc) ), ( K == call -> ( cpp_nsh_adl(As) -> cpp_nsh_fix(N, Ps, X9), nb_getval('$ccl_nsh_adl', Ad), nb_setval('$ccl_nsh_adl', [adl(N, L, Ps, X9)|Ad]), fail ; true ) ; true ), ( ( K == braced ; ccl_nm_get('$ccl_nsh_p', N, _), \+ ccl_nm_get('$ccl_nsh_v', N, _) ) -> X = none ; cpp_nsh_fix(N, Ps, X) ), cpp_nsh_add(value, X, N, L).
%% ... a base's name, its own and one that a class inherits from it, `Q' in `struct S : n::R' over `struct R : Q'
cpp_nsh_base(Q, S0) :- ( cpp_nsh(t, Q, Ps), S0 = [tok(_, _, L)|_] -> cpp_nsh_fix(Q, Ps, X), cpp_nsh_add(base, X, Q, L) ; true ), ( ( Q = scoped(_, N) -> true ; N = Q ), atom(N), cpp_nsh_text -> ccl_nm_put('$ccl_nsh_b', N, yes) ; true ).
%% ... A CALL THAT AN ARGUMENT'S NAMESPACE MAY FIND IS ASKED WITH ITS TYPES AT HAND (1.6.282; [basic.lookup.argdep]/3, /4): `boost(g)' of an `app::E' found `app::d::boost', a nested
%% namespace's, and `h(x)' another namespace's, with no word
cpp_adl_missed(F, As, W) :- atom(F), nb_current('$ccl_nsh_adl', Ds), Ds \== [], nb_getval('$cpp_in_lib', no), \+ ( nb_current('$cpp_making', Ms), Ms \== [] ), nb_current('$cpp_line', L), cpp_bare_name(F, N), memberchk(adl(N, L, Ps, X), Ds), \+ cpp_local(N),
    \+ ( member(A, As), ( A = init(_) ; cpp_fn_set_src(A) ; \+ ( catch(cpp_arg_type(A, T), _, fail), T \== unknown ) ; cpp_adl_arg_class(A, C), cpp_adl_brings(C, N, Ps) ) ), !,
    cpp_nsh_say(value, N, W0), ( X = at(Q) -> atomic_list_concat([W0, '; did you mean ''', Q, '''?'], W1), ( nb_current('$ccl_src_file', Fl), cpp_nsh_place(Fl, Q, N, L, DL) -> Ns = [n(DL, ['''', Q, ''' declared here'])] ; Ns = [] ) ; W1 = W0, Ns = [] ), cpp_noted(fault([W1]), Ns, W).
cpp_adl_brings(C, _, _) :- cpp_lib_class(C), !.
cpp_adl_brings(C, _, Ps) :- cpp_own_class_path(C, P0), ccl_ns_open_path(P0, P), member(Q0, Ps), ccl_ns_open_path(Q0, Q), Q == P, !.
cpp_adl_brings(C, N, _) :- catch('$cpp_friend_inst'(C, Fs), _, fail), member(function(_, _, _, F, _, _, _), Fs), atom(F), cpp_bare_name(F, N), !.
cpp_adl_brings(C, N, _) :- catch('$cpp_afriend'(C, fn(K)), _, fail), atom(K), cpp_bare_name(K, N), !.
cpp_nsh_adl(As) :- member(A, As), \+ ccl_use_lit_arg(A), \+ ( catch(ccl_type_of(A, T0), _, fail), nonvar(T0), catch(once(ccl_resolve_type(T0, T)), _, fail), ccl_is_arith(T), \+ cpp_enum_type(T, _) ), !.   % (an enumeration brings its namespace, 1.6.282; [basic.lookup.argdep]/3.3: `to(s::B)' over `int to(E)' of s was `use of undeclared identifier 'to'')
%% ... the first name of a path and a template's name before its arguments: a class's or a namespace's of a namespace, `Q::s', and a template's; a variable template's name has no correction
cpp_nsh_tmpl(I, N) :- cpp_nsh_note(m, N), ( I = declaration(_, _, _, [var(_, T, _)|_]), T \= fn(_, _, _), atom(N), cpp_nsh_text -> ccl_nm_put('$ccl_nsh_x', N, yes) ; true ), ( atom(N), ccl_tmpl_is_fn(I), cpp_nsh_text -> ccl_nm_put('$ccl_nsh_tf', N, yes) ; true ).
ccl_tmpl_is_fn(I) :- functor(I, function, _), !.
ccl_tmpl_is_fn(declaration(_, _, _, [var(_, fn(_, _, _), _)|_])).
cpp_nsh_seg(Mode, S0, [tok(_, _, L)|_], S, S) :- ( S0 = tmpl(N, _), cpp_nsh(m, N, Ps) -> ( Mode == expr, S = [tok(p, '(', _)|_] -> true ; cpp_nsh_tmpl_note(Mode, N, Ps, L) )
    ;   atom(S0), S = [tok(p, '::', _)|_], ( cpp_nsh(t, S0, Ps) -> \+ cpp_nsh_space(S0) ; \+ cpp_nsh_type_here(S0), cpp_nsh(s, S0, Ps) ) -> cpp_nsh_fix(S0, Ps, X), cpp_nsh_add(value, X, S0, L)
    ;   true ).
cpp_nsh_tmpl_note(Mode, N, Ps, L) :- ( ccl_nm_get('$ccl_nsh_x', N, _) -> X = none ; cpp_nsh_fix(N, Ps, X) ), ( Mode == type -> K = tmpl ; K = value ), cpp_nsh_add(K, X, N, L).
%% ... and a template's with arguments that is called: the namespace of a class among the call's arguments finds it, `get<2>(t)' over ns::T (C++20's P0846; clang++ takes it before C++20 with a warning), and a call with no
%% argument has no correction (1.6.218)
cpp_nsh_tcall(N, As, L) :- cpp_nsh(m, N, Ps), !, ( \+ ccl_nm_get('$ccl_nsh_tf', N, _) -> cpp_nsh_tmpl_note(expr, N, Ps, L) ; As == [] -> cpp_nsh_add(value, none, N, L) ; ( cpp_nsh_adl(As) -> true ; cpp_nsh_tmpl_note(expr, N, Ps, L) ), ( \+ ccl_std_at_least(20) -> ccl_say_note(L, 'use of function template name with no prior declaration in function call with explicit template arguments is a C++20 extension', ' [-Wc++20-extensions]', []) ; true ) ).
cpp_nsh_tcall(_, _, _).
%% ... a type's name before `::' that a namespace around has too, `b::b' in a beside the b of a::b (1.6.219; [basic.lookup.qual.general]/1)
cpp_nsh_space(N) :- cpp_nsh_tab(s, T), ccl_nm_get(T, N, Ps), cpp_nsh_here(H0), ccl_ns_open_path(H0, H), member(P, Ps), cpp_nsh_seen(P, H, [], []), !.
%% ... clang++ reads the path of a declarator's name twice
cpp_nsh_again(scoped([S|_], _)) :- atom(S), nb_current('$ccl_uses', u([U|Us])), U = use(nsh(value, at(_)), S, _), !, b_setval('$ccl_uses', u([U, U|Us])).
cpp_nsh_again(_).
%% C++'S CLASS OR ENUMERATION THAT AN OBJECT OF ITS NAME HIDES (1.6.214; [basic.scope.hiding]/2): `struct P { int k; }; int f(int P) { P x; }' was built; clang++ goes on with the type, as in C (ccl_tagless/6), and a
%% typedef's name is the object, whose declaration is no declaration then
cpp_hid_tag(N) :- ccl_lang(cpp), catch(ccl_tag(N, _), _, fail), !.
cpp_hid_note(S0, N) :- ( ccl_lang(cpp), atom(N), S0 = [tok(_, _, L)|_], ccl_use_here(_), \+ nb_current('$ccl_use_off', o(yes)), cpp_hid_obj(N), cpp_hid_tag(N) -> cpp_nsh_add(hid, none, N, L) ; true ).
cpp_hid_obj(N) :- ccl_object_hid(N), !.
cpp_hid_obj(N) :- ccl_nm_get('$ccl_prog_names', N, _), \+ ccl_in_block, nb_getval('$ccl_class', []), ccl_ns_path_now([]), \+ ccl_fr_find('$ccl_scope', N, _).
cpp_hid_place(F, N, L, K, DL) :- catch(dr_en_toks(F, Ts), _, fail), findall(K0, ( append(_, [tok(kw, K0, L0), tok(id, N, _)|_], Ts), memberchk(K0, [struct, class, union, enum]), integer(L0), L0 =< L ), Ks), last(Ks, K),
    findall(L1, ( append(_, [tok(Kp, Vp, _), tok(id, N, L1), tok(p, O, _)|_], Ts), integer(L1), L1 =< L, memberchk(O, [';', ',', ')', '=', '[', '{', '(', ':']), \+ ( Kp == kw, memberchk(Vp, [struct, class, union, enum, return, sizeof]) ), ( Kp == id ; Kp == kw ; Kp == p, memberchk(Vp, ['*', '&', '&&', ',']) ) ), Ls), last(Ls, DL).
%% ... the class whose constructor is read, in it or out of it
cpp_deleg_class(C) :- ( ccl_current_class(C0) -> C = C0 ; nb_current('$ccl_nsq', d(D)), D \== [], last(D, C) ), atom(C), !.
%% ... said at the file's end
cpp_nsh_words(Us0, Us) :- partition(cpp_nsh_use, Us0, Vs, Us), cpp_nsh_words_(Vs, []).
cpp_nsh_words_([], _).
cpp_nsh_words_([V|Vs], Bs) :- findall(x, member(V, Bs), Es), length(Es, K), cpp_nsh_word(V, K), cpp_nsh_words_(Vs, [V|Bs]).   % one name twice on a line is two errors
cpp_nsh_use(use(nsh(_, _), _, _)).
cpp_nsh_word(use(nsh(hid, _), N, C), K0) :- !, ( ccl_line_plain(C, F, L) -> true ; nb_getval('$ccl_use_soft_file', F), L = C ), ( cpp_hid_place(F, N, L, K, DL) -> Ns = [n(F, DL, [K, ' ''', N, ''' is hidden by a non-type declaration of ''', N, ''' here'])] ; K = struct, Ns = [] ),
    atomic_list_concat(['must use ''', K, ''' tag to refer to type ''', N, ''' in this scope'], W), ccl_ref_note(F, L, [W], Ns), ccl_soft(error(refusal(W, here(F, L)), again(K0))).
cpp_nsh_word(use(nsh(K, X), N, C), K0) :- ( ccl_line_plain(C, F, L) -> true ; nb_getval('$ccl_use_soft_file', F), L = C ), cpp_nsh_say(K, N, W0), ( X = at(Q) -> atomic_list_concat([W0, '; did you mean ''', Q, '''?'], W), ( cpp_nsh_place(F, Q, N, L, DL) -> Ns = [n(F, DL, ['''', Q, ''' declared here'])] ; Ns = [] ) ; W = W0, Ns = [] ), ccl_ref_note(F, L, [W], Ns), ccl_soft(error(refusal(W, here(F, L)), again(K0))).
cpp_nsh_say(said(W), _, W).
cpp_nsh_say(type, N, W) :- atomic_list_concat(['unknown type name ''', N, ''''], W).
cpp_nsh_say(value, N, W) :- atomic_list_concat(['use of undeclared identifier ''', N, ''''], W).
cpp_nsh_say(tmpl, N, W) :- atomic_list_concat(['no template named ''', N, ''''], W).
cpp_nsh_say(base, _, 'expected class name') :- nb_current('$dr_no_spell', yes), !.
cpp_nsh_say(base, N, W) :- atomic_list_concat(['unknown class name ''', N, ''''], W).
%% ... the last declaration of the name in the file's text before the use, in a namespace's braces alone
cpp_nsh_place(F, _, N, L, DL) :- catch(dr_en_toks(F, Ts), _, fail), cpp_nsh_scan(Ts, [], N, L, none, DL), integer(DL).
cpp_nsh_scan([], _, _, _, DL, DL).
cpp_nsh_scan([T|Ts], St, N, L, D0, DL) :-
    (   T = tok(kw, namespace, _), cpp_nsh_ns(Ts, Ts1) -> ( Ts = [tok(id, N, L1)|_], integer(L1), L1 =< L -> D1 = L1 ; D1 = D0 ), cpp_nsh_scan(Ts1, [ns|St], N, L, D1, DL)
    ;   T = tok(kw, K, _), memberchk(K, [struct, class, union, enum]), ( St == [] ; St = [ns|_] ), ( K == enum, Ts = [tok(kw, K1, _)|Ts2], memberchk(K1, [struct, class]) -> true ; Ts2 = Ts ), cpp_nsh_head(Ts2, Ts1) -> ( once(member(tok(id, X, L1), Ts2)) -> true ; true ), ( X == N, St = [ns|_], integer(L1), L1 =< L -> D1 = L1 ; D1 = D0 ), cpp_nsh_scan(Ts1, [ns|St], N, L, D1, DL)
    ;   T = tok(p, O, _), memberchk(O, ['{', '(']) -> cpp_nsh_scan(Ts, [O|St], N, L, D0, DL)
    ;   T = tok(p, O, _), memberchk(O, ['}', ')']) -> ( St = [_|St1] -> true ; St1 = [] ), cpp_nsh_scan(Ts, St1, N, L, D0, DL)
    ;   T = tok(p, '=', _), St = [ns|_] -> cpp_nsh_scan(Ts, [init|St], N, L, D0, DL)   % an initializer declares nothing
    ;   T = tok(p, O, _), memberchk(O, [';', ',']), St = [init|St1] -> cpp_nsh_scan(Ts, St1, N, L, D0, DL)
    ;   T = tok(id, N, L1), integer(L1), L1 =< L, St = [ns|_], Ts = [tok(p, O, _)|_], memberchk(O, [';', '{', ':', '=', ',', '(', '[', '}']) -> cpp_nsh_scan(Ts, St, N, L, L1, DL)
    ;   cpp_nsh_scan(Ts, St, N, L, D0, DL) ).
cpp_nsh_head([tok(p, '{', _)|Ts], Ts) :- !.
cpp_nsh_head([tok(K, V, _)|Ts0], Ts) :- ( K == id -> true ; K == p, memberchk(V, ['::', ':', ',', '<', '>']) ; K == kw, memberchk(V, [public, private, protected, virtual, unsigned, signed, char, short, int, long]) ), cpp_nsh_head(Ts0, Ts).
cpp_nsh_ns([tok(p, '{', _)|Ts], Ts) :- !.
cpp_nsh_ns([tok(K, V, _)|Ts0], Ts) :- ( K == id -> true ; K == p, V == '::' ; K == kw, V == inline ), cpp_nsh_ns(Ts0, Ts).
%% A NAME OF std WRITTEN BARE IN A FILE THAT BRINGS NONE ([basic.lookup.unqual]; 1.6.214): `string s = "a"; cout << s << endl;' with no `using' built, std's names being the
%% bare ones in the desugaring, where clang++ has `unknown type name 'string'; did you mean 'std::string'?' and `'std::string' declared here'. The commonest names are asked, each
%% at each use, where every place of the name in the file is a use of one -- a name that the program declares, a member's, a local's or a macro file's type, is asked nothing.
%% The words are the place's: a class template's `no template named', what an expression or a template's argument names `use of undeclared identifier'
ccl_std_bare(F, Is) :- ( ccl_lang(cpp), \+ nb_current('$ccl_prog_using', yes), \+ ccl_lang_of_file(F, c), \+ ( nb_current('$ccl_instances', [_|_]) ), catch(( dr_en_toks(F, Ts0), ccl_sb_live(F, Ts0, Ts) ), _, fail), setof(N, Ln^( member(tok(id, N, Ln), Ts), ccl_std_name(N) ), Ns0), ccl_sb_not_own(Is, F, Ns0, Ns) -> ccl_sb_walk(Ts, none, [], Os0, []), ccl_sb_named(Ns, Os0, Os), length(Ts, K), ccl_sb_say(Os, F, K) ; true ).
%% ... a line that the run skipped holds no use, and its tokens keep their places
ccl_sb_live(F, Ts0, Ts) :- dr_file_skips(F, Sk), ( Sk == [] -> Ts = Ts0 ; findall(T, ( member(T0, Ts0), ( arg(3, T0, L), member(s(A, B), Sk), L >= A, L =< B -> T = gone ; T = T0 ) ), Ts) ).
%% ... nor a name that a header of the program writes: a member type of a base, a macro's
ccl_sb_not_own(Is, F, Ns0, Ns) :- findall(H, ( ck_sub_term(X, Is), compound(X), X = include(_, _, file(H, _, _)), atom(H), H \== F, \+ catch(ir_hdr_lib_path(H), _, fail) ), Hs0), sort(Hs0, Hs), findall(HTs, ( member(H, Hs), catch(dr_en_toks(H, HTs), _, fail) ), HTss), length(Hs, K), length(HTss, K),
    findall(N, ( member(N, Ns0), \+ ( member(HTs, HTss), memberchk(tok(id, N, _), HTs) ), \+ catch(pp_macro(N, _, _), _, fail) ), Ns).
%% ... of a header that the unit read, by its guard: `map<int, int> m;' with no <map> is another rule's, `no template named 'map''
ccl_std_name(N) :- atom(N), ccl_std_home(N, _, Rel, _), !, \+ ccl_nm_get('$ccl_prog_names', N, _), upcase_atom(Rel, U0), atom_codes(U0, Cs0), findall(C, ( member(C0, Cs0), ( memberchk(C0, [0'/, 0'.]) -> C = 0'_ ; C = C0 ) ), Cs), atom_codes(U, Cs), atom_concat('_LIBCPP_', U, G), pp_defined(G).
%% each place of a name, o(Name, Line, Number of the tokens to it, Use), an argument's before the template-id's that holds it; Use is no where the place declares the name
ccl_sb_walk(Ts, Pv, St, Os, Os1) :- ccl_sb_walk(Ts, 1, Pv, St, Os, Os1).
ccl_sb_walk([], _, _, _, Os, Os).
ccl_sb_walk([T|Ts], I, Pv, St0, Os, Os2) :- I1 is I + 1,
    (   T = tok(id, N, L), \+ memberchk(out, St0), ccl_std_home(N, K, _, _), ( Pv = tok(p, Q, _), memberchk(Q, ['::', '.', '->', '.*', '->*']) -> memberchk(head, St0), U = no ; memberchk(mac, St0) -> U = no ; ccl_sb_use(K, Pv, Ts, St0, U) -> true ; U = no ) -> O = o(N, L, I, U),
        ( K == tmpl, Ts = [tok(p, '<', _)|_] -> Os = Os1, St = St0, Pv1 = held(O) ; Os = [O|Os1], St = St0, Pv1 = T )
    ;   T = tok(p, '<', _), ccl_sb_angle(Pv) -> ( Pv = held(O) -> St = [a(O)|St0] ; St = [a(none)|St0] ), Os = Os1, Pv1 = T
    ;   T = tok(id, std, _), Pv = tok(kw, namespace, _) -> St = St0, Os = Os1, Pv1 = nsstd
    ;   T = tok(kw, W, _), memberchk(W, [struct, class]), ccl_sb_head(Ts) -> St = [head|St0], Os = Os1, Pv1 = T
    ;   T = tok(kw, W, _), memberchk(W, [struct, class]), ( Ts = [tok(p, '::', _)|Ts9] -> true ; Ts9 = Ts ), Ts9 = [tok(id, std, _), tok(p, '::', _), tok(id, _, _), tok(p, '<', _)|_] -> St = [stdhead|St0], Os = Os1, Pv1 = T
    ;   T = tok(p, X, _), memberchk(X, ['(', '[', '{']) -> ccl_sb_open(X, Pv, St0, St), Os = Os1, Pv1 = T
    ;   T = tok(p, X, _), memberchk(X, [')', ']', '}']) -> ccl_sb_shut(St0, St, Os, Os1), Pv1 = T
    ;   T = tok(p, X, _), memberchk(X, ['>', '>>']), St0 = [a(_)|_] -> ccl_sb_close(St0, St01, Os, Os01), ( X == '>>', St01 = [a(_)|_] -> ccl_sb_close(St01, St, Os01, Os1) ; St = St01, Os1 = Os01 ), Pv1 = T
    ;   St = St0, Os = Os1, Pv1 = T ),
    ccl_sb_walk(Ts, I1, Pv1, St, Os1, Os2).
%% ... the braces of a `namespace std', whose names are bare there; the parentheses of a macro, which may paste or spell what stands in them; and a class's head, whose bases'
%% names the class's members have bare
ccl_sb_open('{', nsstd, St, [out|St]) :- !.
ccl_sb_open('{', _, [head|St], ['{'|St]) :- !.
ccl_sb_open('{', _, [stdhead|St], [out|St]) :- !.   % ... and a specialization's of one of its templates (1.6.284; [basic.lookup.unqual]): `template <> struct std::hash<K> { size_t operator()(const K &k) const { string t = k.s; ... } };'
ccl_sb_open('(', tok(id, M, _), St, [mac|St]) :- catch(pp_macro(M, _, _), _, fail), !.
ccl_sb_open(X, _, St, [X|St]).
ccl_sb_head([tok(id, _, _), tok(p, X, _)|_]) :- memberchk(X, [':', '<']).
ccl_sb_head([tok(id, _, _), tok(id, final, _)|_]).
ccl_sb_close([a(O)|St], St, Os, Os1) :- ( O == none -> Os = Os1 ; Os = [O|Os1] ).
ccl_sb_shut([a(O)|St0], St, Os, Os1) :- !, ccl_sb_close([a(O)|St0], St01, Os, Os01), ccl_sb_shut(St01, St, Os01, Os1).
ccl_sb_shut([_|St], St, Os, Os).
ccl_sb_shut([], [], Os, Os).
ccl_sb_angle(held(_)).
ccl_sb_angle(tok(kw, _, _)).
ccl_sb_angle(tok(id, N, _)) :- catch(ccl_known_template(N), _, fail).
%% what the place says: a declarator's place is none's use, `int list', `*set', `[map]', `{ list, set }'
ccl_sb_use(K, Pv, Ts, St, U) :- \+ ccl_sb_declares(Pv, Ts, St), ccl_sb_next(K, Ts), ( K == type -> ( Ts = [tok(p, X, _)|_], memberchk(X, ['::', '(', '{']), \+ Pv = tok(kw, new, _) -> U = ident ; U = type ) ; K == tmpl -> ( St = [a(_)|_] -> U = ident ; U = tmpl ) ; U = ident ).
ccl_sb_declares(held(_), _, _).
ccl_sb_declares(tok(id, _, _), _, _).
ccl_sb_declares(tok(p, X, _), _, _) :- memberchk(X, ['*', '&', '&&', '[', '~', ']', ')']).
ccl_sb_declares(tok(p, X, _), [T|_], _) :- memberchk(X, ['>', '>>']), \+ T = tok(id, _, _), \+ T = tok(p, '<', _).
ccl_sb_declares(tok(p, X, _), [tok(p, Y, _)|_], St) :- memberchk(X, ['{', ',']), memberchk(Y, [',', '}', '=', ']']), \+ St = [a(_)|_].
ccl_sb_declares(tok(kw, W, _), _, _) :- \+ memberchk(W, [const, volatile, static, extern, inline, constexpr, constinit, thread_local, mutable, explicit, virtual, friend, typedef, throw, return, new, else, do, case, sizeof, public, private, protected, noexcept, requires, co_return, co_yield, co_await]).
ccl_sb_next(obj, [tok(p, X, _)|_]) :- memberchk(X, ['<<', '>>', '.']).
ccl_sb_next(man, [tok(p, X, _)|_]) :- memberchk(X, [';', '<<', ')', ',']).
ccl_sb_next(tmpl, [tok(p, '<', _)|_]).
ccl_sb_next(type, [tok(id, _, _)|_]).
ccl_sb_next(type, [tok(p, X, _)|_]) :- memberchk(X, ['*', '&', '&&', '::', '(', '{', '>', '>>', ')', ',']).
ccl_sb_next(type, [tok(kw, W, _)|_]) :- memberchk(W, [const, operator]).
%% the names whose every place is a use
ccl_sb_named(Ns, Os0, Os) :- findall(N, ( member(N, Ns), \+ memberchk(o(N, _, _, no), Os0) ), Ns1), findall(O, ( member(O, Os0), O = o(N, _, _, _), memberchk(N, Ns1) ), Os).
ccl_sb_say([], _, _).
ccl_sb_say([o(N, L, I, U)|Os], F, K) :- ccl_std_home(N, _, Rel, Tx), !, ccl_sb_word(U, N, W), atomic_list_concat(['\'std::', N, '\' declared here'], NW), ( catch(ccl_sb_home(Rel, Tx, P, HL), _, fail) -> ccl_ref_note(F, L, [W], [n(P, HL, [NW])]) ; true ), R is K - I, ccl_refuse_on(F, L, [W], left(R)), ccl_sb_say(Os, F, K).
ccl_sb_word(type, N, W) :- atomic_list_concat(['unknown type name \'', N, '\'; did you mean \'std::', N, '\'?'], W).
ccl_sb_word(tmpl, N, W) :- atomic_list_concat(['no template named \'', N, '\'; did you mean \'std::', N, '\'?'], W).
ccl_sb_word(ident, N, W) :- atomic_list_concat(['use of undeclared identifier \'', N, '\'; did you mean \'std::', N, '\'?'], W).
%% the declaration's line in the header, by its own text as clang 23's libc++ has it; another libc++ that writes it otherwise has no note
ccl_sb_home(Rel, Tx, P, L) :- ccl_include_path(Ds), member(D, Ds), atom(D), sub_atom(D, _, _, 0, 'c++/v1'), ccl_dir_file(D, Rel, P), !, dr_file_lines(P, Ss), nth1(L, Ss, S0), atom_string(A, S0), ccl_sb_trimmed(A, Tx), !.
ccl_sb_trimmed(A, Tx) :- sub_atom(A, B, _, 0, Tx), sub_atom(A, 0, B, _, H), atom_codes(H, Cs), \+ ( member(C, Cs), C =\= 0' , C =\= 9 ), !.
ccl_std_home(string, type, '__fwd/string.h', 'using string = basic_string<char>;').
ccl_std_home(wstring, type, '__fwd/string.h', 'using wstring = basic_string<wchar_t>;').
ccl_std_home(u16string, type, '__fwd/string.h', 'using u16string = basic_string<char16_t>;').
ccl_std_home(u32string, type, '__fwd/string.h', 'using u32string = basic_string<char32_t>;').
ccl_std_home(string_view, type, '__fwd/string_view.h', 'typedef basic_string_view<char> string_view;').
ccl_std_home(basic_string, tmpl, 'string', 'class basic_string {').
ccl_std_home(vector, tmpl, '__vector/vector.h', 'class vector {').
ccl_std_home(array, tmpl, 'array', 'struct array {').
ccl_std_home(deque, tmpl, 'deque', 'class deque {').
ccl_std_home(list, tmpl, 'list', 'class list : private __list_imp<_Tp, _Alloc> {').
ccl_std_home(forward_list, tmpl, 'forward_list', 'class forward_list : private __forward_list_base<_Tp, _Alloc> {').
ccl_std_home(map, tmpl, 'map', 'class map {').
ccl_std_home(multimap, tmpl, 'map', 'class multimap {').
ccl_std_home(set, tmpl, 'set', 'class set {').
ccl_std_home(multiset, tmpl, 'set', 'class multiset {').
ccl_std_home(unordered_map, tmpl, 'unordered_map', 'class unordered_map {').
ccl_std_home(unordered_set, tmpl, 'unordered_set', 'class unordered_set {').
ccl_std_home(unordered_multimap, tmpl, 'unordered_map', 'class unordered_multimap {').
ccl_std_home(unordered_multiset, tmpl, 'unordered_set', 'class unordered_multiset {').
ccl_std_home(stack, tmpl, 'stack', 'class stack {').
ccl_std_home(queue, tmpl, 'queue', 'class queue {').
ccl_std_home(priority_queue, tmpl, 'queue', 'class priority_queue {').
ccl_std_home(pair, tmpl, '__utility/pair.h', 'struct pair').
ccl_std_home(tuple, tmpl, 'tuple', 'class _LIBCPP_NO_SPECIALIZATIONS tuple {').
ccl_std_home(optional, tmpl, 'optional', 'class _LIBCPP_DECLSPEC_EMPTY_BASES optional').
ccl_std_home(variant, tmpl, 'variant', 'class _LIBCPP_DECLSPEC_EMPTY_BASES _LIBCPP_NO_SPECIALIZATIONS variant').
ccl_std_home(any, type, 'any', 'class any {').
ccl_std_home(function, tmpl, '__functional/function.h', 'class function; // undefined').
ccl_std_home(unique_ptr, tmpl, '__memory/unique_ptr.h', 'class _LIBCPP_UNIQUE_PTR_TRIVIAL_ABI unique_ptr {').
ccl_std_home(shared_ptr, tmpl, '__memory/shared_ptr.h', 'class _LIBCPP_SHARED_PTR_TRIVIAL_ABI shared_ptr {').
ccl_std_home(weak_ptr, tmpl, '__memory/shared_ptr.h', 'class _LIBCPP_SHARED_PTR_TRIVIAL_ABI weak_ptr {').
ccl_std_home(bitset, tmpl, 'bitset', 'class bitset : private __bitset<_Size == 0 ? 0 : (_Size - 1) / (sizeof(size_t) * CHAR_BIT) + 1, _Size> {').
ccl_std_home(initializer_list, tmpl, 'initializer_list', 'class _LIBCPP_NO_SPECIALIZATIONS initializer_list {').
ccl_std_home(atomic, tmpl, '__atomic/atomic.h', 'struct atomic : public __atomic_base<typename __check_atomic_mandates<_Tp>::type> {').
ccl_std_home(thread, type, '__thread/thread.h', 'class _LIBCPP_EXPORTED_FROM_ABI thread {').
ccl_std_home(mutex, type, '__mutex/mutex.h', 'class _LIBCPP_EXPORTED_FROM_ABI _LIBCPP_CAPABILITY("mutex") mutex {').
ccl_std_home(lock_guard, tmpl, '__mutex/lock_guard.h', 'class _LIBCPP_SCOPED_LOCKABLE lock_guard {').
ccl_std_home(unique_lock, tmpl, '__mutex/unique_lock.h', 'class unique_lock {').
ccl_std_home(ostream, type, '__fwd/ostream.h', 'using ostream = basic_ostream<char>;').
ccl_std_home(istream, type, '__fwd/istream.h', 'using istream  = basic_istream<char>;').
ccl_std_home(iostream, type, '__fwd/istream.h', 'using iostream = basic_iostream<char>;').
ccl_std_home(stringstream, type, '__fwd/sstream.h', 'using stringstream  = basic_stringstream<char>;').
ccl_std_home(ostringstream, type, '__fwd/sstream.h', 'using ostringstream = basic_ostringstream<char>;').
ccl_std_home(istringstream, type, '__fwd/sstream.h', 'using istringstream = basic_istringstream<char>;').
ccl_std_home(ifstream, type, '__fwd/fstream.h', 'using ifstream = basic_ifstream<char>;').
ccl_std_home(ofstream, type, '__fwd/fstream.h', 'using ofstream = basic_ofstream<char>;').
ccl_std_home(fstream, type, '__fwd/fstream.h', 'using fstream  = basic_fstream<char>;').
ccl_std_home(exception, type, '__exception/exception.h', 'class _LIBCPP_EXPORTED_FROM_ABI exception {').
ccl_std_home(runtime_error, type, 'stdexcept', 'class _LIBCPP_EXPORTED_FROM_ABI runtime_error : public exception {').
ccl_std_home(logic_error, type, 'stdexcept', 'class _LIBCPP_EXPORTED_FROM_ABI logic_error : public exception {').
ccl_std_home(invalid_argument, type, 'stdexcept', 'class _LIBCPP_EXPORTED_FROM_ABI invalid_argument : public logic_error {').
ccl_std_home(out_of_range, type, 'stdexcept', 'class _LIBCPP_EXPORTED_FROM_ABI out_of_range : public logic_error {').
ccl_std_home(bad_alloc, type, '__new/exceptions.h', 'class _LIBCPP_EXPORTED_FROM_ABI bad_alloc : public exception {').
ccl_std_home(cout, obj, 'iostream', 'extern _LIBCPP_EXPORTED_FROM_ABI ostream cout;').
ccl_std_home(cin, obj, 'iostream', 'extern _LIBCPP_EXPORTED_FROM_ABI istream cin;').
ccl_std_home(cerr, obj, 'iostream', 'extern _LIBCPP_EXPORTED_FROM_ABI ostream cerr;').
ccl_std_home(clog, obj, 'iostream', 'extern _LIBCPP_EXPORTED_FROM_ABI ostream clog;').
ccl_std_home(endl, man, '__ostream/basic_ostream.h', '_LIBCPP_HIDE_FROM_ABI inline basic_ostream<_CharT, _Traits>& endl(basic_ostream<_CharT, _Traits>& __os) {').
ccl_std_home(numeric_limits, tmpl, 'limits', 'class numeric_limits : private __libcpp_numeric_limits<_Tp> {').
ccl_std_home(less, tmpl, '__functional/operations.h', 'struct less : __binary_function<_Tp, _Tp, bool> {').
ccl_std_home(greater, tmpl, '__functional/operations.h', 'struct greater : __binary_function<_Tp, _Tp, bool> {').
