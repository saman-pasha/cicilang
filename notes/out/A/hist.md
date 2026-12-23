**The preprocessor's conditions and calls (A57 to A60, A62, A63).** `#if` had the reader's constant expression, and one that it did not fold
was false: `#if 2 || 1/0` and `#if 9223372036854775807 + 1 < 0` built another branch than clang's with no word, and `#if 1.0`, `#if "a"`,
`#if 1, 2` built. `pp_eval/2` is an evaluator of its own now, clang's by its precedences: 64 bits, dead operands, clang's 16 errors and 5
warnings. 450 conditions made by chance (10 files) have clang 23's values and words. `A(1, 2)` of `#define A(x) x` was built as 1: a call of
another count of arguments is clang's error, and the name stays an identifier. `_Pragma("pack(pop)")` counts in the run's stack of caps, and
`#embed` before C23 and in C++ has clang's extension warning.

**The program's own headers as one stream (A1, A4, A10, A13, A18 in part, A20, A22, A23, A28, A29, A34, A41, A43 to A45, A48, A49).** Until
1.6.195 a header of the program's own had three reads: its directives in the file's run, its text raw, and its text again under a configuration
of the includer's macros; what fell between them was mended form by form (0.298, 1.6.7, 1.6.104, 1.6.189, 1.6.190). The top run now runs the
header's text where its `#include` stands (`pp_stream_include/5`), and the reader parses those tokens there, in the scope that stands
(`ccl_stream_item/5`). `#undef` and `#define` between two headers' lines, `__COUNTER__`, a header included again under another `#define NAME`
and a header that ends inside a struct were wrong or refused, and are clang's. A line of such a text carries its file (I x 2^26 + L), so the
words of a file put in place stand at its own lines. In C++ the header's items are the unit's before the desugaring: a header's second
overload was lost, its functions `linkonce`, and `main` in a header no entry. 29 predicates that the stream makes dead are gone. The store
keeps an own header's items in the file's rows. SWI-Prolog's `pl-incl.h` under the probe's stubs: over 500 s without an end before, 13 s and
no word now, as clang's; `pl-thread.c`: over 900 s, 62 s now (a box with a load of six), and the answer is the safe part's own refusal of
`os/pl-buffer.h`'s line 175. Most of `pl-thread.c`'s time was not the read: each use of a macro read the whole file again for the lines
that define its name (`dr_file_defs/3`), and the walk of the macros' bodies went down each path of a name again (`dr_macro_has/4`).

**The tables' time (A36, A37, A39), pack caps (A11, A12).** `#define EOF 7` before `<stdio.h>` stayed 7 with no word, `#undef NULL` before
`<stddef.h>` left NULL undefined, and a guarded library header included again took its first value back. A name of the file yields to the
next table that defines it, and a definition of a guarded file that an older table went through is none (`pp_table_void/4`); the compiler's
`<stddef.h>` defines NULL outside its guard. A library header under `#pragma pack` laid its structs naturally: the cap is in the header's
configuration, and a cap that a library header leaves is a row of its table. While at it: a header found by `-isystem` with a relative
directory lost its macros to the stream's prescan (a fault of this round, mended; `lm6.c`, `lc1.c`).

**Typedefs' alignments (A24).** `typedef unsigned word; struct s1 {...}; typedef unsigned word __attribute__((aligned(8)));`: every later use
had the first alignment. The later declaration is a typedef of a name of its own, `word@2`. The try of 1.6.191 gave the name the aligned
type everywhere and broke the plain one's uses; this one keeps both.

**Static initializers (A42, A56) and unused definitions of a header (A40).** `char *s = 5;` at file scope was taken, in the file too; a
conditional of addresses, `1.5 > 1` and `!0.5` in a static initializer were refused. An unused static function of a header is lowered into
nothing, so its type errors and its warnings are said. Found beside them and mended: a string literal for a character array's member with
more items after it than members (`{ "abc", 1, 2 }` over `char buf[4]; int v[2];`) was refused in a function and gave LLVM a text that it
refuses at file scope; `if (0.5)` and `_Bool b = &x;` had no word.

**Templates (A6).** A format macro over a dependent argument stays a call for the instance. Beside it: a dependent call of a name that only a
later line declares, over a class of a namespace that has the function, called the later one of the file, a silent wrong answer
(`cpp_dep_adl_only/3`; `ft4.cpp`).

**Words (A7, A8, A14, A19, A30 to A33, A46, A47, A50 to A52, A55).** The own headers' tokens and text are asked as the file's; the notes of
the macros that write an undeclared name; 21 library functions; `#pragma clang diagnostic`; `void v;` at file scope and a prototype's two
parameters of one name; a macro's refusal at a name that a later line declares.

FOR THE MAIN SESSION. The reader's reads change (own headers in the stream, `own` rows of the store, coded lines, `#pack` and the tables' rows,
typedefs' names) and so does what the lowering emits: both versions rise. `test/reader.pl`'s k9, k12 and k184 are edited. Driver checks whose
expected words change, seen by reading test/driver.sh: line 2984, "a diagnostic of a row that an #include puts in place names the #include's
line": clang's and ours are now `./ipbad.inc:1` for `ipbad.c:3`; the check of `test/c/fmtuse_lib.c`: the note of `<string.h>` follows the error,
as clang's does. `library/include/stddef.h` changed, so every kept read of it is old.
