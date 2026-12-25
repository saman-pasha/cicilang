### Area P: the compile time that grows faster than the file

THE FORMS. A generator writes 85 forms of C and C++ at N and at 2N lines or names -- enumerations, functions, globals,
prototypes, typedefs, structs, one long function of statements, locals, loops, labels, cases, chains of operators, long
initializers and strings, `#define`s and their uses, conditionals, headers, own locals, borrows and defers; classes,
members, overloads, instances, a namespace, lambdas --, and each was built with `-fsyntax-only`, where the lowering and
the check run too. A form whose time for 2N was over 2.6 times N's was taken apart: by a copy of the library whose every
write of a global and every native walk of a list is weighed by its caller, and by the engine's steps at N and at 2N,
which no load on the box moves. What was found is of five kinds.

1. A LIST IN A GLOBAL THAT TAKES ONE ENTRY MORE IS COPIED WHOLE AT EACH ENTRY (`nb_setval/2`). The report's two tables
   were two of some forty. `'$ir_strings'` was one: stored whole at each new string and measured by `length/2` for the
   name `@.str.N`. The largest was `'$ir_body'`, the lines of the function that is lowered: one function of 1,000 loops
   spent 20.7 s in its writes alone. They are logs now, a global an entry (`ccl_log_add/2`), and what `memberchk/2`
   asked for by a name is a table with a global a name and a generation (`ccl_nm_put/3`, `ccl_nm_get/3`): the lowering's
   strings, structs, globals, functions, externals, formats, labels and seen functions, the check's labels and gotos,
   the preprocessor's names, the program's names, the caches of the symbol table (whose index of names was itself such a
   list), the walk of the redefinitions, the driver's macro memos. A string's number is the log's count, so every name
   in the IR is what it was. The report's second table, `'$ccl_envs:keys'`: true as told -- a question made a bucket,
   and the list of the buckets was copied at each --, bounded by the buckets that the names' first and last characters
   and lengths give; a question makes none now, and the list is a log. No form shows its cost alone, and it has no
   broken copy.
2. EACH ENUMERATOR WAS DECLARED WITH ITS ENUM'S WHOLE LIST: N lists of N names, which is the time and the memory of
   e2000.c (13.5 s, 1,060 MB). It is declared by its enum's tag and first enumerator (`'$enumr'(Tag, First)`), the list
   found among the tag's; what is asked of an enum is told once. The table of the enumerators is bucketed as the three
   others are.
3. A SCOPE'S FRAME WAS WRITTEN WHOLE AT EACH NAME AND EACH BLOCK (`'$ccl_scope'`, `'$ir_env'`, `'$ir_defers'`): a frame
   holds its newest 32 names, and the older ones stand in chunks written once.
4. A TEST THAT IS ASKED AGAIN: `member/2` or a fact's clause as a question before a test that fails, which runs then for
   each answer (`cpp_no_overload_fits/2`, `ir_gexcess_cut/3`); a walk of a whole list at each of its items
   (`dr_constexpr_decl/1` turned the tokens before each object of the file about to look for a word, now
   `dr_constexpr_object/4`; the enumerators of a C++ file's units, `ccl_alike_enumerator_in/2`; the designated slots,
   `ccl_init_norm/3`; the `#define` lines held to each skipped group, `dr_live_line/5`; a body's labels at each goto,
   `ck_undeclared_labels/2`); the chains of `&&` and `||`, whose levels asked those below them again, each time
   (`ir_us_logic/4`, `ir_cfg_join/6`), the cube of their length.
5. WHAT IS HELD TO A LIST OF THE FILE'S SIZE AT EACH NAME IS WALKED BESIDE IT (a second report's enumerations): a switch
   over an enumeration held each name's value to the cases, each case to the names and to the later cases
   (`ir_uncovered/4`, `ir_values_out/3`, `ir_case_twice/2`, `ir_case_from/4`), and C++'s read looked for a second
   declaration of each enumerator among the program's names (`ccl_alike_doubled/2`); the program's named constants
   (`'$ccl_consts'`) and C++'s kinds of names (`'$cpp_kinds'`) are named tables.

FINDING 45's SECOND ROAD, `dr_macro_holds/2`, is no square of the file's length: it is the roads that it walked. A macro
was asked again at every road to it, six deep, once for each of four kinds, so three macros that each name the next 30
times are walked 27,000 times. The macros that the used ones reach are found once a run (`dr_reached_macros/2`,
`dr_reach_more/4`; areas G and A came to the same text, which stands). 800 functions with 12 macros: 8.6 s before every
change, 5.2 s now.

