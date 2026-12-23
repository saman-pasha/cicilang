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
