# Area D: clang's words in C, III: stops, folds, sequence, sizeof, the reports' residues

- CONSTANTS AS CLANG'S EVALUATOR FOLDS THEM (D61, D68, D70, D69). `2 + (1 << 40)` was 2 for clang's -2147483646, `1u << 35` 0 for
  2147483648, `(2147483647 + 1) < 0` 0 for 1, each under clang's own word; `int e = 1 << -1;` was `not lowered yet`. `ccl_cv_shift/5`,
  `ccl_cv_wrapped/3`. The step itself is asked by `ccl_const_ub/2`: C's bound over one folds with its note, C++'s constants over one
  are refused (they were taken). The overflow's word left the operators' lowering for a walk of the complete full expression, clang's
  CheckForIntOverflow (`ir_ovf_top//1`, `ir_ovf_in//1`): `!(2147483647 + 1)` and a conditional's arm say nothing there. `#if`'s 64 bits are the
  evaluator's of area A, which holds this area's fixtures too.
- A CONVERSION'S WORDS (D39, D46, D57, D58, D83, D84): each arm of a conditional and a comma's right operand; `float a = 16777217;`; `if
  (1.5)`; `b > 1` over a bool; C++'s shift and conditional as a bool. Found: a value of the target's own width says nothing where it is no
  decimal literal, `short s = 0x8000;` -- 1.6.195 said a word that clang says not; a case as wide as its switch's condition too.
- VARIABLY MODIFIED TYPES (D65, D66, D67, D71): `p[2][1]` over `int (*p)[n]` was `p[0][1]`, `sizeof(int[n])` 0, a cast's stride 0, with no word; a
  bound's side effects ran twice or never in a parameter; `int a[i = 2]` was a syntax error. The type that the lowering keeps holds the bounds'
  registers (`ir_vm_eval/2`). clang's own warning of a pointer difference over a zero size, false, is left out.
- A USER-DEFINED LITERAL'S SUFFIX AND SPELLING (D15, D17), C17'S `1'000` (D16). `1 _y` called `operator""_y` and `0x10_n, 16_n` gave a raw
  operator "16" twice: the file's line is asked, lexed with its spaces (`ccl_udl_joined/5`).
- THE LEXICAL STOP (D7 to D12, D35, D79) AND THE SYNTAX STOP (D13, D14, D80): a header's and a macro's types, C++'s forms given to the walk in C's
  shape (`dr_lex_cpp_plain/3`), the bracket's note, a literal left open; `{ 1, 2, 3;`, `f(1, );`, `int if = 3;`, `mytype * ;`, `retrun 0;`.
- PROGRAMS THAT WERE BUILT AND ARE NOT C (D72, D73): `static` after a declaration that is not, a tag of one kind named as another; both with clang's
  notes, which the reader's refusal can hold now (`ccl_refuse_noted/4`).
- A MEMBER'S FAULTS (D4, D5, D6, D82), and the tuple protocol over a plain struct (D33). Found beside D5: the first form refused offsetof's
  designator, `offsetof(struct S, d)` in a bound, which `test/c/run/designated.c` caught; `ccl_named_in/2` walks none.
- STALE in the record: D20, D27, D32, D52. D18 stays by design, D25 and D26 want a Mac host.
- FOUND AND LEFT: `int a[1ul << 62]` is an internal type error where clang says `array is too large`, and `char a[1ul << 60]` is refused;
  `(unsigned _BitInt(8))200 + ...100` folds to 300; a C++ template's argument over an undefined step and a constexpr function's overflow are
  taken; C++'s `case 0xffffffff` of an int lacks the narrowing's error; `({ O; })` as a last value says no overflow; `static int puts(...)` after
  <stdio.h> is taken; `const int K = 32768; short s = K;` says no word in C.
- WORDS OF WHAT IS NOT EVALUATED (D44, D50, D51, D53, D77, D78, D54): sizeof's, `_Alignof`'s, typeof's and `_Generic`'s operands said none of the
  words that clang's parser says inside them, and their errors were taken: `sizeof(*s)` of a struct's value, a call of too few arguments
  in an unchosen association. The road is one lowering whose IR is thrown away, `ir_dry/3`, every `$ir_` global kept and put back: what it said is
  asked by the word's kind, the parse's said, the CFG's and the sequence check's not. Found: `sizeof(*fn)` was `not lowered yet`; a throw of an error
  inside a dry lowering vanished in the line keeper's catch until it was kept beside. C++'s operands say theirs at the read.
- CLANG'S TREE OF A COMMA AND OF A COMPARISON (D62, D56, D60, D55, D59, D81): the reader grouped `a, b, c` to the right; to the left now, as C17
  6.5.17 writes it, `test/reader.pl`'s check of the tree with it. Found by the probes: `a < b < c` is an ERROR of clang 23 by default,
  `-Wparentheses` made one, and it was taken with no word: the first word of the driver that is an error unless a flag says otherwise.
- WHAT CLANG'S CFG KNOWS (D45, D47, D48, D49): the parentheses of a conditional's condition stop it, a loop's end is not reached, C++'s truth values are
  known by C's rules.
- A POINTER TO AN INCOMPLETE RECORD (D74): fourteen forms were `not lowered yet`; clang's words of each with the note at the tag's first line.
- PLACES (D1, D2, D24, D31, D22): an excess item's own line, a C++ object's words that the run time makes at its declaration's place, the own header's unknown
  attributes, and `_Pragma("message(...)")` with clang's scratch space's line counted.
- THE SEQUENCE CHECK IN C++ (D43): asked of the read's own tree, since the desugaring's has other operators. Held to clang++ over sixteen
  seeds of 300 random expressions; seed 14 found an assignment's left operand walked as a value.
- FOUND BESIDE THEM: `const std::type_info &ti = typeid(r);` was `not lowered yet: expr(rtti_dyn(...))`, in 1.6.195 too; typeid's result is an lvalue.
- C++'S DEPRECATED NAMES (D37, D38, D40): C's rules walk the tree with the names in it, which the desugaring's tree has not. The file's tokens are
  scanned once for what the attribute marks, and the parse asks where it takes a name. Found by the probes: a function's and an object's `[[deprecated]]` said
  nothing in C++ either, `int k = df();` over `[[deprecated]] int df();`; both are said now.
- CLANG'S SPELLING CORRECTION (D75), in C: `did you mean 'counter'?` with its note, held to clang over five seeds of 40 random typos in one
  program of 29 lines: each difference that is left is a read's stop (`whle (a) a--;`, `fror (...)`) or the safe part's error first. Found beside it: a case's undeclared
  name was `expression is not an integer constant expression`, a definition whose result type has a typo `conflicting types for 'r'`, and
  `eturn x > 1;` and `statik int z;` could not be read.