A FAULT FOUND ON THE WAY AND MENDED: a global union whose list names two members kept the first, `union u { int i; char
c[4]; } u = { .i = 5, .c = { 'a' } };` was 5 where clang has 97, with no word (`ccl_init_norm/3`, C17 6.7.9/19).

WHAT WAS TAKEN OUT AGAIN: three mends whose gain no check could show -- the join of two states walked in one order
(`ck_merge_owners/3`), the names of a C++ file filtered once, a list's length kept beside it --: each
is a native walk whose square is under the linear part up to some thousands of names. TWO THAT STAY WITH NO BROKEN COPY
OF THEIR OWN: the named constants' table and C++'s kinds', 6.7 s and 4.5 s for 2,400 `constexpr` objects and their uses,
where the growth check's bound does not tell them. FOUND BY THE GROWTH CHECK ITSELF, on another area's text of this same
version: `'$pp_yield'`, written whole at each `#define`, and the skipped groups, `'$pp_skipped'`, at each group.

A BREAK OF THIS WORK, MENDED IN IT: the scope's frames were no list any more, and one reader of a frame as a list was
left (`cpp_static_shared/2`, a static aggregate that a lambda's body names), so `test/cpp/run/lambdastaticlocals.cpp`
was a type error; the samples of twenty C++ files that the IR was compared over had not held it, a run of 190 of the C++
fixtures did.

WHAT STAYS A SQUARE stands in `RULES.md`, Not done, Still to do: time, memory and the store.

THREE MORE SQUARES OF ONE DAY'S TEXTS, found by the engine's steps at N and at 2N over every form (23 December, commit
b5e01753, and 25 December, 3d58ecfc): 300 one-line functions with a conditional each looked for their statement from the
file's first token, more than 290 s of a build and now 11 million steps (`ir_dead_cond/3`); each use of a tag walked the
file's tags (`'$ccl_tag_kinds'`), and each pointer that names a slot walked the body (`ck_place_alias_counts/2`, 500 of
them 157 million steps and now 11); each use of a member and each token beside a skipped group walked a list again
(`dr_live_line/5` and the reader's walk of a member's use).

THE COPIES OF A RECORD (be7ada22; `ir_put/4`, `ir_hold/5`, `ir_taken/2`). Six moves of a record of 3.8 KB took 4.5 s at
`-O1` and 102 KB of code: each was one `load %struct.S` and one `store`, which LLVM takes apart scalar by scalar. A
record of more than sixteen bytes is moved by `llvm.memcpy` and zeroed by `llvm.memset` now, as clang moves it: 0.6 s
and 343 bytes, clang's own. Each copy's and each fill's alignments, size and volatile mark of `moves4.c` are clang's on
three targets (`test/moves.sh`, a gate since 1.6.218). FOUND BESIDE IT, WRONG WITH NO WORD (1710610f): an array of a
packed struct whose offsets are natural ones had its ten-byte elements sixteen bytes apart (`packlow1.c`).

A COLD READ TOOK LONGER, AND THE GROWTH CHECK HAD NO SUCH FORM (the main session, 25 December). At the merged tree a
cold `<vector>` took 24 s of processor time where 1.6.195 took 9, and one over `<iostream>` 81 s for 21: a rule of
1.6.214 looked for the word `target` in all the rest of the tokens at each `__always_inline__`. A cold read is as
1.6.195's again, and a warm build within 12 % of it (`RULES.md`, Time and memory). 1,600 functions with an attribute
each took more than 100 s and take 11. The growth check's `attrs` and `xattrs` hold both.

THE IR WAS COMPARED, byte for byte, between the trunk's text of 1.6.196 (338fdb3) and this work's before the copies of a
record (`scratch/P/cmpir.py`): 60 of the C run fixtures and another 60 of them, and 20 of the C++ ones, `0 differ`; and
the words of 91 files of `test/c`, `test/c/run` and `test/c/safe`, `0 differ`. After be7ada22 the IR differs by design.
No such comparison was made over the merged tree: its proof is the chain. The reader's kept reads were the same: 48
summary files of the C++ cache that both trees wrote, their paths and times apart, were equal.

THE TABLE, `-fsyntax-only`, processor seconds with the start-up taken off, measured on 23 December at 18:05 and 18:20
UTC over a box with eight to ten other builds: the two last sizes that the trunk's text of 1.6.196 (338fdb3) was
measured at, and this work's. The ratio is the second size's time over the first's; a form of linear time has 2 and a
square 4. The forms whose old ratio or cost was the largest are here; `scratch/P/table1.txt` and `table2.txt` have all
75.

