# cicilang -- how this repository is worked on

cicilang is a **Safe Modern C compiler to LLVM, written on cocolog**: a new implementation of Cicili's philosophy. It
reads C and C++, checks them and lowers them to LLVM IR; no C is ever emitted.

This file states how the work is done: the owner's rules, the versions, the build and the proof, and where things are.
`RULES.md` states the rules of the code as they hold now, by topic -- the gates, each pass, what runs and what is not
done. One bullet is one rule: what the code does, the predicates that do it, the standard's clause where one applies,
the fixture that gates it, and why. The bullet ends with the version that made the rule or last changed it.
`HISTORY.md` keeps the record of every step: what it did, what it found, its measurements and its gate numbers.
`README.md` tells a user what runs; `DESIGN.md` gives the architecture and the milestones. A step that changes a rule
edits the rule in `RULES.md`, in its topic, and writes its entry in `HISTORY.md`. Read the topic of `RULES.md` that
covers the code before the code is changed.

At 1.6.298 the versions are: the module 1.6.298 (`ccl_p_version` in `module/cicilang.cicili`, `bin/cicilang --version`),
the reader 419 (`ccl_reader_version/1`, `library/ccl_syntax.pl`) and the lowering 446 (`ccl_lowering_version/1`,
`library/ccl_ir.pl`).

Build and prove, always in this order (or all of it, `sh test/gates.sh`):

```sh
CICILI=~/Projects/GitHub/cicili COCOLOG=~/Projects/GitHub/cocolog sh module/build.sh
sh test/toolchain.sh
sh test/flow.sh
sh test/reader.sh
sh test/compile.sh
sh test/driver.sh
sh test/lists.sh
sh test/moves.sh
sh test/grow.sh
sh test/objects.sh
sh proof/run.sh
sh test/cross.sh
sh test/libcxx.sh
sh test/cpp.sh
sh test/ccllib.sh
```

## Contents

- The owner's rules and how the work is done
- Where things are

In `RULES.md`:

- Build, prove and the gates
- The driver and the commands
- The lexers
- The preprocessor
- The C reader and the language's own forms
- The C++ reader
- Includes, summaries and the store
- Classes
- Templates
- Concepts and constraints
- Overload resolution
- Lambdas
- Constant evaluation
- Object layout and the ABI
- Exceptions, RTTI, coroutines, modules, contracts and source locations
- libc++: how the library is compiled
- ccllib: the library of cicilang's C
- The safe part
- The lowering
- Time and memory
- Findings about the neighbours and the instruments
- What runs
- Not done

## The owner's rules and how the work is done

### What cicilang is and what it leaves alone

- cicilang reads C and C++, checks them and lowers them to LLVM IR. It never emits C. `README.md` says what runs;
  `DESIGN.md` gives the architecture and the milestones M0 to M6. (from the start)
- The three neighbours are used, never edited. Cicili is the philosophy, the reference for what each form means, and
  the language of every native piece. cocolog is the host: every pass is its clauses, found through
  `COCOLOG_LIBRARY`. ZiguratIP is cocolog's store, reached only through cocolog. A limitation met in one of them is
  worked around here, written down as a finding, and raised with THAT repository's owner. (from the start)
- The compiler runs no clang and no LLVM binary (owner's rule). The preprocessor is cocolog's (`library/ccl_pp.pl`),
  and the back end is the embedded LLVM (`library(ccl_llvm)` over llvm-c). The link through `cc` (`c++` in C++) is
  the one system tool, because llvm-c has no linker. Only the gates and the benchmarks run clang: M0's proof, the ABI
  reference, the baselines. (M5)
- Nothing of the standard library is the compiler's own (owner's rule). The C freestanding headers in
  `library/include/` are the one exception. C++ compiles against libc++ as it ships: C++17 is the baseline, then
  C++20, C++23 and C++26. (0.41)
- The knowledge base is the user's, `~/.cicilang/KB` (`$CICILANG_KB`), never one per working directory (owner's rule,
  final after two turns). Every later C run, in any project and in the C gates, is served from it. (M4)

### The surface and the names

- The surface is four predicates (owner's rule): `cicilang_ast/2,3`, `cicilang_ir/2`, `cicilang_compile/3` and
  `cicilang_link/3`. They are defined over `ccl_read_file/3`, `ccl_ir_units/2`, `ccl_compile/3` and `ccl_link/3`. (M2)
- `bin/cicilang` takes clang's arguments: there are no new flags to learn (owner's rule). `-std` names the level of
  both languages. A flag it does not act on (`-f`, `-pedantic`) is accepted and ignored.
  (from the start; `-D` and `-U` act since 0.112, `-g` since 0.128, `-Wno-NAME` and `-WNAME` since 1.6.119, `-Werror`
  and its forms since 1.6.120)
- cocolog has one namespace, so every predicate of the library has a prefix. `ccl_` is for the reader, the include
  layer, the inference, the global macros and the build. `pp_`, `cpp_`, `ck_`, `ir_` and `dr_` are for the
  preprocessor, the desugaring, the check, the lowering and the driver. Only the four doors are `cicilang_`. The C
  functions that the modules define are `ccl_` too. (from the start)
- The AST's functors (`unit`, `function`, `id`, `expr` ...) are bare, because they are data. Internals are quoted
  globals and facts: `'$ccl_…'`, `'$pp_…'`, `'$cpp_…'`, `'$ck_…'`, `'$ir_…'`, `'$dr_…'`. The objects layer in the
  module's Prolog half keeps its own surface (`object/1`, `new/3`, `::`) and tables (`'$object'/2`, `'$slot'/3`).
  (from the start)
- The repository and the language are `cicilang` (owner's rule): the commands, `module/cicilang.cicili` and
  `library(cicilang)`, the `CICILANG_KB`, `_INCLUDE`, `_LANG` and `_ME` variables, `~/.cicilang`, and the answer lines
  `cicilang: ok` and `cicilang: N error(s)`. The neighbour's names stay (Cicili, `$CICILI`, `cicili.lisp`, `sdk.cicili`,
  `.cicili`), and so does `ccl_`. A string that a fixture prints is data. The name was `cocolang` until 0.115; the owner
  renamed the repository to `cicilang`, and `~/.cocolang` moves to `~/.cicilang` by hand, the C store `KB` removed (a
  moved store sent the compile gate past 9 GB; a fresh one took 13 s). (0.100, 0.116)

### The owner's rules for the language and its passes

- Each addition to the language is an owner's rule, described in `RULES.md`'s topic of the language's own forms: `name
  := expr;` and a pattern on its left, `name { members }` at file scope, `defer(a, b) { ... }`, a `.pl` file included as
  a macro file, and `#cocolog ... #end`. (from the start)
