## Area C of 1.6.196: attributes, the targets' words, the Mac's records

Each item was probed against clang 23.1.6 over its reduction, the forms beside it and the older attribute fixtures. No gate, chain or net of the repository ran. The words "were wrong before" are 1.6.195's, the base tree's.

**Symbols (C18a to C18e, C104, C123, C131, C134, C121, C115).** `ifunc`, `weakref`, `naked`, `visibility` (the attribute, `#pragma GCC visibility`, `-fvisibility=`, a class's and a namespace's), `tls_model` and `internal_linkage` were read and dropped: an ifunc and a weakref met the link, every hidden name was exported, a naked function had a prologue. Each is the declarator's `gattr(K)` and LLVM's own word (`ir_gattr_any/3`, `ir_vis_word/5`, `ir_tls_word/3`, `ir_ifunc_def/4`, `ir_naked_body/3`), with clang's errors (`ir_section_note/3`, `ir_sym_faults/3`, `pp_vis_fault/2`). An asm label of any characters is LLVM's quoted name. The calling conventions `ms_abi` with the Windows classes, `sysv_abi`, `regcall`, `vectorcall`, `preserve_most`, `preserve_all`, `preserve_none`, `swiftcall`, `swiftasynccall` and `aarch64_vector_pcs` were dropped with no word, and a call of an ms_abi function handed its arguments in the wrong registers. In C++ a regcall function keeps its plain Itanium name.

**C++'s destruction and exceptions (C112, C133).** GCC's `nothrow` in C++ and clang's `no_destroy`, `always_destroy` and `-fno-c++-static-destructors` were dropped: `noexcept(f())` was false and `~S` ran after main.

**Statements and places (C120, C124, C108).** clang's `musttail`, GNU's attributes before a statement, the attributes of a declared name before `[`, `(` and `:`, and the brackets at a type's place, whose meaning is none and was taken for the declaration (`int f(int) [[gnu::weak]];` was a weak function).

**Layout (C103).** `ms_struct`, `gcc_struct` and `#pragma ms_struct`: `struct { char a : 3; int b : 5; }` was four bytes where clang's is eight. Beside it a bit-field past a gap of its unit and `#pragma pack` over an attribute after the key were laid wrong.

**The pragmas (C113).** `#pragma clang attribute push`, `apply_to` and `pop`: a section of a region's objects was lost with no word.

**Address spaces (C53, C105, C105c).** clang's `address_space` was dropped: `*(long __seg_fs *)0` read the flat address 0 and the program died. The segments 256 to 258 are LLVM's; the errors of the declarations and the conversions are clang's; 270 and 271, 32-bit pointers, are refused by name; C++'s conversions between spaces have no words. `__builtin_thread_pointer`.

**`__STDC_WANT_*` (C19).** A name that one library header defines and another asks in its own text is read as defined there. A name that only a header included by the second one asks is undefined still.

**C's overloadable (C18g).** Two functions of one name were `conflicting types`; each has its Itanium symbol, a call chooses by C++'s ranking with C's two conversions more. Two that differ by an ellipsis alone are ambiguous, as clang has it (a tie-break that this round had written wrong first).

**unavailable and deprecated (C57, C126).** Each use that a deprecated name tells is told of an unavailable one, an error that the build goes on from; a parameter's too. C++'s members, enumerators, typedefs and tags are not (C2 to C4).

**Function specifiers (C122), vectors (C35), init_priority (C55).** clang's words of `inline` and `_Noreturn` on no function; a vector attribute among the specifiers was dropped where the declarator had a `*` or parameters; init_priority's three errors.

**The attribute walk (C34, C37, C38, C56, C129, C50, C43 to C45, C47 to C49, C1, C52, C54).** The words by an argument's value, by a string and by the function's result; `nomerge` and the kernels; `counted_by()`; a macro of a number as a scope in a block and a record; every declaration's list in the brackets' syntax; the subjects that the walk did not tell -- a final class, a list after a body with objects, a constant width, member functions, constructors, operators and friends, qualified types, direct initialization, a declaration of functions and objects --; `packed` by the same walk, `used`, `retain` and `NSObject`. Found beside them: `int S::a __attribute__((used)) = 1;` was a syntax error (`ccl_declarator_id_end//0`); `int a = 3 __attribute__((cold));` built where clang says `expected ';' after top level declarator`; `static __thread int t __attribute__((tls_model("local-exec")))` in a block was refused by the table's word of a plain object since this step's value words, mended in the round.