| form | N / 2N | before | ratio | after | ratio |
|---|---|---|---|---|---|
| one enumeration of N names | 1000 / 2000 | 2.15 / 13.46 | x6.3 | 0.15 / 0.49 | x3.3 |
| N enumerations | 1000 / 2000 | 2.18 / 7.93 | x3.6 | 1.07 / 1.24 | x1.2 |
| C++'s enumeration of N names | 2000 / 4000 | 2.46 / 10.35 | x4.2 | 1.28 / 3.35 | x2.6 |
| a switch over an enumeration of N names | 500 / 1000 | 1.35 / 5.72 | x4.2 | 0.55 / 0.70 | x1.3 |
| N globals | 1000 / 2000 | 0.89 / 2.84 | x3.2 | 0.55 / 0.51 | x0.9 |
| N globals with an initializer that names another | 500 / 1000 | 1.46 / 6.17 | x4.2 | 0.48 / 1.31 | x2.7 |
| N prototypes, each called | 500 / 1000 | 1.79 / 5.50 | x3.1 | 0.80 / 1.44 | x1.8 |
| N structs | 500 / 1000 | 1.39 / 4.00 | x2.9 | 1.22 / 1.96 | x1.6 |
| one function of N statements | 500 / 1000 | 1.51 / 4.77 | x3.2 | 0.46 / 0.93 | x2.0 |
| one function of N locals | 500 / 1000 | 1.50 / 5.49 | x3.7 | 0.98 / 2.43 | x2.5 |
| N labels and gotos | 250 / 500 | 1.80 / 5.96 | x3.3 | 0.27 / 1.13 | x4.2 |
| one function of N loops | 250 / 500 | 1.90 / 6.46 | x3.4 | 0.91 / 1.50 | x1.6 |
| one function of N ifs | 500 / 1000 | 2.33 / 7.33 | x3.1 | 1.19 / 2.22 | x1.9 |
| N blocks | 250 / 500 | 0.88 / 4.73 | x5.4 | 1.23 / 1.36 | x1.1 |
| a chain of N `+` | 250 | 2.99 | - | 0.22 | - |
| a chain of N commas | 1000 / 2000 | 2.06 / 7.49 | x3.6 | 0.39 / 0.58 | x1.5 |
| N nested conditionals | 160 / 320 | 0.65 / 3.39 | x5.2 | 0.27 / 0.46 | x1.7 |
| a chain of N `&&` | 80 / 160 | 0.67 / 6.51 | x9.6 | 0.18 / 0.40 | x2.2 |
| a list of N designators | 500 / 1000 | 0.82 / 2.22 | x2.7 | 0.11 / 0.25 | x2.2 |
| N compound literals | 500 / 1000 | 1.13 / 3.67 | x3.2 | 1.25 / 1.66 | x1.3 |
| N `#define` lines | 4000 / 8000 | 0.72 / 2.43 | x3.4 | 0.83 / 1.00 | x1.2 |
| N macros, each used | 500 | 3.34 | - | 0.37 | - |
| a macro of N words | 1000 / 2000 | 1.20 / 3.65 | x3.0 | 0.60 / 0.78 | x1.3 |
| N warnings | 500 / 1000 | 1.11 / 4.38 | x3.9 | 0.89 / 2.35 | x2.7 |
| N struct locals with a list | 500 | 3.76 | - | 1.25 | - |
| N overloads of one name, each called | 250 | past the cap | - | 8.66 | - |
| N derived classes | 250 | 6.81 | - | 2.10 | - |
| N objects with destructors | 250 | 74.69 | - | 16.32 | - |
| C++'s function of N statements | 500 / 1000 | 2.36 / 6.68 | x2.8 | 1.16 / 1.89 | x1.6 |
| C++'s N globals | 1000 / 2000 | 1.48 / 4.92 | x3.3 | 0.73 / 1.33 | x1.8 |

THE STEPS of the later tree (23 December, 23:02 UTC, `scratch/P/ratioC.txt`) say where a square is left, whatever ran on
the box. Of the 74 forms of C, the ratio of the engine's steps at 250 and at 500 is at most 2.2 but for nine: pointers
that name a slot (3.8), a chain of `&&` (3.5), a chain of `+` (3.2), nested blocks (3.2), nested conditionals (3.0), a
chain of commas (2.9), a function's parameters (2.7), a struct's members (2.5) and warnings (2.4). Commit b5e01753,
seventeen minutes later, mended the pointers, the commas, the blocks' tags and a part of the conditionals.

WHAT IS LEFT OF AREA P'S LIST: P3, SWI-Prolog's `pl-thread.c` under the probe's stubs, 62 s where clang takes 0.2 s
(`RULES.md`, Not done); P4's squares, each named there with its size. P5, a cold build beside 1.6.195's, is the
paragraph above.
