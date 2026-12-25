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

**A template's undeclared names (A54).** `template <class T> int t() { return nope; }` built where no instance was made. The definition is
asked now (`cpp_tmpl_names/1`), function templates, class templates and member templates, and what the walk cannot see is let pass: a base's
member, a block's using. The first text of the rule did nothing at all: its helper had the name `cpp_tmpl_item/4` of a predicate of
ccl_cpp_template.pl, whose clauses answered first. Probed over the 401 programs of test/cpp/run with templates of their own: none refused.

**Stops (A18, A21, A27).** A header whose last line has no `;`, and one that leaves a function's body open, said `syntax error: could not read
this item` or one error for clang's four: the tokens of the stopped item carry their files in the high bits of their lines, and the walks
that find the words compare lines, so a header's token stood after every token of the file, and the farthest line that the parse reached was
the largest number. Each stretch of one file's tokens has a number of its own in the text's order now (`dr_in_order/3`), and the farthest
line is by the text's order (`ccl_far/1`). The first text of the rule cut the item at the second file's first token and walked that alone;
it said the first error only, and area J's read that goes on found its place in the shortened list. A function defined in a block is its
declaration for the read that goes on. An enumerator's value before a stray `;`, bracket or keyword has clang's words.

**-isystem's headers (A39).** `enum { l3 = VAL };` in a header that `<...>` found in a directory of -isystem was 1 where clang has 2, the header
read by itself with the first header's VAL: a silent wrong value. Such a header is the file's text now, as -I's has been since 1.6.182, its
warnings unsaid. Beside it, faults of this round's stream, seen by the lists after the merges: a guarded header of a root or of -isystem
included twice was `redefinition of 'lg'`, and an own header's section that Mach-O refuses was said twice.

**clang's correction of a global macro's name (A5).** `println("x")` before the program's own println says `; did you mean 'printf'?` with the
note of printf's line; clang's edit distance finds rint as near to print, so with <math.h> it names neither.

**A second round, after stage 1.6.200.** The list's reductions were asked again over the merged tree, and 41 programs of two to five own
headers made by chance (`$M/scratch/A/r5/gen.py`: guards of three kinds and none, `#undef` and `#define` between the headers' lines,
`__COUNTER__`, `#pragma pack`, headers that include each other): each builds and prints clang 23's lines. What the asking showed:

- `#pragma pack` left changed by a header of a header was said for the file's `#include` alone; it is said in each header (`pp_pack_left/2`).
- A statement's stop in an item that names a typedef of another file, `static size_t f(void) { return 0 }`, was `expected ';' after top level
  declarator`: the read's table answers for the names of the stopped item (`dr_syn_item_types/1`).
- `print("a", t)` in a template over a namespace's own `print(F, s)` printed the macro's `a`: a silent wrong answer. An argument of a dependent
  type makes the call the instance's.
- A header with no guard, included twice, has clang's two notes of the `#include` lines and `unguarded header` (`dr_en_twice/4`).
- A NAME DECLARED TWICE IN A BLOCK. Asked for the notes above, `struct s { int a; }; struct s { int b; };` in a function's body built with no
  word, and so did 60 of 170 forms: enumerators, typedefs, tags and another kind of symbol in a block, a class and C++'s file scope
  (`ccl_scope_dups/3`, `ccl_scd_items/4`). The walk takes the place of the search for a block's `extern` declarations, which went through every
  term of each body with choice points, and of the desugaring's `cpp_kind_walk/3`. Beside it a valid C program was refused, since 1.6.7:
  `struct s { enum { A } m, n; };`, whose members hold the type each.
- A call of a function that a later line declares was held to the later type, and that declaration said nothing: `int g()` is what C90 declares
  there, and clang goes on so (`ccl_redef_implicit/0`, `ccl_implicit_calls/2`).
- `using std::swap; swap(b, o.b);` in a class's member `swap` called the member, a valid program refused (`cpp_block_used/2`); and a
  using-directive is transitive, through an unnamed namespace too (`cpp_dir_closure/3`).
