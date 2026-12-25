%% test/flow.pl -- the flow gate's Prolog half (0.144), run by test/flow.sh.
%%
%% cocolog's library(flow/chart) reads a program and says, WITHOUT RUNNING
%% IT, what will go wrong: a call nothing answers, a predicate defined twice,
%% a clause no call can reach, an argument free where a builtin needs it
%% bound, a recursion that never reads any input -- each at its file, line
%% and column. A chart starts at one call pattern, and a library file has no
%% one entry, so each file is charted from a ROOT that calls every predicate
%% the file defines, each argument `?'.
%%
%%   fg_roots_main(+Files, +Dir)
%%       for each file F, Dir/<F's base name> holds F's text and, after it,
%%       the root '$fg_all'(A1, ..., AN) :- ( p1(A1, ...) ; ... ), N the
%%       file's largest arity, and Dir/roots.txt a line `BASE N K', K the
%%       predicates the root calls. The root comes after the text, so every
%%       line keeps its number. Dir/twice.txt holds each predicate that two
%%       of the files define, a line `Name/Arity FILE ...' (fg_twice/2, 0.223).
%%
%%   fg_roots_main(+Files, +join(Base, Parts), +Dir)
%%       ... and the files Parts JOINED, in their order, into Dir/Base, with
%%       one root after them that calls every predicate they define: a line
%%       `Base N K' more in Dir/roots.txt, and Dir/joined.txt a line `FILE
%%       FIRST LAST' for each part, the lines of Dir/Base its text holds, by
%%       which test/flow.sh puts each finding back at its part's own line
%%       (0.230: the desugaring's seventeen files charted as ONE program).
%%
%%   fg_findings_main(+Src, +N, +Loads, +Mods, +Out)
%%       Src charted from '$fg_all'/N, the files in Loads loaded first
%%       (the rest of the compiler: a call into it is then no unknown
%%       procedure) and the modules' Cicili sources in Mods read for their C
%%       predicates, and each finding written to Out, a line each, its fields
%%       apart by a tab: KIND SEVERITY IN LINE COL TEXT. A finding in the
%%       root itself is the gate's own making and is left out.
%%
%% WHAT THE CHART IS TOLD (cocolog 1.11.4, 0.146): modules(Mods) gives it
%% cicilang's own C predicates (ccl_lex_native/6 ...), each ("name" N
%% c_function) row of a module's source with the modes its header's `;;;;
%% name(+A, -B)' line gives; and the predicates the compiler declares AS IT
%% RUNS -- dynamic/1 of a written name, an assert of a written head,
%% cpp_reset/1, a declarer of its own, called with one -- count as declared,
%% which the chart finds in the source, in the files Loads names and in the
%% libraries the modules' Prolog halves load. Before 1.11.4 this file wrote
%% both itself (0.144): the rows from the modules' sources, and a `:-
%% dynamic' line for each of 73 tables, without which 1221 of ccl_cpp.pl's
%% 1291 findings were unknown procedures.

:- use_module(library(stream)).

fg_roots_main(Files, Dir) :- fg_roots_main(Files, none, Dir).

fg_roots_main(Files, Join, Dir) :-
    atom_concat(Dir, '/roots.txt', RF),
    open(RF, write, RS),
    fg_root_files(Files, Dir, RS, FPs),
    (   Join = join(Base, Parts) -> fg_join(Parts, Dir, Base, RS) ; true ),
    close(RS),
    fg_twice(FPs, Dir).

fg_root_files([], _, _, []).
fg_root_files([F|Fs], Dir, RS, [F-Ps|FPs]) :- fg_root_file(F, Dir, RS, Ps), fg_root_files(Fs, Dir, RS, FPs).

