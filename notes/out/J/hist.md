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