- A C `for` whose declaration defines an enumeration used in its own declarators was refused (`fe1.c`), and a second declaration's two
  parameters of one name said nothing (`df9.c`).

**The preprocessor asked by its forms.** 120 files of one to twelve lines, each directive's malformed and rare forms, were held to clang 23
(`$M/scratch/A/r6/pg`), and four faults were worse than a word:

- VALID PROGRAMS REFUSED, in 1.6.195 too: a directive inside a macro's arguments, `F(`, `#ifdef Q`, ... `#endif`, `, 3)`, closed the call
  (`pp_pull_arg/3`), and a blank line between a macro's name and its `(` made the name no call (`pp_paren_next/4`).
- INVALID PROGRAMS BUILT, since 1.6.196: under `-w` every error of the preprocessor was dropped with the warnings -- `#foo`, a stray `#endif`, a
  macro's call of too many arguments --, and `cicilang -w` gave exit status 0 (`dr_pp_error/1`).
- A READ THAT ENDED AT THE FIRST STRAY CHARACTER: one `@`, one backquote or one string left open hid every later error of its file. The
  character is a token that fits no place, the item stops there with the words of the lexical stop's own walk (1.6.91), and the read goes on as
  clang's parser does (`pp_stray/4`, `dr_stray_stop/5`, `ccl_rc_stray/4`). The first form of the rule read the file's raw tokens past an open
  literal to the next quote, lines later, so that a name's note was lost: the raw reads end such a literal at its line (`dr_file_codes/2`).
- The words that were missing: of `#line`, linemarkers, `#include`, `#define`, `#assert`, `#ident`, the pragmas, `_Pragma`, poisoned names and a
  guard whose #define names another macro; `_Pragma(STR(x))`, whose string a macro writes, was refused by the first form of its rule and
  found by the merge with area D, whose `_Pragma("message")` expands the operand.

A call of an undeclared function in a file's initializer was `use of undeclared identifier`; it is C's implicit declaration, for the rest of the
file, and the initializer is no constant (`ir_rc_ginit/2`). In a statement of several lines its word stood at the statement's line.

After the merge with area D the four compared again: the read's word of a call in a sizeof and the lowering's were two (`ig4.c`); area D's own
walk of the lexical stop in C++ (`dr_lex_cpp_plain/3`) is the stray character's too, since six of its files said `could not read this item`
under the new rule until then.

Area D wrote a walk of C++'s names declared again in the same hours. Both stay: this one knows an unguarded header and each name's own line,
that one a class's functions, templates and aliases, and an error that both say at one place is said once (`ccl_scd_merge/0`). The merge
also doubled a header's chain of inclusions, whose note then named the later one (`iw5.c`).

A VALID PROGRAM REFUSED, found while a leftover of the names declared twice was read again: `int k = sizeof(struct s { char c[3]; }); struct s l;` was
`variable has incomplete type 'struct s'`, since no pass saw the definition inside the expression, and a second definition of s was built. The
read's tree declares the tag before the statement (`ccl_tag_lifts/2`); C++'s words of a type defined in a type specifier, a parameter or a function's
result are said. Its valid twin met two more: a declaration as a statement's part in C++, `if (n) int z = 1;`, `could not read this item` until then;
and, after the merge with area B, every C++ object of a record of no name, `struct { int a; } g;`, refused as an anonymous record: `dr_group_braces/4`
was asked with its last argument bound, so that its first clause did not take the record's own brace. No fixture of either area had such an object.

The merge with area B: its lexer has a literal left open as one token of the line's rest, whose warning this area's `pp_stray/4` said a second time;
and `''` is a literal's token, whose word is `pp_lit_words/2`'s, but -E's. This area's own reading of a bad escape is gone, area B's stands.

FOUND BESIDE, IN 1.6.195 TOO, NOT MENDED: two of C's vectors, text that LLVM refuses: `$M/out/A/found/extvec_condition.c`, `c ? a : b` over ext vectors, and `boolvec_compare.c`,
`a > 2` as a vector of _Bool.

