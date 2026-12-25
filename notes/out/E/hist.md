E100, E72, E123 (the switch's nested labels). `int duff(int c) { int n = 0, k = (c + 3) / 4; switch (c % 4) { case 0:
do { n++; case 3: n++; case 2: n++; case 1: n++; } while (--k > 0); } return n; }` gave 0 for `duff(7)`, clang's 7,
with no word, in C and C++, in every version tried; `if (0) { case 1: return 10; }`, loops, blocks and a template's
body alike, and `no case matching constant switch condition` was said of a switch whose case stood in a block. The
lowering (`ir_switch_cases/3`), the check (`ck_switch_items/4`) and the evaluator (`cpp_eval_switch_flat/2`) walked
the body's own items alone. Done by `ck_case_flat/2` and the goto's machinery. Beside it: `goto in; for (;;) { in:
return 3; }` never ended in the check; a jump into a for's declaration or a try block was built in C++. The notes of
the refused jumps (`jump bypasses variable initialization`) are not said, as no note of this error was before (area
J's).

E78, E98, E105 (the program's own function of a math name). `double ceil(double x) { return x + 3; }` in C++ printed 4
for `ceil(4.0)`, clang++'s 7, and `namespace g { double fabs(double x) { return -x; } }` 2.5 for `g::fabs(2.5)`,
clang++'s -2.5, each with no word: `ir_math_call_fits/2` took a function of C++ linkage for the C library's. In C,
`int abs(int x) { return x + 5; }` printed 2 for `abs(-3)` where clang calls its builtin, 3 (the name is reserved, C17
7.1.3): `abs`, `labs` and `llabs` are `llvm.abs` at their calls now, as clang's IR has them.

E51: `decltype(auto) d = (o);` was a copy, in a block and at file scope, where clang++ binds a reference; the reader
dropped the parentheses. Done in the reader (`ccl_paren_auto/4`).

E50, E122 (references of static storage). `double &g = h('x');` was `not lowered yet: global_init(call(...))`, and so
were a static local's, a static member's and a namespace's, `const S &r = mk(5);` and `int &&rr = h();`. Beside them,
with no word: `int o = 1; int &r1 = o; int &r5 = r1;` printed 1014939664 for `r5`, `const double &c4 = kc;` over a
`const int kc = 4` 1.97546e-24, and `static decltype(auto) st = (k);` over a local named `@k`. Done by
`cpp_static_ref/5`.

Found beside E50, each with no word in 1.6.195: `S g = mk(5);` over a class with a destructor printed `c5 d5 d5` for
clang++'s `c5 d5`; `W w = {mk(1), 5};`, a constructor's `s(mk(x))`, a default member initializer and `new S(mk(6))`
ran a copy constructor that clang++ does not; an array of objects given calls' values held the calls' slots' bytes
(`this` kept by the constructor was another address); `auto l = [s = mk(7)] {...};` called mk twice and destroyed two
objects. Done by `born(Place, Value)`. 354 of the old C++ run fixtures were run over it: 0 not ok.

E60, E61, E62, E73: `int &g = p->k;`, `for (int &x : p->a)`, `const int &a = n::A;`, `auto &&e = B;` were `plain
pointer not consumed`: a reference is no loose pointer (`ck_ref_to_place/2`). E63: `const unsigned &q = bf;` was
`address of bit-field requested`, for a plain struct's bit-field too.

E48, E49, E121: an auto of a namespace's function, array or pointer beside a local of its name took the local's type
in the reader. E82, E83, E84, E85, E89: `int &w = ::w;` was bound to itself and the program ended with 139;
`decltype((::o)) d = ::o;` was a copy; `int *v = &v::v;` was refused.

E56, E57, E112: `using enum E;` in a block left the outer name (11 for clang++'s 5, no word), `return t;` built from
`enum class E { t = 5 };`, and `S::u` over `struct S { using enum E; };` was `undeclared('S.u')`. The rules of forms
said by others (1.6.195) renamed a local over a using enum's names; a program with one is left as it stands. Beside: a
static member's initializer, `int M::g = f();`, was read outside its class.

E79, E80, E118: `n::t` beside another namespace's `enum class n` was the enumeration's (5 for 11); a namespace's
enumerator, object or type declared after a function was taken in the function's body (907 for 102). Beside: `typedef
int T; namespace n { typedef long T; }` was one type, with no word. E5: a name that one namespace declares was the
program's in every other namespace's body. E31: `::f(x)` before the file's f was taken where a namespace declares an
f; the words are clang++'s, its note is not said.

THREADS' OBJECTS AND GLOBAL AGGREGATES (area E). `thread_local S s(4);` at file scope was made once, by the unit's
initialization function, in the thread that runs main: another thread read zero bytes and destroyed nothing, with no
word; a run-time scalar was refused and an array of objects `undeclared('$tmp_1')`. The unit's thread objects are now
made in each thread, at the first use of any of them, and each use, of another unit's too, calls clang++'s wrapper
`_ZTW<name>`, so units of the two compilers link both ways; 13 probes and a pthread program of three threads are
clang++'s line by line. Beside it, C's `extern _Thread_local int t;` was declared as no thread's object, a link error.
A global aggregate with a member that a constructor makes, or a reference, is walked as a local's is: `R rs[2] = {{.s
= S(1)}, ...}` destroyed a temporary a member, and a struct of references was refused. clang++'s `-Wc99-designator`
word of an array's designator in C++ is not said, as before.

STATIC OBJECTS' TYPES (area E). `const vector<int> gv = {1, 2, 3};` in C built with no word and aborted: the braces
are a struct's in C, and nothing held a file-scope item to its member's type. The cause was wider than the item: no
static initializer of C was typed -- `int *p = 4;`, `int *p = &c;`, `int n = "abc";` built --, 20 of 22 probes
differed from clang 23. Each item is now asked the test that a local's is asked; the probes beside it found a flat
list of strings for rows of pointers refused by LLVM's parser, `long a = (long) &x;` refused, and clang's words of a
non-literal zero and of an address as a truth value, which are said at every site. The literal that a type macro takes
at file scope is `[1, 2, 3]`, which was right. clang says each error of a file; cicilang still stops at the first.

THE GLOBAL MACROS BESIDE LIBRARY CLASSES AND NAMESPACES (area E). A class over a library class called the global
`format` for the class's own, with no word; the reader now asks the library's items for the four names. Beside it: a
base that a class's own typedef names, a format macro's argument that names a library base's data member, and a
namespace's `println` found by its argument's class through a typedef, an alias, an `auto` and a call's result, where
only a class written by its path was found.

LINKAGE AND POINTERS TO MEMBERS (area E). In C++ an object of an unnamed type is internal, and so are an unnamed
class's member functions, which two units shared with no word; the deleting destructor of an in-class destructor is
weak in each unit; `template<int S::*M>` keeps the member that its argument names, in the body, the instance's key and
the symbol -- 16 symbols of a net of its forms are clang++'s --, where it had the offset and refused the body. The
nets found beside them: a build that never ended over `W<decltype(top)>` of an unnamed `top`, a method that gives a
pointer to member losing its `const`, and a class template's temporary over an address, `Get<&gg>()`, refused.

NINE REFUSED PROGRAMS (area E): a lambda's result over a class of its own body and its enumerations beside outer
objects of their names (one step names a block's classes for the body's walk and the result's), a class with a member
function inside an unnamed union or a typedef's unnamed record, an `auto` over an object whose declaration defines its
enumeration, a case label past 60 bits, the contextual conversion of a static assertion's condition with clang++'s
words of it, and a pragma's weak alias of a target that nothing declares with clang's word of an identifier that is
never declared.

E70, E71, E69, E74, E76, E77, E86, E92, E93 (what 1.6.195's rules of forms said by others found). `auto &q = C::arr;`
of a union's static array was `auto(q)`: a union with a static data member was C's. `const int &t = 11;
static_assert(t == 11);` was no constant. `enum { q = t }` beside `q::t`, `{ int s = t; s::t; }`: an object hid the
enumeration before `::`. `E(n::t)` in a block with its own `enum class E` called the file's function E, `1 12` for
clang++'s `11 12`, with no word. `typedef ns::S twice;` beside `ns::twice(int)`: `twice{k + 1}` called the function.
`w<n_b::E>()` over an array beside a file's `enum class E` was `kind_mismatch('P')`. `struct T { int T = 4; }` was `no
matching constructor`. Beside them: `int f(n::n);` over a namespace's enumeration of its name was a syntax error in
the tree's own read, which the forms' rewriting hid until another error had the file read again. E75 is the safe
part's rule, `no owner behind`, and leaves the list.

E116: `struct { static int x; } a;`, a typedef's unnamed struct's and a local class's static data member built;
clang++'s words of each are said at the member's line. E47: `auto a = k, *p = &d;` built, in a block and at file
scope; beside it `auto *p = &g, *q = &cg;` of an int and a const int. The error recovery of area J walked each
declarator alone after the fault and lost it (`autodiff_ptr.cpp` said nothing). E65: `S &r() { return n::s; }` of a
const S, a const `*this`, and `f(k)` of `int f(S &)` over a const S built.

E32, E33: `P p{1, 2}` over a class with a private member stored into the member; the class is no aggregate now, and `P
p{}`, a copy `P c{p}`, a member, an element, an argument, a return and a new-expression were probed each way. Beside
it `struct W { P p{}; };` was refused, `'a' is a private member of 'P'`. A file's object whose construction is refused
said its words at the file's last line and again at each function's line. E30, E114: a nearer namespace's operator
hides the file's, `7` for `100` over an enumeration before with no word; `f(n::t)` of two functions of one parameter
list in two namespaces is ambiguous. Beside them: `operator+(s, t)` and `n::operator+(s, t)` were
`undeclared(operator(+))`; a template of the argument's namespace lost to a plain function that converts, 90 for 9,
with no word. The notes `candidate function` of an ambiguous call are said now, for ten old fixtures too.

E46: `_Thread_local int t;` under `--target=arm64-apple-macos` built; 33 triples were asked of clang 23 and the
versions are its own. E6, E106: a program's definition of an -isystem header's inline or static inline function is
refused with clang's words and its note since the trunk took area A's read of such headers; the four files are
fixtures now. The same read had broken `libmacro1.cpp`: a base named by a typedef of a template's instance gave no
member before the global `format`, in a header of the program's own in every version.

E12, E13: `struct A { std::pair<int, NoD> p; }; A a;` built, and a class with a virtual function over a
`std::reference_wrapper` was `member_not_constructed(r,'reference_wrapper.int',0)` at the class's line. A constructor
template suppresses the implicit default constructor of a library class too (`cpp_default_ctor_exists/1`). Found
beside them, each with no word: `std::is_default_constructible` was true of a class over a member with no default
constructor, of a reference and of a class with a deleted destructor, and `std::is_destructible` true of every type,
`void` among them; `struct A { NoD p; ~A() {} };` built; `r + 3` of a std::reference_wrapper was `no_operator(+)`. The
notes of a deleted default constructor are said, which eleven of the old `defctor_*` and `dtor_*` files have now
whole.

E107: `new T{x...}` in a template's instance narrowed with no word, and so did `new A{n}` outside of one, `new C{{n},
2}` and `new A[2]{{n}, {1}}`: no braced new of an aggregate asked its items. E34: `sizeof(*p)` over an instance that
only a pointer names, and, in the merged tree, `sizeof(D<P>)`, say the instance's own fault.

E125, E124, E111, E55. `char c = n ? 300 : 1;` and `(n, 400)` had no word of the constant that changes; `S() : b(1),
a(b)` none of the field that is read before its initializer; `using enum E;` at C++17 none of the extension. Clang
asks no conditional under a comma, and says nothing of an arm that a constant condition leaves out. `array designators
are a C99 extension` and its kin of C++'s lists are not said yet. E55's files, the words of one line in another order,
are clang++'s word for word now, but for the words of E54 and one of a division after an error.

E7: two of a program's macro files whose C headers each define `static int helper(int)`, one x + 1 and one x + 100:
`aone(1)` and `atwo(1)` printed `2 2` with no word. The words are clang's over the two headers. A guard that both
share keeps the forms that built.

E8: `int f(int) noexcept; int f(double);`: the call of f(int) was an invoke. The eight calls of nxoverload1.cpp, in a
namespace, over a class and of a lone name among them, are clang++'s calls and invokes one for one. No mode of the
LIST compares an IR's text, so no broken copy of it is listed.

E54, E9, E10, E11, E37. The word of an unnamed class that a typedef names and that C has not, with its two notes;
beside it, `struct : B { int a; } x;` was a syntax error in every version. `'CT' (aka 'const struct (unnamed at
./unn.h:1:15)')` over a header's typedef, `'const struct (unnamed at f.cpp:1:7)'` for `struct <unnamed>`; a lambda in
the program's own header was `(lambda at f.cpp:67108866:1)` and one that a macro writes was at column 1. The type
information `_ZTI1K` and `_ZTS1K` of a class with a key function is the key unit's: 14 symbols of two units were
compared with clang++'s, and the two compilers' units link and run each way.

