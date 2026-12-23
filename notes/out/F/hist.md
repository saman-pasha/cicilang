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
