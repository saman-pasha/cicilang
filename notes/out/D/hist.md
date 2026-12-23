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
