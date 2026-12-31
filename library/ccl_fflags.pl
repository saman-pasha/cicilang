%% library(ccl_fflags) -- the flags that change what clang builds, one table (1.6.214)
%%
%%   ccl_fflags_read(+Flags, -Settings)      the command's flags in their order to `Key-Value' pairs, a later flag's over an earlier
%%                                           one's: `-fwrapv' is overflow-wrap, `-ffast-math' nine settings
%%   ccl_fflags_macros(+Settings, -Macros)   the predefined macros that they change, `Name-Text', the text `$undef' where the
%%                                           macro goes (clang's InitPreprocessor and its targets' getTargetDefines)
%%   ccl_fopt(+Key, ?Value)                  a setting of the build, asked wherever the read or the lowering depends on it; it
%%                                           stands in library(ccl_infer), since a build with no such flag loads not this file
%%
%% THE RULE OF A FLAG (the owner's, 1.6.214 beside the older one): a flag that cicilang does not act on is accepted and ignored; one
%% that changes a size, the ABI or what the program does is acted on, or, where it cannot be, refused by name -- `-funsigned-char',
%% `-fshort-enums', `-fpack-struct=N', `-fshort-wchar', `-fwrapv', `-ftrapv' and `-m32' built another program than clang's with no
%% word. A flag stands here with its settings (ccl_fflag/2, ccl_fflag_val/3) or as one that is not done (ccl_fflag_refused/2); any
%% other name of clang's (library/ccl_flags.pl) is accepted, and one that clang does not know is its `unknown argument'. The settings
%% are in the store's key and a C++ summary's (ccl_config_key/1), since a header reads otherwise under them. The driver loads this
%% file at a run's first such flag (dr_fflags/1).

ccl_fflags_read(Fs, Ss) :- ( nb_current('$ccl_target', target(A, _, T)) -> ccl_target_settings(A, T, Bs) ; Bs = [] ), ccl_fflags_read_(Fs, Bs, Bs, Ss0), msort(Ss0, Ss).
ccl_fflags_read_([], _, Ss, Ss).
ccl_fflags_read_([F|Fs], Bs, Ss0, Ss) :- ( ccl_fflag_settings(F, As) -> ccl_fflags_put(As, Bs, Ss0, Ss1) ; Ss1 = Ss0 ), ccl_fflags_read_(Fs, Bs, Ss1, Ss).
ccl_fflags_put([], _, Ss, Ss).
ccl_fflags_put([K-V|As], Bs, Ss0, Ss) :- ( select(K-_, Ss0, Ss1) -> true ; Ss1 = Ss0 ), ( V == default -> ( memberchk(K-V0, Bs) -> Ss2 = [K-V0|Ss1] ; Ss2 = Ss1 ) ; Ss2 = [K-V|Ss1] ), ccl_fflags_put(As, Bs, Ss2, Ss).
%% THE SETTINGS OF A LINUX TARGET'S C LIBRARY (1.6.214; clang's Linux toolchain and its Android targets): musl's and Bionic's math
%% functions set no errno, and Android's x86-64 long double is the IEEE quad; the triple was taken as glibc's
ccl_target_settings(A, T, Ss) :- atom(T), ( sub_atom(T, _, _, _, '-android') -> Ss0 = [android-L, errno-no], atomic_list_concat(Ps, '-', T), last(Ps, P), ( atom_concat(android, L0, P), atom_number(L0, L1), integer(L1) -> L = L1 ; L = 0 ), ( A == x86_64 -> Ss = [ldbl-128|Ss0] ; Ss = Ss0 )
    ; sub_atom(T, _, _, _, '-musl') -> Ss = [errno-no] ), !.