**After the merge of area P.** Its named tables keep an entry a name, and the state that an unused function's walk puts back was each key's
value alone: a struct that such a function was the first to name had its mark and no definition, and a valid program was refused by LLVM.
What an entry held before is kept during such a walk (`ccl_undo_note/2`; `hu6.c`).

**Atomics, beside the list.** The search for a form that is not lowered yet met `__atomic_fetch_max`, `__atomic_clear` and
`__atomic_test_and_set`, valid C refused as undeclared functions: done, with C11's names and the type of an atomic built-in's value for `auto`.

FOR THE MAIN SESSION, THE SECOND ROUND. The driver gate's checks of 1.6.91 to 1.6.103 that take the first `error:` line of a stray character's
file hold (89 of their programs asked again), and the count in `cicilang: N error(s)` of such a file is higher, since the read goes on. A check that
holds a whole output of a file with an `@` in it may see clang's later lines. `test/reader.pl`'s k71 reads by the door, where no build goes on:
the stop is `lexical` as before.

FOR THE MAIN SESSION. The reader's reads change (own headers in the stream, `own` rows of the store, coded lines, `#pack` and the tables' rows,
typedefs' names) and so does what the lowering emits: both versions rise. `test/reader.pl`'s k9, k12 and k184 are edited, k184b is new: it is what
catches copy A38, which no word and no value shows; k184c is new too, over five headers added to test/c/syslib/include (lk_lp.h, lk_lpop.h,
lk_lg.h, lk_l1.h, lk_l2.h): a library path's tables, copies A52, A53, A54 and A95 (`python3 $M/out/A/rkc.py k184c A52`). Driver checks whose
expected words change, seen by reading test/driver.sh: line 2984, "a diagnostic of a row that an #include puts in place names the #include's
line": clang's and ours are now `./ipbad.inc:1` for `ipbad.c:3`; the check of `test/c/fmtuse_lib.c`: the note of `<string.h>` follows the error,
as clang's does. `library/include/stddef.h` changed, so every kept read of it is old.

**The round of 1.6.218: real header trees read as the program's own.** The list was done, so the area's first rule -- a program's own header is
one text with its includer -- was asked of other people's code: the headers of glib, Python, freetype, OpenSSL, libxml2, Perl, PHP, Ruby, zlib,
node, ICU and Go's cgo, copied and given by `-I`, a file over each, clang 23's words beside ours. What they found, each with a reduction of its
own in `test/c/group196/A`:

- A header that `<...>` finds in a directory of `-I` had its library headers read cold, one after another, and its `#error` ended the
  read; the scan before the run follows it and its error goes on (`ccl_pp_prescan`, `st22`, `st23`, `pe3`, `pe4`).
- `typedef char gchar; printf("%s", (const gchar *)p)` said `'const gchar *'` beside `'char *'` under -Wformat, in 1.6.195 too
  (`dr_uattr_tdptee/2`, `fmttd1` to `fmttd3`).
- A `#define` or an `#undef` inside an item -- a struct's body, before an `else` -- stood in the output as a token: `syntax error` over a
  valid program (`pp_mid_item/1`, `dirin1` to `dirin3`). An `#include` inside an item of a header that its guard keeps out was
  `instantiation_error`, since 1.6.196: the answer's open end was taken for the header's output (`pp_splice_include/4`, `incin1`, `incin2`; perl.h).
- A comment that a directive's line opens and a later line closes was text after the directive's end, and a quote in it a literal
  (`pp_dir_comments/2`, `dircmt1` to `dircmt3`).
- `__extension__ _Static_assert(...)` was refused at file scope and in a block (`ccl_ext_sa//0`, `extsa1`, `extsa2`), and `__cdecl`, `__stdcall` and
  their kin, which clang ignores with a word on this target (`ccl_attr_word/1`, `cconv1`, `cconv2`).
- WRONG WITH NO WORD SINCE 1.6.196: `__builtin_LINE()`, `std::source_location::current().line()` and an assert's line in the program's own C++
  header gave the coded number `I*2^26+L` (`cpp_src_line/3`, `srcln3` to `srcln5`). In C the five built-ins are constants, in a static
  initializer and an array's bound too (`ccl_srcloc_lit/4`, `srcln1`).