E35, E36. The unnamed namespace's symbols, 11 of one file read by aliases and by the assembler, are clang++'s, and two
units of the same names, by one command, by two and the second by clang++, run alike at -O0 and -O2. The probe of a
file with every form in an unnamed namespace found four faults beside, each so in the trunk: the file's unnamed
namespace, or a using-directive, gave its names to a later namespace that declares them itself, `11 12 13 14 8 15 16`
printed as `1 2 3 4 8 5 6` with no word; a call before a namespace's own function of the name called that one, `2 6 22
3` printed as `6 6 66 7`; an unnamed namespace in an inline one gave its names to nobody; and a virtual base's
initializer by its own name was refused in an unnamed namespace. 24 of the old run fixtures with a using or an unnamed
namespace print what they printed; three with <chrono>'s formats passed the probe's 300 seconds on the loaded box and
were run again apart.

E7b. `cicilang a.c b.c` printed `2 2` and `cicilang b.c a.c` `101 101` for `2 101`; both print `2 101` now, the
symbols `bx_int_get.m1988341538` and `bx_int_get.m2040938858`. The 26 C run fixtures over macro files print what they
printed.

E115. `float sin(float), cos(float);`, `static float floor(float x)`, `extern "C" float exp(float);` and `long double
abs(long double)` after <cmath> built; clang++ refuses each, with two notes. The words of 9 such lines and of 6 that
it takes are clang++'s.

E43. The five files of the item are clang++'s, and 60 assertions beside them, of which the trunk refused 34: a
constexpr array of class objects, an aggregate of objects, a constexpr pointer and reference at file scope and in a
block, an array of arrays, a string literal's array. `U u{S(5), 7, S(3)};` at file scope was refused by a build, a
constant or not: the item's object was asked for a constructor of the aggregate. An array of a mutable member, of a
class with a destructor and of one whose constructor prints is the run time's still, with clang++'s output. The first
text of the elided braces took a string literal for a character, `cs[1][0] == 'c'` false for `char cs[2][3] = {"ab",
"cd"}`; the probe beside it found it. A false assertion's requirement over `kc[1].a`, `*p` and `ps->a` is written,
with its note, and an empty message as clang's `: `.

E38, E39. The IR of a program over <vector>, <string>, <algorithm> and <memory> held 628 definitions, of which 183
were reached from nothing: 167 functions, the most of them constructors of the library's traits; 541 KB of text are
461 KB. The three files of the items have clang's definitions and no other. No mode of the LIST compares an IR's text,
so no broken copy of the rule itself is listed; one that keeps not what a kept definition names is caught.

The merge with the trunk at area D's 1.6.196: `int *M::p;` over `static int *p;` was `redefinition of 'p' with a
different type: 'int *' vs 'int *'` in the trunk, the word `static` standing under the pointer (ccl_ool_bare/2); a
static assertion's floating condition had two roads; a conditional's arms had two; the hints of `remove &` two names.
The 197 lines of the area's list ran over the merged tree, 13 not ok: 9 of the merge, mended, and 4 of the box's load,
the same alone.

Beside the list: the notes of an operator's candidates, which the Not done's 1.6.171 part named. 14 errors of three
files have clang++'s notes word for word; one of a member beside free operators, whose order is clang's own sort, says
none.

Beside the list, found by a run of the old fixtures over the merged tree and by the probes beside each: A CLASS'S
VALUE THAT A STATEMENT THROWS AWAY NEVER RAN ITS DESTRUCTOR, in every version. `castclass.cpp` had stopped at this
area's own rule of a prvalue in its place (a new-expression's argument of another class), and the reduction of it
printed no destructor of `get(7);`. A program over std::string, std::vector, std::map, unique_ptr and shared_ptr whose
functions' results are thrown away now frees each block that it takes, counted by its own operator new, as clang++'s
does. The program's comma operator was never called either; it is. The words of a thrown-away call of a pure function,
which the temporary hid, are clang++'s again, and those at a comma's right operand and under `&&`, in C too, are
clang's now: 34 lines of two files. 21 broken copies more, each caught.

The probes of the constant evaluation beside those destructors found four refusals of valid programs that no list had:
`constexpr int d = g(4) + 5;` asked in a static assertion, a constexpr function whose for has an expression for its
init, one with a temporary of a constexpr destructor, and a range-for over a string literal; and one silent wrong
answer, `D2{1, 2}` of an array type's name, whose elements were never constructed. Sixteen shapes of a constexpr body
more, a sort, a Collatz walk, a union's member, a structured binding, a nested loop, are clang++'s. A merge of this
round had left the table of a unit's named constants in two forms (area P's keyed one and a list), `type_error(atom,
...)` for a reference to const that a constant initializes: the area's list found it. 17 broken copies more.

Three nets of ordinary C++, some 90 lines of declarations each, found three refusals more of valid programs: `new
Node{...}` of a struct nested in a class template, a member variable template (whose initializer the reader dropped)
and a variable template that is no constant, which had no object. Each is done by the general rule, and the objects
have clang++'s symbols, compared over 14 instances of one file. What else the nets refused is the safe part's, by the
owner's rules. 16 broken copies more.

A probe beside the member variable templates' own specializations found a wrong answer of every version: a partial
specialization over `U *` took a const pointer, and one over a template-id a const instance, so that
`std::tuple_element_t<0, const std::tuple<int, char *>>` was no const type. The instance of a volatile pointer was the
plain pointer's: `volatile` is a prefix operator of cocolog, and `volatile-v` in a list of pairs is no pair. Whoever
writes a word of C as an atom before an infix operator writes the term in its functor's form.

Two nets more, of classes, overloads and namespaces, 130 declarations each printing what clang++'s build prints, found
seven refusals of valid programs beside the area's list, each done by its general rule: a CRTP base's friend whose
body names the derived class's members, an aggregate base in a mem-initializer (`X()` there left the members unset, a
wrong value), an expansion of mem-initializers over the class's bases, a using-directive beside the file's own
overload, a path through an inline namespace, and argument-dependent lookup from a namespace that has the name itself.
Both nets are fixtures.

A net of objects' lives -- 60 constructions, copies, moves and destructions, each printed, over locals, aggregates,
parameters, results, arrays, captures, exceptions, extended temporaries and conditions -- stopped at `Agg h = g;` and
then showed, one behind the other: aggregates with a member that has a copy constructor were copied as their bytes at
nine places, in every version, silently; a class whose constructor takes a plain struct could not be copied; a
returned conditional moved a local; a new array's temporary item was moved. And ONE FAULT OF THIS ROUND'S OWN, in the
trunk since the stage 1.6.199: `Agg g{M(7)};` destroyed a temporary that nothing had made, since the question whether
the one item is the class's own walked the item and left its temporary in the statement's register. The question of a
type keeps the register now, wherever it is asked. The net prints clang++'s lines, and is a fixture; a program over
std::string, a copy of a struct that holds one at eight places, is clang++'s too. 13 broken copies more.


ROUND 1 AFTER THE PAUSE (1.6.214). The merge of the trunk at 1.6.213: main's mends of 1.6.207 to 1.6.212 stand, `cpp_auto_ptrs_local/2` of
1.6.209 is `cpp_autos_same/2` of this area, which asks a plain declarator beside a pointer too, and a using-directive that is transitive (1.6.204)
is asked with an inline namespace's path (1.6.196). An address in a static int had its second word twice in the merged tree, once by each side.

E201, E202, E203 (the cluster `leaves211', the programs that only the pass of forms said by others had right). `struct T { int a; } g1 = { 6 }; auto
g2 = g1;` was `redefinition of 'T''; the read held the class's text for the type of each object defined with it. The read splits the declaration,
as a block's plain struct since 0.201. Found beside them, each so in every version tried: `n::t.b' over a namespace's T beside the file's T; `auto h
= hold.in;' over a member class; `auto [x] = pl;', `auto pl2 = pl;' and `for (auto e : ar)' in a block over an unnamed struct of the file; `struct T
t;' in a namespace that declares T beside the file's T; two namespaces' plain unions of one name, one union; `struct ::T g;' a syntax error; and
`::stat("/", &st)' of <sys/stat.h>, `no viable conversion from 'stat' to 'int''.