**The attribute tests (C17, C18, C18i).** `__has_constexpr_builtin` with clang 23's 246 names (254 in C++, 315 at C23); in the program's own text `__has_attribute`, `__has_c_attribute` and `__has_cpp_attribute` have clang's answer for each name, less 38 attributes that change a program and that the compiler honours not (`pp_attr_unmet/1`). 636 answers in C and 684 in C++ on four targets were compared; only those 38 differ. A library header is answered as before, and `overloadable` 1.

**Two declarations (C40, C41, C42).** clang was asked each attribute that it knows over a definition and a declaration, two declarations in both orders, and each pair of 123 attributes for a function and 65 for an object. The rules are in RULES.md; 1400 random triples have clang's words but for `selectany`, `carries_dependency` and `require_constant_initialization`. Beside them: an attribute after the definition is dropped by clang and was honoured here (`weak`, a visibility, a section, a deprecation): `ccl_late_take/3`. And C++'s exception specifications over two declarations, `int f(int); int f(int) noexcept;`, which built with no word, are clang's errors; the nothrow warning of this step was said three times and of another namespace's function, mended.

**Own headers (C27).** The attribute words of each own header, errors too, in the header after the include's chain.

**diagnose_if (C111).** clang's own warnings and errors at a call, in C and C++.

**No errno (C20, C21).** `-fno-math-errno`, `-ffast-math`, `-ffp-model=`, and musl, Android, FreeBSD, Fuchsia and Haiku: the const warning and LLVM's intrinsics. Found beside it: the C++ IR cache's key held neither `-fvisibility=` nor `-fno-c++-static-destructors`, so that a kept IR of one flag was served under another.

**Library redeclarations (C22).** clang 23 was asked every identifier of its own library: 342 names, 390 at C23. Each has the warning and the note, on three targets and five levels compared line by line; the GNU mode's 22 names have none under an ISO level.

**Stale records.** C23, C24, C25, C26, C46 and C51 were right already; C33, C18h and C21c name machines that the compiler does not build for. C10, C12, C15 and C16 need a Mac's run.

**Found of another area.** An angle include of a header outside the library directories had no macro table after area A's stream of own headers (`pp_ready_one/2`, mended in the merge). `test/cpp/run/castclass.cpp` prints one move less than its expectation since area E's rule of an object born where it stands (`static_cast<R>(std::forward<R>(a))` for a parameter `R &&`): seen in E's and F's trees too, not mended here.

**The order of the words (C28, C29, C30, C31, C39).** A declaration's words over several lines and two declarations on one line are said in clang's order; `cmse_nonsecure_call`, `riscv_vls_cc` and Swift's names have theirs.

**Macros' arguments (C58, C59, C132).** A value and an attribute that a macro's argument holds have clang's notes, each level's; the line after a macro's call that is a whole declaration said the call's word.

**nonnull (C106).** `-Wnonnull`, `-Wsentinel` and the first test of a nonnull parameter, by the function's, the parameter's and a pointer's attribute, `_Nonnull`, glibc's headers and clang's own builtins. Clang was asked every library name with each pointer null: the printf and scanf families are nonnull with no header. Found beside it: a call of `__builtin_printf` had no format word in either language, and `__builtin_fprintf` and its three kin were unknown builtins; the seven builtins over a FILE have the incompatible redeclaration's word, or the header's where FILE is not declared.

**C++'s deprecated and nodiscard (C2, C3, C4, C11, C11b, C11c, C107).** Eight kinds of a use that said nothing: functions, members, constructors, operators, conversions, virtual calls, data members, types, namespaces, enumerators, default arguments. A decltype of a deprecated function's call made its object deprecated. One torture file built under five attributes prints one output.

**Apple's __weak (C32).** `objc_gc`'s words, and `__weak`'s by its name on a Darwin target.

**A system header's C++ names (C13).** A C++ library with its header in a system directory did not link: `int ext(int);` was called as `ext`. Its functions and its classes' members have their Itanium names; 1,659 addresses of the C library's functions over 60 headers are clang++'s, symbol for symbol.

**Inline functions of C linkage.** Found beside the system headers: an `extern "C"` inline function, and one defined after its inline declaration, was a strong definition in each unit of its header, and the link failed.