fg_root_file(F, Dir, RS, Ps) :-
    fg_defined(F, Ps),
    fg_max_arity(Ps, 0, N),
    fg_base_name(F, Base),
    atomic_list_concat([Dir, '/', Base], Out),
    read_file_to_codes(F, Codes0), fg_ascii(Codes0, Codes),
    open(Out, write, S),
    format(S, "~s", [Codes]),
    (   append(_, [0'\n], Codes) -> true ; nl(S) ),
    fg_root_args(1, N, Args),
    atomic_list_concat(Args, ',', ArgText),
    (   N =:= 0 -> format(S, "~n'$fg_all' :-~n    (   ", [])
    ;   format(S, "~n'$fg_all'(~w) :-~n    (   ", [ArgText])
    ),
    fg_root_calls(Ps, S, first),
    format(S, "~n    ).~n", []),
    close(S), fg_heads(F, Ps, Dir),
    length(Ps, K),
    format(RS, "~w ~w ~w~n", [Base, N, K]).

%% A CHART LOADS THE REST OF THE COMPILER IN SHORT (1.6.218): of a file that it does not chart it asks which predicates the file
%% defines and which tables its clauses declare as they run, and it read the library's ten megabytes for them, twice, and held each
%% clause at once -- 110 s of a chart's 125, and past the stack's 2 GB for the largest five. Dir/heads/F declares each
%% predicate that a file of the library defines, a predicate that is there and whose answer is not known: the chart analysed each through
%% its clauses, the whole compiler in each chart; fg_declared_main(+Files, +Out) writes the tables, once, each `'$fg_declares' :- dynamic(N/A).'.
%% test/flow.sh puts Dir/heads on the library path before the library
fg_heads(F, Ps, Dir) :-
    (   sub_atom(F, _, _, _, '/library/ccl_')
    ->  fg_base_name(F, Base), atomic_list_concat([Dir, '/heads/', Base], Out), open(Out, write, S),
        atom_concat('$fg_', Base, D), forall(member(N/A, Ps), format(S, "~q :- dynamic(~q/~w).~n", [D, N, A])),
        close(S)
    ;   true ).

%% ... by cocolog's own reading of what a goal declares (library(flow/read)'s flow_goal_declares/2 and its kin), a term at a time, none
%% kept: the first pass finds the goals that declare a written name and the program's own declarers, the second the declarers' calls
:- dynamic('$fg_key'/1).
:- dynamic('$fg_declarer'/4).
fg_declared_main(Files, Out) :-
    forall(member(F, Files), fg_declared_pass(one, F)),
    forall(member(F, Files), fg_declared_pass(two, F)),
    findall(K, '$fg_key'(K), Ks), msort(Ks, Ks1), open(Out, write, S),
    forall(member(N/A, Ks1), format(S, "'$fg_declares' :- dynamic(~q/~w).~n", [N, A])),
    close(S).
fg_declared_pass(W, F) :- open(F, read, S), fg_declared_terms(S, W), close(S).
fg_declared_terms(S, W) :- repeat, read_term(S, T, []), ( T == end_of_file -> ! ; fg_declared_term(W, T), fail ).
fg_declared_term(W, (:- D)) :- !, forall(flow_body_goal(D, G), fg_declared_goal(W, none, G)).
fg_declared_term(W, T) :- ( flow_scan_clause(T, none, c(_, _, H, B)) -> forall(flow_body_goal(B, G), fg_declared_goal(W, H, G)) ; true ).
fg_declared_goal(one, H, G) :-
    forall(( flow_goal_declares(G, Ks), member(K, Ks) ), fg_key(K)),
    (   H \== none, nonvar(H), flow_goal_declarer(G, H, Sp) -> functor(H, N, A), assertz('$fg_declarer'(N, A, H, Sp)) ; true ).
fg_declared_goal(two, _, G) :-
    (   callable(G) -> functor(G, N, A), copy_term(G, G1), forall(( '$fg_declarer'(N, A, G1, Sp), flow_spec_keys(Sp, Ks), member(K, Ks) ), fg_key(K)) ; true ).
fg_key(K) :- ( '$fg_key'(K) -> true ; assertz('$fg_key'(K)) ).

%% A COPY HOLDS ASCII ALONE (1.6.207), an `x' for each character past it, so each column stays: the chart cuts a clause's text out of
%% the file by stream_position/2, which counts bytes, and the file's codes are characters, so that after a comment with an accent
%% each text began that much late, and a clause that did not fit its text was dropped with no word (cocolog 4.2.1's flow_read_terms/9).
%% `ccl_pointers([]) --> [].' was one, and the chart held that no declarator is ever read
fg_ascii([], []).
fg_ascii([C|Cs], [D|Ds]) :- ( C > 127 -> D = 0'x ; D = C ), fg_ascii(Cs, Ds).

fg_base_name(F, Base) :-
    atomic_list_concat(Parts, '/', F),
    last(Parts, Base).

%% THE PARTS JOINED (0.230): each part's text in its order, a newline after one that ends without it, then the root
%% over every predicate they define; each part's line range is counted as its text is written
fg_join(Parts, Dir, Base, RS) :-
    atomic_list_concat([Dir, '/', Base], Out),
    atom_concat(Dir, '/joined.txt', JF),
    open(Out, write, S),
    open(JF, write, JS),
    fg_join_parts(Parts, S, JS, 1, [], Ps0),
    close(JS),
    reverse(Ps0, Ps),
    fg_max_arity(Ps, 0, N),
    fg_root_args(1, N, Args),
    atomic_list_concat(Args, ',', ArgText),
    (   N =:= 0 -> format(S, "~n'$fg_all' :-~n    (   ", [])
    ;   format(S, "~n'$fg_all'(~w) :-~n    (   ", [ArgText])
    ),
    fg_root_calls(Ps, S, first),
    format(S, "~n    ).~n", []),
    close(S),
    length(Ps, K),
    format(RS, "~w ~w ~w~n", [Base, N, K]).

fg_join_parts([], _, _, _, Ps, Ps).
fg_join_parts([F|Fs], S, JS, First, Acc0, Ps) :-
    fg_defined(F, FPs),
    fg_add_new(FPs, Acc0, Acc1),
    read_file_to_codes(F, Codes0), fg_ascii(Codes0, Codes),
    format(S, "~s", [Codes]),
    (   append(_, [0'\n], Codes) -> true ; nl(S) ),
    fg_newlines(Codes, 0, NL0),
    (   append(_, [0'\n], Codes) -> NL = NL0 ; NL is NL0 + 1 ),
    Last is First + NL - 1,
    format(JS, "~w ~w ~w~n", [F, First, Last]),
    Next is Last + 1,
    fg_join_parts(Fs, S, JS, Next, Acc1, Ps).

%% the predicates not yet met, kept newest first as fg_read_heads/3 keeps them
fg_add_new([], Acc, Acc).
fg_add_new([PI|PIs], Acc0, Acc) :- ( memberchk(PI, Acc0) -> Acc1 = Acc0 ; Acc1 = [PI|Acc0] ), fg_add_new(PIs, Acc1, Acc).

fg_newlines([], N, N).
fg_newlines([C|Cs], N0, N) :- ( C =:= 0'\n -> N1 is N0 + 1 ; N1 = N0 ), fg_newlines(Cs, N1, N).

%% every Name/Arity the file's clauses define, in the order they first stand
%% (a grammar rule's arity is its nonterminal's plus 2)
fg_defined(F, Ps) :-
    open(F, read, S),
    fg_read_heads(S, [], Ps0),
    close(S),
    reverse(Ps0, Ps).

fg_read_heads(S, Acc, Ps) :-
    read_term(S, T, []),
    (   T == end_of_file
    ->  Ps = Acc
    ;   (   fg_head_pi(T, PI), \+ memberchk(PI, Acc) -> Acc1 = [PI|Acc] ; Acc1 = Acc ),
        fg_read_heads(S, Acc1, Ps)
    ).

fg_head_pi((:- _), _) :- !, fail.
fg_head_pi((H --> _), N/A) :- !, fg_head(H, H1), functor(H1, N, A0), A is A0 + 2.
fg_head_pi((H :- _), N/A) :- !, fg_head(H, H1), functor(H1, N, A).
fg_head_pi(H, N/A) :- fg_head(H, H1), functor(H1, N, A).

fg_head((H, _), H) :- !.
fg_head(H, H).

fg_max_arity([], N, N).
fg_max_arity([_/A|Ps], N0, N) :- N1 is max(N0, A), fg_max_arity(Ps, N1, N).

fg_root_args(I, N, []) :- I > N, !.
fg_root_args(I, N, [A|As]) :- atom_concat('A', I, A), I1 is I + 1, fg_root_args(I1, N, As).

fg_root_calls([], _, _).
fg_root_calls([Name/A|Ps], S, Pos) :-
    (   Pos == first -> true ; format(S, "~n    ;   ", []) ),
    (   A =:= 0
    ->  format(S, "~q", [Name])
    ;   fg_root_args(1, A, As),
        atomic_list_concat(As, ',', AT),
        format(S, "~q(~w)", [Name, AT])
    ),
    fg_root_calls(Ps, S, next).

%% A PREDICATE IN TWO FILES (0.223). cocolog has one namespace, so a predicate whose clauses stand in two files of the
%% library -- or in a gate program and the library it is loaded with -- is one predicate read from two places, and no
%% chart sees it: a chart reads one file, the rest loaded. Since 0.223 the desugaring is seventeen files, and a clause
%% put into the wrong one is what a `discontiguous' finding is inside one file. Dir/twice.txt gets a line `Name/Arity
%% FILE ...' for each such predicate, and test/flow.sh holds it empty. Two gate programs may share a name: each is
%% loaded with the library alone.
fg_twice(FPs, Dir) :-
    findall(PI-F, ( member(F-Ps, FPs), member(PI, Ps) ), Pairs0),
    msort(Pairs0, Pairs),
    fg_pi_groups(Pairs, Groups),
    atom_concat(Dir, '/twice.txt', TF),
    open(TF, write, S),
    forall(( member(PI-Fs, Groups), Fs = [_, _|_], once(( member(F1, Fs), fg_library_file(F1) )) ),
           ( format(S, "~q", [PI]), forall(member(F, Fs), format(S, " ~w", [F])), nl(S) )),
    close(S).

%% the sorted PI-File pairs grouped by PI: PI-[File, ...]
fg_pi_groups([], []).
fg_pi_groups([PI-F|Ps], [PI-[F|Fs]|Gs]) :- fg_pi_rest(PI, Ps, Fs, Rest), fg_pi_groups(Rest, Gs).

fg_pi_rest(PI, [PI1-F|Ps], [F|Fs], Rest) :- PI1 == PI, !, fg_pi_rest(PI, Ps, Fs, Rest).
fg_pi_rest(_, Rest, [], Rest).

%% a file of library/, by the directory it stands in
fg_library_file(F) :- atomic_list_concat(Parts, '/', F), append(_, [library, _], Parts), !.

fg_findings_main(Src, N, Loads, Mods, Out) :-
    flow_graph('$fg_all'/N, G, [source(Src), load(Loads), modules(Mods)]),
    once(fg_findings(G, Fs)),   % this file's own chart loads its copy beside it, so each clause here stands twice, and each walk answered twice a panel (1.6.210)
    open(Out, write, S),
    forall(( member(F, Fs), F = finding(_, _, _, _, In, _, _, _), In \== '$fg_all'/N ),
           fg_finding_line(S, F)),
    close(S).

%% library(flow/findings)'s flow_findings/2 with no copy of the graph (1.6.207): each findall/3 there copies its goal, the panels
%% in it, and the largest charts -- ccl_ir.pl's and the desugaring's, each some 1.4 GB since the library doubled -- passed the
%% stack limit of 2 GB in the first of them. The same steps over the same helpers: a walk of the panels that keeps the terms it
%% stands on, and one panel in each findall/3
fg_findings(graph(_, Src, Panels, Ids, Docs), Fs) :-
    fg_panels(Panels, own, Own0),
    (   flow_graph_lanes(Ids, []) -> Own = Own0
    ;   empty_assoc(Seen0), flow_first_pairs(Own0, Seen0, Own) ),
    fg_panels(Panels, root, Roots),
    fg_panel_findings(Own, Src, Docs, KFs0),
    fg_goal_findings(Roots, KFsR),
    fg_left_recursion(Own, Ids, KFs1),
    (   flow_graph_lanes(Ids, []), flow_graph_link_rows(Ids, []) -> KFs2 = []   % no thread, nothing to ask of one
    ;   append(Own, Roots, Mine), flow_thread_findings(Mine, Panels, Ids, KFs2) ),
    fg_discontiguous(Own, Src, KFsD),
    append([KFs0, KFsR, KFs1, KFs2, KFsD], KFs3),
    keysort(KFs3, KFs),
    flow_number_findings(KFs, 1, Fs0), fg_called_all(Fs0, Panels, Fs).
fg_panels([], _, []).
fg_panels([P|Ps], K, Out) :- ( fg_panel(K, P) -> Out = [P|Out1] ; Out = Out1 ), fg_panels(Ps, K, Out1).
fg_panel(own, panel(I, _, K, _, _, rows(_), _, _)) :- I > 0, memberchk(K, [user, dynamic]).
fg_panel(root, panel(_, _, lane(_, _), _, _, rows(_), _, _)).
fg_panel_findings([], _, _, []).
fg_panel_findings([P|Ps], Src, Docs, KFs) :- findall(Key-F, flow_panel_finding(P, Src, Docs, Key, F), New), append(New, KFs1, KFs), fg_panel_findings(Ps, Src, Docs, KFs1).
%% ... a recursion that never reads input: an edge a row, without its clause's text, and each cycle asked of the panels where they stand
fg_left_recursion(Own, Ids, KFs) :- fg_left_edges(Own, Ids, PEs0), keysort(PEs0, PEs), flow_group(PEs, Grouped), list_to_assoc(Grouped, Es), fg_cycles(Own, Es, Own, KFs).
fg_left_edges([], _, []).
fg_left_edges([P|Ps], Ids, PEs) :- P = panel(I, K, X, CM, Y, rows(Rows), Z, W), fg_row_edges(Rows, panel(I, K, X, CM, Y, Z, W), Ids, PEs, PEs1), fg_left_edges(Ps, Ids, PEs1).
fg_row_edges([], _, _, Es, Es).
fg_row_edges([R|Rs], P, Ids, Es0, Es) :- P = panel(I, K, X, CM, Y, Z, W),
    (   flow_left_edge(panel(I, K, X, CM, Y, rows([R]), Z, W), Ids, I, Q, Map, GId, CI0) -> exclude(fg_text, CI0, CI), Es0 = [I-e(I, Q, Map, GId, CI)|Es1] ; Es0 = Es1 ), fg_row_edges(Rs, P, Ids, Es1, Es).
fg_text(text(_)).
fg_cycles([], _, _, []).
fg_cycles([panel(P, _, _, _, _, _, _, _)|Ps], Es, Own, KFs) :- ( get_assoc(P, Es, _), flow_lr_cycle(P, Es, Own, K, F) -> KFs = [K-F|KFs1] ; KFs = KFs1 ), fg_cycles(Ps, Es, Own, KFs1).
%% ... and the clauses that are not together
fg_discontiguous(Own, Src, KFs) :- fg_keys(Own, KIs0), keysort(KIs0, KIs), flow_first_panels(KIs, Firsts),
    ( Firsts == [] -> KFs = [] ; flow_clause_seq(Src, Seq, Decl), flow_clause_index(Seq, Ix), fg_splits(Firsts, Ix, Decl, Own, KFs) ).
fg_keys([], []).
fg_keys([panel(I, K, _, _, _, _, _, _)|Ps], [K-I|KIs]) :- fg_keys(Ps, KIs).
fg_splits([], _, _, _, []).
fg_splits([K-I|KIs], Ix, Decl, Own, KFs) :-
    (   get_assoc(K, Ix, Cls), flow_disc_runs(K, Cls, Runs), Runs = [_, _|_], ( flow_twice_finding(K, I, Own, Cls, Runs, J, F) -> true ; \+ memberchk(K, Decl), flow_disc_finding(K, I, Own, Runs, J, F) )
    ->  KFs = [k(I, J, 0)-F|KFs1] ; KFs = KFs1 ), fg_splits(KIs, Ix, Decl, Own, KFs1).
%% A DEAD CLAUSE IS DEAD FOR A CALL PATTERN, SO THE FINDING NAMES A CALL OF THAT PATTERN (1.6.218): its caller, the root where no other is
fg_called_all([], _, []).
fg_called_all([F0|Fs0], Panels, [F|Fs]) :-
    (   F0 = finding(N, unreachable_clause, S, At, In, W, Text0, See), atom_concat(P0, _, At), member(panel(I, K, _, CM, _, _, _, _), Panels), flow_panel_id(I, PId), atom_concat(PId, '.c', P0),
        fg_caller(Panels, K, CM, By)
    ->  atomic_list_concat([Text0, ' -- called so in ', By], Text), F = finding(N, unreachable_clause, S, At, In, W, Text, See)
    ;   F = F0 ),
    fg_called_all(Fs0, Panels, Fs).
fg_caller(Panels, K, CM, By) :- member(panel(_, K1, _, _, _, rows(Rows), _, _), Panels), K1 \== K, member(row(C, _, _, _, Nodes, _), Rows), fg_calls_so(Nodes, K, CM), !, ( catch(flow_pred_atom(K1, A), _, fail) -> true ; A = K1 ), format(atom(By), '~w, clause ~w', [A, C]).
fg_calls_so(T, K, CM) :- compound(T), ( T = g(_, _, CM1, _, K1, _), K1 == K, CM1 == CM -> true ; T =.. [_|As], member(A, As), fg_calls_so(A, K, CM) ), !.
fg_goal_findings([], []).
fg_goal_findings([P|Ps], KFs) :- findall(Key-F, flow_goal_findings(P, Key, F), New), append(New, KFs1, KFs), fg_goal_findings(Ps, KFs1).

fg_finding_line(S, finding(_, Kind, Sev, _, In, Where, Text, _)) :-
    (   Where = where(_, L, C) -> true ; L = 0, C = 0 ),
    (   atom(In) -> IA = In ; format(atom(IA), '~q', [In]) ),
    format(S, "~w\t~w\t~w\t~w\t~w\t~w~n", [Kind, Sev, IA, L, C, Text]).