- The tie is written `x tie y` (owner's rule). `tie` is a contextual word, never a keyword, so `std::tie` and a C
  variable named `tie` keep their meaning. `<*>`, the old spelling, is no punctuator in either lexer. (0.109)
- `format`, `print`, `println` and `clone` are global macros in every file of the program, with no include (owner's
  rule). A library header read preprocessed does not get them (`ccl_lib_unit/1`): libc++ has a `format` of its own.
  A NAME THAT THE PROGRAM DECLARES IS THE PROGRAM'S, NOT THE MACRO'S (owner's rule, 1.6.9: "Yes user implemented should
  win over ccllib's macros"): its own function or object of the name, a local or a parameter in scope, and in C++ a
  member of the class or of a base in the class's scope; in C a call of the macro before the program's own declaration
  of the name is refused, as clang refuses a call of a function that no declaration names yet. (from the start, 0.99,
  1.6.9)
- Every pointer has an ownership path, or the program is refused (owner's rule). There is no warning channel: `untied`
  (no owner behind) and `unconsumed` (plain pointer not consumed) are errors, by the owner's decision after 0.14. (M3)
- An own array has a constant bound, or nothing (owner's rule). The one exception is a struct's last member, bounded by
  an earlier integer member: `own node *C[nc]`. (M3)
- The LLVM type travels with the value (owner's request). `ir_expr/4` answers the value, its C type and its LLVM type,
  and the consumers read the LLVM type instead of deriving it again. (2026-09-06)
- THE OWNER'S DECISIONS OF 2026-12-14 (1.6.136), each a step to come until it is done (`RULES.md`'s Not done, its head):
  the program's own C++ functions take clang++'s Itanium names, `main` and `extern "C"` keeping their own; a type
  macro's C text is trusted for its elements -- a store into the instance's buffer a move, a read by value a move out,
  its drop dropping each element; a pointer whose roads hold new memory and a borrow or static storage has a state of
  its own, refused at a free and at its scope's end; `own(fn)` at an owner's declaration names its release, `static
  own(fclose) FILE *files[2];`; a macro file's C text may mark a parameter that its function reads before it replaces a
  field; ccllib's C keeps `push`, `pop` and `len`, and `push_back`, `pop_back` and `size` go; `v.push_back(3)` stays no
  call in C; an own pointer of static storage stays an own array of one element (1.6.126). DONE IN 1.6.137: a struct of
  the program that holds instances drops each member that has a drop, as a destructor does; an assignment of the
  program's code over an instance through a pointer, a member or an element drops the old value first; a global of an
  instance type is made before `main` and dropped after it. DONE IN 1.6.138: ccllib's C keeps `push`, `pop` and `len`
  alone; `own(fn)` names an owner's release; a macro file's C text marks a parameter `read_first`. DONE IN 1.6.139: a
  pointer whose roads hold new memory and a borrow or static storage has a state of its own. DONE IN 1.6.140, IN PART:
  the program's free functions, a namespace's functions and a class's methods take clang++'s Itanium names; constructors,
  destructors, operators, conversion functions, templates' instances, lambdas and local classes are still to come.
  DONE IN 1.6.141, IN PART: the C text of vector, deque, stack, queue, priority_queue and of the four maps' values is
  trusted for an element that owns; list, forward_list, array, span, optional, pair, tuple, variant, the smart
  pointers, any and every key are still to come. DONE IN 1.6.142, IN PART: list, forward_list, array, optional, pair,
  tuple and variant too, and a literal's elements move into their container; span, the smart pointers, any and every
  key are still to come. DONE IN 1.6.143, IN PART: unique_ptr, shared_ptr, weak_ptr, any and span too; every key, and a
  struct of the program that holds instances as an element, are still to come. DONE IN 1.6.144, IN PART: the keys of
  the ordered and unordered containers too; a struct of the program that holds instances as an element is still to come.
  DONE IN 1.6.145: a struct of the program that holds instances as an element too, with no copy, and the algorithms
  over elements that own read them in place or are refused by name; the decision is done. DONE IN 1.6.147, IN PART:
  constructors, destructors, operators and conversion functions take their Itanium names too; templates' instances,
  lambdas and local classes are still to come; and a struct of no tag and no typedef that holds instances has its drop.
  DONE IN 1.6.148, IN PART: templates' instances, hidden friends, local classes' and closures' members, a class's
  allocation functions, static data members and a namespace's objects take their Itanium names too, and an explicit
  instantiation makes its instances for the other units; the program's tables and a method's `volatile` are still to
  come. DONE IN 1.6.149, IN PART: the table of a class of one table and no virtual base takes `_ZTV` by the key function,
  a method's `volatile` is in its symbol, and a function over a template's instance takes its symbol; the tables of a
  class with a secondary table or a virtual base are still to come. DONE IN 1.6.150, IN PART: those tables are one group,
  `_ZTV`, as clang++'s are, and a static member function's address is its symbol; the VTT and the construction tables of
  a class with virtual bases by clang++'s names and layout are still to come. DONE IN 1.6.151, IN PART: the VTT, `_ZTT`,
  by the ABI's layout, and an override's thunks, `_ZThn` and `_ZTv`, in the unit that defines it; a covariant override's
  thunk, `_ZTc`, is still to come, and the construction tables stay each unit's own, as the ABI allows. DONE IN 1.6.152, IN
  PART: a covariant override's thunk, `_ZTc`, and two methods that differ by `volatile` alone are two overloads, chosen
  by the object; a closure of an inline function by clang++'s `UlvE_` is still to come. DONE IN 1.6.155: the closures and
  the static locals of a function that other units may hold are one definition in the program, `linkonce_odr` by clang++'s
  local names; the decisions of 2026-12-14 are all done.
- THE OWNER'S DECISION OF 2026-12-15 (1.6.153; `CCLLIB.md`'s open decision 2, its last part): a container of borrowed
  pointers -- `vector<const char *> v; push(v, name);` -- is a borrow of each source that it is given, as a local record
  has been since 1.6.127; it is refused where a source ends, is freed or is moved before the container's last use, and a
  string literal and a global always fit. DONE IN 1.6.153, for every module that takes an element that owns.
- THE OWNER'S DECISION OF 2026-12-17 (1.6.162; the second report of another program's author): the tree that the doors
  answer, and `-ast-dump`'s, carries the lines that `#line` gives, as clang's tree dump does, and the passes read the file's
  own lines. DONE IN 1.6.162.

### How the code is written

- A pattern is written once (owner's rule). Predicates of one shape are one predicate over a table or an argument:
  `ccl_binary//2` over `ccl_binop/2`, `ccl_unary_//3`, `ccl_cached/4`, `cpp_type_called/3`. The constant arithmetic
  is `ccl_const_eval/2`'s table alone, and `cpp_const_reduce/2` brings other forms to literals first. An `auto` result
  is found by ONE walk, `cpp_first_return_in/3`. (2026-09-06, 0.90, 0.104)
- A form that is not done is refused by name, never dropped. The desugaring calls `cpp_refuse(L, What)`, the lowering
  `ir_fail(What)`, and the check's last `ck_stmt` clause throws `not_lowered(F)` with `where(Fn, line(L))`. The
  diagnostic reads `not lowered yet: What`. (0.32)
- Every C++ form is desugared to the C that the check and the lowering take: `ccl_cpp_units/2`, run by
  `ccl_ir_units/2` before the check, the symbol table built again from its output. The lowering has C++ nodes only
  where C has no spelling: exceptions, coroutines, pointers to member. (0.33, 0.108)
- A name is looked up before it is given, at its arity AND at the DCG's: `N//K` is `N/(K+2)`. Else stray clauses fire
  on backtracking, with an error that names no line (`ccl_init_items//1` is `ccl_init_items/3`; `cpp_scalar_type/1`
  already existed). (0.93, 0.99)
- A predicate's helpers come after its last clause, never between its clauses: cocolog takes discontiguous clauses
  without a word. At 0.144, 124 predicates broke it, each a `discontiguous` line of `test/flow.expect`; 0.160 brought
  each one's clauses together at the place of its first, in their order, the comments directly above a clause with it (a
  mechanical move over the files' top-level terms: the same IR, byte for byte, for 82 C and 32 C++ fixtures), and none
  breaks it now: a NEW split is RED (`RULES.md`'s flow gate). A second DEFINITION of a name hides among such splits,
  joined to the first: `cpp_derives/2` until 0.112, and `cpp_thunk_params/4` and `cpp_param_types/2` until 0.141 -- the
  secondary-table thunks and the instance thunks each wrote their own `cpp_thunk_params/4`, the first answered every
  call, and each pair gave a second answer on backtracking, up to 2^n of them; each is written once now, the thunks'
  parameters named as the first one named them. The chart names such a pair `defined_twice` (a later place of the
  clauses repeats an earlier clause, or an earlier fact covers it) and every other split `discontiguous`. (0.103, 0.140,
  0.141, 0.144, 0.160)
- Base clauses are exclusive: they cut. Two that both match `[]` make `findall/3` answer twice, and a constructor is
  emitted twice (`cpp_keep_defaults/3`, `cpp_args_fit/2`, `cpp_args_no_clash/2`). (0.66, 0.69)
- A comment ends the LINE: `%` in a cocolog clause, `#` in sh. Never rewrite a line that has a comment in its middle;
  one such edit commented out `ccl_declare(N, T)`, and another (0.117) put a comment in the middle of the first line of
  `cpp_enum_unsettled/4`, so that its goals after the `%` were no part of the clause and it failed on every call --
  three attempts to cure the symptom, which a probe around the neighbour predicate made look like a success elsewhere,
  failed before the clause was read as the file had it. A regression that no change explains is a mis-edit until proved
  otherwise: READ THE CLAUSE FROM THE FILE before building a theory. (0.58, 0.90, 0.117)
- A step that adds a token kind extends the spell-back (`ccl_pp_spell_tok/4`, `pp_spell/2`), so that the text of
  `cicilang++ -E` still reads back. (0.93)

### How a change is made and proved

- Nothing is claimed before its GREEN line. A rule is a check in a gate; a milestone is a proof that runs. Run the gate
  that the change touches. (from the start)
- A step that changes a rule every program reaches (the call passes, the overload acceptance, the reference binding)
  runs a pool of 40 to 50 fixtures that it can reach before the chain: `test/cpp/run/NAME.cpp` built over a warm
  cache and compared with `NAME.expect`, three at a time, ten to thirty minutes. It found 0.117's variable clash in
  `ir_args_/5` an hour before the chain would have. It is a net, not a gate: it claims nothing. (0.117)
- The flow gate, `sh test/flow.sh`, runs over a group's edits before its chain (owner's rule, 1.6.185, below; until then
  every edit to the library was followed by it), two minutes (three while the desugaring's seventeen files
  were charted apart, 0.223 to 0.229), before anything longer runs: a call to a name that a rename left behind, a helper
  given a name already taken, a clause that a cut above it makes dead, a predicate in two files -- each named at its
  line, where the chain met it an hour later or never. A fixture that fails is asked `sh test/why.sh FILE` before any
  trace is written: it names the call that gave up. Since 1.6.12 the gate lints every Prolog file of the repository
  with cocolog's cocolint too, so an edit to a gate program, a lesson or a macro file is followed by it as well. (0.144,
  0.223, 0.230, 1.6.12)
- A step committed without its gates (on the owner's word), or before they finish, says so and claims nothing GREEN.
  The next commit carries the numbers. (0.91, 0.92, 0.110)
- A COST'S WORDS NAME WHAT WAS TIMED, AND THE TIMED RUN IS SEEN TO DO IT (0.289): the ccllib gate's line of a C build
  was the best of three builds of one file over a warm store, which serves the unit's kept IR, and thirteen tables and
  their sentences compared that rebuild with clang++'s whole build of the twin; five of nine sentences were wrong in
  their direction. A build is timed after a change of its file, a cache that can serve the timed run is off or is named
  in the words, and a number that looks too good is asked what it measured before it is written.
- A GUARD THAT NO BROKEN COPY'S CHECK CATCHES IS TAKEN OUT, OR A FIXTURE IS WRITTEN THAT CATCHES IT (1.6.172): thirteen
  of this step's copies were not caught at first. Ten of them broke guards that no program reaches, seven guards, which
  are gone -- two of them had kept the library's `std::array` out of a rule that takes it --; three got a case in a
  fixture; and two guards that had no copy at all got a file and a copy each. AND A RULE ABOUT NAMES IS PROBED BESIDE
  THE SAME NAME IN THE ENCLOSING SCOPE: `namespace n { int a = 1, b = 2; }` ran right in every probe until the file had
  its own `b`, and then the two were one object.
- A PROBE ASKS THE CLANG THAT THE GATES ASK (1.6.169): the box has `/usr/bin/clang`, clang 18, beside the gates' clang 23,
  which only the gates' environment puts first on the path. A probe in a shell without it showed twenty words of a rule of
  1.6.167 as wrong, by clang 18's answers, and the rule was right. A probe whose answer decides a rule says `clang
  --version` first, and a table's generator names the clang that it asked in the file that it writes.
- THE COMMAND'S DEFAULT IS `-O0`, AND THE COMPILE GATE BUILDS AT `-O1` (1.6.171): a function that walks a `va_list`
  parameter stopped with a segmentation fault at `-O0` on x86-64 in every version up to 1.6.170, and the gates were
  GREEN, since LLVM's other register allocator ran the code that the compile gate and the cross gate build. A rule about
  the code that the lowering writes is proved by a build with no `-O` flag too: the fixture is named in a driver check,
  or in the C++ gate's list of the C fixtures built as C++. AND A NET FINDS WHAT A FIXTURE OF THE RULE DOES NOT: a file
  that declares every form once and uses it once, held to clang's whole output (`test/symnet.sh`), found seven faults of
  the symbols that the pairs of 1.6.140 to 1.6.156, each written for its rule, had passed.
- A FINDING THAT ANOTHER PROGRAM'S AUTHOR REPORTS IS RUN FROM ITS REDUCTION, ITS CAUSE IS FOUND HERE, AND THE FORMS
  BESIDE IT ARE PROBED (0.290): of thirteen findings of a program of 25,000 lines, the cause that the report supposed
  was wrong for one (`<netdb.h>` was lost to a comment on a `#define` line, not to the feature macros) and too narrow
  for three (every `continue` in a `switch` in a loop; ten forms of a pointer read out of a slot into a local, and each
  store of one into a field; nine headers, not one, and two more forms of a header lost with no message, which the
  step's own note showed). A correction of the reported form alone leaves the others to the next report.
- Each form is cut down to a reduction of 10 to 40 lines. The reduction is built with clang or clang++ and with
  cicilang, and the outputs are compared line by line. Then it gets a fixture. (0.104, 0.108, 0.110)
- A RULE THAT A MODULE'S WORDS STATE IS PROVED AT A SIZE WHERE IT CAN BREAK, and the proof is tried against a text that
  breaks the rule: ccllib's tree said that a write to a key that is there ends no place, and its first cases, over trees
  of two entries, passed a text that ended the places wherever a full node stood on the way. The cases over 4000 entries
  and the walks of chance fail that text, and a copy of the tree broken on purpose fails the program of its rules. EACH
  RULE HAS A BROKEN TEXT OF ITS OWN: the hash table of 0.283 had three for its form and none for the calls that change
  nothing, whose cases stood under the table's limit and passed the fourth. (0.281, 0.283)
- A library module is taken at once, not function by function (owner's rule, 2026-09-13): its whole surface in one
  step, in as many fixtures as the memory cap needs. (0.78)
- A fixture goes into `test/cpp/run/` only once it has been seen to pass. The gate globs that directory, and an
  unverified fixture can hang it. (0.92)
- The gates' time is cut by parallelism, never by fewer fixtures: each fixture names what it proves (on the owner's
  request, "7 hours is ridiculous"). (0.105)
- The overload rules interact: a change to one is worth no more than the gate it passes. A rule that breaks a fixture
  is reverted, and tried again only when it is measured alone. (0.68, 0.69)
- `HISTORY.md` keeps each step's entry: what it did and found, its measurements, its gate numbers. `RULES.md` keeps only
  the rules that are true now, by topic, and `CLAUDE.md` the owner's rules, how the work is done and where things are; a
  step that changes a rule edits that rule in place. The two were one file until 0.204, a megabyte that every session
  read whole. (0.112, 0.204)

### Caps and guarded runs

- Every cocolog run has a memory cap AND a time cap, a small fixture included (owner's rule, "the one rule this
  repository does not bend"). The owner set 2800 MB for one run on the 16 GB Mac; the gates' pool sums all runs
  against 9000 MB and 14000 MB. (0.46, 0.71, 0.92, 0.105)
- A cap kills the whole process tree. cocolog is the command's grandchild, so a kill of the shell alone leaves it
  running. `timeout -s KILL` signals the process group it leads; `test/cpp.sh` uses `ccl_kill_tree`. A C++ build's
  processes for its cold headers (0.188, `RULES.md`'s driver topic) run in sessions of their own (cocolog's
  `proc_spawn/2`), out of the build's process group: a cap finds the tree by parent id and sums it (`ccl_kill_tree`,
  `ccl_xkill`, `ccl_cocolog_rss`), and each such process holds its own CPU time with `ulimit -t 1800`. (0.46, 0.93,
  0.188)
- The memory cap stays: a fixture too heavy for it is split, never the cap raised (owner's rule). Examples:
  `stdmapstring.cpp`, `stdmapstring2.cpp` and `stdmultimap.cpp`; `stdistream.cpp` and `stdistream2.cpp`;
  `stderaseif.cpp` and `stderaseifuset.cpp`. (0.78, 0.79, 0.99)
- One guarded run at a time. A watchdog sums every `cocolog ... query` on the box, and so does the pool
  (`ccl_cocolog_rss`), whose hard cap kills them all. A run beside a gate takes a cap of the sum, or watches its own
  process group and still counts against the gate. (0.46, 0.94, 0.108)
- A writer killed in the middle of a write can damage the store (`commit failed: the store refused it`). The store is
  a cache: `rm -rf ~/.cicilang/KB ~/.cicilang/KB.version` repairs it. (0.108)
- A background or pooled run reads `/dev/null`. cocolog's query loop reads its standard input: it waits on it, or eats
  the job lines queued behind it. (0.46, 0.106)
- A path in a query goal is single-quoted: a segment that starts with a digit is no atom
  (`cocolog: could not read the goal`). (0.46)
- Never edit a gate script while it runs: sh resumes at the old byte offset, which is now inside the new text. (0.105)
- A `case` inside `$(...)` in a gate script writes each pattern's leading parenthesis, `case $f in (*.cpp) ...`: a Mac's
  `/bin/sh` is bash 3.2, which closes the substitution at a bare pattern's `)` -- 15 of the driver gate's checks broke on the
  Mac's first job (1.6.158) --; bash 3.2 built from GNU's source checks a script that adds one. (1.6.160)
- sh has no local variables, so a helper that a pool job calls uses names that no job uses (`ccl_needs_met` uses
  `_nd_cond`, `_nd_f`, `_nd_r`). (0.107)

### Versions and rebuilds

- A change to `library/*.pl` needs no rebuild: the `.so` only wraps the library. A change to `module/cicilang.cicili`
  needs `sh module/build.sh`, and one to `module/ccl_llvm.cicili` needs `sh module/build-llvm.sh`. After a cocolog
  update, rebuild both: a `.so` reads the SDK's structs by their layout at build time. (from the start, 0.46, 0.108)
- Bump `ccl_reader_version/1` (`library/ccl_syntax.pl`) for every change to the grammar or to what a cached read holds:
  a unit in the store, a C++ summary, the AST beside it and its index (`cpp_index_name/2`, `ccl_flat_items/3`). Else
  the cache serves the old read, maybe a partial one, silently; reader check `k16` catches a grammar change.
  (0.71, 0.93)
- Bump `ccl_lowering_version/1` (`library/ccl_ir.pl`) for every change, however small, to what the check or the
  lowering emits. `dr_ir/3` serves any stored IR whose signature matches, and the signature folds this version.
  (0.103)
- A bump puts its number, its step's version and its reason at the head of the version fact's comment. (0.82, 0.89)
- A FILE THAT A KEPT BUILD CAME FROM IS IN ITS KEY, OR THE KEPT BUILD IS SERVED AFTER THE FILE CHANGED: the store's
  units, the IR beside them and a C++ file's kept IR name each file by its time. A file that reaches a build by a new
  road -- a macro file's directive, 0.282 -- joins the key in the step that opens the road. A probe after a change of a
  library file runs over a fresh HOME, or with the caches off: a warm HOME answers with what it kept. (0.282)
- THE NEIGHBOURS' COMMITS ARE PINNED in `test/toolchain.pins` (0.223), with the embedded LLVM's version and the libc++
  trees: a pin moves with its neighbour, on the owner's word, in the step that runs the chain over it. `sh
  test/toolchain.sh` reports a checkout off its pin, and the CI job (`.github/workflows/gates.yml`, `test/ci.sh`) clones
  the pins. (0.223)
- COCOLOG IS TAKEN AT ITS LATEST MASTER EVERY TIME (owner's rule, 0.259: "Use latest cocolog everytime"): a step pulls
  cocolog's master, builds it, its schema and its modules and this repository's two modules over it, reads what its new
  commits change, and runs the chain over it; its pin, and ZiguratIP's where cocolog's build takes a new one, moves in
  the step's commit. A master that moves while a step runs is taken before the step's chain. (0.259)
- The store's stamp `KB.version` is `Reader.Lowering`; a change of either starts the store afresh (`kb_prepare` in
  `bin/cicilang`, its twin `ccl_kb_prepare` in `test/config.sh`). A reader bump also makes every C++ summary cold.
  (M4, 0.105)

### Commits

- EVERY FINISHED STEP IS COMMITTED AND PUSHED, then the next begins (owner's rule, 0.260: "Commit and push after every
  task finished, continue"): a step whose chain is GREEN, with its docs. Until 0.259 a commit waited for the owner's
  word. (from the start, 0.260)
- A STEP'S COMMIT HOLDS ITS DOCS, OR IT IS REFUSED: the commands of a commit stop one another (`&&`, never `;`), and
  before `git commit` the step checks that `HISTORY.md` has the version's row and entry, that this file and the module
  name the version, and that each doc that the step names did change; after the push it compares the remote's head with
  the commit. The commit of 0.278 went out without its docs: the script that writes them stopped at a text that it did
  not find, and the shell went on to commit and push. 0.279 carried them. (0.279)
- Every commit raises the version (owner's rule): the string in `ccl_p_version` (`module/cicilang.cicili`) is
  MAJOR.MINOR.PATCH, and each commit raises the patch by one (owner's rule, 1.1.0: "Set major version to 1 because
  Ambitious uses cicilang, minor version to 1 because ccllib implementation and raise patch for every change"). Until
  0.310 it was `0.N`, one more than the last commit's. Rebuild after it, because the `.so` carries it; `bin/cicilang
  --version` shows it. (from the start, 1.1.0)
- The title is the version and the step's title, `1.1.P: ` (`0.N: ` until 0.310). Every commit ends with

      Co-Authored-By: Claude Opus 5 (1M context) <noreply@anthropic.com>
      Claude-Session: https://claude.ai/code/session_01FUuQ3oBiKs3XpXAEHLCL1F

  and the push is `git push git@github.com:saman-pasha/cicilang.git main:main`; a session given another branch pushes
  there. (from the start, 0.101)
- THE CI DOES NOT RUN AFTER EACH CHANGE, NOR AT NIGHT (owner's rules, 0.271: "Do not run github CI after each change",
  then "disable nightly run"): a push starts no job and no night does -- `.github/workflows/gates.yml` has no `push` and
  no `schedule` event -- and no step starts one by hand but the mac job (below). The smoke job runs on a pull request and
  on request, the full job and the C++ job on request. The proof of the work is the chain on this box. From 0.223 to 0.270 each push ran the
  smoke job on three machines and each night the full job and the C++ job, and each step's entry recorded its runs.
  (0.271)
- THE MAC'S TESTS RUN ON THE CI, IN A JOB OF THEIR OWN (owner's rule, 1.6.158: "For Mac tests use github CI specific for
  these tests"): a test that a Mac alone proves is a check of the Mac's gate, `test/mac.sh`, or of a gate's Mac part, and
  the CI's `mac` job runs them on Apple silicon (`test/ci.sh mac`: the reader, compile, driver and objects gates, the
  proof, then the Mac's gate). A step that changes a Mac's rule starts the job by hand on its pushed commit (`gh api -X
  POST repos/saman-pasha/cicilang/actions/workflows/gates.yml/dispatches -f ref=main -f 'inputs[job]=mac'`), and the run's
  verdict is that step's entry's or the next one's. The Intel Mac is not in it: its setup stops where Homebrew's LLVM 23
  has no Intel bottle. (1.6.158) THE MAC JOB IS NOT RUN FROM SCRATCH FOR A STEP'S CHECKS (owner's rule, 1.6.184: "don't run the
  mac job gates from scratch, it took 2 to 3 hr"): a step that mends a Mac's failures or changes a Mac's rule dispatches the job
  with the input `only`, the driver checks that failed and those that the step adds or changes, `-f 'inputs[only]=WORD|WORD'`;
  the job then runs the driver gate's named checks alone after its setup (`DRIVER_ONLY`, `RULES.md`'s gates topic). (1.6.184)
- THE GATES RUN WHEN THE TASK IS FINISHED (owner's rule, 0.271: "just try to finish ccllib task then gates"): the steps
  of the ccllib task are each committed and pushed with their probes, their nets and the flow gate, each saying that
  its chain did not run and claiming nothing GREEN but those; the chain runs over the finished task, and its commit
  carries the numbers. (0.271)
- THE GATES, THE CHAINS, THE FLOW GATE AND THE BROKEN COPIES RUN ONCE, OVER A GROUP OF MORE THAN TEN ITEMS (owner's rule,
  1.6.185: "You waste the time by running gates and chains after each change, do gates or chains just after over 10 or a
  group of tasks"): between the items of a group a step runs probes of single files against clang alone -- no gate, no
  driver check by its title, no net --, and the group's edits are proved together by the flow gate, the broken copies and
  the chain, in that order, before its commit. A fault that the chain finds is mended and only that gate runs again.
  (1.6.185)
- Never commit build output or scratch: `library/*.so`, `module/*.c` (but `module/bidrt.c`, a source: `.gitignore`
  excepts it, 0.138), `module/*.o`, `module/sdk.cicili`, `module/ccl_uninames.h`, `module/ccl_xid.h`, `proof/forty2`,
  `proof/*.o`, `KB/`, `*.log` (`.gitignore`). A PROBE WRITES ITS OUTPUT OUTSIDE THE TREE: `git add -A` takes every file
  that `.gitignore` does not name, and 1.6.170's commit took `test/c/c.cl` and `test/c/c.tr`, a probe's two outputs in
  the tree's `test/c`; 1.6.171 removes them, and the step's commit refuses a new file whose extension no file of the
  repository has; the test SDKs' `SDKSettings.json`, under `test/c/sdk`, are the one name that it takes. (from the
  start, 0.103, 0.221, 1.6.171, 1.6.173)

## Where things are

```
CLAUDE.md                   this file: the owner's rules, how the work is done, where things are
RULES.md                    the rules of the code as they stand, by topic
HISTORY.md                  the record of every step, verbatim, up to 0.111, and the entries from 0.112 on
README.md                   what cicilang is and what runs: the commands, the four predicates, the additions, ccllib
                            (1.1.1), C++
DESIGN.md                   the architecture, the neighbours' roles, the milestones M0 to M6
CCLLIB.md                   the plan of ccllib, the standard library of cicilang's C as cocolog macros (0.260)
.gitignore                  the build output and the scratch that are never committed
.github/workflows/gates.yml the CI jobs: test/ci.sh's smoke on each pull request and on request, on Ubuntu 24.04, an
                            Intel Mac (macOS 26, 0.224) and Apple silicon (macOS 15, 0.246); on request its full job
                            on Linux and its C++ job on the Intel Mac (0.246), and its mac job on Apple silicon, the
                            Mac's tests (1.6.158), or the driver checks that its input `only' names (1.6.184); no job
                            on a push or at night (0.271)

bin/cicilang                the command: clang's arguments, one cocolog run of ccl_drive/2 over ~/.cicilang/KB
bin/cicilang++              cicilang for C++: CICILANG_LANG=cpp, --no-kb (in memory), every input C++, linked by c++

module/cicilang.cicili      library(cicilang), in Cicili. The C side: ccl_version/1, ccl_cocolog_version/1, the
                            native lexer ccl_lex_native/6, ccl_host_arch/1, ccl_host_os/1, ccl_uname_code. The
                            Prolog half: the four cicilang_ doors and the objects layer
module/ccl_llvm.cicili      library(ccl_llvm), the embedded LLVM over llvm-c: ccl_llvm_version/1, ccl_llvm_triple/1,
                            ccl_llvm_host_cpu/1, ccl_llvm_host_features/1 (1.6.165), ccl_llvm_check/2, ccl_llvm_compile/3
                            (parse, verify, target, the tuning CPU, passes, object)
module/build.sh             writes ccl_uninames.h and ccl_xid.h, transpiles cicilang.cicili, compiles
                            library/cicilang.so
module/build-llvm.sh        transpiles ccl_llvm.cicili, compiles library/ccl_llvm.so against LLVM's C API
module/gen-uninames.pl      writes library/ccl_uninames.pl from Perl's Unicode::UCD
module/gen-xid.pl           writes library/ccl_xid.pl: an identifier's characters past ASCII by the level and the white
                            space past ASCII (Perl's Unicode::UCD, the Annex D lists), as clang 18 and 21 take them
module/gen-wgroups.sh       writes library/ccl_wgroups.pl: clang's warning groups and their kinds, from LLVM's diagtool
                            tree (1.6.119, 1.6.120)
module/gen-cpus.sh          writes library/ccl_cpus.pl: the CPU names that clang takes, from clang's own lists (1.6.126)
module/gen-cpumacros.sh     writes library/ccl_cpumacros.pl: the macros that each CPU flag predefines, from clang's -E -dM
                            (1.6.161)
module/gen-cpuflags.sh      writes library/ccl_cpuflags.pl: each x86-64 feature flag's and each aarch64 extension's features
                            and the macros that it changes, from clang's -### and -E -dM (1.6.164), and what clang says of
                            each x86-64 flag on an aarch64 target (1.6.166)
module/gen-libattrs.sh      writes library/ccl_libattrs.pl: the C library's functions that clang's library builtins mark const or
                            pure, from clang's own warnings over the box's library names (1.6.166)
module/gen-attrs.pl         writes library/ccl_attrs.pl: clang's attribute spellings in its own order, read out of
                            libclang-cpp.so, what clang knows and may suggest in each syntax and scope, and its words of a
                            file's object and of a function in seven forms of each, from clang's own answers in C and C++
                            for two machines (1.6.167); and of eight subjects more, of each form of an attribute's
                            arguments, of two attributes on one declaration, the names that GCC knows and when each word
                            is said, each line asked again after one that clang dies on (1.6.169)
module/gen-cpuexts.sh       writes library/ccl_cpuexts.pl: each aarch64 CPU's architecture and the extensions whose macros
                            over the CPU are not the architecture's, from clang's -### and -E -dM (1.6.165)
module/gen-predeforder.pl   writes library/ccl_predeforder.pl: the order of clang's predefined macros in its <built-in> buffer,
                            one order a machine that holds the sets of clang's -E -dD under 11,186 targets, levels and flags
                            (1.6.179), aarch64's again under -rtlib=compiler-rt (1.6.183)
module/gen-hasbi.pl         writes library/ccl_hasbi.pl: the names for which clang's `__has_builtin' is 1 and its keywords, by the
                            language, its level, its mode and the machine, from clang's own answers (1.6.286)
module/gen-tbuiltins.pl     writes library/ccl_ia32.pl, ccl_ia32x.pl and ccl_neon.pl: the LLVM IR that clang writes for
                            each builtin of x86-64 and of aarch64, for every value of its constant arguments (1.6.214)
module/gen-flags.pl         writes library/ccl_flags.pl: the names of clang's driver's flags and their forms, from its
                            completion, its own table in libclang-cpp.so and -### (1.6.214, 1.6.218)
module/gen-armdeps.pl       writes library/ccl_armdeps.pl: what noEXT takes away of each aarch64 extension, from clang's
                            own answers to each pair (1.6.214)
module/bidrt.c              the compiler's decimal runtime, in C: every routine the lowering calls (0.137, 0.243)
module/gen-bidrt.sh, gen-bidrt.pl
                            compile bidrt.c with cicilang and write library/ccl_bidrt.pl
module/cicilang.c, ccl_llvm.c, ccl_uninames.h, ccl_xid.h, sdk.cicili
                            made by the builds, never committed (sdk.cicili links to cocolog's lib/sdk.cicili)

library/ccl_syntax.pl       the DCG lexer (the specification and the fallback), the parser, the symbol table kept
                            while parsing, ccl_reader_version/1
library/ccl_alike.pl        forms that the language says by others, written as those before the words are parsed; off since 1.6.211
library/ccl_recover.pl      a build that goes on after an error (1.6.196): where the read starts again, each error in its
                            place; it acts after a first error alone
library/ccl_pp.pl           the preprocessor in cocolog: directives, macros, built-ins; pp_predef/3 facts at its end
library/ccl_pragma.pl       the words of a pragma that is not well formed, and what clang's own pragmas say (1.6.218)
library/ccl_include.pl      #include: the inclusion path, the nested read, .pl macro files, #cocolog blocks, the
                            cycle guard, the KB cache, the header macro tables, the C++ summaries and their AST files
library/ccl_infer.pl        ccl_type_of/2, type resolution, sizes and layout, ccl_const_eval/2, the answer caches
library/ccl_format.pl       the global macros format, print, println and clone
library/ccl_cpp.pl          the C++ desugaring to C, ccl_cpp_units/2, run before the check: the units,
                            the registries, the walk of the items; and its nineteen parts (0.223, 1.6.295, 1.6.299), each one or two
                            regions of the one file it was, its rules in their order, a predicate whole in one part:
  ccl_cpp_namespace.pl        the program's namespaces, and the library's keyed names, its index, the cross-read names
  ccl_cpp_mangle.pl           the Itanium mangler
  ccl_cpp_library.pl          the library's functions and classes, what the shipped library defines, lazy instances
  ccl_cpp_class.pl            a class's registration: nested classes, friends, access, the special members
  ccl_cpp_layout.pl           a class's layout: bases and virtual bases, the slots and the tables
  ccl_cpp_overload.pl         a call's candidates and their ranking, a member's name and default arguments
  ccl_cpp_ics.pl              the implicit conversion sequences of a call's arguments, their comparison and the best function
                              of a set, for the program's calls (1.6.295)
  ccl_cpp_lookup.pl           the functions that a name finds from its own place: nested, inline and unnamed namespaces,
                              using-declarations and -directives, hidden friends, clang's correction of a name (1.6.299)
  ccl_cpp_virtual.pl          the tables and RTTI: overriders, dynamic_cast, the VTT, thunks, vbase offsets
  ccl_cpp_init.pl             the initialization of globals, static members, bases and members
  ccl_cpp_stmt.pl             statements and temporaries, coroutines, exceptions, local initialization
  ccl_cpp_expr.pl             expressions (cpp_expr/3), calls and ADL, CTAD, new and delete, the allocation functions
  ccl_cpp_eval.pl             the constant evaluator
  ccl_cpp_template.pl         templates instantiated on use, instances, specializations, partial ordering
  ccl_cpp_deduce.pl           deduction and substitution, a candidate's checks, the ranking of conversions
  ccl_cpp_traits.pl           the compiler's traits
  ccl_cpp_lambda.pl           lambdas
  ccl_cpp_concept.pl          concepts and the function's own name (__func__, std::source_location)
library/ccl_check.pl        the safe part: owners, moves, borrows, ties, loose pointers, own arrays
library/ccl_ir.pl           the lowering to LLVM IR text, ccl_ir_units/2; ccl_lowering_version/1
library/ccl_tbuiltin.pl     the machine's builtins by a table (1.6.214): a row's prototype, features, constants and IR,
                            for the lowering; the tables are ccl_ia32.pl, ccl_ia32x.pl and ccl_neon.pl
library/ccl_mv.pl           a function of several versions (1.6.214): target, target_clones and target_version as
                            functions of their own with a resolver and an ifunc
library/ccl_blocks.pl       clang's blocks (1.6.214), under -fblocks and on Apple's targets: a literal a record with its
                            function
library/ccl_san.pl          -fsanitize=undefined and its kin (1.6.214): each check a condition, a branch and a call of
                            clang's runtime in the IR
library/ccl_wextra.pl       the warnings that clang keeps off until a flag asks (1.6.214): -Wall, -Wextra, -Wshadow,
                            -Wconversion and their kin, C's and C++'s
library/ccl_build.pl        ccl_compile/3 through the embedded LLVM, ccl_link/3 through cc or c++
library/ccl_driver.pl       ccl_drive/2: the command's steps, the diagnostics in clang's shape, the IR cache dr_ir/3
library/ccl_fflags.pl       the -f and -m flags that change what is built (1.6.214): each flag's settings, its macros,
                            and the flags that are refused by name; loaded at a run's first such flag
library/ccl_bidrt.pl        the decimal runtime as IR text, generated from module/bidrt.c
library/ccl_uninames.pl     the \N{NAME} table, generated: Unicode 15.0.0's names and aliases, loaded on the first \N{
library/ccl_xid.pl          an identifier's characters past ASCII by the language and its level, and the white space
                            past ASCII, generated (0.221): ccl_xid(Set, Lo, Hi), loaded on the first character past
                            ASCII
library/ccl_wgroups.pl      clang's warning groups, generated (1.6.119): ccl_wparent(Group, Parent), and each group's
                            kind, ccl_wgroup(Group, Kind) (1.6.120), loaded at a run's first -W flag
library/ccl_cpus.pl         clang 23's CPU names, generated (1.6.126): ccl_cpu(Arch, Flag, Name) for x86-64's -march= and
                            -mtune= and aarch64's -mcpu=, loaded at a run's first CPU flag
library/ccl_cpumacros.pl    clang 23's macros of each CPU, generated (1.6.161): ccl_cpu_mname(Arch, Name) and
                            ccl_cpu_macro(Arch, Kind, Cpu, Name, Body), loaded where a build names a CPU
library/ccl_cpuflags.pl     clang 23's feature flags and extensions, generated (1.6.164): ccl_cpu_flag(x86_64, Flag, Features),
                            ccl_cpu_flag_macro(x86_64, Flag, Name, Body), ccl_arm_ext(Arch, Ext, Features) and
                            ccl_arm_ext_macro(Arch, Ext, Name, Body), loaded at a run's first such flag
library/ccl_libattrs.pl     clang 23's library builtins that are const or pure, generated (1.6.166): ccl_lib_fattr(Name, Kind,
                            When, Type), loaded at a unit's first call thrown away of a function that no declaration marks
library/ccl_attrs.pl        clang 23's attribute names, generated (1.6.167): ccl_attr_name_row(I, Ns), sixty a row,
                            ccl_attr_scopes(Ss), ccl_attr_known(Name, Key, Lang, Arch), ccl_attr_has/4, ccl_attr_ignored/3 and
                            ccl_attr_on(Name, Subject, Lang, Arch, Words), loaded at a file's first attribute; and
                            ccl_attr_ignored_but/4, ccl_attr_gcc/3, ccl_attr_msg/5, ccl_attr_args(Name, Subject, Forms,
                            Lang, Arch, Ids), ccl_attr_mode/6 and ccl_attr_pair/6 (1.6.169)
library/ccl_cpuexts.pl      clang 23's extensions after -mcpu=CPU+, generated (1.6.165): ccl_arm_cpu_arch(Cpu, Arch),
                            ccl_arm_cpu_ext(Cpu, Ext) and ccl_arm_cpu_ext_macro(Cpu, Ext, Name, Body), loaded at a run's first
                            such flag
library/ccl_predeforder.pl  clang 23's predefined macros in the order of its <built-in> buffer, generated (1.6.179):
                            ccl_predef_rank(Arch, Name, Rank) and ccl_predef_blank(Arch, Rank), loaded at a #define of a
                            predefined name and at a note of one
library/ccl_hasbi.pl        clang 23's builtins' names and its keywords, generated (1.6.286): ccl_hb(Name, Lang, Min, Gnu, Arch)
                            and ccl_kwd/5, loaded at the program's first `__has_builtin' or `__is_identifier'
library/ccl_flags.pl        clang 23's flags, generated (1.6.214): ccl_clang_flag(Name, Forms) and
                            ccl_flag_not_for(Name, Systems), loaded at a run's first flag that the driver's own table
                            names not
library/ccl_armdeps.pl      the extensions that noEXT takes away on aarch64, generated (1.6.214): ccl_arm_deps(Ext,
                            Exts)
library/ccl_ia32.pl         clang 23's x86-64 builtins, SSE to AVX2 and their kin, generated (1.6.214): ccl_ia32(Name,
                            Result, Parameters, Features, Constants, Bodies), a body's lines LLVM IR; loaded at a run's
                            first name of it
library/ccl_ia32x.pl        the 512 bit and the masked builtins of x86-64, the same rows (1.6.214)
library/ccl_neon.pl         clang 23's aarch64 builtins, NEON's and __builtin_arm_*, the same rows (1.6.214)
library/ccllib/             ccllib, the standard library of cicilang's C (CCLLIB.md): a macro file a C++ header,
                            found by #include <NAME.pl>, and NAME.pl.h, the C declarations that its text calls
  vector.pl, vector.pl.h      std::vector (0.274): the type and its drop, and each function made at its first call
  array.pl, array.pl.h        std::array (0.275): a struct of one C array, a value with no heap and no drop
  deque.pl, deque.pl.h        std::deque (0.276): a ring, each end in constant time
  list.pl, list.pl.h          std::list (0.277): an arena of nodes; a place is a node's number, and it stays
  forward_list.pl, forward_list.pl.h
                              std::forward_list (0.278): the list's arena with one link a node
  stack.pl, stack.pl.h        std::stack (0.280): a buffer, its top at the end
  queue.pl, queue.pl.h        std::queue, a ring, and std::priority_queue, a heap, whose comparison is a function's
                              name after the element's type (0.280)
  set.pl, set.pl.h            std::set and std::multiset (0.281)
  map.pl, map.pl.h            std::map and std::multimap (0.281)
  tree.pl                     the B-tree of the four, its nodes in one own buffer (0.281): set.pl and map.pl load it
                              by a directive, and no program includes it; a place ends where the tree takes a new
                              entry or loses one
  unordered_set.pl, unordered_set.pl.h
                              std::unordered_set and std::unordered_multiset (0.283)
  unordered_map.pl, unordered_map.pl.h
                              std::unordered_map and std::unordered_multimap (0.283)
  table.pl                    the hash table of the four, its slots in one own buffer (0.283): the two modules load
                              it by a directive, and no program includes it; a place ends as a tree's does, and at
                              rehash and reserve
  bitset.pl, bitset.pl.h      std::bitset (0.286): a struct of words of 64 bits, a value with no heap and no drop;
                              the bits of its last word past the count are zero
  basic_string.pl, basic_string.pl.h
                              std::basic_string<char> (0.291): an own pointer, a count, and sixteen bytes that hold the
                              capacity or a string of fifteen characters; its C header reads the numbers of a text
  string.pl, string.pl.h      std::string (0.291): basic_string<char> by that name, npos, and to_string, a macro by its
                              argument's type
  basic_string_view.pl, basic_string_view.pl.h
                              std::basic_string_view<char> (0.295): the first character and the count, a borrow of
                              what it sees; the fact view_basic_string_view names it a view's
  string_view.pl, string_view.pl.h
                              std::string_view (0.295): basic_string_view<char> by that name, and npos; the type macro
                              stands in a file of its own, which this file's header includes
  reverse_iterator.pl         std::reverse_iterator (1.6.214), which the containers' rbegin and rend give; a module
                              loads it by its C header, and no program includes it
  span.pl, span.pl.h          std::span (0.295): the first element and the count, a view; made of a C array by its
                              type's count, of a vector, of an array, of a pointer and a count by braces
  optional.pl, optional.pl.h  std::optional (0.300): the value and a byte that says that it is there, a value with
                              no heap and no drop; nullopt, of the type nullopt_t, in its C header
  pair.pl                     std::pair (0.301): a struct of first and second, a value with no heap and no drop;
                              no C header, since its text calls nothing that one declares
  tuple.pl                    std::tuple (0.305): a struct of its elements _0, _1 ..., a value with no heap and no
                              drop; get<I> and get<T>, the reader's typed call by name, give an element's place
  variant.pl, variant.pl.h    std::variant and std::visit (0.308): a union of the alternatives and the index of the
                              one that it holds, a value with no heap and no drop; visit<f>(v) calls the program's
                              f_<word> by the alternative; monostate in its C header
  memory.pl, memory.pl.h      std::unique_ptr (0.309): one own pointer and a drop; make_unique<T>(x) by the reader's
                              maker by name, *p and p->m by its pointer's type macro; std::shared_ptr (1.1.3): one own
                              slot number into a pool of 4096 blocks, a count, clone as a copy; weak_ptr<T> (1.1.5):
                              lock, expired, use_count, reset, swap, clone, born from a shared handle; the pool and
                              its lock the program's, linkonce, every count under the lock (1.6.5)
  functional.pl               the function objects as macros (1.1.4): less, greater, plus, hash and the rest, and a
                              name that orders a set where C++ writes a type
  any.pl, any.pl.h            std::any (1.1.5) as `any<>`: a copy of a value with its type's number, any_cast<T>(a),
                              has_value, reset, swap, clone; a pointer or an array is refused
  algorithm.pl, algorithm.pl.h
                              the algorithms and the ranges views as loops (1.2.0): sort, sort_by, reverse, count,
                              find, lower_bound, for_each, filter, take, drop and the rest, over vector, array,
                              deque, span, basic_string and a read-only view
  numeric.pl, numeric.pl.h    the numeric folds and scans (1.2.0): accumulate, inner_product, iota, partial_sum,
                              adjacent_difference, gcd, lcm, midpoint
  limits.pl, limits.pl.h      std::numeric_limits as `numeric_limits<T>` (1.2.0), its C limits carried by functions
                              in the header because C text is not preprocessed; a bool's are C++'s (1.6.4)
  complex.pl, complex.pl.h    std::complex as a value struct (1.2.0): real, imag, abs, arg, norm, conj, exp, log,
                              sqrt, pow, sin, cos, tan, and the operators; a product and a quotient by C's _Complex,
                              each other function by libc++'s formula (1.6.4)
  random.pl, random.pl.h      std::mt19937 as `mt19937<>` (1.2.0), the standard Mersenne Twister, and uniform_int,
                              uniform_real, bernoulli and shuffle, each by libc++'s algorithm, the seed 5489 where
                              the program gives none (1.6.4)
  ratio.pl, ratio.pl.h        std::ratio as `ratio<N, D>` and its four operations (1.2.0), reduced, with num and den;
                              each operation an instance of its own name, by libc++'s formulas and their checks, num
                              and den a long long (1.6.4)
  chrono.pl, chrono.pl.h      nanosecond durations and the monotonic clock (1.2.0): nanos_of, millis_of,
                              seconds_of, now_nanos, now_millis, sleep_for_millis
  iostream.pl, iostream.pl.h  std::cout, std::cin and std::cerr over C's stdio (1.3.0); endl and ends, values of types
                              of their own, are the stream headers' (1.6.3)
  ostream.pl, ostream.pl.h    std::ostream (1.3.0): the integer bases, the floating formats, boolalpha, the width
                              and the fill, the manipulators as functions of the stream; the operator functions
                              are `_write_<word>` (1.3.1), each giving the stream, so that `<<` chains (1.6.3)
  istream.pl, istream.pl.h    std::istream (1.3.0): cin >> x, get, getline, read, eof; the operator functions are
                              `_read_<word>` (1.3.1), each giving the stream, or a null pointer where it found no
                              value (1.6.3)
  fstream.pl, fstream.pl.h    std::fstream (1.3.0): open, close, is_open, and both directions; ofstream and
                              ifstream are its names
  stringstream.pl, stringstream.pl.h
                              std::stringstream as stringstream<> (1.3.0): a buffer of its own, str, clear, rewind
  iomanip.pl, iomanip.pl.h    C++'s manipulators as functions of the stream (1.3.0): setw(cout, 6), setfill,
                              setprecision, hex, fixed, boolalpha and the rest
  iostream_impl.pl            the texts the four stream modules share (1.3.0); a module loads it by a directive
  charconv.pl, charconv.pl.h  std::charconv (1.4.0): to_chars and from_chars for integers and floating numbers,
                              with bases and chars_format; a result holds pos, the offset, where C++ holds ptr; the
                              shortest texts, the form of a precision and the formats' patterns (1.6.4)
  atomic.pl, atomic.pl.h      std::atomic<T> and std::atomic_flag over clang's atomic builtins (1.5.0): load, store,
                              exchange, fetch_add and the rest, compare_exchange_strong, all seq_cst
  mutex.pl, mutex.pl.h        std::mutex, lock_guard, unique_lock, barrier and latch over POSIX's pthreads (1.6.0):
                              each initialized at its first use by one thread (1.6.5), a guard born from a
                              mutex's address
  ccllib.pl                   what two modules need, written once (0.275): a module loads it by a directive, and no
                              program includes it; the refusal of an element with a pointer, the lists' sort (0.277),
                              the lines of a text by their conditions (0.283), an index in a function's name
                              (0.305)
library/cicilang.so, ccl_llvm.so
                            built by the two module scripts, never committed
library/include/            the compiler's own freestanding headers: each COCOLOG_LIBRARY directory's include/, after
                            libc++'s in C++, ahead of the C library's; guards _CICILANG_<NAME>_H, stdatomic.h's
                            __CCL_STDATOMIC_H
  complex.h                   the C library's, then I, CMPLX, CMPLXF, CMPLXL over __builtin_complex
  float.h                     the floating limits from the predefined macros; FLT_ROUNDS the current direction; C23's
                              signaling NaNs, normalized maxima and IEC 60559 marks
  iso646.h, stdalign.h, stdbool.h, stdnoreturn.h
                              the small C headers
  limits.h                    the limits from the predefined macros, then the C library's through #include_next
  stdarg.h                    va_list and va_* over __builtin_va_*; answers glibc's __need___va_list
  stdatomic.h                 C11 7.17 over the __c11_atomic_* builtins: atomic_* types, memory_order, atomic_flag
  stdbit.h                    C23's bit utilities over the bit builtins, the generic forms by _Generic
  stdckdint.h                 C23's ckd_add, ckd_sub, ckd_mul over the overflow builtins
  stddef.h                    size_t, ptrdiff_t, NULL (C++'s `__null`, as clang's, 1.6.68), offsetof; nullptr_t and
                              unreachable() at C23 only
  tgmath.h                    C17 7.25's type-generic macros over <math.h> and <complex.h>, by _Generic (0.194)

test/config.sh              sourced by every gate: the neighbours, this library first on COCOLOG_LIBRARY, the store; on a
                            Mac, SDKROOT by xcrun, the one SDK of clang and the compiler (1.6.170)
test/toolchain.sh, toolchain.pins
                            the toolchain check, first in the chain: each tool's version beside the pins (0.223)
test/ci.sh                  the CI jobs' steps, on Linux or a Mac: the neighbours cloned at the pins and built, the
                            modules, the gates; the mac job's named driver checks under CI_ONLY (1.6.184)
test/gates.sh               every gate in one chain
test/parlib.sh              the memory-gated pool: ccl_pool, ccl_cocolog_rss, ccl_lpt_order, ccl_time_record,
                            ccl_pool_said (0.249); ccl_xcapped and ccl_xkill, one build under a time cap and a
                            memory cap, the cross gate's and the Mac's (1.6.158)
test/flow.pl, flow.sh       the flow gate: every library file charted by cocolog's library(flow/chart), nothing run,
                            a chart's stack 2 GB (1.6.13); every Prolog file of the repository linted by cocolog's
                            cocolint, one run (1.6.12)
test/flow.expect            the findings the flow gate holds the library to, a key a line
test/why.pl, why.sh         where a build gave up: the build run under library(flow/debug), the failed call named
test/prof.pl, prof.sh       where a build's steps and time go: windows along its run, by library(flow/debug)
test/reads.pl, reads.sh     how each header of a file was read (1.6.166): raw or preprocessed, whole or partial, and what it
                            declares; a tool, and the Mac's gate's keep for a C fixture that failed
test/reader.pl, reader.sh   the reader's gate
test/compile.pl, compile.sh the compiler's gate
test/driver.sh              the command's gate
test/lists.sh               the lists' gate (1.6.196): each line of test/c/GROUP/AREA/LIST, a program held to clang's own
                            words, exit status and output, or to its .expect where clang cannot judge
test/abisig.awk             an IR text's calling conventions, a line a function, for the driver gate (0.244)
test/symnet.sh              the Itanium symbols that a compiler's IR of each file defines or declares, a line a file
                            (1.6.171): the driver gate runs it with cicilang++ over test/cpp/symnet_*.cpp and holds the
                            lines to test/cpp/symnet.syms, which the script wrote with clang++
test/cclhdrs.awk            each definition of ccllib's C headers and its guard, for the ccllib gate (1.6.7)
test/moves.sh               a record's copies and fills, their alignments, sizes and volatile marks, beside clang's on three targets: a gate
                            (1.6.218)
test/grow.sh                the growth check, a gate (1.6.218): each form of a file built at N and at 4N lines, its processor time held to
                            the file's length and not to its square
test/objects.sh             the objects layer's gate
test/cross.sh               another machine's gate: every C run fixture and the ABI on aarch64 Linux, under qemu
test/mac.sh                 the Mac's gate (1.6.158): test/cpp/abi.list's C++ fixtures and test/cpp/link's twelve ABI
                            pairs, built natively by cicilang++ and by clang++ and compared, then the C library of the
                            Mac (1.6.160): each SDK header that clang reads, read by cicilang, and the macros of -E -dM
                            held to clang's; the CI's mac job runs it on Apple silicon, and it SKIPs off a Mac
                            (MAC_ON_ANY=1 runs it anywhere); with MAC_KEEP, the CI's logs, it keeps what a failure needs
                            to be reproduced on a box with no Mac: each comparison's every line, a failed C++ build's
                            clang++ -E text and IR, and each C fixture that the compile gate failed, its two -E texts and
                            its build's every line (1.6.161), each text's words apart and both links' commands (1.6.163),
                            clang's reference build, both objects' undefined and weak symbols and the headers' reads (1.6.166);
                            clang's -E -dD text of the C library's headers that the driver gate's checks include (1.6.170);
                            a failed C++ pair's IR, symbols, output and lldb's run (1.6.176)
test/cpp.pl, cpp.sh         the C++ gate
test/libcxx.sh              the library read: the asserted headers read whole, and the C++ cache's warm
test/ccllib.sh              the ccllib gate (0.273): each program of test/ccllib in its three runs -- cicilang as
                            C, cicilang++ as C++, its twin over std:: by clang++ --, what the safe part refuses, the
                            programs that stand alone (0.281), and what each run costs, a build timed after a change
                            of its file (0.289); the C IR of a program that makes threads under ThreadSanitizer
                            (1.6.5); a name that two of ccllib's C headers define, in one shared guard (1.6.7)
test/cost.c                 what a command costs, for the ccllib gate: the wall clock and the largest resident size
test/readhdr.pl             one asserted header read whole at a level, in its own process
test/libcxx.pl              the library read's old one-process form; no gate runs it
test/warm.sh                a shim that runs test/libcxx.sh
test/census.pl, census.sh   where the reader stops in a header or in a flattened file, and what it read
test/c/                     the reader's fixtures: hello.c, rich.c, lexer.c, macros.c with macros.pl, pp.c ...;
                            uses_ctext.c, ctext_bad.c and ctext_nohole.c over ctext.pl, the C text's (0.260);
                            tmacro_fail.c, tmacro_same.c and tmacro_typed.c over tmacro.pl, the type macros' (0.261);
                            adshadow.c over run/autodrop.pl, autodrop's walk of the moves (0.262); lit_*.c over
                            run/tvector.pl and run/literal.pl, the literals' refusals (0.263); unread_back.c and
                            unread_place.c over unread_bad.pl, the refusals of an argument taken unread, and
                            forscope.c, a for's scope (0.264); op_*.c over run/topers.pl, the operators' refusals,
                            and op_ptr.c, C's own operators over a pointer to an instance (0.266); lazy_nofn.c
                            over run/lazy.pl, a name that an instance has not (0.274); op_assign.c, op_unary.c,
                            op_bit.c, op_item.c and op_item_set.c, the refusals of the operators' part 2 (0.284);
                            born_no_of.c and born_assign.c, an instance that is made of no value of another type
                            (0.285); op_item_addr.c, the address of an element that [] gives as a value (0.286);
                            name_arg_ok.c and the refusals name_arg_num.c, name_arg_text.c, name_arg_ptr.c,
                            name_arg_other.c and name_arg_count.c over run/tnames.pl and run/lazy.pl, the arguments
                            of a call by name and their count (0.288); own_name.c, the word own where only a name
                            can stand (0.290); op_mirror_none.c, an operator whose left operand is no instance, with no
                            form of the type macro for it (0.291); kind_fn_obj.c, kind_ext_fn.c, kind_proto_obj.c,
                            kind_typedef_fn.c, kind_obj_typedef.c, kind_hdr.c over kind_hdr.h and kind_in_hdr.c over
                            kind_in_hdr.h, a name declared again at file scope as another kind of symbol, and
                            pperr_own.c and pperr_own_ok.c over pperr_own.h, an #error of the program's own header
                            (0.298); relops.c over <vector.pl> and <optional.pl>, `<=` and `>=` over an instance
                            read as its type macro's own functions (0.304); typedcall.c over <tuple.pl> and
                            <pair.pl>, the typed call by name, and typedcall_none.c, one that names no function
                            (0.305); own_decl.c, the finding's form, and own_global.c, own_member.c, own_param.c,
                            own_fn.c, own_enum.c, own_walrus.c, own_ptr.c, own_second.c, own_typedef.c, own_label.c,
                            own_tag.c, own_enumtag.c, own_pattern.c and own_form.c, the word own given as a name, each
                            refused at its line (0.306); redef_*.c over redef_h1.h, redef_h2.h, redef_noguard.h,
                            redef_hobj.h and redef_late.h, a second definition at file scope, each refused at its
                            line (1.6.7); cleanup_*.c and mode_attr.c, GCC's cleanup and mode attributes refused,
                            each at its line (1.6.8); loop_unsettled.c and loop_settled7.c, the cap of a loop's
                            passes, refused and taken, for the driver gate (1.6.19); bitint_narrow.c, bitint_zero.c,
                            bitint_wide.c and bitint_arm.c, a _BitInt's width past its limits, each refused at its line,
                            the last for arm64 alone (1.6.57); alias_missing.c and alias_declonly.c, GCC's alias of
                            nothing that the unit defines, for the driver gate (1.6.58); errattr_call.c, a call of what
                            GCC's error attribute marks, for the driver gate's -fsyntax-only (1.6.59); incomplete_*.c,
                            an object, a parameter, a result and sizeof of an incomplete struct and an extern one, and
                            blkproto_many.c, blkproto_few.c and blkproto_later.c, a block's prototype's count words, for
                            the driver gate (1.6.61); tdaka_void.c, tdaka_blkvoid.c, tdaka_incomplete.c and
                            tdaka_sizeof.c, a file's and a block's typedef of void and a typedef of a struct declared
                            only, in a variable and in sizeof, by the typedef's name, for the driver gate (1.6.67);
                            fmtuse_later.c, fmtuse_val.c, fmtuse_lib.c, fmtuse_none.c and fmtuse_later23.c, a format
                            macro's argument that nothing declares yet, for the driver gate (1.6.72); extern_static.c,
                            extern_lib.c and extern_decl.c, a borrow of an own array kept across another unit's call of
                            a static array and across a library function's call, for the driver gate (1.6.128);
                            op_step.c and op_post_step.c over run/topers3.pl, a step that the type macro does not
                            define, and mclash_builtin.c, mclash_library.c and mclash_compiler.c, each over its macro
                            file, a macro file's clause for a predicate that exists already (1.6.130); mfiles_two.c, one
                            unit over two macro files that define one predicate, refused, and mfiles_after.c, a unit
                            over the second file read after it (1.6.130); libredef_static.c, a static function of a
                            library header defined again, for the driver gate (1.6.156); excess_lines.c, the excess items
                            of a struct, a union, a scalar and an array, elided and local, at their own lines,
                            anonconst_aka.c, anonvol_ptr.c, anonnamed_ptr.c and anonnamed_typedef.c, unnamed records by
                            their typedef and their key's place, and splicemember.c over splicemember_h.h, a duplicate
                            member in a file put in place, at the file's line, for the driver gate (1.6.157);
                            bitfield_anon.c, bitfield_anonq.c and bitfield_anontd.c, a bit-field of a record of no name
                            by the key's place, its qualifiers and a typedef's name, pknote_push.c, pknote_pushv.c,
                            pknote_set.c, pknote_order.c and pknote_reset.c over their headers, #pragma pack's notes and
                            order, libredecl_noproto.c, libredecl_size.c, libredecl_restrict.c, libredecl_noreturn.c,
                            libredecl_promote.c and libredecl_fits.c, a library function declared again, attrobj.c, pure
                            and const on an object, mathcalls_ir.c and fmodconst.c, the math functions' calls as clang's IR
                            has them on two machines, for the driver gate (1.6.159); dkey.c, one file read under no
                            command-line macro, under -DWITH_FNS and under none again, for the reader gate's k180 (1.6.161); lineterm.c, lineerr.c, linewhere.c,
                            linewhere_same.c, linedrop.c and lineown.c, the doors' error terms at #line's place, for the reader
                            gate's k181; linetree.c over linetree_h.h and lineterm2.c, the tree's lines at #line's, for k182 and
                            the driver gate; and mathowns_ir.c, a unit's own static and external math functions, for the driver
                            gate (1.6.162); availver.c, an availability attribute's versions, and ownguard.c over
                            ownguard_h.h and sysguard/ownguard_lib.h, an own header's macro beside a library header's
                            definition under #ifndef N, for the driver gate (1.6.163); outatomics.c, aarch64's atomics
                            beside the outline helpers, cpuflags.c, the code of a feature flag, and flagstore.c over
                            sysflags/flagh.h, a library header's read under a feature flag, for the driver gate (1.6.164);
                            tunediv.c, the code of a tuning CPU, for the driver gate (1.6.165); syslib.c, syslib_weak.c over
                            syslib_weak.h and syslib_ask.c, library headers whose raw read is not their text, #pragma weak
                            after a library header that defines a __STDC_WANT_* name, and the program's own such name;
                            builtinundef.c, names of a builtin macro's shape that a library header or the command line
                            defined; fmtdarwin.c and fmtamount.c, a Darwin target's formats and a star amount's words;
                            hasattr.c, hasdefined.c, fnlike_if.c and hascppattr.c, the attribute tests' answers, the tests
                            that are macros in each language and a name that nothing defines before a `(' in a condition;
                            libattrs.c, 296 library builtins declared by hand and called with their results thrown away,
                            and libattrs_hdr.c, the same over the box's headers with const and pure on one declaration,
                            each for the driver gate (1.6.166); fortmacro.c over lk_secure.h, the calls that a library
                            header's fortify macros write, macrocalls.c, the calls that the program's own macros write,
                            chkdirect.c, the _chk builtins called by name, memsizes.c, a memory function's size at the
                            sizeof's line and by another expression's type, redeflib.c over lk_defs.h, a library header's
                            macro defined again, and macrowords.c over macrowords.h and lk_defs.h, the words of what a macro
                            writes, the program's own and a library header's, each for the driver gate; places.c over
                            lk_defs.h, lk_many.h and macrowords.h, the places of a header's macros, for the reader gate's
                            k186; macrowords2.c, a macro that writes a specifier through another alone and a body whose one
                            word is a literal's; valuenotes.c, the note of the macro that writes the warned value, a
                            macro beside it none; unknownattrs.c over lk_attrs.h, the attributes that clang does not know,
                            unknownattrs2.c, a list that names a macro, and unknownattrs3.c, a list in a macro's argument,
                            in files whose macros write no attribute; langattrs.c, the attributes of another language;
                            attrsubjects.c, attrsubjects2.c and attrsubjects4.c, an attribute's words by its subject, a
                            file's object and a function, attrsubjects3.c, the shapes of which no subject is told, and
                            attrnotes.c, the notes of a name that a macro is given;
                            errorder.c, the words of the file's tokens around an error; twentyerrors.c and twentyhard.c,
                            clang's stop at the twentieth error, a warning's and the lowering's own, each for the driver
                            gate (1.6.167); unsequenced.c, C's unsequenced uses of an object, unseqlines.c, their words
                            at the modification's line in a statement of several lines, unseqmacros.c, the notes of a
                            modification that a macro writes, uneval.c, side effects in an operand that is not
                            evaluated, boolcmp.c, a constant beside a truth value, intbool.c, a shift's and a
                            conditional's literals as a truth value, heldorder.c, the order of a full expression's
                            words, and cfgknown.c, what clang's CFG knows of a condition and a value thrown away that
                            no path reaches, each for the driver gate; enumagain.c over enumagain.h, a library header's
                            typedef of an enum of no tag read again under the program's own header, for the driver
                            gate, and redef_tdenum.c, the program's own second definition of one, for the reader gate's
                            k170 (1.6.168); attrargs.c, clang's errors of an attribute's arguments, attrpairs.c, two
                            attributes that are not compatible, attrscopes.c, an attribute's subject in every scope, two
                            declarators and GCC's position, attrscopes2.c, the shapes that the walk leaves, attrclang.c
                            and attrclang2.c, a predefined macro as an attribute's scope, paramattrs.c, a parameter's
                            attributes, which are no function's, and depargs.c, deprecated with arguments that are no
                            strings, each for the driver gate (1.6.169); macstrncat.c, macmemsize.c and macundecl.c over
                            lk_macstring.h, strncat's size, a memory function's size and an undeclared library function
                            through Apple's macros, macdeprecated.c over lk_macstdio.h, a deprecated function by its name
                            in parentheses and as a value, objsizes.c, the object size of type 1 and 3, and widefmt.c,
                            widefmt2.c and widefmt3.c, the wide formats by the target's own wide type, fmtnotes.c, the
                            notes of a format's word in a macro's argument, fmtnotes2.c over lk_macstdio.h and
                            lk_macstring.h, the same through a library header's macros, fmtargfn.c over lk_intl.h, a
                            format through GCC's format_arg, and valistparam.c, __builtin_va_list a type name wherever
                            one may stand, each for the driver gate (1.6.170); hdrcomma.c over lk_macstring.h, a value
                            thrown away in an argument of a library header's macro, and redeclparams.list, 25 pairs of
                            declarations of one function, a line a program, each clang's verdict, for the driver gate
                            (1.6.171); constwords.c, the objects of static storage that are constants and those that are
                            not, a thread's among them, held to clang's IR word by word, and constowners.c, const
                            objects that a drop writes or that own, which stay globals, for the driver gate (1.6.172);
                            builtinforms.c, 241 library builtins' __builtin_ forms called and thrown away,
                            ownbuiltins.c, builtins' names that the unit declares itself, widebuiltins.c, the wide
                            string functions and C23's math functions declared again with other types, machosec.c and
                            machosec23.c, a Darwin target's sections that Mach-O refuses at each declaration, C23's form
                            and a string that a macro writes among them, depnested.c over lk_depouter.h, a deprecated
                            function of a library header that another includes, and implicitfns.c, aftererr_lib.c,
                            aftererr_stop.c, aftererr_clash.c and aftererr_tok.c, the words around an error of the unit,
                            each for the driver gate (1.6.173); machosec2.c, sections that macros write with their
                            notes, machosec3.c and machosec4.c, a string's macros alone and an attribute's macro alone,
                            roots.c over roots/, the headers of the roots that -isysroot, --sysroot and $SDKROOT
                            name, and alignargs.c and alignargs23.c, an alignment's argument that clang refuses and the
                            forms that it takes, C23's alignas and constexpr among them, each for the driver gate
                            (1.6.174); frameworks.c over fw/, the headers of the framework directories that -F,
                            -iframework and a Darwin target's root give, frameworks_none.c, a framework that holds no such
                            header, frameworks_sub.c, a framework's own framework that the program's file does not find,
                            frameworks_next.c, a framework header's #include_next, frameworks_home.c, a later
                            directory's copy of a framework that the first one hides, and frameworks_nextown.c over
                            fwnext_h.h, an own header's #include_next with clang's warning, each for the driver gate
                            (1.6.175); incdirs.c and incfw.c over incdirs/, the include path's other flags and the
                            environment's directories, syswarn.c, syswarn_root.c, syswarn_undecl.c, syswarn_err.c,
                            syswarn_missing.c and syswarn_stop.c over incdirs/sw/, a system directory's header that says
                            no warning, and hashimport.c over imp_a.h, imp_b.h and imp_c.h and hashimport_lib.c over
                            syslib/include/lk_import.h, #import, each for the driver gate (1.6.176); sysmark_pragma.c,
                            sysmark_main.c, sysmark_lines.c, sysmark_prefix.c, sysmark_prefix2.c, sysmark_two_a.c with
                            sysmark_two_b.c, sysmark_missing.c and sysmark_kept.c over sysmarks/, a system header by
                            #pragma GCC and clang system_header, by a linemarker's flag 3 and by --system-header-prefix,
                            preinc.c over preinc/, -include's files, and fileorder.c over fileorder_h.h, a file-scope
                            object's word beside a #warning, each for the driver gate (1.6.177); imacros.c, imacros_obj.c,
                            imacros_two.c and imacros_three.c over imacros/, -imacros's files, and twospell_once.c and
                            twospell_guard.c over twospell/, a header by two spellings, each for the driver gate (1.6.178);
                            cpvoid.c, const and pure on functions of no value, fnattrobjs.c, on objects of each type, a
                            macro's among them, attrfptr.c, 22 attributes over five shapes of a pointer to a function, predefredef.c, predefined
                            macros defined again, and predefnotes.c, values that predefined macros write, each for the
                            driver gate (1.6.179); fptypes.c, ten attributes over the shapes of a pointer to a function,
                            fpargs.c, alloc_size's and format's arguments against its parameters, and wideconv.c, constants
                            past 2^59 converted to narrower types, each for the driver gate (1.6.180); fnargs.c, the arguments
                            of nonnull, sentinel, alloc_size and format of a function, a calling convention over `...',
                            nocf_check, pcs and regparm, fnpcs.c, pcs of another string, depcalls.c, calls through a
                            deprecated pointer, tyhere.c, a function type's attribute on an object of each type, twofns.c, a
                            declaration of several functions and lists before a declarator past the first, typarams.c, a
                            parameter's type, fmtkinds.c, format's archetypes, and libtypes.c, a library header's typedefs among
                            the specifiers, each for the driver gate (1.6.181); angleown.c over angleown/, an own header
                            that <...> finds through -I, escrange.c, escapes past their literal's element, and sizeoflits.c,
                            a string literal's sizeof over an element's, each for the driver gate (1.6.182); folds.c, arrays whose bound folds and is no
                            constant expression, and switchconst.c, a constant switch condition that no case matches, for the
                            driver gate (1.6.183); pragmamsg.c, #pragma message and #pragma GCC warning, pragmalines.c, the
                            pragma lines of -E, ewords.c over ewords/, the preprocessor's words of -E, commas.c, commas of no
                            effect in the constants that the read folds, and commalign.c, C's comma as an alignment, each for
                            the driver gate (1.6.184); logicfolds.c, a logical operator's constant and a comparison in
                            parentheses in each constant that the read folds, alignofwords.c, `_Alignof' of an expression at each
                            such place, and complitfold.c, compound literals whose bound folds, each for the driver gate (1.6.185);
                            enumfaults.c, each enumerator that is no constant, a division by zero's note and a comma's word before
                            its error, escmacros.c, the escapes of a macro's body and of a plain macro's argument, and
                            alignofstar.c to alignofstar4.c, `_Alignof(N *)' of an undeclared name at file scope, in an
                            enumerator, by `__alignof__' and in a function, each for the driver gate (1.6.187)
test/c/angbeside/           an angle #include that only the file's directory holds (1.6.187): ab.c over ab.h, a function's error,
                            and ab2.c over abok.h, read after the error, for the driver gate
test/c/deps/                the files of a run for -M and its kin (1.6.183): deps.c over inc/, q/, sub/, e.h and f.h, a header by
                            every road, #pragma once by two spellings, a macro's name and __has_include; embs.c over sys/, ps.h,
                            inc2/, emb.txt, im.h and pi.h, -isystem's header, a header that marks itself the system's,
                            #include_next, #embed, __has_embed, -include and -imacros; gen.c, headers that no directory holds;
                            the driver gate copies it to its work directory, and writes the names of a space, `$', `#', a
                            backslash and a brace there
test/c/missstop/            a header that no directory holds before a later fault of the file (1.6.186): ms1.c to ms7.c, an angle
                            and a quoted include, a C++ line in a C file, an own header's missing include (ms4h.h), an angle
                            include that the file's directory holds (ms5b.h), two missing headers and a second input after a
                            missing header (ms8.c), and ms2cpp.cpp, C++'s, for the driver gate
test/c/laterwords/          the words of a unit's later lines and of the program's own headers (1.6.188): ha.c to hx3.c over their
                            headers, an own header's global, syntax stop and unused statics, hn1.c and hn2.c over theirs, statics
                            over the header's enumerators; ux1.c to ux8.c, each type name that
                            nothing declares at its line, lw1.c, lw2.c and lw4.c, a global's undeclared name beside them and alone
                            after a word of the lowering; ex1.c to ex6.c,
                            an excess item's undeclared name; al1.c to al6.c, _Alignof's GNU word after its error, al6.c's at file
                            scope the read's note alone; en1.c to en4.c,
                            an enumerator's comma beside a call; br1.c and pa2.c to pa4.c, the note of a bracket that a stop
                            leaves open; mi1.c to mi6.c, a missing header after the read's stop, mi6.c's in a conditional; mc1.c
                            to mc4.c, me1.c to me13.c, me16.c, mu1.c and mu2.c, a macro's use by the body in force, a skipped
                            group's and an #undef's among them; me14.c, me15.c and me14.cpp, literals past 64 bits; for
                            the driver gate
test/c/condfiles/           the report over SWI-Prolog's sources (1.6.189): u1.c to u8.c over their headers, an own header's open
                            conditional and stray #endif; e1.c to e11.c, an #else or an #elif after an #else and a header's #else
                            read twice; ed1.c to ed4.c and ed1.cpp, #elifdef before C23 and C++23; al1.c to al8.c, a typedef's
                            alignment that names the typedef and an undeclared name in `aligned', al2.c built and run; hs1.c over
                            hs1.h, a header's stop walked from its item; fl1.c over fl1a.h and fl1b.h, a flattened read's stop at its
                            file; cy1.c to cy4.c over their headers, a header that includes its includer; ew1.c to ew10.c, an
                            enumerator's name before a stray token; for the driver gate
test/c/ownread/             the program's own headers read as clang reads them in place (1.6.190): nm1.c to nm4.c, a macro of an own
                            header that the header includes, at one and two depths; cl1.c to cl5.c, the includer's macros that a
                            macro's body names and a paste's family; tq1.c to tq13.c, ip1.c to ip3.c and tw2.c, headers that name the
                            includer's typedef where a read alone stops, is refused, is not read or reads it as an object; tw1.c, two
                            such headers over <sys/types.h>; nt1.c and nt2.c, a header two deep that names the includer's typedef,
                            the second with the GNU word of its read alone; hk1.c, a header whose own read takes its header in
                            place, over the store; for the driver gate
test/c/group196/            the whole Not done list (1.6.196): a directory an area, A to K and P, each with its LIST, the
                            lines of test/lists.sh, and the programs and headers that the lines name
test/c/group207/R           the forms that the merged stages broke and no check held (1.6.207), its LIST the lines of
                            test/lists.sh: a class of several objects, a for's stops, a parenthesized plain struct; a member
                            defined with its types by other words, offsetof beside a scoped enumeration, a typedef of a
                            tag's own name (1.6.208); an array type's call, an error of a declaration whole, enumerations
                            of a type name, a static bound that names nothing, the ends of a header's bodies
                            (1.6.209); trigraphs, two operands of one type (1.6.210)
test/c/group191/            a group of Not done (1.6.191), each file against clang 23: en, an enumerator before a literal; at,
                            attributes' arguments that the table has no form for; sz, a sizeof's operand's words; an, C++'s
                            anonymous struct; fp, a floating value for a pointer; nt, a bracket's note; us, a logical operator's
                            floating left operand; ms, a macro of a number as an attribute's scope; for the driver gate
test/c/group193/            1.6.193's forms, each file by the compiler and by clang 23, its flags in its first line: be
                            and te, an enumeration of a block and of a type name; en, enumerators; ga, global arrays of
                            objects; hl and sw, an ext vector's halves and swizzles; ld, a long double's constants; qa,
                            qf and qh, a path beside a block's name; rf, functions that return a reference to an array;
                            tl, a block's thread objects; ub and un, unnamed unions' bit-fields and unnamed classes; wd,
                            clang's word of 2 ^ 8; for the driver gate
test/c/group194/            1.6.194's forms: ns, unnamed classes and nested ones; rn, references to a namespace's names;
                            se, scoped enumerations beside a block's names; for the driver gate
test/c/group195/            1.6.195's forms, which library/ccl_alike.pl wrote as others and the passes have since
                            1.6.211: al to va by the rule's word; for the driver gate
test/c/group211/            what the pass of library/ccl_alike.pl had built wrong or refused (1.6.211): ca, calls by a
                            path; en, enumerators; of, the forms that the pass had wrong; sh, a name that a block hides;
                            for the driver gate
test/c/ewords/              the headers of ewords.c (1.6.184): ew1.h, #pragma once, a #warning, a pragma message and a macro
                            defined twice, en1.h over en2.h, a #warning two headers deep
test/c/fw/                  framework directories (1.6.175): F, -F's -- Qux.framework with Headers, PrivateHeaders and its
                            own Frameworks/Sub.framework --, F2, -iframework's -- Baz.framework, and a second
                            Qux.framework --, and root, a Darwin target's root -- System/Library/Frameworks,
                            System/Library/SubFrameworks and Library/Frameworks --, each header a value of its own, for
                            the driver gate's check of the frameworks
test/c/incdirs/             the include path's directories (1.6.176): a, b, c, d, r/e, g, h, i and cx, each hd.h a value of
                            its own, fw1 and r/fw2, each Fw.framework's fw.h, for the driver gate's check of -iwithsysroot,
                            -iframeworkwithsysroot, -iprefix, -iwithprefix, -iwithprefixbefore, $CPATH, $C_INCLUDE_PATH and
                            $CPLUS_INCLUDE_PATH; sw/, a header in each kind of directory -- isys, iaft, iwp, root/usr/include,
                            fwk, fF, cinc, wsr/sw and wsr/fws --, a constant that its char does not hold, a #warning and a
                            macro defined twice, for the check of a system header's warnings
test/c/sysmarks/            a system header's other marks (1.6.177): ps.h, #pragma GCC system_header, pc.h, #pragma clang
                            system_header, pt.h, the pragma under a macro, pn.h, the pragma and no preprocessor's word, and
                            pfx/p.h, a header that --system-header-prefix names, each a constant that its char does not hold,
                            and the most of them a #warning and a macro defined twice
test/c/sysflags/            flagh.h, a library header by -isystem whose macro a feature flag decides, of flagstore.c
                            (1.6.164)
test/c/sysguard/            ownguard_lib.h, a library header by -isystem whose definitions stand under #ifndef, of
                            ownguard.c (1.6.163)
test/c/preinc/              -include's files (1.6.177): inc1.h, a macro and an object, and inc2.h, a macro and an object
                            that inc1.h's macro asks for
test/c/imacros/             -imacros's files (1.6.178): im.h, a macro and an object, im2.h, a macro over im.h's, and im3.h, a
                            condition over im.h's macro
test/c/angleown/            an own header that <...> finds through -I (1.6.182): aocfg.h, a #warning, a value by the includer's
                            macro and a macro that the includer defines again; sub/angleown2.c beside sub/aocfg.h and q/aocfg.h,
                            -iquote's, headers of its name that <...> never reads; sys/aosys.h, a system directory's, and
                            sysown.c, its includer
test/c/twospell/            a header by two spellings (1.6.178): q.h of #pragma once and g.h of a guard, each a constant that
                            its char does not hold
test/c/roots/               two roots of headers (1.6.174): lin, a Linux target's -- usr/local/include, usr/include and
                            its two multiarch directories, include --, and sdk, a Darwin target's -- usr/local/include
                            and usr/include --, each header rm1.h to rm4.h a value of its own, for the driver gate's
                            check of -isysroot, --sysroot and $SDKROOT
test/c/sdk/                 the test SDKs of Apple's form (1.6.173): MacOSX15.5.sdk with its full SDKSettings.json,
                            MacOSX14.2.sdk with settings that clang cannot parse, and MacOSX13.3.sdk with none, a header
                            in its usr/include; the driver gate's $SDKROOT under 17 triples and the objects' build
                            versions, and -isysroot's under 15 (1.6.174)
test/c/syslib/include/      library headers of the gates' own (1.6.166), a library directory of the reader gate's and the
                            driver gate's runs by COCOLOG_LIBRARY: the forms of Apple's SDK that the mac job met --
                            lk_types/lk_intmax.h, lk_machine.h over lk_i386/lk_arch.h and lk_arm/lk_arch.h, lk_plain.h,
                            lk_tab.h over lk_n.h, lk_use.h over lk_cfg.h, lk_own.h, lk_once.h, lk_half.h, lk_outer.h over
                            lk_inner.h, lk_guard.h, lk_want.h, lk_ask.h, lk_stdc.h; lk_secure.h, the C library's functions
                            as macros over the _chk builtins, Apple's fortify headers' form, lk_defs.h, macros that a
                            file defines again, names in a value or uses for what clang says a word of, lk_many.h, 450
                            macros, and lk_attrs.h, macros that write an attribute (1.6.167); lk_enum.h, a typedef of an
                            enum of no tag, Apple's idtype_t's form (1.6.168); lk_macstring.h, lk_macstdio.h and
                            lk_maccdefs.h, Apple's <string.h>, <stdio.h> and <sys/cdefs.h>, their form -- no mempcpy, the
                            copies and the formats macros over the _chk builtins, sprintf deprecated by a macro, and
                            lk_intl.h, GNU gettext's <libintl.h>, its form on a Mac, gettext a macro of libintl_gettext
                            (1.6.170); lk_depouter.h over lk_depinner.h, a function deprecated by a macro in a header that
                            another library header includes, Apple's <stdio.h> over <sys/cdefs.h> (1.6.173); lk_import.h, a
                            header of no guard, which #import after an #include enters not again (1.6.176)
test/c/inc/                 the -I fixture: uses_box.c over box.h
test/c/link/                two files linked into one program; the ABI against clang-built code (abi_main.c,
                            abi_helper.c), variadic calls (va_main.c, va_func.c, va.h), the decimal ABI against gcc,
                            the decimal runtime against libgcc's (decrt.c, 0.243), three machines' calling conventions
                            and layouts against clang's (abi_targets.c, 0.244; a _BitInt past 64 bits, 1.6.21); two
                            units that both make vector<int> (inst_a.c, inst_b.c over ../run/tvector.pl, 0.261); two
                            units over <vector.pl>, each
                            with the functions that it calls (vec_a.c, vec_b.c, 0.274); two units over <memory.pl>
                            that share a handle, over the program's one pool (sp_a.c, sp_b.c, 1.6.5); a function and an
                            extern object that a block declares, another unit defining them (blockfn_main.c,
                            blockfn_def.c, 1.6.14); _BitInt values across the calls both ways, as clang passes them
                            (bitint_main.c and bitint_helper.c over bitint.h, 1.6.57); three units over two macro files
                            that define one predicate, built by one command in any order (mfiles_a.c, mfiles_b.c,
                            mfiles_c.c, 1.6.130); a va_list handed twice to a function that walks it, the cross gate's
                            line of aarch64 against gcc's (valist_twice.c, 1.6.171)
test/c/run/                 C programs built and run: NAME.c, NAME.expect, NAME.std, NAME.needs (0.224), NAME.ref
                            (0.225); pp_defs.h, fileconst.h, ppinclude.h, hdrdefs.h, ftmacro.h, embed.txt, empty.txt;
                            ctext.pl, the macro file of ctext.c (0.260); tvector.pl, tvhdr.h and
                            tvhdr2.h, of tvector.c (0.261); autodrop.pl, of autodrop.c (0.262); literal.pl, map<K, V>
                            beside tvector.pl's vector<T>, of literal.c (0.263); unread.pl, of unread.c (0.264);
                            elemborrow.c, what the safety rules of 0.265 let C keep; topers.pl, the type macros with
                            operators of operators.c (0.266); lazy.pl and lazy.pl.h, of lazy.c: an instance's
                            functions made at their first call, its calls by name, a macro file's C header (0.274);
                            owncopy.c, a copy loop into an owned buffer (0.274); topers2.pl, of operators2.c: the
                            operators of part 2 -- % & | ^, - and ~, the compound assignments, [] as a value (0.284);
                            tborn.pl, of born.c: an object born zero, and made of a value of another type (0.285);
                            dropassign.c over autodrop.pl: an assignment that drops its object's old value (0.287);
                            tnames.pl, of typednames.c: a call by name told by an argument's type (0.288);
                            contswitch.c, a continue in a switch in a loop, loadedptr.c, a pointer read out of a slot
                            and a null test of a plain pointer, and netdbhdr.c and getopthdr.c, headers whose raw
                            read is not the header's (0.290); tmirror.pl, of mirror.c: the operators whose left
                            operand is no instance (0.291); hdrvec.c over hdrvec.h, hdrvec2.h and hdrvec3.h, the
                            program's own headers over a type macro's instance, and regnames.c and regnames23.c,
                            parameters named as the lowering's names (0.293); condarr.c, conditionals whose arms are
                            arrays, and statret.c, functions whose every return is static storage (0.294);
                            staticrows.c, rows of static arrays used as pointers, and shadowed.c, names that a block
                            declares again (0.297); ownmacros.c over ownm_box.h, ownm_inner.h, ownm_late.h,
                            ownm_two.h and ownm_redef.h, the macros of the program's own headers and of their
                            includer; hdrinst.c over hdrinst_bag.h, hdrinst_shelf.h, hdrinst_st.h, hdrinst_ivec.h and
                            hdrinst_pts.h, own headers over a type macro's instance with no macro file of their own;
                            samenames.c, names declared again that C takes; widearr.c, arrays of wide characters made
                            of wide literals; longlit.c, long literals in pieces; ownundef.c over ownu_a.h, ownu_w.h,
                            ownu_in.h, ownu_len.h, ownu_q.h, ownu_p.h, ownu_y1.h, ownu_y2.h and ownu_min.h, the
                            directives of the program's own headers in the file's run (0.298); outparam.c, pointers
                            that a call wrote through an out-parameter, copied, moved by an integer and stored where
                            they outlive the function (0.299); initfit.c, initializers that fill their objects to
                            the bound and no further, and noproto.c, calls that C17 takes without a prototype and the
                            null pointer constants (0.302); ptrfields.c, what a call through a pointer to a struct
                            with an own field replaces not (0.303); ownwords.c, the word own where it is the owner's,
                            built as C and as C++ (0.306); staticarrays.c, own arrays of static storage, staticfree.c,
                            an own array's store in a file with no <stdlib.h>, and statichide.c, names that a local
                            shares with an own array (0.307); discarded.c, what stays allowed thrown away (0.309);
                            xmacro.c over xmacro.h, xmacro_props.def, xmacro_fields.inc and xmacro_body.inc, an
                            #include inside an item, its file's text in place, and the tables beside it (0.310);
                            declorder.c, names used where a declaration of them is in scope, beside later
                            declarations of the same names, with declorder.h, and textorder.c over textorder.pl, a
                            macro's C text whose functions call one another in any order (1.1.2); operands.c, the
                            operands that C's operators take, and the forms beside them that C refuses not (1.6.1);
                            scopedtypes.c, the types that a block's object and a block's typedef give (1.6.2);
                            ownparams.c, own parameters that their callee stores, built as C and as C++ (1.6.5);
                            redefok.c over redefok_g.h, redefok_c.h, redefok_sa.h, redefok_sb.h and redefok_t.h, and
                            redefok23.c, what C and C23 take again at file scope (1.6.7); cleanup.c, cleanup23.c,
                            ctordtor.c and ctordtor_exit.c, GCC's cleanup, constructor and destructor attributes
                            (1.6.8); ownglobal.c over ownglobal.h, a program's own format, print, println and clone
                            (1.6.9); traps.c, the three traps, each in a child of its own, and in the arms of the
                            conditionals (1.6.10); cvalues.c, members of C's values and the values of assignments,
                            steps and commas (1.6.13); voidvalues.c, the forms that the void values' rules keep, GNU's
                            casts among them (1.6.14); noreturn.c and noreturn23.c, calls that do not return and loops
                            that do not end, each such call in a child of its own (1.6.15); noreturnbody.c, functions
                            whose body returns never, each case in a child of its own, and longjmps.c, the longjmps that
                            the safe part follows (1.6.17); loopjoins.c, loops and joins that the safe part refused,
                            and nullcopies.c, the copies of a pointer that its null test found null, each built as C
                            and as C++, and refilled.c, pointers that a free or a null test left holding nothing, given
                            new memory by getline through their address (1.6.18); looppasses.c, loops whose next pass
                            finds what the last left, built as C and as C++ (1.6.19); nulldecls.c, pointers declared
                            null that the path a goto jumps over gives new memory, built as C and as C++ (1.6.20);
                            builtinabs.c, clang's integer absolute values, LLVM's llvm.abs (1.6.21); gnucond.c,
                            GNU's conditional with no middle operand, and a statement expression's value (1.6.22);
                            floatsat.c, floating constants that their integer types do not hold, saturated (1.6.23);
                            nanconst.c, a NaN converted to an integer type in a constant (1.6.24); flexinit.c, flexible
                            array members given their items at file scope and in a static local (1.6.25);
                            blockenums.c, a block's enumerators, which shadow the file's and another block's (1.6.30);
                            complits.c, compound literals and global slots that the safe part keeps, and complits23.c,
                            C23's static compound literals (1.6.31); freedagain.c, plain pointers that a free leaves
                            freed and that the program gives new memory again (1.6.32); shadowborrow.c, borrows of an
                            object whose name a block declares again, built as C and as C++ (1.6.33); reallocs.c,
                            realloc's old block by its result's null test, the null tests of an assignment and loops
                            whose condition assigns, built as C and as C++ (1.6.34); handout.c, new memory handed out
                            of a block and the library's out-writers, staticrecords.c, records from static storage,
                            and arrayreturns.c, arrays that a return may hand out, each built as C and as C++
                            (1.6.35); globalnames.c, a local named as a global and the program's own extern of stdin,
                            and stmtstatics.c, statement expressions whose value is a place of their own static
                            local, each built as C and as C++ (1.6.36); complitblocks.c, compound literals used while
                            their blocks run, C alone (1.6.37); gnuinline.c, GNU's extern inline with gnu_inline, and
                            deadbranch.c, branches that clang's code generation drops, and bracedstr.c, string literals in
                            braces for arrays of no bound (1.6.39); gnuattrs.c, GCC's weak, alias and section (1.6.40);
                            libbuiltins.c, clang's library builtins, each the C library's function with no declaration,
                            built as C and as C++ (1.6.47); framebuiltins.c, clang's alloca and complex
                            functions, built as C and as C++ (1.6.54); fndesignators.c, calls through `*' of a pointer
                            to a function, built as C and as C++ (1.6.57); aliastypes.c, GCC's alias of narrow integers,
                            an sret, a static function, an alias and an object (1.6.58); recelide.c, brace elision into
                            a member of a struct, a local's, a global's, a static's and a compound literal's (1.6.69);
                            stmtkept.c, the statements that 1.6.76's rules keep (1.6.76); declkept.c, the declarations
                            and labels that 1.6.77's rules keep (1.6.77); caseranges.c and labeladdrs.c, GNU's case
                            ranges and labels as values, a label in a block that only a goto reaches among them
                            (1.6.79); gnuforms.c, GNU's range designator, __auto_type, local labels, the choice of an
                            expression, a label difference table, void pointer arithmetic, an integer plus a pointer and
                            a dead if's label (1.6.80); builtinhints.c, clang's builtins of hints, sizes, bits,
                            overflow, carries, alignment and copies, and builtinfloats.c, of floating classes, quiet
                            comparisons and elementwise math (1.6.81); pragmapack.c over pragmapack_h.h, GCC's #pragma
                            pack and its kin, clang's macro stack and C's features, and c23stmtattrs.c, C23's attributes
                            on a statement (1.6.82); libplaces.c, the C library's results that are no new memory -- a
                            place in an argument, the library's own storage -- and the handles that closedir, pclose,
                            dlclose and freelocale consume, and gnuspell.c, GCC's __thread and transparent unions
                            (1.6.83); gnusync.c, GCC's __sync builtins, clang's __builtin_assume, GCC's #pragma weak,
                            and C23's fixed enum type, attributes and GNU's __typeof_unqual__ under -std=c17 (1.6.84);
                            syncnand.c, GCC's nand builtins, and weakalias.c, GCC's weak pragmas and their aliases
                            (1.6.88); bitcounts.c, the bit counts over their parameter's type, at run time and in a
                            constant (1.6.89); memberkept.c over memberkept.h, the members that the rules of a member's
                            faults keep (1.6.90); constfloats.c, globals whose initializers name const floating objects
                            (1.6.91); constfolds.c, enumerators over const floating objects and bounds of bit counts
                            that clang folds (1.6.92); complitglobals.c, compound literals at file scope, each an object
                            of static storage (1.6.94); float128.c, GNU's __float128 and its Q literals, weakorphans.c
                            over weakorphans.h, weak aliases of names that the unit does not declare and the weak pragma
                            in the program's own header, and cpubuiltins.c, clang's CPU builtins on x86-64 (1.6.96);
                            handles.c, a handle's failure value (T)-1 tested as a null is, munmap a closer, and loops
                            that a goto enters, intptrs.c, integers narrower than a pointer widened by their sign, and
                            ownlevel.c over ownlevel.h and ownlevel2.h, __INCLUDE_LEVEL__ and __BASE_FILE__ in the
                            program's own headers (1.6.97); placeconds.c, the C library's place calls over a conditional
                            (1.6.98); cpubool.c, clang's CPU builtins a _Bool, float128more.c, __float128 beside a long
                            double, its Q literals' type, globals and complex parts, and ownlevel3.c over ownlv3a.h,
                            ownlv3b.h and ownlv3c.h, __INCLUDE_LEVEL__ through three of the program's own headers, each
                            read in a run of its own (1.6.101); gccmodes.c over gccmodes.h, GCC's mode in the file, in
                            its own header read preprocessed and in glibc's register_t, and gotoloops.c, loops that only
                            a goto enters, whose bodies break or continue (1.6.103); packheaders.c over packheaders1.h,
                            packheaders2.h, packheaders3.h and packheaders4.h, #pragma pack's cap across the program's
                            own headers, and excessinits.c, an initializer's excess items, clang's warnings in C
                            (1.6.104); warnkept.c, the values of programs that clang builds with its default warnings
                            (1.6.105); enumtypes.c, enums with no written type, an unsigned int where no value is
                            negative, and bitpromote.c, bit-fields promoted by their width (1.6.106); tautvalues.c,
                            comparisons that their operands fix, constant logical operands and addresses as truth
                            values, and condvalues.c, assignments as conditions and empty bodies (1.6.107); loopprec.c,
                            loops whose body is empty and operators whose precedence clang warns of (1.6.108);
                            wideenums.c, C enumerations whose values an int or an unsigned int holds not, and
                            formatkept.c, calls of printf and scanf that clang takes with no word (1.6.109); fortkept.c,
                            the C library's copies, fills, formats and reads that clang takes with no fortify word
                            (1.6.110); genericenum.c, _Generic over an enum by its integer type (1.6.111);
                            chkbuiltins.c, clang's _chk builtins built and run, a child's overflow stopped by the
                            library (1.6.112); designelide.c, globals' lists elided into their elements' and members'
                            braces before a designator (1.6.113); condmixed.c, conditionals of a pointer and an integer,
                            the pointer, and of two incompatible pointers (1.6.114); initoverrides.c, initializers that
                            override earlier ones, their side effects not evaluated, and positional items after a
                            designator of two steps (1.6.115); designorder.c, designated items evaluated in their
                            places' order, a character array's own list, a global record's items and a label that a
                            later reached goto names (1.6.116); heldplaces.c, designated items at a place that holds
                            another's, a character array's lists that brace elision makes and the items that elision
                            places overridden (1.6.117); nomember.c, a struct's member declarations that declare
                            nothing, no members, their tags and enumerators the enclosing scope's (1.6.123);
                            releasers.c, functions that free what their parameter points to, GCC's cleanups among them,
                            wholecopies.c, copies that hold another pointer's very value, staticowners.c, own pointers
                            of static storage, and ljvolatile.c, volatile pointers across a longjmp, each built as C and
                            as C++; igotodefers.c, computed gotos beside a defer; protoorder.c, calls with no prototype
                            and the declarations before a call; gotofor.c, a goto into a for that declares its
                            variables, and the compiler's version strings (1.6.126); recordholds.c, local records,
                            arrays and pointers that hold the borrows that they are given and functions whose flows
                            store a parameter's borrow, built as C and as C++, and recordlits.c, compound literals that
                            hold a borrow and a pointer that a local record keeps (1.6.127); outmemory.c, the library's
                            and the program's own allocating functions through an out-parameter, strtol's end and
                            strtok_r's save, built as C and as C++, structhanded.c, a plain struct handed by its
                            address, tableowners.c, the own fields of a global array of records, and noreturnswitch.c, a
                            switch that no path leaves and a conditional's arm that does not return, built as C and as
                            C++, and stmtcopies.c, copies of a statement expression's value (1.6.128); ljswitch.c, a
                            switch over a setjmp's value, built as C and as C++, recordstatics.c, a record of static
                            pointers stored into new memory, and noreturnptr.c, GCC's noreturn on a pointer to a
                            function, built as C and as C++ (1.6.129); topers3.pl, of operators3.c: the truth value of
                            an instance, its `!' and its steps, built as C and as C++ (1.6.130); ccvector.c, a program
                            over <vector.pl> that sorts before the fixtures over tvector.pl, two macro files of one
                            predicate in the compile gate's one process (1.6.130); staticaddrs.c, a static local's
                            address in another static local's initializer, built as C and as C++, and gotopast.c,
                            declarations that a goto jumps past, what the code after the label gives them followed
                            (1.6.131); elemassign.c over topers2.pl, a compound assignment of an element that [] gives
                            as a value, built as C and as C++ (1.6.132);
                            structdrops.c over autodrop.pl and <vector.pl>, a struct's drop of its members, a block's
                            array's, the old value at an assignment through a pointer, a member and an element, and the
                            globals' after main, built as C and as C++ (1.6.137); ownrelease.c, owners whose own(fn)
                            names their release, each road's releases counted, built as C and as C++ (1.6.138);
                            mixedkept.c, two values kept in two pointers, the forms that the state of 1.6.139 keeps,
                            built as C and as C++ (1.6.139); ownerkept.c, what the rule of an owner copied out of a
                            borrow keeps, and vectors and maps of own pointers, built as C and as C++ (1.6.141);
                            ownerholders.c, lists, arrays, optionals, pairs, tuples and variants of own pointers,
                            literals of the adaptors and of an unordered map, an array of strings moved whole, built
                            as C and as C++ (1.6.142); declarators.c, declarations of several strings and vectors,
                            each declarator with its drop, built as C and as C++ (1.6.144); anonholders.c, structs of
                            no tag and no typedef that hold instances, each with its drop, built as C and as C++
                            (1.6.147); slotaliases.c, the slots and the indexes that 1.6.155's rules keep (1.6.155);
                            libredefok.c, the C library's static functions called, one declared again, and the
                            program's own static function beside them (1.6.156); mathcalls.c, the math functions called
                            as LLVM's intrinsics, their values (1.6.159); atomicn.c, GCC's __atomic_compare_exchange_n
                            over four types, built as C and as C++ (1.6.164); extvectors.c, ext vectors' swizzles as values,
                            places and assigned, built as C and as C++ (1.6.165); weaklate.c over weaklate.h, #pragma weak
                            after an #include of the program's own header that follows the file's own __STDC_WANT_* macro
                            (1.6.166); labelattrs.c, GNU's attributes of a label (1.6.167); blocktypedefs.c, a block's
                            typedefs with an alignment and GNU's attributes before a label's name (1.6.169); fnparams.c,
                            parameters of function type and of array type, a second declaration that writes the other
                            form and a parenthesized type's name in a parameter, and valistcopy.c, a va_list handed to
                            functions that walk it, each built as C and as C++, and at -O0 by the driver gate (1.6.171);
                            constobjects.c, const objects of static storage read, and written through a cast in
                            children that trap, and threadconsts.c, a thread's const objects in two threads (1.6.172);
                            widechars.c, wide characters by the target's wchar_t, told apart by _Generic, and widechars2.c,
                            a wide literal's own type in a file that declares no wchar_t (1.6.181); widestrs.c, wide strings'
                            escapes and a literal's elements as constants, built as C and as C++ (1.6.182)
test/c/safe/                C programs the safe part refuses: NAME.c, NAME.expect; dropnone.pl, the macro file of
                            drop_leaks.c (0.262); borrow_after_grow.c, borrow_after_push.c, elem_after_push.c,
                            grow_through_ptr.c, const_replace.c and const_local.c, the safety rules of 0.265;
                            index_after_insert.c and tied_after_call.c, a tied result's borrow (0.266);
                            null_filled.c, a null own field that a call fills (0.267); assign_dangles.c,
                            assign_value.c, assign_arg.c and assign_return.c, an assignment over an object that its
                            scope drops (0.287); cont_switch_leak.c, loose_null_test.c, loaded_or_new.c,
                            loaded_or_new_store.c, loaded_own_alias.c and loaded_own_record.c, what the rules of 0.290
                            refuse still; borrow_into_call.c and borrow_into_call_local.c, a borrow handed to a call
                            that may replace its owner (0.293); statret_param.c and statret_mixed.c, a function's
                            result that is new memory still, and free_lit.c, free_glob.c, free_direct.c,
                            statret_free.c, own_static.c, own_lit.c, take_own.c and assign_static.c, static storage
                            freed or given to an owner (0.294); static_row_free.c, static_row_own.c and
                            static_member_free.c, a row of a static array and an array member of a static struct
                            freed or given to an owner, and shadow_dangle.c, a pointer to a block's local that hides
                            an outer one, used after the block (0.297); sum_of_loose.c, the sum of a loose pointer
                            whose memory is never freed, and own_of_anchor.c, an own local that takes the buffer
                            that getline wrote through an out-parameter and never frees it (0.299);
                            borrow_into_call_arrow.c, borrow_into_call_deref.c and borrow_after_call_arrow.c, a
                            borrow through a pointer to its owner, handed to a call that may replace it or read
                            after it (0.303); static_elem_kept.c, the finding's form, static_elem_assign.c,
                            static_elem_field.c, static_elem_elem.c, static_elem_return.c, static_member_elem.c,
                            static_local_elem.c and local_elem_kept.c, an own array's element given to an owner with no
                            move, static_borrow_store.c, static_borrow_call.c, static_borrow_deep.c,
                            static_borrow_pointer.c, static_tied_store.c and static_tied_call.c, a borrow of an own
                            array of static storage used after a store or a call that may store into it, and
                            static_result_untied.c, one returned with no tie (0.307); dropped_*.c, new memory
                            thrown away (0.309); blocktypedef_leak.c, a block's typedef of a pointer whose new memory
                            a local holds (1.6.2); noreturn_ptr.c and loop_break_leak.c, a call through a pointer and a
                            loop's break, which end no path (1.6.15); noreturn_partial.c, noreturn_value.c,
                            noreturn_switch.c, noreturn_loopbreak.c, noreturn_goto.c, noreturn_dobreak.c,
                            noreturn_docontinue.c and noreturn_asmgoto.c, bodies that a path leaves, which return, and
                            noreturn_return.c, noreturn_end.c, noreturn_decl_end.c and noreturn_def_end.c, a function
                            declared not to return that returns; lj_*.c, what a longjmp leaves, the pointers that it
                            finds changed and the functions that may jump (1.6.17); loop_break_refine.c,
                            do_once_twice.c, do_cond_leak.c, null_join_garbage.c and null_join_garbage2.c, what the
                            rules of a loop's condition, of a do's body and of a join refuse still, and
                            anchor_freed.c and anchor_nulltest.c, getline's memory through such an address leaked by
                            an own copy (1.6.18);
                            loop_pass_leak.c, loop_pass_owner.c, loop_pass_three.c, loop_pass_after.c,
                            loop_pass_continue.c, loop_pass_do.c, loop_pass_goto.c, lj_loop_back.c and move_loop_do.c,
                            what a later pass of a loop meets (1.6.19); skipped_null_decl.c and static_null_lazy.c,
                            what a pointer declared null refuses still (1.6.20); complit_*.c and slot_*.c, a compound literal's address and a
                            global plain slot's pointer freed, given to an owner or returned (1.6.31); freed_*.c, a
                            plain pointer freed twice, written through, read, copied, closed again or handed to getline
                            after its free (1.6.32); freed_one_path_twice.c, a free on one path, then a second;
                            realloc_*.c, realloc's old block freed, kept, read or freed with no test of the result, and
                            joined with new memory or a free; loop_cond_leak.c, a pass that keeps the memory that the
                            next pass's condition replaces (1.6.34); handout_leak.c, outwriter_leak.c,
                            outwriter_maybe.c, static_record_free.c, static_filled_free.c, static_copy_free.c,
                            static_copy_assign_free.c, static_copy_copy_free.c, static_copy_array_out.c,
                            local_array_out.c and local_member_array_out.c, what 1.6.35's rules refuse (1.6.35);
                            stmt_static_free.c and stmt_static_copy_free.c, a statement expression's static local
                            freed (1.6.36); complit_block_dead.c, complit_pass_dead.c and complit_copy_dead.c, a
                            compound literal read after its block (1.6.37); alloca_returned.c, alloca_freed.c
                            and alloca_stored.c, alloca's memory returned, freed and stored into a global (1.6.54);
                            lib_*.c, what the C library's places, own storage and closers refuse still: a place freed,
                            returned or read after its string's free, the library's storage freed, getcwd's and
                            realpath's new memory and popen's stream leaked, a directory and a handle closed twice or
                            read after the close, and igoto_leak.c, new memory that one road of a computed goto leaves
                            (1.6.83); mmap_leak.c and iconv_leak.c, a handle that the success road leaves open, and
                            goto_loop_leak.c, a loop that a goto enters, its first pass's memory replaced in the next
                            (1.6.97); place_cond_leak.c, a place call over a conditional whose arm is new memory that no
                            path frees (1.6.98); gotoloop_leak.c, a loop that only a goto enters, whose body breaks with
                            new memory in hand (1.6.103);
                            release_*.c, what a function that frees through its parameter refuses still;
                            interior_free.c, interior_handout.c, interior_maybe.c, copies_one_freed.c and
                            copy_sum_test.c, a pointer into the middle of new memory freed or handed out and a copy read
                            after the free; freed_addr_read.c, a freed pointer's address handed to a function that reads
                            it; static_owner_*.c and static_local_owner_free.c, an own pointer of static storage taken
                            with no move, freed twice, returned with no tie and read after a store, a call or a free;
                            lj_handler_leak.c, lj_handler_twice.c and lj_unsplit_overwrite.c, a jump's handler that
                            leaks or frees twice (1.6.126); record_*.c, a local record that holds a borrow read after
                            the free, returned, copied where it outlives the function, and a pointer that it keeps
                            handed to a call; array_elem_*.c, array_init_freed.c, array_record_elem_freed.c and
                            array_nested_elem_freed.c, what the elements of a local array hold; flow_*.c, a parameter's
                            borrow stored where no flow carries it, and what a call of a flow may not hand;
                            arg_dropped*.c, new memory handed to a plain parameter; borrow_stored.c, owner_stored.c,
                            param_stored.c and shadow_store.c name a slot that outlives the function (1.6.127); out_*.c,
                            memory and places through an out-parameter -- strtol's end and strtok_r's save stored where
                            they outlive the string, an allocating function's memory leaked, overwritten or tested by
                            another value, a releaser at a second parameter; struct_moved_handed.c and
                            struct_freed_handed.c, a plain struct handed by its address after a move or a free of its
                            own field; table_owner_*.c, an own field of a global array of records freed through a copy,
                            copied whole and read after a store or a call; extern_call_*.c, a borrow of an own array or
                            an own pointer of external linkage read after a call into another unit; noreturn_switch_*.c
                            and noreturn_cond_arm.c, a switch that a path leaves and a conditional's arm that frees
                            nothing; borrow_into_call_two*.c and borrow_into_call_index.c, a borrow through a pointer to
                            a local pointer and through an index of zero (1.6.128); lj_switch_*.c, what a switch over a
                            setjmp's value refuses still (1.6.129); goto_past_*.c, a declaration that a goto jumps past
                            -- a plain pointer's and an owner's new memory never freed, an owner freed with no value, a
                            for's owner given memory in each pass, a record's own field, an own array, a tied pointer,
                            and a declaration that another path ran (1.6.131);
                            member_by_hand.c, elem_by_hand.c, ptr_by_hand.c, global_by_hand.c and gmember_by_hand.c over
                            ../run/autodrop.pl, a part of an object whose drop drops it, dropped by hand (1.6.137);
                            release_other.c, release_other_local.c, release_unknown.c and release_noptr.c, an owner whose
                            own(fn) names its release given to free, and a release that is no function of a pointer
                            (1.6.138); mixed_*.c, a pointer whose roads hold new memory and a borrow, refused at its
                            free, at getline, at its end, at an overwrite, at asprintf, at its borrow's end, and a
                            road freed beside it (1.6.139); owner_copy_ptr.c, owner_copy_arg.c and owner_copy_param.c,
                            a struct that owns copied by value out of a place that a borrow reaches (1.6.141);
                            tie_cond_arm.c, a conditional of two parameters returned under a tie to one,
                            cond_inner_arm.c, a conditional whose second arm is a block's local, used after the block,
                            and record_moved_held.c, a record moved whole after a function stored a borrow into it
                            (1.6.153); slot_param_store.c and slot_local_dangle.c, a local pointer that names one slot
                            for good, stored through, borrow_into_call_any_index.c, an index of no constant into a
                            pointer to one object, and slot_param_free.c, a pointer read out of a plain slot through a
                            parameter, freed (1.6.155)
test/cpp/abi.list           the C++ fixtures of another machine, a path a line: the cross gate's and the Mac's (1.6.158)
test/cpp/                   the C++ reader's fixtures and the refusals; hidem.cppm for modhidden.cpp; unread_cpp.cpp,
                            an argument taken unread in C++ (0.264, read since 0.270); lit_cpp.cpp, list and map
                            literals beside the lambdas in C++ (0.269); callreplace.cpp, refreplace.cpp,
                            localrefreplace.cpp, tiedrefreplace.cpp, constmethod.cpp, constrefslot.cpp and
                            nullfilledref.cpp, the safety rules of 0.265 to 0.267 in C++ (0.272); callborrow.cpp, a
                            borrow handed to a member function that may replace its owner (0.293); callborrowptr.cpp,
                            callborrowref.cpp, callreplaceptr.cpp and callreplaceref.cpp, the same through a pointer
                            and a local reference (0.303); own_class.cpp, own_alias.cpp, own_namespace.cpp,
                            own_tparam.cpp, own_vtparam.cpp, own_binding.cpp, own_capture.cpp, own_concept.cpp,
                            own_enumclass.cpp and own_pack.cpp, the word own given as a name at the places that C++
                            adds, each refused at its line (0.306); staticns.cpp and staticmember.cpp, an element of a
                            namespace's own array and of a class's static own array member given to an owner with no
                            move (0.307); dropped_new.cpp, dropped_new_array.cpp and dropped_new_nothrow.cpp, C++'s
                            new-expressions thrown away (0.309); freeoprval.cpp, an rvalue for a free operator's
                            W & parameter, refused (1.6.6); cleanup_overload.cpp, a cleanup that names two
                            overloads, refused (1.6.8); ownglobal_left.cpp, a read that a macro's refusal stops in a
                            class, and ownglobal_next.cpp, the read after it, of the reader gate's k172 (1.6.9);
                            refvalue_move.cpp and refcond_move.cpp, a reference bound to a value whose initializer
                            moves an owner, refassign_escape.cpp and refstep_escape.cpp, a local returned through an
                            assignment or a prefix ++, callborrowcomma.cpp, callreplacecomma.cpp,
                            callreplacerefcomma.cpp and itercomma.cpp, the borrow rules through a comma, and
                            refownelem.cpp, an own array's element assigned as a place, refused by name (1.6.13);
                            nsleak.cpp, nsleakclass.cpp, nsleakanon.cpp, nsleakextc.cpp, nsflow.cpp, nsstatret.cpp
                            and nsstaticwrite.cpp, a namespace's and an `extern "C"' block's functions, which the check
                            never walked (1.6.16); noreturnreturn.cpp, noreturnmember.cpp, noreturnend.cpp,
                            noreturnnxend.cpp, noreturnanon.cpp and noreturnoverload.cpp, a function declared
                            [[noreturn]] that returns, in clang++'s words, lj_dtor.cpp, lj_dtor_block.cpp and
                            lj_dtor_out.cpp, a longjmp over a destructor, and lj_throw_write.cpp, a pointer stepped
                            before a throw whose handler jumps (1.6.17); deleted_twice.cpp and deleted_read.cpp, a plain
                            pointer deleted twice and read after its delete (1.6.32); va_ambiguous.cpp and
                            va_ambiguous_member.cpp, a call that an overload with an ellipsis and its plain twin both
                            fit, in clang++'s words, and va_few_qualified.cpp, a qualified call of too few arguments
                            beside them (1.6.38; a static one's value builds since 1.6.57); complit_static.cpp, a
                            compound literal's storage class, refused (1.6.39); defctor_*.cpp, dtor_*.cpp, ctor_*.cpp,
                            delalone_*.cpp, delmember_two.cpp and delqual_overload.cpp, an object whose default
                            constructor or destructor is not there, a constructor's parts that no initializer names and a deleted function named
                            alone, each refused in clang++'s words (1.6.55); classref_*.cpp, lambdaref_*.cpp,
                            objref_*.cpp and tmplref_*.cpp, a non-const lvalue reference that its argument does not bind,
                            of a class, a closure, an object's operator() and a template, ambig_*.cpp, the ambiguous calls
                            of defaults and of twins, dtorcall_*.cpp and newtemp_dtor.cpp, a call's result whose
                            destructor is not there, and aggmember_*.cpp, an aggregate's member with no item, each
                            refused in clang++'s words (1.6.56); alias_missing.cpp, an alias of an Itanium name that the
                            program does not define, for the driver gate, and variadiclambda_ptr.cpp, a lambda with an
                            ellipsis converted to a pointer, refused (1.6.58); errattr_call.cpp, the same call in C++,
                            for the driver gate, and noconv_*.cpp, reccast_*.cpp and plainclass_*.cpp, a value of no
                            conversion by its site, a class's value cast to what is no class, and a scalar for a class
                            with no constructor of it, each refused in clang++'s words (1.6.59); unknowntype_*.cpp, a
                            type name that nothing declares, classarg_*.cpp, a class for a parameter of another class
                            that no constructor of it takes, incomplete_local.cpp and incomplete_global.cpp, a variable
                            of a class declared and not defined, and memberref_line.cpp, a member's reference words at
                            the call's line, each refused in clang++'s words (1.6.60); ambigrank_*.cpp, two overloads
                            whose arithmetic conversions of an argument are of one rank, incomplete_param.cpp,
                            incomplete_ret.cpp, incomplete_sizeof.cpp, incomplete_new.cpp and incomplete_elab.cpp, an
                            incomplete type's parameter, result, sizeof, new and elaborated name, and typedefaka_*.cpp,
                            a typedef's name with its (aka ...), each refused in clang++'s words (1.6.61);
                            valueinit_*.cpp, a parenthesized T() of a class whose default constructor is not there, of
                            an array type and in a default argument, refmember_*.cpp, a braced list that gives an
                            aggregate's reference member no item, uniondefault_*.cpp and uniondtor_*.cpp, a union's
                            default constructor and destructor by its variant members, vbasedefault_*.cpp, an indirect
                            virtual base with no default constructor, and constexprmember_*.cpp, a class's constexpr
                            member with no initializer or not static, each refused in clang++'s words (1.6.62);
                            unknownname_*.cpp, a type name that nothing declares behind a pointer, a reference, a
                            signature, a member, a typedef, a cast, a new-expression, a template's argument, a scope and
                            a lambda's parameter, each refused in clang++'s words (1.6.63); ptrconv_*.cpp, a void
                            pointer for another pointer and a pointer that drops a qualifier, at a nested level too, at
                            an initializer, an assignment, a return, a member's initializer, an aggregate's braced
                            member and a call, and a member function's argument that its parameter does not take by its
                            type, through an object, a pointer, this, a qualified call and an overload set, and
                            unknownname_obj*.cpp, unknownname_local*.cpp, unknownname_fnnew.cpp,
                            unknownname_memberscast.cpp and unknownname_blockalias.cpp, a name that names no type where
                            only a type can stand and a block's alias of a name that nothing declares, each refused in
                            clang++'s words (1.6.64); defpart_*.cpp, what the default constructors' rules left: a class
                            by its qualified name or its template-id, a member's, a static's and a constructor's default
                            argument, a default member initializer at its line, a braced list for a parameter, elided
                            braces, an inherited constructor that a part deletes, and a construction that no constructor
                            takes, each refused in clang++'s words (1.6.65); classcast_*.cpp, a class's value cast to
                            another class that nothing converts, by a functional, a static and a C-style cast, its name
                            bare, qualified, global and nested, castname_*.cpp, a class's value cast to a scalar through
                            a typedef, a class's typedef, a namespace's, a decltype, and a floating value to a class's
                            typedef of a pointer, fnptr_*.cpp, a void pointer for a pointer to a function and a function
                            for a void pointer, and a function with no noexcept for a pointer to one, at an initializer,
                            an assignment, a return and a call, and tmplptr_*.cpp, a template's pointer parameter that
                            its argument does not fit, free and member, each refused in clang++'s words (1.6.66);
                            blktd_*.cpp, a block's typedef and alias by the names they give -- at an initializer, an
                            assignment, a cast, a const object, a void and a class's variable, a file's typedef of void
                            and of an incomplete class, a source, a chain of them, a lambda's body, an inner block's
                            typedef of the name, a return, a pointer to a function, a local class, a function template's
                            instance and an array --, ptrfp_*.cpp, a pointer, an array and a function for a floating
                            place, aggitem_*.cpp, an aggregate's item for its member's type, objcall_*.cpp, a call that
                            no operator() of a closure or a class takes and one of a class that has none, and
                            tmplsite_*.cpp, a site's words in a deduced function template's instance, each refused in
                            clang++'s words to the end of its line (1.6.67); ptrop_*.cpp, C++'s built-in operators over
                            a pointer -- two added, one less another of an incompatible type, compared with an integer,
                            a bool, an enumerator, zero and a distinct pointer, a pointer to void or to a function in
                            arithmetic, nullptr, a compound assignment, in a member, a parameter, an array, a lambda and
                            a template's instance --, voidzero_*.cpp, a written (void *)0 for a pointer at an
                            initializer, a call and a return, blkunknown_*.cpp, a block's typedef of a name that nothing
                            declares, tmplobj_star.cpp, an object's name and a * as a template's argument,
                            blktd_incomplete.cpp and blktd_incsizeof.cpp, a block's typedef of a class declared only,
                            and objcall_convptr.cpp, a call of an object whose conversion is to no pointer to a
                            function, each refused in clang++'s words to the end of its line (1.6.68); ptrop2_*.cpp,
                            C++'s operators over a pointer whose operand is a call -- the program's function, a member,
                            a template's instance, a lambda's, a pointer's, an auto function's, a C function's --, a
                            conditional, another operator, a unary minus, a namespace's name and a file's, a namespace's
                            and a block's auto of a name, a typedef's name with its aka, and the steps and compound
                            assignments of a pointer to void or to a function, lamthis_*.cpp, a lambda that captures
                            this where there is none -- an inner lambda in an outer one, by name, by *this and by a
                            default, three levels deep, a generic lambda's member call, a static member function's
                            lambdas --, tmplconst_*.cpp, a template instance's write of a const and of a read-only
                            place, convrank_*.cpp, two conversions of one rank after a class's conversion function, and
                            arrmember_default.cpp, the default construction of a class whose array member's class has no
                            default constructor, each refused in clang++'s words to the end of its line (1.6.69);
                            usebefore_*.cpp, a name that a body uses before any declaration of it -- a call, a value, an
                            address, an enumerator and a class's name, in a free function, a global's and a static
                            member's initializer, a default argument, a default member initializer, a constructor's
                            initializer, a lambda, an out-of-class member, a namespace's function, a template's call of
                            literal arguments, a member function after a member template and a format macro's argument
                            --, and lamthis_uneval20.cpp, a lambda that captures this in an unevaluated operand, each
                            refused in clang++'s words to the end of its line (1.6.70); lamthis_generic.cpp and
                            lamthis_alias20.cpp, a generic lambda's instance and an alias's decltype that name a member
                            where there is no this, ptrop3_*.cpp, C++'s operators over a pointer whose operand is an
                            assignment, a comma, an auto of a call and a class's static member, voidobj_*.cpp, a void
                            value for a file's and a block's object's operator(), its class by its elaborated name,
                            usebefore_tmplval.cpp and usebefore_tmplvalfn.cpp, a template's values before their
                            declaration, and depcall_*.cpp, a template's dependent call that neither lookup finds, each
                            refused in clang++'s words to the end of its line (1.6.71); seen_adl.cpp, a call that only
                            an overload declared later takes, usingtie.cpp and adltie.cpp, two of a using-declaration's
                            and an argument's namespace's set that rank alike, voidobj_ns.cpp, voidobj_member.cpp,
                            voidobj_arrow.cpp and voidobj_classmember.cpp, a void value for a namespace's object's and a
                            member's operator(), and lamthis_dauto.cpp, a decltype(auto) lambda's generic lambda that
                            names a member where there is no this, each refused in clang++'s words to the end of its
                            line (1.6.72); fnptr2_*.cpp, a function of another type for a pointer to a function at each
                            site and as a member's argument, autodiff_*.cpp, the declarators of one auto that deduce two
                            types, closures among them, autoinit_*.cpp, an auto with no initializer, in its own
                            initializer and over a list of two element types, and automember_*.cpp, an auto non-static
                            member, each refused in clang++'s words to the end of its line (1.6.73); callobj_*.cpp, a
                            call of an object that is no function -- a local, a global, an enumerator, a class's
                            enumeration, a member, a base's, a parameter, a pointer, a text and a macro's name beside an
                            enumerator and a member --, nullfor_*.cpp, a null pointer for no pointer at an initializer,
                            an assignment, a return, a call, a member, an element and a global, and in a template's
                            instance, nullop_*.cpp, a null pointer in arithmetic, in an ordered comparison of two, under
                            a unary operator and beside a class or an enumeration with no operator of its own,
                            nullarg_*.cpp, a null pointer for a member's scalar parameter, ptrint_*.cpp, a pointer for
                            an array's element, a global and a default member initializer, nsredef_*.cpp, a namespace's
                            second definition, doline_*.cpp, a do's condition at its own line, and
                            ginit_undeclared*.cpp, a global's initializer that names what nothing declares, each refused
                            in clang++'s words to the end of its line (1.6.74); narrow_*.cpp, a narrowing conversion in
                            a braced list -- a floating value for an integer, a pointer for a bool, a constant that the
                            target does not hold and a value of no constant -- at each site, each refused in clang++'s
                            words to the end of its line (1.6.75); rvaddr_*.cpp, retmis_*.cpp, dupcase_*.cpp,
                            jump_*.cpp, redef_*.cpp, negarr_*.cpp, memref_*.cpp, arrassign_*.cpp, constthis_*.cpp,
                            abstract_*.cpp, delete_*.cpp, boolstep_*.cpp and autotwice_*.cpp, the address of an rvalue,
                            a return against its function's result, a case value twice, a jump with no target, a name
                            declared twice, an array of a negative size, a member that its object's type does not have,
                            an array assigned, a const object's non-const member, an abstract class's object, a delete
                            of no pointer, a bool's step and an auto result deduced twice, each refused in clang++'s
                            words to the end of its line (1.6.76); spec_*.cpp, a class's bases' and members' specifiers
                            -- final, virtual, override, static, const, explicit, mutable, a pure member, a
                            constructor's and a destructor's value, a non-member's const --, lab_*.cpp, a switch's
                            labels and a label twice, and decl_*.cpp, an array of functions, a function that returns an
                            array, a block's extern with an initializer and register, each refused in clang++'s words to
                            the end of its line (1.6.77); redef_*cond.cpp, redef_ifinit.cpp, redef_ifelse.cpp,
                            redef_ifcondelse.cpp and redef_rangefor.cpp, a condition's or an init-statement's name
                            declared again in its body, autotwice_member.cpp, abstract_param.cpp, abstract_mparam.cpp
                            and retonly_decl.cpp, a member's auto deduced twice, an abstract class's parameter and
                            functions that differ in their result alone, each refused in clang++'s words to the end of
                            its line (1.6.78); caserange_*.cpp, igoto_*.cpp, goto_vla.cpp, jumpinit_*.cpp and
                            narrowbrace_*.cpp, GNU's case ranges' and labels as values' faults, a jump into an
                            initialization's, a cleanup's or an array's scope, and a braced mem-initializer's and
                            functional cast's narrowing, each refused in clang++'s words to the end of its line
                            (1.6.79); narrowbrace_typedef.cpp, narrowbrace_decltype.cpp and
                            narrowbrace_typedefconst.cpp, a braced cast through a type's name and a decltype that
                            narrows, nullop_member.cpp and nullop_memberref.cpp, a member operator's parameter for
                            nullptr, and jumpinit_deadif.cpp, a jump past an initialization into a dead if's branch,
                            each refused in clang++'s words to the end of its line (1.6.80); builtin_fewer.cpp,
                            builtin_count.cpp, builtin_param.cpp, builtin_record.cpp, builtin_fpclass.cpp,
                            builtin_compare.cpp, builtin_overflow.cpp, builtin_align.cpp and builtin_elemtypes.cpp,
                            clang's builtins called with another count or misfit operands, each refused in clang++'s
                            words to the end of its line (1.6.81); closedir_twice.cpp and dlclose_twice.cpp, a directory
                            and a handle closed twice, and constthis_*.cpp, a const object's non-const member by an
                            alias's and a typedef's name, through a const member, a class template's and the library's
                            pair's, and in a function template's instance at the body's line, each refused in clang++'s
                            words to the end of its line (1.6.83); deleted_interior.cpp, a delete of a pointer into the
                            middle of new memory (1.6.128); mutableown_plain.cpp and mutableown_borrow.cpp, an own
                            member that is not mutable written in a const member function and a borrow read after a
                            const call that may replace a mutable owner, tiethis_grow.cpp and tiethis_leaves.cpp, a
                            member function's tied result read after a call that may replace its field and returned out
                            of its object's function, new_record_fresh.cpp, new memory in a record stored into new
                            memory, and anonunion_type.cpp and anonunion_enum.cpp, a type declared in an anonymous union
                            (1.6.129); step_pre_struct.cpp and step_post_struct.cpp, a step over a plain struct, refused
                            in clang++'s words (1.6.130); anonunion_static.cpp, an anonymous union at namespace scope
                            that is not static, refused in clang++'s words (1.6.131); anonunion_capture.cpp,
                            anonunion_capturelist.cpp and anonunion_captureline.cpp, a lambda that names a member of a
                            block's anonymous union, staticcap_val.cpp and staticcap_ref.cpp, a static local in a
                            capture list, localref_temp.cpp, localref_decltype.cpp, localref_unrelated.cpp,
                            localref_drops.cpp, localref_call.cpp, localref_rref.cpp, localref_class.cpp,
                            localref_classtemp.cpp and globalref_temp.cpp, a reference's initializer that the reference
                            does not bind, each refused in clang++'s words (1.6.132); refbind_*.cpp, a reference's
                            binding at the sites beside a declaration -- a return's value, a local returned by its name
                            at C++23, a member reference's initializer and its default member initializer, an
                            aggregate's item, a reference parameter's default argument, an init-capture, a static cast,
                            a structured binding by auto & over a value --, a class's value for a reference, and a
                            default that binds a reference member to a temporary in a constructor, and autoref_*.cpp, a
                            write through an auto reference to a const place, each refused in clang++'s words (1.6.133);
                            refcall_*.cpp, a call's class value for a non-const lvalue reference by the function that
                            the call chose -- an overload's, a member function's, an operator's, a return's, a derived
                            class's and another class's --, refclass_unrelated.cpp, refclass_unrelatedptr.cpp and
                            refbind_classother.cpp, an lvalue and a prvalue of another class, constbind_*.cpp and
                            bind_constobj.cpp, a write through a name of a const structured binding, dmitemp_*.cpp, an
                            object that an implicit default constructor makes where a default binds a reference member
                            to a temporary, rrefcopy_*.cpp, a copy of a class or a plain struct with a member of rvalue
                            reference type, refmember_constwrite.cpp and refmember_constwritearrow.cpp, a write through
                            a plain struct's reference member to const, and anonbits_capture.cpp and
                            anonbits_capturelist.cpp, a lambda that names a bit-field of a block's anonymous union, each
                            refused in clang++'s words (1.6.134); refvoid_auto.cpp, an auto reference to a void
                            function's call, and refforward_lvalue.cpp, a member of std::forward of an lvalue for an
                            rvalue reference, each refused in clang++'s words (1.6.135);
                            dropclass_local.cpp and dropclass_dtor.cpp, a member that its class's destructor destroys,
                            dropped by hand by a local's code and by the destructor's body (1.6.137); spec_nmrefq.cpp and
                            spec_nmconstref.cpp, a free function's ref-qualifier, refused in clang++'s words (1.6.146);
                            explicit_none.cpp, an explicit instantiation that no instance fits, in clang++'s words,
                            explicit_plain.cpp, one of no template, refused by name, and friend_value.cpp, a friend
                            declared only in its class named as a value, in clang++'s words (1.6.148);
                            spec_nmdecl.cpp and spec_nmdeclref.cpp, a free prototype's method qualifiers, refused in
                            clang++'s words (1.6.150); volfree.cpp and volfreedecl.cpp, a free function's volatile,
                            hidfriend_conv.cpp and hidfriend_none.cpp, a friend that no argument's class finds,
                            refother_rref.cpp and refother_const.cpp, a reference to a record bound to another record
                            that nothing converts, anonunion_capturelines.cpp, an anonymous union's member named in a
                            lambda's statement of several lines, volobj_one.cpp, volobj_two.cpp and volobj_ptr.cpp, a
                            volatile object's member that is not volatile, and volfreeproto.cpp, a free prototype's
                            volatile, each refused in clang++'s words (1.6.152); cvamb_plain.cpp and cvamb_arg.cpp, two
                            members whose qualifiers do not order, convref_scalar.cpp and convref_ctor.cpp, a reference
                            to a class through a conversion to a scalar, each refused in clang++'s words, ctorva_twin.cpp,
                            a constructor with an ellipsis beside one of its parameters, refused by name, and
                            xvalue_member_ptr.cpp, held_unique_ptr.cpp, held_copy.cpp, held_generate.cpp,
                            slot_computed.cpp and dtor_throw_delete.cpp, a pointer to a scalar's xvalue, a member stored
                            through a smart pointer, a holder's copy, std::generate, a slot named for good and a
                            throwing destructor's delete, each refused by the safe part (1.6.155); nxerr_call.cpp, a
                            call of a noexcept function that GCC's error attribute marks, unionlib_default.cpp and
                            unionlib_dtor.cpp, a union's variant member of a library class, narrowpack_member.cpp, a
                            braced pack's narrowing, narrowinst_decl.cpp and narrowinst_pack.cpp, a narrowing in a
                            function template's instance at its line, each refused in clang++'s words, and
                            libredef_static.cpp, a static function of a library header defined again, for the driver
                            gate (1.6.156); libmember_default.cpp, a library class's member with no default constructor,
                            excess_line.cpp, an excess item at its line, errattr_libclass.cpp and errattr_libref.cpp, GCC's
                            error over a library class's parameter by the demangled symbol, and ptrop_libinst.cpp, a
                            library instance's pointer beside a pointer of another type, each refused in clang++'s words,
                            and anonconst_aka.cpp, an unnamed const record's typedef, and nsheader_clash.cpp over
                            nsheader_h.h, a redefinition in a header put in a namespace's braces, for the driver gate
                            (1.6.157); bitfield_anon.cpp, a bit-field of a record of no name, anonenum_scoped.cpp and
                            anonenum_bare.cpp, an enumerator of an enumeration of no name for another enumeration, each in
                            clang++'s words, and arrargs.cpp, arrays for a template's pointer parameter by clang++'s
                            symbols, for the driver gate (1.6.159); mathcalls_ir.cpp, the C library's math functions declared
                            extern "C", their calls as clang++'s, a noexcept function's among them, for the driver gate
                            (1.6.162); alignold_new.cpp, alignold_delete.cpp and alignold_array.cpp, an over-aligned new and
                            delete below macOS 10.13, in clang++'s words, for the driver gate (1.6.164); nxterminate_ir.cpp, a
                            noexcept function's handler, its IR as clang++'s with no header, for the driver gate (1.6.165);
                            fmtdarwin.cpp and fmtamount.cpp, a scoped enumeration's argument, its pointer and its star amount
                            in a format, and hascattr.cpp, C's attribute test defined by the program in C++, for the driver
                            gate (1.6.166); memwritten.cpp and memplaces.cpp, a memory builtin's size word by the name that
                            the program wrote, in a template, a lambda, a member function and a global's initializer too,
                            chkdirect.cpp, a direct call of the library's __memcpy_chk and __sprintf_chk, no builtin's, and
                            macrowords.cpp over ../c/macrowords.h, the words of what a macro of the program writes in C++,
                            unknownattrs.cpp over ../c/syslib/include/lk_attrs.h, the attributes that clang++ does not
                            know, and attrsubjects.cpp and attrsubjects3.cpp, an attribute's words by its subject in C++
                            and the shapes of which no subject is told, for the driver gate (1.6.167); cfgknown.cpp,
                            what clang++'s CFG knows of a condition, a constant alone, for the driver gate (1.6.168);
                            attrscopes.cpp, an attribute's subject in a namespace, a linkage specification and a class,
                            and attrscopes2.cpp, the shapes that the walk leaves in C++, for the driver gate (1.6.169);
                            macdeprecated.cpp over ../c/syslib/include/lk_macstdio.h, a deprecated function of C linkage
                            in C++, its note in the header with the macro's, fmtargfn.cpp over lk_intl.h, a format
                            through format_arg in C++, fmtenumpromo.cpp, a C++ enumeration of no written type held at
                            its promoted type on three targets, and valistnames.cpp, a parameter of the variable
                            argument list's type in a symbol on four targets, for the driver gate (1.6.170);
                            symnet_decls.cpp, symnet_adjust.cpp, symnet_typedefs.cpp, symnet_members.cpp,
                            symnet_tmpl.cpp, symnet_tmpl2.cpp, symnet_explicit.cpp, symnet_inline.cpp,
                            symnet_memptr.cpp, symnet_scoped.cpp, symnet_names.cpp, symnet_paths.cpp and
                            symnet_blockext.cpp, 13 nets
                            of declarations, and symnet.syms, clang++'s symbols of them by test/symnet.sh, for the
                            driver gate (1.6.171); symnet_under.cpp, names that begin with underscores,
                            symnet_explicit2.cpp, explicit instantiations by a declarator alone, and symnet_nsobjs.cpp,
                            a namespace's objects, 16 nets and 257 symbols; qualuse_global.cpp, qualuse_ns.cpp,
                            qualuse_value.cpp, qualuse_deep.cpp, qualuse_member.cpp and qualuse_count.cpp, a qualified
                            name before its declaration and a qualified call that saw one overload,
                            explicit_member_none.cpp and explicit_member_plain.cpp, an explicit instantiation that
                            names no template's member, instfault_arrow.cpp, instfault_value.cpp, instfault_nested.cpp
                            and instfault_array.cpp, an instance's fault at the template's member's line where a use
                            asks it complete, mutable_const.cpp, a write of a member that is not mutable through a
                            const object, and autodiff_ns.cpp and autodiff_ptr.cpp, the pointers of one auto that deduce
                            two pointees, each refused in clang++'s words; constwords.cpp, C++'s objects of static
                            storage word by word against clang++'s IR, and externinit.cpp, extern definitions that the
                            run time makes with clang++'s warning of each that is not const, for the driver gate
                            (1.6.172); ownbuiltins.cpp, builtins' names of C++ linkage, a namespace's and a class's,
                            machosec.cpp, a class's static member's section that Mach-O refuses, depnested.cpp over
                            ../c/syslib/include/lk_depouter.h, the nested header's deprecated function of C linkage, and
                            aftererr_tok.cpp, the words around an error of the file's tokens, for the driver gate
                            (1.6.173); alignargs.cpp, an alignment's argument that clang++ refuses, with its notes of the
                            constant evaluation, and the forms that it takes, for the driver gate (1.6.175); thisret.cpp,
                            constructors and destructors whose result is this on Apple's arm64, held to clang++'s result
                            types on four targets and run, for the driver gate (1.6.177); cpvoid.cpp, fnattrobjs.cpp,
                            attrfptr.cpp, predefredef.cpp and predefnotes.cpp, the C fixtures' twins, for the driver gate
                            (1.6.179); fptypes.cpp, fpargs.cpp and wideconv.cpp, the C fixtures' twins, and tagalone.cpp, a
                            tag's declaration alone in clang++'s words, for the driver gate (1.6.180); fnargs.cpp and twofns.cpp, the C
                            fixtures' twins, tyhere.cpp, a function type's attribute on C++'s objects and parameters, depobjs.cpp,
                            C++'s deprecated objects, deptypedefs.cpp, objects of a deprecated typedef, and libtypes.cpp, the C
                            fixture's twin, for the driver gate (1.6.181); escrange.cpp and sizeoflits.cpp, the C fixtures'
                            twins, uchars.cpp, two Unicode character types mixed, and volsteps.cpp, C++20's step of a
                            volatile object, for the driver gate (1.6.182); switchconst.cpp, the C fixture's twin, and volsigs.cpp, C++20's volatile
                            parameter, result and assignment's result, for the driver gate (1.6.183); commas.cpp, the C
                            fixture's twin, for the driver gate (1.6.184); logicfolds.cpp, the C fixture's twin, for the driver
                            gate (1.6.185); missstop.cpp is test/c/missstop's ms2cpp.cpp (1.6.186)
test/cpp/link/              the C++ ABI checks of the C++ gate and the cross gate: abi_helper.cpp, memptr_helper.cpp and
                            byval_helper.cpp built by clang++, abi_main.cpp, memptr_main.cpp and byval_main.cpp by
                            cicilang++, abi.h, memptr.h, byval.h; the C++ gate's two units, units_a.cpp and units_b.cpp
                            over units.h, both by cicilang++, units.expect; names_helper.cpp by clang++ and
                            names_main.cpp by cicilang++ over names.h, the program's own functions by their Itanium names
                            both ways (1.6.140), a method of each ref-qualifier among them (1.6.146); specials_helper.cpp
                            by clang++ and specials_main.cpp by cicilang++ over specials.h, a class's constructors,
                            destructors, operators and conversion function both ways, the cross gate's too (1.6.147);
                            insts_helper.cpp by clang++ and insts_main.cpp by cicilang++ over insts.h, templates'
                            explicit instances, friends, allocation functions, static data members and a namespace's
                            objects both ways, the cross gate's too; locals.cpp, the local names' symbols that clang++'s
                            and cicilang++'s objects define; localsame_a.cpp and localsame_b.cpp, two units' local
                            classes of one symbol (1.6.148); tables_helper.cpp by clang++ and tables_main.cpp by
                            cicilang++ over tables.h, the program's tables by the key function, a template's instance's
                            and functions over a template's instances both ways, the cross gate's too, and the tables
                            that the main unit's object defines against clang++'s (1.6.149), the groups of secondary
                            tables and of virtual bases among them; statics_helper.cpp by clang++ and statics_main.cpp
                            by cicilang++ over statics.h, static member functions' addresses compared (1.6.150);
                            vtts_helper.cpp by clang++ and vtts_main.cpp by cicilang++ over vtts.h, each compiler's base
                            variants handed the other's VTT, and the VTTs that the main unit's object defines, and
                            thunks_helper.cpp by clang++ and thunks_main.cpp by cicilang++ over thunks.h, the tables of
                            each over the other's overrides through the thunks' Itanium names, the cross gate's too
                            (1.6.151); covthunks_helper.cpp by clang++ and covthunks_main.cpp by cicilang++ over
                            covthunks.h, covariant overrides through each other's tables by the `_ZTc' thunks, the
                            cross gate's too (1.6.152); chains_helper.cpp and
                            chains_main.cpp over chains.h, a chain of virtual bases, its constructors in either
                            compiler's unit (1.6.259); odr_helper.cpp by clang++ and odr_main.cpp by cicilang++ over
                            odr.h, a header's inline functions' static locals and closures, one in the program at -O2
                            (1.6.155); inline_a.cpp and inline_b.cpp, the inline functions and the in-class members of
                            a .cpp file in two units, both by cicilang++ and the second by clang++, a declared function
                            over std::string & and a noexcept function by their Itanium symbols, and libredef_a.cpp and
                            libredef_b.cpp, two units of one command over <byteswap.h> and <cstdint>, the second's
                            static function of <byteswap.h>'s name no clash, for the driver gate (1.6.156); internal_a.cpp and internal_b.cpp, two units' static objects, arrays, functions and
                            templates of one name, the instances over them each unit's own by clang++'s `L_ZL' symbols, by two
                            commands and by one, and static members as arguments by clang++'s symbols (1.6.165);
                            params_helper.cpp by clang++ and params_main.cpp by cicilang++ over params.h, a parameter's
                            adjusted type, an inline namespace's names, a member template's explicit instances and
                            templates over a template-id of a value parameter both ways, the main unit's 42 symbols
                            against clang++'s, the cross gate's and the Mac's too; blockext_a.cpp and blockext_b.cpp, a
                            block's extern objects and functions that another unit defines, by one command and by two
                            in the driver gate and with clang++'s second unit in the C++ gate (1.6.171); keytab_main.cpp
                            by cicilang++ with keytab_helper.cpp by clang++ and by cicilang++ over keytab.h, a class
                            whose key function the other unit defines, one table in the program, the cross gate's and
                            the Mac's too; externdef_a.cpp and externdef_b.cpp, extern definitions that the run time
                            makes, a namespace's by its Itanium name, linked with clang++'s units both ways in the
                            driver gate (1.6.172)
test/cpp/run/               C++ programs built and run: NAME.cpp, .expect, .flags, .stdin, .needs; bag.h, hunit.h,
                            ppinclude.h, basem.cppm and mathm.cppm (for modules.cpp), embed26.txt; hdrmacro.h and
                            hdrmacro2.h, of hdrmacro.cpp (0.268); opcpp.cpp over ../../c/run/topers.pl, operators on
                            instances in C++ (0.270); borrowkeep.cpp, and elemborrowpp.cpp over
                            ../../c/run/tvector.pl, what the safety rules let C++ keep (0.272); ccllibclass.cpp over
                            <vector.pl>, classes that hold an instance's object, born zero (0.297);
                            borrowptrok.cpp, what the rules of 0.303 keep through a pointer and a reference (0.303);
                            staticscoped.cpp, a namespace's own array and a class's static own array member, their
                            elements taken by move() (0.307); inplace.cpp over inplace_ns.h, an #include inside a
                            namespace's braces, its file's text in place, and in a linkage specification's (0.310);
                            unaryplus.cpp and unarypluslambda.cpp, C++'s unary + (1.6.1); autoptrdiff.cpp, a pointer
                            plus an auto difference of two pointers, libc++ 22's __to_buffer (1.6.1);
                            scopedtypes.cpp, GNU's __typeof__ of a block's object (1.6.2); freeopbin.cpp and
                            freeopenum.cpp, a free operator taken only where its parameters take the operands, over a
                            class and over an enumeration (1.6.6); cleanupcpp.cpp and ctordtorcpp.cpp, GCC's cleanup,
                            constructor and destructor attributes in C++ (1.6.8); ownglobalcpp.cpp, a program's own
                            format, print, println and clone in C++, its classes' members among them (1.6.9);
                            hardening.cpp, libc++'s fast hardening mode over its three trees, and trapscpp.cpp, the
                            traps in C++ (1.6.10); lvalues.cpp, a comma, an assignment and a prefix step as lvalues,
                            and dropassignref.cpp over ../../c/run/autodrop.pl, an assignment over an object that
                            its scope drops, as a place (1.6.13); throwarm.cpp, conditionals with a throw arm, their
                            types, values and value categories, and voidkept.cpp, what the void values' rules keep in
                            C++ (1.6.14); noreturncpp.cpp, calls that do not return and loops that do not end in C++
                            (1.6.15); nsfunctions.cpp, what is right in a namespace's and an `extern "C"' block's
                            functions (1.6.16); noreturnthrow.cpp, a throw that ends its path, and [[noreturn]]
                            functions that throw, rethrow, abort or loop (1.6.17); decltypemember.cpp, decltype((E)) of a
                            member access over any object, dautoinst.cpp, a function template's deduced results,
                            visitlambda.cpp, std::visit over generic lambdas, nsaliases.cpp, namespace aliases over the
                            names that two namespaces declare, and constexprusing.cpp, a using in a constant evaluation
                            and a vector grown there (1.6.21); adljoin.cpp, an argument's namespace's overloads ranked
                            with the ordinary ones and a parenthesized callee, blockdecls.cpp, a block's declarations
                            of a function and a local class defined in its object's declaration, refplaces.cpp, places
                            through references, GNU's conditional and a cast to a decltype type, and constexprvars.cpp,
                            constexpr variables and the folds' conversions (1.6.22); refvalues.cpp, values read through
                            local references and returned, and unreachcpp.cpp, the program's __builtin_unreachable()
                            (1.6.23); constmembers.cpp, what a const member function writes, and constexprptrs.cpp,
                            constexpr pointers, const pointers (1.6.24); jumptemps.cpp, jumps past what the desugaring
                            declares (1.6.25); castcalls.cpp, the casts, the qualified calls, the defaults and the
                            ellipses beside 1.6.26's refusals, and qualthis.cpp, members named with their class in
                            lambdas that captured this (1.6.26); qualshadow.cpp, qualified calls beside locals of
                            their names, qualnames.cpp, qualified calls that name something, ljlocals.cpp, longjmps out
                            of frames with C++ locals that run nothing, and staticmt.cpp, static member templates
                            (1.6.27); decltypebraced.cpp, a braced cast to a decltype type, and lambdauneval.cpp,
                            unevaluated operands that name a member with no object (1.6.31); lambdastatics.cpp, static
                            member functions, a base's among them, called bare in a lambda that captured nothing
                            (1.6.33); qualglobal.cpp, qualified calls beside a local pointer of their name, and a local
                            pointer beside the file's overloads of its name (1.6.34); varoverload.cpp, overloads with an
                            ellipsis beside their plain twins, free and members, overloads declared before their
                            definitions, and static overloads named with their class as values (1.6.38); nsvalues.cpp,
                            a namespace's overload sets named as values (1.6.39); gnuattrscpp.cpp, GCC's weak, section and
                            an extern "C" alias in C++ (1.6.40); defaultctors.cpp and
                            defaultctors17.cpp, the default constructors and destructors that 1.6.55's rules keep, and
                            uniondefaults.cpp, unions' default member initializers (1.6.55); arrayprvalues.cpp, an
                            array's prvalue by its type's name, aggconstructs.cpp, aggregates whose members construct
                            and their default member initializers, and overloadfits.cpp, what 1.6.56's reference rules
                            and ambiguities keep (1.6.56); staticvavalues.cpp, static member functions with an ellipsis
                            named as values, and staticfnptrs.cpp, static pointers to functions and to members, defined
                            out of their classes and called, and a base's statics through a derived class (1.6.57);
                            aliasmangled.cpp, GCC's alias of the Itanium names of the program's functions, objects and
                            statics, and variadiclambdas.cpp, lambdas with an ellipsis (1.6.58); convkept.cpp, what the
                            rules of a value of no conversion, of a class's cast and of a scalar for a class keep
                            (1.6.59); typeskept.cpp, the type names that the rule of an unknown type name keeps, and
                            classkept.cpp, what the rule of a class for another class's parameter keeps (1.6.60);
                            tieskept.cpp, what the rule of two conversions of one rank keeps (1.6.61); valueinits.cpp,
                            what the rules of a value-initialization, of a braced list's reference members, of a union's
                            and of a virtual base's default constructor keep, and newlists.cpp, a braced new of a class
                            with an initializer-list constructor (1.6.62); typeskept2.cpp, the names that the rule of a
                            type name that nothing declares keeps where the program writes a type, and
                            outofclassnames.cpp, the names of members defined out of their class, looked up in it
                            (1.6.63); ptrconvkept.cpp, what C++'s pointer conversions keep -- a qualification conversion
                            at a nested level, a pointer for a void pointer and for one of more qualifiers, a derived
                            class's pointer, a string literal for a char pointer, NULL, the member calls that fit, a
                            member template beside a member, a base's member through a using-declaration --, and
                            ctextcpp.cpp, a macro file's C text in a C++ program, which keeps C's conversions, and
                            typeonlykept.cpp, the types after new, in a named cast and in an alias that the rule of a
                            name that names no type keeps (1.6.64); defaultkept.cpp, what the rules of 1.6.65 keep:
                            qualified classes and template-ids, a C++17 aggregate given braces, members' default
                            arguments, default member initializers, braced lists for a parameter, elided braces,
                            inherited constructors and a library class's constructor (1.6.65); castkept.cpp, what the
                            rules of 1.6.66 keep: casts of a class's value that convert, casts to a base that constructs
                            nothing, the class's own value, casts through a typedef, a scoped name and a decltype, the
                            conversions of a pointer to a function, a template's pointer parameters that their arguments
                            fit, and an inherited constructor that takes no argument (1.6.66); typedefkept.cpp, what the
                            rule of a block's typedef keeps: a block's typedef and alias used as a type, in a cast, in
                            sizeof, in new, as a template's argument beside its target, in a lambda's parameter and
                            body, in a template's instances, of a local class and of a pointer to a function, an inner
                            block's typedef of the name, a decltype's, a library's class's and a template instance's, a
                            functional cast through one, and calls of objects through a base's, a member template's and
                            a generic closure's operator() (1.6.67); ptropskept.cpp, what the rule of C++'s operators
                            over a pointer keeps -- a pointer less one of its type or of another qualification, a
                            pointer and an integer, a bool or an enumerator, the null pointer constants compared, a
                            class's and its base's pointers, a void pointer, an array beside a pointer, an auto
                            difference added to a pointer, a template's and a lambda's pointers --, stdexceptobjs.cpp,
                            libc++'s exception classes laid whole, on the stack, in an array, as a member, copied,
                            thrown and caught by a non-const reference, through a block's typedef, and their sizes,
                            nullkept.cpp, C++'s NULL as __null, for a pointer and for an integer, surrogatecalls.cpp,
                            calls of objects through their conversion to a pointer to a function, aliaskept.cpp, a
                            file's alias and typedef of an instance as a template's argument and a block's typedef of a
                            class declared only behind a pointer, and qualcdecl.cpp, qualified calls of a C function
                            beside a block's object of its name (1.6.68); ptropskept2.cpp, what the rule of C++'s
                            operators over a pointer keeps where an operand is a call, a conditional or another
                            operator, and the steps and compound assignments of a pointer to an object, lambdathis.cpp,
                            nested lambdas that capture this by name or by a default in an outer one that did, an inner
                            one that names no member, generic ones that captured this and call a member, and a static
                            member function's lambdas, classdecls.cpp over classdecls_h.h, named classes defined in
                            their objects' declarations at file scope, in a namespace and in the program's own header,
                            braceelide.cpp, brace elision into a member of a plain struct and of an aggregate class,
                            rankconvkept.cpp, what the rule of a class's conversion beside two of one rank keeps,
                            stdexceptsizes.cpp, libc++'s exception classes named by sizeof, alignof and an array member
                            alone, and arraymembers.cpp, array members of classes with no default constructor (1.6.69);
                            usekept.cpp, the names that C++ takes before a later declaration of the name,
                            lambdauneval20.cpp, lambdas in unevaluated operands of a member function, elidemembers.cpp,
                            the elided braces of a base, a nested member, an argument, a new-expression and a default
                            member initializer, and stdexceptarrays.cpp, sizeof and alignof of arrays of libc++'s
                            exception classes (1.6.70); genlambdas20.cpp, generic lambdas in a member function,
                            autooverloads.cpp, autos of calls of an overloaded name, tmplvalues.cpp, values in
                            templates' bodies beside later globals of their names, depcalls.cpp, templates' dependent
                            calls that the instance's arguments find, usingjoin.cpp, a using-declaration beside the
                            file's own overloads of the name, and ptropskept3.cpp, an assignment's, a comma's and an
                            auto call's value of one pointer type (1.6.71); hdrguarded.cpp over hdrguarded_g.h, a header
                            whose guard the file defined first, laterover.cpp, calls that an overload declared later
                            would fit better, friendsets.cpp, hidden friends beside free functions of their names,
                            elabnames.cpp, elaborated names where a class's bare name stands, globalcopies.cpp, globals
                            of a class with no constructor and of C's records given a run-time value, and
                            closuremembers.cpp, members of closure type called through an object and a pointer (1.6.72);
                            fmtmembers.cpp, the format macros over a class's data members in its members' bodies,
                            nsmacros.cpp, a namespace's names beside the global macros, laterover2.cpp, a template's
                            call that no argument makes dependent and calls on a statement's later line, fnptrkept.cpp,
                            pointers to functions that their functions fit, and autokept.cpp, auto declarators that
                            deduce one type (1.6.73); laterover3.cpp, later overloads beside a global's initializer over
                            two lines, a do's condition and a mem-initializer, and arrays whose items the run time
                            makes, nullkept2.cpp, what the null pointer's rules keep, nsdefs.cpp, a namespace's
                            functions reopened and nested, and macroscope.cpp, the global macros beside two classes of
                            one bare name, a dependent base, a namespace's function by its argument's namespace and a
                            member declared further down, and nullopskept.cpp, a class's and an enumeration's own
                            operators beside nullptr and a constexpr function's class value (1.6.74); narrowkept.cpp,
                            the braced lists that no narrowing makes (1.6.75); stmtkept.cpp, the statements that
                            1.6.76's rules keep (1.6.76); declkept.cpp, the specifiers that 1.6.77's rules keep
                            (1.6.77); condkept.cpp, the conditions' declarations made in each pass and the forms that
                            1.6.78's rules keep (1.6.78); gnulabelscpp.cpp, GNU's case ranges and labels as values in
                            C++, forcondstep.cpp, a for's condition variable that its step names, and bracedkept.cpp,
                            what the braced narrowing keeps (1.6.79); forcondclass.cpp, a class's condition variable in
                            the step and destroyed after it, and bracednames.cpp, braced casts through a type's name and
                            a free operator that takes nullptr (1.6.80); builtinscpp.cpp, clang's builtins in C++, the
                            constant test and a prefetch the lowering's (1.6.81); pragmapackcpp.cpp, GCC's #pragma pack
                            over classes (1.6.82); libplacescpp.cpp, the C library's places and closers in C++,
                            constkept.cpp, the const overloads that a typedef's const object and a const member choose,
                            caserangescpp.cpp, GNU's case ranges whose bounds the desugaring folds, and narrowfolds.cpp,
                            braced casts of a scalar type in constant expressions (1.6.83); nsconsts.cpp, a namespace's
                            constants in case labels, case ranges and enumerators (1.6.84); literalops.cpp, a raw
                            literal operator and a numeric literal operator template (1.6.88); elabscoped.cpp,
                            elaborated names with a scope where the bare names stand (1.6.89); memberkept.cpp, the
                            members that the rules of a member's faults keep in C++ (1.6.90); elidedglobals.cpp, global
                            arrays of records whose items' braces are elided (1.6.91); refkept.cpp, reference members
                            that their initializers bind to an object (1.6.92); boundkept.cpp, the bounds that C++ takes
                            and records that hold pointers and a static member of their own type (1.6.95);
                            float128cpp.cpp, GNU's __float128 in C++, its overloads, its template's instance and its
                            Itanium name (1.6.96); intptrscpp.cpp, C++'s casts of an integer narrower than a pointer,
                            and bitnarrow.cpp, bit-fields whose width the target holds in braced lists (1.6.97);
                            litoptmpl.cpp, a literal operator template called by its name with its arguments written
                            (1.6.98); rawspell.cpp, a raw literal operator's and a template's text of an integer's own
                            spelling (1.6.100); cpubool.cpp, clang's CPU builtins a bool in C++, and ownlevelcpp.cpp
                            over ownlvcpp.h, ownlvcpp2.h and ownlvcpp3.h, __INCLUDE_LEVEL__ and __BASE_FILE__ through
                            three of the program's own headers in C++ (1.6.101); initpriority.cpp, GCC's init_priority
                            over globals of three priorities and none (1.6.103); packheaderscpp.cpp over
                            ../../c/run/packheaders1.h and packheaders3.h, the pack caps across the program's own
                            headers in C++, and unavailkept.cpp, the calls and addresses that the rules of an
                            unavailable member keep (1.6.104); enumkept.cpp, what the rule of an integer for an
                            enumeration keeps, an enum's values and a pseudo-destructor's call, and bitpromotecpp.cpp,
                            bit-fields promoted by their width in C++ (1.6.106); condvaluescpp.cpp, assignments and
                            declarations as conditions and empty bodies in C++ (1.6.107); membernested.cpp, classes
                            defined in a member's declaration, and arraybind.cpp, structured bindings of an array and
                            over its range-based for (1.6.108); wideenumscpp.cpp and formatkeptcpp.cpp, the same in C++
                            (1.6.109); fortkeptcpp.cpp, the same in C++ (1.6.110); enumdeduce.cpp, C++'s enums by their
                            values' bits, an unnamed enum's typedef, a deduction guide that is no template and a
                            global's deduction (1.6.111); chkbuiltinscpp.cpp, the same in C++ (1.6.112); convinits.cpp,
                            a new-expression's arguments converted and copied, globals through a conversion function and
                            from a cast to their own class, and copy-initializations by a value's conversion function
                            (1.6.113); condconvs.cpp, conditionals of two types, a conversion function over a
                            conditional, members made by a value's conversion function and the temporaries' destructors,
                            and userconvs.cpp, a user conversion ranked below a derived-to-base one and a return through
                            the value's conversion function (1.6.114); outalloc.cpp, allocating functions through an
                            out-parameter in C++, and wholecopiescpp.cpp, copies and casts of a new-expression's pointer
                            that delete its object (1.6.128); mutableown.cpp, mutable own members written in const
                            member functions, tiethis.cpp, member functions' results tied to their objects,
                            newstatics.cpp, records of static pointers in braced new-expressions, and anonunionkept.cpp,
                            what the rule of a type in an anonymous union keeps (1.6.129); ccllibmembers.cpp over
                            <vector.pl>, <memory.pl>, <string.pl> and <string_view.pl>, a data member that is an
                            instance's object in a member function's calls by name and operators (1.6.130);
                            globalrefs.cpp, references at namespace scope, over a name, a member, an element and a
                            constant, anonunions.cpp, anonymous unions at namespace and at block scope,
                            unionmembers.cpp, the classes that a union's member declarations define, localnested.cpp,
                            local classes whose members define a class, in functions, member functions, templates and
                            lambdas, and aliasmembers.cpp, GCC's alias of member functions' and static data members'
                            Itanium names (1.6.131); newbraces.cpp, braced new-expressions of plain records, of arrays
                            of them and of arrays of arrays, plainmembers.cpp, a plain union's member types named with
                            its scope, aliasinstances.cpp, GCC's alias of function templates' instances,
                            lambdastaticlocals.cpp, static locals that a lambda's body names with no capture,
                            lambdaunevallocals.cpp, enclosing locals that a lambda names in unevaluated operands alone,
                            localrefkept.cpp, the references that the rule of a reference's initializer keeps, and
                            ccllibnullptr.cpp over <memory.pl>, ccllib's pointers beside nullptr (1.6.132);
                            refbindkept.cpp, the references that the rules of 1.6.133 keep, refretnamed23.cpp, a local
                            returned by its name at C++23, refoverloads.cpp, a call of an overloaded name for a
                            reference, refmembers.cpp, reference members and their default member initializers,
                            autorefconst.cpp, auto references to const places, references to arrays and range-fors over
                            them, autoreflib.cpp, the same over the library's pair, vector, string and map, and
                            autorefcaptures.cpp, auto references over a lambda's value captures and in a const member
                            function (1.6.133); refclasskept.cpp and refclasslib.cpp, the class values that a non-const
                            lvalue reference binds, constbindkept.cpp, constbindmembers.cpp and bindarrays.cpp,
                            structured bindings whose head is const and records with reference and array members,
                            refmemberconst.cpp, a plain struct's reference members through a const object,
                            rrefmoves.cpp, members of rvalue reference type moved, and anonbits.cpp and
                            anonbitslambda.cpp, the bit-fields of anonymous unions, in lambdas too (1.6.134);
                            reffunctions.cpp, references to functions bound to their names, qualified too, and
                            forwardmembers.cpp, the members of std::forward's xvalues for deduced reference results
                            (1.6.135);
                            classdrops.cpp over ../../c/run/autodrop.pl, a class's members that hold an instance's
                            object destroyed by its destructor, a constructor's initializer, the old value at a member's
                            assignment, and the globals after main (1.6.137); itanames.cpp, the program's functions
                            called by clang++'s symbols through asm labels, a static function's name beside them
                            (1.6.140); itaspecials.cpp, the constructors, destructors, operators and conversion functions
                            called by clang++'s symbols through asm labels (1.6.147); itainsts.cpp, templates'
                            instances, friends, allocation functions, static data members and a namespace's objects
                            by clang++'s symbols, explicitinsts.cpp, explicit instantiations of each form, and
                            itadecls.cpp, friends declared only in their class, an operator's prototype, statics that
                            are no constants and a deallocation function's address, and itatwins.cpp, two instances
                            of one C++ type over a typedef, one symbol a name (1.6.148); itavolatile.cpp, volatile
                            methods by clang++'s symbols, tempmembers.cpp, a call's class value under a member and a
                            reference bound to its member, and hdrmembers.cpp over hdrmembers.h, the members that the
                            program's own header defines out of their class (1.6.149); abomtypedef.cpp, typedefs of
                            abominable function types (1.6.150); vttabi.cpp, 31 classes' VTTs read through asm labels,
                            each entry as clang++'s, and heldsecs.cpp, a virtual base's own second base, its table the
                            holder's (1.6.151); volovers.cpp, volatile overloads chosen by their object, condmembers.cpp,
                            references to a conditional's member and its one temporary, xvalmembers.cpp, references to
                            members of xvalues, fntypemembers.cpp, members declared by a typedef of a function type,
                            hidfriends.cpp, friends found through an argument's class, refconvs.cpp, references
                            bound through a conversion function, a base and a converting constructor, volovers2.cpp,
                            volatile overloads in either order and through pointers, and refconvs2.cpp, references bound
                            through a conversion function to a derived class (1.6.152); ctorellipsis.cpp, constructors with
                            an ellipsis, cvoverloads.cpp, members whose qualifiers order, convrefkept.cpp, references
                            through a conversion template and a base's conversion, heldkept.cpp, what the safe part's
                            rules of 1.6.155 keep, dtorthrowkept.cpp, a throwing destructor's delete beside a defer, and
                            inlinestatics.cpp, the static locals of inline functions, members, closures and templates'
                            instances (1.6.155); libkept.cpp, what the rules of 1.6.156 keep: unions of library classes
                            with their own special members, braced packs, a class's value elided into a record member,
                            the C library's static functions and an overload set of which one is noexcept (1.6.156);
                            libkept2.cpp, what the rules of 1.6.157 keep: a base named by a typedef or an alias, class
                            values converted into a record's members at file scope and in a static local, a static
                            local's record of run-time items, _Float16 constants, library instances' pointers and a
                            library class's members that construct, and libredeclok.cpp, a static function of a library
                            header declared again, the header's called (1.6.157); rangecalls.cpp, range-fors over the
                            arrays that a member function and a function give by reference (1.6.159); mathstd.cpp, std::'s
                            math functions of a float and of a double, the noexcept overloads' calls no invoke (1.6.162);
                            arrayrefmethods.cpp, member functions that return a reference or a pointer to an array, their
                            qualifiers inside the declarator's parentheses (1.6.164); nxterminate.cpp, an exception out of
                            a noexcept function through clang++'s __clang_call_terminate, and anontargs.cpp, an unnamed
                            namespace's class, object and function as a qualified name's template arguments and its
                            names in its namespace's later blocks (1.6.165); labelattrs.cpp, GNU's attributes of a label in
                            C++, a labeled declaration's cleanup among them (1.6.167); bitattrs.cpp, GNU's attributes
                            after a bit-field's width, beside a literal's own suffix (1.6.169); nspaths.cpp, a global
                            name beside a namespace's and a deeper namespace's of the path's last name, and
                            scopedmemptr.cpp, pointers to members of a class named through a scope (1.6.171);
                            qualseen.cpp, qualified calls that take the overloads declared before them, anonnested.cpp,
                            namespaces in an unnamed namespace and unnamed namespaces in a namespace, explicitdecl.cpp,
                            explicit instantiations by a declarator alone, lazyinst.cpp, instances that only a pointer
                            or a reference names, purecall.cpp, a pure function called while its class's constructor
                            runs and a write of a table, each in a child of its own, globalaggs.cpp, globals of classes
                            of plain data whose items the run time makes, the library's array among them,
                            mutablewrites.cpp, mutable members written through const objects, externdefs.cpp, extern
                            definitions that the run time makes, nsdeclarators.cpp, each declarator of a declaration a
                            name of its namespace beside the file's own object of the name, and a scoped enumeration
                            defined with its objects, plaindtors.cpp, objects of static storage that no constructor
                            makes, destroyed after main, globalarrays.cpp, global arrays of objects made element by
                            element, threadlocals.cpp, a block's thread_local objects in three threads, and
                            autoptrs.cpp, an auto under a pointer at namespace scope (1.6.172); staticmathnames.cpp, static
                            functions and an unnamed namespace's of the math library's names, each the unit's own (1.6.173);
                            bindvolatile.cpp, C++20's volatile structured bindings and a template's binding over an array
                            (1.6.185); bindmembers.cpp, a structured binding's names as the hidden object's members, their
                            distance, decltype's referenced type of each, a bit-field's copy, a range-based for's volatile
                            head and a reference to a const object's pointer member (1.6.186)
test/ccllib/                the three runs' programs: NAME.c, a ccllib program; NAME.cpp, its twin over std::;
                            NAME.expect, what the twin prints; NAME.count, the count of the run that the costs time;
                            NAME.needs, a condition of the twin's tree (1.6.21);
                            first.c over first.pl, the first proof after phase 0 (0.273); vector.c, the whole
                            surface of <vector.pl> (0.274); array.c, of <array.pl> (0.275); deque.c, of <deque.pl>
                            (0.276); list.c, of <list.pl> (0.277); forward_list.c, of <forward_list.pl> (0.278);
                            stack.c and queue.c, of <stack.pl> and <queue.pl> (0.280); set.c and map.c, of
                            <set.pl> and <map.pl> (0.281); unordered_set.c and unordered_map.c, of
                            <unordered_set.pl> and <unordered_map.pl> (0.283); bitset.c, of <bitset.pl> (0.286);
                            string.c, of <string.pl> (0.291); string_view.c and span.c, of <string_view.pl> and
                            <span.pl> (0.295); optional.c, of <optional.pl> (0.300); pair.c, of <pair.pl> (0.301);
                            relations.c, the relations of every module by C++20's words, over a NaN too (0.304);
                            tuple.c, of <tuple.pl>, with the get<I> of a pair and of an array (0.305);
                            variant.c, of <variant.pl>, with visit (0.308); unique_ptr.c, of <memory.pl> (0.309);
                            shared_ptr.c, of <memory.pl> (1.1.3); functional.c, of <functional.pl> (1.1.4);
                            any.c, of <any.pl>, and weak_ptr.c, of <memory.pl> (1.1.5); phase1c.c, of
                            <algorithm.pl>, <numeric.pl>, <limits.pl>, <complex.pl>, <random.pl>, <ratio.pl> and
                            <chrono.pl> (1.2.0); iostreams.c, of <iostream.pl>, <iomanip.pl>, <fstream.pl> and
                            <stringstream.pl> (1.3.0); charconv.c, of <charconv.pl> (1.4.0); atomic.c, of
                            <atomic.pl> (1.5.0); mutex.c, of <mutex.pl> (1.6.0); ownnames.c over ownhdr.h, the program's
                            own names beside the macros of <functional.pl> and <algorithm.pl>, and readonce.c, the
                            operands that the value helpers, the searches and the folds read once (1.6.2);
                            streamchain.c, the streams as C++'s: `<<` and `>>` chained, endl, the bases, the
                            precision, the reads that fail, a stringstream's room and its empty reads (1.6.3);
                            numbers.c, the numbers as C++'s: the ratio operations, the engine and the
                            distributions, complex, a bool's limits, to_chars and from_chars (1.6.4);
                            sharedthreads.c, shared_ptr and weak_ptr over four threads, and mutex.c's threads (1.6.5);
                            textstreams.c, the streams over a string, a view, a bitset and the pointers, getline and the
                            reads into a string, and values.c, the hashes, the truth values, the null pointer's
                            relations, variant_size, equal_range and the compare with a view (1.6.130); readfirst.c, a
                            string changed by a source in the string itself, c_str(s) and a view of s (1.6.138);
                            owners.c, containers of vectors, strings and own pointers and maps of owning values,
                            the elements moved, dropped and copied by the C text (1.6.141); owners2.c, lists, forward
                            lists, arrays, optionals, pairs, tuples and variants of strings and vectors, and literals
                            whose elements move in (1.6.142); owners3.c, unique_ptrs, shared_ptrs, weak_ptrs, anys and
                            spans of strings and vectors (1.6.143); owners4.c, sets, maps and their unordered kin
                            whose keys are strings (1.6.144); holders.c, containers of a struct that holds a vector
                            and a string, algowners.c, the algorithms over strings, vectors and own pointers, and
                            funcobjects.c, the function objects over strings, complex numbers, bitsets and optionals
                            (1.6.145); borrows.c, borrows2.c and borrows3.c, containers of `const char *' of every
                            module, each a borrow of its sources, and what the rules keep (1.6.153)
test/ccllib/safe/           ccllib programs that the safe part refuses, as C and as C++: NAME.c, NAME.expect, and
                            NAME.expect.cpp where C++ has words of its own (0.274); borrow_into_call_vector.c, a borrow
                            handed to a call that may replace its owner (0.293; string_self_c_str.c beside it until
                            1.6.138, when read_first took it);
                            view_*.c and span_*.c, what the safe part refuses of a view and of a span (0.295);
                            memset_live.c, a memset over a vector that holds memory (0.297; held_leak.c, a struct that
                            holds a vector never dropped, is taken since 1.6.137 and gone); optional_*.c and emplace_leaves.c, what an optional
                            may not hold or give (0.300); pair_*.c, what a pair may not hold, be made of or be
                            compared with (0.301); borrow_into_call_ptr.c, borrow_into_call_param.c,
                            borrow_into_call_holder.c, borrow_into_call_copy.c and push_through_ptr.c, a borrow
                            through a pointer to the vector (0.303); tuple_*.c and get_*.c, what a tuple may not
                            hold, be made of or be compared with, and the typed calls that name no function, take
                            no lvalue or let a borrow leave (0.305); variant_*.c and visit_*.c, what a variant may
                            not hold, be made of or be compared with, the typed calls that name no alternative, and
                            the visits whose family does not fit (0.308); unique_ptr_*.c and make_unique_*.c, what a
                            unique_ptr may not hold or be made of, its borrows, its moves and its release (0.309);
                            shared_ptr_*.c and make_shared_*.c, the same of a shared_ptr (1.1.3); hash_struct.c, the
                            type that hash refuses (1.1.4; hash_float.c beside it until 1.6.130); any_of_pointer.c,
                            any_of_array.c and weak_ptr_two_types.c (1.1.5);
                            algorithm_view_sort.c (1.2.0), iostream_no_word.c (1.3.0), charconv_rvalue.c (1.4.0),
                            atomic_of_struct.c (1.5.0) and mutex_of_int.c (1.6.0); sstream_str_write.c and
                            sstream_str_free.c, a stringstream's str, a borrow (1.6.3); ratio_zero_den.c,
                            ratio_overflow.c, ratio_sum_overflow.c, ratio_divide_zero.c, complex_of_int.c,
                            charconv_bool.c and charconv_prec_int.c, what the numbers refuse (1.6.4); void_assign.c, a
                            void value assigned over a vector, refused as C by its type macro and as C++ in clang++'s
                            words (1.6.14); drop_in_loop.c, a vector that a for declares, dropped in each pass and
                            pushed to again in the next (1.6.19); seven refusals of a value of no conversion, in clang's
                            words of its site as C, their C++ words in NAME.expect.cpp (1.6.26);
                            borrow_into_call_index.c, borrow_into_call_two.c and push_through_two.c, a borrow through
                            `pv[0]` and through a pointer to the pointer to the vector (1.6.128); hash_vector.c,
                            hash_optional_struct.c and hash_variant_struct.c, the hashes that are not there,
                            truth_vector.c and step_vector.c, a vector where a condition stands and under a step,
                            stream_write_vector.c and stream_read_view.c, what a stream neither writes nor reads,
                            unique_ptr_eq_number.c, and bitset_to_string_no_string.c, a bitset's to_string in a unit
                            with no string (1.6.130); owner_copied.c and owner_copied_arg.c, an element that owns copied
                            out of its place, owner_no_clone.c, a copy of a vector of own pointers, owner_borrow_clear.c,
                            a pointer read out of an element used after clear, pq_owner_cmp.c, a comparison's name over
                            elements that own, and set_of_strings.c, a key that owns (1.6.141; of_vectors.c and
                            string_in_vector.c, now taken, gone); list_remove_if_owner.c, a list's function that takes
                            an element that owns by value, optional_eq_value_owner.c, an optional's relation with a
                            bare value, visit_value_owner.c, a visitor that takes an alternative that owns by value,
                            pair_clone_own_ptr.c, a copy of a pair of an own pointer, literal_borrowed.c and
                            pair_member_borrowed.c, a literal's element and a pair's member read out of a borrowed
                            place (1.6.142); unique_ptr_release_owner.c, a release of an object that owns,
                            unique_ptr_of_own_ptr.c, an own pointer as a smart pointer's object, span_at_owner.c, an
                            element that owns copied out of a span, any_of_holder.c and element_struct_holder.c, a
                            struct of the program that holds instances as an any's value and as an element (1.6.143);
                            set_cmp_owner.c and uset_fn_owner.c, a comparison's and a hash's name over keys that own,
                            uset_no_hash.c, a key whose type has no hash, set_of_own_ptr.c and set_of_holder.c, an own
                            pointer and a struct that holds instances as a key, find_rvalue_key.c, a lookup by a key
                            that is no lvalue, key_after_insert.c and key_used_after_insert.c, a key's borrow read after
                            an insert and a key read after its move (1.6.144; set_of_strings.c, now taken, gone);
                            element_struct_holder.c and part_clone_holder.c, a copy of a struct that holds instances,
                            and uset_of_holder.c, such a struct as an unordered set's key, holder_dropped_value.c, a
                            call's value of a struct of no tag that holds an instance given no name, and
                            alg_NAME_owner.c, the 24 algorithms that read each element by value, over elements that
                            own (1.6.145); borrows_*.c, a container of borrows used after a source's end, free or
                            move, moved, assigned, cloned, filled, handed, returned with no tie, out of its tie or
                            over a dead source, a global's and new memory's, and an unordered set of them used and
                            returned (1.6.153; eighteen refusals of an
                            element that borrows, NAME_of_pointer(s).c and NAME_value_pointer.c, build now and are
                            gone)
test/ccllib/alone/          ccllib programs with no twin, built as C and as C++ (0.281): NAME.c, NAME.expect;
                            stops.c, what stops a ccllib program, each case in a child of its own; tree_rules.c,
                            the rules of the tree of a set and a map, read from the instance's own fields;
                            table_rules.c, the rules of the hash table of the unordered containers (0.283);
                            bitset_rules.c, the rules of a bitset, held to a model of a byte a bit (0.286);
                            string_rules.c, the rules of a string, held to a model of an array of bytes (0.291);
                            view_rules.c, the rules of a view and of a span, held to a model (0.295); born_held.c,
                            what holds an instance's object, born zero, and shadowed.c, the names of vectors declared
                            again in a block (0.297); optional_rules.c, the rules of an optional, held to C++'s
                            tables, and stops.c's cases of an optional (0.300); pair_rules.c, the rules of a pair,
                            each case held to C++20's words (0.301); borrow_through_ok.c, what the rules of 0.303
                            keep (0.303); optional_rules.c and pair_rules.c hold `<=` and `>=` over a NaN to
                            C++20's words (0.304); tuple_rules.c, the rules of a tuple, each case held to C++20's
                            words (0.305); variant_rules.c, the rules of a variant, each case held to C++20's
                            words, stops.c's cases of a variant, and digitnames.c, the calls by name of a function
                            whose name ends in a digit and of a visit (0.308); unique_ptr_rules.c, the rules of a
                            unique_ptr, held to a model of its blocks, and stops.c's cases of a unique_ptr (0.309);
                            shared_ptr_rules.c, the rules of a shared_ptr, held to a model of three handles (1.1.3);
                            functional_rules.c, the function objects and the hash, and stops.c's shared_ptr cases
                            (1.1.4); any_rules.c and weak_ptr_rules.c, their rules (1.1.5); fromchars_range.c, a value
                            out of range that from_chars leaves, as C++17 says and libc++ 22 does not (1.6.4);
                            mutex_rules.c, the state of a first use, read from the instances' own fields (1.6.5)

proof/forty2.ll, run.sh     M0: hand-written IR through clang to a binary that prints a line and exits 42
proof/forty2                made by proof/run.sh, never committed
bench/btree/                the B-tree benchmark, run.sh: btree_cicilang.c (cicilang -O3), btree_c.c (clang -O3),
                            btree_rust.rs (Rust's BTreeSet)
bench/compile/              the compile-time benchmark, run.sh: cicilang++, clang++ and rustc on a hello and the
                            B-tree; pycparser_parse.py and shivyc_asm.py for two C front ends in Python
tutorials/01..03-*.pl       the objects layer's lessons; goal main, last line done
```

### Outside the repository

- `~/.cicilang/` is the user's cache. `KB` is the C store (`$CICILANG_KB` names another), `KB.version` its stamp,
  `Reader.Lowering`, and `KB.lock` the lock a build over it holds (0.240). `cpp/` holds the C++ summaries, one
  `<name>-<fold>-<fold>.sum` per header and level, with `.ast.pl` (one `'$cpp_hdr_ast'(Name, Item)` clause per named
  item) and `.mac` (the header's macros) beside it, and `cpp/ir/` each C++ file's IR, `<name>-<fold>-<fold>.ll` (0.221;
  `CICILANG_NO_IR_CACHE` set builds uncached, as every gate does). `objects/` keeps, on a Mac, the objects a `-g`
  program's debug map names (0.245). `fixture-times`, `header-times` and `flow-times` keep the pools' timings, outside
  the `cpp/` that the library read wipes. (0.105, 0.144, 0.221, 0.240, 0.245)
- The neighbours' checkouts are `$CICILI` and `$COCOLOG`, by default `~/Projects/GitHub/<name>`. Nothing names
  ZiguratIP's checkout: it is reached only as cocolog's store. (from the start)
- The guard, watchdog, probe and trace scripts that `HISTORY.md` names (`scratchpad/guard.sh`, `watch.sh`, `gate.sh`,
  `probe.sh`, `trace.sh`, `fx.sh`, `ipfull.sh`) were session scratch and are not in the repository. (0.105)