- An assumption's side effects: a const or a pure function has none, a volatile read has one, the word at the macro that writes the
  assumption, and C++'s `__builtin_assume` said nothing (`ir_assume_effects/1`, `assume1` to `assume3`).
- WRONG WITH NO WORD: `_Generic(__atomic_test_and_set(&c, 0), _Bool: 1, default: 2)` took the default, and at C23 an object of `_Bool` no `bool:`;
  the two were two types (`ccl_type_canon_/2`, `booltype1`, `booltype2`). `_Generic`'s operand with an effect, written by a macro (`genmac1`).
- The errors of headers three deep stood in the order of the headers' names (`ir_rc_order/2`, `sm5`), and a const member's note was
  looked for in the file (`dr_member_place/5`).

**The function's own name.** `static const char *s = __func__;` was `not lowered yet`, and behind it `sizeof __func__` was 8, a pointer's, in
C, wrong with no word: the name was a pointer everywhere. It is an array of const char (C17 6.4.2.2), as a string literal is under `&`,
`typeof` and C++'s `auto &`, where `&"abc"` was refused, `__typeof__("abc") x` had a pointer's size and `auto &z = "ab";` was refused, at file
scope a reference to a pointer. Outside a function it is empty, with clang's word (`ccl_own_name_codes/2`, `ccl_literal_type/2`,
`ccl_name_outside/2`; `fnname1` to `fnname9`, `littype1` to `littype5`).

**C++'s constexpr and static references, met on the way.** `constexpr int &r = g; r = 7;` was refused, the reference's object taken for const
(`ccl_constexpr_fold/2`); `int &&rr = static_cast<int &&>(g);` and `reinterpret_cast<char &>(l)` at namespace scope were `not lowered yet`
(`cpp_static_ref_named/2`, `ir_gconst_t/5`). `cxref1` to `cxref5`,
`statref1` to `statref4`.

**The broken copies that no line caught (`copies-missed-1.6.209.md`).** A22, A29 to A32, A39, A40, A64, A67, A104, A120, A136, A146, A231, A233 and A234 have
a fixture that catches each. A35's note is another area's rule now and A84's guard -- a template's name let pass where the program has a
using-directive -- held no program: both are out of the code or the list. A113's clause was a second one of a rule that a later step wrote
whole: the clause and its `ccl_atomic_result/1` are gone, the copy breaks the other. Two copies of this round, A250 (the headers' cold
reads, a cost and no word) and A261, are out. A37, A52, A53, A54 and A95 are caught by test/reader.pl's k184b and k184c alone, as their lines say.

FOR THE MAIN SESSION: the reader's reads change (constexpr references, literals' types in `typeof`, the calling conventions, the function's
name outside a function, the directives' comments and the #include inside an item) and so does what the lowering emits.

**Old-style definitions, and what the trunk had meanwhile.** GNU's style of an old definition, the type on a line of its own, had its word and its
undeclared parameter's error at the type's line, the word before the body's (`ir_name_line/3`, `ir_knr_taken/4`, `knr1` to `knr4`). Four rules
of this round were written by areas B, C, E and J at the same time -- `main`'s own rules, `__func__`'s word outside a function, an `auto` reference to a literal and
a static reference that its class initializes --; the merge kept the trunk's, with what each lacked: two such names on one line and their value in
`sizeof`, an old-style `main`'s one parameter, a deleted `main` (`fnname7`, `knr2`, `mainc`).

**A source file's text.** The warnings that clang says by default and that no file of the library names were listed from its diagtool, and the lexer's
among them asked: the fourth probe was a file of Windows. `#include <stdio.h>` with a `\r` at its end had `extra tokens`, a macro's body that a
backslash and `\r\n` continue was a `lexical error`, a file with a byte order mark was refused at its first line, and the text after a null character
was no part of the program, with no word: atoms end at one. Each was so in 1.6.195. The text is read by one predicate now (`pp_read_text/2`), by the run, the reader
and the driver's walks alike. Beside it, the default words of a file's rare characters: Unicode's white space, the characters that look like a
punctuator or like nothing, null characters, and bytes that are no UTF-8 in a literal, a character constant of which was refused (`pp_rare_char/3`,
`pp_lit_words/2`; `crlf1` to `crlf3`, `nulch1`, `badenc1`, `badenc2`, `unichr1` to `unichr4`).