**Candidates by a condition and by an object's size (C110, C14).** clang's `enable_if` was read and dropped: two functions that differ by it were `redefinition of 'g'`, and `int only(int x) __attribute__((enable_if(x > 0, "positive")));` took `only(-3)` with no word, in C too. The conditions stand on the last parameter's type; a call asks them of its arguments, for functions, members, templates of both and C's `overloadable`; clang's `candidate disabled:` notes and its error of an address; its symbols, `Ua9enable_ifI...E`, for 40 forms of a condition. `pass_object_size` was dropped too: `__builtin_object_size(p, 0)` in the body was -1. The function takes the size after the pointer, as clang's does. With both, libc++'s const overloads of `strchr`, `memchr` and their kin are read over a C library without them, a Mac's: probed here over a C library of this step's own with `-nostdlibinc`, whose `strchr(const char *, int)` gives a `const char *` as clang++'s does; the Mac's run itself waits for the mac job. Left: a function of no parameter keeps no condition in its symbol, a call of a template in a condition leaves this compiler's name, two declarations that differ by `pass_object_size` are not held to each other, and clang's `not contextually convertible to 'bool'` is not said.

**C linkage by the function, not the name.** Found beside C110's `extern "C" int f(int)` with a C++ `f`: the compiler kept C linkage by the name. `extern "C" int f(int); int f(double x) { ... }` was LLVM's `invalid redefinition of function 'f'`; and with no word, `int close(Foo &)` in a file that includes <unistd.h> gave `close(99)` the program's function, `int strlen(int)` beside <cstring>'s gave it `strlen("abc")` -- both of 1.6.195 and before. Each C function is one overload of its name now, the header's among them.

**An array for a pointer.** Found beside it, of the base too and with no word: `int g(const char *); int g(char *);` over a `char mm[4]` called the first declared, `h(const void *)` was called for a `char *` beside `h(const char *)`, and `l(const B *)` for a `D *` beside `l(const D *)`. An array-to-pointer conversion is an exact match and a qualification conversion is of that rank, in the program's code.

**clang's string builtins as constants.** `int a[__builtin_strlen("abcd")];` was `variable length array declaration not allowed at file scope`, `int g = __builtin_strlen("xy");` `use of unknown builtin`; the length and the comparisons over literals are constants in C and C++. Left: over a constexpr pointer or array of the program in a C++ static assertion, `static_assert(__builtin_strlen(q) == 5)`, they are none still, nor are `__builtin_strchr` and `__builtin_char_memchr`.

**The size of a named object at -O0.** `__builtin_object_size(b + 2, 0)` over a `char b[7]` was -1 at -O0 where clang folds 5: LLVM's own folding of the intrinsic sees no offset there.