E204, E205, E206 were right after the merge (this area's enumerations of a lambda's and a member function's body, 1.6.196): their files are fixtures now,
`leaves10.cpp' to `leaves12.cpp'. E207: `n::n &w = n::s;'.

E208, E209. `struct point { int x; }; point point = { 3 };' was `undeclared('point.local_1_...')', and in `{ using T = B; T::f(); }' the outer block's T
was called, 1 for 2, with no word. A local class of the name that its namespace has was the namespace's in the function's body.

E210. `enum class H { u = four() }; enum class M { u = four() + 1 };' printed 5 5 for 4 5. Beside it, each with no word: `T<3>::E::u' of a class template's
scoped enumeration was another u of the unit (77 for 4), or 0; `S::u' of a class's `enum { u = 34 }' beside its `enum class E { u = 24 }' was 24; a
namespace's scoped enumeration of a call's value gave its value to the file's enumerator of the name.

E211. `::abs(-2.5)' beside `extern "C" int abs(int);' and a `double abs(double)' was 2, with no word. The symbols of twenty functions of a file are clang++'s
by nm, and `double abs(const C &)' beside <cstdlib> is `_Z3absRK1C', where it was `abs.const_C_r'.

E212. The five forms and the two sentences. The function's name in `declared in enclosing function 'n::S::g'' is found by the braces of the file's tokens.
Two errors of one line and one sentence are said once: the driver's own rule, not changed.

The work that the pause cut, an aggregate with a destructor and no constructor: `f(Q{5})', `Q{5}.id' and `f({5})' over `struct Q { int id; ~Q(); };' destroyed
nothing, in every version, with no word; `H(int k) : a{k}, s{{k}, 2} {}' was refused, or left a member of two items unset; `Q b[2] = {5, 6};' was `no
viable overloaded '=''; `I b = e;' of a derived class's object was refused. After the merge a global `S g1{h()};' of such a class had its literal destroyed
once more, in the unit's initialization (`birth5.cpp'): the global's list is the object itself now.

The guards that the copies' run over 1.6.209 missed: E4 has nest12.c and E6 nest13.c; E5's guard is taken out of the code, since no program of fifteen
tells it. nest13.c found a fault of every version beside it: a switch's statement after a return, before the next label, said the words that clang's
CFG holds. Of the copies of this round's rules three guards were not caught and are taken out: the read's split of a class in C++'s form, the tag that a
folded enumeration was noted by, and the second walk of an enumeration that ended short.

NETS OF ORDINARY C++ (1.6.214), each file printing what clang++'s build prints; every fault below stood in 1.6.212 too.

A range-for over an array of objects or of pointers with `auto` was refused: `B *b[2] = {&i, &j}; for (auto p : b) s += p->g();' said `no member named 'g'
in 'B''. The body was walked while the name's type was `auto'. `for (auto const &x : v)' was a syntax error, and the read dropped the const of `const auto
&x', so x.f() called the member that is not const: 11 for 22, with no word.

Explicit specializations. `int V<int>::a() { return 55; }' over `template <> struct V<int> { int a(); };' was `member_of_class(...)'; `template <> int
Name<long>::id() { return 7; }' over a member with its body in the class, and `template <> int P::conv(double u)' of a member template, were passed over with no
word: 0 for 7, 4 for 44. One declared alone, whose definition is another unit's, ran the generic body, 1 2 3 for 11 22 33 in the two units' program, and a
definition that its own unit uses not was no symbol. The three pairs of units link and print the same in the four ways now, each compiler's first and second unit.

Member class templates. Their members defined out of them were undefined symbols at the link, and two of one class had one symbol for `h()',
`_ZN3Out3int1hEv', LLVM's redefinition. Beside them the symbols of a pack: `int g(std::tuple<int, char>)' was `_Z1gNSt3__15tupleIicEE' for clang++'s
`_Z1gNSt3__15tupleIJicEEE' in every version, and a function over a std::variant the same.

Hidden friends. Two instances' friends of one name, `fr(a) + fr(b)' over B<int> and B<char>, were refused, two nested classes' too; `friend std::string
to_string(const B &)' was `no matching function', and where it built it printed nothing, the call's value having no type; `swap(r, q)' over `friend void
swap(R &a, R &b) { ... std::swap(a.n, b.n); }' called the library's template with no word. Every hidden friend's name is an overload set from the start now,
which took out the conditions of 1.6.72 and 1.6.196 that asked what stood beside it.

Access. `Key k = Key::make(1);' over private constructors was `calling a private constructor', and `K k(1);' over a private `K(int)' beside a public
`K()' was built, with ten other forms of a construction. clang's notes of an access error, `declared private here' and its kin, are said.

`const T &' given an array deduced a pointer: sizeof(T) 8 for 12. `Mat a{{1, 2, 3}, {4, 5, 6}};' over a list of lists was refused.

The nets' second half, of names, templates and classes, each fault with no word but where it says so. `using namespace o; int z = 100; return z;` over a z of
the file and one of o gave o's: a block's using renamed every such name of the statements after, whatever a nearer scope declared. `struct S { static int g;
struct In { int a() { return g; } } in; };' read the file's g, since a member of a nested class's type has it walked before its holder is known. `template <>
struct A<char>' of `template <class T, class U = T, int N = sizeof(T)>' was never chosen, the defaults standing in the primary's words; `template <> int
f<int>()' was f<int, char>'s body too; `kc(add3)' took `const T *' for a function. Refused before: `Event::Tick' of `struct Event { enum Kind { Start, Tick }
kind; };' and any braced list with it, a union's own enumeration, `using B::B;' over a template's parameter and in a class of two bases, `int P = 3; { struct P
{ char c; }; ... sizeof(P) }', and `Mat a{{1, 2}, {3, 4}};' over a list of lists.

Nine nets stand as fixtures: names (`namesnet1.cpp', `namesnet2.cpp'), classes and operators (`classnet1.cpp', `classnet2.cpp'), templates (`tmplnet1.cpp'), objects'
lives (`livesnet2.cpp'), access (`access4.cpp', `access5.cpp') and friends (`friendset1.cpp'); of the objects' lives none was wrong.

Objects of static storage. `const S H::u[2] = {8, 9};' over a class with constructors was LLVM's error, and an instance's or an inline array of them, or one whose
items the run time makes, was an undefined symbol; `static inline const D f = D(two());' too, a clause's variable bound by the clause before it. `B2 *p = &d;' at
file scope over `struct D : B1, B2' held d's own address, and `p->j' printed 5 for 6; `extern int w[]; int w[] = {1, 2, 3};' and `int H::w[] = {1, 2, 3};' had sizeof 0;
`T a[] = {1, 2, 3, 4};' in a template over a T of two members had four elements for two; main destroyed a D that nothing made where it read a static inline
array of them. None of these said a word. `int z[2][2] = {{1, two()}, {two()}};' and `static int a[3] = {two(), i};' were `not lowered yet'. An array of addresses, `const
char *n[2] = {a, b};', was made before main in the unit's order, where an initializer before it read null; it is data now, as clang's is.

Constants, defaults and choices. `_Bool b = 5;' at file scope held 5 in every version, in C too: `printf("%d", b)' printed 5. `struct A { int a = 1; int b = a * 2; };
A g{100};' gave b and the members after it zero; `F f{};' over `int a = two();' was zero or refused, and so was `int k = p.sz();' in an aggregate. A nested aggregate lost its
base's item, and an array member's elements past the items their defaults. `Bx<double> d = b;' of a Bx<int> chose `Bx(double)' through b's conversion function where
clang++ takes the template `Bx(const Bx<U> &)', and `S s = 1;' an explicit constructor. A template of the argument's namespace beside the file's was refused or lost, and a
parameter written by an alias template, `P<T>' for `T *', deduced nothing. Of the fourteen programs of ordinary C++ that this batch began with, five were wrong.

`struct T { int v, w; int get(); }; struct H { T t; H(int k) : t{k, 2} {} };' left t as it lay, with no word, and `t{k}' was refused: an aggregate class of a member
function alone took no road of the mem-initializers. `H h(I(2));' at file scope was refused where I has no default constructor. `constexpr I i = mi(3);' was no constant. The
unary `&', `->*' and a conversion to a pointer under an operator were asked by nothing. Two helpers of this batch took names that the library had, `cpp_const_place/1'
and `ir_gtruth/2': the first broke `auto &r = c;' over a const place, which the old fixture autorefconst.cpp said; the library's names are counted by a script since.

After the pause: the stages of D, F and C had written some rules that this area had written too, and the merge kept two of a kind. The members left uninitialized, the
overloaded comma, an unnamed class's typedef, the words of an assertion and the initializers of a file's pointers have one rule each again; a member's default had
lost its definition in the merge, and 31 of 35 lines that differed were the merge's or the box's load. `cpp_has_ctors/1' had come to answer yes for a class that is
copied member by member, and eight questions of `no constructor' ask `cpp_ctorless/1' now. A member class template by value in a member's type, `typename O::In<int> v;',
was refused since at least 1.6.212.

`using a::f; using b::f; f(1); f(1.5);' called a's f twice, with no word: the first using-declaration had renamed the uses. The two are one set, in a block, a namespace
and the file, its functions and templates ranked together. `using a::f, b::g;' was a syntax error. `Box a(1), b(2.5);' of a class template was built, one object of each
type, where clang++ refuses it. A friend template that its class defines had a symbol without the class's namespace. `static std::initializer_list<int> g = {1, 2};'
was refused in every version at file scope, in a function and in a class, and so was a list of lists; an inner list's objects died with their statement. `static int a[3];
constexpr S s(a, 3);' was made at run time and its members were no constants.

A namespace's names and the file's. Where two scopes of the program declare one name, each bare use in the namespace was to be the namespace's own; a net of five programs
of ordinary C++ found eight ways to the other one, none with a word. A function that declared the name anywhere -- a `for's variable, a handler's or a lambda's parameter, an
inner block's object -- read the file's in the whole of its body: `int v = 3; namespace n { int v = 1; int f() { int a = v; { int v = 6; a = a * 10 + v; } return a * 10 + v; } }'
gave 363 for 161. A class's base's member, and in a member defined out of its class the class's own, was the namespace's. `using in::v;' in a function was the function's own
namespace's v, since that one's names were written first, and `using ::v;' was nothing. A template's parameter named as the namespace's object was the object. The names are
put in place scope by scope now, by the walk that a block's enumeration has. All of them are as old as the keys of 0.100.

Templates that nothing orders. `q(a)' over `q(T)' and `q(const T &)', `r(x)' over `r(T &)' and `r(T)', `u(1, 2)' over `u(T, int)' and `u(int, T)', and the same of members, constructors
and operators, called the first declared, where clang++ refuses each; `h(1)' over `h(T...)' and `h(T)' and `a(x)' over `a(T &&)' and `a(T &)' called the first declared too, where the
second is the better. `int k(Num auto x);' beside `int k(...);' could not be called with a text. `use of overloaded operator ... is ambiguous' was `invalid operands'.

The merges of this round found the same rule written by two areas eight times (the comma, the fields left uninitialized, an unnamed class's typedef, a file's initializers, C++'s arrays of
no bound, a defaulted constructor's candidate, an assertion's words, a range-for's row), and each time a fixture of the one was wrong under the other's text.

Classes by their names. A path through a class of a namespace, `core::Tr<int>::id()', `typename core::Tr<T>::Ty', `core::Cl::E', named the file's class of that name where there was one,
with no word: a path's last name alone was looked for in its namespace. In `template <class T> struct D : B<T> { int a() { return val + get(); } };' beside `int val = 50; int get();' of the file
each instance read its base's val and called its base's get(), where [temp.dep]/3 gives the file's. An instance's own template name as a member, the injected class name -- `Base::count', `Base x(2);',
`this->Base::val' in `struct Plain : Base<char>' and in a class over it --, was refused. `template <class T> A<T>::B::C::C() : y(2) {}', a nested class's member two levels deep, and a nested
class's static member out of a template were undefined symbols at the link.

Arrays by reference and conversion templates. `c(const int (&)[3])' beside `c(const int (&)[4])' was `call to 'c' is ambiguous' in every version, and `cr("abc")' over `cr(const char (&)[4])' and
`cr(const char *)' called the second with no word. `A<double> y = x;' over `template <class U> operator A<U>() const' of an A<int> with a default member initializer was refused at each of its five
sites, and an aggregate's `A<double> z(x);' took the value for its first member. `static_assert(t.v == 7);' of a static constexpr member through an object that is not constexpr was refused by the read.

The second and the third merge brought main's 1.6.215, the stage of B, C, D, F, H and K. The rules that two areas had written -- a file's pointers and lists, arrays of no bound, a defaulted
constructor's candidate, `struct ::T' at file scope, an inherited constructor's line, a class handed as its base, a friend that waits -- are one rule each; six fixtures of C were wrong under the
first form of the merge and are clang's again. Over the merged tree the whole list of E and R, 488 lines, had three that differed: vbinit1.cpp and ctorrank2.cpp, broken by two rules of this area's own
last batch and mended, and R's hdrbody.c under -Wall, which has two words more of its header's unused variables on the trunk alone too.

A set's name as a value. `using a::f; using b::f; double (*p)(double) = f;' chose among a's functions alone; a member function template's name, `FP p = J::h;' and `int (J::*m)(int) = &J::n;', was `not
lowered yet: undeclared('J.h')', and beside a plain function of its name the target took that one alone. Where nothing chooses, the name built as its first function's address: `auto q = g;', `auto *r = &g;',
`g == g' and `c ? g : g' are refused in clang++'s words now, each function of the set in a note. A type's name where a value stands, `int x = P;', has clang++'s words by what the name is.

What a class's body knows of itself. `struct S { int q[5]; enum { N = sizeof(q) }; char a[sizeof(q)]; };' made an array of ONE element, with no word, in every version, the enumerator `not lowered yet' and the
static member's sizeof `use of undeclared identifier 'this''. `static_assert(p->k == 3)' of a static member through a pointer that is no constant was taken. `struct D { static constexpr char tag[] = "abc"; };'
was defined nowhere, `undefined reference to 'D::tag'' at the link, in every version.

Classes in functions and in classes. Eighteen nets of ordinary programs, each a file of eight to twenty functions held to clang++'s output, found: a local class over a plain struct, `struct B { int a; }; struct D : B
{ int z; };' in main, refused in every version; a local class in a member function whose member's type, base or enumerator is its enclosing class's, `field has incomplete type 'In''; `struct G { struct In { ... };
struct L : In { }; };' beside a file's In, whose base was the FILE's, with no word, and `::In' in such a class, which was the class's own, with no word; a block's `extern int id;' inside the scope of a local id, which
named the local, with no word; and at file scope `Pt far = org + Pt(3, 4);' over a class with no default constructor, `no matching constructor for initialization of 'Pt''.

A friend that nothing calls. `template <class T> struct Vec { ... friend bool operator==(const Vec &a, const Vec &b); }' over an element with no `==' was refused in each program that makes a Vec of it, by the error of
a body that no use asks for ([temp.inst]/4). Its walk is given up quietly, with its scope put back, and the error is the program's where the unit names the function. `const Op p = Op::b; name(p)' of a scoped
enumeration was `no matching function for call to 'name'' since 1.6.215, a valid program that 1.6.214 built: a rule of that stage compared a parameter's type with an argument's, their const among it.

The fourth merge brought main's 1.6.217 and the areas C and I. Area C had written four rules that this area had too -- a member class template's member of the class around, places through any pointer in a constant
evaluation, the constructors of several bases, a hidden default constructor --, and each is one rule now, by C's text; this area's fixtures of them stand beside C's.

Virtual functions. The last nets of the round, thirty programs of virtual functions, conversions, packs and partial orderings, found answers that no version had right, none of them with a word. `virtual int &at(int)'
beside `virtual const int &at(int) const' were one slot of the table, and each call of either ran the last one's; `int f(char)' of a derived class, with no `virtual', stood in the slot of the `virtual int f(int)' that it hides; and D over
A and B, whose f(int) and f(char) had one key, gave each table the one override. A virtual operator in operator notation, `o + 1', `o[1]', `o = 3', `if (o)' over an `O &o', called the static type's own function -- `o.operator+(1)' dispatched
since 0.34. The object of a virtual call was evaluated for the table and again for `this', at each step of a chain: `tab[i++]->f(1)' stepped i twice, and `pp(0)->np()->np()->f(0)' called pp twenty times. `D *f() override' over `virtual B *f()',
B a later base of D, gave a D's address for a B's. `Q q{};' at file scope over a member of a class with a virtual destructor had no table and stopped with a segmentation fault, and `O o{1, {}}' garbage in a member's int. Two ways a slot is
found now, by one key a signature, the qualifiers in it; two slots stand for an override whose result moves, as the Itanium ABI has them.

What was refused: `struct Tri : Cl<Tri>' where the instance's virtual function names a member of Tri, `static_cast from 'const Cl<Tri> *' to 'const Tri *' is not allowed'; and `P *z = pr.ptr();' of a `P *ptr() override' over a `P &'. What was
taken: `double g()' over `virtual int g()', and a `D *f()' that is no covariant one, by no word at all; a constexpr virtual function below C++20; `g(d)' over `g(long)' and `g(B)' where the class converts to both.

`f<long>(1)' of `template <class... As> int f(As... as)' was f<int>, in every version; `call(s, &S::h, o)' of `R call(C &c, R (C::*f)(As...), As... as)' over an `int (S::*)(int &)' built and stopped with a segmentation fault; `o(Pair<T, T>)' beside
`o(Pair<T, U>)' called the first declared; and `static_cast<B &&>(r).f()' called `f() &'. The merge's own mends, found by the whole list over the merged tree: `using T::T;' in a class template over its parameter made a constructor that called
itself, by this area's rule of a nested class's own name, which the last part of an instance's key looked like.


A net of ordinary overriding asked one more question, and the answer was no in every version: a member function of a class hid none of its name in the bases. `d.f(1, 2)' over `struct D : A { int f(int); };' and A's `f(int, int)' called A's, `d.g(1)'
over D's `g(const char *)' too, and `c.m(1)' of a const D called A's const m where clang++ refuses D's, which is not const. A member's overload set is the first class's on the way up that declares the name now, a template and an operator among them,
and a using-declaration joins its base's; the words of the two refusals are clang++'s but the hint of A's name.


The fifth merge of the trunk met the same faults mended twice again: area D had held a virtual call's object in the lowering, this area in the desugaring; the desugaring's stays, since the term of a chain of n virtual calls doubled at each link under the other (twelve links took ten seconds
more than eight), and it needed one more rule, for the class value of a call that a statement expression makes was no call's to the statement's temporaries: `(b.*pc)().k' of a value with a destructor had leaked in every version. An overloaded name as a value was area F's too, whose rule stays.


The probe of a held call's value asked GNU's statement expressions beside it, and they had been half done in C++: `int i = ({ X(3).g(); });' over a class with a destructor was refused in every version, since the destruction of X(3) stood after the value; `X d = ({ b; });' copied b's bits and called no copy constructor; and
`__typeof__(X(8).g())' was no type.


Six ordinary programs over the merged tree, of expression templates, type lists, visitors, closures and names, gave four more. A nested class's function that calls a friend which its holder defines, a comparison written beside its class, was refused in every version, since the nested class's bodies were walked before the friends were
registered. `enum class Unit : unsigned char { m = 1000 }' was taken with no word, as was every enumerator past its type in C, in C++ and in an instance. A lambda that defines an enumeration with its object had no result, and after one another lambda's enumerator of the same name had the first one's value, 40 for 7. The merge's list
showed three faults of the trunk itself, each mended: a virtual function's address as a template's argument, a lambda's own enumerator taken for a name to capture, and `S{1, 2, 3}' over an array member refused as an excess.


The sixth merge brought the overriding by signature that area D had written for its own list while this area wrote the same: the slots' keys, the operators' slots and the notes of a hidden function are area D's now, and this area's stand on them -- a covariant result with its words where the two classes are not related, a pointer moved to
the base at a covariant call, the nearest overrider of a base's own base. The merge had taken the class of a member's object from the first of two passes over a refused statement, so that the second said no `'h' declared here'; the class is set where the call is refused and stays for both.


E214 (why a constraint does not hold). `template <typename T> requires Number<T> T twice(T x)' called with a struct that has no `+' was `not lowered yet: constraint_not_satisfied(twice)' and the build stopped there;
clang++'s candidate, its `[with T = S]' and its `because' notes are said now, and a class template's, a constrained auto's and a static assertion's (`cpp_unsat/6'). Beside it, each in every version: `static_assert((ok<int>));' over a
variable template, a valid program, was a syntax error, the parentheses read as a cast's; `template <Small... Ts>' constrained nothing; `f(std::integral auto)' took a double and beside `f(std::floating_point auto)' was
ambiguous; `Small auto k() { return 1.5; }' was taken; `sizeof(T) <= 4' held of a void; `int late(auto x);' declared alone was `not lowered yet: auto'; `bool b = requires(S s) { s.foo(); };' of no template was false with no
word; `requires { typename S; }' was refused.

E216 and what it found. `{ a < b } -> Boolean' over a name that nothing declares held for every type, and `a <=> b' with no <compare> was an int. The probe of the operands found a wrong answer with no word in every version since
0.101: `nx() <=> nx()' called nx four times, `i++ <=> 2' stepped i twice, since the two comparisons that make the value named each operand twice; each is held once now (`cpp_spaceship_held/3'). Two run fixtures of the gate,
cxx20.cpp and cxx20cmp.cpp, compared with no <compare>, which clang++ refuses; each includes it now, its output the same.

E215. A coroutine's faults: main's, a file's with no <coroutine>, a result's with no promise_type, and each `co_return' whose member is not there after the first suspend's; `co_return;' below C++20 as clang++ corrects it. A
variable template of a type that nothing declares was taken with no word.

The sixth merge. An enumerator's written type was asked by areas D and E alike; D's rule of the read stays. The whole list over the merged tree found three lines, each a rule of another area, mended here: a static data
member's initializer asked for its names outside its class, `T Q<T>::by[2] = {n, 1}' (`cpp_tmpl_member_of/2'); two function templates told apart by enable_if in a parameter's type taken for one, `template parameter redefines
default argument', the most ordinary form of such templates; and the note of an argument whose constructor is private. `std::strong_order(1, 2)' over libc++ failed with no word since area C's rule of the base that the
arguments pin was asked of the library's own tags.

What the closed items had left (1.6.219). The Not done list's bullets of this area were probed again before they were taken out, and three of them still held. An instance that only a template's argument, an alias, a prototype or an
`extern' object names was made whole: `R<Q<int>> r;' over a pointer member was refused where clang++ builds; its words wait now for what asks it complete, and with them came the notes that no such word had, the function's instance
whose body asked the class. An argument's namespace was found by neither an `auto &' nor a base. And the probe of the base found an older and plainer fault: `typedef n::A TA; struct D : TA { };' had none of A's members, a valid program
refused in every version.

`std::strong_order(P{1}, P{2})' failed over libc++ with no word, and with it three programs of the gate, since the rule that holds a call's written template arguments to their parameters compared them by their places: libc++ writes a parameter after a pack,
`template <class ..._Ts, bool _False = false>', which no written argument reaches. The seventh merge brought area B's rule of the default member initializers, which refused `struct S { Q q; }; struct M { Q r{8}; };' over an aggregate Q, a valid program; a braced
list is no value of the member's own type.

What programs of many ordinary forms on few lines found (1.6.219). Eight of them were written to tell which guards of this area nothing had caught, and each met a fault of its own, most of them in every version.
Wrong answers with no word: a record of C's form that holds a class's object, `typedef struct { T x; } TD;' and `struct { T x; } q;' as a member, a file's and a block's, made no T, gave no default member
initializer and destroyed nothing; `for (int x : next())' over a function that gives a reference called it for `begin' and again for `end'; `next().total++' over a static member never called next; and the class
value of a comma and of a conditional's arm that an implicit assignment takes was never destroyed. Valid programs refused: a member returned by reference beside a file's enumerator of its name; `int &k = o.self().k;';
an array member of a call's value as a range; `int &&k = std::move(s).k;'; a write through a constexpr reference; every use of a typedef that is a reference as a member's or a result's type; `M mk() { M a("p"); return a; }' over a
class that keeps the pointer; and, after the sixth merge, a member function's own record that holds a class of its class. Faults taken: a const member returned by a plain reference, a pointer to member given any
value, a write of a const pointer to member. And an array of records of no member, given a number, was read for ever. The probe of the held instance showed that a refused class gave no fault to the class that held it,
and the requirement of a variable template, which area C's list had refused since this area's rule, is a template's again.

The guards that no broken copy's check caught (1.6.219). Of the area's copies the helper had named each one whose fixtures pass with it. Two roads led to that: a guard of 1.6.196 or 1.6.214 whose case a later rule, of this area or of
another, takes before it, and a fixture that shows less than its guard. Thirty-seven of the first kind are out of the library with the twelve predicates that only they called; for the others programs were written that fail without them. TWO GUARDS CAN STAND
FOR ONE ANOTHER: a scoped enumeration of a class template's instance was found by its path's class and again by the walk of its enumerators, so each one's copy passed, and with both out `T<3>::G::u' was 0 with no word; one of the two is back, and
`enuminst1.cpp' catches it now. The programs written for this found three faults more: `Agg x = A(1);' over another class made the A in x's bytes, a file's object had an assignment's words, and `struct D : S<300> { };' built over an instance whose
enumerator its type does not hold.

Ordinary programs again (1.6.219). Twelve programs of templates, classes and names, each some forty forms on few lines and written as a program writes them, no fault in mind: five were right at once, and seven met faults of every version, most of them in the plainest forms.
WRONG ANSWERS WITH NO WORD: a template that takes a call was called before a plain function that converts less, `p1(n, 'c')' over `int p1(N, int)' and `p1(T, double)', a member's, a constructor's and an operator's too; `template <> struct Sp::Q<int> { ... }' of
a member class template was passed over, and so was `template <> int A<char>::s = 5;' where the template's own definition stood after it; `pt(1, &c)' called the `void *' one; and `typedef struct { short a; decltype(a) b; } T;' had the file's a's type. VALID PROGRAMS
REFUSED: `po(2.0, 3)' over `po(T, U)' and `po(T, int)', the first example of partial ordering in any book; `auto *f(int *x) { return x; }'; `return T{42};' over a plain struct; `struct Z { int *a; decltype(*a) c; };'; `template <class T> struct Sp::R { ... };' of data members;
a type's erasure over a nested template and a std::unique_ptr; `T un(Out::In<T>)'; and the binary search by pointers, whose `a = ++m' the safe part took for new memory. The accepted calls that clang++ finds ambiguous between a template and a plain function are refused with its notes.

The programs that the missed copies asked for (1.6.219). After the ninth merge the helper named 42 guards more that no check caught, and three programs were written to catch them: each road of the constant evaluation, valid; the same roads in assertions that do not
hold, for clang++'s words; and every way an aggregate of class objects takes into its place, its constructions counted. They caught few of the guards, which had been doubled by area D's rules of the same steps -- a constexpr pointer had two mechanisms, and only one was reached --
and are out; and they met seven faults that no list had. THE WORST HAD NO WORD: a block's enumeration whose value names a constant of its block, `enum { E1 = k };' over `constexpr int k = 5;', was 0 wherever no other enumeration of the file had an enumerator of its name.
Every fixture that had the form wrote several functions with the same names, where it was right: A FIXTURE THAT REPEATS ITS NAMES PROVES THE REPEATED NAME. VALID PROGRAMS REFUSED: a closure and a local class that read an element of a constexpr array, a
constexpr pointer's pointee or a nested record's member of their function; `struct L { int v = s; };' over a static local; `enum { C = lr };' over a constexpr reference; `H h{mp(1), T(2)};' of a class with a member of a plain struct; and C23's `static_assert(p == nullptr);'
over a constexpr pointer. The assertion's notes over a character, a floating value, a truth value and a null pointer are clang++'s, and a template argument that names a part of an object is refused below C++20. The merge brought `(b.*pn)().id = 60' refused,
a call through a pointer to a member that gives a reference taken for a value by a rule of area C.

The last forms and the merge (1.6.219). Fourteen forms were in hand when the trunk had moved by thirty merges: an enumeration's fixed type where it has no name, in a class and in a block, whose enumerators were ints with no word -- `enum : char { A }' was four bytes wide,
and a class's `int m[sizeof(a)]' had four elements --; a block's bit-field over the block's constant; a lambda that returns its own enumerator; a range over a moved object's member array, whose object was made at each element for a structured binding; a handler's parameter
that hides an outer local; and what a local class may not name, in clang++'s words. Then the trunk was merged, eighty conflicts, and TWO THINGS WERE LEARNT. The first: WHERE TWO AREAS MEND ONE FAULT EACH WITH A RULE OF ITS OWN AND EACH THEN TAKES THE OTHER'S RULE OUT AS DOUBLED, THE MERGE
TAKES OUT BOTH, WITH NO CONFLICT AND NO WORD: a wrong copy's destructor, a static's temporaries, an array's last elements, a pointer to member behind `->*', a template's parameter of a plain struct were each lost so, and only the fixtures of the two areas said it. The second: the trunk of 14:10 built
nothing for any C file and exited 0, a clause joined to the end of another one by a merge, and a list of `-fsyntax-only' lines alone would have passed it. The lists over the merged tree named some eighty lines, most of them wrong in the trunk already: a namespace that another
one's `enum class' shares its name with; a using-declaration of a function that the base only inherits, `no matching member function'; a template's head whose `typename T::V' was asked as an outer class's T; `call(f)' of a using's set beside the file's own f; the words of a global's instance after those of a function
template's; and an object's own class beside its conversion to int, `p + q' ambiguous.
