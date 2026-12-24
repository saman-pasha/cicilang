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

**What changes.** The reader's reads change (keywords by the level, packed enums, attributes' notes: `ccl_reader_version/1`) and what the
lowering emits (`ccl_lowering_version/1`). No module changed. New files: library/ccl_fflags.pl, library/ccl_flags.pl, module/gen-flags.pl;
test/flow.sh's list needs the two libraries. test/cpp.sh's loop of refusals changed.
