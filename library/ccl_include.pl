%% cicilang -- library(ccl_include): an #include, found on the inclusion
%% path and read into an AST of its own, as the including file is parsed.
%%
%% When the parser (library(ccl_syntax)) meets `#include <name>' or
%% `#include "name"' at file scope it calls ccl_include/2 here, which finds
%% the file and reads it with the same reader -- recursively, since that
%% file's includes are met the same way -- and the includer's AST holds
%%
%%   include(Line, Spec, Resolved)
%%     Spec      system(Name) for <name>, local(Name) for "name"
%%     Resolved  file(Path, How, Unit) | macros(Path, Preds) | missing | cyclic(Path)
%%     How       raw           the file as written read whole, and that is its AST
%%               preprocessed  raw did not read whole (a system header is
%%                             conditionals and macros the reader does not expand),
%%                             so THAT FILE went through the preprocessor,
%%                             library(ccl_pp) -- cocolog's own -- and the result read
%%               unreadable    neither read: a lexical error
%%     Unit      unit(Items) | partial(unit(Items), line(L), near(F)) | none
%%
%% and the typedef names the included unit declares are known to the rest
%% of the including file. A header is read once per process (a global by
%% path) and never twice on one path (cyclic).
%%
%% THE INCLUSION PATH, in order: the including file's directory (for a
%% quoted name only), then ccl_include_dir/1 facts, then $CICILANG_INCLUDE
%% split on colons, then $COCOLOG_LIBRARY's directories (the macro files
%% this repository ships), then the toolchain's directories from where the
%% conventions put them (ccl_toolchain_dirs/1: the C++ library, this
%% compiler's own library/include, /usr/local/include, the SDK -- no tool
%% is run), cached; ccl_include_path_reset/0 forgets it.
%%
%% THE CACHE: a file read whole -- the one cicilang_ast/2 was given, and every
%% include -- is remembered in the knowledge base keyed by its modification
%% time and the reader's version, one clause per top-level item, so under
%% --embed it is in the store for the next process and is loaded from there
%% instead of re-read while time_file/2 answers the same time (and every
%% header it includes is at its remembered time too). A bare --embed opens
%% ./KB in the working directory: run cocolog with it from the project
%% directory and each system header is parsed once per project.
%%
%% THE SURFACE:
%%   ccl_read_file(+File, -AST, -Rest)      the top of cicilang_ast/3
%%   ccl_kb_forget                          drop every remembered file
%%   ccl_kb_forget_file(+Path)              drop one
%%   ccl_include(+Spec, -Resolved)          one include, from the current file
%%   ccl_include_path(-Dirs)                the inclusion path in force
%%   ccl_include_path_reset                 forget the cached toolchain list
%%   ccl_include_dir(?Dir)                  dynamic: assert a -I directory
%%   ccl_load_macros(+PlPath, -Preds)       load a macro file, register its predicates
%%   ccl_standard_macros                    register format/print/println (every unit does)
%%   ccl_declares(+Unit, +Name, -Item)      the function, declaration or typedef
%%                                          of Name, in the unit or any include
%%   ccl_unit_typedefs(+Unit, -Names)       every typedef name, includes too

:- use_module(library(ccl_syntax)).
:- use_module(library(ccl_alike)).
:- use_module(library(ccl_recover)).
:- use_module(library(ccl_infer)).
:- use_module(library(ccl_pp)).
:- use_module(library(process)).
:- use_module(library(os)).
:- dynamic ccl_include_dir/1.

%% ---- a line that carries its file ----------------------------------------------------------------
%% A TOKEN OF ANOTHER FILE THAN THE ONE THAT ITS ITEM IS SAID IN CARRIES ITS FILE IN ITS LINE (1.6.196; clang's SourceLocation, one number
%% for a file and a place in it): a line is a number below 2^26 in the file that the walk stands in, and I * 2^26 + L is line L of the I-th
%% file of `'$ccl_lfiles'', lf(Path, I, Gen, Top) -- the text of a file that an #include inside an item, a namespace's braces or an
%% `extern "C"' block's puts in place, in C and in C++, and in C++ every line of the program's own headers, whose items the desugaring
%% makes one list of. Every pass keeps a line as it is given; the driver, the debug information and the doors read it back
%% (ccl_line_plain/3), so each word of a header's text names the header and its line. The words named the includer's file at the header's
%% line, `x.cpp:2: error: no member named 'b' in 's'' for clang++'s `h.h:2', and a file put in place its #include's line. Top is the line
%% of the program's file whose #include brought the file in the run Gen, by which two lines of two files are ordered (ccl_line_before/2)
ccl_line_file(P, Top) :- ( nb_current('$pp_gen', G) -> true ; G = 0 ), ( nb_current('$ccl_lfiles', Fs) -> true ; Fs = [] ),
    (   select(lf(P, I, G0, _), Fs, Fs1) -> ( G0 == G -> true ; nb_setval('$ccl_lfiles', [lf(P, I, G, Top)|Fs1]) )
    ;   findall(J, member(lf(_, J, _, _), Fs), Js), max_list([0|Js], N), I is N + 1, nb_setval('$ccl_lfiles', [lf(P, I, G, Top)|Fs]) ).
ccl_line_code(P, L, C) :- integer(L), L > 0, L < 67108864, nb_current('$ccl_lfiles', Fs), memberchk(lf(P, I, _, _), Fs), !, C is I * 67108864 + L.
ccl_line_code(_, L, L).
ccl_line_plain(C, P, L) :- integer(C), C >= 67108864, I is C >> 26, nb_current('$ccl_lfiles', Fs), memberchk(lf(P, I, _, _), Fs), L is C /\ 67108863.
ccl_line_before(A, B) :- ccl_line_key(A, K), ccl_line_key(B, J), K @< J.
ccl_line_key(C, k(Top, I, L)) :- ccl_line_plain(C, _, L), !, I is C >> 26, nb_getval('$ccl_lfiles', Fs), memberchk(lf(_, I, _, Top), Fs).
ccl_line_key(L, k(L, 0, 0)).
%% a term with each such line the line of its file, and a term whose places name the file too: here(F, L), where(Fn, line(L))
ccl_plain_lines(T, T) :- \+ nb_current('$ccl_lfiles', [_|_]), !.
ccl_plain_lines(T0, T) :- ccl_plain_term(T0, T).
ccl_plain_term(C, L) :- integer(C), !, ( C >= 67108864, ccl_line_plain(C, _, L0) -> L = L0 ; L = C ).
ccl_plain_term(T, T) :- \+ compound(T), !.
ccl_plain_term([X0|Xs0], [X|Xs]) :- !, ccl_plain_term(X0, X), ccl_plain_term(Xs0, Xs).
ccl_plain_term(n(C, Ws), n(at(P, L), Ws)) :- ccl_line_plain(C, P, L), !.   % an error's note at a header's line (dr_eval_notes/2)
ccl_plain_term(n(K, Ws), n(at(P, L), Ws)) :- compound(K), ( K = in(_, C) ; K = fn(_, C) ), ccl_line_plain(C, P, L), !.
ccl_plain_term(here(_, C), here(P, L)) :- ccl_line_plain(C, P, L), !.
ccl_plain_term(cicilang_ast(_, line(C), near(N0)), cicilang_ast(P, line(L), near(N))) :- ccl_line_plain(C, P, L), !, ccl_plain_term(N0, N).
ccl_plain_term(T0, T) :- T0 =.. [F|As0], ccl_plain_term(As0, As), T =.. [F|As].

%% ---- what lives only in this process ----------------------------------------
%% A `:- dynamic' here PERSISTS under the store (see RULES.md), so the units
%% read in this process, the files being read (the cycle guard) and the macro
%% files loaded are globals, not clauses: nb_setval/2 is the process's own.
ccl_unit_cached(Path, How, Unit) :- ccl_unit_key(Path, K), ccl_global('$ccl_unit_paths', Ps, []), memberchk(K, Ps), nb_getval(K, How-Unit).
ccl_unit_cache(Path, How, Unit) :- ccl_unit_key(Path, K), nb_setval(K, How-Unit), ccl_global('$ccl_unit_paths', Ps, []), nb_setval('$ccl_unit_paths', [K|Ps]).
%% A UNIT IS READ ONCE PER PROCESS AT EACH LEVEL (0.99): the key carries the language's level, since a header's forms are the
%% level's -- `<stddef.h>' read for a C17 fixture and served to a C23 one in the same process gave it `typeof(id(nullptr))' for
%% `nullptr_t' (the compile gate builds every fixture in one process, and the new `atomic.c' put a C17 read of the header first)
ccl_unit_key(Path, K) :- ccl_read_level(Std), atomic_list_concat(['$ccl_unit:', Path, '@', Std], K).
%% THE READ'S LEVEL, in each key of a read -- the unit cache, the header macros' memo, the store: C++'s level, or C's with
%% `t' where trigraphs are read and `i' in an ISO mode (0.214: __STRICT_ANSI__ changes what glibc declares in C, and
%% -std=c23 and -std=gnu23 read one key). C++'s keys and its summaries' take no mode: neither libc++ nor glibc under the
%% _GNU_SOURCE that clang++ predefines reads otherwise for it
ccl_read_level(Std) :- ( ccl_lang(cpp) -> ccl_std(S1) ; ccl_c_std(S0), ( nb_current('$ccl_trigraphs', yes) -> T = t ; T = '' ), ( nb_current('$ccl_iso', yes) -> I = i ; I = '' ), atomic_list_concat([S0, T, I], S1) ),
    ccl_ftm_tag(F), ( F == '' -> Std = S1 ; atom_concat(S1, F, Std) ).
%% ... AND THE PROGRAM'S FEATURE-TEST MACROS (0.214; '$pp_ftm', pp_ftm_find/1), folded: a header read under the file's
%% `_POSIX_C_SOURCE' is another read, in both languages; nothing where the file defines none
ccl_ftm_tag(T) :- ( nb_current('$pp_ftm', L), L \== [] -> term_to_atom(L, A), atom_codes(A, Cs), ccl_fold(Cs, 7, 131, S1), ccl_fold(Cs, 13, 137, S2), atomic_list_concat(['@f', S1, '-', S2], T) ; T = '' ).
ccl_reading(Path) :- ccl_global('$ccl_reading', L, []), memberchk(Path, L).
ccl_reading_push(Path) :- ccl_global('$ccl_reading', L, []), nb_setval('$ccl_reading', [Path|L]).
ccl_reading_pop(Path) :- ccl_global('$ccl_reading', L, []), ccl_delete_one(L, Path, L1), nb_setval('$ccl_reading', L1).
ccl_delete_one([], _, []).
ccl_delete_one([X|T], X, T) :- !.
ccl_delete_one([Y|T], X, [Y|T1]) :- ccl_delete_one(T, X, T1).
ccl_macro_loaded(Path, Preds) :- ccl_global('$ccl_macro_files', L, []), memberchk(Path-Preds, L).
ccl_macro_note(Path, Preds) :- ccl_global('$ccl_macro_files', L, []), nb_setval('$ccl_macro_files', [Path-Preds|L]).
%% THE FILES THAT A MACRO FILE LOADS BY A DIRECTIVE ARE ITS UNIT'S TOO (0.282): a macro file may load another -- ccllib's
%% <set.pl> has `:- ensure_loaded(library(ccllib/tree)).' -- and what a unit holds comes from that file's clauses as from
%% the macro file's own. ccl_macro_loads(+Path, -Files) gives each file that Path loads so, at any depth: library(Dir/Name)
%% is found on $COCOLOG_LIBRARY, another name beside the file that loads it. A unit kept in the store, its IR there and a
%% C++ file's kept IR name these files with the macro file (ccl_kb_flatten/4, ccl_kb_macro_deps/3, dr_items_deps/2). Until
%% 0.282 they named the macro file alone: tree.pl changed, and a program over <set.pl> was served its old IR. The answer
%% is kept for the process
ccl_macro_loads(Path, Files) :-
    ccl_global('$ccl_macro_loads', L, []),
    (   memberchk(Path-Fs, L) -> Files = Fs
    ;   ccl_macro_loads_([Path], [Path], All), ccl_delete_one(All, Path, Fs0), sort(Fs0, Files),
        nb_setval('$ccl_macro_loads', [Path-Files|L]) ).
ccl_macro_loads_([], Seen, Seen).
ccl_macro_loads_([P|Ps], Seen, All) :-
    ccl_macro_loads_of(P, Fs), ccl_new_files(Fs, Seen, New), append(Seen, New, Seen1), append(Ps, New, Todo),
    ccl_macro_loads_(Todo, Seen1, All).
ccl_new_files([], _, []).
ccl_new_files([F|Fs], Seen, New) :- ( memberchk(F, Seen) -> New = New1 ; New = [F|New1] ), ccl_new_files(Fs, [F|Seen], New1).
%% what one file loads: each `:- ensure_loaded(S).', `:- consult(S).', `:- use_module(S).', `:- include(S).' and
%% `:- [S].' of its text, S one name or a list; a name that is no file here is passed over
ccl_macro_loads_of(P, Fs) :-
    (   catch(read_file_to_codes(P, Codes), _, fail)
    ->  atom_codes(A, Codes), atomic_list_concat(Lines, '\n', A), ccl_pl_directives(Lines, Texts), ccl_pl_loads(Texts, P, Fs)
    ;   Fs = [] ).
%% the directives of a file's text, cheaply: a line that begins with `:-', with the four lines after it, is read as the
%% load reads a clause (ccl_pl_clauses/2), and its first clause is the directive. The file's other lines are not walked
%% character by character: ccllib's tree.pl has 600, and its split into clauses took 13 ms of each build over <set.pl>,
%% where the three files of <set.pl> take 3 ms so
ccl_pl_directives([], []).
ccl_pl_directives([L|Ls], Ts) :-
    (   sub_atom(L, 0, 2, _, ':-'), ccl_pl_window([L|Ls], 5, W), atomic_list_concat(W, '\n', A), atom_codes(A, Cs),
        ccl_pl_clauses(Cs, [T|_])
    ->  Ts = [T|Ts1]
    ;   Ts = Ts1 ),
    ccl_pl_directives(Ls, Ts1).
ccl_pl_window([], _, []) :- !.
ccl_pl_window(_, 0, []) :- !.
ccl_pl_window([L|Ls], N, [L|W]) :- N1 is N - 1, ccl_pl_window(Ls, N1, W).
ccl_pl_loads([], _, []).
ccl_pl_loads([Text|Ts], P, Fs) :-
    (   sub_atom(Text, 0, 2, _, ':-'), catch(term_to_atom(Term, Text), _, fail), nonvar(Term), Term = (:- G), nonvar(G),
        ccl_pl_load_goal(G, Specs)
    ->  ccl_pl_load_files(Specs, P, F1), ccl_pl_loads(Ts, P, F2), append(F1, F2, Fs)
    ;   ccl_pl_loads(Ts, P, Fs) ).
ccl_pl_load_goal(ensure_loaded(S), Ss) :- !, ccl_pl_specs(S, Ss).
ccl_pl_load_goal(consult(S), Ss) :- !, ccl_pl_specs(S, Ss).
ccl_pl_load_goal(use_module(S), Ss) :- !, ccl_pl_specs(S, Ss).
ccl_pl_load_goal(use_module(S, _), Ss) :- !, ccl_pl_specs(S, Ss).
ccl_pl_load_goal(include(S), Ss) :- !, ccl_pl_specs(S, Ss).
ccl_pl_load_goal([S|T], [S|T]).
ccl_pl_specs(S, Ss) :- ( is_list(S) -> Ss = S ; Ss = [S] ).
ccl_pl_load_files([], _, []).
ccl_pl_load_files([S|Ss], P, Fs) :- ( ccl_pl_load_file(S, P, F) -> Fs = [F|Fs1] ; Fs = Fs1 ), ccl_pl_load_files(Ss, P, Fs1).
ccl_pl_load_file(S, _, _) :- var(S), !, fail.
ccl_pl_load_file(library(S), _, F) :- !, ccl_pl_spec_path(S, Rel), ccl_library_dirs(Ds), member(D, Ds), ccl_pl_file_at(D, Rel, F), !.
ccl_pl_load_file(S, P, F) :- ccl_pl_spec_path(S, Rel), file_directory_name(P, D), ( ccl_pl_file_at(D, Rel, F) -> true ; ccl_pl_file_named(Rel, F) ), !.
ccl_pl_spec_path(S, _) :- var(S), !, fail.
ccl_pl_spec_path(A/B, P) :- !, ccl_pl_spec_path(A, PA), ccl_pl_spec_path(B, PB), atomic_list_concat([PA, '/', PB], P).
ccl_pl_spec_path(A, A) :- atom(A).
ccl_pl_file_at(D, Rel, F) :- atomic_list_concat([D, '/', Rel], F0), ccl_pl_file_named(F0, F).
ccl_pl_file_named(F0, F) :- ( exists_file(F0) -> F = F0 ; atom_concat(F0, '.pl', F), exists_file(F) ).

%% ---- the top ----------------------------------------------------------------
%% THE CACHE, as it must be under cocolog (a finding, in RULES.md): a
%% predicate with ONE clause over about 8 KB loses EVERY clause in the store,
%% silently -- so a unit is stored one clause per top-level item, with its
%% count, and an include inside it as a reference to the header's own cached
%% unit; '$ccl_ast'/3 is declared by ccl_kb_ready/0, a file's item predicate
%% by ccl_kb_items/2 (the '$ccl_item'(Path, ...) below reads '$ccl_items:Path'(...)):
%%      '$ccl_ast'(Path, Key, meta(What, Count, Deps))
%%      '$ccl_item'(Path, Key, Index, Item)     Item's include(L, S, file(P, How, U))
%%                                              stored as include(L, S, ref(P, How)), or
%%                                              ref(P, How, Cfg) under its own configuration (0.239)
%%    What is top | included(How) | included_partial(How, Line, Near); Deps is
%%    [DepPath-DepKey ...], each checked against the header's current key on
%%    load; a count that does not match (an item too big to store) is a miss.
%% A FILE IS NAMED IN THE STORE BY ITSELF, WHATEVER THE WORKING DIRECTORY IS (1.6.192; a report of the owner): a relative path is one
%% name of a file in each directory, and files of an archive have one time, so `make -C a; make -C b' built a's main.c in b, with no
%% word -- the unit, its header `./h.h' and its IR were keyed by the path as given and the time. ccl_file_id(+Path, -Id): an
%% absolute path is its own Id, and a relative one is at(Abs, Path). BOTH ARE IN IT: the absolute path tells two files apart, and the
%% given one two spellings of a file, whose reads hold their spelling -- `__FILE__', the paths of the headers beside it. The store's
%% rows are named by it (ccl_kb_name/2, an atom; a name so made is absolute, and names itself), each key of a file holds it
%% (ccl_kb_key/2), and so do a summary's deps (ccl_dep_times/2) and the C++ IR's key (the driver's
%% dr_cxx_ir_file/3). The words, the notes, -E's and -M's texts and the debug information take the path as given, as before
ccl_file_id(P, P) :- sub_atom(P, 0, 1, _, '/'), !.
ccl_file_id(P, at(A, P)) :- ccl_abs_file(P, A).
%% ... AND A FILE'S STAMP IS ITS TIME AND ITS TEXT (1.6.193; what 1.6.192 left): `ln -sfn b cur' turns cur/m.c to another file of
%% one path and one time, as an archive unpacked over another does, and the build of a's was served. ccl_file_stamp(+Path, -Stamp):
%% st(Time, Fold), the bytes folded by the module (ccl_file_fold/2); each key and each dep holds it. It fails where no file is
ccl_file_stamp(P, st(T, F)) :- once(catch(time_file(P, T), _, fail)), ( catch(ccl_file_fold(P, F0), _, fail) -> F = F0 ; F = 0 ).
%% ... AND WHAT A READ LOOKED FOR IS ITS DEP TOO (1.6.193): `__has_include' and `__has_embed' answer by a file that is there or not, and
%% an #include by the first directory that holds the name, so a file that is made, removed or put into an earlier directory changes
%% a read whose files are all as they were -- each was served the old build. find(Spec, From)-Path, or -none, holds where the look
%% finds the same (ccl_find_now/3); the program's own files' looks alone, as the libraries' stand still
ccl_find_now(Spec, From, R) :- ( catch(ccl_resolve_include(Spec, From, P), _, fail) -> R = P ; R = none ).
ccl_kb_name(P, N) :- ccl_file_id(P, I), ( I = at(A, _) -> atomic_list_concat([A, '@@', P], N) ; N = P ).
ccl_kb_ready :- ccl_ensure_globals, ( nb_getval('$ccl_kb_ready', yes) -> true ; dynamic('$ccl_ast'/3), dynamic('$ccl_hmeta'/3), nb_setval('$ccl_kb_ready', yes) ).
%% The items of a file are a predicate of their own, '$ccl_items:<Path>'(Key,
%% Index, Item): the store grows, once per process that writes a predicate, by
%% about 500 bytes per row THAT predicate holds, whatever the write -- one
%% assertz into a 39k-row '$ccl_item'/4 cost 19.5 MB, and forty writing gate
%% processes made the 870 MB store. A source file's rows are written at every
%% change; in their own small predicate that costs one page.
ccl_kb_items(Path, F) :- ccl_kb_name(Path, N), atom_concat('$ccl_items:', N, F), dynamic(F/3).
ccl_kb_items_goal(Path, K, I, It, T) :- ccl_kb_items(Path, F), T =.. [F, K, I, It].
ccl_kb_forget_items(Path) :- ccl_kb_items_goal(Path, _, _, _, T), retractall(T).
ccl_kb_forget_file(Path) :- ccl_kb_ready, ccl_kb_name(Path, N), retractall('$ccl_ast'(N, _, _)), ccl_kb_forget_items(Path), retractall('$ccl_hmeta'(N, _, _)), ccl_kb_hm(Path, F), T =.. [F, _, _, _], retractall(T).

%% THE TABLES THAT A FILE'S READ OPENS, the main read's and a child's that reads one header for the build (1.6.224, dr_header/3): the child had none, and each died at the first
%% that a rule asks, `'$ccl_guess'' since 1.6.214, with no word and no summary, so the build read every cold header again: a hello over <iostream> took 32 s for 16
ccl_read_tables(File) :- nb_setval('$ccl_arr_bounds', []), nb_setval('$ccl_ifc_plain', []), nb_setval('$cpp_ifc_said', []), nb_setval('$ccl_op_said', []), nb_setval('$ccl_cmp_bad', []), nb_setval('$ccl_news', []), nb_setval('$ccl_placed_news', []), nb_setval('$ccl_ns_seen', []), ccl_nm_open('$ccl_tag_kinds'), nb_setval('$ccl_td_tags', []), ccl_nm_open('$ccl_tag_defs'), nb_setval('$ccl_tag_blocks', []), nb_setval('$ccl_guess', []), nb_setval('$ccl_pend', []), nb_setval('$ccl_late', []), nb_setval('$ccl_tag_early', e([], [])), nb_setval('$ccl_tag_fwd', []), nb_setval('$ccl_inc_wait', []), nb_setval('$ccl_inc_seen', []), nb_setval('$ccl_inc_defs', []), b_setval('$ccl_inc_sto', []), b_setval('$ccl_dcl_cls', []), cpp_nsh_open, nb_setval('$ccl_own_tuple_size', no), ccl_linesegs_drop(File), ccl_nm_open('$ccl_prog_names'), ccl_nm_open('$ccl_prog_over'), nb_setval('$ccl_sz_bad', []), nb_setval('$ccl_targ_faults', []), nb_setval('$ccl_cls_names', []), nb_setval('$ccl_cls_frame', f([])), nb_setval('$ccl_cls_types', none), nb_setval('$ccl_cls_typed', []), nb_setval('$ccl_cls_body', []), nb_setval('$ccl_cls_keys', []), nb_setval('$ccl_cls_deps', []), nb_setval('$ccl_cls_late', no), ccl_nm_open('$ccl_prog_nsnames'), nb_setval('$ccl_prog_using', no), nb_setval('$ccl_op_using', no), nb_setval('$ccl_ue_mlines', []), nb_setval('$ccl_nxkeys', []), nb_setval('$ccl_ns_depth', 0), nb_setval('$ccl_ns_path', []), nb_setval('$ccl_prog_nsdecl', []), nb_setval('$ccl_tpnames', []), nb_setval('$ccl_tmpld', []), nb_setval('$ccl_tplines', []), nb_setval('$ccl_tp_line', 0), nb_setval('$ccl_path_cfgs', []), nb_setval('$pp_inc_cfgs', []), nb_setval('$ccl_sorder', []), nb_setval('$ccl_ctext_fns', []), pp_ftm_find(File), dynamic('$ccl_plainfn'/2), retractall('$ccl_plainfn'(_, _)), dynamic('$ccl_fnword'/4), retractall('$ccl_fnword'(_, _, _, _)), dynamic('$ccl_brinit'/3), retractall('$ccl_brinit'(_, _, _)), retractall('$ccl_item_line'(_, _, _)), dynamic('$ccl_sub_line'/4), retractall('$ccl_sub_line'(_, _, _, _)), dynamic('$ccl_sub_args'/4), retractall('$ccl_sub_args'(_, _, _, _)), nb_setval('$ccl_sub_count', none), dynamic('$ccl_opaque'/2), retractall('$ccl_opaque'(_, _)), ccl_inst_reset, ccl_set_clear('$ccl_btds'), ccl_set_clear('$ccl_cxfns'), ccl_set_clear('$ccl_nxconds').
ccl_read_file(File, AST, Rest) :- ccl_ensure_globals, ccl_set_lang(File), ( nb_current('$ccl_reading', []) -> ccl_lazy_forget, nb_setval('$ccl_src_file', File), ccl_read_tables(File) ; true ), ccl_read_file_(File, AST, Rest), ccl_lm_note(File, AST).   % the file as the compiler was given it: a source location's, and C's `__PRETTY_FUNCTION__' reads its text (0.166)
%% a unit's type macro instances (0.261): none at its start, each made once in it (ccl_tmacro_instance/5)
ccl_inst_reset :- nb_setval('$ccl_tts', []), nb_setval('$ccl_tt_made', []), nb_setval('$ccl_tcs', []), nb_setval('$ccl_drops_due', []), nb_setval('$ccl_promoted', []), nb_setval('$ccl_ns_held', []), nb_setval('$ccl_ns_types', []), nb_setval('$ccl_tc_alias', []), nb_setval('$ccl_tc_ps', []), nb_setval('$ccl_tc_expl', []), nb_setval('$ccl_tc_ns', []), nb_setval('$ccl_hoist_top', []), nb_setval('$ccl_tc_made', []), nb_setval('$ccl_instances', []), nb_setval('$ccl_inst_making', []), nb_setval('$ccl_hoist', []).
%% the language of the file read: C++ by its extension (or forced, cicilang++), C by .c
ccl_set_lang(File) :-
    (   nb_getval('$ccl_lang_forced', F), F \== none -> nb_setval('$ccl_lang', F)
    ;   ccl_lang_of_file(File, L) -> nb_setval('$ccl_lang', L)
    ;   true ).
ccl_lang_of_file(F, L) :- nb_current('$dr_as_lang', As), memberchk(F-L0, As), !, L = L0.   % -x's (1.6.214)
ccl_lang_of_file(F, cpp) :- member(E, ['.cpp', '.cc', '.cxx', '.C', '.hpp', '.hh', '.hxx', '.cppm', '.ccm', '.cxxm', '.ixx', '.mpp']), sub_atom(F, _, _, 0, E), !.   % a module interface unit's names too (0.108)
ccl_lang_of_file(F, c) :- sub_atom(F, _, _, 0, '.c'), !.
ccl_read_file_(File, AST, Rest) :-
    ccl_kb_cached(File, top, AST0), !, AST = AST0, Rest = [], nb_setval('$ccl_far', 0).
%% A FILE WHOSE OWN RUN CHANGED ITS CONFIGURATION IS NOT KEPT (0.215): its key in the store is made before its read,
%% under the feature-test macros found before its first system #include (pp_ftm_find/1), and a `__STDC_WANT_*' name it
%% defines after that changes them in its run (ccl_pp_top_run/4); kept under the key after the read, it was never served
%% and written again at every build. It is read at every build, its headers served from the store, its IR too (dr_ir/3).
%% NOR IS A READ THAT MADE OR MET A TYPE MACRO'S INSTANCE (0.261): what it holds is the unit's -- an instance stands where the
%% unit first used it, and a later use names it alone (ccl_tmacro_instance/5) -- so it is read again in each unit
ccl_read_file_(File, AST, Rest) :-
    ( nb_current('$pp_ftm', FT0) -> true ; FT0 = [] ), ccl_inst_mark(IM), ccl_placed_mark(PlC),
    catch(catch(catch(ccl_pp_top(File, Tokens, _), lexical(L), throw(error(syntax_error(cicilang_ast(File, lexical, line(L))), cicilang_ast(File)))), lexical_char(LC, C), throw(error(syntax_error(cicilang_ast(File, char(C), line(LC))), cicilang_ast(File)))),   % the user's file through the preprocessor
          pp_error(PL, PM), throw(error(pp_error(PM), here(File, PL)))),                                                                     % its own #error, an #embed of nothing
    ( nb_current('$pp_spliced', Sp) -> true ; Sp = [] ),   % the files whose text the run put in place, taken before the parse, whose reads of own headers run top runs of their own (0.310)
    ( nb_current('$ccl_reading', []) -> ccl_inst_reset ; true ),   % THE INSTANCES THAT THE PREPROCESSOR'S READS MADE ARE NOBODY'S (0.261): its run reads each header for its macros, and the parse reads one that met an instance again
    nb_setval('$ccl_macro_late', []), ccl_uses_open(File),   % its names used before any declaration of them, asked at its end (1.1.2, ccl_uses_check/1)
    ccl_with_file(File, ( ccl_unit(Tokens, AST00, Rest), ccl_farthest(F), ccl_tag_lifts(AST00, AST0), ccl_friend_fns(AST0, FNs), b_setval('$ccl_friend_fns', f(FNs)), ccl_uses_check(File), ccl_ns_twin_check(File), ccl_redefinitions(File, Rest, AST0), ccl_scope_dups(File, Rest, AST0), nb_setval('$ccl_tn_notes', []), ( Rest == [] -> ccl_ool_check(File, AST0), ccl_inc_say(File) ; true ), ccl_tn_notes(AST0, AST01), ccl_scd_merge, ccl_use_softs(AST01, AST0s), ccl_early_fns(AST0s), ccl_implicit_calls(AST0s, AST1) )), ccl_with_spliced(Sp, AST1, AST),
    nb_setval('$ccl_far', F), nb_setval('$ccl_stuck', Rest),   % the tokens where the read stopped, which the driver's words of a stop read (1.6.85, dr_c23_stop/4)
    ( nb_current('$pp_ftm', FT1) -> true ; FT1 = [] ),
    ( Rest == [], FT1 == FT0, \+ ccl_inst_since(IM), \+ ccl_placed_since(PlC), \+ ( nb_current('$pp_warnings', Ws), Ws \== [] ), \+ nb_current('$ccl_unused_at', [_|_]), \+ nb_current('$ccl_weak_amb', [_|_]), \+ ( ccl_rc_on, nb_current('$ccl_soft', [_|_]) ) -> ccl_kb_remember(File, top, AST) ; true ).   % ... NOR ONE WHOSE RUN SAID A #warning (1.6.102): a read that the store serves runs nothing; NOR ONE WITH A WEAK ALIAS'S AMBIGUOUS NAME (1.6.103), whose list the lowering asks (ir_weak_amb_value/1); NOR ONE THAT TOOK AN OWN HEADER IN ITS INCLUDER'S PLACE (1.6.190, ccl_placed_since/1)
