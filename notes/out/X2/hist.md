THE DRIVER GATE'S SEVEN CHECKS OF GROUP X2 (C). Five were faults and two held a text that was not clang 23's.
- `struct Y { char c; } const __attribute__((packed));`, the list after a body's own specifiers, had a `'packed' attribute ignored` that clang
  says not (`dr_uattr_scan_/5`): `const` ended the state "after a body". packafter.c.
- A header's tag `struct HU { ... } __attribute__((deprecated("old HU")));`, its attribute on line 11 of e1.h, was not said at line 9 of the file:
  1.6.214's "a use before the attribute is none" compared two files' lines in the lowering (`ir_dep_later/2`, gone). The driver, which knows the
  attribute's file, drops such a word (`dr_dep_early/5`).
- `{ .b = E2 }` said b's word before E2's; clang walks a list once it is read (`dr_dep_desig/4`). -Werror='s check had the same two causes.
  Found beside: `[1].d = 4` of an array's item said nothing of d (`ir_dep_steps/5`), old.
- `int w1(void);` after `#pragma weak w1 = t1` was refused as a redefinition of an alias, and the notes of an ambiguous call were not there. Found
  beside: `int v1; ... #pragma weak v1 = t1v` made every read of v1 the alias's, a wrong value (`ccl_weak_own/2`), and an ambiguous name in a file's
  initializer built (`ir_gitem_type/2`).
- `*b` of a `void (^const b)(void)` named the const, as `i->m` of a const int did. Found beside: `b = 0` of a const block was built, and no declarator in
  parentheses had its `declared const here`.
- Trued: the check of `#pragma weak A = B` compares the warnings of both compilers (clang 23 says `weak identifier 's4' never declared` and f5's; it was
  silenced by -w), and the operands' check builds with -fblocks (clang says `blocks support disabled` without it).
Left: a second ambiguous name of one statement is not said; `i->a` over a record's value has no `expression result unused` after its error.