**The attributes that LLVM does (C18's record).** `noinline`, `always_inline`, `cold`, `hot`, `optnone`, `minsize`, `leaf`, `returns_twice`, `no_builtin`, `patchable_function_entry`, `zero_call_used_regs`, `function_return`, `force_align_arg_pointer` and their kin were read and dropped: a program whose `memset` calls a `no_builtin` loop ran for ever at -O2 (LLVM made the loop a call of `memset`), 300 as clang's now. An object's `common`, `model` and `loader_uninitialized` too. `__has_attribute` answers 1 for them; 22 names answer 0 still. A constructor's, a destructor's and a lambda's are dropped still.

**C++'s unavailable types, namespaces and enumerators (C126).** They built with no word; each use is clang's error now, by the walk of the deprecated ones. Beside it: a function's address in a file-scope initializer, `int (*fp)() = &old;`, hid every word of `old`; `int (C::*pm)() = &C::m;` over a member that another unit defines was LLVM's `use of undefined value`.

**Hidden friends (found beside C linkage, of 1.6.195 too).** Two classes with a hidden friend of one name -- `friend void swap(A &, A &)` in A and `friend void swap(B &, B &)` in B, or one class template's in two instances -- were `invalid redefinition of function 'swap'`, a valid program refused; so was a friend beside a C function of its name, `friend int read(Conn &, int)` and <unistd.h>'s, a friend named as a function of std::, `friend std::string to_string(const A &)`, one whose result is a class and is used in an expression (`nm(a).c_str()`), and a lambda or an `auto` function that returns a friend's value. Every friend is one of its name's set now, with its type under the set's name, and its symbol clang++'s, a nested class's and an instance's too. `one(5)` over `friend int one(const A &)` was built and handed 5 as the reference: clang++'s `use of undeclared identifier 'one'`. Seven fixtures, `friends1.cpp` to `friends7.cpp`. Beside them: `f(const char *, ...)` beside `f(int, ...)` was `f.const_char_p`, now `_Z1fPKcz`.

**Over area D's rules (the merge).** Area D had written C++'s deprecated names at the same time, by the parse's scopes (`ccl_cdep_scan/1`), and the merged tree said each use twice. The two sources are joined: a line whose words the read has all is the read's, of another the read's words that the lowering and the token walk have not join them. Each of the thirty fixtures of both areas says clang's words. Three false words of the walk went (a definition's own scopes, a name that a block's object hides, a member that an implicit destructor destroys), three of the read (a base's injected name, a path's first segment twice, an attribute after the function's definition), and a member that a macro's body names has clang's note. Area D's rule of the storage words took the place of this area's `ccl_fnspecs`; a type's name's words came to it, `sizeof(int static)`, which built with no word. A class that declares its own `R()` beside `using S::S;` over a base's `S()` was `invalid redefinition`, of 1.6.195 too (`inhctor1.cpp`). Two members that differ by clang's `enable_if` are two for D's rule of the members declared twice.

**Strings and pointers in C++'s constants (recorded by this round first).** `constexpr char arr[] = "abc"; static_assert(arr[1] == 'b');`, `constexpr const char *q = "abc"; static_assert(q[0] == 'a');`, `*tp` over `constexpr const int *tp = tab + 1;` and a comparison of pointers were `static assertion expression is not an integral constant expression`, of 1.6.195 too: valid programs refused. The evaluator has a string's characters as its array holds them, and a constexpr pointer's value, at file scope and in a block. Beside it: a static array's name and the address of an element or a member of a static object are constants, where the run time assigned them before `main`; `int *q = n::na;` over a namespace's array was refused, `no owner behind`; and `int *p = &rf;` over a global reference was the reference's own slot, a silent wrong pointer. `conststr1.cpp` to `conststr3.cpp`, `constaddr1.cpp`, `constaddr2.cpp`.

**Found and left, of the base too.** `struct C { C(int); }; template <class T> struct H { T h; }; H<C> h{C(1)};` at file scope is refused, `no matching constructor`; `Q<decltype(f)>::v` of a function's type in a body is `use of undeclared identifier 'v'`.

**What changes.** The reader's reads change (attributes' notes and qualifiers, `ccl_reader_version/1` to be raised) and so does what the lowering emits (`ccl_lowering_version/1`). No module changed.

## Round 1 after the pause (1.6.214)

**The merge of the trunk (1.6.213, 1.6.214).** Areas B and D had written C++'s deprecated and nodiscard names, the attributes of two declarations and the library builtins' words at the same time; the join keeps one machine for each: the read's and the driver's of B and D for names, C's for two declarations (`dr_uattr_twice/3`), whose tags alone B's walk keeps. Its faults were mended before the push: sixteen fixtures of the area's list said a word twice, none, or refused a valid program (`struct { int (*a)(int); } o = { g };`, `int (C::*pm)() = &C::m;`).

**Which macro levels have a note.** `#define ID(x) x` over `char c = ID(300);` had no note `expanded from macro 'ID'` and an argument in an argument one too many: a level is left out only where the word's place and each of its ranges stand in one argument of the call.

**A calling convention is of the function's type.** `int (*p)(int) = msf;` over a function of `ms_abi`, and one for the other in an argument, a return, a comparison, a template's argument and a _Generic, built with no word; the call through the pointer handed its arguments in the wrong registers.

**C++'s pointers.** `int *p = f;` in a block, `int **q = &fp;`, two pointers to functions of two types compared, `static_cast<long *>(p)` of an int's pointer, a cast that drops a qualifier or goes down a virtual base, and a pointer to a class that is declared alone for one of another type were built with no word. Refused and right, now taken: `new Impl` of a nested class in a constructor defined out of its class, and `class K *b = a;` where `struct K` had been written.

**Unavailable functions.** In a default argument they said no word, nor in `sizeof` and `noexcept` in a function's body, where a deprecated one said none either; a call in a template that depends on no parameter is said once, not at each instance.

**Specifiers beside auto.** Found beside the nullability words: C23's `const auto b = v;`, `static auto c = 4;`, `constexpr auto k = 2;`, GNU's `__auto_type const a = v;`, `static __auto_type c = 4;` and a for's `__auto_type i = 0` were refused, valid programs all.

**_Generic and a pointer's qualifiers.** Found beside them: `_Generic(p, char **: 1, char *const *: 2)` was refused as two compatible types, a valid program, `_Generic(&q, char **: 1, default: 0)` of a `char *const q` was 1 where it is 0, and `_Generic(&tl, int *: 1, default: 0)` of a thread's int was 0 where it is 1: wrong programs with no word, of 1.6.195 too.

**Clang's own attributes.** `int _Nonnull x;` and its kin, a condition of `enable_if` that is a record, two sizes of `pass_object_size` on two declarations, and a format through a pointer that has GCC's `format` said nothing; `int _Nonnull (*fp)(void);` was a syntax error. `__builtin_object_size(b - 1, 0)` was -1 at -O0 where clang has 0.

**The reader gate.** A name that one library header defines and the next asks (C70) had no check that its broken copy failed: `k184d`.

**The library's nodiscard in C++.** `v.empty();`, `std::max(1, 2);`, `s.substr(1);` said nothing, where clang++ says a word of each: the read of a library header notes its functions of `[[nodiscard]]` beside its summary, and a call thrown away asks them. Over libc++ 23 four files of 20, 19, 12 and 17 such statements have clang's words, line for line.

**A class's object where C++ takes none (found by asking std::string's words).** `void f(S &)` took a const S, a temporary and an object of another class, a constructor `K(int &)` a 3 and a const int, and `if (v)`, `!v` and `bool b = v;` a class that converts to nothing, each built with no word, and the function wrote through the const object: of 1.6.195 too. And valid programs were refused or wrong: a class of `operator int()` or `operator int *()` as a condition was `LLVM: ir_parse_failed`, and a derived class's temporary called `f(const Base &)` beside `f(Base &&)`. A net of 35 one-statement programs over a class and 40 lines of constructions have clang++'s words and notes.

