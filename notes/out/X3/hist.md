THE DRIVER GATE'S FOURTEEN RED CHECKS OF THE FLAGS, THE TARGETS AND THE ATTRIBUTES (group X3, over the trunk of a7297d4b).
- `-mcpu=skylake` on x86-64 said `unsupported option '-mcpu='` twice: the rule of the flags that clang does not know said it beside
  the CPU flags' own rule (`dr_flag_said/1`). Two checks.
- `--target=x86_64h-apple-macos12`, `-arch x86_64h` and `x86_64-apple-driverkit` built nothing, `-E -dM` empty: in
  `dr_cpu_table/1` a merge gave a list of flags the name `Fl2`, which the clause has for a CPU's flag, so the clause failed for the
  two Apple systems that have a CPU by default. Six checks.
- `-march=armv8.4-a+crypto+nosha3` kept `__ARM_FEATURE_SHA3`: the net of an extension list asked the base's extensions that are off
  alone, not one that the list turned on by another's name and took away (`dr_arm_exts_net/4`).
- `-mappletvos-version-min=16`, `-miphonesimulator-version-min=` and three kin were `unknown argument`: library/ccl_flags.pl was
  made of clang's completion alone, which leaves out each flag with no help and no group; module/gen-flags.pl reads the driver's own
  table out of libclang-cpp.so too, and the table has 492 lines more, none fewer.
- `-DN(x)=1 -DN=2 -DM=1` after `-DN=1 -UN -DN=2 -DM` said nothing: the store served the read of the same macros
  (`ccl_cmdline_said/2`, C and C++). And beside it: the third `-D`'s word stood after a word of the file's line 1 (`dr_pos_key/4`).
- `[[gsl::suppress("x")]]` anywhere in a C++ file, and every attribute of it lost its word: `dr_uattr_bwords/5` had no arm for a
  scope that is not GNU's, clang's or none, and failed the walk. gsl's three names and msvc::constexpr have clang's words now, and a
  string's word names the attribute without its scope, `argument of 'section'` (it was `'gnu::section'`).
- The shapes that the walk of attributes' subjects left: `attrscopes2.c` was clang's already, and the check held the old count;
  C++'s has clang's three words now, another language's attribute of each declarator (`btf_type_tag`'s once) and `init_priority` of
  a string on a block's object. The check holds both files to clang.
- Three checks held an old text: `unknown argument` is followed by `cicilang: 1 error(s)` since 1.6.214, as every refusal of the
  command; `arm64_32-apple-watchos` is refused by name since 1.6.214 (its pointers have 32 bits, and it was built with 64), so the
  check has eighteen triples; two `-arch` flags are a universal binary since 1.6.214.
- Left: a block's extern object under C++'s `init_priority(1000)` in a list before the declaration says nothing; `gsl::Owner` beside
  `gsl::Pointer` has not clang's `not compatible`; `[[gnu::__section__(1)]]`'s word names it `section`.
- FOUND BESIDE THE CHECKS, IN THE TRUNK SINCE THE MERGE OF AREA J (between a7297d4b and 7f1bd0ad), A VALID PROGRAM REFUSED:
  `template <class T> struct Q { typedef T vt; int o(int j); }; template <class T> int Q<T>::o(int j) { vt v; return j; }` was
  `unknown type name 'vt''. The walk of a template's own body (`cpp_rc_unk_body/4`) knew the names of the body and of the file, and
  not the class's of a member that is defined out of it. `cpp_rc_unk_scope/2` gives it those of each class of the path; a class that
  is not found, or has a template's instance as its base, has no word there.
- AND A SECOND ONE, IN THE TRUNK BY THE SAME MERGE (area J's f8c0555b, found by `git archive` of its commits): a function template
  whose pack stands before a parameter with a default, `template <class... Ts, bool F = false>`, took no two written arguments,
  the second held to the bool (`cpp_explicit_misfits/4`); libc++'s `common_comparison_category_t` was no type, so each
  `std::compare_three_way` over the program's values and `three_way_comparable<int>` were refused: test/cpp/run/stdcompare2.cpp. Area D
  mended it in the same hours, and its rule, which holds each argument to the pack's own kind, is the one that stands.
