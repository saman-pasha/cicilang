# Area K, the history's paragraphs

**The flags that change what clang builds (C101, C102, C130, G64 to G74, I88 to I102).** Every `-f` and `-m` flag was accepted with no
word, and `char c = (char)200` under -funsigned-char printed -56, an enum under -fshort-enums was four bytes, `struct { char c; int i; }`
eight under -fpack-struct, `x + 1 > x` one for INT_MAX under -fwrapv -O2, a program built with -ftrapv went on, and -m32 wrote a 64-bit
object. One table (`library/ccl_fflags.pl`) gives each flag its settings, a later flag's over an earlier one's, and `ccl_fopt/2` asks
them where the read or the lowering depends on one. The macros of the settings are clang's -dM in C and C++ on four targets.

**Found beside them.** `a * b + c` was two roundings where clang's -ffp-contract=on writes `llvm.fmuladd`: under -march=haswell and on
aarch64 clang's program printed another last digit. `short s = SHRT_MAX; s++` was `add nsw i16`, undefined at -O2 where C says -32768.
C++20's keywords were keywords in C++17: `int concept = 1;` was a syntax error. `xchg{q|} {%%|}rbx`, GCC's dialect alternatives, went to
the assembler as written, so clang's <cpuid.h> did not assemble.

**The driver's flags (G150 to G155).** The link's flags, the driver's questions, GNU's long spellings, -Wp, and -Xpreprocessor and @FILE
are read; an unknown flag is clang's word with its suggestion, from the list that `module/gen-flags.pl` asks of clang's driver; a flag of
clang's that is not done is refused by its name. -Wp,-D_FORTIFY_SOURCE=2 had been taken and did nothing.

**-fno-exceptions and -fno-rtti (G156, I101).** `not lowered yet: throw_requires_exceptions (function file)`, no line, the first alone:
clang++'s words now, each at its statement, a try's body and handlers walked; test/cpp.sh's four pairs hold the new words.

**Clang's resource directory (G27)** is searched last, for an #include found nowhere else; <cpuid.h>, <unwind.h>, <mm_malloc.h> build and
run as clang's (`_mm_malloc` new memory, `_mm_free` its free, G111). <immintrin.h>'s read takes minutes on the loaded box and is the next
round's. `__builtin_bit_cast` in C (G108) and `__attribute__((target("avx2")))` (C18f's half) are in; a library header's `#error` that
the file's macros meet is said (G110: <varargs.h>, <ia32intrin.h> alone).