**Two words left of 1.6.124.** The `warn_unused_result` of a parameter that is a pointer to a function is said at its call, and C's deprecated names of one statement in the order that they are written, `old = new1;` old's first.

**A tag of a parameter list in a body.** `int g(struct S *p);` in a block, a function's type in a cast and `int h(enum { A } e)` say clang's -Wvisibility, and each such word stands among the unit's other words and errors, where they stood before all of them (since 1.6.196).

**A function that two blocks declare.** Found beside it: `void a(void) { int g(int *p); } void b(void) { int g(long *p); }` built with no word, where C17 6.2.7/2 has one function; and a valid program was refused, `typedef long T; int g(int);` beside a body's `typedef int T; int g(T);`, `conflicting types for 'g'`, the file's typedef read for the block's.

**A member of an anonymous record declared again.** Each has its note, the key is that of the record that stands in the owner, and a C++ struct whose anonymous struct holds another is asked: `struct P { struct { struct { int q; }; int b; }; int b; };` built.

**C++'s deprecated names of one call.** `of(old)` says old's word before of's, as clang's overload resolution has it, over 26 forms of a use; `sizeof(old)`, `decltype(old)`, `noexcept(old)` and `alignof(old)` of a deprecated object said none.

**A statement that begins with a qualified name.** Found by those probes: `O::p * k;` over a static member of a class with an `operator*` was refused, a valid program, the statement read as a declaration (since 1.6.195 at least); `n::x * k;` was `redefinition of 'k'`.

**Conversions of a base (found by the class rules' probes).** `S &r = d;` and `f(d)` of `void f(S &)` over a class whose base has `operator S &` were refused; an inherited conversion template handed the object's own bytes; `S s(b);` of a plain S and a class with `operator S` was `no matching constructor`: valid programs, of 1.6.195 too. And `fp(3)` through a `void (*fp)(int &)` built, the function writing into the temporary.

**Faults of this area's own that the nets found.** `__attribute__((packed)) struct A { ... };` said `'packed' attribute ignored` beside its right word (since 1.6.208), `S &r = T();` lost clang's `a temporary of type 'T'` for the hours of this round, and `fp == p` over a void pointer was refused by this step's own rule until its probe.
