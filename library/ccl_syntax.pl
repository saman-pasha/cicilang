%% cicilang -- library(ccl_syntax): C source, read as a DCG, into an AST.
%%
%% Two grammars over two lists. `ccl_lex//2' is a DCG over CHARACTER CODES:
%% it reads a whole C file into a list of tokens, each carrying the line it
%% started on. `ccl_externals//2' is a DCG over those TOKENS: it parses a
%% translation unit into an AST of terms. Neither expands the preprocessor:
%% a `#' line is kept whole as a directive node, so what the parser sees is
%% the file as written, and `size_t' and friends are known as typedef names
%% by a seed list rather than by reading <stddef.h>.
%%
%% This is C (C11 without K&R parameter lists; _Generic chosen at the read, _Alignas dropped), plus the
%% GNU forms Cicili's own emitted C carries: __attribute__((...)), which is
%% read and dropped, and the statement expression ({ ... }). The C++ forms --
%% classes, templates, namespaces, `::' -- are not read yet; a file that
%% uses them parses up to the first of them, and cicilang_ast/3 answers where.
%%
%% Every predicate here is ccl_-prefixed: cocolog has one namespace, and a
%% grammar full of `expr' and `id' would collide with any program's. Only the
%% AST's functors are bare, since they are data, not predicates.
%%
%% THE TOKENS:   tok(Kind, Value, Line)
%%   kw    a keyword, as an atom          id    an identifier, as an atom
%%   int   an integer; uint, long, ulong, llong, ullong by its suffix  float a float (suffix dropped)
%%   str   a string, as a code list       chr   a character constant, as a code
%%   p     a punctuator, as an atom       pp    a preprocessor line, as an atom
%%
%% THE AST (Line is where the item starts):
%%   unit(Items)
%%   include(Line, Spec, Resolved)             an #include, found and read: library(ccl_include);
%%                                             a .pl included is macros(Path, [macro(CName, Pred, Arity|dcg) ...]), and
%%                                             a call name(a, b) with name/3 among them is replaced,
%%                                             at parse time, by R of name(ASTa, ASTb, R)
%%   directive(Line, Text)                     any other # line, whole
%%   static_assert(Line, Expr, Message)
%%   function(Line, Storage, Type, Name, Params, Variadic, Body)
%%   declaration(Line, Storage, Base, [var(Name, Type, Init) ...])
%%   typedef(Line, [var(Name, Type, none) ...])   also from `name { members }' at file scope,
%%                                             which is typedef struct name { members } name;
%%   declare(Line, Base)                       `struct s { ... };' and the like
%%   empty                                     a stray `;'
%%   '$expansions'([expansion(Line, Macro, Args) ...])   last, when macros expanded: where
%% Types:  base(Quals, Specs) where Specs is the specifier list as written
%%           ([int], [unsigned, long], [struct(Name, Members)], [enum(N, Es)],
%%            [typedef(Name)], [typeof(ExprOrType)] ...); Quals from const volatile restrict _Atomic
%%         ptr(Quals, Type)   block(Quals, Type)   arr(Size, Type)   fn(Ret, Params, Variadic)
%%         Members: [member(Type, Name, Bits) ...]; Params: [param(Type, Name) ...]
%%         Enumerators: [enumerator(Name, Value) ...]
%% Statements, each with its Line first:  block(Items)  if(L, C, Then, Else)
%%   while(L, C, S)  do(L, S, C)  for(L, Init, Cond, Step, S)  return(L, E)
%%   return(L)  break(L)  continue(L)  goto(L, Name)  switch(L, E, S)
%%   case(L, E, S)  default(L, S)  label(L, Name, S)  expr(L, E)  empty
%%   defer(Line, [id(V) ...], Body)   runs Body at every exit of the scope, LIFO
%%   (a macro may write them without the line; ccl_add_lines/3 adds the call's)
%%   and a declaration/4 or typedef/2 or declare/2 as a block item;
%%   `name := expr;' is a declaration/4 with the type inferred from expr, and
%%   `{ a, _, f: b } := expr;' one declaration/4 per binding, from the struct's members
%% Expressions: int(N) float(F) str(Codes) chr(C) id(N) call(F, Args)
%%   index(A, I) member(E, N) arrow(E, N) postinc(E) postdec(E) preinc(E)
%%   predec(E) neg(E) pos(E) not(E) bitnot(E) addr(E) deref(E) sizeof(E)
%%   sizeof_type(T) cast(T, E) bin(Op, A, B) assign(Op, L, R) cond(C, A, B)
%%   comma(A, B) init([item(Designators, Value) ...]) stmt_expr(Block)
%%   compound_lit(Type, init(Items))            C99's (T){ ... }
%%   move(E)                                    the safe part: ownership leaves E (an owner)
%% Owners: `own T *p' is ptr([own|...], T): linear, consumed once on every path
%% (library(ccl_check))
%%
%% THE SURFACE:
%%   ccl_tokens(+Codes, -Tokens, -RestCodes)     the lexer, as phrase/3
%%   ccl_unit(+Tokens, -AST, -RestTokens)        the parser, as phrase/3
%%   ccl_line_of(+Codes, +RestCodes, -Line)      the line a lexical error is on
%%   ccl_farthest(-Line)                          after ccl_unit: the last line the grammar reached
%%
%% library(cicilang) wraps these as cicilang_ast/2 and cicilang_ast/3.

%% the reader's version, part of the knowledge base's cache key: bump it when
%% the grammar changes, so what an older grammar left partial is read again
ccl_reader_version(330).   % 330 (1.6.203): a stage of the Not done work (HISTORY.md's 1.6.203 names each change of it), so what an older version kept is read and built again. 329 (1.6.202): a stage of the Not done work (HISTORY.md's 1.6.202 names each change of it), so what an older version kept is read and built again. 328 (1.6.201): a stage of the Not done work (HISTORY.md's 1.6.201 names each change of it), so what an older version kept is read and built again. 327 (1.6.200): a stage of the Not done work (HISTORY.md's 1.6.200 names each change of it), so what an older version kept is read and built again. 326 (1.6.199): a stage of the Not done work (HISTORY.md's 1.6.199 names each change of it), so what an older version kept is read and built again. 325 (1.6.198): a stage of the Not done work (HISTORY.md's 1.6.198 names each change of it), so what an older version kept is read and built again. 324 (1.6.197): a stage of the Not done work (HISTORY.md's 1.6.197 names each change of it), so what an older version kept is read and built again. 323 (1.6.196): a stage of the Not done work (HISTORY.md's 1.6.196 names each change of it), so what an older version kept is read and built again. 322 (1.6.195): the words of a C++ program's own file come to the parse in another form of the same meaning where a rule of library(ccl_alike) has one (ccl_alike_pass/2), so what an older version kept of them is other. 321 (1.6.194): a scoped enumeration's enumerators stand after every other entry of the enumerators' table (ccl_collect_spec/5), so a kept unit's and a summary's order is other. 320 (1.6.193): a file's key in the store and a summary's dep hold its text's fold beside its time (ccl_file_stamp/2), a unit names the files that its #embed reads and what its run looked for (pp_find_note/3), `__FILE__' of a file that -include names is the command's name (pp_file_shown/2), and a namespace's anonymous union's bit-field is a declaration of its own (ccl_anon_union/5), a union's anonymous struct is one member (ccl_union_anons/3), an enumeration of a type name declares its enumerators in C (ccl_type_name_enum/1) and an enumerator's initializer reads its own list first (ccl_enumerator//1), so a kept read is other. 319 (1.6.192): the store's rows, a summary and its deps name a file by itself and not by a path relative to the working directory (ccl_file_id/2), so what an older version kept under such a path is another file's. 318 (1.6.191): C++'s struct of no name and no declarator outside a class is refused (ccl_anon_union/5), so a kept read is other. 317 (1.6.190): the program's own header in C is read in its includer's scope where its read alone stops, is refused, is not read or names a typedef of its includer, at any depth (ccl_include_own/2, ccl_include_in_place/3, ccl_own_closure/2), a read that took one so is kept in no cache (ccl_placed_since/1), and a read thrown away takes its notes with it (ccl_read_try/1), and preprocessed where a header that it includes defines a macro that it names (ccl_nested_defines/2), and the configuration at its #include holds the includer's macros that the bodies of the macros that it names name, and a pasting macro's file's (pp_user_closure/4, pp_paste_family/3), so a kept read is other. 316 (1.6.189): a typedef's alignment that names the typedef is folded at its declaration (ccl_talign_self/3), an undeclared name in GCC's `aligned' is refused (ccl_undecl_attr/1), an own header's directives keep their own open conditionals and an #else or #elif after an #else is refused (pp_own_conds_end/1, pp_after_else/2), a nested run's #include of a header that the reader has open runs its directives alone, the configuration at an own header's #include keeps its open includers' guards (pp_open_guards/1), and a flattened read notes the file of its stop (ccl_flat_stop_note/4), so a kept read is other. 315 (1.6.188): a literal past 64 bits keeps its whole value in the native lexer, `0x' and its digits or a decimal one's digits, as the DCG's (ccl_lx_bigtext), where its high bits were lost, and the preprocessor's words of the file's text say clang's error of it (pp_big_past64/1), so a kept read's tokens and words are other. 314 (1.6.187): C's `_Alignof(T *)' is marked with its spelling (ccl_alignof_mark/2) and `_Alignof(N *)' of an undeclared N notes its GNU word (ccl_undecl_alignof/4), and the file's `#include <N>' of a file that only its directory holds reads N (pp_angle_beside/4), so a kept read holds other notes and items. 313 (1.6.186): a structured binding by value is the desugaring's, a binding by reference's names noted with their referenced types ('$bind_names'/2), and a range-based for's volatile binding read (ccl_range_decl//2), so a kept read holds other items. 312 (1.6.185): a folded constant's logical operators and C's `_Alignof' of an expression are notes of the read, l/5, a comparison in parentheses no comparison's (ccl_mark/2), a block's static initializer and a compound literal's fold noted (ccl_static_notes/3, ccl_complit_fold/2), an undeclared name under sizeof and alignof refused (ccl_undecl_operand/1), and `volatile auto [k, m]' read (ccl_bind_cv//2), so a kept read holds other notes and items. 311 (1.6.184): `#pragma message' and `#pragma GCC warning' are words of the file's run, and -E keeps a pragma's line (pp_pragma_texts/2, pp_pragma_raw/2), so a kept read's words are other. 310 (1.6.183): a unit keeps the bounds of C's arrays that fold and are no constant expression, its item '$gnu_folds' (ccl_fold_notes/2), and C's enumerator and _Static_assert over an undeclared name in an operand's type is refused (ccl_undecl_operand/1), so a kept read is other. 309 (1.6.182): a wide string's escape past 127 is its value's UTF-8 in the body, not its low byte (ccl_escape_codes//3, the native lexer's ccl_lx_string_k), a value past 2^21 seven bytes, the lead 254 (ccl_utf8_ext/4), and a wide character's value past a signed wchar_t's range is the wchar_t's (ccl_wchr_value/2), so a kept read is other. 308 (1.6.181): GCC's attributes before a declarator past the first are read, `int a, __attribute__((unused)) b;' (ccl_init_declarators//3), and C++'s deprecated note is kept on an object's declarator (ccl_dep_object/0), so a kept read holds it; the compiler's <stddef.h> names the target's wchar_t. 307 (1.6.179): C++'s `[[gnu::const]]' and `[[gnu::pure]]' are kept on the function, as C's are (ccl_skip_attr//0). 306 (1.6.178): -imacros's files change what a read defines, so a kept read is cold (pp_imacros/1). 305 (1.6.177): -nostdinc and its kin, -include's files and a directory named twice change what a read finds, so a kept read under the old path is cold (ccl_toolchain_dirs/1, pp_preincludes/2, ccl_dedup_dirs/3). 304 (1.6.176): #import an #include once, -iwithsysroot's, -iframeworkwithsysroot's, -iprefix's and $CPATH's directories, a Linux target's headers no Mac SDK's, and arm64e's macros, so a cached read under the old directories is cold (pp_hash_import/5, dr_sysroot_dir/2, ccl_sdk_dirs/1, pp_arm64e/0). 303 (1.6.175): -F's, -iframework's and a Darwin target's root's framework directories in the include path, a framework's home, and the version macros' major of 100 or more, written as clang writes it (ccl_dir_file/3, pp_apple_major/2). 302 (1.6.174): a Darwin target's headers are its root's -- -isysroot's, $SDKROOT's, --sysroot's -- and a Linux target's --sysroot's, and $SDKROOT's no Linux target's (ccl_root/1, ccl_sdk_dirs/1), and an x86 device's triple is its simulator's, so a cached read under the old directories is cold
%% ccl_reader_version(301).   % 301 (1.6.173): a `darwin' triple over $SDKROOT's macOS SDK predefines the SDK's version (pp_macos_version/3, pp_sdk_macos/1), so a cached read of a library header under it differs; the library headers' files of a run are named (pp_header_files/1)
%% ccl_reader_version(300).   % 300 (1.6.172): a qualified name of the global namespace or of a namespace is noted where nothing declares its name yet (ccl_use_qual/2), refused at the file's end where a later declaration of the very scope names it, and a qualified call notes the declarations that it saw (ccl_use_call/4)
%% ccl_reader_version(299).   % 299 (1.6.171): a parameter of function type is read as the pointer to the function, a typedef of a function type too (ccl_param_adjust/2), and a parenthesized type's name in a parameter begins a function's parameters; two declarations of a function compare their parameters' adjusted types (ccl_redef_adjust/2) -- a kept read of a unit with such a parameter holds the function type, and one that the redeclaration refused holds a partial read
%% ccl_reader_version(298).   % 298 (1.6.170): GNU's deprecated on a function's declarator is noted in C++ too, the qualifier gattr(deprecated(Line, Words)) of its type, and dropped from every other declarator and at a tag (ccl_gattrs_kept/3, ccl_dep_split/2, ccl_member_dep/2): a kept read of a C++ header holds the note; GCC's format_arg is the qualifier gattr(format_arg(N)) of a function's result; `__builtin_va_list' is a type name of the first environment; and a missing #include of an own header stops the read
%% ccl_reader_version(297).   % 297 (1.6.169): a parameter's attributes leave no note for its function -- weak, alias, section, warn_unused_result, pure, const, deprecated, format and gnu_inline on a parameter were the function's (ccl_param_notes_saved/1) --; deprecated with arguments that are no strings is not taken (ccl_deprecated_taken/1), nor a vector's count that is a string or a floating number (ccl_vec_note/2); gnu_inline in a body is no note of the body's function (ccl_gnu_inline_saved/1); a block's typedef with an alignment is read (a variable's name twice in ccl_block_item//3); GNU's attributes before a label's name are read (ccl_label_lead//0).
%% ccl_reader_version(296).   % 296 (1.6.168): C's typedef of an enum of no tag is read a second time -- its enumerators noted once (ccl_typedef_enum/2) --, where the test of the note failed the item: a library header's text in a flattened read of the program's own header under the unit's tables read no further, and the program's own second definition was `could not read this item' where the redefinitions' walk refuses it. 295 (1.6.167): GNU's attributes of a label are read and dropped, `out: __attribute__((unused));' (ccl_label_attrs//0); a header's table holds each macro's place, a text a file under `#at:I' (pp_place_note/2, pp_place_groups/3), by which a call that the macro's body writes is said with clang's note and the file's #define of the name again with `previous definition is here' at the header's line (pp_redef_warn/2); a word of the file's text holds its column, lex(C) (pp_warn_lex/5); the compiler's <stddef.h> spells NULL as clang's; 294 (1.6.166): a library header's raw read that is not its text is read preprocessed -- an item in a conditional's arm, an item that names a macro (ccl_raw_lib_arms/2, ccl_raw_lib_names/2), a header that only its includer may read left to the includer's (ccl_raw_cut_inside/1, ccl_pp_errored/0) --, a library table's __STDC_WANT_* definition is no configuration of a later #include (pp_ftm_lib_table/1), `__has_attribute' and the scoped forms answer by clang's spellings and each language has its own attribute test (pp_vendor_attribute/2, pp_c_clang_attribute/1, pp_builtin_name/1), an undefined function-like name in a condition is refused (pp_cond_fnlike/2), a builtin macro is the compiler's alone and the command line's -D of one warns (pp_compiler_defined/1, pp_cmdline_warns/0), and a Mac host's own version is a macOS target's of no version (pp_host_macos/1): each changes what a kept read holds
%% ccl_reader_version(293).   % 293 (1.6.165): `__has_feature(attribute_ext_vector_type)' answers 1 (pp_builtin_answer/3); the predefined macros of -march=native are the host CPU's and its features', and -mcpu=CPU+EXT's the CPU's and the extensions' (dr_native_cpu/1, dr_native_flags/1, pp_cpu_flag_line/3), which the store's key holds. 292 (1.6.164): a member function's qualifiers inside its declarator's parentheses, `const int (&view() const)[3]', are its own (ccl_inner_mquals/4, ccl_fn_inner_quals/3), where the read refused it; the predefined macros of Apple's other systems, of x86_64h and of the feature flags and the extensions (pp_apple_os_macro/4, pp_x86_64h_macro/2, pp_cpu_flag_macro/2), and the store's key holds the flags (ccl_config_key/2). 291 (1.6.163): an availability attribute's version after introduced=, deprecated= or obsoleted= is no number that 1.6.85's check refuses, and Apple's headers are read whole again (pp_avail_version/4); and a header's table names under `#guarded' what its run defined under #ifndef N alone (pp_sguard_note/1, pp_yield_kept/2). 290 (1.6.162): `__has_feature(nullability)' and its kin answer 1 on every target, as clang's, so a C++ summary of libc++ holds `_Nonnull' on Linux too (pp_apple_feature/2). 289 (1.6.161): the store's key holds the command line's macros, the target, -fno-rtti, -fno-exceptions and -O's macros (ccl_kb_macros_key/2), a file that holds #line is kept in no store, -O's `__OPTIMIZE__', the attributes' and features' answers, an old deployment target's macros and a named CPU's (pp_cpu_table/3)
%% ccl_reader_version(288).   % 288 (1.6.160): `#pragma weak A = B''s alias is marked `pweak', the alias that a Darwin target takes where GCC's alias attribute is refused (ccl_weak_take/3, ccl_weak_alias_type/3)
%% ccl_reader_version(287).   % 287 (1.6.159): a bit-field of a record of no name is refused by the key's place (ccl_mf_record_text/3), where a read that took it is kept; #pragma pack's words and notes changed (pp_pack_at_note/3, pp_pack_end_say/4)
%% ccl_reader_version(286).   % 286 (1.6.157): a C++ class's base named by a typedef or an alias brings its class's names and its members' types to the class's scan (ccl_cls_alias_key/3), so a read of the global macros changes
%% ccl_reader_version(285).   % 285 (1.6.156): a braced mem-initializer of a pack, `a{t...}', is marked braced (`'$braced'(pack(X))', cpp_subst_elems/3), and a name of a conditional noexcept joins `'$ccl_nxconds'' (ccl_note_nx/1)
%% ccl_reader_version(284).   % 284 (1.6.152): a method's `volatile' after an out-of-class definition's parameters is kept as `vol(Sto)' (ccl_sto_quals/3), and a free prototype's volatile is refused with its const and its ref-qualifier. 283 (1.6.150): a free function's prototype with a method's const or ref-qualifier is refused by the reader in clang++'s words (ccl_free_quals_refuse/1), where it was read and its qualifiers dropped. 282 (1.6.149): a method's `volatile' is kept among its qualifiers (ccl_method_quals//1), where a kept read of a C++ summary would serve it dropped. 281 (1.6.148): a call of a friend declared only in its class is no use of an undeclared name (ccl_friend_named/1), where the read refused it. 280 (1.6.147): a struct of no tag and no typedef that holds instances has a drop, `__ccl_drop_anon_<n>', its record sdrop(anon(Ms), D) beside the unit's instances, which a kept read would serve without. 279 (1.6.146): an out-of-class definition's ref-qualifier is kept as `refq(K, Sto)' in its storage slot (ccl_sto_quals/3), which a kept read of a C++ summary would serve without. 278 (1.6.145): a struct's drop that holds instances is named `__ccl_drop_struct_<tag>' or `__ccl_drop_typedef_<name>' (ccl_sdrop_name/2), which a kept read would serve with its old name   % 277 (1.6.144): a declaration of several objects that the autodrop drops is one a declarator, each followed by its drop (ccl_autodrop_split/6), which a kept read would serve   % 276 (1.6.138): `own(fn)' at an owner's declaration reads `release(fn)' beside `own' (ccl_specs/10), a macro file's C text reads `read_first' before a parameter's type, and ccllib's C keeps push, pop and len alone   % 275 (1.6.137): a struct that holds instances has a drop that the read makes and hoists, `struct.<tag>.drop' (ccl_sdrop/4), a block's array of such objects a defer marked `'$autodrops'(V)', a global's literal at file scope a constructor of its own in C (ccl_global_inits/2), a C++ class's member's struct's drop made where the member is read (ccl_member_drops/1)
%% ccl_reader_version(274).   % 274 (1.6.135): a type macro's fact `item_bit_<macro>' keeps a compound assignment of its element refused (ccl_item_bit/1), the bitset's `b[i] |= x'
%% ccl_reader_version(273).   % 273 (1.6.134): a structured binding's const head is kept, bindings/4's `c(Ref)', and the names that the reader types are const (ccl_binding_head//1, ccl_bind_consts/2)
%% ccl_reader_version(272).   % 272 (1.6.133): `auto &x = e' over an array is left to the desugaring's deduction (ccl_auto_decl/5, ccl_auto_ref_deferred/1); a structured binding by `auto &' with no const whose initializer is no lvalue by its form is bindings/4 with `lref' (ccl_bindings_decl/5); a name that `auto &' declares with the reader's type is noted (ccl_auto_ref_note/2)
%% ccl_reader_version(271).   % 271 (1.6.132): `new T[n][c]' is read, its element an array (ccl_new_dims//2); a literal zero beside an instance asks the function of a void pointer (ccl_arg_type_words/2), and a typed form of an operator goes before the plain one (ccl_iop_binary/4); a compound assignment of an element that `[]' gives as a value is the call of `_set_item' (ccl_iop_assign/4); a block's anonymous union's members are marked, a C++ block's static object is marked in its frame (ccl_note_static_locals/2), and a lambda that names either in its capture list, or the union's member in its body where it is used, is refused in clang++'s words at the line of the use (ccl_lambda_capture_fault/3, ccl_used_names/3, ccl_name_line/3), where a kept read of an accepted program would serve the old one; 270 (1.6.131): C++'s anonymous union at namespace and at block scope is an object of the unit's and a reference a member (ccl_anon_union/5), where a kept read holds the type's declaration alone; 269 (1.6.130): the truth value of an instance, its type macro's `_bool', where a condition stands, `!a' its `_not' or the negation of `_bool', and the steps, `_inc', `_dec', `_post_inc' and `_post_dec' (ccl_iop_truth/2, ccl_iop_not/2, ccl_iop_step/5); a class's data member typed in a member function's body for the instance's calls and operators (ccl_iop_type_of/2); the word of nullptr's type (ccl_basic_word/2), so that a kept read's operators are not this read's; 268 (1.6.129): a member function's tie after its qualifiers, `int *begin() tie this' and a parameter's (ccl_tie//2 in the member's clause, `this' a keyword in C++), a type declared in an anonymous union refused among a member's faults (ccl_anon_union_type/2), and GCC's noreturn on a pointer to a function kept in its pointee's type (ccl_init_take/2); 267 (1.6.126): an #include inside an item that has begun is its file's text in place (pp_top_inner/0, pp_depth_tag/3), and the predefined macros are clang 23's -- the minima of wchar_t, wint_t and sig_atomic_t on Linux, __clang_patchlevel__, the two version strings (pp_version_text/2), aarch64's three more of the ACLE -- so a read kept under the old ones is not this read's; 266 (1.6.125): C's deprecated on a tag and an enumerator, the base's qualifiers gattr(tagdep(Tag, Line, Words)) and gattr(edep(Name, Line, Words)) and their entries of the enumerators' table (ccl_tagdeps_close/3, ccl_collect_deps/3), and on a member, its type's gattr(deprecated(Line, Words)) (ccl_member_dep/2); a declaration's notes set aside over a record's body (ccl_gattrs_saved/1); [[gnu::warn_unused_result]], gattr(fattr(wur(Scope))), [[gnu::pure]], [[gnu::const]] and [[gnu::gnu_inline]] (ccl_skip_attr//0), deprecated's second argument; gnu_inline on a function that is not inline, gattr(ignored(gnu_inline, Line)) (ccl_ginl_mark/3); 265 (1.6.124): C's warn_unused_result, [[nodiscard]] and deprecated kept as the declarator's notes, gattr(fattr(wur)), gattr(fattr(nodiscard(Words))) and gattr(deprecated(Line, Words)) (ccl_layout_scan/1, ccl_skip_attr//0), an enumerator's attributes no note of the declaration after it (ccl_enumerator//1); 264 (1.6.123): C's declaration of no member among a struct's members, the mark tagdef(Line, Base) where C++'s nested(Base) stood (ccl_member_decl//2), its tags noted by both noters (ccl_note_members/1, ccl_collect_members/5); 263 (1.6.115): C's GNU range whose value has side effects stays one item (ccl_range_effects/1), the lowering's to refuse, which a kept read would serve expanded; 262 (1.6.113): GCC's const and pure attributes, the qualifier gattr(fattr(K)) of a function's result, which a kept read holds (ccl_fattr_word/2); 261 (1.6.112): _Generic's association whose type is compatible with an earlier one's, and one of a qualified type, which a kept read's pick holds (ccl_generic_dup/3); 260 (1.6.111): C's _Generic over an enum chooses by its integer type, which a kept read's pick holds (ccl_generic_under/3), C++'s unnamed enum that a typedef names types its enumerators and C's names them for the warnings (ccl_typedef_enum/2), and a C++ member function keeps its GCC attributes and its format's name (ccl_gattr_take_own/2, ccl_fmt_named/4); 259 (1.6.110): in C an enum one of whose values an int holds not types every enumerator by the enum, which a kept read's folds hold (ccl_enumerator_type/3); 258 (1.6.109): a C enum whose values an int or an unsigned int holds not is a long or an unsigned long, and each enumerator names its enum in the table (ccl_enum_best/2, ccl_enum_typed/2), which a constant that a read folds asks; 257 (1.6.106): an enum's members by its tag and its type by its values (ccl_enum_spec_members/2, ccl_enum_underlying/2), which a constant that a read folds asks
%% ccl_reader_version(256).   % 256 (1.6.104): a program's own header read from the #pragma pack cap at its #include (ccl_pack_start/2), its read and its includer's not kept (ccl_pack_header/1, ccl_read_file_/3), the cap that a header leaves taken by its includer (ccl_pack_walk/4); the preprocessor's state across the header (pp_pack_before/2, pp_pack_after/4)
%% ccl_reader_version(255).   % 255 (1.6.103): GCC's mode taken in every read (ccl_mode_note/2, ccl_mode_take/2), C++'s init_priority noted (ccl_layout_scan/1), a header's table holds its poison (ccl_pp_macros/1), a read with a weak alias's ambiguous name not kept (ccl_read_file_/3), the build's search directories in the store's key (ccl_kb_dirs_key/2)
%% ccl_reader_version(254).   % 254 (1.6.102): a file whose run said a #warning is read at every build, not kept (ccl_read_file_/3), which a store of an older reader may hold
%% ccl_reader_version(253).   % 253 (1.6.101): the program's own header's prescan and the read of its tokens in its run's depth, so a header that it includes counts its __INCLUDE_LEVEL__ from it (ccl_pp_own_parse/3), which a kept read holds; a weak alias's name in parentheses before a call asked once, as a call's (ccl_use_value/4)
%% ccl_reader_version(252).   % 252 (1.6.100): an integer literal's own spelling before a user-defined suffix, `spelled(int(N), '0x1F')' (ccl_udl_spelled/4), a C++ function declared with no constexpr noted (ccl_note_plain_decls/2), a C++ item's later line noted (ccl_item_line_note/2)
%% ccl_reader_version(251).   % 251 (1.6.98): a weak alias's name that the file's scope names before its #pragma weak, ambiguous after it (ccl_weak_top/4, ccl_weak_amb/3), a literal operator template's arguments after its name (ccl_primary_//3), an empty mem-initializer's braces or parentheses noted (ccl_einit_note/4), a function's declarator line noted (ccl_fn_line_note/2)
%% ccl_reader_version(250).   % 250 (1.6.97): the program's own header's __INCLUDE_LEVEL__ and __BASE_FILE__ count from its includer (ccl_pp_outer_run/2, pp_own_outer/2), which a kept read holds
%% ccl_reader_version(249).   % 249 (1.6.96): GNU's __float128, a type word (ccl_gnu_word/2, ccl_basic_type/1), refused off x86-64 Linux (ccl_float128_spec_check/1), and its `Q' suffix, `floatq' and quad(Text) (ccl_float_suffix//1); GCC's #pragma weak A = B of a name that the unit does not declare, a declaration of it (ccl_weak_orphans/2), and the pragma in the program's own header, read raw (ccl_weak_pp/2)
%% ccl_reader_version(248).   % 248 (1.6.95): C++'s member array of no constant bound refused as C's (ccl_mf_fault/4)
%% ccl_reader_version(247).   % 247 (1.6.92): a const floating object's name in the constant fold (ccl_float_shaped/1), an enumerator's value over one
%% ccl_reader_version(246).   % 246 (1.6.90): a record's member's faults at its own line (ccl_member_faults/2, ccl_mf_fault/4, ccl_mf_bits/4), a flexible array member that another follows ('$ccl_fam'), C++'s members' lines for the desugaring ('$ccl_mlines')
%% ccl_reader_version(245).   % 245 (1.6.89): an #if's and an #elif's numbers checked where the run reads them and an empty #elif's condition (pp_cond_nums/2, pp_elif_asked/2), a floating named constant (ccl_note_own_constant/1), C++'s `enum n::E' (ccl_enum_c//2)
%% ccl_reader_version(244).   % 244 (1.6.88): a member of an anonymous struct or union that redeclares the record's refused at the read (ccl_member_anon_dups/5), a member declared twice at its name's line, GCC's `#pragma weak A = B' and `_Pragma("weak X")' (pp_weak_words/2)
%% ccl_reader_version(243).   % 243 (1.6.87): a record's or an enumeration's definition that no `;' ends before a basic type's word refused at its read (ccl_after_def/4), and C's last member with no `;' before its `}' taken (ccl_member_end//0)
%% ccl_reader_version(242).   % 242 (1.6.86): an argument list's comma before its `)' refused (ccl_args_next//1)
%% ccl_reader_version(241).   % 241 (1.6.85): a member declared twice refused by the reader (ccl_member_dups/4), u8'c' below C23 refused (ccl_primary_//3)
%% ccl_reader_version(240).   % 240 (1.6.84): GCC's #pragma weak's marks on a declarator (ccl_weak_pass/3), an enum's fixed type and [[...]] at every level of C, GNU's __typeof_unqual__, __has_include in a text line refused
%% ccl_reader_version(239).   % 239 (1.6.83): GCC's `__thread' as thread_local, the transparent_union attribute's mark on a union and a union's typedef
%% ccl_reader_version(238).   % 238 (1.6.82): GCC's #pragma pack's marks after a struct's key (ccl_pack_pass/2), the struct's pack(N) marker, C23's attributes on a statement
%% ccl_reader_version(237).   % 237 (1.6.80): a for's step that names its condition variable stands at the end of the body's block, behind a label (ccl_cont_goto/3)
%% ccl_reader_version(236).   % 236 (1.6.79): GNU's case range, `case A ... B:', read as case(L, gnu_range(A, B), S); a label's address, `&&L', label_addr(Line, L), and `goto *E;', igoto(Line, E)
%% ccl_reader_version(235).   % 235 (1.6.78): a while's condition declaration made and tested in each pass, and its name declared again in the body's own block refused (ccl_cond_redef/2). 234 (1.6.77): a function declared again with another type, `conflicting types for 'f'' (ccl_redef_fn_check/6). 233 (1.6.74): a file-scope item's and a class member's calls noted at their first line, a do's condition at its own (ccl_item_line_at/1, ccl_do_line_note/2), a dependent base brings no names and an unscoped enumeration's enumerators are a class's (ccl_dep_base/1, ccl_scan_enum/3), a later member's type read from its declaration's tokens (ccl_cls_late_type/3), a namespace's function by its argument's namespace (ccl_adl_named/2)
%% ccl_reader_version(232).   % 232 (1.6.73): a class's data members' types stand in a frame for the format macros (ccl_cls_types_open/2, ccl_cls_note_types/1), a name that only a namespace declares is the program's in a namespace's body and after a using (ccl_prog_note/1, ccl_ns_body_in/1), a template's call that no argument makes dependent notes what it saw (ccl_call_seen/2), the declarators of one auto deduce one type (ccl_auto_same/2), and an auto whose initializer names it is left to the desugaring; 231 (1.6.72): a C++ call notes the declarations of its name that it saw, and a call that a later overload changes is kept for the desugaring (ccl_call_seen/2, ccl_uses_keep/0, ccl_uses_check/1); a C format macro's argument that nothing declares yet is refused in clang's words (ccl_fmt_unknown/1), which a kept read of an accepted program would serve; 230 (1.6.71): a C++ call of a name that two declarations of two types give is the desugaring's to deduce for an auto, and a call whose callee's result the program wrote makes its auto name sure (ccl_auto_by_overload/1, ccl_auto_sure/1); a template's body notes its values, its value parameters known, and its dependent calls apart (ccl_use_value/4, ccl_use_known/1, ccl_use_call/4, ccl_uses_check/1), which a kept read would serve; 229 (1.6.70): 229 (1.6.70): a C++ name used before any declaration of it is refused at the file's end, as C's since 1.1.2 (ccl_uses_open/1 for C++, ccl_use_known/1's class frame and its type names, a template's body noting a call of literal arguments alone, an init-capture's name in scope), which a kept read of an accepted program would serve; 228 (1.6.68): C++'s `__null', the compiler's NULL in C++, is a void pointer of a long zero, told from a written `(void *)0' (ccl_primary_//3), a typedef of a name that nothing declares is that name's type (ccl_specs//8), and an object's name and a `*' as a template's argument is refused (ccl_targ//2); 227 (1.6.65): in C++ a default member initializer of the program's code has its line beside it, `dmi_line(N, L)', for the words of its refusal (ccl_dmi_items/4); 226 (1.6.64): in C++ an object's, a local's, a function's or a member's name after `new', in a named cast and on an alias's right side is a type, `typedef(N)', which the desugaring refuses in clang++'s words, where the read failed (ccl_cpp_unknown_type//2); 225 (1.6.63): in C++ an unknown name where only a type can stand is a type, `typedef(N)', of the program's code alone -- after `new', in a named cast's `<...>', an alias's right side, a template argument, and a block's `name & name =' (ccl_new_specs//2, ccl_cast_type//2, ccl_alias_rhs_//2, ccl_targ//2, ccl_ref_decl_ahead/2), where each was the reader's syntax error or an expression; 224 (1.6.62): `T{}' is a braced temporary of no value, `braced_temp(call(F, []))', and `new T{args}' the reader's `new_brace(T, As)', where both were the parenthesized form, `T()' and `new T(args)' (ccl_braced_temp/4, ccl_new_expr//1); a class's static constexpr data member with no initializer is refused at its line (ccl_constexpr_members/3); 223 (1.6.58): a lambda's ellipsis is kept, the mark `lvariadic' among its captures and words (ccl_primary_//3); 222 (1.6.57): a qualified name in a parenthesized declarator after its pointers, `int (*M::pick)(int) = f;' (ccl_direct/4), and a _BitInt's width refused past its limits (ccl_bitint_spec_check/1); 221 (1.6.41): an extern inline definition defined again is clang's words of a GNU mode (ccl_redef_words/5); 220 (1.6.40): GCC's weak, alias and section are qualifiers gattr(G) of the declarator's type (ccl_gattr_take/2); 219 (1.6.39): a C++ compound literal's storage class is refused in clang++'s words (ccl_complit_stored/5), GNU's extern inline with gnu_inline is a declaration (ccl_gnu_inline_item/3), a braced string literal for a character array is the literal (ccl_braced_string/3); 218 (1.6.33): a `[[...]]' attribute's error and unavailable are read in their own scope alone, `gnu::' and `clang::' (ccl_skip_attr//0, ccl_clang_scope//0); 217 (1.6.31): C23's static compound literal is a static object of its block, `*({ static T $clN = I; &$clN; })' (ccl_complit_stored/5), where its storage class was dropped; 216 (1.6.30): a C block's enumerator is its block's -- a use in the block its value, the block's end takes it out of the table, and the passes' table has it after the file's (ccl_block_enum_value/2, ccl_drop_block_enums/1, ccl_collect_block_type/5); 215 (1.6.29): GCC's error attribute kept as the result's qualifier error_attr(M) (ccl_error_attr_note/1); 214 (1.6.26): a member function's marks after its qualifiers taken (ccl_init_take_own/2), and C++'s unavailable mark naming its function (ccl_unavailable_named/3); 213 (1.6.25): a K&R definition refused at C23 and its undeclared parameter since C99 (ccl_knr_check/3), a block's extern declaration held to its object's type (ccl_redef_block_externs/4); 212 (1.6.24): a mutable member marked, mutable(N) beside the members (ccl_mutable_marks/3), a constexpr pointer a const pointer (ccl_constexpr_fold/2), and the file scope's walk refuses an object declared again with another type (ccl_redef_obj_type/8); 211 (1.6.22): GNU's `x ?: y' read (ccl_gnu_cond/3), and a parenthesized name called, paren_callee(id(N)), which looks in no argument's namespace; 210 (1.6.21): a C++ summary's AST file declares its two predicates discontiguous (ccl_ast_head/1), so that no load of it warns over cocolog 3.67.0 and later, decltype's operand and a return keep the parentheses around a member access over any object (ccl_paren_matters/1), a block reads a namespace alias (ccl_block_item//3), and the preprocessor answers clang's __FILE_NAME__; 209 (1.6.15): a function declared not to return -- `_Noreturn', `[[noreturn]]', GCC's `noreturn' -- has the qualifier `noreturn' on its result (ccl_noreturn_note/1, ccl_add_noreturn/2), where the mark was read and dropped, so a read that dropped it is read again; 208 (1.6.14): an enumerator is in scope just after itself (ccl_enumerator//1 over ccl_use_pend/1), so `enum e { A, B } v = B;' is read, where the use check refused it, `use of undeclared identifier 'B''; 207 (1.6.9): a program's own format, print, println or clone is its own, where the global macro was called (ccl_prog_named/1), and in C++ so is a member of the class or of a base in the class's scope (ccl_cls_names_ahead/5), so a read that kept the macro's expansion is read again; 206 (1.6.8): GCC's cleanup attribute on a block's automatic object is the defer of its call, and constructor and destructor mark a function's result (ccl_cleanup_decl/2, ccl_init_take/2), so a read that dropped them is read again; 205 (1.6.7): a second definition at file scope is refused in C at the end of the read (ccl_redefinitions/3) -- a function's body, an object's initializer, a tag at C17 or one of other content at C23, an enumerator, a typedef of another type -- so a read that the store kept before it is not served; 204 (1.6.5): an instance's object at file scope with no storage word is linkonce, one in the program, as the instance's functions are (ccl_inst_linkonce/2), so a read that kept an instance's items is read again; 203 (1.6.2): a call of a name that the program's own text declares -- its file, a header of its own, a local or a parameter in scope -- is that declaration's call, never a macro file's macro of the name (ccl_prog_named/1), so a read that expanded one is read again; 202 (1.3.1): `<<` and `>>` over an instance ask their own word first, then the second word `write`/`read`, whose typed form only, which the iostreams' functions are (ccl_iop_alias/2, ccl_iop_alias_pick/6); 201 (1.1.2): a name used before any declaration of it is refused in C, where a later declaration at file scope or an enumerator names it (ccl_uses_check/1), so a read that kept such a unit is read again; 200 (0.310): an #include inside an item of the top run is its file's text in place (pp_splice_include/4), a read names those files ('$spliced_files'/1), an #include among enumerators, members, declarators or a block's items stops a raw read, and a #define among an initializer's items is passed (ccl_init_pp//0); 199 (0.309): a maker by name, `make_unique<point>(x)' -- the instance of its list's, by the fact maker_<macro>_<name> (ccl_typed_maker/2) --, and `*p' and `p->m' over an instance of a pointer's type macro, the fact pointer_<macro> (ccl_iop_deref/2, ccl_iop_arrow/2), ccllib's <memory.pl>; 198 (0.308): the typed call by name takes a function's name between its < and >, the name its word -- `visit<show>(v)', ccllib's <variant.pl> -- where a name that the read does not declare, or declares a function, was refused (ccl_typed_name_word/2); and a call by name of a name that ends in a digit asks no count after it, `get_1(t)' no `_get_11' (ccl_inst_call_counted/3); 197 (0.306): `own' is a keyword and no name that a program declares: refused at its line wherever a declaration, a pattern or a C++ name gives it (ccl_own_named/1, ccl_own_not/1, ccl_own_bound/2); 196 (0.305): a typed call by name, `get<0>(t)', is the instance's function `<instance>_get_0', its place where the module says so (ccl_typed_name_call/4); 195 (0.304): `<=' and `>=' over an instance ask its type macro's own `_le' and `_ge' first, typed and plain, and with the instance on the right the other one's (ccl_iop_own/2, ccl_iop_mirror_own/2), so the read of such an operator changes; 194 (0.302):an empty list `()' in C before C23 is no prototype, the mark q(false, [noproto]) in the function type's variadic slot (ccl_empty_params/1), and a K&R definition's type is marked so; a declaration with no prototype keeps the prototype before it (ccl_kept_proto/2); 193 (0.298): the program's own header whose raw read is not its text -- a macro that it defines, or a macro of its includer's, named by its items, or a conditional past its guard -- is read again as the program's file is (ccl_raw_not_its_text/2), the includer's macros that its lines name join the configuration at its #include (pp_inc_user_macros/4), a header is read in its includer's scope where the unit has a macro file of its own (ccl_user_macro_files/0), and a name that C's file scope declares again as another kind of symbol is refused (ccl_kind_clash/2), so what the store keeps changes; 192 (0.297): a struct of C or an array whose object holds an instance's, declared with no initializer, is born zero as the instance's object is (ccl_holds_instance/1); 191 (0.295): a view's type macro, whose macro file has the fact `view_<N>', marks its instance `view(T)' beside its `inst/4' (ccl_view_macro/1); an instance made of an array of a known count asks the function named with the array's own word first (ccl_of_array/4); and in C++ an instance made of another instance's object with no `_of' is refused by name -- a read may hold other items than a kept one; 190 (0.294): a conditional's arms decay in its type (ccl_type_of/2 over ccl_cond_decay/4), an array arm to a pointer to its element, so a read that a conditional's type decides -- `_Generic(c ? buf : "x", ...)', an `auto' -- may answer otherwise than a kept read; 189 (0.293): the program's own header whose raw read met an instance is read again as the program's file is, in its place (ccl_read_unit/3), a header where the unit has an instance is read in its includer's scope and kept in no cache (ccl_include_read/2, ccl_unit/3), and a read that calls an instance's function meets the instance (ccl_inst_ensure/1), so what the store keeps changes; 188 (0.291): an operator over an instance whose left operand is no instance is the instance's own relation, its operands exchanged, or its `r' function (`"abc" == s', `"<" + s': ccl_iop_mirror/4), and `>' and `<=' take a typed `_gt' first (ccl_iop_pick/7), each where it was refused; 187 (0.290): the word `own' where only a name can stand is refused by name (ccl_primary_//3, ccl_refuse/1); a macro file's `NAME.pl.h' is included by its absolute path, so a relative `-I' with the program in another directory finds it (ccl_abs_file/2); a header whose raw read throws, or is whole with a header inside it that was not read whole, is read preprocessed (ccl_read_unit/3, ccl_raw_cut_inside/1), where it was dropped whole or cut -- what a kept read of a file that includes such a header holds changes; 186 (0.288): a call by name asks the function named with the word of an argument's type first -- `<instance>_<name><count>_<word>', `<instance>_<name>_<word>', then the forms by the count (ccl_inst_call_name/5) --, and a typed name, a call's, an operator's and `_of''s, asks each word that the type asks (ccl_arg_type_words/2): the instance's name through a typedef, the type's own word, and for a pointer to an object that is not const the pointer to const's; a name with a word is a form of the call where its function takes the call's count of arguments (ccl_inst_call_count/3), and a call with another count of arguments than its function takes is refused by name (ccl_inst_call_miscount/4), where it was made with the arguments that it had; an argument of another type where the function takes a pointer to the instance is refused by name (ccl_inst_call_other/3), where it went as it was written; 185 (0.286): the address of an element that an instance's `[]' gives as a value is refused by name (ccl_iop_address/1), where `&b[i]' was read as the address of the call's result; 184 (0.285): an instance's birth -- a block's automatic object of any instance's type declared with no initializer is given zero, one of a type with no drop too (ccl_born_zero_vars/2), and `T a = x;' and `a = x' with x of another type are `<name>_of(x)', the name with the word of x's type first (ccl_of_value/3); what a kept read holds of such a declaration changed; 183 (0.284): operators on instances, part 2 -- `% & | ^', the unary `-' and `~' and the compound assignments over an instance's object are calls of its type macro's functions (ccl_iop_word/3, ccl_iop_unary/4, ccl_iop_assign/4), the function named with the word of the right operand's type before the plain one (ccl_iop_pick/6), `>>' takes its right operand by value where the parameter is no pointer, `v[i]' is a value where the macro defines `_item' and `v[i] = x' its `_set_item', and C++23's `a[i]' over an instance is the macro's as C++17's is; what a kept read holds of such an expression changed; 182 (0.282): a unit kept in the store names, with the macro files that it includes, the files that each loads by a directive (ccl_macro_loads/2: ccllib's <set.pl> loads tree.pl), and the user's file each macro file that its includes reach, at any depth (ccl_kb_macro_deps/3): what a kept read holds of its deps changed, so the stores begin again; 181 (0.274): a call whose first argument is an instance's object, or a pointer to one, is the instance's function of that name (ccl_inst_call/4), told by the count of its arguments where the name has several forms; an instance's function is made at its first call by its macro file's fn_N/3 (ccl_inst_ensure/1), the unit's made functions fn(F) beside its instances; a macro file's NAME.pl.h is included with it; each library directory's ccllib/ is on the path -- what a read holds changes. 180 (0.270): in C++ too an instance's operator is the call of the function its type macro defines for it, where the macro defines one (ccl_iop_ours/1), an operand of a reference type the object it refers to, and C++'s own operator where the macro defines none; and a macro's argument taken unread is read where its C text puts it, where cicilang++ refused the call: what a read gives changes; 179 (0.269): in C++ a `[' whose closing `]' no lambda's introducer would have after it (ccl_cpp_list_ahead//0, ccl_lambda_follows/1) begins a list or map literal, outside a library header's read, where it was a lambda's introducer that did not read: what a read gives changes; 178 (0.268): in C++ the program's own header is read as the program's file is, its directives run, its macros expanded and its includes passed on to the reader (ccl_pp_own_parse/3), where it was read raw (its macros unexpanded) or flattened (a library header to the desugaring): what a read gives changes; 177 (0.267): in C++ too, a type macro's unqualified name outside a library header's read, `vector<int>' (ccl_tmacro_spec//2 before the C++ type's clause), and a typed function macro, `max<double>(a, b)' (its clause before the C++ qualified name's); a C text's functions in C++ under noexcept's mark, `nxif(bool(true), S)' (ccl_ctext_nx/3); autodrop's defers and moves in C++ too (ccl_autodrop_decl/2, ccl_autodrop_fn/4): what a read gives changes; 176 (0.266): an instance's operator in C -- `a + b', `a == b', `a < b', `v[i]', `out << x', `in >> x' -- is read as the call of the function its type macro defines for it, `<name>_add', `_eq', `_lt', `_index', `_shl_<word>', `_shr_<word>' (ccl_iop_binary/4, ccl_iop_index/3), and refused by name where the macro defines none: what a read gives changes; 175 (0.264): a macro's argument taken unread -- unread(_) at a place of a clause head -- is its tokens, read where the macro's C text puts it (ccl_unread_call//3, ccl_ctext_unread/3), and a macro file's entries hold unread(CName, Arity, Places) (ccl_pl_unread/4): what a read gives changes; 174 (0.263): a list or map literal in C, `[int; 5, 3, 9]', `[int:double; 5: 1.25]', `[1, 2.5]', read as list_lit(L, Types, Items) and made at the place that gives its type the call of its container's <name>_from (ccl_list_literal//1, ccl_lit_resolve/3): `[' begins a C primary, and what a read gives changes; 173 (0.262):autodrop -- a block's object of a type macro's instance that has a drop gets a defer of the drop after its declaration, ['$autodrop'(V)], and zero where it has no initializer, a parameter by value a defer at the body's head (ccl_autodrop_decl/2, ccl_autodrop_fn/4), and the object named whole by value is moved, move(v) (ccl_amv_stmt/3); the drop's parameter is marked dying (ccl_inst_drop/4): what a read gives changes; 172 (0.261):the grammar takes a type macro where a type stands (`vector<int>', ccl_tmacro_spec//2) and a function macro's explicit types (`max<double>(a, b)', ccl_typed_call/5), and an item stands after the instances its read made; 171 (0.260): an #include of an absolute path is found (ccl_resolve_include/3), where a read held `missing' that a store would serve again; and a macro may read C text with holes (ccl_c_items/3 ...); 170 (0.258): C reads GCC's `__builtin_types_compatible_p(T1, T2)' as the integer constant it answers (ccl_types_compat/3), and a C++ read notes a function of the program's text defined with no constexpr ('$ccl_plainfn', ccl_note_plain_fn/3): what a read gives changes; 169 (0.257): `= delete("why")' read as `deleted(Why)' (ccl_delete_reason//1, ccl_deleted_body/2), its reason kept for the refusal of a call where it was dropped; a C read refuses a static assertion whose condition does not fold (ccl_assert_holds/3), and notes a C23 constexpr structure as agg(T, Items) and a block's enumerator as its frame's constant: what a read gives changes; 168 (0.254): cocolog 3.x reads `[]' apart from `'[]'': a store or a C++ summary written under cocolog 2.x holds the subscript operator's name as `[]' (`operator([])', 5666 times in libc++ 18's summaries at 0.253), which 3.x reads back as the empty list -- every store and every summary of 2.x starts afresh; what a read gives does not change; 167 (0.236): a lambda keeps its place, `at(Line, K)' last among its captures, K its count in its file's read (ccl_lambda_at/2), so two lambdas of one text are two closures; GCC's `abi_tag' on a class's head kept, the marker abi_tag(Tags) (ccl_abi_tag_note/1): what a read gives changes; 166 (0.232): a method's `noexcept(false)' kept as `noexcept(bool(false))', so a destructor that says it may throw, where one that says nothing is noexcept by its subobjects; an asm operand without a name named '', which no C name is (it was `none', and `%[none]' met the first unnamed operand); 165 (0.228): `#x' makes a string literal spelled as written, tok(lit, Spelling, L), read as the reader reads that spelling, and a name written with a universal character name keeps that spelling there (ccl_ucn_mark/4): a string that a header's body stringizes changes; 164 (0.221): an identifier's characters past ASCII by the language and its level (library/ccl_xid.pl), the white space past ASCII, `__has_attribute' 1 for the GNU attributes the reader recognizes, the C level compared by its year and C99's and C11's `__STDC_VERSION__', and <assert.h>'s own read under -DNDEBUG with no NDEBUG: what a read holds changes; 163 (0.218): `static inline T x;' among a class's members keeps `inline' beside `static' in its type's qualifiers (ccl_inline_statics/3), so the class defines the member where it declared it: what a read gives changes; 162 (0.215): GNU's inline assembly read, a file-scope asm gnu_asm_file(L, Text) and a statement gnu_asm(L, basic(Text) | ext(Quals, Text, Outputs, Inputs, Clobbers, Labels)), where it was a syntax error (and in C++ a file-scope one an attribute dropped); a __STDC_WANT_* or _LIBCPP_* name the file defines after its first system #include configures the headers' reads, and a features.h name counts at the first header that reads the C library; a declaration directly contained in a linkage specification is extern, so `extern "C" int g;' declares g where it defined it: what a read gives changes; 161 (0.214): an ISO mode (-std=c17, c23, c++20 ...) predefines `__STRICT_ANSI__' and a GNU mode `linux' and `unix', and a C read's keys carry the mode (`i', ccl_read_level/1): glibc declares ISO C's names alone in it; in C++ <float.h>'s C23 names by the level alone (C++26's <cfloat>); `typeof' a name of the program's under -std=c17 and -std=c++20, and `typeof_unqual' C23's alone (ccl_typeof_word/1); `asm' the label's keyword `__asm__' in a GNU C mode and in C++ (ccl_asm_keyword/0); every header read under the program's feature-test macros, folded into each key (pp_ftm_find/1, ccl_ftm_tag/1), and `assert' by NDEBUG at each inclusion of <assert.h>: what a read gives changes; 160 (0.213): a universal character name in a macro's name is the character it names, so `#define caf\u00e9 1' defines `café': a read that names one changes; 159 (0.211): in the preprocessor's mode a literal, a digraph and C++'s alternative token are spelled as written (tok(lit | dg | alt, Spelling, L)), so `#x' spells them so, and a stringized name past ASCII is UTF-8: a string that a header's body stringizes changes; a computed #include names its header, and its name is joined by the marks of white space: what the user's file's read holds changes; 158 (0.210): an argument's tokens keep their hide sets and a function-like macro's expansion is hidden from what its name and its closing parenthesis both are, an object-like macro's `##' pastes and an argument's `##' does not, `__VA_OPT__' asks the expanded variadic argument, a character that begins no token is one of its own in the preprocessor, `$' a letter: what an expansion gives changes; 157 (0.209): a stringized argument keeps a space only where white space stood between two of its tokens, the preprocessor's text lines and macro bodies lexed marked (ccl_lex_marked//2, the native mode punctsp), and `#__VA_OPT__(...)' stringized: a string that a header's body stringizes changes; 156 (0.206): a class's `final' kept, the marker final_class among its members; `nullptr' a `std::nullptr_t', base([], [nullptr_t]), where it was a `void *' and the summaries hold what it typed; a braced list's item `[k] { ... }' a lambda, never an array designator with a braced value; `auto x{e}' of one item read as `auto x = e', where `auto x = {e}' stays a braced list. 155 (0.205):a prototype's trailing requires-clause joined to its template's head, and a member's defined out of its class kept, mreq(R, Sto); a lambda's noexcept kept, lnx(yes | no | cond(E)); an alignment operator's operand an expression too, alignof_expr(E), and `__alignof__' and `__alignof' read in C; a static assertion among a struct's members read in C; a typedef of a noexcept function type keeps its mark, and a function type's conditional noexcept is nxif(E); GCC's `aligned' on an enum the qualifier aligned(E) on its base; GCC's packed and aligned in the standard spelling, [[gnu::packed]] and [[gnu::aligned(N)]], kept as the GNU spelling is, and a member's leading attribute kept for that member; `__has_cpp_attribute' and `__has_c_attribute' answer the vendor attributes (gnu::, clang::) that the compiler honours or that change nothing, so libc++ flattens over its [[_Clang::__lifetimebound__]] and kin: what a read gives changes. 154 (0.203): GCC's `packed' and `aligned' attributes kept -- a struct's and a union's markers packed(1) and align_as(E), a packed enum's base marked packed_enum, a member's qualifiers packed and aligned(E), a variable's aligned(E), a typedef's and an alias's taligned(E) -- `_Alignas' on a pointer object moved to the pointer, and an attribute before a struct's key and among a declaration's specifiers the declaration's, every declarator's. 153 (0.202): `operator new[]' and `operator delete[]' names of their own, operator('new[]') and operator('delete[]'), where they were operator(new) and operator(delete), and `::new' and `::delete' marked, global(E); 152 (0.201): a function-try-block read, a constructor's and a destructor's body `fntry(Body, Handlers)' and any other function's `{ try Body Handlers }', and a member initializer's designated braced list one argument, `init(N, [init(Items)])' (libc++ 21's <flat_map> and <flat_set> read whole); a hex, octal or binary literal with no suffix past INT_MAX that an unsigned int holds is a `uint' token in both lexers (C 6.4.4.1/5; signed in #if), an `ll' one past LLONG_MAX an unsigned long long, and a deleted function noted in no table (a summary's `decl/2' lines: libc++'s poison pill `void make_error_code() = delete;' typed `std::make_error_code(e)' void); a lone `;' among a class's members is an empty-declaration (libc++'s <mdspan> read whole); a `>>' that closes two template argument lists ends the scan ahead, which notes a nested class, struct, union and enum; a plain union's tag in C++; a namespace-scope typedef that two namespaces define otherwise keyed apart in the AST beside a summary, and a class a header declares and never defines keeps its namespace path there; the digraphs and C++'s alternative tokens in both lexers, a `%:' line a directive; an attribute after `enum' and its key (libc++'s `enum [[deprecated]] codecvt_mode', <limits>'s float_denorm_style at C++23, read as a variable); a block's named struct or union defined with its declarators read in C++ as its definition and a declaration over the elaborated name (ccl_block_tag_split/2: a substituted template argument's struct was renamed a local one); 151 (0.199): a noexcept-specifier's condition kept, a method's `noexcept(E)' qualifier and a free function definition's `nxif(E, Sto)' storage, `noexcept(true)' yes; a free function template's trailing requires-clause joined to its head's (ccl_take_treq/4); 150 (0.198): noexcept kept on a function TYPE, fn(Ps, q(V, [noexcept])), the declared function's own suffix plain (ccl_own_fn_nx), a member function type's noexcept after its qualifiers; `__has_cpp_attribute' answered with the standard attributes' values in #if and in a text line, so libc++ 18 lays its views' members [[__no_unique_address__]]; an init-capture pack, `[...xs = e]' and `[&...xs = e]', the captures cap(init_pack, N, E) and cap(init_ref_pack, N, E); a structured binding pack, `auto [a, ...xs] = e', the element pack(N), and attributes after a binding's name read and dropped; 149 (0.197): a parenthesized name or member access in decltype's operand kept, decltype(paren(E)) (`decltype((x))' a reference), and a `return (x);' kept, return(L, paren(E)) (a `decltype(auto)' result a reference); 148 (0.196): u8"..." and u8'c' kinds of their own (u8str, u8chr), C23's and C++20's char8_t literals; a prefixed character literal one character, a UTF-8 sequence its code point; a plain one of several bytes, a universal character name past ASCII's among them, a multi-character constant, an int token, and one byte past 127 a signed char's value where plain char is signed; an identifier past ASCII and a universal character name in one; adjacent string literals of different prefixes one literal of the prefix: what a read gives changes; 147 (0.195): the program's file-scope `const' and `constexpr' integers named constants in a table of their own, a C23 `constexpr' local its block's own, a read's include of the program's header noting its constants; in C an array's bound, a bit-field's width and an enumerator's value fixed where read; an enum over another enum's enumerator folded again once the table is written; 146 (0.194): the predefined macros clang's on Linux -- `_GNU_SOURCE' in C++, `wint_t' unsigned, the 64-bit types `long', an empty `__USER_LABEL_PREFIX__', the default CPU k8's, `__STDC_VERSION__' C's alone, the function-like `__INT64_C(c)' and kin answered, C23's `__CHAR8_TYPE__' and binary formats, no `__STDC_VERSION_*_H__' predefined -- so every header flattens over glibc's GNU declarations in C++; an asm label kept, the qualifier asm(Sym); `__builtin_is_virtual_base_of' a trait; C++'s `alignas' before a file-scope declaration or a member kept as the qualifier aligned(E), where it was dropped as an attribute; `__has_builtin(__builtin_clear_padding)' 0, as clang answers; a typedef, a tag or a name `names' no longer the named caches' index (ccl_cache_index/2); 145 (0.193): exceptions on in C++, as clang++ has them -- `__cpp_exceptions' and `__EXCEPTIONS' predefined unless -fno-exceptions -- so every libc++ header flattens in its exceptions configuration (its throwers throw, its try blocks are there), and a summary read under -fno-exceptions is keyed apart; a library header's summary names the free functions it declares noexcept (`nothrow(N)' lines, the library's set apart from the program's), so `noexcept(e)' answers the library's declarations (144 was this step's first form, never committed); 143 (0.191): RTTI on in C++, as clang++ has it -- `__cpp_rtti' and `__GXX_RTTI' predefined unless -fno-rtti -- so every libc++ header flattens in its RTTI configuration (`any', `function', `shared_ptr', `exception_ptr' change), and a summary read under -fno-rtti is keyed apart (`@no-rtti'): what a read gives changes; 142 (0.188): the grammar's rules change and a read gives the same tree, byte for byte -- one look at a specifier's keyword and at a type's name of one word, a file-scope table of atoms alone, a directive line marked once, the text of a summary and of its AST written as atoms: a summary is read again with the rules that write it; 141 (0.187): the grammar's rules change and a read gives the same tree, byte for byte -- the sets of names are the whole record (no list of every name beside them; a template head's names logged as they join), one look before the attributes and at the end of the specifiers, an out-of-class definition's qualified name read once: a summary is read again with the rules that write it; 140 (0.186): a qualified name that names no type -- an enumerator, a class's data member or member function, a class template's name with no arguments -- declares no parameter (`partial_ordering::less(_OrdResult::__less)' is the static's definition where `std::__less' was read before; it was a member function's declaration and lost), and a library header's read starts from the seed set of templates, so a header reads alike after other headers: what a read gives changes; 139 (0.185):a template template parameter's own list is read, and a second entry of the head, ttp(N, List), carries it where one of its parameters has a default: what a read gives changes; 138 (0.184): a template template parameter's list skips a parenthesized group and ends at a `;' -- `template <template <class T, bool = (sizeof(T) < 4)> class TT>' was a syntax error: what a read gives changes; 137 (0.183): the scan ahead of a class body stays in its member -- a parenthesized group skipped, a `;' or a `}' ending it -- so a comparison in a member template's head no longer notes a later name as a function template (libc++ 21's <variant> noted `shared_ptr', and <mutex>'s read stopped at shared_ptr's deduction guide): what a read gives changes; 136 (0.182): a class declares its members' names and a function its parameters' and locals', so a collided name in a deeper namespace's class is renamed to its key where only a member's parameter shares it (libc++ 22's `__adjacent_transform::__fn'): the AST beside a summary changes; 135 (0.181): a pointer to member function keeps its cv- and ref-qualifiers, `int (A::*)(int) const' the member function type fn(int, [int], q(false, [const])) (they were read and dropped): the AST of every such declarator, a libc++ header's specializations over them among it; an ALIAS TEMPLATE that a deeper namespace declares beside an outer name is keyed apart in the AST beside a summary (std::pmr::basic_string is `pmr.basic_string'); 134 (0.179): an integer literal's tail that is no integer suffix, and the exact `i', `if' and `il' of a number, are its ud-suffix in C++ ([lex.ext]/1: `3us' was `3u' and the suffix `s'): new tokens for such literals; `3ll' and `3ull' kinds of their own, llong and ullong, read as the casts to long long and unsigned long long they amount to (they were long and ulong); our <stddef.h> clears glibc's __need_* requests, so libc++ 18's headers read whole at C++23 (<complex> stopped at unique_ptr); 133 (0.162): a vector type's attribute (GCC's `vector_size', clang's `ext_vector_type') is kept on the declarator or the alias it stands on, `base(Q, [vector(size | ext, E, Element)])', and `__builtin_convertvector(e, T)' is read in C and C++ with its operand an expression; 132 (0.161): a qualified type name before a parenthesized declarator of a pointer or a reference is a type in a block (`ns::T (*a)(ns::T) = nullptr;'), and in C++ an `auto' initialized by a name the table holds as a function is the desugaring's to deduce; 131 (0.160): a user-defined floating literal is one token in both lexers, `tok(floatudl, fs(Text, Suffix), L)', and `udl(Sfx, ldbl(Text))' to the parser; a floating constant under a cast to an integer type folds (`(int) 2.5L', `(int) 9.5f'), and a C enumerator that does not fold fails its item, so a summary's enum values and a header's raw read change; 130 (0.154): a long double literal keeps its text, `tok(floatl | imagl, Text, L)' in both lexers and `ldbl(Text)' or `imagl(Text)' to the parser (the long double headers' `__LDBL_MAX__' and kin are in every summary's AST); 129 (0.143): a double or a float literal past the largest double is an infinity, as clang reads it (it was the largest double, ccl_finite_float/2, while cocolog could not read an infinity back; a long double literal keeps that clamp); 128 (0.138): an alias declaration's right side, where its normal read fails, is read again with a function template's template-id taken as a type (libc++ 21's experimental <__pstl>, `using _FindIf = __dispatch<...>;' beside <variant>'s member `__dispatcher::__dispatch'); 127 (0.136): `__extension__' before a block's alias declaration (libc++ 21's <random> stopped there); 126 (0.136): std::rel_ops is indexed, its items under the keys `rel_ops.<name>' (cpp_ns_quals); 125 (0.132): a stored read's floats come back exactly (the store wrote them with 15 digits), and `decltype(auto)' is read as `auto' with the qualifier decltype_auto, no plain `auto'; 124 (0.129): `__SIZEOF_INT128__' predefined in C++ too, so every libc++ header flattens in its int128 configuration; C23's decimal floating literals, tok(dec32 | dec64 | dec128, Text, L) in both lexers and dec32(Text) ... to the parser, and `_Decimal32', `_Decimal64', `_Decimal128' type words of the grammar's table (they were typedef names); 123 (0.128): an enum's values in the bulk noter are ccl_const_eval/2's (ccl_const_eval_in), a cast wrapping and an unsigned operation typed, so a summary's `enum/2' values change; 122 (0.127): `new T' and `new (p) T' with no initializer are `new_default(T)', default-initialized, apart from `new T()' and `new T{}', value-initialized (the summaries hold library bodies that write both); 121 (0.127): in C++ an enumerator's ENUM is kept beside its value in the table of values (`'$t'(Name)-Tag', a scoped enum's tag as `'$s'(Tag)-1'), so a summary's `enum/2' lines carry it, and the parser declares an enumerator of a named enum with the enum's type; a free function DEFINITION keeps a trailing return type that names `decltype' as its result (ccl_trailing_ret); 120 (0.126): a function with NO parameter DELETED where it is declared (`void iter_move() = delete;', libc++ 21's poison pill of a customization point; `begin', `end', `size', `rbegin', `rend', `weak_order' alike) is indexed as the prototype it stood for in libc++ 18 (cpp_index_name), so the namespace collision with the object `ranges::iter_move' is seen and the unqualified call inside the concept no longer goes to the object; 119 (0.126): the DECLARATION of a free operator template is indexed and registered as its definition is (cpp_template_name, cpp_fn_item), so the default of a template parameter that only the declaration gives -- libc++ 21's `template <class _Tp, __enable_if_t<is_floating_point<_Tp>::value, int> = 0> complex<_Tp> operator*(const complex<_Tp> &, const complex<_Tp> &);', defined later without it -- reaches the definition, and the AST beside <complex>'s summary holds the declaration; 118 (0.126): `__has_builtin(__builtin_common_type)' answers 0 (pp_no_builtin), so libc++ 21 flattens <type_traits>'s common_type on its own specializations, the ones libc++ 18 flattens, not on clang's builtin template; 117 (0.124): a class-scope alias with an attribute before its `=' (`using _Alloc [[__gnu__::__nodebug__]] = allocator<_CharT>;', libc++ 21) is a type ahead of its declaration too; a VARIABLE TEMPLATE's name is a template before its own initializer (libc++ 21's `template <intmax_t _Xp, intmax_t _Yp> inline const intmax_t __static_gcd = __static_gcd<_Yp, _Xp % _Yp>;' read `__static_gcd <' as less-than and stopped <string>); 115 (0.121): `using Bs::operator()...;' in a class is `using(L, pack(Q))', the pack form of a using-declaration; it was skipped to the `;' with the other `using' forms (libc++ 18's `__all_overloads' of std::variant, and C++17's `overloaded' idiom, `template <class... Fs> struct overloaded : Fs... { using Fs::operator()...; };'); 114 (0.117): in a block, `std::lock_guard<std::mutex> g(m);' with `m' a member declared later in the class is an object with an argument, not a function declaration of a parameter of the type `m' (the unnamed-parameter rule is for a prototype); `using typename Base<T>::type;' in a class is the class-scope typedef `type' (libc++ 18's <charconv> `__traits'); a free operator function that a header DEFINES (`inline bool operator==(__thread_id, __thread_id)') is indexed under its free operator name, as a literal operator was; a static data member of a class TEMPLATE defined out of its class (`template <class T> const size_t deque<T>::__block_size = ...') is indexed under the class and merged into its instances (static_def; <deque>'s `begin()' met an undefined symbol), and a type-id takes an ABSTRACT declarator only (`(std::vector<int>(n))' is a parenthesized functional cast, never a cast to the type `vector<int> (n)'); 113 (0.117): a conversion function defined out of its class (`S::operator int() const { ... }', `X<E>::operator valarray<R>() const { ... }') is a function with the conversion type as its result, and its name's type is specifiers and pointers only (<valarray> stopped the read at `__val_expr<_ValExpr>::operator valarray<...>()'); the suffix of a literal operator may spell a keyword (`operator"" if' of <complex>); a VALUE template parameter's name hides a typedef of the same name for its item (`bitset<_Size>' read as a type when an earlier class had a typedef `_Size', and no out-of-class member of std::bitset matched); a user-defined literal is `udl(Suffix, Literal)' (`5_km', `1500ms', `"x"s'); an out-of-class constructor or destructor of a partial specialization keeps its class's template-id as the qualifier `pattern(Args)' (`__bitset<1, _Size>::__bitset()' was every instance's constructor); `(T())' and `(T(n))' are parenthesized functional casts, not a cast to the function type `T ()' nor a type-id with the declarator `(n)' (<thread>'s `thread() : __t_((__libcpp_thread_t())) {}' and `vector<int> r((istream_iterator<int>(in)), ...)' stopped the read); a non-empty braced temporary `T{a, b}' is `braced_temp(call(T, Values))' and goes through an `initializer_list' constructor; `auto a = x, b = y;' is a splice of one inferred declaration per declarator, each read with an assignment-expression (the comma took `b = y' for an expression); 112 (0.117): a local variable hides a typedef name of the same name (`const char *path' beside the filesystem's `path', the vexing parse); a constructor or destructor defined out of its class keeps `inline', `constexpr', `consteval' and the hidden mark in its qualifiers (ctor_def, dtor_def), so libc++ 18's `inline basic_ofstream<...>::basic_ofstream(const char *, ...)' is compiled, not called by a symbol no library exports; 111 (0.117): `__int128' a type word of its own (ccl_gnu_word, ccl_basic_type), a lambda's `mutable' kept among its captures, `friend class X;' kept as friend_class(Q) for the access control; 110 (0.115): an init-declarator names what it declares (`Loop()(1, 2);' is a call); a raw string literal R"d(...)d" and its prefixed forms in both lexers, C++ only (<format>'s escaped-string writer stopped the read at C++23); 109 (0.115): a type requirement reads its own `typename' (`requires { typename T::key_type; }' with `key_type' declared nowhere yet); 108 (0.113): the hidden mark of an attribute that BEGINS an item (after a template head) kept; 107 (0.112): `__visibility__("hidden")' kept on a member defined out of its class, `hidden(Sto)'
%% ccl_reader_version(106).   % 106 (0.112): a member named through an object by its qualified name (`b.A::v', `p->A::f()'), the `1.0li' literal a `_Complex long double', a summary's long terms in the `.big.pl' beside it; 105 (0.112): a lambda's requires-clauses kept, `lreq(R)' among its captures; 104 (0.112): a header's enum keeps its namespace path in the AST beside the summary ('$cpp_hdr_ast_ns'); 103 (0.112): `__has_extension(datasizeof)' answers 1, so libc++'s `__libcpp_datasizeof' flattens on `__datasizeof(T)', a builtin trait whose argument is a type; 102 (0.112): a designated `T{.a = 1}' kept as a compound literal of T with its designators (ccl_braced_temp); 101 (0.112): `__SIZEOF_INT128__' no longer predefined, so every libc++ header flattens in its no-int128 configuration; 100 (0.112): an item declared by a namespace-qualified name stands in that namespace (ccl_flat_quals), so a summary's index keys change; 99 (0.112): std::rel_ops is not indexed (ccl_flat_items), so the AST beside a summary changes; 98 (0.110): a function's noexcept kept (a method's among its qualifiers, a free function's name noted), noexcept(false) and throw(X) no noexcept; 97 (0.109): a namespace alias; a qualified name after `struct' in a class body's look-ahead scan is no member template; 96 (0.109): C++17's nested namespace definition, `namespace A::B { }'; 95 (0.109): the tie is the contextual word `tie', `x tie y', and `<*>' is no punctuator in either lexer; 94 (0.108): C++26's contracts on a function and contract_assert, C++20's modules (module, import, export), a deduction guide indexed under $guide.; 93 (0.108): a compound literal of an unsized array sized by its items; 92 (0.108): a C anonymous struct or union member named $anonK; 91 (0.108): hex floats, a float with a leading dot, the f and L suffixes as their own kinds (floatf, floatl), trigraphs in the ISO modes; 90 (0.104): an array initializer with a pack expansion sizes nothing at the read; 89 (0.104): the integer imaginary literal's suffix kinds, imagui, imagli, imaguli, and \N{NAME} over Unicode 15.0.0 with its aliases; 88 (0.103): the integer imaginary literal is its own token, imagi; 87 (0.101): a static data member defined out of its class indexed under the class; 86 (0.100): an inline namespace marked, a deeper namespace's bare uses rewritten in the AST beside the summary; 85: __has_extension(c_atomic)
%% ccl_reader_version(81).   % 81: a literal past 2^60 is big(Atom) in every summary's item
%% ccl_reader_version(80).   % 80: a template template parameter's name un-noted at its item's end, a tag or a typedef no concept (<variant>'s `template <_Trait X, ...>' read as a constrained type parameter); 79: a braced default argument, C++20's brace-designated initializer (libc++ 18 at C++20); 78: an unnamed parameter of an unknown type name in a C++ parameter list, a destructor called with its template arguments (libc++ 18); 77: _Generic chosen at the read, an unbounded array sized by its initializer, _BitInt in the table, the OS's predefined macros, <limits.h> and the C23 headers; 59: a method's ref-qualifier kept; 60: the C++20 stretch (a constrained parameter, a requires-clause on a member template, trailing, on a lambda; `::template f' alone; a braced subscript; a member variable template; a constrained auto); 61: a concept indexed by name; 62: a function template's explicit template-id is no type (`T &r(std::forward<U>(v))'), a bare concept's name bound; 63: explicit(cond) kept; 64: a pointer to member, typeid, a member class template noted ahead; 65: no RTTI predefined, so every header is flattened again; 66: only a pointer to member takes the trailing cv- and ref-qualifiers (a method's const is the method rule's); 67: a free name outside a template; 68: a nullability word with an argument list (glibc); 69: a pointer to member function's noexcept, a braced list assigned, and the AST's index keys a deeper namespace's name apart; 70: alignas kept on a class; 71: [[no_unique_address]] kept on a member; 72: the AST's index holds a header's inline variable with NO initializer (std::ignore); 73: a pack expansion is a dependent type, and a call of a function template's name is not the reader's `auto' to deduce; 74: `if constexpr' with an init-statement; 75: a member FUNCTION template's name is a template and no type; 76: __OPTIMIZE_SIZE__ predefined, so libc++'s algorithms are the scalar ones

%% ---- the lexer: a DCG over codes ------------------------------------------

%% the lexer runs native when library(cicilang)'s module is loaded
%% (ccl_lex_native/6 in module/cicilang.cicili, the DCG token for token, C
%% speed); '$ccl_lexer' says which, decided once by ccl_ensure_globals
ccl_tokens(Codes0, Tokens, Rest) :- dr_number_codes(Codes0, Codes),   % the numbers that the read refused are names of their length (1.6.196), so the tokens after them keep their places
    (   ccl_native_lexer -> atom_codes(A, Codes), ccl_lex_atom_(A, 1, Tokens, Rest)
    ;   phrase(ccl_lex(1, Tokens), Codes, Rest) ).
%% the same over an atom, from a line: the preprocessor's door
ccl_lex_atom(A, L0, Tokens, Rest) :-
    (   ccl_native_lexer, ccl_lex_atom_(A, L0, Tokens0, Rest0), \+ ccl_odd_lit_toks(Tokens0) -> Tokens = Tokens0, Rest = Rest0
    ;   atom_codes(A, Codes), phrase(ccl_lex(L0, Tokens), Codes, Rest) ).
ccl_lex_atom_(A, L0, Tokens, Rest) :- nb_getval('$ccl_hash', M), ccl_lex_lang(Lg), ccl_lex_native(A, L0, M, Lg, Tokens, Rest).
%% THE PREPROCESSOR'S MARKED LEX (0.209): a text line or a macro body in its mode, each token that layout precedes, and the
%% text's first, wrapped h(T, ['$sp']), the stream's form -- the white space a stringized argument keeps (C17 6.10.3.2/2);
%% the native lexer's mode `punctsp'
ccl_lex_atom_marked(A, L0, Tokens, Rest) :-
    (   ccl_native_lexer, \+ ccl_ucn_text(A), ccl_lex_lang(Lg), ccl_lex_native(A, L0, punctsp, Lg, Tokens0, Rest0), \+ ccl_odd_lit_toks(Tokens0) -> Tokens = Tokens0, Rest = Rest0
    ;   atom_codes(A, Codes), phrase(ccl_lex_marked(L0, Tokens), Codes, Rest) ).
%% A DIGIT SEPARATOR IS C23'S AND C++14'S (1.6.196; C17 6.4.8, [lex.ppnumber] of C++11): before them a number ends at the `'', which begins
%% a character constant, so that `int a = 1'000;' is `expected ';' after top level declarator' with clang's `missing terminating ' character'
%% before it, and `1'0'0' three tokens; both lexers take it at every level, so a line that holds one is lexed with a space there, and the
%% constant after it loses the mark of that space, which a stringized argument would show. It was 1000, a program that clang refuses
ccl_digit_quotes(A, A1) :- sub_atom(A, _, 1, _, '\''), ( ccl_lang(cpp) -> \+ ccl_std_at_least(14) ; \+ ccl_c23_ ), atom_codes(A, Cs), ccl_dq_scan(Cs, [], Ds, no, yes), atom_codes(A1, Ds).
%% ... the walk of a line: out of a string, a character constant and a comment, a run of digits and letters that begins with a digit
ccl_dq_scan([], _, [], F, F).
ccl_dq_scan([0'/, C|Cs], _, [0'/, C|Ds], F0, F) :- memberchk(C, `/*`), !, Ds = Cs, F = F0.
ccl_dq_scan([Q|Cs], _, [Q|Ds], F0, F) :- ( Q =:= 0'" ; Q =:= 0'' ), !, ccl_dq_quoted(Cs, Q, Ds, F0, F).
ccl_dq_scan([C|Cs], _, Ds, F0, F) :- ccl_digit(C), !, ccl_dq_number([C|Cs], Ds, F0, F).
ccl_dq_scan([C|Cs], _, Ds, F0, F) :- ccl_alpha(C), !, ccl_dq_word([C|Cs], Ds, F0, F).
ccl_dq_scan([C|Cs], P, [C|Ds], F0, F) :- ccl_dq_scan(Cs, P, Ds, F0, F).
ccl_dq_quoted([], _, [], F, F).
ccl_dq_quoted([0'\\, C|Cs], Q, [0'\\, C|Ds], F0, F) :- !, ccl_dq_quoted(Cs, Q, Ds, F0, F).
ccl_dq_quoted([Q|Cs], Q, [Q|Ds], F0, F) :- !, ccl_dq_scan(Cs, [], Ds, F0, F).
ccl_dq_quoted([C|Cs], Q, [C|Ds], F0, F) :- ccl_dq_quoted(Cs, Q, Ds, F0, F).
ccl_dq_number([0'', C|Cs], [0' , 0''|Ds], _, F) :- !, ccl_dq_quoted([C|Cs], 0'', Ds, yes, F).
ccl_dq_number([C|Cs], [C|Ds], F0, F) :- ( ccl_alnum(C) ; C =:= 0'. ), !, ccl_dq_number(Cs, Ds, F0, F).
ccl_dq_number(Cs, Ds, F0, F) :- ccl_dq_scan(Cs, [], Ds, F0, F).
ccl_dq_word([C|Cs], [C|Ds], F0, F) :- ccl_alnum(C), !, ccl_dq_word(Cs, Ds, F0, F).
ccl_dq_word(Cs, Ds, F0, F) :- ccl_dq_scan(Cs, [], Ds, F0, F).
ccl_quotes_joined([], _, []).
ccl_quotes_joined([T0, h(tok(lit, S, L), ['$sp'])|Ts], A, [T0|Us]) :- ( T0 = tok(num, Cs, _) ; T0 = h(tok(num, Cs, _), _) ), atom_codes(NA, Cs), atom_concat(NA, S, J), sub_atom(A, _, _, _, J), !, ccl_quotes_joined([tok(lit, S, L)|Ts], A, Us).
ccl_quotes_joined([T|Ts], A, [T|Us]) :- ccl_quotes_joined(Ts, A, Us).
%% ... A LINE THAT MAY WRITE A NAME WITH A UNIVERSAL CHARACTER NAME (0.228), a `\' before `u', `U' or `N': the DCG's, which
%% marks such a name with its spelling (ccl_ucn_mark/4); the two lexers make the same tokens
ccl_ucn_text(A) :- sub_atom(A, B, 1, _, '\\'), B1 is B + 1, sub_atom(A, B1, 1, _, C), memberchk(C, [u, 'U', 'N']), !.
%% ... AND A LINE WHOSE TOKENS HOLD A QUOTE THAT BEGINS NO LITERAL, OR A LITERAL'S PREFIX ALONE (1.6.196; C17 6.4.4.4/1, clang's
%% Lexer::LexCharConstant, whose token ends at the second quote): `''', a prefixed constant of several characters, a literal with
%% an escape that is none, `"\x"', and one that no quote ends, which the DCG takes whole (ccl_pp_token//3). The native lexer
%% read `''' on to the next quote of the line -- `FIRST('', 1) + FIRST('', 20)' was one constant, `'', 1) + FIRST('', and the
%% program's value another with no word --, and `L'ab'' as the character L and `'ab''
ccl_odd_lit_toks(Ts) :- ( member(tok(other, C, _), Ts) ; member(h(tok(other, C, _), _), Ts) ), memberchk(C, [34, 39, 0'L, 0'u, 0'U]), !.
ccl_native_lexer :- ccl_global('$ccl_lexer', native, _).
%% the native lexer's language: `cpp', or C's by the identifier's characters (0.221, ccl_id_level/1): `c23', `c' (C11 and C17)
%% or `c99'
ccl_lex_lang(Lg) :- nb_getval('$ccl_lang', L), ( L == cpp -> Lg = cpp ; ccl_id_level(Lv), ( Lv == xid -> Lg = c23 ; Lv == c11 -> Lg = c ; Lg = c99 ) ).

ccl_line_of(Codes, Rest, Line) :-
    append(Consumed, Rest, Codes), !,
    ccl_count_newlines(Consumed, 0, N), Line is N + 1.
ccl_count_newlines([], N, N).
ccl_count_newlines([C|Cs], N0, N) :- ( C =:= 10 -> N1 is N0 + 1 ; N1 = N0 ), ccl_count_newlines(Cs, N1, N).

ccl_lex(L0, Ts) --> ccl_layout(L0, L1), ccl_lex_(L1, Ts).
ccl_lex_(L0, [T|Ts]) --> ccl_pp_token(L0, L1, T), !, ccl_layout(L1, L2), ccl_lex_(L2, Ts).
ccl_lex_(_, []) --> [].
%% ... marked: Sp 1 where layout came before the token (ccl_layout_ahead//1 looks, ccl_layout//2 takes it)
ccl_lex_marked(L0, Ts) --> ccl_layout(L0, L1), ccl_lex_m(L1, 1, Ts).
ccl_lex_m(L0, Sp, [X|Ts]) --> ccl_lex_point(S0), ccl_pp_token(L0, L1, T0), ccl_lex_point(S1), !, { ccl_ucn_mark(T0, S0, S1, T), ccl_sp_mark(Sp, T, X) },
    ccl_layout_ahead(Sp1), ccl_layout(L1, L2), ccl_lex_m(L2, Sp1, Ts).
ccl_lex_m(_, _, []) --> [].
%% A NAME WRITTEN WITH A UNIVERSAL CHARACTER NAME (0.228), marked with its spelling, h(tok(id, N, L), ['$ucn'(Spelling)]):
%% `#x' spells it so ([cpp.stringize]/2: the spelling of the preprocessing token), as clang does -- `S(caf\u00e9)' is
%% "caf\u00e9", whose value is the string café --, and the macros, the reader and -E take the token, the name its character
ccl_ucn_mark(tok(id, N, L), S0, S1, h(tok(id, N, L), ['$ucn'(A)])) :- ccl_consumed(S0, S1, A), sub_atom(A, _, 1, _, '\\'), !.
ccl_ucn_mark(T, _, _, T).
%% ... and the mark of the white space before, the hide set's head
ccl_sp_mark(1, h(T, M), h(T, ['$sp'|M])) :- !.
ccl_sp_mark(1, T, h(T, ['$sp'])) :- !.
ccl_sp_mark(_, T, T).
ccl_lex_point(S, S, S).
%% a token, and in the preprocessor's mode a character that begins none, a token of its own, tok(other, Code, L) (C17
%% 6.4/1's last kind; 0.210): `@', `\`', a stray `\' or quote -- `#x' spells it, and the user's file refuses it where it
%% reaches the reader (ccl_pp_top/3); the lexers stopped there, and a header's line lost its rest
%% ... A LITERAL THAT THE READER'S TOKENS DO NOT TAKE IS ONE TOKEN TO ITS CLOSING QUOTE ALL THE SAME (1.6.196; clang's lexer asks
%% nothing of a literal's characters, its CharLiteralParser and StringLiteralParser do where the token is used): `''', `L'ab'',
%% `u8'ab'', `'\u12'', `"\x"' -- tok(lit, Spelling, L), whose words and errors pp_lit_words/2 says
ccl_pp_token(L, L, tok(lit, A, L), S0, S) :- S0 = [C|_], ( C =:= 39 ; C =:= 34 ; C =:= 0'L ; C =:= 0'u ; C =:= 0'U ), nb_getval('$ccl_hash', punct), ccl_odd_lit(S0, S), !, ccl_consumed(S0, S, A).
ccl_pp_token(L0, L1, T, S0, S) :- ccl_token(L0, L1, T0, S0, S), !, ( nb_getval('$ccl_hash', punct), ccl_pp_spelled(T0, S0, S, T1) -> T = T1 ; T = T0 ).
%% ... A LITERAL THAT NO QUOTE ENDS IS ONE TOKEN TO THE LINE'S END (1.6.196; clang's `missing terminating ' character', C17 6.4/3): the
%% quote was a token of one character and the line's rest was read on, so that `DROP(');' was a whole invocation
ccl_pp_token(L, L, tok(other, A, L), S0, S) :- S0 = [C|_], ( C =:= 39 ; C =:= 34 ), nb_getval('$ccl_hash', punct), !, ccl_line_rest(S0, S), ccl_consumed(S0, S, A).
ccl_pp_token(L, L, tok(other, C, L)) --> { nb_getval('$ccl_hash', punct) }, ccl_other_char(C).
%% A TOKEN SPELLED AS WRITTEN in the preprocessor's mode (0.211), as a number is: a literal, tok(lit, Spelling, L) -- its
%% escapes, a raw string's delimiters, a multi-character constant's characters --, a digraph, tok(dg, Spelling, L), and
%% C++'s alternative token, tok(alt, Spelling, L); the spelling the codes it took, an atom. `#x' spells them so
%% ([cpp.stringize]/2: "the spelling of the preprocessing token"), and pp_norm/2 gives the reader its token at the end
ccl_pp_spelled(tok(K, _, L), S0, S, tok(lit, A, L)) :- ( memberchk(K, [str, wstr, u16str, u32str, u8str, chr, wchr, u16chr, u32chr, u8chr]) ; S0 = [39|_] ), !, ccl_consumed(S0, S, A).
ccl_pp_spelled(tok(p, P, L), S0, S, tok(K, A, L)) :- S0 = [C|_], ( C =:= 0'< ; C =:= 0': ; C =:= 0'% ; ccl_alpha(C) ), memberchk(P, ['[', ']', '{', '}', '#', '##', '&&', '&=', '&', '|', '~', '!', '!=', '||', '|=', '^', '^=']), !,
    ( ccl_alpha(C) -> K = alt ; K = dg ), ccl_consumed(S0, S, A).
%% ... past ASCII the whole character, its code point (0.221): read in bytes, its UTF-8 sequence decoded, as the native lexer
%% takes it
ccl_other_char(C) --> [B], { B >= 192, B < 248, \+ ccl_text_chars }, ccl_utf8_tail(B, C), !.
ccl_other_char(C) --> [C].
ccl_consumed(S0, S, A) :- length(S0, N0), length(S, N), K is N0 - N, length(Cs, K), append(Cs, _, S0), !, atom_codes(A, Cs).
ccl_odd_lit(S0, S) :- ccl_odd_prefix(S0, P, [Q|S1]), ( Q =:= 39 ; Q =:= 34 ), !, ccl_odd_body(S1, Q, B, S),
    (   Q =:= 34 -> append(B, [34], B1), \+ phrase(ccl_str_body(str, _), B1, [])
    ;   B == [] -> true
    ;   P == [] -> \+ phrase(ccl_chr_items([_|_]), B, [])
    ;   \+ phrase(ccl_wchr_body(_), B, []) ).
ccl_odd_prefix([0'L|R], [0'L], R) :- !.
ccl_odd_prefix([0'U|R], [0'U], R) :- !.
ccl_odd_prefix([0'u, 0'8|R], [0'u, 0'8], R) :- !, ( R = [34|_] -> true ; ccl_lang(cpp) -> true ; ccl_id_level(xid) ).   % C's u8'c' is C23's (6.4.4.5)
ccl_odd_prefix([0'u|R], [0'u], R) :- !.
ccl_odd_prefix(R, [], R).
ccl_line_rest(S, S) :- ( S == [] ; S = [10|_] ), !.
ccl_line_rest([_|S0], S) :- ccl_line_rest(S0, S).
ccl_odd_body([Q|S], Q, [], S) :- !.
ccl_odd_body([C|_], _, _, _) :- C =:= 10, !, fail.
ccl_odd_body([92, C|R], Q, [92, C|B], S) :- !, ccl_odd_body(R, Q, B, S).
ccl_odd_body([C|R], Q, [C|B], S) :- ccl_odd_body(R, Q, B, S).
ccl_layout_ahead(Sp, S, S) :- ( S = [C|R], ( C =:= 10 -> true ; ccl_blank(C) -> true ; C >= 128, ccl_wide_space(S, _) -> true ; C =:= 0'/, R = [D|_], ( D =:= 0'/ ; D =:= 0'* ) ) -> Sp = 1 ; Sp = 0 ).

%% layout: blanks, newlines (counted), and both kinds of comment
ccl_layout(L0, L) --> [C], { C =:= 10 }, !, { L1 is L0 + 1 }, ccl_layout(L1, L).
ccl_layout(L0, L) --> [C], { ccl_blank(C) }, !, ccl_layout(L0, L).
ccl_layout(L0, L, S0, S) :- S0 = [C|_], C >= 128, ccl_wide_space(S0, S1), !, ccl_layout(L0, L, S1, S).   % THE WHITE SPACE PAST ASCII (0.221), as clang reads it
ccl_layout(L0, L) --> [0'/, 0'/], !, ccl_to_eol, ccl_layout(L0, L).
ccl_layout(L0, L) --> [0'/, 0'*], !, ccl_block_comment(L0, L1), ccl_layout(L1, L).
ccl_layout(L, L) --> [].
ccl_blank(C) :- ( C =:= 32 ; C =:= 9 ; C =:= 13 ; C =:= 12 ; C =:= 11 ).
%% THE WHITE SPACE PAST ASCII (0.221; clang's, in both languages at every level, with its warning `treating Unicode character as
%% whitespace'): U+0085, U+00A0, U+1680, U+180E, U+2000 to U+200A, U+2028, U+2029, U+202F, U+205F and U+3000
%% (library/ccl_xid.pl's `ws'), each one blank -- read in characters one code, in bytes its UTF-8 sequence. They were
%% letters: `int a<U+00A0>b;' read the one name, where clang reads two
ccl_wide_space([C|S], S) :- ccl_text_chars, !, C >= 128, ccl_xid_ready, ccl_xid_in(ws, C).
ccl_wide_space([B|S0], S) :- B >= 192, B < 248, phrase(ccl_utf8_tail(B, C), S0, S), ccl_xid_ready, ccl_xid_in(ws, C).
ccl_to_eol --> [C], { C =\= 10 }, !, ccl_to_eol.
ccl_to_eol --> [].
ccl_block_comment(L, L) --> [0'*, 0'/], !.
ccl_block_comment(L0, L) --> [C], !, { ( C =:= 10 -> L1 is L0 + 1 ; L1 = L0 ) }, ccl_block_comment(L1, L).
ccl_block_comment(L, L) --> [].                    % an unterminated comment ends the file

%% a token, and the line after it
%% 35 is #, 34 is ", 39 is ', 92 is \ -- numbers, because 0'" and 0'' read badly
ccl_token(L, L, tok(p, '##', L))     --> [37, 58, 37, 58], { nb_getval('$ccl_hash', punct) }, !.   % THE DIGRAPHS `%:%:' AND `%:' ARE `##' AND `#' (C 6.4.6/3, [lex.digraph]; 0.201), in both modes
ccl_token(L, L, tok(p, '#', L))      --> [37, 58], { nb_getval('$ccl_hash', punct) }, !.
ccl_token(L0, L, tok(pp, Text, L0)) --> [37, 58], !, ccl_pp_line(L0, L, Cs), { atom_codes(Text, [35|Cs]) }.
ccl_token(L, L, tok(p, '##', L))     --> [35, 35], { nb_getval('$ccl_hash', punct) }, !.      % inside a macro body (the preprocessor's mode): the operators
ccl_token(L, L, tok(p, '#', L))      --> [35], { nb_getval('$ccl_hash', punct) }, !.
ccl_token(L0, L, tok(cocolog, Text, L0)) --> [35], ccl_pp_line(L0, L1, Cs), { ccl_trim(Cs, T), atom_codes(cocolog, T) }, !,   % #cocolog ... #end: the lines between, raw
    ccl_cocolog_body(L1, L, Body), { atom_codes(Text, Body) }.
ccl_token(L0, L, tok(pp, Text, L0)) --> [35], !, ccl_pp_line(L0, L, Cs), { atom_codes(Text, [35|Cs]) }.
%% the PREFIXED literals (C11 [lex.string], C++11): u8"..." is a byte string as "..." is (char8_t and char are one byte
%% here), L"..." a wide one (wstr: wchar_t), u"..." u16str (char16_t), U"..." u32str (char32_t) -- the body is read as a
%% plain string's, UTF-8 bytes, which the lowering DECODES into the wide elements; the chars alike (wchr, u16chr, u32chr)
%% a RAW string (C++11 [lex.string]/1; C++ only, 0.115): R"d(...)d" after the prefix u8, L, u or U, the kinds a plain
%% string's prefix gives; the body is the codes as they stand, no escape read, up to `)', the delimiter d, `"'; a
%% newline in it is counted. Why: libc++ 18's <format> writes `_LIBCPP_STATICALLY_WIDEN(_CharT, R"(\')")' in its
%% escaped-string writer, and the read of <format> stopped there at C++23 (std::print). The native lexer agrees
%% (ccl_lx_raw_start, ccl_lx_raw).
%% u8"..." AND u8'c' ARE KINDS OF THEIR OWN (0.196), u8str and u8chr: C23's are char8_t's (unsigned char), C++20's
%% char8_t's, C++17's and C17's plain char's -- the parser gives each its level's type (ccl_string_node/3,
%% ccl_u8chr_node/2); they were str and
%% chr, so `decltype(u8'a')' was char at C++20 and `sizeof(u8'a')' 4 at C23. A PREFIXED CHARACTER LITERAL holds ONE
%% character, a UTF-8 sequence its code point (`L'é'' 233; ccl_wchr_body//1): the native lexer read one byte and refused
%% the literal. A PLAIN ONE of several bytes is a MULTI-CHARACTER constant ([lex.ccon]/2, C 6.4.4.4/10), an `int' whose
%% value is its bytes in order, the last four kept (`'ab'' 24930; ccl_chr_token/3), which neither lexer read.
ccl_token(L0, L, tok(K, S, L0))     --> { ccl_lang(cpp) }, ccl_raw_prefix(K), [0'R, 34], ccl_raw_delim(D), [0'(], !, ccl_raw_body(D, S, L0, L).
ccl_token(L, L, tok(K, S, L))       --> ccl_lit_prefix(_, K), [34], !, ccl_str_body(K, S).
ccl_token(L, L, tok(K, C, L))       --> ccl_lit_prefix(_, WK), [39], !, { ccl_wchr_kind(WK, K) }, ccl_wchr_body(C), [39].
ccl_token(L, L, tok(str, S, L))     --> [34], !, ccl_str_body(str, S).
ccl_token(L, L, T)                  --> [39], !, ccl_chr_items(Is), [39], { ccl_chr_token(Is, L, T) }.
ccl_token(L, L, tok(num, Cs, L))    --> [D], { ccl_digit(D), nb_getval('$ccl_hash', punct) }, !, ccl_pp_number(Ds), { Cs = [D|Ds] }.   % the preprocessor's mode: a number as spelled, suffix and all, for `##'
ccl_token(L, L, tok(num, Cs, L))    --> [0'., D], { ccl_digit(D), nb_getval('$ccl_hash', punct) }, !, ccl_pp_number(Ds), { Cs = [0'., D|Ds] }.   % `.5': a pp-number starts with a dot too (0.108)
ccl_token(L, L, T)                  --> ccl_number(L, T), !.
ccl_token(L, L, T)                  --> ccl_word(L, T), !.
ccl_token(L, L, tok(p, P, L))       --> ccl_punct(P).

%% the body of a #cocolog block: every line up to the `#end' line (or the end
%% of the file), as it stands -- Prolog, not C, so no continuation, no comment
ccl_cocolog_body(L0, L, Body) --> ccl_line_codes(Cs, NL), { ( NL == yes -> L1 is L0 + 1 ; L1 = L0 ) }, ccl_cocolog_rest(Cs, NL, L1, L, Body).
ccl_cocolog_rest(Cs, _, L, L, []) --> { ccl_trim(Cs, T), atom_codes('#end', T) }, !.
ccl_cocolog_rest(Cs, no, L, L, Cs) --> !.                                  % the file ended inside the block
ccl_cocolog_rest(Cs, yes, L0, L, Body) --> ccl_cocolog_body(L0, L, Rest), { append(Cs, [10|Rest], Body) }.
ccl_line_codes([], yes) --> [10], !.
ccl_line_codes([C|Cs], NL) --> [C], !, ccl_line_codes(Cs, NL).
ccl_line_codes([], no) --> [].
ccl_trim(Cs, T) :- ccl_drop_ws(Cs, Cs1), reverse(Cs1, R), ccl_drop_ws(R, R1), reverse(R1, T).
ccl_drop_ws([C|Cs], T) :- ( C =:= 32 ; C =:= 9 ; C =:= 13 ), !, ccl_drop_ws(Cs, T).
ccl_drop_ws(Cs, Cs).

%% a preprocessor line runs to the end of the line, a backslash continuing it
ccl_pp_line(L0, L, [])     --> [C], { C =:= 10 }, !, { L is L0 + 1 }.
ccl_pp_line(L0, L, Cs)     --> [92, C], { C =:= 10 }, !, { L1 is L0 + 1 }, ccl_pp_line(L1, L, Cs).
ccl_pp_line(L0, L, [C|Cs]) --> [C], !, ccl_pp_line(L0, L, Cs).
ccl_pp_line(L, L, [])      --> [].

ccl_lit_prefix(_, u8str) --> [0'u, 0'8], !.
ccl_lit_prefix(_, wstr) --> [0'L], !.
ccl_lit_prefix(_, u16str) --> [0'u], !.
ccl_lit_prefix(_, u32str) --> [0'U].
ccl_wchr_kind(wstr, wchr).  ccl_wchr_kind(u16str, u16chr).  ccl_wchr_kind(u32str, u32chr).  ccl_wchr_kind(u8str, u8chr).
ccl_raw_prefix(u8str) --> [0'u, 0'8].
ccl_raw_prefix(wstr) --> [0'L].
ccl_raw_prefix(u16str) --> [0'u].
ccl_raw_prefix(u32str) --> [0'U].
ccl_raw_prefix(str) --> [].
ccl_raw_delim([C|Cs]) --> [C], { C > 32, C =\= 0'(, C =\= 0'), C =\= 92 }, !, ccl_raw_delim(Cs).
ccl_raw_delim([]) --> [].
ccl_raw_body(D, [], L, L) --> [0')], ccl_raw_codes(D), [34], !.
ccl_raw_body(D, Cs, L0, L) --> [C], { C >= 128 }, !, { ccl_text_bytes(C, Cs, Cs1) }, ccl_raw_body(D, Cs1, L0, L).
ccl_raw_body(D, [C|Cs], L0, L) --> [C], { ( C =:= 10 -> L1 is L0 + 1 ; L1 = L0 ) }, ccl_raw_body(D, Cs, L1, L).
ccl_raw_codes([]) --> [].
ccl_raw_codes([C|Cs]) --> [C], ccl_raw_codes(Cs).
ccl_str_body(_, [])     --> [34], !.
ccl_str_body(K, Cs)     --> [92], !, ccl_escape_codes(K, Cs, Cs1), ccl_str_body(K, Cs1).
ccl_str_body(K, Cs)     --> [C], { C >= 128 }, !, { ccl_text_bytes(C, Cs, Cs1) }, ccl_str_body(K, Cs1).
ccl_str_body(K, [C|Cs]) --> [C], ccl_str_body(K, Cs).
%% A LITERAL'S BODY IS ITS UTF-8 BYTES, as the native lexer hands them back (0.196): read in characters (cocolog 2's default
%% units) a character past ASCII is one code, its bytes put in its place (ccl_text_bytes/3); read in bytes it is a byte
ccl_text_bytes(C, Cs, T) :- ccl_text_chars, !, ccl_utf8(C, Cs, T).
ccl_text_bytes(C, [C|T], T).
ccl_text_chars :- current_prolog_flag(text_units, characters).
%% a prefixed character literal: one character, an escape's value or its code point
ccl_wchr_body(C) --> [92], !, ccl_escape_chr(C).
ccl_wchr_body(C) --> [B], { B >= 192, B < 248, \+ ccl_text_chars }, !, ccl_utf8_tail(B, C).   % read in bytes, a UTF-8 sequence is one code point
ccl_wchr_body(C) --> [C], { C =\= 39 }.
ccl_utf8_tail(B, C) --> { ( B < 224 -> N = 1, V0 is B - 192 ; B < 240 -> N = 2, V0 is B - 224 ; N = 3, V0 is B - 240 ) }, ccl_utf8_cont(N, V0, C).
ccl_utf8_cont(0, V, V) --> !.
ccl_utf8_cont(N, V0, V) --> [B], { B >= 128, B < 192, V1 is V0 * 64 + B - 128, N1 is N - 1 }, ccl_utf8_cont(N1, V1, V).
%% a plain character literal: its items, `u(U)' a universal character name, `b(C)' another escape's value, `r(C)' a code as
%% it stands; one item a `chr' of its value as before, a character past ASCII its UTF-8 bytes, and two bytes or more an
%% `int', the multi-character constant (the value's bytes in order, modulo 2^32, read as a signed int)
ccl_chr_items([I|Is]) --> ccl_chr_item(I), !, ccl_chr_items(Is).
ccl_chr_items([]) --> [].
ccl_chr_item(u(U)) --> [92], ccl_ucn(U), !.
ccl_chr_item(b(C)) --> [92], !, ccl_escape(C).
ccl_chr_item(r(C)) --> [C], { C =\= 39, C =\= 10 }.
ccl_chr_token([u(U)], L, tok(chr, U, L)) :- U < 128, !.   % past ASCII a universal character name is its UTF-8 bytes, gcc's multi-character constant
ccl_chr_token([b(C)], L, tok(chr, C, L)) :- !.
ccl_chr_token([r(C)], L, tok(chr, C, L)) :- ( C < 128 ; \+ ccl_text_chars ), !.
ccl_chr_token(Is, L, tok(int, V, L)) :- Is \== [], ccl_chr_bytes(Is, Bs), Bs = [_, _|_], ccl_multichar(Bs, 0, V).
ccl_chr_bytes([], []).
ccl_chr_bytes([u(U)|Is], Bs) :- !, ccl_utf8(U, Bs, Bs1), ccl_chr_bytes(Is, Bs1).
ccl_chr_bytes([b(C)|Is], [B|Bs]) :- !, B is C /\ 255, ccl_chr_bytes(Is, Bs).
ccl_chr_bytes([r(C)|Is], Bs) :- ccl_text_bytes(C, Bs, Bs1), ccl_chr_bytes(Is, Bs1).
ccl_multichar([], V0, V) :- ( V0 >= 2147483648 -> V is V0 - 4294967296 ; V = V0 ).
ccl_multichar([B|Bs], V0, V) :- V1 is (V0 * 256 + B) mod 4294967296, ccl_multichar(Bs, V1, V).
%% an escape in a string: a universal character name is its code point in UTF-8, the rest one byte
ccl_escape_codes(_, Cs, Cs1) --> ccl_ucn(U), !, { ccl_utf8(U, Cs, Cs1) }.
%% A WIDE STRING'S ESCAPE PAST 127 IS ITS VALUE'S UTF-8 (1.6.182; C 6.4.5/5, [lex.string]/10: an escape's value is one element):
%% the body is UTF-8 that the lowering decodes (ir_utf8_decode/2), and the native lexer put the escape's low eight bits --
%% `L"\x1234"[0]' was 0x34, `U"\x10ffff"[0]' 0xff, `L"\777"[0]' 0xff --, this reader the bare value, which the decoder took
%% with the bytes after it. A narrow string's escape is a byte, its low eight bits, as the native lexer has it: a value past
%% them is clang's error (pp_lit_range/5)
ccl_escape_codes(K, Cs, Cs1) --> ccl_escape(C), { ( C >= 128, memberchk(K, [wstr, u16str, u32str]) -> ccl_utf8(C, Cs, Cs1) ; B is C /\ 255, Cs = [B|Cs1] ) }.
ccl_escape_chr(C) --> ccl_ucn(C), !.
ccl_escape_chr(C) --> ccl_escape(C).
%% \uXXXX, \UXXXXXXXX, and C++23's \u{...}: the code point (the native lexer agrees)
ccl_ucn(U) --> [C], { C =:= 0'u ; C =:= 0'U }, ( [123], !, ccl_hex_digits(Ds), { Ds \== [] }, [125] ; { ( C =:= 0'u -> N = 4 ; N = 8 ) }, ccl_hex_n(N, Ds) ), { ccl_hex_value(Ds, 0, U) }.
%% `\N{NAME}' (C++23 [lex.charset], C23 6.4.3; 0.103): the code point whose Unicode NAME that is -- exact match, as the
%% standards have it -- the families named by their code point's hex digits (CJK UNIFIED IDEOGRAPH-4E00 and kin)
%% computed within the runs the table lists, every other name looked up in library/ccl_uninames.pl, the Name property
%% of Unicode 14.0.0 loaded on the first `\N{' a process meets (ccl_uninames_ready). The native lexer agrees over the
%% same facts, spelled into module/ccl_uninames.h by module/build.sh; a name that is nobody's is a lexical error in
%% both (ccl_escape refuses `N{', so the escape never falls to the plain `N'), as clang refuses it. An abbreviation
%% (`\N{NUL}') is not read, as clang reads none (RULES.md, the lexers).
ccl_ucn(U) --> [0'N, 123], !, ccl_uname_chars(Cs), { Cs \== [] }, [125], { ccl_uname_value(Cs, U) }.
ccl_uname_chars([C|Cs]) --> [C], { C =\= 125, C =\= 34, C =\= 39, C =\= 92, C >= 32 }, !, ccl_uname_chars(Cs).
ccl_uname_chars([]) --> [].
ccl_uname_value(Cs, U) :- ccl_uninames_ready, ccl_uname_range(P, Lo, Hi), atom_codes(P, Ps), append(Ps, Hs, Cs), Hs \== [], ccl_upper_hex(Hs), ccl_hex_value(Hs, 0, U), U >= Lo, U =< Hi, !.
ccl_uname_value(Cs, U) :- atom_codes(A, Cs), ccl_uninames_ready, ccl_uname(A, U), !.
ccl_upper_hex([]).
ccl_upper_hex([D|Ds]) :- ( D >= 0'0, D =< 0'9 ; D >= 0'A, D =< 0'F ), ccl_upper_hex(Ds).
ccl_uninames_ready :- once(nb_current('$ccl_uninames', yes)), !.
ccl_uninames_ready :- ccl_library_dirs(Ds), member(D, Ds), atomic_list_concat([D, '/ccl_uninames.pl'], P), exists_file(P), !, ensure_loaded(P), nb_setval('$ccl_uninames', yes).
ccl_hex_n(0, []) --> !.
ccl_hex_n(N, [D|Ds]) --> [D], { ccl_hexdigit(D), N1 is N - 1 }, ccl_hex_n(N1, Ds).
ccl_escape(10) --> [0'n], !.     ccl_escape(9)  --> [0't], !.     ccl_escape(13) --> [0'r], !.
ccl_escape(7)  --> [0'a], !.     ccl_escape(8)  --> [0'b], !.     ccl_escape(12) --> [0'f], !.
ccl_escape(11) --> [0'v], !.     ccl_escape(27) --> [0'e], !.
ccl_escape(_)  --> [0'N, 123], !, { fail }.                                                                                          % `\N{' that named nothing: a lexical error, never the letter N (0.103)
ccl_escape(C)  --> [0'x], !, ( [123], !, ccl_hex_digits(Ds), { Ds \== [] }, [125] ; ccl_hex_digits(Ds), { Ds \== [] } ), { ccl_hex_value(Ds, 0, C) }.   % \xHH, C++23's \x{...}
ccl_escape(C)  --> [0'o, 123], !, ccl_octal_upto(99, Ds), { Ds \== [] }, [125], { ccl_octal_value(Ds, 0, C) }.                       % C++23's \o{...}
ccl_escape(C)  --> [D], { D >= 0'0, D =< 0'7 }, !, ccl_octal_upto(2, Ds), { ccl_octal_value([D|Ds], 0, C) }.                         % \0, \NNN: up to three octal digits
ccl_escape(C)  --> [C].
ccl_octal_upto(0, []) --> !.
ccl_octal_upto(N, [D|Ds]) --> [D], { D >= 0'0, D =< 0'7 }, !, { N1 is N - 1 }, ccl_octal_upto(N1, Ds).
ccl_octal_upto(_, []) --> [].
%% A NAME'S BYTES (0.196): an atom is kept as its UTF-8, and a symbol, the Itanium mangler's lengths and a name made a
%% string -- `__func__', a type's name -- are its bytes, whatever units the run counts in (string_bytes/3, cocolog 2.0.0)
ccl_atom_bytes(A, Bs) :- string_bytes(A, Bs, utf8).
ccl_byte_length(A, N) :- string_bytes(A, Bs, utf8), length(Bs, N).
ccl_utf8(U, [U|T], T) :- U < 128, !.
ccl_utf8(U, [A, B|T], T) :- U < 2048, !, A is 192 + U // 64, B is 128 + U mod 64.
ccl_utf8(U, [A, B, C|T], T) :- U < 65536, !, A is 224 + U // 4096, B is 128 + (U // 64) mod 64, C is 128 + U mod 64.
ccl_utf8(U, [A, B, C, D|T], T) :- U < 2097152, !, A is 240 + U // 262144, B is 128 + (U // 4096) mod 64, C is 128 + (U // 64) mod 64, D is 128 + U mod 64.
%% ... a value past 2^21 as seven bytes (1.6.182), the lead 254 and six continuations -- a wide string's escape, `L"\x7fffffff"', as
%% the native lexer's ccl_lx_put_ext writes it
ccl_utf8(U, [254|T0], T) :- ccl_utf8_ext(6, U, T0, T).
ccl_utf8_ext(0, _, T, T) :- !.
ccl_utf8_ext(N, U, [B|T0], T) :- N1 is N - 1, B is 128 + ((U >> (6 * N1)) /\ 63), ccl_utf8_ext(N1, U, T0, T).

%% A HEX FLOAT (C99 6.4.4.2, 0.108): `0x1.8p1', `0x.8p-2', `0x1p3' -- the binary exponent is required, the value the
%% hex mantissa times two to it; the native lexer spells it for strtod, and k84 compares the two. A long double one keeps
%% that spelling as its text (0.154; ccl_hex_text/6): `0x1.8p1', `0x.8p-2', the digit separators dropped
ccl_number(L, tok(K, F, L)) --> [0'0, X], { X =:= 0'x ; X =:= 0'X }, ccl_hex_digits(Ds), ccl_hex_frac(Dot, Fs), [P], { P =:= 0'p ; P =:= 0'P }, { ( Ds \== [] ; Fs \== [] ) }, !,
    ccl_sign(S), ccl_digits(Es), { Es \== [] }, ccl_float_suffix(K0), ccl_udl_suffix(K0, Sfx),
    {   Sfx \== none -> K = floatudl, ccl_hex_text(Ds, Dot, Fs, S, Es, T), atom_codes(A, T), F = fs(A, Sfx)
    ;   K = K0,
        (   ccl_text_kind(K) -> ccl_hex_text(Ds, Dot, Fs, S, Es, T), atom_codes(F, T)
        ;   append(Ds, Fs, Ms), ccl_hex_fvalue(Ms, 0.0, M), number_codes(E0, Es), ( S == [0'-] -> E1 is -E0 ; E1 = E0 ), length(Fs, NF), E is E1 - 4 * NF, ccl_hex_scale(M, E, F) ) }.
ccl_number(L, T) --> [0'0, X], { X =:= 0'x ; X =:= 0'X }, !, ccl_hex_digits(Ds), { Ds \== [] }, ccl_hex_whole, { ccl_hex_int(Ds, N) }, ccl_int_end(x, N, L, T).   % `0x1.8;', a hex float with no exponent, is no number (1.6.196)
ccl_number(L, T) --> [0'0, X], { X =:= 0'b ; X =:= 0'B }, !, ccl_bin_digits(Ds), { Ds \== [], ccl_bin_int(Ds, N) }, ccl_int_end(x, N, L, T).   % C23 and C++14: 0b1011
ccl_number(L, T) --> ccl_digits(Is), { Is \== [] }, ccl_number_rest(Is, L, T).
ccl_number(L, tok(K, F, L)) --> [0'., D], { ccl_digit(D) }, !, ccl_digits(Ds), ccl_exponent(Es), ccl_float_suffix(K0), ccl_udl_suffix(K0, Sfx),   % `.5f': no integer part (0.108)
    { ( Sfx \== none -> K = floatudl, append([0'., D|Ds], Es, T), atom_codes(A, T), F = fs(A, Sfx)
      ; K = K0, ( ccl_text_kind(K) -> append([0'., D|Ds], Es, T), atom_codes(F, T) ; append([0'0, 0'., D|Ds], Es, B), number_codes(F, B) ) ) }.   % a decimal one keeps its text as the native lexer spells it, `.5' (0.129), and so does a long double one (0.154)
ccl_hex_frac(yes, Fs) --> [0'.], !, ccl_hex_digits(Fs).
ccl_hex_frac(no, []) --> [].
ccl_hex_text(Ds, Dot, Fs, S, Es, [0'0, 0'x|T]) :- append(S, Es, Ex), ( Dot == yes -> append([0'.|Fs], [0'p|Ex], After) ; After = [0'p|Ex] ), append(Ds, After, T).
ccl_hex_fvalue([], M, M).
ccl_hex_fvalue([D|Ds], M0, M) :- ccl_hex_value([D], 0, V), M1 is M0 * 16.0 + V, ccl_hex_fvalue(Ds, M1, M).
%% M x 2^E, M the hex digits' value, as strtod makes it: past the largest double an infinity (0.158; cocolog 2.2.0 raises
%% at a float result that is one, float_overflow, where it answered 1.0Inf)
ccl_hex_scale(M, _, F) :- M =:= 0.0, !, F = M.
ccl_hex_scale(M, E, F) :- catch(F is M * 2.0 ** E, error(evaluation_error(float_overflow), _), ccl_float_infinity(F)).
ccl_number_rest(Is, L, tok(K, F, L)) --> [0'.], ccl_digits(Fs), ccl_exponent(Es), !, ccl_float_suffix(K0), ccl_udl_suffix(K0, Sfx),
    { ( Fs == [] -> Fs1 = [0'0] ; Fs1 = Fs ), append(Is, [0'.|Fs1], A), append(A, Es, B), ccl_float_tok(K0, Sfx, B, K, F) }.
ccl_number_rest(Is, L, tok(K, F, L)) --> ccl_exponent(Es), { Es \== [] }, !, ccl_float_suffix(K0), ccl_udl_suffix(K0, Sfx),
    { append(Is, [0'., 0'0|Es], B), ccl_float_tok(K0, Sfx, B, K, F) }.
ccl_number_rest([0'0|Os], L, T) --> { Os \== [], ccl_octal_digits(Os) }, !, { ccl_octal_int(Os, N) }, ccl_int_end(x, N, L, T).
ccl_number_rest(Is, L, T) --> { ccl_int_value(Is, N) }, ccl_int_end(dec, N, L, T).
%% A USER-DEFINED FLOATING LITERAL (C++ only, 0.160; [lex.ext]): a literal with no suffix of its own and an identifier right
%% after it is ONE token, `tok(floatudl, fs(Text, Suffix), L)', the text a long double's is (ccl_text_kind), so the literal
%% operator takes the long double of the text -- `0.1_v' was the double nearest 0.1 widened, 0.100000000000000005551, where
%% clang++ hands 0.100000000000000000001, and `1e999_v' an infinity; the native lexer agrees (ccl_lx_emit_float), k84 compares
ccl_udl_suffix(float, Sfx) --> { ccl_lang(cpp) }, [C], { ccl_alpha(C) }, !, ccl_alnums(Cs), { atom_codes(Sfx, [C|Cs]) }.
ccl_udl_suffix(_, none) --> [].
ccl_float_tok(_, Sfx, B, floatudl, fs(A, Sfx)) :- Sfx \== none, !, atom_codes(A, B).
ccl_float_tok(K, _, B, K, F) :- ccl_float_value(K, B, F).
%% A DECIMAL FLOATING LITERAL'S VALUE IS ITS TEXT (C23 6.4.4.2; 0.129): `0.1dd' is exactly one tenth, which no double holds, so the
%% token carries the digits as the lexers spell them for strtod (`0.1', `1.0e5', the digit separators dropped) and the lowering
%% encodes them (ir_dec_encode). A LONG DOUBLE LITERAL'S VALUE IS ITS TEXT TOO (0.154), `floatl' and GNU's imaginary `imagl':
%% no double holds `LDBL_MAX', `LDBL_MIN' or the 64 bits of an x87's `0.1L', and the lowering rounds the text once to the
%% long double's own format (ir_ld_value/2)
ccl_float_value(K, B, F) :- ( ccl_text_kind(K) -> atom_codes(F, B) ; number_codes(F, B) ).
ccl_dec_kind(dec32). ccl_dec_kind(dec64). ccl_dec_kind(dec128).
ccl_text_kind(K) :- ccl_dec_kind(K), !.
ccl_text_kind(floatl).
ccl_text_kind(imagl).
ccl_text_kind(floatq).
%% THE IMAGINARY LITERAL (GNU's, which clang and gcc both read; 0.101): `2.0i', `1.5if', `3i', `1.0fi', `j' for `i' --
%% `tok(imag, F, L)' a `_Complex double' constant, `tok(imagf, F, L)' a `_Complex float' one, the value the float
%% imaginary part; AN INTEGER'S, `3i', IS `tok(imagi, N, L)', a `_Complex int' constant (GNU's, 0.103), and its
%% suffix names the kind as a plain integer's does: `2ui' `tok(imagui, ...)' a `_Complex unsigned', `3li' `imagli' a
%% `_Complex long', `4uli' `imaguli' a `_Complex unsigned long', `3lli' `imaglli' a `_Complex long long' and `4ulli' `imagulli'
%% a `_Complex unsigned long long' (0.179; ccl_imag_kind; a _BitInt suffix keeps the int kinds); in BOTH lexers, k84 comparing
ccl_int_tok(K, N, L, tok(IK, N, L)) --> ccl_imag_mark, !, { ccl_imag_kind(K, IK) }.
ccl_int_tok(K, N, L, tok(K, N, L)) --> [].
%% THE END OF AN INTEGER LITERAL (0.179; [lex.ext]/1): in C++ a tail that is no integer suffix is the literal's ud-suffix -- `3us' is
%% the literal 3 and the suffix `us', where the suffix `u' ran on into it and the suffix `s' was left (seconds: `nanoseconds(1us)'
%% was 10^9), `0x10us', `017us' and `3il' alike -- and so is the exact `i', C++14's <complex> literal (the desugaring makes GNU's
%% imaginary literal where no literal operator `i' is visible, cpp_udl_imag): nothing of the tail is read, and the identifier
%% after the number is its suffix (ccl_udl//2). The native lexer agrees (ccl_lx_int_suffix), and k84 compares them
%% A HEX, OCTAL OR BINARY LITERAL WITH NO SUFFIX IS AN UNSIGNED INT WHERE IT PASSES AN INT AND AN UNSIGNED INT HOLDS IT
%% (C 6.4.4.1/5, [lex.icon]/3; 0.201): its type is the first of int, unsigned int, long, unsigned long ... that holds it,
%% where a decimal one's is the first of int, long and long long -- `0x80000000' and `0xFFFFFFFF' are `tok(uint, N, L)' (the
%% kind a `u' gives), a decimal `2500000000' stays `int(N)', which the inference types as the long it is. They were ints:
%% `~0x80000000' folded to -2147483649, `f(0xFFFFFFFF)' called `f(int)' over `f(unsigned)'. The native lexer agrees
%% (ccl_lx_emit_int), k84 compares them; in `#if', where an int is an intmax_t, such a literal is signed (pp_normalize/2)
ccl_int_end(_, N, L, tok(int, N, L)) --> ccl_udl_int_ahead, !.
ccl_int_end(B, N, L, T) --> ccl_int_suffix(K0), { ccl_int_based(B, K0, N, K) }, ccl_int_tok(K, N, L, T).
ccl_int_based(x, int, N, uint) :- integer(N), N > 2147483647, N =< 4294967295, !.
ccl_int_based(_, K, _, K).
ccl_udl_int_ahead(S, S) :- ccl_lang(cpp), once(ccl_int_suffix(_, S, S1)), ( ccl_imag_mark(S1, S2) -> true ; S2 = S1 ),
    ( S2 = [C|_], ccl_alnum(C) -> true ; S = [0'i|S2] ).
ccl_imag_kind(int, imagi).   ccl_imag_kind(uint, imagui).   ccl_imag_kind(long, imagli).   ccl_imag_kind(ulong, imaguli).
ccl_imag_kind(bitint, imagi).   ccl_imag_kind(ubitint, imagui).   ccl_imag_kind(llong, imaglli).   ccl_imag_kind(ullong, imagulli).
%% A LITERAL PAST 2^60 IS `big(Atom)' (0.94): cocolog's integers are 61-bit (the finding), so `9223372036854775807LL' read
%% as -1 -- and libc++ bounds a string read by `numeric_limits<streamsize>::max()', which then never looped. The atom is
%% the value's decimal digits for a decimal literal, `0x' and its lowercase hex digits (no leading zeros) for a hex, binary
%% or octal one; nothing folds it (ccl_const_eval fails), its type is the first of long and unsigned long that holds it,
%% and the lowering spells it into the IR as it is (`u0x...' for the hex form). The native lexer (ccl_lx_big) agrees digit
%% for digit; the preprocessor's number finish (pp_norm) takes the same door. A value past 2^64 is nobody's.
ccl_int_value(Is, N) :- ( ccl_big_decimal(Is) -> atom_codes(A, Is), N = big(A) ; number_codes(N, Is) ).
ccl_big_decimal(Is) :- length(Is, L), ( L > 19 -> true ; L =:= 19, atom_codes('1152921504606846975', M), Is @> M ).
ccl_hex_int(Ds, N) :- ccl_strip_zeros(Ds, Ds1), length(Ds1, L), ( L >= 16 -> ccl_lower_hex(Ds1, Ls), atom_codes(A, [0'0, 0'x|Ls]), N = big(A) ; ccl_hex_value(Ds, 0, N) ).
ccl_bin_int(Ds, N) :- ccl_strip_zeros(Ds, Ds1), length(Ds1, L), ( L >= 61 -> ccl_bits_hex(Ds1, Hs), atom_codes(A, [0'0, 0'x|Hs]), N = big(A) ; ccl_bin_value(Ds, 0, N) ).
ccl_octal_int(Os, N) :- ccl_strip_zeros(Os, Os1), length(Os1, L), ( L >= 21 -> ccl_octal_bits(Os1, Bs), ccl_strip_zeros(Bs, Bs1), ccl_bits_hex(Bs1, Hs), atom_codes(A, [0'0, 0'x|Hs]), N = big(A) ; ccl_octal_value(Os, 0, N) ).
ccl_strip_zeros([0'0|Ds], R) :- Ds \== [], !, ccl_strip_zeros(Ds, R).
ccl_strip_zeros(Ds, Ds).
ccl_lower_hex([], []).
ccl_lower_hex([D|Ds], [E|Es]) :- ( D >= 0'A, D =< 0'F -> E is D + 32 ; E = D ), ccl_lower_hex(Ds, Es).
ccl_octal_bits([], []).
ccl_octal_bits([D|Ds], [A, B, C|Bs]) :- V is D - 0'0, A is 0'0 + V // 4, B is 0'0 + (V // 2) mod 2, C is 0'0 + V mod 2, ccl_octal_bits(Ds, Bs).
ccl_bits_hex(Bs, Hs) :- length(Bs, L), P is (4 - L mod 4) mod 4, length(Pad, P), ccl_fill_zero(Pad), append(Pad, Bs, Bs1), ccl_bits_hex_(Bs1, Hs).
ccl_fill_zero([]).
ccl_fill_zero([0'0|T]) :- ccl_fill_zero(T).
ccl_bits_hex_([], []).
ccl_bits_hex_([A, B, C, D|Bs], [H|Hs]) :- V is (A - 0'0) * 8 + (B - 0'0) * 4 + (C - 0'0) * 2 + (D - 0'0), ( V < 10 -> H is 0'0 + V ; H is 0'a + V - 10 ), ccl_bits_hex_(Bs, Hs).
ccl_digits([D|Ds]) --> [D], { ccl_digit(D) }, !, ccl_digits(Ds).
ccl_digits([D|Ds]) --> [39, D], { ccl_digit(D) }, !, ccl_digits(Ds).       % the DIGIT SEPARATOR (C++14, C23): 1'000'000, only between digits -- 39 is the apostrophe, which cocolog reads badly as 0''
ccl_digits([]) --> [].
ccl_hex_digits([D|Ds]) --> [D], { ccl_hexdigit(D) }, !, ccl_hex_digits(Ds).
ccl_hex_digits([D|Ds]) --> [39, D], { ccl_hexdigit(D) }, !, ccl_hex_digits(Ds).
ccl_hex_digits([]) --> [].
ccl_bin_digits([D|Ds]) --> [D], { ccl_bindigit(D) }, !, ccl_bin_digits(Ds).
ccl_bin_digits([D|Ds]) --> [39, D], { ccl_bindigit(D) }, !, ccl_bin_digits(Ds).
ccl_bin_digits([]) --> [].
%% ... a hex integer's digits end at no `.' and no `p' (1.6.196), as the native lexer has it: the text stands as it is
ccl_hex_whole(Cs, Cs) :- ( Cs = [C|_] -> C =\= 0'., C =\= 0'p, C =\= 0'P ; true ).
ccl_exponent([0'e|Es]) --> [E], { E =:= 0'e ; E =:= 0'E }, !, ccl_sign(S), ccl_digits(Ds), { Ds \== [], append(S, Ds, Es) }.
ccl_exponent([]) --> [].
ccl_sign([0'-]) --> [0'-], !.
ccl_sign([0'+]) --> [0'+], !.
ccl_sign([]) --> [].
%% the suffix names the kind: u -> uint, l -> long, ll -> llong, with a u ulong and ullong, none -> int (the native lexer
%% agrees, ccl_lx_int_suffix). `3ll' IS A LONG LONG (0.179, C 6.4.4.1/5): it was a long, one type with it under LP64 but
%% another to typeid, _Generic, an overload and a template
ccl_int_suffix(K) --> ccl_int_suffix_(no, no, no, U, Lg, W), { ccl_int_kind(U, Lg, W, K) }.
ccl_int_suffix_(_, L0, W0, U, Lg, W) --> [C], { C =:= 0'u ; C =:= 0'U }, !, ccl_int_suffix_(yes, L0, W0, U, Lg, W).
ccl_int_suffix_(U0, L0, W0, U, Lg, W) --> [C], { C =:= 0'l ; C =:= 0'L }, !, { ccl_int_l_count(L0, L1) }, ccl_int_suffix_(U0, L1, W0, U, Lg, W).
ccl_int_suffix_(U0, L0, W0, U, Lg, W) --> [C], { C =:= 0'z ; C =:= 0'Z }, !, { ccl_int_l_count(L0, L1) }, ccl_int_suffix_(U0, L1, W0, U, Lg, W).   % C++23's z: size_t, a long under LP64
ccl_int_suffix_(U0, L0, _, U, Lg, W) --> [A, B], { ( A =:= 0'w ; A =:= 0'W ), ( B =:= 0'b ; B =:= 0'B ) }, !, ccl_int_suffix_(U0, L0, yes, U, Lg, W).   % C23's wb: a _BitInt literal, of the width its value needs
ccl_int_suffix_(U, L, W, U, L, W) --> [].
ccl_int_kind(U, _, yes, K) :- !, ( U == yes -> K = ubitint ; K = bitint ).
ccl_int_kind(no, no, no, int).
ccl_int_kind(yes, no, no, uint).
ccl_int_kind(no, yes, no, long).
ccl_int_kind(yes, yes, no, ulong).
ccl_int_kind(no, ll, no, llong).
ccl_int_kind(yes, ll, no, ullong).
ccl_int_l_count(no, yes).   ccl_int_l_count(yes, ll).   ccl_int_l_count(ll, ll).
%% THE SUFFIX NAMES THE TYPE (C 6.4.4.2, 0.108): a plain `f' is a float (`floatf'), an `l' a long double (`floatl'), none
%% a double (`float', the kind's old name); C++23's f16, f32, f64, f128 and bf16 ([lex.fcon]) stay the double they were --
%% the native lexer agrees (ccl_lx_float_suffix), and k84 compares them
ccl_float_suffix(float) --> ccl_imag_udl_ahead, !.   % C++ (0.179): `2.0i', `1.5if', `1.0il' are a ud-suffix, as an integer's `i' is (ccl_int_end//4)
ccl_float_suffix(K) --> ccl_imag_mark, !, ( ccl_float_suffix_f(_), !, { K = imagf } ; [C], { C =:= 0'l ; C =:= 0'L }, !, { K = imagl } ; { K = imag } ).   % `1.0if', `1.0il' (a `_Complex long double', 0.112), `1.0i'
ccl_float_suffix(K) --> ccl_float_suffix_f(P), !, ( ccl_imag_mark, !, { K = imagf } ; { P == plain -> K = floatf ; K = float } ).   % `1.0f', `1.0fi'
ccl_float_suffix(K) --> [C], { C =:= 0'l ; C =:= 0'L }, !, ( ccl_imag_mark, !, { K = imagl } ; { K = floatl } ).
ccl_float_suffix(floatq) --> [C], { C =:= 0'q ; C =:= 0'Q }, !.   % GNU's `1.5Q' (1.6.96): a __float128, its text kept as a long double's; the native lexer agrees   % `1.0l', `1.0li' (a `_Complex long double', 0.112, as clang has it)
ccl_float_suffix(K) --> [D, C], { ccl_dec_suffix(D, C, K) }, !.   % C23's `df', `dd', `dl' and `DF', `DD', `DL' (0.129): _Decimal32, _Decimal64, _Decimal128
ccl_float_suffix(float) --> [].
ccl_imag_udl_ahead(S, S) :- ccl_lang(cpp), S = [0'i|T], ( T = [C|T1], ( C =:= 0'f ; C =:= 0'l ) -> R = T1 ; R = T ), \+ ( R = [C2|_], ccl_alnum(C2) ).
ccl_dec_suffix(0'd, 0'f, dec32).  ccl_dec_suffix(0'd, 0'd, dec64).  ccl_dec_suffix(0'd, 0'l, dec128).
ccl_dec_suffix(0'D, 0'F, dec32).  ccl_dec_suffix(0'D, 0'D, dec64).  ccl_dec_suffix(0'D, 0'L, dec128).
ccl_float_suffix_f(P) --> [C], { C =:= 0'f ; C =:= 0'F }, !, ccl_digits(Ds), { Ds == [] -> P = plain ; P = width }.
ccl_float_suffix_f(width) --> [B, F], { ( B =:= 0'b ; B =:= 0'B ), ( F =:= 0'f ; F =:= 0'F ) }, !, ccl_plain_digits.
ccl_imag_mark --> [C], { C =:= 0'i ; C =:= 0'I ; C =:= 0'j ; C =:= 0'J }.
ccl_plain_digits --> [D], { ccl_digit(D) }, !, ccl_plain_digits.
ccl_plain_digits --> [].
ccl_digit(D) :- D >= 0'0, D =< 0'9.
ccl_hexdigit(D) :- ( ccl_digit(D) ; D >= 0'a, D =< 0'f ; D >= 0'A, D =< 0'F ).
ccl_hex_value([], N, N).
ccl_hex_value([D|Ds], N0, N) :- ( ccl_digit(D) -> V is D - 0'0 ; D >= 0'a -> V is D - 0'a + 10 ; V is D - 0'A + 10 ), N1 is N0 * 16 + V, ccl_hex_value(Ds, N1, N).
ccl_octal_digits([]).
ccl_octal_digits([D|Ds]) :- D >= 0'0, D =< 0'7, ccl_octal_digits(Ds).
ccl_bindigit(D) :- D >= 0'0, D =< 0'1.
ccl_bin_value([], N, N).
ccl_bin_value([D|Ds], N0, N) :- N1 is N0 * 2 + D - 0'0, ccl_bin_value(Ds, N1, N).
ccl_octal_value([], N, N).
ccl_octal_value([D|Ds], N0, N) :- N1 is N0 * 8 + D - 0'0, ccl_octal_value(Ds, N1, N).

%% AN IDENTIFIER'S CHARACTERS (C23 6.4.2.1, C++23 [lex.name]; 0.196): a letter, `_', a digit after the first, a character past
%% ASCII and a universal character name past ASCII, `caf\u00e9' the identifier `café'. They were ASCII alone, and `int café =
%% 3;' was a lexical error, as clang reads it in C17 and C++17 too. The native lexer agrees (ccl_lx_alpha, ccl_lx_word). ... A
%% CHARACTER PAST ASCII BY THE LANGUAGE AND ITS LEVEL (0.221, ccl_id_cp/2): one that may begin an identifier first, one that
%% may follow after; every character past ASCII was a letter, one that no level takes included
ccl_word(L, T) --> ccl_id_first(Cs, Cs1), ccl_id_more(Cs1), { atom_codes(A, Cs), ( ccl_keyword(A) -> T = tok(kw, A, L) ; ccl_lang(cpp), ccl_alt_token(A, P) -> T = tok(p, P, L) ; T = tok(id, A, L) ) }.
%% C++'S ALTERNATIVE TOKENS ARE PUNCTUATORS ([lex.digraph]/2, [lex.key]/2; 0.201): in every respect but their spelling
%% `and' is `&&', `not' `!' ... -- names in C, where <iso646.h> defines them as macros. They were names in C++ too, and
%% `bool t = a and not b;' was a syntax error. The native lexer agrees (ccl_lx_alt).
ccl_alt_token(and, '&&'). ccl_alt_token(and_eq, '&='). ccl_alt_token(bitand, '&'). ccl_alt_token(bitor, '|').
ccl_alt_token(compl, '~'). ccl_alt_token(not, '!'). ccl_alt_token(not_eq, '!='). ccl_alt_token(or, '||').
ccl_alt_token(or_eq, '|='). ccl_alt_token(xor, '^'). ccl_alt_token(xor_eq, '^=').
ccl_id_first([C|T], T) --> [C], { C < 128, ccl_alpha(C) }, !.
ccl_id_first(Cs, T) --> ccl_id_wide(first, Cs, T), !.
ccl_id_first(Cs, T) --> [92], ccl_ucn(U), { U >= 128, ccl_id_cp(first, U), ccl_ucn_codes(U, Cs, T) }.
ccl_id_more(Cs) --> [C], { C < 128, ccl_alnum(C) }, !, { Cs = [C|Cs1] }, ccl_id_more(Cs1).
ccl_id_more(Cs) --> ccl_id_wide(more, Cs, Cs1), !, ccl_id_more(Cs1).
ccl_id_more(Cs) --> [92], ccl_ucn(U), { U >= 128, ccl_id_cp(more, U) }, !, { ccl_ucn_codes(U, Cs, Cs1) }, ccl_id_more(Cs1).
ccl_id_more([]) --> [].
%% a character past ASCII as it stands: read in characters one code, read in bytes its UTF-8 sequence, decoded to be asked
ccl_id_wide(Pos, [C|T], T) --> { ccl_text_chars }, !, [C], { C >= 128, ccl_id_cp(Pos, C) }.
ccl_id_wide(Pos, [B|Bs], T) --> [B], { B >= 192, B < 248 }, ccl_utf8_seq(B, U, Bs, T), { ccl_id_cp(Pos, U) }.
ccl_utf8_seq(B, U, Bs, T) --> { ( B < 224 -> N = 1, V0 is B - 192 ; B < 240 -> N = 2, V0 is B - 224 ; N = 3, V0 is B - 240 ) }, ccl_utf8_conts(N, V0, U, Bs, T).
ccl_utf8_conts(0, V, V, T, T) --> !.
ccl_utf8_conts(N, V0, V, [B|Bs], T) --> [B], { B >= 128, B < 192, V1 is V0 * 64 + B - 128, N1 is N - 1 }, ccl_utf8_conts(N1, V1, V, Bs, T).
%% AN IDENTIFIER'S CHARACTER PAST ASCII BY THE LANGUAGE AND ITS LEVEL (0.221; C23 6.4.2.1 and [lex.name]: UAX #31's XID_Start
%% first and XID_Continue after, at C23 and at every C++ level; C11 Annex D in C11 and C17, D.2's not first; C99 Annex D in C99,
%% its digits not first; library/ccl_xid.pl, as clang 18 and 21 take each character, probed one by one): `int a\u20acb;' is
%% C17's name and C23's error, `int \u00b7x;' C17's name and C++'s error, `x\u0301' C11's name and C99's error. The rest of
%% the lexer's words -- a number's suffix, a pp-number -- keep every character past ASCII
ccl_id_cp(Pos, C) :- ccl_xid_ready, ccl_id_level(Lv), ccl_id_cp(Lv, Pos, C).
ccl_id_cp(xid, first, C) :- ccl_xid_in(xs, C).
ccl_id_cp(xid, more, C) :- ccl_xid_in(xc, C).
ccl_id_cp(c11, first, C) :- ccl_xid_in(c11, C), \+ ccl_xid_in(c11n, C).
ccl_id_cp(c11, more, C) :- ccl_xid_in(c11, C).
ccl_id_cp(c99, first, C) :- ccl_xid_in(c99, C), \+ ccl_xid_in(c99n, C).
ccl_id_cp(c99, more, C) :- ccl_xid_in(c99, C).
ccl_id_level(Lv) :- ( ccl_lang(cpp) -> Lv = xid ; ccl_c_at_least(23) -> Lv = xid ; ccl_c_at_least(11) -> Lv = c11 ; Lv = c99 ).
ccl_xid_in(Set, C) :- ccl_xid(Set, Lo, Hi), ( Lo > C -> !, fail ; C =< Hi ), !.
ccl_xid_ready :- once(nb_current('$ccl_xid', yes)), !.
ccl_xid_ready :- ccl_library_dirs(Ds), member(D, Ds), atomic_list_concat([D, '/ccl_xid.pl'], P), exists_file(P), !, ensure_loaded(P), nb_setval('$ccl_xid', yes).
ccl_ucn_codes(U, [U|T], T) :- ccl_text_chars, !.   % read in characters the code point, in bytes its UTF-8 bytes: the native lexer's atom either way
ccl_ucn_codes(U, Cs, T) :- ccl_utf8(U, Cs, T).
ccl_alnums([C|Cs]) --> [C], { ccl_alnum(C) }, !, ccl_alnums(Cs).
ccl_alnums([]) --> [].
%% a pp-number: digits, letters, dots, and a sign after an exponent letter
ccl_pp_number([E, S|Cs]) --> [E, S], { ( E =:= 0'e ; E =:= 0'E ; E =:= 0'p ; E =:= 0'P ), ( S =:= 0'+ ; S =:= 0'- ) }, !, ccl_pp_number(Cs).
ccl_pp_number([C|Cs]) --> [C], { ( ccl_alnum(C) ; C =:= 0'. ) }, !, ccl_pp_number(Cs).
ccl_pp_number([39, C|Cs]) --> [39, C], { ccl_alnum(C) }, !, ccl_pp_number(Cs).   % C23's digit separator is part of a pp-number, or the preprocessor reads `1'000' as a character literal
ccl_pp_number([]) --> [].
ccl_alpha(C) :- ( C >= 0'a, C =< 0'z ; C >= 0'A, C =< 0'Z ; C =:= 0'_ ; C >= 128 ; C =:= 0'$ ).   % `$' a letter (0.210), as clang and gcc have it
ccl_alnum(C) :- ( ccl_alpha(C) ; ccl_digit(C) ).

ccl_keyword(K) :- ccl_c_keyword(K), !.
ccl_keyword(K) :- ccl_lang(cpp), ccl_cpp_keyword(K).
ccl_c_keyword(K) :- memberchk(K, [auto, break, case, char, const, continue, default, do, double, else,
    enum, extern, float, for, goto, if, inline, int, long, register, restrict, return, short,
    signed, sizeof, static, struct, switch, typedef, union, unsigned, void, volatile, while,
    '_Bool', '_Complex', '_Noreturn', '_Atomic', '_Static_assert', '_Thread_local', '_Float16']).
%% ---- C++ (M5, cicilang++): the mode -------------------------------------------
%% '$ccl_lang' is c or cpp: from the file's extension (ccl_read_file: .cpp .cc
%% .cxx .C .hpp .hh .hxx) or forced by the driver (cicilang++ reads everything as
%% C++). Every C++ rule below is guarded by ccl_cpp, so a .c reads as it did.
%% `override' and `final' stay identifiers, contextual as in C++.
ccl_lang(L) :- nb_getval('$ccl_lang', L).
ccl_std_at_least(N) :- ccl_std(S), S >= N.                                          % the language level asked (-std=c++NN; 17 without)
%% C's OWN level (-std=c23; C17 without), which is not C++'s: the numbers 17 and 23 are both languages'
ccl_c_std(S) :- ( nb_current('$ccl_c_std', S0) -> S = S0 ; S = 17 ).
%% THE C LEVEL IS COMPARED BY THE YEAR IT NAMES (0.221): -std=c99 is 99, C11 11, C17 17 and C23 23, and `S >= 23' took 99 for
%% C23 -- -std=c99 defined `__STDC_VERSION__' as 202311L, where clang defines 199901L, and read C23's forms (`typeof' and
%% `typeof_unqual' keywords in the ISO mode, an enumeration's fixed type, `u8' character constants of type unsigned char)
ccl_c_at_least(L) :- ccl_c_std(S), ccl_c_year(S, Y), ccl_c_year(L, YL), Y >= YL.
ccl_c_year(S, Y) :- ( S >= 80 -> Y is 1900 + S ; Y is 2000 + S ).
ccl_c23_ :- ccl_lang(c), ccl_c_at_least(23).
ccl_c23 --> { ccl_c23_ }.
ccl_c_or_cpp --> { ( ccl_c23_ -> true ; ccl_lang(cpp) ) }.                          % a form C23 took from C++: read in C++ at every level, in C from C23
ccl_cpp --> { ccl_lang(cpp) }.
ccl_cpp_keyword(K) :- memberchk(K, [bool, class, namespace, template, typename, this, new, delete, operator, using,
    public, private, protected, virtual, friend, true, false, nullptr, try, catch, throw, static_cast, dynamic_cast,
    reinterpret_cast, const_cast, explicit, mutable, constexpr, noexcept, decltype, typeid, wchar_t, char16_t, char32_t,
    thread_local, alignas, alignof, static_assert,
    concept, requires, co_await, co_yield, co_return, consteval, constinit, char8_t]).                % C++20

%% punctuators, longest first
%% THE DIGRAPHS `<:' `:>' `<%' `%>' ARE `[' `]' `{' `}' (C 6.4.6/3, [lex.digraph]/1; 0.201), but in C++ `<::' whose next
%% character is no `:' and no `>' is `<' then `::' ([lex.pptoken]/3.2: `std::vector<::std::string>'); they were `<' and `:'
%% ... in both lexers, and `int a<:2:>;' was a syntax error. The native lexer agrees (ccl_lx_dg).
ccl_punct(P) --> "<:", ccl_dg_lt, !, { P = '[' }.
ccl_punct(P) --> ":>", !, { P = ']' }.
ccl_punct(P) --> "<%", !, { P = '{' }.
ccl_punct(P) --> "%>", !, { P = '}' }.
ccl_punct(P) --> "...", !, { P = '...' }.
ccl_punct(P) --> ">>=", !, { P = '>>=' }.
ccl_punct(P) --> ":=", !, { P = ':=' }.
ccl_punct(P) --> "<=>", !, { P = '<=>' }.                                      % C++20's three-way comparison
ccl_punct(P) --> "<<=", !, { P = '<<=' }.
ccl_punct(P) --> "::", { ccl_lang(cpp) }, !, { P = '::' }.      % C++'s scope, never in C
ccl_punct(P) --> ccl_two_char(P), !.
ccl_punct(P) --> [C], { ccl_one_char(C, P) }.
ccl_dg_lt(S, S) :- \+ ( ccl_lang(cpp), S = [0':|R], \+ ( R = [C|_], ( C =:= 0': ; C =:= 0'> ) ) ).   % `<:' is the digraph unless C++'s `<::' rule takes the `<' alone
ccl_two_char('->') --> "->".     ccl_two_char('++') --> "++".     ccl_two_char('--') --> "--".
ccl_two_char('<<') --> "<<".     ccl_two_char('>>') --> ">>".     ccl_two_char('<=') --> "<=".
ccl_two_char('>=') --> ">=".     ccl_two_char('==') --> "==".     ccl_two_char('!=') --> "!=".
ccl_two_char('&&') --> "&&".     ccl_two_char('||') --> "||".     ccl_two_char('*=') --> "*=".
ccl_two_char('/=') --> "/=".     ccl_two_char('%=') --> "%=".     ccl_two_char('+=') --> "+=".
ccl_two_char('-=') --> "-=".     ccl_two_char('&=') --> "&=".     ccl_two_char('^=') --> "^=".
ccl_two_char('|=') --> "|=".
ccl_one_char(0'[, '[').  ccl_one_char(0'], ']').  ccl_one_char(0'(, '(').  ccl_one_char(0'), ')').
ccl_one_char(0'{, '{').  ccl_one_char(0'}, '}').  ccl_one_char(0'., '.').  ccl_one_char(0'&, '&').
ccl_one_char(0'*, '*').  ccl_one_char(0'+, '+').  ccl_one_char(0'-, '-').  ccl_one_char(0'~, '~').
ccl_one_char(0'!, '!').  ccl_one_char(0'/, '/').  ccl_one_char(0'%, '%').  ccl_one_char(0'<, '<').
ccl_one_char(0'>, '>').  ccl_one_char(0'^, '^').  ccl_one_char(0'|, '|').  ccl_one_char(0'?, '?').
ccl_one_char(0':, ':').  ccl_one_char(0';, ';').  ccl_one_char(0'=, '=').  ccl_one_char(0',, ',').

%% ---- the parser: a DCG over tokens -----------------------------------------

ccl_unit(TokensR, unit(Items), Rest) :-
    ( nb_current('$ccl_reading',[]),nb_current('$ccl_lang',cpp) -> ccl_alike_pass(TokensR, Tokens) ; Tokens = TokensR ),   % a form that the language says by another is that one (library(ccl_alike))
    ccl_ensure_globals, ccl_unit_start(Env), nb_setval('$ccl_far', 0), nb_setval('$ccl_expansions', []),
    ( nb_current('$ccl_gnu_folds', GOuter) -> true ; GOuter = [] ), nb_setval('$ccl_gnu_folds', []),   % a read inside another's keeps the outer's notes (1.6.183)
    ( ccl_global('$ccl_lib_unit', yes, no) -> true ; ccl_standard_macros ), ccl_unit_scope,   % a library header's read has no global macros (ccl_lib_unit, 0.99)
    ( ccl_weak_pass(Tokens, Tokens0, Ws) -> true ), nb_setval('$ccl_weak_names', Ws), ccl_pack_pass(Tokens0, Tokens1p), ccl_dst_pass(Tokens1p, DOuter, Tokens1), ccl_ctext_now(Q0), ccl_cdep_scan(Tokens1), phrase(ccl_externals(Env, Items0), Tokens1, Rest), nb_setval('$ccl_dst', DOuter), ccl_unhole_items(Q0, Items0, Items1a), ccl_weak_orphans(Items1a, Items1),   % GCC's #pragma pack, its marks put after the keys (1.6.82)
    ccl_unit_tail(Items1, Items), nb_setval('$ccl_gnu_folds', GOuter).
%% a unit's notes after its items: the bounds that fold and are no constant expression (1.6.183, ccl_fold_notes/2), and the macros' expansions
ccl_unit_tail(Items1, Items) :-
    ( nb_current('$ccl_gnu_folds', Gs0) -> true ; Gs0 = [] ),
    ( Gs0 == [] -> Items1g = Items1 ; reverse(Gs0, Gs1), ccl_comma_once(Gs1, [], Gs), append(Items1, ['$gnu_folds'(Gs)], Items1g) ),
    ccl_expansions_tail(Items1g, Items).
ccl_expansions_tail(Items0, Items) :- nb_getval('$ccl_expansions', Es0), ( Es0 == [] -> Items = Items0 ; reverse(Es0, Es), append(Items0, ['$expansions'(Es)], Items) ).
%% GCC'S `#pragma pack' (1.6.82; GCC's manual, Structure-Layout Pragmas): the state that the pragmas leave, a cap of 1, 2, 4, 8
%% or 16 or none, with its stack of `push' and `pop', is put after the key of each struct, union or class that a brace or a
%% name and a brace follows as the attribute `__ccl_pack__(N)', which the layout's note takes (ccl_layout_scan/1) and the
%% struct's marker `pack(N)' keeps: each member's alignment is its own or N, the lesser (ccl_member_align/4). `#pragma
%% pack(1)' was dropped, a struct of a char and an int eight bytes where clang lays five
ccl_pack_pass(Ts0, Ts) :- pp_cfg_cap(N), !, ccl_pack_walk(Ts0, N, [], Ts, _, _).   % a library header read under a cap (1.6.196)
ccl_pack_pass(Ts0, Ts) :- ( member(tok(K, V, _), Ts0), ( K == pragma, ( V = own(_, _) -> nb_current('$pp_packs', yes) ; true ) ; K == pp, atom(V), sub_atom(V, _, _, _, pack) ), ! -> ccl_pack_walk(Ts0, none, [], Ts, _, _) ; Ts = Ts0 ).   % a raw read's own header keeps the directive, `tok(pp, Text, L)'
ccl_pack_walk([], C, St, [], C, St).
ccl_pack_walk([tok(pragma, pack(As), _)|Ts0], Cur, St, Ts, C, S) :- !, ccl_pack_set(As, Cur, St, Cur1, St1), ccl_pack_walk(Ts0, Cur1, St1, Ts, C, S).
%% ... through the program's own header at its #include (1.6.196): its structs take the cap that stands there, at each inclusion the one
%% that stands at it, and the cap and the stack that it leaves are its includer's
ccl_pack_walk([tok(pragma, own(E, P), L)|Ts0], Cur, St, [tok(pragma, own(E, P), L)|Ts], C, S) :- !, ccl_stream_toks(E, K, Es0), ccl_pack_walk(Es0, Cur, St, Es, Cur1, St1), nb_setval(K, Es), ccl_pack_walk(Ts0, Cur1, St1, Ts, C, S).
ccl_pack_walk([tok(pp, Text, L)|Ts0], Cur, St, [tok(pp, Text, L)|Ts], C, S) :- ccl_pack_pp(Text, As), !, ccl_pack_set(As, Cur, St, Cur1, St1), ccl_pack_walk(Ts0, Cur1, St1, Ts, C, S).
ccl_pack_walk([tok(kw, K, L)|Ts0], Cur, St, [tok(kw, K, L)|Ts], C, S) :- integer(Cur), memberchk(K, [struct, union, class]), ccl_pack_defines(Ts0), !,
    ccl_pack_attr(Cur, L, As), append(As, Ts1, Ts), ccl_pack_walk(Ts0, Cur, St, Ts1, C, S).
ccl_pack_walk([T|Ts0], Cur, St, [T|Ts], C, S) :- ccl_pack_walk(Ts0, Cur, St, Ts, C, S).
ccl_pack_pp(Text, As) :- atom(Text), atom_codes(Text, [0'#|Cs1]), pp_ws(Cs1, Cs2), pp_word(Cs2, W, R), atom_codes(pragma, W), pp_ws(R, R1), pp_word(R1, W2, R2), atom_codes(pack, W2), pp_pack_args(R2, As).
ccl_pack_set([], _, St, none, St) :- !.
ccl_pack_set([N], _, St, N, St) :- integer(N), memberchk(N, [1, 2, 4, 8, 16]), !.
ccl_pack_set([push|R], Cur, St, Cur1, [Cur|St]) :- !, ( last(R, N), integer(N), memberchk(N, [1, 2, 4, 8, 16]) -> Cur1 = N ; Cur1 = Cur ).
ccl_pack_set([pop|_], _, [C|St], C, St) :- !.
ccl_pack_set([pop|_], _, [], none, []) :- !.
ccl_pack_set(_, Cur, St, Cur, St).
ccl_pack_defines([tok(id, A, _), tok(p, '(', _)|Ts]) :- memberchk(A, ['__attribute__', '__attribute']), !, ccl_attr_group(Ts, 0, R), ccl_pack_defines(R).   % an attribute after the key (1.6.196): `struct __attribute__((unused)) S {' under #pragma pack(1) kept its natural layout
ccl_pack_defines([tok(p, '{', _)|_]) :- !.
ccl_pack_defines([tok(id, _, _), tok(p, P, _)|_]) :- memberchk(P, ['{', ':']), !.
ccl_pack_defines([tok(id, _, _), tok(id, final, _)|_]).
%% THE STATE OF THE PRAGMAS THAT DECLARATIONS TAKE (1.6.196): `dst(Vs)', the pushes of `#pragma GCC visibility', the last first, each
%% `vis(K)', and `ms' under `#pragma ms_struct on'. The pass makes each such token the whole state after it, `tok(pragma, dst(Vs), L)', where an item of the file, of a
%% namespace's or of a linkage specification's braces begins; one inside an item -- a function's body, a class's -- goes after the
%% next `;' of the scope. The items' loop takes it into '$ccl_dst' (ccl_externals/4), which the declarators ask
%% (ccl_dst_gattrs/3). The program's own header's
%% tokens are walked where they stand (ccl_stream_toks/3); a library header's read starts from none
ccl_dst_pass(Ts0, Outer, Ts) :- ( nb_current('$ccl_dst', Outer) -> true ; Outer = dst([]) ), nb_setval('$ccl_dst', dst([])),
    ( ccl_dst_any(Ts0) -> ccl_dst_walk(Ts0, s(dst([]), [], start, [], no), Ts, _) ; Ts = Ts0 ).
ccl_dst_any(Ts) :- member(tok(K, V, _), Ts), ( K == pragma, ( V = own(_, _) -> nb_current('$pp_dsts', yes) ; ccl_dst_word(V) ) ; K == pp, ccl_dst_pp(V, _) ), !.
ccl_dst_word(V) :- compound(V), ( functor(V, F, 1), memberchk(F, [vis, dst, ms]) -> true ; V = ca(_, _) ).
ccl_dst_pp(Text, P) :- atom(Text), ( sub_atom(Text, _, _, _, visibility) -> true ; sub_atom(Text, _, _, _, ms_struct) ), atom_codes(Text, [0'#|Cs1]), pp_ws(Cs1, Cs2), pp_word(Cs2, W, R), atom_codes(pragma, W), pp_decl_pragma(R, P).
ccl_dst_next(dst(Vs), _, dst(Vs)) :- !.
ccl_dst_next(vis(push(K)), dst(Vs), dst([vis(K)|Vs])) :- !.
ccl_dst_next(ca(L, push(NS, As)), dst(Vs), dst([at(NS, L, As)|Vs])) :- !.   % clang's attribute pragma (1.6.196)
ccl_dst_next(ca(_, add(As)), dst(Vs0), dst(Vs)) :- !, ( append(Bs, [at(NS, L, As0)|Vs1], Vs0) -> append(As0, As, As1), append(Bs, [at(NS, L, As1)|Vs1], Vs) ; Vs = Vs0 ).
ccl_dst_next(ca(_, pop(NS)), dst(Vs0), dst(Vs)) :- !, ( append(Bs, [at(NS, _, _)|Vs1], Vs0) -> append(Bs, Vs1, Vs) ; Vs = Vs0 ).
ccl_dst_next(ms(K), dst(Vs0), dst(Vs)) :- !, findall(V, ( member(V, Vs0), V \== ms ), Vs1), ( K == on -> Vs = [ms|Vs1] ; Vs = Vs1 ).   % #pragma ms_struct on, off and reset
ccl_dst_next(vis(pop), dst(Vs0), dst(Vs)) :- ( select(vis(_), Vs0, Vs1) -> Vs = Vs1 ; Vs = Vs0 ).
%% ... the walk: the state, the braces open (ns for a namespace's or a linkage specification's, in for any other), the token
%% before (start where an item can begin), the item's first tokens, and whether a state waits for the item's end
ccl_dst_walk([], St, [], St).
ccl_dst_walk([tok(pragma, own(E, P), L)|Ts0], St0, [tok(pragma, own(E, P), L)|Ts], St) :- !, ccl_stream_toks(E, K, Es0), ccl_dst_walk(Es0, St0, Es, St1), nb_setval(K, Es), ccl_dst_walk(Ts0, St1, Ts, St).   % the program's own header's tokens
ccl_dst_walk([tok(K, V, L)|Ts0], s(S0, Bs, Pv, H, _), Ts, St) :- ( K == pragma, ccl_dst_word(V) -> P = V ; K == pp, ccl_dst_pp(V, P) ), !, ccl_dst_next(P, S0, S),
    (   Bs = [rec(RK)|_], \+ ( ccl_lang(cpp) ) -> ccl_refuse_line(L, ['this pragma cannot appear in ', RK, ' declaration'])
    ;   Pv == start, \+ ( member(B0, Bs), B0 \== ns ), \+ ccl_dst_goes_on(Ts0) -> Ts = [tok(pragma, S, L)|Ts1], ccl_dst_walk(Ts0, s(S, Bs, start, [], no), Ts1, St)
    ;   ccl_dst_walk(Ts0, s(S, Bs, Pv, H, yes), Ts, St) ).
ccl_dst_walk([T|Ts0], s(S, Bs, Pv, H, W), Ts, St) :- ( T = tok(K, V, L) -> true ; T = h(tok(K, V, L), _) -> true ; K = none, V = none, L = 0 ),
    (   K == p, V == '{' -> ( ccl_dst_open(H), \+ ( member(B0, Bs), B0 \== ns ) -> B = ns, Pv1 = start ; ( append(_, [kw-RK|_], H), memberchk(RK, [struct, union]) -> B = rec(RK) ; B = in ), Pv1 = in ), Ts = [T|Ts1], ccl_dst_walk(Ts0, s(S, [B|Bs], Pv1, [], W), Ts1, St)
    ;   K == p, V == '}' -> ( Bs = [_|Bs1] -> true ; Bs1 = [] ), Ts = [T|Ts1], ccl_dst_walk(Ts0, s(S, Bs1, start, [], W), Ts1, St)
    ;   K == p, V == ';', \+ ( member(B0, Bs), B0 \== ns ) -> ( W == yes -> Ts = [T, tok(pragma, S, L)|Ts1] ; Ts = [T|Ts1] ), ccl_dst_walk(Ts0, s(S, Bs, start, [], no), Ts1, St)
    ;   ( H = [_, _, _|_] -> H1 = H ; append(H, [K-V], H1) ), ( K == pp -> Pv1 = Pv, H2 = [] ; Pv1 = in, H2 = H1 ), Ts = [T|Ts1], ccl_dst_walk(Ts0, s(S, Bs, Pv1, H2, W), Ts1, St) ).
ccl_dst_open([kw-namespace|_]).
ccl_dst_open([kw-inline, kw-namespace|_]).
ccl_dst_open([kw-extern, str-_]).
%% a closing brace's declaration that goes on after it, `struct S { ... } x;'
ccl_dst_goes_on([tok(p, P, _)|_]) :- memberchk(P, [';', ',', '=', '*', '[']), !.
ccl_dst_goes_on([tok(id, _, _), tok(p, P, _)|_]) :- memberchk(P, [';', ',', '=', '[']).
%% ... THE ATTRIBUTES OF THE STATE THAT A DECLARATION TAKES (1.6.196): each whose rule names its kind -- a function, a class's
%% member function, a file's or a block's object, a record -- is read as the declaration's own list; one that a region ends with
%% no use of is clang's `unused attribute 'x' in '#pragma clang attribute push' region' ('$ccl_pa_used')
ccl_pa_apply(Kind) :- nb_current('$ccl_dst', dst(Vs)), Vs = [_|_], ccl_prog_text, !,
    findall(Ts, ( member(at(_, _, As), Vs), member(a(L, N, Ts, Rs), As), once(( member(r(R, S), Rs), ccl_pa_rule(R, S, Kind) )), ccl_pa_use(L-N) ), Tss), ccl_pa_scan(Tss).
ccl_pa_apply(_).
ccl_pa_scan([]).
ccl_pa_scan([Ts|Tss]) :- ccl_layout_scan(Ts), ccl_pa_scan(Tss).
ccl_pa_kind(T, K) :- ( nonvar(T), T = fn(_, _, _) -> ( catch(ccl_current_class(_), _, fail) -> K = member ; K = function ) ; ccl_in_block -> ( nb_current('$ccl_blocksto', static) -> K = slocal ; K = local ) ; K = global ).
ccl_pa_rule(function, none, K) :- memberchk(K, [function, member]).
ccl_pa_rule(function, is_member, member).
ccl_pa_rule(variable, S, global) :- memberchk(S, [none, is_global, not(is_parameter)]).
ccl_pa_rule(variable, S, slocal) :- memberchk(S, [none, is_global, not(is_parameter)]).
ccl_pa_rule(variable, S, local) :- memberchk(S, [none, is_local, not(is_parameter)]).
ccl_pa_rule(record, _, record).
ccl_pa_use(X) :- ( nb_current('$ccl_pa_used', Us) -> true ; Us = [] ), ( memberchk(X, Us) -> true ; nb_setval('$ccl_pa_used', [X|Us]) ).
ccl_pa_ended(dst(Vs), L) :- nb_current('$ccl_dst', dst(Vs0)), Vs0 \== [], ccl_prog_text, !, ( nb_current('$ccl_pa_used', Us) -> true ; Us = [] ),
    forall(( member(at(NS, PL, As), Vs0), \+ memberchk(at(NS, PL, _), Vs), member(a(AL, N, _, _), As), \+ memberchk(AL-N, Us) ),
        ( atomic_list_concat(['unused attribute \'', N, '\' in \'#pragma clang attribute push\' region'], W), ccl_say_note(AL, W, ' [-Wpragma-clang-attribute]', [n(L, '\'#pragma clang attribute push\' regions ends here')]) )).
ccl_pa_ended(_, _).
%% a file-scope declarator's visibility by the state where no attribute of its own says one
ccl_dst_gattrs(T, Gs0, Gs) :- nb_current('$ccl_dst', dst(Vs)), Vs = [_|_], \+ ccl_in_block, memberchk(vis(K), Vs), \+ memberchk(visibility(_), Gs0), nonvar(T), !, append(Gs0, [visibility(K)], Gs).
ccl_dst_gattrs(_, Gs, Gs).
%% GCC'S `#pragma weak NAME' (1.6.84; GCC's manual, Weak Pragmas, which clang reads): each such token taken out before the read,
%% its names the unit's, whose declarators the read marks weak (ccl_weak_take/3) -- before the name's declaration or after it, as
%% GCC has it: `extern_weak' where the unit does not define the name, `define weak' where it does. The pragma was dropped, and a
%% call of a weak declaration that nothing defines met the link
ccl_weak_pass(Ts0, Ts, Ns) :- ( ccl_weak_any(Ts0) -> ccl_weak_walk(Ts0, Ts, Ns), ccl_weak_lines(Ts0, Ws) ; Ts = Ts0, Ns = [], Ws = [] ), nb_setval('$ccl_weak_at', Ws),
    findall(N-Lp, ( member(w(N, _, Lp), Ws), ccl_weak_top(Ts0, N, Lp, 0) ), As), nb_setval('$ccl_weak_amb', As).
ccl_weak_any(Ts) :- member(tok(K, V, _), Ts), ( K == pragma, compound(V), ( functor(V, weak, _) ; V = own(E, _), nb_current('$pp_weaks', yes), ccl_stream_toks(E, _, Es), ccl_weak_any(Es) ) ; K == pp, ccl_weak_pp(V, _) ), !.   % ... or one of the program's own header (1.6.196)
ccl_weak_walk([], [], []).
ccl_weak_walk([tok(pp, Text, L)|Ts0], [tok(pp, Text, L)|Ts], Ns) :- ccl_weak_pp(Text, Wk), !, ( Wk = weak(N, Tg) -> Ns = [N=Tg|Ns1] ; Wk = weak(N), Ns = [N|Ns1] ), ccl_weak_walk(Ts0, Ts, Ns1).   % the program's own header, read raw (1.6.96)
ccl_weak_walk([tok(pragma, weak(N), _)|Ts0], Ts, [N|Ns]) :- !, ccl_weak_walk(Ts0, Ts, Ns).
ccl_weak_walk([tok(pragma, weak(N, Tg), _)|Ts0], Ts, [N=Tg|Ns]) :- !, ccl_weak_walk(Ts0, Ts, Ns).   % a weak alias of the target (1.6.88)
ccl_weak_walk([tok(pragma, own(E, P), L)|Ts0], [tok(pragma, own(E, P), L)|Ts], Ns) :- !, ccl_stream_toks(E, K, Es0), ccl_weak_walk(Es0, Es, N1), ( N1 == [] -> true ; nb_setval(K, Es) ), append(N1, Ns1, Ns), ccl_weak_walk(Ts0, Ts, Ns1).   % the own header's names are the unit's (1.6.196)
ccl_weak_walk([T|Ts0], [T|Ts], Ns) :- ccl_weak_walk(Ts0, Ts, Ns).
ccl_weak_take(N, T0, T) :- atom(N), nb_current('$ccl_weak_names', Ns), Ns \== [], ( memberchk(N=Tg, Ns) -> Gs = [weak, alias(Tg), pweak] ; memberchk(N, Ns) -> Gs = [weak] ), \+ ccl_gattr_of(T0, weak), !, ccl_add_gattrs(Gs, T0, T).
ccl_weak_take(_, T, T).
%% the pragma's text in a raw read, `#pragma weak N' or `#pragma weak N = T' (1.6.96), read by the preprocessor's words (pp_weak_words/2)
ccl_weak_pp(Text, Wk) :- atom(Text), sub_atom(Text, _, _, _, weak), atom_codes(Text, [0'#|Cs1]), pp_ws(Cs1, Cs2), pp_word(Cs2, W, R), atom_codes(pragma, W), pp_weak_words(R, Wk).
%% each alias's pragma at its line, w(Alias, Target, Line)
ccl_weak_lines([], []).
ccl_weak_lines([tok(pragma, weak(N, Tg), L)|Ts], [w(N, Tg, L)|Ws]) :- !, ccl_weak_lines(Ts, Ws).
ccl_weak_lines([tok(pp, Text, L)|Ts], [w(N, Tg, L)|Ws]) :- ccl_weak_pp(Text, weak(N, Tg)), !, ccl_weak_lines(Ts, Ws).
ccl_weak_lines([tok(pragma, own(E, _), L)|Ts], Ws) :- !, ccl_stream_toks(E, _, Es), ccl_weak_lines(Es, Ws0), findall(w(N, Tg, L), member(w(N, Tg, _), Ws0), Ws1), ccl_weak_lines(Ts, Ws2), append(Ws1, Ws2, Ws).   % ... an own header's at its #include's
ccl_weak_lines([_|Ts], Ws) :- ccl_weak_lines(Ts, Ws).
%% A WEAK ALIAS WHOSE NAME THE FILE'S SCOPE NAMES BEFORE ITS PRAGMA (1.6.98): clang 23 makes the alias a second declaration that
%% does not merge with the first, so that a use after the pragma that names the file's is ambiguous, `call to 'w1' is
%% ambiguous' and `reference to 'v1' is ambiguous' (ccl_use_note/3); a block's declaration, a parameter, a member and a name
%% after the pragma alone are none. The name is found among the tokens before the pragma's line, outside every brace, bracket
%% and parenthesis
ccl_weak_top([T|Ts], N, Lp, D) :- ( T = tok(K, V, L) -> true ; T = h(tok(K, V, L), _) -> true ; K = none, V = none, L = 0 ), ( integer(L), L >= Lp -> fail ; true ),
    ( K == id, V == N, D =:= 0 -> true ; ccl_weak_depth(K, V, D, D1), ccl_weak_top(Ts, N, Lp, D1) ).
ccl_weak_depth(p, V, D, D1) :- memberchk(V, ['(', '{', '[']), !, D1 is D + 1.
ccl_weak_depth(p, V, D, D1) :- memberchk(V, [')', '}', ']']), !, D1 is max(0, D - 1).
ccl_weak_depth(_, _, D, D).
%% AN ALIAS THAT THE UNIT DOES NOT DECLARE (1.6.96; clang's Sema::DeclApplyPragmaWeak): its name is known once its target is
%% declared (ccl_use_known/1), and the unit gains its declaration at the pragma's line, of the target's type, weak and the
%% target's alias, which the lowering emits as an alias of a declaration (ir_alias_*): `@A = weak alias' where the target is
%% defined, clang's `alias must point to a defined variable or function' where it is declared alone. A static target, or none,
%% gives no alias, as clang's warning gives none. C alone
ccl_weak_orphans(Is0, Is) :- ccl_lang(c), nb_current('$ccl_weak_at', Ws), Ws \== [], !, ccl_weak_orphans_(Ws, Is0, Add), append(Is0, Add, Is).
ccl_weak_orphans(Is, Is).
ccl_weak_orphans_([], _, []).
ccl_weak_orphans_([w(N, Tg, L)|Ws], Is, [D|Ds]) :- \+ ccl_weak_declared(Is, N), ccl_weak_alias_decl(Is, N, Tg, L, D), !, ccl_weak_orphans_(Ws, Is, Ds).
ccl_weak_orphans_([_|Ws], Is, Ds) :- ccl_weak_orphans_(Ws, Is, Ds).
ccl_weak_declared(Is, N) :- member(I, Is), ( I = function(_, _, _, N, _, _, _) ; I = declaration(_, _, _, Vs), memberchk(var(N, _, _), Vs) ), !.
ccl_weak_alias_decl(Is, N, Tg, L, declaration(L, extern, RT, [var(N, T, none)])) :- member(function(_, Sto, RT, Tg, Ps, Va, _), Is), Sto \== static, !, ccl_weak_alias_type(fn(RT, Ps, Va), Tg, T).
ccl_weak_alias_decl(Is, N, Tg, L, declaration(L, extern, B, [var(N, T, none)])) :- member(declaration(_, Sto, B, Vs), Is), Sto \== static, memberchk(var(Tg, T0, _), Vs), !, ccl_weak_alias_type(T0, Tg, T).
ccl_weak_alias_type(T0, Tg, T) :- ccl_weak_strip(T0, T1), ccl_add_gattrs([weak, alias(Tg), pweak], T1, T).   % `pweak', the pragma's: an alias that Darwin takes (1.6.160)
ccl_weak_strip(base(Q, B), base(Q1, B)) :- !, ccl_weak_quals(Q, Q1).   % the target's own attributes are none of the alias's
ccl_weak_strip(ptr(Q, T), ptr(Q1, T)) :- !, ccl_weak_quals(Q, Q1).
ccl_weak_strip(arr(K, T0), arr(K, T)) :- !, ccl_weak_strip(T0, T).
ccl_weak_strip(fn(R0, Ps, V), fn(R, Ps, V)) :- !, ccl_weak_strip(R0, R).
ccl_weak_strip(T, T).
ccl_weak_quals([], []).
ccl_weak_quals([gattr(_)|Q0], Q) :- !, ccl_weak_quals(Q0, Q).
ccl_weak_quals([X|Q0], [X|Q]) :- ccl_weak_quals(Q0, Q).
ccl_pack_attr(N, L, [tok(id, '__attribute__', L), tok(p, '(', L), tok(p, '(', L), tok(id, '__ccl_pack__', L), tok(p, '(', L), tok(int, N, L), tok(p, ')', L), tok(p, ')', L), tok(p, ')', L)]).
%% A HEADER READ IN ITS INCLUDER'S SCOPE (0.293): the program's own header, where the unit has an instance when it
%% includes it (ccl_inst_context/1, '$ccl_inscope'), is read as C reads an #include -- its text in the includer's place,
%% the includer's typedefs, tags, objects and functions in force, and the macro files that the includer loaded -- where
%% every other read starts from the seed, its own includes alone around it. A header that takes an instance's operator
%% over a struct that a header before it declares, with no #include of that header (`p->pts[0]', `pts' a member of type
%% `vector<pt>'), knew no member of the struct in its own read, made no form, and the lowering met `not_a_pointer'; the
%% read in its place makes it. Such a read is the unit's: no cache keeps it (ccl_include_read/2). The globals that the
%% read changes are the includer's again after it (ccl_with_file/2), and its items join the includer's scope as every
%% header's do (ccl_include_scope/1)
ccl_unit_start(Env) :- ccl_unit_inscope, !, ccl_env_names(Env).
ccl_unit_start(Env) :- ccl_seed_typedefs(Env), ccl_env_put(Env), nb_setval('$ccl_macros', []), nb_setval('$ccl_td_vers', []).
ccl_unit_scope :- ccl_unit_inscope, !.
ccl_unit_scope :- ccl_scope_init.
ccl_unit_inscope :- nb_current('$ccl_inscope', Ps), Ps \== [], nb_current('$ccl_file', F), memberchk(F, Ps).
%% A TYPE HOLE'S STAND-IN LEAVES NO AST (0.264): the reader's tables keep a C text's type hole as its typedef name
%% ccl_hole_Q_Name (ccl_ctext/4), so a type that a macro or `:=' asks of them -- a member of an instance's struct, `own
%% @T *data', the result of its `at' -- names it, and a macro's AST or a `:=' declaration took it to the lowering, which
%% knows no such typedef (`not lowered yet: typedef(ccl_hole_1_T)'). Where the unit read a text, its items -- an
%% included file's are its own read's -- are walked at the end, and each such name is its type, the qualifiers before
%% it joining it (ccl_ctext_qualify/3)
ccl_ctext_now(Q) :- ( nb_current('$ccl_ctext_seq', Q0) -> Q = Q0 ; Q = 0 ).
ccl_unhole_items(Q0, Is, Is) :- ccl_ctext_now(Q1), Q1 =:= Q0, !.
ccl_unhole_items(_, Is, Js) :- ccl_unhole_each(Is, Js).
ccl_unhole_each([], []).
ccl_unhole_each([I|Is], [J|Js]) :- ( I = include(_, _, _) -> J = I ; ccl_holed(I) -> ccl_unhole(I, J) ; J = I ), ccl_unhole_each(Is, Js).
ccl_holed(T) :- compound(T), ( T = typedef(H), atom(H), atom_concat(ccl_hole_, _, H) -> true ; T =.. [_|As], member(A, As), ccl_holed(A) -> true ).
ccl_unhole(T, T) :- var(T), !.
ccl_unhole(base(Q, [typedef(H)]), T) :- atom(H), atom_concat(ccl_hole_, _, H), ccl_typedef_of(H, T0), !, ccl_unhole(T0, T1), ccl_ctext_qualify(Q, T1, T).
ccl_unhole(T, T1) :- compound(T), !, T =.. [F|As], ccl_unhole_list(As, Bs), T1 =.. [F|Bs].
ccl_unhole(T, T).
ccl_unhole_list([], []).
ccl_unhole_list([A|As], [B|Bs]) :- ccl_unhole(A, B), ccl_unhole_list(As, Bs).

%% ---- name := expr ---------------------------------------------------------------
%% The type is ccl_type_of/2's (library(ccl_infer)) over the scope as it stands:
%% arrays and functions decay to pointers, top-level qualifiers are dropped
%% (the new variable is its own), and a type that cannot be inferred is an
%% error naming the variable, the expression and the place.
ccl_infer_decl(L, N, E, D) :- ccl_infer_decl(L, N, E, none, D).
ccl_infer_decl(L, N, E, Tie, declaration(L, none, Base, [var(N, T, E)])) :-        % Tie: none, or the name after `tie'
    ccl_type_of(E, T0),
    ( T0 == unknown -> ccl_here(F, _), throw(error(cannot_infer(N, E), here(F, L))) ; true ),
    ccl_decay(T0, T1), ccl_strip_quals(T1, T2), ( Tie == none -> T = T2 ; ccl_add_tie(Tie, T2, T) ), ccl_base_of(T, Base).
ccl_strip_quals(base(_, S), base([], S)) :- !.
ccl_strip_quals(ptr(_, T), ptr([], T)) :- !.
ccl_strip_quals(T, T).
ccl_base_of(base(Q, S), base(Q, S)) :- !.
ccl_base_of(ptr(_, T), B) :- !, ccl_base_of(T, B).
ccl_base_of(block(_, T), B) :- !, ccl_base_of(T, B).
ccl_base_of(arr(_, T), B) :- !, ccl_base_of(T, B).
ccl_base_of(fn(R, _, _), B) :- !, ccl_base_of(R, B).
ccl_base_of(T, T).

%% ---- { x, _, name: y } := expr ---------------------------------------------------
%% The left of := may be a pattern over a struct (or a pointer to one, read
%% through ->): a name binds the member at its position, `_' skips one,
%% `field: name' binds the member called field, `field: { ... }' or a bare
%% `{ ... }' destructures a member that is a struct itself. Each binding is
%% a declaration by inference; a right-hand side that is not a variable is
%% evaluated once into a temporary (ccl_gensym). The items are spliced in.
ccl_pattern([P|Ps]) --> ccl_pattern_elem(P), ( ccl_p(','), !, ccl_pattern(Ps) ; { Ps = [] } ).
ccl_pattern([]) --> [].
ccl_pattern_elem(field(F, P)) --> ccl_id(F), ccl_p(':'), !, ccl_pattern_elem(P).
ccl_pattern_elem(sub(Ps)) --> ccl_p('{'), !, ccl_pattern(Ps), ccl_p('}').
ccl_pattern_elem(pack(N)) --> ccl_cpp, ccl_p('...'), !, ccl_id(N), ccl_attrs.   % C++26's STRUCTURED BINDING PACK, `auto [a, ...xs] = e' (P1061; reader 150): the elements the other names leave (the desugaring's)
ccl_pattern_elem(skip) --> ccl_id('_'), !, ccl_attrs.
ccl_pattern_elem(bind(N)) --> ccl_id(N), ccl_attrs.   % C++26's ATTRIBUTES ON A BINDING, `auto [a [[maybe_unused]], b]' (P0609; reader 150): read and dropped, as every attribute but four is

ccl_destructure(L, Ps, E, Ds) :-
    ccl_own_bound(L, Ps),
    ccl_type_of(E, T),
    ( T == unknown -> ccl_here(F, _), throw(error(cannot_infer(pattern, E), here(F, L))) ; true ),
    (   E = id(_) -> Src = E, Ds = Ds1
    ;   ccl_gensym(tmp, Tmp), ccl_infer_decl(L, Tmp, E, D0), ccl_note_item(D0), Src = id(Tmp), Ds = [D0|Ds1] ),
    ccl_destructure_(L, Ps, Src, T, 1, Ds1).
%% the bindings as references: each declaration's type wrapped, the name declared again with it
ccl_bind_refs([], []).
ccl_bind_refs([declaration(L, S, B, [var(N, T, A)])|Ds], [declaration(L, S, B, [var(N, ref([], T), A)])|Es]) :- \+ sub_atom(N, 0, 3, _, tmp), !, ccl_declare(N, ref([], T)), ccl_auto_ref_note(N, L), ccl_bind_refs(Ds, Es).
ccl_bind_refs([D|Ds], [D|Es]) :- ccl_bind_refs(Ds, Es).
ccl_destructure_(_, [], _, _, _, []).
ccl_destructure_(L, [P|Ps], Src, T, I, Ds) :-
    ccl_pattern_decls(L, P, Src, T, I, D1), I1 is I + 1,
    ccl_destructure_(L, Ps, Src, T, I1, D2), append(D1, D2, Ds).
ccl_pattern_decls(_, skip, _, _, _, []) :- !.
ccl_pattern_decls(L, field(F, P), Src, T, _, Ds) :- !, ccl_member_access(L, Src, T, F, Access, MT), ccl_pattern_bind(L, P, Access, MT, Ds).
ccl_pattern_decls(L, P, Src, T, I, Ds) :- ccl_nth_member(L, T, I, F), ccl_member_access(L, Src, T, F, Access, MT), ccl_pattern_bind(L, P, Access, MT, Ds).
ccl_pattern_bind(_, skip, _, _, []) :- !.
ccl_pattern_bind(L, bind(N), Access, _, [D]) :- !, ccl_infer_decl(L, N, Access, D), ccl_note_item(D).
ccl_pattern_bind(L, sub(Ps), Access, MT, Ds) :- ccl_destructure_(L, Ps, Access, MT, 1, Ds).
ccl_member_access(_, Src, T, at(I), index(Src, int(I)), ET) :- !, ccl_resolve_type(T, arr(_, ET)).
ccl_member_access(L, Src, T, F, Access, MT) :-
    ccl_struct_behind(T, S, Arrow),
    ( Arrow == yes -> Access = arrow(Src, F) ; Access = member(Src, F) ),
    ( ccl_member_type(S, F, MT) -> true ; ccl_here(File, _), throw(error(no_member(F, T), here(File, L))) ).
ccl_nth_member(_, T, I, at(I0)) :- ccl_resolve_type(T, arr(_, _)), !, I0 is I - 1.       % an array's I-th element
ccl_nth_member(L, T, I, F) :-
    ccl_struct_behind(T, S, _),
    ( ccl_members_of(S, Ms), ccl_nth(I, Ms, member(_, F, _)) -> true ; ccl_here(File, _), throw(error(no_member(position(I), T), here(File, L))) ).
ccl_struct_behind(T, S, Arrow) :- ccl_resolve_type(T, T1), ( T1 = ptr(_, S0) -> ccl_resolve_type(S0, S), Arrow = yes ; S = T1, Arrow = no ).
ccl_nth(1, [X|_], X) :- !.
ccl_nth(I, [_|T], X) :- I > 1, I1 is I - 1, ccl_nth(I1, T, X).

%% ---- the scope, as the parser goes: what a macro's type inference sees --------
%% '$ccl_scope' is a list of frames, innermost first, each [Name-Type ...];
%% '$ccl_typedefs' is [Name-Type ...]; '$ccl_tags' is [Tag-Members ...].
%% Enumerators are declared as int. Filled here, read by library(ccl_infer).
ccl_scope_init :- nb_setval('$ccl_tn_enums', []), nb_setval('$ccl_cexprs', []), ccl_tables_changed, nb_setval('$ccl_scope', []), ccl_tabs_reset.
ccl_push_scope --> { ccl_scope_push }.
ccl_pop_scope --> { ccl_scope_pop }.
ccl_scope_push :- ccl_fr_push('$ccl_scope').
ccl_scope_pop :- nb_getval('$ccl_scope', S), ( S = [F|S1] -> nb_setval('$ccl_scope', S1), ccl_fr_list(F, Es), ccl_frame_leave(Es), ccl_tag_kinds_leave(S1) ; true ).
%% A TAG OF ONE KIND NAMED AS ANOTHER IS REFUSED IN C (1.6.196; C17 6.7.2.3/3, a constraint, and /6 to /8 for the scopes): `struct S { int a; };'
%% then `union S u;', a parameter `union S *p', a block's `enum S e;' and a definition after a forward declaration of another kind are clang's
%% `use of 'S' with tag type that does not match previous declaration' with its note; only two definitions were compared
%% (ccl_redef_tag/8), and each other form was built. The parser notes each tag's definition and lone declaration, t(Depth, Tag, Kind, File,
%% Line); a block's go with its scope, and one of a road that the read left, on a later line than the tag's, is none. A definition and
%% a declaration alone are held to their own scope's, a use to the innermost's
ccl_tag_kind(_, N, S, S) :- ccl_lang(cpp), ( N == tuple_size ; S = [tok(p, '::', _), tok(id, tuple_size, _)|_] ), \+ nb_current('$ccl_lib_unit', yes), !, nb_setval('$ccl_own_tuple_size', yes).   % the program's own tuple protocol, asked of a binding over a plain struct (1.6.196, ccl_bindings_decl/5)
ccl_tag_kind(K, N, S, S) :- nb_setval('$ccl_tag_was', none), ( ccl_lang(c), atom(N), \+ nb_current('$ccl_lib_unit', yes), S = [tok(_, P, L)|_] -> ccl_tag_kind_(K, N, P, L) ; true ).
ccl_tag_kind_(K, N, P, L) :- nb_setval('$ccl_tag_line', L), ( nb_current('$ccl_tag_kinds', Es0) -> true ; Es0 = [] ), nb_getval('$ccl_scope', Sc), length(Sc, D), ( memberchk(P, ['{', ';']) -> Own = yes ; Own = no ),
    (   ccl_tag_innermost(Es0, N, D, Own, none, t(_, _, K0, F0, L0)), K0 \== K -> ccl_here(F, _), ccl_refuse_noted_on(F, L, ['use of \'', N, '\' with tag type that does not match previous declaration'], [n(F0, L0, ['previous use is here'])]), nb_setval('$ccl_tag_was', K0)   % ... the redefinition of a file's second definition is the walk's (ccl_redef_tag/6)
    ;   Own == yes, \+ ( P == '{', nb_current('$ccl_tag_defs', Df), memberchk(D-N, Df) ) -> ccl_here(F, _), ( select(t(D, N, K, _, _), Es0, Es1) -> true ; Es1 = Es0 ), ( memberchk(t(D, N, _, _, _), Es1) -> true ; nb_setval('$ccl_tag_kinds', [t(D, N, K, F, L)|Es1]) )   % its last declaration's place, clang's `previous use'
    ;   true ), ( P == '{' -> ( nb_current('$ccl_tag_defs', Df0) -> true ; Df0 = [] ), nb_setval('$ccl_tag_defs', [D-N|Df0]) ; true ).
ccl_tag_innermost([], _, _, _, B, B) :- B \== none.
ccl_tag_innermost([E|Es], N, D, Own, B0, B) :- ( E = t(D1, N, _, _, L1), ( D1 =:= 0 -> true ; D1 =< D, nb_getval('$ccl_tag_line', L), L1 < L ), ( Own == yes -> D1 =:= D ; true ), ( B0 == none -> true ; B0 = t(D2, _, _, _, _), D1 > D2 ) -> B1 = E ; B1 = B0 ), ccl_tag_innermost(Es, N, D, Own, B1, B).
%% ... and a use that is refused is one of the earlier kind, as clang goes on
ccl_tag_kind_was(K0, K, S, S) :- ( memberchk(K0, [struct, union]), nb_current('$ccl_tag_was', K1), memberchk(K1, [struct, union]), \+ S = [tok(p, '{', _)|_] -> K = K1 ; K = K0 ).
ccl_tag_kinds_leave(S1) :- ( nb_current('$ccl_tag_kinds', Es), Es \== [] -> length(S1, D), ccl_tags_within(Es, D, Es1), ( Es1 == Es -> true ; nb_setval('$ccl_tag_kinds', Es1) ) ; true ).
ccl_tags_within([], _, []).
ccl_tags_within([E|Es], D, Us) :- ( arg(1, E, D1), D1 > D -> Us = Us1 ; Us = [E|Us1] ), ccl_tags_within(Es, D, Us1).
%% a block's constants leave with it (ccl_note_block_constants/2), and in C its typedefs (ccl_block_typedefs/1, 1.6.2)
ccl_frame_leave(F) :-
    ( memberchk('$en'(_)-_, F) -> ccl_drop_block_enums(F) ; true ),
    (   memberchk('$td'(_)-_, F) -> forall(member('$td'(N)-_, F), ccl_tab_del('$ccl_typedefs', N)), ccl_tables_changed
    ;   memberchk('$cv'(_)-_, F) -> ccl_tables_changed
    ;   true ).
%% A BLOCK'S ENUMERATOR IN C IS ITS BLOCK'S (1.6.30; C17 6.2.1/4): a use of it in the block is its value, `int(V)' or its
%% enum's when the enum has a type of its own, and the block's end takes it out of the unit's table ('$ccl_enums'), where it
%% stayed -- `return B;' after the block built with its value, and the file's `B' or another block's was the last one's, so
%% that two of one name gave the wrong value
ccl_block_enum_value(N, E) :- ccl_lang(c), atom(N), \+ ( nb_current('$ccl_enum_open', Ons), memberchk(N, Ons) ), nb_getval('$ccl_scope', S), ccl_fr_frame(S, N, F), ccl_fr_in(F, '$en'(N), V-Ty), integer(V), !,
    ( Ty = base(_, [int]) -> E = int(V) ; E = cast(Ty, int(V)) ).
ccl_block_enum_value(N, int(V)) :- nb_current('$ccl_tn_enums', L), L \== [], ccl_lang(c), atom(N), memberchk(N-V, L), integer(V), \+ ccl_fr_find('$ccl_scope', N, _), !.   % the file scope's, of a type name (1.6.193)
%% USING ENUM, AND A USING-DECLARATION OF AN ENUMERATOR (1.6.196; [enum.udecl], [namespace.udecl]/1): the enumerators are names of the scope
%% that the declaration stands in, and hide an outer scope's name -- `enum { t = 11 }; enum class E { t = 5 }; ... { using enum E; t }' was
%% 11 for clang++'s 5, and an outer local's or a file's object of the name was read, each with no word. A block's stand in its
%% frame of the symbol table as `'$ue'(N)-Path', a file's or a namespace's in '$ccl_ue_file'; a use that finds one before any other
%% declaration of the name is read as the path, `E::t'
ccl_ue_note(Where, U) :- ( U = enum(Q) -> ccl_ue_names(Q, P, Ns) ; U = name(scoped(P, N)), atom(N), is_list(P), ( append(P0, [T], P), ( P0 == [] -> Q = T ; Q = scoped(P0, T) ), ccl_ue_names(Q, _, Ns0), memberchk(N, Ns0) ), Ns = [N] ), !,
    nb_setval('$ccl_ue_any', yes), findall('$ue'(N1)-P, member(N1, Ns), Es),
    (   Where == block, ccl_in_block -> ccl_fr_adds('$ccl_scope', Es)
    ;   ( nb_current('$ccl_ue_file', L0) -> true ; L0 = [] ), append(Es, L0, L1), nb_setval('$ccl_ue_file', L1) ).
ccl_ue_note(_, _).
%% ... the enumerators of the enumeration that Q names, and the path that names each
ccl_ue_names(Q, P, Ns) :- ( atom(Q) -> P = [Q] ; Q = scoped(P0, T0), atom(T0), is_list(P0), append(P0, [T0], P) ), forall(member(S, P), atom(S)),
    (   append(_, Sf, P), Sf \== [], atomic_list_concat(Sf, '.', Tag), catch(ccl_tag(Tag, Es), _, fail), is_list(Es), findall(N, member(enumerator(N, _), Es), Ns), Ns \== [] -> true
    ;   last(P, T1), nb_current('$ccl_ue_defs', Df), memberchk(T1-Ns, Df) ), !.   % ... one of a class whose body is read still
ccl_ue_seen(N, Es) :- ( ccl_lang(cpp), atom(N), N \== anon, is_list(Es), ccl_use_here(_) -> findall(X, member(enumerator(X, _), Es), Ns), ( nb_current('$ccl_ue_defs', Df) -> true ; Df = [] ), nb_setval('$ccl_ue_defs', [N-Ns|Df]) ; true ).
ccl_ue_name(N, scoped(P, N)) :- nb_current('$ccl_ue_any', yes), atom(N), nb_getval('$ccl_scope', S), ccl_ue_find(S, N, P), !.
ccl_ue_find([F|Fs], N, P) :- !, ( ccl_fr_in(F, '$ue'(N), P0) -> P = P0 ; ccl_fr_in(F, N, _) -> fail ; ccl_ue_find(Fs, N, P) ).
ccl_ue_find([], N, P) :- \+ ( nb_current('$ccl_cls_frame', f(Cs)), memberchk(N, Cs) ), nb_current('$ccl_ue_file', L), memberchk('$ue'(N)-P, L).
ccl_ue_member_toks(N, L, QTs, Ts) :- append([[tok(kw, static, L), tok(kw, constexpr, L)], QTs, [tok(id, N, L), tok(p, '=', L)], QTs, [tok(p, '::', L), tok(id, N, L), tok(p, ';', L)]], Ts).
ccl_here_toks(S, S, S).
ccl_drop_block_enums(F) :- forall(member('$en'(N)-_, F), ( ccl_tab_del('$ccl_enums', N), ccl_tab_del('$ccl_enums', '$t'(N)), ccl_nm_put('$ccl_dropped_enums', N, yes) )), ccl_tables_changed.   % the names, whose use after the block is a name that nothing declares (ccl_use_later/2)
ccl_note_items([]).
ccl_note_items([I|Is]) :- ccl_note_item(I), ccl_note_items(Is).
%% the file scope is a global of its own, '$ccl_gscope': nb_getval/2 copies what
%% it answers, and the frame holds the headers' hundreds of names -- a local
%% declared or looked up must not copy them (the check declared 250 locals
%% and asked 600 names of the B-tree: 0.14 ms each)
ccl_declare(N, T) :- ccl_kept_proto(N, T), !.
ccl_declare(N, T) :- ( ccl_in_block -> ccl_fr_add('$ccl_scope', N-T) ; atom(N) -> ccl_lib_over(N), ccl_gdeclare([N-T]), ccl_prog_note(N) ; true ).
%% ... a name of C's file scope that the program's file declares after a library header did (ccl_redef_storage/5's question)
ccl_lib_over(N) :- ( ccl_lang(c), ccl_prog_text, \+ ccl_nm_get('$ccl_prog_names', N, _), ccl_tab_find('$ccl_gscope', N, _) -> ccl_nm_put('$ccl_prog_over', N, yes) ; true ).
%% A FUNCTION DECLARED AGAIN WITH NO PROTOTYPE KEEPS THE PROTOTYPE BEFORE IT (C17 6.2.7/3, the composite type; 0.302):
%% `int f(int, int); int f();' -- f has two parameters still, and `f(1)' is refused as clang refuses it; a K&R definition
%% after a prototype is the prototype's function too
ccl_kept_proto(N, fn(_, _, V)) :- V == q(false, [noproto]), atom(N), catch(ccl_declared(N, fn(_, _, V0)), _, fail), V0 \== q(false, [noproto]).
ccl_gdeclare(Ds) :- ccl_tab_add('$ccl_gscope', Ds), ccl_gdeclare_recheck(Ds).
%% ---- THE THREE TABLES ARE BUCKETED (0.119) -----------------------------------------------------------------------------------------
%% The file scope, the typedefs and the tags are written one entry at a time by the desugaring -- an instance declares its members, notes its
%% tag and its typedefs -- and every write read the whole table (nb_getval/2 copies what it answers) and wrote it back (nb_setval/2 copies what
%% it takes); every lookup the answer caches missed (and each write empties them) read it whole again. 800 file-scope declarations into a table
%% of 3,000 names, and 6,000 lookups, were 6 of the 15 CPU seconds of a std::vector build; one write is 40 ms at 20,000 names. A table is 128
%% BUCKETS, a global each (`P_0' .. `P_127', P the table's name), and an entry lives in the bucket its key's characters hash to: a write or a
%% lookup copies one bucket, 150 entries at 20,000 names (15 microseconds a lookup, 25 a write, 48 ms for a bulk of 20,000). Inside a bucket
%% the order is the old list's, newest first, so the first entry that unifies is the one the one list gave. A key that is no atom (a method
%% defined out of its class) is in bucket 0. A reader that wants every entry concatenates the buckets (`ccl_tab_list'); a nested read's
%% save and restore keep the buckets themselves (`ccl_tab_save', `ccl_tab_restore').
%% THE ENUMERATORS ARE THE FOURTH (1.6.196): `$ccl_enums' was one list, written whole at each enumerator that the reader declares and
%% copied whole at each question of a name -- 2,000 enumerators took 0.3 s in it, and an enum of 1,000 whose values the lowering asks
%% one by one copied it a million times. An entry beside a name's value, `$t'(Name), `$ta'(Name), `$de'(Name), `$s'(Tag) and
%% `$dt'(Tag), stands in the bucket of the name in it
ccl_tab_bucket(K, I) :- ( atom(K) -> atom_codes(K, Cs), ccl_tab_hash(Cs, 0, H), I is H mod 128 ; ccl_tab_mark(K, N) -> ccl_tab_bucket(N, I) ; I = 0 ).
ccl_tab_mark(K, N) :- compound(K), functor(K, F, 1), memberchk(F, ['$t', '$s', '$de', '$dea', '$dt', '$ta', '$dm', '$dn']), arg(1, K, N), atom(N).
ccl_tab_hash([], H, H).
ccl_tab_hash([C|Cs], H0, H) :- H1 is (H0 * 31 + C) mod 1000003, ccl_tab_hash(Cs, H1, H).
ccl_tab_g(P, I, G) :- atom_concat(P, '_', P1), atom_concat(P1, I, G).
ccl_tab_add(_, []) :- !.
ccl_tab_add(P, [E]) :- !, ccl_tab_add1(P, E).
ccl_tab_add(P, Es) :- findall(I-E, ( member(E, Es), E = K-_, ccl_tab_bucket(K, I) ), IEs), keysort(IEs, Sorted), ccl_tab_runs(Sorted, P).
ccl_tab_add1(P, E) :- E = K-_, ccl_tab_bucket(K, I), ccl_tab_g(P, I, G), nb_getval(G, B), nb_setval(G, [E|B]).
%% ... and after the entries that the table has, for a question that they answer first
ccl_tab_add_last(_, []) :- !.
ccl_tab_add_last(P, [E|Es]) :- E = K-_, ccl_tab_bucket(K, I), ccl_tab_g(P, I, G), nb_getval(G, B), append(B, [E], B1), nb_setval(G, B1), ccl_tab_add_last(P, Es).
ccl_tab_runs([], _).
ccl_tab_runs([I-E|IEs], P) :- ccl_tab_run(IEs, I, Es, Rest), ccl_tab_g(P, I, G), nb_getval(G, B0), append([E|Es], B0, B1), nb_setval(G, B1), ccl_tab_runs(Rest, P).
ccl_tab_run([I-E|IEs], I, [E|Es], Rest) :- !, ccl_tab_run(IEs, I, Es, Rest).
ccl_tab_run(Rest, _, [], Rest).
ccl_tab_all(P, K, Vs) :- ccl_tab_bucket(K, I), ccl_tab_g(P, I, G), nb_getval(G, B), findall(V, ( member(K0-V, B), K0 == K ), Vs).   % every entry of a key, a name declared more than once (1.6.125, the lowering's ir_attr_names/1)
ccl_tab_find(P, K, V) :- ( var(K) -> ccl_tab_member(P, K, V), ! ; ccl_tab_bucket(K, I), ccl_tab_g(P, I, G), nb_getval(G, B), memberchk(K-V, B) ).
ccl_tab_member(P, K, V) :- ( nonvar(K) -> ccl_tab_bucket(K, I), ccl_tab_g(P, I, G), nb_getval(G, B), member(K-V, B) ; ccl_tab_between(0, I), ccl_tab_g(P, I, G), nb_getval(G, B), member(K-V, B) ).
ccl_tab_between(L, I) :- L < 128, ( I = L ; L1 is L + 1, ccl_tab_between(L1, I) ).
ccl_tab_list(P, L) :- ccl_tab_cat(P, 0, L).
ccl_tab_cat(P, I, L) :- ( I >= 128 -> L = [] ; ccl_tab_g(P, I, G), nb_getval(G, B), I1 is I + 1, ccl_tab_cat(P, I1, R), append(B, R, L) ).
ccl_tab_reset(P) :- ccl_tab_reset(P, 0).
ccl_tab_reset(P, I) :- ( I >= 128 -> true ; ccl_tab_g(P, I, G), nb_setval(G, []), I1 is I + 1, ccl_tab_reset(P, I1) ).
ccl_tab_save(P, bk(Bs)) :- ccl_tab_save_(P, 0, Bs).
ccl_tab_save_(P, I, Bs) :- ( I >= 128 -> Bs = [] ; ccl_tab_g(P, I, G), nb_getval(G, B), Bs = [B|Bs1], I1 is I + 1, ccl_tab_save_(P, I1, Bs1) ).
ccl_tab_restore(P, bk(Bs)) :- ccl_tab_restore_(P, 0, Bs).
ccl_tab_restore_(P, I, Bs) :- ( Bs = [B|Bs1] -> ccl_tab_g(P, I, G), nb_setval(G, B), I1 is I + 1, ccl_tab_restore_(P, I1, Bs1) ; true ).
%% the NEWEST entry of a key taken out of its bucket, so the entry it shadowed answers again (0.127: a typedef in a block, ended)
ccl_tab_del(P, K) :- ccl_tab_bucket(K, I), ccl_tab_g(P, I, G), nb_getval(G, B), ( ccl_tab_del_first(B, K, B1) -> nb_setval(G, B1) ; true ).
%% ... and the entry itself, taken out
ccl_tab_take(P, K, V) :- ccl_tab_find(P, K, V), ccl_tab_del(P, K).
ccl_tab_del_first([K0-_|B], K, B) :- K0 == K, !.
ccl_tab_del_first([E|B], K, [E|B1]) :- ccl_tab_del_first(B, K, B1).
%% ---- WHAT A RUN ONLY ADDS TO IS A KEY AN ENTRY (1.6.196) --------------------------------------------------------------------------------
%% nb_setval/2 copies its whole value, so a list in a global that takes one entry more is copied whole at each entry: the lines of a
%% function's body, the unit's strings, its globals, its functions and its structs were such lists, and a build's time grew as the
%% square of the file -- one function of 1,000 `for' loops, 24,000 lines of IR, took 21 s in the writes of `$ir_body' alone. A LOG is a
%% count, the global G itself, and the K-th entry the global `G:K' (0.294's macro names were the first): an entry costs one write of
%% itself. A count put back drops the entries after it, so a run may save it and restore it. A NAMED TABLE is a global a name, `P=N',
%% whose value holds the table's generation, the value of P: a reset raises the generation, and a name of an older one is not there. It
%% serves the lists that were asked by memberchk/2 for a name, the newest entry's value, and ccl_infer's named caches
ccl_log_open(G) :- nb_setval(G, 0).
ccl_log_add(G, E) :- nb_getval(G, I0), I is I0 + 1, atomic_list_concat([G, ':', I], K), nb_setval(K, E), nb_setval(G, I).
ccl_log_item(G, I, E) :- atomic_list_concat([G, ':', I], K), nb_getval(K, E).
ccl_log_put(G, I, E) :- atomic_list_concat([G, ':', I], K), ccl_undo_note(G, K), nb_setval(K, E).
%% every entry, the oldest first, and the newest first, as a list with each entry in front of the one before it holds them
ccl_log_list(G, Es) :- nb_getval(G, N), ccl_log_down(N, G, [], Es).
ccl_log_down(0, _, Es, Es) :- !.
ccl_log_down(I, G, Es0, Es) :- ccl_log_item(G, I, E), I1 is I - 1, ccl_log_down(I1, G, [E|Es0], Es).
ccl_log_back(G, Es) :- nb_getval(G, N), ccl_log_up(1, N, G, [], Es).
ccl_log_up(I, N, _, Es, Es) :- I > N, !.
ccl_log_up(I, N, G, Es0, Es) :- ccl_log_item(G, I, E), I1 is I + 1, ccl_log_up(I1, N, G, [E|Es0], Es).
ccl_nm_open(P) :- ( nb_current(P, G0), integer(G0) -> G is G0 + 1 ; G = 1 ), nb_setval(P, G).
ccl_nm_put(P, N, V) :- ( nb_current(P, G) -> true ; ccl_nm_open(P), nb_getval(P, G) ), ccl_nm_key(P, N, K), ccl_undo_note(P, K), nb_setval(K, nm(G, V)).
ccl_nm_get(P, N, V) :- nb_current(P, G), ccl_nm_key(P, N, K), nb_current(K, nm(G, V)).
%% ... a key's count, one more at each ask
ccl_nm_count(P, N, C) :- ( ccl_nm_get(P, N, C0) -> C is C0 + 1 ; C = 1 ), ccl_nm_put(P, N, C).
%% ... AND A WALK WHOSE ENTRIES GO AFTER IT (1.6.200; the lowering's of an unused function, ir_trial_keep/1): while `'$ccl_undo'' names a
%% table or a log, what an entry of it held before is kept, and put back at the walk's end. A log's count takes its own back, but a
%% name's entry stayed: a struct that such a function was the first to name had its mark and no definition, and LLVM refused the module
ccl_undo_note(P, K) :- ( nb_current('$ccl_undo', Ps), Ps \== [], memberchk(P, Ps) -> ( nb_current(K, V) -> true ; V = none ), ccl_log_add('$ccl_undos', K-V) ; true ).
ccl_undo_open(Ps) :- ccl_log_open('$ccl_undos'), nb_setval('$ccl_undo', Ps).
ccl_undo_back :- nb_setval('$ccl_undo', []), ccl_log_back('$ccl_undos', KVs), forall(member(K-V, KVs), nb_setval(K, V)).
ccl_nm_key(P, N, K) :- ( atomic(N) -> atomic_list_concat([P, '=', N], K) ; term_to_atom(N, T), atomic_list_concat([P, '=', T], K) ).
%% ... and one sorted list less another, walked beside each other (1.6.196)
ccl_ord_minus([], _, []).
ccl_ord_minus([X|Xs], [Y|Ys], Zs) :- Y @< X, !, ccl_ord_minus([X|Xs], Ys, Zs).
ccl_ord_minus([X|Xs], [Y|Ys], Zs) :- X == Y, !, ccl_ord_minus(Xs, Ys, Zs).
ccl_ord_minus([X|Xs], Ys, [X|Zs]) :- ccl_ord_minus(Xs, Ys, Zs).
%% A LONG SCOPE'S OLDER NAMES STAND APART (1.6.196): `$ccl_scope', the lowering's `$ir_env' and its `$ir_defers' are the open scopes,
%% innermost first, each a list of its entries, and the global is written whole at each block that opens or closes and at each name
%% declared, so that a function of 1,000 locals wrote each of them 1,000 times, and a landing pad that runs 250 destructors, each a
%% block, copied every local of the function at each. A FRAME is fr(Cs, M, L): L its M newest entries, the newest first, 32 at most, and
%% Cs the numbers of the chunks before them, the newest first, each a global of its own, `$ccl_frc:C', that is written once and never
%% again: a number is never given twice, so a scope that a run saves and puts back holds what it held
ccl_fr_push(G) :- nb_getval(G, S), nb_setval(G, [fr([], 0, [])|S]).
ccl_fr_add(G, E) :- nb_getval(G, [fr(Cs, M, L)|S]),
    (   M < 32 -> M1 is M + 1, nb_setval(G, [fr(Cs, M1, [E|L])|S])
    ;   ( nb_current('$ccl_frc', C0) -> true ; C0 = 0 ), C is C0 + 1, nb_setval('$ccl_frc', C), atom_concat('$ccl_frc:', C, K), nb_setval(K, L), nb_setval(G, [fr([C|Cs], 1, [E])|S]) ).
%% several, the first of them the newest; and a list as a frame
ccl_fr_adds(G, Es) :- reverse(Es, Rs), ccl_fr_adds_(Rs, G).
ccl_fr_adds_([], _).
ccl_fr_adds_([E|Es], G) :- ccl_fr_add(G, E), ccl_fr_adds_(Es, G).
ccl_fr_of(L, fr([], M, L)) :- length(L, M).
%% the entry of a key in a frame, the newest; in the innermost of the scopes that has the key; and that scope
ccl_fr_in(fr(Cs, _, L), N, V) :- ( memberchk(N-V0, L) -> true ; ccl_fr_in_chunks(Cs, N, V0) ), !, V = V0.
ccl_fr_in_chunks([C|Cs], N, V) :- atom_concat('$ccl_frc:', C, K), nb_getval(K, L), ( memberchk(N-V0, L) -> V = V0 ; ccl_fr_in_chunks(Cs, N, V) ).
ccl_fr_find(G, N, V) :- nb_current(G, S), ccl_fr_find_(S, N, V0), !, V = V0.
ccl_fr_find_([F|Fs], N, V) :- ( ccl_fr_in(F, N, V0) -> V = V0 ; ccl_fr_find_(Fs, N, V) ).
ccl_fr_frame([F|Fs], N, F1) :- ( ccl_fr_in(F, N, _) -> F1 = F ; ccl_fr_frame(Fs, N, F1) ).
%% a frame's entries as a list, the newest first, their count, and every scope's lists
ccl_fr_list(fr(Cs, _, L), Es) :- ( Cs == [] -> Es = L ; ccl_fr_chunks(Cs, R), append(L, R, Es) ).
ccl_fr_chunks([], []).
ccl_fr_chunks([C|Cs], Es) :- atom_concat('$ccl_frc:', C, K), nb_getval(K, L), ccl_fr_chunks(Cs, R), append(L, R, Es).
ccl_fr_lists([], []).
ccl_fr_lists([F|Fs], [L|Ls]) :- ccl_fr_list(F, L), ccl_fr_lists(Fs, Ls).
ccl_tabs_reset :- ccl_tab_reset('$ccl_gscope'), ccl_tab_reset('$ccl_typedefs'), ccl_tab_reset('$ccl_tags'), ccl_tab_reset('$ccl_enums'), ccl_consts_open, nb_setval('$ccl_abom', []).
%% the enumerators' entries: a name's value, and the marks beside it (above)
ccl_en_find(K, V) :- ccl_tab_find('$ccl_enums', K, V).
ccl_en_add(Es) :- ccl_tab_add('$ccl_enums', Es), ccl_nm_open('$ccl_ek:'), ccl_nm_open('$ccl_et:'), ccl_nm_open('$ccl_ecache').
%% a name the file scope's cache remembers -- found or MISSING (0.112: ccl_cached_named) -- is looked up again once it is
%% declared: as a miss it hid the declaration, as an answer it kept the type of an older one
ccl_gdeclare_recheck([]).
ccl_gdeclare_recheck([N-_|Ds]) :- ( atom(N), ccl_nm_get('$ccl_g:', N, _) -> ccl_nm_put('$ccl_g:', N, '$ccl_recheck') ; true ),
    ( atom(N), ccl_nm_get('$ccl_asm:', N, _) -> ccl_nm_put('$ccl_asm:', N, '$ccl_recheck') ; true ), ccl_gdeclare_recheck(Ds).   % and its asm label's (0.194)
%% a list of declarations into the innermost frame -- the file scope's when no frame is open
ccl_scope_add(Ds) :- ( ccl_in_block -> ccl_fr_adds('$ccl_scope', Ds) ; ccl_gdeclare(Ds) ).
ccl_note_typedef(N, T) :- ccl_tab_add('$ccl_typedefs', [N-T]), ccl_tables_changed.
ccl_note_tag(Tag, Ms0) :- ( ccl_lang(cpp) -> ccl_slim_members(Ms0, Ms) ; Ms = Ms0 ),     % C++: a class's tag without its bodies -- the table is copied whole at every lookup, and cocolog reclaims nothing
    ccl_tab_add('$ccl_tags', [Tag-Ms]), ccl_tables_changed.
%% a class's members with the bodies dropped: what the tables need (the shapes, the data members, the typedefs)
ccl_slim_members(none, none) :- !.
ccl_slim_members([], []).
ccl_slim_members([method(L, Q, R, N, Ps, V, _)|Ms], [method(L, Q, R, N, Ps, V, none)|Ms1]) :- !, ccl_slim_members(Ms, Ms1).
ccl_slim_members([ctor(L, Q, Ps, _, _)|Ms], [ctor(L, Q, Ps, [], none)|Ms1]) :- !, ccl_slim_members(Ms, Ms1).
ccl_slim_members([dtor(L, Q, _)|Ms], [dtor(L, Q, none)|Ms1]) :- !, ccl_slim_members(Ms, Ms1).
ccl_slim_members([template(L, Ps, M)|Ms], [template(L, Ps, M1)|Ms1]) :- !, ccl_slim_members([M], [M1]), ccl_slim_members(Ms, Ms1).
ccl_slim_members([friend(L, M)|Ms], [friend(L, M1)|Ms1]) :- !, ccl_slim_members([M], [M1]), ccl_slim_members(Ms, Ms1).
ccl_slim_members([M|Ms], [M|Ms1]) :- ccl_slim_members(Ms, Ms1).
%% the answer caches of ccl_typedef_of/2, ccl_tag/2 and ccl_members_layout/4 (ccl_infer), emptied when a table is written
ccl_tables_changed :-
    ccl_named_caches(Ps), ccl_forget_named(Ps),
    ccl_nm_open('$ccl_laycache'), ccl_nm_open('$ccl_esubcache'), ccl_nm_open('$ir_tcache'), ccl_nm_open('$ir_abicache'), ccl_nm_open('$ccl_ecache').
ccl_forget_named([]).
ccl_forget_named([P|Ps]) :- ccl_nm_open(P), ccl_forget_named(Ps).
%% ---- the bulk noter: a whole unit tree into the tables, each set once ------------
%% ccl_note_item/1 above is the parser's, one item at a time. Rebuilding the
%% table from units -- the checker, the lowering, an included unit's scope --
%% notes tens of thousands of items, and nb_setval/2 copies the whole list
%% every time; so the bulk noter collects first and sets each table once.
ccl_items_note(Is) :-
    nb_setval('$ccl_eretry', []), nb_setval('$ccl_blk_enums_acc', []), nb_setval('$ccl_scoped_acc', []),
    ccl_own_first(Is, Own, Incs), append(Own, Incs, Ordered),                              % THE UNIT'S OWN ITEMS FIRST, its includes' after: a name the unit DEFINES shadows a header's declaration of it (the lookup takes the first), and the C++ desugaring emits a header's inline function with its types resolved where the summary declares it raw
    ccl_collect_items(Ordered, D, [], T, [], G, [], E, []),
    ccl_scope_add(D),
    ccl_tab_add('$ccl_typedefs', T),
    ccl_tab_add('$ccl_tags', G), ccl_tables_changed,
    nb_getval('$ccl_blk_enums_acc', Bl), nb_setval('$ccl_blk_enums_acc', []), append(E, Bl, EBl), ( nb_current('$ccl_eretry', ER), memberchk(blk(_), ER) -> findall(N, ( member(N-_, E), atom(N) ), EFs), nb_setval('$ccl_efile', EFs) ; true ),   % a C block's enumerators after the file's (1.6.30)
    ccl_en_add(EBl), nb_getval('$ccl_scoped_acc', Sc), nb_setval('$ccl_scoped_acc', []), ( Sc == [] -> true ; ccl_scoped_kept(Sc, Sc1), ccl_tab_add_last('$ccl_enums', Sc1) ),   % a scoped enumeration's after all of them (1.6.194, ccl_collect_spec/5)
    ccl_enum_retries.
%% ... A UNIT OF THE PROGRAM, its named constants with it (0.195, ccl_note_own_constants/1): the passes' table (ccl_ir_units,
%% the check's own, the desugaring's after a namespace collision), never an included unit's scope, which a library header's is;
%% and the enums that name one folded again (ccl_enum_retries/0)
ccl_items_note_program(Is) :- ccl_items_note(Is), ccl_note_own_constants(Is), ccl_enum_retries.
ccl_own_first([], [], []).
ccl_own_first([I|Is], Own, [I|Incs]) :- I = include(_, _, _), !, ccl_own_first(Is, Own, Incs).
ccl_own_first([I|Is], [I|Own], Incs) :- ccl_own_first(Is, Own, Incs).
%% THE UNIT'S OWN NAMED CONSTANTS (0.195; [expr.const]/4, C23 6.6/7): a file-scope `const' object of integral or enumeration
%% type, not volatile, whose initializer is a constant expression is usable in constant expressions in C++, C23's
%% `constexpr' object -- a `const' one with the marker dropped, as the reader has it (ccl_specs) -- is a named constant, and
%% clang folds a C17 one in every such place, an array's bound, an enumerator, a bit-field's width, `_Static_assert' and a
%% case label (GNU's folding). The reader noted C23's alone, at its read, and the passes lost them when they built the table
%% again from the items (ccl_ir_units); a C++ program's were noted nowhere, so `const int K = 8; int arr[K];' at file scope,
%% `alignas(K)', `std::array<int, K>' and `case K:' read K as a variable, and C17's `enum { E = K };' stopped the read. Each is
%% noted in the unit's order, its value converted to its type, so that a later initializer folds over it (`constexpr int M =
%% K * 2;'): by the C reader as it reads the item (ccl_note_item/1) and a program's own header's (`#include "defs.h"',
%% ccl_include_constants/2), by the passes over the program's units and its own headers (ccl_items_note_program/1), and in
%% C++ one whose initializer is a constexpr call where the desugaring folds it (cpp_item/2 of a declaration). A local of
%% the name shadows it (ccl_frame_constant/3). Their table is their own ('$ccl_consts', ccl_named_constant/2): a library
%% header's are none of them -- a summary carries none, so a header read in the process would give what a summary does not
%% -- and the desugaring folds those as it did (cpp_global_const/2).
%% Each is an entry of a named table (1.6.196, ccl_nm_put/3), a floating one's of a second table too, so that it stands beside an
%% integer of its name in another namespace; '$ccl_consts' is the table's name, one that no other read has had, so that a nested
%% read's table takes nothing of its reader's and its reader's is there again after it. It was one list, written whole at each
%% constant: 1,000 of them were a million entries copied
ccl_consts_open :- ( nb_current('$ccl_consts_made', N0) -> true ; N0 = 0 ), N is N0 + 1, nb_setval('$ccl_consts_made', N), atom_concat('$ccl_const:', N, P), nb_setval('$ccl_consts', P).
ccl_consts_put(N, V) :- nb_getval('$ccl_consts', P), ccl_nm_put(P, N, V), ( V = fconst(_) -> atom_concat(P, f, F), ccl_nm_put(F, N, V) ; true ).
ccl_consts_get(N, V) :- nb_current('$ccl_consts', P), ccl_nm_get(P, N, V).
ccl_consts_float(N, E) :- nb_current('$ccl_consts', P), atom_concat(P, f, F), ccl_nm_get(F, N, fconst(E)).
ccl_note_own_constants([]).
ccl_note_own_constants([I|Is]) :- ccl_note_own_constant(I), ccl_note_own_constants(Is).
ccl_note_own_constant(declaration(_, _, base(Q, _), Vs)) :- memberchk(const, Q), \+ memberchk(volatile, Q), !, ( ccl_lang(c), memberchk(constexpr, Q) -> forall(( member(var(N0, _, _), Vs), atom(N0) ), ( nb_current('$ccl_cexprs', Cx0) -> nb_setval('$ccl_cexprs', [N0|Cx0]) ; true )) ; true ),
    forall(( member(var(N, T, E), Vs), atom(N), E \== none, ccl_is_integer(T), catch(once(ccl_const_eval(cast(T, E), V)), _, fail) ),
           ccl_consts_put(N, V)),
    forall(( member(var(N, T, E), Vs), atom(N), E \== none, ( ccl_lang(cpp) -> memberchk(constexpr, Q) ; true ), catch(( ccl_resolve_type(T, RT), ccl_is_float(RT) ), _, fail) ),   % ... and a floating one's initializer, fconst(E), which the narrowing's fold reads (1.6.89, cpp_fp_fold/2): in C++ a constexpr one's alone, [expr.const]/4, and in C a const one's, which an array's bound folds as GNU's extension (1.6.90, ck_runtime_term/2)
           ccl_consts_put(N, fconst(E))),
    ( ccl_lang(c) -> forall(( member(var(N, T, init(Items)), Vs), atom(N), ccl_agg_struct(T) ),   % ... and in C a structure's, its members named constants (0.257, ccl_const_agg/3)
                            ccl_consts_put(N, agg(T, Items))) ; true ).
ccl_note_own_constant(namespace(_, _, Is)) :- !, ccl_note_own_constants(Is).
ccl_note_own_constant(extern_c(_, Is)) :- !, ccl_note_own_constants(Is).
ccl_note_own_constant(include(_, Spec, R)) :- !, ccl_include_constants(Spec, R).
ccl_note_own_constant('$splice'(Is)) :- !, ccl_note_own_constants(Is).
ccl_note_own_constant(_).
%% a program's own header, `#include "defs.h"', is the program's: its named constants are, and its own headers'
ccl_include_constants(local(_), file(_, _, U)) :- ( U = unit(Is) ; U = partial(unit(Is), _, _) ), !, ccl_note_own_constants(Is).
ccl_include_constants(_, _).
%% A C BLOCK'S NAMED CONSTANT (0.195; C23 6.7.1, 6.6/7): a `constexpr' object declared in a block is a constant in its block
%% alone -- `constexpr int N = 4;' then `int a[N];' an array of 4, not a VLA, `case N:', `static_assert(N == 4)', an
%% enumerator `E = N + 1' -- so its value is an entry of the frame that declares it, `'$cv'(N)-V', which leaves with the
%% frame (ccl_frame_constant/3). The reader, the check and the lowering each declare a block's locals in their own frames,
%% and each notes it after the declaration (ccl_note_item/1, ck_stmt/3, ir_stmt_/1). The reader noted it in the file's
%% table, where it stayed after its block; a C17 `const' local is no constant. The answer caches are emptied where such a
%% constant comes and where its frame goes (ccl_scope_pop/0): the type `arr(id(N), int)' is another type in another block
%% (`ir_type/2' kept `[4 x i32]' for a second block's N of 7).
ccl_note_block_constants(base(Q, _), Vs) :- memberchk(constexpr, Q), \+ memberchk(volatile, Q), ccl_lang(c), !,
    forall(( member(var(N, T, E), Vs), atom(N), E \== none, ccl_is_integer(T), catch(once(ccl_const_eval(cast(T, E), V)), _, fail) ),
           ccl_declare('$cv'(N), V)),
    forall(( member(var(N, T, init(Items)), Vs), atom(N), ccl_agg_struct(T) ), ccl_declare('$cv'(N), agg(T, Items))),   % a structure's (0.257, ccl_const_agg/3)
    ccl_tables_changed.
ccl_note_block_constants(_, _).
%% ... AND A BLOCK'S CONST OBJECT FOLDS WHERE A CONSTANT IS ASKED (1.6.196; C17 6.6/10, GNU's folding, as clang has it): `const int n = 3;' in a
%% block, then an enumerator `E = n', a bit-field's width, a static assertion, a case, a static object's initializer, the bound of a member's, a
%% static's and an initialized array, `int e[n] = { 1, 2 };'. The reader puts the value in the name's place there, since the object is no constant
%% elsewhere: `int a[n];' is a variable length array still. Each was `use of undeclared identifier 'E'', `variable-sized object may not be
%% initialized' or no constant. '$cf'(N) is an entry of the frame, as '$cv'(N) is: the value under its type, or a double's literal
ccl_note_block_folds(base(Q, _), Vs) :- ccl_lang(c), memberchk(const, Q), \+ memberchk(volatile, Q), \+ memberchk(constexpr, Q), !,
    forall(( member(var(N, T, E0), Vs), atom(N), E0 \== none, ccl_cf(E0, E), ( E = float(_) -> ccl_is_float(T), X = E ; ccl_is_integer(T), T = base(_, S), catch(once(ccl_const_eval(cast(T, E), V)), _, fail), integer(V), X = cast(base([], S), int(V)) ) ), ccl_declare('$cf'(N), X)).
ccl_note_block_folds(_, _).
ccl_cf(E0, E) :- compound(E0), ccl_lang(c), ccl_in_block, once(ccl_id_in(E0, _)), \+ catch(ccl_const_eval(E0, _), _, fail), ccl_cf_ids(E0, E1), E1 \== E0, \+ catch(ck_runtime_term(E1, []), _, fail), !, E = E1.
ccl_cf(E, E).
ccl_cf_ids(id(N), X) :- !, ( atom(N), nb_getval('$ccl_scope', Ls), ccl_frame_with(Ls, N, F), ccl_fr_in(F, '$cf'(N), X0) -> X = X0 ; X = id(N) ).
ccl_cf_ids(X, X) :- ( \+ compound(X) ; functor(X, K, _), memberchk(K, [sizeof, sizeof_type, alignof_type, alignof_expr, str, wstr, base, ptr, fn, arr]) ), !.
ccl_cf_ids(X, Y) :- X =.. [K|As], ccl_cf_ids_l(As, Bs), Y =.. [K|Bs].
ccl_cf_ids_l([], []).
ccl_cf_ids_l([A|As], [B|Bs]) :- ccl_cf_ids(A, B), ccl_cf_ids_l(As, Bs).
ccl_cf_type(arr(B0, E0), arr(B, E)) :- !, ccl_cf(B0, B), ccl_cf_type(E0, E).
ccl_cf_type(T, T).
ccl_cf_vars(_, Ds, Ds) :- \+ ccl_lang(c), !.
ccl_cf_vars(_, [], []).
ccl_cf_vars(Sto, [V0|Ds0], [V|Ds]) :-
    (   V0 = var(N, T0, I0), ( memberchk(Sto, [static, extern]) -> ccl_cf_init(I0, I) ; I0 \== none, I0 \== init([]), I = I0 ) -> ccl_cf_type(T0, T), V = var(N, T, I)
    ;   V = V0 ), ccl_cf_vars(Sto, Ds0, Ds).
ccl_cf_init(init(Is0), init(Is)) :- !, findall(item(D, X), ( member(item(D, X0), Is0), ccl_cf_init(X0, X) ), Is).
ccl_cf_init(X0, X) :- ccl_cf(X0, X).
%% AN ARRAY'S SIZE IS FIXED WHERE IT IS DECLARED, in C (0.195; 6.7.6.2/5): a bound that names a constant -- a named constant,
%% an enumerator, a block's `constexpr' -- is folded where the declaration is read, a member's and a bit-field's width
%% too, so that a local of the name met later names nothing of the type: `int a[N];' under a block's `constexpr int N =
%% 7;' kept `arr(id(N), int)', and `sizeof a' in an inner block over `int N = 2;' read the inner N, as the layout of
%% `struct S { int a[K]; }' read a shadowing local where it was first asked. A bound that names one of the statement's
%% own declarators, or no constant (a VLA's), stays as written; C++'s are folded by the desugaring (cpp_array_bound/2).
ccl_fix_bounds(Ds0, Ds) :- ccl_lang(c), !, findall(N, member(var(N, _, _), Ds0), Own), ccl_fix_bounds_(Ds0, Own, Ds).
ccl_fix_bounds(Ds, Ds).
ccl_fix_bounds_([], _, []).
ccl_fix_bounds_([var(N, T0, E)|Ds0], Own, [var(N, T, E)|Ds]) :- !, ccl_fix_type(T0, Own, T), ccl_fix_bounds_(Ds0, Own, Ds).
ccl_fix_bounds_([D|Ds0], Own, [D|Ds]) :- ccl_fix_bounds_(Ds0, Own, Ds).
ccl_fix_type(arr(NE, E0), Own, arr(NE1, E)) :- !, ccl_fix_bound(NE, Own, NE1), ccl_fix_type(E0, Own, E).
ccl_fix_type(ptr(Q, T0), Own, ptr(Q, T)) :- !, ccl_fix_type(T0, Own, T).
ccl_fix_type(T, _, T).
ccl_fix_bound(NE, Own, int(V)) :- ccl_id_in(NE, _), \+ ( ccl_id_in(NE, X), memberchk(X, Own) ), catch(once(ccl_const_eval(NE, V)), _, fail), integer(V), V >= 0, !.
ccl_fix_bound(NE, _, NE).
ccl_fix_member(T00, B00, T, B) :- ccl_lang(c), !, ccl_cf_type(T00, T0), ccl_cf(B00, B0), ccl_fix_type(T0, [], T),
    ( ccl_id_in(B0, _), catch(once(ccl_const_eval(B0, V)), _, fail), integer(V) -> B = int(V) ; B = B0 ).
ccl_fix_member(T, B, T, B).
ccl_id_in(id(X), X) :- !, atom(X).
ccl_id_in(T, X) :- compound(T), T =.. [_|As], member(A, As), ccl_id_in(A, X).
%% A BOUND THAT FOLDS AND IS NO CONSTANT EXPRESSION (1.6.183; C17 6.6/6, 6.7.6.2/2, clang's `variable length array folded to
%% constant array as an extension' [-Wgnu-folding-constant]): C's array of a file's object or typedef, of a record's member,
%% or of a block's static or extern object, whose bound folds through what an integer constant expression of C holds not -- a
%% const object's name (`int a[n];' over `const int n = 3;'), a floating value that is no cast's own literal (`(int)(1.5 * 2)',
%% `(int)-2.5'), a comma, an address -- is clang's array of that size, with its word at the declarator's name, one a
%% declarator. The read notes each, f(File, Line, Name), the program's own text alone, and the unit keeps them as its item
%% '$gnu_folds' before '$expansions' (ccl_unit/3), so that a kept read says them too; the lowering says them (ir_fold_warn/3).
%% A block's own array of that bound is a variable length array and a parameter's a pointer, which say nothing. The array
%% was taken with no word
ccl_fold_notes(L, Ds) :- ccl_lang(c), \+ nb_current('$ccl_lib_unit', yes), integer(L), nb_current('$ccl_file', F), atom(F), \+ catch(ir_hdr_lib_path(F), _, fail), !,
    forall(( member(var(N, T, _), Ds), atom(N), ccl_fold_type(T) ), ccl_gnu_note(f(F, L, N))).   % a bound's commas noted before, where it was read (1.6.184, ccl_comma_at/3)
ccl_fold_notes(_, _).
%% ... A BLOCK'S STATIC OR EXTERN OBJECT'S (1.6.184): clang says its fold as it reads the declarator, and the function's words
%% that its body's end says -- a comma's, a conversion's, each by DiagRuntimeBehavior -- after it, the bound's commas among them:
%% g(File, Line, Name, ItemLine), said before the first word of the function's lines
ccl_block_folds(L, Ds) :- ccl_lang(c), \+ nb_current('$ccl_lib_unit', yes), integer(L), nb_current('$ccl_file', F), atom(F), \+ catch(ir_hdr_lib_path(F), _, fail), nb_current('$ccl_top_line', TL), integer(TL), !,
    forall(( member(var(N, T, _), Ds), atom(N), ccl_fold_type(T) ), ccl_gnu_note(g(F, L, N, TL))).
ccl_block_folds(L, Ds) :- ccl_fold_notes(L, Ds).
ccl_folds_here(L, Ds) :- ( ccl_in_block -> ccl_block_folds(L, Ds) ; ccl_fold_notes(L, Ds) ).   % a member's and a compound literal's, by where it stands
%% ... AND A STATIC OBJECT'S INITIALIZER IN A BLOCK (1.6.185): the lowering folds it and says no word of it, so the read notes its
%% commas and its logical operators' constants as a file's object's (ccl_comma_at/4); its `_Alignof' the lowering's walk says. In
%% C++ one that folds alone: another is the run time's, which the lowering lowers and says
%% C++'S OPERANDS THAT ARE NOT EVALUATED (1.6.196; clang++'s -Wunevaluated-expression at each of sizeof, alignof, noexcept, decltype and typeid): a step or an
%% assignment of a scalar, a new, a delete or a throw in one is `expression with side effects has no effect in an unevaluated context' at the read; a
%% class's operator is a call, which may have none, an operand that a template's parameter types says nothing, and an inner such operand its own word alone
ccl_uneval_cpp(E, L, S) :- ( ccl_lang(cpp), compound(E), \+ nb_current('$ccl_lib_unit', yes), integer(L), nb_current('$ccl_file', F), atom(F), \+ catch(ir_hdr_lib_path(F), _, fail), ccl_cpp_effect(E), \+ ( ccl_use_in_tmpl, ccl_cpp_unknown_in(E) ) -> ccl_word_put([uneval_side(none, none, none)], F, L, S, 6000) ; true ).
ccl_cpp_effect(E) :- compound(E), \+ is_list(E), functor(E, K, A), \+ memberchk(K, [sizeof, sizeof_type, sizeof_pack, alignof_expr, alignof_type, noexcept_expr, decltype_expr, decltype, typeid, lambda, base, ptr, arr, ref, rref, fn, str]),
    (   memberchk(K, [new, new_brace, new_array, new_at, new_default, delete, delete_array, throw]) -> true
    ;   memberchk(K-A, [assign-3, preinc-1, predec-1, postinc-1, postdec-1]), ( K == assign -> arg(2, E, X) ; arg(1, E, X) ), catch(( ccl_type_of(X, T0), T0 \== unknown, ccl_resolve_type(T0, T), ir_us_scalar(T) ), _, fail) -> true
    ;   E =.. [_|As], member(B, As), ( is_list(B) -> member(C, B), ccl_cpp_effect(C) ; ccl_cpp_effect(B) ) ), !.
ccl_cpp_effect(item(_, V)) :- ccl_cpp_effect(V).
ccl_cpp_unknown_in(E) :- ck_sub_term(X, E), compound(X), X = id(N), atom(N), \+ ( catch(ccl_type_of(X, T0), _, fail), T0 \== unknown, \+ ccl_dependent_type(T0) ), !.
%% C++'S DEPRECATED TYPEDEF, ALIAS, CLASS, ENUMERATION, ENUMERATOR AND MEMBER (1.6.196; [dcl.attr.deprecated], GCC's `deprecated'): each use is clang++'s `'old_t' is deprecated: use
%% new' with the note `'old_t' has been explicitly marked deprecated here'. A file's tokens are scanned once, before they are parsed (ccl_cdep_scan/1), where one of them is the
%% attribute's word: cd(Kind, Name, Own, Line, Words, File, Note), Kind type, tag, enumr(Enum, How) or member(Class), Own the scopes that hold it, Note the name that the note has, an
%% enumeration's under its enumerators. The parse asks the table where it takes a name as a type, a value, a member or a path (ccl_cdep_type/2 and its kin), and the word is a note of
%% the read by the token's place, so that a road that is read again says it once. An item that is itself deprecated, and a member of a deprecated class defined out of it, say none
%% (ccl_cdep_filter/2), as clang asks the use's context. An object's is the lowering's (ir_deprecated_use/3), and a function's, a member function's among them, the desugaring's, which knows
%% the overload that the call chose; the driver sets the words of a line that has both kinds in the line's order (dr_dt_sort/3)
ccl_cdep_scan(Ts) :- ( ccl_lang(cpp), \+ nb_current('$ccl_lib_unit', yes), nb_current('$ccl_file', F), atom(F), \+ catch(ir_hdr_lib_path(F), _, fail) -> ( nb_current('$ccl_cdep_files', Fs) -> true ; Fs = [] ),
        ( memberchk(F, Fs) -> true ; ( memberchk(tok(id, deprecated, _), Ts) ; memberchk(tok(id, '__deprecated__', _), Ts) ) -> nb_setval('$ccl_cdep_files', [F|Fs]), ccl_cds(Ts, [], [], F, [], Ds), ( nb_current('$ccl_cdeps', Ds0) -> true ; Ds0 = [] ), append(Ds, Ds0, Ds1), nb_setval('$ccl_cdeps', Ds1) ; true ) ; true ).
ccl_cdep_on :- nb_current('$ccl_cdeps', Ds), Ds = [_|_], \+ nb_current('$ccl_lib_unit', yes).
%% ... the scan: H the declaration's tokens so far, the last one first, St the scopes, innermost first
ccl_cds([], _, _, _, Ds, Ds).
ccl_cds(Ts, H, St, F, Ds0, Ds) :- ccl_cds_attr(Ts, Dep, R), !, ( Dep = d(L, M) -> ccl_cds_marks(H, R, St, L, M, F, Ds1), append(Ds1, Ds0, Ds2) ; Ds2 = Ds0 ), ccl_cds(R, H, St, F, Ds2, Ds).
ccl_cds([tok(p, '{', _)|R], H, St, F, Ds0, Ds) :- !, reverse(H, Hf), ( ccl_cds_scope(Hf, Sc) -> true ; Sc = other ), ( Sc = cls(C), ccl_cds_bases(Hf, Bs), Bs \== [] -> Ds1 = [cd(bases(Bs), C, [], 0, none, F, C)|Ds0] ; Ds1 = Ds0 ), ( Sc = cls(Cn), St = [So|_], ( So == other ; So = hid(_, _) ), Hf = [tok(_, _, Lh)|_] -> St1 = [Sc, hid(Cn, Lh)|St] ; St1 = [Sc|St] ), ccl_cds(R, [], St1, F, Ds1, Ds).
ccl_cds([tok(p, '}', L)|R], _, St, F, Ds0, Ds) :- !, ccl_cds_pop(St, L, F, St1, Ds0, Ds1), ccl_cds(R, [], St1, F, Ds1, Ds).
ccl_cds([tok(p, ';', _)|R], H, St, F, Ds0, Ds) :- !, ( append(Nr, [tok(kw, namespace, _), tok(kw, using, _)], H) -> reverse(Nr, Nf), findall(N, member(tok(id, N, _), Nf), P), H = [tok(_, _, L)|_], Ds1 = [cd(using, P, [], L, none, F, none)|Ds0] ; Ds1 = Ds0 ), ( St = [Sc|_], ( Sc == other ; Sc = hid(_, _) ), reverse(H, Hf), ccl_cds_hides(Hf, N1, L1) -> St1 = [hid(N1, L1)|St] ; St1 = St ), ( ccl_cds_aliased(H, St1, F, Ds1, As) -> append(As, Ds1, Ds2) ; Ds2 = Ds1 ), ccl_cds(R, [], St1, F, Ds2, Ds).
ccl_cds([tok(K, _, _)|R], [], St, F, Ds0, Ds) :- \+ memberchk(K, [id, kw, p, str, int]), !, ccl_cds(R, [], St, F, Ds0, Ds).   % a directive's token
ccl_cds([tok(p, ':', _)|R], [tok(kw, K, _)], St, F, Ds0, Ds) :- memberchk(K, [public, private, protected]), !, ccl_cds(R, [], St, F, Ds0, Ds).
ccl_cds([tok(p, ',', _)|R], _, St, F, Ds0, Ds) :- St = [enum(_, _)|_], !, ccl_cds(R, [], St, F, Ds0, Ds).
ccl_cds([T|R], H, St, F, Ds0, Ds) :- ( H == [], St = [enum(En, How)|St1], T = tok(id, N, _), member(cd(tag, En, Own, L, M, F1, _), Ds0), F1 == F, ccl_cds_path(St1, P), Own == P -> append(Ds0, [cd(enumr(En, How), N, P, L, M, F, En)], Ds1) ; Ds1 = Ds0 ), ccl_cds(R, [T|H], St, F, Ds1, Ds).
%% ... an attribute list, `[[...]]' or `__attribute__((...))', with the word's line and words where it holds the word
ccl_cds_attr([tok(p, '[', _), tok(p, '[', _)|R0], Dep, R) :- ccl_cds_close(R0, 2, In, R), ccl_cds_word(In, Dep).
ccl_cds_attr([tok(id, A, _), tok(p, '(', _)|R0], Dep, R) :- memberchk(A, ['__attribute__', '__attribute']), ccl_cds_close(R0, 1, In, R), ccl_cds_word(In, Dep).
ccl_cds_close([T|Ts], N, In, R) :- ( T = tok(p, P, _), memberchk(P, ['(', '[']) -> N1 is N + 1 ; T = tok(p, P, _), memberchk(P, [')', ']']) -> N1 is N - 1 ; N1 = N ), ( N1 =:= 0 -> In = [], R = Ts ; In = [T|In1], ccl_cds_close(Ts, N1, In1, R) ).
ccl_cds_word(In, d(L, M)) :- append(_, [tok(id, W, L)|R], In), ccl_deprecated_word(W), !, ( R = [tok(p, '(', _), tok(str, Cs, _)|R1], ccl_dep_msg(R1, Cs, Cs1, _) -> atom_codes(M, Cs1) ; M = none ).
ccl_cds_word(_, none).
%% ... what the braces after a declaration's head open
ccl_cds_scope([tok(kw, inline, _)|Hf], Sc) :- !, ccl_cds_scope(Hf, Sc).
ccl_cds_scope([tok(kw, namespace, _)|Hf], ns(P)) :- !, findall(N, member(tok(id, N, _), Hf), P).
ccl_cds_scope([tok(_, extern, _), tok(str, _, _)], ns([])) :- !.
ccl_cds_scope([tok(kw, template, _), tok(p, '<', _)|Hf], Sc) :- !, ccl_cds_angle(Hf, 1, Hf1), ccl_cds_scope(Hf1, Sc).
ccl_cds_scope(Hf, Sc) :- append(_, [tok(kw, K, _)|R], Hf), memberchk(K, [struct, class, union, enum]), !, \+ memberchk(tok(p, '=', _), Hf),
    (   K == enum -> ( R = [tok(kw, K2, _)|R1], memberchk(K2, [class, struct]) -> How = scoped ; R1 = R, How = plain ), ( R1 = [tok(id, N, _)|_] -> true ; N = anon ), Sc = enum(N, How)
    ;   R = [tok(id, N, _)|R1], ( append(Pre, [tok(p, ':', _)|_], R1) -> true ; Pre = R1 ), \+ memberchk(tok(p, '(', _), Pre) -> Sc = cls(N) ).
ccl_cds_angle([T|Ts], N, R) :- ( T = tok(p, '<', _) -> N1 is N + 1 ; T = tok(p, '>', _) -> N1 is N - 1 ; T = tok(p, '>>', _) -> N1 is N - 2 ; N1 = N ), ( N1 =< 0 -> R = Ts ; ccl_cds_angle(Ts, N1, R) ).
ccl_cds_path(St, P) :- \+ memberchk(other, St), reverse(St, St1), findall(X, ( member(S, St1), ( S = ns(Q), member(X, Q) ; S = cls(X) ) ), P).
%% ... a block's alias or typedef, which hides the file's deprecated type of its name from its line to the block's end
ccl_cds_hides([tok(kw, using, _), tok(id, N, L), tok(p, '=', _)|_], N, L) :- !.
ccl_cds_hides([tok(kw, using, L)|Hf], N, L) :- !, append(_, [tok(p, '::', _), tok(id, N, _)], Hf).
ccl_cds_hides([tok(kw, typedef, L)|Hf], N, L) :- append(Hf, [tok(p, ';', 0)], Hf1), ccl_cds_tdname(Hf1, N).
%% ... a using of a deprecated name, `using n::B;', and a typedef and an alias of a deprecated class or enumeration, whose uses have its note
ccl_cds_aliased([tok(id, N, _), tok(p, '::', _)|H], St, _, Ds0, As) :- append(P, [tok(kw, using, _)], H), \+ memberchk(tok(p, '=', _), P), findall(X, member(tok(id, X, _), P), P1), P1 = [_|_], reverse(P1, Own),
    member(cd(K, N, Own0, L, M, F0, NN), Ds0), memberchk(K, [type, tag, talias]), ( Own0 == Own -> true ; append(_, Own, Own0) ), !,
    ( ccl_cds_path(St, Pn) -> As = [cd(K, N, Pn, L, M, F0, NN)] ; St = [hid(N, L0)|_] -> As = [cd(utype(L0), N, [], L, M, F0, NN)] ).
ccl_cds_aliased([tok(id, N, _)|H0], St, _, Ds0, [A]) :- append(H, [tok(kw, typedef, _)], H0), !, ccl_cds_plain(H), H = [tok(id, B, _)|_], ccl_cds_named_by(B, N, St, Ds0, A).
ccl_cds_aliased([tok(id, B, LB)|H0], St, _, Ds0, [A]) :- append(H, [tok(p, '=', _), tok(id, N, _), tok(kw, using, _)], H0), ccl_cds_plain([tok(id, B, LB)|H]), ccl_cds_named_by(B, N, St, Ds0, A).
ccl_cds_named_by(B, N, St, Ds, A) :- member(cd(K, B, _, L, M, F, NN), Ds), memberchk(K, [tag, talias, utype(_)]), !, ( ccl_cds_path(St, P) -> A = cd(talias, N, P, L, M, F, NN) ; St = [hid(N, L0)|_], A = cd(utype(L0), N, [], L, M, F, NN) ).   % a file's, a class's, or a block's
ccl_cds_plain(H) :- \+ ( member(T, H), \+ T = tok(id, _, _), \+ T = tok(p, '::', _), \+ ( T = tok(kw, W, _), memberchk(W, [const, volatile, struct, class, enum, union]) ) ).
ccl_cds_pop([hid(N, L0)|St], L, F, St1, Ds0, Ds) :- !, ccl_cds_pop(St, L, F, St1, [cd(hide(L0, L), N, [], L0, none, F, N)|Ds0], Ds).
ccl_cds_pop([_|St], _, _, St, Ds, Ds) :- !.
ccl_cds_pop([], _, _, [], Ds, Ds).
%% ... a function's declaration at namespace scope: its name after a type and its parameters' tokens, by which an overload that is not deprecated is told
%% ... a class's bases, each by its last name before a template's arguments
ccl_cds_bases(Hf, Bs) :- append(_, [tok(p, ':', _)|R], Hf), !, ccl_cds_base(R, 0, none, Bs).
ccl_cds_base([], _, B, Bs) :- ( B == none -> Bs = [] ; Bs = [B] ).
ccl_cds_base([tok(p, ',', _)|R], 0, B, Bs) :- !, ( B == none -> Bs = Bs1 ; Bs = [B|Bs1] ), ccl_cds_base(R, 0, none, Bs1).
ccl_cds_base([tok(id, N, _)|R], 0, _, Bs) :- !, ccl_cds_base(R, 0, N, Bs).
ccl_cds_base([T|R], D, B, Bs) :- ( T = tok(p, '<', _) -> D1 is D + 1 ; T = tok(p, '>', _) -> D1 is D - 1 ; T = tok(p, '>>', _) -> D1 is D - 2 ; D1 = D ), ccl_cds_base(R, D1, B, Bs).
%% ... what the attribute marks, by where it stands
ccl_cds_marks([tok(kw, K, _)|H], R, St, L, M, F, Ds) :- memberchk(K, [union, enum, struct, class, namespace]), !, ( ccl_cds_skip(R, [tok(id, N, _)|_]), ccl_cds_path(St, P), \+ ( H = [tok(kw, friend, _)|_] ) -> ( K == namespace -> Kd = ns ; K \== enum, last(H, tok(kw, template, _)) -> Kd = ttag ; Kd = tag ), Ds = [cd(Kd, N, P, L, M, F, N)] ; Ds = [] ).
ccl_cds_marks(H, _, [enum(En, How)|St], L, M, F, Ds) :- !, ( H = [tok(id, N, _)], ccl_cds_path(St, P) -> Ds = [cd(enumr(En, How), N, P, L, M, F, N)] ; Ds = [] ).
ccl_cds_marks([tok(id, N, _), tok(kw, using, _)|_], _, St, L, M, F, Ds) :- !, ( ccl_cds_path(St, P) -> Ds = [cd(type, N, P, L, M, F, N)] ; Ds = [cd(btype, N, [], L, M, F, N)] ).
ccl_cds_marks(H, R0, St, L, M, F, Ds) :- ccl_cds_path(St, P), !, ccl_cds_skip(R0, R), reverse(H, Hf), ccl_cds_until(R, Rd), append(Hf, Rd, All),
    (   memberchk(tok(kw, typedef, _), All) -> ( ccl_cds_tdname(All, N) -> Ds = [cd(type, N, P, L, M, F, N)] ; Ds = [] )
    ;   St = [cls(C)|_], \+ memberchk(tok(kw, friend, _), All) -> ccl_cds_named(H, Hf, Rd, All, Ns), findall(cd(K, N, P, L, M, F, N), ( member(N, Ns), N \== C, ( ccl_cds_params(N, All, _) -> K = method(C) ; K = member(C) ) ), Ds)
    ;   \+ ( St = [S1|_], S1 \= ns(_) ), All = [T1|_], \+ T1 = tok(kw, template, _), \+ memberchk(tok(kw, friend, _), All) -> ccl_cds_named(H, Hf, Rd, All, Ns),
        findall(cd(fn(Ps), N, P, L, M, F, N), ( member(N, Ns), ccl_cds_params(N, All, Ps) ), Ds)
    ;   Ds = [] ).
ccl_cds_marks(H, R0, _, L, M, F, [cd(btype, N, [], L, M, F, N)]) :- ccl_cds_skip(R0, R), reverse(H, Hf), ccl_cds_until(R, Rd), append(Hf, Rd, All), memberchk(tok(kw, typedef, _), All), ccl_cds_tdname(All, N), !.   % a block's typedef
ccl_cds_marks(_, _, _, _, _, _, []).
%% ... the names: the next declarator's after a comma, the last one's before the attribute, or each one's where the attribute stands before the first
ccl_cds_named([tok(p, ',', _)|_], _, Rd, _, Ns) :- !, ccl_cds_names(Rd, 0, some, Ns0), ( Ns0 = [N|_] -> Ns = [N] ; Ns = [] ).
ccl_cds_named(_, Hf, _, All, Ns) :- ( ccl_cds_names(Hf, 0, none, Ns1), Ns1 \== [] -> last(Ns1, N1), Ns = [N1] ; ccl_cds_names(All, 0, none, Ns) ).
ccl_cds_params(N, All, Ps) :- append(_, [tok(id, N, _), tok(p, '(', _)|R], All), !, ccl_cds_close(R, 1, In, _), ccl_cds_ptypes(In, Ps).
%% ... a parameter list by its types' tokens, each parameter's name and default argument left out
ccl_cds_ptypes([], []) :- !.
ccl_cds_ptypes(In, [Ws|Ps]) :- ccl_cds_param(In, 0, P0, R), ( append(P1, [tok(p, '=', _)|_], P0) -> true ; P1 = P0 ), ( append(P2, [T, tok(id, _, _)], P1), P2 \== [], \+ ( T = tok(p, '::', _) ; T = tok(kw, _, _), P2 == [] ) -> append(P2, [T], P3) ; P1 = [T, tok(id, _, _)], T \= tok(p, _, _), \+ ( T = tok(kw, K, _), memberchk(K, [const, volatile, struct, class, union, enum, typename]) ) -> P3 = [T] ; P3 = P1 ), findall(W, member(tok(_, W, _), P3), Ws), ccl_cds_ptypes(R, Ps).
ccl_cds_param([], _, [], []).
ccl_cds_param([tok(p, ',', _)|R], 0, [], R) :- !.
ccl_cds_param([T|Ts], D, [T|P], R) :- ( T = tok(p, X, _), memberchk(X, ['(', '[', '{', '<']) -> D1 is D + 1 ; T = tok(p, X, _), memberchk(X, [')', ']', '}', '>']) -> D1 is D - 1 ; T = tok(p, '>>', _) -> D1 is D - 2 ; D1 = D ), ccl_cds_param(Ts, D1, P, R).
ccl_cds_skip(R, R2) :- ccl_cds_attr(R, _, R1), !, ccl_cds_skip(R1, R2).
ccl_cds_skip(R, R).
ccl_cds_until([], []).
ccl_cds_until([T|_], [tok(p, ';', 0)]) :- T = tok(p, P, _), memberchk(P, [';', '{', '}']), !.
ccl_cds_until(Ts, Rs) :- ccl_cds_attr(Ts, _, R), !, ccl_cds_until(R, Rs).
ccl_cds_until([T|Ts], [T|Rs]) :- ccl_cds_until(Ts, Rs).
ccl_cds_tdname(All, N) :- append(_, [tok(p, '(', _), tok(p, '*', _), tok(id, N, _), tok(p, ')', _)|_], All), !.
ccl_cds_tdname(All, N) :- append(_, [tok(id, N, _), tok(p, E, _)|_], All), memberchk(E, [';', '[', ',']), !.
%% ... the names that a member declaration declares: a name after a type and before `(', `;', `=', `,', `[' or `:', at no parenthesis's nor template argument's depth
ccl_cds_names([], _, _, []).
ccl_cds_names([tok(id, N, _)], 0, Pv, Ns) :- !, ( Pv \== none -> Ns = [N] ; Ns = [] ).   % the attribute follows the name
ccl_cds_names([tok(id, N, _), tok(p, P, _)|Ts], 0, Pv, Ns) :- Pv \== none, memberchk(P, ['(', ';', '=', ',', '[', ':']), !, ( P == '(' -> Ns = [N] ; P == ';' -> Ns = [N] ; Ns = [N|Ns1], ccl_cds_names([tok(p, P, 0)|Ts], 0, N, Ns1) ).
ccl_cds_names([T|Ts], D, _, Ns) :- ( T = tok(p, P, _), ( memberchk(P, ['(', '[', '{']) ; P == '<' ) -> D1 is D + 1 ; T = tok(p, P, _), ( memberchk(P, [')', ']', '}']) ; P == '>' ) -> D1 is D - 1 ; T = tok(p, '>>', _) -> D1 is D - 2 ; D1 = D ), ccl_cds_names(Ts, D1, some, Ns).
%% ... the uses: a name as a type, an elaborated one too; a bare name as a value; a path; a member of an object
ccl_cdep_type(_, [_, tok(p, X, _)|_]) :- memberchk(X, [':', '::']), !.   % a label, and a path's segment, which the path says
ccl_cdep_type(N, S) :- atom(N), ccl_cdep_on, nb_getval('$ccl_cdeps', Ds), member(cd(btype, N, _, L, M, F, NN), Ds), S = [tok(_, _, LU)|_], integer(LU), LU >= L, member(cd(hide(L0, L1), N, _, _, _, F0, _), Ds), F0 == F, L >= L0, LU =< L1, !, ccl_cdep_put(N, M, at(L, NN, typedef), F, S).
ccl_cdep_type(N, S) :- atom(N), ccl_cdep_on, nb_getval('$ccl_cdeps', Ds), member(cd(utype(L0), N, _, L, M, F, NN), Ds), S = [tok(_, _, LU)|_], integer(LU), member(cd(hide(L0, L1), N, _, _, _, F, _), Ds), LU >= L0, LU =< L1, \+ ( member(cd(hide(L2, L3), N, _, _, _, F, _), Ds), L2 > L0, LU >= L2, LU =< L3 ), !, ccl_cdep_put(N, M, at(L, NN, typedef), F, S).   % ... a block's using of it, but where an inner declaration hides it
ccl_cdep_type(N, S) :- ( atom(N), ccl_cdep_on, nb_getval('$ccl_cdeps', Ds), member(cd(K, N, Own, L, M, F, NN), Ds), memberchk(K, [type, tag, talias]), ccl_cdep_seen(Own), \+ ccl_cdep_hidden(N, S, Ds), \+ ( K == tag, ccl_cdep_within(N) ) -> ccl_cdep_put(N, M, at(L, NN, typedef), F, S) ; true ).   % not the name that a class gets of its deprecated base
ccl_cdep_hidden(N, [tok(_, _, L)|_], Ds) :- integer(L), nb_current('$ccl_file', F), member(cd(hide(L0, L1), N, _, _, _, F0, _), Ds), F0 == F, integer(L0), integer(L1), L >= L0, L =< L1, !.
ccl_cdep_elab(N, T, S0, S, S) :- ( arg(2, T, none), \+ ( S = [tok(p, P, _)|_], memberchk(P, [';', '{', ':']) ) -> ( atom(N) -> ccl_cdep_type(N, S0) ; ccl_cdep_path(N, S0) ) ; true ).   % `struct C c;', no declaration of C alone
ccl_cdep_value(N, S) :- ( atom(N), ccl_cdep_on, nb_getval('$ccl_cdeps', Ds), member(cd(K, N, Own, L, M, F, NN), Ds), \+ ( K \= member(_), nb_current('$ccl_cls_frame', f(CFs)), memberchk(N, CFs) ), ( K = enumr(_, plain), ccl_cdep_seen(Own) ; K = member(C), ccl_cdep_within(C) ), \+ ccl_local_variable(N) -> ccl_cdep_put(N, M, at(L, NN, enumerator), F, S) ; true ).
ccl_cdep_path(scoped(Path0, N0), S) :- ccl_cdep_on, !, ( N0 = tmpl(N, _) -> true ; N = N0 ), findall(G, ( member(G, Path0), atom(G), G \== global ), Path), nb_getval('$ccl_cdeps', Ds),
    forall(( nth1(I, Path, G), member(cd(K, G, _, L, M, F, NN), Ds), memberchk(K, [type, tag, talias, ns]), \+ ( K == tag, I =:= 1, ccl_cdep_within(G) ) ), ( J is 6900 + I, ccl_cdep_put(G, M, at(L, NN, typedef), F, S, J) )),   % each segment its own word, then the last name's
    ( N0 = tmpl(_, _) -> ccl_cdep_path(N0, S) ; true ),
    ( atom(N), N == N0, Path \== [], last(Path, C), member(cd(K1, N, Own, L1, M1, F1, N1), Ds), ( K1 = enumr(C, _) ; append(_, [C], Own), \+ K1 = fn(_), \+ K1 = method(_) ; K1 = member(B), ccl_cdep_derives(C, B, 8) ) -> ccl_cdep_put(N, M1, at(L1, N1, enumerator), F1, S, 7001) ; true ).
ccl_cdep_path(tmpl(N, As), S) :- atom(N), ccl_cdep_on, nb_getval('$ccl_cdeps', Ds), member(cd(K, N, Own, L, M, F, _), Ds), ( K = type, NT = N ; K = ttag, \+ ccl_use_in_tmpl, is_list(As), catch(ccl_cdep_targs(As, Ts), _, fail), atomic_list_concat(Ts, ', ', TT), atomic_list_concat([N, '<', TT, '>'], NT) ), ccl_cdep_seen(Own), !,
    ccl_cdep_put(NT, M, at(L, NT, typedef), F, S, 7002).   % a class template's instance by its name with its arguments, an alias template's by its own
ccl_cdep_path(_, _).
ccl_cdep_ns(Q, S) :- ( atom(Q) -> ccl_cdep_path(scoped([Q], none), S) ; ccl_cdep_path(Q, S) ).
ccl_cdep_targs([], []).
ccl_cdep_targs([A|As], [T|Ts]) :- ( A = int(V) -> T = V ; ccl_cdep_targ(A, T) ), ccl_cdep_targs(As, Ts).
ccl_cdep_targ(base(_, [typedef(tmpl(N, As))]), T) :- !, atom(N), ccl_cdep_targs(As, Ts), atomic_list_concat(Ts, ', ', TT), atomic_list_concat([N, '<', TT, '>'], T).
ccl_cdep_targ(A, T) :- A = base([], _), ccl_resolve_type(A, base([], [enum(T, _)])), atom(T), T \== anon, !.   % C++'s name alone, `W<E>'
ccl_cdep_targ(A, T) :- ( A = base(_, _) ; A = ptr(_, _) ), ccl_resolve_type(A, R), R \= base(_, [typedef(_)]), ir_type_text(R, T).
ccl_cdep_member(A, How, N, S) :- ( atom(N), ccl_cdep_on, nb_getval('$ccl_cdeps', Ds), \+ \+ member(cd(member(_), N, _, _, _, _, _), Ds), catch(ccl_cdep_class(A, How, C), _, fail), member(cd(member(B), N, _, L, M, F, NN), Ds), ccl_cdep_derives(C, B, 8) -> ccl_cdep_put(N, M, at(L, NN, member), F, S) ; true ).
%% ... and a data member that a braced list gives a value by its place, `S s{1, 2}', at the item's line
ccl_cdep_items(T, Init, S) :- ( ccl_cdep_on, nonvar(Init), Init = init(Is), Is = [_|_], nb_getval('$ccl_cdeps', Ds), \+ \+ member(cd(member(_), _, _, _, _, _, _), Ds), catch(ccl_cdep_tag(T, C), _, fail), \+ \+ member(cd(member(C), _, _, _, _, _, _), Ds), \+ member(cd(bases(_), C, _, _, _, _, _), Ds),
        catch(ccl_tag(C, Ms), _, fail), is_list(Ms), findall(N, ( member(member(MT, N, _), Ms), atom(N), \+ ( nonvar(MT), MT = static(_) ) ), Ns), append(_, [tok(p, '{', _)|S1], S) -> ccl_cdep_each(S1, Ns, C, Ds) ; true ).
ccl_cdep_each(S, [N|Ns], C, Ds) :- S = [T|_], \+ ( T = tok(p, P, _), memberchk(P, ['}', '.', '{']) ), !, ( member(cd(member(C), N, _, L, M, F, NN), Ds) -> ccl_cdep_put(N, M, at(L, NN, member), F, S) ; true ), ( ccl_cds_param(S, 0, It, R), \+ member(tok(p, ';', _), It), \+ ccl_cdep_last(It, 0) -> ccl_cdep_each(R, Ns, C, Ds) ; true ).
ccl_cdep_each(_, _, _, _).
ccl_cdep_last([tok(p, P, _)|Ts], D) :- memberchk(P, ['(', '[', '{', ')', ']', '}']), !, ( memberchk(P, ['(', '[', '{']) -> D1 is D + 1 ; D1 is D - 1 ), ( D1 < 0 -> true ; ccl_cdep_last(Ts, D1) ).
ccl_cdep_last([_|Ts], D) :- ccl_cdep_last(Ts, D).
ccl_cdep_class(this, arrow, C) :- !, nb_current('$ccl_cls_keys', Ks), member(K, Ks), K \== none, !, atomic_list_concat(Ps, '::', K), last(Ps, C).
ccl_cdep_class(call(scoped(_, tmpl(declval, [T0])), []), dot, C) :- !, ccl_cdep_strip(T0, T1), ccl_cdep_tag(T1, C).   % `std::declval<S>().d'
ccl_cdep_class(A, How, C) :- ccl_type_of(A, T0), T0 \== unknown, ccl_cdep_strip(T0, T1), ( How == arrow -> ccl_resolve_type(T1, ptr(_, T2)) ; T2 = T1 ), ccl_cdep_tag(T2, C).
ccl_cdep_strip(ref(_, T), T1) :- !, ccl_cdep_strip(T, T1).
ccl_cdep_strip(rref(_, T), T1) :- !, ccl_cdep_strip(T, T1).
ccl_cdep_strip(T, T).
ccl_cdep_tag(T, C) :- ( T = base(_, [typedef(C)]), atom(C), \+ catch(ccl_typedef_of(C, _), _, fail) -> true ; ccl_resolve_type(T, base(_, [S])), ( S = struct(C, _) ; S = union(C, _) ; S = class(C, _) ), atom(C) ), !.
ccl_cdep_within(C) :- nb_current('$ccl_cls_keys', Ks), member(K, Ks), atom(K), K \== none, atomic_list_concat(Ps, '::', K), last(Ps, C1), ccl_cdep_derives(C1, C, 8), !.
ccl_cdep_derives(C, C, _) :- !.
ccl_cdep_derives(C, B, N) :- N > 0, N1 is N - 1, nb_getval('$ccl_cdeps', Ds), member(cd(bases(Bs), C, _, _, _, _, _), Ds), member(C1, Bs), ccl_cdep_derives(C1, B, N1), !.
ccl_cdep_seen([]) :- !.
ccl_cdep_seen(Own) :- ccl_ns_path_now(P), append(Own, _, P), !.
ccl_cdep_seen(Own) :- nb_getval('$ccl_cdeps', Ds), nb_current('$ccl_file', F), memberchk(cd(using, Own, _, L, _, F, _), Ds), nb_current('$ccl_stmt_line', L1), integer(L1), integer(L), L1 >= L, !.
ccl_cdep_seen(Own) :- nb_current('$ccl_cls_keys', Ks), atomic_list_concat([''|Own], '::', K), member(K1, Ks), ( K1 == K ; last(Own, C), K1 == C ), !.
ccl_cdep_put(N, M, X, F, S) :- ccl_cdep_put(N, M, X, F, S, 7000).
ccl_cdep_put(N, M, X0, F, S, I) :- ( X0 = at(L0, NN, _), nb_current('$ccl_in_case', yes) -> X = at(L0, NN, case) ; X = X0 ), ( S = [tok(_, _, L)|_], integer(L), nb_current('$ccl_file', F0) -> ccl_word_put([deprecated(N, M, X, F)], F0, L, S, I) ; true ).
%% ... an item that is deprecated, or that defines a deprecated class's member, takes its own words out
ccl_cdep_filter(S, N) :- ( ccl_cdep_on, nb_current('$ccl_gnu_folds', Fs), is_list(Fs), length(Fs, M), K is M - N, K > 0, length(New, K), append(New, Old, Fs), member(X, New), ccl_cdep_at(X, _), ccl_cdep_less(S, New, New1)
    -> append(New1, Old, Fs1), nb_setval('$ccl_gnu_folds', Fs1) ; true ).
%% ... an item's template parameters and its function's parameters hide the file's names in it
ccl_cdep_less(S, New, New1) :- ccl_cdep_params(S, Ns), Ns \== [], member(X0, New), ccl_cdep_at(X0, _), X0 = l(_, _, deprecated(N0, _, AT0, _), _, _), \+ AT0 = at(_, _, member), memberchk(N0, Ns), !,
    findall(X, ( member(X, New), \+ ( ccl_cdep_at(X, _), X = l(_, _, deprecated(N, _, AT, _), _, _), \+ AT = at(_, _, member), memberchk(N, Ns) ) ), New2), ( ccl_cdep_less(S, New2, New1) -> true ; New1 = New2 ).
ccl_cdep_less(S, New, New1) :- ccl_cdep_own(S), !, findall(X, ( member(X, New), \+ ccl_cdep_at(X, _) ), New1).
ccl_cdep_less([tok(kw, template, _), tok(p, '<', _), tok(p, '>', _)|S], New, New1) :- !, ccl_cdep_body(S, P0), findall(X, ( member(X, New), \+ ( ccl_cdep_at(X, P), P > P0 ) ), New1).   % an explicit specialization's head says none, its body's names theirs
ccl_cdep_less(S, New, New1) :- ccl_cdep_order(S, New, New1).
%% ... a function's result says its word after its parameters', as clang holds the specifiers' words to the declarator's end
ccl_cdep_order(S, New, New1) :- ccl_cdep_paren(S, P1, P2), findall(X, ( member(X, New), ccl_cdep_at(X, P), P > P1 ), Rs), Rs \== [], findall(X, ( member(X, New), ccl_cdep_at(X, P), P =< P1, P >= P2 ), Ps), Ps \== [], !,
    findall(X, ( member(X, New), \+ ( ccl_cdep_at(X, P), P >= P2 ) ), Bs), append([Bs, Rs, Ps], New1).
ccl_cdep_params([tok(kw, template, _), tok(p, '<', _)|S], Ns) :- !, ccl_cds_angle(S, 1, S1), append(In, S1, S), findall(N, ( append(_, [T, tok(id, N, _), tok(p, P, _)|_], In), memberchk(P, [',', '>', '=', '>>']), \+ T = tok(p, '=', _) ), Ns1), ccl_cdep_params(S1, Ns2), append(Ns1, Ns2, Ns).
ccl_cdep_params([tok(p, '(', _)|S], Ns) :- !, ccl_cds_close(S, 1, In, _), append(In, [tok(p, ',', 0)], In1), findall(N, ( append(_, [T, tok(id, N, _), tok(p, P, _)|_], In1), memberchk(P, [',', '=', '[', ')']), \+ ( T = tok(p, Tp, _), memberchk(Tp, ['(', ',', '=', '<', '::']) ) ), Ns).
ccl_cdep_params([tok(p, P, _)|_], []) :- memberchk(P, ['{', ';', '}', '=']), !.
ccl_cdep_params([_|S], Ns) :- !, ccl_cdep_params(S, Ns).
ccl_cdep_params([], []).
ccl_cdep_body(S, P) :- ( S = [tok(p, B, _)|_], memberchk(B, ['{', ';']) -> length(S, P) ; S = [tok(p, '(', _)|R] -> ccl_cds_close(R, 1, _, R1), ccl_cdep_body(R1, P) ; S = [_|R], ccl_cdep_body(R, P) ).
ccl_cdep_at(l(_, _, deprecated(_, _, _, _), _-P-_, _), P) :- integer(P).
ccl_cdep_paren([tok(kw, template, _), tok(p, '<', _)|S], P1, P2) :- !, ccl_cds_angle(S, 1, S1), ccl_cdep_paren(S1, P1, P2).
ccl_cdep_paren([tok(p, '(', _)|S], P1, P2) :- !, length(S, P1), ccl_cds_close(S, 1, _, R), length(R, P2).
ccl_cdep_paren([tok(p, '=', _)|S], P1, P2) :- !, length(S, P1), ccl_cdep_comma(S, 0, R), length(R, P2).   % ... and an object's after its first initializer's
ccl_cdep_paren([T|S], P1, P2) :- \+ ( T = tok(p, P, _), memberchk(P, ['{', ';', '}']) ), ccl_cdep_paren(S, P1, P2).
ccl_cdep_comma([T|S], D, R) :- ( D =:= 0, T = tok(p, P, _), memberchk(P, [',', ';']) -> R = S ; ( T = tok(p, P1, _), memberchk(P1, ['(', '[', '{']) -> D1 is D + 1 ; T = tok(p, P2, _), memberchk(P2, [')', ']', '}']) -> D1 is D - 1 ; D1 = D ), ccl_cdep_comma(S, D1, R) ).
ccl_cdep_own([tok(kw, template, _), tok(p, '<', _)|S]) :- !, ccl_cds_angle(S, 1, S1), ccl_cdep_own(S1).
ccl_cdep_own(S) :- ccl_cds_attr(S, Dep, R), !, ( Dep = d(_, _) -> true ; ccl_cdep_own(R) ).
ccl_cdep_own([tok(p, P, _)|_]) :- memberchk(P, ['{', ';', '}', '=']), !, fail.
ccl_cdep_own([tok(id, C, _), tok(p, '::', _)|R]) :- \+ ( R = [tok(id, _, _), T|_], \+ ( T = tok(p, X, _), memberchk(X, ['(', '=', ';', '{', '[', ',']) ) ), nb_getval('$ccl_cdeps', Ds), member(cd(tag, C, _, _, _, _, _), Ds), !.
ccl_cdep_own([tok(id, C, _), tok(p, '::', _), tok(id, N, _)|_]) :- nb_getval('$ccl_cdeps', Ds), member(cd(K, N, _, _, _, _, _), Ds), memberchk(K, [member(C), method(C)]), !.
ccl_cdep_own([tok(id, N, _), tok(p, '(', _)|R]) :- nb_getval('$ccl_cdeps', Ds), ccl_cds_close(R, 1, In, _), ccl_cds_ptypes(In, Ps), memberchk(cd(fn(Ps), N, _, _, _, _, _), Ds), !.   % a later declaration of a deprecated function
ccl_cdep_own([tok(p, '(', _)|S]) :- !, ccl_cds_close(S, 1, _, R), ccl_cdep_own(R).
ccl_cdep_own([_|S]) :- ccl_cdep_own(S).
%% C++'S DEFINITION OUT OF ITS CLASS OR NAMESPACE THAT NOTHING THERE DECLARES (1.6.196; [class.mfct]/1, [class.static.data]/3, [namespace.memdef]/2): `int D::count = 0;' of no such member is clang++'s `no member named 'count' in
%% 'D'', a function of no such name, of another count of parameters or of another `const' `out-of-line definition of 'f' does not match any declaration in 'D'' with `D defined here', a data member that
%% is not static `non-static data member defined out-of-line', a destructor that the class does not declare `definition of implicitly declared destructor', and a second definition `redefinition of 'f''. Each was taken. The
%% program's own items are walked in their order, its headers' in their places (ccl_ool_walk/4): cls(Path, Members, File, Line), ns(Path, Name), def(Path, Name, Key, File, Line). A class that the walk has not met -- a template, a
%% typedef, a library's -- is asked nothing, and a function's parameters are compared by their count alone
ccl_ool_check(File, unit(Is)) :- ( ccl_lang(cpp), nb_current('$ccl_reading', []) -> ccl_ool_walk(Is, [], File, [], _), ccl_nm_open('$ccl_crs'), ccl_cr_items(Is, [], File) ; true ).
ccl_ool_walk([], _, _, Db, Db).
ccl_ool_walk([I|Is], P, F, Db0, Db) :- ( ccl_ool_item(I, P, F, Db0, Db1) -> true ; Db1 = Db0 ), ccl_ool_walk(Is, P, F, Db1, Db).
ccl_ool_item(include(_, _, file(F1, raw, unit(Js))), P, _, Db0, Db) :- !, ccl_ool_walk(Js, P, F1, Db0, Db).
ccl_ool_item(namespace(_, N, Js), P, F, Db0, Db) :- !, atom(N), ( N == anon -> P1 = P ; append(P, [N], P1) ), ccl_ool_walk(Js, P1, F, [space(P1)|Db0], Db).
ccl_ool_item(using(_, _), P, _, Db, [opaque(P)|Db]) :- !.
ccl_ool_item(declare(L, base(_, Ss)), P, F, Db0, Db) :- !, ccl_ool_classes(Ss, P, F, L, Db0, Db).
ccl_ool_item(typedef(_, Vs), P, _, Db0, Db) :- !, ccl_ool_names(Vs, P, Db0, Db).
ccl_ool_item(declaration(L, _, base(_, Ss), Vs), P, F, Db0, Db) :- !, ccl_ool_classes(Ss, P, F, L, Db0, Db1), ccl_ool_vars(Vs, P, F, L, Db1, Db).
ccl_ool_item(function(L, S, R, scoped(Q, N), Ps, V, B), P, F, Db0, Db) :- !, compound(B), ccl_ool_fn(P, Q, N, L, S, R, Ps, V, F, plain, Db0), ccl_ool_twice(P, Q, N, s(S, V)-Ps, F, L, Db0, Db).
ccl_ool_item(function(_, _, _, N, _, _, _), P, _, Db, [name(P, N)|Db]) :- !.
ccl_ool_item(template(_, TPs, declare(L, base(_, Ss))), P, F, Db0, Db) :- TPs \== [], !, ccl_ool_classes(Ss, P, F, L, Db0, Db).   % a class template's definition (1.6.196)
ccl_ool_item(template(_, TPs, declaration(L, _, _, [var(scoped(Q0, N), T, _)])), P, F, Db, Db) :- ccl_ool_own(Q0, TPs, Q, Tx), !, ( atom(N), ccl_ool_var(P, Q, N, T, L, F, Tx, Db) -> true ; true ).
ccl_ool_item(template(_, TPs, function(L, S, R, scoped(Q0, N), Ps, V, B)), P, F, Db0, Db) :- ccl_ool_own(Q0, TPs, Q, Tx), !, compound(B), ccl_ool_fn(P, q(Q, Tx), N, L, S, R, Ps, V, F, plain, Db0), ccl_ool_twice(P, Q, N, s(S, V)-Ps, F, L, Db0, Db).
ccl_ool_item(template(_, _, function(L, S, R, scoped(Q, N), Ps, V, B)), P, F, Db, Db) :- !, compound(B), ccl_ool_fn(P, Q, N, L, S, R, Ps, V, F, template, Db).
ccl_ool_item(template(_, _, function(_, _, _, N, _, _, _)), P, _, Db, [name(P, N)|Db]) :- !.
ccl_ool_item(template(_, _, declaration(_, _, _, Vs)), P, _, Db0, Db) :- !, ccl_ool_names(Vs, P, Db0, Db).
ccl_ool_item(ctor_def(L, K, _, Ps, _, _), P, F, Db, Db) :- !, atom(K), ccl_ool_class(P, [K], Db, cls(Q, Ms, CF, CL)), findall(N, ( member(M, Ms), ccl_ool_ctor(M, N) ), Ns), \+ memberchk(any, Ns), length(Ps, N0), \+ memberchk(N0, Ns), !, ccl_ool_refuse(F, L, Q, K, CF, CL, []).
ccl_ool_item(dtor_def(L, K, _, _), P, F, Db, Db) :- !, atom(K), ccl_ool_class(P, [K], Db, cls(_, Ms, _, _)), \+ ( member(M, Ms), ccl_ool_dtor(M) ), !, ccl_refuse_on(F, L, ['definition of implicitly declared destructor']).
ccl_ool_ctor(ctor(_, _, Ps, _, _), N) :- !, ( member(P, Ps), ccl_ool_pack(P) -> N = any ; length(Ps, N) ).
ccl_ool_ctor(M, any) :- compound(M), ( M = template(_, _, _) ; M = using(_, _) ; ccl_ool_vary(M) ), !.
ccl_ool_vary(M) :- ck_sub_term(X, M), compound(X), functor(X, ctor, A), A \== 5, !.
ccl_ool_dtor(M) :- ck_sub_term(X, M), compound(X), functor(X, dtor, _), !.
ccl_ool_pack(P) :- ck_sub_term(X, P), compound(X), X = pack(_), !.
%% ... the classes that a declaration's specifiers define, and their nested ones
ccl_ool_classes([], _, _, _, Db, Db).
ccl_ool_classes([S|Ss], P, F, L, Db0, Db) :- ( S = class(_, N, Bs, Ms), atom(N), N \== anon, is_list(Ms) -> append(P, [N], Q), ( Bs == [] -> true ; true ), findall(X, ( member(nested(base(_, Ns)), Ms), member(X, Ns) ), Xs), ccl_ool_classes(Xs, Q, F, L, [cls(Q, Ms, F, L)|Db0], Db1)
    ; S = struct(N, Ms), atom(N), N \== anon, is_list(Ms) -> append(P, [N], Q), Db1 = [cls(Q, Ms, F, L)|Db0] ; Db1 = Db0 ), ccl_ool_classes(Ss, P, F, L, Db1, Db).
ccl_ool_names([], _, Db, Db).
ccl_ool_names([var(N, _, _)|Vs], P, Db0, Db) :- !, ( atom(N) -> Db1 = [name(P, N)|Db0] ; Db1 = Db0 ), ccl_ool_names(Vs, P, Db1, Db).
ccl_ool_names([_|Vs], P, Db0, Db) :- ccl_ool_names(Vs, P, Db0, Db).
%% ... a declaration's objects: a name of the namespace, or a member's definition
ccl_ool_vars([], _, _, _, Db, Db).
ccl_ool_vars([var(scoped(Q, N), T, I)|Vs], P, F, L, Db0, Db) :- atom(N), !, ( ccl_ool_var(P, Q, N, T, L, F, none, Db0) -> true ; true ), ( T = fn(_, _, _) -> Db1 = Db0 ; I = I, ccl_ool_twice(P, Q, N, object, F, L, Db0, Db1) ), ccl_ool_vars(Vs, P, F, L, Db1, Db).
ccl_ool_vars([V|Vs], P, F, L, Db0, Db) :- ccl_ool_names([V], P, Db0, Db1), ccl_ool_vars(Vs, P, F, L, Db1, Db).
ccl_ool_var(P, Q, N, T1, L, F, Tx, Db) :- ccl_ool_class(P, Q, Db, cls(K, Ms, CF, CL)), !, \+ member(using(_, _), Ms),
    (   member(member(T, N, _), Ms) -> ( \+ ccl_ool_static(T) -> ccl_refuse_on(F, L, ['non-static data member defined out-of-line']) ; ccl_ool_diff(T, T1) -> ccl_mf_text(T1, A1), ccl_ool_bare(T, T0), ccl_mf_text(T0, A0),
            ( catch(( dr_en_toks(CF, Ts), append(_, [tok(id, N, ML)|_], Ts), integer(ML), ML >= CL ), _, fail) -> Ns = [n(CF, ML, ['previous declaration is here'])] ; Ns = [] ), ccl_refuse_noted_on(F, L, ['redefinition of \'', N, '\' with a different type: \'', A1, '\' vs \'', A0, '\''], Ns) )
    ;   \+ ( ck_sub_term(X, Ms), ( X == N ; compound(X), ( X = member(_, N, _) ; X = enumerator(N, _) ; X = var(N, _, _) ) ) ), ccl_ool_text(K, Tx, KA), ccl_refuse_on(F, L, ['no member named \'', N, '\' in \'', KA, '\'']) ).
ccl_ool_var(P, Q, N, _, L, F, _, Db) :- ccl_ool_space(P, Q, N, Db, S), atomic_list_concat(S, '::', SA), ccl_refuse_on(F, L, ['no member named \'', N, '\' in namespace \'', SA, '\'']).
ccl_ool_static(T) :- ck_sub_term(X, T), ( X == static ; X == constexpr ; X == inline ), !.
%% ... a function's: no method of the name, none of its count of parameters, or one that differs by its const
ccl_ool_fn(P, Q0, N, L, S, R, Ps, V, F, Kd, Db) :- atom(N), ( Q0 = q(Q, Tx) -> true ; Q = Q0, Tx = none ), ccl_ool_class(P, Q, Db, cls(K0, Ms, CF, CL)), !, ( Tx == none -> K = K0 ; K = q(K0, Tx) ),
    (   member(using(_, _), Ms) -> true
    ;   findall(m(Qs, Ps1, V1), member(method(_, Qs, _, N, Ps1, V1, _), Ms), Os), findall(x, ( member(M, Ms), M = template(_, _, X), ck_sub_term(Y, X), Y == N ), Ts),
        (   Os == [], Ts == [], \+ ( ck_sub_term(Z, Ms), Z == N ) -> ccl_ool_refuse(F, L, K, N, CF, CL, [])
        ;   Kd == plain, Ts == [], Os = [_|_], V == false, \+ ( member(m(_, Pv, Vv), Os), ( Vv \== false ; member(X1, Pv), ccl_ool_pack(X1) ) ), length(Ps, C), findall(Qs1, ( member(m(Qs1, Ps2, _), Os), length(Ps2, C) ), Same),
            (   Same == [] -> ccl_ool_refuse(F, L, K, N, CF, CL, [])
            ;   findall(Ps2, ( member(m(_, Ps2, _), Os), length(Ps2, C), ccl_ool_params_differ(Ps2, Ps, _) ), Df), length(Df, DN), length(Same, DN) -> ( Same = [_], Df = [Ps4], ccl_ool_params_differ(Ps4, Ps, d(I4, TA, TB)), ccl_ool_similar(TA, TB) -> member(method(ML, _, _, N, Ps4, _, _), Ms), !, ccl_mf_text(TA, A4), ccl_mf_text(TB, B4), ccl_ordinal(I4, O4),
                    ccl_ool_refuse(F, L, K, N, CF, CL, [n(CF, ML, ['type of ', O4, ' parameter of member declaration does not match definition (\'', A4, '\' vs \'', B4, '\')'])]) ; ccl_ool_refuse(F, L, K, N, CF, CL, []) )   % ... each of its count with a parameter of another type
            ;   Same = [Q1] -> ( ccl_ool_const(S) -> Cd = yes ; Cd = no ), ( memberchk(const, Q1) -> Cm = yes ; Cm = no ), ( Cd == Cm -> ( member(method(ML5, _, R5, N, Ps5, _, _), Ms), length(Ps5, C), ccl_ool_same_params(Ps5, Ps), ccl_ool_diff(R5, R) -> atomic_list_concat(K0, '::', KA5), ccl_refuse_noted_on(F, L, ['return type of out-of-line definition of \'', KA5, '::', N, '\' differs from that in the declaration'], [n(CF, ML5, ['previous declaration is here'])]) ; true ) ; member(method(ML, _, _, N, Ps3, _, _), Ms), length(Ps3, C), !, ( Cm == yes -> W = 'is const qualified' ; W = 'is not const qualified' ), ccl_ool_refuse(F, L, K, N, CF, CL, [n(CF, ML, ['member declaration does not match because it ', W])]) )
            ;   true )
        ;   true ) ).
ccl_ool_fn(P, Q, N, L, _, _, _, _, F, _, Db) :- atom(N), is_list(Q), ccl_ool_space(P, Q, N, Db, S), !, atomic_list_concat(S, '::', SA), ccl_refuse_on(F, L, ['out-of-line definition of \'', N, '\' does not match any declaration in namespace \'', SA, '\'']).
ccl_ool_fn(_, _, _, _, _, _, _, _, _, _, _).
%% ... AND ITS TYPES (1.6.196; [class.mfct]/4, [basic.link]/11): `long S::m(int a) { ... }' over `int m(int);' is `return type of out-of-line definition of 'S::m' differs from that
%% in the declaration', another parameter's type `does not match any declaration in 'S'', and `long S::s = 1;' over `static int s;' `redefinition of 's' with a different type'; each was
%% built. Two types are told apart where both are of the language's own words, pointers and references to them: a class's own typedef, a template's
%% parameter or any other name is asked nothing. A CLASS TEMPLATE'S MEMBER is asked as a class's, where the path's arguments are the head's own parameters
ccl_ool_diff(T0, T1) :- ccl_ool_bare(T0, A), ccl_ool_bare(T1, B), A \== B, ccl_ool_plain(A), ccl_ool_plain(B), ccl_type_canon(A, KA), ccl_type_canon(B, KB), ( KA \== KB -> true ; ccl_redef_ptr_quals(A, QA), ccl_redef_ptr_quals(B, QB), QA \== QB ).
ccl_ool_bare(base(Q, S), base(Q1, S)) :- !, findall(X, ( member(X, [const, volatile]), memberchk(X, Q) ), Q1).
ccl_ool_bare(ref(_, T0), ref([], T)) :- !, ccl_ool_bare(T0, T).   % `static int &m;' and `int &M::m = f();' (1.6.196)
ccl_ool_bare(rref(_, T0), rref([], T)) :- !, ccl_ool_bare(T0, T).
ccl_ool_bare(ptr(Q, T0), ptr(Q, T)) :- !, ccl_ool_bare(T0, T).
ccl_ool_bare(arr(N, T0), arr(N, T)) :- !, ccl_ool_bare(T0, T).
ccl_ool_bare(T, T).
ccl_ool_plain(base(_, Ss)) :- !, \+ ( member(S, Ss), \+ ( atom(S), memberchk(S, [int, char, short, long, unsigned, signed, float, double, bool, '_Bool', void, wchar_t, char16_t, char32_t, char8_t]) ) ).
ccl_ool_plain(ptr(_, T)) :- !, ccl_ool_plain(T).
ccl_ool_plain(ref(_, T)) :- !, ccl_ool_plain(T).
ccl_ool_plain(rref(_, T)) :- ccl_ool_plain(T).
ccl_ool_ptype(P, T) :- ( P = param(T0, _) ; P = param(T0, _, _) ), !, ( T0 = arr(_, E) -> T = ptr([], E) ; T0 = base(Q, S) -> subtract(Q, [const, volatile], Q1), T = base(Q1, S) ; T0 = ptr(_, E) -> T = ptr([], E) ; T = T0 ).
ccl_ool_params_differ(Ps0, Ps1, d(I, A, B)) :- nth1(I, Ps0, P0), nth1(I, Ps1, P1), ccl_ool_ptype(P0, A), ccl_ool_ptype(P1, B), ccl_ool_diff(A, B), !.
ccl_ool_same_params([], []).
ccl_ool_same_params([P0|Ps0], [P1|Ps1]) :- ccl_ool_ptype(P0, A), ccl_ool_ptype(P1, B), ( A == B -> true ; ccl_ool_plain(A), ccl_ool_plain(B), \+ ccl_ool_diff(A, B) ), ccl_ool_same_params(Ps0, Ps1).
%% ... nearly the same to clang: one type under the pointers and the qualifiers
ccl_ool_similar(A, B) :- ccl_ool_core(A, KA), ccl_ool_core(B, KB), KA == KB.
ccl_ool_core(T, K) :- ( T = ptr(_, E) ; T = ref(_, E) ; T = rref(_, E) ), !, ccl_ool_core(E, K).
ccl_ool_core(base(_, S), K) :- ccl_type_canon(base([], S), K).
ccl_ool_own(Q0, TPs, Q, Tx) :- is_list(Q0), member(tmpl(_, _), Q0), !, findall(N, member(tparam(_, N, _), TPs), Ns), length(TPs, K), length(Ns, K), ccl_ool_own_(Q0, TPs, Ns, Q), ( last(Q0, tmpl(C, _)) -> findall(X, ( member(tparam(Kd, N, _), TPs), ( ccl_ool_packed(Kd) -> atom_concat(N, '...', X) ; X = N ) ), Xs), atomic_list_concat(Xs, ', ', A), atomic_list_concat([C, '<', A, '>'], Tx) ; Tx = none ).
ccl_ool_packed(K) :- K \== type, ck_sub_term(X, K), ( X == pack ; compound(X), functor(X, pack, _) ), !.
ccl_ool_own_([], _, _, []).
ccl_ool_own_([X|Xs], TPs, Ns, [Y|Ys]) :- ( X = tmpl(Y, As) -> atom(Y), length(As, K), length(Ns, K), findall(N, ( member(A, As), ( A = pack(A1) -> true ; A1 = A ), ( A1 = base([], [typedef(N)]) ; A1 = id(N) ) ), Ms), Ms == Ns ; atom(X), Y = X ), ccl_ool_own_(Xs, TPs, Ns, Ys).
ccl_ool_text(K, Tx, A) :- ( Tx == none -> atomic_list_concat(K, '::', A) ; append(K1, [_], K), append(K1, [Tx], K2), atomic_list_concat(K2, '::', A) ).
ccl_ordinal(N, O) :- ( N =:= 1 -> O = '1st' ; N =:= 2 -> O = '2nd' ; N =:= 3 -> O = '3rd' ; atom_concat(N, th, O) ).
ccl_ool_const(S) :- ck_sub_term(X, S), ( X == const ; compound(X), functor(X, const, _) ), !.
ccl_ool_refuse(F, L, K0, N, CF, CL, Ns) :- ( K0 = q(K, Tx) -> true ; K = K0, Tx = none ), last(K, KN), ccl_ool_text(K, Tx, KA), ccl_refuse_noted_on(F, L, ['out-of-line definition of \'', N, '\' does not match any declaration in \'', KA, '\''], [n(CF, CL, [KN, ' defined here'])|Ns]).
%% ... a second definition of one member or name, by its qualifiers and its parameters as they are written
ccl_ool_twice(P, Q, N, Key0, F, L, Db0, Db) :- ( ( ccl_ool_class(P, Q, Db0, cls(K, _, _, _)) -> true ; append(P, Q, K0), member(space(K0), Db0) -> K = K0 ) -> ( Key0 = s(S, V0)-Ps -> ccl_ool_types(Ps, Ts), ccl_cr_dots(V0, V), Key = s(S, V)-Ts ; Key = Key0 ),   % the ellipsis tells two overloads apart
       
        ( member(def(K, N, Key, F0, L0), Db0) -> ccl_refuse_noted_on(F, L, ['redefinition of \'', N, '\''], [n(F0, L0, ['previous definition is here'])]) ; Db = [def(K, N, Key, F, L)|Db0] ) ; Db = Db0 ).
ccl_ool_types([], []).
ccl_ool_types([P|Ps], [T|Ts]) :- ( P = param(T, _) ; P = param(T, _, _) ; T = P ), !, ccl_ool_types(Ps, Ts).
%% ... the class that a path names from the namespaces around it, and a namespace with no such name, each of whose parts the walk met whole
ccl_ool_class(P, Q, Db, C) :- \+ member(global, Q), \+ ( member(X, Q), \+ atom(X) ), findall(Pre, append(Pre, _, P), Pres0), reverse(Pres0, Pres), member(Pre, Pres), append(Pre, Q, K), C = cls(K, _, _, _), member(C, Db), !.
ccl_ool_space(P, Q, N, Db, S) :- \+ ( member(X, Q), \+ atom(X) ), Q = [Q1|_], \+ memberchk(Q1, [std, global]), findall(Pre, append(Pre, _, P), Pres0), reverse(Pres0, Pres), member(Pre, Pres), append(Pre, Q, S), member(space(S), Db), !,
    \+ member(opaque(S), Db), \+ member(name(S, N), Db), \+ ( append(S, [_|_], S2), member(space(S2), Db) ), \+ ( append(S, [N|_], K), member(cls(K, _, _, _), Db) ).
%% THE WORDS OF AN OPERAND THAT IS NOT EVALUATED, AT THE READ (1.6.196): the lowering never sees a typeof's operand, a `_Generic''s controlling expression and
%% its other associations, nor a sizeof in a constant that the read folds, and clang says of each what its parse says: `_Generic(i++, int : 1)' and
%% `int a[sizeof(q++)]' `expression with side effects has no effect in an unevaluated context', `__typeof__(i || 2)' the operator's constant operand,
%% `_Generic(i, int : 1, default : (1 << 41))' the shift's. The operand's words are its lowering's for its words alone (ir_dry_words/2)
ccl_uneval_here(L, S, I) :- ccl_lang(c), \+ nb_current('$ccl_lib_unit', yes), integer(L), nb_current('$ccl_file', F), atom(F), \+ catch(ir_hdr_lib_path(F), _, fail), nb_setval('$ccl_dry_line', L), I = F-S.
ccl_uneval_at(L, E, S) :- compound(E), ccl_uneval_here(L, S, F-_), !, findall(W, ccl_sizeof_word(E, W), Ws), ccl_word_put(Ws, F, L, S, 3000), ccl_sizeof_faults(E, F, L).
ccl_uneval_at(_, _, _).
%% ... AND THE OPERAND'S ERRORS (1.6.196): `int n = sizeof t["z"];', `int a[sizeof(t[0].y)];' of no such member and `enum { E = sizeof(vf() + 1) };' at file
%% scope were taken, or an error of the constant, since a constant that the read folds is never lowered. The error is the lowering's of the operand (ir_dry/3)
%% ... and the constant that holds it has no word of its own after it (ccl_sz_bad/1): the initializer is none, the enumerator the next value
ccl_sz_bad(E) :- compound(E), nb_current('$ccl_sz_bad', Es), member(E0, Es), E0 == E, !.
ccl_sz_inits([], []).
ccl_sz_inits([var(N, T, I)|Ds0], [var(N, T, I1)|Ds]) :- !, ( ccl_sz_bad(I) -> I1 = none ; I1 = I ), ccl_sz_inits(Ds0, Ds).
ccl_sz_inits([D|Ds0], [D|Ds]) :- ccl_sz_inits(Ds0, Ds).
ccl_sizeof_faults(E, F, L) :- findall(W, ( ir_sub_stmt(X, E), compound(X), ir_sizeof_like(X), ir_sizeof_fault(X, W) ), Ws),
    ( Ws == [] -> true ; nb_getval('$ccl_sz_bad', Es0), nb_setval('$ccl_sz_bad', [E|Es0]) ), forall(member(W, Ws), ( nb_current('$ccl_src_file', F) -> ccl_rc_throw(error(not_lowered(W), where(file, line(L)))) ; once(( dr_call_text(W, Ps) ; dr_value_text(W, Ps) )) -> ccl_refuse_on(F, L, Ps) ; true )).
ccl_sizeof_word(E, W) :- ir_sub_stmt(X, E), compound(X), ir_sizeof_like(X), ir_sizeof_words(X, Ws), member(W, Ws).
%% ... a typeof's operand: its own side effects say nothing
ccl_typeof_words(L, E, S) :- compound(E), ccl_uneval_here(L, S, F-_), \+ ir_uneval_vla(E), !, findall(W, ( ir_uneval_word(E, W) ; ccl_sizeof_word(E, W) ), Ws), ccl_word_put(Ws, F, L, S, 3100).
ccl_typeof_words(_, _, _).
ccl_generic_words(C, As, E, L, S) :- ccl_uneval_here(L, S, F-_), !,
    findall(W, ( compound(C), ( ir_uneval_word(C, W) ; ccl_sizeof_word(C, W) ; ir_side_effect(C), W = uneval_side(none, none, none) ) ), Ws), ccl_word_put(Ws, F, L, S, 3200),
    findall(X, ( member(A, As), ( A = default(X) ; A = assoc(_, X) ), compound(X), X \== E ), Xs), findall(W-T, ( member(X, Xs), ( ir_dry_words(X, Ds), member(W, Ds), ir_other_word(W, T) ; ccl_sizeof_word(X, W), T = now ) ), WTs),
    findall(W, member(W-now, WTs), Ws1), ccl_word_put(Ws1, F, L, S, 3300), findall(W, member(W-held, WTs), Ws2), ccl_held_put(Ws2, F, L, S, 0).
ccl_generic_words(_, _, _, _, _).
ccl_held_put([], _, _, _, _).
ccl_held_put(_, _, _, _, _) :- nb_current('$ccl_in_bound', yes), !.   % a bound is no code of the function's
ccl_held_put([W|Ws], F, L, S, I) :- ( S == none -> P = L ; length(S, P) ), ( nb_getval('$ccl_scope', [_|_]), nb_current('$ccl_top_line', TL), integer(TL) -> Sc = block(TL) ; Sc = file ), ccl_gnu_note(h(F, L, W, F-P-h-I, Sc)), I1 is I + 1, ccl_held_put(Ws, F, L, S, I1).
ccl_static_notes(static, L, Ds) :- !, forall(( member(var(_, _, I), Ds), I \== none, ccl_folded_init(I) ), ccl_comma_at(L, I, none, lowered)), ccl_init_notes(lowered, Ds).
ccl_static_notes(_, _, _).
%% ... AND THE ITEMS OF A FILE'S AND A STATIC OBJECT'S INITIALIZER LIST (1.6.196): `int t[] = { (1, 2), 3 && 4, 1 << 2 + 1 };' said none of its
%% words. Each is noted at its item's line as the read makes the item ('$ccl_init_leaves', ccl_init_leaf/3), and joins the notes at the
%% declaration's end, what clang says at once before the commas; a C++ list that the run time makes is the lowering's, which says them
ccl_init_notes(Mode, Ds) :- nb_current('$ccl_init_leaves', Ls0), Ls0 = [_|_], !, nb_setval('$ccl_init_leaves', []),
    (   nb_current('$ccl_file', F), atom(F), ( ccl_lang(c) -> true ; forall(( member(var(_, _, I), Ds), I \== none ), ccl_init_folds(I)) )
    ->  reverse(Ls0, Ls), forall(( member(When, [now, late]), member(leaf(L, P, Ns0), Ls) ), ( ccl_init_when(Ns0, Mode, Now, Late), ( When == now -> ccl_comma_put(Now, F, L, P, 0) ; length(Now, I0), ccl_comma_put(Late, F, L, P, I0) ) ))
    ;   true ).
ccl_init_notes(_, _).
ccl_init_when(Ns0, Mode, Now, Late) :- findall(N, ( member(N, Ns0), \+ ( Mode == lowered, N = alignof(_) ), \+ ( Mode == const, N == pure ) ), Ns), findall(N, ( member(N, Ns), \+ N == pure ), Now), findall(pure, member(pure, Ns), Late).
ccl_init_folds(init(Is)) :- !, forall(member(item(_, V), Is), ccl_init_folds(V)).
ccl_init_folds(V) :- ccl_fold_folds(V).
ccl_init_leaf(V, L, S) :- compound(V), functor(V, K, _), \+ memberchk(K, [int, id, str, init, float, neg, chr, uint, long, addr]), ccl_init_static, integer(L), findall(N, ccl_comma_walk(V, live, N), Ns), Ns \== [], !,
    length(S, P), ( nb_current('$ccl_init_leaves', Ls) -> true ; Ls = [] ), nb_setval('$ccl_init_leaves', [leaf(L, P, Ns)|Ls]).
ccl_init_leaf(_, _, _).
ccl_init_static :- nb_getval('$ccl_scope', S), ( nb_current('$ccl_dmi_static', yes) -> true ; S == [] -> nb_current('$ccl_ext_sto', X), X \== off ; nb_current('$ccl_blocksto', static) ).
%% ... an initializer that the read folds: C's every one, a C++ one that the evaluator folds -- another C++ initializer is the run
%% time's, which the lowering lowers and says (1.6.185: `int g = (f(), 1 && 2);' said its operator's word twice)
ccl_init_words(L, Ds, Mode) :- forall(( member(var(_, _, I), Ds), I \== none, ccl_folded_init(I) ), ( ccl_uneval_at(L, I, none), ccl_comma_at(L, I, none, Mode) )).
ccl_init_mode(Base, Mode) :- ( Base = base(Q, _), is_list(Q), memberchk(constexpr, Q) -> Mode = const ; Mode = file ).
ccl_folded_init(I) :- ( ccl_lang(c) -> true ; catch(ccl_const_eval(I, V), _, fail), integer(V) ), !.
ccl_fold_type(arr(B, E)) :- !, ( B \== none, compound(B), ccl_nonice(B), ccl_fold_folds(B), \+ ccl_const_ub(B, _) -> true ; ccl_fold_type(E) ).
ccl_fold_type(ptr(_, X)) :- ccl_fold_type(X).
%% ... a bound that folds: one that the evaluator folds, or one of no run time's value (ck_runtime_term/2), a floating cast's that the
%% lowering folds (ir_fp_value/2)
ccl_fold_folds(B0) :- ccl_cf(B0, B), catch(once(ccl_const_eval(B, V)), _, fail), integer(V), !.
ccl_fold_folds(B) :- \+ catch(ck_runtime_term(B, []), _, fail).
%% A WORD THAT THE READ SAYS OF A DECLARATION (1.6.196), w(File, Line, Words, Flag, Notes), among the folds' notes: the lowering says
%% it (ir_item/1) as ir_say/2's
ccl_say_note(L, W, K, Ns) :- ccl_here(F, _), ccl_gnu_note(w(F, L, W, K, Ns)).
ccl_gnu_note(X) :- ( nb_current('$ccl_gnu_folds', Fs0) -> true ; Fs0 = [] ), ( X = w(_, _, _, _, _-_), memberchk(X, Fs0) -> true ; nb_setval('$ccl_gnu_folds', [X|Fs0]) ).   % a list that the read meets twice says its words once (1.6.196)
%% A COMMA IN A CONSTANT THAT THE READ FOLDS (1.6.184; clang's DiagnoseCommaOperator, `left operand of comma operator has no effect'
%% [-Wunused-value]), in C and in C++: an array's bound in every declarator and type's name, a bit-field's width, a case's value,
%% an alignment's argument, an enumerator's value, a static assertion's condition and a file's object's initializer -- the read
%% folds each, and the lowering saw no comma -- notes each comma whose left operand has no effect, c(File, Line, Key, Scope), the inner
%% before the outer, a bound's before its fold's, where the read takes it (ccl_comma_pure/1: a literal, a name, an operator of no
%% effect over them, a cast to a type that is not void, sizeof); a comparison is l(File, Line, fold_cmp(Kind), Key, At), its own words, said at once, `equality
%% comparison result unused [-Wunused-comparison]' and its kin (ccl_comma_cmp/2); a conditional and a cast to void say none. A
%% type's own bounds are their declarators' notes, not the expression's that holds the type. A Key is the file, the place of the
%% expression's first token in the read's list and the comma's number in it, so that a declarator that the read takes twice is
%% noted once (ccl_comma_once/3). A Scope is `file' where no block holds it, said before the words of its line, as clang says it
%% where it reads it, or `block', said after them, at the function's end (DiagRuntimeBehavior). They said nothing
ccl_comma_notes(L, E) :- ccl_comma_at(L, E, none).
ccl_comma_at(L, E, S) :- ccl_uneval_at(L, E, S), ccl_ovf_at(L, E, S), ccl_comma_at(L, E, S, all).
%% ... AND ITS OVERFLOW (1.6.196; clang's CheckForIntOverflow over each constant expression that it completes, ir_ovf_top/3): an
%% enumerator's, a static assertion's, a bound's, a width's, a case's and an alignment's `overflow in expression; result is ...', and a
%% signed left shift's `signed shift result (0x180000000) requires 34 bits to represent' there; a file's object's initializer says its own
ccl_ovf_at(L, E, S) :- \+ nb_current('$ccl_lib_unit', yes), integer(L), compound(E), nb_current('$ccl_file', F), atom(F), \+ catch(ir_hdr_lib_path(F), _, fail), !,
    findall(W, ccl_ovf_word(E, W), Ws), ccl_word_put(Ws, F, L, S, 1000).
ccl_ovf_at(_, _, _).
ccl_ovf_word(E, W) :- ck_sub_term(X, E), X = bin('<<', A, B), catch(( ccl_type_of(A, TA0), ccl_resolve_type(TA0, TA), ir_arith_warn_kind('<<', A, TA, B, TA, W) ), _, fail), W = shift_result(_, _, _, _).
ccl_ovf_word(E, W) :- ck_sub_term(X, E), memberchk(X, [bin(_, _, _), neg(_)]), !, catch(phrase(ir_ovf_in(E), Ws), _, fail), member(W, Ws).
%% ... an inline static member's shift's count (1.6.196), where a path reaches it (ir_ginit_sub/4): the desugaring folds it
ccl_cfg_at(L, E) :- \+ nb_current('$ccl_lib_unit', yes), nb_current('$ccl_file', F), atom(F), \+ catch(ir_hdr_lib_path(F), _, fail), !, findall(W, ccl_cfg_word(E, W), Ws), ccl_word_put(Ws, F, L, none, 0).
ccl_cfg_at(_, _).
ccl_cfg_word(E, W) :- ir_ginit_sub(E, live, X, live), compound(X), X = bin(Op, A, B), catch(( ccl_type_of(A, TA), ccl_type_of(B, TB), ir_arith_warn_kind(Op, A, TA, B, TB, W) ), _, fail), memberchk(W, [shift_overflow, shift_negative]).   % a division by zero is the run time's, which the lowering says
%% ... a case's value, a full expression to clang, whose walk stops at its top (ir_ovf_top/3)
ccl_ovf_full_at(L, gnu_range(A, B), S) :- !, ccl_ovf_full_at(L, A, S), ccl_ovf_full_at(L, B, S).
ccl_ovf_full_at(L, E, S) :- ( ccl_ovf_term(E) -> ccl_ovf_at(L, E, S) ; true ).
ccl_ovf_term(cast(_, E)) :- !, ccl_ovf_term(E).
ccl_ovf_term(E) :- memberchk(E, [bin(_, _, _), neg(_), comma(_, _)]).
%% ... a word of the read's own, said where clang says it at once: K names its place, so that a second read of the declarator says none
ccl_word_put([], _, _, _, _).
ccl_word_put([W|Ws], F, L, S, I) :- ( S == none -> K = none ; length(S, P), K = F-P-I ), ( nb_getval('$ccl_scope', [_|_]), nb_current('$ccl_top_line', TL), integer(TL) -> At = TL ; At = file ),
    ccl_gnu_note(l(F, L, W, K, At)), I1 is I + 1, ccl_word_put(Ws, F, L, S, I1).
%% ... AN ARRAY'S BOUND WHOSE EVALUATION MEETS AN UNDEFINED STEP (1.6.196; ccl_const_ub/2) is no constant expression, and clang folds it as
%% its extension in every declarator, a block's array's and a parameter's too, with the step's note: `shift count 33 >= width of type
%% 'int' (32 bits)', `value 2147483648 is outside the range of representable values of type 'int''
ccl_ub_fold_at(L, E, S) :- ccl_lang(c), \+ nb_current('$ccl_lib_unit', yes), integer(L), compound(E), nb_current('$ccl_file', F), atom(F), \+ catch(ir_hdr_lib_path(F), _, fail), ccl_const_ub(E, U),
    ( nb_getval('$ccl_scope', []) -> true ; \+ ccl_nonice(E) ), !, ccl_word_put([fold_ub(U)], F, L, S, 2000).
ccl_ub_fold_at(L, E, _) :- nb_getval('$ccl_scope', []), ccl_cpp_ub(E, _), integer(L), !, ccl_refuse_line(L, ['variable length array declaration not allowed at file scope']).
ccl_ub_fold_at(L, E, _) :- nb_getval('$ccl_scope', []), ccl_nc_why(L, E, F, [n(_, _, ['division by zero'])]), !, ccl_refuse_on(F, L, ['variable length array declaration not allowed at file scope']).
ccl_ub_fold_at(_, _, _).
%% ... AND IN C++ IT IS NO CONSTANT EXPRESSION AT ALL (1.6.196; [expr.const]/5.8, a step that the language leaves undefined): an enumerator,
%% a bit-field's width, a case's value, a static assertion, a constexpr object and a file's bound over `1 << 33', `1 << -1' or
%% `2147483647 + 1' are refused in clang++'s words with the step's note; each was its value, taken, or `not lowered yet'
ccl_cpp_ub_check(L, E, Ws) :- ccl_cpp_ub(E, U), integer(L), !, dr_ub_words(U, Nt), ccl_here(F, _), ccl_refuse_noted(F, L, Ws, [n(F, L, Nt)]).
ccl_cpp_ub_check(L, E, Ws) :- ccl_nc_note(L, E, Ws), !.
ccl_cpp_ub_check(_, _, _).
%% ... AND C++'S CONSTANT THAT IS NONE HAS CLANG++'S NOTE OF WHY (1.6.196; [expr.const]/5): `enum { A = n };', a static assertion's and a case's over a variable
%% that is not const say `read of non-const variable 'n' is not allowed in a constant expression' and `declared here', a floating one's `read of non-constexpr
%% variable', a const one whose initializer is no constant `initializer of 'm' is not a constant expression', a parameter's `function parameter 'x' with unknown
%% value cannot be used in a constant expression', and a division by zero `division by zero'. The first operand that the evaluation meets in its order is told;
%% any other form says no note. The error is the later passes', whose words the notes are kept by (dr_refusal_notes/3)
ccl_nc_note(L, E, Ws) :- ccl_nc_why(L, E, F, Ns), ccl_ref_note(F, L, Ws, Ns).
%% ... A BIT-FIELD'S WIDTH, which no later pass asks (1.6.196; [class.bit]/1): `int b : n;' over a variable was taken, its width the type's. Refused where the
%% reason is certain -- a variable that is not const, a parameter, a volatile object, a function that is not constexpr, a division by zero, itself or
%% in the initializer of a const object that the width names --, since a constexpr function's call is a value that the read does not fold
ccl_cpp_width(L, E) :- ( ccl_cpp_refused(L, E) -> true ; true ).
ccl_cpp_refused(L, E) :- ( ccl_cpp_constant(L, E) -> true ; ccl_cpp_sure(L, E, ['expression is not an integral constant expression']) ).
ccl_cpp_sure(L, E, Ws) :- ccl_nc_why(L, E, F, Ns), ccl_nc_sure(E, F, L, 4, Ns), !, ccl_refuse_noted_on(F, L, Ws, Ns).
%% ... C's enumerator in a block and a bit-field's width over what is no constant (1.6.196; C17 6.7.2.2/2, 6.7.2.1/4): a floating value's words are its
%% type's, a variable's and a call's are said where the read takes it, a const object's with the note of its initializer, which a case's and a static assertion's
%% take too -- `enum { A = p };' over a parameter was `use of undeclared identifier 'A'' at its first use, and `int x : k;' over a variable was taken
ccl_c_const_fault(L, E) :- ccl_lang(c), compound(E), integer(L), \+ nb_current('$ccl_lib_unit', yes), nb_current('$ccl_file', F), atom(F), \+ catch(ir_hdr_lib_path(F), _, fail), \+ catch(ccl_undecl_in(E), _, fail), ccl_nc_not(E),
    (   catch(( ccl_type_of(E, T), ccl_is_float(T), ir_type_text(T, A) ), _, fail) -> Ws = ['integer constant expression must have integer type, not \'', A, '\'']
    ;   catch(ck_runtime_term(E, []), _, fail) -> Ws = ['expression is not an integer constant expression'], ccl_c_const_note(L, E, Ws) ), !, ccl_refuse_on(F, L, Ws).
ccl_c_const_note(L, E, Ws) :- ccl_lang(c), compound(E), integer(L), ccl_nc_not(E), nb_current('$ccl_file', F), catch(ccl_nc(E, F, L, Ns), _, fail), Ns = [n(_, _, [W|_])|_], sub_atom(W, 0, _, _, 'initializer of'), !, ccl_ref_note(F, L, Ws, Ns).
ccl_c_const_note(_, _, _).
%% ... and a static const member's initializer in its class (1.6.196; [class.static.data]/4): the read goes on
ccl_cpp_static_check(L, E, Ws) :- ccl_cpp_ub(E, U), !, dr_ub_words(U, Nt), ccl_here(F, _), ccl_refuse_noted_on(F, L, Ws, [n(F, L, Nt)]).
ccl_cpp_static_check(L, E, Ws) :- ccl_cpp_sure(L, E, Ws), !.
ccl_cpp_static_check(_, _, _).
%% ... a floating constant where an integer's is asked, `enum { A = 2.5 };', `int b : 1.5;'
ccl_cpp_constant(L, E) :- ( ccl_cpp_undecl(E, N) -> Ws = ['use of undeclared identifier \'', N, '\''] ; ccl_lang(cpp), compound(E), ccl_prog_text, \+ ccl_use_in_tmpl, catch(( ccl_type_of(E, T), ccl_is_float(T), ( T = base(_, TSs) -> T1 = base([], TSs) ; T1 = T ), ir_type_text(T1, A) ), _, fail), Ws = ['integral constant expression must have integral or unscoped enumeration type, not \'', A, '\''] ), !,
    ccl_here(F, _), ccl_refuse_on(F, L, Ws).
ccl_nc_sure(_, _, _, _, [n(_, _, [W|_])|_]) :- memberchk(W, ['read of non-const variable \'', 'function parameter \'', 'read of volatile-qualified type \'', 'division by zero']), !.
ccl_nc_sure(_, _, _, _, [n(_, _, ['non-constexpr function \'', N|_]), n(F, DL, _)]) :- !, dr_en_toks(F, Ts), append(Pre, [tok(id, N, DL)|_], Ts), !, reverse(Pre, Rs), ccl_nc_back(Rs, 0, _, St), \+ ( member(T, St), T = tok(id, _, _) ).   % ... whose head is keywords alone: a macro's name may be the `constexpr'
ccl_nc_sure(E, F, L, D, [n(_, _, ['initializer of \'', N, '\' is not a constant expression'])|_]) :- D > 0, D1 is D - 1, \+ E = id(N), !, ccl_nc_sure(id(N), F, L, D1, [n(F, L, ['initializer of \'', N, '\' is not a constant expression'])]).
ccl_nc_sure(id(N), F, L, D, [n(_, _, ['initializer of \'', N, '\' is not a constant expression'])|_]) :- D > 0, dr_en_any(F, N, L, DL), ccl_nc_init(F, N, DL, X), compound(X), ccl_nc_not(X), D1 is D - 1, ccl_nc_known(X, F, DL, D1, X1), ccl_nc(X1, F, DL, Ns), ccl_nc_sure(X1, F, DL, D1, Ns).
%% ... a name of a constant that C++ declares nowhere: none that the read knows, that a header or a macro gives, and that the file writes again
ccl_cpp_undecl(E, N) :- ccl_lang(cpp), compound(E), ccl_prog_text, \+ ccl_use_in_tmpl, ccl_named_in(id(N), E), atom(N), \+ sub_atom(N, 0, _, _, '__'), \+ ccl_use_known(N), dr_tok_undeclared(N),
    nb_current('$ccl_file', F), catch(dr_file_tokens(F, Ts), _, fail), \+ ( append(_, [tok(kw, using, _), tok(kw, namespace, _)|_], Ts) ), findall(x, member(tok(id, N, _), Ts), [_]), !.
ccl_nc_why(L, E, F, Ns) :- ccl_lang(cpp), integer(L), compound(E), \+ nb_current('$ccl_lib_unit', yes), \+ ccl_use_in_tmpl, nb_current('$ccl_file', F), atom(F), \+ catch(ir_hdr_lib_path(F), _, fail), ccl_nc_not(E), catch(( ccl_nc_known(E, F, L, 4, E1), ccl_nc_not(E1), ccl_nc(E1, F, L, Ns) ), _, fail), !.
ccl_nc_not(E) :- \+ catch(ccl_const_eval(E, _), _, fail).
%% ... a const integer's name whose initializer in the file's text folds is its value, which the read's evaluation has not
ccl_nc_known(id(N), F, L, D, E) :- !, ( D > 0, atom(N), catch(( ccl_declared(N, T0), T0 = base(Q, Ss), ( memberchk(const, Q) -> true ; memberchk(constexpr, Q) ), \+ memberchk(volatile, Q), \+ memberchk(float, Ss), \+ memberchk(double, Ss), dr_en_any(F, N, L, DL), ccl_nc_init(F, N, DL, X0),
        D1 is D - 1, ccl_nc_known(X0, F, DL, D1, X), ccl_const_eval(X, V), integer(V) ), _, fail) -> E = int(V) ; E = id(N) ).
ccl_nc_known(E, F, L, D, E1) :- compound(E), !, E =.. [K|As], ccl_nc_known_all(As, F, L, D, Bs), E1 =.. [K|Bs].
ccl_nc_known(E, _, _, _, E).
ccl_nc_init(F, N, DL, X) :- dr_en_toks(F, Ts), append(_, [tok(id, N, DL), tok(p, '=', _)|R], Ts), !, phrase(ccl_cond_expr(X), R, [tok(p, C, _)|_]), memberchk(C, [';', ',']), !.
ccl_nc_known_all([], _, _, _, []).
ccl_nc_known_all([A|As], F, L, D, [B|Bs]) :- ccl_nc_known(A, F, L, D, B), ccl_nc_known_all(As, F, L, D, Bs).
ccl_nc(id(N), F, L, [n(F, L, W), n(F, DL, ['declared here'])]) :- atom(N), \+ ( nb_current('$ccl_cls_frame', f(Fs)), memberchk(N, Fs) ), ccl_declared(N, T0), ccl_resolve_type(T0, base(Q0, Ss)), \+ ( member(S, Ss), compound(S) ), ( T0 = base(Q1, _) -> append(Q0, Q1, Q) ; Q = Q0 ), \+ memberchk(volatile, Q),
    dr_en_any(F, N, L, DL), ccl_nc_place(F, N, DL, Pl),
    (   Pl == param -> W = ['function parameter \'', N, '\' with unknown value cannot be used in a constant expression']
    ;   ( memberchk(float, Ss) ; memberchk(double, Ss) ) -> W = ['read of non-constexpr variable \'', N, '\' is not allowed in a constant expression']
    ;   \+ memberchk(const, Q) -> W = ['read of non-const variable \'', N, '\' is not allowed in a constant expression']
    ;   Pl == extern -> W = ['initializer of \'', N, '\' is unknown']
    ;   W = ['initializer of \'', N, '\' is not a constant expression'] ).
ccl_nc(id(N), F, L, [n(F, L, ['read of volatile-qualified type \'', A, '\' is not allowed in a constant expression'])]) :- atom(N), ccl_declared(N, T0), T0 = base(Q, Ss), memberchk(volatile, Q), \+ ( member(S, Ss), compound(S) ), ir_type_text(T0, A).
ccl_nc(call(id(N), _), F, L, [n(F, L, ['non-constexpr function \'', N, '\' cannot be used in a constant expression']), n(F, DL, ['declared here'])]) :- atom(N), \+ ( nb_current('$ccl_cls_frame', f(Fs)), memberchk(N, Fs) ), ccl_declared(N, T0), T0 = fn(_, _, _),
    dr_en_any(F, N, L, DL), dr_en_toks(F, Ts), \+ ( append(_, [tok(_, K, _)|R], Ts), memberchk(K, [constexpr, consteval, template]), append(H, [tok(id, N, _)|_], R), \+ memberchk(tok(p, ';', _), H), \+ memberchk(tok(p, '}', _), H) ).
ccl_nc(bin(Op, A, B), F, L, Ns) :- ( ccl_nc_not(A) -> ccl_nc(A, F, L, Ns) ; ccl_nc_not(B) -> ccl_nc(B, F, L, Ns) ; memberchk(Op, ['/', '%']), ccl_const_eval(B, 0), Ns = [n(F, L, ['division by zero'])] ).
ccl_nc(gnu_range(A, B), F, L, Ns) :- ( ccl_nc_not(A) -> X = A ; X = B ), ccl_nc(X, F, L, Ns).
ccl_nc(cond(C, A, B), F, L, Ns) :- ( ccl_nc_not(C) -> X = C ; ccl_const_eval(C, 0) -> X = B ; X = A ), ccl_nc(X, F, L, Ns).
ccl_nc(E, F, L, Ns) :- E =.. [K|As], memberchk(K, [neg, pos, not, bitnot, cast, ccast, paren]), last(As, X), ccl_nc(X, F, L, Ns).
%% ... a declaration's place: a parameter's name stands before a `,' or a `)' in parentheses, an extern one has no initializer
ccl_nc_place(F, N, DL, Pl) :- dr_en_toks(F, Ts), append(Pre, [tok(id, N, DL), tok(p, X, _)|_], Ts), !, reverse(Pre, Rs), ccl_nc_back(Rs, 0, D, St), ( D > 0, memberchk(X, [',', ')', '=']) -> Pl = param ; X == ';', ( memberchk(tok(kw, extern, _), St) ; ccl_lang(c) ) -> Pl = extern ; Pl = object ).
ccl_nc_back([T|Rs], D0, D, St) :- ( T = tok(p, C, _), memberchk(C, [';', '{', '}']) -> D = D0, St = [] ; St = [T|St1], ( T = tok(p, '(', _) -> D1 is D0 + 1 ; T = tok(p, ')', _) -> D1 is D0 - 1 ; D1 = D0 ), ccl_nc_back(Rs, D1, D, St1) ).
ccl_nc_back([], D, D, []).
ccl_cpp_ub(E, U) :- ccl_lang(cpp), compound(E), \+ nb_current('$ccl_lib_unit', yes), nb_current('$ccl_file', F), atom(F), \+ catch(ir_hdr_lib_path(F), _, fail), ccl_const_ub(E, U).
ccl_cpp_ub_vars(L, base(Q, _), Ds) :- ccl_lang(cpp), memberchk(constexpr, Q), !, forall(( member(var(N, _, E), Ds), atom(N), compound(E) ), ccl_cpp_ub_check(L, E, ['constexpr variable \'', N, '\' must be initialized by a constant expression'])).
ccl_cpp_ub_vars(_, _, _).
ccl_comma_at(L, E, S, Mode) :- \+ nb_current('$ccl_lib_unit', yes), integer(L), compound(E), nb_current('$ccl_file', F), atom(F), \+ catch(ir_hdr_lib_path(F), _, fail), !,
    ccl_comma_reach(Mode, R), findall(N, ccl_comma_walk(E, R, N), Ns0), ( Mode == all -> Ns = Ns0 ; ccl_init_when(Ns0, Mode, Now, Late), append(Now, Late, Ns) ), ( S == none -> P = none ; length(S, P) ), ccl_comma_put(Ns, F, L, P, 0).
ccl_comma_at(_, _, _, _).
%% ... AN INITIALIZER'S PART THAT NO PATH REACHES SAYS NONE (1.6.196; clang's Sema::DiagIfReachable, which holds a comma's left operand, a
%% shift's count and a division by zero of a static local to its function's CFG and of a file's object to one of its own): `int d = 1 ? 7 :
%% (4, 2);' and `1 || (3, 4)' say none behind what a constant decides, a comparison's words apart, which clang says at once; and a file's
%% constexpr object's and the in-class initializer of a static member that is not inline say none of the held ones at all. A bound's, an
%% enumerator's and their kin's, which no CFG has, are said in each part
ccl_comma_reach(const, dead) :- !.
ccl_comma_reach(all, all) :- !.
ccl_comma_reach(_, live).
%% C'S DEPRECATED NAME IN AN OPERAND THAT THE READ FOLDS OR DROPS (1.6.196; clang says it where its Sema resolves the name): an array's
%% bound, `int g[K];', an enumerator's value, a bit-field's width, an alignment's argument, a static assertion's condition, typeof's
%% operand, and _Generic's controlling expression and the associations that it does not choose -- a name, a member by `.' or `->', a
%% typedef or a tag in a cast, sizeof or _Alignof -- is noted as an operator's constant is, l(File, Line, deprecated(...), Key, At), which
%% the lowering says; a block's bound that the read does not fold is the lowering's own. Each said nothing
ccl_dep_at(L, E, S) :- ccl_lang(c), compound(E), integer(L), \+ nb_current('$ccl_lib_unit', yes), nb_current('$ccl_file', F), atom(F), \+ catch(ir_hdr_lib_path(F), _, fail), !,
    findall(W, ccl_dep_in(E, W), Ws), ( Ws == [] -> true ; length(S, P), ( nb_getval('$ccl_scope', Sc), Sc \== [], nb_current('$ccl_top_line', TL), integer(TL) -> At = TL ; At = file ), ccl_dep_put(Ws, F, L, P, At, 0) ).
ccl_dep_at(_, _, _).
ccl_dep_put([], _, _, _, _, _).
ccl_dep_put([W|Ws], F, L, P, At, I) :- ccl_gnu_note(l(F, L, W, F-P-dep(I), At)), I1 is I + 1, ccl_dep_put(Ws, F, L, P, At, I1).
ccl_dep_bound(L, E, S) :- ( compound(E), ( nb_getval('$ccl_scope', []) -> true ; catch(ccl_const_eval(E, _), _, fail) ) -> ccl_dep_at(L, E, S) ; true ).
ccl_dep_generic(L, C, As, E, S) :- ( ccl_lang(c) -> findall(X, ( member(A, As), ( A = assoc(_, X) ; A = default(X) ), X \== E ), Xs), ccl_dep_at(L, [C|Xs], S) ; true ).
ccl_dep_in(E, W) :- compound(E), functor(E, K, _), ccl_dep_in(K, E, W).
ccl_dep_in(id, id(N), W) :- !, atom(N), ccl_dep_name(N, W).
ccl_dep_in(str, _, _) :- !, fail.
ccl_dep_in(member, member(X, N), W) :- !, ( ccl_dep_in(X, W) ; ccl_dep_member(X, N, W) ).
ccl_dep_in(arrow, arrow(X, N), W) :- !, ( ccl_dep_in(X, W) ; ccl_dep_member(deref(X), N, W) ).
ccl_dep_in(cast, cast(T, X), W) :- !, ( ccl_dep_type(T, W) ; ccl_dep_in(X, W) ).
ccl_dep_in(K, E, W) :- memberchk(K, [sizeof_type, alignof_type, compound_lit]), !, arg(1, E, T), ccl_dep_type(T, W).
ccl_dep_in(_, E, W) :- E =.. [_|As], member(A, As), ccl_dep_in(A, W).
ccl_dep_name(N, W) :- ( ccl_enum_value(N, _), \+ ( ccl_declared(N, T), T \= base(_, [int]), T \= base(_, [enum(_, _)]) ) -> W = deprecated(N, M, at(DL, NN, enumerator)),
        ( ccl_en_find('$de'(N), d(DL, M)) -> NN = N ; ccl_en_find('$dea'(N), da(DL, M, NN)) -> true ; ccl_en_find('$t'(N), NN), ccl_en_find('$dt'(NN), d(DL, M)) ), !
    ; W = deprecated(N, M, DL), ccl_declared(N, T), nonvar(T), ccl_gattr_of(T, deprecated(DL, M)), ! ).
ccl_dep_member(X, N, deprecated(N, M, at(DL, N, member))) :- catch(( ccl_type_of(X, T), ccl_member_type(T, N, MT) ), _, fail), nonvar(MT), ccl_gattr_of(MT, deprecated(DL, M)), !.
ccl_dep_type(T, W) :- nonvar(T), ( T = ptr(_, T1) ; T = arr(_, T1) ; T = fn(T1, _, _) ), !, ccl_dep_type(T1, W).
ccl_dep_type(base(_, Ss), W) :- member(S, Ss), compound(S), ( S = typedef(N) -> atom(N), ccl_typedef_of(N, T), nonvar(T), ccl_gattr_of(T, deprecated(DL, M)), W = deprecated(N, M, at(DL, N, typedef))
    ; S =.. [K, Tag, none], memberchk(K, [struct, union, enum]), ccl_en_find('$dt'(Tag), d(DL, M)), W = deprecated(Tag, M, at(DL, Tag, tag)) ).
ccl_comma_put([], _, _, _, _).
ccl_comma_put([N|Ns], F, L, P, I) :- ( P == none -> K = none ; K = F-P-I ), ( nb_getval('$ccl_scope', []) -> Sc = file ; Sc = block ),
    ( Sc == block, nb_current('$ccl_top_line', TL), integer(TL) -> At = TL ; At = file ),   % a word that clang says at once: in a block before the function's commas, which it says at the body's end (1.6.185)
    ( N = cmp(Kd) -> ccl_gnu_note(l(F, L, fold_cmp(Kd), K, At)) ; N = logic(Op) -> ccl_gnu_note(l(F, L, logic_const(Op), K, At)) ; N = alignof(Sp) -> ccl_gnu_note(l(F, L, alignof_gnu(Sp), K, At)) ; N = prec(W) -> ccl_gnu_note(l(F, L, W, K, At)) ; ccl_gnu_note(c(F, L, K, Sc)) ), I1 is I + 1, ccl_comma_put(Ns, F, L, P, I1).
ccl_comma_walk(comma(A, B), R, N) :- !, ( ccl_comma_walk(A, R, N) ; ccl_comma_left(A, N), \+ ( R == dead, N == pure ) ; ccl_comma_walk(B, R, N) ).
ccl_comma_walk(bin(Op, A, B), R, N) :- memberchk(Op, ['&&', '||']), !, ( ccl_comma_walk(A, R, N) ; ir_ginit_arms(bin(Op, A, B), R, [_, _, RB]), ccl_comma_walk(B, RB, N) ; catch(( ccl_const_eval(bin(Op, A, B), V), integer(V), ir_logic_const(A, B) ), _, fail), N = logic(Op) ).   % ... a logical operator's constant where the read folds it, the lowering's where it lowers it (1.6.185, ir_logic_const/2)
ccl_comma_walk(alignof_expr(X), R, N) :- ccl_marked(alignof(Sp), alignof_expr(X)), ( compound(X), ccl_comma_walk(X, R, N) ; N = alignof(Sp) ).   % ... C's `_Alignof' of an expression (1.6.185)
ccl_comma_walk(X, R, N) :- compound(X), \+ ( X = sizeof(_), ccl_lang(c) ), \+ ( functor(X, K, _), memberchk(K, [str, wstr, base, ptr, fn, init, arr, sizeof_type, alignof_type]) ), \+ ( X = alignof_expr(_), ccl_marked(alignof(_), X) ), X =.. [_|As], ir_ginit_arms(X, R, Rs), ir_ginit_arm(As, Rs, A, RA), compound(A), ccl_comma_walk(A, RA, N).
ccl_comma_walk(bin(Op, A, B), _, N) :- memberchk(Op, ['&', '|', '^', '<<', '>>']), ir_prec_form(Op, A, B, W), N = prec(W).   % ... AND AN OPERATOR'S PRECEDENCE (1.6.196; ir_prec_form/4, ir_cond_prec/2), the W-th of its form at the line, which the file's tokens confirm (dr_token_line/4): `enum { F = 1 << 2 + 1 };', `int m[2 | K == 3];' and `int x = 1 + !K ? 2 : 3;' said none
ccl_comma_walk(cond(C, _, _), _, N) :- ir_cond_prec(C, Op), N = prec(prec_cond(Op)).
ccl_comma_walk(bin(Op, A, B), _, N) :- memberchk(Op, ['==', '!=', '<', '>', '<=', '>=', '&']), ir_lnot_form(Op, A, B, K), N = prec(lnot(Op, K)).   % ... and a logical not on the left of a comparison (1.6.196): `enum { A = !K == 2 };', `int b : !K == 0;'
ccl_comma_left(A, cmp(K)) :- A = bin(Op, _, _), ccl_comma_cmp(Op, K), \+ ccl_marked(paren, A), !.   % a comparison in parentheses has no word of its own (1.6.185)
ccl_comma_left(A, pure) :- \+ ( A = bin(Op, _, _), ccl_comma_cmp(Op, _), \+ ccl_marked(paren, A) ), ccl_comma_pure(A).
ccl_comma_pure(X) :- compound(X), functor(X, K, 1), memberchk(K, [int, float, ldbl, quad, chr, id, sizeof, sizeof_type, alignof_type, alignof_expr]), !.
ccl_comma_pure(X) :- compound(X), functor(X, K, 1), memberchk(K, [neg, pos, bitnot, not]), !, arg(1, X, E), ccl_comma_pure(E).
ccl_comma_pure(bin(_, A, B)) :- !, ccl_comma_pure(A), ccl_comma_pure(B).   % a comparison under another operator too (1.6.185)
ccl_comma_pure(cast(T, E)) :- !, \+ T = base(_, [void]), ccl_comma_pure(E).
ccl_comma_pure(comma(_, B)) :- ccl_comma_pure(B).
ccl_comma_cmp('==', equality) :- !.
ccl_comma_cmp('!=', inequality) :- !.
ccl_comma_cmp(Op, relational) :- memberchk(Op, ['<', '>', '<=', '>=']).
ccl_comma_here(S, S, S).
%% THE READ'S MARKS OF A TERM (1.6.185): a comparison in parentheses, `paren', and C's `_Alignof' or C23's `alignof' of an
%% expression, alignof(Spelling), which the tree holds not -- the last sixteen marks that the read kept on its road, b_setval's,
%% so that a road that the read leaves takes its marks with it; a mark is the term itself, so two equal terms share it
ccl_mark(Tag, T) :- ( nb_current('$ccl_marks', M0), is_list(M0) -> true ; M0 = [] ), ccl_first_n(16, [Tag-T|M0], M1), b_setval('$ccl_marks', M1).
ccl_marked(Tag, T) :- nb_current('$ccl_marks', M), is_list(M), member(Tag0-T0, M), T0 == T, Tag0 = Tag, !.
ccl_first_n(N, L, F) :- length(L, Len), ( Len =< N -> F = L ; length(F, N), append(F, _, L) ).
%% ... a comparison in parentheses: clang's DiagnoseUnusedComparison asks the operand itself, and a parenthesized one is no
%% comparison to it -- `((1 == 1), 2)' is `left operand of comma operator has no effect', where `(1 == 1, 2)' is the comparison's
ccl_paren_mark(E) :- nonvar(E), E = bin(Op, _, _), ccl_comma_cmp(Op, _), !, ccl_mark(paren, E).
ccl_paren_mark(_).
ccl_comma_once(Xs, Seen, Ys) :- ccl_comma_once_(Xs, Seen, Zs), ccl_prec_number(Zs, [], Ys).
ccl_comma_once_([], _, []).
ccl_comma_once_([X|Xs], Seen, Ys) :- ( ( X = c(_, _, K, _) ; X = l(_, _, _, K, _) ; X = h(_, _, _, K, _) ), K \== none -> ( memberchk(K, Seen) -> Ys = Ys1, Seen1 = Seen ; Ys = [X|Ys1], Seen1 = [K|Seen] ) ; Ys = [X|Ys1], Seen1 = Seen ), ccl_comma_once_(Xs, Seen1, Ys1).
%% ... the precedence words of one form at one line numbered, once each is there once (1.6.196)
ccl_prec_number([], _, []).
ccl_prec_number([X|Xs], Seen, [Y|Ys]) :- ( X = l(F, L, W0, K, At), nonvar(W0), W0 =.. [P|As], memberchk(P-As, [prec_bit-[_, _, _], prec_shift-[_, _, _], prec_cond-[_], lnot-[_, _]]) -> findall(x, ( member(S, Seen), S == p(F, L, W0) ), Ns), length(Ns, N0), N is N0 + 1, append([P|As], [N], W1), W =.. W1, Y = l(F, L, W, K, At), Seen1 = [p(F, L, W0)|Seen]
    ; Y = X, Seen1 = Seen ), ccl_prec_number(Xs, Seen1, Ys).
%% ... what C17 6.6/6 takes not: an object's name (an enumerator is a constant), a floating value but a cast's own literal, a
%% comma, an address; an operand of sizeof, alignof and offsetof is no part of it
ccl_nonice(id(N)) :- !, atom(N), \+ ccl_enum_value(N, _), \+ ccl_c_constexpr(N).
ccl_nonice(call(id(F), As)) :- !, ( atom(F), sub_atom(F, 0, _, _, '__builtin_') -> member(A, As), compound(A), ccl_nonice(A), ! ; true ).   % a builtin that folds is a constant over constants
ccl_nonice(X) :- compound(X), functor(X, F, _), memberchk(F, [sizeof, sizeof_type, alignof_type, alignof_expr, offsetof]), !, fail.
ccl_nonice(cast(_, E)) :- !, ccl_nonice_operand(E).
ccl_nonice(ccast(_, _, E)) :- !, ccl_nonice_operand(E).
ccl_nonice(X) :- ccl_float_shaped(X), !.
ccl_nonice(comma(_, _)) :- !.
%% ... A COMMA IN AN OPERAND THAT IS NOT EVALUATED IS NONE OF ITS (1.6.196; C17 6.6/3, clang's CheckICE, IK_ICEIfUnevaluated): `int a[1 ? 2 :
%% (3, 4)];' and `0 && (3, 4)' are integer constant expressions, where `0 && k' is none; each was a fold of a variable length array
ccl_nonice(cond(C, A, B)) :- !, ( ccl_nonice(C) -> true ; ccl_nonice_uneval(A) -> true ; ccl_nonice_uneval(B) -> true ; catch(ccl_const_eval(C, V), _, fail), ( V \== 0 -> ccl_nonice(A) ; ccl_nonice(B) ) ).
ccl_nonice(bin(Op, A, B)) :- memberchk(Op-Z, ['&&'-0, '||'-1]), !, ( ccl_nonice(A) -> true ; ccl_nonice_uneval(B) -> true ; catch(ccl_const_eval(A, X), _, fail), ( X \== 0 -> X1 = 1 ; X1 = 0 ), X1 \== Z, ccl_nonice(B) ).
ccl_nonice(addr(_)) :- !.
ccl_nonice(X) :- compound(X), X =.. [_|As], member(A, As), compound(A), ccl_nonice(A), !.
ccl_nonice_operand(E) :- compound(E), functor(E, K, 1), memberchk(K, [float, ldbl, quad]), !, fail.   % a floating literal, the cast's own
%% C23'S constexpr OBJECT IS A CONSTANT (1.6.196; C23 6.6/8): a block's by its frame's value ('$cv'(N)), the file's by its table; `int a[n];' over one had
%% the word of a folded array, and a comparison beside one none
ccl_c_constexpr(N) :- ccl_lang(c), nb_getval('$ccl_scope', Fs), ( ccl_frame_with(Fs, N, F) -> ccl_fr_in(F, '$cv'(N), _) ; nb_current('$ccl_cexprs', Cx), memberchk(N, Cx) ), !.
ccl_nonice_operand(E) :- catch(ccl_type_of(E, T), _, fail), T \== unknown, catch(ccl_is_float(T), _, fail), !.
ccl_nonice_operand(E) :- ccl_nonice(E).
ccl_nonice_uneval(E) :- ccl_uncomma(E, E1), ccl_nonice(E1), !.
ccl_uncomma(comma(A, B), bin('+', A1, B1)) :- !, ccl_uncomma(A, A1), ccl_uncomma(B, B1).
ccl_uncomma(X, Y) :- compound(X), X \= str(_), !, X =.. [F|As], ccl_uncommas(As, Bs), Y =.. [F|Bs].
ccl_uncomma(X, X).
ccl_uncommas([], []).
ccl_uncommas([A|As], [B|Bs]) :- ccl_uncomma(A, B), ccl_uncommas(As, Bs).
%% AN UNDECLARED NAME IN AN OPERAND'S TYPE OF A CONSTANT THAT THE READ FOLDS (1.6.183; the lowering's ir_undeclared_tname/2): C's
%% enumerator and _Static_assert over `sizeof(N)' or `sizeof(N *)' of a name that names no type -- the reader's seeded `wchar_t'
%% among them -- are refused in clang's words, `use of undeclared identifier 'N'' and behind a pointer `expected expression' after
%% it; the enumerator was the pointer's size, the program taken, and the assertion `not an integral constant expression'
ccl_undecl_operand(E) :- ccl_lang(c), compound(E), ck_sub_term(X, E), compound(X), ( X = sizeof_type(T) ; X = alignof_type(T) ; X = cast(T, _), T = ptr(_, _) ), catch(ir_undeclared_tname(T, W), _, fail), !,
    ccl_undecl_here(F, L), ( W = undeclared_star(N) -> atomic_list_concat(['use of undeclared identifier \'', N, '\''], M), ccl_undecl_alignof(X, F, L, Ctx), ccl_rc_throw(error(refusal2(M, 'expected expression', here(F, L)), Ctx))
    ; W = undeclared_use(N), atomic_list_concat(['use of undeclared identifier \'', N, '\''], M), ccl_rc_throw(error(refusal(M, here(F, L)), _)) ).
ccl_undecl_operand(E) :- ccl_lang(c), compound(E), \+ nb_current('$ccl_in_param', yes), ck_sub_term(X, E), compound(X), ( X = sizeof(id(N)) ; X = alignof_expr(id(N)) ), atom(N),
    \+ sub_atom(N, 0, _, _, '__'), \+ ccl_use_known(N), !,   % ... AND AN OPERAND THAT IS A NAME THAT NOTHING DECLARES (1.6.185): `sizeof(foo_t)', `_Alignof(foo_t)' -- a bound's took no word, an enumerator's was `expression is not an integer constant expression'
    ccl_undecl_here(F, L), atomic_list_concat(['use of undeclared identifier \'', N, '\''], M), ccl_rc_throw(error(refusal(M, here(F, L)), early)).
ccl_undecl_operand(_).
%% ... at the reader's line, or at the assertion's own, which is read past its `;' (1.6.196)
ccl_undecl_here(F, L) :- ccl_here(F, L0), ( nb_current('$ccl_undecl_line', L1), integer(L1) -> L = L1 ; L = L0 ).
%% ... AND A NAME THAT NOTHING DECLARES IN GCC'S `aligned' (1.6.189; clang's Sema of the attribute's argument): `int x
%% __attribute__((aligned(zz)));', and a typedef's `aligned(sizeof(w2))' that names the typedef itself with no earlier `w2',
%% are `use of undeclared identifier' at the attribute's line, in C, where the name is never a member's or a parameter's; they
%% took no word, the alignment the natural one, and the second's layout asked its own alignment again with no end
ccl_undecl_attr(E) :- ccl_lang(c), \+ nb_current('$ccl_in_param', yes), compound(E), ccl_named_in(X, E), X = id(N), atom(N),
    \+ sub_atom(N, 0, _, _, '__'), \+ ccl_use_known(N), !,
    ccl_undecl_here(F, L), atomic_list_concat(['use of undeclared identifier \'', N, '\''], M), ccl_rc_throw(error(refusal(M, here(F, L)), early)).
ccl_undecl_attr(E) :- ccl_undecl_operand(E).
%% ... an enumerator's: the value that names it is none, as clang goes on (1.6.196)
ccl_undecl_value(V, V) :- \+ ccl_prog_text, !, ccl_undecl_operand(V).   % a library header's read has not every name
ccl_undecl_value(V0, V) :- ccl_undecl_attr(V0), ( ccl_rc_on, ccl_lang(c), ( ccl_undecl_in(V0) ; ccl_sz_bad(V0) ) -> V = none ; V = V0 ).
ccl_undecl_in(E) :- compound(E), ( ccl_named_in(X, E), ( X = id(N) ; X = sizeof(id(N)) ; X = alignof_expr(id(N)) ), atom(N), \+ sub_atom(N, 0, _, _, '__'), \+ ccl_use_known(N)
    ; ck_sub_term(X, E), compound(X), ( X = sizeof_type(T) ; X = alignof_type(T) ; X = cast(T, _), T = ptr(_, _) ), catch(ir_undeclared_tname(T, _), _, fail) ), !.
%% ... AND IN A BOUND OF THE FILE'S SCOPE OR OF A MEMBER AND IN A BIT-FIELD'S WIDTH (1.6.196): `struct C { int a[zz]; };' and `int b : zz;' took no
%% word, the member of no size, and a file's `int a[zz];' was `variable length array declaration not allowed at file scope'; a call of what
%% nothing declares is `call to undeclared function 'g'', a member of an object that has none clang's words of it. In C++ a name that the file
%% writes nowhere else, with no header to declare it, since a class's own members and its bases' are no names of the read's
%% ... an expression's compound sub-terms whose names are looked up: none of offsetof's designator, of a statement expression or of a list
ccl_named_in(X, E) :- compound(E), ( X = E ; functor(E, K, _), \+ memberchk(K, [offsetof, stmt_expr, init, str, wstr]), E =.. [_|As], member(A, As), ccl_named_in(X, A) ).
ccl_undecl_bounds(T) :- ccl_lang(cpp), !, ( compound(T), T = arr(B, E) -> ( compound(B), ck_sub_term(X, B), compound(X), X = id(N), atom(N), \+ ccl_use_known(N), catch(dr_syn_undeclared(N), _, fail) -> ccl_refuse(['use of undeclared identifier \'', N, '\'']) ; ccl_undecl_bounds(E) ) ; true ).
ccl_undecl_bounds(T) :- nonvar(T), ( T = arr(B, E) ; T = ptr(_, E), B = none ), !, ( compound(B) -> ccl_undecl_bound(B) ; true ), ccl_undecl_bounds(E).
ccl_undecl_bounds(_).
%% ... a file's declaration over such a name is none, whose name says nothing more: the refusal is thrown where the read goes on (ccl_rc_on/0)
ccl_undecl_file_bounds(T) :- ccl_rc_on, !, nb_setval('$ccl_goon', no), catch(ccl_undecl_bounds(T), E, true), nb_setval('$ccl_goon', yes), ( var(E) -> true ; throw(E) ).
ccl_undecl_file_bounds(T) :- ccl_undecl_bounds(T).
ccl_undecl_bound(B) :- ccl_named_in(X, B), X = call(id(N), _), atom(N), \+ sub_atom(N, 0, _, _, '__'), \+ ccl_use_known(N), \+ nb_current('$ccl_in_param', yes), !,
    ccl_refuse(['call to undeclared function \'', N, '\'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]']).
ccl_undecl_bound(B) :- ccl_named_in(X, B), X = member(id(O), M), atom(O), atom(M), ccl_use_known(O), catch(ccl_type_of(id(O), T0), _, fail), T0 \== unknown, catch(ccl_resolve_type(T0, R), _, fail), ccl_undecl_member(R, T0, M, W), !, ccl_refuse(W).
ccl_undecl_bound(B) :- ccl_named_in(X, B), ( X = sizeof_type(T) ; X = alignof_type(T) ), catch(ccl_mf_incomplete(T), _, fail), T = base(_, [S]), compound(S), S =.. [K, Tag|_], !,   % ... an incomplete record's size
    ( X = sizeof_type(_) -> W = sizeof ; W = alignof ), ccl_here(F, L), ( catch(dr_tag_line(F, K, Tag, L0), _, fail) -> true ; L0 = L ), atomic_list_concat([K, ' ', Tag], A),
    ccl_refuse_noted(F, L, ['invalid application of \'', W, '\' to an incomplete type \'', A, '\''], [n(F, L0, ['forward declaration of \'', A, '\''])]).
ccl_undecl_bound(B) :- ccl_undecl_attr(B).
ccl_undecl_member(R, T0, M, ['no member named \'', M, '\' in \'', A, '\'']) :- R = base(_, [S]), compound(S), S =.. [K, _|_], memberchk(K, [struct, union]), !, catch(ccl_members_of(R, Ms), _, fail), \+ memberchk(member(_, M, _), Ms), \+ member(member(_, '$anon', _), Ms), \+ ( member(member(_, G, _), Ms), atom(G), sub_atom(G, 0, 1, _, '$') ), ccl_mf_text(T0, A).
ccl_undecl_member(R, T0, _, ['member reference base type \'', A, '\' is not a structure or union']) :- ccl_mf_text(T0, A), \+ R = base(_, [typedef(_)]).
%% ... AND `_Alignof(N *)' SAYS ITS GNU WORD AFTER THE TWO ERRORS (1.6.187; clang reads `N * )' as an expression, which it refuses, and
%% says that the operator applies to an expression after it): `'_Alignof' applied to an expression is a GNU extension', a note of the
%% read at the error's line, which a refusal of the context `early' says after it; it said no word
ccl_undecl_alignof(X, F, L, early) :- X = alignof_type(_), ccl_marked(alignof(Sp), X), !, ccl_gnu_note(l(F, L, alignof_gnu(Sp), none, file)).
ccl_undecl_alignof(_, _, _, _).
%% accumulators as difference lists: declarations, typedefs, tags, enumerators
ccl_collect_items([], D, D, T, T, G, G, E, E).
ccl_collect_items([I|Is], D0, D, T0, T, G0, G, E0, E) :-
    ccl_collect_item(I, D0, D1, T0, T1, G0, G1, E0, E1),
    ccl_collect_items(Is, D1, D, T1, T, G1, G, E1, E).
ccl_collect_item(include(_, _, file(_, _, U)), D0, D, T0, T, G0, G, E0, E) :- !, ccl_collect_unit(U, D0, D, T0, T, G0, G, E0, E).
ccl_collect_item(include(_, _, _), D, D, T, T, G, G, E, E) :- !.
ccl_collect_item(declaration(_, _, Base, Vs), D0, D, T, T, G0, G, E0, E) :- !,
    ccl_collect_type(Base, G0, G1, E0, E1), ccl_collect_vars(Vs, D0, D, G1, G, E1, E).
ccl_collect_item(typedef(_, Vs), D, D, T0, T, G0, G, E0, E) :- !, ccl_collect_typedefs(Vs, T0, T, G0, G, E0, E1), ccl_collect_typedef_enum(Vs, E1, E).
ccl_collect_item(declare(_, Base), D, D, T, T, G0, G, E0, E) :- !, ccl_collect_type(Base, G0, G, E0, E).
ccl_collect_item(function(_, _, _, Name, _, _, _), D, D, T, T, G, G, E, E) :- \+ atom(Name), !.   % C++: a method defined out of its class
ccl_collect_item(function(_, _, Ret, Name, Ps, V, Body), [Name-fn(Ret, Ps, V)|D], D, T0, T, G0, G, E0, E) :- !,
    ccl_collect_type(Ret, G0, G1, E0, E1), ccl_collect_params(Ps, G1, G2, E1, E2), ccl_stmt_typedefs(Body, T0, T, G2, G, E2, E).
ccl_collect_item(extern_c(_, Is), D0, D, T0, T, G0, G, E0, E) :- !, ccl_collect_items(Is, D0, D, T0, T, G0, G, E0, E).      % C++: what the block declares
ccl_collect_item(namespace(_, _, Is), D0, D, T0, T, G0, G, E0, E) :- !, ccl_collect_items(Is, D0, D, T0, T, G0, G, E0, E).   % by its bare name, for now
ccl_collect_item(template(_, _, I), D, D, T, T, G, G, E, E) :- ( I = typedef(_, _) ; I = declaration(_, _, _, _) ), !.   % an alias or variable template: the desugaring's, not a typedef (std::pmr::vector shares std::vector's flattened name)
ccl_collect_item(template(_, _, I), D0, D, T0, T, G0, G, E0, E) :- !, ccl_collect_item(I, D0, D, T0, T, G0, G, E0, E).
ccl_collect_item(_, D, D, T, T, G, G, E, E).
%% a typedef inside a function's body joins no table: NOT IN C++ (0.127), where the desugaring substitutes it into the
%% statements of its block and notes it only for them (cpp_scoped_typedefs): one table holding every block's `using _Tp =
%% ...;' made `_Tp' a KNOWN name to every rule that tells a template's own parameter by the tables not knowing it (0.126
%% worked round it twice, cpp_callee_param_type and cpp_lambda_params); NOR IN C (1.6.2), where the check and the
%% lowering note it as they walk its block (ccl_block_typedefs/1): the one table, the first block's first, gave every
%% block of the unit the first block's type, and a file-scope typedef of the name after it lost to it (`void f(void) {
%% typedef double T; } typedef int T;' made main's `T z = 3' a double). Its types' tags and enumerators are still the unit's.
ccl_stmt_typedefs(typedef(_, Vs), T, T, G0, G, E0, E) :- !, ccl_collect_typedef_types(Vs, G0, G, E0, E).
ccl_stmt_typedefs(block(Is), T0, T, G0, G, E0, E) :- !, ccl_stmts_typedefs(Is, T0, T, G0, G, E0, E).
ccl_stmt_typedefs(declare(_, B), T, T, G0, G, E0, E) :- !, ccl_collect_block_type(B, G0, G, E0, E).                   % a tag or an ENUM declared in a block: its enumerators are names the passes look up (0.108), in C after the file's (1.6.30)
ccl_stmt_typedefs(declaration(_, _, B, _), T, T, G0, G, E0, E) :- !, ccl_collect_block_type(B, G0, G, E0, E).
ccl_stmt_typedefs('$splice'(Is), T0, T, G0, G, E0, E) :- !, ccl_stmts_typedefs(Is, T0, T, G0, G, E0, E).
ccl_stmt_typedefs(S, T0, T, G0, G, E0, E) :- ccl_stmt_kids(S, Ks), !, ccl_stmts_typedefs(Ks, T0, T, G0, G, E0, E).
ccl_stmt_typedefs(_, T, T, G, G, E, E).
ccl_stmts_typedefs([], T, T, G, G, E, E).
ccl_stmts_typedefs([S|Ss], T0, T, G0, G, E0, E) :- ccl_stmt_typedefs(S, T0, T1, G0, G1, E0, E1), ccl_stmts_typedefs(Ss, T1, T, G1, G, E1, E).
%% ... IN C A BLOCK'S ENUMERATORS GO AFTER THE FILE'S (1.6.30): a use of one in its block is its value already
%% (ccl_block_enum_value/2), and a use of the name outside every block is the file's, which a block's earlier in the unit
%% took -- the list is asked first to last; and in C++ since 1.6.193, where a block's one that hides has a name of its own (cpp_enum_hides/4)
ccl_collect_block_type(B, G0, G, E0, E) :- ( nb_current('$ccl_eretry', R0) -> true ; R0 = [] ), ccl_collect_type(B, G0, G, EB, []), E = E0, ccl_blk_retry(R0),
    ( nb_current('$ccl_blk_enums_acc', A0) -> true ; A0 = [] ), append(A0, EB, A1), nb_setval('$ccl_blk_enums_acc', A1).
ccl_stmt_kids(if(_, _, A, B), [A, B]).           ccl_stmt_kids(if_constexpr(_, _, A, B), [A, B]).   ccl_stmt_kids(if_consteval(_, _, A, B), [A, B]).
ccl_stmt_kids(while(_, _, S), [S]).              ccl_stmt_kids(do(_, S, _), [S]).                   ccl_stmt_kids(for(_, _, _, _, S), [S]).
ccl_stmt_kids(for_each(_, _, _, S), [S]).        ccl_stmt_kids(switch(_, _, S), [S]).               ccl_stmt_kids(case(_, _, S), [S]).
ccl_stmt_kids(try(_, B, Cs), [B|Ks]) :- is_list(Cs), findall(X, ( member(C, Cs), compound(C), C =.. As, last(As, X) ), Ks).   % a try block's and its handlers' enumerations and tags (1.6.193): `try { enum { m = 5 }; ... m }' was `use of undeclared identifier 'm''
ccl_stmt_kids(default(_, S), [S]).               ccl_stmt_kids(label(_, _, S), [S]).                ccl_stmt_kids(defer(_, _, S), [S]).
ccl_collect_unit(unit(Is), D0, D, T0, T, G0, G, E0, E) :- !, ccl_collect_items(Is, D0, D, T0, T, G0, G, E0, E).
ccl_collect_unit(partial(U, _, _), D0, D, T0, T, G0, G, E0, E) :- !, ccl_collect_unit(U, D0, D, T0, T, G0, G, E0, E).
ccl_collect_unit(summary(F), D0, D, T0, T, G0, G, E0, E) :- !,                  % a C++ library header's summary (ccl_include)
    ccl_sum_load(F, Ds, Ts, Gs, Es, Tmpls, Names), append(Ds, D, D0), append(Ts, T, T0), append(Gs, G, G0), append(Es, E, E0),
    ccl_note_templates(Tmpls), ccl_add_envs(Names).
ccl_collect_unit(_, D, D, T, T, G, G, E, E).
ccl_collect_vars([], D, D, G, G, E, E).
ccl_collect_vars([var(N, _, _)|Vs], D0, D, G0, G, E0, E) :- \+ atom(N), !, ccl_collect_vars(Vs, D0, D, G0, G, E0, E).   % C++: a member defined out of its class (Counter::made), the class step's
ccl_collect_vars([var(_, fn(_, _, _), delete)|Vs], D0, D, G0, G, E0, E) :- !, ccl_collect_vars(Vs, D0, D, G0, G, E0, E).   % A DELETED FUNCTION TYPES NO CALL OF ITS NAME (0.201): the table keeps one type a name, and libc++'s poison pill `void make_error_code() = delete;' (std::__adl_only), noted first, answered `std::make_error_code(e)' with void
ccl_collect_vars([var(_, fn(_, _, _), deleted(_))|Vs], D0, D, G0, G, E0, E) :- !, ccl_collect_vars(Vs, D0, D, G0, G, E0, E).   % ... and one deleted with its reason (0.257)
ccl_collect_vars([var(N, Ty, _)|Vs], [N-Ty|D0], D, G0, G, E0, E) :- ccl_collect_type(Ty, G0, G1, E0, E1), ccl_collect_vars(Vs, D0, D, G1, G, E1, E).
ccl_collect_typedefs([], T, T, G, G, E, E).
ccl_collect_typedefs([var(N, Ty, _)|Vs], [N-Ty|T0], T, G0, G, E0, E) :- ccl_collect_type(Ty, G0, G1, E0, E1), ccl_collect_typedefs(Vs, T0, T, G1, G, E1, E).
%% C++: AN UNNAMED ENUM THAT A TYPEDEF NAMES IS OF THAT NAME (1.6.111; [dcl.enum]/5, [dcl.typedef]/9): each enumerator of
%% `typedef enum { A0, A1 } AT;' is an `AT', its enum's name beside it ('$t'(A0)-'AT'), as clang has it -- `f(A0)' over `int f(AT)'
%% was `no matching function for call to 'f'', the enumerator an int, and `A1 == B1' compared with no word -- in the table that the
%% read keeps, the first typedef's (ccl_typedef_enum/2), and in the one that the passes' rebuild makes
ccl_collect_typedef_enum(Vs, E0, E) :- ccl_lang(cpp), Vs = [var(N, base(_, [enum(anon, Es)]), _)|_], atom(N), is_list(Es), !, findall('$t'(X)-N, member(enumerator(X, _), Es), Ts), append(Ts, E, E0).
ccl_collect_typedef_enum(Vs, E0, E) :- ccl_lang(c), Vs = [var(N, base(_, [enum(anon, Es)]), _)|_], atom(N), is_list(Es), !, findall('$ta'(X)-N, member(enumerator(X, _), Es), Ts), append(Ts, E, E0).   % C's: the name alone, its enumerators ints (1.6.111)
ccl_collect_typedef_enum(_, E, E).
ccl_typedef_enum(N, base(_, [enum(anon, Es)])) :- ccl_lang(cpp), atom(N), is_list(Es), member(enumerator(X0, _), Es), !, \+ ( ccl_declared(X0, base(_, [typedef(_)])) ),
    forall(member(enumerator(X, _), Es), ccl_declare(X, base([], [typedef(N)]))),
    findall('$t'(X)-N, member(enumerator(X, _), Es), Ts), ccl_en_add(Ts).
ccl_typedef_enum(N, base(_, [enum(anon, Es)])) :- ccl_lang(c), atom(N), is_list(Es), member(enumerator(X0, _), Es), !,
    (   ccl_en_find('$ta'(X0), _) -> true   % NOTED ONCE, AND READ AGAIN (1.6.168): the test failed the item where its enumerators were noted already, `typedef enum { A, B } t;' a second time `could not read this item' -- the text of a library header in a flattened read of the program's own header, under the unit's tables (Apple's `idtype_t' of <stdlib.h>), and the program's own second definition, which the walk of the redefinitions refuses in clang's words
    ;   findall('$ta'(X)-N, member(enumerator(X, _), Es), Ts), ccl_en_add(Ts) ).
ccl_typedef_enum(_, _).
ccl_collect_typedef_types([], G, G, E, E).
ccl_collect_typedef_types([var(_, Ty, _)|Vs], G0, G, E0, E) :- ccl_collect_type(Ty, G0, G1, E0, E1), ccl_collect_typedef_types(Vs, G1, G, E1, E).
ccl_collect_params([], G, G, E, E).
ccl_collect_params([param(Ty, _)|Ps], G0, G, E0, E) :- ccl_collect_type(Ty, G0, G1, E0, E1), ccl_collect_params(Ps, G1, G, E1, E).
ccl_collect_params([param(Ty, _, _)|Ps], G0, G, E0, E) :- ccl_collect_type(Ty, G0, G1, E0, E1), ccl_collect_params(Ps, G1, G, E1, E).   % C++: a default argument
ccl_collect_type(base(Q, Specs), G0, G, E0, E) :- !, ccl_collect_deps(Q, E0, E1), ccl_collect_specs(Specs, G0, G, E1, E).   % a deprecated tag's and enumerator's marks (1.6.125, ccl_collect_deps/3)
ccl_collect_type(ptr(Q, Ty), G0, G, E0, E) :- !, ccl_collect_deps(Q, E0, E1), ccl_collect_type(Ty, G0, G, E1, E).
ccl_collect_type(ref(_, Ty), G0, G, E0, E) :- !, ccl_collect_type(Ty, G0, G, E0, E).       % C++'s references
ccl_collect_type(rref(_, Ty), G0, G, E0, E) :- !, ccl_collect_type(Ty, G0, G, E0, E).
ccl_collect_type(block(_, Ty), G0, G, E0, E) :- !, ccl_collect_type(Ty, G0, G, E0, E).
ccl_collect_type(arr(_, Ty), G0, G, E0, E) :- !, ccl_collect_type(Ty, G0, G, E0, E).
ccl_collect_type(fn(R, Ps, _), G0, G, E0, E) :- !, ccl_collect_type(R, G0, G1, E0, E1), ccl_collect_params(Ps, G1, G, E1, E).
ccl_collect_type(_, G, G, E, E).
ccl_collect_specs([], G, G, E, E).
ccl_collect_specs([S|Ss], G0, G, E0, E) :- ccl_collect_spec(S, G0, G1, E0, E1), ccl_collect_specs(Ss, G1, G, E1, E).
ccl_collect_spec(class(_, Tag, _, Ms), G0, G, E0, E) :- !, ( \+ atom(Tag) -> G1 = G0 ; Tag == anon -> G1 = G0 ; G0 = [Tag-Ms|G1] ), ccl_collect_members(Ms, G1, G, E0, E).   % C++: a class is a tag too (a specialization's template-id name is the desugaring's)
ccl_collect_spec(struct(Tag, Ms), G0, G, E0, E) :- Ms \== none, !, ( \+ atom(Tag) -> G1 = G0 ; Tag == anon -> G1 = G0 ; G0 = [Tag-Ms|G1] ), ccl_collect_members(Ms, G1, G, E0, E).
ccl_collect_spec(union(Tag, Ms), G0, G, E0, E) :- Ms \== none, !, ( Tag == anon -> G1 = G0 ; ccl_union_tag_ms(Ms, Ms1), G0 = [Tag-Ms1|G1] ), ccl_collect_members(Ms, G1, G, E0, E).
ccl_collect_spec(enum(Tag, Es), G0, G, E0, E) :- Es \== none, !, ( Tag == anon -> G = G0 ; G0 = [Tag-Es|G] ), ccl_collect_enum_values(Es, E0, E1), ccl_collect_enum_tags(Tag, Es, E1, E).
%% C++: a scoped enum, marked as one (0.127). ITS ENUMERATORS ARE NO NAMES OF THE ENCLOSING SCOPE (1.6.194; [dcl.enum]/11): the table answers a
%% bare name by its first entry, and `n::t' of `namespace n { enum { t = 11 }; }' after `enum class E { t = 5 };' was E's 5, with no
%% word. They are kept apart and stand after every other entry, where E::t's own road and a using enum find them
ccl_collect_spec(enum_class(Tag, Es), [Tag-Es|G], G, E, E) :- Es \== none, !, ccl_collect_enum_values(Es, S0, S1), ccl_collect_enum_tags(Tag, Es, S1, S2), ( atom(Tag) -> S2 = ['$s'(Tag)-1] ; S2 = [] ),
    ( nb_current('$ccl_scoped_acc', A0) -> true ; A0 = [] ), append(A0, S0, A1), nb_setval('$ccl_scoped_acc', A1).
ccl_collect_spec(_, G, G, E, E).
%% ... the entries of a scoped enumeration's enumerators, of a name that no other enumeration has: its tag would be the other's type
ccl_scoped_kept([], []).
ccl_scoped_kept([K-V|Es], Ks) :- ( ( K = '$t'(N) -> true ; N = K ), atom(N), ccl_en_find(N, _) -> Ks = Ks1 ; Ks = [K-V|Ks1] ), ccl_scoped_kept(Es, Ks1).
ccl_collect_members([], G, G, E, E).
ccl_collect_members([member(Ty, _, _)|Ms], G0, G, E0, E) :- !, ccl_collect_type(Ty, G0, G1, E0, E1), ccl_collect_members(Ms, G1, G, E1, E).
ccl_collect_members([tagdef(_, Ty)|Ms], G0, G, E0, E) :- !, ccl_collect_type(Ty, G0, G1, E0, E1), ccl_collect_members(Ms, G1, G, E1, E).   % ... and the bulk noter's twin of ccl_note_members/1's clause (1.6.123)
ccl_collect_members([_|Ms], G0, G, E0, E) :- ccl_collect_members(Ms, G0, G, E0, E).        % a C++ class's methods, labels, defaults
%% enumerators: a value may name an earlier one of the same enum, so the ones
%% met so far are kept in a closed list (never memberchk on the open accumulator:
%% it would bind its tail)
ccl_collect_enumerators([], _, _, E, E).
ccl_collect_enumerators([enum_base(_)|Es], Next, Sofar, E0, E) :- !, ccl_collect_enumerators(Es, Next, Sofar, E0, E).
ccl_collect_enumerators([enumerator(N, Ex)|Es], Next, Sofar, [N-V|E0], E) :-
    ( Ex == none -> V = Next ; ccl_const_eval_in(Ex, Sofar, V0) -> V = V0 ; V = Next, nb_setval('$ccl_ebad', yes) ),
    ccl_w_add(V, 1, Next1), ccl_collect_enumerators(Es, Next1, [N-V|Sofar], E0, E).   % wide: an enumerator past 2^60 is a big(_) (0.160)
%% AN ENUM WHOSE VALUES DO NOT FOLD HERE IS FOLDED AGAIN ONCE THE TABLE IS WRITTEN (0.195; ccl_enum_retries/0): the table of the
%% unit's enumerators is set once, at the end, so a value that names ANOTHER enum's enumerator of the unit -- `enum B { Y = X
%% + 1 };' after `enum A { X = 5 };', a header's, which the unit's own items come before -- or a named constant took the value
%% after the one before it: Y was 0 and `int arr[Y];' had no element, in C and in C++ alike, since the first enums. Such an
%% enum is kept ('$ccl_eretry'), folded again after the table is written and after the program's named constants are noted
%% (ccl_items_note_program/1), and its values put before the ones it had.
ccl_collect_enum_values(Es, E0, E) :- nb_setval('$ccl_ebad', no), ccl_collect_enumerators(Es, 0, [], E0, E), ( nb_current('$ccl_ebad', yes) -> ccl_enum_retry_add(Es) ; true ).
ccl_blk_retry(R0) :- ( nb_current('$ccl_eretry', R1), R1 \== R0, append(New0, R0, R1) -> findall(X, ( member(E, New0), ( E = blk(_) -> X = E ; X = blk(E) ) ), New), append(New, R0, R), nb_setval('$ccl_eretry', R) ; true ).
ccl_enum_retry_add(Es) :- ( nb_current('$ccl_eretry', L) -> true ; L = [] ), nb_setval('$ccl_eretry', [Es|L]).
ccl_enum_retries :- ( nb_current('$ccl_eretry', L), L \== [] -> reverse(L, Rs), ccl_enum_retry_each(Rs) ; true ).
ccl_enum_retry_each([]).
%% ... a block's (C++, 1.6.193), marked blk(Es) (ccl_blk_retry/1): its values go before no enumerator of the file's by the name, `enum {
%% B = B + 5 };' in a body under the file's B
ccl_enum_retry_each([blk(Es)|Rs]) :- !, ccl_retry_enumerators(Es, 0, yes, [], New0), ( nb_current('$ccl_efile', Fs) -> true ; Fs = [] ),
    findall(N-V, ( member(N-V, New0), \+ memberchk(N, Fs) ), New), ccl_en_add(New), ccl_enum_retry_each(Rs).
ccl_enum_retry_each([Es|Rs]) :- ccl_retry_enumerators(Es, 0, yes, [], New),
    ccl_en_add(New), ccl_enum_retry_each(Rs).
%% THE RETRY KEEPS A VALUE ONLY WHERE IT IS KNOWN: an initializer that folds now, or none after a known value. A placeholder of
%% the first pass is never put before the table's entries, which answer a bare name in the order the enums were read: libc++
%% 21's `_PartialOrdResult::__less = static_cast<signed char>(_OrdResult::__less)' folds nowhere here (a qualified name), and
%% its placeholder 0 put first made the bare `__less' 0 -- every partial_ordering compared false (`stdcompare.cpp' over libc++
%% 21, the first net of 0.195). An unknown enumerator is no value to a later initializer (`'$ccl_unknown'', ccl_enum_ids_in/3).
ccl_retry_enumerators([], _, _, _, []).
ccl_retry_enumerators([enum_base(_)|Es], Next, K, Sofar, New) :- !, ccl_retry_enumerators(Es, Next, K, Sofar, New).
ccl_retry_enumerators([enumerator(N, Ex)|Es], Next, K, Sofar, New) :-
    (   Ex == none -> K1 = K, V = Next
    ;   catch(ccl_const_eval_in(Ex, Sofar, V0), _, fail) -> K1 = yes, V = V0
    ;   K1 = no ), !,
    (   K1 == yes -> ccl_w_add(V, 1, Next1), New = [N-V|New1], Sofar1 = [N-V|Sofar]
    ;   Next1 = Next, New = New1, Sofar1 = [N-'$ccl_unknown'|Sofar] ),
    ccl_retry_enumerators(Es, Next1, K1, Sofar1, New1).
%% ONE EVALUATOR (0.128): the enumerators before are put in as their values, and the expression goes to ccl_const_eval/2 -- this
%% one had an arithmetic of its own, which read `(unsigned char) 300' as 300 and `-1 < 0u' as 1 where the parser's read gave 44 and 0
ccl_const_eval_in(Ex, Sofar, V) :- ccl_enum_ids_in(Ex, Sofar, Ex1), ccl_const_eval(Ex1, V).
ccl_enum_ids_in(id(N), Sofar, E) :- atom(N), memberchk(N-V, Sofar), !, ( integer(V) -> E = int(V) ; V == '$ccl_unknown' -> E = id(V) ; E = long(V) ).
ccl_enum_ids_in(T, _, T) :- \+ compound(T), !.
ccl_enum_ids_in(T, Sofar, T1) :- T =.. [F|As], ccl_enum_ids_in_l(As, Sofar, As1), T1 =.. [F|As1].
ccl_enum_ids_in_l([], _, []).
ccl_enum_ids_in_l([A|As], Sofar, [B|Bs]) :- ccl_enum_ids_in(A, Sofar, B), ccl_enum_ids_in_l(As, Sofar, Bs).
%% ... and in C++ each enumerator's ENUM beside its value, `'$t'(Name)-Tag' (0.127; ccl_enumerator_type/3 in ccl_infer): a named
%% enum's enumerator is of the enum's type ([dcl.enum]/5), an unnamed one's an int as in C
ccl_collect_enum_tags(Tag, Es, E0, E) :- ( ccl_enum_typed(Tag, Es) -> ccl_enum_tag_entries(Es, Tag, E0, E) ; E0 = E ).
%% ... and in C a named enum's: one with a FIXED underlying type, whose enumerators are of the enum's type (C23 6.7.2.2/15; 0.194,
%% at every level of C since 1.6.84, as clang has it), and since 1.6.109 every other, whose enumerators that no int holds are of
%% the type that the enum takes (ccl_enumerator_type/3, ccl_enum_best/2)
ccl_enum_typed(Tag, _) :- atom(Tag), Tag \== anon, !.
ccl_enum_tag_entries([], _, E, E).
ccl_enum_tag_entries([enumerator(N, _)|Es], Tag, ['$t'(N)-Tag|E0], E) :- !, ccl_enum_tag_entries(Es, Tag, E0, E).
ccl_enum_tag_entries([_|Es], Tag, E0, E) :- ccl_enum_tag_entries(Es, Tag, E0, E).

ccl_note_item(declaration(L, S, Base, Ds)) :- !, ccl_note_tags(Base),
    ( ccl_lang(c), \+ ccl_in_block -> ccl_kind_clashes(Ds), ccl_note_own_constant(declaration(L, S, Base, Ds)), ccl_declare_vars(Ds)   % a FILE-SCOPE one: a block's would stay in the table after its block
    ; ccl_declare_vars(Ds), ( ccl_in_block -> ccl_note_block_constants(Base, Ds), ccl_note_block_folds(Base, Ds), ccl_note_static_locals(S, Ds) ; true ) ).
ccl_note_item(typedef(_, Ds)) :- !, ( ccl_in_block -> ccl_note_block_typedefs(Ds), ( ccl_lang(c) -> ccl_block_typedefs(Ds) ; ccl_note_typedefs(Ds) ) ; ccl_typedef_clashes(Ds), ccl_note_typedefs(Ds) ).
ccl_note_item(declare(_, Base)) :- !, ccl_note_tags(Base).
ccl_note_item(function(_, _, _, Name, _, _, _)) :- \+ atom(Name), !.
ccl_note_item(function(_, _, Ret, Name, Ps, V, _)) :- !, ccl_note_tags(Ret), ccl_note_params(Ps), ccl_declare(Name, fn(Ret, Ps, V)).
ccl_note_item(namespace(_, _, Is)) :- !, ccl_note_each(Is).
ccl_note_item(extern_c(_, Is)) :- !, ccl_note_each(Is).
ccl_note_item(template(_, _, I)) :- ( I = typedef(_, _) ; I = declaration(_, _, _, _) ), !.
ccl_note_item(template(_, _, I)) :- !, ccl_note_item(I).
ccl_note_item(_).
%% A NAME DECLARED AT FILE SCOPE AGAIN AS ANOTHER KIND OF SYMBOL IS REFUSED (C17 6.7/3 and /4: no name declared again in
%% one scope but a typedef as the same type, and the declarations of one object or function of compatible types; 0.298),
%% with clang's words: an object and a function of one name -- `static unsigned t(unsigned i)' over a header's `static
%% const unsigned t[3]' was taken, the name meant the function after it, and `look(t, i)' read the function's code as the
%% table (the finding of a program over 0.284: machine code read as Unicode's combining classes); in one file it was `not
%% lowered yet: call(id(t))' -- and a typedef's name and an object's or a function's (`typedef int t;' and `int
%% t(void)', in either order), which was built. In C, where a file scope is one namespace of the reader's; C++'s
%% overloads and namespaces are its own
ccl_kind_clashes([]).
ccl_kind_clashes([var(N, T, _)|Ds]) :- ccl_kind_clash(N, T), ccl_kind_clashes(Ds).
ccl_kind_clash(N, T) :- ccl_lang(c), \+ ccl_in_block, atom(N),
    (   catch(ccl_gdeclared(N, T0), _, fail), ccl_symbol_kind(T, K), ccl_symbol_kind(T0, K0), K \== K0 -> true
    ;   ccl_file_typedef(N) -> true
    ;   ccl_en_find(N, _) ), !,   % ... an enumerator of the file's (1.6.196)
    ccl_refuse_kind(N).
ccl_kind_clash(_, _).
ccl_refuse_kind(N) :- ccl_here(F, L), atomic_list_concat(['redefinition of \'', N, '\' as different kind of symbol'], M), ( ccl_rc_on -> Pv = prev(kind, N, L) ; true ), throw(error(refusal(M, here(F, L)), Pv)).   % the earlier declaration's place for clang's note (1.6.196)
ccl_typedef_clashes([]).
ccl_typedef_clashes([var(N, _, _)|Ds]) :-
    ( ccl_lang(c), \+ ccl_in_block, atom(N), catch(ccl_gdeclared(N, _), _, fail) -> ccl_refuse_kind(N) ; true ),
    ccl_typedef_clashes(Ds).
%% a typedef of the file scope's: a block's stays in the table and in the global env after its block (ccl_block_items//2
%% syncs it), so a name that a block's typedef gave is none here -- a clash missed where a block and the file scope both
%% name one, never a program refused: `void f(void) { typedef int t; }' and `int t(void)' were refused at first
ccl_file_typedef(N) :- \+ ccl_builtin_typedef(N, _), \+ ccl_set_has('$ccl_btds', N), catch(ccl_typedef_of(N, _), _, fail), !.
ccl_note_block_typedefs([]).
ccl_note_block_typedefs([var(N, _, _)|Ds]) :- ( atom(N) -> ccl_set_add('$ccl_btds', N) ; true ), ccl_note_block_typedefs(Ds).
ccl_symbol_kind(T, K) :- ( catch(ccl_resolve_type(T, R), _, fail), R = fn(_, _, _) -> K = function ; K = object ).
ccl_note_each([]).
ccl_note_each([I|Is]) :- ccl_note_item(I), ccl_note_each(Is).
ccl_declare_vars([]).
ccl_declare_vars([var(N, _, _)|Ds]) :- \+ atom(N), !, ccl_declare_vars(Ds).
ccl_declare_vars([var(_, fn(_, _, _), delete)|Ds]) :- !, ccl_declare_vars(Ds).   % a deleted function types no call of its name (0.201), as the bulk noter has it (ccl_collect_vars/7)
ccl_declare_vars([var(_, fn(_, _, _), deleted(_))|Ds]) :- !, ccl_declare_vars(Ds).   % ... and one deleted with its reason (0.257)
ccl_declare_vars([var(N, T, _)|Ds]) :- ccl_note_tags(T), ccl_declare(N, T), ccl_declare_vars(Ds).
%% A C++ BLOCK'S STATIC OBJECT IS MARKED IN ITS FRAME (1.6.132), as the desugaring marks it in its own (0.197): `'$sl'(N)' beside
%% the name, which a lambda's capture list asks (ccl_lambda_capture_fault/3). The innermost frame that declares the name says
%% whether it is the static one (ccl_static_local/2)
ccl_note_static_locals(S, Ds) :- ( S == static, ccl_lang(cpp) -> forall(( member(var(N, _, _), Ds), atom(N) ), ccl_declare('$sl'(N), static)) ; true ).
ccl_static_local(N) :- ccl_static_local(N, _).
ccl_static_local(N, F) :- atom(N), nb_getval('$ccl_scope', Fs), ccl_fr_frame(Fs, N, F), !, ccl_fr_in(F, '$sl'(N), _).
ccl_note_typedefs([]).
%% a C++ array object of no bound and no initializer (1.6.196; [dcl.array]/4, [basic.def.odr]/1): `int a[];' at file scope was an array of no element
ccl_unsized_vars(Ds, Sto, L) :- ( \+ memberchk(Sto, [extern, typedef]), \+ nb_current('$ccl_linkage_one', yes), \+ nb_current('$ccl_lib_unit', yes), member(var(N, arr(none, E), none), Ds), atom(N), \+ ( compound(E), E = arr(none, _) ) -> ccl_here(F, _), ccl_refuse_on(F, L, ['definition of variable with array type needs an explicit size or an initializer']) ; true ).
%% a typedef has no initializer (1.6.196; C17 6.7/1's grammar for an object, [dcl.typedef]/1): `typedef int T = 3;' was taken
ccl_typedef_inits(Ds, L) :- ( member(var(_, _, I), Ds), I \== none, \+ nb_current('$ccl_lib_unit', yes) -> ccl_here(F, _), ccl_refuse_on(F, L, ['illegal initializer (only variables can be initialized)']) ; true ).
ccl_note_typedefs([var(N, T, _)|Ds]) :- ccl_note_tags(T), ccl_note_typedef(N, T), ccl_typedef_enum(N, T), ccl_note_typedefs(Ds).
%% A TYPEDEF OF A BLOCK IS ITS BLOCK'S IN C (1.6.2; C17 6.2.1/4, 6.7.8/3; the forms beside the review's ninth item): a
%% block's typedef names its type to the end of the block, where an outer meaning of the name comes back, and two blocks
%% may give one name two types. The table held each block's typedef for the whole file, the passes' table the first
%% one first: `{ typedef int T; T a = 1; } { typedef double T; T b = 2.5; }' gave the second block's b an int's storage
%% and read its bits as a double (3.37669e-319). The reader, the check and the lowering each note a block's typedef as
%% they walk its block -- its type taken there, so that a `typeof' in it names the block's objects -- as the newest of
%% its name, in the block's frame too, which takes it away at the block's end (ccl_frame_leave/1). C++'s desugaring puts
%% a block's typedef into its block's statements (cpp_scoped_typedefs/2)
ccl_block_typedefs([]).
ccl_block_typedefs([var(N, T, _)|Ds]) :- atom(N), !, ccl_note_tags(T), ( catch(ccl_resolve_type(T, R), _, fail) -> true ; R = T ),
    ccl_tab_add1('$ccl_typedefs', N-R),
    ( ccl_in_block -> ccl_fr_add('$ccl_scope', '$td'(N)-R) ; true ), ccl_tables_changed, ccl_block_typedefs(Ds).
ccl_block_typedefs([_|Ds]) :- ccl_block_typedefs(Ds).
ccl_note_params([]).
ccl_note_params([param(T, _)|Ps]) :- ccl_note_tags(T), ccl_note_params(Ps).
ccl_note_params([param(T, _, _)|Ps]) :- ccl_note_tags(T), ccl_note_params(Ps).
ccl_declare_params([]).
ccl_declare_params([param(this(T), N)|Ps]) :- !, ccl_declare_params([param(T, N)|Ps]).
ccl_declare_params([param(T, N)|Ps]) :- ( N == anon -> true ; ccl_declare(N, T) ), ccl_declare_params(Ps).
ccl_declare_params([param(T, N, _)|Ps]) :- ( N == anon -> true ; ccl_declare(N, T) ), ccl_declare_params(Ps).
ccl_note_tags(base(Q, Specs)) :- !, ccl_note_specs(Specs), ( ccl_lang(c), is_list(Q), Q \== [], ccl_collect_deps(Q, Ds, []), Ds \== [] -> ccl_en_add(Ds) ; true ).   % ... a deprecated tag's and enumerator's marks too (1.6.196, ccl_dep_name/2)
ccl_note_tags(ptr(_, T)) :- !, ccl_note_tags(T).
ccl_note_tags(block(_, T)) :- !, ccl_note_tags(T).
ccl_note_tags(arr(_, T)) :- !, ccl_note_tags(T).
ccl_note_tags(fn(R, Ps, _)) :- !, ccl_note_tags(R), ccl_note_params(Ps).
ccl_note_tags(_).
ccl_note_specs([]).
ccl_note_specs([S|Ss]) :- ccl_note_spec(S), ccl_note_specs(Ss).
ccl_note_spec(struct(Tag, Ms)) :- Ms \== none, !, ( Tag == anon -> true ; \+ atom(Tag) -> true ; ccl_note_tag(Tag, Ms) ), ccl_note_members(Ms).
ccl_note_spec(union(Tag, Ms)) :- Ms \== none, !, ( Tag == anon -> true ; ccl_union_tag_ms(Ms, Ms1), ccl_note_tag(Tag, Ms1) ), ccl_note_members(Ms).
ccl_note_spec(enum(Tag, Es)) :- Es \== none, !, b_setval('$ccl_enum_open', []), ( Tag == anon -> true ; ccl_note_tag(Tag, Es) ), ccl_declare_enumerators(Tag, Es).
ccl_note_spec(class(_, Tag, _, Ms)) :- !, ( Tag == anon -> true ; \+ atom(Tag) -> true ; ccl_note_tag(Tag, Ms) ), ccl_note_members(Ms).
ccl_note_spec(enum_class(Tag, Es)) :- Es \== none, !, ccl_note_tag(Tag, Es), ccl_declare_enumerators(Es, 0, none, Tag),   % a scoped enum, marked (0.127)
    findall(K, ( member(enumerator(N, _), Es), member(K, [N, '$t'(N)]) ), Ks0), reverse(Ks0, Ks), ccl_scoped_take(Ks, New), !, ccl_scoped_kept(New, New1), ccl_tab_add_last('$ccl_enums', New1), ( atom(Tag) -> ccl_tab_add_last('$ccl_enums', ['$s'(Tag)-1]) ; true ).   % ... and after the others, as the bulk noter has it (1.6.194)
ccl_note_spec(_).
ccl_scoped_take([], []).
ccl_scoped_take([K|Ks], Es) :- ( ccl_tab_take('$ccl_enums', K, V) -> Es = [K-V|Es1] ; Es = Es1 ), ccl_scoped_take(Ks, Es1).
%% A PLAIN UNION'S TAG IS MARKED A UNION IN C++ (0.201), as a union class's is (`union_tag' first, ccl_tag_type/4): its bare name, `P p;',
%% names the tag, which told a union from a struct by nothing, and `sizeof(P)' of `union P { int i; char c; }' was a struct's 8. C names a
%% union by `union P', which carries the kind.
ccl_union_tag_ms(Ms, [union_tag|Ms]) :- ccl_lang(cpp), Ms \= [union_tag|_], \+ ccl_class_shape(Ms), !.
ccl_union_tag_ms(Ms, Ms).
ccl_note_members([]).
ccl_note_members([member(T, _, _)|Ms]) :- !, ccl_note_tags(T), ccl_note_members(Ms).
ccl_note_members([tagdef(_, B)|Ms]) :- !, ccl_note_tags(B), ccl_note_members(Ms).   % C's declaration of no member: its tags and enumerators are declared all the same (1.6.123)
ccl_note_members([_|Ms]) :- ccl_note_members(Ms).
%% an enumerator is declared in scope with its type -- an int in C and for an unnamed enum, the ENUM in C++ (0.127,
%% [dcl.enum]/5) -- and its value is kept ('$ccl_enums', Name-Value) for the lowering and for constant expressions,
%% with its enum beside it in C++ ('$t'(Name)-Tag, which the passes' rebuild finds where nothing declares it)
ccl_declare_enumerators(Tag, Es) :- ( ccl_lang(cpp), atom(Tag), Tag \== anon -> Ty = base([], [typedef(Tag)]), K = Tag ; ccl_enum_typed(Tag, Es) -> Ty = base([], [enum(Tag, Es)]), K = Tag ; Ty = base([], [int]), K = none ), ccl_declare_enumerators(Es, 0, Ty, K).   % C23's fixed base: the enum (0.194)
ccl_declare_enumerators([], _, _, _).
ccl_declare_enumerators([enum_base(_)|Es], Next, Ty, K) :- !, ccl_declare_enumerators(Es, Next, Ty, K).
%% AN ENUMERATOR IN C IS A CONSTANT OR NOTHING (0.160; C 6.7.2.2/2): an initializer that does not fold fails the item, so a
%% header read raw stops there and is read preprocessed, and the program's own file says where it gave up -- it took the value
%% after the one before it, SILENTLY. In C++ the reader keeps that value as a placeholder, which the desugaring replaces
%% (cpp_fold_enumerators/5: a constexpr call, a template's argument); the next value is wide (ccl_w_add), past 2^60 a big(_)
ccl_declare_enumerators([enumerator(N, E)|Es], Next, Ty, K) :-
    ( E == none -> V = Next ; ccl_const_eval(E, V0) -> V = V0 ; ccl_lang(cpp) -> V = Next ),
    ( Ty == none -> true ; ccl_declare_enumr(N, Ty) ),   % a scoped enumeration's is no name of the scope (1.6.194): `t' in a block after `enum class E { t = 5 };' is the outer t
    ( ccl_lang(c), ccl_in_block -> ccl_declare('$cv'(N), V), ccl_declare('$en'(N), V-Ty) ; true ),   % ... and an enumerator of its own (1.6.30, ccl_block_enum_value/2)   % A BLOCK'S ENUMERATOR is its frame's constant (0.257), as its `constexpr' is: the name found its frame, which kept no value, and folded nowhere
    ( K == none -> ccl_en_add([N-V]) ; ccl_en_add([N-V]), ccl_en_add(['$t'(N)-K]) ),
    ccl_w_add(V, 1, Next1), ccl_declare_enumerators(Es, Next1, Ty, K).

ccl_declare_enumr(N, base(_, [enum(Tag, [enumerator(F, _)|_])])) :- nb_getval('$ccl_scope', []), !, ccl_declare(N, '$enumr'(Tag, F)).   % (ccl_gdeclared/2)
ccl_declare_enumr(N, Ty) :- ccl_declare(N, Ty).

%% ---- macros: the predicates of an included .pl (library(ccl_include)) ---------
%% name(a, b) with name/3 registered runs name(ASTa, ASTb, R) now; R replaces
%% the call. A list R is spliced into the items around it ('$splice').
%% the registry holds macro(CName, Pred, Arity|dcg) entries (library(ccl_include))
ccl_is_macro(N, K) :- nb_getval('$ccl_macros', Ms), ( K1 is K + 1, memberchk(macro(N, _, K1), Ms) -> true ; memberchk(macro(N, _, dcg), Ms) ).
ccl_macro_name(N) :- nb_getval('$ccl_macros', Ms), memberchk(macro(N, _, _), Ms).
%% a plain macro name/K+1 is called pred(A1..AK, R); a DCG macro name//1 is
%% phrase(pred(R), [A1..AK]): the arguments are the list it parses
%% An error in a macro names both places: where the macro was called in the
%% C file (here(File, Line, ...)) and where it went wrong inside the macro
%% (in_macro(Pred, MacroFile), and the Prolog error itself). An expansion
%% that succeeds is recorded -- expansion(Line, Name, Args) -- and the unit
%% carries them as its last item, '$expansions'(List), so a later refusal of
%% what a macro produced can say so (the driver's `note: expanded from macro').
ccl_expand_macro(N, As, R) :-
    nb_getval('$ccl_macros', Ms), length(As, K), K1 is K + 1,
    ( memberchk(macro(N, P, K1), Ms) -> append(As, [R0], Args), G =.. [P|Args] ; memberchk(macro(N, P, dcg), Ms), G = phrase(N1, As), N1 =.. [P, R0] ),
    ccl_here(File, L), ccl_macro_file(P, MF), ccl_noted_args(As, Bs),
    (   catch(G, E, ( ccl_macro_ball(E) -> throw(E) ; throw(error(macro_error(N, Bs, E), here(File, L, in_macro(P, MF)))) ))
    ->  ccl_unread_back(N, As, R0, File, L),
        ( is_list(R0) -> ccl_add_lines(L, '$splice'(R0), R) ; ccl_add_lines(L, R0, R) ),
        ccl_note_expansion(L, N, Bs)
    ;   throw(error(macro_failed(N, Bs), here(File, L, in_macro(P, MF)))) ).
%% a ball that already says where it was thrown, passed on as it is: a macro's own message (ccl_macro_error/1), and the
%% error or the failure of a macro that a C text which this macro read called (0.260): that report is the nearer one
ccl_macro_ball(error(macro_error(_, here(_, _)), _)).
ccl_macro_ball(error(macro_error(_, _, _), here(_, _, _))).
ccl_macro_ball(error(macro_failed(_, _), here(_, _, _))).
ccl_macro_ball(error(refusal_noted(_, _, here(_, _)), _)).
ccl_macro_ball(error(refusal(_, here(_, _)), _)).   % the reader's own refusal by name (ccl_refuse/1, 0.290)
%% the macro's own refusals: a form that it does not take, no name that nothing declares
ccl_macro_refused(error(macro_error(_, here(_, _)), _)).
ccl_macro_refused(error(macro_error(_, _, _), here(_, _, _))).
ccl_macro_refused(error(macro_failed(_, _), here(_, _, _))).
ccl_macro_late_check :- nb_current('$ccl_macro_late', Ls0), reverse(Ls0, Ls), member(late(N, E), Ls), \+ ccl_nm_get('$ccl_prog_names', N, _), !, throw(E).
ccl_macro_late_check.
ccl_macro_file(P, File) :- ( nb_getval('$ccl_macro_files', L), member(File-Preds, L), memberchk(macro(_, P, _), Preds) -> true ; File = unknown ).
ccl_note_expansion(L, N, As) :- nb_getval('$ccl_expansions', Es), nb_setval('$ccl_expansions', [expansion(L, N, As)|Es]).
ccl_call_or_macro(id(move), [E], move(E)) :- !.                      % the safe part: ownership leaves E
ccl_call_or_macro(id(N), As, R) :- length(As, K), ccl_is_macro(N, K), \+ ccl_prog_named(N), \+ ccl_adl_named(N, As), !,
    (   ccl_lang(cpp), ccl_use_in_tmpl, memberchk(N, [format, print, println, clone])
    ->  catch(ccl_expand_macro(N, As, R), error(macro_error(W, here(_, _)), _), ( ( W = cannot_format(_) ; W = cannot_clone(_) ) -> R = call(id(N), As) ; ccl_macro_error(W) ))   % A TEMPLATE'S CALL OVER A DEPENDENT ARGUMENT IS THE INSTANCE'S (1.6.196; [temp.dep.candidate]/1): `template <class T> void show(T t) { println("{}", t); }' was `macro: cannot_format(id(t))' where the template is never instantiated and where the argument's namespace has a println, each valid C++; at the instance it is that println, or a name that nothing declares
    ;   memberchk(N, [format, print, println, clone]), nb_current('$ccl_macro_late', _) -> catch(ccl_expand_macro(N, As, R), E, ( ccl_macro_refused(E) -> nb_getval('$ccl_macro_late', Ls), nb_setval('$ccl_macro_late', [late(N, E)|Ls]), R = call(id(N), As) ; throw(E) ))   % ... AND A CALL THAT THE MACRO DOES NOT TAKE IS THE PROGRAM'S OWN FUNCTION'S WHERE A LATER LINE DECLARES IT (1.6.196): `format(1)' before `static int format(int)' was `macro 'format' failed', and is clang's `use of undeclared identifier 'format''; the macro's words are said at the file's end where nothing declares the name (ccl_macro_late_check/0)
    ;   ccl_expand_macro(N, As, R) ).
ccl_call_or_macro(id(N), [A|As], R) :- ccl_inst_ensure(N), \+ ccl_inst_made(N), ccl_inst_call(N, A, As, R), !.   % an instance's function by its own name (0.274); by its full name it is a plain call
ccl_call_or_macro(F, As, call(F, Bs)) :- ( F = id(N) -> ccl_inst_ensure(N) ; true ), ccl_lit_args(F, As, Bs).
%% A NAME THAT THE PROGRAM DECLARES IS NO MACRO'S (1.6.2; the review of 1.1.3 to 1.6.0, its first item): a macro file's
%% macro -- ccllib's `hash' and `less', a `.pl' of the program's own -- is a name of that file, as C++'s std::hash is
%% std's, and C++ calls the program's own `hash' where the program declares one. Through 1.6.0 `static unsigned
%% hash(const char *s)' and `static int less(const char *a, const char *b)' beside <functional.pl> were called as the
%% module's macros: `2257598163 1' where the program means `96354 0'. A call of a name that the program's own text
%% declares -- a function or an object of its file or of a header of its own (ccl_prog_names), a local or a parameter in
%% scope -- is now that declaration's call, at any count of arguments, as C has one name one entity; a macro that takes
%% an argument unread yields alike (ccl_unread_ahead/7). THE GLOBAL MACROS YIELD AS WELL (1.6.9; the owner's word: "Yes
%% user implemented should win over ccllib's macros"): format, print, println and clone are the language's in every
%% file, and a program's own `println' is its own -- through 1.6.8 its call was the global macro's, `hi' where the
%% program printed `mine: hi', and its own `print(2, 3)' was refused `macro 'print' failed'; in C++ a member of the
%% class or of a base is the program's in the class's scope (ccl_cls_names_ahead/5). A name is noted where the reader
%% declares it at file scope in the program's text -- its file or a header of its own, never a macro's C text
%% (ccl_prog_note/1) -- and where a header of its own comes in scope, whose read the store may have kept
%% (ccl_prog_unit/2, library(ccl_include)); a header of the system, of the compiler's own and of ccllib (a `NAME.pl.h')
%% is no text of the program's
ccl_prog_named(N) :- atom(N),
    ( ccl_fr_find('$ccl_scope', N, _) -> true ; ccl_nm_get('$ccl_prog_names', N, _) -> true
    ; nb_current('$ccl_cls_frame', f(Fs)), memberchk(N, Fs) -> true
    ; ccl_nm_get('$ccl_prog_nsnames', N, _), ( nb_current('$ccl_prog_using', yes) -> true ; ccl_ns_path_now(P), P \== [], nb_current('$ccl_prog_nsdecl', Ds), member(Q0-N, Ds), ccl_ns_open_path(Q0, Q), append(Q, _, P) ) ), !.   % ... one that a namespace around the use declares (1.6.196): any namespace's was the program's in every other's body, and `namespace m { void f() { println("{}", 5); } }' beside n's `println(int)' was refused
%% A NAME THAT ONLY A NAMESPACE OF THE PROGRAM'S DECLARES (1.6.73; [basic.lookup.unqual]/4, [namespace.udir]/2): the program's in a
%% namespace's body and after a using of the program's, and the global macro's at file scope outside them -- `format("{}",
%% 3)' beside `namespace app { const char *format(int); }' was the program's call, refused `no matching function for call
%% to 'format'', where 1.6.8 called the macro
%% a namespace's path without its unnamed and its inline ones, whose names are the enclosing one's
ccl_ns_open_path(Q0, Q) :- ( nb_current('$ccl_inl_ns', Is) -> true ; Is = [] ), findall(S, ( member(S, Q0), S \== anon, \+ memberchk(S, Is) ), Q).
ccl_prog_note(N) :- ( ccl_prog_text -> ( ccl_ns_depth_now(D), D > 0 -> ccl_prog_ns_add(N) ; ccl_prog_add(N) ) ; true ).
ccl_prog_ns_add(N) :- ccl_nm_put('$ccl_prog_nsnames', N, yes),
    ( catch(b_getval('$ccl_ns_path', P), _, fail), P = [_|_], ( nb_current('$ccl_prog_nsdecl', Ds) -> true ; Ds = [] ), \+ memberchk(P-N, Ds) -> nb_setval('$ccl_prog_nsdecl', [P-N|Ds]) ; true ).   % ... with its namespace's path (1.6.74, ccl_adl_named/2)
ccl_ns_depth_now(D) :- ( catch(b_getval('$ccl_ns_depth', D0), _, fail), integer(D0) -> D = D0 ; D = 0 ).
ccl_ns_body_in(D0) :- ccl_ns_depth_now(D0), D1 is D0 + 1, b_setval('$ccl_ns_depth', D1).
ccl_ns_path_in(Segs0, P0) :- ( catch(b_getval('$ccl_ns_path', P00), _, fail), is_list(P00) -> P0 = P00 ; P0 = [] ), findall(G, ( member(G0, Segs0), ( compound(G0), G0 = inline(G1) -> G = G1 ; G = G0 ) ), Segs), append(P0, Segs, P1), b_setval('$ccl_ns_path', P1).   % the namespaces' names, a namespace's own and its segments, an inline one's by its name
%% A CALL THAT A NAMESPACE'S FUNCTION TAKES BY ITS ARGUMENT'S NAMESPACE ([basic.lookup.argdep]/2; 1.6.74): `println(n::X{4})' at file
%% scope beside `namespace n { void println(X); }' was the global macro's, `macro 'println' failed', where C++ finds n's by the
%% argument's class; such a call is the program's where an argument's type names a class through a namespace whose body
%% declares the name, or one that encloses it
ccl_adl_named(N, As) :- ccl_lang(cpp), nb_current('$ccl_prog_nsdecl', Ds), Ds \== [], member(A, As), ccl_adl_path(A, P), append(Q, _, P), Q \== [], memberchk(Q-N, Ds), !.
%% the namespaces of an argument's class: its type's, or a temporary's that names the class, `n::X{4}' or `n::X(5)', which the reader types not
ccl_adl_path(A, P) :- compound(A), ( A = braced_temp(call(scoped(P0, C), _)) ; A = call(scoped(P0, C), _), atom(C), catch(ccl_tag(C, _), _, fail) ), is_list(P0), !, P = P0.
ccl_adl_path(A, P) :- catch(ccl_type_of(A, T), _, fail), nonvar(T), ccl_sub_scoped(T, P).
ccl_sub_scoped(T, P) :- compound(T), ( T = scoped(P0, _), is_list(P0) -> P = P0 ; T =.. [_|As], member(X, As), ccl_sub_scoped(X, P) ).
ccl_prog_using_seen :- ( ccl_prog_text -> nb_setval('$ccl_prog_using', yes) ; true ).
ccl_prog_add(N) :- ccl_nm_put('$ccl_prog_names', N, yes).
ccl_prog_text :- \+ nb_current('$ccl_use_off', o(yes)), nb_current('$ccl_file', F), ccl_prog_file(F).
ccl_prog_file(F) :- atom(F), ( nb_current('$ccl_src_file', F) -> true ; ccl_own_header(F), \+ ccl_library_file(F) ).
ccl_library_file(F) :- ccl_library_dirs(Ds), member(D, Ds), atom_concat(D, '/', D1), sub_atom(F, 0, _, _, D1), !.
%% A NAME USED BEFORE ANY DECLARATION OF IT IS REFUSED IN C (1.1.2; the Ambitious session's finding 43): an identifier
%% is a primary expression only where it is declared (C99 and C17 6.5.1/2), and C99 took away the implicit declaration
%% that C90 gave a function at its call (C99's foreword). The lowering knows every function of the unit, so a call of
%% one that is defined further down was lowered by the definition's type, where clang refuses it: `call to undeclared
%% function 'later'; ISO C99 and later do not support implicit function declarations', at -std=c23 `use of undeclared
%% identifier 'later'', and the second words for a name used as a value. The reader notes each name that it reads in the
%% program's file where no declaration or enumerator of it is in scope -- a value at the name (ccl_use_value//2), a call
%% at its `(' once the call is a call of that name, not an instance's by name, and a macro's call by the name
%% (ccl_use_call/4; 1.6.9, ccl_use_later/2 below) -- and at the end of the file it refuses the first noted name that a
%% later declaration at file scope, or an enumerator, names (ccl_uses_check/1). A name that nothing declares is the
%% lowering's, which knows the builtins: it is refused there in clang's words (ir_undeclared/1). The notes are
%% backtrackable, so a read that fails takes its notes with it, and an item's are kept at its end (ccl_uses_keep/0),
%% since each item is read inside \+ \+; the loop of a C text's items, or of a header's, inside an item of the file
%% keeps none, so that it passes on no note of a read that may yet fail. A C text's names are no uses of the file -- a
%% macro's text may define its functions in any order --, nor are the names of the member in an offsetof
%% (ccl_use_quiet/1). The two backtrackable globals hold compounds, u(Notes) and o(Flag): cocolog answers an atomic
%% value of one as the global's own cell, so that a list built over `[]' and stored again was cyclic, and a saved `no'
%% read `yes' after the next b_setval/2 (the topic of findings about the neighbours)
%% A NAME IS IN SCOPE JUST AFTER ITS DECLARATOR (C17 6.2.1/7), where the reader declares a declaration's names at its
%% end and a function's parameters at its body: `int x0 = 1, *px = &x0;', `int a = 1, b = a + 1;', `int n = 2, arr[n];',
%% `for (int i = 0, j = i; ...)', `int z = sizeof z;' and `void g(int n, int a[n]);' were refused where a declaration
%% at file scope named the name too. Each declarator's name, a parameter's among them, is the item's at once
%% (ccl_use_pend/1), in a third backtrackable global, p(Names), which the item's end takes back with its notes
ccl_use_value(N, L, S, S) :- ccl_anon_line_note(N, L), ( S = [tok(p, '(', _)|_] -> true ; ccl_use_note(value, N, L) ).   % `(w1)()' is a call's, whose callee the call names (ccl_use_call/4; 1.6.101: a test of its own changed nothing)
ccl_use_call(id(N), As, C, L) :- C = call(F, _), F == id(N), !, ( ccl_use_in_tmpl, \+ forall(member(A, As), ccl_use_lit_arg(A)) -> ccl_use_note(dep, N, L) ; ccl_use_note(call, N, L), ccl_call_seen(N, L), ccl_adl_note(N, L, As) ).   % a dependent call's name noted apart (1.6.71, ccl_uses_check/1), and what a call saw (1.6.72)
ccl_use_call(scoped(Path, N), As, C, L) :- atom(N), is_list(Path), C = call(F, _), F == scoped(Path, N), !, ( ccl_use_in_tmpl, \+ forall(member(A, As), ccl_use_lit_arg(A)) -> true ; ccl_call_seen(N, L) ).   % `::f(x)' and `n::h(x)' saw the declarations before them too (1.6.172): a later overload was called
ccl_use_call(id(N), As, _, L) :- atom(N), length(As, K), ccl_is_macro(N, K), \+ ccl_use_in_tmpl, !, ccl_use_near(N, K, L), ccl_use_note(macro, N, L).   % a macro's call, refused where the program's own text declares the name further on (1.6.9)
ccl_use_call(_, _, _, _).
ccl_use_note(call, N, L) :- ccl_weak_amb(N, L, _), !, ccl_refuse_line(L, ['call to ''', N, ''' is ambiguous']).   % a weak alias's name that the file named before its pragma (1.6.98, ccl_weak_top/4)
ccl_use_note(value, N, L) :- ccl_weak_amb(N, L, T), \+ catch(ccl_resolve_type(T, fn(_, _, _)), _, fail), !, ccl_refuse_line(L, ['reference to ''', N, ''' is ambiguous']).
ccl_use_note(K, N, L) :- ccl_use_here(F), \+ nb_current('$ccl_use_off', o(yes)), atom(N), \+ ccl_use_known_as(K, N), \+ ccl_weak_known(N, L), !,
    ( nb_current('$ccl_uses', u(Us)) -> true ; Us = [] ), ccl_line_code(F, L, C), b_setval('$ccl_uses', u([use(K, N, C)|Us])).
ccl_use_note(_, _, _).
%% THE TEXT THAT IS WATCHED: the program's file, and its own headers, whose text the file's run gave the parse (1.6.196; C17 6.10.2/3): a
%% header's function that calls one that the header or the file defines further down is clang's error at the header's line, a note's line
%% with its file (ccl_line_code/3). It built: a header's read alone kept no note
ccl_use_here(F) :- nb_current('$ccl_use_file', F0), F0 \== none, nb_getval('$ccl_file', F), ( F == F0 -> true ; nb_current('$ccl_sent', E), E > 0 ), !.
%% ... AND A QUALIFIED NAME OF THE GLOBAL NAMESPACE OR OF A NAMESPACE (1.6.172; [basic.lookup.qual]/1, [namespace.qual]/2): `::f(x)'
%% before `int f(int)', `x + ::v' before `int v', `n::f(x)' and `&n::m::f' before the namespace's later block that declares
%% the name, in a function's body, a class's member's and a template's -- a qualified name is looked up where it is written
%% -- were taken, the later declaration called, where clang++ says `no member named 'f' in the global namespace' and `no
%% member named 'f' in namespace 'n::m''. The note is the bare name's, with the path that the name was written under: a
%% name that anything declares at the use is none (ccl_use_known/1), and the file's end asks the declaration of the
%% name at file scope, or in the very namespace, in the program's text (ccl_use_later/2)
ccl_use_qual(scoped(Path, N), L) :- atom(N), is_list(Path), findall(Sg, ( member(Sg, Path), Sg \== global ), P), forall(member(Sg, P), atom(Sg)), !, ccl_use_note(q(P), N, L).
ccl_use_qual(_, _).
%% ... a function's name taken as a value has the words of its site, `initializing 'int (*)(void)' with an expression of incompatible
%% type '<overloaded function type>'', and it is not refused (1.6.98)
ccl_weak_amb(N, L, T) :- ccl_lang(c), nb_current('$ccl_weak_amb', As), As \== [], atom(N), memberchk(N-Lp, As), integer(L), L > Lp,
    ccl_use_here(_), \+ ccl_fr_find('$ccl_scope', N, _), catch(ccl_gdeclared(N, T), _, fail), !.
%% a weak alias's name (1.6.96, ccl_weak_orphans/2), after its pragma, once its target is declared
ccl_weak_known(N, L) :- ccl_lang(c), nb_current('$ccl_weak_at', Ws), Ws \== [], member(w(N, Tg, Lp), Ws), integer(L), Lp =< L, catch(ccl_declared(Tg, _), _, fail), !.
%% ... a path's use: `::f' asks the file's scope alone (1.6.196; [namespace.qual]/1) -- one that a namespace alone declares is none, and
%% the file's later f was called where clang++ has no f --, and `E::t' an enumerator of a scoped enumeration
ccl_use_known_as(q([]), N) :- ccl_use_ns_only(N), !, fail.
ccl_use_known_as(q(_), N) :- ccl_en_find(N, _), !.
ccl_use_known_as(_, N) :- ccl_use_known(N).
ccl_use_ns_only(N) :- \+ nb_current('$ccl_prog_using', yes), nb_current('$ccl_prog_nsdecl', Ds), member(_-N, Ds), !, \+ ccl_nm_get('$ccl_prog_names', N, _), \+ ( member(Q0-N, Ds), ccl_ns_open_path(Q0, []) ).
ccl_use_known(N) :- catch(ccl_known(N), _, fail), !.
ccl_use_known(N) :- nb_current('$ccl_enum_open', Ons), is_list(Ons), memberchk(N, Ons), !.   % an enumerator of the enumeration that is read, in a header's read too (1.6.196)
ccl_use_known(N) :- nb_current('$ccl_use_pending', p(Ps)), memberchk(N, Ps), \+ ccl_nm_get('$ccl_dropped_enums', N, _), !.   % ... a block's enumerator after its block is none (1.6.30)
ccl_use_known(N) :- ccl_en_find(N, _), \+ ( ccl_lang(cpp), ccl_scoped_enumerator(N) ), !.   % ... a scoped enumeration's is no name of its scope (1.6.196; [dcl.enum]/11): `return t;' built as `enum class E { t = 5 };'s
ccl_use_known(N) :- ccl_lang(cpp), nb_current('$ccl_cls_frame', f(Fs)), memberchk(N, Fs), !.   % C++: a member of the class whose body is read, in its complete class (1.6.70)
ccl_use_known(N) :- ccl_lang(cpp), ( ccl_set_has('$ccl_envs', N) -> true ; catch(ccl_tab_find('$ccl_tags', N, _), _, fail) ), !.   % C++: a class's, a typedef's or an alias's name, a type before it is a later namespace's object (1.6.70)
ccl_use_quiet(Q) :- ( nb_current('$ccl_use_off', o(Q0)) -> Q = Q0 ; Q = no ), b_setval('$ccl_use_off', o(yes)).
%% ... AND IN A TEMPLATE'S BODY (1.6.70; [temp.res.general]/6, [temp.dep.candidate]): a name that no argument makes dependent is
%% looked up where the template is defined, so a call whose arguments are all literals, `later(1)' or `later()', is noted --
%% clang++'s `use of undeclared identifier 'later'' --, and a call of any other argument waits for the instance; a value is
%% noted since 1.6.71, a value parameter of the template declared by the reader as the template's head is read
ccl_use_tmpl(Q) :- ( nb_current('$ccl_use_tmplf', t(Q0)) -> Q = Q0 ; Q = no ), b_setval('$ccl_use_tmplf', t(yes)).
ccl_use_in_tmpl :- nb_current('$ccl_use_tmplf', t(yes)).
ccl_use_lit_arg(A) :- A =.. [F, _], memberchk(F, [int, uint, long, ulong, chr, float, bool, str]), !.
ccl_use_pend(N) :- atom(N), N \== anon, ccl_use_here(_), !,
    ( nb_current('$ccl_use_pending', p(Ps)) -> true ; Ps = [] ), b_setval('$ccl_use_pending', p([N|Ps])).
ccl_use_pend(_).
ccl_uses_keep :- ccl_use_here(_), \+ nb_current('$ccl_use_off', o(yes)), !,
    ( nb_current('$ccl_uses', u(Us)), Us \== [] -> nb_getval('$ccl_uses_all', A), append(Us, A, A1), nb_setval('$ccl_uses_all', A1) ; true ),
    ( nb_current('$ccl_seen', s(Ss)), Ss \== [] -> ( nb_current('$ccl_seen_all', B) -> true ; B = [] ), append(Ss, B, B1), nb_setval('$ccl_seen_all', B1) ; true ).
ccl_uses_keep.
%% WHAT A C++ CALL SAW (1.6.72; [basic.lookup.unqual]/4, [over.match]/1): a call of a name that the program declares, outside a
%% template's body, notes the parameter lists of the declarations of the name in the file's scope at the call; at the file's end
%% a call of a name that a later declaration overloads is kept with them and with the file's whole list ('$ccl_call_sees',
%% ccl_uses_check/1), and the desugaring leaves out at the call's line the overloads that only a later declaration gives
%% (cpp_seen_cands/3): `later(1)' between `int later(double)' and a later `int
%% later(int)' called the second, where clang++ calls the first -- a silent wrong answer. A TEMPLATE'S CALL THAT NO ARGUMENT MAKES
%% DEPENDENT is noted so too (1.6.73; [temp.res.general]/6, [temp.nondep]/1: its names are bound where the template is
%% defined; ccl_use_call/4 tells it apart), in a function template's body and a class template's member: `return later(1);'
%% there called the later overload at the instance
ccl_call_seen(N, L) :- ccl_lang(cpp), ccl_use_here(_), \+ nb_current('$ccl_use_off', o(yes)), atom(N),
    findall(Ps, ( ccl_tab_member('$ccl_gscope', N, T), nonvar(T), T = fn(_, Ps, _) ), PsL), PsL \== [], !,
    ( ccl_stmt_line_now(SL), SL > 0 -> LS = SL ; LS = L ), ( nb_current('$ccl_seen', s(S0)) -> true ; S0 = [] ), b_setval('$ccl_seen', s([seen(N, LS, PsL)|S0])).   % at its statement's line (1.6.73)
ccl_call_seen(_, _).
ccl_stmt_line_now(L) :- ( catch(b_getval('$ccl_stmt_line', L0), _, fail), integer(L0) -> L = L0 ; L = 0 ).
%% A DO'S CONDITION AT ITS OWN LINE (1.6.74): the program's file notes the line of each do's condition by the do's, and the desugaring
%% walks the condition at it (cpp_do_cond_line/1) -- `} while (later(1) == 1 ...);' called the later overload, its calls noted at
%% the do's line and walked at the body's last statement's
ccl_do_line_note(L, LC) :- ( ccl_lang(cpp), integer(L), integer(LC), LC =\= L, ccl_use_here(_), nb_current('$ccl_do_lines', D0) -> ( memberchk(L-LC, D0) -> true ; nb_setval('$ccl_do_lines', [L-LC|D0]) ) ; true ).
%% the program's file, read in C, is watched (ccl_read_file_/3), and its notes are asked at its end, inside its read --
%% AND IN C++ (1.6.70; [basic.lookup.general]/1, [basic.lookup.unqual]/4): a name that a free function's body, a global's
%% initializer, a default argument or a lambda's body uses before any declaration of it, a later function's, object's or
%% enumerator's, is clang++'s `use of undeclared identifier 'later'', where it built; a class's members are in its complete
%% class (the frame of its names, ccl_cls_frame), a class's and a typedef's name is known, and a template's body notes a call
%% of literal arguments alone (ccl_use_tmpl/1), its dependent names looked up where it is made
ccl_uses_open(File) :- nb_setval('$ccl_use_nearest', []), nb_setval('$ccl_ovl', []), nb_setval('$ccl_cdeps', []), nb_setval('$ccl_cdep_files', []), nb_setval('$ccl_ue_any', no), nb_setval('$ccl_ue_file', []), nb_setval('$ccl_ue_defs', []), nb_setval('$ccl_adl_seen', []), nb_setval('$ccl_anon_lines', []), nb_setval('$ccl_use_file', File), nb_setval('$ccl_do_lines', []), nb_setval('$ccl_uses_all', []), nb_setval('$ccl_dep_later', []), nb_setval('$ccl_seen_all', []), nb_setval('$ccl_call_sees', []), b_setval('$ccl_seen', s([])), ccl_nm_open('$ccl_dropped_enums'), b_setval('$ccl_uses', u([])), b_setval('$ccl_use_off', o(no)), b_setval('$ccl_use_tmplf', t(no)), b_setval('$ccl_use_pending', p([])).
ccl_uses_check(File) :- ccl_macro_late_check,
    nb_setval('$ccl_use_file', none), nb_getval('$ccl_uses_all', A), reverse(A, Us),
    findall(N-L, ( member(use(dep, N, L), Us), ccl_use_later(call, N) ), DL), nb_setval('$ccl_dep_later', DL),
    ( nb_current('$ccl_seen_all', SA) -> true ; SA = [] ),   % ... and a call that a later overload would take (1.6.72, ccl_call_seen/2)
    findall(N-L-PsL-All, ( member(seen(N, L, PsL), SA), findall(Ps, ( ccl_tab_member('$ccl_gscope', N, T), nonvar(T), T = fn(_, Ps, _) ), All), \+ forall(member(Ps1, All), ( member(P0, PsL), P0 =@= Ps1 )) ), CS0), sort(CS0, CS), nb_setval('$ccl_call_sees', CS),   % ... a template's dependent call that only a later declaration names, for its instance (1.6.71, cpp_dep_unfound/2)
    (   ccl_uses_first_later(Us, use(K, N, L)) -> ccl_uses_words(K, N, M0), ccl_use_nearest(K, N, L, M0, M, Pv), ( ccl_rc_on -> ccl_soft(error(refusal(M, here(File, L)), Pv)), ccl_uses_rest(Us, use(K, N, L), File) ; throw(error(refusal(M, here(File, L)), _)) ) ; true ).
%% ... AND CLANG'S CORRECTION TO printf (1.6.199; its CorrectTypo, by the edit distance over the names in scope): `println("x")' and
%% `print("x")' before the program's own println, where <stdio.h> declares printf, say `; did you mean 'printf'?' in C++, where the
%% function's one named parameter fits the call's count, and in C a note of any count, and the note of printf's declaration. `rint' of
%% <math.h> is as near to `print', and clang names neither
ccl_use_near(N, K, L) :- ( memberchk(N, [print, println]), ( ccl_lang(cpp) -> K =:= 1 ; true ), catch(ccl_declared(printf, fn(_, _, _)), _, fail), \+ ( N == print, catch(ccl_declared(rint, _), _, fail) ) -> nb_getval('$ccl_use_nearest', Ns), nb_setval('$ccl_use_nearest', [near(N, L, printf)|Ns]) ; true ).
ccl_use_nearest(macro, N, L0, M0, M, nearest(C)) :- nb_getval('$ccl_use_nearest', Ns), ( ccl_line_plain(L0, _, L) -> true ; L = L0 ), memberchk(near(N, L, C), Ns), !, ( ccl_lang(cpp) -> atomic_list_concat([M0, '; did you mean ''', C, '''?'], M) ; M = M0 ).
ccl_use_nearest(_, _, _, M, M, _).
%% ... each such use where the build goes on (1.6.196): a value's every time, a call's once a name
ccl_uses_rest(Us, U, File) :- append(_, [U|Rest], Us), !, ( ccl_uses_first_later(Rest, U1), U1 = use(K, N, L) -> ccl_uses_words(K, N, M0), ccl_use_nearest(K, N, L, M0, M, Pv), ccl_soft(error(refusal(M, here(File, L)), Pv)), ccl_uses_rest(Rest, U1, File) ; true ).
ccl_uses_rest(_, _, _).
ccl_uses_first_later([U|Us], V) :- U = use(K, N, L), ( ( ccl_use_later(K, N) ; K == call, ccl_friend_named(N) ), \+ ( K == call, ccl_friend_named(N), ccl_friend_adl(N, L) ) -> V = U ; ccl_uses_first_later(Us, V) ).
%% ... BUT NOT A CALL OF A FRIEND DECLARED ONLY IN A CLASS (1.6.148; [class.friend]/7, [basic.lookup.argdep]/4): `struct H { friend
%% int peek(const H &); };' and `peek(a)' before the definition of `peek' was `use of undeclared identifier 'peek'', where
%% argument-dependent lookup finds the friend; the read's own classes name them (ccl_friend_fns/2), a value's use stays refused
ccl_friend_named(N) :- nb_current('$ccl_friend_fns', f(Fs)), memberchk(N-_, Fs), !.
%% ... WHERE AN ARGUMENT'S CLASS IS THE FRIEND'S (1.6.152; [basic.lookup.argdep]/2, /4): the friend is found through the class of an
%% argument, a local's, a parameter's or a global's type, through a reference or a pointer, or a functional cast's class; `peek(5)'
%% over `friend int peek(const H &)' with no declaration of `peek' before it, the friend found only through the conversion, is clang++'s
%% `use of undeclared identifier 'peek'', where it was taken and failed at the link
ccl_friend_adl(N, L) :- nb_current('$ccl_adl_seen', As), member(N-L-Cs, As), member(C, Cs), nb_current('$ccl_friend_fns', f(Fs)), memberchk(N-C, Fs), !.
ccl_adl_note(N, L, As) :- ( ccl_lang(cpp), atom(N), findall(C, ( member(A, As), ccl_adl_class(A, C) ), Cs), Cs \== [] -> ( nb_current('$ccl_adl_seen', S0) -> true ; S0 = [] ), nb_setval('$ccl_adl_seen', [N-L-Cs|S0]) ; true ).
ccl_adl_class(id(V), C) :- atom(V), catch(ccl_declared(V, T), _, fail), ccl_adl_type_class(T, C).
ccl_adl_class(call(id(C), _), C) :- atom(C), catch(ccl_tab_find('$ccl_tags', C, _), _, fail).
ccl_adl_class(addr(E), C) :- ccl_adl_class(E, C).
ccl_adl_type_class(T, _) :- var(T), !, fail.
ccl_adl_type_class(base(_, [typedef(C)]), C) :- atom(C), !.
ccl_adl_type_class(base(_, [typedef(scoped(_, C))]), C) :- atom(C), !.   % a class of a namespace, `geo::G g' (itadecls.cpp)
ccl_adl_type_class(base(_, [class(_, C, _, _)]), C) :- atom(C), !.
ccl_adl_type_class(ref(_, T), C) :- !, ccl_adl_type_class(T, C).
ccl_adl_type_class(rref(_, T), C) :- !, ccl_adl_type_class(T, C).
ccl_adl_type_class(ptr(_, T), C) :- ccl_adl_type_class(T, C).
ccl_friend_fns(AST, Ns) :- ( AST = unit(Is) -> true ; Is = AST ), findall(N, ccl_friend_fn_in(Is, N), Ns0), sort(Ns0, Ns).   % Name-Class (1.6.152)
ccl_friend_fn_in(Is, N) :- is_list(Is), member(I, Is), ccl_friend_fn_item(I, N).
ccl_friend_fn_item(declare(_, base(_, [class(_, C, _, Ms)])), N-C) :- is_list(Ms), member(friend(_, Fs), Ms), is_list(Fs), member(method(_, _, _, N, _, _, none), Fs), atom(N).
ccl_friend_fn_item(namespace(_, _, Js), N) :- ccl_friend_fn_in(Js, N).
ccl_friend_fn_item(include(_, _, file(_, raw, unit(Js))), N) :- ccl_friend_fn_in(Js, N).
%% A MACRO'S CALL BY A NAME THAT THE PROGRAM'S OWN TEXT DECLARES FURTHER ON (1.6.9): the program's own function, which C
%% does not call before its declaration -- the global macro took the call, and the program's `println' below it was not
%% called, with no word; a name that a header of the system declares further on, glibc's `clone' in <sched.h>, is none
ccl_use_later(dep, _) :- !, fail.   % a template's dependent call: its instance's (1.6.71)
ccl_use_later(macro, N) :- !, ccl_nm_get('$ccl_prog_names', N, _).
ccl_use_later(q([]), N) :- !, ccl_nm_get('$ccl_prog_names', N, _).   % a qualified name (1.6.172, ccl_use_qual/2): the file scope's
ccl_use_later(q(P), N) :- !, nb_current('$ccl_prog_nsdecl', Ds), memberchk(P-N, Ds).     % ... and the namespace's own
ccl_use_later(_, N) :- ccl_tab_find('$ccl_gscope', N, _), !.
ccl_use_later(_, N) :- ccl_lang(c), nb_current('$ccl_weak_at', Ws), memberchk(w(N, Tg, _), Ws), ccl_tab_find('$ccl_gscope', Tg, _), !.   % a weak alias's name used before its pragma (1.6.96, ccl_weak_orphans/2)
ccl_use_later(_, N) :- ccl_en_find(N, _).
ccl_use_later(_, N) :- ccl_nm_get('$ccl_dropped_enums', N, _), !.   % a block's enumerator used after its block (1.6.30): clang's `use of undeclared identifier'
ccl_uses_words(K, N, M) :- K \== value, \+ ccl_lang(cpp), \+ ccl_c_at_least(23), !, ccl_implicit_tail(Tl), atomic_list_concat(['call to undeclared function \'', N, '\'', Tl], M).
ccl_uses_words(q([]), N, M) :- !, ( nb_current('$ccl_prog_nsdecl', Ds), findall(P0, member(P0-N, Ds), Ps), last(Ps, P), \+ memberchk(anon, P) -> atomic_list_concat(P, '::', PT), atomic_list_concat(['; did you mean \'', PT, '::', N, '\'?'], Dy) ; Dy = '' ), atomic_list_concat(['no member named \'', N, '\' in the global namespace', Dy], M).
ccl_uses_words(q(P), N, M) :- !, atomic_list_concat(P, '::', Ns), atomic_list_concat(['no member named \'', N, '\' in namespace \'', Ns, '\''], M).
ccl_uses_words(_, N, M) :- atomic_list_concat(['use of undeclared identifier \'', N, '\''], M).
%% A SECOND DEFINITION AT FILE SCOPE IS REFUSED IN C (1.6.7; C17 6.9/3 and /5, 6.9.2/1, 6.7/3, 6.7.2.3/1, 6.7.2.2/3;
%% C23 6.7.2.3/1, a tag defined again with the same content), in clang's words, at the second one's line: a function's
%% body and an object's initializer a second time, `redefinition of 'x'' -- `int x = 1; int x = 2;' printed 1, a function
%% that the file defines two times was LLVM's `invalid redefinition of function', at no line, and one that two of the
%% program's headers define built with the first one's body --; a struct, a union or an enum defined again at C17, and at
%% C23 one whose content is not the first one's, `type 'struct s' has incompatible definitions' (the members' types
%% compared resolved: `int' and a typedef of int are one); a tag of another kind defined under the name, `use of 's' with
%% tag type that does not match previous declaration'; an enumerator again, `redefinition of enumerator 'X''; a typedef
%% of another type, `typedef redefinition with different types ('long' vs 'int')' -- a struct of no tag is a type of its
%% own at each definition. A tag defined in a member is the file's (C17 6.2.1/4). THE PROGRAM'S TEXT is walked: the
%% file's items and each #include of a header of its own, whose unit holds what the file's run took of it there (1.6.196). A header of the library
%% (the system's, the compiler's, ccllib's) and a macro file's C header are no text of the program's (ccl_prog_file/1). The
%% walk runs at the end of a read whole, inside it, where the read's tables are, and before the store keeps it
%% (ccl_read_file_/3), so a file that the store serves was walked; in C, where a file scope is one namespace of the reader's
ccl_redefinitions(File, Rest, unit(Is)) :- Rest == [], ccl_lang(c), nb_current('$ccl_reading', []), !,
    forall(member(T, [fn, obj, ot, ft, st, tag, td, en]), ( ccl_redef_table(T, P), ccl_nm_open(P) )), nb_setval('$ccl_rd_libs', []),
    catch(ccl_redef_items(Is, File), E, ( nb_setval('$ccl_ext_inlines', []), throw(E) )), nb_setval('$ccl_ext_inlines', []).   % the read's notes of extern inline definitions end with its walk (1.6.41)
ccl_redefinitions(_, _, _).
%% the names seen, a named table a kind (1.6.196; ccl_nm_open/1): fn and obj the names defined, ot an object's latest type, ft a
%% function's first, st the names declared static, tag `d(Kind, Body)', td a typedef's first type, en the enumerators. They were
%% lists in the walk's state, asked by memberchk/2 at each name of the file
ccl_redef_table(T, P) :- atom_concat('$ccl_rd_', T, P).
ccl_redef_seen(T, N, V) :- ccl_redef_table(T, P), ccl_nm_get(P, N, V).
ccl_redef_see(T, N, V) :- ccl_redef_table(T, P), ccl_nm_put(P, N, V).
ccl_redef_items([], _).
ccl_redef_items([I|Is], F) :- ccl_redef_item(I, F), ccl_redef_items(Is, F).
%% a header of the program's own: its items, which are those that the file's run took at this #include (1.6.196); a macro file's C
%% header, which the reader includes, is not walked
ccl_redef_item(include(_, _, file(P, _, U)), _) :- !, ( ccl_prog_file(P), ccl_text_header(P), ( U = unit(Js) ; U = partial(unit(Js), _, _) ) -> ccl_redef_items(Js, P) ; atom(P), nb_current('$ccl_rd_libs', Ps), \+ memberchk(P, Ps) -> nb_setval('$ccl_rd_libs', [P|Ps]) ; true ).
ccl_redef_item('$splice'(Js), F) :- !, ccl_redef_items(Js, F).
ccl_redef_item(I, F) :- ccl_redef_line(I, L), !, ccl_redef_check(I, F, L).
ccl_redef_item(_, _).
ccl_redef_line(function(L, _, _, _, _, _, _), L).
ccl_redef_line(declaration(L, _, _, _), L).
ccl_redef_line(typedef(L, _), L).
ccl_redef_line(declare(L, _), L).
%% AN INSTANCE'S FUNCTION OR OBJECT, `linkonce' (ccl_inst_linkonce/2), is not walked: the type macro makes it, no program writes the
%% word, and the lowering keeps one of it -- in a process that loaded two macro files of one type macro's predicate
%% (RULES.md's Not done: two macro files that define one predicate), `hdrinst.c' over `<vector.pl>' after a read over
%% `tvector.pl' made `vector_int_len' in its own header and again in its file
ccl_redef_check(function(_, Sto, Ret, N, Ps, V, Body), F, L) :- !, ( atom(N), Body \== none, Sto \== linkonce -> ccl_redef_storage(fn, N, Sto, F, L), ccl_redef_fn_check(N, fn(Ret, Ps, V), F, L), ccl_redef_name(fn, N, F, L), ccl_redef_block_externs(Body, F) ; true ).
ccl_redef_check(declaration(_, Sto, Base, Ds), F, L) :- !, ccl_redef_tags(Base, F, L), ( Sto == linkonce -> true ; ccl_redef_objects(Ds, Sto, F, L) ).
ccl_redef_check(typedef(_, Ds), F, L) :- !, ( Ds = [var(_, T, _)|_] -> ccl_redef_tags(T, F, L) ; true ), ccl_redef_typedefs(Ds, F, L).
ccl_redef_check(declare(_, Base), F, L) :- ccl_redef_tags(Base, F, L).
ccl_redef_name(K, N, F, L) :- ( ccl_redef_seen(K, N, _) -> ccl_redef_words(K, N, F, L, W), ccl_refuse_on(F, L, W, prev(K, N, L)) ; ccl_redef_see(K, N, y) ).
%% AN `extern inline' DEFINITION DEFINED AGAIN AFTER IT, IN A GNU MODE, IS CLANG'S `redefinition of a 'extern inline' function
%% 'k' is not supported in C99 mode' (1.6.41; ccl_gnu_inline_item/3's note '$ccl_ext_inlines'): clang says so under its
%% default gnu17 and plain `redefinition of 'k'' under -std=c99, c11, c17 and c23, and so where the second definition is the
%% `extern inline' one
ccl_redef_words(fn, N, F, L, ['redefinition of a \'extern inline\' function \'', N, '\' is not supported in C99 mode']) :- \+ nb_current('$ccl_iso', yes),
    nb_current('$ccl_ext_inlines', Es), member(N-F0-L0, Es), \+ ( F0 == F, L0 == L ), !.
ccl_redef_words(_, N0, _, _, ['redefinition of \'', N, '\'']) :- ccl_ovl_written(N0, N).
%% an object with an initializer is its definition (C17 6.9.2/1), `extern' or not; a tentative one is none
ccl_redef_objects([], _, _, _).
ccl_redef_objects([var(N, T, Init)|Ds], Sto, F, L) :-
    ( atom(N), Sto \== typedef, Sto \== linkonce -> ( ccl_redef_fn_type(T) -> SK = fn ; SK = obj ), ( SK == obj, ccl_redef_seen(ot, N, OT), \+ ccl_redef_obj_compat(OT, T) -> true ; ccl_redef_storage(SK, N, Sto, F, L) ) ; true ),   % ... one of another type is told by its type alone
    ( atom(N), Sto \== typedef, \+ ccl_redef_fn_type(T) -> ccl_redef_obj_type(N, T, Sto, Init, F, L) ; atom(N), Sto \== typedef, Sto \== linkonce -> ccl_redef_fn_check(N, T, F, L) ; true ),
    ( atom(N), Init \== none, Sto \== typedef, \+ ccl_redef_fn_type(T) -> ccl_redef_name(obj, N, F, L) ; true ),
    ccl_redef_objects(Ds, Sto, F, L).
%% A NAME'S LINKAGE IS ITS FIRST DECLARATION'S (1.6.196; C17 6.2.2/3 to /7, undefined where a name has both): `int f(void); static
%% int f(void) { ... }' and `extern int s; static int s;' are clang's `static declaration of 'f' follows non-static declaration',
%% and `static int s; int s;' `non-static declaration of 's' follows static declaration' -- an object's alone, a function declared
%% again with no `static' keeps it --; each was built. The table st holds each name that is static
ccl_redef_storage(K, N, static, F, L) :- !,
    (   ccl_redef_seen(st, N, _) -> true
    ;   ( K == fn -> Old = ft ; Old = ot ), ( ccl_redef_seen(Old, N, _) -> ccl_refuse_on(F, L, ['static declaration of \'', N, '\' follows non-static declaration'], prev(static, N, L)) ; ccl_redef_lib_extern(N) -> ccl_refuse_on(F, L, ['static declaration of \'', N, '\' follows non-static declaration'], prev(library, N, L)) ; true ), ccl_redef_see(st, N, y) ).
ccl_redef_storage(obj, N, Sto, F, L) :- Sto \== extern, ccl_redef_seen(st, N, _), !, ccl_refuse_on(F, L, ['non-static declaration of \'', N, '\' follows static declaration'], prev(any, N, L)).
ccl_redef_storage(_, _, _, _, _).
%% ... AND A `static' DECLARATION OF WHAT A LIBRARY HEADER DECLARED BEFORE IT, `static int puts(const char *s) { ... }' after <stdio.h> (1.6.196):
%% the walk reads no library header, and it built, the program's function taken. The library's declaration counts where the run keeps it: the
%% header read preprocessed has it, not `static' (ir_hdr_pp_items/2) -- a raw read holds the arms that the run does not take too, glibc's
%% strlcpy() under -std=c17 among them, which a program may define itself
ccl_redef_lib_extern(N) :- ccl_nm_get('$ccl_prog_over', N, _), nb_current('$ccl_rd_libs', Ps), member(P, Ps), catch(ir_hdr_pp_items(P, Is), _, fail), member(I0, Is), ir_hdr_flat(I0, I), ccl_redef_lib_names(I, N), !.
ccl_redef_lib_names(function(_, Sto, _, N0, _, _, _), N) :- N0 == N, Sto \== static.
ccl_redef_lib_names(declaration(_, Sto, _, Vs), N) :- Sto \== static, Sto \== typedef, member(var(N0, _, _), Vs), N0 == N.
ccl_redef_fn_type(T) :- ( T = fn(_, _, _) -> true ; catch(ccl_resolve_type(T, R), _, fail), R = fn(_, _, _) ).
%% ... AND A BLOCK'S `extern' DECLARATION OF AN OBJECT (1.6.25; C17 6.2.2/4, 6.7/4): it names the file scope's object, so
%% another type is clang's `redeclaration of 'x' with a different type: 'int' vs 'long'' at the block's line, a hidden
%% outer name or not, and a later declaration at file scope is held to its type -- `void f(void) { extern long x; } int
%% x;' is `redefinition of 'x' with a different type: 'int' vs 'long''. Each function's body is searched for them
ccl_redef_block_externs(Body, F) :- findall(d(L, N, T), ccl_block_extern(Body, L, N, T), Ds), ccl_redef_block_decls(Ds, F).
ccl_block_extern(declaration(L, extern, _, Vs), L, N, T) :- !, member(var(N, T, _), Vs), atom(N), \+ ccl_redef_fn_type(T).
ccl_block_extern(X, L, N, T) :- compound(X), X =.. [_|As], member(A, As), compound(A), ccl_block_extern(A, L, N, T).
ccl_redef_block_decls([], _).
ccl_redef_block_decls([d(L, N, T)|Ds], F) :- ccl_redef_obj_type(N, T, extern, none, F, L), ccl_redef_block_decls(Ds, F).
%% AN OBJECT OF THE FILE SCOPE DECLARED AGAIN WITH ANOTHER TYPE (1.6.24; C17 6.7/4, a constraint: the declarations of one
%% object in one scope have compatible types, 6.2.7), in clang's words: `redefinition of 'x' with a different type: 'long'
%% vs 'int'', `redeclaration of' where the later one is `extern' with no initializer; `int x; long x;' was built, the
%% second type the object's. Compatible is `_Generic''s canonical type (ccl_type_canon/2) and an array's bound or a
%% function's prototype that one side leaves out (ccl_canon_compat/2); an enumeration for an integer type is taken, since
%% its type is clang's choice, and a type that does not resolve is not compared. The table ot holds the latest declaration's
ccl_redef_obj_type(N, T, Sto, Init, F, L) :-
    (   ccl_redef_seen(ot, N, T0), \+ ccl_redef_obj_compat(T0, T)
    ->  ( Init == none, Sto == extern -> K = redeclaration ; K = redefinition ), ccl_redef_words(T, A), ccl_redef_words(T0, B),
        ccl_refuse_on(F, L, [K, ' of \'', N, '\' with a different type: \'', A, '\' vs \'', B, '\''], prev(any, N, L))
    ;   ccl_redef_see(ot, N, T) ).
%% A FUNCTION DECLARED AGAIN WITH ANOTHER TYPE (1.6.77; C17 6.7/4, 6.7.6.3/15), clang's `conflicting types for 'f'' at the
%% later declaration or definition's line: another result, another count of parameters, an ellipsis on one side; a
%% prototype that one side leaves out is compatible (ccl_canon_compat/2). The table ft holds the first
ccl_redef_fn_check(N, T, F, L) :-
    (   ccl_redef_seen(ft, N, T0) -> ( ccl_redef_obj_compat(T0, T) -> true ; ccl_ovl_written(N, WN), ccl_refuse_on(F, L, ['conflicting types for \'', WN, '\''], prev(any, WN, L)) )
    ;   ccl_redef_see(ft, N, T) ).
ccl_redef_obj_compat(T00, T10) :- ccl_lang(c), ( X = T00 ; X = T10 ), ck_sub_term(Y, X), compound(Y), Y = typedef(N), atom(N), \+ catch(ccl_typedef_of(N, _), _, fail), !.   % a type's name that nothing declares has its own word (1.6.196)
ccl_redef_obj_compat(T00, T10) :- ccl_redef_adjust(T00, T0), ccl_redef_adjust(T10, T), catch(ccl_type_canon(T0, K00), _, fail), catch(ccl_type_canon(T, K10), _, fail), !, ccl_canon_unown(K00, K0), ccl_canon_unown(K10, K),
    ( ccl_canon_compat(K0, K) -> true ; ccl_redef_enum_int(K0, K) -> true ; ccl_redef_enum_int(K, K0) ),
    ccl_redef_ptr_quals(T0, P0), ccl_redef_ptr_quals(T, P), P0 == P.
ccl_redef_obj_compat(_, _).
%% TWO DECLARATIONS OF A FUNCTION COMPARE THEIR PARAMETERS' ADJUSTED TYPES (1.6.171; C17 6.7.6.3/15: "each parameter declared
%% with function or array type is taken as having the adjusted type and each parameter declared with qualified type is taken as
%% having the unqualified version of its declared type"): `int rows(int a[], int m[][2], char *argv[]);' and its definition
%% `int rows(int *a, int (*m)[2], char **argv) { ... }' are one function, and so are `int f(const int);' and `int f(int)', `int
%% g(int cb(int));' and `int g(int (*cb)(int))', at each level of a pointer to a function. They were `conflicting types for
%% 'rows'', a refusal of a program that clang builds -- a header that writes `char *argv[]' before a definition with `char **'
ccl_redef_adjust(T0, fn(R, Ps, V)) :- catch(ccl_resolve_type(T0, fn(R0, Ps0, V)), _, fail), is_list(Ps0), !, ccl_redef_adjust_ps(Ps0, Ps), ccl_redef_adjust_in(R0, R).
ccl_redef_adjust(T, T).
ccl_redef_adjust_ps([], []).
ccl_redef_adjust_ps([P0|Ps0], [P|Ps]) :-
    (   P0 = param(T0, N) -> ccl_redef_adjust_p(T0, T), P = param(T, N)
    ;   P0 = param(T0, N, D) -> ccl_redef_adjust_p(T0, T), P = param(T, N, D)
    ;   P = P0 ),
    ccl_redef_adjust_ps(Ps0, Ps).
ccl_redef_adjust_p(T0, T) :- catch(ccl_resolve_type(T0, R), _, fail), nonvar(R),
    (   R = arr(_, E) -> ccl_redef_adjust_in(E, E1), T = ptr([], E1)
    ;   R = ptr(_, X) -> ccl_redef_adjust_in(X, X1), T = ptr([], X1)
    ;   T0 = base(Q, Sp), is_list(Q) -> findall(W, ( member(W, Q), \+ ccl_canon_cv(W) ), Q1), T = base(Q1, Sp)
    ;   T = T0 ), !.
ccl_redef_adjust_p(T, T).
%% ... and inside a pointer, an array or a result, a function type's parameters alone
ccl_redef_adjust_in(T0, T) :- ( T0 = ptr(Q, X) -> ccl_redef_adjust_in(X, X1), T = ptr(Q, X1) ; T0 = arr(N, E) -> ccl_redef_adjust_in(E, E1), T = arr(N, E1) ; T0 = fn(_, Ps, _), is_list(Ps) -> ccl_redef_adjust(T0, T) ; T = T0 ).
%% THE WORD `own' IS NO PART OF C'S TYPE: a prototype's `node *own' (the pointer's) and the definition's `own node *p' (the
%% pointee's, where C's grammar puts it) name one type, which clang reads with `own' defined empty; the canonical type keeps
%% a base's qualifiers and drops a pointer's, so the two differed and `static int sum(node *own, int n);' then its
%% definition was `conflicting types for 'sum'' (found by the reader check k168 over test/c/run/ownwords.c)
ccl_canon_unown(base(Q, S), base(Q1, S)) :- !, ( is_list(Q) -> findall(X, ( member(X, Q), ccl_canon_cv(X) ), Q1) ; Q1 = Q ).   % a type qualifier stays; own, an attribute's mark and an asm label go (1.6.77, mended after its chain: `void g(void) __attribute__((unavailable)); void g(void) {}' and `int f(int) __asm__("x");' before f's definition were `conflicting types')
ccl_canon_unown(T, T1) :- compound(T), !, T =.. [F|As], ccl_canon_unown_l(As, As1), T1 =.. [F|As1].
ccl_canon_unown(T, T).
ccl_canon_cv(X) :- memberchk(X, [const, volatile, restrict, '_Atomic']), !.
ccl_canon_unown_l([], []).
ccl_canon_unown_l([A|As], [B|Bs]) :- ccl_canon_unown(A, B), ccl_canon_unown_l(As, Bs).
ccl_redef_enum_int(base(Q, [enum(_)]), base(Q, S)) :- memberchk(int, S).
%% ... and a pointer's own qualifiers at each level, an array's elements' too, which the canonical type sets aside: `int
%% *const x;' then `int *x;'
ccl_redef_ptr_quals(T, Ps) :- catch(ccl_resolve_type(T, R), _, fail), !,
    ( R = ptr(Q, X) -> findall(W, ( member(W, [const, volatile, restrict]), memberchk(W, Q) ), Ws), Ps = [Ws|Ps1], ccl_redef_ptr_quals(X, Ps1) ; R = arr(_, E) -> ccl_redef_ptr_quals(E, Ps) ; Ps = [] ).
ccl_redef_ptr_quals(_, []).
%% the tags that a type defines: its base's, through pointers, arrays and a function's result, and each member's
ccl_redef_tags(base(_, Specs), F, L) :- !, ccl_redef_specs(Specs, F, L).
ccl_redef_tags(ptr(_, T), F, L) :- !, ccl_redef_tags(T, F, L).
ccl_redef_tags(arr(_, T), F, L) :- !, ccl_redef_tags(T, F, L).
ccl_redef_tags(fn(R, _, _), F, L) :- !, ccl_redef_tags(R, F, L).
ccl_redef_tags(_, _, _).
ccl_redef_specs([], _, _).
ccl_redef_specs([Sp|Sps], F, L) :- ccl_redef_spec(Sp, F, L), ccl_redef_specs(Sps, F, L).
ccl_redef_spec(struct(Tag, Ms), F, L) :- Ms \== none, !, ccl_redef_tag(struct, Tag, Ms, F, L, New), ( New == yes -> ccl_redef_members(Ms, F, L) ; true ).
ccl_redef_spec(union(Tag, Ms), F, L) :- Ms \== none, !, ccl_redef_tag(union, Tag, Ms, F, L, New), ( New == yes -> ccl_redef_members(Ms, F, L) ; true ).
ccl_redef_spec(enum(_, [enum_base(_)]), _, _) :- ccl_lang(c), !.   % C23's opaque declaration defines nothing (1.6.196)
ccl_redef_spec(enum(Tag, Es), F, L) :- Es \== none, !, ccl_redef_tag(enum, Tag, Es, F, L, New), ( New == yes -> ccl_redef_enumerators(Es, F, L) ; true ).
ccl_redef_spec(_, _, _).
ccl_redef_members([], _, _).
ccl_redef_members([M|Ms], F, L) :- ( M = member(T, _, _) -> ccl_redef_tags(T, F, L) ; true ), ccl_redef_members(Ms, F, L).
%% a tag's definition: New yes where it is the tag's first, no where C23 takes it again with the same content
ccl_redef_tag(_, Tag, _, _, _, yes) :- \+ ( atom(Tag), Tag \== anon ), !.
ccl_redef_tag(K, Tag, Body, F, L, New) :-
    (   ccl_redef_seen(tag, Tag, d(K0, B0))
    ->  (   K0 \== K -> ( memberchk(enum, [K0, K]) -> true ; ccl_refuse_on(F, L, ['redefinition of \'', Tag, '\''], prev(tag, Tag, L)) ), New = no   % (an enum's and another's are two tags after it, 1.6.196)
        ;   \+ ccl_c_at_least(23) -> ccl_refuse_on(F, L, ['redefinition of \'', Tag, '\''], prev(tag, Tag, L)), New = no
        ;   ccl_redef_same_body(K, B0, Body) -> New = no
        ;   ccl_refuse_on(F, L, ['type \'', K, ' ', Tag, '\' has incompatible definitions'], prev(incompatible, Tag, L)), ( K == enum -> New = yes ; New = no ) )
    ;   ccl_redef_see(tag, Tag, d(K, Body)), New = yes ).
%% the same content (C23 6.2.7/1): the members in their order, each of the same name, a compatible type and the same
%% width; the enumerators in their order, each of the same name and value
ccl_redef_same_body(enum, B0, B) :- !, ccl_redef_enum_values(B0, 0, [], V0), ccl_redef_enum_values(B, 0, [], V), V0 == V.
ccl_redef_same_body(_, B0, B) :- ccl_redef_members_same(B0, B).
ccl_redef_members_same([], []).
ccl_redef_members_same([member(T0, N, W0)|Ms0], [member(T, N1, W)|Ms]) :- !, N == N1, ccl_redef_same_type(T0, T), ccl_redef_width(W0, V), ccl_redef_width(W, V1), V == V1, ccl_redef_members_same(Ms0, Ms).
ccl_redef_members_same([M0|Ms0], [M|Ms]) :- M0 == M, ccl_redef_members_same(Ms0, Ms).
ccl_redef_width(W, V) :- ( W == none -> V = none ; catch(ccl_const_eval(W, V0), _, fail) -> V = V0 ; V = W ).
ccl_redef_enum_values([], _, _, []).
ccl_redef_enum_values([enumerator(N, E)|Es], Next, Sofar, [N-V|Vs]) :- !,
    ( E == none -> V = Next ; catch(ccl_const_eval_in(E, Sofar, V0), _, fail) -> V = V0 ; V = E ),
    ( catch(ccl_w_add(V, 1, Next1), _, fail) -> true ; Next1 = after(V) ), ccl_redef_enum_values(Es, Next1, [N-V|Sofar], Vs).
ccl_redef_enum_values([E|Es], Next, Sofar, [E|Vs]) :- ccl_redef_enum_values(Es, Next, Sofar, Vs).
ccl_redef_enumerators([], _, _).
ccl_redef_enumerators([enumerator(N, _)|Es], F, L) :- !,
    ( ccl_redef_seen(en, N, _) -> ccl_refuse_on(F, L, ['redefinition of enumerator \'', N, '\''], prev(enumerator, N, L)) ; ccl_redef_see(en, N, y) ), ccl_redef_enumerators(Es, F, L).
ccl_redef_enumerators([_|Es], F, L) :- ccl_redef_enumerators(Es, F, L).
%% a typedef again names the same type (C17 6.7/3) -- the types compared resolved; a struct, a union or an enum of no tag
%% defined in it is a type of its own, spelled by the typedef's name, `'struct S' vs 'struct S''
ccl_redef_typedefs([], _, _).
ccl_redef_typedefs([var(N, T, _)|Ds], F, L) :- atom(N), !,
    (   ccl_redef_seen(td, N, T0)
    ->  (   \+ ccl_redef_anon_def(T0), \+ ccl_redef_anon_def(T), ccl_redef_same_type(T0, T) -> true
        ;   ccl_redef_type_words(T, N, A), ccl_redef_type_words(T0, N, B),
            ccl_refuse_on(F, L, ['typedef redefinition with different types (\'', A, '\' vs \'', B, '\')'], prev(typedef, N, L)) )
    ;   ccl_redef_see(td, N, T) ),
    ccl_redef_typedefs(Ds, F, L).
ccl_redef_typedefs([_|Ds], F, L) :- ccl_redef_typedefs(Ds, F, L).
ccl_redef_anon_def(base(_, Specs)) :- member(Sp, Specs), ( Sp = struct(anon, B) ; Sp = union(anon, B) ; Sp = enum(anon, B) ), B \== none, !.
%% two types compared in their canonical forms, `_Generic''s (ccl_type_canon/2: typedefs resolved, `signed int' an int, an
%% array's bound folded), a type that does not resolve as it is written
ccl_redef_same_type(T0, T) :- ccl_redef_canon(T0, K0), ccl_redef_canon(T, K), K0 == K.
ccl_redef_canon(T, K) :- ( catch(ccl_type_canon(T, K0), _, fail) -> K = K0 ; K = T ).
ccl_redef_type_words(base(_, [Sp]), N, A) :- ( Sp = struct(anon, B), K = struct ; Sp = union(anon, B), K = union ; Sp = enum(anon, B), K = enum ), B \== none, !, atomic_list_concat([K, ' ', N], A).
ccl_redef_type_words(T, _, A) :- ccl_redef_words(T, A).
ccl_redef_words(T, A) :- ( catch(ir_type_aka(T, A0), _, fail), atom(A0) -> A = A0 ; format(atom(A), '~w', [T]) ).
%% A MACRO'S ARGUMENT READ AFTER THE MACRO (0.264; CCLLIB.md's phase 0.7): a macro whose clause heads mark a place
%% unread(_) (ccl_pl_unread/4 in library(ccl_include)) gets that argument unread, unread(Tokens), and reads it where its
%% C text puts it (ccl_ctext_put/6), after the text declares its names: `loop(m, 3, println("{}", m))' reads the println
%% where `m' is declared, which a read of the argument first stopped with cannot_format(m). At the `(' of such a call
%% the arguments are split at the commas outside brackets, to the `)' that closes the call (ccl_unread_split/4) -- in C a
%% type macro's or a typed call's `<...>' kept whole, in C++ a template's -- and each other argument is read as a call
%% reads it; Off is one where explicit types come first (`f<int>(...)'). It fails where the macro marks no place at the
%% arity of the call, which is then read as before. cicilang++ reads such a call as cicilang does (0.270; it refused it
%% by name from 0.264, CCLLIB.md's phase 0.10): the C text that reads the argument is read by the C++ reader.
ccl_unread_macro(N) :- atom(N), nb_getval('$ccl_macros', Ms), memberchk(unread(N, _, _), Ms).
ccl_unread_call(N, Off, As, S0, S) :- ccl_unread_ahead(N, Off, S0, Parts, Is, Close, S), !, ccl_unread_read(Parts, Off, Is, As), ccl_far(Close).
ccl_unread_ahead(N, Off, [tok(p, '(', _)|T], Parts, Is, Close, S) :-
    ccl_unread_macro(N), \+ ccl_prog_named(N), ccl_unread_split(T, Parts, Close, S), length(Parts, K), K1 is K + Off + 1,
    nb_getval('$ccl_macros', Ms), memberchk(unread(N, K1, Is), Ms), !.
ccl_unread_split([tok(p, ')', L)|S], [], L, S) :- !.
ccl_unread_split(T, [P|Ps], L, S) :- ccl_unread_part(T, 0, P, T1), ccl_unread_more(T1, Ps, L, S).
ccl_unread_more([tok(p, ',', _)|T], [P|Ps], L, S) :- !, ccl_unread_part(T, 0, P, T1), ccl_unread_more(T1, Ps, L, S).
ccl_unread_more([tok(p, ')', L)|S], [], L, S).
%% one argument's tokens, to a comma or a `)' outside brackets; a bracket that closes none fails the split
ccl_unread_part([tok(p, V, L)|T], 0, [], [tok(p, V, L)|T]) :- ( V == ',' ; V == ')' ), !.
ccl_unread_part([tok(p, V, L)|T], D, [tok(p, V, L)|P], R) :- memberchk(V, ['(', '[', '{']), !, D1 is D + 1, ccl_unread_part(T, D1, P, R).
ccl_unread_part([tok(p, V, L)|T], D, [tok(p, V, L)|P], R) :- memberchk(V, [')', ']', '}']), !, D > 0, D1 is D - 1, ccl_unread_part(T, D1, P, R).
ccl_unread_part([tok(id, N, L), tok(p, '<', L2)|T], D, [tok(id, N, L)|P], R) :- ccl_unread_angle(N), ccl_unread_targs([tok(p, '<', L2)|T], 0, P1, T1), !,
    append(P1, P2, P), ccl_unread_part(T1, D, P2, R).
ccl_unread_part([X|T], D, [X|P], R) :- ccl_unread_part(T, D, P, R).
ccl_unread_angle(N) :- ( ccl_lang(cpp) -> ccl_known_template(N) ; ccl_type_macro(N, _) -> true ; ccl_macro_name(N) ).
%% a `<...>' list's tokens, to the `>' that closes it (a `>>' closing two)
ccl_unread_targs([tok(p, '<', L)|T], D, [tok(p, '<', L)|P], R) :- !, D1 is D + 1, ccl_unread_targs(T, D1, P, R).
ccl_unread_targs([tok(p, '>', L)|T], D, [tok(p, '>', L)|P], R) :- !, D1 is D - 1, ( D1 =:= 0 -> P = [], R = T ; ccl_unread_targs(T, D1, P, R) ).
ccl_unread_targs([tok(p, '>>', L)|T], D, [tok(p, '>>', L)|P], R) :- D >= 2, !, D1 is D - 2, ( D1 =:= 0 -> P = [], R = T ; ccl_unread_targs(T, D1, P, R) ).
ccl_unread_targs([X|T], D, [X|P], R) :- ccl_unread_targs(T, D, P, R).
%% the arguments: a marked place unread(Tokens), each other one read as an assignment expression, as ccl_args//1 reads it
ccl_unread_read(Parts, Off, Is, As) :- ccl_unread_read_(Parts, 1, Off, Is, As).
ccl_unread_read_([], _, _, _, []).
ccl_unread_read_([P|Ps], I, Off, Is, [A|As]) :-
    J is I + Off, ( memberchk(J, Is) -> A = unread(P) ; once(phrase(ccl_assign_expr(A), P)) ), I1 is I + 1, ccl_unread_read_(Ps, I1, Off, Is, As).
%% a macro's arguments from its `(' to its `)': unread where it marks them, else read (ccl_args//1)
ccl_macro_args(N, Off, As) --> ccl_unread_call(N, Off, As), !.
ccl_macro_args(_, _, As) --> ccl_p('('), ccl_args(As), ccl_p(')').
%% a macro that took an argument unread gives back none unread: a C text reads it
ccl_unread_back(N, As, R0, File, L) :- memberchk(unread(_), As), ccl_holds_unread(R0), !,
    atomic_list_concat(['the macro ', N, ' gives back an argument that it took unread: a C text reads it, `@x'' with x = the argument'], M),
    throw(error(macro_error(M, here(File, L)), _)).
ccl_unread_back(_, _, _, _, _).
ccl_holds_unread(T) :- compound(T), ( T = unread(_) -> true ; T =.. [_|As], member(A, As), ccl_holds_unread(A) -> true ).
%% the arguments as a diagnostic and the expansions' record name them: an unread one by its text
ccl_noted_args(As, As) :- \+ memberchk(unread(_), As), !.
ccl_noted_args([], []).
ccl_noted_args([A|As], [B|Bs]) :- ( A = unread(Ts) -> ccl_toks_text(Ts, X), B = unread(X) ; B = A ), ccl_noted_args(As, Bs).
%% tokens spelled (pp_spell/2), a space between two unless the first opens a bracket, the second closes one or is a
%% comma or a `;', or the two are a name and its call, index or `++'
ccl_toks_text(Ts, A) :- ccl_toks_codes(Ts, none, Cs), atom_codes(A, Cs).
ccl_toks_codes([], _, []).
ccl_toks_codes([T|Ts], Prev, Cs) :-
    pp_spell(T, C1), ( Prev == none -> C2 = C1 ; ccl_toks_tight(Prev, T) -> C2 = C1 ; C2 = [0' |C1] ), append(C2, C3, Cs), ccl_toks_codes(Ts, T, C3).
ccl_toks_tight(tok(p, P, _), _) :- memberchk(P, ['(', '[', '.', '->', '!', '~']), !.
ccl_toks_tight(_, tok(p, P, _)) :- memberchk(P, [')', ']', ',', ';', '.', '->']), !.
ccl_toks_tight(tok(id, _, _), tok(p, P, _)) :- memberchk(P, ['(', '[', '++', '--']), !.
ccl_toks_tight(tok(p, P0, _), tok(p, P, _)) :- memberchk(P0, [')', ']']), memberchk(P, ['(', '[']).
ccl_stmt_of(L, E, S) :- ccl_is_stmt(E), !, ccl_add_lines(L, E, S).
ccl_stmt_of(L, E, expr(L, E)).
ccl_is_stmt('$splice'(_)).
ccl_is_stmt(T) :- functor(T, F, _), memberchk(F, [block, if, while, do, for, return, break, continue, goto, switch, case, default, label, empty, declaration, typedef, declare, defer]).
%% C-TEXT (0.260; CCLLIB.md's phase 0.1): a macro writes C text with holes, and the reader reads it with its own lexer
%% (ccl_tokens/3) and grammar in the read that runs -- its typedef names, tags, scope and macros: as file-scope items
%% (ccl_c_items/3, read at file scope), as block items in the call's scope (ccl_c_stmts/3), as one expression
%% (ccl_c_expr/3) or as a type name (ccl_c_type/3). A hole is `@Name' outside a literal and a comment, bound in Holes as
%% Name = type(T), expr(E), stmt(S), name(Atom) or unread(Tokens), an argument taken unread (0.264), its tokens read in the
%% text's place; `@{Name}' pastes a name hole into an identifier (`@{N}_push'). A type
%% hole is a typedef name of its own while the text is read, `ccl_hole_Q_Name' (Q the text's number), and stays one in
%% the read's tables, which noted the text's declarations through it; in the AST it is its type, the qualifiers before
%% it joining the type as a typedef's do (C17 6.7.8/3: `const @T' over `int *' is `int *const'). An expression hole is
%% a name declared with its type, then its AST; a statement hole `@S;' is its statement. Every token takes the line of
%% the macro's call; a text that does not read names its own line. The text is lexed, never preprocessed, so the
%% program's #defines do not reach it. The globals of the item that the reader reads now are put back after the text
%% (ccl_ctext_keys/1), and the scope too after a file-scope read; what the text declares stays declared. An error is
%% the ball error(ctext_error(Message), _), which the macro's expansion reports at its call with the macro and its file.
ccl_c_items(Text, Holes, Items) :- ccl_ctext(items, Text, Holes, Items).
ccl_c_stmts(Text, Holes, Stmts) :- ccl_ctext(stmts, Text, Holes, Stmts).
ccl_c_expr(Text, Holes, Expr) :- ccl_ctext(expr, Text, Holes, Expr).
ccl_c_type(Text, Holes, Type) :- ccl_ctext(type, Text, Holes, Type).
ccl_ctext(Kind, Text, Holes, Out) :-
    ccl_ctext_codes(Text, Cs0), ccl_ctext_seq(Q), ccl_ctext_fill(Cs0, Q, Holes, Cs, Used0), sort(Used0, Stands),
    ccl_here(_, L), ccl_ctext_keys(Ks), ccl_ctext_save(Ks, Saved), nb_getval('$ccl_scope', Sc0),
    ( nb_current('$ccl_expansions', Es0) -> length(Es0, N0) ; N0 = 0 ),
    (   catch(ccl_ctext_read(Kind, Cs, L, Stands, Out0), E, ( ccl_ctext_restore(Saved), nb_setval('$ccl_scope', Sc0), throw(E) ))
    ->  ccl_ctext_restore(Saved), ( Kind == items -> nb_setval('$ccl_scope', Sc0) ; true )
    ;   ccl_ctext_restore(Saved), nb_setval('$ccl_scope', Sc0), fail ),
    ccl_ctext_subst(Out0, Stands, Out1), ccl_ctext_nx(Kind, Out1, Out), ccl_ctext_expansions(N0, Stands).
%% A C TEXT'S FUNCTIONS ARE NOEXCEPT IN C++ (0.267; CCLLIB.md's phase 0.10): the text is C, which throws nothing, so a
%% call of one is no throw point for the safe part's defer rule -- `vec_int_push(&v, x)' over an own buffer was `owner
%% live where a call may throw' -- and the lowering makes it a plain call; the storage word goes under noexcept's mark
ccl_ctext_nx(items, Is0, Is) :- ccl_lang(cpp), !, ccl_ctext_nx_items(Is0, Is), ccl_ctext_note_fns(Is).
ccl_ctext_nx(_, X, X).
ccl_ctext_nx_items([], []).
ccl_ctext_nx_items([function(L, S, R, F, Ps, V, B)|Is], [function(L, nxif(bool(true), S), R, F, Ps, V, B)|Js]) :- S \= nxif(_, _), !, ccl_ctext_nx_items(Is, Js).
ccl_ctext_nx_items([I|Is], [I|Js]) :- ccl_ctext_nx_items(Is, Js).
%% ... AND THEIR NAMES ARE NOTED (1.6.64): the text is C, whose void pointer converts to another and whose pointer may drop a
%% qualifier, so C++'s own rule of the two passes over its functions (cpp_strict_misfit/3, cpp_ctext_fn_now/0)
ccl_ctext_note_fns(Is) :- findall(F, ( member(function(_, _, _, F, _, _, _), Is), atom(F) ), Fs), ( nb_current('$ccl_ctext_fns', Fs0) -> true ; Fs0 = [] ), append(Fs, Fs0, Fs1), nb_setval('$ccl_ctext_fns', Fs1).
%% A FUNCTION OF A TYPE MACRO'S C TEXT (1.6.137): in C an instance's, which is linkonce (ccl_inst_linkonce/2); in C++ one
%% that the read noted above. Its assignment over an instance's object is C's store, where the program's own code drops
%% the old value first (library(ccl_ir)'s ir_place_drop/2, library(ccl_check)'s ck_place_over/2)
ccl_ctext_fn(Name, Sto) :- ccl_lang(cpp), !, atom(Name), nb_current('$ccl_ctext_fns', Fs), memberchk(Name, Fs).
ccl_ctext_fn(Name, Sto) :- ( Sto = nxif(_, S) -> true ; S = Sto ), ( S == linkonce -> true ; S == static, ccl_inst_fn_name(Name) ).
%% ... AND A STATIC ONE OF THE TEXT (1.6.141), an inner helper of an instance, `deque_int__open', `priority_queue_int__up',
%% named after an instance of the unit: its assignments over an element are the text's, which move the elements in the
%% buffer; a drop of the old value there freed an element that a local of the text held, over owning elements
ccl_inst_fn_name(Name) :- atom(Name), nb_current('$ccl_instances', Is), member(inst(_, _, T, _), Is), ccl_inst_type_name(T, TN), atom_concat(TN, '__', P), sub_atom(Name, 0, _, _, P), !.
%% the macros that the text called, noted with their arguments (ccl_note_expansion/3, the newest first): the stand-ins
%% in them replaced, so that a later diagnostic names what the program wrote
ccl_ctext_expansions(N0, Stands) :-
    (   Stands \== [], nb_current('$ccl_expansions', Es1), length(Es1, N1), K is N1 - N0, K > 0
    ->  length(New, K), append(New, Es0, Es1), ccl_ctext_subst(New, Stands, New1), append(New1, Es0, Es), nb_setval('$ccl_expansions', Es)
    ;   true ).
ccl_ctext_codes(T, Cs) :- ( is_list(T) -> Cs = T ; atomic(T) -> atom_codes(T, Cs) ).
ccl_ctext_seq(Q) :- ( nb_current('$ccl_ctext_seq', Q0) -> true ; Q0 = 0 ), Q is Q0 + 1, nb_setval('$ccl_ctext_seq', Q).
%% the text's holes filled: a name hole's atom, any other hole's stand-in; a literal and a comment copied as they
%% stand; Used: the stand-ins met, Stand-Value
ccl_ctext_fill([], _, _, [], []).
ccl_ctext_fill([C|Cs], Q, Hs, [C|Out], Used) :- ( C =:= 34 ; C =:= 39 ), !, ccl_ctext_quoted(Cs, C, Lit, Rest), append(Lit, Out1, Out), ccl_ctext_fill(Rest, Q, Hs, Out1, Used).
ccl_ctext_fill([0'/, 0'/|Cs], Q, Hs, [0'/, 0'/|Out], Used) :- !, ccl_ctext_line_end(Cs, Com, Rest), append(Com, Out1, Out), ccl_ctext_fill(Rest, Q, Hs, Out1, Used).
ccl_ctext_fill([0'/, 0'*|Cs], Q, Hs, [0'/, 0'*|Out], Used) :- !, ccl_ctext_block_end(Cs, Com, Rest), append(Com, Out1, Out), ccl_ctext_fill(Rest, Q, Hs, Out1, Used).
ccl_ctext_fill([0'@|Cs], Q, Hs, Out, Used) :- !, ccl_ctext_hole(Cs, Name, Paste, Rest), ccl_ctext_put(Name, Paste, Q, Hs, Codes, Used0), append(Codes, Out1, Out), ccl_ctext_fill(Rest, Q, Hs, Out1, Used1), append(Used0, Used1, Used).
ccl_ctext_fill([C|Cs], Q, Hs, [C|Out], Used) :- ccl_ctext_fill(Cs, Q, Hs, Out, Used).
ccl_ctext_quoted([], _, [], []).
ccl_ctext_quoted([0'\\, C|Cs], Q, [0'\\, C|Lit], Rest) :- !, ccl_ctext_quoted(Cs, Q, Lit, Rest).
ccl_ctext_quoted([C|Cs], Q, [C], Cs) :- C =:= Q, !.
ccl_ctext_quoted([C|Cs], Q, [C|Lit], Rest) :- ccl_ctext_quoted(Cs, Q, Lit, Rest).
ccl_ctext_line_end([], [], []).
ccl_ctext_line_end([10|Cs], [10], Cs) :- !.
ccl_ctext_line_end([C|Cs], [C|Com], Rest) :- ccl_ctext_line_end(Cs, Com, Rest).
ccl_ctext_block_end([], [], []).
ccl_ctext_block_end([0'*, 0'/|Cs], [0'*, 0'/], Cs) :- !.
ccl_ctext_block_end([C|Cs], [C|Com], Rest) :- ccl_ctext_block_end(Cs, Com, Rest).
%% a hole's name after `@': `{Name}', pasted, or an identifier's characters
ccl_ctext_hole([0'{|Cs], Name, paste, Rest) :- !,
    ccl_ctext_idcodes(Cs, Ns, Rest0),
    ( Ns \== [], Rest0 = [0'}|Rest] -> atom_codes(Name, Ns) ; ccl_ctext_error('C text: `@{` takes a hole''s name, then `}`') ).
ccl_ctext_hole(Cs, Name, plain, Rest) :-
    ccl_ctext_idcodes(Cs, Ns, Rest), ( Ns \== [] -> atom_codes(Name, Ns) ; ccl_ctext_error('C text: an `@` with no hole''s name after it') ).
ccl_ctext_idcodes([C|Cs], [C|Ns], Rest) :- ccl_ctext_idchar(C), !, ccl_ctext_idcodes(Cs, Ns, Rest).
ccl_ctext_idcodes(Rest, [], Rest).
ccl_ctext_idchar(C) :- ( C >= 0'a, C =< 0'z -> true ; C >= 0'A, C =< 0'Z -> true ; C >= 0'0, C =< 0'9 -> true ; C =:= 0'_ ).
%% a hole's text: a name hole's atom; a type, expression or statement hole's stand-in, which is never pasted
ccl_ctext_put(Name, Paste, Q, Hs, Codes, Used) :-
    ( memberchk(Name = V, Hs) -> true ; atom_concat('C text: no hole @', Name, M), ccl_ctext_error(M) ),
    (   V = name(A) -> atom_codes(A, Codes), Used = []
    ;   Paste == paste -> atomic_list_concat(['C text: @{', Name, '} pastes a name hole, and @', Name, ' is none'], M2), ccl_ctext_error(M2)
    ;   ( V = type(_) ; V = expr(_) ; V = stmt(_) ; V = unread(_) ) -> atomic_list_concat([ccl_hole_, Q, '_', Name], H), atom_codes(H, Codes), Used = [H-V]
    ;   atomic_list_concat(['C text: the hole @', Name, ' is bound to none of type(T), expr(E), stmt(S), name(A), unread(Tokens)'], M3), ccl_ctext_error(M3) ).
%% the globals of the item that the reader reads now, which a read inside it changes
ccl_ctext_keys(['$ccl_item', '$ccl_vec', '$ccl_as', '$ccl_mode', '$ccl_envlog', '$ccl_envlog_n', '$ccl_packed', '$ccl_packn', '$ccl_transparent', '$ccl_galign', '$ccl_abitag', '$ccl_far',
    '$ccl_targ', '$ccl_hidden', '$ccl_hidden_lead', '$ccl_class', '$ccl_nx', '$ccl_nxc', '$ccl_alias_rhs', '$ccl_tt_pending',
    '$ccl_tt_frames', '$ccl_vhead', '$ccl_tmpl_depth', '$ccl_ptreq', '$ccl_nua', '$ccl_asm']).
ccl_ctext_save([], []).
ccl_ctext_save([K|Ks], Saved) :- ( nb_current(K, V) -> Saved = [K-V|S1] ; Saved = S1 ), ccl_ctext_save(Ks, S1).
ccl_ctext_restore([]).
ccl_ctext_restore([K-V|Ss]) :- nb_setval(K, V), ccl_ctext_restore(Ss).
%% the text lexed and read, every token at the call's line L, a file-scope read at file scope; a text that does not read
%% is read again at its own lines, for the line that the error names; the names that it uses are no uses of the
%% program's file, which a C text's functions may call in any order (1.1.2, ccl_use_quiet/1)
ccl_ctext_read(Kind, Cs, L, Stands, Out) :-
    ccl_use_quiet(Q), ( nb_current('$ccl_in_ctext', C0) -> true ; C0 = no ), b_setval('$ccl_in_ctext', yes),   % a macro's C text, whose `_Bool' C++ takes (ccl_specs/10)
    ( catch(ccl_tokens(Cs, Ts0, R), _, fail) -> true ; R = Cs ),
    ( R == [] -> true ; ( ccl_line_of(Cs, R, TL0) -> true ; TL0 = 1 ), ccl_ctext_fail(['C text: the text does not lex (its line ', TL0, ')']) ),
    ccl_ctext_at(Ts0, L, Ts1), ccl_ctext_unread(Ts1, Stands, Ts),
    ( Kind == items -> nb_setval('$ccl_scope', []) ; true ),
    ccl_ctext_open(Stands), nb_setval('$ccl_far', 0),
    (   ccl_ctext_parse(Kind, Ts, Out0) -> Out = Out0
    ;   nb_setval('$ccl_far', 0), ( catch(ccl_ctext_parse(Kind, Ts0, _), _, fail) -> Again = read ; Again = no ), ccl_farthest(TL),
        ccl_ctext_kind(Kind, KW),
        (   Again == read, memberchk(_-unread(_), Stands)   % the text reads with its stand-ins: the argument does not
        ->  ccl_ctext_fail(['C text: an argument taken unread does not read where the text puts it, in ', KW])
        ;   ccl_ctext_fail(['C text: the text does not read as ', KW, ' (its line ', TL, ')']) ) ),
    b_setval('$ccl_use_off', o(Q)), b_setval('$ccl_in_ctext', C0).
ccl_ctext_fail(Parts) :- atomic_list_concat(Parts, M), ccl_ctext_error(M).
ccl_ctext_error(M) :- throw(error(ctext_error(M), _)).
ccl_ctext_at([], _, []).
ccl_ctext_at([T|Ts], L, [U|Us]) :- ( T = tok(K, V, _) -> U = tok(K, V, L) ; U = T ), ccl_ctext_at(Ts, L, Us).
%% an argument taken unread (0.264): its tokens where its hole's stand-in stands, at their own lines, read with the text
ccl_ctext_unread(Ts, Ss, Ts) :- \+ memberchk(_-unread(_), Ss), !.
ccl_ctext_unread([], _, []).
ccl_ctext_unread([T|Ts], Ss, Out) :- ( T = tok(id, H, _), memberchk(H-unread(U), Ss) -> append(U, Out1, Out) ; Out = [T|Out1] ), ccl_ctext_unread(Ts, Ss, Out1).
%% a type hole a typedef name, an expression hole a name of its expression's type, while the text is read
ccl_ctext_open([]).
ccl_ctext_open([H-V|Ss]) :- ccl_ctext_open_(V, H), ccl_ctext_open(Ss).
ccl_ctext_open_(type(T), H) :- !, ccl_note_typedef(H, T), ccl_add_envs([H]).
ccl_ctext_open_(expr(E), H) :- !, ( catch(ccl_type_of(E, T), _, fail), T \== unknown -> ccl_declare(H, T) ; true ).
ccl_ctext_open_(_, _).
ccl_ctext_parse(items, Ts, Items) :- phrase(ccl_externals(genv, Items), Ts, []).
ccl_ctext_parse(stmts, Ts, Stmts) :- phrase(ccl_block_items(genv, Stmts), Ts, []).
ccl_ctext_parse(expr, Ts, E) :- phrase(ccl_expr(E), Ts, []).
ccl_ctext_parse(type, Ts, T) :- phrase(ccl_type_name(genv, T), Ts, []).
ccl_ctext_kind(items, 'file-scope items').
ccl_ctext_kind(stmts, statements).
ccl_ctext_kind(expr, 'an expression').
ccl_ctext_kind(type, 'a type name').
%% the stand-ins replaced in the AST: a type hole's typedef name by its type, the qualifiers before it joining it; an
%% expression hole's name by its AST; a statement hole's expression statement by its statement
ccl_ctext_subst(T, [], T) :- !.
ccl_ctext_subst(T, _, T) :- var(T), !.
ccl_ctext_subst(base(Q, [typedef(H)]), Ss, T) :- atom(H), memberchk(H-type(T0), Ss), !, ccl_ctext_qualify(Q, T0, T).
ccl_ctext_subst(id(H), Ss, E) :- atom(H), memberchk(H-expr(E), Ss), !.
ccl_ctext_subst(expr(L, id(H)), Ss, S) :- atom(H), memberchk(H-stmt(S0), Ss), !, ccl_add_lines(L, S0, S).
ccl_ctext_subst(T, Ss, T1) :- compound(T), !, T =.. [F|As], ccl_ctext_subst_list(As, Ss, Bs), T1 =.. [F|Bs].
ccl_ctext_subst(T, _, T).
ccl_ctext_subst_list([], _, []).
ccl_ctext_subst_list([A|As], Ss, [B|Bs]) :- ccl_ctext_subst(A, Ss, B), ccl_ctext_subst_list(As, Ss, Bs).
ccl_ctext_qualify([], T, T) :- !.
ccl_ctext_qualify(Q, base(Q0, S), base(Q1, S)) :- !, ccl_ctext_union(Q, Q0, Q1).
ccl_ctext_qualify(Q, ptr(Q0, X), ptr(Q1, X)) :- !, ccl_ctext_union(Q, Q0, Q1).
ccl_ctext_qualify(Q, arr(N, E), arr(N, E1)) :- !, ccl_ctext_qualify(Q, E, E1).
ccl_ctext_qualify(_, T, T).
ccl_ctext_union([], Q, Q).
ccl_ctext_union([X|Xs], Q0, Q) :- ( memberchk(X, Q0) -> Q1 = Q0 ; append(Q0, [X], Q1) ), ccl_ctext_union(Xs, Q1, Q).
%% a macro may write a statement in its short form -- expr(E), if(C, T, E),
%% return(E) ... -- and here it gets the line of the call (declarations and
%% defers written with line 0 too); a lined one is left as it is; the walk
%% goes into blocks, and through expressions into their stmt_expr blocks
ccl_add_lines(_, V, V) :- var(V), !.
ccl_add_lines(L, '$splice'(Is), '$splice'(Js)) :- !, ccl_add_lines_list(L, Is, Js).
ccl_add_lines(L, block(Is), block(Js)) :- !, ccl_add_lines_list(L, Is, Js).
ccl_add_lines(L, expr(E), expr(L, E1)) :- !, ccl_add_lines(L, E, E1).
ccl_add_lines(L, if(C, T, E), if(L, C1, T1, E1)) :- !, ccl_add_lines(L, C, C1), ccl_add_lines(L, T, T1), ccl_add_lines(L, E, E1).
ccl_add_lines(L, while(C, S), while(L, C1, S1)) :- !, ccl_add_lines(L, C, C1), ccl_add_lines(L, S, S1).
ccl_add_lines(L, do(S, C), do(L, S1, C1)) :- !, ccl_add_lines(L, S, S1), ccl_add_lines(L, C, C1).
ccl_add_lines(L, for(I, C, St, S), for(L, I, C1, St1, S1)) :- !, ccl_add_lines(L, C, C1), ccl_add_lines(L, St, St1), ccl_add_lines(L, S, S1).
ccl_add_lines(L, return(E), return(L, E1)) :- !, ccl_add_lines(L, E, E1).
ccl_add_lines(L, return, return(L)) :- !.
ccl_add_lines(L, break, break(L)) :- !.
ccl_add_lines(L, continue, continue(L)) :- !.
ccl_add_lines(L, goto(N), goto(L, N)) :- !.
ccl_add_lines(L, switch(E, S), switch(L, E1, S1)) :- !, ccl_add_lines(L, E, E1), ccl_add_lines(L, S, S1).
ccl_add_lines(L, case(E, S), case(L, E, S1)) :- !, ccl_add_lines(L, S, S1).
ccl_add_lines(L, default(S), default(L, S1)) :- !, ccl_add_lines(L, S, S1).
ccl_add_lines(L, label(N, S), label(L, N, S1)) :- atom(N), !, ccl_add_lines(L, S, S1).
ccl_add_lines(L, declaration(0, St, B, Vs), declaration(L, St, B, Vs1)) :- !, ccl_add_lines_vars(L, Vs, Vs1).
ccl_add_lines(L, defer(0, Vs, B), defer(L, Vs, B1)) :- !, ccl_add_lines(L, B, B1).
ccl_add_lines(L, T, T1) :- compound(T), functor(T, F, _), \+ memberchk(F, [expr, if, while, do, for, return, switch, case, default, label, declaration, defer, typedef, declare]), !,
    T =.. [F|As], ccl_add_lines_list(L, As, Bs), T1 =.. [F|Bs].
ccl_add_lines(_, T, T).
ccl_add_lines_list(_, [], []).
ccl_add_lines_list(L, [X|Xs], [Y|Ys]) :- ( is_list(X) -> ccl_add_lines_list(L, X, Y) ; ccl_add_lines(L, X, Y) ), ccl_add_lines_list(L, Xs, Ys).
ccl_add_lines_vars(_, [], []).
ccl_add_lines_vars(L, [var(N, T, I)|Vs], [var(N, T, I1)|Vs1]) :- ccl_add_lines(L, I, I1), ccl_add_lines_vars(L, Vs, Vs1).
ccl_splice('$splice'(L), More, Items) :- !, append(L, More, Items).
ccl_splice(I, More, [I|More]).

%% typedef names the headers would have declared; the file may add its own
ccl_seed_typedefs([size_t, ssize_t, ptrdiff_t, intptr_t, uintptr_t, int8_t, int16_t, int32_t, int64_t,
    uint8_t, uint16_t, uint32_t, uint64_t, bool, 'FILE', va_list, time_t, clock_t, off_t, pid_t,
    uid_t, gid_t, mode_t, 'DIR', wchar_t, jmp_buf, sigset_t, socklen_t, pthread_t, pthread_mutex_t,
    '__int128_t', '__uint128_t', '__builtin_va_list', '__builtin_ms_va_list']).   % `__builtin_va_list' (1.6.170): a type name wherever one may stand -- an unnamed parameter in C, `int vsprintf(char *, const char *, __builtin_va_list);', was a syntax error, and C++'s `sizeof(__builtin_va_list)' an undeclared identifier; the compiler's own 128-bit types, which clang predefines and libc++ writes (`using type = __uint128_t;'); typedefs of `__int128' and `unsigned __int128' (ccl_typedef_of, 0.117)

%% the typedef names in force, kept globally too, for the casts and sizeofs
%% that sit deep in an expression where no Env is threaded
ccl_set_env(Env) --> { ccl_env_put(Env) }.
%% the threaded env's new names join the global one (never replace it: the global holds what a C++ class,
%% a template parameter or a member alias added on the side, which the threaded env never sees)
ccl_env_sync(Env0, Env1) :- ( Env1 == Env0 -> true ; ccl_env_added(Env1, Env0, New), ccl_add_envs(New) ).
ccl_env_added(E1, E0, []) :- E1 == E0, !.
ccl_env_added([N|E1], E0, [N|New]) :- !, ccl_env_added(E1, E0, New).
ccl_env_added(E1, _, E1).
ccl_known_typedef(Env, N) :- ccl_env_member(Env, N).
%% the threaded env walked (it may end in the marker `genv' where a deep rule stands for the global env), then the
%% global env's SET -- never a copy of the global env's six hundred names, which the parser asked at nearly every
%% identifier: 1.5 GB of a 20 s parse of <vector>, cocolog reclaiming nothing (below)
ccl_env_member(Env, N) :- var(Env), !, ccl_set_has('$ccl_envs', N).                  % an unbound env (a rule that passes none): the global one -- NEVER walked, or the walk binds it to an endless list
ccl_env_member([H|T], N) :- !, ( H == N -> true ; ccl_env_member(T, N) ).
ccl_env_member(_, N) :- ccl_set_has('$ccl_envs', N).
%% ---- a SET of names in BUCKETS, a global each: membership without a copy of the set --------------------------------
%% cocolog copies a global at every nb_setval and at a read (as one block since 1.12.1, a ground value's copy shared
%% while it lives), so one list of every name would be copied whole at each add and at the asks after it. A name's
%% bucket is its first and last character and its length modulo 7, a dozen names. THE SET IS THE WHOLE RECORD (0.187):
%% a list of every name stood beside each set until 0.186, for the snapshots, and every name added or taken away
%% copied it whole -- a template's parameters joined the global env and left it at the item's end, each a copy of
%% thousands of names, as each new template's name was a copy of the list of templates. A snapshot is the set's names
%% (ccl_set_list/2: ccl_save_globals, ccl_seed_read/2), a rebuild puts them back (ccl_env_put/1, ccl_templates_put/1),
%% and the names a template head added are logged as they join (ccl_env_log/1, ccl_env_since/2), never found by a
%% comparison with a copy of the env. A bucket that may not exist yet is read with nb_current/2 (0.149). THE
%% CHARACTERS COME FROM THE NAME'S LIST OF CHARACTERS (0.187): atom_chars/2, last/2 and length/2 are a step each, and
%% two calls of sub_atom/5 -- clauses over between/3 since cocolog 2.5.0 -- took 0.68 s where they take 0.39 s for
%% 240,000 keys, the count a read of <thread>'s flattened text asks; the keys are the same. Until 0.184 the last
%% character was asked with its start free, and sub_atom/5 tried every start, 8 us for a name of 17 characters.
ccl_set_bucket(Set, N, K) :- atom_chars(N, Cs), Cs = [F|_], last(Cs, L), length(Cs, Len), M is Len mod 7, atomic_list_concat([Set, F, L, M], K).
ccl_set_has(Set, N) :- atom(N), ccl_set_bucket(Set, N, K), nb_current(K, B), memberchk(N, B).   % a question makes no bucket (1.6.196)
ccl_set_add(Set, N) :- atom(N), ccl_set_bucket(Set, N, K), ( nb_current(K, B) -> true ; ccl_set_new_bucket(Set, K), B = [] ), ( memberchk(N, B) -> true ; nb_setval(K, [N|B]) ).
ccl_set_del(Set, N) :- atom(N), ccl_set_bucket(Set, N, K), ( nb_current(K, B) -> ccl_delete_one(B, N, B1), nb_setval(K, B1) ; true ).
ccl_set_new_bucket(Set, K) :- nb_setval(K, []), atom_concat(Set, ':keys', KK), ( nb_current(KK, _) -> true ; ccl_log_open(KK) ), ccl_log_add(KK, K).   % a bucket once made stays (a bare nb_current/2, NOT ccl_global/3: that one runs ccl_ensure_globals first, which is where these sets are first filled -- an endless re-entry that took the machine down)
ccl_set_adds(_, []).
ccl_set_adds(Set, [N|Ns]) :- ( atom(N) -> ccl_set_add(Set, N) ; true ), ccl_set_adds(Set, Ns).
ccl_set_dels(_, []).
ccl_set_dels(Set, [N|Ns]) :- ( atom(N) -> ccl_set_del(Set, N) ; true ), ccl_set_dels(Set, Ns).
ccl_set_clear(Set) :- ccl_set_keys(Set, Ks), ccl_set_clear_(Ks).
ccl_set_keys(Set, Ks) :- atom_concat(Set, ':keys', KK), ( nb_current(KK, _) -> ccl_log_back(KK, Ks) ; Ks = [] ).   % the buckets, the newest first, a key an entry (1.6.196): the list of them was copied at each new one
ccl_set_clear_([]).
ccl_set_clear_([K|Ks]) :- nb_setval(K, []), ccl_set_clear_(Ks).
ccl_set_rebuild(Set, Ns) :- ccl_set_clear(Set), ccl_set_adds(Set, Ns).
%% a name added where it was not there: the add that succeeds only for a new name
ccl_set_add_new(Set, N) :- atom(N), ccl_set_bucket(Set, N, K), ( nb_current(K, B) -> \+ memberchk(N, B) ; ccl_set_new_bucket(Set, K), B = [] ), nb_setval(K, [N|B]).
%% every name of the set, bucket after bucket (a snapshot: ccl_save_globals, ccl_seed_read/2)
ccl_set_list(Set, Ns) :- ccl_set_keys(Set, Ks), ccl_set_list_(Ks, Ns).
ccl_set_list_([], []).
ccl_set_list_([K|Ks], Ns) :- nb_getval(K, B), append(B, Ns1, Ns), ccl_set_list_(Ks, Ns1).
%% the global env replaced whole (a file's start, a restore): the set rebuilt from it
ccl_env_put(Env) :- ccl_set_rebuild('$ccl_envs', Env).
ccl_env_names(Ns) :- ccl_ensure_globals, ccl_set_list('$ccl_envs', Ns).
ccl_templates_put(Ts) :- ccl_set_rebuild('$ccl_tmpls', Ts).
ccl_fn_templates_put(Ts) :- ccl_set_rebuild('$ccl_ftmpls', Ts).
%% THE NAMES NEW TO THE ENV, LOGGED (0.187): each with the count of names logged before it, the newest first. A template
%% head's parameters leave the env at its item's end -- those that were not in it before the head (ccl_tparams_enter/3)
%% -- and a template template parameter's own list's names at the list's end (ccl_tt_inner/4); the mark taken before
%% the head is the count, a value the parse's backtracking keeps, and the names logged after it are the head's. The log
%% starts afresh at every item of the item loop (ccl_externals/4), where no head is being read.
ccl_env_log([]) :- !.
ccl_env_log(Ns) :- ( nb_current('$ccl_envlog_n', C0) -> true ; C0 = 0 ), ( nb_current('$ccl_envlog', L0) -> true ; L0 = [] ),
    ccl_env_log_(Ns, C0, C, L0, L), nb_setval('$ccl_envlog_n', C), nb_setval('$ccl_envlog', L).
ccl_env_log_([], C, C, L, L).
ccl_env_log_([N|Ns], C0, C, L0, L) :- C1 is C0 + 1, ccl_env_log_(Ns, C1, C, [C1-N|L0], L).
ccl_env_mark(K) :- ( nb_current('$ccl_envlog_n', K) -> true ; K = 0 ).
ccl_env_since(K0, Ns) :- ( nb_current('$ccl_envlog', L) -> true ; L = [] ), ccl_env_since_(L, K0, Ns).
ccl_env_since_([C-N|L], K0, [N|Ns]) :- C > K0, !, ccl_env_since_(L, K0, Ns).
ccl_env_since_(_, _, []).

%% token helpers, usable as nonterminals. Each consumption notes the farthest
%% line reached, so a failure can say where the grammar gave up, not only
%% where the failed item began.
ccl_kw(K) --> [tok(kw, K, L)], { ccl_far(L) }.
ccl_p(P)  --> [tok(p, P, L)], { ccl_far(L) }.
ccl_id(N) --> [tok(id, N, L)], { ccl_far(L) }.
ccl_line(L, S, S) :- S = [tok(_, _, L)|_].
ccl_peek(K, V, S, S) :- S = [tok(K, V, _)|_].
ccl_far(L) :- nb_getval('$ccl_far', F), ( L =:= F -> true ; F >> 26 =:= L >> 26 -> ( L > F -> nb_setval('$ccl_far', L) ; true ) ; ccl_line_before(F, L) -> nb_setval('$ccl_far', L) ; true ).   % two files' lines by the text's order (1.6.199): a piece's numbers are past every one of its includer's, and the parse goes back over both (1.6.196)
ccl_farthest(L) :- nb_getval('$ccl_far', L).

%% THE ITEM LOOP, EACH ITEM IN A SCOPE THAT BACKTRACKS: cocolog reclaims the heap on backtracking only (no
%% collector), so a header's parse kept every item's intermediates until the run ended -- 700 MB for <vector>'s 442
%% items, and growing with the header. Each item is read inside \+ \+, which throws its garbage away; the item and
%% the count of tokens it TOOK survive through a global (one copy into the store, one out), and the position after
%% the item is the input walked that many tokens on. The tables, the env, the templates, the farthest line are
%% globals and survive the scope; the threaded env starts every item after the first as the marker genv, since the
%% global env has every name synced by then.
%% THE COUNT IS THE ITEM'S OWN (0.184): the tokens it took are walked from where it began to where its parse left
%% off (ccl_item_length/3). Until 0.183 the loop took the length of what was LEFT after each item, and of the whole
%% input at each body's start, a walk of the rest of the file each: <thread>'s flattened text (libc++ 21, 50,720
%% lines) read 7,523 items at every depth in 1,223 bodies, and its 8,746 walks spent 41 s of the read's 71 s.
%% THE ITEMS A MACRO PUTS AT FILE SCOPE (0.261; CCLLIB.md's phase 0.3): what the item's read gave to ccl_hoist/1 -- a type
%% macro's instance, read in a function's body or a member's type -- stands before the item, in order (ccl_hoist_close/3);
%% each item of each loop takes its own, and an outer item's are kept while a C text's items are read
ccl_externals(Env, Items, S0, S) :-
    (   S0 = [tok(pp, T, _)|S1], ccl_line_marker(T) -> ccl_externals(Env, Items, S1, S)   % clang -E's `# 93 "file"', dropped
    ;   S0 = [tok(pragma, D, PgL)|S1], D = dst(_) -> ccl_pa_ended(D, PgL), nb_setval('$ccl_dst', D), ccl_externals(Env, Items, S1, S)   % the pragmas that the items after it take (1.6.196, ccl_dst_pass/3)
    ;   ccl_hoist_open(H0),
        (   nb_setval('$ccl_vec', none), nb_setval('$ccl_as', []), nb_setval('$ccl_mode', none), ccl_layout_clear, nb_setval('$ccl_envlog', []), ccl_rc_parse(S0, \+ \+ ( ccl_item_line_at(S0), ccl_notes_mark(NM0), phrase(ccl_external(Env, Env1, I), S0, S2), ccl_cdep_filter(S0, NM0), ccl_env_sync(Env, Env1), ccl_item_length(S0, S2, N), nb_setval('$ccl_item', item(I, N)), ccl_uses_keep ))
        ->  nb_getval('$ccl_item', item(I0, N)), nb_setval('$ccl_item', none), ccl_hoist_close(H0, I0, I), ccl_skip(N, S0, S1),
            ccl_externals(genv, More, S1, S), ccl_splice(I, More, Items)
        ;   nb_setval('$ccl_hoist', H0), ( S0 \== [], ccl_rc_on, ccl_rc_item_stop(S0, S1) -> ccl_externals(Env, Items, S1, S) ; Items = [], S = S0 ) ) ).   % the read goes on after an error, as clang's parser does (1.6.196, library(ccl_recover))
%% a file-scope item's calls are noted at its first line, the line at which the desugaring walks it (1.6.74, cpp_at_line/2): a
%% global's initializer over two lines noted its call at the call's line, which no walk named, and called the later overload
ccl_item_line_at(S0) :- ( S0 = [tok(_, _, L)|_], integer(L) -> b_setval('$ccl_stmt_line', L), b_setval('$ccl_top_line', L) ; true ), nb_setval('$ccl_init_leaves', []).   % and the item's, a block's fold's (1.6.184, ccl_block_folds/2)
ccl_hoist_open(H0) :- ( nb_current('$ccl_hoist', H0) -> true ; H0 = [] ), nb_setval('$ccl_hoist', []).
ccl_hoist_close(H0, I0, I) :- nb_getval('$ccl_hoist', H), nb_setval('$ccl_hoist', H0), ( H == [] -> I = I0 ; reverse(H, Hs), ( I0 = '$splice'(Is0) -> append(Hs, Is0, Is) ; append(Hs, [I0], Is) ), I = '$splice'(Is) ).
%% a macro's items for file scope, before the item that the reader reads now (the newest last)
ccl_hoist(Items) :- ( nb_current('$ccl_hoist', H0) -> true ; H0 = [] ), reverse(Items, R), append(R, H0, H), nb_setval('$ccl_hoist', H).
%% one #include read: its node, and what it brings into scope
ccl_include_item(L, Spec, Env0, Env, include(L, Spec, R)) :-
    nb_setval('$ccl_inc_line', L),                                                % the line of a macro file's refusal at its load (1.6.130)
    G = ( ccl_include(Spec, R), ccl_include_typedefs(R, Env0, Env), ccl_include_macros(R), ccl_include_scope(R), ccl_include_constants(Spec, R) ),   % a program's own header's named constants (0.195)
    ( ccl_inc_cfg_at(L, Cfg) -> ccl_cfg_inner(Cfg), pp_with_cfg(Cfg, G), ccl_note_path_cfg(R, Cfg) ; call(G) ),   % under the configuration at the #include (0.239)
    ( R == missing, ccl_global('$ccl_reading', Rd, []), Rd == [] -> ccl_note_top_missing(L, Spec) ; true ).
%% THE PROGRAM'S FILE'S FIRST #include THAT FINDS NO FILE, kept for a read that stops after it (1.6.186, dr_read_missing/1): clang's
%% preprocessor stops at the directive, before the parser meets a later fault; the read's error was said in its place
ccl_note_top_missing(L, Spec) :- ( nb_current('$ccl_top_missing', m(L0, _)), L0 =< L -> true ; nb_setval('$ccl_top_missing', m(L, Spec)) ).
%% THE PROGRAM'S OWN HEADER AS THE FILE'S TEXT (1.6.196; the preprocessor's pp_stream_include/5): the entry's tokens are read where
%% the #include stands, in the file's scope, with the header's name the file's for the words and the places, into a unit of the
%% header's own items, as a header's read gives them -- its folds and its expansions its own. An inclusion that the run took nothing
%% of, its guard or `#pragma once' in force, is a unit of nothing
ccl_stream_item(L, Spec, E, P, include(L, Spec, R)) :- nb_setval('$ccl_inc_line', L), ccl_stream_toks(E, _, Ts),
    ( nb_current('$ccl_sorder', So) -> true ; So = [] ), nb_setval('$ccl_sorder', [E|So]),   % for the store's rows (ccl_kb_store_items/7)
    ( nb_current('$ccl_text_paths', TPs) -> true ; TPs = [] ), ( memberchk(P, TPs) -> true ; nb_setval('$ccl_text_paths', [P|TPs]) ),   % for C++'s one list of items (cpp_text_units/2)
    ccl_stream_unit(E, P, Ts, U, Info), ccl_partial(U, Info, Unit), ( ccl_lang(cpp) -> How = raw ; How = preprocessed ), R = file(P, How, Unit),   % `raw' the program's own to C++'s desugaring, which takes a `preprocessed' unit for a library's (0.268)
    ( Info == whole -> true ; ccl_global('$ccl_placed', C0, 0), C is C0 + 1, nb_setval('$ccl_placed', C) ).
ccl_stream_toks(E, K, Ts) :- atom_concat('$pp_stoks:', E, K), nb_getval(K, Ts).
ccl_stream_unit(E, P, Ts, unit(Items), Info) :-
    nb_getval('$ccl_file', F0), nb_getval('$ccl_far', Far0), nb_getval('$ccl_expansions', Ex0), ( nb_current('$ccl_sent', E0) -> true ; E0 = 0 ),
    nb_setval('$ccl_file', P), nb_setval('$ccl_far', 0), nb_setval('$ccl_expansions', []), nb_setval('$ccl_sent', E), ccl_reading_push(P),
    ccl_ctext_now(Q0), ccl_cdep_scan(Ts), phrase(ccl_externals(genv, Is0), Ts, Rest), ccl_unhole_items(Q0, Is0, Is1), ccl_rest_info(Rest, Info0), ccl_plain_lines(Info0, Info), ccl_expansions_tail(Is1, Items),   % its notes of a constant that the read folds are the text's, each with its file (1.6.196): a header's stood at its own unit's end, which no road says
    nb_setval('$ccl_file', F0), nb_setval('$ccl_far', Far0), nb_setval('$ccl_expansions', Ex0), nb_setval('$ccl_sent', E0), ccl_reading_pop(P).
%% the read of a header of the program's own took its run's configuration at an #include of it (0.298, ccl_inc_cfg_at/2),
%% one other than the header's own: the store, which reads such an #include under the header's, keeps no such read
ccl_cfg_inner(Cfg) :- ( ccl_global('$ccl_reading', [_|_], []), ( nb_current('$pp_ftm', C0) -> true ; C0 = [] ), C0 \== Cfg -> nb_setval('$ccl_cfg_inner', yes) ; true ).
ccl_skip(0, S, S) :- !.
ccl_skip(N, [_|T], S) :- N1 is N - 1, ccl_skip(N1, T, S).
%% the tokens an item took: its input walked to the tail its parse left, found by `==' -- the same cell at once, and
%% no tail of the input equal to a longer one -- or, where the parse hands back a tail of its own making, which no
%% walk meets, the difference of the two lengths
ccl_item_length(S0, S2, N) :- ( ccl_item_walk(S0, S2, 0, N0) -> N = N0 ; length(S0, L0), length(S2, L2), N is L0 - L2 ).
ccl_item_walk(S, S2, N0, N) :- S == S2, !, N = N0.
ccl_item_walk([_|T], S2, N0, N) :- N1 is N0 + 1, ccl_item_walk(T, S2, N1, N).
ccl_line_marker(T) :- sub_atom(T, 0, 2, _, '# '), sub_atom(T, 2, 1, _, D), atom_codes(D, [C]), C >= 0'0, C =< 0'9.

%% an #include is resolved and READ as the file is parsed (library(ccl_include)),
%% so its typedef names are known to the rest of this file
ccl_external(Env, Env, gnu_asm_file(L, T)) --> ccl_line(L), ccl_asm_word, ccl_p('('), ccl_asm_text(T), ccl_p(')'), ccl_p(';'), !.   % GNU's file-scope asm (0.215), before C++'s leading attributes take it
ccl_external(Env0, Env, I) --> ccl_cpp, ccl_not_alignas, { ( ccl_hidden_lead -> true ; nb_setval('$ccl_hidden', no) ) }, ccl_gnu_attr, !, { ( ccl_hidden_now -> nb_setval('$ccl_hidden_lead', yes) ; true ), ccl_run_notes_saved(R), b_setval('$ccl_run_lead', R) }, ccl_external(Env0, Env, I), { nb_setval('$ccl_hidden_lead', no), b_setval('$ccl_run_lead', none) }.   % [[noreturn]] before an item, dropped -- the hidden mark it may set carried into the item (`_LIBCPP_HIDE_FROM_ABI void C<T>::f()' after a template head, 0.113)
%% ---- C++20 MODULES (0.108) ------------------------------------------------------------------------------------
%% `export module m;' names the unit's module (and records where it was read, for an importer later in the same run);
%% `module;' and `module :private;' are nothing; `export' before an item or a braced group is the item(s); `import
%% <h>;' and `import "h";' are the includes they amount to; `import m;' reads m's interface unit -- met earlier in the
%% run, else `m.cppm' (.ccm, .cxxm, .ixx, .mpp) beside the importer or on the path -- its classes and templates as a
%% header's are (emitted linkonce), its functions and objects spliced in as linkonce definitions, so an importer
%% builds alone or linked beside the interface's own object; `import std;' is the standard headers a program uses most.
ccl_external(Env, Env, '$splice'([])) --> ccl_cpp, ccl_id(module), ccl_p(';'), !.
ccl_external(Env, Env, '$splice'([])) --> ccl_cpp, ccl_id(module), ccl_p(':'), ccl_id(private), ccl_p(';'), !.
ccl_external(Env, Env, '$splice'([])) --> ccl_cpp, ccl_opt_export, ccl_id(module), ccl_module_name(N), ccl_p(';'), !, { ccl_note_module(N) }.
ccl_external(Env0, Env, I) --> ccl_cpp, ccl_line(L), ccl_opt_export, ccl_id(import), ccl_import_target(T), ccl_p(';'), !, { ccl_import(L, T, Env0, Env, I) }.
ccl_external(Env0, Env, '$splice'(Is)) --> ccl_cpp, ccl_id(export), ccl_p('{'), !, ccl_export_items(Env0, Env, Is), ccl_p('}'), { forall(member(I, Is), ccl_note_export(I)) }.
ccl_external(Env0, Env, I) --> ccl_cpp, ccl_id(export), !, ccl_external(Env0, Env, I), { ccl_note_export(I) }.
ccl_external(Env, Env, static_assert(L, E, M)) --> ccl_c_or_cpp, ccl_line(L), ccl_word(static_assert), !, ccl_static_assert(L, E, M).   % C++11's and C23's: static_assert(e, "msg"), the message optional
ccl_external(Env, Env, static_assert(L, E, M)) --> ccl_line(L), ccl_kw('_Static_assert'), !, ccl_static_assert(L, E, M).                    % C11's spelling
ccl_external(Env, Env, I) --> [tok(pp, Text, L), tok(pragma, own(E, P), _)], { ccl_include_spec(Text, Spec) }, !, { ccl_stream_item(L, Spec, E, P, I) }.   % the program's own header, whose tokens the file's run made (1.6.196)
ccl_external(Env0, Env, I) --> [tok(pp, Text, L)], { ccl_include_spec(Text, Spec) }, !,
    { ccl_include_item(L, Spec, Env0, Env1, I1),
      (   I1 = include(_, _, macros(Path, _)), atom_concat(Path, '.h', H0), exists_file(H0), ccl_abs_file(H0, H)   % A MACRO FILE'S C HEADER (0.274): `NAME.pl.h' beside `NAME.pl' is included with it -- the declarations that the macro file's C text calls, so that a program includes the macro file alone (<vector.pl> brings <stdlib.h>'s realloc and free)
      ->  ccl_include_item(L, local(H), Env1, Env, I0), I = '$splice'([I0, I1])
      ;   Env = Env1, I = I1 ) }.
%% name { members }  at file scope is  typedef struct name { members } name;  (owner's rule)
ccl_external(Env0, [N|Env0], T) --> ccl_line(L), ccl_id(N), ccl_peek(p, '{'), !, { ccl_own_not(N) },
    ccl_p('{'), ccl_members(Env0, Ms), ccl_p('}'), ( ccl_p(';'), ! ; [] ),
    { T = typedef(L, [var(N, base([], [struct(N, Ms)]), none)]), ccl_note_item(T) }.
%% name := expr;  declares name with the type inferred from expr (a cocolog operator, on the C surface)
ccl_external(Env, Env, '$splice'(Ds)) --> ccl_line(L), ccl_p('{'), ccl_pattern(P), ccl_p('}'), ccl_p(':='), !, ccl_expr(E), ccl_p(';'), { ccl_destructure(L, P, E, Ds) }.
ccl_external(Env, Env, D) --> ccl_line(L), ccl_id(N), ccl_p(':='), !, { ccl_own_not(N) }, ccl_expr(E), ccl_tie_name(Y), ccl_p(';'), { ccl_infer_decl(L, N, E, Y, D), ccl_note_item(D) }.
%% a macro call at file scope: name(args) with an optional `;', its result an item (or items)
ccl_external(Env, Env, Item) --> ccl_id(N), ccl_peek(p, '('), { ccl_macro_name(N) }, ccl_macro_args(N, 0, As), { length(As, K), ccl_is_macro(N, K) }, !,
    ( ccl_p(';'), ! ; [] ), { ccl_expand_macro(N, As, Item) }.
ccl_external(Env, Env, cocolog(L, Text)) --> [tok(cocolog, Text, L)], !, { ccl_cocolog_block(L, Text) }.   % its predicates are macros from here
ccl_external(Env, Env, directive(L, Text)) --> [tok(pp, Text, L)], !.
ccl_external(Env, Env, empty) --> ccl_p(';'), !.
ccl_external(Env, Env, static_assert(L, E, Msg)) --> ccl_line(L), ccl_kw('_Static_assert'), !, ccl_p('('), ccl_cond_expr(E), ( ccl_p(','), ccl_primary(Msg), ! ; { Msg = none } ), ccl_p(')'), ccl_p(';').
%% C++ items: a namespace (its items inside), using, extern "C", a template
%% (its type parameters are type names inside it), `auto' by inference, a
%% constructor or destructor defined out of its class, static_assert
ccl_external(Env, Env, using(L, namespace_alias(N, Q))) --> ccl_cpp, ccl_line(L), ccl_kw(namespace), ccl_id(N), ccl_p('='), !, { ccl_own_not(N) }, ccl_comma_here(S0), ccl_qname(Env, type, Q), ccl_p(';'), { ccl_cdep_ns(Q, S0) }.   % A NAMESPACE ALIAS, `namespace views = ranges::views;' ([namespace.alias]; 0.109): namespaces flatten here, so it names nothing new and is an item that does nothing, as `using' is -- the last item of <ranges>
ccl_external(Env, Env, namespace(L, N1, Items)) --> ccl_cpp, ccl_line(L), ( ccl_kw(inline), { Inl = yes } ; { Inl = no } ), ccl_kw(namespace), !, { ccl_dep_mark(VG0) }, ccl_attrs, ( ccl_id(N), !, { ccl_own_not(N) } ; { N = anon } ),
    { ( Inl == yes, N \== anon -> N1 = inline(N) ; N1 = N ) },                          % AN INLINE NAMESPACE IS MARKED (0.100): its name stays in the mangler's path (`std::__1') and is skipped where the innermost NAMED namespace keys a colliding name (libc++'s `ranges::__cpo::iter_move' is `ranges.iter_move')
    ccl_ns_segs(Segs), ccl_attrs, { ccl_vis_split(VG0, [], VA), ccl_vis_in(VA, VS) }, ccl_p('{'), { ( Inl == yes, atom(N) -> ( nb_current('$ccl_inl_ns', IN0) -> true ; IN0 = [] ), nb_setval('$ccl_inl_ns', [N|IN0]) ; true ), ccl_ns_body_in(D0), ccl_ns_path_in([N|Segs], P0), ( nb_current('$ccl_ue_file', U0) -> true ; U0 = [] ) }, ccl_externals(Env, Items0), ccl_p('}'), { ccl_vis_out(VS), ( ( N1 == anon ; N1 = inline(_) ) -> true ; nb_setval('$ccl_ue_file', U0) ), b_setval('$ccl_ns_depth', D0), b_setval('$ccl_ns_path', P0), ccl_ns_nest(Segs, L, Items0, Items) }.   % the depth of the namespaces' bodies, for the program's names (1.6.73, ccl_prog_note/1)
ccl_external(Env, Env, using(L, enum(Q))) --> ccl_cpp, ccl_line(L), ccl_kw(using), ccl_kw(enum), !, ccl_qname(Env, type, Q), ccl_p(';'), { ccl_ue_note(file, enum(Q)) }.      % C++20: using enum E
ccl_external(Env, Env, using(L, namespace(Q))) --> ccl_cpp, ccl_line(L), ccl_kw(using), ccl_kw(namespace), !, ccl_comma_here(S0), ccl_qname(Env, type, Q), ccl_p(';'), { ccl_prog_using_seen, ccl_cdep_ns(Q, S0) }.
ccl_external(Env0, [T|Env0], typedef(L, [var(T, Type, none)])) --> ccl_cpp, ccl_line(L), ccl_kw(using), ccl_id(T), ccl_attrs, ccl_p('='), !, { ccl_own_not(T) }, ccl_alias_rhs(Env0, Type0),
    { ccl_abom_alias(T), ccl_vec_take(Type0, Type1), ccl_talign_take(Type1, Type), ccl_add_env(T), ccl_note_item(typedef(L, [var(T, Type, none)])) }.
ccl_external(Env, Env, using(L, name(Q))) --> ccl_cpp, ccl_line(L), ccl_kw(using), !, ccl_qname(Env, type, Q), ccl_p(';'), { ccl_prog_using_seen, ccl_ue_note(file, name(Q)) }.
%% `extern "C"' gives its block C LINKAGE: the item keeps the block, and nothing inside it is mangled.
%% `extern "C++"' NAMES THE DEFAULT, so its block is TRANSPARENT -- the items are spliced where it stood and
%% keep the namespace they are written in. Read as a C block (both spellings were one item), libc++'s
%% <math.h>, which wraps `namespace std' in one, put a namespace under the C marker: the flattened header's
%% AST could not be written at all, and every name inside such a block was a C name.
ccl_external(Env, Env, I) --> ccl_cpp, ccl_kw(extern), [tok(str, [67, 43, 43], _)], !, ccl_linkage_block(Env, Is), { ccl_spliced(Is, I) }.
ccl_external(Env, Env, extern_c(L, Items)) --> ccl_cpp, ccl_line(L), ccl_kw(extern), [tok(str, [67], _)], !, ccl_linkage_block(Env, Items).
%% explicit instantiations: `extern template void X<char>::f(int);' (a declaration), `template class X<char>;' (a definition)
ccl_external(Env, Env, extern_template(L, Item)) --> ccl_cpp, ccl_line(L), ccl_kw(extern), ccl_kw(template), !, ccl_external(Env, _, Item).
ccl_external(Env, Env, explicit_instantiation(L, Item)) --> ccl_cpp, ccl_line(L), ccl_kw(template), ccl_peek(K, V), { \+ ( K == p, V == '<' ) }, !, ccl_external(Env, _, Item).
ccl_external(Env0, Env0, template(L, PsF, ItemF)) --> ccl_cpp, ccl_line(L), ccl_kw(template), !, { ccl_env_mark(G0) }, ccl_tparams(Env0, Ps0, Env1),
    ( ccl_kw(requires), ccl_constraint(R), { ccl_add_requires(Ps0, R, Ps) } ; { Ps = Ps0 } ),        % C++20: a requires-clause on the head, kept with the parameters (conjoined with a constrained parameter's)
    { ccl_tparams_enter(G0, Ps0, New), ccl_use_tmpl(UQ) }, ccl_vartmpl_ahead, ( ccl_external(Env1, _, Item), !, { ccl_tparams_leave(New), b_setval('$ccl_use_tmplf', t(UQ)) } ; { ccl_tparams_leave(New), fail } ),   % a template's body notes a call of literal arguments alone: its dependent names are looked up where it is made (1.6.70, ccl_use_tmpl/1)
    { ccl_template_name(Item, N), ccl_note_template(N), ccl_take_treq(Item, Ps, ItemF, PsF) }.
ccl_external(Env, Env, concept(L, N, E)) --> ccl_cpp, ccl_line(L), ccl_kw(concept), !, ccl_id(N), { ccl_own_not(N), ccl_note_template(N) }, ccl_p('='), ccl_cond_expr(E), ccl_p(';').   % C++20: concept N = constraint
ccl_external(Env, Env, D) --> ccl_c_or_cpp, ccl_line(L), ccl_kw(auto), ccl_id(N), ccl_p('='), ccl_assign_expr(E), { ccl_auto_decl(L, N, E, none, D1) }, ccl_auto_more(L, D1, D), ccl_p(';'), !.   % C23: auto deduces, where C17 had a storage class
ccl_external(Env, Env, D) --> ccl_line(L), ccl_id('__auto_type'), ccl_id(N), ccl_p('='), ccl_assign_expr(E), { ccl_auto_decl(L, N, E, none, D) }, ccl_p(';'), !.   % ... and at file scope (1.6.80)
%% C++17: a deduction guide, `Guard(Args...) -> Guard<Ts...>;' (nothing to lower: the reader reads it, the desugaring passes it over)
ccl_external(Env, Env, deduction_guide(L, N, Ps, T)) --> ccl_cpp, ccl_line(L), ccl_member_prefix(_), ccl_id(N), { ccl_known_template(N) }, ccl_p('('), ccl_params(Env, Ps, _), ccl_p(')'), ccl_p('->'), !,
    ccl_type_name(Env, T), ccl_p(';').
%% a constructor or destructor defined out of its class: C::C(...), X<T>::X(...), X<T>::~X(); and a conversion function
%% defined out of its class (ccl_qdef//7). THE NAME IS READ ONCE (0.187): the three were three clauses that each read the
%% words before it and the qualified name again, and so did every declaration the three did not take on its way to the
%% general clause below -- a class template-id with its arguments read three times over. The name is read here, the
%% kind its shape and the tokens after it decide (ccl_qdef_kind//2, tried in the clauses' order), and the clause commits
%% where each of the three did.
%% ... A CLASS NAMED THROUGH A TYPEDEF OR AN ALIAS IN SUCH A NAME (1.6.196; [class.name]/5, [basic.lookup.qual]): `int TD_t::t() { ... }' over
%% `typedef struct TD { int t(); } TD_t;', `int TD_t::s = 7;' and `U::TD() { }' over `using U = TD;' are TD's: the head's name before a `::' is written
%% as the class's own. They were `not lowered yet: member_of_class(...)', and the last could not be read
ccl_external(Env0, Env, Item) --> ccl_cpp, { ccl_prog_text }, ccl_alias_head, !, ccl_external(Env0, Env, Item).
ccl_external(Env, Env, Item) --> ccl_cpp, ccl_line(L), ccl_member_prefix(Qs0), { ccl_prefix_quals(Qs0, Qs2) }, ccl_qname(Env, type, Q), ccl_qdef_kind(Q, K), !,
    ccl_qdef(K, Env, L, Qs0, Qs2, Q, Item).
ccl_external(Env, Env, static_assert(L, E, Msg)) --> ccl_cpp, ccl_line(L), ccl_kw(static_assert), !, ccl_p('('), ccl_cond_expr(E), ( ccl_p(','), ccl_primary(Msg), ! ; { Msg = none } ), ccl_p(')'), ccl_p(';').
ccl_external(Env0, Env, Item) --> ccl_line(L), { ( ccl_hidden_lead -> nb_setval('$ccl_hidden_lead', no) ; nb_setval('$ccl_hidden', no) ), b_setval('$ccl_gnu_inline', no) }, ccl_decl_specs(Env0, file, Sto0, Base), { ccl_intlink_sto(Sto0, Sto) }, ccl_external_rest(Env0, Env, L, Sto, Base, Item0), { ccl_gnu_inline_item(Base, Item0, Item1), ccl_ovl_item(Item1, Item) }.
%% CLANG'S `overloadable' IN C (1.6.196; clang's Attributes in Clang: "allows functions to be overloaded in C"): a declaration that has
%% it is a function of its own whose name in the unit is its symbol, the Itanium name of the function by its parameters, `_Z1fi',
%% with gattr(ovl(Name, Line)) on its result; a call by the name written chooses one (ccl_ovl_pick/3). Two such functions were
%% `conflicting types for 'f''
ccl_ovl_item(declaration(L, S, B, Ds0), declaration(L, S, B, Ds)) :- ccl_lang(c), ccl_ovl_any(Ds0), !, ccl_ovl_decls(Ds0, S, L, Ds).
ccl_ovl_item(function(L, S, Ret0, N0, Ps, V, B), function(L, S, Ret, N, Ps, V, B)) :- ccl_lang(c), atom(N0), ccl_gattr_of(Ret0, overloadable), !, ccl_ovl_name(N0, S, Ps, V, N), ccl_add_gattr(ovl(N0, L), Ret0, Ret), ccl_ovl_note(N0, N, fn(Ret, Ps, V)).
ccl_ovl_item(I, I2) :- ccl_lang(c), nb_current('$ccl_ovl', Os), Os = [_|_], ccl_prog_text, ( I = declaration(L, S, _, Ds), member(var(N, fn(_, Ps, V), _), Ds) ; I = function(L, S, _, N, Ps, V, _) ), atom(N), memberchk(o(N, _, _), Os),
    ccl_ovl_name(N, S, Ps, V, N1), memberchk(o(N, N1, fn(R, _, _)), Os), !, ccl_gattr_of(R, ovl(_, PL)), atomic_list_concat(['redeclaration of \'', N, '\' must have the \'overloadable\' attribute'], W), ccl_say_note(L, W, error, [n(PL, 'previous overload of function is here')]), ccl_ovl_marked(I, I1), ccl_ovl_item(I1, I2).
ccl_ovl_item(I, I).
ccl_ovl_marked(function(L, S, R0, N, Ps, V, B), function(L, S, R, N, Ps, V, B)) :- ccl_add_gattr(overloadable, R0, R).
ccl_ovl_marked(declaration(L, S, B, Ds0), declaration(L, S, B, Ds)) :- findall(D, ( member(D0, Ds0), ( D0 = var(N, fn(R0, Ps, V), I) -> ccl_add_gattr(overloadable, R0, R), D = var(N, fn(R, Ps, V), I) ; D = D0 ) ), Ds).
ccl_ovl_any(Ds) :- member(var(N, fn(R, _, _), _), Ds), atom(N), ccl_gattr_of(R, overloadable), !.
ccl_ovl_decls([], _, _, []).
ccl_ovl_decls([D0|Ds0], S, L, [D|Ds]) :- ( D0 = var(N0, fn(R0, Ps, V), I), atom(N0), ccl_gattr_of(R0, overloadable) -> ccl_ovl_name(N0, S, Ps, V, N), ccl_add_gattr(ovl(N0, L), R0, R), ccl_ovl_note(N0, N, fn(R, Ps, V)), D = var(N, fn(R, Ps, V), I) ; D = D0 ), ccl_ovl_decls(Ds0, S, L, Ds).
ccl_ovl_name(N0, S, Ps, V, N) :- ensure_loaded(library(ccl_cpp)), ( ccl_ovl_variadic(V) -> V1 = true ; V1 = false ), ccl_ovl_params(Ps, Ts0), ccl_ovl_ctypes(Ts0, Ts), findall(param(T, anon), member(T, Ts), Ps1),
    catch(cpp_program_ita([], N0, Ps1, V1, N1), _, fail), !, ( S == static, sub_atom(N1, 0, 2, _, '_Z') -> sub_atom(N1, 2, _, 0, R), atom_concat('_ZL', R, N) ; N = N1 ).
ccl_ovl_name(N, _, _, _, _) :- ccl_refuse(['an overloadable function of these parameters, \'', N, '\'']).
%% ... noted for the unit, '$ccl_ovl', a list of o(Name, Symbol, Type), and with the read's notes, which a kept read holds and the
%% lowering takes (ccl_ir_units/2)
ccl_ovl_note(F, N, T) :- ( nb_current('$ccl_ovl', Os) -> true ; Os = [] ), findall(o(G, M, U), ( member(o(G, M, U), Os), M \== N ), Os1), nb_setval('$ccl_ovl', [o(F, N, T)|Os1]), ccl_gnu_note(ovl(F, 0, N, T)).
%% ... the parameters' types for the mangler, each resolved and a record or an enumeration by its tag alone: C's run has no registry
%% of classes, which the mangler's own rules of a record ask
ccl_ovl_ctypes([], []).
ccl_ovl_ctypes([T0|Ts0], [T|Ts]) :- ccl_ovl_ctype(T0, T), ccl_ovl_ctypes(Ts0, Ts).
ccl_ovl_ctype(T0, T) :- ccl_resolve_type(T0, T1), ccl_ovl_ctype_(T1, T).
ccl_ovl_ctype_(ptr(Q, X), ptr(Q, Y)) :- !, ccl_ovl_ctype(X, Y).
ccl_ovl_ctype_(arr(N, X), arr(N, Y)) :- !, ccl_ovl_ctype(X, Y).
ccl_ovl_ctype_(fn(R0, Ps0, V), fn(R, Ps, V)) :- !, ccl_ovl_ctype(R0, R), ccl_ovl_params(Ps0, Ts0), ccl_ovl_ctypes(Ts0, Ts), findall(param(T, anon), member(T, Ts), Ps).
ccl_ovl_ctype_(base(Q, [R]), base(Q, ['$c_tag'(N)])) :- compound(R), R =.. [K, N0, Ms], memberchk(K, [struct, union, enum]), !, ( N0 == anon -> ck_anon_typedef(K, Ms, N) ; N = N0 ).
ccl_ovl_ctype_(T, T).
ccl_ovl_variadic(V) :- ( V == true -> true ; nonvar(V), V = q(W, _), W == true ).
%% GNU'S `extern inline' WITH `gnu_inline' IS NO DEFINITION OF THE FUNCTION (1.6.39; GCC's manual, the gnu_inline attribute,
%% GNU89's `extern inline', which the driver's levels, C99 to C23, take only so): its body is for inlining alone, and clang emits no symbol for it, so that the
%% function's external definition after it is the one that a call calls -- `extern inline __attribute__((gnu_inline)) int
%% k(int x) { return x + 1; }' and `int k(int x) { return x + 2; }' print 3 by clang, and were `redefinition of 'k''. The item
%% is the function's declaration; with no definition after it a call names the external symbol, as clang's call does at -O0
ccl_gnu_inline_item(Base, function(L, extern, Ret, N, Ps, V, Body), declaration(L, extern, Base, [var(N, fn(Ret, Ps, V), none)])) :-
    ccl_lang(c), Body \== none, atom(N), b_getval('$ccl_gnu_inline', yes), nb_current('$ccl_file_sto_words', Ws), memberchk(inline, Ws), !.
ccl_gnu_inline_item(_, I, I) :- I = function(L, extern, _, N, _, _, Body), ccl_lang(c), Body \== none, atom(N), nb_current('$ccl_file_sto_words', Ws),
    memberchk(inline, Ws), !, ccl_here(F, _), ( nb_current('$ccl_ext_inlines', Ns) -> true ; Ns = [] ), nb_setval('$ccl_ext_inlines', [N-F-L|Ns]).   % C99's external inline definition: its note for the walk's words (1.6.41, ccl_redef_name/6)
ccl_gnu_inline_item(_, I0, I) :- ccl_lang(c), b_getval('$ccl_gnu_inline', yes), nb_current('$ccl_gnu_inline_at', at(GL)), ( nb_current('$ccl_file_sto_words', Ws) -> true ; Ws = [] ), \+ memberchk(inline, Ws), ccl_ginl_mark(I0, GL, I), !.   % ... AND ON A FUNCTION THAT IS NOT INLINE IT IS IGNORED (1.6.125; clang's -Wignored-attributes): the result's qualifier gattr(ignored(gnu_inline, Line)), which the lowering says at the attribute's line (ir_attr_ignored/1)
ccl_gnu_inline_item(_, I, I).
%% gnu_inline in a body is no attribute of the body's function (1.6.169): `void k(void) { float * __attribute__((gnu_inline)) v = 0; }'
%% said `'gnu_inline' attribute requires function to be marked 'inline'' of k -- the note as it stood before the body
ccl_gnu_inline_saved(gi(Y, At)) :- ( nb_current('$ccl_gnu_inline', Y) -> true ; Y = no ), ( nb_current('$ccl_gnu_inline_at', At) -> true ; At = none ).
ccl_gnu_inline_put(gi(Y, At)) :- b_setval('$ccl_gnu_inline', Y), b_setval('$ccl_gnu_inline_at', At).
ccl_ginl_mark(function(L, S, Ret0, N, Ps, V, B), GL, function(L, S, Ret, N, Ps, V, B)) :- atom(N), ccl_add_gattr(ignored(gnu_inline, GL), Ret0, Ret).
ccl_ginl_mark(declaration(L, S, Base, [var(N, fn(R0, Ps, V), Init)]), GL, declaration(L, S, Base, [var(N, fn(R, Ps, V), Init)])) :- atom(N), ccl_add_gattr(ignored(gnu_inline, GL), R0, R).
%% A MACRO FILE'S HEADER BY ITS ABSOLUTE PATH (0.290): the macro file's path is as the inclusion path gave it, relative to the
%% working directory where a `-I' is, and a quoted include is looked for from the including file's directory first -- so with
%% `-I inc' and the program in `src/', `inc/NAME.pl.h' was looked for as `src/inc/NAME.pl.h', not found, and left out with no
%% message: the macro file loaded, and each name that its header declares was `undeclared'
ccl_abs_file(F, A) :- ( catch(absolute_file_name(F, A0), _, fail) -> A = A0 ; A = F ).
%% A FREE FUNCTION TEMPLATE'S TRAILING REQUIRES-CLAUSE (C++20, [temp.pre]/9; 0.199) joins its head's, conjoined: `template <class T>
%% int f(T) requires (sizeof(T) > 4)' is no candidate for an int; the definition rule keeps it in its storage slot, treq(R, Sto), and it
%% was read with the qualifiers and dropped, so both of two such overloads held and the first declared won
ccl_take_treq(function(L, treq(R, Sto), Ret, N, Ps, V, B), TPs0, function(L, Sto, Ret, N, Ps, V, B), TPs) :- !, ccl_add_requires(TPs0, R, TPs).
%% ... AND A PROTOTYPE'S (0.205): `template <class T> int f(T) requires (sizeof(T) > 4);' declares the candidate its definition is, and
%% its clause was read with the qualifiers and dropped, so where the definition is no item of the unit (another unit's, an explicit
%% instantiation's) both of two such prototypes held and the first declared won. The declarator's rule notes the clause of the last
%% function declarator it read ('$ccl_ptreq', ccl_fn_quals//2), which is the item's own one
ccl_take_treq(declaration(L, Sto, Base, [var(N, T, none)]), TPs0, declaration(L, Sto, Base, [var(N, T, none)]), TPs) :-
    T = fn(_, _, _), nb_current('$ccl_ptreq', R), R \== none, !, nb_setval('$ccl_ptreq', none), ccl_add_requires(TPs0, R, TPs).
ccl_take_treq(I, TPs, I, TPs).
%% A TEMPLATE'S TRAILING REQUIRES-CLAUSE in the storage slot of the definition that writes it: a free function's, which its
%% head takes (treq(R, Sto), ccl_take_treq/4, 0.199), and a member's defined out of its class (mreq(R, Sto), 0.205), which the
%% desugaring compares with its declaration's in the class (cpp_sto_quals/3, cpp_mdef_match/9): `template <class T> int
%% K<T>::g() requires (sizeof(T) == 1) { ... }' is the body of the declaration `int g() requires (sizeof(T) == 1);' alone.
%% Dropped, the first of two definitions that differ only by their clauses served both declarations
ccl_req_sto(Name, MQs, Sto0, Sto) :- memberchk(requires(R), MQs), nb_getval('$ccl_tmpl_depth', D), D > 0, !,
    ( Name = scoped(_, _) -> Sto = mreq(R, Sto0) ; Sto = treq(R, Sto0) ).
ccl_req_sto(_, _, Sto, Sto).
ccl_qdef_kind(scoped(Path, C), ctor(P, CName)) --> { atom(C), ccl_last(Path, P), ccl_class_base(P, C), ccl_ctor_class(Path, C, CName) }, ccl_p('('), !.
ccl_qdef_kind(Q, dtor(C)) --> { ccl_class_base(Q, C) }, ccl_p('::'), ccl_p('~'), !.
ccl_qdef_kind(scoped(_, operator(conv(T))), conv(T)) --> ccl_p('('), ccl_p(')').
ccl_qdef(ctor(P, CName), Env, L, _, Qs2, scoped(_, C), ctor_def(L, CName, Qs, Ps, Inits, Body)) -->
    ccl_params(Env, Ps, _), ccl_p(')'), ccl_method_quals(Qs1), { ccl_cls_enter(P, O) }, ( ccl_ctor_rest(Env, Ps, Inits, Body), !, { ccl_cls_leave(O) } ; { ccl_cls_leave(O) }, { fail } ),
    { append(Qs2, Qs1, Qs3), ccl_def_pattern(CName, C, P, Qs3, Qs) }.
ccl_qdef(dtor(C), Env, L, _, Qs2, Q, dtor_def(L, CName, Qs, Body)) -->
    ccl_id(C), ccl_p('('), ccl_p(')'), ccl_method_quals(Qs1), { ccl_cls_enter(Q, O) }, ( ccl_dtor_body(Env, Body), !, { ccl_cls_leave(O) } ; { ccl_cls_leave(O) }, { fail } ),
    { ccl_dtor_class(Q, C, CName), append(Qs2, Qs1, Qs3), ccl_last_seg(Q, P), ccl_def_pattern(CName, C, P, Qs3, Qs) }.
%% A CONVERSION FUNCTION DEFINED OUT OF ITS CLASS (reader version 113, 0.117): `S::operator int() const { ... }' and
%% `X<E>::operator valarray<R>() const { ... }'. No result type is written, so the declaration-specifiers took the class's name
%% for one (a function returning `S' named `::operator int') and the template form was a syntax error -- libc++'s <valarray>
%% stopped there (template_without_body(valarray)). The conversion type is the result, as the member form has it
%% (ccl_member_decl), and the item is the function the generic rule would make of `T X<E>::operator T() const { ... }'.
ccl_qdef(conv(T), Env, L, Qs0, _, Name, function(L, Sto1, T, Name, [], false, Body)) -->
    ccl_attrs, ccl_method_quals(MQs0), { ccl_contracts_apart(MQs0, MQs, Cs), ( memberchk(inline, Qs0) -> Sto = inline ; Sto = none ), ccl_sto_quals(Sto, MQs, Sto0), ( ccl_hidden_now -> Sto10 = hidden(Sto0) ; Sto10 = Sto0 ), ccl_req_sto(Name, MQs, Sto10, Sto1), ( memberchk(noexcept, MQs0) -> nb_setval('$ccl_nx', yes) ; true ), ccl_note_nx(Name) },
    { ccl_note_if_template(Name), ccl_note_if_fn_template(Name), ccl_note_tags(T), ccl_declare(Name, fn(T, [], false)) },
    ccl_push_scope, ccl_compound(Env, Body0), ccl_pop_scope, !, { ccl_contract_body(Cs, Name, L, Body0, Body) }.
ccl_opt_export --> ccl_id(export), !.
ccl_opt_export --> [].
ccl_module_name(N) --> ccl_id(A), ccl_module_rest(A, N).
ccl_module_rest(A, N) --> ccl_p('.'), !, ccl_id(B), { atomic_list_concat([A, '.', B], A1) }, ccl_module_rest(A1, N).
ccl_module_rest(A, N) --> ccl_p(':'), !, ccl_id(P), { atomic_list_concat([A, ':', P], N) }.
ccl_module_rest(A, A) --> [].
ccl_import_target(header(local(N))) --> [tok(str, Cs, _)], !, { atom_codes(N, Cs) }.
ccl_import_target(header(system(N))) --> ccl_p('<'), !, ccl_header_parts(Ps), ccl_p('>'), { atomic_list_concat(Ps, N) }.
ccl_import_target(partition(P)) --> ccl_p(':'), !, ccl_id(P).
ccl_import_target(module(N)) --> ccl_module_name(N).
ccl_header_parts([V|Vs]) --> [tok(K, V, _)], { memberchk(K, [id, kw, p]), V \== '>', atom(V) }, !, ccl_header_parts(Vs).
ccl_header_parts([]) --> [].
ccl_export_items(Env0, Env, Is) --> ccl_peek(p, '}'), !, { Env = Env0, Is = [] }.
ccl_export_items(Env0, Env, [I|Is]) --> ccl_external(Env0, Env1, I), ccl_export_items(Env1, Env, Is).
%% WHAT A MODULE EXPORTS (0.110): the names of the items `export' marks, noted under the file being read -- an interface
%% unit that imports another is read inside it, so the current module's name would not say whose export it is
ccl_note_export(I) :- ccl_global('$ccl_file', F, none), findall(N, ccl_item_defines(I, N), Ns),
    ( nb_current('$ccl_exports', E0) -> true ; E0 = [] ), findall(F-N, member(N, Ns), New), append(New, E0, E1), nb_setval('$ccl_exports', E1).
ccl_item_defines(function(_, _, _, N, _, _, _), N) :- atom(N).
ccl_item_defines(declaration(_, _, _, Vs), N) :- member(var(N, _, _), Vs), atom(N).
ccl_item_defines('$splice'(Is), N) :- member(I, Is), ccl_item_defines(I, N).
ccl_item_defines(template(_, _, I), N) :- ccl_item_defines(I, N).
ccl_exported(F, N) :- nb_current('$ccl_exports', E), memberchk(F-N, E).
ccl_note_module(N) :- ccl_global('$ccl_file', F, none), nb_setval('$ccl_cur_module', N),
    ( nb_current('$ccl_modules', M0) -> true ; M0 = [] ), ( F == none -> true ; nb_setval('$ccl_modules', [N-F|M0]) ).
ccl_import(L, header(Spec), Env0, Env, include(L, Spec, R)) :- !, ccl_include(Spec, R), ccl_include_typedefs(R, Env0, Env), ccl_include_macros(R), ccl_include_scope(R).
ccl_import(L, partition(P), Env0, Env, I) :- !, ( nb_current('$ccl_cur_module', M) -> true ; M = '' ), ( sub_atom(M, B, _, _, ':') -> sub_atom(M, 0, B, _, M1) ; M1 = M ),
    atomic_list_concat([M1, ':', P], N), ccl_import(L, module(N), Env0, Env, I).
ccl_import(L, module(N), Env0, Env, '$splice'(Is)) :- memberchk(N, [std, 'std.compat']), !,
    ccl_std_module_headers(Hs), ccl_import_headers(Hs, L, Env0, Env, Is).
ccl_import(L, module(N), Env0, Env, '$splice'([include(L, local(N), R)|Defs])) :-
    ( ccl_module_path(N, Path) -> true ; throw(error(module_not_found(N), here(none, L))) ),
    ccl_include(path(Path), R0), ( R0 = file(P, How, unit(Is0)) -> true ; throw(error(module_not_read(N), here(none, L))) ),
    ccl_module_split(Is0, Keep0, Defs0), ccl_module_hide(N, P, Keep0, Defs0, Keep, Defs), R = file(P, How, unit(Keep)),
    ccl_include_typedefs(R, Env0, Env1), ccl_include_scope(R), ccl_items_note(Defs), ccl_items_typedefs_env(Defs, Env1, Env).
%% A NAME THE MODULE DOES NOT EXPORT IS NOT THE IMPORTER'S ([module.interface]/7, [basic.lookup]; 0.110): its free
%% functions and objects are still emitted -- the exported ones call them -- under a name no program can write,
%% `hidden$mathm', rewritten in the module's own items where they are used (cpp_rename_names keeps a local or a
%% parameter of the name), so `hidden(3)' in the importer is undeclared as C++ has it
ccl_module_hide(M, P, Keep0, Defs0, Keep, Defs) :-
    findall(N-K, ( member(D, Defs0), ccl_item_defines(D, N), \+ ccl_exported(P, N), atomic_list_concat([N, '$', M], K) ), Map0), sort(Map0, Map),
    (   Map == [] -> Keep = Keep0, Defs = Defs0
    ;   cpp_rename_names(Keep0, Map, Keep), findall(D1, ( member(D, Defs0), ccl_hide_def(D, Map, D1) ), Defs) ).
ccl_hide_def(function(L, S, R, N, Ps, V, B), Map, function(L1, S1, R1, K, Ps1, V1, B1)) :- !, ( memberchk(N-K0, Map) -> K = K0 ; K = N ), cpp_rename_names(function(L, S, R, N, Ps, V, B), Map, function(L1, S1, R1, _, Ps1, V1, B1)).
ccl_hide_def(declaration(L, S, T, Vs), Map, declaration(L, S, T, Vs1)) :- !, findall(var(K, VT, I1), ( member(var(N, VT, I), Vs), ( memberchk(N-K0, Map) -> K = K0 ; K = N ), cpp_rename_names(I, Map, I1) ), Vs1).
ccl_hide_def(D, Map, D1) :- cpp_rename_names(D, Map, D1).
ccl_import_headers([], _, Env, Env, []).
ccl_import_headers([H|Hs], L, Env0, Env, [include(L, system(H), R)|Is]) :- ccl_include(system(H), R), ccl_include_typedefs(R, Env0, Env1), ccl_include_macros(R), ccl_include_scope(R), ccl_import_headers(Hs, L, Env1, Env, Is).
ccl_std_module_headers([cstdio, cstdlib, cstring, iostream, string, vector, map, algorithm, memory, utility]).
%% an interface unit's items: its functions and objects are DEFINITIONS the importer emits linkonce; the rest -- the
%% classes, templates, types, the includes of its global module fragment -- stay in the include node, which the
%% desugaring reads as a header the program wrote (its classes emitted linkonce too)
ccl_module_split([], [], []).
ccl_module_split([I|Is], K, D) :- ccl_module_def(I, I1), !, D = [I1|D1], ccl_module_split(Is, K, D1).
ccl_module_split(['$splice'(Js)|Is], K, D) :- !, append(Js, Is, Is1), ccl_module_split(Is1, K, D).
ccl_module_split([I|Is], [I|K], D) :- ccl_module_split(Is, K, D).
ccl_module_def(function(L, Sto, R, N, Ps, V, B), function(L, Sto1, R, N, Ps, V, B)) :- atom(N), B \== none, ( ( Sto == static ; Sto = nxif(_, S0), S0 == static ) -> Sto1 = static ; Sto1 = linkonce ).   % a noexcept condition's storage (0.199) as its own
ccl_module_def(declaration(L, Sto, B, Vs), declaration(L, linkonce, B, Vs)) :- memberchk(Sto, [none]), \+ ( member(var(_, T, _), Vs), T = fn(_, _, _) ), member(var(_, _, Init), Vs), Init \== none.
ccl_items_typedefs_env(Is, Env0, Env) :- ccl_include_typedefs(file(none, raw, unit(Is)), Env0, Env).
%% C++17's NESTED NAMESPACE DEFINITION, `namespace A::B::C { ... }', and C++20's `namespace A::inline B { ... }'
%% ([namespace.def]/5): the namespaces it abbreviates, one inside the other (0.109). libc++ 18 writes `namespace
%% ranges::views { ... }' for every view, and the read of <ranges> stopped there, 11,496 lines into 61,507, without a
%% word -- no view and no adaptor was ever read.
ccl_ns_segs([S|Ss]) --> ccl_p('::'), !, ( ccl_kw(inline), ccl_id(N), !, { ccl_own_not(N), S = inline(N) } ; ccl_id(S), { ccl_own_not(S) } ), ccl_ns_segs(Ss).
ccl_ns_segs([]) --> [].
ccl_ns_nest([], _, Items, Items).
ccl_ns_nest([S|Ss], L, Items0, [namespace(L, S, Items)]) :- ccl_ns_nest(Ss, L, Items0, Items).
ccl_linkage_block(Env, Items) --> ccl_p('{'), !, ccl_externals(Env, Items), ccl_p('}').
ccl_linkage_block(Env, Is) --> { b_setval('$ccl_linkage_one', yes) }, ccl_external(Env, _, I), { b_setval('$ccl_linkage_one', no), ccl_linkage_extern(I, Is) }.
%% A DECLARATION DIRECTLY CONTAINED IN A LINKAGE SPECIFICATION IS EXTERN ([dcl.link]/7; 0.215) for whether it defines:
%% `extern "C" int g;' declares g, where `extern "C" int h = 3;' and `extern "C" { int k; }' define theirs -- the
%% declarators with no initializer made a declaration of their own. It was a definition, and the g that another unit
%% or a file-scope asm defines was defined twice
ccl_linkage_extern(declaration(L, none, B, Vs), Is) :- !, ccl_linkage_split(Vs, Ds, Fs),
    ( Ds == [] -> Is0 = [] ; Is0 = [declaration(L, extern, B, Ds)] ), ( Fs == [] -> Is = Is0 ; append(Is0, [declaration(L, none, B, Fs)], Is) ).
ccl_linkage_extern(I, [I]).
ccl_linkage_split([], [], []).
ccl_linkage_split([V|Vs], Ds, Fs) :- ( V = var(_, _, none) -> Ds = [V|Ds1], Fs = Fs1 ; Ds = Ds1, Fs = [V|Fs1] ), ccl_linkage_split(Vs, Ds1, Fs1).
ccl_spliced([I], I) :- !.
ccl_spliced(Is, '$splice'(Is)).
%% A VARIABLE TEMPLATE NAMES ITSELF IN ITS OWN INITIALIZER (reader 116, 0.122): libc++ 21 writes `template <intmax_t _Xp, intmax_t _Yp> inline const intmax_t
%% __static_gcd = __static_gcd<_Yp, _Xp % _Yp>;', and the name was noted a template only AFTER its item, so `__static_gcd <' was a less-than and the read of <string> stopped there. The
%% name -- the identifier before the `=' of a head that has no `(' or `{' before it -- is noted before the item is read.
ccl_vartmpl_ahead(S, S) :- ( ccl_vt_scan(S, none) -> true ; true ).
ccl_vt_scan([tok(p, '=', _)|_], tok(id, N, _)) :- !, ccl_note_template(N).
ccl_vt_scan([tok(p, P, _)|_], _) :- memberchk(P, [';', '{', '(', '}']), !, fail.
ccl_vt_scan([tok(kw, K, _)|_], _) :- memberchk(K, [struct, class, union, enum, using, typedef, concept, namespace, operator, template, requires]), !, fail.
ccl_vt_scan([T|Ts], _) :- ccl_vt_scan(Ts, T).
%% the parameters' names are types for the item's whole text -- the global env, which the expressions deep
%% inside (a cast, a template argument in a decltype) consult -- and gone after it
ccl_tparams_enter(G0, Ps, New) :- findall(N, ( member(tparam(K, N, _), Ps), atom(N), ( K == type ; K == pack ; K == template ) ), Ns), ccl_env_since(G0, Added), ccl_new_names(Ns, Added, New),   % added as each was read (ccl_tparam): logged after the mark G0
    findall(V, ( member(tparam(K, V, _), Ps), atom(V), V \== anon, K \== type, K \== pack, K \== template ), Vs),   % ... and a VALUE parameter's name, which hides a typedef of that name for the item (ccl_value_param)
    ( nb_current('$ccl_vparams', VF) -> true ; VF = [] ), nb_setval('$ccl_vparams', [Vs|VF]), nb_setval('$ccl_vhead', []),
    nb_getval('$ccl_tmpl_depth', D), D1 is D + 1, nb_setval('$ccl_tmpl_depth', D1), ccl_tpnames_push(Ps),
    nb_getval('$ccl_tt_pending', TT), nb_setval('$ccl_tt_pending', []), nb_getval('$ccl_tt_frames', Fs), nb_setval('$ccl_tt_frames', [TT|Fs]).   % the template template parameters noted while the head was read: this item's, un-noted at its end
ccl_tparams_leave(New) :- nb_getval('$ccl_tmpl_depth', D), D1 is D - 1, nb_setval('$ccl_tmpl_depth', D1), ccl_tpnames_pop,
    ( nb_current('$ccl_vparams', [_|VF]) -> nb_setval('$ccl_vparams', VF) ; true ),
    ( New == [] -> true ; ccl_set_dels('$ccl_envs', New) ),
    ( nb_getval('$ccl_tt_frames', [TT|Fs]) -> nb_setval('$ccl_tt_frames', Fs), ccl_unnote_templates(TT) ; true ).
%% the names of the templates' parameters whose items are read now, a frame an item (1.6.74): a base that names one is
%% dependent, and brings no names to the class's scope (ccl_cls_bases/3)
ccl_tpnames_push(Ps) :- findall(N, ( member(P, Ps), compound(P), P = tparam(_, N, _), atom(N), N \== anon ), Ns), ( nb_current('$ccl_tpnames', F0) -> true ; F0 = [] ), nb_setval('$ccl_tpnames', [Ns|F0]).
ccl_tpnames_pop :- ( nb_current('$ccl_tpnames', [_|F]) -> nb_setval('$ccl_tpnames', F) ; true ).
%% A TEMPLATE TEMPLATE PARAMETER'S NAME IS A TEMPLATE INSIDE ITS ITEM AND NOWHERE ELSE (0.93): noted so that
%% `_Trait<_LArgs, _RArgs>' reads as a template-id in the body, and UN-NOTED when the item ends -- unless the name was
%% a template before. Left noted for the rest of the file, `_Trait' from `__tuple_sfinae_base::__do_test' made
%% <variant>'s `template <_Trait _DestructibleTrait, class... _Types> class __base;' -- a VALUE parameter of enum type --
%% read as a constrained type parameter with the "concept" `_Trait', which the desugaring then refused
%% (concept_without_body) on the first `__base<...>' a std::function instantiates. A name that is a tag or a typedef
%% is no concept either (ccl_concept_name), whatever else it is known as.
ccl_note_tt_param(N) :- ( atom(N), \+ ccl_known_template(N) -> ccl_note_template(N), nb_getval('$ccl_tt_pending', L), nb_setval('$ccl_tt_pending', [N|L]) ; true ).
ccl_unnote_templates([]).
ccl_unnote_templates([N|Ns]) :- ccl_set_del('$ccl_tmpls', N), ccl_unnote_templates(Ns).
%% inside a template's item its own name is a template already: `__tuple_less<_Ip - 1>()' in its own body
ccl_note_if_template(N) :- ( atom(N), nb_getval('$ccl_tmpl_depth', D), D > 0 -> ccl_note_template(N) ; true ).
%% a FUNCTION template's name is a template (`move<int>(x)' reads as a template-id) but no type: `_Tp __t(std::move(__x))'
%% declares no function taking a std::move -- the vexing parse C++ resolves by knowing what std::move is
ccl_note_if_fn_template(N) :- ( atom(N), nb_getval('$ccl_tmpl_depth', D), D > 0 -> ccl_note_fn_template(N) ; true ).
ccl_note_fn_template(N) :- atom(N), N \== none, ccl_set_add('$ccl_ftmpls', N).
ccl_note_fn_template(_).
ccl_fn_template(N) :- ccl_set_has('$ccl_ftmpls', N).
%% AN ALIAS DECLARATION'S RIGHT SIDE IS A TYPE (0.138): read as any type-id first; where that fails, read again with a
%% function template's template-id taken as a type's (ccl_qname_typish), since one flattened name can be a class or
%% alias template of one namespace and a function template of another (libc++ 21's experimental <__pstl>: `using _FindIf
%% = __dispatch<...>;' beside <variant>'s member `__dispatcher::__dispatch', `__pstl::__any_of<...>' beside std's
%% `__any_of'). The global is put back on success, failure and throw.
ccl_alias_rhs(Env, T, S0, S) :- ccl_alias_rhs_(Env, T, S0, S), !.
ccl_alias_rhs(Env, T, S0, S) :- nb_setval('$ccl_alias_rhs', yes),
    (   catch(ccl_alias_rhs_(Env, T, S0, S), E, ( nb_setval('$ccl_alias_rhs', no), throw(E) ))
    ->  nb_setval('$ccl_alias_rhs', no) ; nb_setval('$ccl_alias_rhs', no), fail ).
ccl_alias_rhs_(Env, T) --> ccl_type_name(Env, T), ccl_p(';').
ccl_alias_rhs_(Env, T) --> ccl_cpp, ccl_type_name(Env, T), { T = fn(_, _, _) }, ccl_method_quals(Qs), ccl_p(';'), { ccl_abom_quals(Qs, AQs), AQs \== [], nb_setval('$ccl_alias_abom', AQs) }.   % an abominable function type, `int() const &' (1.6.152)
ccl_alias_rhs_(Env, T) --> ccl_cast_type(Env, T), ccl_p(';').   % ... an unknown name's (1.6.63)
%% A CONSTRUCTOR OR DESTRUCTOR DEFINED OUT OF ITS CLASS KEEPS `inline' AND THE HIDDEN MARK (reader version 112; 0.117): the prefix
%% was dropped, so libc++ 18's `inline basic_ofstream<_CharT, _Traits>::basic_ofstream(const char *__s, ios_base::openmode)' --
%% hidden from the ABI, defined in no library -- looked like a shipped member of `extern template class basic_ofstream<char>',
%% and a program's `std::ofstream out(path)' called its symbol (an undefined reference at the link). A method defined out of its
%% class has kept both since 0.79 and 0.112 (ccl_sto_quals, hidden(Sto)); the qualifiers are the member's list here. The mark is
%% the item's own: the rule that tries every item first (ccl_external with ccl_gnu_attr) cleared it at the item's start.
ccl_prefix_quals(Qs0, Qs) :- findall(Q, ( member(Q, Qs0), memberchk(Q, [inline, constexpr, consteval]) ), Ws), ( ccl_hidden_now -> Qs = [hidden|Ws] ; Qs = Ws ).
%% A NESTED CLASS'S constructor or destructor defined out of ITS ENCLOSING class keeps the enclosing path:
%% `basic_ostream<_CharT, _Traits>::sentry::sentry(...)' is ctor_def(L, scoped([tmpl(basic_ostream, ...)], sentry), ...),
%% where the bare name lost which class's sentry it was; a class's own stays its bare name (reader version 50)
ccl_ctor_class([_], C, C) :- !.
ccl_ctor_class(Path, C, scoped(Front, C)) :- append(Front, [_], Path).
ccl_dtor_class(scoped(Front, _), C, scoped(Front, C)) :- !.
ccl_dtor_class(_, C, C).
%% THE CLASS'S TEMPLATE-ID of an out-of-class constructor or destructor is its PATTERN (reader version 113, 0.117), kept as the qualifier
%% pattern(Args) of a class named by its bare name: `__bitset<1, _Size>::__bitset()' is the one-word specialization's constructor, and
%% `__bitset<_N_words, _Size>::__bitset()' the primary's -- both were `ctor_def(L, __bitset, ...)', every definition applied to every
%% instance, and `std::bitset<16>' ran the constructor of `__bitset<0, 0>' (an empty body) over its one word
ccl_def_pattern(CName, C, P, Qs0, Qs) :- ( CName == C, nonvar(P), P = tmpl(_, Args) -> append(Qs0, [pattern(Args)], Qs) ; Qs = Qs0 ).
ccl_last_seg(scoped(_, L), L) :- !.
ccl_last_seg(Q, Q).
ccl_class_base(C, C) :- atom(C), !.
ccl_class_base(tmpl(C, _), C) :- !.
ccl_class_base(scoped(_, Last), C) :- ccl_class_base(Last, C).
ccl_last([X], X) :- !.
ccl_last([_|Xs], X) :- ccl_last(Xs, X).
%% template <typename T, int N = 4, class... Ts> -- tparam(type | Type, Name, Default); the names are types in the item
ccl_tparams(Env0, Ps, Env) --> ccl_p('<'), { nb_setval('$ccl_vhead', []) }, ( ccl_tparam_list(Env0, Ps1, Env), ! ; { Ps1 = [], Env = Env0 } ), ccl_tclose, { ccl_gather_requires(Ps1, Ps) }.
ccl_tparam_list(Env0, Ps, Env) --> ccl_tparam_c(Env0, P1, Env1), ( ccl_p(','), !, ccl_tparam_list(Env1, Ps2, Env), { append(P1, Ps2, Ps) } ; { Ps = P1, Env = Env1 } ).
%% C++20: a CONSTRAINED TYPE PARAMETER, `template <__exchangeable _Tp>', `template <Concept<A> T>' ([temp.param]/4): a
%% type parameter, its concept-id kept as a requires-clause of the head (`requires C<T>', conjoined with a written one
%% by ccl_gather_requires, so the binders meet one entry, last); read as a value parameter of type `__exchangeable'
%% the name was no type in the body. A constrained pack keeps the parameter alone (a fold this compiler does not check).
ccl_tparam_c(Env0, Ts, [N|Env0]) --> ccl_cpp, { Env = genv }, ccl_qname(Env, type, Q), { ccl_concept_name(Q, C, As) }, ( ccl_p('...'), { K = pack } ; { K = type } ), ccl_id(N), ccl_tparam_end, !,
    { ccl_own_not(N), ccl_add_env(N) }, ( ccl_p('='), !, ccl_type_name([N|Env0], D) ; { D = none } ),
    { K == type -> Ts = [tparam(type, N, D), requires(tmpl(C, [base([], [typedef(N)])|As]))] ; Ts = [tparam(pack, N, D)] }.
ccl_tparam_c(Env0, Ts, [N|Env0]) --> ccl_kw(template), !, ccl_tt_inner(Env0, Inner), ( ccl_kw(class), ! ; ccl_kw(typename) ), ( ccl_id(N), ! ; { N = anon } ), { ccl_own_not(N), ccl_add_env(N), ccl_note_tt_param(N) },
    ( ccl_p('='), !, ccl_qname(Env0, type, D) ; { D = none } ), { ccl_ttp_entries(N, D, Inner, Ts) }.                  % template <class...> class F = is_x
ccl_tparam_c(Env0, [P], Env) --> ccl_tparam(Env0, P, Env).
%% A TEMPLATE TEMPLATE PARAMETER'S OWN LIST IS READ (0.185): its parameters, its names a frame of their own -- types
%% while the list is read, so a default reads them, and taken out of the env after it, with the template template
%% parameters noted in it ([basic.scope.temparam]: the names are the list's) -- the head's value names kept around it.
%% A list the head rule does not take, or whose read raises, is skipped as before (ccl_skip_to_close//0), unread. Where
%% a parameter of the list has a default, the head gets a second entry, ttp(N, List), moved last with the
%% requires-clause (ccl_gather_requires/2): `TT<U>' takes those defaults in the template's scope ([temp.param]/14;
%% cpp_ttp_fill/4). A list with no default gives the head it gave, so libc++'s read is the same.
ccl_tt_inner(Env0, Inner, S0, S) :- ccl_env_mark(G0), nb_getval('$ccl_vhead', VH), nb_getval('$ccl_tt_pending', TP0), nb_setval('$ccl_tt_pending', []),
    (   catch(phrase(ccl_tparams(Env0, Inner0, _), S0, S1), _, fail) -> R = ok(Inner0, S1)
    ;   phrase((ccl_p('<'), ccl_skip_to_close), S0, S1) -> R = ok(none, S1)
    ;   R = no ),
    ccl_env_since(G0, New), ( New \== [] -> ccl_set_dels('$ccl_envs', New) ; true ),
    nb_setval('$ccl_vhead', VH), nb_getval('$ccl_tt_pending', TP), ccl_unnote_templates(TP), nb_setval('$ccl_tt_pending', TP0),
    R = ok(Inner, S).
ccl_ttp_entries(N, D, Inner, Ts) :-
    (   atom(N), N \== anon, is_list(Inner), ( member(tparam(_, _, DI), Inner), DI \== none -> true ; Inner \== [], \+ nb_current('$ccl_lib_unit', yes) ) -> Ts = [tparam(template, N, D), ttp(N, Inner)]   % the program's every one, which the mangler asks (1.6.196, cpp_ita_ttp_decl/3)
    ;   Ts = [tparam(template, N, D)] ).
ccl_concept_name(Q, Q, []) :- atom(Q), ccl_known_template(Q), \+ ccl_typedef_of(Q, _), \+ ccl_tag(Q, _), !.   % a tag or a typedef is no concept: `template <_Trait _DestructibleTrait, ...>' is a value parameter of enum type
ccl_concept_name(tmpl(C, As), C, As) :- atom(C).
ccl_concept_name(scoped(_, Q), C, As) :- ccl_concept_name(Q, C, As).                 % `ranges::contiguous_range _Range' (the namespaces flatten: the concept is known by its bare name)
ccl_gather_requires(Ps0, Ps) :-
    (   member(X, Ps0), ( X = requires(_) ; X = ttp(_, _) )
    ->  findall(P, ( member(P, Ps0), P \= requires(_), P \= ttp(_, _) ), Ps1), findall(T, ( member(T, Ps0), T = ttp(_, _) ), Ts),
        findall(R, member(requires(R), Ps0), Rs), ( Rs == [] -> Rq = [] ; ccl_conj(Rs, R1), Rq = [requires(R1)] ),
        append(Ts, Rq, Last), append(Ps1, Last, Ps)                        % a template template parameter's own list (ttp/2, 0.185) last too
    ;   Ps = Ps0 ).
ccl_conj([R], R) :- !.
ccl_conj([R|Rs], bin('&&', R, R1)) :- ccl_conj(Rs, R1).
ccl_add_requires(Ps0, R, Ps) :- ( append(A, [requires(R0)|B], Ps0) -> append(A, B, Ps1), append(Ps1, [requires(bin('&&', R0, R))], Ps) ; append(Ps0, [requires(R)], Ps) ).
ccl_tparam(Env0, tparam(K, N, D), [N|Env0]) --> ( ccl_kw(typename) ; ccl_kw(class) ), ( ccl_p('...'), { K = pack } ; { K = type } ), ( ccl_id(N) ; { N = anon } ), ccl_tparam_end, !,   % `class... Ts' a pack; `template <class>' unnamed
    { ccl_own_not(N), ccl_add_env(N) }, ( ccl_p('='), !, ccl_type_name([N|Env0], D) ; { D = none } ).                                     % a type from here on: the defaults after it, the item (ccl_tparams_enter)
ccl_tparam(Env0, tparam(vpack(T), N, none), Env0) --> ccl_decl_specs(Env0, param, _, Base), ccl_pointers(Ptrs), ccl_p('...'), !, ( ccl_id(N), ! ; { N = anon } ), { ccl_own_not(N), ccl_apply_pointers(Ptrs, Base, T) }.   % `int... Ns', `int &...': a pack of values
ccl_tparam(Env0, tparam(T, N, D), Env0) --> ccl_decl_specs(Env0, param, _, Base), ccl_abstract_or_declarator(Env0, Base, N, T), { ccl_vhead_add(N) }, ( ccl_p('='), !, ccl_targ_expr(D) ; { D = none } ).
ccl_tparam_end(S, S) :- S = [tok(p, V, _)|_], memberchk(V, [',', '>', '>>', '=']).                 % not `typename T::x = 0', a value parameter
ccl_skip_to_close --> ccl_skip_to_close_(0).                    % the parameter list of a template template parameter, nested ones counted
ccl_skip_to_close_(0) --> ccl_p('>'), !.
ccl_skip_to_close_(D) --> ccl_p('<'), !, { D1 is D + 1 }, ccl_skip_to_close_(D1).
ccl_skip_to_close_(D) --> ccl_p('>'), !, { D1 is D - 1 }, ccl_skip_to_close_(D1).
ccl_skip_to_close_(1) --> ccl_p('>>'), !.
ccl_skip_to_close_(D) --> ccl_p('>>'), !, { D1 is D - 2 }, ccl_skip_to_close_(D1).
ccl_skip_to_close_(D, [tok(p, '(', _)|Ts], S) :- !, ccl_scan_parens(Ts, 0, Rest), ccl_skip_to_close_(D, Rest, S).   % a group's `<' and `>' are comparisons, `bool = (sizeof(T) < 4)' (0.184)
ccl_skip_to_close_(_, [tok(p, ';', _)|_], _) :- !, fail.                                                     % ... and no list goes past a `;' (0.184)
ccl_skip_to_close_(D) --> [_], ccl_skip_to_close_(D).
ccl_template_name(concept(_, N, _), N) :- !.
ccl_template_name(function(_, _, _, N, _, _, _), N) :- !.
ccl_template_name(method(_, _, _, N, _, _, _), N) :- !.
ccl_template_name(nested(base(_, [S])), N) :- ( S = class(_, N, _, _) ; S = struct(N, _) ; S = union(N, _) ), atom(N), !.
ccl_template_name(declaration(_, _, _, [var(N, _, _)|_]), N) :- !.
ccl_template_name(member(_, N, _), N) :- !.                                   % a member VARIABLE template (C++14): `__check_optionalU_ctor<_Up, _Up &>' reads as a template-id in the requires-clauses beside it
ccl_template_name(declare(_, base(_, [class(_, N, _, _)])), N) :- !.
ccl_template_name(declare(_, base(_, [struct(N, _)])), N) :- !.
ccl_template_name(typedef(_, [var(N, _, _)|_]), N) :- !.
ccl_template_name(_, none).
%% `auto x = e': the type inferred as `:=' infers it, or auto when it cannot be
%% `auto x = e': the type is taken here when the reader can already see it, and left as `auto' for the desugaring
%% otherwise. A type that still carries a DEPENDENT name (`typename T::pointer', from a template's raw signature --
%% the symbol table holds a function template under its unsubstituted type) is not deduced yet: only the
%% instantiation knows it, so `auto' stays and cpp_decl_pieces deduces it there.
ccl_auto_decl(L, N, E, R, D) :-
    (   \+ ( R == ref, ccl_lang(cpp), ccl_auto_ref_deferred(E) ),   % `auto &o = arr;' is the desugaring's to deduce, a reference to the array (1.6.133, ccl_auto_ref_deferred/1)
        \+ ccl_auto_by_overload(E), \+ ( ccl_lang(cpp), cpp_init_names(E, N) ), ccl_type_of(E, T0), T0 \== unknown, \+ ccl_dependent_type(T0) -> ccl_infer_decl(L, N, E, D0), D0 = declaration(L, none, Base, [var(N, T1, E)]), ( R == ref -> T = ref([], T1), ccl_auto_ref_note(N, L) ; T = T1 ), D = declaration(L, none, Base, [var(N, T, E)]), ( ccl_auto_sure(E) -> true ; ccl_note_auto_name(N) )   % one whose initializer names it is the desugaring's to refuse (1.6.73, cpp_auto_var_fault/4)
    ;   ( R == ref -> T = ref([], base([], [auto])) ; T = base([], [auto]) ), D = declaration(L, none, base([], [auto]), [var(N, T, E)]) ),
    ccl_note_item(D).
%% ... AND A NAME WHOSE TYPE THE READER TOOK SO IS NOTED (1.6.68): the type is the reader's guess where a part of the initializer
%% has none yet -- `auto d = l - f()' over a function whose result is `auto' is a pointer --, so C++'s rule of the operands over
%% a pointer asks no such name (cpp_sure_operand/1). The AST is the same, and so is what a read keeps
ccl_note_auto_name(N) :- ( ccl_lang(cpp), atom(N) -> ( nb_current('$ccl_auto_names', L0) -> true ; L0 = [] ), ( memberchk(N, L0) -> true ; nb_setval('$ccl_auto_names', [N|L0]) ) ; true ).
%% ... BUT NOT ONE WHOSE INITIALIZER'S TYPE THE PROGRAM WROTE (1.6.69): a literal, a cast, a name that the program declares and
%% that no `auto' declares, its address -- `auto r = q;' at file scope or in a namespace has q's type, so `p - r' over an
%% `int *' and a `long *' is clang++'s words, where the rule asked no such name
ccl_auto_sure(E) :- E =.. [F, _], memberchk(F, [int, uint, long, ulong, chr, float, bool, str]), !.
ccl_auto_sure(nullptr) :- !.
ccl_auto_sure(cast(_, _)) :- !.
ccl_auto_sure(addr(X)) :- !, ccl_auto_sure(X).
ccl_auto_sure(id(X)) :- atom(X), \+ ( nb_current('$ccl_auto_names', L), memberchk(X, L) ), catch(ccl_declared(X, T), _, fail), T \== unknown, \+ T = base(_, [auto]), \+ ccl_dependent_type(T).
ccl_auto_sure(call(id(F), As)) :- atom(F), \+ ccl_auto_by_overload(call(id(F), As)), \+ ( nb_current('$ccl_auto_names', L), memberchk(F, L) ),   % ... and a call of a function whose result the program wrote, one declaration's (1.6.71)
    catch(ccl_declared(F, T), _, fail), catch(ccl_resolve_type(T, fn(Ret, _, _)), _, fail), Ret \== unknown, \+ Ret = base(_, [auto]), \+ ccl_dependent_type(Ret).
%% MORE DECLARATORS AFTER THE FIRST (reader version 113): `auto it = v.begin(), end = v.end();' is two declarations, each initialized by an
%% ASSIGNMENT-expression and each deduced alone -- the initializer was read as an expression, so the comma took the second declarator for a part
%% of the first's initializer and the declaration named `it' alone, with a comma expression for its value (`auto(q)' not lowered)
ccl_auto_more(L, D1, '$splice'(Ds)) --> ccl_p(','), !, ccl_auto_next(L, [D1], Ds), { ccl_auto_same(L, Ds) }.
ccl_auto_more(_, D, D) --> [].
%% EACH DECLARATOR OF ONE `auto' DEDUCES ONE TYPE (1.6.73; [dcl.spec.auto.general]/7 and C23 6.7.10/2): `auto a = 1, b = 2.0;' built
%% two objects of two types, where clang++ and clang say `'auto' deduced as 'int' in declaration of 'a' and deduced as
%% 'double' in declaration of 'b'' -- each later declarator is held to the first that the reader deduced, a reference's
%% referent its own, at the declaration's line, and a closure is a type of its own, `(lambda at f.cpp:1:23)' (cpp_lambda_place/6);
%% one that the reader leaves to the desugaring is not asked
ccl_auto_same(L, Ds) :- findall(N-K-S, ( member(declaration(_, _, _, [var(N, T0, E)]), Ds), atom(N), ccl_auto_key(Ds, T0, E, K, S) ), [N1-K1-S1|Rest]),
    member(N2-K2-S2, Rest), K2 \== K1, !,
    ccl_here(F, _), atomic_list_concat(['\'auto\' deduced as \'', S1, '\' in declaration of \'', N1, '\' and deduced as \'', S2, '\' in declaration of \'', N2, '\''], M),
    throw(error(refusal(M, here(F, L)), _)).
ccl_auto_same(_, _).
ccl_auto_key(Ds, _, E, lam(LL, I), S) :- ccl_auto_lambda(E, LL, I), !, ccl_here(F, _),   % the closure's rank on its own line among the declaration's
    findall(x, ( member(declaration(_, _, _, [var(_, _, E2)]), Ds), ccl_auto_lambda(E2, LL, I2), I2 < I ), Xs), length(Xs, K0), K is K0 + 1,
    ( catch(cpp_lambda_place(F, LL, K, 0, Line, Col), _, fail) -> true ; Line = LL, Col = 1 ), atomic_list_concat(['(lambda at ', F, ':', Line, ':', Col, ')'], S).
ccl_auto_key(_, T0, _, ty(K), S) :- ccl_auto_deduced(T0, T), catch(ccl_type_canon(T, K), _, fail), catch(ir_type_aka(T, S), _, fail).
ccl_auto_lambda(E, LL, I) :- compound(E), E = lambda(Cs, _, _, _), is_list(Cs), memberchk(at(LL, I), Cs).
ccl_auto_deduced(ref(_, X), T) :- !, ccl_auto_deduced(X, T).
ccl_auto_deduced(T, T) :- \+ ( T = base(_, [auto]) ), \+ ( T = base(_, S), memberchk(auto, S) ).
ccl_auto_next(L, Acc, Ds) --> ( ccl_p('&'), { R = ref } ; { R = none } ), ccl_id(N), ccl_p('='), ccl_assign_expr(E), { ccl_auto_decl(L, N, E, R, D), append(Acc, [D], Acc1) },
    ( ccl_p(','), ccl_auto_next(L, Acc1, Ds) ; { Ds = Acc1 } ), !.
%% ... AND A CALL OF A FUNCTION TEMPLATE'S NAME IS NOT THE READER'S TO DEDUCE: the symbol table holds ONE
%% entry per name and the reader cannot choose an overload, which is the desugaring's work. libc++ declares
%% `tuple<> tuple_cat()' beside the variadic template, so `auto c = std::tuple_cat(a, b)' took the NULLARY
%% one's `tuple<>' whatever its arguments -- while the same call with its type written out compiled and ran.
ccl_auto_by_overload(call(F, _)) :- ccl_call_name(F, N), ccl_set_has('$ccl_ftmpls', N), !.
%% ... NOR, IN C++, A CALL OF A NAME THAT TWO DECLARATIONS OF TWO TYPES GIVE (1.6.71; [over.match]): the table keeps each
%% declaration, and the reader took one overload's result for every call of the name -- `auto q = mk(1);' beside `long *mk()'
%% and `int *mk(int)' was a `long *', and `int *p = q;' was refused, where clang++ builds it
ccl_auto_by_overload(call(F, _)) :- ccl_lang(cpp), ccl_call_name(F, N), atom(N), ccl_tab_member('$ccl_gscope', N, T1), ccl_tab_member('$ccl_gscope', N, T2), T1 \== T2, !.
%% ... NOR, IN C++, A NAME THE TABLE HOLDS AS A FUNCTION (0.161): the one entry per name may be an overload of a set, or another
%% namespace's -- `auto b = std::ranges::begin;' read the flattened `begin' a function, a pointer to `void (auto &)', where it is
%% libc++'s object ranges::begin (the desugaring's `ranges.begin')
ccl_auto_by_overload(E) :- ccl_lang(cpp), ( E = id(N) ; E = scoped(_, N) ), atom(N), catch(ccl_type_of(E, T), _, fail), nonvar(T), catch(ccl_resolve_type(T, R), _, fail), R = fn(_, _, _), !.
ccl_auto_by_overload(addr(E)) :- ccl_auto_by_overload(E).   % ... ITS ADDRESS TOO (0.205): `auto r = &nf;' of a noexcept function is a pointer to a noexcept function, which the desugaring deduces as decltype(&nf) has it
ccl_call_name(id(N), N) :- atom(N).
ccl_call_name(scoped(_, N), N) :- atom(N).
ccl_call_name(tmpl(N, _), N) :- atom(N).
ccl_call_name(scoped(_, tmpl(N, _)), N) :- atom(N).
%% A TYPE THE READER CANNOT SETTLE HERE, so `auto' stays and the desugaring deduces it where the call is
%% instantiated: a qualified name (`__allocation_result<typename _Traits::pointer, ...>'), or -- INSIDE A TEMPLATE
%% -- a name the tables do not know, which is another template's own parameter come from the declaration this type
%% was read off. libc++'s `auto __guard = std::__make_exception_guard(...)' takes that function's result type,
%% `__exception_guard<_Rollback>', whose _Rollback is free here: deduced, it keyed an instance by that free name.
%% ... AND A PACK EXPANSION IS DEPENDENT WHEREVER IT SITS: it has no meaning outside a template, so a
%% type carrying one cannot be deduced at READ time. libc++ declares `tuple_cat' over
%% `__tuple_cat_return_t<_Tuples...>', an ALIAS -- no `scoped/2' and no free name, so this said `settled'
%% and the reader deduced it with the pack EMPTY: `__tuple_cat_return_impl<tuple<>>', whose `type' is
%% `tuple<>'. `auto c = std::tuple_cat(a, b)' was a `tuple<>' while the very same call with its type
%% written out compiled and ran.
ccl_dependent_type(T) :- compound(T), ( T = scoped(_, _) -> true ; T = pack(_) -> true ; T = pack_index(_, _) -> true ; ccl_free_name(T) -> true ; T =.. [_|As], member(A, As), ccl_dependent_type(A) ), !.
ccl_free_name(typedef(N)) :- atom(N), \+ ccl_typedef_of(N, _), \+ ccl_tag(N, _),
    (   nb_getval('$ccl_tmpl_depth', D), D > 0 -> true                       % INSIDE a template every name the tables do not know is some parameter's (0.60)
    ;   \+ ccl_known_template(N), \+ ccl_env_member(genv, N) ).             % ... and OUTSIDE one too, where the type was read off a library template's RAW declaration: `auto q = std::make_unique<int>(7)' in main took `unique_ptr<_Tp>' with _Tp free and the lowering met `typedef(_Tp)'. There a name the tables know as a typedef, a tag, a template or an env entry is settled; anything else is somebody's parameter
ccl_sto_quals(Sto, MQs, Sto2) :- ( memberchk(const, MQs) -> Sto0 = const(Sto) ; Sto0 = Sto ), ( memberchk(volatile, MQs) -> Sto1 = vol(Sto0) ; Sto1 = Sto0 ), ( memberchk(refq(K), MQs) -> Sto2 = refq(K, Sto1) ; Sto2 = Sto1 ).   % ITS VOLATILE (1.6.152): `int A::cv() const volatile { ... }' defines the volatile overload, `vol(Sto)'   % ITS REF-QUALIFIER TOO (1.6.146; [dcl.fct]/6): `int A::lv() & { ... }' defined the member's plain overload, of another name than the class's `lv() &', and a free function's `&' was dropped with no word

ccl_external_rest(Env, Env, L, Sto, Base, function(L, Sto1, Ret, Name, Params, Var, Body)) -->
    ccl_line(NL), ccl_declarator(Env, Base, Name, Type00i), { Type00i = fn(_, _, _), ccl_fn_inner_quals(Type00i, Type00, IQs) }, ccl_attrs, ccl_method_quals(MQs0i), { append(MQs0i, IQs, MQs0a), ccl_nothrow_quals(MQs0a, MQs0), ccl_contracts_apart(MQs0, MQs, Cs), ccl_trailing_ret(plain, Type00, MQs, Type0) }, ccl_tie(Type0, Type1), { ccl_pa_apply(function), ccl_init_take(Type1, Type1a), ccl_nothrow_mark(NL, Name, Type00i), ccl_regcall_def(Name, Type1a, Type1b), ccl_gattr_take(Type1b, Type2v), ccl_cc_inherit(Name, Type2v, Type2w), ccl_weak_take(Name, Type2w, Type2), ccl_unavailable_named(Name, Type2, Type), Type = fn(Ret, Params, Var) }, ccl_fn_body_ahead,   % C++'s const/override after the parameters; no cut here, a prototype falls through
    { ccl_sto_quals(Sto, MQs, Sto0), ( Name = scoped(_, _), ccl_hidden_now -> Sto10 = hidden(Sto0) ; Sto10 = Sto0 ), ( memberchk(noexcept, MQs0) -> nb_setval('$ccl_nx', yes) ; true ), ccl_note_nx(Name), ccl_nx_sto(Name, Sto10, Sto11),
      ccl_req_sto(Name, MQs, Sto11, Sto1) },   % a template's trailing requires-clause, which its head takes (ccl_take_treq/4, 0.199), or a member's defined out of its class (0.205)                                                                                        % `const' KEPT on a member defined out of its class (0.79): `const(Sto)' in the storage slot, which the desugaring reads (cpp_sto_quals) -- dropped, the const overload's body attached to the non-const declaration
    { ccl_note_if_template(Name), ccl_note_if_fn_template(Name) },
    { ccl_note_tags(Ret), ccl_note_params(Params), ccl_kind_clash(Name, Type), ccl_declare(Name, Type) },   % no object of its name before it (0.298)
    ccl_line(BL), ccl_comma_here(BS), { ccl_anon_words(Params, NL, BL, BS) }, ccl_push_scope, { ccl_declare_params(Params), ccl_lit_ret_enter(Ret, ORet), ccl_cls_enter_fn(Name, OC), ccl_gnu_inline_saved(GI0) }, ( ccl_fn_compound(Env, Body0), !, { ccl_lit_ret_leave(ORet), ccl_cls_leave(OC), ccl_gnu_inline_put(GI0) } ; { ccl_lit_ret_leave(ORet), ccl_cls_leave(OC), fail } ), ccl_pop_scope, !, { ccl_contract_body(Cs, Name, L, Body0, Body1) },
    { ccl_autodrop_fn(L, Params, Body1, Body), ccl_note_plain_fn(Base, Name, L), ccl_fn_line_note(L, NL) }.
%% AN OLD-STYLE (K&R) DEFINITION, C before C23 (6.9.1/13): `int add(a, b) int a; int b; { ... }' -- an identifier
%% list, then a declaration per parameter, a name left undeclared an int; read as the prototype it amounts to (0.108),
%% and marked as no prototype (0.302, ccl_empty_params/1): a call of another count is undefined (C17 6.5.2.2/6), not
%% a constraint's breach, and clang's words for it are its own (ir_arg_count/4)
%% ... EACH PARAMETER OF A NARROW TYPE ARRIVES PROMOTED (1.6.196; C17 6.5.2.2/6, 6.9.1/10; clang's emitArgumentDemotion): `int r(x)
%% char x; { return x; }' called r(300) is 44 -- it was 300, the callee trusting that the caller had extended a char --, and `float
%% x' is a float in the body, where it was a double: `sizeof x' was 8 and `x * x' a double's product. The parameter takes the
%% promoted type under a name of the reader's own, and the body begins with the declared object. A PROTOTYPE BEFORE IT OF THE
%% DECLARED TYPES IS GNU C'S FORM (clang's MergeFunctionDecl): `float q(float); float q(x) float x; { ... }' is one function of the
%% prototype's type, and it was refused, `conflicting types for 'q''; clang's -Wknr-promoted-parameter is said at each such
%% parameter (ir_knr_promoted/4)
ccl_external_rest(Env, Env, L, Sto, Base, function(L, Sto, Ret, Name, Params, q(false, [noproto]), Body)) -->
    { \+ ccl_lang(cpp) }, ccl_pointers(Ptrs), ccl_id(Name), ccl_p('('), ccl_knr_ids(Ids), ccl_p(')'), ccl_knr_decls(Env, Ds), ccl_peek(p, '{'), !,
    { ccl_knr_check(L, Ids, Ds), ccl_apply_pointers(Ptrs, Base, Ret), ccl_knr_proto(Name, Ids, Protos), ccl_knr_params(Ids, Ds, Protos, L, Params, Shown, Pre), Type = fn(Ret, Params, q(false, [noproto])) },
    { ccl_note_tags(Ret), ccl_note_params(Params), ccl_kind_clash(Name, Type), ccl_declare(Name, Type) },
    ccl_push_scope, { ccl_declare_params(Shown) }, ccl_compound(Env, Body0), ccl_pop_scope, !, { ( Pre \== [], Body0 = block(Is0) -> append(Pre, Is0, Is), Body = block(Is) ; Body = Body0 ) }.
ccl_external_rest(Env0, Env, L, Sto, Base, Item) -->
    { nb_setval('$ccl_ext_sto', Sto) }, ( ccl_init_declarators(Env0, Base, Ds0), { nb_setval('$ccl_ext_sto', off) } ; { nb_setval('$ccl_ext_sto', off), fail } ),   % the storage a prototype's qualifiers ask (1.6.150)
    ccl_attrs, ccl_p(';'), !, { ( ccl_lang(c) -> forall(member(var(_, UT, _), Ds0), ccl_undecl_file_bounds(UT)) ; true ), ccl_cpp_ub_vars(L, Base, Ds0), ccl_fold_notes(L, Ds0), ccl_init_mode(Base, IM), ( Sto == typedef -> true ; ccl_init_words(L, Ds0, IM) ), ( Sto == typedef -> true ; ccl_unseq_here(declaration(L, none, Base, Ds0), none) ), ccl_sz_inits(Ds0, DsZ), ccl_init_notes(IM, Ds0), ccl_fix_bounds(DsZ, Ds) },   % a bound that folds and is no constant expression (1.6.183), and an initializer's commas (1.6.184)
    { ( ccl_lang(cpp) -> ccl_unsized_vars(Ds, Sto, L) ; true ) }, { Sto == typedef -> ccl_typedef_inits(Ds, L), ccl_typedef_aligns(Ds, Ds1a), ccl_typedef_vers(Ds1a, Ds1), ccl_declared_names(Ds1, Names), append(Names, Env0, Env), Item = typedef(L, Ds1)
    ; Env = Env0, ccl_global_inits(declaration(L, Sto, Base, Ds), Item), ccl_note_plain_decls(Base, Ds) }, { Item = '$splice'(Is) -> ccl_note_items(Is) ; ccl_note_item(Item) }.
ccl_external_rest(Env, Env, L, Sto, Base, Item) --> ccl_p(';'), { ccl_note_item(declare(L, Base)), ccl_anon_union(file, L, Sto, Base, Item) }.
%% C++'S ANONYMOUS UNION AT NAMESPACE OR BLOCK SCOPE (1.6.131; [class.union.anon]/1 and /2; found at 1.6.129): `static union { int i;
%% float f; };' declares an unnamed object of the union's type, and its members' names are names of the scope, each the member
%% of that object. The reader declared the type and no name -- `use of undeclared identifier 'i'' --; it makes the object under
%% a name of its own and each member a reference to its member of the object, `int &i = <object>.i;', so every use of the name
%% is the member's place: a reference at namespace scope is its object's address (the lowering, 1.6.131), and one in a block the
%% desugaring's local reference. At namespace scope the union is `static', or it is refused in clang++'s words. A BIT-FIELD'S
%% PLACE NO REFERENCE NAMES ([dcl.init.ref]/5.1.1; 1.6.134): its name is declared with its type, and the union's item
%% `'$anon_bits'(Object, Names)' tells the desugaring, which reads each use of such a name as the member of the object
%% (cpp_anon_bit/2); a union with a bit-field was a declaration of its type, and its members `use of undeclared identifier'
%% A STRUCT OF NO NAME AND NO DECLARATOR OUTSIDE A CLASS IS CLANG++'S ERROR (1.6.191; [class.union.anon]/1 makes no such struct,
%% clang's err_anonymous_struct_not_member): `struct { int a; };' at file scope, in a namespace, `static' or in a block is
%% `anonymous structs and classes must be class members'; it was taken with no word. A struct of no name with a declarator,
%% `struct { int a; } v;', is an object's declaration, and C's is the lowering's `declaration does not declare anything'.
%% IN THE FILE COMPILED THE DRIVER SAYS IT FROM THE TOKENS (1.6.196, dr_anon_records/2), with the words of the record's members
%% and of an empty body before and after it, and of each such record; the read goes on. In a header the read refuses, as before
ccl_anon_union(_, _, _, base(_, [struct(anon, Ms)]), _) :- ccl_lang(cpp), \+ nb_current('$ccl_lib_unit', yes), is_list(Ms), \+ ccl_main_file, !,
    ccl_refuse(['anonymous structs and classes must be class members']).
ccl_anon_union(Where, L, Sto, base(Q, [union(anon, Ms0)]), Item) :- ccl_lang(cpp), \+ nb_current('$ccl_lib_unit', yes), is_list(Ms0), Ms0 \== [],
    ccl_anon_leaves(Ms0, Ms), !,
    ( Where == file, Sto \== static, \+ ccl_main_file -> ccl_refuse(['anonymous unions at namespace or global scope must be declared ''static''']) ; true ),
    B = base(Q, [union(anon, Ms0)]), ccl_gensym('__ccl_anon_union', Obj), ccl_declare(Obj, B),
    findall(declaration(L, Sto, MB, [var(N, ref([], MT), member(id(Obj), N))]), ( member(member(MT, N, Bits), Ms), Bits == none, ccl_anon_base(MT, MB) ), Rs),
    ( Where == block, Sto \== static -> RQ = ['$anon_member'] ; RQ = [] ),   % a block's, which no lambda captures (ccl_lambda_capture_fault/3): the mark is the read's table's alone
    forall(member(member(MT, N, _), Ms), ccl_declare(N, ref(RQ, MT))),   % a bit-field's name too: the read's table alone, for the lambdas' rule and the types of the read
    findall(N, ( member(member(_, N, Bits), Ms), Bits \== none ), BNs),
    (   BNs == [] -> Rs1 = Rs
    ;   Where == file -> findall(declaration(L, static, MB, [var(N, ref(['$anon_bit'], MT), member(id(Obj), N))]), ( member(member(MT, N, Bits), Ms), Bits \== none, ccl_anon_base(MT, MB) ), Bs), append(Rs, Bs, Rs1)   % a namespace's, a declaration of the name, marked, as each other member's is (1.6.193, cpp_global_decl/5)
    ;   append(Rs, ['$anon_bits'(Obj, BNs)], Rs1) ),
    Item = '$splice'([declaration(L, Sto, B, [var(Obj, B, none)])|Rs1]).
ccl_anon_union(_, L, _, Base, declare(L, Base)).
%% ... the members whose names are the scope's: its own, and those of an anonymous struct or union in it, at any depth (1.6.193): `static union {
%% int i; struct { unsigned a : 3, b : 5; }; };' was a declaration of its type alone, `use of undeclared identifier 'a''
ccl_anon_leaves([], []).
ccl_anon_leaves([member(base(_, [C]), A, none)|Ms], Ls) :- atom(A), sub_atom(A, 0, _, _, '$anon'), !, C =.. [_, anon, Ns], ccl_anon_leaves(Ns, L1), ccl_anon_leaves(Ms, L2), append(L1, L2, Ls).
ccl_anon_leaves([M|Ms], [M|Ls]) :- M = member(_, N, _), atom(N), ccl_anon_leaves(Ms, Ls).
ccl_anon_base(arr(_, T), B) :- !, ccl_anon_base(T, B).
ccl_anon_base(ptr(_, T), B) :- !, ccl_anon_base(T, B).
ccl_anon_base(T, T).
%% A LAMBDA THAT NAMES A MEMBER OF A BLOCK'S ANONYMOUS UNION IS REFUSED IN CLANG++'S WORDS (1.6.132; [expr.prim.lambda.capture]/8:
%% the union's object has no name, and a capture names a variable): `[i]' and `[&i]' are `'i' in capture list does not name a
%% variable', and a use in the body under `[&]', `[=]' or no capture `unnamed variable cannot be implicitly captured in a lambda
%% expression'; they built. A union of static storage, at namespace scope or a block's `static' one, needs no capture.
%% A STATIC LOCAL IN A CAPTURE LIST IS REFUSED IN CLANG++'S WORDS TOO (1.6.132; [expr.prim.lambda.capture]/7: a capture names a
%% variable of automatic storage): `static int s; auto f = [s] { ... };' and `[&s]' are `'s' cannot be captured because it does
%% not have automatic storage duration'; the capture was dropped and the program built
ccl_lambda_capture_fault(Caps, Ps, Body) :-
    (   member(C, Caps), ( C = cap(val, N) ; C = cap(ref, N) ), ccl_anon_union_name(N)
    ->  ccl_refuse(['''', N, ''' in capture list does not name a variable'])
    ;   member(C, Caps), ( C = cap(val, N) ; C = cap(ref, N) ), ccl_static_local(N)
    ->  ccl_refuse(['''', N, ''' cannot be captured because it does not have automatic storage duration'])
    ;   ccl_used_names(Body, [], Ns), member(N, Ns), ccl_anon_union_name(N), \+ ccl_lambda_own_name(N, Caps, Ps, Body)
    ->  ( ccl_name_line(Body, N, L0) -> ccl_anon_use_line(N, L0, L), ccl_refuse_line(L, ['unnamed variable cannot be implicitly captured in a lambda expression'])
        ; ccl_refuse(['unnamed variable cannot be implicitly captured in a lambda expression']) )
    ;   true ).
%% ... AT THE NAME'S OWN LINE (1.6.152): a use of a member of a block's anonymous union is noted with its line as it is read, and the
%% refusal takes the first one at or after its statement's first line -- clang++'s line where the statement is written over several
ccl_anon_line_note(N, L) :- ( ccl_lang(cpp), integer(L), ccl_use_here(_), ccl_anon_union_name(N)
    ->  ( nb_current('$ccl_anon_lines', As) -> true ; As = [] ), nb_setval('$ccl_anon_lines', [N-L|As]) ; true ).
ccl_anon_use_line(N, L0, L) :- nb_current('$ccl_anon_lines', As), findall(L1, ( member(N-L1, As), L1 >= L0 ), Ls), Ls \== [], min_list(Ls, L), !.
ccl_anon_use_line(_, L, L).
ccl_anon_union_name(N) :- atom(N), catch(ccl_declared(N, T), _, fail), nonvar(T), T = ref(Q, _), is_list(Q), memberchk('$anon_member', Q).
ccl_lambda_own_name(N, Caps, Ps, Body) :-
    (   member(C, Caps), compound(C), ( C = cap(init, N0, _) ; C = cap(init_ref, N0, _) ), N0 == N -> true
    ;   member(P, Ps), compound(P), functor(P, param, A), A >= 2, arg(2, P, N0), N0 == N -> true
    ;   ccl_term_declares(Body, N) ).
ccl_term_declares(T, N) :- compound(T), ( T = var(N0, _, _), N0 == N -> true ; T =.. [_|As], member(A, As), ccl_term_declares(A, N) ), !.
%% the names that a body USES: an unevaluated operand's are none ([basic.def.odr]/2: `sizeof(i)', `decltype(i)', `alignof',
%% `noexcept(i)' and `typeid' of no polymorphic object use nothing), and the line of the innermost statement that names one,
%% which is clang++'s line of the use
ccl_used_names(T, Ns, Ns) :- \+ compound(T), !.
ccl_used_names(id(N), Ns0, Ns) :- atom(N), !, ( memberchk(N, Ns0) -> Ns = Ns0 ; Ns = [N|Ns0] ).
ccl_used_names(T, Ns, Ns) :- functor(T, F, 1), memberchk(F, [sizeof, alignof_expr, decltype, decltype_expr, typeof, noexcept_expr, typeid]), !.
ccl_used_names(T, Ns0, Ns) :- T =.. [_|As], ccl_used_names_l(As, Ns0, Ns).
ccl_used_names_l([], Ns, Ns).
ccl_used_names_l([A|As], Ns0, Ns) :- ccl_used_names(A, Ns0, Ns1), ccl_used_names_l(As, Ns1, Ns).
ccl_name_line(T, N, L) :- compound(T), T =.. [_|As],
    (   member(A, As), ccl_name_line(A, N, L0) -> L = L0
    ;   As = [L1|_], integer(L1), L1 > 0, ccl_used_names(T, [], Ns), memberchk(N, Ns), L = L1 ).
%% A FUNCTION OF THE PROGRAM'S OWN TEXT DEFINED WITH NO `constexpr' AND NO `consteval' (0.258) is noted by its line and its
%% name's last segment, '$ccl_plainfn'(L, K): the declarator's fold drops the word from the result's type (ccl_constexpr_fold/2),
%% and the desugaring asks the note where it makes the function (cpp_plain_fn/2), since a call of it is no constant expression
%% ([expr.const]/5.2). A library header's read notes nothing, and the top file's read starts the notes afresh (ccl_read_file/3)
ccl_note_plain_fn(base(Q, _), Name, L) :- ccl_lang(cpp), \+ nb_current('$ccl_lib_unit', yes), \+ memberchk(constexpr, Q), \+ memberchk(consteval, Q), !,
    ccl_fn_key(Name, K), assertz('$ccl_plainfn'(L, K)).
ccl_note_plain_fn(_, _, _).
%% ... AND ONE DECLARED WITH NO `constexpr' (1.6.100), '$ccl_plainfn'(decl, K): a later definition of it is no constexpr one
%% ([dcl.constexpr]/1, the declarations agree), so a call of it in a member's bound is of no constant (ccl_mf_constexpr_callee/1),
%% `int f(); struct S { int a[f()]; };', clang++'s `fields must have a constant size', where it was taken
ccl_note_plain_decls(base(Q, _), Ds) :- ccl_lang(cpp), \+ nb_current('$ccl_lib_unit', yes), is_list(Q), \+ memberchk(constexpr, Q), \+ memberchk(consteval, Q), is_list(Ds), !,
    forall(( member(var(N, T, _), Ds), compound(T), T = fn(_, _, _) ), ( ccl_fn_key(N, K), assertz('$ccl_plainfn'(decl, K)) )).
ccl_note_plain_decls(_, _).
%% A FUNCTION'S DECLARATOR ON A LATER LINE THAN ITS ITEM'S FIRST TOKEN (1.6.98), `Task\ncount() { co_return; }': the line that clang++
%% names for the function itself, a coroutine's promise's members among its words (cpp_coro_members_check/2), kept by the item's line
ccl_fn_line_note(L, NL) :- integer(L), integer(NL), NL > L, ccl_lang(cpp), \+ nb_current('$ccl_lib_unit', yes), !, ( nb_current('$ccl_fnlines', F0) -> true ; F0 = [] ), nb_setval('$ccl_fnlines', [fl(L, NL)|F0]).
ccl_fn_line_note(_, _).
ccl_fn_key(scoped(_, X), K) :- !, ccl_fn_key(X, K).
ccl_fn_key(K, K).
%% a function's body, `{' or a function-try-block's `try {' (0.201, ccl_ctor_rest//4): `{ try Body Handlers }', which it is
ccl_fn_body_ahead --> ccl_peek(p, '{'), !.
ccl_fn_body_ahead --> ccl_cpp, ccl_peek(kw, try).
ccl_fn_compound(Env, block([try(L, B, Cs)])) --> ccl_cpp, ccl_line(L), ccl_kw(try), !, ccl_compound(Env, B), ccl_catches(Env, Cs).
ccl_fn_compound(Env, B) --> ccl_compound(Env, B).
ccl_knr_ids([N|Ns]) --> ccl_id(N), ( ccl_p(','), !, ccl_knr_ids(Ns) ; { Ns = [] } ).
%% ... WHICH C23 REMOVED (C23 6.9.1, 6.7.6.3: an identifier list is no declarator): at C23 the first name is clang's
%% `unknown type name 'a'' at the definition's line (1.6.25), where the definition was read as before; and since C99 a
%% name of the list that no declaration follows is no int (C99 6.7.2/2 removed the implicit int), clang's `parameter 'a'
%% was not declared, defaults to 'int'; ISO C99 and later do not support implicit int', where it was read as an int
ccl_knr_check(L, [N|_], _) :- ccl_c_at_least(23), !, ccl_refuse_line(L, ['unknown type name ''', N, '''']).
%% ... each such name an error with its flag, the last first, as clang takes them, and the definition goes on (1.6.196)
ccl_knr_check(L, Ids, Ds) :- ccl_c_at_least(99), findall(N, ( member(N, Ids), \+ memberchk(var(N, _, _), Ds) ), Ns0), Ns0 \== [], !, reverse(Ns0, Ns), ccl_here(F, _),
    forall(member(N, Ns), ccl_refuse_on(F, L, ['parameter ''', N, ''' was not declared, defaults to ''int''; ISO C99 and later do not support implicit int [-Wimplicit-int]'])).
ccl_knr_check(_, _, _).
ccl_knr_decls(Env, Ds) --> ccl_decl_specs(Env, param, _, B), ccl_init_declarators(Env, B, D1), ccl_p(';'), !, ccl_knr_decls(Env, D2), { append(D1, D2, Ds) }.
ccl_knr_decls(_, []) --> [].
%% the types of the prototype before the definition, one for each name, none where there is none
ccl_knr_proto(Name, Ids, Ts) :- atom(Name), catch(ccl_gdeclared(Name, T0), _, fail), catch(ccl_resolve_type(T0, fn(_, Ps, V)), _, fail), V \== q(false, [noproto]), is_list(Ps), length(Ids, N), length(Ps, N), !,
    findall(T, ( member(P, Ps), arg(1, P, T) ), Ts).
ccl_knr_proto(_, Ids, Ts) :- findall(none, member(_, Ids), Ts).
ccl_knr_params([], _, _, _, [], [], []).
ccl_knr_params([N|Ns], Ds, [P0|Ps0], L, [P|Ps], [param(T, N)|Ss], Pre) :- ( memberchk(var(N, T0, _), Ds) -> ccl_knr_adjust(T0, T) ; T = base([], [int]) ),
    (   ccl_knr_promoted(T, PT), \+ ( P0 \== none, ccl_redef_obj_compat(P0, T) )
    ->  atom_concat('$knr.', N, HN), P = param(PT, HN), Pre = [declaration(L, none, T, [var(N, T, cast(T, id(HN)))])|Pre1]
    ;   P = param(T, N), Pre = Pre1 ),
    ccl_knr_params(Ns, Ds, Ps0, L, Ps, Ss, Pre1).
ccl_knr_adjust(arr(_, E), ptr([], E)) :- !.     % an array parameter is the pointer it decays to, as in a prototype
ccl_knr_adjust(T, T).
%% the type that the default argument promotions give a narrow one (C17 6.3.1.1/2, 6.5.2.2/6)
ccl_knr_promoted(T, PT) :- catch(ccl_resolve_type(T, base(_, S)), _, fail), is_list(S), ( memberchk(float, S), \+ memberchk('_Complex', S) -> PT = base([], [double]) ; ( memberchk(char, S) ; memberchk(short, S) ; memberchk('_Bool', S) ; memberchk(bool, S) ) -> PT = base([], [int]) ).
ccl_declared_names([], []).
ccl_declared_names([var(N, _, _)|Ds], [N|Ns]) :- ccl_declared_names(Ds, Ns).

%% ---- declaration specifiers -------------------------------------------------
%% Scope is file or block: at file scope `name * x;' is a declaration, so an
%% unknown name before `*' is taken as a type there; `name x;' is one anywhere.
ccl_decl_specs(Env, Scope, Sto, base(Quals, Specs)) -->
    { ccl_run_notes_start(Scope), ccl_tagdeps_open(TD0) }, ccl_comma_here(T0), ccl_specs(Env, Scope, [], [], [], Sto0, Quals0, Specs), ccl_comma_here(T1),   % a cleanup's and a constructor's notes start empty (1.6.8)
    { Specs \== [], ( Quals0 == [] -> true ; ccl_qual_check(Quals0, Specs, Scope, T0, T1) ), ( Sto0 == [], \+ memberchk(thread_local, Quals0), \+ ( Scope == param, memberchk(constexpr, Quals0) ) -> true ; ccl_sto_check(Scope, T0, T1, Specs) ), ccl_spec_combo(Specs), ccl_bitint_spec_check(Specs), ccl_float128_spec_check(Specs), ccl_decimal_spec_check(Scope, Specs), ( Sto0 == [] -> Sto = none ; ccl_sto_pick(Sto0, Sto) ), ccl_as_take(base(Quals0, Specs), base(Quals0a, _)), ccl_lead_layout(Scope, Quals0a, QualsL), ccl_tagdeps_close(TD0, QualsL, Quals), ccl_noreturn_spec(Sto0), ccl_run_notes_aside(Scope), ( Scope == member -> nb_setval('$ccl_sto_words', Sto0) ; Scope == file -> b_setval('$ccl_file_sto_words', Sto0) ; true ) }.
%% THE SPECIFIERS THAT MAKE NO TYPE (1.6.196; C17 6.7.2/2, [dcl.type]/2; clang's DeclSpec::SetTypeSpecType, SetTypeSpecWidth, SetTypeSpecSign and Finish): `int int x;', `char int', `long short',
%% `signed unsigned' are `cannot combine with previous 'int' declaration specifier', `unsigned double' `'double' cannot be signed or unsigned', `short double' and `long long double' `'short double' is
%% invalid'. Each was taken, one of the words deciding the type
ccl_spec_combo([_]) :- !.
ccl_spec_combo(Ss) :- ( nb_current('$ccl_lib_unit', yes) ; memberchk(auto, Ss) ; member(X, Ss), \+ ccl_spec_part(X, _) ), !.
ccl_spec_combo(Ss) :- ccl_spec_states(Ss, st(none, none, none), W), ( W = ok -> true ; ccl_refuse(W) ).
ccl_spec_states([], st(T, Wd, Sg), W) :- !,
    (   Sg \== none, T \== none, \+ memberchk(T, [int, char, '__int128', wchar_t, '_BitInt']) -> W = ['\'', T, '\' cannot be signed or unsigned']
    ;   Wd \== none, T \== none, T \== int, \+ ( Wd == long, T == double ) -> W = ['\'', Wd, ' ', T, '\' is invalid']
    ;   W = ok ).
ccl_spec_states([X|Xs], st(T0, W0, G0), W) :- ccl_spec_part(X, P),
    (   P = type(T) -> ( T0 == none -> ccl_spec_states(Xs, st(T, W0, G0), W) ; W = ['cannot combine with previous \'', T0, '\' declaration specifier'] )
    ;   P = width(Wd) -> ( W0 == none -> ccl_spec_states(Xs, st(T0, Wd, G0), W) ; Wd == long, W0 == long -> ccl_spec_states(Xs, st(T0, 'long long', G0), W) ; Wd == W0 -> ccl_spec_states(Xs, st(T0, W0, G0), W) ; W = ['cannot combine with previous \'', W0, '\' declaration specifier'] )
    ;   P = sign(G) -> ( ( G0 == none ; G0 == G ) -> ccl_spec_states(Xs, st(T0, W0, G), W) ; W = ['cannot combine with previous \'', G0, '\' declaration specifier'] )
    ;   ccl_spec_states(Xs, st(T0, W0, G0), W) ).
ccl_spec_part(X, type(X)) :- memberchk(X, [void, char, int, float, double, '_Bool', bool, '__int128', char16_t, char32_t, wchar_t, char8_t]), !.
ccl_spec_part(X, width(X)) :- memberchk(X, [short, long]), !.
ccl_spec_part(X, sign(X)) :- memberchk(X, [signed, unsigned]), !.
ccl_spec_part('_Complex', other) :- !.
ccl_spec_part(typedef(_), type('type-name')) :- !.
ccl_spec_part(bitint(_), type('_BitInt')) :- !.
ccl_spec_part(X, type(K)) :- compound(X), functor(X, K, _), memberchk(K, [struct, union, enum]).
%% `restrict' AND `_Atomic' OF A TYPE THAT TAKES THEM NOT, C's (1.6.196; C17 6.7.3/2 and /3, 6.7.2.4/3): `restrict int x;' is `restrict requires a pointer or reference ('int' is invalid)', and
%% `_Atomic void', `_Atomic(int[3])', `_Atomic(const int)' `_Atomic cannot be applied to incomplete type 'void' ' and its kin, clang's words with their last blank. Each was taken
ccl_qual_check(Qs, Ss, Scope, T0, T1) :- ccl_lang(c), ( memberchk(restrict, Qs) ; memberchk('_Atomic', Qs) ), \+ nb_current('$ccl_lib_unit', yes), T = base([], Ss), catch(ccl_resolve_type(T, R), _, fail), T0 = [tok(_, _, L)|_], ccl_here(F, _), !,
    ( memberchk(restrict, Qs), R \= ptr(_, _), \+ ccl_qual_opaque(R) -> ccl_restrict_said(F, L, T, Scope, T0, T1) ; true ),
    ( memberchk('_Atomic', Qs), ccl_atomic_bad(T, R, K, A1) -> ccl_refuse_at(F, L, ['_Atomic cannot be applied to ', K, ' type \'', A1, '\' ']) ; true ).
ccl_qual_check(_, _, _, _, _).
%% ... at the word's own line, once a declarator, and with no type where the declaration declares a tag alone, `restrict struct S;' (1.6.196)
ccl_restrict_said(F, L0, T, Scope, T0, T1) :- length(T1, N1), ( append(_, [tok(_, restrict, L1)|T2], T0), length(T2, N2), N2 >= N1 -> L = L1, N = N2 ; L = L0, N = N1 ), !, ( memberchk(Scope, [file, block, member]) -> ccl_sto_declarators(T1, Ds) ; Ds = [one] ),
    (   Ds = [d(none, _, _)|_] -> ccl_refuse_on(F, L, ['restrict requires a pointer or reference'], left(N))
    ;   ccl_mf_text(T, A), forall(nth0(I, Ds, _), ccl_refuse_on(F, L, ['restrict requires a pointer or reference (\'', A, '\' is invalid)'], left(d(N, I)))) ).
ccl_qual_opaque(base(_, Ss)) :- member(S, Ss), compound(S), functor(S, F, _), memberchk(F, [typeof, typeof_expr, typedef, inst]).
ccl_atomic_bad(T, R, K, A) :- ( R = base(_, [void]) -> K = incomplete ; R = arr(_, _) -> K = array ; R = fn(_, _, _) -> K = function ; ccl_mf_incomplete(T) -> K = incomplete ; fail ), ccl_mf_text(T, A).
%% THE STORAGE WORDS OF A DECLARATION (1.6.196; C17 6.7.1/2 and /7, 6.7.4/2, 6.7.6.3/2, 6.8.5/3, 6.9/2, [dcl.stc]/1, [dcl.inline]/5; clang's DeclSpec::SetStorageClassSpec, Finish and
%% DiagnoseFunctionSpecifiers): `static extern int x;' is `cannot combine with previous 'static' declaration specifier' at the second word, `register int r;' and `auto int f(void);' at file scope
%% `illegal storage class on file-scoped variable' and `... on function', `static int g(void);' in a block `function declared in block scope cannot have 'static' storage class', `inline int x;' and
%% `_Noreturn int x;' `'inline' can only appear on functions', a parameter's `static' `invalid storage class specifier in function declarator', a C member's `type name does not allow storage class to
%% be specified'. Each was taken, one of the words deciding. The words are read off the specifiers' own tokens, and the declarators' kinds off those after them; the declaration goes on without the word
ccl_sto_check(_, _, _, _) :- ( nb_current('$ccl_lib_unit', yes) ; catch(b_getval('$ccl_in_ctext', yes), _, fail) ), !.
ccl_sto_check(Scope, T0, T1, Specs) :- ccl_sto_words_of(T0, T1, Ws), findall(w(W, L, N), ( member(w(W, L, N), Ws), ccl_sto_class(W) ), Cs), ccl_sto_combos(Cs, Ws), ccl_sto_declarators(T1, Ds0), ccl_sto_typed(Specs, T1, Ds0, Ds),
    findall(M-L-N, ( ( Cs = [C|_], X = C ; member(X, Ws), X = w(W, _, _), \+ ccl_sto_class(W) ), ccl_sto_fault(Scope, X, Cs, Ds, M, L, N) ), Es), ccl_here(F, _), forall(member(M-L-N, Es), ccl_refuse_on(F, L, [M], left(N))).
%% ... a plain name of a typedef of a function type is a function, `typedef int F(void); inline F f;'
ccl_sto_typed([typedef(N)], [tok(id, _, _)|_], [d(var, X, L)|Ds], [d(fn, X, L)|Ds]) :- catch(ccl_resolve_type(base([], [typedef(N)]), fn(_, _, _)), _, fail), !.
ccl_sto_typed(_, _, Ds, Ds).
ccl_sto_class(W) :- memberchk(W, [typedef, extern, static, auto, register, mutable]).
ccl_sto_words_of(T0, T1, []) :- ( T0 = [] ; T0 == T1 ), !.
ccl_sto_words_of([tok(p, O, _)|T], T1, Ws) :- memberchk(O, ['(', '[', '{']), !, ccl_scan_group(T, 1, R), ccl_sto_words_of(R, T1, Ws).
ccl_sto_words_of([tok(_, W0, L)|T], T1, Ws) :- ( ccl_sto_word_of(W0, W) -> length(T, N), Ws = [w(W, L, N)|Ws1] ; Ws = Ws1 ), ccl_sto_words_of(T, T1, Ws1).
ccl_sto_word_of(W, W) :- memberchk(W, [typedef, extern, static, register, mutable, inline, '_Noreturn', '_Thread_local', '__thread', constexpr]), !.
ccl_sto_word_of(auto, auto) :- ccl_lang(c), \+ ccl_c_at_least(23).
ccl_sto_word_of(thread_local, W) :- ( ccl_lang(cpp) -> W = 'thread_local' ; W = '_Thread_local' ).
ccl_sto_word_of(W0, inline) :- memberchk(W0, ['__inline', '__inline__']).
%% past the bracket that closes a group
ccl_scan_group([], _, []).
ccl_scan_group([tok(p, O, _)|T], D, R) :- memberchk(O, ['(', '[', '{']), !, D1 is D + 1, ccl_scan_group(T, D1, R).
ccl_scan_group([tok(p, O, _)|T], D, R) :- memberchk(O, [')', ']', '}']), !, ( D =:= 1 -> R = T ; D1 is D - 1, ccl_scan_group(T, D1, R) ).
ccl_scan_group([_|T], D, R) :- ccl_scan_group(T, D, R).
%% two storage classes, and a thread's object that is typedef's, auto's or register's
ccl_sto_combos([w(A, LA, NA)|Cs], Ws) :- !, ccl_here(F, _), forall(( member(w(B, L0, N0), Ws), ( memberchk(w(B, L0, N0), Cs), B \== A, P = A, L = L0, N = N0 ; memberchk(B, ['_Thread_local', '__thread', thread_local]), memberchk(A, [typedef, auto, register]), ( N0 > NA -> P = B, L = LA, N = NA ; P = A, L = L0, N = N0 ) ) ),   % at the later of the two
    ccl_refuse_on(F, L, ['cannot combine with previous \'', P, '\' declaration specifier'], left(N))).
ccl_sto_combos(_, _).
%% each declarator's kind, fn or var, its name and its line; d(none, _, _) where the specifiers stand alone. A name bound to a register by GNU's asm is asm
ccl_sto_declarators([tok(p, ';', L)|_], [d(none, none, L)]) :- !.
ccl_sto_declarators(T, Ds) :- ccl_sto_declarator(T, K, N, L, R), ( ccl_sto_next(R, As, R1) -> true ; As = no, R1 = [] ), ( As == yes -> D = d(asm, N, L) ; D = d(K, N, L) ), Ds = [D|Ds1], ( R1 = [_|_] -> ccl_sto_declarators(R1, Ds1) ; Ds1 = [] ).
ccl_sto_declarator([tok(id, G, _), tok(p, '(', _)|T], K, N, L, R) :- ccl_gnu_word(G), !, ccl_scan_group(T, 1, R0), ccl_sto_declarator(R0, K, N, L, R).
ccl_sto_declarator([tok(p, O, _)|T], K, N, L, R) :- memberchk(O, ['*', '&', '&&']), !, ccl_sto_declarator(T, K, N, L, R).
ccl_sto_declarator([tok(kw, Q, _)|T], K, N, L, R) :- ccl_qualifier(Q), !, ccl_sto_declarator(T, K, N, L, R).
ccl_sto_declarator([tok(p, '(', _), tok(id, N, L), tok(p, ')', _), tok(p, '(', _)|T], fn, N, L, R) :- !, ccl_scan_group(T, 1, R).   % `inline void (f)(void) { }'
ccl_sto_declarator([tok(p, '(', _)|T], fn, N, L, R) :- ccl_sto_declarator(T, K, N, L, _), K == fn, !, ccl_scan_group(T, 1, R).   % `inline void (*f(void))(int);'
ccl_sto_declarator([tok(id, N, L), tok(p, '(', _)|T], fn, N, L, T1) :- T = [A|T2], ( ccl_lang(c) ; A = tok(p, ')', _) ; A = tok(kw, W, _), ( ccl_basic_type(W) ; ccl_qualifier(W) ), T2 = [B|_], B \= tok(p, '(', _) ), !, ccl_scan_group(T, 1, T1).
ccl_sto_declarator([tok(K0, N, L)|T], var, N1, L, T) :- ( K0 == id -> N1 = N ; N1 = none ).
%% past a declarator's end, its `,' or the declaration's; As, whether an asm label stands on the way
ccl_sto_next([], no, []).
ccl_sto_next([tok(p, O, _)|_], no, []) :- memberchk(O, [';', '{']), !.
ccl_sto_next([tok(p, ',', _)|T], no, T) :- !.
ccl_sto_next([tok(p, '=', _), tok(p, '{', _)|T], As, R) :- !, ccl_scan_group(T, 1, R0), ccl_sto_next(R0, As, R).
ccl_sto_next([tok(p, O, _)|T], As, R) :- memberchk(O, ['(', '[']), !, ccl_scan_group(T, 1, R0), ccl_sto_next(R0, As, R).
ccl_sto_next([tok(_, W, _)|T], As, R) :- memberchk(W, [asm, '__asm__', '__asm']), !, As = yes, ccl_sto_next(T, _, R).
ccl_sto_next([_|T], As, R) :- ccl_sto_next(T, As, R).
%% one word's fault by its scope and its declarators
ccl_sto_fault(param, w(W, L, N), _, _, M, L, N) :- !, ccl_param_sto_word(W, M).
ccl_sto_fault(member, w(W, L, N), _, _, M, L, N) :- ccl_lang(c), !, ( memberchk(W, [inline, '_Noreturn']) -> M = 'type name does not allow function specifier to be specified' ; M = 'type name does not allow storage class to be specified' ).
ccl_sto_fault(member, w(W, L, N), Cs, Ds, M, L, N) :- !, ( memberchk(W, [extern, register]) -> M = 'storage class specified for a member declaration' ; W == inline, Cs == [], Ds = [d(var, _, _)|_] -> M = '\'inline\' can only appear on functions and non-local variables' ).
ccl_sto_fault(file, w(W, L, N), _, Ds, M, L1, N1) :- memberchk(W, [auto, register]), !, nth0(I, Ds, d(K, _, LD)), memberchk(K, [fn, var]), !, ( K == fn -> M = 'illegal storage class on function', L1 = L, N1 = N ; M = 'illegal storage class on file-scoped variable', L1 = LD, N1 = d(N, I) ).   % the first alone: clang takes the word away after it
ccl_sto_fault(block, w(W, L, N), _, Ds, M, L, N) :- memberchk(W, [static, auto, register]), !, ( W == static -> member(d(fn, _, _), Ds), M = 'function declared in block scope cannot have \'static\' storage class' ; memberchk(d(fn, _, _), Ds), M = 'illegal storage class on function' ).
ccl_sto_fault(block, w(inline, L, N), Cs, [d(K, X, _)|_], M, L, N) :- ccl_lang(cpp), Cs \= [w(typedef, _, _)|_], K \== none, !, atomic_list_concat(['inline declaration of \'', X, '\' not allowed in block scope'], M).
ccl_sto_fault(S, w(W, L, N), Cs, Ds, M, L, d(N, I)) :- memberchk(S, [file, block]), memberchk(W, [inline, '_Noreturn']), !, nth0(I, Ds, d(K, _, _)), ( Cs = [w(typedef, _, _)|_] -> true ; K == none -> true ; K == var, ( W == '_Noreturn' ; ccl_lang(c) ) ), ccl_param_sto_word(W, M).   % once a declarator
ccl_sto_fault(S, w(W, L, N), _, [d(fn, _, _)|_], M, L, N) :- memberchk(S, [file, block]), memberchk(W, ['_Thread_local', '__thread', thread_local]), ccl_param_sto_word(W, M).
%% A _BitInt'S WIDTH (1.6.57; C23 6.7.2.1/3, a constraint): at least 1 for an unsigned one and 2 for a signed one, at most
%% BITINT_MAXWIDTH -- 128 on both arm64 machines and 8388608 on x86-64, the predefined macro's value (pp_predef/3) -- in
%% clang's words. `unsigned _BitInt(0)' reached LLVM as `i0', which it refused, and one past 128 bits on arm64 was lowered
%% where clang refuses it. A width that is no constant here is the lowering's
ccl_bitint_spec_check(S) :- memberchk(bitint(E), S), catch(ccl_const_eval(E, W), _, fail), integer(W), !,
    ( memberchk(unsigned, S) -> K = unsigned, Min = 1 ; K = signed, Min = 2 ),
    ( catch(pp_arch(arm64), _, fail) -> Max = 128 ; Max = 8388608 ),
    (   W < Min -> ccl_refuse([K, ' _BitInt must have a bit size of at least ', Min])
    ;   W > Max -> ccl_refuse([K, ' _BitInt of bit sizes greater than ', Max, ' not supported'])
    ;   true ).
ccl_bitint_spec_check(_).
%% GNU'S __float128 IS x86-64 LINUX'S ALONE (1.6.96), as clang 23 takes it: on arm64 and on Apple's machines it is refused in
%% clang's words, at the declaration (pp_predef/3 gives __FLOAT128__ and __SIZEOF_FLOAT128__ to the one target)
ccl_float128_spec_check(S) :- memberchk('__float128', S), \+ ccl_float128_target, !, ccl_refuse(['__float128 is not supported on this target']).
ccl_float128_spec_check(_).
%% C23'S DECIMAL FLOATING TYPES IN C++ (1.6.97) are clang++'s `GNU decimal type extension not supported' in the program's own text
ccl_decimal_spec_check(Sc, S) :- ccl_lang(cpp), ( memberchk('_Decimal32', S) ; memberchk('_Decimal64', S) ; memberchk('_Decimal128', S) ), nb_getval('$ccl_file', F), ccl_prog_file(F), !, ( Sc == block -> ccl_refuse(['expected expression']) ; ccl_refuse(['GNU decimal type extension not supported']) ).   % a block's: clang++ reads an expression there
ccl_decimal_spec_check(_, _).
ccl_float128_target :- catch(pp_arch(x86_64), _, fail), catch(pp_os(linux), _, fail), !.
%% AN ATTRIBUTE AMONG THE DECLARATION SPECIFIERS IS EVERY DECLARATOR'S (0.203; GCC's manual, Attribute Syntax: it relates to the
%% declaration as a whole, as clang reads it): its `aligned' joins the qualifiers, as `_Alignas' does, and a member's `packed'
%% too; a variable's `packed' means nothing. It was the first declarator's: `__attribute__((aligned(16))) int a, b;' aligned a alone
%% A MEMBER'S note stays where its specifiers are read (0.205): C++'s member rules read them, fail and read them again, and a note
%% cleared on the first try left `struct A { char c; __attribute__((aligned(16))) int i; };' with i at 4, where clang lays it at
%% 16; its declarator takes it (ccl_layout_take/2, a qualifier once) and each member starts afresh (ccl_members//2)
ccl_lead_layout(Scope, Q0, Q) :- memberchk(Scope, [file, block, member]), !,
    ( nb_current('$ccl_galign', E), E \== none -> Q1 = [aligned(E)|Q0] ; Q1 = Q0 ),
    ( Scope == member, nb_current('$ccl_packed', yes) -> Q = [packed|Q1] ; Q = Q1 ), ( Scope == member -> true ; ccl_layout_clear ).
ccl_lead_layout(_, Q, Q).
%% THE NOTES OF A CLEANUP AND OF A CONSTRUCTOR (1.6.8), each a backtrackable global of a compound (the findings about the
%% neighbours: cocolog answers an atomic value of a backtrackable global as the global's own cell): '$ccl_cleanup' cl(none)
%% or cl(c(Ts, L)), the attribute's tokens and line, and '$ccl_inits' i([init(K, P, L)...]), a declarator's own; the
%% specifiers' own, set aside at their end for every declarator of the declaration, '$ccl_cleanup_spec' and
%% '$ccl_inits_spec'; and the cleanups of one declaration's declarators in their order, '$ccl_cleanups' cs([N-C...]). A
%% type name's specifiers keep them as they are
ccl_run_notes_start(typename) :- !.
ccl_run_notes_start(_) :- nb_current('$ccl_run_lead', R), R \== none, !, b_setval('$ccl_run_lead', none), ccl_run_notes_put(R).   % C++'s leading attribute, read before the item (ccl_external/3): its notes the item's
ccl_run_notes_start(_) :- ccl_run_notes_reset.
ccl_run_notes_reset :- b_setval('$ccl_cleanup', cl(none)), b_setval('$ccl_inits', i([])), b_setval('$ccl_gattrs', []).
ccl_run_notes_aside(Scope) :- memberchk(Scope, [file, block, member]), !,
    ( nb_current('$ccl_cleanup', C) -> true ; C = cl(none) ), b_setval('$ccl_cleanup_spec', C),
    ( nb_current('$ccl_inits', I) -> true ; I = i([]) ), b_setval('$ccl_inits_spec', I),
    ( nb_current('$ccl_gattrs', G) -> true ; G = [] ), b_setval('$ccl_gattrs_spec', G), ccl_run_notes_reset.   % GCC's weak, alias and section too (1.6.40)
ccl_run_notes_aside(_).
ccl_run_notes_saved(r(C, I)) :- ( nb_current('$ccl_cleanup', C) -> true ; C = cl(none) ), ( nb_current('$ccl_inits', I) -> true ; I = i([]) ).
ccl_run_notes_put(r(C, I)) :- b_setval('$ccl_cleanup', C), b_setval('$ccl_inits', I).
%% several storage words (`static inline constexpr'): the one that decides where the thing lives
ccl_sto_pick(Ss, S) :- member(S, [typedef, static, extern, virtual, explicit, friend, mutable, register, auto, inline, '_Noreturn']), memberchk(S, Ss), !.
ccl_sto_pick([S|_], S).
ccl_atomic_spec(T, _, _) :- ccl_lang(c), \+ nb_current('$ccl_lib_unit', yes), catch(ccl_resolve_type(T, R), _, fail), ( T = base(Q, _), member(X, Q), memberchk(X, [const, volatile, restrict]) -> K = qualified, ccl_mf_text(T, A) ; T \= base(_, _), ccl_atomic_bad(T, R, K, A) ), !, ccl_here(F, L), ccl_refuse_at(F, L, ['_Atomic cannot be applied to ', K, ' type \'', A, '\' ']).
ccl_atomic_spec(base(Q, Sp), S0, S1) :- Q == [], !, append(Sp, S0, S1).
ccl_atomic_spec(T, S0, [typeof(T)|S0]).                                                        % a pointer or a qualified type: taken whole, as `typeof' takes one

%% ONE LOOK FIRST (0.187): the specifiers end where the next token begins none, and the twenty-seven clauses below
%% are asked only where it can begin one. A specifier begins with a keyword, an identifier, `::' or `[' (ccl_qname//3,
%% ccl_gnu_attr//0); after a type (S0 not []) it is one of the words of ccl_spec_word/1 and ccl_spec_kw/1, each a
%% clause's below -- a clause that takes a new word adds it there. Every call that ended the specifiers tried the
%% clauses one after another: 251,025 calls and 1.35 s of their own in a read of <thread>'s flattened text, 0.79 s with
%% the look. The farthest line is noted where a clause's test of the token noted it (ccl_far/1).
ccl_specs(_, _, St, Q0, S0, St, Q, S, T0, T0) :- ccl_specs_done(T0, S0), !, reverse(Q0, Q), reverse(S0, S).
ccl_specs(_, _, _, _, _, _, _, _, [tok(kw, '_Bool', L)|_], _) :- ccl_lang(cpp), nb_getval('$ccl_file', F), ccl_prog_file(F), \+ nb_current('$ccl_in_ctext', yes), !, ccl_far(L), ccl_refuse(['unknown type name \'_Bool\'']).   % C's `_Bool' is no word of C++'s (1.6.97), as clang++ reads the program's text
ccl_specs(Env, Sc, St0, Q0, S0, St, Q, S, [tok(kw, K, L)|T1], T) :- ccl_spec_fast(K, How), !, ccl_far(L), ccl_specs_fast(How, K, Env, Sc, St0, Q0, S0, St, Q, S, T1, T).   % a storage word, a qualifier, a basic type: its action at once (0.188)
ccl_specs(Env, Sc, St0, Q0, [], St, Q, S) --> ccl_cpp, ccl_id(N), ccl_p('...'), ccl_p('['), !, ccl_expr(I), ccl_p(']'), ccl_specs(Env, Sc, St0, Q0, [pack_index(N, I)], St, Q, S).   % C++26's PACK INDEXING as a type, `Ts...[0]': the desugaring picks the element once the pack is bound
ccl_specs(Env, Sc, St0, Q0, [], St, Q, S) --> ccl_cpp, ccl_qname_ahead(auto), { G = genv }, ccl_qname(G, type, C0), { ccl_concept_name(C0, C, As) }, ccl_kw(auto), !, ccl_specs(Env, Sc, St0, [constrained(C, As)|Q0], [auto], St, Q, S).   % KEPT as a qualifier (0.93): the desugaring checks the deduced type against it   % C++20: a CONSTRAINED auto, `__integer_like auto f()', `std::integral auto x': the auto to deduce, its concept dropped (a template's name before `auto' is a concept)
ccl_specs(Env, Sc, St0, Q0, [], St, Q, S, T0, T) :- memberchk(typedef, St0), T0 = [tok(id, _, _), tok(Kn, Nx, _)|_], ( Kn == id ; Kn == p, memberchk(Nx, ['*', '&', '&&']) ), ccl_cpp_unknown_type(type, N, T0, T1), !, ccl_specs(Env, Sc, St0, Q0, [typedef(N)], St, Q, S, T1, T).   % C++: A TYPEDEF OF A NAME THAT NOTHING DECLARES is that name's type (1.6.68), `typedef U *P;' in a block, which the desugaring refuses in clang++'s words, `unknown type name 'U''; the read gave up at the item
ccl_specs(Env, Sc, St0, Q0, [], St, Q, S, T0, T) :- T0 = [tok(id, V, _)|_], \+ ccl_spec_word(V), !, ccl_specs_type(Env, Sc, St0, Q0, St, Q, S, T0, T).   % a type's name of one word: the clauses that take the words of ccl_spec_word/1 passed over (0.188)
ccl_specs(Env, Sc, St0, Q0, [], St, Q, S) --> ccl_cpp, ccl_kw(auto), !, ccl_specs(Env, Sc, St0, Q0, [auto], St, Q, S).   % C++: auto is a type to deduce (C's storage class it is not)
ccl_specs(Env, Sc, St0, Q0, S0, St, Q, S) --> ccl_cpp, ccl_kw(constexpr), !, ccl_specs(Env, Sc, St0, [const, constexpr|Q0], S0, St, Q, S).   % ... AND THE MARKER beside the const (0.95): a FUNCTION's constexpr is no const on its result, and the declarator's fold (ccl_constexpr_fold) takes the const back where the declarator makes a function   % IN C++ TOO (0.79; BEFORE the qualifier clause below, which would take the word): a constexpr OBJECT is a const one; read as a qualifier of its own, `inline constexpr piecewise_construct_t piecewise_construct' carried `constexpr' in its TYPE, and `is_same<__remove_const_ref_t<decltype(piecewise_construct)>, piecewise_construct_t>' was false -- libc++'s key extraction for a map's piecewise emplace fell to its fallback
ccl_specs(Env, Sc, St0, Q0, S0, St, Q, S) --> ccl_kw('_Thread_local'), !, ccl_specs(Env, Sc, St0, [thread_local|Q0], S0, St, Q, S).          % C11's spelling
ccl_specs(Env, Sc, St0, Q0, S0, St, Q, S) --> ccl_id('__thread'), !, ccl_specs(Env, Sc, St0, [thread_local|Q0], S0, St, Q, S).               % ... and GCC's (1.6.83), which was a syntax error
ccl_specs(Env, Sc, St0, Q0, S0, St, Q, S) --> ccl_cpp, ccl_kw(thread_local), !, ccl_specs(Env, Sc, St0, [thread_local|Q0], S0, St, Q, S).   % C++11's
ccl_specs(Env, Sc, St0, Q0, S0, St, Q, S) --> ccl_kw(auto), !, ccl_specs(Env, Sc, [auto|St0], Q0, S0, St, Q, S).   % C's storage word (C, or after a type in C++); the other storage words take the one look (ccl_spec_fast/2)
ccl_specs(Env, Sc, St0, Q0, S0, St, Q, S) --> ccl_kw('_Atomic'), ccl_p('('), ccl_type_name(Env, T), ccl_p(')'), !,   % C11's `_Atomic(T)' (6.7.2.4): the type's specifiers under the qualifier (0.99; <stdatomic.h>'s typedefs are written so)
    { ccl_atomic_spec(T, S0, S1) }, ccl_specs(Env, Sc, St0, ['_Atomic'|Q0], S1, St, Q, S).
ccl_specs(Env, Sc, St0, Q0, S0, St, Q, S) --> ccl_kw('_Atomic'), !, ccl_specs(Env, Sc, St0, ['_Atomic'|Q0], S0, St, Q, S).   % the qualifier, no `(' after it; the other qualifiers take the one look
ccl_specs(Env, Sc, St0, Q0, [], St, Q, S, [tok(id, own, _), tok(p, '(', _), tok(id, F, _), tok(p, ')', _), tok(K, V, L)|T1], T) :- memberchk(K, [id, kw]), !,   % `own(fn)' AT AN OWNER'S DECLARATION NAMES ITS RELEASE (1.6.138; the owner's decision of 2026-12-14):
    ccl_specs(Env, Sc, St0, [release(F), own|Q0], [], St, Q, S, [tok(K, V, L)|T1], T).   % `static own(fclose) FILE *files[2];', a type's word after it -- `int own(int x)' has its type before; the store, the drain and a hand release call fn (ck_release_of/2)
ccl_specs(_, _, _, _, _, _, _, _, [tok(id, own, L), tok(p, P, _)|T], _) :- ccl_own_name_next(P, T), !, ccl_own_named(L).   % `own' where only a name stands (0.306)
ccl_specs(Env, Sc, St0, Q0, S0, St, Q, S) --> ccl_id(own), !, ccl_specs(Env, Sc, St0, [own|Q0], S0, St, Q, S).   % the safe part's owner
ccl_specs(Env, Sc, St0, Q0, S0, St, Q, S) --> { catch(b_getval('$ccl_in_ctext', yes), _, fail) }, ccl_id(read_first), !, ccl_specs(Env, Sc, St0, [read_first|Q0], S0, St, Q, S).   % A PARAMETER THAT ITS FUNCTION READS BEFORE IT REPLACES A FIELD (1.6.138; the owner's decision of 2026-12-14): a macro file's C text alone writes the mark, which the safe part reads (ck_read_first_param/2)
%% C23 SPELLS AS KEYWORDS what C17 left to <stdbool.h> and the underscores; the lexer's keyword tables are
%% the language's, not the level's (they are the native lexer's too, and k84 compares the two), so the level
%% is read here instead: at -std=c23 these identifiers are the keywords C23 made them.
ccl_specs(Env, Sc, St0, Q0, S0, St, Q, S) --> ccl_c23, ccl_id(bool), !, ccl_specs(Env, Sc, St0, Q0, [bool|S0], St, Q, S).
ccl_specs(Env, Sc, St0, Q0, S0, St, Q, S) --> ccl_c23, ccl_id(constexpr), !, ccl_specs(Env, Sc, St0, [const, constexpr|Q0], S0, St, Q, S).   % a constexpr OBJECT is a const one whose value folds (ccl_note_own_constant)
ccl_specs(Env, Sc, St0, Q0, S0, St, Q, S) --> ccl_c23, ccl_id(thread_local), !, ccl_specs(Env, Sc, St0, [thread_local|Q0], S0, St, Q, S).   % A QUALIFIER, not the storage word (0.93): `static _Thread_local' has both, and the storage slot holds one; the lowering reads it (ir_tls)
%% C23's BIT-PRECISE INTEGER, `_BitInt(N)', which clang offers in C++ too and libc++ writes in its bit algorithms
%% (`template <int _Np> _BitInt(_Np) abs(_BitInt(_Np) __x)'). READ as the specifier it is; nothing lowers one yet,
%% and a program that uses one is refused by name where it is used rather than stopping the header at its line.
ccl_specs(Env, Sc, St0, Q0, S0, St, Q, S) --> ccl_id('_BitInt'), ccl_p('('), ccl_expr(N), ccl_p(')'), !, { nb_setval('$ccl_bitint_read', yes) }, ccl_specs(Env, Sc, St0, Q0, [bitint(N)|S0], St, Q, S).
%% THE GNU SPELLINGS of the keywords, which Apple's SDK writes and clang takes as the words themselves:
%% `typedef __signed char __int8_t;' in <sys/_types/_int8_t.h> stopped the reader at <iostream>'s 170th line, the
%% double underscore being a spelling and not a word of its own. Read HERE rather than in the lexer, since the
%% keyword tables are the LANGUAGE's and both lexers share them token for token (k84).
ccl_specs(Env, Sc, St0, Q0, S0, St, Q, S) --> ccl_peek(id, V), { ccl_gnu_word(V, K) }, !, ccl_id(_), ccl_gnu_spec(Env, Sc, K, St0, Q0, S0, St, Q, S).
ccl_specs(Env, Sc, St0, Q0, S0, St, Q, S) --> ccl_lex_point(R0), ccl_struct_spec(Env, T), !, ccl_after_def(T, R0), ccl_specs(Env, Sc, St0, Q0, [T|S0], St, Q, S).   % a definition that no `;' ends (1.6.87, ccl_after_def/4)
ccl_specs(Env, Sc, St0, Q0, S0, St, Q, S) --> ccl_lex_point(R0), ccl_enum_spec(T), !, ccl_after_def(T, R0), ccl_specs(Env, Sc, St0, Q0, [T|S0], St, Q, S).
ccl_specs(Env, Sc, St0, Q0, S0, St, Q, S) --> ccl_id('_Alignas'), ccl_p('('), ccl_align_arg(E), ccl_p(')'), !, ccl_specs(Env, Sc, St0, [aligned(E)|Q0], S0, St, Q, S).   % `_Alignas(16) int x', `_Alignas(T)' ON AN OBJECT is KEPT as the qualifier aligned(E) (0.99; the layout, the alloca and the global read it), where it was dropped with the attributes
ccl_specs(Env, Sc, St0, Q0, S0, St, Q, S) --> ccl_c23, ccl_id(alignas), ccl_p('('), ccl_align_arg(E), ccl_p(')'), !, ccl_specs(Env, Sc, St0, [aligned(E)|Q0], S0, St, Q, S).
ccl_specs(Env, Sc, St0, Q0, S0, St, Q, S) --> ccl_cpp, ccl_kw(alignas), ccl_p('('), ccl_align_arg(E), ccl_p(')'), !, ccl_specs(Env, Sc, St0, [aligned(E)|Q0], S0, St, Q, S).
ccl_specs(Env, Sc, St0, Q0, [], St, Q, S) --> { ccl_specs_begun(Q0, St0), ccl_prog_text }, ccl_line(AL), ccl_peek_brackets, !, ccl_brackets_misplaced(AL), ccl_type_attrs(none), ccl_specs(Env, Sc, St0, Q0, [], St, Q, S).   % before one, after a qualifier or a storage word (1.6.196)
ccl_specs(Env, Sc, St0, Q0, S0, St, Q, S) --> { S0 \== [] }, ccl_peek_brackets, !, ccl_type_attrs(spec), ccl_specs(Env, Sc, St0, Q0, S0, St, Q, S).   % the brackets' after a type specifier (1.6.196)
ccl_specs(Env, Sc, St0, Q0, S0, St, Q, S) --> ccl_gnu_attr, !, ccl_specs(Env, Sc, St0, Q0, S0, St, Q, S).
ccl_specs(Env, Sc, St0, Q0, S0, St, Q, S) --> ccl_typeof(T), !, ccl_specs(Env, Sc, St0, Q0, [T|S0], St, Q, S).
ccl_specs(Env, Sc, St0, Q0, [], St, Q, S) --> ccl_cpp, ccl_kw(decltype), ccl_p('('), ccl_kw(auto), !, ccl_p(')'), ccl_specs(Env, Sc, St0, [decltype_auto|Q0], [auto], St, Q, S).   % `decltype(auto)' IS `auto' MARKED (0.132): deduced as the first return's or the initializer's decltype ([dcl.type.auto.deduct]/5), never decayed -- read as a plain `auto', join_view's `[&]() -> decltype(auto) { return *__get_outer(); }' returned a COPY of the inner vector, and the iterator's end test compared with the copy's end for ever
ccl_specs(Env, Sc, St0, Q0, [], St, Q, S) --> ccl_specs_type(Env, Sc, St0, Q0, St, Q, S).
ccl_specs(_, _, St, Q0, S0, St, Q, S) --> { S0 \== [] }, [], { reverse(Q0, Q), reverse(S0, S) }.
%% A RECORD'S OR AN ENUMERATION'S DEFINITION THAT NO `;' ENDS (1.6.87; clang's Parser::isValidAfterTypeSpecifier, C17 6.7/1):
%% a basic type's word after its `}', or a qualifier's, a storage class's or a function specifier's word and then one, is the
%% next declaration's, and in C++ a `}' ends the class around it -- `struct S { int a; }' and then `int main(void)', `enum E
%% { A }' and then `typedef int T;': clang's `expected ';' after struct' (`union', `class', `enum') at the line of the
%% definition's last token, where the two declarations' specifiers were read as one and the program built
ccl_after_def(T, R0, S, [tok(p, ';', L)|S]) :- ccl_after_def_key(T, W), S = [N1|Ns], ccl_after_def_bad(N1, Ns), !, ccl_after_def_last(R0, S, L), ccl_here(F, _), ccl_refuse_on(F, L, ['expected \';\' after ', W]).   % ... and the read goes on as if it stood there, as clang's does (1.6.196)
ccl_after_def(_, _, S, S).
ccl_after_def_key(T, W) :- compound(T), T =.. [K|As], ( K == class -> As = [W, _, _, Ms] ; memberchk(K-W, [struct-struct, union-union, enum-enum, enum_class-enum]), As = [_, Ms] ), Ms \== none, !.
ccl_after_def_bad(tok(kw, W, _), _) :- ccl_after_def_type(W), !.
ccl_after_def_bad(tok(kw, W, _), [tok(kw, W2, _)|_]) :- memberchk(W, [const, volatile, restrict, '_Atomic', inline, virtual, friend, static, extern, typedef, register, auto, mutable, thread_local, '_Thread_local', constexpr, consteval, constinit]), ccl_after_def_type(W2), !.
ccl_after_def_bad(tok(p, '}', _), _) :- ccl_lang(cpp), !.   % C takes a missing `;' at the end of a record's members, as clang does (an extension, its warning)
ccl_after_def_type(W) :- memberchk(W, [short, long, '__int64', '__int128', signed, unsigned, '_Complex', '_Imaginary', void, char, wchar_t, char8_t, char16_t, char32_t, int, '_ExtInt', '_BitInt', '__bf16', float, double, '_Float16', '__float128', '__ibm128', bool, '_Bool', '_Decimal32', '_Decimal64', '_Decimal128', class, struct, union, enum]), !.
ccl_after_def_last([T|Ts], S, L) :- ( Ts == S -> arg(3, T, L) ; ccl_after_def_last(Ts, S, L) ).
ccl_specs_done(T, S0) :- ( T == [] -> true ; nonvar(T), T = [tok(K, V, L)|_], ccl_specs_done_(K, V, L, S0) ).
ccl_specs_done_(p, V, _, _) :- !, V \== '::', V \== '['.
ccl_specs_done_(id, V, L, S0) :- !, S0 \== [], \+ ccl_spec_word(V), ccl_far(L).
ccl_specs_done_(kw, V, L, S0) :- !, S0 \== [], \+ ccl_spec_kw(V), ccl_far(L).
ccl_specs_done_(_, _, _, _).                                                                     % a literal, a directive: no specifier
ccl_spec_word(V) :- ( V == read_first -> catch(b_getval('$ccl_in_ctext', yes), _, fail) ; memberchk(V, [own, bool, constexpr, thread_local, '__thread', '_BitInt', '_Alignas', alignas]) -> true ; ccl_typeof_word(V) -> true ; ccl_gnu_word(V, _) -> true ; ccl_attr_word(V) ).
ccl_spec_kw(V) :- ( ccl_storage(V) -> true ; ccl_qualifier(V) -> true ; ccl_basic_type(V) -> true ; memberchk(V, [constexpr, '_Thread_local', thread_local, '_Atomic', struct, union, class, enum, alignas]) ).
%% A QUALIFIED NAME OF ONE IDENTIFIER (0.187): an identifier that neither `<' nor `::' follows is the whole name, an
%% atom, which is no compound name and no concept before `auto'; the two clauses that read a name only to test it
%% (the constrained `auto' of ccl_specs//8, the compound name of ccl_cpp_type//3) look at the token after it first.
%% They read every type name of one identifier twice before ccl_typedef_name//3 read it a third time.
ccl_qname_ahead(Why, S, S) :- ( nonvar(S), S = [tok(id, _, _)|T] -> nonvar(T), T = [tok(K, V, _)|_], ccl_qname_goes_on(K, V, Why) ; true ).
ccl_qname_goes_on(p, V, _) :- ( V == '<' -> true ; V == '::' ).
ccl_qname_goes_on(kw, auto, auto).
%% ONE LOOK AT THE KEYWORD AND AT A NAME (0.188): a storage word but `auto', a qualifier but `_Atomic' and `constexpr'
%% (each a clause's of its own above) and a basic type take their action at once, where a word went down the clauses
%% one after another to the one that took it, the fifteenth for `int'; and a type's name of one word, which no clause
%% between the constrained `auto' and the type's own takes (their words are ccl_spec_word/1's), goes to the type's
%% clauses (ccl_specs_type//7). No clause the look passes over can take the token, so the read is the same.
ccl_spec_fast(K, How) :- ( ccl_basic_type(K) -> How = s ; ccl_storage(K) -> K \== auto, How = st ; ccl_qualifier(K) -> K \== '_Atomic', K \== constexpr, How = q ).
ccl_specs_fast(s, K, Env, Sc, St0, Q0, S0, St, Q, S, T0, T) :- ccl_specs(Env, Sc, St0, Q0, [K|S0], St, Q, S, T0, T).
ccl_specs_fast(st, K, Env, Sc, St0, Q0, S0, St, Q, S, T0, T) :- ccl_specs(Env, Sc, [K|St0], Q0, S0, St, Q, S, T0, T).
ccl_specs_fast(q, K, Env, Sc, St0, Q0, S0, St, Q, S, T0, T) :- ccl_specs(Env, Sc, St0, [K|Q0], S0, St, Q, S, T0, T).
ccl_specs_type(Env, Sc, St0, Q0, St, Q, S) --> ccl_tmacro_spec(Env, T), !, ccl_specs(Env, Sc, St0, Q0, [T], St, Q, S).
ccl_specs_type(Env, Sc, St0, Q0, St, Q, S) --> ccl_cpp, ccl_cpp_type(Env, Sc, T), !, ccl_specs(Env, Sc, St0, Q0, [T], St, Q, S).
ccl_specs_type(Env, Sc, St0, Q0, St, Q, S) --> ccl_typedef_name(Env, Sc, N), !, ccl_specs(Env, Sc, St0, Q0, [typedef(N)], St, Q, S).
ccl_specs_type(_, _, St, Q0, St, Q, []) --> [], { reverse(Q0, Q) }.
%% A TYPE MACRO (0.261; CCLLIB.md's phases 0.2 and 0.4): in C, `vector<int>' -- a name N that a macro file's type_N/3
%% makes types of, then its arguments as C++ writes a template's: types and constant expressions, `>>' closing two lists
%% (ccl_targs//2). The instance is made once in the unit, at its first use (ccl_tmacro_instance/5): type_N(Args, Type,
%% Items) gives the instance's type and the items that define it, which stand at file scope before the item read now
%% (ccl_hoist/1), its functions linkonce (`define linkonce_odr', ccl_inst_linkonce/2), so that each unit that uses the
%% instance makes it and the link keeps one. A use met while its own instance is made is refused by name.
ccl_tmacro_spec(Env, Spec) --> [tok(id, N, L)], ccl_peek(p, '<'), { ccl_type_macro(N, P), \+ nb_current('$ccl_lib_unit', yes) }, !, { ccl_far(L) },
    ccl_targs(Env, As), { ccl_tmacro_instance(N, P, As, L, T), ccl_tmacro_spec_of(T, Spec) }.
ccl_type_macro(N, P) :- atom(N), atom_concat(type_, N, C), nb_getval('$ccl_macros', Ms), memberchk(macro(C, P, 3), Ms).
ccl_tmacro_instance(N, P, As, L, T) :-
    ccl_inst_touch, ccl_global('$ccl_instances', Is, []), ccl_global('$ccl_inst_making', Mk, []),
    (   memberchk(inst(N, As, T0, _), Is) -> T = T0
    ;   memberchk(N-As, Mk)
    ->  ccl_here(File, _), ccl_macro_file(P, MF), throw(error(macro_error(N, As, error(ctext_error('the type macro''s instance uses itself'), _)), here(File, L, in_macro(P, MF))))
    ;   nb_setval('$ccl_inst_making', [N-As|Mk]),
        catch(ccl_tmacro_run(N, P, As, L, T, Items0), E, ( nb_setval('$ccl_inst_making', Mk), throw(E) )),
        nb_setval('$ccl_inst_making', Mk),
        ccl_inst_unique(N, As, T, L, P),
        ccl_inst_linkonce(Items0, Items1), ccl_inst_drop(T, Items1, Items, D), ccl_hoist(Items),
        ccl_global('$ccl_instances', Is1, []), nb_setval('$ccl_instances', [inst(N, As, T, D)|Is1]),
        ( ccl_view_macro(N) -> nb_getval('$ccl_instances', Is2), nb_setval('$ccl_instances', [view(T)|Is2]) ; true ),
        ccl_note_expansion(L, N, As) ).
%% A VIEW'S TYPE MACRO (0.295): one whose macro file has the fact `view_<N>' beside its `type_<N>/3' -- found as each of
%% the file's predicates is, in the unit's macros, a name of each module's own -- makes instances that the safe part
%% takes for borrows (ck_view_type/1, library(ccl_check)): the instance's `view(T)' stands beside its `inst/4'
ccl_view_macro(N) :- atom(N), atom_concat(view_, N, C), nb_current('$ccl_macros', Ms), memberchk(macro(C, _, 0), Ms), !.
%% the type macro run as a macro is (ccl_expand_macro/3): its error and its failure name the use and the macro file;
%% its items, one or a list, take the use's line where they were written without one
ccl_tmacro_run(N, P, As, L, T, Items) :-
    ccl_here(File, _), ccl_macro_file(P, MF), G =.. [P, As, T, R0],
    (   catch(G, E, ( ccl_macro_ball(E) -> throw(E) ; throw(error(macro_error(N, As, E), here(File, L, in_macro(P, MF)))) ))
    ->  ( is_list(R0) -> R1 = R0 ; R1 = [R0] ), ccl_add_lines(L, '$splice'(R1), '$splice'(Items))
    ;   throw(error(macro_failed(N, As), here(File, L, in_macro(P, MF)))) ).
%% two instances of one name are two types that the macro named alike (`pair<a_b, c>' and `pair<a, b_c>' over typedef
%% names with `_' in them, each pair_a_b_c): refused, where C would take the second struct for the first
ccl_inst_unique(N, As, T, L, P) :-
    ccl_global('$ccl_instances', Is, []),
    (   member(inst(N2, As2, T2, _), Is), T2 == T, N2-As2 \== N-As
    ->  ccl_here(File, _), ccl_macro_file(P, MF), ccl_inst_named(N2, As2, Other),
        atomic_list_concat(['the instance''s type is the type of ', Other, '''s instance'], M),
        throw(error(macro_error(N, As, error(ctext_error(M), _)), here(File, L, in_macro(P, MF))))
    ;   true ).
ccl_inst_named(N, As, A) :- ( catch(ccl_arg_words(As, Ws), _, fail) -> atomic_list_concat(Ws, ', ', W) ; term_to_atom(As, W) ), atomic_list_concat([N, '<', W, '>'], A).
%% an instance's function defined with no storage word is linkonce: every unit that uses the instance defines it (in
%% C++ under noexcept's mark, ccl_ctext_nx/3). AN INSTANCE'S OBJECT AT FILE SCOPE with no storage word is linkonce too
%% (1.6.5), `linkonce_odr global', so that the program has one of it, as it has one of each function: a shared_ptr's
%% pool and its lock. Through 1.6.4 such an object was each unit's own `static', and the link kept one unit's copy of a
%% function that the other unit called over its own pool (the review's r15)
ccl_inst_linkonce([], []).
ccl_inst_linkonce([function(L, S0, R, F, Ps, V, B)|Is], [function(L, S, R, F, Ps, V, B)|Js]) :- ccl_inst_once(S0, S), !, ccl_inst_linkonce(Is, Js).
ccl_inst_linkonce([declaration(L, none, B, Vs)|Is], [declaration(L, linkonce, B, Vs)|Js]) :- Vs = [_|_], \+ ( member(var(_, T, _), Vs), T = fn(_, _, _) ), !, ccl_inst_linkonce(Is, Js).
ccl_inst_linkonce([I|Is], [I|Js]) :- ccl_inst_linkonce(Is, Js).
ccl_inst_once(none, linkonce).
ccl_inst_once(nxif(C, none), nxif(C, linkonce)).
%% AN INSTANCE'S FUNCTIONS ARE MADE AT THEIR FIRST CALL (0.274; CCLLIB.md's phase 1a): a macro file's fn_N(Name, Args,
%% Items) gives the items that define `<instance>_<Name>', a function of N's instance over Args, as its type_N/3 gives
%% the type's, so that a unit holds the functions that it calls and no other, as C++ instantiates the members of a class
%% template that a program uses. ccl_inst_ensure(F): F is `<instance>_<Name>' for an instance of the unit whose macro
%% file answers for Name, and the unit has not made it: its items are read now, marked as an instance's are (linkonce)
%% and stand at file scope before the item read now (ccl_hoist/1); the text of one function calls another by its full
%% name, which makes that one first. The unit's made functions are fn(F) beside its instances, and a name that no
%% macro answers for nofn(F), so each is asked once; a read that gives its instances back gives these back with them.
%% It succeeds always: a name that is no instance's function is the caller's.
%% A READ THAT CALLS AN INSTANCE'S FUNCTION MEETS THE INSTANCE (0.293), made now or before, as a read that names the type
%% macro does (ccl_inst_touch/0): what it holds is the unit's -- `p->pts[0]' the call of `vector_pt_index', made in the
%% unit or found there -- so no cache keeps it, and the program's own header is read in its place in each unit
%% (ccl_read_unit/3). A header with no type macro of its own, whose function took an instance's operator, was kept: the
%% read that the prescan made of it was served to the parse, and its definition was taken from the header read alone,
%% where no instance is (`not_a_pointer')
ccl_inst_ensure(F) :- atom(F), nb_current('$ccl_instances', Is), Is = [_|_], \+ nb_current('$ccl_lib_unit', yes), memberchk(fn(F), Is), !,
    ccl_inst_touch.
ccl_inst_ensure(F) :- atom(F), nb_current('$ccl_instances', Is), Is = [_|_], \+ nb_current('$ccl_lib_unit', yes),
    \+ memberchk(nofn(F), Is),
    findall(M-As-Name, ( member(inst(M, As, T, _), Is), ccl_inst_type_name(T, TN), atom_concat(TN, '_', Pre), atom_concat(Pre, Name, F), Name \== '' ), Cs), Cs \== [], !,
    (   member(M-As-Name, Cs), ccl_fn_macro(M, P), ccl_inst_fn_make(M, P, As, Name, F) -> ccl_inst_touch
    ;   nb_getval('$ccl_instances', Is1), nb_setval('$ccl_instances', [nofn(F)|Is1]) ).
ccl_inst_ensure(_).
ccl_fn_macro(M, P) :- atom_concat(fn_, M, C), nb_getval('$ccl_macros', Ms), memberchk(macro(C, P, 3), Ms).
%% the macro run as a type macro is (ccl_tmacro_run/6): its error names the call and the macro file; its failure is no
%% error, the macro has no function of that name. F is the unit's before its text is read, so its own call of itself
%% makes nothing
ccl_inst_fn_make(M, P, As, Name, F) :-
    ccl_here(File, L), ccl_macro_file(P, MF), G =.. [P, Name, As, R0],
    nb_getval('$ccl_instances', Is0), nb_setval('$ccl_instances', [fn(F)|Is0]),
    (   catch(G, E, ( ccl_inst_fn_unmake(F), ( ccl_macro_ball(E) -> throw(E) ; throw(error(macro_error(M, As, E), here(File, L, in_macro(P, MF)))) ) ))
    ->  ( is_list(R0) -> R1 = R0 ; R1 = [R0] ), ccl_add_lines(L, '$splice'(R1), '$splice'(Items0)),
        ccl_inst_linkonce(Items0, Items), ccl_hoist(Items), ccl_note_expansion(L, M, As)
    ;   ccl_inst_fn_unmake(F), fail ).
ccl_inst_fn_unmake(F) :- nb_getval('$ccl_instances', Is), ( selectchk(fn(F), Is, Is1) -> nb_setval('$ccl_instances', Is1) ; true ).
ccl_inst_made(F) :- nb_current('$ccl_instances', Is), memberchk(fn(F), Is).
%% A CALL OF AN INSTANCE'S FUNCTION BY ITS OWN NAME (0.274; CCLLIB.md: a generic call finds its instance by the type of
%% its argument): `push_back(v, 1)', where v is an object of an instance's type or a pointer to one and no macro is named
%% push_back, is `vector_int_push_back(&v, 1)' where the instance has that function -- declared, or made now
%% (ccl_inst_ensure/1). A name with several forms is told by the count of its arguments: `resize(v, n, x)' asks
%% `<instance>_resize3' first, then `<instance>_resize'. An argument that is an instance's object goes by its address
%% where the parameter is a pointer to that instance, and as it is written elsewhere. A function of the program's of that
%% name whose first parameter takes the instance, or a pointer to it, is the program's own and is called
%% (ccl_inst_call_own/2: `grow(&v)' over the program's `grow(vector<int> *)'); a function of that name for another type
%% -- stdio's `remove(const char *)' beside `remove(v, x)' -- leaves the call to the instance. A name that begins with
%% `_' is no call by name: an instance's inner helpers are named so (`vector_int__grow'), and its text calls them by
%% their full names. In C a name that neither the instance nor the program has is refused by name; in C++ the call is
%% left to the desugaring.
ccl_inst_call(N0, A, As, call(id(F), Bs)) :- atom(N0), \+ sub_atom(N0, 0, 1, _, '_'), ccl_inst_call_type(A, TN), \+ ccl_inst_call_own(N0, TN),
    ccl_inst_call_fn(TN, N0, [A|As], F, Ps), !,
    ccl_inst_call_args([A|As], Ps, N0, TN, Args), ccl_lit_args(id(F), Args, Bs).
ccl_inst_call(N0, A, _, _) :- atom(N0), \+ ccl_lang(cpp), ccl_inst_call_type(A, TN), \+ catch(ccl_declared(N0, _), _, fail),
    ccl_iop_fail([TN, ' has no function ', N0, ': its type macro defines no ', TN, '_', N0]).
ccl_inst_call_type(A, TN) :- ( ccl_iop_inst(A, TN0) -> TN = TN0 ; ccl_iop_ptr_inst(A, TN) ).
ccl_inst_call_own(N0, TN) :- catch(ccl_declared(N0, FT), _, fail), catch(ccl_resolve_type(FT, fn(_, [P|_], _)), _, fail),
    ( P = param(PT0, _) -> true ; P = param(PT0, _, _) ), ( PT0 = ref(_, PT) -> true ; PT0 = rref(_, PT) -> true ; PT = PT0 ),
    ( ccl_iop_inst_type(PT, PN) -> true ; catch(ccl_resolve_type(PT, ptr(_, Pointee)), _, fail), ccl_iop_inst_type(Pointee, PN) ), PN == TN.
ccl_inst_call_fn(TN, N0, Args, F, Ps) :- length(Args, K), ccl_inst_call_name(TN, N0, K, Args, How, F),
    ccl_inst_ensure(F), catch(ccl_declared(F, FT), _, fail), catch(ccl_resolve_type(FT, fn(_, Ps, V)), _, fail),
    ( ccl_inst_call_count(Ps, V, K) -> true ; How == plain, ccl_inst_call_miscount(N0, TN, Ps, K) ), !.
%% THE NAMES THAT A CALL BY NAME ASKS, IN THEIR ORDER (0.288; what a string's `append(s, t)', `append(s, "lit")' and
%% `find(s, 'c')' need, which C++ tells by the type of an argument): for each argument after the object, in its order,
%% and each word that its type asks (ccl_arg_type_words/2), `<instance>_<name><count>_<word>' and
%% `<instance>_<name>_<word>'; then, as before, `<instance>_<name><count>' and `<instance>_<name>'. So a function named
%% with the word of an argument's type goes first, as an operator's does with its right operand's (0.284), and a form
%% that C++ tells by an integer's type is told by its count. A NAME WITH A WORD IS A FORM OF THE CALL WHERE ITS FUNCTION
%% TAKES THE CALL'S COUNT OF ARGUMENTS (ccl_inst_call_count/3): a word is any type's, a program's own among them, and
%% `insert(v, 0, r)' with r of a type that the program named `range' met the vector's `_insert_range', a function of
%% four parameters with another meaning. A NAME THAT ENDS IN A DIGIT TAKES NO COUNT (0.308; ccl_inst_call_counted/3): the
%% count after it is a longer number, and a tuple's plain `get_1(t)' asked `_get_11' first, element 11's where the tuple
%% has twelve, and a variant's `emplace_1(v, x)' `_emplace_12'; no module names a form by its count after a digit
ccl_inst_call_name(TN, N0, K, [_|As], typed, F) :- member(A, As), ccl_arg_type_words(A, Ws), member(W, Ws),
    ( ccl_inst_call_counted(N0, K, N1), atomic_list_concat([TN, '_', N1, '_', W], F) ; atomic_list_concat([TN, '_', N0, '_', W], F) ).
ccl_inst_call_name(TN, N0, K, _, plain, F) :- ( ccl_inst_call_counted(N0, K, N1), atomic_list_concat([TN, '_', N1], F) ; atomic_list_concat([TN, '_', N0], F) ).
ccl_inst_call_counted(N0, K, N1) :- atom_codes(N0, Cs), last(Cs, C), \+ ( C >= 0'0, C =< 0'9 ), atomic_list_concat([N0, K], N1).
ccl_inst_call_count(Ps, V, K) :- length(Ps, N), ( N =:= K -> true ; V == true, K > N ).
%% A CALL BY NAME WITH ANOTHER COUNT OF ARGUMENTS THAN ITS FUNCTION TAKES IS REFUSED BY NAME (0.288; C17 6.5.2.2/2):
%% `push_back(v)' and `insert(v, x)' over a vector built, the call made with the arguments that it had, and the
%% function read what its registers held for the others -- no message, in C and in C++. A name with a word is no form
%% of such a call (above); the plain name is the function that the call names, and its count is the call's error
ccl_inst_call_miscount(N0, TN, Ps, K) :- length(Ps, N),
    ccl_iop_fail([N0, ' of ', TN, ' takes ', N, ' argument(s), and the call has ', K]).
%% THE WORDS THAT AN ARGUMENT'S TYPE ASKS (0.288), an array's as its pointer's, a reference's as its object's, the
%% type's own qualifiers apart: the instance's name where the type is an instance's through any typedef, so that `string
%% s' over `typedef basic_string<char> string' asks `basic_string_char'; the type's own word (ccl_type_word/2); and for
%% a pointer to an object that is not const the word of the pointer to const too, since such a pointer goes where a
%% pointer to const is taken -- C's string literal is a `char *' and C++'s a `const char *', and one function named
%% `_ptr_const_char' serves both
ccl_arg_type_words(B, Ws) :-
    ( nb_current('$ccl_instances', [_|_]) -> ccl_iop_type_of(B, T0) ; catch(ccl_type_of(B, T0), _, fail) ), T0 \== unknown, ( T0 = ref(_, T1) -> true ; T0 = rref(_, T1) -> true ; T1 = T0 ),
    catch(ccl_decay(T1, T2), _, fail), ccl_strip_quals(T2, T),
    findall(W, ccl_arg_type_word(T, W), Ws0), ( B == int(0) -> append(Ws0, [ptr_void], Ws1) ; Ws1 = Ws0 ),   % A LITERAL ZERO IS A NULL POINTER CONSTANT TOO (1.6.132; C17 6.3.2.3/3, [conv.ptr]/1): after its own type's word it asks NULL's, a pointer to void's -- `nullptr' is no word of C17 --, so `p == 0' over a unique_ptr is its `_eq_ptr_void', and `b == 0' over a bitset stays its `_eq_int'
    ccl_arg_words_once(Ws1, [], Ws), Ws \== [].
ccl_arg_type_word(T, W) :- nb_current('$ccl_instances', [_|_]), ccl_iop_inst_type(T, W).
ccl_arg_type_word(T, W) :- catch(ccl_type_word(T, W), _, fail).
ccl_arg_type_word(ptr(_, base(Q, Sp)), W) :- \+ memberchk(const, Q), catch(ccl_type_word(ptr([], base([const|Q], Sp)), W), _, fail).
ccl_arg_words_once([], _, []).
ccl_arg_words_once([W|Ws], Seen, Out) :- ( memberchk(W, Seen) -> Out = Out1 ; Out = [W|Out1] ), ccl_arg_words_once(Ws, [W|Seen], Out1).
ccl_inst_call_args([], _, _, _, []).
ccl_inst_call_args([A|As], Ps, N0, TN, [X|Xs]) :- ( Ps = [P|Ps1] -> true ; P = none, Ps1 = [] ), ccl_inst_call_arg(A, P, N0, TN, X), ccl_inst_call_args(As, Ps1, N0, TN, Xs).
ccl_inst_call_arg(A, P, N0, TN, X) :- ( P = param(PT, _) -> true ; P = param(PT, _, _) -> true ; PT = none ),
    (   PT \== none, catch(ccl_resolve_type(PT, ptr(_, Pointee)), _, fail), ccl_iop_inst_type(Pointee, PN)
    ->  (   A \= addr(_), ccl_iop_inst(A, AN), AN == PN
        ->  ( ccl_iop_lvalue(A) -> X = addr(A) ; ccl_iop_fail([N0, ' of ', TN, ' takes the address of its argument, which is no lvalue: name it first']) )
        ;   ccl_inst_call_other(A, PN, W) -> ccl_inst_call_refuse(N0, TN, PN, W)
        ;   X = A )
    ;   X = A ).
%% AN ARGUMENT OF ANOTHER TYPE WHERE THE FUNCTION TAKES A POINTER TO THE INSTANCE (0.288): a number, a C text, a pointer
%% to another type, an object of another type. It went as it was written, and C's lowering made a pointer of a number
%% (`inttoptr') and handed a pointer to another type as it was, with no message: `append(s, 5)' and, where the type
%% macro has no form for a C text, `append(s, "x")' built, and the function read the bytes there as its object's. The
%% call is refused by name, with the function that would take the argument: `append of text_char takes an object of
%% text_char, which its argument of the type int is not: its type macro defines no text_char_append_int'. What goes
%% on as it is written: an object of the instance by its address (above), a pointer to the instance, a pointer to
%% void, a null pointer constant, and an argument whose type the reader does not know. W is the word of the
%% argument's type, `none' where it has no word
ccl_inst_call_other(A, PN, W) :-
    catch(ccl_type_of(A, T0), _, fail), T0 \== unknown, ( T0 = ref(_, T1) -> true ; T0 = rref(_, T1) -> true ; T1 = T0 ),
    catch(ccl_decay(T1, T2), _, fail), ccl_strip_quals(T2, T),
    ccl_inst_call_misfit(A, T, PN),
    ( catch(ccl_type_word(T, W0), _, fail) -> W = W0 ; W = none ).
%% a number that is no null pointer constant; a pointer to another type than the instance and void; an object of
%% another instance; in C a struct or a union of the program's -- in C++ a class may have a conversion of its own, and
%% the desugaring decides
ccl_inst_call_misfit(A, T, _) :- catch(ccl_is_arith(T), _, fail), !, \+ ccl_null_constant(A).
ccl_inst_call_misfit(_, T, PN) :- catch(ccl_resolve_type(T, ptr(_, PT)), _, fail), !,
    \+ ( ccl_iop_inst_type(PT, N), N == PN ), \+ catch(ccl_resolve_type(PT, base(_, [void])), _, fail).
ccl_inst_call_misfit(_, T, PN) :- ccl_iop_inst_type(T, N), !, N \== PN.
ccl_inst_call_misfit(_, T, _) :- \+ ccl_lang(cpp), catch(ccl_resolve_type(T, base(_, [S])), _, fail), ( S = struct(_, _) ; S = union(_, _) ), !.
ccl_inst_call_refuse(N0, TN, PN, none) :- !, ccl_iop_fail([N0, ' of ', TN, ' takes an object of ', PN, ', which its argument is not']).
ccl_inst_call_refuse(N0, TN, PN, W) :-
    ccl_iop_fail([N0, ' of ', TN, ' takes an object of ', PN, ', which its argument of the type ', W, ' is not: its type macro defines no ',
                  TN, '_', N0, '_', W]).
%% THE INSTANCE'S DROP (0.262; CCLLIB.md's phase 0.5): the function <name>_drop(<name> *) that its items define, <name>
%% the instance's type's name. Its parameter's pointee is marked `dying', as a C++ destructor's `this' is, so that the
%% drop may free what the object owns and a call of it takes the object's owners as gone (library(ccl_check)), and the
%% instance's record keeps its name (inst(N, Args, Type, Drop)); an instance with no such function has the drop `none'
ccl_inst_drop(T, Items0, Items, D) :-
    ccl_inst_type_name(T, TN), atom_concat(TN, '_drop', D0),
    memberchk(function(_, _, _, D0, [param(PT, _)], false, B), Items0), B \== none, ccl_inst_drop_param(PT, TN), !,
    D = D0, ccl_inst_drop_marks(Items0, D0, Items).
ccl_inst_drop(_, Items, Items, none).
ccl_inst_type_name(base(_, [typedef(N)]), N) :- atom(N), !.
ccl_inst_type_name(base(_, [struct(N, _)]), N) :- atom(N).
ccl_inst_drop_param(ptr(_, base(_, [typedef(TN)])), TN) :- !.
ccl_inst_drop_param(ptr(_, base(_, [struct(TN, _)])), TN).
ccl_inst_drop_marks([], _, []).
ccl_inst_drop_marks([function(L, S, R, D, [param(PT, PN)], V, B)|Is], D, [function(L, S, R, D, [param(PT1, PN)], V, B)|Js]) :- !,
    ccl_inst_dying(PT, PT1), ccl_inst_drop_marks(Is, D, Js).
ccl_inst_drop_marks([declaration(L, S, Base, Vs)|Is], D, [declaration(L, S, Base, Vs1)|Js]) :- !,
    ccl_inst_drop_protos(Vs, D, Vs1), ccl_inst_drop_marks(Is, D, Js).
ccl_inst_drop_marks([I|Is], D, [I|Js]) :- ccl_inst_drop_marks(Is, D, Js).
ccl_inst_drop_protos([], _, []).
ccl_inst_drop_protos([var(D, fn(R, [param(PT, PN)], V), I)|Vs], D, [var(D, fn(R, [param(PT1, PN)], V), I)|Ws]) :- !,
    ccl_inst_dying(PT, PT1), ccl_inst_drop_protos(Vs, D, Ws).
ccl_inst_drop_protos([X|Vs], D, [X|Ws]) :- ccl_inst_drop_protos(Vs, D, Ws).
ccl_inst_dying(ptr(Q, base(Q2, S)), ptr(Q, base([dying|Q2], S))) :- !.
ccl_inst_dying(T, T).
%% some instance of the unit has a drop: else no declaration of the unit is asked for one
ccl_inst_any_drop :- nb_current('$ccl_instances', Is), member(inst(_, _, _, D), Is), D \== none, !.
%% the drop of a type: an instance's whose struct the type is, through any typedef
ccl_autodrop_type(T, D) :- ccl_inst_drop_of(T, D), !.
%% A STRUCT OF THE PROGRAM THAT HOLDS INSTANCES DROPS EACH MEMBER THAT HAS A DROP (1.6.137; the owner's decision of
%% 2026-12-14, CCLLIB.md's decision 6), as a C++ destructor destroys its members: a struct of C -- or C++'s data-only
%% one, which is C's (ccl_make_class/5) -- with a member whose type has a drop, an instance's, another such struct's or
%% an array of either, has a drop of its own, made at the unit's first need of it (ccl_sdrop/4): `__ccl_drop_struct_<tag>',
%% or `__ccl_drop_typedef_<name>' for a struct of no tag that a typedef names (ccl_sdrop_name/2). Its body drops
%% the members in the reverse of their order, an array's elements from the last; it stands at file scope before the
%% item read now (ccl_hoist/1), static, and its parameter's pointee is marked dying as an instance's drop's is. The
%% unit's record of it is sdrop(Key, D) beside its instances, D `none' for a struct that needs none, so that a read
%% that gives the instances back gives it back with them. Its objects are then the autodrop's: dropped where their
%% scope ends, born zero, moved whole. A STRUCT OF NO TAG AND NO TYPEDEF HAS ONE TOO (1.6.147): `struct { vector<int> v; } x;',
%% keyed by its members, `__ccl_drop_anon_<n>' in the order the unit makes them; it had none, and the member leaked
ccl_autodrop_type(T, D) :- ccl_inst_any_drop, \+ ccl_iop_inst_type(T, _), ccl_sdrop_key(T, Key, PT, R), ccl_sdrop(Key, PT, R, D), D \== none, !.
ccl_inst_drop_of(T, D) :- ccl_inst_any_drop, nb_getval('$ccl_instances', Is),
    catch(ccl_resolve_type(T, R), _, fail), R = base(_, [struct(Tag, _)]), atom(Tag),
    member(inst(_, _, IT, D), Is), D \== none, catch(ccl_resolve_type(IT, IR), _, fail), IR = base(_, [struct(Tag2, _)]), Tag2 == Tag, !.
%% ... AND THE DESUGARING ASKS FOR A DROP THAT THE READ MADE (ccl_drop_known/2): a class of C++ whose data member holds
%% one drops it in its destructor (cpp_member_dtor/4); the read made the member's struct's drop where it read the member
%% (ccl_member_drops/1), and nothing is made after the read
ccl_drop_known(T, D) :- ccl_inst_drop_of(T, D), !.
ccl_drop_known(T, D) :- ccl_inst_any_drop, \+ ccl_iop_inst_type(T, _), ccl_sdrop_key(T, Key, _, _), nb_getval('$ccl_instances', Is), memberchk(sdrop(Key, D), Is), D \== none, !.
ccl_member_drops(Ms) :- ( ccl_lang(cpp), ccl_inst_any, ccl_inst_any_drop -> forall(member(member(T, _, _), Ms), ignore(ccl_drop_elems(T, id('__ccl_m'), 0, 1, _))) ; true ).
%% the drop's key, its parameter's type and the struct: a struct by its tag, one of no tag by the typedef that names it,
%% one of neither by its members (1.6.147)
ccl_sdrop_key(T, Key, PT, R) :- catch(ccl_resolve_type(T, R), _, fail), R = base(_, [struct(Tag, Ms)]), atom(Tag), is_list(Ms),
    (   Tag \== anon -> Key = struct(Tag), PT = ptr([], base([dying], [struct(Tag, none)]))
    ;   ccl_sdrop_typedef(T, N) -> Key = typedef(N), PT = ptr([], base([dying], [typedef(N)]))
    ;   Key = anon(Ms), PT = ptr([], base([dying], [struct(anon, Ms)])) ).
ccl_sdrop_typedef(base(_, [typedef(N)]), M) :- atom(N), catch(ccl_typedef_of(N, T1), _, fail), ( T1 = base(_, [struct(anon, _)]) -> M = N ; ccl_sdrop_typedef(T1, M) ).
%% the struct's drop: the unit's, or made now
ccl_sdrop(Key, _, _, D) :- nb_getval('$ccl_instances', Is), memberchk(sdrop(Key, D0), Is), !, D = D0.
ccl_sdrop(Key, PT, base(_, [struct(_, Ms)]), D) :-
    ccl_here(_, L), ccl_sdrop_stmts(Ms, top('__ccl_p'), L, Ss),
    (   Ss == [] -> D = none
    ;   ccl_sdrop_name(Key, D),
        ( ccl_lang(cpp) -> Sto = nxif(bool(true), static) ; Sto = static ),
        ccl_gdeclare([D-fn(base([], [void]), [param(PT, '__ccl_p')], false)]),
        ccl_hoist([function(L, Sto, base([], [void]), D, [param(PT, '__ccl_p')], false, block(Ss))]) ),
    nb_getval('$ccl_instances', Is), nb_setval('$ccl_instances', [sdrop(Key, D)|Is]).
%% THE DROP'S NAME IS C'S (1.6.145): `__ccl_drop_struct_<tag>', or `__ccl_drop_typedef_<name>' for a struct of no tag that
%% a typedef names, reserved names that a type macro's C text can call -- `vector<bag>' drops its elements by it. Until
%% 1.6.145 it was `struct.<tag>.drop', which no C text could write. A static function whose name begins with `__' keeps
%% its C name in C++ (library(ccl_cpp)'s cpp_note_ita/5)
ccl_sdrop_name(struct(Tag), D) :- atom_concat('__ccl_drop_struct_', Tag, D).
ccl_sdrop_name(typedef(N), D) :- atom_concat('__ccl_drop_typedef_', N, D).
ccl_sdrop_name(anon(_), D) :- nb_getval('$ccl_instances', Is), findall(x, member(sdrop(anon(_), _), Is), Xs), length(Xs, K), K1 is K + 1, atom_concat('__ccl_drop_anon_', K1, D).   % ... and one of neither tag nor typedef, by the unit's count (1.6.147)
%% the drops of the members Ms of the object at P, the last member first
ccl_sdrop_stmts([], _, _, []).
ccl_sdrop_stmts([M|Ms], P, L, Ss) :- ccl_sdrop_stmts(Ms, P, L, Ss0), ( ccl_sdrop_member(M, P, L, S1) -> append(Ss0, S1, Ss) ; Ss = Ss0 ).
ccl_sdrop_member(member(MT, MN, _), P, L, Ss) :- atom(MN), sub_atom(MN, 0, _, _, '$anon'), !,   % an anonymous struct's members are the struct's own
    catch(ccl_resolve_type(MT, base(_, [struct(_, Ms)])), _, fail), is_list(Ms), ccl_sdrop_stmts(Ms, P, L, Ss), Ss \== [].
ccl_sdrop_member(member(MT, MN, none), P, L, Ss) :- atom(MN), ( P = top(V) -> X = arrow(id(V), MN) ; X = member(P, MN) ), ccl_drop_elems(MT, X, L, 1, Ss).
%% the drop of the object X of the type T: its drop's call, or an array's elements', the last first
ccl_drop_elems(T, X, L, _, [expr(L, call(id(D), [addr(X)]))]) :- ccl_autodrop_type(T, D), !.
ccl_drop_elems(T, X, L, K, [for(L, decl(base([], [long]), [var(I, base([], [long]), int(N))]), bin(>, postdec(id(I)), int(0)), none, block(Ss))]) :-
    catch(ccl_resolve_type(T, arr(B, ET)), _, fail), catch(ccl_const_eval(B, N), _, fail), integer(N), N > 0,
    atom_concat('__ccl_i', K, I), K1 is K + 1, ccl_drop_elems(ET, index(X, id(I)), L, K1, Ss).
%% A GLOBAL OF AN INSTANCE'S TYPE IS MADE BEFORE `main' AND DROPPED AFTER IT (1.6.137; the owner's decision of
%% 2026-12-14, CCLLIB.md's decision 4), as C++'s globals are: a file-scope object of a type with a drop, or an array of
%% such, is zero, the empty object, at the program's start, and the lowering drops each one of the unit after `main', the
%% last defined first (library(ccl_ir)'s ir_gdrops_note/2); the drop of a struct that holds instances is made here,
%% where the object is declared. A LITERAL AT FILE SCOPE IS TAKEN: in C, `vector<int> g = [1, 2];' is the object zero and
%% a function of GCC's constructor attribute, `__ccl_ginit_g', that assigns it the literal's value before `main' (its
%% store marked an initialization, `'$init'(id(g))'); in C++ the literal is the global's initializer, which the
%% desugaring runs before `main' (`$cpp_ginit')
ccl_global_inits(declaration(L, Sto, Base, Ds0), I) :- memberchk(Sto, [none, static]), ccl_inst_any, !,
    forall(member(var(_, T, _), Ds0), ignore(ccl_drop_elems(T, id('__ccl_g'), 0, 1, _))),
    (   ccl_lang(cpp) -> ccl_lit_vars(Ds0, Ds), I = declaration(L, Sto, Base, Ds)
    ;   ccl_global_lits(Ds0, L, Ds, Fs), ( Fs == [] -> I = declaration(L, Sto, Base, Ds) ; I = '$splice'([declaration(L, Sto, Base, Ds)|Fs]) ) ).
ccl_global_inits(I, I).
ccl_global_lits([], _, [], []).
ccl_global_lits([var(N, T, I0)|Vs], L, [var(N, T, none)|Ws], [F|Fs]) :- atom(N), I0 = list_lit(_, _, _), !,
    ccl_lit_resolve(I0, T, E), atom_concat('__ccl_ginit_', N, FN),
    F = function(L, static, base([gnu_init(ctor, 65535)], [void]), FN, [], false, block([expr(L, assign('=', '$init'(id(N)), E))])),
    ccl_global_lits(Vs, L, Ws, Fs).
ccl_global_lits([X|Vs], L, [X|Ws], Fs) :- ccl_global_lits(Vs, L, Ws, Fs).
%% AUTODROP (0.262; CCLLIB.md's phase 0.5, the owner's decision of 2026-11-08): an object of an instance's type that has
%% a drop is dropped where its scope ends, on every way out of it, the last declared first, as C++ runs a destructor. A
%% block's automatic object gets a defer after its declaration, `defer(L, ['$autodrop'(V)], block([expr(L, call(id(D),
%% [addr(id(V))]))]))', which the lowering runs at every exit and the check reads as the drop of V (its mark); declared
%% with no initializer it is given zero, the empty object, as C++'s default constructor makes an empty vector
%% AN INSTANCE'S OBJECT IS BORN ZERO (0.285): a block's automatic object of ANY instance's type, with a drop or with
%% none, declared with no initializer is given zero (ccl_born_zero_vars/2) -- C++'s bitset, pair and optional are born
%% empty as its vector is, and a plain struct of C is born with what its storage held
ccl_autodrop_decl(declaration(L, Sto, Base, Ds0), I) :-
    memberchk(Sto, [none, auto, register]), Base = base(Q, _),
    \+ memberchk(constexpr, Q), \+ memberchk('_Thread_local', Q), \+ memberchk(thread_local, Q),
    ccl_inst_any, ccl_born_zero_vars(Ds0, Ds),
    (   ccl_inst_any_drop, ccl_autodrop_vars(Ds, L, Ds1, Fs), Fs \== []
    ->  ( Ds1 = [_] -> Is = [declaration(L, Sto, Base, Ds1)|Fs] ; ccl_autodrop_split(Ds1, Fs, L, Sto, Base, Is) ), I = '$splice'(Is)
    ;   Ds \== Ds0, I = declaration(L, Sto, Base, Ds) ), !.
ccl_autodrop_decl(I, I).
%% A DECLARATION OF SEVERAL OBJECTS IS ONE A DECLARATOR (1.6.144): each declarator stands in a declaration of its own,
%% and its object's drop right after it, so that the next declarator's initializer runs where that object's drop is
%% one of the scope's exits -- C++'s `string a = f(), b = g();' was `owner live where a call may throw, and no defer
%% frees it: 'a.data'', as a's defer stood after b's initializer, which may throw. C runs the same order
ccl_autodrop_split([], _, _, _, _, []).
ccl_autodrop_split([D|Ds], Fs, L, Sto, Base, [declaration(L, Sto, Base, [D])|Is]) :-
    (   D = var(V, _, _), member(F, Fs), F = defer(_, [M], _), ( M = '$autodrop'(V) ; M = '$autodrops'(V) ) -> Is = [F|Is1]
    ;   Is = Is1 ),
    ccl_autodrop_split(Ds, Fs, L, Sto, Base, Is1).
%% the unit has an instance (and reads no library header now)
ccl_inst_any :- nb_current('$ccl_instances', Is), \+ nb_current('$ccl_lib_unit', yes), memberchk(inst(_, _, _, _), Is).
ccl_born_zero_vars([], []).
ccl_born_zero_vars([var(V, T, none)|Vs], [var(V, T, init(Z))|Ws]) :- atom(V), ccl_holds_instance(T), !,
    ( ccl_class_named(T) -> Z = [] ; Z = [item([], int(0))] ), ccl_born_zero_vars(Vs, Ws).   % a class of C++, `{}' (0.297)
ccl_born_zero_vars([X|Vs], [X|Ws]) :- ccl_born_zero_vars(Vs, Ws).
%% A STRUCT OR AN ARRAY THAT HOLDS AN INSTANCE'S OBJECT IS BORN ZERO TOO (0.297): the instance's type, an array of a type
%% that holds one, and a struct of C with a member of such at any depth -- `holder h;' over `typedef struct holder {
%% vector<int> items; int n; } holder;' had the garbage of its storage in `h.items', and `push_back(h.items, k)' wrote
%% through it (the Ambitious session's finding 20: a fault, or a heap that the program's next allocation found broken).
%% C++'s data-only struct is C's here (ccl_make_class/5), born `{0}'; a class of C++ (`class(...)', ccl_make_class/5)
%% with a data member that holds one is born `{}', its value-initialization -- zero, then its implicit constructor, or
%% its own default constructor, as `T x;' calls -- so that `struct H { vector<int> items; int f(); }; H h;' had the
%% garbage of `h.items' too. A constructor zeroes such a member that no initializer of its names
%% (cpp_member_inits/6). A unit with no instance answers no at once
ccl_holds_instance(T) :- nb_current('$ccl_instances', [_|_]), ccl_holds_inst(T), !.
ccl_holds_inst(T) :- ccl_iop_inst_type(T, _), !.
ccl_holds_inst(base(_, [typedef(N)])) :- ccl_lang(cpp), atom(N), \+ catch(ccl_typedef_of(N, _), _, fail),   % a class of C++ by its name, no typedef of the reader's: its tag's members (0.297)
    catch(ccl_tag(N, Ms), _, fail), is_list(Ms), member(member(MT, _, _), Ms), ccl_holds_inst(MT), !.
ccl_holds_inst(T) :- catch(ccl_resolve_type(T, R), _, fail), ccl_holds_inst_(R), !.
ccl_holds_inst_(arr(_, ET)) :- ccl_holds_inst(ET).
ccl_holds_inst_(base(Q, [struct(N, B)])) :- catch(ccl_members_of(base(Q, [struct(N, B)]), Ms), _, fail), member(member(MT, _, _), Ms), ccl_holds_inst(MT).
ccl_holds_inst_(class(_, _, _, Ms)) :- is_list(Ms), member(member(MT, _, _), Ms), ccl_holds_inst(MT).
%% a class of C++: a `class(...)' type, or a class's name that no typedef of the reader's is
ccl_class_named(T) :- catch(ccl_resolve_type(T, class(_, _, _, _)), _, fail), !.
ccl_class_named(base(_, [typedef(N)])) :- ccl_lang(cpp), atom(N), \+ catch(ccl_typedef_of(N, _), _, fail), catch(ccl_tag(N, Ms), _, fail), is_list(Ms), !.
%% a `for''s declaration, which no block item is: its objects are born zero too
ccl_for_born(Ds0, Ds) :- ( ccl_inst_any -> ccl_born_zero_vars(Ds0, Ds) ; Ds = Ds0 ).
%% AN INSTANCE MADE OF A VALUE OF ANOTHER TYPE (0.285): `T a = x;' and `a = x', where x has a type that is not the
%% instance's, are `T a = <name>_of(x)' and `a = <name>_of(x)', the function named with the word of x's type first
%% (`mask_12_of_ptr_char' before `mask_12_of': ccl_iop_pick/7), as C++ makes a class's object of a value by a
%% constructor that takes it. C has no initializer of a struct by a value of another type, so nothing that C reads
%% changes; a braced list and a value of the instance's own type stay C's. In C a type macro that defines no `_of' is
%% refused by name; in C++ the initializer is then C++'s own, but for a value of another instance's type, a C struct
%% that C++ converts by no constructor: refused by name there too (0.295; `span<int> s = d;' over a deque was the
%% autodrop's move of d and `no owner behind: s')
ccl_of_vars(Ds, Ds) :- \+ ccl_inst_any, !.
ccl_of_vars([], []).
ccl_of_vars([var(V, T, I0)|Vs], [var(V, T, I)|Ws]) :- !, ccl_of_init(T, I0, I), ccl_of_vars(Vs, Ws).
ccl_of_vars([X|Vs], [X|Ws]) :- ccl_of_vars(Vs, Ws).
ccl_of_init(T, I0, I) :- I0 \== none, I0 \= init(_), ccl_iop_inst_type(T, N), ccl_of_value(N, I0, I), !.
ccl_of_init(_, I, I).
%% ccl_of_value(+N, +X, -Call): X, whose type is known and is not the instance N's, made an N
ccl_of_value(N, X, call(id(F), Args)) :-
    catch(ccl_type_of(X, T0), _, fail), T0 \== unknown, ( T0 = ref(_, T1) -> true ; T0 = rref(_, T1) -> true ; T1 = T0 ),
    \+ ( ccl_iop_inst_type(T1, N1), N1 == N ),
    (   ccl_of_array(N, T1, F, Ps) -> true
    ;   ccl_iop_pick(of, ab, N, X, F, Ps, _) -> true
    ;   ( \+ ccl_lang(cpp) ; ccl_iop_inst_type(T1, _) ), ccl_of_refused(N, T1) ),
    ccl_iop_args([X], Ps, '=', N, Args).
%% AN ARRAY OF A KNOWN COUNT IS ASKED BY ITS OWN WORD FIRST (0.295; what a span needs, which C++ makes of an array by
%% the count of its type): `span_int_of_arr_5_int', where the type macro defines it, before the words of the pointer
%% that the array decays to. The count is in the function's name, and the array goes as its pointer
ccl_of_array(N, T, F, Ps) :-
    catch(ccl_resolve_type(T, R), _, fail), R = arr(int(K), _), integer(K),
    catch(ccl_type_word(R, W), _, fail), atomic_list_concat([N, '_of_', W], F), ccl_iop_declared(F, Ps).
ccl_of_refused(N, T) :- ( catch(ccl_decay(T, T1), _, fail), ccl_strip_quals(T1, T2), catch(ccl_type_word(T2, W0), _, fail) -> W = W0 ; W = 'that type' ),
    ccl_iop_fail(['a ', N, ' is not made of a value of the type ', W, ': its type macro defines no ', N, '_of']).
ccl_autodrop_vars([], _, [], []).
ccl_autodrop_vars([var(V, T, Init)|Vs], L, [var(V, T, Init1)|Ws], [F|Fs]) :- atom(V), ccl_autodrop_type(T, D), !,
    ( Init == none -> Init1 = init([item([], int(0))]) ; Init1 = Init ),
    F = defer(L, ['$autodrop'(V)], block([expr(L, call(id(D), [addr(id(V))]))])), ccl_autodrop_vars(Vs, L, Ws, Fs).
ccl_autodrop_vars([var(V, T, Init)|Vs], L, [var(V, T, Init1)|Ws], [F|Fs]) :-   % AN ARRAY OF SUCH OBJECTS (1.6.137): each element dropped, the last first; no move takes the array whole
    atom(V), catch(ccl_resolve_type(T, arr(_, _)), _, fail), ccl_drop_elems(T, id(V), L, 1, Ss), !,
    ( Init == none -> Init1 = init([item([], int(0))]) ; Init1 = Init ),
    F = defer(L, ['$autodrops'(V)], block(Ss)), ccl_autodrop_vars(Vs, L, Ws, Fs).
ccl_autodrop_vars([X|Vs], L, [X|Ws], Fs) :- ccl_autodrop_vars(Vs, L, Ws, Fs).
%% a function's PARAMETER BY VALUE of such a type is the callee's: a defer of its drop at the body's head. Then each
%% autodropped object named whole where its value is taken is MOVED, `move(v)' (ccl_amv_stmt/3), which the lowering takes
%% and leaves null behind (ir_null_own_fields/2): its drop then frees nothing, and the check takes its owners as gone
ccl_autodrop_fn(_, _, B, B) :- \+ ccl_inst_any_drop, !.
ccl_autodrop_fn(L, Ps, block(Is0), block(Is)) :- !,
    findall(defer(L, ['$autodrop'(P)], block([expr(L, call(id(D), [addr(id(P))]))])),
            ( member(param(T, P), Ps), atom(P), P \== anon, ccl_autodrop_type(T, D) ), Ds),
    append(Ds, Is0, Is1), ccl_amv_items(Is1, [], Is).
ccl_autodrop_fn(_, _, B, B).
%% THE WALK OF THE MOVES (0.262): an autodropped object -- a name of the defers above, in scope; a later declaration of
%% the name hides it -- named whole where its value is taken is wrapped in move(...): an initializer, the right side
%% of `=', a call's argument, a return's value, a braced list's item, a conditional's branch or a comma's right side
%% there. sizeof, typeof and alignof are not entered (their operand is not evaluated); what the walk does not reach,
%% a statement expression's value, the check refuses (`dropped_copied')
ccl_amv_items([], _, []).
ccl_amv_items([I0|Is0], S, [I|Is]) :- ccl_amv_stmt(I0, S, I), ccl_amv_scope(I0, S, S1), ccl_amv_items(Is0, S1, Is).
ccl_amv_scope(defer(_, ['$autodrop'(V)], _), S, [V|S]) :- !.
ccl_amv_scope(declaration(_, _, _, Ds), S, S1) :- !, findall(X, ( member(X, S), \+ memberchk(var(X, _, _), Ds) ), S1).
ccl_amv_scope(_, S, S).
ccl_amv_stmt(block(Is0), S, block(Is)) :- !, ccl_amv_items(Is0, S, Is).
ccl_amv_stmt(if(L, C0, T0, E0), S, if(L, C, T, E)) :- !, ccl_amv_expr(C0, plain, S, C), ccl_amv_stmt(T0, S, T), ccl_amv_stmt(E0, S, E).
ccl_amv_stmt(while(L, C0, B0), S, while(L, C, B)) :- !, ccl_amv_expr(C0, plain, S, C), ccl_amv_stmt(B0, S, B).
ccl_amv_stmt(do(L, B0, C0), S, do(L, B, C)) :- !, ccl_amv_stmt(B0, S, B), ccl_amv_expr(C0, plain, S, C).
ccl_amv_stmt(for(L, decl(Base, Ds0), C0, St0, B0), S, Out) :- ccl_autodrop_decl(declaration(L, none, Base, Ds0), '$splice'(Is)), !,
    append(Is, [for(L, none, C0, St0, B0)], Is1), ccl_amv_stmt(block(Is1), S, Out).   % a `for''s object that has a drop: the declaration a block's, dropped when the loop ends
ccl_amv_stmt(for(L, I0, C0, St0, B0), S, for(L, I, C, St, B)) :- !,
    ( I0 = decl(Base, Ds0) -> ccl_amv_vars(Ds0, S, Ds), I = decl(Base, Ds), ccl_amv_scope(declaration(L, none, Base, Ds0), S, S1) ; ccl_amv_expr(I0, plain, S, I), S1 = S ),
    ccl_amv_expr(C0, plain, S1, C), ccl_amv_expr(St0, plain, S1, St), ccl_amv_stmt(B0, S1, B).
ccl_amv_stmt(return(L, E0), S, return(L, E)) :- !, ccl_amv_expr(E0, value, S, E).
ccl_amv_stmt(expr(L, E0), S, expr(L, E)) :- !, ccl_amv_expr(E0, plain, S, E).
ccl_amv_stmt(switch(L, E0, B0), S, switch(L, E, B)) :- !, ccl_amv_expr(E0, plain, S, E), ccl_amv_stmt(B0, S, B).
ccl_amv_stmt(case(L, E, B0), S, case(L, E, B)) :- !, ccl_amv_stmt(B0, S, B).
ccl_amv_stmt(default(L, B0), S, default(L, B)) :- !, ccl_amv_stmt(B0, S, B).
ccl_amv_stmt(label(L, N, B0), S, label(L, N, B)) :- !, ccl_amv_stmt(B0, S, B).
ccl_amv_stmt(defer(L, Vs, B0), S, defer(L, Vs, B)) :- !, ccl_amv_stmt(B0, S, B).
ccl_amv_stmt(declaration(L, Sto, Base, Ds0), S, declaration(L, Sto, Base, Ds)) :- !, ccl_amv_vars(Ds0, S, Ds).
ccl_amv_stmt(X, _, X).
ccl_amv_vars([], _, []).
ccl_amv_vars([var(N, T, I0)|Vs0], S, [var(N, T, I)|Vs]) :- !, ( I0 == none -> I = none ; ccl_amv_expr(I0, value, S, I) ), ccl_amv_vars(Vs0, S, Vs).
ccl_amv_vars([X|Vs0], S, [X|Vs]) :- ccl_amv_vars(Vs0, S, Vs).
ccl_amv_expr(id(V), value, S, move(id(V))) :- memberchk(V, S), !.
ccl_amv_expr(E, _, _, E) :- \+ compound(E), !.
ccl_amv_expr(move(E), _, _, move(E)) :- !.
ccl_amv_expr(assign(Op, A0, B0), _, S, assign(Op, A, B)) :- !, ccl_amv_expr(A0, plain, S, A), ( Op == '=' -> C = value ; C = plain ), ccl_amv_expr(B0, C, S, B).
ccl_amv_expr(call(F0, As0), _, S, call(F, As)) :- !, ccl_amv_expr(F0, plain, S, F), ccl_amv_list(As0, value, S, As).
ccl_amv_expr(cond(C0, A0, B0), X, S, cond(C, A, B)) :- !, ccl_amv_expr(C0, plain, S, C), ccl_amv_expr(A0, X, S, A), ccl_amv_expr(B0, X, S, B).
ccl_amv_expr(comma(A0, B0), X, S, comma(A, B)) :- !, ccl_amv_expr(A0, plain, S, A), ccl_amv_expr(B0, X, S, B).
ccl_amv_expr(init(Is0), _, S, init(Is)) :- !, ccl_amv_init_items(Is0, S, Is).
ccl_amv_expr(compound_lit(T, I0), _, S, compound_lit(T, I)) :- !, ccl_amv_expr(I0, value, S, I).
ccl_amv_expr(stmt_expr(B0), _, S, stmt_expr(B)) :- !, ccl_amv_stmt(B0, S, B).
ccl_amv_expr(E0, _, S, E) :- E0 =.. [F|As0], memberchk(F, [index, member, arrow, postinc, postdec, preinc, predec, neg, pos, not, bitnot, addr, deref, cast, bin]), !,
    ccl_amv_list(As0, plain, S, As), E =.. [F|As].
ccl_amv_expr(E, _, _, E).
ccl_amv_list([], _, _, []).
ccl_amv_list([A0|As0], X, S, [A|As]) :- ccl_amv_expr(A0, X, S, A), ccl_amv_list(As0, X, S, As).
ccl_amv_init_items([], _, []).
ccl_amv_init_items([item(D, V0)|Is0], S, [item(D, V)|Is]) :- !, ccl_amv_expr(V0, value, S, V), ccl_amv_init_items(Is0, S, Is).
ccl_amv_init_items([X|Is0], S, [X|Is]) :- ccl_amv_init_items(Is0, S, Is).
%% the reads that met an instance: a count, which a read compares with the count before it (ccl_inst_since/1)
ccl_inst_touch :- ccl_global('$ccl_inst_count', C0, 0), C is C0 + 1, nb_setval('$ccl_inst_count', C).
ccl_inst_mark(C) :- ccl_global('$ccl_inst_count', C, 0).
ccl_inst_since(C0) :- ccl_global('$ccl_inst_count', C, 0), C > C0.
%% the instance's type as a specifier: its one specifier, or the type whole as typeof takes one
ccl_tmacro_spec_of(base([], [S]), S) :- !.
ccl_tmacro_spec_of(T, typeof(T)).
ccl_gnu_spec(Env, Sc, K, St0, Q0, S0, St, Q, S) --> { ccl_basic_type(K) }, !, ccl_specs(Env, Sc, St0, Q0, [K|S0], St, Q, S).
ccl_gnu_spec(Env, Sc, K, St0, Q0, S0, St, Q, S) --> { ccl_qualifier(K) }, !, ccl_specs(Env, Sc, St0, [K|Q0], S0, St, Q, S).
ccl_gnu_spec(Env, Sc, K, St0, Q0, S0, St, Q, S) --> ccl_specs(Env, Sc, [K|St0], Q0, S0, St, Q, S).
ccl_gnu_word('__signed', signed).      ccl_gnu_word('__signed__', signed).
ccl_gnu_word('__const', const).        ccl_gnu_word('__const__', const).
ccl_gnu_word('__volatile', volatile).  ccl_gnu_word('__volatile__', volatile).
ccl_gnu_word('__restrict', restrict).  ccl_gnu_word('__restrict__', restrict).
ccl_gnu_word('__inline', inline).      ccl_gnu_word('__inline__', inline).
ccl_gnu_word('_Decimal32', '_Decimal32').   ccl_gnu_word('_Decimal64', '_Decimal64').   ccl_gnu_word('_Decimal128', '_Decimal128').   % C23's decimal floating types (0.129): type words, read here as C23's other new keywords are (the lexers' tables are the language's), at every level as gcc reads them
ccl_gnu_word('__float128', '__float128').   % GNU's quad (1.6.96): a type word, LLVM's fp128
ccl_gnu_word('__int128', '__int128').   % GNU's and clang's 128-bit integer (0.117): a type word like `long', so `unsigned __int128' and `(__int128) x' read; the lowering gives it LLVM's i128
%% a C++ type name: `typename Q', `decltype(e)', or a qualified or template
%% name -- typedef(scoped(Path, N)), typedef(tmpl(N, Args)); a plain name is
%% left to the C heuristics, and in a block the name must be followed by what
%% a declarator starts with (`std::cout << x' is an expression)
ccl_cpp_type(Env, _, typedef(Q)) --> ccl_kw(typename), !, ccl_comma_here(S0), ccl_qname(Env, type, Q), { ccl_cdep_path(Q, S0) }.
ccl_cpp_type(_, _, decltype(E)) --> ccl_kw(decltype), !, ccl_line(L), ccl_comma_here(S0), ccl_p('('), ccl_decltype_operand(E), ccl_p(')'), { ccl_uneval_cpp(E, L, S0) }.
ccl_cpp_type(Env, Sc, builtin_type(N, As)) --> ccl_id(N), { ccl_builtin_type_name(N) }, ccl_p('('), ccl_builtin_args(Env, As), ccl_p(')'), ccl_type_follows(Sc), !.   % __remove_cv(T): a type from the compiler's trait
ccl_cpp_type(Env, Sc, typedef(Q)) --> ccl_qname_ahead(compound), ccl_comma_here(S0), ccl_qname(Env, type, Q), { compound(Q) }, ( { ccl_qname_typish(Env, Q), \+ ccl_param_no_type(Sc, Env, Q) }, ccl_type_follows(Sc) ; ccl_declarator_follows ), !, { ccl_cdep_path(Q, S0) }.
%% A PARENTHESIZED NAME OR MEMBER ACCESS IN decltype's OPERAND IS KEPT, `paren(E)' ([dcl.type.decltype]/1.3, /1.5; 0.197):
%% `decltype((x))' is a reference to x's type, where `decltype(x)' is x's declared type, and the reader keeps no
%% parentheses elsewhere; around any other expression they change nothing, and none is kept. A MEMBER ACCESS OVER ANY
%% OBJECT (1.6.21): `decltype((std::forward<A>(a).val))', libc++ 23's __value_visitor's result, was read as the member's
%% declared type, `double' where clang++ gives `double &', and so was `return (std::forward<A>(a).val);' under
%% decltype(auto) -- the parentheses were kept only over a chain from a name
ccl_decltype_operand(paren(E)) --> ccl_p('('), ccl_expr(E), ccl_p(')'), ccl_peek(p, ')'), { ccl_paren_matters(E) }, !.
ccl_decltype_operand(E) --> ccl_expr(E).
ccl_paren_matters(id(_)).
ccl_paren_matters(scoped(_, _)).
ccl_paren_matters(member(_, _)).
ccl_paren_matters(arrow(_, _)).
%% the compiler's builtins that name a TYPE (any other `__x(...)' is a call: the SDK's `(__istype(c, m))')
ccl_builtin_type_name(N) :- memberchk(N, ['__remove_cv', '__remove_const', '__remove_volatile', '__remove_cvref', '__remove_reference_t', '__remove_pointer',
                                          '__remove_extent', '__remove_all_extents', '__add_pointer', '__add_lvalue_reference', '__add_rvalue_reference',
                                          '__decay', '__make_signed', '__make_unsigned', '__underlying_type']).
%% a trait's arguments are types (`__is_same(T, int)'), else expressions
ccl_builtin_args(Env, [A|As]) --> ccl_builtin_arg(Env, A), !, ( ccl_p(','), !, ccl_builtin_args(Env, As) ; { As = [] } ).
ccl_builtin_args(_, []) --> [].
ccl_builtin_arg(Env, type(T)) --> ccl_type_name(Env, T0), ccl_targ_pack(T0, T), ccl_builtin_arg_end, !.
ccl_builtin_arg(_, E) --> ccl_assign_expr(E0), ccl_targ_pack(E0, E).
ccl_builtin_arg_end(S, S) :- S = [tok(p, V, _)|_], memberchk(V, [',', ')']).
%% the compiler's type traits, by name -- a FIXED list, since libc++ has functions of its own in the same spelling
%% (`__is_overaligned_for_new(__align)', `__is_pointer_in_range(...)'), which read as the calls they are
ccl_builtin_trait(N) :- atom(N), memberchk(N, ['__datasizeof', '__is_same', '__is_same_as', '__is_base_of', '__builtin_is_virtual_base_of', '__is_convertible', '__is_convertible_to', '__is_nothrow_convertible',
    '__is_constructible', '__is_nothrow_constructible', '__is_trivially_constructible', '__is_assignable', '__is_nothrow_assignable', '__is_trivially_assignable',
    '__is_destructible', '__is_nothrow_destructible', '__is_trivially_destructible', '__is_trivially_copyable', '__is_trivially_relocatable', '__is_trivial',
    '__is_standard_layout', '__is_pod', '__is_literal', '__is_literal_type', '__is_empty', '__is_polymorphic', '__is_abstract', '__is_final', '__is_sealed',
    '__is_aggregate', '__is_enum', '__is_scoped_enum', '__is_class', '__is_union', '__is_integral', '__is_floating_point', '__is_arithmetic', '__is_fundamental',
    '__is_scalar', '__is_object', '__is_compound', '__is_pointer', '__is_member_pointer', '__is_member_function_pointer', '__is_member_object_pointer',
    '__is_reference', '__is_lvalue_reference', '__is_rvalue_reference', '__is_referenceable', '__is_void', '__is_array', '__is_bounded_array', '__is_unbounded_array',
    '__is_function', '__is_const', '__is_volatile', '__is_signed', '__is_unsigned', '__is_nullptr', '__is_null_pointer', '__is_layout_compatible',
    '__is_pointer_interconvertible_base_of', '__is_implicit_lifetime', '__is_trivially_copy_constructible', '__is_trivially_move_constructible',
    '__has_virtual_destructor', '__has_trivial_destructor', '__has_trivial_constructor', '__has_trivial_copy', '__has_trivial_assign', '__has_nothrow_constructor',
    '__has_nothrow_copy', '__has_nothrow_assign', '__has_unique_object_representations', '__reference_binds_to_temporary', '__reference_constructs_from_temporary',
    '__reference_converts_from_temporary', '__array_rank', '__array_extent', '__builtin_offsetof', '__builtin_bit_cast',
    '__builtin_lt_synthesizes_from_spaceship', '__builtin_le_synthesizes_from_spaceship', '__builtin_gt_synthesizes_from_spaceship', '__builtin_ge_synthesizes_from_spaceship',   % LLVM 21's, which libc++'s C++20 comparators ask
    '__is_trivially_equality_comparable', '__builtin_is_virtual_base_of', '__builtin_is_implicit_lifetime', '__builtin_is_replaceable', '__is_bitwise_cloneable', '__builtin_is_cpp_trivially_relocatable']), !.
%% an unknown qualified name is a type where a declarator follows it (`ns::what &w', `ns::T x'), an expression where `(' does (`std::move(a)')
ccl_declarator_follows(S, S) :- S = [tok(K, V, _)|_], ( K == id ; K == p, memberchk(V, ['*', '&', '&&']) ; K == kw, ccl_qualifier(V) ), !.
%% a qualified name is a type when its last name is one: `S b(std::move(a))' declares no function taking a std::move
ccl_qname_typish(_, tmpl(N, _)) :- !, ( \+ ccl_fn_template(N) -> true ; nb_current('$ccl_alias_rhs', yes) ).                  % a template-id is a type unless the template is a FUNCTION's: `T &r(std::forward<U>(v))' declared a function taking a `std::forward<U>' (0.45's rule, which had covered the bare name `std::move' and not the explicit form)
ccl_qname_typish(Env, scoped(_, Last)) :- !, ccl_qname_typish(Env, Last).
ccl_qname_typish(Env, N) :- atom(N), ( ccl_known_typedef(Env, N) ; ccl_known_template(N), \+ ccl_fn_template(N) ; ccl_type_like_name(N) ), !.
ccl_type_like_name(N) :- memberchk(N, [string, wstring, size_t, ptrdiff_t, nullptr_t, byte, type, value_type, pointer, reference, const_reference, iterator, const_iterator, size_type, difference_type, element_type]).
%% A QUALIFIED NAME THAT NAMES NO TYPE DECLARES NO PARAMETER (0.186): before what ends an unnamed parameter, such a name
%% is an expression, and the declarator before the list an object's with an initializer ([dcl.ambig.res]). The
%% qualifier says so where the reader knows it: an enumeration's members are its enumerators ([dcl.enum]), and a class's
%% data member or member function hides a type of its name ([basic.scope.hiding]); and a last name that is a type only
%% as a class template's, with no arguments, would be a placeholder for a deduced class type, which never stands in a
%% function's parameter list ([dcl.type.class.deduct]/2). libc++ defines `inline constexpr partial_ordering
%% partial_ordering::less(_OrdResult::__less);', and wherever its class template `std::__less' had been read before --
%% <__algorithm/comp.h>, which <map>, <string> and <algorithm> read before <compare> at C++20 -- `_OrdResult::__less'
%% was a parameter's type, the definition a member function's declaration that no item keeps, and the orderings'
%% `less' undefined symbols; in a block, `int y(Q::less);' over a static `Q::less' declared a function.
%% `qualparam.cpp', `ordless.cpp'.
ccl_param_no_type(param, _, scoped(Path, N)) :- atom(N), last(Path, C), atom(C), ccl_tag(C, Ms), ( ccl_is_enum_tag(Ms) -> true ; ccl_value_member(Ms, N) ), !.
ccl_param_no_type(param, Env, scoped(_, N)) :- atom(N), \+ ccl_known_typedef(Env, N), \+ ccl_type_like_name(N).
ccl_value_member(Ms, N) :- is_list(Ms), ( memberchk(member(_, N, _), Ms) ; memberchk(method(_, _, _, N, _, _, _), Ms) ), !.
ccl_type_follows(Sc) --> { memberchk(Sc, [file, param, member, typename]) }, !.
ccl_type_follows(_) --> ( ccl_peek(id, _), ! ; ccl_peek(p, '*'), ! ; ccl_peek(p, '&'), ! ; ccl_peek(p, '&&'), ! ; ccl_paren_declarator_ahead ).
%% ... or a PARENTHESIZED declarator of a pointer or a reference (0.161; [stmt.ambig]: what can be a declaration is one): `ns::T (*a)(ns::T)
%% = nullptr;' in a block declares a pointer to function, and read as the call of a functional cast it named an `a' that nothing declared
ccl_paren_declarator_ahead(S, S) :- S = [tok(p, '(', _), tok(p, V, _)|_], memberchk(V, ['*', '&', '&&']), !.
%% a qualified name: ::a::b<args>::c -- an atom for a plain name, tmpl(N, Args)
%% for a template-id, scoped(Path, Last) for a chain (global first for a leading
%% ::). Mode type takes `N <' as a template-id when N is a known template or the
%% arguments read as such and end before a declarator; mode expr only when known.
ccl_qname(Env, Mode, Q) --> ccl_p('::'), !, ccl_qseg(Env, Mode, S0), ccl_qrest(Env, Mode, [S0], global, Q).
ccl_qname(Env, Mode, Q) --> ccl_qseg(Env, Mode, S0), ccl_qrest(Env, Mode, [S0], none, Q).
ccl_qrest(Env, Mode, Acc, Lead, Q) --> ccl_p('::'), ccl_kw(template), !, ccl_id(N), ( ccl_targs(Env, As), !, { Seg = tmpl(N, As) } ; { Seg = N } ), ccl_qrest(Env, Mode, [Seg|Acc], Lead, Q).   % X<T>::template f<U>: a dependent template; `X<T>::template f' alone names the member template (C++20's common_reference hands `__xref<_Tp>::template __apply' as a template template argument)
ccl_qrest(Env, Mode, Acc, Lead, Q) --> ccl_p('::'), ccl_qseg(Env, Mode, S), !, ccl_qrest(Env, Mode, [S|Acc], Lead, Q).
ccl_qrest(_, _, [S], none, S) --> !.
ccl_qrest(_, _, [Last|Rev], Lead, scoped(Path, Last)) --> { reverse(Rev, P0), ( Lead == global -> Path = [global|P0] ; Path = P0 ) }.
ccl_qseg(_, _, decltype(E)) --> ccl_kw(decltype), !, ccl_line(L), ccl_comma_here(S0), ccl_p('('), { ccl_targ_save(D) }, ( ccl_expr(E), !, { ccl_targ_restore(D) } ; { ccl_targ_restore(D), fail } ), ccl_p(')'), { ccl_uneval_cpp(E, L, S0) }.   % decltype(e)::value
ccl_qseg(_, _, operator(Op)) --> ccl_kw(operator), !, ccl_op_name(Op).                        % ::operator new(n), std::operator+(a, b)
ccl_qseg(Env, Mode, S) --> ccl_id(N), ( ccl_targs_start(N, Mode), ccl_targs(Env, As), { S = tmpl(N, As) }, ! ; { S = N } ).
ccl_targs_start(N, _) --> ccl_peek(p, '<'), { ccl_known_template(N) }, !.
ccl_targs_start(_, type) --> ccl_targs_ahead.
ccl_targs_ahead(S, S) :- S = [tok(p, '<', _)|T], ccl_skip_targs(T, 1, R), ccl_targs_follow(R).
ccl_skip_targs([tok(p, '<', _)|T], D, R) :- !, D1 is D + 1, ccl_skip_targs(T, D1, R).
ccl_skip_targs([tok(p, '>', _)|T], 1, T) :- !.
ccl_skip_targs([tok(p, '>', _)|T], D, R) :- !, D1 is D - 1, ccl_skip_targs(T, D1, R).
ccl_skip_targs([tok(p, '>>', L)|T], 1, [tok(p, '>', L)|T]) :- !.
ccl_skip_targs([tok(p, '>>', _)|T], 2, T) :- !.   % a `>>' that closes BOTH lists ends the scan (0.201: `ns::Unknown<ns::B<int>> x;' with the outer template unknown failed where `> >' read)
ccl_skip_targs([tok(p, '>>', _)|T], D, R) :- !, D1 is D - 2, D1 >= 1, ccl_skip_targs(T, D1, R).
ccl_skip_targs([tok(p, '(', _)|T], D, R) :- !, ccl_scan_parens(T, 0, T1), ccl_skip_targs(T1, D, R).
ccl_skip_targs([tok(p, V, _)|_], _, _) :- memberchk(V, [';', '{', '}']), !, fail.
ccl_skip_targs([_|T], D, R) :- ccl_skip_targs(T, D, R).
ccl_targs_follow([tok(K, V, _)|_]) :- ( K == id ; K == p, memberchk(V, ['*', '&', '&&', '::', ',', ')', '>', '>>', ';', '{', '(', '...', '=', '[']) ; K == kw, ccl_qualifier(V) ), !.
ccl_targs(Env, As) --> ccl_p('<'), ( ccl_targ_list(Env, As), ! ; { As = [] } ), ccl_tclose.
ccl_targ_list(Env, [A|As]) --> ccl_targ(Env, A), ( ccl_p(','), !, ccl_targ_list(Env, As) ; { As = [] } ).
ccl_targ(_, _, T0, _) :- T0 = [tok(id, N, L), tok(p, '*', _), tok(p, P, _)|_], memberchk(P, ['>', ',']), \+ nb_current('$ccl_lib_unit', yes), ccl_local_variable(N), \+ ccl_known_typedef(genv, N), !, ccl_far(L), ccl_refuse(['expected expression']).   % AN OBJECT'S NAME AND A `*' AS A TEMPLATE'S ARGUMENT (1.6.68): `B<x *>' over a local x is clang++'s `expected expression', where the read gave up at its item
ccl_targ(Env, A) --> ccl_targ_type(Env, A0), ccl_targ_pack(A0, A), ccl_targ_end, !.
ccl_targ(_, A) --> ccl_line(L), ccl_targ_expr(A0), ccl_targ_pack(A0, A), { ccl_targ_const(L, A0) }.
ccl_targ(Env, A) --> ccl_cpp_unknown_type(either, N), ccl_abstract_or_declarator(Env, base([], [typedef(N)]), Name, A), { Name == anon }, ccl_targ_end, !.   % ... an unknown name's type that no expression reads, `B<U *>' (1.6.63)
%% A TYPE ARGUMENT NAMES NO DECLARATOR: `cond<A::value && B::value, X, Y>' read `A::value &&' as an rvalue
%% reference whose declarator-id was `B::value' (the id a declarator may end with since 0.44), swallowed the
%% second half of the condition and gave the alias one argument too few -- libc++'s pair writes exactly that
%% (`__conditional_t<is_copy_assignable<first_type>::value && is_copy_assignable<second_type>::value, pair,
%% __nat>'). An abstract declarator, or it is no type argument and the expression is read instead.
ccl_targ_type(Env, T) --> ccl_decl_specs(Env, typename, _, Base), ccl_abstract_or_declarator(Env, Base, Name, T), { Name == anon }.
%% an expression inside `< >': any assignment-expression, a `>' closing it (ccl_op_open/1)
ccl_targ_expr(E) --> { ccl_targ_enter }, ( ccl_assign_expr(E), !, { ccl_targ_leave } ; { ccl_targ_leave, fail } ).
%% A TEMPLATE'S ARGUMENT THAT IS NO CONSTANT EXPRESSION (1.6.196; [temp.arg.nontype]/2, [expr.const]/5): `T<n>' over a variable, `T<1 / 0>',
%% `T<2147483647 + 1>' and `T<g()>' of a function that is not constexpr were each taken, an instance by the expression's spelling, and
%% `U<300>' over an `unsigned char' parameter too. The parse may leave the road that it reads an argument on, so it keeps each such
%% expression with its note, and the binding of a class template's value parameter refuses it (cpp_targ_faulty/4)
ccl_targ_const(L, E) :- ( ccl_lang(cpp), compound(E), ccl_prog_text, \+ ccl_use_in_tmpl, integer(L), ccl_targ_fault(L, E, K) -> ( nb_current('$ccl_targ_faults', Fs) -> true ; Fs = [] ), nb_setval('$ccl_targ_faults', [f(E, K)|Fs]) ; true ).
ccl_targ_fault(L, E, none) :- ccl_cpp_ub(E, U), !, dr_ub_words(U, Nt), ccl_here(F, _), ccl_ref_note(F, L, ['non-type template argument is not a constant expression'], [n(F, L, Nt)]).
ccl_targ_fault(L, E, none) :- ccl_nc_why(L, E, F, Ns), ccl_nc_sure(E, F, L, 4, Ns), !, ccl_ref_note(F, L, ['non-type template argument is not a constant expression'], Ns).
ccl_targ_fault(_, E, V) :- catch(ccl_const_eval(E, V), _, fail), integer(V), ( V < 0 ; V > 127 ), !.
ccl_targ_fault(_, E, fp(A)) :- catch(( ccl_type_of(E, T), ccl_is_float(T), ir_type_text(T, A) ), _, fail), !.
ccl_targ_pack(A, pack(A)) --> ccl_p('...'), !.                                       % `Ts...': the pack expanded
ccl_targ_pack(A, A) --> [].
ccl_targ_end(S, S) :- S = [tok(p, V, _)|_], memberchk(V, [',', '>', '>>']).
%% the closing `>' of template arguments; a `>>' closes two, so one is left
ccl_tclose(S0, S) :- S0 = [tok(p, '>', _)|S], !.
ccl_tclose([tok(p, '>>', L)|T], [tok(p, '>', L)|T]).
ccl_known_template(N) :- ccl_set_has('$ccl_tmpls', N), \+ ccl_value_param(N).   % ... unless a VALUE PARAMETER of the item has the name (0.117): `template <size_t __count, __enable_if_t<__count < _Dt, int> = 0>' of <random> read `__count <' as the algorithm's template-id
ccl_note_template(N) :- atom(N), N \== none, ccl_set_add('$ccl_tmpls', N).
ccl_note_template(_).
%% a class or enum name is a type name from its declaration on, for the unit
ccl_add_env(N) :- atom(N), ( ccl_set_add_new('$ccl_envs', N) -> ccl_env_log([N]) ; true ).

ccl_storage(K) :- memberchk(K, [typedef, extern, static, auto, register, inline, '_Noreturn', mutable, explicit, virtual, friend]).   % _Thread_local and thread_local are the qualifier above
ccl_qualifier(K) :- memberchk(K, [const, volatile, restrict, '_Atomic', constexpr, consteval, constinit]).
ccl_basic_type(K) :- memberchk(K, [void, char, short, int, long, float, double, signed, unsigned, '_Bool', '_Complex', '_Float16', bool, wchar_t, char16_t, char32_t, char8_t, '_Decimal32', '_Decimal64', '_Decimal128', '__int128', '__float128']).   % _Float16: the SDK's math.h, half; __int128 (0.117), GNU's 128-bit integer, read through ccl_gnu_word

%% Scope is file, block, param, member or typename. `name x' is a type
%% anywhere. `name *' is a type wherever an expression cannot stand: at file
%% scope, in a parameter list, in a struct, in a cast or sizeof -- everywhere
%% but a block, where `a * b;' is arithmetic.
ccl_typedef_name(Env, _, N) --> ccl_comma_here(S0), ccl_id(N0), { ccl_known_typedef(Env, N0), \+ ccl_local_variable(N0), ccl_typedef_ver(N0, N) }, !, { ccl_cdep_type(N0, S0) }.
ccl_typedef_name(_, _, N) --> ccl_id(N), { \+ ccl_gnu_word(N) }, ccl_peek(id, M), { \+ ccl_gnu_word(M) }, !.   % name x
ccl_typedef_name(_, Sc, N) --> { memberchk(Sc, [file, param, member]) }, ccl_id(N), { \+ ccl_gnu_word(N) }, ccl_peek(p, '*'), !.   % name * x
%% in a C++ parameter list a lone name before `,' or `)' is an UNNAMED PARAMETER of that type -- nothing else can stand there --
%% unless the name is a declared object, which is the vexing parse `T x(a, b);' reading its arguments (0.93): libc++ 18's
%% shared_ptr.h writes `atomic_load_explicit(const shared_ptr<_Tp> *, memory_order)' with `memory_order' declared only under an
%% atomic header this configuration does not take (`__has_keyword(_Atomic)' answers 0 here), and the read of <iostream> stopped
%% there, silently, 320 items in, `cout' never reached
ccl_typedef_name(_, param, N) --> ccl_cpp, ccl_id(N), { \+ ccl_gnu_word(N), \+ ccl_declared(N, _), \+ ccl_blockdecl }, ccl_peek(p, V), { memberchk(V, [',', ')']) }, !.
%% in a cast or sizeof, `(name *' is a type only when the star is the last
%% thing before `)' -- or another star, a qualifier or `[' -- because `(x * y)'
%% is a product, and so is `(x * y[0])'
ccl_typedef_name(_, typename, N) --> ccl_id(N), { \+ ccl_gnu_word(N) }, ccl_stars_then_end, !.
%% `(name)' followed by `{' is a compound literal of that type, and `(name)'
%% followed by a name or a literal is a cast -- neither can be an expression
%% in parentheses, so the name is a type from a header the reader has not seen
ccl_typedef_name(_, typename, N) --> ccl_id(N), { \+ ccl_gnu_word(N) }, ccl_cast_ahead, !.
%% `(name[' with an empty pair, or with the brackets closed and then `) {',
%% is an array type in a compound literal: an index would need an expression
ccl_typedef_name(_, typename, N) --> ccl_id(N), { \+ ccl_gnu_word(N) }, ccl_array_type_ahead, !.
%% in a block, `name * name' followed by `=' `;' `,' `[' or an attribute is a
%% declaration of a pointer -- `a * b = c' is no expression -- so the name is
%% a type; `a * b;' alone stays a product, as a C compiler would read it too
ccl_typedef_name(_, block, N) --> ccl_id(N), { \+ ccl_gnu_word(N) }, ccl_ptr_decl_ahead, !.
%% ... and in C++ `name & name =' and `name && name =' are a reference's declaration -- `a & b = c' assigns to no lvalue -- where
%% the name is no object (1.6.63, reader 225): `U &r = a;' over a `U' that nothing declares was the expression `(U & r) = a'
ccl_typedef_name(_, block, N) --> ccl_cpp, ccl_id(N), { \+ ccl_gnu_word(N), \+ ccl_local_variable(N), \+ ccl_declared(N, _) }, ccl_ref_decl_ahead, !.
%% A NAME DECLARED AS A VARIABLE IN AN OPEN FRAME IS NO TYPE NAME THERE ([basic.scope.hiding], [basic.lookup.unqual]; reader version 112): a
%% program's `const char *path' hides the filesystem's `path', and `std::ofstream out(path);' was a function declaration
%% of a parameter of type `path' -- the vexing parse -- where the variable's initializer was meant (0.117).
ccl_local_variable(N) :- ccl_fr_find('$ccl_scope', N, _).
ccl_local_variable(N) :- ccl_value_param(N).
%% A VALUE TEMPLATE PARAMETER HIDES A TYPEDEF OF ITS NAME for its item (reader version 113; [basic.scope.temp]): the class-scope
%% names of every class read before stay in the env (an out-of-class member's body needs them), and a `typedef int _Size;' in one
%% of libc++'s classes made `bitset<_Size>' of `template <size_t _Size>' a TYPE argument, so none of std::bitset's members
%% defined out of the class matched the instance bitset<16> (`_Size' bound no value) and its `set', `flip', `count' and `test'
%% stayed declarations -- an undefined reference at the link
ccl_value_param(N) :- nb_current('$ccl_vhead', H), memberchk(N, H), !.
ccl_value_param(N) :- nb_current('$ccl_vparams', Fs), member(F, Fs), memberchk(N, F), !.
ccl_vhead_add(N) :- ( atom(N), N \== anon -> ( nb_current('$ccl_vhead', H) -> true ; H = [] ), nb_setval('$ccl_vhead', [N|H]) ; true ).
ccl_stars_then_end(S, S) :- S = [tok(p, '*', _)|T], ccl_stars_end(T).
ccl_stars_end([tok(p, '*', _)|T]) :- !, ccl_stars_end(T).
ccl_stars_end([tok(kw, Q, _)|T]) :- ccl_qualifier(Q), !, ccl_stars_end(T).
ccl_stars_end([tok(p, V, _)|_]) :- memberchk(V, [')', '[', ',']).
ccl_cast_ahead(S, S) :- S = [tok(p, ')', _), tok(K, V, _)|_], ( K == p, V == '{' ; memberchk(K, [id, int, float, floatf, floatl, floatq, floatudl, dec32, dec64, dec128, str, chr, uint, long, ulong, llong, ullong]) ).
ccl_array_type_ahead(S, S) :- S = [tok(p, '[', _), tok(p, ']', _)|_], !.
ccl_array_type_ahead(S, S) :- S = [tok(p, '[', _)|T], ccl_skip_brackets(T, R), R = [tok(p, ')', _), tok(p, '{', _)|_].
ccl_skip_brackets([tok(p, ']', _)|T], T) :- !.
ccl_skip_brackets([tok(p, '[', _)|T], R) :- !, ccl_skip_brackets(T, T1), ccl_skip_brackets(T1, R).
ccl_skip_brackets([_|T], R) :- ccl_skip_brackets(T, R).
ccl_ptr_decl_ahead(S, S) :- S = [tok(p, '*', _)|T], ccl_ptr_decl_rest(T).
ccl_ptr_decl_rest([tok(p, '*', _)|T]) :- !, ccl_ptr_decl_rest(T).
ccl_ptr_decl_rest([tok(kw, Q, _)|T]) :- ccl_qualifier(Q), !, ccl_ptr_decl_rest(T).
ccl_ptr_decl_rest([tok(id, _, _), tok(K, V, _)|_]) :- ( K == p, memberchk(V, ['=', ',', '[']) ; K == id, ccl_gnu_word(V) ).
ccl_ref_decl_ahead(S, S) :- S = [tok(p, R, _), tok(id, _, _), tok(p, '=', _)|_], memberchk(R, ['&', '&&']).
%% AN UNKNOWN NAME WHERE ONLY A TYPE CAN STAND IS A TYPE IN C++ (1.6.63, reader 225): after `new', in a named cast's `<...>', on
%% an alias's right side and as a template argument that no expression reads -- a name that is no typedef, no object and no
%% word of GNU's, in the program's code alone; the desugaring names it as clang++ does, `unknown type name 'U''. Each was the
%% reader's `syntax error: could not read this item'. Asked after the reader's own type names fail, never before them. WHERE
%% ONLY A TYPE CAN STAND, AN OBJECT'S NAME IS NO TYPE EITHER (1.6.64, reader 226; the site `type'): `new x', `static_cast<x>(2)'
%% and `using A = x;' over an object, a local, a function or a member x are clang++'s `unknown type name 'x'', where they
%% were the reader's syntax error; a template argument, where an expression may stand, takes no object's name (`either')
ccl_cpp_unknown_type(Where, N) --> ccl_cpp, { \+ nb_current('$ccl_lib_unit', yes) }, ccl_id(N), { \+ ccl_gnu_word(N), \+ ccl_known_typedef(genv, N), ( Where == type -> true ; \+ ccl_local_variable(N), \+ ccl_declared(N, _) ) }.
ccl_new_specs(Env, Base) --> ccl_decl_specs(Env, typename, _, Base).
ccl_new_specs(_, base([], [typedef(N)])) --> ccl_cpp_unknown_type(type, N).
ccl_cast_type(Env, T) --> ccl_type_name(Env, T).
ccl_cast_type(Env, T) --> ccl_cpp_unknown_type(type, N), ccl_abstract_or_declarator(Env, base([], [typedef(N)]), Name, T), { Name == anon }.
%% the GNU words that are never a type name; other __names (__builtin_va_list,
%% __int128, __darwin_size_t) are typedefs and types like any other
ccl_gnu_word(W) :- memberchk(W, ['__attribute__', '__attribute', '__extension__', '__inline__', '__inline', '__thread',
    '__restrict', '__restrict__', '__volatile__', '__const', '__asm', '__asm__', '__typeof__', '__typeof',
    '_Nonnull', '_Nullable', '_Null_unspecified', '__nonnull', '__nullable', '__null_unspecified',
    '__real__', '__imag__']).   % GNU's component operators: `__real__ z = 5.0' is a statement, never `name x' (0.101)
ccl_gnu_word(typeof) :- ccl_typeof_word(typeof).   % where the mode makes it a keyword (0.214)
ccl_gnu_word(asm) :- ccl_asm_keyword.

%% GNU's typeof(expr) or typeof(type), a type specifier; Cicili's `let' emits it
ccl_typeof(typeof(X)) --> ccl_id(T), { ccl_typeof_word(T) }, ccl_p('('), ccl_line(TL), ccl_comma_here(TS),   % C23 standardized typeof; typeof_unqual DROPS the qualifiers (its operand wrapped `unqual(X)', which the resolution reads)
    ( ccl_type_name([], X0), ccl_peek(p, ')'), { ccl_typeof_type(X0), ccl_dep_at(TL, sizeof_type(X0), TS) }, ! ; ccl_expr(E0), { ccl_dep_at(TL, E0, TS), ccl_typeof_words(TL, E0, TS), ccl_typeof_here(E0, X0) } ), ccl_p(')'), { ( memberchk(T, [typeof_unqual, '__typeof_unqual__', '__typeof_unqual']) -> X = unqual(X0) ; X = X0 ) }.
%% A typeof OF AN EXPRESSION IS ITS TYPE WHERE IT STANDS (1.6.2; C23 6.7.3.6/4, GNU's typeof; the forms beside the review's
%% ninth item): the reader resolves the operand's type in the scope that it reads, and the specifier holds that type --
%% typeof(base([], [int])), no name of a block's object that a later pass asks out of its block. A statement
%% expression's last value `(__typeof__(m))x' was asked its type after the block that declares m, and a block's
%% `__typeof__(b)' took the type of the first b that the lowering met (ir_scoped_type/1). In C, and in a C text in C++;
%% an expression that the read cannot type, or whose type is no type term (a vector's), keeps its typeof for the passes
ccl_typeof_here(E, X) :-
    (   ( ccl_lang(c) -> true ; nb_current('$ccl_use_off', o(yes)) ),
        catch(ccl_type_of(E, T0), _, fail), T0 \== unknown, catch(ccl_resolve_type(T0, T1), _, fail), ccl_place_free(T1, X0), ccl_type_term(X0)
    ->  ( X0 = base(_, [void]), ccl_spell_operand(E, S) -> X = spelled(S, X0) ; X = X0 )   % a void operand's spelling, for a void variable's words (1.6.41)
    ;   X = E ).
%% `typeof(K)' of an OBJECT is its expression: a lone identifier the tables do not know as a type name is
%% not one, and C's heuristics would have taken it for a typedef (C23 standardized typeof, so this matters now)
ccl_typeof_type(X) :- \+ ( X = base(_, [typedef(N)]), atom(N), \+ ccl_typedef_of(N, _), \+ ccl_tag(N, _) ).
%% THE typeof WORDS BY THE LANGUAGE, ITS LEVEL AND ITS MODE (0.214), as clang has them: `typeof' a keyword in C23 and in
%% a GNU mode (gnu17, gnu++20, no -std), a name of the program's under -std=c17 and -std=c++20; `typeof_unqual' C23's
%% alone; `__typeof__' and `__typeof' always. Both were keywords everywhere, and `int typeof = 1;' was refused
ccl_typeof_word(W) :- memberchk(W, ['__typeof__', '__typeof', '__typeof_unqual__', '__typeof_unqual']), !.   % GNU's spelling of typeof_unqual at every level, as clang reads it (1.6.84): `__typeof_unqual__(c) m;' under -std=c17 was a syntax error
ccl_typeof_word(typeof) :- !, ( ccl_c23_ -> true ; \+ nb_current('$ccl_iso', yes) ).
ccl_typeof_word(typeof_unqual) :- ccl_c23_.

%% GNU's __attribute__((...)), __extension__ and friends: read and dropped,
%% because Cicili's own emitted C carries them (cleanup, unused, ...)
ccl_attrs --> ccl_gnu_attr, !, ccl_attrs.
ccl_attrs --> [].
%% ONE LOOK FIRST (0.187): an attribute begins with `[', `alignas' or one of ccl_attr_word/1's words, and the rule is
%% asked before nearly every specifier, member and item -- 419,449 times in a read of <thread>'s flattened text, nearly
%% all of them failing through its eight clauses, 0.57 s of the read's 20.5 s (0.06 s with the look). The token decides
%% at once whether any clause can take it; an identifier that none takes is noted as the farthest line reached, as the
%% clauses' `ccl_id(A)' noted it before they failed.
ccl_gnu_attr(S0, S) :- S0 = [tok(K, V, L)|_], ccl_attr_start(K, V, L), ccl_gnu_attr_(S0, S).
ccl_attr_start(p, '[', _) :- !.
ccl_attr_start(kw, alignas, _) :- !.
ccl_attr_start(id, V, L) :- ( ccl_attr_word(V) -> true ; ccl_far(L), fail ).
ccl_attr_word(alignas).            ccl_attr_word('_Alignas').          ccl_attr_word('__attribute__').
ccl_attr_word('__attribute').      ccl_attr_word('__asm').             ccl_attr_word('__asm__').
ccl_attr_word('_Nonnull').         ccl_attr_word('_Nullable').         ccl_attr_word('_Null_unspecified').
ccl_attr_word('__nonnull').        ccl_attr_word('__nullable').        ccl_attr_word('__null_unspecified').
ccl_attr_word('__extension__').    ccl_attr_word('__inline__').        ccl_attr_word('__inline').
ccl_attr_word('__restrict').       ccl_attr_word('__restrict__').      ccl_attr_word('__volatile__').
ccl_attr_word('__const').
ccl_attr_word(asm) :- ccl_asm_keyword.
%% `asm' IS GNU'S KEYWORD IN C AND C++'S IN EVERY MODE (0.214), `__asm__' as clang reads it: `int f(void) asm("g");' is the
%% label under -std=gnu17, no -std and -std=c++20; under -std=c17 and -std=c23 `asm' is a name of the program's. It was a
%% name everywhere, and the label a syntax error
ccl_asm_keyword :- ( ccl_lang(cpp) -> true ; \+ nb_current('$ccl_iso', yes) ).
%% GNU'S INLINE ASSEMBLY (0.215; GCC's manual, How to Use Inline Assembly Language in C Code; C17 J.5.10, C++'s
%% asm-declaration [dcl.asm]), read as clang reads it: at file scope `asm ( string ) ;' is the module's, gnu_asm_file(L,
%% Text); in a block `asm [volatile] [inline] [goto] ( template [: outputs [: inputs [: clobbers [: labels]]]] ) ;' a
%% statement, gnu_asm(L, basic(Text)) where no colon follows the template and gnu_asm(L, ext(Quals, Text, Outputs,
%% Inputs, Clobbers, Labels)) where one does, an operand op(Name, Constraint, Expr), its symbolic name `none' or the
%% `[name]' before it; `::' is two colons. Text is the joined literals' codes. Both were syntax errors, and in C++ a
%% file-scope asm was taken for a leading attribute and dropped
ccl_asm_word --> ccl_id(A), { ( memberchk(A, ['__asm', '__asm__']) -> true ; A == asm, ccl_asm_keyword ) }.
ccl_asm_text(Cs) --> [tok(str, S0, _)], ccl_strings(S0, Cs).
ccl_gnu_asm_stmt(gnu_asm(L, A)) --> ccl_line(L), ccl_asm_word, ccl_asm_quals(Qs), ccl_p('('), ccl_asm_text(T), ccl_asm_tail(Qs, T, A), ccl_p(';').
ccl_asm_quals([Q|Qs]) --> ccl_asm_qual(Q), !, ccl_asm_quals(Qs).
ccl_asm_quals([]) --> [].
ccl_asm_qual(volatile) --> ( ccl_kw(volatile) ; ccl_id('__volatile__') ; ccl_id('__volatile') ), !.
ccl_asm_qual(inline) --> ( ccl_kw(inline) ; ccl_id('__inline__') ; ccl_id('__inline') ), !.
ccl_asm_qual(goto) --> ccl_kw(goto), !.
ccl_asm_tail(_, T, basic(T)) --> ccl_p(')'), !.
ccl_asm_tail(Qs, T, ext(Qs, T, Os, Is, Cs, Ls)) --> ccl_asm_sections(0, [], Ss), ccl_p(')'),
    { ccl_asm_section(1, Ss, Os), ccl_asm_section(2, Ss, Is), ccl_asm_section(3, Ss, Cs), ccl_asm_section(4, Ss, Ls) }.
ccl_asm_sections(I0, Ss0, Ss) --> ( ccl_p(':'), { I1 is I0 + 1 } ; ccl_p('::'), { I1 is I0 + 2 } ), !, ccl_asm_items(I1, Items), ccl_asm_sections(I1, [I1-Items|Ss0], Ss).
ccl_asm_sections(_, Ss, Ss) --> [].
ccl_asm_section(K, Ss, Items) :- ( memberchk(K-Items0, Ss) -> Items = Items0 ; Items = [] ).
ccl_asm_items(K, Os) --> { K =< 2 }, !, ccl_asm_operands(Os).
ccl_asm_items(3, Cs) --> !, ccl_asm_clobbers(Cs).
ccl_asm_items(_, Ls) --> ccl_asm_labels(Ls).
ccl_asm_operands([O|Os]) --> ccl_asm_operand(O), !, ( ccl_p(',') -> ccl_asm_operands(Os) ; { Os = [] } ).
ccl_asm_operands([]) --> [].
ccl_asm_operand(op(N, C, E)) --> ( ccl_p('['), ccl_id(N0), ccl_p(']') -> { N = N0 } ; { N = '' } ), ccl_asm_text(C0), { atom_codes(C, C0) }, ccl_p('('), ccl_expr(E), ccl_p(')').
ccl_asm_clobbers([C|Cs]) --> ccl_asm_text(C0), !, { atom_codes(C, C0) }, ( ccl_p(',') -> ccl_asm_clobbers(Cs) ; { Cs = [] } ).
ccl_asm_clobbers([]) --> [].
ccl_asm_labels([L|Ls]) --> ccl_id(L), !, ( ccl_p(',') -> ccl_asm_labels(Ls) ; { Ls = [] } ).
ccl_asm_labels([]) --> [].
%% C++'S `alignas' BEFORE A DECLARATION IS ITS SPECIFIER, never an attribute to drop (0.194; [dcl.align]): the rules that drop
%% an attribute before a file-scope item or a member leave it to the specifiers, which make it the qualifier `aligned(E)', as
%% C's reader makes `_Alignas'. Dropped, `alignas(8) char c;' was a member of alignment 1 and `alignas(32) char g[3];' a
%% global of alignment 1 -- libc++'s `std::array<T, 0>', libc++ 21's `make_shared' block and atomic_ref's aligner among them
ccl_not_alignas(S, S) :- \+ S = [tok(kw, alignas, _)|_], \+ ( S = [tok(id, '_Alignas', _)|_], ccl_lang(cpp) ).   % ... and C11's spelling, which clang++ takes too (1.6.196): `struct { _Alignas(16) int a; }' had four bytes in C++, and `_Alignas(64) int l;' lay anywhere
ccl_gnu_attr_ --> ccl_p('['), ccl_p('['), !, ccl_skip_attr.                      % C23 took C++'s [[nodiscard]] and kin, which clang reads at every level of C (1.6.84)
ccl_gnu_attr_ --> ccl_c23, ccl_id(alignas), !, ccl_p('('), ccl_balanced, ccl_p(')').
ccl_gnu_attr_ --> ccl_id('_Alignas'), !, ccl_p('('), ccl_balanced, ccl_p(')').                        % C11's _Alignas on a declaration: read and dropped, as C23's alignas is
ccl_gnu_attr_ --> ccl_cpp, ccl_kw(alignas), !, ccl_p('('), ccl_balanced, ccl_p(')').           % alignas(T), alignas(16): dropped, as the attributes are                         % C++'s [[nodiscard]] and kin, dropped
ccl_gnu_attr_ --> ccl_id(A), { memberchk(A, ['__attribute__', '__attribute']) }, !, ccl_p('('), ccl_p('('), ccl_hidden_note, ccl_vec_note, ccl_layout_note, ccl_balanced, ccl_p(')'), ccl_p(')').
ccl_gnu_attr_ --> ccl_asm_word, !, ccl_p('('), ( ccl_asm_string(S) -> { nb_setval('$ccl_asm', S) } ; ccl_balanced ), ccl_p(')').   % int f(void) __asm("_f"): the LABEL noted (0.194), which the declarator takes (ccl_asm_take/2)
%% ... AND A NULLABILITY WORD MAY CARRY AN ARGUMENT LIST: glibc's `__nonnull(params)' reaches this
%% reader as `_Nonnull ( ( 1 ) )' -- a spelling no compiler emits on purpose. It is ours: the
%% predefined table is clang's, so `__clang__' is defined, while `__has_attribute' answers 0
%% (ccl_pp's plainest path), and glibc's sys/cdefs.h takes a branch neither compiler would.
%% Apple's headers write the bare word, so the clause below still serves them; taken bare here,
%% the `((1))' stopped the read of <stdio.h> at fclose, 69 lines before printf was declared, and
%% a partial read is silent (0.44) -- which is why it surfaced as `undeclared(printf)'.
ccl_gnu_attr_ --> ccl_id(A), { memberchk(A, ['_Nonnull', '_Nullable', '_Null_unspecified', '__nonnull', '__nullable', '__null_unspecified']) },
    ccl_peek(p, '('), !, ccl_p('('), ccl_balanced, ccl_p(')').
ccl_gnu_attr_ --> ccl_id(A), { memberchk(A, ['__extension__', '__inline__', '__inline', '__restrict', '__restrict__', '__volatile__', '__const',
                                             '_Nonnull', '_Nullable', '_Null_unspecified', '__nonnull', '__nullable', '__null_unspecified']) }.
%% an ASM LABEL is string literals alone, joined: glibc's `__asm__ ("" "__isoc23_strtol")' (__ASMNAME over an empty
%% __USER_LABEL_PREFIX__)
ccl_asm_string(Sym) --> ccl_asm_text(Cs), ccl_peek(p, ')'), { atom_codes(Sym, Cs) }.
ccl_skip_attr --> ccl_p(']'), ccl_p(']'), !.
%% ... and ONE attribute is not dropped: `[[no_unique_address]]' ([dcl.attr.nouniqueaddr]) is C++20's empty
%% base optimization for a MEMBER, and libc++ marks every container's allocator and comparator with it. It is
%% noted as it goes past and taken by the member declarator, since the attributes sit inside ccl_decl_specs,
%% which every declaration in both languages shares.
ccl_skip_attr --> [tok(id, W, _)], { ccl_nua_word(W) }, !, { nb_setval('$ccl_nua', yes) }, ccl_skip_attr.
%% ... and GCC'S `packed' AND `aligned' IN THE STANDARD SPELLING (0.205): `[[gnu::packed]]', `[[gnu::aligned(8)]]', `[[__gnu__::
%% __aligned__(N)]]' -- libc++ 21's atomic_ref aligns its `_Aligned_Tp' so, which the lowering's atomics read -- noted as the
%% `__attribute__' form is (ccl_layout_note//0) and taken where it stands alike. They were dropped: `std::atomic_ref<P>' over a
%% struct of two shorts called libatomic's generic `__atomic_load', which the link does not find where clang's build has a
%% lock-free load of the alias's required alignment
ccl_skip_attr --> ccl_gnu_scope, [tok(id, W, _)], { ccl_packed_word(W) }, ccl_no_paren, !, { nb_setval('$ccl_packed', yes) }, ccl_skip_attr.
ccl_skip_attr --> ccl_gnu_scope, [tok(id, W, _)], { ccl_aligned_word(W) }, ccl_p('('), ccl_line(GL), ccl_comma_here(GS), ccl_cond_expr(E), ccl_p(')'), !, { ccl_comma_at(GL, E, GS), ccl_dep_at(GL, E, GS), ccl_undecl_attr(E), nb_setval('$ccl_galign', E) }, ccl_skip_attr.   % its commas (1.6.184)
ccl_skip_attr --> ccl_gnu_scope, [tok(id, W, _)], { ccl_aligned_word(W) }, ccl_no_paren, !, { nb_setval('$ccl_galign', int(16)) }, ccl_skip_attr.
ccl_skip_attr --> ccl_gnu_scope, [tok(id, W, _)], { ccl_abi_tag_word(W) }, ccl_p('('), ccl_abi_tags(Ts), ccl_p(')'), !, { ccl_abi_tag_note(Ts) }, ccl_skip_attr.   % ... and `[[gnu::abi_tag("t")]]' (0.236), as below
ccl_skip_attr --> ccl_gnu_scope, [tok(id, W, L)], { ccl_cleanup_word(W) }, ( ccl_p('('), ccl_attr_inner(Ts), ccl_p(')') -> [] ; { Ts = none } ), !,   % ... and GCC's cleanup, constructor and destructor (1.6.8)
    { b_setval('$ccl_cleanup', cl(c(Ts, L))) }, ccl_skip_attr.
ccl_skip_attr --> ccl_gnu_scope, [tok(id, W, L)], { ccl_init_word(W, K) }, ( ccl_p('('), ccl_attr_inner(Ts), ccl_p(')') -> [] ; { Ts = [] } ), !,
    { ccl_init_note(K, Ts, L) }, ccl_skip_attr.
ccl_skip_attr --> ccl_gnu_scope, [tok(id, W, L)], { ccl_mode_word(W) }, ccl_p('('), [tok(id, M0, _)], ccl_p(')'), !, { ccl_mode_note(M0, L) }, ccl_skip_attr.   % GCC's mode, noted (1.6.103, ccl_mode_note/2)
ccl_skip_attr --> ccl_gnu_scope, [tok(id, W, L)], { ccl_mode_word(W), ccl_mode_here }, !, { ccl_mode_refuse(W, L) }.
ccl_skip_attr --> [tok(K, W, L)], { ccl_noreturn_word(K, W) }, ccl_no_paren, !, { ccl_noreturn_note(L) }, ccl_skip_attr.
ccl_skip_attr --> { ccl_attr_said }, [tok(id, G, _)], { memberchk(G, [gnu, '__gnu__']) }, ( ccl_p('::') ; ccl_p(':'), ccl_p(':') ), [tok(id, W, _)], { memberchk(W, [warn_unused_result, '__warn_unused_result__']) }, !,   % `[[gnu::warn_unused_result]]', its scope as written for clang's words (1.6.125)
    { ccl_gattr_note(fattr(wur(G))) }, ccl_skip_attr.
ccl_skip_attr --> ccl_gnu_scope, [tok(K, W, _)], { memberchk(K, [id, kw]), ccl_fattr_word(W, A) }, ccl_no_paren, !, { ccl_gattr_note(fattr(A)) }, ccl_skip_attr.   % `[[gnu::pure]]' and `[[gnu::const]]', C++'s too (1.6.179)
ccl_skip_attr --> { ccl_lang(c) }, ccl_gnu_scope, [tok(id, W, L)], { memberchk(W, [gnu_inline, '__gnu_inline__']) }, ccl_no_paren, !, { b_setval('$ccl_gnu_inline', yes), b_setval('$ccl_gnu_inline_at', at(L)) }, ccl_skip_attr.   % `[[gnu::gnu_inline]]'
ccl_skip_attr --> { ccl_attr_said }, [tok(id, W, _)], { memberchk(W, [nodiscard, '__nodiscard__']) }, ( ccl_p('('), [tok(str, Cs, _)], ccl_p(')') -> { atom_codes(M, Cs) } ; { M = none } ), !,   % C23's [[nodiscard]] and [[deprecated]] (1.6.124, ccl_deprecated_word/1)
    { ccl_gattr_note(fattr(nodiscard(M))) }, ccl_skip_attr.
ccl_skip_attr --> { ccl_attr_said }, [tok(id, W, L)], { ccl_deprecated_word(W) }, ( ccl_p('('), [tok(str, Cs, _)], ccl_p(')') -> { atom_codes(M, Cs) } ; { M = none } ), !,
    { ccl_gattr_note(deprecated(L, M)) }, ccl_skip_attr.
ccl_skip_attr --> ccl_clang_scope, [tok(id, W, L)], { ccl_unavailable_word(W) }, ( ccl_p('('), [tok(str, Cs, _)], ccl_p(')') -> { atom_codes(M, Cs) } ; { M = none } ), !, { ccl_unavailable_note(L, M) }, ccl_skip_attr.
ccl_skip_attr --> ccl_gnu_scope, [tok(id, W, _)], { ccl_error_attr_word(W) }, ccl_p('('), [tok(str, Cs, _)], ccl_p(')'), !, { atom_codes(M, Cs), ccl_error_attr_note(M) }, ccl_skip_attr.   % GCC's error (1.6.29), ccl_error_attr_note/1   % GCC's and clang's unavailable (1.6.25)   % ... and `[[noreturn]]' (1.6.15, ccl_noreturn_note/1), `[[gnu::noreturn]]' after the clause below passed `gnu' and `::'
%% GCC'S weak, alias, section, ifunc, weakref, visibility, tls_model AND naked AND CLANG'S internal_linkage IN THE STANDARD SPELLING
%% (1.6.196), `[[gnu::weak]]', `[[gnu::section("s")]]', `[[clang::internal_linkage]]': each read as its `__attribute__' form is
%% (ccl_layout_scan/1). They were dropped, `[[gnu::alias("f")]] int g(int);' an undefined reference at the link
ccl_skip_attr --> ccl_clang_scope, [tok(id, W, L)], { memberchk(W, [musttail, '__musttail__']), nb_current('$ccl_musttail', mt(none)) }, ccl_p('('), ccl_attr_inner(_), ccl_p(')'), !, { b_setval('$ccl_musttail', mt(args(L))) }, ccl_skip_attr.
ccl_skip_attr --> ccl_clang_scope, [tok(id, W, L)], { memberchk(W, [musttail, '__musttail__']), nb_current('$ccl_musttail', mt(none)) }, ccl_no_paren, !, { b_setval('$ccl_musttail', mt(at(L, 'clang::musttail'))) }, ccl_skip_attr.
ccl_skip_attr --> [tok(id, G, _)], ( ccl_p('::') ; ccl_p(':'), ccl_p(':') ), [tok(id, W, L)], { ccl_sym_scoped(G, W) }, !,
    ( ccl_p('('), ccl_attr_inner(Ts), ccl_p(')') -> { append([tok(p, '(', L)|Ts], [tok(p, ')', L)], As) } ; { As = [] } ), { ccl_layout_scan([tok(id, W, L)|As]) }, ccl_skip_attr.
ccl_skip_attr --> [_], ccl_skip_attr.
%% ... EACH IN ITS OWN SCOPE (1.6.33, reader 218): GCC's error is `[[gnu::error("m")]]' and clang's unavailable
%% `[[clang::unavailable("m")]]' alone -- with no scope or another one, `[[error("m")]]', `[[clang::error("m")]]',
%% `[[unavailable("m")]]' and `[[gnu::unavailable]]', clang ignores the attribute (`unknown attribute ... ignored'), and
%% each was noted, the function's call refused
ccl_clang_scope --> [tok(id, G, _)], { memberchk(G, [clang, '_Clang']) }, ( ccl_p('::') ; ccl_p(':'), ccl_p(':') ), !.
ccl_gnu_scope --> [tok(id, G, _)], { memberchk(G, [gnu, '__gnu__']) }, ( ccl_p('::') ; ccl_p(':'), ccl_p(':') ), !.   % `::' is two colons to C's lexer
ccl_no_paren(S, S) :- \+ S = [tok(p, '(', _)|_].
ccl_nua_word(no_unique_address).
ccl_nua_word('__no_unique_address__').
ccl_take_nua(Nua) :- ( nb_current('$ccl_nua', yes) -> Nua = no_unique_address ; Nua = none ), nb_setval('$ccl_nua', no).
%% ... and ONE GNU ATTRIBUTE IS NOTED as it goes past (0.112): `__visibility__("hidden")', which is how libc++ marks a member
%% it never exports (`_LIBCPP_HIDE_FROM_ABI'). On a member defined out of its class it becomes `hidden(Sto)' in the storage
%% slot (ccl_external_rest), so an extern template's instance compiles that member from the header: libc++ 18 writes
%% `_LIBCPP_HIDE_FROM_ABI void basic_stringbuf<...>::__init_buf_ptrs() { ... }' without the `inline' 0.75's rule reads,
%% and the link named the symbol
ccl_hidden_note(S, S) :- ( S = [tok(id, V, _), tok(p, '(', _), tok(str, [104, 105, 100, 100, 101, 110], _)|_], memberchk(V, ['__visibility__', visibility]) -> nb_setval('$ccl_hidden', yes) ; true ).
%% A VECTOR TYPE'S ATTRIBUTE (0.162): GCC's `vector_size(Bytes)' and clang's `ext_vector_type(N)', in either spelling, are read and
%% KEPT for the declarator or the alias they stand on (ccl_vec_take/2), where every other attribute is dropped: the declared type
%% becomes `base(Q, [vector(size | ext, E, Element)])' (the Vector types topic). The note is the item's (reset per item, ccl_externals/4).
ccl_vec_note(S, S) :- ( S = [tok(id, W, _), tok(p, '(', _)|R], ccl_vec_word(W, K), phrase(ccl_cond_expr(E), R, [tok(p, ')', _)|_]), E \= str(_), E \= float(_) -> nb_setval('$ccl_vec', vec(K, E)) ; true ).   % a string or a floating number is no count: clang's `vector_size attribute requires an integer constant', said of the tokens (1.6.169; the lowering refused the type, `not lowered yet')
ccl_vec_word(vector_size, size).
ccl_vec_word('__vector_size__', size).
ccl_vec_word(ext_vector_type, ext).
ccl_vec_word('__ext_vector_type__', ext).
ccl_vec_take(T000, T) :- ccl_as_take(T000, T00), ccl_mode_take(T00, T0), ( nb_current('$ccl_vec', vec(K, E)) -> nb_setval('$ccl_vec', none), ccl_vec_type(K, E, T0, T) ; T = T0 ).   % GCC's mode first, as GCC takes `mode(SI), vector_size(16)' (1.6.103)
ccl_vec_type(K, E, base(Q, S), base(Q, [vector(K, E, base([], S))])) :- !.
ccl_vec_type(_, _, T, T).
%% GCC'S `packed' AND `aligned' ATTRIBUTES (0.203; GCC's manual, Common Type and Variable Attributes, which clang reads) are
%% NOTED as the attribute goes past, as `vector_size' is, and taken where they stand: on a struct or a union, before its name or
%% after its closing brace, the layout markers `packed(1)' -- its members aligned at one, a bitfield at the next bit -- and
%% `align_as(E)', the one `alignas' makes (ccl_layout_grab/2); on an enum, the smallest integer type that holds its values
%% (ccl_packed_enum/5); on a member's declarator, the qualifiers `packed' and `aligned(E)' on its type (ccl_layout_take/2); on a
%% variable's and a typedef's, `aligned(E)' (ccl_galign_take/2). `aligned' alone is the target's largest alignment, 16. Every
%% one was dropped: a packed struct kept its natural layout -- glibc's `struct epoll_event', packed on x86-64, was sixteen bytes
%% where gcc and clang lay twelve -- and `aligned(64)' on a cache line's struct left it at its members' alignment
ccl_layout_note(S, S) :- ccl_layout_scan(S).
ccl_layout_scan([]) :- !.
ccl_layout_scan([tok(p, ')', _)|_]) :- !.
ccl_layout_scan([tok(p, ',', _)|R]) :- !, ccl_layout_scan(R).
ccl_layout_scan([tok(id, W, _)|R]) :- ccl_packed_word(W), \+ R = [tok(p, '(', _)|_], !, nb_setval('$ccl_packed', yes), ccl_layout_scan(R).
ccl_layout_scan([tok(id, '__ccl_pack__', _), tok(p, '(', _), tok(int, N, _), tok(p, ')', _)|R]) :- !, nb_setval('$ccl_packn', N), ccl_layout_scan(R).   % #pragma pack's mark (1.6.82, ccl_pack_pass/2)
ccl_layout_scan([tok(id, W, _)|R]) :- memberchk(W-K, [ms_struct-attr, '__ms_struct__'-attr, gcc_struct-gcc, '__gcc_struct__'-gcc]), \+ R = [tok(p, '(', _)|_], !, nb_setval('$ccl_ms', K), ccl_layout_scan(R).   % (1.6.196, ccl_ms_record/1)
ccl_layout_scan([tok(id, W, L), tok(p, '(', _)|R]) :- memberchk(W, [address_space, '__address_space__']), phrase(ccl_cond_expr(E), R, [tok(p, ')', _)|R1]), catch(ccl_const_eval(E, N), _, fail), integer(N), !, ccl_as_note(N, L), ccl_layout_scan(R1).   % clang's address_space (1.6.196, ccl_as_take/2)
ccl_layout_scan([tok(id, W, _)|R]) :- memberchk(W, [transparent_union, '__transparent_union__']), \+ R = [tok(p, '(', _)|_], !, nb_setval('$ccl_transparent', yes), ccl_layout_scan(R).   % GCC's transparent_union (1.6.83, ccl_layout_grab/2, ccl_galign_take/2)
ccl_layout_scan([tok(id, W, _), tok(p, '(', _)|R]) :- ccl_aligned_word(W), phrase(ccl_cond_expr(E), R, [tok(p, ')', _)|R1]), !, ccl_undecl_attr(E), nb_setval('$ccl_galign', E), ( R = [tok(_, _, GL)|_] -> ccl_comma_at(GL, E, R), ccl_dep_at(GL, E, R) ; true ), ccl_layout_scan(R1).   % its commas (1.6.184)
ccl_layout_scan([tok(id, W, _)|R]) :- ccl_aligned_word(W), \+ R = [tok(p, '(', _)|_], !, nb_setval('$ccl_galign', int(16)), ccl_layout_scan(R).
ccl_layout_scan([tok(id, W, _), tok(p, '(', _)|R]) :- ccl_abi_tag_word(W), phrase(ccl_abi_tags(Ts), R, [tok(p, ')', _)|R1]), !, ccl_abi_tag_note(Ts), ccl_layout_scan(R1).
ccl_layout_scan([tok(id, W, L), tok(p, '(', _)|R0]) :- ccl_cleanup_word(W), ccl_attr_args(R0, Ts, R), !, b_setval('$ccl_cleanup', cl(c(Ts, L))), ccl_layout_scan(R).   % GCC's cleanup (1.6.8, ccl_cleanup_take/1)
ccl_layout_scan([tok(id, W, L)|R]) :- ccl_cleanup_word(W), \+ R = [tok(p, '(', _)|_], !, b_setval('$ccl_cleanup', cl(c(none, L))), ccl_layout_scan(R).
ccl_layout_scan([tok(id, W, L), tok(p, '(', _)|R0]) :- ccl_init_word(W, K), ccl_attr_args(R0, Ts, R), !, ccl_init_note(K, Ts, L), ccl_layout_scan(R).   % GCC's constructor and destructor (1.6.8, ccl_init_take/2)
ccl_layout_scan([tok(id, W, L)|R]) :- ccl_init_word(W, K), \+ R = [tok(p, '(', _)|_], !, ccl_init_note(K, [], L), ccl_layout_scan(R).
ccl_layout_scan([tok(id, W, L)|R]) :- ccl_noreturn_word(id, W), \+ R = [tok(p, '(', _)|_], !, ccl_noreturn_note(L), ccl_layout_scan(R).
ccl_layout_scan([tok(id, W, L)|R]) :- memberchk(W, [gnu_inline, '__gnu_inline__']), \+ R = [tok(p, '(', _)|_], !, b_setval('$ccl_gnu_inline', yes), b_setval('$ccl_gnu_inline_at', at(L)), ccl_layout_scan(R).   % GCC's gnu_inline (1.6.39, ccl_gnu_inline_item/3)
ccl_layout_scan([tok(id, W, _), tok(p, '(', _), tok(id, K0, _), tok(p, ',', _), tok(int, F, _), tok(p, ',', _), tok(int, A, _), tok(p, ')', _)|R]) :- memberchk(W, [format, '__format__']), ccl_format_kind(K0, K), integer(F), integer(A), !, ccl_gattr_note(format(K, F, A)), ccl_layout_scan(R).   % GCC's format (1.6.109, ir_fmt_fn/4)
ccl_layout_scan([tok(id, W, _), tok(p, '(', _)|R0]) :- ccl_lang(c), memberchk(W, [nonnull, '__nonnull__']), ccl_attr_args(R0, Ts, R), findall(P, ( member(tok(K, P, _), Ts), ( K == p, P \== ',' -> true ; K == int ) ), Is), forall(member(I, Is), integer(I)), !, ccl_gattr_note(nonnull(Is)), ccl_layout_scan(R).   % C's nonnull (1.6.196, ir_call_words/3)
ccl_layout_scan([tok(id, W, _)|R]) :- ccl_lang(c), memberchk(W, [nonnull, '__nonnull__']), \+ R = [tok(p, '(', _)|_], !, ccl_gattr_note(nonnull([])), ccl_layout_scan(R).
ccl_layout_scan([tok(id, W, _), tok(p, '(', _), tok(int, P, _), tok(p, ')', _)|R]) :- memberchk(W, [format_arg, '__format_arg__']), integer(P), !, ccl_gattr_note(format_arg(P)), ccl_layout_scan(R).   % GCC's format_arg (1.6.170, ir_fmt_argfn/2)
ccl_layout_scan([tok(id, W, _), tok(p, '(', _), tok(int, P, _), tok(p, ')', _)|R]) :- memberchk(W, [init_priority, '__init_priority__']), integer(P), !, ccl_gattr_note(init_priority(P)), ccl_layout_scan(R).   % C++'s init_priority (1.6.103, cpp_ginit_put/4)
ccl_layout_scan([tok(id, W, _)|R]) :- ccl_attr_said, memberchk(W, [warn_unused_result, '__warn_unused_result__']), !, ccl_gattr_note(fattr(wur)), ccl_layout_scan(R).   % C's warn_unused_result and deprecated (1.6.124, ccl_deprecated_word/1)
ccl_layout_scan([tok(id, W, L), tok(p, '(', _), tok(str, Cs0, _)|R0]) :- ccl_deprecated_word(W), ccl_deprecated_taken([tok(p, '(', 0), tok(str, Cs0, 0)|R0]), ccl_dep_msg(R0, Cs0, Cs, [tok(p, E, _)|R]), memberchk(E, [')', ',']), !, atom_codes(M, Cs), ccl_gattr_note(deprecated(L, M)), ccl_layout_scan(R).   % its second argument, the replacement, is no part of the words (1.6.125); the message in pieces, `deprecated("a" "b")', whole (1.6.169, ccl_dep_msg/4)
ccl_layout_scan([tok(id, W, L)|R]) :- ccl_deprecated_word(W), !, ( ccl_deprecated_taken(R) -> ccl_gattr_note(deprecated(L, none)) ; true ), ccl_layout_scan(R).   % arguments that are no strings: clang's parse refuses the attribute, and the name is not deprecated (1.6.169, ccl_deprecated_taken/1)
ccl_layout_scan([tok(K, W, _)|R]) :- memberchk(K, [id, kw]), ccl_fattr_word(W, A), \+ R = [tok(p, '(', _)|_], !, ccl_gattr_note(fattr(A)), ccl_layout_scan(R).   % GCC's const and pure (1.6.113, ccl_fattr_word/2)
ccl_layout_scan([tok(id, W, _)|R]) :- memberchk(W, [weak, '__weak__']), \+ R = [tok(p, '(', _)|_], !, ccl_gattr_note(weak), ccl_layout_scan(R).   % GCC's weak, alias and section (1.6.40, ccl_gattr_take/2)
ccl_layout_scan([tok(id, W, _), tok(p, '(', _), tok(str, Cs, _), tok(p, ')', _)|R]) :- ccl_gattr_word(W, K), ccl_sym_here(K), !, atom_codes(A, Cs), G =.. [K, A], ccl_gattr_note(G), ccl_layout_scan(R).
ccl_layout_scan([tok(id, W, _)|R]) :- memberchk(W-K, [no_destroy-no, '__no_destroy__'-no, always_destroy-always, '__always_destroy__'-always]), ccl_lang(cpp), ccl_prog_text, \+ R = [tok(p, '(', _)|_], !, ccl_gattr_note(destroy(K)), ccl_layout_scan(R).   % clang's no_destroy and always_destroy (1.6.196, cpp_no_destroy/2)
ccl_layout_scan([tok(id, W, _)|R]) :- memberchk(W, [nothrow, '__nothrow__']), ccl_lang(cpp), ccl_prog_text, \+ R = [tok(p, '(', _)|_], !, ccl_gattr_note(nothrow), ccl_layout_scan(R).   % GCC's nothrow (1.6.196, ccl_nothrow_mark/3)
ccl_layout_scan([tok(id, W, _)|R]) :- ccl_cc_word(W, K), ccl_sym_here(K), \+ R = [tok(p, '(', _)|_], !, ccl_gattr_note(cc(K)), ccl_layout_scan(R).   % a calling convention (1.6.196, ccl_cc_word/2)
ccl_layout_scan([tok(id, W, L)|R]) :- ccl_sym_word(W, K0), ccl_sym_here(K0), \+ R = [tok(p, '(', _)|_], !, ( K0 == naked -> K = naked(L) ; K = K0 ), ccl_gattr_note(K), ccl_layout_scan(R).   % GCC's naked and weakref, clang's internal_linkage (1.6.196, ccl_sym_word/2)   % GCC's noreturn (1.6.15, ccl_noreturn_note/1)
ccl_layout_scan([tok(id, W, L), tok(p, '(', _), tok(str, Cs, _), tok(p, ')', _)|R]) :- ccl_unavailable_word(W), !, atom_codes(M, Cs), ccl_unavailable_note(L, M), ccl_layout_scan(R).   % unavailable (1.6.25)
ccl_layout_scan([tok(id, W, L)|R]) :- ccl_unavailable_word(W), \+ R = [tok(p, '(', _)|_], !, ccl_unavailable_note(L, none), ccl_layout_scan(R).
ccl_layout_scan([tok(id, W, _), tok(p, '(', _), tok(str, Cs, _), tok(p, ')', _)|R]) :- ccl_error_attr_word(W), !, atom_codes(M, Cs), ccl_error_attr_note(M), ccl_layout_scan(R).   % GCC's error (1.6.29, ccl_error_attr_note/1)
ccl_layout_scan([tok(id, W, L), tok(p, '(', _), tok(id, M0, _), tok(p, ')', _)|R]) :- ccl_mode_word(W), !, ccl_mode_note(M0, L), ccl_layout_scan(R).   % GCC's mode, noted (1.6.103, ccl_mode_note/2)
ccl_layout_scan([tok(id, W, L)|R]) :- ccl_mode_word(W), ccl_mode_here, !, ( R = [tok(p, '(', _)|_] -> ccl_mode_refuse(W, L) ; ccl_refuse_line(L, ['\'', W, '\' attribute takes one argument']) ).   % GCC's mode (1.6.8, ccl_mode_refuse/2)
ccl_layout_scan(R0) :- ccl_attr_skip(R0, R), R \== R0, !, ccl_layout_scan(R).
ccl_layout_scan(_).
%% `deprecated' alone, with an empty list, or with one or two strings is clang's attribute; `deprecated(1)' and `deprecated("s", 1)'
%% are `expected string literal as argument of 'deprecated' attribute', said of the tokens (the driver's dr_uattr_arg_words/6), and
%% the attribute is dropped: the name was deprecated here, and a use of it said so
ccl_deprecated_taken(R) :- R \= [tok(p, '(', _)|_], !.
ccl_deprecated_taken([tok(p, '(', _), tok(p, ')', _)|_]) :- !.
ccl_deprecated_taken([tok(p, '(', _)|R]) :- ccl_dep_strings(R, R1), ( R1 = [tok(p, ')', _)|_] -> true ; R1 = [tok(p, ',', _)|R2], ccl_dep_strings(R2, [tok(p, ')', _)|_]) ).
ccl_dep_strings([tok(str, _, _)|R], R1) :- ccl_dep_strings_(R, R1).
ccl_dep_strings_([tok(str, _, _)|R], R1) :- !, ccl_dep_strings_(R, R1).
ccl_dep_strings_(R, R).
ccl_dep_msg([tok(str, C1, _)|R0], Cs0, Cs, R) :- !, append(Cs0, C1, Cs1), ccl_dep_msg(R0, Cs1, Cs, R).
ccl_dep_msg(R, Cs, Cs, R).
%% GCC'S `const' AND `pure' ON A FUNCTION (1.6.113; GCC's manual, the common function attributes): the qualifier gattr(fattr(K)) of
%% its result (ccl_gattr_take/2), which the lowering asks of a call thrown away (ir_call_fattr/2) -- the program's functions and
%% the C library's, glibc's `__attribute_pure__' strlen and `__attribute__ ((__const__))' abs among them. They were read and dropped
ccl_fattr_word(const, const).  ccl_fattr_word('__const__', const).  ccl_fattr_word('__const', const).
ccl_fattr_word(pure, pure).  ccl_fattr_word('__pure__', pure).
%% C'S `warn_unused_result', `[[nodiscard]]' AND `deprecated' (1.6.124; GCC's manual, the common function and variable attributes;
%% C23 6.7.12.2 and 6.7.12.3): each a note of the item's scan as `const' is -- gattr(fattr(wur)), gattr(fattr(nodiscard(Words)))
%% and gattr(deprecated(Line, Words)) on the declarator's type, Words `none' where the attribute has none --, which the lowering
%% asks of a call thrown away (ir_call_fattr/2) and of a name's use (ir_deprecated_use/2). In C alone: C++'s are read and dropped
%% still (Not done). They were read and dropped
ccl_deprecated_word(deprecated).  ccl_deprecated_word('__deprecated__').
ccl_attr_skip([], []).
ccl_attr_skip([tok(p, P, L)|R], [tok(p, P, L)|R]) :- ( P == ')' ; P == ',' ), !.
ccl_attr_skip([tok(p, '(', _)|R0], R) :- !, ccl_attr_group(R0, 0, R1), ccl_attr_skip(R1, R).
ccl_attr_skip([_|R0], R) :- ccl_attr_skip(R0, R).
ccl_attr_group([], _, []).
ccl_attr_group([tok(p, ')', _)|R], 0, R) :- !.
ccl_attr_group([tok(p, ')', _)|R0], D, R) :- !, D1 is D - 1, ccl_attr_group(R0, D1, R).
ccl_attr_group([tok(p, '(', _)|R0], D, R) :- !, D1 is D + 1, ccl_attr_group(R0, D1, R).
ccl_attr_group([_|R0], D, R) :- ccl_attr_group(R0, D, R).
%% the tokens of an attribute's arguments, up to the `)' that closes them, and what follows that `)' (1.6.8)
ccl_attr_inner(Ts, S0, S) :- ccl_attr_group(S0, 0, S1), length(S0, N0), length(S1, N1), K is N0 - N1 - 1, K >= 0, length(Ts, K), append(Ts, S, S0).
ccl_attr_args(S0, Ts, R) :- ccl_attr_inner(Ts, S0, [_|R]).
%% GCC'S `cleanup' AND `constructor', `destructor' (1.6.8; GCC's manual, Common Variable Attributes and Common Function
%% Attributes), with or without the underscores
ccl_cleanup_word(cleanup).
ccl_cleanup_word('__cleanup__').
ccl_init_word(constructor, ctor).
ccl_init_word('__constructor__', ctor).
ccl_init_word(destructor, dtor).
ccl_init_word('__destructor__', dtor).
%% GCC'S `mode' (1.6.8; GCC's manual, Common Variable Attributes) gives a type the size of a machine mode, `typedef int i8
%% __attribute__((mode(QI)))' one byte: the reader dropped it, and `sizeof(i8)' was 4 where clang has 1, an `i8' of 127 plus
%% one 128 where clang has -128. It is refused by name in the program's own text (ccl_prog_text/0) where the read is no
%% flattened one (ccl_flat_read/1); a library header's, glibc's `__cfloat128' of mode TC, is read as before
ccl_mode_word(mode).
ccl_mode_word('__mode__').
ccl_mode_here :- ccl_prog_text, \+ nb_current('$ccl_flat', yes).
ccl_mode_refuse(W, L) :- ccl_refuse_line(L, ['not lowered yet: the \'', W, '\' attribute, a type of a machine mode\'s size']).
%% ... AND TAKEN (1.6.103; clang's Sema, handleModeAttr): an integer or a floating mode is noted as the attribute goes past, as
%% `vector_size' is, and the declarator's or the alias's type becomes the type of the mode's size (ccl_mode_take/2) -- QI, HI,
%% SI, DI and TI, `byte', `word' and `pointer' an integer of 8 to 128 bits of the base's sign, SF, DF, XF and TF a float, a
%% double, x86's long double and the quad -- in every read: `typedef int i8 __attribute__((mode(QI)))' in an own header read
%% preprocessed and glibc's `register_t' of mode `word' were four bytes where clang has one and eight. A complex or a vector
%% mode, and a base that names a type, are refused in the program's own text as before; a fault is clang's words there
ccl_mode_note(M0, L) :- ccl_mode_bare(M0, M), ( ccl_mode_kind(M, _, _) -> nb_setval('$ccl_mode', mode(M, L)) ; ccl_mode_here -> ccl_mode_fault(M, L) ; true ).
ccl_mode_bare(M0, M) :- ( atom_concat('__', M1, M0), atom_concat(M, '__', M1) -> true ; M = M0 ).
ccl_mode_kind('QI', int, 8).
ccl_mode_kind('HI', int, 16).
ccl_mode_kind('SI', int, 32).
ccl_mode_kind('DI', int, 64).
ccl_mode_kind('TI', int, 128).
ccl_mode_kind(byte, int, 8).
ccl_mode_kind(word, int, 64).
ccl_mode_kind(pointer, int, 64).
ccl_mode_kind('SF', float, 32).
ccl_mode_kind('DF', float, 64).
ccl_mode_kind('XF', float, 80) :- catch(pp_arch(x86_64), _, fail).
ccl_mode_kind('TF', float, 128) :- ( ccl_float128_target -> true ; catch(pp_arch(arm64), _, fail), catch(pp_os(linux), _, fail) ).
ccl_mode_fault(M, L) :- ( ccl_mode_later(M) -> ccl_mode_refuse(mode, L) ; ccl_refuse_line(L, ['unknown machine mode \'', M, '\'']) ).
ccl_mode_later(M) :- memberchk(M, ['QF', 'HF', 'KF', 'IF', 'BF', 'SC', 'DC', 'XC', 'TC', 'KC', 'XF', 'TF', unwind_word, libgcc_cmp_return, libgcc_shift_count]), !.
ccl_mode_later(M) :- sub_atom(M, 0, 1, _, 'V').
%% the type that a noted mode gives: a base of the mode's kind takes the mode's size, one of the other kind or a record is
%% clang's words, and any other the program's own text refuses by name; a library header's is left as it was
ccl_mode_take(T0, T) :- ( nb_current('$ccl_mode', mode(M, L)) -> nb_setval('$ccl_mode', none), ccl_mode_type(M, L, T0, T) ; T = T0 ).
ccl_mode_type(M, L, T0, T) :- ccl_mode_kind(M, K, B),
    (   T0 = base(Q, S), ccl_mode_base(S, K0, U)
    ->  (   K0 == K -> ccl_mode_spec(K, B, U, S1), T = base(Q, S1)
        ;   ccl_mode_here -> ccl_refuse_line(L, ['type of machine mode does not match type of base type'])
        ;   T = T0 )
    ;   ccl_mode_here, ccl_mode_record(T0) -> ccl_refuse_line(L, ['mode attribute only supported for integer and floating-point types'])
    ;   ccl_mode_here -> ccl_mode_refuse(mode, L)
    ;   T = T0 ).
ccl_mode_base(S, float, none) :- memberchk(S, [[float], [double], [long, double], ['__float128']]), !.
ccl_mode_base(S, int, U) :- S \== [], forall(member(W, S), memberchk(W, [signed, unsigned, char, short, int, long, '__int128', '__int64'])), !,
    ( memberchk(unsigned, S) -> U = unsigned ; S == [char], ccl_char_unsigned -> U = unsigned ; U = signed ).
ccl_mode_record(base(_, [R])) :- compound(R), functor(R, F, _), memberchk(F, [struct, union]), !.
ccl_mode_record(T) :- \+ T = base(_, _).
ccl_mode_spec(int, 8, U, [U, char]).
ccl_mode_spec(int, 16, U, S) :- ( U == unsigned -> S = [unsigned, short] ; S = [short] ).
ccl_mode_spec(int, 32, U, S) :- ( U == unsigned -> S = [unsigned, int] ; S = [int] ).
ccl_mode_spec(int, 64, U, S) :- ( U == unsigned -> S = [unsigned, long] ; S = [long] ).
ccl_mode_spec(int, 128, U, S) :- ( U == unsigned -> S = [unsigned, '__int128'] ; S = ['__int128'] ).
ccl_mode_spec(float, 32, _, [float]).
ccl_mode_spec(float, 64, _, [double]).
ccl_mode_spec(float, 80, _, [long, double]).
ccl_mode_spec(float, 128, _, S) :- ( ccl_float128_target -> S = ['__float128'] ; S = [long, double] ).
%% a constructor's or a destructor's priority: none, the last of all (65535), or an integer constant, in clang's words where
%% it is neither (clang's Sema, handleConstructorAttr)
ccl_init_note(K, Ts, L) :- ccl_init_prio(K, Ts, L, P), ( nb_current('$ccl_inits', i(Is)) -> true ; Is = [] ), append(Is, [init(K, P, L)], Is1), b_setval('$ccl_inits', i(Is1)).
ccl_init_prio(_, [], _, 65535) :- !.
ccl_init_prio(K, Ts, L, _) :- ccl_attr_commas(Ts), !, ccl_init_name(K, W), ccl_refuse_line(L, ['\'', W, '\' attribute takes no more than 1 argument']).
ccl_init_prio(_, Ts, _, P) :- catch(phrase(ccl_cond_expr(E), Ts), _, fail), catch(ccl_const_eval(E, V), _, fail), integer(V), !, P = V.
ccl_init_prio(K, _, L, _) :- ccl_init_name(K, W), ccl_refuse_line(L, ['\'', W, '\' attribute requires an integer constant']).
ccl_init_name(ctor, constructor).
ccl_init_name(dtor, destructor).
%% a comma at the arguments' own depth
ccl_attr_commas(Ts) :- ccl_attr_commas(Ts, 0).
ccl_attr_commas([tok(p, ',', _)|_], 0) :- !.
ccl_attr_commas([tok(p, P, _)|Ts], D) :- memberchk(P, ['(', '[', '{']), !, D1 is D + 1, ccl_attr_commas(Ts, D1).
ccl_attr_commas([tok(p, P, _)|Ts], D) :- memberchk(P, [')', ']', '}']), !, D1 is D - 1, ccl_attr_commas(Ts, D1).
ccl_attr_commas([_|Ts], D) :- ccl_attr_commas(Ts, D).
%% A FUNCTION THAT DOES NOT RETURN (1.6.15; C17 6.7.4/8, C23 6.7.12.7, [dcl.attr.noreturn]/1, GCC's manual, Common Function
%% Attributes): `_Noreturn' among the specifiers, `[[noreturn]]' (`[[_Noreturn]]', C23's old spelling; `[[gnu::noreturn]]')
%% and GCC's `__attribute__((noreturn))', with or without the underscores, are a note noreturn(L) beside a constructor's
%% (ccl_init_take/2), and the function's result takes the qualifier `noreturn' (ccl_add_noreturn/2): the safe part ends a path
%% at its call, and the lowering's block ends there (ck_noreturn_call/1, ir_noreturn_callee/1). glibc's `exit', `abort',
%% `_Exit', `quick_exit', `longjmp' and `pthread_exit' are so declared, and libc++'s `std::terminate'. They were read and
%% dropped: a block that ended in `exit(1)' with new memory in a local was refused, `plain pointer not consumed'
ccl_noreturn_word(id, noreturn).
ccl_noreturn_word(id, '__noreturn__').
ccl_noreturn_word(kw, '_Noreturn').   % C23's `[[_Noreturn]]', a keyword's token: C++ has no such word, and clang drops it in GCC's attribute
ccl_noreturn_note(L) :- ( nb_current('$ccl_inits', i(Is)) -> true ; Is = [] ), append(Is, [noreturn(L)], Is1), b_setval('$ccl_inits', i(Is1)).
ccl_noreturn_spec(Sto0) :- ( memberchk('_Noreturn', Sto0) -> ccl_noreturn_note(0) ; true ).
%% A FUNCTION MARKED UNAVAILABLE (1.6.25; clang's and GCC's `unavailable', with a message or none): a note unavailable(L, M)
%% beside noreturn's, and the result's qualifier `unavailable(L, M)' (ccl_add_inits/3); a call of it, or any use of its name,
%% is clang's `'g' is unavailable: gone' and its note of the declaration's line (ir_unavailable_call/1), where the attribute
%% was dropped and the call built
ccl_unavailable_word(unavailable).
ccl_unavailable_word('__unavailable__').
ccl_unavailable_note(L, M) :- ( nb_current('$ccl_inits', i(Is)) -> true ; Is = [] ), append(Is, [unavailable(L, M)], Is1), b_setval('$ccl_inits', i(Is1)).
%% A FUNCTION MARKED WITH GCC'S `error("msg")' (1.6.29): a note error_attr(M) beside unavailable's, the result's qualifier
%% `error_attr(M)' (ccl_add_inits/3); a call of it is clang's `call to 'f' declared with 'error' attribute: msg'
%% (ir_error_attr_call/1), where the attribute was dropped and the call built. Its name as a value is no call
ccl_error_attr_word(error).
ccl_error_attr_word('__error__').
ccl_error_attr_note(M) :- ( nb_current('$ccl_inits', i(Is)) -> true ; Is = [] ), append(Is, [error_attr(M)], Is1), b_setval('$ccl_inits', i(Is1)).
ccl_packed_word(packed).
ccl_packed_word('__packed__').
ccl_aligned_word(aligned).
ccl_aligned_word('__aligned__').
%% GCC'S `abi_tag' ON A CLASS, A STRUCT OR A UNION (0.236; GCC's manual, C++-Specific Variable, Function, and Type Attributes; the
%% Itanium ABI's <abi-tags>) is noted as `packed' is and taken by the class's head alone (ccl_layout_grab/2), the marker
%% `abi_tag(Tags)', its strings sorted and once each: the mangler spells it after the class's name, `B2v1' -- libc++ 18 tags its
%% views `llvm18_nua' and every hidden function with its version; a function's tag is noted and dropped
ccl_abi_tag_word(abi_tag).
ccl_abi_tag_word('__abi_tag__').
ccl_abi_tags([T|Ts]) --> [tok(str, Cs, _)], !, { atom_codes(T, Cs) }, ( ccl_p(',') -> ccl_abi_tags(Ts) ; { Ts = [] } ).
ccl_abi_tags([]) --> [].
ccl_abi_tag_note(Ts) :- ( nb_current('$ccl_abitag', T0), is_list(T0) -> true ; T0 = [] ), append(T0, Ts, T1), nb_setval('$ccl_abitag', T1),
    ( ccl_lang(cpp), \+ nb_current('$ccl_lib_unit', yes), \+ ccl_in_block -> sort(Ts, Ts1), ccl_gattr_note(abi_tag(Ts1)) ; true ).   % ... a function's of the program too (1.6.196), whose symbol it is in (cpp_note_ita/6): a clang++ caller did not link
ccl_layout_clear :- nb_setval('$ccl_packed', no), nb_setval('$ccl_galign', none), nb_setval('$ccl_abitag', []), nb_setval('$ccl_packn', none), nb_setval('$ccl_transparent', no), nb_setval('$ccl_ms', none).
%% AN ATTRIBUTE BEFORE A STRUCT'S, A UNION'S OR AN ENUM'S KEY IS THE DECLARATION'S, NOT THE TYPE'S (0.203; clang: `attribute ignored,
%% place it after "struct"'): the note is set aside at the key and put back after the specifier, for the declarators -- a member's
%% `__attribute__((packed)) struct I { ... } m;' is a packed member of a struct I of its natural layout. It packed the struct
ccl_layout_saved(note(P, G, T, R, As)) :- ( nb_current('$ccl_as', As) -> true ; As = [] ), b_setval('$ccl_as', []), ( nb_current('$ccl_packed', P0) -> P = P0 ; P = no ), ( nb_current('$ccl_galign', G0) -> G = G0 ; G = none ),
    ( nb_current('$ccl_abitag', T0) -> T = T0 ; T = [] ), ccl_layout_clear, ccl_run_notes_saved(R).   % ... and a cleanup's and a constructor's notes (1.6.8)
ccl_layout_put(note(P, G, T, R, As)) :- b_setval('$ccl_as', As), nb_setval('$ccl_packed', P), nb_setval('$ccl_galign', G), nb_setval('$ccl_abitag', T), ccl_run_notes_put(R).
%% a struct's or a union's: the markers of its `alignas' (none or align(E)) and of the notes, which it takes
ccl_layout_grab(A0, Ms) :- b_setval('$ccl_as', []), ( A0 = align(E) -> M0 = [align_as(E)] ; M0 = [] ),
    ( nb_current('$ccl_galign', E1), E1 \== none -> M1 = [align_as(E1)|M0] ; M1 = M0 ),
    ( nb_current('$ccl_abitag', T1), T1 = [_|_] -> sort(T1, Ts), M2 = [abi_tag(Ts)|M1] ; M2 = M1 ),   % its ABI tags (0.236)
    ( nb_current('$ccl_packed', yes) -> M3 = [packed(1)|M2] ; nb_current('$ccl_packn', K), integer(K) -> M3 = [pack(K)|M2] ; M3 = M2 ),   % ... and #pragma pack's cap (1.6.82)
    ( nb_current('$ccl_transparent', yes) -> M4 = [transparent|M3] ; M4 = M3 ), ( nb_current('$ccl_ms', KM), memberchk(KM, [attr, gcc]) -> M5 = [ms_struct(KM)|M4] ; M5 = M4 ),
    ( nb_current('$ccl_dst', dst(DVs)), memberchk(ms, DVs) -> Ms = [ms_struct(pragma)|M5] ; Ms = M5 ), ccl_layout_clear.   % ... and GCC's transparent_union after a union's brace (1.6.83)
%% a member's: `packed' and `aligned(E)' on its type, where its alignment is read (through an array to its element)
ccl_layout_take(T0, T) :- ( nb_current('$ccl_packed', yes) -> ccl_add_layout_q(packed, T0, T1) ; T1 = T0 ),
    ( nb_current('$ccl_galign', E), E \== none -> ccl_add_layout_q(aligned(E), T1, T) ; T = T1 ), ccl_layout_clear.
%% a variable's and a typedef's: `aligned(E)' (`packed' means nothing there, and a function's alignment is its code's)
ccl_galign_take(T0, T) :- ( nb_current('$ccl_galign', E), E \== none, T0 \= fn(_, _, _) -> ccl_add_layout_q(aligned(E), T0, T1) ; T1 = T0 ),
    ( nb_current('$ccl_transparent', yes), T1 = base(_, [union(_, _)]) -> ccl_add_layout_q(transparent_union, T1, T) ; T = T1 ), ccl_layout_clear.   % GCC's transparent_union after a typedef's name, glibc's __SOCKADDR_ARG (1.6.83)
%% A TYPEDEF'S OWN `aligned' IS THE ALIGNMENT OF THE TYPE IT NAMES (GCC's manual: on a typedef it may decrease the alignment as well as
%% increase it; clang lays it so): the qualifier `taligned(E)', which replaces the natural alignment, where an object's and a member's
%% `aligned(E)' only raises it, and which a packed struct's member does not keep -- `typedef int I2 __attribute__((aligned(2)))' is aligned
%% at two, a struct `{ char c; I2 i; }' six bytes; `typedef uint32_t u32u __attribute__((aligned(1)))' reads unaligned
ccl_talign_take(T0, T) :- ccl_galign_take(T0, T1), ccl_talign_type(T1, T).
ccl_typedef_aligns([], []).
ccl_typedef_aligns([var(N, T0, I)|Ds0], [var(N, T, I)|Ds]) :- !, ccl_talign_type(T0, T1), ccl_talign_self(N, T1, T2), ccl_typedef_nx(N, T2, T), ccl_typedef_aligns(Ds0, Ds).
ccl_typedef_aligns([D|Ds0], [D|Ds]) :- ccl_typedef_aligns(Ds0, Ds).
%% A TYPEDEF DECLARED AGAIN WITH AN ALIGNMENT OF ITS OWN IS ANOTHER TYPE FROM THERE ON (1.6.196; GCC's `aligned' on a typedef,
%% which clang's Sema puts on the later declaration, a name's use meaning the last one before it): `typedef unsigned word; struct
%% s1 { char c; word w; }; typedef unsigned word __attribute__((aligned(8))); struct s2 { char c; word w; };' has a struct s1 of
%% eight bytes and an s2 of 16, `word b;' at eight, and every later use had the first's four, with no word: an ABI against
%% clang-built code. The table holds one type a name, so the later declaration is a typedef of a name of its own, `word@2', which
%% the uses of `word' after it name (ccl_typedef_ver/2) and which is shown as `word' (ck_c_spec_text/2); its alignment is the
%% greatest of the declarations', as clang merges the attributes, and one that writes none changes nothing
ccl_typedef_vers([], []).
ccl_typedef_vers([var(N, T0, I)|Ds0], [var(N1, T, I)|Ds]) :- atom(N), ccl_typedef_later(N, T0, T, V), !, N1 = V, nb_getval('$ccl_td_vers', Vs), nb_setval('$ccl_td_vers', [N-V|Vs]), ccl_typedef_vers(Ds0, Ds).
ccl_typedef_vers([D|Ds0], [D|Ds]) :- ccl_typedef_vers(Ds0, Ds).
ccl_typedef_later(N, T0, T, V) :- ccl_talign_of(T0, A0), ccl_typedef_ver(N, N0), catch(ccl_typedef_of(N0, P), _, fail),
    ( ccl_talign_of(P, A1), A1 > A0 -> A = A1 ; A = A0 ), catch(( ccl_resolve_type(P, PR), ccl_size_align(PR, _, PA) ), _, fail), PA =\= A,
    ccl_talign_put(T0, A, T), nb_getval('$ccl_td_vers', Vs), length(Vs, K0), K is K0 + 2, atomic_list_concat([N, '@', K], V).
ccl_talign_of(T, A) :- ( T = base(Q, _) ; T = ptr(Q, _) ), memberchk(taligned(E), Q), catch(ccl_const_eval(E, A), _, fail), integer(A), !.
ccl_talign_of(arr(_, T), A) :- ccl_talign_of(T, A).
ccl_talign_put(arr(B, T0), A, arr(B, T)) :- ccl_talign_put(T0, A, T).
ccl_talign_put(base(Q0, S), A, base([taligned(int(A))|Q], S)) :- once(select(taligned(_), Q0, Q)).
ccl_talign_put(ptr(Q0, P), A, ptr([taligned(int(A))|Q], P)) :- once(select(taligned(_), Q0, Q)).
%% the declaration that a use of the name means, a block's typedef of the name its own
ccl_typedef_ver(N, V) :- nb_getval('$ccl_td_vers', Vs), Vs \== [], memberchk(N-V0, Vs), \+ ccl_set_has('$ccl_btds', N), !, V = V0.
ccl_typedef_ver(N, N).
%% A TYPEDEF'S ALIGNMENT THAT NAMES THE TYPEDEF ITSELF IS ITS EARLIER DECLARATION'S (1.6.189; C17 6.2.1/7, a name's scope begins
%% after its declarator, and 6.7.8/3, a typedef declared again names the same type; clang's Sema reads the attribute's argument
%% before the name is declared again): `typedef uint64_t word; typedef uint64_t word __attribute__((aligned(sizeof(word))));',
%% SWI-Prolog's pl-incl.h, is folded here, where the table holds the first `word' alone, to `taligned(int(8))'. The expression was
%% kept, and each layout that asked the new `word''s alignment asked `sizeof(word)' of the same `word' again, with no end: a
%% struct with a member `word w[sizeof(word)]' read until the memory cap. A name that nothing declared before, which the read
%% took for no type (`sizeof(id(w2))'), is clang's `use of undeclared identifier' in C; it took no word
ccl_talign_self(N, base(Q0, S), base([taligned(int(V))|Q1], S)) :- atom(N), select(taligned(E), Q0, Q1), ccl_talign_self_value(N, E, V), !.
ccl_talign_self(N, ptr(Q0, P), ptr([taligned(int(V))|Q1], P)) :- atom(N), select(taligned(E), Q0, Q1), ccl_talign_self_value(N, E, V), !.
ccl_talign_self(N, arr(B, E0), arr(B, E)) :- !, ccl_talign_self(N, E0, E).
ccl_talign_self(_, T, T).
ccl_talign_self_value(N, E, V) :- E \= int(_), once(ccl_sub_atom_term(E, N)), ccl_talign_self_known(N, E), catch(once(ccl_const_eval(E, V)), _, fail), integer(V).
ccl_talign_self_known(N, E) :- ccl_lang(c), once(ck_sub_term(id(N), E)), !,   % the name read as no type: nothing declared it before
    ccl_here(F, L), atomic_list_concat(['use of undeclared identifier \'', N, '\''], M), ccl_rc_throw(error(refusal(M, here(F, L)), early)).
ccl_talign_self_known(_, _).
%% A TYPEDEF OF A NOEXCEPT FUNCTION TYPE KEEPS ITS MARK (C++17, [except.spec]/2; 0.205): `typedef void FN() noexcept;' names
%% `void() noexcept', which the declarator's rule took for a declared function's own type and stripped (ccl_own_fn_nx); its
%% suffix noted the name as noexcept (ccl_note_nx), which gives the mark back, so `FN *p = nf;' calls through a pointer to a
%% noexcept function (`noexcept(p())' was 0)
%% A CONDITIONAL ONE IS ITS CONDITION'S (0.205): the declarator's noted condition (ccl_note_nxc/1) folded here where it is a
%% constant -- `typedef void FC() noexcept(sizeof(int) > 8);' no noexcept, `noexcept(sizeof(int) < 8)' the mark -- else the mark
%% nxif(E), which the desugaring evaluates where the type is resolved (cpp_fn_nx_cond/2, cpp_fn_type_nx/1)
ccl_typedef_nx(N, fn(R, Ps, V), fn(R, Ps, V1)) :- ccl_lang(cpp), atom(N), ccl_nothrow(N), !,
    (   nb_current('$ccl_nxc', N-E) -> ( catch(once(ccl_const_eval(E, X)), _, fail), integer(X) -> ( X =\= 0 -> M = noexcept ; M = none ) ; M = nxif(E) )
    ;   M = noexcept ),
    ( M == none -> V1 = V ; nonvar(V), V = q(W, Qs) -> ( memberchk(M, Qs) -> V1 = V ; append(Qs, [M], Qs1), V1 = q(W, Qs1) ) ; V1 = q(V, [M]) ).
ccl_typedef_nx(_, T, T).
ccl_talign_type(base(Q0, S), base([taligned(E)|Q1], S)) :- select(aligned(E), Q0, Q1), !.
ccl_talign_type(ptr(Q0, P), ptr([taligned(E)|Q1], P)) :- select(aligned(E), Q0, Q1), !.
ccl_talign_type(arr(N, E0), arr(N, E)) :- !, ccl_talign_type(E0, E).
ccl_talign_type(T, T).
ccl_add_layout_q(Q, base(Qs, S), base(Qs1, S)) :- !, ( memberchk(Q, Qs) -> Qs1 = Qs ; Qs1 = [Q|Qs] ).
ccl_add_layout_q(Q, ptr(Qs, T), ptr(Qs1, T)) :- !, ( memberchk(Q, Qs) -> Qs1 = Qs ; Qs1 = [Q|Qs] ).
ccl_add_layout_q(Q, arr(N, T0), arr(N, T)) :- !, ccl_add_layout_q(Q, T0, T).
ccl_add_layout_q(_, T, T).
%% A PACKED ENUM (GCC's, which clang reads): its values' smallest integer type -- unsigned char for 0 to 255, signed char for -128
%% to 127, then the shorts --, as the enum's underlying type marked `packed_enum', so that no C23 rule takes it for a fixed one
%% (its enumerators stay ints, ccl_enum_typed/2). An enum whose values need an int keeps its natural layout, and one whose
%% values do not fold here is left as it was
ccl_packed_enum(H, Tl, B0, Es, B) :- ccl_packed_enum_(H, Tl, B0, Es, B1), ccl_aligned_enum(H, Tl, B1, B).
ccl_packed_enum_(H, Tl, none, Es, B) :- ( memberchk(packed(_), H) ; memberchk(packed(_), Tl) ), ccl_enum_values(Es, 0, [], Vs), Vs \== [], !,
    min_list(Vs, Min), max_list(Vs, Max), ccl_packed_enum_type(Min, Max, S), ( S == [int] -> B = none ; B = base([packed_enum], S) ).
ccl_packed_enum_(_, _, B, _, B).
%% GCC'S `aligned' ON AN ENUM (0.205): the type's alignment raised, its size and its values' type as they were, as clang lays it --
%% the qualifier aligned(E) on the base, which ccl_size_align/3 reads, the base `[int]' marked packed_enum where none was written
%% (no fixed one: its enumerators stay ints and C++'s underlying type is the values', cpp_underlying_of/2). `struct { char c; enum
%% E e; }' over `enum __attribute__((aligned(8))) E' was 8 bytes, e at 4, where clang lays 16, e at 8
ccl_aligned_enum(H, Tl, B0, B) :- ( memberchk(align_as(E), H) ; memberchk(align_as(E), Tl) ), !,
    ( B0 == none -> B = base([packed_enum, aligned(E)], [int]) ; B0 = base(Q, S) -> B = base([aligned(E)|Q], S) ; B = B0 ).
ccl_aligned_enum(_, _, B, B).
ccl_enum_values([], _, _, []).
ccl_enum_values([enumerator(N, E)|Es], Next, Sofar, [V|Vs]) :-
    ( E == none -> V = Next ; E = int(V0), integer(V0) -> V = V0 ; catch(once(ccl_const_eval_in(E, Sofar, V)), _, fail), integer(V) ),
    V1 is V + 1, ccl_enum_values(Es, V1, [N-V|Sofar], Vs).
ccl_packed_enum_type(Min, Max, S) :- Min >= 0, !, ( Max =< 255 -> S = [unsigned, char] ; Max =< 65535 -> S = [unsigned, short] ; Max =< 4294967295 -> S = [unsigned, int] ; S = [unsigned, long] ).
ccl_packed_enum_type(Min, Max, S) :- ( Min >= -128, Max =< 127 -> S = [signed, char] ; Min >= -32768, Max =< 32767 -> S = [short] ; Min >= -2147483648, Max =< 2147483647 -> S = [int] ; S = [long] ).
ccl_packed_enum_base(base(Q, _)) :- memberchk(packed_enum, Q).
ccl_hidden_now :- nb_current('$ccl_hidden', yes).
ccl_hidden_lead :- nb_current('$ccl_hidden_lead', yes).   % a leading attribute's mark, carried past the item rule that dropped it
ccl_balanced --> ccl_p('('), !, ccl_balanced, ccl_p(')'), ccl_balanced.
ccl_balanced --> [tok(K, V, _)], { \+ ( K == p, ( V == '(' ; V == ')' ) ) }, !, ccl_balanced.
ccl_balanced --> [].

ccl_struct_spec(Env, T) --> ccl_line(KL), ccl_kw(K), { K == struct ; K == union ; K == class }, !, { ccl_layout_saved(Sv), b_setval('$ccl_key_line', KL) },
    ( ccl_struct_body(Env, K, T) -> { ccl_layout_put(Sv) } ; { ccl_layout_put(Sv), fail } ).   % an attribute before the key is the declaration's (0.203)
ccl_struct_body(Env, K0, T) --> { ccl_dep_mark(DG0) }, ccl_attrs_align(A0), { ( ccl_lang(c) -> ccl_pa_apply(record) ; true ), ccl_layout_grab(A0, A00), ccl_dep_split(DG0, D1), ccl_nd_split(DG0, X1), ccl_vis_split(DG0, A00, A) }, ccl_comma_here(SE), ccl_id(N), !, { ccl_own_not(N) }, ccl_tag_kind(K0, N), ccl_tag_kind_was(K0, K), ( ccl_peek(p, '::') -> [] ; { ( ccl_lang(cpp) -> ccl_add_env(N), ccl_note_if_template(N) ; true ) } ), ccl_class_targs(Env, N, Name),   % the head's first name is the class's own only where no `::' follows it (0.109): `friend struct std::__segmented_iterator_traits;' made `std' a type name for the rest of the header
    ( ccl_cpp, { ( X1 = nd(XA) -> A0a = [cppattr(tag, XA)|A] ; A0a = A ), ( D1 = cd(DL, DM) -> A1 = [cppattr(tag, deprecated(DL, DM))|A0a] ; A1 = A0a ) }, ccl_class_tail(Env, K, Name, A1, T), !, ccl_cdep_elab(Name, T, SE) ; ccl_p('{'), !, { ccl_gattrs_saved(GS) }, ccl_members(Env, Ms0), { ccl_gattrs_put(GS), ccl_layout_clear }, ccl_p('}'), { ccl_dep_mark(DG1) }, ccl_attrs, { ccl_dep_split(DG1, D2), ccl_tagdep_note(N, D1, D2), ccl_nd_split(DG1, X2), ccl_tagnd_note(N, X1, X2), ccl_layout_grab(none, A2), append(A, A2, A3), ccl_align_members(A3, Ms0, Ms), T =.. [K, N, Ms] } ; { T =.. [K, N, none], ccl_tagdep_note(N, D1, none), ccl_tagnd_note(N, X1, none) } ).   % GCC's `packed' and `aligned' before the name and after the brace (0.203, ccl_layout_grab/2)
ccl_struct_body(Env, K, T) --> { ccl_dep_mark(DG0), nb_getval('$ccl_key_line', KL) }, ccl_attrs_align(A0), { ccl_layout_grab(A0, A), ccl_dep_split_c(DG0, D1) }, ccl_p('{'), { ccl_gattrs_saved(GS) }, ccl_class_members(Env, anon, [], Ms), { ccl_gattrs_put(GS), ccl_layout_clear }, ccl_p('}'), { ccl_dep_mark(DG1) }, ccl_attrs, { ccl_dep_split_c(DG1, D2), ccl_tagdep_note(anon(K, KL), D1, D2), ccl_layout_grab(none, A2), append(A, A2, A3) }, ccl_class_twin(K, anon, Ms, Ms1), { ccl_make_class(K, anon, [], Ms1, A3, T) }.
%% THE VISIBILITY OF A CLASS (1.6.196; GCC's manual, the common type attributes): `struct __attribute__((visibility("hidden"))) H {',
%% taken out of the declarators' notes, or the pragma's in force, is the layout marker vis(K) of the class in C++, and the state
%% that its members' declarators take while its body is read (ccl_dst_gattrs/3); in C a type's visibility says nothing of an object
ccl_vis_split(G0, A0, A) :- ( nb_current('$ccl_gattrs', G) -> true ; G = [] ), ( member(visibility(V), G), \+ memberchk(visibility(V), G0) -> select(visibility(V), G, G1), b_setval('$ccl_gattrs', G1) ; true ),
    (   ccl_lang(cpp), ( nonvar(V) -> true ; nb_current('$ccl_dst', dst(Vs)), memberchk(vis(V), Vs) ) -> A = [vis(V)|A0] ; A = A0 ).
ccl_vis_in(A, S0) :- ( nb_current('$ccl_dst', S0) -> true ; S0 = dst([]) ), ( memberchk(vis(V), A) -> S0 = dst(Vs), b_setval('$ccl_dst', dst([vis(V)|Vs])) ; true ).
ccl_vis_out(S0) :- b_setval('$ccl_dst', S0).
%% C'S `deprecated' ON A TAG, AN ENUMERATOR AND A MEMBER (1.6.125; GCC's manual, the common type attributes and the enumerator
%% attributes; C23 6.7.12.3): the attribute after the key, `struct __attribute__((deprecated)) T {', and after the closing brace,
%% `} __attribute__((deprecated("m")));', is the tag's -- the note is taken out of the declarator's (ccl_dep_split/2), so that
%% `struct T2 { int x; } __attribute__((deprecated)) t2v;' marks T2 and not t2v, whose use said `'t2v' is deprecated' --, and an
%% enumerator's is the enumerator's. Each is a note of the specifiers that hold it ('$ccl_tagdeps', a backtrackable td(List)),
%% and their end makes it a qualifier of the base (ccl_tagdeps_close/3): gattr(tagdep(Tag, Line, Words)) and gattr(edep(Name,
%% Line, Words)), which a kept read holds, and which the bulk noter writes into the enumerators' table as '$dt'(Tag)-d(Line,
%% Words) and '$de'(Name)-d(Line, Words) (ccl_collect_deps/3) for the lowering, which notes every unit again (ir_dep_table/1). A member's is the
%% qualifier gattr(deprecated(Line, Words)) of its type (ccl_member_dep/2), its specifiers' or its declarator's, the
%% declarator's taken out of the notes: `struct S { int b __attribute__((deprecated)); } s1;' made s1 deprecated. THE NOTES OF
%% THE DECLARATION ARE SET ASIDE WHILE A RECORD'S BODY IS READ and put back after it (ccl_gattrs_saved/1): the members' specifiers
%% start the notes afresh, so the attribute before a declaration's specifiers, `__attribute__((deprecated)) struct LD { int x;
%% } ld1;', was lost over the body, and a later declarator's over a record in an initializer before it. In C alone; an unnamed
%% record's or enumeration's stays its declarator's, as it was (Not done: clang names the type by its place and column)
ccl_dep_mark(G) :- ( nb_current('$ccl_gattrs', G) -> true ; G = [] ).
ccl_dep_split(G0, D) :- nb_current('$ccl_gattrs', G), member(X, G), X = deprecated(L, M), \+ memberchk(X, G0), !, ( ccl_lang(c) -> D = d(L, M) ; D = cd(L, M) ), ccl_dep_drop(G, X, G1), b_setval('$ccl_gattrs', G1).   % in C++ the note is taken out and says nothing yet (1.6.170), a class's marker (1.6.196)
ccl_dep_split(_, none).
ccl_dep_split_named(N, G0, D) :- ( N == anon -> ccl_dep_split_c(G0, D) ; ccl_dep_split(G0, D) ).
%% A RECORD'S AND AN ENUMERATION'S OF NO NAME IS THE TAG'S TOO (1.6.196): clang names the type by its key's place, `'struct (unnamed at F:L:C)'
%% is deprecated' at the declaration, or by the typedef that names it; the tag here is anon(Key, Line), the key's line, and each
%% enumerator of the enumeration has an entry '$dea'(Name)-da(Line, Words, Tag). It was left to the declarator, whose every use said
%% its word. C++'s stays the declarator's
ccl_dep_split_c(G0, D) :- ( ccl_lang(c) -> ccl_dep_split(G0, D) ; D = none ).
ccl_anon_enum_deps(Es, KL, D1, D2) :- ( ( D1 = d(L, M) -> true ; D2 = d(L, M) ) -> ccl_anon_enum_deps_(Es, KL, L, M) ; true ).
ccl_anon_enum_deps_([], _, _, _).
ccl_anon_enum_deps_([E|Es], KL, L, M) :- ( E = enumerator(N, _) -> ccl_tagdeps_add(eanon(N, L, M, anon(enum, KL))) ; true ), ccl_anon_enum_deps_(Es, KL, L, M).
ccl_dep_drop([X|L], Y, L) :- X == Y, !.
ccl_dep_drop([X|L0], Y, [X|L]) :- ccl_dep_drop(L0, Y, L).
ccl_tagdep_note(N, D1, D2) :- ( D1 = d(L, M) -> true ; D2 = d(L, M) ), !, ccl_tagdeps_add(tagdep(N, L, M)).
ccl_tagdep_note(_, _, _).
%% C'S `nodiscard' AND `warn_unused_result' ON A TAG (1.6.196; C23 6.7.12.2, clang's -Wunused-value): `struct [[nodiscard]] S { ... };' and `}
%% __attribute__((warn_unused_result));' are the tag's as `deprecated' is, a note gattr(tagnd(Tag, A)) of the specifiers and '$dn'(Tag)-A in
%% the enumerators' table (ir_type_nodiscard/2); the note was the declarator's, whose function a call warned of. A record or an
%% enumeration of no name keeps it for its typedef
ccl_nd_split(G0, D) :- nb_current('$ccl_gattrs', G), member(X, G), X = fattr(A), ( A == wur ; A = wur(_) ; A = nodiscard(_) ), \+ memberchk(X, G0), !, D = nd(A), ccl_dep_drop(G, X, G1), b_setval('$ccl_gattrs', G1).
ccl_nd_split(_, none).
ccl_nd_split_named(N, G0, D) :- ( N == anon -> D = none ; ccl_nd_split(G0, D) ).
ccl_tagnd_note(N, D1, D2) :- ( D1 = nd(A) -> true ; D2 = nd(A) ), !, ccl_tagdeps_add(tagnd(N, A)).
ccl_tagnd_note(_, _, _).
ccl_edep_note(N, G0) :- ccl_dep_split(G0, d(L, M)), !, ccl_tagdeps_add(edep(N, L, M)).
ccl_edep_note(_, _).
ccl_tagdeps_add(D) :- ( nb_current('$ccl_tagdeps', td(Ds)) -> true ; Ds = [] ), b_setval('$ccl_tagdeps', td([D|Ds])).
ccl_tagdeps_open(TD0) :- ( nb_current('$ccl_tagdeps', TD0) -> true ; TD0 = td([]) ).   % the notes before these specifiers: an enumerator's value may hold a type's, `B = sizeof(struct Z { int z; })', whose end takes none of the enumeration's away
ccl_tagdeps_close(TD0, Q0, Q) :- ( nb_current('$ccl_tagdeps', td(Ds)), Ds \== [], td(Ds) \== TD0 -> b_setval('$ccl_tagdeps', td([])), ccl_tagdeps_quals(Ds, Q0, Q) ; Q = Q0 ).
ccl_tagdeps_quals([], Q, Q).
ccl_tagdeps_quals([D|Ds], Q0, Q) :- ccl_tagdeps_quals(Ds, [gattr(D)|Q0], Q).
ccl_gattrs_saved(g(Own, Spec)) :- ccl_lang(c), !, ( nb_current('$ccl_gattrs', Own) -> true ; Own = [] ), ( nb_current('$ccl_gattrs_spec', Spec) -> true ; Spec = [] ).
ccl_gattrs_saved(none).
ccl_gattrs_put(g(Own, Spec)) :- !, b_setval('$ccl_gattrs', Own), b_setval('$ccl_gattrs_spec', Spec).
ccl_gattrs_put(_).
ccl_member_dep(T0, T) :- ccl_lang(c), !, ( nb_current('$ccl_gattrs', Own) -> true ; Own = [] ), ( nb_current('$ccl_gattrs_spec', Spec) -> true ; Spec = [] ),
    ( Own == [] -> true ; b_setval('$ccl_gattrs', []) ),
    ( ( memberchk(deprecated(L, M), Own) ; memberchk(deprecated(L, M), Spec) ) -> ccl_add_gattr(deprecated(L, M), T0, T1) ; T1 = T0 ),
    ( T0 = ptr(_, fn(_, _, _)), ( member(fattr(A), Own) ; member(fattr(A), Spec) ), ( A == wur ; A = wur(_) ; A = nodiscard(_) ) -> ccl_add_gattr(fattr(A), T1, T) ; T = T1 ).   % ... and a pointer to a function's warn_unused_result (1.6.196, ir_call_fattr/2)
ccl_member_dep(T0, T) :- \+ T0 = fn(_, _, _), ( nb_current('$ccl_gattrs', Own0) -> true ; Own0 = [] ), ( nb_current('$ccl_gattrs_spec', Spec) -> true ; Spec = [] ), ( member(D, Own0) ; member(D, Spec) ), D = destroy(_), !,   % a static data member's no_destroy (1.6.196)
    findall(G, ( member(G, Own0), G \= destroy(_), G \= deprecated(_, _) ), Own1), b_setval('$ccl_gattrs', Own1), ccl_add_gattr(D, T0, T).
ccl_member_dep(T, T) :- ( nb_current('$ccl_gattrs', Own), memberchk(deprecated(_, _), Own), \+ T = fn(_, _, _) -> ccl_dep_notes_less(Own, Own1), b_setval('$ccl_gattrs', Own1) ; true ).   % C++: a data member's note is dropped (1.6.170)
%% C++'S CONSTRUCTOR'S AND DATA MEMBER'S `nodiscard' AND `deprecated' (1.6.196): the notes are taken out of the declarators' and stand beside
%% the member as a layout marker, cppattr(ctor(Params), G) and cppattr(member(Name), G) (ccl_layout_marker/1), so that no type of a
%% C++ program holds them; the desugaring puts a constructor's on its function's result, and the lowering asks a member's at its use
ccl_ctor_attrs(Ps, As) :- ( nb_current('$ccl_gattrs', G) -> true ; G = [] ), findall(X, ( member(X, G), ( X = deprecated(_, _) ; X = fattr(A), ( A == wur ; A = wur(_) ; A = nodiscard(_) ) ) ), Xs),
    ( Xs == [] -> As = [] ; findall(X, ( member(X, G), \+ memberchk(X, Xs) ), G1), b_setval('$ccl_gattrs', G1), ( Ps = conv(T) -> K = conv(T) ; K = ctor(Ps) ), findall(cppattr(K, X), member(X, Xs), As) ).
ccl_member_note(N, T) :- ccl_lang(cpp), ccl_prog_text, atom(N), T \= fn(_, _, _), ( nb_current('$ccl_gattrs', Own) -> true ; Own = [] ), ( nb_current('$ccl_gattrs_spec', Spec) -> true ; Spec = [] ),
    ( member(X, Own) ; member(X, Spec) ), X = deprecated(_, _), !, ( nb_current('$ccl_mnotes', m(Ns)) -> true ; Ns = [] ), b_setval('$ccl_mnotes', m([cppattr(member(N), X)|Ns])).
ccl_member_note(_, _).
ccl_member_notes(Ms0, Ms) :- ( nb_current('$ccl_mnotes', m(Ns0)), Ns0 \== [] -> reverse(Ns0, Ns), append(Ms0, Ns, Ms) ; Ms = Ms0 ).
ccl_dep_entry(tagdep(N, L, M), '$dt'(N)-d(L, M)).
ccl_dep_entry(edep(N, L, M), '$de'(N)-d(L, M)).
ccl_dep_entry(eanon(N, L, M, T), '$dea'(N)-da(L, M, T)).
ccl_dep_entry(tagnd(N, A), '$dn'(N)-A).
ccl_dep_entry(deprecated(_, _), '$dm'(any)-1).   % some type has the attribute: the lowering asks a member's only then (ir_dep_members_any/0)
ccl_collect_deps([gattr(D)|Q], [X|E0], E) :- ccl_dep_entry(D, X), !, ccl_collect_deps(Q, E0, E).
ccl_collect_deps([_|Q], E0, E) :- !, ccl_collect_deps(Q, E0, E).
ccl_collect_deps(_, E, E).
%% `alignas' IS KEPT where it sits on a class, a struct or a union ([dcl.align]) -- every other attribute is
%% dropped where it always was. `union alignas(_Align) type { unsigned char __data[N]; };' is how libc++'s
%% aligned_storage states the alignment std::function's inline buffer needs, and `struct alignas(16) V { ... }'
%% is a program's own; dropped, the type came out under-aligned and nothing said so. The value travels as
%% `align_as(E)' at the END of the members (the head is where union_tag and enum_base sit), folded in the
%% class's own words by the desugaring as a bitfield's width and an array's bound are.
ccl_attrs_align(A) --> ccl_align_attr(A0), !, ccl_attrs_align(A1), { ( A0 == none -> A = A1 ; A = A0 ) }.
ccl_attrs_align(none) --> [].
ccl_align_attr(align(E)) --> ccl_c23, ccl_id(alignas), !, ccl_p('('), ccl_align_arg(E), ccl_p(')').
ccl_align_attr(align(E)) --> ccl_cpp, ccl_kw(alignas), !, ccl_p('('), ccl_align_arg(E), ccl_p(')').
ccl_align_attr(none) --> ccl_gnu_attr.
ccl_align_arg(alignof_type(T)) --> ccl_type_name([], T), ccl_peek(p, ')'), { ccl_align_type_ok(T) }, !.          % alignas(T) is alignof(T)
ccl_align_arg(E) --> ccl_line(AL), ccl_comma_here(AS), ccl_cond_expr(E), { ccl_comma_at(AL, E, AS), ccl_dep_at(AL, E, AS) }.   % its commas (1.6.184)
%% ... where a bare name IS a type (0.194): the type rule takes any name before `)', and `alignas(K)' over a constexpr object
%% and `alignas(_Alignment)' over a value template parameter were the alignment of a type named so, which nothing folds
ccl_align_type_ok(base(_, [typedef(N)])) :- atom(N), !, ccl_known_typedef(genv, N), \+ ccl_local_variable(N).
ccl_align_type_ok(_).
ccl_align_members(none, Ms, Ms) :- !.
ccl_align_members(align(E), Ms0, Ms) :- !, append(Ms0, [align_as(E)], Ms).
ccl_align_members(Marks, Ms0, Ms) :- append(Ms0, Marks, Ms).   % the markers of GCC's attributes and of `alignas' (0.203)
%% C++: `struct N final : public B, C { ... }' -- class(Kind, N, Bases, Ms) when
%% it has bases, is a `class', or holds anything but fields; else C's struct
%% `struct X<int>', `struct X<T *>': a specialization, its name the template-id
%% a NESTED class DEFINED OUT OF ITS ENCLOSING CLASS: `class locale::facet : public __shared_count { ... }' and
%% `class basic_ostream<_CharT, _Traits>::sentry { ... }', which is how libc++ writes half of <locale> and <ostream>.
%% The name is the qualified one, as an out-of-class MEMBER's already is, and the template arguments come first.
ccl_class_targs(Env, N, Name) --> ccl_cpp, ccl_peek(p, '<'), !, ccl_targs(Env, As), ccl_class_qual(Env, tmpl(N, As), Name).
ccl_class_targs(Env, N, Name) --> ccl_cpp, ccl_peek(p, '::'), !, ccl_class_qual(Env, N, Name).
ccl_class_targs(_, N, N) --> [].
ccl_class_qual(Env, H, Name) --> ccl_cpp, ccl_peek(p, '::'), !, ccl_p('::'), ccl_id(M), ccl_class_targs(Env, M, Inner), { ccl_class_qname(H, Inner, Name) }.
ccl_class_qual(_, H, H) --> [].
ccl_class_qname(N, scoped(P, L), scoped([N|P], L)) :- !.
ccl_class_qname(N, M, scoped([N], M)).
ccl_class_head_words(F) --> ccl_id(W), { memberchk(W, [final, trivially_relocatable_if_eligible, replaceable_if_eligible]) }, !, ccl_class_head_words(F0), { W == final -> F = [final_class] ; F = F0 }.   % C++26's relocation words ([class.prop]) dropped
ccl_class_head_words([]) --> [].
%% A CLASS'S `final' IS KEPT, the layout marker `final_class' among its members (0.206; [class.pre]/3): `__is_final' asks it,
%% where it was read and dropped and `std::is_final_v' was false for every class
ccl_class_tail(Env, K, N, A, T) --> ccl_class_head_words(F), ( ccl_p(':'), !, ccl_bases(Env, Bs) ; { Bs = [] } ),
    ( ccl_p('{'), !, { ccl_vis_in(A, DS) }, ccl_class_members(Env, N, Bs, Ms), { ccl_vis_out(DS), ccl_layout_clear }, ccl_p('}'), { ccl_dep_mark(DG1) }, ccl_attrs, { ccl_nd_split(DG1, _), ccl_layout_grab(none, A2), append(A, A2, A30), append(A30, F, A3) }, ccl_class_twin(K, N, Ms, Ms1), { ccl_make_class(K, N, Bs, Ms1, A3, T) } ; { Bs == [], T =.. [K, N, none] } ).
%% TWO LOCAL CLASSES OF ONE NAME ON ONE LINE ARE TWO (1.6.196; [class.local], [basic.link]/8): the desugaring keys a local class by its
%% line, its function and its text (cpp_local_key/2), so `{ struct S { ... }; ... } { struct S { ... }; ... }' of one text on one line -- a
%% macro's two uses -- was one class, one static local in its member functions and one type. The second on a line, and each after it,
%% holds an empty typedef of its rank among its members, so its text is its own; the place is the tokens left after its brace
ccl_class_twin(K, N, Ms, Ms1, S, S) :- K \== union, ccl_lang(cpp), ccl_in_block, \+ nb_current('$ccl_lib_unit', yes), S = [tok(_, _, L)|_], !, length(S, P),
    ( nb_current('$ccl_twins', twins(L, N, Ps0)) -> true ; Ps0 = [] ), ( memberchk(P, Ps0) -> Ps = Ps0 ; append(Ps0, [P], Ps) ), nb_setval('$ccl_twins', twins(L, N, Ps)),
    nth1(I, Ps, P), ( I =:= 1 -> Ms1 = Ms ; append(Ms, [typedef(I, [])], Ms1) ).
ccl_class_twin(_, _, Ms, Ms, S, S).
ccl_base_virtual(virtual) --> ccl_kw(virtual), !.
ccl_base_virtual(none) --> [].
ccl_bases(Env, [base(A1, Q)|Bs]) --> ccl_base_virtual(V1), ( ccl_kw(A), { memberchk(A, [public, private, protected]) }, ! ; { A = none } ), ccl_base_virtual(V2), ccl_comma_here(S0), ccl_qname(Env, type, Q0), { atom(Q0) -> ccl_cdep_type(Q0, S0) ; ccl_cdep_path(Q0, S0) }, ccl_targ_pack(Q0, Q),
    { ( ( V1 == virtual ; V2 == virtual ) -> A1 = virtual(A) ; A1 = A ) },   % a VIRTUAL base is marked, `virtual(Access)': libc++'s basic_ostream shares its basic_ios so, and the desugaring lays it out as the ABI does
    ( ccl_p(','), !, ccl_bases(Env, Bs) ; { Bs = [] } ).
ccl_class_members(Env, N, Bs, Ms) --> { ccl_class_push(N) }, ccl_member_templates_ahead, ccl_cls_names_ahead(N, Bs, O),
    ( ccl_members(Env, Ms), { ccl_class_pop, ccl_cls_leave(O) }, ! ; { ccl_class_pop, ccl_cls_leave(O) }, { fail } ).
%% A MEMBER TEMPLATE IS A TEMPLATE THROUGHOUT ITS CLASS'S BODY ([class.mem]: a member function's body is a
%% complete-class context), so its name is noted BEFORE the members are read, by a scan of the body's tokens at
%% the class's own depth: `template < ... >' skipped to its close, then the identifier before the first `(' at
%% angle depth 0 (the declarator-id; an `operator' or a `;' first is no function). libc++ writes `__rehash<true>(__n)'
%% at line 906 of its hash table and declares `template <bool> void __rehash(size_type)' at line 1010, and read in
%% order the call was the comparison `(__rehash < true) > (__n)'.
%% THE SCAN STAYS IN ITS MEMBER (0.183): a parenthesized group is skipped whole, since its `<' and `>' are comparisons, and
%% a `;' or a `}' ends the search of a head or of a declarator-id. libc++ 21's <variant> writes `enable_if_t<(_Ip <
%% sizeof...(_Types)), int> = 0' in its constructors' heads; the scan counted that `<' as an angle bracket, ran past the
%% class's end and noted the first `Name (' it met 2,600 lines on -- `shared_ptr', in its own class -- as a member
%% FUNCTION template of `variant'. The deduction guide `shared_ptr(weak_ptr<_Tp>) -> shared_ptr<_Tp>' then read its
%% result as the plain name and failed: the read of <mutex> stopped there, silently (629 of its 756 items), and the
%% read of <thread> after it in the same process too, so the summaries a cold build wrote were partial (`stdthread' over
%% libc++ 21 over a fresh HOME). The program's own text meets it the same way (`scanahead.cpp').
ccl_member_templates_ahead(S, S) :- ( S = [tok(p, '{', _)|R] -> ccl_scan_mts(R, 1) ; ccl_scan_mts(S, 1) ).
ccl_scan_mts([], _) :- !.
ccl_scan_mts(_, 0) :- !.
ccl_scan_mts([tok(p, '{', _)|Ts], D) :- !, D1 is D + 1, ccl_scan_mts(Ts, D1).
ccl_scan_mts([tok(p, '}', _)|Ts], D) :- !, D1 is D - 1, ccl_scan_mts(Ts, D1).
ccl_scan_mts([tok(kw, template, _), tok(p, '<', _)|Ts], 1) :- !,
    ( ccl_scan_close(Ts, 0, Rest), ccl_scan_did(Rest, 0, none, N-K) -> ccl_note_mt(K, N)
    ; ccl_scan_close(Ts, 0, [tok(kw, using, _), tok(id, N, _), tok(p, '=', _)|_]) -> ccl_note_template(N)   % a member ALIAS template's name is a template ahead too (0.99)
    ; true ), ccl_scan_mts(Ts, 1).
%% AND A CLASS-SCOPE ALIAS IS A TYPE THROUGHOUT ITS CLASS'S BODY, by the same rule ([class.mem]/6; 0.99): libc++'s
%% basic_format_string writes `_Context{__types_.data(), ...}' in its constructor and `using _Context = ...;' under
%% `private:' after it, and read in order the braced temporary of an unknown name stopped the C++20 <iostream> at
%% <format>; `using N =' notes N, and `typedef ... N;' the name right before its `;' (a function pointer's ends in `)')
ccl_scan_mts([tok(kw, using, _), tok(id, N, _), tok(p, '=', _)|Ts], 1) :- !, ccl_add_env(N), ccl_scan_mts(Ts, 1).
ccl_scan_mts([tok(kw, using, _), tok(id, N, _), tok(p, '[', _), tok(p, '[', _)|Ts], 1) :- ccl_scan_attr_end(Ts, Rest), Rest = [tok(p, '=', _)|Ts1], !, ccl_add_env(N), ccl_scan_mts(Ts1, 1).   % `using _Alloc [[__gnu__::__nodebug__]] = allocator<_CharT>;' (libc++ 21's _LIBCPP_NODEBUG; 0.122): the attribute stands between the name and the `='
ccl_scan_mts([tok(kw, typedef, _)|Ts], 1) :- !, ( ccl_scan_semi(Ts, none, Last, Rest) -> ( Last = tok(id, N, _) -> ccl_add_env(N) ; true ), ccl_scan_mts(Rest, 1) ; true ).
%% AND A NESTED CLASS OR ENUM, by the same rule (0.201): `struct N {', `class N :', `union N;', `enum class N : int {' at
%% the body's depth notes N as a type, a member class template's name aside (the template head's clause has noted it a
%% template). libc++ 18's stop_callback delegates `: stop_callback(__private_tag{}, ...)' in its public constructors and
%% declares `struct __private_tag {};' under `private:' after them, and read in order the braced temporary of an unknown
%% name stopped the read of <stop_token> at its first constructor: `std::stop_source' was no type.
ccl_scan_mts([tok(kw, K, _), tok(id, N, _), T|Ts], 1) :- memberchk(K, [struct, class, union]), ccl_scan_type_head(T), !,
    ( ccl_known_template(N) -> true ; ccl_add_env(N) ), ccl_scan_mts([T|Ts], 1).
ccl_scan_mts([tok(kw, enum, _)|Ts0], 1) :- ( Ts0 = [tok(kw, K, _)|Ts1], memberchk(K, [class, struct]) -> true ; Ts1 = Ts0 ), Ts1 = [tok(id, N, _), T|Ts], ccl_scan_type_head(T), !,
    ccl_add_env(N), ccl_scan_mts([T|Ts], 1).
ccl_scan_mts([_|Ts], D) :- ccl_scan_mts(Ts, D).
ccl_scan_type_head(tok(p, P, _)) :- memberchk(P, ['{', ':', ';']).
ccl_scan_type_head(tok(id, final, _)).
ccl_scan_attr_end([tok(p, ']', _), tok(p, ']', _)|Ts], Ts) :- !.
ccl_scan_attr_end([_|Ts], R) :- ccl_scan_attr_end(Ts, R).
ccl_scan_semi([tok(p, ';', _)|Ts], Last, Last, Ts) :- !.
ccl_scan_semi([tok(p, '{', _)|_], _, _, _) :- !, fail.                                          % a struct typedef'd with its body: not this scan's
ccl_scan_semi([T|Ts], _, Last, Rest) :- ccl_scan_semi(Ts, T, Last, Rest).
ccl_scan_close([tok(p, '>', _)|Ts], 0, Ts) :- !.
ccl_scan_close([tok(p, '(', _)|Ts], D, R) :- !, ccl_scan_parens(Ts, 0, Rest), ccl_scan_close(Rest, D, R).   % a group's `<' and `>' are comparisons (0.183)
ccl_scan_close([tok(p, P, _)|_], _, _) :- memberchk(P, [';', '}']), !, fail.                        % past the head: a miscount ends here (0.183)
ccl_scan_close([tok(p, '<', _)|Ts], D, R) :- !, D1 is D + 1, ccl_scan_close(Ts, D1, R).
ccl_scan_close([tok(p, '>', _)|Ts], D, R) :- !, D1 is D - 1, ccl_scan_close(Ts, D1, R).
ccl_scan_close([tok(p, '>>', _)|Ts], 1, Ts) :- !.
ccl_scan_close([tok(p, '>>', _)|Ts], D, R) :- !, D1 is D - 2, ccl_scan_close(Ts, D1, R).
ccl_scan_close([_|Ts], D, R) :- ccl_scan_close(Ts, D, R).
ccl_scan_did([tok(p, '(', _)|Ts], 0, tok(_, W, _), N) :- ccl_scan_group_word(W), !, ccl_scan_parens(Ts, 0, Rest), ccl_scan_did(Rest, 0, none, N).   % `__attribute__((...))', `alignas(...)', `decltype(...)': a group, not the declarator; libc++ writes three attributes before every member's type
ccl_scan_did([tok(p, '[', _), tok(p, '[', _)|Ts], D, _, N) :- !, ccl_scan_attr(Ts, Rest), ccl_scan_did(Rest, D, none, N).   % `[[...]]'
ccl_scan_did([tok(kw, K, _), tok(id, N, _)|Ts], 0, _, N-type) :- memberchk(K, [struct, class, union]), \+ Ts = [tok(p, '::', _)|_], !.   % a member CLASS template's name, `template <class, class _Yp> struct __shared_ptr_default_delete : ...': shared_ptr USES it two hundred lines before it declares it, which a complete-class context allows ([class.mem]/6), and read in order `__shared_ptr_default_delete < _Tp , _Yp > ( )' was a pair of comparisons   % ... never a QUALIFIED name (0.109): `template <class> friend struct std::__segmented_iterator_traits;' in join_view names no member, and noted as one `std' became a class template for the rest of <ranges> -- `std::forward<_Range>(r)' no longer read and the header stopped, silently, at take's functor
ccl_scan_did([tok(p, '(', _)|_], 0, tok(id, N, _), N-fn) :- !.
ccl_scan_did([tok(p, '(', _)|Ts], D, _, N) :- D > 0, !, ccl_scan_parens(Ts, 0, Rest), ccl_scan_did(Rest, D, none, N).   % inside a template-id, a group is skipped (0.183)
ccl_scan_did([tok(p, P, _)|_], _, _, _) :- memberchk(P, [';', '}']), !, fail.                         % ... and the member ends at its `;' or `}', whatever the depth (0.183)
ccl_scan_did([tok(p, '(', _)|_], 0, _, _) :- !, fail.
ccl_scan_did([tok(p, P, _)|_], 0, _, _) :- memberchk(P, [';', '{', '}']), !, fail.
ccl_scan_did([tok(kw, K, _)|_], _, _, _) :- memberchk(K, [operator, template]), !, fail.
ccl_scan_did([T|Ts], D, _, N) :- T = tok(p, '<', _), !, D1 is D + 1, ccl_scan_did(Ts, D1, T, N).
ccl_scan_did([T|Ts], D, _, N) :- T = tok(p, '>', _), !, D1 is max(0, D - 1), ccl_scan_did(Ts, D1, T, N).
ccl_scan_did([T|Ts], D, _, N) :- T = tok(p, '>>', _), !, D1 is max(0, D - 2), ccl_scan_did(Ts, D1, T, N).
ccl_scan_did([T|Ts], D, _, N) :- ccl_scan_did(Ts, D, T, N).
%% a member FUNCTION template's name is a template and NO TYPE, as a free one has been since 0.45: libc++ writes
%% `value_type __t(_Ops::__iter_move(__first));' (push_heap, rotate, sort), which read as a DECLARATION of a
%% function `__t' taking a parameter of type `_Ops::__iter_move' -- the vexing parse C++ resolves by knowing what
%% the member is, and `no_member_type(_IterOps._ClassicAlgPolicy, __iter_move)' is what that asks of the class
ccl_note_mt(fn, N) :- ccl_current_class(C), C == N, !, ccl_note_template(N).   % a CONSTRUCTOR template's (or a destructor's) declarator-id is the CLASS's own name, and the class is a type: noted as a function template, `pair<_T1, _T2>' was no type and `<vector>' stopped at pair's deduction guide
ccl_note_mt(fn, N) :- !, ccl_note_template(N), ccl_note_fn_template(N).
ccl_note_mt(_, N) :- ccl_note_template(N).
ccl_scan_group_word(W) :- memberchk(W, ['__attribute__', alignas, decltype, noexcept, '__declspec', sizeof, typeof, '__typeof__', alignof, '__alignof__', static_assert, requires]).
ccl_scan_parens([tok(p, ')', _)|Ts], 0, Ts) :- !.
ccl_scan_parens([tok(p, '(', _)|Ts], D, R) :- !, D1 is D + 1, ccl_scan_parens(Ts, D1, R).
ccl_scan_parens([tok(p, ')', _)|Ts], D, R) :- !, D1 is D - 1, ccl_scan_parens(Ts, D1, R).
ccl_scan_parens([_|Ts], D, R) :- ccl_scan_parens(Ts, D, R).
ccl_scan_attr([tok(p, ']', _), tok(p, ']', _)|Ts], Ts) :- !.
ccl_scan_attr([_|Ts], R) :- ccl_scan_attr(Ts, R).
ccl_class_push(N) :- nb_getval('$ccl_class', S), nb_setval('$ccl_class', [N|S]).
ccl_class_pop :- nb_getval('$ccl_class', [_|S]), nb_setval('$ccl_class', S).
%% the class a constructor is known by: its BARE name, through a template-id and through the qualified name an
%% out-of-class definition carries (`class locale::facet { ... facet(size_t); ... }')
ccl_current_class(N) :- nb_getval('$ccl_class', [C|_]), ccl_class_bare(C, N).
ccl_class_bare(scoped(_, L), B) :- !, ccl_class_bare(L, B).
ccl_class_bare(tmpl(N, _), N) :- !.
ccl_class_bare(N, N).
%% A CLASS'S MEMBERS ARE THE PROGRAM'S NAMES IN ITS SCOPE (1.6.9; [basic.lookup.unqual]/1, [class.member.lookup]): a
%% member function's body, a default member initializer and a constructor's mem-initializers find a name in the class's
%% scope and its bases' before the namespace's, and a member declared further down the class too, since each is a
%% complete-class context ([class.mem]/6). So a call there of a name that a member of the class or of a base declares
%% is that member's, as a declaration of the program's own is (ccl_prog_named/1): `void print(int k) const' beside
%% `void show() const { print(7); }' was the global macro print's, refused `macro 'print' failed', and a static
%% `println' of a class called by its own static member printed the macro's line. The names that the class's members
%% declare are scanned ahead at its `{' (ccl_cls_scan/6), as a member template's are (ccl_member_templates_ahead//0);
%% the class's names with its bases' are kept by the class's bare name ('$ccl_cls_names') and stand in the frame of the
%% class's names ('$ccl_cls_frame', the enclosing class's names after them) while its body is read, and while the body
%% of a member that is defined out of its class is (ccl_cls_enter/2). C++ and the program's own text alone: a library
%% header's read calls no macro (ccl_lib_unit/1), and C's members are no names in a scope
ccl_cls_names_ahead(N, Bs, O, S, S) :- ccl_lang(cpp), ccl_prog_text, !,
    ( S = [tok(p, '{', _)|R] -> true ; R = S ), ccl_cls_scan(R, 1, 0, no, [], Ns0), ccl_cls_bases(Bs, Ns0, Ns),
    ccl_cls_key_enc(E), ( ccl_class_base(N, K), K \== anon -> ccl_cls_key_now(E, K, QK), ccl_cls_record(K, QK, Ns) ; K = anon, QK = anon ), ccl_cls_push(Ns, O), ccl_cls_types_open(E, QK, Bs), ccl_cls_key_top(QK), ccl_cls_body_top(R).
ccl_cls_names_ahead(_, _, keep, S, S).
%% the names that a class's members declare, from its body's tokens: an identifier at the body's own depth and outside
%% any parentheses, before a `(' (a member function's or a constructor's declarator), a `;', a `,', a `=', a `[', a `{'
%% or a `:' (a data member's, a using-declaration's), where no initializer is read; a template's head is passed whole,
%% and a member function's body, a nested class's and a braced initializer stand deeper
ccl_cls_scan([], _, _, _, Ns, Ns) :- !.
ccl_cls_scan([tok(p, '}', _)|_], 1, _, _, Ns, Ns) :- !.
ccl_cls_scan([tok(p, '{', _)|Ts], D, P, K, Ns0, Ns) :- !, D1 is D + 1, ccl_cls_scan(Ts, D1, P, K, Ns0, Ns).
ccl_cls_scan([tok(p, '}', _)|Ts], D, P, K, Ns0, Ns) :- !, D1 is D - 1, ( D1 =:= 1, P =:= 0 -> K1 = no ; K1 = K ), ccl_cls_scan(Ts, D1, P, K1, Ns0, Ns).
ccl_cls_scan([_|Ts], D, P, K, Ns0, Ns) :- D > 1, !, ccl_cls_scan(Ts, D, P, K, Ns0, Ns).
ccl_cls_scan([tok(p, '(', _), tok(p, R, _), tok(id, W, _), tok(p, ')', _)|Ts], 1, 0, no, Ns0, Ns) :- memberchk(R, ['*', '&']), !, ccl_cls_scan(Ts, 1, 0, no, [W|Ns0], Ns).   % a pointer to a function, or a reference to one: `int (*print)(const char *);'
ccl_cls_scan([tok(p, '(', _)|Ts], 1, P, K, Ns0, Ns) :- !, P1 is P + 1, ccl_cls_scan(Ts, 1, P1, K, Ns0, Ns).
ccl_cls_scan([tok(p, ')', _)|Ts], 1, P, K, Ns0, Ns) :- !, P1 is max(0, P - 1), ccl_cls_scan(Ts, 1, P1, K, Ns0, Ns).
ccl_cls_scan([_|Ts], 1, P, K, Ns0, Ns) :- P > 0, !, ccl_cls_scan(Ts, 1, P, K, Ns0, Ns).
ccl_cls_scan([tok(p, Q, _)|Ts], 1, 0, _, Ns0, Ns) :- memberchk(Q, [';', ',']), !, ccl_cls_scan(Ts, 1, 0, no, Ns0, Ns).
ccl_cls_scan([tok(p, '=', _)|Ts], 1, 0, _, Ns0, Ns) :- !, ccl_cls_scan(Ts, 1, 0, yes, Ns0, Ns).
ccl_cls_scan([tok(kw, template, _), tok(p, '<', _)|Ts], 1, 0, K, Ns0, Ns) :- !, ( ccl_scan_close(Ts, 0, R) -> true ; R = Ts ), ccl_cls_scan(R, 1, 0, K, Ns0, Ns).
ccl_cls_scan([tok(kw, enum, _)|Ts], 1, 0, _, Ns0, Ns) :- ccl_scan_enum(Ts, Es, R), !, ( Ts = [tok(id, W, _)|_] -> Es1 = [W|Es] ; Es1 = Es ), append(Es1, Ns0, Ns1), ccl_cls_scan(R, 1, 0, no, Ns1, Ns).   % an unscoped enumeration's enumerators are the class's names (1.6.74)
ccl_cls_scan([tok(p, ':', _), tok(id, _, _)|Ts], 1, 0, no, Ns0, Ns) :- Ts = [tok(p, Q, _)|_], memberchk(Q, [';', ',', '=']), !, ccl_cls_scan(Ts, 1, 0, no, Ns0, Ns).   % a bit-field's width that is a name, `int a : n;', is no member's (1.6.196)
ccl_cls_scan([tok(id, W, _)|Ts], 1, 0, no, Ns0, Ns) :- Ts = [tok(p, Q, _)|_], memberchk(Q, ['(', ';', ',', '=', '[', '{', ':']), \+ ccl_scan_group_word(W), !, ccl_cls_scan(Ts, 1, 0, no, [W|Ns0], Ns).
ccl_cls_scan([_|Ts], 1, P, K, Ns0, Ns) :- ccl_cls_scan(Ts, 1, P, K, Ns0, Ns).
%% AN UNSCOPED ENUMERATION'S ENUMERATORS ARE NAMES OF THE CLASS ([dcl.enum]/11, [class.member.lookup]; 1.6.74): `print("{}", 1)' beside
%% `enum E { print = 3 };' in the class was the global macro's, where clang++ refuses the call of an enumerator; the scan passed over the
%% enumeration's braces. Its name and its base passed, the identifiers that begin its items are taken, to its closing brace; a scoped
%% enumeration's, `enum class', are in its own scope, and an opaque declaration has none
ccl_scan_enum([tok(kw, K, _)|_], _, _) :- memberchk(K, [class, struct]), !, fail.
ccl_scan_enum([tok(p, '{', _)|Ts], Es, R) :- !, ccl_scan_enumerators(Ts, 0, yes, Es, R).
ccl_scan_enum([tok(p, P, _)|_], _, _) :- memberchk(P, [';', '}', '(', '=']), !, fail.
ccl_scan_enum([_|Ts], Es, R) :- ccl_scan_enum(Ts, Es, R).
ccl_scan_enumerators([tok(p, '}', _)|R], 0, _, [], R) :- !.
ccl_scan_enumerators([tok(id, W, _)|Ts], 0, yes, [W|Es], R) :- !, ccl_scan_enumerators(Ts, 0, no, Es, R).
ccl_scan_enumerators([tok(p, ',', _)|Ts], 0, _, Es, R) :- !, ccl_scan_enumerators(Ts, 0, yes, Es, R).
ccl_scan_enumerators([tok(p, P, _)|Ts], D, X, Es, R) :- memberchk(P, ['(', '[', '{']), !, D1 is D + 1, ccl_scan_enumerators(Ts, D1, X, Es, R).
ccl_scan_enumerators([tok(p, P, _)|Ts], D, X, Es, R) :- memberchk(P, [')', ']', '}']), D > 0, !, D1 is D - 1, ccl_scan_enumerators(Ts, D1, X, Es, R).
ccl_scan_enumerators([_|Ts], D, X, Es, R) :- ccl_scan_enumerators(Ts, D, X, Es, R).
%% a base's names are the class's (its bare name's entry: a base that the program's text has not defined brings none)
ccl_cls_bases([], Ns, Ns).
ccl_cls_bases([base(_, Q)|Bs], Ns0, Ns) :-
    (   \+ ccl_dep_base(Q), ccl_cls_key_enc(E), ccl_cls_path_of(Q, L), ccl_cls_known_path(E, L, Ms, _) -> append(Ms, Ns0, Ns1)
    ;   \+ ccl_dep_base(Q), ccl_cls_path_of(Q, L), last(L, A), ccl_cls_alias_key(A, 0, K), ccl_cls_known(K, Ms) -> append(Ms, Ns0, Ns1)   % ... and one named by a typedef or an alias (1.6.157)
    ;   Ns1 = Ns0 ), ccl_cls_bases(Bs, Ns1, Ns).
%% A BASE NAMED BY A TYPEDEF OR AN ALIAS ([class.derived]/2, [dcl.typedef]/2; 1.6.157): `typedef B BB; struct D : BB { ... print(4); }'
%% over `B::print' calls the member, as clang++ does; the base's names were looked up by the typedef's name, which no class has,
%% and the call was the global macro's, `macro 'print' failed'. The typedef's type is followed, a few typedefs deep, to the class
ccl_cls_alias_key(A, D, K) :- D < 4, atom(A), \+ ccl_cls_known(A, _), catch(ccl_typedef_of(A, T), _, fail), nonvar(T), T = base(_, [S]), D1 is D + 1,
    (   S = typedef(A1), atom(A1) -> ( ccl_cls_known(A1, _) -> K = A1 ; ccl_cls_alias_key(A1, D1, K) )
    ;   compound(S), ( S = struct(K0, _) ; S = class(_, K0, _, _) ; S = union(K0, _) ), atom(K0), K0 \== anon, ccl_cls_known(K0, _) -> K = K0 ).
ccl_cls_known(K, Ms) :- atom(K), nb_current('$ccl_cls_names', L), memberchk(K-Ms, L).
%% A CLASS'S NAMES ARE KEPT BY ITS QUALIFIED NAME TOO (1.6.74): `::b::S', its namespaces' and its enclosing classes' names before
%% its own, and by its bare name, which two classes of one bare name share; a base and a member defined out of its class find the
%% qualified entry first -- the enclosing class's scope, then each namespace from the innermost out -- and the bare one after.
%% `void b::S::g() { print("{}\n", 9); }' took a::S's `print' by the bare name S, and its macro's call was `use of undeclared
%% identifier 'print''
ccl_cls_known_path(E, L, Ms, QK) :- ( ccl_cls_find('$ccl_cls_names', E, L, QK0) -> QK = QK0, ccl_cls_known(QK, Ms) ; last(L, K), ccl_cls_known(K, Ms), QK = K ).
ccl_cls_find(Tab, E, L, QK) :- ( E \== none, atomic_list_concat([E|L], '::', Q1), ccl_cls_has(Tab, Q1) -> QK = Q1
    ; ccl_ns_path_now(P), findall(X, append(X, _, P), Xs0), reverse(Xs0, Xs), member(Pre, Xs), append([''|Pre], L, L1), atomic_list_concat(L1, '::', Q1), ccl_cls_has(Tab, Q1) -> QK = Q1 ).
ccl_cls_has(Tab, K) :- nb_current(Tab, L), memberchk(K-_, L), !.
ccl_ns_path_now(P) :- ( catch(b_getval('$ccl_ns_path', P0), _, fail), is_list(P0) -> P = P0 ; P = [] ).
%% the class's key where its body opens: the enclosing class's key and its name, or the namespaces' path and its name
ccl_cls_key_enc(E) :- ( nb_current('$ccl_cls_keys', [T|_]), T \== none -> E = T ; E = none ).
ccl_cls_key_now(E, K, QK) :- ( E \== none -> atomic_list_concat([E, K], '::', QK) ; ccl_ns_path_now(P), append([''|P], [K], L), atomic_list_concat(L, '::', QK) ).
ccl_cls_key_top(QK) :- ( nb_current('$ccl_cls_keys', [_|B]) -> nb_setval('$ccl_cls_keys', [QK|B]) ; nb_setval('$ccl_cls_keys', [QK]) ).
%% a class named as written, its segments' names: `S', `S<int>', `b::S', a list of segments
ccl_cls_path_of(L0, L) :- is_list(L0), !, findall(A, ( member(X, L0), ccl_class_base(X, A), atom(A) ), L), L \== [].
ccl_cls_path_of(scoped(P, Last), L) :- is_list(P), !, append(P, [Last], L0), ccl_cls_path_of(L0, L).
ccl_cls_path_of(X, [K]) :- ccl_class_base(X, K), atom(K).
%% A BASE THAT DEPENDS ON A TEMPLATE'S PARAMETER BRINGS NO NAMES ([temp.dep.general]/4; 1.6.74): an unqualified name in a class
%% template is not looked up in such a base, so `print("{}", 5)' in `D : B<T>' is the global macro's where `B' declares a `print' --
%% it was the program's name, and the call of no declaration `use of undeclared identifier 'print''
ccl_dep_base(Q) :- nb_current('$ccl_tpnames', Fs), Fs \== [], ccl_sub_atom_term(Q, A), member(Ns, Fs), memberchk(A, Ns), !.
ccl_sub_atom_term(T, T) :- atom(T).
ccl_sub_atom_term(T, A) :- compound(T), T =.. [_|As], member(X, As), ccl_sub_atom_term(X, A).
%% two classes of one bare name -- in two namespaces, or nested in two classes -- give it the names of both
ccl_cls_record(K, QK, Ns) :- ( nb_current('$ccl_cls_names', L0) -> true ; L0 = [] ),
    ( select(K-Old, L0, L1) -> append(Ns, Old, A) ; L1 = L0, A = Ns ), sort(A, Ns1), ( select(QK-_, L1, L2) -> true ; L2 = L1 ), sort(Ns, NsQ),
    nb_setval('$ccl_cls_names', [QK-NsQ, K-Ns1|L2]).
ccl_cls_push(Ns, old(F0, TF0)) :- ( nb_current('$ccl_cls_frame', f(F0)) -> true ; F0 = [] ), append(Ns, F0, F), nb_setval('$ccl_cls_frame', f(F)),
    ( nb_current('$ccl_cls_types', TF0) -> true ; TF0 = none ), ( nb_current('$ccl_cls_body', B0) -> true ; B0 = [] ), nb_setval('$ccl_cls_body', [none|B0]),
    ( nb_current('$ccl_cls_keys', K0) -> true ; K0 = [] ), nb_setval('$ccl_cls_keys', [none|K0]).
ccl_cls_leave(keep) :- !.
ccl_cls_leave(old(F0, TF0)) :- nb_setval('$ccl_cls_frame', f(F0)), ccl_cls_types_keep, nb_setval('$ccl_cls_types', TF0), ( nb_current('$ccl_cls_body', [_|B]) -> nb_setval('$ccl_cls_body', B) ; true ),
    ( nb_current('$ccl_cls_keys', [_|Ks]) -> nb_setval('$ccl_cls_keys', Ks) ; true ).
%% THE TYPES OF A CLASS'S DATA MEMBERS, FOR THE FORMAT MACROS (1.6.73; [class.mem]/6, [expr.prim.id.general]/3): the types of the
%% members read so far, its bases' among them, stand in a frame of their own while the class's body is read
%% ('$ccl_cls_types', f(K, Ts)), and are kept by the class's bare name at its end ('$ccl_cls_typed') for a member defined
%% out of it; `println("{} {}", n, d)' in a member's body, and `this->n', was `macro: cannot_format(id(n))' -- the macro
%% asks its argument's type, which no scope of the reader's holds (ccl_cls_member_type/2, under the macro's flag alone)
ccl_cls_types_open(E, K, Bs) :- findall(T, ( member(base(_, Q), Bs), ccl_cls_path_of(Q, L), ccl_cls_typed_path(E, L, BT), member(T, BT) ), Ts), nb_setval('$ccl_cls_types', f(K, Ts)).
ccl_cls_typed_path(E, L, Ts) :- ( ccl_cls_find('$ccl_cls_typed', E, L, QK) -> ccl_cls_typed_of(QK, Ts) ; last(L, K), ccl_cls_typed_of(K, Ts0) -> Ts = Ts0 ; last(L, A), ccl_cls_alias_key(A, 0, K), ccl_cls_typed_of(K, Ts) ).   % by the qualified name first (1.6.74), a typedef's class last (1.6.157)
ccl_cls_typed_of(K, Ts) :- atom(K), nb_current('$ccl_cls_typed', L), memberchk(K-Ts, L), !.
ccl_cls_types_keep :- ( nb_current('$ccl_cls_types', f(K, Ts)), atom(K), K \== anon -> ( nb_current('$ccl_cls_typed', L0) -> true ; L0 = [] ), ( select(K-_, L0, L1) -> true ; L1 = L0 ),
    ( atomic_list_concat(Parts, '::', K), last(Parts, B), B \== K, B \== '' -> ( select(B-_, L1, L2) -> true ; L2 = L1 ), nb_setval('$ccl_cls_typed', [K-Ts, B-Ts|L2]) ; nb_setval('$ccl_cls_typed', [K-Ts|L1]) ) ; true ).   % by its bare name too (1.6.74)
ccl_cls_note_types(M) :- ( nb_current('$ccl_cls_types', f(K, Ts0)) -> findall(N-T, ( member(member(T, N, _), M), atom(N) ), New), append(New, Ts0, Ts), nb_setval('$ccl_cls_types', f(K, Ts)) ; true ).
ccl_cls_member_type(N, T) :- nb_current('$ccl_fmt_cls', yes), nb_current('$ccl_cls_types', f(_, Ts)), memberchk(N-T, Ts), !.
ccl_cls_member_type(N, T) :- nb_current('$ccl_fmt_cls', yes), atom(N), \+ nb_current('$ccl_cls_late', yes), nb_current('$ccl_cls_body', [R|_]), R \== none,   % ... AND ONE DECLARED FURTHER DOWN (1.6.74)
    nb_setval('$ccl_cls_late', yes), ( catch(ccl_cls_late_type(R, N, T0), _, fail) -> nb_setval('$ccl_cls_late', no), T = T0 ; nb_setval('$ccl_cls_late', no), fail ).
%% A DATA MEMBER DECLARED FURTHER DOWN THE CLASS THAN THE BODY THAT FORMATS IT ([class.mem]/6: a member function's body is a
%% complete-class context; 1.6.74): `void show() { println("{}", n); } int n = 3;' was `macro: cannot_format(id(n))'. The class's
%% body tokens stand in a frame while it is read ('$ccl_cls_body', ccl_cls_body_top/1), and where the frame of the types read so
%% far has no entry for the name, the member's own declaration is cut out of them -- from the boundary before it, a `;', a body's
%% `}' or an access label, to its `;' -- and read alone for its type
ccl_cls_body_top(R) :- ( nb_current('$ccl_cls_body', [_|B]) -> nb_setval('$ccl_cls_body', [R|B]) ; nb_setval('$ccl_cls_body', [R]) ).
ccl_cls_late_type(R, N, T) :- ccl_cls_decl_of(R, N, 1, 0, [], Decl), Decl \== [],
    findall(T1, ( phrase(ccl_member_decl(genv, Ms), Decl, _), member(member(T1, N, _), Ms) ), [T|_]).
%% the tokens of the member-declaration that declares N: Cur holds the declaration read so far, reversed
ccl_cls_decl_of([], _, _, _, _, []) :- !.
ccl_cls_decl_of([tok(p, '}', _)|_], _, 1, _, _, []) :- !.
ccl_cls_decl_of([tok(id, N, L), tok(p, Q, LQ)|Ts], N, 1, 0, Cur, Decl) :- memberchk(Q, [';', '=', '{', '[', ',', ':']), !, ccl_cls_decl_end([tok(p, Q, LQ)|Ts], 1, 0, End), reverse([tok(id, N, L)|Cur], Head), append(Head, End, Decl).
ccl_cls_decl_of([tok(p, ';', _)|Ts], N, 1, 0, _, Decl) :- !, ccl_cls_decl_of(Ts, N, 1, 0, [], Decl).
ccl_cls_decl_of([tok(kw, A, _), tok(p, ':', _)|Ts], N, 1, 0, _, Decl) :- memberchk(A, [public, private, protected]), !, ccl_cls_decl_of(Ts, N, 1, 0, [], Decl).
ccl_cls_decl_of([tok(p, '{', L)|Ts], N, D, P, Cur, Decl) :- !, D1 is D + 1, ccl_cls_decl_of(Ts, N, D1, P, [tok(p, '{', L)|Cur], Decl).
ccl_cls_decl_of([tok(p, '}', L)|Ts], N, D, P, Cur, Decl) :- !, D1 is D - 1, ( D1 =:= 1, P =:= 0 -> Cur1 = [] ; Cur1 = [tok(p, '}', L)|Cur] ), ccl_cls_decl_of(Ts, N, D1, P, Cur1, Decl).
ccl_cls_decl_of([tok(p, '(', L)|Ts], N, D, P, Cur, Decl) :- !, P1 is P + 1, ccl_cls_decl_of(Ts, N, D, P1, [tok(p, '(', L)|Cur], Decl).
ccl_cls_decl_of([tok(p, ')', L)|Ts], N, D, P, Cur, Decl) :- !, P1 is max(0, P - 1), ccl_cls_decl_of(Ts, N, D, P1, [tok(p, ')', L)|Cur], Decl).
ccl_cls_decl_of([X|Ts], N, D, P, Cur, Decl) :- ccl_cls_decl_of(Ts, N, D, P, [X|Cur], Decl).
%% ... to its `;' at the class's depth, the `;' with it
ccl_cls_decl_end([], _, _, []).
ccl_cls_decl_end([tok(p, ';', L)|_], 1, 0, [tok(p, ';', L)]) :- !.
ccl_cls_decl_end([tok(p, Q, L)|Ts], D, P, [tok(p, Q, L)|Es]) :- memberchk(Q, ['{', '(', '[']), !, ( Q == '{' -> D1 is D + 1, P1 = P ; D1 = D, P1 is P + 1 ), ccl_cls_decl_end(Ts, D1, P1, Es).
ccl_cls_decl_end([tok(p, Q, L)|Ts], D, P, [tok(p, Q, L)|Es]) :- memberchk(Q, ['}', ')', ']']), !, ( Q == '}' -> D1 is D - 1, P1 = P ; D1 = D, P1 is max(0, P - 1) ), ( D1 < 1 -> Es = [] ; ccl_cls_decl_end(Ts, D1, P1, Es) ).
ccl_cls_decl_end([X|Ts], D, P, [X|Es]) :- ccl_cls_decl_end(Ts, D, P, Es).
%% a member defined out of its class, `void Box::show() const { ... }', `Box::Box() : ... { ... }' and `Box::~Box()': its
%% class's names, by the class's bare name, stand in the frame while its body is read
ccl_cls_enter(C, O) :- ccl_lang(cpp), ccl_prog_text, ccl_cls_key_enc(E), ccl_cls_path_of(C, L), ccl_cls_known_path(E, L, Ns, K), !, ccl_cls_push(Ns, O), ccl_cls_key_top(K), ( ccl_cls_typed_of(K, Ts) -> true ; Ts = [] ), nb_setval('$ccl_cls_types', f(K, Ts)).
ccl_cls_enter(_, keep).
ccl_cls_enter_fn(scoped(Path, _), O) :- Path = [_|_], !, ccl_cls_enter(Path, O).   % the class by its path as written (1.6.74)
ccl_cls_enter_fn(_, keep).
ccl_make_class(K, N, Bs, Ms0, A, T) :- ccl_align_members(A, Ms0, Ms), ccl_make_class(K, N, Bs, Ms, T).
ccl_make_class(union, N, _, Ms0, union(N, Ms)) :- !, ( ccl_lang(cpp), \+ nb_current('$ccl_lib_unit', yes), ccl_union_anons(Ms0, 0, Ms1) -> Ms = Ms1 ; Ms = Ms0 ).
ccl_make_class(K, N, Bs, Ms, class(K, N, Bs, Ms)) :- ccl_lang(cpp), ( K == class ; Bs \== [] ; member(M, Ms), M \= member(_, _, _) ), !.
ccl_make_class(K, N, _, Ms, T) :- T =.. [K, N, Ms].
%% C++: AN ANONYMOUS STRUCT OR UNION IN A UNION OF DATA MEMBERS IS ONE MEMBER, AS C'S READER MAKES IT (1.6.193; [class.union.anon]): `union U { int i;
%% struct { unsigned a : 3, b : 5; }; } u;' kept a nested type, which holds no member, and `u.a' was `no_member(a, ...)'. The
%% program's alone; a union with a member of another kind stays C++'s
ccl_union_anons([], _, []).
ccl_union_anons([M|Ms], K, [M|Ns]) :- M = member(_, _, _), !, ccl_union_anons(Ms, K, Ns).
ccl_union_anons([nested(base(Q, [C]))|Ms], K, [member(base(Q, [S]), A, none)|Ns]) :- compound(C),
    ( C = class(struct, anon, [], Cs), F = struct ; C = struct(anon, Cs), F = struct ; C = union(anon, Cs), F = union ), is_list(Cs), !,
    ccl_union_anons(Cs, 0, Es), S =.. [F, anon, Es], K1 is K + 1, atom_concat('$anon', K1, A), ccl_union_anons(Ms, K1, Ns).
ccl_members(Env, Ms) --> { ( nb_current('$ccl_fam', O) -> true ; O = none ), b_setval('$ccl_fam', none), ( nb_current('$ccl_cr_ms', CO) -> true ; CO = [] ), b_setval('$ccl_cr_ms', []) }, ccl_members_(Env, [], Ms), { b_setval('$ccl_fam', O), b_setval('$ccl_cr_ms', CO) }.   % a record's members, the names of its data members seen so far beside them (1.6.85, ccl_member_dups/4); the record's flexible array member that waits for a member after it (1.6.90, ccl_member_faults/2), a nested record's apart
ccl_members_(Env, Sn, Ms) --> [tok(pp, T, _)], { \+ ccl_include_spec(T, _) }, !, ccl_members_(Env, Sn, Ms).          % a #define inside a struct body (clang -E -dD keeps them); an #include there is its file's text, which a raw read does not hold (0.310): the read stops, and the preprocessed read takes the text in place
ccl_members_(Env, Sn, Ms) --> ccl_member_nothing, !, ccl_members_(Env, Sn, Ms).   % `typedef int;' and `const;', which declare nothing (1.6.196)
ccl_members_(Env, Sn, Ms) --> ccl_p(';'), !, ccl_members_(Env, Sn, Ms).   % a lone `;' is an empty-declaration, a member-declaration ([class.mem]/1; GNU's extra `;' in a C struct): libc++'s <mdspan> writes `extent(rank_type __r) const noexcept { ... };', and the read of <mdspan> stopped there, a partial read (0.201)
ccl_members_(Env, Sn, Ms) --> { nb_setval('$ccl_nua', no), ccl_layout_clear }, ccl_line(L0), ccl_lex_point(R0), { ccl_stmt_line_now(O), b_setval('$ccl_stmt_line', L0), ccl_notes_mark(NM0) }, ccl_comma_here(SM0), ccl_member_decl(Env, M), { ccl_cdep_filter(SM0, NM0) }, ccl_lex_point(R1), { b_setval('$ccl_stmt_line', O) }, !, { ccl_cls_note_types(M), ccl_member_drops(M), ccl_member_faults(M, s(L0, R0, R1)), ccl_member_dups(M, s(L0, R0, R1), Sn, Sn1), ( ccl_lang(cpp) -> ccl_cr_member(M, s(L0, R0, R1)) ; true ), ccl_mf_mended(M, M1) }, ccl_members_(Env, Sn1, Ms1), { append(M1, Ms1, Ms) }.   % the layout note too (0.205, ccl_lead_layout/3); the nua mark is cleared ONCE PER MEMBER, here and not in the declarator clause: `ccl_member_decl' drops an attribute before a member and RECURSES, so a reset inside it wiped the very flag that attribute had set
ccl_members_(_, _, []) --> [].
%% A DATA MEMBER DECLARED TWICE (1.6.85; C17 6.7.2.1/2 by 6.2.1, [class.mem]/5): `struct S { int a; int a; };' was taken, one
%% member hiding the other; clang's `duplicate member 'a'' at the second's name's line (1.6.88: it was the declaration's
%% first line), in C and in C++. AND A MEMBER OF AN ANONYMOUS STRUCT OR UNION THAT REDECLARES ONE OF THE RECORD'S (1.6.88;
%% C17 6.7.2.1/13: an anonymous member's members are the record's): `struct S { int a; union { int a; }; };', at any depth
%% of anonymous members, was taken; clang's `member of anonymous union redeclares 'a'' (the innermost's key) at its line
%% A MEMBER DECLARATION OF SPECIFIERS ALONE THAT NO TYPE BEGINS OR THAT NAMES NOTHING ([dcl.pre]/5, C17 6.7.2.1/2; 1.6.196): `typedef int;',
%% `const;' -- clang's `typedef requires a name' and `declaration does not declare anything', warnings that the driver says from the
%% tokens (dr_anon_records/2) --; the read stopped there
ccl_member_nothing([tok(kw, W, _)|S0], S) :- memberchk(W, [typedef, const, volatile]), ccl_member_nothing_(S0, S).
ccl_member_nothing_([tok(p, ';', _)|S], S) :- !.
ccl_member_nothing_([tok(kw, W, _)|S0], S) :- memberchk(W, [const, volatile, int, char, short, long, float, double, signed, unsigned, bool, '_Bool', void, wchar_t]), ccl_member_nothing_(S0, S).
%% the file read is the one compiled, not a header of it
ccl_main_file :- ccl_here(F, _), atom(F), catch(pp_seg_top(T), _, fail), T \== none, catch(absolute_file_name(F, A), _, fail), A == T, !.
ccl_member_dups([], _, Sn, Sn).
ccl_member_dups([M|Ms], Sp, Sn0, Sn) :- ccl_member_anon(M, K, As), !, ccl_member_anon_dups(As, K, Sp, Sn0, Sn1), ccl_member_dups(Ms, Sp, Sn1, Sn).
ccl_member_dups([member(_, N, _)|Ms], Sp, Sn0, Sn) :- atom(N), \+ memberchk(N, [anon, none, '', '$vptr', '$base']), !,
    ( memberchk(N, Sn0) -> ccl_member_line(Sp, N, L), ccl_here(F, _), ccl_refuse_on(F, L, ['duplicate member \'', N, '\''], prev(member, N, L)), ccl_member_dups(Ms, Sp, Sn0, Sn) ; ccl_member_dups(Ms, Sp, [N|Sn0], Sn) ).
ccl_member_dups([_|Ms], Sp, Sn0, Sn) :- ccl_member_dups(Ms, Sp, Sn0, Sn).
%% ... an anonymous member: C's, named `$anon<k>', and C++'s nested one
ccl_member_anon(member(base(_, [S]), A, none), K, As) :- atom(A), sub_atom(A, 0, _, _, '$anon'), !, ccl_member_anon_body(S, K, As).
ccl_member_anon(nested(base(_, [S])), K, As) :- ccl_member_anon_body(S, K, As).
ccl_member_anon_body(S, K, As) :- compound(S), S =.. [K, anon, As], memberchk(K, [struct, union]), is_list(As), !.
ccl_member_anon_dups([], _, _, Sn, Sn).
ccl_member_anon_dups([M|Ms], K, Sp, Sn0, Sn) :- ccl_member_anon(M, K1, As), !, ccl_member_anon_dups(As, K1, Sp, Sn0, Sn1), ccl_member_anon_dups(Ms, K, Sp, Sn1, Sn).
ccl_member_anon_dups([member(_, N, _)|Ms], K, Sp, Sn0, Sn) :- atom(N), \+ memberchk(N, [anon, none, '', '$vptr', '$base']), !,
    ( memberchk(N, Sn0) -> ccl_member_line(Sp, N, L), ccl_here(F, _), ccl_refuse_on(F, L, ['member of anonymous ', K, ' redeclares \'', N, '\''], prev(member, N, L)), ccl_member_anon_dups(Ms, K, Sp, Sn0, Sn) ; ccl_member_anon_dups(Ms, K, Sp, [N|Sn0], Sn) ).
ccl_member_anon_dups([_|Ms], K, Sp, Sn0, Sn) :- ccl_member_anon_dups(Ms, K, Sp, Sn0, Sn).
%% C++'S NAMES DECLARED TWICE IN A FILE, A NAMESPACE AND A BLOCK (1.6.196; [basic.scope.scope]/3, [dcl.typedef]/6, [basic.def.odr]/1, [namespace.def], [temp.local]/6): an enumerator again, a typedef or an
%% alias of another type, a type of a typedef's name, a class template and a function template of one head defined twice, a template's parameter named twice, a namespace of an object's name and an object
%% of a namespace's; and in a block a type's definition again, `typedef int a;' over a local `a'. Each was taken; two objects, functions and classes of a file are the desugaring's to tell (1.6.24). The
%% walk is the program's items in their order, its headers' in their places; the table '$ccl_crs' holds each name's e(Path, Kind, Line, File), the newest first
ccl_cr_items([], _, _).
ccl_cr_items([I|Is], P, F) :- ( ccl_cr_item(I, P, F) -> true ; true ), ccl_cr_items(Is, P, F).
ccl_cr_item(include(_, _, file(F1, raw, unit(Js))), P, _) :- !, ccl_cr_items(Js, P, F1).
ccl_cr_item('$splice'(Js), P, F) :- !, ccl_cr_items(Js, P, F).
ccl_cr_item(extern_c(_, Js), P, F) :- !, ccl_cr_items(Js, P, F).
ccl_cr_item(namespace(L, N0, Js), P, F) :- !, ( N0 = inline(N) -> true ; N = N0 ), ( atom(N), N \== anon -> ccl_cr_name(N, ns, P, L, F), P1 = [N|P] ; P1 = ['$anon'|P] ), ccl_cr_items(Js, P1, F).
ccl_cr_item(function(L, _, _, N, _, _, B), P, F) :- !, ( atom(N) -> ccl_cr_name(N, obj, P, L, F) ; true ), ccl_cr_blocks(B, F).
ccl_cr_item(template(L, TPs, I), P, F) :- !, ccl_cr_tparams(TPs, L, F), ( TPs \== [], ccl_cr_tdef(I, TPs, N, K) -> ccl_cr_name(N, K, P, L, F) ; true ), ( I = function(_, _, _, _, _, _, B) -> ccl_cr_blocks(B, F) ; I = declare(_, base(_, Ss)) -> ccl_cr_bodies(Ss, F) ; true ).
ccl_cr_item(I, P, F) :- ccl_cr_decl(I, L, Es), forall(member(N-K, Es), ccl_cr_name(N, K, P, L, F)), ( ( I = declare(_, base(_, Ss)) ; I = declaration(_, _, base(_, Ss), _) ) -> ccl_cr_bodies(Ss, F) ; true ).
%% the blocks of a class's members' bodies, its nested classes' too
ccl_cr_bodies([], _).
ccl_cr_bodies([S|Ss], F) :- ( compound(S), ( S = class(_, _, _, Ms) ; S = struct(_, Ms) ; S = union(_, Ms) ), is_list(Ms) -> forall(( member(M, Ms), ( M = template(_, _, M1) -> true ; M1 = M ) ), ccl_cr_body(M1, F)) ; true ), ccl_cr_bodies(Ss, F).
ccl_cr_body(M, F) :- ( M = method(_, _, _, _, _, _, B) ; M = ctor(_, _, _, _, B) ; M = dtor(_, _, B) ), !, ccl_cr_blocks(B, F).
ccl_cr_body(nested(base(_, Ss)), F) :- !, ccl_cr_bodies(Ss, F).
ccl_cr_body(_, _).
%% what a declaration of a file's, a namespace's or a block's names, for the walk
ccl_cr_decl(declare(L, base(_, Ss)), L, Es) :- findall(N-K, ( member(S, Ss), ccl_cr_spec(S, N, K) ), Es).
ccl_cr_decl(typedef(L, Vs), L, Es) :- findall(E, ( Vs = [var(_, base(_, Ss), _)|_], member(S, Ss), ccl_cr_spec(S, N, K), E = N-K ; member(var(N, T, _), Vs), atom(N), E = N-td(T) ), Es).
ccl_cr_decl(declaration(L, _, base(_, Ss), Vs), L, Es) :- findall(E, ( member(S, Ss), ccl_cr_spec(S, N, K), E = N-K ; member(var(N, _, _), Vs), atom(N), E = N-obj ), Es).
ccl_cr_tdef(declare(_, base(_, [S])), _, N, ttag) :- ccl_cr_spec(S, N, tag).
ccl_cr_tdef(function(_, S, R, N, Ps, V, B), TPs, N, tfn(Ts, S, R, Ps1, V)) :- atom(N), compound(B), ccl_cr_tkinds(TPs, Ts), findall(T, ( member(X, Ps), ( X = param(T, _) ; X = param(T, _, _) ) ), Ps1).
ccl_cr_tparams(TPs, L, F) :- findall(N, ( member(tparam(_, N, _), TPs), atom(N), N \== anon ), Ns), ( append(_, [N|R], Ns), memberchk(N, R) -> ccl_refuse_noted_on(F, L, ['declaration of \'', N, '\' shadows template parameter'], [n(F, L, ['template parameter is declared here'])]) ; true ).
ccl_cr_name(N, K, P, L, F) :- ( ccl_nm_get('$ccl_crs', N, Es) -> true ; Es = [] ), ( member(e(P0, K0, L0, F0), Es), P0 == P, ccl_cr_again(K0, K, N, W, Nt) -> ccl_cr_line(F, L, N, L1), ccl_refuse_noted_on(F, L1, W, [n(F0, L0, Nt)]) ; ccl_nm_put('$ccl_crs', N, [e(P, K, L, F)|Es]) ).
ccl_cr_line(_, L, _, L).
ccl_cr_again(K0, K, N, W, Nt) :- memberchk(K, [td(_), enr]), memberchk(K0, [td(_), enr]), !, functor(K0, X, _), functor(K, X, _), ( K = td(T), K0 = td(T0) -> \+ ccl_cr_same_type(T0, T), ccl_cr_td_words(N, T0, T, W), Nt = ['previous definition is here'] ; ccl_cr_fault(K0, K, N, W, Nt) ).
ccl_cr_again(td(_), tag, N, W, Nt) :- !, ccl_cr_fault(td(x), tag, N, W, Nt).
ccl_cr_again(ttag, ttag, N, ['redefinition of \'', N, '\''], ['previous definition is here']) :- !.
ccl_cr_again(tfn(A, B, C, D, E), tfn(A, B, C, D, E), N, ['redefinition of \'', N, '\''], ['previous definition is here']) :- !.
ccl_cr_again(K0, K, N, ['redefinition of \'', N, '\' as different kind of symbol'], ['previous definition is here']) :- ( K0 == ns, memberchk(K, [obj, td(_), tag]) ; K == ns, memberchk(K0, [obj, td(_), tag]) ), !.
%% a typedef may be given again with its type; two types that the walk cannot compare are one
ccl_cr_same_type(T0, T) :- ( T0 == T -> true ; ccl_ool_plain(T0), ccl_ool_plain(T) -> \+ ccl_ool_diff(T0, T) ; true ).
%% a function's blocks, each a scope of its own; an expression's -- a lambda's body -- are not walked
ccl_cr_blocks(T, F) :- ( compound(T), functor(T, K, _), \+ memberchk(K, [expr, declaration, typedef, declare, return, call]) -> ( T = block(Is), is_list(Is) -> ccl_cr_block(Is, [], F), ccl_cr_blocks_l(Is, F) ; T =.. [_|As], ccl_cr_blocks_l(As, F) ) ; true ).
ccl_cr_blocks_l([], _).
ccl_cr_blocks_l([A|As], F) :- ( is_list(A) -> ccl_cr_blocks_l(A, F) ; ccl_cr_blocks(A, F) ), ccl_cr_blocks_l(As, F).
ccl_cr_block([], _, _).
ccl_cr_block([I|Is], Es0, F) :- ( nonvar(I), ccl_cr_decl(I, L, Ns) -> ccl_cr_block_names(Ns, L, F, Es0, Es) ; Es = Es0 ), ccl_cr_block(Is, Es, F).
ccl_cr_block_names([], _, _, Es, Es).
ccl_cr_block_names([N-K|Ns], L, F, Es0, Es) :- ( member(e(N, K0, L0), Es0), ccl_cr_block_again(K0, K, N, W, Nt) -> ccl_refuse_noted_on(F, L, W, [n(F, L0, Nt)]), Es1 = Es0 ; Es1 = [e(N, K, L)|Es0] ), ccl_cr_block_names(Ns, L, F, Es1, Es).
ccl_cr_block_again(tag, tag, N, W, Nt) :- !, ccl_cr_fault(tag, tag, N, W, Nt).
ccl_cr_block_again(K0, K, N, ['redefinition of \'', N, '\' as different kind of symbol'], ['previous definition is here']) :- ( K0 == obj, K = td(_) ; K0 = td(_), K == obj ), !.
ccl_cr_block_again(K0, K, N, W, Nt) :- ccl_cr_again(K0, K, N, W, Nt).
%% C++'S MEMBERS DECLARED TWICE (1.6.196; [class.mem.general]/5, [over.load], [dcl.typedef]/6; clang's Sema::MergeFunctionDecl): a member function of the same parameters and qualifiers is `class
%% member cannot be redeclared', of another result `functions that differ only in their return type cannot be overloaded', a static one beside one that is not `static and non-static member functions
%% with the same parameter types cannot be overloaded', a constructor's, a destructor's and a conversion function's words of their own; a member of a function's name `duplicate member 'a'', a function of
%% a member's `redefinition of 'a' as different kind of symbol'; a member's type again `redefinition of 'T'', another type `typedef redefinition with different types'; a nested class, an enumeration and
%% an enumerator again. Each was taken. The record's members so far are '$ccl_cr_ms', m(Name, Kind, Line) each; parameters that the read cannot compare are two
ccl_cr_member(M, _) :- ( nb_current('$ccl_lib_unit', yes) ; \+ is_list(M) ), !.
ccl_cr_member(M, Sp) :- ccl_cr_member_(M, Sp).
ccl_cr_member_([], _).
ccl_cr_member_([X|Xs], Sp) :- findall(m(N, K, L), ( ccl_cr_entry(X, N, K), ( N = '$ctor' -> Sp = s(L, _, _) ; N = '$dtor' -> Sp = s(L, _, _) ; atom(N) -> ccl_member_line(Sp, N, L) ; Sp = s(L, _, _) ) ), Es), ccl_cr_entries(Es), ccl_cr_member_(Xs, Sp).
ccl_cr_entries([]).
ccl_cr_entries([m(N, K, L)|Es]) :- nb_current('$ccl_cr_ms', Ms), ( member(m(N, K0, L0), Ms), ccl_cr_fault(K0, K, N, W, Nt) -> ccl_here(F, _), ccl_refuse_noted_on(F, L, W, [n(F, L0, Nt)]) ; b_setval('$ccl_cr_ms', [m(N, K, L)|Ms]) ), ccl_cr_entries(Es).
ccl_cr_entry(typedef(_, Vs), N, td(T)) :- member(var(N, T, _), Vs), atom(N).
ccl_cr_entry(member(_, N, _), N, data) :- atom(N), \+ memberchk(N, [anon, none, '', '$vptr', '$base']), \+ sub_atom(N, 0, _, _, '$').
ccl_cr_entry(method(_, Qs, R, N, Ps, V, B), N, fn(none, Qs, R, Ps, V, D)) :- ccl_cr_defined(B, D).
ccl_cr_entry(template(_, TPs, method(_, Qs, R, N, Ps, V, B)), N, fn(TPs, Qs, R, Ps, V, D)) :- ccl_cr_defined(B, D).
ccl_cr_entry(ctor(_, Qs, Ps, _, B), '$ctor', fn(none, Qs, none, Ps, false, D)) :- ccl_cr_defined(B, D).
ccl_cr_entry(dtor(_, _, B), '$dtor', fn(none, [], none, [], false, D)) :- ccl_cr_defined(B, D).
ccl_cr_entry(nested(base(_, Ss)), N, K) :- member(S, Ss), ccl_cr_spec(S, N, K).
%% a type's definition and, of an enumeration that is not scoped, its enumerators
ccl_cr_spec(S, N, tag) :- compound(S), ( S = struct(N, Ms) ; S = union(N, Ms) ; S = class(_, N, _, Ms) ; S = enum(N, Ms) ; S = enum_class(N, Ms) ), atom(N), N \== anon, is_list(Ms), Ms \= [enum_base(_)].
ccl_cr_spec(enum(_, Es), N, enr) :- is_list(Es), member(enumerator(N, _), Es).
ccl_cr_defined(B, D) :- ( compound(B) -> D = definition ; D = declaration ).
%% what clang says of a name declared again in its scope: the kind that stands, the new one, the words and the note's
ccl_cr_fault(td(T0), td(T), N, W, ['previous definition is here']) :- ( ccl_ool_plain(T0), ccl_ool_plain(T) -> ( ccl_ool_diff(T0, T) -> ccl_cr_td_words(N, T0, T, W) ; W = ['redefinition of \'', N, '\''] ) ; T0 == T -> W = ['redefinition of \'', N, '\''] ; fail ), !.
ccl_cr_fault(td(_), tag, N, ['definition of type \'', N, '\' conflicts with typedef of the same name'], ['\'', N, '\' declared here']) :- !.
ccl_cr_fault(tag, tag, N, ['redefinition of \'', N, '\''], ['previous definition is here']) :- !.
ccl_cr_fault(enr, enr, N, ['redefinition of enumerator \'', N, '\''], ['previous definition is here']) :- !.
ccl_cr_fault(data, enr, N, ['redefinition of \'', N, '\''], ['previous definition is here']) :- !.
ccl_cr_fault(data, fn(_, _, _, _, _, _), N, ['redefinition of \'', N, '\' as different kind of symbol'], ['previous definition is here']) :- !.
ccl_cr_fault(K0, data, N, ['duplicate member \'', N, '\''], ['previous declaration is here']) :- K0 \== data, K0 \== tag, !.
ccl_cr_fault(fn(TP0, Qs0, R0, Ps0, V0, D0), fn(TP, Qs, R, Ps, V, _), N, W, ['previous ', D0, ' is here']) :- ccl_cr_tkinds(TP0, K0), ccl_cr_tkinds(TP, K1), K0 == K1, ccl_cr_dots(V0, Y0), ccl_cr_dots(V, Y), Y0 == Y,
    ccl_cr_quals(Qs0, C0), ccl_cr_quals(Qs, C), C0 == C, ccl_ool_same_params(Ps0, Ps), !, ccl_cr_fn_words(N, Qs0, Qs, R0, R, W).
ccl_cr_fn_words('$ctor', _, _, _, _, ['constructor cannot be redeclared']) :- !.
ccl_cr_fn_words('$dtor', _, _, _, _, ['destructor cannot be redeclared']) :- !.
ccl_cr_fn_words(operator(conv(_)), _, _, _, _, ['conversion function cannot be redeclared']) :- !.
ccl_cr_fn_words(_, Qs0, Qs, _, _, ['static and non-static member functions with the same parameter types cannot be overloaded']) :- ( memberchk(static, Qs0) -> \+ memberchk(static, Qs) ; memberchk(static, Qs) ), !.
ccl_cr_fn_words(_, _, _, R0, R, W) :- ( R0 == R -> true ; ccl_ool_plain(R0), ccl_ool_plain(R), \+ ccl_ool_diff(R0, R) ), !, W = ['class member cannot be redeclared'].
ccl_cr_fn_words(_, _, _, _, _, ['functions that differ only in their return type cannot be overloaded']).
ccl_cr_dots(V0, V) :- ( V0 = q(V1, _) -> V = V1 ; V = V0 ).
ccl_cr_tkinds(none, none) :- !.
ccl_cr_tkinds(TPs, Ks) :- findall(K-N, ( member(P, TPs), ( P = tparam(K, N, _) -> true ; K = P, N = x ) ), Ks).
%% the qualifiers that tell two overloads apart: const, volatile, the reference's and a constraint; not a function's other words
ccl_cr_quals(Qs, C) :- findall(Q, ( member(Q, Qs), \+ memberchk(Q, [static, virtual, inline, explicit, override, final, noexcept, constexpr, consteval, friend, extern, mutable]), \+ ( compound(Q), functor(Q, F, _), memberchk(F, [noexcept, nxif, nx, attr, gattr, deprecated, nodiscard]) ) ), C0), msort(C0, C).
ccl_cr_td_words(N, T0, T, W) :- ccl_here(F, _), ( catch(dr_file_tokens(F, Ts), _, fail), findall(x, ( append(_, [tok(K, using, _), tok(id, N, _)|_], Ts), memberchk(K, [kw, id]) ), [_|_]), \+ append(_, [tok(kw, typedef, _), _, tok(id, N, _)|_], Ts) -> A = 'type alias' ; A = typedef ),
    ccl_redef_words(T, B1), ccl_redef_words(T0, B0), W = [A, ' redefinition with different types (\'', B1, '\' vs \'', B0, '\')'].
%% ... the line of the member's name: its first token in the member's declaration, else the declaration's first line
ccl_member_line(s(L0, R0, R1), N, L) :- ccl_member_line_(R0, R1, N, L0, L).
ccl_member_line_(R, R1, _, L0, L0) :- ( R == R1 ; R == [] ), !.
ccl_member_line_([tok(id, N, L)|_], _, N, _, L) :- !.
ccl_member_line_([_|R], R1, N, L0, L) :- ccl_member_line_(R, R1, N, L0, L).
%% A MEMBER'S FAULTS AT ITS OWN LINE (1.6.90; C17 6.7.2.1/3, 6.7.6.2/1, [class.mem]/7, [dcl.array]/1, [dcl.stc]/10): each data
%% member of the program's record, where the reader reads it, in clang's words at its name's line (ccl_member_line/3): a member of
%% void, `field has incomplete type 'void''; an array of void, `array has incomplete element type 'void''; an array of a negative
%% constant size, `'n' declared as an array with a negative size'; C's member of a function type, `field 'f' declared as a
%% function'; C's member of a struct or union that no definition has completed there, its own record's among them, `field has
%% incomplete type 'struct I'' (an array of one, `array has incomplete element type'); C++'s array of references, `'r' declared
%% as array of references of type 'int &''; and C++'s `mutable' const member, `'mutable' and 'const' cannot be mixed', at the
%% declaration's line. The first three and the last were named at the record's first line (the check's ck_neg_arrays/1 and
%% ck_void_fault_item/3, the desugaring's cpp_member_spec_fault/6), the rest taken. A library header's read asks nothing
ccl_member_faults(M, Sp) :- \+ nb_current('$ccl_lib_unit', yes), is_list(M), member(member(Tx, Nx, _), M), atom(Nx), \+ ccl_mf_static(Tx), nb_current('$ccl_fam', fam(N0, A0, L0)), !, ccl_here(F, _),   % a flexible array member that a member follows (1.6.90)
    ccl_member_line(Sp, Nx, Lx), b_setval('$ccl_fam', none), ccl_refuse_noted_on(F, L0, ['flexible array member ''', N0, ''' with type ''', A0, ''' is not at the end of struct'], [n(F, Lx, ['next field declaration is here'])]), ccl_member_faults(M, Sp).   % ... with its note, the read going on (1.6.196)
ccl_member_faults(M, Sp) :- ccl_lang(cpp), \+ nb_current('$ccl_lib_unit', yes), is_list(M), member(member(T, N, Bf), M), atom(N), \+ sub_atom(N, 0, _, _, '$'), \+ memberchk(N, [anon, none, '']), Bf \== none, Bf \== no_unique_address, ccl_mf_wide(T, Bf, V, TW),
    ccl_member_line(Sp, N, L), atomic_list_concat(['width of bit-field ''', N, ''' (', V, ' bits) exceeds the width of its type; value will be truncated to ', TW, ' bits'], W), ccl_say_note(L, W, ' [-Wbitfield-width]', []), fail.   % C++ takes it, with clang++'s word (1.6.196)
ccl_member_faults(M, Sp) :- \+ nb_current('$ccl_lib_unit', yes), is_list(M), member(member(T, N, Bf), M), atom(N), \+ sub_atom(N, 0, _, _, '$'), \+ memberchk(N, [anon, none, '']), Bf \== none, Bf \== no_unique_address, ccl_mf_bits(T, N, Bf, W), !,   % a bit-field's width and type (1.6.90)
    ccl_member_line(Sp, N, L), ccl_here(F, _), ccl_refuse_on(F, L, W), ccl_rc_member(N).
ccl_member_faults(M, Sp) :- \+ nb_current('$ccl_lib_unit', yes), is_list(M), member(member(T, N, _), M), atom(N), \+ sub_atom(N, 0, _, _, '$'), \+ memberchk(N, [anon, none, '']), ccl_mf_fault(T, N, M, W), !,
    ( W = at_first(W1) -> Sp = s(L, _, _) ; ccl_member_line(Sp, N, L), W1 = W ), ccl_here(F, _), ( ccl_mf_inc_tag(T, K, Tg) -> ccl_refuse_on(F, L, W1, prev(incomplete(K), Tg, L)) ; ccl_refuse_on(F, L, W1) ), ccl_rc_member(N).
ccl_member_faults(M, Sp) :- ccl_lang(cpp), \+ nb_current('$ccl_lib_unit', yes), is_list(M), member(nested(base(_, [U])), M), ccl_anon_union_type(U, N), !,   % C++: A TYPE DECLARED IN AN ANONYMOUS UNION ([class.union.anon]/1; 1.6.129), clang++'s words at the type's name's line: `union { struct S { int a, b; } s; long l; };' built
    ccl_member_line(Sp, N, L), ccl_here(F, _), ccl_refuse_at(F, L, ['types cannot be declared in an anonymous union']).
ccl_member_faults(M, Sp) :- ccl_mf_fam_note(M, Sp), ccl_mlines_note(M, Sp).
%% a named record that a member of an anonymous union defines: a member's type's, an array's element's and a pointer's pointee's
%% among them, and a nested type's own definition
ccl_anon_union_type(U, N) :- nonvar(U), ( U = union(A, Ms) ; U = class(union, A, _, Ms) ), A == anon, is_list(Ms), member(X, Ms), ( X = member(T, _, _) ; X = nested(T) ), ccl_defines_tag(T, N), !.
ccl_defines_tag(base(_, [C]), N) :- !, nonvar(C), ( C = struct(N, Ms) ; C = union(N, Ms) ; C = class(_, N, _, Ms) ; C = enum(N, Ms) ), atom(N), N \== anon, is_list(Ms).
ccl_defines_tag(arr(_, T), N) :- !, ccl_defines_tag(T, N).
ccl_defines_tag(ptr(_, T), N) :- ccl_defines_tag(T, N).
%% ... and in C++ each data member's line, which the desugaring's checks of a member read (cpp_member_line/4): a member of an
%% abstract class and of a class not complete there are asked where the classes are known (1.6.90)
ccl_mlines_note(M, Sp) :- ccl_lang(cpp), \+ nb_current('$ccl_lib_unit', yes), is_list(M), !,
    forall(( member(member(T, N, _), M), atom(N), \+ sub_atom(N, 0, _, _, '$'), \+ memberchk(N, [anon, none, '']) ), ( ccl_member_line(Sp, N, L), ( nb_current('$ccl_mlines', L0) -> true ; L0 = [] ), nb_setval('$ccl_mlines', [m(N, T, L)|L0]) )).
ccl_mlines_note(_, _).
%% AN EMPTY MEM-INITIALIZER'S BRACES OR PARENTHESES (1.6.98): `c{}' and `c()' read as one form, `init(c, [])', and the note keeps
%% which it was, e(Name, Line, Kind), for the words of a reference member's (cpp_ref_member_lists/3)
ccl_einit_note(N, [], L, K) :- atom(N), integer(L), ccl_lang(cpp), \+ nb_current('$ccl_lib_unit', yes), !, ( nb_current('$ccl_einits', E0) -> true ; E0 = [] ), nb_setval('$ccl_einits', [e(N, L, K)|E0]).
ccl_einit_note(_, _, _, _).
%% ... C's flexible array member, which waits for a member after it in its record ('$ccl_fam': its name, its type's words and its line)
ccl_mf_fam_note(M, Sp) :- \+ nb_current('$ccl_lib_unit', yes), is_list(M), member(member(T, N, none), M), atom(N), compound(T), T = arr(none, E), \+ ccl_mf_static(E), !,
    ccl_member_line(Sp, N, L), ccl_mf_text(T, A), b_setval('$ccl_fam', fam(N, A, L)).
ccl_mf_fam_note(_, _).
%% ... A BIT-FIELD'S WIDTH AND TYPE (1.6.90; C17 6.7.2.1/4-/5, [class.bit]/1): an integer type, an enumeration's or a bool's; a width that
%% folds, not negative, not zero where it has a name, and in C no wider than its type ('1 bit' for a bool)
ccl_mf_bits(T, N, _, ['bit-field ''', N, ''' has non-integral type ''', A, '''']) :- \+ catch(ccl_is_integer(T), _, fail), catch(ccl_resolve_type(T, R), _, fail), ccl_mf_known(R), ccl_mf_record_text(T, N, A), !.
ccl_mf_bits(T, N, Bf, W) :- catch(ccl_const_eval(Bf, V), _, fail), integer(V),
    (   V < 0 -> W = ['bit-field ''', N, ''' has negative width (', V, ')']
    ;   V =:= 0 -> W = ['named bit-field ''', N, ''' has zero width']
    ;   ccl_lang(c), ( catch(ccl_is_bool_type(T), _, fail) -> TW = 1 ; catch(ccl_size_of(T, Sz), _, fail), TW is Sz * 8 ), V > TW,
        ccl_mf_plural(V, P1), ccl_mf_plural(TW, P2), W = ['width of bit-field ''', N, ''' (', V, ' ', P1, ') exceeds the width of its type (', TW, ' ', P2, ')'] ), !.
ccl_mf_wide(T, Bf, V, TW) :- catch(( ccl_is_integer(T), ccl_const_eval(Bf, V), integer(V), ccl_size_of(T, Sz), TW is Sz * 8 ), _, fail), V > TW.
%% ... a type that resolves to a form the read knows: a pointer, an array, a function, a floating or void base, a record by its tag; a
%% template's dependent name, which resolves to itself, is the instance's to ask
ccl_mf_known(R) :- compound(R), ( R = ptr(_, _) ; R = arr(_, _) ; R = fn(_, _, _) ; R = base(_, Ss), is_list(Ss), ( member(X, [float, double, void]), memberchk(X, Ss) ; Ss = [S], compound(S), S =.. [K, Tg|_], memberchk(K, [struct, union]), atom(Tg) ) ), !.
ccl_mf_plural(1, bit) :- !.
ccl_mf_plural(_, bits).
%% ... A RECORD OF NO NAME BY ITS KEY'S PLACE (1.6.159; clang's `(unnamed at F:L:C)', C's and C++'s alike): `struct { int b; } v : 3;'
%% is `bit-field 'v' has non-integral type 'struct (unnamed at b8.c:3:3)'', its qualifiers before the key, `'const struct
%% (unnamed at ...)''; the place is the key's in the file's tokens, the one whose closing brace the member's name and a `:'
%% follow (ir_anon_member_loc/3). It was taken: the tokens held no column. A typedef of such a record is named by the typedef,
%% `'TB'', and a record of a header, whose tokens are not the file's, is taken as before
ccl_mf_record_text(T, N, A) :- compound(T), T = base(Q, [S]), compound(S), S =.. [K, anon|_], !, memberchk(K, [struct, union]), atom(N),
    ir_anon_member_loc(N, K, Loc), findall(X, ( member(X, [const, volatile]), memberchk(X, Q) ), Qs), append(Qs, [K, ' (unnamed at ', Loc, ')'], Ps0),
    ccl_mf_spaced(Ps0, Ps), atomic_list_concat(Ps, A).
ccl_mf_record_text(T, _, A) :- ccl_mf_text(T, A).
ccl_mf_spaced([X, Y|R], [X, ' '|R1]) :- memberchk(X, [const, volatile]), !, ccl_mf_spaced([Y|R], R1).
ccl_mf_spaced(R, R).
ccl_mf_fault(T, N, M, at_first(['''mutable'' and ''const'' cannot be mixed'])) :- ccl_lang(cpp), memberchk(mutable(N), M), compound(T), T = base(Q, _), is_list(Q), memberchk(const, Q), !.
ccl_mf_fault(T, _, _, ['field has incomplete type ''', A, '''']) :- ccl_mf_void(T), !, ccl_mf_text(T, A).
ccl_mf_fault(fn(_, _, _), N, _, ['field ''', N, ''' declared as a function']) :- ccl_lang(c), !.
ccl_mf_fault(arr(B, E), _, _, ['variable length array declaration not allowed at file scope']) :- ccl_lang(cpp), ccl_mf_static(E), ccl_mf_vla_bound(B), !.   % C++'s static member is no field (1.6.95)
ccl_mf_fault(arr(B, E), _, _, ['fields must have a constant size: ''variable length array in structure'' extension will never be supported']) :- \+ ccl_mf_static(E), ccl_mf_vla_bound(B), !.   % C's (1.6.90) and C++'s (1.6.95)
ccl_mf_fault(T, _, _, ['field has incomplete type ''', A, '''']) :- ccl_lang(c), ccl_mf_incomplete(T), !, ccl_mf_text(T, A).
ccl_mf_fault(arr(B, E), N, _, W) :- ( catch(ccl_const_eval(B, V), _, fail), integer(V), V < 0 -> W = ['''', N, ''' declared as an array with a negative size']
    ;   ccl_mf_void(E) -> ccl_mf_text(E, A), W = ['array has incomplete element type ''', A, '''']
    ;   ccl_lang(cpp), compound(E), ( E = ref(_, _) ; E = rref(_, _) ) -> ccl_mf_text(E, A), W = ['''', N, ''' declared as array of references of type ''', A, '''']
    ;   ccl_lang(c), ccl_mf_incomplete(E) -> ccl_mf_text(E, A), W = ['array has incomplete element type ''', A, ''''] ), !.
ccl_mf_void(T) :- compound(T), T = base(_, _), catch(ccl_resolve_type(T, base(_, [void])), _, fail).
ccl_mf_static(E) :- compound(E), E = base(Q, _), is_list(Q), memberchk(static, Q).
%% ... a member's bound of no constant (1.6.90): it does not fold and it names an object that the reader types as no const one, or a call,
%% outside sizeof and alignof; a name that the reader cannot type is taken
ccl_mf_vla_bound(B) :- B \== none, compound(B), \+ catch(ccl_const_eval(B, _), _, fail), ccl_mf_runtime(B), \+ ( nb_current('$ccl_cls_frame', f(Fs)), ck_sub_term(X, B), X = id(N), atom(N), memberchk(N, Fs) ), !.   % ... a base's constant that hides the file's variable, `int b[n];' (1.6.196)
ccl_mf_runtime(id(N)) :- !, atom(N), \+ ccl_enum_value(N, _), catch(ccl_type_of(id(N), T), _, fail), T \== unknown, catch(ccl_resolve_type(T, base(Q, _)), _, fail), \+ ( is_list(Q), memberchk(const, Q) ).
ccl_mf_runtime(call(F, _)) :- !, ( ccl_lang(c) -> true ; ccl_use_in_tmpl -> fail ; \+ ccl_mf_constexpr_callee(F) ).   % C++: a template's is the instance's to ask (1.6.95's mend)
ccl_mf_runtime(X) :- compound(X), functor(X, F, _), \+ memberchk(F, [sizeof, sizeof_type, alignof, alignof_type, '_Alignof']), X =.. [_|As], member(A, As), ccl_mf_runtime(A), !.
%% ... A CALL IN C++ (1.6.95's mend, found by its chain's memtypecall.cpp: libc++'s hh_mm_ss names `pow10(2)' in a class template's
%% member) is a bound of no constant where it calls no function of the file that the program's text defines with constexpr: a
%% template's call is its instance's to ask, and a member function's, which its class does not define yet, is none
ccl_mf_constexpr_callee(id(N)) :- atom(N), \+ catch('$ccl_plainfn'(_, N), _, fail), catch(ccl_declared(N, T), _, fail), catch(ccl_resolve_type(T, fn(_, _, _)), _, fail), !.
ccl_mf_incomplete(T) :- compound(T), T = base(_, _), catch(ccl_resolve_type(T, base(_, [S])), _, fail), compound(S), S =.. [K, Tag, none], memberchk(K, [struct, union]),
    atom(Tag), Tag \== anon, \+ catch(ccl_tag(Tag, _), _, fail).
%% ... the record that a member's type, or its array's element, names and that no definition has completed
ccl_mf_inc_tag(T, K, Tg) :- ccl_lang(c), ccl_mf_elem(T, E), ccl_mf_incomplete(E), ccl_resolve_type(E, base(_, [S])), S =.. [K, Tg|_].
ccl_mf_elem(arr(_, T), E) :- !, ccl_mf_elem(T, E).
ccl_mf_elem(T, T).
%% ... and in the build that goes on such a member is an int (1.6.196): one of its own record's type made a record of no end, whose size the lowering asked for ever
ccl_mf_mended(M, M1) :- ( ccl_lang(c), is_list(M), member(member(T, _, _), M), ccl_mf_inc_tag(T, _, _) -> findall(X, ( member(Y, M), ( Y = member(T1, N, B), ccl_mf_inc_tag(T1, _, _) -> X = member(base([], [int]), N, B) ; X = Y ) ), M1) ; M1 = M ).
ccl_mf_text(T, A) :- ( catch(ir_type_aka(T, A0), _, fail), atom(A0) -> A = A0 ; catch(ck_c_type_text(T, A0), _, fail) -> A = A0 ; A = T ).
%% C++ members: an access label; a friend or using declaration (skipped to
%% its `;'); a member template; a constructor (the class's own name, then `('),
%% with its initializers; a destructor; a method -- a function declarator with
%% a body, `;', `= 0', `= default' or `= delete', its qualifiers (virtual,
%% static, explicit, const, override, final, noexcept) in a list
ccl_member_decl(Env, Ms) --> ccl_cpp, ccl_not_alignas, ccl_gnu_attr, !, { ccl_run_notes_saved(R), b_setval('$ccl_run_lead', R) }, ccl_member_decl(Env, Ms).   % an attribute before any member, dropped -- its notes the member's, as an item's (1.6.15: `[[noreturn]]')
ccl_member_decl(_, Ms) --> ccl_line(L), ( ccl_kw('_Static_assert') ; ccl_c_or_cpp, ccl_word(static_assert) ), !, ccl_comma_here(SS), ccl_static_assert(L, E, M),   % A STATIC ASSERTION AMONG THE MEMBERS (C11 6.7.2.1/1: a static_assert-declaration is a struct-declaration; [class.mem]/1; 0.205): in C checked at the read and no member, in C++ the desugaring's to check in its class -- C's was a syntax error
    { ccl_lang(c) -> Ms = [], ccl_dep_at(L, E, SS) ; Ms = [static_assert(L, E, M)] }.
ccl_member_decl(_, [access(A)]) --> ccl_cpp, ccl_kw(A), { memberchk(A, [public, private, protected]) }, ccl_p(':'), !.
ccl_member_decl(_, [friend(L, Fs)]) --> ccl_cpp, ccl_line(L), ccl_kw(friend), ccl_friend_types(Fs), ccl_p(';'), { ( Fs = [_, _|_] ; memberchk(friend_class(pack(_)), Fs) ) }, !.   % C++26's VARIADIC FRIEND, `friend Ts...;' and `friend A, Bs...;' (P2893; reader 150): each a friend class, a pack expanded with its class's bindings (cpp_subst_elems); it was `friend(L, [])', the class open to every name
ccl_member_decl(_, [friend(L, [friend_class(Q)])]) --> ccl_cpp, ccl_line(L), ccl_kw(friend), ( ccl_kw(class) ; ccl_kw(struct) ; ccl_kw(union) ; [] ), { Env = genv }, ccl_comma_here(S0), ccl_qname(Env, type, Q), ccl_p(';'), !, { atom(Q) -> ccl_cdep_type(Q, S0) ; ccl_cdep_path(Q, S0) }.   % `friend class X;', `friend struct ns::X<T>;', `friend X;' (0.117): the friend's name kept, for the access control
%% ... AND THE DECLARATION-SPECIFIERS MAY COME BEFORE `friend' (reader version 113): libc++ 18 writes `_LIBCPP_CONSTEXPR_SINCE_CXX20 friend
%% difference_type operator-(const __bit_iterator &, const __bit_iterator &)', and at C++20 (`constexpr friend ...') the word `friend'
%% was no first word of anything, the operator was never registered, and `std::bitset<N>::count()' met no_operator(-)
ccl_member_decl(Env, [friend(L, M)]) --> ccl_cpp, ccl_line(L), ccl_member_prefix(Qs0), { Qs0 \== [] }, ccl_kw(friend), ccl_member_decl(Env, M0), !, { ccl_friend_quals(Qs0, M0, M) }.
ccl_member_decl(Env, [friend(L, M)]) --> ccl_cpp, ccl_line(L), ccl_kw(friend), ccl_member_decl(Env, M), !.       % a friend function, declared or defined here; friend class X
ccl_member_decl(_, [friend(L, [])]) --> ccl_cpp, ccl_line(L), ccl_kw(friend), !, ccl_skip_to_semi.
%% a class-scope typedef, `typedef T value_type;' and `using value_type = T;': a typedef member, its names
%% known to the members after it (the global env; a class's typedefs are C++'s, no struct of C has one)
ccl_member_decl(Env, [typedef(L, Vs)]) --> ccl_cpp, ccl_line(L), ccl_kw(typedef), !, ccl_decl_specs(Env, member, _, Base), ccl_init_declarators(Env, Base, Vs0), ccl_p(';'), { ccl_typedef_aligns(Vs0, Vs), ccl_declared_names(Vs, Ns), ccl_add_envs(Ns) }.
ccl_member_decl(Env, [typedef(L, [var(N, T, none)])]) --> ccl_cpp, ccl_line(L), ccl_kw(using), ccl_id(N), ccl_attrs, ccl_p('='), !, { ccl_own_not(N) }, ccl_alias_rhs(Env, T0), { ccl_abom_alias(N), ccl_vec_take(T0, T1), ccl_talign_take(T1, T), ccl_add_env(N) }.
%% `using typename Base<T>::type;' -- A TYPE BROUGHT FROM A BASE: the class-scope typedef `type' of the same name (reader version 114). libc++ 18's <charconv> `__traits'
%% writes it for the base's `using type = uint32_t;', and the `type &' of its members stayed a name nothing declared (`type(unknown)' at the lowering)
ccl_member_decl(Env, [typedef(L, [var(N, base([], [typedef(Q)]), none)])]) --> ccl_cpp, ccl_line(L), ccl_kw(using), ccl_kw(typename), ccl_qname(Env, type, Q), ccl_p(';'), { Q = scoped(_, N), atom(N) }, !, { ccl_add_env(N) }.
ccl_member_decl(Env, [using(L, name(Q))]) --> ccl_cpp, ccl_line(L), ccl_kw(using), ccl_qname(Env, type, Q), ccl_p(';'), !.   % `using Base::Base;' -- an INHERITING CONSTRUCTOR, kept with its name for the desugaring (cpp_inherit_ctors); `using Base::f;' alike
ccl_member_decl(Env, [using(L, pack(Q))]) --> ccl_cpp, ccl_line(L), ccl_kw(using), ccl_qname(Env, type, Q), ccl_p('...'), ccl_p(';'), !.   % `using Bs::operator()...;' -- the pack form of the same declaration (reader version 115): the desugaring expands it over the bound pack, one using-declaration per base (libc++'s __all_overloads, and the `overloaded' idiom of C++17)
%% ... AND A CLASS'S using enum (1.6.196; [enum.udecl]/2): each enumerator a name of the class, read as the class's constant `static
%% constexpr E t = E::t;', so that `S::t' and a member function's t name it; it was dropped, and `S::u' was undeclared
ccl_member_decl(Env, Ms) --> ccl_cpp, ccl_line(L), ccl_kw(using), ccl_kw(enum), !, ccl_here_toks(S0), ccl_qname(Env, type, Q), ccl_here_toks(S1), ccl_p(';'),
    { append(QTs, S1, S0), !, ( ccl_ue_names(Q, _, Ns) -> true ; Ns = [] ), ( nb_current('$ccl_cls_frame', f(Cf)) -> append(Ns, Cf, Cf1), nb_setval('$ccl_cls_frame', f(Cf1)) ; true ), findall(M, ( member(N, Ns), ccl_ue_member_toks(N, L, QTs, Ts), once(phrase(ccl_member_decl(Env, Ms1), Ts, [])), member(M, Ms1) ), Ms) }.
ccl_member_decl(_, [using(L)]) --> ccl_cpp, ccl_line(L), ccl_kw(using), !, ccl_skip_to_semi.
ccl_member_decl(Env, [template(L, Ps, M)]) --> ccl_cpp, ccl_line(L), ccl_kw(template), !, { ccl_env_mark(G0) }, ccl_tparams(Env, Ps0, Env1),
    ( ccl_kw(requires), ccl_constraint(R), { ccl_add_requires(Ps0, R, Ps) } ; { Ps = Ps0 } ),        % C++20: a requires-clause on a member template's head too (ranges::swap's `__fn')
    { ccl_tparams_enter(G0, Ps0, New), ccl_use_tmpl(UQ) }, ( ccl_member_decl(Env1, [M|_]), !, { ccl_tparams_leave(New), b_setval('$ccl_use_tmplf', t(UQ)) } ; { ccl_tparams_leave(New), fail } ),   % a member VARIABLE template, `template <class _Up> static constexpr bool __check = ...;', is the member alone: its initializer (a default_init entry beside it) is dropped, as C++26's optional<T &> writes one
    { ccl_template_name(M, N), ccl_note_template(N) }.                                            % a member template's name: `f<T>()' is a template-id from here on
%% a conversion operator, `operator T() const', `explicit operator bool()': a method named operator(conv(T)), no parameters
ccl_member_decl(Env, [method(L, Qs, T, operator(conv(T)), [], false, Body)|As]) --> ccl_cpp, ccl_line(L), ccl_attrs, ccl_member_prefix(Qs0), ccl_attrs, ccl_kw(operator), ccl_conv_type(Env, T), ccl_p('('), ccl_p(')'), !,
    ccl_method_quals(Qs1), ccl_fn_body(Env, [], Body), { append(Qs0, Qs1, Qs), ccl_ctor_attrs(conv(T), As) }.
ccl_member_decl(Env, [ctor(L, Qs, Ps, Inits, Body)|As]) --> ccl_cpp, ccl_line(L), ccl_member_prefix(Qs0), ccl_id(N), { ccl_current_class(N) }, ccl_p('('), !,
    ccl_params(Env, Ps, V), ccl_p(')'), ccl_method_quals(Qs1a), { ccl_nothrow_prefix(Qs1a, Qs1) }, ccl_ctor_rest(Env, Ps, Inits, Body), { append(Qs0, Qs1, Qs2), ( V == true -> Qs = [ctor_va|Qs2] ; Qs = Qs2 ), ccl_ctor_attrs(Ps, As) }.   % a constructor's ellipsis, `ctor_va' (1.6.152)
ccl_member_decl(Env, [dtor(L, Qs, Body)]) --> ccl_cpp, ccl_line(L), ccl_member_prefix(Qs0), ccl_p('~'), !, ccl_id(_), ccl_p('('), ccl_p(')'), ccl_method_quals(Qs1), ccl_dtor_body(Env, Body), { append(Qs0, Qs1, Qs) }.
ccl_member_decl(Env, [method(L, Qs, Ret, Name, Ps, Var, Body)]) --> ccl_cpp, ccl_line(L), { ccl_dep_mark(PG0) }, ccl_member_prefix(Qs0), { ccl_dep_mark(PG1) }, ccl_decl_specs(Env, member, Sto, Base), { ccl_prefix_gattrs(PG0, PG1) }, ccl_declarator(Env, Base, Name, Type00), ( { Type00 = fn(_, _, _) } -> { ccl_fn_inner_quals(Type00, Type0, AQs) } ; { ccl_fn_typedef(Type00, Type0, AQs) }, ccl_peek(p, ';') ), { ccl_init_take(Type0, TypeA0), ccl_gattr_take(TypeA0, TypeA) }, !,   % a member function's marks, `[[noreturn]]' (1.6.15), and GCC's attributes (1.6.111)
    ccl_method_quals(Qs11), ccl_tie(TypeA, TypeA1), { ccl_init_take_own(TypeA1, TypeB0), ccl_gattr_take_own(TypeB0, TypeB1), ccl_fmt_named(Name, [Sto|Qs0], TypeB1, TypeB),   % a member function's tie, `tie this' or a parameter's (1.6.129)
      ccl_unavailable_named(Name, TypeB, Type), Type = fn(Ret, Ps, Var), ccl_nx_qual(Qs11, Qs10n), ccl_nothrow_qual(L, Name, Ps, Ret, Qs10n, Qs10), ccl_contracts_apart(Qs10, Qs1, Cs) }, ccl_fn_body(Env, Ps, Body0), { ccl_contract_body(Cs, Name, L, Body0, Body), ( Sto == none -> Qs2 = Qs0 ; Qs2 = [Sto|Qs0] ), append(Qs2, Qs1, Qs3), append(Qs3, AQs, Qs) }.   % a typedef's abominable qualifiers its own (1.6.152)
ccl_member_decl(Env, Ms) --> ccl_line(L), { b_setval('$ccl_mnotes', m([])) }, ccl_decl_specs(Env, member, Sto, Base0), { ccl_member_base(Sto, Base0, Base), ccl_take_nua(Nua), ccl_sto_words(Ws) }, ccl_member_declarators(Env, Base, Nua, Ms00), { ccl_constexpr_members(L, Ws, Base0, Ms00), ccl_inline_statics(Ws, Ms00, Ms0a), ccl_mutable_marks(Sto, Ms0a, Ms0b), ccl_member_notes(Ms0b, Ms0) }, ccl_member_end(L, Ms0),
    { Ms0 == [] -> ( \+ ccl_lang(cpp), ccl_anon_aggregate(Base) -> ccl_anon_name(A), Ms = [member(Base, A, none)] ; \+ ccl_lang(cpp) -> Ms = [tagdef(L, Base)] ; Ms = [nested(Base)] ) ; Ms = Ms0 }.   % C's `int;' and `struct V { ... };' among the members declare no member (1.6.123; clang takes them with a warning): a mark, tagdef(Line, Base), that no layout reads (ccl_layout_marker/1), the tags of its base the enclosing scope's (ccl_note_members/1). It was C++'s nested(Base), which no walk of C's members knew: `not lowered yet: phase(check)'   % `struct I { ... };' inside a class: a nested type, kept
%% C's LAST MEMBER WITH NO `;' BEFORE ITS `}' (1.6.87; clang takes it in C, an extension, with its warning `expected ';' at end
%% of declaration list', and C++ refuses it in those words, the driver's stop): `struct S { int a } s;' was a syntax error in C
ccl_member_end(_, _) --> ccl_p(';'), !.
%% ... with clang's word of it, and an unnamed record that no `;' ends is its error (1.6.196)
ccl_member_end(L, Ms, S0, S) :- S0 = [tok(p, '}', L1)|_], \+ ccl_lang(cpp), !, S = S0, ( Ms == [] -> ccl_refuse_line(L1, ['expected member name or \';\' after declaration specifiers']) ; ccl_ext_word(member_semi, L, S0, 5000) ).
%% CLANG'S DEFAULT WORDS OF THREE FORMS THAT THE READER TAKES (1.6.196): a struct's last member with no `;', `expected ';' at end of declaration list'; before C23
%% and C++23 a label at a block's end, `label at end of compound statement is a C23 extension'; and before C23 a definition's parameter with no
%% name, `omitting the parameter name in a function definition is a C23 extension'. Each said nothing
ccl_ext_word(W, L, S, I) :- ( \+ nb_current('$ccl_lib_unit', yes), integer(L), nb_current('$ccl_file', F), atom(F), \+ catch(ir_hdr_lib_path(F), _, fail) -> ccl_word_put([W], F, L, S, I) ; true ).
%% ... the lines of the unnamed parameters that the read met last, by their types
ccl_anon_param(T, N, L) :- ( N == anon, ccl_lang(c), \+ ccl_c23_ -> ( nb_current('$ccl_anon_params', As0), is_list(As0) -> true ; As0 = [] ), ccl_first_n(24, [T-L|As0], As), b_setval('$ccl_anon_params', As) ; true ).
ccl_anon_words(Ps, NL, L, S) :- ccl_lang(c), \+ ccl_c23_, is_list(Ps), findall(T, ( member(P, Ps), ( P = param(T, N) ; P = param(T, N, _) ), N == anon, \+ T = base(_, [void]), \+ ( T = ptr(Qs, _), is_list(Qs), memberchk(own, Qs) ) ), Ts), Ts \== [], !,
    findall(T1-L0, ( nb_current('$ccl_anon_params', As0), is_list(As0), reverse(As0, As1), member(T1-L0, As1), integer(L0), L0 >= NL, L0 =< L ), As), ccl_anon_lines(Ts, As, L, Ls),
    forall(nth1(I, Ls, L2), ( J is 5200 + I, ccl_ext_word(param_unnamed, L2, S, J) )).
ccl_anon_words(_, _, _, _).
ccl_anon_lines([], _, _, []).
ccl_anon_lines([T|Ts], As, L, [L1|Ls]) :- ( append(_, [T1-L0|As1], As), T1 == T -> L1 = L0 ; L1 = L, As1 = As ), ccl_anon_lines(Ts, As1, L, Ls).
%% A CLASS'S CONSTEXPR DATA MEMBER IS STATIC AND HAS ITS INITIALIZER ([dcl.constexpr]/1, /10, [class.static.data]/3; 1.6.62):
%% `static constexpr int x;' is clang++'s `constexpr variable 'x' must be initialized by a constant expression', and `constexpr
%% int x = 3;' its `non-static data member cannot be constexpr; did you intend to make it static?', at the member's line, of
%% the program's code alone. Each built, the word read as `const' and the member's value nowhere
ccl_constexpr_members(L, Ws, base(Q, _), Ms) :- ccl_lang(cpp), \+ nb_current('$ccl_lib_unit', yes), memberchk(constexpr, Q), !,
    (   \+ memberchk(static, Ws) -> ccl_refuse_line(L, ['non-static data member cannot be constexpr; did you intend to make it static?'])
    ;   member(member(_, N, _), Ms), atom(N), \+ memberchk(default_init(N, _), Ms) -> ccl_refuse_line(L, ['constexpr variable ''', N, ''' must be initialized by a constant expression'])
    ;   forall(member(default_init(N, E), Ms), ccl_cpp_ub_check(L, E, ['constexpr variable \'', N, '\' must be initialized by a constant expression'])) ).
ccl_constexpr_members(L, Ws, base(Q, _), Ms) :- ccl_lang(cpp), \+ nb_current('$ccl_lib_unit', yes), memberchk(static, Ws), \+ memberchk(inline, Ws), memberchk(const, Q), !,   % a static const member's (1.6.196)
    forall(( member(default_init(N, E), Ms), member(member(base(_, _), N0, _), Ms), N0 == N, compound(E) ), ccl_cpp_static_check(L, E, ['in-class initializer for static data member is not a constant expression'])).
ccl_constexpr_members(_, _, _, _).
%% A MUTABLE MEMBER IS MARKED (1.6.24; [dcl.stc]/9): `mutable(N)' after its members, a mark beside them as default_init(N, E)
%% is, which a const member function may write (cpp_const_assign/2); its type keeps no word, so no type changes
ccl_mutable_marks(mutable, Ms0, Ms) :- !, findall(mutable(N), member(member(_, N, _), Ms0), Mu), append(Ms0, Mu, Ms).
ccl_mutable_marks(_, Ms, Ms).
ccl_friend_quals(Qs0, [method(L, Qs, R, N, Ps, V, B)], [method(L, Qs1, R, N, Ps, V, B)]) :- !, append(Qs0, Qs, Qs1).
ccl_friend_quals(_, M, M).
%% a conversion type-id: specifiers and pointers or references only (`int ()' would read as a function type)
ccl_conv_type(Env, T) --> ccl_decl_specs(Env, typename, _, Base), ccl_pointers(Ptrs), { ccl_apply_pointers(Ptrs, Base, T) }.
%% C11's ANONYMOUS STRUCT OR UNION MEMBER (6.7.2.1/13, 0.108): `struct { int a; union { int u; float f; }; }' -- a
%% member of its own, named `$anonK' so the layout lays it out, whose members are the holder's own: a use of `u' is
%% routed through it (ccl_anon_route) by the inference, the lowering and a designated initializer alike
ccl_anon_aggregate(base(_, [S])) :- ( S = struct(anon, Ms) ; S = union(anon, Ms) ), Ms \== none, !.
ccl_anon_name(A) :- ( nb_current('$ccl_anonk', K0) -> true ; K0 = 0 ), K is K0 + 1, nb_setval('$ccl_anonk', K), atom_concat('$anon', K, A).
ccl_member_base(static, base(Q, S), base([static|Q], S)) :- ccl_lang(cpp), !.      % a static member: the word kept as a qualifier
ccl_member_base(_, B, B).
%% the storage words of the member's specifiers, all of them (ccl_decl_specs//4 keeps one, ccl_sto_pick/2)
ccl_sto_words(Ws) :- ( nb_current('$ccl_sto_words', Ws0) -> Ws = Ws0 ; Ws = [] ).
%% AN INLINE STATIC DATA MEMBER WITH NO INITIALIZER IS A DEFINITION ([class.static.data]/4; 0.218): `static inline T x;' keeps
%% `inline' beside `static' in its type's qualifiers, where the storage words kept `static' alone and the class declared it
%% only -- `extern', defined nowhere, so its first use failed at the link. One with an initializer is a definition already,
%% its default_init beside it, and keeps its type as it was
ccl_inline_statics(Ws, Ms0, Ms) :- memberchk(inline, Ws), memberchk(static, Ws), !, ccl_inline_statics_(Ms0, Ms0, Ms).
ccl_inline_statics(_, Ms, Ms).
ccl_inline_statics_([], _, []).
ccl_inline_statics_([member(T0, N, W)|Ms], All, [member(T, N, W)|Rest]) :- \+ memberchk(default_init(N, _), All), ccl_static_inline_qual(T0, T), !, ccl_inline_statics_(Ms, All, Rest).
ccl_inline_statics_([M|Ms], All, [M|Rest]) :- ccl_inline_statics_(Ms, All, Rest).
ccl_static_inline_qual(base(Q, S), base([inline|Q], S)) :- memberchk(static, Q), !.
ccl_static_inline_qual(ptr(Q, T0), ptr(Q, T)) :- !, ccl_static_inline_qual(T0, T).
ccl_static_inline_qual(arr(N, T0), arr(N, T)) :- !, ccl_static_inline_qual(T0, T).
ccl_static_inline_qual(ref(Q, T0), ref(Q, T)) :- ccl_static_inline_qual(T0, T).
ccl_member_prefix([Q1|Qs]) --> ccl_kw(K), { memberchk(K, [virtual, static, explicit, inline, constexpr, consteval]) }, !,
    ( { K == explicit }, ccl_p('('), ccl_expr(E), ccl_p(')'), { Q1 = explicit(E) } ; { Q1 = K } ), ccl_member_prefix(Qs).   % C++20: explicit(cond) KEPT with its condition, `explicit(E)': a constructor explicit on a condition is not the `explicit' the converting-constructor road refuses -- optional<T &>'s `explicit(!is_convertible_v<_Up, _Tp &>) optional(_Up &&)' is how `r = y' rebinds (the condition itself is not evaluated: implicit where C++ would ask)
ccl_member_prefix(Qs) --> ccl_gnu_attr, !, ccl_member_prefix(Qs).                           % an attribute among the words
ccl_member_prefix([]) --> [].
%% ... whose notes the specifiers' start cleared (1.6.196): `virtual __attribute__((ms_abi)) int vm(int);' is an ms_abi function
ccl_prefix_gattrs(G0, G1) :- ( G1 == G0 -> true ; findall(G, ( member(G, G1), \+ memberchk(G, G0) ), Gs), Gs \== [] -> ( nb_current('$ccl_gattrs_spec', S0) -> true ; S0 = [] ), append(Gs, S0, S), b_setval('$ccl_gattrs_spec', S) ; true ).
ccl_method_quals([const|Qs]) --> ccl_kw(const), !, ccl_method_quals(Qs).
ccl_method_quals([refq(lvalue)|Qs]) --> ccl_p('&'), !, ccl_method_quals(Qs).      % the REF-QUALIFIERS ([dcl.fct]/6): `T &get() &', `T &&get() &&' -- dropped, libc++'s optional storage had four `__get' overloads on one name
ccl_method_quals([refq(rvalue)|Qs]) --> ccl_p('&&'), !, ccl_method_quals(Qs).
ccl_method_quals([volatile|Qs]) --> ccl_kw(volatile), !, ccl_method_quals(Qs).   % ITS VOLATILE KEPT (1.6.149): `int vol() volatile' is `_ZNV3Acc3volEv' (cpp_ita_cv/2), where it was dropped and the method took the plain one's symbol
ccl_method_quals([override|Qs]) --> ccl_id(override), !, ccl_method_quals(Qs).
ccl_method_quals([final|Qs]) --> ccl_id(final), !, ccl_method_quals(Qs).
ccl_method_quals([contract(pre, E)|Qs]) --> ccl_id(pre), ccl_p('('), !, ccl_expr(E), ccl_p(')'), ccl_method_quals(Qs).   % C++26's contract assertions, `pre(x > 0) post(r: r > x)': ENFORCED since 0.108 (ccl_contract_body)
ccl_method_quals([contract(post(R), E)|Qs]) --> ccl_id(post), ccl_p('('), !, ccl_post_name(R), ccl_expr(E), ccl_p(')'), ccl_method_quals(Qs).
ccl_method_quals(Qs) --> ccl_kw(noexcept), !, ( ccl_p('('), ccl_nx_arg(Y), ccl_p(')'), ! ; { Y = yes } ), { nb_setval('$ccl_nx', Y), ( Y == yes -> Qs = [noexcept|Qs1] ; Y = cond(E) -> Qs = [noexcept(E)|Qs1] ; Qs = [noexcept(bool(false))|Qs1] ) }, ccl_method_quals(Qs1).   % `noexcept(false)' is no noexcept (0.110), and kept so (0.232): a destructor that says nothing is noexcept by its subobjects, one that says noexcept(false) may throw (cpp_dtor_nothrow/1)
ccl_method_quals(Qs) --> ccl_kw(throw), !, ccl_p('('), ( ccl_peek(p, ')'), { Qs = [noexcept|Qs1] } ; { Qs = Qs1 } ), ccl_balanced, ccl_p(')'), ccl_method_quals(Qs1).
ccl_method_quals(Qs) --> ( ccl_p('&'), ! ; ccl_p('&&') ), !, ccl_method_quals(Qs).
ccl_method_quals(Qs) --> ccl_gnu_attr, !, ccl_method_quals(Qs).
ccl_method_quals([trailing(T)|Qs]) --> ccl_p('->'), !, { Env = genv }, ccl_type_name(Env, T), ccl_method_quals(Qs).
ccl_method_quals([requires(R)|Qs]) --> ccl_kw(requires), !, ccl_constraint(R), ccl_method_quals(Qs).   % C++20: a TRAILING requires-clause, `void f(T) requires C<T>' (a member's, a definition's, a prototype's alike)
ccl_method_quals([]) --> [].
ccl_nx_qual(Qs, Qs) :- ( memberchk(noexcept, Qs) ; memberchk(noexcept(_), Qs) ), !.
ccl_nx_qual(Qs, [noexcept|Qs]) :- ccl_nx_flag(yes), !.   % `int m() noexcept': the declarator's suffix read the word, the flag says so (0.110)
ccl_nx_qual(Qs, [noexcept(E)|Qs]) :- ccl_nx_flag(cond(E)), !.   % ... and its condition (0.199)
ccl_nx_qual(Qs, Qs).
ccl_post_name(R) --> ccl_id(R), ccl_p(':'), !.
ccl_post_name(none) --> [].
%% C++26 CONTRACTS ENFORCED (0.108; read and ignored since 0.93): the standard's `enforce' evaluation semantic -- a
%% precondition checked on entry, a postcondition at every return over the value returned (its name bound to it),
%% `contract_assert(e)' where it stands; a violation writes what failed on stderr and aborts. The function's body
%% is rewritten here, where the reader still holds it, so the desugaring, the check and the lowering see plain C++.
ccl_contracts_apart([], [], []).
ccl_contracts_apart([Q|Qs], Qs1, Cs1) :- ( Q = contract(_, _) -> Cs1 = [Q|Cs], Qs1 = Qs2 ; Qs1 = [Q|Qs2], Cs1 = Cs ), ccl_contracts_apart(Qs, Qs2, Cs).
ccl_contract_body([], _, _, B, B) :- !.
ccl_contract_body(_, _, _, B, B) :- \+ B = block(_), !.
ccl_contract_body(Cs, Name, L, block(Is), block(Is2)) :-
    findall(if(L, not(E), expr(L, contract_violation(pre, Name, L)), none), member(contract(pre, E), Cs), Pres),
    findall(R-E, member(contract(post(R), E), Cs), Posts),
    ( Posts == [] -> Is1 = Is ; ccl_post_stmts(Is, Posts, Name, L, Is0), ccl_post_tail(Posts, Name, L, Tail), append(Is0, Tail, Is1) ),
    append(Pres, Is1, Is2).
ccl_post_tail(Posts, Name, L, Tail) :- findall(if(L, not(E), expr(L, contract_violation(post, Name, L)), none), member(none-E, Posts), Tail).   % falling off a void function's end
ccl_post_stmts([], _, _, _, []).
ccl_post_stmts([S|Ss], Ps, N, L, [S1|Ss1]) :- ccl_post_stmt(S, Ps, N, L, S1), ccl_post_stmts(Ss, Ps, N, L, Ss1).
ccl_post_stmt(return(L2, X), Ps, N, L, block(Out)) :- !,
    (   X == none -> findall(if(L2, not(E), expr(L2, contract_violation(post, N, L)), none), member(_-E, Ps), Checks), append(Checks, [return(L2, none)], Out)
    ;   ccl_gensym('$post', V), findall(if(L2, not(E1), expr(L2, contract_violation(post, N, L)), none), ( member(R-E, Ps), ( R == none -> E1 = E ; ccl_rename_id(E, R, V, E1) ) ), Checks),
        append([declaration(L2, none, base([], [auto]), [var(V, base([], [auto]), X)])|Checks], [return(L2, id(V))], Out) ).
ccl_post_stmt(block(Is), Ps, N, L, block(Is1)) :- !, ccl_post_stmts(Is, Ps, N, L, Is1).
ccl_post_stmt(if(L2, C, T, E), Ps, N, L, if(L2, C, T1, E1)) :- !, ccl_post_stmt(T, Ps, N, L, T1), ( E == none -> E1 = none ; ccl_post_stmt(E, Ps, N, L, E1) ).
ccl_post_stmt(S, Ps, N, L, S1) :- ccl_stmt_kids(S, _), !, S =.. [F|As], ccl_post_args(As, Ps, N, L, As1), S1 =.. [F|As1].
ccl_post_stmt(S, _, _, _, S).
ccl_post_args([], _, _, _, []).
ccl_post_args([A|As], Ps, N, L, [A1|As1]) :- ( compound(A), ( functor(A, block, 1) ; ccl_stmt_kids(A, _) ; A = return(_, _) ) -> ccl_post_stmt(A, Ps, N, L, A1) ; A1 = A ), ccl_post_args(As, Ps, N, L, As1).
ccl_rename_id(id(R), R, V, id(V)) :- !.
ccl_rename_id(T, R, V, T1) :- compound(T), !, T =.. [F|As], ccl_rename_ids(As, R, V, As1), T1 =.. [F|As1].
ccl_rename_id(T, _, _, T).
ccl_rename_ids([], _, _, []).
ccl_rename_ids([A|As], R, V, [A1|As1]) :- ccl_rename_id(A, R, V, A1), ccl_rename_ids(As, R, V, As1).
%% A FUNCTION-TRY-BLOCK ([except.pre]/1, [dcl.fct.def.general]; reader 152, 0.201): `C() try : m(x) { ... } catch (...) { ... }' -- a
%% constructor's and a destructor's body `fntry(Body, Handlers)', the member initializers before it under the try too, which the
%% desugaring builds (cpp_ctor_body/7: what was built destroyed before a handler, the exception rethrown at its end); any other
%% function's `{ try Body Handlers }', which it is ([except.handle]/16). The parameters are in scope in the handlers. libc++ 21's
%% flat_map and flat_set write their move constructors so, and the read of <flat_map> stopped there, silently.
ccl_ctor_rest(Env, Ps, Inits, fntry(Body, Cs)) --> ccl_cpp, ccl_kw(try), !, ccl_ctor_inits(Env, Inits), ccl_fn_try_body(Env, Ps, Body, Cs).
ccl_ctor_rest(Env, Ps, Inits, Body) --> ccl_line(IL), ccl_comma_here(S0), ccl_ctor_inits(Env, Inits), { ccl_unseq_inits(Ps, Inits, IL, S0) }, ccl_fn_body(Env, Ps, Body).
ccl_dtor_body(Env, fntry(Body, Cs)) --> ccl_cpp, ccl_kw(try), !, ccl_fn_try_body(Env, [], Body, Cs).
ccl_dtor_body(Env, Body) --> ccl_fn_body(Env, [], Body).
ccl_fn_try_body(Env, Ps, Body, Cs) --> ccl_peek(p, '{'), ccl_push_scope, { ccl_declare_params(Ps) }, ccl_compound(Env, Body), ccl_catches(Env, Cs), ccl_pop_scope.
ccl_ctor_inits(Env, Inits) --> ccl_p(':'), !, ccl_init_list(Env, Inits).
ccl_ctor_inits(_, []) --> [].
ccl_init_list(Env, [I|Is]) --> ccl_line(NL), ccl_qname(Env, type, N), ( ccl_line(PL), ccl_p('('), !, ccl_args(As), ccl_p(')'), { ccl_einit_note(N, As, PL, paren), ( As = [A1], nonvar(A1), A1 = init(_) -> ccl_item_line_note(A1, NL) ; true ) } ; ccl_designated_list(As) ; ccl_line(BL), ccl_p('{'), ccl_brace_args(As0), ccl_p('}'), { ccl_einit_note(N, As0, BL, brace), ( As0 = [X], X \= pack(_) -> As = ['$braced'(X)] ; As0 = [pack(X)] -> As = ['$braced'(pack(X))] ; As = As0 ) } ), ccl_targ_pack(init(N, As), I),   % `m{x}' marked braced, its narrowing the desugaring's (1.6.79, cpp_norm_inits/2), `m{xs...}' too (1.6.156, cpp_subst_elems/3)   % Base<T>(args)...: a pack of bases
    ( ccl_p(','), !, ccl_init_list(Env, Is) ; { Is = [] } ).
%% A MEMBER INITIALIZER'S DESIGNATED BRACED LIST (C++20, [class.base.init]/7, [dcl.init.aggr]/3.1; 0.201): `__containers_{.keys =
%% std::move(__key_cont), .values = std::move(__mapped_cont)}' of libc++ 21's flat_map is ONE argument, the list itself with its
%% designators, `init(Items)', which the aggregate road takes (cpp_member_inits/6); read as arguments, its `.' stopped the read
%% of <flat_map> at the class template, silently
ccl_designated_list([V]) --> ccl_brace_designator_ahead, !, ccl_initializer(V).
ccl_brace_designator_ahead(S, S) :- S = [tok(p, '{', _), tok(p, '.', _), tok(id, _, _)|_].
ccl_fn_body(_, _, pure) --> ccl_p('='), [tok(int, 0, _)], !, ccl_p(';').
ccl_fn_body(_, _, default) --> ccl_p('='), ccl_kw(default), !, ccl_p(';').
ccl_fn_body(_, _, B) --> ccl_p('='), ccl_kw(delete), !, ccl_delete_reason(B), ccl_p(';').
ccl_fn_body(_, _, none) --> ccl_p(';'), !.
ccl_fn_body(Env, Ps, block([try(L, Body, Cs)])) --> ccl_cpp, ccl_line(L), ccl_kw(try), !, ccl_fn_try_body(Env, Ps, Body, Cs).   % a method's function-try-block (0.201, ccl_ctor_rest//4)
ccl_fn_body(Env, Ps, Body) --> ccl_peek(p, '{'), ccl_push_scope, { ccl_declare_params(Ps) }, ccl_compound(Env, Body), ccl_pop_scope.
%% C++26'S `= delete("why")' (P2573; 0.257): the body `deleted(Why)', Why the text, which the refusal of a call names
%% (cpp_deleted_call/3) -- it was read and dropped -- and a bare `= delete' the body `delete' as ever. libc++ writes no reason, so a
%% summary holds the bare one alone
ccl_delete_reason(deleted(T)) --> ccl_p('('), [tok(str, Cs, _)], ccl_p(')'), !, { ccl_assert_text(str(Cs), T) }.
ccl_delete_reason(delete) --> [].
%% a deleted body, and its reason or none
ccl_deleted_body(B, none) :- B == delete, !.
ccl_deleted_body(B, Why) :- nonvar(B), B = deleted(Why).
ccl_skip_to_semi --> ccl_p(';'), !.
ccl_skip_to_semi --> [_], ccl_skip_to_semi.
ccl_member_declarators(Env, Base, Nua, Ms) --> [tok(pp, T, _)], { \+ ccl_include_spec(T, _) }, !, ccl_member_declarators(Env, Base, Nua, Ms).   % a #define between two declarators (an #include stops a raw read, 0.310)
ccl_member_declarators(Env, Base, Nua, Ms) --> ccl_member_declarator(Env, Base, Nua, M), ccl_member_default(M, Base, Ds), ( ccl_p(','), !, ccl_member_declarators(Env, Base, Nua, Ms1) ; { Ms1 = [] } ), { append([M|Ds], Ms1, Ms) }.
ccl_member_declarators(_, _, _, []) --> [].
%% C++: a default member initializer, `int limit = 100;', kept beside the member, and in the program's code its line beside it,
%% `dmi_line(N, L)' (1.6.65, reader 227): a refusal of the initializer names the member's line, as clang++ does (cpp_dmi_at/4)
ccl_member_default(member(_, N, _), Base, Ds) --> ccl_cpp, ccl_line(L), ccl_p('='), !, { ccl_member_static(Base, St) }, ccl_initializer(E), { ccl_member_notes(St, L, E), ccl_dmi_items(N, E, L, Ds) }.      % = e, = { ... }
ccl_member_default(member(_, N, _), Base, Ds) --> ccl_cpp, ccl_line(L), ccl_peek(p, '{'), !, { ccl_member_static(Base, St) }, ccl_initializer(I), { ccl_member_notes(St, L, I), ccl_dmi_items(N, I, L, Ds) }.
ccl_member_default(_, _, []) --> [].
%% ... a static member's initializer says its words as a file's object's does (1.6.196, ccl_init_words/3, ccl_init_leaf/3), and of a comma's left operand
%% none where it is not inline (ccl_comma_reach/2); a member's own is its constructor's
ccl_member_static(Base, St) :- ( nb_current('$ccl_sto_words', Ws), is_list(Ws), memberchk(static, Ws), \+ ccl_use_in_tmpl -> ( memberchk(inline, Ws) -> ccl_init_mode(Base, St) ; St = const ) ; St = no ),
    ( St == no -> b_setval('$ccl_dmi_static', no) ; b_setval('$ccl_dmi_static', yes) ).
ccl_member_notes(St, L, E) :- b_setval('$ccl_dmi_static', no), ( St == no -> true ; ( E = init(_) -> true ; ccl_ovf_full_at(L, E, none), ( St == file -> ccl_cfg_at(L, E) ; true ) ), ccl_init_words(L, [var(none, none, E)], St), ccl_init_notes(St, [var(none, none, E)]) ).
ccl_dmi_items(N, I, L, Ds) :- ( nb_current('$ccl_lib_unit', yes) -> Ds = [default_init(N, I)] ; Ds = [default_init(N, I), dmi_line(N, L)] ).
ccl_member_declarator(Env, Base, Nua, member(T, N, Bits)) --> ccl_line(ML), ccl_declarator(Env, Base, N, T00), { ccl_own_unnamed(N, T00), ccl_undecl_bounds(T00) }, ccl_attrs, { ccl_vec_take(T00, T0a), ccl_as_object(T0a, ML, field, N), ccl_layout_take(T0a, T0) }, ccl_tie(T0, T1), ( ccl_p(':'), !, ccl_line(WL), ccl_comma_here(WS), ccl_cond_expr(Bits00), { ccl_cf(Bits00, Bits0a), ( ccl_c_const_fault(WL, Bits0a) -> Bits0 = int(1) ; Bits0 = Bits00 ), ccl_comma_at(WL, Bits0, WS), ccl_dep_at(WL, Bits0, WS), ccl_cpp_ub_check(WL, Bits0, ['expression is not an integral constant expression']), ( ccl_lang(c) -> ccl_undecl_attr(Bits0) ; ccl_cpp_width(WL, Bits0) ) }, ccl_attrs, { ccl_layout_take(T1, T1b) } ; { Bits0 = Nua, T1b = T1 } ), { ccl_folds_here(ML, [var(N, T1b, none)]), ccl_fix_member(T1b, Bits0, T8, Bits), ccl_cc_take([], T8, T9), ccl_member_note(N, T9), ccl_member_dep(T9, T) }.   % GCC's `packed' and `aligned' on a member, after its declarator or its width (0.203); C's deprecated (1.6.125, ccl_member_dep/2)
ccl_member_declarator(_, Base, _, member(Base, anon, Bits)) --> ccl_p(':'), ccl_cond_expr(Bits).

%% AN ATTRIBUTE AFTER `enum' AND ITS KEY IS THE ENUM'S (0.201; [dcl.enum]/1: enum-key attribute-specifier-seq(opt)
%% enum-head-name, C23 6.7.2.2/1), read and dropped: libc++'s `enum _LIBCPP_DEPRECATED_IN_CXX17 codecvt_mode { ... }' of
%% <codecvt> and, at C++23, `enum _LIBCPP_DEPRECATED_IN_CXX23 float_denorm_style { ... }' of <limits> are `enum
%% [[deprecated]] E { ... }' here (`__has_attribute' answers 0), and the read took an unnamed enum and then a VARIABLE
%% named E with a braced initializer, which the lowering refused (`global_init(base([], [enum(anon, none)]))').
ccl_enum_spec(enum_class(N, Es)) --> ccl_cpp, ccl_kw(enum), ( ccl_kw(class), ! ; ccl_kw(struct) ), !, { ccl_dep_mark(DG0) }, ccl_attrs, { ccl_dep_split(DG0, _), ccl_nd_split(DG0, X1) }, ccl_id(N), { ccl_own_not(N), ccl_add_env(N), ccl_tagnd_note(N, X1, none) },
    ccl_enum_base(B), ( ccl_p('{'), !, ccl_enumerators(Es0), ccl_p('}'), { ccl_scoped_base(B, B1), ccl_enum_members(B1, Es0, Es), ccl_ue_seen(N, Es) } ; { Es = none } ).
ccl_enum_spec(enum(N, Es)) --> ccl_line(KL), ccl_kw(enum), { ccl_layout_saved(Sv), b_setval('$ccl_key_line', KL) }, ( ccl_enum_c(N, Es) -> { ccl_layout_put(Sv), ccl_ue_seen(N, Es) } ; { ccl_layout_put(Sv), fail } ).   % an attribute before the key is the declaration's (0.203)
ccl_enum_c(N, Es) --> { ccl_dep_mark(DG0), nb_getval('$ccl_key_line', KL) }, ccl_attrs, { ccl_layout_grab(none, H) }, ccl_comma_here(SE), ( ccl_id(N0), { ccl_own_not(N0) }, ccl_tag_kind(enum, N0), ( ccl_cpp, ccl_peek(p, '::') -> ccl_class_qual(genv, N0, N) ; { N = N0, ( ccl_lang(cpp) -> ccl_add_env(N) ; true ) } ), ! ; { N = anon } ),   % C++'s `enum n::E e' (1.6.89), a scope as a class's name takes one: it was a syntax error
    ( ccl_enum_base(B), ! ; { B = none } ),   % C23's fixed type, which clang reads at every level of C as an extension (1.6.84): `enum E : long { ... };' under -std=c17 was a syntax error
    ( ccl_p('{'), !, { ccl_dep_split_named(N, DG0, D1), ccl_nd_split_named(N, DG0, X1) }, ccl_enumerators(Es0), ccl_line(EL), ccl_p('}'), { ccl_enum_empty(Es0, EL), ccl_dep_mark(DG1) }, ccl_attrs, { ccl_dep_split_named(N, DG1, D2), ( N == anon -> ccl_tagdep_note(anon(enum, KL), D1, D2), ccl_anon_enum_deps(Es0, KL, D1, D2) ; ccl_tagdep_note(N, D1, D2) ), ccl_nd_split_named(N, DG1, X2), ccl_tagnd_note(N, X1, X2), ccl_layout_grab(none, Tl), ccl_fix_enumerators(Es0, Es1), ccl_packed_enum(H, Tl, B, Es1, B1), ccl_enum_members(B1, Es1, Es) } ; { ( B \== none, ccl_lang(c) -> Es = [enum_base(B)] ; Es = none ), ( B == none, ccl_lang(cpp) -> ccl_enum_forward(N, SE) ; true ), ccl_dep_split_named(N, DG0, D1), ccl_tagdep_note(N, D1, none), ccl_nd_split_named(N, DG0, X1), ccl_tagnd_note(N, X1, none) }, ccl_cdep_elab(N, enum(N, none), SE) ).   % C23: `enum E : unsigned char'; GCC's packed enum (0.203)
ccl_enum_base(T) --> ccl_p(':'), !, { Env = genv }, ccl_type_name(Env, T).   % `enum E : size_t': the UNDERLYING type, which decides the enum's size and its LLVM type
ccl_enum_base(none) --> [].
ccl_scoped_base(none, base([], [int])) :- !.                                % a scoped enum without one is an int, and is marked all the same
ccl_scoped_base(T, T).
%% An enum's members are its enumerators, its underlying type first as enum_base(T) where there is one to keep.
%% The marker is what tells a SCOPED ENUM WITH NO ENUMERATORS -- libc++'s `enum class __element_count : size_t { }',
%% a strong typedef for a count -- from an empty struct, whose members' shape it shares and whose bytes are not its.
%% C++'s enumeration is named after its declaration alone (1.6.196; [dcl.type.elab]/1): `enum E;' and `enum E e;' of an E that nothing declares
ccl_enum_forward(N, S) :- ( atom(N), N \== anon, \+ nb_current('$ccl_lib_unit', yes), \+ catch(ccl_tag(N, _), _, fail), ccl_here(F, L), catch(dr_file_tokens(F, Ts), _, fail),
        \+ ( append(_, [tok(kw, enum, _)|R], Ts), ( R = [tok(id, N, _), tok(p, P, _)|_] ; R = [tok(kw, _, _), tok(id, N, _), tok(p, P, _)|_] ), memberchk(P, ['{', ':']) )
    -> ( S = [tok(_, _, L1)|_], integer(L1) -> true ; L1 = L ), ccl_refuse_on(F, L1, ['ISO C++ forbids forward references to \'enum\' types'], of(N)) ; true ).
ccl_enum_empty(Es, L) :- ( Es == [], ccl_lang(c), \+ nb_current('$ccl_lib_unit', yes) -> ccl_here(F, _), ccl_refuse_on(F, L, ['use of empty enum']) ; true ).   % C17 6.7.2.2/1's grammar (1.6.196)
ccl_enum_members(none, Es, Es) :- !.
ccl_enum_members(T, Es, [enum_base(T)|Es]).
%% the enumerators read so far of the list being read: `enum { A = 7, D = A + 1 };' in a block inside the scope of another A means its own (1.6.193)
ccl_enumerators(Es) --> [tok(pp, T, _)], { \+ ccl_include_spec(T, _) }, !, ccl_enumerators(Es).             % a #define among the enumerators; an #include among them stops a raw read (0.310): `enum { #include "ids.def" N };' made N 0, its enumerators dropped
ccl_enumerators([E|Es]) --> ccl_enumerator(E), ( ccl_p(','), !, ccl_enumerators(Es) ; { Es = [] } ).
ccl_enumerators([]) --> [].
ccl_enumerator(enumerator(N, V)) --> ccl_id(N), { ccl_own_not(N), ( nb_current('$ccl_gattrs', G0) -> true ; G0 = [] ) }, ccl_attrs, { ccl_edep_note(N, G0), b_setval('$ccl_gattrs', G0) }, ( ccl_p('='), !, ccl_line(VL), ccl_comma_here(VS), ccl_cond_expr(V0), { ccl_comma_at(VL, V0, VS), ccl_dep_at(VL, V0, VS), ( ccl_cpp_refused(VL, V0) -> V = none ; ccl_cpp_ub_check(VL, V0, ['expression is not an integral constant expression']), ccl_cf(V0, V1), ( ccl_in_block, ccl_c_const_fault(VL, V1) -> V = none ; ccl_undecl_value(V1, V) ) ) } ; { V = none } ), { ccl_use_pend(N), ( nb_current('$ccl_enum_open', Ons) -> true ; Ons = [] ), b_setval('$ccl_enum_open', [N|Ons]) }.   % IN SCOPE JUST AFTER ITSELF (1.6.14; C17 6.2.1/7, ccl_use_pend/1): `enum e { A, B } v = B;' was `use of undeclared identifier 'B'';  C++17: an ATTRIBUTE on an enumerator, `no_message_available [[deprecated]] = 96'
%% AN ENUMERATOR'S VALUE IS FIXED WHERE IT IS READ, in C (0.195; 6.7.2.2/3): its initializer is folded there, the enumerators
%% before it of its enum put in as their values (ccl_const_eval_in/3), and kept as the literal. The passes fold the items
%% again with the unit's tables not yet written, the enumerators of the enum alone: `enum B { Y = X + 1 };' over another
%% enum's X was 0, `int arr[Y];' had no element, and one over a named constant or a block's `constexpr' the value after
%% the one before. An initializer the read cannot fold is kept, which the read then refuses (ccl_declare_enumerators/4);
%% C++'s are the desugaring's (cpp_fold_enumerators/5).
ccl_fix_enumerators(Es0, Es) :- ccl_lang(c), !, ccl_fix_enumerators_(Es0, 0, [], Es).
ccl_fix_enumerators(Es, Es).
ccl_fix_enumerators_([], _, _, []).
ccl_fix_enumerators_([enumerator(N, E)|Es0], Next, Sofar, [enumerator(N, E1)|Es]) :-
    ( E == none -> V = Next, E1 = none ; catch(once(ccl_const_eval_in(E, Sofar, V)), _, fail) -> E1 = int(V) ),
    !, ccl_w_add(V, 1, Next1), ccl_fix_enumerators_(Es0, Next1, [N-V|Sofar], Es).
ccl_fix_enumerators_(Es, _, _, Es).

ccl_alias_head(S0, S) :- ccl_alias_scan(S0, S, no, yes).
ccl_alias_scan([tok(id, T, L), Q|Ts0], Ts, _, Y) :- Q = tok(p, '::', _), catch(ccl_typedef_of(T, D), _, fail), ccl_alias_class(D, 4, P), P \== [T], !, findall(Tk, ( member(X, P), ( Tk = tok(p, '::', L) ; Tk = tok(id, X, L) ) ), [_|Pts]), append(Pts, [Q|Ts1], Ts), ccl_alias_scan(Ts0, Ts1, yes, Y).
ccl_alias_scan(Ts, Ts1, G, Y) :- Ts = [tok(p, C, _)|_], memberchk(C, ['(', '=', ';', '{', '<']), !, G == Y, Ts1 = Ts.
ccl_alias_scan([T|Ts0], [T|Ts], G, Y) :- ccl_alias_scan(Ts0, Ts, G, Y).
ccl_alias_class(base(_, [S]), D, P) :- compound(S), ( S = class(_, N, _, _) ; S = struct(N, _) ; S = union(N, _) ; S = typedef(N) ), !,
    ( S = typedef(scoped(Q, I)) -> atom(I), forall(member(X, Q), atom(X)), append(Q, [I], P) ; atom(N), N \== anon, ( S = typedef(_), D > 0, catch(ccl_typedef_of(N, T1), _, fail), D1 is D - 1, ccl_alias_class(T1, D1, P) -> true ; P = [N] ) ).
%% ---- declarators ------------------------------------------------------------
%% Parsed inside-out the way C means them: pointers, then the direct part,
%% then array and function suffixes; ccl_mk_type folds them onto the base.
%% AN INIT-DECLARATOR NAMES WHAT IT DECLARES ([dcl.decl]/1: a declarator-id; 0.115): an abstract declarator is a
%% type-id's, never a declaration's. Why: `Loop()(1, 2);' read as `Loop anon()' initialized by `(1, 2)', a
%% declaration of nothing, and the call of a temporary's operator() was DROPPED -- libc++ 18's ranges::copy calls its
%% `__copy_loop<_AlgPolicy>()(first, last, result)' so, and nothing was copied. `tempcallstmt.cpp'.
ccl_init_declarators(Env, Base, Ds) --> [tok(pp, T, _)], { \+ ccl_include_spec(T, _) }, !, ccl_init_declarators(Env, Base, Ds).   % (an #include stops a raw read, 0.310)
ccl_init_declarators(Env, Base, [D|Ds]) --> ccl_init_declarator(Env, Base, D), ( ccl_p(','), !, ccl_attrs, ccl_init_declarators(Env, Base, Ds) ; { Ds = [] } ).   % GCC's attributes before a declarator past the first, `int a, __attribute__((unused)) b;' (1.6.181)
ccl_init_declarator(Env, Base, var(N, T, Init)) --> ccl_line(NL0), { nb_setval('$ccl_asm', none) }, ccl_declarator(Env, Base, N0, T000), { ccl_own_unnamed(N0, T000), N0 \== anon }, ccl_attrs, { ccl_vec_take(T000, T00), ccl_as_object(T00, NL0, local, N0) }, { nb_setval('$ccl_ptname', N0) }, ccl_fn_quals(T00, T0), { T0 = fn(_, _, _) -> ccl_note_nx(N0), ccl_note_nxc(N0) ; true }, ccl_tie(T0, T1a), ccl_attrs, { ccl_pa_kind(T0, PaK), ccl_pa_apply(PaK), ccl_nothrow_mark(NL0, N0, T0), ccl_weakref_note, ccl_regcall_note(N0, T1a), ccl_asm_take(N0, T1a, T1a1), ccl_gattr_take(T1a1, T1bv), ccl_cc_inherit(N0, T1bv, T1bw), ccl_weak_take(N0, T1bw, T1b), ccl_galign_take(T1b, T1c), ccl_init_take(T1c, T1d), ccl_unavailable_named(N0, T1d, T1), ccl_cleanup_take(C), ccl_cleanups_saved(Sv) }, ccl_comma_here(SI), ccl_var_init_in(N0, T0, Init00), { ccl_cdep_items(T0, Init00, SI), ccl_paren_auto(Init00, Init0, T1, T1n), ccl_braced_string(T1n, Init0, Init1a), ccl_array_init(NL0, T1n, Init1a, T1m, Init1), ccl_prior_bound(N0, T1m, T1p), ccl_sized_by_init(T1p, Init1, T), ( catch(ccl_ovl_target(Init1, T, Init2), _, fail) -> Init = Init2 ; Init = Init1 ), ccl_placeholder(N0, N), ccl_cleanups_put(Sv, N, C) }.   % GCC's `aligned' on a variable or a typedef (0.203); the bound of an earlier declaration (0.310); a cleanup's note kept for the declaration, saved around the initializer, and a constructor's mark (1.6.8)
%% AN ARRAY'S INITIALIZER IS A LIST OR A STRING LITERAL OF ITS ELEMENT'S KIND IN C (1.6.196; C17 6.7.9/14 to /16, constraints; clang's
%% IsStringInit and FK_ArrayNeedsInitList): `int x[2] = 5;', `= p' and `= other_array' are `array initializer must be an initializer list
%% or wide string literal', a char array's `... or string literal', another's without it; `int a[] = "ab";' is `initializing wide char array
%% with non-wide string literal', `char c[] = L"a";' `initializing char array with wide string literal', and a wide array's literal of another kind
%% `initializing wide char array with incompatible wide string literal'. Each built, or said `variable-sized object may not be initialized'.
%% A compound literal is GNU's initializer, whose list is the array's, and the array is one with none after the error. C++'s arrays of scalars
%% out of a template too, whose wide elements are its own types
ccl_array_init(L, T0, I0, T, I) :- ( ccl_lang(c) -> I = none ; \+ ccl_use_in_tmpl, I = init([]) ), compound(I0), \+ ( functor(I0, K, _), memberchk(K, [init, ctor, compound_lit, generic, choose_expr, stmt_expr]) ), \+ nb_current('$ccl_lib_unit', yes),
    catch(( ccl_resolve_type(T0, arr(B, E)), ( B == none -> true ; ccl_const_eval(B, _) ), ccl_type_canon(E, C) ), _, fail), \+ ( C = base(_, Ss), member(typedef(_), Ss) ), ( ccl_lang(c) -> true ; C = ptr(_) -> true ; \+ ( ck_sub_term(Y, C), compound(Y), Y = base(_, Sy), member(X, Sy), ( compound(X) ; X == char8_t ) ) ), ccl_array_init_word(C, I0, W), !,
    ccl_here(F, _), ccl_refuse_on(F, L, [W]), ( T0 = arr(none, E1) -> T = arr(int(1), E1) ; T = T0 ).
ccl_array_init(_, T0, compound_lit(T1, init(Is)), T, init(Is)) :- ccl_lang(c), nonvar(T0), T0 = arr(B0, E), nonvar(T1), T1 = arr(B1, E1), catch(( ccl_type_canon(E, C0), ccl_type_canon(E1, C1) ), _, fail), ( C0 = base(_, K0), C1 = base(_, K1) -> K0 == K1 ; C0 == C1 ), !, ( B0 == none -> T = arr(B1, E) ; T = T0 ).   % ... whose list it is
ccl_array_init(_, T, I, T, I).
ccl_array_init_word(C, I, W) :- functor(I, F, _), ( memberchk(F, [str, u8str]) -> S = narrow ; memberchk(F, [wstr, u16str, u32str]) -> S = wide(F) ; S = none ), ( C = base(_, Ss), memberchk(char, Ss) -> K = char ; ccl_wide_elem(C), ( S \== none -> true ; C = base([], _) ) -> K = wide ; K = other ),
    ccl_array_init_text(K, S, C, W).
ccl_array_init_text(char, none, _, 'array initializer must be an initializer list or string literal').
ccl_array_init_text(char, wide(_), _, 'initializing char array with wide string literal').
ccl_array_init_text(wide, none, _, 'array initializer must be an initializer list or wide string literal').
ccl_array_init_text(wide, narrow, _, 'initializing wide char array with non-wide string literal').
ccl_array_init_text(wide, wide(F), C, 'initializing wide char array with incompatible wide string literal') :- ccl_wide_of(F, W0), \+ ( C = base(_, S1), msort(S1, S2), msort(W0, S2) ).
ccl_array_init_text(other, _, _, 'array initializer must be an initializer list').
%% ... the element types that a wide literal fills: the target's wchar_t, C11's char16_t and char32_t
ccl_wide_elem(base(_, S)) :- msort(S, S1), member(F, [wstr, u16str, u32str]), ccl_wide_of(F, W), msort(W, S1), !.
ccl_wide_of(wstr, W) :- ir_wchar_words(W0), ccl_type_canon(base([], W0), base(_, W)).
ccl_wide_of(u16str, W) :- ( ccl_lang(cpp) -> W = [char16_t] ; W = [unsigned, short] ).
ccl_wide_of(u32str, W) :- ( ccl_lang(cpp) -> W = [char32_t] ; W = [unsigned, int] ).
%% A STRING LITERAL IN BRACES FOR AN ARRAY OF A CHARACTER TYPE IS THE LITERAL (1.6.39, reader 219; C17 6.7.9/14, [dcl.init.string]/1:
%% "optionally enclosed in braces"): `static const char b[] = { "braced" };' was one item, a bound of 1, and `initializer-string
%% for char array is too long', where clang reads the string; an array of pointers, `const char *a[] = { "x" }', keeps its items
ccl_braced_string(T, init([item([], W)]), W) :- nonvar(T), T = arr(_, E), nonvar(E), E = base(_, Ss), is_list(Ss), ccl_char_spec(Ss),
    nonvar(W), functor(W, F, 1), memberchk(F, [str, u8str, wstr, u16str, u32str]), !.
ccl_braced_string(_, I, I).
ccl_char_spec(Ss) :- member(S, Ss), memberchk(S, [char, wchar_t, char8_t, char16_t, char32_t, typedef(wchar_t), typedef(char8_t), typedef(char16_t), typedef(char32_t)]), !.
%% THE ASM LABEL (GCC's, 0.194) a declarator's attributes noted -- after its parameters, its noexcept, its tie --
%% becomes the qualifier asm(Name, Sym) where a tie stands (ccl_add_asm/4): the symbol the name stands for, which the lowering
%% spells (ir_gname/3). It was dropped: glibc's C23 and GNU redirects (`strtol' is `__isoc23_strtol' at C23 and in C++,
%% whose `0b' prefix the old one does not read) were not taken, and a program's own label did not link
ccl_asm_take(N, T0, T) :- ( nb_current('$ccl_asm', S), S \== none -> nb_setval('$ccl_asm', none), ccl_add_asm(N, S, T0, T) ; T = T0 ).
%% GCC'S `weak', `alias("target")' AND `section("name")' (1.6.40, reader 220; GCC's manual, the common function and variable
%% attributes): each a note of the item's scan (ccl_gattr_note/1), the qualifier gattr(G) of the declarator's type where an asm
%% label stands (ccl_add_gattr/3), which the lowering spells -- `define weak', `extern_weak', an alias, a section. They were
%% read and dropped, and each met the link: a weak declaration that nothing defines, an alias's name, a section's placement
ccl_gattr_take(T0, T) :- ( nb_current('$ccl_gattrs', Own) -> true ; Own = [] ), ( nb_current('$ccl_gattrs_spec', Spec) -> true ; Spec = [] ),
    b_setval('$ccl_gattrs', []), append(Spec, Own, Gs00), ccl_dst_gattrs(T0, Gs00, Gs0), ccl_gattrs_kept(T0, Gs0, Gs), ( Gs \== [] -> ccl_add_gattrs(Gs, T0, T) ; T = T0 ).   % the specifiers' for each declarator, and its own
%% ... AND A MEMBER FUNCTION'S (1.6.111): the specifiers' and the declarator's, then its own after its qualifiers, as its marks are
%% taken (ccl_init_take_own/2) -- `void log(const char *f, ...) __attribute__((format(printf, 2, 3)));' in a class holds its calls'
%% formats to the attribute, the object's place the first; they were read and dropped
ccl_gattr_take_own(T0, T) :- ( nb_current('$ccl_gattrs', Own0) -> true ; Own0 = [] ), b_setval('$ccl_gattrs', []), ccl_gattrs_kept(T0, Own0, Own), ( Own \== [] -> ccl_add_gattrs(Own, T0, T) ; T = T0 ).
%% IN C++ GNU'S deprecated IS A FUNCTION'S ALONE (1.6.170): the note is kept on a function's declarator, for the lowering's
%% word of a call (ir_deprecated_use/3), and dropped from every other declarator -- an object's, a typedef's, a member's --
%% and at a tag, whose words C++ does not say yet; C keeps each (1.6.124, 1.6.125)
ccl_gattrs_kept(T0, Gs0, Gs) :- ccl_lang(cpp), \+ T0 = fn(_, _, _), memberchk(deprecated(_, _), Gs0), \+ ccl_dep_object, !, ccl_dep_notes_less(Gs0, Gs).
ccl_gattrs_kept(_, Gs, Gs).
%% ... AND AN OBJECT'S (1.6.181; clang's DiagnoseUseOfDecl): the note is kept on the declarator of a namespace's declaration and
%% of a block's that is no typedef, `__attribute__((deprecated)) int b3;', for the lowering's word of its use -- a block's
%% typedef's note made each object of the type deprecated, `'y' is deprecated'; a namespace's typedef's makes none
ccl_dep_object :- ( nb_current('$ccl_blockdecl', yes) -> nb_current('$ccl_blocksto', S), S \== typedef ; nb_current('$ccl_ext_sto', S), S \== off ).
ccl_dep_notes_less([], []).
ccl_dep_notes_less([G|Gs0], Gs) :- ( G = deprecated(_, _) -> Gs = Gs1 ; Gs = [G|Gs1] ), ccl_dep_notes_less(Gs0, Gs1).
%% ... with the member's name as written beside its format, `gattr(src(log, member))', which the call's tokens show where the
%% desugaring names the function `L.log.const_char_p', and whether it is static, whose attribute counts no object where the
%% desugaring passes one (the lowering's ir_fmt_member/6)
ccl_fmt_named(N, Ws, T0, T) :- ccl_lang(cpp), atom(N), ccl_gattr_of(T0, format(_, _, _)), !, ( memberchk(static, Ws) -> K = static ; K = member ), ccl_add_gattr(src(N, K), T0, T).
ccl_fmt_named(_, _, T, T).
ccl_add_gattrs([], T, T).
ccl_add_gattrs([G|Gs], T0, T) :- ccl_add_gattr(G, T0, T1), ccl_add_gattrs(Gs, T1, T).
%% CLANG'S address_space (1.6.196; clang's Language Extensions, Memory references to specified segments; TR 18037 5.1): the
%% attribute is a qualifier of the type that it stands on, `gattr(as(N))' -- among the specifiers their type's, after a `*' the
%% pointer's, after a declarator the declared type's, an array's its elements' --, which the lowering reads at x86-64's segments,
%% 256 for %gs, 257 for %fs and 258 for %ss (ir_seg_ptr/3). It was dropped: `*(long __seg_fs *) 0', the thread's own address,
%% read the flat address 0 and the program died. clang's errors of a function's type, of two spaces and of one that no target
%% has, and the warning of one written twice
ccl_as_note(N, L) :- ( N < 0 -> ccl_as_say(L, 'address space is negative', error) ; N > 8388580 -> ccl_as_say(L, 'address space is larger than the maximum supported (8388580)', error) ; memberchk(N, [270, 271]) -> ccl_refuse_line(L, ['address_space(', N, ')'])
    ;   ( nb_current('$ccl_as', As) -> true ; As = [] ), b_setval('$ccl_as', [a(N, L)|As]) ).
ccl_as_take(T0, T) :- nb_current('$ccl_as', As0), As0 = [_|_], !, b_setval('$ccl_as', []), reverse(As0, As), ccl_as_each(As, T0, T).
ccl_as_take(T, T).
ccl_as_each([], T, T).
ccl_as_each([a(N, L)|As], T0, T) :- ccl_as_put(N, L, T0, T1), ccl_as_each(As, T1, T).
ccl_as_put(N, L, arr(B, E0), arr(B, E)) :- !, ccl_as_put(N, L, E0, E).
ccl_as_put(N, L, T0, T) :- ( catch(ccl_resolve_type(T0, R), _, fail) -> true ; R = T0 ),
    (   R = fn(_, _, _) -> ccl_as_say(L, 'function type may not be qualified with an address space', error), T = T0
    ;   ccl_as_of(R, M) -> ( M == N -> ccl_as_say(L, 'multiple identical address spaces specified for type', ' [-Wduplicate-decl-specifier]') ; ccl_as_say(L, 'multiple address spaces specified for type', error) ), T = T0
    ;   ( memberchk(N, [256, 257, 258]), catch(pp_arch(x86_64), _, fail) -> G = yes ; G = no ), ccl_gnu_note(seg(none, G)), ccl_add_quals([gattr(as(N))], T0, T) ).
ccl_as_of(T, N) :- ( T = base(Q, _) ; T = ptr(Q, _) ), !, member(gattr(as(N)), Q), !.
ccl_as_of(arr(_, E), N) :- ( catch(ccl_resolve_type(E, R), _, fail) -> true ; R = E ), ccl_as_of(R, N).
ccl_as_say(L, W, K) :- ( ccl_prog_text -> ccl_here(F, _), ccl_gnu_note(w(F, L, W, K, 0-as)) ; true ).
%% ... AND AN OBJECT OF AN ADDRESS SPACE of its own (Sema::ActOnVariableDeclarator, CheckParameter, CheckFieldDecl): a block's of
%% automatic storage, a parameter and a member are errors, whose object lay in the stack with no word
ccl_as_object(T, L, K, N) :- ccl_as_mentioned(T), ccl_prog_text, ( catch(ccl_resolve_type(T, R), _, fail) -> ccl_as_of(R, _) ; fail ), ccl_as_object_word(K, W), !, ccl_here(F, _), ccl_gnu_note(w(F, L, W, error, N-as)).
ccl_as_object(_, _, _, _).
ccl_as_mentioned(base(Q, S)) :- !, ( memberchk(gattr(as(_)), Q) -> true ; S = [typedef(_)|_] ).
ccl_as_mentioned(ptr(Q, _)) :- !, memberchk(gattr(as(_)), Q).
ccl_as_mentioned(arr(_, E)) :- ccl_as_mentioned(E).
ccl_as_object_word(param, 'parameter may not be qualified with an address space').
ccl_as_object_word(field, 'field may not be qualified with an address space').
ccl_as_object_word(local, 'automatic variable qualified with an address space') :- ccl_in_block, ( nb_current('$ccl_blocksto', S) -> \+ memberchk(S, [static, extern, typedef, thread, static_thread]) ; true ).
%% IN C++ TOO SINCE 1.6.196, in the text of the program and of its own headers: `[[nodiscard]]', `[[deprecated]]' and GNU's
%% warn_unused_result were read and dropped. A library's stay so
ccl_attr_said :- ( ccl_lang(c) -> true ; ccl_prog_text ).
ccl_gattr_note(G) :- ( nb_current('$ccl_gattrs', Gs) -> true ; Gs = [] ), ( memberchk(G, Gs) -> true ; b_setval('$ccl_gattrs', [G|Gs]) ).
%% GCC'S `format' ON A FUNCTION (1.6.109; GCC's manual, the common function attributes): `format(printf, 2, 3)', the archetype and
%% the places of the format and of its first argument, the qualifier gattr(format(Kind, F, A)) of the result (ccl_add_gattr/3), which
%% the lowering holds a call's format to (ir_fmt_fn/4), the program's functions' and the C library's -- glibc's dprintf, syslog, err
ccl_format_kind(K0, K) :- memberchk(K0-K, [printf-printf, '__printf__'-printf, gnu_printf-printf, '__gnu_printf__'-printf, scanf-scanf, '__scanf__'-scanf, gnu_scanf-scanf, '__gnu_scanf__'-scanf]), !.
ccl_gattr_word(alias, alias).   ccl_gattr_word('__alias__', alias).   ccl_gattr_word(section, section).   ccl_gattr_word('__section__', section).
%% ... AND `ifunc("resolver")', `weakref("target")', `visibility("hidden")' AND `tls_model("initial-exec")' (1.6.196; GCC's manual,
%% the common function and variable attributes), and the three that take no argument, GCC's `naked' and `weakref' and clang's
%% `internal_linkage': each the declarator's gattr(K(Name)) or gattr(K), which the lowering spells as LLVM's own word --
%% `@f = ifunc', the target's symbol, `hidden', `thread_local(initialexec)', `naked', `internal' (ir_gattr_any/3). They were read
%% and dropped: an ifunc and a weakref met the link, a hidden name was exported, a naked function had a prologue. In a C++
%% library header's read they are dropped still: libc++ writes `hidden' on each of its functions, whose copies are
%% `linkonce_odr' in every unit
ccl_gattr_word(ifunc, ifunc).   ccl_gattr_word('__ifunc__', ifunc).   ccl_gattr_word(weakref, weakref).   ccl_gattr_word('__weakref__', weakref).
ccl_gattr_word(visibility, visibility).   ccl_gattr_word('__visibility__', visibility).   ccl_gattr_word(tls_model, tls_model).   ccl_gattr_word('__tls_model__', tls_model).
ccl_sym_word(naked, naked).   ccl_sym_word('__naked__', naked).   ccl_sym_word(weakref, weakref).   ccl_sym_word('__weakref__', weakref).
ccl_sym_word(overloadable, overloadable).   ccl_sym_word('__overloadable__', overloadable).
ccl_sym_word(internal_linkage, internal_linkage).   ccl_sym_word('__internal_linkage__', internal_linkage).
%% GCC'S `nothrow' ON A FUNCTION IN C++ (1.6.196; GCC's manual, the common function attributes; clang's canThrow): the function's
%% name is noted as a noexcept one's is, `noexcept(f())' is true and its call no invoke; a member's is among its qualifiers. It
%% was dropped, and `noexcept(f())' false. A later declaration of the name with neither the attribute nor a
%% noexcept-specifier is clang's `'f' is missing exception specification '__attribute__((nothrow))'', a warning, with the note of
%% the first ('$ccl_nothrows', N-Line; a member's name with its class)
ccl_nothrow_here :- ccl_lang(cpp), ( nb_current('$ccl_gattrs', Own), memberchk(nothrow, Own) ; nb_current('$ccl_gattrs_spec', Spec), memberchk(nothrow, Spec) ), !.
ccl_nothrow_quals(Qs0, Qs) :- ( ccl_nothrow_here, \+ memberchk(noexcept, Qs0) -> Qs = [noexcept|Qs0] ; Qs = Qs0 ).
ccl_nothrow_mark(L, N0, fn(_, Ps, _)) :- ccl_lang(cpp), ccl_prog_text, !, ccl_nothrow_key(N0, Ps, N),
    (   ccl_nothrow_here -> ( atom(N0) -> ccl_set_add('$ccl_nxs', N0) ; true ), ccl_nothrow_noted(N, L)
    ;   ccl_nx_flag(no) -> ccl_nothrow_missing(N, L) ; true ).
ccl_nothrow_mark(_, _, _).
%% ... a declaration's name with its parameters' types, so that an overload is no declaration of it
ccl_nothrow_key(N, Ps, k(N, Ts)) :- findall(T, ( member(P, Ps), ( P = param(T, _) ; P = param(T, _, _) ) ), Ts).
ccl_nothrow_qual(L, N, Ps, Ret, Qs0, Qs) :- ( ccl_gattr_of(Ret, nothrow) -> ( memberchk(noexcept, Qs0) -> Qs = Qs0 ; Qs = [noexcept|Qs0] ), ccl_nothrow_member(N, Ps, L) ; Qs = Qs0 ).
%% ... a constructor's, whose attributes stand before its name or after its parameters
ccl_nothrow_prefix(Qs0, Qs) :- ( ccl_dep_mark(G), memberchk(nothrow, G) -> Qs = [noexcept|Qs0], findall(X, ( member(X, G), X \== nothrow ), G1), b_setval('$ccl_gattrs', G1) ; Qs = Qs0 ).
ccl_nothrow_member(N, Ps, L) :- ( ccl_current_class(C) -> ccl_nothrow_key(scoped([C], N), Ps, K), ccl_nothrow_noted(K, L) ; true ).
ccl_nothrow_noted(N, L) :- ( nb_current('$ccl_nothrows', Ns) -> true ; Ns = [] ), ccl_here(F, _), ( memberchk(N-_, Ns) -> true ; nb_setval('$ccl_nothrows', [N-at(F, L)|Ns]) ).
ccl_nothrow_missing(K, L) :- nb_current('$ccl_nothrows', Ns), memberchk(K-at(F0, L0), Ns), !, K = k(N, _), ( N = scoped(_, D) -> true ; D = N ), atomic_list_concat(['\'', D, '\' is missing exception specification \'__attribute__((nothrow))\''], W), ccl_say_note(L, W, ' [-Wmissing-exception-spec]', [n(F0, L0, 'previous declaration is here')]).
ccl_nothrow_missing(_, _).
%% A CALLING CONVENTION (1.6.196; GCC's manual, x86 Function Attributes: ms_abi, sysv_abi; clang's: regcall, vectorcall,
%% preserve_most, preserve_all, preserve_none, swiftcall, swiftasynccall, aarch64_vector_pcs) is the function type's: gattr(cc(K)) on
%% the result of the declarator's function, or of the function that its pointer names (ccl_add_gattr/3), which the lowering
%% writes at the definition, the declaration and each call (ir_cc_word/2). They were dropped, and an ms_abi function read its first
%% argument from rdi. A regcall function's symbol in C is `__regcall3__f' (ccl_weakref_note/0)
ccl_cc_word(W, K) :- ( atom_concat('__', W1, W), atom_concat(K, '__', W1) -> true ; K = W ), memberchk(K, [ms_abi, sysv_abi, regcall, vectorcall, preserve_most, preserve_all, preserve_none, swiftcall, swiftasynccall, aarch64_vector_pcs]).
ccl_cc_gnu(K) :- memberchk(K, [ms_abi, sysv_abi, regcall]).
ccl_sym_scoped(G, W) :- memberchk(W, [no_destroy, '__no_destroy__', always_destroy, '__always_destroy__']), !, ccl_lang(cpp), memberchk(G, [clang, '_Clang']).
ccl_sym_scoped(G, W) :- memberchk(W, [nothrow, '__nothrow__']), !, ccl_lang(cpp), memberchk(G, [gnu, '__gnu__']).
ccl_sym_scoped(G, W) :- ccl_cc_word(W, K), !, ( memberchk(G, [gnu, '__gnu__']) -> ccl_cc_gnu(K) ; memberchk(G, [clang, '_Clang']), \+ ccl_cc_gnu(K) ).
ccl_sym_scoped(G, W) :- ( memberchk(G, [gnu, '__gnu__']) -> ( memberchk(W, [weak, '__weak__']) -> true ; ccl_gattr_word(W, _) -> true ; ccl_sym_word(W, K), \+ memberchk(K, [internal_linkage, overloadable]) ) ; memberchk(G, [clang, '_Clang']), ccl_sym_word(W, K), memberchk(K, [internal_linkage, overloadable]) ), !.
%% ... A WEAKREF'S NAME STANDS FOR ITS TARGET'S SYMBOL (1.6.196; GCC's manual: `static int x() __attribute__ ((weakref ("y")));',
%% or `weakref, alias("y")'), so it is the declarator's asm label too (ccl_asm_take/3), and the declaration of a symbol that no
%% other name of the unit asks is `extern_weak' (ir_note_extern/2): a call of the name was an undefined reference at the link
ccl_weakref_note :- ( nb_current('$ccl_gattrs', Own) -> true ; Own = [] ), ( nb_current('$ccl_gattrs_spec', Spec) -> true ; Spec = [] ), ( Own \== [] ; Spec \== [] ), !,
    (   ( member(weakref(S), Own) ; member(weakref(S), Spec) ) -> ccl_sym_label(S)
    ;   append(Own, Spec, Gs), memberchk(weakref, Gs), member(alias(S), Gs) -> ccl_sym_label(S), findall(G, ( member(G, Gs), G \== weakref, G \= alias(_) ), Gs1), b_setval('$ccl_gattrs', [weakref(S)|Gs1]), b_setval('$ccl_gattrs_spec', [])
    ;   true ).
ccl_weakref_note.
ccl_sym_label(S0) :- ( catch(pp_os(darwin), _, fail) -> atom_concat('_', S0, S) ; S = S0 ), nb_setval('$ccl_asm', S).   % a label is the symbol itself, a Mach-O name's underscore in it
%% ... a member's, a parameter's and a type name's, whose declarators take no other note: the one noted since G0
ccl_cc_take(G0, T0, T) :- ( nb_current('$ccl_gattrs', G) -> true ; G = [] ), ( nb_current('$ccl_gattrs_spec', Sp), G0 == [] -> true ; Sp = [] ),
    ( ( member(cc(K), G), \+ memberchk(cc(K), G0) ; member(cc(K), Sp) ) -> ccl_add_gattr(cc(K), T0, T) ; T = T0 ).
%% ... a function declared again with none takes the convention of its earlier declaration, as clang gives it (Sema's
%% MergeFunctionDecl): `int pm(int) __attribute__((preserve_most)); int pm(int a) { return a; }'
ccl_cc_inherit(N, T0, T) :- T0 = fn(R, _, _), atom(N), ccl_prog_text, \+ ccl_gattr_of(R, cc(_)), catch(ccl_gdeclared(N, P), _, fail), nonvar(P), P = fn(PR, _, _), ccl_gattr_of(PR, cc(K)), !, ccl_add_gattr(cc(K), T0, T).
ccl_cc_inherit(_, T, T).
ccl_regcall_note(N, T) :- ccl_regcall_sym(N, T, S), \+ ( nb_current('$ccl_asm', A), A \== none ), !, nb_setval('$ccl_asm', S).
ccl_regcall_note(_, _).
ccl_regcall_def(N, T0, T) :- ( ccl_regcall_sym(N, T0, S) -> ccl_add_asm(N, S, T0, T) ; T = T0 ).
ccl_regcall_sym(N, fn(_, _, _), S) :- atom(N), ccl_lang(c), ( nb_current('$ccl_gattrs', Own), memberchk(cc(regcall), Own) ; nb_current('$ccl_gattrs_spec', Spec), memberchk(cc(regcall), Spec) ), !,
    atom_concat('__regcall3__', N, S0), ( catch(pp_os(darwin), _, fail) -> atom_concat('_', S0, S) ; S = S0 ).
%% ... CLANG'S internal_linkage IN C++ (1.6.196) is `static' at a namespace's scope: the name's symbol is of internal linkage,
%% `_ZL3ilkv'; a member's keeps its name (the lowering's `internal')
ccl_intlink_sto(none, static) :- ccl_lang(cpp), nb_current('$ccl_gattrs_spec', Gs), memberchk(internal_linkage, Gs), !.
ccl_intlink_sto(S, S).
ccl_sym_here(K) :- ( ccl_lang(c) -> true ; memberchk(K, [alias, section]) -> true ; ccl_prog_text ).
%% GCC'S `constructor' AND `destructor' ON A FUNCTION (1.6.8): the specifiers' and the declarator's own, the qualifier
%% gnu_init(K, Prio) on its result (ccl_add_init/4), which the lowering asks of the function's definition and of its
%% declarations (ir_inits_note/3); on what is no function, dropped, as clang drops it with a warning
ccl_init_take(T0, T) :- ( nb_current('$ccl_inits', i(Own)) -> true ; Own = [] ), ( nb_current('$ccl_inits_spec', i(Spec)) -> true ; Spec = [] ),
    b_setval('$ccl_inits', i([])), append(Spec, Own, Is),
    (   Is \== [], T0 = fn(R0, Ps, V) -> ccl_add_inits(Is, R0, R), T = fn(R, Ps, V)
    ;   nonvar(T0), T0 = ptr(Q, F0), nonvar(F0), F0 = fn(R0, Ps, V), findall(noreturn(L), member(noreturn(L), Is), Ns), Ns \== [] -> ccl_add_inits(Ns, R0, R), T = ptr(Q, fn(R, Ps, V))   % GCC's `noreturn' on a pointer to a function is its pointee's (1.6.129): `void (*die)(int) __attribute__((noreturn));' -- the mark was dropped, and a call through the pointer went on
    ;   T = T0 ).
%% ... AND A MEMBER FUNCTION'S MARKS AFTER ITS QUALIFIERS (1.6.26): `int g() __attribute__((unavailable));' in a class has
%% its attribute after the declarator, where the member's read had taken the marks -- its own alone are taken again, the
%% specifiers' were the first take's. IN C++ AN UNAVAILABLE MARK NAMES ITS FUNCTION, `unavailable(L, M, g)': a member's and
%% an overload's callee is the desugaring's name, `S.g.0', `g.int', and the words name the function as declared
ccl_init_take_own(T0, T) :- ( nb_current('$ccl_inits', i(Own)) -> true ; Own = [] ), b_setval('$ccl_inits', i([])),
    ( Own \== [], T0 = fn(R0, Ps, V) -> ccl_add_inits(Own, R0, R), T = fn(R, Ps, V) ; T = T0 ).
ccl_unavailable_named(N, fn(base(Q, B), Ps, V), fn(base([unavailable(L, M, N)|Q0], B), Ps, V)) :- ccl_lang(cpp), atom(N), select(unavailable(L, M), Q, Q0), !.
ccl_unavailable_named(_, T, T).
ccl_add_inits([], R, R).
ccl_add_inits([init(K, P, _)|Is], R0, R) :- ccl_add_init(K, P, R0, R1), ccl_add_inits(Is, R1, R).
ccl_add_inits([noreturn(_)|Is], R0, R) :- ccl_add_noreturn(R0, R1), ccl_add_inits(Is, R1, R).   % a function that does not return (1.6.15)
ccl_add_inits([unavailable(L, M)|Is], R0, R) :- ( R0 = base(Q, B) -> R1 = base([unavailable(L, M)|Q], B) ; R1 = R0 ), ccl_add_inits(Is, R1, R).   % ... one marked unavailable (1.6.25)
ccl_add_inits([error_attr(M)|Is], R0, R) :- ( R0 = base(Q, B) -> R1 = base([error_attr(M)|Q], B) ; R1 = R0 ), ccl_add_inits(Is, R1, R).   % ... and GCC's error (1.6.29)
%% GCC'S `cleanup' ON A BLOCK'S OBJECT (1.6.8): the declarator's own note, or the specifiers', taken before the initializer
%% and kept, with the declarator's name, in the declaration's list after it (ccl_cleanups_put/3), which the declaration
%% makes its defers of (ccl_cleanup_decl/2); a declaration inside the initializer has its own, so the list and the
%% specifiers' note are saved around it
ccl_cleanup_take(C) :-
    ( nb_current('$ccl_cleanup', cl(C0)), C0 = c(_, _) -> C = C0 ; nb_current('$ccl_cleanup_spec', cl(C1)), C1 = c(_, _) -> C = C1 ; C = none ),
    b_setval('$ccl_cleanup', cl(none)).
ccl_cleanups_saved(s(L0, S0)) :- ( nb_current('$ccl_cleanups', cs(L0)) -> true ; L0 = [] ), ( nb_current('$ccl_cleanup_spec', S0) -> true ; S0 = cl(none) ).
ccl_cleanups_put(s(L0, S0), N, C) :- append(L0, [N-C], L1), b_setval('$ccl_cleanups', cs(L1)), b_setval('$ccl_cleanup_spec', S0).
%% C++26's PLACEHOLDER `_' ([basic.scope.scope]/5, __cpp_placeholder_variables): a second `_' declared in the same
%% block is a variable of its own and may not be named -- so it is renamed here (`_$2' ...), where the first keeps
%% its name and a use of `_' finds it, as C++ allows only while there is one
ccl_placeholder('_', N) :- ccl_lang(cpp), ccl_locals([F|_]), memberchk('_'-_, F), !, ccl_gensym('_$', N).
ccl_placeholder(N, N).
%% `T a[] = { ... }' and `char s[] = "..."' TAKE THEIR BOUND FROM THE INITIALIZER AT THE READ (C 6.7.9/22), so the
%% symbol table has it and `sizeof a' is right -- the lowering sized the emitted type this way (ir_sized_type) and
%% the table kept `none', so a global's sizeof was 0; a braced list counts its top-level items (brace elision
%% into a nested array is not counted; a nested list is one item)
ccl_sized_by_init(arr(none, E), init(Items), arr(none, E)) :- member(item(_, pack(_)), Items), !.   % an initializer holding a PACK EXPANSION sizes nothing here (0.104): its length is the instantiation's, and the desugaring sizes the array once the pack is expanded (cpp_size_by_init) -- libc++'s `constexpr _CCC __type_kinds[] = {_StrongOrd, __type_to_enum<_Ts>()...};' had read as two elements whatever the pack held
ccl_sized_by_init(arr(none, E), init(Items0), arr(int(K), E)) :- !, ( catch(ccl_arr_elide(Items0, E, Items), _, fail) -> true ; Items = Items0 ), ccl_init_bound(Items, 0, 0, K).   % a designator `[i] =' moves the position (C 6.7.9/17): the bound is one past the highest; an element that is a record or an array takes the items that it needs (0.310, ccl_arr_elide/3), where `T[] = {"color", 0, "margin", 1}' had 4 elements
ccl_sized_by_init(arr(none, E), W, arr(int(K), E)) :- ( W = str(S) ; W = u8str(S) ), !, length(S, K0), K is K0 + 1.   % a narrow literal and C23's or C++20's u8 one (0.196): a byte per element
ccl_sized_by_init(arr(none, E), W, arr(int(K), E)) :- ( W = wstr(S) ; W = u32str(S) ), !, ccl_utf8_count(S, K0), K is K0 + 1.   % `wchar_t a[] = L"..."': one element per code point (the body is UTF-8 bytes; 0.99)
ccl_sized_by_init(arr(none, E), u16str(S), arr(int(K), E)) :- !, ccl_utf16_count(S, K0), K is K0 + 1.   % `char16_t a[] = u"..."': one element per UTF-16 unit, a code point past U+FFFF two (0.112)
ccl_sized_by_init(T, _, T).
%% AN ARRAY OF NO BOUND TAKES THE BOUND OF ITS NAME'S EARLIER DECLARATION AT FILE SCOPE (0.310; C17 6.2.7/3-4, the
%% composite type of `T[N]' and `T[]' is `T[N]'; clang++ takes it so in C++): `extern const css_prop T[CSS_NPROPS];' in a
%% header and `const css_prop T[] = {...};' in its file are one array of CSS_NPROPS elements, and a row past them is
%% excess, refused (ir_gitems/5) -- the initializer gave the bound, and the table was one row longer than the header said
%% with no word; a tentative `T[2];' before `T[] = {...}' alike. A later declaration with another bound is not refused
%% (Not done)
ccl_prior_bound(N, arr(none, E), arr(B, E)) :- \+ ccl_in_block, atom(N), catch(ccl_gdeclared(N, T0), _, fail),
    catch(ccl_resolve_type(T0, arr(B, _)), _, fail), B \== none, !.
ccl_prior_bound(_, T, T).
ccl_utf16_count([], 0).
ccl_utf16_count([C|Cs], K) :- ccl_utf16_count(Cs, K0), ( C >= 240 -> K is K0 + 2 ; ( C < 128 ; C >= 192 ) -> K is K0 + 1 ; K = K0 ).   % a 4-byte UTF-8 sequence is a surrogate PAIR
ccl_utf8_count([], 0).
ccl_utf8_count([C|Cs], K) :- ccl_utf8_count(Cs, K0), ( ( C < 128 ; C >= 192 ) -> K is K0 + 1 ; K = K0 ).
ccl_init_bound([], _, K, K).
ccl_init_bound([item(Ds, _)|Is], P0, K0, K) :-
    ( Ds = [at(E)|_], ccl_const_eval(E, I) -> P = I ; P = P0 ), P1 is P + 1, K1 is max(K0, P1), ccl_init_bound(Is, P1, K1, K).
%% THE INITIALIZER OF A STATIC DATA MEMBER DEFINED OUT OF ITS CLASS IS IN THE CLASS'S SCOPE (1.6.196; [basic.lookup.unqual]/9): `int M::g =
%% f();' over M's static f, before the file's `int f(int)', was `use of undeclared identifier 'f'', the use noted as one that no
%% declaration precedes (ccl_use_known/1); the class's names stand while it is read, as while a member function's body is
ccl_var_init_in(N, T0, Init) --> { N = scoped(_, _), ccl_cls_enter_fn(N, O), O \== keep }, !, ( ccl_var_init_fn(T0, Init) -> { ccl_cls_leave(O) } ; { ccl_cls_leave(O), fail } ).
ccl_var_init_in(_, T0, Init) --> ccl_var_init_fn(T0, Init).
ccl_var_init_fn(T0, Init) --> ccl_cpp, { T0 = fn(_, _, _) }, ccl_p('='), ( ccl_kw(delete), !, ccl_delete_reason(Init) ; ccl_kw(default), { Init = default } ), !.   % f(...) = delete; f(...) = delete("why");
ccl_var_init_fn(T0, E) --> ccl_cpp, { ccl_auto_placeholder(T0) }, ccl_peek(p, '{'), ccl_initializer(init([item([], E)])), !.   % `auto x{e}' DEDUCES FROM ITS ONE ITEM ([dcl.type.auto.deduct]/4, C++17; 0.206), read as `auto x = e': it was init(Items), as `auto x = {e}' is, which deduces an initializer_list, and the desugaring could not tell them apart
ccl_var_init_fn(T0, paren(E)) --> ccl_cpp, { T0 = base(Q, [auto]), memberchk(decltype_auto, Q) }, ccl_p('='), ccl_p('('), ccl_expr(E), ccl_p(')'), ( ccl_peek(p, ';') ; ccl_peek(p, ',') ), { ccl_paren_matters(E) }, !.
ccl_var_init_fn(_, Init) --> ccl_var_init(Init).
%% `decltype(auto) d = (o);' IS `decltype((o)) d = o;' (1.6.196; [dcl.type.auto.deduct]/5: the type is that of decltype of the
%% initializer, whose parentheses are its own): the parentheses of a name or of a member's access make the object a reference, and
%% were lost, so that d was a copy, with no word
ccl_paren_auto(paren(E), E, base(Q0, [auto]), base(Q, [decltype(paren(E))])) :- !, ( select(decltype_auto, Q0, Q) -> true ; Q = Q0 ).
ccl_paren_auto(I, I, T, T).
%% a declarator's type that is a placeholder, `auto', `const auto &', `auto *' -- never `decltype(auto)' (0.206)
ccl_auto_placeholder(base(Q, [auto])) :- !, \+ memberchk(decltype_auto, Q).
ccl_auto_placeholder(T) :- ( T = ref(_, X) ; T = rref(_, X) ; T = ptr(_, X) ), !, ccl_auto_placeholder(X).
ccl_fn_quals(T0, T) --> ccl_cpp, { T0 = fn(_, _, _) }, !, ccl_method_quals(Qs), { ccl_free_quals_refuse(Qs), ccl_abom_note(Qs), ccl_trailing_ret(any, T0, Qs, T),   % a prototype's noexcept, throw(), attributes, and its trailing return type
    ( memberchk(requires(R), Qs) -> nb_setval('$ccl_ptreq', R) ; nb_setval('$ccl_ptreq', none) ) }.   % ... and its trailing requires-clause, its template's head's (ccl_take_treq/4, 0.205)
ccl_fn_quals(T, T) --> [].
%% A FREE FUNCTION'S PROTOTYPE WITH A METHOD'S QUALIFIERS (1.6.150; [dcl.fct]/6): `int f() const;' and `int g() &;' at namespace
%% scope are clang++'s `non-member function cannot have 'const' qualifier' and `... '&' qualifier', as a definition's are since
%% 1.6.146 (cpp_free_specs_check/2); a typedef's, `typedef int F() const;', is the abominable function type, a qualified name's
%% a member's, an explicit instantiation's among them, and a library's read is not asked
ccl_free_quals_refuse(Qs) :-
    (   nb_current('$ccl_ext_sto', S), S \== off, S \== typedef, \+ nb_current('$ccl_lib_unit', yes), nb_current('$ccl_ptname', N), atom(N),   % no member's, `template int Box<int>::add(int, int) const;'
        findall(W, ( member(W, [const, volatile]), memberchk(W, Qs) ; member(refq(K), Qs), ( K == rvalue -> W = '&&' ; W = '&' ) ), Ws), Ws \== []
    ->  atomic_list_concat(Ws, ' ', Q), ccl_refuse(['non-member function cannot have ''', Q, ''' qualifier'])
    ;   true ).
%% AN ABOMINABLE FUNCTION TYPE'S QUALIFIERS ARE ITS NAME'S (1.6.152; [dcl.fct]/6, /10): `typedef int F() const;' and `using H = int()
%% const &;' keep `const' and `&' beside the name, '$ccl_abom' [Name-Quals ...], and a member declared by the name, `F m;', is the
%% method `int m() const;' (the member's rule, ccl_fn_typedef/3); the read dropped them, and `F m;' was a data member, a pointer
ccl_abom_quals(Qs, AQs) :- findall(Q, ( member(Q, Qs), ( memberchk(Q, [const, volatile]) -> true ; Q = refq(_) ) ), AQs).
ccl_abom_note(Qs) :- ( nb_current('$ccl_ptname', N), atom(N), ccl_abom_quals(Qs, AQs), AQs \== [] -> ccl_abom_put(N, AQs) ; true ).
ccl_abom_put(N, AQs) :- ( nb_current('$ccl_abom', L0) -> true ; L0 = [] ), nb_setval('$ccl_abom', [N-AQs|L0]).
ccl_abom_alias(N) :- ( nb_current('$ccl_alias_abom', AQs), AQs \== [] -> ccl_abom_put(N, AQs), nb_setval('$ccl_alias_abom', []) ; true ).
ccl_fn_typedef(base([], [typedef(N)]), T, AQs) :- atom(N), catch(ccl_typedef_of(N, T0), _, fail), nonvar(T0),
    ( T0 = fn(_, _, _) -> T = T0, ( nb_current('$ccl_abom', L), memberchk(N-AQs0, L) -> AQs = AQs0 ; AQs = [] ) ; ccl_fn_typedef(T0, T, AQs) ).
%% A FREE FUNCTION'S TRAILING RETURN TYPE ([dcl.fct]/2; 0.110): `auto f(int) -> long' is a function returning long. A
%% PROTOTYPE takes it whatever it is (nothing else says what the function returns); a DEFINITION takes it too, a
%% `decltype' over the parameters among them (0.127), unless it names `auto' (`decltype(auto)', deduced from the first
%% return as before). The definition took a decltype result for the first return's type, DECAYED: `auto first(V &v) ->
%% decltype(v[0])' returned an int, and `first(v) = 10' wrote into a temporary; and its SFINAE was lost -- `template
%% <class T> auto call(const T &t, int) -> decltype(t.foo())' stayed a candidate for an int and its body was refused. The
%% desugaring resolves such a result with the parameters declared, as a member's (cpp_with_params, cpp_decltype_ret/3)
ccl_trailing_ret(How, fn(R0, Ps, V), Qs, fn(R, Ps, V)) :- R0 = base(_, [auto]), memberchk(trailing(T), Qs),
    ( How == any -> true ; \+ ccl_mentions_auto(T) -> true ; ccl_auto_shape(T) ), !, R = T.   % ... and a trailing `decltype(auto)', `auto &' or `auto &&' (0.132): the deduction its form says, where the definition kept the plain `auto' before it
ccl_trailing_ret(_, T, _, T).
ccl_mentions_auto(T) :- compound(T), ( T = base(_, [auto]) -> true ; T =.. [_|As], member(A, As), ccl_mentions_auto(A) ), !.
ccl_auto_shape(base(_, [auto])).
ccl_auto_shape(ref(_, base(_, [auto]))).
ccl_auto_shape(rref(_, base(_, [auto]))).
%% static_assert(e, "msg") and static_assert(e): an item, a member, a statement -- static_assert(L, E, Msg | none)
ccl_static_assert(L, E, M) --> ccl_p('('), ccl_assign_expr(E0), ( ccl_p(','), !, ccl_assign_expr(M) ; { M = none } ), ccl_p(')'), ccl_p(';'), { ( ccl_cpp_undecl(E0, UN) -> ccl_here(UF, _), ccl_refuse_on(UF, L, ['use of undeclared identifier \'', UN, '\'']), E = int(1) ; ccl_cpp_sure(L, E0, ['static assertion expression is not an integral constant expression']) -> E = int(1) ; ccl_cf(E0, E), ccl_c_const_note(L, E, ['static assertion expression is not an integral constant expression']) ), ccl_comma_notes(L, E), ccl_cpp_ub_check(L, E, ['static assertion expression is not an integral constant expression']), ccl_assert_holds(L, E, M) }.
%% A STATIC ASSERTION IS CHECKED WHERE IT FOLDS: the item was read and dropped by every pass, so a false one
%% passed. What does not fold is not checked (a template's `is_x<T>::value' before its instantiation), and
%% nothing here says it was -- the constants a C23 `constexpr' declares fold, and so do the enumerators.
%% ... AND IN C ONE THAT DOES NOT FOLD IS REFUSED (0.257; C17 6.7.10/2: the expression is an integer constant expression), in
%% clang's words: `int n = 1; _Static_assert(n == 1, "")' was taken, where clang refuses it.
ccl_assert_holds(L, E, M) :- ccl_lang(c), once(ccl_const_eval(E, V)), V =:= 0, !, ccl_here(F, _), ccl_assert_text(M, Text), dr_assert_note(E, L, Text), ccl_rc_throw(error(static_assert_failed(Text), here(F, L))).   % IN C ONLY: a C++ template may write `static_assert(false, ...)' in a branch no instantiation takes, which C++23 allows and this reader would refuse at the read
ccl_assert_holds(L, E, _) :- nb_setval('$ccl_undecl_line', L), ( catch(( ccl_prog_text -> ccl_undecl_attr(E) ; ccl_undecl_operand(E) ), X, ( nb_setval('$ccl_undecl_line', none), throw(X) )) -> true ; true ), nb_setval('$ccl_undecl_line', none), fail.   % an undeclared name in an operand's type (1.6.183, ccl_undecl_operand/1)
ccl_assert_holds(_, E, _) :- ccl_sz_bad(E), !.
ccl_assert_holds(L, E, _) :- ccl_lang(c), \+ once(ccl_const_eval(E, _)), !, ccl_here(F, _), ( ccl_rc_on, nb_getval('$ccl_soft', Sf), member(error(refusal(_, here(F0, L0)), _), Sf), F0 == F, L0 == L -> true ; ccl_rc_throw(error(static_assert_unfolded, here(F, L))) ).   % ... an undeclared name's error of its line said already (1.6.196)
ccl_assert_holds(_, _, _).
ccl_assert_text(none, '') :- !.
ccl_assert_text(str(Cs), T) :- !, atom_codes(T, Cs).
ccl_assert_text(M, M).
ccl_word(W) --> [tok(K, W, _)], { K == kw ; K == id }, !.
ccl_var_init(Init) --> ccl_p('='), !, ccl_initializer(Init).
ccl_var_init(ctor(As)) --> ccl_cpp, ccl_p('('), !, ccl_args(As), ccl_p(')').           % C++: T x(args), direct initialization
ccl_var_init(Init) --> ccl_cpp, ccl_peek(p, '{'), !, ccl_initializer(Init).            % T x{args}
ccl_var_init(none) --> [].

ccl_declarator(Env, Base, Name, Type) --> ccl_decl_syntax(Env, D), { ccl_mk_type(D, Base, Name, Type), ccl_use_pend(Name) }.   % in scope after its declarator (C17 6.2.1/7; 1.1.2, ccl_use_pend/1)
%% the tie after a declarator: `x tie y', x lives within y (owner's rule;
%% the check's business, library(ccl_check)) -- on a variable, a struct
%% member (tied to an earlier member), a parameter (to an earlier parameter),
%% a function (its result to a parameter), and after `name := expr'. `tie' is
%% a CONTEXTUAL word, read only here and only before a name: it is no keyword
%% (the lexers give it as an identifier), so `std::tie' and any C name `tie'
%% stay what they are. The owner's spelling since 0.109; it was `<*>' before.
ccl_tie(T0, T) --> ccl_id(tie), ccl_id(Y), !, { ccl_add_tie(Y, T0, T) }.
ccl_tie(T0, T) --> ccl_cpp, ccl_id(tie), ccl_kw(this), !, { ccl_add_tie(this, T0, T) }.   % C++: A MEMBER FUNCTION'S RESULT TIED TO ITS OBJECT, `int *begin() tie this' (1.6.129): `this' is the parameter that the desugaring gives the function
ccl_tie(T, T) --> [].
ccl_tie_name(Y) --> ccl_id(tie), ccl_id(Y), !.
ccl_tie_name(none) --> [].
ccl_abstract_or_declarator(Env, Base, Name, Type) --> ccl_decl_syntax(Env, D), !, { ccl_mk_type(D, Base, Name, Type), ccl_use_pend(Name) }.   % a parameter too (1.1.2)
ccl_abstract_or_declarator(_, Base, anon, Base) --> [].

ccl_decl_syntax(Env, decl(Ptrs, Direct, Sfx)) --> ccl_pointers(Ptrs), ccl_direct(Env, Direct), ccl_declid_attrs(Direct), ccl_suffixes(Env, Sfx0),
    ccl_memptr_quals(Ptrs, Direct, Sfx0, Sfx1), { ccl_own_fn_nx(Direct, Sfx1, Sfx) }, { Direct \== none ; Ptrs \== [] ; Sfx \== [] }.
%% THE ATTRIBUTES OF A DECLARED NAME (1.6.196; C23 6.7.7.1, [dcl.decl.general]/4: a declarator-id attribute-specifier-seq): `int a
%% [[maybe_unused]] [3];', `int g [[gnu::noinline]] (int x)', `int m [[maybe_unused]] : 3;' -- before a bracket, a parenthesis or a
%% colon they were a syntax error; before `;' or `=' the declarator's own rule read them
ccl_declid_attrs(name(_)) --> ccl_peek_brackets, !, ccl_p('['), ccl_p('['), ccl_skip_attr, ccl_declid_attrs(name(_)).
ccl_declid_attrs(_) --> [].
ccl_peek_brackets(S, S) :- S = [tok(p, '[', _), tok(p, '[', _)|_].
%% THE BRACKETS AT A TYPE'S PLACE (1.6.196; C23 6.7.12.1/7, [dcl.type.general], clang's Sema::ProcessTypeAttributes): after a type
%% specifier, a `*' or `&', a parameter list and a bound, `int * [[gnu::unused]] p;', `int f(int) [[gnu::cold]];', the list is the
%% type's, not the declaration's. An attribute that is no type's is clang's `attribute 'gnu::unused' ignored, because it cannot be
%% applied to a type', a warning, or `'maybe_unused' attribute cannot be applied to types', an error, for one with no scope or
%% clang's, and for any after a specifier; its meaning is dropped, where `int f(int) [[gnu::weak]];' was a weak function
ccl_type_attrs(Where) --> { ccl_dep_mark(G0), ccl_run_notes_saved(R0) }, ccl_type_attr_say(Where), ccl_p('['), ccl_p('['), ccl_skip_attr,
    { ccl_dep_mark(G1), ccl_run_notes_put(R0), findall(cc(K), member(cc(K), G1), Cs), ( Cs == [] -> b_setval('$ccl_gattrs', G0) ; append(Cs, G0, G), b_setval('$ccl_gattrs', G) ), nb_setval('$ccl_nua', no) }, ( ccl_peek_brackets -> ccl_type_attrs(Where) ; [] ).
ccl_specs_begun(Q, St) :- ( Q \== [] -> true ; St \== [] ), !.
ccl_brackets_misplaced(L, S, S) :- length(S, Key), ccl_here(F, _), ccl_gnu_note(w(F, L, 'an attribute list cannot appear here', error, Key-list)).
ccl_type_attr_say(Where, S, S) :- Where \== none, ccl_prog_text, S = [_, _|Ts], catch(dr_uattr_close(Ts, 0, In, _), _, fail), catch(dr_uattr_list(In, Bs), _, fail), !, length(S, Key), ccl_type_attr_words(Bs, Where, Key).
ccl_type_attr_say(_, S, S).
ccl_type_attr_words([], _, _).
ccl_type_attr_words([b(S0, N0, LT)|Bs], Where, Key) :- ( LT = m(_, _) -> L = none ; L = LT ), ccl_attr_bare(N0, N), ccl_attr_bare(S0, S1), ( S1 == '_Clang' -> S = clang ; S = S1 ),
    (   integer(L), \+ ccl_type_attr(S, N), ccl_attr_known_here(S, N) -> ( S == '' -> A = N ; atomic_list_concat([S, '::', N], A) ),
        ( S == gnu, Where \== spec -> atomic_list_concat(['attribute \'', A, '\' ignored, because it cannot be applied to a type'], W), K = ' [-Wignored-attributes]' ; atomic_list_concat(['\'', A, '\' attribute cannot be applied to types'], W), K = error ),
        ccl_here(F, _), ccl_gnu_note(w(F, L, W, K, Key-N))
    ;   true ), ccl_type_attr_words(Bs, Where, Key).
ccl_attr_known_here(S, N) :- ( nb_current('$dr_attrs', yes) -> true ; ensure_loaded(library(ccl_attrs)), nb_setval('$dr_attrs', yes) ), catch(dr_attr_in(known, N, b(S)), _, fail), !.
%% ... those that a type takes, or says a word of its own of
ccl_type_attr('', N) :- !, memberchk(N, [reproducible, unsequenced]).
ccl_type_attr(gnu, N) :- !, memberchk(N, [cdecl, fastcall, ms_abi, nocf_check, pcs, regcall, regparm, stdcall, sysv_abi, thiscall, vector_size]).
ccl_type_attr(clang, N) :- !, memberchk(N, ['__clang_arm_mve_strict_polymorphism', aarch64_sve_pcs, aarch64_vector_pcs, acquire_handle, address_space, allocating, annotate_type, blocking, btf_type_tag, cfi_salt, cfi_unchecked_callee,
    counted_by, counted_by_or_null, ext_vector_type, lifetime_capture_by, lifetime_capture_by_global, lifetime_capture_by_this, lifetime_capture_by_unknown, lifetimebound, m68k_rtd, matrix_type, neon_polyvector_type, neon_vector_type,
    no_field_protection, noderef, nonallocating, nonblocking, ns_returns_retained, objc_gc, objc_ownership, opencl_constant, opencl_generic, opencl_global, opencl_global_device, opencl_global_host, opencl_local, opencl_private, overflow_behavior,
    pascal, pointer_field_protection, preserve_all, preserve_most, preserve_none, riscv_vector_cc, riscv_vls_cc, sized_by, sized_by_or_null, swiftasynccall, swiftcall, vectorcall]).
ccl_type_attr(_, _).
%% NOEXCEPT IS PART OF A FUNCTION TYPE (C++17, [dcl.fct]/1, [except.spec], P0012; reader 150): `void (*q)() noexcept' points to a
%% `void() noexcept', the suffix's fn(Ps, q(V, [noexcept])) (ccl_suffix), and the type-id `void() noexcept' is one -- but the
%% DECLARED FUNCTION'S own suffix keeps the plain mark, its noexcept the name's (ccl_note_nx, the method's qualifiers), so that
%% a function's type, its symbol and its declare line are what they were; the desugaring gives `decltype(nf)' the mark again
ccl_own_fn_nx(Direct, [fn(Ps, q(V, [M]))|Ss], [fn(Ps, V)|Ss]) :- ( M == noexcept ; M = nxif(_) ), Direct \== none, Direct \= paren(_), !.
ccl_own_fn_nx(_, Ss, Ss).
%% ... AND ONLY A POINTER TO MEMBER FUNCTION takes the cv- and ref-qualifiers after its parameters, `_Rp (_Cp::*)()
%% const' and `_Rp (_Cp::*)() &&' ([dcl.mptr]), which is how libc++'s __weak_result_type specializes over every
%% member-function shape. They are NOT read in `ccl_suffix_quals', where a METHOD's own `const' would go with them:
%% that is the method rule's (ccl_method_quals), and eaten here every const method in the language lost its mark --
%% the const overload, the const ordering and the `K' of a shipped member's Itanium name with it.
%% ... AND KEEPS THEM (0.181): they are the member's FUNCTION TYPE's ([dcl.fct]/1, /6), `fn(R, Ps, q(V, Qs))', V the
%% ellipsis mark and Qs `const', `volatile', `&' and `&&' in that order, on the function suffix that follows the parenthesized
%% declarator holding the pointer to member -- so `int (A::*)(int) const' is no `int (A::*)(int)' to the type key, the mangler
%% (`M1AKFiiE'), the type information, a specialization's pattern, an overload and the choice of an overloaded member's
%% address. They were read and dropped. A pointer to member among the level's own pointers (`int A::*f() const') takes none.
ccl_memptr_quals(Ptrs, Direct, Sfx0, Sfx) --> ccl_cpp, { ccl_memptr_decl(Ptrs, Direct) }, !, ccl_mptr_quals(Qs0), { ccl_mfn_mark(Ptrs, Direct, Qs0, Sfx0, Sfx) }.
ccl_memptr_quals(_, _, Sfx, Sfx) --> [].
ccl_mptr_quals([K|Qs]) --> ccl_kw(K), { memberchk(K, [const, volatile]) }, !, ccl_mptr_quals(Qs).
ccl_mptr_quals([R|Qs]) --> ( ccl_p('&&'), !, { R = '&&' } ; ccl_p('&'), { R = '&' } ), !, ccl_mptr_quals(Qs).
%% ... and the noexcept-specifier comes after them ([dcl.fct]/1: cv, ref, then noexcept), which is what
%% <functional>'s __strip_signature specializes over: `_Rp (_Gp::*)(_Ap...) const noexcept' and every other
%% combination of the three. ccl_suffix_quals is the one rule for `noexcept' and `throw(...)'; it is empty-safe.
ccl_mptr_quals([]) --> ccl_suffix_quals.
ccl_mfn_mark(Ptrs, Direct, Qs0, [fn(Ps, V0)|Ss], [fn(Ps, q(V, Qs))|Ss]) :- Qs0 \== [], \+ memberchk(memptr(_, _), Ptrs), ccl_memptr_decl([], Direct), !,
    ( V0 = q(V, Q0) -> true ; V = V0, Q0 = [] ),
    findall(Q, ( member(Q, [const, volatile, '&', '&&']), memberchk(Q, Qs0) ), Qs1), ( ( memberchk(noexcept, Q0) ; ccl_nx_flag(yes) ) -> append(Qs1, [noexcept], Qs) ; ( memberchk(nxif(NE), Q0) -> true ; ccl_nx_flag(cond(NE)) ) -> append(Qs1, [nxif(NE)], Qs) ; Qs = Qs1 ).   % ... and its noexcept after them (0.198), a conditional one nxif(E) (0.205)
ccl_mfn_mark(_, _, _, Sfx, Sfx).
ccl_memptr_decl(Ptrs, _) :- memberchk(memptr(_, _), Ptrs), !.
ccl_memptr_decl(_, paren(decl(Ps, D, _))) :- ccl_memptr_decl(Ps, D).
ccl_pointers([ref(Qs)|Ps]) --> ccl_cpp, ccl_p('&'), !, ccl_quals(Qs), ccl_pointers(Ps).      % C++'s references
ccl_pointers([rref(Qs)|Ps]) --> ccl_cpp, ccl_p('&&'), !, ccl_quals(Qs), ccl_pointers(Ps).
%% A POINTER TO MEMBER, `_Rp (_Cp::*)()' and `int C::*' ([dcl.mptr]): its own node, memptr(Class, Qs), so it can
%% never be taken for a plain pointer -- libc++'s __weak_result_type specializes over one for every member-function
%% shape, and the reader stopped at <memory>'s line 4317 of 8957 on the first of them. Nothing lowers one yet; a
%% program that writes one is refused by name, and a specialization's pattern over one matches nothing a program has.
ccl_pointers([memptr(C, Qs)|Ps]) --> ccl_cpp, { Env = genv }, ccl_qname(Env, type, C), ccl_p('::'), ccl_p('*'), !, ccl_quals(Qs), ccl_pointers(Ps).
ccl_pointers([ptr(Qs)|Ps]) --> ccl_p('*'), !, ccl_quals(Qs), ccl_pointers(Ps).
ccl_pointers([block(Qs)|Ps]) --> ccl_p('^'), !, ccl_quals(Qs), ccl_pointers(Ps).   % Apple's block pointer, (^f)(int)
ccl_pointers([]) --> [].
ccl_quals([Q|Qs]) --> ccl_kw(Q), { ccl_qualifier(Q) }, !, ccl_quals(Qs).
ccl_quals(_, [tok(id, own, L), tok(p, P, _)|T], _) :- ( memberchk(P, ['=', ';', '[', ':']) ; P == '(', T \= [tok(p, '*', _)|_] ), !, ccl_own_named(L).   % `int *own = p': a name (0.306)
ccl_quals([own|Qs]) --> ccl_id(own), !, ccl_quals(Qs).
ccl_quals(Qs) --> ccl_peek_brackets, !, ccl_type_attrs(ptr), ccl_quals(Qs).   % ... and the brackets' at a type's place (1.6.196)
ccl_quals(Qs) --> ccl_gnu_attr, !, ccl_quals(Qs).             % char * _Nonnull p, char * __restrict q
ccl_quals(Qs) --> { ccl_as_take(ptr([], base([], [void])), ptr(Qs, _)) }.   % ... and a pointer's own address space (1.6.196)
ccl_direct(Env, name(N)) --> ccl_cpp, ccl_kw(operator), !, ccl_op_name(Op), ( ccl_peek(p, '<'), ccl_targs(Env, As), { N = tmpl(operator(Op), As) } ; { N = operator(Op) } ).   % operator+, operator+<char, ...> (an explicit instantiation)
ccl_direct(Env, name(Q)) --> ccl_cpp, { \+ ccl_in_block }, ccl_qname(Env, type, Q), { compound(Q) }, ccl_declarator_id_end, !.   % Shape::area defined out of its class, vector<T>::vector, a specialization f<int>, v<T, U>
ccl_direct(_, _, [tok(id, own, L)|_], _) :- !, ccl_own_named(L).   % `int x, own = 2': the declarator's name (0.306)
ccl_direct(_, name(N)) --> ccl_id(N), !.
%% A QUALIFIED NAME IN A PARENTHESIZED DECLARATOR, AFTER ITS POINTERS (1.6.57; [dcl.meaning]/1, [class.static.data]/3):
%% `int (*M::pick)(int) = f;' defines the static data member that its class declared, a pointer to a function, and
%% `int (*N::T::getp())(int, ...) { ... }' the member function whose result is one; the qualified name ends at the
%% parenthesis or at its own suffixes, and was a syntax error. A name that no pointer comes before is no such declarator
ccl_direct(Env, paren(decl(Ptrs, name(Q), Sfx))) --> ccl_cpp, { \+ ccl_in_block }, ccl_p('('), ccl_pointers(Ptrs), { Ptrs \== [] }, ccl_qname(Env, type, Q), { compound(Q) }, ccl_suffixes(Env, Sfx0), ccl_inner_mquals(Sfx0, Sfx), ccl_p(')'), !.
%% A MEMBER FUNCTION'S QUALIFIERS INSIDE THE PARENTHESES OF ITS DECLARATOR (1.6.164; [dcl.fct]/1, [dcl.decl]): `const int (&view()
%% const)[3]' returns a reference to an array and is const, its qualifiers after its parameters and before the `)' that the
%% array's bound follows; they go on the function suffix, `fn(Ps, iq(V, Qs))', and the method's rules take them off as its own
%% (ccl_fn_inner_quals/3). It was `syntax error: could not read this item', in the class and defined out of it alike
ccl_direct(Env, paren(decl(Ptrs, name(N), Sfx))) --> ccl_cpp, ccl_p('('), ccl_pointers(Ptrs), { Ptrs \== [] }, ccl_id(N), ccl_suffixes(Env, Sfx0), { Sfx0 = [fn(_, _)|_] }, ccl_inner_mquals(Sfx0, Sfx), { Sfx \== Sfx0 }, ccl_p(')'), !.
ccl_direct(_, none, S, S) :- nb_current('$ccl_in_param', yes), S = [tok(p, '(', _), tok(id, N, _), tok(p, P, _)|_], memberchk(P, [')', ',', '*', '&', '&&', '[', '(', '...']), ccl_param_type_name(N), !.   % IN A PARAMETER, `(' BEFORE A TYPE'S NAME BEGINS A FUNCTION'S PARAMETERS (1.6.171, reader 299; C17 6.7.6.3/11, "an identifier [that] can be treated either as a typedef name or as a parameter name ... shall be taken as a typedef name", [dcl.ambig.res]): `int f(I (I))' and `int f(int (S))' declare a parameter of function type, where the name in the parentheses was read as the parameter's own
ccl_direct(Env, paren(D)) --> ccl_p('('), ccl_attrs, ccl_decl_syntax(Env, D), ccl_p(')'), !.   % `(__attribute__((ms_abi)) *p)(int)' (1.6.196)
ccl_direct(_, none) --> [].
ccl_inner_mquals([fn(Ps, V)|Ss], [fn(Ps, iq(V, Qs))|Ss]) --> ccl_inner_mqual(Q), !, ccl_inner_mquals_(Qs1), { Qs = [Q|Qs1] }.
ccl_inner_mquals(Sfx, Sfx) --> [].
ccl_inner_mquals_([Q|Qs]) --> ccl_inner_mqual(Q), !, ccl_inner_mquals_(Qs).
ccl_inner_mquals_([]) --> [].
ccl_inner_mqual(Q) --> ( ccl_kw(const), { Q = const } ; ccl_kw(volatile), { Q = volatile } ; ccl_p('&&'), { Q = '&&' } ; ccl_p('&'), { Q = '&' } ).
%% ... and taken off the method's type as its qualifiers, `const', `volatile' and the ref-qualifiers. The wrapper is `iq', its
%% own: the slot's `q(V, Marks)' is C's mark of no prototype and C++'s noexcept (ccl_empty_params/1), and the first form took
%% `q' and so took the mark off every C definition with empty parentheses -- the chain's compile and driver gates found it
ccl_fn_inner_quals(fn(R, Ps, iq(V, Qs)), fn(R, Ps, V), AQs) :- !, findall(A, ( member(Q, Qs), ccl_inner_mq(Q, A) ), AQs).
ccl_fn_inner_quals(T, T, []).
ccl_inner_mq(const, const).
ccl_inner_mq(volatile, volatile).
ccl_inner_mq('&', refq(lvalue)).
ccl_inner_mq('&&', refq(rvalue)).
%% ... and NEVER inside a function body, where a qualified declarator-id declares nothing. A statement of the shape
%% Alias :: name (args) read as a DECLARATION of a globally qualified name: the vexing parse, one scope deeper.
ccl_in_block :- nb_getval('$ccl_scope', [_|_]).
ccl_declarator_id_end(S, S) :- S = [tok(p, V, _)|_], memberchk(V, ['(', '=', ';', ',', '{', '[', ':']).   % not `(is_x<T>::value && y)': a cast's type-id has no name
ccl_op_name(literal(Sfx)) --> [tok(str, [], _)], !, ( ccl_id(Sfx) ; ccl_kw(Sfx) ).        % operator""sv: a literal operator. The suffix may SPELL A KEYWORD (0.117): libc++'s <complex> defines `operator"" if' for 1.5if, and the read of the whole header stopped there (template_without_body(complex))
ccl_op_name('[]') --> ccl_p('['), !, ccl_p(']').
ccl_op_name('()') --> ccl_p('('), !, ccl_p(')').
ccl_op_name(Op) --> ccl_kw(new), !, ( ccl_p('['), ccl_p(']'), !, { Op = 'new[]' } ; { Op = new } ).   % `operator new[]' IS ANOTHER FUNCTION ([new.delete.array]; 0.202): read as `operator new' it took that one's place
ccl_op_name(Op) --> ccl_kw(delete), !, ( ccl_p('['), ccl_p(']'), !, { Op = 'delete[]' } ; { Op = delete } ).
ccl_op_name(co_await) --> ccl_kw(co_await), !.                                     % C++20: operator co_await (0.110)
ccl_op_name(Op) --> [tok(p, Op, _)], !.
ccl_op_name(conv(T)) --> { Env = genv }, ccl_conv_type(Env, T).   % a conversion function's type is specifiers and pointers only ([class.conv.fct]): read as a type name, `int ()' was a FUNCTION type and `S::operator int() const { ... }' out of the class (libc++'s valarray expressions) a syntax error (0.117)
ccl_suffixes(Env, [S|Ss]) --> ccl_suffix(Env, S), !, ( ccl_peek_brackets -> ccl_type_attrs(sfx) ; [] ), ccl_suffixes(Env, Ss).
ccl_suffixes(_, []) --> [].
ccl_suffix(_, arr(N)) --> ccl_no_attr_ahead, ccl_p('['), ( ccl_p(']'), !, { N = none } ; ccl_arr_words, ccl_arr_static, ccl_quals(_), ccl_arr_static, ccl_line(BL), ccl_comma_here(BS), { b_setval('$ccl_in_bound', yes) }, ( ccl_arr_bound(N0), ! ; { N0 = none } ), { b_setval('$ccl_in_bound', no) }, ccl_p(']'), { ccl_bound_typed(N0, BL, N), ccl_comma_at(BL, N, BS), ccl_ub_fold_at(BL, N, BS), ccl_dep_bound(BL, N, BS), ccl_undecl_operand(N) } ).   % a bound's commas (1.6.184), an undeclared operand (1.6.185)
ccl_suffix(Env, fn(Ps, Var1)) --> ccl_p('('), ccl_params(Env, Ps, Var), ccl_p(')'), ccl_suffix_quals, { ccl_nx_flag(Y), ( Y == yes, ccl_lang(cpp) -> Var1 = q(Var, [noexcept]) ; Y = cond(E), ccl_lang(cpp) -> Var1 = q(Var, [nxif(E)]) ; Var1 = Var ) }.   % a noexcept function TYPE (0.198, ccl_own_fn_nx above), a conditional one `nxif(E)' (0.205, cpp_fn_nx_cond/2)
%% C99's array parameter forms (6.7.6.3/7): `a[static 3]', `a[const static 3]' and a prototype's `a[*]' --
%% the parameter is the pointer it decays to whatever the brackets say, so the words and the star go (0.108)
ccl_arr_static --> ccl_kw(static), !.
ccl_arr_static --> [].
%% ... AND STAND IN NO OTHER DECLARATOR (1.6.196; C17 6.7.6.2/1): `int a[static 3];' is clang's error, and a bound is an integer, `size of array has non-integer type 'double'' (C's; C++'s are
%% cpp_static_bound's and the desugaring's). Both were taken
ccl_arr_words(S, S) :- ( S = [tok(kw, W, L)|_], ( W == static -> K = 1 ; ccl_qualifier(W), K = 2 ), ccl_arr_word(K, M), \+ nb_current('$ccl_lib_unit', yes)
    -> length(S, N), ccl_here(F, _), ccl_refuse_on(F, L, [M], left(N)) ; true ).
ccl_arr_word(K, M) :- ( nb_current('$ccl_in_param', yes) -> ccl_lang(cpp), nth1(K, ['static array size is a C99 feature, not permitted in C++', 'qualifier in array size is a C99 feature, not permitted in C++'], M)
    ; nth1(K, ['\'static\' used in array declarator outside of function prototype', 'type qualifier used in array declarator outside of function prototype'], M) ).
ccl_bound_typed(B, L, B1) :- ( compound(B), ccl_lang(c), \+ nb_current('$ccl_lib_unit', yes), catch(ccl_type_of(B, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, R), _, fail), ( R = ptr(_, _) ; R = arr(_, _) ; ccl_is_float(R) ; R = base(_, [X]), compound(X), functor(X, K, _), memberchk(K, [struct, union]) ),
        catch(ir_type_aka(T, A), _, fail), atom(A) -> ccl_here(F, _), ccl_refuse_on(F, L, ['size of array has non-integer type \'', A, '\'']), B1 = int(1) ; B1 = B ).
ccl_arr_bound(none) --> ccl_p('*'), ccl_peek(p, ']'), !.
ccl_arr_bound(N) --> ( { ccl_lang(cpp) } -> ccl_cond_expr(N) ; ccl_assign_expr(N) ).   % C17 6.7.6/1, an assignment expression: `int a[i = 2]', `sizeof(int[i += 2])' (1.6.196); C++'s a constant expression
%% `[[' begins an attribute where the language has them, C++ and C from C23 ([dcl.attr.grammar]/7, C23 6.7.12.1), and
%% never an array's declarator (0.269): read as one, `int *data() [[clang::lifetimebound]]' took the attribute's inner
%% `[clang::lifetimebound]' for the array's bound, a list literal, where a lambda's introducer had failed there
ccl_no_attr_ahead(S, S) :- \+ S = [tok(p, '[', _), tok(p, '[', _)|_].   % an attribute after a declarator's name, `int y [[maybe_unused]] = 4;', at every level of C, as clang reads it (1.6.84): before C23 it was an array
%% a function type's exception specification, `void (*)(int) noexcept': dropped (const and the ref-qualifiers stay for the method rule)
%% ... and NOTED (0.110): the last function suffix read sets `'$ccl_nx'' to yes or no, so the rule that has just read a
%% function's declarator knows whether THAT function is noexcept (its own suffix is read after its parameters'): a
%% free function's name joins the set `'$ccl_nxs'' (ccl_note_nx), a method's noexcept joins its qualifiers, and the
%% operator `noexcept(f())' answers false for a function the program defines without it (cpp_nx_throws). A SET OF BUCKETS
%% (0.188), as the names a read notes are: a list until 0.188, the whole list copied at each name added, 1,068 times in a
%% read of <thread>'s flattened text, 68 microseconds each
ccl_suffix_quals --> ccl_cpp, ccl_kw(noexcept), !, ( ccl_p('('), ccl_nx_arg(Y), ccl_p(')'), ! ; { Y = yes } ), { nb_setval('$ccl_nx', Y) }.
ccl_suffix_quals --> ccl_cpp, ccl_kw(throw), ccl_p('('), !, ( ccl_peek(p, ')'), { Y = yes } ; { Y = no } ), ccl_balanced, ccl_p(')'), { nb_setval('$ccl_nx', Y) }.   % `throw()' is noexcept(true) ([except.spec]), `throw(X)' is not
ccl_suffix_quals --> { nb_setval('$ccl_nx', no) }.
%% the argument of `noexcept(...)': `false' is no and `true' yes; ANY OTHER IS ITS CONDITION, cond(E) (0.199; [except.spec]/2: a
%% noexcept-specifier's constant expression, evaluated for each specialization), which a method keeps as the qualifier
%% `noexcept(E)' and a free function's definition as `nxif(E, Sto)' in its storage slot (ccl_nx_sto/3); one the expression rule
%% cannot read is yes, as every condition was until 0.199. A function TYPE's condition is yes (ccl_suffix).
ccl_nx_arg(no) --> ccl_kw(false), ccl_peek(p, ')'), !.
ccl_nx_arg(yes) --> ccl_kw(true), ccl_peek(p, ')'), !.
ccl_nx_arg(cond(E)) --> { ccl_targ_save(D) }, ( ccl_expr(E), ccl_peek(p, ')'), !, { ccl_targ_restore(D) } ; { ccl_targ_restore(D), fail } ).
ccl_nx_arg(yes) --> ccl_balanced.
ccl_friend_types([F|Fs]) --> ( ccl_kw(class) ; ccl_kw(struct) ; ccl_kw(union) ; [] ), { Env = genv }, ccl_qname(Env, type, Q), ( ccl_p('...') -> { F = friend_class(pack(Q)) } ; { F = friend_class(Q) } ), ( ccl_p(',') -> ccl_friend_types(Fs) ; { Fs = [] } ).
ccl_nx_flag(Y) :- nb_current('$ccl_nx', Y0), !, Y = Y0.
ccl_nx_flag(no).
ccl_note_nx(N) :- atom(N), ( ccl_nx_flag(yes) -> true ; ccl_nx_flag(cond(_)), ccl_set_add('$ccl_nxconds', N) ), !, ccl_set_add('$ccl_nxs', N).   % a condition noted as holding (0.199): a call the desugaring cannot resolve keeps 0.198's answer
ccl_note_nx(_).
%% ... and A DECLARATOR'S CONDITION, the last one's (0.205): a typedef of a function type takes it back (ccl_typedef_nx/3), the
%% declarator's rule having stripped the mark as a declared function's own (ccl_own_fn_nx/3)
ccl_note_nxc(N) :- ( ccl_lang(cpp), atom(N), ccl_nx_flag(cond(E)) -> nb_setval('$ccl_nxc', N-E) ; nb_setval('$ccl_nxc', none) ).
%% a free function's definition with a CONDITIONAL noexcept (0.199): `nxif(E, Sto)' in its storage slot, which the desugaring
%% takes off where it emits the function (cpp_nx_sto/3) and evaluates for each instance; a member defined out of its class
%% has its class's declaration. A PLAIN NOEXCEPT TOO (0.232), `nxif(bool(true), Sto)': the definition's own, where the
%% name's set (ccl_nothrow/1) answered for every overload of the name -- `void f(double)' beside `void f(int) noexcept' was
%% guarded by terminate and its exception never reached the caller's handler -- and a library header's definition alike, so
%% a function template's instance of the library (`std::forward', `std::__to_address') is noexcept by its own pattern
ccl_nx_sto(Name, Sto, nxif(E, Sto)) :- \+ Name = scoped(_, _), ccl_lang(cpp), ccl_nx_flag(cond(E)), !.
ccl_nx_sto(Name, Sto, nxif(bool(true), Sto)) :- \+ Name = scoped(_, _), ccl_lang(cpp), ccl_nx_flag(yes), !.
ccl_nx_sto(_, Sto, Sto).
ccl_nothrow(N) :- ccl_set_has('$ccl_nxs', N).
%% A NAME OF A CONDITION joins `'$ccl_nxconds'' too (1.6.156), so that the lowering makes a plain call only where the noexcept has no
%% condition (ir_nothrow_callee/1); a name of the set that a later read keeps only keeps a call an invoke
%% a free function a LIBRARY header declares noexcept (0.193): the header's own names, set apart from the program's by
%% its read (ccl_seed_read/2) and carried by its summary
ccl_lib_nothrow(N) :- ccl_set_has('$ccl_lnxs', N).

ccl_params(_, [], false) --> ccl_kw(void), ccl_peek(p, ')'), !.
ccl_params(Env, Ps, Var) --> ccl_comma_here(S0), ccl_param_list(Env, Ps, Var), !, { ccl_param_dups(Ps, S0) }.
ccl_params(_, [], Var) --> [], { ccl_empty_params(Var) }.
%% TWO PARAMETERS OF ONE NAME IN A BLOCK (1.6.196; C17 6.2.1/4, 6.7/3, [dcl.fct]/13): `int (*f)(int c, int c);' of a function's body is clang's `redefinition of
%% parameter 'c'' at the second's line with its note, where it was taken; a file's declaration is the lowering's to refuse (ir_dup_params/1), a definition the check's
ccl_param_dups(Ps, S0) :- ccl_in_block, \+ nb_current('$ccl_lib_unit', yes), findall(N, ( member(P, Ps), ( P = param(_, N) ; P = param(_, N, _) ), atom(N), N \== anon ), Ns), append(_, [N1|R], Ns), memberchk(N1, R), !,
    findall(L, ( append(_, [tok(id, N1, L), tok(p, X, _)|_], S0), memberchk(X, [',', ')', '[', '=']) ), Ls), ccl_here(F, H), ( Ls = [L1, L2|_], integer(L1), integer(L2) -> true ; L1 = H, L2 = H ),
    ccl_refuse_noted_on(F, L2, ['redefinition of parameter \'', N1, '\''], [n(F, L1, ['previous declaration is here'])]).
ccl_param_dups(_, _).
%% AN EMPTY LIST IS NO PROTOTYPE IN C BEFORE C23 (C17 6.7.6.3/14, 6.9.1/7; 0.302): `int f();' says nothing of f's parameters,
%% and a call of it may take any arguments, where `int f(void);' declares none and a call of one argument is refused
%% (ir_arg_count/4). The function type's variadic slot holds the mark, `q(false, [noproto])', where C++'s noexcept rides
%% (ccl_suffix//2): no variadic function (ir_variadic/1), compatible with a prototype (ccl_canon_compat/2), kept from no
%% prototype before it (ccl_declare/2). C23 and C++ read `()' as `(void)'
ccl_empty_params(Var) :- ( ccl_lang(cpp) -> Var = false ; ccl_c23_ -> Var = false ; Var = q(false, [noproto]) ).
ccl_param_list(_, [], true) --> ccl_line(L), ccl_p('...'), !, { ccl_dots_alone(L) }.
%% A PARAMETER WITH NO TYPE IN C (1.6.196; C99 6.7.2/2): `int f(int a, b)', `int f(const x)', `int f(register r, *p)' are clang's `type specifier missing, defaults to 'int'' at the
%% declarator, each of them, and the list goes on; none before C99, and at C23 the name is an unknown type's
ccl_param_list(Env, [P|Ps], Var) --> ccl_line(L), ccl_comma_here(S0), ccl_param_or_int(Env, first, P0), ccl_comma_here(S1), { ccl_param_void(P0, L, S0, S1, P) }, ccl_param_more(Env, Ps, Var).
ccl_param_more(Env, Ps, Var) --> ccl_p(','), !, ( ccl_p('...'), !, { Ps = [], Var = true } ; ccl_line(L), ccl_comma_here(S0), ccl_param_or_int(Env, next, P0), { ccl_param_void(P0, L, S0, more, P), Ps = [P|Ps1] }, ccl_param_more(Env, Ps1, Var) ).
ccl_param_more(_, [], false) --> [].
ccl_param_or_int(Env, At, P) --> ccl_comma_here(T0), ccl_param_quals(Qs, W), ccl_line(L), ccl_param_intless(Env, At, W), !, ccl_comma_here(T1), { ccl_sto_check(param, T0, T1, [int]) }, ccl_implicit_int(L), ccl_param_rest(Env, base(Qs, [int]), P).
ccl_param_or_int(Env, At, param(T, anon)) --> { ccl_lang(c), ccl_c_at_least(23) }, ccl_comma_here(T0), ccl_param_quals(Qs, W), ccl_comma_here(T1), [tok(id, N, L)], { ( At == next ; W == yes ), \+ ccl_known_typedef(Env, N) }, ccl_param_ends, !,
    ccl_param_unknown(N, L), { ccl_sto_check(param, T0, T1, [int]) }, ccl_param_rest(Env, base(Qs, [int]), P), { arg(1, P, T) }.
ccl_param_or_int(Env, _, P) --> ccl_param(Env, P).
%% A PARAMETER OF TYPE void (1.6.196; C17 6.7.6.3/4 and /10, [dcl.fct]/4): `int f(void, int)', `int f(int, void)' and `int f(void, ...)' are `'void' must be the first and only parameter if
%% specified', `int f(void x)' `argument may not have 'void' type', `int f(const void)' `'void' as parameter must not have type qualifiers'; and before C23 `int f(...)' is C's `ISO C requires
%% a named parameter before '...''. Each was taken; the parameter is an int in the build that goes on
ccl_param_void(P, L, S0, After, P1) :- P =.. [param, T, N|R], compound(T), T = base(Q, Ss), \+ nb_current('$ccl_lib_unit', yes), ( Ss == [void] -> true ; Ss = [typedef(_)], catch(ccl_resolve_type(T, base(_, [void])), _, fail) ),
    ( After = [tok(p, ')', _)|_] -> ( N \== anon -> M = 'argument may not have \'void\' type' ; Q \== [] -> M = '\'void\' as parameter must not have type qualifiers' ) ; M = '\'void\' must be the first and only parameter if specified' ), !,
    length(S0, K), ccl_here(F, _), ccl_refuse_on(F, L, [M], left(K)), P1 =.. [param, base([], [int]), N|R].
ccl_param_void(P, _, _, _, P).
ccl_dots_alone(L) :- ( ccl_lang(c), \+ ccl_c_at_least(23), \+ nb_current('$ccl_lib_unit', yes) -> ccl_here(F, _), ccl_refuse_on(F, L, ['ISO C requires a named parameter before \'...\'']) ; true ).
ccl_param_ends(S, S) :- S = [tok(p, O, _)|_], memberchk(O, [',', ')', '[']).
ccl_param_unknown(N, L, S, S) :- length(S, K), ccl_here(F, _), ccl_refuse_on(F, L, ['unknown type name \'', N, '\''], left(K)).   % C23's, which has no implicit int: the parameter has no name then, and its uses are undeclared
%% the qualifiers and the storage words before a parameter's declarator; W, whether any is there
ccl_param_quals(Qs, yes) --> [T], { ccl_param_word(T, Q), ( memberchk(Q, [const, volatile, restrict]) -> Qs = [Q|Qs0] ; ( Q == register ; ccl_param_sto_word(Q, _) ), Qs = Qs0 ) }, !, ccl_param_quals(Qs0, _).
ccl_param_quals([], no) --> [].
ccl_param_intless(Env, At, W, [T|S], [T|S]) :- ( ccl_lang(c), T = tok(id, N, _), ccl_param_ends(S, S) -> \+ ccl_c_at_least(23), ( At == next ; W == yes ), \+ ccl_known_typedef(Env, N) ; T = tok(p, O, _), ( O == '*', ccl_lang(c) ; W == yes, memberchk(O, ['*', '&', ',', ')', '[']) ) ), !.
%% A STORAGE WORD OF A PARAMETER (1.6.196; C17 6.7.6.3/2, [dcl.stc]/1, [dcl.inline]/5, [dcl.constexpr]/1): `int f(int a, static int b)' was taken; each is an error at the word and the
%% parameter goes on without it (ccl_sto_check/4)
ccl_param_word(tok(K, W, _), W) :- ( K == kw -> true ; K == id, memberchk(W, [constexpr, thread_local]), ccl_lang(c), ccl_c_at_least(23) ).
ccl_param_sto_word(W, 'invalid storage class specifier in function declarator') :- ( memberchk(W, [static, extern, typedef]) ; W == auto, ccl_lang(c), \+ ccl_c_at_least(23) ), !.
ccl_param_sto_word(inline, M) :- ( ccl_lang(cpp) -> M = '\'inline\' can only appear on functions and non-local variables' ; M = '\'inline\' can only appear on functions' ).
ccl_param_sto_word('_Noreturn', '\'_Noreturn\' can only appear on functions').
ccl_param_sto_word('_Thread_local', '\'_Thread_local\' is only allowed on variable declarations').
ccl_param_sto_word('__thread', '\'__thread\' is only allowed on variable declarations').
ccl_param_sto_word(thread_local, M) :- ( ccl_lang(cpp) -> M = '\'thread_local\' is only allowed on variable declarations' ; M = '\'_Thread_local\' is only allowed on variable declarations' ).
ccl_param_sto_word(constexpr, 'function parameter cannot be constexpr').
ccl_param_sto_word(register, 'ISO C++17 does not allow \'register\' storage class specifier [-Wregister]') :- ccl_lang(cpp).
%% ... two on one line are two errors, so each is kept by its place among the tokens
ccl_implicit_int(L, S, S) :- length(S, N), ccl_here(F, _),
    ( ccl_lang(c), \+ ccl_c_at_least(23) -> M = 'type specifier missing, defaults to \'int\'; ISO C99 and later do not support implicit int [-Wimplicit-int]' ; M = 'a type specifier is required for all declarations' ), ccl_refuse_on(F, L, [M], left(N)).
%% C++23: an explicit object parameter, `this Self &self': its type wrapped as this(T), for the desugaring
ccl_param(Env, param(this(T), N)) --> ccl_cpp, ccl_kw(this), !, { ccl_param_notes_saved(Sv) }, ccl_decl_specs(Env, param, _, Base), ccl_abstract_or_declarator(Env, Base, N, T0), ccl_attrs, ccl_tie(T0, T), { ccl_param_notes_put(Sv) }.
ccl_param(Env, P) --> { ccl_param_notes_saved(Sv) }, ccl_decl_specs(Env, param, _, Base), ccl_param_rest(Env, Base, P), { ccl_param_notes_put(Sv) }.   % a parameter's cleanup and constructor are dropped, as clang drops them, and the declarator's own notes kept (1.6.8)
ccl_param_rest(Env, Base, param(pack(T), N)) --> ccl_cpp, ccl_pointers(Ptrs), ccl_p('...'), !, ( ccl_id(N), ! ; { N = anon } ), { ccl_own_not(N), ccl_apply_pointers(Ptrs, Base, T) }.   % `Ts &&... args': a pack
ccl_param_rest(Env, Base, P) --> { b_setval('$ccl_in_param', yes) }, ccl_line(PL), ccl_abstract_or_declarator(Env, Base, N, T00), { b_setval('$ccl_in_param', no) }, ccl_attrs, { ccl_param_rows(T00, PL, N), ccl_cc_take([], T00, T0c), ccl_vec_take(T0c, T0), ccl_as_object(T0, PL, param, N), ccl_layout_clear }, ccl_tie(T0, T1), { ccl_param_adjust(T1, T) }, ccl_line(AL), { ccl_anon_param(T, N, AL) }, ccl_param_default(T, N, P).   % a parameter's `aligned' is dropped (0.203), never left to the body's first declaration
%% a parameter's rows have a size (1.6.196; C17 6.7.6.2/1): `int f(int a[][])' was taken, the parameter adjusted to a pointer before the check met it
ccl_param_rows(T, L, N) :- ( compound(T), T = arr(_, _), ccl_rows_bad(T, E), \+ nb_current('$ccl_lib_unit', yes), catch(ir_type_aka(E, A), _, fail), atom(A) -> ccl_here(F, _), ccl_refuse_on(F, L, ['array has incomplete element type \'', A, '\''], of(N)) ; true ).
ccl_rows_bad(arr(_, E), B) :- compound(E), ( catch(ccl_resolve_type(E, arr(none, _)), _, fail) -> B = E ; ccl_rows_bad(E, B) ).
%% A PARAMETER'S ATTRIBUTES LEAVE NO NOTE FOR ITS FUNCTION (1.6.169): the notes of GCC's weak, alias, section, warn_unused_result,
%% pure, const, deprecated and format ('$ccl_gattrs') and of gnu_inline stood after the parameter's read and the function's
%% declarator took them -- `int k(float a, double *p __attribute__((warn_unused_result)))' was a function whose result a call
%% may not throw away, `void k(char *p __attribute__((weak)))' a weak function, and `__attribute__((deprecated))' on a parameter
%% its function's. They are put back as they stood before the parameter, with the cleanup's and the constructors' (1.6.8)
ccl_param_notes_saved(pn(R, G, GI)) :- ccl_run_notes_saved(R), ( nb_current('$ccl_gattrs', G) -> true ; G = [] ),
    ( nb_current('$ccl_gnu_inline', Y) -> true ; Y = no ), ( nb_current('$ccl_gnu_inline_at', At) -> true ; At = none ), GI = gi(Y, At).
ccl_param_notes_put(pn(R, G, gi(Y, At))) :- ccl_run_notes_put(R), b_setval('$ccl_gattrs', G), b_setval('$ccl_gnu_inline', Y), b_setval('$ccl_gnu_inline_at', At).
ccl_param_default(T, N, param(T, N, E)) --> ccl_cpp, ccl_p('='), !, ccl_initializer(E).        % C++'s default argument -- an expression, or a BRACED LIST (`_Pred __pred = {}', every ranges algorithm of libc++ at C++20; the four C++20 headers stopped there, 0.93)
ccl_param_default(T, N, param(T, N)) --> [].
%% A PARAMETER OF FUNCTION TYPE IS A POINTER TO THE FUNCTION (1.6.171, reader 299; C17 6.7.6.3/8, "a declaration of a parameter
%% as `function returning type' shall be adjusted to `pointer to function returning type'", [dcl.fct]/5): `int apply(int f(int),
%% int x) { return f(x); }' and a parameter whose type is a typedef of a function type, `fn_t f'. The parameter kept the function
%% type: its call was a call of the slot that holds it, a program that stopped at run time, clang's warning of a function's
%% address was said of it, a declaration `int d(int g(int));' and its definition `int d(int (*g)(int)) { ... }' were C's
%% `conflicting types', and in C++ two functions
ccl_param_adjust(fn(R, Ps, V), ptr([], fn(R, Ps, V))) :- !.
ccl_param_adjust(base(Q, [typedef(N)]), ptr([], base(Q, [typedef(N)]))) :- atom(N), catch(ccl_typedef_of(N, T0), _, fail), ccl_fn_type_named(T0, 8), !.
ccl_param_adjust(T, T).
ccl_param_type_name(N) :- ccl_known_typedef(genv, N), \+ ccl_local_variable(N).
ccl_fn_type_named(fn(_, _, _), _) :- !.
ccl_fn_type_named(base(_, [typedef(M)]), D) :- D > 0, atom(M), catch(ccl_typedef_of(M, T), _, fail), D1 is D - 1, ccl_fn_type_named(T, D1).

ccl_mk_type(D, Base, Name, Type) :- ccl_mk_type_(D, Base, Name, Type0), ccl_note_cxfn(Name, Type0), ccl_constexpr_fold(Type0, Type1), ccl_align_fold(Base, Type1, Type).
%% A FUNCTION OF THE PROGRAM'S DECLARED `constexpr' (1.6.156): its name joins `'$ccl_cxfns'', since the fold below takes the word off its
%% result, so that the desugaring makes it `linkonce_odr' as an inline function ([dcl.constexpr]/1, cpp_note_inline_defs/1)
ccl_note_cxfn(N, fn(R, _, _)) :- atom(N), ccl_lang(cpp), \+ nb_current('$ccl_lib_unit', yes), ccl_has_constexpr(R), !, ccl_set_add('$ccl_cxfns', N).
ccl_note_cxfn(_, _).
%% AN ALIGNMENT SPECIFIER IS THE OBJECT'S (C 6.7.5, [dcl.align]; 0.203): `_Alignas(16) char *p' aligns the POINTER, its specifier read
%% with the base's -- the qualifier moved from the pointee to the pointer it declares (through an array to its element). It stayed on
%% the pointee, and a struct member of that form lay at a pointer's alignment, eight where clang lays it at sixteen
ccl_align_fold(base(Q, _), T0, T) :- memberchk(aligned(E), Q), ccl_ptr_object(T0), !, ccl_align_move(E, T0, T).
ccl_align_fold(_, T, T).
ccl_ptr_object(ptr(_, _)) :- !.
ccl_ptr_object(arr(_, E)) :- ccl_ptr_object(E).
ccl_align_move(E, arr(N, X0), arr(N, X)) :- !, ccl_align_move(E, X0, X).
ccl_align_move(E, ptr(Q, P0), ptr([aligned(E)|Q], P)) :- ccl_align_drop(E, P0, P).
ccl_align_drop(E, ptr(Q, P0), ptr(Q, P)) :- !, ccl_align_drop(E, P0, P).
ccl_align_drop(E, base(Q0, S), base(Q, S)) :- !, ( selectchk(aligned(E), Q0, Q) -> true ; Q = Q0 ).
ccl_align_drop(_, T, T).
ccl_mk_type_(decl(Ptrs, Direct, Sfx), Base, Name, Type) :-
    ccl_apply_pointers(Ptrs, Base, T1),
    ccl_apply_suffixes(Sfx, T1, T2),
    ( Direct = name(Name) -> Type = T2
    ; Direct = paren(D) -> ccl_mk_type_(D, T2, Name, Type)
    ; Name = anon, Type = T2 ).
%% `constexpr' ON A FUNCTION IS NO CONST ON ITS RESULT ([dcl.constexpr]: a function specifier; 0.95). The specifier
%% rule reads `constexpr' as `const' plus the marker, which is right for an OBJECT (0.79's rule: a constexpr object
%% is a const one, and the passes fold it as such) and wrong for a function: libc++ writes every `get' as
%% `constexpr typename tuple_element<...>::type &get(tuple<_Tp...> &)', and its result came out `const int &' --
%% so `forward_as_tuple(std::get<0>(t))' deduced `const int &', which the unqualified type keys hid (`tuple<const int &>'
%% and `tuple<int &>' were one name) and the qualified ones exposed at `tuple_cat'. The fold is the one door every
%% declarator goes through: a function's result loses the marker and the const that came with it, an object only the marker.
%% A CONSTEXPR POINTER IS A CONST POINTER (1.6.24; [dcl.constexpr]/10, C23 6.7.1/5: the object is const): the const that
%% came with the marker leaves the base for the pointer itself, `constexpr const char *m' a `const char *const', an array's
%% elements alike -- it was `const const char *', and `m = "y"' built, where clang refuses it
ccl_constexpr_fold(T, T) :- \+ ccl_has_constexpr(T), !.
ccl_constexpr_fold(fn(R, Ps, V), fn(R1, Ps, V)) :- !, ccl_drop_constexpr(R, const, R1).
ccl_constexpr_fold(ptr(Q, X), ptr(Q1, X1)) :- !, ccl_drop_constexpr(X, const, X1), ( memberchk(const, Q) -> Q1 = Q ; Q1 = [const|Q] ).
ccl_constexpr_fold(arr(N, E), arr(N, E1)) :- !, ccl_constexpr_fold(E, E1).
ccl_constexpr_fold(T, T1) :- ccl_drop_constexpr(T, none, T1).
ccl_has_constexpr(base(Q, _)) :- !, memberchk(constexpr, Q).
ccl_has_constexpr(fn(R, _, _)) :- !, ccl_has_constexpr(R).
ccl_has_constexpr(memptr(_, _, T)) :- !, ccl_has_constexpr(T).
ccl_has_constexpr(T) :- compound(T), T =.. [_, _, U], ccl_has_constexpr(U).       % ptr(Q, T), ref(Q, T), rref(Q, T), arr(N, T), block(Q, T)
ccl_drop_constexpr(base(Q, S), Mode, base(Q1, S)) :- !, ccl_delete_one(Q, constexpr, Q0), ( Mode == const -> ccl_delete_one(Q0, const, Q1) ; Q1 = Q0 ).
ccl_drop_constexpr(fn(R, Ps, V), Mode, fn(R1, Ps, V)) :- !, ccl_drop_constexpr(R, Mode, R1).
ccl_drop_constexpr(memptr(C, Q, T), Mode, memptr(C, Q, T1)) :- !, ccl_drop_constexpr(T, Mode, T1).
ccl_drop_constexpr(T, Mode, T1) :- compound(T), T =.. [F, A, U], !, ccl_drop_constexpr(U, Mode, U1), T1 =.. [F, A, U1].
ccl_drop_constexpr(T, _, T).
ccl_apply_pointers([], T, T).
ccl_apply_pointers([ptr(Q)|Ps], T0, T) :- ccl_apply_pointers(Ps, ptr(Q, T0), T).
ccl_apply_pointers([memptr(C, Q)|Ps], T0, T) :- ccl_apply_pointers(Ps, memptr(C, Q, T0), T).   % a pointer to member: the class it belongs to, kept
ccl_apply_pointers([block(Q)|Ps], T0, T) :- ccl_apply_pointers(Ps, block(Q, T0), T).
ccl_apply_pointers([ref(Q)|Ps], T0, T) :- ccl_apply_pointers(Ps, ref(Q, T0), T).
ccl_apply_pointers([rref(Q)|Ps], T0, T) :- ccl_apply_pointers(Ps, rref(Q, T0), T).
ccl_apply_suffixes([], T, T).
ccl_apply_suffixes([S|Ss], T0, T) :- ccl_apply_suffixes(Ss, T0, T1), ccl_wrap_suffix(S, T1, T).
ccl_wrap_suffix(arr(N), T, arr(N, T)) :- ( ( N == none ; N = int(N1), integer(N1), N1 < 1000000, \+ T = arr(_, _) ) -> true ; ccl_array_large(N, T) -> true ; true ).
ccl_wrap_suffix(fn(Ps, V), T, fn(T, Ps, V)).
%% C'S ARRAY OF 2^61 BYTES OR MORE (1.6.196; clang's BuildArrayType over ConstantArrayType::getMaxSizeBits, 61 bits of a 64-bit size): `array is too large (4'611'686'018'427'387'904
%% elements)' in every declarator; a file's was `not lowered yet: item(...,raised(error(type_error(text,big(...` and a member's, a typedef's and a parameter's were taken
ccl_array_large(N, T) :- ccl_lang(c), compound(N), \+ nb_current('$ccl_lib_unit', yes), catch(ccl_const_eval(N, V0), _, fail), ( V0 = big(_) -> ccl_w_wrap(V0, 64, false, V) ; V = V0 ), ( integer(V) -> V > 1024 ; V = big(_) ), ccl_w_cmp(V, 0, >),   % ... a literal past 64 bits in 64
    ( catch(ccl_size_of(T, Sz), _, fail), integer(Sz), Sz > 0 -> ccl_w_mul(V, Sz, Tot) ; Tot = V ), \+ ccl_w_cmp(Tot, big('2305843009213693952'), <), !, ir_digit_groups(V, G), ccl_refuse(['array is too large (', G, ' elements)']).

%% a type name, in casts and sizeof
ccl_type_name(Env, T) --> ccl_type_name_sto(Env, _, T).
ccl_type_name_sto(Env, Sto, T) --> { ccl_dep_mark(CG) }, ccl_decl_specs(Env, typename, Sto, Base), ccl_abstract_or_declarator(Env, Base, N, T0), { ccl_cc_take(CG, T0, T), N == anon, ccl_type_name_enum(Base), ccl_tn_negative(T) }.   % a type-id has an ABSTRACT declarator: `(std::vector<int>(n))' is a parenthesized functional cast of the variable n, where the declarator `(n)' was read, its name dropped, and the cast then found no operand (0.117; `(std::istream_iterator<int>(in))')

%% C: AN ARRAY OF A NEGATIVE SIZE IN A TYPE NAME (1.6.196; C17 6.7.6.2/1, a constraint): `sizeof(int[-1])' is `array size is negative'; it was a size of
%% some value, `expression result unused' where it stood alone
ccl_tn_negative(T) :- ccl_lang(c), \+ nb_current('$ccl_lib_unit', yes), ccl_tn_bound(T, B), compound(B), catch(ccl_const_eval(B, V), _, fail), integer(V), V < 0, !, ccl_here(F, L), ccl_refuse_on(F, L, ['array size is negative']).
ccl_tn_negative(_).
ccl_tn_bound(T, B) :- compound(T), ( T = arr(B0, E) -> ( B = B0 ; ccl_tn_bound(E, B) ) ; T = ptr(_, E) -> ccl_tn_bound(E, B) ).

%% C: AN ENUMERATION THAT A TYPE NAME DEFINES DECLARES ITS ENUMERATORS IN THE SCOPE THAT THE TYPE NAME STANDS IN (1.6.193; C17 6.2.1/4 and /7, 6.7.2.2/3):
%% `int s = sizeof(enum E { C = 9 }) + C;' and `(enum E { C = 9 })3 + C' were `use of undeclared identifier 'C''. They are noted as the
%% type name is read, a block's in its frame, where a use is its value (ccl_block_enum_value/2);
%% the file scope's, which no item of the unit declares to the passes, are values to the uses after them ('$ccl_tn_enums')
ccl_type_name_enum(base(_, [enum(Tag, Es)])) :- ccl_lang(c), is_list(Es), !, nb_getval('$ccl_scope', S), ( ccl_note_spec(enum(Tag, Es)) -> true ; true ),
    ( S == [] -> ( nb_current('$ccl_tn_enums', L0) -> true ; L0 = [] ), findall(N-V, ( member(enumerator(N, _), Es), ccl_enum_value(N, V) ), NVs), append(NVs, L0, L1), nb_setval('$ccl_tn_enums', L1) ; true ).
ccl_type_name_enum(_).
%% ---- initializers -----------------------------------------------------------
ccl_initializer(init(Items)) --> ccl_p('{'), !, ccl_init_items(Items), ccl_init_pp, ccl_p('}').
ccl_initializer(E) --> ccl_assign_expr(E).
ccl_init_items(L) --> ccl_init_pp, ccl_init_item(I), !, ( ccl_p(','), !, ccl_init_items(Is) ; { Is = [] } ), { ccl_range_item(I, Is, L) }.
ccl_init_items([]) --> [].
%% ... A C++ ITEM ON A LATER LINE THAN ITS ITEM'S FIRST TOKEN (1.6.100), '$ccl_item_line'(V, StmtLine, L): the desugaring says an array's
%% item's fault at the item's line (cpp_item_at/2), `int g[] = { 1,' and `p };' on the next line, as clang++ names it
ccl_item_line_note(V, IL) :- ccl_lang(cpp), \+ nb_current('$ccl_lib_unit', yes), integer(IL), nb_current('$ccl_stmt_line', L0), integer(L0), IL > L0, !, assertz('$ccl_item_line'(V, L0, IL)).   % with its statement's line (1.6.122): the value alone named it, and `char c{300};' after a list that held a 300 on its second line said the list's line
ccl_item_line_note(_, _).
ccl_label_names([N|Ns]) --> ccl_p(','), !, ccl_id(N), ccl_label_names(Ns).
ccl_label_names([]) --> [].
%% GNU'S RANGE DESIGNATOR (1.6.80; GCC's manual, Designated Inits): `int a[10] = { [2 ... 5] = 7 };' was `syntax error: could not
%% read this item'; its bounds are constants, and it is an item a value of the range, each with the designators after the range
ccl_range_item(item([at_range(A, B)|Ds], V), Is, L) :- \+ ( ccl_lang(c), ccl_range_effects(V) ), catch(ccl_const_eval(A, Lo), _, fail), catch(ccl_const_eval(B, Hi), _, fail), integer(Lo), integer(Hi), !,
    findall(item([at(int(K))|Ds], V), between(Lo, Hi, K), Ex), append(Ex, Is, L).
ccl_range_item(I, Is, [I|Is]).
%% ... AND IN C A RANGE WHOSE VALUE HAS SIDE EFFECTS STAYS ONE ITEM (1.6.115; clang's CGExprAgg refuses it at code generation, `cannot
%% compile this GNU array range designator extension yet'), the lowering's to refuse (ir_io_ranges/3): its copies called f once an
%% element, where GCC calls it once and clang builds nothing
ccl_range_effects(V) :- ccl_range_sub(X, V), compound(X), ( X = call(_, _) ; X = assign(_, _, _) ; X = preinc(_) ; X = predec(_) ; X = postinc(_) ; X = postdec(_) ; X = stmt_expr(_) ), !.
ccl_range_sub(T, T).
ccl_range_sub(X, T) :- compound(T), T =.. [_|As], member(A, As), ccl_range_sub(X, A).
%% A #define OR AN #undef AMONG AN INITIALIZER'S ITEMS (0.310), kept by the top run for the reader (pp_pass/4), as among the
%% enumerators: an X-macro's `#define ROW(n, i) {n, i},' inside the table was `syntax error'. An #include there is not one
%% of them: the top run puts its file's text in place, and a raw read stops at it
ccl_init_pp --> [tok(pp, T, _)], { \+ ccl_include_spec(T, _) }, !, ccl_init_pp.
ccl_init_pp --> [].
ccl_init_item(item(Ds, V)) --> ccl_designators(Ds), { Ds \== [] }, ( ccl_p('='), !, ccl_line(DL), ccl_comma_here(DS), ccl_initializer(V), { ccl_init_leaf(V, DL, DS) } ; ccl_cpp, { \+ memberchk(at(_), Ds) }, ccl_peek(p, '{'), !, ccl_initializer(V) ).   % C++20's designated initializer takes a BRACED form too, `.__width_{__get_width(__ctx)}' -- a field's alone: `[k] { return k; }' is a LAMBDA, the item below (0.206: it read as the designator `[k]' and the list failed) (libc++ 18's <format>, in the C++20 closure of <set>; 0.93)
ccl_init_item(item([], V)) --> ccl_line(IL), ccl_comma_here(IS), ccl_initializer(V0), ccl_targ_pack(V0, V), { ccl_item_line_note(V, IL), ccl_init_leaf(V, IL, IS) }.                       % { xs[Is]... }: the pack expanded
ccl_designators([D|Ds]) --> ccl_designator(D), !, ccl_designators(Ds).
ccl_designators([]) --> [].
ccl_designator(field(N)) --> ccl_p('.'), ccl_id(N).
ccl_designator(D) --> ccl_p('['), ccl_cond_expr(E0), { ccl_cf(E0, E) }, ( ccl_p('...') -> ccl_cond_expr(E1), { ccl_cf(E1, E2), D = at_range(E, E2) } ; { D = at(E) } ), ccl_p(']').   % GNU's range, `[2 ... 5] = 7' (1.6.80), its items ccl_range_item/3's

%% ---- statements -------------------------------------------------------------
ccl_compound(Env, block(Items)) --> ccl_p('{'), { ccl_layout_clear }, ccl_push_scope, ccl_block_items(Env, Items0), ccl_line(E), ccl_p('}'), ccl_pop_scope, { ccl_local_labels(Items0, Items), ccl_note_scope_end(Items, E) }.   % an attribute's layout note ends at a block (0.203): one before a function's definition is no note of its body's first declaration
%% GNU'S LOCAL LABELS (1.6.80; GCC's manual, Local Labels): `__label__ again;' at a block's head was `use of undeclared identifier
%% '__label__''. The block's labels of those names, their gotos and their addresses take names of their own, `again.l1', so that
%% two blocks -- two expansions of one macro -- may each define the label
ccl_local_labels(Is0, Is) :- findall(N, ( member(X, Is0), nonvar(X), X = '$local_labels'(Ns), member(N, Ns) ), Ns), Ns \== [], !,
    findall(X, ( member(X, Is0), \+ ( nonvar(X), X = '$local_labels'(_) ) ), Is1), findall(N-N1, ( member(N, Ns), atom_concat(N, '.l', P), ccl_gensym(P, N1) ), Map), ccl_rename_label(Is1, Map, Is).
ccl_local_labels(Is, Is).
ccl_rename_label(T, _, T) :- \+ compound(T), !.
ccl_rename_label(label(L, N, S), Map, label(L, N1, S1)) :- atom(N), memberchk(N-N1, Map), !, ccl_rename_label(S, Map, S1).
ccl_rename_label(goto(L, N), Map, goto(L, N1)) :- atom(N), memberchk(N-N1, Map), !.
ccl_rename_label(label_addr(L, N), Map, label_addr(L, N1)) :- atom(N), memberchk(N-N1, Map), !.
ccl_rename_label(T, Map, T1) :- T =.. [F|As], ccl_rename_labels(As, Map, Bs), T1 =.. [F|Bs].
ccl_rename_labels([], _, []).
ccl_rename_labels([A|As], Map, [B|Bs]) :- ccl_rename_label(A, Map, B), ccl_rename_labels(As, Map, Bs).
%% WHERE A SCOPE CLOSES, for -g (0.139): the driver names the file it compiles under -g ('$ccl_scope_ends_for'), and the read
%% of THAT file records the line of each compound's `}' against the block's declarations, v(Line, Name, Close), and its
%% first statement, b(First, Close) ('$ccl_scope_ends'): the desugaring gives a destructor run at the scope's end that line,
%% as clang does. No AST changes; without -g nothing is recorded.
ccl_note_scope_end(Items, E) :-
    (   nb_current('$ccl_scope_ends_for', F), F \== none, nb_current('$ccl_file', F1), F1 == F, integer(E)
    ->  findall(V, ( ccl_scope_decl(Items, L, N), V = v(L, N, E) ), Vs0),
        ( member(I, Items), compound(I), arg(1, I, L1), integer(L1) -> Vs = [b(L1, E)|Vs0] ; Vs = Vs0 ),
        ( nb_current('$ccl_scope_ends', Es0) -> true ; Es0 = [] ), append(Vs, Es0, Es), nb_setval('$ccl_scope_ends', Es)
    ;   true ).
ccl_scope_decl(Items, L, N) :- member(I, Items), ccl_scope_decl_(I, L, N).
ccl_scope_decl_(declaration(L, _, _, Vs), L, N) :- member(var(N, _, _), Vs), atom(N).
ccl_scope_decl_('$splice'(Is), L, N) :- member(I, Is), ccl_scope_decl_(I, L, N).
ccl_block_items(Env0, Items) --> ccl_line(L0), { ccl_stmt_line_now(O), b_setval('$ccl_stmt_line', L0) }, ccl_comma_here(S0), ccl_block_item(Env0, Env1, I), { b_setval('$ccl_stmt_line', O), ( I = declaration(_, _, _, _) -> ccl_unseq_here(I, S0) ; true ) }, !, { ccl_env_sync(Env0, Env1) }, ccl_block_items(Env1, More), { ccl_splice(I, More, Items) }.
ccl_block_items(_, []) --> [].
ccl_block_item(Env, Env, directive(L, Text)) --> [tok(pp, Text, L)], { \+ ccl_include_spec(Text, _) }, !.   % an #include in a block is its file's text, which a raw read does not hold: the read stops (0.310), where its statements were dropped
ccl_block_item(Env, Env, S) --> ccl_gnu_asm_stmt(S), !.   % GNU's asm statement (0.215), before a declaration's attributes take it
ccl_block_item(Env0, Env, I) --> ccl_cpp, ccl_id('__extension__'), ccl_peek(kw, using), !, ccl_block_item(Env0, Env, I).   % `__extension__ using T = ...;' (0.136): the word before a declaration is dropped, as before an expression (libc++ 21's linear_congruential_engine)
ccl_block_item(Env, Env, '$splice'(Ds)) --> ccl_line(L), ccl_p('{'), ccl_pattern(P), ccl_p('}'), ccl_p(':='), !, ccl_expr(E), ccl_p(';'), { ccl_destructure(L, P, E, Ds) }.
ccl_block_item(Env, Env, D) --> ccl_line(L), ccl_id(N), ccl_p(':='), !, { ccl_own_not(N) }, ccl_expr(E0), ccl_tie_name(Y), ccl_p(';'), { ccl_lit_resolve(E0, none, E), ccl_infer_decl(L, N, E, Y, D0), ccl_note_item(D0), ccl_autodrop_decl(D0, D) }.
ccl_block_item(Env, Env, static_assert(L, E, M)) --> ccl_c_or_cpp, ccl_line(L), ccl_word(static_assert), ccl_peek(p, '('), !, ccl_static_assert(L, E, M).   % in a block as well as at file scope
ccl_block_item(Env, Env, static_assert(L, E, M)) --> ccl_line(L), ccl_kw('_Static_assert'), !, ccl_static_assert(L, E, M).
ccl_block_item(Env, Env, D) --> ccl_c_or_cpp, ccl_line(L), ccl_kw(auto), ( ccl_p('&'), { R = ref } ; { R = none } ), ccl_id(N), { ccl_own_not(N) }, ccl_p('='), ccl_assign_expr(E), { ccl_auto_decl(L, N, E, R, D1) }, ccl_auto_more(L, D1, D), ccl_p(';'), !.
ccl_block_item(Env, Env, '$local_labels'([N|Ns])) --> ccl_id('__label__'), !, ccl_id(N), ccl_label_names(Ns), ccl_p(';').   % GNU's `__label__ a, b;' (1.6.80), ccl_local_labels/2's
ccl_block_item(Env, Env, D) --> ccl_line(L), ccl_id('__auto_type'), ccl_id(N), { ccl_own_not(N) }, ccl_p('='), ccl_assign_expr(E), { ccl_auto_decl(L, N, E, none, D) }, ccl_p(';'), !.   % GNU'S `__auto_type x = e;' (1.6.80), C23's auto at every level, of one declarator
%% C++17: structured bindings, `auto [a, b] = e;' -- Cicili's pattern `{ a, b } := e' by another spelling, a declaration per
%% name (a struct's members in order, an array's elements); `auto &[a, b]' binds references
ccl_block_item(Env, Env, '$splice'(Ds)) --> ccl_cpp, ccl_line(L), ccl_binding_head(Ref),   % `auto &' with no const is `lref' (1.6.133, ccl_bindings_decl/5), a const head `c(Ref)' (1.6.134)
    ccl_p('['), ccl_pattern(Ps), ccl_p(']'), ccl_p('='), !, ccl_expr(E), ccl_p(';'), { ccl_bindings_decl(L, Ref, Ps, E, Ds) }.
ccl_block_item(Env0, [N|Env0], typedef(L, [var(N, T, none)])) --> ccl_cpp, ccl_line(L), ccl_kw(using), ccl_id(N), ccl_attrs, ccl_p('='), !, { ccl_own_not(N) }, ccl_alias_rhs(Env0, T0),   % C++11: using T = type; in a block
    { ccl_vec_take(T0, T1), ccl_talign_take(T1, T), ccl_add_env(N), ccl_note_item(typedef(L, [var(N, T, none)])) }.
ccl_block_item(Env, Env, using(L, U)) --> ccl_cpp, ccl_line(L), ccl_kw(using), !, { ccl_prog_using_seen }, ( ccl_kw(namespace), !, ccl_comma_here(S0), ccl_qname(Env, type, Q), { U = namespace(Q), ccl_cdep_ns(Q, S0) } ; ccl_kw(enum), !, ccl_qname(Env, type, Q), { U = enum(Q) } ; ccl_qname(Env, type, Q), { U = name(Q) } ), ccl_p(';'), { ccl_ue_note(block, U) }.
ccl_block_item(Env, Env, using(L, namespace_alias(N, Q))) --> ccl_cpp, ccl_line(L), ccl_kw(namespace), ccl_id(N), ccl_p('='), !, { ccl_own_not(N) }, ccl_comma_here(S0), ccl_qname(Env, type, Q), ccl_p(';'), { ccl_cdep_ns(Q, S0) }.   % A NAMESPACE ALIAS IN A BLOCK ([namespace.alias], a block-declaration; 1.6.21), as the file scope's (ccl_external//3): `namespace di = deep::inner;' in a body was a syntax error
ccl_block_item(Env, Env, S) --> ccl_cpp, ccl_typed_name_stmt_ahead, ccl_statement(Env, S), !.   % a typed call by name over an instance begins a statement, no declaration (0.305, ccl_typed_name_stmt_ahead/2)
ccl_block_item(Env0, Env, I) --> ccl_line(L), ccl_decl_specs(Env0, block, Sto, Base), { ( nb_current('$ccl_blocksto', OS) -> true ; OS = none ), nb_setval('$ccl_blocksto', Sto) },
    ( ccl_block_declarators(Env0, Base, Ds0), { nb_setval('$ccl_blocksto', OS) } ; { nb_setval('$ccl_blocksto', OS), fail } ), ccl_p(';'), !,   % the storage, for an object's deprecated note in C++ (1.6.181)
    { ccl_cpp_ub_vars(L, Base, Ds0), ( memberchk(Sto, [static, extern]) -> Dv = Ds0 ; findall(V, ( member(V, Ds0), V = var(_, _, VI), VI \== none ), Dv) ), ( Dv == [] -> true ; ccl_block_folds(L, Dv) ), ccl_static_notes(Sto, L, Ds0), ccl_cf_vars(Sto, Ds0, Ds0f), ccl_fix_bounds(Ds0f, Ds1), ccl_lit_vars(Ds1, Ds2), ccl_of_vars(Ds2, Ds) },   % ... a block's static and extern one (1.6.183), a static's initializer (1.6.185)
    { Sto == typedef -> ccl_typedef_inits(Ds, L), ccl_declared_names(Ds, Ns), append(Ns, Env0, Env), ccl_typedef_aligns(Ds, DsT), I = typedef(L, DsT), ccl_note_item(I)   % (DsT: the name Ds1 is the bounds' above, and a block's typedef with an alignment failed its item, 1.6.169)
    ; Env = Env0, I0 = declaration(L, Sto, Base, Ds), ccl_note_item(I0), ccl_block_tag_split(I0, I1), ccl_cleanup_decl(I1, I) }.   % its objects' drops and cleanups (1.6.8, ccl_cleanup_decl/2)
ccl_block_item(Env, Env, Item) --> ccl_line(L), ccl_decl_specs(Env, block, Sto, Base), ccl_p(';'), !, { ccl_note_item(declare(L, Base)), ccl_anon_union(block, L, Sto, Base, Item) }.
ccl_block_item(Env, Env, S) --> ccl_statement(Env, S).
%% A BLOCK'S NAMED STRUCT OR UNION DEFINED WITH ITS DECLARATORS, `struct S { long a; } s;', is read in C++ as its definition and
%% then a declaration over the elaborated name (0.201): the desugaring renames a plain local struct where it meets its definition
%% (cpp_stmts), and a declaration whose type is a struct with its members is no definition to it -- a template argument's
%% substitution makes that shape too, and `T y = x;' over a deduced struct of the program was renamed a local struct of its own
%% (`std::sort' of a vector of a program's struct: argument_mismatch). C keeps the one declaration (ir_block_tags/2 reads it).
ccl_block_tag_split(declaration(L, Sto, base(Q, [S0]), Ds), '$splice'([declare(L, base(Q, [S0])), declaration(L, Sto, base(Q, [R]), Ds1)])) :-
    ccl_lang(cpp), S0 =.. [K, N, Ms], ( K == struct ; K == union ), atom(N), N \== anon, is_list(Ms), !,
    R =.. [K, N, none], ccl_term_subst(S0, R, Ds, Ds1).
ccl_block_tag_split(I, I).
%% A BLOCK'S DECLARATION WITH A CLEANUP (1.6.8; GCC's manual, Common Variable Attributes: `cleanup (cleanup_function)' runs
%% the function with a pointer to the variable when the variable goes out of scope; clang's Sema, handleCleanupAttr) is a
%% declaration a declarator, each followed by its objects' drops (ccl_autodrop_decl/2) and the defer of its cleanup's call,
%% `defer(L, ['$cleanup'(N)], block([expr(L, call(F, [addr(id(N))]))]))', which the lowering runs at every exit of the
%% object's scope, the last declared first, on a goto's road, after a return's value, and in C++ while an exception
%% unwinds; C++'s destructor runs after it, as the desugaring's own defer is the declaration's. A later piece names the
%% struct that the first defines by its tag; with an unnamed struct's definition the declaration stays one, its defers
%% after it. A static, an extern, a thread's object keeps none, as clang drops the attribute there with a warning
ccl_cleanup_decl(I0, I) :- nb_current('$ccl_cleanups', cs(Cs)), member(_-c(_, _), Cs), ccl_cleanup_decl_(I0, Cs, I), !.
ccl_cleanup_decl(I0, I) :- ccl_autodrop_decl(I0, I).
ccl_cleanup_decl_(declaration(L, Sto, Base, Ds), Cs, '$splice'(Ps)) :- ccl_cleanup_sto(Sto, Base), !, ccl_cleanup_pieces(Ds, Cs, L, Sto, Base, Ps).
ccl_cleanup_decl_('$splice'([T, D0]), Cs, '$splice'([T|Ps])) :- ccl_cleanup_decl_(D0, Cs, '$splice'(Ps)).
ccl_cleanup_sto(Sto, base(Q, _)) :- memberchk(Sto, [none, auto, register]), \+ memberchk('_Thread_local', Q), \+ memberchk(thread_local, Q).
ccl_cleanup_pieces(Ds, Cs, L, Sto, Base, Ps) :- ccl_anon_tag_def(Base), Ds = [_, _|_], !,
    ccl_autodrop_decl(declaration(L, Sto, Base, Ds), P0), ( P0 = '$splice'(Q0) -> true ; Q0 = [P0] ),
    findall(Df, ( member(var(N, T, _), Ds), memberchk(N-c(Ts, CL), Cs), ccl_cleanup_piece(Ts, CL, T, N, Df0), member(Df, Df0) ), Dfs), append(Q0, Dfs, Ps).
ccl_cleanup_pieces(Ds, Cs, L, Sto, Base, Ps) :- ccl_cleanup_each(Ds, Cs, L, Sto, Base, first, Ps).
ccl_cleanup_each([], _, _, _, _, _, []).
ccl_cleanup_each([D|Ds], Cs, L, Sto, Base0, W, Ps) :-
    ( W == first -> Base = Base0 ; ccl_tag_ref(Base0, Base) ),
    ccl_autodrop_decl(declaration(L, Sto, Base, [D]), P0), ( P0 = '$splice'(Q0) -> true ; Q0 = [P0] ),
    ( D = var(N, T, _), memberchk(N-c(Ts, CL), Cs) -> ccl_cleanup_piece(Ts, CL, T, N, Df), append(Q0, Df, Q) ; Q = Q0 ),
    ccl_cleanup_each(Ds, Cs, L, Sto, Base0, rest, Ps1), append(Q, Ps1, Ps).
%% ... an attribute that is refused is dropped, as clang drops it, and the read goes on (1.6.196, ccl_rc_on/0)
ccl_cleanup_piece(Ts, L, T, N, Ds) :- ccl_rc_on, !, catch(( ccl_cleanup_fn(Ts, L, T, F), ccl_cleanup_defer(L, N, F, D), Ds = [D] ), E, ( ccl_rc_takes(E) -> ccl_soft(E), Ds = [] ; throw(E) )).
ccl_cleanup_piece(Ts, L, T, N, [D]) :- ccl_cleanup_fn(Ts, L, T, F), ccl_cleanup_defer(L, N, F, D).
ccl_cleanup_defer(L, N, F, defer(L, ['$cleanup'(N)], block([expr(L, call(F, [addr(id(N))]))]))).
ccl_tag_ref(base(Q, [S0]), base(Q, [R])) :- S0 =.. [K, N, Ms], ( K == struct ; K == union ), atom(N), N \== anon, is_list(Ms), !, R =.. [K, N, none].
ccl_tag_ref(B, B).
ccl_anon_tag_def(base(_, [S0])) :- S0 =.. [K, anon, Ms], ( K == struct ; K == union ), is_list(Ms).
%% THE FUNCTION THAT A CLEANUP NAMES, in clang's words where none fits (clang's Sema, handleCleanupAttr): one argument; in C a
%% function declared before the object, of one parameter, whose type is a pointer to the object's type, its qualifiers
%% aside, or a pointer to void; in C++ a name or a qualified name, which the desugaring resolves (cpp_cleanup_single/2)
ccl_cleanup_fn(none, L, _, _) :- !, ccl_refuse_line(L, ['\'cleanup\' attribute takes one argument']).
ccl_cleanup_fn(Ts, L, _, _) :- ( Ts == [] -> true ; ccl_attr_commas(Ts) ), !, ccl_refuse_line(L, ['\'cleanup\' attribute takes one argument']).
ccl_cleanup_fn([tok(id, N, _)], L, T, id(N)) :- !, ( ccl_lang(cpp) -> true ; ccl_cleanup_check(N, L, T) ).
ccl_cleanup_fn(Ts, _, _, F) :- ccl_lang(cpp), catch(phrase(ccl_qname(genv, expr, F), Ts), _, fail), !.
ccl_cleanup_fn(_, L, _, _) :- ccl_refuse_line(L, ['\'cleanup\' argument is not a function']).
ccl_cleanup_check(N, L, T) :-
    ( catch(ccl_declared(N, FT), _, fail) -> true ; ccl_refuse_line(L, ['use of undeclared identifier \'', N, '\'']) ),
    ( catch(ccl_resolve_type(FT, fn(_, Ps, _)), _, fail) -> true ; ccl_refuse_line(L, ['\'cleanup\' argument \'', N, '\' is not a function']) ),
    ( Ps = [P] -> true ; ccl_refuse_line(L, ['\'cleanup\' function \'', N, '\' must take 1 parameter']) ),
    ( P = param(PT, _) -> true ; P = param(PT, _, _) ),
    ( ccl_cleanup_fits(PT, T) -> true
    ; ccl_type_words(PT, A), ccl_type_words(ptr([], T), B),
      ccl_refuse_line(L, ['\'cleanup\' function \'', N, '\' parameter has type \'', A, '\' which is incompatible with type \'', B, '\'']) ).
ccl_cleanup_fits(PT, T) :- catch(ccl_resolve_type(PT, ptr(_, P)), _, fail), catch(ccl_resolve_type(P, R), _, fail),
    ( R = base(_, [void]) -> true ; catch(ck_same_type(R, T), _, fail) ).
ccl_type_words(T, A) :- ir_type_text(T, A0), ( atomic(A0) -> A = A0 ; term_to_atom(A0, A) ).   % a type that C's spelling does not reach, its term
ccl_term_subst(Old, New, X, Y) :- ( X == Old -> Y = New ; compound(X) -> X =.. [F|As0], ccl_term_subst_l(As0, Old, New, As), Y =.. [F|As] ; Y = X ).
ccl_term_subst_l([], _, _, []).
ccl_term_subst_l([A0|As0], Old, New, [A|As]) :- ccl_term_subst(Old, New, A0, A), ccl_term_subst_l(As0, Old, New, As).
%% A BINDING BY `auto &' OVER WHAT MAY BE NO LVALUE IS THE DESUGARING'S (1.6.133; [dcl.struct.bind]/3, [dcl.init.ref]/5):
%% `auto &[a, b] = make();' over a function's value built, the names bound into a copy, where clang++ says `non-const lvalue
%% reference to type 'P' cannot bind to a temporary of type 'P'' -- its bindings/4 says `lref', which the desugaring judges by
%% the initializer's value category. A name, a member, an element and what a pointer points to are lvalues by their form, and
%% keep the reader's road, each name noted (ccl_auto_ref_note/2): over a const object the desugaring makes it a reference to
%% const, where the rule of a const lvalue refused `int &c = cp.a' for `auto &[c, d] = cp;'
ccl_bindings_decl(L, v(Qs, R0), Ps, E, Ds) :- !, ccl_own_bound(L, Ps), ccl_bind_names(Ps, Ns), Ds = [bindings(L, v(Qs, R0), Ns, E)], ccl_declare_autos(Ns).   % a volatile head the desugaring's (1.6.185)
ccl_bindings_decl(L, Ref0, Ps, E, Ds) :-
    ccl_own_bound(L, Ps), ( Ref0 = c(R1) -> Const = yes ; R1 = Ref0, Const = no ), ( R1 == lref -> Ref = yes ; Ref = R1 ),
    (   R1 == lref, \+ ccl_lvalue_form(E) -> ccl_bind_names(Ps, Ns), Ds = [bindings(L, lref, Ns, E)], ccl_declare_autos(Ns)
    ;   Ref == yes, \+ memberchk(pack(_), Ps), ccl_type_of(E, T0), T0 \== unknown, \+ ccl_dependent_type(T0), \+ ccl_auto_type(T0), \+ ccl_has_ref_member(T0), \+ ( nb_current('$ccl_own_tuple_size', yes), catch(ccl_resolve_type(T0, base(_, _)), _, fail) )   % A BINDING BY VALUE IS THE DESUGARING'S (1.6.186): its names the members of a hidden copy, where the reader's road named a copy each, `&b - &a' not the members' distance
    ->  ccl_destructure(L, Ps, E, Ds0), ( Const == yes -> ccl_bind_consts(Ds0, Ds1) ; Ds1 = Ds0 ),
        ccl_bind_refs(Ds1, Ds2), ccl_bind_names(Ps, BNs), findall(N-T, ( member(declaration(_, _, _, [var(N, T, _)]), Ds1), \+ sub_atom(N, 0, 3, _, tmp) ), RTs), append(Ds2, ['$bind_names'(BNs, RTs)], Ds)   % the names marked a binding's for the desugaring (1.6.134): no reference in clang++'s words of one; each with its referenced type, decltype's (1.6.186)
    ;   ccl_bind_names(Ps, Ns), ( Const == yes -> RefD = c(Ref) ; RefD = Ref ), Ds = [bindings(L, RefD, Ns, E)], ccl_declare_autos(Ns) ).   % A BINDING THE READER CANNOT TYPE IS DEFERRED to the desugaring, as an `auto' it cannot infer is (0.49): libc++'s tree writes `auto [__parent, __child] = __find_equal(__key);', a member template's call no reader can type, and the read of <map> died on it
%% THE HEAD OF A STRUCTURED BINDING, `auto', `auto &', `auto &&' and each after `const' (1.6.134; the declaration's, a range-for's
%% and an init-statement's, one production): the names are copies, `no', or references, `yes'; `auto &' with no const is `lref'
%% (1.6.133); and A CONST HEAD IS `c(Ref)' ([dcl.struct.bind]/1: the cv-qualifiers are the hidden object's, so each name is
%% const) -- the const was read and dropped, and `const auto [u, v] = cp; v = 2;' and `const auto &[x, y] = np; x = 5;' built,
%% where clang++ says `cannot assign to variable 'v' with const-qualified type 'const int''
ccl_binding_head(Ref) --> ccl_bind_cv([], C), ccl_kw(auto), ( ccl_p('&&'), { R = yes } ; ccl_p('&'), { R = amp } ; { R = no } ), { ccl_binding_ref(C, R, Ref) }.
%% ... AND A VOLATILE HEAD (1.6.185; [dcl.struct.bind]/1, C++20's [depr.volatile.type]/3): `volatile auto [k, m] = s;' and `const
%% volatile auto' are `v(Qs, Ref)', the desugaring's, whose hidden object and names are volatile; it was `could not read this item'
ccl_bind_cv(Q0, Q) --> ccl_kw(const), { \+ memberchk(const, Q0) }, !, ccl_bind_cv([const|Q0], Q).
ccl_bind_cv(Q0, Q) --> ccl_kw(volatile), { \+ memberchk(volatile, Q0) }, !, ccl_bind_cv([volatile|Q0], Q).
ccl_bind_cv(Q, Q) --> [].
%% ... AND A RECORD WITH A REFERENCE MEMBER IS THE DESUGARING'S (1.6.134; [dcl.struct.bind]/5): a name bound to a reference member
%% is the reference's referent, whatever the binding's head -- the reader's declaration by inference copied it, so `auto [q, v] =
%% rr; q = 42;' over `struct R { int &r; int v; }' wrote a copy; the desugaring binds it (cpp_binding_vt/3)
ccl_has_ref_member(T) :- catch(ccl_members_of(T, Ms), _, fail), member(member(MT, _, _), Ms), nonvar(MT), ( MT = ref(_, _) ; MT = rref(_, _) ; catch(ccl_resolve_type(MT, arr(_, _)), _, fail) ), !.   % ... and an array member, which a declaration by inference decays to a pointer
ccl_binding_ref(Cv, R, v(Qs, R1)) :- memberchk(volatile, Cv), !, msort(Cv, Qs), ( R == amp -> ( memberchk(const, Cv) -> R1 = yes ; R1 = lref ) ; R1 = R ).
ccl_binding_ref([], amp, lref) :- !.
ccl_binding_ref([], R, R) :- !.
ccl_binding_ref([const], amp, c(yes)) :- !.
ccl_binding_ref([const], R, c(R)).
%% the names of a const binding that the reader typed: each declaration's type const at its top, the name declared again with it
ccl_bind_consts([], []).
ccl_bind_consts([declaration(L, S, B, [var(N, T, A)])|Ds], [declaration(L, S, B, [var(N, T1, A)])|Es]) :- \+ sub_atom(N, 0, 3, _, tmp), ccl_const_top(T, T1), !, ccl_declare(N, T1), ccl_bind_consts(Ds, Es).
ccl_bind_consts([D|Ds], [D|Es]) :- ccl_bind_consts(Ds, Es).
ccl_const_top(base(Q, S), base([const|Q], S)) :- is_list(Q), \+ memberchk(const, Q), !.
ccl_const_top(ptr(Q, T), ptr([const|Q], T)) :- is_list(Q), \+ memberchk(const, Q), !.
%% AN `auto &' OVER AN ARRAY IS THE DESUGARING'S TO DEDUCE (1.6.133): the reader's inferred type is decayed: `auto &o = arr;' was `int *&o = arr', refused (ccl_auto_decl/5)
ccl_auto_ref_deferred(E) :- catch(ccl_type_of(E, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, arr(_, _)), _, fail), !.
ccl_lvalue_form(E) :- compound(E), functor(E, F, _), memberchk(F, [id, member, arrow, index, deref]), !.
%% ... AND A NAME THAT `auto &' DECLARES WITH THE READER'S TYPE IS NOTED, '$ccl_auto_ref'(Name, Line), in the program's code: a
%% place may be const to the desugaring alone -- a value capture in a lambda that is not mutable --, and the desugaring then
%% makes the reference one to const (cpp_decl_pieces/6's clause of such a name). The AST is the same
ccl_auto_ref_note(N, L) :- ( ccl_lang(cpp), atom(N), integer(L), \+ nb_current('$ccl_lib_unit', yes) -> assertz('$ccl_auto_ref'(N, L)) ; true ).
ccl_auto_type(base(_, [auto])) :- !.                                                     % a local the reader left `auto' has no members to bind yet
ccl_auto_type(T) :- compound(T), T =.. [_, _, T1], ccl_auto_type(T1).
ccl_bind_names([], []).
ccl_bind_names([bind(N)|Ps], [N|Ns]) :- !, ccl_bind_names(Ps, Ns).
ccl_bind_names([skip|Ps], ['_'|Ns]) :- !, ccl_bind_names(Ps, Ns).
ccl_bind_names([pack(N)|Ps], [pack(N)|Ns]) :- !, ccl_bind_names(Ps, Ns).   % a binding pack (0.198): its elements named by the desugaring
ccl_bind_names([_|Ps], Ns) :- ccl_bind_names(Ps, Ns).
ccl_declare_autos([]).
ccl_declare_autos([N|Ns]) :- ( N == '_' -> true ; N = pack(_) -> true ; ccl_declare(N, base([], [auto])) ), ccl_declare_autos(Ns).
%% THE DECLARATORS OF A BLOCK-LEVEL DECLARATION, read with '$ccl_blockdecl' set (reader version 114): in a block `std::lock_guard<std::mutex> g(m);' with
%% `m' a member the class declares LATER (a complete-class context, [class.mem]/6) or a name the reader has not seen was the vexing parse -- a
%% function `g' taking an unnamed parameter of the type `m' (ccl_typedef_name's param rule below, which exists for a header's prototype that names a
%% type no included header declares). In a body the undeclared lone name is an argument. The flag is restored on success and on failure.
ccl_block_declarators(Env, Base, Ds, S0, S) :-
    ( nb_current('$ccl_blockdecl', Old) -> true ; Old = no ), nb_setval('$ccl_blockdecl', yes), b_setval('$ccl_cleanups', cs([])),   % the declaration's cleanups (1.6.8)
    (   ccl_init_declarators(Env, Base, Ds, S0, S), nb_setval('$ccl_blockdecl', Old)
    ;   nb_setval('$ccl_blockdecl', Old), fail ).
ccl_blockdecl :- nb_current('$ccl_blockdecl', yes).

%% THE LINE OF THE STATEMENT THAT A CALL STANDS IN (1.6.73; ccl_call_seen/2): each statement and each block item sets its first line,
%% backtrackably, for the record of what a call saw -- the desugaring asks the record at the statement's line, and `int r =' over
%% `later(1);' on the next line, or `return 10 *' over it, called the later overload, where clang++ calls the one that the call saw
%% GNU'S ATTRIBUTES ON A STATEMENT (1.6.196; clang's Parser::ParseStatementOrDeclaration): a list before a block, a `;', a statement's
%% keyword, or before anything where each of its names is a statement's attribute -- `__attribute__((nomerge)) f(x);',
%% `__attribute__((assume(x > 0)));', `__attribute__((musttail)) return f(x);' -- is the statement's; before any other token it
%% begins a declaration, as clang reads it. They were a syntax error or a call of `__attribute__'
ccl_gnu_stmt_ahead(NL, S, S) :- S = [tok(id, A, _)|_], memberchk(A, ['__attribute__', '__attribute']), ccl_gnu_stmt_lists(As, S, R),
    (   R = [tok(p, P, _)|_], memberchk(P, ['{', ';']) -> NL = none
    ;   R = [tok(kw, K, _)|_], memberchk(K, [if, while, for, do, switch, return, goto, break, continue, case, default]) -> NL = none
    ;   As \== [], \+ ( member(a(N, _, _), As), \+ ccl_stmt_attr(N) ) -> NL = none
    ;   ccl_lang(c), ccl_prog_text, R = [tok(id, F, FL), tok(p, P2, _)|_], P2 \== ':', ccl_in_block, \+ catch(ccl_typedef_of(F, _), _, fail), catch(ccl_declared(F, T), _, fail), nonvar(T), T \== unknown -> NL = FL ).
ccl_gnu_stmt_lists(As) --> [tok(id, A, _), tok(p, '(', _), tok(p, '(', _)], { memberchk(A, ['__attribute__', '__attribute']) }, !, ccl_attr_inner(Ts), [tok(p, ')', _), tok(p, ')', _)], { ccl_stmt_attr_items(Ts, As1) }, ccl_gnu_stmt_lists(As2), { append(As1, As2, As) }.
ccl_gnu_stmt_lists([]) --> [].
ccl_stmt_attr_items([], []) :- !.
ccl_stmt_attr_items([tok(p, ',', _)|Ts], As) :- !, ccl_stmt_attr_items(Ts, As).
ccl_stmt_attr_items([tok(K, W, L)|Ts], [a(N, L, Args)|As]) :- memberchk(K, [id, kw]), ccl_attr_bare(W, N), !, ( Ts = [tok(p, '(', _)|R0], ccl_attr_args(R0, Xs, R) -> Args = args(Xs) ; Args = none, R = Ts ), ccl_stmt_attr_items(R, As).
ccl_stmt_attr_items([_|Ts], As) :- ccl_stmt_attr_items(Ts, As).
ccl_attr_bare(W, N) :- ( atom_concat('__', W1, W), atom_concat(N, '__', W1) -> true ; N = W ).
ccl_stmt_attr(N) :- memberchk(N, [assume, fallthrough, nomerge, noinline, always_inline, musttail, suppress, opencl_unroll_hint, noconvergent, code_align]).
%% ... the assumption that an empty statement holds, and the words of the others
ccl_stmt_attrs(As0, As) :- ( As0 = [a(assume, L, args(Ts))], catch(phrase(ccl_expr(E), Ts), _, fail) -> As = [assume(L, E)] ; As = [] ).
ccl_stmt_attr_words([], _, _).
ccl_stmt_attr_words([a(N, L, Xs)|As], SL, S) :- ( N == assume, \+ Xs = args([_|_]) -> ( ccl_prog_text -> ccl_say_note(L, '\'assume\' attribute takes one argument', error, []) ; true ) ; ccl_stmt_attr_word(N, L, SL, S) ), ccl_stmt_attr_words(As, SL, S).
ccl_stmt_attr_word(musttail, L, SL, S) :- !, ccl_musttail_stmt(at(L, musttail), SL, S).
ccl_stmt_attr_word(N, L, _, _) :- memberchk(N, [noinline, always_inline]), !, ( ccl_prog_text -> atomic_list_concat(['attribute is ignored on this statement as it only applies to functions; use \'[[clang::', N, ']]\' on statements'], W), ccl_say_note(L, W, ' [-Wignored-attributes]', []) ; true ).
ccl_stmt_attr_word(nomerge, L, _, S) :- !, ( ( \+ ccl_prog_text ; ccl_holds_call(S) ) -> true ; ccl_say_note(L, '\'nomerge\' attribute is ignored because there exists no call expression inside the statement', ' [-Wignored-attributes]', []) ).
ccl_stmt_attr_word(assume, L, _, _) :- !, ( ccl_prog_text -> ccl_say_note(L, '\'assume\' attribute only applies to empty statements', error, []) ; true ).
ccl_stmt_attr_word(N, L, _, _) :- ccl_prog_text, memberchk(N, [unused, cold, hot, deprecated, packed, aligned, used, weak, section, noreturn, visibility, const, pure, warn_unused_result, naked, constructor, destructor, cleanup, format, nonnull]), !, atomic_list_concat(['\'', N, '\' attribute cannot be applied to a statement'], W), ccl_say_note(L, W, error, []).
ccl_stmt_attr_word(_, _, _, _).
ccl_holds_call(X) :- compound(X), ( X = call(_, _) -> true ; X =.. [_|As], member(A, As), ccl_holds_call(A) ), !.
%% CLANG'S musttail (1.6.196; clang's AttributeReference): `[[clang::musttail]] return f(x);' and GNU's form -- the return's call is
%% LLVM's `musttail call' (ir_musttail/3): the read notes the return's file and line, mt(File, Line, AttrLine, Spelling), among the
%% unit's folds, with the kind of its value, so that a kept read holds it. It was dropped, and fifty million mutual calls at -O0 took the stack's end
ccl_musttail_stmt(args(L), _, _) :- !, ( ccl_prog_text -> ccl_say_note(L, '\'clang::musttail\' attribute takes no arguments', error, []) ; true ).
ccl_musttail_stmt(at(L, Sp), SL, S) :- ( functor(S, return, _) -> ccl_here(F, _), ( S = return(_, E) -> ccl_mt_kind(E, K) ; K = other ), ccl_gnu_note(mt(F, SL, L, Sp, K)) ; ccl_prog_text -> atomic_list_concat(['\'', Sp, '\' attribute only applies to return statements'], W), ccl_say_note(L, W, error, []) ; true ).
ccl_mt_kind(paren(E), K) :- !, ccl_mt_kind(E, K).
ccl_mt_kind(E, K) :- ( E = call(_, _) -> K = call ; K = other ).   % a return of a call, or of another value, told apart from the others of its line
ccl_statement(Env, S) --> ccl_line(L), ccl_comma_here(S0), { ccl_stmt_line_now(O), b_setval('$ccl_stmt_line', L) }, ccl_statement_(Env, S), { b_setval('$ccl_stmt_line', O), ccl_unseq_here(S, S0) }.
%% ... C++'S -Wunsequenced AT THE READ (1.6.196, ir_unseq_words/2), a held word of the function; in a template none, whose instance would say it with clang's note
ccl_unseq_here(S, S0) :- ( ccl_lang(cpp), ccl_unseq_asked(S) -> ( S = '$splice'(Ss) -> true ; S = block([D|_]), S0 = [tok(kw, _, _)|_] -> Ss = [D] ; Ss = [S] ), forall(( member(S1, Ss), compound(S1), arg(1, S1, L), integer(L) ), ( catch(ir_unseq_words(S1, Ws), _, fail), Ws \== [], ccl_held_here(Ws, L, S0) -> true ; true )) ; true ).
%% ... the declaration of a condition, `if (int k = i++ + i)', which the read puts before its statement in a block of its own; a constructor's initializers, each
%% a full expression; and what a lambda's body says, which clang says at the lambda's end, before the function around it
ccl_unseq_inits(Ps, Is, L, S0) :- ( Is \== [], ccl_unseq_asked(part), integer(L) -> findall(N-T, ( member(P, Ps), ( P = param(T, N) ; P = param(T, N, _) ), atom(N) ), Ls),
        findall(W, ( member(init(_, As), Is), is_list(As), catch(ir_unseq_words(part(L, plain, As, Ls), Ws), _, fail), member(W, Ws) ), All), ( All == [] -> true ; ccl_held_here(All, L, S0) -> true ; true ) ; true ).
ccl_notes_mark(N) :- ( nb_current('$ccl_gnu_folds', Fs), is_list(Fs) -> length(Fs, N) ; N = 0 ).
ccl_notes_before(N) :- ( nb_current('$ccl_gnu_folds', Fs), is_list(Fs), length(Fs, M), K is M - N, K > 0, length(New, K), append(New, Old, Fs), member(h(_, _, _, _, _), New), Old = [h(_, _, _, _, Sc)|_] -> ccl_notes_split(Old, Sc, Hs, Rest), append([Hs, New, Rest], Fs1), nb_setval('$ccl_gnu_folds', Fs1) ; true ).
ccl_notes_split([X|Xs], Sc, [X|Hs], Rest) :- X = h(_, _, _, _, Sc1), Sc1 == Sc, !, ccl_notes_split(Xs, Sc, Hs, Rest).
ccl_notes_split(Xs, _, [], Xs).
ccl_unseq_asked(part) :- !, ccl_lang(cpp), \+ nb_current('$ccl_lib_unit', yes), \+ ccl_use_in_tmpl.
ccl_unseq_asked(S) :- compound(S), \+ nb_current('$ccl_lib_unit', yes), functor(S, F, _), memberchk(F, [expr, if, while, switch, do, return, for, declaration, block, '$splice']), \+ ccl_use_in_tmpl.
ccl_held_here(Ws, L, S0) :- nb_current('$ccl_file', F), atom(F), \+ catch(ir_hdr_lib_path(F), _, fail), ccl_held_put(Ws, F, L, S0, 50).
ccl_statement_(Env, S) --> ccl_compound(Env, S), !.
ccl_statement_(_, S) --> ccl_gnu_asm_stmt(S), !.
ccl_statement_(_, static_assert(L, E, M)) --> ccl_cpp, ccl_line(L), ccl_word(static_assert), !, ccl_static_assert(L, E, M).
ccl_statement_(_, assume(L, E)) --> ccl_cpp, ccl_line(L), ccl_p('['), ccl_p('['), ccl_id(assume), !, ccl_p('('), ccl_expr(E), ccl_p(')'), ccl_p(']'), ccl_p(']'), ccl_p(';').   % C++23: [[assume(e)]]; is a statement of its own, told to LLVM
ccl_statement_(Env, S) --> ccl_gnu_stmt_ahead(NL), { integer(NL) }, !, ccl_gnu_stmt_lists(_), { ccl_say_note(NL, 'expected identifier or \'(\'', error, []) }, ccl_statement(Env, S).   % a declaration of no type: clang's error, and the statement read on
ccl_statement_(Env, S) --> ccl_gnu_stmt_ahead(_), !, ccl_gnu_stmt_lists(As0), { ccl_stmt_attrs(As0, As) }, ( { As = [assume(L, E)], ccl_lang(c) }, ccl_p(';') -> { S = assume(L, E) } ; { As = [assume(L, E)] }, ccl_p(';') -> { S = assume(L, E) } ; ccl_line(SL), ccl_statement(Env, S), { ccl_stmt_attr_words(As0, SL, S) } ).
ccl_statement_(Env, S) --> ccl_p('['), ccl_p('['), { b_setval('$ccl_musttail', mt(none)) }, ccl_skip_attr, { nb_current('$ccl_musttail', mt(X)), X \== none, b_setval('$ccl_musttail', mt(none)) }, !, ccl_line(SL), ccl_statement(Env, S), { ccl_musttail_stmt(X, SL, S) }.   % clang's musttail (1.6.196)
ccl_statement_(Env, S) --> ccl_p('['), ccl_p('['), !, ccl_skip_attr, ccl_statement(Env, S).               % C++20: [[likely]] on a statement, dropped; and C23's [[fallthrough]] (1.6.82), which was a list literal
ccl_statement_(_, if(L, not(E), expr(L, contract_violation(assert, none, L)), none)) --> ccl_cpp, ccl_line(L), ccl_id(contract_assert), ccl_p('('), !, ccl_expr(E), ccl_p(')'), ccl_p(';').   % C++26's contract_assert(e); enforced (0.108)
ccl_statement_(_, co_return(L, none)) --> ccl_cpp, ccl_line(L), ccl_kw(co_return), ccl_p(';'), !.                            % coroutines: read, refused later
ccl_statement_(_, co_return(L, E)) --> ccl_cpp, ccl_line(L), ccl_kw(co_return), !, ccl_expr(E), ccl_p(';').
ccl_statement_(Env, if_consteval(L, Neg, T, E)) --> ccl_cpp, ccl_line(L), ccl_kw(if), ( ccl_p('!'), { Neg = yes } ; { Neg = no } ), ccl_kw(consteval), !,   % C++23: if consteval, if ! consteval
    ccl_compound(Env, T), ( ccl_kw(else), !, ccl_compound(Env, E) ; { E = none } ).
%% C++17's `if constexpr' TAKES AN INIT-STATEMENT too ([stmt.if]: the init-statement is always evaluated,
%% so it stays outside the branch that may be discarded). 0.42 gave `if constexpr' its own node and 0.43
%% gave `if' its init-statement, and the two were never joined -- the clause below cuts on `constexpr' and
%% nothing else could match, so libc++'s algorithm dispatch, written `if constexpr (using _SpecialAlg =
%% __specialized_algorithm<...>; _SpecialAlg::__has_algorithm)', stopped the read of `<algorithm>' at line
%% 6136 of 14177. A PARTIAL READ IS SILENT (0.44), so the summary simply held no `sort'.
ccl_statement_(Env, block(Items)) --> ccl_cpp, ccl_line(L), ccl_kw(if), ccl_kw(constexpr), ccl_p('('), ccl_for_init(Env, Init), !,
    ccl_expr(C), ccl_p(')'), ccl_statement(Env, T), ( ccl_kw(else), !, ccl_statement(Env, E) ; { E = none } ), { ccl_init_stmt(L, Init, Init1), ccl_init_stmt_items(Init1, [if_constexpr(L, C, T, E)], Items) }.
ccl_statement_(Env, if_constexpr(L, C, T, E)) --> ccl_cpp, ccl_line(L), ccl_kw(if), ccl_kw(constexpr), !, ccl_p('('), ccl_expr(C), ccl_p(')'), ccl_statement(Env, T), ( ccl_kw(else), !, ccl_statement(Env, E) ; { E = none } ).   % C++17: decided at compile time
ccl_statement_(Env, block(Items)) --> ccl_cpp, ccl_line(L), ccl_kw(if), ccl_p('('), ccl_for_init(Env, Init), !,                       % C++17: if (init; cond), a block of the two
    ccl_truth_expr(C), ccl_p(')'), ccl_statement(Env, T), ( ccl_kw(else), !, ccl_statement(Env, E) ; { E = none } ), { ccl_init_stmt(L, Init, Init1), ccl_init_redef(Init1, T), ccl_init_redef(Init1, E), ccl_init_stmt_items(Init1, [if(L, C, T, E)], Items) }.
%% C++26's `if (auto [a, b] = e)' ([stmt.pre]/2: a structured binding as the condition, the OBJECT converted to bool):
%% a temporary holds e, the names bind into it (bindings(L, yes, Ns, id(Tmp)), the desugaring's deferred road), and
%% the test is the temporary's -- a class through its operator bool, as any condition is
ccl_statement_(Env, block(Items)) --> ccl_cpp, ccl_line(L), ccl_kw(if), ccl_p('('), ccl_bind_cond(L, Tmp, Ds), ccl_p(')'), !,
    ccl_statement(Env, T), ( ccl_kw(else), !, ccl_statement(Env, E) ; { E = none } ), { append(Ds, [if(L, id(Tmp), T, E)], Items) }.
ccl_statement_(Env, block([D, if(L, id(N), T, E)])) --> ccl_cpp, ccl_line(L), ccl_kw(if), ccl_p('('), ccl_cond_decl(Env, L, N, D), ccl_p(')'), !,   % if (T x = e): the declaration, then the test of x
    ccl_statement(Env, T), ( ccl_kw(else), !, ccl_statement(Env, E) ; { E = none } ), { ccl_cond_redef(N, T), ccl_cond_redef(N, E) }.
ccl_statement_(Env, if(L, C, T, E)) --> ccl_line(L), ccl_kw(if), !, ccl_p('('), ccl_truth_expr(C), ccl_p(')'), ccl_statement(Env, T), ( ccl_kw(else), !, ccl_statement(Env, E) ; { E = none } ).
ccl_statement_(Env, for(L, none, none, none, block([D, if(L, not(id(N)), break(L), none), S]))) --> ccl_cpp, ccl_line(L), ccl_kw(while), ccl_p('('), ccl_cond_decl(Env, L, N, D), ccl_p(')'), !, ccl_statement(Env, S), { ccl_cond_redef(N, S) }.   % while (T x = e): x made and tested in each pass (1.6.78)
ccl_statement_(Env, while(L, C, S)) --> ccl_line(L), ccl_kw(while), !, ccl_p('('), ccl_truth_expr(C), ccl_p(')'), ccl_statement(Env, S).
ccl_statement_(Env, do(L, S, C)) --> ccl_line(L), ccl_kw(do), !, ccl_statement(Env, S), ccl_kw(while), ccl_p('('), ccl_line(LC), { ccl_do_line_note(L, LC), ccl_stmt_line_now(O), b_setval('$ccl_stmt_line', LC) }, ccl_truth_expr(C), { b_setval('$ccl_stmt_line', O) }, ccl_p(')'), ccl_p(';').   % the condition's calls at its own line (1.6.74, ccl_do_line_note/2)
%% A `for' IS A BLOCK (C17 6.8.5/5, [stmt.for]/1; 0.264): its init's names end with it, as a compound statement's do --
%% `double m = 0.5; for (int m = 0; ...) ...; println("{}", m);' printed the double by `%d', the loop's int still in scope
ccl_statement_(Env, S) --> ccl_line(L), ccl_kw(for), !, ccl_p('('), ccl_push_scope, ccl_for_rest(Env, L, S), ccl_pop_scope.
ccl_statement_(Env, try(L, Body, Catches)) --> ccl_cpp, ccl_line(L), ccl_kw(try), !, ccl_compound(Env, Body), ccl_catches(Env, Catches).
ccl_statement_(_, return(L, I)) --> ccl_cpp, ccl_line(L), ccl_kw(return), ccl_peek(p, '{'), !, ccl_initializer(I), ccl_p(';').   % return { a, b };
ccl_statement_(_, return(L, paren(E))) --> ccl_cpp, ccl_line(L), ccl_kw(return), ccl_p('('), ccl_expr(E), ccl_p(')'), ccl_peek(p, ';'), { ccl_paren_matters(E) }, !, ccl_p(';').   % `return (x);' (0.197): a parenthesized name's parentheses kept, which decltype(auto) makes a reference to it ([dcl.type.auto.deduct]/5)
ccl_statement_(_, return(L, E)) --> ccl_line(L), ccl_kw(return), ccl_expr(E0), !, ccl_p(';'), { ccl_lit_return(E0, E) }.
ccl_statement_(_, return(L)) --> ccl_line(L), ccl_kw(return), !, ccl_p(';').
ccl_statement_(_, break(L)) --> ccl_line(L), ccl_kw(break), !, ccl_p(';').
ccl_statement_(_, continue(L)) --> ccl_line(L), ccl_kw(continue), !, ccl_p(';').
ccl_statement_(_, igoto(L, E)) --> ccl_line(L), ccl_kw(goto), ccl_p('*'), !, ccl_expr(E), ccl_p(';').   % GNU'S COMPUTED GOTO, `goto *p;' (1.6.79)
ccl_statement_(_, goto(L, N)) --> ccl_line(L), ccl_kw(goto), !, ccl_id(N), ccl_p(';').
ccl_statement_(Env, block([Init1, switch(L, E, S)])) --> ccl_cpp, ccl_line(L), ccl_kw(switch), ccl_p('('), ccl_for_init(Env, Init), !,                % C++17: switch (init; e)
    ccl_expr(E), ccl_p(')'), ccl_statement(Env, S), { ccl_init_stmt(L, Init, Init1), ccl_init_redef(Init1, S) }.
ccl_statement_(Env, block([D, switch(L, id(N), S)])) --> ccl_cpp, ccl_line(L), ccl_kw(switch), ccl_p('('), ccl_cond_decl(Env, L, N, D), ccl_p(')'), !, ccl_statement(Env, S), { ccl_cond_redef(N, S) }.   % switch (T x = e) (1.6.78)
ccl_statement_(Env, switch(L, E, S)) --> ccl_line(L), ccl_kw(switch), !, ccl_p('('), ccl_expr(E), ccl_p(')'), ccl_statement(Env, S).
%% A LABEL'S BODY MAY BE A DECLARATION, which is a statement in C++ ([stmt.label], and C23's rule too):
%% libc++'s sort writes `case 2: __destruct_n __d(0); ...' and the read of `<algorithm>' stopped there.
ccl_statement_(Env, case(L, E, S)) --> ccl_line(L), ccl_kw(case), !, ccl_comma_here(CS), { b_setval('$ccl_in_case', yes) }, ccl_cond_expr(E0), ( ccl_p('...') -> ccl_cond_expr(E1), { E2 = gnu_range(E0, E1) } ; { E2 = E0 } ), ccl_p(':'), { b_setval('$ccl_in_case', no), ccl_uneval_at(L, E2, CS), ccl_ovf_full_at(L, E2, CS), ccl_comma_at(L, E2, CS, all), ccl_cpp_ub_check(L, E2, ['case value is not a constant expression']), ccl_cf(E2, E), ccl_c_const_note(L, E, ['expression is not an integer constant expression']), ccl_undecl_operand(E) }, ccl_label_body(Env, S).   % its commas (1.6.184)   % GNU'S CASE RANGE, `case 1 ... 3:' (1.6.79), its bounds the lowering's (ir_case_ranges/2)
ccl_statement_(Env, default(L, S)) --> ccl_line(L), ccl_kw(default), !, ccl_p(':'), ccl_label_body(Env, S).
%% defer(a, b) { body }  runs body at every exit of the enclosing scope, last
%% registered first, over the named variables as they then are (owner's rule:
%% scope-bound, like Cicili's cleanup); a call is never followed by a block
ccl_statement_(Env, defer(L, Vars, Body)) --> ccl_line(L), ccl_id(defer), ccl_p('('), ccl_defer_vars(Vars), ccl_p(')'), ccl_peek(p, '{'), !, ccl_compound(Env, Body).
ccl_statement_(Env, label(L, N, S)) --> ccl_line(L), ccl_id(N), ccl_p(':'), !, ccl_label_attrs, ccl_label_body(Env, S).   % GNU's attributes of the label first (1.6.167, ccl_label_attrs//0)
ccl_statement_(Env, label(L, N, S)) --> ccl_line(L), ccl_label_lead, ccl_id(N), ccl_p(':'), !, ccl_label_attrs, ccl_label_body(Env, S).   % ... and before the label, `__attribute__((unused)) out: ;' (1.6.169, ccl_label_lead//0)
ccl_statement_(_, empty) --> ccl_p(';'), !.
ccl_statement_(_, S) --> ccl_line(L), ccl_expr(E), ccl_p(';'), { ccl_stmt_of(L, E, S) }.   % a macro's result may be a statement
%% GNU'S ATTRIBUTES OF A LABEL (1.6.167; GCC's manual, Label Attributes; clang's ParseLabeledStatement): `out: __attribute__((unused));'
%% -- in C every `__attribute__' after the colon is the label's, in C++ only one that a `;' follows, a labeled declaration's
%% else. Read and dropped, with no note for a later declarator; it was read as a call of a function `__attribute__'
ccl_label_attrs(S0, S) :- S0 = [tok(id, A, _)|_], memberchk(A, ['__attribute__', '__attribute']), ccl_label_attr_run(S0, S1), ( ccl_lang(cpp) -> S1 = [tok(p, ';', _)|_] ; true ), !, S = S1.
ccl_label_attrs(S, S).
ccl_label_attr_run --> ccl_id(A), { memberchk(A, ['__attribute__', '__attribute']) }, !, ccl_p('('), ccl_p('('), ccl_balanced, ccl_p(')'), ccl_p(')'), ccl_label_attr_run.
ccl_label_attr_run --> [].
%% GNU's attributes before a label's name (1.6.169): clang reads them and says its word of each; the statement was no statement
ccl_label_lead(S0, S) :- S0 = [tok(id, A, _)|_], memberchk(A, ['__attribute__', '__attribute']), ccl_label_attr_run(S0, S), S = [tok(id, _, _), tok(p, ':', _)|_].
ccl_bind_cond(L, Tmp, [declaration(L, none, base([], [auto]), [var(Tmp, base([], [auto]), E)]), bindings(L, yes, Ns, id(Tmp))]) -->
    ( ccl_kw(const) ; [] ), ccl_kw(auto), ( ccl_p('&&') ; ccl_p('&') ; [] ), ccl_p('['), ccl_pattern(Ps), ccl_p(']'), ccl_p('='), ccl_expr(E),
    { ccl_own_bound(L, Ps), ccl_gensym(bindif, Tmp), ccl_note_item(declaration(L, none, base([], [auto]), [var(Tmp, base([], [auto]), E)])), ccl_bind_names(Ps, Ns), ccl_declare_autos(Ns) }.
%% a declaration as a condition: `T x = e', `auto x = e', its value the test
%% A CONDITION'S DECLARATION IS MADE AND TESTED IN EACH PASS OF A WHILE ([stmt.while]/2; 1.6.78): `while (T x = e) s' is `for
%% (;;) { T x = e; if (!x) break; s }' -- it was the declaration before the loop, its initializer evaluated once, so `while
%% (int x = f())' tested f()'s first value in every pass. Its name and the body's own block, an if's and its else's, are
%% one scope ([stmt.pre]/5): a declaration of the name there is clang++'s `redefinition of 'x''
ccl_cond_redef(N, block(Is)) :- member(I, Is), ccl_unlabel(I, declaration(Ld, Sto, _, Ws)), Sto \== extern, member(var(N0, _, _), Ws), N0 == N, integer(Ld), !, ccl_here(F, _), ccl_refuse_at(F, Ld, ['redefinition of \'', N, '\'']).
ccl_cond_redef(_, _).
%% ... and an if's or a switch's init-statement's names, and a range-for's ([stmt.if]/4, [stmt.switch]/4, [stmt.ranged]/1)
ccl_init_redef(declaration(_, _, _, Ds), S) :- !, forall(( member(var(N, _, _), Ds), atom(N) ), ccl_cond_redef(N, S)).
ccl_init_redef(_, _).
ccl_unlabel(case(_, _, S), D) :- !, ccl_unlabel(S, D).
ccl_unlabel(default(_, S), D) :- !, ccl_unlabel(S, D).
ccl_unlabel(label(_, _, S), D) :- !, ccl_unlabel(S, D).
ccl_unlabel(D, D).
ccl_var_names(T, Ns) :- findall(N, ccl_var_name(T, N), Ns).
ccl_var_name(T, _) :- var(T), !, fail.
ccl_var_name(var(N, _, _), N) :- atom(N), !.
ccl_var_name(T, N) :- compound(T), \+ T = init(_), arg(_, T, X), ccl_var_name(X, N).
ccl_cond_decl(Env, L, N, declaration(L, none, Base, [var(N, Ty, Init)])) --> ccl_decl_specs(Env, block, _, Base), ccl_init_declarator(Env, Base, var(N, Ty, Init)), { atom(N), Init \== none, ccl_note_item(declaration(L, none, Base, [var(N, Ty, Init)])) }.
%% C++: for (decl : range) S is for_each(L, var(N, T, none), Range, S); `auto', `auto &', `auto &&', `auto *' read as such
ccl_for_rest(Env, L, block([Init1, Out])) --> ccl_cpp, ccl_for_init(Env, Init), ccl_range_decl(Env, Decl), ccl_p(':'), !, ccl_range_expr(R), ccl_p(')'), ccl_statement(Env, S), { ccl_init_stmt(L, Init, Init1), ccl_range_stmt(L, Decl, R, S, Out) }.   % C++20: for (init; x : xs)
ccl_for_rest(Env, L, Out) --> ccl_cpp, ccl_range_decl(Env, Decl), ccl_p(':'), !, ccl_range_expr(R), ccl_p(')'), ccl_statement(Env, S), { ccl_var_names(Decl, Ns), forall(member(N, Ns), ccl_cond_redef(N, S)), ccl_range_stmt(L, Decl, R, S, Out) }.
ccl_for_rest(Env, L, Out) --> ccl_cpp, ccl_for_init(Env, Init), ccl_cond_decl(Env, L, N, D), ccl_p(';'), !, ccl_opt_expr(Step), ccl_p(')'), ccl_statement(Env, S),   % for (init; T x = e; step): x made and tested in each pass (1.6.78)
    { ccl_cond_redef(N, S), ( Step \== none, ccl_names_id(N, Step) -> ccl_gensym('$fstep', Lab), ccl_cont_goto(S, Lab, S1), ccl_cleanup_for(L, Init, none, none, block([D, if(L, not(id(N)), break(L), none), S1, label(L, Lab, expr(L, Step))]), Out) ; ccl_cleanup_for(L, Init, none, Step, block([D, if(L, not(id(N)), break(L), none), S]), Out) ) }.
ccl_for_rest(Env, L, Out) --> ccl_for_init(Env, Init), ccl_opt_expr(C0), { ccl_iop_truth(C0, C) }, ccl_p(';'), ccl_opt_expr(Step), ccl_p(')'), ccl_statement(Env, S), { ccl_cleanup_for(L, Init, C, Step, S, Out) }.
%% ... AND ITS STEP NAMES IT ([stmt.for]/1, [stmt.pre]/2; 1.6.79, 1.6.80): `for (; int x = next(); s += x)' was `use of undeclared
%% identifier 'x'', the step standing outside the body's block that declares x. The step is the block's last statement, behind a
%% label of the desugaring's own, `{ statement expression ; }' as [stmt.for]/1 writes it, and each `continue' of the body's own
%% loop a goto to it, so x, of any type, is in scope in the step and destroyed after it (1.6.79 declared a scalar ahead)
ccl_names_id(N, T) :- compound(T), ( T = id(N0), N0 == N -> true ; T =.. [_|As], member(A, As), ccl_names_id(N, A) ), !.
ccl_cont_goto(T, _, T) :- \+ compound(T), !.
ccl_cont_goto(continue(Lc), Lab, goto(Lc, Lab)) :- !.
ccl_cont_goto(T, _, T) :- ( T = for(_, _, _, _, _) ; T = while(_, _, _) ; T = do(_, _, _) ; T = for_each(_, _, _, _) ), !.   % a nested loop's continue is its own
ccl_cont_goto(T, Lab, T1) :- T =.. [F|As], ccl_cont_goto_args(As, Lab, Bs), T1 =.. [F|Bs].
ccl_cont_goto_args([], _, []).
ccl_cont_goto_args([A|As], Lab, [B|Bs]) :- ccl_cont_goto(A, Lab, B), ccl_cont_goto_args(As, Lab, Bs).
%% a for's declaration with a cleanup (1.6.8): its pieces a block's, ahead of the loop, as the autodrop makes them (ccl_amv_stmt/3)
ccl_cleanup_for(L, cdecl(Base, Ds, Cs), C, Step, S, block(Is)) :- !, ccl_cleanup_pieces(Ds, Cs, L, none, Base, Ps), append(Ps, [for(L, none, C, Step, S)], Is).
ccl_cleanup_for(L, Init, C, Step, S, for(L, Init, C, Step, S)).
%% THE RANGE OF A RANGE-FOR MAY BE A BRACED LIST ([stmt.ranged], for-range-initializer: expr-or-braced-init-list; reader version 112, 0.117):
%% `for (int v : {4, 9, 1, 7})' and `for (auto s : {"a", "b"})' were a syntax error. The list is the backing array of the
%% initializer_list it would make -- a local array of the first item's type, decayed and unqualified as `:=' has it -- iterated
%% as any array is, in a block of its own. An untypable first item keeps the braced range (the desugaring refuses it by name).
ccl_range_expr(R) --> ccl_peek(p, '{'), !, ccl_initializer(R).
ccl_range_expr(R) --> ccl_expr(R).
ccl_range_stmt(L, Decl, init(Items), S, block([declaration(L, none, Base, [var(Tmp, arr(int(N), ET), init(Items))]), for_each(L, Decl, id(Tmp), S)])) :-
    Items = [item(_, E0)|_], length(Items, N), ccl_type_of(E0, T0), T0 \== unknown, !,
    ccl_decay(T0, T1), ccl_strip_quals(T1, ET), ccl_base_of(ET, Base), ccl_gensym('$rg', Tmp).
ccl_range_stmt(L, Decl, R, S, for_each(L, Decl, R, S)).
ccl_range_decl(_, bindings(Ref, Ns)) --> ccl_line(L), ccl_binding_head(Ref), ccl_p('['), !, ccl_pattern(Ps), ccl_p(']'), { ccl_own_bound(L, Ps), ccl_bind_names(Ps, Ns), ccl_declare_autos(Ns) }.   % `for (auto &[k, v] : m)': a structured binding as the declaration, deferred to the desugaring as bindings/4 (the element's type is the iterator's)
ccl_range_decl(_, var(N, T, none)) --> ( ccl_kw(const) ; [] ), ccl_kw(auto), !, ( ccl_p('&&'), !, { T = rref([], base([], [auto])) } ; ccl_p('&'), !, { T = ref([], base([], [auto])) } ; ccl_p('*'), !, { T = ptr([], base([], [auto])) } ; { T = base([], [auto]) } ), ccl_id(N).
ccl_range_decl(Env, var(N, T, none)) --> ccl_decl_specs(Env, block, _, Base), ccl_declarator(Env, Base, N, T).
ccl_catches(Env, [catch(P, B)|Cs]) --> ccl_kw(catch), !, ccl_p('('), ( ccl_p('...'), !, { P = any } ; ccl_param(Env, P) ), ccl_p(')'), ccl_compound(Env, B), ccl_catches(Env, Cs).
ccl_catches(_, []) --> [].
ccl_label_body(_, empty) --> ccl_peek(p, '}'), !, ccl_line(L), ccl_comma_here(S0), { ( ccl_lang(cpp) -> \+ ccl_std_at_least(23) ; \+ ccl_c23_ ) -> ccl_ext_word(label_end, L, S0, 5100) ; true }.                                              % C++23 (and C23): a label at the end of a block
ccl_label_body(Env, S) --> ccl_statement(Env, S), !.
ccl_label_body(Env, S) --> ccl_block_item(Env, _, S).

ccl_defer_vars([id(V)|Vs]) --> ccl_id(V), ( ccl_p(','), !, ccl_defer_vars(Vs) ; { Vs = [] } ).
ccl_defer_vars([]) --> [].
ccl_for_init(_, bindings(Ds)) --> ccl_cpp, ccl_line(L), ccl_binding_head(Ref),   % C++17: `if (auto [a, b] = f(); c)', the binding as the init-statement
    ccl_p('['), ccl_pattern(Ps), ccl_p(']'), ccl_p('='), !, ccl_expr(E), ccl_p(';'), { ccl_bindings_decl(L, Ref, Ps, E, Ds) }.
ccl_for_init(Env, alias(N, T)) --> ccl_cpp, ccl_kw(using), !, ccl_id(N), { ccl_own_not(N) }, ccl_p('='), ccl_alias_rhs(Env, T), { ccl_add_env(N), ccl_note_item(typedef(0, [var(N, T, none)])) }.   % C++23: an alias in an init-statement
ccl_for_init(_, decl(Base, Ds)) --> ccl_line(L), ccl_id(N), ccl_p(':='), !, { ccl_own_not(N) }, ccl_expr(E0), ccl_tie_name(Y), ccl_p(';'), { ccl_lit_resolve(E0, none, E), ccl_infer_decl(L, N, E, Y, D), D = declaration(_, _, Base, Ds), ccl_note_item(D) }.
ccl_for_init(Env, Init) --> ccl_decl_specs(Env, block, _, Base), { b_setval('$ccl_cleanups', cs([])) }, ccl_init_declarators(Env, Base, Ds0), ccl_p(';'), !, { ccl_lit_vars(Ds0, Ds1), ccl_of_vars(Ds1, Ds2), ccl_for_born(Ds2, Ds), ccl_note_item(declaration(0, none, Base, Ds)),
    nb_getval('$ccl_cleanups', cs(Cs)), ( member(_-c(_, _), Cs) -> Init = cdecl(Base, Ds, Cs) ; Init = decl(Base, Ds) ) }.   % a cleanup's object: cdecl/3, its pieces made where the statement is (1.6.8, ccl_cleanup_for/6)
ccl_for_init(_, E) --> ccl_opt_expr(E), ccl_p(';').
ccl_init_stmt(_, bindings(Ds), init_items(Ds)) :- !.                                          % several items: spliced into the block by ccl_init_stmt_items
ccl_init_stmt(L, cdecl(Base, Ds, Cs), '$splice'(Ps)) :- !, ccl_cleanup_pieces(Ds, Cs, L, none, Base, Ps).   % its objects' cleanups (1.6.8)
ccl_init_stmt(L, decl(Base, Ds), declaration(L, none, Base, Ds)) :- !.
ccl_init_stmt(L, alias(N, T), typedef(L, [var(N, T, none)])) :- !.
ccl_init_stmt(_, none, empty) :- !.
ccl_init_stmt(L, E, expr(L, E)).
%% NOT ccl_init_items/3: that is the braced initializer's DCG nonterminal ccl_init_items//1 once the DCG adds its two
%% arguments -- the collision read a token list as an item on a backtrack and raised an instantiation error deep in
%% libc++'s variant (found by a hunk bisect against HEAD and a per-item catch, four minutes a read)
ccl_init_stmt_items(init_items(Ds), Rest, Items) :- !, append(Ds, Rest, Items).
ccl_init_stmt_items(I, Rest, [I|Rest]).
ccl_opt_expr(E) --> ccl_expr(E), !.
ccl_opt_expr(none) --> [].

%% ---- expressions, by precedence ----------------------------------------------
%% ... A COMMA GROUPS TO THE LEFT (1.6.196; C17 6.5.17's grammar, [expr.comma]/1): `a, b, c' is comma(comma(a, b), c), so that the word of the second comma is
%% of the comma before it, `left operand of comma operator has no effect', as clang says of `c = 1, a == b, b;' -- it was comma(a, comma(b, c)), and
%% said the comparison's, `equality comparison result unused'; `a, (b, c)' keeps its own group
ccl_expr(E) --> ccl_assign_expr(A), ccl_expr_more(A, E).
ccl_expr_more(A, E) --> ccl_p(','), !, ccl_assign_expr(B), ccl_expr_more(comma(A, B), E).
ccl_expr_more(E, E) --> [].

%% the left of an assignment is read once, as a conditional expression, and
%% the operator looked for after it (the C grammar's unary-expression there
%% had every non-assignment expression's first operand parsed twice)
ccl_assign_expr(E) --> ccl_cond_expr(A), ccl_assign_rest(A, E).
ccl_assign_rest(A, E) --> ccl_assign_op(Op), !, ccl_assign_right(R0), { ccl_lit_assign(Op, A, R0, R), ccl_iop_assign(Op, A, R, E) }.
ccl_assign_rest(E, E) --> [].
%% the right side of an assignment may be a BRACED LIST in C++ ([expr.ass]/9: `x = {}' value-initializes the left
%% side, `x = {a, b}' list-initializes it), which is how libc++'s __policy_func move constructor empties the one it
%% moved from, `__f.__func_ = {};'.
ccl_assign_right(I) --> ccl_cpp, ccl_peek(p, '{'), !, ccl_initializer(I).
ccl_assign_right(E) --> ccl_assign_expr(E).
ccl_assign_op(Op) --> ccl_p(Op), { memberchk(Op, ['=', '*=', '/=', '%=', '+=', '-=', '<<=', '>>=', '&=', '^=', '|=']) }.

ccl_cond_expr(E) --> ccl_lor(C), ( ccl_p('?'), !, ( ccl_p(':'), !, ccl_cond_expr(B), { ccl_gnu_cond(C, B, E) } ; ccl_expr(A), ccl_p(':'), ccl_cond_expr(B), { ccl_iop_truth(C, C1), E = cond(C1, A, B) } ) ; { E = C } ).
%% GNU'S CONDITIONAL WITH NO MIDDLE OPERAND (1.6.22): `x ?: y' is `x ? x : y' with x evaluated once, as clang reads it, in
%% C and in C++. An operand that no evaluation changes -- a constant, a name, a member of one -- is read twice, which keeps
%% a constant one a constant (`enum { E = 0 ?: 4 }') and C++'s lvalue of two names (`int &e = (x ?: y);'); any other is
%% held in a temporary of its type, a statement expression: `getenv("X") ?: "none"' calls getenv once
ccl_gnu_cond(C, B, cond(C, C, B)) :- ccl_gnu_cond_plain(C), !.
ccl_gnu_cond(C, B, stmt_expr(block([declaration(0, none, base([], [typeof(T)]), [var(N, base([], [typeof(T)]), C)]), expr(0, cond(id(N), id(N), B))]))) :-
    ccl_typeof_here(C, T0), ( T0 = arr(_, ET) -> T = ptr([], ET) ; T0 = fn(_, _, _) -> T = ptr([], T0) ; T = T0 ), ccl_gensym('$gnucond', N).
ccl_gnu_cond_plain(E) :- ( E = int(_) ; E = uint(_) ; E = long(_) ; E = ulong(_) ; E = chr(_) ; E = float(_) ; E = str(_) ; E = id(_) ; E = scoped(_, _) ), !.
ccl_gnu_cond_plain(member(X, _)) :- ccl_gnu_cond_plain(X).
ccl_gnu_cond_plain(arrow(X, _)) :- ccl_gnu_cond_plain(X).

%% the binary operators, one rule for the ten levels of precedence: an
%% operand, then every operator that binds at least as tightly as Min, its
%% right side read with the tighter operators only (precedence climbing), so
%% `a - b - c' is bin(-, bin(-, a, b), c) and `a + b * c' is bin(+, a, bin(*, b, c))
%% as the level-per-class cascade gave them -- at one look per token where
%% the cascade descended ten levels for every operand
ccl_lor(E) --> ccl_binary(1, E).
ccl_shift(E) --> ccl_binary(8, E).                                                % a template argument: shift and above, so its `>' closes
ccl_binary(Min, E) --> ccl_cast_expr(A), ccl_binary_rest(Min, A, E).
ccl_binary_rest(Min, A, E) --> ccl_peek(p, Op), ccl_line(L), ccl_comma_here(S0), { ccl_far(L), ccl_binop(Op, P), P >= Min, ccl_op_open(Op) }, !, ccl_p(Op), { P1 is P + 1 }, ccl_binary(P1, B), { ccl_chained_cmp(Op, A, B, L, S0), ccl_iop_binary(Op, A, B, X) }, ccl_chained_next(X), ccl_binary_rest(Min, X, E).
ccl_binary_rest(_, E, E) --> [].
%% A CHAINED COMPARISON IS CLANG'S ERROR (1.6.196; clang 23's -Wparentheses, an error by default, in C and C++): a relational operator whose left
%% operand is a comparison in no parentheses, `i < j < 3', `i == j < 3', is `chained comparison 'X < Y < Z' does not behave the same as
%% a mathematical expression' at the operator's line, in an operand that is not evaluated and in a constant too; `(i < j) < 3' and `i < j == 3' are none, nor
%% a class's operators in C++. Each was built. `-Wno-parentheses' takes it, `-Wno-error=parentheses' makes it a warning
ccl_chained_cmp(Op, A, B, L, S) :- ( ccl_lang(cpp) -> true ; nb_current('$ccl_macro_file', yes) ), nonvar(A), A = bin(Op0, X, Y), memberchk(Op, ['<', '>', '<=', '>=']), ccl_comma_cmp(Op0, _), nb_current('$ccl_chain', N), length(S, N), \+ nb_current('$ccl_lib_unit', yes),   % C's are the file's tokens' (dr_chain_words/2), which see a macro's parentheses
    integer(L), nb_current('$ccl_file', F), atom(F), \+ catch(ir_hdr_lib_path(F), _, fail), ( ccl_lang(cpp) -> \+ ccl_use_in_tmpl, forall(member(E, [X, Y, B]), catch(( ccl_type_of(E, T), T \== unknown, ccl_resolve_type(T, R), ( ccl_is_integer(R) ; ccl_is_float(R) ; R = ptr(_, _) ) ), _, fail)) ; true ), !,
    ccl_word_put([chained_cmp(Op0, Op)], F, L, S, 4000).
ccl_chained_cmp(_, _, _, _, _).
%% ... a comparison that the operators before made stands with no parentheses: the place after it is noted where a relational operator follows
ccl_chained_next(X, S, S) :- ( nonvar(X), X = bin(Op, _, _), ccl_comma_cmp(Op, _), S = [tok(p, P, _)|_], memberchk(P, ['<', '>', '<=', '>=']) -> length(S, N), b_setval('$ccl_chain', N) ; true ).
%% inside a template argument (`'$ccl_targ' > 0) a `>' or `>>' closes it and is no operator; parentheses open the operators again
ccl_op_open(Op) :- ( Op == '>' ; Op == '>>' ), !, nb_getval('$ccl_targ', 0).
ccl_op_open(_).
ccl_targ_enter :- nb_getval('$ccl_targ', D), D1 is D + 1, nb_setval('$ccl_targ', D1).
ccl_targ_leave :- nb_getval('$ccl_targ', D), D1 is D - 1, nb_setval('$ccl_targ', D1).
ccl_targ_save(D) :- nb_getval('$ccl_targ', D), nb_setval('$ccl_targ', 0).
ccl_targ_restore(D) :- nb_setval('$ccl_targ', D).
ccl_binop('||', 1). ccl_binop('&&', 2). ccl_binop('|', 3). ccl_binop('^', 4). ccl_binop('&', 5).
ccl_binop('==', 6). ccl_binop('!=', 6). ccl_binop('<', 7). ccl_binop('>', 7). ccl_binop('<=', 7). ccl_binop('>=', 7).
ccl_binop('<=>', 7.5).                                                        % C++20: below the relational, above the shifts
ccl_binop('<<', 8). ccl_binop('>>', 8). ccl_binop('+', 9). ccl_binop('-', 9). ccl_binop('*', 10). ccl_binop('/', 10). ccl_binop('%', 10).
%% OPERATORS ON INSTANCES (0.266; CCLLIB.md's phase 0.9), in C: a type macro gives its instances operators by the names of
%% the functions its items define, as it gives its drop (`<name>_drop') and its literal (`<name>_from'): where the left
%% operand is an object of an instance's type (ccl_iop_inst/2) and the instance's function is declared, the reader writes
%% the operator as its call -- `v[i]' is `*<name>_index(&v, i)', an lvalue; `a == b' `<name>_eq(a, b)' and `a != b' its
%% `!'; `a < b' `<name>_lt(a, b)', `>' `lt(b, a)', `<=' `!lt(b, a)', `>=' `!lt(a, b)'; `+ - * /' `_add', `_sub', `_mul',
%% `_div'; `out << x' `<name>_shl_<word>(out, x)' and `in >> x' `<name>_shr_<word>(in, &x)', the word x's type's
%% (ccl_type_word/2: `int', `double', `ptr_char'), and on their left a pointer to the instance too, so that `out << a <<
%% b' chains on what `<<' answers. An operand goes by its address where the function's parameter is a pointer, by its
%% value where it is not (ccl_iop_arg/5): the macro decides, and `a + b + c' chains by value. Refused by name: an
%% operator that the type macro does not define; where the address goes, an operand that is no lvalue or of another
%% type; an instance on the right of an operator whose left operand is none; a right operand of `>>' that is no lvalue.
%% C reads no other operator over a struct. IN C++ TOO (0.270; CCLLIB.md's phase 0.10), where the type macro defines the
%% operator's function (ccl_iop_declared/2); where it does not, the operator is C++'s own, which the desugaring looks up --
%% the program's `operator*(pt_double, double)' or the library's -- and so is one whose instance is on the right alone
%% (`2.0 * b'). An operand of a reference type is the object it refers to ([expr.type]/1), so `p == q' over two
%% `const pt<double> &' is `pt_double_eq(&p, &q)'. A library header's read takes no instance's operator.
%% PART 2 (0.284): the table has `% & | ^' too (`_mod', `_and', `_or', `_xor'); A FUNCTION NAMED WITH THE WORD OF THE
%% RIGHT OPERAND'S TYPE GOES FIRST for every operator whose function takes that operand second (`text_add_ptr_char'
%% before `text_add', as `tbuf_char_shl_int' was the one form of `<<'), and the plain name after it, so `b << 3' is
%% `<name>_shl(b, 3)' where the macro defines no `_shl_int'; the right operand of `>>' goes by its address where the
%% function's parameter is a pointer -- a stream reads into it --, and by its value where it is not, a shift by a
%% number. `-a' and `~a' are `<name>_neg(a)' and `<name>_compl(a)' (ccl_iop_unary/4). A COMPOUND ASSIGNMENT is the call
%% of its own function, `a += b' `<name>_add_assign(&a, b)', the typed name first (ccl_iop_assign/4): it changes the
%% object in its place, where `a = a + b' would make a second one. `v[i]' IS A VALUE where the macro defines `_item'
%% and no `_index' -- an element that has no address, a bit of a set of bits --, and `v[i] = x' is then
%% `<name>_set_item(&v, i, x)'.
ccl_iop_index(A, I, X) :- ccl_iop_inst(A, N), !, ccl_iop_index_(N, A, I, X).
ccl_iop_index(A, I, index(A, I)).
ccl_iop_index_(N, A, I, X) :- atom_concat(N, '_index', F), ccl_iop_declared(F, Ps), !, ccl_iop_args([A, I], Ps, '[]', N, Args), X = deref(call(id(F), Args)).
ccl_iop_index_(N, A, I, X) :- atom_concat(N, '_item', F), ccl_iop_declared(F, Ps), !, ccl_iop_args([A, I], Ps, '[]', N, Args), X = call(id(F), Args).
ccl_iop_index_(_, A, I, index(A, I)) :- ccl_lang(cpp), !.
ccl_iop_index_(N, _, _, _) :- ccl_iop_undefined('[]', N, index).
ccl_iop_binary(Op, A, B, X) :- ccl_iop_word(Op, Fw, Order), ( ccl_iop_inst(A, N) -> true ; memberchk(Op, ['<<', '>>']), ccl_iop_ptr_inst(A, N) ),
    (   ccl_iop_own(Op, Ow), ccl_iop_typed(N, Ow, B, F), ccl_iop_declared(F, Ps) -> O = ab
    ;   ccl_iop_own(Op, _), ccl_iop_typed_form(Fw, Order, Tw, O), ccl_iop_typed(N, Tw, B, F), ccl_iop_declared(F, Ps) -> true   % `<=' AND `>=' BY THE RIGHT OPERAND'S TYPE BEFORE THE PLAIN FORMS (1.6.132): `p <= NULL' over a unique_ptr is `!_gt_ptr_void', where the plain `_le', which takes two pointers, was asked first and refused the operand
    ;   ccl_iop_own(Op, Ow), ccl_iop_pick(Ow, ab, N, B, F, Ps, O) -> true
    ;   ccl_iop_pick(Fw, Order, N, B, F, Ps, O) -> true
    ;   ccl_iop_alias_pick(Op, N, B, F, Ps, O) -> true
    ;   \+ ccl_lang(cpp), ccl_iop_no_fn(Op, Fw, N, B) ), !,
    ccl_iop_make(Op, O, N, F, Ps, A, B, X).
ccl_iop_binary(Op, A, B, X) :- ccl_iop_word(Op, _, _), ccl_iop_inst(B, N), \+ ccl_iop_inst(A, _), ccl_iop_mirror(Op, Mw, Mo0, Swap),
    (   ccl_iop_mirror_own(Op, Ow), ccl_iop_typed(N, Ow, A, F), ccl_iop_declared(F, Ps) -> Mo = ab
    ;   ccl_iop_typed(N, Mw, A, F), ccl_iop_declared(F, Ps) -> Mo = Mo0
    ;   \+ ccl_lang(cpp), ccl_iop_mirror_refused(Op, N, Mw, A) ), !,
    ( Swap == yes -> Os = [B, A] ; Os = [A, B] ),
    ccl_iop_args(Os, Ps, Op, N, Args), C = call(id(F), Args), ( Mo == not_ab -> X = not(C) ; X = C ).
ccl_iop_binary(Op, A, B, bin(Op, A1, B1)) :- ( Op == '&&' ; Op == '||' ), !, ccl_iop_truth(A, A1), ccl_iop_truth(B, B1).
ccl_iop_binary(Op, A, B, bin(Op, A, B)).
%% `<=' AND `>=' ASK THE TYPE MACRO'S OWN FUNCTION FIRST (0.304): `<name>_le' and `<name>_ge', named with the right
%% operand's word and plain, the operands in their order; the negations of `>' and `<' after them, which hold for a
%% total order alone -- over an unordered pair, a NaN, C++20's `<=' and `>=' are false, as `<' and `>' are, and the
%% negations were true. With the instance on the right the other one's: `x <= o' is `o >= x', `<name>_ge_<x's word>'
ccl_iop_own('<=', le).   ccl_iop_own('>=', ge).
ccl_iop_mirror_own('<=', ge).   ccl_iop_mirror_own('>=', le).
%% AN OPERATOR MAY HAVE A SECOND SPELLING (1.3.1; CCLLIB.md's phase 1d): `<<` and `>>` over an iostream are its
%% `_write_<word>` and `_read_<word>`, where a bitset's shifts are its `_shl_<word>` and `_shr_<word>`. The operator's own
%% word is asked first, so no shift changes; the second word is asked after it, and its TYPED form alone, since the plain
%% `<name>_write` and `<name>_read` are the stream's own bytes functions (three arguments). A type that has no form of
%% the second word is refused by name, as a type that has none of the first is.
ccl_iop_alias('<<', write).
ccl_iop_alias('>>', read).
ccl_iop_alias_pick(Op, N, B, F, Ps, ab) :- ccl_iop_alias(Op, W), ccl_iop_typed(N, W, B, F), ccl_iop_declared(F, Ps), !.
%% an operator's function and its operands' order, and whether its call is negated
ccl_iop_word('==', eq, ab).   ccl_iop_word('!=', eq, not_ab).
ccl_iop_word('<', lt, ab).    ccl_iop_word('>', lt, ba).    ccl_iop_word('<=', lt, not_ba).   ccl_iop_word('>=', lt, not_ab).
ccl_iop_word('+', add, ab).   ccl_iop_word('-', sub, ab).   ccl_iop_word('*', mul, ab).       ccl_iop_word('/', div, ab).
ccl_iop_word('%', mod, ab).   ccl_iop_word('&', and, ab).   ccl_iop_word('|', or, ab).        ccl_iop_word('^', xor, ab).
ccl_iop_word('<<', shl, ab).  ccl_iop_word('>>', shr, ab).
%% AN OPERATOR WHOSE LEFT OPERAND IS NO INSTANCE AND WHOSE RIGHT ONE IS (0.291; what a string needs: `"abc" == s',
%% `"<" + s'): a relation is the instance's own, named with the word of the left operand's type, its operands exchanged
%% -- `x == s' is `<name>_eq_<x's word>(s, x)', `x < s' is `s > x', `<name>_gt_<word>' --, and every other operator is
%% the function named `r' and its word, its operands in their order: `x + s' is `<name>_radd_<x's word>(x, s)'. C++
%% writes such operators as free functions; C has none, and the reader finds the function by the instance on the right
ccl_iop_mirror('==', eq, ab, yes) :- !.
ccl_iop_mirror('!=', eq, not_ab, yes) :- !.
ccl_iop_mirror('<', gt, ab, yes) :- !.
ccl_iop_mirror('>', lt, ab, yes) :- !.
ccl_iop_mirror('<=', lt, not_ab, yes) :- !.
ccl_iop_mirror('>=', gt, not_ab, yes) :- !.
ccl_iop_mirror(Op, W, ab, no) :- ccl_iop_word(Op, Fw, _), atom_concat(r, Fw, W).
%% in C, the operator refused by the name of the function that the type macro does not define, for the first word of
%% the left operand's type
ccl_iop_mirror_refused(Op, N, Mw, A) :-
    ( ccl_arg_type_words(A, [W|_]) -> atomic_list_concat([N, '_', Mw, '_', W], F) ; atomic_list_concat([N, '_', Mw, '_<the type''s word>'], F) ),
    ccl_iop_fail(['the operator ', Op, ' of ', N, ' takes the object on its left: its type macro defines no ', F]).
%% the call: the operands in the function's order, each by its address where the parameter is a pointer to the instance;
%% on the left of `<<' and `>>' a pointer to the instance goes as it is
ccl_iop_make(Op, Order, N, F, Ps, A, B, X) :-
    ccl_iop_right(Op, N, Ps, B, B1),
    ( memberchk(Order, [ab, not_ab]) -> Os = [A, B1] ; Os = [B1, A] ),
    (   memberchk(Op, ['<<', '>>']), ccl_iop_ptr_inst(A, _), Ps = [_|Ps1] -> ccl_iop_args([B1], Ps1, Op, N, Bs), Args = [A|Bs]
    ;   ccl_iop_args(Os, Ps, Op, N, Args) ),
    C = call(id(F), Args), ( memberchk(Order, [not_ab, not_ba]) -> X = not(C) ; X = C ).
ccl_iop_right('>>', N, [_, P|_], B, B1) :- ccl_iop_param_ptr(P), !,
    ( ccl_iop_lvalue(B) -> B1 = addr(B) ; ccl_iop_fail(['the operator >> of ', N, ' reads into its right operand, which is no lvalue']) ).
ccl_iop_right(_, _, _, B, B).
ccl_iop_param_ptr(P) :- ( P = param(PT, _) -> true ; P = param(PT, _, _) ), catch(ccl_resolve_type(PT, ptr(_, _)), _, fail).
%% the operator's function, its parameters and the order of its operands: `<name>_<word>_<the word of the right
%% operand's type>' where the type macro defines it, the operands in their order (`tbuf_char_shl_int',
%% `text_add_ptr_char'); for `>' and `<=', whose plain `_lt' takes the right operand first, the typed name is `_gt''s
%% (0.291: `s > "abc"' is `<name>_gt_ptr_const_char(s, "abc")', `s <= "abc"' its `!'); else `<name>_<word>' in the
%% operator's own order (`pt_double_add', `bits_12_shl'); it fails where the macro defines neither
ccl_iop_pick(Fw, Order, N, B, F, Ps, O) :- ccl_iop_typed_form(Fw, Order, Tw, O), ccl_iop_typed(N, Tw, B, F), ccl_iop_declared(F, Ps), !.
ccl_iop_pick(Fw, Order, N, _, F, Ps, Order) :- atomic_list_concat([N, '_', Fw], F), ccl_iop_declared(F, Ps).
ccl_iop_typed_form(lt, ba, gt, ab) :- !.
ccl_iop_typed_form(lt, not_ba, gt, not_ab) :- !.
ccl_iop_typed_form(Fw, Order, Fw, Order) :- memberchk(Order, [ab, not_ab]).
ccl_iop_typed(N, Fw, B, F) :- ccl_arg_type_words(B, Ws), member(W, Ws), atomic_list_concat([N, '_', Fw, '_', W], F).   % each word that the operand's type asks, in its order (0.288)
%% an instance's function that the unit has, declared or made now (ccl_inst_ensure/1), and its parameters
ccl_iop_declared(F, Ps) :- ccl_inst_ensure(F), catch(ccl_declared(F, FT), _, fail), catch(ccl_resolve_type(FT, fn(_, Ps, _)), _, fail).
%% the operator refused by the name of the function that its type macro does not define: for `<<' and `>>' the one
%% named with the right operand's word, the form that a stream's macro defines
ccl_iop_no_fn(Op, Fw, N, B) :- memberchk(Op, ['<<', '>>']), ccl_iop_typed(N, Fw, B, F), !,
    ccl_iop_fail(['the operator ', Op, ' of ', N, ' is not defined: its type macro defines no ', F]).
ccl_iop_no_fn(Op, Fw, N, _) :- ccl_iop_undefined(Op, N, Fw).
ccl_iop_undefined(Op, N, Fw) :- ccl_iop_fail(['the operator ', Op, ' of ', N, ' is not defined: its type macro defines no ', N, '_', Fw]).
%% A UNARY OPERATOR OVER AN INSTANCE (0.284): `-a' is `<name>_neg(a)' and `~a' `<name>_compl(a)'; in C++ where the
%% macro defines the function, else C++'s own operator
ccl_iop_unary(Op, A, _, X) :- ccl_iop_unary_word(Op, W), ccl_iop_inst(A, N), atomic_list_concat([N, '_', W], F),
    ( ccl_iop_declared(F, Ps) -> true ; \+ ccl_lang(cpp), ccl_iop_undefined(Op, N, W) ), !,
    ccl_iop_args([A], Ps, Op, N, Args), X = call(id(F), Args).
ccl_iop_unary(_, _, E, E).
ccl_iop_unary_word('-', neg).   ccl_iop_unary_word('~', compl).
%% THE TRUTH VALUE OF AN INSTANCE (1.6.130; what a unique_ptr, a shared_ptr and an optional need: `if (p)', `!p', `p && q',
%% `p ? a : b'): where a condition's operand is an object of an instance whose type macro defines `<name>_bool', the
%% reader writes its call -- the condition of an `if', a `while', a `do' and a `for', the first operand of `?:', each
%% operand of `&&' and `||' and the operand of `!'. C takes no struct there, and C++ asks the class's conversion to
%% bool in these places alone ([conv]/4, a contextual conversion), so no other use of the object asks the function: `int
%% n = p' stays refused. `!a' IS THE TYPE MACRO'S `<name>_not' WHERE IT DEFINES ONE, else the negation of its truth
%% value. An instance with neither is read as it is written, and refused as C refuses a struct there
ccl_truth_expr(C) --> ccl_expr(C0), { ccl_iop_truth(C0, C) }.
ccl_iop_truth(E, X) :- ccl_iop_inst(E, N), atom_concat(N, '_bool', F), ccl_iop_declared(F, Ps), !,
    ccl_iop_args([E], Ps, 'bool', N, Args), X = call(id(F), Args).
ccl_iop_truth(E, E).
ccl_iop_not(A, X) :- ccl_iop_inst(A, N), atom_concat(N, '_not', F), ccl_iop_declared(F, Ps), !,
    ccl_iop_args([A], Ps, '!', N, Args), X = call(id(F), Args).
ccl_iop_not(A, not(X)) :- ccl_iop_truth(A, X).
%% A STEP OVER AN INSTANCE (1.6.130): `++a' and `--a' are `<name>_inc(&a)' and `<name>_dec(&a)', `a++' and `a--'
%% `<name>_post_inc(&a)' and `<name>_post_dec(&a)' -- the two forms are two functions, as C++'s `operator++()' and
%% `operator++(int)' are --, the operand by its address where the function's parameter is a pointer. In C a type macro
%% that defines none is refused by the function's name; in C++ the operator is then C++'s own
ccl_iop_step(Op, W, A, _, X) :- ccl_iop_inst(A, N), atomic_list_concat([N, '_', W], F),
    ( ccl_iop_declared(F, Ps) -> true ; \+ ccl_lang(cpp), ccl_iop_undefined(Op, N, W) ), !,
    ccl_iop_args([A], Ps, Op, N, Args), X = call(id(F), Args).
ccl_iop_step(_, _, _, E, E).
%% A POINTER'S TYPE MACRO (0.309; what std::unique_ptr needs: `*p', `p->x'): one whose macro file has the fact
%% `pointer_<N>' beside its type_<N>/3 makes instances whose `*p' is `*<name>_deref(&p)' and whose `p->m' is
%% `<name>_arrow(&p)->m': the two functions give the object's address, and C's own `*' and `->' give its place, so
%% `*p = 3' and `p->x += 1' are C++'s. They are asked only in a unit with an instance of such a macro
%% (ccl_inst_any_pointer/0), since C writes `*' and `->' everywhere; over any other operand, and where the instance has
%% not the function, C's own reading stands
ccl_iop_deref(E, deref(X)) :- ccl_inst_any_pointer, ccl_iop_pointer(E, deref, '*', X), !.
ccl_iop_deref(E, deref(E)).
ccl_iop_arrow(A, X) :- ccl_inst_any_pointer, ccl_iop_pointer(A, arrow, '->', X), !.
ccl_iop_arrow(A, A).
ccl_iop_pointer(A, W, Op, call(id(F), Args)) :- ccl_iop_inst(A, N), atomic_list_concat([N, '_', W], F), ccl_iop_declared(F, Ps),
    ccl_iop_args([A], Ps, Op, N, Args).
ccl_inst_any_pointer :- nb_current('$ccl_instances', Is), \+ nb_current('$ccl_lib_unit', yes), nb_current('$ccl_macros', Ms),
    member(inst(M, _, _, _), Is), atom_concat(pointer_, M, C), memberchk(macro(C, _, 0), Ms), !.
%% AN ASSIGNMENT OVER AN INSTANCE (0.284). A compound one is the call of its own function, which changes the object in
%% its place: `a += b' is `<name>_add_assign(&a, b)', the name with the word of b's type first. `v[i] = x' over an
%% instance whose `[]' is a value (its `_item') is `<name>_set_item(&v, i, x)', and a compound assignment the same call
%% of the element's old value under the operator (1.6.132): `v[i] |= x' is `<name>_set_item(&v, i, <name>_item(&v, i) |
%% x)', an index with an effect read once into a local of its type. Where the macro defines no `_set_item', or the object
%% has an effect, it is refused by name
ccl_iop_assign('=', call(id(G), [O, I]), R, X) :- atom(G), atom_concat(N, '_item', G), ccl_iop_inst_named(N), !,
    atom_concat(N, '_set_item', S),
    ( ccl_iop_declared(S, Ps) -> true ; ccl_iop_fail(['an element of ', N, ' is not assigned: its type macro defines no ', S]) ),
    ( O = addr(O1) -> true ; O1 = O ), ccl_iop_args([O1, I, R], Ps, '[]', N, Args), X = call(id(S), Args).
ccl_iop_assign(Op, call(id(G), [O, I]), R, X) :- Op \== '=', atom(G), atom_concat(N, '_item', G), ccl_iop_inst_named(N), !,
    atom_concat(N, '_set_item', S),
    ( ccl_iop_declared(S, Ps), \+ ccl_range_effects(O), \+ ccl_item_bit(N) -> true
    ; ccl_iop_fail(['the operator ', Op, ' of an element of ', N, ' is not defined: v[i] is a value there, and v[i] = x writes one']) ),
    ( O = addr(O1) -> true ; O1 = O ), atom_concat(B, '=', Op),
    ( ccl_range_effects(I)
    ->  ccl_gensym('$ix', V), T = base([], [typeof(I)]),
        ccl_iop_args([O1, id(V), bin(B, call(id(G), [O, id(V)]), R)], Ps, '[]', N, Args),
        X = stmt_expr(block([declaration(0, none, T, [var(V, T, I)]), expr(0, call(id(S), Args))]))
    ;   ccl_iop_args([O1, I, bin(B, call(id(G), [O, I]), R)], Ps, '[]', N, Args), X = call(id(S), Args) ).
ccl_iop_assign(Op, A, R, X) :- ccl_iop_assign_word(Op, W), ccl_iop_inst(A, N), atom_concat(W, '_assign', Fw),
    ( ccl_iop_pick(Fw, ab, N, R, F, Ps, _) -> true ; \+ ccl_lang(cpp), ccl_iop_undefined(Op, N, Fw) ), !,
    ccl_iop_args([A, R], Ps, Op, N, Args), X = call(id(F), Args).
ccl_iop_assign('=', A, R, assign('=', A, X)) :- ccl_iop_inst(A, N), ccl_of_value(N, R, X), !.      % a = x, x of another type: a = <name>_of(x) (0.285)
ccl_iop_assign(Op, A, R, assign(Op, A, R)).
ccl_iop_assign_word('+=', add).   ccl_iop_assign_word('-=', sub).   ccl_iop_assign_word('*=', mul).   ccl_iop_assign_word('/=', div).
ccl_iop_assign_word('%=', mod).   ccl_iop_assign_word('&=', and).   ccl_iop_assign_word('|=', or).    ccl_iop_assign_word('^=', xor).
ccl_iop_assign_word('<<=', shl).  ccl_iop_assign_word('>>=', shr).
%% THE ADDRESS OF AN ELEMENT THAT `[]' GIVES AS A VALUE IS REFUSED BY NAME (0.286), in C and in C++: `&b[i]' over a set
%% of bits was the address of a temporary that held the bit's value -- a write through it was lost, and no message said
%% so --, where the element has no place of its own
ccl_iop_address(call(id(G), [_, _])) :- atom(G), atom_concat(N, '_item', G), ccl_iop_inst_named(N), !,
    ccl_iop_fail(['the address of an element of ', N, ' is not taken: v[i] is a value there, with no place of its own']).
ccl_iop_address(_).
%% N names the type of an instance of the unit
ccl_iop_inst_named(N) :- nb_current('$ccl_instances', Is), \+ nb_current('$ccl_lib_unit', yes),
    member(inst(_, _, IT, _), Is), ccl_inst_type_name(IT, N0), N0 == N, !.
%% ... AND AN ELEMENT THAT IS A BIT HAS NO COMPOUND ASSIGNMENT (1.6.135; the bitset's rule of 0.286, which 1.6.132's general
%% rule overrode with no gate of ccllib run over it): a type macro whose fact `item_bit_<macro>' names its `[]' a bit's value
%% keeps `b[i] |= x' refused by name, as C++'s bitset::reference has no `|=' -- `set(b, i, x)' and `flip(b, i)' are the calls
ccl_item_bit(N) :- nb_current('$ccl_instances', Is), member(inst(M, _, IT, _), Is), ccl_inst_type_name(IT, N0), N0 == N, atom(M),
    atom_concat(item_bit_, M, C), nb_current('$ccl_macros', Ms), memberchk(macro(C, _, 0), Ms), !.
%% the instance whose type an object has, a reference's the object's it refers to; the instance that a pointer points
%% to; none in a library header's read (C++'s, ccl_lib_unit/1)
ccl_iop_inst(A, N) :- nb_current('$ccl_instances', [_|_]), \+ nb_current('$ccl_lib_unit', yes), ccl_iop_type_of(A, T0), T0 \== unknown,
    ( T0 = ref(_, T) -> true ; T0 = rref(_, T) -> true ; T = T0 ), ccl_iop_inst_type(T, N).
ccl_iop_ptr_inst(A, N) :- nb_current('$ccl_instances', [_|_]), \+ nb_current('$ccl_lib_unit', yes), ccl_iop_type_of(A, T), T \== unknown,
    catch(ccl_resolve_type(T, ptr(_, PT)), _, fail), ccl_iop_inst_type(PT, N).
%% AN OPERAND'S TYPE IN A MEMBER FUNCTION'S BODY (1.6.130): a class's data member is typed there as the format macros
%% type it (1.6.73, ccl_cls_member_type/2, under their flag), so `len(items)', `items[i]' and `push_back(this->items, x)'
%% over a member that is an instance's object are the instance's calls. They were read as they were written -- the
%% reader declares neither `this' nor the class's members in the body --, and the safe part refused what it was handed
ccl_iop_type_of(A, T) :- ( nb_current('$ccl_fmt_cls', F0) -> true ; F0 = no ), nb_setval('$ccl_fmt_cls', yes),
    ( catch(ccl_type_of(A, T0), _, fail) -> nb_setval('$ccl_fmt_cls', F0), T = T0 ; nb_setval('$ccl_fmt_cls', F0), fail ).
ccl_iop_inst_type(T, N) :- catch(ccl_resolve_type(T, R), _, fail), R = base(_, [struct(Tag, _)]), atom(Tag), nb_getval('$ccl_instances', Is),
    member(inst(_, _, IT, _), Is), catch(ccl_resolve_type(IT, IR), _, fail), IR = base(_, [struct(Tag2, _)]), Tag2 == Tag, ccl_inst_type_name(IT, N), !.
%% an operand by its address where the parameter is a pointer to an instance -- an lvalue of that instance's type; an
%% rvalue, or an operand of another type, refused -- else by its value (the left of `<<' and `>>' a pointer as it is)
ccl_iop_args([], _, _, _, []).
ccl_iop_args([A|As], Ps, Op, N, [X|Xs]) :- ( Ps = [P|Ps1] -> true ; P = none, Ps1 = [] ), ccl_iop_arg(A, P, Op, N, X), ccl_iop_args(As, Ps1, Op, N, Xs).
ccl_iop_arg(A, P, Op, N, X) :- ( P = param(PT, _) -> true ; P = param(PT, _, _) -> true ; PT = none ),
    (   PT \== none, A \= addr(_), catch(ccl_resolve_type(PT, ptr(_, Pointee)), _, fail), ccl_iop_inst_type(Pointee, PN)
    ->  (   \+ ( ccl_iop_inst(A, AN), AN == PN )
        ->  ccl_iop_fail(['the operator ', Op, ' of ', N, ' takes an object of ', PN, ', which its operand is not'])
        ;   ccl_iop_lvalue(A) -> X = addr(A)
        ;   ccl_iop_fail(['the operator ', Op, ' of ', N, ' takes the address of its operand, which is no lvalue: name it first']) )
    ;   X = A ).
ccl_iop_lvalue(A) :- functor(A, F, K), memberchk(F/K, [id/1, member/2, arrow/2, index/2, deref/1, compound_lit/2]).
ccl_iop_fail(Parts) :- atomic_list_concat(Parts, M), ccl_here(F, L), throw(error(macro_error(M, here(F, L)), _)).
%% a form of the program that the reader refuses by name, at the line that it reached (0.290): printed as it is, with no
%% `macro:' before it
ccl_refuse(Parts) :- ccl_here(F, L), ccl_refuse_at(F, L, Parts).
%% ... and at a place of the read, the file and the line given, or a line of the file that the read reads (1.6.8: the
%% walk of 1.6.7 wrote this pattern again, `ccl_redef_refuse/3')
ccl_refuse_at(F, L, Parts) :- atomic_list_concat(Parts, M), throw(error(refusal(M, here(F, L)), _)).
ccl_refuse_line(L, Parts) :- ccl_here(F, _), ccl_refuse_at(F, L, Parts).
%% ... a refusal with clang's notes after it (1.6.196), n(File, Line, Parts) each: the error's term is refusal/2's own, which the passes
%% above the read know, and its notes stand beside it, by its words and its place, for the driver (dr_refusal_notes/3)
ccl_refuse_noted(F, L, Parts, Notes) :- ccl_ref_note(F, L, Parts, Notes), ccl_refuse_at(F, L, Parts).
ccl_refuse_noted_on(F, L, Parts, Notes) :- ccl_ref_note(F, L, Parts, Notes), ccl_refuse_on(F, L, Parts).   % ... one that the read goes on from, its item whole
ccl_ref_note(F, L, Parts, Notes) :- atomic_list_concat(Parts, M), ( nb_current('$ccl_ref_notes', Ns) -> true ; Ns = [] ), nb_setval('$ccl_ref_notes', [r(M, F, L, Notes)|Ns]).
%% `own' IS A KEYWORD, AND NO NAME THAT A PROGRAM DECLARES (0.306; the Ambitious session's finding 37): the word is the
%% owner's in a declaration -- a specifier, `own int *p', or a pointer's qualifier, `int *own p' -- and a parameter
%% `T *own' is an own pointer with no name; a declaration that gave the word as a name failed far from it, or late:
%% `int own = 1;' was `syntax error: could not read this item' at the function's first line, `int own;', `own := 5',
%% an enumerator and a binding were taken and refused at the first use in a parameter's words (0.290), a member was
%% `phase(check)', a function `undeclared(own)' at its call, and a tag, a typedef, a label, a namespace and a concept
%% were taken. It is refused at its line, in one set of words (ccl_own_words/1): after the specifiers before `=', `;',
%% `,', `[', `:' -- a bit-field, a label --, `)', `>' -- a value template parameter -- or a function's `('
%% (ccl_own_name_next/2); after `*' before `=', `;', `[', `:' or a function's `('; as a declarator's direct name; as
%% a declarator's own pointer with no name outside a parameter (ccl_own_unnamed/2: `int *own, *p;'); as a pattern's
%% binding, at its item's line (ccl_own_bound/2: `{ own, b } := p', `auto [own, b] = p'); and where a rule reads the
%% name of a tag, of `name { }', of `:=', an enumerator, C++'s `auto', an alias, a namespace, a concept, a template
%% parameter, a pack or an init-capture, after the cut that commits the reading (ccl_own_not/1): before it, the check
%% would refuse `own int *p;' at file scope, which `name { }' tries first, and a block `{ own int *p = q; }', which a
%% pattern tries first
ccl_own_named(L) :- ccl_far(L), ccl_own_refuse.
ccl_own_words('`own'' is a keyword, the owner''s word, and cannot name a variable, a function, a type or any other thing that the program declares: write another name').
ccl_own_refuse :- ccl_own_words(M), ccl_refuse([M]).
ccl_own_name_next(P, _) :- memberchk(P, ['=', ';', ',', '[', ':', ')', '>']), !.
ccl_own_name_next('(', T) :- T \= [tok(p, '*', _)|_].
ccl_own_not(own) :- !, ccl_own_refuse.
ccl_own_not(_).
ccl_own_unnamed(anon, ptr(Qs, _)) :- memberchk(own, Qs), !, ccl_own_refuse.
ccl_own_unnamed(_, _).
ccl_own_bound(L, Ps) :- ccl_binds_own(Ps), !, ccl_own_words(M), ccl_here(F, _), throw(error(refusal(M, here(F, L)), _)).
ccl_own_bound(_, _).
ccl_binds_own(Ps) :- member(P, Ps), ccl_binds_own_(P), !.
ccl_binds_own_(bind(own)).
ccl_binds_own_(pack(own)).
ccl_binds_own_(field(_, P)) :- ccl_binds_own_(P).
ccl_binds_own_(sub(Ps)) :- ccl_binds_own(Ps).

%% a cast needs a type after `(', which an expression in parentheses never
%% is; the same shape followed by `{' is C99's compound literal, (T){ ... },
%% which is a postfix expression and may be followed by `.x' and the rest
ccl_cast_expr(E) --> ccl_peek(p, '('), ccl_p('('), ccl_type_name_sto([], Sto, T), ccl_p(')'), { T \= fn(_, _, _) }, !, ccl_cast_rest(Sto, T, E).   % the type name tried once, for both -- and no cast to a FUNCTION type, which neither language has: `(T())' is a parenthesized functional cast (0.117), where the cut made the cast `(T ())' and `)' no operand (libc++'s `thread() : __t_((__libcpp_thread_t())) {}' stopped the read of <thread>)
ccl_cast_expr(E) --> ccl_unary(E).
ccl_cast_rest(Sto, T0, E) --> ccl_peek(p, '{'), !, ccl_line(L), { ccl_complit_fold(L, T0), ccl_cf_type(T0, T), ccl_complit_vla(L, T) }, ccl_initializer(I), { ccl_sized_by_init(T, I, T1), ccl_complit_stored(Sto, L, T1, I, X) }, ccl_postfix_(X, E).   % `(int[]){1, 2, 3}' sized by its items, as a declaration is (0.108); a bound that folds noted (1.6.185)
ccl_cast_rest(_, T, cast(T, E)) --> ccl_cast_expr(E).
%% A COMPOUND LITERAL'S BOUND THAT FOLDS AND IS NO CONSTANT EXPRESSION (1.6.185; C17 6.5.2.5/1, which takes no variable length
%% array): clang folds it with its word, `variable length array folded to constant array as an extension', at once where it reads
%% the type, in a file's initializer as a file's object's and in a block as a block's static's before the function's other words
%% (ccl_fold_notes/2, ccl_block_folds/2); it said nothing
%% ... none of a variable length array's type (1.6.196; C17 6.5.2.5/1): its object was of no size, its items written past it
ccl_complit_vla(L, T) :- ccl_lang(c), ccl_in_block, ccl_vla_shape(T), !, ccl_here(F, _), ccl_refuse_on(F, L, ['compound literal cannot be of variable-length array type']).
ccl_complit_vla(_, _).
ccl_vla_shape(arr(B, E)) :- ( compound(B), catch(ck_runtime_term(B, []), _, fail) -> true ; ccl_vla_shape(E) ).
ccl_complit_fold(L, T) :- ccl_folds_here(L, [var('', T, none)]).
%% A STATIC COMPOUND LITERAL IS A STATIC OBJECT OF ITS BLOCK (1.6.31, reader 217; C23 6.5.2.5/5): `(static int){ 7 }' is
%% `*({ static int $cl1 = 7; &$cl1; })', the static local of an unnamed object, which the lowering keeps as any static
%% local and the safe part as static storage. The reader dropped the storage class, and the literal was the block's
%% `alloca': `int *keep(void) { return &(static int){ 7 }; }' returned a dead frame's address, which `c23forms.c' read
%% back as 7. gcc's form; clang 23 reads no storage class there, nor C++
ccl_complit_stored(static, L, T, I, deref(stmt_expr(block([declaration(L, static, T, [var(N, T, I)]), expr(L, addr(id(N)))])))) :- ccl_lang(c), !, ccl_gensym('$cl', N).
ccl_complit_stored(Sto, L, _, _, _) :- ccl_lang(cpp), Sto \== none, !, ccl_refuse_line(L, ['type name does not allow storage class to be specified']).   % C++'S TYPE NAME TAKES NO STORAGE CLASS (1.6.39; [dcl.name]/1, clang++ 23's words): `(static int){ 7 }' was read as an automatic literal
ccl_complit_stored(_, _, T, I, compound_lit(T, I)).

%% a unary expression is chosen by its first token (the value first, so the
%% clause is found by indexing, one try where each alternative was one)
%% C++: new T, new T(args), new T{args}, new T[n]; delete p, delete[] p; throw e
ccl_unary(E) --> ccl_peek(K, V), ccl_unary_(V, K, E).
ccl_unary_('__extension__', id, E) --> ccl_id('__extension__'), !, ccl_cast_expr(E).        % GNU's `__extension__ e': the expression itself (glibc's assert, `__extension__ ({ ... })'; 0.108)
ccl_unary_('__real__', id, real_part(E)) --> ccl_id('__real__'), !, ccl_cast_expr(E).          % GNU's `__real__ z' and `__imag__ z' (0.100), the components of a complex
ccl_unary_('__imag__', id, imag_part(E)) --> ccl_id('__imag__'), !, ccl_cast_expr(E).
ccl_unary_(new, kw, E) --> ccl_cpp, !, ccl_kw(new), ccl_new_expr(E).
ccl_unary_('::', p, global(E)) --> ccl_cpp, ccl_p('::'), ( ccl_kw(new), !, ccl_new_expr(E) ; ccl_kw(delete), ( ccl_p('['), !, ccl_p(']'), ccl_cast_expr(X), { E = delete_array(X) } ; ccl_cast_expr(X), { E = delete(X) } ) ), !.   % `::new', `::delete': marked, since only the global allocation and deallocation functions are looked up for them ([expr.new]/12, [expr.delete]/9; 0.202)
ccl_unary_(delete, kw, E) --> ccl_cpp, !, ccl_kw(delete), ( ccl_p('['), !, ccl_p(']'), ccl_cast_expr(X), { E = delete_array(X) } ; ccl_cast_expr(X), { E = delete(X) } ).
ccl_unary_(co_await, kw, co_await(E)) --> ccl_cpp, !, ccl_kw(co_await), ccl_cast_expr(E).                  % C++20 coroutines: read, refused later
ccl_unary_(noexcept, kw, noexcept_expr(E)) --> ccl_cpp, !, ccl_kw(noexcept), ccl_line(L), ccl_comma_here(S0), ccl_p('('), { ccl_targ_save(D) }, ( ccl_expr(E), !, { ccl_targ_restore(D) } ; { ccl_targ_restore(D), fail } ), ccl_p(')'), { ccl_uneval_cpp(E, L, S0) }.   % noexcept(e): a bool
ccl_unary_(alignof, kw, A) --> ccl_cpp, !, ccl_line(L), ccl_comma_here(S0), ccl_kw(alignof), ccl_alignof_operand(A), { ccl_alignof_mark(alignof, A, L, S0) }.
ccl_unary_('__alignof', id, A) --> !, ccl_id('__alignof'), ccl_alignof_operand(A).        % GNU's spellings, which libc++ writes in `alignas(__alignof(_Tp))', in C too (0.205)
ccl_unary_('__alignof__', id, A) --> !, ccl_line(L), ccl_comma_here(S0), ccl_id('__alignof__'), ccl_alignof_operand(A), { A = alignof_expr(E) -> ccl_uneval_cpp(E, L, S0) ; true }.
ccl_unary_(co_yield, kw, co_yield(E)) --> ccl_cpp, !, ccl_kw(co_yield), ccl_assign_expr(E).
ccl_unary_(throw, kw, throw(E)) --> ccl_cpp, !, ccl_kw(throw), ( ccl_assign_expr(E), ! ; { E = none } ).
ccl_unary_('++', p, E) --> !, ccl_p('++'), ccl_unary(X), { ccl_iop_step('++', inc, X, preinc(X), E) }.
ccl_unary_('--', p, E) --> !, ccl_p('--'), ccl_unary(X), { ccl_iop_step('--', dec, X, predec(X), E) }.
ccl_unary_('&&', p, label_addr(L, N)) --> !, ccl_line(L), ccl_p('&&'), ccl_id(N).   % GNU'S ADDRESS OF A LABEL, `&&L' (1.6.79): a `void *', its line kept for a label that the function does not declare
ccl_unary_('&', p, addr(E))    --> !, ccl_p('&'), ccl_cast_expr(E), { ccl_iop_address(E) }.
ccl_unary_('*', p, D)          --> !, ccl_p('*'), ccl_cast_expr(E), { ccl_iop_deref(E, D) }.
ccl_unary_('+', p, pos(E))     --> !, ccl_p('+'), ccl_cast_expr(E).
ccl_unary_('-', p, E)          --> !, ccl_p('-'), ccl_cast_expr(X), { ccl_iop_unary('-', X, neg(X), E) }.
ccl_unary_('~', p, E)          --> !, ccl_p('~'), ccl_cast_expr(X), { ccl_iop_unary('~', X, bitnot(X), E) }.
ccl_unary_('!', p, E)          --> !, ccl_p('!'), ccl_cast_expr(X), { ccl_iop_not(X, E) }.
ccl_unary_('_Alignof', id, A) --> !, ccl_line(L), ccl_comma_here(S0), ccl_id('_Alignof'), ccl_alignof_operand(A), { ccl_alignof_mark('_Alignof', A, L, S0) }.           % C11's spelling; C23's `alignof' is the same word made the language's
ccl_unary_(alignof, id, A) --> ccl_c23, !, ccl_line(L), ccl_comma_here(S0), ccl_id(alignof), ccl_alignof_operand(A), { ccl_alignof_mark(alignof, A, L, S0) }.   % the spelling of an expression's marked (1.6.185, ccl_mark/2)
ccl_unary_(sizeof, kw, E)      --> !, ccl_kw(sizeof), ( ccl_p('...'), !, ccl_p('('), ccl_id(N), ccl_p(')'), { E = sizeof_pack(N) } ; ccl_p('('), ccl_type_name([], T), ccl_p(')'), !, { E = sizeof_type(T) } ; ccl_line(L), ccl_comma_here(S0), ccl_unary(X), { E = sizeof(X), ccl_uneval_cpp(X, L, S0) } ).   % sizeof...(Ts)
ccl_unary_(_, _, E)            --> ccl_postfix(E).
%% THE OPERAND OF AN ALIGNMENT OPERATOR (0.205): a parenthesized type-name, `alignof_type(T)', or -- GNU's extension, which gcc and clang
%% read in C and C++ (`__alignof__(x)', `_Alignof(x)' with a warning) -- an expression as sizeof's, `alignof_expr(E)': the alignment of
%% the object it names, its `_Alignas' among it, else of its type's (ccl_const_eval/2). It was a call of `__alignof__', undeclared
ccl_alignof_operand(alignof_type(T)) --> ccl_p('('), ccl_type_name([], T), ccl_p(')'), !.
ccl_alignof_operand(alignof_expr(X)) --> ccl_unary(X).
ccl_alignof_mark(Sp, A, _, _) :- ( A = alignof_expr(_) ; A = alignof_type(ptr(_, _)) ), ccl_lang(c), !, ccl_mark(alignof(Sp), A).   % ... and of a pointer's type, whose name may be an undeclared operand's (1.6.187, ccl_undecl_operand/1)
%% ... C++'s of an expression says clang++'s word at the read (1.6.196; -Wgnu-alignof-expression, a default warning): its desugaring folds the alignment, and no walk of
%% the lowering's meets it; `__alignof__' and a type's name none
ccl_alignof_mark(Sp, alignof_expr(E), L, S) :- ccl_lang(cpp), \+ nb_current('$ccl_lib_unit', yes), integer(L), nb_current('$ccl_file', F), atom(F), \+ catch(ir_hdr_lib_path(F), _, fail), !, ccl_word_put([alignof_gnu(Sp)], F, L, S, 5000), ccl_uneval_cpp(E, L, S).
ccl_alignof_mark(_, _, _, _).
%% PLACEMENT arguments are KEPT: `::new ((void *) p) T(args)' constructs where it is told and allocates nothing,
%% which is what every libc++ container builds its elements with (`std::__construct_at')
ccl_new_expr(E) --> { Env = genv }, ( ccl_p('('), ccl_args(Ps), ccl_p(')'), ! ; { Ps = [] } ), ccl_new_specs(Env, Base), ccl_pointers(Ptrs), { ccl_apply_pointers(Ptrs, Base, T) },
    ( ccl_p('['), !, ccl_expr(N), ccl_p(']'), ccl_new_dims(T, ET), ccl_new_array_init(I),   % C++: `new _Up[__n]()' value-initializes its elements, which libc++'s make_unique writes
        { ( I == none -> A = new_array(ET, N) ; A = new_array_init(ET, N, I) ), ccl_new_node(Ps, A, E) }
    ; ccl_p('('), !, ccl_args(As), ccl_p(')'), { ccl_new_node(Ps, new(T, As), E) }
    ; ccl_p('{'), !, ccl_brace_args(As), ccl_p('}'), { ccl_new_node(Ps, new_brace(T, As), E) }   % `new T{args}' list-initializes, the reader's `new_brace(T, As)' (reader 224), where `new T(args)' value-initializes or is a call of a constructor
    ; { ccl_new_node(Ps, new_default(T), E) } ).   % `new T' with NO initializer is default-initialized, `new T()' value-initialized (0.127)
%% AN ARRAY OF ARRAYS, `new T[n][c]...' (1.6.132; [expr.new]/9: each bound after the first is a constant): the element is the
%% array of those bounds, `new int[n][2]' an `int (*)[2]' to n arrays of two; the second `[' ended the read of the item
ccl_new_dims(T, ET) --> ccl_p('['), !, ccl_cond_expr(C), ccl_p(']'), ccl_new_dims(T, ET0), { ET = arr(C, ET0) }.
ccl_new_dims(T, T) --> [].
ccl_new_array_init(As) --> ccl_p('('), !, ccl_args(As), ccl_p(')').
ccl_new_array_init(As) --> ccl_p('{'), !, ccl_brace_args(As), ccl_p('}').
ccl_new_array_init(none) --> [].
ccl_new_node([], N, N) :- !.
ccl_new_node(Ps, N, new_at(Ps, N)).
%% `default' twice in a _Generic (1.6.196; C17 6.5.1.1/2): the second was dropped
ccl_generic_defaults(As, S0) :- ( findall(x, member(default(_), As), [_, _|_]), \+ nb_current('$ccl_lib_unit', yes) -> findall(L, ccl_generic_default_at(S0, 0, L), [L1, L2|_]), ccl_here(F, _), ccl_refuse_noted_on(F, L2, ['duplicate default generic association'], [n(F, L1, ['previous default generic association is here'])]) ; true ).
ccl_generic_default_at([tok(K, V, L)|S], D, L1) :- ( K == p, memberchk(V, ['(', '[', '{']) -> D1 is D + 1 ; K == p, memberchk(V, [')', ']', '}']) -> D1 is D - 1 ; D1 = D ), D1 >= 0, ( D =:= 0, K == kw, V == default, L1 = L ; ccl_generic_default_at(S, D1, L1) ).
ccl_generic_assocs([A|As]) --> ccl_generic_assoc(A), ( ccl_p(','), !, ccl_generic_assocs(As) ; { As = [] } ).
ccl_generic_assoc(default(X)) --> ccl_kw(default), !, ccl_p(':'), ccl_assign_expr(X).
ccl_generic_assoc(assoc(T, X)) --> ccl_type_name([], T), ccl_p(':'), ccl_assign_expr(X).
ccl_generic_pick(C, As, E) :-
    (   ccl_generic_dup(As, T1, T2) -> E = generic_dup(T2, T1)   % two compatible types, refused (1.6.112)
    ;   ccl_type_of(C, T0), T0 \== unknown, ccl_decay(T0, T1), ccl_strip_quals(T1, T2), ccl_type_canon(T2, K),
        member(assoc(T, X), As), ccl_type_canon(T, K) -> E = X   % an association's qualifiers kept: `const int' is never chosen (1.6.112)
    ;   ccl_lang(c), ccl_type_of(C, T0), T0 \== unknown, ccl_decay(T0, T1), ccl_strip_quals(T1, T2), ccl_generic_under(T2, K, Ke),
        member(assoc(T, X), As), ccl_generic_under(T, KT, KTe), Ke \== KTe, KT == K -> E = X   % C: AN ENUM IS COMPATIBLE WITH ITS INTEGER TYPE (C17 6.7.2.2/4, 1.6.111)
    ;   memberchk(default(X), As) -> E = X
    ;   E = generic(C, As) ).
%% C'S _GENERIC OVER AN ENUM (1.6.111; C17 6.5.1.1/2, 6.7.2.2/4): a type's canon with an enum, at its top or under its pointers,
%% replaced by the enum's integer type (ccl_enum_underlying/2, an unsigned int where no value is negative), and whether it had one:
%% `_Generic(e, unsigned: 1, int: 2, default: 3)' of an `enum E { A, B }' is 1, as clang chooses, and `&e' an `unsigned *'; two
%% enums are compatible with no other. It took the default
ccl_generic_under(T, K, E) :- ccl_resolve_type(T, R), ccl_generic_under_(R, K, E).
ccl_generic_under_(base(_, [S]), K, yes) :- compound(S), ccl_enum_spec_members(S, Ms), is_list(Ms), !, ccl_enum_underlying(Ms, U), ccl_type_canon(U, K).
ccl_generic_under_(ptr(_, T), ptr(K), E) :- !, ccl_generic_under(T, K, E).
ccl_generic_under_(T, K, no) :- ccl_type_canon(T, K).
%% _GENERIC'S ASSOCIATIONS OF COMPATIBLE TYPES (1.6.112; C17 6.5.1.1/2, a constraint): `_Generic(x, int: 1, int: 2)' and, in C,
%% `_Generic(e, enum F: 1, unsigned: 2)' are `type 'unsigned int' in generic association compatible with previously specified
%% type 'enum F'' with clang's note `compatible type 'enum F' specified here' (the lowering's generic_dup/2); a qualifier
%% makes another type. The first association took them
ccl_generic_dup(As, T1, T2) :- append(_, [assoc(T1, _)|Rest], As), member(assoc(T2, _), Rest), ccl_generic_compat(T1, T2), !.
ccl_generic_compat(T1, T2) :- catch(( ccl_type_canon(T1, K1), ccl_type_canon(T2, K2) ), _, fail), K1 == K2, !.
ccl_generic_compat(T1, T2) :- ccl_lang(c), catch(( ccl_generic_under(T1, K1, E1), ccl_generic_under(T2, K2, E2) ), _, fail), K1 == K2, E1 \== E2.

ccl_postfix(E) --> ccl_primary(P), ccl_postfix_(P, E).
%% the postfix operators, chosen by the punctuator that follows
ccl_postfix_(A, E) --> ccl_peek(p, V), !, ccl_postfix_p(V, A, E).
ccl_postfix_(E, E) --> [].
ccl_postfix_p('{', id(T), E) --> ccl_cpp, { ccl_known_typedef(genv, T) }, !, ccl_initializer(init(Is)), { ccl_braced_temp(typedef(T), id(T), Is, X) }, ccl_postfix_(X, E).   % T{args}, a temporary
ccl_postfix_p('{', tmpl(N, As), E) --> ccl_cpp, !, ccl_initializer(init(Is)), { ccl_braced_temp(typedef(tmpl(N, As)), tmpl(N, As), Is, X) }, ccl_postfix_(X, E).           % X<T>{args}
ccl_postfix_p('{', scoped(P, N), E) --> ccl_cpp, !, ccl_initializer(init(Is)), { ccl_braced_temp(typedef(scoped(P, N)), scoped(P, N), Is, X) }, ccl_postfix_(X, E).
ccl_postfix_p('{', decltype_expr(D), E) --> ccl_cpp, !, ccl_initializer(init(Is)), { ccl_braced_temp(decltype(D), decltype_expr(D), Is, X) }, ccl_postfix_(X, E).   % decltype(e){args}, a braced functional cast to the type (1.6.31, reader 217): `syntax error: could not read this item'
ccl_postfix_p('[', A, E) --> ccl_cpp, { ccl_std_at_least(23) }, !, ccl_p('['), ccl_args(As), ccl_p(']'), { As = [I] -> ccl_iop_index(A, I, Ix) ; Ix = index(A, args(As)) }, ccl_postfix_(Ix, E).   % C++23: a[i, j] is operator[](i, j); a[i] over an instance of a type macro its own (0.284)
ccl_postfix_p('[', A, E) --> ccl_cpp, ccl_p('['), ccl_peek(p, '{'), !, ccl_initializer(I), ccl_p(']'), ccl_postfix_(index(A, I), E).   % C++: a[{1, 2}], a braced list as the subscript -- a map's key list-initialized
ccl_postfix_p('[', A, E) --> !, ccl_p('['), ccl_expr(I), ccl_p(']'), { ccl_iop_index(A, I, X) }, ccl_postfix_(X, E).
%% `__builtin_va_arg(ap, T)' (what <stdarg.h>'s va_arg is): the second argument a TYPE, the node va_arg/2, LLVM's own
%% instruction in the lowering (0.108); `__builtin_offsetof(T, m.n[i])' in C (C++ takes it as a trait) the node
%% offsetof/2, folded wherever a constant is wanted
ccl_postfix_p('(', id('__builtin_va_arg'), E) --> !, ccl_p('('), ccl_assign_expr(AP), ccl_p(','), { Env = genv }, ccl_type_name(Env, T), ccl_p(')'), ccl_postfix_(va_arg(AP, T), E).
ccl_postfix_p('(', id('__builtin_types_compatible_p'), E) --> { \+ ccl_lang(cpp) }, !, ccl_p('('), { Env = genv }, ccl_type_name(Env, T1), ccl_p(','), ccl_type_name(Env, T2), ccl_p(')'), { ccl_types_compat(T1, T2, V) }, ccl_postfix_(int(V), E).   % GCC's type test in C, an integer constant (0.258, ccl_types_compat/3)
ccl_postfix_p('(', id('__builtin_choose_expr'), E) --> { \+ ccl_lang(cpp) }, ccl_line(L), ccl_p('('), ccl_assign_expr(C), ccl_p(','), ccl_assign_expr(A), ccl_p(','), ccl_assign_expr(B), ccl_p(')'), !, { catch(ccl_const_eval(C, V), _, fail), integer(V) -> ( V =\= 0 -> X = A ; X = B ) ; ccl_refuse_line(L, ['\'__builtin_choose_expr\' requires a constant expression']) }, ccl_postfix_(X, E).   % GCC'S CHOICE IN C (1.6.80): the operand that its constant condition names, of that operand's own type
ccl_postfix_p('(', id('__builtin_offsetof'), E) --> { \+ ccl_lang(cpp) }, !, ccl_p('('), { Env = genv }, ccl_type_name(Env, T), ccl_p(','), { ccl_use_quiet(Q) }, ccl_assign_expr(D), { b_setval('$ccl_use_off', o(Q)) }, ccl_p(')'), ccl_postfix_(offsetof(T, D), E).   % the member's names are no uses (1.1.2)
ccl_postfix_p('(', id('__builtin_convertvector'), E) --> !, ccl_p('('), ccl_assign_expr(A), ccl_p(','), ccl_type_name(genv, T), ccl_p(')'), ccl_postfix_(call(id('__builtin_convertvector'), [A, type(T)]), E).   % a vector converted lane by lane (0.162): its operand an EXPRESSION, its target a type, in C and C++
ccl_postfix_p('(', id(N), E) --> ccl_cpp, { ccl_builtin_trait(N) }, !, ccl_p('('), { Env = genv }, ccl_builtin_args(Env, As), ccl_p(')'), ccl_postfix_(call(id(N), As), E).   % __is_same(T, U): the arguments types
ccl_postfix_p('(', id(N), E) --> ccl_line(L), ccl_unread_call(N, 0, As), !, { ccl_call_or_macro(id(N), As, C), ccl_use_call(id(N), As, C, L) }, ccl_postfix_(C, E).   % a macro that takes an argument unread (0.264, ccl_unread_call//3)
ccl_postfix_p('(', A, E) --> !, ccl_line(L), ccl_p('('), { ccl_targ_save(D) }, ( ccl_args(As), !, { ccl_targ_restore(D) } ; { ccl_targ_restore(D), fail } ), ccl_p(')'), { ccl_call_or_macro(A, As, C), ccl_use_call(A, As, C, L) }, ccl_postfix_(C, E).
%% `x.*pm' and `p->*pm' ([expr.mptr.oper]), read from the two punctuators the lexers already have (no C writes
%% `.' before `*', and none writes `->' before one either), so neither lexer changes: the node is memptr_get/2 or
%% memptr_arrow/2 and only a CALL of it means anything here (cpp_memptr_call)
ccl_postfix_p('.', A, E) --> ccl_cpp, ccl_p('.'), ccl_peek(p, '*'), !, ccl_p('*'), ccl_unary(F), ccl_postfix_(memptr_get(A, F), E).
ccl_postfix_p('->', A, E) --> ccl_cpp, ccl_p('->'), ccl_peek(p, '*'), !, ccl_p('*'), ccl_unary(F), ccl_postfix_(memptr_arrow(A, F), E).
ccl_postfix_p('.', A, E) --> ccl_cpp, ccl_p('.'), ccl_p('~'), !, ccl_id(T), ccl_dtor_targs, ccl_postfix_(member(A, dtor(T)), E).      % C++: x.~T(), the destructor called
ccl_postfix_p('->', A, E) --> ccl_cpp, ccl_p('->'), ccl_p('~'), !, ccl_id(T), ccl_dtor_targs, ccl_postfix_(arrow(A, dtor(T)), E).
ccl_postfix_p('.', A, E) --> !, ccl_p('.'), ccl_comma_here(S0), ccl_member_name(N), { ccl_cdep_member(A, dot, N, S0) }, ccl_postfix_(member(A, N), E).
ccl_postfix_p('->', A, E) --> !, ccl_p('->'), ccl_comma_here(S0), ccl_member_name(N), { ccl_cdep_member(A, arrow, N, S0), ccl_iop_arrow(A, A1) }, ccl_postfix_(arrow(A1, N), E).
ccl_postfix_p('...', A, E) --> ccl_cpp, ccl_p('...'), ccl_p('['), !, ccl_expr(I), ccl_p(']'), ccl_postfix_(pack_index(A, I), E).   % C++26's pack indexing in an expression, `args...[1]' (a bare `args...' is the caller's expansion, left to it)
ccl_postfix_p('++', A, E) --> !, ccl_p('++'), { ccl_iop_step('++', post_inc, A, postinc(A), X) }, ccl_postfix_(X, E).
ccl_postfix_p('--', A, E) --> !, ccl_p('--'), { ccl_iop_step('--', post_dec, A, postdec(A), X) }, ccl_postfix_(X, E).
ccl_postfix_p(_, E, E) --> [].
%% `__f_.~__compressed_pair<_Target, _Alloc>()' (libc++ 18's __alloc_func::destroy): the destructor named with its class's
%% template arguments, which are DROPPED -- the destructor called is the object's own class's whatever the spelling (0.93)
ccl_dtor_targs --> ccl_peek(p, '<'), !, ccl_targs([], _).
ccl_dtor_targs --> [].
%% C++: x.item<float>(), a member template with its arguments -- the member's
%% name is tmpl(N, Args) when the arguments read as such, ending before what a
%% call or a closing paren starts (`x.n < y' scans to its `;' and is not one)
ccl_member_name(operator(Op)) --> ccl_cpp, ccl_kw(operator), !, ccl_op_name(Op).                % p.operator->(), x.operator=(y)
ccl_member_name(tmpl(operator(Op), As)) --> ccl_cpp, ccl_kw(template), ccl_kw(operator), !, ccl_op_name(Op), { Env = genv }, ccl_targs(Env, As).   % `f.template operator()<I>()': libc++'s __for_each_index_sequence
ccl_member_name(tmpl(N, As)) --> ccl_cpp, ccl_kw(template), !, ccl_id(N), { Env = genv }, ccl_targs(Env, As).   % `x.template f<T>(args)': the disambiguator on an OBJECT, as `X<T>::template f<U>' already had it on a scope
ccl_member_name(scoped([A|P], N)) --> ccl_cpp, ccl_member_qseg(A), ccl_p('::'), !, ccl_member_qrest(P, N).   % `b.A::v', `p->A::f()', `this->Base<T>::f()': a member named by its QUALIFIED name ([expr.ref]/7) -- a base's data member the class hides, a base's method called without dispatch (0.112)
ccl_member_name(tmpl(N, As)) --> ccl_cpp, ccl_id(N), ccl_targs_ahead, { Env = genv }, ccl_targs(Env, As), !.
ccl_member_name(N) --> ccl_id(N).
ccl_member_qseg(tmpl(N, As)) --> ccl_id(N), ccl_targs_ahead, { Env = genv }, ccl_targs(Env, As), !.
ccl_member_qseg(N) --> ccl_id(N).
ccl_member_qrest([A|P], N) --> ccl_member_qseg(A), ccl_p('::'), !, ccl_member_qrest(P, N).
ccl_member_qrest([], N) --> ccl_id(N).
ccl_args([A|As]) --> ccl_cpp, ccl_peek(p, '{'), !, ccl_initializer(A0), ccl_targ_pack(A0, A), ( ccl_p(','), !, ccl_args_next(As) ; { As = [] } ).   % C++: f({1, 2}), a braced list as an argument
ccl_args([A|As]) --> ccl_assign_expr(A0), !, ccl_targ_pack(A0, A), ( ccl_p(','), !, ccl_args_next(As) ; { As = [] } ).                             % f(args...): the pack expanded
ccl_args([]) --> [].
%% ... a braced list's own, of a new-expression and of a mem-initializer, each with its line where it is not the statement's (1.6.196)
ccl_brace_args([A|As]) --> ccl_line(IL), ccl_brace_arg(A0), !, ccl_targ_pack(A0, A), { ccl_item_line_note(A, IL) }, ( ccl_p(','), !, ccl_brace_args(As) ; { As = [] } ).
ccl_brace_args([]) --> [].
ccl_brace_arg(A) --> ccl_peek(p, '{'), !, ccl_initializer(A).
ccl_brace_arg(A) --> ccl_assign_expr(A).
%% ... AN ARGUMENT AFTER A COMMA (1.6.86; C17 6.5.2/1, [expr.post.general]): `g(1, )' was read as `g(1)', and its words were the
%% count's; clang's `expected expression' at the `)'
ccl_args_next(_) --> [tok(p, ')', L)], !, { ccl_far(L), ccl_refuse(['expected expression']) }.
ccl_args_next(As) --> ccl_args(As).
ccl_item_values([], []).
ccl_item_values([item(_, V)|Is], [V|Vs]) :- ccl_item_values(Is, Vs).
%% A DESIGNATED LIST NAMES AN AGGREGATE'S MEMBERS (C++20, [dcl.init.aggr]/3.1; 0.112): `T{.a = 1, .b{2}}' is a
%% compound literal of T with its designators, which only an aggregate takes; any other `T{args}' is the call a
%% temporary is made from, over the items' values. Why: the designators were dropped here, so libc++'s
%% `__parsed_specifications<_CharT>{.__std_ = __std{...}, ...}' (std::format) stored its first item into the
%% anonymous union whole, where `__std_' inside it was meant.
ccl_braced_temp(Spec, _, Is, compound_lit(base([], [Spec]), init(Is))) :- member(item(Ds, _), Is), Ds \== [], Ds \== none, !.
ccl_braced_temp(_, F, Is, braced_temp(call(F, Vs))) :- ccl_item_values(Is, Vs).   % BRACED, to tell it from `T(args)' (reader version 113): a class with an initializer_list constructor takes `T{a, b}' through it FIRST ([over.match.list]); the desugaring decides. The EMPTY list too (reader 224): `T{}' list-initializes, an aggregate by its members, where `T()' value-initializes ([dcl.init.list]/3.4, [dcl.init]/9)

%% a primary is chosen by its token's kind and value: one look, one clause
ccl_primary(E) --> ccl_peek(K, V), ccl_primary_(K, V, E0), ccl_udl(E0, E).
%% A USER-DEFINED LITERAL ([lex.ext], C++11; reader version 113): a literal followed by an identifier, `5_km', `1500ms', `"text"s', `'a'_up'.
%% No valid program has a literal and an identifier side by side (the tokens carry no column, so `5 _km' reads alike, as it spells
%% back from `-E'), and the lexers stay as they were. The node is udl(Suffix, Literal); the desugaring calls the literal operator
%% (cpp_expr). The imaginary mark `i' after a number stays GNU's (the lexer takes it with the number).
ccl_udl(E0, udl(Sfx, E1)) --> { ccl_udl_base(E0) }, ccl_cpp, [tok(id, Sfx, L)], { \+ memberchk(Sfx, ['__attribute__', '__attribute']) }, ccl_udl_rest(R), { ccl_udl_joined(E0, Sfx, L, R, Sp) }, !, { ccl_far(L), ccl_udl_spelled(E0, Sp, E1) }.   % ... but GNU's attribute word after a bit-field's width, `unsigned m : 5 __attribute__((unused));', which was the literal's suffix and the list its call (1.6.169)
ccl_udl(E0, udl(if, E0)) --> { ccl_udl_base(E0) }, ccl_cpp, [tok(kw, if, L)], !, { ccl_far(L) }.   % `3if' (0.179): <complex>'s suffix, which lexes as the keyword
ccl_udl(E, E) --> [].
%% ... THE SUFFIX STANDS AT ITS LITERAL, AND THE LITERAL KEEPS ITS SPELLING (1.6.196; [lex.ext]/1 and /3, [lex.pptoken]/3): a name after white
%% space, `1 _y', a name on the next line and one that a macro writes alone, `1 X' over `#define X x', is a token of its own, so that `int a = 1
%% _y;' is `expected ';' at end of declaration' as clang++ says -- it called operator""_y, a program that clang++ refuses --; and an integer's text
%% that is not its value's decimal digits, `0x10_n', `020_n', `1'000_n', is what a raw operator and a template of characters get, `spelled(int(16),
%% '0x10')', wherever it stands: two spellings of one value on a line, `0x10_n, 16_n', and a macro's, `#define X 0x10_n', were both `"16"'. The
%% tokens keep a literal's value and no column: the file's line is asked, its text lexed with its spaces and its macros' bodies in place
%% (ccl_udl_occs/3), the one of the line's literals with this suffix that as many such pairs of tokens follow; a line that shows none, a raw
%% string's over several, keeps the reading, and `##' in a macro of the line pastes the suffix
ccl_udl_rest(R, R, R).
ccl_udl_joined(E0, Sfx, L, R, Sp) :- integer(L), ( ccl_line_plain(L, F, L1) -> true ; nb_current('$ccl_file', F), L1 = L ), atom(F), catch(ccl_udl_occs(F, L1, Os0), _, fail), ( ccl_udl_int(E0) -> K = num ; K = lit ),
    findall(O, ( member(O, Os0), ccl_udl_fits(O, K, Sfx) ), Os), Os \== [], !, ccl_udl_after(R, L, K, Sfx, 0, A), length(Os, T), I0 is T - A, ( I0 >= 1 -> I = I0 ; I = 1 ), nth1(I, Os, O1),
    O1 = o(_, X, _, Join), Join \== apart, ( Join == joined, K == num, atom_codes(Sfx, SC), append(Sp0, SC, X) -> Sp = Sp0 ; Join == pasted, E0 = int(N), member(o(num, X1, _, _), Os0), ccl_udl_is(X1, N) -> Sp = X1 ; Sp = none ).
ccl_udl_joined(_, _, _, _, none).
ccl_udl_int(E) :- functor(E, K, 1), memberchk(K, [int, uint, long, ulong, float]).
ccl_udl_is(X, N) :- integer(N), catch(ccl_udl_value(X, N0), _, fail), N0 == N.
%% o(Kind, Text, Name, Join): a number's token, whose text may hold its suffix, and a literal with the name after it
ccl_udl_fits(o(num, X, _, joined), num, Sfx) :- !, atom_codes(Sfx, SC), append([D|_], SC, X), ccl_digit(D).
ccl_udl_fits(o(K, _, Sfx, J), K, Sfx) :- J \== number, !.
ccl_udl_fits(o(first, _, Sfx, _), _, Sfx).
ccl_udl_after([tok(K0, _, L), tok(id, Sfx, L)|R], L, K, Sfx, A0, A) :- ( memberchk(K0, [int, uint, long, ulong, float, floatf, floatl]) -> K1 = num ; memberchk(K0, [str, wstr, u8str, u16str, u32str, chr, wchr, u16chr, u32chr]), K1 = lit ), K1 == K, !, A1 is A0 + 1, ccl_udl_after(R, L, K, Sfx, A1, A).
ccl_udl_after([tok(_, _, L)|R], L, K, Sfx, A0, A) :- !, ccl_udl_after(R, L, K, Sfx, A0, A).
ccl_udl_after(_, _, _, _, A, A).
%% a line's literals and what stands after each; the last line asked is kept
ccl_udl_occs(F, L, Os) :- nb_current('$ccl_udl_occs', k(F, L)-Os0), !, Os = Os0.
ccl_udl_occs(F, L, Os) :- ccl_udl_text(F, L, A), ccl_lex_native(A, L, punctsp, cpp, Ts, []), ccl_udl_stream(Ts, 4, Xs), ( memberchk(x(_, tok(p, '##', _)), Xs) -> P = pasted ; P = plain ), ccl_udl_pairs(Xs, first, P, Os), nb_setval('$ccl_udl_occs', k(F, L)-Os).
ccl_udl_text(F, L, A) :- ( nb_current('$ccl_udl_file', F-Ls0) -> Ls = Ls0 ; read_file_to_codes(F, All), split_string(All, "\n", "", Ls), nb_setval('$ccl_udl_file', F-Ls) ), nth1(L, Ls, S), string_codes(S, Cs), atom_codes(A, Cs).
%% ... x(Spaced, Token), a macro's body in its name's place, apart from what stands around it
ccl_udl_stream([], _, []).
ccl_udl_stream([T0|Ts], K, Xs) :- ( T0 = h(T, Hs) -> ( memberchk('$sp', Hs) -> Sp = yes ; Sp = no ) ; T = T0, Sp = no ),
    (   K > 0, T = tok(id, M, _), catch(pp_macro(M, _, B), _, fail), is_list(B), B \== [] -> K1 is K - 1, ccl_udl_stream(B, K1, Bs0), ( Bs0 = [x(_, T1)|Bs1] -> Bs = [x(yes, T1)|Bs1] ; Bs = [] ), append(Bs, [x(macro, none)|Rs], Xs)
    ;   Xs = [x(Sp, T)|Rs] ), ccl_udl_stream(Ts, K, Rs).
ccl_udl_pairs([], _, _, []).
ccl_udl_pairs([x(macro, _)|Xs], Pv, P, Os) :- !, ( Xs = [x(_, T)|R] -> ccl_udl_pairs([x(yes, T)|R], Pv, P, Os) ; Os = [] ).
ccl_udl_pairs([x(Sp, T)|Xs], Pv, P, Os) :-
    (   T = tok(num, Cs, _) -> ( append(_, [C], Cs), \+ ccl_digit(C) -> Os = [o(num, Cs, none, joined)|Os1] ; Os = [o(num, Cs, none, number)|Os1] ), Pv1 = num(Cs)
    ;   T = tok(lit, A, _) -> Os = Os1, Pv1 = lit(A)
    ;   T = tok(id, N, _), Pv \== none -> ( Pv == first -> O = o(first, none, N, apart) ; Pv =.. [K, X], ( P == pasted -> J = pasted ; Sp == yes -> J = apart ; J = joined ), O = o(K, X, N, J) ), Os = [O|Os1], Pv1 = none
    ;   T = tok(id, N, _), P == pasted -> Os = [o(num, none, N, pasted), o(lit, none, N, pasted)|Os1], Pv1 = none
    ;   Os = Os1, Pv1 = none ),
    ccl_udl_pairs(Xs, Pv1, P, Os1).
ccl_udl_spelled(int(N), Sp, spelled(int(N), A)) :- integer(N), is_list(Sp), ccl_udl_is(Sp, N), number_codes(N, Dec), Sp \== Dec, !, atom_codes(A, Sp).
ccl_udl_spelled(E, _, E).
ccl_udl_value(Sp0, N) :- exclude(==(39), Sp0, Sp),
    (   Sp = [0'0, X|H], memberchk(X, [0'x, 0'X]) -> ccl_udl_digits(H, 16, 0, N)
    ;   Sp = [0'0, X|B], memberchk(X, [0'b, 0'B]) -> ccl_udl_digits(B, 2, 0, N)
    ;   Sp = [0'0|O], O \== [] -> ccl_udl_digits(O, 8, 0, N)
    ;   ccl_udl_digits(Sp, 10, 0, N) ).
ccl_udl_digits([], _, N, N) :- !.
ccl_udl_digits([C|Cs], B, A0, N) :- ( C >= 0'0, C =< 0'9 -> V is C - 0'0 ; C >= 0'a, C =< 0'f -> V is C - 0'a + 10 ; C >= 0'A, C =< 0'F -> V is C - 0'A + 10 ), V < B, A is A0 * B + V, ccl_udl_digits(Cs, B, A, N).
ccl_udl_base(int(_)).    ccl_udl_base(uint(_)).   ccl_udl_base(long(_)).   ccl_udl_base(ulong(_)).   ccl_udl_base(float(_)).
ccl_udl_base(str(_)).    ccl_udl_base(wstr(_)).   ccl_udl_base(u16str(_)). ccl_udl_base(u32str(_)).  ccl_udl_base(u8str(_)).
ccl_udl_base(chr(_)).    ccl_udl_base(wchr(_)).   ccl_udl_base(u16chr(_)). ccl_udl_base(u32chr(_)).
%% C++20: a requires-clause's CONSTRAINT is primary expressions joined by && and || ([temp.pre]: constraint-logical-
%% or-expression), never a postfix: read as a full expression, `requires C<T> [[nodiscard]] ...' took the attribute
%% for a subscript and the item stopped there (libc++'s ranges::iter_move)
ccl_constraint(E) --> ccl_constraint_and(A), ( ccl_p('||'), !, ccl_constraint(B), { E = bin('||', A, B) } ; { E = A } ).
ccl_constraint_and(E) --> ccl_primary(A), ( ccl_p('&&'), !, ccl_constraint_and(B), { E = bin('&&', A, B) } ; { E = A } ).
ccl_primary_(int, N, int(N))     --> !, [_].
ccl_primary_(uint, N, uint(N))   --> !, [_].                              % 9u
ccl_primary_(long, N, long(N))   --> !, [_].                              % 9L, 9LL
ccl_primary_(ulong, N, ulong(N)) --> !, [_].                              % 9ul
ccl_primary_(llong, big(A), cast(base([], [unsigned, long, long]), ulong(big(A)))) --> { ccl_big_type(A, base(_, [unsigned, long])) }, !, [_].   % `0xFFFFFFFFFFFFFFFFll' past LLONG_MAX: an unsigned long long (0.201), as a hex one is and clang reads a decimal one, the imaginary `lli' alike (ccl_imag_specs/3)
ccl_primary_(llong, N, cast(base([], [long, long]), long(N))) --> !, [_].   % `9ll' A LONG LONG (0.179): typed as the cast it amounts to, as `1.5f' is
ccl_primary_(ullong, N, cast(base([], [unsigned, long, long]), ulong(N))) --> !, [_].   % 9ull
ccl_primary_(bitint, N, wb(N)) --> !, [_].                                 % C23: 9wb, a _BitInt of the width the value needs
ccl_primary_(ubitint, N, uwb(N)) --> !, [_].                               % 9uwb
ccl_primary_(float, F, float(F)) --> !, [_].                                 % past the largest double an infinity, as clang reads it (0.143)
ccl_primary_(floatf, F, cast(base([], [float]), float(F))) --> !, [_].            % `1.5f' IS A FLOAT (0.108): typed as the cast it amounts to, so sizeof, _Generic and a template deduce float
ccl_primary_(floatl, A, cast(base([], [long, double]), ldbl(A))) --> !, [_].     % `1.5L' a long double, its text kept (0.154)
ccl_primary_(floatq, A, quad(A)) --> !, [_].                                    % GNU's `1.5Q' a __float128, its text kept (1.6.96)
ccl_primary_(floatudl, fs(A, Sfx), udl(Sfx, ldbl(A))) --> !, [_].              % `0.1_v': a user-defined floating literal, its text kept (0.160), which the literal operator takes as a long double
ccl_primary_(dec32, A, dec32(A)) --> !, [_].      % C23's decimal floating literals (0.129): `1.25df', `0.1dd', `10.0dl', the text kept
ccl_primary_(dec64, A, dec64(A)) --> !, [_].
ccl_primary_(dec128, A, dec128(A)) --> !, [_].
ccl_primary_(imag, F, imag(F)) --> !, [_].       % the imaginary literal `2.0i' (0.101): a `_Complex double' constant
ccl_primary_(imagf, F, imagf(F)) --> !, [_].     % `1.5if': a `_Complex float' one
ccl_primary_(imagl, A, imagl(A)) --> !, [_].     % `1.0li', `1.0il': a `_Complex long double' one (0.112), its text kept (0.154)
%% an integer imaginary literal is `imagi(Specs, N)', the real type's specifiers from its suffix and its VALUE as C types
%% a plain integer literal ([lex.icon], 6.4.4.1: the first of int and long that holds it, the unsigned kinds alike; a
%% literal past 2^60, `big(A)', a long by ccl_big_type): `3i' a `_Complex int', `3000000000i' a `_Complex long'
ccl_primary_(imagi, N, imagi(Sp, N))   --> !, [_], { ccl_imag_specs(imagi, N, Sp) }.
ccl_primary_(imagui, N, imagi(Sp, N))  --> !, [_], { ccl_imag_specs(imagui, N, Sp) }.
ccl_primary_(imagli, N, imagi(Sp, N))  --> !, [_], { ccl_imag_specs(imagli, N, Sp) }.
ccl_primary_(imaguli, N, imagi(Sp, N)) --> !, [_], { ccl_imag_specs(imaguli, N, Sp) }.
ccl_primary_(imaglli, N, imagi(Sp, N)) --> !, [_], { ccl_imag_specs(imaglli, N, Sp) }.
ccl_primary_(imagulli, N, imagi(Sp, N)) --> !, [_], { ccl_imag_specs(imagulli, N, Sp) }.
%% A DOUBLE OR A FLOAT LITERAL PAST THE LARGEST DOUBLE is an infinity, as clang reads it (0.143): every literal was
%% clamped while cocolog wrote an infinity `inf.0', which its own reader refused, so the AST beside a summary would not
%% consult; 1.10.28 writes `1.0Inf' and reads it back, and a stored read freezes its floats (0.132). The preprocessor
%% spells an infinite token back as `1e999'. A LONG DOUBLE LITERAL is `ldbl(Text)' (0.154; `imagl(Text)' for GNU's
%% imaginary one), the text the lexers spell (`1.18973149535723176502e+4932', `0x1.8p1'), which the lowering rounds
%% once to the long double's own format; it held the double nearest the text, clamped to the largest double, so
%% `LDBL_MAX' and `1e999L' were the largest double, `LDBL_MIN' a zero, and `0.1L' a double's 0.1
%% ADJACENT STRING LITERALS ARE ONE (C 6.4.5/5, [lex.string]/12; 0.196): their bodies joined -- UTF-8 bytes each, which the
%% lowering decodes for a wide one -- the kind the one with an encoding prefix gives: `"a" L"b"' and `L"a" "b"' are wide,
%% `u"x" "y"' a char16_t string; two different prefixes are not joined (a C++ error, C's to choose). Only plain ones were:
%% `L"ab" L"cd"' was refused, and so was a macro's `L"" x'.
ccl_primary_(K, S0, X)           --> { ccl_string_kind(K) }, !, [_], ccl_strings_k(K, S0, K1, S), { ccl_string_node(K1, S, X) }.
ccl_primary_(chr, C, chr(V))     --> !, [_], { ccl_plain_chr_value(C, V) }.
ccl_primary_(u8chr, _, _)        --> { \+ ccl_lang(cpp), \+ ccl_c_at_least(23) }, !, [tok(_, _, L)], { ccl_far(L), ccl_refuse(['use of undeclared identifier \'u8\'']) }.   % BELOW C23 NO u8 CHARACTER (1.6.85), clang's words: `u8' a name of nothing before the literal; it was C23's unsigned char
ccl_primary_(u8chr, C, X)        --> !, [_], { ccl_u8chr_node(C, X) }.
ccl_primary_(wchr, C0, wchr(C))   --> !, [_], { ccl_wchr_value(C0, C) }.
ccl_primary_(u16chr, C, u16chr(C)) --> !, [_].
ccl_primary_(u32chr, C, u32chr(C)) --> !, [_].
%% C++ primaries: this, true, false, nullptr, the casts, a functional cast of
%% a basic type, a lambda, and a qualified or template name
ccl_primary_(id, N, _) --> { memberchk(N, ['__has_include', '__has_include_next']) }, [tok(id, N, L)], ccl_peek(p, '('), !, { ccl_far(L), ccl_refuse(['\'', N, '\' must be used within a preprocessing directive']) }.   % CLANG'S WORDS OF AN INCLUDE'S QUESTION IN A TEXT LINE (1.6.84): `printf("%d", __has_include(<stdio.h>))' was a syntax error
ccl_primary_(id, true, bool(true)) --> ccl_c23, !, [_].                                      % C23: the predefined constants, keywords there and identifiers to this lexer
ccl_primary_(id, false, bool(false)) --> ccl_c23, !, [_].
ccl_primary_(id, nullptr, nullptr) --> ccl_c23, !, [_].
ccl_primary_(kw, this, this) --> ccl_cpp, !, ccl_kw(this).
ccl_primary_(kw, operator, E) --> ccl_cpp, !, ccl_kw(operator), ccl_op_name(Op), ( { Op = literal(_) }, ccl_peek(p, '<'), ccl_targs(genv, As) -> { E = tmpl(operator(Op), As) } ; { E = id(operator(Op)) } ).   % operator*() called by its name; a literal operator template with its arguments written, `operator""_t<'1', '2'>()' (1.6.98)
ccl_primary_(kw, true, bool(true)) --> ccl_cpp, !, ccl_kw(true).
ccl_primary_(kw, false, bool(false)) --> ccl_cpp, !, ccl_kw(false).
ccl_primary_(kw, nullptr, nullptr) --> ccl_cpp, !, ccl_kw(nullptr).
ccl_primary_(kw, KW, ccast(K, T, E)) --> ccl_cpp, { ccl_cast_kw(KW, K) }, !, ccl_kw(KW), ccl_p('<'), { Env = genv }, ccl_cast_type(Env, T), ccl_tclose, ccl_p('('), ccl_expr(E), ccl_p(')').
ccl_primary_(kw, K, ccast(functional, base([], [K]), E)) --> ccl_cpp, { ccl_basic_type(K) }, !, ccl_kw(K),
    ( ccl_p('('), ccl_p(')'), !, { E = none } ; ccl_p('('), !, ccl_expr(E), ccl_p(')') ; ccl_initializer(init(Is)), { Is = [] -> E = none ; Is = [item(_, X)], E = '$narrow_checked'(base([], [K]), X) } ).   % int(x), void(), int{}; `int{x}' a list-initialization, its narrowing asked (1.6.79)
ccl_primary_(kw, auto, decay_copy(E)) --> ccl_cpp, !, ccl_kw(auto), ( ccl_p('('), !, ccl_expr(E), ccl_p(')') ; ccl_p('{'), ccl_expr(E), ccl_p('}') ).   % C++23: auto(x), auto{x}: a decayed copy
ccl_primary_(kw, decltype, E) --> ccl_cpp, !, { Env = genv }, ccl_qname(Env, expr, Q), { ( Q = decltype(X) -> E = decltype_expr(X) ; E = Q ) }.   % decltype(e)::value, a scoped name
ccl_primary_(kw, typename, construct(T, As)) --> ccl_cpp, !, { Env = genv }, ccl_conv_type(Env, T),                    % typename X<T>::tag(): a temporary of a dependent type (`()' is the arguments, not a function type)
    ( ccl_p('('), !, ccl_args(As), ccl_p(')') ; ccl_initializer(init(Is)), { ccl_item_values(Is, As) } ).
ccl_primary_(kw, requires, requires_expr(Ps, Reqs)) --> ccl_cpp, !, ccl_kw(requires), { Env = genv },   % C++20: requires (params) { requirements }
    ( ccl_p('('), ccl_params(Env, Ps, _), ccl_p(')') ; { Ps = [] } ), ccl_p('{'), ccl_requirements(Env, Reqs), ccl_p('}').
%% A LIST OR MAP LITERAL IN C++ (0.269; CCLLIB.md's phase 0.10): `[' there begins a lambda's introducer too, so a literal
%% is read where its brackets cannot be one -- the token after the `]' that closes them is none that follows an
%% introducer (ccl_lambda_follows/1: `(', `{', `<', `->', an attribute, `mutable', `constexpr', `consteval', `static',
%% `noexcept', `requires'), as `[int; 5, 3];', `count([4, 5])' and `= [];' have it. Outside a library header's read (its
%% `[' is a lambda's), and `[[' stays an attribute's ([dcl.attr.grammar]/7). The literal is C's (the clause below)
ccl_primary_(p, '[', E) --> ccl_cpp, ccl_cpp_list_ahead, !, ccl_list_literal(E).
ccl_primary_(p, '[', lambda(Caps4, Ps, Ret, Body)) --> ccl_cpp, !, ccl_line(LL), ccl_p('['), { ccl_lambda_at(LL, At) }, ccl_lambda_caps(Caps), ccl_p(']'), { Env0 = genv },
    ( ccl_tparams(Env0, TPs, Env), { Caps1 = [tparams(TPs)|Caps] }, ( ccl_kw(requires), ccl_constraint(R1), ! ; { R1 = none } ) ; { Env = Env0, Caps1 = Caps, R1 = none } ),   % C++20: a template lambda, its parameters kept with the captures, and a requires-clause after them KEPT (0.112) as `lreq(R)'
    ccl_attrs, ( ccl_p('('), !, ccl_params(Env, Ps, LV), ccl_p(')') ; { Ps = [] } ), ccl_lambda_specs(Ms), ( ccl_p('->'), !, ccl_type_name(Env, Ret) ; { Ret = none } ),
    ( ccl_kw(requires), ccl_constraint(R2), ! ; { R2 = none } ),                                                       % C++20: a TRAILING requires-clause on a lambda (libc++'s __synth_three_way), kept too: the desugaring checks both as the operator template's constraint
    { ccl_lambda_reqs([R1, R2], Caps1, Caps2), append(Caps2, Ms, Caps3a), ( LV == true -> append(Caps3a, [lvariadic], Caps3) ; Caps3 = Caps3a ), append(Caps3, [At], Caps4) },               % `mutable' after the captures (0.117), its ellipsis `lvariadic' (1.6.58), its place last (0.236)
    ccl_push_scope, { ccl_declare_params(Ps), ccl_notes_mark(NM) }, ccl_compound(Env, Body), ccl_pop_scope, { ccl_notes_before(NM), ccl_lambda_capture_fault(Caps, Ps, Body) }.
ccl_primary_(kw, typeid, typeid(X)) --> ccl_cpp, !, ccl_kw(typeid), ccl_line(L), ccl_comma_here(S0), ccl_p('('), { Env = genv },   % RTTI's operator, which shared_ptr's __get_deleter compares: read as its own node and refused by name where a program writes one (nothing here emits a type_info)
    ( ccl_type_name(Env, T), ccl_peek(p, ')'), { X = type(T) } ; ccl_expr(E), { X = E, ccl_uneval_cpp(E, L, S0) } ), ccl_p(')').
ccl_primary_(id, N, E) --> ccl_typed_call_ahead(N), !, [tok(id, N, L)], { ccl_far(L) },
    ccl_targs(genv, Ts), ccl_macro_args(N, 1, As), { ccl_typed_call(N, Ts, As, L, E) }.
ccl_primary_(id, N, E) --> ccl_typed_name_ahead(N), [tok(id, N, L)], { ccl_far(L) }, ccl_targs(genv, Ts), ccl_typed_name_args(As),
    { ( ccl_typed_maker(N, M) -> ccl_typed_maker_call(N, M, Ts, As, L, E) ; ccl_typed_name_call(N, Ts, As, E) ) }, !.
%% `own' USED AS A NAME IS REFUSED WHERE IT IS USED (0.290). `own' is the owner's word in a declaration, so no object has
%% the name: a parameter written `const v *own' is an own pointer with no name, and `own->a' in the body read as a name
%% that nothing declares -- the first error came from elsewhere, `a borrow consumed' at a call that handed a borrow to
%% the own parameter. The word before a token that only a name can stand before is refused by name
ccl_primary_(id, own, _, [tok(id, own, L), tok(p, P, _)|_], _) :-
    memberchk(P, ['->', '.', '[', ']', ')', ';', ',', '=', '+', '-', '/', '%', '==', '!=', '<', '>', '<=', '>=', '&&', '||', '?', ':', '++', '--', '+=', '-=']), !,
    ccl_far(L),
    ccl_refuse(['`own'' is the owner''s word and names no object: a parameter written `T *own'' is an own pointer with no name (write `T *own NAME'', ',
                'or another name for a plain pointer)']).
%% C'S `_Generic' IN C++ (1.6.97): clang++'s extension, read before the clause of a qualified name below, which took the word
ccl_primary_(id, '_Generic', E) --> !, ccl_id('_Generic'), ccl_p('('), ccl_line(L), ccl_comma_here(S0), ccl_assign_expr(C), ccl_p(','), ccl_generic_assocs(As), ccl_p(')'), { ccl_generic_defaults(As, S0), ccl_generic_pick(C, As, E), ccl_dep_generic(L, C, As, E, S0), ccl_generic_words(C, As, E, L, S0) }.
ccl_primary_(id, '__null', cast(ptr([], base([], [void])), long(0))) --> ccl_cpp, !, ccl_id('__null').   % C++'s NULL, which the compiler's <stddef.h> gives as `__null' as clang's does (1.6.68): a null pointer of a long zero, told from a written `(void *)0', which C++ takes for no null pointer constant (cpp_void_null/1)
ccl_primary_(id, _, E) --> ccl_cpp, { Env = genv }, ccl_line(L), ccl_comma_here(S0), ccl_qname(Env, expr, Q), !, { atom(Q) -> ccl_cdep_value(Q, S0), ( S0 = [_, tok(p, X0, _)|_], memberchk(X0, ['(', '{']) -> ccl_cdep_type(Q, S0) ; true ) ; ccl_cdep_path(Q, S0) }, { ( atom(Q) -> ( ccl_ue_name(Q, E0) -> E = E0 ; E = id(Q) ) ; E = Q ) }, ( { atom(Q) } -> ( { E = id(_) } -> ccl_use_value(Q, L) ; [] ) ; { ccl_use_qual(Q, L) } ).   % a bare name's use is noted, as C's (1.6.70), and a namespace's qualified name's (1.6.172, ccl_use_qual/2)
ccl_primary_(p, '::', E) --> ccl_cpp, { Env = genv }, ccl_line(L), ccl_comma_here(S0), ccl_qname(Env, expr, Q), !, { ccl_cdep_path(Q, S0) }, { ( atom(Q) -> E = id(Q) ; E = Q ), ccl_use_qual(Q, L) }.
%% C11's `_Generic(e, T1: x1, ..., default: xd)' IS CHOSEN AT THE READ (0.93): the controlling expression's type is
%% asked of the symbol table the parser keeps (ccl_type_of/2, the macros' door), decayed and its top-level qualifiers
%% dropped (C17's lvalue conversion, DR 481), and the association whose type is the same -- typedefs resolved through,
%% the specifiers canonical, `unsigned' being `unsigned int' -- replaces the whole form, else `default', so the
%% check and the lowering never meet the node; a controlling expression the table cannot type keeps `generic/2',
%% which the lowering refuses by name. `<stdbit.h>''s type-generic functions are written on it.
%% EXPLICIT TYPES FOR A FUNCTION MACRO (0.261; CCLLIB.md's phase 0.2): in C, `max<double>(a, b)' is the macro max called
%% with types([double]) first, then its arguments -- a name that the registry holds as a macro, `<' types or constants `>'
%% (ccl_targs//2), then `('. C reads no `name < type', and a macro's name is no variable's, so it is never a comparison.
ccl_primary_(id, N, E)       --> !, [tok(id, N, L)], { ccl_far(L) }, ccl_use_value(N, L), { ccl_block_enum_value(N, E0) -> E = E0 ; E = id(N) }.   % a name used before any declaration of it is noted (1.1.2, ccl_use_note/3)
ccl_primary_(p, '(', stmt_expr(B)) --> ccl_p('('), ccl_peek(p, '{'), !, { Env = genv }, ccl_compound(Env, B), ccl_p(')').   % GNU ({ ... })
ccl_primary_(p, '(', F)      --> ccl_cpp, ccl_p('('), ccl_fold(F), !, ccl_p(')').    % C++17: a fold expression
ccl_primary_(p, '(', paren_callee(id(N))) --> ccl_cpp, ccl_p('('), ccl_id(N), ccl_p(')'), ccl_peek(p, '('), !.   % A PARENTHESIZED NAME CALLED, `(g)(a)' (1.6.22; [basic.lookup.argdep]/1): no argument's namespace is looked in, and it was `g(a)'
ccl_primary_(p, '(', E)      --> ccl_p('('), { ccl_targ_save(D) }, ( ccl_expr(E), !, { ccl_targ_restore(D) } ; { ccl_targ_restore(D), fail } ), ccl_p(')'), { ccl_paren_mark(E) }.   % a comparison's parentheses marked (1.6.185, ccl_paren_mark/1)
ccl_primary_(p, '[', E)      --> { \+ ccl_lang(cpp) }, ccl_list_literal(E).   % C: a list or map literal (0.263)
%% the brackets at the tokens' head are no lambda's introducer (0.269): nothing is read
ccl_cpp_list_ahead(S, S) :- \+ nb_current('$ccl_lib_unit', yes), S = [tok(p, '[', _)|T], T \= [tok(p, '[', _)|_],
    ccl_brackets_close(T, 0, After), \+ ccl_lambda_follows(After).
%% the tokens after the `]' that closes a `[' already passed, brackets, parentheses and braces counted on the way
ccl_brackets_close([tok(p, P, _)|T], D, After) :- memberchk(P, [']', ')', '}']), !, ( D =:= 0 -> P == ']', After = T ; D1 is D - 1, ccl_brackets_close(T, D1, After) ).
ccl_brackets_close([tok(p, P, _)|T], D, After) :- memberchk(P, ['[', '(', '{']), !, D1 is D + 1, ccl_brackets_close(T, D1, After).
ccl_brackets_close([_|T], D, After) :- ccl_brackets_close(T, D, After).
%% what follows a lambda's introducer: its template head, its parameters, its body, an attribute, a specifier
ccl_lambda_follows([tok(p, P, _)|_]) :- memberchk(P, ['(', '{', '<', '->']), !.
ccl_lambda_follows([tok(p, '[', _), tok(p, '[', _)|_]) :- !.
ccl_lambda_follows([tok(_, K, _)|_]) :- memberchk(K, [mutable, constexpr, consteval, static, noexcept, requires, '__attribute__', '__attribute']), !.
%% A LIST OR MAP LITERAL (0.263; CCLLIB.md's phase 0.6), in C: `[T; e, ...]' and `[K:V; k: v, ...]' (the owner's spelling,
%% "Use : in map literal type section"), or with no types
%% `[e, ...]' and `[k: v, ...]', a trailing comma taken; `[T;]' an empty one. Read as list_lit(L, Types, Items), an item
%% el(E) or kv(K, V), a key a conditional expression; the place where it stands gives it its type (ccl_lit_resolve/3)
ccl_list_literal(list_lit(L, Ts, Is)) --> ccl_line(L), ccl_p('['), ccl_lit_types(Ts), ccl_lit_items(Is), ccl_p(']').
ccl_lit_types(Ts) --> { Env = genv }, ccl_type_name(Env, T), ccl_lit_types_(T, Ts), !.
ccl_lit_types([]) --> [].
ccl_lit_types_(T, [T]) --> ccl_p(';').
ccl_lit_types_(T, [T, V]) --> ccl_p(':'), { Env = genv }, ccl_type_name(Env, V), ccl_p(';').
ccl_lit_types_(_, _) --> ccl_line(L), ccl_p(','), { Env = genv }, ccl_type_name(Env, _), ccl_p(';'), !, { ccl_lit_fail(L, ['a map literal''s types are written with a colon: [K:V; k: v]']) }.
ccl_lit_items([I|Is]) --> ccl_lit_item(I), !, ccl_lit_more(Is).
ccl_lit_items([]) --> [].
ccl_lit_more(Is) --> ccl_p(','), !, ccl_lit_after_comma(Is).
ccl_lit_more([]) --> [].
ccl_lit_after_comma([]) --> ccl_peek(p, ']'), !.
ccl_lit_after_comma(Is) --> ccl_lit_items(Is).
ccl_lit_item(I) --> ccl_cond_expr(K), ccl_lit_value(K, I).
ccl_lit_value(K, kv(K, V)) --> ccl_p(':'), !, ccl_assign_expr(V).
ccl_lit_value(K, el(E)) --> ccl_assign_rest(K, E).
%% ccl_lit_resolve(+E0, +Target, -E): a literal at a place that gives the type Target -- a declaration's declared type,
%% the left side of `=', a return's function's result, a call's parameter; `none' where none is given, as at `:=' --
%% is a call of its container's <name>_from over compound literals of its elements: `vector_int_from((int[3]){5, 3,
%% 9}, 3)', a map's `map_int_double_from(keys, values, n)', an empty one the empty object `(T){0}'. With no target the
%% container is vector<T> or map<K, V>, made as `vector<T>' in a type makes it; the types are the literal's, or its
%% elements' by C's usual conversions. Each element converts to its slot's type, a narrowing one refused, as C++'s braced
%% lists refuse it ([dcl.init.list]/7): a floating value to an integer type, an integer value that is no constant to a
%% floating type, a wider floating or integer type to a narrower one unless a constant that fits; two equal constant keys
%% are refused. Anything else is itself
ccl_lit_resolve(list_lit(L, Ts, Is), Target, E) :- !,
    ccl_lit_container(L, Ts, Is, Target, C, Kind, ETs), ccl_lit_make(L, C, Kind, ETs, Is, E).
ccl_lit_resolve(E, _, E).
%% the container: the target's instance, or the default one made now; Kind is seq or map, ETs the slots' types
ccl_lit_container(L, Ts, Is, Target, C, Kind, ETs) :- Target \== none, ccl_lit_instance(Target, IAs), !,
    ccl_lit_kind(L, Ts, Is, Kind), ccl_lit_slots(L, Kind, IAs, ETs),
    ( Ts == [] -> true ; ccl_lit_same(Ts, ETs) -> true ; ccl_lit_fail(L, ['the literal''s types are not those of the type it makes']) ),
    C = Target.
ccl_lit_container(L, _, _, Target, _, _, _) :- Target \== none, \+ ccl_lit_unknown(Target), !,
    ccl_lit_word(Target, W), ccl_lit_fail(L, ['a list literal makes a type macro''s instance, not ', W]).
ccl_lit_container(L, Ts, Is, _, C, Kind, ETs) :-
    ccl_lit_kind(L, Ts, Is, Kind),
    ( Ts \== [] -> ETs = Ts ; Is == [] -> ccl_lit_fail(L, ['an empty literal names its types: [int;] or [int:double;]']) ; ccl_lit_infer(L, Kind, Is, ETs) ),
    ( Kind == seq -> M = vector ; M = map ),
    ( ccl_type_macro(M, P) -> true ; ccl_lit_fail(L, ['a list literal needs the type macro ', M, ' (its macro file included)']) ),
    ccl_tmacro_instance(M, P, ETs, L, C).
ccl_lit_unknown(unknown).
ccl_lit_unknown(base(_, [typedef(N)])) :- \+ ccl_typedef_of(N, _).
%% the instance whose type the target is: its type arguments
ccl_lit_instance(Target, As) :- nb_current('$ccl_instances', Is), Is \== [],
    catch(ccl_resolve_type(Target, R), _, fail), R = base(_, [struct(Tag, _)]), atom(Tag),
    member(inst(_, As, IT, _), Is), catch(ccl_resolve_type(IT, IR), _, fail), IR = base(_, [struct(Tag2, _)]), Tag2 == Tag, !.
ccl_lit_kind(_, [_], _, seq) :- !.
ccl_lit_kind(_, [_, _], _, map) :- !.
ccl_lit_kind(_, [], [], seq) :- !.
ccl_lit_kind(_, [], Is, seq) :- forall(member(I, Is), I = el(_)), !.
ccl_lit_kind(_, [], Is, map) :- forall(member(I, Is), I = kv(_, _)), !.
ccl_lit_kind(L, _, _, _) :- ccl_lit_fail(L, ['a literal''s items are all elements or all key: value pairs']).
ccl_lit_slots(_, seq, [T|_], [T]) :- !.
ccl_lit_slots(_, map, [K, V|_], [K, V]) :- \+ V = int(_), !.
ccl_lit_slots(L, map, _, _) :- ccl_lit_fail(L, ['a key: value literal makes a type of two type arguments']).
ccl_lit_same([], []).
ccl_lit_same([A|As], [B|Bs]) :- catch(ccl_resolve_type(A, RA), _, fail), catch(ccl_resolve_type(B, RB), _, fail), ccl_lit_plain(RA, PA), ccl_lit_plain(RB, PB), PA == PB, ccl_lit_same(As, Bs).
ccl_lit_plain(base(_, S), base([], S)) :- !.
ccl_lit_plain(T, T).
%% the types of a literal with none: its elements' (its keys' and its values') by C's usual conversions
ccl_lit_infer(L, seq, Is, [T]) :- findall(E, member(el(E), Is), Es), ccl_lit_common(L, Es, T).
ccl_lit_infer(L, map, Is, [K, V]) :- findall(X, member(kv(X, _), Is), Ks), findall(Y, member(kv(_, Y), Is), Vs), ccl_lit_common(L, Ks, K), ccl_lit_common(L, Vs, V).
ccl_lit_common(L, Es, T) :- findall(T1, ( member(E, Es), ccl_lit_type(E, T1) ), Ts),
    (   Ts \== [], forall(member(X, Ts), ccl_is_arith(X)) -> Ts = [T0|Rest], ccl_lit_usual(Rest, T0, T)
    ;   Ts = [T0|Rest], forall(member(X, Rest), ccl_lit_same([X], [T0])) -> T = T0
    ;   ccl_lit_fail(L, ['the elements of a literal with no types have no common type: name its types']) ).
ccl_lit_usual([], T, T).
ccl_lit_usual([B|Bs], A, T) :- ccl_usual(A, B, A1), ccl_lit_usual(Bs, A1, T).
ccl_lit_type(E, T) :- catch(ccl_type_of(E, T0), _, fail), T0 \== unknown, ccl_decay(T0, T1), ccl_lit_plain(T1, T).
%% the call that makes the value, each element converted to its slot
ccl_lit_make(_, C, _, _, [], compound_lit(C, init([item([], int(0))]))) :- !.
ccl_lit_make(L, C, Kind, ETs, Is, call(id(F), Args)) :-
    ccl_lit_from(L, C, F), length(Is, N),
    (   Kind == seq -> ETs = [T], findall(X, member(el(X), Is), Xs), ccl_lit_slot_items(L, Xs, T, Ys),
        Args = [compound_lit(arr(int(N), T), init(Ys)), int(N)]
    ;   ETs = [K, V], findall(X, member(kv(X, _), Is), Ks), findall(Y, member(kv(_, Y), Is), Vs),
        ccl_lit_keys_unique(L, Ks), ccl_lit_slot_items(L, Ks, K, KYs), ccl_lit_slot_items(L, Vs, V, VYs),
        Args = [compound_lit(arr(int(N), K), init(KYs)), compound_lit(arr(int(N), V), init(VYs)), int(N)] ).
ccl_lit_from(L, C, F) :- ( catch(ccl_resolve_type(C, R), _, fail), R = base(_, [struct(TN0, _)]), atom(TN0) -> TN = TN0 ; C = base(_, [typedef(TN)]) ), atom(TN), !,
    atom_concat(TN, '_from', F), ccl_inst_ensure(F), ( catch(ccl_declared(F, _), _, fail) -> true ; ccl_lit_fail(L, ['the type ', TN, ' takes no literal: its instance defines no ', F]) ).
ccl_lit_from(L, C, _) :- ccl_lit_word(C, W), ccl_lit_fail(L, ['the type ', W, ' takes no literal']).
ccl_lit_slot_items(_, [], _, []).
ccl_lit_slot_items(L, [X0|Xs], T, [item([], X)|Ys]) :- ccl_lit_resolve(X0, T, X), ccl_lit_narrow(L, X, T), ccl_lit_slot_items(L, Xs, T, Ys).
ccl_lit_narrow(L, X, T) :- ( ccl_lit_type(X, XT), ccl_lit_narrows(X, XT, T) -> ccl_lit_word(XT, A), ccl_lit_word(T, B), ccl_lit_fail(L, ['narrowing conversion of an element of the literal from ', A, ' to ', B]) ; true ).
ccl_lit_narrows(_, XT, T) :- ccl_is_float(XT), ccl_is_integer(T), !.
ccl_lit_narrows(X, XT, T) :- ccl_is_float(XT), ccl_is_float(T), ccl_size_of(XT, SX), ccl_size_of(T, ST), SX > ST, \+ ccl_lit_float_const(X), !.
ccl_lit_narrows(X, XT, T) :- ccl_is_integer(XT), ccl_is_float(T), \+ ( once(ccl_const_eval(X, V)), integer(V) ), !.
ccl_lit_narrows(X, XT, T) :- ccl_is_integer(XT), ccl_is_integer(T), ( once(ccl_const_eval(X, V)), integer(V) -> \+ ccl_lit_fits(V, T) ; \+ ccl_lit_holds(T, XT) ), !.
ccl_lit_fits(V, T) :- ccl_size_of(T, S), S >= 8, !, ( ccl_lit_unsigned(T) -> V >= 0 ; true ).   % cocolog's integers are of 64 bits: a value it holds fits a signed 64-bit type
ccl_lit_fits(V, T) :- ccl_size_of(T, S), Bits is S * 8, ( ccl_lit_unsigned(T) -> V >= 0, V < 1 << Bits ; Half is 1 << (Bits - 1), V >= -Half, V < Half ).
ccl_lit_holds(T, XT) :- ccl_size_of(T, ST), ccl_size_of(XT, SX), ( ccl_lit_unsigned(T) -> ccl_lit_unsigned(XT), ST >= SX ; ccl_lit_unsigned(XT) -> ST > SX ; ST >= SX ).
ccl_lit_unsigned(T) :- catch(ccl_resolve_type(T, base(_, S)), _, fail), ( memberchk(unsigned, S) ; memberchk('_Bool', S) ; memberchk(bool, S) ), !.
%% a floating constant: a literal, its negation or a cast of one (ccl_const_eval/2 folds the integers alone)
ccl_lit_float_const(float(_)) :- !.
ccl_lit_float_const(int(_)) :- !.
ccl_lit_float_const(neg(X)) :- !, ccl_lit_float_const(X).
ccl_lit_float_const(cast(_, X)) :- !, ccl_lit_float_const(X).
ccl_lit_float_const(X) :- once(ccl_const_eval(X, _)).
ccl_lit_keys_unique(L, Ks) :- findall(V, ( member(K, Ks), once(ccl_const_eval(K, V)) ), Vs), msort(Vs, S),
    ( append(_, [A, B|_], S), A == B -> ccl_lit_fail(L, ['two equal keys in a map literal: ', A]) ; true ).
ccl_lit_word(T, W) :- ( catch(ccl_type_word(T, W0), _, fail) -> W = W0 ; W = 'that type' ).
ccl_lit_fail(L, Parts) :- atomic_list_concat(Parts, M), ccl_here(F, _), throw(error(list_literal(M), here(F, L))).
%% where a literal takes its type: a declaration's variables, the right side of `=', a call's arguments, a return
ccl_lit_vars(Ds, Ds) :- \+ memberchk(var(_, _, list_lit(_, _, _)), Ds), !.
ccl_lit_vars([], []).
ccl_lit_vars([var(N, T, I0)|Vs], [var(N, T, I)|Ws]) :- !, ccl_lit_resolve(I0, T, I), ccl_lit_vars(Vs, Ws).
ccl_lit_vars([X|Vs], [X|Ws]) :- ccl_lit_vars(Vs, Ws).
ccl_lit_assign('=', A, R0, R) :- R0 = list_lit(_, _, _), !, ( catch(ccl_type_of(A, T), _, fail) -> true ; T = none ), ccl_lit_resolve(R0, T, R).
ccl_lit_assign(_, _, R, R).
ccl_lit_args(F, As, Bs) :- memberchk(list_lit(_, _, _), As), !,
    ( F = id(N), atom(N), catch(ccl_declared(N, FT), _, fail), FT = fn(_, Ps, _) -> true ; Ps = [] ), ccl_lit_args_(As, Ps, Bs).
ccl_lit_args(_, As, As).
ccl_lit_args_([], _, []).
ccl_lit_args_([A|As], Ps, [B|Bs]) :- ( Ps = [param(T, _)|Ps1] -> true ; T = none, Ps1 = [] ), ccl_lit_arg(A, T, B), ccl_lit_args_(As, Ps1, Bs).
%% a literal as an argument takes its parameter's type; one with no parameter -- a variadic function's `...', a callee
%% with no prototype -- would make a value that nobody drops: refused
ccl_lit_arg(list_lit(L, _, _), none, _) :- !, ccl_lit_fail(L, ['a list literal as an argument takes its parameter''s type, and this argument has no parameter']).
ccl_lit_arg(A, T, B) :- ccl_lit_resolve(A, T, B).
ccl_lit_return(E0, E) :- E0 = list_lit(_, _, _), !, ( nb_current('$ccl_lit_ret', T), T \== [] -> true ; T = none ), ccl_lit_resolve(E0, T, E).
ccl_lit_return(E, E).
%% the result type of the function whose body is read, for its returns' literals: kept around the body, put back after
ccl_lit_ret_enter(Ret, Old) :- ( nb_current('$ccl_lit_ret', Old) -> true ; Old = [] ), nb_setval('$ccl_lit_ret', Ret).
ccl_lit_ret_leave(Old) :- nb_setval('$ccl_lit_ret', Old).
%% a typed call's look: a name and `<' -- the two tokens first, every name of an expression passes here -- a macro's name,
%% the list to its `>' (ccl_skip_targs/3), then `('
ccl_typed_call_ahead(N, S, S) :- S = [tok(id, N, _), tok(p, '<', _)|T], \+ nb_current('$ccl_lib_unit', yes), ccl_macro_name(N), ccl_skip_targs(T, 1, R), R = [tok(p, '(', _)|_].
ccl_typed_call(N, Ts, As, L, E) :-
    length(As, K), K1 is K + 1,
    (   ccl_is_macro(N, K1) -> ccl_expand_macro(N, [types(Ts)|As], E)
    ;   ccl_here(File, _), atomic_list_concat(['the macro ', N, ' takes no types before its ', K, ' argument(s)'], M), throw(error(macro_error(M, here(File, L)), _)) ).
%% A TYPED CALL BY NAME (0.305; what std::get needs: `get<0>(t)', `get<double>(t)'): in a unit with an instance, a name
%% that is no macro, no type macro and no name that the read declares, its list `<...>' and `(' -- `get<0>(t)' -- is the
%% call of the function `<instance>_<name>_<word>...' of the instance whose object, or a pointer to one, is the first
%% argument, as a call by name finds its function (ccl_inst_call_type/2, ccl_inst_call_args/5): each argument of the list
%% by its word, a constant's value, a type's (ccl_type_word/2) or, since 0.308, a function's name -- `visit<show>(v)' --,
%% so `get<0>(t)' is `tuple_int_double_get_0(&t)' and
%% `get<double>(t)' `tuple_int_double_get_double(&t)'. The function is made at its first use (ccl_inst_ensure/1), and a
%% module refuses by its own words a name that it has not, an index past the end. THE CALL IS DEREFERENCED WHERE THE
%% MODULE NAMES THE FUNCTION A PLACE, by the fact `place_<macro>_<name>' beside its type macro (ccl_typed_place/2):
%% `get<0>(t)' is `*tuple_int_double_get_0(&t)', an lvalue, as C++'s get gives a reference. C reads no other form of
%% `name<...>(...)': where the name is declared it is C's own relations, and where the first argument is no instance's
%% object the clause fails and C's reading stands, the name undeclared -- and C++'s, a call of one of the program's
%% templates. The arguments are read by a rule of their own (ccl_typed_name_args//1), so that a cut in their read does
%% not commit the primary expression to this clause
ccl_typed_name_ahead(N, S, S) :- S = [tok(id, N, _), tok(p, '<', _)|T], ( ccl_inst_any -> true ; ccl_typed_maker(N, _) ), \+ ccl_macro_name(N), \+ ccl_type_macro(N, _),
    \+ catch(ccl_declared(N, _), _, fail), ccl_skip_targs(T, 1, R), R = [tok(p, '(', _)|_].
ccl_typed_name_args(As) --> ccl_p('('), { ccl_targ_save(D) }, ( ccl_args(As), !, { ccl_targ_restore(D) } ; { ccl_targ_restore(D), fail } ), ccl_p(')').
ccl_typed_name_call(N, Ts, [A|As], E) :-
    ccl_inst_call_type(A, TN),
    (   ccl_typed_name_words(Ts, Ws) -> true
    ;   ccl_iop_fail(['the typed call ', N, '<...> of ', TN, ' takes types, constants and the names of functions between its < and >']) ),
    atomic_list_concat([N|Ws], '_', N1), atomic_list_concat([TN, '_', N1], F),
    (   ccl_inst_ensure(F), catch(ccl_declared(F, FT), _, fail), catch(ccl_resolve_type(FT, fn(_, Ps, V)), _, fail)
    ->  length([A|As], K), ( ccl_inst_call_count(Ps, V, K) -> true ; ccl_inst_call_miscount(N1, TN, Ps, K) ),
        ccl_inst_call_args([A|As], Ps, N1, TN, Args), ccl_lit_args(id(F), Args, Bs), C = call(id(F), Bs),
        ( ccl_typed_place(TN, N) -> E = deref(C) ; E = C )
    ;   atomic_list_concat(Ws, ', ', WL), ccl_iop_fail([TN, ' has no function ', N, '<', WL, '>: its type macro defines no ', F]) ).
%% A MAKER BY NAME (0.309; what std::make_unique needs: `make_unique<point>(x)', whose arguments name no instance): a
%% name that a type macro's file names its maker -- the fact `maker_<macro>_<name>' beside its type_<macro>/3, found
%% as a view's and a place's are --, its list `<...>' and `(' is the call of the function `<instance>_<name>' of the
%% instance that the macro makes of the list, made at its first use, the arguments as they are written:
%% `make_unique<point>(x)' is `unique_ptr_point_make_unique(x)', and `make_unique<point>()'
%% `unique_ptr_point_make_unique0()', the count first, as a call by name asks it. A unit with no instance reads it too
%% (`p := make_unique<point>(x)', ccl_typed_name_ahead/3). A count that no form of the name takes, and a name that the
%% module does not make, are refused by name
ccl_typed_maker(N, M) :- atom(N), \+ nb_current('$ccl_lib_unit', yes), nb_current('$ccl_macros', Ms), member(macro(C, _, 0), Ms),
    atom(C), atom_concat(maker_, R, C), atom_concat(Pre, N, R), atom_concat(M, '_', Pre), ccl_type_macro(M, _), !.
ccl_typed_maker_call(N, M, Ts, As, L, E) :-
    ccl_type_macro(M, P), ccl_tmacro_instance(M, P, Ts, L, T), ccl_inst_type_name(T, TN), length(As, K),
    (   ( ccl_inst_call_counted(N, K, N1) ; N1 = N ), atomic_list_concat([TN, '_', N1], F), ccl_inst_ensure(F),
        catch(ccl_declared(F, FT), _, fail), catch(ccl_resolve_type(FT, fn(_, Ps, V)), _, fail), ccl_inst_call_count(Ps, V, K)
    ->  ccl_lit_args(id(F), As, Bs), E = call(id(F), Bs)
    ;   atomic_list_concat([TN, '_', N], F0), ccl_inst_ensure(F0),
        (   catch(ccl_declared(F0, FT0), _, fail), catch(ccl_resolve_type(FT0, fn(_, Ps0, _)), _, fail)
        ->  ccl_inst_call_miscount(N, TN, Ps0, K)
        ;   ccl_iop_fail([TN, ' has no function ', N, ': its type macro defines no ', F0]) ) ).
%% IN C++ A STATEMENT THAT BEGINS WITH A TYPED CALL BY NAME OVER AN INSTANCE IS NO DECLARATION: a block item is read as
%% a declaration first, whose specifiers take `get<0>' for a template's name, and `get<0>(*pt) = 4;' declared `pt' a
%% pointer to it. The first argument's first token is an instance's object, or `*' or `&' before one
ccl_typed_name_stmt_ahead(S, S) :- S = [tok(id, N, _), tok(p, '<', _)|T], ccl_typed_name_ahead(N, S, _), ccl_skip_targs(T, 1, [tok(p, '(', _)|R]),
    ( R = [tok(p, Op, _), tok(id, X, _)|_], memberchk(Op, ['*', '&']) -> true ; R = [tok(id, X, _)|_] ), ccl_inst_call_type(id(X), _).
ccl_typed_name_words([], []).
ccl_typed_name_words([T|Ts], [W|Ws]) :- ccl_typed_name_word(T, W), ccl_typed_name_words(Ts, Ws).
ccl_typed_name_word(T, W) :- catch(ccl_const_eval(T, V), _, fail), integer(V), V >= 0, !, number_codes(V, Cs), atom_codes(W, Cs).
ccl_typed_name_word(T, W) :- catch(ccl_type_word(T, W), _, fail), !.
%% A FUNCTION'S NAME IS ITS OWN WORD (0.308): a name that the read declares a function, or does not declare -- a
%% family of functions, show_int and show_double for visit<show>(v) of <variant.pl>; an object's name is no word
ccl_typed_name_word(id(F), F) :- atom(F), \+ ( catch(ccl_declared(F, FT), _, fail), \+ catch(ccl_resolve_type(FT, fn(_, _, _)), _, fail) ), !.
%% the instance's type macro names the typed call's function a place: the fact `place_<macro>_<name>' of its macro file
ccl_typed_place(TN, N) :- nb_current('$ccl_instances', Is), member(inst(M, _, IT, _), Is), ccl_inst_type_name(IT, TN), !,
    atomic_list_concat([place_, M, '_', N], C), nb_current('$ccl_macros', Ms), memberchk(macro(C, _, 0), Ms), !.
ccl_imag_specs(imagulli, _, [unsigned, long, long]) :- !.   % `4ulli', `3lli' (0.179)
ccl_imag_specs(imaglli, N, Sp) :- !, ( N = big(A), ccl_big_type(A, base(_, [unsigned, long])) -> Sp = [unsigned, long, long] ; Sp = [long, long] ).
ccl_imag_specs(K, big(A), Sp) :- !, ccl_big_type(A, base(_, Sp0)), ( memberchk(K, [imagui, imaguli]), Sp0 = [long] -> Sp = [unsigned, long] ; Sp = Sp0 ).
ccl_imag_specs(imagi, N, Sp) :- !, ( N =< 2147483647 -> Sp = [int] ; Sp = [long] ).
ccl_imag_specs(imagui, N, Sp) :- !, ( N =< 4294967295 -> Sp = [unsigned] ; Sp = [unsigned, long] ).
ccl_imag_specs(imagli, _, [long]) :- !.
ccl_imag_specs(imaguli, _, [unsigned, long]).
ccl_lambda_reqs([], Caps, Caps).
ccl_lambda_reqs([R|Rs], Caps0, Caps) :- ( R == none -> Caps1 = Caps0 ; append(Caps0, [lreq(R)], Caps1) ), ccl_lambda_reqs(Rs, Caps1, Caps).
%% A LAMBDA KEEPS ITS PLACE (0.236; [expr.prim.lambda.closure]/1: each lambda-expression's type is a unique class), `at(Line, K)'
%% last among its captures, K its count in the file's read (ccl_with_file/2 starts it): two lambdas of one text in one
%% function were one closure, the desugaring's memo keyed by the text -- `std::is_same_v<decltype(a), decltype(b)>' of `auto a =
%% [] {}; auto b = [] {};' was 1, and their type information one
ccl_lambda_at(L, at(L, K)) :- ccl_global('$ccl_lambda_seq', K, 0), K1 is K + 1, nb_setval('$ccl_lambda_seq', K1).
%% C++23: the specifiers with or without the parentheses (`[] mutable -> int { }'), a static lambda, an attribute after the captures
ccl_lambda_specs(Ms) --> ccl_gnu_attr, !, ccl_lambda_specs(Ms).                                                 % an attribute after the parameters
ccl_lambda_specs([mutable|Ms]) --> ccl_kw(mutable), !, ccl_lambda_specs(Ms).                                    % KEPT (0.117): a non-mutable lambda's by-value captures are const, which the desugaring checks
ccl_lambda_specs(Ms) --> ccl_kw(K), { memberchk(K, [constexpr, consteval, static]) }, !, ccl_lambda_specs(Ms).
ccl_lambda_specs([lnx(Y)|Ms]) --> ccl_kw(noexcept), !, ( ccl_p('('), ccl_nx_arg(Y), ccl_p(')'), ! ; { Y = yes } ), ccl_lambda_specs(Ms).   % KEPT (0.205): `lnx(yes | no | cond(E))', its call operator's noexcept, which the desugaring gives it
ccl_lambda_specs([]) --> [].
%% the requirements of a requires-expression: typename T; { e } -> C; requires e; e;
ccl_requirements(Env, [R|Rs]) --> ccl_requirement(Env, R), !, ccl_requirements(Env, Rs).
ccl_requirements(_, []) --> [].
ccl_requirement(Env, type(T)) --> ccl_peek(kw, typename), !, ccl_type_name(Env, T), ccl_p(';').   % the specifiers read `typename' themselves (0.115; reader 109): eaten here, `typename _Rp::key_type;' with `key_type' declared nowhere yet was no type, and <print>'s `format_kind' stopped the read
ccl_requirement(_, compound(E, C)) --> ccl_p('{'), !, ccl_expr(E), ccl_p('}'), ( ccl_p('->'), ccl_cond_expr(C) ; { C = none } ), ccl_p(';').
ccl_requirement(_, nested(E)) --> ccl_kw(requires), !, ccl_cond_expr(E), ccl_p(';').
ccl_requirement(_, expr(E)) --> ccl_expr(E), ccl_p(';').
ccl_cast_kw(static_cast, static). ccl_cast_kw(dynamic_cast, dynamic). ccl_cast_kw(reinterpret_cast, reinterpret). ccl_cast_kw(const_cast, const).
ccl_lambda_caps([]) --> ccl_peek(p, ']'), !.
ccl_lambda_caps([C|Cs]) --> ccl_lambda_cap(C), ( ccl_p(','), !, ccl_lambda_caps(Cs) ; { Cs = [] } ).
%% AN INIT-CAPTURE, C++14's `[n = e]' and `[&n = e]': the closure's member is named by the capture and
%% initialized by an expression of the enclosing scope, which need name nothing of the same name at all.
%% libc++'s radix sort writes `[__map = std::move(__map)](const auto &__x) { ... }', and without this the
%% read of `<algorithm>' stopped at line 13676 of 14177.
ccl_lambda_cap(cap(default, '=')) --> ccl_p('='), !.
ccl_lambda_cap(cap(init_pack, N, E)) --> ccl_p('...'), ccl_id(N), ccl_p('='), !, { ccl_own_not(N), ccl_use_pend(N) }, ccl_assign_expr(E).   % C++20's INIT-CAPTURE PACK, `[...xs = std::move(ts)]' (P0780; reader 150): one init-capture an element of the pack its initializer expands over (cpp_subst_caps)
ccl_lambda_cap(cap(init_ref_pack, N, E)) --> ccl_p('&'), ccl_p('...'), ccl_id(N), ccl_p('='), !, { ccl_own_not(N), ccl_use_pend(N) }, ccl_assign_expr(E).   % ... and `[&...xs = ts]', each a reference
ccl_lambda_cap(cap(init_ref, N, E)) --> ccl_p('&'), ccl_id(N), ccl_p('='), !, { ccl_own_not(N), ccl_use_pend(N) }, ccl_assign_expr(E).   % `[&r = e]': the member a REFERENCE bound to e (0.112: it read as `[r = e]')
ccl_lambda_cap(C) --> ccl_p('&'), !, ( ccl_id(N), !, { C = cap(ref, N) } ; { C = cap(default, '&') } ).
ccl_lambda_cap(cap(this)) --> ccl_kw(this), !.
ccl_lambda_cap(cap(star_this)) --> ccl_p('*'), ccl_kw(this), !.                          % C++17's `[*this]': the object captured BY VALUE (0.99)
ccl_lambda_cap(cap(pack, N)) --> ccl_id(N), ccl_p('...'), !.                             % a pack captured, `[xs...]': expanded with the enclosing template's bindings (cpp_subst)
ccl_lambda_cap(cap(init, N, E)) --> ccl_id(N), ccl_p('='), !, { ccl_own_not(N), ccl_use_pend(N) }, ccl_assign_expr(E).
ccl_lambda_cap(cap(val, N)) --> ccl_id(N).
%% (... op E) is fold(Op, dots, E); (E op ...) fold(Op, E, dots); (A op ... op B) fold(Op, A, dots, B): the desugaring finds the pack's side
ccl_fold(fold(Op, dots, E)) --> ccl_p('...'), !, ccl_fold_op(Op), ccl_cast_expr(E).
ccl_fold(F) --> ccl_cast_expr(A), ccl_fold_op(Op), ccl_p('...'), ( ccl_fold_op(Op), !, ccl_cast_expr(B), { F = fold(Op, A, dots, B) } ; { F = fold(Op, A, dots) } ).
ccl_fold_op(Op) --> [tok(p, Op, _)], { ccl_binop(Op, _) ; memberchk(Op, [',', '=', '+=', '-=', '*=', '/=', '%=', '&=', '|=', '^=', '<<=', '>>=']) }, !.
%% ADJACENT STRING LITERALS ARE ONE (C17 5.1.1.2/6), joined once (0.298): the pieces gathered, then each copied once
%% (ccl_append_all/2). The text joined so far was copied again at each piece, a cost as the square of the literal's
%% size -- 100 KB of base64 in pieces of 96 characters took 13 s and 4.5 GB (a finding of a program over 0.284)
ccl_strings(S0, S) --> ccl_str_pieces(Ps), { Ps == [] -> S = S0 ; ccl_append_all([S0|Ps], S) }.
ccl_str_pieces([S1|Ps]) --> [tok(str, S1, _)], !, ccl_str_pieces(Ps).
ccl_str_pieces([]) --> [].
ccl_strings_k(K0, S0, K, S) --> ccl_strs_k(K0, K, Ps), { Ps == [] -> S = S0 ; ccl_append_all([S0|Ps], S) }.
ccl_strs_k(K0, K, [S1|Ps]) --> [tok(K1, S1, _)], { ccl_string_kind(K1), ccl_kind_join(K0, K1, K2) }, !, ccl_strs_k(K2, K, Ps).
ccl_strs_k(K, K, []) --> [].
%% the lists of a list, in their order, as one list: each but the last copied once
ccl_append_all([L], L) :- !.
ccl_append_all([L|Ls], S) :- ccl_append_all(Ls, S1), append(L, S1, S).
ccl_string_kind(str).  ccl_string_kind(wstr).  ccl_string_kind(u16str).  ccl_string_kind(u32str).  ccl_string_kind(u8str).
ccl_kind_join(K, K, K) :- !.
ccl_kind_join(str, K, K) :- !.
ccl_kind_join(K, str, K).
%% a u8 string is char8_t's at C23 and C++20, a plain one before (C 6.4.5/6, [lex.string]/6): `u8str(S)' only where it is
%% another type
ccl_string_node(u8str, S, X) :- !, ( ccl_u8_typed -> X = u8str(S) ; X = str(S) ).
ccl_string_node(K, S, X) :- X =.. [K, S].
ccl_u8_typed :- ( ccl_lang(cpp) -> ccl_std_at_least(20) ; ccl_c_at_least(23) ).
%% a u8 character: C++20's char8_t, C23's unsigned char, C++17's char ([lex.ccon]/3, C 6.4.4.5/12), a cast of the char as
%% `1.5f' is a float's (C17 has none, and reads one as C++17 does)
ccl_u8chr_node(C, cast(base([], [char8_t]), chr(C))) :- ccl_lang(cpp), ccl_std_at_least(20), !.
ccl_u8chr_node(C, cast(base([], [unsigned, char]), chr(C))) :- ccl_lang(c), ccl_c_at_least(23), !.
ccl_u8chr_node(C, chr(V)) :- ccl_plain_chr_value(C, V).
%% A PLAIN CHARACTER LITERAL'S VALUE PAST 127 IS A CHAR'S (C 6.4.4.4/10, [lex.ccon]/2; 0.196): the value of a char holding it,
%% converted to int in C -- `'\xE9'' is -23 where plain char is signed, 233 where it is unsigned (aarch64 Linux,
%% ccl_char_unsigned/0), as clang has it. It was 233 on both, and `c == '\xff'' over `char c = '\xff';' was false
ccl_plain_chr_value(C, V) :- integer(C), C >= 128, C =< 255, \+ catch(ccl_char_unsigned, _, fail), !, V is C - 256.
ccl_plain_chr_value(C, C).
%% A WIDE CHARACTER'S VALUE IS A wchar_t'S (1.6.182; C 6.4.4.4/11, [lex.ccon]/7): an escape past a signed wchar_t's range,
%% `L'\xffffffff'', is -1 where wchar_t is an int, as clang has it, and 4294967295 where it is unsigned (__WCHAR_UNSIGNED__,
%% aarch64 Linux); the native lexer gave no token past an int's range, `expected expression'
ccl_wchr_value(C0, C) :- integer(C0), C0 >= 2147483648, C0 < 4294967296, \+ catch(pp_predef_macro('__WCHAR_UNSIGNED__', obj, _), _, fail), !, C is C0 - 4294967296.
ccl_wchr_value(C, C).