- `-M`'S LIBC++ BY CLANG++'S NAME (D19); THE COLUMNS OF A FILE PUT IN PLACE UNDER `-g` (D3, whose lines the trunk's splice had done).
- THE MERGE'S OWN FAULTS, found by the lists: the overloaded functions of area C in a dry lowering at the read (`sizeof(sq(1L))` was refused), its new globals
  unset there (a format's word lost), and area B's prvalues made in place, whose statements have no line.
- A `_BitInt` IN A CONSTANT, found beside the overflow's rules: `(_BitInt(5))20` was 20 for clang's -12 and `int arr[(unsigned _BitInt(3))10];` held ten elements for two, in 1.6.195 too, with
  no word; a cast took the width of the type's bytes, and a small operation's fast path asked no type.
- FOUND BY THE TYPOS' NET: `index = 1;` over <string.h>'s function, no variable of the name, was taken and stored into the function's code. A function assigned, stepped or compound assigned has
  clang's words now. And C's array of 2^61 bytes, an internal error, has its own.
- A NET OF ONE-TOKEN CHANGES of a C program of 14 lines, its first error and its acceptance held to clang: two parameters of one name in a prototype and arithmetic over a union were
  taken, a called `const int` named with its `const`, `sizeof t["z"]` taken, a conditional's undeclared arm `not lowered yet: type(unknown)`. Most of the other
  differences are the read's stops (`could not read this item`), which are not this area's.
- THE TYPE SPECIFIERS THAT MAKE NO TYPE: the net's `int int *v` was taken; of 40 pairs and triples of specifiers 27 that clang refuses were taken, `unsigned double x;` and `short long` among
  them, one of the words deciding the type. Clang's DeclSpec is a state of one type, one width and one sign, and so is the rule.
- C++'S DEFINITIONS OUT OF THEIR CLASS: the net of one-token changes over a C++ program of 14 lines showed `int Derived::q = 0;` of no such member taken; of fifteen forms beside it fourteen were,
  a function of another count of parameters, of another const, defined twice, a namespace's undeclared name.
- FOUND AND LEFT: `TD_t::t()` through `typedef struct TD { int t(); } TD_t;` is `not lowered yet: member_of_class(...)`.
- THE MERGE WITH THE BUILD THAT GOES ON AFTER AN ERROR (area J's library(ccl_recover)): a refusal that the read throws leaves its item out, so those that clang goes on from are kept with their notes (`ccl_refuse_noted_on/4`): a tag of another kind, a block's twin parameters, an undeclared
  name in an enumerator, an assertion and a bound. Files of several faults, one of clang's errors each, showed what the merge lost and what no list held: an incomplete record's use had no words in the second walk (`ir_rc_inc/3`), a case value of no constant was `not lowered yet` there
  (`ir_rc_case_label/1`), the note of a static declaration after a definition said `declaration`, and a C++ member of an incomplete class was said twice, so the read's own rule of it is out again.
- FOUND BESIDE IT, each taken or a word of the compiler's before: designators and range bounds that are no constants, `sizeof(int[-1])`, a bound past 64 bits (an internal error), and the word of a call without a prototype, which clang says at once.
- C++'S CONSTANTS THAT ARE NONE: the notes of clang++ after the three errors, by nine forms of a file of 27 lines. FOUND AND LEFT: a bit-field's width over a variable, `int b : n;`, is taken in C++; `k % z` over a constexpr zero in an enumerator too; an undeclared name in a C++ enumerator or a static
  assertion has the words of a constant; and after a static assertion that fails in a C++ function its later ones are not said.
- FILES OF ORDINARY SLIPS, one or more a line, held to clang's whole output now that the build goes on: seven files of 15 to 25 lines showed the operands' types without their typedefs in every error of an operator, `int x[2] = 5;` and `int a[] = "ab";` built with no word in C and in C++, `int a[] = (int[]){ 1, 2 };` refused, and no note of a library
  function's parameter in a warning.
- FOUND AND LEFT: an error that clang makes of a warning's group (`-Wint-conversion`, `-Wincompatible-pointer-types`) leaves its expression whole, so clang goes on to the words of what stands around it -- the unused result of `strlen(5);`, the excess items after a bad one in a braced list --; those are not said. Two errors of one line with the same words
  are said once.
- THE STOPS OF 85 ONE-SLIP FILES (a missing or an extra token in a function of four lines, with a second function whose undeclared name shows that the read went on): 33 agreed with clang at first, 62 after the walk's 21 new forms and the read's fixes of each; three files of the forms together agree over their whole output.
- TWO REGRESSIONS OF THIS AREA'S OWN RULES THAT THE C RUN FIXTURES SHOWED, both mended: a conditional's arm that calls a `__builtin_` function was `use of undeclared identifier` (the arm's rule asked the callee's name), and a library header whose enumerators name earlier ones could not be read (`<pthread.h>`, `<unistd.h>`: the enumerator's rule asked a header's read, which has not every name).
- FOUND AND LEFT of the stops: a literal that nothing closes, `"abc;`, goes on with no words of its statement's end; a function whose `}` is missing at the file's end says no `expected '}'` there; `for (;;;)`; two stops of one line, whose second is not said; `define N 5`; the hint of `n =+ 1`; the flag of `parameter 'n' was not declared` and its warning of a definition without a prototype.
- THE MERGE WITH AREA A'S WORDS: both had the refusal of a prototype's two parameters of one name and the unknown attributes of the program's own header; area A's stand, and this area's keeps the block's and the build that goes on. Both had a floating literal as a truth value:
  this area's, which knows C++'s conditional arms, stands. The lists of one area over the other's fixtures showed what the two made together: a conversion's word said twice, a file's `!0.5` with none, and the note of a macro at a value that it does not write alone, `c = M + 0`.
- WHAT THE LISTS FOUND AFTER THE LAST GROUP (the area's 372 lines and the 350 C run fixtures over the merged tree): a list of two values with no comma that the read now goes on from said its items' words, which clang does not; the refusal of `union S { ... }` after `struct S;` alone was
  lost, and an enumeration's tag under another key said twice; the spelling correction knew no local of a function any more, since the build that goes on writes its words after the walk; and a chained comparison under `-Wno-parentheses` was `the check or the lowering failed without saying why`.
- AND WHAT THEY FOUND OF BEFORE: LDBL_MAX's own text, `1.18973149535723176502126385303097021e+4932L`, and DBL_MAX's as a long double on a Mac were `magnitude of floating-point constant too large`, by a bound of seven places, since 1.6.107.
- THE RESIDUES OF THE AREA'S OWN RULES, taken after every item had its state (reductions of a few lines each, held to clang 23's whole output; the first four groups):
  a `static int puts(const char *);` after <stdio.h> was taken and the unit's calls went to it (`ccl_redef_lib_extern/1`); an error inside a sizeof's operand at file scope, in a bound, a width, an enumerator and an assertion was
  taken with a size (`ccl_sizeof_faults/3`, `ir_sizeof_faults/2`); C++'s widths, enumerators and assertions that are no constants were taken or had a constant's words (`ccl_cpp_width/2`, `ccl_cpp_undecl/2`), and later assertions of a
  function whose first one fails were lost.
- FOUND BESIDE THEM, SILENT AND WRONG IN 1.6.195 TOO: `struct B { static const int N = 4; }; struct D : B { int a[N]; };` laid `a` out with NO element, since a class was laid out before its bases were its scope; `sizeof(D)` was wrong and each store went past the object
  ('$cpp_reg_base', `cpp_base_scope/2`; cppbase1.cpp prints the sizes and the values). And `static_assert(1.5)`, valid C++, was refused.
- C++'S UNDEFINED STEPS OF A CONSTANT EVALUATION: `constexpr int f(int x) { return x + 1; } constexpr int a = f(2147483647);` was taken, with 2147483648 in an int. The step's place and value are noted by the inference's own arithmetic
  (`ccl_cv_ub/1`), and the evaluator's open calls give clang's `in call to` notes. A template's value argument had no rule at all: `V<n>` over a variable took whatever the read folded, `V<300>` for an unsigned char made an instance of 300.
- DEFINITIONS OUT OF THEIR CLASS BY THEIR TYPES: a member declared by a typedef and defined by its type, `my_int f(my_int);` with `int S::f(int x) {}`, was an undefined reference at the link, in 1.6.195 too, and a constructor, an operator and a namespace's function so
  (`cpp_mdef_match/3`'s `types`; ooltypedef1.cpp runs them). Then the refusals: a result, a parameter or a static member of another type, and a class template's member that it does not declare. `int TD_t::t()` by a typedef's name was `not lowered yet: member_of_class(...)`.
- THE STOPS OF A FOR'S HEADER AND OF A STATEMENT'S FIRST OPERATOR, from the one-slip files that were left: each with a second function whose words show that the read went on. The read's fix of `for (int i = 0, i < 3; ...)` first named `i` twice and said a redefinition that clang does not; the fix of
  `f(1 2)` said the call's count.
- AN OLD-STYLE DEFINITION'S UNDECLARED PARAMETERS: clang says each, the last first, with `[-Wimplicit-int]`, and goes on; the driver gate's two expected texts of knr7.c and knr8.c (`test/driver.sh`, the check of the K&R bodies) END WITH THE FLAG NOW: ` [-Wimplicit-int]`.
- OPERANDS' WORDS: `p->x` over a pointer to a pointer, a record operand's aka in C++, `g += 1` over a C++ function; `n =+ 1` (clang's warning of a unary operator that may be meant as a compound assignment), whose place is the file's own text, taken once a function.
- C'S CONST OBJECTS: `const int K = 32768; short s = K;` said no word, and `c == K` one that clang does not say; C23's constexpr objects had the words of a bound that folds.
- AN ERROR OF A WARNING'S GROUP LEAVES ITS EXPRESSION WHOLE: two files of twelve such errors each, whose surrounding words -- the unused result, the excess item, the assignment as a condition, the comparison of a pointer and an integer -- agree with clang's whole output now (`ir_fail_on/2`). It made
  area J's word of an absolute value over a pointer vanish, which its two fixtures showed; the word is said at the call's own error since.
- THE TRUNK'S FAULT MENDED HERE: `test/cpp/run/lambdastaticlocals.cpp` was a type_error in library(ccl_cpp_lambda), a frame read as a list where it is a structure (`memberchk('$lagg'(N)-_, F)`; `ccl_fr_in/3` reads it). And area F's typed evaluator and this area's steps met in library(ccl_cpp_eval): theirs stands, with
  `cpp_eval_ub_step/3` over `cpp_eval_stepped/4`.
- THE STORAGE WORDS, found by the probe of a parameter with no type: `int f(int a, static int b)`, `static extern int x;`, `register int r;` and `auto int f(void);` at file scope, `static int g(void);` in a block, `inline int x;`, a C member's `static` and a C `for (static int i ...`
  were each taken with no word, in C and in C++, as 1.6.195 took them: the net of the type specifiers had left the storage words out. One rule over the specifiers' own tokens says clang's words of all of them (`ccl_sto_check/3`); two files of 15 and 18 lines, one form or more a line, agree with clang's whole output. Then the implicit int of
  a parameter, C23's unknown name, and the qualifiers alone.
- A GLOBAL REGISTER VARIABLE READ 0, SILENTLY, IN 1.6.195 TOO, found by the fixture that holds what the storage rule must leave: `register unsigned long sp __asm__("rsp");` made a global object of the name `rsp`, and `sp` was 0. It is LLVM's named register now; a function that writes the stack pointer through it keeps the frame
  pointer, which a fixture showed (its locals moved with the register). Beside it an asm's clobber of no register, `"bogus"`, was taken and clobbered nothing; the names were asked of clang 23 one by one on two machines.
- A FINDING ABOUT COCOLOG: `thread_local` is an operator there, so `W = thread_local` in a clause is a syntax error, which the library's loading passed over, the clause gone; it is quoted, `'thread_local'`.
- NETS OF DECLARATIONS, a line a program, each held to clang 23: 59 and 13 lines of C's declarators and parameters (28 were taken with no word, one stopped at the stack's end), 40 of C++'s redeclarations in a file, a namespace, a block and a template (24 taken) and 40 of members declared twice (33 taken). The rules are the storage words',
  the declarators' and C++'s names declared twice. THE CRASH: `struct S { struct S x; };` in the build that goes on asked its own size for ever.
- FOUND BY THE FIXTURES OF WHAT THOSE RULES MUST LEAVE, EACH SILENT AND WRONG IN 1.6.195 TOO:
  - `enum fixed : long; enum fixed fx;` (C23) was an `i32`: the opaque declaration's fixed type was dropped (`ccl_tag_find/2`).
  - `s.m('x')` of `template <class T> int m(T)` beside `int m(int)` called the plain member; `s.k(&s)` of `k(T)` beside `k(T *)` the first declared; `f(buf)` of `f(const char *)` beside `f(char *)` over a char array the const one, free functions too
    (`cpp_member_template_wins/4`, `cpp_most_special_member/3`, `cpp_arg_exact/2`). A pool of 239 overload fixtures ran over the change.
  - Two hidden friends of one name were refused, LLVM's `invalid redefinition of function 'fr'` (`cpp_note_friend_name/2`).
- A CONDITIONAL'S ARM THAT CALLS WHAT NOTHING DECLARES, `return c ? ww(1) : 2;`, was `not lowered yet: type(unknown)` (`ir_arm_implicit/3`); this area's older rule of an undeclared arm is out again, since the walk of a refused statement says it.
- A NET OF 86 LINES OF C'S EXPRESSIONS AND STATEMENTS: 74 agreed with clang 23, two were taken (a second `default` of a `_Generic`, an extern of a parameter's name), one was `not lowered yet`, the rest a word or a note; seven are mended (exprnet1.c).
- A FALSE REFUSAL OF THIS SESSION'S OWN RULE, found by the pool of the overloads' fixtures (`varoverload.cpp`): `int T::o(int a) {...} int T::o(int a, ...) {...}` was `redefinition of 'o'`; the ellipsis is in the key now (`ccl_ool_twice/9`), and ooltypes2.cpp holds it.

## The round after the pause of 2026-12-23 (1.6.214)

- THE MERGE with main's 1.6.213: five files in conflict, each side's rules kept; a tag defined again gives no enumerator (1.6.204) stands beside this area's walk of a class's members.
- A CLASS'S MEMBER BOUND BY A CONSTEXPR FUNCTION WAS LAID WITH NO ELEMENT, WITH NO WORD, in every version (found beside the forms of a bound): `constexpr int f(int a) { return a + 1; } struct L { static constexpr int k = f(4);
  int a[k]; int b[f(2)]; };` had sizeof 0 or 36 for 76, a program that stored past the object. Every class is registered before a function is walked. `cpp_note_late/2`, `cpp_late_now/0`; latebound1 to latebound6 -- a derived class, a
  template's instances that a class names, a nested class, a union, an unnamed record, a typedef's, a block's.
- A CLASS'S CONSTANT OBJECT AS AN INTEGRAL CONSTANT, `constexpr C cc{}; int a[cc]; case cc: V<cc>`, was refused at every such place (`cpp_const_int/2`, `cpp_targ_conv/3`); classconst1 to classconst3.
- VALID CLASSES THAT WERE REFUSED, found by the valid forms beside the new refusals: `typedef struct M { int a; } M; M m;` in a class (`field has incomplete type 'M'`), one with a member function, the enumerators of a class's
  `typedef enum { e1 = 3 } E;` (`undeclared`), `struct : B { int a; } x;` (a syntax error), and a class's typedef that hides a file's of the name in an overload, `s.a(1L)` of `int a(N); int a(int);` (`ambiguous`).
- TAKEN AND REFUSED NOW: `void a(I); void a(int);` over a typedef, a nested type and a typedef of its name, a member of its class's name, a constructor and a destructor with a result, a template's parameter's name declared again,
  and C++'s bounds of no integer. Clang++'s default warning of an unnamed class that a typedef names and that is no C struct.
- THE BROKEN COPIES THAT NOTHING CAUGHT: the walk of a lexical stop over the file's own text (1.6.91) ran for -ast-dump alone since the other commands go on after an error; -ast-dump says their words now and that walk is gone
  (`dr_read_faulty/0`), D43, D46 and D49 with it.
- A CONSTANT THAT A CLASS ASKS WHILE IT IS REGISTERED, `static_assert(f(1) == 2);`, `alignas(f(7))`, `T<f(2)> t;` and `T<k + 1>` in a class, valid and refused in every version: a constexpr function of arithmetic alone is kept
  as it is written and evaluated then (`cpp_early_fns/1`); and a class's own constant as a template's argument, `static constexpr int k = 3; T<k> t;`, was `use of undeclared identifier 'k'` (`cpp_targ_unknown/3`). latebound7 to
  latebound12, classtarg1 and 2.
- SILENT AND WRONG, found by the copies D27 and D28 that nothing caught: the operand of a sizeof and of a typeof of a variable length array's type was not evaluated, `sizeof(*p++)`, `sizeof(a[i++])`, `__typeof__(a[i++]) r`,
  and a cast's bound was, four times, `sizeof(*(int (*)[n++]) b)`; `__typeof__(a) b` after `n = 10` took n's new value. Once each now, as clang (`ir_vm_operand/2`); vlaoper1 to 3, vlaptr4. With them the bound in a type's words,
  `int (*)[n + 1]` for `int (*)[]`, and clang's `subtraction of pointers to type ... of zero size`.
- THE MISSED COPIES OF 1.6.209's CHAIN, all 26 answered: nine guards are out, each stood for now by another rule (D4, D44, D73, D99, D191, D194, D195, D248, D285, with the code that they broke: the types of a header read out of its
  text again, the walk of an incomplete record's first use, the misspelled name at a stop, a macro's note by its value's place); the others have a fixture that catches each. What the fixtures found beside them:
  - `this->a = 1 @;` in C++ was `syntax error`: `this`, `new`, `delete`, `throw` and the named casts before a token that fits no place (`dr_lex_cpp_words/2`).
  - A stop lost its words to a stray token of a LATER function, `int g(void) { return 0 }` before `char q[3 @;` (`dr_item_after/2`); and that function was left out whole (`ccl_rc_bracket/3`).
  - A do with no while: a body of one statement was `could not read this item`, a block in its body said the word twice, and what follows was read as statements (`dr_syn_pop_brace/2`, `dr_syn_do_back/5`).
  - A record declared only where another type is wanted has its site's words, a parameter of one leaves its function's body walked, and a cast to one is `cast to incomplete type` (`ir_inc_apart/4`).
  - The notes of an unsequenced word through two macros, `ID(BAD(i))` and `(x)++` (`dr_unseq_shared/4`); a for's step that no path reaches says no sequence word; C++'s cast to void reads no lvalue.
  - `sizeof(gi += sizeof(T))` of a template's parameter said a side effect's word; `if (x) retunr 3;` was corrected to `return`; an assertion of several lines stands at its name's own line, with no second error.
- A DESIGNATOR THAT ITS OBJECT HAS NOT, `struct P g = { .q = 1 };`: a file's object lost the item with no word, or the build stopped at `not lowered yet: item(declaration(g1))`, and a block's had a member access's words. The read walks each
  list now as clang's CheckDesignatedInitializer does, at each depth, a compound literal's and an unnamed record's too, with the nearest member (`ccl_dsg_vars/3`, `ccl_dsg_walk/7`); and C++ says clang++'s default warnings of C's
  designated forms (`ccl_dsg_c99/2`). desig1 to desig7.
- A STRUCT WITH A CONST MEMBER STORED THROUGH A POINTER, `*p = *q`, was stored with no word; it is refused by any place, the nested members and each one's note with it (`ir_const_fields/4`; constfield1).
- THE RESIDUES OF THE NETS OF DECLARATIONS: `sizeof(enum E)` of an enumeration never completed was an int's size, `n <=> m` in C was `not lowered yet`, a wide literal's own type, `goto *n;`'s second error, the note of a member that an
  anonymous record's redeclares, and the empty body's word of a loop whose condition is refused. enumsize1, igotofault1, widelit1, anonredecl1, emptybody1. A typedef's first declarator that is the class itself names it, `*TP, TV` (tdlink2).
- TWO NETS OF ONE TOKEN, 390 C files of a few lines, a token put in or left out, each held to clang 23's whole output: at the start 214 differed, 118 of them `syntax error: could not read this item`, after which nothing of the file was read; 31
  differ now, each in a later word. What was wrong, a form each: a token that begins no declaration at file scope, `3;`, `) int x;`; a bracket that closes nothing; a word or an operator where an expression is wanted; an `else` that no `if` waits
  for; two values side by side; a for's head; a record's member and an enumerator with no name; an unclosed enumeration and parameter list. A SILENT ONE: `int (int a) { return 1; }`, a function of no name, was built with no word. And `q y;` over a
  parameter q said that q is undeclared; a function whose `}` is missing lost clang's first word where its parameters name a struct. stopfile1, stopblock1 to 4, stopmember1, stopenum1, stopconv1, valuename1, typokw1, groupcast1.
- C2Y'S `break x;`, in clang's words (namedjump1 to 4); a shift's count and a division by zero in what is not evaluated, conversions in a bound (unchosen1).
- WHAT THE MISSED COPIES OF THOSE STOPS SHOWED (of 170 copies nine were missed): two guards that no program reaches are out, and the lines that the others needed gave seven forms more: `nn = 1 a;` of a name that nothing declares, after which clang
  asks no `;` and leaves out what follows; `s.w = 1 a;`, whose `;` it asks for; `return);`, `return }` and `return int;`; `case }`; `enum {, q };`, which said an empty enumeration too; `int b = a[1};`; a `return a ];` in C++, whose next stop was
  said at its line. stopblock5, stopvalue1, stopret1.
- FAULTS THAT THE AREA'S OWN NETS FOUND IN THE MERGED TREE, each mended before the push: a function's own enumerator in a local class's default argument (enumdflt1); GNU's `packed` before a tag's declaration alone (packedlead1); the elementwise bit
  counts over a vector's typedef; `struct pt *` as it is written; a computed goto's second error in C++, which is C's alone.

### After the pause of 2026-12-23, round 1 (1.6.214)

The area's 72 items were settled before this round (65 done, 4 stale, 3 that stay); the round is about the stops of the read, the cluster whose C++ half RULES.md named as not done, and about what the earlier work on them had broken.

- THE WALK FOUND STOPS IN VALID TEXT. The walk of a stopped item (`dr_syn_stop/4`) says the first place that its forms take for a fault, and since the walk of C had grown it took `for (size_t i = 0; ...)`, `c ? a[0] : b`, a cast's parenthesis, `case 0 ... 9:`
  for one: a later error of the function had the words of a place that is none, and the read that goes on left the valid line out (`test/c/folds.c` was no more clang's). A copy of the reader that walks each item that the parse takes, over 200 C and 160 C++ run
  fixtures, found such a stop in 50 and 33 files; 2 and 2 are left. walkvalid1 to 6, walkvalidcpp1, walkinit1, walkcast1.
- C++'S STOPS. A bad line put into valid C++ fixtures was `syntax error: could not read this item` in most, after which nothing of the file was read. C's forms are asked in C++ in its words, and C++ has its own: a member that is none, a prototype with no `;`, `public int a;`,
  `x = ::;`, `new;`, `while (x y)`, `using namespace;`, `using X = ;`, `static_cast<int>3`, `f(a) { }`. stopcpprec1 to 3, stopcpptype1, stopcppproto1, stopcppexpr1 and 2.
- A STOP THAT NO FORM OF THE READ THAT GOES ON TELLS left out the function's body, and with it every later error; now its statement. The names that the statement has and nothing declares are said, and in clang's order (`ccl_rc_keep_names/5`, `ir_rc_named_before/3`). stopname1 to 4, stopgroup1 and 2,
  stopnext1 and 2, stopfile2, fnafter1 and 2, typeless1.
- BUILT OR REFUSED WRONG: `struct C : A, D` where nothing declares D was TAKEN WITH NO WORD, D dropped (nobase1, nobase2); a local class over a plain struct, valid C++, was refused, `variable has incomplete type 'M'` (localbase1); so was a C++ function that hands on a reference to a class declared only,
  `not lowered yet: typedef(P)` (incref1, incref2).
- A `;' BEFORE A CLOSING BRACKET, `f(1, 2;)`, was `expected ')'` with its note and `expected expression`; clang's one word is `unexpected ';' before ')'` (semiclose1, semiclose2).
- A `}' TOO MANY, the plainest slip, leaves the calls of the function's rest at file scope. `foo(3);` said its missing type alone in C, and in C++ `redefinition of 'foo' as different kind of symbol` and `cannot initialize a variable of type 'int' ...`, which clang++ says not; `foo(g1);` ended the read. filecall1 to 4,
  listproto1.
- `int 3x;` was `invalid suffix 'x' on integer constant`, and two of them `redefinition of '$rc_num'`, a name of the compiler's own; `x = y 1.5f;` was `could not read this item`, since the walk knew no literal but the plain ones. namenum1 and 2, litpair1 and 2.
- NUMBERS. A bad line put into 37, 49 and 46 valid C fixtures: 16, 24 and 7 differed from clang, 5, 13 and 7 of the same files after; into 16 and 41 C++ ones: 12 and 17, then 10 and 15.
- FOUND IN ANOTHER AREA'S: `test/c/group196/B/libdecl2.c` differs in the trunk since area C's rule of a function that two blocks declare: `int k(void) { int exit(int); ... } void exit(int);`, whose block's declaration clang drops, is `conflicting types for 'exit'` a second time. Left to C.
- THE ORDINARY SLIPS. A program of thirty lines, forty copies with one slip each -- a bracket, a comma, a `;', a keyword -- and 28 misspelled statements, in C and in C++, each held to clang 23's whole output: 15 of 40 in C and 16 of 40 in C++ differed, and 2 and 11 of the 28. Now the ones that are left are: in C a subscript whose member's
  word is lost (`v[i.id;`), `int s := 0;`, `int main void) {`; in C++ those, `for (int i = 0, i < n, i++)`'s last word, a misspelled `for`. The words were `could not read this item` in five of them, among them `f(a b)`, a call's missing comma. slip1 to 5, typokw2, typokw3, stopmore1 to 5, walkdefer1.