**Conditions.** `#define HAVE_FOO defined(FOO)` with `#if HAVE_FOO`, a common form, was refused where FOO has a value, `defined(1)`, and before 1.6.196
its group was left out with no word (`pp_toks/6`, `pp_def_warns/2`, `defmac1` to `defmac5`); a stray `#elif` left out the lines to an `#endif` and the
errors among them (`pp_skip_group/3`, `strayelif1`, `badcond1`); and a form feed after a directive was a token (`pp_ws/2`, `formfeed1`).

**A corpus of a neighbour, read.** The C++ sources of ZiguratIP (a copy, `-fsyntax-only` alone) found one regression of 1.6.214's: the types that a template's
body names were asked in a member function defined out of its class too, where `word_t` is the class's own typedef, and nine good files were `unknown
type name`. Such a body is not asked (`cpp_rc_unk_body/4`; `oolnames1`, `oolnames2`).

**Declarations in blocks, a header's functions, static by an earlier declaration.** The probe of `-Wstatic-in-inline`, a default word that a header of the
program's own never had, held a file whose `static int f7(void);` stands before `inline int f7(void) { ... }`, and the link failed: a definition with no `static`
after a static declaration was a strong symbol, in C and in C++, so that two units with one helper of a name did not link (`stfirst1` to `stfirst7`). Its words
under `-Wall` led to `{ extern int k(); k(3); }` and from there to a wrong value with hardly a word: `{ double sqrt(); printf("%g", sqrt(4)); }` after <math.h>
printed 1.73205, the argument an int, since a block's declaration, and a file's after a header, took no prototype from the one before it (`blkproto1` to `blkproto8`);
and `int getenv(int);` after <stdlib.h> was taken with no word (`libtype1` to `libtype3`). That rule was held to every declaration of 47 C headers written again,
4903 in two modes: none is refused. A look-alike of a semicolon in a directive said a word that clang does not, and a number's suffix past ASCII was
spelled by its bytes (`unichr5`, `unichr6`).

**The pragmas.** The last of the stray character's record was `#pragma GCC dependency`; asking what else a pragma says found that most of them did nothing. 346
forms were held to clang 23, in C and in C++. WRONG WITH NO WORD, in 1.6.195 too: `#pragma options align=packed` and `#pragma align=packed` left a struct its
natural layout (8 bytes for clang's 5); `ID(_Pragma("pack(1)") struct s {...};)`, a pragma in a macro's argument, was dropped as the argument was expanded; and
`#pragma clang section` left each object in its own section. VALID PROGRAMS REFUSED: a header of `_Pragma("once")` included twice, `redefinition of 'w'`, and a call
through `#pragma redefine_extname`, which met the link. `_Pragma` had seven roads of its own and now has the directive's one (`pp_pragma_run/6`); the words of the
malformed ones, clang's marks of a macro, its regions, GCC's dependency and the rules of a loop's pragma are library(ccl_pragma), 335 of the 346 forms as clang's
(`pgop1` to `pgop3`, `pgfx1` to `pgfx4`, `pgwd1` to `pgwd5`). A choice point of `pp_spell/2`, whose last clause spells anything as nothing, made the first text
of the rule say `expected string literal` of a good line: a fault that was asked again met the line without its last token. In -E a poisoned name ended the text.

**A braced temporary through a scope.** The lists over the merged trunk had one line that was not clang's, `ft5.cpp`: `n::s{3, {4}}`, `t{3, 4}` of a using-directive,
`gs{9, {1}}` of a typedef were `no matching constructor for initialization of 'n::s'`, valid programs, since area J's rule of the parenthesized form (24 December,
22:44); the rule of a braced aggregate knew a plain name alone (`cpp_braced_agg_named/2`, `nsagg1.cpp`).

