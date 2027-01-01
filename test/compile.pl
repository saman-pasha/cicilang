%% cicilang -- the compiler's gate, as one cocolog program: every
%% test/c/run/NAME.c read, checked, lowered, compiled and linked to
%% $CCL_TEST_TMP/NAME in ONE process over the store, so the system headers
%% are loaded once; every test/c/safe/NAME.c read and checked, expected to
%% be refused. Each line is `built NAME', `refused NAME ownership(K, N)',
%% `compiled NAME' (a safe one that was not refused), or `FAIL NAME: what'.
%% test/compile.sh runs it, then runs the binaries and compares; the names in
%% $CCL_TEST_SKIP, the fixtures whose NAME.needs this box's C library does not
%% meet, it builds not at all (0.224).
%%
%%   CCL_TEST_ROOT=<repo> CCL_TEST_TMP=<dir> cocolog --embed <store> query "ensure_loaded('test/compile.pl'), compile_main"

:- use_module(library(cicilang)).
:- use_module(library(os)).

compile_main :-
    os_env('CCL_TEST_ROOT', Root), os_env('CCL_TEST_TMP', D),
    atom_concat(Root, '/test/c/run', RunDir), atom_concat(Root, '/test/c/safe', SafeDir),
    c_sources(RunDir, Runs0), c_sources(SafeDir, Safes),
    ( catch(os_env('CCL_TEST_SKIP', S), _, fail) -> atomic_list_concat(Skip, ' ', S) ; Skip = [] ),
    findall(N, ( member(N, Runs0), \+ memberchk(N, Skip) ), Runs),
    build_all(Runs, RunDir, D),
    refuse_all(Safes, SafeDir),
    write('done'), nl.

c_sources(Dir, Names) :-
    directory_files(Dir, Fs), findall(N, ( member(F, Fs), atom_concat(N, '.c', F) ), Ns0), sort(Ns0, Names).

build_all([], _, _).
build_all([N|Ns], Dir, D) :- build_one(N, Dir, D), build_all(Ns, Dir, D).
build_one(N, Dir, D) :-
    atomic_list_concat([Dir, '/', N, '.c'], Src), atomic_list_concat([D, '/', N, '.o'], Obj), atomic_list_concat([D, '/', N], Bin),
    c_level(Dir, N),                                                             % NAME.std holds C's level for the fixtures that need one (-std=c23)
    (   catch(( cicilang_ast(Src, A), cicilang_ir([A], IR), cicilang_compile(IR, Obj, ['-O1']), cicilang_link([Obj], [], Bin) ), E, (write('FAIL '), write(N), write(': '), write(E), nl, fail))
    ->  write('built '), write(N), nl
    ;   true ).

c_level(Dir, N) :- atomic_list_concat([Dir, '/', N, '.std'], F),
    (   exists_file(F), read_file_to_codes(F, Cs), atom_codes(A, Cs), atom_number_prefix(A, V) -> nb_setval('$ccl_c_std', V),
        ( ccl_c_year(V, Y), Y < 2023, sub_atom(A, 0, 6, _, '-std=c') -> nb_setval('$ccl_trigraphs', yes) ; nb_setval('$ccl_trigraphs', no) ),   % an ISO level before C23 reads trigraphs, as bin/cicilang's -std=c17 does, C99's by its year (0.221)
        ( sub_atom(A, 0, 6, _, '-std=c') -> nb_setval('$ccl_iso', yes) ; nb_setval('$ccl_iso', no) )   % an ISO level predefines __STRICT_ANSI__, as bin/cicilang's -std=c17 and -std=c23 do (0.214)
    ;   nb_setval('$ccl_c_std', 17), nb_setval('$ccl_trigraphs', no), nb_setval('$ccl_iso', no) ).
atom_number_prefix(A, V) :- atom_codes(A, Cs), findall(C, ( member(C, Cs), C >= 0'0, C =< 0'9 ), Ds), Ds \== [], number_codes(V, Ds).
refuse_all([], _).
refuse_all([N|Ns], Dir) :- refuse_one(N, Dir), refuse_all(Ns, Dir).
refuse_one(N, Dir) :-
    atomic_list_concat([Dir, '/', N, '.c'], Src), c_level(Dir, N),   % NAME.std its level, C17 where there is none, not the last built fixture's (1.6.218)
    (   catch(( cicilang_ast(Src, A), cicilang_ir([A], _) ), E, true)
    ->  (   var(E) -> write('compiled '), write(N), nl
        ;   E = error(ownership(K, V, _), _) -> write('refused '), write(N), write(' ownership('), write(K), write(','), write(V), write(')'), nl
        ;   write('FAIL '), write(N), write(': '), write(E), nl )
    ;   write('FAIL '), write(N), write(': the read or the check failed'), nl ).