ccl_kb_key(Path, key(T, V)) :- atom(Path), ccl_file_stamp(Path, T), ccl_reader_version(V0), ccl_read_level(L), ( ccl_lang(cpp) -> V1 = cpp(V0, L) ; L == '17' -> V1 = V0 ; V1 = c(V0, L) ), ccl_kb_dirs_key(V1, V2), ccl_kb_macros_key(Path, V2, V3), ( ccl_file_id(Path, at(A, _)) -> V = at(A, V3) ; V = V3 ).   % a C read at -std=c23 is not the C17 read: <stddef.h> declares nullptr_t and unreachable() at that level only, and the store serves a header's macros and items by this key
%% ... AND THE BUILD'S SEARCH DIRECTORIES (1.6.103): -I's, $CICILANG_INCLUDE's, -iquote's and -idirafter's, each absolute, where any is
%% given -- a read resolves its #include lines by them, and a read kept under -I a was served under -I b, a's header in place of b's,
%% and under none, where clang finds no file. A build with none keeps the key as it was. ... AND EACH AS IT IS GIVEN (1.6.192): a header
%% found by `-I inc' is `inc/v.h' in what the read holds, its `__FILE__' too, and one by `-I ../a/inc' `../a/inc/v.h'
ccl_kb_dirs_key(V1, V) :- ccl_user_dirs(U), ( nb_current('$ccl_quote_dirs', Q) -> true ; Q = [] ), ( nb_current('$ccl_after_dirs', A) -> true ; A = [] ),
    ( nb_current('$ccl_nostd', NS), NS = [_|_] -> NK = [n|NS] ; NK = [] ),   % -nostdinc and its kin, whose reads find other headers (1.6.177)
    ( nb_current('$ccl_preincludes', PIs), PIs = [_|_] -> ( nb_current('$ccl_pre_display', PDs) -> findall(PD, member(_-PD, PDs), PDn) ; PDn = [] ), append([i|PIs], PDn, IK) ; IK = [] ),   % ... and -include's files, which the read holds (1.6.177), by the names that __FILE__ gives (1.6.193)
    ( nb_current('$ccl_embed_dirs', EDs), EDs = [_|_] -> EK = [e|EDs] ; EK = [] ),   % --embed-dir='s (1.6.218)
    append([U, [q|Q], [a|A], NK, IK, EK], Raw),
    (   Raw == [q, a] -> V = V1
    ;   nb_current('$ccl_kb_dirs', c(Raw0, Abs)), Raw0 == Raw -> V = inc(V1, Abs, Raw)
    ;   findall(X, ( member(D, Raw), ( memberchk(D, [q, a, n, i, e, all, lib, builtin, cxx]) -> X = D ; D = fw(D0) -> ccl_abs_file(D0, X0), X = fw(X0) ; ccl_abs_file(D, X) ) ), Abs), nb_setval('$ccl_kb_dirs', c(Raw, Abs)), V = inc(V1, Abs, Raw) ).   % -F's and -iframework's, fw(DIR) (1.6.175)