**String literals in constants.** The broken copy A46 was caught by nothing since another area's rule of a truth value: the clause is out, and asking what it had held
found `long l = (long)"abc";`, `_Bool b = "a" + 1;`, `_Bool c = (_Bool)&x;` and a label's address for a static `_Bool`, valid programs that were refused, and a weak
object's address for a `_Bool`, which gave LLVM a text that it refuses (`ir_glval/4`, `ir_gtruth_const/2`, `strcon1` to `strcon4`).

**Scopes of C's tags.** `{ struct s { int a; } x; } struct s y;` and `sizeof(struct s)` in another function took the block's definition, invalid programs built, and a
block's `struct n *h; struct n { ... } a; h = &a;` was refused where another function had its own `n` (`ir_btag_escapes/2`, `ir_btag_later/4`, `tagscope1`, `tagscope2`); the
note `forward declaration of` stands at the mention that C's scopes give, a function's parameters', a statement's header's and a record's braces, which are none
(`dr_en_tag_scope/8`, `tagfor2`). Asking the same of a `for` found valid programs refused since long: `for (struct s { int a; } x = {1}; ...) { struct s y = x; }` was
`variable has incomplete type` in C, and two such loops of one tag one class in C++ (`ccl_cleanup_for/6`, `tagfor1`, `tagfor3`). A record defined in an enumerator's value
lost its place in the read's constants (`tagscope3`, `tagscope4`), and the words of a block's tag showed the lowering's own name, `'struct w.local_2'` (`localtag1`).

**C++'s statements that begin with a type's name.** `if (n) T x = 3; else std::string s = "a";`, a loop's and a case's too, was a syntax error where the type is a name
(`ccl_sub_decl_ahead//1`, `subdecl1`, `subdecl2`); `L: typedef long T; T z = a;` was `unknown type name 'T'` (`cpp_label_type/3`, `labdecl2`), and C's declaration after a
label had not clang's word of a C23 extension (`labdecl1`).

**A block's enumerator that is no constant.** The old fixture `sh6.cpp`, one of the net's OTHER lines, was built: `enum { t = four(), u = t + g(1) };` in a function, over a constexpr
`four` and a plain `g`, had no word, a class's neither, where the file's had (`cpp_block_enum_check/2`, `cpp_member_enums_check/2`); a scoped enumeration's and one's of a written
type is `enumerator value is not a constant expression` (`cpp_enum_nc/2`, `blkenum1`).

**The file's end in the middle of an item.** Twenty-three truncated files, 3 of them clang's: a missing `}` said the brace alone and none of the undeclared names before it, and `int a = 3`,
`struct s { ... }`, `enum e { A,`, `{ 1, 2` at the end were `could not read this item`. Each brace that is open has its error and its note, a record's and a list's the
semicolon after it, the item is read again with them closed, and these words come after the others of the last line (`ccl_rc_file_end/2`, `synend1` to `synend10`). From
the same probe: C's declaration as the body of an `if`, an `else`, a `do` or a loop and in an operand's place, `(int) = a;`, an `else` and a `do` with no body, and a brace where an
operand stands, which clang's parser skips, so that the block stays open (`synbody1` to `synbody4`).

**A corpus read.** The C files of a Go toolchain's sources, 102 of them, read with `-fsyntax-only`: 99 as clang, ownership words aside. The others gave: an asm label's argument was taken
whatever it was, `__asm__("" G ".x")` over a G that nothing defines (`ccl_asm_label_of//0`, `asmlab1`); a function declared again with another type took the later type for its calls,
where clang keeps the first (`ccl_redef_keep/2`); a call of a library header's function with too few or too many arguments had no note, and clang's own builtins of a type that
only their header gives have none, found over 2554 functions of glibc's headers (`dr_lib_quiet/1`, `callcount1`). The third is the safe part's word of a function that may longjmp, taken as a value.