ccl_target_settings(A, T, [bsd-[S, V], errno-no, pie-0, pic-0]) :- dr_bsd(T, A, S, V), !.   % FreeBSD's and NetBSD's (1.6.214)
ccl_target_settings(_, _, []).
%% a flag's settings, by its name whole, or by the text after its `='; fails for a flag that is no row
ccl_fflag_settings(F, As) :- ccl_fflag(F, As), !.
ccl_fflag_settings(F, As) :- ccl_fflag_val(P, K, W), atom_concat(P, V, F), !, ccl_fflag_value(W, V, X), As = [K-X].
ccl_fflag_value(zcur, V, T) :- atomic_list_concat(['"zero-call-used-regs"="', V, '"'], T).
ccl_fflag_value(int, V, N) :- catch(atom_number(V, N), _, fail), integer(N).
ccl_fflag_value(cmodel, V, V) :- ( pp_arch(x86_64) -> memberchk(V, [small, medium, large, kernel]) ; memberchk(V, [tiny, small, large]) ).
ccl_fflag_value(atom, V, V).
ccl_fflag_value(fpexcept, V, X) :- memberchk(V-X, [strict-strict, maytrap-maytrap, ignore-default]).
ccl_fflag_value(autoinit, V, X) :- memberchk(V-X, [zero-zero, pattern-pattern, uninitialized-default]).
ccl_fflag_value(cet, V, N) :- memberchk(V-N, [full-3, branch-1, return-2, none-0]).
ccl_fflag_value(contract, V, X) :- memberchk(V-X, [fast-fast, on-on, off-off, 'fast-honor-pragmas'-fast]).