- GUARDS THAT NO FIXTURE CATCHES: of the 147 copies of the round's clauses 45 were missed by the fixtures as they stood; ten clauses are gone, the others have a fixture.
- C'S TAG WITH NO `struct', `item v;', C++'s habit, said an undeclared name and one more at each use of v; now clang's `must use 'struct' tag to refer to type 'item'', once (tagless1, tagless2).
- classconst3 of the area's own list was refused under cocolog 4.9.0, the instance's braced constant as a bound asked too early: an instance that a body asks for has its waiting bounds asked as it is registered (`cpp_registering/2`).
- THE LISTS at the round's end: 345 C lines and 171 C++ lines of areas D and R in mode w, 107 in the other modes, none not clang's; the net of 1,349 old C fixtures, 0 worse. Six C++ files that take a header with another file of the run have the header's words under the other's name in the one-process look alone.
- AFTER AREA E'S MERGE its rule of two templates that nothing orders refused valid calls, `k(1, 2)` over `k(const T &, const T &)` and `k(const T &, U)`, `o(&x, 1)` over `o(T *, T)` and `o(T, U)`: the partial ordering strips a reference beside a type that is none and deduces no pointer of a type that is no pointer (partord1); and a nested class that a member asks was walked later out of its holder's scope, `T<bk>` over a constant of the holder's base refused (classtarg1 to 3).
- WHAT THE PROBES OF THAT FOUND, EACH BUILT WRONG WITH NO WORD OR A VALID PROGRAM REFUSED, all old: `o(&y, 2)` over `const int y` and `int o(T *, T)` called it, T being `const int` and `int`, and so did eight other forms of a parameter that two arguments deduce (deduce1 to 3); `j(w, 2.5)` over `template <class T> int j(W<T>, T *)` and then `int j(W<int>, double)` was `unknown type name 'T'`, since the table answered the template's type for the name (plainfirst1 to 3); `a(&r.z)` over a `const C &r` called `a(int *)` beside `a(const int *)`, as did `a(r.y)`, `b(r.y[1])` and `a(&z)` in a const member function, and `int *q = &r.z;` built (constplace1 to 9); `int *p = &m;` over `int m[3]` built, and `a(&s)` of `char s[4]` called `a(int *)` beside `a(void *)` (arrptr1). The remembered candidates of a call told not a const place from another: `q(&z)` in `f()` took the candidate of `f() const`.
- FOUR PROGRAMS OF ORDINARY C++, 40 lines each -- overloads over every qualifier, objects' lives, conversions and 80 expressions' types, containers and SFINAE --, built and run beside clang++: the lives, the operators, the namespaces and the exceptions were the same, and the overloads and the types gave nine faults, each built wrong with no word: `static_cast<S &&>(s).g()` called `g() &` (xvalobj1); `k(&vs->a)` of a volatile object called `k(int *)` (ovlquals1 and 2); `v("a")` called v(void *) (strvoid1); `o(&d2)` the pointer to the farther base, `c ? &i : &ci` an `int *`, `c ? &d : &b` a D * with a call at the wrong object (condcomp1); `decltype` of a conditional, of a cast and of a const place (exprtypes1); `s.f(1L)` of `f(int)` beside `f(long) const` and `r(ar)` of `r(T *)` beside `r(T (&)[N])`, ambiguous, took one (ovlobj1, tmplarr1).
- WORDS: an unevaluated operand that a macro writes said its side effect in C++ (unevalcpp4 and 5); a float literal's word stood at a later line's `1.5` (litplace1 and 2).
- FOUR MORE PROGRAMS OF ORDINARY C++, classes, lambdas, templates and inheritance (ordcpp1 to 4, and 5 to 7 of the first): templates and classes were right, and what the others showed, all of it in every version, with no word where nothing else is said: A VIRTUAL CALL RAN ITS OBJECT'S EXPRESSION TWICE, `next()->f()` one object's function on another (vcallonce1, 2); `X(5).c()` of a virtual c made the object twice and destroyed one (tmpvirt1); a virtual function's reference result was a copy, `X &r = p->self();`, or refused, `int &i = p->ri();` (refvirt1, 2); a class with a table was copied as its bytes, the derived class's table with them, so `int f(V v)` of a U called U's functions (slicev1, 2, 4); a derived class's prvalue returned or handed as its base ran no copy and lost its destructor (slicev3); the second value of `x.up().rev().k` was never destroyed (tmpchain1, 2); a name declared in an inner block of a lambda was not captured, refused, and a closure three deep beside a local of its parameter's name was two classes, refused (lamfree1, 2); `p + 4` beside the built-in + took the member (opbeside1).
- A constructor template asked whether its instance takes the arguments exactly made that instance's body where the plain
  constructor was the one chosen: `test/cpp/run/ctortemplate.cpp`, an old fixture, was refused in the trunk (`assigning to
  'int' from incompatible type 'vtag'`). The parameters are asked before the instance is made, in the class, and an argument
  that no walk has desugared yet has the type that a template deduces. `ctorpick1.cpp`, `ctorpick2.cpp`.