**Smaller.** The note of the macro that writes a computed `#include` that is not found (`dr_inc_macro_note/2`, `im1`, `im2`); C++'s tag of another key and an enumeration of the other scope,
which are two declarations that clash (`tagkey1`); a static function defined in a block has no word of its `static`; `sizeof(struct later[])` is an array of an incomplete element.

**A second corpus.** zlib's sources and the base64 library of a Python package, 68 files, 35 of them pieces that no compiler takes alone, which hold the recovery to many errors. zlib
was clang's but for the safe part's stops. `#include <Python.h>` in a file and in its own header after it was a fatal error at the header's line: nothing of the program after a fatal error
is entered now, and the preprocessor's words before it stand in the text's order (`dr_words_due/3`, `lostinc1`). A block's typedef named after its block, `T *x;`, was built (`ir_ut_left/3`, `tdscope1`).
The file's end is its last line, whatever comment stands there, and a brace that a header leaves open has its note in the header (`dr_last_line/2`, `synend12`, `synend13`).

`size_t n = *s;` with no header, a third of the words of those pieces, is clang's `did you mean 'sizeof'?` and the names after it undeclared (`ir_rc_size_typo/2`, `sizetypo1`).

**A header's name.** The preprocessor's examples of the standard and forms beside them. `#include_next "own.h"` in the program's own file, which clang builds after its warning, was a fatal error
(`pp_primary_file/1`, `incnext1`). `#include " own.h"`, `<stdio.h >` and `"own.h;"` have clang's `did you mean 'own.h'?` and are read, an angle include of a header beside it is read after its error in an own
header, in C++ and under -E too, where the build stopped, and its error stands in the text's order; each word of a name that macros write has the notes of all of them and the scratch space's
(`pp_missing_found/4`, `pp_inc_chain/1`, `inctypo1` to `inctypo4`). `-M` over a file with an #error exited 0 and said nothing, and `-E -o FILE` left its file after one (`dr_preprocess/2`).

**A hang.** The far lists over the merged tree found one of this round's own making: `void m3(int); int k(void) { int m3(); ... }`, a block's declaration of no prototype after one that clashes, asked the
kept type of `ir_seen_fn_type/5` with no parameters and walked an open list for ever (`blkproto2`). It takes the kept declaration's now.

**A definition of an empty list.** `int f(int); int f() { return 1; }` was built; C17 6.7.6.3/15 and clang refuse it, a library header's prototype before it too (`ccl_redef_empty_def/3`, `emptydef1`). Beside
it four words of old-style definitions and their notes (`emptydef2`).

**#embed and the program's end.** clang's reading of #embed was taken from its source: its parameters, their faults, `clang::offset`, `--embed-dir=`, the lookup that asks no -I's directory (`pp_embed_lex/6`,
`embed1`, `embed2`), and the operands of `__has_include` and `__has_embed`, of whose 24 faulty forms 22 said nothing or another word (`pp_has_lex/4`, `hasinc1`). `clang::offset(1)` had put the whole file in
silence. A file that no directory holds ends the program: the lines after it are not read and the words of what stands before it are said, in an own header and inside an item too, where an own header's
missing include had lost every word before it (`pp_cut/4`, `ccl_rc_cut_end/2`, `embed3`, `cutinc1` to `cutinc5`).

**A record of no name.** A probe of the words beside the program's end met `no member named 'k' in 'local_2_tc5nly'`: C++'s words had the desugaring's own names of a block's and an object's record of no name, and C's lost
the scopes of a member's. Each is clang's now (`dr_unnamed/2`, `unnamed1`, `unnamed2`).

**Valid programs that the stages had refused.** The lists over the headers' lines met `struct A : lk::s { };` of a namespace of the program's own header, refused in the trunk itself since a rule of 1.6.214 asked the file's own
tokens (`nsbase1`), and a net of a new kind found the next: each program of `test/cpp/run` and `test/c/run` with what stands before `main` in a header of its own, or in three (`split.py`, in the scratch), against clang.
`P s{0};` in a class with a constructor was refused, two old fixtures with it (`dmiagg1`). The old fixtures' net named a third of this round's own making: a program of one line, `namespace n { ... } struct s { ... };`,
was `extraneous closing brace` (`synend14`).