%% plain char's sign (C17 6.2.5/15, the implementation's choice)
ccl_fflag('-funsigned-char', [char-unsigned]).
ccl_fflag('-fno-signed-char', [char-unsigned]).
ccl_fflag('-fsigned-char', [char-signed]).
ccl_fflag('-fno-unsigned-char', [char-signed]).
%% the types' sizes: an enum of the smallest type that holds its values, wchar_t an unsigned short, the cap of a struct's members
ccl_fflag('-fshort-enums', [enums-short]).
ccl_fflag('-fno-short-enums', [enums-default]).
ccl_fflag('-fshort-wchar', [wchar-short]).
ccl_fflag('-fno-short-wchar', [wchar-default]).
ccl_fflag('-fpack-struct', [pack-1]).
ccl_fflag('-fno-pack-struct', [pack-default]).
%% a signed overflow: undefined, two's complement or a trap; a pointer's that wraps
ccl_fflag('-fwrapv', [wrap-yes]).
ccl_fflag('-fno-wrapv', [wrap-default]).
ccl_fflag('-fwrapv-pointer', [ptrwrap-yes]).
ccl_fflag('-fno-wrapv-pointer', [ptrwrap-default]).
ccl_fflag('-fno-strict-overflow', [wrap-yes, ptrwrap-yes]).
ccl_fflag('-fstrict-overflow', [wrap-default, ptrwrap-default]).
ccl_fflag('-ftrapv', [trapv-yes]).
%% floating arithmetic, as clang's RenderFloatingPointOptions reads them one after another
ccl_fflag('-ffast-math', [nans-no, infs-no, errno-no, szero-no, assoc-yes, recip-yes, afn-yes, trapping-no, rounding-default, contract-fast]).
ccl_fflag('-fno-fast-math', [nans-default, infs-default, errno-default, szero-default, assoc-default, recip-default, afn-default, trapping-default, rounding-default, contract-default]).
ccl_fflag('-Ofast', As) :- ccl_fflag('-ffast-math', As).
ccl_fflag('-ffp-model=fast', As) :- ccl_fflag('-ffast-math', As).
ccl_fflag('-ffp-model=precise', As) :- ccl_fflag('-fno-fast-math', As).
ccl_fflag('-ffp-model=strict', [nans-default, infs-default, szero-default, assoc-default, recip-default, afn-default, trapping-default, rounding-yes, fpexcept-strict, contract-off]).
ccl_fflag('-frounding-math', [rounding-yes]).
ccl_fflag('-fno-rounding-math', [rounding-default]).
ccl_fflag('-ffinite-math-only', [nans-no, infs-no]).
ccl_fflag('-fno-finite-math-only', [nans-default, infs-default]).
ccl_fflag('-funsafe-math-optimizations', [szero-no, assoc-yes, recip-yes, afn-yes, trapping-no, contract-fast]).
ccl_fflag('-fno-unsafe-math-optimizations', [szero-default, assoc-default, recip-default, afn-default, trapping-default, contract-default]).
ccl_fflag('-fno-honor-nans', [nans-no]).
ccl_fflag('-fhonor-nans', [nans-default]).
ccl_fflag('-fno-honor-infinities', [infs-no]).
ccl_fflag('-fhonor-infinities', [infs-default]).
ccl_fflag('-fno-signed-zeros', [szero-no]).
ccl_fflag('-fsigned-zeros', [szero-default]).
ccl_fflag('-fassociative-math', [assoc-yes]).
ccl_fflag('-fno-associative-math', [assoc-default]).
ccl_fflag('-freciprocal-math', [recip-yes]).
ccl_fflag('-fno-reciprocal-math', [recip-default]).
ccl_fflag('-fapprox-func', [afn-yes]).
ccl_fflag('-fno-approx-func', [afn-default]).
ccl_fflag('-fno-trapping-math', [trapping-no]).
ccl_fflag('-ftrapping-math', [trapping-default]).
ccl_fflag('-fno-math-errno', [errno-no]).
ccl_fflag('-fmath-errno', [errno-yes]).
%% position-independent code, the stack's and the branches' protection
ccl_fflag('-fPIC', [pic-2, pie-0]).
ccl_fflag('-fpic', [pic-1, pie-0]).
ccl_fflag('-fPIE', [pic-2, pie-2]).
ccl_fflag('-fpie', [pic-1, pie-1]).
ccl_fflag(F, [pic-0, pie-0]) :- memberchk(F, ['-fno-pic', '-fno-PIC', '-fno-pie', '-fno-PIE']).
ccl_fflag('-fstack-protector', [ssp-1]).
ccl_fflag('-fstack-protector-strong', [ssp-2]).
ccl_fflag('-fstack-protector-all', [ssp-3]).
ccl_fflag('-fno-stack-protector', [ssp-0]).
ccl_fflag('-fcf-protection', [cet-3]).
%% the language's words and forms
ccl_fflag('-fno-char8_t', [char8-no]).
ccl_fflag('-fchar8_t', [char8-yes]).
ccl_fflag('-fgnu-keywords', [gnukw-yes]).
ccl_fflag('-fno-gnu-keywords', [gnukw-no]).
ccl_fflag('-fasm', [gnukw-yes]).   % clang's alias of -fgnu-keywords, and -fno-asm of -fno-gnu-keywords
ccl_fflag('-fno-asm', [gnukw-no]).
ccl_fflag('-fno-dollars-in-identifiers', [dollars-no]).
ccl_fflag('-fdollars-in-identifiers', [dollars-default]).
ccl_fflag('-fcoroutines', [coro-yes]).
ccl_fflag('-fno-coroutines', [coro-default]).
ccl_fflag('-fno-operator-names', [opnames-no]).
ccl_fflag('-foperator-names', [opnames-default]).
ccl_fflag('-fblocks', [blocks-yes]).   % library(ccl_blocks)
ccl_fflag('-fno-blocks', [blocks-no]).
ccl_fflag('-fms-extensions', [msext-yes]).
ccl_fflag('-fno-ms-extensions', [msext-default]).
ccl_fflag('-fgnu89-inline', [inline-gnu89]).
ccl_fflag('-fno-gnu89-inline', [inline-default]).
%% what the program's definitions are
ccl_fflag('-ffreestanding', [hosted-no]).
ccl_fflag('-fhosted', [hosted-default]).
ccl_fflag('-fcommon', [common-yes]).
ccl_fflag('-fno-common', [common-default]).
ccl_fflag('-fvisibility-inlines-hidden', [visinl-hidden]).
ccl_fflag('-fno-visibility-inlines-hidden', [visinl-default]).
ccl_fflag('-fno-threadsafe-statics', [safestatics-no]).
ccl_fflag('-fthreadsafe-statics', [safestatics-default]).
ccl_fflag('-fno-sized-deallocation', [sizeddel-no]).
ccl_fflag('-fsized-deallocation', [sizeddel-default]).
ccl_fflag('-fno-aligned-allocation', [alignednew-no]).
ccl_fflag('-fno-aligned-new', [alignednew-no]).
ccl_fflag('-faligned-new', [alignednew-default]).
ccl_fflag('-fexceptions', [unwind-yes]).
ccl_fflag('-fno-exceptions', [unwind-no]).
ccl_fflag('-fno-asynchronous-unwind-tables', [uwtable-no]).
ccl_fflag('-fasynchronous-unwind-tables', [uwtable-default]).
ccl_fflag('-fno-unwind-tables', [uwtable-no]).
ccl_fflag('-funwind-tables', [uwtable-default]).
ccl_fflag('-fno-delete-null-pointer-checks', [nullvalid-yes]).
ccl_fflag('-fdelete-null-pointer-checks', [nullvalid-default]).
ccl_fflag('-fno-omit-frame-pointer', [frame-all]).
ccl_fflag('-fomit-frame-pointer', [frame-default]).
ccl_fflag('-finstrument-functions', [instrument-yes]).
%% ... and those that are one attribute of each function, as clang writes it, fnattr(I)-Text
ccl_fflag('-fstack-clash-protection', [fnattr(probe)-'"probe-stack"="inline-asm"']).
ccl_fflag('-fno-stack-clash-protection', [fnattr(probe)-default]).
ccl_fflag('-mno-red-zone', [fnattr(redzone)-noredzone]).
ccl_fflag('-mred-zone', [fnattr(redzone)-default]).
ccl_fflag('-mstackrealign', [fnattr(realign)-'"stackrealign"']).
ccl_fflag('-mno-stackrealign', [fnattr(realign)-default]).
ccl_fflag('-mno-implicit-float', [fnattr(implfloat)-noimplicitfloat]).
ccl_fflag('-mimplicit-float', [fnattr(implfloat)-default]).
ccl_fflag('-fno-jump-tables', [fnattr(jumptab)-'"no-jump-tables"="true"']).
ccl_fflag('-fjump-tables', [fnattr(jumptab)-default]).
ccl_fflag('-fno-optimize-sibling-calls', [fnattr(tail)-'"disable-tail-calls"="true"']).
ccl_fflag('-foptimize-sibling-calls', [fnattr(tail)-default]).
ccl_fflag('-mbranch-protection=none', [bti-default, pac-default, fnattr(bti)-default, fnattr(pac)-default]).
ccl_fflag('-mbranch-protection=bti', [bti-yes, pac-default, fnattr(bti)-'"branch-target-enforcement"', fnattr(pac)-default]).
ccl_fflag('-mbranch-protection=pac-ret', [bti-default, pac-yes, fnattr(bti)-default, fnattr(pac)-'"sign-return-address"="non-leaf" "sign-return-address-key"="a_key"']).
ccl_fflag('-mbranch-protection=standard', [bti-yes, pac-yes, gcs-yes, fnattr(bti)-'"branch-target-enforcement" "guarded-control-stack"', fnattr(pac)-'"sign-return-address"="non-leaf" "sign-return-address-key"="a_key"']).
ccl_fflag('-fno-inline', [noinline-yes]).
ccl_fflag('-finline', [noinline-default]).
ccl_fflag('-pg', [instrument-mcount, frame-all]).
ccl_fflag('-pthread', [pthread-yes]).
ccl_fflag('-static', [static-yes]).
%% long double's format on x86, the code's model
ccl_fflag('-mlong-double-64', [ldbl-64]).
ccl_fflag('-mlong-double-80', [ldbl-default]).
ccl_fflag('-mlong-double-128', [ldbl-128]).