- EIGHT MORE PROGRAMS OF ORDINARY C++ (iterators, CRTP and visitors, a machine of bit-fields and pointers to members, constructors
  that throw, the library's containers, promotions, inheritance, lambdas): the last three classes of fault that they showed are in
  every version, each built with no word. A FUNCTION OVERRODE THE ONE VIRTUAL OF ITS NAME AND ARITY whatever its parameter types,
  its `const` or its ref-qualifier, a call of a non-virtual overload through a reference went through the virtual one's slot, and
  an abstract class whose overrider lacks a `const` was made (ovrsig1 to 8); A USING-DECLARATION'S functions were hidden by one of
  other qualifiers, and a name with a virtual or a static function was no set (usingset1 to 3). A CONST REFERENCE TO A NUMBER TOOK
  A POINTER'S BYTES at every site, one to a pointer an array's bytes as an address, one to a bool a pointer's first byte, one to
  another type of the same width the object itself (refvalue1 to 7). A TRY'S HANDLER was entered from the state before every
  statement of the body and from its end: `try { p = new int[4]; fill(p); delete[] p; } catch (int) { delete[] p; }` was a use
  after free; it is entered from the calls that may throw (trythrow1, 2, trythrow_bad1 to 9).
- A VIRTUAL OPERATOR CALLED BY ITS SYMBOL THROUGH A REFERENCE WAS THE STATIC CLASS'S, `r + 1`, `r == o`, `r[i]`, `if (r)`, `(int) r`,
  with no word, in every version: the operators of a class's table were dispatched by operator() alone (ovrop1 to 3). Found by the
  fixture of the overriders' signatures. clang's `-Winconsistent-missing-override`, on by default, said nothing (missover1).
- AN ARGUMENT OF A CLASS WAS NOT COMPARED BETWEEN TWO OF ITS BASES where another argument was better at the other overload: the
  call took the nearer base's with no word, where clang++ says that it is ambiguous (classrank1, 2). And a tag's derived object
  handed to its empty base by value, tag dispatch's form, said `left operand of comma operator has no effect` in a valid program
  (slicetag1). Both by a net of iterators' tags beside clang++.
- THE BRACED LISTS OF AN `auto` AND OF A RANGE-FOR, found by a reduction of one line of cstop5, `auto x = { 1 2 };`, which said beside
  the list's word that nothing deduces its type: of thirty forms beside it twenty-two built with no word where clang++ refuses
  them (`auto y{ 1, 2 }`, `for (int x : { 1, 2 })` with no <initializer_list>, a list of two types or of none, `auto g() { return
  { 1 }; }`, `new auto{ 1, 2 }`, `auto(1)` before C++23, `auto &q = { 1 }`), a range-for's items were not const, and two valid forms
  were refused, an init-capture with no `=` and a class's `static constexpr auto k = { 1, 2 };` (autolist1 to 7, lamcap1, 2).
- THE MERGE OF AREA J'S CLASSES' RULES: its const against no const of an `override` is the signature's comparison; the words of an
  overrider's other result ask the slot and its qualifiers, and their note stands at the nearest base's declaration (ovrsig11).
- A TABLE'S SEARCH BY A MOVING POINTER, `struct ent *find(int k) { struct ent *p; for (p = table; ...) ... return p; return NULL; }`, and C++'s
  `return &e;` of a range-for over a static array were new memory to the safe part, and every caller `plain pointer not consumed`: a
  local pointer whose every value is static storage is static storage (statptr1 to 3, statptr_bad1 to 6). Found by a net of ordinary
  C++, an expression evaluator over a table of operators.
- TWENTY ONE-LINE FAULTS OF TEMPLATES' DECLARATIONS, each a file of its own beside clang++: eighteen differed, eleven of them built with no
  word. Now a head's defaults and packs, a redeclaration's count, a member template that is virtual, a specialization of nothing
  (thead1 to 3), an enumerator that its enumeration's written type does not hold, in C23 too (enumfix1 to 5). THE FIXTURE OF WHAT THE
  RULES KEEP FOUND A MISCOMPILE OF EVERY VERSION: `template <> struct n::A<char>` beside the file's own A specialized the file's (nsspec1, 2).
- AN ARRAY'S ELEMENT OF A CLASS THAT OWNS, given what a function returns of a parameter, was `no owner behind` (oarr1).
- IN THE TRUNK SINCE AREA J'S MERGE a C file's later objects had no words after one that is no constant: `'$ir_quiet'`, never set before the
  first such object was tried as a local, stayed set (afterinit1; area C's complitw3 met it in this area's push).
- ... AND THE REST OF THE TWENTY: a pack outside an expansion, a function template's written argument that its parameter's type does not hold
  (`g<300>()` over a `char` called with 44), and C functions of one name with other types were built with no word (packs1, 2, targfit1, 2,
  targfit_bad1, externc1); an empty fold has its words (emptyfold1). Left of them: `s.q<int>()` of a dependent s with no `template`,
  `T::x y;` with no `typename`, the words of a class template argument deduction that fails, a pack of template template
  parameters (refused, valid), a pointer parameter's `nullptr` under a `*` in a dead arm (refused, valid).
- FOUR LINES THAT THE MERGE HAD BROKEN, asked by the main session: a template defined twice and a template named as its own parameter had no word since the rule of the heads
  (a new goal's variable K was the clause's own, `redecl1`, `tpshadow1`); a scoped enumeration's bound in a function lost the last `')'` of its `(aka ...)` (`cppbd2`); and the read's errors stood after a case label's of a later line,
  since the switch's duplicates are said at its end (`ir_rc_case_pend/1`; `cppconst1`, caseorder1).