**A function whose last `;' is lost.** A probe of a macro in an initializer, `int HV2 = SQ(5) return HV2;', was `syntax error: could not read this item': the walk of a stopped item took a `)' for a statement's end only where the
next word stood on a later line. The general rule for the ends -- a group, a call, a list's `}', a lambda's body, `true', `nullptr', `this', an asm statement, a qualified call -- came first, and with it a net of a new kind
(`errnet.py', in the scratch): every program of `test/c/run' (225) and of `test/cpp/run' that includes at most <cstdio> (some 210 of them), the last `;' of each function gone, its words against clang's. Of the first 60 C
programs 7 differed, of 163 more 14, of 92 C++ programs 16 and of 120 more 18; what is left are words of other rules that an error hides or orders. The faults were FALSE STOPS: valid text that the walk took for one, so that a
file with one missing `;' had three errors, or lost the one that it has -- `if (x) (void)x;', `_Alignof(struct P)', `_Generic((x), int: 1)', C23's `constexpr int k', asm goto, `for (auto it = w.begin(); ...)', `mutable -> int',
`f(p->a, E{2})', `int{7}', `sizeof...(Ts)', the body of `extern "C" int f(int x) {'. A string literal under an operator and a faulty number's macro notes came of the same probes.

**Words of valid programs that no fixture held.** The same net showed warnings that clang++ says by default of the run fixtures and cicilang++ did not: C++20's implicit capture of `this' under `[=]', C++17's `[=, this]', a literal
operator's suffix after a space, a cleanup attribute's qualified function; and a probe of the third met a valid program that stopped with cocolog's `type_error', a literal operator called by its name.
The run fixtures themselves, unchanged, are the net's third form (`errnet.py -m none'): a default argument's braces and C's `[[_Noreturn]]' said nothing, and the probes beside the first met a friend's default argument that
clang++ refuses.
A qualified call's probe, `S::T(3) }', showed that a scalar's cast to a plain struct built with no word before C++20, and that C++20's own `static_cast<T>(5)' was refused (`plaincast1', `plaincast2').
The lists of the other areas, asked over this tree for every topic that the walk's words reach (254 lines), named one valid program that the tree refused, two lambdas with an `enum class' of one name, and the reduction beside
it one that the trunk refused: `auto z = Y::q;' after another scoped enumeration with a q (`enumsame1').

**A constant initialization that was none.** The last word that the net of the unchanged run fixtures left, `-Wconstant-evaluated', led to values: a probe of each place that is manifestly constant-evaluated printed 3 for 2
elements, 4 for an enumerator of 3 and the else of an `if constexpr', and beside them every object of static storage that a constexpr function initializes and that is not const was made at run time -- `extern int a; int b = a; int
a = sq(3);' gave b 0 for clang++'s 9, silently, in every version. Both are the evaluation's now (`cpp_static_constant/6', `cpp_ce_value/2'; `statinit1', `statinit2', `constev1' to `constev5'). The fold took the words of the
initializers away with it, as it had always done for a constexpr object: the initializer is lowered for its words alone where it is folded (`foldwords1', `foldwords2'). One comment written in the middle of a line dropped a clause,
which three probes looked for elsewhere: the rule of 0.58 stands.

**std::to_string called the program's.** A fixture's own `is_constant_evaluated' beside std's was `no matching function', and the probe beside it was worse: a program's `std::string to_string(int x)' that calls `std::to_string(x)', a form
that many programs have, called itself until the stack ended, in every version since 0.221's rule of the qualified calls. The library's function of the same parameters has its own symbol now (`cpp_fn_defined/4', `ownstd1', `ownstd2').

**Two blocks that define one enumeration.** The old fixtures' net stopped this round's push with one word, `cast to incomplete type', of a rule of the trunk over this area's scopes of the tags; the forms beside it, `{ enum K { L = 2 } k = L; }' in two
blocks and two `for' heads of it, were refused in the trunk itself (`enumagain1', `enumagain2').