%% ... and those of a value after the `='
ccl_fflag_val('-fpack-struct=', pack, int).
ccl_fflag_val('-fcf-protection=', cet, cet).
ccl_fflag_val('-ftemplate-depth=', tdepth, int).
ccl_fflag_val('-ftemplate-depth-', tdepth, int).
ccl_fflag_val('-ffp-contract=', contract, contract).
ccl_fflag_val('-ftrivial-auto-var-init=', autoinit, autoinit).
ccl_fflag_val('-mcmodel=', cmodel, cmodel).
ccl_fflag_val('-ffp-exception-behavior=', fpexcept, fpexcept).
ccl_fflag_val('-fzero-call-used-regs=', fnattr(zcur), zcur).

%% THE MACROS OF THE SETTINGS, each as clang 23's -dM lists it under the flag
ccl_fflags_macros(Ss, Ms) :- findall(N-T, ( member(K-V, Ss), ccl_fflag_macro(K, V, Ss, Ps), member(N-T, Ps) ), Ms).
ccl_fflag_macro(char, unsigned, _, ['__CHAR_UNSIGNED__'-'1']).
ccl_fflag_macro(char, signed, _, ['__CHAR_UNSIGNED__'-'$undef']).
ccl_fflag_macro(enums, short, _, ['__ARM_SIZEOF_MINIMAL_ENUM'-'1']) :- pp_arch(arm64).
ccl_fflag_macro(wchar, short, _, ['__SIZEOF_WCHAR_T__'-'2', '__WCHAR_MAX__'-'65535', '__WCHAR_MIN__'-'0', '__WCHAR_TYPE__'-'unsigned short', '__WCHAR_UNSIGNED__'-'1', '__WCHAR_WIDTH__'-'16', '__clang_wide_literal_encoding__'-'"UTF-16"'|A]) :-
    ( pp_arch(arm64) -> A = ['__ARM_SIZEOF_WCHAR_T'-'2'] ; A = [] ).
ccl_fflag_macro(assoc, yes, Ss, ['__FAST_MATH__'-'1']) :- ccl_fflags_fast(Ss).
ccl_fflag_macro(assoc, yes, Ss, ['__ARM_FP_FAST'-'1']) :- pp_arch(arm64), ccl_fflags_unsafe(Ss).
ccl_fflag_macro(nans, no, Ss, ['__FINITE_MATH_ONLY__'-'1']) :- memberchk(infs-no, Ss).
ccl_fflag_macro(errno, no, _, ['__NO_MATH_ERRNO__'-'1']).
ccl_fflag_macro(errno, yes, _, ['__NO_MATH_ERRNO__'-'$undef']).
ccl_fflag_macro(pic, L, _, ['__PIC__'-T, '__pic__'-T]) :- pp_os(linux), ccl_fflag_level(L, T).   % an Apple system's code is position-independent under every flag but -static
ccl_fflag_macro(pie, L, _, ['__PIE__'-T, '__pie__'-T]) :- pp_os(linux), ccl_fflag_level(L, T).
ccl_fflag_macro(static, yes, _, ['__STATIC__'-'1', '__DYNAMIC__'-'$undef', '__PIC__'-'$undef', '__pic__'-'$undef']) :- pp_os(darwin).
ccl_fflag_macro(ssp, L, _, ['__SSP__'-A, '__SSP_STRONG__'-B, '__SSP_ALL__'-C]) :- findall(X, ( member(I, [1, 2, 3]), ( I =:= L -> atom_number(X, I) ; X = '$undef' ) ), [A, B, C]).
ccl_fflag_macro(cet, L, _, ['__CET__'-T]) :- ccl_fflag_level(L, T).
ccl_fflag_macro(char8, no, _, ['__cpp_char8_t'-'$undef', '__CLANG_ATOMIC_CHAR8_T_LOCK_FREE'-'$undef', '__GCC_ATOMIC_CHAR8_T_LOCK_FREE'-'$undef']) :- ccl_lang(cpp).
ccl_fflag_macro(char8, yes, _, ['__CLANG_ATOMIC_CHAR8_T_LOCK_FREE'-'2', '__GCC_ATOMIC_CHAR8_T_LOCK_FREE'-'2', '__cpp_char8_t'-'202207L']) :- ccl_lang(cpp).
ccl_fflag_macro(blocks, yes, _, ['__BLOCKS__'-'1'|B]) :- ( pp_os(darwin) -> B = [] ; B = ['__block'-'__attribute__((__blocks__(byref)))'] ).
ccl_fflag_macro(blocks, no, _, ['__BLOCKS__'-'$undef']) :- pp_os(darwin).
ccl_fflag_macro(msext, yes, _, ['_NATIVE_WCHAR_T_DEFINED'-'1', '_WCHAR_T_DEFINED'-'1']) :- ccl_lang(cpp).
ccl_fflag_macro(inline, gnu89, _, ['__GNUC_GNU_INLINE__'-'1', '__GNUC_STDC_INLINE__'-'$undef']) :- ccl_lang(c).
ccl_fflag_macro(hosted, no, _, ['__STDC_HOSTED__'-'0'|U]) :- ( ccl_lang(c) -> U = ['__GCC_HAVE_DWARF2_CFI_ASM'-'$undef'] ; U = [] ).
ccl_fflag_macro(uwtable, no, Ss, ['__GCC_HAVE_DWARF2_CFI_ASM'-'$undef']) :- ccl_lang(c), \+ memberchk(unwind-yes, Ss).
ccl_fflag_macro(unwind, no, _, ['__GCC_HAVE_DWARF2_CFI_ASM'-'$undef']) :- pp_os(darwin), pp_arch(arm64).
ccl_fflag_macro(android, L, _, ['__ANDROID__'-'1', '__gnu_linux__'-'$undef'|M]) :- ( L > 0 -> atom_number(A, L), M = ['__ANDROID_MIN_SDK_VERSION__'-A, '__ANDROID_API__'-'__ANDROID_MIN_SDK_VERSION__'] ; M = [] ).
ccl_fflag_macro(unwind, yes, _, ['__EXCEPTIONS'-'1']) :- ccl_lang(c).
ccl_fflag_macro(safestatics, no, _, ['__cpp_threadsafe_static_init'-'$undef']).
ccl_fflag_macro(sizeddel, no, _, ['__cpp_sized_deallocation'-'$undef']).
ccl_fflag_macro(alignednew, no, _, ['__cpp_aligned_new'-'$undef']).
ccl_fflag_macro(noinline, yes, _, ['__NO_INLINE__'-'1']).
ccl_fflag_macro(pthread, yes, _, ['_REENTRANT'-'1']).
ccl_fflag_macro(ldbl, 64, _, ['__LDBL_DECIMAL_DIG__'-'17', '__LDBL_DENORM_MIN__'-'4.9406564584124654e-324L', '__LDBL_DIG__'-'15', '__LDBL_EPSILON__'-'2.2204460492503131e-16L', '__LDBL_MANT_DIG__'-'53',
    '__LDBL_MAX_10_EXP__'-'308', '__LDBL_MAX_EXP__'-'1024', '__LDBL_MAX__'-'1.7976931348623157e+308L', '__LDBL_MIN_10_EXP__'-'(-307)', '__LDBL_MIN_EXP__'-'(-1021)', '__LDBL_MIN__'-'2.2250738585072014e-308L',
    '__LDBL_NORM_MAX__'-'1.7976931348623157e+308L', '__SIZEOF_LONG_DOUBLE__'-'8']).
ccl_fflag_macro(ldbl, 128, _, ['__LDBL_DECIMAL_DIG__'-'36', '__LDBL_DENORM_MIN__'-'6.47517511943802511092443895822764655e-4966L', '__LDBL_DIG__'-'33', '__LDBL_EPSILON__'-'1.92592994438723585305597794258492732e-34L',
    '__LDBL_MANT_DIG__'-'113', '__LDBL_MAX__'-'1.18973149535723176508575932662800702e+4932L', '__LDBL_MIN__'-'3.36210314311209350626267781732175260e-4932L', '__LDBL_NORM_MAX__'-'1.18973149535723176508575932662800702e+4932L']).
ccl_fflag_macro(cmodel, M, _, [N-'1', '__code_model_small__'-'$undef']) :- memberchk(M, [medium, large, kernel]), pp_arch(x86_64), atomic_list_concat(['__code_model_', M, '__'], N).
ccl_fflag_macro(bti, yes, _, ['__ARM_FEATURE_BTI_DEFAULT'-'1']).
ccl_fflag_macro(pac, yes, _, ['__ARM_FEATURE_PAC_DEFAULT'-'1']).
ccl_fflag_macro(gcs, yes, _, ['__ARM_FEATURE_GCS_DEFAULT'-'1']).
ccl_fflag_macro(bsd, [S, V], _, Ms) :- M0 = ['__linux__'-'$undef', '__linux'-'$undef', '__gnu_linux__'-'$undef', linux-'$undef', '_GNU_SOURCE'-'$undef', '__WINT_MAX__'-'2147483647', '__WINT_MIN__'-'(-__WINT_MAX__ - 1)', '__WINT_TYPE__'-int, '__WINT_UNSIGNED__'-'$undef'],
    ( S == freebsd -> ( V =:= 0 -> R = 8 ; R = V ), C is R * 100000 + 1, atom_number(RA, R), atom_number(CA, C), Ms = ['__FreeBSD__'-RA, '__FreeBSD_cc_version'-CA, '__KPRINTF_ATTRIBUTE__'-'1', '__STDC_MB_MIGHT_NEQ_WC__'-'1'|M0] ; Ms = ['__NetBSD__'-'1', '__unix'-'$undef', unix-'$undef'|M0] ).
ccl_fflag_level(L, T) :- ( L =:= 0 -> T = '$undef' ; atom_number(T, L) ).
%% every setting of -ffast-math stands (clang's __FAST_MATH__), and those of -funsafe-math-optimizations
ccl_fflags_fast(Ss) :- ccl_fflags_unsafe(Ss), forall(member(K, [nans, infs, errno]), memberchk(K-no, Ss)), \+ memberchk(rounding-yes, Ss).
ccl_fflags_unsafe(Ss) :- memberchk(assoc-yes, Ss), memberchk(recip-yes, Ss), memberchk(afn-yes, Ss), memberchk(szero-no, Ss), memberchk(trapping-no, Ss).

%% THE FLAGS THAT CHANGE NO PROGRAM HERE, the most used of them, so that a build that names one loads not clang's whole list
ccl_fflag_plain(F) :- memberchk(F, ['-fno-strict-aliasing', '-fstrict-aliasing', '-ffunction-sections', '-fdata-sections', '-fno-function-sections', '-fno-data-sections', '-fno-plt', '-fplt',
    '-fsyntax-only', '-fcolor-diagnostics', '-fno-color-diagnostics', '-fdiagnostics-color', '-fdiagnostics-color=always', '-fdiagnostics-color=auto', '-fdiagnostics-color=never', '-fno-caret-diagnostics',
    '-finline-functions', '-fno-inline-functions', '-funroll-loops', '-fno-unroll-loops', '-ftree-vectorize', '-fvectorize', '-fno-vectorize', '-fslp-vectorize', '-fno-slp-vectorize',
    '-frtti', '-fno-rtti', '-fcxx-exceptions', '-fno-cxx-exceptions', '-fno-builtin', '-fbuiltin', '-fvisibility=hidden', '-fvisibility=default', '-fvisibility=protected', '-fvisibility=internal',
    '-fno-semantic-interposition', '-faligned-allocation', '-fexperimental-library', '-m64', '-fc++-static-destructors', '-fno-c++-static-destructors', '-fno-exceptions', '-fexceptions']).
ccl_fflag_plain(F) :- member(P, ['-march=', '-mcpu=', '-mtune=', '-ferror-limit=', '-fmax-errors=', '-fno-builtin-']), atom_concat(P, _, F), !.

%% THE FLAGS THAT GIVE THE PROGRAM A PART THAT IS NOT DONE and whose program is right without it -- its loops run in one thread, no
%% profile is written: clang's word of an argument that does nothing, `argument unused during compilation: '-fopenmp''
ccl_fflag_unused(F) :- memberchk(F, ['-fopenmp', '-fopenmp-simd', '-fopenacc', '-fprofile-generate', '-fprofile-instr-generate', '-fcs-profile-generate', '-fprofile-arcs', '-ftest-coverage', '-fcoverage-mapping', '-fxray-instrument']), !.
ccl_fflag_unused(F) :- member(P, ['-fopenmp=', '-fprofile-generate=', '-fprofile-instr-generate=', '-fcs-profile-generate=', '-fprofile-list=', '-fbasic-block-sections=']), atom_concat(P, _, F), !.