%% ... AND THE MACROS THAT THE READ BEGINS WITH (1.6.161, a report of another program's author): the command line's -D and -U,
%% the target where it is not the host, -fno-rtti, -fno-exceptions and -O's `__OPTIMIZE__' (ccl_config_key/1), as a C++
%% summary is keyed (ccl_sum_file/2) -- a read kept with no -D was served through the library's door to a read under
%% `-DWITH_FNS', `[main]' where four functions stand, in one process and in the next. A read with none keeps the key as it was
ccl_kb_macros_key(Path, V1, V) :- ccl_cmdline_key(Path, CK0), ccl_cmdline_said(CK0, CK), ccl_target_key(TK), ccl_config_key(GK),
    ( CK == '', TK == '', GK == '' -> V = V1 ; atomic_list_concat([CK, TK, GK], A), V = mac(V1, A) ).
%% ... A LIBRARY HEADER'S KEY HOLDS THOSE NAMES OF THE COMMAND LINE THAT ITS TEXT ASKS (1.6.196): the names that the header, or a header
%% that its #include lines name at any depth, in any arm of its conditionals, holds as a word, and those that their definitions
%% name. `-DVERSION="1.2"' and `-DHAVE_CONFIG_H' are asked by no header of the C library, and its reads are those of a build with no
%% -D; `-D_GNU_SOURCE' is, by <features.h>, and `-Dmalloc=mine' by <stdlib.h>. A text that names a file by a macro
%% (`#include FT_FREETYPE_H') and a file of the program's own hold every name. A build with a -D had no store at all
%% (bin/cicilang), so each one read every header again: 97 s for <openssl/ssl.h>, at every build
ccl_cmdline_key(Path, K) :- ( ccl_lang(c), nb_current('$pp_cmdline', L), L \== [], ccl_cmdline_asked(Path, L, L1) -> ( L1 == [] -> K = '' ; msort(L1, L2), term_to_atom(L2, A), atom_concat('@', A, K) ) ; ccl_cmdline_key(K) ).
ccl_cmdline_asked(P, L, As) :- atom(P), ir_hdr_lib_path(P), atom_concat('$ccl_ca:', P, G),
    (   nb_current(G, ca(L0, As0)), L0 == L -> true
    ;   ( ccl_text_tree([P], L, [], [], Ns0) -> sort(Ns0, Ns), findall(N-D, ( member(N-D, L), memberchk(N, Ns) ), A0), pp_prog_bodies(A0, L, A0, As0) ; As0 = L ), nb_setval(G, ca(L, As0)) ), As = As0.
%% the names of L in the texts of a file and of those that it includes, each file once; no answer where a line names its file by a macro
ccl_text_tree([], _, _, Ns, Ns).
ccl_text_tree([P|Ps], L, Seen, Ns0, Ns) :- memberchk(P, Seen), !, ccl_text_tree(Ps, L, Seen, Ns0, Ns).
ccl_text_tree([P|Ps], L, Seen, Ns0, Ns) :- atom_concat('$ccl_tt:', P, G),
    (   nb_current(G, tt(L0, Qs0, Ms0)), L0 == L -> Qs = Qs0, Ms = Ms0
    ;   catch(read_file_to_codes(P, Cs), _, fail), atom_codes(T, Cs), findall(S, ccl_text_include(T, S), Ss0), sort(Ss0, Ss),
        ( memberchk(macro, Ss) -> Qs = macro ; findall(Q, ( member(S, Ss), once(catch(ccl_resolve_include(S, P, Q), _, fail)) ), Qs) ),
        findall(N, ( member(N-_, L), pp_texts_ask([T], N) ), Ms), nb_setval(G, tt(L, Qs, Ms)) ),
    Qs \== macro, append(Ms, Ns0, Ns1), append(Ps, Qs, Ps1), ccl_text_tree(Ps1, L, [P|Seen], Ns1, Ns).
%% a line's #include: `<...>', `"..."', #include_next's, or a macro's
ccl_text_include(T, S) :- sub_atom(T, B, 7, A, include), ccl_text_hash(T, B), B1 is B + 7, ( A > 300 -> K = 300 ; K = A ), sub_atom(T, B1, K, _, R0), ( once(sub_atom(R0, NL, 1, _, '\n')) -> sub_atom(R0, 0, NL, _, R1) ; R1 = R0 ), atom_codes(R1, Rs0),
    ( append("_next", Rs1, Rs0) -> Nx = yes ; Rs1 = Rs0, Nx = no ), pp_ws(Rs1, Rs),
    ( Rs = [0'<|R], append(N, [0'>|_], R) -> atom_codes(F, N), S1 = system(F) ; Rs = [0'"|R], append(N, [0'"|_], R) -> atom_codes(F, N), S1 = local(F) ; S1 = none ),
    ( S1 == none -> S = macro ; Nx == yes -> S = next(S1) ; S = S1 ).
ccl_text_hash(T, B) :- ccl_text_before(T, B, B1, '#'), ( B1 =:= 0 -> true ; ccl_text_before(T, B1, _, C), C == '\n' -> true ; \+ ccl_text_before(T, B1, _, _) ).   % a directive's: the `#' first on its line
ccl_text_before(T, B, B2, C) :- B > 0, B1 is B - 1, sub_atom(T, B1, 1, _, C0), ( ( C0 == ' ' ; C0 == '\t' ) -> ccl_text_before(T, B1, B2, C) ; B2 = B1, C = C0 ).
ccl_std(S) :- ( nb_current('$ccl_std', S0) -> S = S0 ; S = 17 ).   % a C++ read is not the C read; the time asked every time (0.4 ms): the gate touches a file mid-process and expects the miss
ccl_kb_forget :- ccl_kb_ready, findall(P, '$ccl_ast'(P, _, _), Ps), ccl_kb_forget_each(Ps), retractall('$ccl_ast'(_, _, _)).
ccl_kb_forget_each([]).
ccl_kb_forget_each([P|Ps]) :- ccl_kb_forget_items(P), ccl_kb_forget_each(Ps).

%% remember: What and a unit (or a partial one) -> meta + one clause per item
%% THIS LEVEL's ROWS ONLY (0.225), as a header's macros are kept (0.99): the read of a key's level replaces that level's
%% row and items, and the other levels' stay -- a C23 read of <stdio.h> took the place of its C17 read, and the next C17
%% build read it again (the reader gate's later process, 18 s over Apple's headers)
ccl_kb_remember(Path, What0, Unit) :-
    ccl_kb_ready,
    (   nb_current('$pp_cut', c(_, _, _, _)) -> true   % A READ THAT A MISSING HEADER CUT IS KEPT IN NO STORE (1.6.218): the next build of `#include <nosuch.h>' was served the unit before the directive, and ended with exit 0 and no word
    ;   ccl_kb_linemapped(Path) -> true   % A FILE THAT HOLDS #line IS KEPT IN NO STORE (1.6.161): its diagnostics' places are the mapping that its read made (ccl_presumed/4)
    ;   ccl_kb_key(Path, K), ccl_kb_room(ast, Path, K)
    ->  ccl_kb_what(What0, Unit, What, Items),
        K = key(_, V), ccl_kb_name(Path, Nm), retractall('$ccl_ast'(Nm, key(_, V), _)), ccl_kb_forget_level(Path, V),
        ccl_kb_items(Path, F), ( What0 == top -> nb_setval('$ccl_kb_top', yes), ( nb_current('$ccl_sorder', So0) -> reverse(So0, So) ; So = [] ), nb_setval('$ccl_kb_sents', So) ; nb_setval('$ccl_kb_top', no) ),
        ( ccl_own_header(Path) -> nb_setval('$ccl_kb_from', Path) ; nb_setval('$ccl_kb_from', none) ),
        (   catch(ccl_kb_store_items(Items, F, K, 0, N, [], Deps0), error(resource_error(clause_length), _), fail)
        ->  ( What0 == top -> ccl_kb_macro_deps(Items, Deps0, Deps) ; Deps = Deps0 ),
            assertz('$ccl_ast'(Nm, K, meta(What, N, Deps)))
        ;   % an item over the store's clause budget (cocolog 1.2: an error, no
            % longer a silent loss): this file is read again next time, not cached
            ccl_kb_forget_level(Path, V)
        )
    ;   true ).
%% EIGHT SETS OF MACROS A FILE (1.6.214): a read under -D, -U or another option of its macros (ccl_kb_macros_key/3) has rows of its
%% own beside the file's other reads, 3.5 MB a set over seven of the C library's headers, and a project that gives each of its files a
%% -D of its own would write a set at every build, half as slow again as a build with no store. A file that has eight others keeps
%% no more, but for one build in eight, by the clock, whose set takes the place of the oldest: the sets of a project's flags of last
%% month go so, in a few builds
ccl_kb_room(_, _, key(_, V)) :- \+ ccl_kb_macset(V), !.
ccl_kb_room(W, Path, key(_, V)) :- ccl_kb_name(Path, Nm), findall(V2, ( ccl_kb_kept(W, Nm, V2), V2 \== V, ccl_kb_macset(V2) ), Vs), length(Vs, N),
    ( N < 8 -> true ; get_time(T), 0 =:= truncate(T) mod 8, Vs = [Old|_], ccl_kb_drop_set(W, Path, Nm, Old) ).
ccl_kb_macset(at(_, V)) :- !, ccl_kb_macset(V).
ccl_kb_macset(mac(_, _)).
ccl_kb_kept(ast, Nm, V) :- '$ccl_ast'(Nm, key(_, V), _).
ccl_kb_kept(macros, Nm, V) :- '$ccl_hmeta'(Nm, key(_, V), _).
ccl_kb_drop_set(ast, Path, Nm, V) :- retractall('$ccl_ast'(Nm, key(_, V), _)), ccl_kb_forget_level(Path, V).
ccl_kb_drop_set(macros, Path, Nm, V) :- retractall('$ccl_hmeta'(Nm, key(_, V), _)), ccl_kb_hm(Path, F), T =.. [F, _, key(_, V), _], retractall(T).
ccl_kb_linemapped(Path) :- nb_current('$pp_linesegs', [_|_]), nb_getval('$pp_linesegs', Ss), catch(absolute_file_name(Path, A), _, fail),
    member(F0-_, Ss), catch(absolute_file_name(F0, A0), _, fail), A0 == A, !.
ccl_kb_forget_level(Path, V) :- ccl_kb_items_goal(Path, key(_, V), _, _, T), retractall(T).
%% THE DOORS' ERROR TERMS ARE AT #line'S PLACE (1.6.162), as clang's diagnostics are and the command's words have been since
%% 1.6.161: cicilang_ast/2 and /3 answer `syntax_error(cicilang_ast(F, line(L), near(N)))', its lexical forms and each
%% `here(F, L)' and `here(F, L, In)' with the file and line that ccl_presumed/4 gives -- `orig.c', 40 where they said `ln.c',
%% 3 under `#line 40 "orig.c"' --, and cicilang_ir/2 answers `where(Fn, line(L))' with the presumed line, or
%% `where(Fn, here(F, L))' where #line names another file. A where's file is the header that the lowering names, else the
%% file of the one unit that the door was given, by the print that its read noted (the global `'$ccl_lm_units'', ccl_lm_note/2); given
%% several units, a where of a unit's own function keeps the file's line. The command reads the raw terms
%% (ccl_read_whole/2, ccl_ir_units/2), and its words are mapped once, by dr_place/2. The doors' tree carries the presumed lines too (below)
ccl_read_whole(File, AST) :- ccl_read_file(File, AST, Rest),
    ( Rest == [] -> true ; Rest = [tok(_, _, L)|_], ccl_farthest(Far), throw(error(syntax_error(cicilang_ast(File, line(L), near(Far))), cicilang_ast(File, AST))) ).
ccl_presumed_throw(E0) :- ccl_plain_lines(E0, E), ccl_presumed_error(E, E1), throw(E1).
ccl_presumed_error(error(F0, C0), error(F, C)) :- !, ccl_presumed_part(F0, F), ccl_presumed_part(C0, C).
ccl_presumed_error(E, E).
ccl_presumed_part(here(F, L), here(PF, PL)) :- !, ccl_presumed_or(F, L, PF, PL).
ccl_presumed_part(cicilang_ast(F, A0), cicilang_ast(F, A)) :- nonvar(A0), A0 = unit(_), !, ccl_presumed_tree(F, A0, A).   % the tree read before the stop, at #line's lines
ccl_presumed_part(here(F, L, In), here(PF, PL, In)) :- !, ccl_presumed_or(F, L, PF, PL).
ccl_presumed_part(syntax_error(cicilang_ast(F, line(L), near(N))), syntax_error(cicilang_ast(PF, line(PL), near(PN)))) :- !,
    ccl_presumed_or(F, L, PF, PL), ccl_presumed_or(F, N, _, PN).
ccl_presumed_part(syntax_error(cicilang_ast(F, K, line(L))), syntax_error(cicilang_ast(PF, K, line(PL)))) :- !, ccl_presumed_or(F, L, PF, PL).
ccl_presumed_part(T0, T) :- compound(T0), T0 =.. [N|As0], append(Bs, [H0], As0), nonvar(H0), ( H0 = here(_, _) ; H0 = here(_, _, _) ), !,
    ccl_presumed_part(H0, H), append(Bs, [H], As), T =.. [N|As].   % refusal(M, here(F, L)), macro_error(M, here(F, L)) and their kin
ccl_presumed_part(T, T).
ccl_presumed_or(F, L, PF, PL) :- ( ccl_presumed(F, L, PF0, PL0) -> PF = PF0, PL = PL0 ; PF = F, PL = L ).
ccl_ir_presumed_throw(Units, error(E, where(Fn, line(L)))) :- ccl_ir_where_file(Units, where(Fn, line(L)), P), ccl_presumed(P, L, PF, PL), !,
    ( catch(absolute_file_name(PF, A), _, fail), catch(absolute_file_name(P, A), _, fail) -> W = where(Fn, line(PL)) ; W = where(Fn, here(PF, PL)) ), throw(error(E, W)).
ccl_ir_presumed_throw(_, E) :- ccl_presumed_throw(E).
ccl_ir_where_file(_, W, P) :- ccl_where_hfile(W, P), !.
ccl_ir_where_file([U], _, P) :- ccl_global('$ccl_lm_units', L, []), L \== [], !, ccl_unit_print(U, K), member(K0-P, L), K0 == K, !.
%% a where's header: the one whose declaration the lowering named ('$ir_fail_file', ir_unknown_types/1), else the header that
%% defines the function ('$ir_hfile'/2); the command's words read it too (dr_where_file/3)
ccl_where_hfile(_, P) :- nb_current('$ir_fail_file', P), atom(P), P \== none, !.
ccl_where_hfile(where(Fn, _), P) :- atom(Fn), catch('$ir_hfile'(Fn, P), _, fail), atom(P), !.
%% a top read of a file that #line maps notes its unit's print: its count of items and the heads of its first and last eight;
%% two files of one text give one print, and the newer read's file is the one found
ccl_lm_note(File, AST) :- nb_current('$ccl_reading', []), ccl_kb_linemapped(File), catch(absolute_file_name(File, A), _, fail), ccl_unit_print(AST, K), !,
    ccl_global('$ccl_lm_units', L0, []), findall(K0-A0, ( member(K0-A0, L0), A0 \== A ), L1), nb_setval('$ccl_lm_units', [K-A|L1]).   % the newest first: two files of one text have one print, and the door lowers the last read
ccl_lm_note(_, _).
ccl_unit_print(unit(Is), p(N, Hs)) :- is_list(Is), length(Is, N),
    findall(F/Ar-X, ( nth1(K, Is, I), ( K =< 8 ; K > N - 8 ), functor(I, F, Ar), ( Ar > 0, arg(1, I, X), atomic(X) -> true ; X = none ) ), Hs).
%% THE TREE'S LINES ARE #line'S (1.6.162, THE OWNER'S DECISION of 2026-12-17; clang's tree dump shows the presumed places):
%% the doors answer a tree whose items and statements carry the line that ccl_presumed/4 gives -- `bad' at 40 under `#line 40
%% "orig.c"', a header's items by the header's own mappings, as clang's dump has them --, and the passes read the file's
%% own lines, by which they order declarations and read the file's text: cicilang_ir/2 lowers the read's own tree, which the
%% door kept by the answered tree's print (ccl_door_raw/2); a tree that the caller changed is lowered as given. A line is
%% the first argument of a form of ccl_line_form/2 -- each form that the reader writes with its line first, found over the
%% fixtures' trees --; a value's integer, int(1) or chr(65), is none. cicilang_ast/3's tokens left unread carry them too
%% THE PRINTS AND THE KEPT TREES ARE GLOBALS, THE PROCESS'S OWN (1.6.166; `'$ccl_lm_units'', `'$ccl_lm_raws'' and a tree
%% under `'$ccl_lm_raw:<file>''): 1.6.162 wrote them as clauses, and a `:- dynamic' of this file persists under the store
%% (above), where a clause has cocolog's budget of 65,338 characters -- a file under #line whose tree is longer was
%% `resource_error(clause_length)' through the doors over the store, a file of 4,000 functions here and the Mac's `cforms'
%% and `srcbuiltins', whose trees hold Apple's headers' functions --, and a tree that one process kept was the next one's
ccl_door_ast(File, AST) :- catch(ccl_read_whole(File, AST0), E, ccl_presumed_throw(E)), ccl_door_tree(File, AST0, AST).
ccl_door_ast(File, AST, Rest) :- catch(ccl_read_file(File, AST0, Rest0), E, ccl_presumed_throw(E)), ccl_door_tree(File, AST0, AST),
    ( ccl_lines_mapped(File) -> findall(tok(K, V, PL), ( member(tok(K, V, L), Rest0), ccl_presumed_or(File, L, _, PL) ), Rest) ; Rest = Rest0 ).
ccl_door_ir(Units0, IR) :- ccl_door_raws(Units0, Units), catch(ccl_ir_units(Units, IR), E, ccl_ir_presumed_throw(Units, E)).
ccl_door_tree(File, AST0, AST) :- ccl_presumed_tree(File, AST0, AST1), ccl_plain_lines(AST1, AST), AST \== AST0, catch(absolute_file_name(File, A), _, fail), ccl_unit_print(AST, K), !,
    atom_concat('$ccl_lm_raw:', A, G), nb_setval(G, K-AST0), ccl_global('$ccl_lm_raws', L0, []), ccl_delete_one(L0, A, L1), nb_setval('$ccl_lm_raws', [A|L1]).   % the newest first
ccl_door_tree(_, AST0, AST) :- ccl_plain_lines(AST0, AST).
ccl_door_raws(Us, Us) :- ccl_global('$ccl_lm_raws', [], []), !.
ccl_door_raws([], []).
ccl_door_raws([U|Us], [R|Rs]) :- ( ccl_unit_print(U, K), ccl_door_raw(K, R0) -> R = R0 ; R = U ), ccl_door_raws(Us, Rs).
ccl_door_raw(K, R) :- ccl_global('$ccl_lm_raws', L, []), member(A, L), atom_concat('$ccl_lm_raw:', A, G), nb_current(G, K0-_), K0 == K, !, nb_getval(G, _-R).
ccl_presumed_tree(File, unit(Is0), unit(Is)) :- ccl_lines_mapped(File), !, ccl_presumed_walk(File, Is0, Is).
ccl_presumed_tree(_, AST, AST).
%% a read whose run took a #line, the file's or a header's ('$pp_linesegs', each entry with its read's top file)
ccl_lines_mapped(File) :- nb_current('$pp_linesegs', Ss), Ss \== [], catch(absolute_file_name(File, A), _, fail), memberchk(_-seg(_, _, _, A), Ss), !.
ccl_presumed_walk(_, T, T) :- \+ compound(T), !.
ccl_presumed_walk(F, [X0|Xs0], [X|Xs]) :- !, ccl_presumed_walk(F, X0, X), ccl_presumed_walk(F, Xs0, Xs).
ccl_presumed_walk(F, include(L0, S, file(P, H, U0)), include(L, S, file(P, H, U))) :- !, ccl_presumed_or(F, L0, _, L),
    ( atom(P), ccl_kb_linemapped(P) -> ccl_presumed_walk(P, U0, U) ; U = U0 ).   % a header's items by its own mappings, one with none whole
ccl_presumed_walk(F, T0, T) :- T0 =.. [N, L0|As0], integer(L0), functor(T0, N, Ar), ccl_line_form(N, Ar), !, ccl_presumed_or(F, L0, _, L),
    ccl_presumed_walk(F, As0, As), T =.. [N, L|As].
ccl_presumed_walk(F, T0, T) :- T0 =.. [N|As0], ccl_presumed_walk(F, As0, As), T =.. [N|As].
ccl_line_form(N, Ar) :- memberchk(N/Ar, [include/3, directive/2, static_assert/3, function/7, declaration/4, typedef/2, declare/2, expansion/3,
    if/4, while/3, do/3, for/5, return/1, return/2, break/1, continue/1, goto/2, switch/3, case/3, default/2, label/3, expr/2, defer/3,
    cocolog/2, gnu_asm/2, gnu_asm_file/2, igoto/2, label_addr/2, list_lit/3, tagdef/2, deprecated/2, unavailable/3,
    assume/2, at/2, bindings/4, co_return/2, concept/3, ctor/5, ctor_def/6, deduction_guide/4, dtor/3, dtor_def/4, explicit_instantiation/2,
    extern_c/2, extern_template/2, for_each/4, friend/2, if_consteval/4, if_constexpr/4, method/7, namespace/3, template/3, try/3, using/2]).
%% A READ WHOSE BUILD SAID A WARNING IS NOT KEPT (1.6.122; the driver's dr_ir_warnings/1), as a read whose run said a #warning is
%% none (1.6.102) and an IR whose lowering said a warning (1.6.104): a warning's words read the file's macros -- C's `_Bool' is
%% `bool' where the macro bool is _Bool, a value that a macro writes has clang's note `expanded from macro', stdbool's `true'
%% for a one-bit field says nothing -- and a read that the store serves runs no preprocessor, so that the second build of a file
%% said `'_Bool'' and no note. The file is read at every build, its headers served from the store
ccl_kb_unkeep(Path) :- ( ccl_kb_ready, ccl_kb_key(Path, key(_, V)), ccl_kb_name(Path, N), catch('$ccl_ast'(N, key(_, V), _), _, fail) -> retractall('$ccl_ast'(N, key(_, V), _)), ccl_kb_forget_level(Path, V) ; true ).
ccl_kb_what(top, unit(Is), top, Is) :- !.
ccl_kb_what(included(How), unit(Is), included(How), Is) :- !.
ccl_kb_what(included(How), partial(unit(Is), line(L), near(F)), included_partial(How, L, F), Is).
ccl_kb_store_items([], _, _, N, N, Deps, Deps).
%% THE PROGRAM'S OWN HEADER IN THE FILE'S TEXT IS THE FILE'S ROWS (1.6.196): the unit of its inclusion is the file's own (ccl_stream_item/5),
%% so its items stand among the file's between the rows own(L, S, P, How) and own_end, each header's file and the look that found it a
%% dep; a library header that it includes is a reference under its configuration there, by the inclusion's entry ('$ccl_sorder', the
%% entries of the read in the order of their items)
ccl_kb_store_items([include(L, S, file(P, How, unit(Js)))|Is], F, K, N0, N, D0, Deps) :- nb_current('$ccl_kb_top', yes), ccl_text_header(P), !,
    ccl_kb_flatten(include(L, S, file(P, How, none)), _, D0, D1), T0 =.. [F, K, N0, own(L, S, P, How)], assertz(T0), N1 is N0 + 1,
    nb_getval('$ccl_kb_sents', [E|Es]), nb_setval('$ccl_kb_sents', Es), ( nb_current('$ccl_sent', E0) -> true ; E0 = 0 ), nb_getval('$ccl_kb_from', From), nb_setval('$ccl_sent', E), nb_setval('$ccl_kb_from', P),
    ccl_kb_store_items(Js, F, K, N1, N2, D1, D2), nb_setval('$ccl_sent', E0), nb_setval('$ccl_kb_from', From),
    T2 =.. [F, K, N2, own_end], assertz(T2), N3 is N2 + 1, ccl_kb_store_items(Is, F, K, N3, N, D2, Deps).
ccl_kb_store_items([I|Is], F, K, N0, N, D0, Deps) :-
    ccl_kb_flatten(I, I0, D0, D1), ccl_float_freeze(I0, I1),   % a float kept exactly (0.132; ccl_float_freeze/2)
    T =.. [F, K, N0, I1], assertz(T),
    N1 is N0 + 1,
    ccl_kb_store_items(Is, F, K, N1, N, D1, Deps).
ccl_kb_flatten(include(L, S, file(P, How, U)), I1, D0, D) :- nb_current('$ccl_kb_from', From), From \== none, !, nb_setval('$ccl_kb_from', none),   % the look that found it (1.6.193, ccl_find_now/3)
    ccl_kb_flatten(include(L, S, file(P, How, U)), I1, D0, D1), nb_setval('$ccl_kb_from', From),
    ( ccl_find_now(S, From, P0), P0 == P -> D = [find(S, From)-P|D1] ; D = D1 ).
ccl_kb_flatten(include(L, S, file(P, How, _)), include(L, S, ref(P, How, Cfg)), D0, D) :- nb_current('$ccl_kb_top', yes), ccl_inc_cfg_at(L, Cfg),
    ( nb_current('$pp_ftm', C0) -> true ; C0 = [] ), Cfg \== C0, !,   % AN INCLUDE OF THE USER'S FILE UNDER A CONFIGURATION OF ITS OWN (0.239): kept, its key made under it
    ( pp_with_cfg(Cfg, ccl_kb_key(P, PK)) -> D = [cfg(P, Cfg)-PK|D0] ; D = D0 ).
ccl_kb_flatten(include(L, S, file(P, How, _)), include(L, S, ref(P, How)), D0, D) :- !,
    ( ccl_kb_key(P, PK) -> D = [P-PK|D0] ; D = D0 ).
ccl_kb_flatten(include(L, S, macros(P, Preds)), include(L, S, macros(P, Preds)), D0, D) :- !,
    ( ccl_kb_key(P, PK) -> D1 = [P-PK|D0] ; D1 = D0 ),
    ccl_macro_loads(P, Fs), ccl_kb_file_deps(Fs, D1, D).   % ... and the files that it loads by a directive (0.282)
ccl_kb_flatten('$spliced_files'(Ps), '$spliced_files'(Ps, Fs), D0, D) :- !, ( nb_current('$ccl_lfiles', Fs0) -> true ; Fs0 = [] ), findall(P-I, ( member(P, Ps), atom(P), memberchk(lf(P, I, _, _), Fs0) ), Fs), ccl_kb_file_deps(Ps, D0, D).   % the files whose text the run put in place (0.310)
ccl_kb_flatten(I, I, D, D).
ccl_kb_file_deps([], D, D).
ccl_kb_file_deps([find(S, From, R)|Fs], D0, D) :- !, ccl_kb_file_deps(Fs, [find(S, From)-R|D0], D).
ccl_kb_file_deps([F|Fs], D0, D) :- ( ccl_kb_key(F, K) -> D1 = [F-K|D0] ; D1 = D0 ), ccl_kb_file_deps(Fs, D1, D).
%% THE USER'S FILE NAMES EACH MACRO FILE THAT ITS INCLUDES REACH (0.282), at any depth, and what each loads: a macro's
%% call in it stands as its expansion, whichever header brought the macro file -- its own includes named that header
%% alone, whose time a change of the macro file leaves as it was. The files are the include nodes' of the units read
%% into it (ccl_unit_macro_files/2), so a file with no such include keeps the deps that it had
ccl_kb_macro_deps(Items, D0, D) :-
    ccl_items_macro_files(Items, Ps0), sort(Ps0, Ps),
    (   Ps == [] -> D = D0
    ;   findall(F, ( member(P, Ps), ( F = P ; ccl_macro_loads(P, Fs), member(F, Fs) ) ), Fs0), sort(Fs0, Files),
        ccl_kb_file_deps(Files, [], D1), append(D0, D1, D2), sort(D2, D) ).
ccl_items_macro_files([], []).
ccl_items_macro_files([include(_, _, macros(P, _))|Is], [P|Ps]) :- !, ccl_items_macro_files(Is, Ps).
ccl_items_macro_files([include(_, _, file(_, _, U))|Is], Ps) :- !,
    ccl_unit_macro_files(U, P1), ccl_items_macro_files(Is, P2), append(P1, P2, Ps).
ccl_items_macro_files([_|Is], Ps) :- ccl_items_macro_files(Is, Ps).
ccl_unit_macro_files(unit(Is), Ps) :- !, ccl_items_macro_files(Is, Ps).
ccl_unit_macro_files(partial(U, _, _), Ps) :- !, ccl_unit_macro_files(U, Ps).
ccl_unit_macro_files(_, []).

%% cached: the meta with the same key, every dep at its remembered key, every
%% item present -> the unit, its includes re-linked through ccl_include_read/2
ccl_kb_cached(Path, What, Unit) :-
    ccl_kb_ready, ccl_kb_key(Path, K), ccl_kb_name(Path, Nm),
    '$ccl_ast'(Nm, K, meta(What0, N, Deps)), !,
    ccl_kb_deps_fresh(Deps),
    ccl_kb_items_goal(Path, K, I, It, T), findall(I-It, T, Pairs),
    length(Pairs, N),
    sort(Pairs, Sorted), ccl_kb_values(Sorted, Items0),
    ccl_kb_link(Items0, Items, _),
    ccl_kb_unit(What0, What, Items, Unit).
ccl_kb_deps_fresh([]).
ccl_kb_deps_fresh([cfg(P, Cfg)-PK|Ds]) :- !, pp_with_cfg(Cfg, ccl_kb_key(P, PK)), ccl_kb_deps_fresh(Ds).   % under its include's configuration (0.239)
ccl_kb_deps_fresh([find(S, From)-R|Ds]) :- !, ccl_find_now(S, From, R1), R1 == R, ccl_kb_deps_fresh(Ds).   % (1.6.193)
ccl_kb_deps_fresh([P-PK|Ds]) :- ccl_kb_key(P, PK), ccl_kb_deps_fresh(Ds).
ccl_kb_values([], []).
ccl_kb_values([_-V0|T], [V|Vs]) :- ccl_float_thaw(V0, V), ccl_kb_values(T, Vs).
ccl_kb_link([], [], []).
ccl_kb_link([own_end|T], [], T) :- !.
ccl_kb_link([own(L, S, P, How)|T], [include(L, S, file(P, How, unit(Js)))|Ls], R) :- !, ccl_kb_link(T, Js, T1), ccl_kb_link(T1, Ls, R).   % the program's own header in the file's text (1.6.196)
ccl_kb_link([include(L, S, ref(P, _))|T], [include(L, S, R)|Ls], R1) :- !, ccl_include_read(P, R), ccl_kb_link(T, Ls, R1).
ccl_kb_link([include(L, S, ref(P, _, Cfg))|T], [include(L, S, R)|Ls], R1) :- !, pp_with_cfg(Cfg, ccl_include_read(P, R)), ccl_note_path_cfg(R, Cfg), ccl_kb_link(T, Ls, R1).   % under its own configuration (0.239)
ccl_kb_link(['$spliced_files'(Ps, Fs)|T], ['$spliced_files'(Ps)|Ls], R1) :- !, ccl_kb_line_files(Fs), ccl_kb_link(T, Ls, R1).   % ... whose numbers the unit's lines carry (1.6.196): a miss where the process gave them to other files
ccl_kb_link([I|T], [I|Ls], R1) :- ccl_kb_link(T, Ls, R1).
ccl_kb_line_files([]).
ccl_kb_line_files([P-I|Fs]) :- ( nb_current('$ccl_lfiles', Ls) -> true ; Ls = [] ), ( memberchk(lf(P, I0, _, _), Ls) -> I0 =:= I ; \+ memberchk(lf(_, I, _, _), Ls), nb_setval('$ccl_lfiles', [lf(P, I, 0, 0)|Ls]) ), ccl_kb_line_files(Fs).
ccl_kb_unit(top, top, Is, unit(Is)).
ccl_kb_unit(included(How), included(How), Is, unit(Is)).
ccl_kb_unit(included_partial(How, L, F), included(How), Is, partial(unit(Is), line(L), near(F))).

%% the file being read is a global, for the directory a quoted include starts
%% from; a nested read saves and restores it with the outer grammar's other
%% globals (its typedef environment, its farthest line)
ccl_with_file(File, Goal) :-
    ccl_save_globals(Saved), nb_getval('$ccl_reading', Rd0), ( nb_current('$ccl_sent', S0) -> true ; S0 = 0 ), nb_setval('$ccl_sent', 0),
    nb_setval('$ccl_file', File), nb_setval('$ccl_lambda_seq', 0),   % the file's lambdas counted from its own start (0.236, ccl_lambda_at/2)
    ( catch(Goal, E, (ccl_restore_globals(Saved), nb_setval('$ccl_reading', Rd0), nb_setval('$ccl_sent', S0), throw(E)))   % ... the headers that its text held open too (1.6.196, ccl_stream_unit/5)
    -> ccl_restore_globals(Saved), nb_setval('$ccl_sent', S0)
    ;  ccl_restore_globals(Saved), nb_setval('$ccl_sent', S0), fail ).
ccl_save_globals(g(F, E, Far, M, Sc, Gs, Td, Tg, En, Ex, Cn, LS)) :-
    ccl_global('$ccl_file', F, none), ccl_env_names(E), ccl_global('$ccl_far', Far, 0), ccl_global('$ccl_macros', M, []),
    ccl_global('$ccl_scope', Sc, []), ccl_tab_save('$ccl_gscope', Gs), ccl_tab_save('$ccl_typedefs', Td), ccl_tab_save('$ccl_tags', Tg),
    ccl_tab_save('$ccl_enums', En), ccl_global('$ccl_expansions', Ex, []), nb_getval('$ccl_consts', Cn),   % the program's named constants too (0.195)
    ccl_global('$ccl_lambda_seq', LS, 0).   % and the count of the lambdas read (0.236)
ccl_restore_globals(g(F, E, Far, M, Sc, Gs, Td, Tg, En, Ex, Cn, LS)) :-
    nb_setval('$ccl_file', F), ccl_env_put(E), nb_setval('$ccl_far', Far), nb_setval('$ccl_macros', M),
    nb_setval('$ccl_scope', Sc), ccl_tab_restore('$ccl_gscope', Gs), ccl_tab_restore('$ccl_typedefs', Td), ccl_tab_restore('$ccl_tags', Tg), ccl_tab_restore('$ccl_enums', En),
    ccl_tables_changed, nb_setval('$ccl_expansions', Ex), nb_setval('$ccl_consts', Cn), nb_setval('$ccl_lambda_seq', LS).
%% every global is set once per process (ccl_ensure_globals/0), so reads are
%% bare nb_getval/2: a catch/3 costs in proportion to the terms bound inside
%% it, 37 ms with the symbol table -- a finding, in RULES.md
ccl_global(K, V, _) :- ccl_ensure_globals, nb_getval(K, V).
ccl_ensure_globals :-
    ( nb_current('$ccl_inited', yes) -> true
    ; nb_setval('$ccl_file', none), ccl_env_put([]), nb_setval('$ccl_far', 0), nb_setval('$ccl_macros', []),
      nb_setval('$ccl_scope', []), ccl_tabs_reset, ccl_tables_changed,
      nb_setval('$ccl_expansions', []), nb_setval('$ccl_incpath', none), nb_setval('$ccl_kb_ready', no), nb_setval('$ccl_reading', []),
      nb_setval('$ccl_macro_files', []), nb_setval('$ccl_macro_loads', []), nb_setval('$ccl_std_macros', none), nb_setval('$ccl_gensym', 0), nb_setval('$ccl_unit_paths', []), nb_setval('$ccl_unit_lazy', []), nb_setval('$ccl_read_wrote', []), nb_setval('$ccl_lambda_seq', 0),
      nb_setval('$ccl_lm_units', []), nb_setval('$ccl_lm_raws', []),   % the prints and the kept trees of the files that #line maps (ccl_lm_note/2, ccl_door_tree/3, 1.6.166)
      nb_setval('$ccl_lang', c), nb_setval('$ccl_lang_forced', none), ccl_fn_templates_put([]), nb_setval('$ccl_class', []), nb_setval('$ccl_inc_kind', local), nb_setval('$ccl_hash', line), nb_setval('$ccl_lib_unit', no),
      nb_setval('$ccl_targ', 0), nb_setval('$ccl_tmpl_depth', 0), nb_setval('$ccl_tt_pending', []), nb_setval('$ccl_tt_frames', []), nb_setval('$ccl_vparams', []), nb_setval('$ccl_vhead', []),
      nb_setval('$ccl_tts', []), nb_setval('$ccl_tt_made', []), nb_setval('$ccl_tcs', []), nb_setval('$ccl_drops_due', []), nb_setval('$ccl_promoted', []), nb_setval('$ccl_ns_held', []), nb_setval('$ccl_ns_types', []), nb_setval('$ccl_tc_alias', []), nb_setval('$ccl_tc_ps', []), nb_setval('$ccl_tc_expl', []), nb_setval('$ccl_tc_ns', []), nb_setval('$ccl_hoist_top', []), nb_setval('$ccl_tc_made', []), nb_setval('$ccl_instances', []), nb_setval('$ccl_inst_making', []), nb_setval('$ccl_inst_count', 0), nb_setval('$ccl_placed', 0), nb_setval('$ccl_hoist', []),
      ( nb_current('$ccl_std', _) -> true ; nb_setval('$ccl_std', 17) ),
      ccl_seed_template_names(Seed), ccl_templates_put(Seed),
      ( catch(ccl_lex_native('', 1, line, c, _, _), _, fail) -> nb_setval('$ccl_lexer', native) ; nb_setval('$ccl_lexer', dcg) ),
      ccl_nm_open('$ccl_sumload:'),
      nb_setval('$ccl_inited', yes) ).
%% the templates a read starts from: common standard library names and the compiler's template-shaped builtins (a library
%% header's read starts from these alone, ccl_seed_read/2)
ccl_seed_template_names([vector, map, set, unordered_map, unordered_set, list, deque, array, pair, tuple, optional, variant,
                         unique_ptr, shared_ptr, weak_ptr, function, basic_string, initializer_list, allocator, less, greater, hash,
                         numeric_limits, is_same, enable_if, remove_reference, decay, queue, stack, priority_queue, span,
                         '__builtin_common_type', '__type_pack_element', '__make_integer_seq', '__integer_pack']).

%% ---- the directive's text -----------------------------------------------------
ccl_include_spec(Text, Spec) :- atom_codes(Text, Cs), phrase(ccl_inc_spec(Spec), Cs).
ccl_inc_spec(next(Spec)) --> [35], ccl_sp, "include_next", ccl_sp, ccl_inc_name(Spec), ccl_rest_any.   % the path after the including file's directory
ccl_inc_spec(Spec) --> [35], ccl_sp, "include", ccl_sp, ccl_inc_name(Spec), ccl_rest_any.
ccl_inc_name(system(N)) --> "<", ccl_upto(0'>, Cs), { atom_codes(N, Cs) }.
ccl_inc_name(local(N)) --> [34], ccl_upto(34, Cs), { atom_codes(N, Cs) }.
ccl_sp --> [C], { C =:= 32 ; C =:= 9 }, !, ccl_sp.
ccl_sp --> [].
ccl_upto(End, []) --> [End], !.
ccl_upto(End, [C|Cs]) --> [C], ccl_upto(End, Cs).
ccl_rest_any --> [_], !, ccl_rest_any.
ccl_rest_any --> [].

%% ---- one include --------------------------------------------------------------
ccl_include(Spec, R) :-
    ccl_global('$ccl_file', From, none),
    (   ccl_resolve_include(Spec, From, Path)
    ->  ( sub_atom(Path, _, 3, 0, '.pl') -> ccl_load_macros(Path, Preds), R = macros(Path, Preds) ; ccl_inc_kind(Spec, Kind), nb_setval('$ccl_inc_kind', Kind), ( ccl_own_header(Path) -> ccl_include_own(Path, R) ; ccl_include_read(Path, R) ) )
    ;   R = missing ).
%% AN OWN HEADER THAT ITS READ ALONE DID NOT READ WHOLE IS READ AGAIN IN ITS INCLUDER'S SCOPE (1.6.190; C17 6.10.2/3, the
%% directive is replaced by the header's text): in C, the read at the #include of the includer's parse, its typedefs, tags,
%% objects and functions in force (ccl_inst_context/1, '$ccl_inscope'), as a read that met an instance is (0.293); no cache keeps
%% it, and it is taken where it is made. SWI-Prolog's pl-global.h, pl-debug.h, pl-error.h and 18 more of the headers that
%% pl-incl.h includes name its types -- `word', `Word', `LocalFrame' -- and include no header of them: each read alone stopped, and
%% the read of its tokens with its headers' text in place held <sys/types.h>'s `typedef struct { int __val[2]; } __fsid_t;' as
%% the program's text, `typedef redefinition with different types ('struct __fsid_t' vs 'struct __fsid_t')' at pl-global.h's
%% name. AND ONE WHOSE READ ALONE THE READER REFUSED: `sizeof(word[2])' of a header under its includer's `typedef long word;' was
%% `use of undeclared identifier 'word'' at the header's line, where clang reads the header with no word; and one that it could not
%% read, `enum { E8 = _Alignof(word *) };', `the header could not be read: nothing that it declares is known'. A read in place that
%% stops is taken too, its stop clang's -- `_Generic(1, word: 1, default: 0)' stopped the read alone at its line, where clang says
%% the header's later `return 1 + ;' --, and one that the reader refuses or could not make leaves the read alone, its words or its
%% refusal
ccl_include_own(Path, R) :- catch(ccl_include_read(Path, R0), E, true),
    (   var(E) -> ccl_include_in_place(Path, R0, R)
    ;   E = error(refusal(_, _), _), ccl_include_in_place(Path, failed, R1), R1 \== failed -> R = R1
    ;   throw(E) ).
ccl_include_in_place(Path, R0, R) :- \+ ccl_lang(cpp), ( R0 = file(Path, _, partial(_, _, _)) ; R0 = file(Path, unreadable, _) ; R0 == failed ; R0 = file(Path, _, unit(_)), ccl_names_includer_typedef(Path) ),
    \+ ccl_reading(Path), \+ nb_current('$ccl_in_place', Path), \+ ccl_inst_context(Path),   % ... and no read in its scope already (0.293): a second made no struct of the instance that the first made, `unknown type name 'vector_int''
    ( nb_current('$ccl_in_place', P0) -> true ; P0 = none ), nb_setval('$ccl_in_place', Path),
    ( ccl_read_try(ccl_include_read(Path, R1)) -> true ; R1 = none ), nb_setval('$ccl_in_place', P0),
    ( R1 = file(Path, _, unit(_)) ; R1 = file(Path, _, partial(_, _, _)) ), !, R = R1, ccl_global('$ccl_placed', C0, 0), C is C0 + 1, nb_setval('$ccl_placed', C).
ccl_include_in_place(_, R, R).
%% A READ THAT TOOK AN OWN HEADER IN ITS INCLUDER'S PLACE IS THE UNIT'S, as one that met an instance is (ccl_inst_since/1): no
%% cache keeps it, the program's file's (ccl_read_file_/3) or a header's (ccl_include_read/2). The store links each include of a
%% read that it serves with the read alone (ccl_kb_link/2), under none of the includer's macros or typedefs: a build after the
%% -fsyntax-only run of the same file was served the unit that the run kept, and said what the read alone says, `not lowered yet:
%% sizeof(index(id(word),int(2)))', `the header ./tq8.h could not be read' -- the driver gate's first run of 1.6.190
ccl_placed_mark(C) :- ccl_global('$ccl_placed', C, 0).
ccl_placed_since(C0) :- ccl_global('$ccl_placed', C, 0), C > C0.
%% A READ THAT IS THROWN AWAY TAKES ITS NOTES WITH IT (1.6.190): a read's notes of what it folds ('$ccl_gnu_folds', ccl_gnu_note/1)
%% are its unit's item where it ends (ccl_unit/3), and the error's where it throws, which the driver says after a refusal (1.6.187,
%% dr_read_folds/3); a read that throws and that the reader then throws away left them to its includer, which said them as its
%% own: `typedef long word;' and `#define W2 2' before `#include "n6a.h"', n6a.h's `#include "n6b.h"', and n6b.h's `enum { E8 =
%% _Alignof(word *) };' -- n6a.h read alone, n6b.h's text in it where no `word' is, said `./n6a.h:1: warning: '_Alignof' applied
%% to an expression is a GNU extension' where clang reads the program with no word
ccl_read_try(G) :- ( nb_current('$ccl_gnu_folds', G0) -> true ; G0 = [] ), ( catch(G, _, fail) -> true ; nb_setval('$ccl_gnu_folds', G0), fail ).
%% ... AND ONE THAT NAMES A TYPEDEF OF ITS INCLUDER'S, which its read alone did not know: read whole, `sizeof(word[2])' was the
%% index of an object `word', and the walk of the unit's unused statics (1.6.188) said `use of undeclared identifier 'word''. A word
%% of the header's lines (pp_own_header_info/4) that is a typedef in force at the #include ('$ccl_envs'): a seed's or one that the
%% header declares itself is read in place too, which costs a read and changes no word. A WORD OF AN OWN HEADER THAT IT INCLUDES,
%% AT ANY DEPTH, TOO (ccl_own_closure/2): `typedef long word;', `#include "n1a.h"', and n1a.h's `#include "n1b.h"' over n1b.h's
%% `sizeof(word[2])' -- n1a.h was read alone, and n1b.h in n1a.h's read alone, where no `word' is; read in place, n1a.h reads
%% n1b.h in place in its turn
ccl_names_includer_typedef(Path) :- ccl_own_closure(Path, Hs), member(H, Hs), pp_own_header_info(H, Ws, _, _), member(W, Ws), ccl_set_has('$ccl_envs', W), !.
%% the own headers that a header's local #include lines name, at any depth, the header first (pp_own_header_info/4)
ccl_own_closure(Path, Hs) :- ccl_own_closure_([Path], [], Hs0), reverse(Hs0, Hs).
ccl_own_closure_([], Hs, Hs).
ccl_own_closure_([Q|Qs], Seen, Hs) :-
    (   memberchk(Q, Seen) -> ccl_own_closure_(Qs, Seen, Hs)
    ;   pp_own_header_info(Q, _, Qs1, _) -> append(Qs, Qs1, Qs2), ccl_own_closure_(Qs2, [Q|Seen], Hs)
    ;   ccl_own_closure_(Qs, Seen, Hs) ).
%% THE CONFIGURATION AT AN #include OF THE USER'S FILE (0.239; pp_inc_config/2), which its top run noted by line: the
%% reader reads the header under it; a header's own includes are read under the header's
ccl_inc_cfg_at(L, Cfg) :- nb_current('$ccl_sent', E), E > 0, !, nb_current('$pp_inc_cfgs', Cs), nb_getval('$ccl_file', P), ccl_line_code(P, L, C), memberchk((E-C)-Cfg, Cs).   % an #include of the program's own header, whose text the file's run took (1.6.196)
ccl_inc_cfg_at(L, Cfg) :- ccl_global('$ccl_reading', Rd, []), ( Rd == [] -> true ; Rd = [P|_], nb_current('$ccl_cfgs_of', P) ), nb_current('$pp_inc_cfgs', Cs), memberchk(L-Cfg, Cs), !.
%% ... AND AT AN #include OF THE PROGRAM'S OWN HEADER READ AS THE PROGRAM'S FILE IS (0.298; ccl_pp_own_parse/3): its own
%% run noted them, by its lines. `#define K 5' and `#include "d.h"' in a header, `int a[K];' in d.h: d.h was read under
%% the configuration at the file's #include of the header, where no K stood, and the bound was 0. A read that took one is
%% kept in no store (ccl_include_read/2): the store names its headers by reference, and reads them under the configuration
%% at the file's #include
%% ... and kept by the header's path for the file's lowering ('$ccl_path_cfgs', made afresh at each file's read), whose
%% preprocessed read of a raw-read header reads it under the same (ir_hdr_pp_items/2)
ccl_note_path_cfg(file(P, _, _), Cfg) :- atom(P), !, ( nb_current('$ccl_path_cfgs', Ps) -> true ; Ps = [] ), nb_setval('$ccl_path_cfgs', [P-Cfg|Ps]).
ccl_note_path_cfg(_, _).
ccl_path_cfg(P, Cfg) :- nb_current('$ccl_path_cfgs', Ps), memberchk(P-Cfg, Ps), !.
ccl_inc_kind(system(_), system) :- !.
ccl_inc_kind(next(_), system) :- !.
ccl_inc_kind(_, local).
%% ... A HEADER THAT `<...>' FINDS IN A USER'S DIRECTORY IS THE PROGRAM'S OWN (1.6.182; clang's HeaderSearch, whose DirectoryLookup
%% of -I is a user's, SrcMgr::C_User): `#include <aocfg.h>' under `-Iangleown' reads angleown/aocfg.h as the program's, its #warning,
%% a macro of it defined again and the includer's macros its own; it was read as a library's, `#ifdef' of the includer's macro false
%% in it and its words not said
ccl_angle_own(N, F) :- atom(N), \+ sub_atom(N, 0, 1, _, '/'), nb_current('$ccl_inc_kinds', Ks), Ks = [_|_],
    ccl_include_path(Dirs), member(D, Dirs), atom(D), ccl_dir_file(D, N, F), !, member(K, Ks), arg(1, K, U), atom(U), ccl_same_dir(U, D), ( K = usr(_) -> true ; ccl_own_header(F) ), !.   % the first directory that holds it a user's (1.6.184): a system directory's file stays the system's
%% ... a user's directory by its absolute path, its trailing slashes aside: the first directory that holds the name was taken where
%% any user's directory stood, so $CPATH's made <assert.h> of the SDK's directory a quoted #include, whose inclusion applied no
%% NDEBUG (pp_assert_include/1) -- the mac job over 1.6.183, the -D and -U check's assertion
ccl_same_dir(A, B) :- catch(( absolute_file_name(A, X0), absolute_file_name(B, Y0) ), _, fail), ccl_dir_trim(X0, X), ccl_dir_trim(Y0, Y), X == Y.
%% ... and so its #include is read as a quoted one; where the includer's directory or -iquote's hold a file of its name, which the
%% quoted search would find first, as the quoted #include of the file that `<...>' found, by its whole path
ccl_angle_local(system(N), From, local(L)) :- ccl_angle_own(N, F), !,
    (   (   atom(From), From \== none, file_directory_name(From, Dir), atomic_list_concat([Dir, '/', N], P0), exists_file(P0)
        ;   nb_current('$ccl_quote_dirs', Qs), member(Q, Qs), ccl_dir_join(Q, N, P), exists_file(P) )
    ->  absolute_file_name(F, L)
    ;   L = N ).
ccl_angle_local(Spec, _, Spec).

%% ---- a .pl included: its predicates are macros ---------------------------------
%% `#include "m.pl"' loads the Prolog file (ensure_loaded/1: a second load
%% replaces, and under the store the clauses stay in the process) and the
%% node is include(L, Spec, macros(Path, [macro(CName, Pred, Arity|dcg) ...])). From then on a
%% call name(a, b) in the C source, where name/3 is one of them, is run AT
%% PARSE TIME as name(ASTa, ASTb, Result) and Result stands in the AST -- in
%% an expression, as a statement (a statement term is unwrapped), or at file
%% scope; a list result is spliced in. The predicates a file defines are
%% what current_predicate/1 gains by loading it.
%% `#cocolog ... #end' in a C file (owner's rule): the lines between are a
%% macro file written in place -- to a temporary .pl, loaded and registered
%% like `#include "m.pl"', so every predicate they define is a macro from
%% that line on; the block stays in the AST as cocolog(Line, Text), which
%% the check and the lowering pass over (the expansion already happened)
ccl_cocolog_block(L, Text) :-
    nb_setval('$ccl_inc_line', L),
    tmp_file(cocolog, P0), atomic_list_concat([P0, '-', L, '.pl'], P),
    atom_codes(Text, Cs), write_file_from_codes(P, Cs),
    ( nb_current('$dr_tmps', Ts) -> nb_setval('$dr_tmps', [P|Ts]) ; true ),   % the command deletes it at the run's end (1.6.218), not here: the file is read again where another took its predicates (1.6.130)
    ccl_load_macros(P, _).
ccl_load_macros(Path, Preds) :- ccl_macro_loaded(Path, Preds), !,
    ccl_macro_taken(Path, Preds, Taken), ( Taken == [] -> true ; consult(Path), ccl_macro_own(Path, Preds) ),   % its predicates that another file took since: the file read again (1.6.130)
    ccl_register_macros(Preds).
ccl_load_macros(Path, Preds) :-
    pp_read_text(Path, Codes),
    ccl_pl_clauses(Codes, Texts), ccl_pl_heads(Texts, Preds),
    ccl_macro_clash(Path, Preds),
    ccl_macro_taken(Path, Preds, _),
    ensure_loaded(Path),
    ccl_macro_own(Path, Preds),
    ccl_macro_note(Path, Preds),
    ccl_register_macros(Preds).
%% TWO MACRO FILES THAT DEFINE ONE PREDICATE, IN ONE PROCESS (1.6.130; found at 0.263 and at 1.1.2): a macro file's
%% clauses are the process's, loaded once, so where two files define `type_vector/3' -- ccllib's <vector.pl> and a
%% program's own `tvector.pl' -- the second one's clauses joined the first one's, the first answered every call, and a
%% unit over the second file was refused in the first file's words, or built in the other order: `cicilang a.c b.c'
%% built and `cicilang b.c a.c' did not. EACH PREDICATE OF A MACRO FILE HAS ONE OWNER, the file whose clauses the
%% process holds now ('$ccl_macro_owner', Name/Arity-Path, the process's): before a file is loaded, each predicate
%% that it defines and that another macro file owns is abolished (cocolog's abolish/1), so the load leaves this file's
%% clauses alone; and a file that was loaded before, whose predicate another file took since, is read again (consult/1,
%% which puts its clauses in the place of its old ones). So each unit meets the clauses of the macro files that it
%% includes, in any order of the units. TWO MACRO FILES OF ONE UNIT that define one predicate are refused by name at
%% the second one's #include: the unit's registry ('$ccl_macros') holds the predicate already. A file is named by its absolute path. A DCG head is not
%% followed -- its arity is its body's --, nor a predicate of a file that a macro file loads by a directive
ccl_macro_taken(Path0, Preds, Taken) :-
    ccl_macro_path(Path0, Path), ( nb_current('$ccl_macro_owner', O) -> true ; O = [] ),
    findall(K-Q, ( member(macro(_, N, A), Preds), integer(A), K = N/A, memberchk(K-Q, O), Q \== Path ), Taken0), sort(Taken0, Taken),
    (   member(N/A-Q, Taken), ccl_global('$ccl_macros', Ms, []), memberchk(macro(_, N, A), Ms)
    ->  file_base_name(Path, B), file_base_name(Q, QB),
        atomic_list_concat(['the macro files ', QB, ' and ', B, ' of one unit define ', N, '/', A, ': a predicate is one file''s'], M),
        ccl_global('$ccl_file', From, none), ( nb_current('$ccl_inc_line', L), integer(L) -> true ; L = 0 ),
        throw(error(macro_error(M, here(From, L)), _))
    ;   forall(member(K-_, Taken), abolish(K)) ).
ccl_macro_own(Path0, Preds) :-
    ccl_macro_path(Path0, Path), ( nb_current('$ccl_macro_owner', O0) -> true ; O0 = [] ),
    findall(N/A, ( member(macro(_, N, A), Preds), integer(A) ), Ks0), sort(Ks0, Ks),
    findall(K-Q, ( member(K-Q, O0), \+ memberchk(K, Ks) ), O1), findall(K-Path, member(K, Ks), O2),
    append(O2, O1, O), nb_setval('$ccl_macro_owner', O).
%% a file is one owner under every spelling of its path: `run/topers.pl' from test/c and `../../c/run/topers.pl' from
%% test/cpp/run are one file, which cocolog loads once -- the first text of the rule took them for two, abolished the
%% predicate and found the file loaded already
ccl_macro_path(Path, Abs) :- ( catch(absolute_file_name(Path, A), _, fail) -> Abs = A ; Abs = Path ).
%% A MACRO FILE'S CLAUSE FOR A PREDICATE THAT EXISTS ALREADY IS REFUSED AT THE LOAD (1.6.130; found at 0.273): a head that
%% names a builtin of cocolog's was never called, and one that names a predicate of cocolog's library or of the
%% compiler's joined it, with one answer more for every caller -- no message either way. Before the file is loaded each
%% predicate that it defines is asked (predicate_property/2): a builtin, a predicate of cocolog's library (defined, and
%% of no file: its property is the module it is imported from), or one of a file of the compiler's library (the
%% directory of this file) stops
%% the load at the #include's line ('$ccl_inc_line', which the reader's include item sets), by name, with the cure --
%% `ccl_macro_<name>' is the macro <name>. A predicate that
%% another macro file defines is that file's until this one is loaded (ccl_macro_taken/3, below). A DCG head is not
%% asked: its arity is its body's
ccl_macro_clash(Path, Preds) :-
    (   member(macro(_, N, A), Preds), integer(A), functor(H, N, A), ccl_macro_exists(H, What)
    ->  file_base_name(Path, B),
        ( atom_concat(ccl_macro_, _, N) -> Cure = 'it takes another name' ; atomic_list_concat(['it takes another name, and a macro of that name is written ccl_macro_', N], Cure) ),
        atomic_list_concat(['the macro file ', B, ' defines ', N, '/', A, ', ', What, ': ', Cure], M),
        ccl_global('$ccl_file', From, none), ( nb_current('$ccl_inc_line', L), integer(L) -> true ; L = 0 ),
        throw(error(macro_error(M, here(From, L)), _))
    ;   true ).
ccl_macro_exists(H, 'a builtin of cocolog''s, which no clause replaces') :- catch(predicate_property(H, built_in), _, fail), !.
ccl_macro_exists(H, What) :- catch(predicate_property(H, defined), _, fail),
    (   catch(predicate_property(H, file(F)), _, fail)
    ->  ccl_macro_lib_dir(D), file_directory_name(F, D), What = 'a predicate of the compiler''s library, which its clauses would join'
    ;   What = 'a predicate of cocolog''s library, which its clauses would join' ), !.
ccl_macro_lib_dir(D) :- predicate_property(ccl_load_macros(_, _), file(Me)), file_directory_name(Me, D).

%% the heads a Prolog file defines -- current_predicate/1 names no file (and,
%% before cocolog 1.10.28, listed no consulted clause), so the text is split
%% into clauses (a `.' followed by layout, outside quotes, comments and 0'c)
%% and each is read with term_to_atom/2: name/Arity for a fact or a rule,
%% dcg(name) for `-->'
ccl_pl_clauses(Codes, Texts) :- phrase(ccl_pl_split(Texts), Codes, _).
ccl_pl_split(Ts) --> ccl_pl_layout, ccl_pl_split_(Ts).
ccl_pl_split_([T|Ts]) --> ccl_pl_clause(Cs), { Cs \== [] }, !, { atom_codes(T, Cs) }, ccl_pl_layout, ccl_pl_split_(Ts).
ccl_pl_split_([]) --> [].
ccl_pl_layout --> [C], { ccl_blank(C) ; C =:= 10 }, !, ccl_pl_layout.
ccl_pl_layout --> [0'%], !, ccl_to_eol, ccl_pl_layout.
ccl_pl_layout --> [0'/, 0'*], !, ccl_pl_comment, ccl_pl_layout.
ccl_pl_layout --> [].
ccl_pl_comment --> [0'*, 0'/], !.
ccl_pl_comment --> [_], !, ccl_pl_comment.
ccl_pl_comment --> [].
ccl_pl_clause([0'0, 39, C|T]) --> [0'0, 39, C], !, ccl_pl_clause(T).
ccl_pl_clause([]) --> [0'.], ccl_pl_end, !.
ccl_pl_clause(T) --> [0'%], !, ccl_to_eol, ccl_pl_clause(T).
ccl_pl_clause(T) --> [0'/, 0'*], !, ccl_pl_comment, ccl_pl_clause(T).
ccl_pl_clause([39|T]) --> [39], !, ccl_pl_quoted(39, Q), { append(Q, T1, T) }, ccl_pl_clause(T1).
ccl_pl_clause([34|T]) --> [34], !, ccl_pl_quoted(34, Q), { append(Q, T1, T) }, ccl_pl_clause(T1).
ccl_pl_clause([C|T]) --> [C], ccl_pl_clause(T).
ccl_pl_end(S, S) :- ( S == [] ; S = [C|_], ( ccl_blank(C) ; C =:= 10 ; C =:= 0'% ) ), !.
ccl_pl_quoted(Q, [Q]) --> [Q], !.
ccl_pl_quoted(Q, [92, C|T]) --> [92, C], !, ccl_pl_quoted(Q, T).
ccl_pl_quoted(Q, [C|T]) --> [C], ccl_pl_quoted(Q, T).
%% an entry is macro(CName, Pred, Kind): the name in the C source, the
%% predicate, and its Prolog arity or dcg. A predicate named ccl_macro_X is
%% the macro X -- so a macro may be called what a builtin is called (format)
ccl_pl_heads([], []).
ccl_pl_heads([Text|Ts], Preds) :-
    (   catch(term_to_atom(Term, Text), _, fail), ccl_pl_head(Term, P)
    ->  ccl_pl_heads(Ts, Ps0), ccl_pl_unread(Term, P, Ps0, Ps), ( memberchk(P, Ps) -> Preds = Ps ; Preds = [P|Ps] )
    ;   ccl_pl_heads(Ts, Preds) ).
ccl_pl_head((:- _), _) :- !, fail.
ccl_pl_head((H --> _), macro(C, N, dcg)) :- !, ccl_pl_functor(H, N, _), ccl_macro_cname(N, C).
ccl_pl_head((H :- _), macro(C, N, A)) :- !, ccl_pl_functor(H, N, A), ccl_macro_cname(N, C).
ccl_pl_head(H, macro(C, N, A)) :- ccl_pl_functor(H, N, A), ccl_macro_cname(N, C).
ccl_pl_functor(H, N, A) :- ( H = (M, _), callable(M) -> functor(M, N, A) ; functor(H, N, A) ), atom(N).
ccl_macro_cname(N, C) :- ( atom_concat(ccl_macro_, C0, N) -> C = C0 ; C = N ).
%% AN ARGUMENT TAKEN UNREAD (0.264; CCLLIB.md's phase 0.7): a clause head with unread(_) at a place makes that argument
%% of the macro, at that arity, come unread -- its tokens -- so that the macro reads it after it declares its names
%% (ccl_unread_ahead/6 in library(ccl_syntax)); the entry unread(CName, Arity, Places) stands beside the macro's macro/3,
%% the places of all its clauses joined
ccl_pl_unread(Term, macro(C, _, A), Ps0, Ps) :-
    integer(A), ( Term = (H :- _) -> true ; H = Term ), compound(H), functor(H, _, A),
    findall(I, ( between(1, A, I), arg(I, H, X), nonvar(X), X = unread(_) ), Is), Is \== [], !,
    ( select(unread(C, A, Js), Ps0, Ps1) -> append(Js, Is, K0), sort(K0, Ks), Ps = [unread(C, A, Ks)|Ps1] ; Ps = [unread(C, A, Is)|Ps0] ).
%% ... AND A DCG MACRO'S (1.6.214): `[unread(B)]' among the terminals that its body begins with marks the argument there, at any
%% count of arguments, unread(CName, dcg, Places) -- a terminal after a nonterminal has no place that the text says
ccl_pl_unread((_ --> B), macro(C, _, dcg), Ps0, Ps) :- ccl_pl_terminals(B, 1, _, Is), Is \== [], !,
    ( select(unread(C, dcg, Js), Ps0, Ps1) -> append(Js, Is, K0), sort(K0, Ks), Ps = [unread(C, dcg, Ks)|Ps1] ; Ps = [unread(C, dcg, Is)|Ps0] ).
ccl_pl_unread(_, _, Ps, Ps).
ccl_pl_terminals(B, _, none, []) :- var(B), !.
ccl_pl_terminals((A, B), I0, I, Is) :- !, ccl_pl_terminals(A, I0, I1, Is1), ( I1 == none -> I = none, Is = Is1 ; ccl_pl_terminals(B, I1, I, Is2), append(Is1, Is2, Is) ).
ccl_pl_terminals({_}, I, I, []) :- !.
ccl_pl_terminals(!, I, I, []) :- !.
ccl_pl_terminals([], I, I, []) :- !.
ccl_pl_terminals([X|Xs], I0, I, Is) :- !, I1 is I0 + 1, ( nonvar(X), X = unread(_) -> Is = [I0|Is1] ; Is = Is1 ), ccl_pl_terminals(Xs, I1, I, Is1).
ccl_pl_terminals(_, _, none, []).

ccl_register_macros(Preds) :- ccl_global('$ccl_macros', M0, []), append(Preds, M0, M), nb_setval('$ccl_macros', M),
    ( ccl_user_macro_files -> nb_setval('$ccl_macro_file', yes) ; true ).   % the unit has a macro file, whose types and calls by name write `<' for a bracket in C (1.6.196, dr_chain_words/2)

%% the standard macros -- format, print, println (library/ccl_format.pl) --
%% are global, there in every file without an include, like `:='; the parser
%% registers them at the start of every unit
ccl_standard_macros :-
    (   ccl_global('$ccl_std_macros', P0, none), P0 \== none -> P = P0
    ;   ccl_library_dirs(Ds), ( member(D, Ds), atomic_list_concat([D, '/ccl_format.pl'], P), exists_file(P) -> true ; P = none ),
        nb_setval('$ccl_std_macros', P) ),
    ( P == none -> true ; ccl_load_macros(P, _) ).

%% what an include brings into scope: its declarations, typedef definitions and
%% struct tags (for ccl_type_of/2 and friends, library(ccl_infer)) ...
ccl_include_scope(file(P, _, Unit)) :- !, cpp_nsh_counts(Cs), ccl_unit_note(Unit), ccl_prog_unit(P, Unit), cpp_nsh_counted(Cs).
ccl_include_scope(_).
%% THE NAMES OF A HEADER OF THE PROGRAM'S OWN ARE THE PROGRAM'S (1.6.2, ccl_prog_named/1 in library(ccl_syntax)): its
%% functions and objects, and those of the headers of its own that it includes, as its unit holds them -- a read that
%% the store kept declares nothing as it is read
ccl_prog_unit(P, Unit) :- ( ccl_prog_file(P) -> ccl_prog_unit_items(Unit) ; true ).
ccl_prog_unit_items(unit(Is)) :- !, ccl_prog_items(Is).
ccl_prog_unit_items(partial(U, _, _)) :- !, ccl_prog_unit_items(U).
ccl_prog_unit_items(_).
ccl_prog_items([]).
ccl_prog_items([I|Is]) :- ccl_prog_item(I), ccl_prog_items(Is).
ccl_prog_item(function(_, _, _, N, _, _, _)) :- atom(N), !, ccl_prog_add(N).
ccl_prog_item(declaration(_, _, _, Ds)) :- !, forall(( member(var(N, _, _), Ds), atom(N) ), ccl_prog_add(N)).
ccl_prog_item(include(_, _, file(P, _, U))) :- !, ccl_prog_unit(P, U).
ccl_prog_item('$splice'(Is)) :- !, ccl_prog_items(Is).
ccl_prog_item(extern_c(_, Is)) :- !, ccl_prog_items(Is).
ccl_prog_item(_).
ccl_unit_note(unit(Is)) :- !, ccl_items_note(Is).                     % the bulk noter, library(ccl_syntax)
ccl_unit_note(partial(U, _, _)) :- !, ccl_unit_note(U).
ccl_unit_note(summary(F)) :- !, ccl_sum_note(F).
ccl_unit_note(_).


%% ... and the macros of a .pl
%% it is, or of any .pl a header under it includes (loaded here if need be)
ccl_include_macros(macros(_, _)) :- !.                 % registered by ccl_load_macros
ccl_include_macros(file(_, _, Unit)) :- !, ccl_unit_macros(Unit, Pairs), ccl_load_each(Pairs).
ccl_include_macros(_).
ccl_load_each([]).
ccl_load_each([P-_|T]) :- ccl_load_macros(P, _), ccl_load_each(T).
ccl_unit_macros(summary(_), []) :- !.                   % a summary carries no macro file
ccl_unit_macros(unit(Is), Ms) :- !, ccl_items_macros(Is, Ms).
ccl_unit_macros(partial(U, _, _), Ms) :- !, ccl_unit_macros(U, Ms).
ccl_unit_macros(_, []).
ccl_items_macros([], []).
ccl_items_macros([include(_, _, macros(P, Preds))|T], [P-Preds|Ms]) :- !, ccl_items_macros(T, Ms).
ccl_items_macros([include(_, _, file(_, _, U))|T], Ms) :- !, ccl_unit_macros(U, M1), ccl_items_macros(T, M2), append(M1, M2, Ms).
ccl_items_macros([_|T], Ms) :- ccl_items_macros(T, Ms).

%% in order: read already in this process; in the knowledge base with the same
%% modification time; else read it now and remember it both ways.
%% THE PROGRAM'S OWN HEADER IS READ AGAIN WHERE THE UNIT HAS AN INSTANCE (0.293; ccl_inst_context/1): a read kept in a
%% cache was made where the unit had none, or none of the types around it -- the prescan reads each header alone, with
%% no declaration of the headers before it -- and a function of the header may take an instance's operator or call it
%% by name over a struct that a header before it declares (`p->pts[0]', `pts' a member of type `vector<pt>'): the read
%% kept made no such form, met no instance, and was served to the parse (`not_a_pointer'). Read again in its place, it
%% makes them, meets the instance, and no cache keeps it (ccl_inst_since/1); a header that makes none is kept again
ccl_include_read(Path, cyclic(Path)) :- ccl_reading(Path), !.
ccl_include_read(Path, file(Path, How, Unit)) :- \+ ccl_inst_context(Path), ccl_unit_cached(Path, How, Unit), !, ( ccl_intrin_path(Path) -> ccl_lazy_note ; true ).
ccl_include_read(Path, file(Path, How, Unit)) :- \+ ccl_inst_context(Path), ccl_kb_cached(Path, included(How), Unit), !, ccl_unit_cache(Path, How, Unit).
ccl_include_read(Path, file(Path, How, Unit)) :-
    ccl_reading_push(Path), ccl_inst_mark(IM), ccl_placed_mark(PlC), ( nb_current('$ccl_gnu_folds', G0) -> true ; G0 = [] ), ( ccl_inst_context(Path) -> Sc = yes, ccl_inscope_push(Path) ; Sc = no ), ccl_weak_saved(Wk),
    ( nb_current('$ccl_cfg_inner', CI0) -> true ; CI0 = no ), nb_setval('$ccl_cfg_inner', no),
    (   catch(ccl_read_unit(Path, How0, Unit0), E, true)
    ->  ( var(E) -> How = How0, Unit = Unit0 ; How = unreadable, Unit = none, ( E = error(refusal(_, _), _), ccl_own_header(Path) -> RE = E ; true ) )
    ;   How = unreadable, Unit = none ),
    ( nb_getval('$ccl_cfg_inner', yes) -> Inner = yes ; Inner = no ), nb_setval('$ccl_cfg_inner', CI0),
    ( Sc == yes -> ccl_inscope_pop(Path) ; true ),
    ccl_reading_pop(Path), ccl_weak_put(Wk),
    ( nonvar(RE) -> throw(RE) ; How == unreadable -> nb_setval('$ccl_gnu_folds', G0) ; true ),   % a read that could not be made takes its notes with it (1.6.190, ccl_read_try/1); A REFUSAL IN THE PROGRAM'S OWN HEADER IS THE BUILD'S, at the header's line (0.298): it was the header `could not be read', and the build failed at a name that the header declares, `undeclared(t)'
    (   ccl_intrin_path(Path) -> ccl_lazy_keep(Path, How, Unit)   % clang's intrinsics, as the program names them (1.6.214)
    ;   ( ccl_inst_since(IM) ; ccl_placed_since(PlC) ; Sc == yes ) -> true   % A READ THAT MADE OR MET A TYPE MACRO'S INSTANCE (0.261), OR ONE IN ITS INCLUDER'S SCOPE (0.293), OR ONE THAT TOOK AN OWN HEADER IN ITS INCLUDER'S PLACE (1.6.190, ccl_placed_since/1), is the unit's: kept in neither cache
    ;   ccl_unit_cache(Path, How, Unit),
        ( How == unreadable -> true ; How == summary -> true ; ccl_lang(cpp), How == preprocessed -> true ; Inner == yes -> true ; ccl_kb_remember(Path, included(How), Unit) ) ).   % ... or one that read a header of its own under its own run's configuration (0.298, ccl_inc_cfg_at/2): in the process only
%% the unit has an instance where it includes the program's own header (ccl_own_header/1), and the read is not a
%% library header's: the header is read in its includer's scope (ccl_unit/3), in each read that the include makes of it
ccl_inst_context(Path) :- nb_current('$ccl_in_place', Path), !.   % ... or one that its read alone did not read whole (1.6.190, ccl_include_in_place/3)
ccl_inst_context(Path) :- \+ nb_current('$ccl_lib_unit', yes), ccl_own_header(Path), ( nb_current('$ccl_instances', [_|_]) -> true ; ccl_user_macro_files ).
%% ... OR A MACRO FILE OF ITS OWN, past the global macros of every file (0.298): `vector<int> items;' in a header that
%% includes no <vector.pl>, under a unit that includes it before the header and has made no instance yet -- the header
%% makes the first one. Read alone, the header knew no type macro (ccl_unit_start/1 begins a read with none): both of
%% its reads stopped at its first line, and the unit met `not lowered yet: typedef(bag)' (in C++,
%% `template_without_body(vector)') -- the finding of a program over 0.284
ccl_user_macro_files :- nb_current('$ccl_macros', Ms), Ms \== [],
    ( nb_current('$ccl_std_macros', P), P \== none, ccl_macro_loaded(P, Std) -> true ; Std = [] ), member(M, Ms), \+ memberchk(M, Std), !.
%% THE UNIT'S #pragma weak NAMES ARE ITS OWN ACROSS A HEADER'S READ (1.6.166): each read of a unit sets the three globals of its
%% weak pragmas (ccl_unit/3, ccl_weak_pass/3), and a header that is read while its includer's parse runs -- one that no cache
%% serves: read under another configuration than the prescan's, in its includer's scope, under a #pragma pack cap -- left its own,
%% none, for the rest of the includer: `#pragma weak alias = fn' after `#define __STDC_WANT_LIB_EXT2__ 1' and an #include of the
%% program's own header was `call to undeclared function 'alias'', and a weak declaration after it no weak symbol
ccl_weak_saved(w(Ns, At, Amb, Occ)) :- ( nb_current('$ccl_weak_occ', Occ) -> true ; Occ = [] ), ( nb_current('$ccl_weak_names', Ns) -> true ; Ns = [] ), ( nb_current('$ccl_weak_at', At) -> true ; At = [] ), ( nb_current('$ccl_weak_amb', Amb) -> true ; Amb = [] ).
ccl_weak_put(w(Ns, At, Amb, Occ)) :- nb_setval('$ccl_weak_occ', Occ), nb_setval('$ccl_weak_names', Ns), nb_setval('$ccl_weak_at', At), nb_setval('$ccl_weak_amb', Amb).
ccl_inscope_push(P) :- ( nb_current('$ccl_inscope', Ps) -> true ; Ps = [] ), nb_setval('$ccl_inscope', [P|Ps]).
ccl_inscope_pop(P) :- ( nb_current('$ccl_inscope', Ps), selectchk(P, Ps, Ps1) -> nb_setval('$ccl_inscope', Ps1) ; true ).
%% a preprocessed C++ header stays in the process: <cstdio> alone is 2700
%% items, and cocolog's store takes a writing process's rows at a cost that
%% follows their count, never reclaiming a dead one -- five minutes and 187 MB
%% for one include chain -- so the C++ system headers are read per run (a
%% bounded 30 s) until a summary cache replaces the AST cache for them

%% raw first; preprocessed only when raw does not read whole -- except a C++
%% library header, <cstdio> and kin: flattened by one run of the preprocessor
%% (library(ccl_pp), cocolog's own), its hundreds of includes resolved there,
%% and read once, as far as it reads; raw, each of those would be attempted,
%% failed and preprocessed in turn, ten minutes for <sstream>
ccl_read_unit(Path, How, Unit) :- ccl_intrin_path(Path), !,   % clang's intrinsics, by one run (1.6.214, ccl_need_tokens/2)
    ( ccl_lang(cpp) -> nb_setval('$ccl_inc_kind', local), ccl_lib_unit(ccl_seed_read(ccl_pp_parse(Path, U1, Info1, _), U1)) ; ccl_pp_parse(Path, U1, Info1, _) ), How = preprocessed, ccl_partial(U1, Info1, Unit), ccl_lazy_note.
ccl_read_unit(Path, How, Unit) :-
    ccl_lang(cpp), nb_getval('$ccl_inc_kind', system), !,
    nb_setval('$ccl_inc_kind', local),
    ccl_sum_file(Path, F),
    ( nb_current('$ccl_ast_files', Af0), is_list(Af0) -> true ; Af0 = [] ), ( memberchk(F, Af0) -> true ; nb_setval('$ccl_ast_files', [F|Af0]) ),   % the library headers whose items a class's read may ask (1.6.196, ccl_lib_cls_names/2)
    (   ccl_sum_valid(F) -> How = summary, Unit = summary(F), ( sub_atom(Path, _, _, _, '/c++/'), \+ sub_atom(Path, _, _, 0, '.h') -> ccl_ns_seen_note(std) ; true )   % (the namespace that a header of the library opens, whose kept summary opens none: 1.6.294) a `std::move(n)' before the program's own `namespace std { template <> struct hash<P> ... }' was `use of undeclared identifier 'std'' over a warm cache
    ;   ccl_lib_unit(ccl_seed_read(ccl_pp_parse(Path, U1, Info1, Files), U1)), How = preprocessed, ccl_partial(U1, Info1, Unit), ccl_sum_file_out(Path, Files, F, FW),
        ccl_sum_dir_ready,   % THE DIRECTORY FIRST (0.106): 0.100 put the AST's write before the summary's, whose mkdir made the directory, so in a fresh or wiped cache the first header's AST met no directory and was lost
        (   catch(ccl_ast_write(FW, U1), E, ( ccl_ast_trace(ast_not_written(Path, E)), fail ))   % NO SUMMARY WITHOUT ITS AST (0.106): the recovery
        ->  ( catch(ccl_sum_write(FW, Path, Files, U1), _, fail) -> ccl_note_read_wrote(Path, FW) ; true )   % used to SUCCEED, so an exception read as a written AST
        ;   ccl_ast_trace(ast_not_written(Path)) ) ).                                              % and a valid summary stood with no template bodies behind it   % THE SUMMARY IS WRITTEN LAST (0.100): it is the validity key, so a run killed while it writes the AST (the slow one) leaves no summary and the next run flattens again -- written first, a killed run left a valid .sum beside no .ast.pl, and every program over that header refused template_without_body
%% THE PROGRAM'S OWN HEADER IN C++ IS READ AS THE PROGRAM'S FILE IS (0.268): its directives run and its macros expanded,
%% each #include passed on to the reader, which reads that header apart (a library's from its summary) -- the mode of
%% ccl_pp_top/3, '$pp_top' yes. Its unit holds the header's own items and an include item for each header that it
%% includes, the shape of a raw read whole, which the desugaring takes for the program's (cpp_register_header/1,
%% cpp_header_fns/1). Read raw, a function of the header kept a macro of the header unexpanded, `TWICE(x)' a call of
%% nothing (`undeclared'); and a header that read only preprocessed was one token stream with each header that it
%% includes in it, which the desugaring took for a library's (cpp_index_header/1) AND for the program's
%% (cpp_include_fns/1), each of its functions defined twice (`invalid redefinition' at LLVM). C keeps its reads: its
%% lowering takes a raw read's definitions from the header read preprocessed (ir_hdr_resolve/2). A read that is not
%% whole goes the old way, raw first
ccl_read_unit(Path, How, Unit) :-
    ccl_lang(cpp), ccl_own_header(Path), ccl_global('$ccl_instances', I0, []),
    (   catch(ccl_pp_own_parse(Path, U, Info), _, fail), Info == whole -> true
    ;   nb_setval('$ccl_instances', I0), fail ), !,
    How = raw, Unit = U.
%% ... AND IN C, ONE WHOSE TEXT A RAW READ IS KNOWN NOT TO BE IS READ SO FIRST (0.298): a header with a conditional past
%% its guard, or whose own lines name a macro of its includer's in the configuration at its #include
%% (`ccl_pre_not_its_text/1'). Its raw read, and the reads of the headers inside it, were made for nothing
%% (`ccl_raw_not_its_text/2', below, took the header so): a file of 40 such headers, each including the next, took 5 s
%% where it takes 2.6 s. A read that is not whole goes the old way
ccl_read_unit(Path, How, Unit) :-
    \+ ccl_lang(cpp), ccl_own_header(Path), ccl_pre_not_its_text(Path), ccl_global('$ccl_instances', I0, []),
    (   catch(ccl_pp_own_parse(Path, U, Info), _, fail), Info == whole -> true
    ;   nb_setval('$ccl_instances', I0), fail ), !,
    How = preprocessed, Unit = U.
%% ... AND A LIBRARY HEADER WHOSE RAW READ WOULD NOT BE KEPT (1.6.196; in C): one with an item or an #include in a conditional's arm past its
%% guard (ccl_raw_lib_arms/2, below), or with a line that is one word alone where a declaration stands, `__BEGIN_DECLS', which
%% no declaration begins. The raw read of <openssl/ssl.h> read each of its forty headers first, and each of them theirs, every one
%% of them preprocessed with all that it includes, and was then thrown away for the header's one preprocessed read, which has
%% them all in its text. Read so first; one that is not whole goes the old way
ccl_read_unit(Path, How, Unit) :-
    \+ ccl_lang(cpp), \+ ccl_own_header(Path), ccl_lib_not_raw(Path), ccl_global('$ccl_instances', I0, []),
    (   ccl_read_try(ccl_pp_parse(Path, U, Info, Files)), Info == whole, \+ ccl_pp_errored -> true
    ;   nb_setval('$ccl_instances', I0), fail ), !,
    How = preprocessed, Unit = U, ccl_pp_macros(Ms), ccl_kb_remember_macros(Path, Files, Ms).
%% THE RAW ATTEMPT'S INSTANCES GO WITH IT (0.261): a type macro's instance made by a raw read that did not read whole
%% stands in no AST, so the preprocessed read starts from the unit's instances before the attempt, and the raw partial
%% read that stays keeps its own.
%% THE PROGRAM'S OWN HEADER WHOSE RAW READ MET AN INSTANCE IS READ AGAIN AS THE PROGRAM'S FILE IS (0.293; in C): its
%% directives run and its macros expanded, in its place in the unit, as C++ reads the program's header (0.268, above),
%% and that read is taken where it is whole. The raw read alone made the forms of a macro file -- an operator on an
%% instance, `p->pts[0]' the call of `vector_pt_index', a call by name, `size(p->pts)' the call of `vector_pt_size' --,
%% and kept the header's macros unexpanded; the lowering took each definition from the header read preprocessed ALONE
%% (ir_hdr_resolve/2), where no instance of the unit is and those forms are not made: `p->pts[0]' was `not lowered yet:
%% not_a_pointer', and `size(p->pts)' took the vector by value. A function of such a header has both now, a macro of
%% the header and an instance's operator in one body. Such a read is the unit's (ccl_inst_since/1): no cache keeps it,
%% so it is read where the unit includes it, under the unit's instances
ccl_read_unit(Path, How, Unit) :-
    ccl_global('$ccl_instances', I0, []), ccl_inst_mark(IM), ccl_placed_mark(PlM),
    ( ccl_read_try(ccl_parse_file(Path, U0, Info0)) -> true ; U0 = unit([]), Info0 = stopped(1, near(1)) ),   % A RAW READ THAT THROWS GOES ON TO THE PREPROCESSED READ (0.290; below)
    ccl_global('$ccl_instances', I1, []),
    (   Info0 == whole, \+ ccl_raw_cut_inside(U0), \+ ccl_raw_intrin(Path, PlM), \+ ccl_raw_lib_arms(Path, U0), \+ ccl_raw_lib_names(Path, U0), \+ ccl_raw_cfg_names(U0)
    ->  (   \+ ccl_lang(cpp), ccl_own_header(Path), ( ccl_inst_since(IM) -> true ; nb_current('$ccl_in_place', Path) -> true ; ccl_raw_not_its_text(Path, U0) ), nb_setval('$ccl_instances', I0),   % ... or one read in its includer's scope (1.6.190, ccl_include_in_place/3), whose definitions the lowering takes as they are where a raw read's are the header's read preprocessed alone (ir_hdr_resolve/2)
            ccl_read_try(ccl_pp_own_parse(Path, U2, Info2)), Info2 == whole
        ->  How = preprocessed, Unit = U2
        ;   nb_setval('$ccl_instances', I1), How = raw, Unit = U0 )
    ;   Info0 == whole                                                    % whole, with a header inside that was not read whole (0.290; below), or a library header's with an item in a conditional's arm or one that names a macro (1.6.166, ccl_raw_lib_arms/2, ccl_raw_lib_names/2)
    ->  (   nb_setval('$ccl_instances', I0), ccl_read_try(ccl_pp_parse(Path, U1, Info1, Files)), Info1 == whole, \+ ccl_pp_errored
        ->  How = preprocessed, Unit = U1, ccl_pp_macros(Ms), ccl_kb_remember_macros(Path, Files, Ms)
        ;   nb_setval('$ccl_instances', I1), How = raw, Unit = U0 )
    ;   nb_setval('$ccl_instances', I0), ccl_pp_parse(Path, U1, Info1, Files) -> How = preprocessed, ccl_partial(U1, Info1, Unit), ccl_pp_macros(Ms), ccl_kb_remember_macros(Path, Files, Ms)
    ;   nb_setval('$ccl_instances', I1), How = raw, ccl_partial(U0, Info0, Unit) ).
%% A RAW READ THAT IS NOT ITS HEADER'S TEXT (0.298; in C, the program's own header): the raw read runs no directive, so a
%% macro that the header defines and its own text names stays unexpanded in it, and it reads both arms of a
%% conditional. `#define M 24' and `typedef struct two { int n; size_t a[M]; } two;' were read with the bound `M', which
%% no constant folds, and `sizeof(two)' was 8 where gcc's is 200 (the finding of a program over 0.284). Where the
%% header's lines define a macro whose name an item of the raw read holds (its includes' items aside), or hold a
%% conditional past an include guard (`#ifndef G', `#define G', the last `#endif'), the header is read again as the
%% program's file is, its directives run and its macros expanded; that read is taken where it is whole
ccl_raw_not_its_text(Path, unit(Is)) :- catch(pp_source(Path, Lines), _, fail), ccl_hdr_directives(Lines, Ds),
    (   ccl_hdr_conditional(Ds) -> true
    ;   ccl_hdr_embeds(Lines) -> true   % ... or an #embed's bytes, which a raw read passes over (1.6.193)
    ;   member(define(N), Ds), \+ ccl_hdr_guard(Ds, N), ccl_items_name(Is, N) -> true
    ;   ccl_nested_defines(Path, Ns), member(N, Ns), ccl_items_name(Is, N) ), !.   % ... or a macro of an own header that it includes (1.6.190, below)
%% ... OR A MACRO THAT AN OWN HEADER WHICH IT INCLUDES DEFINES, AT ANY DEPTH (1.6.190; C17 6.10.2/3, the included text's
%% #define rewrites the includer's later lines): `#include "fm.h"', where fm.h is `#define WORD long', and `WORD ga(void);'
%% was read raw, `WORD' a type name that nothing declares, and said `unknown type name 'WORD'' where clang reads the header
%% with no word. The defines of each own header that a local #include of the header names, and of theirs (ccl_own_closure/2)
ccl_hdr_embeds(Lines) :- member(line(_, X), Lines), ( X = d(T) -> true ; T = X ), atom(T), sub_atom(T, B, _, _, embed), sub_atom(T, 0, B, _, Pre), atom_codes(Pre, Cs), memberchk(0'#, Cs), \+ ( member(C, Cs), \+ memberchk(C, [0'#, 32, 9]) ), !.
ccl_nested_defines(Path, Ns) :- ccl_own_closure(Path, [_|Hs]),
    findall(N, ( member(Q, Hs), catch(pp_source(Q, Lines), _, fail), ccl_hdr_directives(Lines, Ds), member(define(N), Ds) ), Ns).
%% a header that the raw read is not, known before it runs: a conditional past its guard, or an #include of an own header, whose
%% text reads under the macros that this one defines before it (1.6.196)
ccl_pre_not_its_text(Path) :- catch(pp_source(Path, Lines), _, fail),
    ( ccl_hdr_directives(Lines, Ds), ccl_hdr_conditional(Ds) -> true ; pp_own_header_info(Path, _, [_|_], _) ), !.
ccl_hdr_directives(Lines, Ds) :-
    findall(D, ( member(line(_, A), Lines), pp_directive_line(A, Body), pp_ws(Body, B1), pp_word(B1, W, Rest), atom_codes(K, W), ccl_hdr_directive(K, Rest, D) ), Ds).
ccl_hdr_directive(define, Rest, define(N)) :- !, pp_ws(Rest, R1), pp_word(R1, Cs, _), Cs \== [], atom_codes(N, Cs).
ccl_hdr_directive(K, Rest, cond(K, N)) :- memberchk(K, [if, ifdef, ifndef, elif, elifdef, elifndef, else, endif]),
    ( pp_ws(Rest, R1), pp_word(R1, Cs, _), Cs \== [] -> atom_codes(N, Cs) ; N = none ).
ccl_hdr_conditional(Ds) :- findall(C, ( member(C, Ds), C = cond(_, _) ), Cs), Cs \== [], \+ ccl_hdr_guard(Ds, _).
ccl_hdr_guard(Ds, G) :- findall(C, ( member(C, Ds), C = cond(_, _) ), [cond(ifndef, G), cond(endif, _)]), memberchk(define(G), Ds).
%% an item of the header's own, no directive, that holds the name, or an item of a header of the program's own that it
%% includes, at any depth: `#define K 5' in a header names `int a[K];' of the header that it includes (0.298)
ccl_items_name(Is, N) :- member(I, Is), ccl_item_name(I, N), !.
ccl_item_name(include(_, _, file(P, _, U)), N) :- !, ccl_own_header(P), ( U = unit(Js) ; U = partial(unit(Js), _, _) ), ccl_items_name(Js, N).
ccl_item_name(include(_, _, _), _) :- !, fail.
ccl_item_name(directive(_, _), _) :- !, fail.
ccl_item_name(I, N) :- ccl_term_atom(I, N).
ccl_term_atom(T, A) :- T == A, !.
ccl_term_atom(T, A) :- compound(T), T =.. [_|As], member(X, As), ccl_term_atom(X, A), !.
%% A RAW READ THAT THROWS (0.290). The raw read is an attempt: it runs no directive, so it reads the lines of each
%% branch of a conditional, and its errors may be those of a branch that no build takes. TWO SUCH ERRORS WERE THE
%% HEADER'S END. The raw lexer ends a directive at its line's end, and C ends it where a comment that began on the line
%% ends (C17 5.1.1.2: a comment is a space before a directive is one): glibc's <netdb.h> has `#  define AI_IDN 0x0040
%% /* IDN encode input (assuming it is encoded' with `in the current locale's character set)' on the next line, whose
%% apostrophe begins a character constant that never ends, and the raw read threw `lexical(Path)'. And glibc's
%% <sys/cdefs.h> has, under an `#if' that no x86 build takes, `_Static_assert (0, "IEEE 128-bits long double requires
%% redirection on this platform");', which the raw read met as a declaration: `static_assert_failed'. Nothing caught
%% either here, and ccl_include_read/2 took the header as `unreadable' with no message: no name of <netdb.h> was
%% declared (`struct addrinfo', `getaddrinfo', `struct hostent'), where the preprocessed read takes each header whole.
%% A raw attempt that throws is an empty partial read now, whatever it throws, and the preprocessed read follows it, as
%% it follows a raw read that stopped: an error that is the header's own is thrown again there.
%% A RAW READ THAT IS WHOLE, WITH A HEADER INSIDE IT THAT WAS NOT READ WHOLE, GOES ON TOO (0.290; in C): glibc's
%% <getopt.h> is directives alone -- <features.h>, a macro, <bits/getopt_core.h>, <bits/getopt_ext.h> --, so its raw
%% read is whole; each of the two headers inside is then read apart, with no macro of its includer's (`__BEGIN_DECLS',
%% `__THROW', which <features.h> brought), and stops at its first declaration: `struct option' and `getopt_long' were
%% unknown, with no message. The preprocessed read of the includer reads them in its text, under its macros; it is
%% taken where it is whole, and the raw read stays where it is not -- a header of the program's whose own items are all
%% read keeps them, where a text that stops inside a header that it includes would lose those after the #include. In
%% C++ a system header is flattened whole, and the program's own header has its own read (0.268): they are as they were
ccl_raw_cut_inside(unit(Is)) :- \+ ccl_lang(cpp), member(include(_, _, file(_, H, U)), Is), ( H == unreadable ; U = partial(_, _, _) ), !.
%% ... AND WITH A LIBRARY HEADER INSIDE IT WHOSE RAW READ STAYED THOUGH IT IS NOT ITS TEXT (1.6.166): a header that its includer
%% alone may read -- glibc's <bits/byteswap.h> has `#if !defined _BYTESWAP_H', `# error "Never use <bits/byteswap.h> directly"'
%% -- ends its own preprocessed read at that #error, a read of nothing that is no read of it (ccl_pp_errored/0), so its raw
%% read stays; the includer's preprocessed read has its text under the includer's macros, and is taken where it is whole
ccl_raw_cut_inside(unit(Is)) :- \+ ccl_lang(cpp), member(include(_, _, file(P, H, U)), Is), H == raw, U = unit(_), ( ccl_raw_lib_arms(P, U) -> true ; ccl_raw_lib_names(P, U) ), !.
%% ... AND A LIBRARY HEADER THAT INCLUDES CLANG'S INTRINSICS, ITSELF OR THROUGH ANOTHER (1.6.263; in C; ccl_lazy_note/0): the functions of <emmintrin.h> are kept as far as the program names them
%% (ccl_need_tokens/2), and what a library header's own functions name the raw read does not tell: over a <roth.h> of -isystem whose
%% `rot' calls `_mm_or_si128' the call was undeclared, `returning 'int' from a function with incompatible result type '__m128i''. Its
%% preprocessed read has both in one run
ccl_raw_intrin(Path, PlM) :- \+ ccl_lang(cpp), ccl_placed_since(PlM), \+ ccl_own_header(Path), !.
%% a header's run that an #error of its text ended: the tokens before it are no read of the header
ccl_pp_errored :- nb_current('$pp_errors', Es), Es \== [].
%% A LIBRARY HEADER'S RAW READ THAT HOLDS AN ITEM IN A CONDITIONAL'S ARM GOES ON TOO (1.6.166; in C): the raw read runs no
%% directive, so it holds the items of every arm. Apple's <_types/_intmax_t.h> is `#ifdef __INTMAX_TYPE__', `typedef
%% __INTMAX_TYPE__ intmax_t;', `#else', `#ifdef __LP64__', `typedef long int intmax_t;', `#else', `typedef long long int
%% intmax_t;': its raw read is whole, three typedefs of one name, the first of a name that no run expanded, and `intmax_t' was
%% `use of undeclared identifier' in every Mac build over <stdint.h> (the mac job over 1.6.158 to 1.6.163; a header under a
%% system path alone shows it, as the program's own header has ccl_raw_not_its_text/2). An #include in an arm is such an item:
%% Apple's <machine/_types.h> includes <i386/_types.h> in one arm and <arm/_types.h> in the next. The include guard's group is
%% no arm (`#ifndef G' the first conditional, `#define G', its `#endif' the last), and a header of directives alone has no item.
%% The preprocessed read is taken where it is whole, as for a header cut inside
ccl_raw_lib_arms(Path, unit(Is)) :- \+ ccl_lang(cpp), \+ ccl_own_header(Path), ccl_raw_events(Is, Es0), ccl_raw_unguard(Es0, Es), ccl_raw_item_in(Es, 0), !.
ccl_raw_events([], []).
ccl_raw_events([directive(_, T)|Is], Es) :- !, ( ccl_raw_directive(T, D) -> Es = [D|Es1] ; Es = Es1 ), ccl_raw_events(Is, Es1).
ccl_raw_events([_|Is], [item|Es]) :- ccl_raw_events(Is, Es).
ccl_raw_directive(T, D) :- atom(T), pp_directive_line(d(T), Body), pp_ws(Body, B1), pp_word(B1, W, Rest), atom_codes(K, W), ccl_hdr_directive(K, Rest, D).
%% the same known of the header's lines, before a raw read (1.6.196)
ccl_lib_not_raw(Path) :- catch(pp_source(Path, Lines), _, fail), once(ccl_text_events(Lines, Es0)),
    ( memberchk(word, Es0) -> true ; ccl_text_guard(Es0, Es) -> ccl_raw_item_in(Es, 0) ; ccl_raw_item_in(Es0, 0) ), !.
%% what the guard's group holds: the first conditional `#ifndef G' with a `#define G' after it, whose `#endif' is the last one; one walk
ccl_text_guard([cond(K, G)|Es], Es) :- !, K == ifndef, memberchk(define(G), Es), ccl_text_whole(Es, 1).
ccl_text_guard([_|Es0], Es) :- ccl_text_guard(Es0, Es).
ccl_text_whole([cond(K, _)|Es], D) :- !, ( memberchk(K, [if, ifdef, ifndef]) -> D1 is D + 1, ccl_text_whole(Es, D1) ; K \== endif -> ccl_text_whole(Es, D) ; D =:= 1 -> \+ memberchk(cond(_, _), Es) ; D1 is D - 1, ccl_text_whole(Es, D1) ).
ccl_text_whole([_|Es], D) :- ccl_text_whole(Es, D).
ccl_text_events([], []).
ccl_text_events([line(_, A)|Ls], Es) :- compound(A), !, ( pp_directive_line(A, Body), pp_ws(Body, B1), pp_word(B1, W, Rest), atom_codes(K, W) -> ( ccl_hdr_directive(K, Rest, D) -> Es = [D|Es1] ; memberchk(K, [include, include_next]) -> Es = [item|Es1] ; Es = Es1 ) ; Es = Es1 ), ccl_text_events(Ls, Es1).
ccl_text_events([line(_, A)|Ls], Es) :- !, atom_codes(A, Cs), pp_ws(Cs, C1), ( C1 == [] -> Es = Es1 ; pp_word(C1, W, R), W \== [], pp_ws(R, []) -> Es = [word|Es1] ; Es = [item|Es1] ), ccl_text_events(Ls, Es1).
%% the include guard's two conditionals taken away, where the group between them is whole
ccl_raw_unguard(Es, Es1) :- append(Pre, [cond(ifndef, G)|Mid0], Es), \+ memberchk(cond(_, _), Pre), !,
    ( memberchk(define(G), Mid0), append(Mid, [cond(endif, _)|Post], Mid0), \+ memberchk(cond(_, _), Post), ccl_raw_whole_groups(Mid, 0) -> append([Pre, Mid, Post], Es1) ; Es1 = Es ).
ccl_raw_unguard(Es, Es).
ccl_raw_whole_groups([], 0).
ccl_raw_whole_groups([E|Es], D) :- ( E = cond(K, _) -> ( memberchk(K, [if, ifdef, ifndef]) -> D1 is D + 1 ; K == endif -> D > 0, D1 is D - 1 ; D > 0, D1 = D ) ; D1 = D ), ccl_raw_whole_groups(Es, D1).
ccl_raw_item_in([E|Es], D) :- ( E == item, D > 0 -> true ; E = cond(K, _) -> ( memberchk(K, [if, ifdef, ifndef]) -> D1 is D + 1 ; K == endif -> D1 is max(0, D - 1) ; D1 = D ), ccl_raw_item_in(Es, D1) ; ccl_raw_item_in(Es, D) ).
%% ... AND ONE WHOSE ITEM NAMES A MACRO (1.6.166; in C): the raw read expands nothing, so `typedef __SIZE_TYPE__ lib_size_t;'
%% is a typedef of a name that nothing declares (`use of undeclared identifier 'lib_size_t'' at its first use), and `struct t
%% { int cells[LIB_N]; LIB_T tag; };' under `#define LIB_N 4' of a header that it includes has a bound that no constant folds.
%% The names asked are the predefined macros (pp_predef_macro/3), the header's own #define lines and those of each header inside
%% it: a raw one's directives, a preprocessed one's table (ccl_header_macros/2). A name of the tree's own that such a macro
%% shares (`false' under <stdbool.h>) sends the header to its preprocessed read too, which is its text
ccl_raw_lib_names(Path, unit(Is)) :- \+ ccl_lang(cpp), \+ ccl_own_header(Path), ccl_raw_atoms(Is, As), As \== [],
    ccl_raw_defines(Is, Ds, Ts), member(N, As), ( memberchk(N, Ds) -> true ; catch(pp_predef_macro(N, obj, _), _, fail) -> true ; member(P-Kind, Ts), catch(pp_header_macro_in(Kind, P, N, _, _), _, fail) ), !.
%% ... AND ONE WHOSE ITEM NAMES A MACRO OF THE PROGRAM'S THAT STANDS AT ITS #include (1.6.196, pp_prog_asked/4): the raw read expands nothing
ccl_raw_cfg_names(unit(Is)) :- nb_current('$pp_ftm', F), member(N-def(_, _), F), \+ pp_ftm_name(N), ccl_items_name(Is, N), !.
%% the atoms of the header's own items, each once: no directive's and no included header's
ccl_raw_atoms(Is, As) :- findall(A, ( member(I, Is), I \= directive(_, _), I \= include(_, _, _), ccl_raw_term_atom(I, A) ), As0), sort(As0, As).
ccl_raw_term_atom(T, A) :- atom(T), !, T \== [], A = T.
ccl_raw_term_atom(T, A) :- compound(T), T =.. [_|Xs], member(X, Xs), ccl_raw_term_atom(X, A).
%% the names that the header's own lines define and those of each raw header inside it, and the tables of the preprocessed ones
ccl_raw_defines([], [], []).
ccl_raw_defines([directive(_, T)|Is], Ds, Ts) :- !, ( ccl_raw_directive(T, define(N)) -> Ds = [N|Ds1] ; Ds = Ds1 ), ccl_raw_defines(Is, Ds1, Ts).
ccl_raw_defines([include(_, _, file(P, How, U))|Is], Ds, Ts) :- \+ ccl_own_header(P), !,
    (   How == raw, ( U = unit(Js) ; U = partial(unit(Js), _, _) ) -> ccl_raw_defines(Js, D1, T1), append(D1, Ds1, Ds), append(T1, Ts1, Ts)
    ;   How == preprocessed, catch(ccl_header_macros(P, Kind), _, fail) -> Ds = Ds1, Ts = [P-Kind|Ts1]
    ;   Ds = Ds1, Ts = Ts1 ),
    ccl_raw_defines(Is, Ds1, Ts1).
ccl_raw_defines([_|Is], Ds, Ts) :- ccl_raw_defines(Is, Ds, Ts).
%% the program's own header: one under no system path and not among the compiler's own (ir_hdr_lib_path/1)
ccl_own_header(P) :- atom(P), \+ ir_hdr_lib_path(P).
%% ... whose text the file's run takes at its #include (1.6.196, the preprocessor's pp_stream_include/5): each but a macro file's C
%% header, `NAME.pl.h', which the reader includes with its macro file and reads alone, and one that `<...>' found in a directory of the
%% command's -isystem, whose macros are a table's as a library's (1.6.199): a guarded one included twice was `redefinition of 'lg''
ccl_text_header(P) :- ccl_own_header(P), \+ sub_atom(P, _, _, 0, '.pl.h'), \+ ( catch(ccl_sys_header(P), _, fail), \+ ( nb_current('$ccl_text_paths', Ps), memberchk(P, Ps) ) ).
%% A HEADER OF A SYSTEM DIRECTORY (1.6.176; clang's SrcMgr::C_System, InitHeaderSearch's groups): one under a directory that
%% the command names -isystem, -iwithsysroot, -idirafter, -iwithprefix, -iframework or -iframeworkwithsysroot ('$ccl_sys_dirs',
%% dr_setup/2), or that the root holds (ccl_root/1: its usr/local/include, its headers' directories and a Darwin root's
%% frameworks). Clang says no warning in it, `#warning' and an error apart (dr_sys_word/2); the header is read as before, the
%% program's own where its path is no library's
ccl_sys_header(P) :- atom(P), ccl_sys_dirs(Ds), member(D, Ds), ( D = fw(D0) -> true ; D0 = D ), atom(D0), atom_concat(D0, '/', D1), sub_atom(P, 0, _, _, D1), !.
ccl_sys_dirs(Ds) :- ( nb_current('$ccl_sys_dirs', S), is_list(S) -> true ; S = [] ),
    ( ccl_root(R) -> atom_concat(R, '/usr/local/include', RL), ccl_sdk_dirs(Sd), ccl_root_frameworks(Fw), append([S, [RL|Sd], Fw], Ds) ; Ds = S ).
%% ... AND A SYSTEM HEADER'S PLACE (1.6.177): a header of a system directory, a header that the command's `--system-header-prefix'
%% names by the name that its #include writes, the command's last prefix of it deciding, `--no-system-header-prefix''s too (clang's
%% HeaderSearch::SystemHeaderPrefixes; ccl_sys_prefix/1), and the lines after a linemarker's flag 3 or a header's `#pragma GCC
%% system_header', up to the file's next marker (pp_sys_seg/3)
ccl_sys_place(P, _) :- ccl_sys_header(P), !.
ccl_sys_place(P, _) :- ccl_sys_prefix(P), !.
ccl_sys_place(P, L) :- ccl_sys_seg(P, L).
ccl_sys_seg(P, L) :- integer(L), nb_current('$pp_syssegs', Ys), Ys \== [], catch(absolute_file_name(P, A), _, fail), ( catch(pp_seg_top(T), _, fail) -> true ; T = none ),   % the unit's own marks: another unit of the command marked the header otherwise (1.6.177)
    once(( member(F-sseg(From, Sys, Top), Ys), ( T == none ; Top == T ), From =< L, catch(absolute_file_name(F, A0), _, fail), A0 == A )), Sys == yes.
ccl_sys_prefix(P) :- nb_current('$ccl_sysprefix', SPs), SPs \== [], nb_current('$pp_inc_written', Ws), catch(absolute_file_name(P, A), _, fail),
    member(A-N, Ws), !, findall(Y, ( member(Y-Pre, SPs), sub_atom(N, 0, _, _, Pre) ), Ys), last(Ys, yes).
%% the header through the preprocessor in the program file's mode: its includes read first and their macros made ready
%% (ccl_pp_prescan/1), then its run and the read of its tokens. A run is a generation of the macros (pp_reset/0), so the
%% header is read in its includer's prescan, before the includer's own run; the includer's configurations at its
%% includes, by its lines, are put back after it ('$pp_inc_cfgs', '$pp_cfg_lib'), however it ends.
%% THE INSTANCES THAT ITS PRESCAN MADE ARE NOBODY'S (0.293), as the program's file's are (0.261, ccl_read_file_/3): the
%% prescan reads each header that it includes for its macros, and the read of its tokens reads one that met an instance
%% again, in its place; the unit's instances as they were before the prescan are put back between the two. A header
%% that includes the header of a struct with a `vector<pt>' member found the instance made by the prescan's read, which
%% stands in no AST, and made no items: `vector_pt' was no type of the unit, and `p->pts' was `no_member(pts)' -- in
%% C++ since 0.268, and in C since this read is C's too (ccl_read_unit/3)
%% ITS #warning LINES ARE THE FILE'S RUN'S (0.298), which ran its directives (pp_own_text/1): the read puts the list back,
%% where a header read so said each twice
ccl_pp_own_parse(Path, unit(Is), Info) :-
    ( nb_current('$pp_warnings', W0) -> true ; W0 = [] ),
    ( nb_current('$pp_inc_cfgs', C0) -> true ; C0 = [] ), ( nb_current('$pp_cfg_lib', L0) -> true ; L0 = none ),
    ccl_global('$ccl_instances', I0, []), ccl_global('$ccl_inst_making', M0, []), ccl_global('$ccl_hoist', H0, []),
    ( nb_current('$pp_own_read', O0) -> true ; O0 = no ), ( nb_current('$ccl_cfgs_of', F0) -> true ; F0 = none ),
    (   catch(( ccl_pp_outer_run(Path, ( ccl_pp_prescan(Path), nb_setval('$pp_own_read', yes), ccl_pp_top_run(Path, [], Tokens, _), nb_setval('$pp_own_read', O0), \+ memberchk(tok(other, _, _), Tokens),
                ( nb_current('$pp_spliced', Sp) -> true ; Sp = [] ),   % the files whose text its run put in place (0.310)
                nb_setval('$ccl_instances', I0), nb_setval('$ccl_inst_making', M0), nb_setval('$ccl_hoist', H0), nb_setval('$ccl_cfgs_of', Path),
                ccl_with_file(Path, ( ccl_unit(Tokens, U0, Rest), ccl_rest_info(Rest, Info) )), ccl_with_spliced(Sp, U0, unit(Is)) )) ), E, true)   % its prescan and the read of its tokens in its run's depth (1.6.101)
    ->  R = ok ; R = failed ),
    nb_setval('$pp_inc_cfgs', C0), nb_setval('$pp_cfg_lib', L0), nb_setval('$pp_own_read', O0), nb_setval('$ccl_cfgs_of', F0), nb_setval('$pp_warnings', W0),
    ( nonvar(E) -> throw(E) ; R == ok ).

%% A READ THAT WROTE ITS HEADER'S SUMMARY AND AST IS NOTED FOR THE PROCESS (0.218), in a global as the units read here are: the
%% desugaring registers the header's items from that AST, as a served header's are (cpp_read_now_summarized/2)
ccl_note_read_wrote(Path, F) :- ccl_global('$ccl_read_wrote', L, []), ( memberchk(Path-F, L) -> true ; nb_setval('$ccl_read_wrote', [Path-F|L]) ).
%% a LIBRARY header's read is the library's, not the program's: the standard macros (format, print, println, clone)
%% are the program's global names and never fire inside it -- libc++'s <format> calls its own `format(c, ctx)'
%% (0.99); '$ccl_lib_unit' is read by ccl_unit, restored on success, failure and a throw
ccl_lib_unit(G) :-
    ccl_global('$ccl_lib_unit', Old, no), nb_setval('$ccl_lib_unit', yes),
    (   catch(G, E, ( nb_setval('$ccl_lib_unit', Old), throw(E) )) -> nb_setval('$ccl_lib_unit', Old)
    ;   nb_setval('$ccl_lib_unit', Old), fail ).
%% A LIBRARY HEADER IS READ FROM THE SEED (0.186): the templates and the function templates that the process noted before
%% -- the program's, another header's -- are set aside while the header is flattened and read, and put back after it with
%% the header's own as its summary notes them (ccl_items_templates/2), on success, failure and a throw. A header's read
%% depended on what the process had read before it: after <ranges> had noted `__move_impl', a static member function
%% template there, a later <string> read `__move_impl<_AlgPolicy>', move.h's class template, as an expression, and the
%% summary and the AST written by a cold build over several headers were not the library read's (0.185's nets against
%% 0.184's chain: 4 of 47 summaries over libc++ 18, 5 of 47 over 21). The includer of a header flattened in the process
%% now has what an includer served from its summary has.
%% THE NAMES OF ITS FREE FUNCTIONS DECLARED NOEXCEPT ARE THE HEADER'S OWN TOO (0.193): the read notes each in the set
%% `'$ccl_nxs'' (ccl_note_nx), which the program's own declarations fill; set aside like the templates, the set holds the
%% header's names after its read, which go to the LIBRARY's set `'$ccl_lnxs'' (ccl_lib_nothrow/1) and into the summary
%% (`nothrow(N)' lines, ccl_sum_write/4) through `'$ccl_hdr_nxs'', and the program's set is put back as it was: a
%% program's own `swap' is not noexcept because a header declares one so, and a header flattened in the process gives
%% what one served from its summary gives
ccl_seed_read(G, U) :-
    ccl_ensure_globals, ccl_set_list('$ccl_tmpls', Ts0), ccl_set_list('$ccl_ftmpls', Fs0), ccl_set_list('$ccl_nxs', Nx0),
    ccl_seed_template_names(Seed), ccl_templates_put(Seed), ccl_fn_templates_put([]), ccl_set_clear('$ccl_nxs'), nb_setval('$ccl_hdr_nxs', []), nb_setval('$ccl_hdr_nds', []),
    (   catch(G, E, ( ccl_templates_put(Ts0), ccl_fn_templates_put(Fs0), ccl_set_rebuild('$ccl_nxs', Nx0), throw(E) ))
    ->  ccl_templates_put(Ts0), ccl_fn_templates_put(Fs0), ccl_unit_templates_note(U),
        ccl_set_list('$ccl_nxs', NxH), ccl_set_rebuild('$ccl_nxs', Nx0), ccl_set_adds('$ccl_lnxs', NxH), nb_setval('$ccl_hdr_nxs', NxH)
    ;   ccl_templates_put(Ts0), ccl_fn_templates_put(Fs0), ccl_set_rebuild('$ccl_nxs', Nx0), fail ).
ccl_unit_templates_note(unit(Is)) :- !, ccl_items_templates(Is, Ns), ccl_note_templates(Ns).
ccl_unit_templates_note(_).

%% ---- the summary cache: a C++ library header, once ----------------------------
%% What a header contributes downstream is its declarations -- the names and
%% types the noter collects: functions and globals, typedefs, tags with their
%% members (method bodies dropped), enumerators, template names, type names --
%% not its text. So a flattened library header is summarized to ONE FILE,
%% ~/.cicilang/cpp/<name>-<fold>.sum, a term per line, keyed by the reader's
%% version and the time of every file the preprocessor pulled (a dep per
%% line, since a line past some tens of KB does not read back); the next run
%% loads the summary instead of preprocessing and reading forty thousand
%% lines. The include node is then
%% include(L, Spec, summary(File)), and every consumer of a unit -- the
%% parser's Env, the symbol table, the bulk noter, the driver's deps -- reads
%% the summary where it would have walked the unit. cocolog's store is not
%% involved: it cannot hold units this size (RULES.md's findings).
ccl_sum_dir(D) :- ( catch(os_env('HOME', H), _, fail) -> true ; H = '/tmp' ), atom_concat(H, '/.cicilang/cpp', D).
%% ... AND, FOR A HEADER OF A DIRECTORY THAT THE BUILD NAMES, PER SET OF THOSE DIRECTORIES, absolute and as given (1.6.192,
%% ccl_sum_dirs_key/2 over ccl_kb_dirs_key/2): `-isystem inc' in two directories names two <s.hpp>, and a header's own #include lines
%% are found by the directories -- <u.hpp> of one was served with another build's <o.hpp>. The toolchain's headers keep one summary
%% for every -I, whose deps tell a relative directory's file (ccl_deps_hold/1)
%% ... AND ONE READ FOR EVERY -D THAT IT DOES NOT ASK (1.6.196): a header whose summary under no -D stands holds the files that its read
%% took in, and where none of their texts holds a name of the command line as a word the read under those -D is that read, line for
%% line -- `-DNDEBUG' and `-DVERSION=2' each read <vector> again, and each set of them kept summaries of its own. A read made under
%% them is written as the plain one where that is so (ccl_sum_file_out/4)
ccl_sum_file(Path, F) :- nb_current('$pp_cmdline', L), L \== [], ir_hdr_lib_path(Path), !, ccl_sum_file_(Path, '', F0),
    ( ccl_sum_plain(Path, F0, L) -> F = F0 ; ccl_cmdline_key(CK), ccl_sum_file_(Path, CK, F) ).
ccl_sum_file(Path, F) :- ccl_cmdline_key(CK), ccl_sum_file_(Path, CK, F).
ccl_sum_plain(Path, _, L) :- atom_concat('$ccl_sp:', Path, G), nb_current(G, sp(L0, R)), L0 == L, !, R == yes.
ccl_sum_plain(Path, F0, L) :- exists_file(F0), ccl_sum_valid(F0), ccl_file_stamp(F0, St), ccl_cmdline_key(CK), ccl_sum_file_(Path, CK, F1), atom_concat(F1, '.use', U),
    (   catch(( read_file_to_codes(U, UCs), atom_codes(UA, UCs), term_to_atom(use(St0, R0), UA) ), _, fail), St0 == St -> R = R0   % ... the answer kept beside the summaries, under the plain one's stamp: the texts of <vector>'s 700 files are looked into once
    ;   ccl_sum_asks(F0, L, R), term_to_atom(use(St, R), RA), atom_codes(RA, RCs), ( catch(( ccl_sum_dir_ready, ccl_tmp_name(U, T), write_file_from_codes(T, RCs), rename_file(T, U) ), _, true) -> true ; true ) ),
    atom_concat('$ccl_sp:', Path, G), nb_setval(G, sp(L, R)), R == yes.
ccl_sum_asks(F0, L, R) :- ccl_sum_terms(F0, Terms), findall(P, ( member(dep(P0, _), Terms), ( P0 = at(_, P) -> true ; P = P0 ), atom(P) ), Ps),
    ( ccl_texts_free(Ps, L) -> R = yes ; R = no ).
ccl_sum_file_out(Path, Files, _, F) :- nb_current('$pp_cmdline', L), L \== [], ir_hdr_lib_path(Path), findall(P, ( member(P, Files), atom(P) ), Ps), ccl_texts_free([Path|Ps], L), !, ccl_sum_file_(Path, '', F), atom_concat('$ccl_sp:', Path, G), nb_setval(G, sp(L, yes)).
ccl_sum_file_out(_, _, F, F).
%% no text of the files holds a name of L as a word, each file looked into once a process
ccl_texts_free([], _).
ccl_texts_free([P|Ps], L) :- atom_concat('$ccl_tf:', P, G), ( nb_current(G, tf(L0, R)), L0 == L -> true ; ( read_file_to_codes(P, Cs), atom_codes(T, Cs), \+ ( member(N-_, L), pp_texts_ask([T], N) ) -> R = free ; R = asks ), nb_setval(G, tf(L, R)) ), R == free, ccl_texts_free(Ps, L).
ccl_sum_file_(Path, CK, F) :-
    ccl_sum_dir(D), ccl_sum_dirs_key(Path, DK), ccl_std(Std), ccl_target_key(TK), ccl_config_key(GK), ccl_ftm_tag(FK), atomic_list_concat([Path, '@', Std, CK, TK, GK, FK, DK], Keyed), atom_codes(Keyed, Cs), ccl_fold(Cs, 7, 131, S1), ccl_fold(Cs, 13, 137, S2),   % one summary per level, and per set of command-line macros (0.112): a header read under `-DNDEBUG' is another header
    ( sub_atom(Path, B, _, 0, Base), sub_atom(Path, B1, 1, _, '/'), B1 < B, \+ sub_atom(Base, _, _, _, '/') -> true ; Base = Path ),
    atomic_list_concat([D, '/', Base, '-', S1, '-', S2, '.sum'], F).
ccl_sum_dirs_key(Path, K) :- ccl_user_dirs(U), ( nb_current('$ccl_after_dirs', A) -> true ; A = [] ), ( member(D, U) ; member(D, A) ),
    ( D = fw(D0) -> true ; D0 = D ), ccl_dir_trim(D0, D1), atom_concat(D1, '/', D2), sub_atom(Path, 0, _, _, D2), !, ccl_kb_dirs_key(dirs, V), term_to_atom(V, K0), atom_concat('@', K0, K).
ccl_sum_dirs_key(_, '').
ccl_cmdline_key(K) :- ( nb_current('$pp_cmdline', L), L \== [] -> msort(L, L1), term_to_atom(L1, A), atom_concat('@', A, K) ; K = '' ).
%% ... AND A COMMAND LINE THAT HAS WORDS OF ITS OWN IS NO OTHER'S (1.6.218): `-DN(x)=1 -DN=2 -DM=1' was served the unit that `-DN=1 -UN -DN=2 -DM'
%% had kept, the same macros in the end, and its `'N' macro redefined' was not said; a read that says one is never kept
ccl_cmdline_said(K, K1) :- ( nb_current('$pp_cmdline_ops', Os), Os = [_, _|_], catch(pp_cmdline_walk(Os, [], [_|_]), _, fail) -> atom_concat(K, '@said', K1) ; K1 = K ).
%% ... AND PER MACHINE (0.161): a header read for another machine (`--target=') is read under its macros -- `__aarch64__',
%% `__CHAR_UNSIGNED__', the quad's `__LDBL_*' -- and this compiler's own `<limits.h>' and `<float.h>' have one path for every
%% machine, so a host's summary of one was VALID for a target's read (its deps unchanged) and served it the host's limits
ccl_target_key(K) :- ( nb_current('$ccl_target', target(A, O, T)), \+ ( catch(ccl_host_arch(A), _, fail), catch(ccl_host_os(O), _, fail) ) -> atom_concat('@', T, K0) ; K0 = '' ), ( ccl_root(R) -> atomic_list_concat([K0, '@root=', R], K) ; K = K0 ).   % ... and the root of its headers that the command names (1.6.174, ccl_root/1)
%% ... AND PER CONFIGURATION OF libc++ (0.191): a header read under -fno-rtti is read under other macros (`__cpp_rtti'
%% undefined), and its deps are the same files; the default configuration adds nothing, so its summaries keep their names
ccl_config_key(K) :- ( nb_current('$ccl_rtti', no) -> K1 = '@no-rtti' ; K1 = '' ), ( nb_current('$ccl_exceptions', no) -> K2 = '@no-exceptions' ; K2 = '' ), ( pp_opt_table(OT) -> atom_concat('@', OT, K3) ; K3 = '' ), ( pp_cpu_table(A, Kd, C) -> atomic_list_concat(['@', A, '-', Kd, '-', C], K4) ; K4 = '' ), ( nb_current('$ccl_cpu_flags', Fl), Fl \== [] -> term_to_atom(Fl, FA), atom_concat('@', FA, K5) ; K5 = '' ), ( nb_current('$ccl_fopts', Fo), Fo \== [] -> term_to_atom(Fo, FoA), atom_concat('@', FoA, K6) ; K6 = '' ), ( nb_current('$dr_wextra', yes) -> K7 = '@wx' ; K7 = '' ), ( nb_current('$san_libs', SL), SL \== none -> findall(SV, ( member(SK, ['$san_marks', '$san_fatal', '$san_trap', '$san_minimal']), nb_current(SK, SV) ), SVs), term_to_atom(SVs, SA), atom_concat('@san', SA, K8) ; K8 = '' ), ( nb_current('$dr_wacts', [_|_]), ccl_lang(c), findall(SG-SS, ( member(SG, ['implicit-int', 'implicit-function-declaration']), atomic_list_concat([' [-W', SG, ']'], SF), dr_err_state(SF, SS), SS \== error ), SGs), SGs \== [] -> term_to_atom(SGs, SGA), atom_concat('@', SGA, K9) ; K9 = '' ), atomic_list_concat([K1, K2, K3, K4, K5, K6, K7, K8, K9], K).   % ... and -fno-exceptions (0.193), and -O's and a CPU's macros (1.6.161, pp_opt_table/1, pp_cpu_table/3), and the -f flags' settings (1.6.214, ccl_fopt/2)
ccl_fold([], S, _, S).
ccl_fold([C|Cs], S0, M, S) :- S1 is (S0 * M + C) mod 2147483647, ccl_fold(Cs, S1, M, S).
ccl_sum_valid(F) :-
    exists_file(F), ccl_ast_file(F, A), exists_file(A),   % A SUMMARY IS VALID ONLY WITH ITS AST BESIDE IT (0.106): a hollow one, left by the lost-AST defect, refused every program over the header's templates until the cache was wiped by hand; now it is simply read again
    ccl_sum_terms(F, [sum(_, key(V, cpp(S)))|Terms]), ccl_reader_version(V), ccl_std(S), \+ memberchk(big(_), Terms),   % a long term whose clause file is gone: read the header again
    findall(P-T, member(dep(P, T), Terms), Deps), Deps \== [], ccl_deps_hold(Deps).
ccl_deps_hold([]).
ccl_deps_hold([I-T|Ds]) :- ( I = at(_, P) -> ccl_file_id(P, I1), I1 == I ; P = I ), T = st(T0, F), ccl_file_stamp(P, st(T1, F1)), T1 =:= T0, F1 == F, ccl_deps_hold(Ds).
ccl_sum_dir_ready :- ccl_sum_dir(D), atomic_list_concat(['mkdir -p \'', D, '\''], Mk), once(catch(proc_run(Mk, 10000, _, _), _, true)).
ccl_sum_write(F, Path, Files, unit(Is)) :-
    ccl_sum_dir_ready,
    ( memberchk(Path, Files) -> Fs = Files ; Fs = [Path|Files] ), ccl_dep_times(Fs, Deps), ccl_reader_version(V),
    nb_setval('$ccl_ntag_acc', []), ccl_collect_items(Is, Ds, [], Ts, [], Gs0, [], Es, []), nb_getval('$ccl_ntag_acc', NG), nb_setval('$ccl_ntag_acc', []), append(Gs0, NG, Gs),   % the records' own tags after the file's (1.6.214, ccl_collect_holder/5)
    ccl_items_typedefs(Is, Names0), ccl_tag_names(Gs, TagNames), append(Names0, TagNames, Names),
    ccl_items_templates(Is, Tmpls),
    ccl_std(S), ccl_sum_deps(Deps, T1), ccl_sum_decls(Ds, T2), ccl_sum_typedefs(Ts, T3), ccl_sum_tags(Gs, T4),   % a term per dep, per declaration ...: a line stays short
    ccl_sum_enums(Es, T5), ccl_sum_names(Names, T6), ccl_sum_tmpls(Tmpls, T7),
    ( nb_current('$ccl_hdr_nxs', Nxs) -> true ; Nxs = [] ), ccl_sum_nothrow(Nxs, T8),   % the header's free functions declared noexcept (0.193, ccl_seed_read/2)
    ccl_concat_codes([[sum(Path, key(V, cpp(S)))], T1, T2, T3, T4, T5, T6, T7, T8], Terms),
    ccl_pp_macros(Ms), ccl_sum_mnames(Ms, Out8), append(Out8, Ms, MTerms),   % the macros the run defined, for the user's file, beside it
    ccl_mac_file(F, M), ccl_tmp_name(M, MT), write_file_from_codes(MT, []), ccl_sum_chunks(MTerms, 100, MT), rename_file(MT, M),
    nb_setval('$ccl_sum_bigs', big(F, 0, [])),
    ccl_tmp_name(F, FT), write_file_from_codes(FT, []), ccl_sum_chunks(Terms, 100, FT),
    nb_getval('$ccl_sum_bigs', big(_, NB, Bigs)), nb_setval('$ccl_sum_bigs', none),
    ( NB > 0 -> ccl_big_file(F, BF), reverse(Bigs, Bigs1), ccl_write_whole(BF, Bigs1) ; true ),
    rename_file(FT, F), ccl_sum_forget(F).   % the .sum last, and whole (a rename): a truncated one must never read as valid
%% a file written through a temporary name and renamed into place, so a run killed mid-write leaves the old file or none;
%% its text the atoms Parts
ccl_write_whole(F, Parts) :- ccl_tmp_name(F, T), write_file_from_codes(T, []), ccl_append_parts(T, Parts), rename_file(T, F).
%% THE TEMPORARY NAME IS THE WRITER'S OWN (0.188): `F.tmp' and the process's id, so two processes that write one header's
%% summary at once -- two builds, or a build's processes for its cold headers (ccl_cold_headers_read/2) -- each write a
%% file of their own and rename it whole; under one name their appends were interleaved, and the rename took the mix
ccl_tmp_name(F, T) :- ( catch(os_pid(P), _, fail) -> true ; P = 0 ), atomic_list_concat([F, '.tmp', P], T).
%% THE PARTS OF A TEXT, ATOMS, APPENDED TO THE FILE F (0.188): consecutive parts joined up to 16,000 characters, a longer
%% part as its codes. append_file_from_codes/2 copies an atom through a buffer of 64 KB and raises a type error past it
%% (cocolog's lib/files.cicili, `char txt [65536]'), and a character takes at most four bytes; a code list has no bound.
ccl_append_parts(_, []) :- !.
ccl_append_parts(F, Ps) :- ccl_parts_batch(Ps, 0, B, Rest),
    ( B == [] -> Rest = [P|Rest1], atom_codes(P, Cs), append_file_from_codes(F, Cs) ; atomic_list_concat(B, A), append_file_from_codes(F, A), Rest1 = Rest ),
    ccl_append_parts(F, Rest1).
ccl_parts_batch([P|Ps], N0, [P|B], Rest) :- atom_length(P, K), N is N0 + K, N =< 16000, !, ccl_parts_batch(Ps, N, B, Rest).
ccl_parts_batch(Ps, _, [], Ps).
%% THE AST BESIDE THE SUMMARY: the flattened header's named items, one clause each -- '$cpp_hdr_ast'(Name, Item) in
%% <name>-<fold>.ast.pl -- consulted by the desugaring when the include is served from the summary, so a program that
%% instantiates a library template needs no second flatten (two minutes for <vector>): what the summary keeps for the
%% parser and the tables, this keeps for the templates. A clause file, not a term a line: ensure_loaded/1 takes a
%% two-megabyte clause in a fraction of a second under --local, where term_to_atom/2 fails past tens of KB a line
%% (cicilang++ never runs over a store, where such a clause would be refused). The names are the desugaring's index
%% names (cpp_index_name/2); an item with none is never asked for by name and is left out.
ccl_ast_file(F, A) :- atom_length(F, N), N1 is N - 4, sub_atom(F, 0, N1, 4, B), atom_concat(B, '.ast.pl', A).
ccl_ast_write(F, unit(Is)) :- ccl_ast_file(F, A), ccl_flat_items([], Is, Flat), cpp_ns_tables, cpp_ns_quals(Flat, Qs),
    ccl_ast_head(H), ccl_tmp_name(A, T), write_file_from_codes(T, H), ccl_ast_chunks(Flat, Qs, 100, T), ccl_ast_nds(T), rename_file(T, A).
%% ... and its functions of `nodiscard' (1.6.214, ccl_lib_nd_note/2)
ccl_ast_nds(T) :- ( nb_current('$ccl_hdr_nds', L0), L0 \== [] -> sort(L0, L), findall(A, ( member(nd(N, C, K), L), term_to_atom('$cpp_hdr_nd'(N, C, K), A0), atom_concat(A0, '.\n', A) ), As), ccl_append_parts(T, As) ; true ).
%% THE FILE DECLARES ITS TWO PREDICATES DISCONTIGUOUS (1.6.21): an item's clause and its path's stand side by side, and
%% cocolog 3.67.0's loads say what the style check leaves on -- `Clauses of $cpp_hdr_ast_ns/2 are not together in the
%% source-file', a warning a pair, every time a build loaded a summary's AST (cpp_load_ast/1), which the driver's
%% diagnostics kept from the user and a query's load printed
ccl_ast_head(H) :- atom_codes(':- discontiguous(\'$cpp_hdr_ast\'/2).\n:- discontiguous(\'$cpp_hdr_ast_ns\'/2).\n:- discontiguous(\'$cpp_hdr_plain\'/3).\n:- discontiguous(\'$cpp_hdr_nd\'/3).\n', H).
%% THE TEXT IS BUILT A HUNDRED ITEMS AT A TIME, each chunk inside \+ \+: cocolog reclaims the heap on backtracking only,
%% and term_to_atom over three thousand items in one deterministic run held a gigabyte of intermediates beside the two
%% megabytes of text it was making (the cold read of <iostream>: 2598 MB). A CHUNK'S TEXT IS THE ATOMS term_to_atom/2
%% MAKES, APPENDED TO THE FILE (0.188; ccl_append_parts/2), where each was turned into codes and the codes appended over
%% and over on their way to the file -- 26 million steps of append/3 in a cold read of <thread>, most of them the text
%% of its AST and its summary. The temporary name is renamed into place at the end.
ccl_ast_chunks([], _, _, _) :- !.
ccl_ast_chunks(Is, Qs, K, T) :-
    ccl_ast_take(K, Is, Some, Rest),
    \+ \+ ( ccl_ast_lines(Some, Qs, Parts), ccl_append_parts(T, Parts) ),
    ccl_ast_chunks(Rest, Qs, K, T).
ccl_ast_take(0, Is, [], Is) :- !.
ccl_ast_take(_, [], [], []) :- !.
ccl_ast_take(K, [I|Is], [I|Some], Rest) :- K1 is K - 1, ccl_ast_take(K1, Is, Some, Rest).
%% the write is allowed to fail -- the header is read again next run -- but never SILENTLY: <iostream>'s AST was
%% the stale one of an older read for as long as ccl_flat_items failed on it, and nothing said so
ccl_ast_trace(T) :- once(catch(cpp_trace(T), _, true)).
%% each item with the NAMESPACE PATH it stood in, since a name the header only declares is called by its
%% mangled symbol and a summary-served run must know the same path the index knew (cpp_mangled_name/3)
ccl_flat_items(Path, Is, Flat) :- ccl_flat_items_(Path, Is, F0), ccl_flat_quals(F0, Flat).
ccl_flat_items_(_, [], []).
ccl_flat_items_(Path, [namespace(_, N, Js)|Is], Flat) :- !, ( atom(N), N \== anon, Path \== c -> append(Path, [N], P1) ; N = inline(_), Path \== c -> append(Path, [N], P1) ; P1 = Path ),   % an inline namespace's segment is `inline(N)' (0.100): in the mangler's path, out of the collision key
    ccl_flat_items_(P1, Js, F1), ccl_flat_items_(Path, Is, F2), append(F1, F2, Flat).
ccl_flat_items_(Path, [extern_c(_, Js)|Is], Flat) :- !, ccl_flat_items_(c, Js, F1), ccl_flat_items_(Path, Is, F2), append(F1, F2, Flat).
ccl_flat_items_(Path, [I|Is], [in(Path, I)|Flat]) :- ccl_flat_items_(Path, Is, Flat).
%% AN ITEM DECLARED BY A NAME QUALIFIED WITH A NAMESPACE BELONGS TO THAT NAMESPACE ([namespace.memdef]/2): libc++
%% defines `template <class _CharT> inline constexpr bool __format::__enable_insertable<basic_string<_CharT>> = true;'
%% in namespace std, and taken for std's own `__enable_insertable' it collided with __format's -- the primary was
%% keyed `__format.__enable_insertable', the specialization belonged to nothing, no string was insertable and
%% std::format wrote into a `__writer_container<void>' (test/cpp/run/qualspec.cpp). Only a qualifier whose every
%% segment is a namespace of the same items counts: `ios_base::flags' defined out of its class stays where it is.
ccl_flat_quals(F0, F) :- findall(S, ( member(in(P, _), F0), P \== c, member(S, P), atom(S) ), Ns0), sort(Ns0, Ns),
    ( Ns == [] -> F = F0 ; ccl_flat_quals_(F0, Ns, F) ).
ccl_flat_quals_([], _, []).
ccl_flat_quals_([in(P, I)|Fs], Ns, [in(P1, I)|Gs]) :- ccl_item_ns_path(P, I, Ns, P1), ccl_flat_quals_(Fs, Ns, Gs).
ccl_item_ns_path(P, I, Ns, P1) :- P \== c, ccl_item_ns_qual(I, Q), Q = [_|_], forall(member(S, Q), ( atom(S), memberchk(S, Ns) )), !, append(P, Q, P1).
ccl_item_ns_path(P, _, _, P).
ccl_item_ns_qual(template(_, _, I), Q) :- !, ccl_item_ns_qual(I, Q).
ccl_item_ns_qual(declare(_, base(_, [class(_, scoped(Q, _), _, _)])), Q).
ccl_item_ns_qual(declare(_, base(_, [struct(scoped(Q, _), _)])), Q).
ccl_item_ns_qual(declaration(_, _, _, [var(scoped(Q, _), _, _)]), Q).
ccl_item_ns_qual(function(_, _, _, scoped(Q, _), _, _, _), Q).
ccl_ast_lines([], _, []).
ccl_ast_lines([in(Path, I)|Is], Qs, Out) :-
    (   catch(cpp_index_name(I, N), _, fail)
    ->  cpp_index_key(Qs, Path, N, Key0),                                   % the same qualified key the index gives a deeper namespace's item (cpp_ns_quals)
        ( Key0 == N -> Key = N, I0 = I ; cpp_qualify_item(N, Key0, I, Iq) -> Key = Key0, I0 = Iq ; Key = N, I0 = I ),
        cpp_qualify_body(Qs, Path, I0, I1),                                     % the deeper namespace's bare uses of a colliding name go to its key (0.100)
        ccl_float_freeze(I1, I2), ccl_ast_clause('$cpp_hdr_ast'(Key, I2), Out, O1), ccl_ast_clause('$cpp_hdr_ast_ns'(Key, Path), O1, O1a),   % a float kept exactly (0.132)
        ( ccl_plain_item(I, N, PL, PF) -> ccl_ast_clause('$cpp_hdr_plain'(Key, PL, PF), O1a, O2) ; O1a = O2 )   % a function that is not constexpr (1.6.196)
    ;   catch(cpp_enum_ns_name(I, EN), _, fail) -> ccl_ast_clause('$cpp_hdr_ast_ns'(EN, Path), Out, O2)   % a header's enum, its namespace path alone (0.112)
    ;   catch(cpp_keyed_typedef_item(Qs, Path, I, Key, I1), _, fail) -> ccl_float_freeze(I1, I2), ccl_ast_clause('$cpp_hdr_ast'(Key, I2), Out, O1), ccl_ast_clause('$cpp_hdr_ast_ns'(Key, Path), O1, O2)   % a keyed namespace-scope typedef, as the index has it (0.201)
    ;   catch(cpp_fwd_class_item(I, FN), _, fail) -> ccl_ast_clause('$cpp_hdr_ast_ns'(FN, Path), Out, O2)   % a class declared and never defined, its namespace path alone (0.201)
    ;   Out = O2 ),
    ccl_ast_lines(Is, Qs, O2).
ccl_ast_clause(T, [A, '.\n'|O], O) :- term_to_atom(T, A).
ccl_plain_item(template(_, _, I), N, L, F) :- !, ccl_plain_item(I, N, L, F).
ccl_plain_item(function(L, _, _, N, _, _, _), N, L, F) :- atom(N), catch('$ccl_fnword'(L, N, lib(F), plain), _, fail), !.   % (a process that read no function yet has no table: <cstring> read alone wrote no summary, 1.6.218)
ccl_sum_mnames([], []) :- !.
ccl_sum_mnames(Ms, [mnames(Ns)|Out]) :- ccl_sum_mnames_(Ms, 100, Ns, Rest), ccl_sum_mnames(Rest, Out).
ccl_sum_mnames_([], _, [], []) :- !.
ccl_sum_mnames_(Ms, 0, [], Ms) :- !.
ccl_sum_mnames_([macro(N, _, _)|Ms], K, [N|Ns], Rest) :- K1 is K - 1, ccl_sum_mnames_(Ms, K1, Ns, Rest).
%% EACH SECTION IS A LIST OF TERMS, and the text is made of them all at the end, a hundred at a time (below):
%% the codes were built term by term and appended, and cocolog reclaims nothing a deterministic run makes
ccl_sum_deps([], []).
ccl_sum_deps([P-T|Ds], [dep(P, T)|Out]) :- ccl_sum_deps(Ds, Out).
ccl_sum_decls([], []).
ccl_sum_decls([N-T|Ds], [decl(N, T)|Out]) :- ccl_sum_decls(Ds, Out).
ccl_sum_typedefs([], []).
ccl_sum_typedefs([N-T|Ds], [typedef(N, T)|Out]) :- ccl_sum_typedefs(Ds, Out).
ccl_sum_tags([], []).
ccl_sum_tags([Tag-Ms|Gs], [tag(Tag, Ms1)|Out]) :- ccl_sum_slim(Ms, Ms1), ccl_sum_tags(Gs, Out).
ccl_sum_enums([], []).
ccl_sum_enums([N-V|Es], [enum(N, V)|Out]) :- ccl_sum_enums(Es, Out).
ccl_sum_names([], []).
ccl_sum_names([N|Ns], [tname(N)|Out]) :- ccl_sum_names(Ns, Out).
ccl_sum_tmpls([], []).
ccl_sum_tmpls([fn(N)|Ns], [ftemplate(N)|Out]) :- !, ccl_sum_tmpls(Ns, Out).
ccl_sum_tmpls([N|Ns], [template(N)|Out]) :- ccl_sum_tmpls(Ns, Out).
ccl_sum_nothrow([], []).
ccl_sum_nothrow([N|Ns], [nothrow(N)|Out]) :- ccl_sum_nothrow(Ns, Out).
%% the terms' text, a hundred terms at a time inside \+ \+, each chunk's atoms appended to the file F (ccl_append_parts/2),
%% as the AST beside it is written (ccl_ast_chunks)
ccl_sum_chunks([], _, _) :- !.
ccl_sum_chunks(Ts, K, F) :-
    ccl_ast_take(K, Ts, Some, Rest),
    \+ \+ ( ccl_sum_terms_out(Some, Parts), ccl_append_parts(F, Parts) ),
    ccl_sum_chunks(Rest, K, F).
%% a class's members without their bodies: what a type needs of them
ccl_sum_slim(none, none) :- !.
ccl_sum_slim([], []).
ccl_sum_slim([method(L, Q, R, N, Ps, V, _)|Ms], [method(L, Q, R, N, Ps, V, none)|Ms1]) :- !, ccl_sum_slim(Ms, Ms1).
ccl_sum_slim([ctor(L, Q, Ps, _, _)|Ms], [ctor(L, Q, Ps, [], none)|Ms1]) :- !, ccl_sum_slim(Ms, Ms1).
ccl_sum_slim([dtor(L, Q, _)|Ms], [dtor(L, Q, none)|Ms1]) :- !, ccl_sum_slim(Ms, Ms1).
ccl_sum_slim([template(L, Ps, M)|Ms], [template(L, Ps, M1)|Ms1]) :- !, ccl_sum_slim([M], [M1]), ccl_sum_slim(Ms, Ms1).
ccl_sum_slim([M|Ms], [M|Ms1]) :- ccl_sum_slim(Ms, Ms1).
ccl_sum_terms_out([], []).
ccl_sum_terms_out([T0|Ts], [L, '.\n'|Out]) :- ccl_float_freeze(T0, T), term_to_atom(T, A), ccl_sum_line(T, A, L), ccl_sum_terms_out(Ts, Out).   % a float kept exactly (0.132)
%% A TERM TOO LONG FOR A LINE goes to the clause file beside the summary, <name>-<fold>.big.pl, as
%% '$ccl_sum_big'(F, I, T), and its line is `big(I)' (0.112): term_to_atom/2 READS through an 8 KB buffer in cocolog
%% (`char buf [8192]' in coco_b_term_to_atom, the neighbour's), so the `tag(...)' lines of libc++'s large classes --
%% basic_string 56 KB, tuple, vector, pair: twelve lines of <vector>'s summary -- were written whole and dropped
%% SILENTLY at the read, and a summary-served run's tag table lacked them. ensure_loaded/1 has no such limit (the AST
%% beside the summary is read so). Only while a .sum is written (`'$ccl_sum_bigs''); the .mac's lines stay as they were.
%% The clauses of the big terms are kept as atoms, the newest first, and joined when the summary is done. The 8 KB read
%% has been gone since cocolog 1.10.6 (`term_to_atom/2 take text of any length'); the clause file stays, as the store's
%% form, and since 0.259 it is read as text, a clause at a time (ccl_big_terms/2), never loaded.
ccl_sum_line(T, A, L) :- atom_length(A, N), N > 8000, nb_current('$ccl_sum_bigs', big(F, I, Bs)), !,
    term_to_atom('$ccl_sum_big'(F, I, T), C), I1 is I + 1, nb_setval('$ccl_sum_bigs', big(F, I1, ['.\n', C|Bs])), term_to_atom(big(I), L).
ccl_sum_line(_, A, A).
ccl_big_file(F, B) :- atom_length(F, N), N1 is N - 4, sub_atom(F, 0, N1, 4, Base), atom_concat(Base, '.big.pl', B).
ccl_concat_codes([], []).
ccl_concat_codes([C|Cs], Out) :- ccl_concat_codes(Cs, O2), append(C, O2, Out).
ccl_tag_names([], []).
ccl_tag_names([Tag-_|Gs], Ns) :- ccl_tag_names(Gs, Ns1), ( atom(Tag), Tag \== anon -> Ns = [Tag|Ns1] ; Ns = Ns1 ).
ccl_items_templates([], []).
ccl_items_templates([template(_, _, I)|Is], Ns) :- !, ccl_items_templates(Is, Ns1),
    (   ccl_template_name(I, N), atom(N) -> ( ( I = function(_, _, _, _, _, _, _) ; I = declaration(_, _, _, _) ) -> Ns = [fn(N)|Ns1] ; Ns = [N|Ns1] )   % fn(N): a function or variable template, no type
    ;   Ns = Ns1 ).
ccl_items_templates([namespace(_, _, Js)|Is], Ns) :- !, ccl_items_templates(Js, N1), ccl_items_templates(Is, N2), append(N1, N2, Ns).
ccl_items_templates([extern_c(_, Js)|Is], Ns) :- !, ccl_items_templates(Js, N1), ccl_items_templates(Is, N2), append(N1, N2, Ns).
ccl_items_templates([_|Is], Ns) :- ccl_items_templates(Is, Ns).
%% the files the preprocessor pulled, each with its time; a relative path as at(Abs, Path) (1.6.192, ccl_file_id/2)
ccl_dep_times([], []).
ccl_dep_times([F|Fs], Ds) :- ccl_dep_times(Fs, Ds1), ( ccl_file_stamp(F, T) -> ccl_file_id(F, I), Ds = [I-T|Ds1] ; Ds = Ds1 ).
%% reading a summary: its terms, one per line; the four tables' lists. Parsed
%% ONCE per process (`'$ccl_sum:<F>'`): every consumer of an include --
%% the validity check, the Env, the symbol table, the bulk rebuild, the
%% driver's deps -- asks for the same terms, and a 600-line summary costs
%% 0.15 s to parse (the lines split by atomic_list_concat/3: ccl_split/3 on
%% the codes took 0.26 s by itself)
ccl_sum_terms(F, Terms) :-
    atom_concat('$ccl_sum:', F, K),
    (   nb_current(K, T0), T0 \== none -> Terms = T0
    ;   read_file_to_codes(F, Codes), atom_codes(A, Codes), atomic_list_concat(Lines, '\n', A), ccl_sum_lines(Lines, Terms0),
        ccl_sum_bigs_in(F, Terms0, Terms1), ccl_float_thaw_list(Terms1, Terms), nb_setval(K, Terms) ).
%% the long terms back from the clause file beside the summary, READ AS TEXT, a clause at a time, none of them put in the
%% database (0.259): ensure_loaded/1 put them there, keyed by the summary's full path, and cocolog never reads again a
%% file it has loaded -- so a ~/.cicilang moved to another path matched none of them (absbase.cpp's four headers with a
%% long term read by processes of their own, `0 summaries written', then each read again in the build's process: 94 s,
%% 22 s over a fresh store), and a summary written again in the process (its header's child, ccl_cold_headers_read/2)
%% was served with the long terms of the summary the process had read before it. A `big(I)' with no clause behind it
%% stays, and makes the summary invalid (ccl_sum_valid), so the header is read again rather than served short
ccl_sum_bigs_in(F, Ts0, Ts) :- memberchk(big(_), Ts0), !, ccl_big_file(F, B), ( exists_file(B) -> ccl_big_terms(B, Bigs) ; Bigs = [] ), ccl_sum_bigs_(Ts0, Bigs, Ts).
ccl_sum_bigs_in(_, Ts, Ts).
ccl_sum_bigs_([], _, []).
ccl_sum_bigs_([big(I)|Ts0], Bigs, [T|Ts]) :- memberchk(I-T0, Bigs), !, T = T0, ccl_sum_bigs_(Ts0, Bigs, Ts).
ccl_sum_bigs_([T|Ts0], Bigs, [T|Ts]) :- ccl_sum_bigs_(Ts0, Bigs, Ts).
%% a clause file's long terms, I-T for each '$ccl_sum_big'(_, I, T) in it: the clauses split at their full stops (a line
%% end in a quoted atom is written `\n', so none is inside a clause), each read by term_to_atom/2 into a fresh term (it
%% compares a bound one), which takes a text of any length since cocolog 1.10.6; a clause that does not read is none
ccl_big_terms(B, Bigs) :- read_file_to_codes(B, Cs), atom_codes(A, Cs), atomic_list_concat(Cls, '.\n', A), ccl_big_terms_(Cls, Bigs).
ccl_big_terms_([], []).
ccl_big_terms_([C|Cs], Bigs) :- ( C \== '', catch(term_to_atom(X, C), _, fail), X = '$ccl_sum_big'(_, I, T) -> Bigs = [I-T|Bigs1] ; Bigs = Bigs1 ), ccl_big_terms_(Cs, Bigs1).
ccl_sum_forget(F) :- atom_concat('$ccl_sum:', F, K), nb_setval(K, none), ccl_nm_open('$ccl_sumload:').
ccl_sum_lines([], []).
ccl_sum_lines([L|Ls], Ts) :-                                                  % every position bound: a free one enumerates, 0.7 ms a line
    (   L == '' -> Ts = Ts1
    ;   atom_length(L, N), N1 is N - 1, sub_atom(L, N1, 1, 0, '.'), sub_atom(L, 0, N1, 1, A), catch(term_to_atom(T, A), _, fail) -> Ts = [T|Ts1]
    ;   Ts = Ts1 ),
    ccl_sum_lines(Ls, Ts1).
%% the macros beside the summary, <name>-<fold>.mac: the names by the hundred
%% (mnames lines, parsed), then a line per macro AS WRITTEN, parsed on its
%% first use -- 1200 come with <stdio.h>, 30 us each to parse, a file uses a
%% dozen. Read: the lines split, the mnames taken off the front, the rest raw.
ccl_mac_file(F, M) :- atom_length(F, N), N1 is N - 4, sub_atom(F, 0, N1, 4, B), atom_concat(B, '.mac', M).
ccl_mac_lines(M, Names, Raws) :-
    read_file_to_codes(M, Codes), atom_codes(A, Codes), atomic_list_concat(Lines, '\n', A),
    ccl_mac_names(Lines, Names, Raws0), ( append(Raws, [''], Raws0) -> true ; Raws = Raws0 ).
ccl_mac_names([L|Ls], Names, Raws) :-
    atom_length(L, N), N1 is N - 1, sub_atom(L, 0, 7, _, 'mnames('), sub_atom(L, 0, N1, 1, A), catch(term_to_atom(T, A), _, fail), T = mnames(Ns), !,   % a fresh T: term_to_atom compares a bound one
    ccl_mac_names(Ls, Names1, Raws), append(Ns, Names1, Names).
ccl_mac_names(Ls, [], Ls).
%% a summary's four tables, its templates and its names, split once per process
ccl_sum_load(F, D, T, G, E, Tmpls, Names) :-
    ccl_cached_named('$ccl_sumload:', F, sum(D, T, G, E, Tmpls, Names), ccl_sum_load_nocache(F, D, T, G, E, Tmpls, Names)).
ccl_sum_load_nocache(F, D, T, G, E, Tmpls, Names) :-
    ccl_sum_terms(F, Terms),
    findall(N-Ty, member(decl(N, Ty), Terms), D), findall(N-Ty, member(typedef(N, Ty), Terms), T),
    findall(Tag-Ms, member(tag(Tag, Ms), Terms), G), findall(N-V, member(enum(N, V), Terms), E),
    findall(N, member(template(N), Terms), Tmpls0), findall(fn(N), member(ftemplate(N), Terms), Tmpls1), findall(nx(N), member(nothrow(N), Terms), Tmpls2),
    append(Tmpls1, Tmpls2, Tmpls12), append(Tmpls0, Tmpls12, Tmpls),   % the names noted with the templates: nx(N) a free function declared noexcept (0.193)
    findall(N, member(tname(N), Terms), Names).
%% a summary in the symbol table, as ccl_items_note puts a unit there
ccl_sum_note(F) :-
    ccl_sum_load(F, D, T, G, E, Tmpls, Names),
    ccl_scope_add(D),
    ccl_tab_add('$ccl_typedefs', T),
    ccl_tab_add('$ccl_tags', G), ccl_tables_changed,
    ccl_en_add(E),
    ccl_note_templates(Tmpls), ccl_add_envs(Names).
%% a summary's names into the sets of templates and of the Env, the new ones logged (ccl_env_log/1; until 0.187 a list
%% beside each set took them in ONE read and one write: one at a time, every addition had copied the whole list,
%% 190 names against 500 -- 15 ms of every rebuild of the symbol table)
ccl_note_templates(Ns0) :- ccl_split_fn_templates(Ns0, Ns, Fns, Nxs),
    ccl_set_adds('$ccl_tmpls', Ns), ccl_set_adds('$ccl_ftmpls', Fns), ccl_set_adds('$ccl_lnxs', Nxs).
ccl_split_fn_templates([], [], [], []).
ccl_split_fn_templates([fn(N)|Ns], [N|Ps], [N|Fs], Xs) :- !, ccl_split_fn_templates(Ns, Ps, Fs, Xs).
ccl_split_fn_templates([nx(N)|Ns], Ps, Fs, [N|Xs]) :- !, ccl_split_fn_templates(Ns, Ps, Fs, Xs).   % a free function the header declares noexcept (0.193)
ccl_split_fn_templates([N|Ns], [N|Ps], Fs, Xs) :- ccl_split_fn_templates(Ns, Ps, Fs, Xs).
ccl_add_envs(Ns) :- ccl_set_new(Ns, '$ccl_envs', New), ccl_env_log(New).
%% the names not in the set yet, added to it as they are found (a duplicate among them counted once)
ccl_set_new([], _, []).
ccl_set_new([N|Ns], Set, New) :- ( ccl_set_add_new(Set, N) -> New = [N|New1] ; New = New1 ), ccl_set_new(Ns, Set, New1).
%% a template head's parameters that it added to the env: those among the names logged since its mark (ccl_env_since/2)
ccl_new_names([], _, []).
ccl_new_names([N|Ns], Added, New) :- ( atom(N), memberchk(N, Added) -> New = [N|New1] ; New = New1 ), ccl_new_names(Ns, Added, New1).
ccl_partial(U, whole, U) :- !.
ccl_partial(U, stopped(L, near(F)), partial(U, line(L), near(F))).
ccl_parse_file(Path, unit(Is), Info) :-
    pp_read_text(Path, Codes),
    ccl_tokens(Codes, Tokens, RestCodes),
    ( RestCodes == [] -> true ; throw(lexical(Path)) ),
    ccl_with_file(Path, ( ccl_unit(Tokens, unit(Is), Rest), ccl_rest_info(Rest, Info) )).
ccl_rest_info([], whole) :- !.
ccl_rest_info([tok(_, _, L)|_], stopped(L, near(F))) :- ccl_farthest(F).
%% THE PROGRAM'S OWN HEADER'S RUN COUNTS FROM ITS INCLUDER (1.6.97): around the run of a header of the program's, not the file compiled,
%% `$pp_own_outer' holds o(Base, Depth) -- the file compiled, `none' for the source file's name, and one more than the run that holds
%% it -- which `__INCLUDE_LEVEL__' and `__BASE_FILE__' read (pp_own_outer/2); every other run sees none. The reads of an own header's
%% prescan and of its tokens are in its run's depth too (1.6.101): the reader reads each header that it includes apart, a header of the
%% program's in a run of its own -- each in C++, one whose text a raw read is not in C --, first in the prescan, and its
%% `__INCLUDE_LEVEL__' was 1 where clang's is 2
ccl_pp_outer_run(Path, G) :- ( nb_current('$pp_spliced', Sp0) -> true ; Sp0 = [] ), ccl_pp_outer_run_(Path, G, R), nb_setval('$pp_spliced', Sp0), ( R = threw(E) -> throw(E) ; R == ok ).   % a run in a run keeps the outer one's files and looks (1.6.193)
ccl_pp_outer_run_(Path, G, R) :- ( catch(ccl_pp_outer_run_in(Path, G), E, true) -> ( nonvar(E) -> R = threw(E) ; R = ok ) ; R = failed ).
ccl_pp_outer_run_in(Path, G) :- ( nb_current('$pp_own_outer', X0) -> true ; X0 = none ),
    ( ccl_own_header(Path), \+ nb_current('$ccl_src_file', Path) -> ( X0 = o(B0, D0) -> D1 is D0 + 1 ; B0 = none, D1 = 1 ), nb_setval('$pp_own_outer', o(B0, D1)) ; nb_setval('$pp_own_outer', none) ),
    ( catch(G, E, ( nb_setval('$pp_own_outer', X0), throw(E) )) -> nb_setval('$pp_own_outer', X0) ; nb_setval('$pp_own_outer', X0), fail ).

%% the file through the preprocessor (library(ccl_pp)): its directives run,
%% its includes pulled in, its macros expanded -- one token stream, read by
%% the same grammar; Files are every file it pulled, the includer first
ccl_pp_parse(Path, unit(Is), Info, Files) :-
    catch(ccl_pp_outer_run(Path, ( nb_setval('$pp_spliced', []), ccl_pp_file(Path, Tokens, Files), nb_getval('$pp_spliced', Looks) )), pp_error(PL, PM), throw(error(pp_error(PM), here(Path, PL)))),   % a header's #embed of nothing
    ( nb_current('$pp_fsegs', FN), integer(FN) -> ccl_log_back('$pp_fsegs', Segs) ; Segs = [] ),
    ( member(RF, Files), ccl_intrin_path(RF) -> ccl_need_tokens(Tokens, TokensN), ccl_lazy_note ; TokensN = Tokens ),   % clang's intrinsics: those that the program names (1.6.214)
    ccl_flat_read(ccl_with_file(Path, ( ccl_unit(TokensN, U0, Rest), ccl_rest_info(Rest, Info) ))), ccl_flat_stop_note(Path, TokensN, Rest, Segs, U0, U1),
    ( ccl_own_header(Path) -> findall(F, ( member(F, Files), F \== Path, ccl_own_header(F) ), Own0) ; Own0 = [] ), append(Own0, Looks, Own), ccl_with_spliced(Own, U1, unit(Is)).   % ... and what it embedded and looked for (1.6.193)
%% ... AND THE FILE WHERE IT STOPPED (1.6.189; pp_fseg_at/1): the item '$flat_stop'(File) of a read that did not read whole, the file
%% whose stretch of the run's tokens holds the first token of the item that the read did not take, for the stop's words
%% (dr_flat_stop_file/5); the store keeps it with the unit, and no pass meets it, since such a read stops the build
ccl_flat_stop_note(Path, Tokens, Rest, Segs, unit(Is), unit(Is1)) :- Rest = [_|_], Segs \== [], length(Tokens, NT), length(Rest, NR), I is NT - NR, member(N-F, Segs), N =< I, !,
    ( atom(F), F \== Path -> append(Is, ['$flat_stop'(F)], Is1) ; Is1 = Is ).
ccl_flat_stop_note(_, _, _, _, U, U).
%% A FLATTENED READ (1.6.8): the text of each header that its run included stands under the read's own file -- glibc's
%% `register_t' of mode word, from <sys/types.h>, in a read of the program's header `tvhdr2.h' -- so a rule of the
%% program's own text that the read's file cannot tell from a library's asks '$ccl_flat' (ccl_mode_here/0)
ccl_flat_read(G) :- ( nb_current('$ccl_flat', F0) -> true ; F0 = no ), nb_setval('$ccl_flat', yes),
    (   catch(G, E, ( nb_setval('$ccl_flat', F0), throw(E) )) -> nb_setval('$ccl_flat', F0) ; nb_setval('$ccl_flat', F0), fail ).
%% A UNIT NAMES THE FILES WHOSE TEXT ITS RUN PUT IN PLACE (0.310): '$spliced_files'(Paths), before the '$expansions' item
%% that the driver takes last, so that the store's deps (ccl_kb_flatten/4) and the kept IR's (dr_items_deps/2) name each
%% file by its time -- an #include inside an item of the top run (pp_splice_include/4), and each of the program's own
%% files that a standalone read of its own header pulled, which no include item of its unit names: a change of the
%% header that it included served the unit kept before it
ccl_with_spliced([], U, U) :- !.
ccl_with_spliced(Ps0, unit(Is), unit(Is1)) :- reverse(Ps0, Ps),
    ( append(Pre, ['$expansions'(Es)], Is) -> append(Pre, ['$spliced_files'(Ps), '$expansions'(Es)], Is1) ; append(Is, ['$spliced_files'(Ps)], Is1) ).

%% CLANG'S INTRINSICS HEADERS ARE READ AS FAR AS THE PROGRAM NAMES THEM (1.6.214): <immintrin.h> is 1.7 MB once preprocessed, more
%% than 10,000 `static __inline__' functions, of which a program calls ten; a read of each took minutes and passed the cap. A header
%% of clang's resource directory (ccl_resource_dir/1), and a library header whose run pulled one, is flattened by one run, never read
%% raw nor its inner headers apart -- <ia32intrin.h> alone is an #error by its guard, and <x86intrin.h> had lost `__rdtsc' with no
%% word --, and of its tokens each `static' or `inline' function whose name nothing asks is left out before the parse: what the
%% program's files name (its text and its own headers', the command line's -D and -include, and a name that `##' puts together of
%% their words), what a macro of the header that they name holds, and what the functions and the declarations kept hold. The read
%% is the unit's: the process keeps it for the file compiled alone (ccl_lazy_forget/0), the store and the C++ summaries never
ccl_intrin_path(P) :- atom(P), sub_atom(P, _, _, _, '/lib/clang/'), ccl_resource_dir(D), sub_atom(P, 0, _, _, D), !.
ccl_lazy_note :- ccl_global('$ccl_placed', C0, 0), C is C0 + 1, nb_setval('$ccl_placed', C).   % its includer is kept in no store (ccl_placed_since/1)
ccl_lazy_forget :- ccl_global('$ccl_unit_lazy', Ks, []), ( Ks == [] -> true ; ccl_global('$ccl_unit_paths', Ps0, []), findall(P, ( member(P, Ps0), \+ memberchk(P, Ks) ), Ps), nb_setval('$ccl_unit_paths', Ps), nb_setval('$ccl_unit_lazy', []) ).
ccl_lazy_keep(Path, How, Unit) :- ccl_unit_cache(Path, How, Unit), ccl_unit_key(Path, K), ccl_global('$ccl_unit_lazy', Ks, []), nb_setval('$ccl_unit_lazy', [K|Ks]).
ccl_need_tokens(Ts0, Ts) :- ccl_set_clear('$ccl_need'), ccl_set_clear('$ccl_paste'), ccl_need_seeds(Pasted), ccl_need_items(Ts0, Is, Fs), ccl_need_kept(Is), reverse(Fs, Bs), ccl_set_clear('$ccl_take'), ccl_need_close(Bs, Pasted), ccl_need_put(Is, Ts).
%% ... the program's words
ccl_need_seeds(P) :- nb_current('$ccl_src_file', F), atom(F), ccl_own_closure(F, Hs0), ( nb_current('$ccl_preincludes', PIs) -> findall(Q, ( member(X, PIs), ( X = m(Q) -> true ; Q = X ) ), Pre) ; Pre = [] ),
    append([F|Hs0], Pre, Hs), nb_setval('$ccl_pastes', no), ccl_need_files(Hs), ( nb_current('$pp_cmdline', CL) -> true ; CL = [] ), ccl_need_defs(CL), nb_getval('$ccl_pastes', P).
ccl_need_files([]).
ccl_need_files([F|Fs]) :- ( atom(F), exists_file(F), catch(pp_read_text(F, Cs), _, fail), catch(ccl_tokens(Cs, Ts, _), _, fail) -> ccl_need_words(Ts) ; true ), ccl_need_files(Fs).
ccl_need_defs([]).
ccl_need_defs([D|Ds]) :- ( D = _-def(_, Cs), is_list(Cs) -> ccl_need_text(Cs) ; true ), ccl_need_defs(Ds).
ccl_need_words([]).
ccl_need_words([tok(K, V, _)|Ts]) :- ( K == id -> ccl_need_add(V) ; K == pp, atom(V) -> atom_codes(V, Cs), ( sub_atom(V, _, _, _, '##') -> nb_setval('$ccl_pastes', yes) ; true ), ccl_need_text(Cs) ; integer(V) -> atom_number(A, V), ccl_set_add('$ccl_paste', A) ; true ), ccl_need_words(Ts).
ccl_need_text([]).
ccl_need_text([C|Cs]) :- ccl_need_wchar(C), !, ccl_need_word(Cs, W, R), atom_codes(A, [C|W]), ccl_need_add(A), ccl_need_text(R).
ccl_need_text([_|Cs]) :- ccl_need_text(Cs).
ccl_need_word([C|Cs], [C|W], R) :- ccl_need_wchar(C), !, ccl_need_word(Cs, W, R).
ccl_need_word(R, [], R).
ccl_need_wchar(C) :- ( C >= 0'a, C =< 0'z ; C >= 0'A, C =< 0'Z ; C >= 0'0, C =< 0'9 ; C =:= 0'_ ), !.
%% ... a name, and what the macro of it holds
ccl_need_add(N) :- atom(N), ( ccl_set_add_new('$ccl_need', N) -> ( catch(pp_macro(N, _, B), _, fail), is_list(B) -> ccl_need_body(B) ; true ) ; true ).
ccl_need_body([]).
ccl_need_body([T|Ts]) :- ( T = tok(id, N, _) -> ccl_need_add(N) ; T = tok(N0), atom(N0) -> ccl_need_add(N0) ; true ), ccl_need_body(Ts).
%% ... the run's items: i(First, Count) one that stays, f(Name, First, Count) a function that may go, each Count tokens from First on, in
%% the text's order, and the functions alone
ccl_need_items([], [], []).
ccl_need_items([T|Ts], Is, Fs) :- ccl_need_end([T|Ts], none, 0, K, E, N, Body), ( Body == yes, N \== none, ccl_need_inline(T) -> I = f(N, [T|Ts], K), Fs = [I|Fs1] ; I = i([T|Ts], K), Fs = Fs1 ), Is = [I|Is1], ccl_need_items(E, Is1, Fs1).
ccl_need_inline(tok(_, W, _)) :- memberchk(W, [static, inline, '__inline__', '__inline', extern]).
%% ... an item's end: its `;' or the `}' of a function's body, past the brackets; the name before the first parenthesis that is no
%% attribute's
ccl_need_end([], N, K, K, [], N, no).
ccl_need_end([tok(id, A, _), tok(p, '(', _)|Ts], N0, K0, K, E, N, B) :- !, K1 is K0 + 2, ccl_need_close_b(Ts, 1, '(', ')', K1, K2, R), ( N0 == none, \+ memberchk(A, ['__attribute__', '__attribute', '__declspec', '__asm__', '__asm', '_Alignas']) -> N1 = A ; N1 = N0 ), ccl_need_end(R, N1, K2, K, E, N, B).
ccl_need_end([tok(p, P, _)|Ts], N0, K0, K, E, N, B) :- memberchk(P, ['(', ';', '=', '{']), !, K1 is K0 + 1,
    (   P == ';' -> K = K1, E = Ts, N = N0, B = no
    ;   P == '=' -> ccl_need_end(Ts, '=', K1, K, E, N, B)   % an object's initializer: its braces are no body
    ;   P == '(' -> ccl_need_close_b(Ts, 1, '(', ')', K1, K2, R), ccl_need_end(R, N0, K2, K, E, N, B)
    ;   ccl_need_close_b(Ts, 1, '{', '}', K1, K2, R), ( N0 \== none, N0 \== '=' -> K = K2, E = R, N = N0, B = yes ; ccl_need_end(R, N0, K2, K, E, N, B) ) ).
ccl_need_end([tok(kw, extern, _), tok(str, _, _), tok(p, '{', _)|E], none, K0, K, E, none, no) :- !, K is K0 + 3.   % a linkage specification's braces are two items of their own
ccl_need_end([tok(p, '}', _)|E], none, K0, K, E, none, no) :- !, K is K0 + 1.
ccl_need_end([_|Ts], N0, K0, K, E, N, B) :- K1 is K0 + 1, ccl_need_end(Ts, N0, K1, K, E, N, B).
ccl_need_close_b([], _, _, _, K, K, []).
ccl_need_close_b([tok(p, P, _)|Ts], D, O, C, K0, K, R) :- ( P == O -> D1 is D + 1 ; P == C -> D1 is D - 1 ), !, K1 is K0 + 1, ( D1 =:= 0 -> K = K1, R = Ts ; ccl_need_close_b(Ts, D1, O, C, K1, K, R) ).
ccl_need_close_b([_|Ts], D, O, C, K0, K, R) :- K1 is K0 + 1, ccl_need_close_b(Ts, D, O, C, K1, K, R).
%% ... the names that the items that stay hold, then the functions from the last to the first, whose bodies call the ones above
%% them, until a walk takes none
ccl_need_kept([]).
ccl_need_kept([I|Is]) :- ( I = i(A, E) -> ccl_need_span(A, E) ; true ), ccl_need_kept(Is).
ccl_need_span([T|Ts], K) :- K > 0, !, ( T = tok(id, N, _) -> ( ccl_set_add_new('$ccl_need', N) -> true ; true ) ; true ), K1 is K - 1, ccl_need_span(Ts, K1).
ccl_need_span(_, _).
ccl_need_close(Fs, P) :- ccl_need_walk(Fs, P, no, G, Left), ( G == yes, Left \== [] -> ccl_need_close(Left, P) ; true ).
ccl_need_walk([], _, G, G, []).
ccl_need_walk([f(N, A, E)|Fs], P, G0, G, Left) :-
    (   ( ccl_set_has('$ccl_need', N) -> true ; P == yes, ccl_need_pasted(N) ) -> ccl_need_span(A, E), ccl_set_add('$ccl_take', N), ccl_need_walk(Fs, P, yes, G, Left)
    ;   Left = [f(N, A, E)|L1], ccl_need_walk(Fs, P, G0, G, L1) ).
%% ... a name that `##' makes of the program's words, two or more
ccl_need_pasted(N) :- atom_length(N, Len), between(1, Len, K), K < Len, sub_atom(N, 0, K, A, X), ccl_need_part(X), sub_atom(N, K, A, 0, R), ( ccl_need_part(R) -> true ; ccl_need_pasted(R) ), !.
ccl_need_part(X) :- ( ccl_set_has('$ccl_need', X) -> true ; ccl_set_has('$ccl_paste', X) ).
ccl_need_put([], []).
ccl_need_put([I|Is], Ts) :- ( I = i(A, K) -> ccl_need_copy(A, K, Ts, Ts1) ; I = f(N, A, K), ccl_set_has('$ccl_take', N) -> ccl_need_copy(A, K, Ts, Ts1) ; Ts1 = Ts ), ccl_need_put(Is, Ts1).
ccl_need_copy([T0|A], K, [T|Ts], Ts1) :- K > 0, !, ( T0 = tok(id, '__fp16', L) -> T = tok(kw, '_Float16', L) ; T = T0 ), K1 is K - 1, ccl_need_copy(A, K1, Ts, Ts1).   % the half of 16 bits that is stored alone, `_Float16''s bits: the headers convert it and do no sum over it
ccl_need_copy(_, _, Ts, Ts).

%% ---- a header's macros, for the user's file -----------------------------------
%% Made ready before the file's run (ccl_pp_prescan): the header read through
%% the reader's door -- its unit cached, its summary written -- then its macro
%% table from the summary (C++), the store ('$ccl_hmacros:<Path>' rows beside
%% the items, keyed like them), or one standalone run of the preprocessor
%% (a raw-read header, once per store); kept per process in '$ccl_hm:<Path>'.
ccl_header_macros_ready(Spec, From) :-
    (   ccl_resolve_include(Spec, From, Path), \+ sub_atom(Path, _, 3, 0, '.pl')
    ->  ccl_inc_kind(Spec, Kind), nb_setval('$ccl_inc_kind', Kind),
        ( ccl_include_read(Path, _) -> true ; true ),
        ( ccl_header_macros(Path, _) -> true ; true )
    ;   true ).

%% ---- the cold headers of a build, each read by a process of its own (0.188) ----
%% THE OWNER'S DESIGN: before its file's run, a C++ build that the command runs (ccl_drive/2 sets '$ccl_children') finds
%% the library headers its includes name that no valid summary serves, and where two or more are cold it starts one
%% cocolog for each, J at a time (ccl_jobs/1: $CICILANG_JOBS, else the machine's processors), each reading its header as
%% the build's prescan reads it (ccl_drive_header/3) and writing its summary; the build waits for them, and its prescan
%% then serves each header from its summary. Since 0.186 a header's read does not depend on what the process read before
%% it, so a header read by a process of its own gives the summary the build would write. A child that has not ended
%% after 1800 s is killed, its session by signal 9, and one that ends without a summary leaves its header to the build,
%% which reads it as before. A child runs in a session of its own (proc_spawn/2), so a build killed from outside does not
%% take it along: `ulimit -t' holds its own CPU time to 1800 s. One cold header is read in the build's own process.
ccl_cold_headers_read(Specs, From) :-
    (   ccl_lang(cpp), nb_current('$ccl_children', opts(Opts0)), ( nb_current('$pp_ftm', FT), FT \== [] -> Opts = [ftm(FT)|Opts0] ; Opts = Opts0 ),   % the program's feature-test macros too (0.214)
        ccl_cold_headers(Specs, From, [], Cold), Cold = [_, _|_], ccl_jobs(J), J >= 2
    ->  get_time(T0), catch(ccl_kids_run(Cold, From, Opts, J), _, true), get_time(T1),
        findall(F, ( member(_-Path, Cold), ccl_sum_file(Path, F), ccl_sum_forget(F), ccl_sum_valid(F) ), Fs),   % forgotten: the check parsed it before its child wrote it
        length(Cold, N), length(Fs, M), S is T1 - T0, format(atom(SA), '~1f', [S]),
        dr_say(['the ', N, ' cold headers given to processes of their own, ', J, ' at a time: ', M, ' summaries written in ', SA, ' s'])
    ;   true ).
ccl_cold_headers([], _, _, []).
ccl_cold_headers([Spec|Specs], From, Seen, Cold) :-
    (   ccl_cold_header(Spec, From, Path), \+ memberchk(Path, Seen) -> Cold = [Spec-Path|Cold1], Seen1 = [Path|Seen]
    ;   Cold = Cold1, Seen1 = Seen ),
    ccl_cold_headers(Specs, From, Seen1, Cold1).
%% a library header (`<name>' or `#include_next'), no `.pl' macro file, not read in this process, no valid summary
ccl_cold_header(Spec, From, Path) :-
    ccl_inc_kind(Spec, system), once(ccl_resolve_include(Spec, From, Path)), \+ sub_atom(Path, _, 3, 0, '.pl'),
    \+ ccl_unit_cached(Path, _, _), ccl_sum_file(Path, F), \+ ccl_sum_valid(F).
%% the children at once: $CICILANG_JOBS where it is a number (1 reads every header in the build's own process), else the
%% machine's processors (library(os)'s os_cpus/1)
ccl_jobs(J) :-
    (   catch(os_env('CICILANG_JOBS', A), _, fail), catch(atom_number(A, J0), _, fail), integer(J0) -> J = J0
    ;   catch(os_cpus(J0), _, fail), integer(J0) -> J = J0
    ;   J = 1 ).
ccl_kids_run(Cold, From, Opts, J) :- current_prolog_flag(executable, Exe), ccl_kids(Cold, [], J, ctx(Exe, From, Opts)).
%% a child started while one of the J places is free; else the ended ones reaped, a tenth of a second between looks
ccl_kids([], [], _, _) :- !.
ccl_kids([H|Hs], Run, J, Ctx) :- length(Run, R), R < J, !,
    ( ccl_kid_start(H, Ctx, Kid) -> Run1 = [Kid|Run] ; Run1 = Run ),
    ccl_kids(Hs, Run1, J, Ctx).
ccl_kids(Hs, Run, J, Ctx) :- ccl_kids_reap(Run, Run1), ( Run1 == Run -> proc_sleep(100) ; true ), ccl_kids(Hs, Run1, J, Ctx).
%% one child: /bin/sh, in a session of its own, runs cocolog over the build's options and the header's spec, its output
%% to nowhere and its input none (a query reads its input)
ccl_kid_start(Spec-_, ctx(Exe, From, Opts), kid(Pid, T0)) :-
    term_to_atom(ccl_drive_header(Spec, From, Opts), G0), atom_concat('use_module(library(cicilang)), ', G0, G),
    ccl_sh_quote(Exe, QE), ccl_sh_quote(G, QG),
    atomic_list_concat(['ulimit -t 1800 2>/dev/null; exec ', QE, ' --local query ', QG, ' > /dev/null 2>&1 < /dev/null'], Cmd),
    catch(proc_spawn(Cmd, Pid), _, fail), get_time(T0),
    ccl_spec_text(Spec, Name), dr_say(['read ', Name, ' in a process of its own']).
%% the children still running: an ended one reaped (or gone), one past its 1800 s killed
ccl_kids_reap([], []).
ccl_kids_reap([kid(Pid, T0)|Ks], Run) :-
    (   catch(proc_wait(Pid, 0, _), _, fail) -> Run = Run1
    ;   \+ catch(proc_running(Pid), _, fail) -> Run = Run1
    ;   get_time(T), T - T0 > 1800 -> G is -Pid, ( catch(proc_kill(G, 9), _, fail) -> true ; true ), ( catch(proc_wait(Pid, 5000, _), _, fail) -> true ; true ), Run = Run1
    ;   Run = [kid(Pid, T0)|Run1] ),
    ccl_kids_reap(Ks, Run1).
%% an atom in single quotes for /bin/sh: each quote in it closed, escaped and opened again
ccl_sh_quote(A, Q) :- atomic_list_concat(Ps, '\'', A), atomic_list_concat(Ps, '\'\\\'\'', B), atomic_list_concat(['\'', B, '\''], Q).
ccl_spec_text(system(N), T) :- !, atomic_list_concat(['<', N, '>'], T).
ccl_spec_text(local(N), T) :- !, atomic_list_concat(['"', N, '"'], T).
ccl_spec_text(next(S), T) :- !, ccl_spec_text(S, T).
ccl_spec_text(S, T) :- term_to_atom(S, T).

%% the table's kind: indexed(TK) (every name in '$ccl_hml'(Name, TK, Def), TK the memo's key) or
%% store(Key) (answered by name from the rows); nothing of a header in neither
ccl_header_macros(Path, Kind) :-
    ccl_hm_key(Path, K),
    (   nb_current(K, K0), K0 \== none -> Kind = K0
    ;   ccl_header_macros_(Path, Kind), nb_setval(K, Kind) ).
ccl_header_macros_known(Path, Kind) :- ccl_hm_key(Path, K), nb_current(K, Kind), Kind \== none.
%% THE MEMO IS PER LEVEL, as the unit cache is (ccl_unit_key): a header's macros at -std=c23 are not its C17 ones (0.99;
%% keyed by the path alone, a C17 fixture after a C23 one in one process was served the C23 rows' key, whose rows a later
%% read had retracted -- `undeclared(EOF)' in the compile gate, never alone)
ccl_hm_key(Path, K) :- ccl_read_level(Std), atomic_list_concat(['$ccl_hm:', Path, '@', Std], K).
%% indexed(TK): a summary's, as facts '$ccl_hml'(Name, TK, raw(Line)), TK the memo's key (0.239: the path, which two
%% configurations of one header shared) -- an
%% assert is 2 us and the lookup by name 3 us, where a global per name cost
%% 25 us each for 1200 names; a fact is a store row under --embed, which the
%% C++ mode never runs over (cicilang++ is --no-kb). store(Key): the rows.
%% list: a header the store would not take, its macros in a global, searched.
ccl_header_macros_(Path, indexed(TK)) :- ccl_lang(cpp), ccl_sum_file(Path, F), ccl_sum_valid(F), ccl_mac_file(F, M), exists_file(M), !, ccl_hm_key(Path, TK), ccl_mac_lines(M, Names, Raws), dynamic('$ccl_hml'/3), ccl_hml_assert(Names, Raws, TK).
ccl_header_macros_(Path, store(K)) :- ccl_kb_macros_cached(Path, K), !.
ccl_header_macros_(Path, Kind) :-
    ccl_pp_file(Path, _, Files), ccl_pp_macros(Ms), ccl_kb_remember_macros(Path, Files, Ms),
    (   ccl_kb_macros_cached(Path, K) -> Kind = store(K)
    ;   ccl_hm_key(Path, TK), atom_concat('$ccl_hmlist:', TK, KL), nb_setval(KL, Ms), Kind = list(KL) ).
ccl_hml_assert([], _, _) :- !.
ccl_hml_assert(_, [], _) :- !.
ccl_hml_assert([N|Ns], [R|Rs], Path) :- assertz('$ccl_hml'(N, Path, raw(R))), ccl_hml_assert(Ns, Rs, Path).
ccl_hml_list(KL, N, Ps, A) :- nb_getval(KL, Ms), memberchk(macro(N, Ps, text(A)), Ms).
%% the store's rows for a header's macros: one predicate per header, as the
%% items, a row per macro under its NAME (the lookup is by name) and a dep row
%% per file of the closure under '$dep' (no identifier)
ccl_kb_hm_name(Path, F) :- ccl_kb_name(Path, N), atom_concat('$ccl_hmacros:', N, F).
ccl_kb_hm(Path, F) :- ccl_kb_hm_name(Path, F), dynamic(F/3).
ccl_kb_macro(Path, K, N, Ps, A) :- ccl_kb_hm_name(Path, F), T =.. [F, N, K, macro(N, Ps, text(A))], once(T).
%% the deps -- every file of the header's closure, 38 for <stdio.h> -- are rows
%% too, dep(I), since one clause naming them all is over the store's budget
ccl_kb_remember_macros(Path, Files, Ms) :-
    ccl_kb_ready,
    (   ccl_kb_key(Path, K), ccl_kb_room(macros, Path, K)
    ->  findall(P-PK, ( member(P, Files), ccl_kb_key(P, PK) ), Deps),
        K = key(_, KV), ccl_kb_name(Path, Nm), retractall('$ccl_hmeta'(Nm, key(_, KV), _)), ccl_kb_hm(Path, F), T0 =.. [F, _, key(_, KV), _], retractall(T0),   % THIS LEVEL's rows only (0.99): the C17 rows and the C23 rows of one header live side by side
        (   catch(( ccl_kb_store_macros(Ms, F, K, 0, N), ccl_kb_store_deps(Deps, F, K, 0, ND), assertz('$ccl_hmeta'(Nm, K, meta(N, ND))) ),
                  error(resource_error(clause_length), _), fail)
        ->  true
        ;   T1 =.. [F, _, _, _], retractall(T1), retractall('$ccl_hmeta'(Nm, _, _)) )
    ;   true ).
ccl_kb_store_macros([], _, _, N, N).
ccl_kb_store_macros([macro(N, Ps, B)|Ms], F, K, C0, C) :- T =.. [F, N, K, macro(N, Ps, B)], assertz(T), C1 is C0 + 1, ccl_kb_store_macros(Ms, F, K, C1, C).
ccl_kb_store_deps([], _, _, N, N).
ccl_kb_store_deps([D|Ds], F, K, N0, N) :- T =.. [F, '$dep', K, D], assertz(T), N1 is N0 + 1, ccl_kb_store_deps(Ds, F, K, N1, N).   % one key for the dep rows: the store indexes an atom, not dep(I)
%% valid when the meta row is there under the header's key and every dep is at
%% its remembered time; the macro rows are not counted (a partial write was
%% retracted where it failed)
ccl_kb_macros_cached(Path, K) :-
    ccl_kb_ready, ccl_kb_key(Path, K), ccl_kb_name(Path, Nm), '$ccl_hmeta'(Nm, K, meta(_, ND)), !,
    ccl_kb_hm(Path, F), TD =.. [F, '$dep', K, D], findall(D, TD, Deps), length(Deps, ND), ccl_kb_deps_fresh(Deps).

%% ---- the path ----------------------------------------------------------------
ccl_resolve_include(path(P), _, P) :- !, exists_file(P).                       % a module's interface unit, found by ccl_module_path (0.108)
ccl_resolve_include(embed(Spec), From, Path) :- !, ( Spec = local(N) ; Spec = system(N) ), !,   % #embed's and __has_embed's own path (1.6.218; clang's LookupEmbedFile): no -I's directory is asked
    (   sub_atom(N, 0, 1, _, '/') -> Path = N, exists_file(N)
    ;   Spec = local(_), From \== none, file_directory_name(From, Dir), atomic_list_concat([Dir, '/', N], P0), exists_file(P0) -> Path = P0
    ;   Spec = local(_), exists_file(N) -> Path = N
    ;   nb_current('$ccl_embed_dirs', Es), member(D, Es), ccl_dir_join(D, N, P0), exists_file(P0) -> Path = P0 ).
ccl_resolve_include(Spec, _, N) :- ( Spec = local(N) ; Spec = system(N) ), sub_atom(N, 0, 1, _, '/'), !, exists_file(N).   % AN ABSOLUTE PATH, as it is written (0.260), as clang and gcc take it (the place is the implementation's, C17 6.10.2/2-3): it was joined to the includer's directory and never found
ccl_resolve_include(local(N), From, Path) :-
    From \== none, file_directory_name(From, Dir), atomic_list_concat([Dir, '/', N], P0), exists_file(P0), !, Path = P0.
ccl_resolve_include(local(N), _, Path) :- nb_current('$ccl_quote_dirs', Qs), member(D, Qs), ccl_dir_join(D, N, P), exists_file(P), !, Path = P.   % -iquote's directories, for a quoted name alone, after the includer's and before -I's, as clang searches them (1.6.103: each was `unknown argument')
ccl_resolve_include(Spec, _, Path) :-
    ( Spec = local(N) ; Spec = system(N) ),
    ccl_include_path(Dirs), member(D, Dirs), ccl_dir_file(D, N, P), !, Path = P.
ccl_resolve_include(Spec, From, Path) :- ( Spec = local(N) ; Spec = system(N) ), atom(From), ccl_subframework_file(From, N, P), !, Path = P.   % a framework's own frameworks, for its headers alone, after the path (1.6.175)
ccl_resolve_include(next(Spec), _, N) :- ( Spec = local(N) ; Spec = system(N) ), sub_atom(N, 0, 1, _, '/'), !, exists_file(N).   % ... #include_next's absolute path, as it is written (1.6.178; clang warns and reads it): it was `file not found'
ccl_resolve_include(next(Spec), From, Path) :-
    ( Spec = local(N) ; Spec = system(N) ),
    ccl_include_path(Dirs), ( ccl_dirs_after(Dirs, From, N, Rest) -> true ; Rest = Dirs ),
    member(D, Rest), ccl_dir_file(D, N, P), !, Path = P.
%% CLANG'S RESOURCE DIRECTORY, LAST OF ALL (1.6.214; the main session's decision for the owner): an #include that no directory of the
%% path holds is looked for among the installed clang's own headers, `LLVM/lib/clang/N/include' -- <cpuid.h>, <unwind.h>, <immintrin.h>,
%% <arm_neon.h> and their kin, which the machine's headers have not and this compiler's own do not stand for --, each `file not found'.
%% None of its headers shadows this compiler's or the C library's: a name that the path holds anywhere is never asked there, an
%% #include_next's neither. A system directory's, found by its place with no clang run; one that is not there changes nothing
ccl_resolve_include(Spec0, _, Path) :- ( Spec0 = next(Spec) -> true ; Spec = Spec0 ), ( Spec = local(N) ; Spec = system(N) ), atom(N), \+ sub_atom(N, 0, 1, _, '/'), ccl_resource_dir(D),
    ( Spec0 = next(_) -> ccl_include_path(Dirs), \+ ( member(D1, Dirs), ccl_dir_file(D1, N, _) ) ; true ), atomic_list_concat([D, '/', N], P), exists_file(P), !, Path = P.
ccl_resource_dir(D) :- \+ ( nb_current('$ccl_nostd', NS), is_list(NS), ( memberchk(all, NS) ; memberchk(builtin, NS) ) ), ( nb_current('$ccl_resdir', D0) -> true ; ccl_resource_dir_(D0), nb_setval('$ccl_resdir', D0) ), D0 \== none, D = D0.
ccl_resource_dir_(D) :- ccl_llvm_roots(Rs), member(R, Rs), atom_concat(R, '/lib/clang', C), exists_directory(C), catch(directory_files(C, Ns), _, fail),
    findall(K-N, ( member(N, Ns), atomic_list_concat([V|_], '.', N), atom_number(V, K), integer(K) ), Ks), msort(Ks, Ks1), reverse(Ks1, Ks2), member(_-N1, Ks2), atomic_list_concat([C, '/', N1, '/include'], D0), exists_directory(D0), !, D = D0.
ccl_resource_dir_(none).
%% A FRAMEWORK DIRECTORY OF THE PATH (1.6.175; clang's HeaderSearch::LookupFile and DirectoryLookup::DoFrameworkLookup): `-F DIR',
%% `-iframework DIR' and a Darwin target's System/Library/Frameworks, System/Library/SubFrameworks and Library/Frameworks under its
%% root stand in the path as fw(DIR), and `<Fw/Rest>' is DIR/Fw.framework/Headers/Rest, else DIR/Fw.framework/PrivateHeaders/Rest;
%% a name of no `/' is no framework's. THE FIRST DIRECTORY OF THE PATH THAT HOLDS Fw.framework IS ITS HOME (clang's framework cache):
%% no later one is asked for Fw, so `-F A -F B' finds no header that B's Fw alone holds, and a framework header's #include_next
%% none. Each was `unknown argument', and `#include <CoreFoundation/CoreFoundation.h>' found no file
ccl_dir_file(D, N, P) :- atom(D), !, ccl_dir_join(D, N, P), exists_file(P).
ccl_dir_file(fw(D), N, P) :- sub_atom(N, B, 1, A, '/'), !, sub_atom(N, 0, B, _, Fw), sub_atom(N, _, A, 0, Rest), Fw \== '', Rest \== '',
    ccl_framework_home(Fw, D), member(Sub, ['Headers', 'PrivateHeaders']), atomic_list_concat([D, '/', Fw, '.framework/', Sub, '/', Rest], P), exists_file(P), !.
ccl_framework_home(Fw, D) :- ccl_include_path(Dirs), member(fw(H), Dirs), atomic_list_concat([H, '/', Fw, '.framework'], X), exists_directory(X), !, D = H.
%% A SEARCH DIRECTORY JOINED TO A NAME (1.6.183; clang's DirectoryLookup, whose directory's name has no trailing slash): `-Iinc/' and
%% `-iquote q//' find `inc/b.h' and `q/c.h', as clang names them in its words and in make's rule, the name's own slashes as written,
%% `x//y.h'; they were `inc//b.h' and `q///c.h', and `<a.h>' and "a.h" by `-Iinc//' two names of one file
ccl_dir_join(D, N, P) :- ccl_dir_trim(D, D1), atomic_list_concat([D1, '/', N], P).
ccl_dir_trim(D, T) :- atom_length(D, L), L > 1, sub_atom(D, _, 1, 0, '/'), !, sub_atom(D, 0, _, 1, D0), ccl_dir_trim(D0, T).
ccl_dir_trim(D, D).
%% ... A FRAMEWORK'S OWN FRAMEWORKS (clang's HeaderSearch::LookupSubframeworkHeader): a header of X.framework's Headers or
%% PrivateHeaders that includes `<Sub/H.h>' finds X.framework/Frameworks/Sub.framework's, where the path finds none
ccl_subframework_file(From, N, P) :- sub_atom(From, B, _, _, '.framework/'), sub_atom(From, 0, B, _, X0), atom_concat(X0, '.framework', X),
    sub_atom(N, NB, 1, NA, '/'), !, sub_atom(N, 0, NB, _, Fw), sub_atom(N, _, NA, 0, Rest),
    member(Sub, ['Headers', 'PrivateHeaders']), atomic_list_concat([X, '/Frameworks/', Fw, '.framework/', Sub, '/', Rest], P), exists_file(P), !.
%% ... THE FRAMEWORK THAT HOLDS NO SUCH HEADER, for clang's note under `'Fw/H.h' file not found': `did not find header 'H.h' in
%% framework 'Fw' (loaded from 'DIR')', the first framework directory of the path that holds Fw.framework
ccl_framework_missing(N, Fw, H, D) :- sub_atom(N, B, 1, A, '/'), !, sub_atom(N, 0, B, _, Fw), sub_atom(N, _, A, 0, H), Fw \== '', H \== '',
    ccl_framework_home(Fw, D0), !, \+ ccl_dir_file(fw(D0), N, _), D = D0.   % ... no word where the framework holds it: an #include_next that finds none (1.6.196)
%% an imported module's interface: read earlier in this run, else NAME.cppm (and kin) beside the importer, then on the path
ccl_module_path(N, Path) :- nb_current('$ccl_modules', M), memberchk(N-Path, M), !.
ccl_module_path(N, Path) :- atomic_list_concat(Parts, ':', N), atomic_list_concat(Parts, '-', Base), ccl_global('$ccl_file', From, none),
    ( From == none -> Dirs0 = [] ; file_directory_name(From, D0), Dirs0 = [D0] ), ccl_include_path(Ds), append(Dirs0, Ds, Dirs),
    member(D, Dirs), atom(D), member(E, ['.cppm', '.ccm', '.cxxm', '.ixx', '.mpp']), atomic_list_concat([D, '/', Base, E], Path), exists_file(Path), !.
%% THE PATH AFTER THE DIRECTORY THAT GAVE THE HEADER (1.6.196; clang's Preprocessor::getIncludeNextStart, which knows the entry of the path
%% that the file was found by): the entry whose lookup of the directive's own name is the header, a framework directory's too, else the
%% first that holds the header, at any depth. A header in a directory of the path's, `compat/sys/types.h' under `-I compat', was
%% found by none, so its `#include_next <sys/types.h>' was itself again, and nothing of the next one was read; a framework's too
ccl_dirs_after(Dirs, From, N, Rest) :- append(_, [D|Rest], Dirs), ccl_dir_file(D, N, From), !.
ccl_dirs_after(Dirs, From, _, Rest) :- append(_, [D|Rest], Dirs), ( D = fw(D0) -> true ; D0 = D ), ccl_dir_join(D0, '', DP), sub_atom(From, 0, _, _, DP), !.

ccl_include_path(Dirs) :-
    (   ccl_global('$ccl_incpath', D0, none), D0 \== none -> Dirs = D0
    ;   ccl_user_dirs(U), ccl_library_dirs(Ls), ccl_ccllib_dirs(Ls, Cs), ccl_toolchain_dirs(T), ( nb_current('$ccl_after_dirs', As) -> true ; As = [] ),   % -idirafter's last of all, as clang searches them (1.6.103)
        ccl_user_kinds(U, Uk), findall(sys-D, ( member(D, Ls) ; member(D, Cs) ; member(D, T) ; member(D, As) ), Sk), append(Uk, Sk, K0),
        findall(Kd-A-D, ( member(Kd-D, K0), ccl_dir_same(D, A) ), K2), ccl_dedup_dirs(K2, [], K1), findall(D, member(_-_-D, K1), Dirs), nb_setval('$ccl_incpath', Dirs) ).
%% ... A DIRECTORY NAMED TWICE IS SEARCHED ONCE (1.6.177; clang's HeaderSearch RemoveDuplicates, `ignoring duplicate directory'): the
%% first place stays, but a user's directory -- -I's, -F's, $CPATH's -- that a system directory repeats later goes, the system one
%% staying: `-I d1 -I d2 -isystem d1' searches d2 first, and `-I /usr/include' leaves this compiler's own headers ahead of glibc's.
%% Each place was searched, the user's first
ccl_user_kinds(U, Uk) :- nb_current('$ccl_inc_kinds', Ks), is_list(Ks), Ks \== [], findall(D, ( member(K, Ks), arg(1, K, D) ), KDs), append(KDs, Rest, U), !,
    findall(Kd-D, ( member(K, Ks), K =.. [Kd, D] ), Uk0), findall(usr-D, member(D, Rest), Uk1), append(Uk0, Uk1, Uk).
ccl_user_kinds(U, Uk) :- findall(usr-D, member(D, U), Uk).
ccl_dedup_dirs([], Acc, Out) :- reverse(Acc, Out).
ccl_dedup_dirs([Kd-A-D|Ks], Acc, Out) :- ( memberchk(K0-A-D0, Acc) -> ( K0 == usr, Kd == sys -> select(usr-A-D0, Acc, Acc1), ccl_dedup_dirs(Ks, [Kd-A-D|Acc1], Out) ; ccl_dedup_dirs(Ks, Acc, Out) ) ; ccl_dedup_dirs(Ks, [Kd-A-D|Acc], Out) ).
ccl_dir_same(fw(D), fw(A)) :- !, ccl_dir_same(D, A).
ccl_dir_same(D, A) :- ( atom(D), catch(absolute_file_name(D, A0), _, fail) -> A = A0 ; A = D ).
%% the cocolog library directories, so `#include <ccl_format.pl>' finds the
%% macro files this repository ships beside its grammars; and CCLLIB'S (0.274; CCLLIB.md): each one's ccllib/, so
%% `#include <vector.pl>' finds library/ccllib/vector.pl -- behind the user's directories and before the toolchain's
ccl_ccllib_dirs(Ls, Cs) :- findall(D, ( member(L, Ls), atom_concat(L, '/ccllib', D), exists_directory(D) ), Cs).
ccl_library_dirs(Ds) :-
    ( once(catch(os_env('COCOLOG_LIBRARY', V), _, fail)), V \== '' -> ccl_path_dirs(V, Ds) ; Ds = [] ).
%% ... a path's directories, cut once for the same text (1.6.218): each question of a header's place cut it by its characters, 7 million steps over SWI-Prolog's pl-thread.c
ccl_path_dirs(V, Ds) :- ( nb_current('$ccl_path_dirs', V0-Ds0), V0 == V -> Ds = Ds0 ; atom_codes(V, Cs), ccl_split(Cs, 0':, Parts), ccl_atoms(Parts, Ds), nb_setval('$ccl_path_dirs', V-Ds) ).
ccl_include_path_reset :- nb_setval('$ccl_incpath', none).
ccl_user_dirs(Ds) :-
    findall(D, ccl_include_dir(D), Ds0),
    ( catch(os_env('CICILANG_INCLUDE', V), _, fail), V \== '' -> atom_codes(V, Cs), ccl_split(Cs, 0':, Parts), ccl_atoms(Parts, Es), append(Ds0, Es, Ds) ; Ds = Ds0 ).
%% the toolchain's directories, in the order a compiler searches them, from
%% where the conventions put them -- no tool is run (owner's rule: the
%% embedded LLVM is the whole toolchain): the C++ library's headers first in
%% C++ ($LLVM, Homebrew's LLVM, else the SDK's own copy), then this compiler's
%% freestanding headers (library/include beside the grammars: stddef.h,
%% stdarg.h, stdbool.h, float.h ...), the local prefix, then the SDK
%% ($SDKROOT, the Command Line Tools' SDK, Xcode's) or /usr/include
ccl_toolchain_dirs(Ds) :- ( nb_current('$ccl_nostd', NS), is_list(NS) -> true ; NS = [] ),   % -nostdinc and its kin (1.6.177): none, this compiler's own alone,
    ( memberchk(all, NS) -> Ds = []                                                           % the target's alone, no C++ library's -- clang's
    ;   ( ccl_lang(cpp), \+ memberchk(cxx, NS), \+ memberchk(lib, NS) -> ccl_cxx_dirs(Cxx) ; Cxx = [] ),
        ( memberchk(builtin, NS) -> Own = [] ; ccl_own_include_dirs(Own) ),
        ( memberchk(lib, NS) -> Sdk = [], Loc = [], Fws = [] ; ccl_sdk_dirs(Sdk), ccl_local_dirs(Loc), ccl_root_frameworks(Fws) ),
        append([Cxx, Own, Loc, Sdk, Fws], D4), ccl_existing_dirs(D4, Ds) ).
%% ... THE LOCAL PREFIX: a root's own, not the host's (1.6.174, ccl_root/1); Homebrew's a Darwin target's alone (1.6.176: a Linux
%% target on a Mac searched /opt/homebrew/include, where clang searches no such directory for it)
ccl_local_dirs(Loc) :- ( ccl_root(R) -> atom_concat(R, '/usr/local/include', RL), Loc = [RL] ; ccl_root_os(darwin) -> Loc = ['/usr/local/include', '/opt/homebrew/include'] ; Loc = ['/usr/local/include'] ).
%% ... A DARWIN TARGET'S FRAMEWORK DIRECTORIES (1.6.175; clang's DarwinClang::AddClangSystemIncludeArgs, as clang -E -v lists them):
%% its root's System/Library/Frameworks, System/Library/SubFrameworks and Library/Frameworks after its headers, the host's own with
%% no root; no other target's
ccl_root_frameworks(Fws) :- ccl_root_os(darwin), !, ( ccl_root(R) -> true ; R = '' ),
    findall(fw(D), ( member(Sub, ['/System/Library/Frameworks', '/System/Library/SubFrameworks', '/Library/Frameworks']), atom_concat(R, Sub, D) ), Fws).
ccl_root_frameworks([]).

%% ONE C++ library, the first found: two libc++ trees on the path mix their
%% wrappers (the SDK's ctype.h under LLVM's cctype defines _LIBCPP_CTYPE_H
%% and trips an #error)
ccl_cxx_dirs(Ds) :-
    ccl_llvm_roots(Rs), findall(D, ( member(R, Rs), atom_concat(R, '/include/c++/v1', D) ), D0), ccl_sdk_dirs(S), findall(D, ( member(Sd, S), atom_concat(Sd, '/c++/v1', D) ), D1), append(D0, D1, All),
    ( member(D, All), exists_directory(D) -> Ds0 = [D] ; Ds0 = [] ),
    ( Ds0 = [HD], ccl_cross_sysroot(SR), atom_concat(SR, HD, TD), exists_directory(TD) -> Ds = [TD] ; Ds = Ds0 ).   % ANOTHER MACHINE'S libc++ (0.161): the tree the host would read, under the cross sysroot -- Debian's and Ubuntu's arm64 packages (libc++-18-dev, libc++1-18, libc++abi1-18, libunwind-18) extracted into /usr/aarch64-linux-gnu put it at /usr/aarch64-linux-gnu/usr/lib/llvm-18; without it the host's headers, which compile and do not link
ccl_llvm_roots(Rs) :- ( catch(os_env('LLVM', L), _, fail), L \== '' -> Rs0 = [L, '/usr/local/opt/llvm', '/opt/homebrew/opt/llvm'] ; Rs0 = ['/usr/local/opt/llvm', '/opt/homebrew/opt/llvm'] ),
    ccl_debian_llvm_roots(Ds), append(Rs0, Ds, Rs).
%% Debian and Ubuntu keep each LLVM under /usr/lib/llvm-NN, libc++ at /usr/lib/llvm-NN/include/c++/v1 (the libc++-NN-dev
%% package); the newest first, since two are often installed
ccl_debian_llvm_roots(Ds) :-
    (   exists_directory('/usr/lib'), once(catch(directory_files('/usr/lib', Fs), _, fail))
    ->  findall(N-D, ( member(F, Fs), atom_concat('llvm-', NA, F), atom_number(NA, N), integer(N), atomic_list_concat(['/usr/lib/', F], D) ), Ps),
        msort(Ps, Ss), reverse(Ss, Rs), findall(D, member(_-D, Rs), Ds)
    ;   Ds = [] ).
ccl_own_include_dirs(Ds) :- ccl_library_dirs(Ls), findall(D, ( member(L, Ls), atom_concat(L, '/include', D) ), Ds).
ccl_sdk_dirs(Ds) :- ccl_root(R), !,   % THE ROOT THAT THE COMMAND NAMES (1.6.174): a Darwin target's R/usr/include, a Linux target's multiarch directory, R/include and R/usr/include, as clang -E -v lists them
    (   ( ccl_root_os(darwin) ; ccl_bsd_target ) -> atom_concat(R, '/usr/include', D), Ds = [D]
    ;   ( nb_current('$ccl_target', target(A, linux, _)) -> true ; catch(ccl_host_arch(A), _, fail) ), ( A == arm64 -> Tr = 'aarch64-linux-gnu' ; Tr = 'x86_64-linux-gnu' ),
        atomic_list_concat([R, '/usr/include/', Tr], M), atom_concat(R, '/include', I), atom_concat(R, '/usr/include', U), Ds = [M, I, U] ).
ccl_sdk_dirs(['/usr/include']) :- ccl_bsd_target, !.   % FreeBSD's and NetBSD's (1.6.214)
ccl_sdk_dirs(Ds) :- ccl_cross_sysroot(R), !, atom_concat(R, '/include', D), Ds = [D, '/usr/include'].   % ANOTHER MACHINE'S C LIBRARY (0.131): the cross sysroot's headers, as clang --target searches them, and never this host's multiarch directory
ccl_sdk_dirs(Ds) :-
    Ds = Ds1,   % $SDKROOT is a Darwin target's root (ccl_root/1, 1.6.174), and no directory of a Linux target's
    ccl_multiarch_dirs(M),
    ( ccl_root_os(darwin) -> Mac = ['/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/usr/include',
            '/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk/usr/include'] ; Mac = [] ),   % A MAC'S SDKs A DARWIN TARGET'S ALONE (1.6.176): a Linux target on a Mac read the SDK's <string.h>, where clang finds none
    append(Mac, M, D2),
    append(D2, ['/usr/include'], Ds1).
%% a target of another machine (dr_set_target/1) on Debian and Ubuntu: the cross toolchain's sysroot, /usr/<triplet>
ccl_cross_sysroot(R) :- nb_current('$ccl_target', target(A, linux, _)), \+ catch(ccl_host_arch(A), _, fail),
    ( A == arm64 -> R = '/usr/aarch64-linux-gnu' ; A == x86_64 -> R = '/usr/x86_64-linux-gnu' ), atom_concat(R, '/include', D), exists_directory(D).
%% THE ROOT OF THE HEADERS THAT THE COMMAND NAMES (1.6.174; clang's Darwin and Linux toolchains): a Darwin target's -isysroot,
%% else $SDKROOT, else its --sysroot; a Linux target's --sysroot, its -isysroot and $SDKROOT no root of the driver's directories
ccl_root(R) :- ccl_root_os(O), ( O == darwin, nb_current('$ccl_isysroot', R), R \== none -> true ; O == darwin, ccl_sdkroot(R) -> true ; nb_current('$ccl_sysroot', R), R \== none ), atom(R), !.
%% ... $SDKROOT, as clang makes it the default of a Darwin target's -isysroot: an absolute path that exists and is not `/'
ccl_sdkroot(R) :- catch(os_env('SDKROOT', R), _, fail), atom(R), sub_atom(R, 0, 1, _, '/'), R \== '/', catch(exists_directory(R), _, fail).
ccl_root_os(O) :- ( nb_current('$ccl_target', target(_, O0, _)) -> O = O0 ; catch(ccl_host_os(O), _, fail) ), !.
%% DEBIAN AND UBUNTU SPLIT THE C LIBRARY'S HEADERS, and the split half comes FIRST: <bits/...>
%% and <sys/cdefs.h> live in /usr/include/<triplet>, which clang searches before /usr/include
%% (`clang -E -v' lists it there). Without it the closure of <stdio.h> stops at 146 lines against
%% clang's 828 over 35 files, `__BEGIN_DECLS', `__THROW', `__wur' and `_Nonnull((1))' -- all of
%% them sys/cdefs.h's -- reach the reader unexpanded, and every declaration wearing one is lost:
%% `undeclared(printf)' for a two-line program. Both triplets are offered and ccl_existing_dirs
%% keeps whichever is there, so macOS, where neither exists, is untouched.
ccl_bsd_target :- nb_current('$ccl_target', target(A, _, T)), dr_bsd(T, A, _, _), !.
ccl_multiarch_dirs(['/usr/include/x86_64-linux-gnu', '/usr/include/aarch64-linux-gnu']).
ccl_existing_dirs([], []).
ccl_existing_dirs([D|Ds], Es) :- ccl_existing_dirs(Ds, Es1), ( D = fw(D0) -> true ; D0 = D ), ( exists_directory(D0), \+ memberchk(D, Es1) -> Es = [D|Es1] ; Es = Es1 ).   % a framework directory too, fw(DIR) (1.6.175)
ccl_split([], _, [[]]).
ccl_split([C|Cs], Sep, Parts) :- ccl_split(Cs, Sep, [P|Ps]), ( C =:= Sep -> Parts = [[], P|Ps] ; Parts = [[C|P]|Ps] ).
ccl_atoms([], []).
ccl_atoms([[]|T], As) :- !, ccl_atoms(T, As).
ccl_atoms([Cs|T], [A|As]) :- atom_codes(A, Cs), ccl_atoms(T, As).

%% ---- what an included unit declares ----------------------------------------------
ccl_include_typedefs(file(_, _, Unit), Env0, Env) :- !, ccl_unit_typedefs(Unit, Names), append(Names, Env0, Env).
ccl_include_typedefs(_, Env, Env).
ccl_unit_typedefs(unit(Is), Ns) :- !, ccl_items_typedefs(Is, Ns).
ccl_unit_typedefs(partial(U, _, _), Ns) :- !, ccl_unit_typedefs(U, Ns).
ccl_unit_typedefs(summary(F), Ns) :- !, ccl_sum_load(F, _, _, _, _, _, Ns).           % a C++ library header's summary: its type names
ccl_unit_typedefs(_, []).
ccl_items_typedefs([], []).
ccl_items_typedefs([typedef(_, Ds)|T], Ns) :- !, ccl_declared_names(Ds, N1), ccl_items_typedefs(T, N2), append(N1, N2, Ns).
ccl_items_typedefs([include(_, _, R)|T], Ns) :- !, ccl_include_typedefs(R, [], N1), ccl_items_typedefs(T, N2), append(N1, N2, Ns).
ccl_items_typedefs([declare(_, base(_, [S]))|T], [N|Ns]) :- ccl_lang(cpp), ccl_cpp_type_name(S, N), !, ccl_items_typedefs(T, Ns).   % C++: a class's, a struct's, an enum class's name is a type name
ccl_items_typedefs([template(_, _, declare(_, base(_, [S])))|T], [N|Ns]) :- ccl_lang(cpp), ccl_cpp_type_name(S, N), !, ccl_items_typedefs(T, Ns).
ccl_items_typedefs([namespace(_, _, Js)|T], Ns) :- ccl_lang(cpp), !, ccl_items_typedefs(Js, N1), ccl_items_typedefs(T, N2), append(N1, N2, Ns).
ccl_items_typedefs([extern_c(_, Js)|T], Ns) :- is_list(Js), !, ccl_items_typedefs(Js, N1), ccl_items_typedefs(T, N2), append(N1, N2, Ns).   % those of an `extern "C"' block (1.6.214): `Tr<div_t>' over <stdlib.h>'s was `unexpected type name 'div_t''
ccl_items_typedefs([_|T], Ns) :- ccl_items_typedefs(T, Ns).
ccl_cpp_type_name(class(_, N, _, _), N) :- atom(N), N \== anon.
ccl_cpp_type_name(struct(N, _), N) :- atom(N), N \== anon.
ccl_cpp_type_name(enum_class(N, _), N) :- atom(N).

%% ccl_declares(+Unit, +Name, -Item): the item declaring Name, here or in an
%% include, depth first in file order
ccl_declares(unit(Is), Name, Item) :- !, ccl_items_declare(Is, Name, Item).
ccl_declares(partial(U, _, _), Name, Item) :- ccl_declares(U, Name, Item).
ccl_items_declare([I|_], Name, I) :- ccl_item_declares(I, Name), !.
ccl_items_declare([include(_, _, file(_, _, U))|_], Name, Item) :- ccl_declares(U, Name, Item), !.
ccl_items_declare([_|T], Name, Item) :- ccl_items_declare(T, Name, Item).
ccl_item_declares(function(_, _, _, Name, _, _, _), Name).
ccl_item_declares(declaration(_, _, _, Ds), Name) :- memberchk(var(Name, _, _), Ds).
ccl_item_declares(typedef(_, Ds), Name) :- memberchk(var(Name, _, _), Ds).
