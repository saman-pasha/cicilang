Area F, C++ expressions, conversions, references, lambdas, the constant evaluator.

THE FIRST ITEM WAS A REGRESSION OF 1.6.194 (F50): every program over libc++ 23's `<format>` was refused, `not lowered yet:
undeclared('__Regional_Indicator')`; `test/cpp/run/stdformat.cpp` failed over a fresh home. The triage's guess -- an entry lost between two reads -- was
wrong. The cause is an older fault (F50b), which 1.6.194 made loud: `using __EGC = ...::__property;` in a class, and `__EGC::__Regional_Indicator`: no
clause resolved a path whose last segment is an ALIAS of an enumeration, so the name went by its bare name to the one table of enumerators, where
before 1.6.194 the first enumeration of the name answered with no word (`y == Q::none` compared with another enumeration's none) and since it
none. The alias is resolved now in the four roads that read such a name (`cpp_enum_path_tag/3`, `ccl_const_eval/2`, `cpp_shadowing_static/2`,
`cpp_enum_walk_in/3`). 38 enumeration and format fixtures of test/cpp/run are right.

THE EVALUATOR'S ARITHMETIC (F70, F70b, F70c): `constexpr int g(unsigned v) { return v / 2; } constexpr int x = g(-2);` was -1; `unsigned v = 0; v--;` kept -1,
`signed char s = 127; s++` 128, `(v - 4) / 2` over an unsigned 3 was 0, `v.a = 9` over three bits 9. Each operand has the type of its text now where the
operation is not small, and each store the type and the width of its place.

THE CONSTANT EXPRESSIONS (F12, F12b, F12c, F12d, F13, F14, F16, F20, F20b, F57, F57e, F60, F63, a part of F21b). `constexpr int x = dz(0);` over `return 1 / a;` was made at run time with
no word; so were an overflow, a shift by 40, an index past an array's end, a read of a local that nothing wrote (the evaluator had it 0), a missing return, a null pointer read through, a throw, an allocation that nothing
frees, `constexpr int x = mg;` of a plain object. The evaluator notes the cause, its line and the calls it stands in, and the program is refused in clang++'s words with its notes; so are a template's argument (`T<bad(0)>` BUILT, with a
value that was none), a case's label and an enumerator. A constexpr variable of a class that is no literal type is refused. A conversion function, a friend, a closure with a static object, one of
two definitions on a line, a library header's function (an -isystem inline function, `std::sqrt`, `std::string::size` before C++20) that are not constexpr are no constant's.
Valid programs that were refused: a constexpr pointer or reference to a constant object in a static assertion, an array's bound, a case or a template's argument; `constexpr const int *m = big(k, k + 3);` at file scope (`no owner behind: 'm'`);
string_view's `==`, `substr`, `find`; `*o` of a constexpr optional; a union, a pointer to member, a pointer to a function, a virtual call through a constexpr reference; `constexpr int a = s;` over a constexpr conversion function;
a constexpr character array read; the string of a verbose trap from a call.
FOUND BESIDE, AND MENDED: `union U { int i; float f; }; U u{.f = 2.5f};` at file scope in C++ was the first member's 2 with NO WORD, and `U b = {.i = 3};` `not lowered yet: item(declaration(b))` (the designated item was made positional, and C++'s union tag
list begins with a marker); C's `const char *p = &"abc"[1];` at file scope was refused.
SEEN ONCE AND NOT EXPLAINED: in a run of 356 fixtures over a cold home, four builds at a time, `stdcomplex.cpp` printed 0 for `std::abs` of a complex number, and right in every run after it, cold or warm, alone: two builds that write
one header's summary at the same time are the suspicion, not proved.

ROUND 1, SECOND PART (after a restart that left it uncommitted; its probes were made again).
A CALL'S CLASS VALUE THROWN AWAY WAS NEVER DESTROYED, found beside F75: `g(4);` over `T g(int)` and a class with a destructor printed `+4` for clang++'s `+4 -4`, in 1.6.195 too, so did `(void)g(4);`, `g(4), f();`, a
member function's, a virtual one's, a pointer's and a for's first and last part. It is a temporary of the statement now (`cpp_discard/2`), destroyed on unwinding too.
`f(const T &)` BESIDE `f(T &&)` FOR A CONVERTED ARGUMENT, found beside F89: `f(11)`, `v.push_back("abc")` took the copy's overload; the `T &&` one now (`cpp_tie_better/3`).
WRONG WITH NO WORD, MENDED: F75 (a class's `operator,` never called), F77 (a closure's copy, and any class's that holds an object whose copy is a function's, made of its bytes), F80 (an array captured by copy held by a pointer), F86 (a const
class reference bound to a string or a scalar read its bytes as the object), F88 (`return static_cast<T &&>(t);` copied the bytes, so one object died twice), F89 (`a = 9;` took the copy assignment), F90 and F91 (moves and a destructor too many),
F93 (a pointer to a member of a later base).
REFUSED AND VALID, MENDED: F52, F77b, F82, F83 (by area E), F84, F84k, F85, F94; a lambda's or a local class's return in a constructor or a destructor (`constructor 'S' should not return a value`, found beside F35); F35 and F36: a lambda that names a static local holds
nothing, converts to a pointer to a function and has clang++'s size, and a local class's member functions name their function's statics too; F36b: a constant whose value alone is read is not captured; a captured constant where a constant expression stands.
`for (static int q = 0; ...)` lost the word `static`, with no word, in 1.6.195 too.
WORDS: F33, F33b, F33c, F33d, F34, F54: the candidates' notes, two user conversions refused, an argument's `passing argument to parameter`.
A REGRESSION OF THE TRUNK, MENDED: area P's frames are records, and `cpp_static_shared/2` still read one as a list: every C++ lambda that named a static local was a type error; so did `ccl_locals_hold/1` and `cpp_global_ref/2` of this area.
F37, F38, F39, F39b: a reference's initializer over an overloaded call was asked at a declaration and a return alone; `r(mk(1))`, `A &r = mk(1)` as a default argument, `G bad{mk(1)}`, `new G{mk(1)}`, `[&r = mk(1)]` and `A &&x = mk(1L);` built.
F41, F41b: `H() : z(1) {}` over a member whose class's default binds a reference to a temporary built; the notes of the constructors on the way. F42, F42b, F42c: `E e = {5};` built, `c = {5};` was refused, `E e{300}` built.
FOUND BESIDE: a switch with a case for each enumerator at a function's end was warned of in C and in C++ (`non-void function does not return a value in all control paths`), in 1.6.195 too; a note at the line of the program's own header was given the file's name (the merge with area A).
F65: `struct B : A, A {}` and `struct C : A, virtual A {}` built. F48: a direct base that is an indirect one too was laid with no word; clang++'s warning with its paths now, whose lines `bin/cicilang`'s filter drops no longer. The tie rule of the overloads made a clause of `a = 9;` (F89) redundant: its broken copy was not caught, so it is gone.
F78: the inherited constructor was one form of a hole: NO two user-defined conversions tied. `f(3)` of `f(X)` beside `f(Y)` over `X(int)` and `Y(int)` took the first declared, with no word, in 1.6.195 too; and a class's constructors were asked for no ambiguity at all: `W w(3);` of `W(long)` beside `W(unsigned long)`. Both are refused with clang++'s words by the site and its notes, which 1.6.52's to 1.6.61's ambiguities have now too.
FOUND BESIDE, WRONG WITH NO WORD, IN 1.6.195 TOO: an array of aggregates whose member has constructors and no default one -- `struct A { W w; int k = 4; }; A a[2] = {{5}, {"z"}};` -- took the items' bytes: W's constructor never ran, a literal's address stood in the long, k was 0; a global's element lost k alone. `S s[] = {1, 2, 3, 4};` over a class with a member function had 4 elements for 2. `E1 g = 1;` at file scope took the explicit constructor.
A LOOP OF THIS ROUND, MENDED BEFORE ITS COMMIT: `cpp_global_elems/5` had no end where the items were more than the elements, which no array of objects had shown while the elements all had constructors.
F32: a written `(void *)0L` had the tree of `__null` and was taken for a pointer of any type; the read gives it another.
F44: a list that elides an array member's braces was asked nothing in C++. FOUND BESIDE, IN C, WRONG WITH NO ERROR: `char m[2][2][3] = {"ab", "cd", "ef"};` had m[1][0] "cd" for "ef"; and refused, valid: a record's value as the first item of an elided element.
F40e: the program's own tuple protocol: a member get, a get that answers a value, a plain struct. FOUND BESIDE, WRONG WITH NO WORD: `decltype(a)` of `const auto [a, b] = pair;` was `int`; a template candidate whose parameter is a plain struct took another plain struct's argument, `get<0>(m)` read an M as a U.
F18, F19: an `auto` name whose initializer is an operator or an overloaded name's call is asked its pointer type in C++'s operators; the notes hold the line, for a name `r` that was unsure in one function silenced every function's.
F43, F43b, F43c: an unnamed enumeration's enumerator by its scopes; `return in;` of a class's other enumeration built; `'_GLOBAL__N_qn9pff.K'` leaked into the words, another name in each run. FOUND BESIDE: a declared function by its symbol, `'_Z4seedi'`, in a constant expression's note (this version's), and `use of undeclared identifier 'C'` after a refused enumerator.
F53: a union for a scalar; in C++ `f(un)` and `un = 3` built with no word. F11: `auto w = v;` of a vector of unique_ptrs built and freed each block twice.
Beside F11: `std::optional<T> o = T(5);` copied the T (an inherited constructor template's pack was handed on as lvalues) in 1.6.195 too. A default member initializer beside an item (`N q{S(1), S(2)};` over `S b = S(7);`) destroyed a temporary that nothing had made, in 1.6.195 too. Valid programs that 1.6.195 refused, found beside them: `: n{3, 5}` and `: B{3}` over an aggregate below C++20, `: S{1, 2}` of a base at every level, `P q{p};` and `P{p}` of an aggregate's own value, `N g{S{9}, 1};` at file scope, `N q({S{9}, 1});`, `constexpr B b(3);` over an inherited constructor.
Beside F47: `struct A { int a = 1; int b = a + 1; }; A g{7};` had 0 in g.b, `new A[2]{{5}}` 0 in b, and the elements that a list leaves in a member array of objects were zero bytes, in 1.6.195 too, with no word; `B b{{4}, 8};` over it was refused.
F7b: `struct C : A, B { virtual int f(); }` over an empty `B : A` was 8 bytes for clang's 16. F47: a one-bit field's word after a designator.
F1: a library class's static member function with an ellipsis is a value. F3: a header's own class is an immediate function's too; its words with clang++'s notes, `CE(a)` over a run-time value built with no word, `H() : c(4)` over a consteval constructor was refused, a consteval function's address, a const parameter in a constant expression (`constexpr int x = a + 1;` built).