%% THE FLAGS THAT CHANGE THE PROGRAM AND ARE NOT DONE, each refused by its name with what it asks
ccl_fflag_refused('-m32', 'a 32-bit target').
ccl_fflag_refused('-mx32', 'a target of 32-bit pointers').
ccl_fflag_refused('-m16', 'a 16-bit target').
ccl_fflag_refused('-pg', 'a profile of this machine') :- ( pp_os(darwin) ; pp_arch(arm64) ), !.
ccl_fflag_refused('-fshort-wchar', 'C++\'s wchar_t') :- ccl_lang(cpp).
ccl_fflag_refused('-fno-elide-constructors', 'each temporary constructed').
ccl_fflag_refused('-fms-compatibility', 'Microsoft\'s C++').
ccl_fflag_refused('-fapple-kext', 'a kernel extension').
%% ... THE SANITIZERS (clang's SanitizerArgs): the checks that the flags leave on, in their order, each a group's members; those that end the
%% program, those that trap and whether the runtime is the minimal one. The groups are library(ccl_san)'s
ccl_san_flags(Fs, s(On, Fatal, Trap, Min)) :- ccl_san_flags_(Fs, [], [], [], no, On, Fatal, Trap, Min).
ccl_san_flags_([], On, Fa, Tr, M, On, Fa, Tr, M).
ccl_san_flags_([F|Fs], On0, Fa0, Tr0, M0, On, Fa, Tr, M) :-
    (   ccl_san_list('-fsanitize=', F, Ks) -> union(On0, Ks, On1), Fa1 = Fa0, Tr1 = Tr0, M1 = M0
    ;   ccl_san_list('-fno-sanitize=', F, Ks) -> ( memberchk(all, Ks) -> On1 = [] ; subtract(On0, Ks, On1) ), Fa1 = Fa0, Tr1 = Tr0, M1 = M0
    ;   ( F == '-fno-sanitize-recover', Ks = [all] ; ccl_san_list('-fno-sanitize-recover=', F, Ks) ) -> union(Fa0, Ks, Fa1), On1 = On0, Tr1 = Tr0, M1 = M0
    ;   ( F == '-fsanitize-recover', Ks = [all] ; ccl_san_list('-fsanitize-recover=', F, Ks) ) -> ( memberchk(all, Ks) -> Fa1 = [] ; subtract(Fa0, Ks, Fa1) ), On1 = On0, Tr1 = Tr0, M1 = M0
    ;   ( memberchk(F, ['-fsanitize-trap', '-fsanitize-undefined-trap-on-error']), Ks = [all] ; ccl_san_list('-fsanitize-trap=', F, Ks) ) -> union(Tr0, Ks, Tr1), On1 = On0, Fa1 = Fa0, M1 = M0
    ;   ( memberchk(F, ['-fno-sanitize-trap', '-fno-sanitize-undefined-trap-on-error']), Ks = [all] ; ccl_san_list('-fno-sanitize-trap=', F, Ks) ) -> ( memberchk(all, Ks) -> Tr1 = [] ; subtract(Tr0, Ks, Tr1) ), On1 = On0, Fa1 = Fa0, M1 = M0
    ;   F == '-fsanitize-minimal-runtime' -> M1 = yes, On1 = On0, Fa1 = Fa0, Tr1 = Tr0
    ;   F == '-fno-sanitize-minimal-runtime' -> M1 = no, On1 = On0, Fa1 = Fa0, Tr1 = Tr0
    ;   On1 = On0, Fa1 = Fa0, Tr1 = Tr0, M1 = M0 ),
    ccl_san_flags_(Fs, On1, Fa1, Tr1, M1, On, Fa, Tr, M).
ccl_san_list(P, F, Ks) :- atom_concat(P, V, F), atomic_list_concat(Ns, ',', V), findall(K, ( member(N, Ns), san_kinds(N, Ks0), member(K, Ks0) ), Ks).
ccl_sanitizer(S) :- memberchk(S, [address, 'pointer-compare', 'pointer-subtract', 'kernel-address', hwaddress, 'kernel-hwaddress', memtag, 'memtag-stack', 'memtag-heap', 'memtag-globals', type, memory, 'kernel-memory', fuzzer, 'fuzzer-no-link', leak, thread, realtime, 'alloc-token', numerical,
    alignment, 'array-bounds', bool, builtin, enum, 'float-cast-overflow', 'float-divide-by-zero', function, 'integer-divide-by-zero', 'nonnull-attribute', null, 'nullability-arg', 'nullability-assign', 'nullability-return', nullability, 'object-size', 'pointer-overflow', return, 'returns-nonnull-attribute',
    'shift-base', 'shift-exponent', shift, 'signed-integer-overflow', unreachable, 'vla-bound', vptr, 'unsigned-integer-overflow', 'unsigned-shift-base', dataflow, cfi, 'cfi-cast-strict', 'cfi-derived-cast', 'cfi-icall', 'cfi-mfcall', 'cfi-unrelated-cast', 'cfi-nvcall', 'cfi-vcall', kcfi, 'safe-stack', 'shadow-call-stack',
    undefined, 'undefined-trap', 'implicit-unsigned-integer-truncation', 'implicit-signed-integer-truncation', 'implicit-integer-truncation', 'implicit-integer-sign-change', 'implicit-integer-arithmetic-value-change', 'implicit-conversion', 'implicit-bitfield-conversion', integer, 'local-bounds', bounds, 'bounds', scudo, all]).
