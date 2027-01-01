%% library(ccl_pragma) -- THE WORDS OF A PRAGMA THAT IS NOT WELL FORMED, AND WHAT CLANG'S OWN PRAGMAS SAY (1.6.218)
%%
%%   pg_words(+Rest, +L, +F)    the text after `#pragma', or a _Pragma's, at line L of the program's file F: each word that clang's
%%                              handler of it says, by pp_warn/4; it succeeds always and takes no part of the pragma's effect
%%   pg_mark(+K, +Rest, +L, +F) `#pragma clang deprecated', `restrict_expansion' and `final' of a macro, kept in '$pp_marks'
%%   pg_region(+N, +Rest, +L, +F)   `assume_nonnull', `arc_cf_code_audited' and `unsafe_buffer_usage', begin and end
%%   pg_dependency(+Rest, +L, +F, -Out)   GCC's `#pragma GCC dependency'
%%
%% The rules are clang 23's PragmaHandlers of its Lex and its Parse, each word asked of it (the lists' topic `pragma'). A pragma that a
%% handler ignores for its form does nothing here too: the readers of the well-formed ones (pp_directive_/8) take no other form.
%% The preprocessor's handlers read the line as it is written, the parser's with its macros expanded, and -E has the first ones' alone.

pg_words(Rest, L, F) :- ( pg_key(Rest, K, R), pg_read(K, R, Ts) -> ( pg_fault(K, Ts, M, Fl) -> pg_say(M, Fl, L, F) ; true ), ( pg_place(K, Ts, M2) -> ( M2 = w(M3) -> pp_warn(F, L, [M3], ' [-Wignored-pragmas]') ; pp_warn(F, L, [M2], error) ) ; true ), ( pg_hint(K, Ts, Hs) -> pg_hint_put(Hs, L, F) ; true ) ; true ).
pg_read(K, R, Ts) :- ( pg_early(K) -> R1 = R ; nb_current('$pp_spelled_out', yes) -> fail ; pg_late(K), catch(pp_computed_codes(R, R1), _, fail) ), pp_lex_body(R1, Ts0), pg_toks(Ts0, Ts), !.
pg_say(M, Fl, L, F) :- ( Fl = [_|_] -> Ws = Fl ; Ws = [M-Fl] ), forall(member(M1-F1, Ws), ( pg_flag(F1, F2), pp_warn(F, L, [M1], F2) )).
pg_flag(ig, ' [-Wignored-pragmas]') :- !.
pg_flag(un, ' [-Wunknown-pragmas]') :- !.
pg_flag(xt, ' [-Wextra-tokens]') :- !.
pg_flag(Fl, Fl).
%% the pragma's name, a namespace's with its word, and what stands after it
pg_key(Rest, K, R) :- pp_ws(Rest, R1), pp_word(R1, W, R2), W \== [], atom_codes(N, W), ( memberchk(N, ['GCC', clang, 'STDC']) -> pp_ws(R2, R3), pp_word(R3, W2, R), atom_codes(N2, W2), atomic_list_concat([N, ' ', N2], K) ; K = N, R = R2 ), !.
pg_early(K) :- memberchk(K, [once, message, 'GCC warning', 'GCC error', 'clang __debug', 'GCC system_header', 'clang system_header']).
pg_late(K) :- memberchk(K, [unused, ms_struct, options, align, weak, redefine_extname, unroll, nounroll, unroll_and_jam, nounroll_and_jam, 'GCC unroll', 'GCC nounroll', float_control, 'clang optimize', 'clang loop', 'clang fp', 'clang section', 'clang max_tokens_here', 'clang max_tokens_total',
    'STDC FP_CONTRACT', 'STDC FENV_ACCESS', 'STDC CX_LIMITED_RANGE', 'STDC FENV_ROUND']).
%% its tokens: w(Name), k(Keyword), p(Punctuator), s of a plain string, o(Text) of another
pg_toks([], []).
pg_toks([T|Ts], [U|Us]) :- ( T = tok(id, N, _) -> U = w(N) ; T = tok(kw, N, _) -> U = k(N) ; T = tok(p, P, _) -> U = p(P) ; pg_str(T, _) -> U = s ; pg_spelled(T, A), U = o(A) ), pg_toks(Ts, Us).
pg_str(tok(str, Cs, _), Cs) :- !.
pg_str(tok(lit, A, _), Cs) :- atom(A), atom_codes(A, [0'"|Cs0]), append(Cs, [0'"], Cs0).
pg_spelled(T, A) :- ( catch(pp_spell(T, Cs), _, fail) -> atom_codes(A, Cs) ; A = '' ).
pg_text(w(N), N) :- !.
pg_text(k(N), N) :- !.
pg_text(p(N), N) :- !.
pg_text(o(N), N) :- !.
pg_text(s, '').

pg_fault(unused, Ts, M, ig) :- !, ( Ts = [p('(')|R] -> pg_unused(R, M) ; M = 'missing \'(\' after \'#pragma unused\' - ignoring' ).
pg_fault(ms_struct, Ts, M, ig) :- !, ( Ts = [w(A)|R], memberchk(A, [on, off, reset]) -> R = [_|_], pg_extra(ms_struct, M) ; M = 'incorrect use of \'#pragma ms_struct on|off\' - ignored' ).
pg_fault(options, Ts, M, Fl) :- !, ( Ts = [w(align)|R] -> pg_align(options, 'options align', R, M, Fl) ; M = 'expected \'align\' following \'#pragma options\' - ignored', Fl = ig ).
pg_fault(align, Ts, M, Fl) :- !, pg_align(align, align, Ts, M, Fl).
pg_fault(weak, Ts, M, ig) :- !, ( Ts = [w(_)|R] -> ( R = [p('=')|R1] -> ( R1 = [w(_)|R2] -> R2 = [_|_], pg_extra(weak, M) ; pg_ident(weak, M) ) ; R = [_|_], pg_extra(weak, M) ) ; pg_ident(weak, M) ).
pg_fault(redefine_extname, Ts, M, ig) :- !, ( Ts = [w(_), w(_)|R] -> R = [_|_], pg_extra(redefine_extname, M) ; pg_ident(redefine_extname, M) ).
pg_fault(K, [_|_], M, ig) :- memberchk(K, [nounroll, nounroll_and_jam]), !, pg_extra(K, M).
pg_fault('GCC nounroll', [_|_], M, ig) :- !, pg_extra(nounroll, M).
pg_fault('GCC unroll', [_, _|_], M, ig) :- !, pg_extra(unroll, M).
pg_fault(K, [p('(')|R], M, Fl) :- memberchk(K, [unroll, unroll_and_jam]), !, ( pg_close(R, As, R1) -> ( As == [] -> pg_in_body, M = 'missing argument; expected an integer value', Fl = error ; R1 = [_|_], pg_extra(K, M), Fl = ig ) ; M = 'expected \')\'', Fl = error ).
pg_fault(float_control, Ts, M, Fl) :- !, ( Ts = [p('(')|R] -> true ; M = 'expected \'(\'', Fl = error, R = none ),
    ( R == none -> true ; pg_control(R, R1) -> R1 = [_|_], pg_extra(float_control, M), Fl = ig ; M = 'pragma float_control is malformed; use \'float_control({push|pop})\' or \'float_control({precise|except}, {on|off} [,push])\'', Fl = error ).
pg_fault('clang optimize', Ts, M, error) :- !, ( Ts == [] -> M = 'missing argument to \'#pragma clang optimize\'; expected \'on\' or \'off\''
    ; Ts = [w(A)|R], memberchk(A, [on, off]) -> R = [X|_], pg_text(X, T), atomic_list_concat(['unexpected extra argument \'', T, '\' to \'#pragma clang optimize\''], M)
    ; Ts = [X|_], pg_text(X, T), atomic_list_concat(['unexpected argument \'', T, '\' to \'#pragma clang optimize\'; expected \'on\' or \'off\''], M) ).
pg_fault('clang loop', Ts, M, error) :- !, ( Ts = [w(_)|_] -> true ; pg_loop_opts(O), atom_concat('missing option; expected ', O, M) ), ( nonvar(M) -> true ; pg_loop(Ts, M) ).
pg_fault('clang fp', Ts, M, error) :- !, ( Ts = [w(_)|_] -> pg_fp(Ts, M) ; M = 'missing option; expected \'contract\', \'reassociate\', \'reciprocal\', or \'exceptions\'' ).
pg_fault('clang section', Ts, M, error) :- !, pg_section(Ts, M).
pg_fault('clang __debug', Ts, M, ig) :- !, ( Ts = [w(A)|_] -> \+ memberchk(A, [assert, crash, parser_crash, dump, diag_mapping, llvm_fatal_error, llvm_unreachable, macro, module_map, module_lookup, overflow_stack, captured, modules, sloc_usage]), atomic_list_concat(['unexpected debug command \'', A, '\''], M) ; M = 'missing debug command' ).
pg_fault('clang max_tokens_here', Ts, M, error) :- !, pg_tokens_arg('clang max_tokens_here', Ts, M).
pg_fault('clang max_tokens_total', Ts, M, error) :- !, pg_tokens_arg('clang max_tokens_total', Ts, M).
pg_fault(K, Ts, M, error) :- memberchk(K-N, [message-message, 'GCC warning'-warning, 'GCC error'-error]), !,
    ( Ts = [p('(')|R] -> ( pg_strings(R, R1) -> R1 \== [p(')')], pg_parened(N, M) ; atomic_list_concat(['expected string literal in pragma ', N], M) ) ; pg_strings(Ts, R1), R1 == [] -> fail ; pg_parened(N, M) ).
pg_fault(once, [_|_], 'extra tokens at end of #pragma once directive', xt) :- !.
pg_fault(K, [_|_], 'extra tokens at end of #pragma directive', xt) :- memberchk(K, ['GCC system_header', 'clang system_header']), !, pp_seg_top(T), T \== none, pp_current_file(F), catch(absolute_file_name(F, A), _, fail), A == T.
pg_fault(K, [w(S)|R], none, Ws) :- memberchk(K, ['STDC FP_CONTRACT', 'STDC FENV_ACCESS', 'STDC CX_LIMITED_RANGE']), memberchk(S, ['ON', 'OFF', 'DEFAULT']), R = [_|_], !, pg_stray_word(E), Ws = ['expected end of directive in pragma'-un, E-error].
pg_fault('STDC FENV_ROUND', [], 'expected identifier in \'#pragma FENV_ROUND\' - ignored', ig) :- !.
pg_fault('STDC FENV_ROUND', [w(S), _|_], 'extra tokens at end of \'#pragma STDC FENV_ROUND\' - ignored', ig) :- pg_round(S), !.
pg_fault('STDC FENV_ROUND', [w(S)], 'pragma STDC FENV_ROUND is not supported', un) :- pg_round(S), !.
pg_round(S) :- memberchk(S, ['FE_DOWNWARD', 'FE_TONEAREST', 'FE_TOWARDZERO', 'FE_UPWARD', 'FE_TONEARESTFROMZERO', 'FE_DYNAMIC']).
%% ... the parser's word at the token that the annotation leaves: a declaration's at a file's scope, an expression's in a body
pg_stray_word(E) :- ( pg_in_body -> E = 'expected expression' ; ccl_lang(cpp) -> E = 'expected unqualified-id' ; E = 'expected identifier or \'(\'' ).
pg_in_body :- pg_depth(d(O, _, _)), memberchk(b(inner), O).
%% ... the braces that are open at the pragma: at a directive those of the lines before it, at a _Pragma those of its line's tokens so far too
pg_depth(D) :- nb_current('$pp_depth', D0), ( nb_current('$pp_prag_at', off) -> D = D0 ; b_getval('$pp_line_out', S), pp_depth_walk(S, none, D0, D1), D = D1 ), !.
%% ... a floating pragma stands at a file's scope or first in a block (C17 7.12.2/2, 7.6.1/2)
pg_place(float_control, [p('('), w(A), p(')')], M) :- \+ pg_in_body, memberchk(A, [push, pop]), !, ( nb_current('$pp_fcst', N0) -> true ; N0 = 0 ), ( A == push -> N is N0 + 1, nb_setval('$pp_fcst', N), fail ; N0 > 0 -> N is N0 - 1, nb_setval('$pp_fcst', N), fail ; M = w('#pragma float_control(pop, ...) failed: stack empty') ).
pg_place(K, Ts, M) :- pg_depth(d([b(inner)|_], _, Last)), pg_placed(K, Ts, P), ( P == push -> M = '\'#pragma float_control push/pop\' can only appear at file or namespace scope or within a language linkage specification' ; Last \== '{', atomic_list_concat(['\'#pragma ', P, '\' can only appear at file scope or at the start of a compound statement'], M) ).
pg_placed('STDC FP_CONTRACT', [w(S)], fp_contract) :- memberchk(S, ['ON', 'OFF', 'DEFAULT']).
pg_placed(K, [w(S)], K) :- memberchk(K, ['STDC FENV_ACCESS', 'STDC CX_LIMITED_RANGE']), memberchk(S, ['ON', 'OFF', 'DEFAULT']).
pg_placed('clang fp', Ts, 'clang fp') :- \+ pg_fp(Ts, _).
pg_placed(float_control, [p('('), w(A)|R], P) :- pg_control([w(A)|R], _), ( memberchk(A, [push, pop]) -> P = push ; P = float_control ).
pg_extra(N, M) :- atomic_list_concat(['extra tokens at end of \'#pragma ', N, '\' - ignored'], M).
pg_ident(N, M) :- atomic_list_concat(['expected identifier in \'#pragma ', N, '\' - ignored'], M).
pg_parened(N, M) :- atomic_list_concat(['pragma ', N, ' requires parenthesized string'], M).
pg_strings([s|Ts], R) :- ( Ts = [s|_] -> pg_strings(Ts, R) ; R = Ts ).
pg_unused([w(_)|R], M) :- !, ( R = [p(',')|R1] -> pg_unused(R1, M) ; R = [p(')')|R1] -> R1 = [_|_], pg_extra(unused, M) ; M = 'expected \')\' or \',\' in \'#pragma unused\'' ).
pg_unused(_, 'expected \'#pragma unused\' argument to be a variable name').
pg_align(N, _, [p('='), T|R], M, Fl) :- !, ( T = w(K) -> true ; K = none ),
    (   K == none -> pg_ident(N, M), Fl = ig
    ;   \+ memberchk(K, [native, natural, packed, power, mac68k, reset]) -> ( N == options -> A = 'options align' ; A = align ), atomic_list_concat(['invalid alignment option in \'#pragma ', A, '\' - ignored'], M), Fl = ig
    ;   R = [_|_] -> pg_extra(N, M), Fl = ig
    ;   K == mac68k, M = 'mac68k alignment pragma is not supported on this target', Fl = error ).
pg_align(N, _, [p('=')], M, ig) :- !, pg_ident(N, M).
pg_align(_, A, _, M, ig) :- atomic_list_concat(['expected \'=\' following \'#pragma ', A, '\' - ignored'], M).
pg_control([w(A), p(')')|R], R) :- memberchk(A, [push, pop, precise, except]), !.
pg_control([w(A), p(','), w(B), p(')')|R], R) :- memberchk(A, [precise, except]), memberchk(B, [on, off]), !.
pg_control([w(A), p(','), w(B), p(','), w(push), p(')')|R], R) :- memberchk(A, [precise, except]), memberchk(B, [on, off]).
pg_loop_opts('vectorize, vectorize_width, interleave, interleave_count, unroll, unroll_count, pipeline, pipeline_initiation_interval, vectorize_predicate, or distribute').
pg_loop([], _) :- !, fail.
pg_loop([w(O)|R], M) :- pg_loop_kind(O, K), !, ( R = [p('(')|R1] -> ( pg_close(R1, As, R2) -> ( pg_loop_arg(K, As, M0) -> M = M0 ; pg_loop(R2, M) ) ; M = 'expected \')\'' ) ; M = 'expected \'(\'' ).
pg_loop([w(O)|_], M) :- !, pg_loop_opts(Os), atomic_list_concat(['invalid option \'', O, '\'; expected ', Os], M).
pg_loop(_, M) :- pg_loop_opts(O), atom_concat('missing option; expected ', O, M).
pg_loop_kind(O, st([enable, assume_safety, disable], '\'enable\', \'assume_safety\' or \'disable\'')) :- memberchk(O, [vectorize, interleave, vectorize_predicate]), !.
pg_loop_kind(unroll, st([enable, full, disable], '\'enable\', \'full\' or \'disable\'')).
pg_loop_kind(distribute, st([enable, disable], '\'enable\' or \'disable\'')).
pg_loop_kind(pipeline, st([disable], '\'disable\'')).
pg_loop_kind(O, count) :- memberchk(O, [vectorize_width, interleave_count, unroll_count, pipeline_initiation_interval]).
pg_loop_arg(st(_, Ws), [], M) :- !, pg_in_body, atom_concat('missing argument; expected ', Ws, M).
pg_loop_arg(st(Ss, Ws), [A|_], M) :- !, \+ ( A = w(S), memberchk(S, Ss) ), pg_in_body, atom_concat('invalid argument; expected ', Ws, M).
pg_loop_arg(count, [], 'missing argument; expected an integer value') :- !, pg_in_body.
pg_loop_arg(count, [o('0')], 'invalid value \'0\'; must be positive') :- !, pg_in_body.
pg_loop_arg(count, [_, p(','), w(X)|_], 'vectorize_width loop hint malformed; use vectorize_width(X, fixed) or vectorize_width(X, scalable) where X is an integer, or vectorize_width(\'fixed\' or \'scalable\')') :- \+ memberchk(X, [fixed, scalable]), !, pg_in_body.
pg_loop_arg(count, [p('-'), o(N)], M) :- pg_in_body, atomic_list_concat(['invalid value \'-', N, '\'; must be positive'], M).
pg_close([p(')')|R], [], R) :- !.
pg_close([p('(')|_], _, _) :- !, fail.
pg_close([T|Ts], [T|As], R) :- pg_close(Ts, As, R).
pg_fp([], _) :- !, fail.
pg_fp([w(O)|R], M) :- memberchk(O, [contract, reassociate, reciprocal, exceptions, eval_method]), !,
    (   R = [p('('), X|R1]
    ->  pg_text(X, T),
        (   O == eval_method -> ( R1 = [p(')')|R2] -> pg_fp(R2, M) ; M = 'expected \')\'' )
        ;   ( O == contract -> Vs = [fast, on, off], Ws = '\'fast\' or \'on\' or \'off\'' ; O == exceptions -> Vs = [ignore, maytrap, strict], Ws = '\'ignore\', \'maytrap\' or \'strict\'' ; Vs = [on, off], Ws = '\'on\' or \'off\'' ),
            (   \+ ( X = w(V), memberchk(V, Vs) ) -> atomic_list_concat(['unexpected argument \'', T, '\' to \'#pragma clang fp ', O, '\'; expected ', Ws], M)
            ;   R1 = [p(')')|R2] -> pg_fp(R2, M)
            ;   M = 'expected \')\'' ) )
    ;   R = [p('(')] -> atomic_list_concat(['missing argument to \'#pragma clang fp ', O, '\''], M)
    ;   M = 'expected \'(\'' ).
pg_fp([w(O)|_], M) :- !, atomic_list_concat(['invalid option \'', O, '\'; expected \'contract\', \'reassociate\', \'reciprocal\', or \'exceptions\''], M).
pg_fp(_, 'missing option; expected \'contract\', \'reassociate\', \'reciprocal\', or \'exceptions\'').
pg_section([], _) :- !, fail.
pg_section([w(K)|R], M) :- memberchk(K, [bss, data, rodata, text, relro]), !, ( R = [p('=')|R1] -> ( R1 = [s|R2] -> pg_section(R2, M) ; M = 'expected string literal in pragma clang section' ) ; atomic_list_concat(['expected \'=\' following \'#pragma clang section ', K, '\''], M) ).
pg_section(_, 'expected one of [bss|data|rodata|text|relro] section kind in \'#pragma clang section\'').
pg_tokens_arg(N, Ts, M) :- ( Ts == [] -> atomic_list_concat(['missing argument to \'#pragma ', N, '\'; expected integer'], M) ; Ts = [o(_)|_] -> fail ; atomic_list_concat(['expected an integer argument in \'#pragma ', N, '\''], M) ).

%% ---- the marks of a macro (clang's Language Extensions, `#pragma clang deprecated', `restrict_expansion' and `final'): each use of a
%% macro that `deprecated' marks says `macro 'X' has been marked as deprecated: MSG' with the note of the pragma, a use of one that
%% `restrict_expansion' marks says so out of the file that the command names, and a #define or an #undef of a final one says so. An
%% #undef takes the marks away, but a final macro's
pg_mark(K, Rest, L, F) :- pp_lex_body(Rest, Ts),
    (   Ts = [tok(p, '(', _)|T1] -> true ; pg_expected(Rest, 'expected (', L, F), fail ),
    (   T1 = [tok(X, N, _)|T2], memberchk(X, [id, kw]), pp_defined(N) -> true ; ( T1 = [T|_] -> pg_spelled(T, A) ; A = '' ), atomic_list_concat(['no macro named \'', A, '\''], M), pp_warn(F, L, [M], error), fail ),
    (   T2 = [tok(p, ')', _)|_] -> Msg = ''
    ;   K \== final, T2 = [tok(p, ',', _)|T3] -> ( pg_mark_text(T3, Cs, T4) -> atom_codes(Msg, Cs), ( T4 = [tok(p, ')', _)|_] -> true ; pp_warn(F, L, ['expected )'], error), fail ) ; atomic_list_concat(['expected string literal in #pragma clang ', K], M3), pp_warn(F, L, [M3], error), fail )
    ;   pp_warn(F, L, ['expected )'], error), fail ), !,
    ( nb_current('$pp_marks', Ms) -> true ; Ms = [] ), nb_setval('$pp_marks', [mk(N, K, Msg, F, L)|Ms]).
pg_mark(_, _, _, _).
pg_mark_text([T|Ts], Cs, R) :- pg_str(T, Cs0), ( Ts = [T1|_], pg_str(T1, _) -> pg_mark_text(Ts, Cs1, R), append(Cs0, Cs1, Cs) ; Cs = Cs0, R = Ts ).
%% ... at a use, HS the names of the macros that wrote it, the innermost first
pg_mark_use(N, L, HS, F) :- nb_current('$pp_marks', Ms),
    ( memberchk(mk(N, deprecated, Msg, PF, PL), Ms) -> ( Msg == '' -> T = '' ; atom_concat(': ', Msg, T) ), pg_mark_say(F, L, ['macro \'', N, '\' has been marked as deprecated', T], ' [-Wdeprecated-pragma]', deprecated, PF, PL, HS) ; true ),
    ( memberchk(mk(N, restrict_expansion, Msg2, PF2, PL2), Ms), \+ pg_main(F) -> ( Msg2 == '' -> T2 = '' ; atom_concat(': ', Msg2, T2) ), pg_mark_say(F, L, ['macro \'', N, '\' has been marked as unsafe for use in headers', T2], ' [-Wrestrict-expansion]', restrict_expansion, PF2, PL2, HS) ; true ).
pg_mark_say(F, L, Ws, Fl, K, PF, PL, HS) :- findall(t(NF, NL, NT), ( member(H, HS), atom(H), catch(pp_macro_place(H, NF, NL), _, fail), atomic_list_concat(['expanded from macro \'', H, '\''], NT) ), Ns0),
    atomic_list_concat(['macro marked \'', K, '\' here'], MT), append(Ns0, [t(PF, PL, MT)], Ns), ( Ns = [t(F1, L1, T1)] -> Nt = note(F1, L1, T1) ; Nt = notes(Ns) ), pp_warn_note(F, L, Ws, Fl, Nt).
pg_main(F) :- ( nb_current('$pp_spelled_out', yes) -> nb_current('$pp_e_top', T0), catch(absolute_file_name(T0, T), _, fail) ; pp_seg_top(T) ), T \== none, atom(F), catch(absolute_file_name(F, A), _, fail), A == T.
%% ... at a directive: the name of a #define, an #undef, an #ifdef and an #ifndef (one that `defined' asks, pp_defined_pass/2)
pg_mark_dir(D, Rest, L, F) :- pp_lex_body(Rest, Ts), nb_current('$pp_marks', Ms),
    (   memberchk(D, [define, undef]) -> ( Ts = [tok(_, N, _)|_], memberchk(mk(N, final, _, PF, PL), Ms) -> ( D == define -> W = redefined ; W = undefined ), pg_mark_say(F, L, ['macro \'', N, '\' has been marked as final and should not be ', W], ' [-Wfinal-macro]', final, PF, PL, []) ; true ),
        ( D == undef, Ts = [tok(_, N1, _)|_], \+ memberchk(mk(N1, final, _, _, _), Ms) -> findall(X, ( member(X, Ms), \+ X = mk(N1, _, _, _, _) ), Ms1), nb_setval('$pp_marks', Ms1) ; true )
    ;   Ts = [tok(_, N, _)|_] -> pg_mark_use(N, L, [], F)
    ;   true ).

