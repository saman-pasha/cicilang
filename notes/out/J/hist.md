### J: every error of a unit (A9, A16, A17, A25, A26, A61, B29, B30, B31, B44, B47, C116, D21, D23, D36, D41, D42, D63, D64, F46; in part A53, C36, C60)

A build ended at its first error, where clang says each. Three functions with an undeclared name each gave the first; an
error of the safe part, which runs before the lowering, hid every error of the lowering; a stop of the reader gave its own
word alone; the preprocessor ended at its first bad directive. Six areas' items asked for one design, and it is one file now,
`library/ccl_recover.pl`: an error is a word of the lowering's list, `w(err(E, Note), P, L)`, and the walk goes on. The driver
alone asks it (`'$ir_goon'`, `'$ccl_goon'`), so the doors answer the first error as they did.

THE LOWERING (`ir_rc_item/2`, `ir_rc_again/3`, `ir_rc_stmt/1`, `ir_rc_head/2`). A function that throws is lowered again, a
statement at a time; an expression's operands are asked from the leaves up, and what stands over a refused one says nothing,
as clang's RecoveryExpr. The first form noted the statement's one error: `f(a, b)` over two undeclared names said the first.
THE CHECK (`ck_fn_checked/5`): each function's refusal waits, and is dropped beside clang's error of the function: `char *p =
undeclared_fn(2);` was `plain pointer not consumed`. A function that uses `own` keeps the safe part's word alone -- found by the
safe fixtures: `flow_escapes.c` and four more had the lowering's words of what the refusal was about beside it.
THE READ (`ccl_rc_parse/2`, `ccl_rc_fix/4`): the tokens of an item that the parse stops in are put right as clang's parser goes on
over them, and the item is parsed again. A comment in the middle of a clause's line took its goals away once more: the clause
answered an `existence_error` that a catch ate, and the note was missing with no word.
THE PREPROCESSOR (`pp_dir_refuse/2`): its errors are among its own words. Area A wrote an evaluator of `#if`'s conditions the same
day; its evaluator stands, and its errors go on. `#if 1 || 1 / 0` was false, and the other group was built with no word.
A `#define` whose text is no macro's was taken: ten forms are clang's errors where the directive stands (`pp_define_fault/2`).
THE NOTES (`dr_en/3`): the previous definition, declaration and case, the callee, the parameter, the const object, the forward
declaration, a jump's array; a declaration's place is found among the file's tokens, after the error alone.
C++ (`cpp_rc_item/2`, `cpp_rc_units/2`): the desugaring stands before the check and the lowering, so its error is kept in the
tree, `'$refused'(K)`, and is said by the lowering in its place among its own. An error of the unit's own passes -- a class's
registration, an overload's -- leaves its item out, and the unit is desugared again. `auto x = nosuch;` was `not lowered yet:
auto(x)`: it is `use of undeclared identifier 'nosuch'` (`cpp_rc_undeclared/4`). A call that no function takes has clang++'s notes of its candidates (`cpp_rc_cands/3`).
FOUND BESIDE: a static declaration after one that is not, a tag named by another key and an enumerator beside a function of its
name built with no word (`ccl_redef_storage/7`, `ccl_refuse_kind/1`).

THE PROOF. The IR and the words of the 349 C run fixtures are the ones of 1.6.195, byte for byte. A net of two errors: each of
299 C++ refusal fixtures with a function of an undeclared name put at its end; of these 24 stopped before the second error with
the first form of the C++ part and 2 with the last. The extra words of the net are the safe part's, which clang has not.

LATER IN THE ROUND. A static assertion says its requirement and its value as clang writes them (`dr_assert_note/3`; `static assertion failed:
no` was all). `extern int q; double q;` in one block built with no word (`ck_linkage_clash/3`). A name in a statement of several lines is said
at its own line, and a static local's at its function's (`ir_gconst/3` took the last file-scope object's). `P(+, -)` over `a ## b` is clang's
`pasting formed '+-', an invalid preprocessing token` -- the first form said it of GNU's `, ## __VA_ARGS__`, which a probe of a valid program
beside it showed. Each number that is no constant is an error; the native lexer does not end on `1.5e;`, which no file had reached, the
run having ended before the driver's walks, and the driver's lexer reads such a number as a name (`dr_number_codes/2`). `-nobuiltininc` and a
library header that wants <stddef.h>: clang's fatal error at `stdio.h:34`. The items of a C++ namespace, class and template are read on after a stop
as the file's are; a first form ended the read there, by a guard that no fixture could catch, and is gone. The words of the lines
before a missing header are said (`dr_words_before/3`). `test/c/enumfaults.c`, a fixture of the driver gate, had each word twice for a day: an
enumerator's stop says the file's later enumerations' faults too, and each of them had a stop of its own (`ccl_rc_own_words/2`).

