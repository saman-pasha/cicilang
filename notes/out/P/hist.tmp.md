### Area P: the compile time that grows faster than the file

THE FORMS. A generator writes some 70 forms of C and C++ at N and at 2N lines or names -- enumerations, functions, globals,
prototypes, typedefs, structs, one long function of statements, locals, loops, labels, cases, chains of operators, long
initializers and strings, `#define`s and their uses, conditionals, headers, own locals, borrows and defers; classes, members,
overloads, instances, a namespace, lambdas --, and each was built with `-fsyntax-only`, where the lowering and the check run
too. A form whose time for 2N was over 2.6 times N's was taken apart: by a copy of the library whose every write of a global
and every native walk of a list is weighed by its caller, and by the engine's steps at N and at 2N, which no load on the box
moves. What was found is of four kinds.

1. A LIST IN A GLOBAL THAT TAKES ONE ENTRY MORE IS COPIED WHOLE AT EACH ENTRY (`nb_setval/2`). The report's two tables were
   two of some forty. `'$ir_strings'` was one: stored whole at each new string and measured by `length/2` for the name
   `@.str.N`. The largest was `'$ir_body'`, the lines of the function that is lowered: one function of 1,000 loops spent
   20.7 s in its writes alone. They are logs now, a global an entry (`ccl_log_add/2`), and what `memberchk/2` asked for by a
   name is a table with a global a name and a generation (`ccl_nm_put/3`, `ccl_nm_get/3`): the lowering's strings, structs,
   globals, functions, externals, formats, labels and seen functions, the check's labels and gotos, the preprocessor's names,
   the program's names, the caches of the symbol table (whose index of names was itself such a list), the walk of the
   redefinitions, the driver's macro memos. A string's number is the log's count, so every name in the IR is what it was.
   The report's second table, `'$ccl_envs:keys'`: true as told -- a question made a bucket, and the list of the buckets was
   copied at each --, bounded by the buckets that the names' first and last characters and lengths give; a question makes
   none now, and the list is a log. No form shows its cost alone, and it has no broken copy.
2. EACH ENUMERATOR WAS DECLARED WITH ITS ENUM'S WHOLE LIST: N lists of N names, which is the time and the memory of e2000.c
   (13.5 s, 1,060 MB). It is declared by its enum's tag and first enumerator (`'$enumr'(Tag, First)`), the list found among
   the tag's; what is asked of an enum is told once. The table of the enumerators is bucketed as the three others are.
3. A SCOPE'S FRAME WAS WRITTEN WHOLE AT EACH NAME AND EACH BLOCK (`'$ccl_scope'`, `'$ir_env'`, `'$ir_defers'`): a frame holds its
   newest 32 names, and the older ones stand in chunks written once.
4. A TEST THAT IS ASKED AGAIN: `member/2` or a fact's clause as a question before a test that fails, which runs then for each
   answer (`cpp_no_overload_fits/2`, `ir_gexcess_cut/3`); a walk of a whole list at each of its items (`dr_constexpr_decl/1`
   turned the tokens before each object of the file about to look for a word, now `dr_constexpr_object/4`; the enumerators of a
   C++ file's units, `ccl_alike_enumerator_in/2`; the designated slots, `ccl_init_norm/3`; the `#define` lines held to each
   skipped group, `dr_live_line/5`; a body's labels at each goto, `ck_undeclared_labels/2`); the chains of `&&` and `||`, whose
   levels asked those below them again, each time (`ir_us_logic/4`, `ir_cfg_join/6`), the cube of their length.

5. WHAT IS HELD TO A LIST OF THE FILE'S SIZE AT EACH NAME IS WALKED BESIDE IT (a second report's enumerations): a switch over an
   enumeration held each name's value to the cases, each case to the names and to the later cases (`ir_uncovered/4`,
   `ir_values_out/3`, `ir_case_twice/2`, `ir_case_from/4`), and C++'s read looked for a second declaration of each enumerator among the
   program's names (`ccl_alike_doubled/2`); the program's named constants (`'$ccl_consts'`) and C++'s kinds of names (`'$cpp_kinds'`)
   are named tables.

FINDING 45's SECOND ROAD, `dr_macro_holds/2`, is no square of the file's length: it is the roads that it walked. A macro was asked
again at every road to it, six deep, once for each of four kinds, so three macros that each name the next 30 times are walked 27,000
times. The macros that the used ones reach are found once a run (`dr_reached_macros/2`, `dr_reach_more/4`; areas G and A came to
the same text, which stands). 800 functions with 12 macros: 8.6 s before every change, 5.2 s now.

A FAULT FOUND ON THE WAY AND MENDED: a global union whose list names two members kept the first, `union u { int i; char c[4]; } u =
{ .i = 5, .c = { 'a' } };` was 5 where clang has 97, with no word (`ccl_init_norm/3`, C17 6.7.9/19).

WHAT WAS TAKEN OUT AGAIN: three mends whose gain no check could show -- the join of two states walked in one order
(`ck_merge_owners/3`), the names of a C++ file filtered once, a list's length kept beside it (`ccl_comma_at`) --: each is a native walk
whose square is under the linear part up to some thousands of names. TWO THAT STAY WITH NO BROKEN COPY OF THEIR OWN: the
named constants' table and C++'s kinds', 6.7 s and 4.5 s for 2,400 `constexpr` objects and their uses, where the growth check's bound
does not tell them. FOUND BY THE GROWTH CHECK ITSELF, on another area's text of this same version: `'$pp_yield'`, written whole at each
`#define`, and the skipped groups, `'$pp_skipped'`, at each group.

A BREAK OF THIS WORK, MENDED IN IT: the scope's frames were no list any more, and one reader of a frame as a list was left
(`cpp_static_shared/2`, a static aggregate that a lambda's body names), so `test/cpp/run/lambdastaticlocals.cpp` was a type error;
the samples of twenty C++ files that the IR was compared over had not held it, a run of 190 of the C++ fixtures did.

WHAT STAYS A SQUARE, each with a small constant: the type of a chain `a + b + ...` or `a ? b : c ? d : ...` asked at each of its
levels (`ccl_type_of/2`; no memo was found whose answers a scope could not make stale); blocks nested in blocks and what a scope's
end runs over them; a C++ function of N objects with destructors, whose N landing pads each run every destructor made before it
-- N squared lines of IR, where clang's pads share one chain; the IR was to stay as it is --; N overloads of one name each
called, N times N pairs by the language's own rule; a file of hundreds of warnings, each of which looks for its line among the
file's tokens; the native walks of a class's members, a struct's and a switch's cases, some nanoseconds an entry; and the lists
that take an entry a file, a skipped group or a namespace's name.

THE IR IS THE SAME, byte for byte: @@IR@@. The reader's kept reads are the same: 48 summary files of the C++ cache that
both trees wrote, their paths and times apart, are equal; the trees of the C store hold no table of the reader's.

THE TABLE, `-fsyntax-only`, processor seconds with the start-up taken off, over a fixed count's time beside each run (the box had
eight to ten other builds): the last two sizes that the trunk's text of 1.6.196 (338fdb3) was measured at, and mine.

| form | N / 2N | before | ratio | after | ratio |
|---|---|---|---|---|---|