**The intrinsics (G28, G29, G109, C18f).** <immintrin.h> is 1.7 MB once preprocessed and its read took minutes and passed the cap: it and
clang's other headers are flattened by one run now, and of their functions those that the program names are parsed, 9 s of a processor.
`module/gen-tbuiltins.pl` asks clang itself for each builtin's prototype, constants, features and IR at each constant's value, and folds
the IRs of one shape into one line whose numbers are sums over the constants' bits, so that 256 shuffles are one row: 2,008 of x86-64's
2,037 builtins and 1,061 of aarch64's 1,071 are three tables of 230, 810 and 1,400 KB, loaded at a run's first name. Programs of SSE to
AVX2, AES, CRC32, BMI, F16C and FMA print as clang's, AVX-512's builds, and NEON's program of 47 lines prints as clang's under qemu.
Found on the way: `llvm.sadd.sat.<8 x i16>` was the name of a vector's saturating sum, which LLVM refuses to read; `#include
<x86intrin.h>` lost `__rdtsc` with no word; `target` was dropped in a C++ library header.
**The features that a call needs.** `always_inline function 'F' requires target feature 'avx2'`, `'B' needs target feature` and the AVX
vectors' ABI words are said as clang's code generation says them, the first function in error the last.
**The sets of flags (G24, G61, G62, G63).** Several extensions or -m flags are one set at the end: LLVM's ExtensionSet over a table of
clang's answers to 5,000 pairs, and x86-64's popcnt, crc32 and xsave follow SSE4.2 and AVX. Fifty lists of chance were clang's but one.
**A universal binary (D28)** is two runs of the command and a header that the script writes, byte for byte llvm-lipo's. `-` is the standard
input and `-x c` gives its language to a file of any name: `echo ... | cicilang -E -dM -` was `no input files`.
**The warnings that clang keeps off (I1, in C).** Unused names, comparisons of different signs, missing fields and braces, variables read
before they are set with clang's `whenever 'if' condition is false` and its notes, `&&` within `||`, self-assignment, char subscripts and
strings with no place for their zero: ten groups by clang's own rules and in its order; over fifty old fixtures under -Wall -Wextra no
word of them was wrong but in the language's own forms. The predefined macros' order (C5) was made again with the flags' and the
targets' sets.
**What the preprocessor tells (C6b, G153's rest).** `-H` prints clang's list of the headers with their depths and `Multiple include guards
may be useful for:`; `-dD` and `-dI` write the directives into -E's text, the literals' own spaces kept; `-save-temps` keeps clang's
files. A header whose guard stood under a comment was read again at each #include, its guard not found: 30 of glibc's headers.
**The smaller words of -Wall and -Wextra, and those that a flag alone turns on (I1, in C).** The qualifiers of a return type, null pointer
arithmetic, casts of function types, a recursion that no path leaves, a loop whose condition nothing changes, misleading indentation,
comparisons that together fix their answer, unknown pragmas, a line comment that a backslash continues; and -Wshadow, -Wimplicit-fallthrough,
-Wstrict-prototypes, -Wmissing-prototypes, -Wmissing-variable-declarations, -Wdeclaration-after-statement, -Wvla, -Wswitch-enum, -Wswitch-default,
-Wcast-qual, -Wcast-align, -Wgnu-pointer-arith, -Wfloat-equal, -Wformat-nonliteral and -Wundef. On by default and never said: `function 'f' has internal
linkage but is not defined`, whose program met the link's error alone.
**An object named in its own initializer.** `int *p = (int *)&p;` of a static local and `struct n n = { &n }` in C++ were refused, or were
the outer object of the name: a declarator's scope begins after it (6.2.1), and each local is declared before its initializer is lowered.
**Function multiversioning (C6, C7, C8).** `target_clones`, `target("...")` overloads and aarch64's `target_version` were one version or
refused: library/ccl_mv.pl writes clang's versions, resolvers and ifuncs, its order of the versions and its words, in C and C++, on x86-64
and aarch64, and an ifunc's program runs as clang's. `target()` on aarch64 gives its features. **Found beside it.** The alias of
one overload of two had the function's bare name; a second definition after attributes had no note `previous definition is here`.
**-fsanitize=undefined (I97).** The flag was refused by name since the round before, and dropped with no word before that. library/ccl_san.pl
writes clang's checks into the IR -- 22 kinds, their trap, abort and minimal forms -- and the driver links the runtime that clang has
beside it; a check's line and column are the expression's own, by the alignment that -g has, so that six programs of some 80 faults print, byte
for byte, what clang's print. A call through a pointer of another type is found by the hash that clang puts before each function, the XXH3 of
the type's Itanium name, computed here. address, thread and memory are passes of LLVM's: they ask the module's pipeline.
**Found beside it: a valid program refused.** `int (*p)(int *) = f;` over `int f(int x[3])`, C's and C++'s, was `incompatible function pointer
types`: a function type kept its array parameters as arrays. 1.6.195 refused it too; no fixture took a function with an array
parameter as a value.
**What is not done.** -Wconversion, -Wdouble-promotion, -Warray-parameter and -Wunused-macros in C, and C++'s whole -Wall; the sanitizers that are
passes, clang's blocks (C9, I99), i386 (D29), riscv64, FreeBSD and mingw (G158), arm_sve.h's types.

**What changes.** The reader's reads change (keywords by the level, packed enums, attributes' notes: `ccl_reader_version/1`) and what the
lowering emits (`ccl_lowering_version/1`). No module changed. New files: library/ccl_fflags.pl, library/ccl_flags.pl, module/gen-flags.pl, library/ccl_tbuiltin.pl, library/ccl_ia32.pl, library/ccl_ia32x.pl,
library/ccl_neon.pl, module/gen-tbuiltins.pl, library/ccl_armdeps.pl, module/gen-armdeps.pl, library/ccl_wextra.pl, library/ccl_mv.pl, library/ccl_san.pl;
test/flow.sh's list has them. test/cpp.sh's loop of refusals changed.
