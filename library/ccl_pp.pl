%% cicilang -- library(ccl_pp): the preprocessor, in cocolog. Owner's rule:
%% no clang and no LLVM binary, the embedded LLVM alone -- so what `clang -E'
%% did for a header the reader could not read raw is done here: the directives,
%% the conditional groups (#if with its constant expression, #ifdef, #elif,
%% #else, #endif), macro expansion (object-like and function-like, `#', `##',
%% __VA_ARGS__, hide sets against recursion, rescanning), #include and
%% #include_next resolved on the reader's own path, #pragma once, and the
%% built-ins a header asks (__has_include, __has_feature, __has_attribute,
%% __has_builtin ...). The target's predefined macros are data at the end of
%% this file, taken once from the reference compiler for both architectures
%% and for C++: the ABI's facts, no tool run.
%%
%%   ccl_pp_file(+Path, -Tokens, -Files)   Path preprocessed standalone -- the predefined
%%                                         macros and its own -- into the reader's tokens
%%                                         tok(Kind, Value, Line), and every file it pulled
%%   ccl_pp_macros(-Macros)                the macros defined when the last run ended,
%%                                         macro(Name, Params, Body), for a header's summary
%%
%% A file is worked LINE BY LINE: one pass strips its comments and joins its
%% continuations (pp_source/2, kept per process), then only the lines of the
%% groups taken are lexed, a false group being skipped by its `#' lines
%% alone, and a macro's body is lexed the first time it is used -- the SDK's
%% headers are mostly groups for other configurations and macros never
%% called. A header's own #error stops that file where it stands. An unknown
%% __has_feature, __has_attribute or __has_builtin answers 0, so a header
%% takes its plainest path, the one the reader reads best; __has_include is
%% answered for real. Every token a macro expands to carries the line of the
%% invocation.

%% ---- a run --------------------------------------------------------------------
ccl_pp_file(Path, Tokens, Files) :- ccl_pp_run(Path, no, Tokens, Files).
%% -fdebug-macro (0.134): A RUN THAT RECORDS THE MACROS as the files define them, for the debug information -- the user's
%% file preprocessed standalone, its includes in place (as `-E' runs it), each `#define' and `#undef' an event at its line,
%% each file entered an event at the line of the `#include' that enters it and left another (clang's `DIMacroFile' tree;
%% a guarded header included again is not entered, as clang's is not). An event is a global of its own, numbered: a list
%% would be copied whole at each one. A run that stops (a header's `#error', a line that does not lex) keeps what it saw.
ccl_pp_macro_trace(Path, Events) :-
    nb_setval('$pp_mt_n', 0), nb_setval('$pp_mt_line', 0), nb_setval('$pp_mtrace', on),
    ( catch(ccl_pp_file(Path, _, _), _, true) -> true ; true ),
    nb_setval('$pp_mtrace', off), nb_getval('$pp_mt_n', N),
    findall(E, ( between(1, N, I), atom_concat('$pp_mt:', I, K), nb_getval(K, E) ), Events).
pp_mt_on :- nb_current('$pp_mtrace', on).
pp_mt_note(E) :- nb_getval('$pp_mt_n', N0), N is N0 + 1, nb_setval('$pp_mt_n', N), atom_concat('$pp_mt:', N, K), nb_setval(K, E).
%% a definition as clang's debug information spells it: `F(a,b)', `F(fmt,...)', `F(x,rest...)'; the body's blanks one
%% space each, none at its ends, a literal's own kept (`"a  b"')
pp_mt_define(Rest, L) :- pp_ws(Rest, R1), pp_word(R1, W, R2), W \== [], !, atom_codes(N, W),
    (   R2 = [0'(|R3] -> pp_upto_close(R3, PCs, R4), pp_param_names(PCs, Ps), pp_mt_params(Ps, PT), atomic_list_concat([N, '(', PT, ')'], Name)
    ;   Name = N, R4 = R2 ),
    pp_mt_squash(R4, V), pp_mt_note(def(L, Name, V)).
pp_mt_define(_, _).
pp_mt_params(Ps, T) :- findall(A, ( member(P, Ps), ( P = va('__VA_ARGS__') -> A = '...' ; P = va(X) -> atom_concat(X, '...', A) ; A = P ) ), As), atomic_list_concat(As, ',', T).
pp_mt_squash(Cs0, V) :- pp_ws(Cs0, Cs1), pp_mt_sq(Cs1, Out), reverse(Out, ROut), pp_ws(ROut, ROut1), reverse(ROut1, Out1), atom_codes(V, Out1).
pp_mt_sq([], []).
pp_mt_sq([Q|Cs], [Q|Out]) :- ( Q =:= 34 ; Q =:= 39 ), !, pp_mt_quoted(Cs, Q, Out0, Rest), append(Out0, Out1, Out), pp_mt_sq(Rest, Out1).
pp_mt_sq([C|Cs], [32|Out]) :- ( C =:= 32 ; C =:= 9 ), !, pp_ws(Cs, Cs1), pp_mt_sq(Cs1, Out).
pp_mt_sq([C|Cs], [C|Out]) :- pp_mt_sq(Cs, Out).
pp_mt_quoted([], _, [], []).
pp_mt_quoted([92, C|Cs], Q, [92, C|Out], R) :- !, pp_mt_quoted(Cs, Q, Out, R).
pp_mt_quoted([Q|Cs], Q, [Q], Cs) :- !.
pp_mt_quoted([C|Cs], Q, [C|Out], R) :- pp_mt_quoted(Cs, Q, Out, R).
%% THE USER'S OWN FILE (Top = yes): its directives run and its macros expanded
%% like a header's, but an #include is passed on as the directive token for
%% the reader to resolve and read (the declarations come from the reader's
%% cache, the summaries and the store), with the header's MACROS loaded at
%% that point (ccl_header_macros/2 in ccl_include: from the summary, the
%% store, or one standalone run, made ready before this run begins, since a
%% run is not re-entrant); a #define or #undef is done and kept as a
%% directive item; a `#cocolog ... #end' block is the reader's, one token of
%% its raw lines; a `.pl' include is the reader's macro file. A line that
%% does not lex whole is the lexical error it always was.
ccl_pp_top(Path, Tokens, Files) :- nb_setval('$pp_warnings', []), ccl_pp_prescan(Path), catch(ccl_pp_top_run(Path, [], Tokens0, Files), PE, ( pp_text_warns_to(Path, PE), throw(PE) )), pp_text_warns(Path, Tokens0), ( catch(pp_xor_warns(Path), _, fail) -> true ; true ), pp_header_warns, pp_cmdline_warns, pp_pack_end, pp_dst_end(Path), pp_regions_end(Path), ( ccl_rc_on -> pp_hash_strays(Tokens0, Tokens) ; Tokens = Tokens0 ), ( \+ ccl_rc_on, memberchk(tok(other, C, L), Tokens) -> ( integer(C), C >= 128 -> throw(lexical_char(L, C)) ; throw(lexical(L)) ) ; true ).   % the warnings are the run's, read by the driver after the read (pp_reset leaves them: a nested header's run must not wipe the file's)
%% ... a `#' or a `##' of the text, which no place takes (1.6.204, pp_stray/4)
pp_hash_strays(Ts0, Ts) :- ( memberchk(tok(p, '#', _), Ts0) ; memberchk(tok(p, '##', _), Ts0) ), !, pp_hash_strays_(Ts0, Ts).
pp_hash_strays(Ts, Ts).
pp_hash_strays_([], []).
pp_hash_strays_([T|Ts], [U|Us]) :- ( T = tok(p, P, L), memberchk(P, ['#', '##']) -> U = tok(other, 0'#, L) ; U = T ), pp_hash_strays_(Ts, Us).
ccl_pp_run(Path, Top, Tokens, Files) :-
    ccl_ensure_globals, pp_reset, nb_setval('$pp_top', Top), ( Top == yes -> pp_depth_reset, nb_setval('$pp_strs', []), nb_setval('$pp_scratch', 2), nb_setval('$pp_scratch_date', no), nb_setval('$pp_entered_own', []), ccl_log_open('$pp_skips'), nb_setval('$pp_skipped', []), nb_setval('$pp_skipped_of', Path), nb_setval('$pp_lits', []), ( nb_current('$ccl_reading', [_|_]) -> true ; nb_setval('$pp_cut', none) ), pp_streams_reset ; true ),   % a top run's depth and its spliced files from its start (0.310), and its own headers' tokens (1.6.196)
    nb_setval('$ccl_hash', punct),                                                   % the run lexes in the preprocessor's mode: `#' a punctuator, a number as spelled
    ( once(catch(pp_include_file(Path, Out, []), E, true)) -> true ; E = failed ),
    nb_setval('$ccl_hash', line), nb_setval('$pp_top', no),
    ( Top == yes -> ccl_log_back('$pp_skips', Sk), nb_setval('$pp_skipped', Sk) ; true ),   % the groups that the run skipped, each noted by itself (1.6.196, pp_skip_note/2)
    ( var(E) -> true ; E == failed -> fail ; throw(E) ),
    ( ( Top == yes ; catch(ccl_own_header(Path), _, fail) ) -> nb_setval('$pp_fin_top', yes) ; true ), pp_finish(Out, Tokens), ( Top == yes -> pp_streams_finish ; true ), nb_setval('$pp_fin_top', no),   % a run whose literals' errors the driver says (1.6.196, pp_lit_bad/3): the file's and its own headers'
    nb_getval('$pp_files', Fs), reverse(Fs, Files).
%% A COMPUTED #include IN THE USER'S FILE (C17 6.10.2/4; 0.211): the header that a macro names is known only in the run,
%% and a run is not re-entrant, so the macros of one that the prescan did not make ready are made ready after the run
%% and the file is run again, once for each such header new to the file (pp_do_include/6 lists them in '$pp_late')
%% ... AND SO ARE THE MACROS OF A HEADER WHOSE CONFIGURATION AT ITS #include IS NOT THE ONE ITS TABLE WAS MADE UNDER
%% (0.239, pp_inc_config/2): late as Spec-Cfg, made ready under Cfg. The file's own configuration ('$pp_ftm') stays the
%% one its prologue found; it was run again under the last system #include's (0.215), every header read under that
ccl_pp_top_run(Path, Tried, Tokens, Files) :-
    nb_setval('$pp_tried', Tried), nb_setval('$pp_inc_cfgs', []), nb_setval('$pp_cfg_lib', none),
    ccl_pp_run(Path, yes, Tokens0, Files0), nb_getval('$pp_late', Late0), reverse(Late0, Late1), pp_new_specs(Late1, Tried, Late),
    (   Late \== [] -> pp_prescan_ready(Late, Path), nb_setval('$pp_warnings', []), append(Tried, Late, Tried1), ccl_pp_top_run(Path, Tried1, Tokens, Files)
    ;   Tokens = Tokens0, Files = Files0 ).
pp_new_specs([], _, []).
pp_new_specs([S|Ss], Seen, New) :- ( memberchk(S, Seen) -> New = New1, Seen1 = Seen ; New = [S|New1], Seen1 = [S|Seen] ), pp_new_specs(Ss, Seen1, New1).
%% the includes a file names, their headers read and their macros made ready, in the file's order; the cold library
%% headers among them first read by processes of their own, where there are two or more (0.188; ccl_cold_headers_read/2)
ccl_pp_prescan(Path) :- pp_source(Path, Lines), pp_prescan_specs(Lines, Specs0), ( nb_current('$ccl_reading', [_|_]) -> Specs1 = Specs0 ; findall(S, ( member(S0, Specs0), ( S0 = next(S) -> true ; S = S0 ) ), Specs1) ),   % an #include_next of the program's file is an #include (1.6.218, pp_primary_file/1)
    findall(S, ( member(S0, Specs1), ( S0 = system(_) -> ccl_angle_local(S0, Path, S) ; S = S0 ) ), Specs), pp_own_nested(Specs, Path, Nested),   % one that `<...>' finds in a user's directory is no library's, read by a process of its own for nothing (1.6.218)
    findall(S, ( member(nest(S, _), Nested), S = system(_) ), NSs), append(Specs, NSs, Cold), ccl_cold_headers_read(Cold, Path), pp_prescan_ready(Specs, Path), pp_nested_ready(Nested).
pp_prescan_specs([], []).
pp_prescan_specs([line(_, A)|Ls], Specs) :-
    (   pp_directive_line(A, Body), pp_ws(Body, B1), pp_word(B1, W, Rest), atom_codes(D, W), ( D == include ; D == include_next ),
        pp_ws(Rest, R1), pp_inc_name(R1, Spec0)
    ->  ( D == include_next -> Spec = next(Spec0) ; Spec = Spec0 ), Specs = [Spec|Specs1]
    ;   pp_import_line(A, Spec0) -> ( Spec0 = local(_) -> Spec = import(Spec0) ; Spec = Spec0 ), Specs = [Spec|Specs1]   % a header unit, read alone (1.6.196)
    ;   Specs = Specs1 ),
    pp_prescan_specs(Ls, Specs1).
pp_prescan_ready([], _).
pp_prescan_ready([Spec|Specs], Path) :- ( catch(pp_ready_one(Spec, Path), _, true) -> true ; true ), pp_prescan_ready(Specs, Path).
pp_ready_one(import(Spec), Path) :- !, ccl_header_macros_ready(Spec, Path).
pp_ready_one(Spec0, Path) :- \+ Spec0 = _-_, ccl_angle_local(Spec0, Path, Spec), Spec = local(_), once(ccl_resolve_include(Spec, Path, P)), ccl_own_header(P), !.   % the program's own header, whose text the run takes in its place (1.6.196, pp_stream_include/5): no table of it is asked
pp_ready_one(Spec-Cfg, Path) :- !, pp_with_cfg(Cfg, ccl_header_macros_ready(Spec, Path)).   % under the configuration at its #include (0.239)
pp_ready_one(Spec, Path) :- ccl_header_macros_ready(Spec, Path).
%% THE LIBRARY HEADERS THAT THE PROGRAM'S OWN HEADERS INCLUDE, at any depth (0.298): their tables made ready before the
%% run, since an own header's directives run in it (pp_own_text/1) and its #include of one is a table there;
%% `nest(Spec, Includer)', each own header walked once
pp_own_nested(Specs, From, Nested) :- pp_nested_walk(Specs, From, top, [], _, [], N0), reverse(N0, Nested).
pp_nested_walk([], _, _, S, S, N, N).
pp_nested_walk([Spec0|Specs], From, Lv, S0, S, N0, N) :-
    ccl_angle_local(Spec0, From, Spec),   % ... one that `<...>' finds in a user's directory too (1.6.218)
    (   Spec = local(_), ccl_resolve_include(Spec, From, P), \+ sub_atom(P, _, 3, 0, '.pl'), ccl_own_header(P)
    ->  (   memberchk(P, S0) -> S1 = S0, N1 = N0
        ;   catch(pp_source(P, Ls), _, fail) -> pp_prescan_specs(Ls, Ss), pp_nested_walk(Ss, P, inner, [P|S0], S1, N0, N1)
        ;   S1 = [P|S0], N1 = N0 )
    ;   Lv == inner, \+ memberchk(nest(Spec, _), N0) -> S1 = S0, N1 = [nest(Spec, From)|N0]
    ;   S1 = S0, N1 = N0 ),
    pp_nested_walk(Specs, From, Lv, S1, S, N1, N).
pp_nested_ready([]).
pp_nested_ready([nest(Spec, From)|Ns]) :- ( catch(pp_ready_one(Spec, From), _, true) -> true ; true ), pp_nested_ready(Ns).
%% THE PROGRAM'S FEATURE-TEST MACROS (0.214, 0.215): a name of pp_ftm_name/1's that the user's file, or a local header it
%% includes, defines or undefines configures every header's read, as the command line's -D and -U do (POSIX 2.2.1,
%% glibc's features.h, C's __STDC_WANT_*, libc++'s _LIBCPP_*). `'$pp_ftm'' holds them, N-def(Params, Codes) or N-undef
%% where they differ from the predefined macros and the command line's: a header's run asks them first
%% (pp_outer_macro/3), every key of a read folds them (ccl_read_level/1, ccl_sum_file/2), and the processes for cold
%% headers are given them. As clang has it, a name of pp_ftm_fixed/1's counts as it stands at the file's first #include
%% of a header that reads the C library (pp_spec_clib/1): glibc reads features.h once, and a later definition reaches no
%% header. A name of pp_ftm_each/1's counts as it stands at the file's last system #include (0.215): every glibc header
%% asks __STDC_WANT_* again (bits/libc-header-start.h), and libc++'s headers their _LIBCPP_ENABLE_* names. It is one
%% configuration for the file, so a header included before such a definition is read under it too. The fixed names'
%% state comes before the read (pp_ftm_find/1, so the store's key of the file is the right one), from one run of the
%% file that stops at its first #include of a header that reads the C library (pp_do_include/6 throws
%% pp_prologue(State)), or at its end where it has none; a file whose lines before it define none of the names and
%% include no local header is not run. The others' come from the top run (pp_ftm_at_include/1, pp_ftm_result/1), which
%% runs the file again where they differ from what its headers were read under (ccl_pp_top_run/4)
pp_ftm_find(Path) :-
    nb_setval('$pp_ftm', []), pp_source(Path, Lines), pp_prologue_scan(Lines, Locals, Asks),
    (   Asks == yes
    ->  pp_prescan_ready(Locals, Path), ( nb_current('$pp_warnings', W0) -> true ; W0 = [] ), nb_setval('$pp_prologue', yes),
        catch(( ccl_pp_run(Path, yes, _, _) -> pp_ftm_state(St1), E = pp_prologue(St1) ; true ), E, true),
        nb_setval('$pp_prologue', no), nb_setval('$pp_warnings', W0),
        ( nonvar(E), E = pp_prologue(St) -> nb_setval('$pp_ftm', St) ; true )
    ;   true ).
%% the lines before the first #include of a header that reads the C library: the local headers they include, and
%% whether one of them is such a header or defines or undefines a name of pp_ftm_name/1's
pp_prologue_scan([], [], no).
pp_prologue_scan([line(_, A)|Ls], Locals, Asks) :-
    (   pp_directive_line(A, Body), pp_ws(Body, B1), pp_word(B1, W, Rest), atom_codes(D, W)
    ->  (   ( D == include ; D == include_next ), pp_ws(Rest, R1), pp_inc_name(R1, Spec)
        ->  (   D == include, Spec = local(_) -> Locals = [Spec|L1], Asks = yes, pp_prologue_scan(Ls, L1, _)
            ;   D == include, \+ pp_spec_clib(Spec) -> pp_prologue_scan(Ls, Locals, Asks)
            ;   Locals = [], Asks = no )
        ;   ( D == define ; D == undef ), pp_ws(Rest, R2), pp_word(R2, W2, _), W2 \== [], atom_codes(N, W2), pp_ftm_name(N)
        ->  Asks = yes, pp_prologue_scan(Ls, Locals, _)
        ;   pp_prologue_scan(Ls, Locals, Asks) )
    ;   pp_import_line(A, _) -> Locals = [], Asks = no
    ;   pp_prologue_scan(Ls, Locals, Asks) ).
%% the names a library header asks the program for: glibc's and POSIX's feature-test macros and Apple's, which
%% features.h and its kin read once (pp_ftm_fixed/1), and every __STDC_WANT_* and _LIBCPP_* name, which a header asks at
%% its own inclusion (pp_ftm_each/1). NDEBUG is <assert.h>'s alone, at each inclusion (pp_assert_include/1)
pp_ftm_name(N) :- pp_ftm_fixed(N), !.
pp_ftm_name(N) :- pp_ftm_each(N).
pp_ftm_each(N) :- atom(N), ( sub_atom(N, 0, _, _, '__STDC_WANT_') ; sub_atom(N, 0, _, _, '_LIBCPP_') ), !.
pp_ftm_fixed(N) :- member(N, ['_GNU_SOURCE', '_DEFAULT_SOURCE', '_BSD_SOURCE', '_SVID_SOURCE', '_POSIX_SOURCE', '_POSIX_C_SOURCE',
    '_XOPEN_SOURCE', '_XOPEN_SOURCE_EXTENDED', '_ISOC99_SOURCE', '_ISOC11_SOURCE', '_ISOC2X_SOURCE', '_ISOC23_SOURCE',
    '_LARGEFILE_SOURCE', '_LARGEFILE64_SOURCE', '_FILE_OFFSET_BITS', '_TIME_BITS', '_ATFILE_SOURCE', '_DYNAMIC_STACK_SIZE_SOURCE',
    '_REENTRANT', '_THREAD_SAFE', '_FORTIFY_SOURCE', '_DARWIN_C_SOURCE', '_ANSI_SOURCE', '_NONSTD_SOURCE',
    '__STDC_FORMAT_MACROS', '__STDC_LIMIT_MACROS', '__STDC_CONSTANT_MACROS']).
%% a header that reads the C library (0.215): in C every system header but those of clang's that include nothing of it
%% (pp_ftm_free_header/1), so `#include <stdarg.h>' before `#define _GNU_SOURCE' keeps it for <string.h> after, as in
%% clang; clang's <stdatomic.h> reads <stdint.h>, and <stdbit.h> is glibc's. In C++ every one, libc++'s __config
%% reading features.h
pp_spec_clib(Spec) :- pp_spec_system(Spec), \+ ( ccl_lang(c), Spec = system(H), pp_ftm_free_header(H) ).
pp_ftm_free_header(H) :- memberchk(H, ['stddef.h', 'stdarg.h', 'stdbool.h', 'float.h', 'iso646.h', 'stdalign.h', 'stdnoreturn.h', 'stdckdint.h']).
%% the state, against the predefined macros and the command line's: of pp_ftm_fixed/1's names and pp_ftm_want/1's, what
%% the run defined, undefined, or took from a local header's table; of the other names of pp_ftm_each/1's, what the file
%% itself defined or undefined ('$pp_ftm_defs', pp_ftm_note/1), since a library header's table defines _LIBCPP_* names
pp_ftm_state(St) :- pp_ftm_fixed_state(F), pp_ftm_each_state(E), append(F, E, St0), msort(St0, St).
pp_ftm_fixed_state(St) :- findall(N-D, ( pp_ftm_fixed(N), pp_ftm_own(N, D), \+ pp_ftm_base(N, D) ), St).
pp_ftm_each_state(St) :- pp_ftm_each_state(none, St).
pp_ftm_each_state(Spec, St) :- nb_getval('$pp_ftm_defs', Ns0), findall(N, pp_ftm_want(N), Ws), append(Ws, Ns0, Ns1), sort(Ns1, Ns),
    findall(N-D, ( member(N, Ns), pp_ftm_own(N, D), \+ pp_ftm_base(N, D), \+ ( \+ memberchk(N, Ns0), pp_ftm_lib_table(N), \+ pp_ftm_asked(Spec, N) ) ), St).
%% ... BUT NOT ONE THAT A LIBRARY HEADER'S TABLE DEFINES (1.6.166): the names are the PROGRAM'S asks. Apple's <sys/cdefs.h> has
%% `#define __STDC_WANT_LIB_EXT1__ 1' where the program asked for no strict mode, so on a Mac every #include after the file's first
%% system header had a configuration of its own: each such header was read a second time, in the file's parse, under a key that
%% the prescan had not read -- and a read in the parse took the unit's #pragma weak names with it (ccl_include_read/2's
%% ccl_weak_saved/1). A header that asks the name includes the one that defines it, in its own run. A name that a line of the
%% file or of its local header defines or undefines ('$pp_ftm_defs') is the program's still, whatever a table says after it:
%% the program's own header's lines are the file's run's, in C and in C++, so a table that defines the name alone is a library's
pp_ftm_lib_table(N) :- nb_getval('$pp_hdrs', Hs), Hs \== [], member(hk(_, P, Kind), Hs), pp_header_macro_in(Kind, P, N, _, _), !.
%% ... BUT WHERE THE HEADER INCLUDED NOW ASKS IT (1.6.196; C17 7.1.2/4): its own text names the name, defines it not, and includes no
%% header whose table defines it -- `#if __STDC_WANT_LIB_EXT1__ >= 1' of a header after the one that defines the name was read as
%% 0, and its typedef was the other branch's, with no word. Apple's own headers include <sys/cdefs.h>, so they keep the one
%% configuration. The text's answer is kept for the process ('$pp_ftm_asks')
pp_ftm_asked(Spec, N) :- Spec \== none, pp_current_file(From), catch(ccl_resolve_include(Spec, From, P), _, fail), ( nb_current('$pp_ftm_asks', As) -> true ; As = [] ),
    (   memberchk(a(P, N, Y), As) -> true ; ( pp_ftm_text_asks(P, N) -> Y = yes ; Y = no ), nb_setval('$pp_ftm_asks', [a(P, N, Y)|As]) ), Y == yes.
pp_ftm_text_asks(P, N) :- catch(pp_read_text(P, Cs), _, fail), atom_codes(T, Cs), sub_atom(T, _, _, _, N), !, pp_source(P, Lines),
    findall(D-Rest, ( member(line(_, A), Lines), pp_directive_line(A, Body), pp_ws(Body, B1), pp_word(B1, W, Rest), atom_codes(D, W) ), Ds),
    \+ ( member(define-R, Ds), pp_ws(R, R2), pp_word(R2, W2, _), atom_codes(N, W2) ),
    \+ ( member(include-R, Ds), pp_ws(R, [Q|R2]), ( Q =:= 0'< -> append(H, [0'>|_], R2), K = system ; append(H, [Q|_], R2), K = local ), atom_codes(HA, H), S =.. [K, HA],
         catch(ccl_resolve_include(S, P, HP), _, fail), nb_getval('$pp_hdrs', Hs), member(hk(_, HP, Kd), Hs), pp_header_macro_in(Kd, HP, N, _, _) ).
%% the __STDC_WANT_* names glibc's headers ask (bits/libc-header-start.h; LIB_EXT1 in <string.h> and kin), which no
%% system header defines and a local one may: autoconf's config.h defines them
pp_ftm_want(N) :- member(N, ['__STDC_WANT_LIB_EXT1__', '__STDC_WANT_LIB_EXT2__', '__STDC_WANT_IEC_60559_EXT__', '__STDC_WANT_IEC_60559_BFP_EXT__',
    '__STDC_WANT_IEC_60559_DFP_EXT__', '__STDC_WANT_IEC_60559_FUNCS_EXT__', '__STDC_WANT_IEC_60559_TYPES_EXT__', '__STDC_WANT_IEC_60559_ATTRIBS_EXT__',
    '__STDC_WANT_MATH_SPEC_FUNCS__']).
pp_ftm_own(N, D) :- pp_key(N, K), nb_getval('$pp_gen', G), ( nb_current(K, V) -> true ; V = none ),
    (   V = mac(G, Ps, codes(Cs), _) -> D = def(Ps, Cs)
    ;   V == undef(G) -> D = undef
    ;   pp_header_macro(N, Ps, Cs) -> D = def(Ps, Cs) ).
pp_ftm_base(N, D) :- ( pp_cmdline(N, B) -> true ; pp_predef_macro(N, Ps, Cs) -> B = def(Ps, Cs) ; B = undef ), D == B.
%% at a system #include of pp_ftm_find/1's run: it stops at the first that reads the C library
pp_ftm_at_include(Spec) :- ( nb_current('$pp_prologue', yes), pp_spec_clib(Spec) -> pp_ftm_state(St), throw(pp_prologue(St)) ; true ).
%% THE CONFIGURATION AT AN #include OF THE USER'S FILE (0.239; C17 7.1.2/4, `the macros defined at the point of the
%% inclusion'): a header is read as clang reads it at its own inclusion -- the names of pp_ftm_fixed/1's as the file's
%% prologue found them ('$pp_ftm', pp_ftm_find/1: glibc reads features.h once); the _LIBCPP_* names that libc++'s
%% __config reads as they stood at the file's first C++ system #include ('$pp_cfg_lib', pp_cfg_names/1: __config is
%% read once); every other name of pp_ftm_each/1's as it stands here (glibc's headers ask __STDC_WANT_* at each
%% inclusion, bits/libc-header-start.h; libc++'s headers their own _LIBCPP_ENABLE_* names); for a local header NDEBUG
%% too, which its own <assert.h> reads. It was one configuration for the file, the last system #include's (0.215):
%% <string.h> before `#define __STDC_WANT_LIB_EXT2__ 1' read it, and a late `_LIBCPP_ENABLE_CXX20_REMOVED_FEATURES'
%% reached every libc++ header. pp_ftm_find/1's own run takes the file's
pp_inc_config(_, Cfg) :- nb_current('$pp_prologue', yes), !, ( nb_current('$pp_ftm', Cfg) -> true ; Cfg = [] ).
pp_inc_config(Spec, Cfg) :-
    ( nb_current('$pp_ftm', C0) -> true ; C0 = [] ), findall(N-D, ( member(N-D, C0), pp_ftm_fixed(N) ), F),
    pp_ftm_each_state(Spec, E0), pp_cfg_lib_pinned(Spec, E0, E1),
    ( Spec = local(_), pp_ftm_own('NDEBUG', ND), \+ pp_ftm_base('NDEBUG', ND) -> E = ['NDEBUG'-ND|E1] ; E = E1 ),
    ( nb_getval('$pp_top', yes), nb_current('$pp_packst', pk(Cap, _)), integer(Cap) -> Ep = ['#pack'-cap(Cap)|E] ; Ep = E ),   % the cap that stands there (1.6.196, pp_cfg_cap/1)
    pp_prog_asked(Spec, F, E, A), append([F, Ep, A], C1), msort(C1, Cfg).
%% ... AND THE PROGRAM'S MACROS THAT ANOTHER PROJECT'S HEADER ASKS (1.6.196; C17 6.10.2/3, the header's text stands at its #include, under
%% each macro in force there): `#define PCRE2_CODE_UNIT_WIDTH 8' before `#include <pcre2.h>', `#define LIB_IMPLEMENTATION' before a
%% header of -isystem. The names were the feature-test macros' alone, so such a header was read as if the program had defined
%% nothing -- the other arm of its conditional, and its value, with no word, or its #error said for a macro that the program
%% defines. The names are those that the file and its own headers define or undefine ('$pp_prog:I', pp_ftm_note/1), that hold
%% otherwise than the command line's, and that the header's text names, or the text of a header that it includes, and the names
%% that such a definition's own body names. The C library's headers and the C++ library's ask reserved names alone, which are the
%% feature tests' (C17 7.1.3), so none of theirs is looked into (pp_std_header/2)
pp_prog_asked(Spec, F, E, A) :- nb_current('$pp_prog_n', I), ( nb_current('$pp_ftm', C0) -> true ; C0 = [] ), findall(N-D, ( member(N-D, C0), \+ pp_ftm_name(N), N \== 'NDEBUG' ), Os), ( I > 0 -> true ; Os \== [] ), pp_current_file(From), catch(ccl_resolve_include(Spec, From, P), _, fail), \+ pp_std_header(Spec, P), !,
    findall(N, ( member(N-_, Os) ; between(1, I, J), atom_concat('$pp_prog:', J, KJ), nb_getval(KJ, N), \+ pp_ftm_name(N), N \== 'NDEBUG' ), Ns0), sort(Ns0, Ns), pp_lib_texts(P, Ts),
    findall(N-D, ( member(N, Ns), ( pp_ftm_own(N, D) -> true ; memberchk(N-D, Os) ), \+ pp_ftm_base(N, D) ), Ds),   % ... or its includer's configuration's, in the run of such a header
    findall(X, ( member(X, Ds), X = N-_, pp_texts_ask(Ts, N) ), A0), pp_prog_bodies(A0, Ds, A0, A1),
    findall(X, ( member(X, A1), X = N-_, \+ memberchk(N-_, F), \+ memberchk(N-_, E) ), A).
pp_prog_asked(_, _, _, []).
pp_prog_bodies([], _, A, A).
pp_prog_bodies([_-D|Xs], Ds, A0, A) :- ( D = def(_, Cs) -> pp_words_in(Cs, Ws) ; Ws = [] ),
    findall(X, ( member(W, Ws), atom_codes(N, W), member(X, Ds), X = N-_, \+ memberchk(X, A0) ), New0), sort(New0, New), append(A0, New, A1), append(Xs, New, Ys), pp_prog_bodies(Ys, Ds, A1, A).
%% a header of the C library's, of the C++ library's or of the compiler's own, whose text asks reserved names alone
pp_std_header(Spec, P) :- ( Spec = next(S) -> true ; S = Spec ), ( S = system(H) ; S = local(H) ), atom(H),
    (   sub_atom(P, _, _, _, '/c++/v1/') -> true
    ;   ccl_own_include_dirs(Os), member(O, Os), sub_atom(P, 0, _, _, O) -> true
    ;   \+ ccl_sys_header(P), ( sub_atom(H, 0, _, _, 'bits/') -> true ; memberchk(H, ['assert.h', 'complex.h', 'ctype.h', 'errno.h', 'fenv.h', 'float.h', 'inttypes.h', 'iso646.h', 'limits.h', 'locale.h', 'math.h', 'setjmp.h', 'signal.h',
            'stdalign.h', 'stdarg.h', 'stdatomic.h', 'stdbit.h', 'stdbool.h', 'stdckdint.h', 'stddef.h', 'stdint.h', 'stdio.h', 'stdlib.h', 'stdnoreturn.h', 'string.h', 'tgmath.h', 'threads.h', 'time.h', 'uchar.h', 'wchar.h',
            'wctype.h', 'features.h', 'aio.h', 'arpa/inet.h', 'cpio.h', 'dirent.h', 'dlfcn.h', 'endian.h', 'err.h', 'error.h', 'execinfo.h', 'fcntl.h', 'fmtmsg.h', 'fnmatch.h', 'ftw.h', 'getopt.h', 'glob.h', 'grp.h', 'iconv.h',
            'langinfo.h', 'libgen.h', 'malloc.h', 'memory.h', 'monetary.h', 'mqueue.h', 'ndbm.h', 'net/if.h', 'netdb.h', 'netinet/in.h', 'netinet/tcp.h', 'nl_types.h', 'poll.h', 'pthread.h', 'pty.h', 'pwd.h', 'regex.h', 'sched.h',
            'search.h', 'semaphore.h', 'spawn.h', 'strings.h', 'sys/cdefs.h', 'sys/epoll.h', 'sys/file.h', 'sys/ioctl.h', 'sys/ipc.h', 'sys/mman.h', 'sys/msg.h', 'sys/param.h', 'sys/random.h', 'sys/resource.h', 'sys/select.h',
            'sys/sem.h', 'sys/shm.h', 'sys/socket.h', 'sys/stat.h', 'sys/statvfs.h', 'sys/syscall.h', 'sys/time.h', 'sys/times.h', 'sys/types.h', 'sys/uio.h', 'sys/un.h', 'sys/utsname.h', 'sys/wait.h', 'syslog.h', 'tar.h',
            'termios.h', 'ucontext.h', 'ulimit.h', 'unistd.h', 'utime.h', 'utmpx.h', 'wordexp.h', 'alloca.h']) ) ), !.
%% the texts of such a header and of the headers that its #include lines name, at any depth, each once, the libraries' left out;
%% made once in a process ('$pp_libt:P')
pp_lib_texts(P, Ts) :- atom_concat('$pp_libt:', P, K), ( nb_current(K, Ts0) -> true ; pp_lib_texts_([P], [], Ts0), nb_setval(K, Ts0) ), Ts = Ts0.
pp_lib_texts_([], _, []).
pp_lib_texts_([P|Ps], Seen, Ts) :-
    (   ( memberchk(P, Seen) ; \+ catch(read_file_to_codes(P, Cs), _, fail) ) -> pp_lib_texts_(Ps, Seen, Ts)
    ;   catch(read_file_to_codes(P, Cs), _, fail), atom_codes(T, Cs), Ts = [T|Ts1],
        ( catch(pp_source(P, Lines), _, fail) -> true ; Lines = [] ),
        findall(Q, ( member(line(_, A), Lines), pp_directive_line(A, Body), pp_ws(Body, B1), pp_word(B1, W, Rest), atom_codes(D, W), memberchk(D, [include, include_next, import]),
                     pp_ws(Rest, R1), pp_inc_name(R1, S0), ( D == include_next -> S = next(S0) ; S = S0 ), catch(ccl_resolve_include(S, P, Q), _, fail), \+ pp_std_header(S, Q) ), Qs),
        append(Ps, Qs, Ps1), pp_lib_texts_(Ps1, [P|Seen], Ts1) ).
%% a name that one of the texts holds as a whole word
pp_texts_ask(Ts, N) :- member(T, Ts), sub_atom(T, B, _, A, N), \+ ( B > 0, B1 is B - 1, sub_atom(T, B1, 1, _, C), pp_word_char(C) ), \+ ( A > 0, A1 is A - 1, sub_atom(T, _, 1, A1, C2), pp_word_char(C2) ), !.
pp_word_char(C) :- char_code(C, X), ( X >= 0'a, X =< 0'z ; X >= 0'A, X =< 0'Z ; X >= 0'0, X =< 0'9 ; X =:= 0'_ ; X =:= 0'$ ; X >= 128 ), !.
%% the names libc++'s __config reads, as they stood at the file's first C++ system #include: noted there, taken after
pp_cfg_lib_pinned(Spec, E0, E) :-
    (   ccl_lang(cpp), pp_spec_system(Spec), pp_cfg_names(Ns)
    ->  nb_getval('$pp_cfg_lib', Pin0),
        ( Pin0 == none -> findall(N-D, ( member(N-D, E0), memberchk(N, Ns) ), Pin), nb_setval('$pp_cfg_lib', Pin) ; Pin = Pin0 ),
        findall(N-D, ( member(N-D, E0), \+ memberchk(N, Ns) ), Rest), append(Pin, Rest, E)
    ;   E = E0 ).
%% the _LIBCPP_* names in the conditions of the __config that the include path finds (`#if defined(...)', `#ifdef',
%% `#ifndef'), once a process ('$pp_cfg_names'); none where it finds none
pp_cfg_names(Ns) :- nb_current('$pp_cfg_names', Ns0), !, Ns0 \== none, Ns = Ns0.
pp_cfg_names(Ns) :-
    (   pp_current_file(From), catch(ccl_resolve_include(system('__config'), From, P), _, fail), pp_source(P, Lines)
    ->  findall(N, ( member(line(_, A), Lines), pp_cfg_cond_name(A, N) ), Ns1), sort(Ns1, Ns0)
    ;   Ns0 = none ),
    nb_setval('$pp_cfg_names', Ns0), Ns0 \== none, Ns = Ns0.
pp_cfg_cond_name(A, N) :- pp_directive_line(A, Body), pp_ws(Body, B1), pp_word(B1, W, Rest), atom_codes(D, W), memberchk(D, [if, ifdef, ifndef, elif, elifdef, elifndef]),
    pp_words_in(Rest, Ws), member(Cs, Ws), atom_codes(N, Cs), sub_atom(N, 0, _, _, '_LIBCPP_').
pp_words_in(Cs, Ws) :- pp_words_in_(Cs, [], Ws).
pp_words_in_([], W, Ws) :- ( W == [] -> Ws = [] ; reverse(W, R), Ws = [R] ).
pp_words_in_([C|Cs], W, Ws) :-
    (   ( C >= 0'a, C =< 0'z ; C >= 0'A, C =< 0'Z ; C >= 0'0, C =< 0'9 ; C =:= 0'_ ) -> pp_words_in_(Cs, [C|W], Ws)
    ;   W == [] -> pp_words_in_(Cs, [], Ws)
    ;   reverse(W, R), Ws = [R|Ws1], pp_words_in_(Cs, [], Ws1) ).
%% a header's words, the own headers that its local #include lines name and its guard (none), made once in a process, as
%% its lines are (pp_source/2)
pp_own_header_info(P, Ws, Qs, Gd) :- atom_concat('$pp_ownw:', P, K),
    (   nb_current(K, info(Ws, Qs, Gd)) -> true
    ;   catch(pp_source(P, Lines), _, fail),
        findall(Wd, ( member(line(_, X), Lines), pp_line_text(X, A), atom_codes(A, Cs), pp_words_in(Cs, Ws0), member(Wc, Ws0), atom_codes(Wd, Wc) ), W1), sort(W1, Ws),
        findall(Q, ( member(line(_, X), Lines), pp_directive_line(X, Body), pp_ws(Body, B1), pp_word(B1, D, Rest), atom_codes(include, D),
                     pp_ws(Rest, R1), pp_inc_name(R1, Sp0), ccl_angle_local(Sp0, P, local(N)), ccl_resolve_include(local(N), P, Q), ccl_own_header(Q) ), Qs),   % ... one that `<...>' finds in a user's directory too (1.6.263)
        ( pp_hdr_guard(Lines, G0) -> Gd = G0 ; Gd = none ),
        nb_setval(K, info(Ws, Qs, Gd)) ).
%% a header's include guard: its first conditional `#ifndef G', `#define G' the directive after it, and `#endif' its
%% last; conditionals between them are the header's own
pp_hdr_guard(Lines, G) :- ccl_hdr_directives(Lines, [cond(ifndef, G), define(G)|Ds]), G \== none, last(Ds, cond(endif, _)), !.
pp_line_text(d(A), A) :- !.
pp_line_text(A, A) :- atom(A).
%% the configuration at each #include of the user's file, by its line, for the reader (ccl_inc_cfg_at/2)
pp_note_inc_cfg(L, Cfg) :- ( nb_current('$pp_inc_cfgs', Cs) -> true ; Cs = [] ), nb_setval('$pp_inc_cfgs', [L-Cfg|Cs]).
%% a goal under a configuration of its own: '$pp_ftm' that one while it runs, put back however it ends (0.239)
pp_with_cfg(Cfg, G) :-
    ( nb_current('$pp_ftm', C0) -> true ; C0 = [] ),
    (   C0 == Cfg -> once(G)
    ;   nb_setval('$pp_ftm', Cfg), ( catch(G, E, true) -> R = ok ; R = failed ), nb_setval('$pp_ftm', C0), R == ok, ( var(E) -> true ; throw(E) ) ).
%% a local header's own definitions of pp_ftm_each/1's names -- a _LIBCPP_* name, a __STDC_WANT_* name glibc does not
%% ask -- are the file's from its #include on, as the file's own are (0.239; they configured no header's read): its own
%% #define and #undef lines, since its table holds what the library headers it includes define too
pp_local_each_names(Path) :-
    (   catch(pp_source(Path, Lines), _, fail),
        findall(N, ( member(line(_, A), Lines), pp_directive_line(A, Body), pp_ws(Body, B1), pp_word(B1, W, Rest), atom_codes(D, W), memberchk(D, [define, undef]),
                     pp_ws(Rest, R2), pp_word(R2, W2, _), W2 \== [], atom_codes(N, W2), pp_ftm_each(N) ), Ns0),
        Ns0 \== []
    ->  nb_getval('$pp_ftm_defs', Ns1), append(Ns0, Ns1, Ns2), sort(Ns2, Ns), nb_setval('$pp_ftm_defs', Ns)
    ;   true ).
%% a #define or #undef of the user's file (the top run) of a name of pp_ftm_each/1's, noted for pp_ftm_each_state/1, and
%% of any name for the tables after it (pp_yield_note/1)
pp_ftm_note(Rest) :-
    (   nb_getval('$pp_top', yes), pp_ws(Rest, R1), pp_word(R1, W, _), W \== [], atom_codes(N, W)
    ->  pp_drop_hdr_name(N), ( pp_ftm_each(N) -> nb_getval('$pp_ftm_defs', Ns), nb_setval('$pp_ftm_defs', [N|Ns]) ; true ), pp_yield_note(N),
        nb_getval('$pp_prog_n', I0), I is I0 + 1, nb_setval('$pp_prog_n', I), atom_concat('$pp_prog:', I, KI), nb_setval(KI, N)   % ... for the headers of other projects (1.6.196, pp_prog_asked/4)
    ;   true ).
%% A NAME THAT THE PROGRAM'S OWN HEADER DEFINES OR UNDEFINES IS THE NEXT LIBRARY TABLE'S THAT DEFINES IT (0.298): such
%% names stand in `'$pp_yield'', and at a library header's #include the names that its table defines are its own from
%% there (pp_yield_to/2), as the newest table answers a name that the file took from a table -- an own header's
%% `#define MIN(a, b) 99' gives way to <sys/param.h>'s MIN after it, as when the own header was a table too, and an own
%% header's `#undef MAX' to <sys/param.h>'s MAX. THE FILE'S OWN TOO (1.6.196; C17 6.10.2/3): `#define EOF 7' before the first
%% #include of <stdio.h> stayed 7 with no word where clang has the header's -1, and `#undef NULL' before <stddef.h> left NULL
%% undefined. One that the table's file defines under `#ifndef N' stays (pp_yield_kept/2), and so does one of a guarded file that
%% a header before it went through, which runs no text at its own #include (pp_table_void/4): `#undef INT8_MAX' after
%% <inttypes.h> and before <stdint.h> leaves INT8_MAX undefined
%% (1.6.196: a log, each name's place in it by the table '$pp_yields', a name that left it a hole -- the list was copied and walked at
%% each name, 3,000 `#define's 4 million entries)
pp_yield_note(N) :- ( pp_yields(N, _) -> true ; ccl_log_add('$pp_yield', N), nb_getval('$pp_yield', I), ccl_nm_put('$pp_yields', N, I) ).
pp_yields(N, I) :- ccl_nm_get('$pp_yields', N, I), I > 0.
pp_yield_drop(N) :- ( pp_yields(N, I) -> ccl_log_put('$pp_yield', I, []), ccl_nm_put('$pp_yields', N, 0) ; true ).
pp_yield_to(P, Kind) :- nb_current('$pp_yield', C), C > 0, ccl_log_back('$pp_yield', Ys0), findall(Y, ( member(Y, Ys0), Y \== [] ), Ys), Ys \== [], !,
    ( catch(pp_header_macro_in(Kind, P, '#guarded', _, GA), _, fail) -> atomic_list_concat(Gs, ' ', GA) ; Gs = [] ),
    nb_getval('$pp_hdrs', Hs0), ( Hs0 = [_|Older] -> true ; Older = [] ),
    findall(N, ( member(N, Ys), pp_header_macro_in(Kind, P, N, _, _), \+ pp_yield_kept(N, Gs), \+ pp_table_void(P, Kind, N, Older) ), Ns),
    forall(member(N, Ns), ( pp_key(N, K), nb_setval(K, none), pp_yield_drop(N) )).
pp_yield_to(_, _).
%% ... BUT NOT ONE THAT THE TABLE'S HEADER DEFINES UNDER `#ifndef N' ALONE WHILE THE OWN DEFINITION STANDS (1.6.163; C17
%% 6.10.1/6, the group of an #ifndef of a defined name is skipped): Apple's <sys/param.h> has `#ifndef MIN' around its
%% MIN, so an own header's `#define MIN(a, b) 99' stands after it, as clang has it, where the table had given its MIN;
%% the table names such definitions under `#guarded' (ccl_pp_macros/1), and one that the header's run defined out of
%% such a group too yields as before -- glibc's MIN; an own header's #undef of the name yields still, as the group then runs
pp_yield_kept(N, Gs) :- memberchk(N, Gs), pp_key(N, K), nb_getval('$pp_gen', G), nb_current(K, V), V = mac(G, _, _, _).
%% a #define's name noted by the open groups of #ifndef N ('$pp_cguards', innermost first): under one of its own name,
%% with `#if !defined(N)' and `#if !defined N', or out of all such (pp_sguard_names/1, the names that each was alone)
pp_sguard_note(Rest) :-
    (   pp_ws(Rest, R1), pp_word(R1, W, _), W \== [], atom_codes(N, W)
    ->  ( nb_current('$pp_cguards', Gs) -> true ; Gs = [] ),
        (   memberchk(N, Gs) -> nb_getval('$pp_sguard', Ys), ( memberchk(N, Ys) -> true ; nb_setval('$pp_sguard', [N|Ys]) )
        ;   ccl_log_add('$pp_sguard_no', N) )
    ;   true ).
pp_sguard_names(Gs) :- nb_current('$pp_sguard', Ys), Ys \== [], !, ccl_log_list('$pp_sguard_no', Ns0), sort(Ns0, Ns), findall(N, ( member(N, Ys), \+ memberchk(N, Ns) ), Gs0), sort(Gs0, Gs).
pp_sguard_names([]).
pp_ndef_cond([tok(p, '!', _), tok(id, defined, _), tok(p, '(', _), tok(K, N, _), tok(p, ')', _)], N) :- ( K == id ; K == kw ), !.
pp_ndef_cond([tok(p, '!', _), tok(id, defined, _), tok(K, N, _)], N) :- ( K == id ; K == kw ).
%% A NAME THE USER'S FILE TOOK FROM A HEADER IS TAKEN AGAIN AFTER ITS NEXT #include (0.239): the newest header's table
%% answers first (pp_header_macro/3), as the last definition a header's text made stands in clang -- glibc's
%% libc-header-start.h defines __GLIBC_USE_LIB_EXT2 again at each header, and the first header's value had stayed. A name
%% the file defines or undefines is its own from there
pp_note_hdr_name(N) :- ( nb_getval('$pp_top', yes) -> nb_getval('$pp_hdr_names', Ns), nb_setval('$pp_hdr_names', [N|Ns]) ; true ).
pp_drop_hdr_name(N) :- nb_getval('$pp_hdr_names', Ns), ( memberchk(N, Ns) -> ccl_delete_one(Ns, N, Ns1), nb_setval('$pp_hdr_names', Ns1) ; true ).
pp_refetch_hdr_names :- nb_getval('$pp_hdr_names', Ns), forall(member(N, Ns), ( pp_key(N, K), nb_setval(K, none) )), nb_setval('$pp_hdr_names', []).
%% A HEADER UNIT'S MACROS ARE THE IMPORTER'S ([module.import]/5; 0.110): `import "h";' and `import <h>;' (and `export
%% import') make the header's macros visible after the line, as an #include does -- the line itself is passed on for
%% the reader, which reads the header as the include it amounts to
pp_import_line(A, Spec) :- atom(A), nb_getval('$ccl_lang', cpp), atom_codes(A, Cs), pp_ws(Cs, C1), pp_word(C1, W0, R0), atom_codes(W0A, W0),
    ( W0A == export -> pp_ws(R0, R1), pp_word(R1, W1, R2), atom_codes(import, W1) ; W0A == import, R2 = R0 ), pp_ws(R2, R3), pp_inc_name(R3, Spec).
%% the macros defined when the run ended, macro(Name, Params, text(Body)) --
%% the run's own, not the predefined: what a header's summary or store keeps
ccl_pp_macros(Macros) :-
    pp_run_names(Ns), sort(Ns, Names), nb_getval('$pp_gen', G), pp_macro_terms(Names, G, Ms00),
    pp_place_terms(Names, G, Pls), append(Ms00, Pls, Ms0),   % each macro's place, a text a file, `#at:I' (1.6.167, pp_place_note/2)
    ( nb_current('$pp_poison', Pz), Pz \== [] -> atomic_list_concat(Pz, ' ', PA), append(Ms0, [macro('#poison', [], text(PA))], Ms01) ; Ms01 = Ms0 ),   % ... AND ITS POISON (1.6.103, pp_hdr_poison/2)
    ( pp_cfg_undone(UN), UN \== [] -> atomic_list_concat(UN, ' ', UA), append(Ms01, [macro('#undone', [], text(UA))], Ms02) ; Ms02 = Ms01 ),   % ... AND THE PROGRAM'S MACROS THAT IT UNDEFINED (1.6.196, pp_hdr_undone/2)
    ( nb_current('$pp_miss', Mi), Mi \== none -> term_to_atom(Mi, MA), append(Ms02, [macro('#missing', [], text(MA))], Ms1) ; Ms1 = Ms02 ),   % ... AND THE FIRST #include OF IT THAT NO DIRECTORY HOLDS (1.6.196, pp_hdr_missing/3)
    ( pp_sguard_names(Gs), Gs \== [] -> atomic_list_concat(Gs, ' ', GA), append(Ms1, [macro('#guarded', [], text(GA))], Ms2) ; Ms2 = Ms1 ),   % ... AND THE NAMES THAT IT DEFINED UNDER #ifndef N ALONE (1.6.163, pp_yield_to/2)
    ( nb_current('$pp_hpacks', Hp0), Hp0 \== [], reverse(Hp0, Hp1), pp_pack_net(Hp1, [], Hp2), Hp2 \== [] -> reverse(Hp2, Hp), term_to_atom(Hp, HA), append(Ms2, [macro('#pack', [], text(HA))], Macros) ; Macros = Ms2 ).   % ... AND THE PACK DIRECTIVES THAT ITS #include LEAVES IN FORCE (1.6.196, pp_lib_pack/6)
pp_place_terms(Names, G, Pls) :- findall(F-(N:L), ( member(N, Names), pp_key(N, K), nb_current(K, mac(G, _, _, _)), pp_at_key(N, AK), nb_current(AK, at(G, F, L)), atom(F), integer(L) ), Ps0),
    keysort(Ps0, Ps), pp_place_groups(Ps, 0, Pls).
%% ... one text a file of the run, `FILE N:L N:L ...', 200 names at most, under `#at:0', `#at:1' ...: a row a macro with its
%% file's path made the store of six headers 43 % larger and a warm build of them slower, 0.42 s for 0.36
pp_place_groups([], _, []).
pp_place_groups([F-P|Ps], I, [macro(AN, [], text(T))|Ms]) :- pp_place_same(Ps, F, 199, More, Rest), findall(A, ( member(N:L, [P|More]), atomic_list_concat([N, ':', L], A) ), As),
    pp_place_enc(F, FE), atomic_list_concat([FE|As], ' ', T), atom_concat('#at:', I, AN), I1 is I + 1, pp_place_groups(Rest, I1, Ms).
pp_place_same([F0-P|Ps], F, K, [P|More], Rest) :- K > 0, F0 == F, !, K1 is K - 1, pp_place_same(Ps, F, K1, More, Rest).
pp_place_same(Rest, _, _, [], Rest).
pp_place_enc(F, FE) :- atom_codes(F, Cs), ( ( memberchk(0' , Cs) ; memberchk(0'%, Cs) ) -> pp_place_enc_(Cs, Es), atom_codes(FE, Es) ; FE = F ).   % a path's space is no separator of the text
pp_place_enc_([], []).
pp_place_enc_([0' |Cs], [0'%, 0'2, 0'0|Es]) :- !, pp_place_enc_(Cs, Es).
pp_place_enc_([0'%|Cs], [0'%, 0'2, 0'5|Es]) :- !, pp_place_enc_(Cs, Es).
pp_place_enc_([C|Cs], [C|Es]) :- pp_place_enc_(Cs, Es).
pp_place_dec(FE, F) :- atom_codes(FE, Es), ( memberchk(0'%, Es) -> pp_place_dec_(Es, Cs), atom_codes(F, Cs) ; F = FE ).
pp_place_dec_([], []).
pp_place_dec_([0'%, 0'2, 0'0|Es], [0' |Cs]) :- !, pp_place_dec_(Es, Cs).
pp_place_dec_([0'%, 0'2, 0'5|Es], [0'%|Cs]) :- !, pp_place_dec_(Es, Cs).
pp_place_dec_([C|Es], [C|Cs]) :- pp_place_dec_(Es, Cs).
pp_macro_terms([], _, []).
pp_macro_terms([N|Ns], G, Ms) :-
    pp_macro_terms(Ns, G, Ms1),
    ( pp_key(N, K), nb_current(K, V), V = mac(G, Ps, codes(Cs), _) -> atom_codes(A, Cs), Ms = [macro(N, Ps, text(A))|Ms1] ; Ms = Ms1 ).
%% a header's macros reach the run on their first use (pp_header_macro/3):
%% <stdio.h> brings 1200 and a file names a dozen

%% a run is a GENERATION: a macro is mac(Gen, Params, codes(Cs), Tokens), and
%% one from an earlier run is simply not this run's -- no walk undefines them
pp_reset :-
    ( nb_current('$pp_gen', G0) -> G is G0 + 1 ; G = 1 ), nb_setval('$pp_gen', G),
    ccl_log_open('$pp_names'), nb_setval('$pp_files', []), nb_setval('$pp_once', []), nb_setval('$pp_poison', []), nb_setval('$pp_miss', none), nb_setval('$pp_poison_at', none), nb_setval('$pp_hg_said', []), nb_setval('$pp_lm_open', []), nb_setval('$pp_arg_macro', none), nb_setval('$pp_prag_at', off), nb_setval('$pp_marks', []), nb_setval('$pp_regions', []), nb_setval('$pp_hint', []), nb_setval('$pp_hint_at', none), nb_setval('$pp_line_out', []), nb_setval('$pp_fcst', 0), nb_setval('$pp_packst', pk(none, [])), nb_setval('$pp_hpacks', []), nb_setval('$pp_pack_at', none), nb_setval('$pp_pack_ats', []), nb_setval('$pp_dst', dst([])), nb_setval('$pp_stack', []), nb_setval('$pp_linemap', []),
    nb_setval('$pp_counter', 0), nb_setval('$pp_outs', 0), nb_setval('$pp_errors', []), nb_setval('$pp_paste', no), nb_setval('$pp_top', no), nb_setval('$pp_hdrs', []), nb_setval('$pp_ninc', 0), nb_setval('$pp_late', []),
    nb_setval('$pp_ftm_defs', []), nb_setval('$pp_prog_n', 0), nb_setval('$pp_hdr_names', []), ccl_log_open('$pp_yield'), ccl_nm_open('$pp_yields'), nb_setval('$pp_own_text', no), nb_setval('$pp_top_lost', no), nb_setval('$pp_own_chain', []), nb_setval('$pp_cguards', []), nb_setval('$pp_sguard', []), ccl_log_open('$pp_sguard_no'),
    nb_setval('$pp_lerr_seen', []), nb_setval('$pp_else_taken', []).   % the open conditionals whose #else a false group took, File-Line (1.6.189, pp_else_taken/1)   % (and the names of the open groups of #ifndef N, the names that each #define of defined under them and the names defined out of them, pp_sguard_note/1, 1.6.163) the file's own definitions of pp_ftm_each/1's names (0.215), the names its headers gave it (0.239), the names that yield to a later table and no own header's text running (0.298)
pp_key(N, K) :- atom_concat('$pp:', N, K).
%% a macro: its parameters (obj for an object-like one; va(N) the variadic
%% one) and its body -- the codes as defined, the tokens once used
pp_define(N, Ps, Cs) :- pp_set_macro(N, Ps, Cs), pp_note_run_name(N).   % a name twice is harmless: sorted where read
%% THE RUN'S MACRO NAMES, A KEY EACH (0.294; ccl_log_add/2 since 1.6.196): a #define costs the same whatever the run defined before it. They were one list, the
%% value of one global, and `nb_setval/2' copies its whole value: each #define copied every name before it, and a run's
%% cost grew as the square of its macros -- 2.2 s for 12,684 names, 0.17 s for 3,338. A unit that includes
%% <openssl/ssl.h>, whose headers define 12,684, took 59 s on a cold store, 56 % of it in `nb_setval/2', and takes 26 s
%% (the Ambitious session's finding 18); one of 27 glibc headers, 3,338 macros, takes 4 s
pp_note_run_name(N) :- ccl_log_add('$pp_names', N).
pp_run_names(Ns) :- ccl_log_list('$pp_names', Ns).
%% THE MACROS DEFINED AT THE RUN'S END, AS `-dM' SAYS THEM (1.6.126; clang's -dM with -E): a `#define' a line, sorted by the
%% name, the body as its line wrote it with one space where it had white space -- the names that the run defined, the
%% predefined ones, and those of the tables of the headers that it passed, each asked of the table as a use is
pp_dump_macros(Codes) :- pp_run_names(Rs), pp_predef_cands(Ps),
    ( nb_current('$pp_hdrs', Hs) -> true ; Hs = [] ), findall(N, ( member(hk(_, P, Kind), Hs), catch(pp_header_macro_in(Kind, P, N, _, _), _, fail), atom(N) ), Hn),
    append([Rs, Ps, Hn], All0), sort(All0, All),
    findall(L, ( member(N, All), atom(N), N \== '__FLT_EVAL_METHOD__', pp_dump_line(N, L) ), Ls), append(Ls, Codes).   % clang's builtin macro, which its -dM lists not
%% ... THE NAMES THAT MAY BE PREDEFINED (1.6.179, out of pp_dump_macros/1): the tables' names, a function-like one by its name, which
%% an #undef names (1.6.161: `__INT64_C(c)' was listed after glibc's #undef); the CPU's, which no fact of the table names (1.6.161);
%% Apple's other systems' and x86_64h's, and the feature flags' (1.6.164)
pp_predef_cands(Ps) :- findall(N, ( pp_predef(N0, _, _), ( sub_atom(N0, B, _, _, '(') -> sub_atom(N0, 0, B, _, N) ; N = N0 ) ), Ps0),
    ( pp_cpu_table(A, _, _) -> findall(N, catch(ccl_cpu_mname(A, N), _, fail), Cn) ; Cn = [] ),
    ( pp_apple_kind(AK, _), AK \== macos -> findall(N, pp_apple_os_name(N), An) ; pp_x86_64h -> An = ['__x86_64h', '__x86_64h__'] ; An = [] ),
    findall(N, ( nb_current('$ccl_cpu_flags', Fl), member(F, Fl), pp_cpu_flag_line(F, N, _) ), Fn),
    ( pp_fflag_macros(FMs) -> findall(N, member(N-_, FMs), FN) ; FN = [] ),   % ... and the -f flags' (1.6.214)
    append([Ps0, Cn, An, Fn, FN, ['__HAVE_FUNCTION_MULTI_VERSIONING']], Ps).
pp_dump_line(N, L) :- catch(pp_macro(N, Ps, _), _, fail), pp_key(N, K), nb_current(K, mac(_, _, C, _)), !, ( C = codes(Cs) -> true ; Cs = [] ), pp_dump_text(N, Ps, Cs, L).
pp_dump_text(N, Ps, Cs0, L) :- pp_dump_body(Cs0, Cs),
    atom_codes(N, NC), ( is_list(Ps) -> pp_dump_params(Ps, PC0), append([0'(|PC0], [0')], PC) ; PC = [] ),
    append([32|Cs], [10], Tail), append(["#define ", NC, PC, Tail], L).   % a space after the name where the body is empty too, as clang writes it
pp_dump_params([], []).
pp_dump_params([P], Cs) :- !, pp_dump_param(P, Cs).
pp_dump_params([P|Ps], Cs) :- pp_dump_param(P, C1), pp_dump_params(Ps, C2), append(C1, [0',|C2], Cs).
pp_dump_param(P, Cs) :- ( P == va('__VA_ARGS__') -> Cs = "..." ; P = va(N) -> atom_codes(N, C0), append(C0, "...", Cs) ; atom(P) -> atom_codes(P, Cs) ; is_list(P) -> Cs = P ; format(codes(Cs), '~w', [P]) ).
%% a body's text: its white space runs one space each, none at its ends, and a literal's own as written (1.6.214: `"s  t"' lost a blank)
pp_dump_body(Cs0, Cs) :- pp_dump_ws(Cs0, start, Cs1), ( append(Cs2, [32], Cs1) -> Cs = Cs2 ; Cs = Cs1 ).
pp_dump_ws([], _, []).
pp_dump_ws([C|Cs], S, Out) :- memberchk(C, [32, 9, 10, 13]), !, ( S = after(_) -> Out = [32|Out1], pp_dump_ws(Cs, space, Out1) ; pp_dump_ws(Cs, S, Out) ).
pp_dump_ws([Q|Cs], S, [Q|Out]) :- ( Q =:= 0'" ; Q =:= 0'', \+ ( S = after(D), D >= 0'0, D =< 0'9 ) ), pp_mt_quoted(Cs, Q, Ls, Rs), !, append(Ls, Out1, Out), pp_dump_ws(Rs, after(Q), Out1).   % a digit's `'' is its separator
pp_dump_ws([C|Cs], _, [C|Out]) :- pp_dump_ws(Cs, after(C), Out).
pp_set_macro(N, Ps, Cs) :- nb_getval('$pp_gen', G), pp_key(N, K), nb_setval(K, mac(G, Ps, codes(Cs), none)).
pp_undefine(N) :- nb_getval('$pp_gen', G), pp_key(N, K), nb_setval(K, undef(G)).
%% a name's macro: this run's, or, in the user's file, one of its headers'
%% (the tables made ready before the run; '$pp_hdrs' the headers passed
%% through, the last first), defined into the run on that first use; one
%% undefined in this run stays so
pp_macro(N, Ps, Body) :- pp_key(N, K), nb_getval('$pp_gen', G), ( nb_current(K, V) -> true ; V = none ), pp_macro_(V, G, N, K, Ps, Body).
pp_macro_(mac(G, Ps0, C, T0), G, _, K, Ps, Body) :- !, Ps = Ps0,   % the kind asked after the macro is found (1.6.167): a caller that asked an object-like macro of a function-like one's name -- the driver's notes, `pp_macro(M, obj, _)' -- fell to the last clause, which wrote the name down as a miss, and the macro was gone for the driver's later questions
    ( T0 == none -> C = codes(Cs), pp_lex_mbody(Cs, Ps, Body1), pp_body_ops(Ps, Body1, Body0), pp_obj_paste(Ps, Body0, Body), nb_setval(K, mac(G, Ps, C, Body)) ; Body = T0 ).
pp_macro_(undef(G), G, _, _, _, _) :- !, fail.
pp_macro_(nomac(G, I), G, _, _, _, _) :- nb_getval('$pp_ninc', I), !, fail.                 % a miss remembered, good until the next include
pp_macro_(_, G, N, K, Ps, Body) :- ( pp_outer_macro(N, Ps, Cs) -> pp_macro_(mac(G, Ps, codes(Cs), none), G, N, K, Ps, Body) ; pp_note_miss(K, G), fail ).
pp_note_miss(K, G) :- nb_getval('$pp_ninc', I), nb_setval(K, nomac(G, I)).
%% AN OBJECT-LIKE MACRO'S `##' PASTES TOO (C17 6.10.3.3/3, both kinds of macro; 0.210), once, where its body is read:
%% `#define AB a ## b' is `ab' and `# ## #' the one token `##'. They were the tokens as written, and the reader met `##'
pp_obj_paste(obj, B0, B) :- memberchk(tok(p, '##', _), B0), !, pp_paste(B0, B), nb_setval('$pp_bad_paste', []).
pp_obj_paste(_, B, B).
%% A BODY'S `%:%:' AND `%:' ARE ITS OPERATORS `##' and `#' (C17 6.4.6/3; 0.211), `%:' in a function-like macro's, where
%% it is the stringizing one; anywhere else the digraph is spelled as written
pp_body_ops(Ps, B0, B) :- memberchk(tok(dg, _, _), B0), !, pp_body_ops_(B0, Ps, B).
pp_body_ops(_, B, B).
pp_body_ops_([], _, []).
pp_body_ops_([tok(dg, '%:%:', M)|Ts], Ps, [tok(p, '##', M)|Us]) :- !, pp_body_ops_(Ts, Ps, Us).
pp_body_ops_([tok(dg, '%:', M)|Ts], Ps, [tok(p, '#', M)|Us]) :- Ps \== obj, !, pp_body_ops_(Ts, Ps, Us).
pp_body_ops_([T|Ts], Ps, [T|Us]) :- pp_body_ops_(Ts, Ps, Us).
pp_defined(N) :- ( pp_builtin_name(N) -> true ; pp_key(N, K), nb_getval('$pp_gen', G), ( nb_current(K, V) -> true ; V = none ), pp_defined_(V, G, N) ).
pp_defined_(mac(G, _, _, _), G, _) :- !.
pp_defined_(undef(G), G, _) :- !, fail.
pp_defined_(nomac(G, I), G, _) :- nb_getval('$pp_ninc', I), !, fail.
pp_defined_(_, G, N) :- ( pp_outer_macro(N, _, _) -> true ; pp_key(N, K), pp_note_miss(K, G), fail ).
%% a macro from outside the run, defined into it: a header's (the run's own
%% name list takes it, as a #define would) or a predefined one (never listed:
%% a header's table is the header's own)
pp_outer_macro(N, Ps, Cs) :-                                                       % the predefined first: no header redefines one
    (   ( \+ nb_getval('$pp_top', yes) ; nb_current('$pp_own_read', yes) ), nb_current('$pp_ftm', F), F \== [], memberchk(N-D, F) -> ( D = def(Ps, Cs) -> pp_set_macro(N, Ps, Cs) ; pp_header_macro(N, Ps, Cs), pp_define(N, Ps, Cs) )   % THE PROGRAM'S FEATURE-TEST MACROS (0.214, pp_ftm_find/1) in a header's run, the file's after the command line's
    ;   pp_cmdline(N, D), \+ pp_ndebug_hidden(N) -> ( pp_header_macro(N, Ps, Cs) -> pp_define(N, Ps, Cs), pp_note_hdr_name(N) ; D = def(Ps, Cs), pp_set_macro(N, Ps, Cs), pp_note_hdr_name(N) )   % THE COMMAND LINE'S FIRST (0.112): `-DN=v' defines N before every file, `-UN' takes away a predefined one; ... but a header included so far that defines N itself has the last word (1.6.196; C17 6.10.3.5): `-DBUFSIZ=4' was 4 after <stdio.h>, whose `#define BUFSIZ 8192' clang takes
    ;   pp_predef_macro(N, Ps, Cs) -> pp_set_macro(N, Ps, Cs)
    ;   pp_header_macro(N, Ps, Cs), pp_define(N, Ps, Cs), pp_note_hdr_name(N) ).
%% ... BUT NOT NDEBUG IN THE READ OF <assert.h>'S OWN TABLE (0.221; C17 7.2/1: assert is defined by NDEBUG as it stands at each
%% inclusion, pp_assert_include/1): in the run whose first file is <assert.h> or <cassert> the command line's NDEBUG is no macro,
%% so the table holds the asserting `assert' and `__assert_fail', and each inclusion in the user's file applies NDEBUG there.
%% Under -DNDEBUG the table held `assert' as ((void)0) and no `__assert_fail', and `#undef NDEBUG' before `#include
%% <assert.h>' left the program's assertions out where clang's build asserts. A header that includes <assert.h> in its own
%% run sees the command line's NDEBUG, as clang's does
pp_ndebug_hidden('NDEBUG') :- nb_current('$pp_stack', St), St \== [], last(St, Root), atom(Root), ( sub_atom(Root, _, _, 0, '/assert.h') ; sub_atom(Root, _, _, 0, '/cassert') ), !.
%% -D and -U, as clang reads them: `-DN' is N defined as 1, `-DN=v' as v, `-D"F(x)=x+1"' a function-like macro; `-UN'
%% undefines N, the later of a -D and a -U of one name winning. The list is a process's own global, read where a
%% name's macro is first looked for, so a header's table made in the same process is made under it too.
ccl_pp_cmdline(Os) :- pp_cmdline_list(Os, [], L), nb_setval('$pp_cmdline', L),
    findall(N-I, ( nth1(I, Os, O), O = define(T), atom_codes(T, Cs), pp_cmd_define(Cs, N, _) ), As0), reverse(As0, As), nb_setval('$pp_cmdline_at', As),   % each name's LAST -D first (1.6.179: the note named the first option of the name, a -U too)
    findall(op(I, N, K), ( nth1(I, Os, O), ( O = define(T) -> atom_codes(T, Cs), pp_cmd_define(Cs, N, D), K = define(D) ; O = undef(N), K = undef ) ), Ops), nb_setval('$pp_cmdline_ops', Ops).   % each name's line of clang's `<command line>' (1.6.124, pp_redef_warn/2)
pp_cmdline_list([], L, L).
pp_cmdline_list([define(T)|Os], L0, L) :- !, atom_codes(T, Cs), pp_cmd_define(Cs, N, D), pp_cmdline_put(N, D, L0, L1), pp_cmdline_list(Os, L1, L).
pp_cmdline_list([undef(N)|Os], L0, L) :- !, pp_cmdline_put(N, undef, L0, L1), pp_cmdline_list(Os, L1, L).
pp_cmdline_list([_|Os], L0, L) :- pp_cmdline_list(Os, L0, L).
pp_cmdline_put(N, D, L0, [N-D|L1]) :- ( select(N-_, L0, L1) -> true ; L1 = L0 ).
pp_cmd_define(Cs, N, def(Ps, Body)) :-
    pp_word(Cs, W, R0), W \== [], atom_codes(N, W),
    ( R0 = [0'(|R1] -> pp_upto_close(R1, PCs, R2), pp_param_names(PCs, Ps) ; Ps = obj, R2 = R0 ),
    ( R2 = [0'=|Body] -> true ; R2 == [] -> Body = [0'1] ; Body = R2 ).
pp_cmdline(N, D) :- nb_current('$pp_cmdline', L), memberchk(N-D, L).
pp_predef_macro('__HAVE_FUNCTION_MULTI_VERSIONING', obj, "1") :- !, pp_fmv.   % (1.6.214)
pp_predef_macro(N, obj, Cs) :- \+ pp_darwin_gone(N),
    (   pp_fflag_macro(N, T) -> T \== '$undef'   % a -f flag's own first (1.6.214, library/ccl_fflags.pl): -fno-char8_t takes away what C++20's table gives
    ;   ccl_lang(cpp), ccl_std(S), pp_std_table(S, Tab), pp_predef(N, Tab, T) -> true   % the level's own value first (__cplusplus, __cpp_constexpr ...)
    ;   ccl_lang(c), ccl_c_std(CS), pp_c_std_table(CS, CTab), ( pp_predef(N, CTab, T) ; pp_c_os_table(CTab, OTab), pp_predef(N, OTab, T) ) -> true   % C's own level (-std=c23): __STDC_VERSION__ and what the forms answer, the OS's own after it (0.194)
    ;   pp_opt_table(OT), pp_predef(N, OT, T) -> T \== '$undef'                         % -O's own (1.6.161): `__OPTIMIZE__', `__OPTIMIZE_SIZE__' and no `__NO_INLINE__'
    ;   pp_cpu_flag_macro(N, T) -> T \== '$undef'   % a feature flag's and an extension's, the last that names it (1.6.164, library/ccl_cpuflags.pl)
    ;   pp_apple_kind(AK, Sim), AK \== macos, pp_apple_os_macro(AK, Sim, N, T) -> T \== '$undef'   % Apple's other systems' own (1.6.164, pp_apple_kind/2)
    ;   pp_x86_64h, pp_x86_64h_macro(N, T) -> T \== '$undef'   % ... and x86_64h's
    ;   pp_cpu_table(A, K, C), catch(ccl_cpu_mname(A, N), _, fail) -> ( ccl_cpu_macro(A, K, C, N, T) -> true ; T = '$undef' ), T \== '$undef'   % the CPU's own (1.6.161, library/ccl_cpumacros.pl)
    ;   pp_arm64e, pp_predef(N, arm64e, T) -> true   % an arm64e triple's pointer authentication (1.6.176, pp_arm64e/0)
    ;   pp_target_table(TT), pp_predef(N, TT, T) -> T \== '$undef'                     % THE TARGET'S OWN, before the rest (0.131): Linux aarch64's long double, char and wchar_t; `$undef' is no macro
    ;   pp_predef(N, any, T) -> true
    ;   pp_os(O), pp_predef(N, O, T) -> true                                          % the host's own: __APPLE__ and __MACH__, or __linux__ and __ELF__
    ;   pp_arch(A), pp_predef(N, A, T) -> true
    ;   ccl_lang(cpp), \+ nb_current('$ccl_rtti', no), pp_predef(N, cpp_rtti, T) -> true   % RTTI unless -fno-rtti (0.191)
    ;   ccl_lang(cpp), \+ nb_current('$ccl_exceptions', no), pp_predef(N, cpp_eh, T) -> true   % exceptions unless -fno-exceptions (0.193)
    ;   ccl_lang(cpp), pp_os(linux), pp_predef(N, cpp_linux, T) -> true                % C++ on Linux's own (0.194): _GNU_SOURCE
    ;   nb_current('$ccl_iso', yes), pp_predef(N, iso, T) -> true                         % an ISO mode's own (0.214): __STRICT_ANSI__
    ;   \+ nb_current('$ccl_iso', yes), pp_gnu_table(Tab), pp_predef(N, Tab, T) -> true    % a GNU mode's own (0.214): linux and unix, C++'s __GLIBCXX_TYPE_INT_N_0
    ;   ccl_lang(cpp), pp_predef(N, cpp, T)
    ;   ccl_lang(c), pp_predef(N, c, T) ),                                            % C's own beyond the levels' (0.117): __SIZEOF_INT128__
    ( T = '$version'(W) -> pp_version_text(W, Cs) ; T == '$macos_min' -> pp_macos_min(Cs) ; atom_codes(T, Cs) ).
%% A FUNCTION-LIKE PREDEFINED MACRO (0.194), `__INT64_C(c)' and kin, is the fact whose name holds its parameter list as
%% clang writes it, `'__INT64_C(c)'': asked by the name alone where no object-like one is, through the same tables. They
%% were facts no lookup reached, and `__INT64_C(5)' was a call of an undeclared function
pp_predef_macro(N, [c], Cs) :- atom_concat(N, '(c)', FN), pp_predef_macro(FN, obj, Cs).
pp_predef_macro(N, Ps, Cs) :- pp_predef_fn(N, Ps), atomic_list_concat(Ps, ',', PL), atomic_list_concat([N, '(', PL, ')'], FN), pp_predef_macro(FN, obj, Cs).   % one of other parameters (1.6.161): arm64's `__ARM_ACLE_VERSION(year,quarter,patch)' was a name no use reached
pp_predef_fn('__ARM_ACLE_VERSION', [year, quarter, patch]).
%% THE COMPILER'S VERSION STRINGS (1.6.126): `__clang_version__' is the clang that the compiler stands for and its own version,
%% `"23.1.6 (cicilang 1.6.126)"', and `__VERSION__' the compiler's, `"cicilang 1.6.126 (Clang 23.1.6 compatible)"' --
%% clang's own name its distribution's build; both were no macros, and a program that prints one did not build
pp_version_text(W, Cs) :- ( catch(ccl_version(V), _, fail) -> true ; V = '1' ),
    ( W == clang -> format(codes(Cs), '"23.1.6 (cicilang ~w)"', [V]) ; format(codes(Cs), '"cicilang ~w (Clang 23.1.6 compatible)"', [V]) ).
%% THE DEPLOYMENT TARGET OF A DARWIN TRIPLE (1.6.160; clang's Triple::getMacOSXVersion and its Darwin target's
%% __ENVIRONMENT_MAC_OS_X_VERSION_MIN_REQUIRED__ and __ENVIRONMENT_OS_VERSION_MIN_REQUIRED__): `darwinN' is macOS 10.(N-4) to
%% Darwin 19 and N-9 from Darwin 20, `macosxX.Y' and `macosX.Y' X.Y, no version 10.4; written 1040 below 10.10, else MMmmpp --
%% 150000 for the Mac job's arm64-apple-darwin24, the embedded LLVM's own triple there. libc++'s availability marks read it:
%% with none, libc++ 23's headers took every feature for the system's library, and the link of an unordered map missed
%% `std::__1::__hash_memory', which macOS 15's libc++ has not (the mac job, 1.6.158). The embedded LLVM is loaded for the
%% triple where no step loaded it yet (1.6.161): a -E run with no --target had it not, and read 1040 on the Mac job, so
%% that pthread.h's, regex.h's and the secure headers' macros of 10.7 and on were not there
pp_macos_min(Cs) :- pp_macos_version(Mj, Mn, Sb),
    (   Mj * 100 + Mn < 1010 -> D1 is Mj // 10, D2 is Mj mod 10, D3 is min(Mn, 9), D4 is min(Sb, 9), format(codes(Cs), '~d~d~d~d', [D1, D2, D3, D4])
    ;   C1 is 0'0 + Mj // 10, C2 is 0'0 + Mj mod 10, format(codes(R), '~d~d~d~d', [Mn // 10, Mn mod 10, Sb // 10, Sb mod 10]), Cs = [C1, C2|R] ).   % A MAJOR OF 100 OR MORE (1.6.175; clang's getDarwinDefines writes '0' + Maj / 10): 100 is `:00000', 123.4.5 `<30405'
pp_macos_version(Mj, Mn, Sb) :- ( nb_current('$ccl_target', target(_, _, T)) -> true ; catch((ccl_llvm_ready, ccl_llvm_triple(T)), _, fail) -> true ; T = '' ),
    (   pp_triple_version(T, darwin, _), pp_sdk_macos(VS) -> ( pp_host_macos(VH), pp_ver_less(VH, VS) -> V = VH ; V = VS )   % a `darwin' triple over a macOS SDK (1.6.173, below)
    ;   pp_triple_version(T, darwin, [Ma|_]) -> ( Ma =< 19 -> M1 is Ma - 4, V = [10, M1] ; M1 is Ma - 9, V = [M1] )
    ;   pp_triple_version(T, macos, V0), V0 \== [] -> V = V0
    ;   pp_host_macos(V1) -> V = V1   % A MAC'S OWN SYSTEM WHERE THE TRIPLE NAMES NO VERSION (1.6.166; clang's Darwin driver, the host's version for a macOS target): `--target=arm64-apple-macos' on the Mac job read 10.4's macros where clang's are the host's, macOS 15
    ;   V = [10, 4] ),
    append(V, [0, 0, 0], [Mj, Mn, Sb|_]).
pp_host_macos(V) :- catch(ccl_host_os(darwin), _, fail), catch(( ccl_llvm_ready, ccl_llvm_triple(HT) ), _, fail), pp_triple_version(HT, darwin, [Ma|_]),
    ( Ma =< 19 -> M1 is Ma - 4, V = [10, M1] ; M1 is Ma - 9, V = [M1] ).
%% A `darwin' TRIPLE OVER A macOS SDK TAKES THE SDK'S VERSION (1.6.173; clang's Darwin::AddDeploymentTarget, which takes no
%% version from a `darwin' OS and infers it from the SDK, inferDeploymentTargetFromSDK and getSystemOrSDKMacOSVersion; the mac
%% job over 1.6.170): the SDK is -isysroot's, else $SDKROOT, an absolute path that exists and is not `/', as clang makes it
%% the default of -isysroot (1.6.174); its name is the path's last component that ends with `.sdk', and a name that begins with `MacOSX' is a macOS
%% SDK of the `Version' of its SDKSettings.json, else of the name's digits; on a Mac the host's version where it is older.
%% `x86_64-apple-darwin15' under the gates' $SDKROOT was macOS 10.11, where clang's is the Mac's 15.0, its CPU and macros
%% with it, and `darwin19' 10.15; a `macos' triple keeps its own version
pp_sdk_macos(V) :- pp_sdk_info(_, Nm, I), sub_atom(Nm, 0, _, _, 'MacOSX'),
    (   I = json(V0, _) -> V = V0
    ;   atom_codes(Nm, NCs), pp_sdk_name_digits(NCs, Ds), Ds \== [], atom_codes(VA, Ds), atomic_list_concat(VPs, '.', VA), catch(maplist(atom_number, VPs, V), _, fail) ).
%% ... AND THE SDK'S VERSION THAT clang WRITES in a Darwin target's module as `SDK Version' (ir_sdk_flag/1): its settings'
%% `Version' -- a macOS SDK's for an iOS target too --, else, for a `darwin' triple whose version the SDK gives, its name's
%% digits; an SDK of no settings writes none for a triple of its own version
pp_sdk_version(V) :- pp_sdk_info(R, _, json(V0, _)), !, ( catch(pp_apple_kind(_, macabi), _, fail), pp_sdk_catalyst(R, V0, V1) -> V = V1 ; V = V0 ).
pp_sdk_version(V) :- ( nb_current('$ccl_target', target(_, _, T)) -> true ; catch((ccl_llvm_ready, ccl_llvm_triple(T)), _, fail) ), atom(T), pp_triple_version(T, darwin, _), pp_sdk_macos(V).
%% ... THE SDK, ITS NAME AND ITS SETTINGS: json(Version, Name) where SDKSettings.json has the keys that clang's DarwinSDKInfo
%% asks -- `Version', `MaximumDeploymentTarget' and `CanonicalName' -- the name its `DisplayName', else its canonical name;
%% bad where the file is there with one of them missing, which clang ignores with a word (dr_sdk_words/1); none where no file is
pp_sdk_info(R, Nm, I) :- ( nb_current('$ccl_isysroot', R), R \== none -> true ; catch(os_env('SDKROOT', R), _, fail) ), atom(R), sub_atom(R, 0, 1, _, '/'), R \== '/', catch(exists_directory(R), _, fail),
    atomic_list_concat(Cs, '/', R), reverse(Cs, Rs), member(C, Rs), atom_concat(Nm, '.sdk', C), !,
    atom_concat(R, '/SDKSettings.json', J),
    (   catch(read_file_to_codes(J, Js), _, fail)
    ->  (   pp_sdk_json_key(Js, 'Version', VS), pp_sdk_json_key(Js, 'MaximumDeploymentTarget', _), pp_sdk_json_key(Js, 'CanonicalName', CN),
            atomic_list_concat(VPs, '.', VS), catch(maplist(atom_number, VPs, V), _, fail)
        ->  ( pp_sdk_json_key(Js, 'DisplayName', DN) -> I = json(V, DN) ; I = json(V, CN) )
        ;   I = bad )
    ;   I = none ).
%% ... Mac Catalyst's by the settings' VersionMap, macOS_iOSMac: macOS 15.5's is 18.5
pp_sdk_catalyst(R, V0, V) :- atom_concat(R, '/SDKSettings.json', J), catch(read_file_to_codes(J, Js), _, fail), atom_codes('"macOS_iOSMac"', M), append(_, R0, Js), append(M, R1, R0), !,
    atomic_list_concat(V0, '.', VS), pp_sdk_json_key(R1, VS, CS), atomic_list_concat(CPs, '.', CS), catch(maplist(atom_number, CPs, V), _, fail).
pp_sdk_json_key(Js, K, V) :- atom_codes(K, KCs), append([0'"|KCs], [0'"], Q), append(_, R0, Js), append(Q, R1, R0), pp_sdk_skip_ws(R1, [0':|R2]), pp_sdk_skip_ws(R2, [0'"|R3]), !,
    append(VCs, [0'"|_], R3), !, atom_codes(V, VCs).
pp_sdk_skip_ws([C|Cs], R) :- memberchk(C, [0' , 9, 10, 13]), !, pp_sdk_skip_ws(Cs, R).
pp_sdk_skip_ws(R, R).
pp_sdk_name_digits(Cs, Ds) :- append(_, [D|Rest], Cs), D >= 0'0, D =< 0'9, !, pp_sdk_digits_run([D|Rest], Ds).
pp_sdk_digits_run([C|Cs], [C|Ds]) :- ( C >= 0'0, C =< 0'9 ; C == 0'. ), !, pp_sdk_digits_run(Cs, Ds).
pp_sdk_digits_run(_, []).
%% ... one version before another, the missing parts zero
pp_ver_less(A, B) :- append(A, [0, 0, 0], [A1, A2, A3|_]), append(B, [0, 0, 0], [B1, B2, B3|_]), [A1, A2, A3] @< [B1, B2, B3].
%% APPLE'S OTHER SYSTEMS ARE CLANG'S (1.6.164; clang's DarwinTargetInfo and its Darwin driver's defaults): a triple of iOS,
%% tvOS, watchOS, visionOS (`xros'), DriverKit, a simulator (`-simulator') or Mac Catalyst (`-macabi') predefines its own
%% TARGET_OS_* -- TARGET_OS_IPHONE and TARGET_OS_IOS, TV, WATCH and NANO, VISION, DRIVERKIT, EMBEDDED on a device, SIMULATOR
%% and TARGET_IPHONE_SIMULATOR, MACCATALYST and UIKITFORMAC, TARGET_OS_OSX 0 --, `__APPLE_EMBEDDED_SIMULATOR__' on a
%% simulator, `__OBJC_BOOL_IS_BOOL' 1, and its deployment target in `__ENVIRONMENT_OS_VERSION_MIN_REQUIRED__' and the system's
%% own `__ENVIRONMENT_IPHONE_OS_VERSION_MIN_REQUIRED__' (TV_OS, WATCH_OS, DRIVERKIT; visionOS none), `MMmmpp' or `Mmmpp'
%% below 10 -- the triple's version, else clang's default: iOS 7.0 on arm64 and 5.0 on x86-64, tvOS 0, watchOS 2.0,
%% visionOS 1.0, Mac Catalyst 13.1, DriverKit 19.0; and its default CPU's macros (dr_cpu_table/1). Each was macOS's: TARGET_OS_OSX
%% 1, `__ENVIRONMENT_MAC_OS_X_VERSION_MIN_REQUIRED__' 1040 and the M1's `__ARM_FEATURE_*'
pp_apple_kind(K, Sim) :- catch(pp_os(darwin), _, fail),
    ( nb_current('$ccl_target', target(_, _, T)) -> true ; catch((ccl_llvm_ready, ccl_llvm_triple(T)), _, fail) -> true ; T = '' ), atom(T),
    atomic_list_concat(Ps, '-', T), ( member(P, Ps), pp_apple_word(P, K0, _) -> K = K0 ; K = macos ),
    ( memberchk(simulator, Ps) -> Sim = yes ; memberchk(macabi, Ps) -> Sim = macabi ; Sim = no ).
pp_apple_word(P, K, Vs) :- member(W-K, [ios-ios, tvos-tvos, watchos-watchos, xros-xros, visionos-xros, driverkit-driverkit]), atom_concat(W, Vs, P), !.
pp_apple_os_name(N) :- member(N, ['__ENVIRONMENT_IPHONE_OS_VERSION_MIN_REQUIRED__', '__ENVIRONMENT_TV_OS_VERSION_MIN_REQUIRED__', '__ENVIRONMENT_WATCH_OS_VERSION_MIN_REQUIRED__',
    '__ENVIRONMENT_DRIVERKIT_VERSION_MIN_REQUIRED__', '__APPLE_EMBEDDED_SIMULATOR__']).
pp_apple_os_macro(K, Sim, N, T) :- pp_apple_os_macro_(N, K, Sim, T0), !, ( T0 == version -> pp_apple_os_version(K, Sim, T) ; T = T0 ).
pp_apple_os_macro_('TARGET_OS_OSX', _, _, '0').
pp_apple_os_macro_('TARGET_OS_IPHONE', K, _, T) :- ( K == driverkit -> T = '0' ; T = '1' ).
pp_apple_os_macro_('TARGET_OS_IOS', K, _, T) :- ( K == ios -> T = '1' ; T = '0' ).
pp_apple_os_macro_('TARGET_OS_TV', K, _, T) :- ( K == tvos -> T = '1' ; T = '0' ).
pp_apple_os_macro_('TARGET_OS_WATCH', K, _, T) :- ( K == watchos -> T = '1' ; T = '0' ).
pp_apple_os_macro_('TARGET_OS_NANO', K, _, T) :- ( K == watchos -> T = '1' ; T = '0' ).
pp_apple_os_macro_('TARGET_OS_VISION', K, _, T) :- ( K == xros -> T = '1' ; T = '0' ).
pp_apple_os_macro_('TARGET_OS_DRIVERKIT', K, _, T) :- ( K == driverkit -> T = '1' ; T = '0' ).
pp_apple_os_macro_('TARGET_OS_EMBEDDED', K, Sim, T) :- ( K \== driverkit, Sim == no -> T = '1' ; T = '0' ).
pp_apple_os_macro_('TARGET_OS_SIMULATOR', _, Sim, T) :- ( Sim == yes -> T = '1' ; T = '0' ).
pp_apple_os_macro_('TARGET_IPHONE_SIMULATOR', _, Sim, T) :- ( Sim == yes -> T = '1' ; T = '0' ).
pp_apple_os_macro_('__APPLE_EMBEDDED_SIMULATOR__', _, Sim, T) :- ( Sim == yes -> T = '1' ; T = '$undef' ).
pp_apple_os_macro_('TARGET_OS_MACCATALYST', _, Sim, T) :- ( Sim == macabi -> T = '1' ; T = '0' ).
pp_apple_os_macro_('TARGET_OS_UIKITFORMAC', _, Sim, T) :- ( Sim == macabi -> T = '1' ; T = '0' ).
pp_apple_os_macro_('__OBJC_BOOL_IS_BOOL', K, _, T) :- ( catch(pp_arch(x86_64), _, fail), \+ memberchk(K, [ios, tvos]) -> T = '0' ; T = '1' ).   % x86-64's iOS and tvOS alone, clang's isiOS() (1.6.176)
pp_apple_os_macro_('__ENVIRONMENT_MAC_OS_X_VERSION_MIN_REQUIRED__', _, _, '$undef').
pp_apple_os_macro_('__ENVIRONMENT_OS_VERSION_MIN_REQUIRED__', _, _, version).
pp_apple_os_macro_('__ENVIRONMENT_IPHONE_OS_VERSION_MIN_REQUIRED__', K, _, T) :- ( K == ios -> T = version ; T = '$undef' ).
pp_apple_os_macro_('__ENVIRONMENT_TV_OS_VERSION_MIN_REQUIRED__', K, _, T) :- ( K == tvos -> T = version ; T = '$undef' ).
pp_apple_os_macro_('__ENVIRONMENT_WATCH_OS_VERSION_MIN_REQUIRED__', K, _, T) :- ( K == watchos -> T = version ; T = '$undef' ).
pp_apple_os_macro_('__ENVIRONMENT_DRIVERKIT_VERSION_MIN_REQUIRED__', K, _, T) :- ( K == driverkit -> T = version ; T = '$undef' ).
pp_apple_os_version(K, Sim, V) :- pp_apple_ver_parts(K, Sim, Mj, Mn, Sb), pp_two_digits(Mn, A2), pp_two_digits(Sb, A3), pp_apple_major(Mj, MA), atomic_list_concat([MA, A2, A3], V).
%% ... the system's version: the triple's, else clang's default
pp_apple_ver_parts(K, Sim, Mj, Mn, Sb) :-
    ( nb_current('$ccl_target', target(Ar, _, Tr)) -> true ; catch((ccl_llvm_ready, ccl_llvm_triple(Tr)), _, fail), ( sub_atom(Tr, 0, _, _, x86_64) -> Ar = x86_64 ; Ar = arm64 ) ),
    atomic_list_concat(Ps, '-', Tr), ( member(P, Ps), pp_apple_word(P, K, Vs), Vs \== '', atomic_list_concat(VA, '.', Vs), catch(maplist(atom_number, VA, Ns), _, fail) -> true ; pp_apple_default_version(K, Sim, Ar, Ns) ),
    append(Ns, [0, 0, 0], [Mj, Mn, Sb|_]).
%% ... the major as clang writes it: one character below 10, else '0' + Maj / 10 and '0' + Maj mod 10, `:0' for 100 (1.6.175)
pp_apple_major(Mj, MA) :- ( Mj < 10 -> C is 0'0 + Mj, Cs = [C] ; C1 is 0'0 + Mj // 10, C2 is 0'0 + Mj mod 10, Cs = [C1, C2] ), atom_codes(MA, Cs).
pp_apple_default_version(_, macabi, _, [13, 1]) :- !.
pp_apple_default_version(ios, _, A, V) :- !, ( A == x86_64 -> V = [5] ; V = [7] ).
pp_apple_default_version(tvos, _, _, [0]) :- !.
pp_apple_default_version(watchos, _, _, [2]) :- !.
pp_apple_default_version(driverkit, _, _, [19]) :- !.
pp_apple_default_version(_, _, _, [1]).
pp_two_digits(X, A) :- ( X < 10 -> atomic_list_concat(['0', X], A) ; atom_number(A, X) ).
%% THE MACROS OF THE BUILD'S OTHER FLAGS (1.6.214; library/ccl_fflags.pl, ccl_fflags_macros/2): -ffast-math's `__FAST_MATH__',
%% -fstack-protector-strong's `__SSP_STRONG__', -pthread's `_REENTRANT', -fPIC's `__PIC__' with no `__PIE__' and the rest, by the
%% language of the read, once a language a build. Each flag was taken and its macros were not the build's
pp_fflag_macro(N, T) :- pp_fflag_macros(Ms), memberchk(N-T, Ms).
pp_fflag_macros(Ms) :- nb_current('$ccl_fopts', Ss), Ss = [_|_], ( ccl_lang(cpp) -> L = cpp ; L = c ),
    ( nb_current('$ccl_fmacs', fm(L, Ms0)) -> true ; ccl_fflags_macros(Ss, Ms0), nb_setval('$ccl_fmacs', fm(L, Ms0)) ), Ms0 = [_|_], Ms = Ms0.
%% A FEATURE FLAG'S MACROS (1.6.164; library/ccl_cpuflags.pl): the last of the build's x86-64 feature flags or aarch64 extensions that
%% changes the name says it -- its line, or `$undef' where it takes it away (dr_cpu_flags/2 sets the list)
pp_cpu_flag_macro(N, T) :- nb_current('$ccl_cpu_flags', [_|_]), nb_getval('$ccl_cpu_flags', Fs), reverse(Fs, Rs), pp_cpu_flag_last(Rs, N, T).
%% the last flag that names N says it -- but a `noEXT''s line that gives N a value, `norcpc3''s `__ARM_FEATURE_RCPC 1', what stays of
%% an rcpc3 that was on, stands only where N is defined before it, by an earlier flag or the CPU's table: `-march=armv8-a+norcpc3'
%% has no such macro, as clang's, where the line gave it 1 (found by 1.6.165's probe of a CPU's extensions)
pp_cpu_flag_last([F|Rs], N, T) :- pp_cpu_flag_line(F, N, T0), \+ pp_cpu_flag_derived(F, N, T0), !, ( T0 \== '$undef', pp_cpu_flag_off(F), \+ pp_cpu_flag_before(Rs, N) -> T = '$undef' ; T = T0 ).
pp_cpu_flag_last([_|Rs], N, T) :- pp_cpu_flag_last(Rs, N, T).
%% ... AND ON x86-64 `__POPCNT__', `__CRC32__' and `__XSAVE__' FOLLOW SSE4.2 AND AVX AT THE END (1.6.214; clang's X86TargetInfo::
%% initFeatureMap: popcnt and crc32 with SSE4.2, xsave with AVX, each unless its own -mno- took it): `-mavx2 -mno-avx' has no
%% `__XSAVE__' and `-mno-popcnt -msse4.2' no `__POPCNT__', where the line of the flag that had turned them on stood
pp_cpu_flag_derived(x86(F), N, T) :- T \== '$undef', memberchk(d(N, Own, Not, C), [d('__POPCNT__', '-mpopcnt', '-mno-popcnt', '__SSE4_2__'), d('__CRC32__', '-mcrc32', '-mno-crc32', '__SSE4_2__'), d('__XSAVE__', '-mxsave', '-mno-xsave', '__AVX__')]), F \== Own,
    nb_getval('$ccl_cpu_flags', Fs), ( memberchk(x86(Not), Fs) -> true ; \+ sub_atom(F, 0, _, _, '-mxsave'), pp_cpu_flag_macro(C, '$undef') ), !.
pp_cpu_flag_off(arm(_, E)) :- sub_atom(E, 0, 2, _, no).
pp_cpu_flag_off(armc(_, _, E)) :- sub_atom(E, 0, 2, _, no).
pp_cpu_flag_before(Rs, N) :- pp_cpu_flag_last(Rs, N, T), !, T \== '$undef'.
pp_cpu_flag_before(_, N) :- pp_cpu_table(A, K, C), catch(ccl_cpu_macro(A, K, C, N, T), _, fail), T \== '$undef'.
pp_cpu_flag_line(x86(F), N, T) :- catch(ccl_cpu_flag_macro(x86_64, F, N, T), _, fail).
pp_cpu_flag_line(mac(N0, T0), N, T) :- N = N0, T = T0.   % a macro of the net set of aarch64's extensions (1.6.214, dr_arm_exts_net/4)
pp_cpu_flag_line(arm(A, E), N, T) :- catch(ccl_arm_ext_macro(A, E, N, T), _, fail).
pp_cpu_flag_line(armc(C, A, E), N, T) :- ( catch(ccl_arm_cpu_ext(C, E), _, fail) -> catch(ccl_arm_cpu_ext_macro(C, E, N, T), _, fail) ; catch(ccl_arm_ext_macro(A, E, N, T), _, fail) ).   % -mcpu=CPU+EXT's, the CPU's own where clang's differ from the architecture's (1.6.165, library/ccl_cpuexts.pl)
%% ... AND x86_64h's (clang's X86 driver): `__x86_64h' and `__x86_64h__', and its CPU's RDRND, AES, PCLMUL, RTM and FSGSBASE taken
%% away, whichever CPU a flag names (dr_cpu_x86_flags/2 takes their features from the object)
pp_x86_64h :- nb_current('$ccl_target', target(_, _, T)), atom(T), sub_atom(T, 0, _, _, x86_64h).
pp_x86_64h_macro(N, T) :- memberchk(N-T, ['__x86_64h'-'1', '__x86_64h__'-'1', '__RDRND__'-'$undef', '__AES__'-'$undef', '__PCLMUL__'-'$undef', '__RTM__'-'$undef', '__FSGSBASE__'-'$undef']).
%% A DARWIN TARGET BELOW A macOS VERSION (1.6.161): Num as MMmmpp, 101300 for 10.13; a target of no Darwin answers no
pp_macos_below(Num) :- catch(pp_os(darwin), _, fail), pp_macos_version(Mj, Mn, Sb), Mj * 10000 + Mn * 100 + Sb < Num.
%% WHAT AN OLD DEPLOYMENT TARGET HAS NOT (1.6.161; clang's Darwin::isAlignedAllocationUnavailable and
%% isSizedDeallocationUnavailable, and x86-64's default CPU by the version): below macOS 10.13 C++'s `__cpp_aligned_new', below
%% 10.12 its `__cpp_sized_deallocation', the system's library having not the functions there, and below 10.12 an x86-64 Mac's
%% `__SSE4_1__', its default CPU core2 and not penryn. Each was predefined on every Darwin target
pp_darwin_gone(N) :- memberchk(N-L-Bs, ['__cpp_aligned_new'-cpp-[macos-101300, ios-110000, tvos-110000, watchos-40000],
        '__cpp_sized_deallocation'-cpp-[macos-101200, ios-100000, tvos-100000, watchos-30000], '__SSE4_1__'-any-[macos-101200]]),
    ( L == cpp -> ccl_lang(cpp) ; N == '__SSE4_1__' -> catch(pp_arch(x86_64), _, fail), \+ pp_cpu_table(_, _, _) ; true ),
    catch(pp_apple_kind(K, Sim), _, fail), !,
    (   K == macos -> memberchk(macos-V, Bs), pp_macos_below(V)
    ;   memberchk(K-V, Bs) -> pp_apple_ver_parts(K, Sim, Mj, Mn, Sb), Mj * 10000 + Mn * 100 + Sb < V
    ;   N == '__SSE4_1__' ).   % ... AND APPLE'S OTHER SYSTEMS BY THEIR OWN VERSION (1.6.176; clang's isAlignedAllocationUnavailable by the platform): iOS and tvOS below 11 and 10, watchOS below 4 and 3, visionOS and DriverKit never; an x86 simulator's and Mac Catalyst's CPU core2, no SSE4.1 -- each was the host's macOS version's, 10.4 on Linux, and both C++ macros were gone on every such target
pp_triple_version(T, K, Ns) :- atom(T), atomic_list_concat(Ps, '-', T), member(P, Ps),
    ( K == darwin -> atom_concat(darwin, Vs, P) ; atom_concat(macosx, Vs, P) -> true ; atom_concat(macos, Vs, P) ), !,
    ( Vs == '' -> Ns = [] ; atomic_list_concat(VA, '.', Vs), catch(maplist(atom_number, VA, Ns), _, fail) ).
pp_target_table(TT) :- pp_os(O), pp_arch(A), atomic_list_concat([O, '_', A], TT).
%% AN arm64e TRIPLE'S MACROS (1.6.176; clang's Darwin driver -fptrauth-* and AArch64TargetInfo): `__PTRAUTH__',
%% `__PTRAUTH_INTRINSICS__' and `__arm64e__', on each of Apple's systems; they were not predefined, the CPU's alone
pp_arm64e :- nb_current('$ccl_target', target(_, darwin, T)), atom(T), sub_atom(T, 0, _, _, arm64e).
%% CLANG'S LINE OF FUNCTION MULTIVERSIONING'S MACRO (1.6.183; clang's driver gives `-target-feature -fmv' on aarch64 under -mno-fmv
%% and where the runtime library is not compiler-rt, and AArch64TargetInfo `__HAVE_FUNCTION_MULTI_VERSIONING 1' where it is on):
%% the runtime library is the build's default, and the Mac's clang takes the platform's, compiler-rt on Apple's systems, where
%% Linux's clang takes libgcc on every target -- so an arm64 Darwin target on a Mac has the line in clang's buffer, and on Linux
%% has it not. The macro is defined with the versions themselves since 1.6.214 (library(ccl_mv)); a note's line counted
%% clang's line of it before: the mac job over 1.6.180 found the note of `__APPLE__' redefined one line short
%% on Apple silicon alone
pp_fmv :- pp_arch(arm64), \+ nb_current('$ccl_no_fmv', yes),
    ( nb_current('$ccl_rtlib', R), atom(R), R \== none -> ( R == 'compiler-rt' -> true ; R == platform -> pp_os(darwin) ) ; pp_os(darwin), catch(ccl_host_os(darwin), _, fail) ).   % ... and -rtlib='s (1.6.185): compiler-rt on any system, platform a Darwin target's
%% -O'S MACROS (1.6.161; clang's InitPreprocessor): at -O1 and above, -Og among them, `__OPTIMIZE__' is 1 and `__NO_INLINE__'
%% is not defined, and at -Os and -Oz `__OPTIMIZE_SIZE__' is 1 too; -O0 and a read with no driver keep `__NO_INLINE__'. They
%% were -O0's at every level, so a header's `#ifdef __OPTIMIZE__' road -- glibc's inline functions, its fortify -- was not
%% clang's. The level is in the store's key and a C++ summary's (ccl_config_key/1)
pp_opt_table(T) :- nb_current('$ccl_opt', O), O \== '-O0', ( memberchk(O, ['-Os', '-Oz']) -> T = opt_size ; T = opt ).
%% A CPU FLAG'S MACROS (1.6.161; library/ccl_cpumacros.pl, clang's own, made by module/gen-cpumacros.sh): where a build names a
%% CPU that clang knows -- x86-64's `-march=', aarch64's `-march=' architecture or else its `-mcpu=' -- each macro whose line
%% differs among a machine's CPUs is that CPU's, defined as clang defines it or not at all: `-march=haswell' gives `__AVX2__'
%% and 27 more, where the target's default CPU's were said. The driver sets the table (dr_cpu_table/1); it is in the store's
%% key and a C++ summary's (ccl_config_key/1)
pp_cpu_table(A, K, C) :- nb_current('$ccl_cpu_tab', cpu(A, K, C)).
%% C's levels, the newest first: what -std=c23 answers where C17's table would -- and C11's and C99's own `__STDC_VERSION__'
%% (0.221; C11 6.10.8.1, C99 6.10.8): C17's 201710L answered -std=c11, and -std=c99, taken for C23 by `S >= 23', C23's 202311L
pp_c_std_table(S, c23) :- ccl_c_year(S, Y), Y >= 2023, !.
pp_c_std_table(11, c11) :- !.
pp_c_std_table(99, c99).
pp_c_os_table(CTab, OTab) :- pp_os(O), atomic_list_concat([CTab, '_', O], OTab).   % c23_linux, c23_darwin
pp_gnu_table(Tab) :- pp_os(O), atom_concat(gnu_, O, Tab).   % gnu_linux; gnu_darwin has no row
pp_gnu_table(cpp_gnu) :- ccl_lang(cpp).
%% the tables a level sees beyond cpp's (C++17's): the newest first
pp_std_table(S, cpp26) :- S >= 26.
pp_std_table(S, cpp23) :- S >= 23.
pp_std_table(S, cpp20) :- S >= 20.
%% the headers' tables, the last included first, by the table's kind
%% (ccl_header_macros/2): the summary's facts, the store's rows, or a list
pp_header_macro(N, Ps, Cs) :- nb_getval('$pp_hdrs', Hs), Hs \== [], pp_header_macro_(Hs, N, Ps, Cs).
%% EACH ONE'S TABLE KEPT BESIDE IT (0.298), `hk(H, Path, Kind)': found at its #include, where it was asked under its
%% configuration (pp_hdr_known/3, two nb_setval/2 a header), and not again at each name -- a name that no table
%% defines asked every header's under its configuration
pp_header_macro_([hk(_, P, Kind)|Hs], N, Ps, Cs) :-
    (   pp_header_macro_in(Kind, P, N, Ps0, A), \+ ( pp_header_other(Hs, N, Ps0, A), pp_table_void(P, Kind, N, Hs) ) -> Ps = Ps0, atom_codes(A, Cs)
    ;   pp_header_macro_(Hs, N, Ps, Cs) ).
%% A GUARDED FILE GIVES ITS MACROS ONCE (1.6.196; C17 6.10.2/3 and 6.10.3.5): <l1.h>, <l2.h>, which defines l1's VAL again, and
%% <l1.h> once more took l1's VAL back, where the guard hides l1.h's text, and so did a third header that includes l1.h. A
%% definition of a table is none where its file, which the table names beside it (`#at:I'), has an include guard over its whole
%% text or a `#pragma once' and an older table of the run went through it; asked where an older table has another body of the name
pp_header_other(Hs, N, Ps, A) :- member(hk(_, P, Kind), Hs), pp_header_macro_in(Kind, P, N, Ps1, A1), !, ( A1 \== A -> true ; Ps1 \== Ps -> true ; member(hk(_, P2, K2), Hs), P2 \== P, pp_header_macro_in(K2, P2, N, _, A2), A2 \== A ), !.
pp_table_void(P, Kind, N, Older) :- Older \== [], atomic_list_concat([' ', N, ':'], Key), pp_place_find(Kind, P, 0, Key, F, _), pp_whole_guard(F),
    member(hk(_, P1, K1), Older), ( P1 == F -> true ; pp_table_file(K1, P1, 0, F) ), !.
pp_table_file(Kind, P, I, F) :- atom_concat('#at:', I, AN), catch(pp_header_macro_in(Kind, P, AN, _, A), _, fail), atom(A), !,
    ( once(sub_atom(A, B0, 1, _, ' ')), sub_atom(A, 0, B0, _, FE), pp_place_dec(FE, F0), F0 == F -> true ; I1 is I + 1, pp_table_file(Kind, P, I1, F) ).
pp_whole_guard(F) :- atom_concat('$pp_wguard:', F, K),
    ( nb_current(K, G) -> true ; ( catch(pp_source(F, Lines), _, fail), ccl_hdr_directives(Lines, Ds), pp_guard_whole(Ds, Lines) -> G = yes ; G = no ), nb_setval(K, G) ), G == yes.
%% A GUARD WHOSE #define NAMES ANOTHER MACRO (1.6.204; clang's -Wheader-guard, Preprocessor::HandleEndOfFile): a file that is whole in
%% `#ifndef FOO_H' ... `#endif', whose first directive after it is the #define of another name no further from it than half of the
%% longer one, the guard not defined at the file's end: `'FOO_H' is used as a header guard here, followed by #define of a different
%% macro', with the note at the #define, once a file; it said nothing, and the header is read twice
pp_guard_warn(P) :- ( pp_says(_), ( nb_current('$pp_hg_said', Ps) -> true ; Ps = [] ), \+ memberchk(P, Ps), nb_setval('$pp_hg_said', [P|Ps]), catch(pp_source(P, Lines), _, fail), pp_guard_head(Lines, G, GL, D, DL, Rest),
    D \== G, \+ pp_defined(G), pp_guard_rest(Rest, 1), atom_codes(G, GC), atom_codes(D, DC), length(GC, N1), length(DC, N2), Half is max(N1, N2) // 2, pp_edit_distance(GC, DC, E), E =< Half
    -> last(Lines, line(EL, _)), atomic_list_concat(['\'', D, '\' is defined here; did you mean \'', G, '\'?'], NT),
       pp_warn_note(P, GL, ['\'', G, '\' is used as a header guard here, followed by #define of a different macro'], ' [-Wheader-guard]', at(EL, note(P, DL, NT)))
    ;   true ).
pp_guard_head(Ls0, G, GL, D, DL, Ls) :- pp_guard_open(Ls0, G, GL, Ls1), pp_guard_next(Ls1, DL, define, R2, Ls), pp_ws(R2, R3), pp_word(R3, Dc, _), Dc \== [], atom_codes(D, Dc).
pp_guard_open(Ls0, G, GL, Ls) :- pp_guard_next(Ls0, GL, W, R, Ls), ( W == ifndef -> pp_ws(R, R1), pp_word(R1, Gc, _), Gc \== [], atom_codes(G, Gc) ; W == if, pp_lex_body(R, Ts), pp_ndef_cond(Ts, G) ).
pp_guard_next([line(L, A)|Ls0], N, W, R, Ls) :- ( pp_directive_line(A, B) -> pp_ws(B, B1), pp_word(B1, Wc, R), atom_codes(W, Wc), N = L, Ls = Ls0 ; pp_blank_line(A), pp_guard_next(Ls0, N, W, R, Ls) ).
pp_blank_line(A) :- atom(A), atom_codes(A, Cs), pp_ws(Cs, []).
pp_guard_rest([line(_, A)|Ls], D) :- ( pp_directive_line(A, B) -> pp_ws(B, B1), pp_word(B1, Wc, _), atom_codes(W, Wc),
    ( memberchk(W, [if, ifdef, ifndef]) -> D1 is D + 1, pp_guard_rest(Ls, D1) ; W == endif -> ( D =:= 1 -> \+ ( member(line(_, A1), Ls), \+ pp_blank_line(A1) ) ; D1 is D - 1, pp_guard_rest(Ls, D1) ) ; D =:= 1, memberchk(W, [else, elif, elifdef, elifndef]) -> fail ; pp_guard_rest(Ls, D) ) ; pp_guard_rest(Ls, D) ).
%% ... Levenshtein's, a row at a time
pp_edit_distance(As, Bs, D) :- length(Bs, N), numlist(0, N, R0), pp_edit_rows(As, Bs, 1, R0, R), last(R, D).
pp_edit_rows([], _, _, R, R).
pp_edit_rows([A|As], Bs, I, R0, R) :- pp_edit_row(Bs, A, R0, I, Vs), I1 is I + 1, pp_edit_rows(As, Bs, I1, [I|Vs], R).
pp_edit_row([], _, _, _, []).
pp_edit_row([B|Bs], A, [P, Q|Ps], V0, [V|Vs]) :- ( A =:= B -> S = P ; S is P + 1 ), V is min(S, min(Q, V0) + 1), pp_edit_row(Bs, A, [Q|Ps], V, Vs).
pp_guard_whole(_, Lines) :- member(line(_, A), Lines), pp_directive_line(A, B), pp_ws(B, B1), pp_word(B1, W, R), atom_codes(pragma, W), pp_ws(R, R1), pp_word(R1, W1, _), atom_codes(once, W1), !.
pp_guard_whole([cond(ifndef, G), define(G)|Ds], _) :- G \== none, pp_guard_depth(Ds, 1).
pp_guard_depth([cond(K, _)|Ds], D) :- memberchk(K, [if, ifdef, ifndef]), !, D1 is D + 1, pp_guard_depth(Ds, D1).
pp_guard_depth([cond(endif, _)|Ds], D) :- !, D1 is D - 1, ( D1 =:= 0 -> Ds == [] ; pp_guard_depth(Ds, D1) ).
pp_guard_depth([_|Ds], D) :- pp_guard_depth(Ds, D).
%% a header the run passed through: its path, or its path and the configuration at its #include (0.239), whose table is
%% the one made under it (the memo's key folds it, ccl_hm_key/2)
pp_hdr_known(P-C, P, Kind) :- !, pp_with_cfg(C, ccl_header_macros_known(P, Kind)).
pp_hdr_known(P, P, Kind) :- ccl_header_macros_known(P, Kind).
pp_header_macro_in(indexed(TK), _, N, Ps, A) :- '$ccl_hml'(N, TK, raw(L)), !, pp_raw_macro(L, N, Ps, A).   % a summary's lines under its table's key (0.239: under the path, two configurations of one header mixed)
pp_header_macro_in(store(K), H, N, Ps, A) :- ccl_kb_macro(H, K, N, Ps, A).
pp_header_macro_in(list(KL), _, N, Ps, A) :- ccl_hml_list(KL, N, Ps, A).
pp_raw_macro(L, N, Ps, A) :-                                                       % the line as written, its `.' off; parsed into a FRESH term: term_to_atom given a bound one compares
    atom_length(L, Len), L1 is Len - 1, sub_atom(L, 0, L1, 1, A0), term_to_atom(T, A0), T = macro(N, Ps, text(A)).
%% ... EACH LANGUAGE HAS ITS OWN ATTRIBUTE TEST (1.6.166; clang's Preprocessor::RegisterBuiltinMacros): `__has_cpp_attribute' is
%% C++'s and `__has_c_attribute' C's, and the other is no macro -- Apple's <sys/cdefs.h> has `#ifndef __has_cpp_attribute',
%% `#define __has_cpp_attribute(x) 0', which clang's -E -dM lists in C and the compiler's did not (the Mac job); its use where
%% nothing defines it is clang's `function-like macro '__has_cpp_attribute' is not defined'. `__is_target_variant_os' and
%% `__is_target_variant_environment' are names too, 0 with no target variant
pp_builtin_name('__has_cpp_attribute') :- !, ccl_lang(cpp).
pp_builtin_name('__has_c_attribute') :- !, ccl_lang(c).
pp_builtin_name(N) :- memberchk(N, ['__has_include', '__has_include_next', '__has_feature', '__has_extension', '__has_attribute',
    '__has_embed', '__has_declspec_attribute', '__has_builtin', '__has_constexpr_builtin', '__has_warning', '__is_identifier', '__building_module', '__FILE__', '__FILE_NAME__', '__LINE__',
    '__COUNTER__', '__DATE__', '__TIME__', '__INCLUDE_LEVEL__', '__BASE_FILE__', '__is_target_arch', '__is_target_vendor', '__is_target_os', '__is_target_environment',
    '__is_target_variant_os', '__is_target_variant_environment']).

%% the predefined macros, pp_predef(Name, any | Arch | cpp, Text) at the end of
%% the file, are answered by name on a miss (pp_predef_macro/3): 580 of them,
%% defined at every run they cost 25 ms, and a file names ten
%% THE OPERATING SYSTEM IS A TABLE OF ITS OWN (the Linux port, 0.93): the predefined table was taken from the
%% reference compiler on macOS, so `__APPLE__' and `__MACH__' were `any' and Linux compiled as a Mac with glibc's
%% headers under it -- glibc's and libc++'s __config each branch on the platform's macros. darwin or linux, from the
%% module's compile-time answer (ccl_host_os/1), `uname -s' only without the module.
pp_os(O) :-
    (   nb_current('$pp_os', O0) -> O = O0
    ;   once(catch(ccl_host_os(O1), _, fail)) -> O = O1, nb_setval('$pp_os', O)
    ;   ( once(catch(proc_run('uname -s', 5000, Out, _), _, fail)), atom_codes(A1, Out), sub_atom(A1, 0, _, _, 'Linux') -> O = linux ; O = darwin ),
        nb_setval('$pp_os', O) ).
pp_arch(A) :-                                                                    % the module's compile-time arch; uname only without the module
    (   nb_current('$pp_arch', A0) -> A = A0
    ;   once(catch(ccl_host_arch(A1), _, fail)) -> A = A1, nb_setval('$pp_arch', A)
    ;   ( once(catch(proc_run('uname -m', 5000, Out, _), _, fail)), atom_codes(A1, Out), sub_atom(A1, 0, _, _, arm) -> A = arm64 ; A = x86_64 ),
        nb_setval('$pp_arch', A) ).

%% ---- a file as lines --------------------------------------------------------------
%% line(N, Atom): a logical line -- continuations joined, comments gone (a
%% block comment's lines counted), strings and character constants kept as
%% they stand -- kept per process by path. The physical lines come from
%% atomic_list_concat/3, and only a line holding a slash or ending in a
%% backslash is walked code by code: a walk in cocolog costs about a
%% microsecond a character, and the SDK's closure of <stdio.h> is 700,000.
%% (sub_atom/5 with a free position enumerates, 150 us a call: a line is
%% tested through atom_codes/2 and memberchk/2, builtins both.)
pp_source(Path, Lines) :-
    ( nb_current('$ccl_trigraphs', yes) -> Tri = yes, KP = '$pp_srct:' ; Tri = no, KP = '$pp_src:' ),
    atom_concat(KP, Path, K),
    (   nb_current(K, L0), L0 \== none -> Lines = L0
    ;   ( catch(pp_read_text(Path, Codes0), _, fail) -> pp_trigraphs(Tri, Codes0, Codes1), pp_dir_comments(Codes1, Codes), atom_codes(A, Codes), atomic_list_concat(Phys, '\n', A), nb_setval('$pp_cmt_open', none), pp_lines(Phys, 1, out, Lines1), nb_getval('$pp_cmt_open', CO), atom_concat('$pp_cmt:', Path, KC), nb_setval(KC, CO) ; Lines1 = [] ),
        pp_preincludes(Path, Pre), append(Pre, Lines1, Lines),   % -include's files ahead of the command's file (1.6.177)
        nb_setval(K, Lines) ).
%% -include FILE (1.6.177; clang's InitPreprocessor AddImplicitInclude): an `#include "FILE"' ahead of the file that the command
%% names, each in the command's order, at its line 0, which the words write `<built-in>:1'; FILE that the working directory holds
%% by its own path, as clang looks there first. It was `unknown argument'
pp_preincludes(Path, Pre) :- nb_current('$ccl_preincludes', [_|_]), nb_getval('$ccl_preincludes', Fs), pp_pre_top(T), catch(absolute_file_name(Path, A), _, fail), A == T, !,
    findall(line(0, X), ( member(F, Fs), ( F = m(G) -> X = imacros(G) ; atomic_list_concat(['#include "', F, '"'], X0), X = d(X0) ) ), Pre).   % a directive's line, d(Text) (pp_line_mark/3); -imacros's, imacros(FILE) (1.6.178)
pp_preincludes(_, []).
pp_pre_top(T) :- nb_current('$pp_e_top', E), atom(E), E \== none, catch(absolute_file_name(E, T), _, fail), !.   % -E's file (dr_preprocess/2)
pp_pre_top(T) :- pp_seg_top(T), T \== none.
%% TRANSLATION PHASE 1's TRIGRAPHS (C17 5.2.1.1), before the lines are spliced, so `??/' at a line's end continues
%% it: only in the ISO modes before C23, as clang (`-std=c17' reads them, `gnu17' and C23 do not), and only a file
%% that holds a `??' is walked at all
pp_trigraphs(yes, Cs0, Cs) :- append(_, [63, 63|_], Cs0), !, pp_tri(Cs0, Cs).
pp_trigraphs(_, Cs, Cs).
pp_tri([], []).
pp_tri([63, 63, C|R], [M|Out]) :- pp_trigraph(C, M), !, pp_tri(R, Out).
pp_tri([C|R], [C|Out]) :- pp_tri(R, Out).
pp_trigraph(61, 35).     % ??=  #
pp_trigraph(40, 91).     % ??(  [
pp_trigraph(47, 92).     % ??/  backslash
pp_trigraph(41, 93).     % ??)  ]
pp_trigraph(39, 94).     % ??'  ^
pp_trigraph(60, 123).    % ??<  {
pp_trigraph(33, 124).    % ??!  |
pp_trigraph(62, 125).    % ??>  }
pp_trigraph(45, 126).    % ??-  ~
%% A SOURCE FILE'S TEXT (1.6.218; C17 5.1.1.2/1, phase 1; clang's Lexer): the byte order mark at its head is no character of it, a line ends at `\r\n' and at a
%% lone `\r' as it does at `\n', and a null character is white space, in a literal itself; so is Unicode's white space in the program's own files, a space. A file of Windows's was refused where a macro's body goes on over a
%% line, `lexical error', and its #include had `extra tokens at end of #include directive'; one with the mark was refused at its first line, `unknown
%% type name'; and the text after a null character was no part of the program, with no word
pp_read_text(F, Cs) :- read_file_to_codes(F, Cs0), ( Cs0 = [65279|Cs1] -> true ; Cs1 = Cs0 ), ( ( memberchk(0, Cs1) ; pp_uspaced(F, Cs1) ) -> pp_nuls(Cs1, out, Cs2) ; Cs2 = Cs1 ), pp_line_ends(Cs2, Cs).
pp_uspaced(F, Cs) :- \+ catch(ir_hdr_lib_path(F), _, fail), sort(Cs, Us), member(C, Us), C >= 0x80, pp_uspace(C), !.
pp_uspace(C) :- ( C >= 0x2000, C =< 0x200A ; memberchk(C, [0x85, 0xA0, 0x1680, 0x180E, 0x2028, 0x2029, 0x202F, 0x205F, 0x3000]) ), !.
pp_line_ends(Cs0, Cs) :- memberchk(13, Cs0), !, atom_codes(A, Cs0), atomic_list_concat(Ps, '\r\n', A), atomic_list_concat(Ps, '\n', B),
    ( sub_atom(B, _, 1, _, '\r') -> atomic_list_concat(Qs, '\r', B), atomic_list_concat(Qs, '\n', D) ; D = B ), atom_codes(D, Cs).
pp_line_ends(Cs, Cs).
pp_nuls([], _, []).
pp_nuls([0|Cs], St, Us) :- !, ( St = lit(_) -> append("\\000", Vs, Us) ; Us = [32|Vs] ), pp_nuls(Cs, St, Vs).
pp_nuls([C|Cs], out, [32|Us]) :- C >= 0x80, pp_uspace(C), !, pp_nuls(Cs, out, Us).
pp_nuls([C|Cs], St, [C|Us]) :- pp_nuls_state(St, C, Cs, St1), ( St1 = skip(St2) -> Cs = [D|Cs1], Us = [D|Us1], pp_nuls(Cs1, St2, Us1) ; pp_nuls(Cs, St1, Us) ).
pp_nuls_state(out, 47, [47|_], skip(line)) :- !.
pp_nuls_state(out, 47, [42|_], skip(block)) :- !.
pp_nuls_state(out, Q, _, lit(Q)) :- ( Q =:= 34 ; Q =:= 39 ), !.
pp_nuls_state(line, 10, _, out) :- !.
pp_nuls_state(block, 42, [47|_], skip(out)) :- !.
pp_nuls_state(lit(Q), 92, [D|_], skip(lit(Q))) :- D =\= 0, !.
pp_nuls_state(lit(Q), C, _, out) :- ( C =:= Q ; C =:= 10 ), !.
pp_nuls_state(St, _, _, St).
%% A COMMENT THAT GOES ON OVER THE LINES IN A DIRECTIVE IS THE DIRECTIVE'S (1.6.218; C17 5.1.1.2/1.3, a comment is one space before the
%% directives run): `#define TWO 2 /* it's */ + 0 /* don't', then `do it */ + 1' is TWO's body to the second line's end, which was `could not read
%% this item', the text after the comment read as the file's, and the raw lexer, which ended the directive at its first line, read the
%% comment's own words as tokens: perl's `#define GV_ADD 0x01 /* ... so don't try to free what's there. */' said the words of a character
%% literal. Each such line has the backslash that joins it to the next, before either reads it
pp_dir_comments(Cs0, Cs) :- memberchk(42, Cs0), memberchk(35, Cs0), atom_codes(A, Cs0), atomic_list_concat(Ls, '\n', A), pp_dc_any(Ls), !, pp_dc_lines(Ls, out, Ls1), !, atomic_list_concat(Ls1, '\n', A1), atom_codes(A1, Cs).
pp_dir_comments(Cs, Cs).
pp_dc_any([L|Ls]) :- ( pp_dc_open(L) -> true ; pp_dc_any(Ls) ).
pp_dc_open(L) :- atomic_list_concat([P, _|Ps], '/*', L), pp_dc_hash(P), last([_|Ps], Q0), ( Ps == [] -> atomic_list_concat([_, Q], '/*', L) ; Q = Q0 ), \+ sub_atom(Q, _, 2, _, '*/').
pp_dc_hash(P) :- atom_codes(P, Cs), pp_ws(Cs, R), pp_hash_intro(R, _).
pp_dc_lines([], _, []).
pp_dc_lines([L|Ls], out, Out) :- pp_raw_join(L, Ls, _, Rest, K), !, length(Pre, K), append(Pre, Rest, Ls), append([L|Pre], Out1, Out), pp_dc_lines(Rest, out, Out1).   % C++'s raw string over lines, whose `#' begins no directive
pp_dc_lines([L|Ls], out, [L1|Ls1]) :- !, atom_codes(L, Cs), ( memberchk(47, Cs) -> pp_clean(Cs, _, St0) ; St0 = out ),
    ( St0 == in, pp_ws(Cs, R), pp_hash_intro(R, _), Ls \== [] -> St = dir, pp_dc_joined(L, L1) ; St = St0, L1 = L ), pp_dc_lines(Ls, St, Ls1).
pp_dc_lines([L|Ls], St0, [L1|Ls1]) :- atom_codes(L, Cs), ( pp_close(Cs, R) -> pp_clean(R, _, St1), ( St1 == in -> St = St0 ; St = out ) ; St = St0 ), ( St == dir, Ls \== [] -> pp_dc_joined(L, L1) ; L1 = L ), pp_dc_lines(Ls, St, Ls1).
pp_dc_joined(L, L1) :- ( pp_ends_backslash(L) -> L1 = L ; atom_concat(L, '\\', L1) ).
pp_lines([], _, St, []) :- ( St == in, nb_current('$pp_cmt_line', L0) -> nb_setval('$pp_cmt_open', L0) ; true ).   % a comment that the file's end leaves open, kept by the file's lines (1.6.85, pp_cond_end/0)
pp_lines([P|Ps], N, in, Lines) :- !,                                              % inside a block comment: to its end
    (   atom_codes(P, Cs), pp_close(Cs, R1) -> atom_codes(Rest, R1), pp_lines([Rest|Ps], N, out, Lines)
    ;   N1 is N + 1, pp_lines(Ps, N1, in, Lines) ).
pp_lines([P|Ps], N, out, Lines) :- pp_raw_join(P, Ps, P1, Ps1, K), !, N1 is N + K, pp_lines_raw(P1, Ps1, N, N1, Lines).
pp_lines([P|Ps], N, out, Lines) :-
    atom_codes(P, Cs),
    (   \+ memberchk(47, Cs), \+ pp_ends_backslash(P) -> pp_line_mark(P, Cs, X), Lines = [line(N, X)|Lines1], N1 is N + 1, St1 = out, Ps1 = Ps
    ;   pp_join(Cs, P, Ps, N, Joined, Ps1, N1), pp_clean(Joined, Out, St1), ( St1 == in -> nb_setval('$pp_cmt_line', N) ; true ),
        atom_codes(OA, Out), pp_line_mark(OA, Out, X), Lines = [line(N, X)|Lines1] ),
    pp_lines(Ps1, N1, St1, Lines1).
%% A RAW STRING LITERAL THAT SPANS LINES (C++ only, 0.138): a line that opens `R"d(' and does not close it with `)d"'
%% takes the next lines, newlines kept, up to the line that closes it, and the whole is one line of the first one's
%% number; the lexers count the newlines inside the literal, and the lines after it keep their numbers. A line holds
%% `R"' where the split by it gives two parts or more (0.184): sub_atom/5 with its start free tries every start in
%% cocolog 2.11 (clauses over between/3), 26 us a line of 80 characters, where the split takes 0.7 us.
pp_raw_join(P, Ps, P1, Ps1, K) :- nb_current('$ccl_lang', cpp), atomic_list_concat(Rs, 'R"', P), Rs = [_, _|_], atom_codes(P, Cs), pp_raw_open(Cs, D), !,
    pp_raw_more(Ps, D, Qs, Ps1), length(Qs, K), atomic_list_concat([P|Qs], '\n', P1).
pp_raw_more([Q|Qs], D, [Q|Rs], Rest) :- atom_codes(Q, QCs), append([41|D], [34], Close),
    (   append(_, Tail, QCs), append(Close, After, Tail) -> ( pp_raw_open(After, D2) -> pp_raw_more(Qs, D2, Rs, Rest) ; Rs = [], Rest = Qs )
    ;   pp_raw_more(Qs, D, Rs, Rest) ).
%% the joined line goes on as any other: one that holds a `/' or ends in a backslash through the cleaning
pp_lines_raw(P1, Ps1, N, N1, [line(N, X)|Lines1]) :- atom_codes(P1, Cs),
    (   \+ memberchk(47, Cs), \+ pp_ends_backslash(P1) -> OA = P1, Out = Cs, N2 is N1 + 1, Ps2 = Ps1, St1 = out
    ;   pp_join(Cs, P1, Ps1, N1, Joined, Ps2, N2), pp_clean(Joined, Out, St1), atom_codes(OA, Out) ),
    pp_line_mark(OA, Out, X), pp_lines(Ps2, N2, St1, Lines1).
%% A DIRECTIVE LINE IS MARKED AS IT IS MADE (0.188): line(N, d(Atom)), its codes at hand here, once a file and process
%% (pp_source/2 keeps the lines); a text line keeps its atom. pp_directive_line/2 takes the mark: a line was converted
%% to codes at every test -- each run over the file, each false group skipped -- 1.40 million tests and as many
%% conversions in a cold read of <thread> over libc++ 21, the most of them text lines
pp_line_mark(A, Cs, X) :- ( pp_ws(Cs, R), pp_hash_intro(R, _) -> X = d(A) ; X = A ).
pp_hash_intro([35|Body], Body) :- !.
pp_hash_intro([37, 58|Body], Body).   % `%:' IS `#' (C 6.4.6/3, [lex.digraph]; 0.201): `%:include <x>' and `%:define' are directives
%% does the line open a raw string it leaves open? Its delimiter: a walk over ordinary strings, character literals and
%% comments, so a `R"' inside them is no literal
pp_raw_open([], _) :- !, fail.
pp_raw_open([47, 47|_], _) :- !, fail.
pp_raw_open([47, 42|R], D) :- !, append(_, [42, 47|R1], R), !, pp_raw_open(R1, D).
pp_raw_open([34|R], D) :- !, pp_skip_quoted(R, 34, R1), pp_raw_open(R1, D).
pp_raw_open([39|R], D) :- !, pp_skip_quoted(R, 39, R1), pp_raw_open(R1, D).
pp_raw_open([C|R], D) :- pp_ident_start(C), !, pp_take_ident(R, Id, R1),
    ( R1 = [34|R2], memberchk([C|Id], ["R", "u8R", "uR", "UR", "LR"]) -> pp_raw_lit(R2, D) ; pp_raw_open(R1, D) ).
pp_raw_open([C|R], D) :- C >= 0'0, C =< 0'9, !, pp_take_number(R, R1), pp_raw_open(R1, D).   % a pp-number with its separators, `1'000'
pp_raw_open([_|R], D) :- pp_raw_open(R, D).
pp_raw_lit(R, D) :- append(D0, [40|Body], R), length(D0, ND), ND =< 16, \+ ( member(X, D0), memberchk(X, [32, 41, 92, 9, 34]) ), !, append([41|D0], [34], Close),
    ( append(_, Tail, Body), append(Close, After, Tail) -> pp_raw_open(After, D) ; D = D0 ).
pp_skip_quoted([], _, []).
pp_skip_quoted([92, _|R], Q, R1) :- !, pp_skip_quoted(R, Q, R1).
pp_skip_quoted([Q|R], Q, R) :- !.
pp_skip_quoted([_|R], Q, R1) :- pp_skip_quoted(R, Q, R1).
pp_ident_start(C) :- ( C >= 0'a, C =< 0'z ; C >= 0'A, C =< 0'Z ; C == 0'_ ; C >= 128 ), !.   % a character past ASCII is an identifier's (0.196)
pp_take_ident([C|R], [C|Id], R1) :- ( pp_ident_start(C) ; C >= 0'0, C =< 0'9 ), !, pp_take_ident(R, Id, R1).
pp_take_ident(R, [], R).
pp_take_number([C|R], R1) :- ( pp_ident_start(C) ; C >= 0'0, C =< 0'9 ; C == 39 ; C == 0'. ), !, pp_take_number(R, R1).
pp_take_number(R, R).
pp_ends_backslash(P) :- atom_length(P, L), L > 0, L1 is L - 1, sub_atom(P, L1, 1, 0, Last),
    ( Last == '\\' -> true ; atom_codes(Last, [C]), ( C == 32 ; C == 9 ), atom_codes(P, Cs), memberchk(92, Cs), pp_before_backslash(Cs, _) ).   % TRAILING WHITESPACE AFTER THE BACKSLASH still splices ([lex.phases]/2 as clang reads it, with a warning; 0.99): the last character asked first, since every line comes through here
pp_before_backslash(Cs, C1) :- reverse(Cs, R), pp_skip_ws(R, [92|R1]), reverse(R1, C1).
pp_skip_ws([C|R], R1) :- ( C == 32 ; C == 9 ), !, pp_skip_ws(R, R1).
pp_skip_ws(R, R).
%% a line ending in a backslash continues on the next
pp_join(Cs, P, Ps, N, Joined, Ps1, N1) :-
    pp_join_(Cs, P, Ps, N, Pieces, Ps1, N1), ( Pieces = [One] -> Joined = One ; pp_ws(Cs, R), pp_hash_intro(R, _) -> foldl(pp_join_piece, Pieces, [], Joined) ; pp_spl_join(Pieces, Joined) ).
pp_join_(Cs, P, Ps, N, Pieces, Ps1, N1) :-
    (   pp_ends_backslash(P), Ps = [Q|Qs] -> pp_before_backslash(Cs, C1), !, N0 is N + 1, atom_codes(Q, QCs), pp_join_(QCs, Q, Qs, N0, Pc1, Ps1, N1), Pieces = [C1|Pc1]
    ;   Pieces = [Cs], Ps1 = Ps, N1 is N + 1 ).
pp_join_piece(P, J0, J) :- append(J0, P, J).
%% THE TOKENS OF A LINE THAT A BACKSLASH CONTINUES STAND ON THEIR OWN PHYSICAL LINES (1.6.196; C17 5.1.1.2/1.2, clang's place of a
%% token, which __LINE__ and every word name): in a text line the splice between two tokens is a newline, which the lexers
%% count (0.138); inside a name, a literal or a comment it goes, and its newline stands after the token. A directive's line is
%% joined with none. The tokens after a splice had the line's first number: `if (n) \' and `a = 300;' said the word at the `if'
%% ... the pieces with a mark at each splice, walked with the state of the text -- code, a literal, a line's or a block's comment
pp_spl_join(Ps, Out) :- findall(Cs, ( member(P, Ps), ( atom(P) -> atom_codes(P, Cs) ; Cs = P ) ), Css), pp_spl_marked(Css, Ms0), pp_spl_norm(Ms0, Ms), pp_spl_walk(Ms, code, 0' , 0, Out).
%% ... a splice inside a token goes past it: a name's or a number's characters, a literal's prefix, a comment's or an operator's
pp_spl_norm([A, nl|R], Ms) :- integer(A), pp_spl_next(R, B, Ns, R1), pp_spl_one(A, B), !, append([A, B, nl|Ns], R1, R2), pp_spl_norm_(R2, Ms).
pp_spl_norm([A|R], [A|Ms]) :- pp_spl_norm(R, Ms).
pp_spl_norm([], []).
pp_spl_norm_([A|R], [A|Ms]) :- pp_spl_norm(R, Ms).
pp_spl_next([nl|R], B, [nl|Ns], R1) :- !, pp_spl_next(R, B, Ns, R1).
pp_spl_next([B|R], B, [], R).
pp_spl_one(A, B) :- pp_spl_idc(A), ( pp_spl_idc(B) ; memberchk(B, [34, 39]), memberchk(A, [0'L, 0'u, 0'U, 0'8, 0'R]) ), !.
pp_spl_one(A, B) :- pp_spl_opc(A), pp_spl_opc(B).
pp_spl_opc(C) :- memberchk(C, [0'+, 0'-, 0'*, 0'/, 0'%, 0'&, 0'|, 0'^, 0'<, 0'>, 0'=, 0'!, 0':, 0'#, 0'., 0'?]).
pp_spl_marked([Cs], Cs) :- !.
pp_spl_marked([Cs|Css], Ms) :- append(Cs, [nl|Ms1], Ms), pp_spl_marked(Css, Ms1).
pp_spl_walk([], _, _, N, Out) :- pp_spl_owed(N, Out, []).
pp_spl_walk([nl|R], St, P, N, Out) :- !, N1 is N + 1, ( St == code -> pp_spl_owed(N1, Out, Out1), pp_spl_walk(R, code, 10, 0, Out1) ; pp_spl_walk(R, St, P, N1, Out) ).
pp_spl_walk([C|R], code, P, N, Out) :- !,
    (   C =:= 0'/, R = [0'/|_] -> St = lc ; C =:= 0'/, R = [0'*|_] -> St = bc ; ( C =:= 0'" ; C =:= 0'', \+ pp_spl_idc(P) ; C =:= 0'', memberchk(P, [0'L, 0'u, 0'U]) ) -> St = q(C) ; St = code ),
    Out = [C|Out1], pp_spl_walk(R, St, C, N, Out1).
pp_spl_walk([92, C|R], q(Q), _, N, [92, C|Out]) :- integer(C), !, pp_spl_walk(R, q(Q), C, N, Out).
pp_spl_walk([C|R], q(Q), _, N, [C|Out]) :- C =:= Q, !, pp_spl_owed(N, Out, Out1), pp_spl_walk(R, code, C, 0, Out1).
pp_spl_walk([0'*, 0'/|R], bc, _, N, [0'*, 0'/|Out]) :- !, pp_spl_owed(N, Out, Out1), pp_spl_walk(R, code, 0'/, 0, Out1).
pp_spl_walk([C|R], St, _, N, [C|Out]) :- pp_spl_walk(R, St, C, N, Out).
pp_spl_owed(0, Out, Out) :- !.
pp_spl_owed(N, [10|Out], Out1) :- N1 is N - 1, pp_spl_owed(N1, Out, Out1).
pp_spl_idc(C) :- ( pp_ident_start(C) ; C >= 0'0, C =< 0'9 ), !.
%% one line's codes without its comments; `in' when a block comment stays open
pp_clean([], [], out).
pp_clean([C|R], Out, St) :- pp_cc(C, R, Out, St).
pp_cc(47, [47|_], [], out) :- !.
pp_cc(47, [42|R], [32|Out], St) :- !, ( pp_close(R, R1) -> pp_clean(R1, Out, St) ; Out = [], St = in ).
pp_cc(34, R, [34|Out], St) :- !, pp_quoted(R, 34, R1, S), pp_clean(R1, Out1, St), append(S, Out1, Out).
pp_cc(39, R, [39|Out], St) :- !, pp_quoted(R, 39, R1, S), pp_clean(R1, Out1, St), append(S, Out1, Out).
pp_cc(C, R, [C|Out], St) :- pp_clean(R, Out, St).
pp_close([42, 47|R], R) :- !.
pp_close([_|R], R1) :- pp_close(R, R1).
pp_quoted([], _, [], []) :- !.
pp_quoted([Q|R], Q, R, [Q]) :- !.
pp_quoted([92, C|R], Q, R1, [92, C|S]) :- !, pp_quoted(R, Q, R1, S).
pp_quoted([C|R], Q, R1, [C|S]) :- pp_quoted(R, Q, R1, S).
%% a directive line: `#' first, blanks before it allowed; Body the codes after
%% it (atom_codes/2 and a walk over the blanks: sub_atom/5 costs 70 us here);
%% a text line fails at the head, its atom no d(_) (pp_line_mark/3, 0.188)
pp_directive_line(d(A), Body) :- atom_codes(A, Cs), pp_ws(Cs, R), pp_hash_intro(R, Body).
%% a text line's tokens, at its line; a macro body or a directive's tail --
%% all in the preprocessor's mode: `#' and `##' punctuators, a number as spelled;
%% a text line's tokens that white space precedes marked, h(T, ['$sp']) (0.209)
pp_lex_line(N, A, Toks) :-
    (   ( ccl_digit_quotes(A, A1) -> ccl_lex_atom_marked(A1, N, T0, Rest), ccl_quotes_joined(T0, A, T) ; ccl_lex_atom_marked(A, N, T, Rest) ) -> ( Rest \== [], nb_getval('$pp_top', yes) -> pp_lex_refuse(N) ; true ),
        ( nb_getval('$pp_top', yes), ( memberchk(tok(other, _, _), T) ; memberchk(h(tok(other, _, _), _), T) ), ccl_rc_on -> pp_stray(A, N, T, Toks) ; nb_current('$pp_spelled_out', yes), once(( memberchk(tok(other, _, _), T) ; memberchk(h(tok(other, _, _), _), T) ; sub_atom(A, _, 2, _, '\'\'') )), pp_e_quotes(A, N, T), fail ; Toks = T ), ( nonvar(T0), T0 \== T -> true ; pp_lit_warns(A, T) )   % ... a constant that no space parts from a number is converted nowhere (1.6.196)
    ;   Toks = [] ).
%% A CHARACTER THAT BEGINS NO TOKEN, IN A BUILD THAT GOES ON (1.6.204; clang's lexer, tok::unknown): `@', a backquote, a `\' and a
%% quote that its line does not close ended the read with one error, and every later error of the file was lost. Each is a token that fits
%% no place, tok(other, Code, Line), at which its item stops with the words of what the place wanted, and the read goes on from the
%% next. A literal left open takes the rest of its line (its warning is pp_lit_toks/2's); a character past ASCII between tokens is an error of its own, `unexpected character <U+201C>' or, where a name
%% may go on with it, `not allowed at the start of an identifier', and is left out
pp_stray(A, N, T0, Toks) :- atom_codes(A, Cs), pp_current_file(F),
    (   pp_open_quote(Cs, none, Cs1, Q) -> ( nb_current('$pp_open_quotes', Qs) -> true ; Qs = [] ), nb_setval('$pp_open_quotes', [F-N|Qs]),
        atom_codes(A1, Cs1), ( ccl_lex_atom_marked(A1, N, T1, _) -> true ; T1 = [] ), pp_stray_toks(T1, F, T2), append(T2, [h(tok(other, Q, N), ['$sp'])], Toks)
    ;   pp_stray_toks(T0, F, Toks) ).
%% ... -E says a literal left open and an empty constant, and writes the line as it is
pp_e_quotes(A, N, T) :- pp_says(F), atom_codes(A, Cs), ( member(X, T), pp_unwrap(X, tok(lit, E, _), _), memberchk(E, ['\'\'', 'L\'\'', 'u\'\'', 'U\'\'', 'u8\'\'']) -> pp_warn(F, N, ['empty character constant'], ' [-Winvalid-pp-token]') ; true ), ( pp_open_quote(Cs, none, _, Q) -> pp_open_warn(F, N, Q) ; true ).
pp_stray_toks([], _, []).
pp_stray_toks([X, tok(other, C, N)|Ts0], F, Us) :- integer(C), C >= 128, pp_unwrap(X, tok(K, V, L), HS), memberchk(K, [id, kw]), atom(V), !,   % ... in a name, which goes on with it, as clang's lexer carries on
    dr_hex4(C, H), pp_warn(F, N, ['character <U+', H, '> not allowed in an identifier'], error), atom_codes(V, Vs), append(Vs, [C], Vs1), ( Ts0 = [tok(K2, V2, _)|Ts1], memberchk(K2, [id, kw]), atom(V2) -> atom_codes(V2, C2), append(Vs1, C2, Vs2), Ts = Ts1 ; Vs2 = Vs1, Ts = Ts0 ),
    atom_codes(V1, Vs2), ( HS == [] -> X1 = tok(id, V1, L) ; X1 = h(tok(id, V1, L), HS) ), pp_stray_toks([X1|Ts], F, Us).
pp_stray_toks([X|Ts], F, Us) :- pp_unwrap(X, tok(other, C, N), _), integer(C), C >= 128, !,
    dr_hex4(C, H), ( catch(ccl_id_cp(more, C), _, fail) -> W = ['character <U+', H, '> not allowed at the start of an identifier'] ; W = ['unexpected character <U+', H, '>'] ), pp_warn(F, N, W, error), pp_stray_toks(Ts, F, Us).
pp_stray_toks([X|Ts], F, [X|Us]) :- pp_stray_toks(Ts, F, Us).
pp_warn_top(L, Ws, Fl) :- ( pp_says(F) -> pp_warn(F, L, Ws, Fl) ; true ).
pp_open_warn(F, N, Q) :- ( Q =:= 0'" -> W = 'missing terminating \'"\' character' ; W = 'missing terminating \' character' ), pp_warn(F, N, [W], ' [-Winvalid-pp-token]').
%% the line up to a quote that nothing closes, less its literal's prefix, and the quote; a digit separator is none, and a line of a raw
%% string is not cut
pp_open_quote(Cs, P, Cs1, Q) :- pp_open_quote_(Cs, P, [], Rev, Q), !, reverse(Rev, Cs1).
pp_open_quote_([Q|Cs], P, R0, R, Q1) :- memberchk(Q, [0'", 0'']), !,
    (   Q =:= 0'', pp_digit_sep(R0, Cs) -> pp_open_quote_(Cs, Q, [Q|R0], R, Q1)
    ;   Q =:= 0'", R0 = [0'R|_] -> fail
    ;   pp_quote_close(Cs, Q, Lit, Cs1) -> reverse(Lit, LR), append(LR, [Q|R0], R1), pp_open_quote_(Cs1, P, R1, R, Q1)
    ;   Q1 = Q, pp_open_prefix(R0, R) ).
pp_open_quote_([C|Cs], _, R0, R, Q) :- pp_open_quote_(Cs, C, [C|R0], R, Q).
pp_quote_close([92, C|Cs], Q, [92, C|L], R) :- !, pp_quote_close(Cs, Q, L, R).
pp_quote_close([Q|Cs], Q, [Q], Cs) :- !.
pp_quote_close([C|Cs], Q, [C|L], R) :- pp_quote_close(Cs, Q, L, R).
%% ... a `'' inside a number, C++14's and C23's digit separator
pp_digit_sep(R0, [C|_]) :- ( ccl_lang(cpp) -> true ; ccl_c_at_least(23) ), code_type(C, alnum), pp_word_back(R0, W), W = [D|_], code_type(D, digit).
pp_word_back(R0, W) :- pp_word_back(R0, [], W).
pp_word_back([C|R], W0, W) :- ( code_type(C, alnum) ; C =:= 0'_ ; C =:= 0'. ; C =:= 0'' ), !, pp_word_back(R, [C|W0], W).
pp_word_back(_, W, W).
pp_open_prefix(R0, R) :- pp_word_back(R0, W), memberchk(W, ["L", "u", "U", "u8"]), !, reverse(W, WR), append(WR, R, R0).
pp_open_prefix(R, R).
pp_hex_value(Hs, V) :- append("0x", Hs, Cs), number_codes(V, Cs).
%% ... a line that does not lex whole, in the file or in its own header, whose text the file's run takes (1.6.196)
pp_lex_refuse(N) :- ( nb_current('$pp_own_text', yes) -> pp_current_file(F), pp_own_stop(F), throw(error(syntax_error(cicilang_ast(F, lexical, line(N))), cicilang_ast(F))) ; throw(lexical(N)) ).
pp_lex_body(Codes, Toks) :- atom_codes(A, Codes), ( ccl_lex_atom(A, 0, T, _) -> Toks = T ; Toks = [] ).
%% A MACRO'S BODY (0.209): each token's mark in its line, 1 where white space came before it -- a body's tokens have no
%% line of their own, pp_wrap/6 gives them the invocation's. A NAME WRITTEN WITH A UNIVERSAL CHARACTER NAME keeps its
%% spelling (0.228, ccl_ucn_mark/4) as an argument's token keeps its marks, h(tok(K, V, Mark), ['$ucn'(Spelling)]), which
%% the expansion's hide set joins (pp_body_el/6), so `#x' spells it as written -- a parameter's name aside, which its
%% argument replaces
pp_lex_mbody(Codes0, Ps, Toks) :- ( memberchk(0'', Codes0) ; memberchk(0'", Codes0) ), pp_open_quote(Codes0, none, Codes1, Q), !, pp_lex_mbody(Codes1, Ps, T1), append(T1, [tok(other, Q, 1)], Toks).   % ... a literal left open, one token to the line's end (1.6.204, pp_stray/4)
pp_lex_mbody(Codes, Ps, Toks) :- atom_codes(A, Codes), ( ccl_lex_atom_marked(A, 0, T, _) -> pp_body_marks(T, Ps, Toks) ; Toks = [] ).
pp_body_marks([], _, []).
pp_body_marks([h(tok(K, V, _), Ms)|Xs], Ps, [T|Ts]) :- !, ( memberchk('$sp', Ms) -> M = 1 ; M = 0 ),
    ( memberchk('$ucn'(A), Ms), \+ pp_param_name(V, Ps) -> T = h(tok(K, V, M), ['$ucn'(A)]) ; T = tok(K, V, M) ), pp_body_marks(Xs, Ps, Ts).
pp_body_marks([tok(K, V, _)|Xs], Ps, [tok(K, V, 0)|Ts]) :- pp_body_marks(Xs, Ps, Ts).
pp_param_name(V, Ps) :- Ps \== obj, ( memberchk(V, Ps) ; memberchk(va(V), Ps) ), !.

%% ---- the run: files, lines, tokens ----------------------------------------------
%% a file whose whole text is one `#ifndef X ... #endif' with X defined by
%% its end is guarded: a later #include of it, X still defined, is nothing --
%% the SDK's headers include sys/cdefs.h ten times over, 760 lines each
pp_include_file(Path, Out0, Out) :-
    nb_getval('$pp_files', Fs), ( memberchk(Path, Fs) -> true ; nb_setval('$pp_files', [Path|Fs]) ),
    nb_getval('$pp_stack', St), length(St, Depth),
    (   Depth > 120 -> Out0 = Out
    ;   pp_guarded(Path) -> Out0 = Out
    ;   St \== [], catch(ccl_reading(Path), _, fail) -> pp_own_text(Path), Out0 = Out   % a header that the reader has open: its directives alone (1.6.189, below)
    ;   ( nb_current('$pp_hier', Hr), is_list(Hr), nb_getval('$pp_hier_name', HN), HN \== none -> nb_setval('$pp_hier', [Depth-HN|Hr]) ; true ), ( St \== [], \+ catch(ccl_own_header(Path), _, fail) -> nb_setval('$pp_scratch', none) ; true ), nb_setval('$pp_stack', [Path|St]), pp_out_key(K), atom_concat('$pp_of:', K, KF), nb_setval(KF, Path),
        ( pp_mt_on -> nb_getval('$pp_mt_line', IL), pp_mt_note(enter(IL, Path)) ; true ),
        ( nb_current('$pp_conds', C0) -> true ; C0 = [] ), nb_setval('$pp_conds', []),   % the file's open conditionals, its own (1.6.85, pp_cond_open/1)
        \+ \+ ( pp_source(Path, Lines), pp_run(Lines, OutF, []), pp_cond_end, nb_setval(K, OutF), pp_note_guard(Path, Lines) ),   % EACH FILE IN A SCOPE THAT BACKTRACKS (below)
        nb_setval('$pp_conds', C0),
        ( pp_mt_on -> pp_mt_note(leave) ; true ),
        nb_getval('$pp_stack', [_|St1]), nb_setval('$pp_stack', St1),
        Out0 = [pp_out(K)|Out] ).
%% A HEADER THAT THE READER HAS OPEN IS NO TEXT OF A NESTED RUN (1.6.189; C17 6.10.2/3, and the guard of a header in force where
%% it includes another): the run of a header that its raw read did not take, which an #include in another header asks, runs an
%% #include of a header that the reader is reading -- its includer, at any depth (ccl_reading/1) -- for its directives alone, the
%% macros that it defines, as the file's run runs its own headers (pp_own_text/1). Its text stood in the run again, its guard not
%% defined there: SWI-Prolog's pl-util.h, pl-thread.h and pl-global.h, each `#include "pl-incl.h"' that pl-incl.h includes, each
%% read pl-incl.h whole again, 3,400 lines and its headers, 20 s each, and SWI-Prolog.h's `struct pl_value' stood twice in the
%% unit, `redefinition of 'pl_value'' under pl-global.h's name at SWI-Prolog.h's line
%% cocolog reclaims the heap on backtracking and by nothing else (its DESIGN-compiling.md: no collector), so a
%% deterministic run keeps every term it ever built: the flatten of <vector>'s closure peaked at 3.1 GB. Each file is
%% preprocessed inside \+ \+, which throws its garbage away -- the lines, the lexed tokens, the expansions -- and only
%% its output survives, copied once into a global under a fresh key; the stream carries pp_out(K) where the file's
%% tokens go, and pp_finish splices them in. The macro table, the guards, the file list are globals and survive alike.
pp_out_key(K) :- nb_getval('$pp_outs', N), N1 is N + 1, nb_setval('$pp_outs', N1), atom_concat('$pp_out:', N1, K).
pp_guarded(Path) :- pp_guard_key(Path, K), nb_current(K, G), G \== none, pp_defined(G).
%% ... THE GUARD IS FOUND PAST THE COMMENTS AND THE BLANK LINES AROUND IT (1.6.214; clang's MultipleIncludeOpt): the file's first line that
%% holds something is `#ifndef X', `#if !defined X' or `#if !defined(X)', its #endif is the last, and no #else stands at its depth. A file's
%% text ends in a newline, an empty line after the #endif, so that no guard was found at all: each was run again, its text all skipped,
%% which -H showed and which <stdio.h> paid seven times over <bits/types.h>
pp_guard_key(Path, K) :- pp_once_key(Path, A), atom_concat('$pp_guard:', A, K).
pp_note_guard(Path, Lines) :- pp_guard_key(Path, K), ( nb_current(K, _) -> true ; pp_guard_open(Lines, G, _, Ls), pp_guard_rest(Ls, 1) -> nb_setval(K, G) ; nb_setval(K, none) ).
pp_current_file(F) :- nb_getval('$pp_stack', [F|_]), !.
pp_current_file(none).
pp_run([], Out, Out).
pp_run([line(0, imacros(G))|Ls], Out0, Out) :- !, pp_imacros(G), pp_run(Ls, Out0, Out).   % -imacros FILE: its macros, its text dropped (1.6.178)
pp_run([line(N, A)|Ls], Out0, Out) :-
    (   pp_directive_line(A, Body) -> pp_directive(Body, N, Ls, Ls1, Out0, Out1), pp_run(Ls1, Out1, Out)
    ;   nb_getval('$pp_top', yes), pp_import_line(A, Spec), pp_current_file(From), ccl_resolve_include(Spec, From, Path), ccl_header_macros_known(Path, Kind), nb_getval('$pp_hdrs', Hs), \+ memberchk(hk(Path, _, _), Hs),
        nb_setval('$pp_hdrs', [hk(Path, Path, Kind)|Hs]), nb_getval('$pp_ninc', I0), I1 is I0 + 1, nb_setval('$pp_ninc', I1), fail
    ;   pp_lex_line(N, A, Toks), ( nb_getval('$pp_top', yes) -> b_setval('$pp_line_out', Out0) ; true ), pp_toks(top, Toks, Ls, Ls1, Out0, Out1), ( nb_getval('$pp_top', yes) -> ( nb_current('$pp_hint', [_|_]), Out0 \== Out1 -> pg_hint_next(Out0, Out1) ; true ), pp_depth_seg(Out0, Out1) ; true ), pp_run(Ls1, Out1, Out) ).   % the top run's depth, a text line at a time (0.310, pp_top_inner/0)
%% -imacros FILE (1.6.178; clang's InitPreprocessor AddImplicitIncludeMacros): FILE run ahead of every -include's, its macros
%% kept and its text dropped, the working directory's first; FILE that is nowhere is -include's fatal error at `<built-in>:1'.
%% It was `unknown argument'
pp_imacros(G) :- pp_current_file(From),
    (   ccl_resolve_include(local(G), From, Path) -> pp_dep_note(Path)   % a file of -M and its kin (1.6.183)
    ;   atomic_list_concat(['''', G, ''' file not found'], M), ( nb_getval('$pp_top', yes) -> throw(error(pp_fatal(M, here(From, 0)), _)) ; throw(pp_fatal(0, M)) ) ),
    (   nb_getval('$pp_top', yes) -> ( ccl_own_header(Path) -> pp_own_include(Path, 0) ; pp_lib_include(local(G), Path, 0, no, _, []) )
    ;   pp_include_file(Path, _, []) ).
%% the stream: tokens, or h(Token, HideSet) from an expansion
pp_unwrap(h(T, HS), T, HS) :- !.
pp_unwrap(T, T, []).
pp_strip([], []).
pp_strip([X|Xs], [T|Ts]) :- pp_unwrap(X, T, _), pp_strip(Xs, Ts).
%% the tokens of a line (or of an argument), expanded into the output; a
%% function-like macro's arguments may run on to the following lines, pulled
%% as needed. M top gives the bare tokens; marks keeps each token as the
%% stream has it, its mark and its hide set, for an argument's substitution
%% (0.209, 0.210)
pp_toks(_, [], Ls, Ls, Out, Out).
%% IN A CONDITION `defined' AND ITS OPERAND ARE NOT EXPANDED WHERE A MACRO WROTE THEM (1.6.218; C17 6.10.1/4; clang's EvaluateDefined, which reads the
%% operand with the expansion off): over `#define FOO 1' and `#define HAVE_FOO defined(FOO)', `#if HAVE_FOO' asked `defined(1)', `macro name must be an
%% identifier', and until 1.6.196 the group was left out with no word; a function-like macro's body, `(defined(FOO) && x)', too
pp_toks(M, [X|Xs], Ls, Ls1, Out0, Out) :- ( X = tok(id, defined, _) -> true ; X = h(_, _), pp_unwrap(X, tok(id, defined, _), _) ), nb_current('$pp_in_if', yes), pp_def_operand(Xs, Xs1), !, append(Os, Xs1, Xs), !, append([X|Os], Out1, Out0), pp_toks(M, Xs1, Ls, Ls1, Out1, Out).
pp_toks(M, [X|Xs], Ls, Ls1, Out0, Out) :-
    pp_unwrap(X, T, HS),
    (   T = tok(id, '_Pragma', L), M \== marks, pp_pragma_bad(Xs, Ls, L, Xs1, Ls2) -> pp_toks(M, Xs1, Ls2, Ls1, Out0, Out)
    ;   T = tok(id, '_Pragma', L), M \== marks, pp_pragma_op(Xs, Ls, Xs1, Ls2) -> ( memberchk('$parg'(_), HS) -> A = arg ; A = text ), pp_pragma_run(A, Xs, Ls, L, Out0, Out1), pp_toks(M, Xs1, Ls2, Ls1, Out1, Out)   % _Pragma("...") is a #pragma; one in a macro's argument is run where the macro's text has the parameter (1.6.218)
    ;   T = tok(id, VK, _), M \== marks, memberchk(VK, [introduced, deprecated, obsoleted]), pp_avail_version(Xs, E, V, Xs2) -> Out0 = [T, E, V|Out1], pp_toks(M, Xs2, Ls, Ls1, Out1, Out)   % an availability attribute's version, no constant (1.6.163, pp_avail_version/4)
    ;   T = tok(num, Cs, L), M \== marks, \+ pp_plain_int(Cs), \+ nb_current('$pp_spelled_out', yes), pp_num_fault(Cs, W) -> pp_num_refuse(L, W, n(Cs, HS)), Out0 = [tok(id, '$rc_num', L)|Out1], pp_toks(M, Xs, Ls, Ls1, Out1, Out)   % a number that is no constant, clang's words (1.6.85, pp_num_fault/2)
    ;   T = tok(lit, Sa, L), M \== marks, nb_current('$pp_strs', [_|_]), pp_str_said(Sa, HS, L), fail
    ;   T = tok(lit, _, L), M \== marks, Xs = [tok(id, Sj, L)|_], ccl_lang(cpp), pp_sfx_joined(HS, Sj, F) -> pp_sfx_refuse(F, L), Out0 = [T|Out1], pp_toks(M, Xs, Ls, Ls1, Out1, Out)   % (1.6.291, pp_sfx_joined/3)
    ;   T = tok(id, N, L), nb_current('$pp_poison', Pz), Pz \== [], memberchk(N, Pz), pp_name_marks(HS, _, HS0), \+ ( member(Hx, HS0), ( atom(Hx) ; Hx = '$was'(_) ) ), \+ ( nb_current('$pp_poison_at', PF-L), pp_current_file(PF) ), pp_poison_use(L) -> true   % a poisoned name in the text, clang's words (1.6.84); one that a macro of earlier gives is no use of it, as GCC has it
    ;   T = tok(K, N, L), ( K == id ; K == kw ), \+ memberchk(N, HS), pp_expand(N, L, HS, Xs, Ls, Xs1, Ls2) -> ( nb_current('$pp_marks', [_|_]), pp_says(MF) -> pg_mark_use(N, L, HS, MF) ; true ), pp_toks(M, Xs1, Ls2, Ls1, Out0, Out)
    ;   M == marks -> ( T = tok(id, '_Pragma', _) -> ( X = h(_, HSp) -> Y = h(T, ['$parg'(_)|HSp]) ; Y = h(T, ['$parg'(_)]) ) ; Y = X ), Out0 = [Y|Out1], pp_toks(M, Xs, Ls, Ls1, Out1, Out)   % a _Pragma of an argument, whose words have no note of the scratch space
    ;   Out0 = [T|Out1], pp_toks(M, Xs, Ls, Ls1, Out1, Out) ).
%% A NAME AGAINST A LITERAL'S CLOSING QUOTE IS ITS SUFFIX IN C++ ([lex.ext]/10; 1.6.291): `"%"PRId64', `"x"A"y"' and `operator""x' took the name for a word of its own; clang++ says an error and reads on so. None that begins with `_' or that the
%% standard library's operators have; the program's files alone, the literal and the name as the line has them
pp_sfx_joined(HS, S, F) :- ( HS == [] ; HS == ['$sp'] ), \+ sub_atom(S, 0, 1, _, '_'), \+ dr_suffix_valid(S), \+ nb_current('$ccl_lib_unit', yes), pp_current_file(F), atom(F), \+ catch(ir_hdr_lib_path(F), _, fail), !.
pp_sfx_refuse(F, L) :- E = error(refusal('invalid suffix on literal; C++11 requires a space between literal and identifier [-Wreserved-user-defined-literal]', here(F, L)), _), ( ccl_rc_on -> ccl_soft(E) ; throw(E) ).
%% AN AVAILABILITY ATTRIBUTE'S VERSION IS NO CONSTANT (1.6.162; clang's ParseAvailabilityAttribute and its version tuple):
%% `introduced=10.15.4', `deprecated=10.15.2' and `obsoleted=' take a version of one to three numbers, dots or underscores
%% between them, which the 1.6.85 check of a pp-number refused as `invalid suffix '.4' on floating constant' -- and Apple's
%% headers write one in each `API_AVAILABLE(macos(10.15.4))' since 1.6.161 answered their features: the mac job's reads of
%% <stdlib.h> and <string.h> stopped there, and 163 C fixtures' builds lost malloc, free and strlen. The number after the
%% key and its `=' passes as the text has it
pp_avail_version([X1, X2|Xs], E, V, Xs) :- pp_unwrap(X1, E, _), E = tok(p, '=', _), pp_unwrap(X2, V, _), V = tok(num, Cs, _), pp_version_codes(Cs).
pp_version_codes(Cs) :- Cs = [C|_], code_type(C, digit), forall(member(D, Cs), ( code_type(D, digit) ; D =:= 0'. ; D =:= 0'_ )), once(( member(D, Cs), ( D =:= 0'. ; D =:= 0'_ ) )).   % digits and a dot or an underscore between them: a plain integer, or a number of another shape, after the key keeps 1.6.85's check and words -- `s.deprecated = 08' is `invalid digit '8' in octal constant' still
%% its operand, the parenthesized group as it stands -- a macro's #x is still unexpanded there
pp_pragma_op(Xs, Ls, Rest, Ls1) :- pp_paren_next(Xs, Ls, Xs0, Ls0), pp_collect_args(none, Xs0, Ls0, _, _, _, Rest, Ls1).
%% `_Pragma("X")' IS `#pragma X' (1.6.218; C17 6.10.9, [cpp.pragma.op]): the directive's own clauses take it, with each word that they say noted `<scratch
%% space>:N: note: expanded from here', as clang's -- N counts what the run put in its scratch space: two lines at its start, two for each `_Pragma', one for
%% each `#', `##' and builtin macro, two for the first of __DATE__ and __TIME__; after a library header, whose expansions this run does not make as clang does,
%% the word has no such note --. Seven kinds of pragma had a road of their own from the operator, 1.6.82 to 1.6.204, and every other did nothing: a header of
%% `_Pragma("once")' included twice was `redefinition of', and `_Pragma("GCC poison X")', `push_macro' and `GCC system_header' were lost. The operand is
%% expanded first, `_Pragma(STR(message(x)))'. AND ONE IN A MACRO'S ARGUMENT was dropped as the argument was expanded, `ID(_Pragma("pack(1)") struct s {...};)'
%% laying the struct with no cap and no word: it stays among the argument's tokens (C17 6.10.3.1), and runs once where the macro's text has the parameter
pp_scratch(K) :- ( nb_current('$pp_scratch', N), integer(N) -> N1 is N + K, nb_setval('$pp_scratch', N1) ; true ).
pp_pragma_run(A, Xs, Ls, L, Out0, Out1) :- pp_paren_next(Xs, Ls, Xs0, Ls0), pp_collect_args(none, Xs0, Ls0, [A0], _, _, _, _), pp_toks(marks, A0, [], _, A1, []), pp_strip(A1, [S]), pp_pragma_str_codes(S, C0), !, pp_destringize(S, C0, Cs), pp_scratch(2),
    ( A == text, nb_current('$pp_scratch', N) -> true ; N = none ), nb_setval('$pp_prag_at', N), ( pp_directive_(pragma, [32|Cs], [], L, [], _, Out0, Out1) -> true ; Out1 = Out0 ), nb_setval('$pp_prag_at', off), ( nb_current('$pp_hint', [_|_]) -> b_setval('$pp_hint_at', Out1) ; true ).
pp_pragma_run(_, _, _, _, Out, Out).
pp_destringize(tok(str, _, _), Cs, Cs) :- !.
pp_destringize(_, [], []) :- !.
pp_destringize(S, [0'\\, C|Cs], [C|Ds]) :- ( C =:= 0'" ; C =:= 0'\\ ), !, pp_destringize(S, Cs, Ds).
pp_destringize(S, [C|Cs], [C|Ds]) :- pp_destringize(S, Cs, Ds).
%% ... what is no name on that line, and a name that a macro has (1.6.204)
pp_poison_words(Cs, L) :- ( pp_says(F), pp_lex_body(Cs, Ts), member(T, Ts), ( T = tok(K, N, _), memberchk(K, [id, kw]) -> pp_defined(N), pp_warn(F, L, ['poisoning existing macro'], ''), fail ; pp_warn(F, L, ['can only poison identifier tokens'], error) ) -> true ; true ).
%% ... whose operand is no string in parentheses (1.6.204; C17 6.10.9/1, clang's Lex_Pragma): `_Pragma takes a parenthesized string
%% literal', and the text goes on where clang's lexer stopped; it was taken with no word, or was a syntax error
pp_pragma_bad(Xs, Ls, L, Xs1, Ls1) :- pp_says(F),
    (   \+ pp_paren_next(Xs, Ls, _, _) -> Xs1 = Xs, Ls1 = Ls
    ;   pp_paren_next(Xs, Ls, Xs0, Ls0), Xs0 = [_, S, C|R], pp_unwrap(S, ST, _), pp_pragma_lit(ST) -> \+ pp_unwrap(C, tok(p, ')', _), _), Xs1 = [C|R], Ls1 = Ls0
    ;   ( nb_current('$pp_scratch', N0) -> true ; N0 = none ), ( pp_paren_next(Xs, Ls, Xs0, Ls0), pp_collect_args(none, Xs0, Ls0, [A0], _, _, _, _), pp_toks(marks, A0, [], _, A1, []), pp_strip(A1, [S1]), pp_pragma_lit(S1) -> Bad = no ; Bad = yes ), nb_setval('$pp_scratch', N0),   % ... that a macro may write, `_Pragma(STR(message(x)))'
        Bad == yes, pp_pragma_op(Xs, Ls, Xs1, Ls1)
    ), pp_warn(F, L, ['_Pragma takes a parenthesized string literal'], error).
pp_pragma_lit(tok(K, A, _)) :- memberchk(K, [lit, str]), ( atom(A) -> sub_atom(A, _, 1, 0, '"') ; true ).
%% GCC's poison (1.6.84): the names of the pragma's line, and clang's words at a later use of one
pp_poison_names(Cs, Ns) :- pp_ws(Cs, C1), pp_word(C1, W, R), ( W == [] -> Ns = [] ; atom_codes(N, W), Ns = [N|Ns1], pp_poison_names(R, Ns1) ).
%% ... in a build that goes on its word, and the name is what it was (1.6.204): it ended the read
pp_poison_use(L) :- ( ccl_rc_on -> true ; nb_current('$pp_spelled_out', yes) ), pp_says(F), !, pp_warn(F, L, ['attempt to use a poisoned identifier'], error), fail.
pp_poison_use(L) :- pp_current_file(F), throw(error(refusal('attempt to use a poisoned identifier', here(F, L)), _)).
%% A NUMBER THAT IS NO CONSTANT, IN CLANG'S WORDS (1.6.85; C17 6.4.4.1/1, 6.4.4.2/1, [lex.icon]/1, [lex.fcon]/1; the steps of
%% clang's NumericLiteralParser): a pp-number of the text -- not of an argument that `#' spells, nor of a skipped group --
%% was taken as the lexer cut it: `08' as 8, `0x' as 0, `0b' as 0, `1e' and `0x1.8' a syntax error. Its words at its line:
%% `invalid digit 'D' in decimal|octal|binary constant' where a hex digit stands past the digits, `exponent has no digits',
%% `hexadecimal floating constant requires an exponent' (C++: `literal'), and `invalid suffix 'S' on integer|floating
%% constant' where the suffix is none of u, l, ll, f, f16, q, z, wb, i, j in their orders. In C++ a ud-suffix -- `_' and a
%% name, the library's s, h, min, ms, us, ns, i, il, if, and C++20's d and y -- is the literal operator's; GCC's decimal
%% floats' df, dd and dl are taken; a digit separator is skipped
%% ... in a unit whose errors go on the number is a name whose uses say nothing (1.6.196, ccl_rc_on/0)
pp_num_refuse(L, W, HS) :- ccl_rc_on, !, pp_current_file(F), pp_num_words(W, Xs), atomic_list_concat(Xs, A), pp_num_notes(HS, F, L, A), ccl_soft(error(refusal(A, here(F, L)), _)), ccl_rc_names([tok(id, '$rc_num', L)]).
pp_num_refuse(L, W, HS) :- pp_current_file(F), pp_num_words(W, Xs), atomic_list_concat(Xs, A), pp_num_notes(HS, F, L, A), throw(error(refusal(A, here(F, L)), _)).
%% ... one that a macro's body writes has clang's note of each macro, the innermost last (1.6.218); an argument's has none
pp_num_notes(n(Cs, HS0), F, L, A) :- pp_hs_names(HS0, HS), pp_num_writers(HS, Cs, Ms), findall(n(NF, NL, ['expanded from macro ''', N, '''']), ( member(N, Ms), catch(pp_macro_place(N, NF, NL), _, fail) ), Ns0), reverse(Ns0, Ns), ( Ns == [] -> true ; ccl_ref_note(F, L, [A], Ns) ).
pp_num_writers([], _, []).
pp_num_writers([N|HS], Cs, Ms) :- ( atom(N), catch(pp_macro(N, _, B), _, fail), memberchk(tok(num, Cs, _), B) -> findall(M, ( member(M, [N|HS]), atom(M) ), Ms) ; pp_num_writers(HS, Cs, Ms) ).
pp_num_words(W, Xs) :- findall(X, ( member(X0, W), ( is_list(X0) -> atom_codes(X, X0) ; X = X0 ) ), Xs).
pp_num_fault([0'0, X|R], W) :- ( X == 0'x ; X == 0'X ), R = [C|_], ( pp_hex_digit(C) ; C == 0'. ), !, pp_num_hex(R, W).
pp_num_fault([0'0, X, D|R], W) :- ( X == 0'b ; X == 0'B ), ( D == 0'0 ; D == 0'1 ), !, pp_num_skip(pp_bin_digit, [D|R], S, _),
    ( S = [C|_], pp_hex_digit(C), \+ pp_ud_suffix(S) -> W = ['invalid digit ''', [C], ''' in binary constant'] ; pp_num_suffix(S, int, W) ).
pp_num_fault([0'0|R], W) :- !, pp_num_skip(pp_oct_digit, R, S0, _),
    ( S0 == [] -> fail ; S0 = [D|_], D >= 0'0, D =< 0'9, pp_num_skip(pp_dec_digit, S0, E, _), E = [P|_], memberchk(P, [0'., 0'e, 0'E]) -> pp_num_common(E, decimal, W) ; pp_num_common(S0, octal, W) ).
pp_num_fault(Cs, W) :- pp_num_skip(pp_dec_digit, Cs, S, _), pp_num_common(S, decimal, W).
pp_num_hex(R, W) :- pp_num_skip(pp_hex_digit, R, S0, H1), ( S0 = [0'.|S1] -> pp_num_skip(pp_hex_digit, S1, S2, H2), Dot = yes ; S2 = S0, H2 = no, Dot = no ),
    ( H1 == no, H2 == no -> pp_num_hex_words('a significand', W)
    ; S2 = [P|S3], ( P == 0'p ; P == 0'P ) -> pp_num_sign(S3, S4), pp_num_skip(pp_dec_digit, S4, S5, HE), ( HE == no -> W = ['exponent has no digits'] ; pp_num_suffix(S5, float, W) )
    ; Dot == yes -> pp_num_hex_words('an exponent', W)
    ; pp_num_suffix(S2, int, W) ).
pp_num_hex_words(What, ['hexadecimal floating ', K, ' requires ', What]) :- ( ccl_lang(cpp) -> K = literal ; K = constant ).
%% ... the digits' end: a hex digit there is a wrong digit, unless a ud-suffix starts there; a point and an exponent make a float
pp_num_common(S, Radix, W) :- S = [C|_], pp_hex_digit(C), C \== 0'e, C \== 0'E, \+ pp_ud_suffix(S), !, W = ['invalid digit ''', [C], ''' in ', Radix, ' constant'].
pp_num_common(S, _, W) :- ( S = [0'.|S1] -> pp_num_skip(pp_dec_digit, S1, S2, _), K0 = float ; S2 = S, K0 = int ),
    ( S2 = [E|S3], ( E == 0'e ; E == 0'E ) -> pp_num_sign(S3, S4), pp_num_skip(pp_dec_digit, S4, S5, HE), ( HE == no -> W = ['exponent has no digits'] ; pp_num_suffix(S5, float, W) )
    ; pp_num_suffix(S2, K0, W) ).
pp_num_sign([C|S], S) :- ( C == 0'+ ; C == 0'- ), !.
pp_num_sign(S, S).
pp_num_skip(P, [C|S], R, yes) :- call(P, C), !, pp_num_skip_(P, S, R).
pp_num_skip(P, [39, C|S], R, H) :- call(P, C), !, pp_num_skip(P, [C|S], R, H).
pp_num_skip(_, S, S, no).
pp_num_skip_(P, [C|S], R) :- ( call(P, C) ; C == 39, S = [C2|_], call(P, C2) ), !, pp_num_skip_(P, S, R).
pp_num_skip_(_, S, S).
pp_hex_digit(C) :- ( C >= 0'0, C =< 0'9 ; C >= 0'a, C =< 0'f ; C >= 0'A, C =< 0'F ), !.
pp_dec_digit(C) :- C >= 0'0, C =< 0'9.
pp_oct_digit(C) :- C >= 0'0, C =< 0'7.
pp_bin_digit(C) :- ( C == 0'0 ; C == 0'1 ), !.
%% ... the suffix, read as clang reads it: each piece once, a size once, an unsigned and a long long not on a float
pp_num_suffix([], _, _) :- !, fail.
pp_num_suffix(S, float, _) :- memberchk(S, ["df", "dd", "dl", "DF", "DD", "DL"]), !, fail.
pp_num_suffix(S, K, W) :- pp_sfx(S, K, s(no, no, no), Rest, Imag), ( Rest \== [] ; Imag == yes ), \+ pp_ud_suffix(S), Rest \== [], !,
    ( K == float -> KW = floating ; KW = integer ), pp_utf8_points(S, S1), W = ['invalid suffix ''', S1, ''' on ', KW, ' constant'].
%% ... its characters past ASCII by their bytes (1.6.218)
pp_utf8_points([], []).
pp_utf8_points([C|Cs], [U|Us]) :- ( pp_escape_utf8(C, raw, Cs, U, Cs1) -> true ; U = C, Cs1 = Cs ), pp_utf8_points(Cs1, Us).
pp_sfx([C|R], K, s(Sz, U, I), Rest, Imag) :- pp_sfx_piece(C, R, K, Sz, U, I, R1, s(Sz1, U1, I1)), !, pp_sfx(R1, K, s(Sz1, U1, I1), Rest, Imag).
pp_sfx(Rest, _, s(_, _, I), Rest, I).
pp_sfx_piece(C, R, float, no, U, I, R1, s(yes, U, I)) :- ( C == 0'f ; C == 0'F ), !, ( R = [0'1, 0'6|R1] -> true ; ccl_lang(cpp), ( R = [0'3, 0'2|R1] ; R = [0'6, 0'4|R1] ; R = [0'1, 0'2, 0'8|R1] ) -> true ; R1 = R ).   % C++23's f32, f64 and f128 ([lex.fcon]; 1.6.85, mended after chain87: cxx23b.cpp)
pp_sfx_piece(C, [F, 0'1, 0'6|R], float, no, U, I, R, s(yes, U, I)) :- ccl_lang(cpp), ( C == 0'b, F == 0'f ; C == 0'B, F == 0'F ), !.   % ... and bf16
pp_sfx_piece(C, R, float, no, U, I, R, s(yes, U, I)) :- ( C == 0'q ; C == 0'Q ), !.
pp_sfx_piece(C, R, int, Sz, no, I, R, s(Sz, yes, I)) :- ( C == 0'u ; C == 0'U ), !.
pp_sfx_piece(C, R, K, no, U, I, R1, s(yes, U, I)) :- ( C == 0'l ; C == 0'L ), !, ( R = [C|R1] -> K == int ; R1 = R ).
pp_sfx_piece(C, R, int, no, U, I, R, s(yes, U, I)) :- ( C == 0'z ; C == 0'Z ), !.
pp_sfx_piece(C, R, _, Sz, U, no, R, s(Sz, U, yes)) :- memberchk(C, [0'i, 0'I, 0'j, 0'J]), !.
pp_sfx_piece(C, [B|R], int, no, U, I, R, s(yes, U, I)) :- \+ ccl_lang(cpp), ( C == 0'w, B == 0'b ; C == 0'W, B == 0'B ), !.
%% ... a ud-suffix of C++ ([lex.ext]/1, [over.literal]/1; clang's isValidUDSuffix)
pp_ud_suffix(S) :- ccl_lang(cpp), ( S = [0'_|T], \+ T = [0'_|_] -> true ; atom_codes(A, S), ( memberchk(A, [h, min, s, ms, us, ns, il, i, if]) -> true ; memberchk(A, [d, y]), ccl_std_at_least(20) ) ), !.
pp_pragma_str_codes(tok(str, Cs, _), Cs) :- !.
pp_pragma_str_codes(tok(lit, A, _), Cs) :- atom(A), atom_codes(A, [0'"|Cs0]), append(Cs, [0'"], Cs0).   % a text line's literal as written
%% a name that is a macro: its expansion, hidden from itself, pushed back for the rescan; the name's mark of white space
%% the expansion's first token's (pp_wrap/6)
pp_expand(N, L, HS, Xs, Ls, Xs1, Ls) :- ( N == '__LINE__', memberchk('$end'(EL), HS) -> pp_presumed(EL, PL, _), Body = [tok(int, PL, L)] ; pp_builtin_obj(N, L, Body) ), !,   % ... of a call over several lines, its closing `)'s line, as clang and gcc have it (1.6.286)
    ( memberchk(N, ['__DATE__', '__TIME__']) -> ( nb_current('$pp_scratch_date', yes) -> true ; nb_setval('$pp_scratch_date', yes), pp_scratch(2) ) ; pp_scratch(1) ), pp_name_marks(HS, M0, HS1), pp_wrap(Body, M0, [N|HS1], L, W, _), append(W, Xs, Xs1).
pp_expand(N, L, HS, Xs, Ls, Xs1, Ls1) :- pp_text_builtin(N), pp_paren_next(Xs, Ls, Xs0, Ls0), !,   % A FEATURE QUESTION IN A TEXT LINE (0.198), as clang answers one: `__has_cpp_attribute(nodiscard)' in an expression was a call of nothing
    pp_collect_args(N-L, Xs0, Ls0, Args0, _, _, Rest, Ls1), ( Args0 = [A0] -> pp_strip(A0, Args) ; Args = [] ), pp_builtin_answer(N, Args, V), pp_scratch(1), pp_name_marks(HS, M0, HS1), pp_wrap([tok(int, V, L)], M0, [N|HS1], L, W, _), append(W, Rest, Xs1).
pp_expand(N, L, HS, Xs, Ls, Xs1, Ls1) :-
    pp_macro(N, Ps, Body), pp_name_marks(HS, M0, HS1),
    (   Ps == obj -> pp_wrap(Body, M0, [N|HS1], L, W, ME), pp_push(W, ME, Xs, Xs1), Ls1 = Ls
    ;   pp_paren_next(Xs, Ls, Xs0, Ls0) -> pp_collect_args(N-L, Xs0, Ls0, Args0, RSeps, RP, Rest, Ls1),
        ( pp_args_fault(Ps, Args0, RP, Ls1, W0), pp_args_refuse(N, L, Ps, Args0, RSeps, RP, W0, Fix) -> true ; Fix = fixed(Args0, RSeps) ),
        ( Fix = left -> pp_mark(M0, tok(id, N, L), [N|HS1], X0), Xs1 = [X0|Rest] ; Fix = fixed(Args1, RSeps1), pp_fit_args(Ps, Args1, RSeps1, Args), pp_elided(Ps, Args1, Ps1), pp_subst(Body, Ps1, Args, Subst), ( nb_current('$pp_bad_paste', [_|_]) -> pp_bad_pastes(N, L) ; true ), pp_rparen_meet(RP, HS1, HS20), ( RP \== none, pp_tok_line(RP, EL), EL \== L, \+ memberchk('$end'(_), HS20) -> HS2 = ['$end'(EL)|HS20] ; HS2 = HS20 ), pp_wrap(Subst, M0, [N|HS2], L, W, ME), pp_push(W, ME, Rest, Xs1) ) ).
%% a variadic macro's call that writes nothing for its last parameter, no comma before it either: `A(x)', `A()' of `A(x, ...)', `C()' of `C(...)' (1.6.286; clang's isVarargsElidedUse)
pp_elided(Ps, Args, Ps1) :- ( append(_, [va(_)], Ps), length(Ps, NP), ( Args == [[]] -> NP =< 2 ; length(Args, NA), NA < NP ) -> append(Ps, ['$elided'], Ps1) ; Ps1 = Ps ).
%% ... GNU's `, ## __VA_ARGS__' drops the comma there, but in strict C where the macro names no parameter
pp_comma_goes(Ps) :- memberchk('$elided', Ps), \+ ( ccl_lang(c), nb_current('$ccl_iso', yes), length(Ps, 2) ).
%% A CALL WHOSE ARGUMENTS ARE NOT AS MANY AS THE MACRO'S PARAMETERS (1.6.196; C17 6.10.3/4, a constraint, [cpp.replace.general]/5; clang's
%% ReadMacroCallArgumentList): `#define A(x) x' and `A(1, 2)' was 1, the second argument dropped with no word, and too few were names that
%% nothing declares. Clang's `too many arguments provided to function-like macro invocation', `too few arguments ...' and, where the file
%% ends inside the call, `unterminated function-like macro invocation', with the note `macro 'A' defined here' at its #define; the call's
%% tokens go, and the name stands there as an identifier. A macro of one parameter takes `A()', and a variadic one a call with nothing for
%% its variadic parameter. In the program's own text; a library header's call is as it was
pp_args_fault(Ps, Args, RP, Ls, W) :- length(Ps, NP), ( Args == [[]] -> NA = 0 ; length(Args, NA) ), ( append(_, [va(_)], Ps) -> V = yes ; V = no ),
    (   RP == none, Ls == [] -> W = 'unterminated function-like macro invocation'
    ;   RP == none -> fail
    ;   V == no, NA > NP -> W = 'too many arguments provided to function-like macro invocation'
    ;   NA < NP, \+ ( NA =:= 0, NP =:= 1 ), \+ ( V == yes, ( NA + 1 =:= NP ; NA =:= 0, NP =:= 2 ) ) -> W = 'too few arguments provided to function-like macro invocation' ).
%% ... each at clang's line (1.6.204): too few at the call's `)', too many at the first token of the first argument past the last one, or
%% at the comma before it where it is empty, and an unterminated call at its name. AND A BRACED LIST'S COMMAS ARE THE MACRO'S (clang's
%% GenerateNewArgTokens): `F((struct s){1, 2})' of one parameter is too many with the note `parentheses are required around macro
%% argument containing braced initializer list', and the call goes on with each such argument in parentheses where they make the count
%% right; an argument that starts with the list is `cannot use initializer list at the beginning of a macro argument'
pp_args_refuse(N, L, Ps, Args, RSeps, RP, W, Fix) :- pp_says(F), nb_current('$pp_arg_macro', M0), nb_setval('$pp_arg_macro', N-L), pp_args_line(W, Ps, Args, RSeps, RP, L, WL), pp_brace_fix(W, Ps, Args, RSeps, L, Fix0),
    ( catch(pp_macro_place(N, NF, NL), _, fail) -> atomic_list_concat(['macro \'', N, '\' defined here'], NT), Nt0 = [t(NF, NL, NT)] ; Nt0 = [] ),
    (   Fix0 = fixed(_, _) -> Fix = Fix0, Nt1 = [t(F, L, 'parentheses are required around macro argument containing braced initializer list')]
    ;   Fix = left, ( Fix0 == init -> Nt1 = [t(F, L, 'cannot use initializer list at the beginning of a macro argument')] ; Nt1 = [] ) ),
    append(Nt0, Nt1, Nts), ( Nts == [] -> pp_warn(F, WL, [W], error) ; Nts = [t(NF1, NL1, NT1)] -> pp_warn_note(F, WL, [W], error, note(NF1, NL1, NT1)) ; pp_warn_note(F, WL, [W], error, notes(Nts)) ), nb_setval('$pp_arg_macro', M0).
pp_args_line('too few arguments provided to function-like macro invocation', _, _, _, RP, _, L) :- pp_tok_line(RP, L), !.
pp_args_line('too many arguments provided to function-like macro invocation', Ps, Args, RSeps, _, _, L) :- length(Ps, NP), nth0(NP, Args, A), ( A = [X|_] -> true ; NP > 0, reverse(RSeps, Ss), nth1(NP, Ss, X) ), pp_tok_line(X, L), !.
pp_args_line(_, _, _, _, _, L, L).
pp_tok_line(X, L) :- pp_unwrap(X, tok(_, _, L), _), integer(L).
%% ... the arguments with those that a brace runs over joined, each in parentheses; init where one of them starts with its brace
pp_brace_fix('too many arguments provided to function-like macro invocation', Ps, Args, RSeps, L, Fix) :- reverse(RSeps, Ss), pp_brace_join(Args, Ss, L, As, Ss1, Js), memberchk(j(_), Js), !,
    ( memberchk(j(brace), Js) -> Fix = init ; length(Ps, NP), length(As, NP) -> reverse(Ss1, RS), Fix = fixed(As, RS) ; Fix = none ).
pp_brace_fix(_, _, _, _, _, none).
pp_brace_join([], _, _, [], [], []).
pp_brace_join([A|As], Ss, L, [B|Bs], Ss2, Js) :- pp_brace_depth(A, 0, D),
    (   D =< 0 -> B = A, Js = Js1, pp_brace_sep(Ss, Ss1, Ss2, Ss3), pp_brace_join(As, Ss1, L, Bs, Ss3, Js1)
    ;   pp_brace_over(As, Ss, D, A, C, As1, Ss1), ( A = [X|_], pp_unwrap(X, tok(p, '{', _), _) -> K = brace ; K = other ), Js = [j(K)|Js1],
        append([tok(p, '(', L)|C], [tok(p, ')', L)], B), pp_brace_sep(Ss1, Ss4, Ss2, Ss3), pp_brace_join(As1, Ss4, L, Bs, Ss3, Js1) ).
pp_brace_sep([S|Ss], Ss, [S|T], T).
pp_brace_sep([], [], T, T).
pp_brace_over(As, Ss, 0, C, C, As, Ss) :- !.
pp_brace_over([A|As], [S|Ss], D, C0, C, As1, Ss1) :- pp_brace_depth(A, D, D1), append(C0, [S|A], C1), pp_brace_over(As, Ss, D1, C1, C, As1, Ss1).
pp_brace_depth([], D, D).
pp_brace_depth([X|Xs], D0, D) :- ( pp_unwrap(X, tok(p, '{', _), _) -> D1 is D0 + 1 ; pp_unwrap(X, tok(p, '}', _), _) -> D1 is D0 - 1 ; D1 = D0 ), pp_brace_depth(Xs, D1, D).
%% the program's own text in a run that says words: the file's, its own headers' in it, and -E's
pp_says(F) :- ( nb_getval('$pp_top', yes) -> pp_current_file(F) ; nb_current('$pp_spelled_out', yes), pp_current_file(F), catch(ccl_own_header(F), _, fail) ), F \== none, !.
pp_mark_of(['$sp'|HS], 1, HS) :- !.
pp_mark_of(HS, 0, HS).
%% ... and the name's spelling none of the expansion's (0.228): `#define caf\u00e9 1' gives `1', spelled `1'
pp_name_marks(HS, M0, HS1) :- pp_mark_of(HS, M0, HS0), ( memberchk('$ucn'(_), HS0) -> pp_no_ucn(HS0, HS1) ; HS1 = HS0 ).
pp_no_ucn([], []).
pp_no_ucn([X|Xs], Ys) :- ( X = '$ucn'(_) -> Ys = Ys1 ; Ys = [X|Ys1] ), pp_no_ucn(Xs, Ys1).
%% A FUNCTION-LIKE MACRO'S EXPANSION IS HIDDEN FROM WHAT ITS NAME AND ITS CLOSING `)' BOTH ARE (0.210; the hide sets of
%% Prosser's algorithm, as clang and gcc expand): `NIL(G_1)(arg)' expands G_1, out of NIL's expansion, and NIL again --
%% the name's hide set alone kept NIL hidden there, and `G_0(42)' gave `NIL(42)' where both give `42'
pp_rparen_meet(none, HS, HS) :- !.
pp_rparen_meet(RP, HS, HS1) :- pp_unwrap(RP, _, RHS0), pp_mark_of(RHS0, _, RHS), pp_hs_meet(HS, RHS, HS1).
pp_hs_meet(_, [], []) :- !.
pp_hs_meet([], _, []).
pp_hs_meet([N|Ns], RHS, Out) :- ( memberchk(N, RHS) -> Out = [N|Out1] ; Out = Out1 ), pp_hs_meet(Ns, RHS, Out1).
pp_builtin_obj('__LINE__', L, [tok(int, P, L)]) :- pp_presumed(L, P, _).
pp_builtin_obj('__FILE__', L, [tok(str, Cs, L)]) :- pp_presumed(L, _, F0), pp_file_shown(F0, F), ccl_atom_bytes(F, Cs).   % a string's value in bytes (0.211)
%% clang's `__FILE_NAME__' (1.6.21): the presumed file's last part after its last `/', as __builtin_FILE_NAME() answers;
%% libc++ 23's `_LIBCPP_ASSERT' writes it where libc++ 22's wrote `__FILE__', and a hardened `<vector>' lost its class
pp_builtin_obj('__FILE_NAME__', L, [tok(str, Cs, L)]) :- pp_presumed(L, _, F), atomic_list_concat(Ps, '/', F), last(Ps, B), ccl_atom_bytes(B, Cs).
pp_builtin_obj('__COUNTER__', L, [tok(int, C, L)]) :- nb_getval('$pp_counter', C), C1 is C + 1, nb_setval('$pp_counter', C1).
pp_builtin_obj('__INCLUDE_LEVEL__', L, [tok(int, D, L)]) :- nb_getval('$pp_stack', St), length(St, N), pp_own_outer(_, Off), D is max(0, N - 1) + Off.   % clang's (1.6.82): the depth of the #include, 0 in the file compiled
pp_builtin_obj('__BASE_FILE__', L, [tok(str, Cs, L)]) :- nb_getval('$pp_stack', St), ( pp_own_outer(B, Off), Off > 0, atom(B) -> true ; last(St, B) ), atom(B), ccl_atom_bytes(B, Cs).   % ... and the file compiled, as it was named
pp_builtin_obj('__DATE__', L, [tok(str, Cs, L)]) :- atom_codes('Jan  1 2026', Cs).
pp_builtin_obj('__TIME__', L, [tok(str, Cs, L)]) :- atom_codes('00:00:00', Cs).
%% THE PROGRAM'S OWN HEADER, READ IN A RUN OF ITS OWN (1.6.97; ccl_pp_own_parse/3 keeps o(Base, Depth) in `$pp_own_outer'): its
%% `__INCLUDE_LEVEL__' counts from its includer's depth and its `__BASE_FILE__' is the file compiled, as clang has them -- the run
%% counted from 0 and named the header, `0' and `./lv.h' where clang has `1' and `lv.c'
pp_own_outer(B, Off) :- nb_current('$pp_own_outer', o(B0, Off)), !, ( B0 == none -> ( nb_current('$ccl_src_file', B) -> true ; B = none ) ; B = B0 ).
pp_own_outer(none, 0).
pp_text_builtin(N) :- memberchk(N, ['__has_cpp_attribute', '__has_c_attribute', '__has_attribute', '__has_builtin', '__has_constexpr_builtin', '__has_feature', '__has_extension', '__has_declspec_attribute', '__has_warning', '__is_identifier']), pp_builtin_name(N).   % the questions clang answers in a text line too; `__has_include' is #if's alone
%% `#line N "file"' (C 6.10.4) and GNU's `# N "file"': the PRESUMED line and file from the next line on, per file --
%% what __LINE__ and __FILE__ answer (0.108); a diagnostic still names the physical place
%% ... A FILE THAT -include OR -imacros NAMES BY A RELATIVE PATH IS `./' AND THAT PATH (1.6.193; clang's), and a header that it finds beside
%% it by that directory: `-include sub/w.h' gives `./sub/w.h', where its absolute path, by which it is read, was the answer
pp_file_shown(F0, F) :- nb_current('$ccl_pre_display', PDs), PDs = [_|_], atom(F0), pp_file_shown_(PDs, F0, F), !.
pp_file_shown(F0, F) :- ccl_lang(cpp), dr_dep_libcxx(F0, F), !.   % libc++'s own header as clang++ finds it, through the directory of its binary (1.6.214): the assertion of libc++ 18 to 22 prints it
pp_file_shown(F, F).
pp_file_shown_(PDs, F0, F) :- memberchk(F0-F, PDs), !.
pp_file_shown_(PDs, F0, F) :- member(A-D, PDs), pp_dir_part(A, AD), atom_concat(AD, R, F0), \+ ( ccl_user_dirs(Us), member(U, Us), atom(U), atom_concat(U, '/', AD) ), !, pp_dir_part(D, DD), atom_concat(DD, R, F).
pp_dir_part(A, D) :- atomic_list_concat(Ps, '/', A), append(Ds, [_], Ps), append(Ds, [''], Ds1), atomic_list_concat(Ds1, '/', D).
pp_presumed(L, P, F) :- pp_current_file(F0), nb_getval('$pp_linemap', M), ( memberchk(F0-lm(D, F1), M) -> P is L + D, F = F1 ; P = L, F = F0 ).
%% AN EXPANSION'S TOKENS (0.209): at the invocation's line L, hidden from the name (HS), the first with the name's mark of
%% white space M0, each other with its own -- its line in a body (pp_lex_mbody/3) -- or the one an empty argument left before
%% it (spmark); the mark the hide set's head, '$sp'. ME is the mark that the token after the expansion takes: an expansion
%% of nothing passes the name's on, a last empty argument its own (clang and gcc: `a E+b' with E empty is "a +b")
pp_wrap([], M0, _, _, [], M0).
pp_wrap([spmark|Ts], M0, HS, L, W, ME) :- !, pp_wrap(Ts, M0, HS, L, W, ME).
pp_wrap([E|Ts], M0, HS, L, [X|Ws], ME) :- pp_body_el(E, K, V, _, HS, HS1), pp_mark(M0, tok(K, V, L), HS1, X), pp_wrap_(Ts, 0, HS, L, Ws, ME).
pp_wrap_([], P, _, _, [], P).
pp_wrap_([spmark|Ts], _, HS, L, Ws, ME) :- !, pp_wrap_(Ts, 1, HS, L, Ws, ME).
pp_wrap_([E|Ts], P, HS, L, [X|Ws], ME) :- pp_body_el(E, K, V, M, HS, HS1), M1 is M \/ P, pp_mark(M1, tok(K, V, L), HS1, X), pp_wrap_(Ts, 0, HS, L, Ws, ME).
pp_mark(1, T, HS, h(T, ['$sp'|HS])) :- !.
pp_mark(_, T, HS, h(T, HS)).
%% a substitution's element (0.210): a body's own token, tok(K, V, Mark), or an argument's, h(tok(K, V, Mark), HideSet),
%% whose hide set the expansion's joins
pp_body_el(tok(K, V, M), K, V, M, HS, HS).
pp_body_el(h(tok(K, V, M), AHS), K, V, M, HS, HS1) :- pp_hs_add(AHS, HS, HS1).
pp_hs_add([], HS, HS) :- !.
pp_hs_add([N|Ns], HS, HS1) :- ( memberchk(N, HS) -> HS1 = HS2 ; HS1 = [N|HS2] ), pp_hs_add(Ns, HS, HS2).   % a union, each name once: an argument through k macros would hold k(k+1)/2
%% ... pushed back for the rescan, the token after it marked where ME says so
pp_push(W, 1, Xs, Xs1) :- !, pp_mark_head(Xs, Xs2), append(W, Xs2, Xs1).
pp_push(W, _, Xs, Xs1) :- append(W, Xs, Xs1).
pp_mark_head([X|Xs], [h(T, ['$sp'|HS])|Xs]) :- pp_unwrap(X, T, HS), HS \= ['$sp'|_], !.
pp_mark_head(Xs, Xs).
pp_reline(tok(K, V, _), L, tok(K, V, L)).
%% `(' next -- on this line, or on the next text line that holds a token (1.6.204: a blank line, or a comment's, between the name
%% and its `(' left the name no call, `use of undeclared identifier'); a directive between them ends the look, as clang's
%% isNextPPTokenLParen does
pp_paren_next([X|Xs], Ls, [X|Xs], Ls) :- pp_unwrap(X, tok(p, '(', _), _), !.
pp_paren_next([], Ls, Xs, Ls1) :- pp_pull(Ls, Xs0, Ls0), ( Xs0 == [] -> pp_paren_next([], Ls0, Xs, Ls1) ; Xs0 = [X|_], pp_unwrap(X, tok(p, '(', _), _), Xs = Xs0, Ls1 = Ls0 ).
pp_pull([line(N, A)|Ls], Toks, Ls) :- \+ pp_directive_line(A, _), pp_lex_line(N, A, Toks).
%% the arguments: balanced, split at the commas of depth one; an argument keeps its wrappers, and the commas are kept
%% apart, the last first (RSeps), for the variadic argument they join as they stood (0.209); RP the closing `)', whose
%% hide set the expansion's meets (pp_rparen_meet/3; 0.210), none where a directive or the file's end closes them
pp_collect_args(Mc, [_|Xs], Ls, Args, RSeps, RP, Rest, Ls1) :- ( nb_current('$pp_arg_macro', M0) -> true ; M0 = none ), nb_setval('$pp_arg_macro', Mc), pp_args(Xs, Ls, 1, [], [], [], Args, RSeps, RP, Rest, Ls1), nb_setval('$pp_arg_macro', M0).
pp_args([], Ls, D, Cur, Acc, SAcc, Args, RSeps, RP, Rest, Ls1) :- pp_pull_arg(Ls, Toks, Ls0), !, pp_args(Toks, Ls0, D, Cur, Acc, SAcc, Args, RSeps, RP, Rest, Ls1).
pp_args([], Ls, _, Cur, Acc, SAcc, Args, SAcc, none, [], Ls) :- !, reverse(Cur, A), reverse([A|Acc], Args).          % the file's end, or a `#cocolog' block: the arguments close here
pp_args([X|Xs], Ls, D, Cur, Acc, SAcc, Args, RSeps, RP, Rest, Ls1) :-
    pp_unwrap(X, T, _),
    (   T = tok(p, '(', _) -> D1 is D + 1, pp_args(Xs, Ls, D1, [X|Cur], Acc, SAcc, Args, RSeps, RP, Rest, Ls1)
    ;   T = tok(p, ')', _), D =:= 1 -> reverse(Cur, A), reverse([A|Acc], Args), RSeps = SAcc, RP = X, Rest = Xs, Ls1 = Ls
    ;   T = tok(p, ')', _) -> D1 is D - 1, pp_args(Xs, Ls, D1, [X|Cur], Acc, SAcc, Args, RSeps, RP, Rest, Ls1)
    ;   T = tok(p, ',', _), D =:= 1 -> reverse(Cur, A), pp_args(Xs, Ls, D, [], [A|Acc], [X|SAcc], Args, RSeps, RP, Rest, Ls1)
    ;   pp_args(Xs, Ls, D, [X|Cur], Acc, SAcc, Args, RSeps, RP, Rest, Ls1) ).
%% A DIRECTIVE INSIDE A MACRO'S ARGUMENTS (1.6.204; C17 6.10.3/11 leaves it undefined, and clang and gcc take it): the lines
%% of `F(', `#ifdef Q', ` 1', `#else', ` 2', `#endif', ` , 3)' closed the call at the #ifdef, `too few arguments' or a name
%% undeclared, where clang runs each directive and goes on with the arguments. The directives of clang's
%% Preprocessor::HandleDirective that it takes not there -- #include and its kin, #embed and #pragma -- are its error, with the
%% note at the macro's name, and their line goes
pp_pull_arg([line(N, A)|Ls], Toks, Ls1) :- pp_directive_line(A, Body), !, pp_ws(Body, B1), pp_word(B1, W, _), atom_codes(D, W), D \== cocolog,
    ( memberchk(D, [include, import, include_next, embed, pragma]) -> pp_arg_refuse(D, N), Ls1 = Ls ; pp_directive(Body, N, Ls, Ls1, _, []) ), Toks = [].
pp_pull_arg(Ls, Toks, Ls1) :- pp_pull(Ls, Toks, Ls1).
pp_arg_refuse(D, L) :- ( pp_says(F) -> W = ['embedding a #', D, ' directive within macro arguments is not supported'], nb_current('$pp_arg_macro', Mc),
    ( Mc = M-ML -> atomic_list_concat(['expansion of macro \'', M, '\' requested here'], NT), pp_warn_note(F, L, W, error, note(F, ML, NT)) ; pp_warn(F, L, W, error) ) ; true ).
%% as many arguments as parameters: `f()' for no parameter is none; the rest to the variadic one, joined by their commas
pp_fit_args([], [[]], _, []) :- !.
pp_fit_args(Ps, Args, RSeps, Args1) :-
    length(Ps, NP),
    (   append(_, [va(_)], Ps) -> NF is NP - 1, pp_split_at(NF, Args, Fixed, Va), reverse(RSeps, Seps), pp_va_seps(NF, Seps, VaSeps), pp_join_commas(Va, VaSeps, VaArg), append(Fixed, [VaArg], Args1)
    ;   Args1 = Args ).
pp_split_at(0, As, [], As) :- !.
pp_split_at(N, [A|As], [A|Fs], Va) :- !, N1 is N - 1, pp_split_at(N1, As, Fs, Va).
pp_split_at(N, [], Fs, []) :- N1 is N - 1, ( N1 >= 0 -> pp_split_at(N1, [], Fs0, _), Fs = [[]|Fs0] ; Fs = [] ).
pp_va_seps(0, Ss, Ss) :- !.
pp_va_seps(N, [_|Ss], Vs) :- !, N1 is N - 1, pp_va_seps(N1, Ss, Vs).
pp_va_seps(_, [], []).
pp_join_commas([], _, []).
pp_join_commas([A], _, A) :- !.
pp_join_commas([A|As], Ss, J) :- ( Ss = [S|Ss1] -> true ; S = tok(p, ',', 0), Ss1 = [] ), pp_join_commas(As, Ss1, J1), append(A, [S|J1], J).
%% substitution: a parameter by its argument -- expanded, unless `#' stringizes
%% it or `##' pastes it -- then the pastes
pp_subst(Body, Ps, Args, Out) :- pp_subst_(Body, Ps, Args, S0), pp_paste(S0, Out).
pp_subst_([], _, _, []).
pp_subst_([tok(p, '#', L), tok(K, P, _)|Bs], Ps, Args, [T|Out]) :- ( K == id ; K == kw ), pp_param(P, Ps, Args, Arg), !, pp_stringize(Arg, L, T), pp_subst_(Bs, Ps, Args, Out).
%% C++20's and C23's `#__VA_OPT__(tokens)' (0.209): the group substituted and pasted, stringized; "" where the variadic
%% argument has no token (clang and gcc)
pp_subst_([tok(p, '#', L), tok(id, '__VA_OPT__', _), tok(p, '(', _)|Bs], Ps, Args, [T|Out]) :- memberchk(va(VP), Ps), pp_va_group(Bs, 1, [], G, Rest), !,
    (   pp_param(VP, Ps, Args, Arg), pp_va_present(Arg) -> pp_subst_(G, Ps, Args, G1), pp_paste(G1, G2), pp_wrap(G2, 0, [], 0, W, _), pp_stringize(W, L, T)
    ;   pp_stringize([], L, T) ),
    nb_setval('$pp_paste', no), pp_subst_(Rest, Ps, Args, Out).
%% C23's and C++20's `__VA_OPT__(tokens)': the group substituted where the variadic argument has tokens, a
%% placemarker where it has none ([cpp.subst]) -- `#define LOG(f, ...) printf(f __VA_OPT__(,) __VA_ARGS__)'; the
%% group's first token takes the mark of white space before `__VA_OPT__', and an empty group passes it on (0.209, clang's);
%% the variadic argument's tokens are those of its expansion (0.210: `F(EMP)' with EMP empty is `f(0)', the standards'
%% example, where the argument as written gave `f(0 , )')
pp_subst_([tok(id, '__VA_OPT__', VL), tok(p, '(', _)|Bs], Ps, Args, Out) :- memberchk(va(VP), Ps), pp_va_group(Bs, 1, [], G, Rest), !,
    ( pp_last_was_paste -> PB = yes ; PB = no ),
    (   pp_param(VP, Ps, Args, Arg), pp_va_present(Arg) -> pp_subst_(G, Ps, Args, GOut0), pp_mark_first(GOut0, VL, GOut), ( GOut == [] -> pp_none_mark(VL, PB, Rest, E), Out = [E|Out1] ; append(GOut, Out1, Out) )
    ;   pp_none_mark(VL, PB, Rest, E), Out = [E|Out1] ),
    nb_setval('$pp_paste', no), pp_subst_(Rest, Ps, Args, Out1).
%% GNU'S `, ## __VA_ARGS__' (1.6.286; clang's TokenLexer::ExpandFunctionArguments): the comma goes where the call writes no variadic argument, and stays where it is written and empty, `O(1, )' of
%% `O(x, ...)'; an argument that is there keeps its own white space, since nothing is pasted. The comma went in both, and `#' of the result was `1,2' for clang's `1, 2'
pp_subst_([tok(p, ',', CL), tok(p, '##', _), tok(K, P, _)|Bs], Ps, Args, Out) :- ( K == id ; K == kw ), memberchk(va(P), Ps), \+ Bs = [tok(p, '##', _)|_], pp_param(P, Ps, Args, Arg), !,
    ( Arg == [] -> ( pp_comma_goes(Ps) -> Out = Out1 ; Out = [tok(p, ',', CL)|Out1] ) ; pp_reline_marks_(Arg, Ins), append([tok(p, ',', CL)|Ins], Out1, Out) ),
    nb_setval('$pp_paste', no), pp_subst_(Bs, Ps, Args, Out1).
%% a parameter: its argument's tokens, the first with the parameter's mark of white space and each other with its own;
%% an empty one expanded leaves its mark for the next token, spmark (0.209: `G(a,)' over `S(x y+)' is "a +")
pp_subst_([tok(K, P, L)|Bs], Ps, Args, Out) :- ( K == id ; K == kw ), pp_param(P, Ps, Args, Arg), !,
    (   ( Bs = [tok(p, '##', _)|_] ; pp_last_was_paste ) -> pp_reline_marks(Arg, L, Ins),
        ( Ins == [], memberchk(va(P), Ps) -> Out = [vamarker|Out1] ; Ins == [] -> Out = [placemarker|Out1] ; append(Ins, Out1, Out) )
    ;   pp_expand_marked(Arg, Exp0), pp_arg_unhide(Arg, Exp0, Exp), pp_reline_marks(Exp, L, Ins), ( Ins == [], L == 1 -> Out = [spmark|Out1] ; append(Ins, Out1, Out) ) ),
    nb_setval('$pp_paste', no), pp_subst_(Bs, Ps, Args, Out1).
pp_subst_([tok(p, '##', L)|Bs], Ps, Args, [tok(p, '##', L)|Out]) :- !, nb_setval('$pp_paste', yes), pp_subst_(Bs, Ps, Args, Out).
pp_subst_([T|Bs], Ps, Args, [T|Out]) :- nb_setval('$pp_paste', no), pp_subst_(Bs, Ps, Args, Out).
pp_mark_first([tok(K, V, _)|Ts], 1, [tok(K, V, 1)|Ts]) :- !.
pp_mark_first([h(tok(K, V, _), AHS)|Ts], 1, [h(tok(K, V, 1), AHS)|Ts]) :- !.
pp_mark_first(Ts, _, Ts).
pp_none_mark(1, no, Rest, spmark) :- \+ Rest = [tok(p, '##', _)|_], !.
pp_none_mark(_, _, _, placemarker).
pp_va_present(Arg) :- pp_strip(Arg, Raw), Raw \== [], ( member(tok(K, _, _), Raw), ( K == id ; K == kw ) -> pp_expand_all(Arg, E), E \== [] ; true ).
pp_va_group([tok(p, ')', _)|Ts], 1, Acc, G, Ts) :- !, reverse(Acc, G).
pp_va_group([tok(p, ')', L)|Ts], D, Acc, G, Rest) :- !, D1 is D - 1, pp_va_group(Ts, D1, [tok(p, ')', L)|Acc], G, Rest).
pp_va_group([tok(p, '(', L)|Ts], D, Acc, G, Rest) :- !, D1 is D + 1, pp_va_group(Ts, D1, [tok(p, '(', L)|Acc], G, Rest).
pp_va_group([T|Ts], D, Acc, G, Rest) :- pp_va_group(Ts, D, [T|Acc], G, Rest).
pp_last_was_paste :- nb_getval('$pp_paste', yes).
pp_param(P, Ps, Args, Arg) :- Ps \== obj, pp_param_index(Ps, P, 0, I), nth0(I, Args, Arg).
pp_param_index([va(P)|_], P, I, I) :- !.
pp_param_index([P|_], P, I, I) :- !.
pp_param_index([_|Ps], P, I0, I) :- I1 is I0 + 1, pp_param_index(Ps, P, I1, I).
%% WHAT AN ARGUMENT'S OWN EXPANSION HID IS HIDDEN NO MORE ONCE IT IS DONE (1.6.286; C17 6.10.3.4/2, clang's and gcc's macros of one context): a name that its own expansion left
%% unexpanded stays so, and any other name of the result expands again where it stands -- `#define G(a) [a] G2 P (a)', `#define G2() G', `ID(G(1))' is `[1] [1] G2 () (1)' and was
%% `[1] G (1)', the recursion of many a program's macros. The names that the call's own place hides stay hidden; the others are kept for the notes alone, '$was'(Name)
pp_arg_unhide(Arg, E0, E) :- ( E0 == Arg -> E = E0 ; findall(H, ( member(h(_, HS), Arg), member(H, HS), atom(H) ), Cx0), sort(Cx0, Cx), pp_unhide_(E0, Cx, E) ).
pp_unhide_([], _, []).
pp_unhide_([X|Xs], Cx, [Y|Ys]) :- ( X = h(T, HS) -> T = tok(_, N, _), pp_unhide_hs(HS, N, Cx, HS1), Y = h(T, HS1) ; Y = X ), pp_unhide_(Xs, Cx, Ys).
pp_unhide_hs([], _, _, []).
pp_unhide_hs([H|Hs], N, Cx, [K|Ks]) :- ( atom(H), H \== '$sp', H \== N, \+ memberchk(H, Cx) -> K = '$was'(H) ; K = H ), pp_unhide_hs(Hs, N, Cx, Ks).
%% ... a hide set's names for a note, those with it
pp_hs_names(HS0, HS) :- findall(N, ( member(H, HS0), ( H = '$was'(N) -> true ; N = H ) ), HS).
pp_reline_all([], _, []).
pp_reline_all([T|Ts], L, [T1|Ts1]) :- pp_reline(T, L, T1), pp_reline_all(Ts, L, Ts1).
%% AN ARGUMENT'S TOKENS IN A BODY'S FORM, h(tok(K, V, Mark), HideSet) (0.209, 0.210): the mark in the line, as a body's
%% own token has it (pp_lex_mbody/3), the first the parameter's M; the hide set the token's own, which the expansion's
%% joins (pp_wrap/6), so a name that its own expansion left unexpanded stays so (C17 6.10.3.4/2: `id(obj)' over `#define
%% obj obj+1' was `obj+1+1'); and a `##' that an argument brings is no operator to pp_paste/2 (C17 6.10.3.3/3: `# ## #'
%% through two arguments)
pp_reline_marks([], _, []).
pp_reline_marks([X|Xs], M, [h(tok(K, V, M), AHS)|Ts]) :- pp_unwrap(X, tok(K, V, _), HS), pp_mark_of(HS, _, AHS), pp_reline_marks_(Xs, Ts).
pp_reline_marks_([], []).
pp_reline_marks_([X|Xs], [h(tok(K, V, B), AHS)|Ts]) :- pp_unwrap(X, tok(K, V, _), HS), pp_mark_of(HS, B, AHS), pp_reline_marks_(Xs, Ts).
%% a token list of its own, expanded whole (an argument, an #if line); for a substitution, its marks kept (0.209)
pp_expand_all(Toks, Out) :- pp_toks(top, Toks, [], _, Out0, []), pp_strip(Out0, Out).
pp_expand_marked(Toks, Out) :- pp_toks(marks, Toks, [], _, Out, []).
%% `##': the two sides spelled together and read as one token (or as they come)
pp_paste([], []).
pp_paste([tok(p, ',', _), tok(p, '##', _), vamarker|Ts], Out) :- !, pp_paste(Ts, Out).     % GNU's `, ## __VA_ARGS__' with none: the comma goes
pp_paste([A, tok(p, '##', _), B|Ts], Out) :- !, pp_paste_two(A, B, AB), append(AB, Ts, Ts1), pp_paste(Ts1, Out).
pp_paste([placemarker|Ts], Out) :- !, pp_paste(Ts, Out).
pp_paste([vamarker|Ts], Out) :- !, pp_paste(Ts, Out).
pp_paste([T|Ts], [T|Out]) :- pp_paste(Ts, Out).
pp_paste_two(placemarker, B, [B]) :- !.
pp_paste_two(A, placemarker, [A]) :- !.
pp_paste_two(vamarker, B, [B]) :- !.
pp_paste_two(A, vamarker, [A]) :- !.
pp_paste_two(A, B, Toks) :- pp_scratch(1), pp_body_el(A, KA, VA, MA, [], HA), pp_body_el(B, KB, VB, _, [], HB), pp_spell(tok(KA, VA, 0), Ca), pp_spell(tok(KB, VB, 0), Cb), append(Ca, Cb, C), pp_lex_body(C, T0),
    ( T0 = [_|Tr] -> ( Tr == [] -> true ; pp_bad_paste(C) ), pp_reline_all(T0, MA, T1), pp_hs_meet(HA, HB, H), pp_glued(H, T1, Toks) ; pp_bad_paste(C), Toks = [A, B] ).
%% A `##' WHOSE TWO TOKENS MAKE NONE IS CLANG'S ERROR (1.6.196; C17 6.10.3.3/3, undefined; clang's TokenLexer::pasteTokens): `P(+, -)'
%% over `#define P(a, b) a ## b' is `pasting formed '+-', an invalid preprocessing token' at the call, with the macro's note, and
%% the two stay two, as before. A function-like macro's, in the program's own text; an object-like one's is pasted where it is defined
pp_bad_paste([0',|_]) :- !.   % GNU's `, ## __VA_ARGS__', whose comma pastes nothing
pp_bad_paste(C) :- ( nb_current('$pp_top', yes) -> atom_codes(A, C), ( nb_current('$pp_bad_paste', As) -> true ; As = [] ), nb_setval('$pp_bad_paste', [A|As]) ; true ).
pp_bad_pastes(N, L) :- nb_getval('$pp_bad_paste', As0), nb_setval('$pp_bad_paste', []), reverse(As0, As), ( pp_says(F), catch(pp_macro_place(N, NF, NL), _, fail), atomic_list_concat(['expanded from macro \'', N, '\''], NT) -> forall(member(A, As), pp_warn_note(F, L, ['pasting formed \'', A, '\', an invalid preprocessing token'], error, note(NF, NL, NT))) ; true ).
%% ... the pasted token hidden from what both sides are hidden from (Prosser's glue; 0.210)
pp_glued([], Ts, Ts) :- !.
pp_glued(H, [T|Ts], [h(T, H)|Ws]) :- pp_glued(H, Ts, Ws).
pp_glued(_, [], []).
%% `#x': the argument spelled, a space where white space stood between two of its tokens, none before the first or after
%% the last (C17 6.10.3.2/2; 0.209: it was a space between every two). A STRING LITERAL SPELLED AS WRITTEN (0.228),
%% tok(lit, Spelling, L), as the source's literals are (0.211): its spelling the argument's, a literal's quotes and `\'
%% escaped and the rest as written ([cpp.stringize]/2), a name written with a universal character name as written
%% (ccl_ucn_mark/4); its value the reader's read of that spelling (pp_norm/2), so a `\' of no literal begins an escape
%% of the string made -- the standard's `str(: @\n)' is ": @" and a new-line (0.210) -- and `S(caf\u00e9)' is
%% "caf\u00e9", whose value is the string café, as clang has both; -E writes the spelling. It was the string's value, spelled
%% from its characters, and -E wrote `"caf\303\251"'
pp_stringize(Arg, L, tok(lit, A, L)) :- pp_scratch(1), pp_spell_esc(Arg, E0), ( last(E0, 0'\\), pp_odd_end(E0, E) -> Odd = odd ; E = E0, Odd = no ),
    append([34|E], [34], Q), atom_codes(A, Q), ( memberchk(0'\\, E0), nb_getval('$pp_top', yes) -> ( nb_current('$pp_strs', Ms) -> true ; Ms = [] ), nb_getval('$pp_scratch', K), nb_setval('$pp_strs', [A-s(K, Odd)|Ms]) ; true ).
%% ... after the macro whose `#' it is, before those whose argument the use is
pp_str_place(HS0, Ns0, S, Ns) :- pp_hs_names(HS0, HS), member(N, HS), atom(N), \+ sub_atom(N, 0, 1, _, '$'), !, atomic_list_concat(['expanded from macro \'', N, '\''], W), ( append(A, [t(F, L, W)|B], Ns0) -> append(A, [t(F, L, W), S|B], Ns) ; append(Ns0, [S], Ns) ).
pp_str_place(_, Ns0, S, Ns) :- append(Ns0, [S], Ns).
%% ... an odd count of `\' at the end: the last would take the quote (1.6.220; [cpp.stringize]/2, clang's StringifyArgument, `invalid string literal, ignoring final '\''')
pp_odd_end(E0, E) :- append(E, [_], E0), reverse(E0, R), pp_bs_run(R, 0, N), 1 is N mod 2.
pp_bs_run([0'\\|R], N0, N) :- !, N1 is N0 + 1, pp_bs_run(R, N1, N).
pp_bs_run(_, N, N).
%% THE ESCAPES OF A TEXT THAT `#' MADE (1.6.220; C17 6.10.3.2, 6.4.4.4/9): `S(\x)' over `#define S(x) #x' is the literal "\x", whose escape has no digit, and was built with no
%% word. Each word of the literal is said at the use, with the macros that it came through and the line of clang's scratch space that holds it, once
pp_str_said(A, HS, L) :- nb_getval('$pp_strs', Ms), member(A0-s(K, Odd), Ms), A0 == A, !, findall(X, ( member(X, Ms), X \== A-s(K, Odd) ), Ms1), nb_setval('$pp_strs', Ms1), ( Odd == odd -> pp_warn_top(L, ['invalid string literal, ignoring final \'\\\''], '') ; true ),
    ( catch(pp_lit_words(A, Ws), _, fail), Ws \== [] -> pp_macro_chain(HS, Ns0), ( integer(K) -> K1 is K + 1, pp_str_place(HS, Ns0, t('<scratch space>', K1, 'expanded from here'), Ns) ; Ns = Ns0 ), pp_current_file(F),
        forall(member(lw(M, Fl, _), Ws), pp_warn_note(F, L, [M], Fl, notes(Ns))) ; true ).
pp_spell_esc([], []).
pp_spell_esc([X|Xs], Cs) :- pp_unwrap(X, T, HS), pp_spell_as(T, HS, C0), ( pp_lit_kind(T) -> pp_escape(C0, 34, spell, C1) ; C1 = C0 ), pp_spell_esc(Xs, C2),
    ( Xs = [X1|_], pp_unwrap(X1, _, ['$sp'|_]) -> append(C1, [0' |C2], Cs) ; append(C1, C2, Cs) ).
%% a token's spelling: a name's as written where a universal character name wrote it, else its own
pp_spell_as(_, HS, Cs) :- memberchk('$ucn'(A), HS), !, atom_codes(A, Cs).
pp_spell_as(T, _, Cs) :- pp_spell(T, Cs).
pp_lit_kind(tok(K, _, _)) :- ( K == lit ; K == str ; K == chr ; pp_str_prefix(K, _) ; pp_chr_prefix(K, _) ), !.
pp_spell_marked([], []).
pp_spell_marked([X|Xs], Cs) :- pp_unwrap(X, T, _), pp_spell(T, C1), pp_spell_marked_(Xs, C2), append(C1, C2, Cs).
pp_spell_marked_([], []).
pp_spell_marked_([X|Xs], Cs) :- pp_unwrap(X, T, HS), pp_spell(T, C1), pp_spell_marked_(Xs, C2), ( HS = ['$sp'|_] -> Cs = [0' |Cs1] ; Cs = Cs1 ), append(C1, C2, Cs1).
pp_spell_all([], []).
pp_spell_all([T], Cs) :- !, pp_spell(T, Cs).
pp_spell_all([T|Ts], Cs) :- pp_spell(T, C1), pp_spell_all(Ts, C2), append(C1, [0' |C2], Cs).
pp_spell(tok(id, N, _), Cs) :- !, atom_codes(N, Cs).
pp_spell(tok(kw, N, _), Cs) :- !, atom_codes(N, Cs).
pp_spell(tok(num, Cs, _), Cs) :- !.
pp_spell(tok(int, N, _), Cs) :- !, pp_int_codes(N, Cs).
pp_spell(tok(float, N, _), Cs) :- !, pp_float_codes(N, Cs).
pp_spell(tok(floatf, N, _), Cs) :- !, pp_float_codes(N, Cs0), append(Cs0, [0'f], Cs).     % `1.5f' and `1.5L' spelled with their suffixes (0.108)
pp_spell(tok(floatl, A, _), Cs) :- !, atom_codes(A, Cs0), append(Cs0, [0'L], Cs).
pp_spell(tok(floatq, A, _), Cs) :- !, atom_codes(A, Cs0), append(Cs0, [0'Q], Cs).          % a __float128 literal: its text (1.6.96)          % a long double literal: its text (0.154)
pp_spell(tok(floatudl, fs(A, S), _), Cs) :- !, atom_codes(A, C1), atom_codes(S, C2), append(C1, C2, Cs).   % a user-defined floating literal: its text and its suffix, no space between (0.160)
pp_spell(tok(K, A, _), Cs) :- pp_dec_suffix(K, Sfx), !, atom_codes(A, Cs0), append(Cs0, Sfx, Cs).   % a decimal literal: its text and its suffix (0.129)
pp_spell(tok(imag, N, _), Cs) :- !, number_codes(N, Cs0), append(Cs0, [0'i], Cs).
pp_spell(tok(imagf, N, _), Cs) :- !, number_codes(N, Cs0), append(Cs0, [0'i, 0'f], Cs).
pp_spell(tok(imagl, A, _), Cs) :- !, atom_codes(A, Cs0), append(Cs0, [0'i, 0'l], Cs).
pp_spell(tok(K, N, _), Cs) :- pp_imag_suffix(K, Sfx), !, pp_int_codes(N, Cs0), append(Cs0, Sfx, Cs).   % `3i', `2ui', `3li', `4uli' (0.104)
pp_spell(tok(str, S, _), Cs) :- !, pp_escape(S, 34, raw, E), append([34|E], [34], Cs).
pp_spell(tok(chr, C, _), Cs) :- !, pp_escape([C], 39, raw, E), append([39|E], [39], Cs).
pp_spell(tok(K, S, _), Cs) :- pp_str_prefix(K, P), !, pp_lit_x(K, X), pp_escape(S, 34, X, E), append(P, [34|E], Cs0), append(Cs0, [34], Cs).   % L"...", u"...", U"..." (0.93: the prefixed literals)
pp_spell(tok(K, C, _), Cs) :- pp_chr_prefix(K, P), !, pp_lit_x(K, X), pp_escape([C], 39, X, E), append(P, [39|E], Cs0), append(Cs0, [39], Cs).
pp_spell(tok(p, P, _), Cs) :- !, atom_codes(P, Cs).
pp_spell(tok(other, C, _), Cs) :- !, ( integer(C) -> Cs = [C] ; atom_codes(C, Cs) ).   % a character that begins no token (0.210), or a literal that no quote ends, its text (1.6.196)
pp_spell(tok(_, V, _), Cs) :- ( atom(V) -> atom_codes(V, Cs) ; number(V) -> number_codes(V, Cs) ; Cs = [] ).
pp_spell(_, []).
pp_dec_suffix(dec32, [0'd, 0'f]).  pp_dec_suffix(dec64, [0'd, 0'd]).  pp_dec_suffix(dec128, [0'd, 0'l]).
pp_imag_suffix(imagi, [0'i]).   pp_imag_suffix(imagui, [0'u, 0'i]).   pp_imag_suffix(imagli, [0'l, 0'i]).   pp_imag_suffix(imaguli, [0'u, 0'l, 0'i]).
pp_imag_suffix(imaglli, [0'l, 0'l, 0'i]).   pp_imag_suffix(imagulli, [0'u, 0'l, 0'l, 0'i]).   % (0.179)
pp_str_prefix(wstr, [0'L]).    pp_str_prefix(u16str, [0'u]).    pp_str_prefix(u32str, [0'U]).    pp_str_prefix(u8str, [0'u, 0'8]).   % u8 (0.196)
pp_chr_prefix(wchr, [0'L]).    pp_chr_prefix(u16chr, [0'u]).    pp_chr_prefix(u32chr, [0'U]).    pp_chr_prefix(u8chr, [0'u, 0'8]).
pp_lit_x(K, wide) :- memberchk(K, [wstr, u16str, u32str, wchr, u16chr, u32chr]), !.
pp_lit_x(_, raw).
%% A LITERAL'S CHARACTERS SPELLED (0.209), one way for `#x', `##', a directive's text and -E's: the quote Q and `\'
%% escaped, a control character by its name or three octal digits, and past ASCII (X) raw for a token's own text -- a
%% narrow literal's bytes as they are, a wide one's code point (wide) in UTF-8 -- or esc for -E's file, three octal digits
%% below 256 and \u{...} above. An escape `\x41' is spelled `A', its value. `#x' escaped a second time the text this
%% escapes (`S("x y")' printed \"x y\"), and pp_spell/2 left a tab, a character constant and a control character raw
pp_escape([], _, _, []).
pp_escape([C|Cs], Q, X, Es) :- pp_escape_utf8(C, X, Cs, U, Cs1), !, Es = [U|Es1], pp_escape(Cs1, Q, X, Es1).
pp_escape([C|Cs], Q, X, Es) :- pp_escape_c(C, Q, X, Cs, Es, Es1), pp_escape(Cs, Q, X, Es1).
%% a narrow literal's bytes are spelled in characters (0.211): a UTF-8 sequence its character, a byte of none three octal
%% digits below (pp_escape_c/6), so `#x' and `##' read the spelling as the characters they are
pp_escape_utf8(C, raw, Cs, U, Cs1) :- C >= 0xC2, C =< 0xF4, ( C < 0xE0 -> N = 1, U0 is C /\ 0x1F ; C < 0xF0 -> N = 2, U0 is C /\ 0x0F ; N = 3, U0 is C /\ 0x07 ), pp_utf8_tail(N, Cs, U0, U, Cs1), U >= 0x80.
pp_utf8_tail(0, Cs, U, U, Cs) :- !.
pp_utf8_tail(N, [B|Cs], U0, U, Cs1) :- B >= 0x80, B =< 0xBF, U1 is (U0 << 6) \/ (B /\ 0x3F), N1 is N - 1, pp_utf8_tail(N1, Cs, U1, U, Cs1).
pp_escape_c(Q, Q, _, _, [92, Q|R], R) :- !.
pp_escape_c(92, _, _, _, [92, 92|R], R) :- !.
pp_escape_c(C, _, spell, _, [C|R], R) :- !.   % ... `#x' of a literal (spell, 0.228): its quotes and `\' escaped, the rest as written ([cpp.stringize]/2)
pp_escape_c(C, _, _, _, [92, N|R], R) :- pp_named_escape(C, N), !.
pp_escape_c(0, _, _, Cs, [92, 0'0|R], R) :- \+ ( Cs = [D|_], D >= 0'0, D =< 0'7 ), !.
pp_escape_c(C, _, X, _, [92, O1, O2, O3|R], R) :- ( C < 32 ; C =:= 127 ; X \== wide, C >= 128, C < 256 ), !, O1 is 0'0 + C // 64, O2 is 0'0 + (C // 8) mod 8, O3 is 0'0 + C mod 8.   % \NNN: three octal digits, which no digit after can extend
pp_escape_c(C, _, esc, _, Out, R) :- C >= 256, !, atom_codes('\\u{', H), ccl_pp_hexn(C, Hs), append(H, Hs, O1), append(O1, [125|R], Out).                     % a code point: \u{...}
pp_escape_c(C, _, _, _, [C|R], R).
pp_named_escape(10, 0'n).   pp_named_escape(9, 0't).   pp_named_escape(13, 0'r).   pp_named_escape(7, 0'a).
pp_named_escape(8, 0'b).   pp_named_escape(12, 0'f).   pp_named_escape(11, 0'v).
%% the output: bare tokens, a number from a macro body read as the reader has it
pp_finish(Out, Tokens) :- nb_setval('$pp_fin_n', 0), nb_setval('$pp_fin_cur', none), ccl_log_open('$pp_fsegs'), pp_finish_(Out, Tokens, []).
pp_finish_([], T, T).
pp_finish_([pp_out(K)|Xs], T0, T) :- !, nb_getval(K, Sub), nb_setval(K, none), pp_fseg_enter(K, P0), pp_finish_(Sub, T0, T1), pp_fseg_at(P0), pp_finish_(Xs, T1, T).   % a file's output, spliced (its global freed of it)
pp_finish_([X|Xs], Out, Tail) :- pp_unwrap(X, T0, _), pp_norm_toks(T0, Ts), append(Ts, Mid, Out), length(Ts, Len), nb_getval('$pp_fin_n', N0), N1 is N0 + Len, nb_setval('$pp_fin_n', N1), pp_finish_(Xs, Mid, Tail).
%% THE FILE OF EACH STRETCH OF A RUN'S TOKENS (1.6.189): '$pp_fsegs', Index-Path, the newest first -- the index of the first token
%% from which the tokens are Path's, a file's own stretch after each header that it includes too -- for the place of a read's
%% stop in a flattened read (ccl_pp_parse/4, ccl_flat_stop_note/3)
pp_fseg_enter(K, P0) :- nb_getval('$pp_fin_cur', P0), atom_concat('$pp_of:', K, KF), ( nb_current(KF, P) -> nb_setval(KF, none), pp_fseg_at(P) ; true ).
pp_fseg_at(P) :- nb_setval('$pp_fin_cur', P), nb_getval('$pp_fin_n', N), ccl_log_add('$pp_fsegs', N-P).   % a log (1.6.196): the list was copied whole at each stretch, 3,858 of them in <vector>, a twentieth of its cold read
%% A USER-DEFINED LITERAL is a pp-number with its suffix in it, `5_km' or `1500ms' (0.117): the lexer cuts it in two, the number
%% and the suffix's identifier, which the reader reads as one literal (ccl_udl). It was `tok(int, 0)' -- the lexer's answer was not
%% ONE token -- and every user-defined literal read as zero.
%% -E WRITES A LITERAL, A NUMBER, A DIGRAPH AND AN ALTERNATIVE TOKEN AS WRITTEN (0.228; dr_preprocess/2 sets
%% '$pp_spelled_out'), as clang's -E does: `"\x41"' stays `"\x41"', `0x1F' `0x1F', `<:' `<:' and `and' `and', where -E
%% wrote the reader's token, `"A"', `31', `[' and `&&'. Only the output keeps them: a directive's condition reads the
%% reader's tokens (pp_normalize/2)
pp_norm_toks(tok(K, A, L), [tok(K, A, L)]) :- memberchk(K, [lit, num, dg, alt]), nb_current('$pp_spelled_out', yes), !.
pp_norm_toks(tok(num, Cs, L), Ts) :- \+ pp_plain_int(Cs), nb_getval('$ccl_hash', M), nb_setval('$ccl_hash', line), atom_codes(A, Cs),
    ( ccl_lex_atom(A, 0, Ts0, []), Ts0 = [_, _|_] -> pp_relined(Ts0, L, Ts), nb_setval('$ccl_hash', M) ; nb_setval('$ccl_hash', M), fail ), !.
pp_norm_toks(T0, [T]) :- pp_norm(T0, T).
pp_relined([], _, []).
pp_relined([tok(K, V, _)|Ts], L, [tok(K, V, L)|Us]) :- pp_relined(Ts, L, Us).
pp_norm(tok(num, Cs, L), tok(int, V, L)) :- pp_plain_int(Cs), !, ccl_int_value(Cs, V).   % ... through the reader's one door, so a literal past 2^60 is big(Atom) here too (0.94)   % a plain decimal, most of them: no lexer run
pp_norm(tok(num, Cs, L), T) :- !, nb_getval('$ccl_hash', M), nb_setval('$ccl_hash', line), atom_codes(A, Cs), ( ccl_lex_atom(A, 0, [tok(K, V, _)], []) -> T0 = tok(K, V, L) ; T0 = tok(int, 0, L) ), nb_setval('$ccl_hash', M), T = T0.   % the mode restored before the answer meets the caller's (0.201)
%% A TOKEN SPELLED AS WRITTEN (0.211; the lexers' ccl_pp_spelled/4): the reader's token from its spelling -- a literal read
%% again in the reader's mode, a digraph and an alternative token their punctuator. A literal that `#x' made and that does
%% not read back as one token -- a `\' of no literal before no escape's letter -- is its body's bytes, as it was (0.210,
%% 0.228)
pp_norm(tok(lit, A, L), T) :- !, nb_getval('$ccl_hash', M), nb_setval('$ccl_hash', line),
    (   catch(ccl_lex_atom(A, 0, [tok(K, V, _)], []), _, fail) -> T0 = tok(K, V, L)
    ;   pp_lit_bad(A, L, T1) -> T0 = T1
    ;   pp_lit_body(A, Bs) -> T0 = tok(str, Bs, L)
    ;   T0 = tok(str, [], L) ), nb_setval('$ccl_hash', M), T = T0.
pp_norm(tok(dg, A, L), tok(p, P, L)) :- !, pp_digraph(A, P).
pp_norm(tok(alt, A, L), tok(p, P, L)) :- !, ccl_alt_token(A, P).
pp_norm(T, T).
%% ... A LITERAL THAT THE READER DOES NOT TAKE (1.6.196; ccl_odd_lit/2, the lexers'): `''' is no expression, a quote that begins no
%% token, and so is each other in a header's text; in the file's own run, whose words of a literal are said (pp_lit_words/2,
%% an error each) or an own header's, a prefixed constant of several characters and a literal of a bad escape stand with a value,
%% as clang's parser goes on from the error at the literal
pp_lit_bad(A, L, T) :- atom_codes(A, Cs), pp_lit_prefix(Cs, Pre, Q, B0), \+ memberchk(0'R, Pre), once(append(B, [Q], B0)),
    (   Q =:= 39, B == [] -> T = tok(other, 39, L)
    ;   pp_lit_words(A, Ws), memberchk(lw(_, error, _), Ws),
        (   \+ nb_current('$pp_fin_top', yes) -> T = tok(other, Q, L)
        ;   Q =:= 39 -> ( memberchk(Pre-K, [[]-chr, [0'L]-wchr, [0'u]-u16chr, [0'U]-u32chr, [0'u, 0'8]-u8chr]) -> true ; K = chr ), T = tok(K, 0, L)
        ;   ( memberchk(Pre-K, [[]-str, [0'L]-wstr, [0'u]-u16str, [0'U]-u32str, [0'u, 0'8]-u8str]) -> true ; K = str ), pp_utf8_bytes(B, Bs), T = tok(K, Bs, L) ) ).
pp_lit_body(A, Bs) :- atom_codes(A, [34|Cs0]), append(Cs, [34], Cs0), !, pp_utf8_bytes(Cs, Bs).
%% ... in bytes, a string's value, the spelling in characters (0.211: `S(caf\u00e9)' gave the byte 0xE9 for its `\u00e9')
pp_utf8_bytes([], []).
pp_utf8_bytes([C|Cs], Bs) :- ( C < 128 -> Bs = [C|Bs1] ; ccl_utf8(C, Bs, Bs1) ), pp_utf8_bytes(Cs, Bs1).
pp_digraph('<:', '[').   pp_digraph(':>', ']').   pp_digraph('<%', '{').   pp_digraph('%>', '}').   pp_digraph('%:', '#').   pp_digraph('%:%:', '##').
pp_norm_all([], []).
pp_norm_all([T|Ts], [U|Us]) :- pp_norm(T, U), pp_norm_all(Ts, Us).

%% ---- directives -------------------------------------------------------------
pp_directive(Body, L, Ls, Ls1, Out0, Out) :-
    pp_ws(Body, B1), pp_word(B1, W, Rest), atom_codes(D, W),
    pp_dir_poison(D, Rest, L), ( nb_current('$pp_marks', [_|_]), memberchk(D, [define, undef, ifdef, ifndef]), pp_says(MF) -> pg_mark_dir(D, Rest, L, MF) ; true ), pp_next_outside(D, L), pp_dir_extra(D, Rest, L),
    pp_directive_(D, Rest, Body, L, Ls, Ls1, Out0, Out).
%% A POISONED NAME IN A LIVE DIRECTIVE (1.6.103): a #define's name, parameters or body, an #undef's, an #ifdef's, an #ifndef's
%% and a condition's -- each is clang's `attempt to use a poisoned identifier' at the line, where it passed; a #pragma's line
%% is none, and a skipped group's directives are not read
pp_dir_poison(D, Rest, L) :- nb_current('$pp_poison', Pz), Pz \== [], memberchk(D, [define, undef, ifdef, ifndef, if, elif, elifdef, elifndef]), pp_current_file(PF), nb_setval('$pp_poison_at', PF-L),
    catch(pp_lex_body(Rest, Ts), _, fail), member(tok(K, N, _), Ts), memberchk(K, [id, kw]), memberchk(N, Pz), pp_poison_use(L), !.
pp_dir_poison(_, _, _).
pp_directive_(define, Rest, Body, L, Ls, Ls, Out0, Out) :- ( nb_current('$pp_top', yes) -> true ; nb_current('$pp_spelled_out', yes), pp_says(_) ), pp_define_fault(Rest, Ws), !, pp_define_refuse(Ws, L), pp_pass(Body, L, Ls, Out0, Out).   % a macro whose text is none's is not defined (1.6.196)
pp_directive_(define, Rest, Body, L, Ls, Ls, Out0, Out) :- !, pp_macro_name_check(Rest, L), pp_define_warn(Rest, L), pp_redef_warn(Rest, L), pp_place_note(Rest, L), ( pp_do_define(Rest) -> true ; true ), pp_sguard_note(Rest), ( pp_mt_on -> pp_mt_define(Rest, L) ; true ), pp_ftm_note(Rest), pp_dd(define, Rest, L, Out0, Out1), pp_pass(Body, L, Ls, Out1, Out).
pp_directive_(undef, Rest, Body, L, Ls, Ls, Out0, Out) :- ( nb_current('$pp_top', yes) -> true ; nb_current('$pp_spelled_out', yes), pp_says(_) ), pp_name_fault(Rest, Ws), !, pp_dir_refuse(L, Ws), pp_pass(Body, L, Ls, Out0, Out).
pp_directive_(undef, Rest, Body, L, Ls, Ls, Out0, Out) :- !, pp_macro_name_check(Rest, L), pp_ws(Rest, R1), pp_word(R1, W, _), atom_codes(N, W), pp_undef_warn(N, L), pp_undefine(N), ( pp_mt_on -> pp_mt_note(undef(L, N)) ; true ), pp_ftm_note(Rest), pp_dd(undef, Rest, L, Out0, Out1), pp_pass(Body, L, Ls, Out1, Out).
pp_directive_(include, Rest, Body, L, Ls, Ls1, Out0, Out) :- !, pp_dd(include, Rest, L, Out0, Out1), pp_do_include(Rest, plain, Body, L, Out1, Out), pp_after_cut(Ls, Ls1).
pp_directive_(include_next, Rest, Body, L, Ls, Ls1, Out0, Out) :- !, pp_dd(include_next, Rest, L, Out0, Out1), pp_do_include(Rest, next, Body, L, Out1, Out), pp_after_cut(Ls, Ls1).
pp_directive_(import, Rest, Body, L, Ls, Ls, Out0, Out) :- !, pp_hash_import(Rest, Body, L, Out0, Out).   % #import: an #include of a file not entered yet, once (1.6.176)
pp_directive_(cocolog, _, _, L, Ls, Ls1, Out0, Out) :- nb_getval('$pp_top', yes), !, pp_cocolog_block(Ls, L, Ls1, Out0, Out).
pp_directive_(if, Rest, _, L, Ls, Ls1, Out, Out) :- !, pp_lex_body(Rest, Ts), ( pp_eval(Ts, L) -> ( pp_ndef_cond(Ts, N) -> pp_cond_open(L, N) ; pp_cond_open(L) ), Ls1 = Ls ; pp_skip_false_at(L, Ls, Ls1) ).
pp_directive_(ifdef, Rest, _, L, Ls, Ls1, Out, Out) :- !, pp_macro_name_check(Rest, L), pp_ws(Rest, R1), pp_word(R1, W, _), atom_codes(N, W), ( pp_defined(N) -> pp_cond_open(L), Ls1 = Ls ; pp_skip_false_at(L, Ls, Ls1) ).
pp_directive_(ifndef, Rest, _, L, Ls, Ls1, Out, Out) :- !, pp_macro_name_check(Rest, L), pp_ws(Rest, R1), pp_word(R1, W, _), atom_codes(N, W), ( pp_defined(N) -> pp_skip_false_at(L, Ls, Ls1) ; pp_cond_open(L, N), Ls1 = Ls ).
pp_directive_(elif, _, _, L, Ls, Ls1, Out, Out) :- !, pp_cond_branch(elif, L), pp_skip_group(no, Ls, Ls1).          % a taken group ended: the branches left go
pp_directive_(elifdef, _, _, L, Ls, Ls1, Out, Out) :- !, pp_elifdef_word(elifdef, L), pp_cond_branch(elifdef, L), pp_skip_group(no, Ls, Ls1).       % C++23 (and C23): #elifdef X, #elifndef X
pp_directive_(elifndef, _, _, L, Ls, Ls1, Out, Out) :- !, pp_elifdef_word(elifndef, L), pp_cond_branch(elifndef, L), pp_skip_group(no, Ls, Ls1).
pp_directive_(else, _, _, L, Ls, Ls1, Out, Out) :- !, pp_cond_branch(else, L), pp_skip_group(yes, Ls, Ls1).
pp_directive_(endif, _, _, L, Ls, Ls, Out, Out) :- !, pp_cond_branch(endif, L), pp_cond_left(closed).
%% GCC'S `#pragma pack' (1.6.82; GCC's manual, Structure-Layout Pragmas, which clang reads): `pack(N)', `pack()', `pack(push)',
%% `pack(push, N)' and `pack(pop)' are a token of their own, `tok(pragma, pack(Args), L)', which the reader's pass before its
%% parse turns into the struct's mark (ccl_pack_pass/2) and -E spells back as the directive; it was dropped with every pragma
pp_directive_(pragma, Rest, _, L, _, _, _, _) :- nb_current('$dr_wextra', yes), pp_unknown_pragma(Rest, L), fail.   % (1.6.214)
%% A PRAGMA'S WORDS (1.6.218; library(ccl_pragma), the rules of clang's handlers): one that is not well formed, `#pragma weak 3', `#pragma message(foo)', `#pragma
%% clang loop nope', was taken with no word, some twenty of them errors; `#pragma GCC dependency', and clang's marks of a macro and its regions, did nothing
pp_directive_(pragma, Rest, _, L, _, _, _, _) :- pp_says(F), pp_prag_rare(Rest), ensure_loaded(library(ccl_pragma)), pg_words(Rest, L, F), fail.
pp_directive_(pragma, Rest, _, L, _, _, _, _) :- pp_says(F), pp_words(Rest, [clang], R1), pp_ws(R1, R2), pp_word(R2, W, R3), atom_codes(K, W), ( memberchk(K, [deprecated, restrict_expansion, final]) -> ensure_loaded(library(ccl_pragma)), pg_mark(K, R3, L, F) ; memberchk(K, [assume_nonnull, arc_cf_code_audited, unsafe_buffer_usage]), ensure_loaded(library(ccl_pragma)), pg_region(K, R3, L, F) ), fail.
pp_directive_(pragma, Rest, _, L, Ls, Ls, Out0, Out) :- ( pp_words(Rest, ['GCC', dependency], R1) ; pp_words(Rest, [clang, dependency], R1) ), pp_says(F), !, ensure_loaded(library(ccl_pragma)), pg_dependency(R1, L, F, Out0, Out).
%% `#pragma options align=KIND' AND `#pragma align=KIND' (1.6.218; clang's ActOnPragmaOptionsAlign): `packed' pushes a cap of 1 on #pragma pack's stack,
%% `natural', `native' and `power' no cap, and `reset' pops, or takes the cap away where nothing was pushed. Each was dropped, and a struct under `#pragma
%% options align=packed' was laid as if none stood there, with no word
pp_directive_(pragma, Rest, _, L, Ls, Ls, Out0, Out) :- \+ nb_current('$pp_spelled_out', yes), pp_align_pragma(Rest, K), !,
    (   K == packed -> As = [push, 1]
    ;   K \== reset -> As = [push, 0]
    ;   nb_getval('$pp_top', yes), nb_current('$pp_packst', pk(Cur, [])) -> ( Cur == none -> As = none, pp_current_file(F), pp_warn(F, L, ['#pragma options align=reset failed: stack empty'], ' [-Wignored-pragmas]') ; As = [] )
    ;   As = [pop] ),
    ( As == none -> Out0 = Out ; pp_pack_put(ok(As), L, Out0, Out) ).
%% `#pragma redefine_extname A B' (1.6.218; Solaris's, which GCC and clang take): A's symbol is B, a token of the weak pragmas' kind (ccl_weak_walk/3); it was
%% dropped, and a call of A met the link
pp_directive_(pragma, Rest, _, L, Ls, Ls, Out0, Out) :- \+ nb_current('$pp_spelled_out', yes), pp_words(Rest, [redefine_extname], R1), pp_pragma_names(R1, [A, B]), !, nb_setval('$pp_weaks', yes), Out0 = [tok(pragma, ext(A, B), L)|Out].
%% `#pragma clang section bss="A" data="B" rodata="C" relro="D" text="E"' (1.6.218; clang's Language Extensions, Specifying section names for global objects): a
%% state of the declarations after it (ccl_dst_pass/3), an empty name taking the kind's away; it was dropped, and each object stayed in its own section
pp_directive_(pragma, Rest, _, L, Ls, Ls, Out0, Out) :- \+ nb_current('$pp_spelled_out', yes), pp_words(Rest, [clang, section], R1), pp_lex_body(R1, Ts), Ts = [_|_], pp_clang_secs(Ts, Ks), !, pp_dst_note(csec(Ks)), Out0 = [tok(pragma, csec(Ks), L)|Out].
pp_directive_(pragma, Rest, _, L, Ls, Ls, Out0, Out) :- \+ nb_current('$pp_spelled_out', yes), pp_ws(Rest, R1), pp_word(R1, W, R2), atom_codes(pack, W), pp_pack_read(yes, R2, R), !, pp_pack_put(R, L, Out0, Out).   % (under -E the line as it is written, 1.6.214)
%% ... clang's `#pragma push_macro("N")' and `#pragma pop_macro("N")' (1.6.82; GCC's manual, Push/Pop Macro Pragmas): the first
%% keeps N's definition, or that it has none, on a stack of the run's, and the second puts the last one kept back, defined or
%% undefined; they were dropped, and a macro redefined between them kept its new body. `#pragma GCC error "text"' is an
%% #error of the text, as clang stops on it (1.6.82); it was dropped
pp_directive_(pragma, Rest, _, L, Ls, Ls, Out, Out) :- pp_ws(Rest, R1), pp_word(R1, W, R2), atom_codes(K, W), memberchk(K, [push_macro, pop_macro]), pp_pragma_string(R2, Cs), atom_codes(N, Cs), !,
    ( N == '' -> pp_warn_top(L, ['\'#pragma ', K, '\' expected a non-empty string'], ' [-Wignored-pragmas]') ; pp_scratch(1), fail ; K == push_macro -> pp_push_macro(N) ; nb_current('$pp_pushed', P0), memberchk(N-_, P0) -> pp_pop_macro(N)
    ; pp_warn_top(L, ['pragma pop_macro could not pop \'', N, '\', no matching push_macro'], ' [-Wignored-pragmas]') ).   % ... and clang's words of one that keeps nothing (1.6.204)
pp_directive_(pragma, Rest, _, L, Ls, Ls, Out, Out) :- pp_ws(Rest, R1), pp_word(R1, W, _), atom_codes(K, W), memberchk(K, [push_macro, pop_macro]), !, pp_dir_refuse(L, ['pragma ', K, ' requires a parenthesized string']).
pp_directive_(pragma, Rest, B, L, Ls, Ls1, Out0, Out) :- pp_words(Rest, ['GCC', error], R1), pp_pragma_texts(R1, Raw), pp_msg_text(Raw, Cs), !, pp_directive_(error, Cs, B, L, Ls, Ls1, Out0, Out).   % its strings, in parentheses or not (1.6.218)
%% ... `#pragma message' AND `#pragma GCC warning' (1.6.184; clang's PragmaMessageHandler): `"text"' or `("text")', strings in a row
%% one text, its escapes their values, are a warning of the text at the pragma's line, `[-W#pragma-messages]', in the program's own
%% run as #warning's, and -E writes the pragma as clang's printer writes it, `#pragma message("text")' and `#pragma GCC warning
%% "text"', a quote, a backslash and a control octal (ccl_pp_spell_tok/4); they were passed over with no word and no line
pp_directive_(pragma, Rest, _, L, Ls, Ls, Out0, Out) :- pp_msg_pragma(Rest, Kd, M), !,
    ( ( nb_getval('$pp_top', yes) ; nb_current('$pp_spelled_out', yes) ) -> pp_current_file(F), pp_warn(F, L, [M], ' [-W#pragma-messages]'), pp_e_chain_note(F) ; true ),
    ( nb_current('$pp_spelled_out', yes) -> Out0 = [tok(pragma, msg(Kd, M), L)|Out] ; Out0 = Out ).
pp_directive_(pragma, Rest, _, L, Ls, Ls, Out, Out) :- pp_ws(Rest, R1), pp_word(R1, W, R2), atom_codes('GCC', W), pp_ws(R2, R3), pp_word(R3, W2, R4), atom_codes(poison, W2), !, pp_poison_words(R4, L),   % GCC'S `#pragma GCC poison' (1.6.84): its names, which a later line of the text may not use (pp_toks/6)
    pp_poison_names(R4, Ns), nb_getval('$pp_poison', P0), append(P0, Ns, P), nb_setval('$pp_poison', P).
%% clang's and GCC's `#pragma clang diagnostic' and `#pragma GCC diagnostic' (1.6.196; clang's PragmaDiagnosticHandler): `ignored',
%% `warning', `error' and `fatal' with a flag's name set that group's words from there on, `push' keeps the state and `pop' takes it
%% back, the text's order over the program's own headers and their includer alike. Each was read and dropped: a header's `ignored
%% "-Wconstant-conversion"' left its includer's words, and `error' built what clang refuses. The run keeps each with its place
%% ('$pp_diags'), and the driver asks a word's state where it stands (dr_diag_acts/2); a library header's are its own
pp_directive_(pragma, Rest, _, L, Ls, Ls, Out0, Out) :- pp_diag_words(Rest, R), !, pp_diag_pragma(R, L), ( nb_current('$pp_spelled_out', yes), pp_pragma_raw(Rest, T), T \== [] -> atom_codes(A, T), Out0 = [tok(pragma, raw(A), L)|Out] ; Out0 = Out ).   % (its line under -E, 1.6.184, lost from 1.6.200 to 1.6.206)
pp_directive_(pragma, Rest, _, L, Ls, Ls, Out0, Out) :- \+ nb_current('$pp_spelled_out', yes), pp_words(Rest, [weak], R1), !, ( once(pp_computed_codes(R1, R2)), pp_weak_words([0'w, 0'e, 0'a, 0'k, 32|R2], Wk) -> nb_setval('$pp_weaks', yes) ; Wk = none ), ( Wk == none -> Out0 = Out ; Out0 = [tok(pragma, Wk, L)|Out] ).   % its names after the macros (1.6.218)
pp_directive_(pragma, Rest, _, L, Ls, Ls, Out0, Out) :- pp_weak_words(Rest, Wk), !, nb_setval('$pp_weaks', yes), Out0 = [tok(pragma, Wk, L)|Out].   % GCC'S `#pragma weak NAME' (1.6.84) and `#pragma weak NAME = TARGET' (1.6.88), a token of its own that the reader takes (ccl_weak_pass/3): the name's declarations and definition weak, and an alias of the target's
pp_directive_(pragma, Rest, _, L, Ls, Ls, Out0, Out) :- \+ nb_current('$pp_spelled_out', yes), pp_words(Rest, [clang, attribute], R1), !, ( pp_attr_pragma(R1, L, P) -> pp_dst_note(P), Out0 = [tok(pragma, P, L)|Out] ; Out0 = Out ).   % clang's attribute pragma (1.6.196)
pp_directive_(pragma, Rest, _, L, Ls, Ls, Out0, Out) :- \+ nb_current('$pp_spelled_out', yes), pp_decl_pragma(Rest, P), !, ( nb_getval('$pp_top', yes) -> pp_vis_more(Rest, P, L) ; true ), pp_dst_note(P), Out0 = [tok(pragma, P, L)|Out].   % GCC's visibility pragma (1.6.196, pp_decl_pragma/2)
pp_directive_(pragma, Rest, _, L, Ls, Ls, Out, Out) :- \+ nb_current('$pp_spelled_out', yes), pp_words(Rest, ['GCC', visibility], R1), !, ( nb_getval('$pp_top', yes) -> pp_vis_fault(R1, L) ; true ).
pp_directive_(pragma, Rest, _, L, Ls, Ls, Out, Out) :- pp_ws(Rest, R1), pp_word(R1, W, R2), atom_codes(NS, W), memberchk(NS, ['GCC', clang]), pp_ws(R2, R3), pp_word(R3, W2, _), atom_codes(system_header, W2), !, pp_system_header_pragma(L).   % (1.6.177)
pp_directive_(pragma, Rest, _, L, _, _, _, _) :- pp_ws(Rest, R1), pp_word(R1, "STDC", R2), \+ nb_current('$pp_spelled_out', yes), pp_says(F), pp_stdc_fault(R2, M, Fl), pp_warn(F, L, [M], Fl), fail.
pp_directive_(pragma, Rest, _, L, Ls, Ls, Out0, Out) :- !, pp_ws(Rest, R1), pp_word(R1, W, _), atom_codes(PW, W),
    (   PW == once -> pp_current_file(F), nb_getval('$pp_once', O), pp_once_key(F, K), nb_setval('$pp_once', [K|O]), Out0 = Out, pp_once_main(F, L)
    ;   nb_current('$pp_spelled_out', yes), \+ memberchk(PW, [mark, region, endregion]), pp_pragma_raw(R1, T), T \== [] -> atom_codes(A, T), Out0 = [tok(pragma, raw(A), L)|Out]   % -E's line of another pragma, as clang's printer keeps it (1.6.184)
    ;   Out0 = Out ).
%% IN THE USER'S FILE `#error' IS A DIAGNOSTIC (before, it was listed in '$pp_errors' and nobody read the list, so a
%% program's own #error compiled to `cicilang: ok') and `#warning' is printed after the read, `file:line: warning: ...',
%% by the driver (dr_pp_warnings); in a header both stay what they were, the file stopping at an #error (libc++'s
%% other branch), a warning nothing.
pp_directive_(error, Rest, _, L, Ls, Ls, Out, Out) :- nb_current('$pp_spelled_out', yes), pp_says(F), !, pp_ws(Rest, R1), atom_codes(M, R1), pp_warn(F, L, [M], error).   % -E's (1.6.204): it left the rest of the file out with no word and exit status 0
%% ... THE PROGRAM'S OWN HEADER'S #error (0.298), at its own line: its text in the file's run (pp_own_text/1) meets it where clang does; it built.
%% Where the build goes on so does the header, as clang's does (1.6.218), and in a run that a library header made late runs again (`'$pp_late'')
%% it is that run's: `#define H <limits.h>', `#include H' and `#ifndef UCHAR_MAX' with an #error in a header was refused, a valid program, and
%% so was <Python.h> of a directory of -I
pp_directive_(error, Rest, _, L, Ls, Ls, Out, Out) :- nb_current('$pp_own_text', yes), !, pp_current_file(F), pp_ws(Rest, R1), atom_codes(M, R1),
    ( ccl_rc_on -> pp_warn(F, L, [M], error) ; nb_getval('$pp_late', Lt), nb_getval('$pp_tried', Tr), pp_new_specs(Lt, Tr, [_|_]) -> true ; pp_own_stop(F), throw(error(refusal(M, here(F, L)), _)) ).
pp_directive_(error, Rest, _, L, Ls, Ls1, Out, Out) :- nb_getval('$pp_top', yes), !, pp_ws(Rest, R1), atom_codes(M, R1), pp_error_on(L, M), ( ccl_rc_on -> Ls1 = Ls ; Ls1 = [] ).   % the lines after a kept error are read, as clang reads them (1.6.196)

pp_directive_(warning, Rest, _, L, Ls, Ls, Out, Out) :- ( nb_getval('$pp_top', yes) ; nb_current('$pp_spelled_out', yes) ), !, pp_current_file(F), pp_ws(Rest, R1), atom_codes(M, R1), nb_getval('$pp_warnings', Ws), nb_setval('$pp_warnings', [warning(F, L, M)|Ws]), pp_e_chain_note(F).   % ... and -E's run's (1.6.184)
pp_directive_(embed, _, _, _, Ls, Ls, Out, Out) :- nb_current('$pp_own_text', yes), \+ pp_streaming, !.          % an own header's directives in the file's run make no text: its own read embeds
pp_directive_(embed, Rest, Body, L, Ls, Ls1, Out0, Out) :- !, pp_do_embed(Rest, Body, L, Out0, Out), pp_after_cut(Ls, Ls1).
pp_directive_(line, Rest, _, L, Ls, Ls, Out, Out) :- !, pp_do_line(Rest, L).
pp_directive_(D, Rest, _, L, Ls, Ls, Out, Out) :- atom_codes(D, [C|Cs]), C >= 0'0, C =< 0'9, !, pp_do_line(mark, [C|Cs], Rest, L).   % GNU's linemarker, `# 12 "f.c" 1'
pp_directive_(error, Rest, _, L, _, [], Out, Out) :- !, pp_current_file(F), atom_codes(M, Rest), nb_getval('$pp_errors', Es), nb_setval('$pp_errors', [error(F, L, M)|Es]).
pp_directive_(D, Rest, _, L, Ls, Ls, Out, Out) :- memberchk(D, [ident, sccs]), pp_ws(Rest, R1), \+ ( ( R1 = [0'"|R2] ; R1 = [0'L, 0'"|R2] ), memberchk(0'", R2) ), !, pp_dir_refuse(L, ['invalid #ident directive']).   % (1.6.204)
pp_directive_(D, _, _, L, Ls, Ls, Out, Out) :- ( atom(D), D \== '', \+ memberchk(D, [warning, ident, sccs, import, cocolog, error, embed]) -> pp_dir_refuse(L, ['invalid preprocessing directive']) ; true ).   % warning, ident, an empty #: nothing; another word, clang's words (1.6.85)
%% A `#pragma STDC' THAT IS NONE (1.6.204; C17 6.10.6/2, clang's handlers of FP_CONTRACT, FENV_ACCESS, CX_LIMITED_RANGE and FENV_ROUND):
%% clang's warnings of the switch that is none of ON, OFF and DEFAULT, of the rounding mode and of another name; each was taken with no word
%% -Wunknown-pragmas (1.6.214; clang's PragmaHandler): a #pragma or a _Pragma of a name that clang has no handler of, `unknown pragma ignored' where a flag
%% asks for it (library(ccl_wextra), wx_known_pragma/1)
pp_unknown_pragma(Rest, L) :- pp_says(F), pp_ws(Rest, R1), pp_word(R1, W1, R2), atom_codes(A1, W1), pp_ws(R2, R3), pp_word(R3, W2, _), atom_codes(A2, W2), ( memberchk(A1, ['GCC', clang]) -> Ws = [A1, A2] ; Ws = [A1] ),
    \+ wx_known_pragma(Ws), wx_on('unknown-pragmas'),
    pp_warn(F, L, ['unknown pragma ignored'], ' [-Wunknown-pragmas]').
pp_stdc_fault(R0, M, Fl) :- pp_ws(R0, R1), pp_word(R1, W, R2), atom_codes(N, W), pp_ws(R2, R3), pp_word(R3, S, _), atom_codes(Sw, S),
    (   memberchk(N, ['FP_CONTRACT', 'FENV_ACCESS', 'CX_LIMITED_RANGE']) -> \+ memberchk(Sw, ['ON', 'OFF', 'DEFAULT']), M = 'expected \'ON\' or \'OFF\' or \'DEFAULT\' in pragma', Fl = ' [-Wunknown-pragmas]'
    ;   N == 'FENV_ROUND' -> \+ memberchk(Sw, ['FE_DOWNWARD', 'FE_TONEAREST', 'FE_TOWARDZERO', 'FE_UPWARD', 'FE_TONEARESTFROMZERO', 'FE_DYNAMIC']), S \== [], M = 'invalid or unsupported rounding mode in \'#pragma STDC FENV_ROUND\' - ignored', Fl = ' [-Wignored-pragmas]'
    ;   M = 'unknown pragma in STDC namespace', Fl = ' [-Wunknown-pragmas]' ).
%% `#pragma once' IN THE FILE COMPILED (1.6.184; clang's PragmaOnce, `#pragma once in main file [-Wpragma-once-outside-header]'),
%% the program's top run's and -E's, each one: it said nothing
pp_once_main(F, L) :- ( nb_getval('$pp_top', yes) ; nb_current('$pp_spelled_out', yes), nb_current('$pp_e_top', T), T \== none ), F \== none,
    nb_getval('$pp_stack', [_]), pp_own_outer(_, 0), \+ ( atom(F), dr_header_ext(F) ), !, pp_warn(F, L, ['#pragma once in main file'], ' [-Wpragma-once-outside-header]').
pp_once_main(_, _).
%% GCC's weak pragma's words, `weak NAME' and `weak NAME = TARGET' (1.6.84, 1.6.88), the directive's and _Pragma's
pp_diag_words(Cs, R) :- pp_ws(Cs, C1), pp_word(C1, W, R1), atom_codes(NS, W), memberchk(NS, ['GCC', clang]), pp_ws(R1, R2), pp_word(R2, W2, R), atom_codes(diagnostic, W2).
pp_diag_pragma(R, L) :- ( pp_streaming -> true ; nb_current('$pp_spelled_out', yes), pp_says(_) ), !, pp_current_file(F), pp_ws(R, R1), pp_word(R1, W, R2), atom_codes(K, W), pp_ws(R2, R3),
    (   memberchk(K, [push, pop]) -> ( R3 == [] -> true ; pp_diag_warn(F, L, 'unexpected token in pragma diagnostic', 'unknown-pragmas') ),
        ( K == pop, \+ pp_diag_open -> pp_diag_warn(F, L, 'pragma diagnostic pop could not pop, no matching push', 'unknown-pragmas') ; pp_diag_put(F, L, K) )
    ;   memberchk(K, [ignored, warning, error, fatal])
    ->  (   \+ R3 = [0'"|_] -> pp_dir_refuse(L, ['expected string literal in pragma diagnostic'])
        ;   pp_diag_string(R3, Cs, R4), atom_codes(A, Cs), ( R4 == [] -> true ; pp_diag_warn(F, L, 'unexpected token in pragma diagnostic', 'unknown-pragmas') ),
            (   \+ ( Cs = [0'-, C|_], memberchk(C, [0'W, 0'R]) ) -> pp_diag_warn(F, L, 'pragma diagnostic expected option name (e.g. "-Wundef")', 'unknown-pragmas')
            ;   atom_concat('-W', G, A), pp_diag_group(G) -> ( R4 == [] -> pp_diag_put(F, L, set(K, G)) ; true )
            ;   atomic_list_concat(['unknown warning group \'', A, '\', ignored'], M), pp_diag_warn(F, L, M, 'unknown-warning-option') ) )
    ;   pp_diag_warn(F, L, 'pragma diagnostic expected \'error\', \'warning\', \'ignored\', \'fatal\', \'push\', or \'pop\'', 'unknown-pragmas') ).
pp_diag_pragma(_, _).
pp_diag_put(F, L, X) :- nb_getval('$pp_diags', Ds), nb_setval('$pp_diags', [d(F, L, X)|Ds]).
pp_diag_open :- nb_getval('$pp_diags', Ds), reverse(Ds, Ds1), foldl(pp_diag_depth, Ds1, 0, N), N > 0.
pp_diag_depth(d(_, _, X), N0, N) :- ( X == push -> N is N0 + 1 ; X == pop -> N is N0 - 1 ; N = N0 ).
pp_diag_warn(F, L, M, G) :- atomic_list_concat([' [-W', G, ']'], Fl), pp_warn(F, L, [M], Fl).
pp_diag_group(G) :- ( G == everything -> true ; ensure_loaded(library(ccl_wgroups)), catch(ccl_wgroup(G, _), _, fail) ), !.
%% the string's characters, adjacent literals joined, and what stands after it
pp_diag_string([0'"|Cs0], Cs, R) :- append(A, [0'"|R0], Cs0), !, pp_ws(R0, R1), ( R1 = [0'"|_] -> pp_diag_string(R1, B, R), append(A, B, Cs) ; Cs = A, R = R1 ).
pp_weak_words(Cs, Wk) :- pp_ws(Cs, C1), pp_word(C1, W, R), atom_codes(weak, W), pp_ws(R, R3), pp_word(R3, NW, R4), pp_weak_name(NW), pp_ws(R4, R5), atom_codes(N, NW),
    ( R5 == [] -> Wk = weak(N) ; R5 = [0'=|R6], pp_ws(R6, R7), pp_word(R7, TW, R8), pp_weak_name(TW), pp_ws(R8, []), atom_codes(Tg, TW), Wk = weak(N, Tg) ).
pp_weak_name([C|Cs]) :- \+ ( C >= 0'0, C =< 0'9 ), pp_lex_body([C|Cs], [tok(id, _, _)]), !.   % a name, no number and no keyword (1.6.218)
%% ... a pragma that library(ccl_pragma) is asked about: none of those whose clauses here say their own words, and #pragma once alone
pp_prag_rare(Rest) :- pp_ws(Rest, R1), pp_word(R1, W, R2), atom_codes(K, W), \+ memberchk(K, ['', pack, push_macro, pop_macro, mark, region, endregion, comment, warning, omp]),
    ( K == once -> pp_ws(R2, [_|_]) ; memberchk(K, ['GCC', clang]) -> pp_ws(R2, R3), pp_word(R3, W2, _), atom_codes(K2, W2), \+ memberchk(K2, [diagnostic, poison, visibility, attribute, dependency]) ; true ).
pp_align_pragma(Cs, K) :- ( pp_words(Cs, [options, align], R1) -> true ; pp_words(Cs, [align], R1) ), pp_ws(R1, [0'=|R2]), pp_pragma_names(R2, [K]), memberchk(K, [native, natural, packed, power, reset]).
%% the names of a pragma's line, its macros expanded, and nothing else on it
pp_pragma_names(Cs0, Ns) :- once(pp_computed_codes(Cs0, Cs)), pp_lex_body(Cs, Ts), findall(N, member(tok(id, N, _), Ts), Ns), length(Ts, K), length(Ns, K).
pp_clang_secs([], []).
pp_clang_secs([tok(id, K, _), tok(p, '=', _), T|Ts], [K-N|Ks]) :- memberchk(K, [bss, data, rodata, relro, text]), pp_pragma_str_codes(T, Cs), atom_codes(N, Cs), pp_clang_secs(Ts, Ks).
%% A PRAGMA THAT THE DECLARATIONS AFTER IT TAKE (1.6.196): `#pragma GCC visibility push(hidden)' and `pop' (GCC's manual, Visibility
%% Pragmas), a token of its own, vis(push(K)) or vis(pop), which the reader's pass makes the state of each item (ccl_dst_pass/2);
%% it was passed over, and a library exported every name between them.
pp_decl_pragma(Cs, ms(K)) :- pp_words(Cs, [ms_struct], R1), pp_ws(R1, R2), pp_word(R2, W, R3), atom_codes(K, W), memberchk(K, [on, off, reset]), pp_ws(R3, []), !.
pp_decl_pragma(Cs, vis(V)) :- pp_words(Cs, ['GCC', visibility], R1), pp_ws(R1, R2), pp_word(R2, W, R3), atom_codes(A, W),
    ( A == pop -> V = pop ; A == push, pp_ws(R3, [0'(|R4]), pp_ws(R4, R5), pp_word(R5, KW, R6), atom_codes(K, KW), memberchk(K, [default, hidden, internal, protected]), pp_ws(R6, [0')|_]), V = push(K) ).
%% ... AND ITS FAULTS, in clang's words (PragmaGCCVisibilityHandler, Sema::ActOnPragmaVisibility): a form that is none, an unknown
%% kind, tokens after it, each a warning that ignores it, and a pop with no push an error
pp_vis_fault(Cs, L) :- pp_ws(Cs, C1), pp_word(C1, W, C2), atom_codes(A, W), pp_ws(C2, C3), pp_current_file(F),
    (   A == push, C3 = [0'(|C4] -> pp_ws(C4, C5), pp_word(C5, KW, C6), pp_ws(C6, C7), ( KW == [] -> M = 'expected identifier in \'#pragma visibility\' - ignored' ; C7 = [0')|_] -> atom_codes(K, KW), atomic_list_concat(['unknown visibility \'', K, '\''], M) ; M = 'missing \')\' after \'#pragma visibility\' - ignoring' )
    ;   A == push -> M = 'missing \'(\' after \'#pragma visibility\' - ignoring'
    ;   M = 'expected identifier in \'#pragma visibility\' - ignored' ),
    ( sub_atom(M, 0, 7, _, unknown) -> Fl = ' [-Wignored-attributes]' ; Fl = ' [-Wignored-pragmas]' ), pp_warn(F, L, [M], Fl).
pp_vis_more(_, P, _) :- P \= vis(_), !.
pp_vis_more(Cs, vis(V), L) :- pp_words(Cs, ['GCC', visibility], R1), pp_ws(R1, R2), pp_word(R2, _, R3), ( V == pop -> R = R3 ; append(_, [0')|R], R3) ), !, pp_ws(R, R4), pp_current_file(F),
    ( R4 == [] -> true ; pp_warn(F, L, ['extra tokens at end of \'#pragma visibility\' - ignored'], ' [-Wignored-pragmas]') ),
    ( V == pop, nb_current('$pp_dst', dst(Vs)), \+ memberchk(vis(_), Vs) -> pp_warn(F, L, ['#pragma visibility pop with no matching #pragma visibility push'], error) ; true ).
pp_words(Cs, [], Cs).
pp_words(Cs, [A|As], R) :- pp_ws(Cs, C1), pp_word(C1, W, C2), atom_codes(A, W), pp_words(C2, As, R).
%% `#pragma clang attribute push(ATTRIBUTE, apply_to = RULES)', `(ATTRIBUTE, apply_to = RULES)', `push', `pop', AND A NAMESPACE'S
%% `NS.push(...)' (1.6.196; clang's Language Extensions, Specifying an attribute for multiple declarations): the token ca(L, Op), Op
%% push(NS, As), add(As) or pop(NS), As a list of a(Line, Name, Tokens, Rules) -- Rules r(Name, Sub), Sub none, a word or not(Word) --,
%% whose attributes the declarations after it take where a rule names their kind (ccl_pa_apply/2). It was passed over: a section
%% of a region's objects was lost with no word. A fault is clang's error, and the pragma is dropped
pp_attr_pragma(Cs, L, ca(L, Op)) :- pp_lex_body(Cs, Ts00), pp_ap_toks(Ts00, L, Ts0), pp_ap_ns(Ts0, NS, Ts),
    (   Ts = [tok(id, pop, _)|Ts1] -> pp_ap_end(Ts1, L), Op = pop(NS), ( nb_current('$pp_dst', dst(St)), memberchk(at(NS, _, _), St) -> true ; nb_current('$pp_top', yes) -> pp_ap_say(L, ['\'#pragma clang attribute pop\' with no matching \'#pragma clang attribute push\''], error), fail ; true )
    ;   Ts = [tok(id, push, _)] -> Op = push(NS, [])
    ;   Ts = [tok(id, push, _)|Ts1] -> pp_ap_attrs(Ts1, L, As), Op = push(NS, As)
    ;   Ts = [tok(p, '(', _)|_] -> pp_ap_attrs(Ts, L, As), ( nb_current('$pp_dst', dst(St)), \+ memberchk(at(_, _, _), St) -> pp_ap_say(L, ['\'#pragma clang attribute\' attribute with no matching \'#pragma clang attribute push\''], error), fail ; true ), Op = add(As)
    ;   Ts0 = [tok(id, N, _)|_] -> pp_ap_say(L, ['expected \'.\' after pragma attribute namespace \'', N, '\''], error), fail
    ;   pp_ap_say(L, ['expected \'push\', \'pop\', or \'(\' after \'#pragma clang attribute\''], error), fail ).
%% ... its words as the reader's tokens, at the pragma's line, a string's as its codes
pp_ap_toks([], _, []).
pp_ap_toks([T|Ts], L, [U|Us]) :- ( T = tok(lit, A, _), atom(A), sub_atom(A, 0, 1, _, '"'), pp_pragma_str_codes(T, Cs) -> U = tok(str, Cs, L) ; T = tok(K, V, _) -> U = tok(K, V, L) ; U = T ), pp_ap_toks(Ts, L, Us).
pp_ap_ns([tok(id, N, _), tok(p, '.', _)|Ts], N, Ts) :- !.
pp_ap_ns(Ts, '', Ts).
pp_ap_say(L, Ps, K) :- ( nb_getval('$pp_top', yes) -> pp_current_file(F), pp_warn(F, L, Ps, K) ; true ).
pp_ap_end([], _) :- !.
pp_ap_end(_, L) :- pp_ap_say(L, ['extra tokens at end of \'#pragma clang attribute\' - ignored'], ' [-Wignored-pragmas]').
pp_ap_attrs([tok(p, '(', _), tok(p, ')', _)|_], L, _) :- !, pp_ap_say(L, ['expected an attribute after \'(\''], error), fail.
pp_ap_attrs([tok(p, '(', _)|Ts], L, As) :- pp_ap_list(Ts, Is, R), !,
    (   R = [tok(p, ',', _)|R1] -> true ; ( Is = [_|_], R = [] -> W = 'expected \')\'' ; W = 'expected \',\'' ), pp_ap_say(L, [W], error), fail ),
    (   R1 = [tok(id, apply_to, _), tok(p, '=', _)|R2] -> true ; pp_ap_say(L, ['expected attribute subject set specifier \'apply_to\''], error), fail ),
    pp_ap_rules(R2, L, Rs, R3), ( R3 = [tok(p, ')', _)|R4] -> pp_ap_end(R4, L) ; pp_ap_say(L, ['expected \')\''], error), fail ),
    pp_ap_dup(Rs, L), findall(a(L, N, Us, Rs2), ( member(I, Is), ( I = i(N, Us, Sc) -> atomic_list_concat([Sc, '::', N], NS) ; I = i(N, Us), NS = N ), pp_ap_fits(N, NS, Rs, L, Rs1), ( NS == N -> Rs2 = Rs1 ; append(Rs1, [shown(NS)], Rs2) ) ), As), length(As, AN), length(Is, AN).   % clang keeps an attribute that no rule is left of, and drops the pragma of one that it has not
%% the attributes in GNU's form or the brackets', each with its tokens
pp_ap_list([tok(id, A, _), tok(p, '(', _), tok(p, '(', _)|Ts], Is, R) :- memberchk(A, ['__attribute__', '__attribute']), !, ccl_attr_inner(In, Ts, [tok(p, ')', _), tok(p, ')', _)|R]), pp_ap_items(In, Is).
pp_ap_list([tok(p, '[', _), tok(p, '[', _)|Ts], Is, R) :- append(In0, [tok(p, ']', _), tok(p, ']', _)|R], Ts), !, ( append([tok(id, _, _)|Cn], In, In0), ( Cn = [tok(p, '::', _)] ; Cn = [tok(p, ':', _), tok(p, ':', _)] ) -> In0 = [tok(_, Sc, _)|_], pp_ap_items(In, Is0), findall(i(N, Us, Sc), member(i(N, Us), Is0), Is) ; pp_ap_items(In0, Is) ).
pp_ap_items([], []) :- !.
pp_ap_items([tok(p, ',', _)|Ts], Is) :- !, pp_ap_items(Ts, Is).
pp_ap_items([tok(K, N0, L)|Ts], [i(N, [tok(K, N0, L)|Us])|Is]) :- ccl_attr_bare(N0, N), ( Ts = [tok(p, '(', PL)|R0], ccl_attr_args(R0, As, R) -> append([tok(p, '(', PL)|As], [tok(p, ')', PL)], Us) ; Us = [], R = Ts ), pp_ap_items(R, Is).
pp_ap_rules([tok(id, any, _), tok(p, '(', _)|Ts], L, Rs, R) :- !, pp_ap_any(Ts, L, Rs, R).
pp_ap_rules(Ts, L, [Rl], R) :- pp_ap_rule(Ts, L, Rl, R).
pp_ap_any(Ts, L, [Rl|Rs], R) :- pp_ap_rule(Ts, L, Rl, R1), ( R1 = [tok(p, ',', _)|R2] -> pp_ap_any(R2, L, Rs, R) ; R1 = [tok(p, ')', _)|R], Rs = [] ).
pp_ap_rule([tok(_, N, _)|Ts], L, r(N, Sub), R) :- ( pp_ap_subs(N, Ss) -> true ; pp_ap_say(L, ['unknown attribute subject rule \'', N, '\''], error), fail ),
    (   Ts = [tok(p, '(', _), tok(id, unless, _), tok(p, '(', _), tok(id, S, _), tok(p, ')', _), tok(p, ')', _)|R] -> Sub = not(S), atomic_list_concat(['unless(', S, ')'], SN)
    ;   Ts = [tok(p, '(', _), tok(id, S, _), tok(p, ')', _)|R] -> Sub = S, SN = S ; Sub = none, SN = none, R = Ts ),
    ( ( Sub == none ; memberchk(SN, Ss) ) -> true ; findall(X, ( member(S1, Ss), atomic_list_concat(['\'', S1, '\''], X) ), Xs), atomic_list_concat(Xs, ', ', XT), pp_ap_say(L, ['unknown attribute subject matcher sub-rule \'', SN, '\'; \'', N, '\' matcher supports the following sub-rules: ', XT], error), fail ).
pp_ap_subs(function, [is_member]).
pp_ap_subs(variable, [is_thread_local, is_global, is_local, is_parameter, 'unless(is_parameter)']).
pp_ap_subs(record, ['unless(is_union)']).
pp_ap_subs(hasType, [functionType]).
pp_ap_subs(N, []) :- memberchk(N, [enum, enum_constant, type_alias, field, namespace, block, objc_interface, objc_protocol, objc_category, objc_implementation, objc_method, objc_property]).
pp_ap_dup(Rs, L) :- findall(R, ( append(Bs, [R|_], Rs), memberchk(R, Bs) ), Ds), ( Ds == [] -> true ; forall(member(R, Ds), ( pp_ap_name(R, N), pp_ap_say(L, ['duplicate attribute subject matcher \'', N, '\''], error) )) ).
pp_ap_name(r(N, none), N) :- !.
pp_ap_name(r(N, not(S)), W) :- !, atomic_list_concat([N, '(unless(', S, '))'], W).
pp_ap_name(r(N, S), W) :- atomic_list_concat([N, '(', S, ')'], W).
%% ... an attribute that the pragma has not, or that a rule's kind takes not: `pp_ap_kinds(Kinds, Names)', clang 23's answers
%% for each name and rule (probed under #pragma clang attribute); a name of neither is taken with no word
pp_ap_fits(N, NS, Rs, L, Rs1) :- ( pp_ap_kinds(Ks, Ns), memberchk(N, Ns) -> true ; Ks = none ),
    (   Ks == none -> Rs1 = Rs, ( pp_ap_other(N) -> true ; pp_ap_say(L, ['attribute \'', NS, '\' is not supported by \'#pragma clang attribute\''], error), fail )
    ;   findall(X, ( member(R, Rs), \+ pp_ap_kind_ok(R, Ks), pp_ap_name(R, X0), atomic_list_concat(['\'', X0, '\''], X) ), Xs), ( Xs == [] -> Rs1 = Rs ; pp_ap_join(Xs, XT), pp_ap_say(L, ['attribute \'', NS, '\' cannot be applied to ', XT], error), findall(R, ( member(R, Rs), pp_ap_kind_ok(R, Ks) ), Rs1) ) ).
pp_ap_join([X], X) :- !.
pp_ap_join([X, Y], T) :- !, atomic_list_concat([X, ', and ', Y], T).
pp_ap_join([X|Xs], T) :- pp_ap_join(Xs, T1), atomic_list_concat([X, ', ', T1], T).
pp_ap_kind_ok(_, all) :- !.
pp_ap_kind_ok(r(function, _), Ks) :- memberchk(function, Ks), !.
pp_ap_kind_ok(r(variable, S), Ks) :- ( memberchk(variable, Ks) -> true ; memberchk(variable(S), Ks) ), !.
pp_ap_kind_ok(r(N, _), Ks) :- memberchk(N, Ks), !.
pp_ap_kind_ok(r(record, not(is_union)), Ks) :- memberchk(class, Ks), !.
pp_ap_kinds([function], [always_inline, cold, hot, constructor, destructor, error, warning, flatten, function_return, gnu_inline, ifunc, leaf, malloc, min_vector_width, naked, no_builtin, no_profile_instrument_function, no_sanitize_memory, no_sanitize_thread,
    no_split_stack, no_stack_protector, no_thread_safety_analysis, noduplicate, noinline, not_tail_called, overloadable, pure, returns_twice, target, target_clones, target_version, zero_call_used_regs, convergent, enable_if,
    assume_aligned, disable_tail_calls, minsize, no_instrument_function, optnone, patchable_function_entry, returns_nonnull]).
pp_ap_kinds([record], [ms_struct, gcc_struct, trivial_abi, standalone_debug, warn_unused, randomize_layout, no_randomize_layout, scoped_lockable, lockable]).
pp_ap_kinds([variable], [common, nocommon, no_destroy, always_destroy, init_priority]).
pp_ap_kinds([variable(is_parameter)], [noescape, pass_object_size, pass_dynamic_object_size, called_once]).
pp_ap_kinds([variable(is_local)], [cleanup, uninitialized]).
pp_ap_kinds([variable(is_thread_local)], [tls_model]).
pp_ap_kinds([variable(is_global)], [loader_uninitialized, require_constant_initialization]).
pp_ap_kinds([function, variable(is_global)], [alias, section, no_sanitize, no_sanitize_address, disable_sanitizer_instrumentation]).
pp_ap_kinds([function, variable], [nomerge, weakref]).
pp_ap_kinds([function, variable, record], [weak, internal_linkage, exclude_from_explicit_instantiation]).
pp_ap_kinds([enum], [flag_enum, enum_extensibility]).
pp_ap_kinds([function, variable, class, namespace], [abi_tag]) :- ccl_lang(cpp).   % GCC's abi_tag, in C++ alone, and no rule `record' of a union with it (1.6.218): libc++ 23's own headers push it
pp_ap_kinds([record, type_alias], [capability]).
pp_ap_kinds([record, enum, type_alias, hasType], [warn_unused_result]).
pp_ap_kinds([hasType], [nothrow, nocf_check, nouwtable, preserve_none]).
pp_ap_kinds([variable, field], [nonstring]).
pp_ap_kinds(all, [annotate, const, visibility, availability, external_source_symbol, swift_attr]).
pp_ap_other(N) :- \+ memberchk(N, [aligned, packed, unused, used, deprecated, unavailable, mode, vector_size, ext_vector_type, format, format_arg, nonnull, sentinel, alloc_size, alloc_align, noreturn, may_alias, transparent_union, address_space, retain, regparm, cdecl, stdcall, fastcall, thiscall, ms_abi, sysv_abi, regcall, vectorcall, artificial, fallthrough, maybe_unused, nodiscard, musttail, assume, counted_by, abi_tag]), catch(ccl_attr_known_here(g, N), _, fail).
pp_dst_note(P) :- ( nb_current('$pp_dst', S0) -> true ; S0 = dst([]) ), ccl_dst_next(P, S0, S), nb_setval('$pp_dst', S), nb_setval('$pp_dsts', yes).
%% a pragma's operand `("N")' and a quoted text's codes, and the stack of push_macro: N-def(Ps, Cs) or N-undef, the last first
pp_pragma_string(Cs0, Cs) :- pp_ws(Cs0, [0'(|Cs1]), pp_ws(Cs1, [0'"|Cs2]), append(Cs, [0'"|Cs3], Cs2), !, pp_ws(Cs3, [0')|_]).
%% ... another pragma's line under -E (1.6.184; clang's PrintPreprocessedOutput): its words as written, a run of white space one
%% space; clang's -E keeps `#pragma clang diagnostic', `STDC', `GCC visibility', an unknown pragma, and drops `once', `mark' and
%% `region'. They were dropped
pp_pragma_raw(Cs0, Cs) :- pp_ws(Cs0, Cs1), pp_pragma_raw_(Cs1, Cs).
pp_pragma_raw_([], []) :- !.
pp_pragma_raw_([C|Cs0], Out) :- ( C =:= 32 ; C =:= 9 ), !, pp_ws(Cs0, Cs1), ( Cs1 == [] -> Out = [] ; Out = [32|Out1], pp_pragma_raw_(Cs1, Out1) ).
pp_pragma_raw_([C|Cs], [C|Out]) :- pp_pragma_raw_(Cs, Out).
%% ... a message's operand, `"a" "b"' or `("a" "b")', its strings one text as written, and the text's escapes their values (1.6.184)
pp_pragma_texts(Cs0, Cs) :- pp_ws(Cs0, [0'(|Cs1]), !, pp_pragma_strs(Cs1, Cs, R), pp_ws(R, [0')|R2]), pp_ws(R2, []).
pp_pragma_texts(Cs0, Cs) :- pp_pragma_strs(Cs0, Cs, R), pp_ws(R, []).
pp_pragma_strs(Cs0, Cs, R) :- pp_ws(Cs0, [0'"|C1]), pp_str_body(C1, S, C2), !, ( pp_pragma_strs(C2, More, R) -> append(S, More, Cs) ; Cs = S, R = C2 ).
pp_str_body([0'"|R], [], R) :- !.
pp_str_body([0'\\, C|Cs], [0'\\, C|Bs], R) :- !, pp_str_body(Cs, Bs, R).
pp_str_body([C|Cs], [C|Bs], R) :- C =\= 10, pp_str_body(Cs, Bs, R).
pp_msg_pragma(Rest, Kd, M) :- pp_ws(Rest, R1), pp_word(R1, W, R2), atom_codes(K, W),
    ( K == message -> R3 = R2, Kd = message ; K == 'GCC', pp_ws(R2, R2a), pp_word(R2a, W2, R3), atom_codes(warning, W2), Kd = warning ), pp_pragma_texts(R3, Raw), pp_msg_text(Raw, Cs), !, atom_codes(M, Cs).
pp_msg_text([], []) :- !.
pp_msg_text([0'\\|Cs0], Out) :- phrase(ccl_escape_codes(str, Out, Out1), Cs0, Cs1), !, pp_msg_text(Cs1, Out1).
pp_msg_text([C|Cs], [C|Out]) :- pp_msg_text(Cs, Out).
pp_push_macro(N) :- ( pp_defined(N), pp_key(N, K), nb_current(K, mac(_, Ps, codes(Cs), _)) -> D = def(Ps, Cs) ; D = undef ),
    ( nb_current('$pp_pushed', P0) -> true ; P0 = [] ), nb_setval('$pp_pushed', [N-D|P0]).
pp_pop_macro(N) :- ( nb_current('$pp_pushed', P0) -> true ; P0 = [] ), ( select(N-D, P0, P1) -> nb_setval('$pp_pushed', P1), ( D = def(Ps, Cs) -> pp_define(N, Ps, Cs) ; pp_undefine(N) ) ; true ).
pp_pack_args(Cs, As) :- pp_pack_read(no, Cs, ok(As)).
%% ... READ AS CLANG'S HANDLER READS IT (1.6.214; PragmaPackHandler and Sema's ActOnPragmaPack), the line's macros expanded: `#pragma
%% pack(N)' of a macro N was no pragma at all, its structs laid with no cap and no word, `push, NAME' beside `pop, NAME' took the last push
%% and not the one that NAME marks, and `pop, N' left the cap of the push. A line that clang ignores is `bad(W)', its word at the line --
%% no `(', no `)', more after it, an action that is none, a comma with no name and no number after it, and a number that is no cap
%% --, and changes nothing: `#pragma pack(push, 5)' pushed, and the `pop' after it took the cap of nothing
pp_pack_read(X, Cs0, R) :- ( X == yes -> pp_computed_codes(Cs0, Cs) ; Cs = Cs0 ), atom_codes(A, Cs), ( ccl_lex_atom_marked(A, 0, Xs, _) -> true ; Xs = [] ), findall(T, ( member(X1, Xs), pp_unwrap(X1, T, _) ), Ts), once(pp_pack_open(Ts, R)).
pp_pack_open([tok(p, '(', _)|Ts], R) :- pp_pack_act(Ts, R).
pp_pack_open(_, bad('missing \'(\' after \'#pragma pack\' - ignoring')).
pp_pack_act([tok(num, Cs, _)|Ts], R) :- pp_pack_close(Ts, [], num(Cs), R).
pp_pack_act([tok(id, show, _)|Ts], R) :- pp_pack_close(Ts, [show], none, R).
pp_pack_act([tok(id, A, _), tok(p, ',', _)|Ts], R) :- memberchk(A, [push, pop]), pp_pack_more(Ts, A, R).
pp_pack_act([tok(id, A, _)|Ts], R) :- memberchk(A, [push, pop]), pp_pack_close(Ts, [A], none, R).
pp_pack_act([tok(id, _, _)|_], bad('unknown action for \'#pragma pack\' - ignored')).
pp_pack_act(Ts, R) :- pp_pack_close(Ts, [], none, R).
pp_pack_more([tok(num, Cs, _)|Ts], A, R) :- pp_pack_close(Ts, [A], num(Cs), R).
pp_pack_more([tok(id, N, _), tok(p, ',', _), tok(num, Cs, _)|Ts], A, R) :- pp_pack_close(Ts, [A, N], num(Cs), R).
pp_pack_more([tok(id, N, _)|Ts], A, R) :- \+ Ts = [tok(p, ',', _)|_], pp_pack_close(Ts, [A, N], none, R).
pp_pack_more(_, _, bad('expected integer or identifier in \'#pragma pack\' - ignored')).
pp_pack_close([tok(p, ')', _)], As, none, ok(As)).
pp_pack_close([tok(p, ')', _)], As0, num(Cs), R) :- ( pp_norm(tok(num, Cs, 0), tok(_, V, _)), pp_pack_num(V, N), memberchk(N, [0, 1, 2, 4, 8, 16]) -> append(As0, [N], As), R = ok(As) ; R = bad('expected #pragma pack parameter to be \'1\', \'2\', \'4\', \'8\', or \'16\'') ).
pp_pack_close([tok(p, ')', _), _|_], _, _, bad('extra tokens at end of \'#pragma pack\' - ignored')).
pp_pack_close(_, _, _, bad('missing \')\' after \'#pragma pack\' - ignoring')).
pp_pack_num(N, N) :- integer(N), !.
pp_pack_num(V, N) :- compound(V), arg(1, V, N), integer(N).
%% ... its token, or its word
pp_pack_put(R, L, Out0, Out) :- ( R = ok(As) -> pp_pack_seen(As, L), Out0 = [tok(pragma, pack(As), L)|Out] ; R = bad(W), ( pp_says(F) -> pp_warn(F, L, [W], ' [-Wignored-pragmas]') ; true ), Out0 = Out ).
%% THE STATE AFTER ONE, the cap and the stack of the pushes, each `p(Cap, Name, E)' with its place E (clang's PragmaStack::Act): a pop of a
%% name takes the last push of the name and those after it, or none where no push has it, one of no name the last push, and a number is the
%% cap after either; 0 is no cap
pp_pack_act(As, E, Cur, St, Cur1, St1) :-
    (   As = [push|R] -> ( R = [N|_], atom(N) -> true ; N = none ), St1 = [p(Cur, N, E)|St], C1 = Cur
    ;   As = [pop, N|_], atom(N) -> ( append(_, [p(C1, N, _)|St1], St) -> true ; C1 = Cur, St1 = St )
    ;   As = [pop|_] -> ( St = [p(C1, _, _)|St1] -> true ; C1 = Cur, St1 = St )
    ;   As == [] -> C1 = none, St1 = St
    ;   C1 = Cur, St1 = St ),
    ( last(As, V), integer(V) -> ( V =:= 0 -> Cur1 = none ; Cur1 = V ) ; Cur1 = C1 ).
%% #pragma pack's STATE IN THE TOP RUN AND CLANG'S WARNINGS OF IT (1.6.103): the program's own lines, its headers' among them, in their
%% order -- the cap and its stack, `pk(Cap, Pushes)' -- so that `pack(show)' says `value of #pragma pack(show) == N' (8, the target's,
%% where none is set), a `pop' of an empty stack `#pragma pack(pop, ...) failed: stack empty [-Wignored-pragmas]', and a push left at the
%% run's end `unterminated '#pragma pack (push, ...)' at end of file [-Wpragma-pack]' at its line (pp_pack_end/0), each a warning as
%% clang's; they said nothing. The structs' caps are the reader's pass's (ccl_pack_pass/2)
pp_pack_note(As, F, L) :-
    ( nb_current('$pp_packst', pk(Cur, St)) -> true ; Cur = none, St = [] ),
    (   As == [show] -> ( Cur == none -> V = 8 ; V = Cur ), pp_warn(F, L, ['value of #pragma pack(show) == ', V], '')
    ;   As = [pop|R] -> ( R = [_, _] -> pp_warn(F, L, ['specifying both a name and alignment to \'pop\' is undefined'], '') ; true ), ( St == [] -> pp_warn(F, L, ['#pragma pack(pop, ...) failed: stack empty'], ' [-Wignored-pragmas]') ; true )
    ;   true ),
    pp_pack_act(As, F-L, Cur, St, C1, St1), nb_setval('$pp_packst', pk(C1, St1)), pp_pack_at_note(As, F, L).
pp_pack_seen(As, L) :- pp_current_file(F), ( nb_getval('$pp_top', yes) -> pp_pack_note(As, F, L), nb_setval('$pp_packs', yes) ; nb_getval('$pp_hpacks', Ps), nb_setval('$pp_hpacks', [p(As, F, L)|Ps]) ).
%% A LIBRARY HEADER AND #pragma pack (1.6.196; GCC's manual, Structure-Layout Pragmas, whose state is the translation unit's): one
%% included under a cap lays its structs by it -- <dirent.h>'s struct dirent under `#pragma pack(push, 1)' has 275 bytes, <time.h>'s
%% struct tm 52, and had 280 and 56, an ABI against clang-built code and no word --: the cap at the #include is a part of its
%% configuration, `#pack'-cap(N), so that the read under it has a key of its own, and the read's walk begins with it
%% (pp_cfg_cap/1, ccl_pack_pass/2); no build without a cap reads another. AND THE CAP THAT ONE LEAVES CHANGED IS ITS INCLUDER'S:
%% the pack directives of the header's run, but a push with its pop and what stands between, are a row `#pack' of its table
%% (ccl_pp_macros/1), which the #include runs in the file's, its tokens after the #include's (pp_lib_pack/6); once where the
%% header is guarded. clang's warning of a changed value is said at the #include, its note at the header's line
pp_cfg_cap(N) :- nb_current('$pp_ftm', F), memberchk('#pack'-cap(N), F).
pp_pack_net([], St, St).
pp_pack_net([p([pop], _, _)|Ps], St0, St) :- append(_, [p([push|_], _, _)|St1], St0), !, pp_pack_net(Ps, St1, St).
pp_pack_net([p([show], _, _)|Ps], St0, St) :- !, pp_pack_net(Ps, St0, St).
pp_pack_net([P|Ps], St0, St) :- pp_pack_net(Ps, [P|St0], St).
pp_lib_pack(Path, HP, HK, L, Out0, Out) :-
    (   catch(pp_header_macro_in(HK, HP, '#pack', _, A), _, fail), nb_getval('$pp_hdrs', [_|Older]), \+ ( member(hk(_, P1, _), Older), P1 == HP, pp_whole_guard(Path) )
    ->  term_to_atom(Ps, A), ( nb_current('$pp_packst', P0) -> true ; P0 = pk(none, []) ),
        forall(member(p(As, F, PL), Ps), pp_pack_note(As, F, PL)), nb_setval('$pp_packs', yes), pp_pack_left(P0, L),
        findall(tok(pragma, pack(As), L), member(p(As, _, _), Ps), Ts), append(Ts, Out, Out0)
    ;   Out0 = Out ).
%% ... THE PLACE OF THE DIRECTIVE THAT SET THE CURRENT VALUE (1.6.159; clang's PragmaStack, its CurrentPragmaLocation): a value set, a
%% push with a value and a reset are their own place, a push keeps the place before it on its stack and a pop takes it back;
%% `'$pp_pack_at'', at(F, L) or none, the notes' place below
pp_pack_at_note(As, F, L) :- ( nb_current('$pp_pack_at', A0) -> true ; A0 = none ), ( nb_current('$pp_pack_ats', As0) -> true ; As0 = [] ),
    pp_pack_act(As, none, A0, As0, A1, As1), nb_setval('$pp_pack_ats', As1), ( ( As == [] ; last(As, N), integer(N) ) -> nb_setval('$pp_pack_at', at(F, L)) ; nb_setval('$pp_pack_at', A1) ).
%% A PUSH LEFT AT THE RUN'S END (1.6.103), the newest first as clang says them (1.6.159; Sema's DiagnoseUnterminatedPragmaAlignPack),
%% and under the newest one, where the value is the default again, clang's note `did you intend to use '#pragma pack (pop)' instead
%% of '#pragma pack()'?' at the directive that set it, or with no place where none did (`#pragma pack(push)' alone)
%% ... an attribute pragma's push left at the run's end, an error (1.6.196)
pp_dst_end(F) :- ( nb_current('$pp_dst', dst(Vs)), member(at(_, L, _), Vs) -> pp_warn(F, L, ['unterminated \'#pragma clang attribute push\' at end of file'], error) ; true ).   % the innermost alone
pp_regions_end(F) :- ( nb_current('$pp_regions', [_|_]) -> pg_regions_end(F) ; true ).   % (1.6.218, library(ccl_pragma))
pp_pack_end :- ( nb_current('$pp_packst', pk(Cur, St)) -> forall(nth1(I, St, p(_, _, F-L)), pp_pack_end_say(I, Cur, F, L)) ; true ).
pp_pack_end_say(1, none, F, L) :- !, ( nb_current('$pp_pack_at', at(NF, NL)) -> true ; NF = none, NL = none ),
    pp_warn_note(F, L, ['unterminated \'#pragma pack (push, ...)\' at end of file'], ' [-Wpragma-pack]', note(NF, NL, 'did you intend to use \'#pragma pack (pop)\' instead of \'#pragma pack()\'?')).
pp_pack_end_say(_, _, F, L) :- pp_warn(F, L, ['unterminated \'#pragma pack (push, ...)\' at end of file'], ' [-Wpragma-pack]').
%% THE PREPROCESSOR'S OWN WARNINGS OF A MACRO AND OF A DIRECTIVE'S END (1.6.123; clang's HandleDefineDirective, CheckMacroName and
%% CheckEndOfDirective), in the file's run:
%% - a #define of a name that the run's files defined before, with other parameters or another body -- the bodies compared as
%%   clang's isIdenticalTo compares them, token by token with the white space between them, a run of it one space and none at
%%   the ends -- is `'N' macro redefined [-Wmacro-redefined]' with the note `previous definition is here' at the earlier one's
%%   file and line ('$pp@:N', the place of the run's own #define of N); an #undef between them makes none. A macro that a
%%   library header's table gave is named at the header's own #define (1.6.167, the table's `#at:I'), the command line's at
%%   its line of `<command line>' (1.6.124);
%% - a #define of a builtin macro, __LINE__ and kin and the predefined names that begin `__STDC' or `__cpp', is `redefining
%%   builtin macro [-Wbuiltin-macro-redefined]', and its #undef `undefining builtin macro';
%% - tokens after #else and #endif, after the name of #ifdef, #ifndef and #undef, and after an #include's file, are `extra
%%   tokens at end of #else directive [-Wextra-tokens]': a live directive's, the #else that begins a taken group and the #endif
%%   that ends a skipped one, as clang asks them; a comment is white space before the directive is read
pp_redef_warn(Rest, L) :- ( nb_getval('$pp_top', yes) ; nb_current('$pp_spelled_out', yes), nb_current('$pp_e_top', T), T \== none ), pp_ws(Rest, R1), pp_word(R1, W, R2), W \== [], atom_codes(N, W), pp_current_file(F), F \== none, !,
    ( R2 = [0'(|R3] -> pp_upto_close(R3, PCs, Cs), pp_param_names(PCs, Ps) ; Ps = obj, Cs = R2 ),
    nb_getval('$pp_gen', G), pp_at_key(N, AK),
    (   nb_current(AK, at(G, F0, L0)), pp_key(N, K), nb_current(K, mac(G, Ps0, codes(Cs0), _))
    ->  ( Ps0 == Ps, pp_body_norm(Cs0, B0), pp_body_norm(Cs, B1), B0 == B1 -> true ; pp_warn_note(F, L, ['\'', N, '\' macro redefined'], ' [-Wmacro-redefined]', note(F0, L0, 'previous definition is here')) )
    ;   pp_cmdline(N, def(Ps0, Cs0)), nb_current('$pp_cmdline_at', As), memberchk(N-Idx, As), catch(pp_defined(N), _, fail)   % THE COMMAND LINE'S (1.6.124): clang's note names the line of its `<command line>', one a -D or -U
    ->  ( Ps0 == Ps, pp_body_norm(Cs0, B0), pp_body_norm(Cs, B1), B0 == B1 -> true ; pp_warn_note(F, L, ['\'', N, '\' macro redefined'], ' [-Wmacro-redefined]', note('<command line>', Idx, 'previous definition is here')) )
    ;   pp_lang_builtin(N) -> pp_warn(F, L, ['redefining builtin macro'], ' [-Wbuiltin-macro-redefined]')
    ;   catch(pp_defined(N), _, fail), catch(pp_header_macro(N, Ps0, Cs0), _, fail), catch(pp_macro_place(N, F0, L0), _, fail)   % A LIBRARY HEADER'S (1.6.167): the note at the header's own #define, its table's place (pp_place_note/2, pp_macro_place/3)
    ->  ( Ps0 == Ps, pp_body_norm(Cs0, B0), pp_body_norm(Cs, B1), B0 == B1 -> true ; pp_warn_note(F, L, ['\'', N, '\' macro redefined'], ' [-Wmacro-redefined]', note(F0, L0, 'previous definition is here')) )
    ;   pp_compiler_defined(N), catch(pp_defined(N), _, fail), catch(pp_predef_macro(N, Ps0, Cs0), _, fail), pp_predef_line(N, I)   % A PREDEFINED ONE (1.6.179): the note at its line of clang's `<built-in>' buffer
    ->  ( Ps0 == Ps, pp_body_norm(Cs0, B0), pp_body_norm(Cs, B1), B0 == B1 -> true ; pp_warn_note(F, L, ['\'', N, '\' macro redefined'], ' [-Wmacro-redefined]', note('<built-in>', I, 'previous definition is here')) )
    ;   true ),
    nb_setval(AK, at(G, F, L)).
pp_redef_warn(_, _).
%% ... ITS LINE IN CLANG'S `<built-in>' BUFFER (1.6.179; library/ccl_predeforder.pl, made by module/gen-predeforder.pl): clang writes
%% its predefined macros as the lines of one buffer, in one order on each machine, and `#define __x86_64__ 2' is `'__x86_64__'
%% macro redefined' with the note `<built-in>:379: note: previous definition is here'. The line is one more than the count of the
%% build's predefined names and the buffer's empty lines before the name in the machine's order; the build's names are those that
%% -dM lists, which the command line's -D and -U change not (pp_predef_cands/1). It said nothing
pp_predef_line(N, I) :- atom(N), pp_arch(A), catch(ensure_loaded(library(ccl_predeforder)), _, fail), catch(ccl_predef_rank(A, N, R), _, fail), !,
    pp_predef_cands(Cs), findall(M, ( member(M, Cs), ccl_predef_rank(A, M, RM), RM < R, catch(pp_predef_macro(M, _, _), _, fail) ), Ms0), sort(Ms0, Ms),
    findall(RB, ( ccl_predef_blank(A, RB), RB < R ), Bs), length(Ms, K1), length(Bs, K2),
    I is K1 + K2 + 1.   % clang's line of a macro that the compiler does not define (1.6.183, pp_fmv/0)
%% A MACRO'S PLACE IN A HEADER'S OWN RUN (1.6.167): the file and the line of its #define, kept beside the macro under the
%% run's key of places (`$pp@:N', which the file's run fills for every macro, above) and written into the header's table,
%% a text a file under `#at:I' (ccl_pp_macros/1, pp_place_groups/3), so that the driver names the line where a call that
%% the macro's body writes is said with clang's note `expanded from macro 'N'', and the file's #define of the name again its
%% note `previous definition is here' (pp_macro_place/3, pp_redef_warn/2)
pp_place_note(Rest, L) :- \+ nb_getval('$pp_top', yes), pp_ws(Rest, R1), pp_word(R1, W, _), W \== [], pp_current_file(F), F \== none, !,
    atom_codes(N, W), nb_getval('$pp_gen', G), pp_at_key(N, AK), nb_setval(AK, at(G, F, L)).
pp_place_note(_, _).
%% ... the place of a macro of the run that just ended: the run's own #define, or the table's text of its file, `#at:I', of the header that gave it
pp_macro_place(N, F, L) :- nb_getval('$pp_gen', G), pp_at_key(N, AK), nb_current(AK, at(G, F0, L0)), !, F = F0, L = L0.
pp_macro_place(N, F, L) :- atom(N), nb_getval('$pp_hdrs', Hs), Hs \== [], atomic_list_concat([' ', N, ':'], Key), append(_, [hk(_, P, Kind)|Older], Hs), pp_place_find(Kind, P, 0, Key, F, L),
    \+ ( Older \== [], pp_header_macro_in(Kind, P, N, Ps, A), pp_header_other(Older, N, Ps, A), pp_table_void(P, Kind, N, Older) ), !.   % the table that gives the value (1.6.199, pp_header_macro_/4)
pp_place_find(Kind, P, I, Key, F, L) :- atom_concat('#at:', I, AN), catch(pp_header_macro_in(Kind, P, AN, _, A), _, fail), atom(A),
    (   sub_atom(A, B, KL, _, Key) -> Bn is B + KL, sub_atom(A, Bn, _, 0, Tail), atom_codes(Tail, TCs), pp_place_digits(TCs, Ds), Ds \== [], number_codes(L, Ds),
        once(sub_atom(A, B0, 1, _, ' ')), sub_atom(A, 0, B0, _, FE), pp_place_dec(FE, F)
    ;   I1 is I + 1, pp_place_find(Kind, P, I1, Key, F, L) ).
pp_place_digits([D|Ds], [D|Rs]) :- D >= 0'0, D =< 0'9, !, pp_place_digits(Ds, Rs).
pp_place_digits(_, []).
%% ... AND THE FILES THAT THE RUN'S LIBRARY HEADERS WENT THROUGH (1.6.173): each `#at:I' text of a header's table begins with its
%% file, so the driver finds the file of a declaration that a header read preprocessed gave it -- a C++ file's <stdio.h> is
%% libc++'s, flattened, and the declaration of `sprintf' is in the SDK's <_stdio.h> under it (dr_deprecated_file/5)
pp_header_files(Fs) :- nb_getval('$pp_hdrs', Hs), findall(F, ( member(hk(_, P, Kind), Hs), pp_place_file(Kind, P, 0, F) ), Fs0), sort(Fs0, Fs).
pp_place_file(Kind, P, I, F) :- atom_concat('#at:', I, AN), catch(pp_header_macro_in(Kind, P, AN, _, A), _, fail), atom(A), !,
    ( once(sub_atom(A, B0, 1, _, ' ')), sub_atom(A, 0, B0, _, FE), pp_place_dec(FE, F) ; I1 is I + 1, pp_place_file(Kind, P, I1, F) ).
pp_undef_warn(N, L) :- ( ( nb_getval('$pp_top', yes) ; nb_current('$pp_spelled_out', yes), nb_current('$pp_e_top', T), T \== none ), pp_current_file(F), F \== none, nb_getval('$pp_gen', G), pp_at_key(N, AK), \+ nb_current(AK, at(G, _, _)), pp_lang_builtin(N) -> pp_warn(F, L, ['undefining builtin macro'], ' [-Wbuiltin-macro-redefined]') ; true ).
pp_at_key(N, K) :- atom_concat('$pp@:', N, K).
pp_lang_builtin(N) :- memberchk(N, ['__LINE__', '__FILE__', '__FILE_NAME__', '__DATE__', '__TIME__', '__COUNTER__', '__INCLUDE_LEVEL__', '__TIMESTAMP__', '__BASE_FILE__']), !, \+ pp_cmdline(N, def(_, _)).   % one that the command line defined is the command line's (1.6.166)
pp_lang_builtin(N) :- ( sub_atom(N, 0, _, _, '__STDC') ; N == '__cplusplus' ; sub_atom(N, 0, _, _, '__cpp') ), catch(pp_defined(N), _, fail), pp_compiler_defined(N), !.
%% ... ONE THAT THE COMPILER PREDEFINES (1.6.166; clang's isLanguageDefinedBuiltin, a macro written in its builtin file): a name
%% of that shape that a library header's table or the command line defined is no builtin macro -- `#undef __STDC_WANT_LIB_EXT1__'
%% after a header that defines it (Apple's <sys/cdefs.h>), `#undef __cpp_lib_foo' after its header and `#undef __STDC_CMD__'
%% under -D__STDC_CMD__ were each `undefining builtin macro', where clang says nothing
pp_compiler_defined(N) :- \+ pp_cmdline(N, def(_, _)), catch(pp_predef_macro(N, _, _), _, fail).
%% ... AND THE COMMAND LINE'S OWN -D OR -U OF ONE IS SAID AT ITS LINE THERE (1.6.166; clang reads the options as the lines of
%% its `<command line>' buffer): `-D__STDC_HOSTED__=0' is `<command line>:N: warning: redefining builtin macro', a -U of one
%% `undefining builtin macro', N the option's place among the -D and -U options, before the file's own words -- it said nothing
%% ... AND A NAME THAT IT DEFINES AGAIN WITH OTHER PARAMETERS OR ANOTHER BODY (1.6.167) is `<command line>:N: warning: 'M' macro
%% redefined [-Wmacro-redefined]' with the note at the earlier -D's line, a -U between them making none, each in the options'
%% order with the builtin macros' words -- `-DN=1 -DN=2' said nothing, and `-DN -DN=1', one definition twice, says none
pp_cmdline_warns :- ( nb_current('$pp_cmdline_ops', Os) -> true ; Os = [] ), pp_cmdline_walk(Os, [], Cs),
    ( Cs == [] -> true ; ( nb_current('$pp_warnings', Ws) -> true ; Ws = [] ), reverse(Cs, Rs), append(Ws, Rs, Ws1), nb_setval('$pp_warnings', Ws1) ).   % the list is the newest first: these are the oldest
pp_cmdline_walk([], _, []).
pp_cmdline_walk([op(I, N, undef)|Os], Ds, Cs) :- !, ( pp_builtin_shape(N) -> Cs = [warning('<command line>', I, 'undefining builtin macro', ' [-Wbuiltin-macro-redefined]')|Cs1] ; Cs = Cs1 ),
    ( select(N-_, Ds, Ds1) -> true ; Ds1 = Ds ), pp_cmdline_walk(Os, [N-u|Ds1], Cs1).   % a name taken away: a -D of it after defines it afresh (1.6.179)
pp_cmdline_walk([op(I, N, define(def(Ps, B)))|Os], Ds, Cs) :-
    (   pp_builtin_shape(N) -> Cs = [warning('<command line>', I, 'redefining builtin macro', ' [-Wbuiltin-macro-redefined]')|Cs1]
    ;   memberchk(N-d(I0, Ps0, B0), Ds), \+ ( Ps0 == Ps, pp_body_norm(B0, X), pp_body_norm(B, Y), X == Y )
    ->  atomic_list_concat(['\'', N, '\' macro redefined'], M), Cs = [warning('<command line>', I, M, ' [-Wmacro-redefined]', note('<command line>', I0, 'previous definition is here'))|Cs1]
    ;   \+ memberchk(N-_, Ds), catch(pp_predef_macro(N, Ps0, B0), _, fail), \+ ( Ps0 == Ps, pp_body_norm(B0, X), pp_body_norm(B, Y), X == Y ), pp_predef_line(N, I0)   % A PREDEFINED ONE (1.6.179): `-D__SSE2__=5', its note at clang's `<built-in>' line (pp_predef_line/2)
    ->  atomic_list_concat(['\'', N, '\' macro redefined'], M), Cs = [warning('<command line>', I, M, ' [-Wmacro-redefined]', note('<built-in>', I0, 'previous definition is here'))|Cs1]
    ;   Cs = Cs1 ),
    ( select(N-_, Ds, Ds1) -> true ; Ds1 = Ds ), pp_cmdline_walk(Os, [N-d(I, Ps, B)|Ds1], Cs1).
pp_builtin_shape(N) :- memberchk(N, ['__LINE__', '__FILE__', '__FILE_NAME__', '__DATE__', '__TIME__', '__COUNTER__', '__INCLUDE_LEVEL__', '__TIMESTAMP__', '__BASE_FILE__']), !.
pp_builtin_shape(N) :- ( sub_atom(N, 0, _, _, '__STDC') ; N == '__cplusplus' ; sub_atom(N, 0, _, _, '__cpp') ), catch(pp_predef_macro(N, _, _), _, fail), !.
%% ... a body as its tokens stand apart: no white space at its ends, a run of it one space, a literal as written (a comment is
%% white space before the directive is read)
pp_body_norm(Cs, Ns) :- pp_ws(Cs, C1), pp_body_norm_(C1, Ns0), ( append(Ns1, [32], Ns0) -> Ns = Ns1 ; Ns = Ns0 ).
pp_body_norm_([], []).
pp_body_norm_([C|Cs], Ns) :- ( C =:= 32 ; C =:= 9 ), !, pp_ws(Cs, C1), ( C1 == [] -> Ns = [] ; Ns = [32|Ns1], pp_body_norm_(C1, Ns1) ).
pp_body_norm_([Q|Cs], [Q|Ns]) :- ( Q =:= 0'" ; Q =:= 0'' ), !, pp_body_lit(Cs, Q, Ns, Ns1, C1), pp_body_norm_(C1, Ns1).
pp_body_norm_([C|Cs], [C|Ns]) :- pp_body_norm_(Cs, Ns).
pp_body_lit([], _, Ns, Ns, []).
pp_body_lit([92, C|Cs], Q, [92, C|Ns], Ns1, R) :- !, pp_body_lit(Cs, Q, Ns, Ns1, R).
pp_body_lit([Q|Cs], Q, [Q|Ns], Ns, Cs) :- !.
pp_body_lit([C|Cs], Q, [C|Ns], Ns1, R) :- pp_body_lit(Cs, Q, Ns, Ns1, R).
pp_dir_extra(D, Rest, L) :- nb_getval('$pp_top', yes), pp_dir_tail(D, Rest, T0), pp_ws(T0, T), T = [_|_], pp_current_file(F), F \== none, !,
    ( nb_current('$pp_extra_said', S0) -> true ; S0 = [] ), nb_getval('$pp_gen', G), nb_setval('$pp_extra_said', [s(G, F, L)|S0]),
    pp_warn(F, L, ['extra tokens at end of #', D, ' directive'], ' [-Wextra-tokens]').
pp_dir_extra(_, _, _).
%% ... the #endif that ends a skipped group, where the line said none before: a header read again past its guard is not read by
%% clang at all ('$pp_extra_said', each line that said one)
pp_skip_end_extra(R, N) :- ( nb_getval('$pp_top', yes), pp_current_file(F), F \== none, nb_current('$pp_extra_said', S0), nb_getval('$pp_gen', G), memberchk(s(G, F, N), S0) -> true ; pp_dir_extra(endif, R, N) ).
pp_dir_tail(D, Rest, Rest) :- memberchk(D, [else, endif]), !.
pp_dir_tail(D, Rest, T) :- memberchk(D, [ifdef, ifndef, undef]), !, pp_ws(Rest, R1), pp_word(R1, W, T), W \== [].
pp_dir_tail(include_next, Rest, T) :- !, pp_dir_tail(include, Rest, T).   % ... and #include_next's and #line's (1.6.124): after the file's name
pp_dir_tail(line, Rest, T) :- !, pp_ws(Rest, R1), pp_word(R1, W, R2), W \== [], pp_ws(R2, [0'"|R4]), append(_, [0'"|T], R4), !.
pp_dir_tail(include, Rest, T) :- pp_ws(Rest, R1), ( R1 = [0'"|R2] -> append(_, [0'"|T], R2) ; R1 = [0'<|R2], append(_, [0'>|T], R2) ), !.
%% ... AN #include_next IN THE FILE ITSELF (1.6.124; clang's -Winclude-next-outside-header): `#include_next in primary source file;
%% will search from start of include path', before the words of its extra tokens
pp_next_outside(include_next, L) :- integer(L), ( L =:= 0 ; L >= 67108864 ), !.   % (a condition asked with no place, and a header's line in place, 1.6.218)
pp_next_outside(include_next, L) :- nb_getval('$pp_top', yes), nb_getval('$pp_stack', [F]), !, pp_warn(F, L, ['#include_next in primary source file; will search from start of include path'], ' [-Winclude-next-outside-header]').
pp_next_outside(include_next, L) :- nb_getval('$pp_top', yes), nb_getval('$pp_stack', [F, _|_]), atom(F), ccl_include_path(Ds), \+ ccl_dirs_after(Ds, F, none, _), !,   % ... AND IN A HEADER THAT NO DIRECTORY OF THE PATH GAVE (1.6.175; clang's -Winclude-next-absolute-path): one beside the file, which searches from the path's start
    pp_warn(F, L, ['#include_next in file found relative to primary source file or found by absolute path; will search from start of include path'], ' [-Winclude-next-absolute-path]').
pp_next_outside(_, _).
%% ... A WORD SAID WHILE A MACRO'S ARGUMENTS ARE READ (1.6.204), a directive's inside them or their count's, comes before the words of
%% the text from the macro's name on, as clang reads the whole call first: at(NameLine, Note) keeps the name's line for its place
pp_warn_note(F, L, Parts, Flag, Note0) :- atomic_list_concat(Parts, M), ( nb_current('$pp_warnings', Ws) -> true ; Ws = [] ), ( pp_in_args(L, KL) -> Note = at(KL, Note0) ; Note = Note0 ), nb_setval('$pp_warnings', [warning(F, L, M, Flag, Note)|Ws]).
pp_in_args(L, KL) :- nb_current('$pp_arg_macro', _-KL), integer(KL), KL < L.
pp_warn(F, L, Parts, Flag) :- pp_in_args(L, _), !, pp_warn_note(F, L, Parts, Flag, none).
pp_warn(F, L, Parts, Flag) :- atomic_list_concat(Parts, M), ( nb_current('$pp_warnings', Ws) -> true ; Ws = [] ), ( nb_current('$pp_prag_at', N), N \== off -> W = warning(F, L, M, Flag, scratch(N)) ; W = warning(F, L, M, Flag) ), nb_setval('$pp_warnings', [W|Ws]).   % ... one of a _Pragma's text with its place (pp_pragma_run/5)
%% CLANG'S WARNINGS OF THE FILE'S TEXT (1.6.124; clang's Lexer, its CharLiteralParser, StringLiteralParser and NumericLiteralParser):
%% a character constant of two, three or more than four characters, `multi-character character constant' (-Wmultichar; of four,
%% none), and past four `character constant too long for its type' after it; a backslash before a character that begins no escape,
%% `unknown escape sequence '\q'' (-Wunknown-escape-sequence), in a string or a character constant, before the constant's own
%% word; a decimal literal with no `u' that only an unsigned type holds, `integer literal is too large to be represented in a
%% signed integer type, interpreting as unsigned' (-Wimplicitly-unsigned-literal); `'/*' within block comment' (-Wcomment), a
%% `/*/' none, as clang has it; a trigraph outside a comment, `trigraph ignored' or, where phase 1 reads them (-std=c17),
%% `trigraph converted to '|' character' (-Wtrigraphs); and `backslash and newline separated by space'
%% (-Wbackslash-newline-escape). Each is a warning(File, Line, Words, Flag, lex(Column)) among the run's, which the driver says first on
%% its line (dr_pp_lex/2), so that a file with one is read again at each build, as one with a #warning is. They are the file's
%% own, not its headers': the literals of the lines that the top run reads as text (pp_lex_line/3, the preprocessor's tokens
%% keep a literal as written) -- a skipped group's and a directive's say none, as clang's raw lexing says none --, the numbers
%% of the run's tokens that the file's line shows as written (pp_big_warns/3, the reader's big(Atom)), and the comments, the
%% trigraphs and the line's end by a walk of the lines that hold one (pp_rawl/6), a skipped group's lines aside ('$pp_skipped',
%% pp_skip_note/2). Each was said by no word
pp_warn_lex(F, L, C, M, Flag) :- ( nb_current('$pp_warnings', Ws) -> true ; Ws = [] ), nb_setval('$pp_warnings', [warning(F, L, M, Flag, lex(C))|Ws]).   % with its column in the line (1.6.167), by which the driver finds the literal that a macro's argument is (dr_lit_macro_warns/5)
pp_skip_note(Ls, Rest) :- nb_getval('$pp_top', yes), nb_getval('$pp_stack', [_]), Ls = [line(A, _)|_], !, ( Rest = [line(B, _)|_] -> true ; B = 1000000000 ),
    ccl_log_add('$pp_skips', s(A, B)).
pp_skip_note(Ls, Rest) :- pp_own_entry(E), Ls = [line(A, _)|_], !, ( Rest = [line(B, _)|_] -> true ; B = 1000000000 ),   % an own header's, by its #include (1.6.196, pp_own_entry/1)
    nb_getval('$pp_hskipped', S0), nb_setval('$pp_hskipped', [hs(E, A, B)|S0]).
pp_skip_note(_, _).
%% THE ENTRY OF THE RUN WHOSE HEADER'S OWN LINES ARE RUN (1.6.196), not a file's that stands in place in it: the header's path, the lines
%% of the #includes that brought it, the program's file's first, and the groups that the run skipped in it ('$pp_hskipped'), for the words
%% that the driver says of the header's text (dr_own_text/1)
pp_own_entry(E) :- nb_current('$pp_own_text', yes), nb_getval('$pp_top', yes), nb_current('$pp_sent', E), E > 0, nb_getval('$pp_stack', [F|_]), atom_concat('$pp_spath:', E, K), nb_getval(K, P), P == F.
pp_own_entry_begin :- pp_own_entry(E), !, nb_getval('$pp_stack', [P|_]), nb_getval('$pp_own_chain', Ch0), findall(L, member(_-L, Ch0), Ls), reverse(Ls, Ch), nb_getval('$pp_own_ents', Es), reverse(Ch0, Ch1), nb_setval('$pp_own_ents', [o(E, P, Ch, Ch1)|Es]).
pp_own_entry_begin.
pp_lit_warns(A, T) :- nb_getval('$pp_top', yes), nb_getval('$pp_stack', [F]), ( pp_lit_held(A) -> true ; memberchk(tok(other, _, _), T) -> true ; memberchk(h(tok(other, _, _), _), T) ), !, pp_lit_toks(T, F).
pp_lit_warns(_, _).
pp_lit_held(A) :- atom(A), ( once(sub_atom(A, _, 1, _, '"')), nb_getval('$pp_stack', [F]), pp_bad_bytes(F) -> true ; atomic_list_concat(Bs, '\\', A), Bs = [_, _|_] -> true ; atomic_list_concat(Qs, '\'', A), Qs = [_, _, _|_] ).
%% ... and a string literal's of a file that holds bytes that are no UTF-8, 0xDC80 to 0xDCFF among its codes (1.6.218), asked once a file
pp_bad_bytes(F) :- atom_concat('$pp_bad:', F, K), ( nb_current(K, V) -> true ; ( read_file_to_codes(F, Cs), sort(Cs, Us), member(C, Us), C >= 0xDC80, C =< 0xDCFF -> V = yes ; V = no ), nb_setval(K, V) ), V == yes.
pp_lit_toks([], _).
pp_lit_toks([X, Y|Xs], F) :- pp_unwrap(X, tok(other, 0'\\, L), _), pp_unwrap(Y, tok(id, U, _), HS), \+ memberchk('$sp', HS), atom_codes(U, [C|Ds]), ( C =:= 0'u -> N = 4 ; C =:= 0'U, N = 8 ), !, pp_hex_run(Ds, 0, K),   % a universal character name that is none (1.6.220; clang's tryReadUCN, -Wunicode): `E(\u12)', `int \u;'
    ( K >= N -> ( length(Vs, N), append(Vs, _, Ds), pp_esc_value(Vs, 16, V), V >= 0xD800, V =< 0xDFFF -> pp_warn_top(L, ['invalid universal character'], error) ; true ) ; Xs = [Z|_], pp_unwrap(Z, tok(p, '{', _), _), Ds == [] -> true ; char_code(Uc, C), ( K =:= 0 -> atomic_list_concat(['\\', Uc, ' used with no following hex digits; treating as \'\\\' followed by identifier'], M) ; M = 'incomplete universal character name; treating as \'\\\' followed by identifier' ), pp_warn_top(L, [M], ' [-Wunicode]') ),
    pp_lit_toks(Xs, F).
pp_lit_toks([X|Xs], F) :- pp_unwrap(X, tok(other, A, L), _), atom(A), !, sub_atom(A, 0, 1, _, Q), ( Q == '"' -> M = 'missing terminating \'"\' character' ; M = 'missing terminating \' character' ), pp_lit_note(L, A, M, ' [-Winvalid-pp-token]'), pp_lit_toks(Xs, F).   % clang's lexer at a literal that no quote ends (1.6.196)
pp_lit_toks([X|Xs], F) :- pp_unwrap(X, T, _), ( T = tok(lit, A, L), atom(A), catch(pp_lit_words(A, Ws), _, fail) -> forall(member(lw(M, Fl, _), Ws), pp_lit_note(L, A, M, Fl)) ; true ), pp_lit_toks(Xs, F).
pp_hex_run([C|Cs], K0, K) :- pp_hexdig(C), !, K1 is K0 + 1, pp_hex_run(Cs, K1, K).
pp_hex_run(_, K, K).
%% A LITERAL'S WORDS, IN CLANG'S ORDER (1.6.196; clang's CharLiteralParser and StringLiteralParser, over ProcessCharEscape and
%% ProcessUCNEscape): lw(Words, Flag, Place), the Flag `error' an error's, the Place `esc' where clang's word has the escape's range, which
%% a macro's argument keeps its notes for, and `lit' where it has the literal's place alone (dr_lit_notes/3).
%% - An escape: one that begins none is `unknown escape sequence'; a value past the element -- eight bits a plain and a u8
%%   literal's, sixteen a u one's, thirty-two a U and an L one's -- `hex escape sequence out of range' or the octal one's
%%   (C 6.4.4.4/9, [lex.ccon]/8; 1.6.182); `\x' and `\u' with no digit, `\u12', `\x{}', `\o{9}', `\N' with no brace each in its words.
%% - A universal character name (C17 6.4.3/2, C23 6.4.4.5, [lex.charset]): a surrogate or a value past U+10FFFF is `invalid
%%   universal character'; below U+00A0, `$', `@' and ``' apart, `character 'A' cannot be specified by a universal character
%%   name', or `universal character name refers to a control character', below C23; C23 and C++ take them. They were taken at
%%   every level.
%% - A character constant: a character that its element does not hold, past U+007F in a plain or a u8 one and U+FFFF in a u one,
%%   is `character too large for enclosing character literal type' (`'é''); several in a prefixed one the error `wide character
%%   literals may not contain multiple characters', `Unicode character literals ...'; several in a plain one the word of -Wmultichar,
%%   none for four, and `character constant too long for its type' where an int does not hold them, leading NULs apart.
%%   `'\u0041'' was several characters, its four digits counted, and `L'ab'' the name L beside `'ab''.
pp_lit_words(A, Ws) :- atom_codes(A, Cs), pp_lit_prefix(Cs, Pre, Q, B0), \+ memberchk(0'R, Pre), once(( append(B, [Q], B0) ; B = B0 )),
    ( Pre == [0'u] -> Bits = 16 ; ( Pre == [0'U] ; Pre == [0'L] ) -> Bits = 32 ; Bits = 8 ), ( Q =:= 39 -> ( Bits =:= 8 -> Mx = 0x7F ; Bits =:= 16 -> Mx = 0xFFFF ; Mx = 0x10FFFF ) ; Mx = none ),
    ( member(X9, B), X9 >= 0xDC80, X9 =< 0xDCFF -> ( Q =:= 39 -> K9 = character ; K9 = string ), atomic_list_concat(['illegal character encoding in ', K9, ' literal'], W9), ( Pre == [] -> E9 = ' [-Winvalid-source-encoding]' ; E9 = error ), Ws = [lw(W9, E9, lit)|Ws9] ; Ws = Ws9 ),   % bytes that are no UTF-8 (1.6.218)
    pp_lw_items(B, Bits, Mx, Ws0, Vs), ( Q =:= 39 -> pp_lw_chars(Pre, Vs, W0), ( memberchk(lw(_, error, _), Ws0) -> exclude(==(lw('character constant too long for its type', '', lit)), W0, W1) ; W1 = W0 ) ; W1 = [] ), append(Ws0, W1, Ws9).
pp_lw_items([], _, _, [], []).
pp_lw_items([92, C|R], Bits, Mx, Ws, [V|Vs]) :- memberchk(C, [0'u, 0'U, 0'N]), !, pp_lw_ucn(C, R, U, E, R1),
    ( E = [] -> pp_lw_ucn_ok(U, W1), ( W1 == [], integer(Mx), U > Mx -> W2 = [lw('character too large for enclosing character literal type', error, lit)] ; W2 = W1 ) ; W2 = E ),
    V = U, append(W2, Ws1, Ws), pp_lw_items(R1, Bits, Mx, Ws1, Vs).
pp_lw_items([92, C|R], Bits, Mx, Ws, [V|Vs]) :- !, pp_lw_esc(C, R, Bits, V, W1, R1), append(W1, Ws1, Ws), pp_lw_items(R1, Bits, Mx, Ws1, Vs).
pp_lw_items([C|R], Bits, Mx, Ws, [U|Vs]) :- C >= 0xDC80, C =< 0xDCFF, !, U is C - 0xDC00, pp_lw_items(R, Bits, Mx, Ws, Vs).   % ... a byte is its value
pp_lw_items([C|R], Bits, Mx, Ws, [U|Vs]) :- C >= 128, !, ( \+ ccl_text_chars, phrase(ccl_utf8_tail(C, U), R, R1) -> true ; U = C, R1 = R ),
    ( integer(Mx), U > Mx -> Ws = [lw('character too large for enclosing character literal type', error, lit)|Ws1] ; Ws = Ws1 ), pp_lw_items(R1, Bits, Mx, Ws1, Vs).
pp_lw_items([C|R], Bits, Mx, Ws, [C|Vs]) :- pp_lw_items(R, Bits, Mx, Ws, Vs).
%% ... the words of the constant's count of characters
pp_lw_chars(_, [], []) :- !.
pp_lw_chars(_, [_], []) :- !.
pp_lw_chars([], Vs, Ws) :- !, ( length(Vs, 4) -> Ws = [] ; Ws = [lw('multi-character character constant', ' [-Wmultichar]', lit)|Ws1], ( pp_lw_long(Vs, 0) -> Ws1 = [lw('character constant too long for its type', '', lit)] ; Ws1 = [] ) ).
pp_lw_chars(Pre, _, [lw(M, error, lit)]) :- ( Pre == [0'L] -> M = 'wide character literals may not contain multiple characters' ; M = 'Unicode character literals may not contain multiple characters' ).
pp_lw_long([V|Vs], A0) :- ( A0 >= 0x1000000 -> true ; A1 is ((A0 << 8) \/ (V /\ 255)) /\ 0xFFFFFFFF, pp_lw_long(Vs, A1) ).
%% ... an escape's value and words
pp_lw_esc(0'x, [0'{|R], Bits, V, Ws, R1) :- !, pp_lw_delim(R, 16, Bits, hex, V, Ws, R1).
pp_lw_esc(0'x, R, Bits, V, Ws, R1) :- !, pp_esc_digits(R, pp_hexdig, Ds, R1), ( Ds == [] -> V = 0, Ws = [lw('\\x used with no following hex digits', error, esc)] ; pp_esc_value(Ds, 16, V), pp_lw_range(V, Bits, hex, Ws) ).
pp_lw_esc(0'o, [0'{|R], Bits, V, Ws, R1) :- !, pp_lw_delim(R, 8, Bits, octal, V, Ws, R1).
pp_lw_esc(0'o, R, _, 0, [lw('expected \'{\' after \'\\o\' escape sequence', error, esc)], R) :- !.
pp_lw_esc(D, R, Bits, V, Ws, R1) :- pp_octal(D), !, pp_esc_take3([D|R], 3, Ds, R1), pp_esc_value(Ds, 8, V), pp_lw_range(V, Bits, octal, Ws).
pp_lw_esc(C, R, _, V, Ws, R) :- ( pp_esc_known(C) -> Ws = [], ( phrase(ccl_escape(V), [C]) -> true ; V = C ) ; V = C, C > 0 -> pp_esc_shown(C, Ch), atomic_list_concat(['unknown escape sequence \'\\', Ch, '\''], M), Ws = [lw(M, ' [-Wunknown-escape-sequence]', esc)] ; V = C, Ws = [] ).
%% ... the character as it is where it prints, a space too, and by its byte's hexadecimal digits where it does not (1.6.220; clang's ProcessCharEscape): `"\ "' and a tab after the backslash said nothing
pp_esc_shown(C, Ch) :- ( C >= 32, C < 127 -> char_code(Ch, C) ; ( C < 128 -> B = C ; C < 0x800 -> B is 0xC0 \/ (C >> 6) ; C < 0x10000 -> B is 0xE0 \/ (C >> 12) ; B is 0xF0 \/ (C >> 18) ), format(atom(H), '~16R', [B]), atom_concat(x, H, Ch) ).
pp_lw_range(V, Bits, K, Ws) :- ( V >= 1 << Bits -> atomic_list_concat([K, ' escape sequence out of range'], M), Ws = [lw(M, error, esc)] ; Ws = [] ).
pp_lw_delim(R, B, Bits, K, V, Ws, R1) :- ( once(append(Ds, [0'}|R0], R)) -> R1 = R0, E0 = [] ; Ds = R, R1 = [], E0 = [lw('expected \'}\'', error, esc)] ),
    (   Ds == [], E0 == [] -> V = 0, Ws = [lw('delimited escape sequence cannot be empty', error, esc)]
    ;   findall(lw(M, error, esc), ( member(C, Ds), \+ ( B =:= 16 -> pp_hexdig(C) ; pp_octal(C) ), char_code(Ch, C), atomic_list_concat(['invalid digit \'', Ch, '\' in escape sequence'], M) ), E1),
        ( E1 == [] -> pp_esc_value(Ds, B, V), ( E0 == [] -> pp_lw_range(V, Bits, K, Ws) ; Ws = E0 ) ; V = 0, append(E1, E0, Ws) ) ).
%% ... a universal character name's code point, or its errors
pp_lw_ucn(0'N, [0'{|R], U, E, R1) :- !, ( once(append(Ns, [0'}|R0], R)) -> R1 = R0 ; Ns = R, R1 = [] ),
    ( Ns \== [], catch(ccl_uname_value(Ns, U0), _, fail) -> U = U0, E = [] ; U = 0, atom_codes(NA, Ns), atomic_list_concat(['\'', NA, '\' is not a valid Unicode character name'], M), E = [lw(M, error, esc)] ).
pp_lw_ucn(0'N, R, 0, [lw('expected \'{\' after \'\\N\' escape sequence', error, esc)], R) :- !.
pp_lw_ucn(_, [0'{|R], U, E, R1) :- !, pp_lw_delim(R, 16, 32, hex, U, E, R1).
pp_lw_ucn(C, R, U, E, R1) :- ( C =:= 0'u -> N = 4 ; N = 8 ), pp_esc_hexn(N, R, Ds, R1), length(Ds, K),
    ( K =:= 0 -> U = 0, char_code(Ch, C), atomic_list_concat(['\\', Ch, ' used with no following hex digits'], M), E = [lw(M, error, esc)] ; K < N -> U = 0, E = [lw('incomplete universal character name', error, esc)] ; pp_esc_value(Ds, 16, U), E = [] ).
pp_esc_hexn(N, [C|R], [C|Ds], R1) :- N > 0, pp_hexdig(C), !, N1 is N - 1, pp_esc_hexn(N1, R, Ds, R1).
pp_esc_hexn(_, R, [], R).
pp_lw_ucn_ok(U, Ws) :-
    (   ( U >= 0xD800, U =< 0xDFFF ; U > 0x10FFFF ) -> Ws = [lw('invalid universal character', error, esc)]
    ;   U < 0xA0, \+ memberchk(U, [0x24, 0x40, 0x60]), \+ ccl_lang(cpp), \+ ccl_c_at_least(23)
    ->  ( U >= 0x20, U < 0x7F -> char_code(Ch, U), atomic_list_concat(['character \'', Ch, '\' cannot be specified by a universal character name'], M) ; M = 'universal character name refers to a control character' ), Ws = [lw(M, error, esc)]
    ;   Ws = [] ).
pp_esc_digits([C|R], G, [C|Ds], R1) :- call(G, C), !, pp_esc_digits(R, G, Ds, R1).
pp_esc_digits(R, _, [], R).
pp_esc_take3([C|R], N, [C|Ds], R1) :- N > 0, pp_octal(C), !, N1 is N - 1, pp_esc_take3(R, N1, Ds, R1).
pp_esc_take3(R, _, [], R).
pp_esc_value(Ds, B, V) :- foldl(pp_esc_digit(B), Ds, 0, V).
pp_esc_digit(B, C, V0, V) :- ( C >= 0'0, C =< 0'9 -> D is C - 0'0 ; C >= 0'a -> D is C - 0'a + 10 ; D is C - 0'A + 10 ), V is V0 * B + D.
pp_lit_note(L, S, M, Fl) :- ( nb_current('$pp_lits', Ls) -> true ; Ls = [] ), nb_setval('$pp_lits', [lit(L, S, M, Fl)|Ls]).   % each with its literal as written, for its place in its line (pp_text_warns/2)
pp_lit_prefix([Q|B], [], Q, B) :- ( Q =:= 34 ; Q =:= 39 ), !.
pp_lit_prefix([C|Cs], [C|Pre], Q, B) :- ( pp_ident_start(C) ; C =:= 0'8 ), pp_lit_prefix(Cs, Pre, Q, B).
%% ... the characters after a backslash that clang 23 takes with no word, in C and in C++: the standard's, GNU's \e, \E, \(, \{,
%% \[ and \%, and the heads of \N{...} and \o{...}
pp_esc_known(C) :- memberchk(C, [0'", 0'%, 0'', 0'(, 0'?, 0'E, 0'N, 0'U, 0'[, 92, 0'a, 0'b, 0'e, 0'f, 0'n, 0'o, 0'r, 0't, 0'u, 0'v, 0'x, 0'{]), !.
pp_esc_known(C) :- C >= 0'0, C =< 0'7.
pp_octal(C) :- C >= 0'0, C =< 0'7.
pp_hexdig(C) :- ( C >= 0'0, C =< 0'9 ; C >= 0'a, C =< 0'f ; C >= 0'A, C =< 0'F ), !.
%% ... the file's lines as they stand, read once more at the run's end: the literals' words by their place in the line -- a
%% literal's after its last character, as clang's Sema says it once the token is read --, the numbers and the walk; all said in
%% the order of their lines and columns
pp_text_warns(Path, Tokens) :- ( catch(pp_text_warns_(Path, Tokens), _, fail) -> true ; true ).
%% ... AND WHERE A DIRECTIVE'S ERROR ENDS THE RUN (1.6.196), the words of the lines to the directive's own, which clang said before it
pp_text_warns_to(Path, error(refusal(_, here(F, L)), _)) :- F == Path, integer(L), !, ( nb_current('$pp_warnings', Ws0) -> true ; Ws0 = [] ), nb_setval('$pp_warnings', []), pp_text_warns(Path, []),
    ( nb_current('$pp_warnings', Ws1) -> true ; Ws1 = [] ), findall(W, ( member(W, Ws1), arg(2, W, L1), L1 =< L ), Ws2), append(Ws2, Ws0, Ws), nb_setval('$pp_warnings', Ws).
pp_text_warns_to(_, _).
pp_text_warns_(Path, Tokens) :- read_file_to_codes(Path, Cs0), ( Cs0 = [65279|Cs1] -> true ; Cs1 = Cs0 ), ( memberchk(0, Cs1) -> pp_nuls_marked(Cs1, Cs2) ; Cs2 = Cs1 ), pp_line_ends(Cs2, Cs), atom_codes(A, Cs), atomic_list_concat(Phys, '\n', A),
    ( sort(Cs, Us), last(Us, Mx), Mx >= 0x80 -> nb_setval('$pp_rare', yes) ; nb_setval('$pp_rare', no) ),
    ( nb_current('$pp_lits', Ls0) -> reverse(Ls0, Ls) ; Ls = [] ), nb_setval('$pp_lits', []),
    findall(e(L, C1, M, Fl), ( member(lit(L, S, M, Fl), Ls), pp_text_col(Phys, L, S, C), ( Fl == ' [-Winvalid-pp-token]' -> C1 = C ; C1 = lit(C) ) ), E1),
    pp_big_warns(Tokens, Phys, E2),
    ( nb_current('$ccl_trigraphs', yes) -> Tri = yes ; Tri = no ), ( nb_current('$pp_skipped', Sk) -> true ; Sk = [] ),
    pp_rawl(Phys, 1, out, Tri, Sk, E3), append([E1, E2, E3], Es), Es \== [],
    findall(k(L, C, I)-e(C0, M, Fl), ( nth1(I, Es, e(L, C0, M, Fl)), ( C0 = lit(C) -> true ; C = C0 ) ), Ks0), keysort(Ks0, Ks), forall(member(k(L, _, _)-e(C0, M, Fl), Ks), pp_warn_lex(Path, L, C0, M, Fl)).   % a literal's column marked, lit(C): the driver reads its words again where a macro writes or takes it (1.6.196, dr_lit_macro_warns/5)
%% ... THE PROGRAM'S OWN HEADERS (1.6.196): the lines that each one's run skipped, '$pp_hsk', at its first #include, for the driver's walks of
%% its tokens (dr_header_words/2), and its power written with `^'; the words of its literals, its comments and its numbers are the
%% driver's (dr_own_text/1)
pp_header_warns :- nb_getval('$pp_sents', Es0), Es0 \== [], !, reverse(Es0, Es), nb_getval('$pp_hskipped', Ss), ( nb_current('$pp_skipped', Sk0) -> true ; Sk0 = [] ), nb_setval('$pp_hsk', []),
    pp_header_warns_(Es, [], Ss), nb_setval('$pp_skipped', Sk0).
pp_header_warns.
pp_header_warns_([], _, _).
pp_header_warns_([E|Es], Seen, Ss) :- atom_concat('$pp_spath:', E, KP), nb_getval(KP, P),
    (   memberchk(P, Seen) -> true
    ;   findall(s(A, B), member(hs(E, A, B), Ss), Sk), nb_getval('$pp_hsk', Hk), nb_setval('$pp_hsk', [P-Sk|Hk]), nb_setval('$pp_skipped', Sk), ( catch(pp_xor_warns(P), _, fail) -> true ; true ) ),
    pp_header_warns_(Es, [P|Seen], Ss).
%% `2 ^ 8' AND `10 ^ 3' THAT LOOK LIKE A POWER (1.6.193; clang's diagnoseXorMisusedAsPow, -Wxor-used-as-pow, a default warning): `result of
%% '2 ^ 8' is 10; did you mean '1 << 8' (256)?' and its note. The left operand is a decimal 2 or 10 as the file writes it, the right one a
%% decimal literal, with a sign or none; one of the two may be a macro's name whose body is the number, both not, and none stands in a
%% macro's argument, whose place is the macro's. The operands are read off the line's tokens: what stands before and after them
%% must not bind tighter than `^'. THE LINES AROUND ARE READ TOO (1.6.196): a pair at the line's first or last token, `int c =' and `2 ^ 16' on the next
%% line, and one over two lines, `2 ^' and `16', whose text the word gives with its line break, said nothing (pp_xor_around/4)
pp_xor_warns(Path) :- pp_source(Path, Lines), ( nb_current('$pp_skipped', Sk) -> true ; Sk = [] ),
    forall(( member(line(N, A), Lines), atom(A), N > 0, once(sub_atom(A, _, 1, _, '^')), \+ ( member(s(B, E), Sk), N >= B, N < E ) ), pp_xor_line(Path, Lines, N, A)).
pp_xor_line(Path, Lines, N, A) :- atom_codes(A, Cs), pp_ws(Cs, C1),
    (   C1 = [0'#|_] -> true
    ;   catch(ccl_lex_native(A, N, punct, c, Ts, []), _, fail) -> pp_xor_around(Lines, N, B0, F0), pp_xor_side(B0, 3, [], BTs, [], BCs), pp_xor_side(F0, -3, [], FTs, [], FCs),
        append([BTs, Ts, FTs], All), append([BCs, Cs, FCs], AllCs), pp_xor_toks(All, none, [], Path, N, Cs-AllCs)
    ;   true ).
%% ... the lines before a line, the nearest first, and those after it
pp_xor_around(Lines, N, Bs, Fs) :- append(Bs0, [line(N, _)|Fs], Lines), !, reverse(Bs0, Bs).
%% ... at least three tokens of them, and their text with its line breaks; a directive, and a line that the lexer does not take, end them
pp_xor_side([], _, Ts, Ts, Cs, Cs) :- !.
pp_xor_side(_, K, Ts, Ts, Cs, Cs) :- length(Ts, Len), Len >= abs(K), !.
pp_xor_side([line(L, A)|Ls], K, Ts0, Ts, Cs0, Cs) :- atom(A), atom_codes(A, C), pp_ws(C, C1), C1 \= [0'#|_], catch(ccl_lex_native(A, L, punct, c, T, []), _, fail), !,
    ( K > 0 -> append(T, Ts0, Ts1), append(C, [10|Cs0], Cs1) ; append(Ts0, T, Ts1), append(Cs0, [10|C], Cs1) ), pp_xor_side(Ls, K, Ts1, Ts, Cs1, Cs).
pp_xor_side(_, _, Ts, Ts, Cs, Cs).
pp_xor_toks([], _, _, _, _, _).
pp_xor_toks([T|Ts], P, St, F, N, Cs) :-
    ( T = tok(p, '(', _) -> ( P = tok(id, M, _), catch(pp_macro(M, Ps, _), _, fail), is_list(Ps) -> St1 = [mac|St] ; St1 = [par|St] ) ; T = tok(p, ')', _), St = [_|St2] -> St1 = St2 ; St1 = St ),
    ( Ts = [tok(p, '^', N)|R], P \== none, pp_xor_before(P), \+ memberchk(mac, St), once(pp_xor_word(T, R, W, Nt, Cs)) -> pp_warn_note(F, N, W, ' [-Wxor-used-as-pow]', note(F, N, Nt)) ; true ),
    pp_xor_toks(Ts, T, St1, F, N, Cs).
pp_xor_before(tok(p, X, _)) :- memberchk(X, ['(', ',', '=', '[', '{', '?', ':', ';', '|', '||', '&&', '+=', '-=', '*=', '/=', '%=', '&=', '|=', '^=', '<<=', '>>=']).
pp_xor_before(tok(K, W, _)) :- memberchk(K, [kw, id]), memberchk(W, [return, case]).
pp_xor_after([tok(p, X, _)|_]) :- memberchk(X, [')', ',', ']', '}', '?', ':', ';', '|', '||', '&&', '^']).
pp_xor_word(TL, R, W, Note, Cs) :- pp_xor_num(TL, LS, LV, LM), ( LV =:= 2 ; LV =:= 10 ),
    ( R = [tok(p, S, _), TR|R1], memberchk(S, ['-', '+']), TR = tok(num, _, _) -> Sg = S ; R = [TR|R1], Sg = '' ), pp_xor_num(TR, RS, RV0, RM), \+ ( LM == yes, RM == yes ), pp_xor_after(R1), RV0 =< 2147483647,
    ( Sg == '-' -> RV is -RV0 ; RV = RV0 ), atom_concat(Sg, RS, RT), pp_xor_text(Cs, LS, Sg, RS, Ex), XV is LV xor RV,
    (   LV =:= 2 -> RV >= 0, RV =< 64, atom_concat('0x2 ^ ', RT, Nx),
        (   RV < 31 -> PV is 1 << RV, W = ['result of \'', Ex, '\' is ', XV, '; did you mean \'1 << ', RT, '\' (', PV, ')?']
        ;   RV < 64 -> W = ['result of \'', Ex, '\' is ', XV, '; did you mean \'1LL << ', RT, '\'?']
        ;   W = ['result of \'', Ex, '\' is ', XV, '; did you mean exponentiation?'] )
    ;   atom_concat('0xA ^ ', RT, Nx), W = ['result of \'', Ex, '\' is ', XV, '; did you mean \'1e', RV, '\'?'] ),
    ( ( nb_current('$ccl_lang', cpp) ; catch(pp_defined(xor), _, fail) ) -> Tl = '\' or use \'xor\' instead of \'^\' to silence this warning' ; Tl = '\' to silence this warning' ), atomic_list_concat(['replace expression with \'', Nx, Tl], Note).
%% a decimal literal with no suffix, or an object-like macro of one
pp_xor_num(tok(num, Ds, _), S, V, no) :- pp_xor_dec(Ds, V), atom_codes(S, Ds).
pp_xor_num(tok(id, M, _), M, V, yes) :- catch(pp_macro(M, obj, [tok(K, B, _)]), _, fail), ( K == num -> pp_xor_dec(B, V) ; K == int, integer(B), V = B ).
pp_xor_dec(Ds, V) :- Ds = [D|T], length(Ds, Len), Len < 11, \+ ( D =:= 0'0, T \== [] ), \+ ( member(C, Ds), \+ ( C >= 0'0, C =< 0'9 ) ), number_codes(V, Ds).
%% the expression as the line writes it
pp_xor_text(Cs-All, LS, Sg, RS, Ex) :- atom_codes(LS, L), atom_codes(Sg, G), atom_codes(RS, R), ( pp_xor_find(Cs, 0' , L, G, R, E) -> true ; pp_xor_find(All, 0' , L, G, R, E) ), !, atom_codes(Ex, E).
pp_xor_find([C|Cs], P, L, G, R, E) :- ( \+ pp_ident_start(P), \+ ( P >= 0'0, P =< 0'9 ), append(L, T1, [C|Cs]), pp_xor_sp(T1, S1, [0'^|T2]), pp_xor_sp(T2, S2, T3), append(G, T4, T3), pp_xor_sp(T4, S3, T5), append(R, _, T5) -> append([L, S1, [0'^], S2, G, S3, R], E) ; pp_xor_find(Cs, C, L, G, R, E) ).
pp_xor_sp([C|T], [C|S], R) :- memberchk(C, [32, 9, 10]), !, pp_xor_sp(T, S, R).
pp_xor_sp(T, [], T).
pp_text_col(Phys, L, S, C) :- ( integer(L), nth1(L, Phys, Line), sub_atom(Line, B, Len, _, S) -> C is B + Len ; C = 0 ).
pp_big_warns(Tokens, Phys, Es) :- memberchk(tok(_, big(_), _), Tokens), !,
    findall(e(L, lit(C), M, Fl),
            ( append(_, [tok(K, big(A), L)|TR], Tokens), integer(L), \+ ( TR = [tok(id, Sx, L)|_], nb_current('$ccl_lang', cpp), sub_atom(Sx, 0, 1, _, '_') ),   % a user-defined literal's is its operator's to say (1.6.214)
              (   memberchk(K, [int, long, llong]), pp_big_unsigned(A) -> M = 'integer literal is too large to be represented in a signed integer type, interpreting as unsigned', Fl = ' [-Wimplicitly-unsigned-literal]'
              ;   memberchk(K, [int, uint, long, ulong, llong, ullong]), pp_big_past64(A) -> M = 'integer literal is too large to be represented in any integer type', Fl = error ),
              nth1(L, Phys, Line), pp_big_col(Line, A, C) ), Es).   % ... and one past 64 bits, clang's error (1.6.188, pp_big_past64/1)
pp_big_warns(_, _, []).
pp_big_unsigned(A) :- atom(A), \+ sub_atom(A, 0, 2, _, '0x'), atom_length(A, N), ( N =:= 19 -> A @>= '9223372036854775808' ; N =:= 20, A @=< '18446744073709551615' ).   % a decimal one, not a hexadecimal one of twenty characters, which a literal past 64 bits can be (1.6.188)
%% A LITERAL PAST 64 BITS (1.6.188; clang's NumericLiteralParser, `integer literal is too large to be represented in any integer
%% type', an error, its value then the low 64 bits as an unsigned long long): `0x1ffffffffffffffff' and `99999999999999999999'
%% were an __int128 with no word -- the reader's atom of a hexadecimal, octal or binary one is `0x' and its digits, no zero
%% before them; a decimal one its digits
pp_big_past64(A) :- atom(A), atom_length(A, N), ( sub_atom(A, 0, 2, _, '0x') -> N > 18 ; \+ sub_atom(A, 0, 1, _, '-'), ( N > 20 ; N =:= 20, A @> '18446744073709551615' ) ), !.
%% ... the column after the literal as the line writes it: a decimal one by its digits; a hexadecimal, binary or octal one, whose
%% atom is no spelling of the line, by the line's number that the lexer reads as the same value; a line that writes none, a
%% macro's use, none
pp_big_col(Line, A, C) :- \+ sub_atom(A, 0, 2, _, '0x'), sub_atom(Line, B, Len, _, A), !, C is B + Len.
pp_big_col(Line, A, C) :- sub_atom(A, 0, 2, _, '0x'), atom_codes(Line, Cs), pp_big_scan(Cs, 0, 0' , A, C), !.
pp_big_scan([D|R], I, P, A, C) :- D >= 0'0, D =< 0'9, \+ pp_ident_start(P), \+ ( P >= 0'0, P =< 0'9 ), P =\= 0'., !, pp_big_run([D|R], Run, Rest), length(Run, N), I1 is I + N,
    (   atom_codes(S, Run), catch(ccl_lex_atom(S, 0, [tok(_, big(A1), _)], []), _, fail), A1 == A -> C = I1
    ;   last(Run, P1), pp_big_scan(Rest, I1, P1, A, C) ).
pp_big_scan([X|R], I, _, A, C) :- I1 is I + 1, pp_big_scan(R, I1, X, A, C).
pp_big_run([X|R], [X|Run], Rest) :- ( pp_ident_start(X) ; X >= 0'0, X =< 0'9 ; X =:= 39 ), !, pp_big_run(R, Run, Rest).
pp_big_run(R, [], R).   % a decimal one by its length: the reader's atom of a hexadecimal one past 2^60 has eighteen characters at most, of an octal one twenty-two at least
%% ... a line is walked where it can hold one: a `/' and a `*', a `?', a backslash at its end, or a state that the line before
%% left -- a block comment (in), a line comment or a literal that a backslash continues (lc, str(Quote))
pp_rawl([], _, _, _, _, []).
pp_rawl([P, P2|Ps], N, St, Tri, Sk, Es) :- sub_atom(P2, 0, 1, _, '/'), pp_split_end(P, Cs, C), pp_rawc(Cs, St, in, Tri, 0, _, []), !,   % A BLOCK COMMENT'S END THAT A BACKSLASH SPLITS (1.6.196; clang's isEndOfBlockCommentWithEscapedNewLine): `*\' and a `/' on the next line end it, with this word at the star's line; the walk held the comment open and said its `/*' words
    ( \+ ( member(s(A, B), Sk), N >= A, N < B ) -> Es = [e(N, C, 'escaped newline between */ characters at block comment end', ' [-Wcomment]')|Es1] ; Es = Es1 ),
    N1 is N + 1, sub_atom(P2, 1, _, 0, P3), atom_concat(' ', P3, P4), pp_rawl([P4|Ps], N1, out, Tri, Sk, Es1).
pp_rawl([P|Ps], N, St, Tri, Sk, Es) :- atom_codes(P, Cs),
    (   pp_rawl_need(St, P, Cs) -> length(Cs, Len), pp_rawc(Cs, St, St1, Tri, Len, Ms1, []), ( St == out, Ms1 \== [], once(append(Bl, [35|_], Cs)), pp_all_blank(Bl) -> exclude(pp_homoglyph_word, Ms1, Ms) ; Ms = Ms1 ),   % a directive's names say no look-alike (1.6.218)
        ( Ms \== [], \+ ( member(s(A, B), Sk), N >= A, N < B ) -> findall(e(N, C, M, Fl), member(m(C, M, Fl), Ms), E0), append(E0, Es1, Es) ; Es = Es1 )
    ;   St1 = St, Es = Es1 ),
    N1 is N + 1, pp_rawl(Ps, N1, St1, Tri, Sk, Es1).
pp_homoglyph_word(m(_, _, Fl)) :- memberchk(Fl, [' [-Wunicode-homoglyph]', ' [-Wunicode-zero-width]']).
pp_split_end(P, Cs, C) :- pp_ends_backslash(P), atom_codes(P, Cs0), append(Cs, [92|Bl], Cs0), pp_all_blank(Bl), last(Cs, 42), length(Cs, C).
pp_rawl_need(in, _, Cs) :- !, memberchk(47, Cs).
pp_rawl_need(out, P, Cs) :- !, ( nb_current('$pp_rare', yes), member(X, Cs), X >= 0x80 -> true ; memberchk(47, Cs), memberchk(42, Cs) -> true ; memberchk(63, Cs) -> true ; memberchk(39, Cs), sub_atom(P, _, 2, _, '\'\'') -> true ; nb_current('$ccl_lang', cpp), sub_atom(P, _, 2, _, 'R"') -> true ; pp_ends_backslash(P) ).
pp_rawl_need(_, _, _).
%% THE CHARACTERS PAST ASCII THAT THE EYE TAKES FOR ANOTHER (1.6.218; clang's maybeDiagnoseUTF8Homoglyph and its lexer's white space), and a
%% null character (0xDC00 here): white space of Unicode between the tokens, a character of an identifier that looks like a punctuator or like
%% nothing -- C11's identifiers take them, C23's and C++'s two alone --, each a default word at its place. None was said
pp_nuls_marked([], []).
pp_nuls_marked([C|Cs], [U|Us]) :- ( C =:= 0 -> U = 0xDC00 ; U = C ), pp_nuls_marked(Cs, Us).
pp_rare_char(0xDC00, 'null character ignored', ' [-Wnull-character]') :- !.
pp_rare_char(C, 'treating Unicode character as whitespace', ' [-Wunicode-whitespace]') :- pp_uspace(C), !.
pp_rare_char(C, W, Fl) :- ( pp_invisible(C) -> true ; pp_looks_like(C, S) ), catch(ccl_id_cp(more, C), _, fail), dr_hex4(C, H),
    (   nonvar(S) -> atomic_list_concat(['treating Unicode character <U+', H, '> as an identifier character rather than as \'', S, '\' symbol'], W), Fl = ' [-Wunicode-homoglyph]'
    ;   atomic_list_concat(['identifier contains Unicode character <U+', H, '> that is invisible in some environments'], W), Fl = ' [-Wunicode-zero-width]' ).
pp_invisible(C) :- ( C >= 0x2060, C =< 0x2064 ; memberchk(C, [0xAD, 0x200B, 0x200C, 0x200D, 0xFEFF]) ), !.
pp_looks_like(0x1C3, '!') :- !.
pp_looks_like(0x37E, ';') :- !.
pp_looks_like(0xA789, ':') :- !.
pp_looks_like(C, S) :- C >= 0xFF01, C =< 0xFF5E, D is C - 0xFEE0, char_code(S, D), \+ ( D >= 0'0, D =< 0'9 ; D >= 0'A, D =< 0'Z ; D >= 0'a, D =< 0'z ; memberchk(D, [34, 39, 0'_, 0'`]) ).
pp_rawc([], St, St1, _, _, Ms, Ms) :- !, ( ( St == in ; St = raw(_) ) -> St1 = St ; St1 = out ).
pp_rawc([92|R], St, St, _, Len, Ms, Ms0) :- St \== in, St \= raw(_), pp_all_blank(R), !,
    ( R == [], St == lc, nb_current('$dr_wextra', yes), wx_on(comment) -> Ms = [m(Len, 'multi-line // comment', ' [-Wcomment]')|Ms0]   % a line comment that goes on, where a flag asks (1.6.214)
    ; R == [] -> Ms = Ms0 ; length(R, N), C is Len - N, Ms = [m(C, 'backslash and newline separated by space', ' [-Wbackslash-newline-escape]')|Ms0] ).
pp_rawc(Cs, out, St1, Tri, Len, Ms, Ms0) :- !, pp_rawc_out(Cs, St1, Tri, Len, Ms, Ms0).
pp_rawc(Cs, in, St1, Tri, Len, Ms, Ms0) :- !, pp_rawc_in(Cs, St1, Tri, Len, Ms, Ms0).
pp_rawc(Cs, raw(Cl), St1, Tri, Len, Ms, Ms0) :- !, ( once(( append(_, T0, Cs), append(Cl, R1, T0) )) -> pp_rawc(R1, out, St1, Tri, Len, Ms, Ms0) ; St1 = raw(Cl), Ms = Ms0 ).   % a raw string's lines to the one that ends it (1.6.196): `/*' in it is none
pp_rawc([_|R], lc, St1, Tri, Len, Ms, Ms0) :- !, pp_rawc(R, lc, St1, Tri, Len, Ms, Ms0).
pp_rawc(Cs, str(Q), St1, Tri, Len, Ms, Ms0) :- pp_rawc_str(Cs, Q, St1, Tri, Len, Ms, Ms0).
pp_all_blank([]).
pp_all_blank([C|R]) :- ( C =:= 32 ; C =:= 9 ), pp_all_blank(R).
pp_rawc_out([47, 47|R], St1, Tri, Len, Ms, Ms0) :- !, pp_rawc(R, lc, St1, Tri, Len, Ms, Ms0).
pp_rawc_out([47, 42|R], St1, Tri, Len, Ms, Ms0) :- !, ( R = [47|R1] -> true ; R1 = R ), pp_rawc(R1, in, St1, Tri, Len, Ms, Ms0).   % `/*/' opens one and does not close it
pp_rawc_out([0'R, 34|R], St1, Tri, Len, Ms, Ms0) :- nb_current('$ccl_lang', cpp), !,   % C++'s raw string, to its end on the line: no escape and no trigraph in it
    ( once(append(D, [40|B], R)) -> append([41|D], [34], Close), pp_rawc(B, raw(Close), St1, Tri, Len, Ms, Ms0) ; pp_rawc([], out, St1, Tri, Len, Ms, Ms0) ).
pp_rawc_out([39, 39|R], St1, Tri, Len, Ms, Ms0) :- !, length(R, N), C is Len - N, Ms = [m(C, 'empty character constant', ' [-Winvalid-pp-token]')|Ms1], pp_rawc(R, out, St1, Tri, Len, Ms1, Ms0).   % clang's lexer at a constant of no character, wherever the line is lexed: an argument that a macro drops, a #define's body (1.6.196)
pp_rawc_out([Q|R], St1, Tri, Len, Ms9, Ms0) :- ( Q =:= 34 ; Q =:= 39 ), !, ( nb_current('$pp_rare', yes), append(B, [Q|R2], R), memberchk(0xDC00, B) -> length(R2, N), Col is Len - N, ( Q =:= 34 -> K = string ; K = char ), atomic_list_concat(['null character(s) preserved in ', K, ' literal'], NW), Ms9 = [m(Col, NW, ' [-Wnull-character]')|Ms] ; Ms9 = Ms ), pp_rawc(R, str(Q), St1, Tri, Len, Ms, Ms0).
pp_rawc_out([63, 63, C|R], St1, Tri, Len, Ms, Ms0) :- pp_trigraph(C, M), !, pp_tri_say(Tri, M, C, R, R1, Len, Ms, Ms1), pp_rawc(R1, out, St1, Tri, Len, Ms1, Ms0).
pp_rawc_out([C|R], St1, Tri, Len, Ms, Ms0) :- ( C >= 0x80, pp_rare_char(C, W, Fl) -> length(R, N), Col is Len - N, Ms = [m(Col, W, Fl)|Ms1] ; Ms = Ms1 ), pp_rawc(R, out, St1, Tri, Len, Ms1, Ms0).
pp_rawc_in([42, 47|R], St1, Tri, Len, Ms, Ms0) :- !, pp_rawc(R, out, St1, Tri, Len, Ms, Ms0).
pp_rawc_in([47, 42|R], St1, Tri, Len, [m(C, '\'/*\' within block comment', ' [-Wcomment]')|Ms], Ms0) :- \+ R = [47|_], !, length(R, N), C is Len - N, pp_rawc([42|R], in, St1, Tri, Len, Ms, Ms0).   % a `/*/' ends the comment with no word
pp_rawc_in([_|R], St1, Tri, Len, Ms, Ms0) :- pp_rawc(R, in, St1, Tri, Len, Ms, Ms0).
pp_rawc_str([92, _|R], Q, St1, Tri, Len, Ms, Ms0) :- !, pp_rawc(R, str(Q), St1, Tri, Len, Ms, Ms0).
pp_rawc_str([Q|R], Q, St1, Tri, Len, Ms, Ms0) :- !, pp_rawc(R, out, St1, Tri, Len, Ms, Ms0).
pp_rawc_str([63, 63, C|R], Q, St1, Tri, Len, Ms, Ms0) :- pp_trigraph(C, M), !, pp_tri_say(Tri, M, C, R, R1, Len, Ms, Ms1), pp_rawc(R1, str(Q), St1, Tri, Len, Ms1, Ms0).
pp_rawc_str([_|R], Q, St1, Tri, Len, Ms, Ms0) :- pp_rawc(R, str(Q), St1, Tri, Len, Ms, Ms0).
pp_tri_say(yes, M, _, R, [M|R], Len, [m(Col, Msg, ' [-Wtrigraphs]')|Ms], Ms) :- !, length(R, N), Col is Len - N, char_code(Ch, M), atomic_list_concat(['trigraph converted to \'', Ch, '\' character'], Msg).
pp_tri_say(_, _, C, R, [C|R], Len, [m(Col, 'trigraph ignored', ' [-Wtrigraphs]')|Ms], Ms) :- length(R, N), Col is Len - N.
%% ... AND ACROSS THE PROGRAM'S OWN HEADER (1.6.104): a cap that the header leaves changed is its includer's, and clang's warning `the
%% current #pragma pack alignment value is modified in the included file [-Wpragma-pack]' at the #include's line. Since 1.6.196 the
%% header's tokens stand at its #include (pp_stream_include/5), where the walk of the caps goes through them (ccl_pack_walk/6)
%% ... AT EACH DEPTH: `#include "h0.h"' in a header of the program's, h0.h's push left open, is said there too, at that header's line,
%% before the file's own (clang asks at each file's end, Sema's diagLeaveFile); only the file's was
pp_pack_left(P0, L) :- ( nb_current('$pp_packst', P1) -> true ; P1 = pk(none, []) ),
        ( P1 == P0 -> true ; P0 = pk(C0, _), P1 = pk(C1, _), C0 == C1 -> true   % the value alone, as clang compares it: a push that sets nothing is no change (1.6.159)
        ; pp_current_file(F), W = ['the current #pragma pack alignment value is modified in the included file'],
          ( nb_current('$pp_pack_at', at(NF, NL)) -> true ; NF = none, NL = none ),   % no place where the header popped to the target's value, as clang's note has none (1.6.196)
          pp_warn_note(F, L, W, ' [-Wpragma-pack]', note(NF, NL, 'previous \'#pragma pack\' directive that modifies alignment is here')) ).
%% in the user's file a directive is kept as the token the reader has always read
%% -E's -dD AND -dI (1.6.214; clang's PrintPPOutputPPCallbacks): the #define and #undef lines of the file and of its headers stand in the text at
%% their places, a macro's as -dM writes it, and under -dI each #include with clang's comment; they were refused by name
pp_dd(W, Rest, L, [tok(pragma, line(A), L)|Out], Out) :- nb_current('$pp_dd', Fs), is_list(Fs), pp_dd_line(W, Rest, Fs, Cs), !, atom_codes(A, Cs).
pp_dd(_, _, _, Out, Out).
pp_dd_line(define, Rest, Fs, Cs) :- !, memberchk(defs, Fs), pp_ws(Rest, R1), pp_word(R1, W, _), W \== [], atom_codes(N, W), pp_dump_line(N, Cs0), append(Cs, [10], Cs0).
pp_dd_line(undef, Rest, Fs, Cs) :- !, memberchk(defs, Fs), pp_ws(Rest, R1), pp_word(R1, W, _), W \== [], append("#undef ", W, Cs).
pp_dd_line(I, Rest, Fs, Cs) :- memberchk(incs, Fs), pp_ws(Rest, R1), ( pp_inc_name(R1, S) -> true ; pp_computed_codes(R1, R2), pp_inc_name(R2, S) ), ( S = system(N) -> Q = '<', E = '>' ; S = local(N), Q = '"', E = '"' ),
    atomic_list_concat(['#', I, ' ', Q, N, E, ' /* clang -E -dI */'], A), atom_codes(A, Cs).
%% ... the predefined macros ahead of the text, in the order of clang's <built-in> buffer (ccl_predef_rank/3), then the command line's -D's
%% and -U's in theirs
pp_dd_predef(Codes) :- pp_arch(A), pp_predef_cands(Ps0), sort(Ps0, Ps), ( catch(ensure_loaded(library(ccl_predeforder)), _, fail) -> true ; true ),
    findall(R-L, ( member(N, Ps), atom(N), N \== '__FLT_EVAL_METHOD__', catch(pp_predef_macro(N, Qs, B), _, fail), ( catch(ccl_predef_rank(A, N, R0), _, fail) -> R = R0 ; R = 100000 ), pp_dump_text(N, Qs, B, L) ), RLs0), keysort(RLs0, RLs),
    findall(L, ( member(_-L, RLs) ; nb_current('$pp_cmdline_ops', Os), member(op(_, N, K), Os), ( K = define(def(Qs, B)) -> pp_dump_text(N, Qs, B, L) ; atom_codes(N, NC), append(["#undef ", NC, "\n"], L) ) ), Ls), append(Ls, Codes).
pp_pass(Body, L, Ls, Out0, Out) :- ( nb_getval('$pp_top', yes), \+ pp_mid_item(Ls) -> atom_codes(Text, [35|Body]), Out0 = [tok(pp, Text, L)|Out] ; Out0 = Out ).
%% A #define OR A #undef INSIDE AN ITEM IS NO TOKEN OF IT (1.6.218; C17 6.10/2, a directive is no part of the text): `enum { A, B', then
%% `#define B B', then `};' -- the idiom of glibc's and libuv's headers -- was `expected '= constant-expression' or end of enumerator
%% definition', and one between a parameter list's lines, a member's declarators or an expression's `could not read this item': its token, which
%% the reader takes between two items, stood inside one. An item has begun where the run's depth holds a token since the last `;', `{' or `}',
%% or a parenthesis or a bracket is open; and a statement goes on where the next line begins with `else', a do's `while' or `catch'
pp_mid_item(_) :- \+ nb_current('$pp_spelled_out', yes), nb_current('$pp_depth', d(O, R, _)), ( R = [_|_] ; O = [X|_], ( X == p ; X == s ) ), !.
pp_mid_item(Ls) :- \+ nb_current('$pp_spelled_out', yes), nb_current('$pp_depth', d([_|_], _, _)), pp_next_word(Ls, W), memberchk(W, [else, while, catch]), !.
pp_next_word([line(_, d(_))|Ls], W) :- !, pp_next_word(Ls, W).
pp_next_word([line(_, A)|Ls], W) :- atom(A), atom_codes(A, Cs), pp_ws(Cs, C1), ( C1 == [] -> pp_next_word(Ls, W) ; C1 = [0'}|C2] -> pp_ws(C2, C3), pp_word(C3, W0, _), atom_codes(W, W0) ; pp_word(C1, W0, _), atom_codes(W, W0) ).
%% #cocolog ... #end in the user's file: the raw lines between, one token
pp_cocolog_block(Ls, L, Ls1, [tok(cocolog, Text, L)|Out], Out) :-
    pp_block_end(Ls, L, EndN, Ls1), pp_current_file(F), pp_raw_lines(F, Raw), From is L + 1, To is EndN - 1,
    pp_raw_slice(Raw, 1, From, To, Cs), atom_codes(Text, Cs).
pp_block_end([], L, E, []) :- E is L + 1000000.
pp_block_end([line(N, A)|Ls], L, EndN, Ls1) :-
    (   pp_directive_line(A, Body), pp_ws(Body, B1), pp_word(B1, W, _), atom_codes(end, W) -> EndN = N, Ls1 = Ls
    ;   pp_block_end(Ls, L, EndN, Ls1) ).
pp_raw_lines(F, Raw) :- pp_read_text(F, Codes), atom_codes(A, Codes), atomic_list_concat(Raw, '\n', A).
pp_raw_slice([], _, _, _, []).
pp_raw_slice([R|Rs], N, From, To, Cs) :-
    N1 is N + 1,
    (   N >= From, N =< To -> atom_codes(R, C1), append(C1, [10|C2], Cs), pp_raw_slice(Rs, N1, From, To, C2)
    ;   N > To -> Cs = []
    ;   pp_raw_slice(Rs, N1, From, To, Cs) ).
pp_do_line(Rest, L) :- pp_ws(Rest, R0), ( R0 = [D|_], pp_digits([D]) -> C1 = R0 ; pp_line_expand(R0, L, C1) ), pp_word(C1, W, R1), pp_do_line(line, W, R1, L).
pp_line_expand(R0, L, C1) :- pp_lex_body(R0, Ts0), pp_reline_all(Ts0, L, Ts), pp_expand_all(Ts, Es), pp_spell_all(Es, Cs), pp_ws(Cs, C1).
%% THE NUMBER, THE NAME AND THE FLAGS OF A #line AND OF A LINEMARKER ARE CHECKED (1.6.204; C17 6.10.4, clang's GetLineValue,
%% HandleLineDirective, HandleDigitDirective and ReadLineMarkerFlags): `#line 0x10' and `# 5u "f.c"' were taken as `requires a positive
%% integer argument', a name that is no string, a flag that is none and a 2 that leaves no file were taken with no word. A directive in
%% error maps no line; a number that a zero leads is decimal, with its warning
pp_do_line(K, W, R1, L) :- ( pp_line_refusal(K, W, R1, L, M) -> pp_dir_refuse(L, [M]) ; pp_do_line(W, R1, L) ).
pp_line_refusal(line, W, _, _, '#line directive requires a positive integer argument') :- \+ ( W = [C|_], pp_digits([C]) ), !.
pp_line_refusal(K, W, R, L, M) :- pp_line_k(K, A, B, _), ( ( \+ pp_digits(W) ; R = [0'.|_] ) -> atomic_list_concat([A, ' directive requires a simple digit sequence'], M)
    ;   number_codes(N, W), ( N > 0xFFFFFFFF -> atomic_list_concat([B, ' directive requires a positive integer argument'], M) ; W = [0'0|_], N > 0, pp_says(F), pp_warn(F, L, [A, ' directive interprets number as decimal, not octal'], ''), fail ) ), !.
pp_line_refusal(K, _, R, L, M) :- pp_line_k(K, _, _, B), pp_ws(R, R1), R1 \== [], ( R1 = [0'"|R2] -> \+ memberchk(0'", R2), ( pp_says(F) -> pp_open_warn(F, L, 0'") ; true ) ; true ), !, atomic_list_concat(['invalid filename for ', B, ' directive'], M).
pp_line_refusal(mark, _, R, _, M) :- pp_ws(R, [0'"|R1]), append(_, [0'"|R2], R1), !, pp_ws(R2, Fl), Fl \== [], pp_current_file(F), ( nb_current('$pp_lm_open', Os) -> true ; Os = [] ), pp_mark_flags(Fl, none, Os, F, M).
pp_line_k(line, '#line', '#line', '#line').
pp_line_k(mark, 'GNU line marker', 'line marker', 'line marker').
%% ... the flags: 1 enters a file or 2 leaves one, then 3, then 4
pp_mark_flags(Fl, P, Os, F, M) :- pp_ws(Fl, F1), ( F1 == [] -> !, fail ; pp_word(F1, W, R), ( W \== [], pp_digits(W) -> number_codes(N, W) ; N = 0 ),
    (   P == none, N =:= 1 -> nb_setval('$pp_lm_open', [F|Os]), pp_mark_flags(R, 2, Os, F, M)
    ;   P == none, N =:= 2 -> ( select(F, Os, Os1) -> nb_setval('$pp_lm_open', Os1), pp_mark_flags(R, 2, Os1, F, M) ; M = 'invalid line marker flag \'2\': cannot pop empty include stack' )
    ;   ( P == none ; P == 2 ), N =:= 3 -> pp_mark_flags(R, 3, Os, F, M)
    ;   P == 3, N =:= 4 -> pp_mark_flags(R, 4, Os, F, M)
    ;   M = 'invalid flag line marker directive' ) ).
pp_do_line(W, R, L) :- W \== [], number_codes(N, W), pp_current_file(F0), nb_getval('$pp_linemap', M0),
    ( memberchk(F0-lm(_, FOld), M0) -> true ; FOld = F0 ),
    pp_ws(R, R1), ( R1 = [34|R2], append(NCs, [34|R3], R2) -> atom_codes(FN, NCs), pp_line_flags(R3, Fl) ; FN = FOld, Fl = [] ),
    D is N - (L + 1), ( select(F0-_, M0, M1) -> true ; M1 = M0 ), nb_setval('$pp_linemap', [F0-lm(D, FN)|M1]),
    From is L + 1, ( memberchk(3, Fl) -> Sys = yes ; Sys = no ), pp_sys_seg(F0, From, Sys),   % a linemarker's flag 3, a system header's lines (1.6.177, ccl_sys_place/2)
    From is L + 1, ( nb_current('$pp_linesegs', S0) -> true ; S0 = [] ), pp_seg_top(Top), nb_setval('$pp_linesegs', [F0-seg(From, D, FN, Top)|S0]), !.   % each mapping from its line on, the newest first, with its read's top file: the diagnostics' places and the doors' (ccl_presumed/4, 1.6.161, 1.6.162)
pp_do_line(_, _, _).
%% A LINEMARKER'S FLAGS (1.6.177; GNU's `# N "F" 1 3', clang's PPDirectives): the numbers after the name; 3, a system header's
%% lines, whose warnings are not said until the next marker of the file (ccl_sys_place/2). Flag 3 was read as nothing
pp_line_flags(Cs, [N|Ns]) :- pp_ws(Cs, C1), pp_word(C1, W, R), W \== [], pp_digits(W), !, number_codes(N, W), pp_line_flags(R, Ns).
pp_line_flags(_, []).
%% ... AND `#pragma GCC system_header' and `#pragma clang system_header' (1.6.177; clang's PragmaSystemHeaderHandler): the rest of a
%% header is a system header's; in the file that the command names, clang's `#pragma system_header ignored in main file
%% [-Wpragma-system-header-outside-header]'. The pragma was taken with no word, and the header's warnings after it said
pp_system_header_pragma(L) :- pp_current_file(F), atom(F),
    ( pp_seg_top(T), T \== none, catch(absolute_file_name(F, A), _, fail), A == T -> pp_warn(F, L, ['#pragma system_header ignored in main file'], ' [-Wpragma-system-header-outside-header]')
    ; ( nb_current('$pp_prag_at', N), N \== off -> From = L ; From is L + 1 ), pp_sys_seg(F, From, yes) ).   % a _Pragma's from its own line on
pp_sys_seg(F, From, Sys) :- pp_seg_top(Top), ( nb_current('$pp_syssegs', S0) -> true ; S0 = [] ), nb_setval('$pp_syssegs', [F-sseg(From, Sys, Top)|S0]).
%% A PLACE AS #line GIVES IT (1.6.161; C17 6.10.4, clang's presumed location): the file and line that the last `#line N "F"',
%% `#line N' or GNU linemarker `# N "F"' above line L of file F gives -- `orig.c', 40 for the second line after `#line 40
%% "orig.c"' --; it fails where no mapping covers the line. EACH MAPPING STAYS WITH ITS READ'S TOP FILE (1.6.162): a read of
%% that file drops its old mappings (ccl_linesegs_drop/1) and no other run does, so that the lowering's words of a unit read
%% before another one keep their places -- each run of the preprocessor, a header's run too, emptied the list, and a C++
%% desugaring that read a header after the file lost the file's mappings. The driver's words (dr_place/2) and the doors'
%% error terms (ccl_presumed_error/2) read it, and a file that holds one is kept in no store (ccl_kb_linemapped/1)
ccl_presumed(F, L, PF, PL) :- integer(L), L > 0, atom(F), nb_current('$pp_linesegs', Ss), Ss \== [], catch(absolute_file_name(F, A), _, fail),
    member(F0-seg(From, D, FN, _), Ss), From =< L, catch(absolute_file_name(F0, A0), _, fail), A0 == A, !, PL is L + D, PF = FN.
pp_seg_top(T) :- nb_current('$ccl_src_file', T0), atom(T0), catch(absolute_file_name(T0, T), _, fail), !.
pp_seg_top(none).
ccl_linesegs_drop(File) :- nb_current('$pp_linesegs', Ss), Ss \== [], catch(absolute_file_name(File, A), _, fail), !,
    findall(S, ( member(S, Ss), \+ S = _-seg(_, _, _, A) ), Ks), nb_setval('$pp_linesegs', Ks).
ccl_linesegs_drop(_).
pp_ws([C|Cs], R) :- ( C =:= 32 ; C =:= 9 ; C =:= 12 ; C =:= 11 ), !, pp_ws(Cs, R).   % a form feed and a vertical tab too (1.6.218; C17 5.1.1.2/1.3, 6.4/3): `#include <stdio.h>' before a page's end had `extra tokens'
pp_ws(Cs, Cs).
%% A UNIVERSAL CHARACTER NAME IN A MACRO'S NAME is the character it names (C17 6.4.3, 6.4.2.1; 0.213), as the lexers read
%% one in an identifier (ccl_ucn//1): `#define caf\u00e9 1' named `caf' and was `café' nowhere
pp_word([92|Cs0], [U|W], R) :- phrase(ccl_ucn(U), Cs0, Cs), U >= 128, pp_wide_id(U), !, pp_word(Cs, W, R).
pp_word([C|Cs], [C|W], R) :- ( C >= 0'a, C =< 0'z ; C >= 0'A, C =< 0'Z ; C =:= 0'_ ; C >= 0'0, C =< 0'9 ; C =:= 0'$ ), !, pp_word(Cs, W, R).   % with `$' (0.210)
pp_word([C|Cs], [C|W], R) :- C >= 128, pp_wide_id(C), !, pp_word(Cs, W, R).   % a macro's name past ASCII (0.196), as the lexers take it at the level (0.221)
pp_word(Cs, [], Cs).
pp_wide_id(C) :- ( ccl_text_chars -> ccl_id_cp(more, C) ; true ).   % read in bytes, a byte past ASCII as before
%% #define NAME body | #define NAME(params) body -- function-like when `(' follows the name at once
pp_do_define(Rest) :-
    pp_ws(Rest, R1), pp_word(R1, W, R2), W \== [], atom_codes(N, W),
    (   R2 = [0'(|R3] -> pp_upto_close(R3, PCs, R4), pp_param_names(PCs, Ps), pp_define(N, Ps, R4)
    ;   pp_define(N, obj, R2) ).
pp_upto_close([0')|R], [], R) :- !.
pp_upto_close([C|Cs], [C|Ps], R) :- pp_upto_close(Cs, Ps, R).
pp_upto_close([], [], []).
pp_param_names(Cs, Ps) :- ccl_split(Cs, 0',, Parts), pp_param_names_(Parts, Ps).
pp_param_names_([], []).
pp_param_names_([P|Ps], Names) :-
    pp_ws(P, P1), pp_word(P1, W, R), pp_ws(R, R1), pp_param_names_(Ps, Ns),
    (   W == [], R1 = [0'., 0'., 0'.|_] -> Names = [va('__VA_ARGS__')|Ns]
    ;   W == [] -> Names = Ns
    ;   R1 = [0'., 0'., 0'.|_] -> atom_codes(A, W), Names = [va(A)|Ns]
    ;   atom_codes(A, W), Names = [A|Ns] ).
%% #include: the name as written, or through the macros; resolved on the
%% reader's path from the including file; once per #pragma once; a `.pl'
%% is a macro file, the reader's own: the directive is passed on as a token
pp_do_include(Rest, _, _, L, Out, Out) :- pp_ws(Rest, [C|R]), ( C == 0'" -> D = 0'" ; C == 0'<, D = 0'> ), R = [D|_], ( nb_getval('$pp_top', yes) ; pp_current_file(F), pp_e_top_file(F) ), !, pp_error_on(L, 'empty filename').   % (1.6.204)
pp_do_include(Rest, How, Body, L, Out0, Out) :-
    pp_ws(Rest, R1),
    (   pp_inc_name(R1, Spec0) -> Cmp0 = no
    ;   pp_computed_codes(R1, ECs), pp_inc_name(ECs, Spec0), Cmp0 = yes, pp_computed_extra(R1, ECs, L) ),
    !,
    pp_current_file(From), ( nb_current('$pp_regions', [_|_]), pp_says(From) -> pg_region_include(L, From) ; true ),
    ( How == next, \+ pp_primary_file(From) -> Spec1 = next(Spec0) ; ccl_angle_local(Spec0, From, Spec1) ),   % the program's own header that `<...>' finds in a user's directory, read as a quoted one (1.6.182)
    ( Cmp0 == yes -> pp_inc_chain(Ns) ; Ns = [] ), pp_inc_trailing(Spec0, L, Ns), ( pp_angle_beside(Spec1, From, L, Ns, Spec) -> Cmp = yes ; Spec = Spec1, ( How == next, Spec1 \= next(_) -> Cmp = yes ; Cmp = Cmp0 ) ),   % ... and one that only the file's own directory holds, after its error (1.6.187)
    ( nb_getval('$pp_top', yes), pp_spec_system(Spec) -> pp_ftm_at_include(Spec) ; true ),   % the program's configuration at each system #include (0.214, 0.215)
    (   ccl_resolve_include(Spec, From, Path)
    ->  pp_hier_note(Spec0, Spec, From, L, Path), pp_note_written(Spec, Path),   % the name that the #include writes, for --system-header-prefix (1.6.177, ccl_sys_prefix/1)
        ( nb_current('$pp_deps', DD), DD \== none -> pp_dep_path(Spec0, Spec, From, Path, DP), pp_dep_note(DP) ; true ),   % the files of -M and its kin (1.6.183)
        (   sub_atom(Path, _, 3, 0, '.pl') -> pp_inc_text(Cmp, Spec, Body, Text), Out0 = [tok(pp, Text, L)|Out]
        ;   nb_getval('$pp_top', yes), nb_current('$pp_top_lost', yes), ccl_own_header(Path) -> Out0 = Out   % past the file's own fatal error, where clang reads no more (1.6.218)
        ;   nb_getval('$pp_top', yes), pp_top_inner -> pp_splice_include(Path, L, Out0, Out)   % inside an item: its file's text in place (0.310)
        ;   Spec = local(_), pp_streaming, ccl_own_header(Path) -> pp_inc_text(Cmp, Spec, Body, Text), pp_stream_include(Path, L, Text, Out0, Out)   % the program's own header: its text in the run (1.6.196)
        ;   nb_getval('$pp_top', yes) -> pp_inc_text(Cmp, Spec, Body, Text), Out0 = [tok(pp, Text, L)|Out1],
                                        ( Spec = local(_), ccl_own_header(Path) -> pp_own_include(Path, L), Out1 = Out ; pp_lib_include(Spec, Path, L, Cmp, Out1, Out) )   % ... in the run that asks the feature-test macros, its directives alone (pp_ftm_find/1)
        ;   pp_once_in(Path) -> Out0 = Out
        ;   nb_setval('$pp_mt_line', L), pp_e_include(From, L, Path, Out0, Out) )   % ... the #include lines down to it noted (1.6.184; in a header's run too since 1.6.196, pp_miss_note/3)
    ;   ( Ns == [] -> true ; nb_setval('$pp_inc_macro', im(From, L, Ns)) ), fail   % the macro that writes a name that no directory holds, for clang's note (1.6.218, dr_inc_macro_note/2)
    ;   pp_streaming, ccl_rc_on, pp_missing_words(Spec0, From, fatal, M) -> pp_cut(From, L, M, Ns), Out0 = Out   % the program ends there, after the words of what stands before it (1.6.218)
    ;   nb_current('$pp_own_text', yes) -> pp_missing_words(Spec0, From, K, M), pp_own_stop(From), ( K == fatal -> throw(error(pp_fatal(M, here(From, L)), _)) ; throw(error(refusal(M, here(From, L)), _)) )   % nowhere, in the program's own header: the build stops at the header's line (1.6.170, pp_missing_words/4)
    ;   nb_getval('$pp_top', yes) -> ( catch(pp_missing_words(Spec0, From, fatal, _), _, fail) -> nb_setval('$pp_top_lost', yes) ; true ), pp_inc_text(Cmp, Spec, Body, Text), Out0 = [tok(pp, Text, L)|Out]      % nowhere: the reader says `missing'
    ;   pp_dep_missing(Spec0) -> Out0 = Out   % -MG: a file that no directory holds is a file that the build makes (1.6.183)
    ;   pp_e_top_file(From) -> pp_spec_name(Spec0, N), atomic_list_concat(['''', N, ''' file not found'], M), pp_e_stop(pp_fatal(L, M)), Out0 = Out   % -E: clang -E's error (1.6.24), and the text goes on (1.6.180)
    ;   nb_current('$pp_e_top', T), T \== none, atom(From) -> pp_missing_words(Spec0, From, K, M), ( nb_current('$pp_e_fatal', none) -> pp_own_stop(From) ; true ),   % -E: in the program's own header too, at its line (1.6.179)
        ( K == fatal -> pp_e_stop(error(pp_fatal(M, here(From, L)), _)) ; pp_e_stop(error(refusal(M, here(From, L)), _)) ), Out0 = Out
    ;   pp_miss_note(From, L, Spec0), pp_lib_missing(From, L, Spec0), Out0 = Out ).
%% AN #include WHOSE OPERAND IS NO NAME, AS WRITTEN OR AS ITS MACROS MAKE IT, IS REFUSED IN THE PROGRAM'S FILE (1.6.22; C17
%% 6.10.2/4): clang's `expected "FILENAME" or <FILENAME>' at its line, where it was dropped with no word and the program
%% failed at the header's first name -- `#include \"x.h\"', which a slip of a shell wrote. A header's own run
%% passes it over, as before
%% ... a `<' that nothing closes is `expected '>'' with its note, and a `"' the warning of the literal left open first (1.6.204)
pp_do_include(Rest, _, _, L, Out, Out) :- ( ( nb_getval('$pp_top', yes) ; pp_current_file(F), pp_e_top_file(F) ) -> pp_ws(Rest, R1),
    ( nb_getval('$pp_top', yes), ( R1 = [0'<|_] ; R1 \= [0'"|_], pp_computed_codes(R1, [0'<|_]) ) -> pp_angle_open(R1, L) ; ( R1 = [0'"|_] -> pp_warn_top(L, ['missing terminating \'"\' character'], ' [-Winvalid-pp-token]') ; true ), pp_error_on(L, 'expected "FILENAME" or <FILENAME>') ) ; true ).
pp_angle_open(R1, L) :- ccl_rc_on, pp_word_macro(R1, N, NF, NL), !, pp_current_file(F), pp_warn_note(F, L, ['expected \'>\''], error, notes([t(F, L, 'to match this \'<\''), t(NF, NL, N)])).
pp_angle_open(_, L) :- pp_dir_refuse(L, noted('expected \'>\'', 'to match this \'<\'')).
pp_word_macro(R1, NT, NF, NL) :- pp_word(R1, W, R2), W \== [], pp_ws(R2, []), atom_codes(N, W), catch(pp_macro_place(N, NF, NL), _, fail), atomic_list_concat(['expanded from macro \'', N, '\''], NT).
%% THE NOTES OF A COMPUTED NAME (1.6.218): the macros that its first token came through, the outermost first -- its hide set, turned
%% round --, and the line of clang's scratch space that holds a name in `<...>', which clang writes there, or one that `#' made
pp_inc_chain(Ns) :- nb_current('$pp_inc_first', K0-[h(T, HS)|_]), pp_macro_chain(HS, Ns0), Ns0 \== [], !,
    ( T = tok(p, '<', _) -> pp_scratch(1) ; true ), nb_getval('$pp_scratch', K), ( integer(K), integer(K0), K > K0 -> K1 is K + 1, append(Ns0, [t('<scratch space>', K1, 'expanded from here')], Ns) ; Ns = Ns0 ).
pp_inc_chain([]).
pp_macro_chain(HS0, Ns) :- pp_hs_names(HS0, HS), findall(N, ( member(N, HS), atom(N), \+ sub_atom(N, 0, 1, _, '$') ), [N1|Ms]), foldl(pp_inc_chain_, Ms, N1-[N1], _-Cs),
    findall(t(F, L, W), ( member(N, Cs), catch(pp_macro_place(N, F, L), _, fail), atomic_list_concat(['expanded from macro \'', N, '\''], W) ), Ns), !.
pp_macro_chain(_, []).
pp_inc_chain_(M, I-Cs0, M-Cs) :- ( pp_macro(M, _, B), memberchk(tok(id, I, _), B) -> Cs = [M|Cs0] ; append(Cs0, [M], Cs) ).   % a macro of M's body stands inside M, one of its argument before it
%% AN #include_next OF THE PROGRAM'S FILE ITSELF IS AN #include (1.6.218; clang's getIncludeNextStart, which gives no place to start
%% from there): it searches the file's own directory first, `#include_next "own.h"' beside own.h, which was no file to it
pp_primary_file(F) :- ( nb_getval('$pp_top', yes), nb_getval('$pp_stack', [_]) ; pp_e_top_file(F) ), !.
%% ... what stands past the name that a macro makes: clang's extra tokens, with the note of the macro (1.6.204)
pp_computed_extra(R1, ECs, L) :- ( pp_says(F), ( ECs = [0'"|C1] -> D = 0'" ; ECs = [0'<|C1], D = 0'> ), append(_, [D|T0], C1) -> ( pp_ws(T0, []) -> true
    ;   pp_word_macro(R1, NT, NF, NL) -> pp_warn_note(F, L, ['extra tokens at end of #include directive'], ' [-Wextra-tokens]', note(NF, NL, NT))
    ;   pp_warn(F, L, ['extra tokens at end of #include directive'], ' [-Wextra-tokens]') ) ; true ).
%% ... AND IN A LIBRARY HEADER WHOSE DIRECTORIES THE COMMAND LINE TOOK AWAY (1.6.196; clang's -nobuiltininc, -nostdinc): `<stdio.h>'
%% that wants <stddef.h> is clang's fatal error at the header's line, `stdio.h:34: fatal error: 'stddef.h' file not found'; the
%% header was read on with no word of it. The first of the file's run is kept for the driver (dr_missing_first/3)
pp_lib_missing(From, L, Spec) :- ( nb_current('$ccl_nostd', [_|_]), nb_current('$pp_lib_missing', none), atom(From), pp_spec_name(Spec, N) -> nb_setval('$pp_lib_missing', m(From, L, N)) ; true ).
pp_note_written(Spec, Path) :- ( Spec = next(S0) -> true ; S0 = Spec ), ( S0 = local(N) ; S0 = system(N) ), atom(N), nb_current('$ccl_sysprefix', [_|_]), catch(absolute_file_name(Path, A), _, fail), !,
    ( nb_current('$pp_inc_written', W0) -> true ; W0 = [] ), ( memberchk(A-_, W0) -> true ; nb_setval('$pp_inc_written', [A-N|W0]) ).
pp_note_written(_, _).
%% THE FILES THAT A FILE'S RUN READS, FOR -M AND ITS KIN (1.6.183; clang's DependencyCollector and DependencyFileGenerator): each
%% file by the name that its lookup made -- the includer's directory or the path's, joined to the name that the directive writes
%% --, its leading `./' dropped (llvm's remove_leading_dotslash), in the order of the run's directives and once a name: a file that
%% a guard or `#pragma once' keeps out is named still, and by another spelling it is a name of its own, `sub/../inc/b.h' beside
%% `inc/b.h', as clang's FileSkipped names it. A file that `#embed' reads and one that `__has_include', `__has_include_next' or
%% `__has_embed' finds are among them, as clang 23 names them. '$pp_deps' holds Name-Kind, the last first, while the driver's
%% pass asks (dr_deps/3), and `none' else; a file of a system directory or of the library is `sys', which -MM leaves out
pp_dep_note(P) :- nb_current('$pp_deps', D0), D0 \== none, atom(P), !,
    ( nb_current('$ccl_pre_display', PDs), memberchk(P-P1, PDs) -> true ; P1 = P ),   % -include's and -imacros's file by the name that the command gave
    pp_dep_name(P1, N),
    (   memberchk(N-_, D0) -> true
    ;   ( catch(ccl_own_header(P), _, fail), \+ catch(ccl_sys_header(P), _, fail) -> K = usr ; K = sys ), nb_setval('$pp_deps', [N-K|D0]) ).
pp_dep_note(_).
pp_dep_name(P, N) :- sub_atom(P, 0, 2, A, './'), A > 0, !, sub_atom(P, 2, A, 0, P1), pp_dep_slashes(P1, P2), pp_dep_name(P2, N).
pp_dep_name(P, P).
pp_dep_slashes(P, Q) :- sub_atom(P, 0, 1, A, '/'), !, sub_atom(P, 1, A, 0, P1), pp_dep_slashes(P1, Q).
pp_dep_slashes(P, P).
%% ... the name that the lookup of `<...>' made, where the program's own header that it found is read as a quoted one (1.6.182,
%% ccl_angle_local/3) by its absolute path
pp_dep_path(system(N), local(_), From, _, DP) :- ccl_resolve_include(system(N), From, DP), !.
pp_dep_path(_, _, _, P, P).
%% ... AND FOR -H (1.6.214, dr_hier/2): the name of a header as its lookup made it, `./b.h' beside the file `a.c' and `sub/b.h' beside
%% `sub/a.c', the includer's own such name before it; none for -include's file and for what it includes, as clang says none of them
pp_hier_note(Spec0, Spec, From, L, Path) :- nb_current('$pp_hier', Hs), is_list(Hs), !, nb_getval('$pp_hier_names', Ns),
    (   memberchk(From-FN, Ns) -> true ; FN = From ),
    (   ( FN == none ; L == 0 ) -> N = none
    ;   pp_spec_name(Spec0, W), file_directory_name(From, D0), atomic_list_concat([D0, '/', W], P1), Spec0 \= system(_), Spec0 \= next(_), catch(absolute_file_name(P1, A), _, fail), catch(absolute_file_name(Path, A), _, fail)
    ->  file_directory_name(FN, D), atomic_list_concat([D, '/', W], N)
    ;   pp_dep_path(Spec0, Spec, From, Path, N) ),
    nb_setval('$pp_hier_name', N), nb_setval('$pp_hier_names', [Path-N|Ns]).
pp_hier_note(_, _, _, _, _).
%% ... AND -MG (clang's -MG, with -M or -MM alone): a file that no directory holds is named as the directive writes it, a file that
%% the build makes, and the run goes on with no word
pp_dep_missing(Spec) :- nb_current('$pp_dep_gen', yes), nb_current('$pp_deps', D0), D0 \== none, pp_spec_name(Spec, N),
    ( memberchk(N-_, D0) -> true ; nb_setval('$pp_deps', [N-usr|D0]) ).
%% #import (1.6.176; clang's HeaderSearch::ShouldEnterIncludeFile, an Objective-C directive that clang takes in C and C++ alike,
%% its word `#import is a language extension' -pedantic's alone): an #include of a file that the run has not entered, which no
%% later #include or #import enters again, as `#pragma once' keeps it -- a file that an #include entered before is not entered.
%% The directive was passed over with no word: `#import "h.h"' read no header, and the build failed at h.h's first name
pp_hash_import(Rest, Body, L, Out0, Out) :-
    pp_ws(Rest, R1), pp_current_file(From),
    ( pp_inc_name(R1, Spec), ccl_resolve_include(Spec, From, Path) -> true ; Path = none ),
    (   Path \== none, pp_entered(Path) -> Out0 = Out
    ;   atom_codes(import, Im), append(Pre, Post0, Body), append(Im, Post, Post0), !, atom_codes(include, In), append(In, Post, B1), append(Pre, B1, Body1),
        pp_do_include(Rest, plain, Body1, L, Out0, Out),
        ( Path \== none, \+ pp_once_in(Path) -> nb_getval('$pp_once', O), pp_once_key(Path, K), nb_setval('$pp_once', [K|O]) ; true ) ).
pp_entered(Path) :- ( pp_once_in(Path) -> true ; nb_getval('$pp_files', Fs), memberchk(Path, Fs) ).
%% A FILE ONCE BY ITSELF, NOT BY ITS SPELLING (1.6.177; clang's FileEntry): `#pragma once' and `#import' keep the file's absolute
%% path, and an #include asks it so; `#include "./pfx/p.h"' and `#include "pfx/p.h"' are one file. The second was read again
pp_once_in(Path) :- nb_getval('$pp_once', O), pp_once_key(Path, K), memberchk(K, O), !.
pp_once_key(P, K) :- ( atom(P), catch(absolute_file_name(P, K0), _, fail) -> K = K0 ; K = P ).
%% AN #include OF THE PROGRAM'S OWN HEADER THAT FINDS NO FILE STOPS THE BUILD AT THE HEADER'S LINE (1.6.170; C17 6.10.2, clang's
%% words): `fatal error: 'nowhere.h' file not found' under the header's name, as the file's own #include has been since 1.6.22.
%% The header's directives run in the file's run (pp_own_text/1), under the macros in force, so the directive is one that the
%% build meets. It was passed over with no word: a build that used nothing of the lost header ran, and one that did failed at
%% the header's first name. AND AN ANGLE #include OF A FILE THAT ONLY THE INCLUDING FILE'S DIRECTORY HOLDS is clang's `error:
%% 'beside.h' file not found with <angled> include; use "quotes" instead', in the file and in its own header: clang reads the
%% file after the error, and the build stops here at the error
pp_missing_words(Spec0, From, K, M) :- pp_spec_name(Spec0, N),
    (   pp_missing_found(Spec0, From, _, M) -> K = error
    ;   K = fatal, atomic_list_concat(['''', N, ''' file not found'], M) ).
%% ... AND A NAME WHOSE FIRST OR LAST CHARACTERS ARE NO LETTER AND NO DIGIT, `#include " own.h"', `<stdio.h >', `"own.h;"' (1.6.218;
%% Preprocessor::LookupHeaderIncludeOrImport): the name without them is looked up, and where it is there the error is `' own.h' file not
%% found, did you mean 'own.h'?' and that file is read. A name that ends with a space or a dot has its warning whatever it finds
pp_missing_found(system(N), From, local(N), M) :- pp_beside(From, N), !, atomic_list_concat(['''', N, ''' file not found with <angled> include; use "quotes" instead'], M).
pp_missing_found(Spec, From, Spec1, M) :- ( Spec = next(S) -> Spec1 = next(S1) ; S = Spec, Spec1 = S1 ), S =.. [K, N], atom_codes(N, Cs0), pp_drop_until_alnum(Cs0, Cs1), reverse(Cs1, Rs1), pp_drop_until_alnum(Rs1, Rs2), reverse(Rs2, Cs), Cs \== Cs0, Cs \== [],
    atom_codes(N1, Cs), S1 =.. [K, N1], ccl_resolve_include(Spec1, From, _), atomic_list_concat(['''', N, ''' file not found, did you mean \'', N1, '\'?'], M).
pp_drop_until_alnum([C|Cs], Ds) :- \+ ( C >= 0'0, C =< 0'9 ; C >= 0'a, C =< 0'z ; C >= 0'A, C =< 0'Z ), !, pp_drop_until_alnum(Cs, Ds).
pp_drop_until_alnum(Cs, Cs).
pp_inc_trailing(Spec, L, Ns) :- ( ( Spec = next(S) -> true ; S = Spec ), S =.. [_, N], atom(N), ( atom_concat(_, ' ', N) -> W = whitespace ; atom_concat(_, '.', N), W = dot ) -> ( pp_says(F) -> pp_warn_noted(F, L, ['non-portable path to file \'', N, '\'; specified path contains trailing ', W], ' [-Wnonportable-include-path]', Ns) ; true ) ; true ).
pp_warn_noted(F, L, Ws, Fl, Ns) :- ( Ns == [] -> pp_warn(F, L, Ws, Fl) ; pp_warn_note(F, L, Ws, Fl, notes(Ns)) ).
pp_beside(From, N) :- atom(From), atom(N), file_directory_name(From, D), atomic_list_concat([D, '/', N], P), exists_file(P).
%% ... AND SUCH AN #include IS READ AFTER ITS ERROR (1.6.187; clang's Preprocessor::LookupFile, which finds the file, says the error and
%% reads it), in the file, in an own header, in C++ and under -E since 1.6.218: the error stands among the other words in the text's
%% order, `int x = ;' in the header after it. The build stopped at an own header's, and the file's was said before every other word
pp_angle_beside(Spec, From, L, Ns, Spec1) :- ( nb_current('$pp_e_top', T), T \== none -> atom(From), ccl_own_header(From) ; nb_getval('$pp_top', yes), nb_getval('$pp_stack', [_]), \+ nb_current('$pp_own_text', yes) -> true ; pp_streaming, ccl_rc_on ), \+ ccl_resolve_include(Spec, From, _), pp_missing_found(Spec, From, Spec1, M), !,
    ( ( ccl_rc_on ; nb_current('$pp_spelled_out', yes) ) -> pp_warn_noted(From, L, [M], error, Ns) ; throw(pp_error(L, M)) ).   % ... among the other words, in the text's order (1.6.218)
%% ... the #include lines from the file down to the header that stops the run, the file's first, for clang's `In file included
%% from' lines before the header's error (dr_own_chain/1): the run stops before the reader has the unit that the driver reads
%% the chains of
pp_own_stop(H) :- ( nb_current('$pp_own_chain', Ch0) -> true ; Ch0 = [] ), reverse(Ch0, Ch), nb_setval('$pp_err_chain', c(H, Ch)).
%% the file that `-E' preprocesses (1.6.24, dr_preprocess/2): its own #include that finds no file or names none stops the
%% run in clang -E's words; a header's is passed over still, since a branch that this preprocessor takes and clang's does
%% not may include a file that no build asks
pp_e_top_file(F) :- nb_current('$pp_e_top', T), T \== none, F == T.
%% ... AND -E GOES ON AFTER IT (1.6.180; clang's Preprocessor after a fatal error): the first error is kept, '$pp_e_fatal', the
%% #include is passed over and the text goes on, so that the answer is the whole text and the error after it, and -o's file is not
%% written (dr_preprocess/2); each #include of -E notes its line, for the `In file included from' lines of a header's error, the
%% file's #include first, -include's at `<built-in>:1'. The run stopped at the error, and a header's said no such line
pp_e_stop(E) :- ( nb_current('$pp_e_fatal', none) -> nb_setval('$pp_e_fatal', E) ; true ).
%% ... AND A WORD OF -E'S RUN IN A HEADER IS LED BY ITS #include LINES (1.6.184): the chain that brought the header, the file's first,
%% kept the first time that the header says a word ('$pp_e_chains', which dr_preprocess/2 gives the driver's `In file included from')
pp_e_chain_note(F) :- nb_current('$pp_spelled_out', yes), \+ nb_getval('$pp_top', yes), !, ( nb_current('$pp_own_chain', Ch0) -> true ; Ch0 = [] ), reverse(Ch0, Ch),
    ( nb_current('$pp_e_chains', Cs0) -> true ; Cs0 = [] ), ( memberchk(F-_, Cs0) -> true ; nb_setval('$pp_e_chains', [F-Ch|Cs0]) ).
pp_e_chain_note(_).
pp_e_include(From, L, Path, Out0, Out) :- ( nb_current('$pp_own_chain', Ch0) -> true ; Ch0 = [] ), nb_setval('$pp_own_chain', [From-L|Ch0]),
    ( pp_include_file(Path, Out0, Out) -> pp_regions_end(Path), nb_setval('$pp_own_chain', Ch0) ; nb_setval('$pp_own_chain', Ch0), fail ).
%% AN #include INSIDE AN ITEM OF THE TOP RUN IS ITS FILE'S TEXT IN PLACE (0.310; C17 6.10.2/3, the directive replaced by
%% the entire contents of the file): where the run's output stands inside braces, parentheses or brackets, or after `='
%% (pp_top_inner/0), the file is run in the run, as a header's run takes an #include, under the macros in force -- an
%% X-macro's `#define X(id, name) CSS_##id,' before it --, and its tokens stand there with the file in their lines (1.6.196,
%% ccl_line_code/3; the #include's line through 1.6.195). Each such file is the run's ('$pp_spliced'), and the read keeps it as its
%% unit's dep ('$spliced_files'/1, ccl_with_spliced/3). The #include was passed on to the reader, which took it for an item:
%% among enumerators, members and a block's items it dropped it with no word -- `enum { #include "ids.def" N };' made N
%% 0 where clang has 2, a struct's fields and a body's statements were lost -- and in an initializer it gave up, `syntax
%% error'. The finding of a program over a CSS table, whose enum lost its X-macro rows and whose table of CSS_NPROPS rows
%% was longer than CSS_NPROPS: refused since 0.302, `resource_error(stack)' before it (finding 33)
pp_splice_include(Path, L, Out0, Out) :-
    (   pp_once_in(Path) -> Out0 = Out
    ;   nb_setval('$pp_mt_line', L), pp_current_file(From), ( nb_current('$pp_own_chain', Ch0) -> true ; Ch0 = [] ), nb_setval('$pp_own_chain', [From-L|Ch0]), pp_line_file(Path),
        pp_include_file(Path, Out0, Out), nb_setval('$pp_own_chain', Ch0),
        ( nonvar(Out0), Out0 = [pp_out(K)|_] -> pp_code_key(K, Path), pp_splice_at(From, L, Path) ; true ),   % none of a header that its guard keeps out (1.6.218): its #include inside a struct or a body bound the output's open end, `instantiation_error'
        pp_spliced_note(Path) ).
%% ... AND A FILE THAT AN #embed READS (1.6.193; C23 6.10.4): its bytes are the read's, and a change of it alone was served the old
%% ones. And WHAT THE RUN LOOKED FOR, find(Spec, From, Path or none), by `__has_include', `__has_embed' and #embed in the program's own
%% files (ccl_find_now/3): the store and the kept IR hold where the look finds the same
pp_spliced_note(X) :- ( nb_current('$pp_spliced', Sp) -> true ; Sp = [] ), ( memberchk(X, Sp) -> true ; nb_setval('$pp_spliced', [X|Sp]) ).
pp_find_note(Spec, From, R) :- ( atom(From), catch(ccl_own_header(From), _, fail) -> pp_spliced_note(find(Spec, From, R)) ; true ).
%% THE TOP RUN'S DEPTH (0.310): the braces, parentheses and brackets open where its output stands, and its last token.
%% A brace of C++'s linkage specification, `extern "C" {' or `extern "C++" {', holds items and is no item's
%% (pp_depth_outer/1): a header included in it is passed on, as one at file scope is -- a library header's text cannot
%% stand in the program's, and `extern "C++" { #include <vector> }' was `syntax error' so. A namespace's brace is an
%% item's: a file included in it is its text in place, its names the namespace's, as clang++ has it; passed on,
%% `namespace ns { #include "h.h" }' over h.h's `std::size_t' was `not lowered yet: typedef(scoped([std],size_t))',
%% over 0.309 too. '$pp_depth' is d(Open, Recent, Last), set once a text line (pp_run/3): Open the stack, b(inner),
%% b(outer), p and s; Recent the first three tokens since the last `;', `{' or `}'
%% AN ITEM THAT HAS BEGUN IS INNER TOO (1.6.126; C17 6.10.2/3): `static const int', then `#include "names.inc"', then `;' was
%% `syntax error: could not read this item', the #include passed on as an item after the declaration's first tokens, where
%% clang reads the names -- Recent holds a token since the last `;', `{' or `}', and a directive that the run keeps for the
%% reader (a #define's event, a #pragma) is none of them
pp_depth_reset :- nb_setval('$pp_depth', d([], [], none)), nb_setval('$pp_spliced', []).
pp_top_inner :- nb_current('$pp_depth', d(O, R, Last)), ( member(X, O), X \== b(outer) -> true ; Last == '=' -> true ; R = [_|_] ), !.   % ... or an item that has begun (1.6.126)
pp_depth_seg(S, E) :- nb_getval('$pp_depth', D0), pp_depth_walk(S, E, D0, D), ( D == D0 -> true ; nb_setval('$pp_depth', D) ).
pp_depth_walk(S, E, D, D) :- ( var(S) ; S == E ), !.
pp_depth_walk([X|Xs], E, D0, D) :- !, pp_depth_el(X, D0, D1), pp_depth_walk(Xs, E, D1, D).
pp_depth_walk(_, _, D, D).
pp_depth_el(pp_out(K), D0, D) :- !, nb_getval(K, Ts), pp_depth_walk(Ts, [], D0, D).
pp_depth_el(h(T, _), D0, D) :- !, pp_depth_el(T, D0, D).
pp_depth_el(tok(pragma, _, _), D, D) :- !.   % ... nor a pragma that `_Pragma' writes (1.6.196)
pp_depth_el(tok(pp, _, _), D, D) :- !.   % a directive kept for the reader is no token of an item (1.6.126)
pp_depth_el(tok(K, V, _), d(O, R, Last), D) :- !, pp_depth_tok(K, V, O, R, Last, D).
pp_depth_el(_, D, D).
pp_depth_tok(dg, A, O, R, Last, D) :- pp_digraph(A, P), !, pp_depth_tok(p, P, O, R, Last, D).
pp_depth_tok(p, '{', O, R, Last, d([b(Kd)|O], [], '{')) :- !, ( ccl_lang(cpp), pp_depth_outer(R) -> Kd = outer ; pp_depth_tag(O, R, Last) -> Kd = tag ; Kd = inner ).
pp_depth_tok(p, '}', O, _, _, d(O1, R1, '}')) :- !, pp_depth_close(O, O1, Kd), ( Kd == tag -> R1 = [p-'}'] ; R1 = [] ).   % a tag's body ends no item (1.6.126)
pp_depth_tok(p, '(', O, R, _, d([p|O], R1, '(')) :- !, pp_depth_recent(R, p-'(', R1).
pp_depth_tok(p, '[', O, R, _, d([s|O], R1, '[')) :- !, pp_depth_recent(R, p-'[', R1).
pp_depth_tok(p, ')', O, R, _, d(O1, R1, ')')) :- !, ( O = [p|O1] -> true ; O1 = O ), pp_depth_recent(R, p-')', R1).
pp_depth_tok(p, ']', O, R, _, d(O1, R1, ']')) :- !, ( O = [s|O1] -> true ; O1 = O ), pp_depth_recent(R, p-']', R1).
pp_depth_tok(p, ';', O, _, _, d(O, [], ';')) :- !.
pp_depth_tok(K, V, O, R, _, d(O, R1, V)) :- pp_depth_recent(R, K-V, R1).
pp_depth_close([b(K)|O], O, K) :- !.
pp_depth_close([_|O0], O, K) :- !, pp_depth_close(O0, O, K).
pp_depth_close([], [], none).
%% A TAG'S BODY AT AN ITEM'S OWN LEVEL (1.6.126): the brace of `struct s {', `union u {' or `enum e {' -- a tag's word among the
%% item's first tokens, the token before the brace no `)', `=', `noexcept' or `try', which end a function's head or begin
%% an initializer -- ends no item at its `}': `struct s { int a; }', then `#include "obj.inc"', then `;' reads the header's
%% declarator, as clang reads it
pp_depth_tag(O, R, Last) :- \+ ( member(X, O), X \== b(outer) ), member(kw-K, R), memberchk(K, [struct, union, enum, class]), !, \+ memberchk(Last, [')', '=', noexcept, try, ']']).
pp_depth_recent(R, T, R1) :- ( R = [_, _, _|_] -> R1 = R ; append(R, [T], R1) ).
pp_depth_outer([K1-extern, lit-_]) :- pp_depth_word(K1), !.
pp_depth_word(kw).
pp_depth_word(id).
%% THE PROGRAM'S OWN HEADERS ARE THE FILE'S TEXT, ONE STREAM (1.6.196; C17 6.10.2/3, `replacement of that directive by the entire
%% contents of the header'; 5.1.1.2): in C the top run runs each header of the program's own where its #include stands -- its
%% directives and its lines, under the macros, the conditionals, the counts and the caps in force there --, and the parse reads the
%% header's tokens at the #include in the scope that stands there, into the include item's own unit, file(Path, preprocessed, unit(Items))
%% (ccl_stream_item/7). Each inclusion is an entry of the run: its number E, its tokens the global `'$pp_stoks:E'', and the token after
%% the #include's, tok(pragma, own(E, Path), L), names it. A header was read in a read of its own, raw or in a run that its includer's
%% macros were given to by their names (0.298), and again in its includer's scope where that read stopped (1.6.190): a macro that a
%% header defines before it includes another did not reach the other, `__COUNTER__' began again in each, a header included twice under
%% other macros was one read, and N headers each including the next were read 2^N times.
%% A HEADER THAT ENDS INSIDE AN ITEM, OR THAT CLOSES WHAT IT DID NOT OPEN, IS NO UNIT: `struct s {' of one header and `};' of another, a
%% function's body that the includer closes, `static const' alone. Its tokens stand in place, as an #include inside an item's do (0.310,
%% pp_splice_include/4): the run's depth runs over the header from a fence, a brace that holds items, and a depth that comes back to
%% the fence with no item begun is a header whole
pp_streaming :- nb_getval('$pp_top', yes), \+ nb_current('$pp_prologue', yes).
pp_streams_reset :- nb_setval('$pp_splice_at', []), nb_setval('$pp_own_ents', []), nb_setval('$pp_sent', 0), nb_setval('$pp_sents', []), nb_setval('$pp_hskipped', []), nb_setval('$pp_diags', []), nb_setval('$pp_packs', no), nb_setval('$pp_weaks', no), nb_setval('$pp_dsts', no).
pp_stream_include(_, L, _, Out, Out) :- nb_getval('$pp_stack', St0), length(St0, D0), D0 >= 200, !, pp_dir_refuse(L, ['#include nested too deeply']).   % clang's depth, its MaxAllowedIncludeStackDepth; the run goes on past the directive (1.6.196)
pp_stream_include(Path, L, Text, Out0, Out) :-
    pp_current_file(From), ( nb_current('$pp_own_chain', Ch0) -> true ; Ch0 = [] ), nb_setval('$pp_own_chain', [From-L|Ch0]), pp_line_file(Path),
    ( nb_current('$pp_entered_own', En0) -> true ; En0 = [] ), nb_setval('$pp_entered_own', [Path-[From-L|Ch0]|En0]),   % each entry of a header by its #includes, the innermost first (1.6.196, dr_uattr_own/2, dr_note_includes/2)
    ( nb_current('$pp_packst', P0) -> true ; P0 = pk(none, []) ),
    ( nb_current('$pp_snum', E0) -> true ; E0 = 0 ), E is E0 + 1, nb_setval('$pp_snum', E), nb_getval('$pp_sents', Es), nb_setval('$pp_sents', [E|Es]),
    atom_concat('$pp_stoks:', E, K), nb_setval(K, []), atom_concat('$pp_spath:', E, KP), nb_setval(KP, Path), nb_getval('$pp_sent', Up), nb_setval('$pp_sent', E),
    nb_getval('$pp_depth', D0), D0 = d(O0, _, _), nb_setval('$pp_depth', d([b(outer)|O0], [], ';')),
    pp_own_text(Path), pp_regions_end(Path), nb_setval('$pp_sent', Up), nb_setval('$pp_own_chain', Ch0),
    pp_pack_left(P0, L),
    (   nb_getval('$pp_depth', d([b(outer)|O1], [], _)), O1 == O0
    ->  nb_setval('$pp_depth', D0), Out0 = [tok(pp, Text, L), tok(pragma, own(E, Path), L)|Out]
    ;   nb_getval(K, Ts), pp_depth_walk(Ts, [], D0, D), nb_setval('$pp_depth', D), pp_code_key(K, Path), pp_splice_at(From, L, Path), pp_spliced_note(Path), Out0 = [pp_out(K)|Out] ).
%% the tokens of the run's entries, each made the reader's as the file's own are (pp_finish/2)
pp_streams_finish :- nb_getval('$pp_sents', Es), forall(member(E, Es), ( atom_concat('$pp_stoks:', E, K), nb_getval(K, Ts),
    ( Ts == none -> true ; pp_finish(Ts, Ts1), nb_setval(K, Ts1), ( ccl_lang(cpp) -> atom_concat('$pp_spath:', E, KP), nb_getval(KP, P), pp_code_key(K, P) ; true ) ) )).   % `none', one whose tokens stand in place
%% ... and in C++ each line of them carries the header (1.6.196, ccl_line_code/3)
pp_line_file(P) :- ( nb_current('$pp_own_chain', Ch), last(Ch, _-Top) -> true ; Top = 0 ), ccl_line_file(P, Top).
pp_code_key(K, P) :- nb_getval(K, Ts0), pp_code_list(Ts0, P, Ts), nb_setval(K, Ts).
%% ... the places where a file stands in place, for the scans of the includer's tokens (the driver's dr_file_tokens/2)
pp_splice_at(From, L, P) :- nb_getval('$pp_splice_at', As), nb_setval('$pp_splice_at', [sa(From, L, P)|As]).
pp_code_list([], _, []).
pp_code_list([X|Xs], P, [Y|Ys]) :- pp_code_el(X, P, Y), pp_code_list(Xs, P, Ys).
pp_code_el(h(T, HS), P, h(T1, HS)) :- !, pp_code_el(T, P, T1).
pp_code_el(tok(K, V, L), P, tok(K, V, C)) :- !, ccl_line_code(P, L, C).
pp_code_el(X, _, X).
%% THE PROGRAM'S OWN HEADER WHERE THE RUN TAKES ITS DIRECTIVES ALONE: an -imacros file, whose text is dropped, and the run that asks the
%% feature-test macros at the first #include of the C library
pp_own_include(Path, L) :-
    ( nb_current('$pp_own_chain', Ch0) -> true ; Ch0 = [] ), pp_current_file(From), nb_setval('$pp_own_chain', [From-L|Ch0]),   % the #include lines down to this header, for a stop in it (1.6.170, pp_own_stop/1)
    pp_own_text(Path), nb_setval('$pp_own_chain', Ch0).
%% A LIBRARY HEADER AT AN #include OF THE TOP RUN: its table under the configuration at the #include (0.239), the newest
%% first (pp_header_macro/3), or the file run again with it made ready ('$pp_late')
%% A LIBRARY HEADER'S #error THAT THE FILE'S MACROS MEET (1.6.214; C17 6.10.5): the header is read alone, where an #error of its text may
%% be another includer's to avoid -- <bits/byteswap.h> asks that <byteswap.h> includes it --, so none was said, and `#include
%% <varargs.h>' and `#include <ia32intrin.h>' built. Its directives are walked at the #include under the macros in force there, to the
%% first #include that they reach, past which the macros are not known here; an #error met before it is the build's, at its line
pp_lib_error(Path) :- ( nb_current('$pp_lerr_seen', Ps0) -> true ; Ps0 = [] ), \+ memberchk(Path, Ps0), \+ pp_guarded(Path), nb_setval('$pp_lerr_seen', [Path|Ps0]),
    catch(pp_read_text(Path, Cs), _, fail), atom_codes(A, Cs), atomic_list_concat(Ps, error, A), once(( append(_, [P, _|_], Ps), pp_lerr_hash(P) )), catch(pp_source(Path, Lines), _, fail), pp_lerr(Lines, [], L, M), !,
    ( ccl_rc_on -> pp_warn(Path, L, [M], error) ; throw(error(refusal(M, here(Path, L)), _)) ).
pp_lib_error(_).
pp_lerr_hash(P) :- ( ( sub_atom(P, _, 1, 0, ' ') ; sub_atom(P, _, 1, 0, '\t') ) -> sub_atom(P, 0, _, 1, P1), pp_lerr_hash(P1) ; sub_atom(P, _, 1, 0, '#') ).
pp_lerr([line(L, d(A))|Ls], Ds, EL, M) :- !, atom_codes(A, Cs), pp_ws(Cs, C1), pp_hash_intro(C1, C2), pp_ws(C2, C3), pp_word(C3, W, R), atom_codes(D, W), pp_lerr_dir(D, R, L, Ls, Ds, EL, M).
pp_lerr([_|Ls], Ds, EL, M) :- pp_lerr(Ls, Ds, EL, M).
pp_lerr_dir(error, R, L, _, _, L, M) :- !, pp_ws(R, R1), atom_codes(M, R1).
pp_lerr_dir(D, _, _, _, _, _, _) :- memberchk(D, [include, include_next, import]), !, fail.
pp_lerr_dir(define, R, _, Ls, Ds, EL, M) :- !, pp_ws(R, R1), pp_word(R1, W, _), atom_codes(N, W), pp_lerr(Ls, [N|Ds], EL, M).
pp_lerr_dir(D, R, _, Ls, Ds, EL, M) :- memberchk(D, [if, ifdef, ifndef]), !, ( pp_lerr_cond(D, R, Ds) -> pp_lerr(Ls, Ds, EL, M) ; pp_lerr_skip(Ls, 0, no, Ds, Ls1), pp_lerr(Ls1, Ds, EL, M) ).
pp_lerr_dir(D, _, _, Ls, Ds, EL, M) :- memberchk(D, [else, elif, elifdef, elifndef]), !, pp_lerr_skip(Ls, 0, yes, Ds, Ls1), pp_lerr(Ls1, Ds, EL, M).
pp_lerr_dir(_, _, _, Ls, Ds, EL, M) :- pp_lerr(Ls, Ds, EL, M).
pp_lerr_cond(if, R, Ds) :- pp_lex_body(R, Ts), \+ ( member(tok(_, N, _), Ts), memberchk(N, Ds) ), pp_eval(Ts, 0).
pp_lerr_cond(ifdef, R, Ds) :- pp_ws(R, R1), pp_word(R1, W, _), atom_codes(N, W), ( memberchk(N, Ds) -> true ; pp_defined(N) ).
pp_lerr_cond(ifndef, R, Ds) :- \+ pp_lerr_cond(ifdef, R, Ds).
%% the lines after the group's end: to its #endif, or, where no group of it was taken, to an #else or an #elif that holds
pp_lerr_skip([line(_, d(A))|Ls], K, Done, Ds, Rest) :- !, atom_codes(A, Cs), pp_ws(Cs, C1), pp_hash_intro(C1, C2), pp_ws(C2, C3), pp_word(C3, W, R), atom_codes(D, W),
    (   memberchk(D, [if, ifdef, ifndef]) -> K1 is K + 1, pp_lerr_skip(Ls, K1, Done, Ds, Rest)
    ;   D == endif -> ( K =:= 0 -> Rest = Ls ; K1 is K - 1, pp_lerr_skip(Ls, K1, Done, Ds, Rest) )
    ;   K =:= 0, Done == no, ( D == else ; memberchk(D-C, [elif-if, elifdef-ifdef, elifndef-ifndef]), pp_lerr_cond(C, R, Ds) ) -> Rest = Ls
    ;   pp_lerr_skip(Ls, K, Done, Ds, Rest) ).
pp_lerr_skip([_|Ls], K, Done, Ds, Rest) :- pp_lerr_skip(Ls, K, Done, Ds, Rest).
pp_lib_include(Spec, Path, L, Cmp, Out0, Out) :- ( atom(Path), ( nb_getval('$pp_top', yes) ; nb_current('$pp_own_text', yes) ) -> pp_lib_error(Path) ; true ), nb_setval('$pp_scratch', none),   % what its expansions put in clang's scratch space is not known here (1.6.196)
    pp_inc_config(Spec, Cfg), ( nb_current('$pp_own_text', yes) -> ( pp_streaming, nb_getval('$pp_sent', E), E > 0 -> pp_current_file(IF), ccl_line_code(IF, L, IC), pp_note_inc_cfg(E-IC, Cfg) ; true ) ; nb_getval('$pp_stack', [IF, _|_]) -> ccl_line_code(IF, L, IC), pp_note_inc_cfg(IC, Cfg) ; pp_note_inc_cfg(L, Cfg) ),   % an own header's, by its entry and its line (1.6.196)
    ( nb_current('$pp_ftm', C0) -> true ; C0 = [] ), ( Cfg == C0 -> H = Path ; H = Path-Cfg ),
    (   pp_hdr_known(H, HP, HK) -> nb_getval('$pp_hdrs', Hs), nb_setval('$pp_hdrs', [hk(H, HP, HK)|Hs]), nb_getval('$pp_ninc', I0), I1 is I0 + 1, nb_setval('$pp_ninc', I1),
                                 pp_hdr_missing(HP, HK, L), pp_hdr_undone(HP, HK), pp_refetch_hdr_names, pp_yield_to(HP, HK), pp_hdr_poison(HP, HK), pp_assert_include(Spec), ( Spec = local(_) -> pp_local_each_names(Path) ; true ), pp_lib_pack(Path, HP, HK, L, Out0, Out)
    ;   Out0 = Out, Cmp == yes -> nb_getval('$pp_late', Lt), ( Cfg == C0 -> S1 = Spec ; S1 = Spec-Cfg ), nb_setval('$pp_late', [S1|Lt])
    ;   Out0 = Out, Cfg \== C0 -> nb_getval('$pp_late', Lt), nb_setval('$pp_late', [Spec-Cfg|Lt])
    ;   Out0 = Out, nb_current('$pp_own_text', yes) -> nb_getval('$pp_late', Lt), nb_setval('$pp_late', [Spec|Lt])   % one that an own header includes, which the prescan did not make ready
    ;   Out0 = Out ).
%% A LIBRARY HEADER'S `#pragma GCC poison' (1.6.103): the names that its own run poisoned stand in its table under `#poison', a
%% name that no identifier takes (ccl_pp_macros/1), and its #include adds them to the run's (pp_toks/6): a header that
%% `#include <...>' found, raw, preprocessed or a C++ summary's, served from the store or not, poisoned nothing in its
%% includer, where clang's `attempt to use a poisoned identifier' stops at the use -- the table kept its macros alone
pp_hdr_poison(HP, HK) :-
    (   catch(pp_header_macro_in(HK, HP, '#poison', _, A), _, fail), atomic_list_concat(Ns, ' ', A), Ns \== []
    ->  nb_getval('$pp_poison', P0), append(P0, Ns, P1), nb_setval('$pp_poison', P1)
    ;   true ).
%% ... AND THE PROGRAM'S MACROS THAT IT ASKS AND UNDEFINES (1.6.196; C17 6.10.3.5/2): `#undef LIB_IMPLEMENTATION' at the end of the text
%% that the macro asked for stands after the #include, as it does in clang; the names are the configuration's (pp_prog_asked/4)
pp_cfg_undone(Ns) :- nb_current('$pp_ftm', F), F \== [], !, nb_getval('$pp_gen', G),
    findall(N, ( member(N-def(_, _), F), \+ pp_ftm_name(N), pp_key(N, K), nb_current(K, V), V == undef(G) ), Ns).
pp_cfg_undone([]).
pp_hdr_undone(HP, HK) :- ( catch(pp_header_macro_in(HK, HP, '#undone', _, A), _, fail) -> atomic_list_concat(Ns, ' ', A), forall(member(N, Ns), ( N \== '', pp_undefine(N) )) ; true ).
%% ... AND A LIBRARY HEADER'S #include THAT NO DIRECTORY HOLDS (1.6.196; C17 6.10.2/2-3, clang's Preprocessor::LookupFile): the first
%% one that the header's run meets -- its conditionals taken under the configuration at the #include, the program's macros that it
%% asks among them -- stands in its table under `#missing', its file, its line, its name and the #include lines down to it, and the
%% top run's #include of the header stops the build there, `a.h:3: fatal error: 'nothere.h' file not found', as one of the
%% program's own header has been since 1.6.170: a header of -isystem or of a framework, and the C library's under -nobuiltininc. It
%% was passed over with no word: the file built, the rest of the header read, where nothing used what the lost one declares. Its
%% #error is pp_lib_error/1's
pp_miss_note(From, L, Spec) :- nb_current('$pp_miss', none), atom(From), !, ( nb_current('$pp_own_chain', Ch0) -> true ; Ch0 = [] ), nb_setval('$pp_miss', m(From, L, Spec, Ch0)).
pp_miss_note(_, _, _).
pp_hdr_missing(HP, HK, L) :-
    (   nb_current('$pp_prologue', yes) -> true   % the run that asks the feature-test macros: the configuration is not the #include's yet
    ;   catch(( pp_header_macro_in(HK, HP, '#missing', _, A), term_to_atom(m(From, ML, Spec, Ch1), A) ), _, fail)
    ->  pp_missing_words(Spec, From, K, M), pp_current_file(F), ( nb_current('$pp_own_chain', Ch0) -> true ; Ch0 = [] ), append(Ch1, [F-L|Ch0], Ch2), reverse(Ch2, Ch),
        nb_setval('$pp_err_chain', c(From, Ch)), ( K == fatal, pp_streaming, ccl_rc_on -> pp_cut(From, ML, M, []) ; K == fatal -> throw(error(pp_fatal(M, here(From, ML)), _)) ; throw(error(refusal(M, here(From, ML)), _)) )
    ;   true ).
%% THE PROGRAM'S OWN HEADER'S DIRECTIVES RUN IN THE FILE'S RUN (0.298; C17 6.10.2/3, the #include is replaced by the
%% header's text; 6.10.3/2 and 6.10.3.5, a definition stands until the name's next #undef): its #define and #undef
%% lines, its conditionals and its #include lines, in their order, under the macros in force -- its guard, its `#pragma
%% once', each #undef of a macro of the file's and each definition again, as clang has them. Its text makes no tokens:
%% the reader reads the header in a read of its own, under the configuration at its #include; a library header that it
%% includes is a table, as one that the file includes is; its #error is the build's at its line. Its table stood for it,
%% what the header defined at its end read apart: an #undef of the file's macro in it was lost (`CAP defined 16' where
%% clang has it gone), the file's own #undef of a name hid the header's definition of it (`undeclared(MAXLEN)'), and a
%% name of a guarded header that it includes, which the file had defined again after the header's first #include, took
%% the header's value back (1 where clang has 5)
pp_own_text(Path) :-
    nb_getval('$pp_stack', St), length(St, Depth),
    (   Depth > 120, \+ pp_streaming -> true
    ;   pp_guarded(Path) -> true
    ;   pp_once_in(Path) -> true
    ;   nb_getval('$pp_files', Fs), ( memberchk(Path, Fs) -> true ; nb_setval('$pp_files', [Path|Fs]) ),
        ( nb_current('$pp_own_text', T0) -> true ; T0 = no ), nb_setval('$pp_stack', [Path|St]), nb_setval('$pp_own_text', yes),
        ( nb_current('$pp_conds', C0) -> true ; C0 = [] ), nb_setval('$pp_conds', []),   % the header's open conditionals, its own (1.6.189, pp_own_conds_end/1)
        ( catch(\+ \+ ( pp_source(Path, Lines), pp_own_lines(Lines), pp_own_conds_end(Path), pp_note_guard(Path, Lines) ), E, true) -> true ; true ),
        nb_setval('$pp_conds', C0), nb_setval('$pp_own_text', T0), nb_setval('$pp_stack', St),
        ( var(E) -> true ; throw(E) ) ).
%% ... its lines: the run's entry's tokens where its text is the file's (1.6.196, pp_stream_include/5), else its directives alone
pp_own_lines(Lines) :- pp_streaming, !, pp_own_entry_begin, pp_run(Lines, Out, []), nb_getval('$pp_sent', E), atom_concat('$pp_stoks:', E, K), nb_setval(K, Out).
pp_own_lines(Lines) :- pp_run_dirs(Lines).
pp_run_dirs([]).
pp_run_dirs([line(N, A)|Ls]) :- ( pp_directive_line(A, Body) -> pp_directive(Body, N, Ls, Ls1, _, []), pp_run_dirs(Ls1) ; pp_run_dirs(Ls) ).
%% A CONDITIONAL THAT THE PROGRAM'S OWN HEADER LEAVES OPEN IS THE HEADER'S ERROR (1.6.189; C17 6.10.1/1, an if-section is whole in
%% one file, and clang's lexer at a file's end): `unterminated conditional directive' at the header's #if, after the #include
%% lines down to it, and an #endif of the header that no #if of the header opened is `#endif without #if' there. The header's
%% directives ran in its includer's list of open conditionals: the #if stayed open past the header and was said at the end of
%% the program's file, under the file's name and the header's line (`m.c:3', where clang has `u.h:3'), and a header's stray
%% #endif closed its includer's #if with no word
pp_own_conds_end(Path) :- pp_guard_warn(Path), ( pp_is_cut -> true ; nb_current('$pp_conds', [L|_]) -> pp_own_stop(Path), pp_dir_refuse(L, ['unterminated conditional directive']) ; true ).
pp_spec_system(system(_)).
pp_spec_system(next(_)).
%% <assert.h> DEFINES assert BY NDEBUG AS IT STANDS AT EACH INCLUSION (C17 7.2/1, [cassert]; 0.214): in the user's file an
%% #include of <assert.h> or <cassert> defines assert as ((void)0) where NDEBUG is defined, and glibc's assert_perror
%% with it, else as the header's table has it, which is read with no NDEBUG. The table alone answered, and
%% `#define NDEBUG' before the include still asserted. An inclusion through another header asks no NDEBUG
pp_assert_include(system(H)) :- memberchk(H, ['assert.h', cassert]), !,
    (   pp_defined('NDEBUG') -> atom_codes('((void)0)', Cs), pp_define(assert, [expr], Cs), ( pp_header_macro(assert_perror, _, _) -> pp_define(assert_perror, [errnum], Cs) ; true )
    ;   pp_header_macro(assert, Ps, Cs) -> pp_define(assert, Ps, Cs), ( pp_header_macro(assert_perror, Ps2, Cs2) -> pp_define(assert_perror, Ps2, Cs2) ; true )
    ;   true ).
pp_assert_include(_).
%% the directive passed on to the reader: as written, or a computed one with the name it resolved to (0.211: the reader
%% read no name from `#include INC', and the header's declarations were lost with its macros)
pp_inc_text(no, _, Body, Text) :- !, atom_codes(Text, [35|Body]).
pp_inc_text(yes, Spec, _, Text) :- ccl_spec_text(Spec, ST), ( Spec = next(_) -> D = '#include_next ' ; D = '#include ' ), atom_concat(D, ST, Text).
%% A COMPUTED NAME (C17 6.10.2/4): the operand macro-replaced and spelled, a space only where white space stood, as clang
%% and gcc join `<' NAME `>' (0.211: a space between every two tokens, and `#define SYS <stdint.h>' named ` stdint . h ')
pp_computed_codes(R1, ECs) :- atom_codes(A, R1), ( ccl_lex_atom_marked(A, 0, Ts, _) -> true ; Ts = [] ), ( nb_current('$pp_scratch', K0) -> true ; K0 = 0 ), pp_expand_marked(Ts, Es), nb_setval('$pp_inc_first', K0-Es), pp_spell_marked(Es, ECs).
%% C23's (and C++26's) `#embed "file" [limit(N)] [prefix(toks)] [suffix(toks)] [if_empty(toks)]': the resource's bytes
%% as a comma-separated list of integers where the directive stood -- in the user's file and in a header alike, since
%% the bytes ARE the meaning and the reader has no node for one. A quoted name is looked up beside the including file, then in the
%% working directory, and each name in --embed-dir='s directories, never on the inclusion path (1.6.218; clang's LookupEmbedFile,
%% ccl_resolve_include/3's embed(Spec)). A file
%% is read as codes, a code past 255 spelled back into its UTF-8 bytes, so a text resource embeds as its bytes.
%% THE PARAMETERS ARE READ AS CLANG READS THEM (1.6.218; C23 6.10.4, Preprocessor::LexEmbedParameters; pp_embed_lex/6): expanded, each once,
%% clang::offset(N) before the limit, a fault its own error and no bytes; one that nothing names was passed over with no word, and so was
%% `clang::offset(1)', the whole file's bytes in place of its rest. A resource that no directory holds is `fatal error: 'N' file not found',
%% where the program ends to clang (pp_cut/4)
pp_do_embed(Rest, _, L, Out0, Out) :-
    pp_embed_ext(L),
    pp_ws(Rest, R1), ( pp_embed_name(R1, L, Spec, R2, Ns) -> true ; fail ), !,
    pp_current_file(From),
    (   pp_lex_body(R2, PTs), pp_expand_all(PTs, ETs), pp_embed_lex(ETs, embed, L, [], Params, _), !, pp_embed_whole(Spec, L)
    ->  (   ccl_resolve_include(embed(Spec), From, Path)
        ->  pp_dep_note(Path), pp_find_note(embed(Spec), From, Path), pp_spliced_note(Path),   % a file of -M and its kin (1.6.183)
            read_file_to_codes(Path, Codes), pp_bytes(Codes, Bytes0), pp_embed_part(Params, Bytes0, Bytes),
            (   Bytes == [] -> ( memberchk(if_empty-E, Params) -> Toks = E ; Toks = [] )
            ;   pp_embed_ints(Bytes, L, Ints), ( memberchk(prefix-Pr, Params) -> true ; Pr = [] ), ( memberchk(suffix-S, Params) -> true ; S = [] ),
                append(Pr, Ints, T0), append(T0, S, Toks) ),
            pp_reline_all(Toks, L, Toks1), append(Toks1, Out, Out0)
        ;   pp_find_note(embed(Spec), From, none), pp_spec_name(Spec, N), atomic_list_concat(['''', N, ''' file not found'], M), pp_cut(From, L, M, Ns), Out0 = Out )
    ;   Out0 = Out ).
pp_do_embed(_, _, _, Out, Out).
pp_embed_name(R1, L, Spec, R2, Ns) :-
    (   pp_inc_name(R1, Spec), pp_inc_rest(R1, R2) -> Ns = []
    ;   pp_computed_codes(R1, ECs), pp_inc_name(ECs, Spec), pp_inc_rest(ECs, R2) -> pp_inc_chain(Ns)
    ;   pp_ev_fail(L, ['expected "FILENAME" or <FILENAME>']) ).
pp_embed_whole(Spec, L) :- ( pp_spec_name(Spec, '') -> pp_ev_fail(L, ['empty filename']) ; true ).
pp_embed_part(Ps, Bs0, Bs) :- ( memberchk('clang::offset'-O, Ps) -> pp_drop(O, Bs0, Bs1) ; Bs1 = Bs0 ), ( memberchk(limit-K, Ps) -> pp_take(K, Bs1, Bs) ; Bs = Bs1 ).
pp_drop(N, Bs, Bs) :- ( N =< 0 ; Bs == [] ), !.
pp_drop(N, [_|Bs0], Bs) :- N1 is N - 1, pp_drop(N1, Bs0, Bs).
%% ... AND CLANG'S EXTENSION WARNING OF THE DIRECTIVE BEFORE C23, AND IN C++ (1.6.196; -Wc23-extensions)
pp_embed_ext(L) :- ( ccl_lang(cpp) -> K = 'Clang' ; \+ ccl_c_at_least(23), K = 'C23' ), pp_says(F), !, pp_warn(F, L, ['#embed is a ', K, ' extension'], ' [-Wc23-extensions]').
pp_embed_ext(_).
pp_spec_name(local(N), N).  pp_spec_name(system(N), N).
pp_inc_rest([34|R], R2) :- pp_after(R, 34, R2).
pp_inc_rest([0'<|R], R2) :- pp_after(R, 0'>, R2).
pp_after([End|R], End, R) :- !.
pp_after([_|Cs], End, R) :- pp_after(Cs, End, R).
pp_after([], _, []).
pp_bytes([], []).
pp_bytes([C|Cs], Bs) :- ( C < 256 -> Bs = [C|Bs1] ; ccl_utf8(C, Bs, Bs1) ), pp_bytes(Cs, Bs1).
pp_take(0, _, []) :- !.
pp_take(_, [], []) :- !.
pp_take(N, [B|Bs], [B|Rs]) :- N1 is N - 1, pp_take(N1, Bs, Rs).
pp_embed_ints([B], L, [tok(int, B, L)]) :- !.
pp_embed_ints([B|Bs], L, [tok(int, B, L), tok(p, ',', L)|Ts]) :- pp_embed_ints(Bs, L, Ts).
%% the parameters of #embed (M = embed) and of __has_embed (has, up to its `)'), the last of a name first; an error is said and it fails
pp_embed_lex([], _, _, Ps, Ps, []) :- !.
pp_embed_lex([tok(p, ')', Lp)|Ts], has, _, Ps, Ps, [tok(p, ')', Lp)|Ts]) :- !.
pp_embed_lex(Ts, M, L, Ps0, Ps, Rest) :- pp_embed_word(Ts, L, W, R1), pp_embed_plain(W, K),
    ( memberchk(K, [limit, 'clang::offset', prefix, suffix, if_empty]), memberchk(K-_, Ps0) -> pp_dir_refuse(L, ['cannot specify parameter \'', K, '\' twice in the same \'#embed\' directive']) ; true ),
    (   memberchk(K, [limit, 'clang::offset']) -> pp_embed_count(R1, L, V, R2), X = K-V
    ;   memberchk(K, [prefix, suffix, if_empty]) -> pp_embed_open(R1, L, R0), pp_embed_soup(R0, [], no, L, V, R2), X = K-V
    ;   ( R1 = [tok(p, '(', _)|R0] -> pp_embed_soup(R0, [], no, L, _, R2) ; R2 = R1 ), ( M == embed -> pp_ev_fail(L, ['unknown embed preprocessor parameter \'', K, '\'']) ; X = unknown-K ) ), !,
    pp_embed_lex(R2, M, L, [X|Ps0], Ps, Rest).
%% a name, or a vendor's, `clang::offset', whose `::' C's lexer has as two tokens; `__limit__' is limit
pp_embed_word([T|Ts], L, W, R) :- pp_embed_ident(T, A), !, ( ( Ts = [tok(p, '::', _)|Ts1] ; Ts = [tok(p, ':', _), tok(p, ':', _)|Ts1] ) -> ( Ts1 = [T2|R], pp_embed_ident(T2, B) -> atomic_list_concat([A, '::', B], W) ; pp_ev_fail(L, ['expected identifier']) ) ; W = A, R = Ts ).
pp_embed_word(_, L, _, _) :- pp_ev_fail(L, ['expected identifier']).
pp_embed_ident(tok(K, A, _), A) :- memberchk(K, [id, kw]), atom(A).
pp_embed_plain(W, K) :- ( atom_concat('__', W1, W), atom_concat(K0, '__', W1), K0 \== '' -> K = K0 ; K = W ).
pp_embed_open([tok(p, '(', _)|R], _, R) :- !.
pp_embed_open(_, L, _) :- pp_ev_fail(L, ['expected \'(\'']).
%% `(N)', an #if's expression, which `defined' may not stand in and which is not negative (C23 6.10.4.2)
pp_embed_count(Ts, L, N, R) :- pp_embed_open(Ts, L, Ts1), pp_defined_pass(Ts1, Ts2), pp_ev_value(Ts2, L, yes, V0, R0), ( R0 == [] -> V = V0, R1 = [] ; pp_ev_sub(R0, 4, V0, L, yes, V, R1) ),
    ( R1 = [C|R], pp_ev_tok(C, p, ')') -> true ; pp_ev_fail(L, ['expected \')\'']) ),
    ( append(In, [tok(p, ')', _)|R], Ts1), member(tok(_, defined, _), In) -> pp_ev_fail(L, ['\'defined\' cannot appear within this context']) ; true ),
    V = v(X, U, _), ( X >= 0 -> N = X ; U == yes -> N = 0x7fffffffffffffff ; pp_ev_fail(L, ['invalid value \'', X, '\'; must be positive']) ).
%% ... and `(tokens)', whose brackets are matched up to the first `)' that closes no inner `(' (clang's LexParenthesizedBalancedTokenSoup)
pp_embed_soup([], _, _, L, _, _) :- !, pp_ev_fail(L, ['expected \')\'']).
pp_embed_soup([tok(p, ')', _)|R], _, no, _, [], R) :- !.
pp_embed_soup([T|Ts], St, W, L, [T|Us], R) :- ( T = tok(p, P, _) -> true ; P = none ),
    (   P == '(' -> St1 = ['('|St], W1 = yes
    ;   ( P == '{' ; P == '[' ) -> St1 = [P|St], W1 = W
    ;   memberchk(P-O, [')'-'(', '}'-'{', ']'-'[']) -> ( P == ')' -> W1 = no ; W1 = W ),
        ( St = [O|St1] -> true ; St = [O1|_] -> memberchk(O1-C1, ['('-')', '{'-'}', '['-']']), atomic_list_concat(['expected \'', C1, '\''], EM), pp_ev_unmatched(L, [EM], O1) ; pp_ev_fail(L, ['expected \')\'']) )
    ;   St1 = St, W1 = W ),
    pp_embed_soup(Ts, St1, W1, L, Us, R).
%% `__has_embed("file")' in an #if: found (1), empty (2), nowhere (0) -- the values __STDC_EMBED_* name
pp_has_embed(Args0, V) :- pp_has_args(Args0, Args),
    (   Args = [tok(str, S, _)|_] -> atom_codes(N, S), Spec = local(N)
    ;   pp_angle_name(Args, N) -> Spec = system(N)
    ;   fail ),
    pp_embed_there(Spec, [], V).
pp_has_embed(_, 0).
pp_embed_there(Spec, Ps, V) :- pp_current_file(From),
    (   ccl_resolve_include(embed(Spec), From, Path) -> pp_dep_note(Path), pp_find_note(embed(Spec), From, Path), pp_spliced_note(Path), read_file_to_codes(Path, Cs), pp_bytes(Cs, Bs0), pp_embed_part(Ps, Bs0, Bs), ( Bs == [] -> V = 2 ; V = 1 )
    ;   pp_find_note(embed(Spec), From, none), V = 0 ).   % a file of -M and its kin (1.6.183)
%% THE PROGRAM ENDS AT A FATAL ERROR OF THE RUN (1.6.218; clang stops there and says no word more): at the #include of an own header or inside an
%% item, and at an #embed, that finds no file the run ends -- each file's lines after the directive are dropped (pp_after_cut/2) --, the words
%% of what stands before are said, and the error after them ('$pp_cut', the driver's dr_missing_include/2). -E's and a run that
%% goes on from no error stop as they did
pp_cut(From, L, M, Ns) :- ( nb_current('$pp_e_top', T), T \== none -> ( Ns == [] -> true ; nb_setval('$pp_inc_macro', im(From, L, Ns)) ), ( From == T -> E = pp_fatal(L, M) ; ( nb_current('$pp_e_fatal', none) -> pp_own_stop(From) ; true ), E = error(pp_fatal(M, here(From, L)), _) ), pp_e_stop(E)
    ; pp_streaming, ccl_rc_on -> nb_setval('$pp_cut', c(From, L, M, Ns)), nb_setval('$pp_top_lost', yes)
    ; nb_getval('$pp_top', yes) -> ( nb_current('$pp_own_text', yes) -> pp_own_stop(From) ; true ), throw(error(pp_fatal(M, here(From, L)), _)) ; true ).
pp_is_cut :- nb_current('$pp_cut', c(_, _, _, _)), nb_getval('$pp_top', yes).
pp_after_cut(Ls, Ls1) :- ( pp_is_cut -> pp_skip_note(Ls, []), Ls1 = [] ; Ls1 = Ls ).   % ... skipped lines, whose literals and comments say nothing
pp_inc_name([34|R], local(N)) :- pp_upto(R, 34, Cs), atom_codes(N, Cs).
pp_inc_name([0'<|R], system(N)) :- pp_upto(R, 0'>, Cs), atom_codes(N, Cs).
pp_upto([End|_], End, []) :- !.
pp_upto([C|Cs], End, [C|Rs]) :- pp_upto(Cs, End, Rs).
%% a false group: past its lines to the branch that follows, and that branch's fate
pp_skip_false(Ls, Ls1, K) :-
    pp_skip_group(Ls, [], Found, Rest), pp_skip_note(Ls, Rest),
    (   Found = elif(Ts, N) -> ( pp_eval(Ts, N) -> Ls1 = Rest, K = open ; pp_skip_false(Rest, Ls1, K) )
    ;   Found == else -> ( nb_current('$pp_else_at', ER-EN) -> pp_dir_extra(else, ER, EN) ; true ), Ls1 = Rest, K = open_else   % a group that its #else opens: a later #else or #elif of it is clang's error (1.6.189)
    ;   Ls1 = Rest, K = Found ).                                                  % endif, or eof: the end of the file (1.6.85)
%% the lines of a skipped group, to the #elif, #else or #endif of its own level: D holds the nested conditionals that the
%% skip opens, innermost first, each `yes' once its #else stands, where an #else or an #elif after it is `#else after #else'
%% (1.6.189, pp_after_else/2), as clang's skip of an excluded block says it
pp_skip_group([], _, eof, []).
pp_skip_group([line(N, A)|Ls], D, Found, Rest) :-
    (   pp_directive_line(A, Body), pp_ws(Body, B1), pp_word(B1, W, R), atom_codes(Dn, W), pp_cond_word(Dn, Kind)
    ->  pp_elifdef_word(Dn, N),
        (   Kind == open -> pp_skip_group(Ls, [no|D], Found, Rest)
        ;   Kind == endif, D == [] -> pp_skip_end_extra(R, N), Found = endif, Rest = Ls   % the #endif that ends the skipped group: its extra tokens asked, as clang asks them (1.6.123)
        ;   Kind == endif -> D = [_|D1], pp_skip_group(Ls, D1, Found, Rest)
        ;   D = [yes|_] -> pp_after_else(Dn, N), pp_skip_group(Ls, D, Found, Rest)
        ;   Kind == else, D = [no|D1] -> pp_skip_group(Ls, [yes|D1], Found, Rest)
        ;   D \== [] -> pp_skip_group(Ls, D, Found, Rest)
        ;   Kind == elif -> pp_lex_body(R, Ts), nb_setval('$pp_elif_word', Dn), Found = elif(Ts, N), Rest = Ls   % its line, which an asked condition's fault names (1.6.89)
        ;   Kind == elifdef -> pp_defined_body('defined(', R, Ts), nb_setval('$pp_elif_word', Dn), Found = elif(Ts, N), Rest = Ls      % C++23: as #elif defined(X)
        ;   Kind == elifndef -> pp_defined_body('!defined(', R, Ts), nb_setval('$pp_elif_word', Dn), Found = elif(Ts, N), Rest = Ls
        ;   nb_setval('$pp_else_at', R-N), Found = else, Rest = Ls )   % ... and the #else's, asked where its group is taken (pp_skip_false/3)
    ;   pp_skip_group(Ls, D, Found, Rest) ).
pp_cond_word(if, open). pp_cond_word(ifdef, open). pp_cond_word(ifndef, open).
pp_cond_word(elif, elif). pp_cond_word(else, else). pp_cond_word(endif, endif).
pp_cond_word(elifdef, elifdef). pp_cond_word(elifndef, elifndef).
pp_defined_body(Head, R, Ts) :- atom_codes(Head, H), pp_ws(R, R1), pp_word(R1, W, _), append(H, W, C0), append(C0, [0')], Cs), pp_lex_body(Cs, Ts).
%% the branches that a taken group leaves, to their #endif: Seen is `yes' once the conditional's #else stands -- the taken
%% group's own, or one that the skip passes -- and an #else or an #elif after it is clang's error (1.6.189, pp_after_else/2)
pp_skip_to_endif(Seen, Ls, Ls1, K) :-
    pp_skip_group(Ls, [], Found, Rest), pp_skip_note(Ls, Rest),
    (   Found = elif(_, N) -> ( Seen == yes, nb_current('$pp_elif_word', Dn) -> pp_after_else(Dn, N) ; true ), pp_skip_to_endif(Seen, Rest, Ls1, K)
    ;   Found == else -> ( Seen == yes, nb_current('$pp_else_at', _-EN) -> pp_after_else(else, EN) ; true ), pp_skip_to_endif(yes, Rest, Ls1, K)
    ;   Ls1 = Rest, ( Found == eof -> K = eof ; K = closed ) ).
%% A CONDITIONAL'S DIRECTIVES IN CLANG'S WORDS (1.6.85; C17 6.10.1/1, 6.10/1, 6.10.3/1, 6.10.4/3): each file keeps its open
%% conditionals ('$pp_conds', the lines of their #if, innermost first) -- an #else, #elif or #endif with none open is
%% `#else without #if', `#elif without #if', `#endif without #if', a conditional that the file's end leaves open
%% `unterminated conditional directive' at its #if, an #if of no expression `expected value in expression', a #define, an
%% #undef, an #ifdef or an #ifndef of no name `macro name missing', and of a name that is no identifier `macro name must
%% be an identifier'. Each was taken with no word: the stray directive ignored, the open group run to the file's end
pp_skip_false_at(L, Ls, Ls1) :- pp_skip_false(Ls, Ls1, K), ( K == open -> pp_cond_open(L) ; K == open_else -> pp_cond_open(L), pp_else_taken(L) ; K == eof -> pp_dir_refuse(L, ['unterminated conditional directive']) ; true ).
pp_cond_open(L) :- pp_cond_open(L, -).
pp_cond_open(L, G) :- ( nb_current('$pp_conds', C) -> true ; C = [] ), nb_setval('$pp_conds', [L|C]), ( nb_current('$pp_cguards', Gs) -> true ; Gs = [] ), nb_setval('$pp_cguards', [G|Gs]).
%% AN #else OR AN #elif AFTER ITS CONDITIONAL'S #else IS CLANG'S ERROR (1.6.189; C17 6.10.1/1, the grammar of an if-section,
%% one else-group, after the elif-groups; clang's err_pp_else_after_else and err_pp_elif_after_else): `#else after #else',
%% `#elif after #else', `#elifdef after #else' at the directive's line -- after a taken group's #else that the skip passes
%% (pp_skip_to_endif/4), after one that a false group took (pp_else_taken/1), and in a nested conditional of a skipped group
%% (pp_skip_group/4). Each was taken with no word: the second #else's group skipped or run as the first's
pp_cond_branch(D, L) :-
    (   nb_current('$pp_conds', [C|_]) -> ( D \== endif, pp_current_file(F), nb_current('$pp_else_taken', Es), memberchk(F-C, Es) -> pp_after_else(D, L) ; true )
    ;   atom_concat('#', D, W), pp_dir_refuse(L, [W, ' without #if']) ).
pp_after_else(D, L) :- atom_concat('#', D, W), pp_dir_refuse(L, [W, ' after #else']).
%% ... the lines to the #endif of the conditional that is open; where none is, the next line (1.6.218): after a stray `#elif 1' the lines to an #endif were left out,
%% and the `#else without #if' and `#endif without #if' among them said nothing
pp_skip_group(Else, Ls, Ls1) :- ( nb_current('$pp_conds', [_|_]) -> pp_skip_to_endif(Else, Ls, Ls1, K), pp_cond_left(K) ; Ls1 = Ls ).
%% ... AND `#elifdef' AND `#elifndef' BEFORE C23 AND C++23 ARE CLANG'S WARNING (1.6.189; clang's Lexer, ext_c23_pp_directive and
%% ext_cxx23_pp_directive): `use of a '#elifdef' directive is a C23 extension [-Wc23-extensions]' at the directive, in a group that
%% is taken or skipped, at any depth; it took no word
pp_elifdef_word(Dn, L) :- memberchk(Dn, [elifdef, elifndef]), ( nb_getval('$pp_top', yes) ; nb_current('$pp_spelled_out', yes) ), pp_current_file(F), F \== none,
    ( ccl_lang(cpp) -> \+ ccl_std_at_least(23), Lv = 'C++23', Fl = ' [-Wc++23-extensions]' ; \+ ccl_c_at_least(23), Lv = 'C23', Fl = ' [-Wc23-extensions]' ), !,
    pp_warn(F, L, ['use of a \'#', Dn, '\' directive is a ', Lv, ' extension'], Fl).
pp_elifdef_word(_, _).
pp_else_taken(L) :- pp_current_file(F), ( nb_current('$pp_else_taken', Es) -> true ; Es = [] ), nb_setval('$pp_else_taken', [F-L|Es]).
pp_cond_left(closed) :- ( nb_current('$pp_conds', [L|C]) -> nb_setval('$pp_conds', C), pp_else_untaken(L), ( nb_current('$pp_cguards', [_|Gs]) -> nb_setval('$pp_cguards', Gs) ; true ) ; true ).
pp_cond_left(eof) :- ( nb_current('$pp_conds', [L|_]) -> pp_dir_refuse(L, ['unterminated conditional directive']) ; true ).
pp_else_untaken(L) :- ( nb_current('$pp_else_taken', Es), pp_current_file(F), selectchk(F-L, Es, Es1) -> nb_setval('$pp_else_taken', Es1) ; true ).
pp_cond_end :- pp_is_cut, !.
pp_cond_end :- pp_current_file(F), atom_concat('$pp_cmt:', F, KC), nb_current(KC, L), integer(L), !, pp_dir_refuse(L, ['unterminated /* comment']).   % a comment that the file's end leaves open, at its line
pp_cond_end :- pp_current_file(F), pp_guard_warn(F), fail.
pp_cond_end :- ( nb_current('$pp_conds', [L|_]) -> pp_dir_refuse(L, ['unterminated conditional directive']) ; true ).
%% THE BUILD GOES ON AFTER A DIRECTIVE'S ERROR (1.6.196; clang's preprocessor, which reads the next line): an #error, an #include of
%% no name and each refusal of pp_dir_refuse/2 is kept for its place among the unit's words where the driver's build goes on
%% (ccl_rc_throw/1), and is the throw that it was elsewhere
pp_error_on(L, M) :- ( ( ccl_rc_on ; nb_current('$pp_spelled_out', yes) ) -> pp_current_file(F), pp_warn(F, L, [M], error) ; throw(pp_error(L, M)) ).
%% THE NAME AND THE TEXT OF A #define ARE CHECKED WHERE IT STANDS (1.6.196; C17 6.10.3/4 to /12, 6.10.3.2/1, 6.10.3.3/1, 6.10.8/4;
%% clang's Preprocessor::ReadMacroParameterList and ReadOptionalMacroParameterListAndBody): in the program's own text a `#' of a
%% function-like macro that no parameter follows, a `##' at the text's start or end, or at an end of __VA_OPT__'s, a __VA_OPT__
%% that no `(' follows, that nothing closes or that stands in another, a parameter list that is none, a parameter twice and the
%% name `defined' are clang's errors, and the macro is not defined; each was taken
pp_define_fault(Rest, Ws) :- pp_ws(Rest, R1), pp_word(R1, W, R2), W \== [], ( W = [C|_], ( pp_ident_start(C) ; C == 0'$ ) -> true ; fail ), !,
    (   atom_codes(defined, W) -> Ws = ['\'defined\' cannot be used as a macro name']
    ;   R2 = [0'(|R3] -> pp_lex_body(R3, Ts), pp_params_fault(Ts, [], Ps, Body, Ws0), ( Ws0 \== none -> Ws = Ws0 ; pp_body_fault(Body, fn(Ps), Ws) )
    ;   pp_lex_body(R2, Ts), pp_body_fault(Ts, obj, Ws) ).
pp_define_fault(_, _) :- fail.
pp_name_fault(Rest, ['\'defined\' cannot be used as a macro name']) :- pp_ws(Rest, R1), pp_word(R1, W, _), atom_codes(defined, W).
%% ... AND CLANG'S WARNINGS OF THE TEXT (1.6.204): a literal that it leaves open, `missing terminating '"' character', and no white space
%% between the name and the text, `#define A-1', C99 6.10.3/3's (-Wc99-extensions)
pp_define_warn(Rest, L) :- pp_ws(Rest, R1), pp_word(R1, W, R2), W \== [], R2 = [C|_], ( C =\= 32, C =\= 9, C =\= 12, C =\= 11, C =\= 0'( -> Sp = no ; Sp = yes ), ( Sp == no -> true ; memberchk(0'", R2) -> true ; memberchk(0'', R2) ), pp_says(F), !,
    ( Sp == no -> pp_warn(F, L, ['ISO C99 requires whitespace after the macro name'], ' [-Wc99-extensions]') ; true ), ( pp_open_quote(R2, none, _, Q) -> pp_open_warn(F, L, Q) ; true ).
pp_define_warn(_, _).
%% ... an error, and __VA_OPT__'s with its note
pp_define_refuse(Ws, L) :- ( Ws = noted(M, N) -> pp_dir_refuse(L, noted(M, N)) ; pp_dir_refuse(L, Ws) ).
%% ... the parameters: Ps the names, `...' as __VA_ARGS__
pp_params_fault([], _, [], [], ['missing \')\' in macro parameter list']).
pp_params_fault([tok(p, ')', _)|B], [], [], B, none) :- !.
pp_params_fault(Ts, Seen, Ps, B, W) :- pp_param_fault(Ts, Seen, Ps, B, W).
pp_param_fault([], _, [], [], ['missing \')\' in macro parameter list']) :- !.
pp_param_fault([tok(p, '...', _)|Ts], _, ['__VA_ARGS__'], B, W) :- !, ( Ts = [tok(p, ')', _)|B] -> W = none ; B = [], W = ['missing \')\' in macro parameter list'] ).
pp_param_fault([tok(p, ')', _)|_], _, [], [], ['expected identifier in macro parameter list']) :- !.
pp_param_fault([T|Ts], Seen, Ps, B, W) :- pp_tok_ident(T, N), !,
    (   memberchk(N, Seen) -> Ps = [], B = [], W = ['duplicate macro parameter name \'', N, '\'']
    ;   Ts = [tok(p, ')', _)|B] -> Ps = [N], W = none
    ;   Ts = [tok(p, ',', _)|Ts1] -> Ps = [N|Ps1], pp_param_fault(Ts1, [N|Seen], Ps1, B, W)
    ;   Ts = [tok(p, '...', _)|Ts1] -> Ps = [N], ( Ts1 = [tok(p, ')', _)|B] -> W = none ; B = [], W = ['missing \')\' in macro parameter list'] )
    ;   Ts == [] -> Ps = [], B = [], W = ['expected comma in macro parameter list']
    ;   Ps = [], B = [], W = ['expected comma in macro parameter list'] ).
pp_param_fault(_, _, [], [], ['invalid token in macro parameter list']).
pp_tok_ident(tok(K, N, _), N) :- memberchk(K, [id, kw]), atom(N).
%% ... the text, by what clang asks in its order
pp_body_fault([tok(p, '##', _)|_], _, ['\'##\' cannot appear at start of macro expansion']) :- !.
pp_body_fault(Ts, K, W) :- K = fn(Ps), pp_body_walk(Ts, Ps, 0, W), !.
pp_body_fault(Ts, _, ['\'##\' cannot appear at end of macro expansion']) :- append(_, [tok(p, '##', _)], Ts).
pp_body_walk([tok(p, '#', _)|Ts], Ps, D, W) :- !,
    (   Ts = [T|Ts1], pp_tok_ident(T, N), ( memberchk(N, Ps) -> true ; N == '__VA_OPT__', memberchk('__VA_ARGS__', Ps) ) -> ( N == '__VA_OPT__' -> pp_body_walk(Ts, Ps, D, W) ; pp_body_walk(Ts1, Ps, D, W) )
    ;   W = ['\'#\' is not followed by a macro parameter'] ).
pp_body_walk([T|Ts], Ps, D, W) :- pp_tok_ident(T, '__VA_OPT__'), memberchk('__VA_ARGS__', Ps), !,
    (   D > 0 -> W = ['__VA_OPT__ cannot be nested within its own replacement tokens']
    ;   Ts = [tok(p, '(', _)|Ts1] -> ( Ts1 = [tok(p, '##', _)|_] -> W = ['\'##\' cannot appear at start of __VA_OPT__ argument'] ; pp_va_opt_close(Ts1, 1, In, After) -> ( append(_, [tok(p, '##', _)], In) -> W = ['\'##\' cannot appear at end of __VA_OPT__ argument'] ; pp_body_walk(In, Ps, 1, W) -> true ; pp_body_walk(After, Ps, D, W) ) ; W = noted('missing \')\' after identifier', 'to match this \'(\'') )
    ;   W = ['missing \'(\' following __VA_OPT__'] ).
pp_body_walk([_|Ts], Ps, D, W) :- pp_body_walk(Ts, Ps, D, W).
pp_va_opt_close([tok(p, ')', _)|Ts], 1, [], Ts) :- !.
pp_va_opt_close([T|Ts], D, [T|In], After) :- ( T = tok(p, '(', _) -> D1 is D + 1 ; T = tok(p, ')', _) -> D1 is D - 1 ; D1 = D ), pp_va_opt_close(Ts, D1, In, After).
pp_macro_name_check(Rest, L) :- pp_ws(Rest, R1), ( R1 == [] -> pp_dir_refuse(L, ['macro name missing']) ; R1 = [C|_], \+ pp_ident_start(C), C \== 0'$ -> pp_dir_refuse(L, ['macro name must be an identifier']) ; true ).
pp_dir_refuse(L, W) :- nb_current('$pp_spelled_out', yes), !, ( pp_says(F) -> ( W = noted(M, N) -> pp_warn_note(F, L, [M], error, note(F, L, N)) ; pp_warn(F, L, W, error) ) ; true ).   % -E says it too, and goes on (1.6.204): it said nothing, with exit status 0
pp_dir_refuse(L, noted(M, N)) :- nb_current('$pp_top', yes), ccl_rc_on, !, pp_current_file(F), pp_warn_note(F, L, [M], error, note(F, L, N)).   % the run goes on, the error one of its words (1.6.196)
pp_dir_refuse(L, noted(M, _)) :- !, pp_dir_refuse(L, [M]).
pp_dir_refuse(L, Ws) :- ( nb_current('$pp_top', yes) -> pp_current_file(F), ( nb_current('$pp_own_text', yes) -> pp_own_stop(F) ; true ), ( ccl_rc_on -> pp_warn(F, L, Ws, error) ; atomic_list_concat(Ws, A), throw(error(refusal(A, here(F, L)), _)) ) ; true ).   % in the program's own header, after the #include lines down to it (1.6.189)

%% ---- #if: defined, the built-ins, expansion, then the condition's value ----
%% A CONDITION'S VALUE (1.6.196; C17 6.10.1/4, [cpp.cond]/12; clang's PPExpressions.cpp, EvaluateValue and EvaluateDirectiveSubExpr): each
%% operand is an intmax_t or an uintmax_t, a value of 64 bits and its sign, v(X, U, Name) -- X the bits as a signed number, U yes for an
%% unsigned one, Name the identifier that nothing defines where the value is one. AN OPERAND THAT IS NOT EVALUATED DECIDES NOTHING (6.5.13/4,
%% 6.5.14/4, 6.5.15/4): Lv is no in the dead operand of `&&', `||' and `?:', where a division by zero is no error: `#if 2 || 1/0' was
%% false, and its #else was built with no word. AN OVERFLOW WRAPS, with clang's `integer overflow in preprocessor expression': `#if
%% 9223372036854775807 + 1 < 0' was false. A division by zero that is evaluated, a floating constant, a string, an operator that is none,
%% a parenthesis that is not closed and tokens past the expression are clang's errors, where the condition was false or its first part's
%% value; and so are the faults of a number (1.6.85), a name that nothing defines before a `(' (1.6.166) and an empty condition. A negative
%% operand that an unsigned one makes unsigned, a decimal constant that only an unsigned type holds, a character constant's words and C's
%% `true' before C23 are clang's warnings. A taken group's later #elif is asked nothing
pp_eval(Ts, L) :- once(catch(pp_eval_(Ts, L), E, pp_eval_threw(E))).
pp_eval_threw(E) :- nb_current('$pp_top', yes), ( E = error(refusal(_, _), _) ; E = error(refusal_noted(_, _, _), _) ), !, throw(E).
pp_eval_(Ts0, L) :-
    nb_setval('$pp_ev_ts', Ts0), pp_def_warns(Ts0, L),
    pp_reline_all(Ts0, L, Ts), pp_defined_pass(Ts, T1), nb_setval('$pp_in_if', yes), ( catch(pp_expand_all(T1, T2), Er, ( nb_setval('$pp_in_if', no), throw(Er) )) -> nb_setval('$pp_in_if', no) ; nb_setval('$pp_in_if', no), fail ), pp_defined_pass(T2, T3),   % a built-in a macro expanded to is answered too
    pp_ev_value(T3, L, yes, V0, R0), ( R0 == [] -> V = V0 ; pp_ev_sub(R0, 4, V0, L, yes, V, R), ( R == [] -> true ; pp_ev_fail(L, ['expected end of line in preprocessor expression']) ) ),
    V = v(X, _, _), X =\= 0.
%% `defined' THAT AN OBJECT-LIKE MACRO WRITES IN A CONDITION (1.6.218; C17 6.10.1/4, undefined behaviour; clang's EvaluateDefined): `#define D
%% defined(FOO)' then `#if D' has clang's default word at the condition's line for each `defined', noted by the macros that write it, the
%% outer one first; a function-like macro's has a flag's word alone
pp_def_warns(Ts, L) :- ( pp_says(F) -> pp_def_walk(Ts, [], Chs), forall(member(Ch, Chs), pp_def_warn(F, L, Ch)) ; true ).
pp_def_warn(F, L, Ch) :- findall(t(NF, NL, T), ( member(N, Ch), catch(pp_macro_place(N, NF, NL), _, fail), atomic_list_concat(['expanded from macro \'', N, '\''], T) ), Nts),
    W = ['macro expansion producing \'defined\' has undefined behavior'], Fl = ' [-Wexpansion-to-defined]', ( Nts == [] -> pp_warn(F, L, W, Fl) ; pp_warn_note(F, L, W, Fl, notes(Nts)) ).
pp_def_walk([], _, []).
pp_def_walk([X|Ts], Ms, Cs) :- pp_unwrap(X, T, _),
    (   T = tok(_, defined, _) -> ( Ms == [] -> Cs = Cs1 ; reverse(Ms, Ch), Cs = [Ch|Cs1] ), pp_def_operand(Ts, Ts1), pp_def_walk(Ts1, Ms, Cs1)
    ;   T = tok(id, N, _), atom(N), \+ memberchk(N, Ms), catch(pp_macro(N, Ps, B), _, fail), Ps == obj -> pp_def_walk(B, [N|Ms], C0), append(C0, Cs1, Cs), ( last(B, X9), pp_unwrap(X9, tok(_, defined, _), _) -> pp_def_operand(Ts, Ts1) ; Ts1 = Ts ), pp_def_walk(Ts1, Ms, Cs1)
    ;   pp_def_walk(Ts, Ms, Cs) ).
pp_def_operand([P|Ts], Ts1) :- pp_unwrap(P, tok(p, '(', _), _), !, ( Ts = [_|Ts1] -> true ; Ts1 = Ts ).
pp_def_operand([_|Ts], Ts) :- !.
pp_def_operand([], []).
pp_ev_fail(L, Ws) :- pp_dir_refuse(L, Ws), fail.
pp_ev_unmatched(L, [M], P) :- nb_current('$pp_top', yes), ccl_rc_on, !, atomic_list_concat(['to match this \'', P, '\''], N), pp_dir_refuse(L, noted(M, N)), fail.   % ... and the read goes on (1.6.196, ccl_rc_on/0)
pp_ev_unmatched(L, Ws, P) :- catch(pp_dir_refuse(L, Ws), error(refusal(W, At), X), ( atomic_list_concat(['to match this \'', P, '\''], N), throw(error(refusal_noted(W, N, At), X)) )), fail.   % with clang's note of what is not matched
%% a condition's warning, in the file and in the program's own header, the run's and -E's
pp_ev_warn(yes, L, Ws, Fl) :- pp_says(F), !, pp_warn(F, L, Ws, Fl).
pp_ev_warn(_, _, _, _).
pp_ev_value([], L, _, _, _) :- pp_ev_fail(L, ['expected value in expression']).
pp_ev_value([T0|Ts], L, Lv, V, R) :- pp_ev_tok(T0, K, X), pp_ev_val(K, X, Ts, L, Lv, V, R).
%% a digraph and C++'s alternative token are their punctuator
pp_ev_tok(tok(dg, A, _), p, P) :- !, pp_digraph(A, P).
pp_ev_tok(tok(alt, A, _), p, P) :- !, ccl_alt_token(A, P).
pp_ev_tok(tok(K, X, _), K, X).
pp_ev_val(p, ')', _, L, _, _, _) :- !, pp_ev_fail(L, ['expected value in expression']).
pp_ev_val(p, '(', Ts, L, Lv, V, R) :- !, pp_ev_value(Ts, L, Lv, V0, R0),
    (   R0 = [C0|R1], pp_ev_tok(C0, p, ')') -> V0 = v(X, U, _), V = v(X, U, none), R = R1
    ;   pp_ev_sub(R0, 1, V0, L, Lv, v(X, U, _), R2), V = v(X, U, none), ( R2 = [C2|R], pp_ev_tok(C2, p, ')') -> true ; pp_ev_unmatched(L, ['expected \')\' in preprocessor expression'], '(') ) ).
pp_ev_val(p, '+', Ts, L, Lv, V, R) :- !, pp_ev_value(Ts, L, Lv, v(X, U, _), R), V = v(X, U, none).
pp_ev_val(p, '-', Ts, L, Lv, V, R) :- !, pp_ev_value(Ts, L, Lv, v(X, U, _), R), pp_i64_op(-, 0, X, Y, Ov), ( Ov == yes, U == no -> pp_ev_warn(Lv, L, ['integer overflow in preprocessor expression'], '') ; true ), V = v(Y, U, none).
pp_ev_val(p, '~', Ts, L, Lv, V, R) :- !, pp_ev_value(Ts, L, Lv, v(X, U, _), R), Y is -1 - X, V = v(Y, U, none).
pp_ev_val(p, '!', Ts, L, Lv, V, R) :- !, pp_ev_value(Ts, L, Lv, v(X, _, _), R), ( X =:= 0 -> Y = 1 ; Y = 0 ), V = v(Y, no, none).
pp_ev_val(int, X, R, _, _, v(X, no, none), R) :- integer(X), !.   % a built-in's answer
pp_ev_val(num, Cs, Ts, L, Lv, V, R) :- !, pp_ev_num(Cs, Ts, L, Lv, V, R).
pp_ev_val(lit, A, R, L, _, V, R) :- atom_codes(A, Cs), pp_lit_prefix(Cs, Pre, 0'', _), !, pp_ev_char(A, Pre, L, V).
pp_ev_val(K, N, Ts, L, Lv, V, R) :- ( K == id ; K == kw ), !,
    (   N == defined -> ( Ts = [P0|Ts1], pp_ev_tok(P0, p, '(') -> true ; Ts1 = Ts ), ( Ts1 = [tok(K1, _, _)|_], \+ memberchk(K1, [id, kw]) -> pp_ev_fail(L, ['macro name must be an identifier']) ; Ts1 == [] -> pp_ev_fail(L, ['macro name missing']) ; pp_ev_unmatched(L, ['missing \')\' after \'defined\''], '(') )
    ;   memberchk(N, [true, false]), ( ccl_lang(cpp) -> true ; ccl_c_at_least(23) ) -> ( N == true -> X = 1 ; X = 0 ), V = v(X, no, none), R = Ts
    ;   ( N == true -> pp_ev_warn(Lv, L, ['\'true\' is not defined, evaluates to 0'], ' [-Wundef-true]') ; nb_current('$dr_wextra', yes), wx_on(undef) -> atomic_list_concat(['\'', N, '\' is not defined, evaluates to 0'], UM), pp_ev_warn(Lv, L, [UM], ' [-Wundef]') ; true ), V = v(0, no, N), R = Ts ).   % -Wundef's (1.6.214)
pp_ev_val(_, _, _, L, _, _, _) :- pp_ev_fail(L, ['invalid token at start of a preprocessor expression']).
%% a number: its fault, a floating or an imaginary constant, a digit separator before C23 -- the constant ends there --, its value modulo
%% 2^64, unsigned by its suffix or where only an unsigned type holds it
pp_ev_num(Cs0, Ts, L, Lv, V, R) :- \+ ccl_lang(cpp), \+ ccl_c_at_least(23), append(Pre, [0''|Post], Cs0), !,
    findall(q, member(0'', Post), Qs), length(Qs, NQ), ( NQ mod 2 =:= 0, \+ ( member(tok(lit, A, _), Ts), atom_codes(A, As), memberchk(0'', As) ) -> pp_ev_warn(yes, L, ['missing terminating \' character'], ' [-Winvalid-pp-token]') ; true ), pp_ev_num(Pre, [tok(other, 0'', L)|Ts], L, Lv, V, R).
pp_ev_num(Cs, Ts, L, Lv, v(X, U, none), Ts) :-
    ( \+ pp_plain_int(Cs), pp_num_fault(Cs, W) -> pp_num_words(W, Xs), pp_ev_fail(L, Xs) ; true ),
    pp_ev_radix(Cs, Rx, Ds0), pp_ev_digits(Ds0, Rx, Ds, Sf),
    (   Sf = [S0|_], ( memberchk(S0, [0'., 0'p, 0'P]) ; Rx =< 10, memberchk(S0, [0'e, 0'E]) ; Rx =< 10, Rx =\= 2, memberchk(S0, [0'f, 0'F]) ) -> pp_ev_fail(L, ['floating point literal in preprocessor expression'])
    ;   member(I, [0'i, 0'I, 0'j, 0'J]), memberchk(I, Sf), \+ pp_ud_suffix(Sf) -> pp_ev_fail(L, ['floating point literal in preprocessor expression'])
    ;   pp_ud_suffix(Sf) -> pp_ev_fail(L, ['integer literal with user-defined suffix cannot be used in preprocessor constant expression'])
    ;   true ),
    foldl(pp_ev_digit(Rx), Ds, 0, X), ( ( memberchk(0'u, Sf) ; memberchk(0'U, Sf) ) -> U0 = yes ; U0 = no ),
    (   pp_ev_past64(Rx, Ds) -> ( Lv == yes -> pp_ev_fail(L, ['integer literal is too large to be represented in any integer type']) ; U = yes )
    ;   U0 == no, X < 0 -> U = yes, ( Rx =:= 10 -> pp_ev_warn(Lv, L, ['integer literal is too large to be represented in a signed integer type, interpreting as unsigned'], ' [-Wimplicitly-unsigned-literal]') ; true )
    ;   U = U0 ).
pp_ev_radix([0'0, X|Ds], 16, Ds) :- ( X =:= 0'x ; X =:= 0'X ), !.
pp_ev_radix([0'0, X|Ds], 2, Ds) :- ( X =:= 0'b ; X =:= 0'B ), !.
pp_ev_radix([0'0|Ds], 8, Ds) :- \+ ( append(Zs, [C|_], Ds), \+ ( member(Z, Zs), \+ ( Z >= 0'0, Z =< 0'9 ) ), memberchk(C, [0'., 0'e, 0'E]) ), !.
pp_ev_radix(Ds, 10, Ds).
pp_ev_digits([0''|Cs], Rx, Ds, Sf) :- !, pp_ev_digits(Cs, Rx, Ds, Sf).
pp_ev_digits([C|Cs], Rx, [D|Ds], Sf) :- ( C >= 0'0, C =< 0'9 -> D is C - 0'0 ; Rx =:= 16, pp_hex_digit(C) -> D is (C \/ 32) - 0'a + 10 ), D < Rx, !, pp_ev_digits(Cs, Rx, Ds, Sf).
pp_ev_digits(Sf, _, [], Sf).
pp_ev_digit(Rx, D, X0, X) :- pp_i64_op(*, X0, Rx, X1, _), pp_i64_op(+, X1, D, X, _).
%% ... more digits than 64 bits hold
pp_ev_past64(Rx, Ds0) :- pp_ev_no_zeros(Ds0, Ds), length(Ds, N), ( Rx =:= 16 -> N > 16 ; Rx =:= 2 -> N > 64 ; Rx =:= 8 -> ( N > 22 ; N =:= 22, Ds = [D|_], D > 1 ) ; N > 20 ; N =:= 20, Ds @> [1,8,4,4,6,7,4,4,0,7,3,7,0,9,5,5,1,6,1,5] ), !.
pp_ev_no_zeros([0|Ds0], Ds) :- !, pp_ev_no_zeros(Ds0, Ds).
pp_ev_no_zeros(Ds, Ds).
%% a character constant: its words (pp_lit_words/2), clang's EvaluateValue reading it by the parser's own CharLiteralParser: `#if 'ab' == 1'
%% is `multi-character character constant' at the directive, in an operand that `&&' or `||' does not evaluate too, a macro's with the
%% macro's note; `L'xy'' and a bad escape are its errors, and `''' is `invalid token at start of a preprocessor expression' after the
%% lexer's word. Its value as the reader's, unsigned for u and U, for C's u8 and C++20's, and for a plain or a wide one where the
%% target's type is
pp_ev_char(A, Pre, L, v(X, U, none)) :-
    ( atom_codes(A, Cs), append(_, [39, 39], Cs) -> pp_ev_fail(L, ['invalid token at start of a preprocessor expression']) ; true ),
    ( catch(pp_lit_words(A, Ws), _, fail) -> true ; Ws = [] ), ( member(lw(Er, error, _), Ws) -> pp_ev_fail(L, [Er]) ; true ),
    ( Ws == [] -> true ; pp_ev_lit_note(A, Nt), forall(member(lw(W, Fl, _), Ws), ( Nt == none -> pp_ev_warn(yes, L, [W], Fl) ; pp_says(F) -> pp_warn_note(F, L, [W], Fl, Nt) ; true )) ),
    pp_norm(tok(lit, A, L), T), phrase(ccl_cond_expr(E), [T], []), ccl_const_eval(E, X),
    ( ( Pre == [0'u] ; Pre == [0'U] ) -> U = yes ; Pre == [0'u, 0'8] -> ( ccl_lang(cpp), \+ ccl_std_at_least(20), \+ pp_defined('__CHAR_UNSIGNED__') -> U = no ; U = yes )
    ; Pre == [0'L] -> ( pp_defined('__WCHAR_UNSIGNED__') -> U = yes ; U = no ) ; pp_defined('__CHAR_UNSIGNED__') -> U = yes ; U = no ).
%% ... the note of the macro that writes it, where the directive's own tokens do not
pp_ev_lit_note(A, Nt) :- nb_current('$pp_ev_ts', Ts), \+ memberchk(tok(lit, A, _), Ts), member(tok(id, N, _), Ts), pp_macro(N, _, B), memberchk(tok(lit, A, _), B), pp_macro_place(N, DF, DL), !,
    atomic_list_concat(['expanded from macro \'', N, '\''], NT), Nt = note(DF, DL, NT).
pp_ev_lit_note(_, none).
%% the operators from Min's precedence on, clang's numbers: `,' 3 and `?' 4 the lowest, `:' 2, the end and `)' 0
pp_ev_sub(Ts, Min, V0, L, Lv, V, R) :- pp_ev_prec(Ts, V0, L, P), pp_ev_loop(P, Ts, Min, V0, L, Lv, V, R).
pp_ev_prec([], _, _, 0) :- !.
pp_ev_prec([T|_], V, L, P) :- ( pp_ev_tok(T, p, O), pp_ev_binop(O, P0) -> P = P0 ; pp_ev_tok(T, p, '('), V = v(_, _, N), N \== none -> pp_ev_fail(L, ['function-like macro \'', N, '\' is not defined']) ; pp_ev_fail(L, ['token is not a valid binary operator in a preprocessor subexpression']) ).
pp_ev_binop(O, P) :- memberchk(O-P, ['%'-14, '/'-14, '*'-14, '+'-13, '-'-13, '<<'-12, '>>'-12, '<='-11, '<'-11, '>='-11, '>'-11, '!='-10, '=='-10, '&'-9, '^'-8, '|'-7, '&&'-6, '||'-5, '?'-4, ','-3, ':'-2, ')'-0]).
pp_ev_loop(P, Ts, Min, V, _, _, V, Ts) :- P < Min, !.
pp_ev_loop(P, [T|Ts], Min, A, L, Lv, V, R) :- pp_ev_tok(T, p, O), A = v(AX, _, _),
    ( ( O == '&&', AX =:= 0 ; O == '||', AX =\= 0 ; O == '?', AX =:= 0 ) -> RLv = no ; RLv = Lv ),
    ( O == ':' -> pp_ev_fail(L, ['\':\' without preceding \'?\'']) ; true ),
    pp_ev_value(Ts, L, RLv, B0, R0), ( O == '?' -> Q = 3 ; Q is P + 1 ), pp_ev_sub(R0, Q, B0, L, RLv, B, R1),
    (   O == '?'
    ->  ( R1 = [C|R2], pp_ev_tok(C, p, ':') -> true ; pp_ev_unmatched(L, ['expected \':\''], ?) ), ( Lv == yes, AX =:= 0 -> CLv = yes ; CLv = no ),
        pp_ev_value(R2, L, CLv, D0, R3), pp_ev_sub(R3, 4, D0, L, CLv, D, R4), B = v(BX, BU, _), D = v(DX, DU, _), ( AX =:= 0 -> X = DX ; X = BX ), ( ( BU == yes ; DU == yes ) -> U = yes ; U = no ), N = v(X, U, none)
    ;   pp_ev_op(O, A, B, L, Lv, N), R4 = R1 ),
    pp_ev_prec(R4, N, L, P1), pp_ev_loop(P1, R4, Min, N, L, Lv, V, R).
%% one operator over its operands; the usual arithmetic conversions are none of a shift's, a comma's, `&&' and `||'
pp_ev_op(',', _, v(X, U, _), _, _, v(X, U, none)) :- !.
pp_ev_op('&&', v(A, _, _), v(B, _, _), _, _, v(X, no, none)) :- !, ( A =\= 0, B =\= 0 -> X = 1 ; X = 0 ).
pp_ev_op('||', v(A, _, _), v(B, _, _), _, _, v(X, no, none)) :- !, ( A =:= 0, B =:= 0 -> X = 0 ; X = 1 ).
pp_ev_op('<<', v(A, U, _), v(B, _, _), L, Lv, v(X, U, none)) :- !,
    ( ( B < 0 ; B > 63 ) -> X = 0, Ov = yes ; pp_i64_shl(A, B, X), ( pp_i64_shr(U, X, B, A) -> Ov = no ; Ov = yes ) ), pp_ev_overflow(Ov, Lv, L).
pp_ev_op('>>', v(A, U, _), v(B, _, _), L, Lv, v(X, U, none)) :- !, B1 is B /\ 0xFFFFFFFF, ( B1 > 63 -> pp_i64_shr(U, A, 63, X), Ov = yes ; pp_i64_shr(U, A, B1, X), Ov = no ), pp_ev_overflow(Ov, Lv, L).
pp_ev_op(O, v(A, UA, _), v(B, UB, _), L, Lv, v(X, U, none)) :- ( ( UA == yes ; UB == yes ) -> U0 = yes ; U0 = no ),
    ( U0 == yes -> pp_ev_to_unsigned(UA, A, left, L, Lv), pp_ev_to_unsigned(UB, B, right, L, Lv) ; true ),
    (   memberchk(O, ['<', '>', '<=', '>=', '==', '!=']) -> U = no, pp_ev_cmp(U0, A, B, C), ( pp_ev_rel(O, C) -> X = 1 ; X = 0 )
    ;   U = U0, ( memberchk(O, ['/', '%']), B =:= 0 -> ( Lv == yes -> ( O == '/' -> W = division ; W = remainder ), pp_ev_fail(L, [W, ' by zero in preprocessor expression']) ; X = 0 )
                ; pp_ev_arith(O, U, A, B, X, Ov), ( U == no -> pp_ev_overflow(Ov, Lv, L) ; true ) ) ).
pp_ev_overflow(yes, Lv, L) :- !, pp_ev_warn(Lv, L, ['integer overflow in preprocessor expression'], '').
pp_ev_overflow(_, _, _).
pp_ev_to_unsigned(no, X, Side, L, Lv) :- X < 0, !, pp_u64_atom(X, A), pp_ev_warn(Lv, L, [Side, ' side of operator converted from negative value to unsigned: ', X, ' to ', A], '').
pp_ev_to_unsigned(_, _, _, _, _).
pp_ev_cmp(yes, A, B, C) :- ( A < 0, B >= 0 ; A >= 0, B < 0 ), !, ( A < 0 -> C = (>) ; C = (<) ).
pp_ev_cmp(_, A, B, C) :- compare(C, A, B).
pp_ev_rel('<', <).  pp_ev_rel('>', >).  pp_ev_rel('<=', <).  pp_ev_rel('<=', =).  pp_ev_rel('>=', >).  pp_ev_rel('>=', =).  pp_ev_rel('==', =).  pp_ev_rel('!=', <).  pp_ev_rel('!=', >).
pp_ev_arith('&', _, A, B, X, no) :- !, X is A /\ B.
pp_ev_arith('|', _, A, B, X, no) :- !, X is A \/ B.
pp_ev_arith('^', _, A, B, X, no) :- !, X is A xor B.
pp_ev_arith('/', no, A, -1, X, Ov) :- !, pp_i64_op(-, 0, A, X, Ov).   % the least number by -1 alone overflows
pp_ev_arith('/', no, A, B, X, no) :- !, X is A // B.
pp_ev_arith('/', yes, A, B, X, no) :- !, pp_u64_div(A, B, X, _).
pp_ev_arith('%', no, _, -1, 0, no) :- !.
pp_ev_arith('%', no, A, B, X, no) :- !, X is A rem B.
pp_ev_arith('%', yes, A, B, X, no) :- !, pp_u64_div(A, B, _, X).
pp_ev_arith(O, _, A, B, X, Ov) :- pp_i64_op(O, A, B, X, Ov).
%% 64 BITS OVER A HOST WHOSE INTEGERS STOP AT 2^63 WITH AN ERROR: the sum, the difference and the product as they are where they fit, else
%% modulo 2^64 by halves of 32 bits, Ov yes
pp_i64_op(O, A, B, X, no) :- G =.. [O, A, B], catch(X0 is G, _, fail), !, X = X0.
pp_i64_op(+, A, B, X, yes) :- !, Lo is (A /\ 0xFFFFFFFF) + (B /\ 0xFFFFFFFF), Hi is (A >> 32) + (B >> 32) + (Lo >> 32), Lo1 is Lo /\ 0xFFFFFFFF, pp_i64_join(Hi, Lo1, X).
pp_i64_op(-, A, B, X, yes) :- !, Lo is (A /\ 0xFFFFFFFF) - (B /\ 0xFFFFFFFF), Hi is (A >> 32) - (B >> 32) + (Lo >> 32), Lo1 is Lo /\ 0xFFFFFFFF, pp_i64_join(Hi, Lo1, X).
pp_i64_op(*, A, B, X, yes) :- findall(P, ( member(K, [0, 16, 32, 48]), D is (B >> K) /\ 0xFFFF, Lo is (A /\ 0xFFFFFFFF) * D, Hi is ((A >> 32) * D + (Lo >> 32)) /\ 0xFFFFFFFF, Lo1 is Lo /\ 0xFFFFFFFF, pp_i64_join(Hi, Lo1, P0), pp_i64_shl(P0, K, P) ), Ps), foldl(pp_i64_plus, Ps, 0, X).
pp_i64_plus(A, B, X) :- pp_i64_op(+, A, B, X, _).
pp_i64_join(Hi, Lo, X) :- H1 is Hi /\ 0xFFFFFFFF, ( H1 >= 0x80000000 -> H is H1 - 0x100000000 ; H = H1 ), X is (H << 32) \/ Lo.
pp_i64_shl(A, 0, A) :- !.
pp_i64_shl(A, N, X) :- N1 is N - 1, pp_i64_op(+, A, A, A1, _), pp_i64_shl(A1, N1, X).
pp_i64_shr(_, A, 0, X) :- !, X = A.
pp_i64_shr(no, A, N, X) :- !, X0 is A >> N, X = X0.
pp_i64_shr(yes, A, N, X) :- N1 is 63 - N, X0 is ((A >> 1) /\ 0x7FFFFFFFFFFFFFFF) >> (N - 1), N1 >= 0, X = X0.
%% an unsigned quotient and remainder, and an unsigned value's digits
pp_u64_div(A, B, Q, R) :- ( B < 0 -> ( pp_ev_cmp(yes, A, B, <) -> Q = 0, R = A ; Q = 1, pp_i64_op(-, A, B, R, _) )
    ; A >= 0 -> Q is A // B, R is A mod B
    ; H is ((A >> 1) /\ 0x7FFFFFFFFFFFFFFF) // B, pp_i64_op(+, H, H, Q0, _), pp_i64_op(*, Q0, B, P, _), pp_i64_op(-, A, P, R0, _), ( pp_ev_cmp(yes, R0, B, <) -> Q = Q0, R = R0 ; pp_i64_op(+, Q0, 1, Q, _), pp_i64_op(-, R0, B, R, _) ) ).
pp_u64_atom(X, A) :- X >= 0, !, atom_number(A, X).
pp_u64_atom(X, A) :- pp_u64_div(X, 10, Q, R), atomic_list_concat([Q, R], A).
pp_defined_pass([], []).
pp_defined_pass([tok(id, defined, L), tok(p, '(', _), tok(K, N, _), tok(p, ')', _)|Ts], [tok(int, V, L)|Os]) :- ( K == id ; K == kw ), !, ( nb_current('$pp_marks', [_|_]), pp_says(MF) -> pg_mark_use(N, L, [], MF) ; true ), ( pp_defined(N) -> V = 1 ; V = 0 ), pp_defined_pass(Ts, Os).
pp_defined_pass([tok(id, defined, L), tok(K, N, _)|Ts], [tok(int, V, L)|Os]) :- ( K == id ; K == kw ), !, ( nb_current('$pp_marks', [_|_]), pp_says(MF) -> pg_mark_use(N, L, [], MF) ; true ), ( pp_defined(N) -> V = 1 ; V = 0 ), pp_defined_pass(Ts, Os).
pp_defined_pass([tok(id, B, L)|Ts], Os) :- memberchk(B, ['__has_include', '__has_include_next', '__has_embed']), nb_current('$pp_top', yes), pp_says(_), !, once(pp_has_lex(B, Ts, L, R)), ( R = v(V, Rest) -> Os = [tok(int, V, L)|Os1] ; R = Rest, Os = Os1 ), pp_defined_pass(Rest, Os1).
pp_defined_pass([tok(id, B, L), tok(p, '(', _)|Ts], [tok(int, V, L)|Os]) :- pp_builtin_name(B), pp_builtin_args(Ts, Args, Rest), !, pp_builtin_answer(B, Args, V), pp_defined_pass(Rest, Os).
pp_defined_pass([T|Ts], [T|Os]) :- pp_defined_pass(Ts, Os).
%% __has_include AND __has_embed READ THEIR OPERAND AS CLANG DOES (1.6.218; EvaluateHasIncludeCommon and EvaluateHasEmbed): `(', a header's name, for
%% __has_embed the parameters of #embed, `)', a fault its own error -- `missing ')' after '__has_include'', `expected "FILENAME" or <FILENAME>' --, and the
%% condition goes on at the token that stopped it, which is its operand then: v(V, Rest) or the tokens Rest. `#if __has_include()' said nothing
pp_has_lex(B, Ts0, L, R) :- ( B == '__has_include_next' -> pp_next_outside(include_next, L) ; true ), ( Ts0 = [tok(p, '(', _)|Ts1] -> Op = yes ; Ts1 = Ts0, Op = no, pp_dir_refuse(L, ['missing \'(\' after \'', B, '\'']) ),
    pp_has_front(Ts1, Ts), ( Ts = [T0|Ts2], pp_norm(T0, tok(str, S, _)) -> atom_codes(N, S), Nm = nm(local(N), Ts2) ; Ts = [tok(p, '<', _)|Ts2] -> ( append(As, [tok(p, '>', _)|Ts3], Ts2) -> append(As, [tok(p, '>', 0)], As1), pp_angle_(As1, Cs), atom_codes(N, Cs), Nm = nm(system(N), Ts3) ; Nm = open ) ; Nm = none ),
    (   Op == no, ( B == '__has_embed' ; Nm == none ) -> R = Ts1
    ;   Nm == open -> pp_dir_refuse(L, noted('expected \'>\'', 'to match this \'<\'')), R = []
    ;   Nm == none -> pp_dir_refuse(L, ['expected "FILENAME" or <FILENAME>']), ( B \== '__has_embed', Ts = [tok(p, ')', _)|R1] -> R = v(0, R1) ; R = Ts )
    ;   Nm = nm(Spec, Af0), pp_expand_all(Af0, Af),
        (   B == '__has_embed'
        ->  (   pp_embed_lex(Af, has, L, [], Ps, Af1)
            ->  ( Af1 = [tok(p, ')', _)|R1] -> ( memberchk(unknown-_, Ps) -> V = 0 ; pp_embed_there(Spec, Ps, V) ), R = v(V, R1) ; pp_has_unclosed(B, L), R = [] )
            ;   R = [] )
        ;   Af = [tok(p, ')', _)|R1] -> ( pp_spec_name(Spec, '') -> pp_dir_refuse(L, ['empty filename']), V = 0 ; ( B == '__has_include_next' -> How = next ; How = plain ), pp_has_there(Spec, How, V) ), R = v(V, R1)
        ;   pp_has_unclosed(B, L), R = Af ) ).
pp_has_unclosed(B, L) :- atomic_list_concat(['missing \')\' after \'', B, '\''], M), pp_dir_refuse(L, noted(M, 'to match this \'(\'')).
%% ... the operand as written, or its first tokens macro-replaced where no header's name begins it
pp_has_front(Ts0, Ts) :- ( Ts0 = [T0|_], pp_norm(T0, T), ( T = tok(str, _, _) ; T = tok(p, '<', _) ) -> Ts = Ts0 ; pp_expand_all(Ts0, Ts) ).
pp_builtin_args(Ts, Args, Rest) :- pp_builtin_args_(Ts, 1, [], Args, Rest).
pp_builtin_args_([tok(p, '(', L)|Ts], D, Acc, Args, Rest) :- !, D1 is D + 1, pp_builtin_args_(Ts, D1, [tok(p, '(', L)|Acc], Args, Rest).
pp_builtin_args_([tok(p, ')', _)|Ts], 1, Acc, Args, Ts) :- !, reverse(Acc, Args).
pp_builtin_args_([tok(p, ')', L)|Ts], D, Acc, Args, Rest) :- !, D1 is D - 1, pp_builtin_args_(Ts, D1, [tok(p, ')', L)|Acc], Args, Rest).
pp_builtin_args_([T|Ts], D, Acc, Args, Rest) :- pp_builtin_args_(Ts, D, [T|Acc], Args, Rest).
pp_builtin_answer('__has_include', Args, V) :- !, pp_has_include(Args, plain, V).
pp_builtin_answer('__has_include_next', Args, V) :- !, pp_has_include(Args, next, V).
pp_builtin_answer('__has_embed', Args, V) :- !, pp_has_embed(Args, V).
%% C23's `__has_c_attribute(x)' answers the standard attributes' dates ([[deprecated]] 201904 ... [[unsequenced]]
%% 202207), the `__x__' spellings alike, and 0 for anything else; ... AND C++'s `__has_cpp_attribute(x)' ITS STANDARD
%% ATTRIBUTES' (0.198; [cpp.cond]/5, clang 21's values at every level: [[nodiscard]] 201907, [[no_unique_address]] 201803 ...),
%% 0 for anything else, a scoped one (`clang::...', which this compiler drops) among them. It was 0 for every attribute:
%% `__has_cpp_attribute(nodiscard)' was false, and libc++ 18 defined `_LIBCPP_NO_UNIQUE_ADDRESS' as nothing, where clang++'s
%% build lays its views' members `[[__no_unique_address__]]' (libc++ 21 writes the attribute whatever the answer)
pp_builtin_answer('__has_c_attribute', Args, V) :- ccl_lang(c), !, ( pp_attr_name(Args, N), ( atom(N) -> pp_c_attribute(N, V0) ; N = scoped(S, A), pp_attr_vendor(S, Vn), ( Vn == gnu, pp_vendor_attribute(gnu, A) -> true ; Vn \== gnu, pp_c_clang_attribute(A) -> true ; pp_prog_attr(b(Vn), A) ), V0 = 1 ) -> V = V0 ; V = 0 ).   % ... a GNU one too (0.205, below), as clang answers it in C
pp_builtin_answer('__has_cpp_attribute', Args, V) :- ccl_lang(cpp), !, ( pp_attr_name(Args, N), pp_cpp_attr_value(N, V0) -> V = V0 ; V = 0 ).
%% ... AND GCC'S `__has_attribute(x)' 1 FOR AN ATTRIBUTE THIS COMPILER RECOGNIZES IN THE `__attribute__((x))' FORM (0.221; clang's
%% answer for each attribute it knows): one it honours -- `packed', `aligned', `vector_size', `ext_vector_type' -- and one
%% whose meaning is a diagnostic, an optimization's hint or the debug information, which reading and dropping implements (the
%% `gnu' list of `__has_cpp_attribute', 0.205), its name with or without its underscores; 0 for any other, `weak', `section',
%% `constructor', `cleanup' and `visibility' among them, which the reader drops and a program would lean on. It was 0 for every
%% attribute: a program's `#if __has_attribute(packed)' took its other branch, a layout clang's build does not lay, and libc++
%% defined `_LIBCPP_PACKED', `_LIBCPP_NOALIAS' and `_LIBCPP_NOINLINE' as nothing where clang++'s build writes the attributes
pp_builtin_answer('__has_attribute', Args, V) :- !, ( pp_attr_name(Args, N), atom(N), ( pp_gnu_attribute(N) ; pp_prog_attr(g, N) ) -> V = 1 ; V = 0 ).
%% `__has_extension(c_atomic)' answers 1 (0.100): libc++ decides its <atomic> by `__has_feature(cxx_atomic) ||
%% __has_extension(c_atomic) || __has_keyword(_Atomic)', and with all three 0 it defines NO implementation
%% (`template_without_body(__cxx_atomic_base_impl)'); this compiler has C11's `_Atomic(T)' and the `__c11_atomic_*'
%% builtins (0.99), which is exactly the road _LIBCPP_HAS_C_ATOMIC_IMP takes. ... AND `datasizeof' answers 1 (0.112), as
%% clang's does: libc++ 18 takes a type's size without its tail padding from `__datasizeof(T)' (folded by cpp_trait),
%% where its fallback is a member template's explicit specialization the desugaring does not fold, and
%% `__libcpp_datasizeof<T>::value' -- every trivially copyable range copied through `__constexpr_memmove' -- was an
%% undefined symbol at the link. The two extensions answered; every other feature, extension and attribute keeps its 0
%% (the plainest path)
%% ... AND C'S OWN FEATURES (1.6.82; clang's Features.def): `__has_feature(c_static_assert)' and the five beside it are 1 in C
%% from C11, and `__has_extension' of each is 1 at every level of both languages, as clang answers them; they were 0
pp_builtin_answer(B, [tok(_, F, _)], 1) :- memberchk(B, ['__has_feature', '__has_extension']), pp_san_feature(F), !.   % the sanitizers that the command turns on (1.6.214, library(ccl_san))
pp_builtin_answer('__has_feature', [tok(_, F, _)], V) :- pp_c_feature(F), !, ( ccl_lang(c), ccl_c_at_least(11) -> V = 1 ; V = 0 ).
pp_builtin_answer('__has_extension', [tok(_, F, _)], 1) :- pp_c_feature(F), !.
pp_builtin_answer('__has_extension', [tok(_, c_atomic, _)], 1) :- !.
pp_builtin_answer('__has_extension', [tok(_, datasizeof, _)], 1) :- !.
%% ... AND THE FEATURES OF THE ATTRIBUTES' MESSAGES (1.6.161; clang's Features.def, 1 for both and at every level of both
%% languages): `deprecated("m")' and `unavailable("m")' say their messages and an enumerator takes attributes, as this
%% compiler's words do since 1.6.125; glibc's `__attribute_deprecated_msg__' was the plain `deprecated', the Mac's gate's
%% C library part found it
pp_builtin_answer(B, [tok(_, F0, _)], 1) :- memberchk(B, ['__has_feature', '__has_extension']), atom(F0), pp_attr_plain(F0, F), memberchk(F, [attribute_deprecated_with_message, attribute_unavailable_with_message, enumerator_attributes, attribute_ext_vector_type]), !.   % `__x__' as x, as clang reads a feature's name
%% ... AND THE FEATURES AND THE ATTRIBUTES OF APPLE'S HEADERS (1.6.161; clang 23's Features.def and Attr.td): on every target
%% since 1.6.162, as clang answers them -- libc++'s `_LIBCPP_DIAGNOSE_NULLPTR' is `_Nonnull' on Linux too --, on a Darwin target before:
%% `__has_feature' and `__has_extension' of the nullability qualifiers (`_Nonnull' and kin, which the reader takes and drops),
%% of `assume_nonnull' and of the availability attribute and its messages are 1; on every target `__has_extension' of C's fixed
%% enum type and of `#pragma clang attribute' push and pop, and in C++ both of `cxx_strong_enums'; and `__has_attribute' of
%% Swift's, Objective-C's, CoreFoundation's and the OS's annotations, of `not_tail_called' and of `sized_by', each a hint whose
%% reading and dropping implements it (pp_hint_attribute/1). Each was 0: Apple's <AvailabilityInternal.h>, <os/base.h> and
%% <sys/cdefs.h> took a compiler's branches with none, and the Mac gate's macros of 78 headers differed from clang's. `blocks'
%% stays 0 (libc++'s blocks runtime), and so do `overloadable', `internal_linkage', `visibility' and `weak_import', whose meaning
%% the compiler has not (RULES.md's Not done)
pp_builtin_answer(B, [tok(_, F0, _)], 1) :- memberchk(B, ['__has_feature', '__has_extension']), atom(F0), pp_attr_plain(F0, blocks), !, ccl_blocks_on.   % clang's blocks, by the flag or by Apple's targets (1.6.214)
pp_builtin_answer(B, [tok(_, F0, _)], 1) :- memberchk(B, ['__has_feature', '__has_extension']), atom(F0), pp_attr_plain(F0, F), pp_apple_feature(B, F), !.
%% CLANG'S `__has_constexpr_builtin(X)' (1.6.196; clang's Language Extensions): 1 for a builtin that a constant expression may call --
%% clang 23's answer for each name of its own library, the same on x86-64 and aarch64 --, a name of the preprocessor in C and C++,
%% which `#ifdef' found undefined. In a library header's text it is 0, as libc++'s own fallback for a compiler without it has it:
%% this compiler's evaluator folds not all of them, and libc++ 18's <cmath> has a road beside each
pp_builtin_answer('__has_constexpr_builtin', [tok(_, B, _)], 1) :- atom(B), pp_current_file(F), ccl_prog_file(F), pp_cx_builtin(B), !.
%% ... IN THE PROGRAM'S OWN TEXT CLANG'S KEYWORDS ARE NO IDENTIFIERS AND A NAME THAT IS NO BUILTIN OF CLANG'S HAS NONE (1.6.286; library/ccl_hasbi.pl, by module/gen-hasbi.pl): `__is_identifier(int)' was
%% 1, and `__has_builtin(nosuch)' too, so that a program's own fallback was passed over. A library header's text keeps the answers that its roads are held to
pp_builtin_answer('__is_identifier', [tok(K, N, _)|_], V) :- pp_own_question, !, ( ( K == kw ; pp_clang_name(kwd, N) ) -> V = 0 ; V = 1 ).
pp_builtin_answer('__has_builtin', [tok(_, B, _)], V) :- pp_own_question, atom(B), !, ( pp_no_builtin(B) -> V = 0 ; memberchk(B, ['__builtin_operator_new', '__builtin_operator_delete']) -> V = 201802 ; pp_machine_name(B, R) -> V = R ; pp_clang_name(hb, B) -> V = 1 ; V = 0 ).
pp_builtin_answer('__is_identifier', _, 1) :- !.
pp_builtin_answer('__has_builtin', [tok(_, B, _)], 0) :- pp_no_builtin(B), !.        % A BUILTIN THIS COMPILER DOES NOT PROVIDE answers 0, and libc++ takes the branch it writes for a compiler without it (0.126)
pp_builtin_answer('__has_builtin', _, 1) :- !.                                    % LLVM's builtins are there (libc++'s other branch is an #error)
pp_builtin_answer('__is_target_arch', [tok(_, A, _)], V) :- !, pp_arch(Arch), ( A == Arch -> V = 1 ; V = 0 ).
pp_builtin_answer('__is_target_vendor', [tok(_, V0, _)], V) :- !, pp_os(O), ( O == darwin, V0 == apple -> V = 1 ; O == linux, V0 == pc -> V = 1 ; V = 0 ).
pp_builtin_answer('__is_target_environment', [tok(_, E, _)], V) :- !, pp_os(O), ( O == linux, E == gnu -> V = 1 ; V = 0 ).
pp_builtin_answer('__is_target_os', [tok(_, OS, _)], V) :- !, pp_os(O), ( O == darwin, memberchk(OS, [macos, darwin, macosx]) -> V = 1 ; O == linux, OS == linux -> V = 1 ; V = 0 ).
pp_builtin_answer(_, _, 0).                                                       % features, attributes, warnings, modules: the plainest path
pp_own_question :- pp_current_file(F), ccl_prog_file(F), !.
pp_clang_name(T, N) :- ( nb_current('$pp_hasbi', yes) -> true ; ensure_loaded(library(ccl_hasbi)), nb_setval('$pp_hasbi', yes) ), ( ccl_lang(cpp) -> L = cpp ; L = c ), ( T == hb -> ccl_hb(N, L0, M, G, A) ; ccl_kwd(N, L0, M, G, A) ),
    ( L0 == any ; L0 == L ), ( M == any -> true ; L == cpp -> ccl_std_at_least(M) ; ccl_c_at_least(M) ), ( G == any -> true ; \+ nb_current('$ccl_iso', yes) ), ( A == any -> true ; pp_arch(A0), ( memberchk(A0, [arm64, aarch64]) -> A == aarch64 ; A == x86_64 ) ), !.
%% ... one machine's instructions, by its own table and the build's features
pp_machine_name(B, V) :- member(P, ['__builtin_ia32_', '__builtin_neon_', '__builtin_arm_', '__builtin_sve_', '__builtin_sme_']), sub_atom(B, 0, _, _, P), !, ( catch(ccl_tb_row(B, tb(_, _, F, _, _)), _, fail), ( F == '' -> true ; catch(ir_tb_has(F), _, fail) -> true ; \+ catch(dr_cpu_x86, _, fail) ) -> V = 1 ; V = 0 ).
pp_san_feature(undefined_behavior_sanitizer_finegrained_feature_checks).
pp_san_feature(F) :- nb_current('$san_marks', On), On \== [], ( F == undefined_behavior_sanitizer -> san_group(undefined, Us), member(K, Us), memberchk(K, On) ; F == shift_sanitizer -> member(K, ['shift-base', 'shift-exponent']), memberchk(K, On) ; F == safe_stack -> memberchk('safe-stack', On) ; memberchk(F, [memory_sanitizer, leak_sanitizer]) -> atom_concat(K, '_sanitizer', F), memberchk(K, On) ; san_group(undefined, Us), member(K, On), memberchk(K, Us), atomic_list_concat(Ps, '-', K), atomic_list_concat(Ps, '_', K1), atom_concat(K1, '_sanitizer', F) ), !.
pp_c_feature(F) :- memberchk(F, [c_alignas, c_alignof, c_atomic, c_generic_selections, c_static_assert, c_thread_local]).
pp_gnu_attribute(N) :- pp_vendor_attribute(gnu, N), !.
pp_gnu_attribute(N) :- pp_vendor_attribute(clang, N), !.   % clang's own, which `__attribute__((NAME))' spells too (1.6.166): `disable_tail_calls' and `unsafe_buffer_usage' of Apple's <sys/cdefs.h> among them
pp_gnu_attribute(N) :- memberchk(N, [vector_size, ext_vector_type]), !.
pp_gnu_attribute(abi_tag) :- ccl_lang(cpp).   % GCC's `abi_tag' on a class, which the mangler spells (0.236); C++'s alone, as clang answers
pp_gnu_attribute(N) :- memberchk(N, [enable_if, pass_object_size]).   % clang's candidates (1.6.196, ccl_enif_of/2): libc++ asks the first for its const overloads of a C library without them, a Mac's
pp_gnu_attribute(overloadable).   % clang's, C's functions of one name (1.6.196): Apple's <os/base.h> asks it for OS_OVERLOADABLE
pp_gnu_attribute(N) :- pp_hint_attribute(N), !.
pp_apple_feature(_, F) :- memberchk(F, [nullability, nullability_on_arrays, nullability_on_classes, nullability_nullable_result, assume_nonnull,
    attribute_availability, attribute_availability_with_message, attribute_availability_app_extension, attribute_availability_swift,
    attribute_availability_with_strict, attribute_availability_with_replacement, attribute_availability_tvos, attribute_availability_watchos,
    attribute_availability_driverkit, attribute_availability_in_templates, attribute_availability_with_version_underscores]).
pp_apple_feature('__has_extension', F) :- memberchk(F, [cxx_fixed_enum, pragma_clang_attribute_external_declaration]).
pp_apple_feature(_, cxx_strong_enums) :- ccl_lang(cpp).
pp_hint_attribute(N) :- memberchk(N, [swift_name, swift_private, swift_attr, swift_async, swift_error, swift_bridge, swift_newtype, swift_async_name,
    swift_async_error, swift_bridged_typedef, swift_objc_members, not_tail_called, objc_bridge, objc_bridge_mutable, objc_bridge_related,
    objc_root_class, cf_returns_retained, cf_returns_not_retained, cf_consumed, cf_audited_transfer, cf_unknown_transfer, ns_returns_retained,
    ns_returns_not_retained, ns_returns_autoreleased, ns_consumed, ns_consumes_self, os_returns_retained, os_returns_not_retained, os_consumed,
    os_consumes_this, os_returns_retained_on_zero, os_returns_retained_on_non_zero, sized_by, sized_by_or_null, counted_by_or_null]).

pp_cx_builtin(B) :- atom_concat('__builtin_', N, B), !, ( pp_cx_builtins(Ns), memberchk(N, Ns) -> true ; N == is_constant_evaluated, ccl_lang(cpp) ).
pp_cx_builtin(B) :- pp_cx_plain(Ns), memberchk(B, Ns), !.
pp_cx_builtin(B) :- ccl_lang(cpp), !, memberchk(B, ['__addressof', addressof, as_const, forward, forward_like, move, move_if_noexcept]).
pp_cx_builtin(B) :- ccl_c_at_least(23), atom_concat(S, T, B), memberchk(T, ['_uc', '_us', '_ui', '_ul', '_ull']), atom_concat(stdc_, S1, S), \+ memberchk(S1, [rotate_left, rotate_right]), atom_concat(stdc_, S1, S2), pp_cx_builtins(Ns), memberchk(S2, Ns), !.   % C23's <stdbit.h>
pp_cx_plain(['__arithmetic_fence', '__atomic_always_lock_free', '__atomic_is_lock_free', '__c11_atomic_is_lock_free', bcmp, memchr, memcmp, memcpy, memmove, strchr, strcmp, strlen, strncmp, wcschr, wcscmp, wcslen, wcsncmp, wmemchr, wmemcmp, wmemcpy, wmemmove]).
pp_cx_builtins([
    '__CFStringMakeConstantString', '__NSStringMakeConstantString', abs, add_overflow, addc, addcb, addcl, addcll,
    addcs, addressof, align_down, align_up, assume, assume_aligned, assume_separate_storage, bcmp, bitreverse16,
    bitreverse32, bitreverse64, bitreverse8, bitreverseg, bswap16, bswap32, bswap64, bswapg, char_memchr,
    classify_type, clrsb, clrsbl, clrsbll, clz, clzg, clzl, clzll, clzs, complex, constant_p, convertvector, copysign,
    copysignf, copysignf128, copysignl, ctz, ctzg, ctzl, ctzll, ctzs, dynamic_object_size, eh_return_data_regno,
    elementwise_abs, elementwise_add_sat, elementwise_bitreverse, elementwise_clmul, elementwise_clzg,
    elementwise_ctzg, elementwise_fma, elementwise_fshl, elementwise_fshr, elementwise_max, elementwise_min,
    elementwise_pdep, elementwise_pext, elementwise_popcount, elementwise_sub_sat, expect, expect_with_probability,
    fabs, fabsf, fabsf128, fabsl, ffs, ffsl, ffsll, fmax, fmaxf, fmaxf128, fmaxf16, fmaximum_num, fmaximum_numf,
    fmaximum_numf128, fmaximum_numf16, fmaximum_numl, fmaxl, fmin, fminf, fminf128, fminf16, fminimum_num,
    fminimum_numf, fminimum_numf128, fminimum_numf16, fminimum_numl, fminl, fpclassify, function_start, huge_val,
    huge_valf, huge_valf128, huge_valf16, huge_vall, inf, infer_alloc_token, inff, inff128, inff16, infl, invoke,
    is_aligned, isfinite, isfpclass, isgreater, isgreaterequal, isinf, isinf_sign, isless, islessequal, islessgreater,
    isnan, isnormal, issignaling, issubnormal, isunordered, iszero, labs, launder, llabs, memchr, memcmp, memcpy,
    memmove, mul_overflow, nan, nanf, nanf128, nanf16, nanl, nans, nansf, nansf128, nansf16, nansl, object_size,
    operator_delete, operator_new, os_log_format_buffer_size, parity, parityl, parityll, popcount, popcountg,
    popcountl, popcountll, ptrauth_sign_constant, ptrauth_string_discriminator, reduce_add, reduce_and, reduce_max,
    reduce_min, reduce_mul, reduce_or, reduce_xor, rotateleft16, rotateleft32, rotateleft64, rotateleft8,
    rotateright16, rotateright32, rotateright64, rotateright8, sadd_overflow, saddl_overflow, saddll_overflow,
    shufflevector, signbit, signbitf, signbitl, smul_overflow, smull_overflow, smulll_overflow, ssub_overflow,
    ssubl_overflow, ssubll_overflow, stdc_bit_ceil, stdc_bit_floor, stdc_bit_width, stdc_count_ones, stdc_count_zeros,
    stdc_first_leading_one, stdc_first_leading_zero, stdc_first_trailing_one, stdc_first_trailing_zero,
    stdc_has_single_bit, stdc_leading_ones, stdc_leading_zeros, stdc_rotate_left, stdc_rotate_right,
    stdc_trailing_ones, stdc_trailing_zeros, strchr, strcmp, strlen, strncmp, sub_overflow, subc, subcb, subcl,
    subcll, subcs, uadd_overflow, uaddl_overflow, uaddll_overflow, umul_overflow, umull_overflow, umulll_overflow,
    usub_overflow, usubl_overflow, usubll_overflow, wcschr, wcscmp, wcslen, wcsncmp, wmemchr, wmemcmp, wmemcpy,
    wmemmove]).

%% THE BUILTINS LIBC++ HAS A FALLBACK FOR AND THIS COMPILER DOES NOT PROVIDE (0.126). Every other `__has_builtin' is 1 (the
%% lowering and the desugaring answer them, and libc++'s other branch is often an #error). libc++ 21 writes
%% `common_type' on clang's template `__builtin_common_type<__common_type_t, __type_identity, __empty, _Args...>' where it
%% is there, and on the `decltype(true ? declval<_Tp>() : declval<_Up>())' specializations of libc++ 18 where it is not:
%% the second is the one this desugaring runs: clang's template has no body here, and `common_type_t<_Tp, _Up>' refused
%% `template_without_body' -- `std::accumulate' and the rest of <numeric>, the comparisons of `unique_ptr', the `std::atomic'
%% operations of C++20 and the visitation table of `std::variant' (stdnumeric, stdptrcmp, stdatomic20, stdvariant).
%% `__builtin_clear_padding' (0.194) is GCC's, and clang 18, 21 and 22 do not have it: libc++ 21's atomic_ref then clears no
%% padding and compares the whole object in its compare-exchange, the branch clang++'s build takes.
pp_no_builtin('__builtin_common_type').
pp_no_builtin('__builtin_clear_padding').
pp_attr_name([tok(_, N0, _)], N) :- pp_attr_plain(N0, N).
pp_attr_name([tok(_, S0, _), tok(p, ':', _), tok(p, ':', _), tok(_, N0, _)], scoped(S, N)) :- pp_attr_plain(S0, S), pp_attr_plain(N0, N).   % `::' is two colons to C's lexer
pp_attr_name([tok(_, S0, _), tok(p, '::', _), tok(_, N0, _)], scoped(S, N)) :- pp_attr_plain(S0, S), pp_attr_plain(N0, N).
pp_attr_plain(N0, N) :- ( atom_concat('__', X, N0), atom_concat(N1, '__', X) -> N = N1 ; N = N0 ).
pp_c_attribute(deprecated, 201904).  pp_c_attribute(fallthrough, 201904).  pp_c_attribute(maybe_unused, 201904).
pp_c_attribute(nodiscard, 202003).   pp_c_attribute(noreturn, 202202).     pp_c_attribute('_Noreturn', 202202).
pp_c_attribute(unsequenced, 202207). pp_c_attribute(reproducible, 202207).
pp_cpp_attribute(assume, 202207).              pp_cpp_attribute(carries_dependency, 200809). pp_cpp_attribute(deprecated, 201309).
pp_cpp_attribute(fallthrough, 201603).         pp_cpp_attribute(likely, 201803).             pp_cpp_attribute(maybe_unused, 201603).
pp_cpp_attribute(no_unique_address, 201803).   pp_cpp_attribute(nodiscard, 201907).          pp_cpp_attribute(noreturn, 200809).
pp_cpp_attribute(unlikely, 201803).
%% ... AND A VENDOR'S ATTRIBUTE THIS COMPILER RECOGNIZES IS 1 (0.205; [cpp.cond]/5: an attribute the implementation recognizes
%% and the standard does not specify has an implementation-defined value; clang 21's, which are 1): one whose meaning is a
%% diagnostic, an optimization's hint or the debug information -- `gnu::unused', `gnu::always_inline', `clang::fallthrough',
%% `clang::lifetimebound', the thread-safety analysis' -- which reading and dropping implements, in its `gnu' or `__gnu__'
%% and its `clang' or `_Clang' spellings, its name with or without its underscores, and `gnu::packed' and `gnu::aligned',
%% which the reader honours in that form as in GCC's (ccl_skip_attr//0). One that changes what a program does and that
%% the reader drops in that form (`gnu::vector_size', `gnu::weak', `gnu::section',
%% `gnu::used', `gnu::visibility', `clang::trivial_abi', `clang::no_destroy', `clang::musttail', `clang::internal_linkage')
%% stays 0. A scoped attribute was 0 for every vendor: a program's
%% `#if __has_cpp_attribute(clang::fallthrough)' took its other branch where clang++'s build takes the first. libc++ 21 asks
%% `_Clang::__lifetimebound__', `__preferred_name__', `__no_specializations__' and the capabilities and writes them into its
%% declarations, which the reader drops; `__no_destroy__' stays its fallback
pp_cpp_attr_value(N, V) :- atom(N), !, pp_cpp_attribute(N, V).
pp_cpp_attr_value(scoped(S, N), 1) :- pp_attr_vendor(S, Ns), pp_vendor_attribute(Ns, N), !.
pp_cpp_attr_value(scoped(S, N), 1) :- pp_attr_vendor(S, Ns), pp_prog_attr(b(Ns), N), !.
pp_cpp_attr_value(scoped(S, abi_tag), 1) :- pp_attr_vendor(S, gnu).   % `[[gnu::abi_tag(...)]]' (0.236)
%% ... AND IN THE PROGRAM'S OWN TEXT THE ANSWER IS CLANG'S (1.6.196; clang 23's for each name, language and machine, library/ccl_attrs.pl's
%% ccl_attr_has/4): `#if __has_attribute(visibility)' and `... (tls_model)', `(nodebug)', `(acquired_after)' took the other branch.
%% An attribute that changes what a program does and that the compiler honours not is 0 still (pp_attr_unmet/1), and a library
%% header is answered as before, by what the compiler was proved to take of it
pp_prog_attr(Key, N) :- atom(N), pp_current_file(F), ccl_prog_file(F), \+ pp_attr_unmet(N), ( nb_current('$dr_attrs', yes) -> true ; ensure_loaded(library(ccl_attrs)), nb_setval('$dr_attrs', yes) ),
    ( ccl_lang(cpp) -> Lang = cpp ; Lang = c ), ( catch(pp_arch(A0), _, fail), memberchk(A0, [arm64, aarch64]) -> Arch = aarch64 ; Arch = x86_64 ), member(L, [any, Lang]), member(A, [any, Arch]), ccl_attr_has(N, Key, L, A), !.
pp_attr_unmet(target_version) :- !, \+ pp_arch(arm64).   % aarch64's (1.6.214, library(ccl_mv))
pp_attr_unmet(N) :- memberchk(N, [cpu_dispatch, cpu_specific,
    interrupt, no_caller_saved_registers, personality,
    aarch64_sve_pcs, arm_sve_vector_bits, intel_ocl_bicc, matrix_type, neon_vector_type, neon_polyvector_type, code_model,
    pointer_field_protection, overflow_behavior, blocks, trivial_abi, clang_builtin_alias, builtin_alias, wasm_funcref]).
pp_attr_vendor(gnu, gnu).
pp_attr_vendor(clang, clang).
pp_attr_vendor('_Clang', clang).
pp_vendor_attribute(gnu, A) :- memberchk(A, [unused, always_inline, noinline, cold, hot, deprecated, warn_unused_result, format, format_arg, nonnull,
    returns_nonnull, pure, const, noreturn, malloc, flatten, artificial, nothrow, fallthrough, leaf, error, warning, may_alias, packed, aligned,
    cleanup, constructor, destructor,   % the three the reader honours since 1.6.8 (the C reader's topic of GCC's attributes)
    weak, alias, section, gnu_inline, mode, transparent_union, used, retain,   % honoured since 1.6.39 to 1.6.104 (1.6.161)
    alloc_align, alloc_size, assume_aligned, nonstring, sentinel, no_sanitize, no_stack_protector,
    no_instrument_function]).   % a hint or a diagnostic, which reading and dropping implements (1.6.161)
%% ... BY THE SPELLING THAT CLANG GIVES EACH (1.6.166): `nocf_check' is x86's alone -- `__has_attribute(nocf_check)' is 0 on arm64,
%% where the Mac job's clang answered it so and the compiler 1 --, and the nine that clang spells for itself (noescape, minsize,
%% optnone, unavailable, counted_by, flag_enum, enum_extensibility, availability, diagnose_as_builtin) are `clang::NAME' and the
%% plain name, never `gnu::NAME': `__has_c_attribute(gnu::availability)' is 0 and `__has_c_attribute(clang::availability)' 1
pp_vendor_attribute(gnu, nocf_check) :- catch(pp_arch(x86_64), _, fail).
pp_vendor_attribute(clang, A) :- memberchk(A, [always_inline, noinline, warn_unused_result, fallthrough, lifetimebound, noescape, preferred_name,
    standalone_debug, no_specializations, capability, scoped_lockable, acquire_capability, acquire_shared_capability, release_capability,
    release_shared_capability, try_acquire_capability, try_acquire_shared_capability, requires_capability, ptrauth_vtable_pointer, assume,
    nomerge, noduplicate, optnone, minsize, unavailable, no_sanitize, disable_tail_calls, suppress, unsafe_buffer_usage,
    counted_by, flag_enum, enum_extensibility, availability, diagnose_as_builtin, no_stack_protector]).
%% clang's own attributes that C's `[[clang::NAME]]' has, of those that the compiler reads (clang 23's answers at -std=c23)
pp_c_clang_attribute(A) :- pp_vendor_attribute(clang, A), \+ memberchk(A, [warn_unused_result, fallthrough, preferred_name, standalone_debug, no_specializations, capability, scoped_lockable,
    acquire_capability, acquire_shared_capability, release_capability, release_shared_capability, try_acquire_capability, try_acquire_shared_capability, requires_capability]).
pp_has_include(Args0, How, V) :- pp_has_args(Args0, Args),
    (   Args = [tok(str, S, _)] -> atom_codes(N, S), Spec0 = local(N)
    ;   pp_angle_name(Args, N) -> Spec0 = system(N)
    ;   fail ),
    pp_has_there(Spec0, How, V).
pp_has_include(_, _, 0).
pp_has_there(Spec0, How, V) :-
    ( How == next, \+ ( pp_current_file(Fr0), pp_primary_file(Fr0) ) -> Spec = next(Spec0) ; Spec = Spec0 ),
    pp_current_file(From), ( ccl_resolve_include(Spec, From, P) -> V = 1, pp_dep_note(P), pp_find_note(Spec, From, P) ; pp_find_note(Spec, From, none), V = 0 ).   % a file of -M and its kin (1.6.183)
%% the operand of __has_include and __has_embed as written, or macro-replaced where it begins with no header name (C23
%% 6.10.1/4's second form, [cpp.cond]/4; 0.211: `__has_include(INC)' was 0)
pp_has_args(Args0, Args) :- pp_norm_all(Args0, Args1), ( pp_name_first(Args1) -> Args = Args1 ; pp_expand_all(Args0, Es), pp_norm_all(Es, Args) ).
pp_name_first([tok(str, _, _)|_]) :- !.
pp_name_first([tok(p, '<', _)|_]).
pp_angle_name([tok(p, '<', _)|Ts], N) :- pp_angle_(Ts, Cs), atom_codes(N, Cs).
pp_angle_([tok(p, '>', _)], []) :- !.
pp_angle_([T|Ts], Cs) :- pp_spell(T, C1), pp_angle_(Ts, C2), append(C1, C2, Cs).
%% what is left is numbers: an unknown name is 0, true 1, a spelled number its value
pp_plain_int([0'0]) :- !.
pp_plain_int([C|Cs]) :- C >= 0'1, C =< 0'9, pp_digits(Cs).                         % a leading 0 is octal or hex, a suffix or a point the lexer's
pp_digits([]).
pp_digits([C|Cs]) :- C >= 0'0, C =< 0'9, pp_digits(Cs).
pp_normalize([], []).
pp_normalize([tok(kw, true, L)|Ts], [tok(int, 1, L)|Os]) :- !, pp_normalize(Ts, Os).
pp_normalize([tok(id, _, L)|Ts], [tok(int, 0, L)|Os]) :- !, pp_normalize(Ts, Os).
pp_normalize([tok(kw, _, L)|Ts], [tok(int, 0, L)|Os]) :- !, pp_normalize(Ts, Os).
%% IN `#if' AN INT IS AN INTMAX_T (C 6.10.1/4, [cpp.cond]/12; 0.201): a hex, octal or binary literal with no `u' that the lexers
%% made an unsigned int, past INT_MAX (ccl_int_end//4), is signed there, as clang evaluates `#if 0x80000000 > -1'
pp_normalize([tok(num, Cs, L)|Ts], [tok(int, V, L)|Os]) :- \+ pp_plain_int(Cs), \+ ( member(C, Cs), ( C =:= 0'u ; C =:= 0'U ) ), pp_norm(tok(num, Cs, L), T), T = tok(uint, V, _), !, pp_normalize(Ts, Os).   % asked with T free: a bound output fails pp_norm/2 before it restores the lexer's mode
pp_normalize([T|Ts], [T1|Os]) :- pp_norm(T, T1), pp_normalize(Ts, Os).
pp_predef('TARGET_IPHONE_SIMULATOR', darwin, '0').
pp_predef('TARGET_OS_DRIVERKIT', darwin, '0').
pp_predef('TARGET_OS_EMBEDDED', darwin, '0').
pp_predef('TARGET_OS_FIRMWARE', darwin, '0').
pp_predef('TARGET_OS_IOS', darwin, '0').
pp_predef('TARGET_OS_IPHONE', darwin, '0').
pp_predef('TARGET_OS_LINUX', darwin, '0').
pp_predef('TARGET_OS_MAC', darwin, '1').
pp_predef('TARGET_OS_MACCATALYST', darwin, '0').
pp_predef('TARGET_OS_NANO', darwin, '0').
pp_predef('TARGET_OS_OSX', darwin, '1').
pp_predef('TARGET_OS_SIMULATOR', darwin, '0').
pp_predef('TARGET_OS_TV', darwin, '0').
pp_predef('TARGET_OS_UEFI', darwin, '0').
pp_predef('TARGET_OS_UIKITFORMAC', darwin, '0').
pp_predef('TARGET_OS_UNIX', darwin, '0').
pp_predef('TARGET_OS_VISION', darwin, '0').
pp_predef('TARGET_OS_WATCH', darwin, '0').
pp_predef('TARGET_OS_WIN32', darwin, '0').
pp_predef('TARGET_OS_WINDOWS', darwin, '0').
pp_predef('_LP64', any, '1').
pp_predef('__APPLE_CC__', darwin, '6000').
pp_predef('__APPLE__', darwin, '1').
pp_predef('__ENVIRONMENT_MAC_OS_X_VERSION_MIN_REQUIRED__', darwin, '$macos_min').   % the triple's deployment target (pp_macos_min/1, 1.6.160)
pp_predef('__ENVIRONMENT_OS_VERSION_MIN_REQUIRED__', darwin, '$macos_min').
pp_predef('__ATOMIC_ACQUIRE', any, '2').
pp_predef('__ATOMIC_ACQ_REL', any, '4').
pp_predef('__ATOMIC_CONSUME', any, '1').
pp_predef('__ATOMIC_RELAXED', any, '0').
pp_predef('__ATOMIC_RELEASE', any, '3').
pp_predef('__ATOMIC_SEQ_CST', any, '5').
pp_predef('__BLOCKS__', darwin, '1').
pp_predef('__BOOL_WIDTH__', any, '1').
pp_predef('__BYTE_ORDER__', any, '__ORDER_LITTLE_ENDIAN__').
pp_predef('__CHAR16_TYPE__', any, 'unsigned short').
pp_predef('__CHAR32_TYPE__', any, 'unsigned int').
pp_predef('__CHAR_BIT__', any, '8').
pp_predef('__CLANG_ATOMIC_BOOL_LOCK_FREE', any, '2').
pp_predef('__CLANG_ATOMIC_CHAR16_T_LOCK_FREE', any, '2').
pp_predef('__CLANG_ATOMIC_CHAR32_T_LOCK_FREE', any, '2').
pp_predef('__CLANG_ATOMIC_CHAR_LOCK_FREE', any, '2').
pp_predef('__CLANG_ATOMIC_INT_LOCK_FREE', any, '2').
pp_predef('__CLANG_ATOMIC_LLONG_LOCK_FREE', any, '2').
pp_predef('__CLANG_ATOMIC_LONG_LOCK_FREE', any, '2').
pp_predef('__CLANG_ATOMIC_POINTER_LOCK_FREE', any, '2').
pp_predef('__CLANG_ATOMIC_SHORT_LOCK_FREE', any, '2').
pp_predef('__CLANG_ATOMIC_WCHAR_T_LOCK_FREE', any, '2').
pp_predef('__CONSTANT_CFSTRINGS__', any, '1').
pp_predef('__DBL_DECIMAL_DIG__', any, '17').
pp_predef('__DBL_DENORM_MIN__', any, '4.9406564584124654e-324').
pp_predef('__DBL_DIG__', any, '15').
pp_predef('__DBL_EPSILON__', any, '2.2204460492503131e-16').
pp_predef('__DBL_HAS_DENORM__', any, '1').
pp_predef('__DBL_HAS_INFINITY__', any, '1').
pp_predef('__DBL_HAS_QUIET_NAN__', any, '1').
pp_predef('__DBL_MANT_DIG__', any, '53').
pp_predef('__DBL_MAX_10_EXP__', any, '308').
pp_predef('__DBL_MAX_EXP__', any, '1024').
pp_predef('__DBL_MAX__', any, '1.7976931348623157e+308').
pp_predef('__DBL_MIN_10_EXP__', any, '(-307)').
pp_predef('__DBL_MIN_EXP__', any, '(-1021)').
pp_predef('__DBL_MIN__', any, '2.2250738585072014e-308').
pp_predef('__DBL_NORM_MAX__', any, '1.7976931348623157e+308').
pp_predef('__DECIMAL_DIG__', any, '__LDBL_DECIMAL_DIG__').
pp_predef('__DYNAMIC__', darwin, '1').
pp_predef('__ENVIRONMENT_MAC_OS_X_VERSION_MIN_REQUIRED__', darwin, '260000').
pp_predef('__ENVIRONMENT_OS_VERSION_MIN_REQUIRED__', darwin, '260000').
pp_predef('__FINITE_MATH_ONLY__', any, '0').
pp_predef('__FLT16_DECIMAL_DIG__', any, '5').
pp_predef('__FLT16_DENORM_MIN__', any, '5.9604644775390625e-8F16').
pp_predef('__FLT16_DIG__', any, '3').
pp_predef('__FLT16_EPSILON__', any, '9.765625e-4F16').
pp_predef('__FLT16_HAS_DENORM__', any, '1').
pp_predef('__FLT16_HAS_INFINITY__', any, '1').
pp_predef('__FLT16_HAS_QUIET_NAN__', any, '1').
pp_predef('__FLT16_MANT_DIG__', any, '11').
pp_predef('__FLT16_MAX_10_EXP__', any, '4').
pp_predef('__FLT16_MAX_EXP__', any, '16').
pp_predef('__FLT16_MAX__', any, '6.5504e+4F16').
pp_predef('__FLT16_MIN_10_EXP__', any, '(-4)').
pp_predef('__FLT16_MIN_EXP__', any, '(-13)').
pp_predef('__FLT16_MIN__', any, '6.103515625e-5F16').
pp_predef('__FLT16_NORM_MAX__', any, '6.5504e+4F16').
pp_predef('__FLT_DECIMAL_DIG__', any, '9').
pp_predef('__FLT_DENORM_MIN__', any, '1.40129846e-45F').
pp_predef('__FLT_DIG__', any, '6').
pp_predef('__FLT_EPSILON__', any, '1.19209290e-7F').
pp_predef('__FLT_HAS_DENORM__', any, '1').
pp_predef('__FLT_HAS_INFINITY__', any, '1').
pp_predef('__FLT_HAS_QUIET_NAN__', any, '1').
pp_predef('__FLT_MANT_DIG__', any, '24').
pp_predef('__FLT_MAX_10_EXP__', any, '38').
pp_predef('__FLT_MAX_EXP__', any, '128').
pp_predef('__FLT_MAX__', any, '3.40282347e+38F').
pp_predef('__FLT_MIN_10_EXP__', any, '(-37)').
pp_predef('__FLT_MIN_EXP__', any, '(-125)').
pp_predef('__FLT_MIN__', any, '1.17549435e-38F').
pp_predef('__FLT_NORM_MAX__', any, '3.40282347e+38F').
pp_predef('__FLT_EVAL_METHOD__', any, '0').   % a builtin macro in clang (`#pragma clang fp eval_method' moves it), so no -dM lists it; 0 on both machines (0.194: <float.h>'s FLT_EVAL_METHOD)
pp_predef('__FLT_RADIX__', any, '2').
pp_predef('__FPCLASS_NEGINF', any, '0x0004').
pp_predef('__FPCLASS_NEGNORMAL', any, '0x0008').
pp_predef('__FPCLASS_NEGSUBNORMAL', any, '0x0010').
pp_predef('__FPCLASS_NEGZERO', any, '0x0020').
pp_predef('__FPCLASS_POSINF', any, '0x0200').
pp_predef('__FPCLASS_POSNORMAL', any, '0x0100').
pp_predef('__FPCLASS_POSSUBNORMAL', any, '0x0080').
pp_predef('__FPCLASS_POSZERO', any, '0x0040').
pp_predef('__FPCLASS_QNAN', any, '0x0002').
pp_predef('__FPCLASS_SNAN', any, '0x0001').
pp_predef('__GCC_ASM_FLAG_OUTPUTS__', any, '1').
pp_predef('__GCC_ATOMIC_BOOL_LOCK_FREE', any, '2').
pp_predef('__GCC_ATOMIC_CHAR16_T_LOCK_FREE', any, '2').
pp_predef('__GCC_ATOMIC_CHAR32_T_LOCK_FREE', any, '2').
pp_predef('__GCC_ATOMIC_CHAR_LOCK_FREE', any, '2').
pp_predef('__GCC_ATOMIC_INT_LOCK_FREE', any, '2').
pp_predef('__GCC_ATOMIC_LLONG_LOCK_FREE', any, '2').
pp_predef('__GCC_ATOMIC_LONG_LOCK_FREE', any, '2').
pp_predef('__GCC_ATOMIC_POINTER_LOCK_FREE', any, '2').
pp_predef('__GCC_ATOMIC_SHORT_LOCK_FREE', any, '2').
pp_predef('__GCC_ATOMIC_TEST_AND_SET_TRUEVAL', any, '1').
pp_predef('__GCC_ATOMIC_WCHAR_T_LOCK_FREE', any, '2').
pp_predef('__GCC_CONSTRUCTIVE_SIZE', any, '64').
pp_predef('__GCC_HAVE_DWARF2_CFI_ASM', any, '1').
pp_predef('__GCC_HAVE_SYNC_COMPARE_AND_SWAP_1', any, '1').
pp_predef('__GCC_HAVE_SYNC_COMPARE_AND_SWAP_16', any, '1').
pp_predef('__GCC_HAVE_SYNC_COMPARE_AND_SWAP_2', any, '1').
pp_predef('__GCC_HAVE_SYNC_COMPARE_AND_SWAP_4', any, '1').
pp_predef('__GCC_HAVE_SYNC_COMPARE_AND_SWAP_8', any, '1').
pp_predef('__GNUC_MINOR__', any, '2').
pp_predef('__GNUC_PATCHLEVEL__', any, '1').
pp_predef('__GNUC_STDC_INLINE__', c, '1').   % C's alone (0.194): C++ has __GNUC_GNU_INLINE__ (the `cpp' table)
pp_predef('__GNUC__', any, '4').
pp_predef('__GXX_ABI_VERSION', any, '1002').
pp_predef('__INT16_C(c)', any, 'c').
pp_predef('__INT16_C_SUFFIX__', any, '').
pp_predef('__INT16_FMTd__', any, '"hd"').
pp_predef('__INT16_FMTi__', any, '"hi"').
pp_predef('__INT16_MAX__', any, '32767').
pp_predef('__INT16_TYPE__', any, 'short').
pp_predef('__INT32_C(c)', any, 'c').
pp_predef('__INT32_C_SUFFIX__', any, '').
pp_predef('__INT32_FMTd__', any, '"d"').
pp_predef('__INT32_FMTi__', any, '"i"').
pp_predef('__INT32_MAX__', any, '2147483647').
pp_predef('__INT32_TYPE__', any, 'int').
pp_predef('__INT64_C(c)', any, 'c##LL').
pp_predef('__INT64_C_SUFFIX__', any, 'LL').
pp_predef('__INT64_FMTd__', any, '"lld"').
pp_predef('__INT64_FMTi__', any, '"lli"').
pp_predef('__INT64_MAX__', any, '9223372036854775807LL').
pp_predef('__INT64_TYPE__', any, 'long long int').
pp_predef('__INT8_C(c)', any, 'c').
pp_predef('__INT8_C_SUFFIX__', any, '').
pp_predef('__INT8_FMTd__', any, '"hhd"').
pp_predef('__INT8_FMTi__', any, '"hhi"').
pp_predef('__INT8_MAX__', any, '127').
pp_predef('__INT8_TYPE__', any, 'signed char').
pp_predef('__INTMAX_C(c)', any, 'c##L').
pp_predef('__INTMAX_C_SUFFIX__', any, 'L').
pp_predef('__INTMAX_FMTd__', any, '"ld"').
pp_predef('__INTMAX_FMTi__', any, '"li"').
pp_predef('__INTMAX_MAX__', any, '9223372036854775807L').
pp_predef('__INTMAX_TYPE__', any, 'long int').
pp_predef('__INTMAX_WIDTH__', any, '64').
pp_predef('__INTPTR_FMTd__', any, '"ld"').
pp_predef('__INTPTR_FMTi__', any, '"li"').
pp_predef('__INTPTR_MAX__', any, '9223372036854775807L').
pp_predef('__INTPTR_TYPE__', any, 'long int').
pp_predef('__INTPTR_WIDTH__', any, '64').
pp_predef('__INT_FAST16_FMTd__', any, '"hd"').
pp_predef('__INT_FAST16_FMTi__', any, '"hi"').
pp_predef('__INT_FAST16_MAX__', any, '32767').
pp_predef('__INT_FAST16_TYPE__', any, 'short').
pp_predef('__INT_FAST16_WIDTH__', any, '16').
pp_predef('__INT_FAST32_FMTd__', any, '"d"').
pp_predef('__INT_FAST32_FMTi__', any, '"i"').
pp_predef('__INT_FAST32_MAX__', any, '2147483647').
pp_predef('__INT_FAST32_TYPE__', any, 'int').
pp_predef('__INT_FAST32_WIDTH__', any, '32').
pp_predef('__INT_FAST64_FMTd__', any, '"lld"').
pp_predef('__INT_FAST64_FMTi__', any, '"lli"').
pp_predef('__INT_FAST64_MAX__', any, '9223372036854775807LL').
pp_predef('__INT_FAST64_TYPE__', any, 'long long int').
pp_predef('__INT_FAST64_WIDTH__', any, '64').
pp_predef('__INT_FAST8_FMTd__', any, '"hhd"').
pp_predef('__INT_FAST8_FMTi__', any, '"hhi"').
pp_predef('__INT_FAST8_MAX__', any, '127').
pp_predef('__INT_FAST8_TYPE__', any, 'signed char').
pp_predef('__INT_FAST8_WIDTH__', any, '8').
pp_predef('__INT_LEAST16_FMTd__', any, '"hd"').
pp_predef('__INT_LEAST16_FMTi__', any, '"hi"').
pp_predef('__INT_LEAST16_MAX__', any, '32767').
pp_predef('__INT_LEAST16_TYPE__', any, 'short').
pp_predef('__INT_LEAST16_WIDTH__', any, '16').
pp_predef('__INT_LEAST32_FMTd__', any, '"d"').
pp_predef('__INT_LEAST32_FMTi__', any, '"i"').
pp_predef('__INT_LEAST32_MAX__', any, '2147483647').
pp_predef('__INT_LEAST32_TYPE__', any, 'int').
pp_predef('__INT_LEAST32_WIDTH__', any, '32').
pp_predef('__INT_LEAST64_FMTd__', any, '"lld"').
pp_predef('__INT_LEAST64_FMTi__', any, '"lli"').
pp_predef('__INT_LEAST64_MAX__', any, '9223372036854775807LL').
pp_predef('__INT_LEAST64_TYPE__', any, 'long long int').
pp_predef('__INT_LEAST64_WIDTH__', any, '64').
pp_predef('__INT_LEAST8_FMTd__', any, '"hhd"').
pp_predef('__INT_LEAST8_FMTi__', any, '"hhi"').
pp_predef('__INT_LEAST8_MAX__', any, '127').
pp_predef('__INT_LEAST8_TYPE__', any, 'signed char').
pp_predef('__INT_LEAST8_WIDTH__', any, '8').
pp_predef('__INT_MAX__', any, '2147483647').
pp_predef('__INT_WIDTH__', any, '32').
pp_predef('__LDBL_HAS_DENORM__', any, '1').
pp_predef('__LDBL_HAS_INFINITY__', any, '1').
pp_predef('__LDBL_HAS_QUIET_NAN__', any, '1').
pp_predef('__LITTLE_ENDIAN__', any, '1').
pp_predef('__LLONG_WIDTH__', any, '64').
pp_predef('__LONG_LONG_MAX__', any, '9223372036854775807LL').
pp_predef('__LONG_MAX__', any, '9223372036854775807L').
pp_predef('__LONG_WIDTH__', any, '64').
pp_predef('__LP64__', any, '1').
pp_predef('__MACH__', darwin, '1').
pp_predef('__linux__', linux, '1').  pp_predef('__linux', linux, '1').  pp_predef('__gnu_linux__', linux, '1').
pp_predef('__unix__', linux, '1').   pp_predef('__unix', linux, '1').   pp_predef('__ELF__', linux, '1').
pp_predef('__PIE__', linux, '2').    pp_predef('__pie__', linux, '2').
pp_predef('__MEMORY_SCOPE_CLUSTR', any, '5').
pp_predef('__MEMORY_SCOPE_DEVICE', any, '1').
pp_predef('__MEMORY_SCOPE_SINGLE', any, '4').
pp_predef('__MEMORY_SCOPE_SYSTEM', any, '0').
pp_predef('__MEMORY_SCOPE_WRKGRP', any, '2').
pp_predef('__MEMORY_SCOPE_WVFRNT', any, '3').
pp_predef('__NO_INLINE__', any, '1').
pp_predef('__NO_INLINE__', opt, '$undef').   % -O's (1.6.161, pp_opt_table/1)
pp_predef('__OPTIMIZE__', opt, '1').
pp_predef('__NO_INLINE__', opt_size, '$undef').
pp_predef('__OPTIMIZE__', opt_size, '1').
pp_predef('__OPTIMIZE_SIZE__', opt_size, '1').
pp_predef('__NO_MATH_ERRNO__', any, '1').
pp_predef('__OPENCL_MEMORY_SCOPE_ALL_SVM_DEVICES', any, '3').
pp_predef('__OPENCL_MEMORY_SCOPE_DEVICE', any, '2').
pp_predef('__OPENCL_MEMORY_SCOPE_SUB_GROUP', any, '4').
pp_predef('__OPENCL_MEMORY_SCOPE_WORK_GROUP', any, '1').
pp_predef('__OPENCL_MEMORY_SCOPE_WORK_ITEM', any, '0').
pp_predef('__ORDER_BIG_ENDIAN__', any, '4321').
pp_predef('__ORDER_LITTLE_ENDIAN__', any, '1234').
pp_predef('__ORDER_PDP_ENDIAN__', any, '3412').
pp_predef('__PIC__', any, '2').
pp_predef('__POINTER_WIDTH__', any, '64').
pp_predef('__PRAGMA_REDEFINE_EXTNAME', any, '1').
pp_predef('__PTRDIFF_FMTd__', any, '"ld"').
pp_predef('__PTRDIFF_FMTi__', any, '"li"').
pp_predef('__PTRDIFF_MAX__', any, '9223372036854775807L').
pp_predef('__PTRDIFF_TYPE__', any, 'long int').
pp_predef('__PTRDIFF_WIDTH__', any, '64').
pp_predef('__REGISTER_PREFIX__', any, '').
pp_predef('__SCHAR_MAX__', any, '127').
pp_predef('__SHRT_MAX__', any, '32767').
pp_predef('__SHRT_WIDTH__', any, '16').
pp_predef('__SIG_ATOMIC_MAX__', any, '2147483647').
pp_predef('__SIG_ATOMIC_MIN__', any, '(-__SIG_ATOMIC_MAX__ - 1)').
pp_predef('__SIG_ATOMIC_TYPE__', any, 'int').
pp_predef('__SIG_ATOMIC_WIDTH__', any, '32').
pp_predef('__SIZEOF_DOUBLE__', any, '8').
pp_predef('__SIZEOF_FLOAT__', any, '4').
%% NO 128-BIT INTEGER, the fourth question of the kind below (0.112): libc++ decides `_LIBCPP_HAS_NO_INT128' by
%% `!defined(__SIZEOF_INT128__)', the one place in libc++ 18 that reads the macro, and nothing here lowers an
%% `__int128' (the reader knows `__int128_t' and `__uint128_t' as names; nothing gives them a type). Predefined,
%% std::format's `__basic_format_arg_value' held an `__int128_t __i128_' member, its visitor was instantiated over
%% that unknown type and `invoke_result<F, unknown>' refused kind_mismatch(_Tp). Left undefined, libc++ compiles its
%% own no-int128 configuration, as it does under MSVC; glibc's headers do not read the macro.
%% pp_predef('__SIZEOF_INT128__', any, '16').
%% 0.117: `__int128' lowers (LLVM's i128), and C asks the macro (`#ifdef __SIZEOF_INT128__'; glibc's headers do not), so C
%% has it; C++ stays without it, libc++'s own no-int128 configuration by design, while a C++ program's `__int128' runs.
pp_predef('__SIZEOF_INT128__', any, '16').
pp_predef('__FLOAT128__', linux_x86_64, '1').   % GNU's quad (1.6.96): x86-64 Linux's alone, as clang's (ccl_float128_target/0)
pp_predef('__SIZEOF_FLOAT128__', linux_x86_64, '16').
pp_predef('__SIZEOF_INT__', any, '4').
pp_predef('__SIZEOF_LONG_LONG__', any, '8').
pp_predef('__SIZEOF_LONG__', any, '8').
pp_predef('__SIZEOF_POINTER__', any, '8').
pp_predef('__SIZEOF_PTRDIFF_T__', any, '8').
pp_predef('__SIZEOF_SHORT__', any, '2').
pp_predef('__SIZEOF_SIZE_T__', any, '8').
pp_predef('__SIZEOF_WCHAR_T__', any, '4').
pp_predef('__SIZEOF_WINT_T__', any, '4').
pp_predef('__SIZE_FMTX__', any, '"lX"').
pp_predef('__SIZE_FMTo__', any, '"lo"').
pp_predef('__SIZE_FMTu__', any, '"lu"').
pp_predef('__SIZE_FMTx__', any, '"lx"').
pp_predef('__SIZE_MAX__', any, '18446744073709551615UL').
pp_predef('__SIZE_TYPE__', any, 'long unsigned int').
pp_predef('__SIZE_WIDTH__', any, '64').
pp_predef('__SSP__', darwin, '1').
pp_predef('__STDC_EMBED_EMPTY__', any, '2').
pp_predef('__STDC_EMBED_FOUND__', any, '1').
pp_predef('__STDC_EMBED_NOT_FOUND__', any, '0').
pp_predef('__STDC_HOSTED__', any, '1').
pp_predef('__STDC_NO_THREADS__', darwin, '1').
pp_predef('__STDC_UTF_16__', any, '1').
pp_predef('__STDC_UTF_32__', any, '1').
pp_predef('__STDC_VERSION__', c, '201710L').   % C's alone (0.194): clang++ defines no __STDC_VERSION__, and in the `any' table C++ had it
%% ---- C11 and C99 (-std=c11, -std=c99): the level's own, answered before C17's (0.221) ----------------
pp_predef('__STDC_VERSION__', c11, '201112L').
pp_predef('__STDC_VERSION__', c99, '199901L').
%% ---- C23 (-std=c23): the level's own macros, answered before C17's ------------------------------
pp_predef('__STDC_VERSION__', c23, '202311L').
pp_predef('__STDC_EMBED_NOT_FOUND__', c23, '0').
pp_predef('__STDC_EMBED_FOUND__', c23, '1').
pp_predef('__STDC_EMBED_EMPTY__', c23, '2').
%% C23's char8_t and its lock-free answer, and the binary formats of <inttypes.h> (`%b', `%B'), as clang 22 predefines
%% them at C23 (0.194); a header's __STDC_VERSION_*_H__ is the header's own (C23 7.x.1: <stddef.h>, <limits.h>, <stdarg.h>,
%% <float.h> and <stdatomic.h> here, <stdbit.h> and <stdckdint.h> too), never predefined: five were, and clang and gcc
%% predefine none of them
pp_predef('__CHAR8_TYPE__', c23, 'unsigned char').
pp_predef('__CLANG_ATOMIC_CHAR8_T_LOCK_FREE', c23, '2').
pp_predef('__GCC_ATOMIC_CHAR8_T_LOCK_FREE', c23, '2').
pp_predef('__UINT8_FMTB__', c23, '"hhB"').
pp_predef('__UINT8_FMTb__', c23, '"hhb"').
pp_predef('__UINT_LEAST8_FMTB__', c23, '"hhB"').
pp_predef('__UINT_LEAST8_FMTb__', c23, '"hhb"').
pp_predef('__UINT_FAST8_FMTB__', c23, '"hhB"').
pp_predef('__UINT_FAST8_FMTb__', c23, '"hhb"').
pp_predef('__UINT16_FMTB__', c23, '"hB"').
pp_predef('__UINT16_FMTb__', c23, '"hb"').
pp_predef('__UINT_LEAST16_FMTB__', c23, '"hB"').
pp_predef('__UINT_LEAST16_FMTb__', c23, '"hb"').
pp_predef('__UINT_FAST16_FMTB__', c23, '"hB"').
pp_predef('__UINT_FAST16_FMTb__', c23, '"hb"').
pp_predef('__UINT32_FMTB__', c23, '"B"').
pp_predef('__UINT32_FMTb__', c23, '"b"').
pp_predef('__UINT_LEAST32_FMTB__', c23, '"B"').
pp_predef('__UINT_LEAST32_FMTb__', c23, '"b"').
pp_predef('__UINT_FAST32_FMTB__', c23, '"B"').
pp_predef('__UINT_FAST32_FMTb__', c23, '"b"').
pp_predef('__SIZE_FMTB__', c23, '"lB"').
pp_predef('__SIZE_FMTb__', c23, '"lb"').
pp_predef('__UINTMAX_FMTB__', c23, '"lB"').
pp_predef('__UINTMAX_FMTb__', c23, '"lb"').
pp_predef('__UINTPTR_FMTB__', c23, '"lB"').
pp_predef('__UINTPTR_FMTb__', c23, '"lb"').
%% the 64-bit ones are the OS's: `long' on Linux, `long long' on Darwin (pp_c_os_table/2)
pp_predef('__UINT64_FMTB__', c23_linux, '"lB"').
pp_predef('__UINT64_FMTb__', c23_linux, '"lb"').
pp_predef('__UINT_LEAST64_FMTB__', c23_linux, '"lB"').
pp_predef('__UINT_LEAST64_FMTb__', c23_linux, '"lb"').
pp_predef('__UINT_FAST64_FMTB__', c23_linux, '"lB"').
pp_predef('__UINT_FAST64_FMTb__', c23_linux, '"lb"').
pp_predef('__UINT64_FMTB__', c23_darwin, '"llB"').
pp_predef('__UINT64_FMTb__', c23_darwin, '"llb"').
pp_predef('__UINT_LEAST64_FMTB__', c23_darwin, '"llB"').
pp_predef('__UINT_LEAST64_FMTb__', c23_darwin, '"llb"').
pp_predef('__UINT_FAST64_FMTB__', c23_darwin, '"llB"').
pp_predef('__UINT_FAST64_FMTb__', c23_darwin, '"llb"').
pp_predef('__STDC__', any, '1').
pp_predef('__UINT16_C(c)', any, 'c').
pp_predef('__UINT16_C_SUFFIX__', any, '').
pp_predef('__UINT16_FMTX__', any, '"hX"').
pp_predef('__UINT16_FMTo__', any, '"ho"').
pp_predef('__UINT16_FMTu__', any, '"hu"').
pp_predef('__UINT16_FMTx__', any, '"hx"').
pp_predef('__UINT16_MAX__', any, '65535').
pp_predef('__UINT16_TYPE__', any, 'unsigned short').
pp_predef('__UINT32_C(c)', any, 'c##U').
pp_predef('__UINT32_C_SUFFIX__', any, 'U').
pp_predef('__UINT32_FMTX__', any, '"X"').
pp_predef('__UINT32_FMTo__', any, '"o"').
pp_predef('__UINT32_FMTu__', any, '"u"').
pp_predef('__UINT32_FMTx__', any, '"x"').
pp_predef('__UINT32_MAX__', any, '4294967295U').
pp_predef('__UINT32_TYPE__', any, 'unsigned int').
pp_predef('__UINT64_C(c)', any, 'c##ULL').
pp_predef('__UINT64_C_SUFFIX__', any, 'ULL').
pp_predef('__UINT64_FMTX__', any, '"llX"').
pp_predef('__UINT64_FMTo__', any, '"llo"').
pp_predef('__UINT64_FMTu__', any, '"llu"').
pp_predef('__UINT64_FMTx__', any, '"llx"').
pp_predef('__UINT64_MAX__', any, '18446744073709551615ULL').
pp_predef('__UINT64_TYPE__', any, 'long long unsigned int').
pp_predef('__UINT8_C(c)', any, 'c').
pp_predef('__UINT8_C_SUFFIX__', any, '').
pp_predef('__UINT8_FMTX__', any, '"hhX"').
pp_predef('__UINT8_FMTo__', any, '"hho"').
pp_predef('__UINT8_FMTu__', any, '"hhu"').
pp_predef('__UINT8_FMTx__', any, '"hhx"').
pp_predef('__UINT8_MAX__', any, '255').
pp_predef('__UINT8_TYPE__', any, 'unsigned char').
pp_predef('__UINTMAX_C(c)', any, 'c##UL').
pp_predef('__UINTMAX_C_SUFFIX__', any, 'UL').
pp_predef('__UINTMAX_FMTX__', any, '"lX"').
pp_predef('__UINTMAX_FMTo__', any, '"lo"').
pp_predef('__UINTMAX_FMTu__', any, '"lu"').
pp_predef('__UINTMAX_FMTx__', any, '"lx"').
pp_predef('__UINTMAX_MAX__', any, '18446744073709551615UL').
pp_predef('__UINTMAX_TYPE__', any, 'long unsigned int').
pp_predef('__UINTMAX_WIDTH__', any, '64').
pp_predef('__UINTPTR_FMTX__', any, '"lX"').
pp_predef('__UINTPTR_FMTo__', any, '"lo"').
pp_predef('__UINTPTR_FMTu__', any, '"lu"').
pp_predef('__UINTPTR_FMTx__', any, '"lx"').
pp_predef('__UINTPTR_MAX__', any, '18446744073709551615UL').
pp_predef('__UINTPTR_TYPE__', any, 'long unsigned int').
pp_predef('__UINTPTR_WIDTH__', any, '64').
pp_predef('__UINT_FAST16_FMTX__', any, '"hX"').
pp_predef('__UINT_FAST16_FMTo__', any, '"ho"').
pp_predef('__UINT_FAST16_FMTu__', any, '"hu"').
pp_predef('__UINT_FAST16_FMTx__', any, '"hx"').
pp_predef('__UINT_FAST16_MAX__', any, '65535').
pp_predef('__UINT_FAST16_TYPE__', any, 'unsigned short').
pp_predef('__UINT_FAST32_FMTX__', any, '"X"').
pp_predef('__UINT_FAST32_FMTo__', any, '"o"').
pp_predef('__UINT_FAST32_FMTu__', any, '"u"').
pp_predef('__UINT_FAST32_FMTx__', any, '"x"').
pp_predef('__UINT_FAST32_MAX__', any, '4294967295U').
pp_predef('__UINT_FAST32_TYPE__', any, 'unsigned int').
pp_predef('__UINT_FAST64_FMTX__', any, '"llX"').
pp_predef('__UINT_FAST64_FMTo__', any, '"llo"').
pp_predef('__UINT_FAST64_FMTu__', any, '"llu"').
pp_predef('__UINT_FAST64_FMTx__', any, '"llx"').
pp_predef('__UINT_FAST64_MAX__', any, '18446744073709551615ULL').
pp_predef('__UINT_FAST64_TYPE__', any, 'long long unsigned int').
pp_predef('__UINT_FAST8_FMTX__', any, '"hhX"').
pp_predef('__UINT_FAST8_FMTo__', any, '"hho"').
pp_predef('__UINT_FAST8_FMTu__', any, '"hhu"').
pp_predef('__UINT_FAST8_FMTx__', any, '"hhx"').
pp_predef('__UINT_FAST8_MAX__', any, '255').
pp_predef('__UINT_FAST8_TYPE__', any, 'unsigned char').
pp_predef('__UINT_LEAST16_FMTX__', any, '"hX"').
pp_predef('__UINT_LEAST16_FMTo__', any, '"ho"').
pp_predef('__UINT_LEAST16_FMTu__', any, '"hu"').
pp_predef('__UINT_LEAST16_FMTx__', any, '"hx"').
pp_predef('__UINT_LEAST16_MAX__', any, '65535').
pp_predef('__UINT_LEAST16_TYPE__', any, 'unsigned short').
pp_predef('__UINT_LEAST32_FMTX__', any, '"X"').
pp_predef('__UINT_LEAST32_FMTo__', any, '"o"').
pp_predef('__UINT_LEAST32_FMTu__', any, '"u"').
pp_predef('__UINT_LEAST32_FMTx__', any, '"x"').
pp_predef('__UINT_LEAST32_MAX__', any, '4294967295U').
pp_predef('__UINT_LEAST32_TYPE__', any, 'unsigned int').
pp_predef('__UINT_LEAST64_FMTX__', any, '"llX"').
pp_predef('__UINT_LEAST64_FMTo__', any, '"llo"').
pp_predef('__UINT_LEAST64_FMTu__', any, '"llu"').
pp_predef('__UINT_LEAST64_FMTx__', any, '"llx"').
pp_predef('__UINT_LEAST64_MAX__', any, '18446744073709551615ULL').
pp_predef('__UINT_LEAST64_TYPE__', any, 'long long unsigned int').
pp_predef('__UINT_LEAST8_FMTX__', any, '"hhX"').
pp_predef('__UINT_LEAST8_FMTo__', any, '"hho"').
pp_predef('__UINT_LEAST8_FMTu__', any, '"hhu"').
pp_predef('__UINT_LEAST8_FMTx__', any, '"hhx"').
pp_predef('__UINT_LEAST8_MAX__', any, '255').
pp_predef('__UINT_LEAST8_TYPE__', any, 'unsigned char').
pp_predef('__USER_LABEL_PREFIX__', any, '_').
pp_predef('__WCHAR_MAX__', any, '2147483647').
pp_predef('__WCHAR_MIN__', any, '(-__WCHAR_MAX__ - 1)').
pp_predef('__WCHAR_TYPE__', any, 'int').
pp_predef('__WCHAR_WIDTH__', any, '32').
pp_predef('__WINT_MAX__', any, '2147483647').
pp_predef('__WINT_MIN__', any, '(-__WINT_MAX__ - 1)').
pp_predef('__WINT_TYPE__', any, 'int').
pp_predef('__WINT_WIDTH__', any, '32').
pp_predef('__block', darwin, '__attribute__((__blocks__(byref)))').
%% NO _FORTIFY_SOURCE (1.6.160), as clang predefines none on any target: it was 0, the plainest path through Apple's string
%% and stdio headers, and Apple's <secure/_common.h> makes it 2 where it is not defined -- the mac job of 1.6.158 held the
%% fortify family's words, the deprecation of sprintf and the notes of strcpy's macro, to clang's over those forms
pp_predef('__clang_literal_encoding__', any, '"UTF-8"').   % every target's, Darwin's too (1.6.160)
pp_predef('__clang_wide_literal_encoding__', any, '"UTF-32"').
pp_predef('__clang__', any, '1').
pp_predef('__clang_major__', any, '23').
pp_predef('__clang_minor__', any, '1').
pp_predef('__clang_patchlevel__', any, '6').   % clang 23.1.6, the gates' and the embedded LLVM's (1.6.126: it was 0)
pp_predef('__clang_version__', any, '$version'(clang)).   % the two version strings (1.6.126, pp_version_text/2): no macro until then
pp_predef('__VERSION__', any, '$version'(compiler)).
pp_predef('__llvm__', any, '1').
pp_predef('__nonnull', any, '_Nonnull').
pp_predef('__null_unspecified', any, '_Null_unspecified').
pp_predef('__nullable', any, '_Nullable').
pp_predef('__pic__', any, '2').
pp_predef('__strong', darwin, '').
pp_predef('__unsafe_unretained', darwin, '').
pp_predef('__weak', darwin, '__attribute__((objc_gc(weak)))').
pp_predef('__BIGGEST_ALIGNMENT__', x86_64, '16').
pp_predef('__BITINT_MAXWIDTH__', x86_64, '8388608').
pp_predef('__FXSR__', x86_64, '1').
pp_predef('__GCC_DESTRUCTIVE_SIZE', x86_64, '64').
pp_predef('__LAHF_SAHF__', x86_64, '1').
pp_predef('__LDBL_DECIMAL_DIG__', x86_64, '21').
pp_predef('__LDBL_DENORM_MIN__', x86_64, '3.64519953188247460253e-4951L').
pp_predef('__LDBL_DIG__', x86_64, '18').
pp_predef('__LDBL_EPSILON__', x86_64, '1.08420217248550443401e-19L').
pp_predef('__LDBL_MANT_DIG__', x86_64, '64').
pp_predef('__LDBL_MAX_10_EXP__', x86_64, '4932').
pp_predef('__LDBL_MAX_EXP__', x86_64, '16384').
pp_predef('__LDBL_MAX__', x86_64, '1.18973149535723176502e+4932L').
pp_predef('__LDBL_MIN_10_EXP__', x86_64, '(-4931)').
pp_predef('__LDBL_MIN_EXP__', x86_64, '(-16381)').
pp_predef('__LDBL_MIN__', x86_64, '3.36210314311209350626e-4932L').
pp_predef('__LDBL_NORM_MAX__', x86_64, '1.18973149535723176502e+4932L').
pp_predef('__MMX__', x86_64, '1').
pp_predef('__NO_MATH_INLINES', x86_64, '1').
pp_predef('__OBJC_BOOL_IS_BOOL', x86_64, '0').
pp_predef('__SEG_FS', x86_64, '1').
pp_predef('__SEG_GS', x86_64, '1').
pp_predef('__SIZEOF_LONG_DOUBLE__', x86_64, '16').
pp_predef('__SSE2_MATH__', x86_64, '1').
pp_predef('__SSE2__', x86_64, '1').
pp_predef('__SSE3__', x86_64, '1').
pp_predef('__SSE4_1__', x86_64, '1').
pp_predef('__SSE_MATH__', x86_64, '1').
pp_predef('__SSE__', x86_64, '1').
pp_predef('__SSSE3__', x86_64, '1').
pp_predef('__amd64', x86_64, '1').
pp_predef('__amd64__', x86_64, '1').
pp_predef('__code_model_small__', x86_64, '1').
pp_predef('__core2', x86_64, '1').
pp_predef('__core2__', x86_64, '1').
pp_predef('__seg_fs', x86_64, '__attribute__((address_space(257)))').
pp_predef('__seg_gs', x86_64, '__attribute__((address_space(256)))').
pp_predef('__tune_core2__', x86_64, '1').
pp_predef('__x86_64', x86_64, '1').
pp_predef('__x86_64__', x86_64, '1').
pp_predef('__AARCH64EL__', arm64, '1').
pp_predef('__AARCH64_CMODEL_SMALL__', arm64, '1').
pp_predef('__AARCH64_SIMD__', arm64, '1').
pp_predef('__ARM64_ARCH_8__', arm64, '1').
pp_predef('__ARM_64BIT_STATE', arm64, '1').
pp_predef('__ARM_ACLE', arm64, '202420').
pp_predef('__ARM_ACLE_VERSION(year,quarter,patch)', arm64, '(100 * (year) + 10 * (quarter) + (patch))').
pp_predef('__ARM_ALIGN_MAX_STACK_PWR', arm64, '4').
pp_predef('__ARM_ARCH', arm64, '8').
pp_predef('__ARM_ARCH_ISA_A64', arm64, '1').
pp_predef('__ARM_ARCH_PROFILE', arm64, '\'A\'').
pp_predef('__ARM_FEATURE_AES', arm64, '1').
pp_predef('__ARM_FEATURE_ATOMICS', arm64, '1').
pp_predef('__ARM_FEATURE_CLZ', arm64, '1').
pp_predef('__ARM_FEATURE_COMPLEX', arm64, '1').
pp_predef('__ARM_FEATURE_CRC32', arm64, '1').
pp_predef('__ARM_FEATURE_CRYPTO', arm64, '1').
pp_predef('__ARM_FEATURE_DIRECTED_ROUNDING', arm64, '1').
pp_predef('__ARM_FEATURE_DIV', arm64, '1').
pp_predef('__ARM_FEATURE_DOTPROD', arm64, '1').
pp_predef('__ARM_FEATURE_FMA', arm64, '1').
pp_predef('__ARM_FEATURE_FP16_FML', arm64, '1').
pp_predef('__ARM_FEATURE_FP16_SCALAR_ARITHMETIC', arm64, '1').
pp_predef('__ARM_FEATURE_FP16_VECTOR_ARITHMETIC', arm64, '1').
pp_predef('__ARM_FEATURE_IDIV', arm64, '1').
pp_predef('__ARM_FEATURE_JCVT', arm64, '1').
pp_predef('__ARM_FEATURE_LDREX', arm64, '0xF').
pp_predef('__ARM_FEATURE_NUMERIC_MAXMIN', arm64, '1').
pp_predef('__ARM_FEATURE_PAUTH', arm64, '1').
pp_predef('__ARM_FEATURE_QRDMX', arm64, '1').
pp_predef('__ARM_FEATURE_RCPC', arm64, '1').
pp_predef('__ARM_FEATURE_SHA2', arm64, '1').
pp_predef('__ARM_FEATURE_SHA3', arm64, '1').
pp_predef('__ARM_FEATURE_SHA512', arm64, '1').
pp_predef('__ARM_FEATURE_UNALIGNED', arm64, '1').
pp_predef('__ARM_FP', arm64, '0xE').
pp_predef('__ARM_FP16_ARGS', arm64, '1').
pp_predef('__ARM_FP16_FORMAT_IEEE', arm64, '1').
pp_predef('__ARM_NEON', arm64, '1').
pp_predef('__ARM_NEON_FP', arm64, '0xE').
pp_predef('__ARM_NEON_SVE_BRIDGE', arm64, '1').
pp_predef('__ARM_NEON__', arm64, '1').
pp_predef('__ARM_PCS_AAPCS64', arm64, '1').
pp_predef('__ARM_PREFETCH_RANGE', arm64, '1').
pp_predef('__ARM_SIZEOF_MINIMAL_ENUM', arm64, '4').
pp_predef('__ARM_SIZEOF_WCHAR_T', arm64, '4').
pp_predef('__ARM_STATE_ZA', arm64, '1').
pp_predef('__ARM_STATE_ZT0', arm64, '1').
pp_predef('__BIGGEST_ALIGNMENT__', arm64, '8').
pp_predef('__BITINT_MAXWIDTH__', arm64, '128').
pp_predef('__FP_FAST_FMA', arm64, '1').
pp_predef('__FP_FAST_FMAF', arm64, '1').
pp_predef('__FUNCTION_MULTI_VERSIONING_SUPPORT_LEVEL', arm64, '202430').
pp_predef('__GCC_DESTRUCTIVE_SIZE', arm64, '128').
pp_predef('__LDBL_DECIMAL_DIG__', arm64, '17').
pp_predef('__LDBL_DENORM_MIN__', arm64, '4.9406564584124654e-324L').
pp_predef('__LDBL_DIG__', arm64, '15').
pp_predef('__LDBL_EPSILON__', arm64, '2.2204460492503131e-16L').
pp_predef('__LDBL_MANT_DIG__', arm64, '53').
pp_predef('__LDBL_MAX_10_EXP__', arm64, '308').
pp_predef('__LDBL_MAX_EXP__', arm64, '1024').
pp_predef('__LDBL_MAX__', arm64, '1.7976931348623157e+308L').
pp_predef('__LDBL_MIN_10_EXP__', arm64, '(-307)').
pp_predef('__LDBL_MIN_EXP__', arm64, '(-1021)').
pp_predef('__LDBL_MIN__', arm64, '2.2250738585072014e-308L').
pp_predef('__LDBL_NORM_MAX__', arm64, '1.7976931348623157e+308L').
pp_predef('__OBJC_BOOL_IS_BOOL', arm64, '1').
pp_predef('__SIZEOF_LONG_DOUBLE__', arm64, '8').
pp_predef('__aarch64__', arm64, '1').
pp_predef('__arm64', arm64, '1').
pp_predef('__arm64__', arm64, '1').
pp_predef('__PTRAUTH__', arm64e, '1').
pp_predef('__PTRAUTH_INTRINSICS__', arm64e, '1').
pp_predef('__arm64e__', arm64e, '1').
%% LINUX ON AARCH64 (0.131), asked before `any' for --target=aarch64-linux-gnu (pp_target_table/1): clang 18's own
%% `-dM -E' where it differs from what the tables answer -- an IEEE quad long double, an unsigned char and wchar_t, the
%% generic armv8's features, none of Apple's names. `$undef' is no macro. Since 0.194 also what Linux has on either
%% machine (below, the x86-64 table): the 64-bit types spelled `long', no `__USER_LABEL_PREFIX__', an unsigned `wint_t'.
pp_predef('__AARCH64_SIMD__', linux_arm64, '$undef').
pp_predef('__ARM64_ARCH_8__', linux_arm64, '$undef').
pp_predef('__GCC_DESTRUCTIVE_SIZE', linux_arm64, '256').   % clang 23's on aarch64 Linux (1.6.126); Apple's is 128
pp_predef('__ARM_FEATURE_AES', linux_arm64, '$undef').
pp_predef('__ARM_FEATURE_ATOMICS', linux_arm64, '$undef').
pp_predef('__ARM_FEATURE_COMPLEX', linux_arm64, '$undef').
pp_predef('__ARM_FEATURE_CRC32', linux_arm64, '$undef').
pp_predef('__ARM_FEATURE_CRYPTO', linux_arm64, '$undef').
pp_predef('__ARM_FEATURE_DOTPROD', linux_arm64, '$undef').
pp_predef('__ARM_FEATURE_FP16_FML', linux_arm64, '$undef').
pp_predef('__ARM_FEATURE_FP16_SCALAR_ARITHMETIC', linux_arm64, '$undef').
pp_predef('__ARM_FEATURE_FP16_VECTOR_ARITHMETIC', linux_arm64, '$undef').
pp_predef('__ARM_FEATURE_JCVT', linux_arm64, '$undef').
pp_predef('__ARM_FEATURE_PAUTH', linux_arm64, '$undef').
pp_predef('__ARM_FEATURE_QRDMX', linux_arm64, '$undef').
pp_predef('__ARM_FEATURE_RCPC', linux_arm64, '$undef').
pp_predef('__ARM_FEATURE_SHA2', linux_arm64, '$undef').
pp_predef('__ARM_FEATURE_SHA3', linux_arm64, '$undef').
pp_predef('__ARM_FEATURE_SHA512', linux_arm64, '$undef').
pp_predef('__ARM_NEON__', linux_arm64, '$undef').
pp_predef('__BIGGEST_ALIGNMENT__', linux_arm64, '16').
pp_predef('__CHAR_UNSIGNED__', linux_arm64, '1').
pp_predef('__LDBL_DECIMAL_DIG__', linux_arm64, '36').
pp_predef('__LDBL_DENORM_MIN__', linux_arm64, '6.47517511943802511092443895822764655e-4966L').
pp_predef('__LDBL_DIG__', linux_arm64, '33').
pp_predef('__LDBL_EPSILON__', linux_arm64, '1.92592994438723585305597794258492732e-34L').
pp_predef('__LDBL_MANT_DIG__', linux_arm64, '113').
pp_predef('__LDBL_MAX_10_EXP__', linux_arm64, '4932').
pp_predef('__LDBL_MAX_EXP__', linux_arm64, '16384').
pp_predef('__LDBL_MAX__', linux_arm64, '1.18973149535723176508575932662800702e+4932L').
pp_predef('__LDBL_MIN_10_EXP__', linux_arm64, '(-4931)').
pp_predef('__LDBL_MIN_EXP__', linux_arm64, '(-16381)').
pp_predef('__LDBL_MIN__', linux_arm64, '3.36210314311209350626267781732175260e-4932L').
pp_predef('__LDBL_NORM_MAX__', linux_arm64, '1.18973149535723176508575932662800702e+4932L').
pp_predef('__OBJC_BOOL_IS_BOOL', linux_arm64, '0').
pp_predef('__REGISTER_PREFIX__', linux_arm64, '$undef').
pp_predef('__SIZEOF_LONG_DOUBLE__', linux_arm64, '16').
pp_predef('__WCHAR_MAX__', linux_arm64, '4294967295U').
pp_predef('__WCHAR_TYPE__', linux_arm64, 'unsigned int').
pp_predef('__WCHAR_UNSIGNED__', linux_arm64, '1').
pp_predef('__arm64', linux_arm64, '$undef').
pp_predef('__arm64__', linux_arm64, '$undef').
pp_predef('__INT64_C_SUFFIX__', linux_arm64, 'L').
pp_predef('__INT64_C(c)', linux_arm64, 'c##L').
pp_predef('__UINT64_C(c)', linux_arm64, 'c##UL').
pp_predef('__INT64_FMTd__', linux_arm64, '"ld"').
pp_predef('__INT64_FMTi__', linux_arm64, '"li"').
pp_predef('__INT64_MAX__', linux_arm64, '9223372036854775807L').
pp_predef('__INT64_TYPE__', linux_arm64, 'long int').
pp_predef('__INT_FAST64_FMTd__', linux_arm64, '"ld"').
pp_predef('__INT_FAST64_FMTi__', linux_arm64, '"li"').
pp_predef('__INT_FAST64_MAX__', linux_arm64, '9223372036854775807L').
pp_predef('__INT_FAST64_TYPE__', linux_arm64, 'long int').
pp_predef('__INT_LEAST64_FMTd__', linux_arm64, '"ld"').
pp_predef('__INT_LEAST64_FMTi__', linux_arm64, '"li"').
pp_predef('__INT_LEAST64_MAX__', linux_arm64, '9223372036854775807L').
pp_predef('__INT_LEAST64_TYPE__', linux_arm64, 'long int').
pp_predef('__NO_MATH_ERRNO__', linux_arm64, '$undef').
pp_predef('__UINT64_C_SUFFIX__', linux_arm64, 'UL').
pp_predef('__UINT64_FMTX__', linux_arm64, '"lX"').
pp_predef('__UINT64_FMTo__', linux_arm64, '"lo"').
pp_predef('__UINT64_FMTu__', linux_arm64, '"lu"').
pp_predef('__UINT64_FMTx__', linux_arm64, '"lx"').
pp_predef('__UINT64_MAX__', linux_arm64, '18446744073709551615UL').
pp_predef('__UINT64_TYPE__', linux_arm64, 'long unsigned int').
pp_predef('__UINT_FAST64_FMTX__', linux_arm64, '"lX"').
pp_predef('__UINT_FAST64_FMTo__', linux_arm64, '"lo"').
pp_predef('__UINT_FAST64_FMTu__', linux_arm64, '"lu"').
pp_predef('__UINT_FAST64_FMTx__', linux_arm64, '"lx"').
pp_predef('__UINT_FAST64_MAX__', linux_arm64, '18446744073709551615UL').
pp_predef('__UINT_FAST64_TYPE__', linux_arm64, 'long unsigned int').
pp_predef('__UINT_LEAST64_FMTX__', linux_arm64, '"lX"').
pp_predef('__UINT_LEAST64_FMTo__', linux_arm64, '"lo"').
pp_predef('__UINT_LEAST64_FMTu__', linux_arm64, '"lu"').
pp_predef('__UINT_LEAST64_FMTx__', linux_arm64, '"lx"').
pp_predef('__UINT_LEAST64_MAX__', linux_arm64, '18446744073709551615UL').
pp_predef('__UINT_LEAST64_TYPE__', linux_arm64, 'long unsigned int').
pp_predef('__USER_LABEL_PREFIX__', linux_arm64, '').
pp_predef('__WCHAR_MIN__', linux_arm64, '0U').   % clang 23 defines the minima on Linux too (1.6.126): an unsigned wchar_t's and wint_t's are 0U
pp_predef('__WINT_MAX__', linux_arm64, '4294967295U').
pp_predef('__WINT_MIN__', linux_arm64, '0U').
pp_predef('__WINT_TYPE__', linux_arm64, 'unsigned int').
pp_predef('__WINT_UNSIGNED__', linux_arm64, '1').
pp_predef('__nonnull', linux_arm64, '$undef').
pp_predef('__null_unspecified', linux_arm64, '$undef').
pp_predef('__nullable', linux_arm64, '$undef').
%% LINUX ON X86-64 (0.194), asked before `any' (pp_target_table/1): clang 22's `-dM -E' on this machine where it differs
%% from what the other tables answer, which were taken from a clang on macOS -- the 64-bit types are `long' (`ld'
%% formats, `L' constants), `__USER_LABEL_PREFIX__' is empty (glibc's asm labels spell it), `wint_t' is unsigned (the
%% shipped library's `char_traits<wchar_t>::int_type', `j' in a symbol: `wistringstream::ignore' did not link), the
%% default CPU is the k8 (no SSE3, SSSE3, SSE4.1, LAHF and 16-byte compare-and-swap), math errno is on, and Apple's
%% nullability spellings `__nonnull' and kin are no macros (glibc defines `__nonnull(params)' itself). Made by a script
%% (o279/gentab.py in HISTORY.md's 0.194): a macro whose value differs between C and C++ is the language tables'.
pp_predef('__GCC_HAVE_SYNC_COMPARE_AND_SWAP_16', linux_x86_64, '$undef').
pp_predef('__INT64_C_SUFFIX__', linux_x86_64, 'L').
pp_predef('__INT64_C(c)', linux_x86_64, 'c##L').
pp_predef('__UINT64_C(c)', linux_x86_64, 'c##UL').
pp_predef('__INT64_FMTd__', linux_x86_64, '"ld"').
pp_predef('__INT64_FMTi__', linux_x86_64, '"li"').
pp_predef('__INT64_MAX__', linux_x86_64, '9223372036854775807L').
pp_predef('__INT64_TYPE__', linux_x86_64, 'long int').
pp_predef('__INT_FAST64_FMTd__', linux_x86_64, '"ld"').
pp_predef('__INT_FAST64_FMTi__', linux_x86_64, '"li"').
pp_predef('__INT_FAST64_MAX__', linux_x86_64, '9223372036854775807L').
pp_predef('__INT_FAST64_TYPE__', linux_x86_64, 'long int').
pp_predef('__INT_LEAST64_FMTd__', linux_x86_64, '"ld"').
pp_predef('__INT_LEAST64_FMTi__', linux_x86_64, '"li"').
pp_predef('__INT_LEAST64_MAX__', linux_x86_64, '9223372036854775807L').
pp_predef('__INT_LEAST64_TYPE__', linux_x86_64, 'long int').
pp_predef('__LAHF_SAHF__', linux_x86_64, '$undef').
pp_predef('__NO_MATH_ERRNO__', linux_x86_64, '$undef').
pp_predef('__SSE3__', linux_x86_64, '$undef').
pp_predef('__SSE4_1__', linux_x86_64, '$undef').
pp_predef('__SSSE3__', linux_x86_64, '$undef').
pp_predef('__UINT64_C_SUFFIX__', linux_x86_64, 'UL').
pp_predef('__UINT64_FMTX__', linux_x86_64, '"lX"').
pp_predef('__UINT64_FMTo__', linux_x86_64, '"lo"').
pp_predef('__UINT64_FMTu__', linux_x86_64, '"lu"').
pp_predef('__UINT64_FMTx__', linux_x86_64, '"lx"').
pp_predef('__UINT64_MAX__', linux_x86_64, '18446744073709551615UL').
pp_predef('__UINT64_TYPE__', linux_x86_64, 'long unsigned int').
pp_predef('__UINT_FAST64_FMTX__', linux_x86_64, '"lX"').
pp_predef('__UINT_FAST64_FMTo__', linux_x86_64, '"lo"').
pp_predef('__UINT_FAST64_FMTu__', linux_x86_64, '"lu"').
pp_predef('__UINT_FAST64_FMTx__', linux_x86_64, '"lx"').
pp_predef('__UINT_FAST64_MAX__', linux_x86_64, '18446744073709551615UL').
pp_predef('__UINT_FAST64_TYPE__', linux_x86_64, 'long unsigned int').
pp_predef('__UINT_LEAST64_FMTX__', linux_x86_64, '"lX"').
pp_predef('__UINT_LEAST64_FMTo__', linux_x86_64, '"lo"').
pp_predef('__UINT_LEAST64_FMTu__', linux_x86_64, '"lu"').
pp_predef('__UINT_LEAST64_FMTx__', linux_x86_64, '"lx"').
pp_predef('__UINT_LEAST64_MAX__', linux_x86_64, '18446744073709551615UL').
pp_predef('__UINT_LEAST64_TYPE__', linux_x86_64, 'long unsigned int').
pp_predef('__USER_LABEL_PREFIX__', linux_x86_64, '').
pp_predef('__WINT_MAX__', linux_x86_64, '4294967295U').
pp_predef('__WINT_MIN__', linux_x86_64, '0U').   % clang 23's (1.6.126): wint_t is unsigned on Linux
pp_predef('__WINT_TYPE__', linux_x86_64, 'unsigned int').
pp_predef('__WINT_UNSIGNED__', linux_x86_64, '1').
pp_predef('__core2', linux_x86_64, '$undef').
pp_predef('__core2__', linux_x86_64, '$undef').
pp_predef('__k8', linux_x86_64, '1').
pp_predef('__k8__', linux_x86_64, '1').
pp_predef('__nonnull', linux_x86_64, '$undef').
pp_predef('__null_unspecified', linux_x86_64, '$undef').
pp_predef('__nullable', linux_x86_64, '$undef').
pp_predef('__tune_core2__', linux_x86_64, '$undef').
pp_predef('__tune_k8__', linux_x86_64, '1').
%% C++ ON LINUX (0.194), asked in C++ after the target's and the platform's tables: clang++ predefines `_GNU_SOURCE'
%% there, as g++ does, so glibc declares its GNU extensions to C++ (libc++'s condition_variable::wait_until calls
%% pthread_cond_clockwait, which glibc declares under __USE_GNU)
pp_predef('_GNU_SOURCE', cpp_linux, '1').
%% AN ISO MODE PREDEFINES __STRICT_ANSI__ (0.214), as clang does under -std=c17, c23, c++17 ... and not under gnu17, gnu23,
%% gnu++17 or no -std: glibc then defines no _DEFAULT_SOURCE in C, and declares ISO C's names alone (`strdup' before C23,
%% `htobe32', `M_PI' are POSIX's and BSD's), where it declared every name in every mode; in C++ the _GNU_SOURCE that clang++
%% predefines on Linux keeps them
pp_predef('__STRICT_ANSI__', iso, '1').
%% ... AND A GNU MODE HAS NAMES OF ITS OWN (0.214), the tables pp_gnu_table/1 names, as clang has them: `linux' and `unix',
%% the spelling outside the implementation's names, which an ISO mode leaves to the program (Linux only), and in C++ g++'s
%% `__GLIBCXX_TYPE_INT_N_0', `__int128' as libstdc++'s extended integer type; every mode predefined them
pp_predef(linux, gnu_linux, '1').
pp_predef(unix, gnu_linux, '1').
pp_predef('__GLIBCXX_BITSIZE_INT_N_0', cpp_gnu, '128').
pp_predef('__GLIBCXX_TYPE_INT_N_0', cpp_gnu, '__int128').
pp_predef('__DEPRECATED', cpp, '1').
%% EXCEPTIONS, AS clang++ HAS THEM (0.193, the owner's decision of 0.190): `#if defined(__cpp_exceptions) &&
%% __cpp_exceptions >= 199711L' decides libc++'s exceptions configuration (_LIBCPP_HAS_NO_EXCEPTIONS in libc++ 18,
%% _LIBCPP_HAS_EXCEPTIONS in 21), and both macros are the table `cpp_eh''s, which pp_predef_macro/3 asks unless the
%% build says -fno-exceptions ('$ccl_exceptions' = no): then libc++ builds its no-exceptions configuration, where a
%% thrower in its headers' code aborts with a message, as this compiler built it from 0.50 to 0.192. A program's own
%% `throw', `try' and `catch' run since 0.108.
pp_predef('__EXCEPTIONS', cpp_eh, '1').
pp_predef('__GNUC_GNU_INLINE__', cpp, '1').
pp_predef('__GNUG__', cpp, '4').
pp_predef('__GXX_EXPERIMENTAL_CXX0X__', cpp, '1').
%% RTTI, AS clang++ HAS IT (0.191, the owner's decision of 0.190): `#if defined(__cpp_rtti) && __cpp_rtti >= 199711L'
%% decides libc++'s _LIBCPP_HAS_RTTI, and both macros are the table `cpp_rtti''s, which pp_predef_macro/3 asks unless
%% the build says -fno-rtti ('$ccl_rtti' = no): then libc++ builds its own no-RTTI configuration, as -fno-rtti gives
%% it. Four headers change (`any', `exception_ptr', `shared_ptr', `function'); the VTABLES do not --
%% `__shared_weak_count::__get_deleter' is declared unconditionally and only the derived override is guarded, so the
%% control blocks lay out as the shipped library's either way. From 0.86 to 0.190 neither macro was predefined, since
%% nothing here made a type_info then; the program's own `typeid' and `dynamic_cast' run since 0.108.
pp_predef('__GXX_RTTI', cpp_rtti, '1').
%% `__OPTIMIZE_SIZE__' IS NOT PREDEFINED (0.162), as clang predefines it only at -Os and -Oz: libc++ 21 vectorizes its
%% `mismatch' (and the `lexicographical_compare' and `operator<' of integers built on it) behind `_LIBCPP_HAS_ALGORITHM_VECTOR_UTILS
%% && !defined(__OPTIMIZE_SIZE__)', over `__attribute__((__ext_vector_type__(N)))' types and the vector builtins, which this
%% compiler reads and lowers since 0.162. From 0.92 to 0.161 it was predefined in C++ to keep that road off, since nothing
%% here read a vector type; libc++ 18 reads the macro nowhere.
pp_predef('__GXX_WEAK__', cpp, '1').
pp_predef('__STDCPP_DEFAULT_NEW_ALIGNMENT__', cpp, '16UL').
pp_predef('__STDCPP_THREADS__', cpp, '1').
pp_predef('__cplusplus', cpp, '201703L').
pp_predef('__cpp_aggregate_bases', cpp, '201603L').
pp_predef('__cpp_aggregate_nsdmi', cpp, '201304L').
pp_predef('__cpp_alias_templates', cpp, '200704L').
pp_predef('__cpp_aligned_new', cpp, '201606L').
pp_predef('__cpp_attributes', cpp, '200809L').
pp_predef('__cpp_binary_literals', cpp, '201304L').
pp_predef('__cpp_capture_star_this', cpp, '201603L').
pp_predef('__cpp_constexpr', cpp, '201603L').
pp_predef('__cpp_constexpr_in_decltype', cpp, '201711L').
pp_predef('__cpp_decltype', cpp, '200707L').
pp_predef('__cpp_decltype_auto', cpp, '201304L').
pp_predef('__cpp_deduction_guides', cpp, '201703L').
pp_predef('__cpp_delegating_constructors', cpp, '200604L').
pp_predef('__cpp_deleted_function', cpp, '202403L').
pp_predef('__cpp_digit_separators', cpp, '201309L').
pp_predef('__cpp_enumerator_attributes', cpp, '201411L').
pp_predef('__cpp_exceptions', cpp_eh, '199711L').   % see EXCEPTIONS above
pp_predef('__cpp_fold_expressions', cpp, '201603L').
pp_predef('__cpp_generic_lambdas', cpp, '201304L').
pp_predef('__cpp_guaranteed_copy_elision', cpp, '201606L').
pp_predef('__cpp_hex_float', cpp, '201603L').
pp_predef('__cpp_if_constexpr', cpp, '201606L').
pp_predef('__cpp_impl_destroying_delete', cpp, '201806L').
pp_predef('__cpp_inheriting_constructors', cpp, '201511L').
pp_predef('__cpp_init_captures', cpp, '201304L').
pp_predef('__cpp_initializer_lists', cpp, '200806L').
pp_predef('__cpp_inline_variables', cpp, '201606L').
pp_predef('__cpp_lambdas', cpp, '200907L').
pp_predef('__cpp_named_character_escapes', cpp, '202606L').   % clang 23's value at each level (1.6.126); P2071's 202207L until then (0.194)
pp_predef('__cpp_namespace_attributes', cpp, '201411L').
pp_predef('__cpp_nested_namespace_definitions', cpp, '201411L').
pp_predef('__cpp_noexcept_function_type', cpp, '201510L').
pp_predef('__cpp_nontype_template_args', cpp, '201411L').
pp_predef('__cpp_nontype_template_parameter_auto', cpp, '201606L').
pp_predef('__cpp_nsdmi', cpp, '200809L').
pp_predef('__cpp_pack_indexing', cpp, '202311L').
pp_predef('__cpp_placeholder_variables', cpp, '202306L').
pp_predef('__cpp_range_based_for', cpp, '201603L').
pp_predef('__cpp_raw_strings', cpp, '200710L').
pp_predef('__cpp_ref_qualifiers', cpp, '200710L').
pp_predef('__cpp_return_type_deduction', cpp, '201304L').
pp_predef('__cpp_rtti', cpp_rtti, '199711L').   % see RTTI above
pp_predef('__cpp_rvalue_references', cpp, '200610L').
pp_predef('__cpp_sized_deallocation', cpp, '201309L').
pp_predef('__cpp_static_assert', cpp, '202306L').
pp_predef('__cpp_static_call_operator', cpp, '202207L').
pp_predef('__cpp_structured_bindings', cpp, '202411L').
pp_predef('__cpp_template_auto', cpp, '201606L').
pp_predef('__cpp_template_template_args', cpp, '201611L').
pp_predef('__cpp_threadsafe_static_init', cpp, '200806L').
pp_predef('__cpp_trivial_relocatability', cpp, '202502L').
pp_predef('__cpp_unicode_characters', cpp, '200704L').
pp_predef('__cpp_unicode_literals', cpp, '200710L').
pp_predef('__cpp_user_defined_literals', cpp, '200809L').
pp_predef('__cpp_variable_templates', cpp, '201304L').
pp_predef('__cpp_variadic_friend', cpp, '202403L').
pp_predef('__cpp_variadic_templates', cpp, '200704L').
pp_predef('__cpp_variadic_using', cpp, '201611L').
pp_predef('__private_extern__', cpp, 'extern').
%% the levels above C++17, from the reference compiler's -dM -E at each (2026-09-06): what appears or changes
pp_predef('__cplusplus', cpp20, '202002L').
pp_predef('__CLANG_ATOMIC_CHAR8_T_LOCK_FREE', cpp20, '2').
pp_predef('__GCC_ATOMIC_CHAR8_T_LOCK_FREE', cpp20, '2').
pp_predef('__cpp_aggregate_paren_init', cpp20, '201902L').
pp_predef('__cpp_char8_t', cpp20, '202207L').
pp_predef('__cpp_concepts', cpp20, '202002').
pp_predef('__cpp_conditional_explicit', cpp20, '201806L').
pp_predef('__cpp_consteval', cpp20, '202211L').
pp_predef('__cpp_constexpr', cpp20, '202002L').
pp_predef('__cpp_constexpr_dynamic_alloc', cpp20, '201907L').
pp_predef('__cpp_constinit', cpp20, '201907L').
pp_predef('__cpp_designated_initializers', cpp20, '201707L').
pp_predef('__cpp_generic_lambdas', cpp20, '201707L').
pp_predef('__cpp_impl_coroutine', cpp20, '201902L').
pp_predef('__cpp_impl_three_way_comparison', cpp20, '201907L').
pp_predef('__cpp_init_captures', cpp20, '201803L').
pp_predef('__cpp_modules', cpp20, '1').
pp_predef('__cpp_using_enum', cpp20, '201907L').
pp_predef('__cplusplus', cpp23, '202302L').
pp_predef('__cpp_auto_cast', cpp23, '202110L').
pp_predef('__cpp_constexpr', cpp23, '202211L').
pp_predef('__cpp_explicit_this_parameter', cpp23, '202110L').
pp_predef('__cpp_if_consteval', cpp23, '202106L').
pp_predef('__cpp_implicit_move', cpp23, '202207L').
pp_predef('__cpp_multidimensional_subscript', cpp23, '202211L').
pp_predef('__cpp_range_based_for', cpp23, '202211L').
pp_predef('__cpp_size_t_suffix', cpp23, '202011L').
pp_predef('__cplusplus', cpp26, '202400L').
pp_predef('__cpp_constexpr', cpp26, '202406L').

%% ---- -E: the flattened stream spelled back as text ------------------------------
%% ccl_pp_spell(+Tokens, -Codes): one token after another, a space between, a
%% newline where the line changes (blank lines where lines were skipped, up to
%% three, so the text keeps some of the shape); a string with its escapes,
%% a char as its code, a number as its value with its suffix
ccl_pp_spell(Tokens, Codes) :- ccl_pp_spell_(Tokens, 0, Codes).
ccl_pp_spell_([], _, [10]).
ccl_pp_spell_([tok(K, V, L)|Ts], after(L0), Codes) :- !, ( L =:= L0 -> Codes = [10|C1], L1 = 0 ; Codes = C1, L1 = L0 ), ccl_pp_spell_([tok(K, V, L)|Ts], L1, C1).
ccl_pp_spell_([tok(pragma, V, L)|Ts], L0, Codes) :- !, ( L =:= L0 -> Codes = [10|C1] ; L0 =:= 0 -> Codes = C1 ; L - L0 > 3 -> Codes = [10, 10, 10|C1] ; L - L0 =:= 3 -> Codes = [10, 10|C1] ; Codes = [10|C1] ),
    ccl_pp_spell_tok(pragma, V, C1, C2), ccl_pp_spell_(Ts, after(L), C2).   % a pragma that `_Pragma' writes in a line has one of its own, and the line goes on after it (1.6.196): the text read back lost the rest of the line
ccl_pp_spell_([tok(K, V, L)|Ts], L0, Codes) :-
    ( L =:= L0 -> Codes = [32|C1] ; L0 =:= 0 -> Codes = C1 ; L - L0 > 3 -> Codes = [10, 10, 10|C1] ; L - L0 =:= 3 -> Codes = [10, 10|C1] ; Codes = [10|C1] ),   % a smaller line: another file begins
    ccl_pp_spell_tok(K, V, C1, C2), ccl_pp_spell_(Ts, L, C2).
ccl_pp_spell_tok(str, Cs, [34|Out], Rest) :- !, pp_escape(Cs, 34, esc, E), append(E, [34|Rest], Out).
ccl_pp_spell_tok(chr, C, [39|Out], Rest) :- !, pp_escape([C], 39, esc, E), append(E, [39|Rest], Out).
ccl_pp_spell_tok(u8str, Cs, [0'u, 0'8, 34|Out], Rest) :- !, pp_escape(Cs, 34, esc, E), append(E, [34|Rest], Out).   % u8"..." and u8'c', kinds of their own (0.196)
ccl_pp_spell_tok(u8chr, C, [0'u, 0'8, 39|Out], Rest) :- !, pp_escape([C], 39, esc, E), append(E, [39|Rest], Out).
ccl_pp_spell_tok(K, Cs, [P, 34|Out], Rest) :- pp_str_prefix(K, [P]), !, pp_escape(Cs, 34, esc, E), append(E, [34|Rest], Out).   % THE PREFIXED LITERALS SPELL WITH THEIR PREFIX (0.93): `L"true"' came out as a code list in the flattened text, which no reader takes -- the census's road, not the gate's, which reads the tokens
ccl_pp_spell_tok(K, C, [P, 39|Out], Rest) :- pp_chr_prefix(K, [P]), !, pp_escape([C], 39, esc, E), append(E, [39|Rest], Out).
ccl_pp_spell_tok(uint, N, Out, Rest) :- !, pp_int_codes(N, Cs), append(Cs, [0'u|Rest], Out).
ccl_pp_spell_tok(long, N, Out, Rest) :- !, pp_int_codes(N, Cs), append(Cs, [0'l|Rest], Out).
ccl_pp_spell_tok(ulong, N, Out, Rest) :- !, pp_int_codes(N, Cs), append(Cs, [0'u, 0'l|Rest], Out).
ccl_pp_spell_tok(llong, N, Out, Rest) :- !, pp_int_codes(N, Cs), append(Cs, [0'l, 0'l|Rest], Out).   % `9ll' and `9ull', kinds of their own (0.179)
ccl_pp_spell_tok(ullong, N, Out, Rest) :- !, pp_int_codes(N, Cs), append(Cs, [0'u, 0'l, 0'l|Rest], Out).
ccl_pp_spell_tok(bitint, N, Out, Rest) :- !, pp_int_codes(N, Cs), append(Cs, [0'w, 0'b|Rest], Out).        % C23's `wb' and `uwb' (0.93): the suffix was lost in the flattened text
ccl_pp_spell_tok(ubitint, N, Out, Rest) :- !, pp_int_codes(N, Cs), append(Cs, [0'u, 0'w, 0'b|Rest], Out).
ccl_pp_spell_tok(pp, A, [35|Out], Rest) :- !, atom_codes(A, Cs), append(Cs, Rest, Out).
ccl_pp_spell_tok(other, C, Cs, Rest) :- atom(C), !, atom_codes(C, C0), append(C0, Rest, Cs).
ccl_pp_spell_tok(other, C, [C|Rest], Rest) :- !.   % a character that begins no token (0.210)
ccl_pp_spell_tok(num, Cs, Out, Rest) :- !, append(Cs, Rest, Out).   % a number as written, -E's (0.228, pp_norm_toks/2)
ccl_pp_spell_tok(pragma, pack(As), Out, Rest) :- !, atomic_list_concat(As, ', ', A), atomic_list_concat(['#pragma pack(', A, ')'], P), atom_codes(P, Cs), append(Cs, Rest, Out).   % GCC's #pragma pack, a token of its own (1.6.82)
ccl_pp_spell_tok(pragma, msg(K, M), Out, Rest) :- !, atom_codes(M, Cs), pp_msg_escape(Cs, Es), atom_codes(E, Es),   % a message's pragma, as clang's printer (1.6.184)
    ( K == message -> atomic_list_concat(['#pragma message("', E, '")'], P) ; atomic_list_concat(['#pragma GCC warning "', E, '"'], P) ), atom_codes(P, PCs), append(PCs, Rest, Out).
ccl_pp_spell_tok(pragma, raw(A), Out, Rest) :- !, atom_concat('#pragma ', A, P), atom_codes(P, Cs), append(Cs, Rest, Out).   % another pragma's line (1.6.184)
ccl_pp_spell_tok(pragma, line(A), Out, Rest) :- !, atom_codes(A, Cs), append(Cs, Rest, Out).   % -dD's and -dI's (1.6.214, pp_dd/5)
ccl_pp_spell_tok(pragma, weak(N), Out, Rest) :- !, atom_concat('#pragma weak ', N, P), atom_codes(P, Cs), append(Cs, Rest, Out).
ccl_pp_spell_tok(pragma, weak(N, Tg), Out, Rest) :- !, atomic_list_concat(['#pragma weak ', N, ' = ', Tg], P), atom_codes(P, Cs), append(Cs, Rest, Out).   % ... and its alias (1.6.88)   % GCC's #pragma weak (1.6.84)
ccl_pp_spell_tok(cocolog, A, Out, Rest) :- !, atom_codes('#cocolog', H), atom_codes(A, Cs), atom_codes('#end', E), append(H, [10|Cs], O1), append(O1, [10|E], O2), append(O2, Rest, Out).
ccl_pp_spell_tok(imag, F, Out, Rest) :- !, number_codes(F, Cs), append(Cs, [0'i|Rest], Out).                   % the imaginary literal spelled back, `2.0i' (0.101)
ccl_pp_spell_tok(imagf, F, Out, Rest) :- !, number_codes(F, Cs), append(Cs, [0'i, 0'f|Rest], Out).
ccl_pp_spell_tok(imagl, A, Out, Rest) :- !, atom_codes(A, Cs), append(Cs, [0'i, 0'l|Rest], Out).   % a long double's text (0.154)
ccl_pp_spell_tok(K, N, Out, Rest) :- pp_imag_suffix(K, Sfx), !, pp_int_codes(N, Cs), append(Sfx, Rest, Tail), append(Cs, Tail, Out).
ccl_pp_spell_tok(floatf, F, Out, Rest) :- !, pp_float_codes(F, Cs), append(Cs, [0'f|Rest], Out).
ccl_pp_spell_tok(K, A, Out, Rest) :- pp_dec_suffix(K, Sfx), !, atom_codes(A, Cs), append(Sfx, Rest, R1), append(Cs, R1, Out).
ccl_pp_spell_tok(floatl, A, Out, Rest) :- !, atom_codes(A, Cs), append(Cs, [0'L|Rest], Out).
ccl_pp_spell_tok(floatq, A, Out, Rest) :- !, atom_codes(A, Cs), append(Cs, [0'Q|Rest], Out).   % a __float128 literal: its text (1.6.96)   % a long double literal: its text (0.154)
ccl_pp_spell_tok(floatudl, fs(A, S), Out, Rest) :- !, atom_codes(A, C1), atom_codes(S, C2), append(C2, Rest, R1), append(C1, R1, Out).   % `0.1_v', the suffix right after the text (0.160)
ccl_pp_spell_tok(float, F, Out, Rest) :- !, pp_float_codes(F, Cs), append(Cs, Rest, Out).
ccl_pp_spell_tok(_, V, Out, Rest) :- ( atom(V) -> atom_codes(V, Cs) ; number_codes(V, Cs) ), append(Cs, Rest, Out).
%% ... a message's text as clang's printer writes it: its characters as UTF-8 bytes, and a quote, a backslash and a byte that is no
%% printable ASCII as three octal digits
pp_msg_escape(Cs, Out) :- pp_msg_utf8(Cs, Bs), pp_msg_bytes(Bs, Out).
pp_msg_utf8([], []).
pp_msg_utf8([C|Cs], Bs) :- ( C >= 128 -> ccl_utf8(C, Bs, Bs1) ; Bs = [C|Bs1] ), pp_msg_utf8(Cs, Bs1).
pp_msg_bytes([], []).
pp_msg_bytes([B|Bs], Out) :- ( ( B < 32 ; B >= 127 ; B =:= 0'" ; B =:= 0'\\ ) -> D1 is B >> 6, D2 is (B >> 3) /\ 7, D3 is B /\ 7, X1 is D1 + 0'0, X2 is D2 + 0'0, X3 is D3 + 0'0, Out = [0'\\, X1, X2, X3|Out1] ; Out = [B|Out1] ), pp_msg_bytes(Bs, Out1).
pp_int_codes(big(A), Cs) :- !, atom_codes(A, Cs).                                    % a literal past 2^60 spells as its digits (0.94's big(Atom); 0.99: the flattened text had `big(0xff...)ul', which no reader takes -- the census's road only)
pp_int_codes(N, Cs) :- number_codes(N, Cs).
%% A FLOAT'S TEXT (0.143): cocolog writes the fewest digits that read back as the same double since 1.10.28, so a finite
%% value is spelled exactly; an infinity -- a literal past the largest double, which the lexer made infinite -- is
%% `1e999', which a C reader makes infinite again. Every value past 1.0e308 was spelled so before, against the 15 digits
%% cocolog wrote, and `__DBL_MAX__' and `1.5e308' became infinities in the text of `-E'
pp_float_codes(F, Cs) :- F > 1.7976931348623157e308, !, atom_codes('1e999', Cs).
pp_float_codes(F, Cs) :- F < -1.7976931348623157e308, !, atom_codes('-1e999', Cs).
pp_float_codes(F, Cs) :- number_codes(F, Cs).
ccl_pp_hexn(0, [0'0]) :- !.
ccl_pp_hexn(C, Hs) :- ccl_pp_hexn_(C, [], Hs).
ccl_pp_hexn_(0, Acc, Acc) :- !.
ccl_pp_hexn_(C, Acc, Hs) :- D is C mod 16, C1 is C // 16, ccl_pp_hexd(D, H), ccl_pp_hexn_(C1, [H|Acc], Hs).
ccl_pp_hexd(D, H) :- ( D < 10 -> H is 0'0 + D ; H is 0'a + D - 10 ).