A macro whose body is an attribute's name and its argument alone, `#define B aligned(3)` in `__attribute__((B))`, was asked by no
walk of the driver's, which put the macros in place only where one of them held `__attribute__` (C60; `attrs4.c`, `attrs5.c`).

Two words of one line stand in the line's order where each names a token (C36): the walks of the tokens stood before every error of their
line. The net of that rule showed a stop of the C++ unit's loop: `const int a; const int b;` on one line, or `const int a, b;`, gave the
same words twice, and the loop took the second for the first one again and ended the unit (`cpp_rc_own_fault/5`, `cpp_rc_apart/3`).

A net of random faults (a name, a `;`, a parenthesis, a brace, a keyword or a comma changed in a C fixture, the errors held to clang's)
found what the written pairs had not: a statement that an undeclared name begins ended the unit in `could not read this item`; two
stops of one line said the first alone; a unit of two such statements was TAKEN, with no word and exit 0, since the item left out had
said nothing (now the first stop is an error in any case); and a statement's typedef with an attribute, `ai y;`, was for a day a name
that nothing declares, whose object the rest of the function then had not.

A comparison of the words of every file of `test/c` between two trees found that the ordering of a line's words had lost the attributes'
words of twelve fixtures of the driver gate where a word with a note stood on the next line; `order2.c` holds it.

ROUND 1 AFTER THE PAUSE OF 2026-12-23 (1.6.214): WHAT THE BUILD SAID NOTHING OF. The recovery's own nets of two errors had found no more; so 226 faults
of one line each were written -- a declaration, a statement, an expression that clang refuses -- and each was put alone, as the second declarator of a
declaration, in a block, in an own header, after another error, in a template's member and in a lambda, in batches of one command, and the words held to
clang 23's (`fl/gen.py`, `fl/run.py`). The recovery was not at fault for the most: of the C++ faults a third said NOTHING, and the program was built. Each is a
rule now, most of them asked before an item is desugared (`cpp_item_fault/4`), the item standing after its words.

WRONG ANSWERS WITH NO WORD, which the net found beside its faults: `const K &k = x;` over a `K(int)` read K's members out of the int's bytes; `struct R { int a[2]
= {1, 2, 3}; };` wrote past the array; `enum E g; f(g);` called f(int) beside f(E); `double *y = E();` over an `operator int *()` took the pointer.

VALID PROGRAMS THAT WERE REFUSED, each found by the valid program written beside a rule: `int d = &a[3] > &a[1];` and `&x != 0` at file scope; `0 && 1 / 0` in a bound;
`int a[std::integral_constant<int, 3>{}]`, `case cn:`; `struct T { int a = 4; } a; ... auto c = a;` and `decltype(a)`, whose type was the definition itself; `P p = d;` of
a derived object; `int m[2][2] = {1, 2, 3, 4};` of a member; `struct Q : P { using P::P; Q() {} };`, two definitions of one symbol; `if (v)`, `switch (v)`, `*v` and `v[1]` through a
conversion function; a range-for over a class's object bound to an array's elements.

THE ACCESS OF A CONSTRUCTOR was its class's most open one: `class C { C(); public: C(int); }; C c;` was built. Each constructor has its own now, asked of the one that the arguments
choose. The first form asked it of a member that a constructor makes with no body's class in force, and refused a friend class's member; `access2.cpp` holds the places where a private
one may be named -- a member, a friend, a friend template's instance, a nested class, a derived class, `std::make_shared` over a passkey.

A NET FOUND WHAT THE FIXTURES HAD NOT: the rule of a scoped enumeration for a number's parameter took a class's own value for a misfit where the class has one constructor of a number, so
`C cp = a;` was `no matching constructor` for a day (test/c/group193/tl2.cpp).

THE INSTANCES' BODIES. A template's function was walked once, with no recovery: its first error ended it, and the note `in instantiation of ... requested here` stood after no word of the
desugaring's. The body goes on now, and the errors of a statement that depends on no parameter are the definition's, said once. The note stands before the error's other notes, as Sema's
does (`dr_inst_say/1`): `insert an explicit cast` and `expression evaluates to` had stood before it. A class instance that a static assertion refuses has its chain of requests, `'$cpp_ci'`.

THE BOX. A file asked alone waits for a slot longer than it runs: the lists and the nets are asked in batches of one command, and the files that differ there alone (`lb.py`, `net2.py`).

THE MERGE OF 1.6.214 (two of them) FOUND EIGHTEEN RULES THAT TWO AREAS HAD EACH, and the two copies of one rule disagree where they meet: `cpp_no_bool`, the walk of a prototype's
scopes, the note of a block's declaration, the arguments of a construction. Each is one now, and the choice was made against clang, not by whose it was: of C's first and last declaration of a
function in several blocks clang names the first, and the file's own before any. AND A MERGED TREE REFUSED VALID PROGRAMS THAT NEITHER HAD REFUSED: `B{1, 2}` over a plain struct met a check of
`B(1, 2)` written for the parentheses, and `A{1}` one of a class's constructors. No fixture of either area held it; two words of `-Wunused-value` in an old list line did, as a line that differed
for another reason. The valid program of each form stands beside it since (`braceagg1.cpp`, `braceagg2.cpp`, `instvalid1.cpp`).

A VALID PROGRAM THAT THE TRUNK REFUSED, found by the valid program written beside the instances' faults: a member whose type a specialization's scope names, `typename Traits<void>::type a;`, was
`not lowered yet: typedef('Hv.void')`: a check joined the scope's names as text, and one was a template-id.

WHERE THE ERRORS WERE LOST. The nets of one fault said 313 programs built with no word at the round's start and 17 after it; the rest of the lost ones were hidden: an error of the desugaring's own ended the unit
with nothing beside it, and `not lowered yet: base_not_registered(...)` stood for a class name that nothing declares. The uses of a class that is not complete were C's words alone, and C++ laid the class as a
struct of no members: `p->x`, `*p` in an expression, `catch (I &)`, `throw *p`, `I::z`. A class template's instance was registered whole or not at all, so `T a;` over void was a program.

A WORD'S PLACE. The words of a block's class's member functions came after the function that holds the class, where a closure's have stood in their place since 1.6.196: the same walk took them, one
condition; a second walk that was written first, by lines, put them wrong beside the words that clang holds to the function's end.

EACH ERROR OF A REFUSED STATEMENT. The desugaring ends a statement at its first error, so `gf(s->zz, p.a)` said the second alone: the first is the lowering's, which never saw it. The statement is asked again
from its operands up, each refused one an error and what stands over it silent, clang's RecoveryExpr; and a body with one refused statement had lost its form's errors too -- a name declared twice, a `break`
with no loop, a label that is not there, two defaults, a jump into a scope --, since the check left the whole function out. The jumps' errors have clang's order now, the last first, and their notes.

WHAT THE PROBES FOUND BESIDE. `f(p)` over a `f(const int &)` and an `int *p` was built at every site, the pointer's bits the number's; `m = "a"` over an `operator=(int *)` too. The fixture that keeps the valid
forms beside the rule then failed on three of them: an array for a `const int *const &` handed its own address, a segmentation fault, a pointer for a `const bool &` had its first byte read, and a `const F &` of an
`enum class F` took no F, a valid call refused. `auto [a, b] = d;` over a class whose members are its base's was refused, and so were `for (char c : "ab")` and `if (int a = 1; int b = f(a))`; each was met by a probe of a
fault beside it. A warm HOME served a kept IR of the library before the edit for three probes of this step: a probe that builds runs with CICILANG_NO_IR_CACHE set.

EACH TYPE NAME THAT NOTHING DECLARES, AND THE PATHS AND TEMPLATES THAT NOTHING DECLARES (1.6.214). `int f(nosuch a, nosuch2 b) { nosuch3 c; }' said the first type alone, `void f(const nosuch &a)' was `syntax error: could not
read this item' with every other error of the item lost, `nosuch<int> a;' and `int nosuch::f() { return 1; }' were BUILT with no word, a class with a `std::vector<int>' member in a file with no header ended the whole
unit (`template_without_body(vector)', no line), and `n::y' was `use of undeclared identifier 'y''. The signatures of an item are walked before it, each name said at its line and an int from there on; the reader takes
the name for a type where C++ can have nothing else; a path is asked part by part. `std::vector<int> v;' in a block is clang's expression, three errors and `v' undeclared from then on. 118 programs of one fault a line,
in lists asked in one command each, were the reductions: 97 of them have clang's words now, 31 had them before.

WHAT THE PROBES FOUND BESIDE. The 396 light programs of test/cpp/run read by one command found five valid programs that rules of this step's earlier commits refused, which no line of the lists held: a class template's member
over the class itself (`inprogscope'), a computed goto (`gnulabelscpp'), a default argument that names the class's enumerator (`usekept'), an override of an unavailable function (`unavailkept') and a template's own scoped
enumeration (`enumscope'). Each is mended and one fixture, `validkept1.cpp', holds the five. `for (s 3; s < n; s++)' lost the errors after it in C (`stopblock4.c'), a rule of this step for C++ that C reached.

A NAME THAT IS NO VALUE (1.6.214). `return S;', `T + 1;' and `s.f;' of a member function were `use of undeclared identifier' and `no member named 'f' in 'S'': clang++ says what the name is. A static member function through an
object, `int (*q)() = s.h;', a valid program, was refused beside them.

MAIN'S OWN RULES, A BLOCK'S DECLARATION OF ANOTHER KIND, AND THE ERRORS THAT WERE LOST BESIDE THEM (1.6.214). `void main() { }', `static int main()', `int main(char a, char **v)', `int main(int, char **, char **, int)', `inline
int main()' and a global `int main;' were each BUILT WITH NO WORD in C++, and the parameters' in C; clang's Sema::CheckMain is written once for both (`ccl_main_errs/3'), the warnings of -Wmain and -Wmain-return-type in the
lowering's walk of the items (`ir_main_warn/4'). Of 78 one-line programs over `main' 67 have clang++'s words, 17 before; of 62 in C 55. `int g(void) { extern int g; }' and `int x; int f(void) { int x(void); }', found beside them,
were built too. `g(a b)' in a statement was `syntax error: could not read this item', the item's other errors lost.

A FALSE STATIC ASSERTION OF AN INSTANCE (1.6.214). `M<int, 3> x; H<No> h;' over two templates with false assertions said the second alone, and with a third use `no template named 'B'': the assertion threw out of the unit's walk, and
the walk that comes after leaves out the item of the error's line, the template. Each instance's is an error of the instance now and its class stands; one that a pointer names waits for the use that asks it complete.

VALID PROGRAMS THAT WERE REFUSED (1.6.214), found by the whole net and by the 396 light programs of test/cpp/run: `out::v2::f(3)' through an inline namespace, `G<N - 1>::v' of an enumeration (both rules of this step), `[&xs...]' (no
version read it), `struct O { struct P { struct N { int a; }; P::N m; }; };' and `class K { K(); ~K(); }; struct D : K { };' (the trunk's), `elem<int>(vtag())' beside a constructor template (the trunk's 1.6.216).
THE MERGES had left two rules for one fault, -Wvexing-parse's, each warning said twice, a second road for a plain struct made of a derived object that asked no access, and an elaborated enumeration's key lost in every word;
one rule each now.

C++'S PIECES AT A STOP (1.6.214). Of 55 one-line programs that break one of C++'s own forms -- an access specifier with no `:', `new ;', `namespace n int', a named cast with no `<' -- 43 have clang++'s words, 19 before; `static;' was
`syntax error'. A FUNCTION WHOSE DEDUCED RESULT NAMES WHAT NOTHING DECLARES was `not lowered yet: lambda_result_type' at no line; it is walked, and its result is void where each return is lost by the name, as clang's is.

A SPECIALIZATION'S ORDER (1.6.214). `int k = f(1); template <> int f<int>(int a) { return 2; }' built, and so did a second specialization, a second explicit instantiation, a specialization over `nosuch' and one of a class template
after an object of it: of 58 programs over these forms 3 had clang++'s words, and all 58 have now. Found beside them: a member function of `template <> struct B<int> { ... };' that nothing calls was never walked, so that its
errors were lost; `struct H { B<int> *p; }; template <> struct B<int> { int k; };' made `B<int>' of the template's own body, a valid program refused (the trunk's too); `template int v<int>;' of a variable template was refused by
name; and of `template <class T> int two(T); template <> int two(int *) { return 2; } template <class T> int two(T *); template <> int two(int *) { return 4; }' a call `two(p)' ran the first's body, a wrong value with no word.

A STATIC DATA MEMBER'S INITIALIZER AND A DEFAULT ARGUMENT (1.6.214). `struct B { static int *w; }; int *B::w = 3;' built: of 29 programs over a static data member's initializer 11 had clang++'s words, 27 now; of 25 over a default
argument 5, 24 now, `void f(int k = nosuch);' among the 20 that were built with no word -- a default was asked where a call took it. `B<int>::w = &x;' over `template <class T> struct B { static T *w; };' was `expression is not assignable':
the qualifiers of a pointer's base were read as the object's, and the member folded to its first value (a valid program refused, the trunk's too).

THE MERGE OF AREA C AND AREA I left two notes for a deleted constructor and two rules that throw a deduced result's own error; one each now. A variable of an edit that took a name of its clause, `C', made a rule of the
operators' count compare the class with a number; the old fixture decls3.cpp said so.

A COPY THAT NO CONSTRUCTOR MAKES (1.6.214). `struct S { S(const S &) = delete; S(); }; S f(S &s) { return s; }' built, as did `g(s)' over `void g(S)', `throw s;' and a private copy's: of 24 programs 12 had clang++'s words, 22
now. Held to a valid program beside them, `throw t;' of a local whose copy is deleted was refused (the trunk's too) and one with both constructors ran the copy: a local is moved into its exception.

THE MERGE OF AREAS B, C, D AND F, AND WHAT ITS PROBES FOUND (1.6.214). Three merges of 44 to 60 commits a side; the forms that two areas had written each have one set of rules now, the trunk's where both had clang's words (main's, the
capture list's, the named casts', the scoped operators'). Of the 363 fixtures that B and F brought, five were wrong over the merged tree and are mended, each by a rule of one side that the other had not met: a comparison in a static
initializer said a logical not twice, a variable template's comma twice, an enumeration's object lost its key. The probes beside them: `x9 w, v;' said the type's error twice, the second time at the file's NEXT use of `x9'; `x9 z; int z;'
said no redefinition in a block and `with a different type: 'int' vs 'x9'' in the file; `int m = k + zz;' was said after every later item's error; and `p = m;' of a block's enumeration named `enum M.local_2_1iwhuf'.

DECLARATIONS, BRACKETS AND A FOR'S HEADER THAT ANOTHER TOKEN CUTS (1.6.214). 200 one-line programs in lists, each held to clang 23 in C and in C++: `int a, int b;', `int a-b;', `int b[3, 4];', `for (int i = 0, int j = 1; ...', `int k = foo(n;' and
`if (c) int y = 2;' were `syntax error: could not read this item' or lost what follows; all but five of them have clang's words now. Beside them: `case (char *)0:' built in both languages, `struct S { ... } s;' had the type `S' in every
word where clang 23 says `struct S', a typedef of an unnamed struct was `struct <unnamed>', and `_Bool f(void) { int k; int *p = &k; return p; }' was refused by the safe part. Left: the error of `b[1 = 2;' stops its statement's own
`expected ']'', and `int a<3;' at file scope in C++ is a syntax error.

A FAULT'S EVERY PLACE (1.6.214). A matrix of 500 faults of one statement each, in ten places -- alone, as the second declarator, in a block, after another error, in a lambda, in a loop, in a namespace, in a switch, in a template's
function and in its member -- held to clang 23: of C's 1245 lines 1146 had its words at the round's start and 1196 have them now, of C++'s 2760 lines about 2180 and 2516. What was lost had few causes. A template's own text said its first
fault alone; an object whose initialization is refused was no object after it, so that its uses were silent; a statement's error in a lambda had the safe part's word beside it. AND WHAT WAS BUILT WITH NO WORD, found by the forms beside each:
`sizeof(s.bf)` of a bit-field everywhere, `sizeof(void)` in a C++ initializer, `int *x = p - q;` and `p == sizeof(int)` in C++, a switch's jump past a variable-length array, `fr(1).a = 2`, `const int &r = s;`, `int A::*p = &B::m;`, `v[0] =
2` over a `void *`, `new int(nullptr)`. A SEMICOLON THAT IS MISSING AFTER `int g[2]`, `int a[3] = {1, 2}` or an attribute, before a declaration on the next line, was `syntax error: could not read this item`, and so was `T 3;`. VALID PROGRAMS THAT
WERE REFUSED, met beside them: `if (n) T x;` and every declaration that a type's name begins as a statement's part, `(S)n` of an aggregate in C++20, `noexcept(k)` in a lambda that captures nothing. Left: the second error of a cast whose
bracket is missing, `(int p;`; the word `unused` of a member reached by the wrong operator; two errors of one text on one line are one. J50's guard, an attribute after a typedef's name in the walk's table of types, was caught by nothing
and is gone: the read's own table has the name.

**A TYPE WHERE A VALUE IS WANTED, A CONST THING REACHED BY A NAME, A HEADER CUT.** `n = int;`, `return int;` and `f(int)` said a
syntax error of no word and lost the rest of the file; they say clang's now, in C and in C++. A member function that wrote through
a `const int *` or a `const int &` of its class was BUILT, and so was a lambda that captured one: the program changed an object
that is const. A scalar cast to a class that nothing makes of it has clang's word with its constructors at each name -- a local, a
member, a capture --, and C++20's aggregate from its first member's value, valid, is built. A for whose header its block cuts goes
on with its variable. Fixtures: typeoperand1 and 2, ptrconst1 and 2, castcls1, castagg1, forcut1, safebeside1. Copies J386 to J407.

**WHAT THE FORMS BESIDE A JUMP AND AN ASSIGNMENT SHOWED.** Three programs built with no word and wrong: C++'s `typedef int T[n]; n = 9; T a;` made
nine elements; a goto past a variable-length typedef jumped over its bound; `s = 3` over a class whose `operator=` is deleted or private copied the
bytes of the converted temporary. Three valid ones refused: a statement expression whose value a label precedes, a computed goto inside a
variable-length array's scope, a lambda that names a typedef of a variable bound. And `a = zz` over a const object, an array or a constant said the
place's word alone in C++, where clang++ says the undeclared name's: the value is walked first now, and an assignment whose value has an error asks
nothing of its place. Fixtures: gotovla1, selabel1, vmtypedef1, rhserr1, delassign1, semitop2. Copies J408 to J418; J360's guard is gone.

**A MEMBER'S FAULT TAKES NOT ITS CLASS, AND A MISSING `;` NOT THE NEXT LINE'S NAMES.** 90 programs of one member's fault and one use of the record, 60 of a missing semicolon
before a typedef's name, each held to clang 23 in C and in C++. `struct S { struct Q b; int c; };` over a Q that is declared only lost S in C++, and every use of it had a word of its own; so did
`S b;` in S, `auto b = 3;`, `typedef struct S { Unk a; } T;`. `struct S { int *c = 3; int d = 2.5; };` was no IR and `the check or the lowering failed without saying why`; `struct S { int b{2.5};
};` was built. `typedef int *T` with no `;` before `T y;` made T no type of the file in C++, `struct S { ... }` with none before `U y;` declared a second U, and `int x` before `T w;` lost w. AN ARRAY
MEMBER OF A NEGATIVE SIZE WAS SAID TWICE in C++, in the trunk since the check asks it too. Fixtures: fieldfault1, dfltarg1, dmifault1, unktypedef1, semitag1 and 2.

**A TYPE'S NAME BEFORE ITS DECLARATION, C'S AND C++'S, AND THE TEXT OF A TEMPLATE THAT NOBODY INSTANTIATES.** The mechanism's largest hole of this round: `typedef A B; typedef int A;`, `A x;
typedef int A;`, `struct S { A a; }; typedef int A;`, `int g(A x) { ... } typedef int A;`, `(A)n`, `sizeof(A)`, `A + 1` and C's own habit `typedef struct { int v; N *next; } N;` were each built with
no word, or had `unexpected type name 'A'`, a word of a later line's knowledge, and `typedef A B; typedef B A;` ran without end. The reader notes the names that it guesses to be types and marks them in
the items before their declaration. Beside it: a C function with one parameter of an unknown type lost every error of its body, `(Q *)n + zz` said zz's error and not Q's, C++'s `sizeof(Q *)` was the
size of a pointer to nothing, in a function, a bound, a member and an enumerator, and `template <class T> int g(T n) { return n + f("a"); }` was taken: a dependent expression was walked not at all, and
its parts are walked now. THE MERGE OF THE TRUNK (its 1.6.217) had two rules for one form five times -- the size of an incomplete type, a bit-field's size, a string
literal for a `char *`, a default argument's one word, a size's own type name --, and the areas' lists over the merged tree found what neither side's fixtures had: `P p{1}` of a plain record as a default
member initializer refused (a valid program), a pointer to a member behind a const reference refused (another), `_Generic` over an undeclared name without end, and eleven orders and words. One rule is left
of each pair. Fixtures: latetype1 and 2, sigunk1, castunk1, sizeunk1, tmplpart1.


**A CLASS BEFORE THE LINE THAT COMPLETES IT.** The same hole for a class that latetype1 showed for a type's name: twenty-two forms of `struct A; <a use that needs A whole>; struct A { int k; };` were built with no
word in C++, where the same use of a class that nothing completes had its words: the desugaring registers the file's classes before it walks one item. The reader keeps the tags that are named before their body
(for a program that has none the cost is one test a tag), and the line of the body answers. What C++ takes -- prototypes, pointers, static members, an extern object, a template's text and an instance whose class comes later, a
friend, a typedef -- runs as clang++'s. Beside it: a late type's name had no `did you mean', and one that a later line declares corrected a name before it. Fixtures: incbefore1 and 2, latetypo1. Copies J495 to J512.


**A NAME OF A NAMESPACE USED WITH NO PATH.** The largest silent hole of the round: twenty-six of thirty-eight forms of `namespace n { struct Q { }; int z; } Q x; ... return z;` were built, each a program that clang++ refuses, and the
class's own forms after them (`struct A { enum E { X1 }; }; int f() { return X1; }`). The namespaces are flat in the reader's tables, which was enough while each program came with its path or its using. The reader keeps the paths now, and what
hides or shows a name is asked at the use alone. The valid forms were the work: thirty-two programs of the scopes' rules (a definition outside its namespace, a class's head by its path, an argument's namespace, an inline namespace, an alias, a base's base, a
header's own name before and after) and the 396 light run fixtures, which found three -- a range-for's `auto &p` that no table had, an instance that only a pointer names, an enumeration's enumerator in its own declaration. BESIDE IT, IN THE TRUNK: a member of a class
template defined outside the class that names the class's typedef was refused, a valid program, and a destructor of an unknown class took every other error of the file away. Fixtures: nsonly1 to 5. Copies J513 to J547.


**A TYPE'S NAME THAT AN OBJECT HIDES, C++'S.** Found by a collision of two short names in a fixture of the last step, which clang++ refused and cicilang++ built: nine of twelve forms were silent, where C had its words since 1.6.214. The same rule serves both now, and a
product before an `=', `a * b = 0', is one in both. Fixtures: hidtype1, hidstop1. Copies J548 to J554.


**THE CLASS'S LOOKUP, AND THE LAST LINE OF A FILE.** Forty-one programs of a member's definition and initializers and twenty of a name in a class and its base: twenty-nine were built with no word or had another's. The worst are the silent wrong callees -- a bare call of a
non-const member in a const one called the FILE'S function of the name, and `a.f(3)` a base's function that the class hides --, which are wrong programs built, not words. Beside them the parse's: a file whose last declaration has no semicolon, the commonest slip there is, had `could not
read this item' in C and in C++ alike, 0 of 35 forms, since each rule of a missing semicolon asks for the token after it. Fixtures: memhide1 and 2, ctorinit1, fileend1 to 6. Copies J555 to J578.


**A CLASS IN A CLASS, AND WHAT A CLASS SAYS OF ITS OWN DEFAULTS.** The probes put twenty-five faults of a class at file scope, in a class, in a block and in a member function's block. At file scope all were clang's; in a nested class the FIRST error of its functions was said and
no other, since the nested class is walked while its holder is registered, outside every item that the recovery knows, and a block's class said the first of its members' faults. Two valid programs fell out of the same probes: a local class that names a static member of the class
around it, and `sizeof(m)' of an enclosing class's member, both refused. DEFAULT ARGUMENTS: of thirty-one faults in a default argument that no call takes, eleven were silent; the desugaring had walked them and thrown the error away. What the lowering alone finds is
asked by a walk that keeps nothing -- the first form of it left a type's definition in the module twice, and a valid program did not link; the fixtures of the run found it, not the words'. A default that takes itself ran without end. THE MERGE of the trunk's 35 commits had two
answers for six forms (a string for an assignment's place, a step's operand, a member's home, a default member initializer's shape, a class's operator arity twice), and one is left of each; it refused `s{"ab"}' of an array member in a constructor, a
valid program. Fixtures: nestedcls1 and 2, localcls1 and 2, nestuse1 and 2, dfltown1 and 2, dmiown1, xtorspec1, scopedcall1. Copies J579 to J618.


**A NAME DECLARED TWICE IN A TEMPLATE, A LIST ASSIGNED, A FRIEND'S NAME.** The probes put forty-nine statement faults into a member template, an uninstantiated template, a class template's member, a lambda, an instance; those that were lost
were the redeclarations of a local whose type depends, which the text cut away with the declaration. The walk is asked of the text before anything is cut. Beside them the plain functions had the same faults: a third `double w;` whose note named the second, a static local, a
declaration after a case, an enumeration for an int. A BRACED LIST ASSIGNED: `k += {1}' and `s = {s}', valid C++, were refused; `s = {"a"}' over two ints stored the low bits of an address with no word, and `[]() -> void { return 1; }' was built. FRIENDS: a friend's
name was known in its class, so a call that no lookup finds was built, and one from a nested class's body that argument-dependent lookup finds was refused. A MISTAKE OF THE MERGE OF THIS ROUND: the desugared units' reordering took a variable's name that the
trunk's clause had taken, and every C program over a header of its own with a static function was `not lowered yet: phase(lowering)' -- no fixture of this area has such a header beside a valid program, and the far lists of D and R found it; a merge is asked the lists
of the other areas too before anything else is built on it. Fixtures: tmplredef1 and 2, localredef1.c and .cpp, listassign1 to 3, friendname1, friendadl1, dfltplace1, operarr1, memhide3, nestedcls3, nsonly4. Copies J619 to J654; J218, J559, J574, J604 and J632 went with their guards, which no program reached any more.


**C++'S SPELLING CORRECTIONS.** The area's rule said that C++ has none, since clang++ searches the namespaces and the library's names too. A file that includes no library header has none of the library's, and its own namespaces are in the reader's tables: every near name of such a file is
corrected as clang++ does -- 32 of 38 probes the same, the others with no correction where clang++ has one, none with a wrong one. A name that `max(1, zz)' passes was taken for a declaration at first, and a fixture of another rule found it. Fixtures: typocpp1 to 3. Copies J655 to J660.


**WHAT NO BLOCK HAS, WHAT A COMPOUND ASSIGNMENT GIVES BACK, AN ASM STATEMENT'S FAULTS, AND THE MERGE.** Twenty-three programs of a declaration that a function's body may not hold: a template, a namespace, an access specifier, `int S::x;`. Each was a syntax error of no word,
or was lost beside another error, and nothing of the function was read after it; twenty-two are clang++'s now, the twenty-third calls the template that the block refused. `k += "a"`, `e += 1` over an enumeration and `k += nullptr` were BUILT, in C++ alone: an address's bits
in an int. GNU'S ASM: the open edit had a rule in the walk of a stopped item, which C never reached: `asm int x;` and `asm(3);` in a C function were built with no word, a label of the declaration after them, and a fault among the operands took the function's other errors.
The rule is the reader's own now, by the parts of the statement, and forty programs of it are clang's in C and in C++. THE MERGE OF 14:08 had broken more than it had conflicts: a lost parenthesis took a clause of `ccl_redef_check/3` and every C file was accepted and built
nothing (the main session mended it in the same minutes); a clause of the desugaring was joined to another's end, so that every default argument of a class was an `existence_error`; and where two areas had solved one fault, the rule that stayed was in five places the one that
held fewer forms. THE RULE THAT WAS WRONG IN THIS AREA'S OWN: since the friends' rule of the last round a name used before its declaration beside an argument that is no class was taken for a friend, so `namespace n { int f(int x) { return later(x); } int later(int); }` was
built (test/cpp/usebefore_nsbefore.cpp and usebefore_clstmpl.cpp, found by the net and not by the lists), and a friend that a base defines was refused in five fixtures of areas C and E. Found beside the mends, silent in every tree: C++20's `(S)"a"` and `static_cast<P>(3)` over
an aggregate whose first member takes no such value. D21's rest (`struct S { int a[nothere]; };` and the function's next error) was right already over the merged tree: `D5_bound.c`, `D5_bound_untyped2.c`, `D5_bound_untyped3.cpp`. Fixtures: noblock1 and 2, compback1 and 2,
asmstmt1.c, asmstmt1.cpp, asmstmt2, asmfile1.c, asmfile1.cpp, mergemend1, castagg2. Copies J661 to J702; J155, J341, J375 to J377, J406, J464 and J481 went, whose rules gave way to another area's in the merge.