- VALID TEMPLATES THAT WERE REFUSED, from the residues of the net of templates' declarations: a pack of template template parameters was `could not read this item`; beside it, in every version: a member class template as a template template
  argument, a template template parameter deduced from a template-id, `f(V<D<T, int>...>)`, `f(V<T *&>)`, a member alias template called, `O<int>::Al<char>()`, a name of the body that hides the parameter pack, and a variable template over a class
  template's own typedef. A partial specialization over an expansion, `struct S<A<T>...>`, was the primary WITH NO WORD, and `f(V<const T &>)` bound T to the reference. ttpack1, ttparg1, packpat1, reftarg1, 2, memalias1, packhide1, varttdef1, 2.
- SYMBOLS FOUND BESIDE THEM: `int f(V<T...>)` was `_Z1fIJicEEi1VIDpT_E` for clang++'s `...1VIJDpT_EE`, a symbol that no other unit has, and a function template over a library's template-id, `std::vector<T>`, had this compiler's own name. ttpsym1.
- `T::x y;` WITH NO `typename` built with no word in a function of a template; clang++'s error, and its warning of C++20's extension where a type alone can stand, by a walk of the template's own tokens (typenm1, 2, each at C++17 and C++20).
- A VALID PROGRAM REFUSED BY THIS AREA'S OWN RULE OF A CONSTANT'S REASON (in the trunk since the first group): after `static_assert((a * b) == 6);` every assertion, bound and case over the constexpr `b` was `function parameter 'b' with unknown
  value cannot be used in a constant expression` (constprod1). Found while a static assertion's requirement was given its own parentheses, `(sizeof c) == 3`, the commonest assertion of C, which was `sizeof(c)` (asreq1 to 3).