%% ---- the regions: `begin' with no `end' in its file, an `end' of none, a `begin' in one
pg_region(N, Rest, L, F) :- pp_lex_body(Rest, Ts), ( N == unsafe_buffer_usage -> Q = unsafe_buffer_usage ; atom_concat('clang ', N, Q) ),
    ( nb_current('$pp_regions', Rs) -> true ; Rs = [] ),
    (   Ts = [tok(id, W, _)|X], memberchk(W, [begin, end]) -> ( X = [_|_] -> pp_warn(F, L, ['extra tokens at end of #pragma directive'], ' [-Wextra-tokens]') ; true )
    ;   pp_warn(F, L, ['expected \'begin\' or \'end\''], error), W = none ),
    (   W == begin, memberchk(rg(N, F0, L0), Rs) -> pp_warn_note(F, L, ['already inside \'#pragma ', Q, '\''], error, note(F0, L0, '#pragma entered here')), ( select(rg(N, _, _), Rs, Rs2) -> true ; Rs2 = Rs ), nb_setval('$pp_regions', [rg(N, F, L)|Rs2])
    ;   W == begin -> nb_setval('$pp_regions', [rg(N, F, L)|Rs])
    ;   W == end, select(rg(N, _, _), Rs, Rs1) -> nb_setval('$pp_regions', Rs1)
    ;   W == end -> pp_warn(F, L, ['not currently inside \'#pragma ', Q, '\''], error)
    ;   true ).
%% ... at the end of file F
pg_regions_end(F) :- nb_current('$pp_regions', Rs), forall(( member(rg(N, F, L), Rs) ), ( N == unsafe_buffer_usage -> pp_warn(F, L, ['\'#pragma unsafe_buffer_usage\' was not ended'], error) ; pp_warn(F, L, ['\'#pragma clang ', N, '\' was not ended within this file'], error) )),
    findall(R, ( member(R, Rs), \+ R = rg(_, F, _) ), Rs1), nb_setval('$pp_regions', Rs1).

%% ... and no #include stands in one of the first two (clang's HandleHeaderIncludeOrImport), whose region ends there
pg_region_include(L, F) :- nb_getval('$pp_regions', Rs), forall(( member(N, [arc_cf_code_audited, assume_nonnull]), memberchk(rg(N, F0, L0), Rs) ), ( atomic_list_concat(['cannot #include files inside \'#pragma clang ', N, '\''], M), pp_warn_note(F, L, [M], error, note(F0, L0, '#pragma entered here')) )),
    findall(R, ( member(R, Rs), R = rg(unsafe_buffer_usage, _, _) ), Rs1), nb_setval('$pp_regions', Rs1).
%% ... an error at the pragma's next word, with the note of the macro that the word is
pg_expected(R0, M, L, F) :- pp_ws(R0, R1), pp_word(R1, W, _), ( W \== [], atom_codes(N, W), catch(pp_macro_place(N, NF, NL), _, fail) -> atomic_list_concat(['expanded from macro \'', N, '\''], NT), pp_warn_note(F, L, [M], error, note(NF, NL, NT)) ; pp_warn(F, L, [M], error) ).

%% ---- `#pragma GCC dependency "FILE" WORDS': a file that is newer than this one says `current file is older than dependency WORDS',
%% one that is not there is a missing #include's fatal error
pg_dependency(Rest, L, F, Out0, Out) :- pp_ws(Rest, R1),
    (   pp_inc_name(R1, Spec), ( R1 = [0'<|T0] -> E = 0'> ; R1 = [0'"|T0], E = 0'" ), append(_, [E|Ws0], T0)
    ->  (   ccl_resolve_include(Spec, F, Path)
        ->  Out0 = Out, ( catch(( time_file(Path, T2), time_file(F, T1), S2 is truncate(T2), S1 is truncate(T1), S2 > S1 ), _, fail) -> pp_lex_body(Ws0, Ts), findall(A, ( member(T, Ts), pg_spelled(T, A) ), As), atomic_list_concat(As, ' ', W), pp_warn(F, L, ['current file is older than dependency ', W], '') ; true )
        ;   nb_getval('$pp_top', yes), \+ nb_current('$pp_own_text', yes) -> atom_codes(R1A, R1), atom_concat('#include ', R1A, Text), Out0 = [tok(pp, Text, L)|Out]
        ;   nb_current('$pp_spelled_out', yes) -> Out0 = Out, pp_spec_name(Spec, N), atomic_list_concat(['\'', N, '\' file not found'], M), pp_e_stop(pp_fatal(L, M))
        ;   Out0 = Out )
    ;   Out0 = Out, ( R1 = [0'"|_] -> pp_warn(F, L, ['missing terminating \'"\' character'], ' [-Winvalid-pp-token]') ; true ),
        pg_expected(R1, 'expected "FILENAME" or <FILENAME>', L, F) ).

%% ---- A LOOP'S PRAGMAS STAND BEFORE A LOOP (clang's handleLoopHintAttr and CheckForIncompatibleAttributes): each of `#pragma clang loop's options, `#pragma unroll'
%% and its kin is held, hint(Pragma, Category, state(Value) or count, Shown), until the next token of the text, which is for, while or do
pg_hint('clang loop', Ts, Hs) :- \+ pg_loop(Ts, _), Ts = [_|_], pg_hint_opts(Ts, Hs).
pg_hint(K0, Ts, [hint(P, C, V, S)]) :- memberchk(K0-K, [unroll-unroll, 'GCC unroll'-unroll, unroll_and_jam-unroll_and_jam]), !, atom_concat('#pragma ', K, P), C = K,
    ( ( Ts = [p('('), X|_] ; K0 == 'GCC unroll', Ts = [X|_] ), pg_text(X, T) -> V = count, atomic_list_concat([P, '(', T, ')'], S) ; Ts = [p('(')|_] -> fail ; V = state(enable), S = P ).
pg_hint(K0, [], [hint(P, C, state(disable), P)]) :- memberchk(K0-(K-C), [nounroll-(nounroll-unroll), 'GCC nounroll'-(nounroll-unroll), nounroll_and_jam-(nounroll_and_jam-unroll_and_jam)]), atom_concat('#pragma ', K, P).
pg_hint_opts([], []).
pg_hint_opts([w(O), p('(')|R], [hint('#pragma clang loop', C, V, S)|Hs]) :- pg_close(R, As, R1), pg_loop_kind(O, K), ( K == count -> V = count ; As = [w(A)|_], V = state(A) ), findall(T, ( member(X, As), pg_text(X, T) ), Tx), atomic_list_concat(Tx, Ax), atomic_list_concat([O, '(', Ax, ')'], S),
    ( member(Sx, ['_width', '_count', '_initiation_interval']), atom_concat(C, Sx, O) -> true ; C = O ), pg_hint_opts(R1, Hs).
pg_hint_put(Hs, L, F) :- ( nb_current('$pp_hint', H0) -> true ; H0 = [] ),
    (   \+ pg_in_body -> ( H0 == [] -> pg_stray_word(W), pp_warn(F, L, [W], error), nb_setval('$pp_hint', [said]) ; true )
    ;   findall(at(H, F, L), member(H, Hs), As), append(H0, As, H1), nb_setval('$pp_hint', H1) ).
%% ... at the end of a text line, whose tokens are Out0 to Out1: from its start, or from the _Pragma that wrote the last of them
pg_hint_next(Out0, Out1) :- ( b_getval('$pp_hint_at', T), T \== none -> S = T ; S = Out0 ), b_setval('$pp_hint_at', none), ( S == Out1 -> true ; pg_hint_met(S) ).
pg_hint_met(Out0) :- nb_getval('$pp_hint', Hs), nb_setval('$pp_hint', []), Hs \== [said], nonvar(Out0), Out0 = [X|_], pp_unwrap(X, tok(K, V, L), _), pp_current_file(F),
    (   K \== str, memberchk(V, [for, while, do]) -> pg_hint_pairs(Hs, [])
    ;   V == '}' -> pp_warn(F, L, ['expected statement'], error)
    ;   V == else -> true
    ;   forall(member(at(hint(P, _, _, _), _, _), Hs), ( atomic_list_concat(['expected a for, while, or do-while loop to follow \'', P, '\''], W), pp_warn(F, L, [W], error) )) ), !.
pg_hint_met(_).
%% ... two of one category: two states or two counts are duplicates, and a count beside a state that is unroll's or a disable is incompatible
pg_hint_pairs([], _).
pg_hint_pairs([at(hint(_, C, V, S), F, L)|Hs], Seen) :- ( V == count -> Kd = count ; Kd = state ),
    (   memberchk(C-Kd-S0, Seen) -> atomic_list_concat(['duplicate directives \'', S0, '\' and \'', S, '\''], W), pp_warn(F, L, [W], error)
    ;   ( Kd == count -> memberchk(C-state-St, Seen), S1 = St, S2 = S ; memberchk(C-count-Ct, Seen), S1 = S, S2 = Ct ), ( memberchk(C, [unroll, unroll_and_jam]) -> true ; pg_hint_off(S1) ) -> atomic_list_concat(['incompatible directives \'', S1, '\' and \'', S2, '\''], W), pp_warn(F, L, [W], error)
    ;   true ), pg_hint_pairs(Hs, [C-Kd-S|Seen]).
pg_hint_off(S) :- sub_atom(S, _, _, 0, '(disable)').
