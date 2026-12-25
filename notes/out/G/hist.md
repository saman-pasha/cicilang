# Area G, the history's paragraphs

**G170, a cost of 1.6.188 that another program's author reported.** `dr_file_defs/3` kept the last name's #define lines alone, so
once a macro that the file uses holds a specifier each identifier of the file walked the whole file again: `#define CTX const int *p,
int n` over 400 functions, 1,600 lines, took 16.0 s of `-fsyntax-only`. One walk keeps every name's lines now, each under a key of
its own with the walk's number (`dr_defs_walk/3`): 2.9 s, as the same file with no macro (2.4 s), and 6.0 s for 3,200 lines. The words
of `test/c/laterwords`' and `macrowords.c`'s files are the same. `defs1.c`, 450 functions over 20,000 lines, holds the cost: a copy
without the walk's memo passes the check's cap of 120 s.

**G46, G47, G48, G163, G166, G167, a complex value.** Six records of one cause: only the binary expression, the comparison as a value,
the initializer and the plain assignment knew a complex value. `if (z)`, `!z`, `z && 1`, `z++`, `~z` and `return a` of an int in a
`double _Complex` function were LLVM's `ir_parse_failed`; `if (a == b)`, `z += w`, `z *= l` `type(unknown)`; `float _Complex q = {3,
4}` `initializer_of_a_scalar`; and three were built wrong with no word: `z += 2.0` dropped the imaginary part (3 + 0i for 3 + 2i), a
`float _Complex` through `...` was promoted to a double and came back as 0 + 2.125i for 3, and -- found beside them -- `c ? 1.0 : z`
was a double, `_Bool b = 2i` 0 and `z + 1.0` over an imaginary part of -0.0 gave 0.0, since the real operand was made a complex first.
`ir_complex_binary/10`, `ir_complex_cmp/8` and `ir_complex_neq/6` are the one place of each now; a constant at file scope is folded
part by part (`ir_complex_tree/3`: `1 + 2 * I` was refused there), and clang's words name the type `_Complex double`. The same on
aarch64 under qemu.

**The ABI of a record: G49, G50, G51, G53, G4, G5, G6, G7, G122, G126, G127, G165, with G56, G57, G58 and G3 on Apple's arm64.** The
classification of an argument was a list of leaves cut into eightbytes; it is clang's now, class by class (`ir_xclass/4`,
`ir_xfields/9`, `ir_xmerge/3`, `ir_xpost/5`, the pieces by `ir_xpieces/5`, AAPCS64 by `ir_hfa_of/3`, `ir_aapcs_align/3` and
`ir_empty_rec/1`). Wrong before, linked with clang's code and with no word: `struct { _Alignas(16) long a; }` took two integer
registers, and so did an empty class one (`f(Em(), 1)` read 1 from the wrong register, std::allocator, a tag and a comparator among
them); a struct with an `_Atomic` member or a flexible array went in registers where clang's goes in memory; on aarch64 three
`_Float16` were no homogeneous aggregate and `struct { _Alignas(16) double d; }` one; a Mac's union of a long double and an int went
by `byval`; Apple's `va_arg` of a `_BitInt(65)`, of a vector of three (LLVM aborted) and of 32 bytes read another slot. A vector of one
long was `specs([long])`, a 32-byte vector went in memory under -mavx, and `va_arg` of a 64-byte one read another place. FOUND BESIDE
THEM, the gravest: **the gap before a bit-field's run was left out of the LLVM type** (`ir_shape/8`), so `struct { char c; int a : 30; }`
had a at byte 1 where the ABI has it at 4, and every struct of the form that crossed to clang's code was read wrong; a pointer to member
function as an argument was split over the last register and the stack. Held: 34 records in C and 96 functions in C++ to clang's
signatures on four targets; the pairs of units both ways on x86-64 (none, -mavx, -mavx512f) and on aarch64 under qemu; `va_arg` of 41
types walked as Apple's arm64 lays them.

**G162, an unnamed bit-field in a list.** `struct { int a; int : 4; int b; } z = { k, k + 1 };` in a function gave the second item to
the bit-field: b was 0, with no word. `ccl_init_at/3` passes them in each walk of a list, and with it the copy, the binding and the
aggregate's items of a C++ class, which were `no member named 'anon'`. Beside it an anonymous struct of a C++ class lost its padding
(`struct S { int a; struct { long x; char c; }; char d; }` was 24 bytes for 32): zero-width bit-fields hold its bounds
(`cpp_anon_bounds/2`).

**G87 and G100, the implicit assignment.** An array member was copied as bytes, so its elements' `operator=` never ran, with no word,
and a class with a destructor was `array type 'M[2]' is not assignable`. It goes element by element, in clang++'s symbols. Found beside:
`char s[6]` of a class from a string literal was `not lowered yet`, an asm label of a function that returns a reference was lost, and
`_Alignas` in C++ was dropped.

**The closures and the instances over them: G41, G42, G9, G10, G11, G15.** A `static int g1 = call([] { return 3; });` in one unit and
`{ return 4; }` in the other were one `_Z4callI3$_0EiT_`, `linkonce_odr`: clang++'s program prints 3 4, ours 3 3, and the same through two
units' `static int late()`. An instance over a closure or a local class that no other unit holds is internal now (`cpp_lodr/1`,
`cpp_lown_note/2`, `ir_sym_unit_own/1`), asked up to the outermost function: a closure in a closure of a static function was
shared too. The closures that a header gives to several units take clang++'s names wherever they stand -- an inline variable's
initializer, a default member initializer, a default argument, a `constexpr` function, a generic lambda's instance --, where they were
named in the caller, whose own closures then took other numbers than clang++'s. Found beside them: **an inline variable was made twice in a
program of a clang++ unit and one of ours**, its guard being `$gv.N`, not `_ZGV...` (`cpp_ita_guard_of/2`); a generic lambda's instances
shared one local class and one closure; `[](int t) { struct Q { int t; }; Q q{t}; return q.t; }(1)` was `lambda_result_type`; and, since
the program's headers are the unit's items (area A's stream), an in-class override's thunk was strong in every unit, `multiple
definition of 'non-virtual thunk to Both::~Both()'` (`cpp_ita_thunk/5`).

**G14, two local classes of one text on one line**, a macro's two uses, were one class with one static local: clang++ prints 11, ours
21. The reader gives the second an empty typedef of its rank (`ccl_class_twin/6`). **G88**: `&typeid(S)` in a pointer was `plain pointer not
consumed`, and a reference bound to `typeid(x)` `not lowered yet`: a std::type_info is static storage and `typeid` an lvalue.

**G8, a const object for a reference parameter**, was its value: `cnt<k>` and `cnt<s>` over two objects of value 3 shared their static
local, and `&R` was refused. The argument is marked before anything folds it (`cpp_ref_targs/2`). **G120, G131 to G135, the mangler**: a pointer to
member by its member, a function's encoding once, a value of class type, a template as an argument with its parameter's list,
`typename T::type`, `V<V<T>>`, a conversion function template, an ABI tag, the two vector types -- each kept this compiler's name or
another's. Three fixtures link with a unit that names clang++'s 116 symbols.

**G104, `max_align_t`** was a long double, 16 bytes and `e` in a symbol, for clang's struct of 32, `11max_align_t`; the library's
stddef.h has the struct but on Apple. FOUND BESIDE IT: `typedef struct { int a; } T; typedef struct { long b; } U; void f(T) {} void f(U) {}` was
`redefinition of 'f'` (`cpp_redef_deep_/2`), and `div_t` beside a type of the program so; `typeid` of a type of no tag was `4anon` for its
typedef's name, and `typeid(div_t)`, a library header's typedef, refused. **G95**: C++'s conditional, `!`, `&&` and `||` over vectors, lane by
lane. **G129** (`std::format` refused over libc++ 23, a regression of 1.6.194) builds and prints `1 2.5` over the merged tree, with no
change of this area.

ANOTHER PROJECT'S HEADERS (G101, G32, G105, G31, G33). A header of `-isystem`, of `-iframework` or of a root is the system's to the safe part
too, in C and in C++ (`ck_sys_fns/1`): its `static inline` function that keeps malloc's memory stopped the program's build. A probe of its
lost #include showed a fault that no record had: such a header was read under the feature-test macros alone, so a macro that the program
defines before the #include -- a library's width, its implementation's mark -- was not seen, and the other arm of the header's conditional
was read with no word: a program printed 1 for clang's 2, and a header that asks a definition by an #error built with nothing read. The
configuration of such a header holds the program's macros that its text names now (`pp_prog_asked/4`), the names that it undefines are gone
after it, and `#include_next` from a header in a directory of the path's goes on after that directory, where it found itself. Over it the
first #include of a library header that no directory holds, and its #error, stop the build at the header's line, as clang's do
(`#missing`, a row of the header's table); 213 headers of this box, each alone, were held to clang with no false stop. The words of what
stands before a lost #include are said (`pp_fatal_stop/1`, `dr_words_before/2`): the read threw at the directive, and nothing before it was
looked at.

A DECIMAL NaN'S PAYLOAD (G21): the decimal runtime gave the NaN of no payload to each conversion between a decimal and a binary format;
libgcc's carries the field over, its first bit on the other field's first. `module/bidrt.c` does the same, `library/ccl_bidrt.pl` made
again from it, over 360 conversions held to gcc's.

VECTORS (G96, G97, G128). Sixty-two C files of one fault each and their C++ twins, clang's words beside ours: ten built with no word -- a
scalar splatted into GCC's vector, a vector of two lanes returned as one of four, a step of the lanes, a pointer's bits added to
each lane -- and the rest said the lowering's terms. The operands, the conversions, the casts and the components have clang's rules
and clang's words now, a vector named as clang names it, and C's `!`, `&&`, `||` and `?:` take clang's own vectors lane by lane, as
clang's C does. The attribute's faults are said where it stands, and an attribute among the specifiers is every declarator's: `int
__attribute__((vector_size(16))) a, b;` made b an int, with no word. An AVX vector's argument in a build without avx says -Wpsabi's word.
ALIGNMENTS (G36, G37, G38): an alignment below its type's own was never said; one by a library's enumerator said in the first build
alone, since the scan that says it reads the file's tokens and the tables that a served build has not; and a template's `alignas(N)` said
nothing at its instance.
THE COMPARISON WITHOUT ITS HEADER (G121): `<=>` with no `<compare>` was an int from 0.42 on, and two fixtures of the C++ gate stood on it,
`cxx20.cpp` and `cxx20cmp.cpp`, which clang++ refuses: each includes `<compare>` now. A defaulted friend `<=>`, met beside it, was dropped.
STD'S NAMESPACES BY THE LEVEL (G168): `std::ranges`, `std::views` and `std::numbers` below C++20.
ARM64E (G30): a function's address, a call through a pointer and each function's return are signed as clang signs them, from the IR's text
alone, and what has a discriminator of its own is refused by name.

-G's ENTRIES (G78 to G84). `test/dies.awk` writes an object's debug entries a line each, with no address and no order of a compiler's own,
and `sort` and `diff` hold them to clang's: 168 lines of `dies1.c` and 37 of `dies2.c` in C, 135 and 29 in C++, are clang's now. The items'
words were these: a static function and object external, a variable length array's type `?` whose elements a debugger showed as zeros, a
pointer to a struct declared only `? *`, one to a function `void (*)()`, no line of any type, member or typedef, `const char *const` a `const
char *`, a loop's variable the function's, no label and no `...`; and in C++ no symbol, no access, nothing virtual, `int D::*` a `?`, a class
with a virtual base described by the compiler's own `M1::nv`, and the file's own `b` in the namespace that has a `b` too.
TWO FAULTS MET ON THE WAY. A pointer to a variable length array stepped over nothing: `int (*p)[n] = w; p[1][0]` was p[0][0], `p + 1` p, `sizeof
(row)` of `typedef int row[n];` 0, and `n = 9; row r;` had nine elements for the typedef's four, each built with no word; the bounds are
evaluated where the type is written now. And a class template's pack stood bare in every symbol: `Tup<int, char>::get()` was
`_ZN3TupIicE3getEv`, `_ZN3TupIJicEE3getEv` clang++'s, so no unit of clang++'s met a member of one, its type information or a function over it.
WHAT DOES NOT THROW (G85, G86, G98, G99): calls through a pointer to a noexcept function, to a noexcept member and through a table's slot, an
implicit member by what its body calls, a shipped library's noexcept function and std::swap by its traits are plain calls.

AN OVER-ALIGNED new BELOW macOS 10.13 (G25, G26): each one's words and note, the matching deallocation function's among them, which is the one that
clang++ picks: `operator delete(void *, std::align_val_t)` for `new A`, where the sized one was named and called when the constructor threw.

THE STORE'S ROWS OF FILES THAT ARE GONE (G103) are taken out at each 64th run, before the vacuum.

**`-g`'s places of what a macro writes, of conversions and of the C++ forms.** The line table of `int m = MAX(a, b) + g(a);` had
one row where clang's has nine: the statement's text, `MAX(a, b)`, did not align with the tree. The tokens that a statement is
aligned with have the macros' bodies in place now, each body's token at the macro's name and each argument's at its own place,
as clang's getFileLoc says. C++ had 0.161's columns for nearly every statement, since the desugaring writes `s.m(3)` as a call
of a symbol over the object's address: a call is aligned by its callee's name in the source, a constructor, a member's
initializer, a destructor, a handler, a `throw`, a new-expression, a range-based for and a closure's body each by its own form,
and a closure's operator() had line 0. Of clang++'s 146 rows of `gcol1.cpp` the old table had about half; the sets are equal
now, as those of `gcol1.c` (93) and `gcol2.c` (171). The probe's first rule of a branch's place came from clang 18, the box's
`/usr/bin/clang`, in a shell that had not sourced the gates' environment (1.6.169's rule once more); clang 23 puts it at the
operator.
**Conditions, null pointers and const objects at -O0.** Looking for rows that clang's table has not showed instructions that
clang's code has not: `if (!p)` was an icmp, an xor, a zext and an icmp more; `(void *)0` an inttoptr of a sext; `k.b` of a
const structure and `K` of `static const int K = 5;` loads; `creal(z)` a call. Each is lowered as clang's -O0 code has it, and
a closure that initializes its object is made in it, with no copy. Beside them: a closure's copy does not run its captures' copy
constructors (area F's F77 has it).

**G13, the numbers of a function's closures.** `typeid(a).name()` of two lambdas of one function used in the other order was the
other's: the walk numbered them where they stand, clang where its code generation first writes the name. `cpp_lorder/2` walks the
body before its desugaring in the order in which the code is written; twelve small functions of `closnum1.cpp` and `closnum2.cpp` hold
its rules to clang, a broken copy a rule. Two faults of the base were met on the way, both of valid programs: **`auto x(e);`, in every
form -- `auto e(5);`, `auto *p(&g);`, `static auto s(6);` --, was `not lowered yet: auto(x)`**, since the reader had the rule for the
braced form alone (`ccl_var_init_fn//2`); and `auto g = std::move(f);` over a lambda was `move of a non-owner`
(`ck_moves_library/1`). A closure that captured an object with a destructor stays refused there: its copy is one of bytes (area F's F77).

**G144, `make -j` over the C store.** Measured over cocolog 4.0.3, whose store is one process's at a time by its own lock: twelve files with four headers
each, a warm store, `make` 24.9 s and `make -j4` 47.7 s, since each build held `KB.lock` to its end and the others slept in turns of 0.2 s. A build that
had to wait marks the store busy now, and for two minutes builds take the lock for the time of a copy of the store alone, run side by side over
their copies, and put a copy that changed in the store's place where nobody has written since. The same files: 29.5 s and 26.3 s beside `make`'s
37.1 s, on four cores that eight other builds shared; a cold store and six builds killed in the middle left a sound store. The driver gate's check
is in `out/G/driver.txt`.

**G148, the cold read of a tree of headers, and builds with a `-D`.** `<openssl/ssl.h>` cold: 294 million steps, 57 s of processor time. Its raw read
read each of its forty headers, and each of them theirs, every one preprocessed with its whole tree, and was then thrown away for the header's own
preprocessed read, which holds them all. A header whose lines have an item in a conditional's arm or a line of one word is read so first
(`ccl_lib_not_raw/1`): 57 million steps, 12 s. FOUND WHILE MEASURING: **a build with any `-D` had no store**, since 0.112, so each build of a project
that passes one -- nearly every project -- read every header cold, at every build. The keys hold the command line's names since 1.6.161, so the
reason is gone; the store serves such builds now, and a library header's key holds the names that its text asks alone, so that
`-DHAVE_CONFIG_H` reads nothing again; a C++ summary is shared alike (`-DZED=4` over `<vector>` wrote four summaries more, at 28 s, and writes none).
48 runs of two programs under 24 sets of flags over one store, in two orders, gave what builds with no store give, and 12 in C++. Beside it a fault:
`-DBUFSIZ=4` was 4 after `<stdio.h>`, whose own `#define BUFSIZ 8192` has the last word (`pp_outer_macro/3`).
THE LINE TABLES' SKIPPED GROUPS: the walk of the file's tokens looked for the skipped groups under the file's path as given, where it held the
absolute one, so a `#define` in an `#if 0` was taken (`gcol1.c` lost five rows).

**G2 and G12, the library's inline functions' symbols: the owner's to decide.** clang++'s tree of all of libc++ 23's 100 headers at C++26, 968,857 lines, was asked for
static locals in inline functions: seven constants and one object, `static char __x` in `<algorithm>`'s seed, read for its address. So the symbols are
seen by nothing but an address compared between two units; `std::any` and `std::function` made in one unit and used in the other run the same both
ways. The price is each library function's ABI tag kept in the summaries and a symbol spelled for each function that is emitted.
**G145 and G146, the time of a C++ build.** `<vector>` cold: the globals' writes were weighed by key with area P's timing copy; `'$pp_fsegs'`, 1.6.189's list of the stretches
of a run's tokens, was copied whole at each of 3,858 and took 1.3 s: a log now. The rest is flat: 4.1 s the preprocessor, 3.9 s the parse, the bodies 0.9 s of it. The
warm build has no key above 0.1 s.

**The braces of an anonymous struct in a C++ list.** The Not done bullet said that `S s = { 1, { 3, 4 }, 5 };` over `struct S { int a; struct { int b, c; }; int d; };` was refused. The probe of one item inside showed worse: `{ 1, { 3 }, 5 }` was BUILT, c the 5 and d 0, under a `-Wbraced-scalar-init` warning, at a declaration, an assignment and an argument alike, since the anonymous struct's members stand among the class's own. The list is now written as the members are, before the classes are registered where the tree names the type, and by the desugaring's own type for an argument and an assignment. The first table held the classes by their bare names: a second class of the name in a namespace, a class or a block left the list as it was, wrong again with no word; the table is by paths now, a block's own while the block is walked. The probe of a default member initializer found the same fault once more, `struct { int b; int c = b; }` with the list `{ 1, { 2 }, 8 }`, which is refused by name.

**A member's braced list over an aggregate class.** Found beside it: `struct S { int a, b, c, d; int f(); }; struct M { S m; M() : m{ 9, 8, 7, 6 } {} };` was built at C++17, the default, with m never set and no word; C++20 alone had the clause. `m{ k }` was `no viable overloaded '='`, `m({ 4, 7 })` and the base's `S{ 5, 6 }` were refused; `Q t({ 5, 6 })`, `Q({ 4, 3 })` and `new Q({ 1, 2 })` gave the whole list to the first member. All are the object's list. The mend first took `m(9, 8)` in parentheses at C++17 too, where clang++ has no matching constructor: the reader now notes which of the two was written.

**Two areas had written the variably modified types.** Area D's rules reached the trunk first, with the same cases and more (a difference of two pointers, their compatibility); at the merge this area's own (`ir_vm/1`, `ir_vm_fix/2`, `ir_ptr_gep/4`) were taken out and its five fixtures held to area D's. One failed: an array of two pointers to such arrays with a list, `int (*ap[2])[n] = { a, a + 1 };`, was `variable-sized object may not be initialized`, its constant bound evaluated as a variable one (`ir_vm_row/1`).

**What the broken copies' fixtures found.** The guard that splices an argument's list for an overload's fit was caught by no fixture. The one written for it, a pointer to char after an anonymous struct that holds an `int *`, was refused by the whole tree and taken by the broken copy: a class keeps the bound of its anonymous struct as an unnamed bit-field, and the checks of a list's items counted it as an element. An unnamed bit-field that the program writes had the same fault, `struct P { int a; int : 8; int *b; }; P p = { 1, &k };` refused. The forms beside it found two more valid programs that were refused, each in the base too: `y = { 1, 2 };` over a plain struct, and a global whose plain struct has a reference member. Two copies that no fixture caught were rules for no program: a local class's name always carries its block's mark, so its table is asked by it alone.

**An empty base's item, found by one more probe of the same forms.** `struct V : E { int x, y; }` inside another aggregate, `H h = { { {}, 6, 7 }, 8 };`, was refused, and with an item fewer it was built with x the base's `{}`: the rule that drops an empty base's item stood at the outermost list of a local alone. It is asked of each nested list now, once: a list that the desugaring had already been over must not lose a second item, so the rule stands where a list is taken as the program wrote it, one place a site. An array member's elements with elided braces and a second base's list, refused, are taken too.

**The merge's own fault.** The proof over the merged tree found one: area D's assignment site carries the place assigned, and this area's words of a vector asked for the bare site, so `k = j` over two vector types was `the check or the lowering failed without saying why`. A copy holds it now.

**THE MERGE INTO THE TRUNK (25 December).** Both had written some rules while G's branch stood apart; the trunk's stays, with what
G's alone took. The words before a file that no directory holds: `pp_cut/4`, G's `pp_fatal_stop/1` gone, a library header's lost
#include joined to it. A vector type's faults and its attribute among the specifiers: `ccl_vec_bad/4`, `ccl_vec_specs/2`. An alignment
below the type's own: `ccl_alignas_least/1`; an instance's, `cpp_inst_member_fault/3` with clang++'s notes. A mem-initializer's list over
an aggregate: `cpp_braced_agg/2`, `cpp_base_agg/6`. An empty base's item: `cpp_list_sans_empty/4`. An anonymous struct's braces:
`'$cpp_anon_grp'`, G's pass over the tree (`cpp_anon_braces/2`, 110 lines) gone and its two refusals by name with it, `{ 1, { 2 }, 8 }`
over a default that names a member and two local classes of one name among them. A class template's pack in a symbol: `cpp_ita_packed/3`.
`<=>` with no `<compare>`; a header's #error (`pp_lib_error/1`); a wide vector's call (`ir_tb_wide_said/6`), its definition G's.
MENDED ON THE WAY, wrong in the trunk or in both: a designator beside an unnamed bit-field at file scope, valid C, was `excess elements
in struct initializer` and lost its item; `{ 1, { 2, 3, 4 }, 5 }` over an anonymous struct was built; a reference member that no item
gives was built at file scope and in a designated list; the C library's `div_t` as a member beside an anonymous struct was an incomplete
type; an assigned list with an anonymous struct's braces was `no viable overloaded '='`; the note of a framework that holds no such
header was lost after the cut; a C++ function with -Wpsabi's word was `not lowered yet` (one variable's name for two things in
`ir_warn_order/2`); `register long r __asm__("rsp")` was a type error of the const read; `a && b || c` in a condition's place lost its
word; a sanitizer named a macro's argument's place.