- TWO OBJECTS OF A FILE THAT ARE NO CONSTANTS lost the first one's `division by zero is undefined`, which stands after its error (`ir_rc_late_in/0`; ginitdiv1). Found by a net of 24 files of ordinary faults in C, of which 17 were clang's at first.
- TWO VALID PROGRAMS OF test/cpp/run THAT THE TRUNK REFUSED, found by sixteen of its fixtures (no net holds them): a structured binding pack in a function template, `no matching function for call to 'mul'`, and pack indexing, `ts...[0]`, `contains unexpanded
  parameter pack` (tdefbind1, 2, packs3).
- FROM THE SAME NET OF C'S FAULTS: a declaration as the body of an if or a loop, `for (int i = 0; i < 3; i++) int b = 1;`, stopped the read of the whole file; `&a` of a `register` parameter was taken with no word (bodydecl1, regparam1).
- A MEMBER OPERATOR WITH AN EXPLICIT OBJECT PARAMETER (C++23's deducing this), `bool operator==(this const B &a, const B &b)`, was `must be a binary operator (has 3 parameters)`: the object counted twice (thisop1, 2).
- TWO FUNCTION TEMPLATES THAT THEIR CONDITIONS TELL APART, `template <class T, typename EnIf<C1>::type = 0> int kind(T)` beside the one of C2, were `template parameter redefines default argument` (thead4, 5); C's tortcpp11 found it.
- FROM THE LIST'S RESIDUES, PROBED AGAIN: an array past 60 bits in C++ and its size stopped the build with cocolog's own error; an item that a refusal ended inside a template left the template's head open for the rest of the file; a bit-field's width that calls a function was taken; `int f(int a, *p)` was `could not read this item` in C++ (arrlarge1 to 3, tmplback1, bfcall1, paramstar1, 2).
- FOURTEEN COPIES OF THIS AREA THAT NO FIXTURE CAUGHT, run over the merged tree: nine guards that other areas' rules hold now are gone (a const reference to a number that takes a pointer, six; an argument that no walk has desugared; a throw of an implicit copy and of a statement expression's value), and five got a fixture (ovrop3, ovrslot1, 2, usingst1; trythrow_bad9 for the implicit assignment).
- `char *s = "abc";` IN C++ HAD NO WORD, clang++'s most common warning (-Wwritable-strings), and `wchar_t *w = L"abc";` was refused, valid C++ (wrstr1 to 4). Found by 28 files of ordinary C++ faults.
- A CLASS TEMPLATE'S CONSTRUCTORS, destructor, conversion functions and nested classes' members said their own words in an instance alone; the note of a member function's instance spelled `V<char*>` (instspell1).
- THE 1104 PROGRAMS OF test/cpp/run WITH NO CONDITION OF THEIR OWN, built and run over this area's tree on a helper computer: 30 were refused or gave another output, 21 of them known; six of the others mended here -- fnspec (an explicit specialization of a template declared before it and defined after, and of the second of two templates), memberaliasttp (a member alias handed to a template template parameter inside a class template), itanames (a labeled extern "C" declaration, then its definition), nttptyped (a static const auto member), generic and deducethis -- each a valid program that no net held (fspec1, 2, memttp1, cfnasm1, staticauto1).
- stdcompare2, stdvariantcmp AND std::compare_three_way, refused since this area's rule of a template's written arguments: a pack's second argument was held to the parameter after the pack; and an array of a namespace's enumeration had no bound since area E's rule of an instance's arrays (packargs1, ttargs1, nsarrb1, 2).
- FROM 48 FILES OF ORDINARY C++ FAULTS, of which 36 were clang++'s: a bare call of a non-const member in a const member function, `undeclared` (a base's called the file's function of the name, with no word); a template's conflict of a pointer's or a class's type unsaid; a switch's note at a variable before it (constbare1, tmplconf1, switchby1).
- ... `true = 1;` built; `A::A() { }` over a struct with no constructor stopped the desugaring, every word of the unit lost; a candidate's count left out the default arguments of the declaration before it (noplace1, oolimpl1, dfltcand1).
- `string s = "a"; cout << s << endl;` WITH NO `using` BUILT, WITH NO WORD: std's names are the bare ones in the desugaring. 61 of them are asked at each use now, in clang++'s words with their notes (stdbare1 to 5).
- A MEMBER FUNCTION'S `return { a };` of a deduced result stopped the lowering, `auto_result('S')` (autolist8). Seven guards of the static pointers' rule, of a range-for's among them, that no copy's fixture caught: three gone, the others with a fixture of their own (statptr4).
- `pre<int>(v)` OVER `template <class... T> int pre(V<A<T>...>)` AND `f<int>(v)` OVER `f(V<T...>)` WERE `no matching function`, valid C++: the pack of which one argument is written was taken for given whole. Found while a copy that no fixture caught was asked for one (packext1, 2). Four more redundant guards gone.
- FROM 11 MORE FILES (6 valid C++20 programs, 5 of faults): `struct R { Pl p = {1}; }` and `static inline Dt d = {21};` of an aggregate refused by the rule of a default member initializer, valid C++ (dmibrace1, and test/cpp/run/plaindtors.cpp); `int &&r = c;` over a const lvalue by the lvalue alone (rrefdrop1); a false `static_assert(std::is_same_v<T, int>)` without its requirement (tmplreq1 to 3); no word of an `i` after a loop whose body declares it again (forredef1).
- `template <class T, class U> int g(T, U); template <class T> int g(T, int);` AND `g('a', 1)` CALLED THE FIRST DECLARED, with no word, in every version until this round, which said `ambiguous`: a parameter of a type of its own was deduced of any in the partial ordering. The textbook's overload; no fixture and no program of the gates had it (tmplorder1). With it `n(T *, const S &)` beside `n(T, S)`, and `f(const S &)` beside `f(S)` declared only, which clang++ refuses (ambval1, 2).
- `z.f(&i, 2)` over a base's overloads that a using-declaration names (usingset3) was refused since 452542d7, where this area took a guard out that no copy's fixture had caught: a guard taken out is asked of the whole list, not of its own fixtures.
- `auto [it, ok] = m.insert({"a", 9});` OVER A `std::map<std::string, int>` WAS REFUSED, `use of undeclared identifier 'it'`, in every version: a structured binding whose initializer makes a temporary with a destructor stood in a block of its own (bindtemp1, 2). No fixture and none of the 1131 programs of test/cpp/run had it.
- A MEMBER'S NOTES WERE AT ITS CLASS'S DECLARATION, clang's are at the last one before the error, the definition out of the class with that one's parameters' names (outdecl1 to 4); `c.m(1)` over a const object and several members named one member's `this`; a base's member called bare with a wrong count was `use of undeclared identifier`.
- `Par("1 + 2").run()` OVER `explicit Par(std::string_view)` WAS REFUSED, `no matching conversion for functional-style cast from 'const char *' to 'Par'`: J's rule of a value that no constructor takes judged a cast as a copy-initialization, whose constructor takes no second user's conversion. A valid program of a kind that every parser has; no fixture of the gates and none of the 2,700 of this step had it (castuser1). Beside it `(Box)s` of a scalar that no constructor takes, a conversion to `const S &` bound to an `S &`, which built (castuser2 to 4).
- `len(q)` OF `size_t len(std::string_view v)` OVER A `std::string q` WAS REFUSED, in every version, 1.6.195's too: the parameter's type is kept by its scoped name, which the conversion function's search did not look up (svconv1). None of the 1131 programs of test/cpp/run writes it with the scope.
- `S(s).inc()` STEPPED `s`: a functional cast of an object to its own class that constructs nothing was the object itself, in every version since 1.6.66: `bump(S(s))` of `void bump(S &&)` wrote `s` too. WRONG OUTPUT, no word, no fixture (copycast1). The cast is a prvalue now; `((S)s).a`, refused by name, reads the operand's member (copycast4).
- A CONTAINER OF THE PROGRAM'S OWN WHOSE begin() MAKES ITS ITERATOR BY A CONSTRUCTOR, `It begin() { return It(e); }`, WAS REFUSED by the safe part, `no owner behind: '$it_3'`, where `return It{e};` of an aggregate built (iterown1, 2): the C++ textbook's iterator. Its value borrows the container, for the aggregate too, whose use after the container's end was built (iterown_bad1 to 4).
- BELOW C++20 `S(1)`, `(S)1` AND A TEMPLATE'S `T(k)` OVER AN AGGREGATE BUILT, which clang++ refuses (parencast1 to 3); `T{k}` over a plain struct in an instance, valid, was refused (copycast3).
- `struct S { static int k; auto get() const { return k; } };` AND `struct S { int r; decltype(r) i; };` WERE REFUSED in every version, `auto_result(S)` and `decltype_unknown`; and `char b[sizeof(d)];` in a class template took the size of a local `d` of the function that made the instance, WRONG OUTPUT (sdecl1, mdecl1, 2, msize1, 2). Found by programs of 10 to 15 lines of a kind, not by any list.
- THE LISTS OF THE OTHER AREAS FOUND WHAT THE OWN ONE DID NOT: of `lists D,F,R` 28 lines were red, seven by this area's work of the morning -- a guard taken out as MISSED that kept bigarray5's bound, two declarations of one function by a typedef taken for two overloads (externc1, ooltypedef1), an overload set beside a pack partially written that ran the wrong function (packexpl1, setdecl10, setdef6) --, all mended.
- `for (auto [i, n] = f(); i < n; ++i)` WAS REFUSED in every version, `use of undeclared identifier 'i'` (forbind1, 2); an arena's `make<T>()`, a placement in the middle of its buffer, was new memory to its caller (arenaown1, 2).
- `struct Bot : Mid, Oth` OVER ONE VIRTUAL `Base`: a member that Oth declares again was the Base's, down the first base -- a function, its default arguments, a data member, a static one --, WRONG OUTPUT in every version, no word (hidebase1, 2). `st[n] = Nd{v, h};` of a `const int &v`, every container's store, was refused by the safe part (refitem1).
- `using P = std::pair<double, int>; std::priority_queue<P, std::vector<P>, std::greater<P>> q;` IN A FUNCTION THAT RETURNS A CLASS, Dijkstra's as every textbook writes it, was refused, `not lowered yet: item(function(...))`: the elision of the returned local asked the types of the others too, by the block's alias that no scope knew yet (nrvoalias1).
- `typename Out<T>::template In<char> two;` IN Out's OWN BODY, a member of the current instantiation's member class template by the class's template-id, was `the check or the lowering failed without saying why`: a template-id was a scope only where its instance was complete (outselfid1).
- WRONG OUTPUT IN EVERY VERSION, POINTERS TO MEMBERS OF A SECOND BASE: `int (C::*g)() = &C::f;` at file scope, a table of them, `static_cast<int (B::*)()>(pc)` and `static_cast<int (C::*)()>(pb)` of a member function, `static_cast<int B::*>(&C::c)` and `reinterpret_cast<int C::*>(&B::b)` of a data member called or read the wrong sub-object, no word; `&C::b` of a second base's data member was refused, and its type was C's where it is B's (memaddr1 to 4). The residue of hidebase1, 2 is gone with them: an enumerator, a static constant, a type and `&Bot::f` in a virtual diamond (hidebase3, 4).
- A CALL THROUGH `int (T2::*)()` JUMPED TO ADDRESS 1 where T2 inherits its virtual function through a second base of a diamond and its own first table is empty, and through `int (A::*)()` made by a static_cast from a polymorphic class's; `__is_polymorphic`, `typeid` and `dynamic_cast<void *>` of such a T2 were wrong too (memaddr5, polyinh1).
- `call to undeclared function` is said again after the block that holds the first call, as clang declares it there; a `case` that calls one had the word twice (implblock1, casecall1).
- WRONG OUTPUT IN EVERY VERSION, NO WORD: `B *p = static_cast<B *>(&gd);`, `void *v = (B *)&gd;` and `const B &r = static_cast<const B &>(gd);` at file scope and in a static local, B a second base, held the whole object's address (basecast1 to 4); found by a probe of one class over every constant form of its bases. `&static_cast<B &>(d).b` was refused by the safe part, and a store through such a cast passed it (basecast_bad1).
