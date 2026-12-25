# Area B: clang's words in C, I: what 1.6.125 and the macros' words leave

- A LITERAL TO ITS CLOSING QUOTE, AND ITS WORDS BY CLANG'S LITERAL PARSERS (B131, B127, B101, B112, B174, B175, B8). `FIRST('', 1) +
  FIRST('', 20)` over `#define FIRST(x, y) y` printed 20 with no word: the native lexer read `''` on to the next quote. A line
  whose tokens hold a quote or a prefix's letter that begins no literal is lexed by the DCG, which takes a literal whole
  whatever it holds (`ccl_odd_lit/2`), and one that nothing closes to the line's end. The words are one walk of the literal
  (`pp_lit_words/2`), held to clang 23 over 17 literals at C17, C23 and C++23: errors for `L'ab'`, `u8'ab'`, `'é'`, `'\u0041'` below
  C23, `\x` with no digit and kin, where the build said `lexical error`, `expected expression`, two false warnings of `'\u0041'` or
  nothing. `test/c/run/uniname.c` names `\N{LATIN CAPITAL LETTER B}` and `\N{NULL}`, which clang takes at C23 alone: it has a `.std` now.
- THE LITERALS WHERE THE MACROS PUT THEM (B60, B61, B62): the driver's walk reads the file's tokens in the preprocessor's mode,
  spelled, with the bodies in place, `#` and `##` done. An argument that a macro drops or makes a string says none, a kept
  constant's word has no note of the argument's level (clang's checkRangesForMacroArgExpansion), an escape's has each.
- `#` AND `##` IN A BODY (B5, B6, B97), THE BODY IN FORCE (B7, B96), WHOLE STATEMENTS (B50): `dr_macro_hash/6`, `dr_tok_file/2`'s file for
  `dr_macro_at/3`, `dr_stmt_window/3`. A `LOG(f, ...)` macro over `printf(f "\n", ##__VA_ARGS__)` said no word of its format.
- A CONTINUED LINE (found with B62): the reader's lexer takes no backslash outside a directive, so the file's tokens that the
  driver reads ended at the first statement written over two lines with one, and every word that they confirm or place was lost
  from there; and the run gave each token of the joined line the first line's number, `__LINE__` too.
- THE PROGRAM'S OWN HEADERS (B57, B58, B59), a comment's end that a backslash splits (B64), a raw string over lines (B65), a logical
  not after `return` (B150). Found beside them: `-w` lost the error of a literal, `"\xfff"`, and the program was built; the
  words of the literals after an `#include` that finds no file were said before the fatal error.
- STALE in the record: B13, B53, B63, B88, B92, B9, B10, B32, B33, B43 (the probes are clang's as they stand).
- A SPECIFIER WHERE NONE OF ITS KIND MAY STAND (B86, and the class: 40 forms asked of clang), `volatile` alone on a tag's declaration, said
  with no place (B85), AN ATTRIBUTE AFTER THE DEFINITION and `hot` beside `cold` over two declarations (B87, B89): the file's tokens, C's
  (`dr_spec_faults/2`, `dr_attr_redecl/2`). Each was built with no word.
- C++'S RECORDS OF NO NAME AND A MEMBER THAT DECLARES NOTHING (B54, B55, B56, B114, B117): `dr_anon_records/2`; the reader stopped at the
  first such record and at `typedef int;` in a class. Found beside them: a class's `enum K : int;` said `declaration does not declare
  anything`, a false warning.
- A CHAINED COMPARISON (B103), an error by default that a flag makes a warning. AN ATOMIC BUILTIN'S TYPE with no lowering (B173). A NULL
  POINTER CONSTANT THAT IS NO LITERAL ZERO (B167): `int *p = 1 - 1;` in a function was refused, `plain pointer not consumed`, and clang's
  -Wnon-literal-null-conversion had no rule.
- WHERE A VALUE'S WORD STANDS (B120, B34, B143, B36, B133, B152): a value of a declaration, a call's argument, a return, an assignment
  is asked of the file's tokens with the macros in place, by its site and by its number at the site (`dr_vp_*`), and an operator's word
  by the operator's own token (`dr_op_*`): `char a = 300,\n b = 400;` said the statement's line for both, `x = (y\n == 3);` the first.
- THE CLASSES BESIDE THE ITEMS: `int *p = 0 * 0;` and kin by C's integer constant expression, a floating constant in an integer, an
  enumeration converted to another in C, `x = -x` over an unsigned of the same width, a shift assignment, a comparison out of a type's
  range, a switch's empty range, an empty format, a format in an operand that is not evaluated, _Generic's operands, a packed member's
  address, a label's attribute, `va_start` of a parameter that is not the last, `nonnull` of a prototype, `__sync_*_nand`,
  `__builtin_cpu_supports`, an array's bound that folds in a static assertion (B141, B142, B148, B151, B154, B155, B157 to B162, B164,
  B166, B168 to B170, B2, B3, B4, B48, B49, B51). Each was built with no word, or with a wrong one.
- FALSE WORDS TAKEN OUT: two words of a value that a macro's body writes, a size word in `sizeof(memset(...))`, a nonnull word in
  code that nothing reaches. FOUND BESIDE THEM: the file's tokens of an attribute inside a namespace's or a linkage specification's
  braces said nothing after this area's first commit; the read keeps the preprocessor's flag now (`attrns1.cpp`).
- A CALL WHOSE RESULT IS TO BE USED (B134, B135, B136): clang's isUnusedResultAWarning over every form -- a comma's right operand, a
  statement expression's last, an integer's cast, a conditional's last arm, `&&` and `||` -- and getUnusedResultAttr's three places, the
  callee's declaration (a pointer's, a member's), the result's tag, its typedef. 41 forms asked. FOUND BESIDE IT: a pointer's `const`
  said a function's word; `struct [[nodiscard]] S { ... } f(void);` marked f; a loop's empty body was said before the later words of its block.
- A DEPRECATED NAME IN C (B72 to B84, 13 items): in what the read folds or drops, in the program's own headers' declarations, of types
  of no name, through a typedef of the tag, by place in lists that elide braces and in compound literals, beside the same name that a macro
  writes, and by the declarations before the use alone.
- C++ (B1, B99, B100, B149): a captured array's size words, a reference's object unknown, a lambda's and a global's words in their place.
  FOUND BY B1'S PROBE, A MISCOMPILE WITH NO WORD: a lambda captured an array by copy as a pointer to it -- `[b]() mutable { b[0] = 'X'; }`
  wrote the outer b, and a later write of b was read through the closure. It is copied whole now.
- THE TRUNK'S STREAM OF THE OWN HEADERS (area A) replaced the record of their live lines that this area's header words read; the words
  take the run's entries and their skipped groups now (`pp_own_entry/1`).
- A TEMPLATE'S INSTANCE (B26, B146, B25 and B38 in part): clang's note of what asked the instance under its first word, at the call's own
  line, with the chain of the instances whose bodies asked it. What clang says at the template's definition is left.
- `int x[static 3]` (B153): a null pointer and an array too small, by the declaration's tokens. <limits.h> (B12): each #define on clang 23's line.
- `strncat`'S SIZE IN C++ (B93): clang's rule of 1.6.125 was C's alone here by a guard with no reason written; the guard is gone.
- THE C LIBRARY'S NAMES DECLARED BY HAND (B95): `vprintf` was the record's one name; clang was asked of the C library's 2920 -- 46 more
  had no word, the seven over a FILE have a word of their own, a block's declaration had none, a static function's and an ISO level's GNU
  names had one that clang does not say. FOUND BESIDE IT: `int free;` at file scope was built, where clang refuses it.
- TWO MISCOMPILES WITH NO WORD, AND A VALID PROGRAM REFUSED, found by a K&R definition of a builtin's name: `int r(x) char x; { return x; }`
  called r(300) gave 300, clang 44; `float x` of a K&R list was a double in the body; and GNU C's `float q(float); float q(x) float x; {...}`
  was `conflicting types for 'q'`.
- A TAG THAT A PARAMETER LIST DECLARES (B94, -Wvisibility): by a walk of the unit's items with the scopes of the open lists; no word before.
- TWO CALLS OF ONE MEMORY FUNCTION ON A LINE (B98, B97 in part): each word finds its own call, by the program's own name of it and by the macro that wrote it.
- WHERE A WORD IS SAID (B40, B41, B42, B52): the name of C's _Bool is asked of the macro `bool` as clang says the word; a conversion's word
  is said where its full expression ends, so a directive's word among the statement's lines comes first; a nameless typedef's after the token past it.
- THE WORDS OF DESIGNATED BIT-FIELDS (B102) in the written order, nested lists' too.
- A DECLARATION THAT NAMES NO TYPE (B163), clang's word where the read stops.
- NEW-EXPRESSIONS, MEM-INITIALIZERS AND PARENTHESIZED AGGREGATES (B18, B19, B20, B35, B116, B121, B122): each word at its value's line; `new P{1.5, 2}`
  and `new int[2]{1, 2.5}` narrowed with a warning alone. FOUND BESIDE THEM: `Q q{303}` over `Q(signed char)` narrowed and was taken; two
  valid programs were refused, `constexpr double d = 2.0; float x{d};` in a block and `const int k = 3; static int s = k;`.
- A DEFAULT MEMBER INITIALIZER'S WORDS (B21, B22, B23): at the class, in each constructor, and at the first use of an implicit one with clang's
  note, by Sema's stack of what is being made (held words after it).
- A MEMORY FUNCTION OVER A CLASS (B90, B91): clang++'s `-Wdynamic-class-memaccess` and `-Wnontrivial-memcall` with their note. FOUND BESIDE IT, TWO
  SILENT MISCOMPILES: a class whose base or member has a copy constructor of its own was trivially copyable to the traits -- `std::vector`'s growth and
  `std::copy` moved its bytes and called no constructor --, and `new B[3]` of a class whose base has a default constructor constructed
  nothing (clang prints 7 7 7, 1.6.195 0 0 0). The traits ask each operation of its parts now (`cpp_special/3`), what may throw of the bases too, and
  an array, a reference and a const object are asked as the standard has them.
- A HEADER READ TWICE says the words of its text at each `#include`, the later ones after their own `In file included from` lines (`hdrtwice.c`).
- C++'S `nodiscard` AND `deprecated` (B67, B68, B69, B70): on functions, members, constructors, conversion functions, operators, classes, enumerations and
  data members, in clang++'s words; they were read and dropped. FOUND BESIDE THEM, A SILENT MISCOMPILE: a class's value that nothing takes was never
  destroyed -- `lock(m);` over a function that returns a guard kept the lock, and each such call left its object's memory --, in every version;
  and a call as a place or bound to a reference asked none of its function's attributes, GCC's `error` among them.
- C++'S ABSOLUTE VALUES (B46): `-Wabsolute-value` over the functions of C linkage and the builtins, with clang++'s notes of `std::abs`.
- THE CANDIDATES OF A MEMBER FUNCTION AND OF A FUNCTION TEMPLATE (B14, B125, B126, B137; the free functions' and the constructors', B15 and B124, are area J's):
  clang++'s notes of each; `s.k("a")` said `no member named 'k'`, and `t(3)` over `void t(T *)` was not lowered yet at no line. FOUND BESIDE THEM: `t2(1, 2.5)` over
  `template <class T> void t2(T, T)` was taken. A LIST IN A SCALAR'S LIST (B118): one word a brace too many, and `h({{2}})` refused in clang++'s words.
- C++'S DEPRECATED TYPES (B71): classes, enumerations, enumerators, typedefs, aliases, namespaces and class templates, by one walk of the file's tokens.
- A TEMPLATE'S OWN TEXT (B24, B25, B37, B38, B145): its words at the definition, by a function of each template's text without what depends, lowered for its
  words alone; and in each instance those that clang says again, with its notes. An instance's constructors' and static data members' too. The records' words were
  the instances' alone. FOUND BESIDE THEM, FOUR FAULTS OF THE CODE: the program's `operator,` was never called -- `(a, b).v` over `A operator,(A, B)` was b's v, built
  with no word, in every version --; `static inline int in = 5;` was zero bytes until the unit's initializer ran; an operator template's instance had no
  Itanium name (`_Z9op.plus.2IiE...`, and `_ZN2n12n212IiEE...` in a namespace), so no unit of clang++'s found it; and `struct Y { int bf : f8(3); int dm; };` over a constexpr
  f8 was refused. A static data member's word of a class template was said at the use's line and again at the unit's last line, for each instance.
- A CONSTANT CALL'S ARGUMENTS (B16, B17): a call that the desugaring folds said none of its arguments' conversions; one walk of the tree says them, each in an
  ordinary constant, a value as wide as its signed target and a floating literal alone in a constant expression. A default argument's conversion is said at its
  parameter, where each call that took it said it. FOUND BESIDE THEM: a member's default argument was read with the type of the parameter before it.
- AN ENUMERATION OF NO NAME IN C++ (B39): `'N::(unnamed enum at f.cpp:1:15)'` by its place and its scopes, where the word said `'int'` or this compiler's own `'Q::anon'`.
- `abs(u)` OF AN UNSIGNED (B115): refused as clang++ refuses it, with the five declarations' notes; it called `int abs(int)`.
- TWO MISCOMPILES OF A PRVALUE'S CAST, WITH NO WORD, found by the fixture castclass.cpp: `f(static_cast<R>(get(3)))` never destroyed the call's object and `f(R(get(6)))` moved it,
  in every version; and area E's 8652329 (`an object born where it stands') took any class's prvalue in `new G(static_cast<R>(x))` for the new object, so G's
  constructor did not run -- mended here, the prvalue's class asked.
- A CLASS'S WORDS IN CLANG'S ORDER (B147, and what the record said beside B43): the declarations, then at the class's end the default arguments, the default member
  initializers and the bodies; they were said by their lines. A REGRESSION OF THIS AREA'S OWN, found by the fixture exceptionptr.cpp: a value thrown away whose type the
  tables do not tell (`std::swap(a, b)` of two exception_ptr) stopped the build with `template_argument_free('_Tp')` since bb75fd3; its type is asked quietly now.
- FOUND BESIDE THE LIST, AND DONE: `'?:' has lower precedence than '+'`, which clang says by default in C and in C++ and this compiler never did -- `cout << b ? "y" : "n"` is its
  commonest form --; the precedence words in the constants that the read folds, `enum { F = 1 << 2 + 1 };`; the words of a file's and a static object's initializer list, which said no
  comma, no logical operator's constant and no precedence; the conversion of a comma's value; and `double d[] = { (1.5, 2.5) };`, which was `not lowered yet`.
- B118, WHAT WAS LEFT OF IT: an error of the desugaring's stands among its line's words where clang++ says it, and the desugaring's at-once words before a body's late ones.
- TWO MORE FOUND BESIDE THE LIST, AND DONE: a static data member's braced initializer that narrows was taken with no word, `static inline signed char a[2] = {300, 1};` and `float S::k[2] = {1, 16777217};`,
  where a global's list was refused; and `m = m;` in a member function, `assigning field to itself [-Wself-assign-field]`, a default word of clang++'s.
- THE MERGE WITH AREA D'S PUSH: the two areas had done the same words by two roads in nine places, and each has one owner now. D's: a conversion's values through a conditional and a comma
  (`ir_conv_values/4`), an integer constant for a floating target, the operands that are not evaluated (`ir_dry/3`), a comparison of a truth value, C++'s chained comparisons, the storage words
  (`ccl_sto_check/4`, with three of its own false errors mended: a function's name in parentheses, a typedef of a function type, a thread's word before the storage word, and one error a declaration
  for `register`), and C++'s deprecated types, enumerators, namespaces and data members (`ccl_cdep_scan/1`, to which ten forms were added -- a functional cast, a using-declaration, a typedef of a
  deprecated class, the injected name, a friend class, a namespace's alias, a macro's note, the case label's flag). This area's: a function's deprecated word by the overload that the call chose,
  C's chained comparisons, `restrict`, a run-time object's words at its declaration. A NAME DEFINED IN BOTH FILES' SIDES FAILED IN SILENCE: `dr_lex_codes/2`, two predicates of one name, lost
  every word of a long file.
- THREE FAULTS THAT THE MERGE'S LISTS FOUND, NONE OF THEM THE MERGE'S. `std::abs(-3.5)` WAS -3.5 in a file of <cstdlib> without <cmath>, with no word, in every version up to 1.6.195: the builtin of
  libc++'s `abs(double)` called `fabs` by the type of its overload of a float. A function lost to a template of its own parameters. `static int *p;` in a class and `int *M::p = &g;` were
  `redefinition of 'p' with a different type: 'int *' vs 'int *'` (area D's new rule, 1.6.202). And a failed `static_assert` before any function stopped with `not lowered yet: phase(desugaring)`
  (this area's own, of B118).
- FOUND BESIDE THEM: C++'s named and functional casts thrown away said no `expression result unused`.
- AFTER 1.6.203, FOUND BY PROBING THE LIST'S RULES IN STATIC MEMBERS AND GLOBALS. FALSE REFUSALS OF C: `enum { E = 1 || 1 / 0 };`, `_Static_assert(0 && x, "")` and `int a[1 || f()];`
  -- an operand of `&&` and `||` that the left one leaves unevaluated was evaluated --; and over a block's `const int n = 3;` an enumerator, a width, a case, a static object's initializer, a
  designator, a member's array and `int e[n] = { 1, 2 };`, each of which clang folds. A MISCOMPILE: `(int[n]){ 1, 2 }` in a block made an object of no size, its items written past it.
  WRONG PROGRAMS TAKEN: a bit-field's width over a variable, `int x : k;`; `static const int a = 1 << 40;` in a class; `int *p = 0 && k;`; a compound literal of a variable length array's type.
  THE WORDS: what a constant leaves unreached in an initializer says none of the words that clang's CFG holds; a constexpr object's and a static const member's comma none; a static member's own
  initializer all of the read's words, which said none; a logical not on a comparison's left in every constant; a comma after its declaration's at-once words; the array of a bound that folds in a block
  where it has an initializer; a nodiscard class's own word at its casts.
- ROUND 1 AFTER THE PAUSE (1.6.214): THE MERGE OF THE TRUNK. Main's mends of 1.6.207 to 1.6.212 stand beside this area's rules; two rules that both had written of an initializer's unreached
  parts are one (`ir_ginit_arms/3`), `ccl_atomic_result/1` was `ccl_atomic_expr/2` again, and a dead guard of the copy B69 is gone. A FAULT OF THIS AREA'S OWN MERGE: a clause of `ccl_enumerator`
  held two values under one name, so an enumerator over a block's constexpr was refused. SEVEN FIXTURES OF THIS AREA WERE BROKEN IN THE TRUNK since area F's merge, found by a bisection over the
  trunk's merges: a const scoped enumeration's value was no argument for its own type by value (`no matching function`, a valid program), `std::swap` of two exception_ptrs thrown away stopped the
  build, a constant call's arguments' words came in another order, a parameter's note stood at its function's line, a second `({7})` in a constructor's list said nothing beside the first, `D{};`
  lost its word and the desugaring's own zero of an array's elements had memset's. An eighth, `new signed char[2]{1, n}`, said an item's narrowing at the statement's line: area E's
  `cpp_new_fault/2` asked what this area's `cpp_new_narrow/2` asks, and first; one is left.
- C++'S `NULL` IS AN INTEGER, `__null`: `f(NULL)` over `int f(int)`, `double d = NULL;` and `return NULL;` of a double were refused, `x + NULL` too, four valid programs; clang++'s words of it,
  -Wnull-conversion and -Wnull-arithmetic, are said at each site of a conversion, in a condition and in the constants that the read folds. BESIDE IT: `bool b{nullptr};` and `B() : b(nullptr)` were
  refused (they are direct initializations); `f(0)` over `f(long)` and `f(char *)` took the first with no word, where it is ambiguous; and two overloads that the program only declares were not ranked at
  all, `int f(long); int f(unsigned long);` and `f(3)` took the first: a wrong program, or the wrong function.
- C++: `int d = 1 / 0;` AT NAMESPACE SCOPE WAS `not lowered yet: global_init`: the run time makes it, as clang++'s does, and so an element, a member, a namespace's and a static member's; a constant
  condition's arm alone is asked, `int x = 1 ? 3 : f();` a constant. A constant's division by zero is no instruction in a function either, in C and in C++: clang's builder folds it, where
  `int a = 1 / 0;` stopped the program here.
- C: a library builtin that two blocks declare, `{ int malloc(int); } { long malloc(int); }`, was `conflicting types` of the two blocks where clang holds each to the builtin; the K-th word of one
  value's bit-field in two objects on a line stands at the K-th; a declaration at file scope says its deprecated parameters' types before its result's.
- A MISCOMPILE OF THIS AREA'S LIST'S RESIDUE, IN C++: `f(i)` of an int beside `int f(int &&)` and `int f(char &&)` called the first, which bound its rvalue reference to i itself; clang++ converts i for the
  second. And `s(i)` over `operator()(int &&)`, a closure's too, moved out of i with no word. A valid program refused beside them: the program's `int apply(int (*)(int), int)` in a file of `<tuple>`, called with
  a lambda, took `std::apply`, which nothing brings into sight.
- THE WORDS OF THE RESIDUE: a default argument's shift, comma and overflow at its parameter, once, where they were said at every call; a noexcept's operand's conversions; a reference bound to a static object as
  a fortify destination; a shift as a truth value in the constants that the read folds; EACH narrowing of a declaration's braced list, `char c[] = { k, 300 };` said the first alone, with the conversions
  after them; two definitions that differ in their result; GCC's alias a definition in C++, taken before; a member of a library's class that no overload takes, which was `no member named 'find' in
  'std::string'`.
- FALSE WORDS AND A CRASH FOUND BESIDE THEM: -Wenum-compare of two enumerations that have no name, in C and C++, which clang ignores; two such of a function's body stopped the C++ driver with an engine error. C's
  conversions between a typedef's unnamed enumeration and another said none, and C++'s case of another enumeration than its switch's none.
- A FAULT OF THIS AREA'S SECOND MERGE, found by the lists: `(int[n]){ 1, 2 }` over a block's `const int n` was a syntax error, one name for two values in `ccl_cast_rest/3`.
- THE COPIES MISSED AT 1.6.209: B34's and B69's fixtures catch them again (B69's guard had a dead twin); B201 is caught by `libcand1.cpp`; B216 is taken from the list, since no line of a list and no check compares an
  include chain, which the guard is about. Two guards that no copy caught are gone (`dr_bf_past/2`, a clause of `cpp_thrown_away/4`).
- WRONG PROGRAMS TAKEN: an error of a template's text that no template parameter touches was taken where nothing made the template, `template <class T> int f(T t) { int x = "a"; ... }` and every other but a
  name that nothing declares -- [temp.res.general]/6.1 makes it the program's, and clang++ says it at the definition. The texts that the words of 1.6.196 lower say it now, the first of each, 30 forms held to
  clang++; a file of valid texts of every form that this area thought of says none.
- FOUND IN THE TRUNK, mended: a deleted constructor's note was said twice, by area C's rule and area E's.
- A SILENT MISLAYOUT, in C and C++: `#pragma pack(N)` of a macro N was no pragma at all, so each struct under it had its natural layout with no word, against clang-built code; `pop, NAME` took the last push
  and not the one of the name, and `pop, 1` the push's cap. The arguments are read as clang's handler reads them now, one walk of the state for the run and the reader, and each line that clang ignores has its word: 48 lines held to clang.
- A VALID PROGRAM REFUSED AT ITS LINK: C99's `inline int f1(int x) { ... }` of a .c file was the unit's own strong symbol, `multiple definition of 'f1'` beside the unit that has the external definition (C17 6.7.4/7). It
  is `available_externally` now, as in a header since 0.212, and its static locals have clang's default word. A VALID TYPE REFUSED: a flexible array in a union, `union U { int a; int d[]; int x; };`.
- TAKEN AND WRONG: a C++ base class that ends in a flexible array; a union as a base was `not lowered yet`. A negative bit-field width in a struct that is used ended the build in an evaluation error.
- DEFAULT WORDS THAT ORDINARY C MET: a float compared with a literal that it cannot hold (-Wliteral-range), an ordered comparison of a void pointer and another, of a function's pointer, `p + 'c'`, a member whose
  record ends in a flexible array before the end of its struct. An enumerator over one of its list past an int took an int's shift. The words of the file's tokens stood before earlier functions' words where a
  parameter list declares a tag.
- WRONG PROGRAMS TAKEN, in ordinary C, found by 93 one-line programs of an error each held to clang: an array of an incomplete element, the size, the alignment and the type of a bit-field, a file's address of one,
  `_Alignas` less than the type's own, a block's `_Thread_local` with no static, main declared inline, with five parameters or of other types, and in C++ `*p` of a void pointer, main static, constexpr or of no int.
- VALID ONES REFUSED: `static const char *name = __func__;` in a function and at file scope; an enumerator over an unsigned one past an int had a wrong value with no word.
- DEFAULT WORDS that modern C meets every day and that said nothing: `case 1: int k = 2;`, `_Static_assert(e);` with no message, two arrays compared, main's forms, a void pointer's indirection.
- A FAULT OF THIS AREA'S FIRST PUSH, mended: a literal widened past 64 bits, `((unsigned __int128)x << 64) | 5`, ended the build in an engine's error; the C net found it, the push's own net of 90 did not. And one of the
  trunk: beside a member function, a member template that no pointer deduces was `no member named 'g'`.
- C++ PROGRAMS THAT BUILT AND ARE WRONG: `S s = 4;` of a plain record in static storage; `case 1L << 40:` of an int and `case -1:` of an unsigned int; `sizeof(void)`. A switch's second duplicate label and the words of its
  body beside a duplicate were not said, and an enumeration's `not handled` word was said of a switch whose label was refused.
- C++ PROGRAMS REFUSED: a member character array's literal in braces of its own; a file's `&x - &y` and `(int)(long)&x`.
- OLD C UNDER ITS FLAGS WAS REFUSED: -Wno-int-conversion, -Wno-implicit-function-declaration, -Wno-implicit-int, -Wno-return-mismatch, -Wno-incompatible-pointer-types, their -Wno-error= forms and the pragmas turned no
  error of clang's groups down. Refused too: `_Static_assert(FLT_EPSILON < 1e-5, "m")`, an enumerator over a floating comparison, an asm flag output, a program's own ptrdiff_t after <stdio.h>.
- C PROGRAMS THAT BUILT AND ARE WRONG: a pointer to an _Atomic object for a plain one and a member of an atomic record; a local's items for a flexible array member, written past it; wchar_t with no header of it; asm operands
  that are not there.
- THE MACROS' NOTES: `note: expanded from macro 'RET'` under the errors, by clang's own renderer's rule, found by 60 probes of the levels that it leaves out; a definition before a refused one that a macro writes.
- A FALSE WORD: `sizeof v / sizeof v[0]` of a variable length array said a division by zero.
- AFTER THE THIRD MERGE (1.6.214): two rules that this area and area J both had written are one, the asm statement's operands and a switch's duplicates (J's, with this area's clobbered register, its note of a name
  given twice and its word of a switch whose label was refused). A FAULT OF THE MERGE, found by the probe of the switches: one call kept the arity of the rule that went, `cpp_switch_dups/4`, and every C++ switch died on
  `existence_error`; the undefined-call check looks at names alone, so a check of the arities was written for the merges (scratch/B/py/arity.py) and says nothing new over the trunk's.
- A MISCOMPILE, C: over `typedef int T;` and `int T = 30;` in a block, `(T) + x`, `(T) - x`, `(T) * *p` and `(T) & y` were casts of `+x`, `-x`, `**p` and `&y`, with no word.
- `return;` under -Wno-return-mismatch was `unreachable`: the function ran on into the next one's code. It returns a zero.
- C++: `int *p = a - b;` over two pointers was built, with no word. `&p->a` of the parameter list's own struct named another function's mention of the tag; a label's third definition, a second rvalue's address and
  va_start's second operand in C++ and C23 said nothing.
- -Walloc-size, clang 23's: `node *n = malloc(sizeof(node *));` built with no word.
- THE WORDS OF TYPES: `'__size_t' (aka 'unsigned long')` of a size, `'__ptrdiff_t' (aka 'long')` of a difference, the typedef that an arithmetic operand brings; a compared value has no const.
- Two faults of a valid C++ program that the merges of this round had made and no list line held: an enumerator in its own list, `enum class S : unsigned { a = 0xffffffff, c = a + 1 };`, was refused as 4294967296, and
  a constructor's list for an array member that names a parameter, `A(int k) : a{ k, 1 } {}`, as an undeclared `k`.
- NARROWING IN BRACES AT EVERY SITE: a constructor's list in a return, an argument, a new, an assignment, a mem-initializer, a base, an array member and an aggregate's default member initializer built and cut its values.
- C THAT BUILT AND IS WRONG: `add[0]` over a function, a cast to an undefined enumeration, a function's initializer, `"ab" = 0`, `"ab"++` and `"ab".x`; and C's `int a = 3` parameter was a syntax error of no words of clang's.
- THE QUALIFIERS OF A PART OF AN OBJECT: `int *a = &p->x;` over a `const struct L *p` built with no word, at every site; the most frequent warning of a real program that the areas had left.
- Two hundred mutants of three programs, each cut out of a real one's shape, compared with clang 23: from them the rules of what an error leaves (an incomplete result, an array of an incomplete element, the operands after a
  refused one, a full expression's words before it, an undeclared function's int), the library functions' declaration notes, `NULL` in the null character's word, `in all control paths` beside an exit, and the
  conditional's mismatch after its arms.
- Two files of one command: the second lost its formats' and its sizes' words.
- Fifteen files of common mistakes, one shape each (a list, a table of handlers, a server over the sockets, a matrix, a state machine), held to clang 23 line by line; what they found: a scalar returned and passed for a union
  and one unnamed record given for another of the same members, both BUILT; a `->` over a record, whose expression had no value after its error; the operands' words before an assignment that is refused; the note of a macro in
  the second call of a line; clang's own `'__size_t'` of a builtin's parameter, the name of a parameter that points to a function, a number given to free, the declared type in a range comparison. The last file, of arithmetic,
  arrays and pointers, has clang's words whole; what differs yet is the order of the read's errors and the lowering's within one line.
- Two pointers to unnamed records of other members were one type, `pa = pb;` BUILT with no word; each is its own by its members in the canonical type now, its place by its key. A value of another unnamed record is elided into the
  member's first scalar, and an enumerator beside itself is a self-comparison.
- A file-scope list says what clang's parse says before what clang holds to the initializer's end, a literal of a suffix or out of range is said at its own line, and a float's literal is printed by the float's own value, `0.7f` 0.69999999.
- Four more files of common mistakes: the notes of the C library's parameters are found in the headers that a header includes, past C++'s own declarations and behind glibc's macros (strchr named C++'s line; sqrt, scanf and strcasecmp
  named none); a cast and a sizeof that a macro writes have the macros' notes, `isalpha(s)`; a format's argument has no `const` of its own, which every such word had said since the format check was written; and an undeclared `abs` has its words after its error.
- A threaded program's mistakes found that no value given to an atomic builtin was held to its place's type: `atomic_store(&cnt, "x")` BUILT, and `atomic_compare_exchange_strong(&cnt, v, 3)`, which forgets an `&`, BUILT and read through the number;
  26 lines of 40 of the first probe had clang's error and none of ours. The macros of an unclosed parenthesis, of a conditional and of an atomic builtin's call are noted.
- C23's nullptr and constexpr given wrong: `int a = nullptr;`, `nullptr == 3`, `constexpr int k = 2.0;`, `constexpr unsigned char u = 300;`, `constexpr int *q = &n;` and a volatile constexpr object BUILT, 45 of clang's errors in two probe files of
  60 lines; each is said now, and a program of every form that C23 takes prints what clang's does.
- A server's mistakes: in a statement that a record's misfit refuses, a call's second bad argument, the assignment and the initializer around a call with a bad argument had no error; the walk goes on after an error of a warning's
  group as clang does. A `.` on an array offered a `->`.
- A PROBER THAT CHANGES RIGHT PROGRAMS (`mut.py`: one token of four small programs changed, dropped or doubled, clang's words against ours): 60 mutants, 17 differed. The commonest mistakes were among them: a `}` left out before a static
  function said a storage word six times and no `expected '}'`, a type written in a call's argument ended the read of the file, a call of an object after a missing `;` was said a line too early, and `const` by-value parameters were named with
  their `const`. Those are mended; what is left of the 17 are a type's or an operator's token inside a declarator or a member's name.
- A second round of the prober, 80 mutants, 17 differed. What was no word of the read is mended, and the forms beside it: an undeclared function had its error once in a function, where clang says it again in each block that no earlier call's
  block holds -- the two arms of an `if` --; `bad = foo(3);` of two unknown names said foo first; a misspelled call named glibc's first declaration of sscanf, not the one that a macro writes after it, and its correction was said at every
  call; `-line` over an array named the array's type; a value thrown away after `while (isspace(*s))` had the macro's note; and a function with no closing brace was said at its last token's line, blank lines after it not counted. Ten files, 126 of clang's lines, each as clang says it.
- Four faults of this area's own, found by the lists of the other areas and by a check of split predicates: the name of a type that nothing tells was asked for ever (`_Generic(nosuch, int: 1)` did not end: the clause of clang's `__size_t` took
  `unknown` too), `s += p` had its error twice, `ir_array_operand/1` was written twice, by this area and by H, the two joined to one predicate, and two helpers stood between a predicate's clauses. `_Generic(nosuch, default: 2)` BUILT.
- Mutants of meaning (an operator, an operand's `*` or `&`, a type or a name changed) of three more programs, 90, 31 differed, the most by a token inside a declarator: `2.0 * s->r` over a const struct named the member with no `const`; `int x == 3;`
  stopped the read, and a second one in the item had no word -- each is read as the `=` that was meant now --; `return &k;` from a function of an integer had its error and not the stack address's warning; `!arr` had its word before the error of its own
  call. And the lists over the merged trunk showed two of this area's lines broken by C's typedef'd records of no tag, which have a tag in the tree now: `typedef struct { ... } __attribute__((deprecated)) U;` said nothing.
- A third round, 90 mutants of meaning alone, over the mended tree: 10 differed. A function defined again with another type was `redefinition of` too, and every later call was held to the second definition -- a file of one such copy had six errors that clang has not;
  a function's name as a case label, a bound and a switch's operand had other words, and an array of a refused bound was one element long, whose items were excess. The same of an object: `int x = 1; double x = 2.0;` made x a double, and every later use had its words by it.
- A fourth round over the merged tree: 90 mutants, and what differed was a function's type with no aka in two words, and `F t[2];`, an array of functions by a typedef, which was TAKEN; and C++'s cast `size_t(n)` was a call of an undeclared function, once a block, where clang says the type's name each time.
- And two common slips beside them: `persn *p; p->a = 1;` said `use of undeclared identifier 'p'` at every use, after the type's own correction; and `&find(l, 3)`, the address of a call's value of a typedef'd type, was refused twice, by the check
  with no (aka ...) and by the lowering with it.
- A fifth round, 100 mutants: a member that an unnamed record has not is said of `'struct person::(unnamed at ...)'`, by the names that hold it. What is left of the five rounds is a token inside a declarator, a corrected name's type in its own statement, glibc's
  va_list and clang's own headers.
- `counter = counter + 1;` in a function that stands before `int counter;`: one of the two errors was said, and `if (later)` before the function `later` had its error and a warning of a function's address. Each use is said now, and the name has no type before its declaration.
