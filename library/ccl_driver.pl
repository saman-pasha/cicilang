%% cicilang -- library(ccl_driver): what the `cicilang' command does, once
%% bin/cicilang has read its arguments the way clang reads them.
%%
%%   ccl_drive(+Inputs, +Options)
%%     Inputs   files: .c (read, checked, lowered), .ll (compiled as IR),
%%              .o .a .so .dylib (handed to the linker)
%%     Options  compile_only (-c), assembly (-S), emit_llvm (-emit-llvm),
%%              syntax_only (-fsyntax-only), ast (-ast-dump), out(File) (-o),
%%              opt(Flag) ('-O2' ...), include(Dir) (-I), link(Flag) (-l -L
%%              -shared -framework ...), verbose (-v)
%%
%% Every .c goes through cicilang_ast, cicilang_ir and cicilang_compile; then, unless
%% -c, -S, -emit-llvm or -fsyntax-only, everything links into one output
%% (a.out when -o is not given), as clang does. A diagnostic is printed as
%% clang prints one -- file:line: error: what -- and the run ends `cicilang: N
%% error(s)'; a clean run ends `cicilang: ok'.

:- use_module(library(process)).

ccl_drive(A, B) :- A = [_], ccl_alike_door(ccl_drive), !, ccl_alike_command(ccl_drive(A, B)).   % one file: refused with other words than its own, it is told of as it stands (library(ccl_alike))
ccl_drive(Inputs, Options0) :- dr_arch_opts(Options0, Options), once(dr_drive(Inputs, Options)).          % one answer: the query loop would re-run a second
%% -arch AS CLANG'S DRIVER TAKES IT (1.6.186; its Darwin toolchain's getArchTypeForMachOArchName): the architecture of an Apple
%% system's triple, the command's or a Mac host's -- x86_64, x86_64h, arm64 or arm64e in place of the triple's own, an x86 iOS its
%% simulator --; on any other target clang's `unsupported option '-arch' for target 'T'', a name that clang does not know `invalid
%% arch name '-arch N'', clang's 32-bit names refused by name; two of them are a universal binary, whose runs bin/cicilang makes (1.6.214). It was `unknown argument: '-arch''. AS CLANG ORDERS THEM (1.6.187; the mac job over 1.6.186, and its probes): on a target
%% that is not an Apple system's each -arch flag is `unsupported option', whatever its name, a 32-bit name's and two flags' among
%% them; on an Apple system's each name that clang does not know is its own `invalid arch name', in the command's order, before any
%% refusal by name, and the triple's architecture is the first name that clang knows, else `unknown', which the SDK's words name
%% (`arch_triple/1', dr_sdk_words/1); one name twice is one build
dr_arch_opts(Os0, Os) :- findall(A, member(arch(A), Os0), As), As \== [], !,
    (   memberchk(target(T0), Os0) -> Given = yes
    ;   catch(ccl_host_os(darwin), _, fail), catch(( ccl_llvm_ready, ccl_llvm_triple(T0) ), _, fail) -> Given = host
    ;   Given = no ),
    (   Given \== no, dr_apple_triple(T0, _, _, _, _)
    ->  list_to_set(As, Us), findall(arch_err(invalid_arch(N)), ( member(N, As), \+ dr_arch_known(N) ), Es),
        (   Es \== [] -> ( member(N1, As), dr_arch_known(N1) -> true ; N1 = unknown ), append(Os0, [arch_triple(N1)|Es], Os)
        ;   Us = [_, _|_] -> ( member(A, Us), dr_arch_32(A) -> append(Os0, [arch_err(arch_not_lowered(A))], Os) ; append(Os0, [arch_err(arch_universal)], Os) )   % each other pair is bin/cicilang's, a run an architecture (1.6.214)
       
        ;   Us = [A], dr_arch_32(A) -> append(Os0, [arch_err(arch_not_lowered(A))], Os)
        ;   Us = [A], atomic_list_concat([_|R], '-', T0), atomic_list_concat([A|R], '-', T1),
            ( Given == yes -> findall(O, ( member(O0, Os0), ( O0 = target(_) -> O = target(T1) ; O = O0 ) ), Os) ; append(Os0, [target(T1)], Os) ) )
    ;   ( Given == no -> dr_cpu_triple(T) ; T = T0 ), findall(arch_err(unsupported_option('-arch', T)), member(_, As), Es), append(Os0, Es, Os) ).
dr_arch_opts(Os, Os).
dr_arch_known(A) :- memberchk(A, [x86_64, x86_64h, arm64, arm64e]), !.
dr_arch_known(A) :- dr_arch_32(A).
dr_arch_32(A) :- memberchk(A, [i386, arm64_32, armv4t, armv5, armv6, armv6m, armv7, armv7em, armv7k, armv7m, armv7s]).
dr_drive(Inputs, Options) :-
    dr_setup(Options, Flags), nb_setval('$ccl_children', opts(Options)),   % a cold library header read by a process of its own (0.188)
    dr_mj_write(Options),   % the compilation database's entries (1.6.185)
    dr_sdk_words(Options),   % the SDK's words of a Darwin target (1.6.173)
    (   nb_getval('$dr_errors', N0), N0 > 0 -> Objects = []     % A FLAG'S ERROR STOPS THE BUILD (1.6.48), as clang's driver stops: an unknown triple, a CPU flag
    ;   dr_out_dir_missing(Options, Out0, Dir0)
    ->  dr_error(Out0, 0, ['unable to open the output file: no such directory ''', Dir0, '''']), Objects = []
    ;   dr_inputs(Inputs, Options, Flags, Objects) ),
    nb_getval('$dr_errors', N),
    (   N > 0 -> true
    ;   ( dr_no_link(Options) ; Objects == [] ) -> true
    ;   ( memberchk(out(Out), Options) -> true ; Out = 'a.out' ),
        findall(F, ( member(link(F), Options), \+ dr_link_dropped(F) ), LinkFlags0), dr_rtlib_link(Options, RtFs), append(LinkFlags0, RtFs, LinkFlags),   % ... and the runtime library's (1.6.185)   % ... a Darwin version's flag none of a link on Linux, which gcc's cc refuses (1.6.174)
        dr_say(['link ', Out]),
        dr_catch(cicilang_link(Objects, LinkFlags, Out), E, dr_report(Out, E)) ),
    nb_getval('$dr_errors', N1),
    ( N1 =:= 0 -> write('cicilang: ok') ; write('cicilang: '), write(N1), write(' error(s)') ), nl.
%% A COMPILATION DATABASE'S ENTRY A FILE (1.6.185; clang's -MJ, its Driver's dumpCompilationDatabase): `{ "directory": D, "file": F,
%% "output": O, "arguments": [...]},' a line, the file truncated by the run, `-' the standard output; the arguments are the command's
%% own path, -xc or -xc++, the input, -o and the output, C++'s --driver-mode=g++, the mode's flag -- -c, -S, -E, -fsyntax-only with no
%% output, each in its place among the command's other words as bin/cicilang gives them, or after them a link's -dumpdir and its
%% output's stem, a temporary object the output --, and --target= the triple, normalized as clang normalizes it: a Linux triple of three parts `A-unknown-linux-gnu'
dr_mj_write(Options) :- memberchk(mj(File, Mode, Out, Lang, Cmd, Dir, Ins, Rest), Options), !,
    dr_mj_triple(Options, Pre, T), atom_concat('--target=', T, TA0), append(Pre, [TA0], TA), ( Lang = cpp-_ -> XL = '-xc++' ; XL = '-xc' ),
    findall(Line, ( member(In, Ins), dr_mj_entry(Mode, Out, Lang, Cmd, Dir, In, XL, Rest, TA, Line) ), Lines), atomic_list_concat(Lines, Text),
    ( File == '-' -> write(Text) ; catch(( open(File, write, S), write(S, Text), close(S) ), _, dr_error(File, 0, ['cannot open the compilation database\'s file'])) ).
dr_mj_write(_).
dr_mj_entry(Mode, Out0, Lang, Cmd, Dir, In, XL, Rest, TA, Line) :-
    file_base_name(In, B), ( file_name_extension(Stem, _, B) -> true ; Stem = B ),
    (   Mode == syntax -> O = none, MF = []
    ;   Mode == c -> ( Out0 \== '' -> O = Out0 ; atom_concat(Stem, '.o', O) ), MF = []
    ;   Mode == 'S' -> ( Out0 \== '' -> O = Out0 ; memberchk('-emit-llvm', Rest) -> atom_concat(Stem, '.ll', O) ; atom_concat(Stem, '.s', O) ), MF = []
    ;   Mode == 'E' -> ( Out0 \== '' -> O = Out0 ; O = '-' ), MF = []
    ;   ( Out0 \== '' -> atom_concat(Out0, '-', DD) ; DD = 'a-' ), MF = ['-dumpdir', DD],   % the output as the command writes it, its directory and its extension kept, `a-' with none (1.6.187: `-o b.out' was `b-')
        dr_mj_tmp(Stem, O) ),
    ( Lang = _-gxx -> DM = ['--driver-mode=g++'] ; DM = [] ),
    ( O == none -> OA = [] ; OA = ['-o', O] ),
    append([[Cmd, XL, In], OA, DM, Rest, MF, TA], Args), maplist(dr_json_str, Args, AJs), atomic_list_concat(AJs, ', ', AJ),   % the mode's flag in its place among the words, a link's -dumpdir after them
    maplist(dr_json_str, [Dir, In], [DJ, FJ]),
    ( O == none -> OJ = '' ; dr_json_str(O, OJ0), atomic_list_concat([' "output": ', OJ0, ','], OJ) ),
    atomic_list_concat(['{ "directory": ', DJ, ', "file": ', FJ, ',', OJ, ' "arguments": [', AJ, ']},\n'], Line).
dr_json_str(A, J) :- atom_codes(A, Cs), foldl(dr_json_code, Cs, [], Rs), reverse(Rs, Es), atom_codes(E, Es), atomic_list_concat(['"', E, '"'], J).
dr_json_code(0'", R0, [0'", 0'\\|R0]) :- !.
dr_json_code(0'\\, R0, [0'\\, 0'\\|R0]) :- !.
dr_json_code(C, R0, [C|R0]).
dr_mj_triple(Options, Pre, T) :- ( nb_current('$ccl_target', target(_, _, T0)), atom(T0) -> true ; catch(ccl_llvm_triple(T0), _, fail) -> true ; T0 = 'x86_64-pc-linux-gnu' ),
    (   dr_apple_triple(T0, Ar, P, V, Env) -> dr_vendor(T0, Vd), dr_mj_apple(Options, Ar, Vd, P, V, Env, Pre, T)
    ;   Pre = [], atomic_list_concat(Ps, '-', T0), ( Ps = [A, linux, G] -> atomic_list_concat([A, unknown, linux, G], '-', T) ; Ps = [A, linux] -> atomic_list_concat([A, unknown, linux], '-', T) ; T = T0 ) ).
%% ... AN APPLE SYSTEM'S TRIPLE AS CLANG'S DRIVER WRITES IT (1.6.186; its Darwin::AddDeploymentTarget and ComputeEffectiveClangTriple),
%% the triple after the version flags and the environment's version: aarch64 is arm64, macos macosx, the version three numbers -- a
%% darwin triple's its macOS by the darwin number, 10.(N-4) below 20 and N-9 from 20 on, 10.4 with none, and the word
%% -mmacos-version-min= of it; an environment variable's the word of its platform with its text, visionOS's none; with no version the
%% platform's first, macOS 10.4, iOS 7.0 (an x86 simulator's 5.0), tvOS 0.0, watchOS 2.0, visionOS 1.0, DriverKit 19.0 -- and an x86-64
%% triple's -m64 before the version's word. It was the command's own triple
%% ... AND UNDER AN SDK (1.6.187; clang's AddDeploymentTarget and inferDeploymentTargetFromSDK): $SDKROOT, an absolute path that is
%% there and not `/', is `-isysroot' and its path after -m64 where the command gives no -isysroot, and a `darwin' triple's version is
%% the macOS SDK's -- its settings' `Version', else its name's digits --, before the darwin number
dr_mj_apple(Options, Ar0, Vd, P, V, Env, Pre, T) :- ( Ar0 == aarch64 -> Ar = arm64 ; Ar = Ar0 ), ( sub_atom(Ar, 0, _, _, x86_64) -> M64 = ['-m64'] ; M64 = [] ),
    ( \+ memberchk(isysroot(_), Options), catch(ccl_sdkroot(SR0), _, fail) -> SR = ['-isysroot', SR0] ; SR = [] ),
    (   P == darwin
    ->  (   catch(pp_sdk_macos(VS), _, fail) -> Ns = VS
        ;   V == '' -> Ns = [10, 4]
        ;   atomic_list_concat([D0|_], '.', V), atom_number(D0, D), ( D >= 20 -> M is D - 9, Ns = [M] ; N is D - 4, Ns = [10, N] ) ),
        atomic_list_concat(Ns, '.', W), atom_concat('-mmacos-version-min=', W, F), Vw = [F], P1 = macos
    ;   ( dr_mj_env_word(Options, P, Vw) -> true ; Vw = [] ), P1 = P,
        (   V \== '' -> dr_vmin_parts(V, Ns)
        ;   dr_mj_first(P, Ar, Env, Ns) ) ),
    append(Ns, [0, 0, 0], [X1, X2, X3|_]), ( P1 == macos -> Pw = macosx ; Pw = P1 ), ( Env == '' -> E = '' ; atom_concat('-', Env, E) ),
    atomic_list_concat([Ar, '-', Vd, '-', Pw, X1, '.', X2, '.', X3, E], T), append([M64, SR, Vw], Pre).
dr_mj_first(macos, _, _, [10, 4]).
dr_mj_first(ios, Ar, Env, Ns) :- ( Env == simulator, sub_atom(Ar, 0, _, _, x86_64) -> Ns = [5, 0] ; Ns = [7, 0] ).
dr_mj_first(tvos, _, _, [0, 0]).
dr_mj_first(watchos, _, _, [2, 0]).
dr_mj_first(xros, _, _, [1, 0]).
dr_mj_first(driverkit, _, _, [19, 0]).
%% ... the environment's version over a darwin triple that no flag gave a version, by the variable of its platform
dr_mj_env_word(Options, P, [F]) :- memberchk(target(TV), Options), dr_apple_triple(TV, _, darwin, _, _),
    \+ ( member(cpu(C), Options), ( dr_vmin_kind(Pfx, _, _), atom_concat(Pfx, _, C) ; atom_concat('-mtargetos=', _, C) ) ),
    dr_vmin_env(P, N), catch(os_env(N, EV), _, fail), atom(EV), EV \== '', memberchk(P-Pfx, [macos-'-mmacos-version-min=', ios-'-mios-version-min=', tvos-'-mtvos-version-min=', watchos-'-mwatchos-version-min=']), !,
    atom_concat(Pfx, EV, F).
%% ... A LINK'S TEMPORARY OBJECT AS CLANG NAMES IT (1.6.186; llvm::sys::fs::createTemporaryFile): `$TMPDIR/STEM-XXXXXX.o', six hex digits
%% of chance, the directory /tmp where $TMPDIR is not set and its last `/' not doubled; it was cocolog's `/tmp/coco_STEM_PID_N.o', and
%% on a Mac `$TMPDIR//coco_...'
dr_mj_tmp(Stem, O) :- ( catch(os_env('TMPDIR', D0), _, fail), atom(D0), D0 \== '' -> true ; D0 = '/tmp' ), dr_mj_noslash(D0, D),
    random(R), K is truncate(R * 16777216), findall(C, ( member(Sh, [20, 16, 12, 8, 4, 0]), X is (K >> Sh) /\ 15, sub_atom('0123456789abcdef', X, 1, _, C) ), Cs),
    atomic_list_concat(Cs, H), atomic_list_concat([D, '/', Stem, '-', H, '.o'], O).
dr_mj_noslash(D0, D) :- atom_length(D0, L), L > 1, sub_atom(D0, _, 1, 0, '/'), !, sub_atom(D0, 0, _, 1, D1), dr_mj_noslash(D1, D).
dr_mj_noslash(D, D).
%% THE OUTPUT FILE'S DIRECTORY IS ASKED BEFORE THE BUILD (0.290): `-c ok.c -o no/such/dir/ok.o' built the whole unit and
%% then printed the embedded LLVM's own words, `LLVM: emit_failed: No such file or directory', which name no path, and
%% the run ended there with no count of its errors. The path and its directory are named, and nothing is built
dr_out_dir_missing(Options, Out, D) :-
    memberchk(out(Out), Options), atom(Out), sub_atom(Out, _, _, _, '/'), file_directory_name(Out, D), D \== '', \+ exists_directory(D).
%% THE OPTIONS AS A RUN OF THE COMMAND SETS THEM: the language and its level, another machine, the command line's macros
%% and directories, the compile's flags (0.188: a cold header's process sets them as its build does, ccl_drive_header/3)
dr_setup(Options0, Flags) :- ( memberchk(target(T0), Options0), sub_atom(T0, 0, _, _, x86_64), sub_atom(T0, _, _, _, '-android') -> append([cpu('-msse4.2'), cpu('-mpopcnt'), cpu('-mcx16')], Options0, Options) ; Options = Options0 ),   % what Android's x86-64 has (1.6.214; clang's getX86TargetFeatures)
    ccl_ensure_globals, nb_setval('$dr_errors', 0),
    ( memberchk(lang(cpp), Options) -> nb_setval('$ccl_lang_forced', cpp), nb_setval('$ccl_lang', cpp) ; nb_setval('$ccl_lang_forced', none) ),   % cicilang++: everything C++
    ( memberchk(std(Std), Options) -> nb_setval('$ccl_std', Std) ; nb_setval('$ccl_std', 17) ),                                       % -std=c++20: the level libc++ keys on
    ( memberchk(cstd(CStd), Options) -> nb_setval('$ccl_c_std', CStd) ; nb_setval('$ccl_c_std', 17) ),                                 % -std=c23: C's own level, the forms and __STDC_VERSION__
    ( memberchk(trigraphs, Options) -> nb_setval('$ccl_trigraphs', yes) ; nb_setval('$ccl_trigraphs', no) ),                          % -std=c99/c11/c17 (ISO, not gnu) or -trigraphs: phase 1's nine sequences, as clang
    ( memberchk(iso, Options) -> nb_setval('$ccl_iso', yes) ; nb_setval('$ccl_iso', no) ),                                                % -std=c17, c23, c++20 ... (ISO, not gnu): __STRICT_ANSI__, as clang (0.214)
    ( memberchk(ftm(FT), Options) -> nb_setval('$pp_ftm', FT) ; nb_setval('$pp_ftm', []) ),                                          % a cold header's process: the program's feature-test macros (0.214, pp_ftm_find/1)
    ( memberchk(no_rtti, Options) -> nb_setval('$ccl_rtti', no) ; nb_setval('$ccl_rtti', yes) ),                                       % -fno-rtti (0.191): libc++'s no-RTTI configuration, the program's typeid refused
    ( memberchk(no_exceptions, Options) -> nb_setval('$ccl_exceptions', no) ; nb_setval('$ccl_exceptions', yes) ),                     % -fno-exceptions (0.193): libc++'s no-exceptions configuration, the program's throw and try refused
    findall(IR, member(isysroot(IR), Options), IRs), ( last(IRs, IR1) -> nb_setval('$ccl_isysroot', IR1) ; nb_setval('$ccl_isysroot', none) ),   % -isysroot and --sysroot, the last of each (1.6.174, pp_sdk_info/3, ccl_sdk_dirs/1)
    findall(SR, member(sysroot(SR), Options), SRs), ( last(SRs, SR1) -> nb_setval('$ccl_sysroot', SR1) ; nb_setval('$ccl_sysroot', none) ),
    ( memberchk(arch_err(unsupported_option(_, _)), Options) -> nb_setval('$dr_arch_unsup', yes) ; nb_setval('$dr_arch_unsup', no) ),   % -arch on a target that is not Apple's stops clang's driver before the triple (1.6.188, dr_set_target/1)
    ( dr_deploy_target(Options, Tg) -> dr_set_target(Tg), nb_setval('$dr_eff_target', Tg) ; nb_setval('$dr_eff_target', none) ),   % --target=TRIPLE (0.131): another machine's macros, headers, types, ABI, back end and linker; a Darwin one's version by -mmacos-version-min= and its kin (1.6.174)
    findall(D, ( member(O, Options), ( O = define(_) ; O = undef(_) ), D = O ), Ds), ccl_pp_cmdline(Ds),                       % -D and -U (0.112): the macros the command line defines and undefines, before every file's own
    retractall(ccl_include_dir(_)), forall(member(include(D0), Options), ( dr_sysroot_dir(D0, D), assertz(ccl_include_dir(D)) )),   % -iwithsysroot's and -iframeworkwithsysroot's under the root (1.6.176, dr_sysroot_dir/2)
    findall(D, ( member(sysdir(D0), Options), dr_sysroot_dir(D0, D) ), SyDs), nb_setval('$ccl_sys_dirs', SyDs),   % the system directories that the command names (1.6.176, ccl_sys_header/1)
    dr_inc_kinds(Options, IKs), nb_setval('$ccl_inc_kinds', IKs), ccl_include_path_reset,   % each search directory a user's or a system's, for the path's duplicates (1.6.177, ccl_dedup_dirs/3)
    findall(N, member(nostd(N), Options), NSs), nb_setval('$ccl_nostd', NSs),
    findall(m(F), ( member(preimacros(F0), Options), ( exists_file(F0) -> absolute_file_name(F0, F) ; F = F0 ) ), PMs),   % -imacros's, ahead of every -include's (1.6.178)
    findall(F, ( member(preinclude(F0), Options), ( exists_file(F0) -> absolute_file_name(F0, F) ; F = F0 ) ), PIs0), append(PMs, PIs0, PIs), nb_setval('$ccl_preincludes', PIs),
    findall(A-D, ( ( member(preinclude(F0), Options) ; member(preimacros(F0), Options) ), exists_file(F0), \+ is_absolute_file_name(F0), absolute_file_name(F0, A), atom_concat('./', F0, D) ), PDs1), findall(A-D, member(shown(A, D), Options), PDs2), append(PDs1, PDs2, PDs), nb_setval('$ccl_pre_display', PDs),
    findall(F0-L0, member(as_lang(F0, L0), Options), ALs), nb_setval('$dr_as_lang', ALs),   % -x's language of a file whose name says none, and the standard input (1.6.214)
      % their names in the words, `./w.h', as clang's lookup from the working directory writes them (1.6.180)   % -include (1.6.177, pp_preincludes/2)   % -nostdinc and its kin (1.6.177, ccl_toolchain_dirs/1)
    findall(Y-P, member(sysprefix(Y, P), Options), SPs), nb_setval('$ccl_sysprefix', SPs), nb_setval('$pp_inc_written', []),   % --system-header-prefix and --no- (1.6.177, ccl_sys_header/1)
    ( findall(W, ( member(wopt(W), Options), memberchk(W, ['system-headers', 'no-system-headers']) ), SWs), last(SWs, 'system-headers') -> nb_setval('$dr_sys_warn', yes) ; nb_setval('$dr_sys_warn', no) ),   % -Wsystem-headers, the last of it and -Wno- (1.6.177, dr_sys_word/2)
    % THIS BUILD'S -I ALONE (1.6.103): the facts are the store's, kept from build to build, and an earlier build's -I a found a/h.h for a later -I b and for none
    findall(D, member(quote_include(D), Options), QDs), nb_setval('$ccl_quote_dirs', QDs), findall(D, member(after_include(D), Options), ADs), nb_setval('$ccl_after_dirs', ADs),   % -iquote's and -idirafter's (1.6.103, ccl_resolve_include/3, ccl_include_path/1)
    ( memberchk(opt(O), Options) -> Flags0 = [O] ; Flags0 = ['-O0'] ), Flags0 = [OL], nb_setval('$ccl_opt', OL),   % -O's level, which the preprocessor's `__OPTIMIZE__' reads (1.6.161, pp_opt_table/1)
    ( nb_current('$dr_eff_target', Tg1), Tg1 \== none -> dr_llvm_triple(Tg1, Tg2), atom_concat('--target=', Tg2, TF), append(Flags0, [TF], Flags00) ; Flags00 = Flags0 ),   % the embedded LLVM's target
    dr_fflags(Options),   % the -f flags that change the build (1.6.214, ccl_fopt/2), before a header's key is asked
    dr_cpu_flags(Options, CFs), append(Flags00, CFs, Flags), ( member(CF, CFs), atom_concat('--features=', CFt, CF) -> true ; CFt = '' ), nb_setval('$ccl_ll_feats', CFt),   % ... and its CPU and features (1.6.46, 1.6.48), below
    dr_cpu_table(Options),   % ... and the CPU's macros (1.6.161, pp_cpu_table/3)
    ( memberchk(verbose, Options) -> nb_setval('$dr_verbose', yes) ; nb_setval('$dr_verbose', no) ),
    findall(NB, member(no_builtin(NB), Options), NBs), nb_setval('$ccl_no_builtin', NBs),   % -fno-builtin, -ffreestanding, -fno-builtin-NAME (1.6.196, ir_lib_known/1)
    ( memberchk(aligned_alloc, Options) -> nb_setval('$ccl_aligned_alloc', yes) ; nb_setval('$ccl_aligned_alloc', no) ), ( findall(SD, member(static_dtors(SD), Options), SDs), last(SDs, no) -> nb_setval('$ccl_no_static_dtors', yes) ; nb_setval('$ccl_no_static_dtors', no) ), ( findall(FV, member(visibility(FV), Options), FVs), last(FVs, FV1) -> nb_setval('$ccl_fvis', FV1) ; nb_setval('$ccl_fvis', none) ), ( findall(ME, member(math_errno(ME), Options), MEs), last(MEs, ME1) -> nb_setval('$ccl_math_errno', ME1) ; nb_setval('$ccl_math_errno', def) ), ( ccl_fopt(errno, EV), EV \== default -> nb_setval('$ccl_math_errno', EV) ; true ),   % ... and by the flags' one table, -Ofast's too (1.6.214)
      % -fvisibility=K, the last (1.6.196, ir_vis_word/5)
    % -faligned-allocation (1.6.164, cpp_aligned_check/1)
    ( findall(EL, member(error_limit(EL), Options), ELs), last(ELs, EL1), integer(EL1) -> nb_setval('$dr_error_limit', EL1) ; nb_setval('$dr_error_limit', 19) ),   % -ferror-limit=N, the last; clang's driver gives 19 (1.6.169, dr_error_count/0)
    ( memberchk(no_warnings, Options) -> nb_setval('$dr_no_warnings', yes) ; nb_setval('$dr_no_warnings', no) ),   % -w: no warning said (1.6.102, dr_pp_warnings/0)
    findall(W, member(wopt(W), Options), WOs), ( WOs == [] -> WAs = [], WUs = [] ; ensure_loaded(library(ccl_wgroups)), dr_wflags(WOs, WAs, WUs) ),   % the -W flags in their order (1.6.119, 1.6.120, dr_warn_state/2)
    nb_setval('$dr_wacts', WAs), dr_wextra, nb_setval('$dr_wunknown', WUs), nb_setval('$dr_chain_owed', none), nb_setval('$dr_werrors', 0),
    forall(member(c_as_cpp(_), Options), dr_driver_warn(deprecated, ['treating \'c\' input as \'c++\' when in C++ mode, this behavior is deprecated'])),   % A .c INPUT OF cicilang++ (1.6.186): clang++'s driver word, an input each; -x c++ before it says none
    forall(member(h_as_cpp(_), Options), dr_driver_warn(deprecated, ['treating \'c-header\' input as \'c++-header\' when in C++ mode, this behavior is deprecated'])),
    dr_opt_words(Options), dr_other_words(Options), dr_fflag_words(Options), dr_link_words(Options),   % the words of the flags (1.6.214), after the -W flags are read
    dr_deploy_say(Options),   % the words of a Darwin version's flags (1.6.174, dr_deploy_target/2), after the -W flags are read
    dr_cpu_other_flags(Options),   % an x86-64 feature flag on another architecture's target (1.6.166), after the -W flags are read
    dr_rtlib_flags(Options),   % the runtime library (1.6.185)
    ( memberchk(syntax_only, Options) -> nb_setval('$ccl_codegen', no) ; nb_setval('$ccl_codegen', yes) ),   % -fsyntax-only generates no code: what clang says only as it generates code it says not (1.6.59, ir_codegen_off/0)
    nb_setval('$ccl_debug', none), nb_setval('$ccl_debug_kind', none).
%% A DIRECTORY UNDER THE ROOT (1.6.176; clang's -iwithsysroot and -iframeworkwithsysroot, InitHeaderSearch's AddPath): an
%% absolute name is joined to the root, a relative one stays; the root of a Darwin target is its headers' (ccl_root/1:
%% -isysroot, $SDKROOT, --sysroot), another target's -isysroot, else its --sysroot -- clang's cc1 -isysroot
dr_sysroot_dir(wsr(D), A) :- !, ( sub_atom(D, 0, 1, _, '/'), dr_withsysroot(R) -> atom_concat(R, D, A) ; A = D ).
dr_sysroot_dir(fw(D0), fw(D)) :- !, dr_sysroot_dir(D0, D).
dr_sysroot_dir(D, D).
%% ... AND EACH ONE A USER'S OR A SYSTEM'S (1.6.177): `include(D)' that `sysdir(D)' follows is a system directory's -- -isystem's,
%% -iwithsysroot's, -iframework's, -cxx-isystem's, $C_INCLUDE_PATH's --, any other a user's -- -I's, -F's, $CPATH's
dr_inc_kinds([], []).
dr_inc_kinds([include(D0), sysdir(D0)|Os], [sys(D)|Ks]) :- !, dr_sysroot_dir(D0, D), dr_inc_kinds(Os, Ks).
dr_inc_kinds([include(D0)|Os], [usr(D)|Ks]) :- !, dr_sysroot_dir(D0, D), dr_inc_kinds(Os, Ks).
dr_inc_kinds([_|Os], Ks) :- dr_inc_kinds(Os, Ks).
dr_withsysroot(R) :- ccl_root_os(darwin), !, ccl_root(R).
dr_withsysroot(R) :- ( nb_current('$ccl_isysroot', R), R \== none -> true ; nb_current('$ccl_sysroot', R), R \== none ), atom(R).
%% THE OBJECT'S CPU AND ITS FEATURES, AS CLANG READS THE FLAGS (1.6.46, the owner's decision: clang's default, the host's on
%% -march=native; 1.6.48): the embedded LLVM takes clang's default CPU for the triple where no flag names one
%% (module/ccl_llvm.cicili), `--cpu=NAME' and `--features=+a,+b'. On x86 the last -march= names the CPU -- `native' the
%% host's CPU and its features, `x86-64-v3', `skylake' --, and each -mcpu= is clang's `unsupported option '-mcpu=' for
%% target 'x86_64-pc-linux-gnu''. On aarch64 the last -mcpu= names the CPU and the last -march= an architecture, whose
%% features are clang 23's for it (dr_arm_arch/2), the CPU the triple's default where no -mcpu= names one: an architecture
%% that clang 23 does not take is its `unsupported argument 'armv8.10-a' to option '-march='', `native' on a triple of
%% another architecture than the host's the same words of the host's CPU, and an extension after `+' -- `armv8.2-a+crypto',
%% `cortex-a72+crypto' -- is refused by name, since no table here holds its features. Until 1.6.47 a -march= on aarch64
%% named nothing, a -mcpu= on x86 was dropped, and `cortex-a72+crypto' was a CPU's name that LLVM did not know
dr_cpu_flags(Options, Fs) :- findall(X, member(cpu(X), Options), Xs),
    ( dr_cpu_x86 -> dr_cpu_x86_flags(Xs, Fs1), dr_cpu_ignored(Xs) ; dr_cpu_arm_flags(Xs, Fs0), dr_cpu_outline(Xs, Fs0, Fs1), nb_setval('$dr_ignored', []) ),
    ( dr_cpu_tune(Xs, T) -> atom_concat('--tune=', T, TF), append(Fs1, [TF], Fs) ; Fs = Fs1 ).
%% THE TUNING CPU IS -mtune='S (1.6.165; clang's getTuneCPU, module/ccl_llvm.cicili's `--tune='): the last -mtune=, `native' the
%% host's CPU, each function's "tune-cpu". -mtune= was checked and went to the link alone, and every function was tuned for its
%% CPU: `-mtune=atom' gave no division the byte division's bypass that clang's has. Clang's own defaults -- x86's `generic'
%% where no -march= names a CPU, an Apple arm64 Mac's `apple-m5' -- are set on no function: LLVM's default tuning gives the same
%% instructions on the step's probes, and a copy that set x86's changed none
dr_cpu_tune(Xs, T) :- dr_cpu_last('-mtune=', Xs, TN), !, ( TN == native -> \+ dr_cpu_other_arch, ccl_llvm_ready, catch(ccl_llvm_host_cpu(T), _, fail) ; T = TN ).
%% AARCH64'S OUTLINE ATOMICS ARE CLANG'S (1.6.164; clang's getAArch64TargetFeatures): on Linux, where the target's GCC
%% installation has the helpers (1.6.166, below), the object's features have `+outline-atomics', so that an atomic operation where the CPU has no LSE calls libgcc's `__aarch64_ldadd4_acq_rel' and its
%% kin, which pick LSE's instructions at run time where the machine has them; the last of `-moutline-atomics' and
%% `-mno-outline-atomics' turns it on or off, on Darwin too, where it is off. The object had the load-exclusive loop. On
%% x86-64 either flag is clang's `'x86_64' does not support '-mno-outline-atomics'; flag ignored [-Woption-ignored]', at each
%% input's start, and no flag of the link, where gcc's link refused it (`unrecognized command-line option')
dr_cpu_outline(Xs, Fs0, Fs) :-
    (   dr_cpu_outline_on(Xs)
    ->  (   select(F0, Fs0, Fs1), atom_concat('--features=', Ft, F0) -> atomic_list_concat(['--features=', Ft, ',+outline-atomics'], F), append(Fs1, [F], Fs)
        ;   append(Fs0, ['--features=+outline-atomics'], Fs) )
    ;   Fs = Fs0 ).
dr_cpu_outline_on(Xs) :- reverse(Xs, Rs), member(X, Rs), memberchk(X, ['-moutline-atomics', '-mno-outline-atomics']), !, X == '-moutline-atomics'.
dr_cpu_outline_on(_) :- ( nb_current('$ccl_target', target(_, O, _)) -> true ; catch(ccl_host_os(O), _, fail) ), O == linux, ( nb_current('$ccl_target', target(_, _, T)), dr_bsd(T, arm64, freebsd, _) -> true ; dr_gcc_has_outline ).
%% ... WHERE THE GCC INSTALLATION OF THE TARGET HAS THE HELPERS (1.6.166; clang's Linux::IsAArch64OutlineAtomicsDefault: libgcc has
%% them since 9.3.1): clang turns the feature on by default where the GCC installation that it finds for the triple is 9.3.1 or
%% later -- `/usr/lib/gcc-cross/aarch64-linux-gnu/13' on an x86-64 Debian box, `/usr/lib/gcc/aarch64-linux-gnu/N' on an aarch64
%% one --, and leaves it off where it finds none, a Mac's Homebrew clang for `--target=aarch64-linux-gnu' among them: the mac job
%% over 1.6.164 showed its `ldaxr' loop where the compiler called `__aarch64_ldadd4_acq_rel'. A directory named by its major
%% version alone is no older, as clang's GCCVersion orders it
dr_gcc_has_outline :- member(D, ['/usr/lib/gcc/aarch64-linux-gnu', '/usr/lib/gcc-cross/aarch64-linux-gnu', '/usr/lib/gcc/aarch64-redhat-linux', '/usr/lib/gcc/aarch64-unknown-linux-gnu',
        '/usr/lib/gcc/aarch64-suse-linux', '/usr/lib64/gcc/aarch64-suse-linux', '/usr/lib/gcc/aarch64-linux-android']),
    exists_directory(D), catch(directory_files(D, Fs), _, fail), member(V, Fs), dr_gcc_version(V, Ns), \+ dr_gcc_older(Ns, 9, 3, 1), !.
dr_gcc_version(V, Ns) :- atom(V), atomic_list_concat(Ps, '.', V), Ps \== [], catch(maplist(dr_atom_int, Ps, Ns), _, fail).
dr_atom_int(A, N) :- atom_codes(A, Cs), Cs \== [], forall(member(C, Cs), ( C >= 0'0, C =< 0'9 )), number_codes(N, Cs).
dr_gcc_older([Ma|R], Mb, Nb, Pb) :- ( Ma =\= Mb -> Ma < Mb ; R = [Na|R2] -> ( Na =\= Nb -> Na < Nb ; R2 = [Pa|_], Pa < Pb ) ; fail ).
dr_cpu_ignored(Xs) :- ( reverse(Xs, Rs), member(X, Rs), memberchk(X, ['-moutline-atomics', '-mno-outline-atomics']) -> Is = [ignored(x86_64, X)] ; Is = [] ), nb_setval('$dr_ignored', Is).
dr_ignored_say :- ( nb_current('$dr_ignored', [_|_]), \+ nb_current('$dr_no_warnings', yes), \+ dr_warn_state('option-ignored', off) -> nb_getval('$dr_ignored', Is), forall(member(ignored(A, O), Is), dr_ignored_line(A, O)) ; true ).
%% THE SDK'S WORDS OF A DARWIN TARGET (1.6.173; clang's Darwin toolchain over $SDKROOT, the mac job over 1.6.170, whose gates give
%% clang and the compiler the SDK): an SDKSettings.json that clang cannot parse is `SDK settings were ignored as
%% 'SDKSettings.json' could not be parsed [-Wdarwin-sdk-settings]', and an SDK of another platform than the target's is `using
%% sysroot for 'macOS 15.5' but targeting 'arm64-apple-ios15.0.0' [-Wincompatible-sysroot]' -- the SDK's display name, else the
%% name of its directory, and the target's triple with its version, the system's default where the triple gives none. The SDK
%% of a platform is named for it: MacOSX for macOS and Mac Catalyst, iPhone for iOS, AppleTV, Watch, XR and DriverKit; visionOS is
%% told by the settings alone, an SDK of none saying nothing of it. AFTER AN -arch THAT CLANG DOES NOT KNOW the triple's
%% architecture is the first that it knows, else `unknown' (1.6.187, dr_arch_opts/2; the mac job over 1.6.186): an SDK whose
%% settings list its architectures holds neither that name nor a 32-bit one, `using sysroot for 'macOS 15.5' but targeting
%% 'unknown-apple-macosx13.0.0'', and an SDK of no settings that clang reads takes `unknown' as an arm64 `darwin' triple's
%% (dr_sdk_unsettled/6)
dr_sdk_words(Options) :- ( nb_current('$ccl_target', target(_, O, T0)) -> O == darwin, T1 = T0 ; catch(ccl_host_os(darwin), _, fail), catch(( ccl_llvm_ready, ccl_llvm_triple(T1) ), _, fail) ), atom(T1),   % another system's target on a Mac host says none (1.6.176: a Linux target's was the SDK's settings word)
    ( memberchk(arch_triple(AT), Options) -> atomic_list_concat([_|R], '-', T1), atomic_list_concat([AT|R], '-', T) ; T = T1 ),
    catch(pp_sdk_info(_, Nm, I), _, fail), !,
    ( I == bad -> dr_driver_warn('darwin-sdk-settings', ['SDK settings were ignored as \'SDKSettings.json\' could not be parsed']) ; true ),
    (   catch(pp_apple_kind(K, Sim), _, fail), dr_sdk_family(K, Sim, Fam), ( \+ sub_atom(Nm, 0, _, _, Fam) ; I = json(_, _), dr_vendor(T, Vd), Vd \== apple ; I = json(_, _), atomic_list_concat([TA|_], '-', T), \+ memberchk(TA, [x86_64, x86_64h, arm64, arm64e, aarch64]) ), ( K == xros -> I = json(_, _) ; true ), catch(dr_sdk_target_text(T, K, Sim, TT), _, fail)   % visionOS's by the settings alone; a vendor not Apple's, whose targets the settings name not (1.6.178)
    ->  ( I = json(_, DN) -> SN = DN ; SN = Nm ), dr_driver_warn('incompatible-sysroot', ['using sysroot for \'', SN, '\' but targeting \'', TT, '\''])
    ;   I \= json(_, _), catch(pp_apple_kind(K, Sim), _, fail), dr_sdk_unsettled(T, K, Sim, Nm, SN, TT)
    ->  dr_driver_warn('incompatible-sysroot', ['using sysroot for \'', SN, '\' but targeting \'', TT, '\''])
    ;   true ).
dr_sdk_words(_).
%% ... and a macOS SDK of no settings that clang reads, for Mac Catalyst and for an arm64 `darwin' triple, as clang 23 says it:
%% `using sysroot for 'MacOSX13.3' but targeting 'arm64-apple-ios13.1.0-macabi'' by the SDK's name, and `... for 'macOS 13.3'
%% but targeting 'arm64-apple-macosx13.3.0'' by the platform's name and the SDK's version
dr_sdk_unsettled(T, _, macabi, Nm, Nm, TT) :- !, sub_atom(Nm, 0, _, _, 'MacOSX'), dr_sdk_target_text(T, ios, macabi, TT).
dr_sdk_unsettled(T, macos, no, Nm, SN, TT) :- sub_atom(Nm, 0, _, _, 'MacOSX'), pp_triple_version(T, darwin, _), atomic_list_concat([A|_], '-', T), ( memberchk(A, [arm64, arm64e, aarch64, unknown]) ; dr_vendor(T, Vd), Vd \== apple ),   % ... and an x86-64 `darwin' triple of another vendor (1.6.178), and one of no architecture that clang knows (1.6.187)
    atom_concat('MacOSX', VA, Nm), VA \== '', atom_concat('macOS ', VA, SN), dr_sdk_target_text(T, macos, no, TT).
dr_sdk_family(_, macabi, 'MacOSX') :- !.
dr_sdk_family(K, _, F) :- memberchk(K-F, [macos-'MacOSX', ios-iPhone, tvos-'AppleTV', watchos-'Watch', xros-'XR', driverkit-'DriverKit']).
dr_sdk_target_text(T, K, Sim, TT) :- atomic_list_concat([A0|_], '-', T), ( A0 == aarch64 -> A = arm64 ; A = A0 ), dr_vendor(T, Vd),   % clang's arm64 for aarch64, and the vendor as written (1.6.178)
    (   K == macos -> pp_macos_version(Mj, Mn, Sb), W = macosx
    ;   atomic_list_concat(Ps, '-', T), ( member(P, Ps), pp_apple_word(P, K, Vs), Vs \== '', atomic_list_concat(VA, '.', Vs), catch(maplist(atom_number, VA, Ns), _, fail) -> true ; pp_apple_default_version(K, Sim, A, Ns) ),
        append(Ns, [0, 0, 0], [Mj, Mn, Sb|_]), W = K ),
    ( Sim == yes -> E = '-simulator' ; Sim == macabi -> E = '-macabi' ; E = '' ),
    atomic_list_concat([A, '-', Vd, '-', W, Mj, '.', Mn, '.', Sb, E], TT).
%% the words of an old -O spelling (1.6.214; clang's driver and its cc1's): -Ofast is -O3 -ffast-math, -O4 -O3, -ON past it -O3
dr_opt_words(Options) :- forall(member(optword(W), Options), dr_opt_word(W)).
dr_opt_word(ofast) :- !, dr_driver_warn('deprecated-ofast', ['argument \'-Ofast\' is deprecated; use \'-O3\' to enable only conforming optimizations, or consult the documentation for the same behavior']).
dr_opt_word(o4) :- !, dr_driver_warn(deprecated, ['-O4 is equivalent to -O3']).
dr_opt_word(O) :- ( nb_current('$dr_no_warnings', yes) -> true ; write('warning: optimization level \''), write(O), write('\' is not supported; using \'-O3\' instead'), nl ).
dr_driver_warn(G, Parts) :- ( nb_current('$dr_no_warnings', yes) ; dr_warn_state(G, off) ), !.
dr_driver_warn(G, Parts) :- atomic_list_concat([' [-W', G, ']'], Fl), dr_warn_level(Fl, K, Fl1), write('cicilang: '), write(K), write(': '), forall(member(X, Parts), write(X)), write(Fl1), nl.
dr_ignored_line(A, O) :- dr_warn_level(' [-Woption-ignored]', K, Fl1), write('cicilang: '), write(K), write(': '''), write(A), write(''' does not support '''), write(O), write('''; flag ignored'), write(Fl1), nl.
%% AN x86-64 FEATURE FLAG ON AN AARCH64 TARGET IS CLANG'S WORDS (1.6.166; clang's target-specific options; library/ccl_cpuflags.pl's
%% `ccl_cpu_flag_other/3', clang 23's own answers by module/gen-cpuflags.sh): `-mavx2' for `--target=aarch64-linux-gnu', or on an
%% Apple silicon host with no target, is `unsupported option '-mavx2' for target 'aarch64-linux-gnu'', each such flag a line in
%% the command's order -- `-mapxf' by clang's own name of it, `-mapx-features=' --, and the few that clang only leaves unread
%% (`-msse4.2', `-m3dnow') are `argument unused during compilation: '-msse4.2' [-Wunused-command-line-argument]'. Each was
%% taken with no word, and the build went on; the mac job over 1.6.164 showed it, where the driver gate's x86 rows named no target
dr_cpu_other_flags(Options) :- \+ dr_cpu_x86, findall(X, member(cpu(X), Options), Xs), Xs \== [], catch(ensure_loaded(library(ccl_cpuflags)), _, fail), dr_cpu_triple(T), !,
    forall(( member(X, Xs), catch(ccl_cpu_flag_other(x86_64, X, Fate), _, fail) ), dr_cpu_other_say(Fate, X, T)).
dr_cpu_other_flags(Options) :- dr_cpu_x86, memberchk(cpu('-mno-fmv'), Options), !, forall(member(cpu('-mno-fmv'), Options), dr_cpu_other_say(unused, '-mno-fmv', none)).   % ... AND aarch64's -mno-fmv ON AN x86-64 TARGET (1.6.183): `argument unused during compilation', as clang
dr_cpu_other_flags(_).
%% THE FLAGS THAT CHANGE WHAT CLANG BUILDS (1.6.214; library/ccl_fflags.pl, loaded at a run's first -f, -m or such flag): the command's in
%% their order, `flags([...])', give the build's settings ('$ccl_fopts', ccl_fopt/2). A flag that is refused is refused by name; one that
%% neither the table nor clang's own list (library/ccl_flags.pl) holds is clang's `unknown argument: '-fxyzzy'', with the name that is
%% one letter from it, `; did you mean '-fwrapv'?'; a value that its flag does not take is `unsupported argument'; and one of another
%% machine's `unsupported option'. Every -f flag was accepted, a misspelled one among them, and none but a few did a thing
dr_fflags(Options) :- ( memberchk(flags(Fs), Options), Fs \== [] -> true ; nb_current('$ccl_target', target(_, linux, T)), \+ sub_atom(T, _, _, _, gnu), Fs = [] ), catch(ensure_loaded(library(ccl_fflags)), _, fail), !,
    ccl_fflags_read(Fs, Ss), nb_setval('$ccl_fopts', Ss), nb_setval('$ccl_fmacs', none), dr_san_read(Fs).
dr_fflags(_) :- nb_setval('$ccl_fopts', []), nb_setval('$ccl_fmacs', none), dr_san_read([]).
dr_fflag_words(Options) :- ( memberchk(flags(Fs), Options), Fs \== [] -> forall(member(F, Fs), ( dr_fflag_word(F) -> true ; true )), dr_fflag_sanitize(Fs) ; dr_fflag_sanitize([]) ).
dr_fflag_word(F) :- ccl_fflag_unused(F), !, dr_driver_warn('unused-command-line-argument', ['argument unused during compilation: \'', F, '\'']).
dr_fflag_word(F) :- ccl_fflag_refused(F, W), !, dr_report(cicilang, error(flag_not_done(F, W), cicilang)).
dr_fflag_word(F) :- sub_atom(F, 0, 2, _, '-m'), \+ dr_x86_flag(F, _), catch(ensure_loaded(library(ccl_flags)), _, fail), dr_flag_known(F, N, Form), Form \== sep, dr_flag_foreign(F, N), !.
dr_fflag_word(F) :- ccl_fflag_settings(F, _), !.
dr_fflag_word(F) :- ccl_fflag_plain(F), !.
dr_fflag_word(F) :- member(P, ['-fcf-protection=', '-fvisibility=']), atom_concat(P, V, F), !, write('error: invalid value \''), write(V), write('\' in \''), write(F), write('\''), nl, dr_error_silent.
dr_fflag_word(F) :- member(P, ['-fexec-charset=', '-finput-charset=']), atom_concat(P, V, F), !, ( downcase_atom(V, 'utf-8') -> true ; dr_report(cicilang, error(invalid_value(V, F), cicilang)) ).
dr_fflag_word(F) :- atom_concat('-mcmodel=', V, F), !, dr_cpu_triple(T), dr_report(cicilang, error(unsupported_argument(V, '-mcmodel=', T), cicilang)).
dr_fflag_word(F) :- ccl_fflag_val(P, _, _), atom_concat(P, V, F), !, dr_report(cicilang, error(unsupported_argument(V, P), cicilang)).
dr_fflag_word(F) :- sub_atom(F, 0, 2, _, '-m'), dr_cpu_x86, dr_x86_flag(F, _), !.
dr_fflag_word(F) :- catch(ensure_loaded(library(ccl_flags)), _, fail), dr_flag_known(F, _, _), !.
dr_fflag_word(F) :- ( dr_flag_near(F, N) -> true ; N = none ), dr_report(cicilang, error(unknown_flag(F, N), cicilang)).
%% A FLAG THAT IS NO -f OR -m FLAG AND THAT THE COMMAND KNOWS NOT (1.6.214): clang's `unknown argument' where clang knows it not either,
%% else refused by name, `not lowered yet: -emit-ast, a flag of clang's'. Each was `unknown argument', clang's own flags among them
dr_other_words(Options) :- findall(F, member(other(F), Options), Fs), Fs \== [], catch(ensure_loaded(library(ccl_flags)), _, fail), !,
    forall(member(F, Fs), ( dr_flag_known(F, _, _) -> dr_report(cicilang, error(flag_not_done(F, 'a flag of clang\'s'), cicilang)) ; ( dr_flag_near(F, N) -> true ; N = none ), dr_report(cicilang, error(unknown_flag(F, N), cicilang)) )).
dr_other_words(_).
%% THE LINK'S FLAGS IN A BUILD THAT LINKS NOT (1.6.214; clang's Driver, -Wunused-command-line-argument): what the linker reads as an
%% input, `-lm: 'linker' input unused', the inputs first, and the others, `argument unused during compilation: '-s''
dr_link_words(Options) :- dr_no_link(Options), \+ memberchk(qunused, Options), !,
    forall(member(lkflag(input, T), Options), dr_driver_warn('unused-command-line-argument', [T, ': \'linker\' input unused'])),
    forall(member(lkflag(unused, T), Options), dr_driver_warn('unused-command-line-argument', ['argument unused during compilation: \'', T, '\''])).
dr_link_words(_).
dr_error_silent :- nb_getval('$dr_errors', N), N1 is N + 1, nb_setval('$dr_errors', N1).
%% THE SANITIZERS (1.6.214; clang's SanitizerArgs, library(ccl_san)): the checks of -fsanitize=undefined and of its kin are written into the
%% IR, and the runtime that clang has beside it is linked; -fsanitize=leak is the link's alone and -fsanitize=safe-stack a mark of each
%% function. One that asks a pass over the module -- address, thread, memory -- is refused by name: the flag was taken and the
%% program built without it. A name that is no sanitizer is `unsupported argument'
dr_san_read(Fs) :- nb_setval('$san_set', []), nb_setval('$san', no), nb_setval('$san_libs', none), nb_setval('$san_marks', []), nb_setval('$san_bad', []), \+ ( member(F, Fs), sub_atom(F, _, _, _, sanitize) ), !.
dr_san_read(Fs) :- ensure_loaded(library(ccl_san)), ccl_san_flags(Fs, s(On0, Fatal0, Trap0, Min)), findall(K, ( member(K, On0), K \== all, ccl_sanitizer(K) ), On1),
    ( nb_current('$ccl_opt', '-O0') -> subtract(On1, ['object-size'], On2) ; On2 = On1 ), ( ccl_fopt(wrap, yes) -> subtract(On2, ['signed-integer-overflow'], On) ; On = On2 ),
    findall(K, ( member(K, On), \+ san_done(K) ), Bad), nb_setval('$san_bad', Bad), ( memberchk(all, Fatal0) -> Fatal = On ; Fatal = Fatal0 ), ( memberchk(all, Trap0) -> Trap = On ; Trap = Trap0 ),
    findall(K, ( member(K, On), san_ub(K) ), Us), nb_setval('$san_set', Us), nb_setval('$san_fatal', Fatal), nb_setval('$san_trap', Trap), nb_setval('$san_minimal', Min), nb_setval('$san_off', []), nb_setval('$san_marks', On), ( Us == [] -> nb_setval('$san', no) ; nb_setval('$san', on) ),
    findall(L, dr_san_lib(On, Us, Trap, Min, L), Ls), nb_setval('$san_libs', Ls).
dr_fflag_sanitize(Fs) :-
    forall(( member(F, Fs), member(O, ['-fsanitize=', '-fno-sanitize=', '-fsanitize-recover=', '-fno-sanitize-recover=', '-fsanitize-trap=', '-fno-sanitize-trap=']), atom_concat(O, V, F), atomic_list_concat(Ns, ',', V), member(S, Ns), ( S == all -> O == '-fsanitize=' ; \+ ccl_sanitizer(S) ) ), dr_report(cicilang, error(unsupported_argument(S, O), cicilang))),
    ( nb_current('$san_bad', Bad), Bad \== [] -> atomic_list_concat(Bad, ',', T), atom_concat('-fsanitize=', T, FT), dr_report(cicilang, error(flag_not_done(FT, 'a check at run time'), cicilang)) ; true ),
    ( nb_current('$ccl_opt', '-O0'), dr_san_named(Fs, 'object-size') -> dr_driver_warn('invalid-command-line-argument', ['the object size sanitizer has no effect at -O0, but is explicitly enabled: -fsanitize=object-size']) ; true ).
dr_san_named(Fs, K) :- member(F, Fs), atom_concat('-fsanitize=', V, F), atomic_list_concat(Ns, ',', V), memberchk(K, Ns), !.
%% ... the runtimes that the link takes: none where each check traps
dr_san_lib(_, Us, Trap, Min, L) :- member(K, Us), \+ memberchk(K, Trap), !, ( Min == yes -> L = ubsan_minimal ; L = ubsan_standalone ).
dr_san_lib(On, _, _, _, lsan) :- memberchk(leak, On).
dr_san_lib(On, _, _, _, safestack) :- memberchk('safe-stack', On).
%% ... a -m flag of another machine's
dr_flag_foreign(F, N) :- catch(ccl_flag_not_for(N, Ss), _, fail), dr_flag_system(S), memberchk(S, Ss), !, ( dr_flag_said(F) -> true ; dr_cpu_triple(T), dr_report(cicilang, error(unsupported_option(N, T), cicilang)) ).
%% a flag of clang's by its name, or by the start of one that takes its value in the same word
dr_flag_known(F, F, Form) :- catch(ccl_clang_flag(F, Fms), _, fail), !, ( memberchk(flag, Fms) -> Form = flag ; Form = sep ).
dr_flag_known(F, N, joined) :- atom_length(F, L), K0 is L - 1, dr_flag_prefix(F, K0, N).
dr_flag_prefix(F, K, N) :- K >= 2, ( sub_atom(F, 0, K, _, P), catch(ccl_clang_flag(P, Fms), _, fail), memberchk(joined, Fms) -> N = P ; K1 is K - 1, dr_flag_prefix(F, K1, N) ).
dr_flag_system(S) :- ( nb_current('$ccl_target', target(A, O, _)) -> true ; ccl_host_arch(A), ccl_host_os(O) ), atomic_list_concat([A, '_', O], S).
%% ... said already by the words of its own kind: a feature flag of the other machine, a Darwin version's, -moutline-atomics
dr_flag_said(F) :- ( catch(ccl_cpu_flag_other(x86_64, F, _), _, fail) ; dr_vmin_kind(P, _, _), atom_concat(P, _, F) ; atom_concat('-mtargetos=', _, F) ; memberchk(F, ['-mno-fmv', '-moutline-atomics', '-mno-outline-atomics']) ), !.
%% the name of clang's one edit away (its OptTable::findNearest), the first in the list
dr_flag_near(F, N) :- atom_codes(F, Fc), length(Fc, L), catch(ccl_clang_flag(N, Fms), _, fail), ( memberchk(flag, Fms) ; memberchk(sep, Fms) ), atom_length(N, Ln), D is Ln - L, D >= -1, D =< 1, atom_codes(N, Nc), dr_edit_one(Fc, Nc), !.
dr_edit_one([C|A], [C|B]) :- !, dr_edit_one(A, B).
dr_edit_one([_|A], [_|A]) :- !.
dr_edit_one([_|A], A) :- !.
dr_edit_one(A, [_|A]).
%% THE RUNTIME LIBRARY (1.6.185; clang's -rtlib= and its ToolChain::GetRuntimeLibType): libgcc, compiler-rt or platform, the last
%% the build's. aarch64 reads it at compile time, for its multiversioning line (pp_fmv/0): another name is `invalid runtime library
%% name in argument '-rtlib=foo'', libgcc on a Darwin target `unsupported runtime library 'libgcc' for platform 'darwin''; x86-64
%% reads it at the link alone, so a build that links not says `argument unused during compilation' of each, and a link the errors.
%% The link through gcc's cc takes compiler-rt's builtins by the archive of the tree's clang, ahead of gcc's own; a Mac's cc takes
%% compiler-rt, the platform's (dr_rtlib_link/2). It was `unknown argument'
dr_rtlib_flags(Options) :- findall(V-Sp, member(rtlib(V, Sp), Options), Rs), Rs \== [], !, last(Rs, VL-SpL), nb_setval('$ccl_rtlib', VL),
    ( nb_current('$ccl_target', target(_, O, _)) -> ( O == darwin -> Dw = yes ; Dw = no ) ; catch(ccl_host_os(darwin), _, fail) -> Dw = yes ; Dw = no ),
    (   dr_cpu_x86, dr_no_link(Options) -> forall(member(_-Sp, Rs), dr_cpu_other_say(unused, Sp, none))
    ;   \+ memberchk(VL, [libgcc, 'compiler-rt', platform]) -> dr_report(cicilang, error(rtlib_invalid(SpL), cicilang))
    ;   VL == libgcc, Dw == yes -> dr_report(cicilang, error(rtlib_platform(libgcc, darwin), cicilang))
    ;   true ).
dr_rtlib_flags(_) :- nb_setval('$ccl_rtlib', none).
dr_rtlib_link(Options, Fs) :- findall(V, member(rtlib(V, _), Options), Vs), last(Vs, 'compiler-rt'), \+ catch(ccl_host_os(darwin), _, fail), !,   % a Mac's cc takes the platform's, compiler-rt, the one that a Darwin target takes
    ( dr_rt_builtins(A) -> Fs = [A] ; dr_error(cicilang, 0, ['compiler-rt\'s builtins are not found under the LLVM trees']), Fs = [] ).
dr_rtlib_link(_, []).
dr_rt_builtins(A) :- ( nb_current('$ccl_target', target(Ar, _, _)) -> true ; catch(ccl_host_arch(Ar), _, fail) ), ( Ar == arm64 -> An = aarch64 ; An = Ar ),
    catch(ccl_llvm_roots(Rs), _, fail), member(R, Rs), atom_concat(R, '/lib/clang', CD), exists_directory(CD), catch(directory_files(CD, Ns), _, fail),
    member(N, Ns), N \== '.', N \== '..', atomic_list_concat([CD, '/', N, '/lib/linux/libclang_rt.builtins-', An, '.a'], A), exists_file(A), !.
dr_cpu_other_say(unsupported(N), _, T) :- dr_report(cicilang, error(unsupported_option(N, T), cicilang)).
dr_cpu_other_say(unused, X, _) :- ( nb_current('$dr_no_warnings', yes) -> true ; dr_warn_state('unused-command-line-argument', off) -> true
    ; dr_warn_level(' [-Wunused-command-line-argument]', K, Fl1), write('cicilang: '), write(K), write(': argument unused during compilation: '''), write(X), write(''''), write(Fl1), nl ).
%% THE CPU WHOSE MACROS THE BUILD PREDEFINES (1.6.161; pp_cpu_table/3): x86-64's last `-march=', aarch64's last `-march=' or else
%% its last `-mcpu=', a name that clang knows with no extension after a `+'; `native' the host CPU's name (1.6.165), `generic'
%% and none keep the target's
dr_cpu_table(Options) :- findall(X, member(cpu(X), Options), Xs),
    (   dr_cpu_x86, dr_cpu_last('-march=', Xs, N) -> ( N == native -> ( dr_native_cpu(H) -> Tab = cpu(x86_64, march, H) ; Tab = none ) ; dr_cpu_known(x86_64, march, N) -> Tab = cpu(x86_64, march, N) ; Tab = none )   % `native' the host's (1.6.165)
    ;   dr_cpu_x86 -> ( dr_apple_cpu(A2, Fl2, C2), dr_cpu_known(A2, Fl2, C2) -> Tab = cpu(A2, Fl2, C2) ; Tab = none )   % an Apple triple's default CPU where it is not the Mac's (1.6.164)
    ;   dr_cpu_last('-march=', Xs, A) -> ( A == native -> ( dr_native_arm_cpu(H) -> Tab = cpu(aarch64, mcpu, H) ; Tab = none ) ; \+ sub_atom(A, _, _, _, '+'), dr_arm_arch(A, _) -> Tab = cpu(aarch64, march, A) ; dr_arm_exts(A, A0, _), dr_arm_march_ok(A) -> Tab = cpu(aarch64, march, A0) ; Tab = none )
    ;   dr_cpu_last('-mcpu=', Xs, C) -> ( C == native -> ( dr_native_arm_cpu(H) -> Tab = cpu(aarch64, mcpu, H) ; Tab = none ) ; C \== generic, \+ sub_atom(C, _, _, _, '+'), dr_cpu_known(aarch64, mcpu, C) -> Tab = cpu(aarch64, mcpu, C) ; dr_cpu_mcpu_exts(C, C0, _, _), C0 \== generic, dr_arm_mcpu_ok(C) -> Tab = cpu(aarch64, mcpu, C0) ; Tab = none )
    ;   dr_apple_cpu(A2, Fl2, C2), dr_cpu_known(A2, Fl2, C2) -> Tab = cpu(A2, Fl2, C2)
    ;   Tab = none ),
    ( Tab = cpu(_, _, _) -> catch(ensure_loaded(library(ccl_cpumacros)), _, true) ; true ), nb_setval('$ccl_cpu_tab', Tab),
    (   dr_cpu_x86 -> ( dr_cpu_last('-march=', Xs, native), dr_native_flags(Fl0) -> true ; Fl0 = [] ), findall(x86(X), ( member(X, Xs), dr_x86_flag(X, _) ), Fl1), append(Fl0, Fl1, Fl2), dr_x86_net(Fl2, Fl)   % ... and the feature flags' and the extensions' macros, in their order (1.6.164), after the host's (1.6.165)
    ;   dr_cpu_last('-march=', Xs, A3), dr_arm_exts(A3, A30, Es3), dr_arm_march_ok(A3) -> dr_arm_exts_net(Es3, A30, none, Fl)
    ;   \+ dr_cpu_last('-march=', Xs, _), dr_cpu_last('-mcpu=', Xs, C3), dr_cpu_mcpu_exts(C3, C30, A30, Es3), dr_arm_mcpu_ok(C3) -> dr_arm_exts_net(Es3, A30, C30, Fl)   % -mcpu=CPU+EXT's over the CPU's (1.6.165)
    ;   Fl = [] ),
    nb_setval('$ccl_cpu_flags', Fl),
    ( memberchk(cpu('-mno-fmv'), Options) -> nb_setval('$ccl_no_fmv', yes) ; nb_setval('$ccl_no_fmv', no) ).   % clang's buffer with no function multiversioning's line (1.6.183, pp_fmv/0)
%% AN APPLE TRIPLE'S DEFAULT CPU, WHERE IT IS NOT THE MAC'S (1.6.164; clang 23's getAArch64TargetCPU and getX86TargetCPU, as
%% module/ccl_llvm.cicili gives the object): `x86_64h' is `core-avx2'; an arm64 triple's `apple-a12' on visionOS and for arm64e,
%% `apple-s4' for arm64_32, `apple-s9' on watchOS and `apple-a7' on any other system but macOS, a simulator and Mac Catalyst,
%% whose `apple-m1' the target's own table gives. Their macros were the Mac's, the M1's `__ARM_FEATURE_*' and SSE4.1 alone
dr_apple_cpu(A, Fl, C) :- nb_current('$ccl_target', target(_, darwin, T)),
    (   sub_atom(T, 0, _, _, x86_64h) -> A = x86_64, Fl = march, C = 'core-avx2'
    ;   sub_atom(T, 0, _, _, x86_64), sub_atom(T, _, _, _, driverkit) -> A = x86_64, Fl = march, C = nehalem   % DriverKit's on x86-64 (1.6.176), clang's getX86TargetCPU
    ;   ( sub_atom(T, 0, _, _, arm64) ; sub_atom(T, 0, _, _, aarch64) ),
        \+ ( sub_atom(T, _, _, _, darwin) ; sub_atom(T, _, _, _, macos) ; sub_atom(T, _, _, _, simulator) ; sub_atom(T, _, _, _, macabi) ),
        A = aarch64, Fl = mcpu,
        (   ( sub_atom(T, _, _, _, xros) ; sub_atom(T, _, _, _, visionos) ; sub_atom(T, 0, _, _, arm64e) ) -> C = 'apple-a12'
        ;   sub_atom(T, 0, _, _, arm64_32) -> C = 'apple-s4'
        ;   sub_atom(T, _, _, _, watchos) -> C = 'apple-s9'
        ;   C = 'apple-a7' ) ).
%% ... IN CLANG'S ORDER, ONE FAULT A RUN (1.6.160): on x86-64 a -mcpu= is the driver's refusal, which stops the run before the
%% target is made; then the CPU of -march=, whose fault stops it before the tuning CPU is asked; then -mtune='s. On aarch64
%% -march=, or -mcpu= where no -march= is given, names the architecture, and its fault stops the run; then -mtune=, or else
%% -mcpu=, names the micro-architecture (clang's getAArch64TargetFeatures). Both were said, -mtune='s first (the mac job of
%% 1.6.158: `-march=haswell -mtune=skylake' on Apple's arm64)
dr_cpu_x86_flags(Xs, Fs) :-
    forall(( member(X, Xs), atom_concat('-mcpu=', _, X) ), ( dr_cpu_triple(T), dr_report(cicilang, error(unsupported_option('-mcpu=', T), cicilang)) )),
    (   member(X, Xs), atom_concat('-mcpu=', _, X) -> Fs = []
    ;   dr_cpu_last('-march=', Xs, N), N \== native, \+ dr_cpu_known(x86_64, march, N) -> dr_cpu_unknown(x86_64, march, N), Fs = []
    ;   ( dr_cpu_last('-mtune=', Xs, TN), TN \== native, TN \== generic, \+ dr_cpu_known(x86_64, mtune, TN) -> dr_cpu_unknown(x86_64, mtune, TN) ; true ),
        ( dr_cpu_last('-march=', Xs, N) -> atom_concat('--cpu=', N, F), Fs0 = [F] ; Fs0 = [] ),
        ( dr_apple_x86_64h -> Fh = ['-rdrnd,-aes,-pclmul,-rtm,-fsgsbase'] ; Fh = [] ),   % x86_64h's CPU without them, whichever CPU it is, as clang's (1.6.164)
        findall(Ft, ( member(X, Xs), dr_x86_flag(X, Ft) ), Fts), append(Fh, Fts, Ff),   % ... and each feature flag's, in their order (1.6.164, library/ccl_cpuflags.pl)
        ( Ff == [] -> Fs = Fs0 ; atomic_list_concat(Ff, ',', Fa), atom_concat('--features=', Fa, F1), append(Fs0, [F1], Fs) ) ).
dr_apple_x86_64h :- nb_current('$ccl_target', target(_, _, T)), atom(T), sub_atom(T, 0, _, _, x86_64h).
%% `-march=native' ON x86-64 IS THE HOST'S CPU AND ITS FEATURES, AS CLANG'S (1.6.165; clang 23's getX86TargetCPU and
%% getX86TargetFeatures, llvm::sys::getHostCPUName and getHostCPUFeatures): its macros are the host CPU's name's
%% (`library/ccl_cpumacros.pl'), then each host feature's as the -m flag that gives it or takes it away (`+avx2' -mavx2's,
%% `-avx10.2' -mno-avx10.2's), in the host's order, then the command line's feature flags; the object's features are the
%% host's, then the flags' (module/ccl_llvm.cicili). It kept the target's default CPU's macros, `x86-64''s, and a feature
%% flag beside it gave its features to no object. A host feature that no -m flag names (`+64bit', `+cx8', APX's parts) has
%% no macro of its own, as its CPU's macros hold them
dr_native_cpu(H) :- \+ dr_cpu_other_arch, ccl_llvm_ready, catch(ccl_llvm_host_cpu(H), _, fail), dr_cpu_known(x86_64, march, H).
dr_native_arm_cpu(H) :- \+ dr_cpu_other_arch, ccl_llvm_ready, catch(ccl_llvm_host_cpu(H), _, fail), dr_cpu_known(aarch64, mcpu, H).   % ... and on aarch64 the host CPU's name's, `apple-m1''s
dr_native_flags(Fl) :- \+ dr_cpu_other_arch, ccl_llvm_ready, catch(ccl_llvm_host_features(A), _, fail), catch(ensure_loaded(library(ccl_cpuflags)), _, fail),
    atomic_list_concat(Fs, ',', A), findall(x86(X), ( member(F, Fs), dr_native_flag(F, X) ), Fl).
dr_native_flag(F, X) :- atom(F), sub_atom(F, 0, 1, _, S), sub_atom(F, 1, _, 0, N), N \== '',
    ( S == '+' -> atom_concat('-m', N, X0) ; S == '-' -> atom_concat('-mno-', N, X0) ),
    ( catch(ccl_cpu_flag(x86_64, X0, F), _, fail) -> X = X0 ; catch(ccl_cpu_flag(x86_64, X, F), _, fail) -> true ).
%% AN x86-64 FEATURE FLAG AND AN aarch64 EXTENSION ARE CLANG'S (1.6.164; library/ccl_cpuflags.pl, made by module/gen-cpuflags.sh from
%% clang's -### and -E -dM): `-mavx2', `-mno-sse4.2', `-mgeneral-regs-only' and the rest of clang's list give the object their
%% features, after the CPU's, in their order, and change the predefined macros as clang's do (pp_cpu_flag_macro/2) -- `-mavx2'
%% defines `__AVX2__', `__AVX__' and the SSE levels below, `-mno-avx' takes away AVX and what depends on it --; on aarch64
%% `-march=ARCH+EXT+noEXT' adds each extension's features to the architecture's and its macros. A flag went to the link alone
%% and an extension was refused by name (`not lowered yet: an extension of -march=armv8.2-a+crypto'); an extension that clang
%% knows not is its `unsupported argument '+foo' to option '-march=''. -mcpu=CPU+EXT is refused still, as no table holds a CPU's
dr_x86_flag(X, Ft) :- atom(X), sub_atom(X, 0, 2, _, '-m'), \+ ( sub_atom(X, 0, _, _, '-march=') ; sub_atom(X, 0, _, _, '-mtune=') ; sub_atom(X, 0, _, _, '-mcpu=') ),
    catch(ensure_loaded(library(ccl_cpuflags)), _, fail), catch(ccl_cpu_flag(x86_64, X, Ft), _, fail).
%% ... EACH FEATURE'S LAST FLAG ALONE (1.6.214; clang's driver, unifyTargetFeatures): `-msse4.2 -mno-sse4.2' never turns SSE4.2 on, nor
%% SSE4.1 and SSE3 with it, whose macros stayed
dr_x86_net([], []).
dr_x86_net([x86(F)|Fs], Ns) :- dr_x86_twin(F, G), ( ( memberchk(x86(G), Fs) ; memberchk(x86(F), Fs) ) -> Ns = Ns1 ; Ns = [x86(F)|Ns1] ), dr_x86_net(Fs, Ns1).
dr_x86_twin(F, G) :- ( atom_concat('-mno-', N, F) -> atom_concat('-m', N, G) ; atom_concat('-m', N, F), atom_concat('-mno-', N, G) ).
dr_arm_exts(A, A0, Es) :- atomic_list_concat([A0|Es], '+', A), Es \== [], dr_arm_arch(A0, _).
dr_arm_ext_ok(A0, E) :- catch(ensure_loaded(library(ccl_cpuflags)), _, fail), catch(ccl_arm_ext(A0, E, _), _, fail).
%% THE EXTENSIONS THAT A LIST LEAVES ON (1.6.214; LLVM's AArch64::ExtensionSet; library/ccl_armdeps.pl, clang's own answers): `+E'
%% turns E on and what E needs, `+noX' turns X off and what needs X, and the macros are those of the set at the end over the
%% architecture's or the CPU's: `cortex-a53+sve2+nosve' has no `__ARM_FEATURE_SVE2', `cortex-a710+nosve2+sve2' has it, `+sve+nofp+fp'
%% `__ARM_FP' and no SVE. Each extension's change alone stood, the last one's of a name. Dr_arm_exts_net/4 gives the macros of the set,
%% `mac(Name, Body)', in the order of their lines: those that go with an extension of the base's that is off, but one that an extension
%% that is on gives, then those of the extensions that are on, one that others need before them, but one that a base's extension
%% that is off has a part in (bf16's of `__ARM_FEATURE_SVE_BF16')
dr_arm_exts_net([E], A, C, Fl) :- !, ( C == none -> Fl = [arm(A, E)] ; Fl = [armc(C, A, E)] ).
dr_arm_exts_net(Es, A, C, Fl) :- catch(ensure_loaded(library(ccl_armdeps)), _, fail), !, findall(E, ( ccl_arm_deps(E, _), dr_arm_ext_base(A, C, E) ), B0),
    dr_arm_exts_on(Es, B0, On), findall(X, ( member(X, B0), \+ memberchk(X, On) ), Off), ( C == none -> F = arm(A, E0) ; F = armc(C, A, E0) ),
    findall(K-X, ( member(X, Off), ccl_arm_deps(X, D), length(D, K) ), Offs0), keysort(Offs0, Offs), findall(K-E, ( member(E, On), \+ memberchk(E, B0), ccl_arm_deps(E, D), length(D, K0), K is -K0 ), Ons0), keysort(Ons0, Ons),
    findall(mac(N, T), ( member(_-X, Offs), atom_concat(no, X, E0), pp_cpu_flag_line(F, N, T), \+ ( member(E, On), once(ccl_arm_ext_macro('armv8-a', E, N, _)) ) ), M1),
    findall(mac(N, T), ( member(_-E0, Ons), pp_cpu_flag_line(F, N, T), \+ ( member(X, Off), \+ once(ccl_arm_ext_macro('armv8-a', E0, N, _)), atom_concat(no, X, NX), once(ccl_arm_ext_macro(_, NX, N, '$undef')) ) ), M2), append(M1, M2, Fl).
dr_arm_exts_net(Es, A, C, Fl) :- findall(X, ( member(E, Es), ( C == none -> X = arm(A, E) ; X = armc(C, A, E) ) ), Fl).
dr_arm_ext_base(A, C, E) :- ( ccl_arm_ext(A, E, '') -> true ; C \== none, catch(ensure_loaded(library(ccl_cpumacros)), _, fail), once(ccl_arm_ext_macro(A, E, _, _)), \+ ( ccl_arm_ext_macro(A, E, N, T), \+ ccl_cpu_macro(aarch64, mcpu, C, N, T) ) ), !.
dr_arm_exts_on([], On, On).
dr_arm_exts_on([E|Es], On0, On) :- ( atom_concat(no, X, E), ccl_arm_deps(X, _) -> dr_arm_exts_drop([X], On0, On1) ; findall(G, dr_arm_ext_needs(E, G), Gs), append(On0, [E|Gs], On2), sort(On2, On1) ), dr_arm_exts_on(Es, On1, On).
%% ... off with X all that its list names, and with each of them what its own names: `+crypto+nosha2' has no AES, as crypto's end takes both
dr_arm_exts_drop([], On, On).
dr_arm_exts_drop([X|Xs], On0, On) :- ccl_arm_deps(X, Ds0), ( X == fp -> Ds = [simd|Ds0] ; Ds = Ds0 ), findall(D, ( member(D, Ds), D \== X, memberchk(D, On0) ), Gone), findall(O, ( member(O, On0), \+ memberchk(O, Ds) ), On1), append(Gone, Xs, Ys), dr_arm_exts_drop(Ys, On1, On).
%% ... what `+E' turns on: each extension whose features are among E's own, and the floating point and NEON where E ends with them
dr_arm_ext_needs(E, G) :- ccl_arm_ext('armv8-a', E, Fe), atomic_list_concat(Es, ',', Fe), ccl_arm_deps(G, Ds), G \== E, ccl_arm_ext('armv8-a', G, Fg),
    ( Fg == '' -> memberchk(G, [fp, simd]), memberchk(E, Ds) ; atomic_list_concat(Gs, ',', Fg), \+ ( member(X, Gs), \+ memberchk(X, Es) ) ).
%% A CPU'S NAME THAT CLANG DOES NOT KNOW IS REFUSED IN ITS WORDS (1.6.126; library/ccl_cpus.pl, clang 23's own lists, loaded at a
%% run's first CPU flag): `-march=nosuch' and `-mtune=nosuch' on x86-64 are `unknown target CPU 'nosuch'' with the note of
%% the valid names in clang's order, and `-mcpu=nosuch' on aarch64 `unsupported argument 'nosuch' to option '-mcpu=''. The
%% embedded LLVM asks no name: the first stopped the run in LLVM (`64-bit code requested on a subtarget that doesn't
%% support it'), and the others built for the generic CPU with no word
dr_cpu_known(A, Fl, N) :- catch(ensure_loaded(library(ccl_cpus)), _, fail), catch(ccl_cpu(A, Fl, N), _, fail), !.
dr_cpu_unknown(A, Fl, N) :- findall(X, catch(ccl_cpu(A, Fl, X), _, fail), Ns), atomic_list_concat(Ns, ', ', L), dr_report(cicilang, error(unknown_cpu(N, L), cicilang)).
dr_cpu_arm_flags(Xs, Fs) :-
    (   dr_cpu_last('-march=', Xs, A) -> dr_cpu_arm_arch(A, Fs2), ( dr_arm_march_ok(A) -> Ok = yes ; Ok = no )
    ;   dr_cpu_last('-mcpu=', Xs, C0) -> Fs2 = [], ( dr_arm_mcpu_ok(C0) -> Ok = yes ; dr_cpu_arm_name(C0, _), Ok = no )
    ;   Fs2 = [], Ok = yes ),
    (   Ok == no -> Fs = []
    ;   dr_cpu_last('-mtune=', Xs, TN) -> ( dr_arm_mtune_ok(TN) -> true ; dr_report(cicilang, error(unsupported_argument(TN, '-mtune='), cicilang)) ),   % 1.6.126
        ( dr_cpu_last('-mcpu=', Xs, C), dr_arm_mcpu_ok(C) -> dr_cpu_arm_name(C, Fs1a), dr_cpu_arch_wins(Fs2, Fs1a, Fs1) ; Fs1 = [] ), append(Fs1, Fs2, Fs)
    ;   dr_cpu_last('-mcpu=', Xs, C) -> dr_cpu_arm_name(C, Fs1a), dr_cpu_arch_wins(Fs2, Fs1a, Fs1), append(Fs1, Fs2, Fs)
    ;   Fs = Fs2 ).
dr_arm_march_ok(A) :- A == native, !, \+ dr_cpu_other_arch.
dr_arm_march_ok(A) :- \+ sub_atom(A, _, _, _, '+'), dr_arm_arch(A, _), !.
dr_arm_march_ok(A) :- dr_arm_exts(A, A0, Es), forall(member(E, Es), dr_arm_ext_ok(A0, E)).
dr_arm_mcpu_ok(C) :- C == native, !, \+ dr_cpu_other_arch.
dr_arm_mcpu_ok(C) :- \+ sub_atom(C, _, _, _, '+'), ( C == generic ; dr_cpu_known(aarch64, mcpu, C) ), !.
dr_arm_mcpu_ok(C) :- dr_cpu_mcpu_exts(C, _, A0, Es), forall(member(E, Es), dr_arm_ext_ok(A0, E)).
dr_arm_mtune_ok(T) :- ( memberchk(T, [native, generic]) ; dr_cpu_known(aarch64, mcpu, T) ), !.
dr_cpu_arm_name(native, Fs) :- !, ( dr_cpu_other_arch -> dr_cpu_host_refused('-mcpu='), Fs = [] ; Fs = ['--cpu=native'] ).
dr_cpu_arm_name(C, Fs) :- dr_cpu_mcpu_exts(C, C0, A0, Es), !,
    (   member(E, Es), \+ dr_arm_ext_ok(A0, E) -> ( memberchk(E, [neon, noneon]) -> dr_arm_neon_word, dr_arm_neon_word ; atom_concat('+', E, PE), dr_report(cicilang, error(unsupported_argument(PE, '-mcpu='), cicilang)) ), Fs = []   % clang says neon's twice there (1.6.214)
    ;   findall(D, ( member(E, Es), ccl_arm_ext(A0, E, D), D \== '' ), Ds), atom_concat('--cpu=', C0, F0),
        ( Ds == [] -> Fs = [F0] ; atomic_list_concat(Ds, ',', Ft), atom_concat('--features=', Ft, F1), Fs = [F0, F1] ) ).
dr_cpu_arm_name(C, []) :- sub_atom(C, _, _, _, '+'), !, sub_atom(C, B, _, _, '+'), !, sub_atom(C, 0, B, _, C0), dr_report(cicilang, error(unsupported_argument(C0, '-mcpu='), cicilang)).   % `nosuch+crc', clang's words of the CPU's name
dr_cpu_arm_name(C, []) :- C \== generic, \+ dr_cpu_known(aarch64, mcpu, C), !, dr_report(cicilang, error(unsupported_argument(C, '-mcpu='), cicilang)).   % a name that clang does not know (1.6.126)
dr_cpu_arm_name(C, [F]) :- atom_concat('--cpu=', C, F).
dr_cpu_arm_arch(native, Fs) :- !, ( dr_cpu_other_arch -> dr_cpu_host_refused('-march='), Fs = [] ; Fs = ['--cpu=native'] ).
dr_cpu_arm_arch(A, Fs) :- dr_arm_exts(A, A0, Es), !,
    (   member(E, Es), \+ dr_arm_ext_ok(A0, E) -> ( memberchk(E, [neon, noneon]) -> dr_arm_neon_word ; atom_concat('+', E, PE), dr_report(cicilang, error(unsupported_argument(PE, '-march='), cicilang)) ), Fs = []
    ;   dr_arm_arch(A0, Ft0), findall(D, ( member(E, Es), ccl_arm_ext(A0, E, D), D \== '' ), Ds), atomic_list_concat([Ft0|Ds], ',', Ft), atom_concat('--features=', Ft, F), Fs = [F] ).
dr_cpu_arm_arch(A, [F]) :- dr_arm_arch(A, Ft), !, atom_concat('--features=', Ft, F).
dr_cpu_arm_arch(A, []) :- dr_report(cicilang, error(unsupported_argument(A, '-march='), cicilang)).
dr_arm_neon_word :- dr_report(cicilang, error(arm_neon_modifier, cicilang)).
dr_cpu_last(O, Xs, N) :- reverse(Xs, Rs), member(X, Rs), atom_concat(O, N, X), N \== '', !.
%% AN EXTENSION AFTER -mcpu=CPU+ IS CLANG'S (1.6.165; clang's getAArch64ArchFeaturesFromMcpu): `cortex-a72+crypto' is the CPU
%% with the extension's features of the CPU's architecture (library/ccl_cpuflags.pl), and its macros the CPU's with the
%% extension's over the CPU's -- the architecture's, or the CPU's own where clang's differ (library/ccl_cpuexts.pl,
%% pp_cpu_flag_line/3) --; an extension that clang knows not is its `unsupported argument '+foo' to option '-mcpu='', and a CPU's
%% name that it knows not its `unsupported argument 'nosuch' to option '-mcpu=''; where -march= names an architecture, its
%% features stand and -mcpu='s extensions give none, as clang's. It was refused by name, `not lowered yet: an extension of
%% -mcpu=cortex-a72+crypto'
dr_cpu_mcpu_exts(C, C0, A0, Es) :- atom(C), atomic_list_concat([C0|Es], '+', C), Es \== [], C0 \== '',
    ( C0 == generic -> A0 = 'armv8-a' ; dr_cpu_known(aarch64, mcpu, C0), catch(ensure_loaded(library(ccl_cpuexts)), _, fail), catch(ccl_arm_cpu_arch(C0, A0), _, fail) ).
dr_cpu_arch_wins(Fs2, Fs1a, Fs1) :- ( Fs2 == [] -> Fs1 = Fs1a ; exclude(dr_features_flag, Fs1a, Fs1) ).
dr_features_flag(X) :- atom_concat('--features=', _, X).
dr_cpu_triple(T) :- ( nb_current('$ccl_target', target(_, _, T)) -> true ; ccl_llvm_ready, catch(ccl_llvm_triple(T), _, fail) -> true ; T = 'x86_64-pc-linux-gnu' ).
dr_cpu_other_arch :- nb_current('$ccl_target', target(A, _, _)), catch(ccl_host_arch(H), _, fail), A \== H.
dr_cpu_host_refused(O) :- ( ccl_llvm_ready, catch(ccl_llvm_host_cpu(C), _, fail) -> true ; C = native ), dr_report(cicilang, error(unsupported_argument(C, O), cicilang)).
%% aarch64's architectures and their features, each as clang 23's -### gives them for `--target=aarch64-linux-gnu
%% -march=NAME' -- clang's `+outline-atomics' and `-fmv' apart, which are its own and no architecture's (1.6.48)
dr_arm_arch('armv8-a', '+v8a,+fp-armv8,+neon').
dr_arm_arch('armv8.1-a', '+v8.1a,+crc,+fp-armv8,+lse,+neon,+rdm').
dr_arm_arch('armv8.2-a', '+v8.2a,+crc,+fp-armv8,+lse,+neon,+ras,+rdm').
dr_arm_arch('armv8.3-a', '+v8.3a,+ccidx,+complxnum,+crc,+fp-armv8,+jsconv,+lse,+neon,+pauth,+ras,+rcpc,+rdm').
dr_arm_arch('armv8.4-a', '+v8.4a,+ccidx,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+jsconv,+lse,+neon,+pauth,+ras,+rcpc,+rdm').
dr_arm_arch('armv8.5-a', '+v8.5a,+bti,+ccidx,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+jsconv,+lse,+neon,+pauth,+predres,+ras,+rcpc,+rdm,+sb,+ssbs').
dr_arm_arch('armv8.6-a', '+v8.6a,+bf16,+bti,+ccidx,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+i8mm,+jsconv,+lse,+neon,+pauth,+predres,+ras,+rcpc,+rdm,+sb,+ssbs').
dr_arm_arch('armv8.7-a', '+v8.7a,+bf16,+bti,+ccidx,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+i8mm,+jsconv,+lse,+neon,+pauth,+predres,+ras,+rcpc,+rdm,+sb,+spe-eef,+ssbs,+wfxt').
dr_arm_arch('armv8.8-a', '+v8.8a,+bf16,+bti,+ccidx,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+hbc,+i8mm,+jsconv,+lse,+mops,+neon,+pauth,+predres,+ras,+rcpc,+rdm,+sb,+spe-eef,+ssbs,+wfxt').
dr_arm_arch('armv8.9-a', '+v8.9a,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+hbc,+i8mm,+jsconv,+lse,+mops,+neon,+pauth,+predres,+ras,+rasv2,+rcpc,+rdm,+sb,+spe-eef,+specres2,+ssbs,+wfxt').
dr_arm_arch('armv9-a', '+v9a,+bti,+ccidx,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fullfp16,+jsconv,+lse,+neon,+pauth,+predres,+ras,+rcpc,+rdm,+sb,+ssbs,+sve,+sve2').
dr_arm_arch('armv9.1-a', '+v9.1a,+bf16,+bti,+ccidx,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fullfp16,+i8mm,+jsconv,+lse,+neon,+pauth,+predres,+ras,+rcpc,+rdm,+rme,+sb,+ssbs,+sve,+sve2').
dr_arm_arch('armv9.2-a', '+v9.2a,+bf16,+bti,+ccidx,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fullfp16,+i8mm,+jsconv,+lse,+mec,+neon,+pauth,+predres,+ras,+rcpc,+rdm,+rme,+sb,+spe-eef,+ssbs,+sve,+sve2,+wfxt').
dr_arm_arch('armv9.3-a', '+v9.3a,+bf16,+bti,+ccidx,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mec,+mops,+neon,+pauth,+predres,+ras,+rcpc,+rdm,+rme,+sb,+spe-eef,+ssbs,+sve,+sve2,+wfxt').
dr_arm_arch('armv9.4-a', '+v9.4a,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mec,+mops,+neon,+pauth,+predres,+ras,+rasv2,+rcpc,+rdm,+rme,+sb,+spe-eef,+specres2,+ssbs,+sve,+sve2,+sve2p1,+wfxt').
dr_arm_arch('armv9.5-a', '+v9.5a,+bf16,+bti,+ccidx,+complxnum,+cpa,+crc,+cssc,+dit,+dotprod,+faminmax,+flagm,+fp-armv8,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+lut,+mec,+mops,+neon,+pauth,+predres,+ras,+rasv2,+rcpc,+rdm,+rme,+sb,+spe-eef,+specres2,+ssbs,+sve,+sve2,+sve2p1,+wfxt').
dr_arm_arch('armv9.6-a', '+v9.6a,+bf16,+bti,+ccidx,+cmpbr,+complxnum,+cpa,+crc,+cssc,+dit,+dotprod,+faminmax,+flagm,+fp-armv8,+fullfp16,+hbc,+hinte,+i8mm,+jsconv,+lse,+lsui,+lut,+mec,+mops,+neon,+occmo,+pauth,+predres,+ras,+rasv2,+rcpc,+rdm,+rme,+sb,+spe-eef,+specres2,+ssbs,+sve,+sve2,+sve2p1,+wfxt').
dr_arm_arch('armv9.7-a', '+v9.7a,+bf16,+bti,+ccidx,+cmpbr,+complxnum,+cpa,+crc,+cssc,+dit,+dotprod,+f16f32dot,+faminmax,+flagm,+fp-armv8,+fprcvt,+fullfp16,+hbc,+hinte,+i8mm,+jsconv,+lse,+lsui,+lut,+mec,+mops,+neon,+occmo,+pauth,+predres,+ras,+rasv2,+rcpc,+rdm,+rme,+sb,+spe-eef,+specres2,+ssbs,+sve,+sve2,+sve2p1,+sve2p2,+sve2p3,+wfxt').
dr_arm_arch('armv8-r', '+v8r,+ccidx,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fullfp16,+jsconv,+lse,+neon,+pauth,+ras,+rcpc,+rdm,+sb,+ssbs').
dr_cpu_x86 :- ( nb_current('$ccl_target', target(A, _, _)) -> true ; catch(ccl_host_arch(A), _, fail) ), memberchk(A, [x86_64, i386, i486, i586, i686]), !.
%% ONE COLD LIBRARY HEADER, READ FOR A BUILD BY A PROCESS OF ITS OWN (0.188; ccl_cold_headers_read/2): the build's options
%% set as the build sets them, then the header read as the build's prescan reads it, its summary written; it starts no
%% process of its own
ccl_drive_header(Spec, From, Options) :- once(dr_header(Spec, From, Options)).
dr_header(Spec, From, Options) :-
    dr_setup(Options, _), nb_setval('$ccl_children', none), ccl_set_lang(From),
    ( catch(ccl_header_macros_ready(Spec, From), _, fail) -> true ; true ).
dr_no_link(O) :- ( memberchk(compile_only, O) ; memberchk(assembly, O) ; memberchk(emit_llvm, O) ; memberchk(syntax_only, O) ; memberchk(ast, O) ; memberchk(preprocess, O) ), !.

%% ANOTHER MACHINE (0.131): clang's `--target=TRIPLE' names the arch and the OS -- `aarch64-linux-gnu', `arm64-apple-darwin',
%% `x86_64-linux-gnu' -- and every question of the machine that asked the host asks it now: the predefined macros
%% ('$pp_arch', '$pp_os', and the target's own table), the headers (ccl_sdk_dirs/1: the cross sysroot), long double
%% ('$ccl_ldbl': an IEEE quad on Linux aarch64), the ABI ('$ir_arch': aapcs), the embedded LLVM's triple (the compile's
%% `--target=' flag) and the linker (ccl_linker/1: the cross gcc). Each is set before anything reads it.
%% ... AND A `darwin' TRIPLE OVER A macOS SDK IS ITS VERSION'S `macosx' TRIPLE TO THE EMBEDDED LLVM (1.6.173, pp_macos_version/3):
%% clang's object of `x86_64-apple-darwin15' under $SDKROOT is macOS 15.5's on this box, the Mac's on a Mac
dr_llvm_triple(T, T2) :- catch(pp_triple_version(T, darwin, _), _, fail), catch(pp_sdk_macos(_), _, fail), atomic_list_concat([A|_], '-', T),
    catch(pp_macos_version(Mj, Mn, Sb), _, fail), !, atomic_list_concat([A, '-apple-macosx', Mj, '.', Mn, '.', Sb], T2).
%% ... AND AN APPLE TRIPLE OF NO VERSION IS ITS PLATFORM'S FIRST VERSION'S (1.6.187; clang's ComputeEffectiveClangTriple, the
%% triple that the deployment target gives cc1): `arm64-apple-macos' and `arm64-apple-darwin' are macOS 10.4's -- the host's on a
%% Mac, pp_macos_version/3 --, `arm64-apple-ios' iOS 7.0's, an x86 simulator's 5.0, watchOS 2.0, visionOS 1.0, DriverKit 19.0 and
%% tvOS 0.0 (dr_mj_first/4); the embedded LLVM writes no version's load command of a triple of no version, so the object of
%% `--target=arm64-apple-macos' had none, where clang's has `minos 11.0'
dr_llvm_triple(T, T2) :- dr_apple_triple(T, Ar, P, '', Env), dr_vendor(T, Vd),
    (   memberchk(P, [darwin, macos]) -> catch(pp_macos_version(Mj, Mn, Sb), _, fail), Ns = [Mj, Mn, Sb], W = macosx
    ;   dr_mj_first(P, Ar, Env, Ns), W = P ), !,
    append(Ns, [0, 0, 0], [X1, X2, X3|_]), ( Env == '' -> E = '' ; atom_concat('-', Env, E) ),
    atomic_list_concat([Ar, '-', Vd, '-', W, X1, '.', X2, '.', X3, E], T2).
dr_llvm_triple(T, T).
%% A DARWIN TARGET'S VERSION BY ITS FLAGS (1.6.174; clang's Darwin::AddDeploymentTarget, getDeploymentTargetFromOSVersionArg and
%% getDeploymentTargetFromTargetArg): -mmacos-version-min= (-mmacosx-version-min=), -mios-version-min= (-miphoneos-version-min=),
%% -mios-simulator-version-min= (-miphonesimulator-version-min=), -mtvos-version-min= (-mappletvos-version-min=),
%% -mtvos-simulator-version-min= (-mappletvsimulator-version-min=), -mwatchos-version-min= and -mwatchos-simulator-version-min=
%% (-mwatchsimulator-version-min=) -- the last of a platform's, iOS's and its simulator's one group. Flags of two platforms are
%% clang's `invalid argument 'A' not allowed with 'B''; over a `darwin' triple, or the host's on a Mac, the flag gives the platform,
%% its version and its simulator, `arm64-apple-ios15.0.0'; over a triple of one platform with no version, the flag of its own
%% platform gives the version; else the flag that the triple's own platform or version contradicts is `overriding 'F' option with
%% '--target=T' [-Woverriding-option]'; on Linux each is `argument unused during compilation'. A version is one to three numbers,
%% macOS's ten or more, each part below a hundred, else `invalid version number in 'F''. Every such flag was taken by nothing, and
%% `--target=arm64-apple-darwin -miphoneos-version-min=15.0' was macOS 10.4
dr_deploy_target(Options, Tg) :- nb_setval('$dr_deploy_words', []), ( memberchk(target(TV), Options) -> dr_vendor(TV, Vd) ; Vd = apple ), nb_setval('$dr_vendor', Vd),   % the triple's vendor, which the triples that the deploy writes keep (1.6.178)
    forall(member(arch_err(E), Options), dr_deploy_word(e(E))),   % -arch's words first, as clang's (1.6.186, dr_arch_opts/2)
    (   nb_current('$ccl_isysroot', IR), IR \== none, \+ exists_directory(IR), \+ exists_file(IR),
        ( memberchk(target(TT), Options) -> dr_apple_triple(TT, _, _, _, _) ; catch(ccl_host_os(darwin), _, fail) )
    ->  dr_deploy_word(w('missing-sysroot', ['no such sysroot directory: \'', IR, '\'']))   % a Darwin target's -isysroot that is not there, first, as clang's
    ;   true ),
    findall(f(F, P, Sim, V), ( member(cpu(F), Options), dr_vmin_kind(Pre, P, Sim), atom_concat(Pre, V, F) ), Fs),
    findall(e(P, N, V), ( dr_vmin_env(P, N), catch(os_env(N, V), _, fail), atom(V), V \== '' ), Es),
    findall(X, ( member(cpu(F), Options), atom_concat('-mtargetos=', X, F) ), TOs),
    (   memberchk(target(T0), Options) -> Given = given(T0)
    ;   ( Fs \== [] ; Es \== [] ; TOs \== [] ), catch(ccl_host_os(darwin), _, fail), catch(( ccl_llvm_ready, ccl_llvm_triple(HT) ), _, fail) -> Given = host(HT)
    ;   Given = none ),
    ( last(TOs, TO) -> dr_deploy_tos(Given, TO, Fs, Options, Tg) ; dr_deploy(Given, Fs, Es, Options, Tg) ).
%% ... no Darwin target: a macOS flag is unused, any other clang's `unsupported option', each in the command's order
dr_deploy(none, Fs, _, _, _) :- !, dr_cpu_triple(T), dr_vmin_other(Fs, T), fail.
%% ... A `darwin' TRIPLE WITH NO FLAG TAKES THE ENVIRONMENT'S VERSION (clang's getDeploymentTargetFromEnvironmentVariables):
%% MACOSX_DEPLOYMENT_TARGET, IPHONEOS_, TVOS_, WATCHOS_, DRIVERKIT_ and XROS_DEPLOYMENT_TARGET, an empty one none; macOS's
%% beside one of iOS, tvOS, watchOS or visionOS gives way to it on arm64 and wins on x86-64, and any other two are `conflicting
%% deployment targets, both 'A' and 'B' are present in environment', the first taken; a version that is not valid is `invalid
%% version number in 'MACOSX_DEPLOYMENT_TARGET=9'', the version as parsed, `abc' 0. On a Mac the host's triple is a `darwin' one
dr_deploy(Given, [], Es, _, Tg) :- Es \== [], ( Given = given(T0) -> true ; Given = host(T0) ), dr_apple_triple(T0, Ar, darwin, _, _), !,
    dr_env_pick(Es, Ar, e(P, N, V)), dr_vmin_parts(V, Ns), length(Ns, K),
    (   K =< 3, dr_os_valid(P, '', Ns) -> dr_vmin_triple(Ar, P, Ns, no, '', Tg1)
    ;   atomic_list_concat(Ns, '.', VT), atomic_list_concat([N, '=', VT], NV), dr_deploy_word(e(vmin_invalid(NV))), dr_vmin_triple(Ar, P, Ns, no, '', Tg1) ),
    ( dr_darwin_sdk -> Tg = Tg1 ; dr_x86_simulator(Tg1, Tg) ).   % an SDK's own environment, no x86 simulator (1.6.176)
dr_deploy(given(T0), [], _, Options, T) :- !, dr_triple_check(T0, given(T0), Options), dr_x86_simulator(T0, T).
dr_deploy(host(T0), [], _, _, T0) :- !.
dr_deploy(Given, Fs, _, Options, Tg) :- ( Given = given(T0) -> true ; Given = host(T0) ),
    (   \+ dr_apple_triple(T0, _, _, _, _) -> dr_vmin_other(Fs, T0), Tg = T0
    ;   ( dr_vmin_clash(Fs, A, B) -> dr_deploy_word(e(vmin_not_allowed(A, B))) ; true ),   % clang goes on with the first platform's flag
        dr_vmin_pick(Fs, f(F, P, Sim, V)), dr_target_spell(Given, Options, TS),
        (   V == '' -> dr_deploy_word(e(vmin_missing(F))), Tg1 = T0
        ;   dr_vmin_parts(V, Ns), length(Ns, K),
            (   dr_apple_triple(T0, Ar, darwin, _, _) -> ( K =< 3, dr_os_valid(P, '', Ns) -> dr_vmin_triple(Ar, P, Ns, Sim, '', Tg1) ; dr_deploy_word(e(vmin_invalid(F))), dr_vmin_triple(Ar, P, Ns, Sim, '', Tg1) )
            ;   dr_apple_triple(T0, Ar, P0, V0, Env),
                (   P0 == P, V0 == '' -> ( K =< 3, dr_os_valid(P, Env, Ns) -> dr_vmin_triple(Ar, P, Ns, no, Env, Tg1) ; dr_deploy_word(e(vmin_invalid(TS))), dr_vmin_triple(Ar, P, Ns, no, Env, Tg1) )   % the platform the triple's, its error the triple's
                ;   P0 == P, dr_vmin_parts(V0, N0), append(N0, [0, 0, 0], [X1, X2, X3|_]), append(Ns, [0, 0, 0], [X1, X2, X3|_]) -> Tg1 = T0, dr_triple_check(T0, Given, Options)
                ;   dr_deploy_word(w('overriding-option', ['overriding \'', F, '\' option with \'', TS, '\''])), Tg1 = T0, dr_triple_check(T0, Given, Options) ) ) ),
        dr_x86_simulator(Tg1, Tg) ).
%% ... the triple's own version where it stands: a macOS major below 10, a minor or a micro of 100 or more, a Mac Catalyst below
%% 13.1, `invalid version number in '--target=arm64-apple-macos9'', as clang's; it built
dr_triple_check(T0, Given, Options) :- dr_apple_triple(T0, _, P0, V0, Env), P0 \== darwin, V0 \== '', atomic_list_concat(Ps, '.', V0), maplist(dr_vmin_digits, Ps), maplist(atom_number, Ps, Ns0),
    append(Ns0, [0, 0, 0], [A, B, C|_]), \+ dr_os_valid(P0, Env, [A, B, C]), !, dr_target_spell(Given, Options, TS), dr_deploy_word(e(vmin_invalid(TS))).
dr_triple_check(_, _, _).
dr_target_spell(given(T0), Options, TS) :- !, ( memberchk(target_sep, Options) -> atom_concat('-target ', T0, TS) ; atom_concat('--target=', T0, TS) ).
dr_target_spell(host(T0), _, TS) :- atom_concat('--target=', T0, TS).
%% ... AND BY -mtargetos= (clang's getDeploymentTargetFromMTargetOSArg): `-mtargetos=ios15.2-simulator' over a `darwin' triple
%% is `arm64-apple-ios15.2.0-simulator', the last one's -- an OS of macos, macosx, ios, tvos, watchos, xros or visionos, its
%% version of numbers by dots, the first three taken, and a `simulator' or `macabi' environment --, no x86 simulator of its
%% own; another word is `invalid OS value', no version or another text of one `invalid version number', and the bounds of a
%% flag's version hold. With a triple of a platform it is `cannot specify '-mtargetos=ios15' along with
%% '--target=arm64-apple-macos13'', with a version flag `cannot specify 'F' along with '-mtargetos=ios15'', and on Linux it is
%% unused. It was taken by nothing
dr_deploy_tos(none, TO, _, _, _) :- !, atom_concat('-mtargetos=', TO, F), dr_deploy_word(u(F)), fail.
dr_deploy_tos(Given, TO, Fs, Options, Tg) :- ( Given = given(T0) -> true ; Given = host(T0) ), atom_concat('-mtargetos=', TO, F),
    (   \+ dr_apple_triple(T0, _, _, _, _) -> dr_deploy_word(u(F)), Tg = T0
    ;   \+ dr_apple_triple(T0, _, darwin, _, _) -> dr_target_spell(Given, Options, TS), dr_deploy_word(e(tos_with(F, TS))), Tg = T0
    ;   Fs \== [] -> ( dr_vmin_clash(Fs, A, B) -> dr_deploy_word(e(vmin_not_allowed(A, B))) ; true ), dr_vmin_pick(Fs, f(F1, _, _, _)), dr_deploy_word(e(tos_with(F1, F))),
        ( nb_getval('$dr_deploy_words', Ws0), nb_setval('$dr_deploy_words', []), dr_deploy_tos(Given, TO, [], Options, Tg2) -> Tg = Tg2 ; Tg = T0 ), nb_setval('$dr_deploy_words', Ws0)   % the -mtargetos= target that clang goes on with (1.6.176)
    ;   dr_apple_triple(T0, Ar, darwin, _, _),
        (   \+ dr_tos_os(TO, _, _) -> dr_deploy_word(e(tos_os(TO, F))), Tg = T0
        ;   dr_tos_os(TO, P, Rest), atomic_list_concat([VT|EPs], '-', Rest), ( EPs = [E1|_], memberchk(E1, [simulator, macabi]) -> Env = E1 ; Env = '' ),
            (   atomic_list_concat(Ps, '.', VT), maplist(dr_vmin_digits, Ps), maplist(atom_number, Ps, Ns0), ( length(Ns0, K), K > 3 -> length(Ns, 3), append(Ns, _, Ns0) ; Ns = Ns0 ),
                dr_os_valid(P, Env, Ns)
            ->  ( Env == simulator -> dr_vmin_triple(Ar, P, Ns, yes, '', Tg) ; dr_vmin_triple(Ar, P, Ns, no, Env, Tg) )
            ;   dr_deploy_word(e(vmin_invalid(F))), ( atomic_list_concat(Ps1, '.', VT), maplist(dr_vmin_digits, Ps1), maplist(atom_number, Ps1, Ns1) -> dr_vmin_triple(Ar, P, Ns1, no, Env, Tg) ; Tg = T0 ) ) ) ).
dr_tos_os(TO, P, Rest) :- member(W-P, [macosx-macos, macos-macos, ios-ios, tvos-tvos, watchos-watchos, xros-xros, visionos-xros]), atom_concat(W, Rest, TO), !.
dr_vmin_env(macos, 'MACOSX_DEPLOYMENT_TARGET').
dr_vmin_env(ios, 'IPHONEOS_DEPLOYMENT_TARGET').
dr_vmin_env(tvos, 'TVOS_DEPLOYMENT_TARGET').
dr_vmin_env(watchos, 'WATCHOS_DEPLOYMENT_TARGET').
dr_vmin_env(driverkit, 'DRIVERKIT_DEPLOYMENT_TARGET').
dr_vmin_env(xros, 'XROS_DEPLOYMENT_TARGET').
dr_env_pick(Es0, Ar, E) :-
    (   memberchk(e(macos, _, _), Es0), \+ \+ ( member(e(Q, _, _), Es0), memberchk(Q, [ios, tvos, watchos, xros]) )
    ->  ( ( sub_atom(Ar, 0, _, _, arm) ; sub_atom(Ar, 0, _, _, aarch64) ) -> Drop = [macos] ; Drop = [ios, tvos, watchos, xros] ),
        findall(e(P, N, V), ( member(e(P, N, V), Es0), \+ memberchk(P, Drop) ), Es1)
    ;   Es1 = Es0, Es0 = [e(_, _, V1)|Rest], forall(member(e(_, _, V2), Rest), dr_deploy_word(e(env_conflict(V1, V2)))) ),
    Es1 = [E|_].
dr_vmin_other(Fs, T) :- forall(member(f(F, P, Sim, _), Fs), ( P == macos -> dr_deploy_word(u(F)) ; dr_vmin_kind(Pre, P, Sim), dr_vmin_canon(Pre) -> dr_deploy_word(e(unsupported_option(Pre, T))) ; true )).
dr_deploy_word(W) :- nb_getval('$dr_deploy_words', Ws), append(Ws, [W], Ws1), nb_setval('$dr_deploy_words', Ws1).
%% ... said after the -W flags are read, as clang's driver says them before the compile: an error, a warning of its group, and
%% `argument unused' that -Qunused-arguments keeps quiet
dr_deploy_say(Options) :- ( nb_current('$dr_deploy_words', Ws) -> true ; Ws = [] ), nb_setval('$dr_deploy_words', []),
    forall(member(W, Ws), dr_deploy_say_(W, Options)).
dr_deploy_say_(e(E), _) :- dr_report(cicilang, error(E, cicilang)).
dr_deploy_say_(w(G, Parts), _) :- dr_driver_warn(G, Parts).
dr_deploy_say_(u(F), Options) :- ( memberchk(qunused, Options) -> true ; dr_cpu_other_say(unused, F, _) ).
%% ... AN x86 TRIPLE OF iOS, tvOS, watchOS OR visionOS IS ITS SIMULATOR (clang's canInferSimulatorFromArch): `x86_64-apple-ios17' is
%% `x86_64-apple-ios17-simulator', TARGET_OS_SIMULATOR 1, as the object's platform; it was the device's
dr_x86_simulator(T0, T) :- dr_apple_triple(T0, Ar, P, V, ''), sub_atom(Ar, 0, _, _, x86_64), memberchk(P, [ios, tvos, watchos, xros]), !,
    ( P == xros -> W = xros ; W = P ), dr_vendor(T0, Vd), atomic_list_concat([Ar, '-', Vd, '-', W, V, '-simulator'], T).
dr_x86_simulator(T, T).
%% ... a link on a host that is no Mac takes no version flag: its cc is gcc, `unrecognized command-line option'
dr_link_dropped(F) :- \+ catch(ccl_host_os(darwin), _, fail), dr_vmin_kind(Pre, _, _), atom_concat(Pre, _, F), !.
dr_vmin_kind('-mmacos-version-min=', macos, no).
dr_vmin_kind('-mmacosx-version-min=', macos, no).
dr_vmin_kind('-mios-version-min=', ios, no).
dr_vmin_kind('-miphoneos-version-min=', ios, no).
dr_vmin_kind('-mios-simulator-version-min=', ios, yes).
dr_vmin_kind('-miphonesimulator-version-min=', ios, yes).
dr_vmin_kind('-mtvos-version-min=', tvos, no).
dr_vmin_kind('-mappletvos-version-min=', tvos, no).
dr_vmin_kind('-mtvos-simulator-version-min=', tvos, yes).
dr_vmin_kind('-mappletvsimulator-version-min=', tvos, yes).
dr_vmin_kind('-mwatchos-version-min=', watchos, no).
dr_vmin_kind('-mwatchos-simulator-version-min=', watchos, yes).
dr_vmin_kind('-mwatchsimulator-version-min=', watchos, yes).
%% ... the last flag of each platform, and two platforms' flags in clang's order: macOS's beside iOS's, tvOS's or watchOS's, iOS's
%% beside tvOS's or watchOS's, tvOS's beside watchOS's
%% ... the flag's own name, in clang's `unsupported option' of another target
dr_vmin_canon(Pre) :- memberchk(Pre, ['-mios-version-min=', '-mios-simulator-version-min=', '-mtvos-version-min=', '-mtvos-simulator-version-min=', '-mwatchos-version-min=', '-mwatchos-simulator-version-min=']), !.
dr_vmin_last(Fs, P, F) :- findall(X, ( member(X, Fs), X = f(_, P, _, _) ), Xs), last(Xs, F).
dr_vmin_clash(Fs, A, B) :- dr_vmin_last(Fs, macos, f(A, _, _, _)), ( dr_vmin_last(Fs, ios, f(B, _, _, _)) -> true ; dr_vmin_last(Fs, tvos, f(B, _, _, _)) -> true ; dr_vmin_last(Fs, watchos, f(B, _, _, _)) ), !.
dr_vmin_clash(Fs, A, B) :- dr_vmin_last(Fs, ios, f(A, _, _, _)), ( dr_vmin_last(Fs, tvos, f(B, _, _, _)) -> true ; dr_vmin_last(Fs, watchos, f(B, _, _, _)) ), !.
dr_vmin_clash(Fs, A, B) :- dr_vmin_last(Fs, tvos, f(A, _, _, _)), dr_vmin_last(Fs, watchos, f(B, _, _, _)), !.
dr_vmin_pick(Fs, F) :- member(P, [macos, ios, tvos, watchos]), dr_vmin_last(Fs, P, F), !.
%% ... a version as clang's VersionTuple parses it: one to four numbers of digits, `015' 15; any other text is the version 0
%% (`-mios-version-min=abc' is iOS 0.0.0, as clang's); four numbers, a minor or a micro of 100 or more, and a macOS major below
%% 10 are `invalid version number'. A major of 100 or more clang takes, its macro's text a character past the digits
dr_vmin_parts(V, Ns) :- atomic_list_concat(Ps, '.', V), length(Ps, K), K =< 4, maplist(dr_vmin_digits, Ps), maplist(atom_number, Ps, Ns), !.
dr_vmin_parts(_, [0]).
dr_vmin_digits(P) :- atom_codes(P, Cs), Cs \== [], forall(member(C, Cs), ( C >= 0'0, C =< 0'9 )).
dr_os_valid(P, Env, Ns) :- append(Ns, [0, 0, 0], [A, B, C|_]), B < 100, C < 100, ( P == macos -> A >= 10 ; true ), ( Env == macabi -> [A, B] @>= [13, 1] ; true ).
%% ... the triple of a platform and its version, clang's: `arm64-apple-macosx12.3.0', `x86_64-apple-ios15.0.0-simulator'
%% -- AND OF A VERSION THAT IS NOT VALID, after its error, by its first three numbers (1.6.176; clang's Darwin::AddDeploymentTarget
%% goes on): `-mios-version-min=15.100' over a `darwin' triple is `arm64-apple-ios15.100.0', whose SDK's word clang says, and
%% `1.2.3.4' is `ios1.2.3'; it was the `darwin' triple, of no such word
dr_vmin_triple(Ar, P, Ns, Sim, Env, Tg) :- ( P == macos -> W = macosx ; W = P ), ( Sim == yes -> E = '-simulator' ; Env \== '' -> atom_concat('-', Env, E) ; E = '' ),
    append(Ns, [0, 0, 0], [A, B, C|_]), ( nb_current('$dr_vendor', Vd), atom(Vd) -> true ; Vd = apple ), atomic_list_concat([Ar, '-', Vd, '-', W, A, '.', B, '.', C, E], Tg).
%% ... AN SDK THAT THE COMMAND OR $SDKROOT NAMES (1.6.176; clang infers no x86 simulator from an environment variable's version
%% under one): -isysroot, --sysroot or an $SDKROOT that is there
dr_darwin_sdk :- ( nb_current('$ccl_isysroot', R), R \== none ; nb_current('$ccl_sysroot', R2), R2 \== none ; catch(ccl_sdkroot(_), _, fail) ), !.
%% ... an Apple triple's arch, platform (macos, ios, tvos, watchos, xros, driverkit, or darwin), version and environment
%% ... the vendor of an Apple system's triple: `unknown' of `x86_64-unknown-macosx12', else Apple's
dr_vendor(T, Vd) :- ( dr_apple_triple(T, _, _, _, _), atomic_list_concat([_, Vd|_], '-', T) -> true ; Vd = apple ).
dr_apple_triple(T, Ar, P, V, Env) :- atom(T), atomic_list_concat([Ar, Vd, OS|Rest], '-', T), Vd \== '', ( Rest = [Env] -> true ; Rest == [] -> Env = '' ),   % any vendor, as clang's Darwin toolchain by the OS (1.6.178)
    member(W-P, [macosx-macos, macos-macos, ios-ios, tvos-tvos, watchos-watchos, xros-xros, driverkit-driverkit, darwin-darwin]), atom_concat(W, V, OS), !.
%% ... A TRIPLE OF A MACHINE THAT CLANG KNOWS AND THIS COMPILER DOES NOT BUILD FOR IS REFUSED BY NAME (1.6.214): `riscv64-linux-gnu',
%% `x86_64-unknown-freebsd14' and `x86_64-w64-mingw32' were clang's `unknown target triple', which clang says of none of them, and
%% `aarch64_be-linux-gnu' and `arm64_32-apple-watchos' passed by their first letters and built a little-endian, 64-bit program
dr_set_target(T) :- atomic_list_concat([Ar|_], '-', T), ( dr_arch_not_done(Ar) ; sub_atom(T, _, _, 0, x32) ), !, ( nb_current('$dr_arch_unsup', yes) -> true ; dr_report(T, error(target_not_done(T), cicilang)) ).
dr_set_target(T) :-
    (   ( sub_atom(T, 0, _, _, aarch64) ; sub_atom(T, 0, _, _, arm64) ) -> A = arm64
    ;   sub_atom(T, 0, _, _, x86_64) -> A = x86_64
    ;   A = unknown ),
    (   ( sub_atom(T, _, _, _, linux) ; dr_bsd(T, A, _, _) ) -> O = linux
    ;   ( sub_atom(T, _, _, _, apple) ; sub_atom(T, _, _, _, darwin) ; sub_atom(T, _, _, _, macos) ; dr_apple_triple(T, _, _, _, _) ) -> O = darwin   % an Apple system of any vendor, `x86_64-unknown-ios15' (1.6.178)
    ;   O = unknown ),
    (   A \== unknown, O \== unknown
    ->  nb_setval('$ccl_target', target(A, O, T)), nb_setval('$pp_arch', A), nb_setval('$pp_os', O),
        ( A == arm64 -> nb_setval('$ir_arch', aapcs) ; nb_setval('$ir_arch', sysv) ),
        ( A == arm64, O == linux -> K = quad ; A == arm64 -> K = double ; K = x87 ), nb_setval('$ccl_ldbl', K)
    ;   nb_current('$dr_arch_unsup', yes) -> true   % `unsupported option '-arch'' alone, as clang's driver stops at it: `x86_64-pc-windows-msvc' (1.6.188)
    ;   A \== unknown -> dr_report(T, error(target_not_done(T), cicilang))   % a system that is none of Linux's and Apple's: clang takes any
    ;   dr_report(T, error(unknown_target(T), cicilang)) ).
%% ... FreeBSD, and NetBSD ON x86-64 (1.6.214): ELF systems whose code is that of a Linux target with no PIE by default, under their own triple and macros
%% (ccl_target_settings/3)
dr_bsd(T, A, S, V) :- A \== unknown, atom(T), atomic_list_concat(Ps, '-', T), member(P, Ps), member(S, [freebsd, netbsd]), atom_concat(S, V0, P), \+ ( S == netbsd, A == arm64 ), ( atomic_list_concat([V1|_], '.', V0), catch(atom_number(V1, V), _, fail), integer(V) -> true ; V = 0 ), !.
dr_arch_not_done(A) :- memberchk(A, [aarch64_be, aarch64_32, arm64_32, arm64ec, arm64_be, thumb, x86, amd64_x32]), !.
dr_arch_not_done(A) :- member(P, [i386, i486, i586, i686, arm, thumb, riscv, mips, powerpc, ppc, sparc, s390, systemz, wasm, loongarch, hexagon, avr, msp430, bpf, amdgcn, r600, nvptx, lanai, ve, xcore, m68k, csky, arc, spir, dxil, xtensa]),
    sub_atom(A, 0, _, _, P), \+ sub_atom(A, 0, _, _, arm64), !.
dr_inputs([], _, _, []).
dr_inputs([F|Fs], Options, Flags, Objects) :-
    dr_input(F, Options, Flags, Objects, Objects1),
    dr_inputs(Fs, Options, Flags, Objects1).
dr_input(F, _, _, Objs, Objs) :- \+ exists_file(F), F \== '/dev/null', !, dr_error(F, 0, ['no such file or directory']).   % as clang says it; a missing input compiled to `cicilang: ok' once
dr_input(F, Options, Flags, Objs, Objs1) :-
    (   dr_header_ext(F), \+ ( member(O, [syntax_only, preprocess, ast, deps(_, print)]), memberchk(O, Options) ) -> dr_report(cicilang, error(flag_not_done(F, 'a precompiled header of it'), cicilang)), Objs = Objs1   % A HEADER GIVEN AS THE INPUT (1.6.214; clang's c-header) is checked, preprocessed and dumped as a source is, which editors and build tools ask; a build of one is a precompiled header, not done
    ;   ( dr_ext(F, c) ; dr_cpp_ext(F) ; dr_header_ext(F) ; nb_current('$dr_as_lang', ALs), memberchk(F-_, ALs) ) -> nb_setval('$dr_file_errors', 0), nb_setval('$dr_fatal_said', no), catch(dr_c(F, Options, Flags, Objs, Objs1), E, dr_stop_caught(E, Objs, Objs1)), dr_deps_after(F, Options)   % -MD's and -MMD's file after the build (1.6.183)   % clang's stop at its twentieth error and after a fatal one (1.6.167, dr_error_count/0, dr_stop_check/0)
    ;   dr_ext(F, ll) -> dr_ll(F, Options, Flags, Objs, Objs1)
    ;   ( dr_ext(F, o) ; dr_ext(F, a) ; dr_ext(F, so) ; dr_ext(F, dylib) ) -> Objs = [F|Objs1]
    ;   dr_error(F, 0, ['unknown kind of file']), Objs = Objs1 ).
dr_stop_caught(dr_too_many_errors, Objs, Objs) :- !, write('fatal error: too many errors emitted, stopping now [-ferror-limit=]'), nl.
dr_stop_caught(dr_stop_quiet, Objs, Objs) :- !.
dr_stop_caught(E, _, _) :- throw(E).
dr_header_ext(F) :- member(E, [h, hh, hpp, hxx, 'H', 'h++', hp, tcc]), dr_ext(F, E), !.
dr_ext(F, E) :- atom_concat('.', E, Dot), sub_atom(F, _, _, 0, Dot).
dr_abs_path(F, A) :- ( catch(absolute_file_name(F, A0), _, fail) -> A = A0 ; A = F ).
dr_cpp_ext(F) :- member(E, [cpp, cc, cxx, 'C', cppm, ccm, cxxm, ixx, mpp]), dr_ext(F, E), !.

%% a .c: read (headers, macros, := ...), the safe part, the IR, then what the options ask
dr_c(F, Options, _, Objs, Objs) :- memberchk(preprocess, Options), !,                   % -E: the flattened text, cocolog's preprocessor (no clang)
    dr_say(['preprocess ', F]), nb_setval('$dr_expansions', []), dr_wunknown_say, dr_ignored_say,   % no expansion to note under an error of the run (1.6.24)
    (   dr_catch(dr_preprocess(F, Options), E, (dr_report(F, E), fail)) -> true ; true ).   % -E's file kept to its error's words, whose `<built-in>:1' asks it (1.6.180)
dr_c(F, Options, Flags, Objs, Objs1) :-
    dr_say(['read ', F]), dr_hier(F, Options), nb_setval('$dr_expansions', []), dr_macro_trace(F, Options), nb_getval('$dr_werrors', WE0), dr_wunknown_say, dr_ignored_say,   % the -W flags that name no group, at each input's start (1.6.120), and a CPU flag that the target ignores (1.6.164)
    nb_setval('$ccl_scope_ends', []), ( ( memberchk(debug, Options) ; memberchk(debug(lines), Options) ) -> nb_setval('$ccl_scope_ends_for', F) ; nb_setval('$ccl_scope_ends_for', none) ),   % -g: the read records where each scope closes (0.139)
    nb_setval('$ccl_top_missing', none), nb_setval('$ccl_macro_file', no),
    ccl_rc_begin, ( nb_current('$ccl_why', yes) -> nb_setval('$ccl_goon', no) ; nb_setval('$ccl_goon', yes) ),   % the read goes on after an error of the program's C file (1.6.196, ccl_rc_on/0)
    (   dr_catch(ccl_read_whole(F, AST), E1, (nb_setval('$dr_own_due', yes), dr_read_stopped(F, E1), fail))   % the read's notes about its error (1.6.185); a missing header before it (1.6.186)
    ->  dr_remember_expansions(AST), dr_note_includes(F, AST), dr_angle_beside(F), dr_own_text(F), ( dr_pp_now(AST, Options) -> dr_pp_upto(F, AST), dr_pp_warnings ; true ),   % said among the lowering's where it lowers (1.6.120, dr_pp_merge/4)
        (   nb_setval('$ccl_goon', no), dr_missing_first(F, AST, ML), dr_words_before(F, AST, ML), dr_missing_include(F, AST) -> Objs = Objs1      % an #include of the program's file that finds no file stops the build (1.6.22)
        ;   dr_own_header_stop(AST) -> Objs = Objs1        % a header of the program's own that no read takes whole stops it (1.6.36)
        ;   memberchk(ast, Options), \+ dr_read_faulty -> ccl_presumed_tree(F, AST, PAST0), ccl_plain_lines(PAST0, PAST), writeq(PAST), nl, Objs = Objs1   % at #line's lines, as the doors' tree (1.6.162); a file with errors has -fsyntax-only's words and no tree (1.6.214, dr_read_faulty/0)
        ;   (   memberchk(debug, Options) -> dr_abs_path(F, AF), nb_setval('$ccl_debug', file(AF)), nb_setval('$ccl_debug_kind', full)   % -g (0.128): the lowering's line tables name the file
            ;   memberchk(debug(lines), Options) -> dr_abs_path(F, AF), nb_setval('$ccl_debug', file(AF)), nb_setval('$ccl_debug_kind', lines)   % -gline-tables-only, -g1 (0.130): no variable and no type
            ;   nb_current('$san', on) -> dr_abs_path(F, AF), nb_setval('$ccl_debug', file(AF)), nb_setval('$ccl_debug_kind', columns), nb_setval('$san_main', AF)   % a check's own column, found as -g finds it (1.6.214, san_loc/1)
            ;   nb_setval('$ccl_debug', none), nb_setval('$ccl_debug_kind', none) ),
            (   dr_ir_run(F, AST, IR)
            ->  dr_ir_warnings(F), ( nb_getval('$dr_werrors', WE1), WE1 > WE0 -> Objs = Objs1 ; dr_emit(F, IR, Options, Flags, Objs, Objs1) )   % a warning that -Werror made an error leaves no output (1.6.120)
            ;   dr_ir_warnings(F), ( nb_getval('$dr_errors', NE), NE =:= 0 -> dr_error(F, 0, ['the check or the lowering failed without saying why']) ; true ),
                dr_unread_notes(F, AST), Objs = Objs1 ) )
    ;   Objs = Objs1 ).
%% THE READ WENT ON FROM AN ERROR, OR STOPPED AT ONE (1.6.214): -ast-dump read with no recovery, so a file with a character that begins no
%% token had the words of a walk of its own, 1.6.91's over the file's text, and a file of two errors the first alone; it says what
%% -fsyntax-only says of the file, clang's words under its -ast-dump, and prints no tree, as before
dr_read_faulty :- ( nb_current('$ccl_soft', [_|_]) -> true ; nb_current('$ccl_rc_own', Eo), Eo \== none ), !.
%% the unit's check and lowering under the recovery, its error's words or its IR (written once: the build's, and the words before a
%% missing header, dr_words_before/3)
dr_ir_run(F, AST, IR) :- ( nb_current('$ccl_why', yes) -> nb_setval('$ir_goon', no) ; nb_setval('$ir_goon', yes) ), nb_setval('$ir_warnings', []), nb_setval('$ir_file_words', []), nb_setval('$ir_late_warns', []), nb_setval('$cpp_warns', []), nb_setval('$dr_scans_said', none), nb_setval('$dr_scan_rest', none), nb_setval('$dr_hscans_said', none), nb_setval('$dr_word_at', none), nb_setval('$dr_hscan_rest', []), nb_setval('$dr_err_key', none), nb_setval('$dr_err_last', none), nb_setval('$dr_err_pending', none), nb_setval('$dr_warn_upto', none), nb_setval('$dr_unit_err', none), dr_catch(dr_ir(F, AST, IR), E2, (nb_setval('$ir_goon', no), nb_setval('$dr_en_bad', []), ( E2 = error(syntax_error(cicilang_ast(_, _, _)), _) -> nb_setval('$ir_warnings', []), dr_read_stopped(F, E2) ; E2 = error(ir_errors, _) -> nb_setval('$dr_ut_said', []), nb_setval('$ir_unit_folds', []) ; nb_setval('$dr_err_pending', F), dr_fold_early(E2), dr_unit_err_note(F, E2), ir_rc_the_note(E2, Nt2), dr_report(F, E2), dr_error_note(F, E2, Nt2), nb_setval('$dr_err_pending', none) ), dr_folds_after(F), dr_ir_warnings(F), nb_setval('$dr_ut_said', none), dr_late_warnings(F), fail)).   % the warnings up to the error's line before it, the rest after (1.6.167, dr_scans_before/2)
%% THE WORDS OF THE LINES BEFORE AN #include THAT FINDS NO FILE (1.6.196): clang has said each error and each warning of them when it
%% meets the directive; the build said the read's alone. The unit is cut at the line and lowered for its words, the read's errors
%% of the lines before among them; what waits for the unit's end is not said, the end not being met
dr_words_before(F, unit(Is), ML) :- integer(ML), ML > 0, nb_current('$ccl_goon', no), \+ nb_current('$ccl_why', yes), findall(I, ( member(I, Is), dr_item_before(I, ML) ), Bs), member(X, Bs), \+ X = include(_, _, _), \+ X = '$gnu_folds'(_), !,
    ( nb_current('$ccl_soft', Es0), is_list(Es0) -> true ; Es0 = [] ), findall(E, ( member(E, Es0), ir_rc_place(E, P, L), ( P \== none ; L < ML ) ), Es), nb_setval('$ccl_soft', Es),
    ( nb_current('$ccl_rc_own', error(syntax_error(cicilang_ast(_, line(Lo), _)), _)), integer(Lo), Lo >= ML -> nb_setval('$ccl_rc_own', none) ; true ),   % a stop after the directive, which the cut unit has not (1.6.208)
    nb_setval('$ir_rc_cut', yes), ignore(dr_ir_run(F, unit(Bs), _)), nb_setval('$ir_rc_cut', no), ( nb_current('$ir_warnings', Ws0) -> true ; Ws0 = [] ), exclude(dr_word_at_end, Ws0, Ws), nb_setval('$ir_warnings', Ws), dr_ir_warnings(F).
dr_words_before(F, _, ML) :- dr_soft_say(F, ML).
dr_item_before(I, ML) :- compound(I), ( arg(1, I, L), integer(L) -> ( ccl_line_plain(L, _, _) -> true ; L < ML ) ; true ).
dr_word_at_end(w(tent_array, _, _)).
dr_word_at_end(w(uend(_), _, _)).   % (1.6.214)
%% A HEADER THAT WAS NOT READ, OR NOT READ TO ITS END, IS NAMED WHERE THE BUILD FAILS (0.290): the include layer keeps
%% going over a header that no read takes (`unreadable', library(ccl_include)) and over one whose read stopped (a partial
%% read is silent), and the program then fails at the first name that the header would have declared,
%% `undeclared(getaddrinfo)', with no word of why. A note under the errors names each such header of the unit, at the
%% line of its #include in the file; a build with no error says nothing of them, as before. A FILE THAT WAS NOT FOUND
%% (`missing') was named so too, for an #include of the program's file alone, and stops the build since 1.6.22
%% (dr_missing_include/2); a header read raw keeps the directives of each branch of its conditionals, and a file that one
%% of them does not find may be one that no build asks
dr_unread_notes(F, unit(Is)) :- !,
    findall(L-X, ( member(I, Is), dr_unread_in(I, L, X) ), LXs0), sort(LXs0, LXs), dr_unread_notes_(LXs, F).
dr_unread_notes(_, _).
%% AN #include OF THE PROGRAM'S FILE THAT FINDS NO FILE STOPS THE BUILD AT ITS LINE (1.6.22; C17 6.10.2/2, "the directive
%% is replaced by the entire contents of the source file", which a file not found has not): `fatal error: 'nope.h' file not
%% found', clang's words, at the first such #include; it was passed over, and a build that used nothing of the header ran,
%% one that did failed at the header's first name with a note (0.290). The program's file is read preprocessed, so the
%% directive is one that the build meets, in no group that a conditional skips
%% a read that stopped at the error E: what the preprocessor has to say, then the missing #include that comes before the stop, or the
%% stop's words with the read's notes about them (written once, 1.6.196: the read's own throw, and a stop that the lowering waited for)
dr_read_stopped(F, E) :- nb_setval('$ccl_goon', no), dr_angle_beside(F), ( nb_current('$dr_own_due', yes) -> nb_setval('$dr_own_due', no), dr_pp_upto(F, none), dr_own_text(F) ; true ), dr_pp_warnings, dr_soft_say(F, none), nb_setval('$dr_later_said', no),
    ( dr_read_missing(F) -> true ; dr_read_folds(F, E, before), dr_report(F, E), dr_read_folds(F, E, after), dr_stop_then_missing(E) ).
dr_missing_first(_, unit(Is), L) :- nb_current('$pp_lib_missing', m(P, _, _)), !, ( catch(dr_top_include_line(P, L0), _, fail) -> true ; L0 = 0 ), ( member(I, Is), dr_missing_in(I, L1, missing(_)) -> L is min(L0, L1) ; L = L0 ).
dr_missing_first(F, unit(Is), L) :- atom(F), member(I, Is), dr_missing_in(I, L, missing(_)), !.
%% the errors that the read went on from (1.6.196), said where no lowering says them: before a stop of another kind, up to its line
dr_soft_say(F, Up) :- ( nb_current('$ccl_soft', Es0), Es0 = [_|_] -> nb_setval('$ccl_soft', []), reverse(Es0, Es), nb_setval('$dr_ut_said', none), forall(( member(E, Es), ( integer(Up) -> E = error(R, W), ( R = said(Ws), memberchk(err(_, L, _, _), Ws) ; R = refusal(_, here(_, L)) ; R = refusal2(_, _, here(_, L)) ; W = here(_, L) ), integer(L), L < Up ; true ) ), dr_report(F, E)) ; true ).
dr_missing_include(_, unit(Is)) :- nb_current('$pp_lib_missing', m(P, L, N)), ( catch(dr_top_include_line(P, L0), _, fail) -> true ; L0 = 0 ), \+ ( member(I, Is), dr_missing_in(I, L1, missing(_)), L1 < L0 ), !, dr_fatal(P, L, ['''', N, ''' file not found']).   % a library header's own (1.6.196, pp_lib_missing/3)
dr_missing_include(F, unit(Is)) :- member(I, Is), dr_missing_in(I, L, missing(N)), !,
    (   I = include(_, system(_), _), catch(pp_beside(F, N), _, fail) -> dr_error(F, L, ['''', N, ''' file not found with <angled> include; use "quotes" instead'])   % one that the file's own directory holds (1.6.170, pp_missing_words/4)
    ;   dr_fatal(F, L, ['''', N, ''' file not found']), dr_fw_missing_note(F, L, N) ).
%% ... AND A FRAMEWORK THAT HOLDS NO SUCH HEADER (1.6.175; clang's Preprocessor::LookupFile): `note: did not find header 'H.h' in
%% framework 'Fw' (loaded from 'DIR')' at the #include's place, under the file's, an own header's and -E's words alike
dr_fw_missing_note(F, L, N) :- ( atom(N), catch(ccl_framework_missing(N, Fw, H, D), _, fail) -> dr_note_line(F, L, ['did not find header ''', H, ''' in framework ''', Fw, ''' (loaded from ''', D, ''')']) ; true ).
dr_fw_missing_note_m(F, L, M) :- ( atom(M), atom_concat('''', R, M), atom_concat(N, ''' file not found', R) -> dr_fw_missing_note(F, L, N) ; true ).
%% A HEADER OF THE PROGRAM'S OWN THAT ITS PREPROCESSED READ TOO STOPS IN STOPS THE BUILD AT THE HEADER'S LINE (1.6.36):
%% `syntax error: could not read this item', the file's own words, under the header's name -- the read of the header
%% that the program includes, or of one that such a header includes. The raw read stops at what C takes and the reader
%% reads raw not (0.290), and the preprocessed read takes it then; where that one stops too, the text is no C that the
%% reader reads. The build went on: `return 1 +;' in a function of `syn.h' was `call to undeclared function 'bad2''
%% at the user's line, with a note of the stopped read, where clang says `./syn.h:1:35: error: expected expression'. A
%% library header's stop is the note's as before (dr_unread_notes/2); in C++ the same since 1.6.196, its own headers the file's text too
dr_own_header_stop(unit(Is)) :- member(I, Is), dr_own_stop_in(I, P, Ln, N), !,
    ( catch(( dr_file_tokens(P, Ts0), dr_own_stop_tokens(Ts0, Ln, Ts), dr_syn_stop(Ts, N, L, Ps) ), _, fail) -> dr_error(P, L, Ps), ignore(dr_match_note(P, Ts, L, Ps)) ; dr_error(P, Ln, ['syntax error: could not read this item (gave up near line ', N, ')']) ).   % ... IN CLANG'S WORDS WHERE THE FILE'S WOULD BE (1.6.188, dr_syn_stop/4 over the header's tokens): `int y = ;' is `expected expression'
%% ... ITS WALK FROM THE ITEM THAT THE READ STOPPED IN (1.6.189; the file's own stop walks the stuck item's tokens, '$ccl_stuck'):
%% the header's tokens from the item's line on, then the whole header where that walk finds no fault. The walk over the whole
%% header met its items that the read had taken, and read `for (size_t i = 0; ...)' of a function before the stop as two values
%% side by side, `expected ';' in 'for' statement specifier' at the for's line, where the stop was a struct's at the header's end
dr_own_stop_tokens(Ts0, Ln, Ts) :- integer(Ln), dr_toks_from(Ts0, Ln, Ts1), Ts1 \== [], Ts = Ts1.
dr_own_stop_tokens(Ts, _, Ts).
dr_toks_from([], _, []).
dr_toks_from([T|Ts], Ln, R) :- ( T = tok(_, _, L), integer(L), L < Ln -> dr_toks_from(Ts, Ln, R) ; R = [T|Ts] ).
dr_own_stop_in(include(_, _, file(P0, _, partial(U, line(Ln), near(N)))), P, Ln, N) :- catch(ccl_own_header(P0), _, fail), !, dr_flat_stop_file(U, P0, Ln, N, P).
dr_own_stop_in(include(_, _, file(P, _, U)), Q, Ln, N) :- catch(ccl_own_header(P), _, fail), ( U = unit(Js) ; U = partial(unit(Js), _, _) ), member(J, Js), dr_own_stop_in(J, Q, Ln, N).
%% ... AT THE FILE OF THE STOP IN A READ THAT HELD THE TEXT OF OTHER HEADERS (1.6.189; ccl_flat_stop_note/6, '$flat_stop'/1): the read of a header
%% whose run put other headers' text in place stops at a line of one of them, and its lines are that file's. SWI-Prolog's
%% pl-incl.h, read so, stopped in pl-vmi.h's enumeration at its line 113, and the words were `pl-incl.h:113: syntax error: could not
%% read this item (gave up near line 1612)', a blank line of pl-incl.h
dr_flat_stop_file(unit(Is), P0, Ln, _, P) :- integer(Ln), memberchk('$flat_stop'(F), Is), atom(F), F \== P0, dr_line_holds(F, Ln), !, P = F, ignore(dr_flat_chain(P0, F)).
dr_flat_stop_file(_, P, _, _, P).
%% ... and its `In file included from' lines: the header's, then the line of its #include of the file (where it includes it itself)
dr_flat_chain(P0, P) :- nb_current('$dr_inc_chains', Cs), memberchk(P0-Ch0, Cs), \+ memberchk(P-_, Cs), catch(pp_source(P0, Lines), _, fail),
    dr_inc_line(Lines, P0, IL, Q), Q == P, !, append(Ch0, [P0-IL], Ch), nb_setval('$dr_inc_chains', [P-Ch|Cs]).
dr_inc_line(Lines, P0, IL, Q) :- member(line(IL, A), Lines), pp_directive_line(A, Body), pp_ws(Body, B1), pp_word(B1, W, R), atom_codes(include, W), pp_ws(R, R1), pp_inc_name(R1, Spec), catch(ccl_resolve_include(Spec, P0, Q), _, fail).
%% ... the headers and those that they include, each once, a depth after another
dr_hdrs_in(Hs, P) :- member(P, Hs).
dr_hdrs_in(Hs, P) :- dr_hdrs_inner(Hs, Hs, 4, P).
dr_hdrs_inner(Hs, Seen, D, P) :- D > 0, findall(Q, ( member(H, Hs), catch(pp_source(H, Lines), _, fail), dr_inc_line(Lines, H, _, Q), \+ memberchk(Q, Seen) ), Qs0), sort(Qs0, Qs), Qs \== [],
    ( member(P, Qs) ; append(Qs, Seen, Seen1), D1 is D - 1, dr_hdrs_inner(Qs, Seen1, D1, P) ).
dr_line_holds(F, L) :- catch(dr_file_tokens(F, Ts), _, fail), memberchk(tok(_, _, L), Ts), !.
%% ... AND A READ THAT STOPS AFTER SUCH AN #include STOPS AT THE #include (1.6.186; ccl_note_top_missing/2): `#include <nosuch.h>' and
%% `int x = ;' a line later were `expected expression', where clang's preprocessor stops at the directive, `fatal error: 'nosuch.h'
%% file not found'; an angle include that the file's directory holds is an error, after which clang reads on, and the read's error
%% follows it
dr_read_missing(F) :- nb_current('$ccl_top_missing', m(L, Spec)), dr_missing_include(F, unit([include(L, Spec, missing)])), \+ dr_missing_beside(F, Spec).
%% ... AND A READ THAT STOPS BEFORE SUCH AN #include (1.6.188; clang's parser goes on after its error, or asks for the token after
%% the stop, and its preprocessor stops at the directive): `int a = ;' and `#include <nosuch.h>' a line later is the error, then
%% clang's fatal error at the directive; `int a' and the directive, a stop of no words of clang's, the fatal error alone (the
%% generic stop's clause, dr_diag/3) -- the read never met the directive, and said its error alone. The first #include after the
%% read's farthest line that finds no file, in a file of no conditional directive before it, read from the file's text, in C
dr_stop_then_missing(error(syntax_error(cicilang_ast(File, line(_), near(N))), _)) :- \+ nb_current('$dr_later_said', yes), dr_later_missing(File, N, LI, Spec), !,
    dr_missing_include(File, unit([include(LI, Spec, missing)])).
dr_stop_then_missing(_).
dr_later_missing(F, N, LI, Spec) :- \+ ccl_lang(cpp), atom(F), integer(N), catch(dr_file_lines(F, Ss), _, fail), nth1(LI, Ss, S0), LI > N, dr_include_spec(S0, Spec),
    \+ catch(ccl_resolve_include(Spec, F, _), _, fail), !, \+ ( nth1(I, Ss, S1), I < LI, dr_cond_directive(S1) ), \+ dr_missing_beside(F, Spec).
dr_include_spec(S, Spec) :- string_codes(S, Cs0), dr_skip_blank(Cs0, [0'#|Cs1]), dr_skip_blank(Cs1, Cs2), append(`include`, Cs3, Cs2), dr_skip_blank(Cs3, [Q|Cs4]),
    ( Q == 0'< -> C = 0'>, K = system ; Q == 0'" -> C = 0'", K = local ), append(Ns, [C|_], Cs4), Ns \== [], !, atom_codes(N, Ns), Spec =.. [K, N].
dr_cond_directive(S) :- string_codes(S, Cs0), dr_skip_blank(Cs0, [0'#|Cs1]), dr_skip_blank(Cs1, Cs2), member(W, [`if`, `else`, `elif`, `endif`]), append(W, _, Cs2), !.
%% the lines between a stop and the directive hold no token: blank, or a line comment's
dr_no_tokens_between(F, N, LI) :- dr_file_lines(F, Ss), forall(( between(N, LI, I), I > N, I < LI, nth1(I, Ss, S) ), ( string_codes(S, Cs0), dr_skip_blank(Cs0, Cs), ( Cs == [] ; append(`//`, _, Cs) ) )).
dr_missing_beside(F, system(N)) :- catch(pp_beside(F, N), _, fail).
%% ... AND AN ANGLE #include THAT ONLY THE FILE'S DIRECTORY HOLDS, WHICH THE READ TOOK AS A QUOTED ONE (1.6.187, pp_angle_beside/4)
dr_angle_beside(F) :- ( nb_current('$pp_angle_beside', B0), is_list(B0) -> reverse(B0, Bs) ; Bs = [] ), nb_setval('$pp_angle_beside', []),
    forall(member(b(_, L, N), Bs), dr_error(F, L, ['''', N, ''' file not found with <angled> include; use "quotes" instead'])).
dr_missing_in(include(L, Spec, missing), L, missing(N)) :- ( Spec = next(S) -> true ; S = Spec ), ( S = system(N) ; S = local(N) ), !.
dr_unread_in(include(L, _, file(P, unreadable, _)), L, unread(P)) :- !.
dr_unread_in(include(L, _, file(P, _, partial(unit(Js), line(Ln), _))), L, X) :- !, ( X = stopped(P, Ln) ; member(J, Js), dr_unread_in(J, _, X) ).
dr_unread_in(include(L, _, file(_, _, unit(Js))), L, X) :- member(J, Js), dr_unread_in(J, _, X).
dr_unread_notes_([], _).
dr_unread_notes_([L-X|T], F) :-
    dr_place(F, L), write(': note: '),
    (   X = unread(P) -> write('the header '), write(P), write(' could not be read: nothing that it declares is known')
    ;   X = stopped(P, Ln), write('the read of the header '), write(P), write(' stopped at its line '), write(Ln), write(': what it declares after that line is not known') ),
    nl, dr_unread_notes_(T, F).

%% -g -fdebug-macro (0.134): THE MACROS AS THE FILE AND ITS HEADERS DEFINE THEM, recorded by a standalone run of the
%% preprocessor (ccl_pp_macro_trace/2) BEFORE the read, whose own run starts the preprocessor afresh; the lowering's
%% compile unit describes them (ir_dbg_macros/3). Without the two options, nothing is recorded.
dr_macro_trace(F, Options) :-
    (   memberchk(debug, Options), memberchk(debug_macro, Options)
    ->  ccl_ensure_globals, ccl_set_lang(F), ( catch(ccl_pp_macro_trace(F, Es), _, fail) -> true ; Es = [] ), nb_setval('$ccl_debug_macros', events(Es))
    ;   nb_setval('$ccl_debug_macros', none) ).
%% the file through the preprocessor standalone -- its includes pulled in, every macro
%% expanded -- spelled back as text (ccl_pp_spell/2): to -o FILE, else the answer itself
dr_preprocess(F, Options) :-   % ... its literals, numbers, digraphs and alternative tokens as written (0.228, pp_norm_toks/2)
    ccl_ensure_globals, ccl_set_lang(F), nb_setval('$pp_spelled_out', yes), nb_setval('$pp_e_top', F), nb_setval('$pp_e_fatal', none), nb_setval('$pp_own_chain', []), nb_setval('$pp_scratch', 2), nb_setval('$pp_scratch_date', no), nb_setval('$pp_warnings', []), nb_setval('$pp_e_chains', []), ( memberchk(hier, Options) -> dr_hier_begin ; true ),
    ( memberchk(deps(_, print), Options) -> dr_deps_begin(F, Options) ; nb_setval('$pp_deps', none) ),   % -M and -MM: the files that the run reads (1.6.183)
    dr_dd_set(Options),   % -dD and -dI (1.6.214, pp_dd/5)
    (   catch(ccl_pp_file(F, Tokens, _), E, ( nb_setval('$pp_spelled_out', no), nb_setval('$pp_dd', []), dr_deps_end(_), dr_pp_thrown(F, E) ))
    ->  nb_setval('$pp_spelled_out', no), nb_setval('$pp_dd', [])
    ;   nb_setval('$pp_spelled_out', no), nb_setval('$pp_dd', []), dr_deps_end(_), fail ),
    dr_deps_end(Deps), ( memberchk(hier, Options) -> dr_hier_say ; true ),
    nb_getval('$pp_e_fatal', Stop),   % an #include that found no file: the text, then its error (1.6.180, pp_e_stop/1)
    (   memberchk(deps(K, print), Options) -> dr_deps_text(F, K, Deps, Options, Codes)   % -M and -MM: make's rule of the file, not its text (1.6.183)
    ;   memberchk(dump_macros, Options) -> catch(pp_dump_macros(Codes), _, Codes = [])   % -dM: the macros at the file's end (1.6.126)
    ;   dr_dd_text(Tokens, Options, Codes) ),
    ( memberchk(deps(_, print), Options) -> nb_setval('$pp_warnings', []) ; catch(pp_cmdline_warns, _, true), nb_getval('$pp_e_chains', ECs), nb_setval('$dr_inc_chains', ECs), nb_setval('$dr_e_lead', last(F)), dr_pp_warnings, nb_setval('$dr_e_lead', none) ),   % -E's #warning and pragma messages, as clang's -E says them, and -M's none (1.6.184)
    (   memberchk(deps(_, print), Options), memberchk(dep_file(O), Options) -> ( Stop == none -> write_file_from_codes(O, Codes) ; true )   % ... to -MF's file
    ;   memberchk(out(O), Options) -> ( Stop == none -> write_file_from_codes(O, Codes) ; true )
    ;   memberchk(deps(_, print), Options), Stop \== none -> true   % ... and no rule where a file was not found, as clang's
    ;   atom_codes(A, Codes), write(A) ),
    ( Stop == none -> true ; dr_pp_thrown(F, Stop) ).
dr_dd_set(Options) :- findall(D, ( member(D, [defs, incs]), memberchk(D, Options) ), DDs), nb_setval('$pp_dd', DDs).
dr_dd_text(Tokens, Options, Codes) :- ccl_pp_spell(Tokens, Codes1), ( memberchk(defs, Options) -> pp_dd_predef(Codes0), append(Codes0, Codes1, Codes) ; Codes = Codes1 ).
%% the preprocessor's own throw, at the -E file's line (1.6.24): `fatal error: 'nope.h' file not found' and `expected
%% "FILENAME" or <FILENAME>', as the build's words
dr_pp_thrown(_, pp_fatal(0, M)) :- nb_current('$ccl_preincludes', [_|_]), !, throw(error(pp_fatal(M), here('<built-in>', 1))).   % -include's and -imacros's file under -E, at clang's place (1.6.178)
dr_pp_thrown(F, pp_fatal(L, M)) :- !, throw(error(pp_fatal(M), here(F, L))).
dr_pp_thrown(F, pp_error(L, M)) :- !, throw(error(pp_error(M), here(F, L))).
dr_pp_thrown(_, E) :- throw(E).
%% -M, -MM, -MD, -MMD, -MF, -MT, -MQ, -MP AND -MG (1.6.183; clang's DependencyFileGenerator and its driver's
%% RenderDependencyOptions): make's rule of a file -- its targets, then each file that its run reads (pp_dep_note/1), the file
%% itself first, each name once, a line past 75 columns broken by ` \' as clang breaks it (MaxColumns), a space, a `#' and a `$' of
%% a name escaped as clang's PrintFilename escapes them. -M and -MM write the rule where -E writes its text (which says no warning,
%% as clang's -M implies -w); -MD and -MMD write it to a file after the build of the file, `-MF FILE', else -o's name with `.d',
%% else the file's stem with `.d', and none where an #include found no file (clang's SeenMissingHeader); -MM and -MMD leave out a
%% file of a system directory or of the library. The target is -MT's as written and -MQ's quoted for make, in the command's
%% order; else -o's (not -M's own -o), else the file's name with `.o', quoted. -MP adds a rule of no prerequisite for each file
%% but the first, and -MG names a file that no directory holds as the directive writes it. Each flag was `unknown argument'
dr_deps_begin(F, Options) :- ( memberchk(dep_gen, Options) -> G = yes ; G = no ), nb_setval('$pp_dep_gen', G), pp_dep_name(F, N0),
    ( dr_sdk_dep(J) -> nb_setval('$pp_deps', [N0-usr, J-usr]) ; nb_setval('$pp_deps', [N0-usr]) ).
%% ... A DARWIN TARGET'S SDK SETTINGS (1.6.184; clang's Darwin toolchain reads <SDK>/SDKSettings.json and names it a dependency, the
%% mac job over 1.6.183): where the SDK's settings parse (pp_sdk_info/3), their file is the rule's first name, before the file
%% itself, in -MM's rule too, and -MP gives it a rule of no prerequisite; a settings file that clang cannot parse is none
dr_sdk_dep(J) :- ( nb_current('$ccl_target', target(_, O, _)) -> O == darwin ; catch(ccl_host_os(darwin), _, fail) ), catch(pp_sdk_info(R, _, json(_, _)), _, fail), !, atom_concat(R, '/SDKSettings.json', J).
dr_deps_end(Deps) :- ( nb_current('$pp_deps', D0), D0 \== none -> reverse(D0, Deps) ; Deps = [] ), nb_setval('$pp_deps', none), nb_setval('$pp_dep_gen', no).
%% ... -MD's and -MMD's pass: the file's run by -E's road, whose words and text are thrown away, after the build
dr_deps_after(F, Options) :- memberchk(deps(K, file), Options), \+ memberchk(deps(_, print), Options), !,
    dr_deps_file(F, Options, DF),
    (   dr_deps_pass(F, Options, Deps) -> dr_deps_text(F, K, Deps, Options, Codes), catch(write_file_from_codes(DF, Codes), _, true)
    ;   catch(delete_file(DF), _, true) ).
dr_deps_after(_, _).
dr_deps_pass(F, Options, Deps) :- dr_pp_pass(F, Options, _, Deps).
dr_pp_pass(F, Options, Tokens, Deps) :-
    ( nb_current('$pp_warnings', W0) -> true ; W0 = [] ), ( nb_current('$pp_e_top', T0) -> true ; T0 = none ),
    ccl_ensure_globals, ccl_set_lang(F), nb_setval('$pp_spelled_out', yes), nb_setval('$pp_e_top', F), nb_setval('$pp_e_fatal', none), nb_setval('$pp_own_chain', []),
    dr_deps_begin(F, Options),
    ( catch(ccl_pp_file(F, Tokens, _), E, true) -> true ; E = failed ),
    dr_deps_end(Deps), nb_getval('$pp_e_fatal', Stop),
    nb_setval('$pp_spelled_out', no), nb_setval('$pp_e_top', T0), nb_setval('$pp_e_fatal', none), nb_setval('$pp_warnings', W0),
    var(E), Stop == none.
%% -H (1.6.214; clang's HeaderIncludeGen): each header that the file's run enters, on the standard error, its depth in dots before its name
%% as the lookup made it, `.. ./inc/c.h', the includer's `.' written; a header that a guard or `#pragma once' keeps out is not entered, and
%% -include's files say none. The run is -E's, before the build, so that the list stands before the build's words. It was refused by name
dr_hier(F, Options) :- memberchk(hier, Options), !, dr_hier_begin, ( dr_deps_pass(F, Options, _) -> true ; true ), dr_hier_say.
dr_hier(_, _).
dr_hier_begin :- nb_setval('$pp_hier', []), nb_setval('$pp_hier_name', none), nb_setval('$pp_hier_names', []).
dr_hier_say :- ( nb_current('$pp_hier', Hs0), is_list(Hs0) -> reverse(Hs0, Hs) ; Hs = [] ), nb_setval('$pp_hier', none), forall(member(D-N, Hs), ( write('cicilang: H '), forall(between(1, D, _), write('.')), write(' '), write(N), nl )).
dr_deps_file(_, Options, DF) :- memberchk(dep_file(DF), Options), !.
dr_deps_file(_, Options, DF) :- memberchk(out(O), Options), !, dr_deps_ext(O, d, DF).
dr_deps_file(F, _, DF) :- file_base_name(F, B), dr_deps_ext(B, '', S), atom_concat(S, '.d', DF).
%% ... llvm's replace_extension: the last `.' of the name's last part and what follows it, `d' in its place (`' takes them away)
dr_deps_ext(P, E, Q) :- file_base_name(P, B), atom_length(P, LP), atom_length(B, LB), ( sub_atom(B, Bf, 1, _, '.'), \+ ( sub_atom(B, Bf2, 1, _, '.'), Bf2 > Bf ), \+ memberchk(B, ['.', '..']) -> Cut is LP - LB + Bf ; Cut = LP ),
    sub_atom(P, 0, Cut, _, P0), ( E == '' -> Q = P0 ; atomic_list_concat([P0, '.', E], Q) ).
dr_deps_targets(F, Options, Ts) :-
    findall(T, ( member(O, Options), ( O = dep_target(T) ; O = dep_quoted(T0), dr_dep_quote(target, T0, T) ) ), Ts0),
    (   Ts0 \== [] -> Ts = Ts0
    ;   memberchk(out(O), Options), \+ memberchk(deps(_, print), Options) -> dr_dep_quote(target, O, T), Ts = [T]
    ;   file_base_name(F, B), dr_deps_ext(B, o, T0), dr_dep_quote(target, T0, T), Ts = [T] ).
dr_deps_text(F, K, Deps0, Options, Codes) :- ( memberchk(dep_nmake, Options) -> nb_setval('$dr_dep_fmt', nmake) ; nb_setval('$dr_dep_fmt', make) ),   % -MV: NMake's form
    ( K == usr -> findall(N, member(N-usr, Deps0), Ns) ; findall(N, ( member(N0-_, Deps0), dr_dep_libcxx(N0, N) ), Ns) ),
    dr_deps_targets(F, Options, Ts), dr_dep_tline(Ts, 0, C0, TPs), C1 is C0 + 1, dr_dep_fline(Ns, C1, FPs),
    ( memberchk(dep_phony, Options), pp_dep_name(F, NF), select(NF, Ns, Rest) -> findall(X, ( member(N, Rest), dr_dep_quote(name, N, E), atom_concat(E, ':\n', X) ), PPs) ; PPs = [] ),   % each but the file itself (1.6.184: the first, which an SDK's settings are now)
    append([TPs, [':'], FPs, ['\n'], PPs], Ps), atomic_list_concat(Ps, A), atom_codes(A, Codes).
%% ... libc++'s headers by the name that clang++'s driver gives their directory, `<its own directory>/../include/c++/v1' (1.6.196; Gnu.cpp's and Darwin.cpp's
%% AddClangCXXStdlibIncludeArgs): `/usr/lib/llvm-23/bin/../include/c++/v1/cstddef', where the tree that holds them holds a clang++
dr_dep_libcxx(P, Q) :- atom(P), sub_atom(P, B, _, A, '/include/c++/v1/'), B > 0, \+ sub_atom(P, _, _, _, '/bin/../'), sub_atom(P, 0, B, _, D), atom_concat(D, '/bin/clang++', X), exists_file(X), !,
    sub_atom(P, _, A, 0, R), atomic_list_concat([D, '/bin/../include/c++/v1/', R], Q).
dr_dep_libcxx(P, P).
dr_dep_tline([], C, C, []).
dr_dep_tline([T|Ts], C0, C, [Sep, T|Ps]) :- atom_length(T, N),
    ( C0 =:= 0 -> Sep = '', C1 = N ; C0 + N + 2 > 75 -> Sep = ' \\\n  ', C1 is N + 2 ; Sep = ' ', C1 is C0 + N + 1 ),
    dr_dep_tline(Ts, C1, C, Ps).
dr_dep_fline([], _, []).
dr_dep_fline([N|Ns], C0, Ps) :- atom_length(N, L), dr_dep_quote(name, N, E),
    ( C0 + L + 1 + 2 > 75 -> Ps = [' \\\n  ', E|Ps1], C1 is 2 + L + 1 ; Ps = [' ', E|Ps1], C1 is C0 + L + 1 ),
    dr_dep_fline(Ns, C1, Ps1).
%% ... a target quoted for make (the driver's quoteMakeTarget: a space or a tab after its backslashes doubled, `$$', `\#'), and
%% a file's name (PrintFilename: a lone backslash a `/' first, as llvm's path::native makes a POSIX path, then a space so, `$$', `\#')
dr_dep_quote(name, A, Q) :- nb_current('$dr_dep_fmt', nmake), !, atom_codes(A, Cs0), dr_dep_native(Cs0, Cs), atom_codes(N, Cs), atom_codes(' #${}^!', Sp),   % -MV: in double quotes where NMake reads a character as its own
    ( member(C, Cs), memberchk(C, Sp) -> atomic_list_concat(['"', N, '"'], Q) ; Q = N ).
dr_dep_quote(Kind, A, Q) :- atom_codes(A, Cs0), ( Kind == name -> dr_dep_native(Cs0, Cs) ; Cs = Cs0 ), dr_dep_q(Cs, Kind, 0, Qs), atom_codes(Q, Qs).
dr_dep_native([], []).
dr_dep_native([0'\\, 0'\\|Cs], [0'\\, 0'\\|Ns]) :- !, dr_dep_native(Cs, Ns).
dr_dep_native([0'\\|Cs], [0'/|Ns]) :- !, dr_dep_native(Cs, Ns).
dr_dep_native([C|Cs], [C|Ns]) :- dr_dep_native(Cs, Ns).
dr_dep_q([], _, _, []).
dr_dep_q([C|Cs], Kind, B, Out) :-
    (   ( C =:= 0'  ; Kind == target, C =:= 0'\t ) -> B1 is B + 1, length(Bs, B1), maplist(=(0'\\), Bs), append(Bs, [C|Rest], Out), B2 = 0
    ;   C =:= 0'$ -> Out = [0'$, C|Rest], B2 = 0
    ;   C =:= 0'# -> Out = [0'\\, C|Rest], B2 = 0
    ;   C =:= 0'\\ -> Out = [C|Rest], B2 is B + 1
    ;   Out = [C|Rest], B2 = 0 ),
    dr_dep_q(Cs, Kind, B2, Rest).
%% CLANG'S SPELLING CORRECTION OF A NAME THAT C DOES NOT DECLARE (1.6.196; Sema::CorrectTypo over TypoCorrectionConsumer): `use of undeclared identifier 'countr'; did you mean 'counter'?' with the note
%% `'counter' declared here' at the declaration's line, and `did you mean 'strlen'?' under a call's words. A candidate is a name that is visible at the place -- a local in scope, a file-scope object, function or
%% enumerator that the file declared before it, a header's, and by the tokens around the name a keyword and a typedef's name (dr_typo_kinds/6: CastExpressionIdValidator's and StatementFilterCCC's) --; its edit
%% distance is at most (length + 2) / 3 with the length at least three times the distance, and the nearest one alone is taken: two at one distance are no correction. In C alone: C++ searches the namespaces too
dr_typo_use(F, L, N, C, Pl) :- ccl_lang(c), atom(N), integer(L), \+ sub_atom(N, 0, _, _, '__builtin_'), dr_tok_file(F, Ts), append(Pre, [tok(id, N, L1)|Post], Ts), integer(L1), L1 >= L, !,
    ( Pre == [] -> Pv = none ; last(Pre, tok(PvK, PvV, _)), Pv = PvK-PvV ), ( Post = [tok(NxK, NxV, _)|_] -> Nx = NxK-NxV ; Nx = none ),
    dr_typo_split(Pre, 0, [], [], Item, Before), dr_typo_kinds(Pv, Nx, Item, Ks, Tys, Objs), dr_typo_locals(N, L, Ls),
    findall(X-local, member(X, Ls), C1), findall(X-K, dr_typo_global(X, K, Item-Before, Tys, Objs), C2), findall(X-keyword, member(X, Ks), C3), append([C1, C2, C3], Cs),
    dr_typo_nearest(N, Cs, C, K), !, ( K == keyword -> Pl = none ; ( dr_typo_place(K, F, C, L1, Item, Before, Pl0) -> true ; Pl0 = none ), ( K \== local, dr_typo_stmt(Pv, Item), dr_typo_type(C) -> Pl = td(Pl0) ; Pl = Pl0 ) ).
dr_typo_stmt(Pv) :- memberchk(Pv, [p-'{', p-'}', p-';', kw-else, kw-do]).
%% ... and after the head of an if, a while, a for or a switch, and after a label's or a case's `:' (1.6.214): `if (x) retunr 3;' has no correction, its
%% next token a number
dr_typo_stmt(Pv, _) :- dr_typo_stmt(Pv), !.
dr_typo_stmt(p-')', Item) :- append(Pre, [_], Item), dr_lex_open_of(Pre, Bf, _), last(Bf, tok(kw, W, _)), memberchk(W, [if, while, for, switch]), !.
dr_typo_stmt(p-':', Item) :- append(Pre, [_], Item), reverse(Pre, Rs), dr_typo_label(Rs), !.
dr_typo_label([tok(kw, default, _)|_]).
dr_typo_label([tok(id, _, _), tok(p, P, _)|_]) :- memberchk(P, [';', '{', '}', ':']), !.
dr_typo_label([T|Ts]) :- \+ ( T = tok(p, P, _), memberchk(P, [';', '{', '}', '?']) ), ( T = tok(kw, case, _) -> true ; dr_typo_label(Ts) ).
dr_typo_type(C) :- ccl_tab_list('$ccl_typedefs', L), memberchk(C-_, L), \+ catch(ccl_gdeclared(C, _), _, fail).   % a declaration's type is an `unknown type name'
%% ... a call's: the nearest function alone, a note under the call's words
dr_typo_call(F, L, N) :- ccl_lang(c), atom(N), integer(L), dr_tok_file(F, Ts), append(Pre, [tok(id, N, L1)|_], Ts), integer(L1), L1 >= L, !, dr_typo_split(Pre, 0, [], [], Item, Before),
    findall(X-K, dr_typo_fn(X, K, Item-Before), Cs), dr_typo_nearest(N, Cs, C, K1), dr_note_line(F, L1, ['did you mean \'', C, '\'?']), ( dr_typo_place(K1, F, C, L1, Item, Before, Pl) -> dr_typo_note(Pl, C) ; true ).
dr_typo_fn(X, K, Before) :- ccl_tab_list('$ccl_gscope', L), member(X-T, L), atom(X), nonvar(T), T = fn(_, _, _), dr_typo_seen(X, Before, K).
%% ... a declaration's type name: the nearest type's name or type keyword (clang's TypeNameValidatorCCC)
dr_typo_tname(F, L, N, C, Pl) :- ccl_lang(c), atom(N), integer(L), dr_tok_file(F, Ts), append(Pre, [tok(id, N, L1)|_], Ts), integer(L1), L1 >= L, !, dr_typo_split(Pre, 0, [], [], Item, Before), ccl_tab_list('$ccl_typedefs', Tds),
    findall(X-K, ( member(X-_, Tds), atom(X), dr_typo_seen(X, Item-Before, K) ), C1), findall(X-keyword, dr_typo_tword(X), C2), append(C1, C2, Cs), dr_typo_nearest(N, Cs, C, K1), !,
    ( K1 \== keyword, dr_typo_place(K1, F, C, L1, Item, Before, Pl) -> true ; Pl = none ).
dr_typo_tword(K) :- member(K, [char, const, double, enum, float, int, long, short, signed, struct, union, unsigned, void, volatile, '_Complex', extern, inline, static, typedef, '_Imaginary', restrict]).
dr_typo_tword(K) :- ( ccl_c23_ -> K = bool ; K = '_Bool' ).
dr_typo_tword(typeof) :- dr_gnu_mode.
%% ... at a stop of the read: the first statement of the stopped item, up to the stop's line, whose first word is a name that nothing declares and no call or label
dr_typo_item(F, L, W, L1) :- dr_tok_file(F, Ts), dr_typo_starts(Ts, 0, yes, L, Ss), member([tok(id, W, L1), tok(NK, NV, _)|_], Ss), ( memberchk(NK, [id, kw]) -> true ; NK-NV == p-'*' ), dr_tok_undeclared(W), !.   % the stopped item's own first word, among the items that begin at its line
dr_typo_starts([], _, _, _, []).
dr_typo_starts(Ts, D, St, L, Ss) :- Ts = [T|R], T = tok(_, _, LT), ( integer(LT), LT > L -> Ss = []
    ;   ( St == yes, LT == L -> Ss = [Ts|Ss1] ; Ss = Ss1 ), ( T = tok(p, V, _), memberchk(V, ['{', '(']) -> D1 is D + 1 ; T = tok(p, V, _), memberchk(V, ['}', ')']) -> D1 is max(0, D - 1) ; V = none, D1 = D ),   % (a bracket that closes nothing opens nothing, 1.6.214)
        ( D1 =:= 0, ( T = tok(p, ';', _) ; V == '}' ) -> St1 = yes ; St1 = no ), dr_typo_starts(R, D1, St1, L, Ss1) ).
dr_typo_nearest(N, Cs, C, K) :- atom_codes(N, Nc), length(Nc, TL), Max is (TL + 2) // 3, findall(E-(X-Kx), ( member(X-Kx, Cs), X \== N, atom_length(X, XL), Mn is abs(XL - TL), \+ ( Mn > 0, TL // Mn < 3 ), Mn =< Max, atom_codes(X, Xc), dr_edit_distance(Nc, Xc, E), E =< Max ), Es0),
    keysort(Es0, [E1-(C-K)|Es]), E1 > 0, TL // E1 >= 3, \+ ( member(E1-(C2-_), Es), C2 \== C ).
%% ... the keywords, whether a type's name is one, and whether an object alone is, by the token before the name and the one after it
dr_typo_kinds(Pv, Nx, Item, Ks, Tys, Objs) :- ( dr_typo_stmt(Pv, Item) -> St = yes ; St = no ),
    (   St == yes -> ( memberchk(Nx, [p-'(', p-'<', p-'[', p-'*', p-'&', p-'&&']) -> Tys = yes ; Nx = id-_ -> Tys = yes ; Tys = no ), ( ( Nx = id-_ ; memberchk(Nx, [p-'(', p-'->', p-'.']) ) -> Ex = yes ; Ex = no ), ( ( Nx = id-_ ; memberchk(Nx, [p-'(', p-';', p-'{']) ) -> Rm = yes ; Rm = no ), ( Nx == p-'=' -> Objs = yes ; Objs = no )
    ;   ( Pv == p-'(', reverse(Item, [_|Rv]), \+ ( Rv = [Z|_], ( Z = tok(id, _, _) ; Z = tok(p, Zp, _), memberchk(Zp, [')', ']']) ; Z = tok(kw, Zk, _), memberchk(Zk, [if, while, switch, for]) ) ) -> Tys = yes ; Tys = no ), Ex = yes, ( Nx == p-')' -> Rm = no ; Rm = yes ), ( memberchk(Nx, [p-'=', p-'->', p-'.']) -> Objs = yes ; Objs = no ) ),
    findall(K, ( Tys == yes, dr_typo_tword(K)
              ; Ex == yes, ( K = sizeof ; ccl_c23_, member(K, [false, true]) ; ccl_c_at_least(11), K = '_Alignof' )
              ; Rm == yes, member(K, [do, else, for, goto, if, return, switch, while])
              ; Rm == yes, dr_typo_within(Item, [], [], Is), ( ( memberchk(loop, Is) ; memberchk(switch, Is) ), K = break ; memberchk(loop, Is), K = continue ; memberchk(switch, Is), member(K, [case, default]) ) ), Ks).
%% ... the loops and switches whose bodies hold the name, in braces or with none
dr_typo_within([], St, H, Is) :- findall(X, ( member(X, St), X \== none ; member(tok(kw, W, _), H), dr_typo_loop(W, X) ), Is).
dr_typo_within([tok(p, '{', _)|Ts], St, H, Is) :- !, ( member(tok(kw, W, _), H), dr_typo_loop(W, X) -> true ; X = none ), dr_typo_within(Ts, [X|St], [], Is).
dr_typo_within([tok(p, '}', _)|Ts], St, _, Is) :- !, ( St = [_|St1] -> true ; St1 = [] ), dr_typo_within(Ts, St1, [], Is).
dr_typo_within([tok(p, '(', _)|Ts], St, H, Is) :- !, ccl_cds_close(Ts, 1, _, R), dr_typo_within(R, St, H, Is).
dr_typo_within([tok(p, ';', _)|Ts], St, _, Is) :- !, dr_typo_within(Ts, St, [], Is).
dr_typo_within([T|Ts], St, H, Is) :- dr_typo_within(Ts, St, [T|H], Is).
dr_typo_loop(while, loop).
dr_typo_loop(for, loop).
dr_typo_loop(do, loop).
dr_typo_loop(switch, switch).
%% ... the item of the file that holds the name, its tokens up to it, and the file's tokens before that item, the last one first
dr_typo_split([], _, It, Bf, Item, Bf) :- reverse(It, Item).
dr_typo_split([T|Ts], D, It, Bf, Item, Before) :- ( T = tok(p, V, _), memberchk(V, ['{', '(']) -> D1 is D + 1 ; T = tok(p, V, _), memberchk(V, ['}', ')']) -> D1 is D - 1 ; V = none, D1 = D ),
    (   D1 =:= 0, ( T = tok(p, ';', _) ; V == '}', \+ ( Ts = [T2|_], ( T2 = tok(id, _, _) ; T2 = tok(p, P2, _), memberchk(P2, [';', ',', '*', '=']) ), \+ memberchk(tok(p, ')', _), It) ) ) -> append([T|It], Bf, Bf1), dr_typo_split(Ts, 0, [], Bf1, Item, Before)
    ;   dr_typo_split(Ts, D1, [T|It], Bf, Item, Before) ).
%% ... the locals: those of the name's place, where the build went on after the error (ir_rc_typo_scope/2), or the walk's own
dr_typo_locals(N, L, Ls) :- nb_current('$dr_typo_scopes', Ss), member(s(N, L, Ls), Ss), !.
dr_typo_locals(_, _, Ls) :- dr_typo_locals(Ls).
dr_typo_locals(Ls) :- ( nb_current('$ir_env', E0), is_list(E0), nb_current('$ir_fn', Fn), Fn \== file -> ccl_fr_lists(E0, E), findall(X, ( member(Fr, E), member(X0-_, Fr), atom(X0), ( ir_src_name(X0, X) -> true ; X = X0 ) ), Ls0) ; Ls0 = [] ),
    ( nb_current('$ccl_scope', Ss0), is_list(Ss0) -> ccl_fr_lists(Ss0, Ss), findall(X, ( member(Fr, Ss), member(X-_, Fr), atom(X) ), Ls1) ; Ls1 = [] ), append(Ls0, Ls1, Ls2), sort(Ls2, Ls).
%% ... a name of the unit's tables, visible where the file wrote it before or where a header has it
dr_typo_global(X, K, Before, Tys, Objs) :- ccl_tab_list('$ccl_gscope', L), member(X-T, L), atom(X), \+ ( Objs == yes, catch(ccl_resolve_type(T, fn(_, _, _)), _, fail) ), dr_typo_seen(X, Before, K).
dr_typo_global(X, K, Before, _, no) :- ccl_tab_list('$ccl_enums', L), member(X-V, L), atom(X), integer(V), dr_typo_seen(X, Before, K).
dr_typo_global(X, K, Before, yes, _) :- ccl_tab_list('$ccl_typedefs', L), member(X-_, L), atom(X), dr_typo_seen(X, Before, K).
dr_typo_seen(X, Item-Before, K) :- ( ( memberchk(tok(id, X, _), Before) ; memberchk(tok(id, X, _), Item) ) -> K = file ; nb_current('$dr_tok_file', _-Ts), memberchk(tok(id, X, _), Ts) -> fail ; K = header ).
%% ... where the name is declared: a local's own place in the item, the file's last declaration before it, a header's
dr_typo_place(local, F, C, L, Item, _, at(F, DL)) :- dr_typo_blocks(Item, none, C, L, [[]], DL).
dr_typo_place(file, F, C, _, _, Before, at(F, DL)) :- dr_typo_last(Before, 0, C, DL), integer(DL), !.
dr_typo_place(K, _, C, _, _, _, at(P, DL)) :- K \== local, ( nb_current('$dr_inc_chains', Ics) -> findall(H, ( member(H-_, Ics), atom(H) ), Hs0) ; Hs0 = [] ), pp_header_files(Hs1), append(Hs0, Hs1, Hs2), sort(Hs2, Hs), dr_hdrs_in(Hs, P), catch(read_file_to_codes(P, Cs), _, fail), atom_codes(A, Cs), once(sub_atom(A, _, _, _, C)), catch(dr_file_tokens(P, Ts), _, fail), reverse(Ts, Rs), dr_typo_last(Rs, 0, C, DL), integer(DL), !.
dr_typo_place(file, F, C, _, Item, Before, at(F, DL)) :- ( memberchk(tok(id, C, DL), Item) -> true ; append(_, [tok(id, C, DL)|R], Before), \+ memberchk(tok(id, C, _), R) ), integer(DL), !.
%% ... the last declaration at no brace's nor parenthesis's depth, its tokens from the last: after a type or a star, before what ends a declarator
dr_typo_last([tok(p, N, _), tok(id, C, DL), T|_], D, C, DL) :- ( N == '(' -> D =:= 1 ; D =:= 0, memberchk(N, [';', '=', ',', '[']) ), ( T = tok(id, _, _) ; T = tok(kw, _, _) ; T = tok(p, '*', _) ; T = tok(p, ',', _) ), !.
dr_typo_last([tok(p, N, _), tok(id, C, DL)|R], D, C, DL) :- ( D =:= 1 ; D =:= 0, N == '}' ), memberchk(N, [',', '=', '}']), dr_typo_enum(R, 0), !.
dr_typo_last([tok(p, ',', _), tok(id, C, DL), tok(p, '(', _), tok(id, M, _)|_], _, C, DL) :- atom(M), sub_atom(M, 0, _, _, '__MATH'), !.   % glibc's <bits/mathcalls.h>, `__MATHCALLX (fabs,, (_Mdouble_ __x), (__const__));'
dr_typo_last([T|R], D, C, DL) :- ( T = tok(p, P, _), memberchk(P, ['}', ')']) -> D1 is D + 1 ; T = tok(p, P, _), memberchk(P, ['{', '(']) -> D1 is D - 1 ; D1 = D ), dr_typo_last(R, D1, C, DL).
dr_typo_enum([tok(p, '{', _)|R], 0) :- !, ( R = [tok(kw, enum, _)|_] ; R = [tok(id, _, _), tok(kw, enum, _)|_] ), !.
dr_typo_enum([T|R], D) :- ( T = tok(p, P, _), memberchk(P, ['}', ')']) -> D1 is D + 1 ; T = tok(p, P, _), memberchk(P, ['{', '(']) -> D1 is D - 1 ; D1 = D ), D1 >= 0, dr_typo_enum(R, D1).
dr_typo_blocks([], _, _, _, Fs, DL) :- member(F, Fs), F = [DL|_], !.
dr_typo_blocks([tok(K, V, LT)|Ts], Pv, C, L, Fs, DL) :-
    (   K == p, V == '{' -> Fs1 = [[]|Fs] ; K == p, V == '}' -> ( Fs = [_, A|Fr] -> Fs1 = [A|Fr] ; Fs1 = Fs )
    ;   K == id, V == C, Ts = [tok(p, N, _)|_], memberchk(N, [';', '=', ',', '[', ')', ':']), ( Pv = id-_ ; Pv = kw-W, \+ memberchk(W, [return, case, goto, sizeof, else, do]) ; Pv == p-'*' ; Pv == p-',' ) -> Fs = [F|Fr], ( Pv == p-',', F = [_|_] -> Fs1 = Fs ; Fs1 = [[LT|F]|Fr] )
    ;   Fs1 = Fs ),
    dr_typo_blocks(Ts, K-V, C, L, Fs1, DL).
dr_typo_note(none, _).
dr_typo_note(at(P, DL), C) :- dr_note_line(P, DL, ['\'', C, '\' declared here']).
%% THE LIBRARY FUNCTIONS THAT CLANG KNOWS BY NAME (1.6.24): a call of one that nothing declares is clang's `call to undeclared
%% library function 'printf' with type 'int (const char *, ...)'; ...', and a note names the header that declares it -- the
%% type as clang 23 spells it, `__size_t' and its `aka' among them, each taken from clang 23's own words; another name has
%% a call's words, `call to undeclared function 'puts'; ...', as clang's has for a name it does not know so
dr_lib_fn(printf, '''int (const char *, ...)''', 'stdio.h').
dr_lib_fn(sprintf, '''int (char *restrict, const char *restrict, ...)''', 'stdio.h').
dr_lib_fn(snprintf, '''int (char *restrict, __size_t, const char *restrict, ...)'' (aka ''int (char *restrict, unsigned long, const char *restrict, ...)'')', 'stdio.h').
dr_lib_fn(scanf, '''int (const char *restrict, ...)''', 'stdio.h').
dr_lib_fn(sscanf, '''int (const char *restrict, const char *restrict, ...)''', 'stdio.h').
dr_lib_fn(malloc, '''void *(__size_t)'' (aka ''void *(unsigned long)'')', 'stdlib.h').
dr_lib_fn(calloc, '''void *(__size_t, __size_t)'' (aka ''void *(unsigned long, unsigned long)'')', 'stdlib.h').
dr_lib_fn(realloc, '''void *(void *, __size_t)'' (aka ''void *(void *, unsigned long)'')', 'stdlib.h').
dr_lib_fn(free, '''void (void *)''', 'stdlib.h').
dr_lib_fn(strlen, '''__size_t (const char *)'' (aka ''unsigned long (const char *)'')', 'string.h').
dr_lib_fn(strcpy, '''char *(char *, const char *)''', 'string.h').
dr_lib_fn(strncpy, '''char *(char *, const char *, __size_t)'' (aka ''char *(char *, const char *, unsigned long)'')', 'string.h').
dr_lib_fn(strcmp, '''int (const char *, const char *)''', 'string.h').
dr_lib_fn(strncmp, '''int (const char *, const char *, __size_t)'' (aka ''int (const char *, const char *, unsigned long)'')', 'string.h').
dr_lib_fn(strcat, '''char *(char *, const char *)''', 'string.h').
dr_lib_fn(strchr, '''char *(const char *, int)''', 'string.h').
dr_lib_fn(strrchr, '''char *(const char *, int)''', 'string.h').
dr_lib_fn(strstr, '''char *(const char *, const char *)''', 'string.h').
dr_lib_fn(memcpy, '''void *(void *, const void *, __size_t)'' (aka ''void *(void *, const void *, unsigned long)'')', 'string.h').
dr_lib_fn(memmove, '''void *(void *, const void *, __size_t)'' (aka ''void *(void *, const void *, unsigned long)'')', 'string.h').
dr_lib_fn(memset, '''void *(void *, int, __size_t)'' (aka ''void *(void *, int, unsigned long)'')', 'string.h').
dr_lib_fn(memcmp, '''int (const void *, const void *, __size_t)'' (aka ''int (const void *, const void *, unsigned long)'')', 'string.h').
dr_lib_fn(exit, '''void (int) __attribute__((noreturn))''', 'stdlib.h').
dr_lib_fn(abort, '''void (void) __attribute__((noreturn))''', 'stdlib.h').
dr_lib_fn(abs, '''int (int)''', 'stdlib.h').
dr_lib_fn(labs, '''long (long)''', 'stdlib.h').
dr_lib_fn(sqrt, '''double (double)''', 'math.h').
dr_lib_fn(pow, '''double (double, double)''', 'math.h').
dr_lib_fn(fabs, '''double (double)''', 'math.h').
dr_lib_fn(sin, '''double (double)''', 'math.h').
dr_lib_fn(cos, '''double (double)''', 'math.h').
dr_lib_fn(floor, '''double (double)''', 'math.h').
dr_lib_fn(ceil, '''double (double)''', 'math.h').
dr_lib_fn(strtol, '''long (const char *, char **, int)''', 'stdlib.h').
dr_lib_fn(strtoul, '''unsigned long (const char *, char **, int)''', 'stdlib.h').
dr_lib_fn(isdigit, '''int (int)''', 'ctype.h').
dr_lib_fn(isalpha, '''int (int)''', 'ctype.h').
dr_lib_fn(isspace, '''int (int)''', 'ctype.h').
dr_lib_fn(toupper, '''int (int)''', 'ctype.h').
dr_lib_fn(tolower, '''int (int)''', 'ctype.h').
%% ... and the C library's others that clang knows, each its type and header as clang 23 gives them (1.6.30)
dr_lib_fn(tan, '''double (double)''', 'math.h').
dr_lib_fn(asin, '''double (double)''', 'math.h').
dr_lib_fn(acos, '''double (double)''', 'math.h').
dr_lib_fn(atan, '''double (double)''', 'math.h').
dr_lib_fn(atan2, '''double (double, double)''', 'math.h').
dr_lib_fn(sinh, '''double (double)''', 'math.h').
dr_lib_fn(cosh, '''double (double)''', 'math.h').
dr_lib_fn(tanh, '''double (double)''', 'math.h').
dr_lib_fn(asinh, '''double (double)''', 'math.h').
dr_lib_fn(acosh, '''double (double)''', 'math.h').
dr_lib_fn(atanh, '''double (double)''', 'math.h').
dr_lib_fn(exp, '''double (double)''', 'math.h').
dr_lib_fn(exp2, '''double (double)''', 'math.h').
dr_lib_fn(expm1, '''double (double)''', 'math.h').
dr_lib_fn(log, '''double (double)''', 'math.h').
dr_lib_fn(log10, '''double (double)''', 'math.h').
dr_lib_fn(log2, '''double (double)''', 'math.h').
dr_lib_fn(log1p, '''double (double)''', 'math.h').
dr_lib_fn(logb, '''double (double)''', 'math.h').
dr_lib_fn(cbrt, '''double (double)''', 'math.h').
dr_lib_fn(hypot, '''double (double, double)''', 'math.h').
dr_lib_fn(fmod, '''double (double, double)''', 'math.h').
dr_lib_fn(round, '''double (double)''', 'math.h').
dr_lib_fn(lround, '''long (double)''', 'math.h').
dr_lib_fn(llround, '''long long (double)''', 'math.h').
dr_lib_fn(trunc, '''double (double)''', 'math.h').
dr_lib_fn(rint, '''double (double)''', 'math.h').
dr_lib_fn(lrint, '''long (double)''', 'math.h').
dr_lib_fn(llrint, '''long long (double)''', 'math.h').
dr_lib_fn(nearbyint, '''double (double)''', 'math.h').
dr_lib_fn(remainder, '''double (double, double)''', 'math.h').
dr_lib_fn(remquo, '''double (double, double, int *)''', 'math.h').
dr_lib_fn(fmin, '''double (double, double)''', 'math.h').
dr_lib_fn(fmax, '''double (double, double)''', 'math.h').
dr_lib_fn(fdim, '''double (double, double)''', 'math.h').
dr_lib_fn(fma, '''double (double, double, double)''', 'math.h').
dr_lib_fn(copysign, '''double (double, double)''', 'math.h').
dr_lib_fn(nan, '''double (const char *)''', 'math.h').
dr_lib_fn(frexp, '''double (double, int *)''', 'math.h').
dr_lib_fn(ldexp, '''double (double, int)''', 'math.h').
dr_lib_fn(modf, '''double (double, double *)''', 'math.h').
dr_lib_fn(scalbn, '''double (double, int)''', 'math.h').
dr_lib_fn(scalbln, '''double (double, long)''', 'math.h').
dr_lib_fn(ilogb, '''int (double)''', 'math.h').
dr_lib_fn(erf, '''double (double)''', 'math.h').
dr_lib_fn(erfc, '''double (double)''', 'math.h').
dr_lib_fn(tgamma, '''double (double)''', 'math.h').
dr_lib_fn(lgamma, '''double (double)''', 'math.h').
dr_lib_fn(sinf, '''float (float)''', 'math.h').
dr_lib_fn(cosf, '''float (float)''', 'math.h').
dr_lib_fn(tanf, '''float (float)''', 'math.h').
dr_lib_fn(expf, '''float (float)''', 'math.h').
dr_lib_fn(logf, '''float (float)''', 'math.h').
dr_lib_fn(powf, '''float (float, float)''', 'math.h').
dr_lib_fn(sqrtf, '''float (float)''', 'math.h').
dr_lib_fn(fabsf, '''float (float)''', 'math.h').
dr_lib_fn(floorf, '''float (float)''', 'math.h').
dr_lib_fn(ceilf, '''float (float)''', 'math.h').
dr_lib_fn(roundf, '''float (float)''', 'math.h').
dr_lib_fn(fmodf, '''float (float, float)''', 'math.h').
dr_lib_fn(atan2f, '''float (float, float)''', 'math.h').
dr_lib_fn(sinl, '''long double (long double)''', 'math.h').
dr_lib_fn(cosl, '''long double (long double)''', 'math.h').
dr_lib_fn(expl, '''long double (long double)''', 'math.h').
dr_lib_fn(logl, '''long double (long double)''', 'math.h').
dr_lib_fn(powl, '''long double (long double, long double)''', 'math.h').
dr_lib_fn(sqrtl, '''long double (long double)''', 'math.h').
dr_lib_fn(fabsl, '''long double (long double)''', 'math.h').
dr_lib_fn(floorl, '''long double (long double)''', 'math.h').
dr_lib_fn(ceill, '''long double (long double)''', 'math.h').
dr_lib_fn(llabs, '''long long (long long)''', 'stdlib.h').
dr_lib_fn(strtoll, '''long long (const char *, char **, int)''', 'stdlib.h').
dr_lib_fn(strtoull, '''unsigned long long (const char *, char **, int)''', 'stdlib.h').
dr_lib_fn(strtod, '''double (const char *, char **)''', 'stdlib.h').
dr_lib_fn(strtof, '''float (const char *, char **)''', 'stdlib.h').
dr_lib_fn(strtold, '''long double (const char *, char **)''', 'stdlib.h').
dr_lib_fn('_Exit', '''void (int) __attribute__((noreturn))''', 'stdlib.h').
dr_lib_fn(aligned_alloc, '''void *(__size_t, __size_t)'' (aka ''void *(unsigned long, unsigned long)'')', 'stdlib.h').
dr_lib_fn(isalnum, '''int (int)''', 'ctype.h').
dr_lib_fn(islower, '''int (int)''', 'ctype.h').
dr_lib_fn(isupper, '''int (int)''', 'ctype.h').
dr_lib_fn(isxdigit, '''int (int)''', 'ctype.h').
dr_lib_fn(iscntrl, '''int (int)''', 'ctype.h').
dr_lib_fn(isgraph, '''int (int)''', 'ctype.h').
dr_lib_fn(isprint, '''int (int)''', 'ctype.h').
dr_lib_fn(ispunct, '''int (int)''', 'ctype.h').
dr_lib_fn(isblank, '''int (int)''', 'ctype.h').
dr_lib_fn(strerror, '''char *(int)''', 'string.h').
dr_lib_fn(strtok, '''char *(char *, const char *)''', 'string.h').
dr_lib_fn(strspn, '''__size_t (const char *, const char *)'' (aka ''unsigned long (const char *, const char *)'')', 'string.h').
dr_lib_fn(strcspn, '''__size_t (const char *, const char *)'' (aka ''unsigned long (const char *, const char *)'')', 'string.h').
dr_lib_fn(strpbrk, '''char *(const char *, const char *)''', 'string.h').
dr_lib_fn(strxfrm, '''__size_t (char *, const char *, __size_t)'' (aka ''unsigned long (char *, const char *, unsigned long)'')', 'string.h').
dr_lib_fn(memchr, '''void *(const void *, int, __size_t)'' (aka ''void *(const void *, int, unsigned long)'')', 'string.h').
dr_lib_fn(vprintf, '''int (const char *restrict, struct __va_list_tag *)''', 'stdio.h').
dr_lib_fn(vsprintf, '''int (char *restrict, const char *restrict, struct __va_list_tag *)''', 'stdio.h').
dr_lib_fn(vsnprintf, '''int (char *restrict, __size_t, const char *restrict, struct __va_list_tag *)'' (aka ''int (char *restrict, unsigned long, const char *restrict, struct __va_list_tag *)'')', 'stdio.h').
dr_lib_fn(vscanf, '''int (const char *restrict, struct __va_list_tag *)''', 'stdio.h').
dr_lib_fn(vsscanf, '''int (const char *restrict, const char *restrict, struct __va_list_tag *)''', 'stdio.h').
dr_lib_fn(wcslen, '''__size_t (const int *)'' (aka ''unsigned long (const int *)'')', 'wchar.h').
dr_lib_fn(wcscmp, '''int (const int *, const int *)''', 'wchar.h').
dr_lib_fn(wcsncmp, '''int (const int *, const int *, __size_t)'' (aka ''int (const int *, const int *, unsigned long)'')', 'wchar.h').
dr_lib_fn(wcschr, '''int *(const int *, int)''', 'wchar.h').
%% ... AND 142 MORE (1.6.73): the names of 411 of the C17 library and of POSIX that clang 23 calls a library function, past
%% the table's 143, each taken from its own words for a call of a name that nothing declares -- <math.h>'s float and long
%% double forms and the rest of it (94), <complex.h>'s (42), strncat, vfork and <wchar.h>'s wmem* -- where a call had a
%% call's words; at C23 too, where they were C23's `use of undeclared identifier' (ir_call/4, ccl_fmt_unknown/1)
dr_lib_fn(cabs, '''double (_Complex double)''', 'complex.h').
dr_lib_fn(cabsf, '''float (_Complex float)''', 'complex.h').
dr_lib_fn(cabsl, '''long double (_Complex long double)''', 'complex.h').
dr_lib_fn(cacos, '''_Complex double (_Complex double)''', 'complex.h').
dr_lib_fn(cacosf, '''_Complex float (_Complex float)''', 'complex.h').
dr_lib_fn(cacosl, '''_Complex long double (_Complex long double)''', 'complex.h').
dr_lib_fn(carg, '''double (_Complex double)''', 'complex.h').
dr_lib_fn(cargf, '''float (_Complex float)''', 'complex.h').
dr_lib_fn(cargl, '''long double (_Complex long double)''', 'complex.h').
dr_lib_fn(ccos, '''_Complex double (_Complex double)''', 'complex.h').
dr_lib_fn(ccosf, '''_Complex float (_Complex float)''', 'complex.h').
dr_lib_fn(ccosl, '''_Complex long double (_Complex long double)''', 'complex.h').
dr_lib_fn(cexp, '''_Complex double (_Complex double)''', 'complex.h').
dr_lib_fn(cexpf, '''_Complex float (_Complex float)''', 'complex.h').
dr_lib_fn(cexpl, '''_Complex long double (_Complex long double)''', 'complex.h').
dr_lib_fn(cimag, '''double (_Complex double)''', 'complex.h').
dr_lib_fn(cimagf, '''float (_Complex float)''', 'complex.h').
dr_lib_fn(cimagl, '''long double (_Complex long double)''', 'complex.h').
dr_lib_fn(clog, '''_Complex double (_Complex double)''', 'complex.h').
dr_lib_fn(clogf, '''_Complex float (_Complex float)''', 'complex.h').
dr_lib_fn(clogl, '''_Complex long double (_Complex long double)''', 'complex.h').
dr_lib_fn(conj, '''_Complex double (_Complex double)''', 'complex.h').
dr_lib_fn(conjf, '''_Complex float (_Complex float)''', 'complex.h').
dr_lib_fn(conjl, '''_Complex long double (_Complex long double)''', 'complex.h').
dr_lib_fn(cpow, '''_Complex double (_Complex double, _Complex double)''', 'complex.h').
dr_lib_fn(cpowf, '''_Complex float (_Complex float, _Complex float)''', 'complex.h').
dr_lib_fn(cpowl, '''_Complex long double (_Complex long double, _Complex long double)''', 'complex.h').
dr_lib_fn(cproj, '''_Complex double (_Complex double)''', 'complex.h').
dr_lib_fn(cprojf, '''_Complex float (_Complex float)''', 'complex.h').
dr_lib_fn(cprojl, '''_Complex long double (_Complex long double)''', 'complex.h').
dr_lib_fn(creal, '''double (_Complex double)''', 'complex.h').
dr_lib_fn(crealf, '''float (_Complex float)''', 'complex.h').
dr_lib_fn(creall, '''long double (_Complex long double)''', 'complex.h').
dr_lib_fn(csin, '''_Complex double (_Complex double)''', 'complex.h').
dr_lib_fn(csinf, '''_Complex float (_Complex float)''', 'complex.h').
dr_lib_fn(csinl, '''_Complex long double (_Complex long double)''', 'complex.h').
dr_lib_fn(csqrt, '''_Complex double (_Complex double)''', 'complex.h').
dr_lib_fn(csqrtf, '''_Complex float (_Complex float)''', 'complex.h').
dr_lib_fn(csqrtl, '''_Complex long double (_Complex long double)''', 'complex.h').
dr_lib_fn(ctan, '''_Complex double (_Complex double)''', 'complex.h').
dr_lib_fn(ctanf, '''_Complex float (_Complex float)''', 'complex.h').
dr_lib_fn(ctanl, '''_Complex long double (_Complex long double)''', 'complex.h').
dr_lib_fn(acosf, '''float (float)''', 'math.h').
dr_lib_fn(acoshf, '''float (float)''', 'math.h').
dr_lib_fn(acoshl, '''long double (long double)''', 'math.h').
dr_lib_fn(acosl, '''long double (long double)''', 'math.h').
dr_lib_fn(asinf, '''float (float)''', 'math.h').
dr_lib_fn(asinhf, '''float (float)''', 'math.h').
dr_lib_fn(asinhl, '''long double (long double)''', 'math.h').
dr_lib_fn(asinl, '''long double (long double)''', 'math.h').
dr_lib_fn(atan2l, '''long double (long double, long double)''', 'math.h').
dr_lib_fn(atanf, '''float (float)''', 'math.h').
dr_lib_fn(atanhf, '''float (float)''', 'math.h').
dr_lib_fn(atanhl, '''long double (long double)''', 'math.h').
dr_lib_fn(atanl, '''long double (long double)''', 'math.h').
dr_lib_fn(cbrtf, '''float (float)''', 'math.h').
dr_lib_fn(cbrtl, '''long double (long double)''', 'math.h').
dr_lib_fn(copysignf, '''float (float, float)''', 'math.h').
dr_lib_fn(copysignl, '''long double (long double, long double)''', 'math.h').
dr_lib_fn(coshf, '''float (float)''', 'math.h').
dr_lib_fn(coshl, '''long double (long double)''', 'math.h').
dr_lib_fn(erfcf, '''float (float)''', 'math.h').
dr_lib_fn(erfcl, '''long double (long double)''', 'math.h').
dr_lib_fn(erff, '''float (float)''', 'math.h').
dr_lib_fn(erfl, '''long double (long double)''', 'math.h').
dr_lib_fn(exp2f, '''float (float)''', 'math.h').
dr_lib_fn(exp2l, '''long double (long double)''', 'math.h').
dr_lib_fn(expm1f, '''float (float)''', 'math.h').
dr_lib_fn(expm1l, '''long double (long double)''', 'math.h').
dr_lib_fn(fdimf, '''float (float, float)''', 'math.h').
dr_lib_fn(fdiml, '''long double (long double, long double)''', 'math.h').
dr_lib_fn(fmaf, '''float (float, float, float)''', 'math.h').
dr_lib_fn(fmal, '''long double (long double, long double, long double)''', 'math.h').
dr_lib_fn(fmaxf, '''float (float, float)''', 'math.h').
dr_lib_fn(fmaxl, '''long double (long double, long double)''', 'math.h').
dr_lib_fn(fminf, '''float (float, float)''', 'math.h').
dr_lib_fn(fminl, '''long double (long double, long double)''', 'math.h').
dr_lib_fn(fmodl, '''long double (long double, long double)''', 'math.h').
dr_lib_fn(frexpf, '''float (float, int *)''', 'math.h').
dr_lib_fn(frexpl, '''long double (long double, int *)''', 'math.h').
dr_lib_fn(hypotf, '''float (float, float)''', 'math.h').
dr_lib_fn(hypotl, '''long double (long double, long double)''', 'math.h').
dr_lib_fn(ilogbf, '''int (float)''', 'math.h').
dr_lib_fn(ilogbl, '''int (long double)''', 'math.h').
dr_lib_fn(ldexpf, '''float (float, int)''', 'math.h').
dr_lib_fn(ldexpl, '''long double (long double, int)''', 'math.h').
dr_lib_fn(lgammaf, '''float (float)''', 'math.h').
dr_lib_fn(lgammal, '''long double (long double)''', 'math.h').
dr_lib_fn(llrintf, '''long long (float)''', 'math.h').
dr_lib_fn(llrintl, '''long long (long double)''', 'math.h').
dr_lib_fn(llroundf, '''long long (float)''', 'math.h').
dr_lib_fn(llroundl, '''long long (long double)''', 'math.h').
dr_lib_fn(log10f, '''float (float)''', 'math.h').
dr_lib_fn(log10l, '''long double (long double)''', 'math.h').
dr_lib_fn(log1pf, '''float (float)''', 'math.h').
dr_lib_fn(log1pl, '''long double (long double)''', 'math.h').
dr_lib_fn(log2f, '''float (float)''', 'math.h').
dr_lib_fn(log2l, '''long double (long double)''', 'math.h').
dr_lib_fn(logbf, '''float (float)''', 'math.h').
dr_lib_fn(logbl, '''long double (long double)''', 'math.h').
dr_lib_fn(lrintf, '''long (float)''', 'math.h').
dr_lib_fn(lrintl, '''long (long double)''', 'math.h').
dr_lib_fn(lroundf, '''long (float)''', 'math.h').
dr_lib_fn(lroundl, '''long (long double)''', 'math.h').
dr_lib_fn(modff, '''float (float, float *)''', 'math.h').
dr_lib_fn(modfl, '''long double (long double, long double *)''', 'math.h').
dr_lib_fn(nanf, '''float (const char *)''', 'math.h').
dr_lib_fn(nanl, '''long double (const char *)''', 'math.h').
dr_lib_fn(nearbyintf, '''float (float)''', 'math.h').
dr_lib_fn(nearbyintl, '''long double (long double)''', 'math.h').
dr_lib_fn(nextafter, '''double (double, double)''', 'math.h').
dr_lib_fn(nextafterf, '''float (float, float)''', 'math.h').
dr_lib_fn(nextafterl, '''long double (long double, long double)''', 'math.h').
dr_lib_fn(nexttoward, '''double (double, long double)''', 'math.h').
dr_lib_fn(nexttowardf, '''float (float, long double)''', 'math.h').
dr_lib_fn(nexttowardl, '''long double (long double, long double)''', 'math.h').
dr_lib_fn(remainderf, '''float (float, float)''', 'math.h').
dr_lib_fn(remainderl, '''long double (long double, long double)''', 'math.h').
dr_lib_fn(remquof, '''float (float, float, int *)''', 'math.h').
dr_lib_fn(remquol, '''long double (long double, long double, int *)''', 'math.h').
dr_lib_fn(rintf, '''float (float)''', 'math.h').
dr_lib_fn(rintl, '''long double (long double)''', 'math.h').
dr_lib_fn(roundl, '''long double (long double)''', 'math.h').
dr_lib_fn(scalblnf, '''float (float, long)''', 'math.h').
dr_lib_fn(scalblnl, '''long double (long double, long)''', 'math.h').
dr_lib_fn(scalbnf, '''float (float, int)''', 'math.h').
dr_lib_fn(scalbnl, '''long double (long double, int)''', 'math.h').
dr_lib_fn(sinhf, '''float (float)''', 'math.h').
dr_lib_fn(sinhl, '''long double (long double)''', 'math.h').
dr_lib_fn(tanhf, '''float (float)''', 'math.h').
dr_lib_fn(tanhl, '''long double (long double)''', 'math.h').
dr_lib_fn(tanl, '''long double (long double)''', 'math.h').
dr_lib_fn(tgammaf, '''float (float)''', 'math.h').
dr_lib_fn(tgammal, '''long double (long double)''', 'math.h').
dr_lib_fn(truncf, '''float (float)''', 'math.h').
dr_lib_fn(truncl, '''long double (long double)''', 'math.h').
dr_lib_fn(strncat, '''char *(char *, const char *, __size_t)'' (aka ''char *(char *, const char *, unsigned long)'')', 'string.h').
dr_lib_fn(vfork, '''int (void)''', 'unistd.h').
dr_lib_fn(wmemchr, '''int *(const int *, int, __size_t)'' (aka ''int *(const int *, int, unsigned long)'')', 'wchar.h').
dr_lib_fn(wmemcmp, '''int (const int *, const int *, __size_t)'' (aka ''int (const int *, const int *, unsigned long)'')', 'wchar.h').
dr_lib_fn(wmemcpy, '''int *(int *, const int *, __size_t)'' (aka ''int *(int *, const int *, unsigned long)'')', 'wchar.h').
dr_lib_fn(wmemmove, '''int *(int *, const int *, __size_t)'' (aka ''int *(int *, const int *, unsigned long)'')', 'wchar.h').
%% ... AND THE REST OF CLANG 23'S LIBRARY BUILTINS OF C (1.6.161): each name that clang 23 calls a library function when nothing
%% declares it, its type and its header from clang's own words over every function of glibc's libc and libm -- the complex
%% hyperbolic and inverse functions, roundeven, fmaximum_num, __finite --, and the 21 that clang knows in a GNU mode alone
%% (dr_gnu_mode/0: no -std=c17 and kin), GNU's and BSD's mempcpy, stpcpy, strdup, bzero, index, sincos and the rest; a call
%% of mempcpy with no declaration had the words of a name that clang does not know, and the Mac job's, whose C library
%% declares it not, differed from clang's
dr_lib_fn('__finite', '''int (double)''', 'math.h').
dr_lib_fn('__finitef', '''int (float)''', 'math.h').
dr_lib_fn('__finitel', '''int (long double)''', 'math.h').
dr_lib_fn('_exit', '''void (int) __attribute__((noreturn))''', 'unistd.h') :- dr_gnu_mode.
dr_lib_fn(bcmp, '''int (const void *, const void *, __size_t)'' (aka ''int (const void *, const void *, unsigned long)'')', 'strings.h') :- dr_gnu_mode.
dr_lib_fn(bcopy, '''void (const void *, void *, __size_t)'' (aka ''void (const void *, void *, unsigned long)'')', 'strings.h') :- dr_gnu_mode.
dr_lib_fn(bzero, '''void (void *, __size_t)'' (aka ''void (void *, unsigned long)'')', 'strings.h') :- dr_gnu_mode.
dr_lib_fn(cacosh, '''_Complex double (_Complex double)''', 'complex.h').
dr_lib_fn(cacoshf, '''_Complex float (_Complex float)''', 'complex.h').
dr_lib_fn(cacoshl, '''_Complex long double (_Complex long double)''', 'complex.h').
dr_lib_fn(casin, '''_Complex double (_Complex double)''', 'complex.h').
dr_lib_fn(casinf, '''_Complex float (_Complex float)''', 'complex.h').
dr_lib_fn(casinh, '''_Complex double (_Complex double)''', 'complex.h').
dr_lib_fn(casinhf, '''_Complex float (_Complex float)''', 'complex.h').
dr_lib_fn(casinhl, '''_Complex long double (_Complex long double)''', 'complex.h').
dr_lib_fn(casinl, '''_Complex long double (_Complex long double)''', 'complex.h').
dr_lib_fn(catan, '''_Complex double (_Complex double)''', 'complex.h').
dr_lib_fn(catanf, '''_Complex float (_Complex float)''', 'complex.h').
dr_lib_fn(catanh, '''_Complex double (_Complex double)''', 'complex.h').
dr_lib_fn(catanhf, '''_Complex float (_Complex float)''', 'complex.h').
dr_lib_fn(catanhl, '''_Complex long double (_Complex long double)''', 'complex.h').
dr_lib_fn(catanl, '''_Complex long double (_Complex long double)''', 'complex.h').
dr_lib_fn(ccosh, '''_Complex double (_Complex double)''', 'complex.h').
dr_lib_fn(ccoshf, '''_Complex float (_Complex float)''', 'complex.h').
dr_lib_fn(ccoshl, '''_Complex long double (_Complex long double)''', 'complex.h').
dr_lib_fn(csinh, '''_Complex double (_Complex double)''', 'complex.h').
dr_lib_fn(csinhf, '''_Complex float (_Complex float)''', 'complex.h').
dr_lib_fn(csinhl, '''_Complex long double (_Complex long double)''', 'complex.h').
dr_lib_fn(ctanh, '''_Complex double (_Complex double)''', 'complex.h').
dr_lib_fn(ctanhf, '''_Complex float (_Complex float)''', 'complex.h').
dr_lib_fn(ctanhl, '''_Complex long double (_Complex long double)''', 'complex.h').
dr_lib_fn(finite, '''int (double)''', 'math.h') :- dr_gnu_mode.
dr_lib_fn(finitef, '''int (float)''', 'math.h') :- dr_gnu_mode.
dr_lib_fn(finitel, '''int (long double)''', 'math.h') :- dr_gnu_mode.
dr_lib_fn(fmaximum_num, '''double (double, double)''', 'math.h').
dr_lib_fn(fmaximum_numf, '''float (float, float)''', 'math.h').
dr_lib_fn(fmaximum_numl, '''long double (long double, long double)''', 'math.h').
dr_lib_fn(fminimum_num, '''double (double, double)''', 'math.h').
dr_lib_fn(fminimum_numf, '''float (float, float)''', 'math.h').
dr_lib_fn(fminimum_numl, '''long double (long double, long double)''', 'math.h').
dr_lib_fn(index, '''char *(const char *, int)''', 'strings.h') :- dr_gnu_mode.
dr_lib_fn(memalign, '''void *(__size_t, __size_t)'' (aka ''void *(unsigned long, unsigned long)'')', 'malloc.h') :- dr_gnu_mode.
dr_lib_fn(memccpy, '''void *(void *, const void *, int, __size_t)'' (aka ''void *(void *, const void *, int, unsigned long)'')', 'string.h') :- dr_gnu_mode.
dr_lib_fn(mempcpy, '''void *(void *, const void *, __size_t)'' (aka ''void *(void *, const void *, unsigned long)'')', 'string.h') :- dr_gnu_mode.
dr_lib_fn(rindex, '''char *(const char *, int)''', 'strings.h') :- dr_gnu_mode.
dr_lib_fn(roundeven, '''double (double)''', 'math.h').
dr_lib_fn(roundevenf, '''float (float)''', 'math.h').
dr_lib_fn(roundevenl, '''long double (long double)''', 'math.h').
dr_lib_fn(sincos, '''void (double, double *, double *)''', 'math.h') :- dr_gnu_mode.
dr_lib_fn(sincosf, '''void (float, float *, float *)''', 'math.h') :- dr_gnu_mode.
dr_lib_fn(sincosl, '''void (long double, long double *, long double *)''', 'math.h') :- dr_gnu_mode.
dr_lib_fn(stpcpy, '''char *(char *, const char *)''', 'string.h') :- dr_gnu_mode.
dr_lib_fn(stpncpy, '''char *(char *, const char *, __size_t)'' (aka ''char *(char *, const char *, unsigned long)'')', 'string.h') :- dr_gnu_mode.
dr_lib_fn(strcasecmp, '''int (const char *, const char *)''', 'strings.h') :- dr_gnu_mode.
dr_lib_fn(strdup, '''char *(const char *)''', 'string.h') :- dr_gnu_mode.
dr_lib_fn(strncasecmp, '''int (const char *, const char *, __size_t)'' (aka ''int (const char *, const char *, unsigned long)'')', 'strings.h') :- dr_gnu_mode.
dr_lib_fn(strndup, '''char *(const char *, __size_t)'' (aka ''char *(const char *, unsigned long)'')', 'string.h') :- dr_gnu_mode.
%% ... AND THE BUILTINS THAT CLANG NAMES AS A HEADER'S (1.6.196, asked of clang 23 over 123,456 names): alloca in GNU's modes, the
%% variable argument list's macros by the target's list type, __exp10 and Apple's __cospi and kin, the blocks run time's two and
%% x86-64's fences
dr_lib_fn(alloca, '''void *(__size_t)'' (aka ''void *(unsigned long)'')', 'stdlib.h') :- dr_gnu_mode.
dr_lib_fn(N, T, 'stdarg.h') :- dr_va_fn(N, As), ( catch(pp_arch(arm64), _, fail) -> V = '__builtin_va_list &' ; V = 'struct __va_list_tag *' ), findall(X, ( member(A, As), ( A == l -> X = V ; X = A ) ), Xs), atomic_list_concat(Xs, ', ', P), atomic_list_concat(['''void (', P, ')'''], T).
dr_lib_fn('__exp10', '''double (double)''', 'math.h').
dr_lib_fn('__exp10f', '''float (float)''', 'math.h').
dr_lib_fn('__cospi', '''double (double)''', 'math.h').
dr_lib_fn('__cospif', '''float (float)''', 'math.h').
dr_lib_fn('__sinpi', '''double (double)''', 'math.h').
dr_lib_fn('__sinpif', '''float (float)''', 'math.h').
dr_lib_fn('__tanpi', '''double (double)''', 'math.h').
dr_lib_fn('__tanpif', '''float (float)''', 'math.h').
dr_lib_fn('_Block_object_assign', '''void (void *, const void *, const int)''', 'Blocks.h').
dr_lib_fn('_Block_object_dispose', '''void (const void *, const int)''', 'Blocks.h').
dr_lib_fn(N, T, H) :- dr_x86_fn(N, T, H), \+ catch(pp_arch(arm64), _, fail).
dr_va_fn(va_start, [l, '...']).
dr_va_fn(va_end, [l]).
dr_va_fn(va_copy, [l, l]).
dr_x86_fn('_mm_pause', '''void (void)''', 'emmintrin.h').
dr_x86_fn('_mm_getcsr', '''unsigned int (void)''', 'xmmintrin.h').
dr_x86_fn('_mm_setcsr', '''void (unsigned int)''', 'xmmintrin.h').
dr_x86_fn('_mm_clflush', '''void (const void *)''', 'emmintrin.h').
dr_x86_fn('_mm_lfence', '''void (void)''', 'emmintrin.h').
dr_x86_fn('_mm_mfence', '''void (void)''', 'emmintrin.h').
dr_x86_fn('_mm_sfence', '''void (void)''', 'xmmintrin.h').
dr_gnu_mode :- \+ nb_current('$ccl_iso', yes).   % a GNU mode: no -std=c17, c23, c++20 ... (0.214's '$ccl_iso')
%% ---- the IR beside the units in the store (M4) ----------------------------------------
%% A unit's IR is kept under a predicate of its own, '$ccl_ir:<Name>'(Index,
%% Chunk) -- chunks of 3500 characters, well under the store's clause budget
%% once quoted -- with '$ccl_irmeta'(Name, Signature, Count) as the index. The
%% signature folds into one number everything the IR came from: the unit's key
%% (its time and the reader's version), the key of every unit and macro file
%% its AST reaches, the lowering's version and the host. A file whose signature
%% matches is served: not read again for its check and lowering, the check
%% having passed when the IR was made. A file whose check fails stores nothing.
%% ... AND A C++ FILE'S IR AS A FILE BESIDE THE SUMMARIES (0.221; the owner's decision 4 of 0.190: C++'s reads never use the store),
%% ~/.cicilang/cpp/ir/<name>-<fold>-<fold>.ll, keyed as the store's signature is -- the lowering's version, the host, -g's kind --
%% and by what a C++ read is read under, the summaries' own key (the reader's version, the level, the command line's macros, the
%% target, the RTTI and exceptions configuration, the program's feature-test macros), the file's text, and each file its AST
%% reaches by its time: a local header, a macro file, a library header and its summary, which is written again where one of its
%% deps moved. A file whose check fails keeps nothing, and one that names `__DATE__', `__TIME__' or `__TIMESTAMP__' none, its
%% text being its build's. The file is written under a name of its own and renamed into place (ccl_tmp_name/2), so two builds
%% at once never read half of one. CICILANG_NO_IR_CACHE set builds uncached: the gates set it (test/config.sh), and their
%% builds are their fixtures' own
dr_ir(F, AST, IR) :- ccl_lang(cpp), dr_cxx_ir_on, dr_cxx_ir_file(F, AST, P), !,
    (   catch(dr_cxx_ir_read(P, IR0), _, fail) -> dr_say(['served ', F, ' from the IR cache']), IR = IR0
    ;   dr_say(['check and lower ', F]), ccl_ir_units([AST], IR), ( dr_ir_warned -> true ; catch(dr_cxx_ir_write(P, IR), _, true) ) ).   % ... and a C++ file's not (1.6.120): a second build said none
dr_ir(F, AST, IR) :-
    dr_ir_ready, dr_ir_sig(F, AST, Sig), ccl_kb_name(F, N),   % the store's name of the file, one in every working directory (1.6.192)
    (   dr_ir_cached(N, Sig, IR0) -> dr_say(['served ', F, ' from the store']), IR = IR0
    ;   dr_say(['check and lower ', F]), ccl_ir_units([AST], IR), ( dr_ir_warned -> true ; dr_ir_remember(N, Sig, IR) ) ).   % an IR whose lowering said a warning is not kept (1.6.104): a build that the store serves lowers nothing
dr_ir_warned :- nb_current('$ir_warnings', [_|_]), !.   % a body's end's word is among them by then (ir_warn_order/2)
dr_ir_warned :- nb_current('$cpp_warns', [_|_]).   % ... and the desugaring's own (1.6.122, cpp_warn/1)
dr_ir_ready :- ccl_kb_ready, dynamic('$ccl_irmeta'/3).                % cheap; an unset global would throw
dr_ir_pred(F, P) :- atom_concat('$ccl_ir:', F, P), dynamic(P/2).
dr_ir_sig(F, AST, Sig) :-
    ccl_lowering_version(LV), ir_arch_init, ir_arch(Arch),
    dr_unit_deps(AST, Ds0), sort(Ds0, Ds),
    findall(P-K, ( member(P, [F|Ds]), ( ccl_kb_key(P, K) -> true ; K = none ) ), Keys),
    ( nb_current('$ccl_debug', Dbg0) -> true ; Dbg0 = none ), ( nb_current('$ccl_debug_kind', DK) -> true ; DK = none ), Dbg = Dbg0-DK,   % -g's IR is another IR (0.128), and the line tables alone a third (0.130)
    ( nb_current('$ccl_debug_macros', events(_)) -> DM = macros ; DM = none ),   % -fdebug-macro's IR is another again (0.134)
    ( nb_current('$ccl_fvis', FVis) -> true ; FVis = none ),   % ... and -fvisibility's (1.6.196)
    ( nb_current('$ccl_math_errno', MathE) -> true ; MathE = def ),   % ... and -fno-math-errno's (1.6.196)
    ( ir_codegen_off -> CG = syntax_only-MathE ; CG = codegen-FVis-MathE ),   % ... and -fsyntax-only's (1.6.59): its lowering asks not what code generation asks, so a later -c is served none of it
    ir_llvm_major(LM), term_to_atom(sig(LV, Arch, Keys, Dbg, DM, LM, CG), A), atom_codes(A, Cs), dr_fold(Cs, 7, 131, S1), dr_fold(Cs, 13, 137, S2), Sig = S1-S2.   % an IR is its LLVM's input, its forms the embedded LLVM's (1.6.21)
%% two folds under 2^31 (cocolog's arithmetic is not exact past 2^52), a pair for 62 bits
dr_fold([], S, _, S).
dr_fold([C|Cs], S0, M, S) :- S1 is (S0 * M + C) mod 2147483647, dr_fold(Cs, S1, M, S).
%% every file an AST reaches: the headers read into it, at any depth, and the macro files
dr_unit_deps(unit(Is), Ds) :- !, dr_items_deps(Is, Ds).
dr_unit_deps(partial(U, _, _), Ds) :- !, dr_unit_deps(U, Ds).
dr_unit_deps(summary(F), [F]) :- !.                                             % a C++ library header's summary
dr_unit_deps(_, []).
dr_items_deps([], []).
dr_items_deps([include(_, _, file(P, _, U))|Is], [P|Ds]) :- !, dr_unit_deps(U, D1), dr_items_deps(Is, D2), append(D1, D2, Ds).
dr_items_deps([include(_, _, macros(P, _))|Is], [P|Ds]) :- !,   % ... and the files that a macro file loads by a directive (0.282, ccl_macro_loads/2)
    ccl_macro_loads(P, Fs), dr_items_deps(Is, Ds1), append(Fs, Ds1, Ds).
dr_items_deps(['$spliced_files'(Ps)|Is], Ds) :- !, dr_items_deps(Is, Ds1), append(Ps, Ds1, Ds).   % ... and the files whose text the run put in place (0.310, ccl_with_spliced/3)
dr_items_deps([_|Is], Ds) :- dr_items_deps(Is, Ds).
dr_ir_cached(F, Sig, IR) :-
    '$ccl_irmeta'(F, Sig, N), dr_ir_pred(F, P),
    findall(I-C, ( T =.. [P, I, C], call(T) ), Pairs), length(Pairs, N),
    sort(Pairs, Sorted), dr_ir_join(Sorted, Codes), atom_codes(IR, Codes).
dr_ir_join([], []).
dr_ir_join([_-C|T], Codes) :- atom_codes(C, Cs), dr_ir_join(T, Rest), append(Cs, Rest, Codes).
dr_ir_remember(F, Sig, IR) :-
    dr_ir_forget(F), dr_ir_pred(F, P),
    atom_codes(IR, Codes), dr_chunks(Codes, Chunks),
    (   catch(dr_ir_store(Chunks, P, 0, N), error(resource_error(clause_length), _), fail)
    ->  assertz('$ccl_irmeta'(F, Sig, N))
    ;   dr_ir_forget(F) ).
dr_ir_forget(F) :- retractall('$ccl_irmeta'(F, _, _)), dr_ir_pred(F, P), T =.. [P, _, _], retractall(T).
dr_ir_store([], _, N, N).
dr_ir_store([C|Cs], P, I, N) :- T =.. [P, I, C], assertz(T), I1 is I + 1, dr_ir_store(Cs, P, I1, N).
dr_chunks([], []) :- !.
dr_chunks(Codes, [A|As]) :- dr_take(3500, Codes, Head, Tail), atom_codes(A, Head), dr_chunks(Tail, As).
dr_take(0, T, [], T) :- !.
dr_take(_, [], [], []) :- !.
dr_take(K, [C|Cs], [C|H], T) :- K1 is K - 1, dr_take(K1, Cs, H, T).
dr_cxx_ir_on :- \+ ( catch(os_env('CICILANG_NO_IR_CACHE', V), _, fail), V \== '' ).
dr_cxx_ir_file(F, AST, P) :-
    read_file_to_codes(F, Cs), \+ dr_text_dated(Cs), ccl_fold(Cs, 7, 131, T1), ccl_fold(Cs, 13, 137, T2),
    ccl_lowering_version(LV), ccl_reader_version(RV), ir_arch_init, ir_arch(Arch), ccl_std(Std), ccl_cmdline_key(CK), ccl_target_key(TK),
    ccl_config_key(GK), ccl_ftm_tag(FK),
    ( nb_current('$ccl_debug', Dbg0) -> true ; Dbg0 = none ), ( nb_current('$ccl_debug_kind', DK) -> true ; DK = none ),
    ( nb_current('$ccl_debug_macros', events(_)) -> DM = macros ; DM = none ),
    dr_unit_deps(AST, Ds0), sort(Ds0, Ds), dr_cxx_key_deps(Ds, Keys0), sort(Keys0, Keys),
    ccl_file_id(F, Id), ccl_kb_dirs_key(dirs, SDs),   % the file itself, and the search directories, by which `__has_include' answers (1.6.192)
    findall(FlV, ( member(FlK, ['$ccl_fvis', '$ccl_no_static_dtors', '$ccl_math_errno']), ( nb_current(FlK, FlV) -> true ; FlV = none ) ), Fls),   % ... and the flags that change the lowering alone, -fvisibility=, -fno-c++-static-destructors, -fno-math-errno (1.6.196)
    ir_llvm_major(LM), term_to_atom(cxxir(LV, RV, Arch, Std, CK, TK, GK, FK, Dbg0-DK, DM, LM, Id, SDs, T1-T2, Keys, Fls), A), atom_codes(A, Ks),
    ccl_fold(Ks, 7, 131, S1), ccl_fold(Ks, 13, 137, S2),
    ccl_sum_dir(SD), atomic_list_concat(Parts, '/', F), last(Parts, Base), atomic_list_concat([SD, '/ir/', Base, '-', S1, '-', S2, '.ll'], P).
%% A KEY THAT A COLD READ AND A WARM ONE GIVE ALIKE (0.221): a library header read cold is its preprocessed unit, whose items
%% name no file, and served it is its summary, the header and the summary's file -- so the key of the first build, over a
%% cold read, was never met again. A library header stands for the files its summary records (`dep(P, T)', the files its
%% preprocessor pulled, with their times), a summary's own file for nothing, any other file for itself with its time
dr_cxx_key_deps([], []).
dr_cxx_key_deps([D|Ds], [D|Ks]) :- compound(D), !, dr_cxx_key_deps(Ds, Ks).   % what the run looked for, and found (1.6.193, ccl_find_now/3)
dr_cxx_key_deps([D|Ds], Ks) :- sub_atom(D, _, _, 0, '.sum'), !, dr_cxx_key_deps(Ds, Ks).
dr_cxx_key_deps([D|Ds], Ks) :- ccl_sum_file(D, F), exists_file(F), catch(ccl_sum_terms(F, Terms), _, fail),
    findall(P-T, member(dep(P, T), Terms), Ps), Ps \== [], !, dr_cxx_key_deps(Ds, K1), append(Ps, K1, Ks).
dr_cxx_key_deps([D|Ds], [I-T|Ks]) :- ccl_file_id(D, I), ( ccl_file_stamp(D, T0) -> T = T0 ; T = none ), dr_cxx_key_deps(Ds, Ks).
dr_text_dated(Cs) :- atom_codes(A, Cs), ( sub_atom(A, _, _, _, '__DATE__') ; sub_atom(A, _, _, _, '__TIME__') ; sub_atom(A, _, _, _, '__TIMESTAMP__') ), !.
dr_cxx_ir_read(P, IR) :- exists_file(P), read_file_to_codes(P, Cs), Cs \== [], atom_codes(IR, Cs).
dr_cxx_ir_write(P, IR) :- ccl_sum_dir(SD), atomic_list_concat(['mkdir -p \'', SD, '/ir\''], Mk), once(catch(proc_run(Mk, 10000, _, _), _, true)),
    atom_codes(IR, Cs), ccl_tmp_name(P, T), write_file_from_codes(T, Cs), rename_file(T, P).
dr_ll(F, Options, Flags, Objs, Objs1) :-
    nb_getval('$dr_werrors', WE0), dr_wunknown_say, dr_ignored_say, read_file_to_codes(F, Cs), atom_codes(IR, Cs),
    ( nb_getval('$dr_werrors', WE1), WE1 > WE0 -> Objs = Objs1 ; dr_emit(F, IR, Options, Flags, Objs, Objs1) ).
dr_emit(F, IR, Options, Flags, Objs, Objs1) :- memberchk(save_temps(W), Options), !, dr_save_temps(W, F, IR, Options, Flags), dr_emit_(F, IR, Options, Flags, Objs, Objs1).
dr_emit(F, IR, Options, Flags, Objs, Objs1) :- dr_emit_(F, IR, Options, Flags, Objs, Objs1).
dr_emit_(F, IR, Options, Flags, Objs, Objs1) :-
    (   memberchk(syntax_only, Options) -> Objs = Objs1
    ;   memberchk(emit_llvm, Options) -> dr_out(F, Options, ll, Out), dr_say(['write ', Out]), atom_codes(IR, Cs), write_file_from_codes(Out, Cs), Objs = Objs1
    ;   memberchk(assembly, Options) -> dr_out(F, Options, s, Out), dr_say(['assemble ', Out]), dr_compile(F, IR, Out, ['-S'|Flags]), Objs = Objs1
    ;   memberchk(compile_only, Options) -> dr_out(F, Options, o, Out), dr_say(['compile ', Out]), dr_compile(F, IR, Out, Flags), Objs = Objs1
    ;   dr_link_obj(F, Options, Out), dr_say(['compile ', F]), ( dr_compile(F, IR, Out, Flags) -> Objs = [Out|Objs1] ; Objs = Objs1 ) ).
%% THE OBJECTS A MAC'S DEBUG MAP NAMES ARE KEPT (0.245): Mach-O keeps a program's DWARF in the objects it was linked from, and the
%% link writes a debug map that names them, which a debugger reads, and dsymutil, which clang's driver runs after its link and
%% this compiler does not (no LLVM binary: the owner's rule). So under -g on a Mac a source's object outlives the build, in the
%% user's cache as the store is (~/.cicilang/objects/<fold>-<fold>/<stem>-<fold>.o, keyed by the output's absolute path and the
%% source's), each build of the same program writing it again; anywhere else, and without -g, it is a temporary file
dr_link_obj(F, Options, Out) :- memberchk(save_temps(W), Options), !, dr_temp_name(W, F, o, Options, Out).
dr_link_obj(F, Options, Out) :-
    (   ( memberchk(debug, Options) ; memberchk(debug(_), Options) ), catch(pp_os(darwin), _, fail)
    ->  ( memberchk(out(O), Options) -> true ; O = 'a.out' ), dr_abs_path(O, AO), atom_codes(AO, OCs), dr_fold(OCs, 7, 131, S1), dr_fold(OCs, 13, 137, S2),
        ( catch(os_env('HOME', H), _, fail) -> true ; H = '/tmp' ), atomic_list_concat([H, '/.cicilang/objects/', S1, '-', S2], Dir),
        atomic_list_concat(['mkdir -p \'', Dir, '\''], Mk), once(catch(proc_run(Mk, 10000, _, _), _, true)),
        dr_abs_path(F, AF), atom_codes(AF, FCs), dr_fold(FCs, 7, 131, S3),
        dr_basename(F, Base), dr_stem(Base, Stem),
        atomic_list_concat([Dir, '/', Stem, '-', S3, '.o'], Out)
    ;   tmp_file(cicilang, T), atom_concat(T, '.o', Out) ).
%% -save-temps, =cwd AND =obj (1.6.214; clang's driver): the build's steps kept in files named after the source, in the working directory or
%% beside -o's file: the preprocessed text, `m.i' or `m.ii', the assembly, `m.s', and the link's object, `m.o'; the IR is LLVM's text, `m.ll',
%% where clang keeps its bitcode, `m.bc'. It was refused by name
dr_save_temps(W, F, IR, Options, Flags) :-
    ( dr_ext(F, ll) -> true ; ( ccl_lang(cpp) -> X = ii ; X = i ), dr_temp_name(W, F, X, Options, PI), dr_dd_set(Options), ( dr_pp_pass(F, Options, Ts, _) -> dr_dd_text(Ts, Options, Cs), write_file_from_codes(PI, Cs) ; true ), nb_setval('$pp_dd', []) ),
    (   memberchk(syntax_only, Options) -> true
    ;   ( memberchk(emit_llvm, Options) -> true ; dr_temp_name(W, F, ll, Options, PL), atom_codes(IR, IC), write_file_from_codes(PL, IC) ),
        ( ( memberchk(emit_llvm, Options) ; memberchk(assembly, Options) ) -> true ; dr_temp_name(W, F, s, Options, PS), dr_compile(F, IR, PS, ['-S'|Flags]) ) ).
dr_temp_name(W, F, X, Options, P) :- dr_basename(F, B), dr_stem(B, S), atomic_list_concat([S, '.', X], N), ( W == obj, memberchk(out(O), Options), sub_atom(O, _, _, _, '/') -> file_directory_name(O, D), atomic_list_concat([D, '/', N], P) ; P = N ).
dr_compile(F, IR, Out, Flags) :- dr_catch(cicilang_compile(IR, Out, Flags), E, (dr_report(F, E), fail)).
%% the output name: -o, else the input's basename with the new extension, in the working directory. THE BASENAME LOSES ITS LAST
%% SUFFIX, WHATEVER IT IS (1.6.165), as clang's: `cicilang++ -c a.cpp' wrote `a.cpp.o', and -S and -emit-llvm `a.cpp.s' and
%% `a.cpp.ll', where clang++ writes `a.o', `a.s' and `a.ll' -- only `.c' and `.ll' were taken away
dr_out(_, Options, _, Out) :- memberchk(out(Out), Options), !.
dr_out(F, _, Ext, Out) :- dr_basename(F, Base), dr_stem(Base, Stem), atomic_list_concat([Stem, '.', Ext], Out).
dr_stem(Base, Stem) :- ( sub_atom(Base, B, _, A, '.'), A > 0, \+ ( sub_atom(Base, B1, _, _, '.'), B1 > B ) -> sub_atom(Base, 0, B, _, Stem) ; Stem = Base ).
dr_basename(F, B) :- atom_codes(F, Cs), dr_after_slash(Cs, Bs), atom_codes(B, Bs).
dr_after_slash(Cs, Bs) :- ( append(_, [0'/|R], Cs), \+ memberchk(0'/, R) -> Bs = R ; Bs = Cs ).

%% the unit's expansions, for the note under a diagnostic on an expanded line
dr_remember_expansions(unit(Is)) :- !, ( append(_, ['$expansions'(Es)], Is) -> nb_setval('$dr_expansions', Es) ; nb_setval('$dr_expansions', []) ).
dr_remember_expansions(_).
%% ... but where the error is that nothing declares the macro's name: the call is the program's own (1.6.199), `println("x")' before
%% the program's println
dr_note_expansion(F, L, M) :-
    ( nb_getval('$dr_expansions', Es), member(expansion(L, N, As), Es), \+ ( member(expansion(L, N1, _), Es), member(W, ['use of undeclared identifier ''', 'call to undeclared function ''']), atomic_list_concat([W, N1, ''''], X), sub_atom(M, 0, _, _, X) )
    -> dr_place(F, L), write(': note: expanded from macro \''), write(N), write('\' on '), dr_args(As), nl
    ; true ).
dr_args([]).
dr_args([A]) :- !, dr_arg_write(A).
dr_args([A|As]) :- dr_arg_write(A), write(', '), dr_args(As).
%% A TYPE ARGUMENT AS ITS TYPE'S TEXT (1.6.24), as the messages name types: `expanded from macro 'vector' on int', where it
%% was `on base([],[int])'; an expression's argument keeps its form
dr_arg_write(A) :- compound(A), ( A = base(_, _) ; A = ptr(_, _) ; A = arr(_, _) ; A = fn(_, _, _) ), catch(ck_c_type_text(A, T), _, fail), atom(T), !, write(T).
dr_arg_write(A) :- writeq(A).

%% ---- diagnostics, clang's shape ---------------------------------------------------------
%% once: the callers' recovery fails after reporting, and must not report twice
dr_report(_, E) :- dr_stop_marker(E), !, throw(E).   % the stop at the twentieth error, or after a fatal one, is no error to say (1.6.167)
dr_report(F, error(E, W)) :- !, dr_where_file(F, W, F1), catch(once(dr_diag(F1, E, W)), X, dr_report_failed(F1, E, X)).
dr_report(F, E) :- once(dr_error(F, 0, [E])).
%% AN ERROR IN A FUNCTION OF THE PROGRAM'S OWN HEADER NAMES THE HEADER (1.6.36): the check's and the lowering's words
%% name the function and the line, and the line is the header's; the lowering keeps the file of each definition that a
%% header gives ('$ir_hfile'/2, ir_hdr_take/6, for the debug information), a library header's too, as clang names it.
%% It was the user's file with the header's line: `main.c:5: error: plain pointer not consumed' for line
%% 5 of `leak.h', where clang names `./leak.h:5'
dr_where_file(F, here(P, L), P) :- atom(P), P \== none, P \== F, integer(L), ccl_text_header(P), !.   % the reader's own place in the program's header (1.6.196)
dr_where_file(_, W, P) :- ccl_where_hfile(W, P), !.   % the header that the lowering named (ir_unknown_types/1), or the one that defines the function
dr_where_file(F, _, F).
%% A REPORT THAT RAISES AN ERROR OF ITS OWN STILL COUNTS ITS ERROR (0.302): the error and the report's own are said as they are.
%% It ran out through the driver, which printed no count, and the command took the text of the verdict in cocolog's trace
%% of the goals left to run for the verdict itself (bin/cicilang): exit 0, no output file and no word
dr_report_failed(F, E, X) :- dr_error(F, 0, ['the report of this error failed (', X, '): ', E]).
%% C23'S WORDS BELOW C23 (1.6.85): where the read of a C file stopped, its tokens up to the farthest line it reached, the first
%% of C23's forms that clang reads otherwise below C23 -- `constexpr', a name (`use of undeclared identifier'); `typeof(' under
%% an ISO level, a call of nothing (`call to undeclared function 'typeof''); `auto x =', a declaration of no type (`type
%% specifier missing, defaults to 'int''). Each was `syntax error: could not read this item'
dr_c23_stop([tok(_, _, L0)|_], N, _, _) :- integer(L0), L0 > N, !, fail.
dr_c23_stop([tok(id, constexpr, L)|_], _, L, ['use of undeclared identifier ''constexpr''']) :- !.
dr_c23_stop([tok(id, typeof, L), tok(p, '(', _)|_], _, L, ['call to undeclared function ''typeof''', Tl]) :- \+ ccl_typeof_word(typeof), !, ccl_implicit_tail(Tl).
dr_c23_stop([tok(K, auto, L), tok(id, _, _), tok(p, '=', _)|_], _, L, ['type specifier missing, defaults to ''int''; ISO C99 and later do not support implicit int [-Wimplicit-int]']) :- memberchk(K, [id, kw]), !.
dr_c23_stop([_|Ts], N, L, Ps) :- dr_c23_stop(Ts, N, L, Ps).
%% A DECLARATION THAT NAMES NO TYPE (1.6.196; C99 removed C89's implicit int; clang's err_missing_type_specifier): `const x9 = 1;',
%% `static y;', `z = 3;' and `main() { ... }' at file scope, `const b = 2;' in a block, `const m;' among a struct's members and
%% `int h(const a)' are `type specifier missing, defaults to 'int'; ISO C99 and later do not support implicit int' at the name's line,
%% where the read stopped and the word was `syntax error: could not read this item'. A run of storage words and qualifiers with
%% no type, then a declarator's name that is no typedef's; at the item's start the name alone
dr_implicit_int([tok(_, _, L0)|_], _, N, _) :- integer(L0), L0 > N, !, fail.
dr_implicit_int([T|Ts], P, _, L) :- dr_ii_begins(P), dr_ii_specs([T|Ts], 0, K, R), ( K > 0 ; P == start ), dr_ii_name(R, K, L), !.
dr_implicit_int([T|Ts], _, N, L) :- dr_implicit_int(Ts, T, N, L).
dr_ii_begins(start) :- !.
dr_ii_begins(tok(p, P, _)) :- memberchk(P, [';', '{', '}', '(', ',']).
dr_ii_specs([tok(_, W, _)|Ts], K0, K, R) :- memberchk(W, [const, volatile, static, extern, register, auto, typedef, inline, '_Thread_local']), !, K1 is K0 + 1, dr_ii_specs(Ts, K1, K, R).
dr_ii_specs(R, K, K, R).
dr_ii_name([tok(p, '*', _)|Ts], K, L) :- !, K > 0, dr_ii_name(Ts, K, L).
dr_ii_name([tok(id, X, L), tok(p, P, _)|R], K, L) :- \+ catch(ccl_typedef_of(X, _), _, fail), ( memberchk(P, ['=', ';', ',', '[']) -> true ; P == ')' -> K > 0 ; P == '(', R = [T1|_], ( T1 = tok(p, ')', _) ; T1 = tok(kw, _, _) ; T1 = tok(id, _, _) ) ).
%% A FUNCTION DEFINED IN A BLOCK (1.6.85; C17 6.9.1/1 and 6.8, [dcl.fct.def.general]/2): GNU C's nested function, which clang
%% refuses, was a syntax error with no word of why; clang's `function definition is not allowed here' at its `{', in C and in
%% C++. The read's tokens are walked with the braces' kinds: after a `;', a `{' or a `}' in a block -- not in a class's, an
%% enumeration's, a namespace's or a linkage's braces, nor in an initializer's --, type words and a name, a parenthesized
%% list and a `{'
dr_fndef_stop(Ts, N, L) :- dr_fd_walk(Ts, [], [], N, L).
dr_fd_walk([tok(_, _, L0)|_], _, _, N, _) :- integer(L0), L0 > N, !, fail.
dr_fd_walk([T|Ts], St, Hd, N, L) :- T = tok(p, P, _), memberchk(P, [';', '{', '}']), !,
    ( P == '{' -> ( dr_fd_nonblock(Hd) -> St1 = [o|St] ; St1 = [b|St] ) ; P == '}' -> ( St = [_|St1] -> true ; St1 = [] ) ; St1 = St ),
    ( St1 = [b|_], dr_fd_head(Ts, L), L =< N -> true ; dr_fd_walk(Ts, St1, [], N, L) ).
dr_fd_walk([T|Ts], St, Hd, N, L) :- dr_fd_walk(Ts, St, [T|Hd], N, L).
dr_fd_nonblock([tok(p, ')', _)|Hd]) :- \+ member(tok(p, '=', _), Hd), !, fail.   % a function's: `int h(struct p *q) {' was a tag's braces, and a definition in it had no word (1.6.214)
dr_fd_nonblock(Hd) :- member(tok(K, W, _), Hd), ( K == kw ; K == id ), memberchk(W, [struct, class, union, enum, namespace]), !.
dr_fd_nonblock(Hd) :- member(tok(p, '=', _), Hd), !.
dr_fd_nonblock(Hd) :- append(_, [tok(str, _, _), tok(_, extern, _)], Hd), !.
dr_fd_head([T|Ts], L) :- dr_fd_type_word(T), dr_fd_types(Ts, [tok(id, _, _), tok(p, '(', _)|R]), dr_fd_close(R, 1, [tok(p, '{', L)|_]), !.
dr_fd_types(R, R).
dr_fd_types([T|Ts], R) :- ( dr_fd_type_word(T) ; T = tok(p, '*', _) ), dr_fd_types(Ts, R).
dr_fd_type_word(tok(kw, W, _)) :- memberchk(W, [void, char, short, int, long, float, double, signed, unsigned, '_Bool', bool, static, inline, extern, const, volatile, auto]), !.
dr_fd_type_word(tok(id, W, _)) :- atom(W), \+ memberchk(W, [return, goto, case, else, do, sizeof]).
dr_fd_close([tok(p, ')', _)|R], 1, R) :- !.
dr_fd_close([tok(p, ')', _)|Ts], D, R) :- !, D1 is D - 1, dr_fd_close(Ts, D1, R).
dr_fd_close([tok(p, '(', _)|Ts], D, R) :- !, D1 is D + 1, dr_fd_close(Ts, D1, R).
dr_fd_close([tok(p, P, _)|_], _, _) :- memberchk(P, [';', '{', '}']), !, fail.
dr_fd_close([_|Ts], D, R) :- dr_fd_close(Ts, D, R).
%% AN EXPRESSION MISSING, A PARENTHESIS UNBALANCED AND TWO VALUES AFTER return, AT A STOP, IN CLANG'S WORDS (1.6.86; C17 6.5,
%% 6.8.6.4/1, [expr.pre]): the stopped read's tokens are walked in order with the open parentheses -- a for's, a condition's,
%% any other's -- the braces, a block's or an initializer's, and the statement's first two tokens; the first fault met before the
%% stop is said at its token's line: a binary or an assignment operator followed by `;', `)', `]', `}' or `,', `expected
%% expression'; a `;' inside an open parenthesis that is not a for's, `expected ')''; a `)' with none open followed by `;',
%% `extraneous ')' before ';'', and after a condition `extraneous ')' after condition, expected a statement'; `return' and two
%% values side by side, or a `)' with none open in a return statement, `expected ';' after return statement'. AND A STATEMENT'S
%% END (1.6.87; C17 6.8.3/1, 6.7/1, 6.8.6/1, 6.8.5/1, 6.7.9/1, 6.9/1): a value followed by a statement's first word -- a
%% keyword that begins a statement or a declaration, a name on a later line, or a `}' -- is `expected ';' at end of
%% declaration', `expected ';' after expression' or `expected ';' after return statement' by the statement's first words,
%% at the value's line; two values side by side in a for's parentheses `expected ';' in 'for' statement specifier', and in an
%% initializer's braces `expected '}''; an `if', a `while', a `switch' or a `for' with no `(' after it `expected '(' after
%% 'if''; an `else' first in a block `expected expression'; a `}' that closes nothing at file scope `extraneous closing
%% brace ('}')'; and the end of the tokens with a block open, `expected '}'' at the last token's line. Each was `syntax error:
%% could not read this item'
dr_syn_stop([tok(p, '}', L)|_], _, L, ['extraneous closing brace (''}'')']) :- !.
dr_syn_stop(Ts, N, L, Ps) :- nb_setval('$dr_syn_rest', none), b_setval('$dr_syn_at', Ts), b_setval('$dr_syn_item', Ts), dr_syn_walk(Ts, s(none, none, none), [], [], N, L, Ps), b_getval('$dr_syn_at', At), length(At, K), nb_setval('$dr_syn_left', K).   % the tokens from the fault on, counted, for the read that goes on (1.6.196, ccl_rc_fix/4)
%% ... AND ITS NOTE OF THE BRACKET THAT NOTHING CLOSES (1.6.188; clang's Parser's `to match this '('', at the innermost such
%% bracket up to the stop's line): `expected ')'' over `return (1 + 2;' and `expected '}'' at a function's end said none
%% ... WHERE TWO VALUES STAND SIDE BY SIDE the brackets are walked up to the stop, not to its line's end (1.6.191): `g(1 2, 3);' and
%% `g(1 x, 2)' said no note, the call's own `)' later on the line closing the bracket
dr_match_note(F, Ts0, L, ['expected '')''']) :- !, ( nb_current('$dr_syn_rest', R), R = [_|_], append(Pre, R, Ts0) -> Ts = Pre ; Ts = Ts0 ), dr_open_line(Ts, L, '(', ')', [], [LO|_]), dr_note_line(F, LO, ['to match this ''(''']).
dr_match_note(F, Ts0, L, ['expected ''}''']) :- !, ( nb_current('$dr_syn_rest', R), R = [_|_], append(Pre, R, Ts0) -> Ts = Pre ; Ts = Ts0 ), dr_open_line(Ts, L, '{', '}', [], [LO|_]), dr_note_line(F, LO, ['to match this ''{''']).
dr_match_note(F, Ts0, L, ['expected '']''']) :- !, ( nb_current('$dr_syn_rest', R), R = [_|_], append(Pre, R, Ts0) -> Ts = Pre ; Ts = Ts0 ), dr_open_line(Ts, L, '[', ']', [], [LO|_]), dr_note_line(F, LO, ['to match this ''[''']).   % (1.6.204)
dr_match_note(F, _, _, ['expected '':''']) :- !, nb_current('$dr_syn_open_q', LQ), integer(LQ), nb_setval('$dr_syn_open_q', none), dr_note_line(F, LQ, ['to match this ''?''']).
dr_match_note(F, Ts0, _, ['expected ''while'' in do/while loop']) :- !, nb_current('$dr_syn_rest', R), R = [_|_], append(Ts, R, Ts0), reverse(Ts, Rs), dr_syn_do_back(Rs, [], 0, 0, LD), dr_note_line(F, LD, ['to match this ''do''']).
dr_match_note(_, _, _, _).
%% the walk stands at the `)' of a cast: a type's words alone in it, and no name, no `)' and no sizeof before it
dr_syn_cast_back :- b_getval('$dr_syn_item', Ts), b_getval('$dr_syn_at', At), length(Ts, N), length(At, K), P is N - K, length(Pre, P), append(Pre, _, Ts), reverse(Pre, Rs), append(In, [tok(p, '(', _), B|_], Rs), !, In = [_|_],
    \+ ( member(T, In), \+ T = tok(p, '*', _), \+ ( T = tok(kw, W, _), ( dr_syn_type_word(W) ; memberchk(W, [const, volatile, struct, union, enum]) ) ), \+ ( T = tok(id, Tn, _), dr_syn_type_name(Tn) ) ), ( B = tok(kw, return, _) ; B = tok(p, C, _), \+ memberchk(C, [')', ']']) ), !.
%% the innermost `do' that no `while (...);' ends before the stop, its body a block or a statement (1.6.214: a block's alone), and the `?' of the
%% statement that no `:' answers, at their lines
dr_syn_do_back([T|Ts], Fw, D, C, L) :-
    (   T = tok(p, X, _), memberchk(X, ['}', ')', ']']) -> D1 is D + 1, C1 = C ; T = tok(p, X, _), memberchk(X, ['{', '(', '[']) -> D > 0, D1 is D - 1, C1 = C
    ;   D1 = D, ( D =:= 0, T = tok(kw, while, _), Ts = [tok(p, P, _)|_], memberchk(P, [';', '}']), dr_lex_close_split(Fw, 0, [tok(p, ';', _)|_]) -> C1 is C + 1 ; D =:= 0, T = tok(kw, do, L0) -> C1 is C - 1 ; C1 = C ) ),
    ( C1 < 0 -> L = L0 ; dr_syn_do_back(Ts, [T|Fw], D1, C1, L) ).
dr_syn_open_choice(L) :- b_getval('$dr_syn_item', Ts), b_getval('$dr_syn_at', At), length(Ts, N), length(At, K), P is N - K, length(Pre, P), append(Pre, _, Ts), reverse(Pre, Rs), dr_syn_choice_back(Rs, 0, 0, L).
dr_syn_choice_back([T|Ts], D, C, L) :-
    (   T = tok(p, X, _), memberchk(X, [')', ']', '}']) -> ( X == '}', D =:= 0 -> fail ; D1 is D + 1, dr_syn_choice_back(Ts, D1, C, L) )
    ;   T = tok(p, X, _), memberchk(X, ['(', '[', '{']) -> D > 0, D1 is D - 1, dr_syn_choice_back(Ts, D1, C, L)
    ;   D =:= 0, T = tok(p, ';', _) -> fail
    ;   D =:= 0, T = tok(p, ':', _) -> C1 is C + 1, dr_syn_choice_back(Ts, D, C1, L)
    ;   D =:= 0, T = tok(p, '?', LQ) -> ( C =:= 0 -> L = LQ ; C1 is C - 1, dr_syn_choice_back(Ts, D, C1, L) )
    ;   dr_syn_choice_back(Ts, D, C, L) ).
dr_open_line([], _, _, _, St, St).
dr_open_line([tok(_, _, L1)|_], L, _, _, St, St) :- integer(L1), L1 > L, !.
dr_open_line([tok(p, O, L1)|Ts], L, O, C, St0, St) :- !, dr_open_line(Ts, L, O, C, [L1|St0], St).
dr_open_line([tok(p, C, _)|Ts], L, O, C, St0, St) :- !, ( St0 = [_|St1] -> true ; St1 = [] ), dr_open_line(Ts, L, O, C, St1, St).
dr_open_line([_|Ts], L, O, C, St0, St) :- dr_open_line(Ts, L, O, C, St0, St).
dr_syn_walk([], s(tok(_, _, L), _, _), St, _, _, L, ['expected ''}''']) :- member(B, St), ( B == b ; B == n ; B = r(_) ), !.
dr_syn_walk([tok(p, O, L)|_], s(tok(p, X, _), Kx, _), [b|_], _, _, L, ['expected expression']) :- ( memberchk(X, [';', '{']) -> true ; X == ')', memberchk(Kx, [closed(cond), closed(for3)]) ), \+ ccl_lang(cpp), ( dr_syn_no_begin(O) -> true ; memberchk(O, [')', ']']) ), !.   % an operator that begins no expression where a statement begins, `< 3;' (1.6.196); a bracket that closes nothing, `return 1; ) }' (1.6.214): the item was not read
%% A WORD OR A TOKEN WHERE AN EXPRESSION IS WANTED (1.6.214; C17 6.5, 6.8; clang's ParseCastExpression, each in C alone): `x = x + return', `(while', `sizeof if', `return else', `...', an `else' that no `if' waits for,
%% `x.1' and `&& return', a label's address of nothing, `expected identifier'; and a declaration's words before a statement's, `static return', `struct while'. Each was `could not read this item', and all that follows was not read
%% ... a type and a parenthesis with no name in it, `int (int a) { ... }', which was read as a function of no name (1.6.214)
dr_syn_walk([tok(p, '(', _), T|_], s(tok(kw, W0, _), _, _), St, H, _, L, ['expected identifier or ''(''']) :- \+ ccl_lang(cpp), ( St == [] -> true ; St = [b|_] ), dr_syn_type_word(W0), dr_syn_decl_head(H), ( T = tok(kw, W, L), ( dr_syn_type_word(W) -> true ; memberchk(W, [struct, union, enum, const, volatile]) ) ; T = tok(p, ')', L) ), !.
%% ... AND A TOKEN THAT BEGINS NO DECLARATION AT FILE SCOPE (clang's ParseExternalDeclaration), `3;', `) int x;', `return', `* 3': `expected identifier or '('', a `+' or a `-' `expected external declaration'
%% by itself, a loop's word `while loop outside of a function'
dr_syn_walk([T|R], s(none, _, _), [], [], _, L, [W]) :- \+ ccl_lang(cpp), dr_syn_no_decl(T, R, L, W), !.
dr_syn_walk([tok(p, '*', _), tok(p, C, L)|_], s(P, _, _), St, H, _, L, ['expected identifier or ''(''']) :- memberchk(C, [';', ')', ',', '[', '=']), \+ ccl_lang(cpp), dr_syn_decl_head(H), \+ memberchk(tok(p, '=', _), H),
    ( St == [p(other)], P = tok(p, '(', _) -> true ; ( St == [] -> true ; St = [b|_] ), ( P = tok(kw, W, _) -> dr_syn_type_word(W) ; P = tok(id, W, _), dr_syn_type_name(W) ) ), !.
dr_syn_walk([tok(kw, W, _), tok(p, '[', L)|_], _, St, _, _, L, ['expected identifier or ''(''']) :- \+ ccl_lang(cpp), ( St == [] -> true ; St = [b|_] ), dr_syn_type_word(W), !.
dr_syn_walk([tok(kw, W, _), tok(p, '=', L)|_], s(tok(p, '(', _), _, _), [p(for)|_], _, _, L, ['expected identifier or ''(''']) :- \+ ccl_lang(cpp), dr_syn_type_word(W), !.
%% ... a jump's or a step's operand that is none, a subscript of nothing, an enumerator with no name, a member with no type (1.6.214)
dr_syn_walk([tok(kw, W, _), tok(p, O, L)|_], _, St, _, _, L, ['expected expression']) :- memberchk(W, [return, case, sizeof]), memberchk(b, St), \+ ccl_lang(cpp), dr_syn_no_begin(O), !.
dr_syn_walk([tok(p, Op, _), tok(p, C, L)|_], s(P, _, _), St, _, _, L, ['expected expression']) :- memberchk(Op, ['++', '--']), memberchk(C, [';', ')', ']', '}', ',']), memberchk(b, St), \+ ccl_lang(cpp), \+ dr_syn_postfix(tok(p, Op, L), s(P, none, none)), !.
dr_syn_walk([tok(p, '[', _), tok(p, ']', L)|_], s(P, _, _), [b|_], H, _, L, ['expected expression']) :- P \= tok(p, '[', _), \+ ccl_lang(cpp), \+ dr_syn_decl_head(H), H \== [], !.
dr_syn_walk([tok(p, B, _), tok(p, C, L)|_], _, [e(_)|_], _, _, L, ['expected identifier']) :- memberchk(B, [',', '{']), memberchk(C, [',', '=', ';', ')', '(']), \+ ccl_lang(cpp), !.
dr_syn_walk([tok(p, '{', _), tok(p, C, L)|_], s(tok(kw, enum, _), _, _), _, _, _, L, ['expected identifier']) :- memberchk(C, [',', '=', ';']), \+ ccl_lang(cpp), !.
dr_syn_walk([tok(p, '{', _), tok(p, C, L)|_], s(tok(id, _, _), _, _), _, [tok(kw, enum, _)|_], _, L, ['expected identifier']) :- memberchk(C, [',', '=', ';']), \+ ccl_lang(cpp), !.
dr_syn_walk([tok(K, C, L)|_], s(tok(p, X, _), _, _), [r(_)|_], _, _, L, ['type name requires a specifier or qualifier']) :- memberchk(X, [';', '{']), \+ ccl_lang(cpp), dr_syn_no_member(K, C), !.
dr_syn_walk([tok(id, N, L), tok(kw, W, _)|_], s(tok(p, X, _), _, _), [r(_)|_], _, _, L, ['unknown type name ''', N, '''']) :- memberchk(X, [';', '{']), \+ ccl_lang(cpp), ( dr_syn_type_word(W) -> true ; memberchk(W, [struct, union, enum]) ), \+ dr_syn_type_name(N), \+ dr_syn_attr_name(N), !.
dr_syn_walk([tok(id, N, L), tok(p, C, _)|_], s(tok(p, X, _), _, _), [r(_)|_], _, _, L, ['type name requires a specifier or qualifier']) :- memberchk(X, [';', '{']), memberchk(C, [';', ',', '[', ':']), \+ ccl_lang(cpp), \+ dr_syn_type_name(N), !.
%% ... an operator after an open parenthesis, a type in a list of names, `int f(a, int b)', and a definition's `{' where its parameters' `)' would stand (1.6.214)
dr_syn_walk([tok(p, O, L)|_], s(tok(p, '(', _), _, _), St, _, _, L, ['expected expression']) :- memberchk(b, St), \+ ccl_lang(cpp), dr_syn_no_begin(O), \+ St = [p(for)|_], !.
dr_syn_walk([tok(p, ',', _), tok(kw, W, L)|R], s(tok(id, N, _), _, _), [p(other)], H, _, L, ['expected identifier']) :- \+ ccl_lang(cpp), dr_syn_type_word(W), \+ dr_syn_type_name(N), dr_syn_decl_head(H), dr_syn_before([tok(p, ',', L), tok(kw, W, L)|R], Rs), Rs = [_, P|_], ( P = tok(p, '(', _) ; P = tok(p, ',', _) ), !.
dr_syn_walk([V, tok(p, '{', L)|R], _, [p(other)], H, _, L, ['expected '')''']) :- V = tok(K, W, _), ( K == id ; K == kw, dr_syn_type_word(W) ; K == p, W == ']' ), \+ ccl_lang(cpp), dr_syn_decl_head(H), \+ memberchk(tok(p, '=', _), H), !, nb_setval('$dr_syn_rest', [tok(p, '{', L)|R]).
dr_syn_walk([tok(p, '...', L)|_], s(tok(p, X, _), _, _), [b|_], _, _, L, ['expected expression']) :- memberchk(X, [';', '{', '}']), \+ ccl_lang(cpp), !.
dr_syn_walk([tok(p, '&&', _), T|_], s(tok(p, X, _), _, _), [b|_], _, _, L, ['expected identifier']) :- memberchk(X, [';', '{', '}']), \+ ccl_lang(cpp), T = tok(K, _, L), K \== id, !.
dr_syn_walk([tok(p, Op, _), T|_], s(P, _, _), St, _, _, L, ['expected identifier']) :- memberchk(Op, ['.', '->']), memberchk(b, St), \+ ccl_lang(cpp), T = tok(K, _, L), K \== id, \+ ( P = tok(p, B, _), memberchk(B, ['{', ',']) ), !.
dr_syn_walk([tok(p, X, _), tok(kw, else, L)|R], _, [b|_], _, _, L, ['expected expression']) :- memberchk(X, [';', '}']), \+ ccl_lang(cpp), dr_syn_before([tok(p, X, L), tok(kw, else, L)|R], Rs), \+ dr_syn_if_waits([tok(p, X, L)|Rs]), !.
dr_syn_walk([tok(kw, W0, _), tok(K, W, L)|_], _, [B|_], _, _, L, ['expected identifier or ''(''']) :- B == b, memberchk(W0, [static, extern, register, const, volatile, typedef, inline]), ( K == kw -> dr_syn_stmt_word(W) ; dr_syn_lit(K) ), \+ ccl_lang(cpp), !.
dr_syn_walk([tok(kw, enum, _), tok(K, _, L)|_], _, [B|_], _, _, L, ['expected identifier or ''{''']) :- B == b, memberchk(K, [kw, int, uint, long, ulong, float, double, chr, str]), \+ ccl_lang(cpp), !.
dr_syn_walk([tok(kw, W0, _), tok(p, C, L)|_], _, [B|_], _, _, L, ['expected identifier or ''(''']) :- B == b, memberchk(C, ['}', ')', ']']), ( dr_syn_type_word(W0) -> true ; memberchk(W0, [static, extern, register, const, volatile, typedef, inline]) ), \+ ccl_lang(cpp), !.
dr_syn_walk([tok(kw, W0, _), tok(p, '}', L)|_], _, St, _, _, L, ['expected expression']) :- memberchk(W0, [sizeof, return, case]), memberchk(b, St), W0 \== return, \+ ccl_lang(cpp), !.
dr_syn_walk([T0, tok(kw, W, L)|_], s(P, _, _), St, H, _, L, [Wd]) :- dr_syn_stmt_word(W), memberchk(b, St), \+ ccl_lang(cpp), dr_syn_wants(T0, P), !,
    ( T0 = tok(p, Op, _), memberchk(Op, [',', '*']), dr_syn_decl_head(H), dr_syn_open_none(St) -> Wd = 'expected identifier or ''(''' ; Wd = 'expected expression' ).
dr_syn_walk([tok(_, _, L0)|_], _, _, _, N, _, _) :- integer(L0), L0 > N, !, fail.
dr_syn_walk([V], P, St, H, _, L, Ps) :- dr_syn_stack(V, P, St, H, [b|_], K), dr_syn_end(V, K), dr_syn_head(V, K, St, H, H1), H1 \== [], V = tok(_, _, L), !, dr_syn_end_words(H1, Ps).   % the tokens end after a statement's value: its `;' first, then the block's `}' (1.6.87)
%% FORMS THAT STOPPED THE READ WITH NO WORDS OF CLANG'S IN C (1.6.196): `int a[3 = {' and `? 1 : ;' `expected expression'; `int a[3;' `expected ']'' with its
%% note; `n->;' `expected identifier'; `int f(int n, )' `expected parameter declarator'; `(int n int m)' `expected ')''; `int x = 1, ;' `expected identifier or
%% '(''; `c ? 2;' `expected ':'' with its note; `sizeof int'; `case ;'; `default;'; and a do's statement with no while, `expected 'while' in do/while loop'
dr_syn_walk([T0, tok(p, '=', _), tok(p, '{', L)|_], _, [s(_)|_], _, _, L, ['expected expression']) :- T0 \= tok(p, ']', _), \+ ccl_lang(cpp), !.
dr_syn_walk([tok(p, ';', L)|R], _, [s(K)|_], _, _, L, ['expected '']''']) :- ( \+ ccl_lang(cpp) -> true ; K == arr ), !, nb_setval('$dr_syn_rest', [tok(p, ';', L)|R]).
dr_syn_walk([tok(p, Op, _), tok(p, C, L)|_], _, _, _, _, L, ['expected identifier']) :- memberchk(Op, ['->', '.']), memberchk(C, [';', ')', ']', '}', ',']), \+ ccl_lang(cpp), !.
dr_syn_walk([tok(p, ',', _), tok(p, ')', L)|_], _, [p(other)|St], H, _, L, ['expected parameter declarator']) :- \+ ccl_lang(cpp), dr_syn_open_none(St), \+ memberchk(b, St), dr_syn_decl_head(H), !.
dr_syn_walk([tok(id, _, _), tok(kw, W, L)|R], _, [p(other)|St], H, _, L, ['expected '')''']) :- \+ ccl_lang(cpp), dr_syn_type_word(W), dr_syn_open_none(St), \+ memberchk(b, St), dr_syn_decl_head(H), !, nb_setval('$dr_syn_rest', [tok(kw, W, L)|R]).
dr_syn_walk([tok(p, ',', _), tok(p, ';', L)|_], _, St, H, _, L, ['expected identifier or ''(''']) :- \+ ccl_lang(cpp), dr_syn_open_none(St), dr_syn_decl_head(H), !.
dr_syn_walk([tok(p, ':', _), tok(p, ';', L)|_], _, _, _, _, L, ['expected expression']) :- \+ ccl_lang(cpp), dr_syn_open_choice(_), !.
dr_syn_walk([V, tok(p, ';', L)|_], P, St, H, _, L, ['expected '':''']) :- \+ ccl_lang(cpp), dr_syn_stack(V, P, St, H, _, K), dr_syn_end(V, K), dr_syn_open_choice(LQ), !, nb_setval('$dr_syn_open_q', LQ).
%% ... an operator before another that is no unary one, `n =< 1', `n + = 1', and a cast of nothing, `(int) ;', `expected expression'; a condition before a `}',
%% `expected statement', and before an else, `expected expression'; `int x == 1;'; a statement's word at file scope, and after a function's declarator
dr_syn_walk([tok(p, Op, _), tok(p, C, L)|_], _, _, _, _, L, ['expected expression']) :- dr_syn_binop(Op), memberchk(C, ['<', '>', '==', '/', '%', '=', '<=', '>=', '!=', '||', '|', '^', '?', '->', '.', ':', '...']), \+ ccl_lang(cpp), !.
dr_syn_walk([tok(p, ')', _), tok(p, ';', L)|_], _, _, _, _, L, ['expected expression']) :- \+ ccl_lang(cpp), dr_syn_cast_back, !.
dr_syn_walk([V, T|_], P, St, H, _, L, [Wd]) :- V = tok(p, ')', _), \+ ccl_lang(cpp), dr_syn_stack(V, P, St, H, _, closed(K)), memberchk(K, [cond, for3]), ( T = tok(p, '}', L) -> Wd = 'expected statement' ; T = tok(kw, else, L), Wd = 'expected expression' ), !.
dr_syn_walk([tok(id, _, _), tok(p, '==', L)|_], s(tok(kw, W, _), _, _), [], _, _, L, ['invalid ''=='' at end of declaration; did you mean ''=''?']) :- dr_syn_type_word(W), \+ ccl_lang(cpp), !.
dr_syn_walk([tok(id, _, _), tok(p, '==', L)|_], s(tok(kw, W, _), _, _), [b|_], _, _, L, ['invalid ''=='' at end of declaration; did you mean ''=''?']) :- dr_syn_type_word(W), \+ ccl_lang(cpp), !.
dr_syn_walk([tok(kw, W, L)|_], _, [], [], _, L, ['expected identifier or ''(''']) :- memberchk(W, [return, if, while, for, do, switch, break, continue, goto, else, case, default]), \+ ccl_lang(cpp), !.
dr_syn_walk([tok(p, ')', _), tok(kw, W, L)|_], _, [p(other)], H, _, L, ['expected function body after function declarator']) :- H \== [], memberchk(W, [return, if, while, for, do, switch, break, continue, goto]), \+ ccl_lang(cpp), !.
dr_syn_walk([V, tok(kw, W, _)|_], P, St, H, _, L, ['expected '';'' at end of declaration']) :- V = tok(p, '}', L), St = [i(Hi)|_], dr_syn_stack(V, P, St, H, [b|_], _), dr_syn_decl_head(Hi), dr_syn_next_statement(V, tok(kw, W, L), Hi), \+ ccl_lang(cpp), !.
dr_syn_walk([tok(kw, sizeof, _), tok(kw, W, L)|_], _, _, _, _, L, ['expected parentheses around type name in sizeof expression']) :- \+ ccl_lang(cpp), ( dr_syn_type_word(W) -> true ; memberchk(W, [struct, union, enum, const, volatile]) ), !.
dr_syn_walk([tok(kw, W, _), tok(p, ';', L)|_], _, _, _, _, L, ['expected expression']) :- memberchk(W, [sizeof, case]), \+ ccl_lang(cpp), !.
dr_syn_walk([tok(kw, default, L), tok(p, ';', _)|_], _, [B|_], _, _, L, ['expected '':'' after ''default''']) :- ( B == b ; B == do ), \+ ccl_lang(cpp), !.
dr_syn_walk([V, T|R], P, St, H, _, L, ['expected ''while'' in do/while loop']) :- ( V = tok(p, '}', _) ; V = tok(p, ';', _) ), \+ ccl_lang(cpp), dr_syn_stack(V, P, St, H, [do|_], _), T = tok(K, W, L), \+ ( K == kw, W == while ), !, nb_setval('$dr_syn_rest', [T|R]).
dr_syn_walk([tok(K, _, L), tok(p, '=', _)|_], _, [s(_)|_], _, _, L, ['expression is not assignable']) :- memberchk(K, [int, uint, long, ulong, float, double, chr]), !.   % a literal before `=' in a subscript, `a[0 = 1;' (1.6.91)
dr_syn_walk([tok(p, Op, _), tok(p, C, L)|_], _, _, _, _, L, ['expected expression']) :- memberchk(C, [';', ')', ']', '}', ',']), dr_syn_binop(Op), \+ ( ccl_lang(cpp), Op == '=', memberchk(C, [']', ',']) ), !.   % C++'s `[=]' and `[=, x]' are captures
dr_syn_walk([tok(p, '*', _), tok(p, ';', L)|_], s(tok(id, W, _), _, _), _, _, _, L, [Wd]) :- dr_syn_type_name(W), !, ( ccl_lang(cpp) -> Wd = 'expected unqualified-id' ; Wd = 'expected identifier or ''(''' ).   % `mytype * ;' (1.6.196)
dr_syn_walk([tok(p, Op, _), tok(p, C, L)|_], s(Prev, _, _), _, _, _, L, ['expected expression']) :- memberchk(Op, ['*', '&', '!', '~']), memberchk(C, [';', '}']), \+ Prev = tok(_, operator, _), !.   % a unary operator, or a `*' or `&' that a declarator's type takes not, before a `;' or a `}' (1.6.87): `r = r *;'
dr_syn_walk([tok(kw, return, _), P1, tok(K2, V2, L)|_], _, _, _, _, L, ['expected '';'' after return statement']) :- dr_syn_value(P1), dr_syn_value(tok(K2, V2, L)), !.
%% A JUMP WITH NO `;' (1.6.196; clang's ExpectAndConsumeSemi): `default: break }', `continue }' and `goto end' before the next statement are `expected ';'
%% after break statement', `... continue statement' and `... goto statement' at the word's line; each was `could not read this item'
dr_syn_walk([tok(kw, W, L), T|_], _, [B|_], _, _, L, [M]) :- memberchk(W, [break, continue]), memberchk(B, [b, do]), \+ ( T = tok(p, X, _), memberchk(X, [';', ':', ')', ',']) ), \+ T = tok(pp, _, _), !, atomic_list_concat(['expected \';\' after ', W, ' statement'], M).
dr_syn_walk([tok(id, _, L), T|_], s(tok(kw, goto, _), _, _), [B|_], _, _, L, ['expected \';\' after goto statement']) :- memberchk(B, [b, do]), \+ ( T = tok(p, X, _), memberchk(X, [';', ')', ',']) ), \+ T = tok(pp, _, _), !.
dr_syn_walk([tok(kw, W, _), T|_], _, _, _, _, L, ['expected ''('' after ''', W, '''']) :- memberchk(W, [if, while, switch, for]), T = tok(K, V, L), \+ ( K == p, V == '(' ), \+ ( W == if, ( memberchk(V, [constexpr, consteval]) ; K == p, V == '!' ) ), !.
dr_syn_walk([tok(p, '{', _), tok(kw, else, L)|_], _, _, _, _, L, ['expected expression']) :- !.
dr_syn_walk([tok(p, '(', _), tok(p, ';', L)|_], s(Prev, _, _), St, H, _, L, [W]) :- Prev \= tok(kw, for, _), !, ( Prev = tok(id, _, _), dr_syn_decl_head(H), ( \+ ccl_lang(cpp) ; St = [r(_)|_] ) -> W = 'expected parameter declarator' ; W = 'expected expression' ).   % a declarator's parameters or a call's arguments that a `;' cuts at once (1.6.87)
%% ... an operator that begins no expression where a statement or a for's part begins, `; < 3;', and a for's fourth `;' (1.6.196)
dr_syn_walk([tok(p, O, L)|_], s(tok(p, X, _), _, _), [St1|_], _, _, L, ['expected expression']) :- \+ ccl_lang(cpp), memberchk(St1-X, [p(for)-'(', p(for2)-';', p(for3)-';']), dr_syn_no_begin(O), !.
dr_syn_walk([tok(id, _, _), tok(p, O, L)|R], s(tok(p, ',', _), _, _), [p(for)|_], _, _, L, ['expected '';'' in ''for'' statement specifier']) :- \+ ccl_lang(cpp), dr_syn_no_begin(O), \+ memberchk(O, ['=', ',', ':']), dr_syn_for_decl(R), !.   % a declarator's name in a for's declaration before an operator, `for (int i = 0, i < 3; ...)'
dr_syn_walk([_, tok(p, ':', L)|R], _, [p(F)|_], _, _, L, ['expected '';'' in ''for'' statement specifier']) :- memberchk(F, [for, for2]), \+ ccl_lang(cpp), dr_syn_before([tok(p, ':', L)|R], Rs), dr_syn_no_choice(Rs, 0), !.   % `for (j = 0: j < n; j++)', no `?' open in the part
dr_syn_walk([tok(p, ';', L), tok(p, ')', _)|_], s(P, _, _), [p(for3)|_], _, _, L, [W]) :- \+ ccl_lang(cpp), !, ( P = tok(p, ';', _) -> W = 'expected expression' ; W = 'unexpected '';'' before '')''' ).
dr_syn_walk([tok(p, ';', L)|R], _, [p(K)|_], _, _, L, ['expected '')''']) :- \+ memberchk(K, [for, for2]), !, nb_setval('$dr_syn_rest', [tok(p, ';', L)|R]).
dr_syn_walk([tok(p, ')', _), tok(p, ')', L)|_], _, [p(cond)|St], _, _, L, ['extraneous '')'' after condition, expected a statement']) :- dr_syn_open_none(St), !.
dr_syn_walk([tok(p, C, L)|_], _, St, [tok(kw, return, _)|_], _, L, ['expected '';'' after return statement']) :- ( C == ')' ; C == ']', St = [b|_] ), dr_syn_open_none(St), !.
dr_syn_walk([tok(p, C, L), tok(p, ';', _)|_], _, St, _, _, L, [W]) :- ( C == ')' ; C == ']', St = [b|_] ), dr_syn_open_none(St), !, atomic_list_concat(['extraneous \'', C, '\' before \';\''], W).
dr_syn_walk([V, T|_], P, St, H, _, L, ['expected '';'' after do/while statement']) :- V = tok(p, ')', L), dr_syn_stack(V, P, St, H, _, closed(dowhile)), T \= tok(p, ';', _), !.   % a do's `while (...)' and no `;' (1.6.88)
dr_syn_walk([tok(kw, default, L), T|_], _, [B|_], _, _, L, ['expected '':'' after ''default''']) :- ( B == b ; B == do ), \+ ( T = tok(p, P, _), memberchk(P, [':', ';', ',', ')']) ), !.   % a switch's default with no `:' (1.6.88); C++'s `= default;' and _Generic's `default:' are taken
dr_syn_walk([tok(kw, W, _), tok(p, '=', L)|_], _, St, H, _, L, [Wd]) :- dr_syn_type_word(W), \+ ( St = [X|_], X = p(_) ), \+ H = [tok(_, template, _)|_], !, ( ccl_lang(cpp) -> Wd = 'expected unqualified-id' ; Wd = 'expected identifier or ''(''' ).   % a declaration's name lost, `int = 3;' (1.6.88); C++'s parameter `int = 3' and a template's `<int = 0>' are taken
dr_syn_walk([V, tok(p, '{', L)|R], P, St, H, _, L, ['expected '')''']) :- dr_syn_stack(V, P, St, H, [p(C)|_], K), memberchk(C, [cond, for, for2, for3]), dr_syn_cond_end(V, K, L, R), !.   % a condition's or a for's value before its block's `{' with no `)' (1.6.88)
dr_syn_walk([V, tok(id, _, _)|_], s(tok(kw, W, _), _, _), [p(grp), e(_)|_], _, _, _, _) :- V = tok(p, ')', _), dr_lex_spec_word(W), !, fail.   % a cast's `)' before a name in an enumerator's value (1.6.92): no words of the walk's
dr_syn_walk([tok(p, '}', L), T|_], _, [i(Hi)|St1], _, _, L, Ps) :- dr_syn_begin(T), \+ ( T = tok(id, W, _), dr_syn_attr_name(W) ), dr_syn_list_end_words(St1, Hi, Ps), !.   % a list's `}' before a value, `(struct P){1, 2} 3;' (1.6.94)
dr_syn_walk([tok(p, ')', _), tok(kw, Q, L), T|_], _, [p(_), r(_)|_], H, _, L, ['expected '';'' at end of declaration list']) :- ccl_lang(cpp), H \== [], memberchk(Q, [const, volatile]), dr_syn_fn_value(T), \+ dr_syn_decl_word(T), !.   % a member function's qualifier before a value, `int f() const 1;' (1.6.93)
dr_syn_walk([tok(id, _, _), T|R], s(tok(p, B, _), _, _), [e(_)|_], _, _, L, ['expected ''= constant-expression'' or end of enumerator definition']) :- memberchk(B, ['{', ',']),
    T = tok(K, X, L), K \== id, \+ ( K == p, memberchk(X, ['=', ',', '}']) ), \+ ( X == '[', R = [tok(p, '[', _)|_] ), !.   % an enumerator's name before what is no `=', `,' or `}' (1.6.189; clang's ParseEnumBody): `FOO(1)', `A 3', `A;'
%% ... a list's last value before a `;', `{ 1, 2, 3;', a comma before a `)' in a group or a call, and a keyword that is no type's for a declarator's name,
%% `int if = 3;' (1.6.196): each was `could not read this item' or another word
dr_syn_walk([V, tok(p, ';', L)|R0], P, St, H, _, L, ['expected ''}''']) :- dr_syn_stack(V, P, St, H, [i(_)|_], K), dr_syn_end(V, K), !, nb_setval('$dr_syn_rest', [tok(p, ';', L)|R0]).
dr_syn_walk([tok(p, ',', _), tok(p, ')', L)|_], _, [p(K)|St], H, _, L, ['expected expression']) :- memberchk(K, [grp, other, cond]), \+ ( K \== grp, dr_syn_decl_head(H), dr_syn_open_none(St) ), !.
dr_syn_walk([tok(kw, W0, _), tok(kw, W, L)|_], _, [B|_], _, _, L, [Wd]) :- ( B == b ; B == n ), dr_syn_type_word(W0), memberchk(W, [if, else, while, for, do, switch, case, default, return, break, continue, goto, sizeof]), !, ( ccl_lang(cpp) -> Wd = 'expected unqualified-id' ; Wd = 'expected identifier or ''(''' ).
%% ... a condition's parentheses of nothing, a for's of one `;', a type word before a literal and a goto's name (1.6.196), each
%% `syntax error: could not read this item'
dr_syn_walk([tok(p, '(', _), tok(p, ')', L)|_], s(tok(kw, W, _), _, _), _, _, _, L, ['expected expression']) :- memberchk(W, [if, while, switch]), \+ ccl_lang(cpp), !.
dr_syn_walk([tok(p, ')', L)|_], _, [p(for2)|_], _, _, L, ['expected '';'' in ''for'' statement specifier']) :- \+ ccl_lang(cpp), !.
dr_syn_walk([tok(kw, W, _), tok(K, _, L)|_], _, St, _, _, L, ['expected identifier or ''(''']) :- memberchk(K, [int, uint, long, ulong, float, double, chr, str]), memberchk(W, [void, char, short, int, long, float, double, signed, unsigned]), \+ ccl_lang(cpp), dr_syn_open_none(St), !.
dr_syn_walk([tok(kw, goto, _), tok(p, ';', L)|_], _, _, _, _, L, ['expected identifier']) :- \+ ccl_lang(cpp), !.
dr_syn_walk([V, tok(p, '(', _), tok(p, C, L)|_], _, [e(_)|_], _, _, L, ['expected expression']) :- memberchk(C, ['}', ']', ';']), V = tok(K, _, _), dr_syn_lit(K), !.   % a call of a literal in an enumerator, `A = 1 ( }' (1.6.199)
dr_syn_walk([V, T|R0], P, St, H, _, L, Ps) :- \+ dr_syn_extern_str(V, P), dr_syn_stack(V, P, St, H, St1, K), ( dr_syn_end(V, K) ; dr_syn_postfix(V, P) ), dr_syn_side_at(St1, V, T, H, K, L, Ps), !, nb_setval('$dr_syn_rest', [T|R0]).   % the tokens from the stop on, for its bracket's note (1.6.191, dr_match_note/4)
dr_syn_walk([T|Ts], P, St, H, N, L, Ps) :- dr_syn_stack(T, P, St, H, St1, K), dr_syn_head(T, K, St, H, H1), dr_syn_rec_in(T, P, St, H, R1), b_setval('$dr_syn_at', Ts), dr_syn_walk(Ts, s(T, K, R1), St1, H1, N, L, Ps).
%% ... a case's value and no `:' (1.6.88)
dr_syn_side_at(_, V, T, [tok(kw, case, _)|_], _, L, ['expected '':'' after ''case''']) :- \+ ( T = tok(p, P, _), memberchk(P, [':', '...']) ), ( dr_syn_begin(T) ; T = tok(kw, _, _) ; T = tok(p, '}', _) ), V = tok(_, _, L), !.
dr_syn_side_at(St, V, T, H, K, L, Ps) :- dr_syn_side(St, V, T, H, K, L, Ps).
%% ... a condition's value before a `{': a literal, a name -- in C++ where the block's first token is on a later line, which
%% a functional cast's braces, `S{1}', are not -- or in C++ a call's `)' (C's compound literal is taken)
dr_syn_cond_end(tok(K, _, _), _, _, _) :- memberchk(K, [int, uint, long, ulong, float, double, chr, str]), !.
dr_syn_cond_end(tok(id, _, _), _, L, R) :- ( ccl_lang(cpp) -> R = [tok(_, _, L1)|_], integer(L), integer(L1), L1 > L ; true ), !.
dr_syn_cond_end(tok(p, ')', _), closed(K), _, _) :- memberchk(K, [other, grp]), ccl_lang(cpp), !.
dr_syn_cond_end(tok(p, Op, _), none, _, _) :- memberchk(Op, ['++', '--']).   % a postfix step, `x++ {' (1.6.93)
%% ... a string after `extern' or `operator' is a linkage's or a literal operator's, no value
dr_syn_extern_str(tok(str, _, _), s(tok(_, W, _), _, _)) :- memberchk(W, [extern, operator]).
%% ... a value's end V and the token T after it, by the place that V leaves: a for's parentheses, an initializer's braces in
%% C, an enumeration's, a record's members, a block or file scope
dr_syn_side([p(F)|_], V, T, _, _, L, ['expected '';'' in ''for'' statement specifier']) :- memberchk(F, [for, for2]), \+ dr_syn_angle(V), dr_syn_begin(T), T = tok(_, _, L), !.
dr_syn_side([i(_)|_], V, T, _, _, L, ['expected ''}''']) :- dr_syn_begin(T), \+ dr_syn_joined(V, T), T = tok(_, _, L), !.   % a C++ list's braces where they are surely a list's (1.6.93); the others are u(H), with no stop in them
dr_syn_side([p(K), B|_], _, tok(p, C, L), _, _, L, ['expected '')''']) :- memberchk(C, [']', '}']), memberchk(K, [cond, dowhile, other, grp]), B == b, \+ ccl_lang(cpp), !.   % a bracket of another kind where the parenthesis would close, `if (x ] 1)' (1.6.214)
dr_syn_side([s(_), B|_], _, tok(p, C, L), _, _, L, ['expected '']''']) :- memberchk(C, [')', '}']), B == b, \+ ccl_lang(cpp), !.
dr_syn_side([p(K)|_], V, T, _, _, L, ['expected '')''']) :- memberchk(K, [cond, dowhile, other, grp, for3]), dr_syn_pair(K, V, T), T = tok(_, _, L), !.   % two values side by side in a parenthesis (1.6.93)
dr_syn_side([s(arr)|_], V, T, _, _, L, ['expected '']''']) :- dr_syn_pair(grp, V, T), T = tok(_, _, L), !.   % ... in a subscript, `a[1 2]' (1.6.204)
dr_syn_side([e(_)|_], V, tok(id, _, _), _, _, L, ['missing '','' between enumerators']) :- \+ dr_syn_angle(V), V = tok(_, _, L), !.
dr_syn_side([e(_)|_], V, T, _, Cl, L, ['expected ''}'' or '',''']) :- \+ dr_syn_angle(V), T = tok(K, X, L), K \== id, ( dr_syn_value(T) ; K == p, memberchk(X, [';', ')', ']', '{']) ; K == kw, \+ ( Cl == closed(grp), \+ dr_lex_spec_word(X) ) ), !.   % an enumerator's value before a literal, `A = 1 2' (1.6.191), a bracket, a `;' or a keyword, `A = 1 ;', `A = 1 int' (1.6.199): at that token's line, as clang
dr_syn_side([r(_)|_], V, T, H, _, L, ['expected '';'' at end of declaration list']) :- H \== [], \+ ( T = tok(p, '}', _), \+ ccl_lang(cpp) ), dr_syn_next_statement(V, T, H), V = tok(_, _, L), !.   % C takes a last member with no `;' (the reader's ccl_member_end//0)
dr_syn_side([b|_], tok(p, ')', L), T, H, closed(other), L, ['expected '';'' after expression']) :- \+ ccl_lang(cpp), H = [tok(id, W, _)|_], \+ dr_syn_type_name(W), T = tok(K, _, _), K \== kw, dr_syn_no_operator(T), !.
dr_syn_side([b|_], V, T, H, _, L, Ps) :- ( H == [] -> true ; H = [tok(kw, Ew, _)|_], memberchk(Ew, [else, do]), \+ ccl_lang(cpp) ), dr_syn_first_pair(V, T, Ps), V = tok(_, _, L), !.   % a block's statement that a name and a literal begin, `x 2;' (1.6.101)
dr_syn_side([b|_], V, T, H, _, L, Ps) :- H \== [], dr_syn_next_statement(V, T, H), V = tok(_, _, L), !, dr_syn_end_words(H, Ps).
dr_syn_side([b|_], V, tok(p, C, LC), H, _, L, Ps) :- \+ ccl_lang(cpp), V = tok(_, _, L0), dr_syn_ends_there(C, V, H), \+ ( memberchk(C, [')', ']']), \+ H = [tok(kw, return, _)|_], b_getval('$dr_syn_at', [_, _, tok(p, ';', _)|_]) ), ( C == ':' -> L = LC ; L = L0 ), !, ( H == [], V = tok(id, W, _), \+ dr_syn_type_name(W), dr_syn_nodecl(V) -> atomic_list_concat(['use of undeclared identifier \'', W, '\''], M), Ps = [M] ; append(H, [V], H1), dr_syn_end_words(H1, Ps) ).   % a bracket that closes nothing after a value, `x = x ) 1;' (1.6.214): the item was not read
dr_syn_side([b|_], V, tok(K, W, _), H, _, L, Ps) :- \+ ccl_lang(cpp), ( K == kw -> ( H == [] -> dr_syn_stmt_word(W) ; W == sizeof -> true ; memberchk(W, [case, default]), \+ H = [tok(kw, case, _)|_] ) ; H == [], V = tok(K0, _, _), dr_syn_lit(K0), ( K == id ; dr_syn_lit(K), \+ ( K0 == str, K == str ) ) ), V = tok(_, _, L), !, ( H == [], V = tok(id, N, _), \+ dr_syn_type_name(N), dr_syn_nodecl(V) -> atomic_list_concat(['use of undeclared identifier \'', N, '\''], M), Ps = [M] ; append(H, [V], H1), dr_syn_end_words(H1, Ps) ).   % ... `3 return x;'
dr_syn_side([b|_], V, tok(K, W, _), H, Cl, L, Ps) :- \+ ccl_lang(cpp), H = [H0|_], ( K == id -> \+ dr_syn_attr_name(W) ; dr_syn_lit(K) ), ( H0 = tok(id, N0, _) -> \+ dr_syn_type_name(N0) ; H0 = tok(kw, return, _) ; H0 = tok(p, _, _) ),
    ( V = tok(id, _, _) -> K == id ; V = tok(p, ']', _) ; V = tok(p, ')', _), memberchk(Cl, [closed(other), closed(grp)]), ( dr_syn_call_back -> true ; dr_syn_group_back ) ), V = tok(_, _, L), !, dr_syn_end_words(H, Ps).   % ... two values, `x = q y;', `a[1] q;', `return (s) 2;'
dr_syn_side([], V, tok(p, C, _), H, _, L, ['expected '';'' after top level declarator']) :- \+ ccl_lang(cpp), memberchk(C, [')', ']']), ( V = tok(id, _, _) ; V = tok(p, ']', _) ), dr_syn_decl_head(H), V = tok(_, _, L), !.   % `struct p *q) {' of a parameter list with no `('
dr_syn_side([do|St], V, T, H, K, L, Ps) :- !, dr_syn_side(St, V, T, H, K, L, Ps).   % a do's statement that no block holds
dr_syn_side([n|_], V, T, H, K, L, Ps) :- !, dr_syn_side([], V, T, H, K, L, Ps).   % a namespace's or a linkage block's braces are file scope (1.6.93)
dr_syn_side([], tok(p, ')', L), T, H, closed(grp), L, ['expected '';'' after top level declarator']) :- H \== [], dr_syn_begin(T), !.   % a group's `)' before a value at file scope, `int x = sizeof(int) 1;' (1.6.91)
dr_syn_side([], V, T, H, none, L, ['expected '';'' after top level declarator']) :- H \== [], dr_syn_next_statement(V, T, H), V = tok(_, _, L), !.   % a `)' that closes a call ends a statement in a block, never at file scope, where a function's head ends so
%% ... a prototype's `)' before the next declaration, `int g(int a)' and `int f(void) { ... }' on the next line (1.6.196): its parameters are typed, so
%% no K&R definition's declarations follow
dr_syn_side([], tok(p, ')', L), tok(kw, W, _), H, closed(other), L, ['expected \';\' after top level declarator']) :- H \== [], ( dr_syn_type_word(W) -> true ; memberchk(W, [struct, union, enum, static, extern, typedef]) ), dr_syn_typed_params, !.
%% the walk stands at the `)' of a call: a name or a closed bracket before its `('
dr_syn_call_back :- b_getval('$dr_syn_at', [V|R]), dr_syn_before([V|R], Rs), dr_syn_over_paren(Rs, 0, [T|_]), ( T = tok(id, _, _) ; T = tok(p, C, _), memberchk(C, [')', ']']) ), !.
dr_syn_over_paren([T|Rs], D, R) :- ( T = tok(p, ')', _) -> D1 is D + 1, dr_syn_over_paren(Rs, D1, R) ; T = tok(p, '(', _) -> ( D =:= 0 -> R = Rs ; D1 is D - 1, dr_syn_over_paren(Rs, D1, R) ) ; dr_syn_over_paren(Rs, D, R) ).
%% the walk stands at the `)' of a group of values, no type's words in it, `(a > b) {'
dr_syn_group_back :- b_getval('$dr_syn_at', [V|R]), dr_syn_before([V|R], Rs), dr_syn_open_back(Rs, 0, none, F), ( F = tok(kw, W, _) -> \+ dr_syn_type_word(W), \+ memberchk(W, [struct, union, enum, const, volatile]) ; F = tok(id, W, _) -> \+ dr_syn_type_name(W) ; F \== none ).
%% ... the tokens that go on with no value: a bracket that closes nothing, `::', a unary operator, `...', a block's `{' after no declarator, and a `:' of no choice, case or label
dr_syn_ends_there(C, _, _) :- memberchk(C, [')', ']', '::', '!', '~', '...', '}']), !.
dr_syn_ends_there('{', V, H) :- !, H = [H0|_], \+ dr_syn_decl_head(H), \+ H0 = tok(kw, _, _), ( V = tok(p, ')', _) -> dr_syn_group_back ; true ).
dr_syn_ends_there(':', _, H) :- H = [H0|_], \+ H0 = tok(kw, case, _), \+ dr_syn_open_choice(_).
%% A BLOCK'S STATEMENT THAT A NAME AND A LITERAL BEGIN (1.6.101): `x 2;' alone on its line was `syntax error: could not read this
%% item', the head before the first value empty; it is clang's `expected ';' after expression', and a type's name before a
%% literal, `I 2;', a declaration's `expected identifier or '('', in C++ `expected unqualified-id'
dr_syn_typed_params :- b_getval('$dr_syn_item', Ts), b_getval('$dr_syn_at', At), length(Ts, N), length(At, K), P is N - K, length(Pre, P), append(Pre, _, Ts), reverse(Pre, Rs), dr_syn_open_back(Rs, 0, none, tok(kw, W, _)), ( dr_syn_type_word(W) -> true ; memberchk(W, [struct, union, enum, const]) ), !.
dr_syn_open_back([T|Ts], D, F, R) :- ( T = tok(p, ')', _) -> D1 is D + 1, dr_syn_open_back(Ts, D1, T, R) ; T = tok(p, '(', _) -> ( D =:= 0 -> R = F ; D1 is D - 1, dr_syn_open_back(Ts, D1, T, R) ) ; dr_syn_open_back(Ts, D, T, R) ).
dr_syn_first_pair(tok(id, W, WL), tok(K, _, _), Ps) :- memberchk(K, [int, uint, long, ulong, float, double, chr]), \+ dr_syn_attr_name(W), ( ccl_lang(cpp) -> true ; dr_syn_type_name(W) -> true ; \+ dr_syn_nodecl(tok(id, W, WL)) ), !,
    ( dr_syn_type_name(W), ccl_lang(cpp) -> Ps = ['expected unqualified-id'] ; dr_syn_type_name(W) -> Ps = ['expected identifier or ''('''] ; Ps = ['expected '';'' after expression'] ).
%% ... AND ONE THAT A NAME BEGINS WITH A WORD THAT GOES ON WITH NO EXPRESSION (1.6.196; clang's ParseExprStatement, C alone): `retunr p + 1;',
%% `blent long y;', `x "s";' -- a name that nothing declares is `use of undeclared identifier', and the statement ends at its `;'
dr_syn_first_pair(V, T, Ps) :- \+ ccl_lang(cpp), V = tok(id, W, _), dr_syn_no_operator(T), \+ dr_syn_attr_name(W), \+ dr_syn_type_name(W), \+ memberchk(W, [asm, '__asm', '__asm__', '__extension__', '__label__', defer, own, drop, move, tie]),
    ( dr_syn_nodecl(V) -> atomic_list_concat(['use of undeclared identifier \'', W, '\''], M), Ps = [M] ; dr_syn_object(W), Ps = ['expected '';'' after expression'] ).
dr_syn_no_operator(tok(K, X, _)) :- ( memberchk(K, [str, int, uint, long, ulong, float, double, chr]) -> true ; K == id -> \+ dr_syn_attr_name(X) ; K == kw -> dr_syn_type_word(X) ; K == p, memberchk(X, ['{', '!', '~']) ), !.
%% no token of the item before it is the name, a statement of the name alone aside, nor has the file it
dr_syn_nodecl(tok(id, W, L)) :- b_getval('$dr_syn_item', Ts), \+ ( append(_, [P, tok(id, W, L1), Q|_], Ts), integer(L1), L1 =< L, dr_syn_lone(P, Q, L1, L) ),
    \+ ( catch(ccl_type_of(id(W), Ty), _, fail), Ty \== unknown ), \+ dr_syn_typedef(W).
dr_syn_lone(P, Q, L1, L) :- \+ ( ( P = tok(p, C, _), memberchk(C, [';', '{', '}', ')', ':']) ; P = tok(kw, X, _), memberchk(X, [else, do]) ), ( Q = tok(p, ';', _) ; L1 == L ) ).
dr_syn_typedef(W) :- catch(ccl_resolve_type(base([], [typedef(W)]), R), _, fail), R \= base(_, [typedef(_)]), !.
%% ... an object or a function of the name: the file's, or one that a declaration of the item before it, no typedef, gives
dr_syn_object(W) :- \+ dr_syn_typedef(W), ( catch(ccl_type_of(id(W), Ty), _, fail), Ty \== unknown -> true
    ;   b_getval('$dr_syn_item', Ts), append(Pre, [P, tok(id, W, _), tok(p, C1, _)|_], Ts), memberchk(C1, ['=', ';', ',', '[', ')']), ( P = tok(id, _, _) ; P = tok(kw, X, _), dr_syn_type_word(X) ; P = tok(p, C, _), memberchk(C, ['*', ',']) ),
        append(Pre, [P], Pre1), ccl_rc_stmt_start(Pre1, _, St), \+ memberchk(tok(kw, typedef, _), St) ), !.
%% ... a name that the file's tokens hold once and no header can declare, `retrun 0;' (1.6.196)
dr_syn_undeclared(W) :- nb_current('$ccl_src_file', F), atom(F), atom(W), ccl_lang(c), dr_tok_undeclared(W),
    catch(dr_file_tokens(F, Ts), _, fail), findall(x, member(tok(id, W, _), Ts), [_]), !.   % ... in C, by the tables of what the read had (1.6.196)
dr_syn_undeclared(W) :- nb_current('$ccl_src_file', F), atom(F), catch(( read_file_to_codes(F, Cs), ccl_tokens(Cs, Ts, _) ), _, fail), \+ memberchk(tok(pp, _, _), Ts), findall(x, member(tok(id, W, _), Ts), [_]).
dr_tok_undeclared(W) :- atom(W), \+ ( catch(ccl_declared(W, _), _, fail) ; catch(ccl_typedef_of(W, _), _, fail) ; catch(ccl_enum_value(W, _), _, fail) ; catch(pp_macro(W, _, _), _, fail) ; catch(dr_fn_macro(W, _, _), _, fail) ; catch(pp_header_macro(W, _, _), _, fail) ; ccl_gnu_word(W) ), !.
%% TWO VALUES SIDE BY SIDE IN A PARENTHESIS (1.6.93): two literals, a name and a literal, a postfix step and a value, and in C a literal
%% and a name, and two names in a condition's or a group's; two strings are one, as C joins them, and C++'s literal before a name
%% is a user-defined literal's
dr_syn_pair(_, tok(K1, _, _), tok(K2, _, _)) :- dr_syn_lit(K1), dr_syn_lit(K2), \+ ( K1 == str, K2 == str ), !.
dr_syn_pair(_, tok(id, W, _), tok(K2, _, _)) :- dr_syn_lit(K2), K2 \== str, \+ dr_syn_attr_name(W), !.
dr_syn_pair(_, V, T) :- V = tok(K1, _, _), T = tok(id, W, _), dr_syn_lit(K1), \+ dr_syn_attr_name(W), \+ dr_syn_udl(V, T), !.
dr_syn_pair(_, tok(p, Op, _), T) :- memberchk(Op, ['++', '--']), dr_syn_value(T), \+ ( T = tok(id, W, _), dr_syn_attr_name(W) ), !.
dr_syn_pair(K, tok(id, V, _), tok(id, W, _)) :- \+ ccl_lang(cpp), memberchk(K, [cond, dowhile, grp]), \+ dr_syn_type_name(V), \+ dr_syn_attr_name(V), \+ dr_syn_attr_name(W).
dr_syn_lit(K) :- memberchk(K, [int, uint, long, ulong, float, double, chr, str]), !.
dr_syn_joined(tok(str, _, _), tok(str, _, _)) :- !.
dr_syn_joined(V, T) :- dr_syn_udl(V, T).
%% C++'s literal and a suffix's name on its line, a user-defined literal's (1.6.93): the program's suffixes begin with `_', and
%% the standard library's are chrono's, complex's, string's and string_view's
dr_syn_udl(tok(K, _, L1), tok(id, W, L2)) :- ccl_lang(cpp), dr_syn_lit(K), L1 == L2, ( sub_atom(W, 0, 1, _, '_') -> true ; memberchk(W, [h, min, s, ms, us, ns, d, y, i, il, if, sv]) ).
dr_syn_open_none(St) :- \+ member(p(_), St).
%% the words of a value after a list's `}', by what holds the list (1.6.94)
dr_syn_list_end_words([], _, ['expected '';'' after top level declarator']) :- !.
dr_syn_list_end_words([n|_], _, ['expected '';'' after top level declarator']) :- !.
dr_syn_list_end_words([b|_], Hi, Ps) :- !, dr_syn_end_words(Hi, Ps).
dr_syn_list_end_words([i(_)|_], _, ['expected ''}''']) :- !.
dr_syn_list_end_words([r(_)|_], _, ['expected '';'' at end of declaration list']).
dr_syn_pop_brace([B|St], St1) :- dr_syn_brace(B), !, St1 = St.   % the stack is what it is, whatever the caller asks of it (1.6.214): `do { if (x) { x++; } }' was a do with no while at its inner `}'
dr_syn_pop_brace([_|St0], St) :- !, dr_syn_pop_brace(St0, St).
dr_syn_pop_brace([], []).
dr_syn_brace(b) :- !.
dr_syn_brace(n) :- !.
dr_syn_brace(B) :- compound(B), functor(B, F, 1), memberchk(F, [i, r, e, u]).
%% ... the stack of the open parentheses p(Kind), brackets s(Kind) and braces -- a block's b, and an initializer's i(H), a
%% record's members' r(H) and an enumeration's e(H), each with its declaration's head H -- and the kind of the token just
%% read, closed(Kind) for a `)' or a `]'
dr_syn_stack(tok(p, '(', _), s(tok(kw, while, _), _, _), [do|St], _, [p(dowhile)|St], none) :- !.   % a do's while (1.6.88)
dr_syn_stack(tok(p, '(', _), s(Prev, _, _), St, _, [p(K)|St], none) :- !, dr_syn_paren_kind(Prev, K).
dr_syn_stack(tok(p, ')', _), _, St, _, St1, closed(K)) :- St = [p(K)|St1], !.
dr_syn_stack(tok(p, ')', _), _, St, _, St, none) :- !.
dr_syn_stack(tok(p, '[', _), s(Prev, _, _), St, _, [s(K)|St], none) :- !, ( dr_syn_bound_after(Prev) -> K = arr ; K = lam ).
dr_syn_stack(tok(p, ']', _), _, St, _, St1, closed(K)) :- St = [s(K)|St1], !.
dr_syn_stack(tok(p, ']', _), _, St, _, St, none) :- !.
dr_syn_stack(tok(p, '{', _), P, St, H, [B|St], none) :- !, dr_syn_brace_kind(P, St, H, B0), ( memberchk(B0, [b, n]) -> B = B0 ; B =.. [B0, H] ).
dr_syn_stack(tok(p, '}', _), _, St, _, St1, none) :- !, dr_syn_pop_brace(St, St1).
dr_syn_stack(tok(kw, do, _), _, St, _, [do|St], none) :- !.
dr_syn_stack(tok(p, ';', _), _, [p(for)|St], _, [p(for2)|St], none) :- !.   % a for's clauses counted (1.6.93): its third is p(for3)
dr_syn_stack(tok(p, ';', _), _, [p(for2)|St], _, [p(for3)|St], none) :- !.
dr_syn_stack(_, _, St, _, St, none).
%% ... a `(' after `for', after a condition's word (`if constexpr' among them), after an attribute's, a type's or a
%% specification's word, or a call's or a group's
dr_syn_paren_kind(tok(kw, for, _), for) :- !.
dr_syn_paren_kind(tok(_, W, _), cond) :- memberchk(W, [if, while, switch, constexpr, consteval]), !.
dr_syn_paren_kind(tok(_, W, _), attr) :- memberchk(W, ['__attribute__', '__attribute', alignas, '_Alignas', '__declspec', decltype, typeof, '__typeof__', '__typeof', typeof_unqual, '_Atomic', noexcept, '__asm__', '__asm', asm, throw, requires, '_Generic', '_Static_assert', static_assert, alignof, '_Alignof', '__alignof__']), !.
dr_syn_paren_kind(tok(kw, sizeof, _), grp) :- !.   % A GROUP IN AN EXPRESSION (1.6.91): a parenthesis after `sizeof', `=' or an operator, whose `)' ends a value
dr_syn_paren_kind(tok(p, P, _), grp) :- dr_syn_binop(P), !.
dr_syn_paren_kind(tok(p, P, _), grp) :- \+ ccl_lang(cpp), memberchk(P, ['&', '!', '~']), !.   % C's `&(', `!(' and `~(' (1.6.94): `&(struct P){1 2}' at file scope
dr_syn_paren_kind(_, other).
%% ... a `[' after a name, a type's word, a `)', a `]' or a `>' is a subscript's or a bound's, any other a lambda's or an
%% attribute's
dr_syn_bound_after(tok(id, _, _)) :- !.
dr_syn_bound_after(tok(p, P, _)) :- memberchk(P, [')', ']', '>', '>>']), !.
dr_syn_bound_after(tok(kw, W, _)) :- memberchk(W, [int, char, short, long, float, double, void, signed, unsigned, '_Bool', bool, auto, wchar_t, char8_t, char16_t, char32_t]), !.
%% ... a `{' after a record's or an enumeration's head opens its members; after `=', a list's `,' or `{', in C after a cast's
%% `)' in an expression (a compound literal), and in C++ after a `[' bound's `]', a call's `(' or `,', a `return', a name
%% that no function's head ends with or a `>', a list; any other a block (a C++ list taken for a block makes a stop that
%% clang++ makes not, a block taken for a list loses one)
dr_syn_brace_kind(s(_, _, R), _, _, B) :- R \== none, R \== ty0, !, ( R == rt -> B = b ; B = R ).   % a trailing result type's brace is a body's (1.6.100)
dr_syn_brace_kind(_, _, H, n) :- ccl_lang(cpp), dr_syn_ns_head(H), !.   % a namespace's and a linkage block's braces (1.6.93)
dr_syn_brace_kind(s(tok(p, '=', _), _, _), _, _, i) :- !.
dr_syn_brace_kind(s(tok(p, P, _), _, _), [i(_)|_], _, i) :- memberchk(P, [',', '{']), !.
dr_syn_brace_kind(s(tok(p, '{', _), _, _), [u(_)|_], _, u) :- !.   % after `{' an unsure list's brace stays unsure: a body's block or a list's list
dr_syn_brace_kind(s(tok(p, ',', _), _, _), [u(_)|_], _, i) :- !.   % after `,' in an unsure list a brace is surely a list's
dr_syn_brace_kind(s(tok(p, '(', _), _, _), [p(grp)|_], _, b) :- ccl_lang(cpp), !.   % a GNU statement expression's braces, `({ ... })' (1.6.93)
dr_syn_brace_kind(s(tok(p, ')', _), closed(K), _), St, _, i) :- memberchk(K, [other, grp]), \+ ccl_lang(cpp), St \== [], !.
dr_syn_brace_kind(s(tok(p, ')', _), closed(grp), _), [], _, i) :- \+ ccl_lang(cpp), !.   % a compound literal's list at file scope, after a group (1.6.92)
dr_syn_brace_kind(s(tok(p, ']', _), closed(arr), _), _, _, i) :- !.
dr_syn_brace_kind(s(Prev, _, _), St, H, B) :- ccl_lang(cpp), dr_syn_cpp_list(Prev, St, H), !, ( dr_syn_sure_list(Prev, St, H) -> B = i ; B = u ).
dr_syn_brace_kind(_, _, _, b).
dr_syn_cpp_list(tok(p, P, _), [p(_)|_], _) :- memberchk(P, ['(', ',']), !.
dr_syn_cpp_list(tok(p, P, _), _, _) :- memberchk(P, ['>', '>>']), !.
dr_syn_cpp_list(tok(_, W, _), _, _) :- memberchk(W, [return, co_return, co_yield, throw]), !.
dr_syn_cpp_list(tok(id, W, _), _, H) :- \+ memberchk(W, [override, final]), \+ H = [tok(_, namespace, _)|_], \+ H = [tok(_, inline, _), tok(_, namespace, _)], !.
%% A C++ LIST'S BRACES THAT ARE SURELY A LIST'S (1.6.93): after `,' or a call's `(' in a parenthesis, after return, co_return, co_yield
%% or throw, and after a declaration's name that its type's one token stands before, `int x{', `S s{'; after a `>' or another name,
%% a lambda's or a function's body may stand, `-> T {', and they are u(H), a list with no stop in it, whose `,' before a brace
%% is a list's surely: no body's statement has `, {'
dr_syn_sure_list(tok(p, P, _), [p(_)|_], _) :- memberchk(P, ['(', ',']), !.
dr_syn_sure_list(tok(_, W, _), _, _) :- memberchk(W, [return, co_return, co_yield, throw]), !.
dr_syn_sure_list(Prev, _, [_, H2]) :- Prev = tok(id, _, _), H2 == Prev.
dr_syn_ns_head([tok(_, namespace, _)|_]) :- !.
dr_syn_ns_head([tok(_, inline, _), tok(_, namespace, _)]) :- !.
dr_syn_ns_head([tok(_, extern, _), tok(str, _, _)]).
%% ... a record's or an enumeration's head: from its key's word to its `{', which no `(', `)', `;', `=', `,', `{', `}' or
%% `>' comes between (a template's parameter, `template <class T>', is no record's)
dr_syn_rec(tok(kw, W, _), s(_, _, e), e) :- memberchk(W, [class, struct]), !.   % `enum class'
dr_syn_rec(tok(kw, W, _), _, r) :- memberchk(W, [struct, union, class]), !.
dr_syn_rec(tok(kw, enum, _), _, e) :- !.
%% ... A C++ TYPE'S NAME AFTER AN `=' OR A `(' (1.6.100): `ty0' after the word, `i' while a type's name follows -- names, `::', a
%% template's `<', `>' and `,', a basic type's words --, so that its brace is surely a list's, `= V<int>{', `x = T{', `f(T{'; any
%% other token ends it, a lambda's `]' and `->' and a parameter list's `)'. `V<int> v = V<int>{1 2};' and `x = T{1 2};' were
%% `syntax error: could not read this item', where clang++ says `expected '}''
dr_syn_rec(tok(p, P, _), _, ty0) :- memberchk(P, ['=', '(']), ccl_lang(cpp), !.
dr_syn_rec(tok(p, '->', _), _, rt) :- ccl_lang(cpp), !.   % ... and `rt' after a trailing result type's `->', whose brace is a body's, `-> T {'
dr_syn_rec(tok(id, _, _), s(_, _, R0), R) :- memberchk(R0, [ty0, i, rt]), !, ( R0 == rt -> R = rt ; R = i ).
dr_syn_rec(tok(p, P, _), s(_, _, R0), R0) :- memberchk(R0, [i, rt]), memberchk(P, ['::', '<', '>', '>>', ',', '*', '&', '&&']), !.
dr_syn_rec(tok(kw, W, _), s(_, _, R0), R0) :- memberchk(R0, [ty0, i, rt]), memberchk(W, [int, char, long, short, unsigned, signed, float, double, bool, const, void, auto]), !.
dr_syn_rec(_, s(_, _, R0), none) :- memberchk(R0, [ty0, i, rt]), !.
dr_syn_rec(tok(p, ',', _), s(_, _, r), r) :- !.   % a record's bases, `struct X : A, B {' (1.6.100): its body was no record's to the walk
dr_syn_rec(tok(p, P, _), _, none) :- memberchk(P, ['(', ')', ';', '=', ',', '{', '}', '>', '>>']), !.
dr_syn_rec(_, s(_, _, R), R).
%% ... AND A C++ DECLARATION'S LATER DECLARATOR (1.6.100): its `,' at a block's, the file's or a class's top, in a declaration that a
%% type begins and no record's head, is `ty0' as an `=' is, so that `int a = 1, b{1 2};' has its list's words, `expected '}''
dr_syn_rec_in(tok(p, ',', _), s(_, _, R0), St, H, ty0) :- ccl_lang(cpp), \+ memberchk(R0, [r, e]), dr_syn_decl_top(St), dr_syn_decl_head(H), !.
dr_syn_rec_in(tok(id, _, _), _, [b|_], [], i) :- ccl_lang(cpp), !.   % ... AND A BLOCK'S STATEMENT'S FIRST NAME (1.6.101): `T{1 2};', `V<int>{1 2};', a braced temporary
dr_syn_rec_in(T, P, _, _, R) :- dr_syn_rec(T, P, R).
dr_syn_decl_top([]) :- !.
dr_syn_decl_top([b|_]) :- !.
dr_syn_decl_top([r(_)|_]).
%% ... the statement's first two tokens: none after a `;', a `{' or a block's `}', nor after the `)' of a condition or a
%% for's head; a list's, a record's or an enumeration's `}' gives back its declaration's head
dr_syn_head(tok(p, '}', _), _, St, _, H1) :- !, ( member(B, St), dr_syn_brace(B) -> ( atom(B) -> H1 = [] ; arg(1, B, H1) ) ; H1 = [] ).
dr_syn_head(tok(p, P, _), _, _, _, []) :- memberchk(P, [';', '{']), !.
dr_syn_head(_, closed(K), _, _, []) :- memberchk(K, [cond, for, for2, for3]), !.
dr_syn_head(tok(p, ':', _), none, _, [H0|Hs], []) :- ( H0 = tok(kw, W, _), memberchk(W, [case, default]) ; H0 = tok(id, _, _), Hs == [] ), !.   % a label's statement has a head of its own (1.6.196)
dr_syn_head(T, _, _, H, H1) :- ( H = [_, _|_] -> H1 = H ; append(H, [T], H1) ).
%% ... a value's end -- a literal, a name, a `]', a `)' of a call or a group -- and a value's or a statement's beginning
dr_syn_end(tok(p, ')', _), K) :- !, ( K == closed(other) ; K == closed(grp) ).
dr_syn_end(tok(p, ']', _), _) :- !.
dr_syn_end(V, _) :- dr_syn_angle(V), !, ccl_lang(cpp).   % a template-id's `>' in C++, before a statement's word alone (dr_syn_next_statement/3)
dr_syn_end(T, _) :- dr_syn_value(T).
dr_syn_angle(tok(p, G, _)) :- memberchk(G, ['>', '>>']), !.
%% ... a postfix step's `++' or `--' after a name, a `)' or a `]' ends a value too (1.6.89: `while (x) x--' and `return' on the
%% next line)
dr_syn_postfix(tok(p, Op, _), s(tok(K, W, _), _, _)) :- memberchk(Op, ['++', '--']), ( K == id ; K == p, memberchk(W, [')', ']']) ), !.
%% ... the for that is open before the tokens R of the item declares in its first part
dr_syn_before(R, Rs) :- b_getval('$dr_syn_item', Ts), length(Ts, N), length(R, K), P is N - K, length(Pre, P), append(Pre, _, Ts), reverse(Pre, Rs).
dr_syn_no_choice([T|Rs], D) :- ( ( T = tok(p, X, _), memberchk(X, [';', '{', '}']) ; T = tok(kw, for, _) ) -> D =:= 0 ; T = tok(p, '?', _) -> D > 0, D1 is D - 1, dr_syn_no_choice(Rs, D1) ; T = tok(p, ':', _) -> D1 is D + 1, dr_syn_no_choice(Rs, D1) ; dr_syn_no_choice(Rs, D) ).
dr_syn_for_decl(R) :- dr_syn_before(R, Rs), append(_, [T, tok(p, '(', _), tok(kw, for, _)|_], Rs), !, ( T = tok(kw, W, _) -> dr_syn_type_word(W) ; T = tok(id, W, _), dr_syn_typedef(W) ).
dr_syn_no_begin(O) :- memberchk(O, ['<', '>', '<=', '>=', '==', '!=', '/', '%', '|', '^', '=', '+=', '-=', '*=', '/=', '%=', '&=', '|=', '^=', '<<=', '>>=', '<<', '>>', '||', '?', ':', ',', '.', '->']).
dr_syn_no_decl(tok(p, O, L), _, L, 'expected external declaration') :- memberchk(O, ['+', '-']), !.
dr_syn_no_decl(tok(kw, while, L), _, L, 'while loop outside of a function') :- !.
dr_syn_no_decl(tok(p, '*', _), [tok(K, C, L)|_], L, 'expected identifier or \'(\'') :- !, K \== id, \+ memberchk(C, ['*', '(', const, volatile, '[']).
dr_syn_no_decl(tok(K, C, L), _, L, 'expected identifier or \'(\'') :- ( memberchk(K, [int, uint, long, ulong, float, double, chr, str]) -> true ; K == kw -> ( memberchk(C, [sizeof, for]) -> true ; dr_syn_stmt_word(C), \+ memberchk(C, [static, extern, typedef, register]) )
    ; K == p, \+ memberchk(C, ['(', '*', ';', '}', '[']) ).
%% ... a token that begins no member of a record
dr_syn_no_member(kw, W) :- !, ( W == sizeof -> true ; dr_syn_stmt_word(W), \+ memberchk(W, [static, extern, typedef, register]) ).
dr_syn_no_member(p, O) :- !, ( dr_syn_no_begin(O) -> O \== ':', O \== ',' ; memberchk(O, [')', ']', '...', '::', '!', '~', '&', '+', '-', '&&', '++', '--']) ).
dr_syn_no_member(K, _) :- dr_syn_lit(K).
%% ... a statement's word, what wants an expression after it, and an `else' that an `if' waits for: the statements before it at its depth, the last first, a
%% block in braces one with its head
dr_syn_stmt_word(W) :- memberchk(W, [return, if, while, for, do, switch, break, continue, goto, else, case, default, static, extern, typedef, register]), !.
dr_syn_wants(tok(p, Op, _), P) :- ( dr_syn_binop(Op) -> true ; memberchk(Op, ['!', '~', '(', '[', ',', '&', '*', '?']) ), \+ ( Op == '(', P = tok(kw, for, _) ), !.
dr_syn_wants(tok(kw, W, _), _) :- memberchk(W, [return, sizeof, case]), !.
dr_syn_if_waits([T|Rs]) :- dr_syn_stmt_back(Rs, T, 0, [], St, Rs1), findall(1, ( member(tok(kw, if, _), St) ), Is), length(Is, N), dr_syn_if_waits(St, Rs1, N).
dr_syn_if_waits([tok(kw, else, _)|_], [T|Rs], N) :- !, dr_syn_stmt_back(Rs, T, 0, [], St, Rs1), findall(1, member(tok(kw, if, _), St), Is), length(Is, K), N1 is N + K - 1, dr_syn_if_waits(St, Rs1, N1).
dr_syn_if_waits(_, _, N) :- N > 0.
dr_syn_stmt_back(Rs, tok(p, '}', _), 0, A, St, R) :- !, dr_syn_over_block(Rs, 1, Rs1), dr_syn_stmt_back(Rs1, none, 0, A, St, R).
dr_syn_stmt_back([], _, _, A, A, []).
dr_syn_stmt_back([T|Rs], _, D, A, St, R) :-
    (   T = tok(p, X, _), memberchk(X, [')', ']']) -> D1 is D + 1, dr_syn_stmt_back(Rs, none, D1, A, St, R)
    ;   T = tok(p, X, _), memberchk(X, ['(', '[']) -> D1 is max(0, D - 1), dr_syn_stmt_back(Rs, none, D1, A, St, R)
    ;   D =:= 0, T = tok(p, X, _), memberchk(X, [';', '{', '}']) -> St = A, R = [T|Rs]
    ;   D =:= 0 -> dr_syn_stmt_back(Rs, none, D, [T|A], St, R)
    ;   dr_syn_stmt_back(Rs, none, D, A, St, R) ).
dr_syn_over_block([T|Rs], D, R) :- ( T = tok(p, '}', _) -> D1 is D + 1 ; T = tok(p, '{', _) -> D1 is D - 1 ; D1 = D ), ( D1 =:= 0 -> R = Rs ; dr_syn_over_block(Rs, D1, R) ).
dr_syn_begin(T) :- dr_syn_value(T), !.
dr_syn_begin(tok(kw, W, _)) :- memberchk(W, [sizeof, true, false, nullptr]), !.
dr_syn_next_statement(V, T, _) :- dr_syn_angle(V), !, V = tok(_, _, L1), T = tok(kw, W, L2), integer(L1), integer(L2), L2 > L1, memberchk(W, [return, if, while, for, do, switch, break, continue, goto]).   % `int x = pi<int>' and `return' on the next line; never a declaration's type before its name (1.6.87); a template's head has no test of its own (1.6.131): no statement's word follows its `>' on a later line
dr_syn_next_statement(tok(p, ')', L1), tok(_, W, L2), _) :- \+ ( integer(L1), integer(L2), L2 > L1, \+ memberchk(W, [const, volatile, override, final, noexcept, throw, requires, try, '__attribute__', '__attribute', '__asm__', '__asm', asm, '__declspec', alignas, '_Alignas', mutable]) ), !, fail.   % a call's `)' ends its statement before a later line's first word that no function's head takes after its parameters (1.6.87)
dr_syn_next_statement(tok(id, _, _), tok(id, W, _), H) :- dr_syn_decl_head(H), dr_syn_has_type(H), \+ ( last(H, tok(kw, Tg, _)), memberchk(Tg, [struct, union, enum]) ), \+ dr_syn_attr_name(W), !.   % two names side by side in a declaration, `int x y;' (1.6.91), C++'s `T a b;' and `S s t;' (1.6.93); a head of no type, `typedef T U;', is none
dr_syn_next_statement(tok(K1, _, _), tok(K2, _, _), _) :- memberchk(K1, [int, uint, long, ulong, float, double, chr, str]), memberchk(K2, [int, uint, long, ulong, float, double, chr]), !.   % two literals side by side (1.6.91); two strings are one, as C joins them
dr_syn_next_statement(V, T, _) :- V = tok(K, _, _), T = tok(id, _, _), memberchk(K, [int, uint, long, ulong, float, double, chr, str]), \+ dr_syn_udl(V, T), !.   % a literal and a name side by side, on one line too (1.6.88), but a user-defined literal (1.6.93)
dr_syn_next_statement(tok(id, W, _), tok(K, _, _), _) :- memberchk(K, [int, uint, long, ulong, float, double, chr, str]), \+ dr_syn_attr_name(W), !.   % a name and a literal side by side, `y -= x 2;' (1.6.93)
dr_syn_next_statement(tok(id, _, _), tok(id, W, _), [tok(id, _, _), tok(p, Op, _)]) :- dr_syn_binop(Op), \+ dr_syn_attr_name(W), !.   % a name after an assignment's or an operation's name: `a = b' and `b = a;' on a later line (1.6.89), `x = y y;' on one (1.6.93)
dr_syn_next_statement(tok(p, Op, _), T, _) :- memberchk(Op, ['++', '--']), dr_syn_value(T), \+ ( T = tok(id, W, _), dr_syn_attr_name(W) ), !.   % a postfix step before a value, `x++ x;' (1.6.93)
dr_syn_next_statement(_, tok(kw, W, _), _) :- memberchk(W, [return, if, while, for, do, switch, break, continue, goto, else, int, char, short, long, float, double, void, signed, unsigned, '_Bool', bool, struct, union, enum, const, volatile, static, extern, typedef, register]), !.
dr_syn_next_statement(tok(K, _, L1), tok(id, _, L2), _) :- K \== id, integer(L1), integer(L2), L2 > L1, !.
dr_syn_next_statement(_, tok(p, '}', _), _).
%% a statement's head that names a type (1.6.93): a type's word, a tag's, or a type's name of the file's
dr_syn_has_type(H) :- member(tok(K, W, _), H), ( K == kw -> ( dr_syn_type_word(W) ; memberchk(W, [struct, union, enum]) ) ; K == id, dr_syn_type_name(W) ), !.
dr_syn_type_name(W) :- nb_current('$dr_syn_types', Tys), memberchk(W, Tys), !.
dr_syn_end_words([tok(kw, W, _), T|H], Ps) :- memberchk(W, [else, do]), !, dr_syn_end_words([T|H], Ps).   % `else return 2 }' (1.6.196)
dr_syn_end_words([tok(kw, return, _)|_], ['expected '';'' after return statement']) :- !.
dr_syn_end_words(H, ['expected '';'' at end of declaration']) :- dr_syn_decl_head(H), !.
dr_syn_end_words(_, ['expected '';'' after expression']).
dr_syn_decl_head([tok(kw, W, _)|_]) :- memberchk(W, [int, char, short, long, float, double, void, signed, unsigned, '_Bool', bool, struct, union, enum, const, volatile, static, extern, typedef, register, auto]), !.
dr_syn_decl_head([tok(id, Ty, _)|_]) :- nb_current('$dr_syn_types', Tys), memberchk(Ty, Tys), !.   % a typedef's name of the file's, one token of the head (1.6.92, dr_syn_types_note/1); in C++ a class's or an alias's too (1.6.93)
dr_syn_decl_head([tok(id, _, _), tok(id, _, _)]).
dr_syn_type_word(W) :- memberchk(W, [int, char, short, long, float, double, void, signed, unsigned, '_Bool', bool, auto, wchar_t, char8_t, char16_t, char32_t]), !.
dr_syn_attr_name(W) :- ( memberchk(W, ['__attribute__', '__attribute', '__declspec', '__extension__']) -> true ; catch(ccl_attr_word(W), _, fail) ).   % a word that follows a declarator: an attribute's, `asm' where it is a keyword (ccl_asm_keyword/0)
dr_syn_binop(Op) :- memberchk(Op, ['=', '+=', '-=', '*=', '/=', '%=', '&=', '|=', '^=', '<<=', '>>=', '+', '-', '/', '%', '|', '^', '&&', '||', '==', '!=', '<=', '>=', '<<']), !.
dr_syn_binop(Op) :- \+ ccl_lang(cpp), memberchk(Op, ['<', '>', '>>']), !.
dr_syn_value(tok(K, V, _)) :- ( memberchk(K, [int, uint, long, ulong, float, double, chr, str]) -> true ; K == id, atom(V) ), !.
%% A FUNCTION'S DECLARATOR BEFORE A VALUE AT FILE SCOPE (1.6.92): the stopped item's specifiers -- a typedef's name of the file's among
%% them --, a declarator's prefix and name, and its parameters' group, then a value with only attributes between, `int f(void) 1;',
%% are clang's and clang++'s `expected function body after function declarator' at the value's line. A declarator after `,' or
%% `=', and one that a group holds, `int (*f(void))(int)', are the walk's as before
dr_syn_fn_body(File, Ts, L) :- dr_syn_file_types(File, Tys), dr_lex_strip(Ts, Ts1), dr_lex_decl_head(Ts1, Tys), dr_lex_specs(Ts1, Tys, no, _, D0),
    append(Pfx, [tok(id, _, _), tok(p, '(', L0)|R], D0), forall(member(T, Pfx), dr_lex_prefix_tok(T)), dr_syn_params_like(R, Tys), dr_lex_group([tok(p, '(', L0)|R], 0, After), !,
    After = [V|_], dr_syn_fn_value(V), V = tok(_, _, L), integer(L).
dr_syn_fn_value(tok(K, _, _)) :- memberchk(K, [int, uint, long, ulong, float, double, chr, str]), !.
dr_syn_fn_value(tok(id, W, _)) :- \+ dr_syn_attr_name(W).
%% the file's typedef names for the walk of a stopped read (1.6.92): its own, its directives' lines aside; a header's are not known
%% ... another file's token among those that the read reached, and the tokens with a number a stretch (1.6.199, dr_diag/3)
dr_two_files([tok(_, _, L)|Ts], N, I0) :- integer(L), I is L >> 26, ( I =\= I0 -> true ; L > N, N >> 26 =:= I -> fail ; dr_two_files(Ts, N, I0) ).
dr_in_order([], _, []).
dr_in_order([tok(K, V, C)|Ts], P0, [tok(K, V, C1)|Ts1]) :- ( ccl_line_plain(C, P, L) -> true ; nb_getval('$ccl_src_file', P), L = C ),
    ( P0 = p(P, I) -> P1 = P0 ; nb_getval('$ccl_lfiles', Fs), findall(J, member(lf(_, J, _, _), Fs), Js), max_list(Js, I1), I is I1 + 1, append(Fs, [lf(P, I, 0, 0)], Fs1), nb_setval('$ccl_lfiles', Fs1), P1 = p(P, I) ), C1 is I * 67108864 + L, dr_in_order(Ts, P1, Ts1).
dr_syn_types_note(File) :- dr_syn_file_types(File, Tys), nb_setval('$dr_syn_types', Tys).
%% A DECLARATOR BEFORE A VALUE AT FILE SCOPE, A QUALIFIER AFTER A C FUNCTION'S DECLARATOR, AND A CALL IN A C INITIALIZER (1.6.93):
%% the stopped item's specifiers, then its declarators in order -- a prefix of `*', `(' and qualifiers, a name, its groups and the
%% prefix's `)' -- each after the specifiers or a `,' at the outer level, an initializer after `=' passed to its `,'. A value after
%% a declarator is `expected function body after function declarator' at the value's line where the first declarator is a
%% function's, `int (*f(void))(int) 1;', and else `expected ';' after top level declarator' at the declarator's last token,
%% `int (*fp)(void) 1;', `int x = 1, f(void) 2;', `int x[2] 1;', C++'s `S s 1;'; in C a `const' or a `volatile' after a
%% function's declarator before `;' or `,', `int f(void) const;', is the second; and in C an initializer that is a call of a
%% function before a value or a `,', `int x = g() 1;', is `initializer element is not a compile-time constant' at the call's
%% line -- a builtin's, which clang folds, and a C++ one are the declarator's. A fault inside a group or in two values of an
%% initializer is the walk's
dr_syn_decl_fault(File, Ts, N, L, Ps) :- dr_syn_file_types(File, Tys), nb_setval('$dr_syn_types', Tys), dr_lex_strip(Ts, Ts1), dr_syn_scope_fault(Ts1, Tys, N, L, Ps),
    integer(L), dr_syn_at_stop(Ts1, L, N, Ps), !.
%% the stop's line (1.6.94): a fault at the reader's last line or before, or a literal for a parameter that is the token right after
%% the last that the reader read, `int f(T a,' and `2);' on the next line
dr_syn_at_stop(_, _, N, _) :- \+ integer(N), !.
dr_syn_at_stop(_, L, N, _) :- L =< N, !.
dr_syn_at_stop(Ts, L, N, ['expected parameter declarator']) :- append(_, [tok(_, _, Lp), tok(_, _, L)|_], Ts), integer(Lp), Lp =< N, !.
%% A NAMESPACE'S AND A LINKAGE BLOCK'S ITEMS (1.6.94): each is asked in order as a file's item is -- the walk of a stopped read over its
%% tokens first, then its declarators --, and one with no fault of either is passed to its `;' or its body's `}'
dr_syn_scope_fault(Ts, Tys, N, L, Ps) :- ccl_lang(cpp), dr_syn_ns_open(Ts, Ts1), !, dr_syn_ns_items(Ts1, Tys, N, L, Ps).
dr_syn_scope_fault(Ts1, Tys, _, L, Ps) :- dr_lex_decl_head(Ts1, Tys), dr_lex_specs(Ts1, Tys, no, _, D0), dr_syn_decls(D0, Tys, first, L, Ps).
dr_syn_ns_open([tok(_, namespace, _)|Ts], R) :- !, dr_syn_ns_name(Ts, [tok(p, '{', _)|R]).
dr_syn_ns_open([tok(_, inline, _), tok(_, namespace, _)|Ts], R) :- !, dr_syn_ns_name(Ts, [tok(p, '{', _)|R]).
dr_syn_ns_open([tok(_, extern, _), tok(str, _, _), tok(p, '{', _)|R], R).
dr_syn_ns_name([tok(id, _, _), tok(p, '::', _)|Ts], R) :- !, dr_syn_ns_name(Ts, R).
dr_syn_ns_name([tok(id, _, _)|R], R) :- !.
dr_syn_ns_name(R, R).
dr_syn_ns_items([tok(p, '}', _)|_], _, _, _, _) :- !, fail.
dr_syn_ns_items(Ts, Tys, N, L, Ps) :- dr_syn_item_end(Ts, 0, R), append(It, R, Ts), !,
    ( dr_syn_stop(It, N, L, Ps) -> true ; dr_syn_scope_fault(It, Tys, N, L, Ps) -> true ; dr_syn_ns_items(R, Tys, N, L, Ps) ).
dr_syn_item_end([tok(p, ';', _)|R], 0, R) :- !.
dr_syn_item_end([tok(p, '}', _)|R0], 1, R) :- !, ( R0 = [tok(p, ';', _)|R] -> true ; R = R0 ).
dr_syn_item_end([T|Ts], D0, R) :- dr_syn_depth(T, D0, D), D >= 0, dr_syn_item_end(Ts, D, R).
dr_syn_decls(D, Tys, _, L, ['expected parameter declarator']) :- dr_syn_param_fault(D, Tys, L), !.   % a literal for a parameter (1.6.94)
dr_syn_decls(D, Tys, Nth, L, Ps) :- dr_syn_declarator(D, 0, Tys, Fn, R), append(B, R, D), last(B, Lt), dr_syn_decl_next(R, Tys, Nth, Fn, Lt, L, Ps).
dr_syn_declarator([T|Ts], O, Tys, Fn, R) :- dr_lex_prefix_tok(T), !, ( T = tok(p, '(', _) -> O1 is O + 1 ; O1 = O ), dr_syn_declarator(Ts, O1, Tys, Fn, R).
dr_syn_declarator([tok(id, _, _)|Ts], O, Tys, Fn, R) :- ( Ts = [tok(p, '(', _)|Ps] -> ( dr_syn_params_like(Ps, Tys) -> Fn = yes ; ccl_lang(cpp), Fn = no ) ; Fn = no ), dr_syn_post(Ts, O, R).
%% A LITERAL FOR A PARAMETER (1.6.94): a declarator's group whose first parameter is a literal, in C, `int f(1) 2;' -- C++ reads an
%% object's initializer there --, or whose later one is after a first that a specifier's word or a type's name begins, `int f(int
%% a, 1);', is `expected parameter declarator' at the literal's line
dr_syn_param_fault(D, Tys, L) :- append(Pfx, [tok(id, _, _), tok(p, '(', L0)|R], D), forall(member(T, Pfx), dr_lex_prefix_tok(T)), !,
    dr_lex_group([tok(p, '(', L0)|R], 0, After), append(G, After, [tok(p, '(', L0)|R]), append([_|In], [_], G), dr_syn_params_split(In, 0, [], Pas),
    Pas = [P1|_], ( P1 = [F|_], dr_syn_lit_first(F), \+ ccl_lang(cpp) -> true ; dr_syn_params_like(P1, Tys), member([F|_], Pas), dr_syn_lit_first(F) ), F = tok(_, _, L).
dr_syn_params_split([], _, Cur, [P]) :- reverse(Cur, P).
dr_syn_params_split([tok(p, ',', _)|Ts], 0, Cur, [P|Ps]) :- !, reverse(Cur, P), dr_syn_params_split(Ts, 0, [], Ps).
dr_syn_params_split([T|Ts], D0, Cur, Ps) :- dr_syn_depth(T, D0, D), dr_syn_params_split(Ts, D, [T|Cur], Ps).
dr_syn_lit_first(tok(K, _, _)) :- dr_syn_lit(K).
dr_syn_params_like([tok(p, P, _)|_], _) :- memberchk(P, [')', '...']), !.
dr_syn_params_like([tok(kw, W, _)|_], _) :- dr_lex_spec_word(W), !.
dr_syn_params_like([tok(id, W, _)|_], Tys) :- ( memberchk(W, Tys) -> true ; \+ ccl_lang(cpp) ), !.   % C's K&R list of names
dr_syn_post([tok(p, ')', _)|Ts], O, R) :- O > 0, !, O1 is O - 1, dr_syn_post(Ts, O1, R).
dr_syn_post([tok(p, C, L)|Ts], O, R) :- memberchk(C, ['(', '[']), !, dr_lex_group([tok(p, C, L)|Ts], 0, Ts1), dr_syn_post(Ts1, O, R).
dr_syn_post(R, 0, R).
dr_syn_decl_next([tok(p, ',', _)|D], Tys, _, _, _, L, Ps) :- !, dr_syn_decls(D, Tys, later, L, Ps).
dr_syn_decl_next([tok(p, '=', _)|I], Tys, _, _, _, L, Ps) :- !, dr_syn_init(I, Tys, L, Ps).
dr_syn_decl_next([tok(kw, Q, _), tok(p, E, _)|_], _, _, yes, tok(_, _, L), L, ['expected '';'' after top level declarator']) :- \+ ccl_lang(cpp), memberchk(Q, [const, volatile, restrict]), memberchk(E, [';', ',']), !.
dr_syn_decl_next([tok(_, A, _), tok(p, '(', L0)|Ts], Tys, Nth, Fn, _, L, Ps) :- memberchk(A, [asm, '__asm__', '__asm']), !, dr_lex_group([tok(p, '(', L0)|Ts], 0, R),
    append(G, R, [tok(p, '(', L0)|Ts]), last(G, Lt), dr_syn_decl_next(R, Tys, Nth, Fn, Lt, L, Ps).   % an asm label, `int x __asm__("y") 1;'
dr_syn_decl_next([V|_], _, Nth, Fn, Lt, L, [W]) :- dr_syn_fn_value(V), \+ dr_syn_decl_word(V), !,
    ( Nth == first, Fn == yes -> V = tok(_, _, L), W = 'expected function body after function declarator' ; Lt = tok(_, _, L), W = 'expected '';'' after top level declarator' ).
dr_syn_init([tok(id, F, Lf), tok(p, '(', L0)|R], Tys, L, Ps) :- \+ memberchk(F, Tys), dr_lex_group([tok(p, '(', L0)|R], 0, After), After = [Nx|_],
    dr_syn_init_call(F, Lf, Nx, [tok(p, '(', L0)|R], After, L, Ps), !.
dr_syn_init(I, Tys, L, Ps) :- dr_syn_init_skip(I, 0, none, D), dr_syn_decls(D, Tys, later, L, Ps).
dr_syn_init_call(F, Lf, Nx, _, _, Lf, ['initializer element is not a compile-time constant']) :- \+ ccl_lang(cpp), \+ sub_atom(F, 0, _, _, '__builtin_'),
    ( Nx = tok(p, ',', _) ; dr_syn_fn_value(Nx), \+ dr_syn_decl_word(Nx) ), !.
dr_syn_init_call(_, _, Nx, G0, After, L, ['expected '';'' after top level declarator']) :- dr_syn_fn_value(Nx), \+ dr_syn_decl_word(Nx), append(G, After, G0), last(G, tok(_, _, L)).
dr_syn_init_skip([tok(p, ',', _)|D], 0, _, D) :- !.
dr_syn_init_skip([tok(p, ';', _)|_], 0, _, _) :- !, fail.
dr_syn_init_skip([T|_], 0, Pv, _) :- dr_syn_value(Pv), dr_syn_value(T), !, fail.
dr_syn_init_skip([T|Ts], D0, _, D) :- dr_syn_depth(T, D0, D1), D1 >= 0, dr_syn_init_skip(Ts, D1, T, D).
dr_syn_depth(tok(p, O, _), D0, D) :- memberchk(O, ['(', '[', '{']), !, D is D0 + 1.
dr_syn_depth(tok(p, C, _), D0, D) :- memberchk(C, [')', ']', '}']), !, D is D0 - 1.
dr_syn_depth(_, D, D).
%% A C ENUMERATOR THAT IS NO CONSTANT (1.6.94; C17 6.7.2.2/2): the reader refuses the item (ccl_declare_enumerators/4); the stopped
%% item's first enumeration is read again here, each value read and folded as the reader folds it, the enumerators before it put in;
%% the first that does not fold is `expression is not an integer constant expression' at the line of its first name that is no
%% enumerator, `E = (int)g', `B = A +' with `g' on the next line. A value that names a builtin is the walk's
dr_syn_enum_fault(Ts, N, L) :- append(Pre, [tok(kw, enum, _)|R0], Ts), \+ ( member(tok(p, P, _), Pre), memberchk(P, [';', '{', '}']) ), !,
    dr_syn_enum_body(R0, B), dr_syn_enumerators(B, 0, [], L), integer(L), ( integer(N) -> L =< N ; true ).
dr_syn_enum_body([tok(p, '{', _)|B], B) :- !.
dr_syn_enum_body([tok(id, _, _), tok(p, '{', _)|B], B).
dr_syn_enumerators([tok(id, E, _), tok(p, '=', _)|R], Nx0, So, L) :- !, dr_syn_enum_value(R, 0, [], V, Rest), V \== [],
    catch(phrase(ccl_cond_expr(X), V), _, fail), !,
    (   catch(once(ccl_const_eval_in(X, So, Val)), _, fail) -> ccl_w_add(Val, 1, Nx), Rest = [tok(p, ',', _)|R2], dr_syn_enumerators(R2, Nx, [E-Val|So], L)
    ;   dr_syn_value_undeclared(X, So) -> ccl_w_add(Nx0, 1, Nx), Rest = [tok(p, ',', _)|R2], dr_syn_enumerators(R2, Nx, [E-Nx0|So], L)   % an undeclared name's word is the read's, and the value none (1.6.196, ccl_undecl_value/2)
    ;   dr_syn_layout_only(V, So) -> Rest = [tok(p, ',', _)|R2], dr_syn_enumerators(R2, 1, [E-0|So], L)   % an offsetof's value, which the walk has no layout to fold (1.6.99)
    ;   X = call(id(B), _), dr_syn_bit_fault(X, W), member(tok(id, B, L), V) -> nb_setval('$dr_enum_fault', W)   % a bit builtin's operand that its parameter does not take (1.6.103)
    ;   dr_syn_nonconst_line(V, So, L), nb_setval('$dr_enum_more', more(Rest, [E-0|So])), nb_setval('$dr_enum_zv', V-So) ).
dr_syn_enumerators([tok(id, E, _), tok(p, ',', _)|R], Nx0, So, L) :- !, ccl_w_add(Nx0, 1, Nx), dr_syn_enumerators(R, Nx, [E-Nx0|So], L).
dr_syn_value_undeclared(X, So) :- ccl_lang(c), ccl_rc_on, ccl_named_in(Y, X), Y = id(N), atom(N), \+ sub_atom(N, 0, _, _, '__'), \+ memberchk(N-_, So), \+ dr_file_enumerator(N), \+ ccl_use_known(N), !.
dr_syn_enum_value([tok(p, P, _)|R], 0, Cur, V, [tok(p, P, _)|R]) :- memberchk(P, [',', '}']), !, reverse(Cur, V).
dr_syn_enum_value([T|Ts], D0, Cur, V, R) :- dr_syn_depth(T, D0, D), D >= 0, dr_syn_enum_value(Ts, D, [T|Cur], V, R).
dr_syn_nonconst_line(V, So, L) :- append(Pre, [tok(id, W, L0)|_], V), \+ memberchk(W-_, So), \+ dr_file_enumerator(W), \+ sub_atom(W, 0, _, _, '__builtin'), !,
    ( dr_syn_choose_around(Pre, Lc) -> L = Lc ; L = L0 ).   % a name inside a __builtin_choose_expr, said at the builtin's line, as clang says it (1.6.100)
dr_syn_nonconst_line([tok(_, _, L)|_], _, L).
%% ... AND EACH LATER ENUMERATOR THAT IS NO CONSTANT, AND A DIVISION BY ZERO'S NOTE (1.6.187; clang's Sema goes on after the error, the
%% enumerator's value taken as 0, and its constant evaluator's note): the rest of the stopped enumeration and each later enumeration of
%% the file's scope in the tokens where the read stopped, each value folded with the enumerators before it, `expression is not an
%% integer constant expression' at each that does not fold -- the first alone was said, and `enum { A = f(), B = g() };' had one error
%% of clang's two --, and under each the note `division by zero' at a `/' or `%' whose right operand folds to 0
dr_syn_enum_zero(F) :- ( nb_current('$dr_enum_zv', V-So), is_list(V) -> dr_syn_div_note(F, V, So) ; true ), nb_setval('$dr_enum_zv', none).
dr_syn_div_note(F, V, So) :- append(_, [tok(p, Op, L), Nx|R], V), memberchk(Op, ['/', '%']), dr_syn_zero_operand(Nx, R, So), !, dr_note_line(F, L, ['division by zero']).
dr_syn_div_note(_, _, _).
%% ... AND THE COMMA OF A VALUE THAT DOES NOT FOLD (1.6.188): `A = (1, 2) + f()' says `left operand of comma operator has no effect'
%% before its error, as clang's -- the read notes a comma where it folds the value alone (ccl_comma_walk/2 over the value's tokens)
dr_syn_value_comma(F, V) :- memberchk(tok(p, ',', LC), V), \+ ( nb_current('$dr_commas_said', Said), is_list(Said), memberchk(LC, Said) ), catch(phrase(ccl_cond_expr(X), V), _, fail), catch(ccl_comma_walk(X, pure), _, fail), !,
    dr_say_folds(F, [c(F, LC, none, file)]).   % ... once: a line whose comma the read's notes said says none again ('$dr_commas_said', dr_syn_folds_before/2)
dr_syn_value_comma(_, _).
dr_syn_zero_operand(tok(int, Z, _), _, _) :- Z == 0, !.
dr_syn_zero_operand(tok(p, '(', _), R, So) :- dr_syn_enum_group(R, 1, [], G), G \== [], catch(phrase(ccl_cond_expr(X), G), _, fail), catch(once(ccl_const_eval_in(X, So, 0)), _, fail).
dr_syn_enum_group([tok(p, ')', _)|_], 1, Cur, G) :- !, reverse(Cur, G).
dr_syn_enum_group([T|Ts], D0, Cur, G) :- dr_syn_depth(T, D0, D), D >= 1, dr_syn_enum_group(Ts, D, [T|Cur], G).
%% ... a floating value's by its type (1.6.196): `enum { A = 1.5 };' in C
dr_syn_enum_words(V, ['integer constant expression must have integer type, not \'', A, '\'']) :- ccl_lang(c), ( nb_current('$ccl_gnu_folds', G0) -> true ; G0 = [] ),
    ( catch(( phrase(ccl_cond_expr(X), V), ccl_type_of(X, T), ccl_is_float(T), ir_type_text(T, A0) ), _, fail) -> true ; A0 = none ), nb_setval('$ccl_gnu_folds', G0), A0 \== none, !, A = A0.   % the read's notes of it are the first read's
dr_syn_enum_words(_, ['expression is not an integer constant expression']).
dr_syn_enum_more([tok(p, ',', _)|R], Nx, So, F) :- !, dr_syn_enum_next(R, Nx, So, F).
dr_syn_enum_more([tok(p, '}', _)|R], _, So, F) :- !, dr_syn_enum_later(R, So, F).
dr_syn_enum_more(_, _, _, _).
dr_syn_enum_next([tok(id, E, _), tok(p, '=', _)|R], Nx0, So, F) :- !, dr_syn_enum_value(R, 0, [], V, Rest),
    (   V \== [], catch(phrase(ccl_cond_expr(X), V), _, fail), catch(once(ccl_const_eval_in(X, So, Val0)), _, fail) -> Val = Val0
    ;   V \== [], catch(phrase(ccl_cond_expr(X1), V), _, fail), dr_syn_value_undeclared(X1, So) -> Val = Nx0
    ;   dr_syn_layout_only(V, So) -> Val = 0
    ;   V \== [], dr_syn_nonconst_line(V, So, L) -> dr_syn_folds_before(F, L), dr_syn_value_comma(F, V), dr_syn_enum_words(V, Ws), dr_error(F, L, Ws), dr_syn_div_note(F, V, So), Val = 0
    ;   Val = 0 ),
    ccl_w_add(Val, 1, Nx), dr_syn_enum_more(Rest, Nx, [E-Val|So], F).
dr_syn_enum_next([tok(id, E, _)|R], Nx0, So, F) :- !, ccl_w_add(Nx0, 1, Nx), dr_syn_enum_more(R, Nx, [E-Nx0|So], F).
dr_syn_enum_next([tok(p, '}', _)|R], _, So, F) :- !, dr_syn_enum_later(R, So, F).
dr_syn_enum_next(_, _, _, _).
dr_syn_enum_later(Ts, So, F) :- dr_syn_enum_find(Ts, 0, B), !, dr_syn_enum_next(B, 0, So, F).
dr_syn_enum_later(_, _, _).
%% ... the notes that the walk's read of a value made, its comma's among them, before the value's error, as clang says them
dr_syn_folds_before(F, L) :- nb_current('$ccl_gnu_folds', Gs0), Gs0 = [_|_], !, reverse(Gs0, Gs1), catch(ccl_comma_once(Gs1, [], Gs), _, Gs = Gs1),
    partition(dr_syn_fold_at(F, L), Gs, Sel, Rest), reverse(Rest, Rest1), nb_setval('$ccl_gnu_folds', Rest1),
    findall(LC, member(c(_, LC, _, _), Sel), LCs), ( nb_current('$dr_commas_said', Said0), is_list(Said0) -> true ; Said0 = [] ), append(LCs, Said0, Said), nb_setval('$dr_commas_said', Said),
    ( Sel == [] -> true ; nb_setval('$ir_warnings', []), catch(ir_item('$gnu_folds'(Sel)), _, true), nb_getval('$ir_warnings', Ws0), nb_setval('$ir_warnings', []), reverse(Ws0, Ws1), dr_fold_place(Ws1, F, Ws2), dr_ir_warnings_(Ws2, F, none) ).
dr_syn_folds_before(_, _).
%% ... AND `_Alignof(N *)' OF A NAME THAT NOTHING DECLARES SAYS ITS GNU WORD AFTER THE TWO ERRORS (1.6.187; clang reads `N * )' as an
%% expression, refuses it, and says that the operator applies to an expression): `'_Alignof' applied to an expression is a GNU
%% extension [-Wgnu-alignof-expression]', C23's `alignof' by its own name, GNU's `__alignof__' none -- the spelling read in the
%% line's text, its blanks dropped; it said none
dr_alignof_star(F, L, N) :- dr_alignof_after(F, L, N, '*').
%% ... AND `_Alignof(N)' OF SUCH A NAME IN A FUNCTION SAYS IT AFTER THE ERROR (1.6.188; the lowering holds the word back where the
%% operand names what nothing declares, ir_uneval_stmt/1): it was said before the error
dr_alignof_after(F, L, N, Tail) :- dr_file_lines(F, Ss), nth1(L, Ss, S0), atom_string(A0, S0),
    ( dr_alignof_spelled(A0, '_Alignof', N, Tail) -> Sp = '_Alignof' ; ccl_c_at_least(23), dr_alignof_spelled(A0, alignof, N, Tail) -> Sp = alignof ), !,
    dr_say_folds(F, [l(F, L, alignof_gnu(Sp), none, file)]).
dr_alignof_after(_, _, _, _).
%% the operator's word in the line's own text, no name's part -- `return alignof(N)' too --, then `(N' and the tail, blanks aside
dr_alignof_spelled(A0, W, N, Tail) :- sub_atom(A0, B, Len, After, W), ( B =:= 0 -> true ; B1 is B - 1, sub_atom(A0, B1, 1, _, Ch), \+ char_type(Ch, csym) ),
    Start is B + Len, sub_atom(A0, Start, After, 0, Rest), atom_codes(Rest, Cs0), exclude([C]>>memberchk(C, [0' , 9]), Cs0, Cs), atom_codes(R, Cs),
    atomic_list_concat(['(', N, Tail], P), sub_atom(R, 0, _, _, P), !.
dr_say_folds(F, Sel) :- nb_setval('$ir_warnings', []), catch(ir_item('$gnu_folds'(Sel)), _, true), nb_getval('$ir_warnings', Ws0), nb_setval('$ir_warnings', []), reverse(Ws0, Ws1), dr_fold_place(Ws1, F, Ws2), dr_ir_warnings_(Ws2, F, none).
dr_syn_fold_at(F, L, X) :- compound(X), arg(1, X, F1), ( F1 == none ; F1 == F ), arg(2, X, LX), integer(LX), LX =< L.   % the walk's own read names no file
dr_syn_enum_find([tok(kw, enum, _)|R], 0, B) :- dr_syn_enum_body(R, B), !.
dr_syn_enum_find([T|Ts], D0, B) :- dr_syn_depth(T, D0, D), D >= 0, dr_syn_enum_find(Ts, D, B).
%% A BIT BUILTIN'S OPERAND IN AN ENUMERATOR'S VALUE (1.6.103): the lowering's rules of the operand asked -- a `g' form's of an unsigned
%% integer type, `1st argument must be a scalar unsigned integer type (was 'int')', and a fixed form's of its parameter's,
%% `incompatible pointer to integer conversion passing 'int *' to parameter of type 'unsigned int'' -- where the value was `expression
%% is not an integer constant expression', as clang names the operand
dr_syn_bit_fault(call(id(B), [A|Rest]), W) :- atom(B), ccl_bit_builtin(B, _), ( catch(ccl_type_of(A, T0), _, fail), T0 \== unknown -> true ; A = id(GN), dr_syn_global_type(GN, T0) ), ccl_unref(T0, T),
    ( sub_atom(B, _, 1, 0, g) -> G = ir_bitg_operands(A, T, Rest) ; dr_bit_param(B, PT), G = ir_builtin_param(A, T, PT) ),
    forall(member(K, ['$ir_fn', '$ir_line']), ( nb_current(K, _) -> true ; nb_setval(K, 0) )),   % the place that the lowering's refusal names, which no lowering set
    catch(G, error(not_lowered(W0), _), true), nonvar(W0), !, W = W0.
dr_bit_param(B, base([], [unsigned, long, long])) :- sub_atom(B, _, 2, 0, ll), !.
dr_bit_param(B, base([], [unsigned, long])) :- sub_atom(B, _, 1, 0, l), !.
dr_bit_param(_, base([], [unsigned, int])).
%% ... A GLOBAL'S NAME AS THE OPERAND (1.6.104): the stopped read kept no scope, and `__builtin_popcount(p)' over `int *p;' was
%% `expression is not an integer constant expression'; the global's type is its declaration's, the file's statement at file scope
%% that declares the name, read again alone (its types the reader's own, a typedef of a header's left out), as clang names it,
%% `incompatible pointer to integer conversion passing 'int *' to parameter of type 'unsigned int''
dr_syn_global_type(G, T) :- atom(G), nb_current('$dr_syn_fault_file', F), atom(F),
    catch(( dr_raw_tokens(F, Ts0) ), _, fail), exclude(dr_lex_directive, Ts0, Ts),
    dr_top_stmt(Ts, 0, [], St), memberchk(tok(id, G, _), St), \+ memberchk(tok(p, '{', _), St), append(St, [tok(p, ';', 0)], Item),
    catch(phrase(ccl_external([], _, D), Item), _, fail), D = declaration(_, Sto, _, Vs), Sto \== typedef, member(var(G, T, _), Vs), !.
dr_top_stmt([], _, Cur, St) :- Cur \== [], reverse(Cur, St).
dr_top_stmt([tok(p, P, _)|Ts], 0, Cur, St) :- memberchk(P, [';', '}']), !, ( Cur \== [], reverse(Cur, St) ; dr_top_stmt(Ts, 0, [], St) ).
dr_top_stmt([T|Ts], D0, Cur, St) :- dr_syn_depth(T, D0, D), dr_top_next(T, D0, D, Ts, Cur, St).
dr_top_next(T, D0, D, Ts, _, St) :- ( D0 > 0 ; D > 0 ; T = tok(p, '}', _) ), !, ( D < 0 -> D1 = 0 ; D1 = D ), dr_top_stmt(Ts, D1, [], St).   % a brace's tokens, a body's or a record's, begin no statement of the walk's
dr_top_next(T, _, D, Ts, Cur, St) :- dr_top_stmt(Ts, D, [T|Cur], St).
%% ... the builtin whose group the tokens before the name leave open
dr_syn_choose_around(Pre, Lc) :- append(_, [tok(id, '__builtin_choose_expr', Lc), tok(p, '(', _)|After], Pre), dr_syn_open_after(After, 1), !.
dr_syn_open_after([], _).
dr_syn_open_after([T|Ts], D0) :- dr_syn_depth(T, D0, D), D > 0, dr_syn_open_after(Ts, D).
%% ... AND AN EARLIER ENUMERATION'S NAME IS NONE OF THEM (1.6.99): the reader's table is empty where the walk runs -- the test of it was
%% dead, and `A = Q + g' over an earlier `enum F { Q = 1 };' was said at Q's line, where clang names g's --, so the file's tokens are
%% read again and every enumeration's names taken (dr_enum_names/2), noted before the walk ('$dr_enum_names')
dr_file_enumerator(W) :- nb_current('$dr_enum_names', Ns), memberchk(W, Ns).
%% ... A VALUE THAT NAMES A BUILTIN IS WALKED TOO (1.6.99; its test, AP28's, made the walk give up, `syntax error: could not read this
%% item'): the builtin's own name is no name that the value reads, `B = __builtin_popcount(g)' names g's line, and a value whose
%% names stand only in an offsetof, which the walk has no layout to fold, is taken as a constant. The walk reads the preprocessed
%% tokens, where <stddef.h>'s offsetof is `__builtin_offsetof' already
dr_syn_layout_only(V, So) :- memberchk(tok(id, '__builtin_offsetof', _), V), !, dr_syn_outside_offsetof(V, Out),
    \+ ( member(tok(id, W, _), Out), \+ memberchk(W-_, So), \+ dr_file_enumerator(W), \+ sub_atom(W, 0, _, _, '__builtin') ).
dr_syn_outside_offsetof([], []).
dr_syn_outside_offsetof([tok(id, '__builtin_offsetof', _), tok(p, '(', _)|Ts], Out) :- !, dr_syn_skip_group(Ts, 1, Rest), dr_syn_outside_offsetof(Rest, Out).
dr_syn_outside_offsetof([T|Ts], [T|Out]) :- dr_syn_outside_offsetof(Ts, Out).
dr_syn_skip_group(Ts, 0, Ts) :- !.
dr_syn_skip_group([T|Ts], D0, R) :- dr_syn_depth(T, D0, D), dr_syn_skip_group(Ts, D, R).
dr_enum_names_note(File) :- ( catch(dr_enum_names(File, Ns), _, fail) -> true ; Ns = [] ), nb_setval('$dr_enum_names', Ns).
dr_enum_names(F, Ns) :- dr_raw_tokens(F, Ts), findall(N, dr_enum_name_in(Ts, N), Ns).
dr_enum_name_in(Ts, N) :- append(_, [tok(kw, enum, _)|R0], Ts), dr_enum_open(R0, B), dr_enum_body_names(B, 0, first, N).
dr_enum_open([tok(p, '{', _)|B], B) :- !.
dr_enum_open([tok(id, _, _), tok(p, '{', _)|B], B).
dr_enum_body_names([tok(id, N, _)|_], 0, first, N).
dr_enum_body_names([T|Ts], D, _, N) :- ( T = tok(p, '}', _), D =:= 0 -> fail ; T = tok(p, ',', _), D =:= 0 -> dr_enum_body_names(Ts, 0, first, N) ; dr_syn_depth(T, D, D1), dr_enum_body_names(Ts, D1, no, N) ).
%% a C++ enumerator's value that does not fold, read again from the file: the line of the value's first token, as clang++ names it,
%% where C names the first name that is no enumerator (1.6.94)
dr_enum_value_line(F, M, L, L2) :- dr_raw_tokens(F, Ts0), append(_, [tok(id, M, Lm)|R0], Ts0), integer(Lm), Lm >= L, dr_enum_eq(R0, R), !,
    R = [tok(_, _, L2)|_], integer(L2).
%% ... the name and its `=', a macro's `)' between them, `NM(B) = seed()' (1.6.99)
dr_enum_eq([tok(p, '=', _)|R], R) :- !.
dr_enum_eq([tok(p, ')', _)|R0], R) :- dr_enum_eq(R0, R).
%% a word after a declarator that is no value: an asm label's, C++'s virt-specifiers and a function's tail
dr_syn_decl_word(tok(id, W, _)) :- memberchk(W, [asm, '__asm__', '__asm', override, final, noexcept, throw, requires, try]).
dr_syn_file_types(File, Tys) :- ( catch(( dr_raw_tokens(File, Ts0), exclude(dr_lex_directive, Ts0, Ts), dr_lex_types(Ts, Tys2) ), _, fail) -> true ; Tys2 = [] ),
    dr_syn_item_types(Tys1), append(Tys1, Tys2, Tys).
%% ... AND A NAME OF THE STOPPED ITEM THAT THE READ KNOWS A TYPE'S (1.6.196; C17 6.7.8/3): the walks knew the typedefs that the item's own
%% file writes, so `static size_t f(void) { return 0 }' and, in the program's own header, a typedef of its includer's were `expected ';'
%% after top level declarator' for clang's `expected ';' after return statement'. The read's table answers, as it stood at the stop
dr_syn_item_types(Tys) :- ( nb_current('$ccl_stuck', Ts), is_list(Ts) -> findall(W, ( member(tok(id, W, _), Ts), dr_syn_typedef(W) ), Ws), sort(Ws, Tys) ; Tys = [] ).
%% A LEXICAL STOP IN CLANG'S WORDS (1.6.91): a character that begins no token, `@', a backquote, a `\' out of a literal, or a literal
%% left open, is a token that fits no place to clang, which says what the place wanted -- it was `lexical error'. The
%% item's tokens before the stop (dr_stray_stop/5, 1.6.204; the file's own till then, whose walk 1.6.214 takes out) are walked with
%% a stack of what they opened -- a block's, a record's, an enumeration's or a braced list's brace, a parenthesis, a subscript -- and
%% the current statement's tokens, its attributes left out. A name's kind is the file's: a typedef's name (in C++ a tag too) is a
%% type, a name that follows a type is an object's, and a statement that a name of no known kind begins is said as before. In C++ a
%% form of C++'s alone before the stop is said as before, and four places have clang++'s own words (dr_lex_lang_words/4)
dr_lex_alone :- nb_current('$dr_lex_alone', yes).
%% C++'S FORMS AS THE WALK KNOWS THEM (1.6.196): a template's head, a finished attribute, a scope before a name, an access word and a finished base
%% clause are left out, `class' is `struct', a name's template arguments with it, a namespace's and a linkage's brace opens file scope, `{ns', and a
%% lambda's is an operand's, `{lam', whose end is a value; an open base clause keeps its `:'. One such form anywhere before the stop was `lexical error'
dr_lex_cpp_plain([], _, []).
dr_lex_cpp_plain([tok(K, template, _), tok(p, '<', L)|Ts], Pv, Us) :- memberchk(K, [kw, id]), dr_lex_angle([tok(p, '<', L)|Ts], 0, R), !, dr_lex_cpp_plain(R, Pv, Us).
dr_lex_cpp_plain([tok(p, '[', _), tok(p, '[', L)|Ts], Pv, Us) :- dr_lex_group([tok(p, '[', L)|Ts], 0, [tok(p, ']', _)|R]), !, dr_lex_cpp_plain(R, Pv, Us).
dr_lex_cpp_plain([tok(K, namespace, _)|Ts], _, Us) :- memberchk(K, [kw, id]), dr_lex_ns_brace(Ts, L, R), !, Us = [tok(p, '{ns', L)|Us1], dr_lex_cpp_plain(R, none, Us1).
dr_lex_cpp_plain([tok(kw, extern, _), tok(str, _, _), tok(p, '{', L)|Ts], _, [tok(p, '{ns', L)|Us]) :- !, dr_lex_cpp_plain(Ts, none, Us).
dr_lex_cpp_plain([tok(kw, extern, L), tok(str, _, _)|Ts], _, Us) :- !, dr_lex_cpp_plain([tok(kw, extern, L)|Ts], none, Us).
dr_lex_cpp_plain([tok(_, W, _), tok(p, ':', _)|Ts], _, Us) :- memberchk(W, [public, private, protected]), !, dr_lex_cpp_plain(Ts, none, Us).
dr_lex_cpp_plain([tok(K, W, L), tok(id, N, L1)|Ts], _, [tok(kw, struct, L), tok(id, N, L1)|Us]) :- memberchk(W, [class, struct]), memberchk(K, [kw, id]), !,
    ( Ts = [tok(id, final, _)|Ts1] -> true ; Ts1 = Ts ), ( Ts1 = [tok(p, ':', _)|R0], dr_lex_to_brace(R0, R) -> true ; R = Ts1 ), dr_lex_cpp_plain(R, tok(id, N, L1), Us).
dr_lex_cpp_plain([tok(id, _, _), tok(p, '::', _)|Ts], Pv, Us) :- !, dr_lex_cpp_plain(Ts, Pv, Us).
dr_lex_cpp_plain([tok(p, '::', _)|Ts], Pv, Us) :- !, dr_lex_cpp_plain(Ts, Pv, Us).
dr_lex_cpp_plain([tok(id, N, L), tok(p, '<', L1)|Ts], _, [tok(id, N, L)|Us]) :- dr_lex_type_args([tok(p, '<', L1)|Ts], R), R = [tok(K, P, _)|_], ( K == id ; K == p, memberchk(P, ['*', '&', '&&', '::', '(', '{', '>', ',', ')']) ), !, dr_lex_cpp_plain(R, tok(id, N, L), Us).
dr_lex_cpp_plain([tok(p, '[', L)|Ts], Pv, Us) :- \+ dr_lex_value_before(Pv), dr_lex_group([tok(p, '[', L)|Ts], 0, R0), dr_lex_lambda_brace(R0, LB, R), !, Us = [tok(p, '{lam', LB)|Us1], dr_lex_cpp_plain(R, none, Us1).
dr_lex_cpp_plain([T|Ts], _, [T|Us]) :- dr_lex_cpp_plain(Ts, T, Us).
dr_lex_value_before(tok(p, P, _)) :- !, memberchk(P, [')', ']']).
dr_lex_value_before(tok(id, _, _)) :- !.
dr_lex_value_before(tok(kw, this, _)).
dr_lex_angle([tok(p, '<', _)|Ts], D0, R) :- !, D is D0 + 1, dr_lex_angle(Ts, D, R).
dr_lex_angle([tok(p, '>', _)|Ts], D0, R) :- !, D is D0 - 1, ( D =:= 0 -> R = Ts ; dr_lex_angle(Ts, D, R) ).
dr_lex_angle([tok(p, '>>', _)|Ts], D0, R) :- !, D is D0 - 2, ( D =< 0 -> R = Ts ; dr_lex_angle(Ts, D, R) ).
dr_lex_angle([T|Ts], D, R) :- \+ ( T = tok(p, P, _), memberchk(P, ['{', '}', ';']) ), dr_lex_angle(Ts, D, R).
%% ... a type's arguments alone, no comparison's operands
dr_lex_type_args(Ts, R) :- dr_lex_angle(Ts, 0, R), append(In, R, Ts), forall(member(T, In), ( T = tok(K, X, _), ( memberchk(K, [id, int]) ; K == kw, dr_lex_spec_word(X) ; K == p, memberchk(X, ['<', '>', '>>', ',', '*', '&', '&&', '::']) ) )), !.
dr_lex_ns_brace([tok(p, '{', L)|R], L, R) :- !.
dr_lex_ns_brace([tok(id, _, _)|Ts], L, R) :- !, dr_lex_ns_brace(Ts, L, R).
dr_lex_ns_brace([tok(p, '::', _)|Ts], L, R) :- dr_lex_ns_brace(Ts, L, R).
dr_lex_to_brace([tok(p, '{', L)|R], [tok(p, '{', L)|R]) :- !.
dr_lex_to_brace([T|Ts], R) :- \+ ( T = tok(p, P, _), memberchk(P, [';', '}', ')']) ), dr_lex_to_brace(Ts, R).
%% a lambda's head after its captures: its parameters, its specifiers and its result, then its brace
dr_lex_lambda_brace([tok(p, '{', L)|R], L, R) :- !.
dr_lex_lambda_brace([tok(p, '(', L0)|Ts], L, R) :- dr_lex_group([tok(p, '(', L0)|Ts], 0, R0), dr_lex_to_brace(R0, [tok(p, '{', L)|R]).
dr_lex_directive(tok(pp, _, _)).   % a directive's line, one token of the raw lexer's
%% ... AND AN ITEM'S STOP AT SUCH A TOKEN, in a build that goes on (1.6.204, pp_stray/4): the item's tokens up to it are walked as the
%% file's were, the names of the file's lines before it known, and the read goes on from there (ccl_rc_stray/4)
dr_stray_stop(File, Ts, N, L, Ws) :- memberchk(tok(other, _, _), Ts),
    append(Pre, [tok(other, C, L)|R], Ts), !, integer(N), N =< L,
    ( Pre = [tok(_, _, L0)|_] -> true ; L0 = L ), dr_raw_tokens(File, All), dr_toks_before(All, L0, Bf0), ( memberchk(tok(pp, _, _), All) -> nb_setval('$dr_lex_alone', no) ; nb_setval('$dr_lex_alone', yes) ),
    exclude(dr_lex_directive, Bf0, Bf1), ( ccl_lang(cpp) -> dr_lex_cpp_plain(Pre, none, P2), dr_lex_cpp_plain(Bf1, none, Bf2) ; P2 = Pre, Bf2 = Bf1 ), append(Bf2, P2, Bfs),
    dr_lex_types(Bfs, Tys1), dr_syn_item_types(Tys2), append(Tys2, Tys1, Tys),
    dr_lex_walk(P2, Tys, [], [], K, S), reverse(S, St0), dr_lex_strip(St0, St1), ( ccl_lang(cpp) -> dr_lex_cpp_words(St1, St), \+ dr_lex_cpp_only(St) ; St = St1 ), length([L|R], Kl),
    (   St = [tok(id, X, _)], K = [brace(block, _)|_], dr_lex_unknown_head(St, Bfs, Tys), \+ ccl_lang(cpp) -> atomic_list_concat(['use of undeclared identifier \'', X, '\''], W), Ws = [W], Kl1 is Kl + 1, nb_setval('$dr_syn_left', Kl1), nb_setval('$dr_stray', name)
    ;   dr_stray_choice(St, LQ), dr_lex_ends_value(St, Tys) -> Ws = ['expected '':'''], nb_setval('$dr_syn_open_q', LQ), nb_setval('$dr_syn_left', Kl), nb_setval('$dr_stray', Kl)
    ;   dr_lex_words(K, St, Bfs, Tys, Ws0), !, dr_lex_lang_words(Ws0, St, K, Ws1), nb_setval('$dr_syn_left', Kl), ( Ws1 = [undeclared(G)] -> atomic_list_concat(['use of undeclared identifier \'', G, '\''], W), Ws = [W], nb_setval('$dr_stray', name) ; Ws = Ws1, nb_setval('$dr_stray', Kl) ) ),
    ( nonvar(G) -> Ms = ['expected expression'] ; dr_stray_more(Ws, K, St, Ms) -> true ; Ms = [] ), nb_setval('$dr_stray_ms', Ms), nb_setval('$dr_syn_rest', [tok(other, C, L)|R]).
%% ... a conditional's `?' whose `:' has not come
dr_stray_choice(St, L) :- append(_, [tok(p, '?', L)|R], St), \+ ( member(tok(p, P, _), R), memberchk(P, ['?', ':', '(', ')', '[', ']', '{', '}', ',']) ), !.
%% ... and what clang's parser says after some words, the token still there: a parameter list's `)', a member's name and its `;', the end of a
%% declaration of several declarators, a declarator's parenthesis
dr_stray_more(['expected parameter declarator'], _, _, ['expected '')''']).
dr_stray_more(['expected '':'''], _, _, ['expected expression']).
dr_stray_more(['expected member name or '';'' after declaration specifiers'], _, _, ['expected '';'' at end of declaration list']) :- \+ ccl_lang(cpp).
dr_stray_more(['type name requires a specifier or qualifier'], _, _, ['expected member name or '';'' after declaration specifiers', 'expected '';'' at end of declaration list']).
dr_stray_more([W], K, St, [M]) :- memberchk(W, ['expected identifier or ''(''', 'expected unqualified-id']), ( K = [paren(_)|_] -> M = 'expected '')''' ; last(St, tok(p, ',', _)), ( K == [] -> M = 'expected '';'' after top level declarator' ; K = [brace(block, _)|_], M = 'expected '';'' at end of declaration' ) ).
%% ... one that a macro's text holds, `#define TICK `', with the note of each macro down to it
dr_stray_notes(File, Ts, L) :- member(tok(other, C, L), Ts), !, ( catch(( dr_file_tokens(File, Fs), \+ memberchk(tok(other, C, L), Fs), member(tok(id, M, L), Fs), dr_stray_chain(M, C, [], Ms) ), _, fail) -> forall(member(N, Ms), ( catch(pp_macro_place(N, F, DL), _, fail) -> atomic_list_concat(['expanded from macro \'', N, '\''], T), dr_note_line(F, DL, [T]) ; true )) ; true ).
dr_stray_chain(M, C, Seen, [M|Ms]) :- atom(M), \+ memberchk(M, Seen), pp_macro(M, _, B), ( memberchk(tok(other, C, _), B) -> Ms = [] ; member(tok(id, M2, _), B), dr_stray_chain(M2, C, [M|Seen], Ms) -> true ).
dr_toks_before([T|Ts], L0, [T|Us]) :- T = tok(_, _, L), integer(L), L < L0, !, dr_toks_before(Ts, L0, Us).
dr_toks_before(_, _, []).
dr_lex_walk([], _, K, S, K, S) :- !.
dr_lex_walk([T|Ts], Tys, K0, S0, K, S) :- dr_lex_step(T, Tys, K0, S0, K1, S1), dr_lex_walk(Ts, Tys, K1, S1, K, S).
%% a block's `}' ends its statement, but a `do' block's leaves the `do' for its `while'
dr_lex_step(tok(p, '{ns', _), _, K0, S0, [brace(ns, S0)|K0], []) :- !.
dr_lex_step(tok(p, '{lam', _), _, K0, S0, [brace(lam, S0)|K0], []) :- !.
dr_lex_step(tok(p, '}', _), _, [brace(ns, _)|K], _, K, []) :- !.
dr_lex_step(tok(p, '}', L), _, [brace(lam, Sv)|K], _, K, [tok(int, 0, L)|Sv]) :- !.
dr_lex_step(tok(p, '{', L), _, K0, S0, [brace(B, S0)|K0], S) :- !, dr_lex_brace(K0, S0, B), ( B == init -> S = [tok(p, '{', L)|S0] ; S = [] ).
dr_lex_step(tok(p, '}', L), _, [brace(B, Sv)|K], S0, K, S) :- !, ( B == init -> S = [tok(p, '}', L)|S0] ; B == block -> ( Sv = [tok(kw, do, Ld)] -> S = [tok(kw, do, Ld)] ; S = [] ) ; S = [tok(p, '}', L)|Sv] ).
dr_lex_step(tok(p, '(', L), Tys, K0, S0, [paren(P)|K0], [tok(p, '(', L)|S0]) :- !, ( K0 = [paren(params)|_] -> ( \+ ccl_lang(cpp), ( S0 = [tok(p, ')', _)|_] ; S0 = [tok(id, _, _)|_] ) -> P = params ; P = nested ) ; dr_lex_params(K0, S0, Tys) -> P = params ; P = expr ).
dr_lex_step(tok(p, '[', L), _, K0, S0, [bracket|K0], [tok(p, '[', L)|S0]) :- !.
dr_lex_step(tok(p, C, L), _, [O|K], S0, K, [tok(p, C, L)|S0]) :- memberchk(C-O0, [')'-paren(_), ']'-bracket]), O = O0, !.
dr_lex_step(tok(p, ';', L), _, K, S0, K, S) :- !, ( K = [paren(_)|_] -> S = [tok(p, ';', L)|S0] ; last(S0, tok(kw, do, Ld)), \+ memberchk(tok(kw, while, _), S0) -> S = [tok(kw, do, Ld)] ; S = [] ).   % a do's statement that no block holds leaves the do for its while (1.6.94)
dr_lex_step(T, _, K, S0, K, [T|S0]).
%% a brace's kind: a braced list's after `=', or after `{' or `,' in one; a record's or an enumeration's after its word and tag, its
%% attributes aside, and C23's enumeration of a fixed type; a block's
dr_lex_brace([brace(init, _)|_], [tok(p, P, _)|_], init) :- memberchk(P, ['{', ',']), !.
dr_lex_brace(_, [tok(p, '=', _)|_], init) :- !.
dr_lex_brace(_, S0, B) :- reverse(S0, F0), dr_lex_strip(F0, F), reverse(F, S1), dr_lex_tag_brace(S1, B), !.
dr_lex_brace(_, _, block).
dr_lex_tag_brace(S1, enum) :- dr_lex_tag_head(S1, enum), !.
dr_lex_tag_brace(S1, record) :- ( dr_lex_tag_head(S1, struct) ; dr_lex_tag_head(S1, union) ), !.
%% the head of a tag's body, its newest token first: the word, the word and its tag, an enumeration's fixed type after `:'
dr_lex_tag_head([tok(kw, W, _)|_], W) :- !.
dr_lex_tag_head([tok(id, _, _), tok(kw, W, _)|_], W) :- !.
dr_lex_tag_head(S1, enum) :- append(Ty, [tok(p, ':', _)|R], S1), Ty \== [], forall(member(X, Ty), ( X = tok(kw, _, _) ; X = tok(id, _, _) )),
    ( R = [tok(kw, enum, _)|_] ; R = [tok(id, _, _), tok(kw, enum, _)|_] ), !.
%% a declaration's parameters: a parenthesis after a declarator's name, or after `(*name)', that a declaration's specifiers begin, at
%% file scope, in a block or in a record; one inside another's is said as before
dr_lex_params(K, S0, Tys) :- ( K == [] ; K = [brace(B, _)|_], memberchk(B, [block, record, ns, lam]) ),
    ( S0 = [tok(id, N, _)|R], \+ dr_lex_group_word(N) ; S0 = [tok(p, ')', _), tok(id, _, _), tok(p, '*', _), tok(p, '(', _)|R] ), !,
    reverse(R, F), dr_lex_declarator(F, Tys).
dr_lex_group_word(N) :- memberchk(N, [typeof, '__typeof__', '__typeof', typeof_unqual, '__typeof_unqual__', '_Alignas', alignas, '__alignof__', '__alignof', '_Alignof', alignof, '__attribute__', '__attribute', '__declspec', '_Generic', '__builtin_offsetof', '__builtin_va_arg', '__builtin_types_compatible_p', asm, '__asm__', '__asm', sizeof, '_Atomic', '_Static_assert', static_assert]).
dr_lex_spec_word(W) :- ( dr_syn_type_word(W) -> true ; memberchk(W, [const, volatile, static, extern, register, typedef, inline, restrict, '_Atomic', struct, union, enum, '_Thread_local', thread_local, '_Noreturn', '_Complex', constexpr]) ).
%% a statement's tokens without its attributes: GNU's `__attribute__((...))', `__declspec(...)', `_Alignas(...)' and `alignas(...)',
%% C23's `[[...]]', `__extension__'; a group left open stays
dr_lex_strip([], []).
dr_lex_strip([tok(K, N, _)|Ts0], Ts) :- memberchk(K, [id, kw]), memberchk(N, ['__attribute__', '__attribute', '__declspec', '_Alignas', alignas]), dr_lex_group(Ts0, 0, Ts1), !, dr_lex_strip(Ts1, Ts).
dr_lex_strip([tok(id, '__extension__', _)|Ts0], Ts) :- !, dr_lex_strip(Ts0, Ts).
dr_lex_strip([tok(p, '[', _), tok(p, '[', L)|Ts0], Ts) :- dr_lex_group([tok(p, '[', L)|Ts0], 0, [tok(p, ']', _)|Ts1]), !, dr_lex_strip(Ts1, Ts).
dr_lex_strip([T|Ts0], [T|Ts]) :- dr_lex_strip(Ts0, Ts).
%% the tokens after the balanced group at a list's head
dr_lex_group([tok(p, O, _)|Ts], D0, R) :- memberchk(O, ['(', '[']), !, D is D0 + 1, dr_lex_group(Ts, D, R).
dr_lex_group([tok(p, C, _)|Ts], D0, R) :- memberchk(C, [')', ']']), !, D is D0 - 1, ( D =:= 0 -> R = Ts ; D > 0, dr_lex_group(Ts, D, R) ).
dr_lex_group([_|Ts], D, R) :- D > 0, dr_lex_group(Ts, D, R).
%% the names of types that the file declares before the stop: a typedef's names, and in C++ a record's or an enumeration's tag
dr_lex_types(Ts, Tys) :- findall(N, dr_lex_type_name(Ts, N), Ns), sort(Ns, Tys).
dr_lex_type_name(Ts, N) :- append(_, [tok(kw, typedef, _)|R], Ts), dr_lex_tdecl(R, 0, 0, none, Ns), member(N, Ns).
dr_lex_type_name(Ts, N) :- ccl_lang(cpp), append(Pre, [tok(kw, W, _), tok(id, N, _)|_], Ts), memberchk(W, [struct, union, enum, class]), \+ ( W == class, last(Pre, tok(p, P, _)), memberchk(P, ['<', ',']) ).   % a class's, not a template's parameter (1.6.93)
dr_lex_type_name(Ts, N) :- ccl_lang(cpp), append(_, [tok(_, using, _), tok(id, N, _), tok(p, '=', _)|_], Ts).   % an alias (1.6.93)
%% a typedef's declared names: at its outer level a name before `;', `,', `[' or `(' that no tag's word precedes, and `(*name)'
dr_lex_tdecl([], _, _, _, []) :- !.
dr_lex_tdecl([tok(p, ';', _)|_], 0, _, _, []) :- !.
dr_lex_tdecl([tok(p, '(', L), tok(p, '*', _), tok(id, N, _), tok(p, ')', _)|Ts], 0, 0, _, [N|Ns]) :- !, dr_lex_tdecl(Ts, 0, 0, tok(p, ')', L), Ns).
dr_lex_tdecl([tok(id, N, L), tok(p, C, L1)|Ts], 0, 0, Pv, [N|Ns]) :- memberchk(C, [';', ',', '[', '(']), \+ ( Pv = tok(kw, W, _), memberchk(W, [struct, union, enum]) ), !,
    dr_lex_tdecl([tok(p, C, L1)|Ts], 0, 0, tok(id, N, L), Ns).
dr_lex_tdecl([T|Ts], B0, P0, _, Ns) :- dr_lex_depth(T, B0, P0, B, P), dr_lex_tdecl(Ts, B, P, T, Ns).
dr_lex_depth(tok(p, '{', _), B0, P, B, P) :- !, B is B0 + 1.
dr_lex_depth(tok(p, '}', _), B0, P, B, P) :- !, B is B0 - 1.
dr_lex_depth(tok(p, O, _), B, P0, B, P) :- memberchk(O, ['(', '[']), !, P is P0 + 1.
dr_lex_depth(tok(p, C, _), B, P0, B, P) :- memberchk(C, [')', ']']), !, P is P0 - 1.
dr_lex_depth(_, B, P, B, P).
%% a name that the file declares as an object or a function before the stop: after a type's word, a typedef's name, `*' or a tag
dr_lex_object(N, Ts, Tys) :- append(_, [A, B, tok(id, N, _)|_], [none, none|Ts]), dr_lex_object_pre(A, B, Tys), !.
dr_lex_object_pre(_, tok(kw, W, _), _) :- dr_lex_spec_word(W), \+ memberchk(W, [struct, union, enum]), !.
dr_lex_object_pre(_, tok(id, Ty, _), Tys) :- memberchk(Ty, Tys), !.
dr_lex_object_pre(_, tok(p, '*', _), _) :- !.
dr_lex_object_pre(tok(kw, W, _), tok(id, _, _), _) :- memberchk(W, [struct, union, enum]).
%% the place's words, by what is open and the statement's tokens: a member's name after `.' or `->' and a label's after `goto' first
dr_lex_words(_, St, _, _, ['expected identifier']) :- last(St, tok(T, P, _)), ( T == p, memberchk(P, ['.', '->']) ; T == kw, P == goto ), !.
dr_lex_words([paren(nested)|K], St, Ts, Tys, Ws) :- !, K = [paren(params)|_], last(St, tok(p, '(', _)), ( ccl_lang(cpp) -> St1 = [_, _|_], append(St1, [tok(p, ')', _), tok(p, '(', _)], St), last(St1, tok(id, G, _)), Ws = [undeclared(G)] ; dr_lex_words([paren(params)|K], St, Ts, Tys, Ws) ).   % a parameter list in a parameter list (1.6.196)
dr_lex_words([paren(P)|_], St, _, Tys, [W]) :- !,
    (   dr_lex_declarator(St, Tys) -> W = 'expected identifier or ''('''
    ;   P == params -> ( last(St, tok(p, Q, _)), memberchk(Q, ['(', ',']) -> W = 'expected parameter declarator' ; W = 'expected '')''' )
    ;   dr_lex_ends_value(St, Tys) -> W = 'expected '')'''
    ;   W = 'expected expression' ).
dr_lex_words([bracket|_], St, _, Tys, [W]) :- !, ( dr_lex_ends_value(St, Tys) -> W = 'expected '']''' ; W = 'expected expression' ).
dr_lex_words([brace(init, _)|_], St, _, Tys, [W]) :- !, ( dr_lex_ends_value(St, Tys) -> W = 'expected ''}''' ; W = 'expected expression' ).
dr_lex_words([brace(record, _)|_], St, Ts, Tys, [W]) :- !, \+ dr_lex_unknown_head(St, Ts, Tys),
    (   St == [] -> W = 'type name requires a specifier or qualifier'
    ;   last(St, tok(p, ':', _)) -> W = 'expected expression'
    ;   ccl_lang(cpp), memberchk(tok(p, '=', _), St) -> ( dr_lex_ends_value(St, Tys) -> W = 'expected '';'' at end of declaration list' ; W = 'expected expression' )   % a default member initializer (1.6.196)
    ;   dr_lex_declarator(St, Tys) -> ( dr_lex_closed_tag(St, Tg) -> atomic_list_concat(['expected '';'' after ', Tg], W) ; W = 'expected member name or '';'' after declaration specifiers' )
    ;   dr_lex_ends_value(St, Tys) -> W = 'expected '';'' at end of declaration list' ).
dr_lex_words([brace(enum, _)|_], St, _, Tys, [W]) :- !,
    (   ( St == [] ; last(St, tok(p, ',', _)) ) -> W = 'expected identifier'
    ;   last(St, tok(id, _, _)), \+ memberchk(tok(p, '=', _), St) -> W = 'expected ''= constant-expression'' or end of enumerator definition'
    ;   dr_lex_ends_value(St, Tys) -> W = 'expected ''}'' or '','''   % (1.6.204)
    ;   W = 'expected expression' ).
dr_lex_words(K, St, _, _, ['expected class name']) :- ccl_lang(cpp), \+ K = [brace(block, _)|_], append(_, [tok(p, C, _)], St), memberchk(C, [':', ',']), append(_, [tok(kw, struct, _), tok(id, _, _), tok(p, ':', _)|_], St), !.   % a base clause's (1.6.196)
dr_lex_words(K, St, Ts, Tys, Ws) :- ( K = [brace(B0, _)|_], memberchk(B0, [block, lam]) -> B = block ; ( K == [] ; K = [brace(ns, _)|_] ) -> B = file ),
    (   St == [] -> ( B == file -> Ws = ['expected identifier or ''('''] ; Ws = ['expected expression'] )
    ;   dr_lex_declarator(St, Tys) -> ( dr_lex_closed_tag(St, Tg) -> atomic_list_concat(['expected '';'' after ', Tg], W), Ws = [W] ; Ws = ['expected identifier or ''('''] )
    ;   B == block, dr_lex_stmt_words(St, Ws0) -> Ws = Ws0
    ;   B == block, dr_lex_while_body(St, Bd) -> ( Bd == [] -> Ws = ['expected expression'] ; dr_lex_words(K, Bd, Ts, Tys, Ws) )   % a while's body (1.6.99)
    ;   B == block, St = [tok(kw, while, _)|_], memberchk(tok(kw, do, _), Ts) -> fail
    ;   dr_lex_unknown_head(St, Ts, Tys) -> B == block, \+ ccl_lang(cpp), St = [tok(id, U, _)|_], \+ ( member(tok(id, U, _), Ts), \+ last(Ts, tok(id, U, _)) ), catch(dr_lex_alone, _, fail), atomic_list_concat(['use of undeclared identifier ''', U, ''''], UW), Ws = [UW]   % a name that the file writes nowhere else, and no header to declare it (1.6.196)
    ;   B == file, dr_lex_fn_declarator(St, Tys) -> Ws = ['expected function body after function declarator']
    ;   dr_lex_ends_value(St, Tys) -> ( B == file -> Ws = ['expected '';'' after top level declarator'] ; dr_lex_decl_head(St, Tys) -> Ws = ['expected '';'' at end of declaration'] ; dr_syn_end_words(St, Ws) )
    ;   Ws = ['expected expression'] ).
%% a while's condition closed, `while (x)': the stop is in its body, which has the words of a statement -- `expected expression' where
%% it is empty, `while (x) @', and the body's own where it is not, `while (x) x @', a while's in it too --, and the rule of a do's
%% `while' after it, which a do anywhere in the file asks, is not asked (1.6.99: `while (x) x @' after a do-while was `lexical error');
%% an if's, a for's and a switch's closed head reach their words by the rules after it
dr_lex_while_body([tok(kw, while, _)|R], Bd) :- R = [tok(p, '(', _)|_], dr_lex_close_split(R, 0, Bd).
dr_lex_close_split([T|Ts], D0, Bd) :- dr_syn_depth(T, D0, D1), ( D1 =:= 0 -> T = tok(p, ')', _), Bd = Ts ; dr_lex_close_split(Ts, D1, Bd) ).
%% a statement's words where its first word says what follows: `break', `continue', `goto' and its label, `do' and its `while',
%% `case' and its value, `default'
dr_lex_stmt_words([tok(kw, break, _)], ['expected '';'' after break statement']).
dr_lex_stmt_words([tok(kw, continue, _)], ['expected '';'' after continue statement']).
dr_lex_stmt_words([tok(kw, goto, _), tok(id, _, _)], ['expected '';'' after goto statement']).
dr_lex_stmt_words([tok(kw, do, _)], ['expected ''while'' in do/while loop']).
dr_lex_stmt_words([tok(kw, do, _), W|G], ['expected '';'' after do/while statement']) :- W = tok(kw, while, _), G = [tok(p, '(', _)|_],
    append(Pre, [tok(p, ')', _)], [W|G]), dr_lex_open_of(Pre, [W], _).
dr_lex_stmt_words([tok(kw, case, L)|R], ['expected '':'' after ''case''']) :- R \== [], dr_lex_ends_value([tok(kw, case, L)|R], []).
dr_lex_stmt_words([tok(kw, default, _)], ['expected '':'' after ''default''']).
%% a declaration's head: a specifier's word or a typedef's name
dr_lex_decl_head([tok(kw, W, _)|_], _) :- dr_lex_spec_word(W), !.
dr_lex_decl_head([tok(id, N, _)|_], Tys) :- memberchk(N, Tys).
%% a declarator's place: a declaration's specifiers, then nothing but a declarator's prefix -- `*', `(' and qualifiers, and C++'s `&'
%% and `&&' -- after them or after the declaration's last `,' at its outer level
dr_lex_declarator(St, Tys) :- dr_lex_decl_head(St, Tys), dr_lex_specs(St, Tys, no, _, D0), ( dr_lex_after_comma(D0, D) -> true ; D = D0 ),
    forall(member(T, D), dr_lex_prefix_tok(T)), !.
%% the tokens after a declaration's specifiers: its words, a tag with its closed body, a typedef's name where no type was yet
dr_lex_specs([tok(kw, W, _)|Ts], Tys, _, Sn, D) :- memberchk(W, [struct, union, enum]), !, ( Ts = [tok(id, _, _)|Ts1] -> true ; Ts1 = Ts ),
    ( Ts1 = [tok(p, '}', _)|Ts2] -> true ; Ts2 = Ts1 ), dr_lex_specs(Ts2, Tys, yes, Sn, D).
dr_lex_specs([tok(kw, W, _)|Ts], Tys, S0, Sn, D) :- dr_lex_spec_word(W), !, ( dr_syn_type_word(W) -> S1 = yes ; S1 = S0 ), dr_lex_specs(Ts, Tys, S1, Sn, D).
dr_lex_specs([tok(id, N, _)|Ts], Tys, no, Sn, D) :- memberchk(N, Tys), !, dr_lex_specs(Ts, Tys, yes, Sn, D).
dr_lex_specs(D, _, Sn, Sn, D).
dr_lex_prefix_tok(tok(p, P, _)) :- memberchk(P, ['*', '(']), !.
dr_lex_prefix_tok(tok(p, P, _)) :- ccl_lang(cpp), memberchk(P, ['&', '&&']), !.
dr_lex_prefix_tok(tok(kw, W, _)) :- memberchk(W, [const, volatile, restrict, '_Atomic']).
dr_lex_closed_tag(St, Tg) :- last(St, tok(p, '}', _)), append(_, [tok(kw, Tg, _)|R], St), memberchk(Tg, [struct, union, enum]),
    ( R = [tok(p, '}', _)] ; R = [tok(id, _, _), tok(p, '}', _)] ), !.
%% the tokens after a list's last `,' at its outer level
dr_lex_after_comma(Ts, D) :- dr_lex_comma_rest(Ts, 0, none, D), D \== none.
dr_lex_comma_rest([], _, R, R).
dr_lex_comma_rest([tok(p, ',', _)|Ts], 0, _, R) :- !, dr_lex_comma_rest(Ts, 0, Ts, R).
dr_lex_comma_rest([T|Ts], D0, R0, R) :- dr_lex_nest(T, D0, D), dr_lex_comma_rest(Ts, D, R0, R).
dr_lex_nest(tok(p, O, _), D0, D) :- memberchk(O, ['(', '[', '{']), !, D is D0 + 1.
dr_lex_nest(tok(p, C, _), D0, D) :- memberchk(C, [')', ']', '}']), !, D is D0 - 1.
dr_lex_nest(_, D, D).
%% a file-scope function's declarator, closed: the specifiers, a declarator's prefix, its name, and its parameters' group at the end
dr_lex_fn_declarator(St, Tys) :- dr_lex_decl_head(St, Tys), dr_lex_specs(St, Tys, no, _, D0), append(Pre, [tok(p, ')', _)], D0),
    dr_lex_open_of(Pre, Before, _), append(Pfx, [tok(id, _, _)], Before), forall(member(T, Pfx), dr_lex_prefix_tok(T)), !.
%% a statement that a name of no known kind begins, alone or before `*': a type's and an object's words differ
dr_lex_unknown_head([tok(id, N, _)|R], Ts, Tys) :- ( R == [] ; R = [tok(p, '*', _)|_] ), \+ memberchk(N, Tys), \+ dr_lex_object(N, Ts, Tys).
%% the statement's tokens end a value: a name or a literal, `]', a postfix step after a value, a `)' of no cast and of no statement's
%% condition
dr_lex_ends_value(St, Tys) :- last(St, T), dr_lex_value_end(T, St, Tys).
dr_lex_value_end(tok(p, ')', _), St, Tys) :- !, append(Pre, [_], St), dr_lex_open_of(Pre, Before, In),
    \+ ( last(Before, tok(kw, W, _)), memberchk(W, [if, while, for, switch]) ), \+ dr_lex_cast(Before, In, Tys).
dr_lex_value_end(tok(p, ']', _), _, _) :- !.
dr_lex_value_end(tok(p, P, _), St, _) :- memberchk(P, ['++', '--']), !, append(Pre, [_], St), last(Pre, T), dr_lex_value_tok(T).
dr_lex_value_end(tok(p, _, _), _, _) :- !, fail.
dr_lex_value_end(tok(kw, W, _), _, _) :- !, memberchk(W, [true, false, nullptr, this]).
dr_lex_value_end(tok(id, N, _), _, Tys) :- !, \+ memberchk(N, Tys).
dr_lex_value_end(_, _, _).
dr_lex_value_tok(tok(p, P, _)) :- !, memberchk(P, [')', ']']).
dr_lex_value_tok(tok(kw, W, _)) :- !, memberchk(W, [true, false, nullptr, this]).
dr_lex_value_tok(_).
%% the tokens before a closing `)' (Pre): those before its `(' (Before) and those inside it (In)
dr_lex_open_of(Pre, Before, In) :- reverse(Pre, R), dr_lex_back(R, 0, [], In, RB), reverse(RB, Before).
dr_lex_back([tok(p, '(', _)|R], 0, In, In, R) :- !.
dr_lex_back([T|R], D0, In0, In, RB) :- ( T = tok(p, C, _), memberchk(C, [')', ']', '}']) -> D is D0 + 1 ; T = tok(p, O, _), memberchk(O, ['(', '[', '{']) -> D is D0 - 1 ; D = D0 ),
    dr_lex_back(R, D, [T|In0], In, RB).
%% a parenthesized type's name: a cast, unless `sizeof', `_Alignof' or a name before it takes the group
dr_lex_cast(Before, In, Tys) :- In \== [], dr_lex_specs(In, Tys, no, yes, D), forall(member(T, D), T = tok(p, '*', _)),
    \+ ( last(Before, B), ( B = tok(id, _, _) ; B = tok(kw, W, _), memberchk(W, [sizeof, '_Alignof', alignof]) ) ).
%% C++'s words where they are not C's: a declarator's, a member's name after `.' or `->', a record's empty member, and a parameter
%% list's first out of a record, which clang++ reads as an initializer's
dr_lex_lang_words(Ws, _, _, Ws) :- \+ ccl_lang(cpp), !.
dr_lex_lang_words(['expected identifier or ''('''], _, _, ['expected unqualified-id']) :- !.
dr_lex_lang_words(['expected identifier'], St, _, ['expected unqualified-id']) :- last(St, tok(p, P, _)), memberchk(P, ['.', '->']), !.
dr_lex_lang_words(['type name requires a specifier or qualifier'], _, _, ['expected member name or '';'' after declaration specifiers']) :- !.
dr_lex_lang_words(['expected parameter declarator'], St, K, ['expected expression']) :- last(St, tok(p, '(', _)), \+ K = [_, brace(record, _)|_], !.
dr_lex_lang_words(Ws, _, _, Ws).
%% a form of C++'s alone before the stop, which the walk does not know: a word that C has not, a scope's `::', a linkage's string, a
%% base's `:', and a `[' that follows no value -- a lambda's, an attribute's, a designator's
%% ... THE WORDS OF AN EXPRESSION OF C++'S (1.6.214): `this' is a value, `new T' and a named cast's word with its type a name that a call's
%% parentheses may follow, `delete', `delete[]' and `throw' an operator before their operand, `noexcept' and `typeid' a function's name. A
%% statement that held one, `this->a = 1 @;', was `syntax error: could not read this item'
dr_lex_cpp_words([], []).
dr_lex_cpp_words([tok(kw, new, L)|Ts], [tok(id, '$new', L)|Us]) :- Ts \== [], dr_lex_new_type(Ts, R), R \== Ts, !, dr_lex_cpp_words(R, Us).
dr_lex_cpp_words([tok(kw, W, L), tok(p, '<', L1)|Ts], [tok(id, '$cast', L)|Us]) :- memberchk(W, [static_cast, const_cast, dynamic_cast, reinterpret_cast]), dr_lex_angle([tok(p, '<', L1)|Ts], 0, R), !, dr_lex_cpp_words(R, Us).
dr_lex_cpp_words([tok(kw, delete, L), tok(p, '[', _), tok(p, ']', _)|Ts], [tok(p, '!', L)|Us]) :- !, dr_lex_cpp_words(Ts, Us).
dr_lex_cpp_words([tok(kw, W, L)|Ts], [tok(p, '!', L)|Us]) :- memberchk(W, [delete, throw]), !, dr_lex_cpp_words(Ts, Us).
dr_lex_cpp_words([tok(kw, W, L), tok(p, '(', L1)|Ts], [tok(id, '$fn', L), tok(p, '(', L1)|Us]) :- memberchk(W, [noexcept, typeid]), !, dr_lex_cpp_words(Ts, Us).
dr_lex_cpp_words([T|Ts], [T|Us]) :- dr_lex_cpp_words(Ts, Us).
dr_lex_new_type([tok(kw, W, _)|Ts], R) :- dr_lex_spec_word(W), !, dr_lex_new_type(Ts, R).
dr_lex_new_type([tok(id, _, _)|Ts], R) :- !, dr_lex_new_ptrs(Ts, R).
dr_lex_new_type(Ts, R) :- dr_lex_new_ptrs(Ts, R).
dr_lex_new_ptrs([tok(p, '*', _)|Ts], R) :- !, dr_lex_new_ptrs(Ts, R).
dr_lex_new_ptrs(R, R).
dr_lex_cpp_only(Ts) :- member(tok(kw, W, _), Ts), W \== this, \+ dr_lex_c_word(W), !.
dr_lex_cpp_only(Ts) :- memberchk(tok(p, '::', _), Ts), !.
dr_lex_cpp_only(Ts) :- append(_, [tok(kw, extern, _), tok(str, _, _)|_], Ts), !.
dr_lex_cpp_only(Ts) :- append(_, [T, tok(p, '[', _)|_], [none|Ts]), \+ ( T = tok(id, _, _) ; T = tok(p, P, _), memberchk(P, [')', ']']) ), !.
dr_lex_c_word(W) :- memberchk(W, [auto, break, case, char, const, continue, default, do, double, else, enum, extern, float, for, goto, if, inline, int, long, register, restrict, return, short, signed, sizeof, static, struct, switch, typedef, union, unsigned, void, volatile, while, '_Alignas', '_Alignof', '_Atomic', '_Bool', '_Complex', '_Generic', '_Imaginary', '_Noreturn', '_Static_assert', '_Thread_local', bool, true, false, nullptr, alignas, alignof, constexpr, static_assert, thread_local]).
%% A STOP IN AN ITEM THAT TWO FILES WRITE (1.6.199): `typedef struct in { int w; } in_t' as a header's last line, the includer's next item
%% after it, is `expected ';' after top level declarator' at the header's line, and a header that leaves a function's body open
%% `function definition is not allowed here' at the includer's. The stopped item's tokens carry their files (ccl_line_plain/3), whose
%% numbers are no order of the text, and the walks of the stop's words compare lines: each stretch of one file's tokens has a number
%% for its file of its own here, in the text's order, and the words are said by the walks as they are, a place read back to its file
dr_diag(_, E, Wh) :- dr_inst_of(E, Wh), fail.   % (1.6.214)
dr_diag(F0, syntax_error(cicilang_ast(_, line(_), near(N))), W) :- \+ nb_current('$dr_renum', yes), nb_current('$ccl_stuck', Ts), Ts = [tok(_, _, L0)|_], integer(L0), integer(N), I0 is L0 >> 26, dr_two_files(Ts, N, I0), !,
    nb_getval('$ccl_lfiles', Fs0), dr_in_order(Ts, none, Ts1), Ts1 = [tok(_, _, L1)|_], ccl_line_plain(L1, F1, _), findall(C1, ( nth1(K, Ts, tok(_, _, C0)), ( C0 =:= N -> true ; N < 67108864, C0 /\ 67108863 =:= N ), nth1(K, Ts1, tok(_, _, C1)) ), Cs), ( Cs == [] -> last(Ts1, tok(_, _, N1)) ; last(Cs, N1) ),
    nb_setval('$ccl_stuck', Ts1), nb_setval('$dr_renum', yes), ( catch(dr_diag(F0, syntax_error(cicilang_ast(F1, line(L1), near(N1))), W), E, true) -> true ; true ),
    nb_setval('$dr_renum', no), nb_setval('$ccl_stuck', Ts), nb_setval('$ccl_lfiles', Fs0), ( nonvar(E) -> throw(E) ; true ).
dr_diag(_, syntax_error(cicilang_ast(File, line(_), near(N))), _) :- nb_current('$ccl_stuck', Ts), is_list(Ts), catch(dr_stray_stop(File, Ts, N, L, Ps), _, fail), !, dr_error(File, L, Ps), dr_stray_notes(File, Ts, L), ignore(dr_match_note(File, Ts, L, Ps)), nb_getval('$dr_stray_ms', Ms), forall(member(P1, Ms), ( dr_error(File, L, [P1]), ignore(dr_match_note(File, Ts, L, [P1])) )).   % A TOKEN THAT FITS NO PLACE (1.6.204, dr_stray_stop/5)
dr_diag(_, syntax_error(cicilang_ast(File, line(_), near(N))), _) :- \+ ccl_lang(cpp), \+ ccl_c_at_least(23), nb_current('$ccl_stuck', Ts), is_list(Ts), dr_c23_stop(Ts, N, L, Ps), !, dr_error(File, L, Ps).   % A C23 WORD BELOW C23, where the read stopped, in clang's words (1.6.85, dr_c23_stop/4)
dr_diag(_, syntax_error(cicilang_ast(File, line(_), near(N))), _) :- nb_current('$ccl_stuck', Ts), is_list(Ts), dr_fndef_stop(Ts, N, L), !, dr_error(File, L, ['function definition is not allowed here']).   % A FUNCTION DEFINED IN A BLOCK (1.6.85, dr_fndef_stop/3)
dr_diag(_, syntax_error(cicilang_ast(File, line(_), near(N))), _) :- \+ ccl_lang(cpp), nb_current('$ccl_stuck', Ts), is_list(Ts), catch(dr_implicit_int(Ts, start, N, L), _, fail), !, dr_error(File, L, ['type specifier missing, defaults to ''int''; ISO C99 and later do not support implicit int [-Wimplicit-int]']).   % A DECLARATION OF NO TYPE (1.6.196, dr_implicit_int/4)
dr_diag(_, syntax_error(cicilang_ast(File, line(_), near(_))), _) :- nb_current('$ccl_stuck', Ts), is_list(Ts), catch(dr_syn_fn_body(File, Ts, L), _, fail), !, dr_error(File, L, ['expected function body after function declarator']).   % A FUNCTION'S DECLARATOR BEFORE A VALUE (1.6.92, dr_syn_fn_body/3)
dr_diag(_, syntax_error(cicilang_ast(File, line(_), near(N))), _) :- nb_current('$ccl_stuck', Ts), is_list(Ts), catch(dr_syn_decl_fault(File, Ts, N, L, Ps), _, fail), !, dr_error(File, L, Ps).   % A DECLARATOR BEFORE A VALUE AT FILE SCOPE (1.6.93, dr_syn_decl_fault/5)
dr_diag(_, syntax_error(cicilang_ast(File, line(_), near(N))), _) :- \+ ccl_lang(cpp), nb_current('$ccl_stuck', Ts), is_list(Ts), dr_enum_names_note(File), nb_setval('$dr_enum_fault', none), nb_setval('$dr_enum_more', none), nb_setval('$dr_syn_fault_file', File), catch(dr_syn_enum_fault(Ts, N, L), _, fail), !,   % A C ENUMERATOR THAT IS NO CONSTANT (1.6.94, dr_syn_enum_fault/3)
    ( nb_current('$dr_enum_fault', W), W \== none -> dr_diag(File, not_lowered(W), where(none, line(L))) ; dr_syn_folds_before(File, L), ( nb_current('$dr_enum_zv', V0-_), is_list(V0) -> dr_syn_value_comma(File, V0), dr_syn_enum_words(V0, Ws) ; Ws = ['expression is not an integer constant expression'] ), dr_error(File, L, Ws), dr_syn_enum_zero(File) ),   % ... a bit builtin's operand in its words (1.6.103, dr_syn_bit_fault/2)
    ( nb_current('$dr_enum_more', more(R1, So1)) -> nb_setval('$dr_enum_more', none), catch(dr_syn_enum_more(R1, 1, So1, File), _, true) ; true ).
dr_diag(_, syntax_error(cicilang_ast(File, line(_), near(N))), _) :- nb_current('$ccl_stuck', Ts), is_list(Ts), dr_syn_types_note(File), dr_syn_stop(Ts, N, L, Ps), !, dr_error(File, L, Ps), ignore(dr_match_note(File, Ts, L, Ps)).   % AN EXPRESSION MISSING, A PARENTHESIS UNBALANCED, TWO VALUES AFTER return (1.6.86, dr_syn_stop/4)
dr_diag(_, syntax_error(cicilang_ast(File, _, near(N))), _) :- dr_later_missing(File, N, LI, Spec), dr_no_tokens_between(File, N, LI), !, nb_setval('$dr_later_said', yes), dr_missing_include(File, unit([include(LI, Spec, missing)])).   % the stop that asks for the token after a missing #include: clang's fatal error alone (1.6.188, dr_stop_then_missing/1)
dr_diag(_, syntax_error(cicilang_ast(File, line(L), near(_))), _) :- ccl_lang(c), catch(dr_typo_item(File, L, W, L1), _, fail), X = unknown_type(W), !, dr_diag(File, not_lowered(X), where(file, line(L1))).   % a statement that begins with a name that nothing declares, which clang says first (1.6.196)
dr_diag(_, syntax_error(cicilang_ast(File, line(L), near(N0))), _) :- !, ( ccl_line_plain(N0, _, N) -> true ; N = N0 ), dr_error(File, L, ['syntax error: could not read this item (gave up near line ', N, ')']).
dr_diag(_, syntax_error(cicilang_ast(File, lexical, line(L))), _) :- !, dr_error(File, L, ['lexical error']).
%% A CHARACTER PAST ASCII THAT BEGINS NO TOKEN (0.221), named as clang names it: one that may follow in an identifier at the
%% level and not begin one, `not allowed at the start of an identifier', any other `not allowed in an identifier'
dr_diag(_, syntax_error(cicilang_ast(File, char(C), line(L))), _) :- !, dr_hex4(C, H),
    ( catch(ccl_id_cp(more, C), _, fail) -> W = ' not allowed at the start of an identifier' ; W = ' not allowed in an identifier' ),
    dr_error(File, L, ['character <U+', H, '>', W]).
dr_diag(_, said(Ws), _) :- !, forall(member(W, Ws), ( W = err(F, L, K, Ps) -> dr_error_as(F, L, K, Ps) ; W = warns(Vs, F0) -> dr_ir_warnings_(Vs, F0, F0) ; W = note(F, L, Ns), dr_note_line(F, L, Ns) ; W = semi(_, _) )).   % a stop's words, made where the read stopped (1.6.196, dr_collect/3)
dr_diag(F, cannot_infer(N, E), here(_, L)) :- !, dr_error(F, L, ['cannot infer the type of ', N, ' from ', E]).
dr_diag(F, pp_fatal(M), here(H, L)) :- !, ( H == '<built-in>' -> F1 = H ; F1 = F ), dr_fatal(F1, L, [M]), dr_fw_missing_note_m(F, L, M).   % ... -include's and -imacros's at <built-in> (1.6.178)                      % -E's #include that finds no file (1.6.24)
dr_diag(F, pp_fatal(M, here(H, L)), _) :- !, ( atom(H), H \== F -> dr_own_chain(H), dr_fatal(H, L, [M]), dr_fw_missing_note_m(H, L, M) ; dr_fatal(F, L, [M]), dr_fw_missing_note_m(F, L, M) ).   % ... and an own header's, at the header's line (1.6.170)
dr_diag(F, pp_error(M), here(_, L)) :- !, dr_error(F, L, [M]).                      % the file's own #error, its text; an #embed of nothing
dr_diag(F, static_assert_failed(T), here(_, L)) :- nb_current('$dr_assert_notes', As), member(a(L, T, Rq, Nt), As), !, ( T == '' -> Tx = '' ; T == '$empty' -> Tx = ': ' ; atom_concat(': ', T, Tx) ), dr_error(F, L, ['static assertion failed due to requirement ''', Rq, '''', Tx]), ( Nt == none -> true ; dr_note_line(F, L, ['expression evaluates to ''', Nt, '''']) ).   % (1.6.196, dr_assert_note/3)
dr_diag(F, static_assert_failed(T), here(_, L)) :- !, ( T == '' -> dr_error(F, L, ['static assertion failed']) ; T == '$empty' -> dr_error(F, L, ['static assertion failed: ']) ; dr_error(F, L, ['static assertion failed: ', T]) ).
dr_diag(F, list_literal(M), here(_, L)) :- !, dr_error(F, L, [M]).   % a list or map literal refused at its read (0.263)
dr_diag(F, static_assert_unfolded(Ns), here(X, L)) :- !, dr_diag(F, static_assert_unfolded, here(X, L)), ( dr_ref_noted('static assertion expression is not an integral constant expression', L) -> true ; dr_eval_notes(Ns, F) ).   % ... with clang++'s notes of the evaluation (1.6.196)
dr_diag(F, static_assert_unfolded, here(_, L)) :- !, dr_error(F, L, ['static assertion expression is not an integral constant expression']), dr_refusal_notes('static assertion expression is not an integral constant expression', F, L).   % a condition that does not fold, in clang's words (0.257)
dr_diag(F, no_member(What, T), here(_, L)) :- !, dr_error(F, L, ['no member ', What, ' in ', T]).
dr_diag(F, macro_error(M, here(_, L)), _) :- !, dr_error(F, L, ['macro: ', M]).
dr_diag(F, refusal2(M1, M2, here(H, L)), _) :- !, ( atom(H), H \== F -> dr_own_chain(H), dr_error(H, L, [M1]), dr_error(H, L, [M2]) ; dr_error(F, L, [M1]), dr_error(F, L, [M2]) ).   % the reader's two words of one place (1.6.183, ccl_undecl_operand/1)
dr_diag(F, refusal_noted(M, N, here(H, L)), X) :- !, dr_diag(F, refusal(M, here(H, L)), X), dr_note_line(H, L, [N]).   % ... with its note at its line (1.6.196, pp_ev_unmatched/3)
dr_diag(F, refusal(M, here(H, L)), _) :- !, ( atom(H), H \== F -> dr_own_chain(H), dr_error(H, L, [M]) ; dr_error(F, L, [M]) ), dr_refusal_notes(M, H, L).   % the reader's own refusal by name (ccl_refuse/1, 0.290), at its own file's line: a header's, the header's (0.298)
%% an error inside a macro: the call site, then where it went wrong in the macro
dr_diag(F, macro_error(N, As, E), here(_, L, in_macro(P, MF))) :- !,
    dr_prolog_error(E, Text), dr_error(F, L, ['in the expansion of macro \'', N, '\': ', Text]), dr_note_macro(F, L, P, MF, As).
dr_diag(F, macro_failed(N, As), here(_, L, in_macro(P, MF))) :- !,
    dr_error(F, L, ['macro \'', N, '\' failed: no result for these arguments']), dr_note_macro(F, L, P, MF, As).
dr_diag(F, macro_error(N, As, E), _) :- !, dr_prolog_error(E, Text), dr_error(F, 0, ['in the expansion of macro \'', N, '\' on ', As, ': ', Text]).
dr_diag(F, macro_failed(N, As), _) :- !, dr_error(F, 0, ['macro \'', N, '\' failed on ', As]).
dr_diag(F, ownership(assign_to_const, N, const_type(T)), where(_, line(L))) :- !, dr_error(F, L, ['cannot assign to variable ''', N, ''' with const-qualified type ''', T, '''']).   % clang's words (0.265)
dr_diag(F, ownership(assign_to_const, _, const_method(M)), where(_, line(L))) :- !, dr_error(F, L, ['cannot assign to non-static data member within const member function ''', M, '''']).   % C++: through a const member function's `this', clang's words (0.272)
dr_diag(F, ownership(noreturn_returns, N, return), where(_, line(L))) :- !, dr_error(F, L, ['function ''', N, ''' declared ''noreturn'' should not return']).   % A FUNCTION DECLARED NOT TO RETURN THAT RETURNS (1.6.17), clang's words: its return
dr_diag(F, ownership(noreturn_returns, _, function_end(L0)), where(_, line(L))) :- !, ( integer(L0), catch(dr_close_line(F, L0, L1), _, fail), integer(L1), L1 >= L -> true ; L1 = L ),   % ... and its end, which a path reaches: at the body's closing brace, as clang's (1.6.128)
    dr_error(F, L1, ['function declared ''noreturn'' should not return']).
dr_diag(F, ownership(break_outside, _, _), where(_, line(L))) :- !, dr_error(F, L, ['''break'' statement not in loop or switch statement']).   % clang's words (1.6.76)
dr_diag(F, ownership(continue_outside, _, _), where(_, line(L))) :- !, dr_error(F, L, ['''continue'' statement not in loop statement']).
dr_diag(F, ownership(undeclared_label, N, _), where(_, line(L))) :- !, dr_error(F, L, ['use of undeclared label ''', N, '''']).
dr_diag(F, ownership(case_outside, _, _), where(_, line(L))) :- !, dr_error(F, L, ['''case'' statement not in switch statement']).   % clang's words (1.6.77)
dr_diag(F, ownership(default_outside, _, _), where(_, line(L))) :- !, dr_error(F, L, ['''default'' statement not in switch statement']).
dr_diag(F, ownership(multi_default, _, _), where(_, line(L))) :- !, dr_error(F, L, ['multiple default labels in one switch']).
dr_diag(F, ownership(label_twice, N, _), where(_, line(L))) :- !, dr_error(F, L, ['redefinition of label ''', N, '''']).
dr_diag(F, ownership(extern_init, _, _), where(_, line(L))) :- !, dr_error(F, L, ['declaration of block scope identifier with linkage cannot have an initializer']).
dr_diag(F, ownership(register_addr, _, _), where(_, line(L))) :- !, dr_error(F, L, ['address of register variable requested']).
dr_diag(F, ownership(fn_array(A), N, _), where(_, line(L))) :- !, dr_error(F, L, ['''', N, ''' declared as array of functions of type ''', A, '''']).
dr_diag(F, ownership(fn_ret_array, A, _), where(_, line(L))) :- !, dr_error(F, L, ['function cannot return array type ''', A, '''']).
dr_diag(F, ownership(neg_array, N, _), where(_, line(L))) :- !, dr_error(F, L, ['''', N, ''' declared as an array with a negative size']).
dr_diag(F, ownership(fn_ret_fn, A, _), where(_, line(L))) :- !, dr_error(F, L, ['function cannot return function type ''', A, '''']).   % (1.6.196)
dr_diag(F, ownership(void_array, A, _), where(_, line(L))) :- !, dr_error(F, L, ['array has incomplete element type ''', A, '''']).   % its element's type as written (1.6.86)
dr_diag(F, ownership(unsized_local, _, _), where(_, line(L))) :- !, dr_error(F, L, ['definition of variable with array type needs an explicit size or an initializer']).   % (1.6.86)
dr_diag(F, ownership(vla_file(vla), _, _), where(_, line(L))) :- !, dr_error(F, L, ['variable length array declaration not allowed at file scope']).   % (1.6.90)
dr_diag(F, ownership(vla_file(vm), _, _), where(_, line(L))) :- !, dr_error(F, L, ['variably modified type declaration not allowed at file scope']).
dr_diag(F, ownership(vla_storage(static), _, _), where(_, line(L))) :- !, dr_error(F, L, ['variable length array declaration cannot have ''static'' storage duration']).
dr_diag(F, ownership(vla_storage(extern), _, _), where(_, line(L))) :- !, dr_error(F, L, ['variable length array declaration cannot have ''extern'' linkage']).
dr_diag(F, ownership(redefinition, N, _), where(_, line(L))) :- !, dr_error(F, L, ['redefinition of ''', N, '''']).
dr_diag(F, ownership(redefinition_param, N, _), where(_, line(L))) :- !, dr_dup_param(F, L, N).
%% C++ WITH NO EXCEPTIONS OR NO RTTI (1.6.214, in clang++'s words; cpp_eh_needed/1, cpp_rtti_needed/1): each was `not lowered yet:
%% throw_requires_exceptions', with no line of its own
dr_diag(F, not_lowered(W), where(_, line(L))) :- atom(W), memberchk(W-T, [throw_requires_exceptions-'cannot use \'throw\' with exceptions disabled', try_requires_exceptions-'cannot use \'try\' with exceptions disabled',
        typeid_requires_rtti-'use of typeid requires -frtti', dynamic_cast_requires_rtti-'use of dynamic_cast requires -frtti']), !, dr_error(F, L, [T]).
dr_diag(F, not_lowered(dup_param(N)), where(_, line(L))) :- !, dr_dup_param(F, L, N).
dr_diag(F, ownership(Kind, N, Form), where(Fn, line(L))) :- !, dr_kind(Kind, Text), dr_error(F, L, [Text, ' ''', N, ''' in ', Form, ' (function ', Fn, ')']).
dr_diag(F, not_lowered(neg_array(N)), where(_, line(L))) :- !, dr_error(F, L, ['''', N, ''' declared as an array with a negative size']).   % a template's instance's member array (1.6.172, cpp_instance_bounds_check/1)
dr_diag(F, not_lowered(typedef(Nm)), where(_, line(L0))) :- atom(Nm), catch('$cpp_inst_fault'(Nm, error(not_lowered(W), where(_, line(L1)))), _, fail), !,   % A USE THAT ASKS COMPLETE AN INSTANCE WHOSE BODY WAS REFUSED where a pointer named it says the refusal (1.6.172, cpp_type_named/2), at the template's member's line where the desugaring found it
    ( catch('$cpp_inst_fault_at'(Nm), _, fail), integer(L1), L1 > 0 -> L = L1 ; L = L0 ), dr_diag(F, not_lowered(W), where(file, line(L))).
dr_diag(F, not_lowered(deleted_call(K, N, Why)), where(_, line(L))) :- !, dr_deleted_text(K, N, T0),   % A CALL OF A DELETED FUNCTION (0.257), in clang's words, its reason after
    ( Why == none -> T = T0 ; atomic_list_concat([T0, ': ', Why], T) ), dr_error(F, L, [T]), ( catch(dr_gone_notes(K, F, N, Ns), _, fail) -> forall(member(n(NL, Nt), Ns), dr_note_line(F, NL, Nt)) ; true ).
dr_diag(F, not_lowered(not_constant_init), where(_, line(L))) :- !, dr_error(F, L, ['initializer element is not a compile-time constant']).   % C's static object (1.6.105, ir_gconst/3)
dr_diag(F, not_lowered(no_conversion(From, To)), where(_, line(L))) :- !, dr_error(F, L, ['no conversion from ''', From, ''' to ''', To, '''']).   % A RECORD WHERE ANOTHER TYPE IS NEEDED (0.286, ir_no_conversion/2): the program's error, no form that is not done
dr_diag(F, not_lowered(jump_bypass(goto)), where(_, line(L))) :- !, dr_error(F, L, ['cannot jump from this goto statement to its label']).   % a jump over a cleanup's or a destructor's scope (1.6.25)
dr_diag(F, not_lowered(jump_bypass(switch)), where(_, line(L))) :- !, dr_error(F, L, ['cannot jump from switch statement to this case label']).
dr_diag(F, not_lowered(jump_bypass(igoto)), where(_, line(L))) :- !, dr_error(F, L, ['cannot jump from this indirect goto statement to one of its possible targets']).   % GNU's computed goto (1.6.79)
dr_diag(F, not_lowered(unknown_types(Us)), _) :- !, nb_setval('$dr_ut_said', []),   % each name that names no type (1.6.188, ir_ut_raise/1), at its own file and line
    forall(member(u(P, Fn, L, W), Us), ( ( P == none -> F1 = F ; F1 = P ), once(dr_diag(F1, not_lowered(W), where(Fn, line(L)))) )), nb_setval('$dr_ut_said', none).
dr_diag(F, not_lowered(unknown_type(N)), where(_, line(L))) :- !, ( integer(L), L > 0, dr_ut_line(F, L, N, L1) -> true ; L1 = L ), ( catch(dr_typo_tname(F, L1, N, C, Pl), _, fail) -> dr_error(F, L1, ['unknown type name ''', N, '''; did you mean ''', C, '''?']), dr_typo_note(Pl, C) ; dr_error(F, L1, ['unknown type name ''', N, '''']) ).   % a type name that nothing declares (1.6.36, ir_unknown_types/1), at the first line from the declaration's that names it (1.6.188): a struct's member's, which the reader keeps not, as clang's
dr_diag(F, not_lowered(redefinition(N)), where(_, line(L))) :- !, dr_error(F, L, ['redefinition of ''', N, '''']).   % C++: a second definition at file scope (1.6.24)
dr_diag(F, not_lowered(redef_type(K, N, A, B)), where(_, line(L))) :- !, dr_error(F, L, [K, ' of ''', N, ''' with a different type: ''', A, ''' vs ''', B, '''']).
dr_diag(F, not_lowered(lib_object(N)), where(_, line(L))) :- !, dr_error(F, L, ['redefinition of ''', N, ''' as different kind of symbol']),
    dr_note_line(F, L, ['unguarded header; consider using #ifdef guards or #pragma once']), dr_note_line(F, L, ['previous definition is here']).   % C: an object of a library builtin's name, the builtin's place its own (1.6.196, ir_lib_object/2)
dr_diag(F, not_lowered(not_contextually_bool(T)), where(_, line(L))) :- !, dr_error(F, L, ['value of type ''', T, ''' is not contextually convertible to ''bool''']).   % C++: a condition over a plain struct (1.6.22, cpp_cond_bool/2)
dr_diag(F, not_lowered(unary_operand(T)), where(_, line(L))) :- !, dr_error(F, L, ['invalid argument type ''', T, ''' to unary expression']).   % a unary `-' or `~' over a record, in clang's words (0.286), and `-', `+' or `~' over a pointer and `~' over a floating value (1.6.1, ir_unary_operand/3)
dr_diag(F, not_lowered(binary_operands(A, B0)), where(_, line(L))) :- !, dr_second_aka(A, B0, B), dr_error(F, L, ['invalid operands to binary expression (''', A, ''' and ''', B, ''')']).   % THE OPERANDS THAT AN OPERATOR DOES NOT TAKE (1.6.1, ir_binary_operands/5), in clang's words
dr_diag(F, not_lowered(scalar_required(A)), where(_, line(L))) :- !, dr_error(F, L, ['used type ''', A, ''' where arithmetic or pointer type is required']).   % a record as the condition of `?:' (1.6.1, ir_scalar_expr/2)
dr_diag(F, not_lowered(scalar_statement(A)), where(_, line(L))) :- !, dr_error(F, L, ['statement requires expression of scalar type (''', A, ''' invalid)']).   % a record as the condition of if, while, do or for (1.6.1)
dr_diag(F, not_lowered(const_var(N, A)), where(_, line(L))) :- !, dr_error(F, L, ['cannot assign to variable ''', N, ''' with const-qualified type ''', A, '''']).   % C: a const place, in clang's words (1.6.22, ir_c_const_place/2)
dr_diag(F, not_lowered(const_member(M, A)), where(_, line(L))) :- !, dr_error(F, L, ['cannot assign to non-static data member ''', M, ''' with const-qualified type ''', A, '''']).
dr_diag(F, not_lowered(const_method_member(M)), where(_, line(L))) :- !, dr_error(F, L, ['cannot assign to non-static data member within const member function ''', M, '''']).   % C++: a const member function's write of a member (1.6.24)
dr_diag(F, not_lowered(const_data_member(Pl, [f(M, Nd)|_])), where(_, line(L))) :- !, ( Pl = variable(N) -> Ps = ['variable ''', N, ''''] ; Pl = member(N) -> Ps = ['non-static data member ''', N, ''''] ; Ps = [lvalue] ), ( Nd == nested -> NW = 'nested ' ; NW = '' ),
    append(['cannot assign to '|Ps], [' with ', NW, 'const-qualified data member ''', M, ''''], Ws), dr_error(F, L, Ws).
dr_diag(F, not_lowered(read_only), where(_, line(L))) :- !, dr_error(F, L, ['read-only variable is not assignable']).
dr_diag(F, not_lowered(member_not_constructed(_, C, _)), where(_, line(L))) :- atom(C), \+ sub_atom(C, _, _, _, '.'), !, dr_error(F, L, ['no matching constructor for initialization of ''', C, '''']).   % C++: a member's initializer that no constructor takes, in clang++'s words (1.6.22); an instance's or a keyed class's name keeps the term
dr_diag(F, not_lowered(lvalue_cast), where(_, line(L))) :- !, dr_error(F, L, ['assignment to cast is illegal, lvalue casts are not supported']).   % C: a cast as the left operand (1.6.22), clang's own words for it
dr_diag(F, not_lowered(W0), where(_, line(L))) :- ( W0 = member_ambiguous_types(N, Xs) ; W0 = member_ambiguous_objects(N, X0, _), Xs = [X0] ), !, dr_value_text(W0, Ps), dr_error(F, L, Ps),
    forall(member(X, Xs), ( catch(dr_member_line(F, X, N, PL), _, fail) -> dr_note_line(F, PL, ['member found by ambiguous name lookup']) ; true )).
dr_diag(F, not_lowered(W0), where(_, line(L))) :- ( W0 = base_barred(Acc, _, _, X, Y) ; W0 = base_down_barred(Acc, _, _, X, Y) ), !, dr_value_text(W0, Ps), dr_error(F, L, Ps), ( catch(dr_base_spec(F, X, Y, PL, Im), _, fail) -> atomic_list_concat([Im, 'declared ', Acc, ' here'], W), dr_note_line(F, PL, [W]) ; true ).
dr_diag(F, not_lowered(with_notes(W, Ns)), Where) :- !, ( member(n(P9, ['passing argument to parameter'|_]), Ns) -> true ; member(n(P9, ['passing argument to parameter here']), Ns) -> true ; P9 = none ), nb_setval('$dr_wr_place', P9), dr_diag(F, not_lowered(W), Where), nb_setval('$dr_wr_place', none), ( Where = where(_, line(L)) -> true ; L = 0 ), ( dr_ref_text(W, M), L \== 0, dr_ref_noted(M, L) -> true ; ( catch(dr_wr_notes(Ns, F, L, Ns1), _, fail) -> true ; Ns1 = Ns ), dr_eval_notes(Ns1, F) ).   % an error's own notes, n(Line, Words) each (1.6.196)
dr_diag(F, not_lowered(nonliteral_type(A)), where(_, line(L))) :- !, dr_error(F, L, ['constexpr variable cannot have non-literal type ''', A, '''']).   % 1.6.196, cpp_literal_fault/3
dr_diag(F, not_lowered(constexpr_ub(N, U, [at(SL)|Fs])), where(_, line(L))) :- !, dr_error(F, L, ['constexpr variable ''', N, ''' must be initialized by a constant expression']), dr_eval_notes(U, [at(SL)|Fs], F, L, Ns), forall(member(n(_, NL, Nt), Ns), dr_note_line(F, NL, Nt)).   % (1.6.196, cpp_ub_watched/4)
dr_diag(F, not_lowered(constexpr_not_constant(N)), where(_, line(L))) :- !, dr_error(F, L, ['constexpr variable ''', N, ''' must be initialized by a constant expression']).   % C++: a constexpr variable whose fold met a call of a function that is not constexpr (1.6.22, cpp_constexpr_folds/4)
dr_diag(F, not_lowered(not_assignable), where(_, line(L))) :- !, dr_error(F, L, ['expression is not assignable']).   % C: an assignment to a comma, a conditional, an assignment or a step, and a step of one (1.6.13, ir_c_assignable/1)
dr_diag(F, not_lowered(address_of_rvalue(A)), where(_, line(L))) :- !, dr_error(F, L, ['cannot take the address of an rvalue of type ''', A, '''']).   % ... and its address, which the check refuses (1.6.13, ck_expr/3)
dr_diag(F, not_lowered(step_record(Op, A)), where(_, line(L))) :- !, ( Op == add -> W = increment ; W = decrement ), dr_error(F, L, ['cannot ', W, ' value of type ''', A, '''']).   % `++' or `--' over a record (1.6.1)
dr_diag(F, not_lowered(incompatible_pointers(A, B)), where(_, line(L))) :- !, dr_error(F, L, ['''', A, ''' and ''', B, ''' are not pointers to compatible types']).   % two pointers subtracted whose targets differ (1.6.1)
%% AN INITIALIZER THAT GIVES MORE THAN ITS OBJECT HOLDS (0.302, ir_init_refuse/1), in clang's words: a C program's warnings
%% and a C++ program's errors, and the text of C++'s literal its own
dr_diag(F, not_lowered(gnu_range_effects), where(_, line(L))) :- !, dr_error(F, L, ['cannot compile this GNU array range designator extension yet']).   % 1.6.115, ir_io_ranges/3
dr_diag(F, not_lowered(excess_elements(K)), where(_, line(L))) :- !, dr_error(F, L, ['excess elements in ', K, ' initializer']).
dr_diag(F, not_lowered(excess_at(K, D, R)), where(_, line(L))) :- !, ( catch(dr_excess_line(F, L, D, R, error, L1), _, fail) -> true ; L1 = L ), dr_error(F, L1, ['excess elements in ', K, ' initializer']).   % ... at the excess item's line (1.6.157, dr_excess_line/5)
dr_diag(F, not_lowered(string_too_long), where(_, line(L))) :- !, dr_error(F, L, ['initializer-string for char array is too long']).
dr_diag(F, not_lowered(string_too_long(K, N)), where(_, line(L))) :- !,
    dr_error(F, L, ['initializer-string for char array is too long, array size is ', K, ' but initializer has size ', N, ' (including the null terminating character)']).
dr_diag(F, not_lowered(designator_bounds(K, N)), where(_, line(L))) :- !, dr_error(F, L, ['array designator index (', K, ') exceeds array bounds (', N, ')']).
dr_diag(F, not_lowered(designator_negative(K)), where(_, line(L))) :- !, dr_error(F, L, ['array designator value ''', K, ''' is negative']).
%% A CALL OF ANOTHER COUNT OF ARGUMENTS THAN ITS PROTOTYPE'S (0.302, ir_arg_count/4), and an integer and a pointer converted as if
%% by assignment (ir_int_ptr_check/4), in clang's words; C++'s call that no overload fits (cpp_call/4)
dr_diag(F, not_lowered(instance_refused(I, W0)), Where) :- atom(I), dr_inner_worded(W0, W), !, dr_diag(F, not_lowered(W), Where).   % AN INSTANCE'S REFUSAL IN THE BODY'S WORDS (1.6.22), where the body's refusal has words of its own
dr_diag(F, not_lowered(dep_unfound(N, L)), _) :- integer(L), L > 0, dr_value_text(dep_unfound(N, L), Ps), !, dr_error(F, L, Ps).   % ... a template's dependent call at its own line (1.6.71)
dr_diag(F, not_lowered(undeclared_call(N)), where(_, line(L))) :- atom(N), dr_lib_fn(N, Ty, H), !,   % A LIBRARY FUNCTION THAT NOTHING DECLARES, in clang's words and its note of the header (1.6.24, dr_lib_fn/3)
    ccl_implicit_tail(Tl), dr_error(F, L, ['call to undeclared library function ''', N, ''' with type ', Ty, Tl]),
    dr_place(F, L), write(': note: include the header <'), write(H), write('> or explicitly provide a declaration for '''), write(N), write(''''), nl.
dr_diag(F, not_lowered(error_attr_call(N, M)), where(_, line(L))) :- !, dr_error(F, L, ['call to ''', N, ''' declared with ''error'' attribute: ', M]).   % GCC's error (1.6.29)
dr_diag(F, not_lowered(unavailable(N, M, DL)), where(_, line(L))) :- !,   % a call of a function marked unavailable, in clang's words (1.6.25)
    ( M == none -> Ps = ['''', N, ''' is unavailable'] ; Ps = ['''', N, ''' is unavailable: ', M] ), dr_error(F, L, Ps),
    ( integer(DL), DL > 0 -> write(F), write(':'), write(DL), write(': note: '''), write(N), write(''' has been explicitly marked unavailable here'), nl ; true ).
%% a record that is declared only where its definition is wanted, with clang's note of the declaration (1.6.196, ir_inc_node/2)
dr_diag(F, not_lowered(incomplete_use(U, n(A, K, Tag))), where(_, line(L))) :- !, dr_inc_words(U, A, Ps), dr_error(F, L, Ps), ( ccl_lang(cpp) -> KT = Tag ; atomic_list_concat([K, ' ', Tag], KT) ),
    ( U = result(Fn), catch(dr_fn_decl_line(F, Fn, FL), _, fail) -> dr_note_line(F, FL, ['\'', Fn, '\' declared here']) ; true ),
    ( member(K1, [K, struct, class, union]), catch(dr_tag_line(F, K1, Tag, TL), _, fail) -> dr_note_line(F, TL, ['forward declaration of \'', KT, '\'']) ; true ).
dr_diag(F, not_lowered(generic_dup(S2, S1)), where(_, line(L))) :- !, dr_error(F, L, ['type ''', S2, ''' in generic association compatible with previously specified type ''', S1, '''']),   % _Generic's two compatible types and clang's note (1.6.112)
    dr_place(F, L), write(': note: compatible type '''), write(S1), write(''' specified here'), nl.
dr_diag(F, not_lowered(ref_member_temp_at(N, CL)), _) :- integer(CL), dr_value_text(ref_member_temp(N), Ps), !, dr_error(F, CL, Ps).   % at the class's line, its implicit constructor's (1.6.134, cpp_default_ctor_fault/3)
dr_diag(F, not_lowered(undeclared_star(N)), where(_, line(L))) :- !, ( catch(dr_typo_use(F, L, N, C, Pl), _, fail) -> dr_error(F, L, ['use of undeclared identifier ''', N, '''; did you mean ''', C, '''?']), ( Pl = td(Pl1) -> true ; Pl1 = Pl ), dr_typo_note(Pl1, C) ; dr_error(F, L, ['use of undeclared identifier ''', N, '''']) ), dr_error(F, L, ['expected expression']), catch(dr_alignof_star(F, L, N), _, true).   % `sizeof(N *)' (1.6.183, ir_undeclared_tname/2)
dr_diag(F, not_lowered(undeclared_use(N)), where(Fn, line(L))) :- catch(dr_typo_use(F, L, N, C, Pl), _, fail), !, ( Pl = td(Pl1) -> Hd = 'unknown type name ''' ; Pl1 = Pl, Hd = 'use of undeclared identifier ''' ), dr_error(F, L, [Hd, N, '''; did you mean ''', C, '''?']), dr_undeclared_notes(F, L, N), dr_typo_note(Pl1, C), ( Fn \== file -> catch(dr_alignof_after(F, L, N, ')'), _, true) ; true ).   % ... and clang's correction of its spelling (1.6.196)
dr_diag(F, not_lowered(W), where(Fn, line(L))) :- dr_call_text(W, Ps), !, dr_error(F, L, Ps), ( W = undeclared_use(N0) -> dr_undeclared_notes(F, L, N0) ; true ), ( W = undeclared_call(N) -> ( catch(dr_typo_call(F, L, N), _, true) -> true ; true ) ; W = undeclared_use(N), \+ ccl_lang(cpp), Fn \== file -> catch(dr_alignof_after(F, L, N, ')'), _, true) ; true ).   % ... in a function: a file's own is the read's note (1.6.185)
dr_diag(F, not_lowered(enumerator_not_constant(M)), where(_, line(L))) :- integer(L), catch(dr_enum_value_line(F, M, L, L2), _, fail), !, dr_error(F, L2, ['expression is not an integral constant expression']), dr_refusal_notes('expression is not an integral constant expression', F, L2).
dr_diag(F, not_lowered(targ_not_constant), where(_, line(L))) :- !, dr_value_text(targ_not_constant, Ps), dr_error(F, L, Ps), Ps = [M], dr_refusal_notes(M, F, L).   % a template's argument (1.6.196)
dr_diag(F, not_lowered(targ_kind(K, P, N)), where(_, line(L))) :- !, dr_value_text(targ_kind(K, P, N), Ps), dr_error(F, L, Ps), ( ( N = in(_, _, PL), integer(PL), PL > 0 -> true ; catch(dr_tparam_line(F, N, P, PL), _, fail) ) -> dr_note_line(F, PL, ['template parameter is declared here']) ; true ).   % (1.6.196)
dr_diag(F, not_lowered(targ_count(K, in(Wh, N, PL))), where(_, line(L))) :- !, dr_value_text(targ_count(K, in(Wh, N, PL)), Ps), dr_error(F, L, Ps), ( integer(PL), PL > 0 -> dr_note_line(F, PL, ['template is declared here']) ; true ).
dr_diag(F, not_lowered(targ_count(K, N)), where(_, line(L))) :- !, dr_value_text(targ_count(K, N), Ps), dr_error(F, L, Ps), ( catch(dr_tmpl_line(F, N, PL), _, fail) -> dr_note_line(F, PL, ['template is declared here']) ; true ).
dr_diag(F, not_lowered(targ_conversion(T, K, P, N)), where(_, line(L))) :- !, dr_value_text(targ_conversion(T, K, P, N), Ps), dr_error(F, L, Ps), ( ( N = in(_, _, PL), integer(PL), PL > 0 -> true ; catch(dr_tparam_line(F, N, P, PL), _, fail) ) -> dr_note_line(F, PL, ['template parameter is declared here']) ; true ).
dr_diag(F, not_lowered(case_nonconst), where(_, line(L))) :- !, dr_value_text(case_nonconst, [M]), dr_error(F, L, [M]), dr_refusal_notes(M, F, L).   % C's too (1.6.196, ccl_c_const_note/3)
dr_diag(F, not_lowered(case_nonconst_cpp), where(_, line(L))) :- !, dr_error(F, L, ['case value is not a constant expression']), dr_refusal_notes('case value is not a constant expression', F, L).   % ... and a case's (1.6.196)   % C++'s enumerator that is no constant, at its value's line (1.6.94)
dr_diag(F, not_lowered(narrow_enum(W)), where(_, line(L))) :- !, dr_value_text(W, Ps), dr_error(F, L, Ps).   % an enumeration's, which clang++ gives no note (1.6.196)
dr_diag(F, not_lowered(W), where(_, line(L))) :- functor(W, N, _), memberchk(N, [narrow_type, narrow_nonconst, narrow_const]), dr_value_text(W, Ps), !, dr_error(F, L, Ps),   % a narrowing's note, clang++'s (1.6.122)
    dr_place(F, L), write(': note: insert an explicit cast to silence this issue'), nl.
dr_diag(F, not_lowered(W), where(_, line(L))) :- W = aligned_unavailable(_, _), dr_value_text(W, Ps), !, dr_error(F, L, Ps),   % ... and an over-aligned new's note, clang++'s (1.6.165)
    dr_place(F, L), write(': note: if you supply your own aligned allocation functions, use -faligned-allocation to silence this diagnostic'), nl.
dr_diag(F, not_lowered(W), where(_, line(L))) :- dr_value_text(W, Ps), !, dr_error(F, L, Ps).   % A VOID VALUE AND THE OPERANDS BESIDE IT (1.6.14, dr_value_text/2)
dr_diag(F, not_lowered(ptr_conversion(K, Site, A, B0)), where(_, line(L))) :- !, ( B0 = amp(B) -> dr_int_conv_site(Site, A, B, Ps0), append(Ps0, ['; remove &'], Ps) ; B = B0, dr_int_conv_site(Site, A, B, Ps) ),   % `n = &n' (1.6.196)
    ( K == function -> W = 'incompatible function pointer types ', Fl = ' [-Wincompatible-function-pointer-types]' ; W = 'incompatible pointer types ', Fl = ' [-Wincompatible-pointer-types]' ), append([W|Ps], [Fl], Ps1), dr_error(F, L, Ps1).   % C: pointers of incompatible types, in clang's words (1.6.23, ir_ptr_clash/4), with clang's flag of an error that a warning's group makes (1.6.104)
dr_diag(F, not_lowered(no_viable_assign(Op)), where(_, line(L))) :- !, dr_error(F, L, ['no viable overloaded ''', Op, '''']).   % C++: an assignment over a class that no operator= takes (1.6.24)
dr_diag(F, not_lowered(block_conversion(S, A, B)), where(_, line(L))) :- !, dr_int_conv_site(S, A, B, Ps), dr_error(F, L, ['invalid block pointer conversion '|Ps]).   % C: an integer for a block (1.6.214)
dr_diag(F, not_lowered(site_conversion(S, A, B, H)), where(_, line(L))) :- !, dr_site_words(S, A, B, Ps0), dr_hint(H, HT), append(Ps0, HT, Ps), dr_error(F, L, Ps).   % C: a value of another type at a site, in clang's words (1.6.26)
dr_diag(F, not_lowered(incompatible_ptr_assign(A, B)), where(_, line(L))) :- !, dr_error(F, L, ['incompatible pointer types assigning to ''', A, ''' from ''', B, '''']).   % C++: a pointer to another type (1.6.28)
dr_diag(F, not_lowered(assign_discards(A, B)), where(_, line(L))) :- !, dr_error(F, L, ['assigning to ''', A, ''' from ''', B, ''' discards qualifiers']).   % C++: a pointer that drops a qualifier (1.6.64)
dr_diag(F, not_lowered(assign_nested_discards(A, B)), where(_, line(L))) :- !, dr_error(F, L, ['assigning to ''', A, ''' from ''', B, ''' discards qualifiers in nested pointer types']).   % ... at a nested level (1.6.64)
dr_diag(F, not_lowered(incompatible_assign(A, B)), where(_, line(L))) :- !, dr_site_head(assigning, A, _, B, P), dr_error(F, L, P).   % C++: an array or a function for an integer (1.6.24)
dr_diag(F, not_lowered(init_mismatch(A, Cat, B)), where(_, line(L))) :- !, dr_site_head(initializing, A, Cat, B, P), dr_error(F, L, P).
dr_diag(F, not_lowered(member_init_mismatch(A, Cat, B)), where(_, line(L))) :- !, dr_site_head(member_init, A, Cat, B, P), dr_error(F, L, P).
dr_diag(F, not_lowered(elem_mismatch(A, Cat, B)), where(_, line(L))) :- !, dr_site_head(element, A, Cat, B, P), dr_error(F, L, P).   % an array's item (1.6.74)   % C++ (1.6.29)
dr_diag(F, not_lowered(value_mismatch(A, Cat, B)), where(_, line(L))) :- !, dr_site_head(value, A, Cat, B, P), dr_error(F, L, P).   % `x = {v}' over a scalar x, C++'s T{v} (1.6.196)
dr_diag(F, not_lowered(return_mismatch(A, Cat, B)), where(_, line(L))) :- !, dr_site_head(returning, A, Cat, B, P), dr_error(F, L, P).
dr_diag(F, not_lowered(fn_mismatch(S, A, Cat, B, D)), where(_, line(L))) :- !, dr_site_head(S, A, Cat, B, P0), ( D == '' -> P = P0 ; append(P0, [': ', D], P) ), dr_error(F, L, P).   % C++: a function of another type for a pointer to a function, its detail (1.6.73)
dr_diag(F, not_lowered(nx_mismatch(S, A, Cat, B)), where(_, line(L))) :- !, dr_site_head(S, A, Cat, B, P0), append(P0, [': different exception specifications'], P), dr_error(F, L, P).   % C++: a function with no noexcept for a pointer to one (1.6.66)
dr_diag(F, not_lowered(assign_void_fn(A, B)), where(_, line(L))) :- !, dr_error(F, L, ['assigning to ''', A, ''' from ''', B, ''' converts between void pointer and function pointer']).   % C++: a void pointer for a pointer to a function (1.6.66)
dr_diag(F, not_lowered(int_conversion_amp(Dir, Site, A, B)), where(_, line(L))) :- !,   % C++: an lvalue whose address is the place's type, named (1.6.24)
    ( Dir == ptr_int -> K = 'incompatible pointer to integer conversion ' ; K = 'incompatible integer to pointer conversion ' ),
    dr_int_conv_site(Site, A, B, Ps), append([K|Ps], ['; take the address with &'], Ps1), dr_error(F, L, Ps1).
dr_diag(F, not_lowered(c_int_conversion(Dir, Site, A, B, H)), where(_, line(L))) :- !,   % C's, its hint and its flag (1.6.77)
    ( Dir == ptr_int -> K = 'incompatible pointer to integer conversion ' ; K = 'incompatible integer to pointer conversion ' ),
    dr_hint(H, HT),
    dr_int_conv_site(Site, A, B, Ps), append([[K|Ps], HT, [' [-Wint-conversion]']], Ps1), dr_error(F, L, Ps1).
dr_diag(F, not_lowered(int_conversion(Dir, Site, A, B)), where(_, line(L))) :- !,
    ( Dir == ptr_int -> K = 'incompatible pointer to integer conversion ' ; K = 'incompatible integer to pointer conversion ' ),
    dr_int_conv_site(Site, A, B, Ps), dr_error(F, L, [K|Ps]).
dr_diag(F, not_lowered(What), where(Fn, line(L))) :- !, dr_error(F, L, ['not lowered yet: ', What, ' (function ', Fn, ')']).
dr_diag(F, compile_failed(Msg), _) :- !, dr_error(F, 0, ['LLVM: ', Msg]).
dr_diag(_, target_not_done(T), _) :- !, dr_error(cicilang, 0, ['not lowered yet: the target \'', T, '\'']).
dr_diag(_, unknown_target(T), _) :- !, write('error: unknown target triple \''), write(T), write('\''), nl, dr_error_silent.   % clang's cc1, with no name before it (1.6.214)
dr_diag(F, vmin_not_allowed(A, B), _) :- !, dr_error(F, 0, ['invalid argument \'', A, '\' not allowed with \'', B, '\'']).   % two platforms' version flags (1.6.174, dr_deploy/4)
dr_diag(F, vmin_invalid(A), _) :- !, dr_error(F, 0, ['invalid version number in \'', A, '\'']).
dr_diag(F, tos_with(A, B), _) :- !, dr_error(F, 0, ['cannot specify \'', A, '\' along with \'', B, '\'']).   % -mtargetos= beside a triple or a version flag (1.6.174, dr_deploy_tos/5)
dr_diag(F, tos_os(O, A), _) :- !, dr_error(F, 0, ['invalid OS value \'', O, '\' in \'', A, '\'']).
dr_diag(F, env_conflict(A, B), _) :- !, dr_error(F, 0, ['conflicting deployment targets, both \'', A, '\' and \'', B, '\' are present in environment']).
dr_diag(F, vmin_missing(A), _) :- !, dr_error(F, 0, ['missing version number in \'', A, '\'']).
dr_diag(F, flag_not_done(O, W), _) :- !, dr_error(F, 0, ['not lowered yet: ', O, ', ', W]).   % a flag that changes the program and is not done (1.6.214, dr_fflag_words/1)
dr_diag(F, invalid_value(V, O), _) :- !, dr_error(F, 0, ['invalid value \'', V, '\' in \'', O, '\'']).
dr_diag(F, unknown_flag(O, none), _) :- !, dr_error(F, 0, ['unknown argument: \'', O, '\'']).
dr_diag(F, unknown_flag(O, N), _) :- !, dr_error(F, 0, ['unknown argument \'', O, '\'; did you mean \'', N, '\'?']).
dr_diag(F, unsupported_option(O, T), _) :- !, dr_error(F, 0, ['unsupported option \'', O, '\' for target \'', T, '\'']).
dr_diag(F, invalid_arch(A), _) :- !, dr_error(F, 0, ['invalid arch name \'-arch ', A, '\'']).   % -arch (1.6.186, dr_arch_opts/2)
dr_diag(F, arch_not_lowered(A), _) :- !, dr_error(F, 0, ['not lowered yet: -arch ', A, ', a 32-bit architecture']).
dr_diag(F, arch_universal, _) :- !, dr_error(F, 0, ['not lowered yet: two -arch flags, a universal binary']).
dr_diag(F, rtlib_invalid(Sp), _) :- !, dr_error(F, 0, ['invalid runtime library name in argument \'', Sp, '\'']).   % (1.6.185, dr_rtlib_flags/1)
dr_diag(F, rtlib_platform(V, P), _) :- !, dr_error(F, 0, ['unsupported runtime library \'', V, '\' for platform \'', P, '\'']).   % a CPU flag, in clang's words (1.6.48)
dr_diag(F, unknown_cpu(N, L), _) :- !, ( dr_error(F, 0, ['unknown target CPU \'', N, '\'']) -> true ; true ), write(F), write(': note: valid target CPU values are: '), write(L), nl.   % clang's two lines (1.6.126)
dr_diag(F, arm_neon_modifier, _) :- !, dr_error(F, 0, ['[no]neon is not accepted as modifier, please use [no]simd instead']).   % (1.6.214)
dr_diag(F, unsupported_argument(A, O, T), _) :- !, dr_error(F, 0, ['unsupported argument \'', A, '\' to option \'', O, '\' for target \'', T, '\'']).
dr_diag(F, unsupported_argument(A, O), _) :- !, dr_error(F, 0, ['unsupported argument \'', A, '\' to option \'', O, '\'']).
dr_diag(F, no_embedded_llvm, _) :- !, dr_error(F, 0, ['the embedded LLVM is not built: LLVM=... sh module/build-llvm.sh']).
dr_diag(F, cocolog_error(Msg), _) :- !, dr_error(F, 0, ['LLVM: ', Msg]).            % the embedded LLVM's refusal
dr_diag(F, link_failed(Msg), _) :- !, dr_link_lines(Msg, Ls), ( Ls = [L1|Rest] -> true ; L1 = Msg, Rest = [] ), dr_error(F, 0, ['link: ', L1]), dr_link_notes(F, Rest).
dr_diag(F, E, W) :- dr_error(F, 0, [E, ' ', W]).
%% the #include lines down to an own header that the preprocessor's run stopped in (1.6.170, pp_own_stop/1): clang's `In file
%% included from a.c:1:' before the header's error, where the driver has no unit to read the chains of (dr_note_includes/2)
dr_own_chain(H) :- ( nb_current('$pp_err_chain', c(H0, Ch)), H0 == H, Ch \== [], \+ ( nb_current('$dr_inc_chains', Cs), memberchk(H-_, Cs) ) -> nb_setval('$dr_inc_chains', [H-Ch]) ; true ).
%% the head of the words of a site where a value does not convert, written once (1.6.66): an assignment's, an initializer's, a
%% member's initializer's and a return's, which the words of a function with no noexcept for a pointer to one extend
dr_site_head(assigning, A, _, B, ['assigning to ''', A, ''' from incompatible type ''', B, '''']).
dr_site_head(initializing, A, Cat, B, ['cannot initialize a variable of type ''', A, ''' with an ', Cat, ' of type ''', B, '''']).
dr_site_head(member_init, A, Cat, B, ['cannot initialize a member subobject of type ''', A, ''' with an ', Cat, ' of type ''', B, '''']).
dr_site_head(returning, A, Cat, B, ['cannot initialize return object of type ''', A, ''' with an ', Cat, ' of type ''', B, '''']).
dr_site_head(element, A, Cat, B, ['cannot initialize an array element of type ''', A, ''' with an ', Cat, ' of type ''', B, '''']).   % an array's item (1.6.74)
dr_site_head(value, A, Cat, B, ['cannot initialize a value of type ''', A, ''' with an ', Cat, ' of type ''', B, '''']).
dr_site_head(passing, A, Cat, B, ['cannot initialize a parameter of type ''', A, ''' with an ', Cat, ' of type ''', B, '''']).   % a member's argument (1.6.73)
%% the refusal inside an instance's (1.6.22): `template <class T0> T0 mk() { return T0(f()); }' called as `mk<M>()' was `not lowered
%% yet: instance_refused('mk.M', void_cast_class(functional, 'M'))', where clang++ gives the body's words, `no matching conversion for
%% functional-style cast from 'void' to 'M'', at the template's line, which the refusal names already
dr_inner_worded(instance_refused(_, W), X) :- !, dr_inner_worded(W, X).
dr_inner_worded(with_notes(W, Ns), with_notes(X, Ns)) :- !, dr_inner_worded(W, X).   % with its notes (1.6.196)
dr_inner_worded(W, W) :- ( dr_call_text(W, _) ; dr_value_text(W, _) ), !.
dr_inner_worded(W, W) :- dr_site_word(W), !.   % ... and a site's, which dr_diag/3 words by its own clauses (1.6.67): a function template's instance of the program's
%% the words of a site -- an initialization, an assignment, a return, a member's initializer -- that dr_diag/3 says by
%% clauses of their own; the desugaring asks them only in the program's code (cpp_int_ptr_check/3), so their line is the
%% program's (1.6.67, cpp_call/4's deduced instance)
dr_site_word(W) :- ( compound(W) -> functor(W, N, A) ; atom(W), N = W, A = 0 ), memberchk(N/A, [incompatible_ptr_assign/2, assign_discards/2, assign_nested_discards/2, incompatible_assign/2, init_mismatch/3, member_init_mismatch/3, elem_mismatch/3, value_mismatch/3, return_mismatch/3, nx_mismatch/4, fn_mismatch/5, assign_void_fn/2, binary_operands/2, incompatible_pointers/2, ptr_int_compare/2, ptr_zero_order/2, distinct_ptr_compare/2, void_ptr_arith/0, void_ptrs_arith/0, fn_ptr_arith/1, const_var/2, read_only/0, const_this/2, const_this_as/2, narrow_type/2, narrow_nonconst/2, narrow_const/2]), !.   % a const object's non-const member at its line in a function template's instance (1.6.83); a braced list's narrowing (1.6.156)
%% what clang says of a call that chooses a deleted function (0.257, cpp_deleted_call/3, cpp_deleted_member_check/4,
%% cpp_deleted_ctor_check/2, cpp_deleted_operator/3): the function by its own name, a class as clang spells it
dr_deleted_text(function, N, T) :- !, dr_short_name(N, S), atomic_list_concat(['call to deleted function \'', S, '\''], T).
dr_deleted_text(member, N, T) :- !, dr_short_name(N, S), atomic_list_concat(['call to deleted member function \'', S, '\''], T).
dr_deleted_text(operator(Op), _, T) :- !, atomic_list_concat(['overload resolution selected deleted operator \'', Op, '\''], T).
dr_deleted_text(ctor, C, T) :- !, dr_class_spelled(C, S), atomic_list_concat(['call to deleted constructor of \'', S, '\''], T).
dr_deleted_text(implicit_copy, C, T) :- !, dr_class_spelled(C, S), atomic_list_concat(['call to implicitly-deleted copy constructor of \'', S, '\''], T).
dr_deleted_text(implicit_default, C, T) :- !, dr_class_spelled(C, S), atomic_list_concat(['call to implicitly-deleted default constructor of \'', S, '\''], T).   % a default constructor that a part deletes (1.6.55, cpp_default_fault/2)
dr_deleted_text(implicit_assign, C, T) :- dr_class_spelled(C, S), atomic_list_concat(['object of type \'', S, '\' cannot be assigned because its copy assignment operator is implicitly deleted'], T).
dr_short_name(N, S) :- atom(N), atomic_list_concat(Ps, '.', N), last(Ps, S0), S0 \== '', !, S = S0.
dr_short_name(N, N).
%% clang's words for a call's count of arguments (Sema's ConvertArgumentsForCall; 0.302), as the parts dr_error/3 writes
dr_call_text(too_many_args(N, M), ['too many arguments to function call, expected ', N, ', have ', M]).
dr_call_text(too_many_args_one(P, M), ['too many arguments to function call, expected single argument ''', P, ''', have ', M, ' arguments']).
dr_call_text(too_many_args_at_most(N, M), ['too many arguments to function call, expected at most ', N, ', have ', M]).   % C++'s defaults (1.6.26)
dr_call_text(too_many_args_at_most_one(P, M), ['too many arguments to function call, expected at most single argument ''', P, ''', have ', M, ' arguments']).
dr_call_text(too_few_args(N, M), ['too few arguments to function call, expected ', N, ', have ', M]).
dr_call_text(too_few_args_one(P), ['too few arguments to function call, single argument ''', P, ''' was not specified']).
dr_call_text(too_few_args_at_least(N, M), ['too few arguments to function call, expected at least ', N, ', have ', M]).
dr_call_text(too_few_args_at_least_one(P), ['too few arguments to function call, at least argument ''', P, ''' must be specified']).
dr_call_text(knr_arg_count(many, Fn), ['too many arguments in call to ''', Fn, '''']).
dr_call_text(knr_arg_count(few, Fn), ['too few arguments in call to ''', Fn, '''']).
dr_call_text(no_matching_call(Fn), ['no matching function for call to ''', S, '''']) :- dr_short_name(Fn, S).
dr_call_text(ambiguous_operator(Op, A, B), ['use of overloaded operator ''', Op, ''' is ambiguous (with operand types ''', A, ''' and ''', B, ''')']).   % 1.6.196, cpp_builtin_beats/6
dr_call_text(ambiguous_call(Fn), ['call to ''', S, ''' is ambiguous']) :- dr_short_name(Fn, S).   % two overloads of one key, the ellipsis's and the other's (1.6.38, cpp_free_call_/5)
dr_call_text(undeclared_call(N), ['call to undeclared function ''', N, '''', Tl]) :- ccl_implicit_tail(Tl).   % a name that nothing declares, in C (1.1.2, ir_undeclared/1)
dr_call_text(undeclared_gcall(N), Ps) :- dr_call_text(undeclared_call(N), Ps).   % a file's initializer's, a library function's too (1.6.204)
dr_call_text(undeclared_use(N), ['use of undeclared identifier ''', N, '''']).
dr_call_text(builtin_target(_), ['builtin is not supported on this target']).   % clang's CPU builtins (1.6.96, ir_cpu_supports/3)
dr_call_text(cpu_name(_), ['invalid cpu name for builtin']).
dr_call_text(not_string_literal(_), ['expression is not a string literal']).
dr_call_text(generic_none(T), ['controlling expression type ''', T, ''' not compatible with any generic association type']).   % _Generic's type that no association takes (1.6.112)
dr_call_text(unknown_builtin(N), ['use of unknown builtin ''', N, ''' [-Wimplicit-function-declaration]']).   % a `__builtin_' name that clang does not know, in C (1.6.96)
dr_call_text(cleanup_not_single(F), ['''cleanup'' argument ''', F, ''' is not a single function']).   % C++'s overloads named by a cleanup (1.6.8, cpp_cleanup_single/2)
dr_call_text(builtin_value(_), ['builtin functions must be directly called']).   % a trap or __builtin_unreachable taken as a value (1.6.10, ir_undeclared/1)
dr_call_text(verbose_trap_arg(string), ['argument to __builtin_verbose_trap must be a pointer to a constant string']).   % (1.6.10, ir_trap_strings/2, ir_trap_no_string/1)
dr_call_text(verbose_trap_arg(dollar), ['argument to __builtin_verbose_trap must not contain $']).
%% CLANG'S WORDS FOR A VOID VALUE (1.6.14; ir_void_check/3 and its kin in library/ccl_ir.pl), C's by the place and C++'s by
%% the object, and for the operands beside it: a switch's, a subscript's, an indirection's
dr_value_text(using_conflict, ['declaration conflicts with target of using declaration already in scope']).   % (1.6.196, cpp_math_target/3)
dr_value_text(tls_target, ['thread-local storage is not supported for the current target']).   % (1.6.196, ir_tls_target/1)
dr_value_text(static_local(N, K, C), ['static data member ''', N, ''' not allowed in local ', K, ' ''', C, '''']).   % (1.6.196)
dr_value_text(static_unnamed(N, K), ['static data member ''', N, ''' not allowed in anonymous ', K]).
dr_value_text(abstract_param(C), ['parameter type ''', S, ''' is an abstract class']) :- dr_class_spelled(C, S).   % (1.6.78)
dr_value_text(ret_only(_), ['functions that differ only in their return type cannot be overloaded']).
%% A USER-DEFINED LITERAL THAT NO LITERAL OPERATOR TAKES (1.6.85; [lex.ext]/3-/8; cpp_udl_note/3): clang++'s words by the literal's
%% kind (cpp_udl_check/2)
dr_value_text(udl_none(Sfx, K), ['no matching literal operator for call to ''operator""', Sfx, '''', Tail]) :- dr_udl_tail(K, Tail).
dr_value_text(base_twice(B), ['base class ''', S, ''' specified more than once as a direct base class']) :- dr_class_spelled(B, S).   % (1.6.196)
dr_value_text(final_base(B), ['base ''', S, ''' is marked ''final''']) :- dr_class_spelled(B, S).   % a class's bases' and members' specifiers (1.6.77)
dr_value_text(static_const, ['static member function cannot have ''const'' qualifier']).
dr_value_text(virtual_place, ['''virtual'' can only appear on non-static member functions']).
dr_value_text(explicit_place, ['''explicit'' can only be applied to a constructor or conversion function']).
dr_value_text(pure_nonvirtual(M), ['''', M, ''' is not virtual and cannot be declared pure']).
dr_value_text(override_hides, ['non-virtual member function marked ''override'' hides virtual member function']).
dr_value_text(override_nonvirtual, ['only virtual member functions can be marked ''override''']).
dr_value_text(override_none(M), ['''', M, ''' marked ''override'' but does not override any member functions']).
dr_value_text(final_nonvirtual, ['only virtual member functions can be marked ''final''']).
dr_value_text(part_ctor_access(K, A, C), [KT, S, ''' has ', A, ' constructor']) :- !, dr_class_spelled(C, S), ( K == base -> KT = 'base class ''' ; KT = 'field of type ''' ).   % 1.6.214
dr_value_text(access(A, C, '$ctor'), ['calling a ', A, ' constructor of class ''', S, '''']) :- !, atom(A), dr_class_spelled(C, S).   % a constructor's and a destructor's own words, an operator by its spelling (1.6.102)
dr_value_text(access(A, C, '$dtor'), ['variable of type ''', S, ''' has ', A, ' destructor']) :- !, atom(A), dr_class_spelled(C, S).
dr_value_text(access(A, C, operator(Op)), ['''operator', Op, ''' is a ', A, ' member of ''', S, '''']) :- !, atom(A), atom(Op), dr_class_spelled(C, S).
dr_value_text(access(A, C, N), ['''', N, ''' is a ', A, ' member of ''', S, '''']) :- atom(A), atom(N), ( catch(dr_decl_class(C, N, D), _, fail) -> true ; D = C ), dr_class_spelled(D, S).   % a member named where its access forbids it, in clang++'s words (1.6.102: it was `not lowered yet: access(...)')
dr_value_text(overrides_final(M), ['declaration of ''', M, ''' overrides a ''final'' function']).
dr_value_text(mutable_const, ['''mutable'' and ''const'' cannot be mixed']).
dr_value_text(igoto_scope, ['cannot jump from this indirect goto statement to one of its possible targets']).   % GNU's computed goto (1.6.79)
dr_value_text(goto_into_vla(_), ['cannot jump from this goto statement to its label']).   % a goto into a variable-length array's scope, at the goto's line (1.6.79)
dr_value_text(igoto_nolabels, ['indirect goto in function with no address-of-label expressions']).   % a computed goto's words (1.6.79)
dr_value_text(igoto_pass(A), ['passing ''', A, ''' to parameter of incompatible type ''const void *''']).
dr_value_text(igoto_assign(A), ['assigning to ''const void *'' from incompatible type ''', A, '''']).
dr_value_text(xtor_returns(ctor, C), ['constructor ''', S, ''' should not return a value [-Wreturn-mismatch]']) :- dr_class_spelled(C, S).
dr_value_text(xtor_returns(dtor, C), ['destructor ''~', S, ''' should not return a value [-Wreturn-mismatch]']) :- dr_class_spelled(C, S).
dr_value_text(register_cpp17, ['ISO C++17 does not allow ''register'' storage class specifier [-Wregister]']).
dr_value_text(nonmember_quals(Q), ['non-member function cannot have ''', Q, ''' qualifier']).   % its ref-qualifier too (1.6.146)
dr_value_text(no_member_type(T, _), ['type ''', S, ''' cannot be used prior to ''::'' because it has no members']) :- T = base(_, _), \+ T = base(_, [typedef(_)]), catch(ck_c_type_text(T, S), _, fail).   % `typename T::type' over a T that is no class (1.6.172)
dr_value_text(template_without_body(initializer_list), ['cannot deduce type of initializer list because std::initializer_list was not found; include <initializer_list>']).   % (1.6.214)
dr_value_text(explicit_not_instance(C, M), ['explicit instantiation refers to member function ''', S, '::', M, ''' that is not an instantiation']) :- dr_class_spelled(C, S).   % `template int S::plain(int);' over a member function of a class that is no template's (1.6.172)
dr_value_text(explicit_names_none(F), ['explicit instantiation of ''', F, ''' does not refer to a function template, variable template, member function, member class, or static data member']).   % an explicit instantiation that no template's instance fits (1.6.148)
dr_value_text(ctad_differs(S1, N1, S2, N2), ['template arguments deduced as ''', S1, ''' in declaration of ''', N1, ''' and deduced as ''', S2, ''' in declaration of ''', N2, '''']).   % 1.6.214, cpp_ctad_one/5
dr_value_text(auto_differs(S1, N1, S2, N2), ['''auto'' deduced as ''', S1, ''' in declaration of ''', N1, ''' and deduced as ''', S2, ''' in declaration of ''', N2, '''']).   % the pointers of one auto at namespace scope (1.6.172, cpp_auto_ptrs_same/3)
dr_value_text(auto_twice(H, R), ['''auto'' in return type deduced as ''', H, ''' here but deduced as ''', R, ''' in earlier return statement']).   % an auto result deduced twice (1.6.76)
dr_value_text(bool_inc, ['ISO C++17 does not allow incrementing expression of type bool [-Wincrement-bool]']).   % a step of a bool (1.6.76)
dr_value_text(bool_dec, ['cannot decrement expression of type bool']).
dr_value_text(delete_nonptr(A), ['cannot delete expression of type ''', A, '''']).   % a delete of what is no pointer (1.6.76)
dr_value_text(const_this(M, C), ['''this'' argument to member function ''', M, ''' has type ''const ', S, ''', but function is not marked const']) :- dr_class_spelled(C, S).   % a non-const member on a const object (1.6.76)
dr_value_text(vol_this(M, C), ['''this'' argument to member function ''', M, ''' has type ''volatile ', S, ''', but function is not marked volatile']) :- dr_class_spelled(C, S).   % a member that is not volatile on a volatile object (1.6.152)
dr_value_text(const_this_as(M, A), ['''this'' argument to member function ''', M, ''' has type ''', A, ''', but function is not marked const']).   % ... by its typedef's name (1.6.83)
dr_value_text(abstract_var(C), ['variable type ''', S, ''' is an abstract class']) :- dr_class_spelled(C, S).   % an object of an abstract class (1.6.76)
dr_value_text(abstract_array(C), ['array of abstract class type ''', S, '''']) :- dr_class_spelled(C, S).
dr_value_text(assign_to_capture(part(_)), ['read-only variable is not assignable']) :- !.
dr_value_text(assign_to_capture(_), ['cannot assign to a variable captured by copy in a non-mutable lambda']).   % (1.6.214)
dr_value_text(abstract_field(C), ['field type ''', S, ''' is an abstract class']) :- dr_class_spelled(C, S).
dr_value_text(abstract_field(C, _), [T]) :- dr_value_text(abstract_field(C), Ps), atomic_list_concat(Ps, T).
dr_value_text(abstract_new(C), ['allocating an object of abstract class type ''', S, '''']) :- dr_class_spelled(C, S).
dr_value_text(fn_assign(T), ['non-object type ''', T, ''' is not assignable']).   % a function assigned (1.6.196)
dr_value_text(arr_assign(T), ['array type ''', T, ''' is not assignable']).   % an array assigned (1.6.76)
dr_value_text(member_ref_ptr(T), ['member reference type ''', T, ''' is a pointer; did you mean to use ''->''?']).   % a member that its object's type does not have (1.6.76)
dr_value_text(member_ref_base(T), ['member reference base type ''', T, ''' is not a structure or union']).
dr_value_text(offsetof_kind(record, A), ['offsetof requires struct, union, or class type, ''', A, ''' invalid']).   % C++ (1.6.214, cpp_offset_ask/2); C's are the read's
dr_value_text(offsetof_kind(array, A), ['offsetof requires array type, ''', A, ''' invalid']).
dr_value_text(offsetof_bits(N), ['cannot compute offset of bit-field ''', N, '''']).
dr_value_text(member_ref_none(N, T0), ['no member named ''', N, ''' in ''', T, '''']) :- ( catch(ir_std_sugar(T0, T, _), _, fail) -> true ; T = T0 ).
dr_value_text(redef(N), ['redefinition of ''', N, '''']).   % a for's declaration declared again in its body's own block (1.6.76)
dr_value_text(case_float(A), ['integer constant expression must have integer type, not ''', A, '''']).   % a case value of no constant (1.6.77)
dr_value_text(case_float_cpp(A, P), ['conversion from ''', A, ''' to ''', P, ''' is not allowed in a converted constant expression']).
dr_value_text(case_nonconst, ['expression is not an integer constant expression']).
dr_value_text(targ_not_constant, ['non-type template argument is not a constant expression']).   % 1.6.196, cpp_targ_value/2
dr_value_text(consteval_not_constant(T), ['call to consteval function ''', T, ''' is not a constant expression']).   % 1.6.196, cpp_consteval_refuse/4
dr_value_text(consteval_address(T), ['cannot take address of consteval function ''', T, ''' outside of an immediate invocation']).   % 1.6.196, cpp_consteval_values/2
dr_value_text(case_nonconst_cpp, ['case value is not a constant expression']).
dr_value_text(dup_case(V), ['duplicate case value ''', V, '''']).   % a case value twice in a switch (1.6.76)
dr_value_text(dup_case2(P, C, V), ['duplicate case value: ''', P, ''' and ''', C, ''' both equal ''', V, '''']).
dr_value_text(ret_novalue(F), ['non-void function ''', F, ''' should return a value [-Wreturn-mismatch]']).   % a return's value and a function's result (1.6.76)
dr_value_text(ret_value(F), ['void function ''', F, ''' should not return a value [-Wreturn-mismatch]']).
dr_value_text(paren_init_list(A), ['cannot initialize non-class type ''', A, ''' with a parenthesized initializer list']).   % 1.6.196 (cpp_braced_args/3)
dr_value_text(narrow_type(A, B), ['type ''', A, ''' cannot be narrowed to ''', B, ''' in initializer list [-Wc++11-narrowing]']).   % a narrowing conversion in a braced list (1.6.75, cpp_narrow_words/3)
dr_value_text(narrow_nonconst(A, B), ['non-constant-expression cannot be narrowed from type ''', A, ''' to ''', B, ''' in initializer list [-Wc++11-narrowing]']).
dr_value_text(narrow_const(V, B), ['constant expression evaluates to ', V, ' which cannot be narrowed to type ''', B, ''' [-Wc++11-narrowing]']).
dr_value_text(not_callable(B), ['called object type ''', B, ''' is not a function or function pointer']).   % a call of an object that is no function (1.6.74, ir_uncallable/2)
dr_value_text(void_value(initializing, B), ['initializing ''', B, ''' with an expression of incompatible type ''void''']).
dr_value_text(void_value(assigning, B), ['assigning to ''', B, ''' from incompatible type ''void''']).
dr_value_text(void_value(passing, B), ['passing ''void'' to parameter of incompatible type ''', B, '''']).
dr_value_text(void_value(returning, B), ['returning ''void'' from a function with incompatible result type ''', B, '''']).
dr_value_text(void_value(variable, B), ['cannot initialize a variable of type ''', B, ''' with an rvalue of type ''void''']).
dr_value_text(void_value(member, B), ['cannot initialize a member subobject of type ''', B, ''' with an rvalue of type ''void''']).
dr_value_text(void_value(element, B), ['cannot initialize an array element of type ''', B, ''' with an rvalue of type ''void''']).
dr_value_text(void_value(new_value, B), ['cannot initialize a new value of type ''', B, ''' with an rvalue of type ''void''']).
dr_value_text(void_value(return_object, B), ['cannot initialize return object of type ''', B, ''' with an rvalue of type ''void''']).
dr_value_text(void_value(parameter, B), ['cannot initialize a parameter of type ''', B, ''' with an rvalue of type ''void''']).
dr_value_text(default_const_init(A), ['default initialization of an object of const type ''', A, '''']).   % C++: a const object with no initializer (1.6.43)
dr_value_text(ref_temp_bind(V, R, A), [V, ' lvalue reference to type ''', R, ''' cannot bind to a temporary of type ''', A, '''']).   % C++: a member's rvalue for a non-const lvalue reference, V `non-const' or `volatile' (1.6.51)
dr_value_text(ref_unrelated_bind(V, R, A), [V, ' lvalue reference to type ''', R, ''' cannot bind to a value of unrelated type ''', A, '''']).   % ... and its lvalue of another type
dr_value_text(ref_quals_bind(R, A), ['binding reference of type ''', R, ''' to value of type ''', A, ''' not permitted due to incompatible qualifiers']).   % ... of a pointer's lower qualifiers
dr_value_text(ref_drops_bind(R, A, Q, N), ['binding reference of type ''', R, ''' to value of type ''', A, ''' drops ''', Q, ''' ', N]).   % ... of more qualifiers
dr_value_text(alloca_align_const, ['argument to ''__builtin_alloca_with_align'' must be a constant integer']).   % the frame's memory's alignment (1.6.54, ir_alloca_align/2)
dr_value_text(alloca_align_pow2, ['requested alignment is not a power of 2']).
dr_value_text(alloca_align_min, ['requested alignment must be 8 or greater']).
dr_value_text(builtin_const_arg(B), ['argument to ''', B, ''' must be a constant integer']).   % clang's builtins' arguments (1.6.81, the lowering's ir_call/4)
dr_value_text(arg_range(V, Lo, Hi), ['argument value ', V, ' is outside the valid range [', Lo, ', ', Hi, ']']).
dr_value_text(arg_range_w(V, Lo, Hi), ['argument value ', V, ' is outside the valid range [', Lo, ', ', Hi, '] [-Wargument-outside-range]']).   % an x86 instruction's, a warning that is an error by default (1.6.214)
dr_value_text(va_not_list(A), ['first argument to \'va_arg\' is of type \'', A, '\' and not \'va_list\'']).   % 1.6.214 (ir_va_arg_fault/3)
dr_value_text(va_arg_void, ['second argument to \'va_arg\' is of incomplete type \'void\'']).
dr_value_text(va_start_fixed, ['\'va_start\' used in function with fixed args']).
dr_value_text(shuffle_index(range), ['index for __builtin_shufflevector must be less than the total number of vector elements']).   % 1.6.214 (ir_bt_fault/3)
dr_value_text(shuffle_index(const), ['index for __builtin_shufflevector must be a constant integer']).
dr_value_text(bt_probability(range), ['probability argument to __builtin_expect_with_probability is outside the range [0.0, 1.0]']).
dr_value_text(bt_probability(const), ['probability argument to __builtin_expect_with_probability must be constant floating-point expression']).
dr_value_text(atomic_place(K, A), ['address argument to atomic ', X, ' (''', A, ''' invalid)']) :- memberchk(K-X, [pointer-'builtin must be a pointer', sync-'builtin must be a pointer to integer or pointer', c11-'operation must be a pointer to _Atomic type',
    c11_const-'operation must be a pointer to non-const _Atomic type', const-'operation must be a pointer to non-const type', integer-'operation must be a pointer to integer', scalar-'operation must be a pointer to integer, pointer or supported floating point type']).
dr_value_text(align_min_one, ['requested alignment must be 1 or greater']).
dr_value_text(align_operand(A), ['operand of type ''', A, ''' where arithmetic or pointer type is required']).
dr_value_text(fp_class_arg(A), ['floating point classification requires argument of floating point type (passed in ''', A, ''')']).
dr_value_text(fp_compare_args(A, B), ['ordered compare requires two args of floating point type (''', A, ''' and ''', B, ''')']).
dr_value_text(overflow_operand_arg(A), ['operand argument to overflow builtin must be an integer type (''', A, ''' invalid)']).
dr_value_text(overflow_result_arg(A), ['result argument to overflow builtin must be a pointer to a non-const integer type (''', A, ''' invalid)']).
dr_value_text(elementwise_arg(N, K, A), [N, ' argument must be a scalar or vector of ', K, ' (was ''', A, ''')']).
dr_value_text(elementwise_minmax_arg(N, A), [N, ' argument must be a vector, integer or floating-point type (was ''', A, ''')']).
dr_value_text(elementwise_types(A, B), ['arguments are of different types (''', A, ''' vs ''', B, ''')']).
dr_value_text(ref_rvalue_bind(R, A), ['reference to type ''', R, ''' could not bind to an rvalue of type ''', A, '''']).   % ... and a scalar's prvalue for a reference to a class that has no constructor (1.6.59)
dr_value_text(ref_lvalue_bind(R, A), ['reference to type ''', R, ''' could not bind to an lvalue of type ''', A, '''']).   % ... an array of more qualifiers for a const reference
dr_value_text(rref_lvalue_bind(R, A), ['rvalue reference to type ''', R, ''' cannot bind to lvalue of type ''', A, '''']).   % C++: an lvalue of its own type for a declared rvalue reference (1.6.132)
dr_value_text(default_const_class(A), ['default initialization of an object of const type ''', A, ''' without a user-provided default constructor']).   % ... and of a class (1.6.50)
dr_value_text(constexpr_uninit(N), ['constexpr variable ''', N, ''' must be initialized by a constant expression']).   % ... and a constexpr one
dr_value_text(base_barred(Acc, DS, AS, _, _), ['cannot cast \'', DS, '\' to its ', Acc, ' base class \'', AS, '\'']).   % (1.6.214, ir_base_conv/4)
dr_value_text(member_ambiguous_types(N, _), ['member \'', N, '\' found in multiple base classes of different types']).   % (1.6.214, cpp_check_ambiguous/2)
dr_value_text(member_ambiguous_objects(N, X, PTs), Ps) :- dr_class_spelled(X, XS0), dr_after_scope(XS0, XS), findall(T, ( member(P, PTs), atomic_list_concat(['\n    ', P], T) ), Ts), append(['non-static member \'', N, '\' found in multiple base-class subobjects of type \'', XS, '\':'], Ts, Ps).
dr_value_text(no_member(C, N, K), ['no member named \'', N, '\' in \'', S, '\'']) :- atom(C), atom(N), integer(K), \+ catch(cpp_lib_class(C), _, fail), dr_class_spelled(C, S).   % a call by a class's name (1.6.214)
dr_value_text(no_member_type(C, N), ['no type named \'', N, '\' in \'', S, '\'']) :- atom(C), atom(N), \+ catch(cpp_lib_class(C), _, fail), dr_class_spelled(C, S).
dr_value_text(base_down_barred(Acc, AS, DS, _, _), ['cannot cast ', Acc, ' base class \'', AS, '\' to \'', DS, '\'']).
dr_value_text(base_down_ambiguous(AS, DS, PTs), Ps) :- findall(T, ( member(P, PTs), atomic_list_concat(['\n    ', P], T) ), Ts), append(['ambiguous cast from base \'', AS, '\' to derived \'', DS, '\':'], Ts, Ps).
dr_value_text(base_ambiguous(DS, AS, PTs), Ps) :- findall(T, ( member(P, PTs), atomic_list_concat(['\n    ', P], T) ), Ts), append(['ambiguous conversion from derived class \'', DS, '\' to base class \'', AS, '\':'], Ts, Ps).
dr_value_text(static_ptr_cv(A, B), ['static_cast from ''', A, ''' to ''', B, ''' casts away qualifiers']).   % C++ (1.6.214, cpp_static_ptr_word/3)
dr_value_text(static_ptr_apart(A, B), ['static_cast from ''', A, ''' to ''', B, ''', which are not related by inheritance, is not allowed']).
dr_value_text(static_ptr_virtual(A, B, V), ['cannot cast ''', A, ''' to ''', B, ''' via virtual base ''', V, '''']).
dr_value_text(static_ptr_int(A, B), ['static_cast from ''', A, ''' to ''', B, ''' is not allowed']).   % C++ (1.6.107, cpp_static_ptr_check/3)
dr_value_text(ptr_trunc_cast(S), ['cast from pointer to smaller type ''', S, ''' loses information']).   % C++ (1.6.107, ir_ptr_trunc_cast/3)
dr_value_text(param_mismatch(B, Cat, A), ['cannot initialize a parameter of type ''', B, ''' with an ', Cat, ' of type ''', A, '''']).   % C++: a trap's argument (1.6.42)
dr_value_text(no_viable_conversion(A, B), ['no viable conversion from ''', A, ''' to ''', B, '''']).
dr_value_text(bitg_first(A), ['1st argument must be a scalar unsigned integer type (was ''', A, ''')']).   % a `g' bit count's operand (1.6.89)
dr_value_text(bitg_second(A), ['2nd argument must be a scalar ''int'' type (was ''', A, ''')']).   % C++: a class for a trap's argument (1.6.42)
dr_value_text(void_value(conversion, B), ['no viable conversion from ''void'' to ''', B, '''']).
dr_value_text(void_value(return_conversion, B), ['no viable conversion from returned value of type ''void'' to function return type ''', B, '''']).
dr_value_text(void_value(overloaded_assign, _), ['no viable overloaded ''=''']).
dr_value_text(void_vararg_fmt(X), ['cannot pass expression of type ''void'' to variadic function; expected type from format string was ''', X, '''']).   % C++, with the format's type (1.6.27)
dr_value_text(void_vararg_method, ['cannot pass expression of type ''void'' to variadic method']).   % C++: an object's or a member's ellipsis (1.6.58)
dr_value_text(void_vararg, Ps) :- ( ccl_lang(cpp) -> Ps = ['cannot pass expression of type ''void'' to variadic function'] ; Ps = ['argument type ''void'' is incomplete'] ).
dr_value_text(void_condition, ['value of type ''void'' is not contextually convertible to ''bool''']).
dr_value_text(void_variable, ['variable has incomplete type ''void''']).
dr_value_text(void_variable_as(W), ['variable has incomplete type ''', W, ''' (aka ''void'')']).   % a typeof or decltype type as written (1.6.41)
dr_value_text(void_reference, ['cannot form a reference to ''void''']).
dr_value_text(void_bind(nonconst, B), ['non-const lvalue reference to type ''', B, ''' cannot bind to a temporary of type ''void''']).
dr_value_text(void_bind(other, B), ['reference to type ''', B, ''' could not bind to an rvalue of type ''void''']).
dr_value_text(void_arm(left, B), ['left operand to ? is void, but right operand is of type ''', B, '''']).
dr_value_text(void_arm(right, B), ['right operand to ? is void, but left operand is of type ''', B, '''']).
dr_value_text(void_sizeof, ['invalid application of ''sizeof'' to an incomplete type ''void''']).
dr_value_text(fn_sizeof, ['invalid application of ''sizeof'' to a function type']).
dr_value_text(cast_operand(A), ['operand of type ''', A, ''' where arithmetic or pointer type is required']).
dr_value_text(cast_to_pointer(A), ['operand of type ''', A, ''' cannot be cast to a pointer type']).
dr_value_text(pointer_cast_to(B), ['pointer cannot be cast to type ''', B, '''']).
dr_value_text(union_cast(A), ['cast to union type from type ''', A, ''' not present in union']).
dr_value_text(void_cast(const_kind, B), ['const_cast to ''', B, ''', which is not a reference, pointer-to-object, or pointer-to-data-member']).
dr_value_text(void_cast(K, B), [S, ' from ''void'' to ''', B, ''' is not allowed']) :- dr_cast_spelled(K, S).
dr_value_text(void_cast_pointer(B), ['cannot cast from type ''void'' to pointer type ''', B, '''']).
dr_value_text(no_member_in(F, global), ['no member named ''', F, ''' in the global namespace']).   % C++'s qualified name that nothing declares (1.6.27)
dr_value_text(no_member_but(F, T0, G), ['no member named ''', F, ''' in ', T, '; did you mean '|Ws]) :- ( T0 = ns(T1) -> atomic_list_concat(['namespace ''', T1, ''''], T) ; T = 'the global namespace' ), ( G = simply(N) -> Ws = ['simply ''', N, '''?'] ; Ws = ['''', G, '''?'] ).   % (1.6.214, cpp_ns_lacks/3)
dr_value_text(no_member_in(F, ns(T)), ['no member named ''', F, ''' in namespace ''', T, '''']).
dr_value_text(const_return(F), ['cannot assign to return value because function ''', F, ''' returns a const value']).   % C++ (1.6.28)
dr_value_text(cpp_no_conversion(initializing, A, B), ['no viable conversion from ''', A, ''' to ''', B, '''']).   % C++: a value of no conversion by its site (1.6.59, ir_no_conversion/2)
dr_value_text(cpp_no_conversion(assigning, A, B), ['assigning to ''', B, ''' from incompatible type ''', A, '''']).
dr_value_text(cpp_no_conversion(returning, A, B), ['no viable conversion from returned value of type ''', A, ''' to function return type ''', B, '''']).
dr_value_text(no_viable_assign, ['no viable overloaded ''=''']).
dr_value_text(cond_incompatible(A, B), ['incompatible operand types (''', A, ''' and ''', B, ''')']).   % C++: a conditional of two classes that convert to neither (1.6.114)
dr_value_text(incomplete_var(N), ['variable has incomplete type ''', N, '''']).   % a variable of an incomplete type (1.6.60, ir_incomplete_vars/3)
dr_value_text(vla_initialized(_), ['variable-sized object may not be initialized']).   % C17 6.7.9/3 (1.6.90): it was `not lowered yet'
dr_value_text(coro_required_member(P, M), ['''', P, ''' is required to declare the member ''', M, '()''']).   % a promise's unhandled_exception (1.6.91)
dr_value_text(incomplete_field(N), ['field has incomplete type ''', N, '''']).   % a C++ member of a class not complete there (1.6.90)
dr_value_text(incomplete_result(N), ['incomplete result type ''', N, ''' in function definition']).   % ... a function's result (1.6.61)
dr_value_text(designator_none(F, A), ['field designator ''', F, ''' does not refer to any field in type ''', A, '''']).   % one of a template's instance, whose members the read does not know (1.6.214, ccl_dsg_vars/3)
dr_value_text(incomplete_member(A), ['incomplete definition of type ''', A, '''']).   % a member of a tag that nothing defines yet (1.6.196)
dr_value_text(incomplete_sizeof(N), ['invalid application of ''sizeof'' to an incomplete type ''', N, '''']).   % ... sizeof of it (1.6.61)
dr_value_text(incomplete_tentative(N), ['tentative definition has type ''', N, ''' that is never completed']).   % ... C's global of it (1.6.61)
dr_value_text(incomplete_new(N), ['allocation of incomplete type ''', N, '''']).   % ... C++'s new of it (1.6.61)
dr_value_text(qual_def_undeclared(K, N, Ns), ['no ', K, ' named ''', N, ''' in namespace ''', Ns, '''']).
dr_value_text(qual_def_undeclared_in(K, N, C), ['no ', K, ' named ''', N, ''' in ''', C, '''']).   % ... and `struct A::C { ... };' that A declared not   % C++'s `struct q::I { ... };' that q declared not (1.6.101)
dr_value_text(no_type_in_ns(N, Ns), ['no type named ''', N, ''' in namespace ''', Ns, '''']).   % C++'s `n::U' of a namespace that declares no U (1.6.63)
dr_value_text(array_value_init, ['array types cannot be value-initialized']).
dr_value_text(aligned_unavailable(K, Ty), ['aligned ', K, ' function of type ''', Ty, ''' is only available on macOS 10.13 or newer']).   % C++'s over-aligned new and delete below macOS 10.13 (1.6.164, cpp_aligned_check/1)   % C++'s `A3()' of an array type (1.6.62)
dr_value_text(ref_member_uninit(A), ['reference member of type ''', A, ''' uninitialized']).   % an aggregate's reference member that a braced list gives no item (1.6.62)
dr_value_text(named_cast_not_allowed(K, A, B), [K, '_cast from ''', A, ''' to ''', B, ''' is not allowed']).   % C++: a class's value cast (1.6.59, ir_cpp_record_cast/3)
dr_value_text(record_to_pointer_cast(A, B), ['cannot cast from type ''', A, ''' to pointer type ''', B, '''']).
dr_value_text(record_no_conversion_operator(A, B), ['cannot convert ''', A, ''' to ''', B, ''' without a conversion operator']).
dr_value_text(alias_undefined, ['alias must point to a defined variable or function']).   % GCC's alias of nothing that the unit defines (1.6.58)
dr_value_text(alias_darwin, ['aliases are not supported on darwin']).   % GCC's alias on a Darwin target (1.6.160)
dr_value_text(macho_section(W), ['argument to ''section'' attribute is not valid for this target: ', W]).   % a section that Mach-O's form refuses (1.6.160)
dr_value_text(nonstatic_no_object, ['call to non-static member function without an object argument']).   % C++ (1.6.26)
dr_value_text(static_this, ['invalid use of ''this'' outside of a non-static member function']).   % C++ (1.6.28)
dr_value_text(static_member_use(N), ['invalid use of member ''', N, ''' in static member function']).   % C++ (1.6.28)
dr_value_text(this_not_captured, ['''this'' cannot be implicitly captured in this context']).
dr_value_text(this_cannot_capture, ['''this'' cannot be captured in this context']).   % C++: `[this]' in a static member function's lambda (1.6.69)
dr_value_text(no_subscript(T), ['type ''', T, ''' does not provide a subscript operator']).   % C++'s subscript over a plain struct (1.6.26)
dr_value_text(no_viable_subscript(T), ['no viable overloaded operator[] for type ''', T, '''']).
dr_value_text(fp_to_pointer(A, B), ['cannot cast from type ''', A, ''' to pointer type ''', B, '''']).   % C++'s casts of a floating value and a pointer (1.6.26)
dr_value_text(address_of_temporary(B), ['taking the address of a temporary object of type ''', B, '''']).   % C++'s address of a compound literal of a class or an array (1.6.31)
dr_value_text(fp_ptr_cast(K, A, B), [S, ' from ''', A, ''' to ''', B, ''' is not allowed']) :- dr_cast_spelled(K, S).
dr_value_text(void_cast_memptr(B), ['cannot cast from type ''void'' to member pointer type ''', B, '''']).
dr_value_text(void_cast_rvalue_ref(K, B), [S, ' from rvalue to reference type ''', B, '''']) :- dr_cast_spelled(K, S).
dr_value_text(void_cast_class(K, B), ['no matching conversion for ', S, ' from ''void'' to ''', B, '''']) :- dr_cast_spelled(K, S).
dr_value_text(class_cast_no_ctor(K, A, B), ['no matching conversion for ', S, ' from ''', A, ''' to ''', B, '''']) :- dr_cast_spelled(K, S).   % ... and from a scalar that no constructor takes (1.6.59)
dr_value_text(bad_dynamic_cast(A, B), ['cannot use dynamic_cast to convert from ''', A, ''' to ''', B, '''']).
dr_value_text(not_a_class(A), ['''', A, ''' is not a class type']).
dr_value_text(dynamic_target(B), ['invalid target type ''', B, ''' for dynamic_cast; target type must be a reference or pointer type to a defined class']).
dr_value_text(overload_address(F, T), ['address of overloaded function ''', S, ''' does not match required type ''', T, '''']) :- dr_short_name(F, S).   % (1.6.214, cpp_set_misfit/3)
dr_value_text(overload_unresolved, ['reference to overloaded function could not be resolved; did you mean to call it?']).
dr_value_text(no_matching_member(M), ['no matching member function for call to ''', S, '''']) :- dr_short_name(M, S).
dr_value_text(auto_no_init(N, S), ['declaration of variable ''', N, ''' with deduced type ''', S, ''' requires an initializer']).   % C++: an `auto' with no initializer (1.6.73)
dr_value_text(auto_own_init(N, S), ['variable ''', N, ''' declared with deduced type ''', S, ''' cannot appear in its own initializer']).
dr_value_text(il_conflict(A, B), ['deduced conflicting types (''', A, ''' vs ''', B, ''') for initializer list element type']).
dr_value_text(auto_member(K), ['''auto'' not allowed in non-static ', K, ' member']).
dr_value_text(no_matching_object_call(S), ['no matching function for call to object of type ''', S, '''']).   % an object's operator() that takes not the arguments (1.6.56)
dr_value_text(dep_unfound(N, _), ['call to function ''', N, ''' that is neither visible in the template definition nor found by argument-dependent lookup']).   % a template's dependent call that a later declaration alone names (1.6.71), said at its own line (dr_diag/3)
dr_value_text(no_call_operator(S), ['type ''', S, ''' does not provide a call operator']).   % a local object of a class that has no operator() (1.6.67, cpp_local_object_call/2)
dr_value_text(ptr_int_compare(A, B), ['comparison between pointer and integer (''', A, ''' and ''', B, ''')']).   % C++'s built-in operators over a pointer (1.6.68, cpp_ptr_operands/3)
dr_value_text(ptr_zero_order(A, B), ['ordered comparison between pointer and zero (''', A, ''' and ''', B, ''')']).
dr_value_text(distinct_ptr_compare(A, B), ['comparison of distinct pointer types (''', A, ''' and ''', B, ''')']).
dr_value_text(void_ptr_arith, ['arithmetic on a pointer to void']).
dr_value_text(void_ptrs_arith, ['arithmetic on pointers to void']).
dr_value_text(fn_ptr_arith(F), ['arithmetic on a pointer to the function type ''', F, '''']).
dr_value_text(ambiguous_member(M), ['call to member function ''', S, ''' is ambiguous']) :- dr_short_name(M, S).   % a member with an ellipsis beside its plain twin (1.6.38, cpp_member_va_ambiguous/3)
dr_value_text(ambiguous_object(S), ['call to object of type ''', S, ''' is ambiguous']).   % (1.6.196, cpp_refuse_tied/3)
dr_value_text(ambiguous_operator(Op, [A]), ['use of overloaded operator ''', Op, ''' is ambiguous (with operand type ''', A, ''')']).
dr_value_text(ambiguous_operator(Op, [A, B]), ['use of overloaded operator ''', Op, ''' is ambiguous (with operand types ''', A, ''' and ''', B, ''')']).
dr_value_text(ambiguous_ctor(C, _), ['call to constructor of ''', S, ''' is ambiguous']) :- ( C = text(S) -> true ; dr_class_spelled(C, S) ).
dr_value_text(ambiguous_conversion(A, S), ['conversion from ''', A, ''' to ''', S, ''' is ambiguous']).
dr_value_text(ambiguous_cast(K, A, C), ['ambiguous conversion for ', W, ' from ''', A, ''' to ''', S, '''']) :- dr_cast_spelled(K, W), dr_class_spelled(C, S).
dr_value_text(ref_paren_list(T), ['cannot initialize reference type ''', T, ''' with a parenthesized initializer list']).   % (1.6.92)
dr_value_text(scalar_paren_list(T), ['cannot initialize non-class type ''', T, ''' with a parenthesized initializer list']).   % (1.6.196)
dr_value_text(ref_list_temp(T), ['non-const lvalue reference to type ''', T, ''' cannot bind to an initializer list temporary']).   % (1.6.92)
dr_value_text(targ_kind(type, _, _), ['template argument for template type parameter must be a type']).
dr_value_text(targ_kind(value, _, _), ['template argument for non-type template parameter must be an expression']).
dr_value_text(targ_count(K, in(Wh, N, _)), ['too ', K, ' template arguments for ', Wh, ' template ''', N, '''']).   % a class's own (1.6.214)
dr_value_text(targ_count(K, N), ['too ', K, ' template arguments for class template ''', N, '''']).
dr_value_text(targ_conversion(T, K, _, _), ['conversion from ''', T, ''' to ''', K, ''' is not allowed in a converted constant expression']).
dr_value_text(targ_narrowed(V, A), ['non-type template argument evaluates to ', V, ', which cannot be narrowed to type ''', A, ''' [-Wc++11-narrowing]']).
dr_value_text(enumerator_not_constant(_), ['expression is not an integral constant expression']).   % C++'s enumerator that is no constant (1.6.94)
dr_value_text(ref_requires_init(A), ['reference to type ''', A, ''' requires an initializer']).   % C++: a reference member's `c()' (1.6.98, cpp_ref_empty_words/5)
dr_value_text(ref_member_temp(N), ['reference member ''', N, ''' binds to a temporary object whose lifetime would be shorter than the lifetime of the constructed object']).   % (1.6.89, cpp_ref_member_temps/3)
dr_value_text(no_matching_ctor(C), ['no matching constructor for initialization of ''', S, '''']) :- dr_class_spelled(C, S).
dr_value_text(no_constructor(C, _), ['no matching constructor for initialization of ''', S, '''']) :- dr_class_spelled(C, S).   % C++: a construction that no constructor takes, at the statement's line (1.6.65)
dr_value_text(deleted_use, ['attempt to use a deleted function']).   % a destructor that is not there (1.6.55, cpp_dtor_fault/2), and a deleted function named alone (cpp_deleted_named/3)
dr_value_text(ctor_init_base(C, B), ['constructor for ''', S, ''' must explicitly initialize the base class ''', SB, ''' which does not have a default constructor']) :- dr_class_spelled(C, S), dr_class_spelled(B, SB).   % a user-provided constructor's parts (1.6.55, cpp_ctor_parts_check/5)
dr_value_text(ctor_init_member(C, N), ['constructor for ''', S, ''' must explicitly initialize the member ''', N, ''' which does not have a default constructor']) :- dr_class_spelled(C, S).
dr_value_text(ctor_init_ref(C, N), ['constructor for ''', S, ''' must explicitly initialize the reference member ''', N, '''']) :- dr_class_spelled(C, S).
dr_value_text(ctor_init_const(C, N), ['constructor for ''', S, ''' must explicitly initialize the const member ''', N, '''']) :- dr_class_spelled(C, S).
dr_value_text(inherited_ctor_deleted(C, B), ['constructor inherited by ''', S, ''' from base class ''', SB, ''' is implicitly deleted']) :- dr_class_spelled(C, S), dr_class_spelled(B, SB).   % C++: an inherited constructor that a part deletes (1.6.65)
dr_value_text(auto_misfit(N, T, W), ['variable ''', N, ''' with type ''', T, ''' has incompatible initializer of type ''', W, '''']).
dr_value_text(void_auto(N, T), ['variable ''', N, ''' with type ''', T, ''' has incompatible initializer of type ''void''']).
dr_value_text(switch_operand(A), ['statement requires expression of integer type (''', A, ''' invalid)']).
dr_value_text(pointer_operand(indirection, A), ['indirection requires pointer operand (''', A, ''' invalid)']).
dr_value_text(pointer_operand(subscript, _), ['subscripted value is not an array, pointer, or vector']).
dr_value_text(pointer_operand(arrow(record), A), ['member reference type ''', A, ''' is not a pointer; did you mean to use ''.''?']).   % `->' over a struct (1.6.22, ir_arrow_operand/1)
dr_value_text(pointer_operand(arrow(other), A), ['member reference type ''', A, ''' is not a pointer']).
dr_value_text(index_operand, ['array subscript is not an integer']).
dr_value_text(type_name_value(N), ['unexpected type name ''', N, ''': expected expression']).   % (1.6.196)
dr_value_text(type_name_lead, ['expected identifier or ''(''']).
dr_value_text(register_address, ['address of register variable requested']).   % GNU's global register variable's (1.6.196)
dr_value_text(address_of_bitfield, ['address of bit-field requested']).   % the address of a bit-field (1.6.86; C17 6.5.3.2/1, [expr.unary.op]/5)
dr_value_text(address_of_vector_element, ['address of vector element requested']).   % ... and of an ext vector's element (1.6.165, ccl_ext_swizzle/4)
dr_value_text(vector_swizzle_place(N), ['not lowered yet: the swizzle ''', N, ''' of several elements as a place']).   % `v.xy += ...', `&v.xy' (1.6.165)
dr_value_text(vector_duplicate_components, ['vector is not assignable (contains duplicate components)']).   % `v.xx = w' (1.6.165)
%% the class that declares member N, C or one of its bases: a public member of a private base is the base's to clang++'s words
dr_decl_class(C, N, C) :- catch('$cpp_acc'(C, N, _), _, fail), !.
dr_decl_class(C, N, D) :- ( catch(cpp_class_l(C, cls(B, _, _, _, _)), _, fail), atom(B), B \== none -> Bs0 = [B] ; Bs0 = [] ), ( catch('$cpp_extra'(C, Es), _, fail) -> true ; Es = [] ),
    append(Bs0, Es, Bs), member(X, Bs), atom(X), dr_decl_class(X, N, D), !.
%% ... the tail of its words by the literal's kind (1.6.85)
dr_udl_tail(int, ' with argument of type ''unsigned long long'' or ''const char *'', and no matching literal operator template').
dr_udl_tail(float, ' with argument of type ''long double'' or ''const char *'', and no matching literal operator template').
dr_udl_tail(str, ' with arguments of types ''const char *'' and ''__size_t'' (aka ''unsigned long''), and no matching literal operator template').
dr_udl_tail(chr, ' with argument of type ''char''').
%% ... and where an integer and a pointer meet as if by assignment, the words of each place
dr_site_words(assigning, A, B, ['assigning to ''', B, ''' from incompatible type ''', A, '''']).
dr_site_words(initializing, A, B, ['initializing ''', B, ''' with an expression of incompatible type ''', A, '''']).
dr_site_words(passing, A, B, ['passing ''', A, ''' to parameter of incompatible type ''', B, '''']).
dr_site_words(returning, A, B, ['returning ''', A, ''' from a function with incompatible result type ''', B, '''']).
dr_int_conv_site(passing, A, B, ['passing ''', A, ''' to parameter of type ''', B, '''']).
dr_int_conv_site(initializing, A, B, ['initializing ''', B, ''' with an expression of type ''', A, '''']).
dr_int_conv_site(assigning, A, B, ['assigning to ''', B, ''' from ''', A, '''']).
dr_int_conv_site(returning, A, B, ['returning ''', A, ''' from a function with result type ''', B, '''']).
dr_class_spelled(C, S) :- catch(ck_cpp_class_text(C, S0), _, fail), !, S = S0.
dr_class_spelled(C, C).
%% a cast's spelling in clang's words
dr_cast_spelled(cstyle, 'C-style cast').
dr_cast_spelled(functional, 'functional-style cast').
dr_cast_spelled(static, 'static_cast').
dr_cast_spelled(reinterpret, 'reinterpret_cast').
dr_cast_spelled(const, 'const_cast').
dr_cast_spelled(dynamic, 'dynamic_cast').
%% A FAILED LINK'S LINES (0.251): the linker's message is many lines, and the command passes on only a line that holds
%% `: error: ', `: warning: ' or `: note: ' (bin/cicilang): the first line is the error and each line after it a note, so
%% the symbols the linker names after its first line reach the user -- a Mac's `Undefined symbols for architecture x86_64:'
%% and GNU ld's `in function ...:' had stood alone, the symbols dropped (execpol.cpp and gnusource.cpp on the Intel Mac).
dr_link_lines(Msg, Ls) :- atomic_list_concat(Ls0, '\n', Msg), dr_nonempty(Ls0, Ls).
dr_nonempty([], []).
dr_nonempty([''|Ls0], Ls) :- !, dr_nonempty(Ls0, Ls).
dr_nonempty([L|Ls0], [L|Ls]) :- dr_nonempty(Ls0, Ls).
dr_link_notes(_, []).
dr_link_notes(F, [L|Ls]) :- write(F), write(': note: link: '), write(L), nl, dr_link_notes(F, Ls).
%% a code point as clang writes it after `U+': upper-case hex digits, four at the least
dr_hex4(C, H) :- dr_hex_digits(C, Ds0), dr_pad4(Ds0, Ds), atom_codes(H, Ds).
dr_hex_digits(C, [D]) :- C < 16, !, dr_hex_digit(C, D).
dr_hex_digits(C, Ds) :- Q is C // 16, R is C mod 16, dr_hex_digits(Q, Ds0), dr_hex_digit(R, D), append(Ds0, [D], Ds).
dr_hex_digit(V, D) :- ( V < 10 -> D is 0'0 + V ; D is 0'A + V - 10 ).
dr_pad4(Ds0, Ds) :- length(Ds0, N), ( N < 4 -> dr_pad4([0'0|Ds0], Ds) ; Ds = Ds0 ).
dr_kind(use_after_move, 'use after move of') :- !.
dr_kind(mixed_end, 'pointer that holds new memory on one road and a borrow on another, at its end:') :- !.   % the decided state of 1.6.139: the new memory may be there
dr_kind(mixed_freed, 'pointer that holds new memory on one road and a borrow on another, freed:') :- !.   % ... and the borrow may be there
dr_kind(release_other(R, F), Text) :- !, atomic_list_concat(['owner released by ', R, ' given to ', F, ':'], Text).   % an owner whose `own(fn)' names another release (1.6.138, ck_release_fits/3)
dr_kind(release_unknown(R), Text) :- !, atomic_list_concat(['owner whose release ', R, ' is no function of a pointer:'], Text).   % ... and one that names no function of the unit (ck_release_known/3)
dr_kind(use_after_free, 'use after free of') :- !.   % a plain pointer's memory freed, then read, freed again or written through (1.6.32)
dr_kind(owner_unset, 'owner used before it was given anything:') :- !.
dr_kind(pointer_unset, 'plain pointer freed on a road that gave it no value:') :- !.   % (1.6.214)
dr_kind(borrow_after_move, 'use of a borrow after its owner was consumed:') :- !.
dr_kind(borrow_after_call, 'use of a borrow after a call that may replace its owner:') :- !.   % a struct's own field, handed by a plain pointer (0.265)
dr_kind(borrow_into_call, 'a borrow handed to a call that may replace its owner:') :- !.   % beside the struct that the call may change (0.293)
dr_kind(borrow_escapes, 'a borrow leaves the function:') :- !.
dr_kind(borrow_stored, 'a borrow stored where it cannot be followed:') :- !.
dr_kind(result_untied, 'a borrow of an own array returned with no tie on the result -- tie the result to the array:') :- !.   % (0.307)
dr_kind(slot_untied, 'a borrow of an own pointer of static storage returned with no tie on the result -- tie the result to the pointer:') :- !.   % (1.6.126)
dr_kind(slot_not_moved, 'an own pointer of static storage given to an owner with no move, which holds it still -- write move() around it, which empties it:') :- !.
dr_kind(slot_left_freed, 'an own pointer of static storage handed to a function that leaves it freed -- the function leaves a null or new memory in it:') :- !.
dr_kind(elem_not_moved, 'an own array''s element given to an owner with no move, which its array holds still -- write move() around it, which empties its slot:') :- !.   % (0.307)
dr_kind(borrow_consumed, 'a borrow consumed:') :- !.
dr_kind(owner_copied, 'a value that owns what it points to, copied out of a place that a borrow reaches -- the place''s object frees it still:') :- !.   % 1.6.141, ck_borrowed_owner/2
dr_kind(borrow_incomplete, 'a borrowed struct''s own field not whole at the return:') :- !.
dr_kind(owner_stored, 'an owner''s pointer stored into a plain slot:') :- !.
dr_kind(tie_unknown, 'the tie names nothing declared before it:') :- !.
dr_kind(tie_outlived, 'owner outlives what it is tied to:') :- !.
dr_kind(tie_escapes, 'tied owner moved beyond its tie:') :- !.
dr_kind(tie_mismatch, 'value not within its tie:') :- !.
dr_kind(untied, 'no owner behind:') :- !.
dr_kind(own_unbounded, 'an own pointer with no owner to name (behind a plain pointer, in an array with no constant bound, an array parameter):') :- !.
dr_kind(own_array_by_value, 'a struct with an own array held by value (it lives behind an own pointer):') :- !.
dr_kind(own_array_untagged, 'an own array in a struct without a tag (the drain is named by it):') :- !.
dr_kind(array_unset, 'an own array not zeroed at birth (calloc, or an initializer):') :- !.
dr_kind(unconsumed, 'plain pointer not consumed:') :- !.
dr_kind(owner_leaked, 'owner leaked:') :- !.
dr_kind(owner_across_throw, 'owner live where a call may throw, and no defer frees it:') :- !.   % the defer rule (0.237)
dr_kind(move_in_loop, 'owner consumed inside a loop:') :- !.
dr_kind(move_of_non_owner, 'move of a non-owner:') :- !.
dr_kind(owner_overwritten, 'owner overwritten while live:') :- !.
dr_kind(goto_with_owners, 'goto over the declaration of fresh memory or of an own array:') :- !.
dr_kind(goto_over_defer, 'goto over a defer (or a local with a destructor) to label') :- !.
dr_kind(dropped_by_hand, 'an object that its scope drops, dropped by hand:') :- !.   % autodrop (0.262)
dr_kind(dropped_copied, 'an object that its scope drops, copied whole (move it):') :- !.
dr_kind(dropped_field, 'an owner inside an object that its scope drops, taken out:') :- !.
dr_kind(dropped_temporary, 'a value that has a drop, given no name (nothing drops it):') :- !.
dr_kind(dropped_memory, 'new memory given no owner (nothing frees it):') :- !.   % (0.309)
dr_kind(changed_across_setjmp, 'a pointer that changed between a setjmp and a longjmp to it, its state or its value, which the jump does not bring back:') :- !.   % (1.6.17)
dr_kind(longjmp_over_defer, 'a longjmp over a defer, a destructor or a drop, which it does not run:') :- !.
dr_kind(longjmp_into_ended, 'a longjmp to a setjmp whose block has ended, with an owner in it:') :- !.
dr_kind(longjmp_into_returned, 'a longjmp to a buffer that a function set which has returned since (undefined: C17 7.13.2.1/2):') :- !.   % (1.6.214)
dr_kind(longjmp_unset, 'a longjmp to a buffer that no setjmp on the path has set (undefined: C17 7.13.2.1/2):') :- !.
dr_kind(longjmp_fn_value, 'a function that may longjmp, taken as a value (only a call of it by name is followed):') :- !.
dr_kind(K, K).
%% the user's file's `#warning' lines, printed after its read in clang's shape (they count as no error)
dr_pp_warnings :-
    (   nb_current('$pp_warnings', Ws) -> nb_setval('$pp_warnings', []), ( nb_current('$dr_no_warnings', yes) -> reverse(Ws, Ws0), include(dr_pp_error, Ws0, Ws4), dr_pp_warnings_(Ws4) ; reverse(Ws, Ws0), exclude(dr_pp_past_stop, Ws0, Ws1), exclude(dr_sys_ppw, Ws1, Ws2), ( catch(dr_pp_lit_walked(Ws2, Ws3), _, fail) -> true ; Ws3 = Ws2 ), dr_pp_warnings_(Ws3) ) ; true ).   % -w silences no error (1.6.204)
dr_pp_error(W) :- W =.. [warning, _, _, _, error|_].
%% THE WORDS OF THE TEXT OF THE PROGRAM'S OWN HEADERS (1.6.196; clang's lexer and its literal parsers read a header as they read
%% the file): a comment's `/*', a trigraph, a literal's escapes, characters and bounds, at the header's line -- each header at
%% each #include that the run ran, less the groups that the run skipped (pp_own_entry/1), its literals where the macros put them
%% (dr_sp_xtoks/2) -- among the preprocessor's words, after `In file included from'. The words were the file's own alone, and a
%% header's `"\q"', `'ab'', `1e-400' and `/* /*' said none
dr_own_text(F) :- ( catch(dr_own_text_(F), _, fail) -> true ; true ).
dr_own_text_(F) :- nb_current('$pp_own_ents', Es0), Es0 \== [], nb_getval('$pp_hskipped', Hs), reverse(Es0, Es1), findall(e(P, K, Sk), ( member(o(E, P, _, _), Es1), findall(s(A, B), member(hs(E, A, B), Hs), Sk0), sort(Sk0, Sk), atom_concat('$pp_stoks:', E, K) ), Es), dr_own_again(Es1, [], Chs),
    dr_own_texts(Es, Chs, Os), ( Os \== [] -> true ; member(ch(_, [_|_]), Chs) -> true ), ( nb_current('$pp_warnings', Ws0) -> true ; Ws0 = [] ), reverse(Ws0, Ws1), dr_own_keys(Ws1, F, Es, Chs, [], K1), append(K1, Os, K2), keysort(K2, K3), findall(W, member(_-W, K3), Ws2), reverse(Ws2, Ws3), nb_setval('$pp_warnings', Ws3).
dr_own_texts([], _, []).
dr_own_texts([e(P, _, Sk)|Es], [ch(Ch, In)|Chs], Os) :- ( catch(dr_own_words(P, Sk, O0), _, fail) -> true ; O0 = [] ), findall(K-W, ( member(k(L, C)-W0, O0), append(Ch, [L, C], K), W0 = warning(P1, L1, M, Fl, own(Ns)), append(In, Ns, Ns1), W = warning(P1, L1, M, Fl, own(Ns1)) ), O1), append(O1, Os1, Os), dr_own_texts(Es, Chs, Os1).
%% ... a word's place in the unit's order: the lines of the #includes that brought its file, its line, its column
%% ... AND A HEADER READ TWICE SAYS ITS WORDS TWICE, each run of them after the #include lines of its own inclusion: the lines of a
%% later inclusion go with its words, inc(P, Ch) at the head of their notes (dr_inc_again/1), and the K-th word of one place of the
%% preprocessor's is the K-th inclusion's that did not skip the line
dr_own_again([], _, []).
dr_own_again([o(_, P, Ls, Ch)|Es], Seen, [ch(Ls, In)|Cs]) :- ( memberchk(P, Seen) -> In = [inc(P, Ch)] ; In = [] ), dr_own_again(Es, [P|Seen], Cs).
dr_own_keys([], _, _, _, _, []).
dr_own_keys([W|Ws], F, Es, Chs, Seen, [K-W1|Ks]) :- arg(1, W, P), arg(2, W, L), findall(x, ( member(q(P1, L1), Seen), P1 == P, L1 == L ), Xs), length(Xs, N),
    (   P \== F, integer(L), findall(C, ( nth1(I, Es, e(P, _, Sk)), \+ dr_skipped_tok(Sk, tok(p, x, L)), nth1(I, Chs, C) ), Cs), nth0(N, Cs, ch(Ls, In)), In \== [], dr_own_marked(W, In, W1) -> append(Ls, [L, 0], K)
    ;   W1 = W, dr_own_key(W, F, Es, Chs, K) ), dr_own_keys(Ws, F, Es, Chs, [q(P, L)|Seen], Ks).
dr_own_marked(warning(P, L, M), In, warning(P, L, M, ' [-W#warnings]', pown(In))).
dr_own_marked(warning(P, L, M, Fl), In, warning(P, L, M, Fl, pown(In))).
%% the chain of a later inclusion of the header, said once at its first word
dr_inc_again(Ns0, Ns) :- ( Ns0 = [inc(P, Ch)|Ns] -> ( nb_current('$dr_inc_chains', Cs), memberchk(P-Ch0, Cs), Ch0 == Ch -> true ; ( nb_current('$dr_inc_chains', Cs1) -> true ; Cs1 = [] ), nb_setval('$dr_inc_chains', [P-Ch|Cs1]), nb_setval('$dr_chain_owed', P) ) ; Ns = Ns0 ).
dr_own_key(W, F, Es, Chs, K) :- arg(1, W, P), arg(2, W, L0), ( integer(L0) -> L = L0 ; L = 0 ), ( W = warning(_, _, _, _, lex(C0)) -> ( C0 = lit(C) -> true ; C = C0 ) ; C = 0 ),
    ( P == F -> K = [L, C] ; nth1(I, Es, e(P, _, _)), nth1(I, Chs, ch(Ch, _)) -> append(Ch, [L, C], K) ; K = [0, L] ).
dr_own_words(P, Sk, Os) :- dr_file_lines(P, Ss), findall(A, ( member(S, Ss), atom_string(A, S) ), Phys),
    ( nb_current('$ccl_trigraphs', yes) -> Tri = yes ; Tri = no ), pp_rawl(Phys, 1, out, Tri, Sk, E3), findall(k(L, C)-warning(P, L, M, Fl, own([])), member(e(L, C, M, Fl), E3), O1),
    nb_setval('$dr_sp', yes), ( catch(dr_own_lits(P, Sk, O2), _, fail) -> true ; O2 = [] ), nb_setval('$dr_sp', no), ( catch(dr_own_chains(P, Sk, O4), _, fail) -> true ; O4 = [] ), ( catch(dr_own_specs(P, Sk, O5), _, fail) -> true ; O5 = [] ), append([O1, O2, O4, O5], O3), keysort(O3, Os).
%% ... and the words of its specifiers and of a C++ member that declares nothing (dr_spec_scan/2, dr_ign_scan/3, dr_an_scan/4)
dr_own_specs(P, Sk, Os) :- dr_file_tokens(P, Ts0), exclude(dr_skipped_tok(Sk), Ts0, Ts), nb_setval('$dr_xfile', P), dr_spec_scan(Ts, A), dr_ign_scan(Ts, none, B), ( ccl_lang(cpp) -> dr_an_scan(Ts, none, [file], C) ; C = [] ), append([A, B, C], Ws),
    findall(k(L, 0)-warning(P, L, M, Fl, own([])), ( member(w(tokw(M, Fl), none, L), Ws), Fl \== error ), Os).
%% ... and C's chained comparisons, which the tokens tell (dr_chain_words/2)
dr_own_chains(P, Sk, Os) :- \+ ccl_lang(cpp), \+ nb_current('$ccl_macro_file', yes), dr_file_tokens(P, Ts0), exclude(dr_skipped_tok(Sk), Ts0, Ts), nb_setval('$dr_xfile', P), dr_chain_scan(Ts, none, [none], C0),
    ( C0 \== [] -> true ; dr_names_hold(Ts, [rel]) -> true ), !, dr_xtoks(Ts, [], Xs), dr_chain_scan(Xs, none, [none], Cs),
    findall(k(L, 0)-warning(P, L, T, err(' [-Wparentheses]'), own(Ns)), ( member(c(A, B, LT), Cs), dr_line_file(LT, L), dr_chain_text(A, B, T), dr_lit_notes(LT, lit, Ns) ), Os).
dr_own_lits(P, Sk, Os) :- dr_file_tokens(P, Ts0), exclude(dr_skipped_tok(Sk), Ts0, Ts), nb_setval('$dr_xfile', P),
    ( member(T, Ts), dr_lit_or_tiny(T, _) -> true ; dr_names_hold(Ts, [lit, tiny]) -> true ), !,
    dr_xtoks(Ts, [], Xs), findall(k(L, C)-warning(P, L, M, Fl, own(Ns)), ( member(X, Xs), dr_lit_or_tiny(X, Ls), X = tok(_, _, LT), member(lw(M, Fl, Pl), Ls), dr_lit_place(P, X, M, Pl, L, C), dr_lit_notes(LT, Pl, Ns) ), Os).
dr_lit_or_tiny(T, Ls) :- dr_lit_token_words(T, Ls), Ls \== [], !.
dr_lit_or_tiny(tok(num, Cs, _), [lw(M, Fl, lit)]) :- dr_tiny_num(Cs), dr_warn_words(lit_mag(small, double), M, Fl), !.
dr_names_hold(Ts, Ks) :- dr_used_names(Ts, Us), dr_reach_more(5, Us, Us, Ms), member(M, Ms), dr_macro_a_body(M, Body), member(K, Ks), dr_body_has(K, M, Body), !.
dr_used_names(Ts, Ms) :- nb_getval('$pp_gen', G), findall(M, ( member(tok(id, M, _), Ts), pp_key(M, K), nb_current(K, mac(G0, _, _, _)), G0 == G ), Ms0), sort(Ms0, Ms).
%% ... none of a line past an #include that finds no file, clang's fatal error, where its preprocessor stops (1.6.196): the
%% run went on, and `#include <nosuch.h>' said the words of every literal and comment after it
dr_pp_upto(F, AST) :- ( nb_current('$ccl_top_missing', m(L, _)), integer(L) -> true ; AST = unit(Is), member(I, Is), dr_missing_in(I, L, missing(_)), integer(L) -> true ; L = none ), nb_setval('$dr_pp_upto', u(F, L)).
dr_pp_past_stop(W) :- nb_current('$dr_pp_upto', u(F, Up)), integer(Up), arg(1, W, F0), F0 == F, arg(2, W, L), integer(L), L > Up.
%% ... the words of a file's literals by the macros' expansion where the build lowers not, as where it does (1.6.196,
%% dr_lit_macro_warns/5)
dr_pp_lit_walked(Ws, Out) :- memberchk(warning(F, _, _, _, lex(lit(_))), Ws), findall(rw(L, C, M), member(warning(F, L, M, _, lex(C)), Ws), RWs), findall(W, ( member(W, Ws), W = warning(F0, _, _, _, lex(_)), F0 == F ), LWs0),
    dr_lit_macro_warns(F, RWs, LWs0, LWs, _), findall(X, ( member(W, LWs), dr_pp_of_word(W, F, X) ), Xs), exclude(dr_pp_is_lex_of(F), Ws, Rest), dr_pp_by_line(Rest, Xs, Out).
dr_pp_of_word(w(mnoted(lexw(M, Fl), Ns), _, L), F, warning(F, L, M, Fl, mnotes(Ns))) :- !.
dr_pp_of_word(w(lexw(M, Fl), _, L), F, warning(F, L, M, Fl)) :- !.
dr_pp_of_word(W, _, W).
dr_pp_is_lex_of(F, warning(F0, _, _, _, lex(_))) :- F0 == F.
dr_pp_by_line([], Ys, Ys) :- !.
dr_pp_by_line(Xs, [], Xs) :- !.
dr_pp_by_line([X|Xs], [Y|Ys], [Z|Zs]) :- arg(2, X, LX), arg(2, Y, LY), ( integer(LX), integer(LY), LY < LX -> Z = Y, dr_pp_by_line([X|Xs], Ys, Zs) ; Z = X, dr_pp_by_line(Xs, [Y|Ys], Zs) ).
%% NO WARNING IN A SYSTEM HEADER (1.6.176; clang's DiagnosticsEngine, SuppressSystemWarnings): a word of a header that a system
%% directory holds (ccl_sys_header/1) is not said, its errors and `#warning' apart -- the preprocessor's (dr_sys_ppw/1) and the
%% lowering's (dr_sys_word/2). Each was said, as a header of the program's own
dr_sys_ppw(W) :- \+ nb_current('$dr_sys_warn', yes), W =.. [warning, F, L, _|R], atom(F), ( catch(ccl_sys_place(F, L), _, fail) -> true ; catch(ir_hdr_lib_path(F), _, fail) ), \+ ( R == [] ; R = [' [-W#warnings]'|_] ; R = [error|_] ).   % ... and a library's place's header, which -E's run reads in the program's (1.6.184: glibc's <stdint.h> said its __INT64_C defined again)
dr_sys_word(F, W) :- \+ nb_current('$dr_sys_warn', yes), W = w(X, P0, L), atom(P0), integer(L), ( P0 == none -> catch(ccl_sys_seg(F, L), _, fail) ; catch(ccl_sys_place(P0, L), _, fail) ), \+ dr_hard_word(W), X \= ppw(_, ' [-W#warnings]').   % a word of the unit's own file, `none', by a linemarker's flag 3 alone: the main file is no system header by its directory (1.6.177)
%% THE WORDS OF AN ERROR, NOT SAID (1.6.196, ir_rc_class/3): what its report would write first, by which the recovery tells
%% clang's words from the compiler's own; a report may ask the file's tokens, and none of what it notes is kept
%% ... AND ALL OF THEM, an error's and its notes', as terms that dr_diag/3 says later (said(Ws), 1.6.196): a stop's words are made
%% where the read stops, while its tokens are at hand
dr_collect(F, error(E, W), Ws) :- nb_setval('$dr_collected', []), nb_setval('$dr_dry', collect), ( catch(once(dr_diag(F, E, W)), _, true) -> true ; true ), nb_setval('$dr_dry', no), nb_getval('$dr_collected', Ws0), reverse(Ws0, Ws).
dr_dry(error(E, W), Ps) :- ( nb_current('$dr_ut_said', U0) -> true ; U0 = none ), nb_setval('$dr_dry', yes), ( catch(once(dr_diag(none, E, W)), dr_dry(Ps0), true) -> true ; true ), nb_setval('$dr_dry', no), nb_setval('$dr_ut_said', U0), nonvar(Ps0), Ps = Ps0.
%% THE LOWERING'S WARNINGS (1.6.104, ir_excess_warn/1): C's excess items, in clang's words and flag, at the object's line, in
%% the order the lowering met them, a header's in the header's name after the includes that brought it (dr_included_from/1), which a warning
%% in the file of the one before it does not say again, as clang's do not; -w says none
dr_ir_warnings(F) :- nb_setval('$dr_pc_seen', []),   % the comparisons' pairs counted at their lines (1.6.116, dr_pc_next/4)
    (   nb_current('$ck_return_warns', [_|_]) -> nb_getval('$ck_return_warns', BRs), nb_setval('$ck_return_warns', []), findall(BW, member(_-BW, BRs), BWs0), reverse(BWs0, BWs),   % a body's end that no lowering of its function said (1.6.105): after the rest
        ( nb_current('$ir_warnings', BWs2) -> true ; BWs2 = [] ), reverse(BWs, BWs1), append(BWs1, BWs2, BWs3), nb_setval('$ir_warnings', BWs3)
    ;   true ),
    ( \+ dr_scans_said(F), catch(dr_generic_warns(F, GWs0), _, fail) -> true ; GWs0 = [] ), ( \+ dr_scans_said(F), catch(dr_tiny_warns(F, TWs0), _, fail) -> true ; TWs0 = [] ),   % the words of the file's tokens once a build (1.6.167, dr_scans_said/1)
    ( nb_current('$cpp_warns', CW00), CW00 = [_|_] -> findall(w(CX, CP, CL), ( member(w(CX0, CP, CL), CW00), ( CX0 = inst(_, CX) -> true ; CX = CX0 ) ), CW01), dr_plain_warns(CW01, F, CW0), reverse(CW0, CWs), nb_setval('$cpp_warns', []), append(TWs0, CWs, TWs) ; TWs = TWs0 ),   % the desugaring's own, each once (1.6.122, cpp_warn/1)
    ( \+ dr_scans_said(F), catch(dr_spec_warns(F, SWs0), _, fail) -> true ; SWs0 = [] ), ( \+ dr_scans_said(F), catch(dr_uattr_warns(F, UWs0), _, fail) -> true ; UWs0 = [] ), ( \+ dr_scans_said(F), catch(dr_macho_section_words(F, MSs), _, fail) -> dr_by_line(UWs0, MSs, UWs1) ; UWs1 = UWs0 ), ( \+ dr_scans_said(F), catch(dr_align_words(F, AWs), _, fail) -> dr_by_line(UWs1, AWs, UWs2) ; UWs2 = UWs1 ), ( \+ dr_scans_said(F), catch(dr_chain_words(F, CHs), _, fail) -> dr_by_line(UWs2, CHs, UWs3) ; UWs3 = UWs2 ), ( \+ dr_scans_said(F), ( catch(dr_attr_redecl(F, ARs), _, fail) -> true ; catch(dr_anon_records(F, ARs), _, fail) ) -> dr_by_line(UWs3, ARs, UWs) ; UWs = UWs3 ), nb_setval('$dr_scans_said', F), dr_token_warns(SWs0, UWs, SWs1), ir_rc_places(F, SWs1, SWs),   % ... and the attributes that clang does not know (1.6.167), after a specifier's word of their line
    dr_token_warns(GWs0, TWs, GWs1), dr_token_warns(SWs, GWs1, GWs2),   % ... and the specifiers' own words (1.6.123), first on their line
    dr_pp_lex(F, LWs0, RWs), ( catch(dr_lit_macro_warns(F, RWs, LWs0, LWs1, MWs), _, fail) -> true ; LWs1 = LWs0, MWs = [] ), dr_token_warns(LWs1, MWs, LWs), dr_token_warns(LWs, GWs2, GWs9), dr_scan_split(F, GWs9, GWs8), exclude(dr_sys_word(F), GWs8, GWs),   % ... a literal's that a macro writes or is given among them (1.6.167)   % ... and the words of the file's text before them (1.6.124, the preprocessor's pp_warn_lex/4)
    ( nb_current('$ir_warnings', Ws12) -> dr_plain_warns(Ws12, F, Ws11) ; Ws11 = [] ), exclude(dr_macho_said(GWs), Ws11, Ws10), dr_after_errors(F, GWs, Ws10, Ws9a), dr_dep_members(F, Ws9a, Ws9b), dr_dep_pre(F, Ws9b, Ws9), dr_deprecated_place(F, Ws9, Ws8), exclude(dr_attr_refused(GWs), Ws8, Ws7), exclude(dr_sys_word(F), Ws7, Ws6),   % the words that an error before a function's end keeps or drops (1.6.173)   % ... less the lowering's word of an attribute whose arguments the tokens refuse (1.6.169)
      % _Generic's qualified associations (1.6.115), by line; a deprecated name's note in its file (1.6.124)
    dr_header_words(F, HWs0), dr_pp_pending(F, PWs0), partition(dr_header_pow, PWs0, PHs, PWs1), dr_header_merge(PHs, HWs0, F, HWs1), exclude(dr_sys_word(F), HWs1, HWs), exclude(dr_macho_said(HWs), Ws6, Ws), exclude(dr_sys_word(F), PWs1, PWs), findall(k(M, L), ( member(w(tokw(M, error), _, L), GWs) ; member(w(mnoted(tokw(M, error), _), _, L), GWs) ), EKs),   % ... and the preprocessor's of a system header, its #warning apart (1.6.176)
    (   ( Ws \== [] ; GWs \== [] ; PWs \== [] ; HWs \== [] ) -> nb_setval('$ir_warnings', []), ( catch(ccl_kb_unkeep(F), _, fail) -> true ; true ), ( nb_current('$dr_no_warnings', yes) -> include(dr_hard_word, GWs, EWs0), reverse(Ws, WsF), include(dr_hard_word, WsF, EWs1), dr_merge_by_line(EWs0, EWs1, EWs2), include(dr_hard_word, HWs, HEs), dr_header_merge(HEs, EWs2, F, EWs3), include(dr_hard_word, PWs, PEs), dr_pp_merge(PEs, EWs3, F, EWs4), dr_fold_place(EWs4, F, EWs6), dr_said_lines(EWs6, EWs5), dr_ir_warnings_(EWs5, F, none) ; reverse(Ws, Ws000), exclude(dr_err_tokens(EKs), Ws000, Ws00), dr_merge_by_line(GWs, Ws00, Ws0), dr_warn_by_place(Ws0, F, Ws1a), dr_fold_place(Ws1a, F, Ws1b), dr_brace_place(Ws1b, F, Ws1), dr_pp_merge(PWs, Ws1, F, Ws2a), dr_header_merge(HWs, Ws2a, F, Ws2e), dr_said_lines(Ws2e, Ws2b), ( ccl_lang(cpp), catch(dr_dt_sort(Ws2b, F, Ws2c), _, fail) -> true ; Ws2c = Ws2b ), ( ccl_lang(cpp), catch(dr_co_order(Ws2c, F, Ws2), _, fail) -> true ; Ws2 = Ws2c ), dr_ir_warnings_(Ws2, F, none) )   % -w silences no error of the tokens (1.6.169)
    ;   true ).
%% an error that the read or the lowering gave and the file's tokens tell too is said by the tokens, once (1.6.196)
dr_err_tokens(Ks, w(err(E, _), P, L)) :- P == none, Ks \== [], member(k(M, L1), Ks), ( integer(L1) -> L1 == L ; dr_line_file(L1, L) ), catch(( dr_dry(E, Ps), dr_parts_text(Ps, M1) ), _, fail), M1 == M, !.
%% THE WORDS OF THE TOKENS OF THE PROGRAM'S OWN HEADERS (1.6.196; clang's parser reads them where the #include stands): an unknown
%% attribute, one of a wrong subject or argument, `_Generic's association of a qualified type had no word in a header, where the
%% same line in the file had its own. Each own header's tokens are asked as the file's, once a build, under the lines that its run
%% skipped, each word at its place in the text (dr_pos_key/4), those after an error's place after the error. Its text's and its
%% specifiers' words are dr_own_text/1's
dr_header_words(F, HWs) :- ( nb_current('$dr_hscans_said', F0), F0 == F -> nb_getval('$dr_hscan_rest', Ws0) ; nb_setval('$dr_hscans_said', F), ( catch(dr_header_scans(F, Ws0), _, fail) -> true ; Ws0 = [] ) ),
    ( Ws0 \== [], nb_current('$dr_warn_upto', Up), integer(Up), nb_current('$dr_err_key', EK), EK \== none -> partition(dr_header_before(F, EK), Ws0, HWs, Rest) ; HWs = Ws0, Rest = [] ), nb_setval('$dr_hscan_rest', Rest).
dr_header_before(F, EK, w(_, P, L)) :- dr_pos_key(F, P, L, K), dr_key_less(K, EK).
dr_header_scans(F, Ws) :- nb_current('$pp_hsk', Hk), nb_current('$pp_skipped_of', F0), F0 == F, !, ( nb_current('$pp_skipped', Sk0) -> true ; Sk0 = [] ), ( nb_current('$dr_tok_file', T0) -> true ; T0 = none ),
    findall(K-W, ( member(H-Sk, Hk), nb_setval('$pp_skipped_of', H), nb_setval('$pp_skipped', Sk), dr_header_scan(H, Ws1), member(W0, Ws1), dr_header_word(W0, H, W), W = w(_, _, L), dr_pos_key(F, H, L, K) ), KWs0),
    nb_setval('$pp_skipped_of', F), nb_setval('$pp_skipped', Sk0), ( T0 == none -> true ; nb_setval('$dr_tok_file', T0) ), keysort(KWs0, KWs), findall(W, member(_-W, KWs), Ws).
dr_header_scans(_, []).
dr_header_word(w(X, _, L0), H, w(X, H, L)) :- dr_line_file(L0, L).
dr_header_scan(H, Ws) :- dr_scan_try(dr_generic_warns(H), G), dr_scan_try(dr_uattr_warns(H), U0), dr_scan_try(dr_macho_section_words(H), U1), dr_scan_try(dr_align_words(H), U2),
    dr_by_line(U0, U1, U3), dr_by_line(U3, U2, U), dr_token_warns(G, U, Ws).
dr_scan_try(G, Ws) :- ( catch(call(G, Ws0), _, fail) -> Ws = Ws0 ; Ws = [] ).
dr_header_merge([], Ws, _, Ws) :- !.
dr_header_merge([H|Hs], Ws, F, Out) :- H = w(_, P, L), dr_pos_key(F, P, L, K), ( append(Pre, [W|Post], Ws), dr_word_key(F, W, KW), \+ dr_key_less(KW, K) -> append(Pre, [H|Out1], Out), dr_header_merge(Hs, [W|Post], F, Out1) ; append(Ws, [H|Hs], Out) ).
dr_header_pow(w(X, P, _)) :- P \== none, compound(X), arg(2, X, ' [-Wxor-used-as-pow]').   % a word that the run says at its end, a header's at its place
dr_word_key(F, W, K) :- W = w(X, Q, L), ( compound(X), functor(X, ppw, _), integer(L) -> dr_pos_key(F, Q, L, K) ; catch(dr_emit_key(F, W, K), _, fail) ), !.
%% ... a word at a line that carries its file is that file's (1.6.196, ccl_line_code/3)
dr_plain_warns([], _, []).
dr_plain_warns([w(X0, P0, C)|Ws0], F, [w(X, P, L)|Ws]) :- !, ( ccl_line_plain(C, P1, L) -> ( P1 == F -> P = none ; P = P1 ) ; P = P0, L = C ), ccl_plain_lines(X0, X), dr_plain_warns(Ws0, F, Ws).
dr_plain_warns([W|Ws0], F, [W|Ws]) :- dr_plain_warns(Ws0, F, Ws).
%% AFTER AN ERROR OF THE UNIT, A FUNCTION THAT ENDS AFTER IT IS NOT WALKED (1.6.173; clang's AnalysisBasedWarnings::IssueWarnings
%% at each body's end, Sema::hasUncompilableErrorOccurred): the words that clang holds to the body's end are all said, those in
%% code that no path reaches among them ('$ir_dead_warns', ir_warn_held_dead/1), and the CFG's own are not -- `non-void function
%% does not return a value' of a function whose closing brace comes after the error's line. The error is the file's: a word of
%% its tokens or of the lowering that the build goes on from (dr_hard_word/1), at its line, or the lowering's error that ended
%% the build ('$dr_unit_err'), in its function and at its line. The words in code that no path reaches were dropped, and a
%% function after the error said its end's word
dr_after_errors(F, GWs, Ws0, Ws) :- dr_unit_errors(F, GWs, Ws0, Es, EF),
    ( nb_current('$ir_dead_warns', Ds0), Ds0 \== [] -> reverse(Ds0, Ds1), dr_dead_now(F, Ds1, Ds), findall(C-W, ( member(d(W, Fn, FL), Ds), dr_err_before_end(F, Es, EF, Fn, FL, W), dr_fn_close(F, FL, C) ), Ks) ; Ks = [] ),
    ( Es == [], EF == none -> Ws00 = Ws0 ; exclude(dr_end_after_error(F, Es, EF), Ws0, Ws00) ),
    findall(K, ( ( member(W0, GWs) ; member(W0, Ws0) ), W0 = w(_, P0, L0), integer(L0), dr_error_word(W0), dr_pos_key(F, P0, L0, K) ), EKs), ( EKs == [] -> Ws1 = Ws00 ; exclude(dr_end_after_key(F, EKs), Ws00, Ws1) ),
    ( Ks == [] -> Ws = Ws1 ; reverse(Ws1, Fwd), dr_dead_insert(Ks, Fwd, Fwd1), reverse(Fwd1, Ws) ).
dr_unit_errors(F, GWs, Ws, Es, EF) :- findall(E, ( ( member(W, GWs) ; member(W, Ws) ), dr_error_word(W), W = w(_, P, E), P == none, integer(E) ), Es0), sort(Es0, Es),
    ( nb_current('$dr_unit_err', e(Fn, L, File)) -> ( File == F -> EF = e(Fn, L) ; EF = e(Fn, none) ) ; EF = none ).
dr_err_before_end(_, _, e(Fn0, _), Fn, _, _) :- Fn0 == Fn, !.   % the function that the lowering's error ended
dr_err_before_end(F, Es, EF, _, FL, w(_, P, _)) :- P == none, dr_fn_close(F, FL, C), ( member(E, Es), E < C -> true ; EF = e(_, EL), integer(EL), EL < C ), !.
%% ... a word that is an error: one that the build goes on from, or one whose words are an error's -- an attribute's argument
%% that the file's tokens refuse, `'aligned' attribute requires an integer constant'
dr_error_word(W) :- dr_hard_word(W), !.
dr_error_word(w(What, _, _)) :- catch(once(dr_warn_words(What, _, Fl)), _, fail), ( Fl == error ; dr_err_flag(Fl) ; Fl = hard(_), dr_warn_state_fl(Fl, error) ), !.
dr_end_after_error(F, Es, EF, w(return_type(_, N, L0), P, _)) :- ( EF = e(Fn, _), Fn == N -> true ; P == none, \+ ( atom(N), catch('$ir_hfile'(N, P1), _, fail), atom(P1) ), dr_fn_close(F, L0, C), ( member(E, Es), ( E < C -> true ; E =:= C, E >= L0 ) -> true ; EF = e(_, EL), integer(EL), EL < C ) ), !.   % ... or on its one line (1.6.196); a header's body is dr_end_after_key/3's (1.6.209: its line was held to the file's)
%% ... AND WHERE THE ERROR OR THE BODY IS A HEADER'S (1.6.208): by their places in the unit, the #includes that lead to each and its line, a body's
%% its closing brace's -- `int f(void) { return 1 +; }' in the program's own header, whose own end and each later one of the header and
%% of the file said its word
dr_end_after_key(F, EKs, w(return_type(_, N, L0), _, _)) :- ( atom(N), catch('$ir_hfile'(N, P), _, fail), atom(P) -> true ; P = F ), ( ccl_line_plain(L0, _, L1) -> true ; L1 = L0 ), dr_fn_close(P, L1, C), dr_pos_key(F, P, C, K),
    member(E, EKs), \+ dr_key_less(K, E), !.
dr_fn_close(F, L0, C) :- catch(dr_close_line(F, L0, C0), _, fail), !, C = C0.
dr_fn_close(_, L0, L0).
%% ... the words of a function whose end comes after the error's line wait for the call after the error, as clang says them at
%% the body's end ('$dr_warn_upto', dr_scans_before/2): `if (0) a[5] = 1;' before the call of labs with no declaration
dr_dead_now(F, Ds, Now) :- nb_current('$dr_warn_upto', Up), integer(Up), !, partition(dr_dead_ends_by(F, Up), Ds, Now, Later), reverse(Later, Later1), nb_setval('$ir_dead_warns', Later1).
dr_dead_now(_, Ds, Ds) :- nb_setval('$ir_dead_warns', []).
dr_dead_ends_by(F, Up, d(w(_, P, _), _, FL)) :- P == none, dr_fn_close(F, FL, C), C =< Up.
%% ... each at its function's closing brace's line C among the lowering's words of its file, after the last of them that is not
%% later: clang says them at the body's end, after the body's error and its other words (`labs(argc)' with no declaration)
dr_dead_insert([], Fwd, Fwd).
dr_dead_insert([C-K|Ks], Fwd0, Fwd) :- K = w(_, P, _), ( append(Pre, [W|Post], Fwd0), W = w(_, P1, L1), P1 == P, integer(L1), L1 > C, \+ ( member(w(_, P2, L2), Pre), P2 == P, integer(L2), L2 > C ) -> append(Pre, [K, W|Post], Fwd1) ; append(Fwd0, [K], Fwd1) ), dr_dead_insert(Ks, Fwd1, Fwd).
dr_hard_word(w(What, _, _)) :- ( What = tokw(_, Fl) ; What = mnoted(tokw(_, Fl), _) ; What = lexw(_, Fl) ; What = mnoted(lexw(_, Fl), _) ), dr_err_flag(Fl), !.
dr_hard_word(w(tokw(_, error), _, _)).
dr_hard_word(w(lexw(_, error), _, _)).   % ... and a literal's error, which -w does not silence (1.6.196)
dr_hard_word(w(mnoted(lexw(_, error), _), _, _)).
dr_hard_word(w(err(_, _), _, _)).   % ... and an error that the build goes on from (1.6.196, ir_rc_note/1)
dr_hard_word(w(mnoted(tokw(_, error), _), _, _)).
dr_hard_word(w(ord(_, X), P, L)) :- dr_hard_word(w(X, P, L)).   % (1.6.196, dr_said_order/3)
dr_hard_word(w(ppw(_, error), _, _)).   % ... the preprocessor's, in a system header's lines too (1.6.204)
dr_hard_word(w(ppw(_, error, _), _, _)).
dr_hard_word(w(undeclared_lib(_), _, _)).   % ... and the lowering's error that it goes on from (1.6.170)
dr_hard_word(w(undeclared_fn(_), _, _)).   % ... and a name that nothing declares (1.6.173)
dr_hard_word(w(chained_cmp(_, _), _, _)) :- dr_warn_state_fl(hard(' [-Wparentheses]'), error).   % ... and a chained comparison (1.6.196), a read's note before its place is found too, but where -Wno-parentheses or -Wno-error= took the error
dr_hard_word(w(fold_now(W, _), P, L)) :- dr_hard_word(w(W, P, L)).
dr_hard_word(w(macho_section(_), _, _)).   % ... and a Darwin target's section that Mach-O refuses (1.6.173)
%% A CHAINED COMPARISON IS CLANG 23'S ERROR (1.6.196; C17 6.5.8/6, `a < b < c' compares the truth value of `a < b' with c; clang's
%% DiagnoseChainedComparison, `chained comparison 'X < Y < Z' does not behave the same as a mathematical expression
%% [-Wparentheses]', a warning that is an error by default): each relational operator whose left operand is one in no
%% parentheses, at the second operator, with its macro's note -- `(a < b) < c', `a < b == c' and `a < (b < c)' none. IN C
%% the file's tokens say it alone, `<' being no bracket there, so that an enumerator's value, a bound and a global's
%% initializer, which the read folds, have it too; with the macros' bodies in place where the file names a macro that could write
%% one: an argument that a macro drops is no expression. In C++, and in C with a macro file, whose types write `num<int> z' and calls
%% `get<0>(t)', the lowering's candidate (chain/3, ir_cmp_warn/5) is confirmed by them. `-Wno-error=parentheses' makes a warning of it, `-Wno-parentheses' silences it. It was built with no word
dr_chain_words(F, Ws) :- \+ ccl_lang(cpp), \+ nb_current('$ccl_macro_file', yes), dr_tok_file(F, Ts), dr_chain_scan(Ts, none, [none], C0), ( C0 == [], \+ dr_macro_holds(F, rel) -> fail ; true ),
    dr_used_macros(F, Us), ( Us == [] -> Cs = C0 ; dr_xtok_file(F, Xs, _) -> dr_chain_scan(Xs, none, [none], Cs) ; Cs = C0 ), Cs \== [],
    findall(W, ( member(c(A, B, LT), Cs), dr_chain_text(A, B, M), dr_uattr_emit(M, err(' [-Wparentheses]'), LT, W) ), Ws).
dr_chain_text(A, B, M) :- atomic_list_concat(['chained comparison \'X ', A, ' Y ', B, ' Z\' does not behave the same as a mathematical expression'], M).
dr_chain_scan([], _, _, []).
dr_chain_scan([T|Ts], P, [Op|St], Cs) :- ( T = tok(p, X, LT), dr_chain_step(X, LT, P, Op, St, St1, Cs, Cs1) -> true ; St1 = [Op|St], Cs1 = Cs ), dr_chain_scan(Ts, T, St1, Cs1).
dr_chain_step(X, _, _, Op, St, [none, Op|St], Cs, Cs) :- memberchk(X, ['(', '[', '{']), !.
dr_chain_step(X, _, _, Op, St, St2, Cs, Cs) :- memberchk(X, [')', ']', '}']), !, ( St == [] -> St1 = [Op] ; St1 = St ), ( X == '}' -> St1 = [_|S], St2 = [none|S] ; St2 = St1 ).
dr_chain_step(X, LT, P, Op, St, [X|St], Cs, Cs1) :- memberchk(X, ['<', '>', '<=', '>=']), P \== none, \+ ( P = tok(p, O, _), \+ memberchk(O, [')', ']', '}', '++', '--']) ), !, ( Op == none -> Cs = Cs1 ; Cs = [c(Op, X, LT)|Cs1] ).
dr_chain_step(X, _, P, _, St, [none|St], Cs, Cs) :- memberchk(X, [',', ';', '?', ':', '=', '+=', '-=', '*=', '/=', '%=', '<<=', '>>=', '&=', '|=', '^=', '==', '!=', '&&', '||', '^', '|', '&']), ( X == '&' -> P \== none, dr_operand_end(P) ; true ).
%% ... a relational operator that no parentheses of the body hold
dr_chain_open([T|Ts], D) :- ( D =:= 0, T = tok(p, X, _), memberchk(X, ['<', '>', '<=', '>=']) -> true ; dr_tok_depth(T, D, D1), dr_chain_open(Ts, D1) ).
%% a warning that is an error by default (1.6.196): err(Flag), an error with the flag's words as they stand, unless `-Wno-error='
%% of its group makes a warning of it, or `-WNAME' after `-Wno-NAME'; -w leaves an error
dr_err_flag(err(Fl)) :- dr_err_state(Fl, error).
dr_err_state(Fl, St) :- atom_concat(' [-W', R, Fl), atom_concat(N, ']', R), ( nb_current('$dr_wacts', [A|As]) -> foldl(dr_wact(N), [A|As], s(error, false, false), s(Sv, _, _)) ; Sv = error ), ( Sv == ignored -> St = off ; St = Sv ).
%% A DARWIN TARGET'S SECTION THAT MACH-O REFUSES, FROM THE FILE'S TOKENS (1.6.173; clang's Sema, at each declaration that writes
%% it): `__attribute__((section("x")))' of a class's static member, a prototype, an extern object, a static local and every
%% other declaration is `argument to 'section' attribute is not valid for this target: mach-o section specifier requires a
%% segment and section separated by a comma' at the string's line (ir_macho_section_fault/2); the lowering's word of the same
%% place goes (dr_macho_said/2). The lowering said the first one of a file's declarations and ended the build
dr_macho_section_words(F, Ws) :- catch(pp_os(darwin), _, fail), dr_tok_file(F, Ts0), ( dr_macho_by_macro(F, Ts0), catch(dr_xtok_file(F, Xs, _), _, fail) -> Ts = Xs ; Ts = Ts0 ),
    findall(W, dr_macho_section_word(Ts, W), Ws0), Ws0 \== [], !, msort(Ws0, Ws1), dr_ws_by_line(Ws1, Ws).
dr_macho_section_words(_, []).
%% ... A SECTION THAT A MACRO WRITES (1.6.174): `section(SECNAME)' over `#define SECNAME "s"', or an attribute that a macro's body
%% holds, is read in the file's tokens after their expansion, and the word says clang's note `expanded from macro 'SECNAME''
%% at the macro's line (dr_uattr_emit/4); the lowering said it with no note, `-w' or not
dr_macho_by_macro(_, Ts) :- append(_, [tok(id, N, _), tok(p, '(', _), tok(id, _, _)|_], Ts), memberchk(N, [section, '__section__']), !.
dr_macho_by_macro(F, _) :- ( dr_macro_holds(F, attr) -> true ; dr_macro_holds(F, words([section, '__section__'])) ).
%% AN ALIGNMENT'S ARGUMENT, IN CLANG'S WORDS (1.6.174; clang's Sema::AddAlignedAttr): GCC's `aligned(E)' -- in __attribute__ or
%% [[gnu::aligned(E)]], of an object, a member, a parameter, a typedef, a record -- and C's `_Alignas(E)', C23's `alignas(E)':
%% a value that is not a power of 2 is `requested alignment is not a power of 2' -- 0 too, but `_Alignas(0)', which C takes --,
%% one past 2^32 `requested alignment must be 4294967296 bytes or smaller', and a floating value, a string or an object's value
%% `'aligned' attribute requires integer constant', each at the attribute's name; a value that the constant evaluation does not
%% reach says nothing. Each was taken, the layout's alignment the value. IN C++ TOO (1.6.175), where a const integer of a constant
%% initializer is a constant, a variable that is not const says clang++'s notes `read of non-const variable 'g' is not allowed in
%% a constant expression' at the argument's place and `declared here' at its own, a const one of no constant initializer
%% `initializer of 'ci' is not a constant expression', and a floating variable none
dr_align_words(F, Ws) :- dr_tok_file(F, Ts0), ( dr_align_by_macro(F, Ts0), catch(dr_xtok_file(F, Xs, _), _, fail) -> Ts = Xs ; Ts = Ts0 ),
    dr_file_enums(Ts0, Es), nb_setval('$dr_align_file', f(Ts0, Es)), nb_setval('$dr_align_src', F),
    findall(W, dr_align_word(Ts, W), Ws0), nb_setval('$dr_align_file', none), nb_setval('$dr_align_src', none), Ws0 \== [], !, msort(Ws0, Ws1), dr_ws_by_line(Ws1, Ws).
dr_align_words(_, []).
dr_align_by_macro(_, Ts) :- append(_, [tok(id, N, _), tok(p, '(', _), tok(id, _, _)|_], Ts), memberchk(N, [aligned, '__aligned__', '_Alignas', alignas]), !.
dr_align_by_macro(F, _) :- ( dr_macro_holds(F, attr) -> true ; dr_macro_holds(F, words([aligned, '__aligned__', '_Alignas', alignas])) ).   % ... and one whose body is the attribute's name and its argument, `#define B aligned(3)' in `__attribute__((B))' (1.6.196)
dr_align_word(Ts, W) :- append(_, [tok(id, A, _), tok(p, '(', _), tok(p, '(', _)|R0], Ts), memberchk(A, ['__attribute__', '__attribute']), dr_uattr_take(R0, 0, In, _),
    append(_, [tok(id, N, NL), tok(p, '(', _)|R1], In), memberchk(N, [aligned, '__aligned__']), dr_group(R1, 0, [], Args, _, _), dr_align_check(gnu, Args, NL, W).
dr_align_word(Ts, W) :- append(_, [tok(id, G, _)|R0], Ts), memberchk(G, [gnu, '__gnu__']), ( R0 = [tok(p, '::', _)|R1] -> true ; R0 = [tok(p, ':', _), tok(p, ':', _)|R1] ),
    R1 = [tok(id, N, NL), tok(p, '(', _)|R2], memberchk(N, [aligned, '__aligned__']), dr_group(R2, 0, [], Args, _, _), dr_align_check(gnu, Args, NL, W).
dr_align_word(Ts, W) :- append(_, [tok(K, N, NL), tok(p, '(', _)|R1], Ts), memberchk(K, [id, kw]), ( N == '_Alignas' -> true ; N == alignas, ( ccl_lang(cpp) ; ccl_c_at_least(23) ) ), dr_group(R1, 0, [], Args, _, _), dr_align_check(alignas, Args, NL, W).   % C++'s keyword (1.6.175)
dr_align_check(K, Args, NL, W) :- Args \== [], \+ dr_align_top_comma(Args, 0),
    (   Args = [tok(str, _, _)|_] -> M = '\'aligned\' attribute requires integer constant'
    ;   catch(phrase(ccl_cond_expr(E), Args), _, fail),
        dr_align_enums(E, E1),
        (   catch(ccl_lang(cpp), _, fail), dr_align_cpp_var(E1, Nt) -> M = '\'aligned\' attribute requires integer constant'   % C++'s variable that is no constant (1.6.175)
        ;   \+ catch(ccl_lang(cpp), _, fail), dr_align_file_object(E1) -> M = '\'aligned\' attribute requires integer constant'   % C's const object is no integer constant, which the evaluation folds
        ;   \+ catch(ccl_lang(cpp), _, fail), E1 = comma(_, _) -> M = '\'aligned\' attribute requires integer constant'   % ... nor C's comma, in parentheses (1.6.184)
        ;   catch(ccl_const_eval(E1, V), _, fail) -> ( integer(V) -> dr_align_value(K, V, M) ; M = '\'aligned\' attribute requires integer constant' )
        ;   ( dr_align_object(E1) ; dr_align_float(E1) ) -> M = '\'aligned\' attribute requires integer constant' ) ),
    dr_uattr_emit(M, error, NL, W0),
    ( nonvar(Nt), Nt \== none, W0 = w(tokw(M, error), P, L), nb_current('$dr_align_src', F), atom(F), dr_align_var_notes(Nt, F, L, Ns) -> W = w(mnoted(tokw(M, error), Ns), P, L) ; W = W0 ).
%% ... a comma of the argument's own level is no argument of one; one in parentheses is C's comma, no integer constant in C
%% (1.6.184): it was taken with no word
dr_align_top_comma([tok(p, ',', _)|_], 0) :- !.
dr_align_top_comma([tok(p, P, _)|Ts], D) :- memberchk(P, ['(', '[', '{']), !, D1 is D + 1, dr_align_top_comma(Ts, D1).
dr_align_top_comma([tok(p, P, _)|Ts], D) :- memberchk(P, [')', ']', '}']), !, D1 is D - 1, dr_align_top_comma(Ts, D1).
dr_align_top_comma([_|Ts], D) :- dr_align_top_comma(Ts, D).
%% ... C++'s variable in the argument (1.6.175): the first name that the file declares with a scalar type, `none' for a floating
%% one, nc(N, DL) for one that is not const, ni(N, DL) for a const integer whose initializer the evaluation does not reach; and
%% clang++'s two notes of each, said as a word's own (dr_mnote_one/1)
dr_align_var_notes(nc(N, DL), F, L, [t(F, L, T), t(F, DL, 'declared here')]) :- atomic_list_concat(['read of non-const variable \'', N, '\' is not allowed in a constant expression'], T).
dr_align_var_notes(ni(N, DL), F, L, [t(F, L, T), t(F, DL, 'declared here')]) :- atomic_list_concat(['initializer of \'', N, '\' is not a constant expression'], T).
dr_align_cpp_var(E, Nt) :- nb_current('$dr_align_file', f(Ts, _)), dr_align_id(E, N), atom(N), dr_file_decl(Ts, N, Kw, Pre, DL), !,
    (   memberchk(Kw, [float, double]) -> Nt = none
    ;   \+ dr_const_decl(Pre) -> Nt = nc(N, DL)
    ;   \+ catch(ccl_const_eval(E, _), _, fail) -> Nt = ni(N, DL) ).
dr_align_value(K, V, M) :- ( K == alignas, V =:= 0 -> fail ; V =< 0 -> M = 'requested alignment is not a power of 2' ; V /\ (V - 1) =\= 0 -> M = 'requested alignment is not a power of 2' ; V > 4294967296 -> M = 'requested alignment must be 4294967296 bytes or smaller' ).
%% ... an argument whose value is an object's or a function's, which no constant evaluation gives
dr_align_object(E) :- dr_align_cx_call(E), !, fail.   % C++'s call of a constexpr function is a constant, `alignas(f(7))' (1.6.214)
dr_align_object(E) :- dr_align_id(E, N), atom(N), ( catch(ccl_type_of(id(N), T), _, fail), T \== unknown -> true ; nb_current('$dr_align_file', f(Ts, _)), ( dr_file_object(Ts, N) ; dr_file_fn(Ts, N) ) ), !.
dr_align_cx_call(E) :- catch(ccl_lang(cpp), _, fail), nb_current('$dr_align_file', f(Ts, _)), ck_sub_term(X, E), compound(X), X = call(F, _), ( F = id(N) ; F = scoped(_, N) ), atom(N), append(Pre, [tok(id, N, _), tok(p, '(', _)|_], Ts), dr_constexpr_decl(Pre), !.
%% ... an object that the file declares with a scalar type's word before its name, `int x = 4;', `const int k = 8;': a build that
%% the store serves leaves no table of the unit's names for the scans
dr_file_object(Ts, N) :- dr_file_decl(Ts, N, _, Pre, _), \+ dr_constexpr_decl(Pre), !.
%% ... a function that the file declares with a scalar or void result, `int fn();', a name that is no constant (1.6.175)
dr_file_fn(Ts, N) :- append(_, [tok(kw, K, _), tok(id, N, _), tok(p, '(', _)|_], Ts), ( dr_scalar_kw(K) ; K == void ), !.
%% ... the declaration of a name: its scalar type's word, the tokens before it and the name's place; a later declarator of a list
%% too, `long lg = 32, lh = 3;' (1.6.175), its head back to the last `;', `{' or `}'
dr_file_decl(Ts, N, K, Pre, NL) :- append(Pre, [tok(kw, K, _), tok(id, N, NL), tok(p, P, _)|_], Ts), dr_scalar_kw(K), memberchk(P, ['=', ';', ',', '[']), \+ dr_spec_in(Pre, [typedef]), !.   % a typedef's name is no object (1.6.175)
dr_file_decl(Ts, N, K, Pre, NL) :- append(Pre0, [tok(p, ',', _), tok(id, N, NL), tok(p, P, _)|_], Ts), memberchk(P, ['=', ';', ',', '[']), reverse(Pre0, Rs), dr_align_decl_head(Rs, 0, K, Pre), \+ dr_spec_in(Pre, [typedef]), !.
dr_scalar_kw(K) :- memberchk(K, [int, char, short, long, float, double, unsigned, signed, '_Bool', bool]).
dr_align_decl_head([tok(p, P, _)|_], 0, _, _) :- memberchk(P, [';', '{', '}']), !, fail.
dr_align_decl_head([tok(p, ')', _)|Rs], D, K, Pre) :- !, D1 is D + 1, dr_align_decl_head(Rs, D1, K, Pre).
dr_align_decl_head([tok(p, '(', _)|Rs], D, K, Pre) :- !, D > 0, D1 is D - 1, dr_align_decl_head(Rs, D1, K, Pre).
dr_align_decl_head([tok(kw, K, _)|Rs], 0, K, Pre) :- dr_scalar_kw(K), \+ ( Rs = [tok(kw, K2, _)|_], dr_scalar_kw(K2) ), !, reverse(Rs, Pre).
dr_align_decl_head([_|Rs], D, K, Pre) :- dr_align_decl_head(Rs, D, K, Pre).
%% ... C++'s const integer and a typedef: a word of the specifiers back to the last `;', `{' or `}'
dr_const_decl(Pre) :- dr_spec_in(Pre, [const, constexpr]).
dr_spec_in(Pre, Ws) :- reverse(Pre, Rs), dr_spec_back(Rs, Ws).
dr_spec_back([tok(p, P, _)|_], _) :- memberchk(P, [';', '{', '}']), !, fail.
dr_spec_back([tok(_, C, _)|_], Ws) :- memberchk(C, Ws), !.
dr_spec_back([_|Rs], Ws) :- dr_spec_back(Rs, Ws).
dr_align_file_object(E) :- nb_current('$dr_align_file', f(Ts, _)), dr_align_id(E, N), atom(N), dr_file_object(Ts, N), !.
%% ... C23's constexpr object is one: its specifiers, back to the last `;', `{' or `}'
dr_constexpr_decl(Pre) :- reverse(Pre, Rs), dr_constexpr_back(Rs).
dr_constexpr_back([tok(p, P, _)|_]) :- memberchk(P, [';', '{', '}']), !, fail.
dr_constexpr_back([tok(_, constexpr, _)|_]) :- !.
dr_constexpr_back([_|Rs]) :- dr_constexpr_back(Rs).
%% ... AND THE FILE'S OWN ENUMERATORS BY THEIR VALUES, from its tokens: `enum E { P = 2, Q, R = Q * 2 + 1 }', each value its
%% expression's or the last one's next, for the same reason; and C23's constexpr objects of a scalar type by their initializers'
%% values, `constexpr int k3 = 3;' (1.6.174: a build that the store served said nothing of `alignas(k3)')
dr_file_enums(Ts, Es) :- findall(Body, ( append(_, [tok(kw, enum, _)|R0], Ts), ( R0 = [tok(id, _, _), tok(p, '{', _)|R1] -> true ; R0 = [tok(p, '{', _)|R1] ), dr_brace_body(R1, 0, [], Body) ), Bodies),
    foldl(dr_enum_body, Bodies, [], Es1),
    findall(N-Init, ( dr_constexpr_object(Ts, no, N, R), dr_init_toks(R, 0, Init) ), Ps),
    foldl(dr_constexpr_val, Ps, Es1, Es).
%% each of them, one walk of the tokens with the word met or not since the last `;', `{' or `}' (1.6.196): the tokens before each
%% object of the file were turned about to look for it, 500 functions 495 times the whole file
dr_constexpr_object([tok(kw, K, _), tok(id, N, _), tok(p, '=', _)|R], yes, N, R) :- dr_scalar_kw(K).
dr_constexpr_object([T|Ts], S0, N, R) :-
    ( T = tok(p, P, _), memberchk(P, [';', '{', '}']) -> S = no ; T = tok(_, constexpr, _) -> S = yes ; S = S0 ), dr_constexpr_object(Ts, S, N, R).
dr_init_toks([T|_], 0, []) :- T = tok(p, P, _), memberchk(P, [',', ';']), !.
dr_init_toks([T|Ts], D, [T|Is]) :- ( T = tok(p, P, _), memberchk(P, ['(', '[', '{']) -> D1 is D + 1 ; T = tok(p, P, _), memberchk(P, [')', ']', '}']) -> D1 is D - 1 ; D1 = D ), dr_init_toks(Ts, D1, Is).
dr_constexpr_val(N-Init, Es0, Es) :- ( catch(phrase(ccl_cond_expr(E0), Init), _, fail), dr_align_enums_in(Es0, E0, E1), catch(ccl_const_eval(E1, V), _, fail), integer(V) -> Es = [N-V|Es0] ; Es = Es0 ).
dr_brace_body([tok(p, '}', _)|_], 0, Acc, Body) :- !, reverse(Acc, Body).
dr_brace_body([T|Ts], D, Acc, Body) :- ( T = tok(p, P, _), memberchk(P, ['(', '[', '{']) -> D1 is D + 1 ; T = tok(p, P, _), memberchk(P, [')', ']', '}']) -> D1 is D - 1 ; D1 = D ), dr_brace_body(Ts, D1, [T|Acc], Body).
dr_enum_body(Body, Es0, Es) :- dr_top_split(Body, Items), dr_enum_items(Items, -1, Es0, Es).
dr_enum_items([], _, Es, Es).
dr_enum_items([[tok(id, N, _)|Rest]|Is], Prev, Es0, Es) :- !,
    (   Rest = [tok(p, '=', _)|Xs], catch(phrase(ccl_cond_expr(E0), Xs), _, fail), dr_align_enums_in(Es0, E0, E1), catch(ccl_const_eval(E1, V), _, fail), integer(V) -> true
    ;   Rest == [], integer(Prev) -> V is Prev + 1
    ;   V = none ),
    ( integer(V) -> Es1 = [N-V|Es0] ; Es1 = Es0 ), dr_enum_items(Is, V, Es1, Es).
dr_enum_items([_|Is], _, Es0, Es) :- dr_enum_items(Is, none, Es0, Es).
dr_top_split(Ts, Items) :- dr_top_split_(Ts, 0, [], Items).
dr_top_split_([], _, Acc, Items) :- !, ( Acc == [] -> Items = [] ; reverse(Acc, I), Items = [I] ).
dr_top_split_([tok(p, ',', _)|Ts], 0, Acc, [I|Items]) :- !, reverse(Acc, I), dr_top_split_(Ts, 0, [], Items).
dr_top_split_([T|Ts], D, Acc, Items) :- ( T = tok(p, P, _), memberchk(P, ['(', '[', '{']) -> D1 is D + 1 ; T = tok(p, P, _), memberchk(P, [')', ']', '}']) -> D1 is D - 1 ; D1 = D ), dr_top_split_(Ts, D1, [T|Acc], Items).
dr_align_float(E) :- ( E = float(_) -> true ; compound(E), E =.. [_|As], member(A, As), dr_align_float(A) ), !.
%% ... the file's enumerators by their values: the scope that the build leaves may hold a frame's name of theirs
dr_align_enums(E0, E) :- ( nb_current('$dr_align_file', f(_, Es)) -> true ; Es = [] ), dr_align_enums_in(Es, E0, E).
dr_align_enums_in(Es, id(N), int(V)) :- atom(N), ( memberchk(N-V, Es) -> true ; catch(ccl_enum_value(N, V), _, fail) ), integer(V), !.
dr_align_enums_in(_, E, E) :- \+ compound(E), !.
dr_align_enums_in(Es, E0, E) :- E0 =.. [F|As0], maplist(dr_align_enums_in(Es), As0, As), E =.. [F|As].
dr_align_id(id(N), N).
dr_align_id(E, N) :- compound(E), E \= id(_), E =.. [_|As], member(A, As), dr_align_id(A, N).
dr_macho_section_word(Ts, W) :- append(_, [tok(id, A, _), tok(p, '(', _), tok(p, '(', _)|R0], Ts), memberchk(A, ['__attribute__', '__attribute']), dr_uattr_take(R0, 0, In, _),
    append(_, [tok(id, N, _), tok(p, '(', _)|R1], In), memberchk(N, [section, '__section__']), append(Ss, [tok(p, ')', _)|_], R1), Ss = [tok(str, _, SL)|_],
    forall(member(X, Ss), X = tok(str, _, _)), findall(C, ( member(tok(str, V, _), Ss), ( atom(V) -> atom_codes(V, Cs) ; Cs = V ), member(C, Cs) ), All),
    catch(ir_macho_section_fault(All, M0), _, fail), dr_warn_words(macho_section(M0), M, error), dr_uattr_emit(M, error, SL, W).
dr_macho_section_word(Ts, W) :- append(_, [tok(id, G, _)|R0], Ts), memberchk(G, [gnu, '__gnu__']),   % ... and C23's and C++'s `[[gnu::section("x")]]'
    ( R0 = [tok(p, '::', _)|R1] -> true ; R0 = [tok(p, ':', _), tok(p, ':', _)|R1] ), R1 = [tok(id, N, _), tok(p, '(', _)|R2], memberchk(N, [section, '__section__']),
    append(Ss, [tok(p, ')', _)|_], R2), Ss = [tok(str, _, SL)|_],
    forall(member(X, Ss), X = tok(str, _, _)), findall(C, ( member(tok(str, V, _), Ss), ( atom(V) -> atom_codes(V, Cs) ; Cs = V ), member(C, Cs) ), All),
    catch(ir_macho_section_fault(All, M0), _, fail), dr_warn_words(macho_section(M0), M, error), dr_uattr_emit(M, error, SL, W).
dr_ws_by_line(Ws0, Ws) :- findall(L-W, ( member(W, Ws0), arg(3, W, L0), ( integer(L0) -> L = L0 ; dr_line_file(L0, L) ) ), LWs), keysort(LWs, S), findall(W, member(_-W, S), Ws).
dr_by_line(As, [], As) :- !.
dr_by_line(As, [B|Bs], Cs) :- arg(3, B, LB0), dr_line_file(LB0, LB), ( append(Pre, [A|Post], As), arg(3, A, LA0), dr_line_file(LA0, LA), LA > LB -> append(Pre, [B, A|Post], As1) ; append(As, [B], As1) ), !, dr_by_line(As1, Bs, Cs).
dr_macho_said(GWs, w(macho_section(M0), P, L)) :- dr_warn_words(macho_section(M0), M, error), member(G, GWs), ( G = w(tokw(M1, error), P1, L1) ; G = w(mnoted(tokw(M1, error), _), P1, L1) ), M1 == M, ( P == none -> true ; P1 == P ),   % ... or in the program's own header (1.6.199)
    ( integer(L1) -> L2 = L1 ; dr_line_file(L1, L2) ), L2 == L, !.
%% the lowering's error that ended the build, in its function, its line and its file, for the words of the bodies that end after it
dr_unit_err_note(F, E) :- ( E = error(not_lowered(_), where(Fn, line(L))), integer(L) -> ( nb_current('$ir_fail_file', P), atom(P), P \== none, P \== F -> File = P ; atom(Fn), catch('$ir_hfile'(Fn, P1), _, fail), atom(P1) -> File = P1 ; File = F ), nb_setval('$dr_unit_err', e(Fn, L, File)) ; true ).
%% an attribute that an error of its arguments dropped has no word of its own more: `warn_unused_result(1)' before a function
%% of no value is clang's `expected string literal' alone
dr_attr_refused(GWs, w(attr_void(A), P, L)) :- P == none, member(G, GWs), ( G = w(tokw(M, error), _, L1) ; G = w(mnoted(tokw(M, error), _), _, L1) ), L1 == L, atomic_list_concat(['\'', A, '\' attribute'], Q), sub_atom(M, _, _, _, Q), !.
%% THE WORDS OF THE FILE'S TOKENS ARE SAID ONCE A BUILD (1.6.167): a build that ends in an error says its warnings before the
%% error and asks for the rest after it, and the scans of the file's tokens, which no lowering holds, gave their words again --
%% `const const int d;' before a call of an undeclared function said `duplicate 'const'' twice
dr_scans_said(F) :- nb_current('$dr_scans_said', F0), F0 == F.
%% ... AND THOSE AFTER THE ERROR'S LINE ARE SAID AFTER THE ERROR (1.6.167; clang's parser goes on after an error): the error's
%% printer asks for the build's warnings first (dr_scans_before/2, from dr_error_as/4), the words of the file's tokens and text
%% up to its line with the lowering's, which ended there; the rest are kept ('$dr_scan_rest') for the call after the error. An
%% error with no line, or in another file, has them all before it, as they were. `__attribute__((noretrun)) void g(void);'
%% after a call of an undeclared function was said before the call's error
dr_scans_before(F, L) :- nb_current('$dr_err_pending', F0), atom(F0), F0 \== none, !, nb_setval('$dr_err_pending', none),
    ( integer(L), L > 0, catch(dr_pos_key(F0, F, L, EK), _, fail) -> true ; EK = none ), nb_setval('$dr_err_key', EK), ( F0 == F, integer(L), L > 0 -> Up = L ; EK = [Up, _|_] -> true ; Up = 1000000000 ),   % ... and an error of an own header is at its #include's line in the file (1.6.196)
    dr_folds_upto(F0, Up), nb_setval('$dr_warn_upto', Up), ( catch(dr_ir_warnings(F0), _, fail) -> true ; true ), nb_setval('$dr_warn_upto', none).   % a stop among these words is met again by the error's own ask (dr_stop_check/0, dr_error_count/0)
dr_scans_before(_, _).
%% ... THE READ'S NOTES UP TO THE ERROR'S LINE (1.6.185): the unit's '$gnu_folds' are the lowering's last item, which an error of an
%% earlier item never reaches; the notes of the error's file at its line and before it are said before it, as clang says them
%% where it reads them -- `int g = sizeof(int[(1, 2)]);' said its comma's word no more once its initializer was refused
%% A block's comma, which clang says at its function's end, waits for the call after the error (dr_build's handler), and so do
%% the notes of a later line
dr_folds_upto(F0, Up) :- nb_current('$ir_unit_folds', Fs), Fs = [_|_], !, partition(dr_fold_upto(F0, Up), Fs, Sel, Rest), nb_setval('$ir_unit_folds', Rest),
    ( Sel == [] -> true ; catch(ir_item('$gnu_folds'(Sel)), _, true), nb_setval('$ir_unit_folds', Rest) ).
dr_folds_upto(_, _).
%% ... AND ABOUT A REFUSAL OF THE READ (1.6.185): the notes that the read made before it, '$ccl_gnu_folds', each of the error's
%% file at its line and before it said before the error, and after it the rest and those of the error's line where the error is
%% one of the operand that the note's expression holds -- `use of undeclared identifier' in `_Alignof(foo_t)' (error(_, early),
%% ccl_undecl_operand/1), which clang says before the operator's word
dr_read_folds(F, E, When) :- nb_current('$ccl_gnu_folds', Gs0), Gs0 = [_|_], ( E = error(R, Ctx) -> true ; R = none, Ctx = none ), !,
    ( dr_err_line(error(R, Ctx), H, L) -> ( atom(H), H \== none -> EF = H ; EF = F ) ; EF = F, L = 0 ),
    reverse(Gs0, Gs1), catch(ccl_comma_once(Gs1, [], Gs), _, Gs = Gs1),
    ( When == before -> include(dr_read_fold_before(EF, L, Ctx), Gs, Sel), exclude(dr_read_fold_before(EF, L, Ctx), Gs, Rest), nb_setval('$ccl_gnu_folds', Rest) ; Sel = Gs, nb_setval('$ccl_gnu_folds', []) ),
    ( Sel == [] -> true ; nb_setval('$ir_warnings', []), catch(ir_item('$gnu_folds'(Sel)), _, true), nb_getval('$ir_warnings', Ws0), nb_setval('$ir_warnings', []), reverse(Ws0, Ws1), dr_fold_place(Ws1, F, Ws2), dr_ir_warnings_(Ws2, F, none) ).
dr_read_folds(_, _, _).
dr_err_line(error(R, Ctx), H, L) :- ( Ctx = here(H, L) ; Ctx = where(_, line(L)), H = none ; R = refusal(_, here(H, L)) ; R = refusal2(_, _, here(H, L)) ; R = refusal_noted(_, _, here(H, L)) ), integer(L), !.
dr_read_fold_before(EF, L, Ctx, X) :- compound(X), arg(1, X, F), F == EF, arg(2, X, LX), integer(LX), ( Ctx == early -> LX < L ; LX =< L ), \+ X = c(_, _, _, block).
%% ... an undeclared name's error is one of the operand, which clang says before the operator's word of its line
dr_fold_early(error(not_lowered(W), _)) :- compound(W), functor(W, K, _), memberchk(K, [undeclared_use, undeclared_star]), !, nb_setval('$dr_fold_early', yes).
dr_fold_early(_) :- nb_setval('$dr_fold_early', no).
dr_folds_after(F) :- nb_current('$ir_unit_folds', Fs), Fs = [_|_], !, nb_setval('$ir_unit_folds', []), include(dr_fold_file(F), Fs, Sel), ( Sel == [] -> true ; catch(ir_item('$gnu_folds'(Sel)), _, true) ).
dr_folds_after(_).
dr_fold_file(F0, X) :- compound(X), arg(1, X, F), F == F0.
dr_fold_upto(F0, Up, X) :- compound(X), arg(1, X, F), F == F0, arg(2, X, L), integer(L), ( nb_current('$dr_fold_early', yes) -> L < Up ; L =< Up ), \+ X = c(_, _, _, block).
dr_scan_split(F, GWs0, GWs) :- ( nb_current('$dr_scan_rest', F1-Rest0), F1 == F -> nb_setval('$dr_scan_rest', none), dr_token_warns(Rest0, GWs0, GWs1) ; GWs1 = GWs0 ),
    (   nb_current('$dr_warn_upto', Up), integer(Up) -> include(dr_scan_upto(Up), GWs1, GWs), exclude(dr_scan_upto(Up), GWs1, Rest), ( Rest == [] -> true ; nb_setval('$dr_scan_rest', F-Rest) )
    ;   GWs = GWs1 ).
dr_scan_upto(Up, W) :- arg(3, W, L), integer(L), L =< Up.
%% _GENERIC'S ASSOCIATION OF A QUALIFIED TYPE (1.6.115; clang's -Wunreachable-code-generic-assoc, C17 6.5.1.1/2 after 6.3.2.1/2): an
%% association whose type is qualified at its top -- `const int', `volatile int', `int *const' -- is never chosen, the controlling
%% expression's lvalue conversion dropping its qualifiers, and clang says `due to lvalue conversion of the controlling expression,
%% association of type 'const int' will never be selected because it is qualified' at the association's line, among the other
%% words by line. The read's pick keeps no word (a store may serve it), so the file's tokens are read here, each association's type
%% by the reader's grammar (ccl_type_name//2). It said none
dr_generic_warns(F, GWs) :- \+ ccl_lang(cpp), dr_tok_file(F, Ts), findall(w(generic_unreach(S), none, L), dr_generic_qual(Ts, L, S), GWs).
dr_generic_qual(Ts, L, S) :- append(_, [tok(id, '_Generic', _), tok(p, '(', _)|Rest], Ts), dr_group(Rest, 0, [], In, _, _), dr_macro_args(In, 0, [], [_|Assocs]),
    member(A, Assocs), once(append(TT, [tok(p, ':', _)|_], A)), TT = [tok(_, _, L)|_], \+ TT = [tok(kw, default, _)], dr_top_qual(TT),
    catch(( phrase(ccl_type_name([], T), TT), ir_type_aka(T, S) ), _, fail).
dr_top_qual(TT) :- ( append(_, [tok(p, '*', _)|After], TT), \+ memberchk(tok(p, '*', _), After) -> true ; After = TT ), member(tok(kw, Q, _), After), memberchk(Q, [const, volatile, restrict]), !.
%% A PREPROCESSOR'S WARNING IN ITS PLACE (1.6.120): clang's preprocessor says a #warning, and #pragma pack's words, as its parse
%% reaches the directive, so that a body's words before it come first, and a body's words that Sema keeps to the body's end (a
%% constant's conversion, a value thrown away, a body that returns not; ir_warn_order/2) come after the directives between the
%% body's `}' and the next token, which the parse reads before it ends the body -- a header's #warning that an #include after a
%% body brings among them. Each word has its place in the unit's order (dr_pos_key/4: the lines of the includes that brought its
%% file, then its line), a word that a body keeps to its end the place of the token after the body (dr_body_next_key/4), and a
%% preprocessor's word is said before the first word of a later place; a header's after `In file included from', which it
%% lacked. All were said before every word of the lowering. A build that lowers not -- -ast, a missing #include, an own
%% header's stop -- and a read that stops say them first, as before
dr_pp_now(AST, Options) :- ( memberchk(ast, Options) -> true ; AST = unit(Is), member(I, Is), ( dr_missing_in(I, _, missing(_)) ; \+ ccl_lang(cpp), dr_own_stop_in(I, _, _, _) ) ), !.
dr_pp_pending(F, PWs) :- ( nb_current('$pp_warnings', Ws0), Ws0 \== [] -> nb_setval('$pp_warnings', []), reverse(Ws0, Ws1),
    findall(w(PW, P, L), ( member(W, Ws1), \+ W = warning(_, _, _, _, lex(_)), ( W = warning(Q, L, M) -> PW = ppw(M, ' [-W#warnings]') ; W = warning(Q, L, M, Fl) -> PW = ppw(M, Fl) ; W = warning(Q, L, M, Fl, own(Ns)) -> ( Ns == [] -> PW = lexw(M, Fl) ; PW = mnoted(lexw(M, Fl), Ns) ) ; W = warning(Q, L, M, Fl, pown(Ns)) -> PW = mnoted(ppw(M, Fl), Ns) ; W = warning(Q, L, M, Fl, Nt), PW = ppw(M, Fl, Nt) ), ( Q == F -> P = none ; P = Q ) ), PWs) ; PWs = [] ).   % ... one with its note (1.6.123, pp_warn_note/5)
%% ... THE WORDS OF THE FILE'S TEXT (1.6.124, the preprocessor's pp_warn_lex/4) are no directive's: clang's lexer and its literal
%% parsers say them as the token is read, so each stands first on its line, in the preprocessor's order of them, and before a
%% word of an earlier line that its body keeps to its end (dr_late_in_body/2)
dr_pp_lex(F, LWs, RWs) :- ( nb_current('$pp_warnings', Ws0), memberchk(warning(_, _, _, _, lex(_)), Ws0) -> reverse(Ws0, Ws1),
    findall(w(lexw(M, Fl), none, L), member(warning(F, L, M, Fl, lex(_)), Ws1), LWs), findall(rw(L, C, M), member(warning(F, L, M, _, lex(C)), Ws1), RWs),   % each with its column, in the same order (1.6.167)
    exclude(dr_pp_is_lex(F), Ws0, Ws2), nb_setval('$pp_warnings', Ws2) ; LWs = [], RWs = [] ).
dr_pp_is_lex(F, warning(F0, _, _, _, lex(_))) :- F0 == F.
dr_late_in_body(W, LG) :- W = w(_, _, LW), \+ catch(ir_warn_at_once(W), _, fail), nb_current('$dr_tok_file', _-Ts), dr_top_spans(Ts, [], Ss), member(s(Lo, Lc, _), Ss), Lo =< LW, LW =< Lc, !, LG =< Lc.
%% A DEPRECATED NAME'S NOTE NAMES THE FILE THAT DECLARES IT (1.6.124): the attribute's line is the reader's, a line of no named
%% file, so the file is found by its tokens -- the file itself, then each header that it includes ('$dr_inc_chains'), a
%% library's too: the first that names the name outside every brace within three lines of the attribute's line; where none
%% does, a block's declaration, the file itself. A header's prototype had its note in the file's name, at the header's line
%% ... THE FILE THAT WRITES THE ATTRIBUTE'S WORD AT THAT LINE FIRST (1.6.125): a header's prototype and the file's definition a few
%% lines apart both named the name near the line, and the file was taken; the word `deprecated' at the attribute's line tells
%% them apart, and where no file writes it there -- a macro's attribute -- the names alone decide, as before. A member's and
%% an enumerator's name stand in braces, a tag's may stand far above an attribute after its body
%% AND THE WORD IS SAID AT THE NAME'S OWN LINE (1.6.125; clang's caret is the name's): where the statement or the declaration
%% that begins at the word's line runs over several lines, the K-th word of a name there is said at the line of the name's
%% K-th token in it (dr_dep_span/6: to the `;' that ends it, or to the brace that opens a body after `)', and past either
%% while the next token stands on the first line) -- `int r = old(1) +' over `old(2);', a record's members, a function's
%% parameters. A typedef's name is said once for each time it is written: `oldint a, b;' among a record's members is one
%% word, where the lowering asks each member. A name that no token of the statement writes -- a macro's, a member given a
%% value by its place -- is said at the statement's line
%% THE DEPRECATED NAMES OF ONE LINE IN THE LINE'S ORDER (1.6.196): a type's, an enumerator's and a member's are the read's, in clang's order
%% already, and a function's and an object's the lowering's, each at the place of the K-th token of its name on the line, where the line has
%% them all; the read's words keep their order among them, the last at the last token of its name
dr_dt_sort([], _, []).
dr_dt_sort([W|Ws0], F, Out) :- dr_dt_line(W, F, FW, L), !, dr_dt_run(Ws0, F, FW, L, Rs, Rest), Rs0 = [W|Rs], partition(dr_dt_read, Rs0, Ts0, Fns),
    ( Rs \== [], Fns \== [], dr_tok_file(FW, Ts), findall(I-T, ( nth1(I, Ts, T0), T0 = tok(K0, T1, L1), L1 == L, ( K0 == id -> T = T1 ; K0 == p, atom_concat(operator, T1, T) ) ), Ids), findall(I-T, ( member(I-T, Ids), I1 is I + 1, nth1(I1, Ts, tok(p, X, _)), memberchk(X, ['(', '<']) ), Cls), findall(N, ( member(w(deprecated(N0, _, _, _), _, _), Fns), dr_dt_bare(N0, N) ), Ns), findall(I-T, ( member(I-T, Ids), ( \+ dr_dt_called(T, Cls, Ns) -> true ; memberchk(I-T, Cls) ) ), Ids1), dr_dt_keyed(Fns, Ids1, [], 0, Ts, Ks1) -> reverse(Ts0, Tr), partition(dr_dt_held(Ts, Ids), Tr, Hs, Tr1), dr_dt_reads(Tr1, Ids, 1000000000, [], Ks2a), dr_dt_past(Hs, Ts, Ids, 10, Ks2a, Ks2), append(Ks1, Ks2, Ks3), keysort(Ks3, Ks), findall(X, member(_-X, Ks), Run) ; Run = Rs0 ), append(Run, Out1, Out), dr_dt_sort(Rest, F, Out1).
dr_dt_sort([W|Ws0], F, [W|Ws]) :- dr_dt_sort(Ws0, F, Ws).
dr_dt_line(w(deprecated(_, _, _, _), P, L), F, FW, L) :- integer(L), ( P == none -> FW = F ; FW = P ).
dr_dt_run([W|Ws], F, P, L, [W|Rs], Rest) :- dr_dt_line(W, F, P1, L1), P1 == P, L1 == L, !, dr_dt_run(Ws, F, P, L, Rs, Rest).
dr_dt_run(Ws, _, _, _, [], Ws).
%% ... a function's name is a call's where the line calls it as often as it is said, `s.d + S::s()'
dr_dt_called(T, Cls, Ns) :- findall(x, member(_-T, Cls), As), findall(x, member(T, Ns), Bs), length(As, A), length(Bs, B), A >= B.
dr_dt_bare(Sh, N) :- ( sub_atom(Sh, B, 1, _, '<') -> sub_atom(Sh, 0, B, _, N) ; N = Sh ).
%% the read's words, the last first
dr_dt_read(w(deprecated(_, _, AT, _), _, _)) :- nonvar(AT), AT = at(_, _, K), K \== fn.
dr_dt_reads([], _, _, Ks, Ks).
dr_dt_reads([W|Ws], Ids, Hi, Ks0, Ks) :- W = w(deprecated(Sh, _, _, _), _, _), dr_dt_bare(Sh, N), findall(J, ( member(J0-N, Ids), J is J0 * 10, J < Hi ), Js), ( last(Js, I) -> true ; I is Hi - 1 ), dr_dt_reads(Ws, Ids, I, [I-W|Ks0], Ks).
dr_dt_keyed([], _, _, _, _, []).
dr_dt_keyed([W|Ws], Ids, Seen, Pv, Ts, [I-W|Ks]) :- W = w(deprecated(Sh, _, X, NF), P, L), dr_dt_bare(Sh, N), findall(x, member(N, Seen), Xs), length(Xs, K1), ( ( X = at(DL, _, _) -> true ; DL = X ), DL == L, ( P == NF ; P == none, \+ NF = mac(_, _) ) -> K0 is K1 + 1 ; K0 = K1 ),   % past the name's own declaration on the line
    findall(J, member(J-N, Ids), Js), ( nth0(K0, Js, I0) -> ( ccl_lang(cpp), ( X = at(DL1, _, _) -> true ; DL1 = X ), catch(dr_dt_after(Ts, I0, N, DL1, I1), _, fail) -> I = I1 ; N \== Sh -> I is I0 * 10 + 5 ; I is I0 * 10 ) ; sub_atom(N, 0, _, _, 'operator ') -> I is Pv + 1 ), !, dr_dt_keyed(Ws, Ids, [N|Seen], I, Ts, Ks).   % a conversion function's, which no token names, after the word before it
%% ... C++'S CALL SAYS ITS FUNCTION ONCE ITS ARGUMENTS ARE READ (1.6.214; clang's overload resolution): `of(old)' is old's word and then of's, a constructor's
%% `S s(old)' and an operator's `o + old' too, where each stood first; a member function and a qualified one of one declaration are named
%% before them, `s->h(old)'. The place is before the token that ends the arguments
dr_dt_after(Ts, I0, N, DL, I) :- length(Pre, I0), append(Pre, R, Ts), !,
    (   sub_atom(N, 0, _, _, operator) -> dr_dt_operand(R, I0, I9), I is I9 * 10 + 1
    ;   ( R = [tok(p, '<', _)|_] -> dr_dt_targs(R, 0, I0, R1, I1) ; R = [tok(id, _, _)|R1], I1 is I0 + 1 ; R1 = R, I1 = I0 ), R1 = [tok(p, O, _)|R2], ( O == '(' -> C = ')' ; O == '{' -> C = '}' ; O == '=' -> C = ';' ),
        ( R1 == R, append(_, [tok(p, Q, _), _], Pre), dr_dt_one(Ts, N) -> \+ memberchk(Q, ['.', '->', '::']) ; true ), \+ ( R1 == R, dr_dt_one(Ts, N), dr_dt_member(Ts, none, [], N, DL) ), I2 is I1 + 1, dr_dt_close(R2, 0, C, I2, I9), I is I9 * 10 - 5 ), !.
dr_dt_close([T|Ts], D, C, I0, I) :- I1 is I0 + 1, ( D =:= 0, T = tok(p, C, _) -> I = I1 ; dr_tok_depth(T, D, D1), dr_dt_close(Ts, D1, C, I1, I) ).
dr_dt_targs([tok(p, P, _)|R], D, I0, R1, I) :- memberchk(P, ['<', '>']), !, I1 is I0 + 1, ( P == '<' -> D1 is D + 1 ; D1 is D - 1 ), ( D1 =:= 0 -> R1 = R, I = I1 ; dr_dt_targs(R, D1, I1, R1, I) ).
dr_dt_targs([tok(p, P, _)|_], _, _, _, _) :- memberchk(P, [';', '{', '}', ')']), !, fail.
dr_dt_targs([_|R], D, I0, R1, I) :- I1 is I0 + 1, dr_dt_targs(R, D, I1, R1, I).
dr_dt_operand([tok(p, '(', _)|R], I0, I) :- !, I1 is I0 + 1, dr_dt_close(R, 0, ')', I1, I2), K is I2 - I1, length(Q, K), append(Q, R1, R), dr_dt_postfix(R1, I2, I).
dr_dt_operand([tok(p, _, _)|R], I0, I) :- !, I1 is I0 + 1, dr_dt_operand(R, I1, I).
dr_dt_operand([_|R], I0, I) :- I1 is I0 + 1, dr_dt_postfix(R, I1, I).
dr_dt_postfix([tok(p, P, _)|R], I0, I) :- memberchk(P-C, ['('-')', '['-']']), !, I1 is I0 + 1, dr_dt_close(R, 0, C, I1, I2), K is I2 - I1, length(Q, K), append(Q, R1, R), dr_dt_postfix(R1, I2, I).
dr_dt_postfix([tok(p, P, _), _|R], I0, I) :- memberchk(P, ['.', '->', '::']), !, I1 is I0 + 2, dr_dt_postfix(R, I1, I).
dr_dt_postfix(_, I, I).
%% ... a name that the file declares as one function, no class's: each `T N(' whose parameters are the same
dr_dt_one(Ts, N) :- \+ ( append(_, [tok(kw, K0, _), tok(id, N, _)|_], Ts), memberchk(K0, [struct, class, union]) ), findall(Ws, ( append(_, [P, tok(id, N, _), tok(p, '(', _)|R], Ts), ( P = tok(id, _, _) ; P = tok(kw, K, _), memberchk(K, [int, long, short, char, unsigned, signed, double, float, bool, void, auto]) ), dr_io_close(R, 0, ')', Rest), append(In, Rest, R), findall(W, member(tok(_, W, _), In), Ws) ), Ps0), sort(Ps0, Ps), Ps = [_].
%% ... declared in a class's braces at its attribute's line
dr_dt_member([tok(id, N, L), tok(p, '(', _)|_], _, [class|_], N, DL) :- integer(L), integer(DL), L >= DL, L =< DL + 2, !.
dr_dt_member([T|Ts], K, St, N, DL) :-
    (   T = tok(kw, W, _), memberchk(W, [struct, class, union]) -> K1 = class, St1 = St
    ;   T = tok(p, '{', _) -> St1 = [K|St], K1 = none
    ;   T = tok(p, '}', _) -> ( St = [_|St1] -> true ; St1 = St ), K1 = none
    ;   T = tok(p, ';', _) -> K1 = none, St1 = St
    ;   K1 = K, St1 = St ), dr_dt_member(Ts, K1, St1, N, DL).
%% ... a type that clang holds to its declarator's end, past the initializer's first `,' or `;' outside of its parentheses
dr_dt_held(_, _, w(deprecated(_, _, AT, _), _, _)) :- nonvar(AT), AT = at(_, _, K), nonvar(K), K = held(_), !.
dr_dt_held(Ts, Ids, w(deprecated(Sh, _, _, _), _, _)) :- dr_dt_bare(Sh, N), memberchk(I-N, Ids), I0 is I - 1, I1 is I - 2, nth1(I0, Ts, tok(p, '(', _)), nth1(I1, Ts, tok(_, for, _)).   % ... and in a for's head
dr_dt_past([], _, _, _, Ks, Ks).
dr_dt_past([W|Ws], Ts, Ids, J, Ks0, Ks) :- W = w(deprecated(Sh, _, _, _), _, _), dr_dt_bare(Sh, N), ( memberchk(I0-N, Ids), dr_dt_ends(Ts, 1, I0, 0, E) -> I is E * 10 - J ; I = J ), J1 is max(1, J - 1), dr_dt_past(Ws, Ts, Ids, J1, [I-W|Ks0], Ks).
dr_dt_ends([T|Ts], I, I0, D, E) :- I1 is I + 1, ( I =< I0 -> dr_dt_ends(Ts, I1, I0, D, E) ; D =< 0, T = tok(p, P, _), memberchk(P, [',', ';', '{']) -> E = I ; T = tok(p, P1, _), memberchk(P1, ['(', '[', '{']) -> D1 is D + 1, dr_dt_ends(Ts, I1, I0, D1, E) ; T = tok(p, P2, _), memberchk(P2, [')', ']', '}']) -> D1 is D - 1, dr_dt_ends(Ts, I1, I0, D1, E) ; dr_dt_ends(Ts, I1, I0, D, E) ).
dr_deprecated_place(F, Ws0, Ws) :- member(w(W0, _, _), Ws0), ( W0 = deprecated(_, _, _) ; W0 = fold_lead(_, W1), nonvar(W1), W1 = deprecated(_, _, _) ; W0 = fold_now(W1, _), nonvar(W1), W1 = deprecated(_, _, _) ), !, reverse(Ws0, Rs0), dr_deprecated_place_(Rs0, F, [], Rs1), ( ccl_lang(c), nb_current('$dr_dep_pos', Ps0) -> reverse(Ps0, Ps), dr_dep_runs(Rs1, Ps, Rs2), dr_dep_aligned(Rs2, F, Rs) ; Rs = Rs1 ), reverse(Rs, Ws).
dr_deprecated_place(_, Ws0, Ws) :- ( memberchk(w(dep_other(_), _, _), Ws0) -> findall(W, ( member(W, Ws0), W \= w(dep_other(_), _, _) ), Ws) ; Ws = Ws0 ).
%% ... C'S NAMES OF ONE STATEMENT IN THE ORDER THAT THEY ARE WRITTEN (1.6.214): clang says each where it parses the name, `old = new1;' old's first, and the lowering
%% meets an assignment's right operand before its left one, `*p = q' and `a[i] = f(j)' too. A declaration at file scope keeps the lowering's order (1.6.214), a
%% parameter's type before the result's and an initializer's before the object's, `Td g(Td2 x);' and `Td a = sizeof(Td2);', which clang says once the declarator is read
dr_dep_runs([], _, []).
dr_dep_runs([W|Ws], Ps0, Out) :- W = w(DX, _, _), functor(DX, deprecated, 4), select(p(W, St, I), Ps0, Ps1), !, dr_dep_run(Ws, St, Ps1, Ps2, Ks0, Rest), dr_dep_opens(St, Op), findall(J-X, ( member(I1-X, [I-W|Ks0]), ( I1 < Op -> J = 0 ; J = I1 ) ), Ks), keysort(Ks, Ks1), findall(X, member(_-X, Ks1), Xs), dr_dep_runs(Rest, Ps2, Out1), append(Xs, Out1, Out).
dr_dep_runs([W|Ws], Ps, [W|Out]) :- dr_dep_runs(Ws, Ps, Out).
dr_dep_run([W|Ws], St, Ps0, Ps, [I-W|Ks], Rest) :- W = w(DX, _, _), functor(DX, deprecated, 4), select(p(W, St1, I), Ps0, Ps1), St1 == St, !, dr_dep_run(Ws, St, Ps1, Ps, Ks, Rest).
dr_dep_run(Ws, _, Ps, Ps, [], Ws).
%% ... the place of the brace that opens a function's body in a declaration of file scope, past its end where it has none, 0 for a body's statement
dr_dep_opens(s(F, L), Op) :- dr_tok_file(F, Ts), \+ ( append(_, [tok(p, ')', _), tok(p, '{', Lo)|R], Ts), Lo < L, dr_span_close(R, 1, Lc, _), L =< Lc ), !, dr_dep_stmt(F, L, Span), ( catch(dr_xtoks(Span, [], Xs), _, fail) -> true ; Xs = Span ), ( append(Pre, [tok(p, ')', _), tok(p, '{', _)|_], Xs) -> length(Pre, Op) ; length(Xs, N), Op is N + 1 ).
dr_dep_opens(_, 0).
%% ... and `_Alignof(old)' says its operand's names before its own word (1.6.214): clang's word is the whole operator's
dr_dep_aligned([W|Ws0], F0, Out) :- W = w(alignof_gnu(J, Tot, Form), P, L), integer(J), Ws0 = [w(D, _, _)|_], functor(D, deprecated, 4), !, ( P == none -> F = F0 ; F = P ),
    ( catch(dr_sizeof_names(F, L, J, Tot, Form, Ns), _, fail) -> true ; Ns = [] ), dr_dep_leading(Ws0, Ns, Ds, Ws1), dr_dep_aligned(Ws1, F0, Out1), append(Ds, [W|Out1], Out).
dr_dep_aligned([W|Ws], F, [W|Out]) :- dr_dep_aligned(Ws, F, Out).
dr_dep_aligned([], _, []).
dr_dep_leading([W|Ws0], Ns0, [W|Ds], Ws) :- W = w(deprecated(Sh, _, _, _), _, _), dr_dt_bare(Sh, N), select(N, Ns0, Ns), !, dr_dep_leading(Ws0, Ns, Ds, Ws).
dr_dep_leading(Ws, _, [], Ws).
dr_deprecated_place_([], _, _, []).
dr_deprecated_place_([w(dep_other(N), P, L)|Ws0], F, Seen, Out) :- !, ( P == none -> FW = F ; FW = P ), dr_deprecated_place_(Ws0, F, [k(FW, L, N)|Seen], Out).
dr_deprecated_place_([w(deprecated(N0, _, _), P, L)|Ws0], F, Seen, Out) :- ccl_lang(cpp), ( N0 = cpp(_, N) -> true ; N = N0 ), dr_dep_unwritten(N, P, F, L), !, dr_deprecated_place_(Ws0, F, Seen, Out).
dr_deprecated_place_([w(deprecated(cpp(Sh, N), M, DL), P, L)|Ws0], F, Seen, Out) :- !,   % C++'s, found by the name written and said by the name shown (1.6.196, ir_cpp_shown/2)
    dr_deprecated_place_([w(deprecated(N, M, at(DL, N, member)), P, L)], F, Seen, Os0), findall(W1, ( member(W0, Os0), ( W0 = w(deprecated(N, M, _, Nt), P1, L1) -> W1 = w(deprecated(Sh, M, at(DL, Sh, fn), Nt), P1, L1) ; W1 = W0 ) ), Os),
    ( P == none -> FW = F ; FW = P ), append(Os, Out1, Out), dr_deprecated_place_(Ws0, F, [k(FW, L, N)|Seen], Out1).
dr_deprecated_place_([w(deprecated(N, M, X), P, L)|Ws0], F, Seen, Out) :- X = at(DL, NN, pos(Path)), !, ( catch(dr_deprecated_file(F, NN, DL, member, NF0), _, fail) -> NF = NF0 ; NF = F ), ( P == none -> FW = F ; FW = P ),   % a member given a value by its place: the item's own line
    ( catch(dr_dep_item_line(FW, L, Path, L0), _, fail) -> L1 = L0 ; L1 = L ), Out = [w(deprecated(N, M, X, NF), P, L1)|Out1], dr_deprecated_place_(Ws0, F, Seen, Out1).
dr_deprecated_place_([w(deprecated(N, M, X), P, L)|Ws0], F, Seen, Out) :- !, ( X = at(DL, NN, K) -> true ; DL = X, NN = N, K = top ),
    ( catch(dr_deprecated_file(F, NN, DL, K, NF0), _, fail) -> NF = NF0 ; NF = F ), ( P == none -> FW = F ; FW = P ),
    findall(x, member(k(FW, L, N), Seen), Xs), length(Xs, K0), Kth is K0 + 1,
    ( catch(dr_dep_occs(FW, L, N, Occs), _, fail) -> true ; Occs = [] ), length(Occs, NO),
    (   NO =:= 0 -> ( catch(dr_dep_macro(FW, L, N, Kth, ML, Note), _, fail) -> Out = [w(deprecated(N, M, X, mac(NF, Note)), P, ML)|Out1] ; Out = [w(deprecated(N, M, X, NF), P, L)|Out1] )
    ;   Kth =< NO -> nth1(Kth, Occs, I1-L1), dr_dep_said(L1, N, M, X, NF, P, W1), ( nb_current('$dr_dep_pos', Ps0) -> true ; Ps0 = [] ), nb_setval('$dr_dep_pos', [p(W1, s(FW, L), I1)|Ps0]), Out = [W1|Out1]
    ;   K == typedef -> Out = Out1
    ;   last(Occs, _-L1), dr_dep_said(L1, N, M, X, NF, P, W1), Out = [W1|Out1] ),
    dr_deprecated_place_(Ws0, F, [k(FW, L, N)|Seen], Out1).
dr_deprecated_place_([w(X, P, L)|Ws0], F, Seen, Out) :- ( X = fold_lead(S, D), Y = fold_lead(S, D1) ; X = fold_now(D, A), Y = fold_now(D1, A) ), nonvar(D), D = deprecated(N, _, _), !,   % one that the read notes (1.6.196, ccl_dep_at/3)
    dr_deprecated_place_([w(D, P, L)], F, Seen, Ds), findall(w(Y, P1, L1), member(w(D1, P1, L1), Ds), Os), ( P == none -> FW = F ; FW = P ), append(Os, Out1, Out), dr_deprecated_place_(Ws0, F, [k(FW, L, N)|Seen], Out1).
dr_deprecated_place_([W|Ws0], F, Seen, [W|Ws]) :- dr_deprecated_place_(Ws0, F, Seen, Ws).
%% ... a member's use that the lowering found, where the read, which knew not the type of a container's element, said fewer than the statement writes
dr_dep_members(F, Ws0, Ws) :- memberchk(w(dep_member(_, _, _), _, _), Ws0), !, reverse(Ws0, Rs0), dr_dep_members_(Rs0, F, Ws0, [], Rs), reverse(Rs, Ws).
dr_dep_members(_, Ws, Ws).
dr_dep_members_([], _, _, _, []).
dr_dep_members_([w(dep_member(N, M, X), P, L)|Ws], F, All, Seen, Out) :- !, ( P == none -> FW = F ; FW = P ),
    ( catch(( dr_dep_stmt(FW, L, Span), dr_xtoks(Span, [], Xs) ), _, fail) -> findall(x, ( append(_, [tok(p, A, _), tok(id, N, _)|_], Xs), memberchk(A, ['.', '->']) ), Os) ; Os = [] ),
    findall(x, ( member(w(W, P1, L1), All), ( P1 == none -> F == FW ; P1 == FW ), dr_dep_read_of(W, N), ( L1 == L ; Span = [_|_], last(Span, tok(_, _, L2)), integer(L1), L1 >= L, L1 =< L2 ) ), Rs), findall(x, member(k(FW, L, N), Seen), Ss), length(Os, A1), length(Rs, A2), length(Ss, A3),
    ( A1 > A2 + A3 -> Out = [w(deprecated(N, M, X), P, L)|Out1], Seen1 = [k(FW, L, N)|Seen] ; Out = Out1, Seen1 = Seen ), dr_dep_members_(Ws, F, All, Seen1, Out1).
dr_dep_members_([W|Ws], F, All, Seen, [W|Out]) :- dr_dep_members_(Ws, F, All, Seen, Out).
dr_dep_read_of(W, N) :- nonvar(W), ( W = deprecated(N, _, at(_, _, member), _) -> true ; ( W = fold_lead(_, W1) ; W = fold_now(W1, _) ), nonvar(W1), W1 = deprecated(N, _, _, _) ), !.
%% ... the uses that the desugaring kept, among the lowering's by their line (cpp_dep_use/1); and a use whose name no token and no macro of its
%% statement writes, a default argument's at a call, is said at the argument's declaration alone
dr_dep_pre(F, Ws0, Ws) :- nb_current('$cpp_dep_uses', Us0), Us0 = [_|_], !, nb_setval('$cpp_dep_uses', []), reverse(Us0, Us), dr_dep_pre_(Us, F, Ws0, Ws).
dr_dep_pre(_, Ws, Ws).
dr_dep_pre_([], _, Ws, Ws).
dr_dep_pre_([d(N, M, L, LN)|Us], F, Ws0, Ws) :- ( catch(ir_dep_named(N), _, fail) -> Nm = N, B = N ; catch(ir_cpp_shown(N, Nm), _, fail), Nm = cpp(_, B) ), findall(x, ( member(w(deprecated(X, _, _), none, LN), Ws0), ( X = cpp(_, B) ; X == B ) ), Xs), length(Xs, K0), ( L == LN -> K is K0 + 1 ; K = K0 ),
    ( catch(dr_dep_occs(F, LN, B, Os), _, fail), Os \== [] -> length(Os, NO) ; NO = 1 ), K < NO, !, dr_dep_in(Ws0, LN, w(deprecated(Nm, M, L), none, LN), Ws1), dr_dep_pre_(Us, F, Ws1, Ws).   % (an operand that is asked its type more than once is one use)
dr_dep_pre_([_|Us], F, Ws0, Ws) :- dr_dep_pre_(Us, F, Ws0, Ws).
dr_dep_in([W|Ws], L, X, [W|Rs]) :- W = w(_, _, LW), integer(LW), LW > L, !, dr_dep_in(Ws, L, X, Rs).
dr_dep_in(Ws, _, X, [X|Ws]).
dr_dep_unwritten(N, P, F, L) :- atom(N), catch('$cpp_dep_base'(N), _, fail), ( P == none -> FW = F ; FW = P ), catch(dr_dep_occs(FW, L, N, []), _, fail), dr_dep_stmt(FW, L, Span), \+ ( member(tok(id, Mc, _), Span), ( catch(pp_macro(Mc, _, _), _, fail) ; catch(dr_fn_macro(Mc, _, _), _, fail) ) ).
dr_deprecated_file(F, N, DL, K, NF) :- member(Word, [yes, no]),
    (   NF = F, dr_tok_file(F, Ts)
    ;   nb_current('$dr_inc_chains', Cs), member(NF-_, Cs), NF \== F, catch(dr_file_tokens(NF, Ts), _, fail)
    ;   Word == yes, catch(pp_header_files(Hs), _, fail), member(NF, Hs), NF \== F, \+ ( nb_current('$dr_inc_chains', Cs2), memberchk(NF-_, Cs2) ), catch(dr_file_tokens(NF, Ts), _, fail) ),   % a header under a library header that was read preprocessed (1.6.173; pp_header_files/1): in C++ the SDK's <_stdio.h> under libc++'s <stdio.h>, and the note was said in the file that used the name
    ( Word == yes -> once(( member(tok(id, W, DL), Ts), ( memberchk(W, [deprecated, '__deprecated__']) -> true ; dr_dep_attr_macro(W, _) ) )), dr_dep_named(K, Ts, N, DL) ; dr_top_id(Ts, 0, N, DL) ), !.   % ... or a macro that writes the word, Apple's `__deprecated_msg(...)' (1.6.170)
%% A MACRO THAT WRITES THE ATTRIBUTE (1.6.170): the header's line has the macro's name and no `deprecated', and the note was said
%% in the file that used the name, where a name of it stood near that line by chance; clang's note is at the macro's use in
%% the header, with `expanded from macro' at the line of the body that holds the word (dr_dep_attr_note/3)
%% ... AND EACH MACRO DOWN TO THE WORD (1.6.196): glibc's `__MALLOC_DEPRECATED' writes `__attribute_deprecated__', whose #define in
%% <sys/cdefs.h> holds the word, a note each, at the line of the definition that holds it, a continued one's second too
dr_dep_attr_macro(Mc, Ns) :- atom(Mc), dr_dep_attr_chain(Mc, 6, Ns).
dr_dep_attr_chain(Mc, D, Ns) :- D > 0, catch(dr_macro_body(Mc, _, Body), _, fail), !, member(tok(id, X, BL), Body), dr_dep_attr_next(X, Mc, D, Ns1), !, dr_macro_note(Mc, BL, N0), append(N0, Ns1, Ns).
dr_dep_attr_chain(Mc, D, [n(DF, BL, Mc)|Ns]) :- D > 0, catch(pp_macro_place(Mc, DF, DL0), _, fail), integer(DL0),   % a library header's macro that the file does not name: the run's table has it not, the header's file has
    dr_def_words(DF, DL0, Ws), member(X-BL, Ws), dr_dep_attr_next(X, Mc, D, Ns), !.
dr_dep_attr_next(X, _, _, []) :- memberchk(X, [deprecated, '__deprecated__']), !.
dr_dep_attr_next(X, Mc, D, Ns) :- X \== Mc, D1 is D - 1, dr_dep_attr_chain(X, D1, Ns).
%% the words of a #define with their lines, a continued one's lines too
dr_def_words(F, L, Ws) :- dr_src_line(F, L, Cs), dr_line_words(Cs, L, Ws, Ws1), ( last(Cs, 0'\\) -> L1 is L + 1, dr_def_words(F, L1, Ws1) ; Ws1 = [] ).
dr_line_words([], _, Ws, Ws).
dr_line_words([C|Cs], L, Ws, Ws0) :- ( dr_idc(C) -> dr_id_span([C|Cs], W, R), atom_codes(A, W), Ws = [A-L|Ws1], dr_line_words(R, L, Ws1, Ws0) ; dr_line_words(Cs, L, Ws, Ws0) ).
dr_id_span([C|Cs], [C|W], R) :- dr_idc(C), !, dr_id_span(Cs, W, R).
dr_id_span(R, [], R).
dr_dep_attr_note(F, NF, DL, N, Note) :- ( NF == F -> dr_tok_file(F, Ts) ; dr_file_tokens(NF, Ts) ), findall(W, member(tok(_, W, DL), Ts), Ws), dr_dep_nearest(Ws, N, W1), !, W1 = m(Note).
%% ... of several on the line, the one next after the name, else the last one before it, else the first (1.6.196): `struct A { DEP("use g") int f(int); DEPR int data; };'
dr_dep_nearest(Ws, N, X) :- append(Pre, [N|Post], Ws), Post = [W|_], dr_dep_marks(W, X0), !, X = X0, Pre = Pre.
dr_dep_nearest(Ws, N, X) :- append(Pre, [N|_], Ws), !, reverse(Pre, Rev), ( member(W, Rev), dr_dep_marks(W, X0) -> X = X0 ; member(W, Ws), dr_dep_marks(W, X0) -> X = X0 ).
dr_dep_nearest(Ws, _, X) :- member(W, Ws), dr_dep_marks(W, X), !.
dr_dep_marks(W, X) :- ( memberchk(W, [deprecated, '__deprecated__', unavailable, '__unavailable__']) -> X = none ; dr_dep_attr_macro(W, Note) -> X = m(Note) ).
%% ... a macro of the file that writes diagnose_if (1.6.196)
dr_diagif_macro(F, NL, Note) :- dr_tok_file(F, Ts), member(tok(id, W, NL), Ts), catch(dr_macro_body(W, _, Body), _, fail), member(tok(id, D, BL), Body), memberchk(D, [diagnose_if, '__diagnose_if__']), !, dr_macro_note(W, BL, [Note]).
dr_dep_named(top, Ts, N, DL) :- !, dr_top_id(Ts, 0, N, DL).
dr_dep_named(ci(Tk), Ts, N, DL) :- !, dr_dep_named(cf(Tk), Ts, N, DL).
dr_dep_named(cf(Tk), Ts, _, DL) :- !, member(tok(_, Tk, LN), Ts), abs(LN - DL) =< 3, !.
dr_dep_named(tag, Ts, N, DL) :- !, member(tok(id, N, LN), Ts), LN =< DL + 3, !.
dr_dep_named(_, Ts, N, DL) :- member(tok(id, N, LN), Ts), abs(LN - DL) =< 3, !.
dr_top_id([tok(id, N, LN)|_], 0, N, DL) :- abs(LN - DL) =< 3, !.
dr_top_id([tok(_, extern, _), tok(str, _, _), tok(p, '{', _)|Ts], D, N, DL) :- !, dr_top_id(Ts, D, N, DL).   % a linkage specification's brace is no scope (1.6.170): a header's `extern "C" {' put every name of it in a brace, and its notes were said in the file that used the name
dr_top_id([T|Ts], D, N, DL) :- ( T = tok(p, '{', _) -> D1 is D + 1 ; T = tok(p, '}', _) -> D1 is max(0, D - 1) ; D1 = D ), dr_top_id(Ts, D1, N, DL).
dr_dep_occs(F, L, N, Occs) :- dr_dep_stmt(F, L, Span), nb_setval('$dr_xfile', F), ( catch(dr_xtoks(Span, [], Xs), _, fail) -> true ; Xs = Span ), findall(I-LT, nth1(I, Xs, tok(id, N, LT)), Occs).
%% ... A NAME THAT A MACRO WRITES BESIDE THE SAME NAME (1.6.196): the statement's tokens have the macros' bodies in place, and a name in a
%% body has the macro's note, `CALL + f()' over `#define CALL f()' at its first; the note was said only where no token of the
%% statement wrote the name
dr_dep_said(LT, N, M, X, NF, P, w(deprecated(N, M, X, NF), P, LT)) :- integer(LT), !.
dr_dep_said(LT, N, M, X, NF, P, w(deprecated(N, M, X, T), P, L)) :- dr_line_file(LT, L), ( catch(dr_arg_notes(LT, plain, Ns), _, fail), Ns \== [] -> T = mac(NF, Ns) ; T = NF ).
%% ... AND A MEMBER THAT A LIST GIVES A VALUE BY ITS PLACE has no token of its name: the lowering's path of the item -- its number
%% in the declaration's list, then in each list inside it -- finds the item among the tokens after the statement's first `= {'
dr_dep_item_line(F, L, [B|Path], L1) :- dr_dep_stmt(F, L, Span), dr_dep_list(B, Span, R), dr_dep_item(R, Path, L1).
%% ... the declarator's own list, `= {' after its name, and a compound literal's, the K-th `{' after a `)' (1.6.196)
dr_dep_list(n(N), Span, R) :- append(_, [tok(id, N, _)|R0], Span), append(_, [tok(p, '=', _), tok(p, '{', _)|R], R0), !.
dr_dep_list(lit(K), Span, R) :- dr_dep_lits(Span, none, [], Rs), nth1(K, Rs, R).
%% ... whose parentheses hold a type's name: no name and no statement's word stands before them
dr_dep_lits([], _, _, []).
dr_dep_lits([tok(p, '(', L)|Ts], Prev, St, Rs) :- !, dr_dep_lits(Ts, tok(p, '(', L), [Prev|St], Rs).
dr_dep_lits([tok(p, ')', L)|Ts], _, St0, Rs) :- !, ( St0 = [B|St] -> true ; B = none, St = [] ),
    ( Ts = [tok(p, '{', _)|R], B \= tok(id, _, _), \+ ( B = tok(kw, W, _), memberchk(W, [if, while, for, switch]) ) -> Rs = [R|Rs1] ; Rs = Rs1 ), dr_dep_lits(Ts, tok(p, ')', L), St, Rs1).
dr_dep_lits([T|Ts], _, St, Rs) :- dr_dep_lits(Ts, T, St, Rs).
dr_dep_item(R, [I|Path], L1) :- dr_brace_items(R, 0, [], Items), nth0(I, Items, It0), dr_dep_item_value(It0, It), ( Path == [] -> It = [tok(_, _, L1)|_], integer(L1) ; It = [tok(p, '{', _)|R1], dr_dep_item(R1, Path, L1) ).
dr_dep_item_value([tok(p, P, _)|Ts], V) :- memberchk(P, ['.', '[']), append(_, [tok(p, '=', _)|V0], Ts), !, V = V0.   % a designator before the value
dr_dep_item_value(V, V).
dr_dep_stmt(F, L, Span) :- integer(L), dr_tok_file(F, Ts), append(_, Run, Ts), Run = [tok(_, _, L0)|_], L0 >= L, !, ( L0 =:= L -> dr_dep_span(Run, L, 0, no, none, Span) ; Span = [] ).
%% ... A NAME THAT A MACRO OF THE FILE WRITES (1.6.125): the statement names no token of it, and the K-th macro there whose body
%% does is its place, with clang's note `expanded from macro 'M'' before the attribute's
dr_dep_macro(F, L, N, Kth, ML, n(DF, DL, Mac)) :- dr_dep_stmt(F, L, Span), findall(Mc-LT, ( member(tok(id, Mc, LT), Span), once(( catch(pp_macro(Mc, obj, Body), _, fail), memberchk(tok(id, N, _), Body) ; catch(dr_fn_macro(Mc, _, FB0), _, fail), memberchk(tok(id, N, _), FB0) )) ), Ms), nth1(Kth, Ms, Mac-ML), !,
    (   catch(pp_macro(Mac, obj, _), _, fail) -> dr_obj_define_at(F, Mac, DF, DL)
    ;   catch(dr_fn_macro(Mac, _, FB), _, fail), memberchk(tok(id, N, DL), FB), integer(DL), DL > 0, catch(pp_macro_place(Mac, DF, _), _, fail) ).   % a function-like macro's too (1.6.167), at the line of its #define that holds the name
dr_dep_span([], _, _, _, _, []).
dr_dep_span([T|Ts], L0, D, Blk, Prev, Span) :-
    (   T = tok(p, '}', _), D =:= 0 -> Span = []
    ;   D =:= 0, Blk == no, ( T = tok(p, '=', _) ; T = tok(_, return, _) ) -> Span = [T|S1], dr_dep_span(Ts, L0, D, lit, T, S1)   % a `{' after `)' is then a compound literal's (1.6.196)
    ;   D =:= 0, T = tok(p, ';', _), \+ dr_same_line(Ts, L0) -> Span = []
    ;   D =:= 0, Blk \== lit, T = tok(p, '{', _), dr_block_open(Prev), \+ dr_same_line(Ts, L0) -> Span = []
    ;   D =:= 0, Blk \== lit, T = tok(p, '{', _), dr_block_open(Prev) -> Span = [T|S1], dr_dep_span(Ts, L0, 1, yes, T, S1)
    ;   D =:= 1, Blk == yes, T = tok(p, '}', _) -> ( dr_same_line(Ts, L0) -> Span = [T|S1], dr_dep_span(Ts, L0, 0, no, T, S1) ; Span = [] )
    ;   dr_tok_depth(T, D, D1), Span = [T|S1], dr_dep_span(Ts, L0, D1, Blk, T, S1) ).
dr_same_line([tok(_, _, L)|_], L0) :- L == L0.
dr_block_open(tok(p, ')', _)).
dr_block_open(tok(kw, K, _)) :- memberchk(K, [else, do]).
dr_pp_merge([], Ws, _, Ws) :- !.
dr_pp_merge(Ps, [], _, Ps) :- !.
dr_pp_merge(Ps, [W|Ws], F, Out) :- ( catch(dr_emit_key(F, W, EK), _, fail) -> dr_pp_before(Ps, F, EK, Bs, Rest) ; Bs = [], Rest = Ps ), append(Bs, [W|Out1], Out), dr_pp_merge(Rest, Ws, F, Out1).
dr_pp_before([P|Ps], F, EK, [P|Bs], Rest) :- P = w(W0, Q, L0), ( W0 = mnoted(_, [inc(_, Ch)|_]) -> findall(I, member(_-I, Ch), Is), append(Is, [L0], K) ; ( W0 = ppw(_, _, at(L, _)) -> true ; L = L0 ), dr_pos_key(F, Q, L, K) ), dr_key_less(K, EK), !, dr_pp_before(Ps, F, EK, Bs, Rest).
dr_pp_before(Ps, _, _, [], Ps).
dr_pos_key(F, Q, L, K) :- ( Q == none -> P = F ; P = Q ), ( P \== F, nb_current('$dr_inc_chains', Cs), memberchk(P-Ch, Cs) -> findall(I, ( member(_-I0, Ch), I is I0 mod 67108864 ), Is) ; Is = [] ), append(Is, [L], K).   % (a line that the text of another file holds in C++ is past 2^26, 1.6.196)
dr_key_less([A|As], [B|Bs]) :- ( A < B -> true ; A =:= B, dr_key_less(As, Bs) ).
dr_key_less([], [_|_]).
dr_emit_key(_, w(tent_array, _, _), [1000000000]) :- !.   % the unit's end
dr_emit_key(_, w(uend(_), _, _), [1000000001]) :- !.   % ... and after its tentative definitions (1.6.214)
dr_emit_key(F, w(mnoted(TW, _), Q, L), K) :- !, dr_emit_key(F, w(TW, Q, L), K).   % a word with its macro's note is placed as the word (1.6.167)
dr_emit_key(F, w(tokw('typedef requires a name', _), Q, L), K) :- ( Q == none -> P = F ; P = Q ), catch(dr_typedef_end_key(F, P, L, K0), _, fail), !, K = K0.   % said when the parse has read the token past its `;' (1.6.196)
dr_emit_key(F, w(err(_, _), Q, L), K) :- !, dr_pos_key(F, Q, L, K0), append(K0, [1], K).   % an error of the walk, after the directives' and the macros' words of its line (1.6.196)
dr_emit_key(F, w(TW, Q, L), K) :- ( TW = lexw(_, _) ; TW = tokw(_, _) ), !, dr_pos_key(F, Q, L, K).   % a word of the file's text and of its tokens, said where it stands (1.6.124): a directive's word of a later line was said before a nameless typedef's
dr_emit_key(F, w(return_type(_, N, L0), _, _), K) :- !, ( atom(N), catch('$ir_hfile'(N, P0), _, fail), atom(P0) -> P = P0 ; P = F ), dr_body_next_key(F, P, L0, K).
dr_emit_key(F, W, K) :- W = w(What, Q, L), integer(L), L > 0, ( Q == none -> P = F ; P = Q ),
    (   catch(ir_warn_at_once(W), _, fail) -> ( dr_stmt_end_word(What), catch(dr_line_next_key(F, P, L, K0), _, fail) -> K = K0 ; dr_full_expr_word(What), catch(dr_full_expr_key(F, P, L, K0), _, fail) -> K = K0 ; dr_pos_key(F, P, L, K) )
    ;   dr_file_word(Q, L) -> dr_pos_key(F, P, L, K)
    ;   catch(dr_body_next_key(F, P, L, K), _, fail) -> true
    ;   dr_pos_key(F, P, L, K) ).
%% ... A FILE-SCOPE OBJECT'S WORD WHERE ITS DECLARATION ENDS (1.6.177; Sema checks a file-scope initializer as the parse ends the
%% declaration, and no body holds it): the lowering names it ('$ir_file_words', ir_warn/1), and it is said at its own line, so a
%% later #warning comes after it; `static char a1 = 300;' before `#warning mid' was said after the directive, at the place of the
%% next body's end
dr_file_word(Q, L) :- nb_current('$ir_file_words', FWs), memberchk(Q-L, FWs), !.
%% ... a word that Sema says as it takes a whole statement, after the parse has read the token past its `;' (ActOnExprStmt's
%% unused comparison, an if's empty body): the place of the next token after its line
dr_stmt_end_word(W) :- ( W = noted(W1, _) ; W = pc(W1, _) ; W = mb(_, W1) ), !, dr_stmt_end_word(W1).
dr_stmt_end_word(W) :- functor(W, N, _), memberchk(N, [unused_cmp, unused_voidptr, empty_body]), !.
%% A CONVERSION'S WORD IS SAID WHERE ITS FULL EXPRESSION ENDS (1.6.196; clang's CheckCompletedExpr): `n = f(1.5,' then a `#warning'
%% line and `2.5);' says the directive's word first, then the statement's from the right to the left; the words before the
%% directive's line came before it. The end is the first token past the expression: the `;', an init-declarator's `,', the `)'
%% of a condition, which a statement follows, and the line's own place where the expression ends on it
dr_full_expr_word(W) :- ( W = noted(W1, _) ; W = pc(W1, _) ; W = mb(_, W1) ; W = ca_done(W1) ; W = bfi(W1) ), !, dr_full_expr_word(W1).
dr_full_expr_word(W) :- functor(W, N, _), memberchk(N, [null_conv, lit_conv, const_conv, bitfield_trunc, bitfield_one, ptr_bool]), !.
dr_full_expr_key(F, P, L, K) :- dr_tok_file(P, Ts), once(( append(_, Run, Ts), Run = [tok(_, _, L0)|_], L0 == L )),
    ( Run = [tok(kw, W, _)|_], memberchk(W, [int, char, short, long, unsigned, signed, float, double, '_Bool', bool, const, static, struct, union, enum, volatile, register, auto]) -> De = yes ; Run = [tok(kw, W1, _)|_], memberchk(W1, [if, while, switch]) -> De = cond ; De = no ),
    dr_full_expr_end(Run, 0, De, Le), Le > L, dr_pos_key(F, P, Le, K).
dr_full_expr_end([T, N|Ts], D, De, Le) :-
    (   T = tok(p, ';', _), D =< 0 -> T = tok(_, _, Le)
    ;   T = tok(p, ',', _), D =:= 0, De == yes -> T = tok(_, _, Le)
    ;   T = tok(p, ')', _), ( D =< 0, ( N = tok(p, '{', _) ; \+ N = tok(p, _, _) ) ; D =:= 1, De == cond ) -> T = tok(_, _, Le)
    ;   dr_tok_depth(T, D, D1), dr_full_expr_end([N|Ts], D1, De, Le) ).
%% the place of the token after a nameless typedef's `;'
dr_typedef_end_key(F, P, L, K) :- dr_tok_file(P, Ts), append(_, [tok(kw, typedef, L0)|R], Ts), L0 == L, !, dr_typedef_semi(R, 0, Lc, After), ( After = [T|_] -> arg(3, T, Ln) ; Ln = none ), dr_after_key(F, P, Lc, Ln, K).
dr_typedef_semi([T|Ts], D, Lc, After) :- ( T = tok(p, ';', Lc0), D =:= 0 -> Lc = Lc0, After = Ts ; ( T = tok(p, '{', _) -> D1 is D + 1 ; T = tok(p, '}', _) -> D1 is D - 1 ; D1 = D ), dr_typedef_semi(Ts, D1, Lc, After) ).
dr_line_next_key(F, P, L, K) :- dr_tok_file(P, Ts), ( member(T, Ts), arg(3, T, Ln), Ln > L -> true ; Ln = none ), dr_after_key(F, P, L, Ln, K).
%% ... the place of the token after the body that holds line L, or the first body at or after it (a body's end's word names the
%% function's first line): the next token of its file, or the first of a header that an #include between them brings
dr_body_next_key(F, P, L, K) :- dr_tok_file(P, Ts), dr_top_spans(Ts, [], Ss),
    ( member(s(Lo, Lc, After), Ss), Lo =< L, L =< Lc -> true ; member(s(Lo, Lc, After), Ss), Lo >= L -> true ),
    ( After = [T|_], arg(3, T, Ln) -> true ; Ln = none ), dr_after_key(F, P, Lc, Ln, K).
dr_after_key(F, P, Lc, Ln, K) :- ( nb_current('$dr_inc_chains', Cs) -> true ; Cs = [] ),
    findall(Li-Q, ( member(Q-Ch, Cs), last(Ch, X-Li), X == P, Li > Lc, ( Ln == none ; Li < Ln ) ), QIs0), msort(QIs0, QIs),
    (   member(_-Q, QIs), catch(dr_tok_file(Q, [T1|_]), _, fail) -> arg(3, T1, Lq), dr_pos_key(F, Q, Lq, K)
    ;   Ln \== none -> dr_pos_key(F, P, Ln, K)
    ;   dr_pos_key(F, P, 1000000000, K) ).
%% the braces at a file's top, a namespace's and a linkage specification's seen through
dr_top_spans([], _, []).
dr_top_spans([tok(p, '{', Lo)|Ts], Pr, Ss) :- !, ( dr_open_through(Pr) -> dr_top_spans(Ts, [], Ss) ; dr_span_close(Ts, 1, Lc, After), Ss = [s(Lo, Lc, After)|Ss1], dr_top_spans(After, [], Ss1) ).
dr_top_spans([T|Ts], Pr, Ss) :- ( Pr = [A|_] -> Pr1 = [T, A] ; Pr1 = [T] ), dr_top_spans(Ts, Pr1, Ss).
dr_open_through([tok(kw, namespace, _)|_]) :- !.
dr_open_through([tok(id, _, _), tok(kw, namespace, _)]) :- !.
dr_open_through([tok(str, _, _), tok(kw, extern, _)]) :- !.
dr_span_close([tok(p, '{', _)|Ts], D, Lc, A) :- !, D1 is D + 1, dr_span_close(Ts, D1, Lc, A).
dr_span_close([tok(p, '}', L1)|Ts], D, Lc, A) :- !, ( D =:= 1 -> Lc = L1, A = Ts ; D1 is D - 1, dr_span_close(Ts, D1, Lc, A) ).
dr_span_close([_|Ts], D, Lc, A) :- dr_span_close(Ts, D, Lc, A).
%% A DOUBLE LITERAL WHOSE NONZERO TEXT ROUNDS TO ZERO (1.6.122; clang's -Wliteral-range, Sema's ActOnNumericConstant: `magnitude of
%% floating-point constant too small for type 'double'; minimum is 4.9406564584124654E-324'): the reader holds such a literal as
%% 0.0, which `0.0' is too, so the number's spelling is read (dr_tiny_num/1), a decimal or a hexadecimal one with no suffix, a
%% nonzero digit in its mantissa and the value zero: `1e-400', `2e-324', `0x1p-2000' (1.6.196); `4e-324', which rounds to the
%% least denormal, and `0.0e-999' say nothing. A float's and a long double's are the lowering's (ir_lit_mag_float/1). It is read
%% where the macros put it, as every literal's word is (1.6.167, 1.6.196, dr_sp_xtoks/2): a body's at each use, with the macro's
%% note, an argument's once for each place of its parameter, none where the macro drops it. Among the other words by its line
%% (dr_token_warns/3)
dr_tiny_warns(F, Ws) :- nb_setval('$dr_sp', yes), ( catch(dr_tiny_words(F, Ws0), _, fail) -> true ; Ws0 = [] ), nb_setval('$dr_sp', no), Ws0 \== [], Ws = Ws0.
dr_tiny_words(F, Ws) :- dr_file_lines(F, Ss), ( member(S, Ss), string_codes(S, LC), dr_tiny_line(LC) -> true ; dr_macro_holds(F, tiny) ), !, dr_sp_xtoks(F, Xs),
    findall(W, ( member(tok(num, Cs, LT), Xs), dr_tiny_num(Cs), dr_line_file(LT, L), ( integer(LT) -> Ns = [] ; dr_arg_notes(LT, plain, Ns) ), ( Ns == [] -> W = w(lit_mag(small, double), none, L) ; W = w(mnoted(lit_mag(small, double), Ns), none, L) ) ), Ws).
%% ... a line that may hold one: a digit, or a digit and a dot, before an `e-' or a `p-', which such a number has but for hundreds of zeros
dr_tiny_line(LC) :- append(_, [A, E, 0'-, D|_], LC), memberchk(E, [0'e, 0'E, 0'p, 0'P]), D >= 0'0, D =< 0'9, ( A >= 0'0, A =< 0'9 ; A =:= 0'. ; A >= 0'a, A =< 0'f ; A >= 0'A, A =< 0'F ), !.
dr_tiny_num(Cs) :- catch(dr_tiny_num_(Cs), _, fail).
dr_tiny_num_([0'0, X|Cs0]) :- ( X =:= 0'x ; X =:= 0'X ), !, exclude(==(39), Cs0, Cs), append(Ms, [P|Es], Cs), ( P =:= 0'p ; P =:= 0'P ), !, ( Es = [S|Ds], ( S =:= 0'+ ; S =:= 0'- ) -> true ; Ds = Es, S = 0'+ ),
    Ds = [_|_], forall(member(D, Ds), ( D >= 0'0, D =< 0'9 )), number_codes(E0, Ds), ( S =:= 0'- -> E is -E0 ; E = E0 ), ( append(Is, [0'.|Fs], Ms) -> true ; Is = Ms, Fs = [] ), append(Is, Fs, Hs), forall(member(H, Hs), pp_hexdig(H)),
    pp_esc_value(Hs, 16, V), V > 0, length(Fs, NF), K is -1075 - (E - 4 * NF), K >= 0, length(Hs, NH), ( K >= 4 * NH -> true ; V =< 1 << K ).
dr_tiny_num_(Cs0) :- exclude(==(39), Cs0, Cs), ( memberchk(0'., Cs) ; memberchk(0'e, Cs) ; memberchk(0'E, Cs) ), !, forall(member(C, Cs), ( C >= 0'0, C =< 0'9 ; memberchk(C, [0'., 0'e, 0'E, 0'+, 0'-]) )),
    ( append(Ms, [E|Es], Cs), ( E =:= 0'e ; E =:= 0'E ) -> true ; Ms = Cs, Es = [0'0] ), member(D, Ms), D > 0'0, D =< 0'9, !, ( append(Is, [0'.|Fs], Ms) -> true ; Is = Ms, Fs = [] ),
    ( Is == [] -> I1 = [0'0] ; I1 = Is ), ( Fs == [] -> F1 = [0'0] ; F1 = Fs ), append(I1, [0'.|F1], A), append(A, [0'e|Es], B), number_codes(X, B), X =:= 0.0.
%% the words that the file's tokens give, by their lines
dr_token_warns(As, Bs, Ws) :- append(As, Bs, Cs), findall(L-W, ( member(W, Cs), arg(3, W, L) ), Ps), keysort(Ps, Ss), findall(W, member(_-W, Ss), Ws).
dr_merge_by_line([], Ws, Ws) :- !.
dr_merge_by_line(Gs, [], Gs) :- !.
dr_merge_by_line(Gs, [W|Ws], [W|Out]) :- dr_fold_word(W), !, dr_merge_by_line(Gs, Ws, Out).   % one that is put in its place after this (1.6.214, dr_fold_place/3): the words of the tokens stood before a parameter list's tag's, and so before an earlier function's
dr_merge_by_line([G|Gs], [W|Ws], [G|Out]) :- arg(3, G, LG0), ( integer(LG0) -> LG = LG0 ; catch(dr_line_file(LG0, LG), _, LG = LG0) ), integer(LG), W = w(_, P, LW), P == none, integer(LW), LW > LG, !, dr_merge_by_line(Gs, [W|Ws], Out).
dr_merge_by_line([G|Gs], [W|Ws], [W|Out]) :- W = w(err(E, _), P, L), P == none, G = w(tokw(M, _), _, LG), LG == L, catch(ir_rc_before_tok(E, M, L), _, fail), !, dr_merge_by_line([G|Gs], Ws, Out).   % an error whose name stands before the word's on their line (1.6.196)
dr_merge_by_line([G|Gs], [W|Ws], [G|Out]) :- ( G = w(GX, _, LG), ( GX = lexw(_, _) ; GX = mnoted(lexw(_, _), _) ; GX = tokw(_, _) ; GX = mnoted(tokw(_, _), _) ) ), W = w(_, P, LW), P == none, integer(LW), ( LW =:= LG -> true ; dr_late_in_body(W, LG) ), !, dr_merge_by_line(Gs, [W|Ws], Out).   % a word of the text (1.6.124, dr_pp_lex/2)
dr_merge_by_line([G|Gs], [W|Ws], [G|Out]) :- G = w(_, _, LG), W = w(_, P, LW), P == none, integer(LW), catch(ir_warn_at_once(G), _, fail), dr_late_in_body(W, LG), \+ dr_class_at(LG), !, dr_merge_by_line(Gs, [W|Ws], Out).   % the desugaring's word that clang says at once, before those of its body's end (1.6.196)
dr_merge_by_line([G|Gs], [W|Ws], [W|Out]) :- W = w(err(error(X, _), _), P, L), P == none, G = w(GX, _, LG), LG == L, dr_err_first(X, L, GX), !, dr_merge_by_line([G|Gs], Ws, Out).   % an error of the desugaring's before a word that it says later of its line (1.6.196)
dr_merge_by_line([G|Gs], [W|Ws], [W|Out]) :- G = w(GX, _, LG), W = w(WX, P, LW), P == none, LW == LG, catch(dr_conv_before(WX, GX, LG), _, fail), !, dr_merge_by_line([G|Gs], Ws, Out).   % an object's before a class on its line (1.6.196)
dr_merge_by_line([G|Gs], [W|Ws], [G|Out]) :- G = w(GW, _, LG), ( GW = const_conv(_, _, _, _, _) ; GW = lit_conv(_, _, _, _) ; GW = int_fp_conv(_, _, _, _) ; GW = braced_scalar(_, _) ; GW = tokw(_, _) ; GW = ord(_, _) ; GW = noplace(_, _) ; GW = mnoted(tokw(_, _), _) ; GW = mnoted(lit_mag(_, _), _) ), W = w(_, P, LW), P == none, LW == LG, !, dr_merge_by_line(Gs, [W|Ws], Out).   % a class's static member's, which its parse says, before a default member initializer's on its line (1.6.122)
dr_merge_by_line(Gs, [W|Ws], [W|Out]) :- dr_merge_by_line(Gs, Ws, Out).
%% ... a line of a class at the top, whose words its members' order gives (dr_co_order/3): the classes' lines are found once a file
dr_class_at(L) :- nb_current('$dr_tok_file', F-Ts), ( nb_current('$dr_cls_spans', F0-Ss), F0 == F -> true ; dr_cls_spans(Ts, no, Ss), nb_setval('$dr_cls_spans', F-Ss) ), member(A-B, Ss), A =< L, L =< B, !.
dr_cls_spans([], _, []).
dr_cls_spans([tok(K, V, L)|Ts], In, Ss) :-
    (   K == p, V == '{' -> ( In == ns -> dr_cls_spans(Ts, no, Ss) ; dr_span_close(Ts, 1, Lc, After), ( In == cls -> Ss = [L-Lc|Ss1] ; Ss = Ss1 ), dr_cls_spans(After, no, Ss1) )
    ;   K == p, memberchk(V, [';', '}']) -> dr_cls_spans(Ts, no, Ss)
    ;   K == p, V == '(' -> dr_cls_spans(Ts, fn, Ss)
    ;   K == kw, In == no, memberchk(V, [class, struct, union, enum]) -> dr_cls_spans(Ts, cls, Ss)
    ;   In == no, ( V == namespace ; V == extern ) -> dr_cls_spans(Ts, ns, Ss)
    ;   dr_cls_spans(Ts, In, Ss) ).
dr_err_first(X, L, GX) :- nb_current('$cpp_rc_said', Ss), member(s(X0, L0, Ws), Ss), X0 =@= X, ( L0 == L ; dr_line_file(L0, L1), L1 == L ), !, \+ ( member(W, Ws), W == GX ).
%% A CLASS'S WORDS IN THE ORDER THAT CLANG READS THE CLASS (1.6.196; [class.mem.general]/7, the complete-class contexts; Parser::ParseLexedMethodDeclarations,
%% ParseLexedMemberInitializers and ParseLexedMethodDefs): the declarations as they stand, and at the outermost class's end the default
%% arguments, then the default member initializers, then the bodies of its member functions. `struct Q { int m = 2.5; static constexpr signed
%% char k = 301; int f() { signed char c = 302; ... } int n = 4.5; };' over lines of its own says k's word, m's, n's, then c's; they
%% were said by their lines. A line that holds two of the kinds leaves its class as it was
dr_co_order(Ws0, F, Ws) :- Ws0 = [_, _|_], \+ member(w(err(_, _), _, _), Ws0), dr_tok_file(F, Ts0), dr_co_coded(Ts0, 1, Ts), dr_co_top(Ts, Cs), Cs \== [], dr_co_classes(Cs, Ts, Ws0, Ws).
%% ... each token's place its line and its number, so that two kinds of a line are told apart
dr_co_coded([], _, []).
dr_co_coded([tok(K, V, L)|Ts], I, Us) :- ( integer(L) -> C is L * 16777216 + I, Us = [tok(K, V, C)|Us1] ; Us = [tok(K, V, 0)|Us1] ), I1 is I + 1, dr_co_coded(Ts, I1, Us1).
dr_co_classes([], _, Ws, Ws).
dr_co_classes([c(A, B, Gs)|Cs], Ts, Ws0, Ws) :- ( dr_co_class(A, B, Gs, Ts, Ws0, Ws1) -> true ; Ws1 = Ws0 ), dr_co_classes(Cs, Ts, Ws1, Ws).
dr_co_class(A, B, Gs, Ts, Ws0, Ws) :- Gs \== [], dr_co_take(Ws0, 0, r(A, B, Ts), Pre, In, Post), In = [_, _|_], dr_co_keys(In, Gs, Ts, k(0, 0), [], KWs), keysort(KWs, S), findall(W, member(_-W, S), In1), append([Pre, In1, Post], Ws).
%% ... a default member initializer's word again is a constructor's of the class, which stands beside the constructor's own
dr_co_keys([], _, _, _, _, []).
dr_co_keys([W|Ws], Gs, Ts, K0, Seen, [K-W|KWs]) :- W = w(X, _, L), dr_co_group(X, L, Gs, Ts, K1), ( K1 = k(2, _), memberchk(X-L, Seen) -> K = K0 ; K = K1 ), dr_co_keys(Ws, Gs, Ts, K, [X-L|Seen], KWs).
%% ... the words of the class's lines, those of a template's instance and a constructor's at its use aside, which stand after them
dr_co_take([], _, _, [], [], []).
dr_co_take([W|Ws], D, Cl, Pre, In, Post) :- dr_co_depth(W, D, D1), ( D =:= 0, D1 =:= 0, dr_co_own(W, Cl) -> Pre = [], In = [W|In1], dr_co_rest(Ws, D1, Cl, In1, Post) ; Pre = [W|Pre1], dr_co_take(Ws, D1, Cl, Pre1, In, Post) ).
%% ... to the first of a constructor at its use: a word of the class past it is one said again
dr_co_rest([], _, _, [], []).
dr_co_rest([W|Ws], D, Cl, In, Post) :- dr_co_depth(W, D, D1),
    (   D =:= 0, D1 =:= 0, dr_co_own(W, Cl) -> In = [W|In1], dr_co_rest(Ws, D1, Cl, In1, Post)
    ;   W = w(ctor_use(_), _, _) -> In = [], Post = [W|Ws]
    ;   Post = [W|Post1], dr_co_rest(Ws, D1, Cl, In, Post1) ).
dr_co_depth(w(X, _, _), D, D1) :- ( X = '$inst'(on(_)) -> D1 is D + 1 ; X = '$inst'(off) -> D1 is D - 1 ; D1 = D ).
dr_co_own(w(X, P, L), r(A, B, Ts)) :- P == none, integer(L), \+ X = ctor_use(_), \+ X = uend(_), dr_co_within(X, L, A, B, Ts).
dr_co_group(X, L, Gs, Ts, G) :- findall(k(G1, C1), ( member(g(C1, C2, G1), Gs), L >= C1 >> 24, L =< C2 >> 24 ), Gs0), sort(Gs0, Gs1),
    (   Gs1 == [] -> G = k(0, 0)
    ;   dr_co_attr(X), Gs1 = [k(_, C0)|_], C0 >> 24 =:= L -> G = k(0, 0)   % an attribute's word on the line where a member's body or value begins is its declaration's (1.6.214)
    ;   dr_co_place(X, L, Ts, C) -> ( member(g(C1, C2, G1), Gs), C >= C1, C =< C2 -> G = k(G1, C1) ; G = k(0, 0) )
    ;   Gs1 = [G] ).
dr_co_attr(X0) :- ( X0 = mnoted(X, _) -> true ; X = X0 ), X = tokw(_, Fl), memberchk(Fl, [' [-Wignored-attributes]', ' [-Wunknown-attributes]']).
%% ... the token of a conversion's constant, the one of its line
dr_co_place(X, L, Ts, C) :- dr_conv_text(X, A), ( X = lit_conv(float, _, _, _) -> Kf = floatf ; Kf = float ), findall(C0, ( member(tok(K, V, C0), Ts), number(V), ( float(V) -> K == Kf ; true ), C0 >> 24 =:= L, term_to_atom(V, A1), A1 == A ), [C]).
dr_co_within(X, L, A, B, Ts) :- L0 is A >> 24, L1 is B >> 24, L >= L0, L =< L1, \+ ( ( L =:= L0 ; L =:= L1 ), dr_co_place(X, L, Ts, C), \+ ( C >= A, C =< B ) ).   % of the class, not beside it on its first or its last line
%% ... the file's classes, c(First line, Last line, [g(First, Last, Kind)]): 1 a default argument, 2 a default member initializer, 3 a body
dr_co_top([], []).
dr_co_top([tok(kw, K, L)|Ts], Cs) :- memberchk(K, [class, struct, union]), dr_co_head(Ts, 0, Ts1), !, dr_co_body(Ts1, L, B, Gs, Ts2), Cs = [c(L, B, Gs)|Cs1], dr_co_top(Ts2, Cs1).
dr_co_top([tok(p, ')', _)|Ts], Cs) :- dr_co_to_brace(Ts, 6, Ts1), !, dr_co_skip(Ts1, 1, _, Ts2), dr_co_top(Ts2, Cs).   % a function's body
dr_co_top([_|Ts], Cs) :- dr_co_top(Ts, Cs).
dr_co_to_brace([tok(p, '{', _)|Ts], _, Ts) :- !.
dr_co_to_brace([tok(K, V, _)|Ts], N, Ts1) :- N > 0, \+ ( K == p, memberchk(V, [';', ',', ')', '(', '=', '}']) ), N1 is N - 1, dr_co_to_brace(Ts, N1, Ts1).
%% a class's head to its brace: its name, `final', its bases with their template's arguments
dr_co_head([tok(p, '{', _)|Ts], 0, Ts) :- !.
dr_co_head([tok(K, V, _)|Ts], D, Ts1) :- ( K == p -> ( V == '<' -> D1 is D + 1 ; V == '>' -> D > 0, D1 is D - 1 ; memberchk(V, [':', '::', ',', '*', '&']) -> D1 = D ) ; memberchk(K, [id, kw, int]) -> D1 = D ), dr_co_head(Ts, D1, Ts1).
%% its items to its closing brace
dr_co_body([tok(p, '}', B)|Ts], _, B, [], Ts) :- !.
dr_co_body([tok(_, A, _), tok(p, ':', _)|Ts], L, B, Gs, Rest) :- memberchk(A, [public, private, protected]), !, dr_co_body(Ts, L, B, Gs, Rest).
dr_co_body([tok(p, ';', _)|Ts], L, B, Gs, Rest) :- !, dr_co_body(Ts, L, B, Gs, Rest).
dr_co_body(Ts, L, B, Gs, Rest) :- Ts = [_|_], dr_co_item(Ts, i(no, no, none), Gs, Gs1, Ts1), dr_co_body(Ts1, L, B, Gs1, Rest).
%% an item: i(static or a typedef, a parameter list passed, the token before)
dr_co_item([tok(p, ';', _)|Ts], _, Gs, Gs, Ts) :- !.
dr_co_item([tok(p, '}', L)|Ts], _, Gs, Gs, [tok(p, '}', L)|Ts]) :- !.
dr_co_item([tok(kw, K, _)|Ts], i(S, no, _), Gs0, Gs, Rest) :- memberchk(K, [class, struct, union]), dr_co_head(Ts, 0, Ts1), !, dr_co_body(Ts1, 0, _, Gs1, Ts2), append(Gs1, Gs2, Gs0), dr_co_item(Ts2, i(S, no, k), Gs2, Gs, Rest).
dr_co_item([tok(kw, enum, _)|Ts], i(S, no, _), Gs0, Gs, Rest) :- dr_co_head(Ts, 0, Ts1), !, dr_co_skip(Ts1, 1, _, Ts2), dr_co_item(Ts2, i(S, no, k), Gs0, Gs, Rest).
dr_co_item([tok(p, '(', L)|Ts], i(S, _, _), Gs0, Gs, Rest) :- !, dr_co_params(Ts, 1, none, L, Gs0, Gs1, Ts1), dr_co_item(Ts1, i(S, yes, ')'), Gs1, Gs, Rest).
dr_co_item([tok(p, ':', L)|Ts], i(_, yes, _), [g(L, E, 3)|Gs], Gs, Rest) :- !, dr_co_inits(Ts, E, Rest).   % a constructor's initializers and body
dr_co_item([tok(p, '{', L)|Ts], i(S, F, _), Gs0, Gs, Rest) :- !, dr_co_skip(Ts, 1, E, Ts1), ( F == yes -> Gs0 = [g(L, E, 3)|Gs], Rest = Ts1 ; ( S == yes -> Gs1 = Gs0 ; Gs0 = [g(L, E, 2)|Gs1] ), dr_co_item(Ts1, i(S, F, '}'), Gs1, Gs, Rest) ).
dr_co_item([tok(p, '=', L)|Ts], i(S, F, _), Gs0, Gs, Rest) :- !, dr_co_value(Ts, 0, L, E, Ts1), ( ( S == yes ; F == yes ) -> Gs1 = Gs0 ; Gs0 = [g(L, E, 2)|Gs1] ), dr_co_item(Ts1, i(S, F, '='), Gs1, Gs, Rest).
dr_co_item([tok(_, V, _)|Ts], i(S0, F, _), Gs0, Gs, Rest) :- ( memberchk(V, [static, typedef, using]) -> S = yes ; S = S0 ), dr_co_item(Ts, i(S, F, V), Gs0, Gs, Rest).
dr_co_skip([tok(p, V, L)|Ts], D, E, Rest) :- memberchk(V, ['{', '}']), !, ( V == '{' -> D1 is D + 1 ; D1 is D - 1 ), ( D1 =:= 0 -> E = L, Rest = Ts ; dr_co_skip(Ts, D1, E, Rest) ).
dr_co_skip([_|Ts], D, E, Rest) :- dr_co_skip(Ts, D, E, Rest).
%% a value to its `,' or `;'
dr_co_value([T|Ts], D, L0, E, Rest) :- T = tok(K, V, L), ( K == p, D =:= 0, memberchk(V, [',', ';', '}']) -> E = L0, Rest = [T|Ts] ; ( K == p, memberchk(V, ['(', '{', '[']) -> D1 is D + 1 ; K == p, memberchk(V, [')', '}', ']']) -> D1 is D - 1 ; D1 = D ), dr_co_value(Ts, D1, L, E, Rest) ).
%% a parameter list, its default arguments
dr_co_params([tok(p, ')', L)|Ts], 1, Df, _, Gs0, Gs, Ts) :- !, ( Df == none -> Gs = Gs0 ; Gs0 = [g(Df, L, 1)|Gs] ).
dr_co_params([tok(p, ',', L)|Ts], 1, Df, _, Gs0, Gs, Rest) :- Df \== none, !, Gs0 = [g(Df, L, 1)|Gs1], dr_co_params(Ts, 1, none, L, Gs1, Gs, Rest).
dr_co_params([tok(p, '=', L)|Ts], 1, _, _, Gs0, Gs, Rest) :- !, dr_co_params(Ts, 1, L, L, Gs0, Gs, Rest).
dr_co_params([tok(K, V, L)|Ts], D, Df, _, Gs0, Gs, Rest) :- ( K == p, memberchk(V, ['(', '{', '[']) -> D1 is D + 1 ; K == p, memberchk(V, [')', '}', ']']) -> D1 is D - 1 ; D1 = D ), dr_co_params(Ts, D1, Df, L, Gs0, Gs, Rest).
%% a constructor's initializers, whose braces follow a name, and its body's, which follow a `)' or a `}'
dr_co_inits(Ts, E, Rest) :- dr_co_inits(Ts, none, E, Rest).
dr_co_inits([tok(p, '{', _)|Ts], Pv, E, Rest) :- !, dr_co_skip(Ts, 1, E1, Ts1), ( memberchk(Pv, [')', '}']) -> E = E1, Rest = Ts1 ; dr_co_inits(Ts1, '}', E, Rest) ).
dr_co_inits([tok(_, V, _)|Ts], _, E, Rest) :- dr_co_inits(Ts, V, E, Rest).
%% `signed char c = 300; struct S { static constexpr signed char k = 301; };' on one line: the object's constant stands before the brace that
%% opens the class, each found once on the line; a default member initializer in that class is said after the member's, at the class's end
dr_conv_before(WX, GX, L) :- dr_conv_text(WX, A), dr_conv_text(GX, B), nb_current('$ccl_src_file', F), dr_file_lines(F, Ss), nth1(L, Ss, S0), string_codes(S0, Cs), atom_codes(S, Cs), dr_once_in(S, A, PA), dr_once_in(S, B, PB), PA < PB,
    N is PB - PA, sub_atom(S, PA, N, _, M), findall(x, sub_atom(M, _, 1, _, '{'), Os), findall(x, sub_atom(M, _, 1, _, '}'), Xs), length(Os, O), length(Xs, X), O > X.
dr_conv_text(const_conv(_, _, V, _, _), A) :- atomic(V), atom_length(V, N), sub_atom(V, 0, N, 0, A).
dr_conv_text(lit_conv(_, _, V, _), A) :- atomic(V), atom_length(V, N), sub_atom(V, 0, N, 0, A).
dr_once_in(S, A, P) :- findall(P0, ( sub_atom(S, P0, N, _, A), P1 is P0 + N, \+ ( sub_atom(S, P1, 1, _, C), \+ memberchk(C, [';', ',', ' ', ')', '}']) ) ), [P]).
dr_ptr_warn_tail(sign, ' converts between pointers to integer types with different sign', ' [-Wpointer-sign]').
dr_ptr_warn_tail(plain_char, ' converts between pointers to integer types where one is of the unique plain \'char\' type and the other is not', ' [-Wpointer-sign]').
dr_ptr_warn_tail(discards, ' discards qualifiers', ' [-Wincompatible-pointer-types-discards-qualifiers]').
dr_ptr_warn_tail(address, ' changes address space of pointer', error).   % clang's address_space (1.6.196)
dr_ptr_warn_tail(address_nested, ' changes address space of nested pointer', error).
dr_ptr_warn_tail(nested, ' discards qualifiers in nested pointer types', ' [-Wincompatible-pointer-types-discards-qualifiers]').
dr_ir_warnings_([], _, _).
dr_ir_warnings_(Ws, F0, _) :- nb_current('$dr_dry', D), D \== no, !, ( D == collect -> nb_getval('$dr_collected', Cs), nb_setval('$dr_collected', [warns(Ws, F0)|Cs]) ; true ).   % words about a stop, asked and not said (1.6.196, dr_collect/3)
dr_ir_warnings_([w(err(E, Nt), P, _)|Ws], F0, Last) :- !, ( P == none -> F = F0 ; F = P ), nb_setval('$ir_fail_file', P), nb_setval('$dr_err_last', Last), dr_report(F0, E), nb_setval('$dr_err_last', none), dr_error_note(F0, E, Nt), nb_setval('$ir_fail_file', none), dr_ir_warnings_(Ws, F0, F).   % an error that the build went on from (1.6.196, library(ccl_recover))
dr_ir_warnings_([w(mnoted(X, Ns0), P, L)|Ws], F0, Last) :- !, ( P == none -> F = F0 ; F = P ), dr_inc_again(Ns0, Ns), nb_setval('$dr_mnote', Ns), dr_ir_warning(F, Last, X, L), nb_setval('$dr_mnote', none), dr_ir_warnings_(Ws, F0, F).   % a word of the tokens with the bodies in place, its macro's note with it (1.6.167, dr_xscan_new/4)
dr_ir_warnings_([w(X, P, L)|Ws], F0, Last) :- \+ nb_current('$dr_moved', yes), dr_bf_item(X, item(N, p(I, Ns))), ( P == none -> F = F0 ; F = P ), ( X = bfi(X0) -> true ; X0 = X ), arg(2, X0, V), catch(dr_bf_place(F, L, N, I, Ns, V, It), _, fail), !,   % a bit-field's word at its item (1.6.196)
    (   dr_bf_true(X, _), dr_true_first(It), catch(pp_macro(true, obj, _), _, fail), \+ catch(dr_obj_define_line(F, true, _), _, fail) -> true
    ;   dr_first_line(It, L1), ( It = [tok(id, M, _)|_], catch(pp_macro(M, obj, _), _, fail), catch(dr_macro_chain(F, M, Mn), _, fail) -> true ; Mn = none ),
        nb_setval('$dr_mnote', Mn), dr_ir_warning(F, Last, X, L1), nb_setval('$dr_mnote', none) ),
    dr_ir_warnings_(Ws, F0, F).
dr_ir_warnings_([w(X, P, L)|Ws], F0, Last) :- dr_bf_true(X, Nm), ( P == none -> F = F0 ; F = P ), catch(dr_true_start(F, L, Nm), _, fail), !, dr_ir_warnings_(Ws, F0, Last).   % stdbool's `true' for a one-bit field (1.6.121)
dr_ir_warnings_([w(W, P, L)|Ws], F0, Last) :- ( W = range_cmp(K, _, _) ; W = bool_cmp(K, _, _) ), ( P == none -> F = F0 ; F = P ), catch(dr_cmp_notes(F, L, K, Ns), _, fail), Ns \== [], !,   % a comparison that a macro writes (1.6.196)
    nb_setval('$dr_mnote', Ns), dr_ir_warning(F, Last, W, L), nb_setval('$dr_mnote', none), dr_ir_warnings_(Ws, F0, F).
dr_ir_warnings_([w(X, P, L)|Ws], F0, Last) :- dr_op_word(X, _), ( P == none -> F = F0 ; F = P ), catch(dr_op_place(X, F, L, R), _, fail), !,   % an operator's word at its operator (1.6.196)
    (   R == drop -> dr_ir_warnings_(Ws, F0, Last)
    ;   R = at(C1, Ns), dr_code_file(F, C1, F1, L1), nb_setval('$dr_mnote', Ns), dr_ir_warning(F1, Last, X, L1), nb_setval('$dr_mnote', none), dr_ir_warnings_(Ws, F0, F1) ).
dr_ir_warnings_([w(X, P, L)|Ws], F0, Last) :- \+ nb_current('$dr_moved', yes), dr_vp_word(X, _, _), ( P == none -> F = F0 ; F = P ), catch(dr_word_place(X, F, L, C1, Ns), _, fail), !,   % its place among the tokens (1.6.196), in the file whose text an #include put there
    ( C1 == none -> dr_ir_warnings_(Ws, F0, Last) ; dr_code_file(F, C1, F1, L1), nb_setval('$dr_mnote', Ns), dr_ir_warning(F1, Last, X, L1), nb_setval('$dr_mnote', none), dr_ir_warnings_(Ws, F0, F1) ).
dr_ir_warnings_([w(X, P, L)|Ws], F0, Last) :- \+ nb_current('$dr_moved', yes), dr_valued(X, V), ( P == none -> F = F0 ; F = P ), catch(dr_value_line(F, L, V, L1), _, fail), !,   % a value on a later line of its statement (1.6.122)
    nb_setval('$dr_moved', yes), ( catch(dr_ir_warnings_([w(X, P, L1)], F0, Last), E, ( nb_setval('$dr_moved', no), throw(E) )) -> true ; true ), nb_setval('$dr_moved', no), dr_ir_warnings_(Ws, F0, F).
dr_ir_warnings_([w(X, P, L)|Ws], F0, Last) :- dr_valued(X, V), ( P == none -> F = F0 ; F = P ), catch(dr_value_mnote(F, L, V, N), _, fail), \+ catch(dr_item_other(X, F, L, N), _, fail), !,   % a value that a macro writes (1.6.121), its own item's (1.6.167)
    nb_setval('$dr_mnote', N), dr_ir_warning(F, Last, X, L), nb_setval('$dr_mnote', none), dr_ir_warnings_(Ws, F0, F).
dr_ir_warnings_([w(X, P, L)|Ws], F0, Last) :- X =.. [W, Fd, init(M, I)], memberchk(W, [unset_field, unset_ref]), ( P == none -> F = F0 ; F = P ), !,   % a field read before its constructor sets it, at the read's line (1.6.196)
    ( catch(dr_unset_line(F, L, M, Fd, I, L1), _, fail) -> true ; L1 = L ), dr_ir_warning(F, Last, X, L1), dr_ir_warnings_(Ws, F0, F).
dr_ir_warnings_([w(reorder_init(Prev, Cur), P, L)|Ws], F0, Last) :- ( P == none -> F = F0 ; F = P ), catch(dr_reorder_lines(F, L, Prev, Cur, L1, LN), _, fail), !,   % C++'s designators' lines (1.6.122)
    dr_ir_warning(F, Last, reorder_at(Prev, Cur, LN), L1), dr_ir_warnings_(Ws, F0, F).
dr_ir_warnings_([w(excess_at(K, D, R), P, L)|Ws], F0, Last) :- ( P == none -> F = F0 ; F = P ), findall(x, ( member(w(excess_at(_, D1, R1), P1, L2), Ws), P1 == P, L2 == L, D1 == D, R1 == R ), Lf), length(Lf, Later), catch(dr_excess_line(F, L, D, R, Later, L1), _, fail), !,   % the excess item's line (1.6.157)
    dr_ir_warning(F, Last, excess_at(K, D, R), L1), dr_ir_warnings_(Ws, F0, F).
dr_ir_warnings_([w(fold_vla(N), P, L)|Ws], F0, Last) :- ( P == none -> F = F0 ; F = P ), catch(dr_name_line(F, L, N, L1), _, fail), L1 =\= L, !,   % the declarator's name's line (1.6.183)
    dr_ir_warnings_([w(fold_vla(N), P, L1)|Ws], F0, Last).
dr_ir_warnings_([w(str_plus(S), P, L)|Ws], F0, Last) :- !, ( P == none -> F = F0 ; F = P ),   % a string plus an integer that a macro writes (1.6.115)
    ( catch(dr_str_plus_note(F, L, N), _, fail) -> true ; N = none ), nb_setval('$dr_mnote', N),
    dr_ir_warning(F, Last, str_plus(S), L), nb_setval('$dr_mnote', none), dr_ir_warnings_(Ws, F0, F).
dr_ir_warnings_([w(init_over(K, NR, OR, SE, N, Total), P, L)|Ws], F0, Last) :- !, ( P == none -> F = F0 ; F = P ),   % an item that overrides an earlier one (1.6.115)
    ( catch(dr_io_lines(F, L, N, Total, Rs), _, fail) -> dr_io_line(NR, Rs, L, LW, MW), dr_io_line(OR, Rs, L, LN, MN) ; LW = L, LN = L, MW = none, MN = none ),
    dr_io_mnote(F, MW, NW), dr_io_mnote(F, MN, NN), nb_setval('$dr_mnote', NW),   % an item that a macro writes: clang's note of the macro (1.6.115)
    dr_ir_warnings_([w(init_over_at(K, SE, LN, NN), P, LW)], F0, Last), nb_setval('$dr_mnote', none), dr_ir_warnings_(Ws, F0, F).
dr_ir_warnings_([w(mb(Tok, bool_cmp(K, R, In)), P, L)|Ws], F0, Last) :- !, ( P == none -> F = F0 ; F = P ),   % a truth value beside a macro's 0 or 1 says nothing, stdbool's `true' and `false' and `YES' and `NO' apart, as clang's IsEnumConstOrFromMacro has them (1.6.168)
    (   catch(dr_macro_body_word(F, L, Tok), _, fail), \+ catch(dr_line_bool_macro(F, L), _, fail) -> dr_ir_warnings_(Ws, F0, Last)
    ;   W = bool_cmp(K, R, In), ( catch(dr_op_place(W, F, L, at(L1, Ns)), _, fail) -> true ; L1 = L, Ns = [] ), nb_setval('$dr_mnote', Ns), dr_ir_warnings_([w(W, P, L1)], F0, Last), nb_setval('$dr_mnote', none), dr_ir_warnings_(Ws, F0, F) ).   % at its operator, with its macro's note (1.6.196)
dr_ir_warnings_([w(mb(Tok, W), P, L)|Ws], F0, Last) :- !, ( P == none -> F = F0 ; F = P ),   % a value thrown away that a macro's body writes says nothing (1.6.115)
    (   ( W = comma_left ; W = pc(_, cmp(comma_left)) ), catch(dr_comma_place(F, L, Tok, W, LT), _, fail) -> true ; LT = none ),   % a comma's left operand, by the operator's own (1.6.196)
    (   ( LT = b(_, _, _) -> true ; LT == none, catch(dr_macro_body_word(F, L, Tok), _, fail) ) -> dr_ir_warnings_(Ws, F0, Last)
    ;   ( LT \== none, \+ integer(LT), dr_one_range(Tok), catch(dr_arg_notes(LT, fix, N), _, fail), N \== [] -> true ; W \= pc(_, paren), catch(dr_macro_arg_note(F, L, Tok, N), _, fail) -> true ; N = none ), nb_setval('$dr_mnote', N),   % ... and a macro's argument's, clang's note (dr_mnote_say/0)
        ( LT \== none, catch(dr_line_file(LT, L1), _, fail), integer(L1) -> true ; L1 = L ),   % a comma's left operand on a later line of its statement (1.6.196)
        dr_ir_warnings_([w(W, P, L1)], F0, Last), nb_setval('$dr_mnote', none), dr_ir_warnings_(Ws, F0, F) ).
dr_ir_warnings_([w(ctor_use(N), P, L)|Ws], F0, Last) :- !, ( P == none -> F = F0 ; F = P ),   % an implicit default constructor's words at its first use (1.6.196)
    ( nb_current('$ir_ctor_words', Cs0) -> true ; Cs0 = [] ), ( select(N-CWs, Cs0, Cs) -> nb_setval('$ir_ctor_words', Cs), dr_ctor_words(CWs, N, F, L, [], [], _, Es), dr_ir_warnings_(Es, F0, Last), dr_ir_warnings_(Ws, F0, F) ; dr_ir_warnings_(Ws, F0, Last) ).
dr_ir_warnings_([w(ctx(W, Ns), P, L)|Ws], F0, Last) :- !, ( P == none -> F = F0 ; F = P ), dr_ir_warnings_([w(W, P, L)], F0, Last), forall(member(n(NF, NL, T), Ns), dr_note_line(NF, NL, [T])), dr_ir_warnings_(Ws, F0, F).
dr_ir_warnings_([w(visibility(W, Tag), P, L)|Ws], F0, Last) :- Tag \== said, !, ( P == none -> F = F0 ; F = P ),   % a tag of a parameter list, at the tag (1.6.196, ir_vis_units/1)
    ( catch(dr_vis_macro(F, L, W, Tag, LM, Ns), _, fail) -> nb_setval('$dr_mnote', Ns), dr_ir_warning(F, Last, visibility(W, said), LM), nb_setval('$dr_mnote', none), dr_ir_warnings_(Ws, F0, F)
    ; catch(dr_vis_place(F, L, W, Tag, LT, W1), _, fail) -> dr_ir_warnings_([w(visibility(W1, said), P, LT)|Ws], F0, Last) ; dr_ir_warnings_(Ws, F0, Last) ).
dr_ir_warnings_([w(knr_promoted(Fn, N, I, A, B, L0), P, L)|Ws], F0, Last) :- L0 \= at(_), !, ( P == none -> F = F0 ; F = P ),   % a K&R parameter's, at its own declaration (1.6.196, ir_knr_promoted/4)
    ( catch(dr_knr_place(F, L, Fn, N, LT), _, fail) -> true ; LT = L ), ( L0 == builtin -> NL = none ; catch(dr_knr_proto(F, L0, Fn, I, NL), _, fail) -> true ; NL = L0 ),
    dr_ir_warnings_([w(knr_promoted(Fn, N, I, A, B, at(NL)), P, LT)|Ws], F0, Last).
dr_ir_warnings_([w(fmt(C, call, sarr(K, H, Nd, I)), P, L)|Ws], F0, Last) :- !, ( P == none -> F = F0 ; F = P ), C = c(N, _),   % an argument for `[static 3]', where a declaration's tokens have the word (1.6.196, ir_static_args/3)
    ( catch(dr_static_param(F, N, I, NF, NL), _, fail) -> dr_ir_warnings_([w(fmt(C, call, sarr(K, H, Nd, NF, NL)), P, L)|Ws], F0, Last) ; dr_ir_warnings_(Ws, F0, Last) ).
dr_ir_warnings_([w('$inst'(X), _, _)|Ws], F0, Last) :- !, ( nb_current('$dr_inst', St0), is_list(St0) -> true ; St0 = [] ), ( X = on(Ns) -> St = [Ns|St0] ; St0 = [_|St] -> true ; St = [] ), nb_setval('$dr_inst', St), dr_ir_warnings_(Ws, F0, Last).   % an instance's words begin and end (1.6.196, ir_inst_marked/3)
dr_ir_warnings_([w(nd(Tok, W), P, L)|Ws], F0, Last) :- !, ( P == none -> F = F0 ; F = P ),   % a call whose result is to be used, at its callee's own line with every macro's note (1.6.196, ir_unused_say/3)
    ( catch(dr_nd_place(F, L, Tok, LT), _, fail) -> dr_line_file(LT, L1), ( integer(LT) -> Ns = none ; catch(dr_line_notes(LT, Ns), _, fail) -> true ; Ns = none ) ; L1 = L, Ns = none ),
    nb_setval('$dr_mnote', Ns), dr_ir_warning(F, Last, W, L1), nb_setval('$dr_mnote', none), dr_ir_warnings_(Ws, F0, F).
dr_ir_warnings_([w(return_type(K, N, L0), _, _)|Ws], F0, Last) :- !, ( atom(N), catch('$ir_hfile'(N, P), _, fail), atom(P) -> F = P ; F = F0 ), ( catch(dr_close_line(F, L0, L1), _, fail) -> L = L1 ; L = L0 ),   % a body's end: its closing brace's line (1.6.105, ck_return_type_warn/3)
    dr_ir_warning(F, Last, return_type(K), L), dr_ir_warnings_(Ws, F0, F).
dr_ir_warnings_([w(noted(W, arg(C, I)), P, L)|Ws], F0, Last) :- !, ( P == none -> F = F0 ; F = P ),   % ... and one with no note of a parameter (1.6.117)
    ( catch(dr_word_place(W, F, L, L9, N), _, fail) -> L1 = L9 ; catch(dr_arg_line_v(F, L, C, I, W, L1), _, fail) -> true ; catch(dr_arg_line(F, L, C, I, L1), _, fail) -> true ; L1 = L ),
    ( nonvar(N) -> true ; dr_valued(W, V), catch(dr_value_mnote(F, L1, V, N), _, fail) -> true ; N = none ), nb_setval('$dr_mnote', N),   % an argument that a macro writes (1.6.121)
    ( L1 == none -> true ; dr_ir_warning(F, Last, W, L1) ), nb_setval('$dr_mnote', none), dr_ir_warnings_(Ws, F0, F).
dr_ir_warnings_([w(noted(W, param(C, DL, I, PN)), P, L)|Ws], F0, Last) :- !, ( P == none -> F = F0 ; F = P ),   % a passed argument's, at the argument's line (1.6.116)
    ( catch(dr_arg_line(F, L, C, I, L1), _, fail) -> true ; L1 = L ), dr_ir_warning(F, Last, noted(W, param(C, DL, I, PN)), L1), dr_ir_warnings_(Ws, F0, F).
dr_ir_warnings_([w(pc(W, How), P, L)|Ws], F0, Last) :- !, ( P == none -> F = F0 ; F = P ),   % a comparison's words or, in parentheses, the value's (1.6.112)
    ( How = cmp(Alt) -> Half = cmp, Kind = Alt ; Half = paren, Kind = W ),
    (   Kind == unused_value, catch(dr_pc_next(F, L, Half, K), _, fail), catch(dr_paren_cmp_k(F, L, K, Paren), _, fail) -> true   % the K-th comparison statement of the line (1.6.116)
    ;   catch(dr_paren_cmp(F, L, Kind), _, fail) -> Paren = yes ; Paren = no ),
    ( ( Half == cmp, Paren == no ; Half == paren, Paren == yes ) -> Say = yes ; Say = no ),
    ( Say == yes -> dr_ir_warning(F, Last, W, L), dr_ir_warnings_(Ws, F0, F) ; dr_ir_warnings_(Ws, F0, Last) ).
dr_ir_warnings_([w(se(L2, W), P, L)|Ws], F0, Last) :- !, ( P == none -> F = F0 ; F = P ),   % a statement expression's value thrown away, at its last expression's line, where the file writes it (1.6.113)
    ( catch(( dr_tok_file(F, Ts), append(_, [tok(p, '(', L), tok(p, '{', _)|_], Ts) ), _, fail) -> dr_ir_warnings_([w(W, P, L2)], F0, Last), dr_ir_warnings_(Ws, F0, F) ; dr_ir_warnings_(Ws, F0, Last) ).
dr_ir_warnings_([W0|Ws], F0, Last) :- W0 = w(deprecated(N, M, AT, NF), P, L), atom(NF), ccl_lang(cpp), dr_dt_read(W0), ( P == none -> F = F0 ; F = P ), catch(dr_word_notes(F, L, N, Ns), _, fail), Ns \== [], !,   % C++'s type that a macro writes (1.6.196)
    dr_ir_warnings_([w(deprecated(N, M, AT, mac(NF, Ns)), P, L)|Ws], F0, Last).
dr_ir_warnings_([w(W, P, L)|Ws], F0, Last) :- ( W = sizeof_ptr_div(_, _, _) ; W = sizeof_arr_div(_, _, _, _, _, _) ), !, ( P == none -> F = F0 ; F = P ),   % sizeof over sizeof, as the file's tokens write it (1.6.123)
    ( catch(dr_sizeof_div(F, L, W, W1, L1), _, fail) -> dr_ir_warning(F, Last, W1, L1), dr_fmt_macro_done, Last1 = F ; Last1 = Last ), dr_ir_warnings_(Ws, F0, Last1).
dr_ir_warnings_([w(no_declaration, P, L)|Ws], F0, Last) :- ( P == none -> F = F0 ; F = P ), catch(( dr_tok_file(F, Ts), memberchk(tok(kw, typedef, L), Ts) ), _, fail), !, dr_ir_warnings_(Ws, F0, Last).   % a typedef of no name: the tokens' own words (1.6.123, dr_spec_warns/2)
dr_ir_warnings_([w(mem_at(J, W), P, L)|Ws], F0, Last) :- !, nb_setval('$dr_memk', J), dr_ir_warnings_([w(W, P, L)|Ws], F0, Last).   % the J-th call of its name on the line (1.6.196, ir_memaccess_next/1)
dr_ir_warnings_([w(W0, P, L)|Ws], F0, Last) :- ( W0 = memaccess_dyn(N, I, _, _, _, _) ; W0 = memaccess_nontriv(N, _), I = 1 ), !, ( P == none -> F = F0 ; F = P ),   % at the argument (1.6.196)
    ( catch(( dr_vp_tokens(F, L, Xs), dr_memaccess_rest(N, Xs, Rest), dr_io_close(Rest, 0, ')', Rs), append(In, Rs, Rest), dr_ar_parts(In, 0, [], As), nth1(I, As, [tok(_, _, LT)|_]), dr_line_file(LT, L1) ), _, fail) -> true ; L1 = L ), dr_ir_warning(F, Last, W0, L1), dr_ir_warnings_(Ws, F0, F).
dr_ir_warnings_([w(W0, P, L)|Ws], F0, Last) :- ( W0 = memaccess_expr(N, _, _, _) ; W0 = memaccess_type(N, _, _, _) ), atom(N), ( P == none -> F = F0 ; F = P ),   % a memory function's size that a macro writes or is given (1.6.170, dr_memaccess_macro/5)
    ( W0 = memaccess_type(_, _, _, _) -> MK = type ; MK = expr ), catch(dr_memaccess_xplace(F, L, N, MK, LT), _, fail), \+ integer(LT), dr_memaccess_macro(W0, LT, W1, L1, Ns), !,
    ( Ns == [] -> dr_ir_warning(F, Last, W1, L1) ; nb_setval('$dr_mnote', Ns), dr_ir_warning(F, Last, W1, L1), nb_setval('$dr_mnote', none) ), dr_ir_warnings_(Ws, F0, F).
dr_ir_warnings_([w(W0, P, L)|Ws], F0, Last) :- ( W0 = memaccess_expr(N, _, _, _) ; W0 = memaccess_type(N, _, _, _) ), atom(N), atom_concat('__builtin___', _, N), ( P == none -> F = F0 ; F = P ),   % a _chk builtin that a macro's body writes is named by the macro, clang's readable name (1.6.167)
    catch(dr_call_macro(F, L, N, M), _, fail), !, W0 =.. [Fn, _|R], W1 =.. [Fn, M|R], dr_ir_warnings_([w(W1, P, L)|Ws], F0, Last).
dr_ir_warnings_([w(W, P, L)|Ws], F0, Last) :- ( W = memaccess_expr(N, _, _, _) ; W = memaccess_type(N, _, _, _) ), ( P == none -> F = F0 ; F = P ),   % a memory function's size on a later line of its call: the word at the sizeof's line, as clang's (1.6.167)
    ( functor(W, memaccess_type, _) -> MK = type ; MK = expr ), ( catch(dr_memaccess_xplace(F, L, N, MK, L1), _, fail), integer(L1) -> true ; catch(dr_memaccess_line(F, L, N, L1), _, fail) ), L1 \== L, !, dr_ir_warning(F, Last, W, L1), dr_ir_warnings_(Ws, F0, F).
dr_ir_warnings_([w(alignof_gnu(J, Tot, Form), P, L)|Ws], F0, Last) :- !, ( P == none -> F = F0 ; F = P ),   % C's `_Alignof' of an expression, by the token's spelling (1.6.168)
    (   catch(dr_sizeof_at(F, L, J, Tot, Form, R), _, fail), ( R = at(Sp, L1, LT) -> true ; R = macro(Sp, LT), dr_line_file(LT, L1) ), memberchk(Sp, ['_Alignof', alignof])   % ... an operand that a macro writes hides it not (1.6.196)
    ->  ( integer(LT) -> Ns = [] ; catch(dr_arg_notes(LT, ranged, Ns), _, fail) -> true ; Ns = [] ),
        ( Ns == [] -> dr_ir_warning(F, Last, alignof_gnu(Sp), L1) ; nb_setval('$dr_mnote', Ns), dr_ir_warning(F, Last, alignof_gnu(Sp), L1), nb_setval('$dr_mnote', none) ), dr_ir_warnings_(Ws, F0, F)
    ;   dr_ir_warnings_(Ws, F0, Last) ).
dr_ir_warnings_([w(alignof_gnu(Sp), P, L)|Ws], F0, Last) :- atom(Sp), ( P == none -> F = F0 ; F = P ), catch(dr_word_notes(F, L, Sp, Ns), _, fail), Ns \== [], !,   % ... the read's, of a macro's body (1.6.196)
    nb_setval('$dr_mnote', Ns), dr_ir_warning(F, Last, alignof_gnu(Sp), L), nb_setval('$dr_mnote', none), dr_ir_warnings_(Ws, F0, F).
dr_ir_warnings_([w(uneval_at(J, Tot, Form, W), P, L)|Ws], F0, Last) :- !, ( P == none -> F = F0 ; F = P ),   % ... a word at its sizeof's line (1.6.196, ir_uneval_decay/4)
    ( catch(dr_sizeof_at(F, L, J, Tot, Form, at(_, L1, _)), _, fail) -> true ; L1 = L ), dr_ir_warnings_([w(W, P, L1)|Ws], F0, Last).
dr_ir_warnings_([w(uneval_side(J, Tot, Form), P, L)|Ws], F0, Last) :- ( P == none -> F = F0 ; F = P ), catch(dr_sizeof_at(F, L, J, Tot, Form, R), _, fail), !,   % an unevaluated operand's word at its sizeof's line, none where a macro writes it (1.6.168)
    ( R = at(_, L1, _) -> dr_ir_warning(F, Last, uneval_side(J, Tot, Form), L1), dr_ir_warnings_(Ws, F0, F) ; dr_ir_warnings_(Ws, F0, Last) ).
dr_ir_warnings_([w(unseq(Kd, N, K, Tot, Form), P, L)|Ws], F0, Last) :- ( P == none -> F = F0 ; F = P ), catch(dr_unseq_line(F, L, N, K, Tot, Form, L1, Ns), _, fail), ( L1 \== L ; Ns \== [] ), !,   % an unsequenced word at its modification's line, with its macro's notes (1.6.168)
    ( Ns == [] -> dr_ir_warning(F, Last, unseq(Kd, N, K, Tot, Form), L1) ; nb_setval('$dr_mnote', Ns), dr_ir_warning(F, Last, unseq(Kd, N, K, Tot, Form), L1), nb_setval('$dr_mnote', none) ), dr_ir_warnings_(Ws, F0, F).
dr_ir_warnings_([w(uend(_), _, _)|Ws], F0, Last) :- nb_getval('$dr_errors', N), N > 0, !, dr_ir_warnings_(Ws, F0, Last).   % after an error clang says no word of the unit's end (1.6.214)
dr_ir_warnings_([w(What, P, L)|Ws], F0, Last) :- ( P == none -> F = F0 ; F = P ), dr_ir_warning(F, Last, What, L), dr_ir_warnings_(Ws, F0, F).
dr_code_file(F, C, F1, L) :- ( ccl_line_plain(C, F1, L) -> true ; F1 = F, L = C ).
%% THE LINE OF AN UNSEQUENCED WORD (1.6.168; clang's place is the modification's operator): where the statement that begins
%% at the word's line runs over several lines, the word stands at the line of the K-th of the statement's `++', `--' and
%% assignment tokens, the lowering's number of it (ir_us_number/4) -- the tokens' count is the lowering's and the K-th stands
%% beside the object's name, else the statement's line stands. A head's tokens are those in its parentheses, the statement
%% after them another's; a do's condition's are those after its `while', whose line is the word's where the count is another.
%% The tokens are the file's with the macros' bodies in place (dr_xtok_file/3), so a modification that a macro writes is
%% counted, and has its notes (dr_unseq_notes/5)
dr_unseq_line(F, L, N, K, Total, Form, L1, Ns) :- integer(K), K > 0, dr_stmt_cands(F, L, Form, Pairs, W),
    (   member(Part-XPart, Pairs), dr_unseq_ops(Part, none, 0, Os), length(Os, Total), nth1(K, Os, o(I, Near)), memberchk(N, Near)
    ->  nth0(I, XPart, tok(_, _, LT)), dr_line_file(LT, L1), ( integer(LT) -> Ns = [] ; dr_unseq_notes(XPart, I, LT, N, Ns) )
    ;   W = tok(_, _, L1), Ns = [] ), !, integer(L1).
%% ... the runs of tokens that the word's count may be of, each beside the same tokens with their origins: each statement
%% that begins on the line, a head's parentheses and the statement after them; a do's condition alone, with its `while' token
dr_stmt_cands(F, L, Form, Pairs, W) :- integer(L), dr_seq_toks(F, Ys, Xs), once(( append(Pre, Run, Ys), Run = [tok(_, _, L0)|_], L0 == L )), length(Pre, N0), length(XPre, N0), append(XPre, XRun, Xs),
    (   Form == do -> once(( append(_, [tok(kw, do, LD)|Body], Run), LD == L )), dr_unseq_do(Body, W, Cond), Parts = [Cond]
    ;   dr_line_stmts(Run, L, Sts), findall(Part, ( member(St, Sts), dr_unseq_part(St, Part) ), Parts), W = none ),
    findall(Part-XPart, ( member(Part, Parts), Part \== [], dr_seq_xpart(Run, XRun, Part, XPart) ), Pairs).
%% the file's tokens with the macros' bodies in place, each at its file's line, beside the same with their origins; the file's
%% own where it names no macro
dr_seq_toks(F, Ys, Xs) :- nb_current('$dr_seq_toks', k(F0, Y0, X0)), F0 == F, !, Ys = Y0, Xs = X0.
dr_seq_toks(F, Ys, Xs) :- ( catch(dr_xtok_file(F, Xs0, _), _, fail) -> Xs = Xs0, maplist(dr_seq_tok, Xs, Ys) ; dr_tok_file(F, Ys), Xs = Ys ), nb_setval('$dr_seq_toks', k(F, Ys, Xs)).
dr_seq_tok(tok(K, V, LT), tok(K, V, FL)) :- dr_line_file(LT, FL), !.
dr_seq_tok(T, T).
dr_seq_xpart(Run, XRun, Part, XPart) :- append(Pre, Rest, Run), append(Part, _, Rest), !, length(Pre, N), length(Part, M), length(XPre, N), append(XPre, XRest, XRun), length(XPart, M), append(XPart, _, XRest).
%% THE NOTES OF A MODIFICATION THAT A MACRO WRITES (clang's emitMacroExpansions over the word's one range, the other use's
%% place): a body's token says every level, `i = INC(i);' over `#define INC(x) x++'; an argument's says them where the object's
%% other uses stand outside that argument's run of tokens -- `SET(i, i++);', `ID(i++) + ID(i++)', `TWICE(i++)' over `e + e'
%% -- and loses the levels from the outermost argument inward where they stand in it, `ID(i++ + i++)', `WRAP(j = i++ + i;)'
dr_unseq_notes(XPart, I, LT, N, Ns) :-
    dr_unseq_own(XPart, I, N, Own),
    findall(J0, ( nth0(J0, XPart, tok(id, N1, _)), N1 == N, J0 =\= Own ), Js), ( Js = [J|_] -> true ; J = -1 ),   % the first of the other uses, the one that clang's walk meets (1.6.196): `i + ID(i++ + i)' has the note
    dr_line_norm(LT, T), ( J < 0 -> K = 0 ; findall(U, ( nth0(X, XPart, tok(_, _, UT)), ( X >= I, X =< J ; X >= J, X =< I ), dr_line_norm(UT, U) ), Us), dr_unseq_shared(T, Us, 0, K) ),
    dr_line_levels(T, Ls), length(Ls, LK), Kp is LK - K, length(Ks, Kp), append(Ks, _, Ls),
    findall(M, ( member(l(_, Mn, BL), Ks), dr_macro_note(Mn, BL, M0), member(M, M0) ), Ns).
%% ... the arguments' levels that the modification and that use share, from the outermost: all the tokens from the one to the other stand in the
%% argument (1.6.214; clang's checkRangesForMacroArgExpansion). A run of tokens of one origin stood for it, and `ID(BAD(i))' over `#define BAD(x)
%% ((x)++ + (x))' said ID's note too
dr_unseq_shared(a(O, M, BL), Us, K0, K) :- findall(U, member(a(U, M, BL), Us), Vs), length(Us, N), length(Vs, N), Vs = [V|_], dr_unseq_from(V, C), \+ ( member(W, Vs), \+ dr_unseq_from(W, C) ), !, K1 is K0 + 1, dr_unseq_shared(O, Vs, K1, K).
dr_unseq_shared(_, _, K, K).
%% ... tokens that one macro's expansion writes, or that the file does: `ID(INC(i) + i)' has both notes
dr_unseq_from(L, file) :- integer(L), !.
dr_unseq_from(b(_, M, BL), m(M, BL)).
dr_unseq_from(a(_, M, BL), m(M, BL)).
dr_unseq_own(XPart, I, N, Own) :- ( I1 is I - 1, dr_unseq_side(XPart, I1, -1, N, Own0) -> Own = Own0 ; I2 is I + 1, dr_unseq_side(XPart, I2, 1, N, Own0) -> Own = Own0 ; Own = -1 ).
%% ... the operand's name through its parentheses, `(x)++' (1.6.214): the name in them was another use of the object
dr_unseq_side(XPart, I, D, N, Own) :- I >= 0, nth0(I, XPart, tok(K, V, _)), ( K == id, V == N -> Own = I ; K == p, memberchk(V, ['(', ')']), I1 is I + D, dr_unseq_side(XPart, I1, D, N, Own) ).
%% ... the names of the J-th operand
dr_sizeof_names(F, L, J, Total, Form, Ns) :- dr_stmt_cands(F, L, Form, Pairs, _), member(Part-_, Pairs), dr_sizeof_idx(Part, 0, Is), length(Is, Total), nth1(J, Is, I-_), !, I1 is I + 1, length(Pre, I1), append(Pre, Rest, Part), dr_sizeof_operand(Rest, Ops), findall(N, member(tok(id, N, _), Ops), Ns).
dr_line_bool_macro(F, L) :- dr_tok_file(F, Ts), member(tok(id, N, L0), Ts), L0 == L, memberchk(N, [true, false, 'YES', 'NO']), catch(pp_defined(N), _, fail), !.
%% THE PLACE OF AN UNEVALUATED OPERAND'S WORD (1.6.168; clang's place is the operand's): the J-th of the statement's sizeof and
%% alignof words, where their count is the lowering's -- at(Spelling, Line, Origin) --, and `macro' where a token of its
%% operand is a macro's: clang says none of an operand that a macro writes or is given, `SZ(i++)' over `#define SZ(x)
%% sizeof(x)', `sizeof(ID(i++))' and a statement in a macro's argument. THE WORD ALONE A MACRO'S, `SZ(i++)' over `#define SZ
%% sizeof', leaves the operand the file's: clang says the word at the operand's place, and `_Alignof''s own word with the
%% note `expanded from macro' (a broken copy that took the word's file line showed that the rule said none)
dr_sizeof_at(F, L, J, Total, Form, R) :- integer(J), dr_stmt_cands(F, L, Form, Pairs, _), member(Part-XPart, Pairs), dr_sizeof_idx(Part, 0, Is), length(Is, Total), nth1(J, Is, I-Sp), !,
    nth0(I, XPart, tok(_, _, LT)), I1 is I + 1, length(Pre, I1), append(Pre, Rest, XPart), dr_sizeof_operand(Rest, Ops),
    ( dr_line_file(LT, LF), dr_uneval_shown(Ops, []) -> R = at(Sp, LF, LT) ; R = macro(Sp, LT) ).
%% THE MACROS OF A COMPARISON'S WORD (1.6.196; clang's DiagnosticRenderer at the operator's place): an operator that a macro's body writes, `CMP(u, 256)' over
%% `#define CMP(a, b) ((a) == (b))', has clang's note `expanded from macro 'CMP''; one that is given in an argument, `ID((u) == 256)', the argument's
%% levels too where an operand is of more than one token, whose range leaves the argument's place, and none for `ID(u == 256)'. The operator is the
%% line's that stands beside the word's constant
dr_cmp_notes(F, L, K, Ns) :- dr_xtok_file(F, Xs, _), append(Pre, [tok(p, Op, LT)|Post], Xs), memberchk(Op, ['==', '!=', '<', '>', '<=', '>=']), \+ integer(LT), dr_line_file(LT, L), reverse(Pre, Rev),
    ( dr_cmp_const(Post, ')', '(', K) -> true ; dr_cmp_const(Rev, '(', ')', K) ), !, ( dr_cmp_one(Rev), dr_cmp_one(Post), \+ dr_cmp_deeper(Rev, LT), \+ dr_cmp_deeper(Post, LT) -> Mode = ranged ; Mode = fix ), dr_arg_notes(LT, Mode, Ns).
dr_cmp_deeper([tok(_, _, a(LT, _, _))|_], LT).   % an operand that a macro of its own gives in the argument, `ID(ID(u) == 256)'
dr_cmp_const([tok(p, O, _)|Ts], C, O, K) :- !, dr_cmp_const(Ts, C, O, K).
dr_cmp_const([tok(p, '-', _)|Ts], _, _, K) :- !, Ts = [T|_], dr_cmp_value(T, V), atom_concat('-', V, V1), atomic_list_concat([K], V1).
dr_cmp_const([tok(id, M, _), tok(p, '(', _)|Ts], C, O, K) :- catch(pp_macro(M, _, _), _, fail), !, dr_cmp_const(Ts, C, O, K).   % a macro's call in its own argument
dr_cmp_const([T|_], _, _, K) :- dr_cmp_value(T, V), atomic_list_concat([K], K1), atomic_list_concat([V], K1).
dr_cmp_value(tok(K, V, _), V) :- memberchk(K, [int, uint, long, ulong, llong, ullong, chr]), atomic(V).
dr_cmp_one([T, N|_]) :- T = tok(K, _, _), K \== p, ( N = tok(p, P, _) -> memberchk(P, ['(', ')', ',', ';', '=', '?', ':', '&&', '||', '&', '|', '^', '==', '!=', '{', '}', '[', ']', '+=', '-=', '*=', '|=', '&=']) ; N = tok(kw, W, _), memberchk(W, [return, else, do, case]) ).
%% ... BY THE OPERATORS' OWN PLACES (1.6.196; Expr::HasSideEffects, which passes over a node whose place is a macro's): a step or an assignment that the file
%% writes, in no parentheses that a macro writes, is said, `sizeof(ID(i)++)' and `sizeof(ID(i) = 2)'; one that a macro writes or is given,
%% `sizeof(INC(i))', `sizeof(ID(i++))', `sizeof(i PLUS)', is none; every macro in the operand hid the word
dr_uneval_shown([tok(p, P, L)|Ts], St) :- memberchk(P, ['(', '[', '{']), !, dr_uneval_shown(Ts, [L|St]).
dr_uneval_shown([tok(p, P, _)|Ts], [_|St]) :- memberchk(P, [')', ']', '}']), !, dr_uneval_shown(Ts, St).
dr_uneval_shown([tok(p, P, L)|_], St) :- dr_unseq_op(P), integer(L), \+ ( member(X, St), \+ integer(X) ), !.
dr_uneval_shown([tok(id, B, L)|_], St) :- atom(B), ccl_atomic_expr(B, _), integer(L), \+ ( member(X, St), \+ integer(X) ), !.   % ... and an atomic builtin's call
dr_uneval_shown([_|Ts], St) :- dr_uneval_shown(Ts, St).
%% ... the notes of a word that a macro writes on a line of a file, where the line does not write it itself
dr_word_notes(F, L, W, Ns) :- dr_tok_file(F, Ts), \+ memberchk(tok(_, W, L), Ts), dr_xtok_file(F, Xs, _), member(tok(_, W, LT), Xs), \+ integer(LT), dr_line_file(LT, L), !, dr_arg_notes(LT, ranged, Ns).
dr_sizeof_idx([], _, []).
dr_sizeof_idx([T|Ts], I, Is) :- I1 is I + 1, ( T = tok(_, K, _), memberchk(K, [sizeof, '_Alignof', '__alignof__', '__alignof', alignof]) -> Is = [I-K|Is1] ; Is = Is1 ), dr_sizeof_idx(Ts, I1, Is1).
%% ... the operand's tokens: a group to its closing parenthesis, else the tokens to the next `;', `,' or closing bracket
dr_sizeof_operand([T|Ts], Ops) :- T = tok(p, '(', _), !, dr_unseq_paren(Ts, 1, In, R), ( R = [tok(p, '{', _)|_] -> dr_sizeof_unary([T|Ts], 0, Ops) ; Ops = [T|In] ).   % (a compound literal whole, 1.6.214)
dr_sizeof_operand(Ts, Ops) :- dr_sizeof_unary(Ts, 0, Ops).
dr_sizeof_unary([], _, []).
dr_sizeof_unary([T|Ts], D, Ops) :- ( D =:= 0, T = tok(p, P, _), memberchk(P, [';', ',', ')', ']', '}']) -> Ops = [] ; dr_tok_depth(T, D, D1), Ops = [T|Ops1], dr_sizeof_unary(Ts, D1, Ops1) ).
%% ... each `?' of the statement that begins at or after a line has its whole condition in parentheses (1.6.196, ir_cond_parens/1): the group before it is led
%% by no operator, but an assignment's, and no name that it would be a call of
dr_cond_groups(F, L) :- dr_tok_file(F, Ts0), append(_, [T|Ts1], Ts0), T = tok(_, _, L1), integer(L1), L1 >= L, !, dr_stmt_toks([T|Ts1], 0, St), findall(Pre, append(Pre, [tok(p, '?', _)|_], St), Pres), Pres = [_|_], forall(member(Pre, Pres), dr_cond_group(Pre)).
%% ... the first if, while or for of a line has a group for its whole condition
dr_head_group(F, L) :- dr_tok_file(F, Ts0), append(_, [tok(kw, K, L1), tok(p, '(', _)|R], Ts0), integer(L1), L1 =:= L, memberchk(K, [if, while, for]), !, dr_group(R, 0, [], In, _, _), ( K == for -> append(_, [tok(p, ';', _)|In1], In), !, append(C, [tok(p, ';', _)|_], In1), ! ; C = In ),
    C = [tok(p, '(', _)|R1], dr_unseq_paren(R1, 1, _, []).
dr_cond_group(Pre) :- reverse(Pre, [tok(p, ')', _)|R]), dr_head_open(R, 0, R1), ( R1 = [] -> true ; R1 = [tok(p, P, _)|_] -> memberchk(P, ['=', '(', '{', '[', ',', ';', ':', '?', '+=', '-=', '*=', '/=', '|=', '&=', '^=', '%=']) ; R1 = [tok(kw, K, _)|_], memberchk(K, [return, else, do]) ).
dr_unseq_part(St, St).
dr_unseq_part(St, Part) :- append(_, [tok(kw, Kw, _), tok(p, '(', _)|Rest], St), memberchk(Kw, [if, while, for, switch]), dr_unseq_paren(Rest, 1, In, After), ( Part = In ; Part = After ).
dr_unseq_paren([], _, [], []).
dr_unseq_paren([T|Ts], D, In, After) :- dr_tok_depth(T, D, D1), ( D1 =:= 0 -> In = [], After = Ts ; In = [T|In1], dr_unseq_paren(Ts, D1, In1, After) ).
%% a do's body passed -- a block to its brace, another statement to its `;' --, then its `while' and the condition's tokens
dr_unseq_do([tok(p, '{', _)|Ts], W, Cond) :- !, dr_skip_braces(Ts, 1, [W, tok(p, '(', _)|Rest]), W = tok(kw, while, _), dr_unseq_paren(Rest, 1, Cond, _).
dr_unseq_do(Ts, W, Cond) :- dr_stmt_toks(Ts, 0, St), append(St, [tok(p, ';', _), W, tok(p, '(', _)|Rest], Ts), !, W = tok(kw, while, _), dr_unseq_paren(Rest, 1, Cond, _).
%% the modifying tokens of a run, each with its place in the run and the names beside it; a parenthesis beside it stands for
%% any name
dr_unseq_ops([], _, _, []).
dr_unseq_ops([T|Ts], Prev, I, Os) :- I1 is I + 1,
    (   T = tok(p, P, _), dr_unseq_op(P)
    ->  ( Ts = [Next|_] -> true ; Next = none ), findall(X, ( member(Y, [Prev, Next]), dr_unseq_near(Y, X) ), Near), Os = [o(I, Near)|Os1]
    ;   Os = Os1 ), dr_unseq_ops(Ts, T, I1, Os1).
dr_unseq_near(tok(id, X, _), X).
dr_unseq_near(tok(p, P, _), _) :- memberchk(P, ['(', ')']).
dr_unseq_op(P) :- memberchk(P, ['++', '--', '=', '+=', '-=', '*=', '/=', '%=', '<<=', '>>=', '&=', '|=', '^=']).
%% A MEMORY FUNCTION'S SIZE THROUGH A MACRO (1.6.170; clang's CheckMemaccessArguments): THE WORD OF THE sizeof's OWN POINTER TYPE
%% names the function that is called, `argument to 'sizeof' in '__builtin___memset_chk' call ...' where Apple's <secure/_string.h>
%% writes memset so, with clang's notes `expanded from macro' of each level, the program's macro's and the header's; THE WORD OF
%% THE POINTER ITSELF is named by the macro that is given the sizeof (clang's getImmediateMacroName of a macro argument), `'memset'
%% call operates on ...', `'ZERO' call ...' for `#define ZERO(p, n) memset(p, 0, n)', at the sizeof's own line with no note; a
%% sizeof that a macro's body writes keeps the called function's name, with the notes. 1.6.167 named both words by the macro
%% at the call's line: on a Mac, where every such call is a macro's, the first form had the macro's name and no note. The
%% sizeof's place is its line term among the statement's tokens with the bodies in place (dr_xtoks/3)
dr_memaccess_xplace(F, L, N, K, LT) :- integer(L), dr_tok_file(F, Ts), once(( append(_, Run, Ts), Run = [tok(_, _, L0)|_], L0 == L )), dr_stmt_window(Run, L, Win), nb_setval('$dr_xfile', F), dr_xtoks(Win, [], Xs),
    dr_memaccess_rest(N, Xs, Rest), dr_memaccess_sizeof(Rest, 1, LT0), !, ( K == type -> LT = LT0 ; dr_memaccess_operand(Rest, 1, LT1) -> LT = LT1 ; LT = LT0 ).
%% ... the place of the pointer itself, the sizeof's operand (1.6.196; clang's SizeOfArg->getExprLoc()), a member's by its name:
%% `CLR(q)' over `#define CLR(p) memset(p, 0, sizeof(p))' is `'CLR' call operates on ...' at the argument with no note, as a
%% sizeof in the argument is; the word named memset, with the macro's note
dr_memaccess_operand([tok(kw, sizeof, _)|Ts], _, LT) :- !, dr_sizeof_operand(Ts, Os0), dr_memaccess_paren(Os0, Os), ( append(_, [tok(p, A, _), tok(id, _, LT0)|Os2], Os), memberchk(A, ['.', '->']), \+ ( member(tok(p, A2, _), Os2), memberchk(A2, ['.', '->']) ) -> LT = LT0 ; Os = [tok(_, _, LT)|_] ).
dr_memaccess_operand([tok(p, '(', _)|Ts], D, LT) :- !, D1 is D + 1, dr_memaccess_operand(Ts, D1, LT).
dr_memaccess_operand([tok(p, ')', _)|Ts], D, LT) :- !, D > 1, D1 is D - 1, dr_memaccess_operand(Ts, D1, LT).
dr_memaccess_operand([_|Ts], D, LT) :- dr_memaccess_operand(Ts, D, LT).
dr_memaccess_paren([tok(p, '(', _)|Ts], Os) :- !, dr_memaccess_paren(Ts, Os).
dr_memaccess_paren(Os, Os).
dr_memaccess_macro(memaccess_type(N, A, B, C), LT, memaccess_type(N, A, B, C), L, Ns) :- !, dr_line_file(LT, L), dr_arg_notes(LT, fix, Ns).
dr_memaccess_macro(memaccess_expr(_, A, B, C), LT, memaccess_expr(M, A, B, C), L, []) :- LT = a(_, _, _), !, dr_memaccess_arg(LT, M, L), integer(L).
dr_memaccess_macro(memaccess_expr(N, A, B, C), LT, memaccess_expr(N, A, B, C), L, Ns) :- dr_line_file(LT, L), dr_arg_notes(LT, fix, Ns).
%% the macro that was given the token where the file wrote it, and that line
dr_memaccess_arg(a(O, M0, _), M, L) :- ( O = a(_, _, _) -> dr_memaccess_arg(O, M, L) ; O = b(_, M1, _) -> M = M1, dr_line_file(O, L) ; M = M0, L = O ).   % a sizeof that the body of a macro in the argument writes is that macro's, `memset(r, 0, SIZE(r))'
%% the line of the first sizeof among the arguments of the first call of N from a line
dr_memaccess_line(F, L, N, L1) :- integer(L), dr_tok_file(F, Ts), once(( append(_, Run, Ts), Run = [tok(_, _, L0)|_], L0 == L )), dr_memaccess_rest(N, Run, Rest), dr_memaccess_sizeof(Rest, 1, L1), !.
%% the J-th call of the name from the line on (1.6.196), else the first that holds a sizeof
dr_memaccess_rest(N, Ts, Rest) :- nb_current('$dr_memk', J), integer(J), J > 0, dr_memaccess_nth(Ts, N, J, Rest).
dr_memaccess_rest(N, Ts, Rest) :- append(_, [tok(id, N, _), tok(p, '(', _)|Rest], Ts).
dr_memaccess_nth([tok(id, N, _), tok(p, '(', _)|Ts], N, J, Rest) :- !, ( J =:= 1 -> Rest = Ts ; J1 is J - 1, dr_memaccess_nth(Ts, N, J1, Rest) ).
dr_memaccess_nth([_|Ts], N, J, Rest) :- dr_memaccess_nth(Ts, N, J, Rest).
dr_memaccess_sizeof([tok(kw, sizeof, L)|_], _, L) :- !.
dr_memaccess_sizeof([tok(p, '(', _)|Ts], D, L) :- !, D1 is D + 1, dr_memaccess_sizeof(Ts, D1, L).
dr_memaccess_sizeof([tok(p, ')', _)|Ts], D, L) :- !, D > 1, D1 is D - 1, dr_memaccess_sizeof(Ts, D1, L).
dr_memaccess_sizeof([_|Ts], D, L) :- dr_memaccess_sizeof(Ts, D, L).
%% the macro of the file whose body writes the first call of N from a line (dr_macro_calls/5)
dr_call_macro(F, L, N, M) :- integer(L), dr_tok_file(F, Ts), once(( append(_, Run, Ts), Run = [tok(_, _, L0)|_], L0 == L )), dr_stmt_window(Run, L, Win), dr_xtoks(Win, [], WXs), dr_macro_calls(WXs, N, 1, [mc(LC, _)|_]), dr_line_outer(LC, M).
dr_line_outer(b(U, M0, _), M) :- ( integer(U) -> M = M0 ; dr_line_outer(U, M) ).
%% a value's token that the file's line does not hold, where a macro's name stands on the line: the macro's body wrote it (above)
dr_macro_body_word(F, L, Tok) :- Tok \== none, integer(L), dr_tok_file(F, Ts), findall(T, ( member(T, Ts), arg(3, T, L0), L0 == L ), LTs), LTs \== [],
    dr_line_own(LTs, LTs1), \+ ( member(T, LTs1), dr_tok_is(Tok, T) ), member(tok(id, N, _), LTs), catch(pp_defined(N), _, fail), !.
dr_line_own([], []).   % a line's tokens but a function-like macro's argument separators, which are no comma of the program's
dr_line_own([tok(id, M, L), tok(p, '(', L2)|Ts], [tok(id, M, L), tok(p, '(', L2)|Us]) :- catch(pp_macro(M, Ps, _), _, fail), is_list(Ps), !, dr_args_own(Ts, 0, Ts1, Rest), append(Ts1, Rest1, Us), dr_line_own(Rest, Rest1).
dr_line_own([T|Ts], [T|Us]) :- dr_line_own(Ts, Us).
dr_args_own([], _, [], []).
dr_args_own([tok(p, ')', L)|Ts], 0, [tok(p, ')', L)], Ts) :- !.
dr_args_own([tok(p, ',', _)|Ts], 0, Us, Rest) :- !, dr_args_own(Ts, 0, Us, Rest).
dr_args_own([T|Ts], D, [T|Us], Rest) :- ( T = tok(p, P, _), memberchk(P, ['(', '[', '{']) -> D1 is D + 1 ; T = tok(p, P, _), memberchk(P, [')', ']', '}']) -> D1 is D - 1 ; D1 = D ), dr_args_own(Ts, D1, Us, Rest).
%% A STRING PLUS AN INTEGER THAT A MACRO WRITES (1.6.115; clang's DiagnosticRenderer, the `+''s place in a macro): its `+' in a
%% function-like macro's argument, `ID("abcd" + 1)' over `#define ID(x) x', has the note at the #define's line where the body uses
%% the parameter; its `+' in a macro's body, `S("abcd")' over `#define S(x) x + 1' and `U' over `#define U "abcd" + 1', where the
%% file's line holds none, at the #define's line that holds the `+', a continued one's too. It was said with no note
dr_str_plus_note(F, L, N) :- dr_macro_arg_at(F, L, p('+'), N), !.
dr_str_plus_note(F, L, n(F, DL, M)) :- integer(L), dr_tok_file(F, Ts), findall(T, ( member(T, Ts), arg(3, T, L0), L0 == L ), LTs), LTs \== [],
    \+ memberchk(tok(p, '+', _), LTs), member(tok(id, M, _), LTs), catch(pp_macro(M, _, Body), _, fail), memberchk(tok(p, '+', _), Body), dr_define_plus_line(F, M, DL), !.
dr_str_plus_note(F, L, Ns) :- integer(L), dr_tok_file(F, Ts), findall(T, ( member(T, Ts), arg(3, T, L0), L0 == L ), LTs), LTs \== [],   % ... a macro's that another's body calls, each in the chain (1.6.117)
    \+ memberchk(tok(p, '+', _), LTs), member(tok(id, M, _), LTs), dr_plus_chain(M, [], Ch), Ch = [_, _|_], dr_plus_chain_notes(F, Ch, Ns), !.
dr_str_plus_note(F, L, Ns) :- integer(L), catch(dr_xwindow(F, L, Xs, _), _, fail), member(tok(p, '+', LT), Xs), \+ integer(LT), dr_line_file(LT, L0), L0 == L, dr_line_notes(LT, Ns), Ns \== [], !.   % ... and one in the argument of a macro of another file, a library header's (1.6.170)
dr_plus_chain(M, _, [M]) :- catch(pp_macro(M, _, Body), _, fail), memberchk(tok(p, '+', _), Body), !.
dr_plus_chain(M, Seen, [M|Ch]) :- \+ memberchk(M, Seen), catch(pp_macro(M, _, Body), _, fail), member(tok(id, M2, _), Body), M2 \== M,
    catch(pp_macro(M2, _, _), _, fail), dr_plus_chain(M2, [M|Seen], Ch), !.
dr_plus_chain_notes(F, Ch, Ns) :- append(Outer, [Last], Ch), Ch = [_|Next], dr_plus_outer_notes(F, Outer, Next, N1), dr_define_plus_line(F, Last, DL), append(N1, [n(F, DL, Last)], Ns).
dr_plus_outer_notes(_, [], _, []).
dr_plus_outer_notes(F, [M|Ms], [M2|Ns2], [n(F, DL, M)|Ns]) :- dr_define_use_line(F, M, M2, DL), dr_plus_outer_notes(F, Ms, Ns2, Ns).
%% the line of a #define of M where its body names M2, a continued one's too
dr_define_use_line(F, M, M2, DL) :- read_file_to_codes(F, Cs), dr_raw_tokens(F, Ts), atom_codes(M, MC), atom_codes(M2, MC2), member(tok(pp, Text, D0), Ts), integer(D0), atom_codes(Text, TC),
    dr_define_name(TC, MC, _), !, dr_from_line(Cs, D0, Cs0), dr_define_name(Cs0, MC, After), once(( append(Pre, Rest, After), append(MC2, R2, Rest),
    ( Pre == [] -> true ; last(Pre, PC), \+ dr_idc(PC) ), ( R2 = [RC|_] -> \+ dr_idc(RC) ; true ) )), include(==(10), Pre, NLs), length(NLs, NL), DL is D0 + NL.
dr_define_plus_line(F, M, DL) :- read_file_to_codes(F, Cs), dr_raw_tokens(F, Ts), atom_codes(M, MC), member(tok(pp, Text, D0), Ts), integer(D0), atom_codes(Text, TC),
    dr_define_name(TC, MC, _), !, dr_from_line(Cs, D0, Cs0), dr_define_name(Cs0, MC, After), dr_plus_nl(After, 0, 0, NL), DL is D0 + NL.
dr_define_name(TC, MC, After) :- once(( append(A, R0, TC), append(_, "define", A) )), dr_skip_blank(R0, R1), append(MC, R2, R1),
    ( R2 = [0'(|R3] -> once(append(_, [0')|After], R3)) ; R2 = [C|_], \+ dr_idc(C), After = R2 ).
dr_plus_nl([0'+, C|_], Prev, N, N) :- \+ memberchk(C, [0'+, 0'=]), Prev =\= 0'+, !.
dr_plus_nl([C|Cs], _, N0, N) :- ( C =:= 10 -> N1 is N0 + 1 ; N1 = N0 ), dr_plus_nl(Cs, C, N1, N).
%% THE LINES OF AN INITIALIZER'S ITEMS (1.6.115, ir_io_check/4): the declarator's name at or after the declaration's line, its
%% bounds, `=' and `{', then each item in the lowering's order -- its first token's line and its value's, a braced value's own
%% items after it, a GNU range's `[A ... B]' as many times as it names places, as the reader expands it (ccl_range_item/3). A
%% count that is not the lowering's -- a macro among the items -- says each word at the declaration's line
dr_io_lines(F, L, N, Total, Rs) :- integer(L), dr_tok_file(F, Ts), append(_, [tok(id, N, LN)|After], Ts), integer(LN), LN >= L, !,
    dr_io_bounds(After, [tok(p, '=', _), tok(p, '{', _)|Rest]), dr_io_items(Rest, Rs, _), length(Rs, Total).
dr_io_bounds([tok(p, '[', _)|Ts], R) :- !, dr_io_close(Ts, 0, ']', Ts1), dr_io_bounds(Ts1, R).
dr_io_bounds(Ts, Ts).
dr_io_close([tok(p, C, _)|Ts], 0, C, Ts) :- !.
dr_io_close([T|Ts], D, C, R) :- dr_tok_depth(T, D, D1), dr_io_close(Ts, D1, C, R).
dr_io_items([tok(p, '}', _)|Ts], [], Ts) :- !.
dr_io_items(Ts0, Rs, After) :- dr_io_item(Ts0, Rs1, Ts1), ( Ts1 = [tok(p, ',', _)|Ts2] -> true ; Ts1 = [tok(p, '}', _)|_], Ts2 = Ts1 ), dr_io_items(Ts2, Rs2, After), append(Rs1, Rs2, Rs).
dr_io_item([tok(id, M, P)|Ts0], Rs, Ts) :- dr_io_pos(P, L, Ch0), \+ memberchk(M, Ch0), catch(pp_macro(M, obj, Body), _, fail), Body \== [], !,   % an object-like macro's body in its place, its tokens at the use's line (1.6.115), a macro's in a macro's too (1.6.117)
    append(Ch0, [M], Ch), dr_io_pos(Pos, L, Ch), findall(tok(K, V, Pos), member(tok(K, V, _), Body), Bs), append(Bs, Ts0, Ts1), dr_io_item(Ts1, Rs, Ts).
dr_io_item([T0|Ts0], Rs, Ts) :- arg(3, T0, LI), dr_io_desigs([T0|Ts0], 1, R, Ts1), ( Ts1 == [T0|Ts0] -> Ts2 = Ts1 ; Ts1 = [tok(p, '=', _)|Ts2] ),
    Ts2 = [TV|Ts3], arg(3, TV, LV0), ( TV = tok(p, '{', _) -> dr_io_items(Ts3, Sub, Ts) ; dr_io_skip(Ts2, 0, Ts), Sub = [] ), Ts \== Ts2,
    ( TV = tok(id, M, PM), dr_io_pos(PM, LM, Ch0), \+ memberchk(M, Ch0), Ts3 = [tok(p, Q, _)|_], memberchk(Q, [',', '}']), catch(pp_macro(M, obj, _), _, fail) -> append(Ch0, [M], Ch), dr_io_pos(LV, LM, Ch) ; LV = LV0 ),   % a value that a macro writes whole
    findall(X, ( between(1, R, _), member(X, [r(LI, LV)|Sub]) ), Rs).
dr_io_desigs([tok(p, '.', _), tok(id, _, _)|Ts], R0, R, Rest) :- !, dr_io_desigs(Ts, R0, R, Rest).
dr_io_desigs([tok(p, '[', _)|Ts], R0, R, Rest) :- !, dr_io_close(Ts, 0, ']', Ts1), append(In, [tok(p, ']', _)|Ts1], Ts),
    ( In = [tok(int, A, _), tok(p, '...', _), tok(int, B, _)] -> R1 is R0 * (B - A + 1) ; \+ memberchk(tok(p, '...', _), In), R1 = R0 ), dr_io_desigs(Ts1, R1, R, Rest).
dr_io_desigs(Ts, R, R, Ts).
dr_io_skip([tok(p, P, L)|Ts], 0, [tok(p, P, L)|Ts]) :- memberchk(P, [',', '}']), !.
dr_io_skip([T|Ts], D, R) :- dr_tok_depth(T, D, D1), dr_io_skip(Ts, D1, R).
dr_io_line(v(K), Rs, _, L, M) :- nth1(K, Rs, r(_, LV)), dr_io_at(LV, L, M), !.
dr_io_line(i(K), Rs, _, L, M) :- nth1(K, Rs, r(LI, _)), dr_io_at(LI, L, M), !.
dr_io_line(_, _, L, L, none).
dr_io_at(L, L, none) :- integer(L), !.
dr_io_at(m(L, M), L, M) :- integer(L).
%% a token's place: its line, or the line where the file uses a macro and the chain of the macros that wrote it, outer first, one
%% macro an atom (1.6.117)
dr_io_pos(L, L, []) :- integer(L), !.
dr_io_pos(m(L, M), L, [M]) :- atom(M), !.
dr_io_pos(m(L, Ms), L, Ms) :- is_list(Ms), Ms = [_, _|_].
dr_io_mnote(F, M, n(DF, DL, M)) :- atom(M), M \== none, dr_obj_define_at(F, M, DF, DL), !.
dr_io_mnote(F, Ms, Ns) :- is_list(Ms), findall(N, ( member(M, Ms), dr_io_mnote(F, M, N), N \== none ), Ns), Ns \== [], !.
dr_io_mnote(_, _, none).
dr_obj_define_line(F, M, DL) :- dr_raw_tokens(F, Ts), atom_codes(M, MC), member(tok(pp, Text, DL), Ts), integer(DL), atom_codes(Text, TC),   % an object-like macro's #define
    once(( append(A, R0, TC), append(_, "define", A) )), dr_skip_blank(R0, R1), append(MC, R2, R1), ( R2 = [C|_] -> \+ C =:= 0'(, \+ dr_idc(C) ; true ), !.
dr_tok_is(p(Op), tok(p, Op, _)).
dr_tok_is(u(Op), tok(p, Op, _)).
dr_tok_is(comma, tok(p, ',', _)).
dr_tok_is(id(N), tok(K, N, _)) :- memberchk(K, [id, kw]).
dr_tok_is(lit, tok(K, _, _)) :- \+ memberchk(K, [p, id, kw, pp, pragma, other, cocolog]).
dr_tok_is(lit(V), tok(K, V1, _)) :- \+ memberchk(K, [p, id, kw, pp, pragma, other, cocolog]), number(V1), V =:= V1.   % a number by its value (1.6.119)
%% CLANG'S NOTE OF A MACRO'S ARGUMENT (1.6.115; its DiagnosticRenderer drops a macro's notes where every range of the warning lies in
%% one argument, checkRangesForMacroArgExpansion): a value thrown away whose expression gives one range -- a name, a literal, a unary
%% operator, a comparison -- that a function-like macro's argument writes, `int y = P2(x, 2);' over `#define P2(a, b) (a, b)', is
%% followed by `note: expanded from macro 'P2'' at the line where the body uses the parameter, after the warning and after each of
%% its notes; a binary operator's operands and an index give two ranges, `P2(x + 1, 2)', and none is said. The macro defined in the
%% file itself, on that line
dr_macro_arg_note(F, L, Tok, N) :- dr_one_range(Tok), dr_macro_arg_at(F, L, Tok, N).
dr_macro_arg_at(F, L, Tok, N) :- dr_tok_file(F, Ts), append(_, [tok(id, M, L), tok(p, '(', _)|Rest], Ts), catch(pp_macro(M, Ps, Body), _, fail), is_list(Ps),
    dr_group(Rest, 0, [], In, _, _), dr_macro_args(In, 0, [], Args), nth0(I, Args, Arg), member(T, Arg), dr_tok_is(Tok, T), !,
    (   dr_macro_param(I, Ps, P), memberchk(tok(_, P, _), Body), dr_define_line(F, M, P, DL) -> N = n(F, DL, M)
    ;   dr_macro_arg_x(F, L, Tok, N) ).   % a macro of another file, a library header's (1.6.171)
%% ... THE ARGUMENT OF A MACRO OF ANOTHER FILE (1.6.171): the file's tokens with the bodies in place say where the argument stands,
%% and the note is at the header's line -- `memcpy(d, s, (n, 4))' over Apple's `#define memcpy(dest, ...)' says `note: expanded
%% from macro 'memcpy'' in <string.h>. The note was found in the file's own #define lines alone
dr_macro_arg_x(F, L, Tok, Ns) :- integer(L), catch(dr_xwindow(F, L, Xs, _), _, fail),
    findall(LT, ( member(T, Xs), T = tok(_, _, LT), LT = a(_, _, _), dr_line_file(LT, L0), L0 == L, dr_tok_is(Tok, T) ), LTs), LTs = [_|_],
    ( nb_current('$dr_argx', k(F1, L1, Tok1, K0)), F1 == F, L1 == L, Tok1 == Tok -> K is K0 + 1 ; K = 1 ), nb_setval('$dr_argx', k(F, L, Tok, K)),   % the K-th word of the line's token is the K-th place of it: a macro that uses its parameter twice, `strcpy((n, d), s)'
    ( nth1(K, LTs, LTk) -> true ; last(LTs, LTk) ), dr_line_notes(LTk, Ns), Ns \== [].
dr_macro_param(I, Ps, P) :- nth0(I, Ps, P0), P0 \= va(_), !, P = P0.   % the I-th argument's parameter, or the variadic one past the named (1.6.119)
dr_macro_param(I, Ps, P) :- last(Ps, va(P)), length(Ps, NP), I >= NP - 1.
dr_one_range(id(_)) :- !.
dr_one_range(lit) :- !.
dr_one_range(lit(_)) :- !.
dr_one_range(u(_)) :- !.
dr_one_range(p(Op)) :- memberchk(Op, ['==', '!=', '<', '>', '<=', '>=']).
dr_macro_args([], _, Cur, [A]) :- !, reverse(Cur, A).
dr_macro_args([tok(p, ',', _)|Ts], 0, Cur, [A|As]) :- !, reverse(Cur, A), dr_macro_args(Ts, 0, [], As).
dr_macro_args([T|Ts], D, Cur, As) :- ( T = tok(p, P, _), memberchk(P, ['(', '[', '{']) -> D1 is D + 1 ; T = tok(p, P, _), memberchk(P, [')', ']', '}']) -> D1 is D - 1 ; D1 = D ), dr_macro_args(Ts, D1, [T|Cur], As).
dr_define_line(F, M, P, DL) :- read_file_to_codes(F, Cs), dr_raw_tokens(F, Ts), member(tok(pp, Text, D0), Ts), integer(D0), atom_codes(Text, TC),   % the #define's own token,
    dr_define_head(TC, M, _), !, dr_from_line(Cs, D0, Cs0), dr_define_head(Cs0, M, After), atom_codes(P, PC), dr_word_line(After, PC, 0'), 0, NL), DL is D0 + NL.   % over the file's own codes, whose continued lines keep their newlines
dr_from_line(Cs, 1, Cs) :- !.
dr_from_line(Cs, N, R) :- once(append(_, [10|T], Cs)), N1 is N - 1, dr_from_line(T, N1, R).   % its line and the newlines before the body's first use of the parameter
dr_define_head(TC, M, After) :- once(( append(A, Rest0, TC), append(_, "define", A) )), dr_skip_blank(Rest0, Rest1), atom_codes(M, MC), append(MC, [0'(|R2], Rest1), once(append(_, [0')|After], R2)).
dr_skip_blank([C|Cs], R) :- ( C =:= 0' ; C =:= 9 ), !, dr_skip_blank(Cs, R).
dr_skip_blank(Cs, Cs).
dr_word_line(Cs, PC, Prev, N, N) :- \+ dr_idc(Prev), append(PC, Rest, Cs), ( Rest = [C|_] -> \+ dr_idc(C) ; true ), !.
dr_word_line([C|Cs], PC, _, N0, N) :- ( C =:= 10 -> N1 is N0 + 1 ; N1 = N0 ), dr_word_line(Cs, PC, C, N1, N).
dr_idc(C) :- ( C >= 0'a, C =< 0'z ; C >= 0'A, C =< 0'Z ; C >= 0'0, C =< 0'9 ; C =:= 0'_ ), !.
%% C++'S DESIGNATORS OUT OF ORDER, THEIR LINES (1.6.122; clang says the word at the later designator's value and the note at the
%% earlier one's): the K-th `.Prev = V1, .Cur = V2' of the statement that begins at the word's line, in the file's tokens
dr_reorder_lines(F, L, Prev, Cur, L1, LN) :- integer(L), dr_tok_file(F, Ts), once(( append(_, Run, Ts), Run = [tok(_, _, L0)|_], L0 == L )), dr_stmt_toks(Run, 0, St),
    findall(LN0-L10, ( append(_, [tok(p, '.', _), tok(id, Prev, _), tok(p, '=', _)|VR], St), VR = [tok(_, _, LN0)|_],
                       dr_skip_value(VR, 0, [tok(p, '.', _), tok(id, Cur, _), tok(p, '=', _), tok(_, _, L10)|_]) ), Ps), Ps \== [],
    dr_vl_next(F, L, ro(Prev, Cur), K), ( nth1(K, Ps, LN-L1) -> true ; last(Ps, LN-L1) ), integer(L1), integer(LN).
dr_skip_value([tok(p, ',', _)|R], 0, R) :- !.
dr_skip_value([T|Ts], D, R) :- dr_tok_depth(T, D, D1), D1 >= 0, dr_skip_value(Ts, D1, R).
%% the I-th name Fd in the initializer of M of the constructor at the line L (cpp_unset_say/6)
dr_unset_line(F, L, M, Fd, I, L1) :- integer(L), atom(M), M \== none, dr_tok_file(F, Ts), once(( append(_, Run, Ts), Run = [tok(_, _, L0)|_], L0 == L )),
    once(( append(_, [tok(id, M, _), tok(p, O, _)|R], Run), memberchk(O, ['(', '{']) )), dr_unset_nth(R, Fd, I, 0, L1).
dr_unset_nth([T|R], Fd, I, D, L1) :- ( T = tok(id, Fd, L2) -> ( I =:= 1 -> L1 = L2 ; I1 is I - 1, dr_unset_nth(R, Fd, I1, D, L1) ) ; dr_tok_depth(T, D, D1), D1 >= 0, dr_unset_nth(R, Fd, I, D1, L1) ).
%% THE FIRST EXCESS ITEM'S LINE (1.6.157; clang's caret of `excess elements in array initializer'): the declaration that begins at the
%% words' line, each braced list among its tokens split into its items, and the list whose item R from its end has the excess item's
%% shape -- a braced list or a scalar -- and first literal (ir_excess_of/3): that item's first line. An item of no literal is found
%% where one list alone fits; a list that brace elision fills is no list of the tokens, and its words stay at the declaration's line
%% ... LISTS ALIKE (1.6.196): `{ k, k,\n k }' twice in a table's rows are told by their order, the K-th word of one shape, first item and count at the K-th of
%% the lists that fit, or of the longest of them, where the words at the declaration are as many; an error, which ends the build, is the first of the
%% longest's. Both were said at the declaration's line
dr_excess_line(F, L, d(Shape, X), R, Later, L1) :- integer(L), integer(R), dr_tok_file(F, Ts), once(( append(_, Run, Ts), Run = [tok(_, _, L0)|_], L0 == L )), dr_line_stmts(Run, L, Sts),
    member(St, Sts), dr_ex_lists(St, Lists), dr_ex_cands(Lists, R, Shape, X, Cs0),
    ( Cs0 == [], Shape == list, X \== none -> dr_ex_cands(Lists, R, scalar, X, Cs) ; Cs = Cs0 ),   % a list that elision made of the scalars that follow: its first
    Cs = [c(L10, _)|Cs1], !, findall(N, member(c(_, N), Cs), Ns), msort(Ns, Ns1), last(Ns1, NM), findall(LM, member(c(LM, NM), Cs), Ms),   % the longest of them, `{ 1, k }' beside `{ 1, k,\n k }'
    (   Later == error -> ( Cs1 == [] -> LX = L10 ; Ms = [LX|_] )
    ;   ( nb_current('$dr_ex_seen', S0) -> true ; S0 = [] ), Key = k(F, L, Shape, X, R), ( append(Pre, [Key-Sn|Post], S0) -> append(Pre, Post, S1) ; Sn = 0, S1 = S0 ), K is Sn + 1, nb_setval('$dr_ex_seen', [Key-K|S1]), T is K + Later,
        ( length(Cs, T) -> nth1(K, Cs, c(LX, _)) ; length(Ms, T) -> nth1(K, Ms, LX) ; ( Cs1 == [] ; X \== none, \+ X = name(_) ) -> LX = L10 ; fail ) ),
    integer(LX), LX >= L, L1 = LX.
dr_ex_cands(Lists, R, Shape, X, Cs) :- findall(c(LI, N), ( member(Items, Lists), length(Items, N), N >= R, I is N - R + 1, nth1(I, Items, It), dr_ex_fits(It, Shape, X), It = [tok(_, _, LI)|_] ), Cs).
dr_ex_lists(St, Lists) :- findall(Items, ( append(_, [tok(p, '{', _)|After], St), dr_ex_items(After, 0, [], [], Items) ), Lists).
dr_ex_items([tok(p, '}', _)|_], 0, Cur, Acc, Items) :- !, dr_ex_push(Cur, Acc, Acc1), reverse(Acc1, Items).
dr_ex_items([tok(p, ',', _)|Ts], 0, Cur, Acc, Items) :- !, dr_ex_push(Cur, Acc, Acc1), dr_ex_items(Ts, 0, [], Acc1, Items).
dr_ex_items([T|Ts], D, Cur, Acc, Items) :- dr_tok_depth(T, D, D1), D1 >= 0, dr_ex_items(Ts, D1, [T|Cur], Acc, Items).
dr_ex_push([], Acc, Acc) :- !.
dr_ex_push(Cur, Acc, [It|Acc]) :- reverse(Cur, It).
dr_ex_fits(It0, Shape, X) :- ( It0 = [tok(p, P, _)|_], memberchk(P, ['.', '[']), append(_, [tok(p, '=', _)|It], It0) -> true ; It = It0 ),   % past a designator
    ( Shape == list -> It = [tok(p, '{', _)|_] ; \+ It = [tok(p, '{', _)|_] ),
    ( X == none -> true ; dr_ex_first(It, T), dr_ex_lit(T, X) ).
dr_ex_first([tok(p, P, _)|Ts], T) :- memberchk(P, ['{', '(', '-', '+']), !, dr_ex_first(Ts, T).
dr_ex_first([T|_], T).
dr_ex_lit(T, num(V)) :- dr_value_tok(T, V).
dr_ex_lit(tok(str, Cs, _), str(S)) :- Cs == S.
dr_ex_lit(tok(id, N, _), name(N)).
%% A CONVERSION'S WORD AT ITS VALUE'S LINE (1.6.122; clang's caret of -Wconstant-conversion, -Wliteral-conversion and an
%% initializer's bit-field word is the value's own): where the statement that begins at the word's line runs over several lines,
%% the word is said at the line of the value's token -- the K-th literal of the value in the statement for the K-th word of that
%% value there, a negative one's by its digits, or an object-like macro of that value --, `signed char x =\n 500;', `x =\n 700;',
%% `struct P p = {\n 1.5, 2 };' and C++'s `f(300,\n 2,\n 400);'. They were said at the statement's first line. C's arguments keep
%% their own finder (dr_arg_line_v/6)
dr_value_line(F, L, V, L1) :- integer(L), dr_tok_file(F, Ts), once(( append(_, Run, Ts), Run = [tok(_, _, L0)|_], L0 == L )), dr_line_stmts(Run, L, Sts), dr_value_pick(Sts, V, All),
    dr_value_occs(All, 0, V, Os), Os \== [], length(Os, N),   % each token of the value in the statement, with its depth
    dr_vl_next(F, L, V, K), K =< N, ( Os = [o(_, D0)|_], D0 > 0 -> J is N + 1 - K ; J = K ), nth1(J, Os, o(L1, _)), integer(L1), L1 > L.   % a group's words from the right, as the lowering says an argument list's and a braced list's; a declaration's in their order
dr_value_occs([], _, _, []).
dr_value_occs([T|Ts], D, V, Os) :- dr_tok_depth(T, D, D1), ( dr_value_tok(T, V), arg(3, T, LT), integer(LT) -> Os = [o(LT, D)|Os1] ; Os = Os1 ), dr_value_occs(Ts, D1, V, Os1).
%% ... THE STATEMENT THAT BEGINS AT THE LINE: its tokens to the `;' at its own depth, to a block's brace or to the end of the block
%% that holds it; an initializer's brace is the statement's own (after `=', `,', an opening bracket, `return' or a declarator's
%% name, C++'s `P p{'). A statement that ends on its first line holds no later line, and the next statement's values are none of it
dr_value_stmt([], _, _, _, [], []).
dr_value_stmt([T|Ts], D, P1, P2, St, Rest) :- D =:= 0, T = tok(p, '(', _), dr_lit_before(P1, P2), dr_unseq_paren(Ts, 1, _, R), R = [tok(p, '{', _)|_], !,
    append(Grp, R, Ts), append([T|Grp], St1, St), dr_value_stmt(R, D, tok(p, '=', 0), none, St1, Rest).
dr_value_stmt([T|Ts], D, P1, P2, St, Rest) :-
    (   D =:= 0, T = tok(p, X, _), ( X == ';' ; X == '}' ; X == '{', \+ dr_init_brace(P1, P2) ) -> St = [], Rest = Ts
    ;   St = [T|St1], dr_tok_depth(T, D, D1), dr_value_stmt(Ts, D1, T, P1, St1, Rest) ).
%% ... the statements that begin on the line, in their order -- `if (a) { signed char b =' over `700; }' holds two --, and the
%% words' one: the first of them that holds a token of the value
dr_line_stmts(Run, _, [St]) :- Run = [tok(id, M, _), tok(p, '(', _)|Ts], catch(dr_macro_body(M, Ps, _), _, fail), is_list(Ps), dr_unseq_paren(Ts, 1, _, Rest), append(St, Rest, Run), last(St, tok(_, _, LE)), ( Rest = [tok(_, _, L2)|_] -> L2 \== LE ; true ), !.   % a macro's call that is the whole declaration, `W(char c = 300;)' (1.6.196): the next line's was the same statement's
dr_line_stmts(Run, L, [St|Sts]) :- dr_value_head(Run, Run1), dr_value_stmt(Run1, 0, none, none, St, Rest), ( Rest = [tok(_, _, L2)|_], L2 == L -> dr_line_stmts(Rest, L, Sts) ; Sts = [] ).
%% ... A COMPOUND LITERAL'S BRACE ENDS NO STATEMENT (1.6.214): `sizeof (int){k++}' and `return (struct P){1, 2}.a' were two at the `{' after the type's
%% `)', which a function's body and a head's have too; what stands before the type's `(' tells them
dr_lit_before(tok(kw, K, _), _) :- memberchk(K, [return, sizeof, '_Alignof', '__alignof__', '__alignof', alignof]).
dr_lit_before(tok(p, X, _), P2) :- \+ memberchk(X, [')', ']', '}', ';', '...']), ( X == '*' -> ( P2 = tok(p, Y, _), Y \== '*' ; P2 = tok(kw, return, _) ) ; true ), !.
dr_value_pick(Sts, V, St) :- member(St, Sts), dr_value_occs(St, 0, V, [_|_]), !.
dr_init_brace(tok(p, X, _), _) :- memberchk(X, ['=', ',', '(', '{', '[']), !.
dr_init_brace(tok(kw, return, _), _) :- !.
dr_init_brace(tok(id, _, _), P2) :- \+ ( P2 = tok(kw, K, _), memberchk(K, [struct, class, union, enum, namespace]) ).
%% ... a declaration that defines its type first, `struct C2 { ... } c2 = {' over its items' lines: the type's body is none of the
%% statement's values, and the statement goes on after it
dr_value_head(Ts, Rest) :- dr_value_quals(Ts, [tok(kw, K, _)|Ts1]), memberchk(K, [struct, class, union, enum]), dr_type_body(Ts1, Body), !, dr_skip_braces(Body, 1, Rest).
dr_value_head(Ts, Ts).
dr_value_quals([tok(kw, K, _)|Ts], R) :- memberchk(K, [static, const, typedef, extern, volatile, register, constexpr, inline]), !, dr_value_quals(Ts, R).
dr_value_quals(Ts, Ts).
dr_type_body([tok(p, '{', _)|Ts], Ts) :- !.
dr_type_body([tok(p, X, _)|_], _) :- memberchk(X, [';', '=', '(', ')', ',']), !, fail.
dr_type_body([_|Ts], B) :- dr_type_body(Ts, B).
dr_skip_braces(Ts, 0, Ts) :- !.
dr_skip_braces([T|Ts], D, R) :- dr_tok_depth(T, D, D1), dr_skip_braces(Ts, D1, R).
dr_value_tok(tok(K, X, _), V) :- memberchk(K, [int, float]), number(X), dr_value_num(V, V0), ( X =:= V0 -> true ; V0 < 0, X =:= -V0 ), !.
dr_value_tok(tok(id, M, _), V) :- catch(pp_macro(M, obj, _), _, fail), catch(dr_macro_value(M, V), _, fail).
%% how a number of the value V is spelled on a line of a file, a macro's body in place: decimal, or radix -- hexadecimal, octal or binary (1.6.196,
%% ir_radix_literal/2)
%% the columns of a line's `=' before a sign, each with its kind -- `spaced' for `=+' or `=-' with white space behind it --, whose left side ends in
%% the name N (any other place for ''), no other operator's `=' and none in a literal; End says whether a statement ends on the line
dr_eq_signs(F, L, Op, N, Cs, End) :- dr_src_line(F, L, S), atom_codes(Op, [O]), atom_codes(N, Nc), reverse(Nc, Rn), dr_eq_signs_(S, 0, [], O, Rn, no, Cs), ( ( memberchk(0';, S) ; memberchk(0'{, S) ) -> End = yes ; End = no ).
dr_eq_signs_([], _, _, _, _, _, []).
dr_eq_signs_([C|S], I, P, O, Rn, Q, Cs) :- I1 is I + 1,
    (   Q \== no -> ( C =:= 0'\\, S = [_|S1] -> I2 is I + 2, dr_eq_signs_(S1, I2, P, O, Rn, Q, Cs) ; ( C =:= Q -> Q1 = no ; Q1 = Q ), dr_eq_signs_(S, I1, P, O, Rn, Q1, Cs) )
    ;   memberchk(C, [0'", 0'']) -> dr_eq_signs_(S, I1, [C|P], O, Rn, C, Cs)
    ;   C =:= 0'=, \+ ( P = [X|_], memberchk(X, [0'=, 0'!, 0'<, 0'>, 0'+, 0'-, 0'*, 0'/, 0'%, 0'&, 0'|, 0'^]) ), dr_eq_sign_kind(S, O, K), dr_eq_blanks(P, P1), ( P1 == [] -> P2 = [] ; append(Rn, P2, P1) ), ( Rn == [] -> true ; P2 = [Y|_] -> \+ code_type(Y, csym) ; true ) -> Cs = [I-K|Cs1], dr_eq_signs_(S, I1, [C|P], O, Rn, no, Cs1)
    ;   dr_eq_signs_(S, I1, [C|P], O, Rn, no, Cs) ).
dr_eq_sign_kind([O|S], O, K) :- !, ( S = [] -> K = spaced ; S = [W|_], memberchk(W, [0' , 9, 13]) -> K = spaced ; K = joined ).
dr_eq_sign_kind(S, O, apart) :- dr_eq_blanks(S, [O|_]).
dr_eq_blanks([W|S0], S) :- memberchk(W, [0' , 9]), !, dr_eq_blanks(S0, S).
dr_eq_blanks(S, S).
dr_num_spelled(F, L, V, R) :- dr_src_line(F, L, Cs), atom_codes(A, Cs), ccl_lex_native(A, L, punct, c, Ts, []), dr_num_toks(Ts, 3, Ns), findall(R0, ( member(N, Ns), dr_num_radix(N, V1, R0), V1 =:= V ), Rs), Rs = [_|_], !, ( member(R1, Rs), R1 \== radix -> R = decimal ; R = radix ).   % of both on one line the word's own place tells (dr_same_width_quiet/3)
dr_num_toks([], _, []).
dr_num_toks([tok(num, Ds, _)|Ts], K, [Ds|Ns]) :- !, dr_num_toks(Ts, K, Ns).
dr_num_toks([tok(id, M, _)|Ts], K, Ns) :- K > 0, catch(pp_macro(M, _, B), _, fail), is_list(B), !, K1 is K - 1, dr_num_toks(B, K1, Ns0), append(Ns0, Ns1, Ns), dr_num_toks(Ts, K, Ns1).
dr_num_toks([tok(int, V, _)|Ts], K, [dec(V)|Ns]) :- integer(V), !, dr_num_toks(Ts, K, Ns).
dr_num_toks([_|Ts], K, Ns) :- dr_num_toks(Ts, K, Ns).
dr_num_radix(dec(V), V, decimal) :- !.
dr_num_radix([0'0, X|Ds], V, radix) :- ( memberchk(X, `xX`) -> B = 16, Ds0 = Ds ; memberchk(X, `bB`) -> B = 2, Ds0 = Ds ; B = 8, Ds0 = [X|Ds] ), !, dr_num_fold(Ds0, B, 0, V).
dr_num_radix(Ds, V, decimal) :- dr_num_fold(Ds, 10, 0, V).
dr_num_fold([], _, V, V).
dr_num_fold([0''|Ds], B, V0, V) :- !, dr_num_fold(Ds, B, V0, V).
dr_num_fold([D|Ds], B, V0, V) :- ( D >= 0'0, D =< 0'9 -> X is D - 0'0 ; D >= 0'a, D =< 0'f -> X is D - 0'a + 10 ; D >= 0'A, D =< 0'F -> X is D - 0'A + 10 ; X = none ),
    ( X \== none, X < B, V0 < 1 << 50 -> V1 is V0 * B + X, dr_num_fold(Ds, B, V1, V) ; V = V0 ).
dr_value_num(V, V0) :- ( number(V) -> V0 = V ; atom(V), catch(atom_number(V, V0), _, fail), number(V0) ).
dr_vl_next(F, L, V, K) :- ( nb_current('$dr_pc_seen', S0) -> true ; S0 = [] ), Key = vl(F, L, V),
    ( select(Key-K0, S0, S1) -> K is K0 + 1 ; K = 1, S1 = S0 ), nb_setval('$dr_pc_seen', [Key-K|S1]).
%% THE PLACE OF A VALUE AMONG THE TOKENS WITH THE MACROS' BODIES IN PLACE (1.6.196; clang's getExprLoc of the value that converts):
%% the statements that begin at the word's line are cut into value slots -- after `=', `return', a comma, a call's `(', a
%% braced list's `{', and a conditional's `?' and `:', to the comma, `;', `:' or closing bracket at their own depth --, each slot is
%% parsed and folded, and the word's is the slot of its value: the K-th word of the value takes the K-th such slot, a list's and
%% an argument list's from the right for a conversion, as the lowering says them, in their order for a null pointer. The place is the slot's top operator, `300 + 1' at its `+', under
%% the parentheses around it, else its first token; the line is that token's and the notes are its macros', each level,
%% a function-like macro's body and an argument's among them. A value that an expression makes stood at the statement's line, `char c =\n 300 + 1;', and one that a function-like macro
%% writes or is given, `ADD(300)' and `ID(300)', said no note. A value with no slot keeps the roads of 1.6.121 and 1.6.122
dr_value_place(F, L, Mode, V, LT) :- dr_vp_slots(F, L, Mode, Sls), dr_value_num(V, V0), findall(Key-LT1, ( member(sl(Key, X, LT1), Sls), dr_vp_same(X, V0) ), Cs0), Cs0 \== [], sort(Cs0, Cs1), length(Cs1, N),
    dr_vl_next(F, L, pv(V), K), K =< N, nth1(K, Cs1, _-LT).
%% ... an operand of an operator, which an integer beside a floating one is (ir_int_fp_operands/5)
dr_operand_place(F, L, V, LT) :- dr_vp_tokens(F, L, Xs), dr_value_num(V, V0), findall(LT1, ( dr_op_all(Xs, [], none, o(_, _, A, B)), ( S = A ; S = B ), dr_vp_value(S, arms, X), dr_vp_same(X, V0), dr_vp_loc(S, arms, LT1) ), LTs), dr_vl_next(F, L, od(V), K), nth1(K, LTs, LT).
dr_vp_same(X, V) :- number(X), number(V), X =:= V.
%% ... the place that a NULL's conversion is held to: a declared object's name, else the token before it
dr_null_at(tok(p, '=', _), Pre, LP) :- append(_, [T, tok(id, _, LP0)], Pre), ( T = tok(kw, _, _) ; T = tok(id, _, _) ; T = tok(p, P, _), memberchk(P, ['*', '&', ',']) ), !, LP = LP0.
dr_null_at(tok(_, _, LP), _, LP).
dr_line_macros(LT, Ms) :- dr_line_norm(LT, T), dr_line_levels(T, Ls), findall(K-M, ( member(X, Ls), arg(1, X, K), arg(2, X, M) ), Ms).
%% the statement's slots, kept for its other words: sl(Key, Value, LineTerm), the Key the order of the words -- a token's place
%% in each group that holds it, a list's elements counted down
dr_vp_slots(F, L, Mode, Sls) :- nb_current('$dr_vp', m(F0, L0, M0, S0)), F0 == F, L0 == L, M0 == Mode, !, Sls = S0.
dr_vp_slots(F, L, Mode, Sls) :- dr_vp_tokens(F, L, Xs), dr_vp_scan(Xs, [], [g(n, 0)], 1, Mode, Sls), nb_setval('$dr_vp', m(F, L, Mode, Sls)).
dr_vp_tokens(F, L, Xs) :- nb_current('$dr_vpt', t(F0, L0, Xs0)), F0 == F, L0 == L, !, Xs = Xs0.
dr_vp_tokens(F, L, Xs) :- integer(L), nb_setval('$dr_xfile', F), dr_tok_file(F, Ts), once(( append(_, Run, Ts), Run = [tok(_, _, L0)|_], L0 == L )), dr_stmt_window(Run, L, Win), dr_xtoks(Win, [], Xs), nb_setval('$dr_vpt', t(F, L, Xs)).
dr_vp_scan([], _, _, _, _, []).
dr_vp_scan([T|Ts], Rv, St, I, Mode, Sls) :- ( Rv = [P1, P2|_] -> true ; Rv = [P1] -> P2 = none ; P1 = none, P2 = none ),
    dr_vp_group(T, P1, P2, St, I, St1),
    (   dr_vp_opens(T, P1, P2, Mode), dr_vp_slot(Ts, 0, 0, Sl), Sl \== [], dr_vp_value(Sl, Mode, X), dr_vp_loc(Sl, Mode, LT) -> I1 is I + 1, findall(Y, ( member(g(K, C), St1), ( K == r, Mode == arms -> Y is -C ; Y = C ) ), Ys), reverse([I1|Ys], Key), ( integer(LT) -> Pl = LT ; dr_vp_noted([T|Rv], Mode, Sl, LT, LN), Pl = at(LT, LN) ), Sls = [sl(Key, X, Pl)|Sls1]
    ;   Sls = Sls1 ),
    I2 is I + 1, dr_vp_scan(Ts, [T|Rv], St1, I2, Mode, Sls1).
%% the groups that hold a place, the inner one first: g(n, Place) one in the text's order, by the place where its part began, and
%% g(r, Count) a list or a call, by the elements before
dr_vp_group(tok(p, X, _), P1, P2, St, I, [G|St]) :- memberchk(X, ['(', '[', '{']), !, ( ( X == '(' -> dr_vp_callee(P1) ; X == '{', dr_init_brace(P1, P2) ) -> G = g(r, 0) ; G = g(n, I) ).
dr_vp_group(tok(p, X, _), _, _, [_, G|St], I, [G1|St]) :- memberchk(X, [')', ']', '}']), !, ( G = g(n, _) -> G1 = g(n, I) ; G1 = G ).
dr_vp_group(tok(p, ',', _), _, _, [g(r, C)|St], _, [g(r, C1)|St]) :- !, C1 is C + 1.
dr_vp_group(_, _, _, [g(n, _)|St], I, [g(n, I)|St]) :- !.
dr_vp_group(_, _, _, St, _, St).
dr_vp_callee(tok(id, _, _)).
dr_vp_callee(tok(p, X, _)) :- memberchk(X, [')', ']']).
dr_vp_opens(tok(p, X, _), _, _, _) :- memberchk(X, ['=', ',']), !.
dr_vp_opens(tok(p, X, _), _, _, arms) :- memberchk(X, ['?', ':']), !.
dr_vp_opens(tok(p, '(', _), P1, _, _) :- !, dr_vp_callee(P1).
dr_vp_opens(tok(p, '{', _), P1, P2, _) :- !, dr_init_brace(P1, P2).
dr_vp_opens(tok(kw, return, _), _, _, _).
%% a slot's tokens, to its end at its own depth; Q the conditionals whose `:' is still to come
dr_vp_slot([], _, _, []).
dr_vp_slot([T|Ts], D, Q, Sl) :-
    (   D =:= 0, T = tok(p, X, _), ( memberchk(X, [',', ';', ')', '}', ']']) ; X == ':', Q =:= 0 ) -> Sl = []
    ;   Sl = [T|Sl1], dr_tok_depth(T, D, D1), ( D =:= 0, T = tok(p, Y, _) -> ( Y == '?' -> Q1 is Q + 1 ; Y == ':' -> Q1 is Q - 1 ; Q1 = Q ) ; Q1 = Q ), dr_vp_slot(Ts, D1, Q1, Sl1) ).
%% its value: a number, a floating literal's with its sign; a conditional's arms are slots of their own
dr_vp_value(Sl0, _, X) :- nb_current('$dr_sp', yes), !, dr_vp_bare(Sl0, Sl), \+ dr_vp_top(Sl, '?', _), dr_vp_spelled(Sl, X).
dr_vp_value(Sl0, Mode, X) :- dr_vp_bare(Sl0, Sl), ( Mode == arms -> \+ dr_vp_top(Sl, '?', _) ; Mode == null -> \+ ( Sl = [tok(K0, _, _)], \+ memberchk(K0, [chr, id]) ), \+ append(_, [tok(p, '*', _), tok(p, ')', _)|_], Sl) ; true ), \+ ( member(tok(p, B, _), Sl), memberchk(B, ['{', ';']) ), dr_vp_number(Sl, X), !.   % a null pointer's literal zero and a pointer's cast say no word
dr_vp_number([tok(p, '-', _)|Ts], X) :- dr_vp_bare(Ts, [tok(K, X0, _)]), memberchk(K, [int, float]), number(X0), !, X is -X0.
dr_vp_number([tok(K, X, _)], X) :- memberchk(K, [int, float]), number(X), !.
dr_vp_number(Sl, X) :- findall(tok(K, V, 1), member(tok(K, V, _), Sl), Ts), catch(phrase(ccl_cond_expr(E), Ts, []), _, fail), catch(ccl_const_eval(E, X0), _, fail), ( number(X0) -> X = X0 ; X0 = big(A), catch(atom_number(A, X), _, fail) ).
%% a group's parentheses around a whole slot taken away
dr_vp_bare([tok(p, '(', _)|Ts], Sl) :- append(In, [tok(p, ')', _)], Ts), dr_vp_closed(In, 0), !, dr_vp_bare(In, Sl).
dr_vp_bare(Sl, Sl).
dr_vp_closed([], 0).
dr_vp_closed([T|Ts], D) :- dr_tok_depth(T, D, D1), D1 >= 0, dr_vp_closed(Ts, D1).
%% the place: the top operator's line term, a conditional's and a value's with no operator its first token's
dr_vp_loc(Sl0, Mode, LT) :- ( Mode == arms -> dr_vp_bare(Sl0, Sl) ; Sl = Sl0 ), ( dr_vp_top(Sl, Op, LT0), Op \== '?' -> LT = LT0 ; Sl = [tok(_, _, LT)|_] ).
%% the binary operator that binds the least among the tokens at the top, the last of its level, an assignment's and a
%% conditional's the first
dr_vp_top(Sl, Op, LT) :- dr_vp_ops(Sl, 0, none, Os), Os \== [], findall(P, member(o(P, _, _), Os), Ps), min_list(Ps, Mn), findall(X-Y, member(o(Mn, X, Y), Os), Ms), ( Mn =< 3 -> Ms = [Op-LT|_] ; last(Ms, Op-LT) ).
dr_vp_ops([], _, _, []).
dr_vp_ops([T|Ts], D, Prev, Os) :- ( D =:= 0, T = tok(p, X, LT), dr_vp_operand_end(Prev), dr_vp_prec(X, P) -> Os = [o(P, X, LT)|Os1] ; Os = Os1 ), dr_tok_depth(T, D, D1), dr_vp_ops(Ts, D1, T, Os1).
dr_vp_operand_end(tok(p, X, _)) :- !, memberchk(X, [')', ']', '}', '++', '--']).
dr_vp_operand_end(tok(kw, _, _)) :- !, fail.
dr_vp_operand_end(tok(_, _, _)).
dr_vp_prec(X, P) :- member(Xs-P, [['*', '/', '%']-13, ['+', '-']-12, ['<<', '>>']-11, ['<', '>', '<=', '>=']-10, ['==', '!=']-9, ['&']-8, ['^']-7, ['|']-6, ['&&']-5, ['||']-4, ['?']-3, ['=', '+=', '-=', '*=', '/=', '%=', '<<=', '>>=', '&=', '^=', '|=']-2, [',']-1]), memberchk(X, Xs), !.
%% ... WHAT OF THE MACROS A WORD NOTES (1.6.214; clang's emitMacroExpansions and checkRangesForMacroArgExpansion): the levels of the
%% place, the innermost first, down to the last one at which the place, the value and the word's context stand in one argument of
%% one expansion are left out, `W(char c = 300;)' none and `W(c = ID(300);)' ID and W. The context is what clang gives the
%% conversion: an initializer's declared name, an assignment's `=', `return', the function's name of a call and a list's `{'; the
%% tokens between it and the value are of the argument too, since another macro's among them ends clang's run of the argument
dr_vp_noted(Bs, Mode, Sl, LT, LN) :- ( Mode == null -> Ctx = [] ; dr_vp_back(Bs, 0, no, Ctx) ), findall(X, ( ( member(tok(_, _, X0), Ctx) ; member(tok(_, _, X0), Sl) ), dr_line_norm(X0, X) ), Seg0), sort(Seg0, Seg), dr_line_norm(LT, L0), dr_vp_trim(L0, Seg, L0, LN).
dr_vp_trim(L, _, Cur, Cur) :- integer(L), !.
dr_vp_trim(b(U, _, _), Seg, Cur, Out) :- !, dr_vp_ups(Seg, Seg1), dr_vp_trim(U, Seg1, Cur, Out).
dr_vp_trim(a(O, M, BL), Seg, Cur, Out) :- dr_vp_text(O, K), ( member(X, Seg), \+ ( X = a(OX, M, BL), dr_vp_text(OX, K) ) -> Cur1 = Cur ; Cur1 = O ), dr_vp_ups(Seg, Seg1), dr_vp_trim(O, Seg1, Cur1, Out).
dr_vp_ups([], []).
dr_vp_ups([X|Xs], [Y|Ys]) :- ( integer(X) -> Y = X ; arg(1, X, Y) ), dr_vp_ups(Xs, Ys).
%% the text that a token of a line term stands in: the file, a macro's body in one expansion, an argument in one
dr_vp_text(L, file) :- integer(L), !.
dr_vp_text(b(U, M, _), b(U, M)).
dr_vp_text(a(O, M, BL), a(K, M, BL)) :- dr_vp_text(O, K).
%% ... the tokens back from a slot's opening to the context
dr_vp_back([], _, _, []).
dr_vp_back([T|Ts], D, Cm, [T|Out]) :- ( T = tok(p, X, _) -> true ; T = tok(kw, return, _), D =:= 0 -> X = return ; X = none ),
    (   memberchk(X, [')', ']', '}']) -> D1 is D + 1, dr_vp_back(Ts, D1, Cm, Out)
    ;   memberchk(X, ['(', '[', '{']), D > 0 -> D1 is D - 1, dr_vp_back(Ts, D1, Cm, Out)
    ;   D > 0 -> dr_vp_back(Ts, D, Cm, Out)
    ;   X == '(', Ts = [P|_], dr_vp_callee(P) -> Out = [P]
    ;   memberchk(X, ['{', ';', return]) -> Out = []
    ;   X == '=', Cm == no -> ( dr_vp_named(Ts, Ns) -> Out = Ns ; Out = [] )
    ;   X == ',' -> dr_vp_back(Ts, 0, yes, Out)
    ;   dr_vp_back(Ts, D, Cm, Out) ).
%% ... an initializer's declared name before its `=', past an array's bounds: the statement begins with a type's word
dr_vp_named([tok(p, ']', L)|Ts], [tok(p, ']', L)|Ns]) :- !, append(In, [tok(p, '[', L1)|R], Ts), !, append(In, [tok(p, '[', L1)|Ns1], Ns), dr_vp_named(R, Ns1).
dr_vp_named([tok(id, N, L)|Ts], [tok(id, N, L)]) :- Ts = [H|_], ( H = tok(p, P, _) -> memberchk(P, ['*', ',']) ; true ), dr_vp_begins(Ts, 0, none, none, A, B), ( A = tok(kw, _, _) -> true ; A = tok(id, _, _), ( B = tok(id, _, _) ; B = tok(p, '*', _) ; B == none ) ), !.
dr_vp_begins([], _, A, B, A, B).
dr_vp_begins([T|Ts], D, A0, B0, A, B) :- ( T = tok(p, X, _) -> true ; X = none ), ( D =:= 0, memberchk(X, [';', '{', '}', '(']) -> A = A0, B = B0 ; ( memberchk(X, [')', ']', '}']) -> D1 is D + 1 ; memberchk(X, ['(', '[', '{']) -> D1 is D - 1 ; D1 = D ), dr_vp_begins(Ts, D1, T, A0, A, B) ).
%% ... A LITERAL OF ANOTHER BASE THAT HAS THE TARGET'S WIDTH SAYS NONE (1.6.196; clang's isSameWidthConstantConversion): `signed char c
%% = 0xff;', `0377' and `0b11111111' are bit patterns, `255' is `changes value from 255 to -1'. The statement's slots are read in the
%% preprocessor's mode, where a number is its spelling, and the K-th word of the value is the K-th slot that says one. Each said it
dr_same_width_quiet(F, L, V) :- integer(L), nb_setval('$dr_sp', yes), ( catch(dr_spelled_slots(F, L, Sls), _, fail) -> true ; Sls = [] ), nb_setval('$dr_sp', no), dr_value_num(V, V0),
    findall(Key-Q, ( member(sl(Key, q(X, Q), _), Sls), Q \== none, dr_vp_same(X, V0) ), Qs0), sort(Qs0, Qs), dr_vl_next(F, L, sw(V), K), nth1(K, Qs, _-quiet).
dr_spelled_slots(F, L, Sls) :- ( nb_current('$dr_sp_toks', F0-Ts0), F0 == F -> Ts = Ts0 ; dr_file_tokens(F, Ts1), dr_live_toks(F, Ts1, Ts), nb_setval('$dr_sp_toks', F-Ts) ), nb_setval('$dr_xfile', F),
    once(( append(_, Run, Ts), Run = [tok(_, _, L0)|_], L0 == L )), dr_stmt_window(Run, L, Win), dr_xtoks(Win, [], Xs), dr_vp_scan(Xs, [], [g(n, 0)], 1, arms, Sls).
%% ... a slot's value with its spelling, q(Value, How): a literal of another base quiet, an unsigned one, which says no such word, none
dr_vp_spelled([tok(num, Cs, L)], q(V, Q)) :- !, pp_norm(tok(num, Cs, L), tok(K, V, _)), number(V), ( K \== int -> Q = none ; Cs = [0'0, _|_] -> Q = quiet ; Q = said ).
dr_vp_spelled(Sl, q(V, said)) :- dr_norm_toks(Sl, Sl1), dr_vp_number(Sl1, V).
%% ... the mode of a word: a null pointer's takes the parentheses for its place, a conversion's the arms of a conditional, each a
%% value; a bit-field's word is its item's (dr_item_other/4)
dr_vp_word(null_expr(_), null, 0) :- !.
dr_vp_word(null_conv(K, _), null, K) :- !.
dr_vp_word(W, arms, V) :- functor(W, F, _), memberchk(F, [const_conv, lit_conv, int_fp_conv]), dr_valued(W, V).
dr_word_place(null_conv(K, _), F, L, L1, Ns) :- !, dr_vp_tokens(F, L, Xs), findall(LT-LP, ( append(Pre, [T0, tok(_, N, LT)|_], Xs), ( K == nullptr -> N == nullptr ; N == '__null' ), dr_null_at(T0, Pre, LP) ), Ps0), Ps0 \== [],
    ( K == 'NULL', \+ ( append(_, [tok(p, X, _), tok(_, '__null', _)|_], Xs), \+ memberchk(X, ['(', ',', '{']) ), catch(dr_vp_slots(F, L, arms, Sls), _, fail), findall(Key-(LT1-LP1), ( member(sl(Key, _, Pl), Sls), ( Pl = at(LT1, _) -> true ; LT1 = Pl ), memberchk(LT1-LP1, Ps0) ), Ks), length(Ks, N1), length(Ps0, N1) -> sort(Ks, Ks1), findall(P1, member(_-P1, Ks1), Ps) ; Ps = Ps0 ),
    dr_vl_next(F, L, nullc(K), I), ( nth1(I, Ps, LT0-LP0) -> true ; last(Ps, LT0-LP0) ), ( LT0 = b(U, 'NULL', _) -> true ; U = LT0 ),
    ( integer(U) -> L1 = U, Ns = [] ; dr_line_macros(U, Ms), dr_line_macros(LP0, Ms) -> dr_line_file(U, L1), dr_arg_notes(U, plain, Ns) ; L1 = none, Ns = [] ).   % a NULL that another macro's body writes says none, where the converted place is not of the same body
dr_word_place(W, F, L, L1, Ns) :- dr_vp_word(W, Mode, V), ( W = const_conv(_, _, _, _, now), catch(dr_same_width_quiet(F, L, V), _, fail) -> L1 = none, Ns = [] ; dr_word_place_(W, Mode, V, F, L, L1, Ns) ).
dr_word_place_(W, Mode, V, F, L, L1, Ns) :- ( dr_value_place(F, L, Mode, V, Pl) -> true ; W = int_fp_conv(_, _, _, _), dr_operand_place(F, L, V, Pl) ), ( Pl = at(LT, LN) -> dr_line_file(LT, L1), dr_line_notes_(LN, Ns) ; dr_line_file(Pl, L1), dr_line_notes(Pl, Ns) ).
%% THE PLACE OF A WORD THAT A BINARY OPERATOR SAYS (1.6.196; clang's caret of a shift's, a division's, an overflow's and a
%% comparison's word is the operator's, and a macro that writes it is noted): each operator among the tokens at the word's line
%% with the bodies in place has its operands' tokens (dr_op_all/4), the word's own form chooses among them (dr_op_fits/4), and the
%% K-th word of a form takes the K-th operator; a word that no form tells, two pointers of distinct types, takes an operator that
%% is the line's only one. An operator on a later line of its statement gives its line. A null pointer's comparison is said at the
%% address, with no note where the whole comparison is one argument. AND WHAT CLANG HOLDS BACK IN A MACRO (Sema's isMacroID tests):
%% `a && 5' whose `&&' a macro writes or is given, `a == a' whose operand is a macro's or its argument's, and an address compared
%% with a null pointer in a macro's body say nothing. The words were said at the statement's line with no note, and the three each
%% time
dr_op_word(shift_overflow, sh).
dr_op_word(shift_negative, sn).
dr_op_word(shift_neg_value, sv).
dr_op_word(shift_result(_, _, _, _), sr).
dr_op_word(div_zero(K), dz(K)).
dr_op_word(overflow(_, _), ov).
dr_op_word(range_cmp(K, _, _), rc(K)).
dr_op_word(bool_cmp(K, _, _), rc(K)).
dr_op_word(self_cmp(_), sc).
dr_op_word(null_cmp(_, N, _, _), nc(N)).
dr_op_word(str_cmp, st).
dr_op_word(null_arith, na).
dr_op_word(null_compare(_, _), nn).
dr_op_word(ptr_distinct(_, _), only).
dr_op_word(ptr_int_cmp(_, _, _), only).
dr_op_word(enum_cmp(_, _), only).
dr_op_word(ptr_null_char, zc).
dr_op_word(logic_const(Op), lc(Op)).
dr_op_word(ptr_bool(K, N), pb(K, N)).
dr_op_word(excess_at(_, _, _), ex).
dr_op_place(ptr_bool(K, N), F, L, R) :- !, dr_vp_tokens(F, L, Xs), findall(LT, dr_op_addr(Xs, K, N, LT), LTs), dr_vl_next(F, L, opw(pb(K, N)), I), nth1(I, LTs, LT0),
    ( LT0 = b(_, _, _) -> R = drop ; dr_line_file(LT0, L1), dr_line_notes(LT0, Ns), R = at(L1, Ns) ).
dr_op_place(excess_at(_, d(Shape, X), Rn), F, L, at(L1, Ns)) :- !, dr_vp_tokens(F, L, Xs), dr_ex_lists(Xs, Lists), dr_ex_cands(Lists, Rn, Shape, X, Cs0), ( Cs0 == [], Shape == list, X \== none -> dr_ex_cands(Lists, Rn, scalar, X, Cs) ; Cs = Cs0 ),
    ( X == none -> Cs = [c(LT, _)] ; Cs = [c(LT, _)|_] ), \+ integer(LT), dr_line_file(LT, L1), dr_arg_notes(LT, plain, Ns).   % an excess item that a macro writes
dr_op_place(W, F, L, R) :- dr_op_word(W, Key), dr_vp_tokens(F, L, Xs), findall(o(LT, A, B), ( dr_op_all(Xs, [], none, o(X, LT, A, B)), dr_op_fits(Key, X, A, B) ), Os), Os \== [], length(Os, N),
    ( Key == only -> N =:= 1, K = 1 ; dr_vl_next(F, L, opw(Key), K), K =< N ), nth1(K, Os, o(LT0, A0, B0)), dr_op_answer(Key, LT0, A0, B0, R), !.
dr_op_answer(lc(_), LT, _, _, drop) :- \+ integer(LT), !.
dr_op_answer(lc(_), _, _, B, drop) :- ccl_lang(cpp), \+ ( member(tok(_, _, LB), B), integer(LB) ), dr_op_const(B, V), ( V =:= 0 ; V =:= 1 ), !.   % C++'s constant of a macro: `a || NULL', `a && ONE' (1.6.214; clang asks the operand's place)
dr_op_answer(sc, _, [tok(_, _, LA)|_], _, drop) :- \+ integer(LA), !.
dr_op_answer(nc(N), LT, A, B, R) :- !, ( dr_op_names(A, N) -> A = [tok(_, _, LA)|_] ; B = [tok(_, _, LA)|_] ),
    ( LA = b(_, _, _) -> R = drop ; dr_line_file(LA, L1), ( LA = a(_, M, BL), LT = a(_, M, BL) -> dr_arg_notes(LA, plain, Ns) ; dr_line_notes(LA, Ns) ), R = at(L1, Ns) ).
dr_op_answer(_, LT, _, _, at(L1, Ns)) :- dr_line_file(LT, L1), ( integer(LT) -> Ns = [] ; dr_arg_notes(LT, plain, Ns) ).
dr_op_fits(sh, X, _, B) :- dr_op_shift(X), dr_op_const(B, V), V >= 8.
dr_op_fits(sn, X, _, B) :- dr_op_shift(X), dr_op_const(B, V), V < 0.
dr_op_fits(sv, X, A, _) :- memberchk(X, ['<<', '<<=']), dr_op_const(A, V), V < 0.
dr_op_fits(sr, X, A, B) :- memberchk(X, ['<<', '<<=']), dr_op_const(A, _), dr_op_const(B, _).
dr_op_fits(dz(K), X, _, B) :- ( K == division -> memberchk(X, ['/', '/=']) ; memberchk(X, ['%', '%=']) ), dr_op_const(B, V), V =:= 0.
dr_op_fits(ov, X, A, B) :- memberchk(X, ['+', '-', '*']), dr_op_const(A, _), dr_op_const(B, _).
dr_op_fits(rc(K), X, A, B) :- dr_op_cmp(X), dr_value_num(K, K0), ( dr_op_const(B, V) ; dr_op_const(A, V) ), V =:= K0, !.
dr_op_fits(sc, X, A, B) :- dr_op_cmp(X), dr_op_same(A, B).
dr_op_fits(nc(N), X, A, B) :- memberchk(X, ['==', '!=']), ( dr_op_names(A, N), dr_op_null(B) ; dr_op_names(B, N), dr_op_null(A) ), !.
dr_op_fits(st, X, A, B) :- dr_op_cmp(X), ( member(tok(K, _, _), A) ; member(tok(K, _, _), B) ), memberchk(K, [str, wstr, u8str, u16str, u32str]), !.
dr_op_fits(na, X, A, B) :- memberchk(X, ['+', '-', '*', '/', '%', '<<', '>>', '&', '|', '^', '+=', '-=', '*=', '/=', '%=', '<<=', '>>=', '&=', '|=', '^=']), ( dr_op_gnull(A) ; dr_op_gnull(B) ), !.
dr_op_fits(nn, X, A, B) :- dr_op_cmp(X), ( dr_op_gnull(A) ; dr_op_gnull(B) ), !.
dr_op_fits(only, X, _, _) :- dr_op_cmp(X).
dr_op_fits(zc, X, A, B) :- dr_op_cmp(X), ( A = [tok(chr, 0, _)] ; B = [tok(chr, 0, _)] ), !.
dr_op_fits(lc(Op), X, _, B) :- X == Op, dr_op_const(B, _).
dr_op_gnull(Ts0) :- dr_vp_bare(Ts0, [tok(id, '__null', _)]).
dr_op_shift(X) :- memberchk(X, ['<<', '>>', '<<=', '>>=']).
dr_op_cmp(X) :- memberchk(X, ['==', '!=', '<', '>', '<=', '>=']).
dr_op_const(Ts0, V) :- dr_vp_bare(Ts0, Ts), ( dr_split_top(Ts, ',', Ps), Ps = [_, _|_] -> last(Ps, R), dr_op_const(R, V) ; dr_vp_number(Ts, V), integer(V) ).   % a comma's value is its right operand's, `3 && (4, 5)' (1.6.196)
dr_op_same(A0, B0) :- dr_vp_bare(A0, A), dr_vp_bare(B0, B), findall(K-X, member(tok(K, X, _), A), Xs), findall(K-X, member(tok(K, X, _), B), Ys), Xs == Ys.
dr_op_names(Ts, N) :- member(tok(id, M, _), Ts), M == N, !.
dr_op_null(Ts) :- ( dr_op_const(Ts, V) -> V =:= 0 ; append(_, [tok(p, '*', _), tok(p, ')', _)|_], Ts) -> true ; Ts = [tok(kw, nullptr, _)] ).
%% an object's address, a function's or an array's name where a truth value is asked, the place of its first token
dr_op_addr(Xs, address, N, LT) :- append(_, [A, tok(p, '&', LT), tok(id, N, _), B|_], Xs), dr_op_truth(A, B).
dr_op_addr(Xs, K, N, LT) :- K \== address, append(_, [A, tok(id, N, LT), B|_], Xs), dr_op_truth(A, B).
dr_op_truth(tok(_, A, _), tok(p, B, _)) :- memberchk(A, ['(', '!', '&&', '||', '=', ',', return, '?', ':']), memberchk(B, [')', '&&', '||', '?', ';', ',', ':']).
%% BRACES AROUND A SCALAR, EACH AT ITS BRACE (1.6.196; clang's caret of -Wbraced-scalar-init and -Wmany-braces-around-scalar-init):
%% among the tokens at the words' line, the inner brace of each `{{ X }}' and each `{ X }' that is an item of a braced list, where
%% they are as many as the words are, in their order; its macro noted. They stood at the statement's line
dr_brace_place(Ws, F, Ws1) :- findall(L, ( member(w(X, none, L), Ws), dr_brace_word(X), integer(L) ), Ls0), sort(Ls0, Ls), ( Ls == [] -> Ws1 = Ws ; dr_brace_lines(Ls, F, Ws, Ws1) ).
dr_brace_word(many_braces).
dr_brace_word(braced_scalar).
dr_brace_lines([], _, Ws, Ws).
dr_brace_lines([L|Ls], F, Ws0, Ws) :- ( catch(dr_vp_tokens(F, L, Xs), _, fail) -> dr_brace_scan(Xs, [], none, Bs) ; Bs = [] ), findall(LT, member(many(LT), Bs), Ms), findall(LT, ( member(one(LT), Bs), \+ memberchk(LT, Ms) ), Os),
    dr_brace_give(Ws0, many_braces, L, Ms, Ws1), dr_brace_give(Ws1, braced_scalar, L, Os, Ws2), dr_brace_lines(Ls, F, Ws2, Ws).
dr_brace_give(Ws0, K, L, LTs, Ws) :- findall(x, member(w(K, none, L), Ws0), Xs), length(Xs, N), length(LTs, N), !, dr_brace_put(Ws0, K, L, LTs, Ws).
dr_brace_give(Ws, _, _, _, Ws).
dr_brace_put([], _, _, _, []).
dr_brace_put([W|Ws], K, L, LTs, [W1|Ws1]) :- ( W = w(K0, none, L0), K0 == K, L0 == L, LTs = [LT|LTs1] -> dr_line_file(LT, L1), dr_arg_notes(LT, plain, Ns), ( Ns == [] -> W1 = w(placed(K), none, L1) ; W1 = w(mnoted(placed(K), Ns), none, L1) ) ; W1 = W, LTs1 = LTs ), dr_brace_put(Ws, K, L, LTs1, Ws1).
dr_brace_scan([], _, _, []).
dr_brace_scan([T|Ts], St, Prev, Bs) :-
    (   T = tok(p, '{', LT) -> ( dr_brace_one(Ts), Prev = tok(p, P, _), memberchk(P, ['{', ',', '=']), St = ['{'|_] -> Bs = [one(LT)|Bs1] ; Bs = Bs1 ), ( Ts = [tok(p, '{', LT2)|Ts2], dr_ex_items(Ts, 0, [], [], [_]), dr_brace_one(Ts2) -> Bs1 = [many(LT2)|Bs2] ; Bs1 = Bs2 ), St1 = ['{'|St]
    ;   T = tok(p, X, _), memberchk(X, ['(', '[']) -> Bs = Bs2, St1 = [X|St]
    ;   T = tok(p, X, _), memberchk(X, [')', ']', '}']), St = [_|St0] -> Bs = Bs2, St1 = St0
    ;   Bs = Bs2, St1 = St ),
    dr_brace_scan(Ts, St1, T, Bs2).
%% THE LEFT OPERAND OF A COMMA THAT A MACRO'S BODY WRITES SAYS NOTHING (1.6.115, 1.6.196; Sema's DiagnoseUnusedExprResult, by
%% isMacroBodyExpansion of the operand's own place): the K-th comma operator among the tokens with the bodies in place whose left
%% operand has the word's token, and that token's place -- `#define SH(x) (#x, x + 1)', `#define SM (n, 2)' beside an `n' of the
%% file's own. The name was looked for among the line's tokens as written, and those said the word
%% ... a declaration of the function whose I-th parameter's bound has `static', its line: the file's, else its own headers'
dr_static_param(F, N, I, NF, NL) :- ( NF = F ; nb_current('$dr_inc_chains', Cs), member(NF-_, Cs), NF \== F ), ( NF == F -> dr_tok_file(F, Ts) ; dr_file_tokens(NF, Ts) ),
    append(_, [tok(id, N, _), tok(p, '(', _)|R], Ts), dr_io_close(R, 0, ')', Rest), append(In, Rest, R), dr_ar_parts(In, 0, [], Ps), nth1(I, Ps, P), append(_, [tok(p, '[', NL)|B], P), member(tok(_, static, _), B), !.
%% the K-th `struct Tag' from the item's line on (1.6.196), of a body's or an initializer's from its statement's (1.6.214); an enumeration of no
%% name by its key's place
dr_vis_place(F, L, W, Tag, LT, W1) :- dr_tok_file(F, Ts), append(_, Run, Ts), Run = [tok(_, _, L0)|_], L0 >= L, !, dr_vl_next(F, L, vis(W), K),
    (   Tag == anon -> findall(LE, ( append(_, [tok(kw, enum, LE)|R], Ts), dr_vis_anon(R) ), Ls), ( nb_current('$dr_pc_seen', Vs0) -> true ; Vs0 = [] ), ( select(va(F)-I0, Vs0, Vs1) -> true ; I0 = 0, Vs1 = Vs0 ),
        nth1(I, Ls, LT), I > I0, LT >= L, !, nb_setval('$dr_pc_seen', [va(F)-I|Vs1]), findall(x, ( nth1(I1, Ls, LE1), I1 =< I, LE1 == LT ), Js), length(Js, J),   % each after the last one said, the statements' lists in their order
        findall(C1, ( dr_src_line(F, LT, Line), atom_codes(enum, KC), append(KC, _, Suf), append(Pre, Suf, Line), length(Pre, C0), C1 is C0 + 1 ), Cs), nth1(J, Cs, C), atomic_list_concat(['enum (unnamed at ', F, ':', LT, ':', C, ')'], W1)
    ;   findall(LS, ( append(_, [tok(kw, KW, _)|R], Run), memberchk(KW, [struct, union, enum]), dr_vis_tag(R, Tag, LS) ), Ls), nth1(K, Ls, LT), W1 = W, once(( append(Before, After, Ts), ( After == [] -> true ; After = [tok(_, _, LA)|_], LA > LT ) )), \+ dr_vis_typeof(Before, 0, Tag) ).
%% ... a tag that a typeof's operand declared at file scope before, which the type of the declaration does not hold
dr_vis_typeof([tok(_, W, _), tok(p, '(', _)|Ts], 0, Tag) :- memberchk(W, ['__typeof__', '__typeof', typeof, typeof_unqual, '__typeof_unqual__', '__typeof_unqual']), dr_io_close(Ts, 0, ')', R), ( append(In, R, Ts), append(_, [tok(kw, K, _), tok(id, Tag, _)|_], In), memberchk(K, [struct, union, enum]) -> true ; dr_vis_typeof(R, 0, Tag) ), !.
dr_vis_typeof([T|Ts], D, Tag) :- ( T = tok(p, '{', _) -> D1 is D + 1 ; T = tok(p, '}', _) -> D1 is D - 1 ; D1 = D ), dr_vis_typeof(Ts, D1, Tag).
%% ... one that a macro's body writes (1.6.214), `void f(ARGS);' over `#define ARGS struct Q *p', at the macro's use with the note `expanded from macro 'ARGS''; it said
%% none, or stood at a later line of the file that names the tag
dr_vis_macro(F, L, W, Tag, LM, Ns) :- Tag \== anon, dr_xtok_file(F, Xs, _), findall(LS, ( append(_, [tok(kw, KW, _)|R], Xs), memberchk(KW, [struct, union, enum]), dr_vis_tag(R, Tag, LS), dr_line_file(LS, LF), LF >= L ), Ls),
    ( nb_current('$dr_pc_seen', Vs) -> true ; Vs = [] ), ( member(E, Vs), E = vl(F, L, vis(W))-K0 -> K is K0 + 1 ; K = 1 ), nth1(K, Ls, LT), \+ integer(LT), dr_arg_notes(LT, plain, Ns), Ns \== [], !, dr_vl_next(F, L, vis(W), _), dr_line_file(LT, LM).
dr_vis_anon([tok(p, '{', _)|_]) :- !.
dr_vis_anon([tok(id, A, _), tok(p, '(', _)|R]) :- memberchk(A, ['__attribute__', '__attribute']), dr_io_close(R, 0, ')', R1), dr_vis_anon(R1).
dr_vis_tag([tok(id, Tag, LT)|_], Tag, LT) :- !.
dr_vis_tag([tok(id, A, _), tok(p, '(', _)|R], Tag, LT) :- memberchk(A, ['__attribute__', '__attribute']), dr_io_close(R, 0, ')', R1), dr_vis_tag(R1, Tag, LT).
%% the words of an implicit default constructor with the constructors that it asks first in their places (1.6.196; Sema's
%% PrintContextStack): a word said while a constructor is made has the note of each that is being made, the innermost first,
%% where they are not the ones of the word before it; what Sema holds to the constructor's end is said once it is made, with
%% the outer ones' notes
dr_ctor_words(CWs, N, F, L, Outer, S0, S, Es) :- '$cpp_dmi_ctor'(N, C, inst), !, ( catch(ck_cpp_class_text(C, CT), _, fail) -> true ; CT = C ), dr_ctor_bare(CT, B),
    dr_ctor_eval(CT, B, TE), findall(n(NF, NL, NT), ( member(n(NF, NL, NT0), Outer), atomic_list_concat([_, C1, _], '\'', NT0), dr_ctor_bare(C1, B1), dr_ctor_eval(C1, B1, NT) ), OutE), atomic_list_concat(['in implicit default constructor for \'', CT, '\' first required here'], TI),
    findall(WL-W, ( member(W, CWs), W = w(_, _, WL), W \= w(ctor_use(_), _, _) ), KWs), keysort(KWs, KW1), findall(W, member(_-W, KW1), Ws), findall(W, ( member(W, Ws), ir_warn_at_once(W) ), Ls),
    findall([n(F, L, TE)|OutE]-W, member(W, Ls), E1), findall([n(F, L, TI)|Outer]-W, member(W, Ls), E2), findall([]-W, ( member(W, Ws), ( true ; \+ ir_warn_at_once(W) ) ), E3), findall(Outer-W, ( member(W, Ws), \+ ir_warn_at_once(W) ), E4),
    ( Outer == [] -> append([E1, E2, E3, E4], Es0) ; append([E1, E2, E4, E3], Es0) ), dr_ctor_ctx(Es0, S0, S, Es).   % a member's, whose class's own is evaluated in the function that asks it, last
dr_ctor_words(CWs, N, F, L, Outer, S0, S, Es) :- '$cpp_dmi_ctor'(N, C, K), ( K == defaulted -> Kw = 'defaulted default' ; Kw = 'implicit default' ), ( catch(ck_cpp_class_text(C, CT), _, fail) -> true ; CT = C ),
    atomic_list_concat(['in ', Kw, ' constructor for \'', CT, '\' first required here'], T), In = [n(F, L, T)|Outer], dr_ctor_words_(CWs, F, In, Outer, S0, S, Es).
%% ... A CLASS TEMPLATE'S INSTANCE'S (1.6.196): clang evaluates the constructor's exception specification at the first use, which makes the
%% instance's initializers, each said and held to the end, and builds each once more, then defines the constructor, which builds each again:
%% a word that is said at once has `in evaluation of exception specification for 'A<int>::A' needed here' and then `in implicit default
%% constructor for ...', and the held ones follow
dr_ctor_ctx([], S, S, []).
dr_ctor_ctx([Cx-w(X, P, L)|Ws], S0, S, [w(ctx(X, Ns), P, L)|Es]) :- ( Cx == S0 -> Ns = [] ; Ns = Cx ), dr_ctor_ctx(Ws, Cx, S, Es).
dr_ctor_eval(CT, B, T) :- atomic_list_concat(['in evaluation of exception specification for \'', CT, '::', B, '\' needed here'], T).
dr_ctor_bare(CT, B) :- ( sub_atom(CT, I, 1, _, '<') -> sub_atom(CT, 0, I, _, H) ; H = CT ), !, atomic_list_concat(Ps, '::', H), last(Ps, B).
dr_ctor_words_([], _, _, _, S, S, []).
dr_ctor_words_([w(ctor_use(N), P, L)|Ws], F, In, Outer, S0, S, Es) :- !, ( P == none -> F1 = F ; F1 = P ), ( nb_current('$ir_ctor_words', Cs0) -> true ; Cs0 = [] ),
    (   select(N-CWs, Cs0, Cs) -> nb_setval('$ir_ctor_words', Cs), dr_ctor_words(CWs, N, F1, L, In, S0, S1, E1) ; E1 = [], S1 = S0 ), dr_ctor_words_(Ws, F, In, Outer, S1, S, E2), append(E1, E2, Es).
dr_ctor_words_([w(X, P, L)|Ws], F, In, Outer, S0, S, [w(ctx(X, Ns), P, L)|Es]) :- ( ir_warn_at_once(w(X, P, L)) -> Cx = In ; Cx = Outer ), ( Cx == S0 -> Ns = [] ; Ns = Cx ), dr_ctor_words_(Ws, F, In, Outer, Cx, S, Es).
%% a K&R parameter's own line in its definition's list of declarations, and its prototype's (1.6.196, ir_knr_promoted/4)
dr_knr_place(F, L, Fn, N, LT) :- dr_tok_file(F, Ts), append(_, [tok(id, Fn, L1), tok(p, '(', _)|R], Ts), L1 >= L, dr_io_close(R, 0, ')', Rest), dr_knr_decl(Rest, N, LT), !.
dr_knr_decl([tok(id, N, LT)|_], N, LT) :- !.
dr_knr_decl([T|Ts], N, LT) :- T \= tok(p, '{', _), dr_knr_decl(Ts, N, LT).
dr_knr_proto(F, L, Fn, I, LT) :- dr_tok_file(F, Ts), append(_, [tok(id, Fn, L1), tok(p, '(', _)|R], Ts), L1 >= L, dr_io_close(R, 0, ')', Rest), append(In, Rest, R), dr_ar_parts(In, 0, [], Ps), nth1(I, Ps, P), last(P, tok(_, _, LT)), !.
%% ... the K-th call of the name in the statement, none of its arguments' own
dr_nd_place(F, L, id(N), LT) :- dr_vp_tokens(F, L, Xs), dr_nd_calls(Xs, N, LTs), LTs \== [], dr_vl_next(F, L, nd(N), K), nth1(K, LTs, LT).
dr_nd_calls([], _, []).
dr_nd_calls([tok(id, N, LT)|Ts], N, [LT|LTs]) :- !, ( Ts = [tok(p, '(', _)|R0] -> dr_nd_past(R0, 0, R) ; R = Ts ), dr_nd_calls(R, N, LTs).
dr_nd_calls([_|Ts], N, LTs) :- dr_nd_calls(Ts, N, LTs).
dr_nd_past([], _, []).
dr_nd_past([tok(p, ')', _)|Ts], 0, Ts) :- !.
dr_nd_past([T|Ts], D, R) :- ( T = tok(p, '(', _) -> D1 is D + 1 ; T = tok(p, ')', _) -> D1 is D - 1 ; D1 = D ), dr_nd_past(Ts, D1, R).
dr_comma_place(F, L, Tok, W, LT) :- dr_vp_tokens(F, L, Xs), findall(P, ( dr_comma_left(Xs, [], [none], none, A), dr_left_loc(Tok, A, P) ), Ps), Ps \== [], dr_vl_next(F, L, cl(Tok, W), K), nth1(K, Ps, LT).
%% each comma operator's left operand: in parentheses that are no call's, or in a statement that no word begins
dr_comma_left([T|Ts], Pre, St, Prev, A) :-
    (   T = tok(p, ',', _), St = [C|_], memberchk(C, [group, none]), dr_op_left(Pre, 1, 0, [], A0), A0 \== [], \+ ( C == none, A0 = [tok(kw, _, _)|_] ), A = A0
    ;   ( T = tok(p, X, _), memberchk(X, ['(', '[', '{']) -> ( X == '(', dr_vp_operand_end(Prev) -> C1 = call ; X == '{', \+ Prev = tok(p, ')', _), Prev \== none -> C1 = list ; X == '{' -> C1 = none ; C1 = group ), St1 = [C1|St]
        ; T = tok(p, X, _), memberchk(X, [')', ']', '}']), St = [_, S0|S1] -> St1 = [S0|S1] ; St1 = St ),
        dr_comma_left(Ts, [T|Pre], St1, T, A) ).
dr_left_loc(Tok, A0, LT) :- dr_vp_bare(A0, A), dr_left_loc_(Tok, A, LT).
dr_left_loc_(p('['), [tok(id, _, LT)|A], LT) :- !, last(A, tok(p, ']', _)).
dr_left_loc_(p(Op), A, LT) :- !, dr_vp_top(A, Op0, LT), Op0 == Op.
dr_left_loc_(u(C), [tok(p, C0, LT)|_], LT) :- !, C0 == C.
dr_left_loc_(lit(V), [tok(_, X, LT)], LT) :- !, number(X), X =:= V.
dr_left_loc_(lit, [tok(K, _, LT)|_], LT) :- !, memberchk(K, [str, wstr, u8str, u16str, u32str, chr, int, float]).
dr_left_loc_(id(N), A, LT) :- \+ dr_vp_top(A, _, _), ( A = [tok(id, M, LT)] -> M == N ; A = [tok(id, M0, LT), tok(p, '(', _)|_], M0 == N -> true ; append(_, [tok(id, M1, LT)], A), M1 == N ).
%% ... a brace's tokens that hold one item, no list and no designator
dr_brace_one(Ts) :- dr_ex_items(Ts, 0, [], [], [[tok(K, X, _)|_]]), \+ ( K == p, memberchk(X, ['{', '.', '[']) ).
%% each binary operator of the tokens, o(Op, LineTerm, LeftTokens, RightTokens), on backtracking: its operands' tokens to the
%% first operator that binds less, a comma, a `;' or the bracket that holds them
dr_op_all([T|Ts], Pre, Prev, O) :- T = tok(p, X, LT), X \== ',', dr_vp_operand_end(Prev), dr_vp_prec(X, P), dr_op_left(Pre, P, 0, [], A), dr_op_right(Ts, T, P, 0, B), O = o(X, LT, A, B).
dr_op_all([T|Ts], Pre, _, O) :- dr_op_all(Ts, [T|Pre], T, O).
dr_op_left([], _, _, A, A).
dr_op_left([T|Pre], P, D, Acc, A) :-
    (   T = tok(p, X, _), memberchk(X, [')', ']', '}']) -> D1 is D + 1, dr_op_left(Pre, P, D1, [T|Acc], A)
    ;   T = tok(p, X, _), memberchk(X, ['(', '[', '{']) -> ( D =:= 0 -> A = Acc ; D1 is D - 1, dr_op_left(Pre, P, D1, [T|Acc], A) )
    ;   D =:= 0, dr_op_ends(T, Pre, P, left) -> A = Acc
    ;   dr_op_left(Pre, P, D, [T|Acc], A) ).
dr_op_right([], _, _, _, []).
dr_op_right([T|Ts], Prev, P, D, B) :-
    (   T = tok(p, X, _), memberchk(X, [')', ']', '}']), D =:= 0 -> B = []
    ;   D =:= 0, dr_op_ends(T, [Prev], P, right) -> B = []
    ;   B = [T|B1], dr_tok_depth(T, D, D1), dr_op_right(Ts, T, P, D1, B1) ).
dr_op_ends(tok(kw, return, _), _, _, _) :- !.
dr_op_ends(tok(p, X, _), Pre, P, Side) :- ( memberchk(X, [';', ':']) -> true ; Pre = [Prev|_], dr_vp_operand_end(Prev), dr_vp_prec(X, Q), ( Side == left -> Q < P ; P =:= 2 -> Q < P ; Q =< P ) ).
%% A CONVERSION'S VALUE THAT A MACRO OF THE FILE WRITES (1.6.121; clang's caret of -Wconstant-conversion, -Wliteral-conversion and
%% an initializer's bit-field word is the value's, and DiagnosticRenderer notes each macro of its expansion): `char d = BIG;',
%% `return BIG;', `f(BIG);', `a = (BIG);' and `{ BIG }' over `#define BIG 300' say `note: expanded from macro 'BIG'' at the
%% #define's line; `#define BIG2 BIG' notes BIG2, then BIG. The value is an object-like macro alone at the line's value place
%% -- after `=', `{', `,', `return' or a call's `(', before `;', `,', `}' or `)' --, of the value the word names where the line
%% has two; a macro of a header's, `INT_MAX', says none, as its <built-in> line is clang's own. An assignment's bit-field word,
%% at(N), is the `=''s
dr_valued(const_conv(_, _, V, _, _), V).
dr_valued(int_fp_conv(_, _, V, _), V).
dr_valued(lit_conv(_, _, V, _), V).
dr_valued(bitfield_trunc(_, V, _, Nm), V) :- \+ Nm = at(_).
dr_valued(bitfield_one(_, V, _, Nm), V) :- \+ Nm = at(_).
dr_valued(bfi(X), V) :- dr_valued(X, V).
%% ... A VALUE THAT A FUNCTION-LIKE MACRO'S CALL HOLDS (1.6.196; clang's emitMacroExpansions): `W(char d = BAD;)' says BAD's and W's, `MK(g, 300)' MK's,
%% `W(char h = ID(300);)' ID's and W's -- the bodies', the outer first, then the arguments', the inner first --, and `W(char c = 300;)'
%% none, since the token before the value stands in the same argument
dr_value_mnote(F, L, V, N) :- integer(L), dr_tok_file(F, Ts), dr_value_fn_macro(Ts, L), catch(dr_xtok_file(F, Xs, _), _, fail), findall(P-LT, dr_value_at(Xs, L, V, P, LT), PLs), PLs \== [], !,
    ( PLs = [_, _|_] -> dr_vl_next(F, L, mv(V), K), ( nth1(K, PLs, PL) -> true ; last(PLs, PL) ) ; PLs = [PL] ), PL = P0-LT0, dr_line_norm(LT0, T), dr_line_levels(T, Ls), dr_line_norm(P0, PT), dr_line_levels(PT, PLs1), Ls \== PLs1, Ls \== [],
    findall(l(b, M, BL), member(l(b, M, BL), Ls), Bs), findall(l(a, M, BL), member(l(a, M, BL), Ls), As), append(Bs, As, Os), findall(X, ( member(l(_, M, BL), Os), dr_macro_note(M, BL, N0), member(X, N0) ), N).
dr_value_mnote(F, L, V, N) :- integer(L), dr_tok_file(F, Ts), \+ dr_value_fn_macro(Ts, L), findall(M, dr_value_macro(Ts, L, M), Ms), Ms \== [],
    ( Ms = [M] -> \+ catch(dr_macro_other_value(M, V), _, fail) ; findall(M1, ( member(M1, Ms), catch(dr_macro_value(M1, V), _, fail) ), Vs), Vs = [M0|_], ( Vs = [_, _|_] -> dr_vl_next(F, L, mv(V), K), ( nth1(K, Vs, M) -> true ; last(Vs, M) ) ; M = M0 ) ),   % the line's K-th word of the value is its K-th macro of it (1.6.179: three on a line each said the first's)
    dr_macro_chain(F, M, N), !.
dr_value_fn_macro(Ts, L) :- append(_, [tok(id, M, L0), tok(p, '(', _)|_], Ts), L0 == L, catch(dr_macro_body(M, Ps, _), _, fail), is_list(Ps), !.
dr_value_at(Xs, L, V, P, LT) :- append(_, [tok(_, _, P), T|_], Xs), arg(3, T, LT), \+ integer(LT), dr_line_file(LT, L), dr_value_xtok(T, V).
dr_value_xtok(tok(K, X, _), V) :- memberchk(K, [int, uint, long, ulong, llong, ullong, float, double]), dr_tok_same_val(X, V).
%% the macros that wrote a token of the statement at a line, clang's `expanded from macro' of each, outer first
dr_body_notes(F, L, K, V, Ns) :- dr_xwindow(F, L, Xs, _), member(tok(K, V, LT), Xs), \+ integer(LT), dr_line_file(LT, L), !, dr_line_notes(LT, Ns), Ns \== [].
dr_value_macro(Ts, L, M) :- append(Pre, [tok(id, M, L0)|Post], Ts), L0 == L, reverse(Pre, R), dr_value_open(R, 0, R1), dr_value_before(R1), dr_value_after(Post), catch(pp_macro(M, obj, _), _, fail).
dr_value_open([tok(p, '(', _)|R], K, R1) :- !, K1 is K + 1, dr_value_open(R, K1, R1).
dr_value_open(R, K, k(K, R)).
dr_value_before(k(_, [tok(p, P, _)|_])) :- memberchk(P, ['=', '{', ',']), !.
dr_value_before(k(_, [tok(kw, return, _)|_])) :- !.
dr_value_before(k(K, [tok(id, _, _)|_])) :- K > 0.   % a call's argument (1.6.196)
dr_value_after([tok(p, ')', _)|R]) :- !, dr_value_after(R).
dr_value_after([tok(p, P, _)|_]) :- memberchk(P, [';', ',', '}']).
dr_macro_value(M, V) :- dr_macro_number(M, X), ( number(V) -> V0 = V ; atom(V), atom_number(V, V0) ), X =:= V0.
dr_macro_number(M, X) :- dr_macro_eval(M, X), number(X).
dr_macro_eval(M, X) :- pp_macro(M, obj, Body), dr_toks_eval(Body, X).
dr_toks_eval(Ts, X) :- pp_expand_all(Ts, T2), pp_normalize(T2, T4), phrase(ccl_cond_expr(E), T4, []), ccl_const_eval(E, X).
%% THE NOTE IS THE MACRO'S THAT WRITES THAT VALUE (1.6.167): since a header's macro has its place (dr_obj_define_at/4), the one
%% macro at a value place of the line is no longer the file's own alone, and `struct B g = { true, 1, 1 };' said `expanded
%% from macro 'true'' of the word of its third item, a plain 1. The line's one macro writes no note of a word whose value is
%% another whole number -- `char c[2] = { EOF, 300 };' --, and an initializer's bit-field word is its item's: the macro is the
%% item's first token, as clang's place is the item's start -- `{ (ONE), 0, 1 }' says none
dr_macro_other_value(M, V) :- dr_macro_number(M, X), integer(X), dr_value_num(V, V0), integer(V0), X =\= V0.
dr_macro_other_value(M, V) :- dr_macro_eval(M, big(A)), ( integer(V) -> true ; atom(V), V \== A ).   % a value past 2^59 by its text, `__LONG_MAX__' (1.6.180)
dr_item_other(X, F, L, N) :- dr_bf_item(X, Nm), ( N = [n(_, _, M)|_] -> true ; N = n(_, _, M) ), dr_tok_file(F, Ts), ( dr_item_nth(Ts, F, L, Nm, X, It) -> true ; dr_item_start(Ts, L, Nm, It) ), \+ It = [tok(id, M, _)|_].
%% ... where the line has two designators of the member, the word's own (1.6.196): the K-th of those that write the word's value
dr_item_nth(Ts, F, L, item(N, _), X, It) :- atom(N), dr_valued(X, V), findall(R, ( append(_, [tok(p, '.', _), tok(id, N, L0), tok(p, '=', _)|R], Ts), L0 == L ), Rs), Rs = [_, _|_],
    include(dr_item_of_value(V), Rs, Is), Is \== [], dr_vl_next(F, L, bfi(N, V), K), ( nth1(K, Is, It) -> true ; last(Is, It) ).
dr_item_of_value(V, [tok(_, X, _)|_]) :- number(X), !, X =:= V.
dr_item_of_value(V, [tok(id, M, _)|_]) :- catch(dr_macro_value(M, V), _, fail).
dr_bf_item(bitfield_one(_, _, _, Nm), Nm) :- Nm = item(_, _).
dr_bf_item(bitfield_trunc(_, _, _, Nm), Nm) :- Nm = item(_, _).
dr_bf_item(bfi(X), Nm) :- dr_bf_item(X, Nm).
%% an item's tokens from its start: a designator names it, or its place among the items of the line's brace (dr_true_at/3)
dr_item_start(Ts, L, item(N, _), R) :- atom(N), append(_, [tok(p, '.', _), tok(id, N, L0), tok(p, '=', _)|R], Ts), L0 == L, !.
dr_item_start(Ts, L, item(_, I), It) :- integer(I), append(_, [tok(p, '{', L0)|R], Ts), L0 == L, dr_brace_items(R, 0, [], Items), nth0(I, Items, It), !.
dr_macro_chain(F, M, N) :- dr_obj_define_at(F, M, DF, DL),
    ( catch(pp_macro(M, obj, [tok(id, M2, _)]), _, fail), dr_macro_chain(F, M2, N2) -> ( is_list(N2) -> N = [n(DF, DL, M)|N2] ; N = [n(DF, DL, M), N2] ) ; N = n(DF, DL, M) ).
%% an object-like macro's #define: the file's own line, else the place that the run or a header's table kept (1.6.167,
%% pp_macro_place/3) -- a macro of the program's own header, `./hv.h:1: note: expanded from macro 'HVAL'', and a library
%% header's, `/usr/include/stdio.h:100: note: expanded from macro 'BUFSIZ'', each said no note
dr_obj_define_at(F, M, DF, DL) :- ( catch(dr_obj_define_line(F, M, DL0), _, fail) -> DF = F, DL = DL0 ; catch(pp_macro_place(M, DF, DL), _, fail), atom(DF), integer(DL) -> true
    ; catch(pp_compiler_defined(M), _, fail), catch(pp_predef_line(M, DL), _, fail), DF = '<built-in>' ).   % A PREDEFINED ONE (1.6.179): its line of clang's `<built-in>' buffer, `<built-in>:60: note: expanded from macro '__INT_MAX__'' (pp_predef_line/2)
%% C: STDBOOL'S `TRUE' FOR A ONE-BIT FIELD SAYS NOTHING (1.6.121; clang's AnalyzeBitFieldAssignment: a value 1 for a one-bit
%% field, not in C++, whose first token is in a system header's macro, written `true' where the file expands it -- isInSystemMacro
%% and findMacroSpelling): `b.one = true;', `b.one = (true);', `b.one = true + 0;', `.one = true' and `{ true }' are quiet;
%% `b.one = 0 + true;', `b.one = 1 ? true : 0;' and a macro of the program's own over `true', `#define T true', keep the word.
%% The member's name, at(N) for an assignment and item(N, I) for an initializer's I-th item, finds the value on the warning's
%% line; `true' is a macro (C23's keyword is a bool, which no field truncates), and the program's file does not define it
dr_bf_true(bitfield_one(_, V, _, Nm), Nm) :- V == 1, Nm \== none, \+ ccl_lang(cpp).
dr_bf_true(bfi(X), Nm) :- dr_bf_true(X, Nm).
dr_true_start(F, L, Nm) :- integer(L), catch(pp_macro(true, obj, _), _, fail), \+ catch(dr_obj_define_line(F, true, _), _, fail), dr_tok_file(F, Ts), dr_true_at(Ts, L, Nm), !.
dr_true_at(Ts, L, at(N)) :- append(_, [tok(id, N, L0), tok(p, '=', _)|R], Ts), L0 == L, dr_true_first(R), !.
dr_true_at(Ts, L, item(N, _)) :- append(_, [tok(p, '.', _), tok(id, N, L0), tok(p, '=', _)|R], Ts), L0 == L, !, dr_true_first(R).   % a designator names it
dr_true_at(Ts, L, item(_, I)) :- integer(I), append(_, [tok(p, '{', L0)|R], Ts), L0 == L, dr_brace_items(R, 0, [], Items), nth0(I, Items, It), dr_true_first(It), !.
%% THE ITEM OF A BIT-FIELD IN ITS STATEMENT'S BRACES (1.6.196; C17 6.7.9/17): each brace of the statement gives its items their members, a designator
%% `.two = 1' its own and the next item the member after it, and the item of the member N, its I-th, is the word's place and what `true' is asked of.
%% The brace's I-th item was taken, so `{ .two = 1, true }' said two words for clang's one, and none stood at an item of a later line. Where the
%% statement has several such items that are not alike, the older places stand. The K-th word of the value V on a line of several such statements is the K-th
%% one's (1.6.214): `struct T c = { .two = 300 }; struct T d = { .two = M };' said both at the first, with no note of M
dr_bf_place(F, L, N, I, Ns, V, It) :- integer(L), dr_tok_file(F, Ts), dr_bf_from(Ts, L, Ts1), findall(X, ( dr_bf_statement(Ts1, L, Ss), dr_bf_stated(Ss, N, I, Ns, X), \+ dr_bf_other_value(X, V) ), Its),
    (   Its = [_, _|_], \+ ( member(X, Its), \+ dr_bf_valued(X, _) ) -> dr_vl_next(F, L, bfp(N, V), K), ( nth1(K, Its, It) -> true ; last(Its, It) )
    ;   Its = [It|_], dr_first_line(It, L1), \+ ( member(X, Its), ( X == It -> fail ; \+ dr_alike(X, It, L1) ) ) ).
dr_bf_stated(Ss, N, I, Ns, X) :- append(_, [tok(p, '{', _)|R], Ss), dr_bf_closed(R, 0), dr_brace_items(R, 0, [], Is), \+ member([tok(p, '[', _)|_], Is), dr_bf_member(Is, 0, Ns, N, I, X), \+ X = [tok(p, '{', _)|_].
dr_bf_other_value(X, V) :- number(V), dr_bf_valued(X, Y), Y =\= V.
dr_bf_valued(X, V) :- catch(dr_toks_eval(X, V), _, fail), number(V).
dr_alike([tok(K, V, L)|_], [tok(K, V, _)|_], L).
dr_bf_from([tok(K, V, L0)|Ts], L, Ts1) :- ( integer(L0), L0 >= L -> Ts1 = [tok(K, V, L0)|Ts] ; dr_bf_from(Ts, L, Ts1) ).
%% the statements of the line, each to its `;', and a brace that the statement closes
dr_bf_closed([T|Ts], D) :- ( D == 0, T = tok(p, '}', _) -> true ; dr_tok_depth(T, D, D1), dr_bf_closed(Ts, D1) ).
dr_bf_statement(Ts, L, Ss) :- append(Ss0, [tok(p, ';', _)|R0], Ts), !, ( Ss = Ss0 ; R0 = [tok(_, _, L1)|_], L1 == L, dr_bf_statement(R0, L, Ss) ).
dr_bf_member([It0|Is], K, Ns, N, I, X) :-
    ( It0 = [tok(p, '.', _), tok(id, M, _)|R0] -> nth0(K1, Ns, M), ( R0 = [tok(p, '=', _)|It] -> true ; It = [tok(p, '{', 0)] ) ; K1 = K, It = It0 ), !,
    ( K1 =:= I, It = [_|_], X = It ; K2 is K1 + 1, dr_bf_member(Is, K2, Ns, N, I, X) ).
dr_first_line([tok(_, _, L)|_], L) :- integer(L).
dr_true_first([tok(p, '(', _)|R]) :- !, dr_true_first(R).
dr_true_first([tok(id, true, _)|_]).
%% a brace's items at its top, to its `}'
dr_brace_items([], _, Cur, [It]) :- reverse(Cur, It).
dr_brace_items([tok(p, '}', _)|_], 0, Cur, [It]) :- !, reverse(Cur, It).
dr_brace_items([tok(p, ',', _)|Ts], 0, Cur, [It|Its]) :- !, reverse(Cur, It), dr_brace_items(Ts, 0, [], Its).
dr_brace_items([T|Ts], D, Cur, Its) :- dr_tok_depth(T, D, D1), dr_brace_items(Ts, D1, [T|Cur], Its).
%% ... an instance's first word's notes of what asked it
%% ... under a word whose stack is not the last word's (1.6.196; Sema's LastEmittedCodeSynthesisContextDepth): the marks nest, an
%% instance's lambda within it
dr_inst_say(F0) :- ( nb_current('$dr_inst', [Ns|_]) -> true ; Ns = [] ), ( nb_current('$dr_inst_last', Ns0) -> true ; Ns0 = [] ), Ns \== Ns0, nb_setval('$dr_inst_last', Ns), !,
    forall(( member(n(L0, T, N, K), Ns), ( ccl_line_plain(L0, F, L) -> true ; L = L0, ( nb_current('$ccl_src_file', F) -> true ; F = F0 ) ) ), ( T == sub -> dr_note_line(F, L, ['while substituting into a lambda expression here']) ; ( ( N \== none, catch(dr_inst_line(F, L, N, K, L1), _, fail) -> true ; L1 = L ), dr_note_line(F, L1, ['in instantiation of ', T, ' requested here']) ) )).
dr_inst_say(_).
dr_inst_line(F, L, N, K, L1) :- dr_vp_tokens(F, L, Xs), findall(LT, member(tok(id, N, LT), Xs), LTs), length(LTs, C), C > 0, I is min(K, C), nth1(I, LTs, LT), dr_line_file(LT, L1).
dr_mnote_say :- ( nb_current('$dr_mnote', N) -> dr_mnote_one(N) ; true ).
%% the note of a macro whose body wrote a format's or a size's call is that warning's alone (dr_token_line/4, 1.6.167)
dr_fmt_macro_done :- ( nb_current('$dr_fmt_macro', yes) -> nb_setval('$dr_mnote', none), nb_setval('$dr_fmt_macro', no) ; true ).
dr_mnote_one(n(F, DL, M)) :- !, write(F), write(':'), write(DL), write(': note: expanded from macro \''), write(M), write('\''), nl.
dr_mnote_one(t(F, L, T)) :- !, dr_place(F, L), write(': note: '), write(T), nl.   % a word's own note at another place (1.6.169)
dr_mnote_one(Ns) :- is_list(Ns), !, forall(member(N, Ns), dr_mnote_one(N)).   % a macro's in a macro's, outer first (1.6.117)
dr_mnote_one(_).
%% A COMPARISON IN PARENTHESES AT A STATEMENT'S TOP (1.6.112; clang's DiagnoseUnusedComparison takes the comparison itself, never a
%% group): `(x == 1);' and `((x != 2));' are `expression result unused [-Wunused-value]', `(x == 1), g();' `left operand of
%% comma operator has no effect', each with no note and where a path reaches it, as the value's words are. The read keeps no
%% group, so the lowering gives both candidates, each in its place among the others (ir_paren_pair/2), and the file's tokens
%% choose: a group at a statement's start on the warning's line, a comparison in it, `;' or `,' after it. Each took the
%% comparison's words
dr_paren_cmp(F, L, W) :- dr_tok_file(F, Ts), append(Pre, [tok(p, '(', L)|Rest], Ts), dr_paren_stmt_start(Pre), dr_group(Rest, 0, [], In, _, After),
    member(tok(p, Op, _), In), memberchk(Op, ['==', '!=', '<', '>', '<=', '>=']), ( W == unused_value -> After = [tok(p, ';', _)|_] ; W == comma_left -> After = [tok(p, ',', _)|_] ), !.
dr_paren_cmp(F, L, W) :- dr_tok_file(F, Ts), append(Pre, [tok(id, M, L), tok(p, '(', _)|Rest], Ts), dr_paren_stmt_start(Pre),   % ... AND A FUNCTION-LIKE MACRO'S ARGUMENT
    catch(pp_macro(M, Ps, Body), _, fail), is_list(Ps), dr_group(Rest, 0, [], In, _, After),   % that its body puts in parentheses (1.6.115): `CHECK(x == 1);' over `#define CHECK(e) (e)'
    member(tok(p, Op, _), In), memberchk(Op, ['==', '!=', '<', '>', '<=', '>=']), ( W == unused_value -> After = [tok(p, ';', _)|_] ; W == comma_left -> After = [tok(p, ',', _)|_] ),
    append(_, [tok(p, '(', _), tok(_, P, _), tok(p, ')', _)|_], Body), memberchk(P, Ps), !.
%% ... AND TWO COMPARISON STATEMENTS ON ONE LINE (1.6.116): the K-th pair of the line, each half counted in its order (dr_pc_next/4),
%% is the K-th statement of the line whose top is a comparison -- a group that the statement is, or one with no `=' and no `,' at
%% its top --, in parentheses where the group is the statement; `(x == 1); x == 2;' took the group's words for both
dr_pc_next(F, L, Half, K) :- integer(L), ( nb_current('$dr_pc_seen', S0) -> true ; S0 = [] ), Key = k(F, L, Half),
    ( select(Key-K0, S0, S1) -> K is K0 + 1 ; K = 1, S1 = S0 ), nb_setval('$dr_pc_seen', [Key-K|S1]).
dr_paren_cmp_k(F, L, K, Paren) :- dr_tok_file(F, Ts), findall(P, dr_cmp_stmt_at(Ts, L, P), Ps), nth1(K, Ps, Paren).
dr_cmp_stmt_at(Ts, L, Paren) :- append(Pre, [T|Rest], Ts), arg(3, T, L0), L0 == L, \+ last(Pre, tok(p, '(', _)), dr_paren_stmt_start(Pre), \+ dr_in_head(Pre), dr_stmt_toks([T|Rest], 0, St),   % no group's inside, no head's part (1.6.119)
    (   T = tok(p, '(', _), dr_group(Rest, 0, [], In, _, [A|_]), \+ In = [tok(p, '{', _)|_], ( A = tok(p, X, _) -> memberchk(X, [';', '{', '}', ')', ']']) ; true ) -> once(( member(tok(p, Op, _), In), memberchk(Op, ['==', '!=', '<', '>', '<=', '>=']) )), Paren = yes
    ;   dr_top_toks(St, 0, Top), once(( member(tok(p, Op, _), Top), memberchk(Op, ['==', '!=', '<', '>', '<=', '>=']) )), \+ ( member(tok(p, Q, _), Top), memberchk(Q, ['=', ',', '+=', '-=', '*=', '/=', '%=', '&=', '|=', '^=', '<<=', '>>=']) ), Paren = no ).
%% ... a for's clauses are no statement (1.6.119): the nearest bracket that the tokens before leave open is a head's `('
dr_in_head(Pre) :- reverse(Pre, R), dr_open_back(R, 0, '(', [tok(kw, K, _)|_]), memberchk(K, [for, if, while, switch]), !.
dr_open_back([tok(p, P, _)|R], D, O, B) :- memberchk(P, ['(', '[', '{']), !, ( D =:= 0 -> O = P, B = R ; D1 is D - 1, dr_open_back(R, D1, O, B) ).
dr_open_back([tok(p, P, _)|R], D, O, B) :- memberchk(P, [')', ']', '}']), !, D1 is D + 1, dr_open_back(R, D1, O, B).
dr_open_back([_|R], D, O, B) :- dr_open_back(R, D, O, B).
dr_stmt_toks([], _, []).
dr_stmt_toks([tok(p, ';', _)|_], 0, []) :- !.
dr_stmt_toks([T|Ts], D, [T|Us]) :- dr_tok_depth(T, D, D1), dr_stmt_toks(Ts, D1, Us).
dr_top_toks([], _, []).
dr_top_toks([T|Ts], D, Us) :- dr_tok_depth(T, D, D1), ( D =:= 0, D1 =:= 0 -> Us = [T|Us1] ; Us = Us1 ), dr_top_toks(Ts, D1, Us1).
dr_paren_stmt_start([]) :- !.
dr_paren_stmt_start(Pre) :- last(Pre, T), ( T = tok(p, P, _), memberchk(P, [';', '{', '}', '(']) ; T = tok(kw, K, _), memberchk(K, [else, do]) ), !.   % ... and inside a group, a comma's left operand (1.6.114): `((x == 1), g());'
dr_paren_stmt_start(Pre) :- reverse(Pre, [tok(p, ')', _)|R]), dr_head_open(R, 0, [tok(kw, K, _)|_]), memberchk(K, [if, while, for]), !.   % ... AFTER AN IF'S, A WHILE'S OR A FOR'S HEAD (1.6.114)
dr_paren_stmt_start(Pre) :- reverse(Pre, [tok(p, ':', _)|R]), ( R = [tok(id, _, _)|R2], reverse(R2, Pre2), dr_paren_stmt_start(Pre2) -> true ; dr_case_head(R) ), !.   % ... after a label, a case and a default (1.6.114)
%% the tokens before a head's `(', read backwards from its `)' (dr_paren_stmt_start/1), and a case's or a default's words back to its statement's start
dr_head_open([tok(p, '(', _)|R], 0, R) :- !.
dr_head_open([tok(p, P, _)|R], D, Out) :- memberchk(P, ['(', '[', '{']), !, D1 is D - 1, dr_head_open(R, D1, Out).
dr_head_open([tok(p, P, _)|R], D, Out) :- memberchk(P, [')', ']', '}']), !, D1 is D + 1, dr_head_open(R, D1, Out).
dr_head_open([_|R], D, Out) :- dr_head_open(R, D, Out).
dr_case_head([tok(kw, K, _)|_]) :- memberchk(K, [case, default]), !.
dr_case_head([tok(p, P, _)|_]) :- memberchk(P, [';', '{', '}', '?']), !, fail.
dr_case_head([_|R]) :- dr_case_head(R).
%% the line of the `}' that closes the body begun at or after line L0 of F: the file's tokens from that line, the braces counted
dr_close_line(F, L0, L) :- dr_raw_tokens(F, Ts0), exclude(dr_lex_directive, Ts0, Ts), append(_, [tok(p, '{', L1)|Rest], Ts), integer(L1), L1 >= L0, !, dr_close_from(Rest, 1, L).
dr_close_from([tok(p, '{', _)|Ts], D, L) :- !, D1 is D + 1, dr_close_from(Ts, D1, L).
dr_close_from([tok(p, '}', L1)|Ts], D, L) :- !, ( D =:= 1 -> L = L1 ; D1 is D - 1, dr_close_from(Ts, D1, L) ).
dr_close_from([_|Ts], D, L) :- dr_close_from(Ts, D, L).
dr_ir_warning(F, Last, What, L) :- dr_token_checked(What), !, ( catch(dr_token_line(What, F, L, L1), _, fail) -> dr_ir_warning(F, Last, checked(What), L1), dr_fmt_macro_done ; true ).   % confirmed by the file's tokens (1.6.107)
dr_ir_warning(F, Last, What, L) :- nb_setval('$dr_word_at', at(F, L)), once(dr_warn_words(What, _, Fl)), dr_warn_off(Fl), !, ( F == Last -> true ; nb_setval('$dr_chain_owed', F) ).   % a warning turned off, with its notes (1.6.119): a header's chain is owed to the next one said
dr_ir_warning(_, _, noplace(M, Fl), _) :- !, dr_warn_level(Fl, K, Fl1), write(K), write(': '), write(M), write(Fl1), nl.   % a word that clang says with no place (1.6.196, dr_ign_words/3)
dr_ir_warning(F, Last, What, L) :- dr_warn_words(What, M0, Fl), dr_aka_close(M0, M1), dr_bool_named(F, What, L, M1, M),   % a typedef's (aka ...) closed (1.6.105)
    ( ( F == Last ; nb_current('$dr_note_file', NF0), NF0 == F ), \+ nb_current('$dr_chain_owed', F) -> true ; dr_included_from(F), nb_setval('$dr_chain_owed', none) ), nb_setval('$dr_note_file', none), dr_warn_level(Fl, K, Fl1),   % a note's file is the last place said, as clang's (1.6.159): a word after a note in its header says no chain again   % a warning or, by -Werror, an error (1.6.120)
    dr_place(F, L), write(': '), write(K), write(': '), write(M), write(Fl1), nl, dr_mnote_say, dr_inst_say(F), dr_warn_note(What, F, L).
%% THE NAME OF C'S _Bool AT A WORD'S PLACE (1.6.196; clang's Sema::getPrintingPolicy asks the macro `bool' as it says a word): `bool'
%% where the macro is one token, `_Bool', there and `_Bool' where it is not. The lowering spells the type by the macro's state at
%% the file's end (ck_c_spec_text/2), so `#define bool _Bool' or `#undef bool' after the word gave it the later name. The file's own
%% directives of the name before the place say it (dr_file_defs/3), the place where clang says the word: a word that Sema holds
%% to the body's end has read the token after the body, and a directive before that token (dr_emit_key/3)
dr_bool_named(F, What, L, M0, M) :- ccl_lang(c), atom(M0), integer(L), atom(F), ( sub_atom(M0, _, _, _, '_Bool') -> true ; sub_atom(M0, _, _, _, bool) ), \+ ccl_c23_, \+ sub_atom(M0, 0, _, _, 'use of undeclared identifier'), catch(dr_file_defs(F, bool, Ds), _, fail), Ds \== [], !,   % a name as the program wrote it is no type's (1.6.207)
    ( What \== error, catch(dr_emit_key(F, w(What, none, L), K), _, fail), last(K, At) -> true ; At = L ), dr_bool_state(F, Ds, At, N), ( N == bool -> O = '_Bool' ; O = bool ), dr_word_replaced(M0, O, N, M).
dr_bool_named(_, _, _, M, M).
dr_bool_state(F, Ds, At, N) :- findall(D, ( member(D, Ds), arg(1, D, X), X < At ), Bs),
    (   last(Bs, D1) -> ( D1 = d(DL), nb_setval('$dr_xfile', F), dr_macro_body_line(bool, DL, obj, [tok(_, '_Bool', _)]) -> N = bool ; N = '_Bool' )
    ;   Ds = [u(_)|_] -> N = bool
    ;   N = '_Bool' ).   % before the file's first such line: a library header's, where that line is an #undef
%% a word of a text by another, where it stands alone
dr_word_replaced(T0, O, N, T) :- atomic_list_concat(Ps, O, T0), Ps = [P|Rs], dr_word_joined(Rs, P, O, N, Xs), atomic_list_concat([P|Xs], T).
dr_word_joined([], _, _, _, []).
dr_word_joined([R|Rs], P, O, N, [J, R|Xs]) :- ( dr_ends_id(P, last) -> J = O ; dr_ends_id(R, first) -> J = O ; J = N ), dr_word_joined(Rs, R, O, N, Xs).
dr_ends_id(A, W) :- atom_codes(A, Cs), Cs \== [], ( W == last -> last(Cs, C) ; Cs = [C|_] ), dr_ident_code(C).
dr_warn_note(noproto_decl(note(NL)), F, _) :- !, dr_note_line(F, NL, ['conflicting prototype is here']).
dr_warn_note(held(W, Fl, Ns), F, L) :- !, dr_warn_note(say(W, Fl, Ns), F, L).   % (1.6.214, library(ccl_wextra))
dr_warn_note(held(W, Fl), F, L) :- !, dr_warn_note(say(W, Fl, []), F, L).
dr_warn_note(uend(X), F, L) :- !, dr_warn_note(X, F, L).
dr_warn_note(held(X), F, L) :- !, dr_warn_note(X, F, L).
dr_warn_note(say(_, _, Ns), F, _) :- !, forall(member(Nt, Ns), ( Nt = n(NL, W) -> dr_note_line(F, NL, [W]), ( sub_atom(W, 0, _, _, 'from \'diagnose_if\''), catch(dr_diagif_macro(F, NL, MN), _, fail) -> dr_mnote_one(MN) ; true ) ; Nt = n(NF, NL, W), dr_note_line(NF, NL, [W]) )).   % 1.6.196 (ir_say/2)
dr_warn_note(undeclared_lib(N), F, L) :- !, dr_lib_fn(N, _, H), dr_note_line(F, L, ['include the header <', H, '> or explicitly provide a declaration for \'', N, '\'']).   % 1.6.170
dr_warn_note(knr_promoted(_, _, _, _, _, at(none)), _, _) :- !.
dr_warn_note(knr_promoted(_, _, _, _, _, at(L)), F, _) :- !, dr_note_line(F, L, ['previous declaration is here']).   % 1.6.196
dr_warn_note(lib_redecl(N, W, L), F, _) :- !, dr_note_line(F, L, ['\'', N, '\' is a builtin with type ', W]).   % 1.6.159 (ir_lib_redecl/4)
dr_warn_note(noproto_conflict(_, _, note(NL)), F, _) :- !, dr_note_line(F, NL, ['conflicting prototype is here']).   % 1.6.126 (ir_seen_fn_note/4)
dr_warn_note(unused_cmp(equality, note), F, L) :- !, dr_place(F, L), write(': note: use \'=\' to turn this equality comparison into an assignment'), nl, dr_mnote_say.
dr_warn_note(unused_cmp(inequality, note), F, L) :- !, dr_place(F, L), write(': note: use \'|=\' to turn this inequality comparison into an or-assignment'), nl, dr_mnote_say.
dr_warn_note(W, F, _) :- ( W = index_past(_, _, note(member(Tag, Nm), _)) ; W = index_before(_, note(member(Tag, Nm), _)) ), !,
    ( catch(dr_member_line(F, Tag, Nm, DL), _, fail) -> write(F), write(':'), write(DL), write(': note: array \''), write(Nm), write('\' declared here'), nl ; true ).
dr_warn_note(W, F, _) :- ( W = index_past(_, _, note(Nm, DL)) ; W = index_before(_, note(Nm, DL)) ), !, write(F), write(':'), write(DL), write(': note: array \''), write(Nm), write('\' declared here'), nl.
dr_warn_note(noted(_, param(C, DL, I, PN)), F, _) :- !, ( catch('$ir_hfile'(C, P), _, fail), atom(P) -> PF = P ; PF = F ),
    ( catch(dr_param_line(PF, C, DL, I, PN, PL, PN1), _, fail) -> write(PF), write(':'), write(PL), write(': note: passing argument to parameter '),
      ( PN1 \== none -> write('\''), write(PN1), write('\' ') ; true ), write(here), nl ; true ).
dr_warn_note(noted(_, lib(C, I)), F, L) :- !, ( nb_current('$dr_inc_chains', Cs), member(P-_, Cs), \+ P == F, catch(dr_en_lib(P, C, DL), _, fail) -> dr_warn_note(noted(none, param_in(P, C, DL, I)), F, L) ; true ).   % a library function's parameter, in its header (1.6.196)
dr_warn_note(noted(_, param_in(P, C, DL, I)), F, _) :- !, ( catch(dr_param_line(P, C, DL, I, none, PL, PN), _, fail) -> dr_place(P, PL), write(': note: passing argument to parameter '), ( PN \== none -> write('\''), write(PN), write('\' ') ; true ), write(here), nl, ( P == F -> true ; nb_setval('$dr_chain_owed', F) ) ; true ).   % a library header's function's (1.6.196)
dr_warn_note(logic_const(Op), F, L) :- !, ( Op == '&&' -> B = '&' ; B = '|' ), dr_note_line(F, L, ['use \'', B, '\' for a bitwise operation']), ( Op == '&&' -> dr_note_line(F, L, ['remove constant to silence this warning']) ; true ).
dr_warn_note(null_cmp(function, N, _, _), F, L) :- !, dr_note_line(F, L, ['prefix with the address-of operator to silence this warning']), dr_mnote_say, ( catch(dr_fn_called(N, cmp), _, fail) -> dr_note_line(F, L, ['suffix with parentheses to turn this into a function call']), dr_mnote_say ; true ).
dr_warn_note(ptr_bool(function, N), F, L) :- !, dr_note_line(F, L, ['prefix with the address-of operator to silence this warning']), dr_mnote_say, ( catch(dr_fn_called(N, bool), _, fail) -> dr_note_line(F, L, ['suffix with parentheses to turn this into a function call']), dr_mnote_say ; true ).
dr_warn_note(ppw(_, _, scratch(N)), F, L) :- !, ( catch(dr_word_notes(F, L, '_Pragma', Ns), _, fail) -> nb_setval('$dr_mnote', Ns), dr_mnote_say, nb_setval('$dr_mnote', none) ; true ),   % _Pragma's message (1.6.196, pp_pragma_message/5)
    ( integer(N) -> write('<scratch space>:'), write(N), write(': note: expanded from here'), nl, ( nb_current('$dr_e_lead', last(_)) -> nb_setval('$dr_e_lead', last('<scratch space>')) ; nb_setval('$dr_chain_owed', F) ) ; true ).   % ... whose place is no file's: the next word of a header says its #includes again
dr_warn_note(ppw(_, _, note(NF, NL, NT)), F, _) :- !, dr_note_line(NF, NL, [NT]), ( NF == F -> true ; nb_setval('$dr_chain_owed', F), nb_setval('$dr_note_file', NF) ).   % a macro's earlier definition (1.6.123); a note in another file, and the warning's file owes its chain again, as clang's does
dr_warn_note(ppw(M, Fl, at(_, Nt)), F, L) :- !, ( Nt == none -> true ; dr_warn_note(ppw(M, Fl, Nt), F, L) ).
dr_warn_note(ppw(_, _, notes(Nts)), F, L) :- !, forall(member(t(NF, NL, NT), Nts), dr_warn_note(ppw(none, none, note(NF, NL, NT)), F, L)).   % ... and a macro's call of too many arguments' (1.6.204)
dr_warn_note(abs_unsigned(_, F0), F, L) :- !, dr_note_line(F, L, ['remove the call to \'', F0, '\' since unsigned values cannot be negative']).   % 1.6.123
dr_warn_note(W, F, L) :- ( W = abs_small(_, _, _, Note) ; W = abs_kind(_, _, _, Note) ), !, dr_abs_note(Note, F, L).
dr_warn_note(sizeof_ptr_said(_, Nm, Note), F, _) :- !, dr_decl_note(Note, F, ['pointer \'', Nm, '\' declared here']).
dr_warn_note(sizeof_arr_said(_, _, RTx, _, Nm, Note), F, L) :- !, dr_decl_note(Note, F, ['array \'', Nm, '\' declared here']), dr_note_line(F, L, ['place parentheses around the \'', RTx, '\' expression to silence this warning']).
dr_warn_note(lnot(_, K, _), F, L) :- !, dr_note_line(F, L, ['add parentheses after the \'!\' to evaluate the ', K, ' first']), dr_mnote_say, dr_note_line(F, L, ['add parentheses around left hand side expression to silence this warning']), dr_mnote_say.   % each note with its macro's, where a macro wrote the `!' (1.6.167)
dr_warn_note(sizeof_arr(_, _, param(C, DL, I, PN)), F, _) :- !, ( catch('$ir_hfile'(C, P), _, fail), atom(P) -> PF = P ; PF = F ),
    ( catch(dr_param_line(PF, C, DL, I, PN, PL, _), _, fail) -> dr_note_line(PF, PL, ['declared here']) ; true ).
dr_warn_note(undeclared_fn(N), F, L) :- !, ( catch(dr_typo_call(F, L, N), _, true) -> true ; true ).   % 1.6.196
dr_warn_note(ptr_plus_char(_), F, L) :- !, dr_note_line(F, L, ['use array indexing to silence this warning']), dr_mnote_say.
dr_warn_note(str_plus(_), F, L) :- !, dr_note_line(F, L, ['use array indexing to silence this warning']), dr_mnote_say.
dr_warn_note(deprecated(N, M, X, mac(NF, Note)), F, L) :- !, ( is_list(Note) -> forall(member(Nt, Note), dr_mnote_one(Nt)) ; dr_mnote_one(Note) ), dr_warn_note(deprecated(N, M, X, NF), F, L).   % 1.6.125: a macro's name first (dr_dep_macro/6)
dr_warn_note(deprecated(N, Msg, X, NF), F, _) :- !, ( nonvar(Msg), Msg = una(_) -> Mk = unavailable ; Mk = deprecated ), ( X = at(DL, NN, _) -> true ; DL = X, NN = N ),   % 1.6.124: the attribute's line, in the file that declares the name (dr_deprecated_place/3); 1.6.125: a deprecated enumeration's name under its enumerator's word
    dr_note_line(NF, DL, ['\'', NN, '\' has been explicitly marked ', Mk, ' here']), ( catch(dr_dep_attr_note(F, NF, DL, NN, MNs), _, fail) -> forall(member(MN, MNs), dr_mnote_one(MN)) ; true ), ( NF == F -> true ; nb_setval('$dr_chain_owed', F) ).
dr_warn_note(strncat_size(_, yes), F, L) :- !, dr_note_line(F, L, ['change the argument to be the free space in the destination buffer minus the terminating null byte']).   % 1.6.125
dr_warn_note(reint_base(Dir, _, _, _), F, L) :- !, ( Dir == from -> W = 'use \'static_cast\' to adjust the pointer correctly while upcasting' ; W = 'use \'static_cast\' to adjust the pointer correctly while downcasting' ), dr_note_line(F, L, [W]).
dr_warn_note(memaccess_dyn(_, _, _, _, _, _), F, L) :- !, dr_note_line(F, L, ['explicitly cast the pointer to silence this warning']).
dr_warn_note(memaccess_nontriv(_, _), F, L) :- !, dr_note_line(F, L, ['explicitly cast the pointer to silence this warning']).
dr_warn_note(memaccess_expr(_, _, _, Act), F, L) :- !,   % 1.6.124
    ( Act == length -> T = 'did you mean to provide an explicit length?' ; Act == addressof -> T = 'did you mean to remove the addressof in the argument to \'sizeof\' (and multiply it by the number of elements)?' ; T = 'did you mean to dereference the argument to \'sizeof\' (and multiply it by the number of elements)?' ),
    dr_note_line(F, L, [T]).
dr_warn_note(null_deref, F, L) :- !, dr_note_line(F, L, ['consider using __builtin_trap() or qualifying pointer with \'volatile\'']).   % 1.6.123
dr_warn_note(reorder_at(Prev, _, LN), F, _) :- !, dr_note_line(F, LN, ['previous initialization for field \'', Prev, '\' is here']).
dr_warn_note(unset_field(_, dmi(CL)), F, _) :- !, dr_note_line(F, CL, ['during field initialization in this constructor']).   % (1.6.196)
dr_warn_note(unset_ref(_, dmi(CL)), F, _) :- !, dr_note_line(F, CL, ['during field initialization in this constructor']).
dr_warn_note(reorder_init(Prev, _), F, L) :- !, dr_note_line(F, L, ['previous initialization for field \'', Prev, '\' is here']).   % 1.6.122
dr_warn_note(init_over_at(_, no, LN, NN), F, _) :- !, dr_note_line(F, LN, ['previous initialization is here']), nb_setval('$dr_mnote', NN), dr_mnote_say.   % 1.6.115, ir_io_check/4
dr_warn_note(init_over_at(_, yes, LN, NN), F, _) :- !, dr_note_line(F, LN, ['previous initialization with side effects is here (side effects will not occur at run time)']), nb_setval('$dr_mnote', NN), dr_mnote_say.
dr_warn_note(fold_ub(U), F, L) :- !, dr_ub_words(U, Ws), dr_note_line(F, L, Ws).   % 1.6.196
dr_warn_note(checked(W), F, L) :- !, dr_warn_note(W, F, L).
dr_warn_note(assign_cond(_, _), F, L) :- !, dr_note_line(F, L, ['place parentheses around the assignment to silence this warning']), dr_mnote_say, dr_note_line(F, L, ['use \'==\' to turn this assignment into an equality comparison']), dr_mnote_say.
dr_warn_note(paren_eq(_, _), F, L) :- !, dr_note_line(F, L, ['remove extraneous parentheses around the comparison to silence this warning']), dr_mnote_say, dr_note_line(F, L, ['use \'=\' to turn this equality comparison into an assignment']), dr_mnote_say.
dr_warn_note(empty_body(_, _), F, L) :- !, dr_note_line(F, L, ['put the semicolon on a separate line to silence this warning']).
dr_warn_note(prec_bit(Op, C, _, _), F, L) :- !, dr_note_line(F, L, ['place parentheses around the \'', C, '\' expression to silence this warning']), dr_mnote_say,
    dr_note_line(F, L, ['place parentheses around the ', Op, ' expression to evaluate it first']), dr_mnote_say.
dr_warn_note(prec_in(_, C, _, _), F, L) :- !, dr_warn_note(prec_shift(0, C, 0, 0), F, L).
dr_warn_note(prec_shift(_, C, _, _), F, L) :- !, dr_note_line(F, L, ['place parentheses around the \'', C, '\' expression to silence this warning']), dr_mnote_say.
dr_warn_note(prec_cond(Op, _), F, L) :- !, dr_note_line(F, L, ['place parentheses around the \'', Op, '\' expression to silence this warning']), dr_mnote_say,
    dr_note_line(F, L, ['place parentheses around the \'?:\' expression to evaluate it first']), dr_mnote_say.
dr_warn_note(fmt(C, def(Wh, DL), X), F, L) :- !, write(F), write(':'), write(DL), write(': note: format string is defined here'), nl, dr_warn_note(fmt(C, Wh, X), F, L).   % 1.6.111
dr_warn_note(fmt(_, _, sarr(_, _, _, NF, NL)), _, _) :- !, dr_note_line(NF, NL, ['callee declares array parameter as static here']).   % 1.6.196
dr_warn_note(fmt(_, _, memset0), F, L) :- !, dr_note_line(F, L, ['parenthesize the third argument to silence']), dr_mnote_say.   % 1.6.196
dr_warn_note(fmt(_, _, memcmp_size(N)), F, L) :- !, dr_note_line(F, L, ['did you mean to compare the result of \'', N, '\' instead?']), dr_mnote_say, dr_note_line(F, L, ['explicitly cast the argument to size_t to silence this warning']), dr_mnote_say.
dr_warn_note(const_init_field(_, Tag, M), F, _) :- !, ( catch(dr_member_line(F, Tag, M, DL), _, fail) -> dr_note_line(F, DL, ['member \'', M, '\' declared \'const\' here']) ; true ).   % 1.6.196
dr_warn_note(va_start_promotes(S, param(C, DL, I, PN)), F, _) :- !, ( catch(dr_param_line(F, C, DL, I, PN, PL, _), _, fail) -> dr_note_line(F, PL, ['parameter of type \'', S, '\' is declared here']) ; true ).
dr_warn_note(fmt(_, _, security(printf)), F, L) :- !, dr_place(F, L), write(': note: treat the string as an argument to avoid this'), nl.   % 1.6.109
dr_warn_note(fmt(_, _, length('L', Ch)), F, L) :- memberchk(Ch, `ndiouxXDOU`), !, dr_place(F, L), write(': note: did you mean to use \'ll\'?'), nl.   % 1.6.109; an integer conversion's on a Darwin target (1.6.166)
dr_warn_note(_, _, _).
%% the notes that an error brings (1.6.196): n(Line, Words), and n(decl(N, L), Words) at the declaration of N that stands before line L
dr_eval_notes([], _).
dr_eval_notes([n(L0, Ws)|Ns], F) :- ( L0 = at(HF, HL) -> dr_note_line(HF, HL, Ws) ; integer(L0) -> dr_note_line(F, L0, Ws) ; catch(dr_note_place(L0, F, L1), _, fail) -> dr_note_at_param(Ws, F, L1, L), dr_note_line(F, L, Ws) ; nb_current('$ccl_lfiles', Fs), member(lf(P, _, _, _), Fs), P \== F, catch(dr_note_place(L0, P, L), _, fail) -> dr_note_line(P, L, Ws) ; true ), dr_eval_notes(Ns, F).   % ... in the program's own header
%% ... the note of a parameter at its own line, where it stands below its function's name (1.6.214): `void o(int a,' over `int *b);'
dr_note_at_param(['passing argument to parameter \'', N|_], F, L1, L) :- dr_file_tokens(F, Ts), append(_, [tok(id, N, L2), tok(p, X, _)|_], Ts), integer(L2), L2 >= L1, memberchk(X, [',', ')', '=', '[']), !, L = L2.
dr_note_at_param(_, _, L, L).
dr_note_place(any_decl(N, L1), F, L) :- ( findall(L0, ( catch('$cpp_fn_at'(N, _, _, _, L0), _, fail), L0 =< L1 ), Ls), Ls \== [] -> last(Ls, L) ; dr_file_tokens(F, Ts), memberchk(tok(id, N, L), Ts) ).   % a function's last declaration, any other name's first (1.6.214)
dr_note_place(decl(N, L1), F, L) :- dr_name_decl_line(F, N, L1, L).   % the declaration of a name before a line
dr_note_place(close(L0), F, L) :- dr_close_line(F, L0, L).   % the closing brace of the body that begins at a line or after it
dr_note_place(member(C0, M), F, L) :- dr_class_plain(C0, C), dr_member_line(F, C, M, L).
dr_note_place(class(C0), F, L) :- dr_class_plain(C0, C), dr_file_tokens(F, Ts), append(_, [tok(_, K, _), tok(id, C, L)|Rest], Ts), memberchk(K, [struct, class, union]), dr_class_body_next(Rest), !.
dr_note_place(in(C, L), F, L) :- dr_note_place(class(C), F, _).   % a line of a class that the file itself defines
dr_note_place(fn(N, L), F, L) :- dr_file_tokens(F, Ts), ( memberchk(tok(id, N, L), Ts) -> true ; atomic_list_concat(Ns, '.', N), last(Ns, M), memberchk(tok(id, M, L), Ts) -> true ; sub_atom(N, 0, _, _, 'op.'), memberchk(tok(_, operator, L), Ts) ).   % a namespace's, `n.f', by its own word (1.6.214)
dr_class_plain(C0, C) :- ( catch('$cpp_inst'(C0, inst(C1, _)), _, fail), atom(C1) -> true ; C1 = C0 ), atomic_list_concat(Ps, '.', C1), last(Ps, C).   % the name that the class's own text has
dr_class_body_next([tok(p, P, _)|Ts]) :- ( P == '{' -> true ; P == ':' ; P == '<', append(_, [tok(p, '{', _)|_], Ts) ), !.
dr_class_body_next([tok(_, final, _)|Ts]) :- dr_class_body_next(Ts).
dr_name_decl_line(F, N, L1, L) :- dr_tok_file(F, Ts), findall(L0, ( append(_, [tok(K, P, _), tok(id, N, L0), tok(p, Q, _)|_], Ts), integer(L0), L0 =< L1, memberchk(Q, ['=', ';', ',', '{', '[']), ( K == id -> true ; K == kw -> \+ memberchk(P, [return, case, sizeof, else]) ; memberchk(P, ['*', '&']) ) ), Ls), last(Ls, L).
dr_hint(H, HT) :- memberchk(H-W, [deref-'; dereference with *', addr-'; take the address with &', remove_amp-'; remove &', remove_star-'; remove *']), !, HT = [W].   % clang's words of a conversion's fix
dr_hint(_, []).
%% the line of a tag's first mention in a file's text, clang's `forward declaration of 'struct S'' (1.6.196)
dr_tag_line(F, K, Tag, L) :- dr_tok_file(F, Ts), append(_, [tok(_, K, _), tok(id, Tag, L0)|_], Ts), !, L = L0.
%% the notes of the reader's refusal (1.6.196, ccl_refuse_noted/4), each at its own file and line
dr_refusal_notes(M, H, L) :- dr_offset_text(M), catch(dr_word_notes(H, L, '__builtin_offsetof', Ns), _, fail), forall(member(Nt, Ns), dr_mnote_one(Nt)), fail.   % the macro that writes the offsetof (1.6.214)
dr_refusal_notes(M, _, L) :- nb_current('$ccl_ref_notes', Rs), member(r(M0, _, L1, Ns), Rs), ccl_plain_term(L1, LP), ccl_plain_term(L, LP), dr_same_text(M0, M), !, forall(member(n(NF, NL, Ws), Ns), dr_note_line(NF, NL, Ws)).
dr_refusal_notes(M, H, L) :- sub_atom(M, 0, _, _, 'restrict requires a pointer'), catch(dr_word_notes(H, L, restrict, Ns), _, fail), Ns \== [], !, forall(member(Nt, Ns), dr_mnote_one(Nt)).   % a qualifier that a macro writes (1.6.196)
dr_refusal_notes(_, _, _).
dr_offset_text(M) :- atom(M), member(X, ['no member named ', 'offsetof requires ', 'cannot compute offset of ']), sub_atom(M, 0, _, _, X), !.
%% ... said by the read's notes already (1.6.196): an evaluation's own are the same
dr_ref_noted(M, L) :- nb_current('$ccl_ref_notes', Rs), member(r(M0, _, L1, _), Rs), ccl_plain_term(L1, LP), ccl_plain_term(L, LP), dr_same_text(M0, M), !.
dr_ref_text(case_nonconst_cpp, 'case value is not a constant expression').
dr_ref_text(targ_not_constant, 'non-type template argument is not a constant expression').
%% ... the notes of an undefined step in an evaluation: its own, then each call around it whose arguments the notes can write
dr_eval_notes(U, [at(SL0)|Fs], F, L, [n(F, SL, Nt)|Ns]) :- ( SL0 == 0 -> SL = L ; SL = SL0 ), dr_ub_words(U, Nt),
    findall(n(F, CL, ['in call to ''', Fn, '(', T, ')''']), ( member(fr(CL0, Fn, Ps, As), Fs), ( CL0 == 0 -> CL = L ; CL = CL0 ), catch(dr_eval_args(Ps, As, Ts), _, fail), atomic_list_concat(Ts, ', ', T) ), Ns).
dr_eval_args([], _, []).
dr_eval_args([P|Ps], [A|As], [T|Ts]) :- ( P = param(PT, _) ; P = param(PT, _, _) ), !, ccl_resolve_type(PT, RT), ccl_is_integer(RT), RT = base(_, Ss), \+ memberchk(char, Ss), ( A = int(V) ; A = '$val'(V) ; A = bool(true), V = 1 ; A = bool(false), V = 0 ; A = V ), integer(V), !, ( ccl_is_bool_type(RT) -> ( V =:= 0 -> T = false ; T = true ) ; T = V ), dr_eval_args(Ps, As, Ts).
%% a base as its class's head writes it (1.6.214): with no scope that the class stands in itself, `struct n::RR -> R1 -> B'
dr_base_spelled(X, Y, S) :- dr_class_spelled(Y, YS), dr_after_scope(YS, L), ( L \== YS, sub_atom(YS, 0, B, A, _), atom_length(L, A), !, sub_atom(YS, 0, B, _, Pre), dr_class_spelled(X, XS), sub_atom(XS, 0, _, _, Pre) -> S = L ; S = YS ).
dr_after_scope(A, L) :- ( sub_atom(A, B0, 1, _, '<') -> true ; atom_length(A, B0) ), findall(B, ( sub_atom(A, B, 2, _, '::'), B < B0 ), Bs), ( last(Bs, BL) -> B1 is BL + 2, sub_atom(A, B1, _, 0, L) ; L = A ).
%% WHY A COPY AND A COPY ASSIGNMENT ARE DELETED (1.6.214; Sema::ShouldDeleteSpecialMember), the first base or field that deletes them or a move that the class declares; and of a deleted constructor and operator= called, where each is written deleted
dr_gone_notes(implicit_copy, F, C, Ns) :- !, dr_copy_gone(F, C, copy, Ns).
dr_gone_notes(implicit_assign, F, C, Ns) :- !, dr_copy_gone(F, C, assign, Ns).
dr_gone_notes(ctor, F, C0, [n(L, ['\'', S, '\' has been explicitly marked deleted here'])]) :- ( catch(cpp_rc_bare_class(C0, C1), _, fail) -> C = C1 ; C = C0 ), dr_class_body(F, C, _, N, R), findall(L0, dr_ctor_deleted_at(R, N, L0), [L]), dr_class_spelled(C, S).
dr_copy_words(copy, 'copy constructor', copy_ctor).
dr_copy_words(assign, 'copy assignment operator', copy_assign).
dr_copy_there(copy, C) :- cpp_special_there(C, copy).
dr_copy_there(assign, C) :- cpp_assign_special(C, copy).
dr_copy_gone(F, C, K, [n(L, [Wd, ' is implicitly deleted because \'', S, '\' has a user-declared move ', M])]) :- dr_copy_words(K, Wd, CK), \+ cpp_sdecl(C, CK, _), member(MK-M, [move_ctor-constructor, move_assign-'assignment operator']), cpp_sdecl(C, MK, _), !,
    dr_class_spelled(C, S), dr_special_line(F, C, MK, L).
dr_copy_gone(F, C, K, [n(L, Nt)|Ns]) :- dr_copy_words(K, Wd, _), dr_class_spelled(C, S), atomic_list_concat([Wd, ' of \'', S, '\' is implicitly deleted because '], H), cpp_class_l(C, cls(_, Data, _, _, _)), ( cpp_direct_bases(C, Bs) -> true ; Bs = [] ),
    (   member(B, Bs), atom(B), \+ dr_copy_there(K, B) -> dr_base_spec(F, C, B, L, _), dr_class_spelled(B, BS), Nt = [H, 'base class \'', BS, '\' has a deleted ', Wd], dr_copy_why(F, B, K, Ns)
    ;   member(member(MT, N, _), Data), atom(N), \+ sub_atom(N, 0, 1, _, '$'), dr_copy_part(K, MT, W), !, dr_member_line(F, C, N, L),
        (   W = class(PC) -> Nt = [H, 'field \'', N, '\' has a deleted ', Wd], dr_copy_why(F, PC, K, Ns)
        ;   ir_type_aka(MT, TS), Nt = [H, 'field \'', N, '\' is of ', W, ' type \'', TS, '\''], Ns = [] ) ), !.
dr_copy_part(K, MT, W) :- catch(ccl_resolve_type(MT, R0), _, fail), ( R0 = arr(_, E) -> ccl_resolve_type(E, R) ; R = R0 ),
    ( cpp_class_of_type(R, PC) -> \+ dr_copy_there(K, PC), W = class(PC) ; K == assign, ( R = ref(_, _) ; R = rref(_, _) ) -> W = reference ; K == copy, R = rref(_, _) -> W = 'rvalue reference' ; K == assign, ( R = base(Q, _) ; R = ptr(Q, _) ), memberchk(const, Q) -> W = 'const-qualified' ).
dr_copy_why(F, C, K, Ns) :- dr_copy_words(K, _, CK), ( cpp_sdecl(C, CK, delete) -> ( K == copy -> dr_class_spelled(C, S) ; S = 'operator=' ), ( dr_special_line(F, C, CK, L) -> Ns = [n(L, ['\'', S, '\' has been explicitly marked deleted here'])] ; Ns = [] ) ; dr_copy_gone(F, C, K, Ns) -> true ; Ns = [] ).
%% where a class writes its copy or its move, by the parameter's `&' or `&&'
dr_special_line(F, C, K, L) :- dr_class_body(F, C, _, N, R), findall(L0-P, ( ( memberchk(K, [copy_ctor, move_ctor]) -> append(_, [tok(id, N, L0), tok(p, '(', _)|R1], R) ; append(_, [tok(kw, operator, L0), tok(p, '=', _), tok(p, '(', _)|R1], R) ), once(append(P, [tok(p, ')', _)|_], R1)) ), LPs), member(L-P1, LPs), dr_special_param(P1, K), !.
dr_special_param(P, K) :- \+ memberchk(tok(p, ',', _), P), ( memberchk(K, [move_ctor, move_assign]) -> memberchk(tok(p, '&&', _), P) ; memberchk(tok(p, '&', _), P) ).
dr_ctor_deleted_at(R, C, L) :- append(_, [tok(id, C, L), tok(p, '(', _)|R1], R), once(( append(H, [tok(p, '=', _), tok(kw, delete, _)|_], R1), \+ ( member(tok(p, X, _), H), memberchk(X, [';', '{', '}']) ) )).
%% where the class X declares its member N (1.6.214): the name's token in the class's body, at its depth
dr_member_line(F, X, N, PL) :- dr_class_body(F, X, _, _, R), dr_name_at(R, 0, N, PL).
dr_class_body(F, X, K, C, R) :- ( catch('$cpp_inst'(X, inst(N0, _)), _, fail), atom(N0) -> true ; N0 = X ), atomic_list_concat(Ss, '.', N0), ccl_last(Ss, C), dr_file_tokens(F, Ts),
    append(_, [tok(kw, K, _), tok(id, C, _)|R0], Ts), memberchk(K, [class, struct]), append(H, [tok(p, '{', _)|R], R0), \+ memberchk(tok(p, ';', _), H), !.
dr_name_at([tok(id, N, L), tok(p, P, _)|_], 0, N, L) :- memberchk(P, [';', '(', ',', '[', '=', ':', '{']), !.
dr_name_at([tok(p, T, _)|R], D, N, L) :- ( memberchk(T, ['{', '(', '[']) -> D1 is D + 1 ; memberchk(T, ['}', ')', ']']) -> D1 is D - 1 ; D1 = D ), !, D1 >= 0, dr_name_at(R, D1, N, L).
dr_name_at([_|R], D, N, L) :- dr_name_at(R, D, N, L).
%% where the class X writes its base Y: the specifier's line, and `implicitly ' where it writes no access (1.6.214)
dr_base_spec(F, X, Y, PL, Im) :- ( catch('$cpp_inst'(X, inst(N0, _)), _, fail), atom(N0) -> true ; N0 = X ), atomic_list_concat(Ss, '.', N0), ccl_last(Ss, N), cpp_bases_written(X, Bs), nth0(I, Bs, Y-_), !, dr_file_tokens(F, Ts),
    append(_, [tok(kw, K, _), tok(id, N, _)|R0], Ts), memberchk(K, [class, struct]), ( R0 = [tok(id, final, _)|R1] -> true ; R1 = R0 ), R1 = [tok(p, ':', _)|R], !, dr_spec_at(I, R, S), S = [tok(_, _, PL)|_],
    ( append(H, [tok(_, Z, _)|_], S), memberchk(Z, [',', '{']) -> true ; H = S ), !, ( member(tok(kw, A, _), H), memberchk(A, [(public), private, protected]) -> Im = '' ; Im = 'implicitly ' ).
dr_spec_at(0, R, R) :- !.
dr_spec_at(I, R, S) :- dr_spec_next(R, 0, R1), I1 is I - 1, dr_spec_at(I1, R1, S).
dr_spec_next([tok(p, ',', _)|R], 0, R) :- !.
dr_spec_next([tok(p, T, _)|R], D, S) :- ( memberchk(T, ['<', '(']) -> D1 is D + 1 ; memberchk(T, ['>', ')']) -> D1 is D - 1 ; T == '>>' -> D1 is D - 2 ; D1 = D ), !, T \== '{', dr_spec_next(R, D1, S).
dr_spec_next([_|R], D, S) :- dr_spec_next(R, D, S).
%% the line of a class template's parameter, in the head of the file's template of the name
dr_tmpl_line(F, N, L) :- dr_file_tokens(F, Ts), append(_, [tok(kw, template, _)|R], Ts), append(H, [tok(kw, K, _), tok(id, N, L)|_], R), memberchk(K, [class, struct, union]), \+ ( member(tok(p, X, _), H), memberchk(X, [';', '{']) ), !.
dr_tparam_line(F, N, P, PL) :- dr_file_tokens(F, Ts), append(_, [tok(kw, template, _)|R], Ts), append(H, [tok(kw, K, _), tok(id, N, _)|_], R), memberchk(K, [class, struct, union]), \+ ( member(tok(p, X, _), H), memberchk(X, [';', '{']) ), memberchk(tok(id, P, PL), H), !.
dr_same_text(A, B) :- ( A == B -> true ; atomic_list_concat([A], X), atomic_list_concat([B], Y), X == Y ).
dr_inc_words(definition, A, ['incomplete definition of type \'', A, '\'']).
dr_inc_words(subscript, A, ['subscript of pointer to incomplete type \'', A, '\'']).
dr_inc_words(arithmetic, A, ['arithmetic on a pointer to an incomplete type \'', A, '\'']).
dr_inc_words(va_arg, A, ['second argument to \'va_arg\' is of incomplete type \'', A, '\'']).   % 1.6.214
dr_inc_words(sizeof, A, ['invalid application of \'sizeof\' to an incomplete type \'', A, '\'']).
dr_inc_words(alignof, A, ['invalid application of \'alignof\' to an incomplete type \'', A, '\'']).
dr_inc_words(offsetof, A, ['offsetof of incomplete type \'', A, '\'']).
dr_inc_words(variable, A, ['variable has incomplete type \'', A, '\'']).
dr_inc_words(cast, A, ['cast to incomplete type \'', A, '\'']).
dr_inc_words(assign, A, ['incomplete type \'', A, '\' is not assignable']).
dr_inc_words(argument, A, ['argument type \'', A, '\' is incomplete']).
dr_inc_words(result(Fn), A, ['calling \'', Fn, '\' with incomplete return type \'', A, '\'']).
dr_inc_words(value, A, ['incomplete type \'', A, '\' where a complete type is required']).
%% the line of a name's first use before a `(' in a file's text
dr_fn_decl_line(F, N, L) :- dr_tok_file(F, Ts), append(_, [tok(id, N, L0), tok(p, '(', _)|_], Ts), !, L = L0.
%% clang's notes of an undefined step in a constant (1.6.196, ccl_const_ub/2)
dr_ub_words(range(V, T), ['value ', D, ' is outside the range of representable values of type \'', S, '\'']) :- dr_ub_num(V, D), ir_type_aka(T, S).
dr_ub_words(shift(Y, _), ['negative shift count ', D]) :- ccl_w_cmp(Y, 0, <), !, dr_ub_num(Y, D).
dr_ub_words(shift(Y, T), ['shift count ', D, ' >= width of type \'', S, '\' (', W, ' bits)']) :- dr_ub_num(Y, D), ir_type_aka(T, S), ccl_size_of(T, Sz), W is Sz * 8.
dr_ub_words(shl_negative(X), ['left shift of negative value ', D]) :- dr_ub_num(X, D).
dr_ub_words(shl_discards, ['signed left shift discards bits']).
dr_ub_num(big(A), A) :- !.
dr_ub_num(V, V).
dr_note_line(F0, C, Ws) :- nb_current('$dr_dry', collect), !, ( ccl_line_plain(C, F, L) -> true ; F = F0, L = C ), nb_getval('$dr_collected', Cs), nb_setval('$dr_collected', [note(F, L, Ws)|Cs]).   % (1.6.196, dr_collect/3)
dr_note_line(F, L, Ws) :- member(W, Ws), atom(W), char_code(K, 1), sub_atom(W, _, _, _, K), !, atomic_list_concat(Ws, M0), dr_aka_close(M0, M), dr_note_line(F, L, [M]).   % a typedef's (aka ...) closed (1.6.196), as an error's
dr_note_line(F, _, Ws) :- F == none, !, write('note: '), forall(member(W, Ws), write(W)), nl.   % a note of no place, clang's under #pragma pack's push left (1.6.159)
dr_note_line(F, L, Ws) :- dr_place(F, L), write(': note: '), ( catch(( atomic_list_concat(Ws, M0), dr_aka_close(M0, M) ), _, fail) -> write(M) ; forall(member(W, Ws), write(W)) ), nl.   % one of clang's notes under a warning (1.6.107)
%% ... what no null pointer is, in clang's words: an array, a function, a name's address (1.6.107)
dr_never_null_words(array, N, W) :- !, atomic_list_concat(['array \'', N, '\''], W).
dr_never_null_words(function, N, W) :- !, atomic_list_concat(['function \'', N, '\''], W).
dr_never_null_words(address, N, W) :- atomic_list_concat(['address of \'', N, '\''], W).
%% ... a floating type's name and its bounds as clang writes them (1.6.107)
dr_lit_mag_type(float, float, '3.40282347E+38', '1.40129846E-45') :- !.
dr_lit_mag_type(double, double, '1.7976931348623157E+308', '4.9406564584124654E-324') :- !.
dr_lit_mag_type(ldbl(x86_fp80), 'long double', '1.18973149535723176502E+4932', '3.64519953188247460253E-4951') :- !.
dr_lit_mag_type(ldbl(fp128), 'long double', '1.18973149535723176508575932662800702E+4932', '6.47517511943802511092443895822764655E-4966') :- !.
dr_lit_mag_type(ldbl(double), 'long double', '1.7976931348623157E+308', '4.9406564584124654E-324').
%% the line of a declaration's I-th parameter, by the first `Name (' at or after the declaration's line in its file: the
%% parameter's name where it has one -- the declaration's own, the one the call's type gives where it stands there, else the last
%% name before `[' or the segment's end --, else its first token
dr_param_line(F, N0, DL, I, PN, PL, PN1) :- ( ccl_lang(c), nb_current('$ccl_ovl', Os), member(o(N, N0, _), Os) -> true ; N = N0 ), dr_file_tokens(F, Ts),   % clang's overloadable by its name (1.6.214)
    append(_, [tok(id, N, L1), tok(p, '(', _)|Rest], Ts), integer(L1), L1 >= DL, !,
    dr_param_segs(Rest, 0, [], [], Segs), nth0(I, Segs, Seg), Seg = [tok(_, _, L0)|_],
    (   atom(PN), member(tok(id, PN, L2), Seg) -> PL = L2, PN1 = PN
    ;   Seg = [_, _|_], findall(X-LX, ( append(Bf, [tok(id, X, LX)|After], Seg), ( After == [] ; After = [tok(p, '[', _)|_] ), dr_param_typed(Bf) ), Ns), last(Ns, PN1-PL) -> true
    ;   PL = L0, PN1 = none ).
%% ... a name after a type: the last word of `struct Fo' and of `const Fo' is the type's own, the parameter none (1.6.196)
dr_param_typed(Bf) :- last(Bf, Z), \+ ( Z = tok(kw, K, _), memberchk(K, [struct, union, enum, class, typename]) ), \+ Z = tok(p, '::', _), member(T, Bf), ( T = tok(id, _, _) ; T = tok(kw, W, _), \+ memberchk(W, [const, volatile, register, typename]) ), !.
dr_file_tokens(F, Ts) :- dr_file_codes(F, Cs0), dr_spliced(Cs0, Cs), dr_lex_codes(Cs, Ts0), exclude(dr_lex_directive, Ts0, Ts1), ( nb_current('$pp_splice_at', As), findall(L-P, member(sa(F, L, P), As), Ls0), Ls0 \== [] -> sort(Ls0, Ls), dr_splice_toks(Ls, Ts1, Ts) ; Ts = Ts1 ).
%% A LINE THAT A BACKSLASH CONTINUES IN THE FILE'S CODE (1.6.196; C17 5.1.1.2/1.2): the reader's lexer, which the driver reads the
%% file's tokens by, takes no backslash outside a directive, and the tokens ended there -- every word that the tokens confirm or
%% place was lost from the first statement written over two lines so to the file's end. The splice is a newline between two
%% tokens, so that each token has its own physical line, as clang names it; inside a name, a literal or a line comment it goes,
%% and its newline stands after the token (pp_spl_join/2, as the run's lines are joined). A directive's lines are the lexer's own
%% (ccl_pp_line//3)
dr_spliced(Cs, Out) :- atom_codes(A, Cs), sub_atom(A, _, 2, _, '\\\n'), !, atomic_list_concat(Ls, '\n', A), dr_spl_lines(Ls, Os), atomic_list_concat(Os, '\n', O), atom_codes(O, Out).
dr_spliced(Cs, Cs).
dr_spl_lines([], []).
dr_spl_lines([A|As], Os) :- sub_atom(A, _, 1, 0, '\\'), !, dr_spl_take([A|As], G, Rest),
    ( atom_codes(A, C0), dr_skip_blank(C0, [0'#|_]) -> append(G, Os1, Os) ; findall(S, ( append(G1, [_], G), member(X, G1), atom_concat(S, '\\', X) ), Ss), last(G, Lst), append(Ss, [Lst], Ps), pp_spl_join(Ps, OC), atom_codes(O, OC), Os = [O|Os1] ),
    dr_spl_lines(Rest, Os1).
dr_spl_lines([A|As], [A|Os]) :- dr_spl_lines(As, Os).
dr_spl_take([A|As], [A|G], Rest) :- ( As \== [], sub_atom(A, _, 1, 0, '\\') -> dr_spl_take(As, G, Rest) ; G = [], Rest = As ).
%% THE TOKENS OF A TEXT IN ONE OF TWO MODES (1.6.196): the reader's, or, while '$dr_sp' is yes, the preprocessor's, where a literal
%% is tok(lit, Spelling, L) and a number its digits, for the words of a literal (dr_lit_macro_warns/5). A text that the reader's
%% lexer does not take to its end -- a character constant of no character, a stray `@' -- goes by the preprocessor's mode too, each
%% token the reader's after it
dr_lex_codes(Cs, Ts) :- nb_current('$dr_sp', yes), !, dr_lex_punct(Cs, Ts).
dr_lex_codes(Cs, Ts) :- ccl_tokens(Cs, Ts0, Rest), ( Rest == [] -> Ts = Ts0 ; dr_lex_punct(Cs, Ts1), dr_norm_toks(Ts1, Ts) ).
dr_lex_punct(Cs, Ts) :- atom_codes(A, Cs), dr_blank_directives(A, A1), nb_getval('$ccl_hash', M), nb_setval('$ccl_hash', punct), ( catch(ccl_lex_atom(A1, 1, Ts0, _), _, fail) -> Ts = Ts0 ; Ts = [] ), nb_setval('$ccl_hash', M).
%% ... a directive's lines blank, since that mode takes `#' for a punctuator; a text of one line is a macro's body and stands
dr_blank_directives(A, A) :- \+ sub_atom(A, _, 1, _, '\n'), !.
dr_blank_directives(A, A1) :- atomic_list_concat(Ls, '\n', A), dr_blank_dirs(Ls, no, Os), atomic_list_concat(Os, '\n', A1).
dr_blank_dirs([], _, []).
dr_blank_dirs([A|As], In, [O|Os]) :- ( ( In == yes ; sub_atom(A, _, 1, _, '#'), atom_codes(A, C0), dr_skip_blank(C0, [0'#|_]) ) -> O = '', ( sub_atom(A, _, 1, 0, '\\') -> In1 = yes ; In1 = no ) ; O = A, In1 = no ), dr_blank_dirs(As, In1, Os).
dr_norm_toks([], []).
dr_norm_toks([T|Ts], Us) :- ( T = tok(p, X, _), memberchk(X, ['#', '##']) -> U = [T] ; catch(pp_norm_toks(T, U), _, fail) -> true ; U = [T] ), append(U, Us1, Us), dr_norm_toks(Ts, Us1).
%% ... past a character that begins no token, and past the line's rest of a literal left open (1.6.204): the file's later names had no line
dr_raw_tokens(F, Ts) :- dr_file_codes(F, Cs), ccl_tokens(Cs, Ts1, Rest), ( Rest == [] -> Ts = Ts1 ; ccl_line_of(Cs, Rest, L), dr_tokens_on(Rest, L, Ts2), append(Ts1, Ts2, Ts) ).
dr_tokens_on([C|Cs], L, [tok(other, C, L)|Ts]) :- ( memberchk(C, [0'", 0'']) -> dr_line_rest(Cs, Cs1) ; Cs1 = Cs ),
    atom_codes(A, Cs1), ( ccl_lex_atom(A, L, Ts1, Rest) -> true ; Ts1 = [], Rest = [] ), ( Rest == [] -> Ts = Ts1 ; ccl_line_of(Cs1, Rest, N), L1 is L + N - 1, dr_tokens_on(Rest, L1, Ts2), append(Ts1, Ts2, Ts) ).
%% ... the file's text less each literal that its line leaves open ('$pp_open_quotes', pp_stray/4): the raw lexer took the lines up to the
%% next quote as its text. Its trigraphs are the characters that phase 1 makes of them (1.6.210): `??=include <stdio.h>' was a chained comparison of an `include'
dr_file_codes(F, Cs) :- read_file_to_codes(F, Cs9), ( nb_current('$ccl_trigraphs', Tri) -> true ; Tri = no ), pp_trigraphs(Tri, Cs9, Cs0), ( nb_current('$pp_open_quotes', Qs), memberchk(F-_, Qs) -> atom_codes(A, Cs0), atomic_list_concat(As, '\n', A), dr_cut_quotes(As, 1, F, Qs, Bs), atomic_list_concat(Bs, '\n', B), atom_codes(B, Cs) ; Cs = Cs0 ).
dr_cut_quotes([], _, _, _, []).
dr_cut_quotes([A|As], L, F, Qs, [B|Bs]) :- ( memberchk(F-L, Qs), atom_codes(A, Cs), pp_open_quote(Cs, none, Cs1, _) -> atom_codes(B, Cs1) ; B = A ), L1 is L + 1, dr_cut_quotes(As, L1, F, Qs, Bs).
dr_line_rest([], []).
dr_line_rest([C|Cs], R) :- ( C =:= 10 -> R = [C|Cs] ; dr_line_rest(Cs, R) ).
%% ... with the tokens of each file that the run put in place at its #include (1.6.196, pp_splice_at/3), their lines with their file
dr_splice_toks([], Ts, Ts).
dr_splice_toks([L-P|Ls], Ts0, Ts) :- dr_toks_to(Ts0, L, Ts, Ts1, Ts2), ( catch(dr_file_tokens(P, Ps), _, fail) -> dr_toks_coded(Ps, P, Ts1, Ts3) ; Ts1 = Ts3 ), dr_splice_toks(Ls, Ts2, Ts3).
dr_toks_to([T|Ts], L, [T|As], A, R) :- arg(3, T, L1), L1 < L, !, dr_toks_to(Ts, L, As, A, R).
dr_toks_to(Ts, _, A, A, Ts).
dr_toks_coded([], _, A, A).
dr_toks_coded([tok(K, V, L)|Ts], P, [tok(K, V, C)|As], A) :- ( ccl_line_plain(L, _, _) -> C = L ; ccl_line_code(P, L, C) ), dr_toks_coded(Ts, P, As, A).
%% THE LOWERING'S CANDIDATES THAT THE FILE'S TOKENS CONFIRM (1.6.107, ir_kw_warn/2): the K-th statement of its kind at the line whose
%% condition holds an `=' at its top, or whose `)' a `;' follows with no else; an assignment wrapped in parentheses and a `;' on a
%% line of its own say nothing. The file's tokens are read once ('$dr_tok_file')
dr_token_checked(assign_cond(_, _)).
dr_token_checked(empty_body(_, _)).
dr_token_checked(paren_eq(_, _)).
dr_token_checked(prec_bit(_, _, _, _)).
dr_token_checked(prec_shift(_, _, _, _)).
dr_token_checked(prec_in(_, _, _, _)).
dr_token_checked(prec_cond(_, _)).
dr_token_checked(self_field(_, _)).
dr_token_checked(fmt(_, _, _)).
dr_token_checked(lnot(_, _, _)).
dr_token_checked(dangling_else(_)).
dr_token_line(assign_cond(K, N), F, L, L1) :- dr_xop_window(F, L, Fs), !, findall(R, dr_assign_kw(Fs, K, L, R), Rs), nth1(N, Rs, at(LT)), dr_xop_said(LT, L1).   % where the statement holds a macro (1.6.196)
dr_token_line(assign_cond(K, N), F, L, L1) :- dr_tok_file(F, Ts), findall(R, dr_assign_kw(Ts, K, L, R), Rs), nth1(N, Rs, at(L1)).
dr_token_line(paren_eq(K, N), F, L, L1) :- dr_vp_tokens(F, L, Xs), findall(R, dr_paren_eq_kw(Xs, K, L, R), Rs), nth1(N, Rs, at(LT)), dr_xop_said(LT, L1).
dr_token_line(empty_body(K, N), F, L, L1) :- dr_tok_file(F, Ts), findall(R, dr_empty_kw(Ts, F, K, L, R), Rs), nth1(N, Rs, at(L1)).
dr_token_line(prec_bit(Op, C, S, N), F, L, L1) :- dr_xop_window(F, L, Fs), !, findall(R, dr_prec_match(Fs, L, Op, C, S, R), Rs), nth1(N, Rs, at(LT)), dr_xop_said(LT, L1).
dr_token_line(prec_bit(Op, C, S, N), F, L, L1) :- dr_tok_file(F, Ts), findall(R, dr_prec_match(Ts, L, Op, C, S, R), Rs), nth1(N, Rs, at(L1)).
dr_token_line(prec_in(Op, C, S, N), F, L, L1) :- ( dr_xop_window(F, L, Ts0) -> W = yes, Ts = Ts0 ; W = no, dr_tok_file(F, Ts) ), !, findall(LC-LO, dr_prec_sides(Ts, L, Op, C, S, _, _, LO, LC), Rs), nth1(N, Rs, LT-LO1), ( Op == '||', W == yes -> dr_line_notes(LO1, []) ; true ),   % an `||' that a macro writes or is given says none
    ( W == yes -> dr_xop_said(LT, L1) ; L1 = LT ).   % at the inner operator
dr_token_line(prec_shift(Op, C, S, N), F, L, L1) :- dr_xop_window(F, L, Fs), !, findall(R, dr_prec_match(Fs, L, Op, C, S, R), Rs), nth1(N, Rs, at(LT)), dr_xop_said(LT, L1).
dr_token_line(prec_shift(Op, C, S, N), F, L, L1) :- dr_tok_file(F, Ts), findall(R, dr_prec_match(Ts, L, Op, C, S, R), Rs), nth1(N, Rs, at(L1)).
dr_token_line(prec_cond(Op, N), F, L, L1) :- ( dr_xop_window(F, L, Ts) -> true ; dr_tok_file(F, Ts) ), findall(k(E, B, LT), dr_cond_match(Ts, L, Op, k(E, B, LT)), Ks0), msort(Ks0, Ks), nth1(N, Ks, k(_, _, LT1)), ( integer(LT1) -> L1 = LT1 ; dr_xop_said(LT1, L1) ).
dr_token_line(self_field(M, N), F, L, L1) :- dr_tok_file(F, Ts), findall(LE, dr_self_match(Ts, L, M, LE), Ls), nth1(N, Ls, L1).
dr_token_line(lnot(Op, _, N), F, L, L1) :- dr_tok_file(F, Ts), findall(R, dr_lnot_match(Ts, L, Op, R), Rs), nth1(N, Rs, at(L1)).
dr_token_line(dangling_else(N), F, L, L1) :- dr_tok_file(F, Ts), findall(LE, dr_if_else(Ts, L, LE), Es), nth1(N, Es, L1).
dr_token_line(fmt(c(shift(N, D), K), Where0, X), F, L, L1) :- !, dr_fmt_shift(Where0, D, Where), dr_token_line(fmt(c(N, K), Where, X), F, L, L1).   % a C++ member's call, its object first among the desugared arguments (1.6.111)
dr_token_line(fmt(c(N, K), Where, X), F, L, L1) :- dr_tok_file(F, Ts), once(( append(_, Run, Ts), Run = [tok(_, _, L0)|_], L0 == L )),
    integer(K), K > 0, dr_stmt_window(Run, L, Win), dr_xtoks(Win, [], WXs), dr_macro_calls(WXs, N, K, Calls), nth1(K, Calls, mc(LC, Args)), ( X \== memset0 -> true ; nth1(3, Args, [tok(_, _, LT3)]), ( integer(LT3) -> true ; LC = b(_, MM, _), LT3 = b(_, MM, _) ) ), dr_fmt_where(Where, LC, Args, L1w), dr_line_file(L1w, L1),   % a format's warning (1.6.109), a size's (1.6.110)
    ( integer(L1w) -> true ; dr_fmt_notes(X, N, Where, Args, L1w, Ns), Ns \== [] -> nb_setval('$dr_mnote', Ns), nb_setval('$dr_fmt_macro', yes) ; true ).   % a call that a macro's body writes (1.6.167)
dr_token_line(lnot(Op, _, N), F, L, L1) :- dr_xwindow(F, L, Xs, Fs), findall(R, dr_lnot_match(Fs, L, Op, R), Rs), nth1(N, Rs, at(L1)), dr_xnote(Xs, p, '!', L1).   % ... AND ONE THAT A MACRO WRITES (1.6.167, dr_xwindow/4), where the file's own tokens show none
dr_token_line(dangling_else(N), F, L, L1) :- dr_xwindow(F, L, Xs, Fs), findall(LE, dr_if_else(Fs, L, LE), Es), nth1(N, Es, L1), dr_xnote(Xs, kw, else, L1).
%% ... AN ASSIGNMENT AS A CONDITION AND AN OPERATOR'S PRECEDENCE THAT A MACRO WRITES OR IS GIVEN (1.6.196): the matchers read the
%% statement's tokens with the bodies in place, each at its line of the file, a binary operator with its place's term, whose
%% notes are said with the word and with each of its notes, an argument's level among them. `if (a = b)' and `a & b == 1' in a
%% macro's body and an argument's said nothing
dr_xop_window(F, L, Fs) :- dr_vp_tokens(F, L, Xs), member(tok(_, _, LT), Xs), \+ integer(LT), !, dr_xop_flat(Xs, none, Fs).
dr_xop_flat([], _, []).
dr_xop_flat([T|Ts], Prev, [F|Fs]) :- T = tok(K, V, LT), ( K == p, dr_vp_operand_end(Prev), dr_vp_prec(V, _) -> F = T ; dr_line_file(LT, L), F = tok(K, V, L) ), dr_xop_flat(Ts, T, Fs).
dr_xop_said(LT, L1) :- dr_line_file(LT, L1), dr_line_notes(LT, Ns), ( Ns == [] -> true ; nb_setval('$dr_mnote', Ns), nb_setval('$dr_fmt_macro', yes) ).
%% THE NOTES OF A FORMAT'S WORD IN A MACRO'S ARGUMENT, BY THE WORD (1.6.170; clang's emitMacroExpansions over the word's ranges): the
%% NUL's word, whose one range is the literal, says no level of the argument that holds a literal of one piece -- `sprintf(b,
%% "ab\0c")' over Apple's `#define sprintf(str, ...)' says none, a literal in two pieces each --; an argument that the format does
%% not use says none where the format, of one piece, stands in the same argument, `Q("%d\n", i, i)' over `#define Q(...)
%% printf(__VA_ARGS__)', and each level where it stands in another one, `P("%d\n", i, i)' over `#define P(f, ...) printf(f,
%% __VA_ARGS__)'; every other word, a specifier's, says each level. Each was said with each level
dr_fmt_notes(nul, _, at(FI, _), Args, LT, Ns) :- nth1(FI, Args, A), dr_fmt_xarg(A, [tok(str, _, _)]), !, dr_arg_notes(LT, plain, Ns).
dr_fmt_notes(extra, N, arg(I), Args, LT, Ns) :- LT = a(_, M, _), dr_fmt_same_arg(M, N, I, Args, LT), !, dr_arg_notes(LT, plain, Ns).
dr_fmt_notes(_, _, _, _, LT, Ns) :- dr_line_notes(LT, Ns).
%% the format, a literal of one piece, and the I-th argument come from one parameter of M: the body's call of N has fewer arguments
%% than either's place, its last the parameter that takes the rest
dr_fmt_same_arg(M, N, I, Args, LT) :- nth1(FI, Args, A), dr_fmt_xarg(A, [tok(str, _, LF)]), FI \== I, LF == LT, !, dr_macro_body(M, Ps, Body), Ps \== obj,
    append(_, [tok(id, N, _), tok(p, '(', _)|R], Body), dr_call_args(R, 0, [], [], BAs), !, length(BAs, NB), FI >= NB, I >= NB.
%% ... A FORMAT'S WARNING (1.6.109, ir_fmt_call/2): the K-th call of the function among the file's tokens from the statement's
%% line, its arguments split at their top commas; the warning's line is its argument's first token's, or the line of the
%% format's piece that holds its offset, the literal's pieces counted by their characters, or the callee's (1.6.110, a size's
%% warning, clang's TheCall->getBeginLoc()); a call that the tokens do not show, a macro's, says nothing
dr_call_in(Ts, N, LN, As) :- append(_, [tok(id, N, LN), tok(p, '(', _)|R], Ts), dr_call_args(R, 0, [], [], As).
%% ... AND A CALL THAT A FUNCTION-LIKE MACRO'S BODY WRITES (1.6.167; Apple's fortify macros, `#define strcpy(dest, ...)
%% __builtin___strcpy_chk (dest, __VA_ARGS__, __darwin_obsz (dest))'): the calls of N from the statement's line in the file's
%% order, `mc(Line, Arguments)' -- one that the tokens show, and each that the body of a macro invoked there writes, a macro's
%% in a macro's body too. A TOKEN'S LINE SAYS WHERE IT CAME FROM: an integer the file's own; `b(Use, Macro, BodyLine)' a token
%% of the macro's body, at the line of its #define that holds it (a body over several lines by a backslash has several), Use
%% the line of the invocation; `a(Line, Macro, BodyLine)' a token of an argument, put where the body names the parameter. The
%% warning's line is the file's (dr_line_file/2), and its notes are clang's macro backtrace, `note: expanded from macro
%% 'strcpy'' at each BodyLine from the file's token outwards (dr_line_notes/2), in the file that defines the macro, a library
%% header's among them (pp_macro_place/3). The macro's body is the one in force at the use (dr_macro_body_l/4), `#' and `##' done
%% (1.6.196, dr_macro_hash/6). A call that the tokens did not show said nothing: every fortify and format warning of a Mac's
%% build, whose <string.h> and <stdio.h> define the functions so, and each of a program's own macro that wraps a call
dr_macro_calls(_, _, W, []) :- W =< 0, !.   % the first W of them, among the tokens of the statements at the line with the bodies in place (1.6.196; dr_stmt_window/3, dr_xtoks/3): a walk to the file's end at each warning made a file of many warnings slow, 19 s where 1.6.166 took 11 for 400 functions with a format's word each
dr_macro_calls([], _, _, []).
dr_macro_calls([tok(id, N, LN), tok(p, '(', _)|R], N, W, [mc(LN, As)|Cs]) :- dr_call_args(R, 0, [], [], As), !, W1 is W - 1, dr_macro_calls(R, N, W1, Cs).
dr_macro_calls([_|Ts], N, W, Cs) :- dr_macro_calls(Ts, N, W, Cs).
dr_line_file(L, L) :- integer(L), !.
dr_line_file(b(U, _, _), L) :- !, dr_line_file(U, L).
dr_line_file(a(O, _, _), L) :- dr_line_file(O, L).
dr_line_notes(LT, Ns) :- dr_line_norm(LT, T), dr_line_notes_(T, Ns).   % an object-like macro that an argument names is in place before the argument is (1.6.170, dr_line_norm/2): `Q(FMT, OBJ)' says OBJ's note, then Q's
dr_line_notes_(L, []) :- integer(L), !.
dr_line_notes_(b(U, M, BL), Ns) :- !, dr_line_notes_(U, Ns0), dr_macro_note(M, BL, N), append(Ns0, N, Ns).
dr_line_notes_(a(O, M, BL), Ns) :- dr_line_notes_(O, Ns0), dr_macro_note(M, BL, N), append(Ns0, N, Ns).
dr_macro_note(M, BL, [n(DF, BL, M)]) :- integer(BL), BL > 0, catch(pp_macro_place(M, DF, _), _, fail), !.
dr_macro_note(_, _, []).
%% a function-like macro of the run: its parameters, and its body's tokens at their lines of the #define, read from the file
%% that defines it; where the file does not show it, the preprocessor's own text of the body at the #define's line
dr_fn_macro(M, Ps, Body) :- atom(M), pp_key(M, K), nb_current(K, mac(G, Ps, codes(Cs), _)), nb_getval('$pp_gen', G), Ps \== obj, is_list(Ps),
    (   catch(pp_macro_place(M, DF, DL), _, fail), catch(dr_define_body(DF, DL, M, Body0), _, fail) -> Body = Body0
    ;   catch(dr_body_toks(Cs, Ts), _, fail), ( catch(pp_macro_place(M, _, DL1), _, fail) -> true ; DL1 = 0 ), findall(tok(Kd, V, DL1), member(tok(Kd, V, _), Ts), Body) ).
%% ... A BODY WITH `#' OR `##' (1.6.196) is lexed in the preprocessor's mode, where the two are tokens, and each other token is the
%% reader's after it: the reader's mode takes `#x " = %s\n", x)' for a directive's text, so that no such body stood in place
dr_body_toks(Cs, Ts) :- nb_current('$dr_sp', yes), !, dr_lex_punct(Cs, Ts).
dr_body_toks(Cs, Ts) :- ( memberchk(0'#, Cs) ; append(_, [0'%, 0':|_], Cs) ), !, dr_lex_punct(Cs, Ts0), dr_norm_toks(Ts0, Ts).
dr_body_toks(Cs, Ts) :- dr_lex_codes(Cs, Ts).
dr_define_body(F, DL, M, Body) :- dr_file_lines(F, Ss), nth1(DL, Ss, S0), string_codes(S0, C0), atom_codes(M, MC),
    once(( append(_, R0, C0), append(MC, [0'(|R1], R0) )), once(append(_, [0')|B1], R1)), dr_define_lines(B1, DL, Ss, Body).   % after the name's parameter list
dr_define_lines(Cs0, L, Ss, Body) :- dr_strip_cont(Cs0, Cs, Cont), dr_body_toks(Cs, Ts), findall(tok(K, V, L), member(tok(K, V, _), Ts), B0),
    ( Cont == yes, L1 is L + 1, nth1(L1, Ss, S1) -> string_codes(S1, C1), dr_define_lines(C1, L1, Ss, B1), append(B0, B1, Body) ; Body = B0 ).
dr_strip_cont(Cs0, Cs, Cont) :- ( append(Cs1, [0'\\|Ws], Cs0), forall(member(W, Ws), memberchk(W, [0' , 0'\t, 0'\r])) -> Cs = Cs1, Cont = yes ; Cs = Cs0, Cont = no ).
dr_file_lines(F, Ss) :- atom_concat('$dr_file_lines:', F, K), ( nb_current(K, Ss0) -> Ss = Ss0 ; read_file_to_codes(F, All), split_string(All, "\n", "", Ss), nb_setval(K, Ss) ).   % each file's kept (1.6.196): the last alone was, and the macros' bodies of thirty headers read them again and again
dr_args_rest([T|Ts], D, Cur, Acc, As, Rest) :-
    (   D =:= 0, T = tok(p, ')', _) -> reverse(Cur, A), ( A == [], Acc == [] -> As = [] ; reverse([A|Acc], As) ), Rest = Ts
    ;   D =:= 0, T = tok(p, ',', _) -> reverse(Cur, A), dr_args_rest(Ts, D, [], [A|Acc], As, Rest)
    ;   dr_tok_depth(T, D, D1), dr_args_rest(Ts, D1, [T|Cur], Acc, As, Rest) ).
dr_macro_subst(Body, Ps, As, M, LM, Sub) :- dr_macro_bind(Ps, As, Bs), ( member(tok(K, W, _), Body), ( K == p, memberchk(W, ['#', '##']) ; W == '__VA_OPT__' ) -> dr_macro_hash(Body, Bs, M, LM, [], Sub) ; dr_macro_subst_(Body, Bs, M, LM, Sub) ).
%% `#' AND `##' IN A BODY THAT IS PUT IN PLACE (1.6.196; C17 6.10.3.2, 6.10.3.3): `#x' is one string of
%% the argument's tokens as they are spelled, `a ## b' the token that the two spellings read as, a missing argument no token, and
%% `__VA_OPT__(...)' its tokens where the rest has one -- `, ## __VA_ARGS__' is a comma and the rest, no one token --, each token that they make at the body's line. No such body was put in
%% place: a format's word through `#define LOG(f, ...) printf(f "\n", ##__VA_ARGS__)' was said by no word at all, and a size's
%% word named the function, not the macro
dr_macro_hash([], _, _, _, Acc, Sub) :- reverse(Acc, Sub0), exclude(==(none), Sub0, Sub).
dr_macro_hash([tok(p, '#', BL), tok(id, P, _)|Ts], Bs, M, LM, Acc, Sub) :- memberchk(P-A, Bs), !, dr_toks_spell(A, Cs), dr_hash_string(Cs, T0), dr_tok_at(b(LM, M, BL), T0, T), dr_macro_hash(Ts, Bs, M, LM, [T|Acc], Sub).
dr_macro_hash([tok(p, '##', BL), T|Ts], Bs, M, LM, [L0|Acc], Sub) :- !, dr_hash_operand(T, Ts, Bs, M, LM, R0, Ts1), ( R0 = [R1|Rs] -> true ; R1 = none, Rs = [] ),
    dr_paste(L0, R1, b(LM, M, BL), Ps), append(Ps, Rs, New), reverse(New, RN), append(RN, Acc, Acc1), dr_macro_hash(Ts1, Bs, M, LM, Acc1, Sub).
dr_macro_hash([T|Ts], Bs, M, LM, Acc, Sub) :- dr_hash_operand(T, Ts, Bs, M, LM, R0, Ts1), ( R0 == [] -> Acc1 = [none|Acc] ; reverse(R0, RR), append(RR, Acc, Acc1) ), dr_macro_hash(Ts1, Bs, M, LM, Acc1, Sub).
%% ... a body's token's own tokens: an argument's, a string's of `#', __VA_OPT__'s group -- one string after a `#' (1.6.205; C23 6.10.5.2,
%% [cpp.stringize]) -- or itself. `#__VA_OPT__(<a>__VA_ARGS__ x)' stood as its tokens, and `<a> ... x' was refused for a chained comparison
dr_hash_operand(tok(p, '#', BL), [tok(id, P, _)|Ts], Bs, M, LM, [T], Ts) :- memberchk(P-A, Bs), !, dr_toks_spell(A, Cs), dr_hash_string(Cs, T0), dr_tok_at(b(LM, M, BL), T0, T).
dr_hash_operand(tok(p, '#', BL), [tok(id, '__VA_OPT__', _), tok(p, '(', _)|Ts0], Bs, M, LM, [T], Ts) :- dr_hash_opt(Ts0, Bs, M, LM, S0, Ts), !, dr_toks_spell(S0, Cs), dr_hash_string(Cs, T0), dr_tok_at(b(LM, M, BL), T0, T).
dr_hash_operand(tok(id, '__VA_OPT__', _), [tok(p, '(', _)|Ts0], Bs, M, LM, S0, Ts) :- dr_hash_opt(Ts0, Bs, M, LM, S0, Ts), !.
dr_hash_operand(tok(id, P, BL), Ts, Bs, M, _, A1, Ts) :- memberchk(P-A, Bs), !, dr_arg_toks(A, M, BL, A1).
dr_hash_operand(tok(K, V, BL), Ts, _, M, LM, [tok(K, V, b(LM, M, BL))], Ts).
%% ... __VA_OPT__'s group, its own `#' and `##' done, where the rest has a token
dr_hash_opt(Ts, Bs, M, LM, S0, Rest) :- dr_group(Ts, 0, [], In, _, Rest), !, ( memberchk('$va'-V, Bs), memberchk(V-A, Bs), A \== [] -> dr_macro_hash(In, Bs, M, LM, [], S0) ; S0 = [] ).
dr_arg_toks(A, M, BL, A1) :- findall(tok(K, V, a(L0, M, BL)), member(tok(K, V, L0), A), A1).
dr_tok_at(LT, tok(K, V, _), tok(K, V, LT)).
dr_paste(none, none, _, [none]) :- !.
dr_paste(none, T, _, [T]) :- !.
dr_paste(T, none, _, [T]) :- !.
dr_paste(A, B, LT, Ps) :- pp_spell(A, C1), pp_spell(B, C2), append(C1, C2, Cs), ( dr_paste_lex(Cs, Ts), Ts = [_] -> maplist(dr_tok_at(LT), Ts, Ps) ; Ps = [A, B] ).
dr_paste_lex(Cs, Ts) :- dr_lex_punct(Cs, Ts0), ( nb_current('$dr_sp', yes) -> Ts = Ts0 ; dr_norm_toks(Ts0, Ts) ).
dr_toks_spell([], []).
dr_toks_spell([T|Ts], Cs) :- pp_spell(T, C0), ( Ts == [] -> Cs = C0 ; append(C0, [0' |C1], Cs), dr_toks_spell(Ts, C1) ).   % the white space is not the file's: the words of a literal ask none
dr_hash_string(Cs0, T) :- dr_hash_esc(Cs0, no, Cs), ( nb_current('$dr_sp', yes) -> append([34|Cs], [34], C1), atom_codes(A, C1), T = tok(lit, A, 0) ; T = tok(str, Cs0, 0) ).
dr_hash_esc([], _, []).
dr_hash_esc([92, C|Cs], Q, Out) :- integer(Q), !, ( C =:= 34 ; C =:= 92 -> Out = [92, 92, 92, C|Out1] ; Out = [92, 92, C|Out1] ), dr_hash_esc(Cs, Q, Out1).
dr_hash_esc([C|Cs], Q, Out) :- ( C =:= 34 ; C =:= 39 ), !, ( Q == no -> Q1 = C ; Q == C -> Q1 = no ; Q1 = Q ), ( C =:= 34 -> Out = [92, 34|Out1] ; Out = [C|Out1] ), dr_hash_esc(Cs, Q1, Out1).
dr_hash_esc([C|Cs], Q, [C|Out]) :- dr_hash_esc(Cs, Q, Out).
dr_macro_bind([], [], []) :- !.
dr_macro_bind([va(V)|_], As, [V-J, '$va'-V]) :- !, dr_macro_join(As, J).   % ... which name takes the rest, for `, ##' and __VA_OPT__ (1.6.196)
dr_macro_bind([P|Ps], [A|As], [P-A|Bs]) :- dr_macro_bind(Ps, As, Bs).
dr_macro_join([], []).
dr_macro_join([A], A) :- !.
dr_macro_join([A|As], J) :- dr_macro_join(As, J1), ( last(A, tok(_, _, LA)) -> true ; LA = 0 ), append(A, [tok(p, ',', LA)|J1], J).   % the comma at its argument's line (1.6.170): one run of tokens with the arguments beside it (dr_seq_run/5)
dr_macro_subst_([], _, _, _, []).
dr_macro_subst_([tok(id, P, BL)|Ts], Bs, M, LM, Sub) :- memberchk(P-A, Bs), !, findall(tok(K, V, a(L0, M, BL)), member(tok(K, V, L0), A), A1), dr_macro_subst_(Ts, Bs, M, LM, S1), append(A1, S1, Sub).
dr_macro_subst_([tok(K, V, BL)|Ts], Bs, M, LM, [tok(K, V, b(LM, M, BL))|S]) :- dr_macro_subst_(Ts, Bs, M, LM, S).
%% A MACRO'S CALL THAT ANOTHER MACRO'S ARGUMENT WRITES IS IN PLACE BEFORE THE ARGUMENT IS (1.6.170; C17 6.10.3.1, an argument is
%% macro-replaced before it is put in the body, and clang's notes stand in the order of the expansions): `Q("%d\n", i, ID(i))' over
%% `#define Q(...) printf(__VA_ARGS__)' -- the name and its `(' both tokens of Q's argument -- says ID's note, then Q's; a name alone
%% that the body calls, `APPLY(ID, i)' over `#define APPLY(f, x) f(x)', is replaced at the rescan, APPLY's note first. The lines of
%% the call's tokens say so: a body's token `a(b(Use, ID, BodyLine), Q, QLine)', an argument's `a(a(Line, ID, BodyLine), Q, QLine)'.
%% The notes were Q's first
dr_macro_subst_at(Body, Ps, As, M, LM, LP, Sub) :- dr_macro_subst(Body, Ps, As, M, LM, Sub0), ( LM = a(O, M1, BL1), LP == LM -> maplist(dr_pre_tok(M, O, M1, BL1), Sub0, Sub) ; Sub = Sub0 ).
dr_pre_tok(M, O, M1, BL1, tok(K, V, b(_, M, BL)), tok(K, V, a(b(O, M, BL), M1, BL1))) :- !.
dr_pre_tok(M, _, M1, BL1, tok(K, V, a(a(O0, M1, BL1), M, BL)), tok(K, V, a(a(O0, M, BL), M1, BL1))) :- !.
dr_pre_tok(_, _, _, _, T, T).
%% THE TOKENS FROM A LINE WITH THE MACROS' BODIES IN PLACE (1.6.167): the warnings that the file's tokens confirm -- a
%% logical not on a comparison's left, a dangling else, sizeof over sizeof -- said nothing of a form that a macro writes, the
%% tokens showing the macro's name. The window is the tokens from the statement's line to the end of its block, 600 at most;
%% each invocation of a macro of the run, function-like and object-like, is its body's tokens there (dr_macro_subst/6), a
%% macro's in its own body left as it is, as C has it -- the program's own macro and a library header's alike: clang says the
%% word of what a system header's macro writes where the program's file uses it, eleven forms asked. `Xs' holds each token's
%% origin as its line term (dr_macro_calls/5), `Fs' the same tokens at the file's lines, which the matchers read; the note is
%% the origin's of the token that the warning stands at (dr_xnote/4), clang's `expanded from macro'
dr_xwindow(F, L, Xs, Fs) :- integer(L), dr_tok_file(F, Ts), once(( append(_, Run, Ts), Run = [tok(_, _, L0)|_], L0 == L )), dr_stmt_window(Run, L, Win), nb_setval('$dr_xfile', F), dr_xtoks(Win, [], Xs),
    Xs \== Win, dr_xflat(Xs, Fs).
%% THE STATEMENTS THAT BEGIN ON A LINE, WHOLE (1.6.196): the tokens from the line's first, closing braces aside, to the `;' or the `}' at
%% the depth where they began, an `else' and a do's `while' after it seen through, and to the last statement that begins on the
%% line. The window was 600 tokens, 2000 for a call, to the end of the block: a form that a macro writes further on in a long
%% statement said no word, and a call of a later statement could stand for the K-th of this one
dr_stmt_window([tok(p, '}', _)|Run], L, Win) :- Run = [tok(_, _, L1)|_], L1 == L, !, dr_stmt_window(Run, L, Win).
dr_stmt_window(Run, L, Win) :- dr_sw_take(Run, 0, L, Win).
dr_sw_take([], _, _, []).
dr_sw_take([T|Ts], D, L, Ws) :-
    (   T = tok(p, X, _), memberchk(X, ['(', '[', '{']) -> D1 is D + 1, Ws = [T|Ws1], dr_sw_take(Ts, D1, L, Ws1)
    ;   T = tok(p, X, _), memberchk(X, [')', ']', '}']) -> ( D =:= 0, X == '}' -> Ws = [T] ; D1 is max(0, D - 1), Ws = [T|Ws1], ( D1 =:= 0, X == '}', dr_sw_end(Ts, T, L) -> Ws1 = [] ; dr_sw_take(Ts, D1, L, Ws1) ) )
    ;   T = tok(p, ';', _), D =:= 0, dr_sw_end(Ts, T, L) -> Ws = [T]
    ;   Ws = [T|Ws1], dr_sw_take(Ts, D, L, Ws1) ).
dr_sw_end([], _, _) :- !.
dr_sw_end([tok(_, X, L1)|_], tok(_, E, LE), L) :- integer(L1), L1 > L, X \== else, ( E == ';' -> true ; L1 > LE, X \== while, \+ memberchk(X, [';', ',', ')', '=', '(']) ).
dr_xtoks([], _, []).
dr_xtoks([tok(id, M, LM), tok(p, '(', LP)|R], Act, Xs) :- \+ memberchk(M, Act), dr_macro_body_l(M, LM, Ps, Body), Ps \== obj, dr_args_rest(R, 0, [], [], As0, Rest), dr_xargs(As0, M, Body, Act, As), dr_macro_subst_at(Body, Ps, As, M, LM, LP, Sub), !,
    dr_xtoks(Sub, [M|Act], X0), dr_xtoks(Rest, Act, X1), append(X0, X1, Xs).
dr_xtoks([tok(id, M, LM)|R], Act, Xs) :- \+ memberchk(M, Act), dr_macro_body_l(M, LM, obj, Body), !, findall(tok(K, V, b(LM, M, BL)), member(tok(K, V, BL), Body), Sub),
    dr_xtoks(Sub, [M|Act], X0), dr_xtoks(R, Act, X1), append(X0, X1, Xs).
dr_xtoks([T|Ts], Act, [T|Xs]) :- dr_xtoks(Ts, Act, Xs).
%% ... an argument's own macros are in place before the body is scanned again (C17 6.10.3.1/1): `ID(ID(300))', whose inner name the
%% scan would leave as it stands (1.6.196, 6.10.3.4/2), and `W(ID(300))', whose notes name the levels in that order (1.6.214); a body
%% with `#' or `##' has its arguments as they are written
dr_xargs(As0, _, Body, Act, As) :- \+ ( member(tok(p, H, _), Body), memberchk(H, ['#', '##']) ), !, findall(X, ( member(A0, As0), dr_xtoks(A0, Act, X) ), As).
dr_xargs(As, _, _, _, As).
%% THE BODY THAT A USE'S LINE SEES (1.6.188; clang's preprocessor expands a name by the definition in force where it stands):
%% a macro that the file defines, #undefs and defines again was walked by its last body at every use -- `#define S "ok"', a use,
%% then `#define S "\x100"' and a use said the escape's error at both uses, and the first body's words at none. The file's own
%% #define and #undef lines of the name, a skipped group's aside, name the body of the last one before the use's line, read
%% from its line; a use under an #undef is no macro's; a use before the file's first such line, and a file that the walk does
%% not name ('$dr_xfile'), the run's table, as before
dr_macro_body_l(M, LM, Ps, Body) :- dr_macro_at(M, LM, R), !, ( R == none -> fail ; R = at(DL) -> dr_macro_body_line(M, DL, Ps, Body) ; dr_macro_body(M, Ps, Body) ).
dr_macro_body_l(M, _, Ps, Body) :- dr_macro_body(M, Ps, Body).
dr_macro_at(M, LM, R) :- atom(M), nb_current('$dr_xfile', F), atom(F), dr_line_file(LM, L), integer(L), dr_file_defs(F, M, Ds), Ds \== [], ( catch(pp_macro_place(M, DF, DL0), _, fail) -> DF == F ; DL0 = none ),
    findall(D, ( member(D, Ds), arg(1, D, DLn), DLn < L ), Bs), last(Bs, D1), ( D1 = u(_) -> R = none ; D1 = d(DL1), DL1 == DL0, dr_macro_body(M, _, _) -> R = last ; D1 = d(DL1), R = at(DL1) ).
dr_file_defs(F, M, Ds) :- dr_defs_table(F, G), atomic_list_concat(['$dr_defs:', G, ':', F, ':', M], K), nb_current(K, Ds).
%% EACH FILE'S LINES ARE READ ONCE FOR THE NAMES THAT THEY DEFINE (1.6.196): the list of one name's lines read the whole file, and
%% each use of a macro asked it -- SWI-Prolog's pl-thread.c, 9,550 lines, did not end in 900 s. The skipped groups are walked beside
%% the lines (dr_live_line/5), where each line was held to every group
dr_defs_table(F, G) :- nb_getval('$pp_gen', G), atom_concat('$dr_defs_of:', F, FK), ( nb_current(FK, G) -> true
    ;   dr_file_lines(F, Ss), dr_file_skips(F, Sk), sort(Sk, Sk1), findall(N-D, ( dr_live_line(Ss, 1, Sk1, I, S0), dr_def_line(S0, W, N), D =.. [W, I] ), Ps0),
        findall(N, member(N-_, Ps0), Ns0), sort(Ns0, Ns), keysort(Ps0, Ps), dr_defs_put(Ps, G, F), nb_setval(FK, G), atom_concat('$dr_defs_names:', F, NK), nb_setval(NK, Ns) ).
dr_defs_put([], _, _).
dr_defs_put([N-D|Ps], G, F) :- dr_defs_same(Ps, N, Ds, Rest), atomic_list_concat(['$dr_defs:', G, ':', F, ':', N], K), nb_setval(K, [D|Ds]), dr_defs_put(Rest, G, F).
%% ... each line out of the groups s(First, After), the groups by their first lines
dr_live_line([S0|Ss], I, Sk, L, S) :-
    (   Sk = [s(_, B)|Sk1], I >= B -> dr_live_line([S0|Ss], I, Sk1, L, S)
    ;   \+ ( Sk = [s(A, _)|_], I >= A ), L = I, S = S0
    ;   I1 is I + 1, dr_live_line(Ss, I1, Sk, L, S) ).
dr_defs_same([N0-D|Ps], N, [D|Ds], Rest) :- N0 == N, !, dr_defs_same(Ps, N, Ds, Rest).
dr_defs_same(Ps, _, [], Ps).
dr_def_line(S0, W, N) :- string_codes(S0, C0), dr_skip_blank(C0, [0'#|C1]), dr_skip_blank(C1, C2), ( append(`define`, C3, C2) -> W = d ; append(`undef`, C3, C2), W = u ), C3 = [X|_], ( X =:= 0'  ; X =:= 9 ), !, dr_skip_blank(C3, C4), dr_ident_run(C4, NC), NC \== [], atom_codes(N, NC).
%% the lines that a file's run skipped: the program's file's, an own header's ('$pp_hsk', pp_header_warns/0)
dr_file_skips(F, Sk) :- ( nb_current('$pp_skipped_of', SF), SF == F, nb_current('$pp_skipped', Sk0) -> Sk = Sk0 ; nb_current('$pp_hsk', Hk), memberchk(F-Sk0, Hk) -> Sk = Sk0 ; Sk = [] ).
dr_ident_code(X) :- ( code_type(X, alnum) ; X =:= 0'_ ; X =:= 0'$ ), !.
%% ... the names that the file's own #define lines give, a skipped group's aside: a macro that the file #undefs before its end is
%% none of the run's table, and its uses are walked by the body in force
dr_file_def_names(F, Ns) :- dr_defs_table(F, _), atom_concat('$dr_defs_names:', F, NK), nb_getval(NK, Ns0), findall(N, ( member(N, Ns0), dr_file_defs(F, N, Ds), memberchk(d(_), Ds) ), Ns).
dr_ident_run([X|Xs], [X|Ys]) :- dr_ident_code(X), !, dr_ident_run(Xs, Ys).
dr_ident_run(_, []).
%% ... a body of the file's own that is not the run's last, for the scans' gate (dr_macro_any_body/2)
dr_macro_old_body(M, Body) :- nb_current('$dr_xfile', F), atom(F), ( catch(pp_macro_place(M, DF, DL0), _, fail) -> DF == F ; DL0 = none ), dr_file_defs(F, M, Ds), member(d(DL), Ds), ( DL \== DL0 ; \+ dr_macro_body(M, _, _) ), dr_macro_body_line(M, DL, _, Body).
%% ... the body of the #define at line DL: an object-like one's tokens, or a function-like one's parameters and tokens
dr_macro_body_line(M, DL, Ps, Body) :- nb_current('$dr_xfile', F),
    ( nb_current('$dr_sp', yes) -> Sp = yes ; Sp = no ),
    (   ccl_nm_get('$dr_bodyl_memo', k(F, M, DL, Sp), E) -> true
    ;   ( catch(dr_macro_line_(F, M, DL, E0), _, fail) -> E = E0 ; E = none ), ccl_nm_put('$dr_bodyl_memo', k(F, M, DL, Sp), E) ),
    E = m(Ps, Body).
dr_macro_line_(F, M, DL, m(Ps, Body)) :- dr_file_lines(F, Ss), nth1(DL, Ss, S0), string_codes(S0, C0), atom_codes(M, MC),
    dr_skip_blank(C0, [0'#|C1]), dr_skip_blank(C1, C2), append(`define`, C3, C2), dr_skip_blank(C3, C4), append(MC, B1, C4),
    (   B1 = [0'(|R1] -> append(PCs, [0')|B2], R1), \+ memberchk(0'(, PCs), !, dr_macro_line_params(PCs, Ps), dr_define_lines(B2, DL, Ss, Body)
    ;   Ps = obj, dr_define_lines(B1, DL, Ss, Body) ).
dr_macro_line_params(PCs, Ps) :- atom_codes(A, PCs), atomic_list_concat(Ws, ',', A), ( Ws = [W0], dr_trim_atom(W0, '') -> Ps = []
    ;   findall(P, ( member(W, Ws), dr_trim_atom(W, N), ( N == '...' -> P = va('__VA_ARGS__') ; atom_concat(X, '...', N) -> P = va(X) ; P = N ) ), Ps) ).
dr_trim_atom(W, N) :- atom_codes(W, C0), dr_skip_blank(C0, C1), reverse(C1, R0), dr_skip_blank(R0, R1), reverse(R1, C2), atom_codes(N, C2).
dr_xflat([], []).
dr_xflat([tok(K, V, LT)|Xs], [tok(K, V, L)|Fs]) :- dr_line_file(LT, L), dr_xflat(Xs, Fs).
%% a macro of the run with its body's tokens, read once a run: its kind, obj or its parameters; a name that is no macro of
%% the run asks no table
dr_macro_body(M, Ps, Body) :- atom(M), pp_key(M, K), nb_getval('$pp_gen', G), nb_current(K, mac(G0, _, _, _)), G0 == G,
    ( nb_current('$dr_sp', yes) -> Sp = yes ; Sp = no ), atom_concat('$dr_macro_memo:', M, MK), (   nb_current(MK, g(G1, E1)), G1 == G-Sp -> E = E1   % a memo a macro (1.6.196): one list of them all was copied at each
    ;   ( catch(dr_obj_macro(M, B0), _, fail) -> E = m(obj, B0) ; catch(dr_fn_macro(M, Ps0, B0), _, fail) -> E = m(Ps0, B0) ; E = none ), nb_setval(MK, g(G-Sp, E)) ),
    E = m(Ps, Body).
%% an object-like macro of the run: its body's tokens at their lines of the #define, as a function-like one's (dr_fn_macro/3)
dr_obj_macro(M, Body) :- atom(M), pp_key(M, K), nb_current(K, mac(G, obj, codes(Cs), _)), nb_getval('$pp_gen', G), catch(pp_macro_place(M, DF, DL), _, fail),
    (   catch(dr_define_obj_body(DF, DL, M, Body0), _, fail) -> Body = Body0
    ;   catch(dr_body_toks(Cs, Ts), _, fail), findall(tok(Kd, V, DL), member(tok(Kd, V, _), Ts), Body) ).
dr_define_obj_body(F, DL, M, Body) :- dr_file_lines(F, Ss), nth1(DL, Ss, S0), string_codes(S0, C0), atom_codes(M, MC),
    dr_skip_blank(C0, [0'#|C1]), dr_skip_blank(C1, C2), atom_codes(define, DC), append(DC, C3, C2), dr_skip_blank(C3, C4), append(MC, B1, C4), dr_define_lines(B1, DL, Ss, Body).
%% the macro's note of the first token of a kind and a text that a macro wrote at a file's line: the warning's own, until it is said
dr_xnote(Xs, K, V, L1) :- member(tok(K, V, LT), Xs), \+ integer(LT), dr_line_file(LT, L1), !, dr_line_notes(LT, Ns), Ns \== [], nb_setval('$dr_mnote', Ns), nb_setval('$dr_fmt_macro', yes).
%% ... AND THE WHOLE FILE'S, for the words that the tokens alone give (1.6.167; dr_spec_warns/2, dr_tiny_warns/2): a specifier
%% written twice and `packed' that packs nothing where a macro writes them -- `#define TWICE const const int'
%% -- said nothing. The scan runs again over the tokens with the bodies in place, and each word that the file's own tokens
%% did not give is said with its macro's note, the origin's of the token that the word names -- the second of a duplicate
dr_xtok_file(F, Xs, Fs) :- ( nb_current('$dr_xtok_file', k(F0, X0, Fl0)), F0 == F -> Xs = X0, Fs = Fl0 ; dr_tok_file(F, Ts), nb_setval('$dr_xfile', F), dr_xtoks(Ts, [], Xs), Xs \== Ts, dr_xflat(Xs, Fs), nb_setval('$dr_xtok_file', k(F, Xs, Fs)) ).
%% ... THE WHOLE FILE IS READ SO ONLY WHERE A MACRO THAT IT NAMES HOLDS WHAT THE SCAN READS (dr_macro_holds/2): the macros of
%% the run among the file's names, and of them one whose body -- or a macro's that it names, six deep -- has a qualifier, a
%% storage word, a sign, a record's key or an attribute (the specifiers' scan), a floating token of value zero (the double
%% that rounds to zero), or a number that only an unsigned type holds or a literal that has a word (the literals' walk). A
%% file of 22,500 lines over six headers' macros and five of its own, none of them such, builds in the time that it took
%% before the scans; the first form read every file so, 77 s where 1.6.166 took 64
dr_used_macros(F, Ms) :- ( nb_current('$dr_used_macros', k(F0, Ms0)), F0 == F -> Ms = Ms0
    ;   dr_tok_file(F, Ts), nb_getval('$pp_gen', G), ( catch(dr_file_def_names(F, DNs), _, fail) -> true ; DNs = [] ),
        findall(M, ( member(tok(id, M, _), Ts), ( pp_key(M, K), nb_current(K, mac(G0, _, _, _)), G0 == G -> true ; memberchk(M, DNs) ) ), Ms1), sort(Ms1, Ms), nb_setval('$dr_used_macros', k(F, Ms)) ).   % ... and the file's own that an #undef took (1.6.188, dr_macro_body_l/4)
%% THE MACROS REACHED ARE GATHERED LEVEL BY LEVEL, EACH ONCE (1.6.196): the walk of each body's names went down every path of a
%% name again, and a program of many nested macros did not end
dr_macro_holds(F, Kind) :- nb_setval('$dr_xfile', F), dr_reached_macros(F, Ms), member(M, Ms), dr_macro_a_body(M, Body), dr_body_has(Kind, M, Body), !.
dr_macro_a_body(M, Body) :- ( dr_macro_body(M, _, Body) ; catch(dr_macro_old_body(M, Body), _, fail) ).   % ... a body that a later #define replaced too (1.6.188)
dr_reached_macros(F, Ms) :- ( nb_current('$dr_reached', k(F0, Ms0)), F0 == F -> Ms = Ms0 ; dr_used_macros(F, Us), dr_reach_more(5, Us, Us, Ms), nb_setval('$dr_reached', k(F, Ms)) ).
dr_reach_more(0, _, Ms, Ms) :- !.
dr_reach_more(_, [], Ms, Ms) :- !.
dr_reach_more(D, Fr, Ms0, Ms) :- findall(N, ( member(M, Fr), dr_macro_a_body(M, Body), member(tok(id, N, _), Body) ), Ns0), sort(Ns0, Ns), ccl_ord_minus(Ns, Ms0, New), append(New, Ms0, Ms1), sort(Ms1, Ms2), D1 is D - 1, dr_reach_more(D1, New, Ms2, Ms).
dr_body_has(spec, _, Body) :- member(tok(K, W, _), Body), ( K == kw, memberchk(W, [const, volatile, restrict, static, extern, inline, unsigned, signed, short, register, typedef, struct, union, enum, '_Atomic', '_Thread_local', '__thread', thread_local]) ; K == id, memberchk(W, ['__attribute__', '__attribute']) ), !.
dr_body_has(rel, _, Body) :- dr_chain_scan(Body, none, [none], Cs), ( Cs \== [] -> true ; dr_chain_open(Body, 0) ), !.
dr_body_has(words(Ns), _, Body) :- member(tok(_, W, _), Body), atom(W), memberchk(W, Ns), !.
dr_body_has(tiny, _, Body) :- member(tok(num, Cs, _), Body), dr_tiny_num(Cs), !.
dr_body_has(attr, _, Body) :- ( member(tok(id, W, _), Body), memberchk(W, ['__attribute__', '__attribute']) ; append(_, [tok(p, '[', _), tok(p, '[', _)|_], Body) ), !.   % an attribute's opening (1.6.167, dr_uattr_warns/2)
dr_body_has(lit, _, Body) :- member(T, Body), dr_lit_token_words(T, [_|_]), !.   % a literal's words, or a number's past its types, in the preprocessor's mode (1.6.196)
dr_xscan_new(Xs, Raw, All, Ws) :- findall(w(mnoted(W, Ns), P, L), ( member(w(W, P, L), All), \+ memberchk(w(W, P, L), Raw), dr_xword_note(Xs, W, L, Ns) ), Ws).
dr_xword_note(Xs, tokw(M, _), L, Ns) :- ( sub_atom(M, B, 1, _, '\''), B1 is B + 1, sub_atom(M, B1, Len, _, Word), Len > 0, sub_atom(M, _, 1, _, '\''), E is B1 + Len, sub_atom(M, E, 1, _, '\'') -> true ; Word = typedef ), !,
    findall(LT, ( member(tok(_, Word, LT), Xs), dr_line_file(LT, L) ), LTs), ( sub_atom(M, 0, _, _, duplicate) -> nth1(2, LTs, LT1) ; LTs = [LT1|_] ),
    ( integer(LT1) -> Ns = [] ; dr_line_notes(LT1, Ns) ).
dr_xword_note(_, _, _, []).
%% THE WORDS OF A LITERAL THAT A MACRO WRITES OR IS GIVEN (1.6.167, 1.6.196; clang's Sema reads a literal's characters and a
%% number's value where the token is used, after the macros' expansion): where a literal with a word stands in a file that uses
%% a macro, or a macro that it uses holds one, the file's tokens are read with the bodies in place, each literal as it is
%% spelled (dr_lex_codes/2, '$dr_sp'), and each literal's words are said in the expansion's order: a body's with its notes, an
%% argument's once for each place that the body gives it -- none where the macro drops it or makes a string of it, `DROP('ab')',
%% `STR("\q")', and `WIDE("\x1234")' over `L ## s' as the wide string that it is. THE NOTES ARE THE WORD'S (dr_arg_notes/3): an
%% escape's word has the escape's range and says each level, `KEEP("\q")'; a constant's own word and a number's have the
%% token's place alone and lose the levels of the argument, `KEEP('ab')' none. The words of the file's own lines that no
%% literal gives -- a comment's, a trigraph's -- stay as they were. An argument that a macro drops said its word, and a kept
%% one a note that clang has not
dr_lit_macro_warns(F, RWs, LWs0, LWs, MWs) :- ( member(rw(_, lit(_), _), RWs) -> dr_used_macros(F, Us), ( Us = [_|_] -> true ; memberchk(rw(_, lit(0), _), RWs) ) ; true ),
    nb_setval('$dr_sp', yes), ( catch(( ( member(rw(_, lit(_), _), RWs) -> true ; dr_macro_holds(F, lit) ), dr_sp_xtoks(F, Xs), dr_lit_walk(Xs, F, KWs0), dr_lit_forth(KWs0, none, 0, KWs) ), _, fail) -> Ok = yes ; Ok = no ), nb_setval('$dr_sp', no), Ok == yes, dr_lit_others(RWs, LWs0, Os), append(Os, KWs, K0), keysort(K0, K1), findall(W, member(_-W, K1), LWs), MWs = [].
%% ... a word stands not before one that the expansion writes first on its line (1.6.207): the body's word after an argument's, `STR2("\p")' over
%% `"x\w" a "\j"', has the column of the macro's name
dr_lit_forth([], _, _, []).
dr_lit_forth([k(L, C0)-W|Ks], L0, Cm, [k(L, C)-W|Rs]) :- ( L == L0 -> C is max(C0, Cm) ; C = C0 ), dr_lit_forth(Ks, L, C, Rs).
dr_lit_others([], [], []).
dr_lit_others([rw(L, C, _)|RWs], [W|Ws], Os) :- ( C = lit(_) -> Os = Os1 ; Os = [k(L, C)-W|Os1] ), dr_lit_others(RWs, Ws, Os1).
%% the file's tokens in the preprocessor's mode, a skipped group's aside, with the macros' bodies in place
dr_sp_xtoks(F, Xs) :- dr_file_tokens(F, Ts0), dr_live_toks(F, Ts0, Ts), nb_setval('$dr_xfile', F), dr_xtoks(Ts, [], Xs).
dr_lit_walk(Xs, F, KWs) :- findall(k(L, C)-W, ( member(T, Xs), dr_lit_token_words(T, Ls), Ls \== [], T = tok(_, _, LT), member(lw(M, Fl, Pl), Ls), dr_lit_place(F, T, M, Pl, L, C), dr_lit_notes(LT, Pl, Ns), ( Ns == [] -> W = w(lexw(M, Fl), none, L) ; W = w(mnoted(lexw(M, Fl), Ns), none, L) ) ), KWs).
dr_lit_notes(LT, Pl, Ns) :- ( integer(LT) -> Ns = [] ; Pl == esc -> dr_arg_notes(LT, fix, Ns) ; dr_arg_notes(LT, plain, Ns) ).
%% the word's line and its column in it: the literal's end there, or that of the macro's name that writes it; an escape in a
%% literal that a backslash continues stands on the line that holds it
dr_lit_place(F, tok(K, V, LT), M, Pl, L, C) :- dr_line_file(LT, L0), dr_file_lines(F, Ss), ( dr_line_first_macro(LT, Nm) -> S = Nm ; K == num -> atom_codes(S, V) ; S = V ),
    (   Pl == esc, sub_atom(M, 0, _, _, 'unknown escape sequence'), sub_atom(M, B, _, _, '\\'), sub_atom(M, B, 2, _, Es), \+ ( nth1(L0, Ss, S0), sub_atom(S0, _, _, _, Es) ), dr_cont_line(Ss, L0, Es, L1) -> L = L1 ; L = L0 ),
    ( nth1(L, Ss, S2), atom(S), sub_atom(S2, B2, N2, _, S) -> C is B2 + N2 ; C = 0 ).
dr_cont_line(Ss, L0, Es, L) :- nth1(L0, Ss, S0), sub_atom(S0, _, 1, 0, '\\'), L1 is L0 + 1, nth1(L1, Ss, S1), ( sub_atom(S1, _, _, _, Es) -> L = L1 ; dr_cont_line(Ss, L1, Es, L) ).
dr_line_first_macro(b(U, M, _), N) :- !, ( integer(U) -> N = M ; dr_line_first_macro(U, N) ).
dr_line_first_macro(a(O, _, _), N) :- dr_line_first_macro(O, N).
dr_lit_token_words(tok(lit, A, _), Ls) :- !, ( sub_atom(A, _, 1, 0, '"'), \+ sub_atom(A, _, 1, _, '\\') -> Ls = [] ; catch(pp_lit_words(A, Ls), _, fail) ).
dr_lit_token_words(tok(num, Cs, _), [lw(M, Fl, lit)]) :- length(Cs, N), N >= 17, pp_norm(tok(num, Cs, 0), tok(K, big(A), _)),
    (   memberchk(K, [int, long, llong]), pp_big_unsigned(A) -> M = 'integer literal is too large to be represented in a signed integer type, interpreting as unsigned', Fl = ' [-Wimplicitly-unsigned-literal]'
    ;   memberchk(K, [int, uint, long, ulong, llong, ullong]), pp_big_past64(A), M = 'integer literal is too large to be represented in any integer type', Fl = error ).
%% ... AND A PASSED ARGUMENT'S WARNING (1.6.116): the first call of the callee among the file's tokens from the statement's line, its
%% argument of the index that the parameter's note names (ir_arg_note/2), at its first token's line
dr_arg_line(F, L, C, I, L1) :- integer(L), integer(I), dr_tok_file(F, Ts), once(( append(_, Run, Ts), Run = [tok(_, _, L0)|_], L0 == L )),
    once(dr_call_in(Run, C, _, As)), nth0(I, As, [tok(_, _, L1)|_]), integer(L1).
%% ... the call whose argument holds the word's value where the statement calls the callee more than once (1.6.117): `g(1, 2), g(\n
%% 300, 4);' took the first call's
dr_arg_line_v(F, L, C, I, const_conv(_, _, V, _, _), L1) :- integer(L), integer(I), dr_tok_file(F, Ts), once(( append(_, Run, Ts), Run = [tok(_, _, L0)|_], L0 == L )),
    dr_call_in(Run, C, _, As), nth0(I, As, ATs), member(tok(int, X, _), ATs), dr_tok_same_val(X, V), !, ATs = [tok(_, _, L1)|_], integer(L1).
dr_tok_same_val(X, V) :- format(atom(A), '~w', [X]), format(atom(B), '~w', [V]), A == B.
dr_call_args([T|Ts], D, Cur, Acc, As) :-
    (   D =:= 0, T = tok(p, ')', _) -> reverse(Cur, A), ( A == [], Acc == [] -> As = [] ; reverse([A|Acc], As) )
    ;   D =:= 0, T = tok(p, ',', _) -> reverse(Cur, A), dr_call_args(Ts, D, [], [A|Acc], As)
    ;   dr_tok_depth(T, D, D1), dr_call_args(Ts, D1, [T|Cur], Acc, As) ).
dr_fmt_where(arg(I), _, As, L) :- nth1(I, As, A), dr_fmt_xarg(A, [tok(_, _, L)|_]).
dr_fmt_where(at(FI, Off), _, As, L) :- nth1(FI, As, FTs0), dr_fmt_xarg(FTs0, FTs), FTs = [tok(_, _, L0)|_], ( dr_fmt_piece(FTs, Off, L1) -> L = L1 ; L = L0 ).
dr_fmt_where(call, LC, _, LC).
dr_fmt_where(def(Wh, _), LC, As, L) :- dr_fmt_where(Wh, LC, As, L).
dr_fmt_shift(arg(I0), D, arg(I)) :- !, I is I0 - D.
dr_fmt_shift(at(F0, Off), D, at(F, Off)) :- !, F is F0 - D.
dr_fmt_shift(def(W0, DL), D, def(W, DL)) :- !, dr_fmt_shift(W0, D, W).
dr_fmt_shift(W, _, W).   % a const object's format: at the call's argument (1.6.111)
dr_fmt_piece([tok(str, Cs, Lx)|Ts], Off, L) :- !, length(Cs, N), ( Off < N -> L = Lx ; Off1 is Off - N, dr_fmt_piece(Ts, Off1, L) ).
dr_fmt_piece([_|Ts], Off, L) :- dr_fmt_piece(Ts, Off, L).
%% an argument's tokens with the bodies of the macros that it names in place (1.6.170): `printf("%s\n", ID(i))' has its word at
%% the place that ID's body gives the `i', with ID's note, and `printf(ID("%y\n"), i)' the specifier's; the tokens as written
%% said none
dr_fmt_xarg(A, X) :- member(tok(id, M, _), A), dr_macro_body(M, _, _), catch(dr_xtoks(A, [], X0), _, fail), X0 = [_|_], !, X = X0.
dr_fmt_xarg(A, A).
%% THE NOTES OF 1.6.123: the function that fits an absolute value's argument, and the header that declares it where nothing does;
%% a sizeof's operand's declaration, a local's or a global's line, a parameter's by its place in its function (dr_param_line/7)
dr_abs_note(use(N), F, L) :- !, dr_note_line(F, L, ['use function \'', N, '\' instead']).
dr_abs_note(use(N, H), F, L) :- !, dr_note_line(F, L, ['use function \'', N, '\' instead']), dr_note_line(F, L, ['include the header <', H, '> or explicitly provide a declaration for \'', N, '\'']).
dr_abs_note(_, _, _).
dr_decl_note(line(DL), F, Parts) :- integer(DL), !, dr_note_line(F, DL, Parts).
dr_decl_note(param(C, DL, I, PN), F, Parts) :- !, ( catch('$ir_hfile'(C, P), _, fail), atom(P) -> PF = P ; PF = F ), ( catch(dr_param_line(PF, C, DL, I, PN, PL, _), _, fail) -> dr_note_line(PF, PL, Parts) ; true ).
dr_decl_note(_, _, _).
%% SIZEOF OVER SIZEOF AMONG THE FILE'S TOKENS (1.6.123, ir_sizeof_div_warn/2): in a statement that begins at the line, `sizeof',
%% its operand -- a group, or the tokens up to the `/' --, the `/' and a second `sizeof', the K-th whose operand is the candidate's
%% name; the words are said at the `/''s line, the left operand spelled as clang's printer spells it, `sizeof (p)' and `sizeof p',
%% and the second note at the `/''s line too. `(sizeof(a)) / sizeof(b)' and `sizeof(a) / (sizeof(b))' are no match, as they
%% are no warning of clang's, and a division that a macro writes is none
dr_sizeof_div(F, L, W, W1, L1) :- ( W = sizeof_ptr_div(Nm, Note, N) ; W = sizeof_arr_div(Nm, _, _, _, Note, N) ), !,
    (   dr_tok_file(F, Ts), findall(m(LD, LTx, RTx, LR), dr_sizeof_div_match(Ts, L, Nm, LD, LTx, RTx, LR), Ms), nth1(N, Ms, m(L1, LTx1, RTx1, LR1)) -> true
    ;   dr_xwindow(F, L, Xs, Fs), findall(m(LD, LTx, RTx, LR), dr_sizeof_div_match(Fs, L, Nm, LD, LTx, RTx, LR), Ms2), nth1(N, Ms2, m(L1, LTx1, RTx1, LR1)), dr_xnote(Xs, p, '/', L1) ),   % one that a macro writes (1.6.167, dr_xwindow/4)
    (   W = sizeof_ptr_div(_, _, _) -> W1 = sizeof_ptr_said(LTx1, Nm, Note)
    ;   W = sizeof_arr_div(_, ET, RT, RTp, _, _), ( RTp == expr -> RText = RTx1 ; atomic_list_concat(['sizeof(', RTp, ')'], RText) ), W1 = sizeof_arr_said(ET, RT, RText, LR1, Nm, Note) ).
dr_sizeof_div_match(Ts, L, Nm, LD, LTx, RTx, LR) :- once(( append(_, Run0, Ts), Run0 = [tok(_, _, L1)|_], L1 == L )), dr_line_stmt(Run0, L, Run),
    append(_, [tok(kw, sizeof, _)|R0], Run), dr_sizeof_operand(R0, In, Paren, [tok(p, '/', LD), tok(kw, sizeof, LR)|R1]),
    ( Nm == none -> true ; In = [tok(id, Nm, _)] ), dr_sizeof_text(In, Paren, LTx),
    ( R1 = [tok(p, '(', _)|R2], dr_group(R2, 0, [], In2, _, _) -> dr_sizeof_text(In2, yes, RTx) ; R1 = [T2|_] -> dr_sizeof_text([T2], no, RTx) ; RTx = sizeof ).
dr_sizeof_operand([tok(p, '(', _)|R], In, yes, After) :- !, dr_group(R, 0, [], In, _, After).
dr_sizeof_operand(R, In, no, After) :- append(In, After, R), After = [tok(p, '/', _)|_], !, In \== [], \+ ( member(tok(p, X, _), In), memberchk(X, [';', ',', '(', ')', '{', '}', '+', '-', '=']) ).
dr_sizeof_text(In, Paren, Text) :- dr_spell_toks(In, none, Ps), atomic_list_concat(Ps, S), ( Paren == yes -> atomic_list_concat(['sizeof (', S, ')'], Text) ; atomic_list_concat(['sizeof ', S], Text) ).
dr_spell_toks([], _, []).
dr_spell_toks([tok(K, V, _)|Ts], Prev, Ps) :- ( atomic(V) -> A = V ; A = '?' ), ( Prev == word, memberchk(K, [id, kw]) -> Ps = [' ', A|Ps1] ; Ps = [A|Ps1] ), ( memberchk(K, [id, kw]) -> Now = word ; Now = other ), dr_spell_toks(Ts, Now, Ps1).
%% A LOGICAL NOT ON THE LEFT OF A COMPARISON AMONG THE FILE'S TOKENS (1.6.123, ir_lnot_warn/3): in each statement that begins at the
%% line, each binary operator of the kind whose left operand's top is a `!' -- the operand begins with it and has no binary
%% operator at its depth --, at the `!''s line; one whose left operand is that in parentheses is `paren', counted and not said
dr_lnot_match(Ts, L, Op, R) :- once(( append(_, Run0, Ts), Run0 = [tok(_, _, L1)|_], L1 == L )), dr_line_stmt(Run0, L, Run),
    dr_tok_depths(Run, 0, none, Ds), append(Lf, [d(tok(p, Op, _), D, yes)|_], Ds), dr_op_prec(Op, P), reverse(Lf, RLf), dr_side(RLf, D, P, left, SL0), reverse(SL0, SL),
    dr_lnot_side(SL, D, R).
dr_lnot_side([d(tok(p, '!', LN), D, _)|Rest], D, at(LN)) :- !, \+ dr_side_top(Rest, D, _).
dr_lnot_side([d(tok(p, '(', _), D, _)|Rest], D, paren) :- append(In, [d(tok(p, ')', _), D, _)], Rest), \+ ( member(d(_, D0, _), In), D0 =< D ), !, D1 is D + 1, dr_lnot_side(In, D1, _).
%% A DANGLING ELSE AMONG THE FILE'S TOKENS (1.6.123, ir_trailing_else/2): an `if' at the line, its condition's group, its statement
%% whole -- a block, an if with its else, a loop with its body, a labeled statement, else the tokens to the `;' --, then the
%% `else', whose line it is
dr_if_else(Ts, L, LE) :- append(_, [tok(kw, if, L)|R0], Ts), dr_if_head(R0, R1), dr_full_stmt(R1, Rest), Rest = [tok(kw, else, LE)|_].   % the rest asked after the walk: a rest given beforehand sent dr_to_semi/3 on to a later `; else'
dr_if_head([tok(kw, K, _)|R0], R1) :- memberchk(K, [constexpr, consteval]), !, dr_if_head(R0, R1).
dr_if_head([tok(p, '(', _)|R], R1) :- dr_group(R, 0, [], _, _, R1).
dr_full_stmt([tok(p, '{', _)|Ts], Rest) :- !, dr_close_brace(Ts, 0, Rest).
dr_full_stmt([tok(kw, if, _)|Ts], Rest) :- !, dr_if_head(Ts, R1), dr_full_stmt(R1, R2), ( R2 = [tok(kw, else, _)|R3] -> dr_full_stmt(R3, Rest) ; Rest = R2 ).
dr_full_stmt([tok(kw, K, _), tok(p, '(', _)|Ts], Rest) :- memberchk(K, [while, for, switch]), !, dr_group(Ts, 0, [], _, _, R1), dr_full_stmt(R1, Rest).
dr_full_stmt([tok(kw, do, _)|Ts], Rest) :- !, dr_full_stmt(Ts, R1), dr_to_semi(R1, 0, Rest).
dr_full_stmt([tok(kw, K, _)|Ts], Rest) :- memberchk(K, [case, default]), !, dr_to_colon(Ts, 0, R1), dr_full_stmt(R1, Rest).
dr_full_stmt([tok(id, _, _), tok(p, ':', _)|Ts], Rest) :- !, dr_full_stmt(Ts, Rest).
dr_full_stmt(Ts, Rest) :- dr_to_semi(Ts, 0, Rest).
dr_to_colon([tok(p, ':', _)|Rest], 0, Rest) :- !.
dr_to_colon([T|Ts], D, Rest) :- dr_tok_depth(T, D, D1), dr_to_colon(Ts, D1, Rest).
%% A SPECIFIER WRITTEN TWICE AND A TYPEDEF OF NO NAME (1.6.123; clang's parser, -Wduplicate-decl-specifier and
%% -Wmissing-declarations): in a run of specifiers -- type words, qualifiers, storage words and names, up to the first token that is
%% none --, a qualifier, a storage word or a sign written a second time is `duplicate 'const' declaration specifier' at the second;
%% and a typedef whose tokens up to its `;' are type words alone, or end in a body's `}', is `typedef requires a name' at its line,
%% where the lowering's `declaration does not declare anything' is not said. Both are the parser's words in clang, said before a
%% word of their line's values; the read keeps one storage word and no typedef of no name, so the file's tokens are read. A run in
%% a group that `#if 0' opens is none
dr_spec_warns(F, Ws) :- dr_tok_file(F, Ts), dr_inc_lines(F, ILs), nb_setval('$dr_inc_lines', ILs), dr_spec_scan(Ts, WsA), ( catch(dr_ign_scan(Ts, none, WsB), _, fail) -> true ; WsB = [] ),
    ( catch(dr_spec_macro_warns(F, WsA, WsB, WsM), _, fail) -> true ; WsM = [] ), dr_token_warns(WsA, WsB, Ws00), dr_token_warns(Ws00, WsM, Ws0), Ws0 \== [], dr_if0_lines(F, Rs), exclude(dr_in_if0(Rs), Ws0, Ws1),
    ( nb_current('$pp_skipped_of', F0), F0 == F, nb_current('$pp_skipped', Sk) -> exclude(dr_in_skipped(Sk), Ws1, Ws) ; Ws = Ws1 ).   % ... nor in a group that this file's run skipped (1.6.167): `#ifdef NOPE', then `const const int x;', said the duplicate
dr_spec_macro_warns(F, WsA, WsB, WsM) :- dr_macro_holds(F, spec), dr_xtok_file(F, Xs, Fs), dr_spec_scan(Fs, XA), ( catch(dr_ign_scan(Fs, none, XB), _, fail) -> true ; XB = [] ),   % the same over the macros' bodies in place (1.6.167)
    dr_xscan_new(Xs, WsA, XA, NA), dr_xscan_new(Xs, WsB, XB, NB), append(NA, NB, WsM).
%% ... AND THE SPECIFIERS AND ATTRIBUTES OF A DECLARATION OF A TAG ALONE (1.6.125; clang's ParsedFreeStandingDeclSpec,
%% -Wmissing-declarations and -Wignored-attributes): a statement that is specifiers, `struct', `union' or `enum' with its tag,
%% its body or none, and `;' -- no declarator -- says of its storage word `'static' ignored on this declaration', of its thread
%% word, of `const', of `volatile' beside a `const' at the const's place, as clang 23 has it, and of `_Atomic', each at its
%% token's line and in that order, and then of each attribute before the key `attribute 'packed' is ignored, place it after
%% "struct" to apply attribute to type declaration'. A typedef of type words alone says its qualifiers' words after `typedef
%% requires a name'. A record's body is not read: a member's declaration of a tag alone is the lowering's `declaration does
%% not declare anything'. `const struct W { int w; };' and `__attribute__((packed)) struct P { char c; };' said nothing.
%% C++ SAYS THEM TOO since 1.6.180, `'static' is not permitted on a declaration of a type', and `packed' where it packs nothing, a
%% class's key, its body and its bases read as a struct's
dr_ign_scan([], _, []) :- !.
dr_ign_scan([T|Ts], Prev, Ws) :- dr_stmt_first(Prev), dr_ign_start(T), dr_ign_match([T|Ts], Ws0, After), !, append(Ws0, Ws1, Ws), dr_ign_scan(After, tok(p, ';', 0), Ws1).
dr_ign_scan([tok(kw, K, _)|Ts], _, Ws) :- memberchk(K, [struct, union, enum, class]), dr_ign_attrs(Ts, [], _, Ts1), ( Ts1 = [tok(id, _, _), tok(p, '{', _)|Ts2] -> true ; Ts1 = [tok(p, '{', _)|Ts2] -> true ; Ts1 = [tok(id, _, _), tok(p, ':', _)|B], dr_uattr_bases(B, Ts2) ), !,   % C++'s class and its bases too (1.6.180)
    dr_skip_braces(Ts2, 1, After), dr_ign_scan(After, tok(p, '}', 0), Ws).
dr_ign_scan([T|Ts], _, Ws) :- dr_ign_scan(Ts, T, Ws).
dr_stmt_first(none).
dr_stmt_first(tok(p, P, _)) :- memberchk(P, [';', '{', '}']).
dr_ign_start(tok(id, A, _)) :- memberchk(A, ['__attribute__', '__attribute']), !.
dr_ign_start(tok(kw, K, _)) :- memberchk(K, [struct, union, enum, class]), !.
dr_ign_start(tok(_, W, _)) :- dr_ign_word(W, _).
dr_ign_word(W, s) :- memberchk(W, [static, extern, register, auto, typedef]), !.
dr_ign_word(W, t) :- memberchk(W, ['_Thread_local', '__thread', thread_local]), !.
dr_ign_word(W, q(const)) :- memberchk(W, [const, '__const', '__const__']), !.
dr_ign_word(W, q(volatile)) :- memberchk(W, [volatile, '__volatile', '__volatile__']), !.
dr_ign_word('_Atomic', q('_Atomic')).
dr_ign_word('__extension__', x).
dr_ign_word(W, x) :- memberchk(W, [inline, '_Noreturn', restrict]), \+ ccl_lang(cpp).   % an error of their own (1.6.196, the reader's), and the others' words after it
dr_ign_match(Ts0, Ws, After) :- dr_ign_leads(Ts0, Ls1, Ts1),
    (   Ts1 = [tok(kw, K, _)|Ts2], memberchk(K, [struct, union, enum, class]) -> dr_ign_attrs(Ts2, [], _, Ts3), ( Ts3 = [tok(id, _, _)|Ts4] -> Tag = yes ; Ts4 = Ts3, Tag = no ),
        ( Ts4 = [tok(p, '{', _)|Ts5] -> dr_skip_braces(Ts5, 1, Ts6), dr_ign_attrs(Ts6, [], _, Ts7) ; Ts7 = Ts4 ),
        dr_ign_leads(Ts7, Ls2, Ts8), Ts8 = [tok(p, ';', _)|After], append(Ls1, Ls2, Ls),   % the words after the body too, `struct W2 { int w; } const;', and an attribute after them, said as one before the key
        ( Tag == yes -> dr_ign_words(Ls, tag(K), Ws) ; Ws = [] )   % a record of no name declares nothing: the lowering's word alone
    ;   memberchk(l(s, typedef, _), Ls1), dr_ign_type_words(Ts1, After), dr_ign_words(Ls1, typedef, Ws) ).
dr_ign_type_words([tok(p, ';', _)|After], After) :- !.
dr_ign_type_words([tok(kw, K, _)|Ts], After) :- dr_spec_word(K), \+ memberchk(K, [struct, union, enum]), dr_ign_type_words(Ts, After).
dr_ign_leads([tok(id, A, _), tok(p, '(', _), tok(p, '(', _)|Ts], Ls, Rest) :- memberchk(A, ['__attribute__', '__attribute']), !, dr_ign_attr_names(Ts, 0, Ns, Ts1), append(Ns, Ls1, Ls), dr_ign_leads(Ts1, Ls1, Rest).
dr_ign_leads([tok(_, W, L), tok(p, P, _)|_], _, _) :- W == '_Atomic', P == '(', !, L = L, fail.
dr_ign_leads([tok(K, W, L)|Ts], Ls, Rest) :- memberchk(K, [kw, id]), dr_ign_word(W, C), !, ( C == x -> Ls = Ls1 ; C = q(Q) -> Ls = [l(q, Q, L)|Ls1] ; Ls = [l(C, W, L)|Ls1] ), dr_ign_leads(Ts, Ls1, Rest).
dr_ign_leads(Rest, [], Rest).
%% ... an attribute list's names in their order, each as it is written, to the `))' that ends the list
dr_ign_attr_names([tok(p, ')', _), tok(p, ')', _)|Rest], 0, [], Rest) :- !.
dr_ign_attr_names([tok(K, W, L)|Ts], 0, [l(a, W, L)|Ns], Rest) :- memberchk(K, [id, kw]), !, dr_ign_attr_names(Ts, 0, Ns, Rest).
dr_ign_attr_names([T|Ts], D, Ns, Rest) :- dr_tok_depth(T, D, D1), D1 >= 0, dr_ign_attr_names(Ts, D1, Ns, Rest).
dr_ign_attrs([tok(id, A, _), tok(p, '(', _), tok(p, '(', _)|Ts], Acc, Ns, Rest) :- memberchk(A, ['__attribute__', '__attribute']), !, dr_ign_attr_names(Ts, 0, Ns0, Ts1), append(Acc, Ns0, Acc1), dr_ign_attrs(Ts1, Acc1, Ns, Rest).
dr_ign_attrs(Rest, Ns, Ns, Rest).
dr_ign_words(Ls, Form, Ws) :- ( memberchk(l(s, typedef, _), Ls) -> W1 = [] ; memberchk(l(s, S, LS), Ls) -> dr_ign_w(S, LS, X1), W1 = [X1] ; W1 = [] ),
    ( memberchk(l(t, T, LT), Ls) -> dr_ign_w(T, LT, X2), W2 = [X2] ; W2 = [] ),
    ( memberchk(l(q, const, LC), Ls) -> dr_ign_w(const, LC, X3), W3 = [X3], ( memberchk(l(q, volatile, _), Ls) -> dr_ign_w(volatile, LC, X4), W4 = [X4] ; W4 = [] ) ; W3 = [], ( memberchk(l(q, volatile, LV), Ls) -> dr_ign_w(volatile, LV, w(tokw(MV, FlV), PV, _)), W4 = [w(noplace(MV, FlV), PV, LV)] ; W4 = [] ) ),   % `volatile' with no `const' beside it: clang names the const's place, which there is none of (1.6.196)
    ( memberchk(l(q, '_Atomic', LA), Ls) -> dr_ign_w('_Atomic', LA, X5), W5 = [X5] ; W5 = [] ),
    ( Form = tag(K) -> findall(w(tokw(M, ' [-Wignored-attributes]'), none, L), ( member(l(a, A, L), Ls), atomic_list_concat(['attribute \'', A, '\' is ignored, place it after "', K, '" to apply attribute to type declaration'], M) ), W6) ; W6 = [] ),
    append([W1, W2, W3, W4, W5, W6], Ws).
dr_ign_w(W, L, w(tokw(M, ' [-Wmissing-declarations]'), none, L)) :- ( ccl_lang(cpp) -> atomic_list_concat(['\'', W, '\' is not permitted on a declaration of a type'], M) ; atomic_list_concat(['\'', W, '\' ignored on this declaration'], M) ).   % clang++'s words (1.6.180)
%% A RECORD OF NO NAME AND NO DECLARATOR, C++'S (1.6.196; [class.union.anon], clang's BuildAnonymousStructOrUnion), from the file's
%% tokens: a member that is private or protected there is `anonymous struct cannot contain a private data member', a member
%% function `functions cannot be declared in an anonymous struct', a type `types cannot be declared in an anonymous struct', a
%% static object `static data member 's' not allowed in anonymous struct', a friend and a template `... can only contain
%% non-static data members', each at the member's line; then the record itself outside a
%% class, `anonymous structs and classes must be class members', and a union at namespace scope that is not static; then
%% `declaration does not declare anything' where its body is empty. And A CLASS'S MEMBER DECLARATION THAT DECLARES NOTHING, `int;',
%% `const;', and the file's. `class { int a; };' and `union { int a; private: int b; };' in a class were
%% taken with no word, and the first such struct ended the read
dr_anon_records(F, Ws) :- ccl_lang(cpp), dr_tok_file(F, Ts), dr_an_scan(Ts, none, [file], Ws), Ws \== [].
dr_an_scan([], _, _, []).
dr_an_scan([T|Ts], P, [C|Cs], Ws) :-
    ( T = tok(kw, K, L), memberchk(K, [struct, union, class]), Ts = [tok(p, '{', _)|B], dr_an_start(P), dr_group_braces(B, 0, In, Af), Af = [tok(p, ';', _)|_] -> dr_an_words(K, L, P, C, In, W0)
    ; memberchk(C, [record, file]), dr_an_start(P), dr_an_nothing([T|Ts], W0) -> true ; W0 = [] ),
    ( T = tok(p, '{', _) -> dr_an_brace(P, K1), Cs1 = [K1, C|Cs] ; T = tok(p, '}', _), Cs = [_|_] -> Cs1 = Cs ; Cs1 = [C|Cs] ),
    ( T = tok(p, '}', L9), C == record -> P1 = tok(id, '}', L9) ; dr_an_prev(P, T, P1) ), append(W0, Ws1, Ws), dr_an_scan(Ts, P1, Cs1, Ws1).   % what follows a record's brace is its declaration's, `struct G { int g; } const;'
%% what stands before a token: h(Kind) a record's or a namespace's head up to its brace, else the token
dr_an_prev(P, T, h(record)) :- T = tok(kw, K, _), memberchk(K, [struct, union, class]), P \= tok(p, '<', _), P \= tok(p, ',', _), P \= tok(kw, enum, _), !.
dr_an_prev(_, tok(kw, namespace, _), h(file)) :- !.
dr_an_prev(tok(kw, extern, _), tok(str, _, _), h(file)) :- !.
dr_an_prev(tok(kw, A, _), tok(p, ':', L), tok(p, ';', L)) :- memberchk(A, [public, private, protected]), !.   % a member after `public:' begins as one after a `;', the `int' of `enum E : int;' not
dr_an_prev(h(K), T, h(K)) :- \+ ( T = tok(p, X, _), memberchk(X, [';', '{', '}', '(', ')', '=']) ), !.
dr_an_prev(_, T, T).
dr_an_brace(h(K), K) :- !.
dr_an_brace(_, block).
dr_an_start(none).
dr_an_start(tok(p, X, _)) :- memberchk(X, [';', '{', '}']).
dr_an_start(tok(kw, static, _)).
dr_group_braces([tok(p, '}', _)|Ts], 0, [], Ts) :- !.
dr_group_braces([T|Ts], D, [T|In], R) :- dr_tok_depth(T, D, D1), dr_group_braces(Ts, D1, In, R).
dr_an_words(K, L, P, C, In, Ws) :- ( K == union -> KW = union ; KW = struct ), ( K == class -> Ac = private ; Ac = public ), dr_an_members(In, 0, [], k(KW, K), Ac, W10), partition(dr_an_static, W10, W11, W12), append(W11, W12, W1),   % a static member's word is its declaration's, before the record's own
    (   C == record -> W2 = []
    ;   K \== union -> W2 = [w(tokw('anonymous structs and classes must be class members', error), none, L)]
    ;   C == file, P \= tok(kw, static, _) -> W2 = [w(tokw('anonymous unions at namespace or global scope must be declared \'static\'', error), none, L)]
    ;   W2 = [] ),
    ( In == [], C \== record -> W3 = [w(tokw('declaration does not declare anything', ' [-Wmissing-declarations]'), none, L)] ; W3 = [] ), append([W1, W2, W3], Ws).
dr_an_members([], _, _, _, _, []).
dr_an_members([tok(kw, A, _), tok(p, ':', _)|Ts], 0, [], K, _, Ws) :- memberchk(A, [public, private, protected]), !, dr_an_members(Ts, 0, [], K, A, Ws).
dr_an_members([T|Ts], D, Cur, K, A, Ws) :- dr_tok_depth(T, D, D1),
    (   D =:= 0, T = tok(p, ';', _) -> reverse(Cur, M), dr_an_member(M, K, A, W0), append(W0, Ws1, Ws), dr_an_members(Ts, 0, [], K, A, Ws1)
    ;   D1 =:= 0, T = tok(p, '}', _), last(Cur, _), \+ dr_an_recorded(Cur) -> reverse(Cur, M), dr_an_member(M, K, A, W0), append(W0, Ws1, Ws), dr_an_members(Ts, 0, [], K, A, Ws1)
    ;   dr_an_members(Ts, D1, [T|Cur], K, A, Ws) ).
dr_an_recorded(Cur) :- last(Cur, tok(kw, K, _)), memberchk(K, [struct, union, class, enum]).
dr_an_member([tok(kw, static_assert, _)|_], _, _, []) :- !.
dr_an_member([tok(kw, W, L)|_], k(K, _), _, [W1]) :- memberchk(W, [friend, template]), !, dr_an_w(['anonymous ', K, ' can only contain non-static data members'], L, W1).
dr_an_member(M, k(K, K0), A, Ws) :- ( M = [tok(kw, W0, L0)|M1] -> true ; W0 = none, M1 = M ), ( memberchk(W0, [struct, union, class, enum]), M1 = [tok(id, _, _)|M2], ( M2 == [] ; M2 = [tok(p, X0, _)|_], memberchk(X0, ['{', ':']) ) ; W0 == enum, M1 = [tok(p, '{', _)|_], M2 = M1 ; W0 == using ), !,   % a type that it declares, with its objects or none
    dr_an_type(K, L0, W1), ( W0 \== using, append(_, [tok(p, '}', _)|M3], M2) -> dr_an_member(M3, k(K, K0), A, Ws1) ; Ws1 = [] ), Ws = [W1|Ws1].
dr_an_member(M0, k(K, K0), A, Ws) :- dr_an_outer(M0, M), ( M = [tok(kw, S, _)|_] -> true ; S = none ), dr_ar_parts(M, 0, [], Ps),
    findall(W, ( member(P, Ps), once(( append(_, [tok(id, N, L)|R], P), ( R == [] ; R = [tok(p, X, _)|_], memberchk(X, ['(', '[', '=', ':']) ) )), N \== '__attribute__',
        ( S == typedef -> dr_an_type(K, L, W) ; R = [tok(p, '(', _)|_] -> dr_an_w(['functions cannot be declared in an anonymous ', K], L, W) ; S == static -> dr_an_w(['static data member \'', N, '\' not allowed in anonymous ', K0], L, W)
        ; memberchk(A, [private, protected]), dr_an_w(['anonymous ', K, ' cannot contain a ', A, ' data member'], L, W) ) ), Ws).
%% ... the member's own tokens, what a record of no name holds between its braces left out: `struct { int a; int f() { return a; } } in;'
dr_an_outer(Ts, Out) :- ( append(A, [T|B], Ts), T = tok(p, '{', _) -> ( dr_group_braces(B, 0, _, R) -> dr_an_outer(R, R1) ; R1 = [] ), append(A, [T|R1], Out) ; Out = Ts ).
dr_an_static(w(tokw(T, _), _, _)) :- sub_atom(T, 0, _, _, 'static data member ').
dr_an_type(K, L, W) :- dr_an_w(['types cannot be declared in an anonymous ', K], L, W).
dr_an_w(Ps, L, w(tokw(T, error), none, L)) :- atomic_list_concat(Ps, T).
dr_an_nothing([tok(kw, W, L)|Ts], [w(tokw('declaration does not declare anything', ' [-Wmissing-declarations]'), none, L)]) :- memberchk(W, [const, volatile, int, char, short, long, float, double, signed, unsigned, bool, '_Bool', void, wchar_t]), dr_an_nothing_(Ts).   % `typedef int;' is dr_spec_scan/2's
dr_an_nothing_([tok(p, ';', _)|_]) :- !.
dr_an_nothing_([tok(kw, W, _)|Ts]) :- memberchk(W, [const, volatile, int, char, short, long, float, double, signed, unsigned, bool, '_Bool', void, wchar_t]), dr_an_nothing_(Ts).
%% THE ATTRIBUTES OF A TAG'S LATER DECLARATION, C'S (1.6.196; clang's checkNewAttributesAfterDef): an attribute on a declaration of
%% a tag that is defined already is dropped, `attribute declaration must precede definition [-Wignored-attributes]' at the
%% attribute with the note `previous definition is here' -- one that the definition has by its kind and one that has a word of its
%% own aside. The file's declarations are walked in their order, with the macros' bodies in place. It said nothing. A function's and
%% an object's later declarations are dr_uattr_twice/3's, which has the rule of every attribute
dr_attr_redecl(F, Ws) :- \+ ccl_lang(cpp), dr_tok_file(F, Ts0), ( member(tok(_, A, _), Ts0), memberchk(A, ['__attribute__', '__attribute']) -> true ; append(_, [tok(p, '[', _), tok(p, '[', _)|_], Ts0) -> true ; dr_macro_holds(F, attr) ), !,
    ( dr_used_macros(F, [_|_]), dr_xtok_file(F, Xs, _) -> Ts = Xs ; Ts = Ts0 ), dr_ar_split(Ts, [], Ds), dr_ar_walk(Ds, F, [], Ws), Ws \== [].
%% the file's declarations; a function's body is passed, and another brace's group is one token, its opening
dr_ar_split([], _, []).
dr_ar_split([T|Ts], Cur, Ds) :-
    (   T = tok(p, ';', _) -> reverse(Cur, Dt), Ds = [Dt|Ds1], dr_ar_split(Ts, [], Ds1)
    ;   T = tok(p, '{', _), Cur = [tok(p, ')', _)|_], \+ memberchk(tok(p, '=', _), Cur) -> dr_skip_braces(Ts, 1, Ts1), dr_ar_split(Ts1, [], Ds)
    ;   T = tok(p, '{', _) -> dr_skip_braces(Ts, 1, Ts1), dr_ar_split(Ts1, [T|Cur], Ds)
    ;   dr_ar_split(Ts, [T|Cur], Ds) ).
%% ... the tag that one declares alone or defines, its name, line, whether it defines it, and its attributes
dr_ar_tag(Dt, N, L, Df, TAs) :- dr_ar_strip(Dt, 0, Ts, As0), append(_, [tok(kw, K, _), tok(id, N, L)|R], Ts), memberchk(K, [struct, union, enum]), ( R = [tok(p, '{', _)|_] -> Df = yes ; R == [], Ts = [_, _], Df = no ), !, findall(A-LT, member(at(1, A, LT), As0), TAs).
%% the tokens without the attributes, each attribute with the count of the tokens before it, at(Count, Name, Line)
dr_ar_strip([], _, [], []).
dr_ar_strip([tok(id, A, _), tok(p, '(', _), tok(p, '(', _)|Ts], I, Out, As) :- memberchk(A, ['__attribute__', '__attribute']), dr_uattr_take(Ts, 0, In, [tok(p, ')', _)|Ts1]), !,
    dr_uattr_gitems(In, Its), findall(at(I, N, L), ( member(It, Its), arg(1, It, N), arg(2, It, L) ), A0), append(A0, As1, As), dr_ar_strip(Ts1, I, Out, As1).
dr_ar_strip([tok(p, '[', _), tok(p, '[', L)|Ts], I, Out, As) :- dr_io_close(Ts, 0, ']', [tok(p, ']', _)|Ts1]), !, append(In, [tok(p, ']', _), tok(p, ']', _)|Ts1], Ts),
    dr_uattr_list(In, Bs), findall(at(I, N, L1), ( member(b(G, N, L1), Bs), memberchk(G, [gnu, '__gnu__']) ), A0), append(A0, As1, As), dr_ar_strip(Ts1, I, Out, As1).
dr_ar_strip([T|Ts], I, [T|Out], As) :- I1 is I + 1, dr_ar_strip(Ts, I1, Out, As).
dr_ar_parts([], _, Cur, [P]) :- reverse(Cur, P).
dr_ar_parts([T|Ts], D, Cur, Ps) :- ( D =:= 0, T = tok(p, ',', _) -> reverse(Cur, P), Ps = [P|Ps1], dr_ar_parts(Ts, D, [], Ps1) ; ( T = tok(p, '{', _) -> D1 = D ; dr_tok_depth(T, D, D1) ), dr_ar_parts(Ts, D1, [T|Cur], Ps) ).
dr_ar_walk([], _, _, []).
dr_ar_walk([D|Ds], F, St0, Ws) :- ( catch(dr_ar_tag(D, N, L, Df, As), _, fail) -> dr_ar_one(N, L, Df, As, F, St0, St, W0) ; St = St0, W0 = [] ), append(W0, Ws1, Ws), dr_ar_walk(Ds, F, St, Ws1).
dr_ar_one(N, _, _, As, F, St, St, Ws) :- memberchk(s(N, DL, Old), St), !, findall(W, ( member(A-LT, As), dr_ar_late(A, Old), dr_uattr_emit('attribute declaration must precede definition', ' [-Wignored-attributes]', LT, W0), dr_ar_note(F, DL, W0, W) ), Ws).
dr_ar_one(N, L, yes, As, _, St, [s(N, DL, As)|St], []) :- !, dr_line_file(L, DL).
dr_ar_one(_, _, _, _, _, St, St, []).
dr_ar_note(F, DL, w(mnoted(TW, Ns), P, L), w(mnoted(TW, Ns1), P, L)) :- !, append(Ns, [t(F, DL, 'previous definition is here')], Ns1).
dr_ar_note(F, DL, w(TW, P, L), w(mnoted(TW, [t(F, DL, 'previous definition is here')]), P, L)).
%% an attribute that a tag's later declaration loses: none that the definition has, none of a word of its own
dr_ar_late(A, Old) :- atom(A), dr_attr_name_norm(g, A, N), \+ ( member(B-_, Old), dr_attr_name_norm(g, B, N) ), \+ dr_uattr_word(g, A, _, _).
%% ... the parameters of each function's declarator

%% the declarators after the specifiers, to the `;' or the function's body
dr_spec_scan([], []) :- !.
dr_spec_scan([tok(kw, typedef, L)|Ts], Ws) :- dr_typedef_nameless(Ts), \+ dr_typedef_spans_include(L, Ts), !, Ws = [w(tokw('typedef requires a name', ' [-Wmissing-declarations]'), none, L)|Ws1], dr_spec_scan(Ts, Ws1).
dr_spec_scan([T|Ts], Ws) :- dr_spec_tok(T), !, dr_spec_run([T|Ts], Run, Rest), dr_run_dups(Run, [], Ws, Ws1), dr_spec_scan(Rest, Ws1).
dr_spec_scan([_|Ts], Ws) :- dr_spec_scan(Ts, Ws).
dr_spec_tok(tok(id, _, _)) :- !.
dr_spec_tok(tok(kw, K, _)) :- dr_spec_word(K).
dr_spec_word(K) :- memberchk(K, [const, volatile, restrict, '__restrict', '__restrict__', static, extern, inline, '__inline', '__inline__', unsigned, signed, short, long, int, char, float, double, void, '_Bool', bool,
    struct, union, enum, typedef, register, auto, '_Atomic', '_Noreturn', '_Thread_local', '__thread', constexpr, thread_local, mutable, virtual, explicit, friend, typename, class, '__extension__', '__signed__', '__const',
    '__volatile__', wchar_t, char8_t, char16_t, char32_t, '__int128', '_Complex']).
dr_spec_run([T|Ts], [T|Run], Rest) :- dr_spec_tok(T), !, dr_spec_run(Ts, Run, Rest).
dr_spec_run(Rest, [], Rest).
dr_run_dups([], _, Ws, Ws).
dr_run_dups([tok(_, W, L)|Ts], Seen, Ws, Ws0) :- dr_dup_word(W), !,
    ( memberchk(W, Seen) -> atomic_list_concat(['duplicate \'', W, '\' declaration specifier'], M), Ws = [w(tokw(M, ' [-Wduplicate-decl-specifier]'), none, L)|Ws1], dr_run_dups(Ts, Seen, Ws1, Ws0) ; dr_run_dups(Ts, [W|Seen], Ws, Ws0) ).
dr_run_dups([_|Ts], Seen, Ws, Ws0) :- dr_run_dups(Ts, Seen, Ws, Ws0).
dr_dup_word(W) :- atom(W), memberchk(W, [const, volatile, restrict, static, extern, inline, unsigned, signed, short, register, typedef]).
dr_typedef_nameless(Ts) :- dr_typedef_body(Ts, 0, Body0), exclude(dr_fn_word, Body0, BodyQ), BodyQ \== [], exclude(dr_cv_word, BodyQ, Body1), ( Body1 == [] -> Body = BodyQ ; Body = Body1 ),   % (`typedef volatile struct S;' too, 1.6.214)
    (   last(Body, tok(p, '}', _)) -> true
    ;   Body = [tok(kw, K0, _), tok(id, _, _)], memberchk(K0, [struct, union, enum]) -> true   % a tag alone, `typedef struct S;', and a typedef's name alone, `typedef T;' (1.6.124)
    ;   Body = [tok(id, _, _)] -> true
    ;   forall(member(T, Body), ( T = tok(kw, K, _), dr_spec_word(K) )) ).
dr_cv_word(tok(kw, W, _)) :- memberchk(W, [const, volatile]).
dr_fn_word(tok(_, W, _)) :- memberchk(W, [inline, '_Noreturn', static, extern, register, restrict]).   % words that no typedef has, each its own error (1.6.196)
dr_typedef_body([tok(p, ';', _)|_], 0, []) :- !.
dr_typedef_body([T|Ts], D, [T|Body]) :- dr_tok_depth(T, D, D1), D1 >= 0, dr_typedef_body(Ts, D1, Body).
%% ... but not where an #include stands among its lines (1.6.126): its file's text, which the run puts in place (pp_top_inner/0),
%% may hold the name -- `typedef', then `#include "ty.inc"', then `num;' said the word, where clang reads `typedef unsigned long num;'
dr_typedef_spans_include(L, Ts) :- nb_current('$dr_inc_lines', ILs), ILs \== [], memberchk(tok(p, ';', L2), Ts), member(IL, ILs), IL >= L, IL =< L2, !.
dr_inc_lines(F, ILs) :- dr_raw_tokens(F, Ts), findall(L, ( member(tok(pp, Text, L), Ts), atom(Text), sub_atom(Text, 0, _, _, '#'), sub_atom(Text, _, _, _, include) ), ILs).
%% ... the lines that a `#if 0' group holds, to the #else, #elif or #endif that ends it
dr_if0_lines(F, Rs) :- dr_raw_tokens(F, Ts), findall(D-L, ( member(tok(pp, Text, L), Ts), dr_pp_dir(Text, D) ), Ds), dr_if0_walk(Ds, Rs).
dr_pp_dir(Text, D) :- atom(Text), atom_codes(Text, [0'#|Cs]), atom_codes(A, Cs), atomic_list_concat(Ws0, ' ', A), exclude(==(''), Ws0, [W|As]),
    (   W == if, As = [A0|_], ( A0 == '0' ; A0 == 0 ) -> D = if0 ; memberchk(W, [if, ifdef, ifndef]) -> D = open ; memberchk(W, [else, elif, elifdef, elifndef]) -> D = mid ; W == endif -> D = close ).
dr_if0_walk([], []).
dr_if0_walk([if0-L|Ds], [L-L2|Rs]) :- !, dr_if0_end(Ds, 0, L2, Rest), dr_if0_walk(Rest, Rs).
dr_if0_walk([_|Ds], Rs) :- dr_if0_walk(Ds, Rs).
dr_if0_end([], _, 1000000000, []).
dr_if0_end([D-L|Ds], N, L2, Rest) :- ( memberchk(D, [if0, open]) -> N1 is N + 1, dr_if0_end(Ds, N1, L2, Rest) ; D == close, N > 0 -> N1 is N - 1, dr_if0_end(Ds, N1, L2, Rest) ; N =:= 0 -> L2 = L, Rest = Ds ; dr_if0_end(Ds, N, L2, Rest) ).
dr_in_if0(Rs, w(_, _, L)) :- member(A-B, Rs), L > A, L < B, !.
%% AN ATTRIBUTE THAT CLANG DOES NOT KNOW (1.6.167; clang's Sema::DiagnoseUnknownAttribute, -Wunknown-attributes): `unknown
%% attribute 'unsed' ignored; did you mean 'unused'?' at the name's line, for a name of GNU's `__attribute__((...))' as it is
%% written and for one of the brackets' `[[...]]' by its normal form, `gnu::unsed', in C at every level and in C++, C++17's
%% `[[using gnu: a, b]]' among them. What is known is clang 23's own answer for the language and the machine
%% (library/ccl_attrs.pl, by module/gen-attrs.pl: `interrupt' is x86-64's, `[[likely]]' C++'s), a name `__x__' looked up as `x'
%% where clang normalizes it -- GNU's syntax, and the brackets' with no scope, `gnu' or `clang', the scopes `__gnu__', `_Clang'
%% and `__clang__' theirs. The nearest name is clang's SimpleTypoCorrection (dr_typo_correct/3) over every spelling in clang's
%% own order, and it is said only where clang has that attribute in this syntax and scope: `hott' is `host' after
%% `__attribute__((', nothing after `[[gnu::'. A scope that is none of clang's is corrected the same way, `gnuu::noreturn' to
%% `gnu::noreturn', and the name is then normalized under the corrected scope. A name that a macro writes or is given is said
%% with clang's note `expanded from macro' (the bodies in place, dr_xtok_file/3, where a macro of the file holds an attribute
%% or takes one in its arguments; else a list that names a macro is put in place alone, dr_uattr_inner/3), so a list in an
%% argument that its macro drops or makes a string says none. A group that the preprocessor skipped says none
%% ('$pp_skipped', the lines of this file's run): `#elif defined(__clang__)' after a GCC branch is the usual place of a
%% GCC-only attribute. A file that the store served had no run, and no word at the build that kept it: its tokens are not
%% read. Every such attribute was dropped with no word
dr_uattr_warns(F, Ws) :- nb_current('$pp_skipped_of', F0), F0 == F, ( nb_current('$pp_skipped', Sk) -> true ; Sk = [] ), dr_uattr_warns(F, Sk, Ws).
dr_uattr_warns(F, Sk, Ws) :- dr_tok_file(F, Ts), dr_uattr_any(Ts, F),
    ( dr_uattr_whole(F, Ts), catch(dr_xtok_file(F, Xs0, _), _, fail) -> Local = no ; Xs0 = Ts, Local = yes ), ( dr_uattr_apple(Xs0) -> dr_uattr_apple(Xs0, Xs) ; Xs = Xs0 ),
    ( nb_current('$dr_attrs', yes) -> true ; ensure_loaded(library(ccl_attrs)), nb_setval('$dr_attrs', yes) ),
    ( catch(dr_uattr_decls(Xs, Sk, Marks), _, fail) -> true ; Marks = [] ),
    dr_uattr_twice(Marks, Local, Tw), dr_uattr_scan(Xs, Local, Marks, Tw, Ws0), Ws0 \== [], exclude(dr_in_skipped(Sk), Ws0, Ws1), dr_said_order(Ws1, 0, Ws).
%% ... IN THE ORDER THAT CLANG SAYS THEM (1.6.196): a declaration of several lines has its parse's word of a later line before the
%% declaration's of an earlier one, and the words of the file are merged by their lines: such a word stands at the line of the word
%% before it, w(ord(Line, Word), Place, AtLine), and takes its own back when it is said (dr_said_lines/2)
dr_said_order([], _, []).
dr_said_order([w(X, P, L)|Ws], M, [W|Ws1]) :- ( integer(L), L < M -> W = w(ord(L, X), P, M), M1 = M ; W = w(X, P, L), ( integer(L) -> M1 = L ; M1 = M ) ), dr_said_order(Ws, M1, Ws1).
dr_said_lines(Ws0, Ws) :- findall(W, ( member(W0, Ws0), ( W0 = w(ord(L, X), P, _) -> W = w(X, P, L) ; W = W0 ) ), Ws).
dr_in_skipped(Sk, w(_, _, L)) :- integer(L), member(s(A, B), Sk), L >= A, L < B, !.
%% an attribute's opening among the file's own tokens, or in the body of a macro that the file names
dr_uattr_any(Ts, _) :- dr_uattr_open(Ts), !.
dr_uattr_any(_, F) :- dr_macro_holds(F, attr), !.
dr_uattr_any(Ts, _) :- dr_uattr_apple(Ts).
%% ... AND A DARWIN TARGET'S `__weak' (1.6.196), a macro of `__attribute__((objc_gc(weak)))' that clang defines, in the attribute's
%% place under its own name, which clang's words say
dr_uattr_apple(Ts) :- memberchk(tok(id, '__weak', _), Ts), catch(pp_os(darwin), _, fail), \+ catch(dr_macro_body('__weak', _, _), _, fail), !.
dr_uattr_apple([], []).
dr_uattr_apple([tok(id, '__weak', L)|Ts], [tok(id, '__attribute__', L), tok(p, '(', L), tok(p, '(', L), tok(id, '__weak', L), tok(p, '(', L), tok(id, weak, L), tok(p, ')', L), tok(p, ')', L), tok(p, ')', L)|Rs]) :- !, dr_uattr_apple(Ts, Rs).
dr_uattr_apple([T|Ts], [T|Rs]) :- dr_uattr_apple(Ts, Rs).
dr_uattr_open(Ts) :- member(tok(id, A, _), Ts), memberchk(A, ['__attribute__', '__attribute']), !.
dr_uattr_open(Ts) :- append(_, [tok(p, '[', _), tok(p, '[', _)|_], Ts), !.
%% the whole file is put in place where a macro of the file writes an attribute, or a call of one holds an attribute's opening
%% among its arguments, which the macro may drop
dr_uattr_whole(F, _) :- dr_macro_holds(F, attr), !.
dr_uattr_whole(_, Ts) :- append(_, [tok(id, M, _), tok(p, '(', _)|R], Ts), dr_macro_body(M, Ps, _), Ps \== obj, dr_args_rest(R, 0, [], [], As, _), member(A, As), dr_uattr_open(A), !.
%% dr_uattr_scan(+Tokens, +Local, +Marks, -Words): each list's words -- ws(Id, Declarators, Index, Tagged), the list of a
%% declaration that the walk told with its mark's numbers (dr_uattr_decls/3), each word under its time: p, the parse's; g, GCC's
%% position; t and u, the type's, once and of each declarator; s, the declaration's; o, one whose time no probe settled -- then
%% in clang's order (dr_uattr_assemble/2)
dr_uattr_scan(Ts, Local, Marks, Tw, Ws) :- nb_setval('$dr_uattr_depth', []), nb_setval('$dr_uattr_key', no), nb_setval('$dr_uattr_after', no), dr_uattr_scan_(Ts, Local, Marks, [], Es0), dr_uattr_twice_in(Es0, Tw, Es), dr_uattr_assemble(Es, Ws).
dr_uattr_scan_([], _, _, _, []) :- !.
dr_uattr_scan_([tok(id, A, _), tok(p, '(', _), tok(p, '(', _)|Ts], Local, Marks, Kept0, [ws(Id, K, I, Tagged)|Es]) :- memberchk(A, ['__attribute__', '__attribute']), dr_uattr_take(Ts, 0, In, Rest), !,
    ( Marks = [In0-m(Sub0, Id0, K0, I0, G0)|Marks1], In0 == In -> Sub = Sub0, Id = Id0, K = K0, I = I0, G = G0 ; Sub = none, Id = none, K = 1, I = 0, G = no, Marks1 = Marks ),   % the list of a declaration whose subject the walk told
    dr_uattr_kept_in(Kept0, Id, I, Ks0),                                                                                                                                   % ... and the attributes that its earlier lists gave it
    dr_uattr_cur(Sub, Id, I), ( Rest = [_|Rest1], dr_uattr_lists(Rest1, _, Rest2), dr_uattr_alone(Rest2) -> nb_setval('$dr_uattr_alone', yes) ; nb_setval('$dr_uattr_alone', no) ),
    dr_uattr_inner(Local, In, XIn), dr_uattr_gitems(XIn, Items), dr_uattr_subj_words(Sub, dr_uattr_item_words(Items, G), Ks0, Ks, Tagged),
    dr_uattr_kept_out(Kept0, Id, I, Ks, Kept), dr_uattr_scan_(Rest, Local, Marks1, Kept, Es).
dr_uattr_scan_([tok(p, '[', _), tok(p, '[', _)|Ts], Local, Marks, Kept0, [ws(Id, K, I, Ws0)|Es]) :- dr_uattr_close(Ts, 0, In, Rest), !,
    ( Marks = [In0-m(Sub0, Id0, K0, I0, _)|Marks1], In0 == brk(In) -> Sub = Sub0, Id = Id0, K = K0, I = I0 ; Sub = none, Id = none, K = 1, I = 0, Marks1 = Marks ),   % ... the brackets' list of a declaration (1.6.196)
    dr_uattr_kept_in(Kept0, Id, I, Ks0), dr_uattr_cur(Sub, Id, I),
    dr_uattr_inner(Local, In, XIn),
    (   nb_getval('$dr_uattr_depth', Ds), dr_uattr_list(In, RNs), member(b(S, _, LT), RNs), dr_uattr_num_scope(S) -> dr_uattr_scope_stop(Ds, LT, Ws0), Ks = Ks0
    ;   memberchk(Sub-Mw, [misplaced-'misplaced attributes; expected attributes here', noplace-'an attribute list cannot appear here']), In = [tok(_, _, LT)|_] -> dr_uattr_emit(Mw, error, LT, X0), Ws0 = [s(X0)], Ks = Ks0
    ;   ( dr_uattr_blist(XIn, Is) -> true ; Is = [] ), dr_uattr_subj_words(Sub, dr_uattr_bwords(Is), Ks0, Ks, Ws0) ),
    ( Id == none -> Kept = Kept0 ; dr_uattr_kept_out(Kept0, Id, I, Ks, Kept) ), dr_uattr_scan_(Rest, Local, Marks1, Kept, Es).
dr_uattr_scan_([T|Ts], Local, Marks, Kept, Es) :- ( ( T = tok(p, '}', _) ; T = tok(kw, KW, _), memberchk(KW, [struct, union, enum, class]) ) -> nb_setval('$dr_uattr_after', yes) ; nb_current('$dr_uattr_after', yes) -> nb_setval('$dr_uattr_after', no) ; true ), dr_uattr_brace_note(T), dr_uattr_scan_(Ts, Local, Marks, Kept, Es).
%% ... by the subject; a list before declarators of two subjects, `__attribute__((packed)) int f(int), v;', has each one's words
%% (1.6.196, mix(Subjects))
dr_uattr_subj_words(mix(Subs), G, Ks0, Ks, Ts) :- !, findall(Ks1-Ts1, ( nth1(J, Subs, Sub), dr_uattr_mix_fi(J), dr_uattr_subj_words(Sub, G, Ks0, Ks1, Ts0), findall(T, ( member(T0, Ts0), ( T0 = p(_) -> J =:= 1, T = T0 ; T0 = d(_, _) -> T = T0 ; T0 =.. [_, X], T = d(J, X) ) ), Ts1) ), KTs),
    KTs = [Ks-_|_], findall(T, ( member(_-Ts1, KTs), member(T, Ts1) ), Ts).
dr_uattr_subj_words(Sub, dr_uattr_item_words(Items, G), Ks0, Ks, Ts) :- !, dr_uattr_iwords(Items, Sub, G, Ks0, Ks, Ts).
dr_uattr_subj_words(Sub, dr_uattr_bwords(Is), Ks0, Ks, Ts) :- dr_uattr_bwords(Is, Sub, Ks0, Ks, Ts).
dr_uattr_mix_fi(J) :- ( nb_current('$dr_uattr_fnfi', fis(Fs)), nth1(J, Fs, Fi) -> true ; Fi = none ), b_setval('$dr_uattr_fnfi', Fi).
%% ... what the walk told of the list's declaration: a function's type (1.6.181), the declarators' types and names, a thread's object
dr_uattr_cur(Sub, Id, I) :-
    ( ( Sub == function ; Sub = mix(_) ), nb_current('$dr_uattr_fis', Fis), memberchk(Id-Fi0, Fis) -> ( Fi0 = fis(Fs), I >= 1 -> nth1(I, Fs, Fi) ; Fi = Fi0 ), nb_setval('$dr_uattr_fnfi', Fi) ; nb_setval('$dr_uattr_fnfi', none) ),
    ( nb_current('$dr_uattr_tys', Tys0), memberchk(Id-DTs, Tys0) -> nb_setval('$dr_uattr_cur_ty', ty(I, DTs)) ; nb_setval('$dr_uattr_cur_ty', none) ), ( nb_current('$dr_uattr_names', Nms0), memberchk(Id-DNs, Nms0) -> nb_setval('$dr_uattr_cur_nm', nm(I, DNs)) ; nb_setval('$dr_uattr_cur_nm', none) ), ( nb_current('$dr_uattr_thrs', Thrs), memberchk(Id, Thrs) -> nb_setval('$dr_uattr_thr', yes) ; nb_setval('$dr_uattr_thr', no) ).
%% THE WORDS OF TWO DECLARATIONS OF ONE NAME (1.6.196; clang's Sema::mergeDeclAttributes, MergeFunctionDecl, MergeVarDecl and
%% checkNewAttributesAfterDef, each a later declaration's at its file's scope, tw(Id, J, Words)): a calling convention that the
%% earlier has not or has otherwise, `function declared 'ms_abi' here was previously declared without calling convention', and
%% `regparm''s; `'internal_linkage' attribute does not appear on the first declaration', `error''s and `warning''s; two attributes
%% that are not compatible, the second's word with the first's note (ccl_attr_pair/6); `visibility does not match previous
%% declaration' and a section's; and, after a definition that has it not, `attribute declaration must precede definition' of the
%% names of which clang 23 says so (dr_uattr_late/2). An attribute that has a word of its own is none of the declaration's. Each
%% such error built with no word. st(LastPlace, Def, Attributes, Convention) is a name's state, each attribute a(Name, Written,
%% Place, Values)
dr_uattr_twice(Marks, Local, Tw) :- nb_current('$dr_uattr_dcls', Ds0), reverse(Ds0, Ds), findall(K, member(dc(_, _, K, _, _, _, _), Ds), Ks0), msort(Ks0, Ks), dr_uattr_dups(Ks, Dup), Dup \== [], !, dr_uattr_twice_(Ds, Dup, Marks, Local, [], Tw).
dr_uattr_twice(_, _, []).
dr_uattr_dups([A, B|T], Ds) :- ( A == B -> Ds = [A|Ds1] ; Ds = Ds1 ), !, dr_uattr_dups([B|T], Ds1).
dr_uattr_dups(_, []).
dr_uattr_twice_([], _, _, _, _, []).
dr_uattr_twice_([dc(Id, J, Key0, NL, Kind, Df, Pk)|Ds], Dup, Marks, Local, Sts, Tw) :- memberchk(Key0, Dup), !, dr_uattr_dcl_attrs(Id, J, Kind, Marks, Local, As0), partition(dr_uattr_is_cc, As0, Ccs, As),
    ( Kind == function, ccl_lang(c), ( memberchk(a(overloadable, _, _, _), As) -> Ov = yes ; Ov = no, memberchk(o(Key0, _, yes, _), Sts) ) -> Key0 = k(Nm, Ns, _), Key = k(Nm, Ns, Pk) ; Ov = no, Key = Key0 ),   % C's overloads are functions of their own
    findall(X, dr_uattr_ovl_word(Key0, Pk, Ov, NL, Sts, X), Ws0),
    (   member(s(Key, Kind, st(Pl, Def, Old, Cc0)), Sts) -> findall(X, dr_uattr_twice_word(Kind, As, Ccs, NL, st(Pl, Def, Old, Cc0), X), Ws1), Cc0 = c(FL, FA, Cur0), ( Ws1 == [], Ccs = [a(CN, _, _, _)|_] -> dr_uattr_cc_name(CN, Cur) ; Cur = Cur0 ), Cc = c(FL, FA, Cur),
        findall(A, ( member(A, As), A = a(N, _, _, _), \+ memberchk(a(N, _, _, _), Old), \+ dr_uattr_dropped_late(Kind, Def, N) ), New), append(Old, New, All), ( Df == no -> Def1 = Def ; Def = def(_) -> Def1 = Def ; Def1 =.. [Df, NL] )
    ;   Ws1 = [], All = As, ( Ccs = [a(CN, _, _, _)|_] -> dr_uattr_cc_name(CN, Cur), FA = Cur ; FA = none, Cur = cdecl ), Cc = c(NL, FA, Cur), ( Df == no -> Def1 = none ; Def1 =.. [Df, NL] ) ),
    append(Ws0, Ws1, Ws), ( Ws == [] -> Tw = Tw1 ; Tw = [tw(Id, J, Ws)|Tw1] ), ( member(w(mnoted(tokw(MsgE, error), _), _, _), Ws), sub_atom(MsgE, 0, _, _, 'function declared') -> Sts1 = Sts ; Sts1 = [s(Key, Kind, st(NL, Def1, All, Cc)), o(Key0, Pk, Ov, NL)|Sts] ),   % one that is in error by its type is not merged
    dr_uattr_twice_(Ds, Dup, Marks, Local, Sts1, Tw1).
dr_uattr_twice_([_|Ds], Dup, Marks, Local, Sts, Tw) :- dr_uattr_twice_(Ds, Dup, Marks, Local, Sts, Tw).
dr_uattr_is_cc(a(N, _, _, _)) :- dr_uattr_fntype_attr(N), \+ memberchk(N, [noreturn, regparm, nocf_check, no_caller_saved_registers]), !.
%% ... a declaration's attributes, its head's and its own, of GNU's syntax and of the brackets', each that no word of its own drops
dr_uattr_dcl_attrs(none, _, _, _, _, []) :- !.   % (a declaration with no list)
dr_uattr_dcl_attrs(Id, J, Kind, Marks, Local, As) :- findall(a(N, W, LT, Vs), ( member(In-m(Sub, Id, _, I, _), Marks), ( I =:= 0 -> true ; I =:= J ), \+ Sub = fptr(_, _), ( In = brk(In1) -> dr_uattr_inner(Local, In1, XIn), dr_uattr_blist(XIn, Bs), member(bi(S0, N0, LT, Form, ALT, Vs), Bs), dr_attr_scope_norm(S0, S), memberchk(S, [gnu, clang]), dr_attr_name_norm(b(S), N0, N), atom_concat('gnu::', N, W1), W = W1 ; dr_uattr_inner(Local, In, XIn), dr_uattr_gitems(XIn, Is), member(it(W, LT, Form, ALT, Vs), Is), atom(W), dr_attr_name_norm(g, W, N) ),
    dr_uattr_cur(Kind, Id, J), dr_uattr_iwords([it(N, LT, Form, ALT, Vs)], Kind, no, [], _, Own), \+ ( member(T, Own), T \= z(_, _) ) ), As).
dr_uattr_twice_word(function, _, [a(N, _, _, _)|_], NL, st(_, _, _, c(FL, FA, Cur)), X) :- dr_uattr_cc_name(N, C), C \== Cur, ( FA == none -> atomic_list_concat(['function declared \'', C, '\' here was previously declared without calling convention'], M) ; atomic_list_concat(['function declared \'', C, '\' here was previously declared \'', FA, '\''], M) ),   % held to the last, told by the first
    dr_uattr_two_emit(M, error, NL, 'previous declaration is here', FL, X).
dr_uattr_twice_word(Kind, As, _, NL, st(Pl, Def, Old, _), X) :- member(a(N, W, LT, Vs), As), findall(V, member(v(V, _), Vs), Vs1), \+ ( memberchk(a(N, _, _, Vs0), Old), findall(V, member(v(V, _), Vs0), Vs2), Vs1 == Vs2 ),
    findall(WO-LO, member(a(_, WO, LO, _), Old), Ks0), findall(X0, dr_uattr_twice_rule(Kind, N, W, LT, Vs, NL, Pl, Def, Old, Ks0, X0), Xs), member(X, Xs).
%% ... C's overloadable after a declaration of the same parameters that has it not, `int h(int); int h(int) __attribute__((overloadable));'
%% (the other order is the read's word)
dr_uattr_ovl_word(k(Nm, Ns, Q), Pk, yes, NL, Sts, X) :- ccl_lang(c), memberchk(o(k(Nm, Ns, Q), Pk, no, Pl), Sts),
    atomic_list_concat(['redeclaration of \'', Nm, '\' must not have the \'overloadable\' attribute'], T), dr_uattr_two_emit(T, error, NL, 'previous unmarked overload of function is here', Pl, X).
dr_uattr_twice_rule(Kind, N, _, LT, _, _, _, def(DL), Old, _, X) :- dr_uattr_dropped_late(Kind, def(DL), N), \+ memberchk(a(N, _, _, _), Old), !, dr_uattr_two_emit('attribute declaration must precede definition', ' [-Wignored-attributes]', LT, 'previous definition is here', DL, X).   % the attribute is dropped, before it is held to another
dr_uattr_twice_rule(Kind, N, W, LT, _, NL, Pl, Def, Old, Ks0, X) :- dr_uattr_pair_words(Kind, W, LT, Ks0, _, Ws), !, ( member(X, Ws) ; N == internal_linkage, dr_uattr_twice_rule(none, N, N, LT, [], NL, Pl, Def, Old, [], X) ).
dr_uattr_twice_rule(_, N, _, LT, _, _, _, _, Old, _, X) :- memberchk(N, [visibility, section]), memberchk(a(N, _, LO, _), Old), !, atomic_list_concat([N, ' does not match previous declaration'], M), ( N == section -> Fl = ' [-Wsection]' ; Fl = error ), dr_uattr_two_emit(M, Fl, LT, 'previous attribute is here', LO, X).
dr_uattr_twice_rule(function, regparm, _, _, [v(V, _)|_], NL, Pl, _, Old, _, X) :- !, ( memberchk(a(regparm, _, _, [v(V0, _)|_]), Old) -> atomic_list_concat(['function declared with regparm(', V, ') attribute was previously declared with the regparm(', V0, ') attribute'], M) ; atomic_list_concat(['function declared with regparm(', V, ') attribute was previously declared without the regparm attribute'], M) ),
    dr_uattr_two_emit(M, error, NL, 'previous declaration is here', Pl, X).
dr_uattr_twice_rule(function, no_caller_saved_registers, _, _, _, NL, Pl, _, _, _, X) :- !, dr_uattr_two_emit('function declared with \'no_caller_saved_registers\' attribute was previously declared without the \'no_caller_saved_registers\' attribute', error, NL, 'previous declaration is here', Pl, X).
dr_uattr_twice_rule(_, N, _, _, _, NL, Pl, _, Old, _, X) :- memberchk(N, [internal_linkage, error, warning]), \+ memberchk(a(N, _, _, _), Old), atomic_list_concat(['\'', N, '\' attribute does not appear on the first declaration'], M), dr_uattr_two_emit(M, error, NL, 'previous declaration is here', Pl, X).
dr_uattr_twice_rule(object, section, _, _, _, NL, Pl, Def, Old, _, X) :- Def \= def(_), \+ memberchk(a(section, _, _, _), Old), dr_uattr_two_emit('section attribute is specified on redeclared variable', ' [-Wsection]', NL, 'previous declaration is here', Pl, X).
dr_uattr_dropped_late(Kind, def(_), N) :- dr_uattr_late(Kind, Ns), memberchk(N, Ns), !.
dr_uattr_cc_name(N, C) :- ( N == sysv_abi -> C = cdecl ; C = N ).
dr_uattr_two_emit(M, Fl, LT, NoteText, LN, X) :- dr_uattr_emit(M, Fl, LT, X0), nb_current('$pp_skipped_of', F), dr_line_file(LN, L), ( integer(LN) -> MNs = [] ; dr_arg_notes(LN, plain, MNs) ), Ns = [t(F, L, NoteText)|MNs],
    ( X0 = w(mnoted(TW, Ns0), Q, L0) -> append(Ns0, Ns, Ns1), X = w(mnoted(TW, Ns1), Q, L0) ; X0 = w(TW, Q, L0), X = w(mnoted(TW, Ns), Q, L0) ).
%% ... the names of which clang 23 says it, asked with each name that it knows, of a function's definition and of an object's
dr_uattr_late(function, [
    acquire_capability, acquire_shared_capability, aligned, always_inline, amdgpu_kernel, analyzer_noreturn, annotate,
    assert_capability, assert_exclusive_lock, assert_shared_capability, assert_shared_lock, availability,
    btf_decl_tag, carries_dependency, cf_audited_transfer, cf_unknown_transfer, cfi_canonical_jump_table,
    clspv_libclc_builtin, cold, const, constructor, convergent, coro_disable_lifetimebound, coro_wrapper, deprecated,
    destructor, device_kernel, disable_sanitizer_instrumentation, disable_tail_calls,
    exclude_from_explicit_instantiation, exclusive_lock_function, flatten, force_align_arg_pointer, function_return,
    hot, leaf, may_alias, min_vector_width, minsize, no_address_safety_analysis, no_builtin, no_instrument_function,
    no_outline, no_profile_instrument_function, no_sanitize, no_sanitize_address, no_sanitize_memory,
    no_sanitize_thread, no_speculative_load_hardening, no_split_stack, no_stack_protector, no_thread_safety_analysis,
    noconvergent, nodebug, noduplicate, noinline, nomerge, nonnull, not_tail_called, nouwtable, nvptx_kernel, optnone,
    overloadable, patchable_function_entry, personality, pure, release_capability, release_generic_capability,
    release_shared_capability, retain, returns_twice, section, selectany, shared_lock_function,
    speculative_load_hardening, suppress, swift_private, target, unavailable, unlock_function, unsafe_buffer_usage,
    unused, used, visibility, warn_unused_result, weak, weak_import, xray_always_instrument, xray_never_instrument,
    zero_call_used_regs]).
dr_uattr_late(object, [
    aligned, always_destroy, annotate, availability, btf_decl_tag, common, deprecated,
    disable_sanitizer_instrumentation, exclude_from_explicit_instantiation, guarded_var, internal_linkage,
    loader_uninitialized, may_alias, mode, model, no_address_safety_analysis, no_destroy, no_sanitize,
    no_sanitize_address, nocommon, nodebug, retain, section, selectany, suppress, swift_private, unavailable, unused,
    used, visibility, weak, weak_import]).
%% ... each among the words of its own declaration, the last of them
dr_uattr_twice_in(Es, [], Es) :- !.
dr_uattr_twice_in(Es0, [tw(Id, J, Ws)|Tw], Es) :- findall(z(J, W), member(W, Ws), Zs), ( append(E1, [ws(Id0, K, I, Tg0)|E2], Es0), Id0 == Id -> ( dr_uattr_tw_late(Ws) -> exclude(dr_uattr_undef_z(J), Tg0, Tg) ; Tg = Tg0 ), append(Tg, Zs, Tg1), append(E1, [ws(Id, K, I, Tg1)|E2], Es1) ; Es1 = Es0 ), dr_uattr_twice_in(Es1, Tw, Es).
%% ... `used' dropped after a definition is ignored of no declaration
dr_uattr_tw_late(Ws) :- member(w(mnoted(tokw(M, _), _), _, _), Ws), M == 'attribute declaration must precede definition', !.
dr_uattr_undef_z(J, z(J, W)) :- ( W = w(tokw(M, _), _, _) ; W = w(mnoted(tokw(M, _), _), _, _) ), sub_atom(M, _, _, 0, 'ignored on a non-definition declaration'), !.
%% THE BRACKETS' LIST OF A DECLARATION (1.6.196; C23 6.7.12.1, [dcl.attr.grammar]): `[[gnu::cold]] int a;', `int b [[gnu::noinline]];',
%% `struct [[gnu::cold]] S', `[[noreturn]] int d;' -- each attribute with its scope and its arguments, bi(Scope, Name, Line, Form,
%% ArgLine, Vals). GNU's and clang's have the words that GNU's own syntax has, the name with its scope, `'gnu::cold' attribute only
%% applies to functions', a function type's bare; and the standard's have their own: `noreturn' on what is no function and
%% `fallthrough' on a declaration are errors, `nodiscard' on an object a warning. Each was dropped with no word
dr_uattr_blist([tok(_, using, _), tok(K, S, _), tok(p, ':', _)|Ts], Is) :- memberchk(K, [id, kw]), !, dr_uattr_blist_(Ts, u(S), Is).
dr_uattr_blist(Ts, Is) :- dr_uattr_blist_(Ts, none, Is).
dr_uattr_blist_([], _, []) :- !.
dr_uattr_blist_([tok(p, ',', _)|Ts], U, Is) :- !, dr_uattr_blist_(Ts, U, Is).
dr_uattr_blist_([tok(p, '...', _)|Ts], U, Is) :- !, dr_uattr_blist_(Ts, U, Is).
dr_uattr_blist_([tok(K1, S, LT), tok(p, '::', _), tok(K2, N, _)|Ts], none, [I|Is]) :- memberchk(K1, [id, kw]), memberchk(K2, [id, kw]), !, dr_uattr_bitem_(Ts, S, N, LT, I, Ts1), dr_uattr_blist_(Ts1, none, Is).
dr_uattr_blist_([tok(K1, S, LT), tok(p, ':', _), tok(p, ':', _), tok(K2, N, _)|Ts], none, [I|Is]) :- memberchk(K1, [id, kw]), memberchk(K2, [id, kw]), !, dr_uattr_bitem_(Ts, S, N, LT, I, Ts1), dr_uattr_blist_(Ts1, none, Is).
dr_uattr_blist_([tok(K, N, LT)|Ts], U, [I|Is]) :- memberchk(K, [id, kw]), ( U = u(S) -> true ; S = '' ), dr_uattr_bitem_(Ts, S, N, LT, I, Ts1), dr_uattr_blist_(Ts1, U, Is).
dr_uattr_bitem_([tok(p, '(', _)|Ts], S, N, LT, bi(S, N, LT, Form, ALT, Vs), Rest) :- !, dr_unseq_paren(Ts, 1, Args, Rest), dr_uattr_form(Args, LT, Form0, ALT), dr_uattr_hand_form(N, Args, Form0, Form), dr_uattr_arg_vals(Args, Vs).
dr_uattr_bitem_(Ts, S, N, LT, bi(S, N, LT, b, LT, []), Ts).
dr_uattr_bwords([], _, Ks, Ks, []) :- !.
dr_uattr_bwords([bi(S0, N0, LT, Form, ALT, Vs)|Is], Sub, Ks0, Ks, Ws) :-
    (   findall(s(W), dr_uattr_bitem(b(S0, N0, LT), W), Ws1), Ws1 \== [] -> Ks1 = Ks0
    ;   Sub == none -> Ws1 = [], Ks1 = Ks0
    ;   dr_attr_scope_norm(S0, gnu), dr_attr_name_norm(b(gnu), N0, packed), Form == b -> Ks1 = Ks0, ( memberchk(Sub, [member, bitfield, record, enum]) -> Ws1 = [] ; dr_uattr_emit('\'gnu::packed\' attribute ignored', ' [-Wignored-attributes]', LT, X), Ws1 = [s(X)] )   % ... which another walk says of GNU's syntax (dr_ign_scan/3)
    ;   dr_attr_scope_norm(S0, S), dr_attr_name_norm(b(S), N0, N), memberchk(S, [gnu, clang]) -> ( dr_uattr_bare(N, Sub) -> W0 = N ; dr_attr_full(S, N, W0) ), dr_uattr_iwords([it(W0, LT, Form, ALT, Vs)], Sub, no, Ks0, Ks1, Ws1)
    ;   S0 == '', dr_attr_name_norm(b(''), N0, N), findall(s(X), ( dr_uattr_std(N, Sub, Form, M, Fl), dr_uattr_emit(M, Fl, LT, X) ), Ws1), Ks1 = Ks0 ),
    append(Ws1, Ws2, Ws), dr_uattr_bwords(Is, Sub, Ks1, Ks, Ws2).
dr_uattr_bare(N, Sub) :- \+ memberchk(Sub, [function, method, fptr(_, _)]), dr_uattr_fntype_attr(N), !.
dr_uattr_bare(N, _) :- memberchk(N, [nocf_check, sentinel, no_caller_saved_registers, nonblocking, nonallocating, blocking, allocating, cfi_unchecked_callee, ns_returns_retained, 'NSObject', objc_independent_class, weak_import, objc_gc]).
%% ... the standard's, by the subject
dr_uattr_std(N, _, Form, M, error) :- Form \== b, memberchk(N, [noreturn, '_Noreturn', maybe_unused, fallthrough, likely, unlikely, no_unique_address]), !, atomic_list_concat(['attribute \'', N, '\' cannot have an argument list'], M).
dr_uattr_std(N, Sub, _, M, error) :- memberchk(N, [noreturn, '_Noreturn']), \+ memberchk(Sub, [function, method]), !, atomic_list_concat(['\'', N, '\' attribute only applies to functions'], M).
dr_uattr_std(N, Sub, _, M, error) :- memberchk(N, [fallthrough, likely, unlikely]), Sub \== label, !, atomic_list_concat(['\'', N, '\' attribute cannot be applied to a declaration'], M).
dr_uattr_std(N, _, Form, M, error) :- memberchk(N, [nodiscard, deprecated]), memberchk(Form, [n(_), x, ss, sss, sn, ns]), !,
    ( memberchk(Form, [ss, sss]) -> atomic_list_concat(['\'', N, '\' attribute takes no more than 1 argument'], M) ; atomic_list_concat(['expected string literal as argument of \'', N, '\' attribute'], M) ).
dr_uattr_std(nodiscard, typedef, _, '\'[[nodiscard]]\' attribute ignored when applied to a typedef; consider using \'__attribute__((warn_unused_result))\' or \'[[clang::warn_unused_result]]\' instead', ' [-Wignored-attributes]') :- !.
dr_uattr_std(nodiscard, Sub, _, '\'nodiscard\' attribute only applies to Objective-C methods, enums, structs, unions, classes, functions, function pointers, and typedefs', ' [-Wignored-attributes]') :- memberchk(Sub, [object, xobject, local, slocal, param, member, bitfield, enumerator, label]), !.
%% ... the braces open around a list, '$dr_uattr_depth', the innermost first: rec of a record's body, whose key stands before it, br of
%% any other
dr_uattr_brace_note(tok(p, '{', _)) :- !, nb_getval('$dr_uattr_depth', D), nb_getval('$dr_uattr_key', K), ( K == yes -> B = rec ; B = br ), nb_setval('$dr_uattr_depth', [B|D]), nb_setval('$dr_uattr_key', no).
dr_uattr_brace_note(tok(p, '}', _)) :- !, nb_getval('$dr_uattr_depth', D), ( D = [_|D1] -> nb_setval('$dr_uattr_depth', D1) ; true ).
dr_uattr_brace_note(tok(kw, K, _)) :- memberchk(K, [struct, union, class]), !, nb_setval('$dr_uattr_key', yes).
dr_uattr_brace_note(tok(p, P, _)) :- memberchk(P, [';', ')', '=', '*']), nb_current('$dr_uattr_key', yes), !, nb_setval('$dr_uattr_key', no).
dr_uattr_brace_note(_).
%% ... A SCOPE THAT IS A MACRO WHOSE BODY IS A NUMBER, AT FILE SCOPE (1.6.191; clang 23's parse of `[[4::cold]]'): `[[__GNUC__::cold]]
%% void f(void);' is `expected ']'' and then the declaration's `expected identifier or '('', C++'s `expected unqualified-id', errors
%% at the list's line; it was taken with no word. IN A BLOCK it is `expected expression' after it, and in a record's body C++'s
%% `expected member name or ';' after declaration specifiers', with two words more in C (1.6.196)
dr_uattr_num_scope(S) :- atom(S), S \== '', S \== '__clang__', catch(pp_defined(S), _, fail), pp_key(S, K), nb_current(K, mac(_, obj, codes(Cs), _)), char_code(' ', Sp), exclude(==(Sp), Cs, Cs1), Cs1 \== [], catch(number_codes(_, Cs1), _, fail), !.
dr_uattr_scope_stop([B|_], LT, Ws) :- !, ( B == br -> Ms = ['expected expression'] ; ccl_lang(cpp) -> Ms = ['expected member name or \';\' after declaration specifiers'] ; Ms = ['type name requires a specifier or qualifier', 'expected member name or \';\' after declaration specifiers', 'expected \';\' at end of declaration list'] ),
    findall(s(W), ( member(M, ['expected \']\''|Ms]), dr_uattr_emit(M, error, LT, W) ), Ws).
dr_uattr_scope_stop([], LT, [s(W1), s(W2)]) :- dr_uattr_emit('expected \']\'', error, LT, W1), ( ccl_lang(cpp) -> M2 = 'expected unqualified-id' ; M2 = 'expected identifier or \'(\'' ), dr_uattr_emit(M2, error, LT, W2).
%% THE ATTRIBUTES THAT A DECLARATION KEEPS FOR ITS LATER LISTS (1.6.169), k(Id, Head, Index, All) of the last two declarations
%% -- a function's and its parameter's --: a list before the first declarator is each declarator's, a declarator's own list
%% is its alone
dr_uattr_kept_in(Kept, Id, I, Ks) :- Id \== none, member(k(Id0, H, I0, All), Kept), Id0 == Id, !, ( I =:= 0 -> Ks = H ; I =:= I0 -> Ks = All ; Ks = H ).
dr_uattr_kept_in(_, _, _, []).
dr_uattr_kept_out(Kept0, Id, I, Ks, [k(Id, H, I, Ks)|Kept1]) :-
    ( Id \== none, member(k(Id0, H0, _, _), Kept0), Id0 == Id -> ( I =:= 0 -> H = Ks ; H = H0 ), exclude(dr_uattr_kept_of(Id), Kept0, Kept2) ; ( I =:= 0 -> H = Ks ; H = [] ), Kept2 = Kept0 ),
    ( Kept2 = [K1|_] -> Kept1 = [K1] ; Kept1 = [] ).
dr_uattr_kept_of(Id, k(Id0, _, _, _)) :- Id0 == Id.
%% THE WORDS OF ONE DECLARATION IN clang'S ORDER (1.6.169): what its parse says first -- a string that is none --, then of a
%% definition's lists after its parameters `GCC does not allow 'cold' attribute in this position on a function definition',
%% then what each declarator is told: the type attributes' words, `'address_space' attribute takes one argument', before the
%% declaration attributes', and once for all the declarators where clang says them once; the lists before the first declarator
%% of each one -- `__attribute__((cold)) int a, b;' says its word twice -- and the declarator's own after them. A function's
%% parameters are told before the function. A word whose time the generator's probes did not settle (ccl_attr_mode/6, odd) is
%% not said before two declarators. The words were said in the tokens' order, a string's error after an earlier name's word,
%% and a list before two declarators said its words once
dr_uattr_assemble([], []).
dr_uattr_assemble([ws(Id, K, I, Tg)|Es], Ws) :- Id \== none, !, dr_uattr_same(Es, Id, Gs, Inner, Rest), All = [ws(Id, K, I, Tg)|Gs], dr_uattr_assemble(Inner, IW),
    findall(X, ( between(1, K, J), dr_uattr_decl_word(J, K, All, IW, X) ), Ws0), append(Ws0, Ws1, Ws), dr_uattr_assemble(Rest, Ws1).
dr_uattr_assemble([E|Es], Ws) :- findall(X, ( dr_uattr_of([E], _, [p], X) ; dr_uattr_of([E], _, [g, t, u], X) ; dr_uattr_of([E], _, [o, s], X) ), Ws0), append(Ws0, Ws1, Ws), dr_uattr_assemble(Es, Ws1).
%% a declaration's lists, and its parameters' among them
dr_uattr_same([E|Es], Id, Gs, Inner, Rest) :- E = ws(Id0, _, _, _), ( Id0 == Id -> Gs = [E|Gs1], Inner = Inner1 ; Id0 = p(F, _), F == Id -> Gs = Gs1, Inner = [E|Inner1] ), !, dr_uattr_same(Es, Id, Gs1, Inner1, Rest).
dr_uattr_same(Es, _, [], [], Es).
dr_uattr_decl_word(J, K, All, IW, X) :-
    (   J =:= 1, ( dr_uattr_of(All, 0, [p], X) ; member(X, IW) )
    ;   dr_uattr_of(All, J, [p], X)
    ;   J =:= 1, ( dr_uattr_of(All, _, [g], X) ; dr_uattr_of(All, 0, [t], X) )
    ;   dr_uattr_of(All, 0, [u], X)
    ;   member(ws(_, _, 0, Tg), All), member(d(J0, X), Tg), J0 =:= J   % a word of the J-th declarator's own type (1.6.181)
    ;   dr_uattr_of(All, J, [t, u], X)
    ;   ( K =:= 1 -> dr_uattr_of(All, 0, [o, s], X) ; dr_uattr_of(All, 0, [s], X) )
    ;   dr_uattr_of(All, J, [o, s], X)
    ;   member(ws(_, _, _, Tg), All), member(z(J0, X), Tg), J0 =:= J ).   % ... and what clang says when the declaration's attributes are merged (1.6.196)
dr_uattr_of(All, I, Tags, X) :- member(ws(_, _, I, Tg), All), member(T, Tg), T =.. [Tag, X], memberchk(Tag, Tags).
%% THE BRACKETS' ITEM: an attribute that clang does not know under its scope. A SCOPE THAT IS `__clang__' (1.6.169) is a
%% predefined macro's name, and clang says so before it reads the scope as `_Clang' -- `'__clang__' is a predefined macro name,
%% not an attribute scope specifier; did you mean '_Clang' instead?', with the note of the macro in its own buffer, and the
%% unknown name's word with that note too; another macro of the run as a scope has its body there, clang's parse stops, and no
%% word of the attribute is said (`[[__GNUC__::cold]]' was `unknown attribute '__GNUC__::cold' ignored', which clang says not)
dr_uattr_bitem(b(S, N, LT), W) :- S == '__clang__', !, Note = n('<built-in>', 2, '__clang__'),
    (   dr_uattr_emit('\'__clang__\' is a predefined macro name, not an attribute scope specifier; did you mean \'_Clang\' instead?', ' [-Wignored-attributes]', LT, W0)
    ;   dr_uattr_word(b(S), N, M, Fl), dr_uattr_emit(M, Fl, LT, W0) ),
    ( W0 = w(mnoted(TW, Ns0), Q, L) -> append(Ns0, [Note], Ns1), W = w(mnoted(TW, Ns1), Q, L) ; W0 = w(TW, Q, L), W = w(mnoted(TW, [Note]), Q, L) ).
dr_uattr_bitem(b(S, N, LT), W) :- \+ ( atom(S), S \== '', catch(pp_defined(S), _, fail) ), dr_uattr_word(b(S), N, M, Fl), dr_uattr_emit(M, Fl, LT, W).
%% GNU'S LIST AS ITS ATTRIBUTES (1.6.169): it(Name, Line, Form, ArgLine) -- Form b, the name alone; e, an empty list; n(K), K
%% whole numbers, K to 3; s, ss, sss, sn and ns, strings and whole numbers; x, other arguments, of which the table says nothing
dr_uattr_gitems([], []) :- !.
dr_uattr_gitems([tok(p, ',', _)|Ts], Is) :- !, dr_uattr_gitems(Ts, Is).
dr_uattr_gitems([tok(K, N, LT), tok(p, '(', _)|Ts], [it(N, LT, Form, ALT, Vs)|Is]) :- memberchk(K, [id, kw]), !, dr_unseq_paren(Ts, 1, Args, Rest), dr_uattr_form(Args, LT, Form0, ALT), dr_uattr_hand_form(N, Args, Form0, Form), dr_uattr_arg_vals(Args, Vs), dr_uattr_gitems(Rest, Is).
dr_uattr_gitems([tok(K, N, LT)|Ts], [it(N, LT, b, LT, [])|Is]) :- memberchk(K, [id, kw]), !, dr_uattr_gitems(Ts, Is).
dr_uattr_gitems([_|Ts], Is) :- dr_uattr_gitems(Ts, Is).
%% ... THE ARGUMENTS THAT THE TABLE HAS NO FORM FOR (1.6.191; clang 23's words, probed by test/c/attrhand): `format' with a name
%% among other than three arguments, `'format' attribute requires exactly 3 arguments' of a function; `alias' and `section' of one
%% argument that is no string, `expected string literal as argument of 'alias' attribute'; `vector_size' of a string or a
%% floating number, `vector_size attribute requires an integer constant'. Each was taken with no word. The form is h(Kind), which
%% dr_uattr_arg_words/6 says; a subject that the rule is not of is asked as the form x was
dr_uattr_hand_form(N, Args, x, h(format3)) :- atom(N), dr_attr_name_norm(g, N, format), Args \== [], dr_split_top(Args, ',', Ps), length(Ps, K), K =\= 3, member([tok(id, _, _)], Ps), !.
dr_uattr_hand_form(N, Args, F0, h(strlit)) :- memberchk(F0, [x, n(1)]), atom(N), dr_attr_name_norm(g, N, W), memberchk(W, [alias, section, tls_model]), Args = [tok(K, _, _)], memberchk(K, [id, int, uint, long, ulong, llong, ullong, float, double]), !.
dr_uattr_hand_form(N, Args, F0, h(vint)) :- memberchk(F0, [x, s]), atom(N), dr_attr_name_norm(g, N, vector_size), ( Args = [tok(K, _, _)], memberchk(K, [float, double]) ; Args = [tok(str, _, _)|_], forall(member(T, Args), T = tok(str, _, _)) ), !.
dr_uattr_hand_form(_, _, F, F).
dr_uattr_form([], LT, e, LT) :- !.
dr_uattr_form(Args, _, Form, ALT) :- Args = [tok(_, _, ALT)|_], dr_split_top(Args, ',', Parts), ( maplist(dr_uattr_arg_kind, Parts, Ks), dr_uattr_kinds_form(Ks, Form0) -> Form = Form0 ; Form = x ).
dr_uattr_arg_kind([tok(K, V, _)], n) :- memberchk(K, [int, uint, long, ulong, llong, ullong]), integer(V), !.   % a whole number's literal, with a suffix too
dr_uattr_arg_kind(P, n) :- dr_uattr_const(P, _), !.
dr_uattr_arg_kind([T|Ts], s) :- forall(member(X, [T|Ts]), X = tok(str, _, _)).                                   % a string's literal, in pieces too
%% ... AN ARGUMENT THAT IS NO LITERAL BUT A CONSTANT (1.6.196): an enumerator, `ONE + 8', `sizeof(int)' -- its value by the read's
%% tables, a whole number's form --; `regparm(E9)', `alloc_size(sizeof(int))' and `nonnull(E9)' built with no word
dr_uattr_const(P, V) :- P = [T|R], ( T = tok(id, _, _) ; R \== [] ), \+ ( member(tok(K, X, _), P), ( memberchk(K, [str, float, double]) ; X == '{' ) ),
    findall(tok(K, X, 0), member(tok(K, X, _), P), Ts), catch(( phrase(ccl_cond_expr(E), Ts, []), ccl_const_eval(E, V) ), _, fail), integer(V), !.
dr_uattr_kinds_form([n], n(1)).
dr_uattr_kinds_form([n, n], n(2)).
dr_uattr_kinds_form([n, n, n], n(3)).
dr_uattr_kinds_form([s], s).
dr_uattr_kinds_form([s, s], ss).
dr_uattr_kinds_form([s, s, s], sss).
dr_uattr_kinds_form([s, n], sn).
dr_uattr_kinds_form([n, s], ns).
%% ... and each argument's value and place, v(Value, Place): a number's value or a name, else x (1.6.180, the words of a pointer to
%% a function by its type, dr_uattr_fptr_words/7)
dr_uattr_arg_vals([], []) :- !.
dr_uattr_arg_vals(Args, Vs) :- dr_split_top(Args, ',', Parts), maplist(dr_uattr_arg_val, Parts, Vs).
dr_uattr_arg_val(P, v(V, LT)) :- P = [tok(_, _, LT)|_], dr_uattr_const(P, V), !.
dr_uattr_arg_val([tok(_, V, LT)], v(V, LT)) :- !.
dr_uattr_arg_val([tok(p, '-', LT), tok(K, V, _)], v(N, LT)) :- memberchk(K, [int, uint, long, ulong, llong, ullong]), integer(V), !, N is -V.   % a negative whole number (1.6.181)
dr_uattr_arg_val([tok(_, _, LT)|_], v(x, LT)) :- !.
dr_uattr_arg_val([], v(x, 0)).
%% ... THE WORDS OF EACH, in the list's order: a name that clang does not know or another language's (dr_uattr_word/4); else,
%% of a declaration whose subject is told, CLANG'S WORDS OF THE ARGUMENTS (1.6.169; ccl_attr_args/6, by module/gen-attrs.pl):
%% `'noreturn' attribute takes no arguments', `'alias' attribute takes one argument', `... takes at least 1 argument', `...
%% takes no more than 2 arguments', `... requires exactly 3 arguments', `expected string literal as argument of 'section'
%% attribute' at the argument's line, `'address_space' attribute requires an integer constant', and the subject's own word
%% where clang says that first -- errors, which stop the build as clang's do, the file's output not written. The table holds
%% clang's answer for each name before a file's object and a function in each form of the arguments, where every probed form
%% of the subject says the same; a form that it has no row for says nothing, and other arguments -- an expression, a name --
%% keep the subject's word alone (dr_uattr_on_word/5). AND TWO ATTRIBUTES THAT ARE NOT COMPATIBLE (ccl_attr_pair/6): `'cold'
%% and 'hot' attributes are not compatible' with the note `conflicting attribute is here', the second as it is written and
%% the first by its name, a calling convention's `stdcall and cdecl attributes are not compatible', and `'always_inline'
%% attribute ignored' beside `optnone'; an attribute that a word dropped conflicts with none. Each was taken with no word
dr_uattr_iwords([], _, _, Ks, Ks, []).
dr_uattr_iwords([it(N, LT, Form00, ALT, Vs)|Is], Sub, G, Ks0, Ks, Ts) :-
    ( Form00 = h(H), \+ dr_uattr_hand_words(Sub, H, N, _, _) -> Form = x ; Form = Form00 ),   % a hand form of another subject is the form x (1.6.191)
    (   dr_uattr_cf_word(Sub, N, Form, Vs, LT, Ts00) -> Ts0 = Ts00, Ks1 = Ks0, Gc = no   % an attribute of a function's type that the table has not (1.6.181)
    ;   dr_uattr_swift(Sub, N, Vs, LT, Ts00) -> Ts0 = Ts00, Ks1 = Ks0, Gc = no
    ;   dr_uattr_other_cc(Sub, N, LT, Ts00) -> Ts0 = Ts00, Ks1 = Ks0, Gc = no
    ;   dr_uattr_gc(Sub, N, Form, Vs, LT, Ts00) -> Ts0 = Ts00, Ks1 = Ks0, Gc = no
    ;   dr_uattr_packed(Sub, N, Form, LT, Ts00) -> Ts0 = Ts00, Ks1 = Ks0, Gc = G
    ;   dr_uattr_val_words(Sub, N, Form, Vs, LT, ALT, Ts00) -> Ts0 = Ts00, Ks1 = Ks0, Gc = no   % ... by its value or the function's type (1.6.196)
    ;   dr_uattr_tyhere(Sub, N, Form, LT, Ts00) -> Ts0 = Ts00, Ks1 = Ks0, Gc = no   % ... and of an object (1.6.181)
    ;   dr_uattr_nomerge(Sub, N, Form, LT, Ts00) -> Ts0 = Ts00, Ks1 = Ks0, Gc = no
    ;   dr_uattr_undef(Sub, N, Form, LT, Ts00) -> Ts0 = Ts00, Ks1 = [N-LT|Ks0], Gc = no
    ;   dr_uattr_nsobject(Sub, N, Form, LT, Ts00) -> Ts0 = Ts00, Ks1 = Ks0, Gc = no
    ;   Sub = fptr(S0, Fi), dr_uattr_fptr_words(S0, Fi, N, Form, Vs, LT, ALT, Ts00) -> Ts0 = Ts00, Ks1 = Ks0, Gc = no   % a pointer to a function's words by its type (1.6.180)
    ;   Sub == function, nb_current('$dr_uattr_fnfi', Fi), Fi \== none, dr_uattr_fn_words(Fi, N, Form, Vs, LT, ALT, Ts00) -> Ts0 = Ts00, Ks1 = Ks0, Gc = no   % ... and a function's (1.6.181)
    ;   dr_uattr_arg_words(Sub, N, Form, LT, ALT, Ts00), Ts00 \== [] -> Ks1 = Ks0, ( memberchk(p(_), Ts00) -> Gc = no ; Gc = G ), dr_uattr_timed(Sub, N, Form, Ts00, Ts0)   % the arguments' words first: clang's parse says a string's of a name that it does not know on this machine, `target_version(1)'
    ;   dr_uattr_word(g, N, M, Fl), \+ ( Fl == ' [-Wignored-attributes]', atom(N), dr_attr_name_norm(g, N, IN), dr_attr_in(ignored_but(Form), IN, g) ) -> dr_uattr_emit(M, Fl, LT, W), ( Fl == ' [-Wignored-attributes]' -> Ts0 = [o(W)] ; Ts0 = [s(W)] ), Ks1 = Ks0, Gc = no   % ... but another language's name with arguments of which clang says another word, `counted_by()' in C++; its word is of each declarator or of all (o: not said before two)
    ;   Sub == none -> Ts0 = [], Ks1 = Ks0, Gc = no
    ;   Form \== b, Form \== x -> Ts0 = [], Ks1 = Ks0, Gc = G
    ;   ( Form == b -> Bare = yes ; Bare = no ), dr_uattr_on_word(Sub, Bare, N, M, Fl) -> dr_uattr_emit(M, Fl, LT, W), dr_uattr_timed(Sub, N, b, [s(W)], Ts0), Ks1 = Ks0, ( Form == b -> Gc = G ; Gc = no )
    ;   Form == b, dr_uattr_pair_words(Sub, N, LT, Ks0, Ks1, Ws0) -> findall(s(X), member(X, Ws0), Ts0), Gc = G
    ;   Form == b -> Ts0 = [], Ks1 = [N-LT|Ks0], Gc = G
    ;   Ts0 = [], Ks1 = Ks0, Gc = no ),
    ( Gc == gcc, atom(N), dr_attr_name_norm(g, N, GN), dr_attr_in(gcc, GN, g) -> atomic_list_concat(['GCC does not allow \'', N, '\' attribute in this position on a function definition'], GM), dr_uattr_emit(GM, ' [-Wgcc-compat]', LT, GW), Ts1 = [g(GW)|Ts0] ; Ts1 = Ts0 ),
    append(Ts1, Ts2, Ts), dr_uattr_iwords(Is, Sub, G, Ks1, Ks, Ts2).
%% ... A POINTER TO A FUNCTION'S WORDS BY ITS TYPE (1.6.180; clang's handleNonNullAttr, handleSentinelAttr, handleAllocSizeAttr and
%% handleFormatAttr, and a calling convention's): a calling convention and the other attributes of a function's type say the words
%% of a function, `'stdcall' calling convention is not supported for this target', of each shape, an array of the pointers too;
%% an array says the words of its subject's for the other four, and so does `()' for nonnull, alloc_size and format. Else nonnull
%% is `'nonnull' attribute applied to function with no pointer arguments' where no parameter is a pointer and no `...' ends them;
%% sentinel `'sentinel' attribute only supported for variadic functions' of an object of no `...', and its subject's words of a
%% typedef and a member, and `... requires named arguments' of `()'; alloc_size `'alloc_size' attribute only applies to return
%% values that are pointers' where the result is no pointer, else each argument in its order `'alloc_size' attribute parameter 1
%% is out of bounds' or `... argument may only refer to a function parameter of integer type' at the argument's line, errors;
%% format(printf, F, A) `'format' attribute parameter 2 is out of bounds', `format argument not a string type' where F's parameter
%% is no pointer to a character, and of A, where `...' ends the parameters, parameter 3 out of bounds where it is not its place,
%% else `GCC requires a function with the 'format' attribute to be variadic' at the declarator's name and the error where A is
%% not after F. A parameter's type that the tokens do not tell says nothing. They said nothing, or the subject's word
dr_uattr_fptr_words(S0, fis(Fs), W, Form, Vs, LT, ALT, Ts) :- atom(W), dr_attr_name_norm(g, W, N), memberchk(N, [nonnull, sentinel, alloc_size, format]), !,   % a list before declarators of other types: each one's words in their order, once
    findall(T, ( member(Fi, Fs), ( Fi == none -> dr_uattr_iwords([it(W, LT, Form, ALT, Vs)], S0, no, [], _, Ts1) ; dr_uattr_fptr_rule(N, S0, Fi, W, Form, Vs, LT, ALT, Ts1) -> true ; Ts1 = [] ),
        member(T0, Ts1), ( T0 = s(X) -> T = t(X) ; T = T0 ) ), Ts).
dr_uattr_fptr_words(S0, Fi, W, Form, Vs, LT, ALT, Ts) :- atom(W), dr_attr_name_norm(g, W, N), dr_uattr_fptr_rule(N, S0, Fi, W, Form, Vs, LT, ALT, Ts), !.
%% ... THE WORDS OF THE ATTRIBUTES OF A FUNCTION'S TYPE THAT THE TABLE HAS NOT (1.6.181; clang's handleNoCfCheckAttr and its checks of
%% pcs and regparm): `'nocf_check' attribute ignored; use -fcf-protection to enable the attribute' of a function, of an object of
%% each kind and of a pointer to a function, once for the declaration and before its declaration attributes' words, since no
%% -fcf-protection is taken, and of a record, an enumeration, an enumerator and a label `... only applies to functions and function
%% pointers', on aarch64
%% `unknown attribute 'nocf_check' ignored'; `pcs("aapcs")' and `pcs("aapcs-vfp")' of a function and of a pointer to one `'pcs' calling convention
%% is not supported for this target', another string clang's error `invalid PCS type'; and on aarch64 `regparm(N)' clang's error
%% `'regparm' is not valid on this platform'
dr_uattr_cf_word(Sub, W, Form, Vs, LT, [T]) :- atom(W), dr_attr_name_norm(g, W, N), memberchk(N, [nocf_check, pcs, regparm]), ( Sub = fptr(S0, _) -> true ; S0 = Sub ),
    dr_uattr_cf_rule(N, S0, Sub, Form, Vs, W, LT, T), !.
dr_uattr_cf_rule(nocf_check, S0, _, b, _, W, LT, t(X)) :- memberchk(S0, [function, object, xobject, local, slocal, param, member, bitfield, typedef]),
    atomic_list_concat(['\'', W, '\' attribute ignored; use -fcf-protection to enable the attribute'], M), dr_uattr_emit(M, ' [-Wignored-attributes]', LT, X).
dr_uattr_cf_rule(nocf_check, S0, _, b, _, W, LT, s(X)) :- memberchk(S0, [record, enum, enumerator, label]),   % ... of a record, an enumeration, an enumerator and a label, which aarch64 knows not
    (   catch(pp_arch(A0), _, fail), memberchk(A0, [arm64, aarch64]) -> atomic_list_concat(['unknown attribute \'', W, '\' ignored'], M), Fl = ' [-Wunknown-attributes]'
    ;   atomic_list_concat(['\'', W, '\' attribute only applies to functions and function pointers'], M), Fl = ' [-Wignored-attributes]' ), dr_uattr_emit(M, Fl, LT, X).
dr_uattr_cf_rule(pcs, S0, Sub, s, [v(V, _)], W, LT, T) :- ( S0 == function ; Sub = fptr(_, _) ), is_list(V),
    (   atom_codes(A, V), memberchk(A, [aapcs, 'aapcs-vfp']) -> atomic_list_concat(['\'', W, '\' calling convention is not supported for this target'], M), dr_uattr_emit(M, ' [-Wignored-attributes]', LT, X), T = t(X)
    ;   dr_uattr_emit('invalid PCS type', error, LT, X), T = s(X) ).
dr_uattr_cf_rule(regparm, _, _, n(1), _, W, LT, t(X)) :- catch(pp_arch(A0), _, fail), memberchk(A0, [arm64, aarch64]),
    atomic_list_concat(['\'', W, '\' is not valid on this platform'], M), dr_uattr_emit(M, error, LT, X).
%% ... AND OF AN OBJECT (1.6.181; clang's handleFunctionTypeAttr of a type that is no function's): a calling convention, `noreturn',
%% `pcs' and `regparm' -- not `nocf_check', whose word is its own; `preserve_none' says a second of a list before the declarators,
%% `'preserve_none' attribute only applies to functions and function pointers', after each type's -- of an object, a
%% block's, a member and a typedef of no function is `'noreturn' only applies to function types; type here is 'int'',
%% of each declarator by its own type -- a list before them all of each in their order --, the type as clang spells it: the base's
%% words in their canonical order, `unsigned int', `long', a tag `struct s', `const' and `volatile' before them, then the `*'s and
%% their qualifiers and the bounds, `int (*)[3]', and a typedef's name with the typedef's type after it, `'t4' (aka 'int')'. A
%% declarator that the tokens do not spell says nothing, and so does C++, whose spelling is not probed
%% ... SWIFT'S NAMES WITH A WORD'S ARGUMENT (1.6.196; the table's generator had no such form): `swift_newtype(struct)' and `swift_wrapper(enum)' of what is
%% no typedef and `swift_error(none)' of what is no function are clang's errors, and another word a warning, `'swift_newtype' attribute
%% argument not supported: 'bogus''
dr_uattr_swift(Sub, W, [v(V, _)], LT, [s(X)]) :- atom(W), atom(V), V \== x, dr_attr_name_norm(g, W, N), memberchk(N-Ws, [swift_newtype-[struct, enum], swift_wrapper-[struct, enum], swift_error-[none, nonnull_error, null_result, zero_result, nonzero_result]]), Sub \== none, Sub \= mix(_),
    (   N \== swift_error, Sub \== typedef, Sub \= fptr(typedef, _) -> M = 'attribute only applies to typedefs', Fl = error
    ;   \+ memberchk(V, Ws) -> atomic_list_concat(['attribute argument not supported: \'', V, '\''], M), Fl = ' [-Wignored-attributes]'
    ;   N == swift_error, \+ memberchk(Sub, [function, method]), M = 'attribute only applies to functions and Objective-C methods', Fl = error ), !, atomic_list_concat(['\'', W, '\' ', M], M1), dr_uattr_emit(M1, Fl, LT, X).
%% ... ANOTHER MACHINE'S ATTRIBUTE OF A FUNCTION'S TYPE (1.6.196): `cmse_nonsecure_call', Arm's, and `riscv_vls_cc(128)', RISC-V's, are a type's
%% word of an object, and of a function and a pointer to one `'cmse_nonsecure_call' attribute ignored' and `'riscv_vls_cc' calling
%% convention is not supported for this target', RISC-V's unknown too; before any other subject clang knows neither
dr_uattr_other_cc(Sub, W, LT, Ts) :- atom(W), dr_attr_name_norm(g, W, N), memberchk(N, [cmse_nonsecure_call, riscv_vls_cc]), Sub \== none, Sub \= mix(_),
    atomic_list_concat(['unknown attribute \'', W, '\' ignored'], MU), dr_uattr_emit(MU, ' [-Wunknown-attributes]', LT, XU),
    (   memberchk(Sub, [function, method, fptr(_, _)]) -> ( N == cmse_nonsecure_call -> atomic_list_concat(['\'', W, '\' attribute ignored'], M), dr_uattr_emit(M, ' [-Wignored-attributes]', LT, X), Ts = [t(X)] ; atomic_list_concat(['\'', W, '\' calling convention is not supported for this target'], M), dr_uattr_emit(M, ' [-Wignored-attributes]', LT, X), Ts = [t(X), s(XU)] )
    ;   memberchk(Sub, [object, xobject, local, slocal, member, param, typedef]) -> dr_uattr_tywords(W, N, LT, Ts)
    ;   Ts = [s(XU)] ), !.
%% ... OBJECTIVE-C'S objc_gc, WHICH APPLE'S `__weak' IS A MACRO OF (1.6.196; clang's handleObjCGCTypeAttr, handleObjCOwnershipAttr): a type's
%% word of what is no pointer, by the declarator's type and a function's result, and `weak' of a field and of an automatic variable
dr_uattr_gc(Sub, W, Form, Vs, LT, Ts) :- atom(W), ( W == '__weak' ; dr_attr_name_norm(g, W, objc_gc) ), !, Sub \== none, Sub \= mix(_),
    (   ( Form == b ; Form == n(1) ) -> atomic_list_concat(['\'', W, '\' attribute requires a string'], M), dr_uattr_emit(M, error, LT, X), Ts = [s(X)]
    ;   Vs = [v(V, _), _|_] -> atomic_list_concat(['\'', W, '\' attribute takes one argument'], M), dr_uattr_emit(M, error, LT, X), Ts = [s(X)]
    ;   Vs = [v(V, _)], atom(V), V \== x, \+ memberchk(V, [weak, strong]) -> atomic_list_concat(['\'', W, '\' attribute argument not supported: \'', V, '\''], M), dr_uattr_emit(M, ' [-Wignored-attributes]', LT, X), Ts = [t(X)]
    ;   nb_current('$dr_uattr_cur_ty', ty(I, DTs)), ( I =:= 0 -> Ds = DTs ; memberchk(I-D, DTs) -> Ds = [I-D] ; fail ), \+ memberchk(_-none, Ds),
        dr_uattr_gc_taken(Ds, Ds1), findall(Tg, ( member(J-Q, Ds1), dr_uattr_gc_word(Sub, W, Vs, Q, M), dr_uattr_emit(M, ' [-Wignored-attributes]', LT, X), ( I =:= 0 -> Tg = d(J, X) ; Tg = u(X) ) ), Ts) ), !.
dr_uattr_gc_taken([], []).   % (a list before the declarators goes to the first of a pointer, and no later one has it)
dr_uattr_gc_taken([J-Q|Ds], [J-Q|Ds1]) :- ( sub_atom(Q, _, 2, 0, '*\'') -> Ds1 = [] ; dr_uattr_gc_taken(Ds, Ds1) ).
dr_uattr_gc_word(Sub, W, Vs, Q, M) :- ( sub_atom(Q, _, 2, 0, '*\'') -> Vs = [v(weak, _)|_], ( Sub == member -> M = '__weak attribute cannot be specified on a field declaration' ; Sub == local, M = '__weak attribute cannot be specified on an automatic variable when ARC is not enabled' )
    ; atomic_list_concat(['\'', W, '\' only applies to pointer types; type here is ', Q], M) ).
dr_uattr_tyhere(Sub, W, Form, LT, Ts) :- memberchk(Sub, [object, xobject, local, slocal, member, typedef, param]), atom(W), dr_attr_name_norm(g, W, N), dr_uattr_fntype_attr(N),
    N \== nocf_check, ( N == pcs -> Form == s ; N == regparm -> Form = n(1) ; Form == b ), dr_uattr_tywords(W, N, LT, Ts).
dr_uattr_tywords(W, N, LT, Ts) :-
    nb_current('$dr_uattr_cur_ty', ty(I, DTs)), ( I =:= 0 -> Ds = DTs ; memberchk(I-D, DTs) -> Ds = [I-D] ; fail ), \+ memberchk(_-none, Ds), !,
    findall(Tg, ( member(J-Q, Ds), atomic_list_concat(['\'', W, '\' only applies to function types; type here is ', Q], M), dr_uattr_emit(M, ' [-Wignored-attributes]', LT, X),
        ( I =:= 0 -> ( Tg = d(J, X) ; N == preserve_none, atomic_list_concat(['\'', W, '\' attribute only applies to functions and function pointers'], M2), dr_uattr_emit(M2, ' [-Wignored-attributes]', LT, X2), Tg = d(J, X2) ) ; Tg = u(X) ) ), Ts).
%% ... THE WORDS OF AN ARGUMENT'S VALUE, OF A STRING'S AND OF THE FUNCTION'S TYPE (1.6.196; clang's handleRestrictAttr,
%% handleReturnsNonNullAttr, AddAssumeAlignedAttr, AddAllocAlignAttr, handleFormatArgAttr, checkRegparmAttr, handleNoSanitizeAttr,
%% handleTLSModelAttr, handleVisibilityAttr and checkTargetAttr): `malloc' and `returns_nonnull' of a function that returns no
%% pointer, an alignment that is no power of two, a parameter out of bounds or of another type, a format's argument, a register
%% count past 6 on x86-64, a sanitizer, a thread's model, a visibility and a target's string that clang does not know. Each was
%% taken with no word, the errors too
dr_uattr_val_words(Sub, W, Form, Vs, LT, ALT, Ts) :- atom(W), dr_attr_name_norm(g, W, N), ( Sub = fptr(S0, Fi0) -> Fi = Fi0 ; S0 = Sub, ( Sub == function, nb_current('$dr_uattr_fnfi', Fi0), Fi0 \== none -> Fi = Fi0 ; Fi = none ) ),
    findall(e(M, Fl, At), dr_uattr_val(N, Sub, S0, Fi, W, Form, Vs, M, Fl, At), Es), Es \== [], findall(s(X), ( member(e(M, Fl, At), Es), ( At == arg -> L = ALT ; L = LT ), dr_uattr_emit(M, Fl, L, X) ), Ts).
dr_uattr_val(N, function, _, fi(_, _, Rp, _, _), W, b, _, M, ' [-Wignored-attributes]', attr) :- memberchk(Rp, [no, ref]), memberchk(N, [malloc, returns_nonnull]), atomic_list_concat(['\'', W, '\' attribute only applies to return values that are pointers'], M).
dr_uattr_val(N, function, _, fi(Ps, Va, Rp, _, _), W, n(_), [v(V, _)|_], M, Fl, attr) :- memberchk(N, [assume_aligned, alloc_align]), integer(V),
    (   Rp == no -> atomic_list_concat(['\'', W, '\' attribute only applies to return values that are pointers or references'], M), Fl = ' [-Wignored-attributes]'
    ;   N == assume_aligned -> ( V =< 0 ; X is V /\ (V - 1), X =\= 0 ), !, M = 'requested alignment is not a power of 2', Fl = error
    ;   dr_uattr_par(Ps, Va, V, K), ( K == out -> atomic_list_concat(['\'', W, '\' attribute parameter 1 is out of bounds'], M) ; \+ memberchk(K, [int, unknown]), atomic_list_concat(['\'', W, '\' attribute argument may only refer to a function parameter of integer type'], M) ), Fl = error ).
dr_uattr_val(format_arg, function, _, fi(Ps, Va, Rp, _, _), W, n(1), [v(V, _)], M, error, attr) :- integer(V), dr_uattr_par(Ps, Va, V, K),
    (   K == out -> atomic_list_concat(['\'', W, '\' attribute parameter 1 is out of bounds'], M)
    ;   \+ memberchk(K, [str, unknown]) -> M = 'format argument not a string type'
    ;   Rp \== str, M = 'function does not return string type' ).
dr_uattr_val(regparm, _, _, _, W, n(1), [v(V, _)], M, error, attr) :- integer(V), ( V < 0 ; V > 6 ), \+ ( catch(pp_arch(A), _, fail), memberchk(A, [arm64, aarch64]) ), !, atomic_list_concat(['\'', W, '\' parameter must be between 0 and 6 inclusive'], M).
dr_uattr_val(no_sanitize, _, S0, _, _, F, Vs, M, ' [-Wunknown-sanitizers]', attr) :- memberchk(F, [s, ss, sss]), memberchk(S0, [function, object, xobject, slocal]), member(v(Cs, _), Vs), is_list(Cs), atom_codes(S, Cs), \+ dr_sanitizer(S), atomic_list_concat(['unknown sanitizer \'', S, '\' ignored'], M).
dr_uattr_val(tls_model, _, S0, _, W, s, [v(Cs, _)], M, error, attr) :- is_list(Cs), memberchk(S0, [object, xobject, local, slocal, param]),
    (   \+ nb_current('$dr_uattr_thr', yes) -> atomic_list_concat(['\'', W, '\' attribute only applies to thread-local variables'], M)
    ;   atom_codes(S, Cs), \+ memberchk(S, ['global-dynamic', 'local-dynamic', 'initial-exec', 'local-exec']), M = 'tls_model must be "global-dynamic", "local-dynamic", "initial-exec" or "local-exec"' ).
dr_uattr_val(visibility, _, S0, _, W, F, [v(V, _)], M, Fl, attr) :- memberchk(S0, [function, object, xobject, typedef, record, enum, slocal]),
    (   F == s, is_list(V) -> atom_codes(S, V), Req = no ; F == x, atom(V), S = V, \+ catch(pp_defined(V), _, fail), Req = yes ), 
    (   Req == yes, atomic_list_concat(['\'', W, '\' attribute requires a string'], M), Fl = error
    ;   \+ memberchk(S, [default, hidden, internal, protected]), atomic_list_concat(['\'', W, '\' attribute argument not supported: ', S], M), Fl = ' [-Wignored-attributes]' ).
dr_uattr_val(target_clones, function, _, _, _, F, Vs, M, Fl, attr) :- ( F == b -> Ss = [] ; Vs \== [], findall(S, ( member(v(Cs, _), Vs), is_list(Cs), atom_codes(S, Cs) ), Ss), length(Vs, N), length(Ss, N) ), ensure_loaded(library(ccl_mv)), ccl_mv_clone_word(Ss, M, Fl).   % (1.6.214)
dr_uattr_val(target, function, _, _, _, s, [v(Cs, _)], M, ' [-Wignored-attributes]', attr) :- is_list(Cs), \+ ( catch(pp_arch(A), _, fail), memberchk(A, [arm64, aarch64]) ), atom_codes(S, Cs), dr_target_fault(S, T), atom_concat(T, ' in the \'target\' attribute string; \'target\' attribute ignored', M).
%% ... a parameter's kind by its place, out where it has none
dr_uattr_par(Ps, Va, V, K) :- is_list(Ps), length(Ps, NP), ( V >= 1, V =< NP -> nth1(V, Ps, K) ; ( V < 1 ; Va == no ) -> K = out ; K = unknown ).
dr_sanitizer(S) :- memberchk(S, [address, 'kernel-address', hwaddress, 'kernel-hwaddress', memtag, 'memtag-stack', 'memtag-heap', 'memtag-globals', memory, 'kernel-memory', fuzzer, 'fuzzer-no-link', thread, numerical, type, leak, alignment, 'array-bounds', bool, builtin, enum,
    'float-cast-overflow', 'float-divide-by-zero', function, 'integer-divide-by-zero', 'nonnull-attribute', null, 'nullability-arg', 'nullability-assign', 'nullability-return', nullability, 'object-size', 'pointer-overflow', return, 'returns-nonnull-attribute', 'shift-base', 'shift-exponent',
    shift, 'signed-integer-overflow', unreachable, 'vla-bound', vptr, 'unsigned-integer-overflow', 'unsigned-shift-base', dataflow, cfi, 'cfi-cast-strict', 'cfi-derived-cast', 'cfi-icall', 'cfi-mfcall', 'cfi-unrelated-cast', 'cfi-nvcall', 'cfi-vcall', kcfi, 'safe-stack', 'shadow-call-stack',
    undefined, 'undefined-trap', 'implicit-unsigned-integer-truncation', 'implicit-signed-integer-truncation', 'implicit-integer-truncation', 'implicit-integer-sign-change', 'implicit-integer-arithmetic-value-change', 'implicit-integer-conversion', 'implicit-bitfield-conversion',
    'implicit-conversion', integer, 'local-bounds', bounds, scudo, all, coverage, realtime, 'alloc-token']).
%% ... x86-64's target string: its parts by commas, a feature as a `-m' flag names one, `no-' before it, arch= and tune= a CPU each once
dr_target_fault(S, T) :- S \== default, atomic_list_concat(Ps0, ',', S),   % the default version's (1.6.214, library(ccl_mv))
    findall(P, ( member(P0, Ps0), atom_codes(P0, Cs0), dr_ap_trim(Cs0, Cs), atom_codes(P, Cs) ), Ps), dr_target_parts(Ps, [], T).
dr_ap_trim(Cs0, Cs) :- ( Cs0 = [0' |Cs1] -> dr_ap_trim(Cs1, Cs) ; Cs = Cs0 ).
dr_target_parts([P|Ps], Seen, T) :-
    (   member(K-W, ['arch='-'unknown CPU \'', 'tune='-'unknown tune CPU \'']), sub_atom(P, 0, _, _, K)
    ->  ( memberchk(K, Seen) -> atomic_list_concat(['duplicate \'', K, '\''], T) ; atom_length(K, KL), sub_atom(P, KL, _, 0, C), dr_target_cpus, ( K == 'arch=' -> Fg = march ; Fg = mtune ), ( ( C == native ; K == 'tune=', C == generic ; \+ ccl_cpu(x86_64, Fg, C) ) -> atomic_list_concat([W, C, '\''], T) ; dr_target_parts(Ps, [K|Seen], T) ) )
    ;   sub_atom(P, 0, _, _, 'fpmath=') -> T = 'unsupported \'fpmath=\''
    ;   ( sub_atom(P, 0, 3, _, 'no-') -> sub_atom(P, 3, _, 0, F) ; F = P ), ( dr_target_feature(F) -> dr_target_parts(Ps, Seen, T) ; sub_atom(F, 0, _, _, 'branch-protection=') -> T = 'unsupported \'branch-protection\'' ; atomic_list_concat(['unsupported \'', F, '\''], T) ) ).
dr_target_cpus :- ensure_loaded(library(ccl_cpus)).
dr_target_feature(F) :- memberchk(F, [sse4, egpr, ndd, zu, nf, ppx, push2pop2, ccmp, 'prefer-256-bit']), !.
dr_target_feature(F) :- F \== '', \+ memberchk(F, ['apx-inline-asm-use-gpr32', 'lvi-cfi', 'lvi-hardening', retpoline, 'retpoline-external-thunk', seses, 'speculative-load-hardening', vzeroupper]), ensure_loaded(library(ccl_cpuflags)), atom_concat('-m', F, Fl), catch(ccl_cpu_flag(x86_64, Fl, _), _, fail), !.
%% ... GNU'S `packed' WHERE IT PACKS NOTHING (1.6.124; clang's handlePackedAttr): `'packed' attribute ignored' of each declarator of
%% objects, functions, typedefs and parameters, and of a member of a character's type `... ignored for field of type 'char''; a
%% list whose subject is not told says it once, but after a body or a key and in a record, whose it is or whose member's
%% ('$dr_uattr_after', '$dr_uattr_depth'). It was one walk's of its own that knew no declarators (dr_ign_scan/3)
dr_uattr_packed(Sub, W, b, LT, Ts) :- atom(W), dr_attr_name_norm(g, W, packed), \+ sub_atom(W, 0, _, _, 'gnu::'),
    (   Sub = fptr(member, _) -> Ts = []
    ;   Sub == none -> ( nb_current('$dr_uattr_after', yes) -> Ts = [] ; nb_current('$dr_uattr_depth', [rec|_]) -> Ts = [] ; nb_current('$dr_uattr_alone', yes) -> Ts = [] ; dr_uattr_packed_w(W, LT, X), Ts = [s(X)] )
    ;   memberchk(Sub, [record, enum]) -> Ts = []
    ;   memberchk(Sub, [member, bitfield]) -> Ts = []
    ;   dr_uattr_packed_w(W, LT, X), Ts = [s(X)] ).
%% ... before a declaration of a tag alone or of a type and nothing it has the declaration's own word (dr_ign_scan/3) and none of an object's (1.6.214): `__attribute__((packed)) struct B { char c; };' had both
dr_uattr_alone([tok(kw, K, _)|Ts]) :- memberchk(K, [struct, union, class, enum]), !, ( Ts = [tok(id, _, _)|Ts1] -> true ; Ts1 = Ts ), ( Ts1 = [tok(p, '{', _)|Ts2] -> dr_skip_braces(Ts2, 1, Ts3) ; Ts3 = Ts1 ), Ts3 = [tok(p, ';', _)|_].
dr_uattr_alone([tok(kw, W, _)|Ts]) :- memberchk(W, [static, extern, const, volatile, register, thread_local]), !, dr_uattr_alone(Ts).
dr_uattr_alone([tok(kw, W, _), tok(p, ';', _)|_]) :- dr_syn_type_word(W).
dr_uattr_packed_w(W, LT, X) :- atomic_list_concat(['\'', W, '\' attribute ignored'], M), dr_uattr_emit(M, ' [-Wignored-attributes]', LT, X).
%% ... clang's nomerge OF AN OBJECT THAT IS NO POINTER TO A FUNCTION (1.6.196; its handleNoMergeAttr): `'nomerge' attribute is ignored
%% because 'a' is not a function pointer', of each declarator by its name ('$dr_uattr_names', a parameter's too, '' of one with none)
dr_uattr_nomerge(Sub, W, b, LT, Ts) :- memberchk(Sub, [object, xobject, local, slocal, param]), atom(W), dr_attr_name_norm(g, W, nomerge), nb_current('$dr_uattr_cur_nm', nm(I, DNs)), ( I =:= 0 -> Ns = DNs ; memberchk(I-Nm, DNs), Ns = [I-Nm] ),
    findall(Tg, ( member(J-nl(N, _, _), Ns), atomic_list_concat(['\'', W, '\' attribute is ignored because \'', N, '\' is not a function pointer'], M), dr_uattr_emit(M, ' [-Wignored-attributes]', LT, X), ( I =:= 0 -> Tg = d(J, X) ; Tg = u(X) ) ), Ts).
%% ... `used' AND `retain' OF AN OBJECT THAT THE DECLARATION DOES NOT DEFINE (1.6.196; clang's checkAttributesAfterMerging, after
%% the declaration's other words, z): `'used' attribute ignored on a non-definition declaration', of each such declarator
dr_uattr_undef(Sub, W, b, LT, Ts) :- atom(W), ( Sub = fptr(S, _) -> true ; S = Sub ), memberchk(S, [object, xobject]), dr_attr_name_norm(g, W, N), memberchk(N, [used, retain]), ( sub_atom(W, 0, _, _, 'gnu::') -> N0 = W ; N0 = N ), nb_current('$dr_uattr_cur_nm', nm(I, DNs)),
    findall(J, ( member(J-nl(_, _, D), DNs), D == decl, ( I =:= 0 -> true ; J =:= I ) ), Js), Js \== [], atomic_list_concat(['\'', N0, '\' attribute ignored on a non-definition declaration'], M), dr_uattr_emit(M, ' [-Wignored-attributes]', LT, X), findall(z(J, X), member(J, Js), Ts).
%% ... `NSObject' (1.6.196; clang's handleObjCNSObject), a pointer's to a record or to void where a typedef names it: an error of a
%% typedef of another type, and a warning of any other declaration, both at the declarator's name
dr_uattr_nsobject(Sub, W, b, _, Ts) :- atom(W), dr_attr_name_norm(g, W, 'NSObject'), ( Sub = fptr(S, _) -> true ; S = Sub ), memberchk(S, [object, xobject, local, slocal, param, member, typedef]), nb_current('$dr_uattr_cur_nm', nm(I, DNs)), !,
    findall(Tg, ( member(J-nl(_, NL, _), DNs), ( I =:= 0 -> true ; J =:= I ),
        (   S == typedef -> ( Sub = fptr(_, _) -> true ; nb_current('$dr_uattr_cur_ty', ty(_, DTs)) -> memberchk(J-Q, DTs), Q \== none, \+ dr_uattr_ns_ptr(Q) ; fail ), M = '\'NSObject\' attribute is for pointer types only', Fl = error
        ;   M = '\'NSObject\' attribute may be put on a typedef only; attribute is ignored', Fl = ' [-WNSObject-attribute]' ),
        dr_uattr_emit(M, Fl, NL, X), ( I =:= 0 -> Tg = d(J, X) ; Tg = u(X) ) ), Ts).
dr_uattr_nsobject(Sub, W, b, LT, [s(X)]) :- memberchk(Sub, [function, method, record, enum, bitfield]), atom(W), dr_attr_name_norm(g, W, 'NSObject'),
    M = '\'NSObject\' attribute may be put on a typedef only; attribute is ignored', dr_uattr_emit(M, ' [-WNSObject-attribute]', LT, X).
dr_uattr_ns_ptr(Q) :- ( sub_atom(Q, B, _, _, '(aka \'') -> B1 is B + 6, sub_atom(Q, B1, _, 0, T0) ; sub_atom(Q, 1, _, 0, T0) ), sub_atom(T0, K, 1, _, '\''), !, sub_atom(T0, 0, K, _, T), atomic_list_concat(Ws0, ' ', T), exclude(dr_uattr_ns_qual, Ws0, Ws), append(Ws1, ['*'|_], Ws), ( Ws1 = [void] ; Ws1 = [struct, _] ; Ws1 = [union, _] ; Ws1 = [C], nb_current('$dr_uattr_classes', Cs), memberchk(C, Cs) ), !.
dr_uattr_ns_qual(W) :- memberchk(W, [const, volatile]).
dr_uattr_names_note(N1, Dc, Ts1, Rest) :- append(DTs0, Rest, Ts1), dr_split_top(DTs0, ',', Parts), findall(J-nl(N, NL, D), ( nth1(J, Parts, P), dr_uattr_lists(P, _, P1), dr_uattr_dstars(P1, _, P2), ( P2 = [tok(id, N, NL)|_] -> true ; N = '', ( append(_, [tok(id, _, NL)|_], P2) -> true ; NL = 0 ) ), ( Dc \== no, \+ ( Dc == yes, dr_uattr_ty_plain(P, PPl), member(tok(p, E, _), PPl), memberchk(E, ['=', '{']) ) -> D = decl ; D = def ) ), JNs), nb_getval('$dr_uattr_names', L0), nb_setval('$dr_uattr_names', [N1-JNs|L0]).
%% ... each declarator's type in clang's words, J-Quoted, `'int *'', `'t4' (aka 'int')', or none, by the declaration's number
dr_uattr_ty_note(N1, HTs, Ts1, Rest, Tys) :- append(DTs0, Rest, Ts1), dr_split_top(DTs0, ',', Parts), dr_uattr_ty_head(HTs, Tys, B), !,
    findall(J-Q, ( nth1(J, Parts, P), ( dr_uattr_ty_decl(P, B, Q0) -> Q = Q0 ; Q = none ) ), DQs), nb_getval('$dr_uattr_tys', L0), nb_setval('$dr_uattr_tys', [N1-DQs|L0]).
%% ... the specifiers' base: b(Text, Aka) -- Aka the typedef's type's text, or none
dr_uattr_ty_head(HTs0, Tys, b(Text, Aka)) :- dr_uattr_ty_plain(HTs0, HTs), findall(Qw, ( member(tok(_, Qw, _), HTs), memberchk(Qw, [const, volatile]) ), Qs0),
    findall(X, ( member(tok(_, X, _), HTs), \+ memberchk(X, [const, volatile, static, extern, typedef, '_Thread_local', '__thread', thread_local]), \+ dr_uattr_spec_word(X) ), Ws),
    ( memberchk(const, Qs0) -> Q1 = ['const '] ; Q1 = [] ), ( memberchk(volatile, Qs0) -> Q2 = ['volatile '] ; Q2 = [] ), append(Q1, Q2, Qs), atomic_list_concat(Qs, QT),
    (   Ws = [X], nb_current('$dr_uattr_classes', Cs), memberchk(X, Cs) -> atom_concat(QT, X, Text), Aka = none   % a C++ class's name (1.6.181)
    ;   Ws = [X], ( memberchk(X, Tys) -> X1 = X ; ccl_lang(cpp), dr_uattr_last(X, X1), memberchk(X1, Tys), \+ ( nb_current('$dr_uattr_classes', Cs1), memberchk(X1, Cs1) ) ) -> nb_getval('$dr_uattr_tdtexts', TT), memberchk(X1-D, TT), atom(D), atom_concat(QT, X, Text), dr_uattr_qual_text(QT, D, Aka)
    ;   Ws = [X], ccl_lang(cpp), dr_uattr_last(X, X1), nb_current('$dr_uattr_classes', Cs1), memberchk(X1, Cs1) -> atom_concat(QT, X, Text), Aka = none
    ;   Ws = [X], ( dr_uattr_libtd(X, _) -> X1 = X ; ccl_lang(cpp), dr_uattr_last(X, X1), dr_uattr_libtd(X1, _) ) -> dr_uattr_lib_text(X1, D), atom_concat(QT, X, Text), ( D == X -> Aka = none ; dr_uattr_qual_text(QT, D, Aka) )   % a library header's typedef, its canonical type (1.6.181)
    ;   Ws = [K, Tag], memberchk(K, [struct, union, enum]), atom(Tag) -> atomic_list_concat([QT, K, ' ', Tag], Text), Aka = none
    ;   dr_uattr_ty_words(Ws, B0) -> atom_concat(QT, B0, Text), Aka = none ).
%% ... the qualifiers of a typedef's name over its type: a pointer's after its `*', `'const caddr_t *' (aka 'char *const *')'
dr_uattr_qual_text('', D, D) :- !.
dr_uattr_qual_text(QT, D, A) :- sub_atom(D, _, 1, 0, '*'), !, sub_atom(QT, 0, _, 1, Q), atom_concat(D, Q, A).
dr_uattr_qual_text(QT, D, A) :- atom_concat(QT, D, A).
dr_uattr_ty_plain([], []).
dr_uattr_ty_plain([tok(id, A, _), tok(p, '(', _), tok(p, '(', _)|Ts], Out) :- memberchk(A, ['__attribute__', '__attribute']), !, dr_uattr_take(Ts, 0, _, [tok(p, ')', _)|Ts1]), dr_uattr_ty_plain(Ts1, Out).
dr_uattr_ty_plain([tok(p, '[', _), tok(p, '[', _)|Ts], Out) :- dr_uattr_close(Ts, 0, _, [tok(p, ']', _)|Ts1]), !, dr_uattr_ty_plain(Ts1, Out).
dr_uattr_ty_plain([T|Ts], [T|Out]) :- dr_uattr_ty_plain(Ts, Out).
%% ... a base's type words in clang's spelling
dr_uattr_ty_words(Ws, B) :- Ws \== [], forall(member(W, Ws), ( memberchk(W, [void, char, short, int, long, signed, unsigned, float, double, '_Bool']) ; memberchk(W, [bool, wchar_t, char8_t, char16_t, char32_t]), ccl_lang(cpp) )),
    ( memberchk(unsigned, Ws) -> U = 'unsigned ' ; U = '' ), findall(x, member(long, Ws), Ls), length(Ls, NL),
    (   memberchk(void, Ws) -> Ws = [void], B = void
    ;   memberchk('_Bool', Ws) -> Ws = ['_Bool'], B = '_Bool'
    ;   member(B0, [bool, wchar_t, char8_t, char16_t, char32_t]), memberchk(B0, Ws) -> Ws = [B0], B = B0   % C++'s (1.6.181)
    ;   memberchk(float, Ws) -> Ws = [float], B = float
    ;   memberchk(double, Ws) -> ( NL =:= 1 -> B = 'long double' ; NL =:= 0, B = double )
    ;   memberchk(char, Ws) -> ( U \== '' -> B = 'unsigned char' ; memberchk(signed, Ws) -> B = 'signed char' ; B = char )
    ;   memberchk(short, Ws) -> atom_concat(U, short, B)
    ;   NL =:= 1 -> atom_concat(U, long, B)
    ;   NL =:= 2 -> atom_concat(U, 'long long', B)
    ;   atom_concat(U, int, B) ).
%% ... a declarator's: its `*'s and their qualifiers, the name, and its bounds, or `(*' name `)' and the bounds; its lists and its
%% value aside
dr_uattr_ty_decl(P0, b(Text, Aka), Q) :- dr_uattr_ty_plain(P0, P1), ( append(P, [tok(p, '=', _)|_], P1) -> true ; P = P1 ),
    dr_uattr_ty_stars(P, SD, R1),
    (   R1 = [tok(id, _, _)|R2] -> dr_uattr_ty_bounds(R2, BD), ( SD == '' -> atom_concat('', BD, D) ; atom_concat(SD, BD, D) )
    ;   R1 == [] -> D = SD   % a parameter of no name (1.6.181)
    ;   SD == '', R1 = [tok(p, '(', _), tok(p, '*', _), tok(id, _, _), tok(p, ')', _)|R2], dr_uattr_ty_bounds(R2, BD) -> atomic_list_concat(['(*)', BD], D) ),
    (   Aka == none -> dr_uattr_ty_compose(Text, D, T), atomic_list_concat(['\'', T, '\''], Q)
    ;   dr_uattr_ty_join(Text, D, T1), dr_uattr_ty_compose(Aka, D, T2), atomic_list_concat(['\'', T1, '\' (aka \'', T2, '\')'], Q) ).
%% ... a typedef's type's text with a declarator's around it: `int (*)[3]' of `int[3]' and `*', `int[2][3]' of `[2]', `int **' of
%% `int *' and `*', `char *const *' -- the text of a function's type is none
dr_uattr_ty_compose(B, '', B) :- !.
dr_uattr_ty_compose(B, D, T) :- \+ ( member(C, ['*', '[', '(']), sub_atom(B, _, _, _, C) ), !, dr_uattr_ty_join(B, D, T).
dr_uattr_ty_compose(B, D, T) :- \+ sub_atom(B, _, _, _, '('), sub_atom(B, K, _, _, '['), !, sub_atom(B, 0, K, _, B0), sub_atom(B, K, _, 0, Bd),
    ( sub_atom(D, 0, 1, _, '[') -> atomic_list_concat([B0, D, Bd], T) ; sub_atom(B0, _, 1, 0, '*') -> atomic_list_concat([B0, '(', D, ')', Bd], T) ; atomic_list_concat([B0, ' (', D, ')', Bd], T) ).
dr_uattr_ty_compose(B, D, T) :- \+ sub_atom(B, _, _, _, '('), ( sub_atom(D, 0, 1, _, '[') -> atom_concat(B, D, T) ; sub_atom(B, _, 1, 0, '*') -> atom_concat(B, D, T) ; atomic_list_concat([B, ' ', D], T) ).
dr_uattr_ty_join(B, '', B) :- !.
dr_uattr_ty_join(B, D, T) :- ( sub_atom(D, 0, 1, _, '[') -> atom_concat(B, D, T) ; atomic_list_concat([B, ' ', D], T) ).
dr_uattr_ty_stars([tok(p, '*', _)|Ts], D, R) :- !, dr_uattr_ty_quals(Ts, Qs, Ts1), atomic_list_concat(Qs, ' ', QT), atom_concat('*', QT, D1), dr_uattr_ty_stars(Ts1, D2, R), ( Qs \== [], D2 \== '' -> atomic_list_concat([D1, ' ', D2], D) ; atom_concat(D1, D2, D) ).
dr_uattr_ty_stars([tok(p, R, _)|Ts], R, Ts) :- memberchk(R, ['&', '&&']), ccl_lang(cpp), !.   % ... a reference's, `int &'
dr_uattr_ty_stars(Ts, '', Ts).
dr_uattr_ty_quals([tok(_, Q, _)|Ts], [Q|Qs], R) :- memberchk(Q, [const, volatile, restrict]), !, dr_uattr_ty_quals(Ts, Qs, R).
dr_uattr_ty_quals(Ts, [], Ts).
dr_uattr_ty_bounds([], '') :- !.
dr_uattr_ty_bounds([tok(p, '[', _), tok(K, N, _), tok(p, ']', _)|Ts], D) :- memberchk(K, [int, uint, long, ulong, llong, ullong]), integer(N), !, dr_uattr_ty_bounds(Ts, D0), atomic_list_concat(['[', N, ']', D0], D).
%% ... AND A FUNCTION'S (1.6.181): a calling convention's error of `...', and the words of nonnull, sentinel, alloc_size and format
%% by the function's type, as a pointer's -- C's `()' sentinel's `requires named arguments' and the others' words of an object,
%% `'nonnull' attribute only applies to functions, methods, and parameters' --; the arguments' words of the table's are the
%% subject's path
dr_uattr_fn_words(fis(Fs), W, Form, Vs, LT, ALT, Ts) :- atom(W), dr_attr_name_norm(g, W, N), dr_uattr_fntype_attr(N), !,   % a calling convention: the first declarator's word alone, after which clang holds the attribute invalid
    (   member(Fi1, Fs), Fi1 \== none, dr_uattr_fn_words(Fi1, W, Form, Vs, LT, ALT, Ts1) -> findall(T, ( member(T0, Ts1), ( T0 = s(X) -> T = t(X) ; T = T0 ) ), Ts)
    ;   Form == b -> dr_uattr_fptr_rule(N, function, none, W, b, Vs, LT, ALT, Ts) ).
dr_uattr_fn_words(fis(Fs), W, Form, Vs, LT, ALT, Ts) :- !, findall(J-Ts1, ( nth1(J, Fs, Fi), Fi \== none, dr_uattr_fn_words(Fi, W, Form, Vs, LT, ALT, Ts1) ), JTs),   % ... of each declarator of several (1.6.181)
    JTs \== [], findall(T, ( member(J-Ts1, JTs), member(T0, Ts1), ( T0 = s(X) -> T = d(J, X) ; T = T0 ) ), Ts).
dr_uattr_fn_words(Fi, W, Form, Vs, LT, ALT, Ts) :- atom(W), Fi = fi(Ps, _, _, _, _), dr_attr_name_norm(g, W, N),
    (   dr_uattr_fntype_attr(N) -> dr_uattr_cc_variadic(N, Fi, W, LT, Ts)
    ;   Ps == noproto -> memberchk(N, [nonnull, sentinel, alloc_size, format]),   % C's `()': sentinel's own words, the others' an object's
        ( N == sentinel -> dr_uattr_fptr_rule(sentinel, function, Fi, W, Form, Vs, LT, ALT, Ts) ; dr_uattr_iwords([it(W, LT, b, LT, [])], object, no, [], _, Ts) )
    ;   memberchk(N, [nonnull, sentinel, alloc_size, format]), \+ ( dr_uattr_arg_words(function, W, Form, LT, ALT, Ws0), Ws0 \== [] ), dr_uattr_fptr_rule(N, function, Fi, W, Form, Vs, LT, ALT, Ts) ), !.
%% a calling convention that refuses `...' where the target takes it (clang's err_cconv_varargs): `variadic function cannot use
%% vectorcall calling convention', an error at the attribute's name
dr_uattr_cc_variadic(N, fi(_, yes, _, _, _), _, LT, [s(X)]) :- memberchk(N, [vectorcall, regcall, swiftcall, swiftasynccall]), \+ dr_attr_in(on(function, _), N, g), !,
    atomic_list_concat(['variadic function cannot use ', N, ' calling convention'], M), dr_uattr_emit(M, error, LT, X).
dr_uattr_fptr_rule(N, _, Fi, W, b, _, LT, _, Ts) :- dr_uattr_fntype_attr(N), dr_uattr_cc_variadic(N, Fi, W, LT, Ts), !.   % ... of a pointer's too (1.6.181)
dr_uattr_fptr_rule(N, _, _, W, b, _, LT, _, Ts) :- dr_uattr_fntype_attr(N), !,   % the type's word, once for every declarator (t)
    ( dr_attr_in(on(function, Words), N, g) -> atomic_list_concat(['\'', W, '\' ', Words], M), dr_uattr_emit(M, ' [-Wignored-attributes]', LT, X), Ts = [t(X)] ; Ts = [] ).
dr_uattr_fptr_rule(N, S0, fi(Ps, _, _, Ar, _), W, Form, Vs, LT, ALT, Ts) :- memberchk(N, [nonnull, alloc_size, format, sentinel]), ( Ar == yes ; Ps == noproto, N \== sentinel ), !,
    dr_uattr_iwords([it(W, LT, Form, ALT, Vs)], S0, no, [], _, Ts).   % an array's and `()''s: the subject's words
dr_uattr_fptr_rule(nonnull, _, fi(Ps, Va, _, _, _), W, n(_), Vs, LT, _, Ts) :- !,   % nonnull(I, ...), clang's handleNonNullAttr (1.6.181): each index in its order
    length(Ps, NP), dr_uattr_nonnull_idx(Vs, 1, Ps, NP, Va, W, LT, Ws, no, Any),
    (   Any == no, Va == no, \+ ( member(K, Ps), memberchk(K, [ptr, str, unknown]) ) -> atomic_list_concat(['\'', W, '\' attribute applied to function with no pointer arguments'], M), dr_uattr_emit(M, ' [-Wignored-attributes]', LT, X), append(Ws, [s(X)], Ts)
    ;   Ts = Ws ).
dr_uattr_fptr_rule(sentinel, S0, Fi, W, Form, Vs, LT, ALT, Ts) :- Form \== b, Vs = [v(V1, _)|Vs1], integer(V1), forall(member(v(V, _), Vs1), integer(V)), !,   % sentinel(N, P), clang's handleSentinelAttr (1.6.181)
    (   V1 < 0 -> dr_uattr_emit('\'sentinel\' parameter 1 less than zero', error, LT, X), Ts = [s(X)]
    ;   Vs1 = [v(V2, _)|_], ( V2 < 0 ; V2 > 1 ) -> dr_uattr_emit('\'sentinel\' parameter 2 not 0 or 1', error, LT, X), Ts = [s(X)]
    ;   dr_uattr_fptr_rule(sentinel, S0, Fi, W, b, [], LT, ALT, Ts) ).
dr_uattr_fptr_rule(nonnull, _, fi(Ps, Va, _, _, _), W, b, _, LT, _, Ts) :- !,
    (   ( Va == yes ; member(K, Ps), memberchk(K, [ptr, str, unknown]) ) -> Ts = []
    ;   atomic_list_concat(['\'', W, '\' attribute applied to function with no pointer arguments'], M), dr_uattr_emit(M, ' [-Wignored-attributes]', LT, X), Ts = [s(X)] ).
dr_uattr_fptr_rule(sentinel, S0, fi(Ps, Va, _, _, _), W, b, _, LT, _, Ts) :- !,
    (   memberchk(S0, [typedef, member]) -> dr_uattr_iwords([it(W, LT, b, LT, [])], S0, no, [], _, Ts)
    ;   Ps == noproto -> atomic_list_concat(['\'', W, '\' attribute requires named arguments'], M), dr_uattr_emit(M, ' [-Wignored-attributes]', LT, X), Ts = [s(X)]
    ;   Va == yes -> Ts = []
    ;   atomic_list_concat(['\'', W, '\' attribute only supported for variadic functions'], M), dr_uattr_emit(M, ' [-Wignored-attributes]', LT, X), Ts = [s(X)] ).
dr_uattr_fptr_rule(alloc_size, _, fi(Ps, _, Rp, _, _), W, n(_), Vs, LT, _, Ts) :- !,
    (   Rp == no -> atomic_list_concat(['\'', W, '\' attribute only applies to return values that are pointers'], M), dr_uattr_emit(M, ' [-Wignored-attributes]', LT, X), Ts = [s(X)]
    ;   length(Ps, NP), dr_uattr_alloc_fault(Vs, 1, Ps, NP, W, LT, E) -> E = e(M, At), dr_uattr_emit(M, error, At, X), Ts = [s(X)]
    ;   Ts = [] ).
dr_uattr_fptr_rule(format, _, _, W, x, [v(Ty0, _), v(F, _), v(A, _)], LT, _, Ts) :- atom(Ty0), integer(F), integer(A), dr_attr_name_norm(g, Ty0, Ty), \+ dr_uattr_fmt_kind(Ty, _), !,   % an archetype that clang knows not (1.6.181)
    atomic_list_concat(['\'', W, '\' attribute argument not supported: ', Ty], M), dr_uattr_emit(M, ' [-Wignored-attributes]', LT, X), Ts = [s(X)].
dr_uattr_fptr_rule(format, _, fi(Ps, Va, _, _, NL), W, x, [v(Ty0, _), v(F, _), v(A, _)], LT, _, Ts) :- atom(Ty0), integer(F), integer(A), dr_attr_name_norm(g, Ty0, Ty), dr_uattr_fmt_kind(Ty, K), K \== ignored, !,
    length(Ps, NP), atomic_list_concat(['\'', W, '\' attribute parameter 2 is out of bounds'], M2), atomic_list_concat(['\'', W, '\' attribute parameter 3 is out of bounds'], M3),
    (   ( F < 1 ; F > NP ) -> Es = [e(M2, error, LT)]
    ;   nth1(F, Ps, PK), PK == unknown -> Es = []
    ;   nth1(F, Ps, PK), PK \== str -> Es = [e('format argument not a string type', error, LT)]
    ;   K == strftime -> ( A =\= 0 -> Es = [e('strftime format attribute requires 3rd parameter to be 0', error, LT)] ; Es = [] )   % (1.6.181)
    ;   A =:= 0 -> Es = []
    ;   Va == yes -> ( A =\= NP + 1 -> Es = [e(M3, error, LT)] ; Es = [] )
    ;   atomic_list_concat(['GCC requires a function with the \'', W, '\' attribute to be variadic'], MG), ( A =< F -> Es = [e(MG, ' [-Wgcc-compat]', NL), e(M3, error, LT)] ; Es = [e(MG, ' [-Wgcc-compat]', NL)] ) ),
    findall(s(X), ( member(e(M, Fl, At), Es), dr_uattr_emit(M, Fl, At, X) ), Ts).
%% ... THE ARCHETYPES (1.6.181; clang's getFormatAttrKind and handleFormatAttr): printf's checks of the format's parameter and of the
%% first argument's are each known archetype's, strftime's third argument is 0 or clang's error `strftime format attribute requires
%% 3rd parameter to be 0', the GCC diagnostics' are ignored, and another name is `'format' attribute argument not supported: bogus'
dr_uattr_fmt_kind(Ty, K) :- ( memberchk(Ty, [printf, scanf, strfmon, gnu_printf, gnu_scanf, gnu_strfmon, syslog, printf0, freebsd_kprintf, os_log, os_trace, kprintf, zcmn_err, 'NSString', 'CFString']) -> K = std
    ; memberchk(Ty, [strftime, gnu_strftime]) -> K = strftime ; memberchk(Ty, [gcc_diag, gcc_cdiag, gcc_cxxdiag, gcc_tdiag]) -> K = ignored ).
%% ... nonnull's indexes: one out of the parameters' bounds, where no `...' ends them, is `'nonnull' attribute parameter I is out of
%% bounds' and the last word, Any stop; one of a parameter that is no pointer `'nonnull' attribute only applies to pointer
%% arguments'
dr_uattr_nonnull_idx([], _, _, _, _, _, _, [], Any, Any).
dr_uattr_nonnull_idx([v(K, _)|Vs], I, Ps, NP, Va, W, LT, Ws, Any0, Any) :- integer(K), I1 is I + 1,
    (   ( K < 1 ; Va == no, K > NP ) -> atomic_list_concat(['\'', W, '\' attribute parameter ', I, ' is out of bounds'], M), dr_uattr_emit(M, error, LT, X), Ws = [s(X)], Any = stop
    ;   K =< NP, nth1(K, Ps, PK), \+ memberchk(PK, [ptr, str, unknown]) -> atomic_list_concat(['\'', W, '\' attribute only applies to pointer arguments'], M), dr_uattr_emit(M, ' [-Wignored-attributes]', LT, X), Ws = [s(X)|Ws1], dr_uattr_nonnull_idx(Vs, I1, Ps, NP, Va, W, LT, Ws1, Any0, Any)
    ;   dr_uattr_nonnull_idx(Vs, I1, Ps, NP, Va, W, LT, Ws, Any0, Any) ).
%% ... the first argument of alloc_size that refers to no parameter or to one of no integer's type, in their order
dr_uattr_alloc_fault([v(K, KL)|Vs], I, Ps, NP, W, LT, E) :- integer(K),
    (   ( K < 1 ; K > NP ) -> atomic_list_concat(['\'', W, '\' attribute parameter ', I, ' is out of bounds'], M), E = e(M, LT)
    ;   nth1(K, Ps, PK), PK \== int, PK \== unknown -> atomic_list_concat(['\'', W, '\' attribute argument may only refer to a function parameter of integer type'], M), E = e(M, KL)
    ;   I1 is I + 1, dr_uattr_alloc_fault(Vs, I1, Ps, NP, W, LT, E) ).
%% the attributes of a function's type: the calling conventions, noreturn, regparm and nocf_check
dr_uattr_fntype_attr(N) :- memberchk(N, [noreturn, regparm, cdecl, stdcall, fastcall, vectorcall, thiscall, pascal, ms_abi, sysv_abi, pcs, preserve_most, preserve_all, preserve_none, swiftcall, swiftasynccall, nocf_check, aarch64_vector_pcs, aarch64_sve_pcs, intel_ocl_bicc, regcall, riscv_vector_cc, m68k_rtd]).
%% a word's time by the table (ccl_attr_mode/6): the type's, once (t) or of each declarator (u), or not settled (o)
dr_uattr_timed(Sub, W, Form, Ts0, Ts) :- atom(W), dr_attr_name_norm(g, W, N), dr_attr_in(mode(Sub, Form, Mode), N, g), !, ( ( Mode == type ; memberchk(N, [amdgpu_kernel, device_kernel]) ) -> Tag = t ; Mode == types -> Tag = u ; Tag = o ),
    findall(T, ( member(T0, Ts0), ( T0 = s(X) -> T =.. [Tag, X] ; T = T0 ) ), Ts).
dr_uattr_timed(_, _, _, Ts, Ts).
%% the table's words of a name with this form of arguments: a word that names its argument at the argument's line. Of a
%% declaration whose subject is not told, the word of a string that is none alone, which clang's parse says before it knows
%% the subject, where the table has it for an object and for a function
dr_uattr_arg_words(Sub, W, h(H), LT, ALT, Ws) :- !, ( dr_uattr_hand_words(Sub, H, W, M, At0) -> ( At0 == arg -> At = ALT ; At = LT ), dr_uattr_emit(M, error, At, X), Ws = [p(X)] ; dr_uattr_arg_words(Sub, W, x, LT, ALT, Ws) ).   % the hand forms (1.6.191, dr_uattr_hand_form/4)
dr_uattr_arg_words(_, W, e, LT, _, [p(X)]) :- atom(W), dr_attr_name_norm(g, W, N), memberchk(N, [counted_by, counted_by_or_null, sized_by, sized_by_or_null]), !, dr_uattr_emit('argument required after attribute', error, LT, X).   % clang's parse of a bound's attribute (1.6.196)
dr_uattr_arg_words(_, W, s, _, _, []) :- nb_current('$dr_uattr_thr', yes), atom(W), dr_attr_name_norm(g, W, tls_model), !.   % a thread's object, `static __thread int t' of a block too: the table was asked over a plain one (1.6.196)
dr_uattr_arg_words(fptr(_, _), W, Form, LT, ALT, Ws) :- !, dr_uattr_arg_words(none, W, Form, LT, ALT, Ws).   % a pointer to a function's: the parse's alone, as before its subject was told (1.6.179)
dr_uattr_arg_words(none, W, Form, _, ALT, Ws) :- !,
    (   Form \== b, Form \== x, atom(W), dr_attr_name_norm(g, W, N), dr_attr_in(args(object, Form, Ids), N, g), dr_attr_in(args(function, Form, Ids2), N, g), Ids == Ids2,
        forall(member(Id, Ids), ( ccl_attr_msg(Id, error, Pre, _, _), Pre \== '' ))
    ->  findall(p(X), ( member(Id, Ids), ccl_attr_msg(Id, _, Pre, Post, _), atomic_list_concat([Pre, '\'', W, '\'', Post], M), dr_uattr_emit(M, error, ALT, X) ), Ws)
    ;   Ws = [] ).
dr_uattr_arg_words(Sub, W, Form, LT, ALT, Ws) :- atom(W), dr_attr_name_norm(g, W, N), dr_attr_in(args(Sub, Form, Ids), N, g), !,
    findall(T, ( member(Id, Ids), ccl_attr_msg(Id, Lv, Pre, Post, Fl0), atomic_list_concat([Pre, '\'', W, '\'', Post], M), ( Lv == error -> Fl = error ; Fl = Fl0 ), ( Pre == '' -> At = LT, T = s(X) ; At = ALT, T = p(X) ), dr_uattr_emit(M, Fl, At, X) ), Ws).   % a word that names its argument first is the parse's (p), said before the declaration's others
dr_uattr_arg_words(_, _, _, _, _, []).
dr_uattr_hand_words(Sub, format3, W, M, attr) :- ( Sub == function ; Sub = fptr(_, _) ), !, atomic_list_concat(['\'', W, '\' attribute requires exactly 3 arguments'], M).
dr_uattr_hand_words(_, strlit, W, M, arg) :- atomic_list_concat(['expected string literal as argument of \'', W, '\' attribute'], M).
dr_uattr_hand_words(_, vint, _, 'vector_size attribute requires an integer constant', attr).
%% a name alone beside an earlier one of its declaration: the first that it is not compatible with, in the lists' order
dr_uattr_pair_words(Sub, W, LT, Ks0, Ks, Ws) :- atom(W), dr_attr_name_norm(g, W, N), reverse(Ks0, Ks1), member(WA-LTA, Ks1), dr_attr_name_norm(g, WA, NA), dr_attr_in(pair(NA, Sub, Ps), N, g), !,
    ( member(p(Lv, _, Text, _), Ps), Lv \== note, \+ sub_atom(Text, _, _, _, '%') -> W == N, WA == NA ; true ),   % a calling convention's words name the two as the table has them
    dr_uattr_pair_emit(Ps, n(NA, WA), LTA, n(N, W), LT, Ws), ( Ps = [p(error, _, _, _)|_] -> Ks = Ks0 ; Ps = [p(_, a, _, _)|_] -> exclude(==(WA-LTA), Ks0, Ks2), Ks = [W-LT|Ks2] ; Ks = Ks0 ).
dr_uattr_pair_emit([p(Lv, At, Text, Fl0)|Ps], NA, LTA, WB, LTB, [X]) :- Lv \== note, dr_uattr_pair_text(Text, NA, WB, M), ( Lv == error -> Fl = error ; Fl = Fl0 ), ( At == a -> LT = LTA ; LT = LTB ),
    dr_uattr_emit(M, Fl, LT, X0), nb_current('$pp_skipped_of', F),
    findall(N, ( member(p(note, At1, T, _), Ps), ( At1 == a -> LN = LTA ; LN = LTB ), dr_line_file(LN, L), ( integer(LN) -> MNs = [] ; dr_arg_notes(LN, plain, MNs) ), member(N, [t(F, L, T)|MNs]) ), Ns),   % the note at the other's place, with that place's own macros
    ( Ns == [] -> X = X0 ; X0 = w(mnoted(TW, Ns0), Q, L0) -> append(Ns0, Ns, Ns1), X = w(mnoted(TW, Ns1), Q, L0) ; X0 = w(TW, Q, L0), X = w(mnoted(TW, Ns), Q, L0) ).
%% ... the two in a word: %A and %B by their names, %a and %b as they are written -- clang's words differ in it, `'__cold__' and
%% 'hot'', `'nonallocating' and 'allocating'', and the table has each as clang answered the two spellings
dr_uattr_pair_text(Text, A, B, M) :- atomic_list_concat(Parts, '%', Text), dr_uattr_pair_parts(Parts, A, B, Ps), atomic_list_concat(Ps, M).
dr_uattr_pair_parts([P], _, _, [P]) :- !.
dr_uattr_pair_parts([P, Q|Qs], n(NA, WA), n(NB, WB), [P, X|Ps]) :- sub_atom(Q, 0, 1, _, C), sub_atom(Q, 1, _, 0, Q1), ( C == 'A' -> dr_uattr_scoped_name(WA, NA, X) ; C == a -> X = WA ; C == 'B' -> dr_uattr_scoped_name(WB, NB, X) ; C == b -> X = WB ), dr_uattr_pair_parts([Q1|Qs], n(NA, WA), n(NB, WB), Ps).
dr_uattr_scoped_name(W, N, X) :- ( sub_atom(W, 0, _, _, 'gnu::') -> atom_concat('gnu::', N, X) ; X = N ).   % ... with the brackets' scope (1.6.196)
%% the tokens of GNU's list to the first `)' that no `(' of the list opened, and of the brackets' to such a `]': the first of the
%% pair that ends the list (a copy that asked for both closed where this one does)
dr_uattr_take([tok(p, ')', _)|Rest], 0, [], Rest) :- !.
dr_uattr_take([T|Ts], D, [T|In], Rest) :- dr_tok_depth(T, D, D1), D1 >= 0, dr_uattr_take(Ts, D1, In, Rest).
dr_uattr_close([tok(p, ']', _)|Rest], 0, [], Rest) :- !.
dr_uattr_close([T|Ts], D, [T|In], Rest) :- dr_tok_depth(T, D, D1), D1 >= 0, dr_uattr_close(Ts, D1, In, Rest).
%% a list that names a macro of the run, its tokens with the macros' bodies in place
dr_uattr_inner(yes, In, XIn) :- member(tok(id, M, _), In), dr_macro_body(M, _, _), catch(dr_xtoks(In, [], XIn0), _, fail), !, XIn = XIn0.
dr_uattr_inner(_, In, In).
%% the brackets' names in their order, each with its scope as written, '' where it has none: `[[using S: a, b]]', `[[S::a(x), b]]'
dr_uattr_list([tok(_, using, _), tok(K, S, _), tok(p, ':', _)|Ts], Ns) :- memberchk(K, [id, kw]), !, dr_uattr_items(Ts, u(S), Ns).
dr_uattr_list(Ts, Ns) :- dr_uattr_items(Ts, none, Ns).
dr_uattr_items([], _, []) :- !.
dr_uattr_items([tok(p, ',', _)|Ts], U, Ns) :- !, dr_uattr_items(Ts, U, Ns).
dr_uattr_items([tok(K1, S, LT), tok(p, '::', _), tok(K2, N, _)|Ts], none, [b(S, N, LT)|Ns]) :- memberchk(K1, [id, kw]), memberchk(K2, [id, kw]), !, dr_uattr_args(Ts, Ts1), dr_uattr_items(Ts1, none, Ns).
dr_uattr_items([tok(K1, S, LT), tok(p, ':', _), tok(p, ':', _), tok(K2, N, _)|Ts], none, [b(S, N, LT)|Ns]) :- memberchk(K1, [id, kw]), memberchk(K2, [id, kw]), !, dr_uattr_args(Ts, Ts1), dr_uattr_items(Ts1, none, Ns).
dr_uattr_items([tok(K, N, LT)|Ts], U, [b(S, N, LT)|Ns]) :- memberchk(K, [id, kw]), ( U = u(S) -> true ; S = '' ), dr_uattr_args(Ts, Ts1), dr_uattr_items(Ts1, U, Ns).
dr_uattr_args([tok(p, '(', _)|Ts], Rest) :- !, dr_skip_braces(Ts, 1, Rest).
dr_uattr_args(Ts, Ts).
%% the word at its line, with its macro's notes where a macro wrote the name
dr_uattr_emit(M, Fl, LT, W) :- integer(LT), !, W = w(tokw(M, Fl), none, LT).
dr_uattr_emit(M, Fl, LT, W) :- dr_line_file(LT, L), ( sub_atom(M, _, _, _, 'did you mean') -> Mode = fix ; sub_atom(M, 0, _, _, 'unknown attribute') -> Mode = ranged ; Mode = plain ),
    dr_arg_notes(LT, Mode, Ns), ( Ns == [] -> W = w(tokw(M, Fl), none, L) ; W = w(mnoted(tokw(M, Fl), Ns), none, L) ).
%% THE NOTES OF A NAME THAT A MACRO IS GIVEN (clang's DiagnosticRenderer::emitMacroExpansions and its
%% checkRangesForMacroArgExpansion): a word whose place and ranges lie in one argument says no note of the macro that takes
%% it, nor of the levels inside that one -- `CC(cold) int v;' and `WRAP(__attribute__((zzq)) int v;)' say none, and
%% `CC(SN)', an argument that is a macro's name, says SN's alone. BY THE WORD'S RANGES: a word with a fix, clang's nearest
%% name, has a range past the argument and says each level (fix); `unknown attribute' with no fix has the name's range, and
%% loses the arguments' levels at the inner end alone (ranged) -- `AP2(G3)', a function-like macro's name given and called
%% in the body, says AP2's and G3's --; a word of no range, the subject's and the other language's, loses every level
%% from the outermost argument's inward (plain) -- `AP2(G2)' says none. A macro's name that another macro is given has its
%% body in place before the argument is, so the argument's level is the inner one: TN's note, then CC's
%% (dr_line_norm/2). The notes were each level's, the taking macro's first
dr_arg_notes(LT, Mode, Ns) :- dr_line_norm(LT, T), dr_line_levels(T, Ls), ( Mode == fix -> Ks = Ls ; Mode == ranged -> dr_levels_less_args(Ls, Ks) ; dr_levels_before_arg(Ls, Ks) ),
    findall(N, ( member(l(_, M, BL), Ks), dr_macro_note(M, BL, N0), member(N, N0) ), Ns).
dr_line_norm(L, L) :- integer(L), !.
dr_line_norm(b(U, M, BL), T) :- !, dr_line_norm(U, U1), ( U1 = a(O, M1, BL1), dr_macro_body(M, obj, _) -> dr_line_norm(b(O, M, BL), T0), T = a(T0, M1, BL1) ; T = b(U1, M, BL) ).
dr_line_norm(a(O, M, BL), a(O1, M, BL)) :- dr_line_norm(O, O1).
%% a line term's levels, the outermost first: l(b, Macro, BodyLine) a body's, l(a, Macro, BodyLine) an argument's
dr_line_levels(L, []) :- integer(L), !.
dr_line_levels(b(U, M, BL), Ls) :- !, dr_line_levels(U, Ls0), append(Ls0, [l(b, M, BL)], Ls).
dr_line_levels(a(O, M, BL), Ls) :- dr_line_levels(O, Ls0), append(Ls0, [l(a, M, BL)], Ls).
dr_levels_before_arg([l(b, M, BL)|Ls], [l(b, M, BL)|Ks]) :- !, dr_levels_before_arg(Ls, Ks).
dr_levels_before_arg(_, []).
dr_levels_less_args(Ls, Ks) :- ( append(Ks0, [l(a, _, _)], Ls) -> dr_levels_less_args(Ks0, Ks) ; Ks = Ls ).
%% dr_uattr_word(+Key, +Written, -Words, -Flag): Key g, GNU's syntax, or b(Scope) as written; fails for a name that clang
%% knows and takes. ... AND AN ATTRIBUTE OF ANOTHER LANGUAGE (clang's diagnoseLangOpts, -Wignored-attributes): `'device' attribute
%% ignored' for CUDA's, OpenCL's, SYCL's and Objective-C's names in GNU's syntax, C++'s in C and C's in C++ -- the names of
%% which clang says so before a file's object, a function, a block's object, a parameter, a member and a typedef alike
%% (ccl_attr_ignored/3)
dr_uattr_word(g, W, M, ' [-Wunknown-attributes]') :- atom(W), dr_attr_name_norm(g, W, N), \+ dr_attr_in(known, N, g), !, dr_attr_names(Ns),
    (   dr_typo_correct(N, Ns, B), B \== N, dr_attr_in(has, B, g) -> atomic_list_concat(['unknown attribute \'', W, '\' ignored; did you mean \'', B, '\'?'], M)
    ;   atomic_list_concat(['unknown attribute \'', W, '\' ignored'], M) ).
dr_uattr_word(g, W, M, ' [-Wignored-attributes]') :- atom(W), dr_attr_name_norm(g, W, N), dr_attr_in(ignored, N, g), !, atomic_list_concat(['\'', W, '\' attribute ignored'], M).
dr_uattr_word(b(S0), W, M, ' [-Wunknown-attributes]') :- atom(W), atom(S0), dr_attr_scope_norm(S0, S), dr_attr_name_norm(b(S), W, N), \+ dr_attr_in(known, N, b(S)), dr_attr_full(S, N, Shown),
    ccl_attr_scopes(Ss), ( S \== '', \+ memberchk(S, Ss), dr_typo_correct(S, Ss, CS) -> S2 = CS, SC = yes ; S2 = S, SC = no ),
    dr_attr_name_norm(b(S2), W, N2), dr_attr_names(Ns), ( dr_typo_correct(N2, Ns, B), B \== N2, dr_attr_in(has, B, b(S2)) -> N3 = B, NC = yes ; N3 = N2, NC = no ),
    (   ( SC == yes ; NC == yes ) -> dr_attr_full(S2, N3, Full), atomic_list_concat(['unknown attribute \'', Shown, '\' ignored; did you mean \'', Full, '\'?'], M)
    ;   atomic_list_concat(['unknown attribute \'', Shown, '\' ignored'], M) ).
dr_attr_full(S, N, Full) :- ( S == '' -> Full = N ; atomic_list_concat([S, '::', N], Full) ).
%% the candidates of clang's nearest name, the table's rows in their order (ccl_attr_name_row/2)
dr_attr_names(Ns) :- findall(N, ( ccl_attr_name_row(_, R), member(N, R) ), Ns).
dr_attr_scope_norm(S0, S) :- ( memberchk(S0, ['_Clang', '__clang__']) -> S = clang ; S0 == '__gnu__' -> S = gnu ; S = S0 ).
dr_attr_name_norm(g, W, N) :- ( sub_atom(W, 0, 5, _, 'gnu::') -> sub_atom(W, 5, _, 0, N) ; sub_atom(W, 0, 7, _, 'clang::') -> sub_atom(W, 7, _, 0, N) ), !.   % the brackets' name as it is shown (1.6.196)
dr_attr_name_norm(Key, N0, N) :- ( ( Key == g ; Key = b(S), memberchk(S, ['', gnu, clang]) ), atom_length(N0, L), L >= 4, sub_atom(N0, 0, 2, _, '__'), sub_atom(N0, _, 2, 0, '__') -> L2 is L - 4, sub_atom(N0, 2, L2, _, N) ; N = N0 ).
%% clang's answer for this build's language and machine
dr_attr_in(on(fptr(Sub, _), W), N, Key) :- !, dr_attr_in(on(Sub, W), N, Key), dr_attr_fptr_word(W).   % a pointer to a function (1.6.179, dr_uattr_odecl/5)
dr_attr_in(Table, N, Key) :- dr_attr_xobject(Table, T1), !, \+ ( T1 = args(_, _, _), N == init_priority, ccl_lang(cpp) ), dr_attr_in(T1, N, Key).   % a block's extern object
dr_attr_in(Table, N, Key) :- ( ccl_lang(cpp) -> Lang = cpp ; Lang = c ), ( catch(pp_arch(A0), _, fail), memberchk(A0, [arm64, aarch64]) -> Arch = aarch64 ; Arch = x86_64 ),
    ( Table == known -> ccl_attr_known(N, Key, L, A) ; Table == has -> ccl_attr_has(N, Key, L, A) ; Table = on(Sub, Words) -> ccl_attr_on(N, Sub, L, A, Words) ; Table = args(Sub, Form, Ids) -> ccl_attr_args(N, Sub, Forms, L, A, Ids), memberchk(Form, Forms) ; Table = pair(NA, Sub, Ps) -> ccl_attr_pair(NA, N, Sub, L, A, Ps) ; Table == gcc -> ccl_attr_gcc(N, L, A) ; Table = ignored_but(IForm) -> ccl_attr_ignored_but(N, IForms, L, A), memberchk(IForm, IForms) ; Table = mode(Sub, Form, Mode) -> ccl_attr_mode(N, Sub, Forms, L, A, Mode), memberchk(Form, Forms) ; ccl_attr_ignored(N, L, A) ), ( L == any ; L == Lang ), ( A == any ; A == Arch ), !.
%% A BLOCK'S EXTERN OBJECT (1.6.169, `xobject') has the words of the file's object -- `extern int v __attribute__((cold));' in a
%% function is `'cold' attribute only applies to functions' -- but of C++'s `init_priority', which clang refuses there by its
%% scope before it reads the argument; and C's `pure' and `const' on it are the driver's, since the lowering says them of a
%% file's object alone (dr_uattr_on_word/5)
%% A POINTER TO A FUNCTION AND A TYPEDEF'S FUNCTION TYPE (1.6.179) have the subject's word where clang says the same of an `int' and
%% of them: `only applies to functions', `... and statements', `... and Objective-C methods' and `used''s -- `attribute ignored' of
%% every subject is no subject's (ccl_attr_ignored/3); the table holds no row of the arguments, of a pair or of a time of
%% fptr(S). Clang says other words of the attributes that a function's type or pointer takes -- `nonnull', `format', `sentinel',
%% `alloc_size', a calling convention -- and none of `noreturn', `nothrow' and `warn_unused_result'
dr_attr_fptr_word(W) :- atom(W), memberchk(W, ['attribute only applies to functions', 'attribute only applies to functions and statements', 'attribute only applies to functions and Objective-C methods', 'attribute only applies to variables with non-local storage, functions, and Objective-C methods']).
dr_attr_xobject(on(method, W), on(function, W)).   % a member function's, a function's (1.6.196)
dr_attr_xobject(args(method, F, I), args(function, F, I)).
dr_attr_xobject(pair(NA, method, Ps), pair(NA, function, Ps)).
dr_attr_xobject(mode(method, F, M), mode(function, F, M)).
dr_attr_xobject(on(xobject, W), on(object, W)).
dr_attr_xobject(args(xobject, F, I), args(object, F, I)).
dr_attr_xobject(pair(NA, xobject, Ps), pair(NA, object, Ps)).
dr_attr_xobject(mode(xobject, F, M), mode(object, F, M)).
%% ... AND THE WORDS THAT A SUBJECT GIVES (clang's -Wignored-attributes, its `warn_attribute_wrong_decl_type_str' and
%% `warn_cconv_unsupported'; ccl_attr_on/5): `'cold' attribute only applies to functions' of a file's object and `'stdcall'
%% calling convention is not supported for this target' of a function, the name as it is written, among the list's other
%% words in the tokens' order. The subject is told for a declaration at file scope of a shape that clang was asked in: type
%% words and `*' alone before the name, the lists among them, after the name and after the parameters; then `;', `=' or `['
%% with one declarator, an object, or `(' before `)' or a first parameter of type words, a function, a definition too where
%% no list follows its parameters. The name is no macro of the run and no group that the preprocessor skipped lies among the
%% declaration's lines. Arguments change no word of `only applies to', which clang says before it counts them; a calling
%% convention's is said of a name with none, where clang's is an error. Each such attribute was dropped with no word. `pure'
%% and `const' on an object are this walk's in C too since 1.6.179, each written attribute once and a macro's with its notes,
%% as clang says them: the lowering said them from 1.6.159, each name of a declaration once and with no note
dr_uattr_on_word(Sub, Bare, W, M, ' [-Wignored-attributes]') :- atom(W), dr_attr_name_norm(g, W, N),
    dr_attr_in(on(Sub, Words), N, g), ( Bare == yes -> true ; sub_atom(Words, 0, _, _, 'attribute only applies to') ), atomic_list_concat(['\'', W, '\' ', Words], M).
%% dr_uattr_decls(+Tokens, +Skipped, -Marks): EACH LIST OF A DECLARATION WHOSE SUBJECT IS TOLD, In-m(Subject, Id, Declarators,
%% Index, Gcc), in the tokens' order. 1.6.167 told a file's object and a function; 1.6.169 WALKS EVERY SCOPE -- the file's and,
%% in C++, a namespace's and a linkage specification's; a record's body, its members; a function's body and its blocks, the
%% block's objects of automatic storage and its labels; an enumeration's body, its enumerators -- and tells a parameter of a
%% function's declarator, a typedef, a record and an enumeration at the key and after the body, and a declaration of two
%% declarators and more, each an object's. A type is type words, a record's key and tag, or a typedef's name of the file's
%% own that names an object type. Id is the declaration's number, p(Id, J) its J-th parameter's; Index 0 a list before the
%% first declarator's `*' or name, else the declarator's number; Gcc `gcc' a list after a definition's parameters on the
%% declaration's first line
dr_uattr_decls(Ts0, Sk, Marks) :- ( ccl_lang(cpp), memberchk(tok(p, '::', _), Ts0) -> dr_uattr_quals(Ts0, Ts) ; Ts = Ts0 ), nb_setval('$dr_uattr_tdkinds', []), nb_setval('$dr_uattr_fis', []), nb_setval('$dr_uattr_tys', []), nb_setval('$dr_uattr_names', []), nb_setval('$dr_uattr_thrs', []), nb_setval('$dr_uattr_tdtexts', []), nb_setval('$dr_uattr_keys', []), nb_setval('$dr_uattr_dcls', []), nb_setval('$dr_uattr_ns', [0]), dr_uattr_tynames(Ts, [], Tys0), dr_uattr_classes(Ts, Cs), nb_setval('$dr_uattr_classes', Cs), append(Tys0, Cs, Tys), dr_uattr_walk(Ts, [file], start, [], e(Sk, Tys), 0, Marks).
%% ... C++'S QUALIFIED NAMES (1.6.196), `std::size_t', `n::I', `S::f', one token to the walk, a type's where its last name is; the
%% lists' own tokens stay, the scan's
dr_uattr_quals([], []) :- !.
dr_uattr_quals(Ts, Out) :- ( Ts = [tok(id, A, _), tok(p, '(', _), tok(p, '(', _)|T1], memberchk(A, ['__attribute__', '__attribute']), dr_unseq_paren(T1, 2, _, T2) ; Ts = [tok(p, '[', _), tok(p, '[', _)|T1], dr_uattr_close(T1, 0, _, T2) ), !, append(Pre, T2, Ts), append(Pre, Out1, Out), dr_uattr_quals(T2, Out1).
dr_uattr_quals([tok(id, A, L), tok(p, '::', _), tok(id, B, _)|Ts], Out) :- !, atomic_list_concat([A, '::', B], N), dr_uattr_quals([tok(id, N, L)|Ts], Out).
dr_uattr_quals([T|Ts], [T|Out]) :- dr_uattr_quals(Ts, Out).
dr_uattr_last(W, B) :- atomic_list_concat(Ps, '::', W), Ps = [_, _|_], last(Ps, B).
%% dr_uattr_walk(+Tokens, +Scopes, +Before, +Last, +Env, +N0, -Marks): Scopes the open braces' and parentheses' kinds -- file,
%% rec, fn, enumb, other, par --, Before what the last token left -- start, open, `;', `}', `,' or other --, Last the two
%% tokens before a `{'
dr_uattr_walk([], _, _, _, _, _, []) :- !.
dr_uattr_walk(Ts, [C|St], Prev, _, E, N0, Marks) :- memberchk(C, [file, fn, rec]), memberchk(Prev, [start, open, ';', '}']),
    once(dr_uattr_decl(C, Ts, E, N0, N1, Ms, Rest, Hist)), Ms \== [], E = e(Sk, _), dr_uattr_decl_lines(Ts, Rest, Sk), !,
    append(Ms, Marks1, Marks), dr_uattr_walk(Rest, [C|St], other, Hist, E, N1, Marks1).
dr_uattr_walk(Ts, [fn|St], Prev, _, E, N0, Marks) :- memberchk(Prev, [open, ';', '}']), Ts = [tok(p, '[', _), tok(p, '[', _)|_], dr_uattr_lead(Ts, Ls, Ts1), Ts1 = [tok(id, _, _), tok(p, ':', _)|_], !,   % the brackets' lists before a label's name (1.6.196)
    N1 is N0 + 1, dr_uattr_marks(Ls, m(label, N1, 1, 0, no), Ms), append(Ms, Marks1, Marks), dr_uattr_walk(Ts1, [fn|St], ';', [], E, N1, Marks1).
dr_uattr_walk(Ts, [C|St], Prev, _, E, N0, Marks) :- memberchk(C, [file, fn, rec]), memberchk(Prev, [start, open, ';', '}']), dr_uattr_tag_lead(Ts, Ls, Ts1), Ls \== [], dr_uattr_tag_body(Ts1, Ts2), Ts2 \= [tok(p, ';', _)|_], dr_uattr_odecls(Ts2, no, _, 1, DLs, _), length(DLs, K), !,   % lists before a record that is defined with its objects: the objects' (1.6.196)
    append(KTs, Ts1, Ts), findall(tok(kw, KW, 0), ( member(tok(_, KW, _), KTs), memberchk(KW, [typedef, extern, static]) ), KHist), dr_uattr_key_sub(KHist, C, Sub), N1 is N0 + 1, dr_uattr_marks(Ls, m(Sub, N1, K, 0, no), Ms), append(Ms, Marks1, Marks), dr_uattr_walk(Ts1, [C|St], other, KHist, E, N1, Marks1).
dr_uattr_walk([tok(K, extern, L), tok(str, _, _)|Ts0], [file|St], Prev, _, E, N0, Marks) :- memberchk(Prev, [start, open, ';', '}']), Ts0 \= [tok(p, '{', _)|_], ccl_lang(cpp), !, dr_uattr_lead(Ts0, _, Ts1), append(BTs, Ts1, Ts0), append(BTs, [tok(K, extern, L)|Ts1], Ts), dr_uattr_walk(Ts, [file|St], start, [], E, N0, Marks).   % `extern "C" [[gnu::cold]] int ec;', an `extern' declaration ([dcl.link]/8)
dr_uattr_walk(Ts, [C|St], Prev, _, E, N0, Marks) :- memberchk(C, [file, fn, rec]), memberchk(Prev, [start, open, ';', '}']), Ts = [tok(p, '[', _), tok(p, '[', _)|_], dr_uattr_lead(Ts, Ls, Ts1), ( dr_uattr_tag_alone(Ts1) -> Mis = misplaced ; Ts1 = [tok(_, extern, _), tok(str, _, _)|_], ccl_lang(cpp), Mis = noplace ), !,   % ... and before a tag's declaration of no object, `misplaced attributes'
    N1 is N0 + 1, dr_uattr_marks(Ls, m(Mis, N1, 1, 0, no), Ms), append(Ms, Marks1, Marks), dr_uattr_walk(Ts1, [C|St], other, [], E, N1, Marks1).
dr_uattr_walk(Ts, [rec|St], Prev, _, E, N0, Marks) :- memberchk(Prev, [start, open, ';', '}']), ccl_lang(cpp), dr_uattr_method(Ts, HLs, PLs, Pms, Rest), E = e(Sk, Tys), N1 is N0 + 1, ( Pms == [] -> PMs = [] ; dr_split_top(Pms, ',', Parts), dr_uattr_params(Parts, Tys, N1, 1, PMs) ), ( HLs \== [] -> true ; PLs \== [] -> true ; PMs \== [] ), dr_uattr_decl_lines(Ts, Rest, Sk), !,   % a member function (1.6.196)
    dr_uattr_marks(HLs, m(method, N1, 1, 0, no), M1), dr_uattr_marks(PLs, m(method, N1, 1, 1, no), M2), append([M1, PMs, M2], Ms), append(Ms, Marks1, Marks), dr_uattr_walk(Rest, [rec|St], other, [tok(p, ')', 0)], E, N1, Marks1).
dr_uattr_walk([tok(id, _, _), tok(p, ':', _)|Ts], [fn|St], Prev, _, E, N0, Marks) :- memberchk(Prev, [open, ';', '}']), dr_uattr_lists(Ts, Ls, Ts1), Ls \== [], dr_uattr_label_end(Ts1), !,   % a label's lists before `;', and before any statement but a declaration in C (1.6.196)
    N1 is N0 + 1, dr_uattr_marks(Ls, m(label, N1, 1, 0, no), Ms), append(Ms, Marks1, Marks), dr_uattr_walk(Ts1, [fn|St], other, [], E, N1, Marks1).
dr_uattr_walk(Ts, [fn|St], Prev, _, E, N0, Marks) :- memberchk(Prev, [open, ';', '}']), Ts = [tok(id, A, _)|_], memberchk(A, ['__attribute__', '__attribute']), dr_uattr_lists(Ts, Ls, Ts1), Ts1 = [tok(id, _, _), tok(p, ':', _)|_], !,   % ... and before its name
    N1 is N0 + 1, dr_uattr_marks(Ls, m(label, N1, 1, 0, no), Ms), append(Ms, Marks1, Marks), dr_uattr_walk(Ts1, [fn|St], ';', [], E, N1, Marks1).
dr_uattr_walk([tok(kw, W, _), tok(p, ':', _)|Ts], [rec|St], _, _, E, N, Marks) :- memberchk(W, [public, private, protected]), !, dr_uattr_walk(Ts, [rec|St], ';', [], E, N, Marks).   % C++'s access label: a member may begin after it
dr_uattr_walk([tok(kw, W, L)|Ts], [C|St], _, Hist, E, N0, Marks) :- memberchk(C, [file, fn, rec]), memberchk(W, [struct, union, class, enum]),   % a record's or an enumeration's key, its lists, its tag and its body
    dr_uattr_lists(Ts, Ls, Ts10), dr_uattr_no_final(Ts10, Ts1), ( Ts1 = [tok(id, _, _), tok(p, '{', _)|Ts2] -> true ; Ts1 = [tok(p, '{', _)|Ts2] -> true ; W \== enum, Ts1 = [tok(id, _, _), tok(p, ':', _)|Ts1b], dr_uattr_bases(Ts1b, Ts2) ), E = e(Sk, _), dr_uattr_decl_lines([tok(kw, W, L)], Ts2, Sk), !,
    nb_getval('$dr_uattr_keys', KSt), ( Ts1 = [tok(id, Tg0, _)|_] -> true ; Tg0 = '' ), nb_setval('$dr_uattr_keys', [key(Hist, W, Tg0)|KSt]), ( W == enum -> Sub = enum, B = enumb ; Sub = record, B = rec ), N1 is N0 + 1,
    dr_uattr_marks(Ls, m(Sub, N1, 1, 0, no), Ms), append(Ms, Marks1, Marks), dr_uattr_walk(Ts2, [B, C|St], open, [], E, N1, Marks1).
dr_uattr_walk([tok(id, _, _)|Ts], [enumb|St], Prev, _, E, N0, Marks) :- memberchk(Prev, [open, ',']), dr_uattr_lists(Ts, Ls, Ts1), Ls \== [], Ts1 = [tok(p, P, _)|_], memberchk(P, ['=', ',', '}']), !,   % an enumerator's lists
    N1 is N0 + 1, dr_uattr_marks(Ls, m(enumerator, N1, 1, 0, no), Ms), append(Ms, Marks1, Marks), dr_uattr_walk(Ts1, [enumb|St], other, [], E, N1, Marks1).
dr_uattr_walk([tok(p, '}', _)|Ts], [B, C|St], _, _, E, N0, Marks) :- memberchk(B, [rec, enumb]), dr_uattr_glists(Ts, Ls, Ts1), Ls \== [], Ts1 = [tok(p, ';', _)|_], !, dr_uattr_key_pop,   % the lists after a body that declares no object
    ( B == enumb -> Sub = enum ; Sub = record ), N1 is N0 + 1, dr_uattr_marks(Ls, m(Sub, N1, 1, 0, no), Ms), append(Ms, Marks1, Marks), dr_uattr_walk(Ts1, [C|St], other, [], E, N1, Marks1).
dr_uattr_walk([tok(p, '}', _)|Ts], [B, C|St], _, _, E, N0, Marks) :- memberchk(B, [rec, enumb]), dr_uattr_glists(Ts, Ls, Ts1), nb_getval('$dr_uattr_keys', [key(KH, KW, KTag)|_]), ( memberchk(tok(_, typedef, _), KH) -> Td = yes ; Td = no ), dr_uattr_odecls(Ts1, Td, _, 1, DLs, Rest), length(DLs, K), ( Ls \== [] -> true ; member(_-[_|_]-_, DLs) ), !,   % ... and one that declares some: the lists before them are the type's, each declarator's own its object's (1.6.196)
    ( B == enumb -> Sub = enum ; Sub = record ), N1 is N0 + 1, dr_uattr_marks(Ls, m(Sub, N1, 1, 0, no), Ms0), N2 is N1 + 1, dr_uattr_key_pop, dr_uattr_key_sub(KH, C, Sub1), ( member(_-[_|_]-_, DLs) -> ( memberchk(tok(_, extern, _), KH) -> Dc = yes ; Dc = no ), dr_uattr_names_note(N2, Dc, Ts1, Rest), ( dr_uattr_key_ty(KW, KTag, KT), append(DTs0, Rest, Ts1), dr_split_top(DTs0, ',', DPs), findall(J-Q, ( nth1(J, DPs, DP), ( dr_uattr_ty_decl(DP, b(KT, none), Q0) -> Q = Q0 ; Q = none ) ), DQs) -> nb_getval('$dr_uattr_tys', TL0), nb_setval('$dr_uattr_tys', [N2-DQs|TL0]) ; true ) ; true ),
    findall(In-m(Sub1, N2, K, I, no), ( member(I-DL-_, DLs), member(In, DL) ), Ms1), append(Ms0, Ms1, Ms), append(Ms, Marks1, Marks), dr_uattr_walk(Rest, [C|St], other, [], E, N2, Marks1).
dr_uattr_walk([tok(p, '}', _)|Ts], [B, C|St], _, _, E, N, Marks) :- !, ( B == file, nb_getval('$dr_uattr_ns', [_|Ns1]), Ns1 \== [] -> nb_setval('$dr_uattr_ns', Ns1) ; true ), ( memberchk(B, [rec, enumb]) -> dr_uattr_key_pop ; true ), dr_uattr_walk(Ts, [C|St], '}', [], E, N, Marks).
dr_uattr_walk([tok(p, '{', _)|Ts], [C|St], _, Hist, E, N, Marks) :- !, dr_uattr_brace(C, Hist, B), ( B == file -> nb_getval('$dr_uattr_ns', Ns0), ( Hist = [tok(str, _, _)|_], Ns0 = [Nk|_] -> true ; ( nb_current('$dr_uattr_nsn', Nn0) -> true ; Nn0 = 0 ), Nk is Nn0 + 1, nb_setval('$dr_uattr_nsn', Nk) ), nb_setval('$dr_uattr_ns', [Nk|Ns0]) ; true ), dr_uattr_walk(Ts, [B, C|St], open, [], E, N, Marks).
dr_uattr_walk([tok(p, P, _)|Ts], St, _, _, E, N, Marks) :- memberchk(P, ['(', '[']), !, dr_uattr_walk(Ts, [par|St], other, [tok(p, P, 0)], E, N, Marks).
dr_uattr_walk([tok(p, P, _)|Ts], [par|St], _, _, E, N, Marks) :- memberchk(P, [')', ']']), !, dr_uattr_walk(Ts, St, other, [tok(p, P, 0)], E, N, Marks).
dr_uattr_walk([tok(p, ';', _)|Ts], [C|St], _, _, E, N, Marks) :- memberchk(C, [file, fn, rec]), !, dr_uattr_walk(Ts, [C|St], ';', [], E, N, Marks).
dr_uattr_walk([tok(p, ',', L)|Ts], St, _, _, E, N, Marks) :- !, dr_uattr_walk(Ts, St, ',', [tok(p, ',', L)], E, N, Marks).
dr_uattr_walk([T|Ts], St, _, Hist, E, N, Marks) :- ( Hist = [H1|_] -> H = [T, H1] ; H = [T] ), dr_uattr_walk(Ts, St, other, H, E, N, Marks).
%% ... the storage words before each open record's or enumeration's key, `typedef struct { ... } T', the innermost first (1.6.196)
dr_uattr_key_pop :- nb_getval('$dr_uattr_keys', KSt), ( KSt = [_|KSt1] -> nb_setval('$dr_uattr_keys', KSt1) ; true ).
dr_uattr_key_ty(W, Tag, T) :- Tag \== '', ( ccl_lang(cpp) -> T = Tag ; atomic_list_concat([W, ' ', Tag], T) ).
dr_uattr_key_sub(H, C, Sub) :- ( memberchk(tok(_, typedef, _), H) -> Sub = typedef ; C == file -> Sub = object ; C == fn -> ( memberchk(tok(_, extern, _), H) -> Sub = xobject ; memberchk(tok(_, static, _), H) -> Sub = slocal ; Sub = local ) ; memberchk(tok(_, static, _), H) -> Sub = object ; Sub = member ).
%% ... A MEMBER FUNCTION, A CONSTRUCTOR, A DESTRUCTOR, AN OPERATOR AND A FRIEND (1.6.196): the lists before its name, its parameters,
%% the qualifiers after them and the lists among those, to the `;', the `= 0', a constructor's `:' or the body; words of a function's.
%% A declarator of a pointer to a function is no such shape
dr_uattr_method(Ts, HLs, PLs, Pms, Rest) :- dr_uattr_method_head(Ts, start, HLs, Ts1), dr_unseq_paren(Ts1, 1, Pms, Ts2), dr_uattr_method_tail(Ts2, PLs0, Rest), exclude(dr_uattr_is_brk, PLs0, PLs).
dr_uattr_method_head(Ts, start, Ls, Rest) :- Ts = [tok(p, '[', _), tok(p, '[', _)|_], !, dr_uattr_lead(Ts, L1, Ts1), Ts1 \== Ts, dr_uattr_method_head(Ts1, start, L2, Rest), append(L1, L2, Ls).
dr_uattr_method_head([tok(id, A, _), tok(p, '(', _), tok(p, '(', _)|Ts], _, [In|Ls], Rest) :- memberchk(A, ['__attribute__', '__attribute']), !, dr_uattr_take(Ts, 0, In, [tok(p, ')', _)|Ts1]), dr_uattr_method_head(Ts1, mid, Ls, Rest).
dr_uattr_method_head([tok(_, operator, _), tok(p, '(', _), tok(p, ')', _), tok(p, '(', _)|Ts], _, [], Ts) :- !.
dr_uattr_method_head([tok(_, operator, _)|Ts], _, [], Rest) :- !, append(Op, [tok(p, '(', _)|Rest], Ts), Op \== [], \+ ( member(tok(p, P, _), Op), memberchk(P, [';', '{', '}']) ), !.
dr_uattr_method_head([T, tok(p, '(', _)|Ts], _, [], Ts) :- T = tok(id, N, _), \+ memberchk(N, [explicit, decltype, alignas, noexcept]), !, \+ ( Ts = [tok(p, S, _)|_], memberchk(S, ['*', '&', '^']) ).
dr_uattr_method_head([tok(kw, explicit, _), tok(p, '(', _)|Ts], _, Ls, Rest) :- !, dr_unseq_paren(Ts, 1, _, Ts1), dr_uattr_method_head(Ts1, mid, Ls, Rest).
dr_uattr_method_head([tok(p, '<', _)|Ts], _, Ls, Rest) :- !, dr_uattr_angle(Ts, 1, Ts1), dr_uattr_method_head(Ts1, mid, Ls, Rest).
dr_uattr_method_head([tok(K, V, _)|Ts], _, Ls, Rest) :- ( memberchk(K, [id, kw]) -> \+ memberchk(V, [using, typedef, struct, class, union, enum, public, private, protected, static_assert, template]) ; K == p, memberchk(V, ['*', '&', '&&', '::', '~']) ), dr_uattr_method_head(Ts, mid, Ls, Rest).
dr_uattr_angle([tok(p, '<', _)|Ts], D, R) :- !, D1 is D + 1, dr_uattr_angle(Ts, D1, R).
dr_uattr_angle([tok(p, '>', _)|Ts], D, R) :- !, ( D =:= 1 -> R = Ts ; D1 is D - 1, dr_uattr_angle(Ts, D1, R) ).
dr_uattr_angle([tok(p, '>>', _)|Ts], D, R) :- D >= 2, !, ( D =:= 2 -> R = Ts ; D1 is D - 2, dr_uattr_angle(Ts, D1, R) ).
dr_uattr_angle([tok(K, V, _)|Ts], D, R) :- \+ ( K == p, memberchk(V, [';', '{', '}']) ), dr_uattr_angle(Ts, D, R).
dr_uattr_method_tail(Ts, Ls, Rest) :- dr_uattr_lists(Ts, L1, Ts1), Ts1 \== Ts, !, dr_uattr_method_tail(Ts1, L2, Rest), append(L1, L2, Ls).
dr_uattr_method_tail([tok(_, noexcept, _), tok(p, '(', _)|Ts], Ls, Rest) :- !, dr_unseq_paren(Ts, 1, _, Ts1), dr_uattr_method_tail(Ts1, Ls, Rest).
dr_uattr_method_tail([tok(_, W, _)|Ts], Ls, Rest) :- memberchk(W, [const, volatile, noexcept, override, final, '&', '&&']), !, dr_uattr_method_tail(Ts, Ls, Rest).
dr_uattr_method_tail(Ts, [], Ts) :- Ts = [tok(p, P, _)|_], memberchk(P, [';', '{', '=', ':', '->']).
%% ... the lists, storage words and qualifiers before a tag's key; and the tokens after its body
dr_uattr_tag_lead(Ts, Ls, Rest) :- ( Ts = [tok(id, A, _), tok(p, '(', _)|_], memberchk(A, ['__attribute__', '__attribute']) ; Ts = [tok(p, '[', _), tok(p, '[', _)|_] ), !, dr_uattr_lists(Ts, L1, Ts1), Ts1 \== Ts, dr_uattr_tag_lead(Ts1, L2, Rest), append(L1, L2, Ls).
dr_uattr_tag_lead([tok(_, W, _)|Ts], Ls, Rest) :- memberchk(W, [typedef, static, extern, const, volatile, '__thread', '_Thread_local', thread_local]), !, dr_uattr_tag_lead(Ts, Ls, Rest).
dr_uattr_tag_lead(Ts, [], Ts) :- Ts = [tok(kw, W, _)|_], memberchk(W, [struct, union, class, enum]).
dr_uattr_tag_body([tok(kw, _, _)|Ts], Rest) :- dr_uattr_lists(Ts, _, Ts10), dr_uattr_no_final(Ts10, Ts1), ( Ts1 = [tok(id, _, _)|Ts2] -> true ; Ts2 = Ts1 ),
    ( Ts2 = [tok(p, '{', _)|Ts3] -> true ; Ts2 = [tok(p, ':', _)|Ts2b], dr_uattr_bases(Ts2b, Ts3) ), dr_skip_braces(Ts3, 1, Ts4), dr_uattr_glists(Ts4, _, Rest).
%% ... C++'s `final' after a class's name (1.6.196)
dr_uattr_no_final([T, tok(_, final, _)|Ts], [T|Ts]) :- T = tok(id, _, _), ccl_lang(cpp), !.
dr_uattr_no_final(Ts, Ts).
%% ... a record's or an enumeration's key, its lists, its tag and its body, and `;'
dr_uattr_tag_alone([tok(kw, W, _)|Ts]) :- memberchk(W, [struct, union, class, enum]), dr_uattr_lists(Ts, _, Ts10), dr_uattr_no_final(Ts10, Ts1), ( Ts1 = [tok(id, _, _)|Ts2] -> true ; Ts2 = Ts1 ),
    (   Ts2 = [tok(p, ';', _)|_] -> true
    ;   ( Ts2 = [tok(p, '{', _)|Ts3] -> true ; Ts2 = [tok(p, ':', _)|Ts2b], dr_uattr_bases(Ts2b, Ts3) ), dr_skip_braces(Ts3, 1, Ts4), dr_uattr_lists(Ts4, _, [tok(p, ';', _)|_]) ).
dr_uattr_label_end([tok(p, ';', _)|_]) :- !.
dr_uattr_label_end([T|Ts]) :- ccl_lang(c), ( T = tok(p, X, _) -> X \== '[' ; T = tok(kw, K, _) -> memberchk(K, [return, if, while, for, do, switch, goto, break, continue, sizeof]) ; T = tok(id, N, _), \+ catch(ccl_typedef_of(N, _), _, fail), \+ Ts = [tok(id, _, _)|_] ).
%% what a `{' opens, by the scope that it stands in and the tokens before it: a function's body after its `)', a block in a
%% body, a statement expression; in C++ a namespace's and a linkage specification's declarations, the file's; a braced list
%% and every other brace, nothing that the walk reads (a record's and an enumeration's body are their key's)
dr_uattr_brace(file, [tok(p, ')', _)|_], fn) :- !.
dr_uattr_brace(file, [tok(_, namespace, _)|_], file) :- !.
dr_uattr_brace(file, [tok(id, _, _), tok(_, namespace, _)|_], file) :- !.
dr_uattr_brace(file, [tok(str, _, _), tok(_, extern, _)|_], file) :- !.
dr_uattr_brace(fn, [], fn) :- !.
dr_uattr_brace(fn, [tok(p, P, _)|_], fn) :- memberchk(P, [')', ':']), !.
dr_uattr_brace(fn, [tok(kw, W, _)|_], fn) :- memberchk(W, [else, do, try]), !.
dr_uattr_brace(par, [tok(p, '(', _)|_], fn) :- !.
dr_uattr_brace(rec, [tok(p, ')', _)|_], fn) :- !.
dr_uattr_brace(_, _, other).
dr_uattr_marks(Ls, M, Ms) :- findall(In-M, member(In, Ls), Ms).
%% C++'s bases after a class's `:', names, access words and commas to the body's `{'
dr_uattr_bases([tok(p, '{', _)|Ts], Ts) :- !.
dr_uattr_bases([tok(K, _, _)|Ts], Rest) :- memberchk(K, [id, kw]), !, dr_uattr_bases(Ts, Rest).
dr_uattr_bases([tok(p, P, _)|Ts], Rest) :- memberchk(P, [',', '::']), dr_uattr_bases(Ts, Rest).
%% dr_uattr_decl(+Scope, +Tokens, +Env, +N0, -N, -Marks, -Rest, -Last): a declaration of a shape that clang was asked in -- its
%% specifiers; then, at the file's scope, a function's declarator, its parameters of type words, `*' and a name, a definition
%% too; or declarators of an object's shape, `*', the name, an array's bounds and a value, to the `;'. A list after a
%% definition's parameters has GCC's word of its place
dr_uattr_decl(C, Ts, e(_, Tys), N0, N1, Marks, Rest, Hist) :- dr_uattr_lead(Ts, BLs0, TsB), dr_uattr_head(TsB, Tys, f(no, none, no), f(yes, Sto, Td), HLs0, Ts1), append(BLs0, HLs0, HLs), N1 is N0 + 1,
    (   Td == no, C == file, dr_uattr_dstars(Ts1, SLs0, [tok(id, Name, _)|TsN]), dr_uattr_lists(TsN, NLs, [tok(p, '(', _)|Ts2]), append(SLs0, NLs, SLs), \+ dr_uattr_type_word(Name), \+ dr_macro_body(Name, _, _),
        dr_unseq_paren(Ts2, 1, Params, Ts3), dr_split_top(Params, ',', Parts), Parts = [P1|_], ( P1 == [] -> true ; dr_uattr_param(P1, Tys, _, _) )
    ->  dr_uattr_glists(Ts3, PLs, Rest0),
        (   Rest0 = [tok(p, ',', _)|_] -> dr_uattr_more_fns(Rest0, Tys, 2, More, Rest), Rest = [tok(p, ';', _)|_], Hist = [],   % a declaration of several functions (1.6.181)
            dr_uattr_fns_marks(N1, Ts, Ts1, Tys, HLs, SLs, Parts, Params, PLs, More, Marks),
            forall(member(fd(Jd, _, DTsd, Psd, _), [fd(1, [], Ts1, Params, Parts)|More]), dr_uattr_dcl(Marks, N1, Jd, DTsd, function, no, Psd, Tys))
        ;   Rest = Rest0, Rest = [tok(p, P, _)|_], memberchk(P, [';', '{']), ( P == '{' -> Hist = [tok(p, ')', 0)] ; Hist = [] ),
        dr_uattr_params(Parts, Tys, N1, 1, PMs),
        ( P == ';' -> dr_uattr_marks(PLs, m(function, N1, 1, 1, no), QMs) ; dr_uattr_marks(PLs, m(function, N1, 1, 1, gcc), QMs) ),
        dr_uattr_marks(HLs, m(function, N1, 1, 0, no), HMs), dr_uattr_marks(SLs, m(function, N1, 1, 0, no), SMs), append(HMs, SMs, M1), append(M1, PMs, M2), append(M2, QMs, Marks),
        ( P == '{' -> Df = def ; Df = no ), dr_uattr_dcl(Marks, N1, 1, Ts1, function, Df, Params, Tys), ( Marks \== [] -> dr_uattr_fn_note(N1, Ts, Ts1, Params, Tys) ; true ) )   % its type, for its attributes' words (1.6.181)
    ;   C == rec, Td == no, Sto == none, dr_uattr_bdecl(Ts1, BLs, Rest) -> Hist = [], dr_uattr_marks(HLs, m(bitfield, N1, 1, 0, no), HMs), dr_uattr_marks(BLs, m(bitfield, N1, 1, 1, no), DMs), append(HMs, DMs, Marks)
    ;   dr_uattr_odecls(Ts1, Td, Fp, 1, DLs, Rest), length(DLs, K), Hist = [],
        ( Td == yes -> Sub0 = typedef ; C == file -> Sub0 = object ; C == fn, Sto == static -> Sub0 = slocal ; C == fn, Sto == extern -> Sub0 = xobject ; C == rec, Sto == static -> Sub0 = object ; Sto == none, ( C == fn -> Sub0 = local ; Sub0 = member ) ),
        ( append(HTs, Ts1, Ts), member(tok(id, X, _), HTs), memberchk(X, Tys) -> HT = td(X) ; HT = plain ),   % a typedef's name among the specifiers, a pointer where the file's typedef is one (1.6.180)
        findall(Fi, ( member(_-_-Fr, DLs), dr_uattr_fi(Fr, HT, Tys, Fi) ), Fis), ( Fis = [FiH|FiT], forall(member(F2, FiT), F2 == FiH) -> true ; FiH = fis(Fis) ),   % declarators of other types: each one's
        ( Fp \== yes, DLs \== [], append(HTs0, Ts1, Ts), dr_uattr_ty_note(N1, HTs0, Ts1, Rest, Tys) -> true ; true ), ( append(HTsT, Ts1, Ts), member(tok(_, Thr, _), HTsT), memberchk(Thr, ['__thread', '_Thread_local', thread_local]) -> nb_getval('$dr_uattr_thrs', Thr0), nb_setval('$dr_uattr_thrs', [N1|Thr0]) ; true ),
        ( ( HLs \== [] ; member(_-[_|_]-_, DLs) ) -> ( dr_uattr_only_decl(C, Sto, Ts, Ts1, Dc) -> true ; Dc = no ), dr_uattr_names_note(N1, Dc, Ts1, Rest) ; true ),   % each declarator's type, for its words (1.6.181)
        ( Fp == yes -> Sub = fptr(Sub0, FiH) ; Sub = Sub0 ),   % a pointer to a function or a typedef's function type (1.6.179, dr_uattr_odecl/6), and its type (1.6.180)
        dr_uattr_marks(HLs, m(Sub, N1, K, 0, no), HMs),
        findall(In-m(SubI, N1, K, I, no), ( member(I-Ls-Fr, DLs), ( Fp == yes, dr_uattr_fi(Fr, HT, Tys, FiI), FiI \== none -> SubI = fptr(Sub0, FiI) ; SubI = Sub0 ), member(In, Ls) ), DMs), append(HMs, DMs, Marks),
        ( C == file, Td == no -> dr_uattr_dcl_objs(Marks, N1, Sto, Ts1, Rest) ; true ) ).
%% ... A DECLARATION WHOSE DECLARATORS ARE FUNCTIONS AND OBJECTS, `int f(int), v;' (1.6.196)
dr_uattr_decl(file, Ts, e(_, Tys), N0, N1, Marks, Rest, []) :- dr_uattr_lead(Ts, BLs0, TsB), dr_uattr_head(TsB, Tys, f(no, none, no), f(yes, _, no), HLs0, Ts1), append(BLs0, HLs0, HLs), N1 is N0 + 1, append(HTs, Ts1, Ts),
    dr_uattr_mdecls(Ts1, Tys, HTs, 1, Ds, Rest), length(Ds, K), K >= 2, findall(S, member(md(_, S, _, _), Ds), Subs), findall(Fi, member(md(_, _, _, Fi), Ds), Fis), memberchk(function, Subs), memberchk(object, Subs),
    dr_uattr_marks(HLs, m(mix(Subs), N1, K, 0, no), M1), findall(In-m(S, N1, K, J, no), ( member(md(J, S, Ls, _), Ds), member(In, Ls) ), M2), append(M1, M2, Marks),
    ( Marks \== [] -> nb_getval('$dr_uattr_fis', L0), nb_setval('$dr_uattr_fis', [N1-fis(Fis)|L0]), dr_uattr_names_note(N1, no, Ts1, Rest), ( dr_uattr_ty_note(N1, HTs, Ts1, Rest, Tys) -> true ; true ) ; true ).
%% ... EACH DECLARATION OF A FILE'S FUNCTION AND OBJECT (1.6.196), dc(Id, Declarator, Key, Place, Kind, Def), for the words of two of one name
%% (dr_uattr_twice/3): Id none of one with no list; Key the name, its namespace's brace and, in C++, a function's parameters' words, by
%% which an overload is another; Def def, tent C's tentative one, or no
dr_uattr_dcl(Marks, N, J, DTs, Kind, Df, Params, Tys) :- ( dr_uattr_lists(DTs, _, DTs1), dr_uattr_dstars(DTs1, _, [tok(id, Name, NL)|_]) -> nb_getval('$dr_uattr_ns', [Ns|_]), ( Kind == function -> dr_split_top(Params, ',', Parts), maplist(dr_uattr_pkey(Tys), Parts, Pk0) ; Pk0 = [] ), ( ccl_lang(cpp) -> Pk = Pk0 ; Pk = [] ),
        ( Marks == [] -> Id = none ; Id = N ), nb_getval('$dr_uattr_dcls', L), nb_setval('$dr_uattr_dcls', [dc(Id, J, k(Name, Ns, Pk), NL, Kind, Df, Pk0)|L]) ; true ).
dr_uattr_pkey(Tys, P0, K) :- dr_uattr_ty_plain(P0, P1), findall(W, member(tok(_, W, _), P1), Ws0), ( append(Ws1, [Nm], Ws0), Ws1 \== [], atom(Nm), \+ dr_uattr_type_word(Nm), \+ memberchk(Nm, Tys), \+ memberchk(Nm, ['*', '&', '&&', const, volatile]) -> K = Ws1 ; K = Ws0 ).
dr_uattr_dcl_objs(Marks, N, Sto, Ts1, Rest) :- append(DTs0, Rest, Ts1), dr_split_top(DTs0, ',', Parts),
    forall(( nth1(J, Parts, P), P = [_|_] ), ( dr_uattr_ty_plain(P, PPl), ( member(tok(p, E, _), PPl), memberchk(E, ['=', '{']) -> Df = def ; Sto == extern -> Df = no ; ccl_lang(cpp) -> Df = def ; Df = tent ), dr_uattr_dcl(Marks, N, J, P, object, Df, [], []) )).
%% ... one that defines no object without a value, `extern int x;' and a class's static data member that is not inline
%% (its initializer defines it not, `static const int c = 2;')
dr_uattr_only_decl(rec, static, Ts, Ts1, all) :- !, append(HTs, Ts1, Ts), \+ ( member(tok(_, W, _), HTs), memberchk(W, [inline, constexpr]) ).
dr_uattr_only_decl(_, extern, _, _, yes).
dr_uattr_mdecls(Ts, Tys, HTs, J, [md(J, Sub, Ls, Fi)|Ds], Rest) :- dr_uattr_lists(Ts, L0, DTs),
    (   dr_uattr_dstars(DTs, L1, [tok(id, Name, _)|T1]), dr_uattr_lists(T1, L2, [tok(p, '(', _)|T2]), \+ dr_uattr_type_word(Name), \+ dr_macro_body(Name, _, _), dr_unseq_paren(T2, 1, Params, T3), dr_split_top(Params, ',', [P1|_]), ( P1 == [] -> true ; dr_uattr_param(P1, Tys, _, _) )
    ->  dr_uattr_glists(T3, L3, T4), Sub = function, append([L0, L1, L2, L3], Ls), ( dr_uattr_fn_fi(HTs, DTs, Params, Tys, Fi) -> true ; Fi = none )
    ;   dr_uattr_odecl(DTs, no, _, none, L1, T1), dr_uattr_lists(T1, L2, T2), dr_uattr_arrays(T2, L3, T3), ( T3 = [tok(p, '=', _)|T3b] -> dr_uattr_value(T3b, 0, T4) ; T4 = T3 ), Sub = object, append([L0, L1, L2, L3], Ls), Fi = none ),
    ( T4 = [tok(p, ',', _)|T5] -> J1 is J + 1, dr_uattr_mdecls(T5, Tys, HTs, J1, Ds, Rest) ; T4 = [tok(p, ';', _)|_], Ds = [], Rest = T4 ).
%% the brackets' lists before a declaration (1.6.196)
dr_uattr_lead([tok(p, '[', _), tok(p, '[', _)|Ts], [brk(In)|Ls], Rest) :- !, dr_uattr_close(Ts, 0, In, [tok(p, ']', _)|Rest0]), dr_uattr_lead(Rest0, Ls, Rest).
dr_uattr_lead([tok(_, A, _), tok(p, '(', _)|Ts], Ls, Rest) :- memberchk(A, [alignas, '_Alignas']), !, dr_unseq_paren(Ts, 1, _, Rest0), dr_uattr_lead(Rest0, Ls, Rest).
dr_uattr_lead(Ts, [], Ts).
%% a declaration's specifiers: the lists among them, type words, a record's key and tag, a typedef's name where no type stood
%% yet, the storage's words and `typedef' -- f(Type, Storage, Typedef)
dr_uattr_head([tok(id, A, _), tok(p, '(', _), tok(p, '(', _)|Ts], Tys, F0, F, [In|Ls], Rest) :- memberchk(A, ['__attribute__', '__attribute']), !, dr_uattr_take(Ts, 0, In, [tok(p, ')', _)|Ts1]), dr_uattr_head(Ts1, Tys, F0, F, Ls, Rest).
dr_uattr_head([tok(p, '[', _), tok(p, '[', _)|Ts], Tys, F0, F, Ls, Rest) :- F0 = f(yes, _, _), dr_uattr_close(Ts, 0, _, [tok(p, ']', _)|Ts1]), !, dr_uattr_head(Ts1, Tys, F0, F, Ls, Rest).   % a type's list, the read's to say (ccl_type_attrs/1)
dr_uattr_head([tok(kw, typedef, _)|Ts], Tys, f(T, S, _), F, Ls, Rest) :- !, dr_uattr_head(Ts, Tys, f(T, S, yes), F, Ls, Rest).
dr_uattr_head([tok(K, W, _)|Ts], Tys, f(T, _, D), F, Ls, Rest) :- memberchk(K, [kw, id]), memberchk(W, [static, extern]), !, dr_uattr_head(Ts, Tys, f(T, W, D), F, Ls, Rest).
dr_uattr_head([tok(K, W, _)|Ts], Tys, F0, F, Ls, Rest) :- memberchk(K, [kw, id]), ( memberchk(W, [const, volatile, '__thread', '_Thread_local', thread_local]) -> true ; dr_uattr_spec_word(W) ), !, dr_uattr_head(Ts, Tys, F0, F, Ls, Rest).
dr_uattr_head([tok(K, W, _)|Ts], Tys, f(_, S, D), F, Ls, Rest) :- memberchk(K, [kw, id]), dr_uattr_type_word(W), !, dr_uattr_head(Ts, Tys, f(yes, S, D), F, Ls, Rest).
dr_uattr_head([tok(kw, W, _), tok(id, _, _)|Ts], Tys, f(no, S, D), F, Ls, Rest) :- memberchk(W, [struct, union, enum]), Ts \= [tok(p, '{', _)|_], !, dr_uattr_head(Ts, Tys, f(yes, S, D), F, Ls, Rest).
dr_uattr_head([tok(id, W, _)|Ts], Tys, f(no, S, D), F, Ls, Rest) :- memberchk(W, Tys), !, dr_uattr_head(Ts, Tys, f(yes, S, D), F, Ls, Rest).
dr_uattr_head([tok(id, W, _)|Ts], Tys, f(no, S, D), F, Ls, Rest) :- dr_uattr_libtd(W, _), !, dr_uattr_head(Ts, Tys, f(yes, S, D), F, Ls, Rest).   % a library header's typedef (1.6.181)
dr_uattr_head([tok(id, W, _)|Ts], Tys, f(no, S, D), F, Ls, Rest) :- ccl_lang(cpp), dr_uattr_last(W, B), ( memberchk(B, Tys) -> true ; dr_uattr_libtd(B, _) ), !, dr_uattr_head(Ts, Tys, f(yes, S, D), F, Ls, Rest).   % C++'s qualified type (1.6.196)
dr_uattr_head(Rest, _, F, F, [], Rest).
%% ... the other words of the specifiers that name no type (1.6.196): `static inline int f(int)', `mutable int m', `constexpr'
dr_uattr_spec_word(W) :- memberchk(W, [inline, '__inline', '__inline__', '_Noreturn', '__extension__', register, constexpr]), !.
dr_uattr_spec_word(W) :- memberchk(W, [constinit, consteval, mutable, virtual, friend]), ccl_lang(cpp).
dr_uattr_type_word(W) :- memberchk(W, [void, char, short, int, long, signed, unsigned, float, double, '_Bool', bool]), !.
dr_uattr_type_word(W) :- memberchk(W, [wchar_t, char8_t, char16_t, char32_t]), ccl_lang(cpp).   % C++'s character types (1.6.181)
%% a declarator's `*', their qualifiers and the lists after one, before the name
dr_uattr_dstars([tok(p, '*', _)|Ts], Ls, Rest) :- !, dr_uattr_dstars_(Ts, Ls, Rest).
dr_uattr_dstars([tok(p, R, _)|Ts], Ls, Rest) :- memberchk(R, ['&', '&&']), ccl_lang(cpp), !, dr_uattr_dstars_(Ts, Ls, Rest).   % C++'s reference, `int &k' (1.6.181)
dr_uattr_dstars(Ts, [], Ts).
dr_uattr_dstars_([tok(p, '*', _)|Ts], Ls, Rest) :- !, dr_uattr_dstars_(Ts, Ls, Rest).
dr_uattr_dstars_([tok(K, W, _)|Ts], Ls, Rest) :- memberchk(K, [kw, id]), memberchk(W, [const, volatile, restrict, '__restrict']), !, dr_uattr_dstars_(Ts, Ls, Rest).
dr_uattr_dstars_([tok(p, '[', _), tok(p, '[', _)|Ts], Ls, Rest) :- dr_uattr_close(Ts, 0, _, [tok(p, ']', _)|Ts1]), !, dr_uattr_dstars_(Ts1, Ls, Rest).
dr_uattr_dstars_([tok(id, A, _), tok(p, '(', _), tok(p, '(', _)|Ts], [In|Ls], Rest) :- memberchk(A, ['__attribute__', '__attribute']), !, dr_uattr_take(Ts, 0, In, [tok(p, ')', _)|Ts1]), dr_uattr_dstars_(Ts1, Ls, Rest).
dr_uattr_dstars_(Ts, [], Ts).
%% the declarators of an object's shape to the `;', I-Lists each: a second one and more, where clang says a word of the
%% specifiers' lists of each
dr_uattr_odecls(Ts, Td, Fp, I, [I-Ls-Fr|More], Rest) :- dr_uattr_odecl(Ts, Td, Fp, Fr, Ls1, Ts1), dr_uattr_lists(Ts1, Ls2, Ts2), dr_uattr_arrays(Ts2, Ls3, Ts3), ( Ts3 = [tok(p, '=', _)|Ts4], Td == no -> dr_uattr_value(Ts4, 0, Ts5) ; Td == no, ccl_lang(cpp), dr_uattr_direct(Ts3, Ts5) -> true ; Ts5 = Ts3 ),
    append(Ls1, Ls2, Ls12), append(Ls12, Ls3, Ls),
    (   Ts5 = [tok(p, ',', _)|Ts6] -> I1 is I + 1, dr_uattr_odecls(Ts6, Td, Fp, I1, More, Rest)
    ;   Ts5 = [tok(p, ';', _)|_], More = [], Rest = Ts5 ).
%% ... C++'s direct initialization, `int x(3)', `int w(int(3))', `int y{3}' (1.6.196, [dcl.init]): in parentheses what no parameter's
%% declaration begins, `int w(int(a))' being a function's
dr_uattr_direct([tok(p, '{', _)|Ts], Rest) :- dr_skip_braces(Ts, 1, Rest).
dr_uattr_direct([tok(p, '(', _), T|Ts], Rest) :- T = tok(K, V, _),
    (   memberchk(K, [int, uint, long, ulong, llong, ullong, float, double, char, str]) -> true
    ;   K == p -> memberchk(V, ['-', '+', '!', '~', '&', '*', '('])
    ;   memberchk(V, [true, false, nullptr, sizeof, new, this, alignof, static_cast, reinterpret_cast, const_cast]) -> true
    ;   dr_uattr_type_word(V), Ts = [tok(p, '(', _), tok(K2, _, _)|_], memberchk(K2, [int, uint, long, ulong, llong, ullong, float, double, char, str]) ),
    dr_unseq_paren([T|Ts], 1, _, Rest).
%% ... ONE DECLARATOR'S `*', NAME AND WHAT CLOSES IT (1.6.179): a pointer to a function, `(*fp)(void)', its array `(*fa[2])(int)', and a
%% typedef's function type, `F(void)', are an object's and a typedef's shapes too, Fp `yes' -- clang's `'const' attribute only applies
%% to functions' of `__attribute__((const)) void (*fp)(void);' was said of no such declarator. Their subject is fptr(Subject), whose
%% words are the subject's where clang says the same of both (dr_attr_in/3)
dr_uattr_odecl(Ts0, _, yes, fr(Ps, Rp, Ar, NL), Ls, Rest) :- dr_uattr_dstars(Ts0, Ls0, [tok(p, '(', _), tok(p, '*', L)|Ts]), dr_uattr_fdecl([tok(p, '*', L)|Ts], Ls1, Rest, fr(Ps, Rp0, Ar, NL)), !,   % a result's `*' before it, `int *(*fs)(void)'
    ( Ts0 = [tok(p, '*', _)|_] -> Rp = yes ; Rp = Rp0 ), append(Ls0, Ls1, Ls).
dr_uattr_odecl(Ts0, _, _, none, Ls, Rest) :- dr_uattr_dstars(Ts0, Ls0, [tok(p, '(', _), tok(p, '*', L)|Ts]), dr_uattr_dstars([tok(p, '*', L)|Ts], Ls1, [tok(id, Name, _), tok(p, ')', _)|Rest]),
    \+ dr_uattr_type_word(Name), !, append(Ls0, Ls1, Ls).   % a pointer to an array, `int (*k)[3]', and `(*k)', an object (1.6.181)
dr_uattr_odecl([tok(p, '(', _), tok(id, Name, _), tok(p, ')', _)|Rest], _, _, none, [], Rest) :- Rest \= [tok(p, '(', _)|_], \+ dr_uattr_type_word(Name), !.   % `int (w)' (1.6.196)
dr_uattr_odecl(Ts, Td, Fp, Fr, Ls, Rest) :- dr_uattr_dstars(Ts, Ls, [tok(id, Name, NL)|Ts1]), \+ dr_uattr_type_word(Name), \+ ( dr_macro_body(Name, Ps0, _), \+ ( is_list(Ps0), Ts1 \= [tok(p, '(', _)|_] ) ),   % a function-like macro's name that no `(' calls is a name (1.6.180)
    ( Td == yes, Ts1 = [tok(p, '(', _)|Ts2] -> Fp = yes, dr_unseq_paren(Ts2, 1, Ps, Rest), ( Ts = [tok(p, '*', _)|_] -> Rp = yes ; Rp = no ), Fr = fr(Ps, Rp, no, NL) ; Rest = Ts1, Fr = none ).
%% ... the inside of `( ... )(...)': its `*', their lists, and the name and its arrays or another such declarator inside,
%% `(*(*fx)(void))(int)', a pointer to a function whose result is a pointer to a function (1.6.179), then the `)' and the
%% parameters
dr_uattr_fdecl([tok(p, '*', L)|Ts], Ls, Rest, Fr) :- dr_uattr_dstars([tok(p, '*', L)|Ts], Ls1, Ts1), dr_uattr_fdecl_(Ts1, Ls2, [tok(p, ')', _), tok(p, '(', _)|Ts2], In),
    dr_unseq_paren(Ts2, 1, Ps, Rest), append(Ls1, Ls2, Ls), ( In = name(Ar, NL) -> Fr = fr(Ps, no, Ar, NL) ; In = inner(fr(Ps0, _, Ar, NL)), Fr = fr(Ps0, yes, Ar, NL) ).   % the inner one's function, whose result is the outer pointer
dr_uattr_fdecl_([tok(id, _, NL)|Ts], Ls, Rest, name(Ar, NL)) :- ( Ts = [tok(p, '[', _)|_] -> Ar = yes ; Ar = no ), dr_uattr_arrays(Ts, Ls, Rest).   % a name of a macro too, `(*fpm)', which no `(' calls
dr_uattr_fdecl_([tok(p, '(', _), tok(p, '*', L)|Ts], Ls, Rest, inner(Fr)) :- dr_uattr_fdecl([tok(p, '*', L)|Ts], Ls, Rest, Fr).
%% ... ITS FUNCTION'S TYPE (1.6.180), fi(Params, Variadic, PointerResult, Array, NamePlace): each parameter's kind -- str, a pointer to a
%% character; ptr, another pointer or an array; int, an integer's type words; other; unknown, a typedef's name or a shape that
%% the tokens do not tell --, noproto for C's `()', whether `...' ends them, whether the result is a pointer -- by the file's
%% typedef where its name is among the specifiers (dr_uattr_tdkind/2) --, and whether the declarator is an array of such pointers
dr_uattr_fi(none, _, _, none) :- !.
dr_uattr_fi(fr(Toks, Rp0, Ar, NL), HT, Tys, fi(Ps, Va, Rp, Ar, NL)) :- ( Rp0 == yes -> Rp = yes ; HT = td(X), dr_uattr_tdkind(X, K), memberchk(K, [ptr, str]) -> Rp = yes ; Rp = no ), dr_uattr_fparams(Toks, Tys, Ps, Va).
dr_uattr_fparams([], _, Ps, no) :- !, ( ccl_lang(cpp) -> Ps = [] ; Ps = noproto ).
dr_uattr_fparams([tok(K, void, _)], _, [], no) :- memberchk(K, [kw, id]), !.
dr_uattr_fparams(Toks, Tys, Ps, Va) :- dr_split_top(Toks, ',', Parts), ( append(Ps0, [[tok(p, '...', _)]], Parts) -> Va = yes ; Va = no, Ps0 = Parts ), maplist(dr_uattr_pkind(Tys), Ps0, Ps).
dr_uattr_pkind(_, P, unknown) :- memberchk(tok(p, '(', _), P), !.
dr_uattr_pkind(Tys, P, K) :- findall(x, ( member(tok(p, S, _), P), memberchk(S, ['*', '[']) ), Xs), length(Xs, NS),
    findall(W, ( member(tok(Kd, W, _), P), memberchk(Kd, [kw, id]), \+ memberchk(W, [const, volatile, restrict, '__restrict', '__restrict__', '__const', register]) ), Ws0),
    ( append(Ws1, [Nm], Ws0), Ws1 \== [], \+ dr_uattr_type_word(Nm), \+ memberchk(Nm, Tys), \+ memberchk(Nm, [struct, union, enum]) -> Ws = Ws1 ; Ws = Ws0 ),
    (   NS =:= 1, Ws \== [], memberchk(char, Ws), forall(member(W, Ws), memberchk(W, [char, signed, unsigned])) -> K = str
    ;   NS > 0 -> K = ptr
    ;   Ws = [W], memberchk(W, Tys), dr_uattr_tdkind(W, K0) -> K = K0   % a typedef's name alone, by the file's typedef (1.6.181)
    ;   member(W, Ws), memberchk(W, Tys) -> K = unknown
    ;   Ws = [W], dr_uattr_libtd(W, R) -> dr_uattr_canon_kind(R, K)   % a library header's typedef's name alone, by its type (1.6.181)
    ;   memberchk(enum, Ws) -> K = int
    ;   member(W, Ws), memberchk(W, [struct, union, float, double, '_Complex', '__float128']) -> K = other
    ;   Ws \== [], forall(member(W, Ws), memberchk(W, [char, short, int, long, signed, unsigned, '_Bool', bool, '__int128'])) -> K = int
    ;   K = unknown ).
%% a bit-field's declarator: the name, its lists, the `:', the width and the lists after it, to the `;'
dr_uattr_bdecl(Ts, Ls, Rest) :- dr_uattr_dstars(Ts, Ls1, [tok(id, Name, _)|Ts1]), \+ dr_uattr_type_word(Name), \+ dr_macro_body(Name, _, _), dr_uattr_lists(Ts1, Ls2, [tok(p, ':', _)|Ts2]),
    dr_uattr_width(Ts2, Ts3), dr_uattr_lists(Ts3, Ls3, Rest), Rest = [tok(p, ';', _)|_], append(Ls1, Ls2, Ls12), append(Ls12, Ls3, Ls).
dr_uattr_width(Ts, Ts1) :- dr_uattr_width_(Ts, 0, Ts1), Ts1 \== Ts.   % any constant expression (1.6.196)
dr_uattr_width_([T|Ts], 0, [T|Ts]) :- ( T = tok(p, P, _), memberchk(P, [';', ',', '=', '{', '}']) ; T = tok(id, A, _), memberchk(A, ['__attribute__', '__attribute']) ), !.
dr_uattr_width_([T|Ts], D, Rest) :- dr_tok_depth(T, D, D1), D1 >= 0, dr_uattr_width_(Ts, D1, Rest).
dr_uattr_arrays([tok(p, '[', _)|Ts], Ls, Rest) :- !, dr_skip_braces(Ts, 1, Ts1), dr_uattr_glists(Ts1, Ls1, Ts2), dr_uattr_arrays(Ts2, Ls2, Rest), append(Ls1, Ls2, Ls).
dr_uattr_arrays(Ts, [], Ts).
dr_uattr_value([tok(p, P, L)|Ts], 0, [tok(p, P, L)|Ts]) :- memberchk(P, [',', ';']), !.
dr_uattr_value([T|Ts], D, Rest) :- dr_tok_depth(T, D, D1), D1 >= 0, dr_uattr_value(Ts, D1, Rest).
%% a function's parameters: each of type words, `*', a name and an array's bounds has its lists told, p(F, J); the first tells
%% a function's declarator from C++'s `int w(int(3))', an object
dr_uattr_params([], _, _, _, []).
dr_uattr_params([P|Ps], Tys, F, J, Ms) :- ( P \== [], dr_uattr_param(P, Tys, Ls, _), Ls \== [] -> dr_uattr_marks(Ls, m(param, p(F, J), 1, 0, no), Ms0), ( dr_uattr_param_ty(P, Tys, p(F, J)) -> true ; true ), ( dr_uattr_lead(P, _, P1), dr_uattr_head(P1, Tys, f(no, none, no), _, _, PTs) -> dr_uattr_names_note(p(F, J), no, PTs, []) ; true ) ; Ms0 = [] ), J1 is J + 1, dr_uattr_params(Ps, Tys, F, J1, Ms1), append(Ms0, Ms1, Ms).
%% ... a parameter's type as clang spells it, its own, `int[3]' (1.6.181)
dr_uattr_param_ty(P0, Tys, Id) :- dr_uattr_lead(P0, _, P), dr_uattr_head(P, Tys, f(no, none, no), f(yes, _, _), _, Ts1), append(HTs, Ts1, P), dr_uattr_ty_head(HTs, Tys, B), dr_uattr_ty_decl(Ts1, B, Q), !,
    nb_getval('$dr_uattr_tys', L0), nb_setval('$dr_uattr_tys', [Id-[1-Q]|L0]).
dr_uattr_param(P0, Tys, Ls, Named) :- dr_uattr_lead(P0, BLs0, P), dr_uattr_head(P, Tys, f(no, none, no), f(yes, none, no), HLs0, Ts1), append(BLs0, HLs0, HLs), dr_uattr_dstars(Ts1, SLs, Ts2),
    ( Ts2 = [tok(id, Name, _)|Ts3] -> \+ dr_uattr_type_word(Name), \+ dr_macro_body(Name, _, _), Named = named ; Ts3 = Ts2, Named = unnamed ),
    dr_uattr_lists(Ts3, Ls2, Ts4), dr_uattr_arrays(Ts4, Ls3, []), append(HLs, SLs, L1), append(L1, Ls2, L2), append(L2, Ls3, Ls).
%% ... A FUNCTION'S TYPE (1.6.181), fi/5 as a pointer's (dr_uattr_fi/4), by the declaration's number: its parameters, `...', and a
%% result that a `*' or the file's typedef makes a pointer
dr_uattr_fn_note(N1, Ts, Ts1, Params, Tys) :- append(HTs, Ts1, Ts), dr_uattr_fn_fi(HTs, Ts1, Params, Tys, Fi), nb_getval('$dr_uattr_fis', L0), nb_setval('$dr_uattr_fis', [N1-Fi|L0]), !.
dr_uattr_fn_note(_, _, _, _, _).
dr_uattr_fn_fi(HTs, DTs, Params, Tys, fi(Ps, Va, Rp, no, NL)) :- dr_uattr_result(HTs, DTs, Rp),
    dr_uattr_dstars(DTs, _, [tok(id, _, NL)|_]), dr_uattr_fparams(Params, Tys, Ps, Va), !.
%% ... its result, by its `*' or the typedef that its specifiers name: str a pointer to a character (1.6.196), yes another pointer, ref C++'s
%% reference, no any other
dr_uattr_result(HTs, [tok(p, '*', _)|Ts], Rp) :- !, ( Ts \= [tok(p, '*', _)|_], findall(W, ( member(tok(Kd, W, _), HTs), memberchk(Kd, [kw, id]), memberchk(W, [char, void, int, long, short, float, double, struct, union, enum]) ), Ws), Ws == [char] -> Rp = str ; Rp = yes ).
dr_uattr_result(_, [tok(p, R, _)|_], ref) :- memberchk(R, ['&', '&&']), !.
dr_uattr_result(HTs, _, Rp) :- ( member(tok(id, X, _), HTs), ( dr_uattr_tdkind(X, K) -> true ; dr_uattr_libtd(X, R), dr_uattr_canon_kind(R, K) ), memberchk(K, [ptr, str, unknown]) -> ( K == str -> Rp = str ; Rp = yes ) ; Rp = no ).
%% ... A DECLARATION OF SEVERAL FUNCTIONS (1.6.181; clang's ProcessDeclAttributes over each declarator): `__attribute__((nonnull))
%% void fe(int), ff(char *);' -- each declarator after a `,' is its lists, its `*', its name, its parameters and the lists after
%% them, fd(J, Lists, Tokens, Params, Parts); the specifiers' lists are each declarator's, m(function, N, K, 0), and a
%% declarator's own its own, m(function, N, K, J), and each one's type is kept, fis(Types), for the words of the specifiers'
%% lists by each declarator's type, d(J, Word). They said nothing, and a list before a declarator after a `,' stopped the read
dr_uattr_more_fns([tok(p, ',', _)|T0], Tys, J, [fd(J, Ls, DTs, Params, Parts)|More], Rest) :- dr_uattr_lists(T0, BLs, DTs),
    dr_uattr_dstars(DTs, SLs, [tok(id, Name, _), tok(p, '(', _)|T2]), \+ dr_uattr_type_word(Name), \+ dr_macro_body(Name, _, _),
    dr_unseq_paren(T2, 1, Params, T3), dr_split_top(Params, ',', Parts), Parts = [P1|_], ( P1 == [] -> true ; dr_uattr_param(P1, Tys, _, _) ),
    dr_uattr_lists(T3, PLs, T4), append(BLs, SLs, L1), append(L1, PLs, Ls), J1 is J + 1, !,
    ( T4 = [tok(p, ',', _)|_] -> dr_uattr_more_fns(T4, Tys, J1, More, Rest) ; More = [], Rest = T4 ).
dr_uattr_fns_marks(N1, Ts, Ts1, Tys, HLs, SLs, Parts, Params, PLs, More, Marks) :- length(More, K0), K is K0 + 1, append(HTs, Ts1, Ts),
    dr_uattr_marks(HLs, m(function, N1, K, 0, no), HMs), dr_uattr_marks(SLs, m(function, N1, K, 1, no), SMs), dr_uattr_params(Parts, Tys, N1, 1, PMs),
    dr_uattr_marks(PLs, m(function, N1, K, 1, no), QMs), append([HMs, SMs, PMs, QMs], M1),
    findall(DM, ( member(fd(J, Ls, _, _, PartsJ), More), dr_uattr_marks(Ls, m(function, N1, K, J, no), DM1), J0 is (J - 1) * 1000 + 1, dr_uattr_params(PartsJ, Tys, N1, J0, DM2), append(DM1, DM2, DM) ), DMs),
    append([M1|DMs], Marks),
    (   Marks \== [] -> findall(Fi, ( member(D, [fd(1, [], Ts1, Params, Parts)|More]), D = fd(_, _, DTs, Ps, _), ( dr_uattr_fn_fi(HTs, DTs, Ps, Tys, Fi0) -> Fi = Fi0 ; Fi = none ) ), Fis),
        nb_getval('$dr_uattr_fis', L0), nb_setval('$dr_uattr_fis', [N1-fis(Fis)|L0])
    ;   true ).
%% ... A LIBRARY HEADER'S TYPEDEF (1.6.181): a name that the reader's table holds as a typedef and the file defines not, `size_t',
%% `FILE', `uint8_t' -- a type's name among the specifiers, its kind as a parameter's by its type, and its canonical type the
%% aka of its words, `'FILE *' (aka 'struct _IO_FILE *')'; such a declaration was read by no rule of its attributes
dr_uattr_libtd(W, R) :- atom(W), \+ dr_uattr_type_word(W), catch(ccl_typedef_of(W, T), _, fail), catch(ccl_resolve_type(T, R), _, fail), \+ dr_uattr_fn_in(R), !.   % no function's type, `typedef void fn_t(void); fn_t g2;' a function, nor a pointer to one, whose words are a function's or a pointer's
dr_uattr_fn_in(fn(_, _, _)) :- !.
dr_uattr_fn_in(ptr(_, T)) :- !, dr_uattr_fn_in(T).
dr_uattr_fn_in(arr(_, T)) :- dr_uattr_fn_in(T).
%% ... the canonical type's text: a typedef of the variable argument list's type is `__builtin_va_list', and a record of no tag is
%% the typedef's name that names it, `'mbstate_t' (aka '__mbstate_t')', `'div_t'' with no aka
dr_uattr_lib_text(W, Text) :- catch(ccl_typedef_of(W, T0), _, fail), dr_uattr_lib_text_(T0, W, Text).
dr_uattr_lib_text_(base(Q, [typedef(N)]), _, Text) :- atom(N), !, ( N == '__builtin_va_list' -> In = N ; dr_uattr_lib_text(N, In) ), dr_uattr_canon_quals(Q, QT), atom_concat(QT, In, Text).
dr_uattr_lib_text_(base(Q, [Tg]), W, Text) :- compound(Tg), Tg =.. [K, anon|_], memberchk(K, [struct, union, enum]), !, dr_uattr_canon_quals(Q, QT), atom_concat(QT, W, Text).
dr_uattr_lib_text_(T0, _, Text) :- catch(ccl_resolve_type(T0, R), _, fail), dr_uattr_canon_text(R, Text).
dr_uattr_canon_kind(base(_, Ws), int) :- is_list(Ws), Ws \== [], forall(member(W, Ws), memberchk(W, [char, short, int, long, signed, unsigned, '_Bool', bool, '__int128'])), !.
dr_uattr_canon_kind(base(_, [enum(_, _)]), int) :- !.
dr_uattr_canon_kind(ptr(_, base(_, Cs)), str) :- is_list(Cs), memberchk(char, Cs), forall(member(C, Cs), memberchk(C, [char, signed, unsigned])), !.
dr_uattr_canon_kind(ptr(_, _), ptr) :- !.
dr_uattr_canon_kind(base(_, [K|_]), other) :- ( atom(K), memberchk(K, [float, double, '_Complex', '__float128']) ; compound(K), functor(K, F, _), memberchk(F, [struct, union]) ), !.
dr_uattr_canon_kind(_, unknown).
dr_uattr_canon_text(base(Q, [Tg]), Text) :- compound(Tg), Tg =.. [K, Tag|_], memberchk(K, [struct, union, enum]), atom(Tag), \+ sub_atom(Tag, 0, _, _, '$'), !,
    dr_uattr_canon_quals(Q, QT), atomic_list_concat([QT, K, ' ', Tag], Text).
dr_uattr_canon_text(base(Q, Ws), Text) :- is_list(Ws), forall(member(W, Ws), atom(W)), dr_uattr_ty_words(Ws, B), !, dr_uattr_canon_quals(Q, QT), atom_concat(QT, B, Text).
dr_uattr_canon_text(ptr(Q, T), Text) :- dr_uattr_canon_text(T, In), !, dr_uattr_canon_quals(Q, QT0), ( QT0 == '' -> S = '*' ; sub_atom(QT0, 0, _, 1, QT1), atom_concat('*', QT1, S) ),
    ( sub_atom(In, _, 1, 0, '*') -> atom_concat(In, S, Text) ; atomic_list_concat([In, ' ', S], Text) ).
dr_uattr_canon_quals(Q, QT) :- ( is_list(Q) -> true ; Q = [] ), ( memberchk(const, Q) -> Q1 = ['const '] ; Q1 = [] ), ( memberchk(volatile, Q) -> Q2 = ['volatile '] ; Q2 = [] ), append(Q1, Q2, Qs), atomic_list_concat(Qs, QT).
%% ... C++'S CLASSES (1.6.181): a class's, a union's and an enumeration's name that the file defines, `struct S5 { ... };', a type's
%% name as a typedef's is, `S5 k5;'
dr_uattr_classes(Ts, Cs) :- ( ccl_lang(cpp) -> findall(N, ( append(_, [tok(kw, K, _), tok(id, N, _), tok(_, P, _)|_], Ts), ( memberchk(K, [struct, class, union, enum]), memberchk(P, ['{', ':', final]) ; memberchk(K, [class, typename]), memberchk(P, [',', '>', '=']) ) ), Cs0), sort(Cs0, Cs) ; Cs = [] ).
%% the file's typedef names of an object type, of the shape that the walk reads, and each one's kind as a parameter's
%% (dr_uattr_pkind/3), '$dr_uattr_tdkinds': str, ptr -- an array's too, which a parameter's type adjusts --, int, other or unknown
%% (1.6.180, 1.6.181)
dr_uattr_tynames([], Tys, Tys) :- !.
dr_uattr_tynames([tok(kw, typedef, _)|Ts], Tys0, Tys) :- dr_uattr_head(Ts, Tys0, f(no, none, no), f(yes, _, _), _, Ts1), dr_uattr_dstars(Ts1, _, [tok(id, N, _)|Ts2]), dr_uattr_lists(Ts2, _, [tok(p, P, _)|_]), memberchk(P, [';', '[']), !,
    ( P == '[' -> K = ptr ; append(KTs, [tok(id, N, _)|_], Ts) -> dr_uattr_pkind(Tys0, KTs, K) ; K = unknown ), nb_getval('$dr_uattr_tdkinds', Tks), nb_setval('$dr_uattr_tdkinds', [N-K|Tks]),
    ( append(HTs, Ts1, Ts), dr_uattr_ty_head(HTs, Tys0, b(BT, BA)), append(DTs, [tok(p, ';', _)|_], Ts1), \+ memberchk(tok(p, ';', _), DTs),
      ( BA == none -> Base = BT ; Base = BA ),
      dr_uattr_ty_decl(DTs, b(Base, none), Q), atom_concat('\'', Q1, Q), atom_concat(TT, '\'', Q1) -> nb_getval('$dr_uattr_tdtexts', TT0), nb_setval('$dr_uattr_tdtexts', [N-TT|TT0]) ; true ),   % ... and its type's text with no typedef, for an aka (1.6.181)
    dr_uattr_tynames(Ts2, [N|Tys0], Tys).
dr_uattr_tynames([_|Ts], Tys0, Tys) :- dr_uattr_tynames(Ts, Tys0, Tys).
dr_uattr_tdkind(N, K) :- nb_current('$dr_uattr_tdkinds', Tks), ( memberchk(N-K, Tks) -> true ; ccl_lang(cpp), dr_uattr_last(N, B), memberchk(B-K, Tks) ), !.
%% the lists after the name or after the parameters
dr_uattr_lists([tok(id, A, _), tok(p, '(', _), tok(p, '(', _)|Ts], [In|Ls], Rest) :- memberchk(A, ['__attribute__', '__attribute']), !, dr_uattr_take(Ts, 0, In, [tok(p, ')', _)|Ts1]), dr_uattr_lists(Ts1, Ls, Rest).
dr_uattr_lists([tok(p, '[', _), tok(p, '[', _)|Ts], [brk(In)|Ls], Rest) :- dr_uattr_close(Ts, 0, In, [tok(p, ']', _)|Rest0]), !, dr_uattr_lists(Rest0, Ls, Rest).   % ... the brackets' (1.6.196)
dr_uattr_lists([tok(_, A, _), tok(p, '(', _)|Ts], Ls, Rest) :- memberchk(A, [alignas, '_Alignas']), !, dr_unseq_paren(Ts, 1, _, Rest0), dr_uattr_lists(Rest0, Ls, Rest).
dr_uattr_lists(Rest, [], Rest).
%% ... where a list of the brackets is a type's, not the declaration's: after a parameter list, a bound or a body
dr_uattr_glists(Ts, Ls, Rest) :- dr_uattr_lists(Ts, Ls0, Rest), exclude(dr_uattr_is_brk, Ls0, Ls).
dr_uattr_is_brk(brk(_)).
%% no group that the preprocessor skipped lies among the declaration's lines: the tokens of both branches of a condition are here
dr_uattr_decl_lines([tok(_, _, LT0)|_], Rest, Sk) :- dr_line_file(LT0, L0), ( Rest = [tok(_, _, LT1)|_] -> dr_line_file(LT1, L1) ; L1 = L0 ), \+ ( member(s(A, B), Sk), A =< L1, B > L0 ).
%% CLANG'S NEAREST NAME (clang's SimpleTypoCorrection, llvm's StringRef::edit_distance, dr_edit_distance/3): of the candidates in their order, the
%% first of the least distance, a substitution one edit, where the distance is at most a third of the name's length rounded up
%% -- a candidate whose length differs by more than a third of the name's is not asked
dr_typo_correct(Typo, Cands, Best) :- atom_codes(Typo, Tc), length(Tc, TL), TL > 0, Max is (TL + 2) // 3, B0 is Max + 1, dr_typo_walk(Cands, Tc, TL, Max, B0, none, BD, Best), BD =< Max, Best \== none.
dr_typo_walk([], _, _, _, BD, B, BD, B).
dr_typo_walk([C|Cs], Tc, TL, Max, BD0, B0, BD, B) :- atom_length(C, CL), Mn is abs(CL - TL),
    (   ( Mn > 0, TL // Mn < 3 ; Mn > Max ) -> BD1 = BD0, B1 = B0
    ;   atom_codes(C, Cc), dr_edit_distance(Tc, Cc, E), ( E < BD0 -> BD1 = E, B1 = C ; BD1 = BD0, B1 = B0 ) ),
    dr_typo_walk(Cs, Tc, TL, Max, BD1, B1, BD, B).
dr_tok_file(F, Ts) :- ( nb_current('$dr_tok_file', F0-Ts0), F0 == F -> Ts = Ts0 ; ( nb_current('$dr_sp', yes) -> nb_setval('$dr_sp', no), dr_file_tokens(F, Ts1), nb_setval('$dr_sp', yes) ; dr_file_tokens(F, Ts1) ), dr_live_toks(F, Ts1, Ts), nb_setval('$dr_tok_file', F-Ts) ).
%% ... less those of the groups that the preprocessor skipped (1.6.196): `#if 0' with a call in it was one more call of the statement
dr_live_toks(F, Ts0, Ts) :- nb_current('$pp_skipped_of', SF), SF == F, nb_current('$pp_skipped', Sk), Sk \== [], !, exclude(dr_skipped_tok(Sk), Ts0, Ts).
dr_live_toks(_, Ts, Ts).
dr_skipped_tok(Sk, tok(_, _, L)) :- integer(L), member(s(A, B), Sk), L >= A, L < B, !.
dr_assign_kw(Ts, K, L, R) :- dr_kw_cond(Ts, K, L, Cond), ( dr_wrapped(Cond, In) -> dr_top_assign(In, _), R = paren ; dr_top_assign(Cond, LA), R = at(LA) ).
dr_paren_eq_kw(Ts, K, L, R) :- dr_kw_cond(Ts, K, L, Cond), dr_vp_bare(Cond, In), dr_vp_top(In, Op, LO), Op == '==', ( In \== Cond, Cond = [tok(_, _, LP)|_], integer(LP) -> R = at(LO) ; R = none ).   % the K-th condition whose top is an `==', and whether parentheses of its own hold it (1.6.196)
dr_empty_kw(Ts, F, K0, L, R) :- ( K0 == range_for -> K = for ; K = K0 ), append(Pre, [tok(kw, K, L), tok(p, '(', _)|Rest], Ts), dr_group(Rest, 0, [], In, LC, After),
    dr_for_parts(K0, In), After = [tok(p, ';', LS)|After2], \+ After2 = [tok(kw, else, _)|_],
    ( LS =\= LC -> R = apart ; memberchk(K, [for, while]), \+ ( last(Pre, tok(p, P, _)), memberchk(P, [';', '{', '}']), dr_loop_typo(F, Pre, K, L, LS, After2) ) -> R = apart ; R = at(LS) ).
%% ... a for's group of two `;' at its top, a range-based for's of none (C++20's initializer aside: of one)
dr_for_parts(for, In) :- !, dr_split_top(In, ';', [_, _, _|_]).
dr_for_parts(range_for, In) :- !, dr_split_top(In, ';', Ps), length(Ps, N), N =< 2.
dr_for_parts(_, _).
%% ... A LOOP'S EMPTY BODY (1.6.108, clang's DiagnoseEmptyLoopBody): the next statement of the block is a block, or starts right of
%% the loop's keyword -- on the keyword's line, or first on a later line at a column past the keyword's; a `}' none. The columns
%% are bytes of the line, a tab one, as clang's presumed column counts them
dr_loop_typo(_, _, _, _, _, [tok(p, '{', _)|_]) :- !.
dr_loop_typo(F, Pre, K, L, LS, [tok(_, X, LT)|_]) :- X \== '}', integer(LT),
    ( LT =:= L -> true ; LT > LS, dr_indent_col(F, LT, BC), dr_kw_col(F, Pre, K, L, SC), BC > SC ).
dr_kw_col(F, Pre, K, L, Col) :- findall(x, member(tok(kw, K, L), Pre), Xs), length(Xs, N0), N is N0 + 1, dr_src_line(F, L, Cs), atom_codes(K, KCs),
    findall(B, ( append(Bf, Rest, Cs), append(KCs, Af, Rest), \+ ( last(Bf, C0), dr_word_char(C0) ), \+ ( Af = [C1|_], dr_word_char(C1) ), length(Bf, B) ), Bs),
    nth1(N, Bs, B0), Col is B0 + 1.
dr_indent_col(F, L, Col) :- dr_src_line(F, L, Cs), append(Ws, Rest, Cs), \+ ( Rest = [C|_], ( C =:= 0'  ; C =:= 0'\t ) ), !, length(Ws, W), Col is W + 1.
dr_src_line(F, L, Cs) :- read_file_to_codes(F, All), split_string(All, "\n", "", Ss), nth1(L, Ss, S), string_codes(S, Cs).
dr_word_char(C) :- ( code_type(C, alnum) ; C =:= 0'_ ), !.
%% ... AN OPERATOR'S OPERAND THAT NO PARENTHESES WRAP (1.6.108, ir_prec_warn/3): in the statement that begins at the line, the binary
%% operator, then its operand on each side, the tokens at its depth up to an operator that binds less (on the right: no more), a
%% separator or the group that holds it; the operand on the side is the comparison or the additive operator when that is its top
%% operator, the one at that depth that binds least, the last of them (dr_side_top/3); and a bitwise operator whose other operand's
%% top is a bitwise operator is no warning, `none', as clang's DiagnoseBitwisePrecedence has it: `a & b & r == 1' is none, and
%% `(a & b) & r == 1' is one
dr_prec_match(Ts, L, Op, C, S, R) :- dr_prec_sides(Ts, L, Op, C, S, Other, D, LO, LC),
    (   memberchk(Op, ['&', '|', '^']), dr_side_top(Other, D, tok(p, X, _)), memberchk(X, ['&', '|', '^']) -> R = none
    ;   memberchk(Op, ['<<', '>>']) -> R = at(LC)   % a shift's words at its additive operator, a bitwise one's at itself
    ;   R = at(LO) ).
dr_prec_sides(Ts, L, Op, C, S, Other, D, LO, LC) :- once(( append(_, Run0, Ts), Run0 = [tok(_, _, L1)|_], L1 == L )), dr_line_stmt(Run0, L, Run),
    dr_tok_depths(Run, 0, none, Ds), append(Lf, [d(tok(p, Op, LO), D, yes)|Rt], Ds), dr_op_prec(Op, P), reverse(Lf, RLf),
    dr_side(RLf, D, P, left, SL0), reverse(SL0, SL), dr_side(Rt, D, P, right, SR), ( S == left -> Own = SL, Other = SR ; Own = SR, Other = SL ),
    dr_side_top(Own, D, tok(p, C, LC)).
%% ... a member's name, an `=' and the name again, `this->' before it or not, which no operator goes on from (1.6.196, ir_self_field/2)
dr_self_match(Ts, L, M, LE) :- once(( append(_, Run0, Ts), Run0 = [tok(_, _, L1)|_], L1 == L )), dr_line_stmt(Run0, L, Run), append(_, [tok(id, M, _), tok(p, '=', LE)|R0], Run),
    ( R0 = [tok(kw, this, _), tok(p, '->', _)|R1] -> true ; R1 = R0 ), R1 = [tok(id, M, _)|R2], \+ ( R2 = [tok(p, X, _)|_], \+ memberchk(X, [')', ',']) ).
%% ... A CONDITIONAL'S CONDITION, the tokens at the `?''s depth before it, whose top operator no parentheses wrap (1.6.196, ir_cond_prec/2).
%% The conditionals of a statement in the order in which each ends, the last begun first where two end together, as clang says them:
%% k(Where it ends, how far from there it begins, the line of its `?')
dr_cond_match(Ts, L, Op, k(E, B, LQ)) :- once(( append(_, Run0, Ts), Run0 = [tok(_, _, L1)|_], L1 == L )), dr_line_stmt(Run0, L, Run),
    dr_tok_depths(Run, 0, none, Ds), append(Lf, [d(tok(p, '?', LQ), D, _)|Rt], Ds), reverse(Lf, RLf), dr_side(RLf, D, 0, left, SL0), reverse(SL0, SL), dr_side_top(SL, D, tok(p, Op, _)),
    length(Lf, N0), dr_cond_end(Rt, D, 1, 0, B0), E is N0 + B0, B is B0.
dr_cond_end([], _, _, N, N).
dr_cond_end([d(T, TD, _)|Ds], D, Q, N, E) :-
    (   ( TD < D ; TD =:= D, Q =:= 0, T = tok(p, X, _), memberchk(X, [',', ';', ':']) ) -> E = N
    ;   ( TD =:= D, T = tok(p, '?', _) -> Q1 is Q + 1 ; TD =:= D, T = tok(p, ':', _) -> Q1 is Q - 1 ; Q1 = Q ), N1 is N + 1, dr_cond_end(Ds, D, Q1, N1, E) ).
%% ... EACH STATEMENT THAT BEGINS ON THE LINE, in its order (1.6.122): `c = (a & b) == 1; c = a & b == 1;' said no word, the second
%% statement's operator never asked, the first's in its parentheses
dr_line_stmt(Run0, L, Run) :- dr_stmt_run(Run0, 0, R1), ( Run = R1 ; append(R1, [_|Rest], Run0), Rest = [tok(_, _, L2)|_], L2 == L, dr_line_stmt(Rest, L, Run) ).
dr_stmt_run([], _, []).
dr_stmt_run([T|Ts], D, Rs) :- ( D =:= 0, T = tok(p, X, _), memberchk(X, [';', '{', '}']) -> Rs = [] ; Rs = [T|Rs1], dr_tok_depth(T, D, D1), dr_stmt_run(Ts, D1, Rs1) ).
%% ... each token at its depth, a group's parentheses at the depth that holds the group, and whether an operand ends before it
dr_tok_depths([], _, _, []).
dr_tok_depths([T|Ts], D, Prev, [d(T, D1, B)|Ds]) :-
    ( T = tok(p, X, _), memberchk(X, [')', ']', '}']) -> D1 is D - 1, D2 = D1 ; T = tok(p, X, _), memberchk(X, ['(', '[', '{']) -> D1 = D, D2 is D + 1 ; D1 = D, D2 = D ),
    ( Prev \== none, dr_operand_end(Prev) -> B = yes ; B = no ), dr_tok_depths(Ts, D2, T, Ds).
dr_operand_end(tok(K, _, _)) :- memberchk(K, [id, str, int, lit, chr, num]), !.
dr_operand_end(tok(p, X, _)) :- memberchk(X, [')', ']']), !.
dr_operand_end(tok(kw, X, _)) :- memberchk(X, [this, true, false, nullptr]).
dr_side([], _, _, _, []).
dr_side([X|Ds], D, P, Dir, Side) :- X = d(T, TD, B), ( ( TD < D ; TD =:= D, dr_side_stop(T, B, P, Dir) ) -> Side = [] ; Side = [X|S1], dr_side(Ds, D, P, Dir, S1) ).
dr_side_stop(tok(_, X, _), _, _, _) :- memberchk(X, [return, else, do, case, throw, co_return, co_yield]), !.   % the statement's own word: `return !n == 1' has the `!' first in its operand (1.6.196)
dr_side_stop(tok(p, X, _), _, _, _) :- memberchk(X, [',', ';', '?', ':', '=', '+=', '-=', '*=', '/=', '%=', '<<=', '>>=', '&=', '|=', '^=']), !.
dr_side_stop(tok(p, X, _), yes, P, Dir) :- dr_op_prec(X, Q), ( Dir == left -> Q < P ; Q =< P ).
%% ... an operand's top operator: of the binary operators at its depth, in the source's order, the one that binds least, the last of
%% them where several bind alike, as C's left to right grouping has it
dr_side_top(Side, D, T) :- findall(Q-NI-T0, ( nth1(I, Side, d(T0, D, yes)), T0 = tok(p, X, _), dr_op_prec(X, Q), NI is -I ), Ps), msort(Ps, [_-_-T|_]).
dr_op_prec('*', 13). dr_op_prec('/', 13). dr_op_prec('%', 13). dr_op_prec('+', 12). dr_op_prec('-', 12). dr_op_prec('<<', 11). dr_op_prec('>>', 11).
dr_op_prec('<', 10). dr_op_prec('>', 10). dr_op_prec('<=', 10). dr_op_prec('>=', 10). dr_op_prec('==', 9). dr_op_prec('!=', 9). dr_op_prec('&', 8).
dr_op_prec('^', 7). dr_op_prec('|', 6). dr_op_prec('&&', 5). dr_op_prec('||', 4).
%% ... a statement's condition: an if's, a while's and a switch's group, its part after C++17's initializer, a for's second part, a
%% do's while after its body
dr_kw_cond(Ts, do, L, Cond) :- !, append(_, [tok(kw, do, L)|Rest], Ts), dr_skip_stmt(Rest, Rest1), Rest1 = [tok(kw, while, _), tok(p, '(', _)|R2], dr_group(R2, 0, [], Cond, _, _).
dr_kw_cond(Ts, for, L, Cond) :- !, append(_, [tok(kw, for, L), tok(p, '(', _)|Rest], Ts), dr_group(Rest, 0, [], In, _, _), dr_split_top(In, ';', [_, Cond|_]).
dr_kw_cond(Ts, K, L, Cond) :- append(_, [tok(kw, K, L), tok(p, '(', _)|Rest], Ts), dr_group(Rest, 0, [], In, _, _), dr_split_top(In, ';', Parts), last(Parts, Cond).   % C++17's `if (int y = g(); x = y)': the part after the initializer
%% ... the tokens up to the `)' that closes the group, that `)''s line and what follows it
dr_group([tok(p, ')', LC0)|Rest], 0, Acc, In, LC, After) :- !, reverse(Acc, In), LC = LC0, After = Rest.   % the group's own `)', whatever the caller asks of the rest (1.6.119)
dr_group([T|Ts], D, Acc, In, LC, After) :- dr_tok_depth(T, D, D1), dr_group(Ts, D1, [T|Acc], In, LC, After).
dr_tok_depth(tok(p, P, _), D, D1) :- memberchk(P, ['(', '[', '{']), !, D1 is D + 1.
dr_tok_depth(tok(p, P, _), D, D1) :- memberchk(P, [')', ']', '}']), !, D1 is D - 1.
dr_tok_depth(_, D, D).
dr_wrapped([tok(p, '(', _)|Ts], In) :- dr_group(Ts, 0, [], In, _, []).
%% ... an `=' at the group's top that no declaration's initializer is: two names side by side before it, `int y = f()', make one
dr_top_assign(Ts, LA) :- dr_top_assign_(Ts, 0, [], LA).
dr_top_assign_([tok(p, '=', LA)|_], 0, Before, LA) :- !, \+ dr_decl_head(Before).
dr_top_assign_([T|Ts], D, Before, LA) :- dr_tok_depth(T, D, D1), dr_top_assign_(Ts, D1, [T|Before], LA).
dr_decl_head(Rev) :- append(_, [A, B|_], Rev), dr_name_tok(A), dr_name_tok(B), !.
dr_name_tok(tok(K, _, _)) :- memberchk(K, [id, kw]).
dr_split_top(Ts, Sep, Parts) :- dr_split_top_(Ts, Sep, 0, [], Parts).
dr_split_top_([], _, _, Acc, [P]) :- !, reverse(Acc, P).
dr_split_top_([tok(p, Sep, _)|Ts], Sep, 0, Acc, [P|Ps]) :- !, reverse(Acc, P), dr_split_top_(Ts, Sep, 0, [], Ps).
dr_split_top_([T|Ts], Sep, D, Acc, Ps) :- dr_tok_depth(T, D, D1), dr_split_top_(Ts, Sep, D1, [T|Acc], Ps).
%% ... a do's body: a block to its `}', else one statement to its `;'
dr_skip_stmt([tok(p, '{', _)|Ts], Rest) :- !, dr_close_brace(Ts, 0, Rest).
dr_skip_stmt(Ts, Rest) :- dr_to_semi(Ts, 0, Rest).
dr_close_brace([tok(p, '}', _)|Rest], 0, Rest) :- !.
dr_close_brace([T|Ts], D, Rest) :- dr_tok_depth(T, D, D1), dr_close_brace(Ts, D1, Rest).
dr_to_semi([tok(p, ';', _)|Rest], 0, Rest) :- !.
dr_to_semi([T|Ts], D, Rest) :- dr_tok_depth(T, D, D1), dr_to_semi(Ts, D1, Rest).
dr_param_segs([tok(p, ')', _)|_], 0, Cur, Acc, Segs) :- !, reverse(Cur, C1), ( C1 == [] -> reverse(Acc, Segs) ; reverse([C1|Acc], Segs) ).
dr_param_segs([tok(p, ',', _)|Ts], 0, Cur, Acc, Segs) :- !, reverse(Cur, C1), dr_param_segs(Ts, 0, [], [C1|Acc], Segs).
dr_param_segs([T|Ts], D, Cur, Acc, Segs) :- ( T = tok(p, '(', _) -> D1 is D + 1 ; T = tok(p, ')', _) -> D1 is D - 1 ; D1 = D ), dr_param_segs(Ts, D1, [T|Cur], Acc, Segs).
%% the line where a member's declaration begins in the definition of `struct Tag {' (`union', `class') in the file
dr_member_line(F, Tag, N, L) :- dr_file_tokens(F, Ts), append(_, [tok(_, K, _), tok(id, Tag, _), tok(p, '{', _)|Rest], Ts), memberchk(K, [struct, union, class]), !,
    dr_member_decl(Rest, N, none, L).
dr_member_decl([tok(p, '}', _)|_], _, _, _) :- !, fail.
dr_member_decl([tok(p, ';', _)|Ts], N, _, L) :- !, dr_member_decl(Ts, N, none, L).
dr_member_decl([tok(id, N, _)|_], N, S, L) :- !, S = at(L).
dr_member_decl([tok(_, _, L0)|Ts], N, none, L) :- !, dr_member_decl(Ts, N, at(L0), L).
dr_member_decl([_|Ts], N, S, L) :- dr_member_decl(Ts, N, S, L).
%% the first line at L or after it where the file's tokens name N (1.6.183: a declarator's name, a record's member's)
dr_name_line(F, L, N, L1) :- dr_file_tokens(F, Ts), member(tok(id, N, L1), Ts), integer(L1), L1 >= L, !.
%% ... the next such token that no word of the walk's names said yet (1.6.188, dr_diag/3's `unknown_types'): each of one line's
%% names at its own token
dr_ut_line(F, L, N, L1) :- nb_current('$dr_ut_said', Said), is_list(Said), !, catch(dr_file_tokens(F, Ts), _, fail),
    nth1(I, Ts, tok(id, N, L1)), integer(L1), L1 >= L, \+ memberchk(F-I, Said), !, nb_setval('$dr_ut_said', [F-I|Said]).
dr_ut_line(F, L, N, L1) :- catch(dr_name_line(F, L, N, L1), _, fail).
%% the warnings of a declaration that an error refused, said after the error (ir_late_warns/1)
dr_late_warnings(F) :- ( nb_current('$ir_late_warns', [_|_]), \+ nb_current('$dr_no_warnings', yes) -> nb_getval('$ir_late_warns', Ws), nb_setval('$ir_late_warns', []), reverse(Ws, Ws1), dr_ir_warnings_(Ws1, F, F) ; true ).
%% THE LOWERING'S WARNINGS IN THE ORDER OF THE TEXT (1.6.105): the lowering takes an own header's definitions first, a unit of
%% their own (ir_header_defs/2), and clang says a header's words where its #include stands. Each warning of a header is placed
%% by the line of the main file's #include that brought it, each of the main file by its line between such lines; the order
%% within a place is the lowering's (ir_warn_order/2)
dr_warn_by_place(Ws, F, Ws1) :- findall(IL, ( member(W, Ws), dr_warn_file(W, F, P), P \== F, dr_warn_top(W, P, IL) ), ILs0), sort(ILs0, ILs),
    (   ILs == [] -> Ws1 = Ws
    ;   dr_warn_keys(Ws, 0, 1, F, ILs, KWs), msort(KWs, S), findall(W, member(_-W, S), Ws1) ).
dr_warn_keys([], _, _, _, _, []).   % ... a template's instance's stay at the unit's end, a header's template's too (1.6.196, ir_inst_marked/3)
dr_warn_keys([W|Ws], D, I, F, ILs, [k(B, I)-W|KWs]) :- ( W = w('$inst'(X), _, _) -> ( X == off -> D1 is D - 1 ; D1 is D + 1 ), B = 999999 ; D1 = D, ( D > 0 -> B = 999999 ; dr_warn_key(W, F, ILs, B) ) ), I1 is I + 1, dr_warn_keys(Ws, D1, I1, F, ILs, KWs).
dr_warn_key(w(uend(_), _, _), _, _, 1000001) :- !.
dr_warn_key(w(tent_array, _, _), _, _, 1000000) :- !.   % said at the unit's end (1.6.120)
dr_warn_key(W, F, ILs, B) :- dr_warn_file(W, F, P),
    (   P \== F -> ( dr_warn_top(W, P, IL), nth1(J, ILs, IL) -> B is 2 * J ; B = 0 )
    ;   W = w(_, _, L), findall(I, ( member(I, ILs), I < L ), Is), length(Is, C), B is 2 * C + 1 ).
dr_warn_top(W, P, IL) :- ( W = w(err(E, _), _, _) -> ir_rc_top_line(E, P, IL) ; dr_top_include_line(P, IL) ).   % a second definition's in a header included twice, at the second #include (1.6.204)
dr_warn_file(w(return_type(_, N, _), _, _), F, P) :- !, ( atom(N), catch('$ir_hfile'(N, P0), _, fail), atom(P0) -> P = P0 ; P = F ).
dr_warn_file(w(_, P0, _), F, P) :- ( P0 == none -> P = F ; P = P0 ).
%% ... AND A BOUND'S FOLD AT ITS LINE (1.6.183): the read's notes come to the lowering with the unit's last item (ir_fold_warn/3),
%% and each word goes before the first word of its file of a later line, as clang says it where it reads the declarator; A
%% BLOCK'S, fold_vla_fn(Name, ItemLine), before its function's first word, which clang's DiagRuntimeBehavior says at the body's
%% end, and A FILE'S COMMA, fold_lead(file, W), before its own line's words too, the notes in the order of their read (1.6.184,
%% dr_fold_after/2)
dr_fold_place(Ws, F, Ws1) :- findall(W, ( member(W, Ws), dr_fold_word(W) ), Fs), ( Fs == [] -> Ws1 = Ws ; findall(W, ( member(W, Ws), \+ dr_fold_word(W) ), Rs), dr_fold_insert(Fs, F, Rs, Ws1) ).
dr_fold_word(w(X, _, _)) :- ( X = fold_vla(_) ; X = fold_vla_fn(_, _) ; X = fold_lead(_, _) ; X = fold_now(_, _) ; X = fold_held(_, _) ), !.   % ... and a comma's in a constant that the read folds (1.6.184)
dr_fold_insert([], _, Ws0, Ws) :- findall(W, ( member(W0, Ws0), ( W0 = w(fold_vla_fn(N, _), P, L) -> W = w(fold_vla(N), P, L) ; W0 = w(fold_lead(_, X), P, L) -> W = w(X, P, L) ; ( W0 = w(fold_now(X, _), P, L) ; W0 = w(fold_held(X, _), P, L) ) -> W = w(X, P, L) ; W = W0 ) ), Ws).
dr_fold_insert([W|Fs], F, Rs, Ws) :- dr_warn_file(W, F, PF),   % a block's before its function's first word (1.6.184, dr_fold_after/2)
    ( append(Pre, [X|Post], Rs), dr_fold_follows(X, W, F, PF) -> append(Pre, [W, X|Post], Rs1) ; append(Rs, [W], Rs1) ),
    dr_fold_insert(Fs, F, Rs1, Ws).
%% ... a word of another file by the two places in the text (1.6.196): the note of an own header stands before the words of the lines
%% after its #include
dr_fold_follows(X, W, F, PF) :- dr_warn_file(X, F, PX), ( PX == PF -> dr_fold_after(X, W) ; \+ dr_fold_word(X), X = w(_, _, LX), integer(LX), W = w(_, _, L), dr_pos_key(F, PF, L, KW), dr_pos_key(F, PX, LX, KX), dr_key_less(KW, KX) ).
dr_fold_after(w(fold_lead(block, _), _, LX), W) :- !, dr_fold_now(W, T), integer(LX), LX >= T.   % ... a block's word that clang says at once before its function's commas, which it says at the body's end (1.6.185)
dr_fold_after(w(fold_held(_, _), _, LX), W) :- !, dr_fold_now(W, T), W \= w(fold_held(_, _), _, _), integer(LX), LX >= T.
dr_fold_after(w(E, P, LX), w(fold_lead(block, _), _, L)) :- P == none, nonvar(E), ( E = err(_, _) ; ir_warn_at_once(w(E, P, LX)) ), integer(LX), integer(L), nb_current('$dr_tok_file', _-Ts), dr_top_spans(Ts, [], Ss), member(s(Lo, Lc, _), Ss), Lo =< L, L =< Lc, LX =< Lc, !, fail.   % ... an error and an at-once word of its function's, which clang says before it (1.6.196)
dr_fold_after(w(err(E, _), _, LX), w(Fd, _, L)) :- ( Fd = fold_vla(_) ; Fd = fold_lead(_, _) ), integer(LX), integer(L), LX =:= L, !, \+ dr_early_error(E).   % ... a note of the error's line is said before it, but one of an undeclared name (1.6.196, dr_read_folds/3's rule)
dr_fold_after(w(err(error(_, C), _), _, LX), w(fold_now(_, _), _, L)) :- C == early, LX == L, !, fail.   % ... an error of the operand before the operator's word of its line (1.6.208)
dr_fold_after(X, _) :- dr_fold_word(X), !, fail.   % the notes keep the order of their read
dr_fold_after(w(X, P, LX), w(fold_held(_, T), _, L)) :- !, integer(LX), ( LX > L, \+ ir_warn_at_once(w(X, P, LX)) -> true ; ( P == none -> nb_current('$ccl_src_file', PF) ; PF = P ), dr_fn_close(PF, T, C), LX > C ).   % a word that a function's end holds: after what its parse said, before a later function's (1.6.196)
dr_fold_after(X, w(Fw, P, L)) :- X = w(DX, _, _), functor(DX, deprecated, 4), ( Fw = fold_now(D, _) ; Fw = fold_lead(file, D) ), nb_current('$dr_dep_pos', Ps), memberchk(p(X, St, IX), Ps), memberchk(p(w(D, P, L), St, IW), Ps), !, IX > IW.   % two deprecated names of one statement by their places (1.6.196)
dr_fold_after(w(_, _, LX), w(fold_vla_fn(_, T), _, _)) :- !, integer(LX), LX >= T.
dr_fold_after(X, w(fold_now(_, T), _, L)) :- !, X = w(_, _, LX), integer(LX), ( LX >= L -> true ; integer(T), LX >= T, \+ ir_warn_at_once(X) ).   % ... and before what its function's end says of an earlier line (1.6.196)
dr_fold_after(w(W, _, LX), w(fold_lead(block, fold_comma), _, L)) :- LX == L, nonvar(W), functor(W, const_conv, _), !.   % a conversion of the full expression's, after what its parts say (1.6.196)
dr_fold_after(w(W, _, LX), w(fold_lead(file, fold_comma), _, L)) :- LX == L, nonvar(W), functor(W, K, _), memberchk(K, [overflow, shift_result]), !, fail.   % ... and what clang says at once before it
dr_fold_after(w(W, _, LX), w(fold_lead(file, _), _, L)) :- nonvar(W), functor(W, lit_conv, _), !, integer(LX), LX > L.   % a floating literal's conversion, which clang says as it reads the item, before its declaration's commas (1.6.196)
dr_fold_after(w(_, _, LX), w(fold_lead(file, _), _, L)) :- !, integer(LX), LX >= L.   % a file's comma before its line's words (1.6.184)
dr_fold_after(w(_, _, LX), w(_, _, L)) :- integer(LX), LX > L.
dr_early_error(error(_, C)) :- C == early, !.
dr_early_error(error(not_lowered(W), _)) :- compound(W), functor(W, K, _), memberchk(K, [undeclared_use, undeclared_star]).
dr_fold_now(w(fold_vla_fn(_, T), _, _), T).
dr_fold_now(w(fold_now(_, T), _, _), T).
dr_top_include_line(P, IL) :- nb_current('$dr_inc_chains', Cs), memberchk(P-[_-IL|_], Cs), integer(IL), !.
dr_warn_words(ppw(M, Fl), M, Fl) :- !.
dr_warn_words(lexw(M, Fl), M, Fl) :- !.   % a word of the file's text (1.6.124)
dr_warn_words(ppw(M, Fl, _), M, Fl) :- !.
dr_warn_words(tent_array, 'tentative array definition assumed to have one element', ' [-Wtentative-definition-array]') :- !.   % C's array of no bound that nothing completes (1.6.120, ir_tent_one/5)   % a preprocessor's warning said among the lowering's (1.6.120, dr_pp_merge/4)
dr_warn_words(knr_arg_count(many, Fn), M, '') :- !, atomic_list_concat(['too many arguments in call to \'', Fn, '\''], M).   % a call with no prototype (1.6.126, ir_arg_count/4)
dr_warn_words(knr_arg_count(few, Fn), M, '') :- !, atomic_list_concat(['too few arguments in call to \'', Fn, '\''], M).
dr_warn_words(noproto_args(none), 'passing arguments to a function without a prototype is deprecated in all versions of C and is not supported in C23', ' [-Wdeprecated-non-prototype]') :- !.
dr_warn_words(noproto_args(Fn), M, ' [-Wdeprecated-non-prototype]') :- !, atomic_list_concat(['passing arguments to \'', Fn, '\' without a prototype is deprecated in all versions of C and is not supported in C23'], M).
dr_warn_words(noproto_conflict(D, K, _), M, ' [-Wdeprecated-non-prototype]') :- !,
    atomic_list_concat(['a function declaration without a prototype is deprecated in all versions of C and is treated as a zero-parameter prototype in C23, conflicting with a ', D, ' ', K], M).
dr_warn_words(cxx20_using(K), M, ' [-Wc++20-extensions]') :- !, ( K == enum -> M = 'using enum declaration is a C++20 extension' ; M = 'using declaration naming a scoped enumerator is a C++20 extension' ).   % 1.6.196, cpp_using_words/1
dr_warn_words(alignof_gnu(Sp), M, ' [-Wgnu-alignof-expression]') :- !, atomic_list_concat(['\'', Sp, '\' applied to an expression is a GNU extension'], M).   % 1.6.168
dr_warn_words(uneval_side(_, _, _), 'expression with side effects has no effect in an unevaluated context', ' [-Wunevaluated-expression]') :- !.   % 1.6.168 (ir_uneval_stmt/1)
dr_warn_words(unseq(modmod, N, _, _, _), M, ' [-Wunsequenced]') :- !, atomic_list_concat(['multiple unsequenced modifications to \'', N, '\''], M).   % 1.6.168 (ir_unseq_stmt/1)
dr_warn_words(unseq(moduse, N, _, _, _), M, ' [-Wunsequenced]') :- !, atomic_list_concat(['unsequenced modification and access to \'', N, '\''], M).
dr_warn_words(lib_header(N), W, ' [-Wbuiltin-requires-header]') :- !, atomic_list_concat(['declaration of built-in function \'', N, '\' requires inclusion of the header <stdio.h>'], W).   % 1.6.196
dr_warn_words(lib_redecl(N, _, _), W, ' [-Wincompatible-library-redeclaration]') :- !, atomic_list_concat(['incompatible redeclaration of library function \'', N, '\''], W).   % 1.6.159
dr_warn_words(noproto_decl(_), 'a function declaration without a prototype is deprecated in all versions of C and is not supported in C23', ' [-Wdeprecated-non-prototype]') :- !.
dr_warn_words(visibility(T, _), W, ' [-Wvisibility]') :- !, atomic_list_concat(['declaration of \'', T, '\' will not be visible outside of this function'], W).   % 1.6.196
dr_warn_words(knr_promoted(_, _, _, A, B, _), W, ' [-Wknr-promoted-parameter]') :- !, atomic_list_concat(['promoted type \'', A, '\' of K&R function parameter is not compatible with the parameter type \'', B, '\' declared in a previous prototype'], W).   % 1.6.196
dr_warn_words(eq_sign(Op), M, '') :- !, atomic_list_concat(['use of unary operator that may be intended as compound assignment (', Op, '=)'], M).   % 1.6.196 (ir_eq_sign/1)
dr_warn_words(knr_definition, 'a function definition without a prototype is deprecated in all versions of C and is not supported in C23', ' [-Wdeprecated-non-prototype]') :- !.
dr_warn_words(excess_elements(K), M, ' [-Wexcess-initializers]') :- !, atomic_list_concat(['excess elements in ', K, ' initializer'], M).
dr_warn_words(excess_at(K, _, _), M, ' [-Wexcess-initializers]') :- !, atomic_list_concat(['excess elements in ', K, ' initializer'], M).
dr_warn_words(string_too_long, 'initializer-string for char array is too long', ' [-Wexcess-initializers]') :- !.
dr_warn_words(braced_scalar, 'braces around scalar initializer', ' [-Wbraced-scalar-init]') :- !.   % 1.6.122 (ir_gbraced/3, cpp_warn/1)
dr_warn_words(base_inaccessible(K, C, A, Ps), M, ' [-Winaccessible-base]') :- !, dr_base_spelled(C, A, SA), dr_class_spelled(C, SC), findall(T, ( member(P, Ps), findall(Y, ( append(_, [X0, X|_], [C|P]), dr_base_spelled(X0, X, Y) ), Ys), atomic_list_concat(Ys, ' -> ', Z), atomic_list_concat(['\n    ', K, ' ', SC, ' -> ', Z], T) ), Ts), atomic_list_concat(Ts, W), atomic_list_concat(['direct base \'', SA, '\' is inaccessible due to ambiguity:', W], M).   % (1.6.196)
dr_warn_words(placed(W), M, Fl) :- !, dr_warn_words(W, M, Fl).   % one whose place is told already (1.6.196, dr_brace_place/3)
dr_warn_words(braced_scalar(_, _), 'braces around scalar initializer', ' [-Wbraced-scalar-init]') :- !.   % an argument's and a return's, each by its place (cpp_warn/1)
dr_warn_words(many_braces, 'too many braces around scalar initializer', ' [-Wmany-braces-around-scalar-init]') :- !.
dr_warn_words(ptr_int_cmp(equality, A, B), M, ' [-Wpointer-integer-compare]') :- !, atomic_list_concat(['comparison between pointer and integer (\'', A, '\' and \'', B, '\')'], M).   % C's pointer and integer compared (1.6.105, ir_cmp_warn/5)
dr_warn_words(ptr_int_cmp(ordered, A, B), M, '') :- !, atomic_list_concat(['ordered comparison between pointer and integer (\'', A, '\' and \'', B, '\')'], M).
dr_warn_words(const_conv(A, B, V, V1, _), M, ' [-Wconstant-conversion]') :- !, atomic_list_concat(['implicit conversion from \'', A, '\' to \'', B, '\' changes value from ', V, ' to ', V1], M).   % C's integer constant that its target does not hold (1.6.105, ir_const_conv_warn/3)
dr_warn_words(index_past(N, S, _), M, ' [-Warray-bounds]') :- !, atomic_list_concat(['array index ', N, ' is past the end of the array (that has type \'', S, '\')'], M).   % C's constant index outside its array (1.6.105, ir_index_warn/2)
dr_warn_words(index_before(N, _), M, ' [-Warray-bounds]') :- !, atomic_list_concat(['array index ', N, ' is before the beginning of the array'], M).
dr_warn_words(return_type(none), 'non-void function does not return a value', ' [-Wreturn-type]') :- !.   % C's body end that a path reaches (1.6.105)
dr_warn_words(return_type(some), 'non-void function does not return a value in all control paths', ' [-Wreturn-type]') :- !.
dr_warn_words(unused_cmp(K, _), M, ' [-Wunused-comparison]') :- !, atomic_list_concat([K, ' comparison result unused'], M).   % C's value thrown away with no effect (1.6.105, ir_unused_warn/1)
dr_warn_words(unused_value, 'expression result unused', ' [-Wunused-value]') :- !.
dr_warn_words(attr_const_pure, '\'const\' attribute imposes more restrictions; \'pure\' attribute ignored', ' [-Wignored-attributes]') :- !.   % 1.6.166 (ir_attr_const_pure_warn/3)
dr_warn_words(attr_cp_void(A), W, ' [-Wignored-attributes]') :- !, atomic_list_concat(['\'', A, '\' attribute on function returning \'void\'; attribute ignored'], W).   % 1.6.179 (ir_attr_cp_void_warn/3)
dr_warn_words(attr_void(A), W, ' [-Wignored-attributes]') :- !, atomic_list_concat(['attribute \'', A, '\' cannot be applied to functions without return value'], W).   % 1.6.124
dr_warn_words(fattr_unused(wur), 'ignoring return value of function declared with \'warn_unused_result\' attribute', ' [-Wunused-result]') :- !.   % 1.6.124
dr_warn_words(fattr_unused(wur(S)), W, ' [-Wunused-result]') :- !, atomic_list_concat(['ignoring return value of function declared with \'', S, '::warn_unused_result\' attribute'], W).   % 1.6.125: `[[gnu::warn_unused_result]]', its scope as written
dr_warn_words(attr_ignored(gnu_inline), '\'gnu_inline\' attribute requires function to be marked \'inline\', attribute ignored', ' [-Wignored-attributes]') :- !.   % 1.6.125
dr_warn_words(noplace(M, Fl), M, Fl) :- !.
dr_warn_words(macho_section(M), W, error) :- !, atomic_list_concat(['argument to \'section\' attribute is not valid for this target: ', M], W).   % 1.6.173 (ir_darwin_word/2)
dr_warn_words(held(W, Fl, _), W, Fl) :- !.
dr_warn_words(held(W, Fl), W, Fl) :- !.   % ... one that clang holds to the function's end, DiagRuntimeBehavior's (1.6.214)
dr_warn_words(held(X), W, Fl) :- !, dr_warn_words(X, W, Fl).   % one held to the body's end (1.6.196)
dr_warn_words(uend(X), W, Fl) :- !, dr_warn_words(X, W, Fl).   % a word of the unit's end (1.6.214)
dr_warn_words(say(W, Fl, _), W, Fl) :- !.   % the lowering's own words (1.6.196, ir_say/2)
dr_warn_words(undeclared_fn(N), W, error) :- !, ccl_implicit_tail(Tl), atomic_list_concat(['call to undeclared function \'', N, '\'', Tl], W).   % 1.6.173 (ir_call/4)
dr_warn_words(undeclared_lib(N), W, error) :- !, dr_lib_fn(N, Ty, _), ccl_implicit_tail(Tl), atomic_list_concat(['call to undeclared library function \'', N, '\' with type ', Ty, Tl], W).   % 1.6.170 (ir_call/4): an error that the lowering goes on from
dr_warn_words(strncat_size(K, _), W, ' [-Wstrncat-size]') :- !,   % 1.6.125
    ( K == large -> W = 'the value of the size argument in \'strncat\' is too large, might lead to a buffer overflow' ; K == wrong -> W = 'the value of the size argument to \'strncat\' is wrong' ; W = 'size argument in \'strncat\' call appears to be size of the source' ).
dr_warn_words(fattr_unused(nodiscard(M)), W, ' [-Wunused-result]') :- !, ( M == none -> W = 'ignoring return value of function declared with \'nodiscard\' attribute' ; atomic_list_concat(['ignoring return value of function declared with \'nodiscard\' attribute: ', M], W) ).
dr_warn_words(deprecated(N, none, at(_, _, case), _), W, ' [-Wdeprecated-declarations-switch-case]') :- !, atomic_list_concat(['\'', N, '\' is deprecated'], W).   % 1.6.125: an enumerator in a case label
dr_warn_words(deprecated(N, una(M), _, _), W, error) :- !, ( M == none -> atomic_list_concat(['\'', N, '\' is unavailable'], W) ; atomic_list_concat(['\'', N, '\' is unavailable: ', M], W) ).   % 1.6.196
dr_warn_words(deprecated(N, M, _, _), W, ' [-Wdeprecated-declarations]') :- !, ( M == none -> atomic_list_concat(['\'', N, '\' is deprecated'], W) ; atomic_list_concat(['\'', N, '\' is deprecated: ', M], W) ).
dr_warn_words(reint_base(Dir, K, S, T), W, ' [-Wreinterpret-base-class]') :- !, ( K == virtual -> KW = 'virtual base' ; KW = 'base at non-zero offset' ),
    ( Dir == from -> Ps = [' from class \'', S, '\' to its ', KW, ' \'', T] ; Ps = [' to class \'', T, '\' from its ', KW, ' \'', S] ), append(['\'reinterpret_cast\''|Ps], ['\' behaves differently from \'static_cast\''], Qs), atomic_list_concat(Qs, W).   % 1.6.214 (ir_reint_word/3)
dr_warn_words(memaccess_dyn(N, _, W0, Ct, C, Op), W, ' [-Wdynamic-class-memaccess]') :- !, ( Ct == yes -> K = 'class containing a ' ; K = '' ), atomic_list_concat([W0, ' this \'', N, '\' call is a pointer to ', K, 'dynamic class \'', C, '\'; vtable pointer will be ', Op], W).   % 1.6.196 (ir_memaccess_class/4)
dr_warn_words(memaccess_nontriv(N, T), W, ' [-Wnontrivial-memcall]') :- !, atomic_list_concat(['first argument in call to \'', N, '\' is a pointer to non-trivially copyable type \'', T, '\''], W).
dr_warn_words(memaccess_expr(N, Pe, DT, _), W, ' [-Wsizeof-pointer-memaccess]') :- !, atomic_list_concat(['\'', N, '\' call operates on objects of type \'', Pe, '\' while the size is based on a different type \'', DT, '\''], W).   % 1.6.124
dr_warn_words(memaccess_type(N, ST, Side, Pe), W, ' [-Wsizeof-pointer-memaccess]') :- !, atomic_list_concat(['argument to \'sizeof\' in \'', N, '\' call is the same pointer type \'', ST, '\' as the ', Side, '; expected \'', Pe, '\' or an explicit length'], W).
dr_warn_words(nd_ctor(A0), W, ' [-Wunused-value]') :- !, ( A0 = fattr(A) -> true ; A = A0 ), dr_nd_attr(A, K, M), atomic_list_concat(['ignoring temporary created by a constructor declared with \'', K, '\' attribute'], W0), ( M == none -> W = W0 ; atomic_list_concat([W0, ': ', M], W) ).   % C++'s temporary (1.6.196, ir_nd_temp/2)
dr_warn_words(nd_temp(N, A), W, ' [-Wunused-value]') :- !, dr_nd_attr(A, K, M), atomic_list_concat(['ignoring temporary of type \'', N, '\' declared with \'', K, '\' attribute'], W0), ( M == none -> W = W0 ; atomic_list_concat([W0, ': ', M], W) ).
dr_warn_words(fattr_unused(ty(N, A)), W, ' [-Wunused-value]') :- !, dr_nd_attr(A, K, M),   % a type's attribute (1.6.196, ir_type_nodiscard/2)
    atomic_list_concat(['ignoring return value of type \'', N, '\' declared with \'', K, '\' attribute'], W0), ( M == none -> W = W0 ; atomic_list_concat([W0, ': ', M], W) ).
dr_warn_words(fattr_unused(A), W, ' [-Wunused-value]') :- !, atomic_list_concat(['ignoring return value of function declared with ', A, ' attribute'], W).   % a const or pure function's call thrown away (1.6.113)
dr_warn_words(unused_voidptr, 'expression result unused; should this cast be to \'void\'?', ' [-Wunused-value]') :- !.   % a cast to `void *' thrown away (1.6.112)
dr_warn_words(comma_left, 'left operand of comma operator has no effect', ' [-Wunused-value]') :- !.
dr_warn_words(generic_unreach(S), W, ' [-Wunreachable-code-generic-assoc]') :- !, atomic_list_concat(['due to lvalue conversion of the controlling expression, association of type \'', S, '\' will never be selected because it is qualified'], W).   % 1.6.115, dr_generic_warns/2
dr_warn_words(overflow(G, S), M, ' [-Winteger-overflow]') :- !, atomic_list_concat(['overflow in expression; result is ', G, ' with type \'', S, '\''], M).   % C's constant overflow and signed shift (1.6.105, ir_arith_warn/5)
dr_warn_words(shift_result(H, B, S, W), M, ' [-Wshift-overflow]') :- !, atomic_list_concat(['signed shift result (', H, ') requires ', B, ' bits to represent, but \'', S, '\' only has ', W, ' bits'], M).
dr_warn_words(shift_neg_value, 'shifting a negative signed value is undefined', ' [-Wshift-negative-value]') :- !.
dr_warn_words(shift_overflow, 'shift count >= width of type', ' [-Wshift-count-overflow]') :- !.   % C's shift and division (1.6.105, ir_arith_warn/4)
dr_warn_words(shift_negative, 'shift count is negative', ' [-Wshift-count-negative]') :- !.
dr_warn_words(div_zero(K), M, ' [-Wdivision-by-zero]') :- !, atomic_list_concat([K, ' by zero is undefined'], M).
dr_warn_words(noted(W, _), M, Fl) :- !, dr_warn_words(W, M, Fl).   % a warning with a note of its own (1.6.106, dr_warn_note/3)
dr_warn_words(int_fp_conv(S, B, V, T1), M, ' [-Wimplicit-const-int-float-conversion]') :- !, atomic_list_concat(['implicit conversion from \'', S, '\' to \'', B, '\' changes value from ', V, ' to ', T1], M).   % an integer constant for a floating type (1.6.196, ir_int_fp_conv/4)
dr_warn_words(lit_conv(S, B, V, T1), M, ' [-Wliteral-conversion]') :- !, atomic_list_concat(['implicit conversion from \'', S, '\' to \'', B, '\' changes value from ', V, ' to ', T1], M).   % a floating literal for an integer (1.6.106, ir_lit_conv/3)
dr_warn_words(lit_range(S, B), M, ' [-Wliteral-conversion]') :- !, atomic_list_concat(['implicit conversion of out of range value from \'', S, '\' to \'', B, '\' is undefined'], M).
dr_warn_words(bfi(W), M, Fl) :- !, dr_warn_words(W, M, Fl).   % an initializer's, said at once (1.6.119)
dr_warn_words(bitfield_trunc(S, V, V1, _), M, ' [-Wbitfield-constant-conversion]') :- !, atomic_list_concat(['implicit truncation from \'', S, '\' to bit-field changes value from ', V, ' to ', V1], M).   % a bit-field's truncation (1.6.106, ir_bitfield_warn/4)
dr_warn_words(bitfield_one(S, V, V1, _), M, ' [-Wsingle-bit-bitfield-constant-conversion]') :- !, atomic_list_concat(['implicit truncation from \'', S, '\' to a one-bit wide bit-field changes value from ', V, ' to ', V1], M).
dr_warn_words(sizeof_decay(P, A), M, ' [-Wsizeof-array-decay]') :- !, atomic_list_concat(['sizeof on pointer operation will return size of \'', P, '\' instead of \'', A, '\''], M).   % 1.6.196 (ir_uneval_decay/4)
dr_warn_words(member_semi, 'expected \';\' at end of declaration list', '') :- !.   % 1.6.196 (ccl_ext_word/4)
dr_warn_words(range_init, 'range-based for loop initialization statements are a C++20 extension', ' [-Wc++20-extensions]') :- !.   % 1.6.214
dr_warn_words(label_end, M, Fl) :- !, ( ccl_lang(cpp) -> Std = 'C++23', Fl = ' [-Wc++23-extensions]' ; Std = 'C23', Fl = ' [-Wc23-extensions]' ), atomic_list_concat(['label at end of compound statement is a ', Std, ' extension'], M).
dr_warn_words(param_unnamed, 'omitting the parameter name in a function definition is a C23 extension', ' [-Wc23-extensions]') :- !.
dr_warn_words(chained_cmp(A, B), M, hard(' [-Wparentheses]')) :- !, atomic_list_concat(['chained comparison \'X ', A, ' Y ', B, ' Z\' does not behave the same as a mathematical expression'], M).   % 1.6.196 (ccl_chained_cmp//4)
dr_warn_words(logic_const(Op), M, ' [-Wconstant-logical-operand]') :- !, atomic_list_concat(['use of logical \'', Op, '\' with constant operand'], M).   % 1.6.107, ir_logic_const_warn/3
dr_warn_words(uchar_mix(K, A, B), M, ' [-Wcharacter-conversion]') :- !, ( K == cmp -> atomic_list_concat(['comparing values of different Unicode code unit types \'', A, '\' and \'', B, '\' may compare different code points'], M) ; memberchk(K-H, [arith-'arithmetic between', bit-'bitwise operation between', cond-'conditional expression between', compound-'compound assignment of']), atomic_list_concat([H, ' different Unicode character types \'', A, '\' and \'', B, '\''], M) ).   % 1.6.182, ir_uchar_mix_warn/3
dr_warn_words(switch_const(V), M, '') :- !, ( V = big(T) -> true ; T = V ), atomic_list_concat(['no case matching constant switch condition \'', T, '\''], M).   % 1.6.183, ir_switch_const/3
dr_warn_words(fold_ub(_), M, G) :- !, dr_warn_words(fold_vla(none), M, G).   % a bound whose evaluation meets an undefined step (1.6.196, ccl_ub_fold_at/3)
dr_warn_words(fold_vla(_), 'variable length array folded to constant array as an extension', ' [-Wgnu-folding-constant]') :- !.
dr_warn_words(fold_comma, 'left operand of comma operator has no effect', ' [-Wunused-value]') :- !.
dr_warn_words(fold_cmp(K), M, ' [-Wunused-comparison]') :- !, atomic_list_concat([K, ' comparison result unused'], M).   % a comparison's (1.6.184)   % a comma's in a constant that the read folds (1.6.184)   % 1.6.183, ir_fold_item/1
dr_warn_words(vol_assign(A), M, ' [-Wdeprecated-volatile]') :- !, atomic_list_concat(['use of result of assignment to object of volatile-qualified type \'', A, '\' is deprecated'], M).   % 1.6.183, ir_vol_assign_warn/1
dr_warn_words(vol_param(A), M, ' [-Wdeprecated-volatile]') :- !, atomic_list_concat(['volatile-qualified parameter type \'', A, '\' is deprecated'], M).   % 1.6.183, ir_vol_sig_warn/2
dr_warn_words(vol_binding, 'volatile qualifier in structured binding declaration is deprecated', ' [-Wdeprecated-volatile]') :- !.   % 1.6.185, the desugaring's bindings
dr_warn_words(vol_ret(A), M, ' [-Wdeprecated-volatile]') :- !, atomic_list_concat(['volatile-qualified return type \'', A, '\' is deprecated'], M).
dr_warn_words(vol_step(K, A), M, ' [-Wdeprecated-volatile]') :- !, atomic_list_concat([K, ' of object of volatile-qualified type \'', A, '\' is deprecated'], M).   % 1.6.182, ir_vol_step_warn/2
dr_warn_words(uchar_conv(A, B, K), M, ' [-Wcharacter-conversion]') :- !, ( K == lose -> H = 'may lose precision and change' ; H = 'may change' ), atomic_list_concat(['implicit conversion from \'', A, '\' to \'', B, '\' ', H, ' the meaning of the represented code unit'], M).   % 1.6.182, ir_uchar_conv_word/4
dr_warn_words(uchar_point(A, B, Ch, U), M, ' [-Wcharacter-conversion]') :- !, ( Ch == none -> P = '' ; atomic_list_concat(['\'', Ch, '\' '], P) ), atomic_list_concat(['implicit conversion from \'', A, '\' to \'', B, '\' changes the meaning of the code point ', P, 'U+', U], M).
dr_warn_words(uchar_cunit(A, B, H), M, ' [-Wcharacter-conversion]') :- !, atomic_list_concat(['implicit conversion from \'', A, '\' to \'', B, '\' changes the meaning of the code unit <0x', H, '>'], M).
dr_warn_words(ptr_plus_char(S), M, ' [-Wstring-plus-char]') :- !, atomic_list_concat(['adding \'', S, '\' to a string pointer does not append to the string'], M).   % 1.6.214, ir_ptr_plus_char/2
dr_warn_words(ord_fn_cmp(A, B), M, ' [-Wordered-compare-function-pointers]') :- !, atomic_list_concat(['ordered comparison of function pointers (''', A, ''' and ''', B, ''')'], M).   % 1.6.214
dr_warn_words(float_lit_cmp(R, T), M, ' [-Wliteral-range]') :- !, atomic_list_concat(['floating-point comparison is always ', R, '; constant cannot be represented exactly in type ''', T, ''''], M).   % 1.6.214, ir_float_lit_cmp/5
dr_warn_words(enum_switch(A, B), M, ' [-Wenum-compare-switch]') :- !, atomic_list_concat(['comparison of different enumeration types in switch statement (''', A, ''' and ''', B, ''')'], M).   % 1.6.214, ir_switch_enums/2
dr_warn_words(enum_cmp(A, B), M, ' [-Wenum-compare]') :- !, atomic_list_concat(['comparison of different enumeration types (''', A, ''' and ''', B, ''')'], M).   % 1.6.109, ir_enum_cmp_warn/3
dr_warn_words(empty_case_range, 'empty case range specified', '') :- !.   % 1.6.196, ir_switch_warns/4
dr_warn_words(switch_bool, 'switch condition has boolean value', ' [-Wswitch-bool]') :- !.   % 1.6.123, ir_switch_warns/4
dr_warn_words(switch_overflow(V, W), M, ' [-Wswitch]') :- !, atomic_list_concat(['overflow converting case value to switch condition type (', V, ' to ', W, ')'], M).
dr_warn_words(switch_not_enum(T), M, ' [-Wswitch]') :- !, atomic_list_concat(['case value not in enumerated type ''', T, ''''], M).
dr_warn_words(switch_missing(1, [A]), M, ' [-Wswitch]') :- !, atomic_list_concat(['enumeration value ''', A, ''' not handled in switch'], M).
dr_warn_words(switch_missing(2, [A, B]), M, ' [-Wswitch]') :- !, atomic_list_concat(['enumeration values ''', A, ''' and ''', B, ''' not handled in switch'], M).
dr_warn_words(switch_missing(3, [A, B, C]), M, ' [-Wswitch]') :- !, atomic_list_concat(['enumeration values ''', A, ''', ''', B, ''', and ''', C, ''' not handled in switch'], M).
dr_warn_words(switch_missing(K, [A, B, C]), M, ' [-Wswitch]') :- !, atomic_list_concat([K, ' enumeration values not handled in switch: ''', A, ''', ''', B, ''', ''', C, '''...'], M).
dr_warn_words(str_cmp, 'result of comparison against a string literal is unspecified (use an explicit string comparison function instead)', ' [-Wstring-compare]') :- !.   % 1.6.123, ir_cmp_warn/5
dr_warn_words(ptr_distinct(A, B), M, ' [-Wcompare-distinct-pointer-types]') :- !, atomic_list_concat(['comparison of distinct pointer types (''', A, ''' and ''', B, ''')'], M).
dr_warn_words(extern_init, '''extern'' variable has an initializer', ' [-Wextern-initializer]') :- !.   % 1.6.123
dr_warn_words(no_declaration, 'declaration does not declare anything', ' [-Wmissing-declarations]') :- !.   % 1.6.123, ir_declares_nothing/1
dr_warn_words(null_deref, 'indirection of non-volatile null pointer will be deleted, not trap', ' [-Wnull-dereference]') :- !.   % 1.6.123, ir_null_deref_warn/1
dr_warn_words(self_cmp(R), M, ' [-Wtautological-compare]') :- !, atomic_list_concat(['self-comparison always evaluates to ', R], M).   % 1.6.107, ir_self_cmp_warn/4
dr_warn_words(null_cmp(K, N, Op, R), M, ' [-Wtautological-pointer-compare]') :- !, dr_never_null_words(K, N, W), ( Op == '==' -> E = equal ; E = 'not equal' ),
    atomic_list_concat(['comparison of ', W, ' ', E, ' to a null pointer is always ', R], M).   % 1.6.107, ir_null_cmp_warn/3
dr_warn_words(int_bool(shift, R), M, ' [-Wtautological-constant-compare]') :- !, atomic_list_concat(['converting the result of \'<<\' to a boolean always evaluates to ', R], M).   % 1.6.168 (ir_int_bool_warn/1)
dr_warn_words(int_bool(cond, _), 'converting the result of \'?:\' with integer constants to a boolean always evaluates to \'true\'', ' [-Wtautological-constant-compare]') :- !.
dr_warn_words(bool_cmp(K, R, ty(S)), M, ' [-Wtautological-constant-compare]') :- !, ( integer(K) -> Cs = 'constant ' ; Cs = '' ), atomic_list_concat(['result of comparison of ', Cs, K, ' with expression of type \'', S, '\' is always ', R], M).   % 1.6.196 (ir_cmp_bool_fixed/5)
dr_warn_words(bool_cmp(K, R, In), M, Fl) :- !, ( In == in -> Fl = ' [-Wtautological-constant-compare]' ; Fl = ' [-Wtautological-constant-out-of-range-compare]' ), atomic_list_concat(['result of comparison of constant ', K, ' with boolean expression is always ', R], M).   % 1.6.168 (ir_bool_cmp_warn/3)
dr_warn_words(enum_conv(A, B), M, ' [-Wimplicit-enum-enum-cast]') :- !, atomic_list_concat(['implicit conversion from enumeration type \'', A, '\' to different enumeration type \'', B, '\''], M).   % 1.6.196, ir_enum_enum/5
dr_warn_words(assume_effects, 'assumption is ignored because it contains (potential) side-effects', ' [-Wassume]') :- !.   % 1.6.196
dr_warn_words(sync_nand, 'the semantics of this intrinsic changed with GCC version 4.4 - the newer semantics are provided here', ' [-Wsync-fetch-and-nand-semantics-changed]') :- !.   % 1.6.196
dr_warn_words(cpu_feature, 'invalid cpu feature string for builtin', '') :- !.   % 1.6.196
dr_warn_words(sub_zero(S), M, ' [-Wpointer-arith]') :- !, atomic_list_concat(['subtraction of pointers to type \'', S, '\' of zero size has undefined behavior'], M).   % 1.6.214, ir_sub_zero/2
dr_warn_words(const_init_var(S), M, ' [-Wdefault-const-init-var-unsafe]') :- !, atomic_list_concat(['default initialization of an object of type \'', S, '\' leaves the object uninitialized'], M).   % 1.6.196, ir_const_init_warn/1
dr_warn_words(const_init_field(S, _, _), M, ' [-Wdefault-const-init-field-unsafe]') :- !, atomic_list_concat(['default initialization of an object of type \'', S, '\' with const member leaves the object uninitialized'], M).
dr_warn_words(va_arg_array(S), M, ' [-Wvarargs]') :- !, atomic_list_concat(['second argument to \'va_arg\' is of array type \'', S, '\'; this va_arg has undefined behavior because arguments will never be compatible with array type'], M).
dr_warn_words(va_arg_promotes(S, P), M, ' [-Wvarargs]') :- !, atomic_list_concat(['second argument to \'va_arg\' is of promotable type \'', S, '\'; this va_arg has undefined behavior because arguments will be promoted to \'', P, '\''], M).   % 1.6.196, ir_va_arg_promotes/3
dr_warn_words(va_start_last, 'second argument to \'va_start\' is not the last non-variadic parameter', ' [-Wvarargs]') :- !.
dr_warn_words(va_start_promotes(_, _), 'passing an object that undergoes default argument promotion to \'va_start\' has undefined behavior', ' [-Wvarargs]') :- !.
dr_warn_words(packed_addr(N, Tag), M, ' [-Waddress-of-packed-member]') :- !, atomic_list_concat(['taking address of packed member \'', N, '\' of class or structure \'', Tag, '\' may result in an unaligned pointer value'], M).   % 1.6.196, ir_packed_addr/3
dr_warn_words(range_cmp(K, S, R), M, ' [-Wtautological-constant-out-of-range-compare]') :- !, atomic_list_concat(['result of comparison of constant ', K, ' with expression of type \'', S, '\' is always ', R], M).   % 1.6.107
dr_warn_words(closure_true, 'address of lambda function pointer conversion operator will always evaluate to ''true''', ' [-Wpointer-bool-conversion]') :- !.   % C++: a closure as a truth value (1.6.196, cpp_conv_to/4)
dr_warn_words(ptr_bool(address, N), M, ' [-Wpointer-bool-conversion]') :- !, atomic_list_concat(['address of \'', N, '\' will always evaluate to \'true\''], M).   % an object's address (1.6.107's mend)
dr_warn_words(ptr_bool(K, N), M, ' [-Wpointer-bool-conversion]') :- !, dr_never_null_words(K, N, W), atomic_list_concat(['address of ', W, ' will always evaluate to \'true\''], M).   % 1.6.107, ir_ptr_bool_warn/1
dr_warn_words(abs_unsigned(S, _), M, ' [-Wabsolute-value]') :- !, atomic_list_concat(['taking the absolute value of unsigned type \'', S, '\' has no effect'], M).   % 1.6.123
dr_warn_words(abs_small(F, S, PS, _), M, ' [-Wabsolute-value]') :- !, atomic_list_concat(['absolute value function \'', F, '\' given an argument of type \'', S, '\' but has parameter of type \'', PS, '\' which may cause truncation of value'], M).
dr_warn_words(abs_kind(F, KW, AW, _), M, ' [-Wabsolute-value]') :- !, atomic_list_concat(['using ', KW, ' absolute value function \'', F, '\' when argument is of ', AW, ' type'], M).
dr_warn_words(sizeof_ptr_said(LT, _, _), M, ' [-Wsizeof-pointer-div]') :- !, atomic_list_concat(['\'', LT, '\' will return the size of the pointer, not the array itself'], M).
dr_warn_words(sizeof_arr_said(ET, RT, _, _, _, _), M, ' [-Wsizeof-array-div]') :- !, atomic_list_concat(['expression does not compute the number of elements in this array; element type is \'', ET, '\', not \'', RT, '\''], M).
dr_warn_words(lnot(_, K, _), M, ' [-Wlogical-not-parentheses]') :- !, atomic_list_concat(['logical not is only applied to the left hand side of this ', K], M).
dr_warn_words(dangling_else(_), 'add explicit braces to avoid dangling else', ' [-Wdangling-else]') :- !.
dr_warn_words(tokw(M, Fl), M, Fl) :- !.
dr_warn_words(sizeof_arr(PS, AS, _), M, ' [-Wsizeof-array-argument]') :- !, atomic_list_concat(['sizeof on array function parameter will return size of \'', PS, '\' instead of \'', AS, '\''], M).   % 1.6.107
dr_warn_words(lit_mag(M, Ty), W, ' [-Wliteral-range]') :- !, dr_lit_mag_type(Ty, TS, Max, Min), ( M == large -> atomic_list_concat(['magnitude of floating-point constant too large for type \'', TS, '\'; maximum is ', Max], W) ; atomic_list_concat(['magnitude of floating-point constant too small for type \'', TS, '\'; minimum is ', Min], W) ).   % 1.6.107
dr_warn_words(cond_ptr_int(A, B), W, ' [-Wconditional-type-mismatch]') :- !, atomic_list_concat(['pointer/integer type mismatch in conditional expression (''', A, ''' and ''', B, ''')'], W).   % 1.6.114, ir_cond_mismatch_warn/4
dr_warn_words(cond_ptr_mismatch(A, B), W, ' [-Wpointer-type-mismatch]') :- !, atomic_list_concat(['pointer type mismatch (''', A, ''' and ''', B, ''')'], W).
dr_warn_words(reorder_at(Prev, Cur, _), M, Fl) :- !, dr_warn_words(reorder_init(Prev, Cur), M, Fl).
dr_warn_words(unset_field(N, _), M, ' [-Wuninitialized]') :- !, atomic_list_concat(['field \'', N, '\' is uninitialized when used here'], M).   % C++ (1.6.196, cpp_unset_fields/4)
dr_warn_words(unset_ref(N, _), M, ' [-Wuninitialized]') :- !, atomic_list_concat(['reference \'', N, '\' is not yet bound to a value when used here'], M).
dr_warn_words(reorder_init(Prev, Cur), M, ' [-Wreorder-init-list]') :- !, atomic_list_concat(['ISO C++ requires field designators to be specified in declaration order; field \'', Prev, '\' will be initialized after field \'', Cur, '\''], M).   % 1.6.122, ir_reorder_warn/4
dr_warn_words(init_over_at(overrides, _, _, _), 'initializer overrides prior initialization of this subobject', ' [-Winitializer-overrides]') :- !.   % 1.6.115, ir_io_check/4
dr_warn_words(init_over_at(partially, _, _, _), 'initializer partially overrides prior initialization of this subobject', ' [-Winitializer-overrides]') :- !.
dr_warn_words(str_plus(S), W, ' [-Wstring-plus-int]') :- !, atomic_list_concat(['adding \'', S, '\' to a string does not append to the string'], W).   % 1.6.107, ir_str_plus_warn/2
dr_warn_words(int_to_ptr(K, S, S0), W, Fl) :- !, atomic_list_concat(['cast to \'', S, '\' from smaller integer type \'', S0, '\''], W), ( K == void -> Fl = ' [-Wint-to-void-pointer-cast]' ; Fl = ' [-Wint-to-pointer-cast]' ).   % 1.6.107
dr_warn_words(ptr_to_int(K, S, S0), W, Fl) :- !, atomic_list_concat(['cast to smaller integer type \'', S, '\' from \'', S0, '\''], W), memberchk(K-Fl, [enum-' [-Wpointer-to-enum-cast]', void-' [-Wvoid-pointer-to-int-cast]', plain-' [-Wpointer-to-int-cast]']).   % 1.6.107
dr_warn_words(fmt(_, _, W), M, Fl) :- !, dr_fmt_words(W, M, Fl).   % a format's warning (1.6.109)
dr_warn_words(checked(W), M, Fl) :- !, dr_warn_words(W, M, Fl).
dr_warn_words(assign_cond(_, _), 'using the result of an assignment as a condition without parentheses', ' [-Wparentheses]') :- !.   % 1.6.107, dr_token_line/4
dr_warn_words(prec_bit(Op, C, _, _), M, ' [-Wparentheses]') :- !, atomic_list_concat([Op, ' has lower precedence than ', C, '; ', C, ' will be evaluated first'], M).   % 1.6.108, ir_prec_warn/3
dr_warn_words(self_field(_, _), 'assigning field to itself', ' [-Wself-assign-field]') :- !.   % 1.6.196
dr_warn_words(prec_cond(Op, _), M, G) :- !, ( memberchk(Op, ['&', '|']) -> G = ' [-Wbitwise-conditional-parentheses]' ; G = ' [-Wparentheses]' ), atomic_list_concat(['operator \'?:\' has lower precedence than \'', Op, '\'; \'', Op, '\' will be evaluated first'], M).
dr_warn_words(prec_in('||', C, _, _), M, ' [-Wlogical-op-parentheses]') :- !, atomic_list_concat(['\'', C, '\' within \'||\''], M).   % (1.6.214, ir_prec_form/4)
dr_warn_words(prec_in(Op, C, _, _), M, ' [-Wbitwise-op-parentheses]') :- !, atomic_list_concat(['\'', C, '\' within \'', Op, '\''], M).
dr_warn_words(prec_shift(Op, C, _, _), M, ' [-Wshift-op-parentheses]') :- !, atomic_list_concat(['operator \'', Op, '\' has lower precedence than \'', C, '\'; \'', C, '\' will be evaluated first'], M).
dr_warn_words(paren_eq(_, _), 'equality comparison with extraneous parentheses', ' [-Wparentheses-equality]') :- !.   % 1.6.196, ir_cond_word/3
dr_warn_words(empty_body(K, _), M, ' [-Wempty-body]') :- !, ( K == range_for -> M = 'range-based for loop has empty body' ; memberchk(K, [for, while]) -> atomic_list_concat([K, ' loop has empty body'], M) ; atomic_list_concat([K, ' statement has empty body'], M) ).   % 1.6.107
dr_warn_words(ptr_null_char, 'comparing a pointer to a null character constant; did you mean to compare to (void *)0?', ' [-Wpointer-compare]') :- !.
dr_warn_words(null_conv(K, B), M, ' [-Wnull-conversion]') :- !, atomic_list_concat(['implicit conversion of ', K, ' constant to \'', B, '\''], M).   % (1.6.214, ir_null_conv_word/3)
dr_warn_words(null_arith, 'use of NULL in arithmetic operation', ' [-Wnull-arithmetic]') :- !.
dr_warn_words(null_compare(Sd, A), M, ' [-Wnull-arithmetic]') :- !, ( Sd == left -> Ps = ['(NULL and \'', A, '\')'] ; Ps = ['(\'', A, '\' and NULL)'] ), atomic_list_concat(['comparison between NULL and non-pointer '|Ps], M).
dr_warn_words(null_expr(B), M, ' [-Wnon-literal-null-conversion]') :- !, atomic_list_concat(['expression which evaluates to zero treated as a null pointer constant of type \'', B, '\''], M).   % (1.6.196, ir_null_expr/3)
dr_warn_words(ptr_warn(K, Site, A, B), M, Fl) :- !, ( Site == assigning, memberchk(K, [address, address_nested]) -> Ps = ['assigning ''', A, ''' to ''', B, ''''] ; dr_int_conv_site(Site, A, B, Ps) ), dr_ptr_warn_tail(K, Tl, Fl), append(Ps, [Tl], Ps1), atomic_list_concat(Ps1, M).   % C's pointers that clang takes with a warning (1.6.105, ir_ptr_warn/4)
%% ... an attribute's name in clang's words and its message
dr_nd_attr(A, K, M) :- ( A = nodiscard(M) -> K = nodiscard ; M = none, ( A = wur(S) -> atom_concat(S, '::warn_unused_result', K) ; K = warn_unused_result ) ).
dr_fmt_words(type(Rep, Tx, Under), M, ' [-Wformat]') :- ( Under == yes -> U = 'underlying type ' ; U = 'type ' ), atomic_list_concat(['format specifies type ', Rep, ' but the argument has ', U, '''', Tx, ''''], M).
dr_fmt_words(bool_char(Tx), M, ' [-Wformat]') :- atomic_list_concat(['using ''', Tx, ''' format specifier, but argument has boolean value'], M).
dr_fmt_words(few, 'more \'%\' conversions than data arguments', ' [-Wformat-insufficient-args]').
dr_fmt_words(empty, 'format string is empty', ' [-Wformat-zero-length]').   % 1.6.196
dr_fmt_words(memset0, '\'size\' argument to memset is \'0\'; did you mean to transpose the last two arguments?', ' [-Wmemset-transposed-args]').   % 1.6.196, ir_call_words/3
dr_fmt_words(memcmp_size(N), M, ' [-Wmemsize-comparison]') :- atomic_list_concat(['size argument in \'', N, '\' call is a comparison'], M).
dr_fmt_words(fort_nonnull, 'null passed to a callee that requires a non-null argument', ' [-Wnonnull]').
dr_fmt_words(sarr(null, _, _, _, _), 'null passed to a callee that requires a non-null argument', ' [-Wnonnull]').
dr_fmt_words(sarr(count, H, N, _, _), M, ' [-Warray-bounds]') :- atomic_list_concat(['array argument is too small; contains ', H, ' elements, callee requires at least ', N], M).
dr_fmt_words(sarr(size, H, N, _, _), M, ' [-Warray-bounds]') :- atomic_list_concat(['array argument is too small; is of size ', H, ', callee requires at least ', N], M).
dr_fmt_words(extra, 'data argument not used by format string', ' [-Wformat-extra-args]').
dr_fmt_words(incomplete, 'incomplete format specifier', ' [-Wformat]').
dr_fmt_words(invalid(A), M, ' [-Wformat-invalid-specifier]') :- atomic_list_concat(['invalid conversion specifier ''', A, ''''], M).
dr_fmt_words(nul, 'format string contains \'\\0\' within the string body', ' [-Wformat]').
dr_fmt_words(pos_zero, 'position arguments in format strings start counting at 1 (not 0)', ' [-Wformat]').
dr_fmt_words(security(_), 'format string is not a string literal (potentially insecure)', ' [-Wformat-security]').
dr_fmt_words(mix, 'cannot mix positional and non-positional arguments in format string', ' [-Wformat]').
dr_fmt_words(pos_range(P, N), M, ' [-Wformat]') :- atomic_list_concat(['data argument position ''', P, ''' exceeds the number of data arguments (', N, ')'], M).
dr_fmt_words(amount_missing(W), M, ' [-Wformat]') :- dr_fmt_field(W, St, A), atomic_list_concat(['''', St, ''' specified ', A, ' is missing a matching ''int'' argument'], M).   % the precision's `'.*' specified field precision', clang's words (1.6.166: it was `'*' specified precision')
dr_fmt_words(amount_type(W, Tx), M, ' [-Wformat]') :- dr_fmt_field(W, _, A), atomic_list_concat([A, ' should have type ''int'', but argument has type ''', Tx, ''''], M).   % `field precision should have type' (1.6.166: it was `precision should have type')
dr_fmt_words(amount_used(W, Ch), M, ' [-Wformat]') :- dr_fmt_amount(W, A), char_code(C, Ch), atomic_list_concat([A, ' used with ''', C, ''' conversion specifier, resulting in undefined behavior'], M).
dr_fmt_words(flag(F, Ch), M, ' [-Wformat]') :- char_code(A, F), char_code(C, Ch), atomic_list_concat(['flag ''', A, ''' results in undefined behavior with ''', C, ''' conversion specifier'], M).
dr_fmt_words(flag_ignored(F, G), M, ' [-Wformat]') :- char_code(A, F), char_code(B, G), atomic_list_concat(['flag ''', A, ''' is ignored when flag ''', B, ''' is present'], M).
dr_fmt_words(length(LM, Ch), M, ' [-Wformat]') :- char_code(C, Ch), atomic_list_concat(['length modifier ''', LM, ''' results in undefined behavior or no effect with ''', C, ''' conversion specifier'], M).
dr_fmt_words(fort_size(B, D, S), M, ' [-Wfortify-source]') :- atomic_list_concat(['''', B, ''' will always overflow; destination buffer has size ', D, ', but size argument is ', S], M).   % a size's (1.6.110)
dr_fmt_words(fort_src(B, D, L), M, ' [-Wfortify-source]') :- atomic_list_concat(['''', B, ''' will always overflow; destination buffer has size ', D, ', but the source string has length ', L, ' (including NUL byte)'], M).
dr_fmt_words(fort_chk(B, D, S), M, ' [-Wbuiltin-memcpy-chk-size]') :- !, atomic_list_concat(['''', B, ''' will always overflow; destination buffer has size ', D, ', but size argument is ', S], M).   % a _chk form's size (1.6.112)
dr_fmt_words(fort_bound(B, D, S), M, ' [-Wfortify-source]') :- atomic_list_concat(['''', B, ''' size argument is too large; destination buffer has size ', D, ', but size argument is ', S], M).
dr_fmt_words(fort_fmt(B, D, N, P), M, Fl) :- atomic_list_concat(['''', B, ''' will always overflow; destination buffer has size ', D, ', but format string expands to at least ', N], M), ( P == yes -> Fl = ' [-Wformat-overflow-non-kprintf]' ; Fl = ' [-Wformat-overflow]' ).
dr_fmt_words(fort_trunc(B, S, N, P), M, Fl) :- atomic_list_concat(['''', B, ''' will always be truncated; specified size is ', S, ', but format string expands to at least ', N], M), ( P == yes -> Fl = ' [-Wformat-truncation-non-kprintf]' ; Fl = ' [-Wformat-truncation]' ).
dr_fmt_words(fort_scanf(B, J, D, N), M, ' [-Wfortify-source]') :- atomic_list_concat(['''', B, ''' may overflow; destination buffer in argument ', J, ' has size ', D, ', but the corresponding specifier may require size ', N], M).
dr_fmt_words(kind(K0, K), M, ' [-Wformat]') :- atomic_list_concat(['passing ''', K0, ''' format string where ''', K, ''' format string is expected'], M).   % the caller's format of the other kind (1.6.110)
dr_fmt_amount(width, 'field width').
dr_fmt_amount(precision, precision).
dr_fmt_field(width, '*', 'field width').
dr_fmt_field(precision, '.*', 'field precision').
dr_pp_warnings_([]).
dr_pp_warnings_([warning(F, L, M, Fl, lex(_))|Ws]) :- !, dr_pp_warnings_([warning(F, L, M, Fl)|Ws]).   % a word of the file's text (1.6.124), where the build lowers not
dr_pp_warnings_([warning(F, L, M, Fl, O)|Ws]) :- ( O = own(Ns0) ; O = pown(Ns0) ), !, dr_inc_again(Ns0, Ns), dr_pp_warnings_([warning(F, L, M, Fl, mnotes(Ns))|Ws]).
dr_pp_warnings_([warning(F, L, M, Fl, mnotes(Ns))|Ws]) :- !, dr_pp_warnings_([warning(F, L, M, Fl)]), ( dr_warn_off(Fl) -> true ; nb_setval('$dr_mnote', Ns), dr_mnote_say, nb_setval('$dr_mnote', none) ), dr_pp_warnings_(Ws).   % ... and its macros' notes (1.6.196)
dr_pp_warnings_([warning(F, L, M, Fl, scratch(N))|Ws]) :- !, nb_setval('$dr_word_at', at(F, L)), ( dr_warn_off(Fl) -> true ; dr_warn_level(Fl, K, Fl1), dr_e_lead(F), dr_place(F, L), write(': '), write(K), write(': '), write(M), write(Fl1), nl, dr_warn_note(ppw(M, Fl, scratch(N)), F, L) ), dr_pp_warnings_(Ws).   % _Pragma's message (1.6.196)
dr_pp_warnings_([warning(F, L, M, Fl, at(_, Nt))|Ws]) :- !, ( Nt == none -> W = warning(F, L, M, Fl) ; W = warning(F, L, M, Fl, Nt) ), dr_pp_warnings_([W|Ws]).   % one of a macro's arguments (1.6.204, pp_warn_note/5)
dr_pp_warnings_([warning(F, L, M, Fl, Nt)|Ws]) :- !, nb_setval('$dr_word_at', at(F, L)), ( dr_warn_off(Fl) -> true ; dr_warn_level(Fl, K, Fl1), dr_place(F, L), write(': '), write(K), write(': '), write(M), write(Fl1), nl, ( Nt = note(NF, NL, NT) -> dr_note_line(NF, NL, [NT]) ; Nt = notes(Nts), forall(member(t(NF, NL, NT), Nts), dr_note_line(NF, NL, [NT])) ) ), dr_pp_warnings_(Ws).   % one with its note (1.6.123)
dr_pp_warnings_([W|Ws]) :- ( W = warning(F, L, _) -> Fl = ' [-W#warnings]' ; W = warning(F, L, _, Fl) ), nb_setval('$dr_word_at', at(F, L)), dr_warn_off(Fl), !, dr_pp_warnings_(Ws).   % turned off by its flag (1.6.119)
dr_pp_warnings_([W|Ws]) :- ( W = warning(F, L, M) -> Fl = ' [-W#warnings]' ; W = warning(F, L, M, Fl) ), dr_warn_level(Fl, K, Fl1),   % clang's flag words (1.6.102), #pragma pack's each with its flag or none (1.6.103, pp_pack_note/2), an error by -Werror (1.6.120)
    dr_e_lead(F), dr_place(F, L), write(': '), write(K), write(': '), write(M), write(Fl1), nl, !, dr_pp_warnings_(Ws).
%% ... -E's words, each of a header led by the #include lines that brought it where the last word was another file's, as clang's
%% (1.6.184, pp_e_chain_note/1)
dr_e_lead(F) :- nb_current('$dr_e_lead', last(F0)), !, ( F0 == F -> true ; dr_included_from(F), nb_setval('$dr_e_lead', last(F)) ).
dr_e_lead(_).
%% ... the note of a call is said where the function takes no argument (1.6.196; clang's DiagnoseAlwaysNonNullPointer): beside a null pointer constant one
%% whose result is a pointer or an integer, as a truth value one whose result is a bool; `f == 0' over `int f(int)' said it, `if (f)' over `_Bool f(void)' not
dr_fn_called(N, K) :- atom(N), ccl_type_of(id(N), T), ccl_resolve_type(T, fn(R0, Ps, _)), ( is_list(Ps) -> forall(member(P, Ps), P = param(base(_, [void]), _)) ; true ), ccl_resolve_type(R0, R),
    ( K == bool -> R = base(_, [B]), memberchk(B, ['_Bool', bool]) ; R = ptr(_, _) ; ccl_is_integer(R) ), !.
%% A NAME THAT NOTHING DECLARES AND THAT A MACRO WRITES IS NOTED AT ITS #define (1.6.196; clang's DiagnosticRenderer): `#define B_OUT
%% (B_IN + 1)' and `static int wv = B_OUT;' said the error at the use alone, in the file and in the program's own header
dr_undeclared_notes(F, L, N) :- ( atom(N), integer(L), L > 0, catch(( dr_tok_file(F, Ts), \+ memberchk(tok(id, N, L), Ts), dr_body_notes(F, L, id, N, Ns) ), _, fail) -> dr_mnote_one(Ns) ; true ).
%% two parameters of one name, the second at its line and the first's in clang's note (1.6.196)
dr_dup_param(F, L, N) :- ( catch(dr_dup_lines(F, L, N, L1, L2), _, fail) -> true ; L1 = L, L2 = L ), dr_error(F, L2, ['redefinition of parameter ''', N, '''']), dr_note_line(F, L1, ['previous declaration is here']).
dr_dup_lines(F, L, N, L1, L2) :- dr_file_tokens(F, Ts), dr_dup_next(Ts, L, N, L1, Rest), dr_dup_next(Rest, L, N, L2, _).
dr_dup_next([tok(id, N0, L0), tok(p, P, _)|Ts], L, N, L1, [tok(p, P, L0)|Ts]) :- N0 == N, integer(L0), L0 >= L, memberchk(P, [',', ')', '[']), !, L1 = L0.
dr_dup_next([_|Ts], L, N, L1, Rest) :- dr_dup_next(Ts, L, N, L1, Rest).
%% whether an error of the lowering has words of its own, clang's, where `not lowered yet: ...' names the form alone (1.6.196; an
%% unused definition of the program's own header, ir_trial_says/1): its words are made and dropped, the counts as they were
dr_error_worded(error(W, Ctx)) :- findall(K-V, ( member(K, ['$dr_errors', '$dr_file_errors', '$dr_fatal_said', '$dr_e_lead', '$dr_ut_said']), nb_current(K, V) ), St),
    ( catch(with_output_to(atom(T0), dr_diag(none, W, Ctx)), _, T0 = '') -> T = T0 ; T = '' ), forall(member(K-V, St), nb_setval(K, V)), T \== '', \+ sub_atom(T, _, _, _, 'not lowered yet').
dr_error(F, L, Ps0) :- ( catch(dr_wr_words(F, L, Ps0, Ps), _, fail) -> true ; Ps = Ps0 ), dr_error_as(F, L, error, Ps).
%% A TYPE AS THE DECLARATION WROTE IT IN C++'S WORDS OF A CONVERSION (1.6.196; clang's TypePrinter prints a type as the program wrote it, its canonical type
%% after `aka' where that is another): `struct Fo f; int *p = f;' is `from 'struct Fo'', `typename C::P p = r;' `to 'typename C::P' (aka 'int *')',
%% `decltype(lam) g = lam; int x = g;' `from 'decltype(lam)' (aka '(lambda at f.cpp:1:25)')', and an enumeration's `S::Dir x;' in S's own body
%% `'S::Dir''. The desugared type has lost the words, so they are found in the file's text: the objects that the site names, by the statement of the
%% error's line, and the last declaration of each name before it. What the text does not show plainly keeps the words as they were
dr_wr_words(F, L, Ps0, Ps) :- atom(F), integer(L), dr_wr_form(Ps0, K, T, S, T1, S1, Ps), ( K == pass ; K == init ), dr_tok_file(F, Ts), \+ dr_wr_site(Ts, L, init, _, _, _), !, ( dr_wr_pass(Ts, L, S, S1) -> true ; S1 = S ), ( catch(dr_wr_parm(Ts, T, T1), _, fail) -> true ; T1 = T ), \+ ( S1 == S, T1 == T ).   % an argument, where the line initializes nothing
dr_wr_words(F, L, Ps0, Ps) :- atom(F), integer(L), dr_wr_form(Ps0, K, T, S, T1, S1, Ps), !, dr_tok_file(F, Ts),
    findall(Rk-r(T1, S1), ( dr_wr_site(Ts, L, K, X, Y, Amp), dr_wr_rank(Ts, L, X, T, Rk1), dr_wr_source_rank(Ts, L, Y, Amp, S, Rk2), findall(z, member(sure, [Rk1, Rk2]), Zs), length(Zs, Rk), dr_wr_of(Ts, L, X, no, T, T1), dr_wr_of(Ts, L, Y, Amp, S, S1) ), Rs0),
    ( memberchk(2-_, Rs0) -> findall(R, member(2-R, Rs0), Rs1) ; findall(R, member(_-R, Rs0), Rs1) ), sort(Rs1, [r(T1, S1)]), \+ ( T1 == T, S1 == S ).   % a site whose two declarations the words name, else the line's one site
dr_wr_words(F, L, ['cannot assign to variable ''', N, ''' with const-qualified type ''', T, ''''], ['cannot assign to variable ''', N, ''' with const-qualified type ''', T1, '''']) :- atom(F), integer(L), dr_tok_file(F, Ts), dr_tup_name(Ts, L, N, T, T1).
dr_wr_words(F, L, ['cannot convert ''', S, ''' to ''', T, ''' without a conversion operator'|R], ['cannot convert ''', S, ''' to ''', T1, ''' without a conversion operator'|R]) :- atom(F), integer(L), !, dr_tok_file(F, Ts), dr_wr_cast(Ts, L, T, T1).
%% a cast through `typename C::D', whose word the reader drops: every cast through the name on the line has it
dr_wr_cast(Ts, L, T, T1) :- findall(Ps, ( append(_, [tok(kw, typename, L0)|R], Ts), L0 == L, dr_wr_fwd(R, Ps, Nx), Nx = [tok(p, X, _)|_], memberchk(X, [')', '>', '(', '{']) ), Cs), Cs = [Ps1|Cs1], last(Ps1, D), Ps1 = [_, _|_],
    (   sub_atom(T, B, _, _, '\' (aka \'') -> forall(member(Ps2, Cs1), last(Ps2, D)), sub_atom(T, 0, B, _, Q), atom_concat('::', D, D1), sub_atom(Q, _, _, 0, D1), \+ sub_atom(Q, 0, _, _, 'typename '), \+ ( append(_, [tok(p, O, L1)|R1], Ts), L1 == L, memberchk(O, ['(', '<']), dr_wr_fwd(R1, Ps3, _), Ps3 = [_, _|_], last(Ps3, D) ), atom_concat('typename ', T, T1)
    ;   Cs1 == [], Ps1 = [P1|_], \+ dr_wr_tparam(Ts, P1), atomic_list_concat(Ps1, '::', Q), char_code(Mk, 1), atomic_list_concat(['typename ', Q, '\' (aka \'', T, Mk], T1) ).
dr_wr_tparam(Ts, P) :- append(_, [tok(p, O, _), tok(kw, K, _), tok(id, P, _), tok(p, N, _)|_], Ts), memberchk(O, ['<', ',']), memberchk(K, [typename, class]), memberchk(N, ['>', ',', '=']), !.
dr_wr_fwd([tok(id, N, _)|R0], [N|Ps], R) :- ( R0 = [tok(p, '::', _)|R1], R1 = [tok(id, _, _)|_] -> dr_wr_fwd(R1, Ps, R) ; Ps = [], R = R0 ).
dr_wr_form(['assigning to \'', T, '\' from incompatible type \'', S, '\''|R], assign, T, S, T1, S1, ['assigning to \'', T1, '\' from incompatible type \'', S1, '\''|R]).
dr_wr_form(['cannot initialize a variable of type \'', T, '\' with an ', C, ' of type \'', S, '\''|R], init, T, S, T1, S1, ['cannot initialize a variable of type \'', T1, '\' with an ', C, ' of type \'', S1, '\''|R]).
dr_wr_form(['no viable conversion from \'', S, '\' to \'', T, '\''|R], init, T, S, T1, S1, ['no viable conversion from \'', S1, '\' to \'', T1, '\''|R]).
dr_wr_form(['cannot initialize return object of type \'', T, '\' with an ', C, ' of type \'', S, '\''|R], return, T, S, T1, S1, ['cannot initialize return object of type \'', T1, '\' with an ', C, ' of type \'', S1, '\''|R]).
dr_wr_form(['no viable conversion from returned value of type \'', S, '\' to function return type \'', T, '\''|R], return, T, S, T1, S1, ['no viable conversion from returned value of type \'', S1, '\' to function return type \'', T1, '\''|R]).
dr_wr_form([H, 'initializing \'', T, '\' with an expression of type \'', S, '\''|R], init, T, S, T1, S1, [H, 'initializing \'', T1, '\' with an expression of type \'', S1, '\''|R]).   % C's
dr_wr_form([H, 'assigning to \'', T, '\' from \'', S, '\''|R], assign, T, S, T1, S1, [H, 'assigning to \'', T1, '\' from \'', S1, '\''|R]).
dr_wr_form([H, 'returning \'', S, '\' from a function with result type \'', T, '\''|R], return, T, S, T1, S1, [H, 'returning \'', S1, '\' from a function with result type \'', T1, '\''|R]).
dr_wr_form(['binding reference of type \'', T, '\' to value of type \'', S, '\' drops \''|R], init, T, S, T1, S1, ['binding reference of type \'', T1, '\' to value of type \'', S1, '\' drops \''|R]).
dr_wr_form(['cannot initialize a parameter of type \'', T, '\' with an ', C, ' of type \'', S, '\''|R], pass, T, S, T1, S1, ['cannot initialize a parameter of type \'', T1, '\' with an ', C, ' of type \'', S1, '\''|R]).
dr_wr_form(['passing \'', S, '\' to parameter of incompatible type \'', T, '\''|R], pass, T, S, T1, S1, ['passing \'', S1, '\' to parameter of incompatible type \'', T1, '\''|R]).
%% a structured binding's name over the tuple protocol, `std::tuple_element<0UL, std::pair<int, int>>::type' (cpp_tuple_named/4), where no later declaration has the name
dr_tup_name(Ts, L, N, S, T1) :- atom(N), findall(L0-(X-S0), ( catch('$cpp_tup_name'(N, L0, X, S0), _, fail), integer(L0), L0 =< L ), Bs), Bs \== [], msort(Bs, Bs1), last(Bs1, LB-(X1-S)), \+ ( dr_wr_last(Ts, L, N, [tok(_, _, L1)|_]), L1 >= LB ),
    ( sub_atom(X1, _, _, 0, S) -> T1 = S ; char_code(Mk, 1), atomic_list_concat([X1, '\' (aka \'', S, Mk], T1) ).
%% each site of the kind on the line: the target's name, or none, and the source's, whose address is taken or not
dr_wr_site(Ts, L, pass, none, Y, Amp) :- !, append(_, [tok(p, O, L0)|R], Ts), L0 == L, memberchk(O, ['(', ',']), dr_wr_source(R, Y0, Amp), Y0 \== none, dr_wr_through(Ts, L, Y0, Y).
dr_wr_site(Ts, L, K, X, Y, Amp) :- append(P, [tok(_, V, L0)|R], Ts), L0 == L, dr_wr_open(K, V, P, X), dr_wr_source(R, Y0, Amp), dr_wr_through(Ts, L, Y0, Y).
%% ... an auto's object by what it was made of, `auto q = p.n;'
dr_wr_through(Ts, L, Y0, Y) :- ( Y0 \== none, dr_wr_last(Ts, L, Y0, [tok(kw, auto, L1)|_]), ( Y0 = m(N) -> true ; N = Y0 ), append(_, [tok(kw, auto, L1), tok(id, N, _), tok(p, '=', _)|R], Ts), dr_wr_chain(R, Y1), Y1 \== Y0 -> dr_wr_through(Ts, L1, Y1, Y) ; Y = Y0 ).
dr_wr_open(return, return, _, none).
dr_wr_open(assign, '=', P, X) :- reverse(P, [tok(id, X0, _)|R]), \+ dr_wr_declared(R), \+ R = [tok(p, ',', _)|_], ( R = [tok(p, Q, _)|_], memberchk(Q, ['.', '->']) -> X = m(X0) ; X = X0 ).
dr_wr_open(init, '=', P, X) :- reverse(P, [tok(id, X, _)|R]), dr_wr_declared(R).
dr_wr_declared([tok(p, P, _)|R]) :- memberchk(P, ['*', '&', '&&']), !, dr_wr_declared(R).
dr_wr_declared([tok(id, _, _)|_]) :- !.
dr_wr_declared([tok(kw, K, _)|_]) :- !, \+ memberchk(K, [return, else, do, case, goto, throw, new, delete, sizeof]).
dr_wr_declared(R) :- once(dr_wr_rev(R, _, _)).
dr_wr_source([tok(p, '&', _)|R], Y, yes) :- dr_wr_chain(R, Y), !.
dr_wr_source([tok(id, Y, _), tok(p, '[', _)|R], Y, yes) :- append(_, [tok(p, ']', _), tok(p, P, _)|_], R), !, memberchk(P, [';', ',']).   % an array's element
dr_wr_source(R, Y, no) :- ( dr_wr_chain(R, Y0) -> Y = Y0 ; Y = none ).
dr_wr_chain([tok(id, X0, _), tok(p, P, _)|R], X) :- ( memberchk(P, ['.', '->']) -> dr_wr_chain(R, X1), ( X1 = m(_) -> X = X1 ; X = m(X1) ) ; memberchk(P, [';', ',', '}', ')']), X = X0 ).   % a member, m(Name), or an object's own name
%% ... a candidate's note, `no known conversion from 'struct Fo' to 'int *' for 1st argument': the argument by the call, the parameter by its declaration
dr_wr_notes(Ns0, F, L, Ns) :- integer(L), L > 0, dr_tok_file(F, Ts), findall(N, ( member(N0, Ns0), ( catch(dr_wr_note(N0, Ts, L, N1), _, fail) -> N = N1 ; N = N0 ) ), Ns).
dr_wr_note(n(P, [W, ' not viable: ', T]), Ts, L, n(P, [W, ' not viable: ', T1])) :- atom(T), atom_concat('no known conversion from \'', R0, T), sub_atom(R0, B, 6, A, '\' to \''), !, sub_atom(R0, 0, B, _, S), sub_atom(R0, _, A, 0, R1), sub_atom(R1, B1, _, A1, '\' for '), !, sub_atom(R1, 0, B1, _, D), sub_atom(R1, _, A1, 0, Z),
    ( dr_wr_pass(Ts, L, S, S1) -> true ; S1 = S ), ( ( P = in(C, L1), sub_atom(W, 0, _, _, 'candidate constructor') -> dr_class_plain(C, N1), P1 = fn(N1, L1) ; P1 = P ), catch(dr_wr_param(P1, Ts, Z, D, D1), _, fail) -> true ; D1 = D ), \+ ( S1 == S, D1 == D ),
    atomic_list_concat(['no known conversion from \'', S1, '\' to \'', D1, '\' for ', Z], T2), dr_aka_close(T2, T1).
%% an argument's type: the arguments of the line whose declarations the words name, else its one argument, declared by a decltype or a typeof
dr_wr_pass(Ts, L, S, S1) :- findall(Rk-S2, ( dr_wr_site(Ts, L, pass, none, Y, Amp), dr_wr_source_rank(Ts, L, Y, Amp, S, Rk), dr_wr_of(Ts, L, Y, Amp, S, S2) ), Ss),
    ( memberchk(sure-_, Ss) -> findall(S2, member(sure-S2, Ss), Ss1), sort(Ss1, [S1]) ; Ss = [open-S1], dr_wr_site(Ts, L, pass, none, Y, no), dr_wr_last(Ts, L, Y, R), once(dr_wr_rev(R, _, w(spelled(_, none), _))) ), !.
%% ... and its parameter's, by the function that the error's note names
dr_wr_parm(Ts, D, D1) :- nb_current('$dr_wr_place', P), ( P = fn(N, L) -> true ; P = in(_, L), N = _ ), append(_, [tok(id, N, L), tok(p, '(', _)|R], Ts), dr_param_segs(R, 0, [], [], Segs),
    findall(X, ( member(Seg, Segs), dr_wr_param_fit(Seg, D, X) ), Xs), sort(Xs, [D1]), !.
dr_wr_param(P, Ts, Z, D, D1) :- ( P = fn(N, L) -> true ; P = in(_, L) ), nth0(I, ['1st', '2nd', '3rd', '4th', '5th', '6th'], O), atom_concat(O, ' argument', Oa), sub_atom(Z, 0, _, _, Oa), !,
    findall(X, ( append(_, [tok(id, N, L), tok(p, '(', _)|R], Ts), dr_param_segs(R, 0, [], [], Segs), nth0(I, Segs, Seg), dr_wr_param_fit(Seg, D, X) ), Xs), sort(Xs, [D1]).
dr_wr_param_fit(Seg0, D, D1) :- ( append(Seg, [tok(p, '=', _)|_], Seg0) -> true ; Seg = Seg0 ), ( append(Bf, [tok(id, _, _)], Seg), dr_param_typed(Bf) -> true ; Bf = Seg ), reverse(Bf, Rv), once(dr_wr_rev(Rv, Dc, W)), dr_wr_fit(W, Dc, no, D, D1).
%% whether the target's declaration is that of the words' type: a builtin one's text, a class's or an enumeration's name in it; one of another builtin type is not
dr_wr_rank(_, _, none, _, sure) :- !.
dr_wr_rank(Ts, L, X, T, Rk) :- ( dr_wr_last(Ts, L, X, R) -> true ; R = [] ), \+ R = [tok(kw, auto, _)|_],
    ( dr_wr_builtin(R, '', B) -> B == T, Rk = sure ; once(dr_wr_rev(R, _, w(W, _))), ( W = elab(_, N) ; W = path(_, N) ), dr_wr_named(T, N, _, _) -> Rk = sure ; once(dr_wr_rev(R, D9, w(W9, _))), W9 = spelled(Tx, _), dr_wr_member_type(Tx, C) -> ( D9 = ['*'|_] -> atom_concat(C, ' *', C1) ; C1 = C ), ( T == C1 -> true ; sub_atom(T, _, _, 0, C1), sub_atom(T, _, _, _, aka) ), Rk = sure ; Rk = open ).
%% ... `typename C::P', what the class's member type is: the words' type or none of theirs (1.6.214)
dr_wr_member_type(Tx, S) :- atom_concat('typename ', Q, Tx), atomic_list_concat(Ps, '::', Q), append(Path, [N], Ps), Path \== [], catch(cpp_type(base([], [typedef(scoped(Path, N))]), T), _, fail), catch(ccl_resolve_type(T, T1), _, fail), ir_type_text(T1, S), !.
dr_wr_source_rank(_, _, none, _, _, open) :- !.
dr_wr_source_rank(Ts, L, Y, no, S, Rk) :- catch('$cpp_tup_name'(Y, _, _, _), _, fail), dr_tup_name(Ts, L, Y, _, _), !, dr_tup_name(Ts, L, Y, S, _), Rk = sure.
dr_wr_source_rank(Ts, L, Y, yes, S, Rk) :- !, ( dr_wr_last(Ts, L, Y, R), once(dr_wr_rev(R, _, w(elab(_, N), _))) -> dr_wr_named(S, N, _, _), Rk = sure ; Rk = open ).
dr_wr_source_rank(Ts, L, Y, no, S, Rk) :- dr_wr_last(Ts, L, Y, R), once(dr_wr_rev(R, _, w(elab(_, N), _))), !, dr_wr_named(S, N, _, _), Rk = sure.   % one of another class is not the words' source
dr_wr_source_rank(Ts, L, Y, no, S, Rk) :- dr_wr_rank(Ts, L, Y, S, Rk).
dr_wr_builtin([tok(p, '*', _)|R], Sf, B) :- !, atom_concat('*', Sf, Sf1), dr_wr_builtin(R, Sf1, B).
dr_wr_builtin([tok(kw, K, _)|R], Sf, B) :- memberchk(K, [int, char, bool, double, float]), \+ ( R = [tok(kw, K2, _)|_], \+ memberchk(K2, [static, constexpr, extern, inline]) ), ( Sf == '' -> B = K ; atomic_list_concat([K, ' ', Sf], B) ).
%% the tokens before the name at its last declaration, the last first
dr_wr_last(Ts, L, X0, R) :- ( X0 = m(X) -> In = yes ; X = X0, In = no ), findall(R0, ( append(P, [tok(id, X, L0), tok(p, N, _)|_], Ts), integer(L0), L0 =< L, memberchk(N, [';', '=', ',', ')', '{', '[', '(', ':']), reverse(P, R0), dr_wr_declared(R0), ( dr_wr_in_class(R0, 0) -> In == yes ; In == no ) ), Rs), last(Rs, R).
%% whether the declaration stands in a class's body: the brace that it is in opens one
dr_wr_in_class([tok(p, P, _)|R], D) :- memberchk(P, ['{', '}', '(', ')']), !, ( memberchk(P, ['}', ')']) -> D1 is D + 1, dr_wr_in_class(R, D1) ; D > 0 -> D1 is D - 1, dr_wr_in_class(R, D1) ; P == '{', dr_wr_class_head(R) ).
dr_wr_in_class([_|R], D) :- dr_wr_in_class(R, D).
dr_wr_class_head([tok(kw, K, _)|_]) :- memberchk(K, [struct, class, union]), !.
dr_wr_class_head([tok(_, V, _)|R]) :- \+ memberchk(V, [';', '{', '}', ')']), dr_wr_class_head(R).
dr_wr_of(_, _, none, _, T, T) :- !.
dr_wr_of(Ts, L, X, no, T, T1) :- dr_tup_name(Ts, L, X, T, T2), !, T1 = T2.
dr_wr_of(Ts, L, X, Amp, T, T1) :- ( dr_wr_last(Ts, L, X, R), once(dr_wr_rev(R, D, W)), dr_wr_fit(W, D, Amp, T, T2) -> T1 = T2 ; T1 = T ).
%% ... read back: its pointers and references, then the type, elab(Text, Tag), path(Text, Last) or spelled(Text), and whether a const stands before it
dr_wr_rev([tok(p, P, _)|R], [P|D], W) :- memberchk(P, ['*', '&', '&&']), !, dr_wr_rev(R, D, W).
dr_wr_rev([tok(p, ',', _)|R], [], W) :- !, dr_wr_first(R, W).
dr_wr_rev([tok(p, '}', _)|R], [], w(elab(W, N), CV)) :- !, dr_wr_open_of(R, '{', '}', 0, [], _, R1), append(H, [tok(kw, K, _)|R2], R1), memberchk(K, [struct, class, union, enum]), !,
    \+ ( member(tok(p, P, _), H), memberchk(P, [';', '{', '}', '(']) ), last(H, tok(id, N, _)), dr_wr_start(R2, CV), atomic_list_concat([K, ' ', N], W).
dr_wr_rev([tok(p, ')', _)|R], [], w(spelled(W, none), CV)) :- !, dr_wr_open_of(R, '(', ')', 0, [], In, [tok(_, K, _)|R2]), ( K == decltype -> Pre = 'decltype(' ; memberchk(K, [typeof, '__typeof__', '__typeof']), Pre = 'typeof (' ),
    dr_wr_start(R2, CV), ( In = [tok(id, ES, _)] -> true ; phrase(ccl_cond_expr(E), In, []), ccl_spell_operand(E, ES) ), atomic_list_concat([Pre, ES, ')'], W).
dr_wr_rev(R, [], w(W, CV)) :- dr_wr_path(R, Ps, R1), atomic_list_concat(Ps, '::', N), last(Ps, N1),
    (   R1 = [tok(kw, K, _)|R2], memberchk(K, [struct, class, union, enum]) -> atomic_list_concat([K, ' ', N], E), W = elab(E, N1)
    ;   R1 = [tok(kw, typename, _)|R2] -> Ps = [P1|Ps1], ( dr_wr_rparam(R2, P1) -> dr_wr_bound(P1, B1), atomic_list_concat([B1|Ps1], '::', N2) ; N2 = N ), atom_concat('typename ', N2, E), W = spelled(E, N1)   % a template's parameter is the instance's argument there, by the instance that the error stands in (1.6.214)
    ;   R2 = R1, W = path(N, N1) ), dr_wr_start(R2, CV).
%% a template's parameter by the tokens before it, the last first, and what the instance of the error binds to it
dr_wr_rparam(R, P) :- append(_, [X, tok(id, P, _), tok(kw, K, _), tok(p, O, _)|_], R), \+ X = tok(p, '::', _), memberchk(K, [typename, class]), memberchk(O, ['<', ',']), !.
dr_wr_bound(P, S) :- nb_current('$dr_err_inst', Name), ( catch('$cpp_inst_bad'(Name, _, _, B, _), _, fail) -> true ; catch('$cpp_fninst'(Name, _, _, B, _, _, _), _, fail) ), memberchk(P-T, B), ir_type_text(T, S), !.
%% a later declarator's, `struct Fo a, b;': the first's type
dr_wr_first([tok(id, _, _)|R], W) :- once(dr_wr_rev(R, _, W)), !.
dr_wr_first([tok(_, V, _)|R], W) :- \+ memberchk(V, [';', '{', '(']), dr_wr_first(R, W).
dr_wr_open_of([tok(p, O, _)|R], O, _, 0, In, In, R) :- !.
dr_wr_open_of([T|R], O, C, D, Ac, In, R1) :- ( T = tok(p, C, _) -> D1 is D + 1 ; T = tok(p, O, _) -> D1 is D - 1 ; D1 = D ), dr_wr_open_of(R, O, C, D1, [T|Ac], In, R1).
dr_wr_path([tok(id, N, _)|R], Ps, R1) :- dr_wr_path_(R, [N], Ps, R1).
dr_wr_path_([tok(p, '::', _), tok(id, M, _)|R], Ac, Ps, R1) :- !, dr_wr_path_(R, [M|Ac], Ps, R1).
dr_wr_path_(R, Ps, Ps, R) :- \+ R = [tok(p, '::', _)|_].
dr_wr_start([], no).
dr_wr_start([tok(p, P, _)|_], no) :- memberchk(P, [';', '{', '}', '(', ',', ':', '>', ')']), !.
dr_wr_start([tok(kw, K, _)|R], CV) :- ( memberchk(K, [static, constexpr, extern, inline, mutable, register, thread_local]) -> dr_wr_start(R, CV) ; memberchk(K, [const, volatile]), dr_wr_start(R, _), CV = yes ).
%% the words T with the written type in the class's or the enumeration's place, or before its canonical type
dr_wr_fit(w(W, CV), D, Amp, T, T1) :- ( W = elab(Tx, N) ; W = path(Tx, N) ; W = spelled(Tx, N) ), !, \+ sub_atom(T, 0, _, _, Tx),
    (   N \== none, \+ sub_atom(T, _, _, _, 'aka'), dr_wr_named(T, N, Pre, Suf) -> atomic_list_concat([Pre, Tx, Suf], T1)
    ;   W \= elab(_, _), \+ W = path(N, N), ( D == [] -> Tx1 = Tx ; W = spelled(_, _), D = ['*'], atom_concat(Tx, ' *', Tx1) ), Amp == no, CV == no, ( sub_atom(T, B, _, A, '\' (aka \'') -> B >= 0, sub_atom(T, _, A, 0, C) ; char_code(Mk, 1), atom_concat(T, Mk, C) ), atomic_list_concat([Tx1, '\' (aka \'', C], T1) ).   % the driver closes it at the mark (dr_aka_close/2)
%% the class N's name in the words, `const Go::In *': what stands before its scopes and what after it
dr_wr_named(T, N, Pre, Suf) :- sub_atom(T, B, Ln, A, N), sub_atom(T, 0, B, _, P0), sub_atom(T, _, A, 0, Suf), Ln > 0, ( A =:= 0 -> true ; sub_atom(Suf, 0, 1, _, C), memberchk(C, [' ', '[', '*', '&']) ),
    ( P0 == '' -> Pre = '' ; atom_concat(_, ' ', P0) -> Pre = P0 ; atom_concat(_, '::', P0), ( findall(I, sub_atom(P0, I, 1, _, ' '), Is), last(Is, I1) -> I2 is I1 + 1, sub_atom(P0, 0, I2, _, Pre) ; Pre = '' ) ),
    \+ ( member(K, ['struct ', 'class ', 'union ', 'typename ']), atom_concat(_, K, Pre) ), !.
%% A PLACE AS #line GIVES IT (1.6.161; C17 6.10.4, clang's presumed location): a diagnostic's file and line are those that
%% the last `#line N "F"' or GNU linemarker `# N "F"' above the line gives -- `orig.c:40' for the second line after
%% `#line 40 "orig.c"', where it said `ln.c:2' (ccl_presumed/4). The preprocessor keeps each mapping from its line on ('$pp_linesegs',
%% pp_do_line/3), and a file that holds one is kept in no store (ccl_kb_remember/3), so that each build reads it; a line of
%% no place, 0, is the file alone. `__FILE__' and `__LINE__' followed #line before; the tree's lines are the file's own
dr_place(F, 0) :- nb_current('$ccl_preincludes', [_|_]), catch(pp_pre_top(T), _, fail), atom(F), catch(absolute_file_name(F, A), _, fail), A == T, !, write('<built-in>:1').   % -include's line (1.6.177)
dr_place(_, C) :- ccl_line_plain(C, F, L), !, dr_place(F, L).   % a line that carries its file (1.6.196)
dr_place(F, L) :- ( integer(L), L > 0 -> ( ccl_presumed(F, L, PF, PL) -> true ; PF = F, PL = L ), dr_pre_display(PF, DF), write(DF), write(':'), write(PL) ; dr_pre_display(F, DF), write(DF) ).
dr_pre_display(F, D) :- nb_current('$ccl_pre_display', Ds), atom(F), memberchk(F-D0, Ds), !, D = D0.   % -include's and -imacros's file by `./' and the name that the command gave (1.6.180)
dr_pre_display(F, F).
%% A WARNING TURNED OFF BY `-Wno-NAME' (1.6.119), as clang turns it off: NAME its flag, a group above the flag in clang's tree
%% (library/ccl_wgroups.pl, loaded at a run's first -W flag) or `everything', and `-WNAME' over it on again, the last of the
%% flags over it deciding; `-Wno-unused-value -Wunused-comparison' says the comparisons' words alone. A WARNING MADE AN ERROR
%% (1.6.120), as clang makes it (Warnings.cpp's ProcessWarningOptions, DiagnosticsEngine::setSeverity, getDiagnosticSeverity):
%% `-Werror=NAME' over it makes it an error, and on where it was off; `-Wno-error=NAME' makes an error a warning again and keeps
%% it one under `-Werror'; `-WNAME' after `-Werror=NAME' keeps the error; `-Werror' and `-Wno-error' make every warning that no
%% `-Wno-error=NAME' kept one an error and not, the last deciding. The error's words are the warning's, `error:' and
%% `[-Werror,-WNAME]', and the file's output is not written (dr_c/5); -w says none, as before
dr_warn_off(err(Fl)) :- !, dr_err_state(Fl, off).
dr_warn_off(Fl) :- dr_warn_state_fl(Fl, off).
dr_warn_state_fl(hard(Fl), St) :- !, ( nb_current('$dr_wacts', As0) -> true ; As0 = [] ), dr_diag_acts(As0, As), ( As = [_|_] -> atom_concat(' [-W', R, Fl), atom_concat(N, ']', R), foldl(dr_wact(N), As, s(error, false, false), s(Sv, _, _)), ( Sv == ignored -> St = off ; St = Sv ) ; St = error ).   % a word that is an error by default (1.6.196): off by -Wno-NAME, a warning by -Wno-error=NAME alone
dr_warn_state_fl(Fl, St) :- ( nb_current('$dr_wacts', As0) -> true ; As0 = [] ), dr_diag_acts(As0, As), As = [_|_], atom(Fl), ( Fl == '' -> N = '$none' ; atom_concat(' [-W', R, Fl), atom_concat(N, ']', R) ), dr_warn_state(N, As, St).
%% A WORD'S STATE IS THE PRAGMAS' BEFORE ITS PLACE AFTER THE COMMAND LINE'S FLAGS (1.6.196; clang's DiagStateMap, looked up at the
%% diagnostic's location): `push' and `pop' keep and take back what stands between (pp_diag_pragma/2)
dr_diag_acts(As0, As) :- nb_current('$pp_diags', Ds), Ds \== [], nb_current('$dr_word_at', at(P, L)), integer(L), nb_current('$pp_skipped_of', F), catch(dr_pos_key(F, P, L, K), _, fail), !,
    reverse(Ds, Ds1), findall(KD-X, ( member(d(Q, LD, X), Ds1), dr_pos_key(F, Q, LD, KD), \+ dr_key_less(K, KD) ), KXs), dr_diag_line(KXs, K, 0, Xs), dr_diag_run(Xs, [], [], Rs), reverse(Rs, As1), append(As0, As1, As).
dr_diag_acts(As, As).
%% ... on the word's own line, up to the `pop' of a `push' that the line holds: `QUIET_BEGIN signed char c = 300; QUIET_END'
dr_diag_line([], _, _, []).
dr_diag_line([KD-X|KXs], K, N, Xs) :- ( KD \== K -> Xs = [X|Xs1], dr_diag_line(KXs, K, N, Xs1) ; X == pop, N > 0 -> Xs = [] ; ( X == push -> N1 is N + 1 ; N1 = N ), Xs = [X|Xs1], dr_diag_line(KXs, K, N1, Xs1) ).
dr_diag_run([], Cur, _, Cur).
dr_diag_run([push|Xs], Cur, St, As) :- !, dr_diag_run(Xs, Cur, [Cur|St], As).
dr_diag_run([pop|Xs], _, [Cur|St], As) :- !, dr_diag_run(Xs, Cur, St, As).
dr_diag_run([set(K, G)|Xs], Cur, St, As) :- !, dr_diag_run(Xs, [pragma(G, K)|Cur], St, As).
dr_diag_run([_|Xs], Cur, St, As) :- dr_diag_run(Xs, Cur, St, As).
dr_warn_state(N, St) :- nb_getval('$dr_wacts', As), dr_warn_state(N, As, St).
dr_warn_state(N, As, St) :- foldl(dr_wact(N), As, s(warning, false, false), s(Sv, NoWE, Gl)),
    ( Sv == fatal -> St = fatal ; Sv == ignored -> St = off ; Sv == error -> St = error ; Gl == true, NoWE == false -> St = error ; St = warning ).
dr_wact(N, sev(G, P), s(Sv0, W, Gl), s(Sv, W, Gl)) :- dr_wcovers(N, G), !, ( P == off -> Sv = ignored ; Sv0 == error -> Sv = error ; Sv = warning ).
dr_wact(_, all(P), s(Sv0, W, Gl), s(Sv, W, Gl)) :- !, ( P == off -> Sv = ignored ; Sv0 == error -> Sv = error ; Sv = warning ).
dr_wact(N, werror(G, on), s(_, W, Gl), s(error, W, Gl)) :- dr_wcovers(N, G), !.
dr_wact(N, werror(G, off), s(Sv0, _, Gl), s(Sv, true, Gl)) :- dr_wcovers(N, G), !, ( Sv0 == error -> Sv = warning ; Sv = Sv0 ).
dr_wact(_, werror_all(P), s(Sv, W, _), s(Sv, W, Gl)) :- !, ( P == on -> Gl = true ; Gl = false ).
dr_wact(N, pragma(G, K), s(_, W0, Gl), s(K, W, Gl)) :- ( G == everything -> true ; dr_wcovers(N, G) ), !, ( K == warning -> W = true ; W = W0 ).   % ... a pragma's `warning' keeps the word one under -Werror
dr_wact(_, _, S, S).
dr_wcovers(N, G) :- ( G == N -> true ; dr_wgroup_above(N, G) ).
dr_wgroup_above(N, G) :- catch(ccl_wparent(N, P), _, fail), ( P == G -> true ; dr_wgroup_above(P, G) ), !.
%% ... a warning's level and its flag's words: an error counted, its file left with no output (1.6.120)
dr_warn_level(error, K, '') :- !, dr_stop_check, ( dr_fatal_errors -> K = 'fatal error', nb_setval('$dr_fatal_said', yes) ; K = error, dr_error_count ),   % an error that the file's tokens tell (1.6.169, dr_uattr_arg_words/6)
    nb_getval('$dr_errors', N), N1 is N + 1, nb_setval('$dr_errors', N1), nb_getval('$dr_werrors', E), E1 is E + 1, nb_setval('$dr_werrors', E1).
dr_warn_level(err(Fl), K, Fl1) :- !, ( dr_err_state(Fl, error) -> dr_warn_level(error, K, _) ; dr_warn_level(Fl, K, _) ), Fl1 = Fl.   % a warning that is an error by default (1.6.196), its flag's words as they stand under -Werror too
dr_warn_level(hard(Fl), K, Fl) :- !, ( dr_warn_state_fl(hard(Fl), error) -> dr_warn_level(error, K, _) ; dr_warn_level(Fl, K, _) ).
dr_warn_level(Fl, 'fatal error', Fl) :- dr_warn_state_fl(Fl, fatal), !, dr_stop_check, nb_setval('$dr_fatal_said', yes),   % `#pragma clang diagnostic fatal' (1.6.196)
    nb_getval('$dr_errors', N), N1 is N + 1, nb_setval('$dr_errors', N1), nb_getval('$dr_werrors', E), E1 is E + 1, nb_setval('$dr_werrors', E1).
dr_warn_level(Fl, K, Fl1) :- dr_stop_check, dr_warn_state_fl(Fl, error), !,
    (   dr_fatal_errors -> K = 'fatal error', Fl1 = Fl, nb_setval('$dr_fatal_said', yes)   % the first error of a file under -Wfatal-errors, its flag as a warning's
    ;   K = error, ( Fl == '' -> Fl1 = ' [-Werror]' ; atom_concat(' [-W', R, Fl), atom_concat(' [-Werror,-W', R, Fl1) ), dr_error_count ),
    nb_getval('$dr_errors', N), N1 is N + 1, nb_setval('$dr_errors', N1), nb_getval('$dr_werrors', E), E1 is E + 1, nb_setval('$dr_werrors', E1).
dr_warn_level(Fl, warning, Fl).
%% CLANG STOPS AT ITS TWENTIETH ERROR (1.6.167; clang's driver gives -ferror-limit 19): a file's nineteen first errors are said,
%% a warning that -Werror made one among them, and the twentieth is `fatal error: too many errors emitted, stopping now
%% [-ferror-limit=]' with no place, after which the file says no word more (dr_too_many_errors, caught at the file's step,
%% dr_input/5). Under -Werror every warning of a file was said. `-ferror-limit=N' IS CLANG'S (1.6.169): N errors are said and
%% the next is the fatal one, 0 says them all; the flag was accepted and did nothing
dr_error_count :- ( nb_current('$dr_file_errors', N) -> true ; N = 0 ),
    (   ( nb_current('$dr_error_limit', Lim) -> true ; Lim = 19 ), Lim > 0, N >= Lim -> nb_getval('$dr_errors', E), E1 is E + 1, nb_setval('$dr_errors', E1), throw(dr_too_many_errors)   % the line is the file's step's: a word in the making is dropped with what holds it
    ;   N1 is N + 1, nb_setval('$dr_file_errors', N1) ).
%% -Wfatal-errors (1.6.167; clang's DiagnosticsEngine, ErrorsAsFatal): a file's first error is `fatal error', a warning that
%% -Werror made one with its flag as a warning's, `[-Wduplicate-decl-specifier]', and the notes that the printer of that word
%% writes follow it; the next word of any kind is not said and the file stops (dr_stop_check/0, dr_stop_quiet, caught at the
%% file's step), the next file built. -Wno-fatal-errors after it takes it back. It was accepted and did nothing
dr_fatal_errors :- nb_current('$dr_wacts', As), findall(P, member(fatal(P), As), Ps), Ps \== [], last(Ps, on).
dr_stop_check :- ( nb_current('$dr_fatal_said', yes) -> throw(dr_stop_quiet) ; true ).
dr_stop_marker(E) :- ( E == dr_too_many_errors ; E == dr_stop_quiet ), !.
%% ... AND THE GROUPS THAT CLANG KEEPS OFF UNTIL A FLAG TURNS THEM ON (1.6.214; library/ccl_wextra.pl, whose rules C has): loaded where one of
%% them is on, by -Wall, -Wextra, -Weverything or its own name
dr_wextra :- nb_setval('$wx_memo', []), nb_setval('$ccl_unused_at', []), nb_setval('$dr_wextra', no), nb_getval('$dr_wacts', As),
    ( As \== [], ensure_loaded(library(ccl_wextra)), wx_groups(Gs), member(G, Gs), wx_on(G) -> nb_setval('$dr_wextra', yes) ; true ).
%% THE -W FLAGS AS CLANG READS THEM (1.6.120, Warnings.cpp): `format=0' is `no-format'; `no-' turns off; `system-headers' and
%% `everything' are no group's; `error' alone, `error=' and `error=NAME' (`-Werror-implicit-function-declaration' GCC's old
%% spelling) set the errors, another `error...' is clang's unknown specifier, and `fatal-errors' likewise; any other name is a
%% group's, and one that no group of clang's has, or whose group holds remarks alone, is said at each input's start,
%% `unknown warning option '-Wfoo'', with clang's nearest name where one is nearest (dr_wnearest/2); `-Wno-error=NAME' is said
%% as `-Werror=NAME', as clang says it
dr_wflags([], [], []).
dr_wflags([Raw|Os], As, Us) :- ( Raw == 'format=0' -> O = 'no-format' ; O = Raw ), ( atom_concat('no-', G, O) -> P = off ; G = O, P = on ),
    dr_wflag(G, P, Raw, As0, Us0), dr_wflags(Os, As1, Us1), append(As0, As1, As), append(Us0, Us1, Us).
dr_wflag('system-headers', _, _, [], []) :- !.
dr_wflag(everything, P, _, [all(P)], []) :- !.
dr_wflag(G, P, Raw, As, Us) :- atom_concat(error, R, G), !,
    (   ( R == '' ; R == '=' ) -> As = [werror_all(P)], Us = []
    ;   atom_concat('=', S, R) -> As = [werror(S, P)], dr_wknown_or(S, '-Werror=', Us)
    ;   R == '-implicit-function-declaration' -> As = [werror('implicit-function-declaration', P)], Us = []
    ;   As = [], atom_concat('-W', Raw, Fl), Us = [spec('-Werror', Fl)] ).
dr_wflag(G, P, Raw, As, Us) :- atom_concat('fatal-errors', R, G), !,
    (   R == '' -> As = [fatal(P)], Us = []   % -Wfatal-errors and -Wno-fatal-errors, the last of them (1.6.167, dr_fatal_errors/0)
    ;   sub_atom(R, 0, 1, _, C), memberchk(C, ['=', '-']), sub_atom(R, 1, _, 0, S), S \== '' -> As = [], dr_wknown_or(S, '-Wfatal-errors=', Us)
    ;   As = [], atom_concat('-W', Raw, Fl), Us = [spec('-Wfatal-errors', Fl)] ).
dr_wflag(G, P, _, [sev(G, P)], Us) :- ( P == on -> Pre = '-W' ; Pre = '-Wno-' ), dr_wknown_or(G, Pre, Us).
dr_wknown_or(G, _, []) :- catch(ccl_wgroup(G, K), _, fail), K \== remark, !.
dr_wknown_or(G, Pre, [unknown(Pre, G, B)]) :- ( dr_wnearest(G, B0) -> B = B0 ; B = none ).
%% ... clang's nearest name (DiagnosticIDs::getNearestOption): of the groups that hold a warning, the one whose edit distance
%% to the name is least and no more than the name's length, where no other group is as near
dr_wnearest(G, B) :- atom_codes(G, Gs), length(Gs, Len),
    findall(D-N, ( ccl_wgroup(N, warn), atom_length(N, LN), abs(LN - Len) =< Len, atom_codes(N, Ns), dr_edit_distance(Ns, Gs, D), D =< Len ), Ds0),
    keysort(Ds0, [D0-B|Rest]), \+ Rest = [D0-_|_].
dr_edit_distance(As, Bs, D) :- length(Bs, NB), numlist(0, NB, Row0), foldl(dr_ed_row(Bs), As, Row0-0, Row-_), last(Row, D).
dr_ed_row(Bs, A, [Diag|Ups]-I0, [I|Cells]-I) :- I is I0 + 1, dr_ed_cells(Bs, Ups, Diag, I, A, Cells).
dr_ed_cells([], [], _, _, _, []).
dr_ed_cells([B|Bs], [Up|Ups], Diag, Left, A, [C|Cs]) :- ( A == B -> S = 0 ; S = 1 ), C is min(min(Up + 1, Left + 1), Diag + S), dr_ed_cells(Bs, Ups, Up, C, A, Cs).
%% ... the flags that name no group, said at each input's start before its words, as clang's each compile says them, by the
%% state of -Wunknown-warning-option that all the flags leave; -w says none
dr_wunknown_say :- ( nb_current('$dr_wunknown', [_|_]), \+ nb_current('$dr_no_warnings', yes), \+ dr_warn_state('unknown-warning-option', off) -> nb_getval('$dr_wunknown', Us), forall(member(U, Us), dr_wunknown_line(U)) ; true ).
dr_wunknown_line(unknown(Pre, G, B)) :- dr_warn_level(' [-Wunknown-warning-option]', K, Fl1), write(K), write(': unknown warning option '''), write(Pre), write(G), write(''''),
    ( B == none -> true ; write('; did you mean '''), write(Pre), write(B), write('''?') ), write(Fl1), nl.
dr_wunknown_line(spec(Opt, Fl)) :- dr_warn_level(' [-Wunknown-warning-option]', K, Fl1), write(K), write(': unknown '), write(Opt), write(' warning specifier: '''), write(Fl), write(''''), write(Fl1), nl.
%% ... and a fatal one, after which the build goes no further, in clang's words (1.6.22): `fatal error: 'nope.h' file not found'
dr_fatal(F, L, Parts) :- dr_error_as(F, L, 'fatal error', Parts).
dr_error_as(_, _, _, Parts) :- nb_current('$dr_dry', yes), !, throw(dr_dry(Parts)).   % the words of an error asked, not said (1.6.196, dr_dry/2)
dr_error_as(F0, C, K, Parts) :- nb_current('$dr_dry', collect), !, ( ccl_line_plain(C, F, L) -> true ; F = F0, L = C ), nb_getval('$dr_collected', Ws), nb_setval('$dr_collected', [err(F, L, K, Parts)|Ws]), dr_inst_err_say(F0).
dr_error_as(F0, C, K0, Parts) :- ( ccl_line_plain(C, F, L) -> true ; F = F0, L = C ), dr_scans_before(F, L), dr_stop_check, dr_error_count, ( dr_fatal_errors -> K = 'fatal error', nb_setval('$dr_fatal_said', yes) ; K = K0 ),
    nb_getval('$dr_errors', N), N1 is N + 1, nb_setval('$dr_errors', N1),
    ( nb_current('$dr_err_last', F1), F1 == F, \+ nb_current('$dr_chain_owed', F) -> true ; dr_included_from(F) ),   % ... the includes of its header not again after a word there (1.6.196)
    dr_place(F, L), write(': '), write(K), write(': '), dr_parts_text(Parts, M0), dr_bool_named(F, error, L, M0, M), write(M), nl,
    ( L > 0 -> dr_note_expansion(F, L, M) ; true ),
    dr_inst_err_say(F), dr_why_stop(F, L, Parts).
%% THE NOTES OF WHAT ASKED AN INSTANCE WHOSE BODY HAS AN ERROR (1.6.214; Sema::PrintInstantiationStack), under the error and before its own notes: `in
%% instantiation of function template specialization 'f<C>' requested here' at the call's line, and each instance whose body asked it
dr_inst_of(not_lowered(W), Wh) :- ccl_lang(cpp), \+ nb_current('$dr_dry', yes), ( nonvar(Wh), Wh = where(Name, _), atom(Name), catch('$cpp_inst_at'(Name, _, _), _, fail) -> true ; catch('$cpp_inst_err'(W0-L0, Name), _, fail), W0 =@= W, ( Wh = where(_, line(L)), integer(L), integer(L0) -> L == L0 ; true ) ), !, nb_setval('$dr_err_inst', Name), catch(ir_inst_chain(Name, 8, Ns), _, Ns = []), nb_setval('$dr_err_chain', Ns).
dr_inst_err_say(F0) :- ( nb_current('$dr_err_chain', Ns), Ns \== [] -> nb_setval('$dr_err_chain', []), nb_setval('$dr_inst', [Ns]), dr_inst_say(F0), nb_setval('$dr_inst', []) ; nb_current('$dr_inst', [_|_]) -> true ; nb_setval('$dr_inst_last', []) ), nb_setval('$dr_err_inst', none).
%% AN ERROR IN A HEADER IS LED BY THE INCLUDES THAT BROUGHT IT, AS CLANG LEADS IT (1.6.37): `In file included from
%% main.c:1:', the outermost first, a line for each header between -- the chain of each header of the unit, noted after
%% the read (dr_note_includes/2) from the AST's include nodes, each at the line of its #include in the file that holds it
dr_note_includes(F, unit(Is)) :- !, findall(P-Ch, dr_include_chain(Is, F, [], P, Ch), Cs0),
    ( nb_current('$pp_entered_own', En), nb_current('$pp_skipped_of', F0), F0 == F -> reverse(En, En1), findall(P-Ch, ( member(P-Ch0, En1), findall(X-L, ( member(X-L0, Ch0), ( ccl_line_plain(L0, _, L) -> true ; L = L0 ) ), Ch1), reverse(Ch1, Ch) ), Es) ; Es = [] ),
    append(Es, Cs0, Cs1), list_to_set(Cs1, Cs), nb_setval('$dr_inc_chains', Cs).   % the program's own headers as the run entered them, the first time first (1.6.196)
dr_note_includes(_, _) :- nb_setval('$dr_inc_chains', []).
dr_include_chain(Is, Cur, Up, P, Ch) :- dr_include_item(Is, include(L, _, file(Q, _, U))), atom(Q),
    Up1 = [Cur-L|Up], ( P = Q, reverse(Up1, Ch) ; ( U = unit(Js) ; U = partial(unit(Js), _, _) ), dr_include_chain(Js, Q, Up1, P, Ch) ).
%% ... an #include in an `extern "C"' block or in a namespace's braces among them (1.6.42), as clang++ names its chain
dr_include_item(Is, I) :- member(I0, Is), ( I0 = include(_, _, _) -> I = I0 ; ( I0 = extern_c(_, Js) ; I0 = namespace(_, _, Js) ), is_list(Js) -> dr_include_item(Js, I) ).
dr_included_from(F) :- atom(F), nb_current('$ccl_lfiles', Ls), memberchk(lf(F, _, _, Top), Ls), Top > 0, \+ ( nb_current('$dr_inc_chains', Cs0), memberchk(F-_, Cs0) ), nb_current('$ccl_src_file', S), !, write('In file included from '), dr_place(S, Top), write(':'), nl.   % a file put in place, which no include item holds (1.6.196)
dr_included_from(F) :- nb_current('$dr_inc_chains', Cs), memberchk(F-Ch, Cs), !, forall(member(X-L, Ch), ( write('In file included from '), dr_place(X, L), write(':'), nl )).
dr_included_from(F) :- atom(F), nb_current('$ccl_preincludes', PIs), memberchk(m(F), PIs), !, write('In file included from <built-in>:1:'), nl.   % -imacros's file, which no #include reads (1.6.180)
dr_included_from(_).
%% THE RUN ENDS AT ITS FIRST ERROR under test/why.sh (0.144), which sets '$ccl_why': library(flow/debug) records the
%% last inferences before a run's end, so the end must be where the compiler gave up. An error the compiler RAISES
%% passes the driver's report sites untaken (dr_catch/3, 0.146), and the run ends with the compiler's own exception,
%% whose path and the failure it answered the debugger reads back (flow_why_raised/3); caught and reported, it ended
%% with the driver's own throw below, whose path is the report's. cocolog 1.11.7's caught(K) explains a catch's
%% recovery only where the window recorded the catch's call, and a report site's is made when the build starts, long
%% before the window: over plain catch/3 here, no case found the compiler's error (0.148). An error the driver says
%% after a FAILURE (`the check or the lowering failed without saying why') throws past every recovery here. Nothing
%% else sets the global, and a build reads it once per report site and once per error it reports.
dr_why_stop(F, L, Parts) :- ( nb_current('$ccl_why', yes) -> throw(ccl_why(F, L, Parts)) ; true ).
dr_catch(G, E, R) :- ( nb_current('$ccl_why', yes) -> call(G) ; catch(G, E0, ( dr_plain_error(E0, E), call(R) )) ).
%% ... AN ERROR AT A LINE THAT CARRIES ITS FILE (1.6.196, ccl_line_code/3) is that file's: here(F, L) and the reader's place name the file,
%% and for the check's and the lowering's where(Fn, line(L)) it is the file that ccl_where_hfile/2 answers
dr_plain_error(E0, E) :- ( E0 = error(_, where(_, line(C))), ccl_line_plain(C, P, _) -> nb_setval('$ir_fail_file', P) ; true ), ccl_plain_lines(E0, E).
dr_note_macro(F, L, P, MF, As) :-
    dr_place(F, L), write(': note: the macro is '), write(P), write(' in '), write(MF), write(', called on '), dr_args(As), nl.
%% a Prolog error, said plainly
dr_prolog_error(error(existence_error(procedure, PI), _), T) :- !, dr_join(['the macro calls ', PI, ', which does not exist'], T).
dr_prolog_error(error(type_error(Ty, C), _), T) :- !, dr_join(['expected a ', Ty, ', got ', C], T).
dr_prolog_error(error(instantiation_error, _), T) :- !, T = 'an argument was left unbound'.
dr_prolog_error(error(macro_error(M, _), _), T) :- !, dr_join(['the macro said: ', M], T).
dr_prolog_error(error(ctext_error(M), _), M) :- !.   % a C text that the macro read (0.260): the message names its own line
dr_prolog_error(error(E, _), T) :- !, dr_join(['it threw ', E], T).
dr_prolog_error(E, T) :- dr_join(['it threw ', E], T).
dr_join(Parts, A) :- dr_join_codes(Parts, Cs), atom_codes(A, Cs).
dr_join_codes([], []).
dr_join_codes([P|Ps], Cs) :- ( atom(P) -> atom_codes(P, C) ; term_to_atom(P, A), atom_codes(A, C) ), dr_join_codes(Ps, Cs1), append(C, Cs1, Cs).
dr_write([]).
dr_write([P|Ps]) :- ( atomic(P) -> write(P) ; writeq(P) ), dr_write(Ps).
%% an error's text, its parts written as dr_write/1 writes them, and each `(aka ...)' closed (1.6.24): the lowering's type
%% `J' (aka 'int', a mark of code 1 after it, between the message's own quotes, is `'J' (aka 'int')' -- the parenthesis
%% after the quote that ends it; a text of the driver's own table that holds its `(aka ...)' whole has no mark
dr_parts_text(Parts, M) :- findall(A, ( member(P, Parts), ( atomic(P) -> A = P ; format(atom(A), '~q', [P]) ) ), As), atomic_list_concat(As, M0), dr_aka_close(M0, M).
%% ... the second one of two that are one type has none, as clang says a type's once in a diagnostic (1.6.210): `('P' (aka 'struct P') and 'P')', in C++ too
dr_second_aka(A, B0, B) :- ( B0 == A, atom(A), sub_atom(A, N, _, _, ''' (aka ''') -> sub_atom(A, 0, N, _, B) ; B = B0 ).
dr_aka_close(M0, M) :- char_code(K, 1), atomic_list_concat([P|Ps], K, M0), dr_aka_join(Ps, Qs), atomic_list_concat([P|Qs], M1), ccl_name_shown(M1, M).
dr_aka_join([], []).
dr_aka_join([X|Xs], [Y|Ys]) :- ( sub_atom(X, 0, 1, _, '''') -> sub_atom(X, 1, _, 0, R), atom_concat(''')', R, Y) ; atom_concat(')', X, Y) ), dr_aka_join(Xs, Ys).
dr_say(Parts) :- ( nb_getval('$dr_verbose', yes) -> write('cicilang: '), dr_write(Parts), nl ; true ).
