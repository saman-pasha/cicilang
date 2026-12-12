%% cicilang -- library(ccl_ir): the lowering. cicilang_ir(+Units, -IR) takes
%% the ASTs cicilang_ast/2 answers and gives an LLVM IR module as text.
%%
%% The symbol table is rebuilt from the units the way the parser builds it
%% (ccl_note_item/1, library(ccl_syntax)), so the lowering types every
%% expression with ccl_type_of/2 (library(ccl_infer)) -- the same inference
%% the macros and `:=' use -- and lays structs out with ccl_size_of/2.
%%
%% One clause per construct: ir_stmt/1 for statements, ir_expr/3 for an
%% expression's value and C type, ir_lval/3 for an address. Locals are
%% allocas in the entry block (mem2reg lifts them); conversions follow C's
%% usual arithmetic conversions; `defer' is the static cleanup chain: every
%% exit of a scope -- its end, a return, a break or continue -- runs the
%% scope's defers last-registered-first, inline on that path.
%%
%% What lowers today (M2): functions and prototypes; globals with constant
%% initializers; int, char, short, long, float, double, pointers, arrays,
%% structs, typedefs, enums; declarations with initializers; if, while, do,
%% for, switch, return, break, continue, goto, defer; every operator, calls
%% (variadic too), casts, sizeof, ?:, the comma, compound literals,
%% statement expressions; unions (a scalar of the union's alignment, padded,
%% every member at its address), bitfields (a struct's shape follows its C
%% layout, a run of bitfields one [K x i8] read and written through masks),
%% static locals (a private global of the function's). Not yet: VLAs,
%% long double (as a double) -- each throws error(not_lowered(What), where(F)); the complex types are lowered since 0.100.
%%
%% A struct by value crosses a call the way the platform's C ABI says (M3):
%% on x86-64 (SysV) a struct of 16 bytes or less is split into eightbytes,
%% each INTEGER (an iN of the bytes it holds) or SSE (float, double,
%% <2 x float>), passed and returned as those pieces; a bigger one is passed
%% in memory (ptr byval) and returned through sret. On arm64 (AAPCS64) 16
%% bytes or less is i64 or [2 x i64], a homogeneous float aggregate [k x T],
%% and a bigger one goes by a pointer to a copy, returned through sret. The
%% host decides (uname -m); ir_abi/2 classifies, ir_fn_sig/6 spells a
%% signature, and a define, a call and a declare all read the same answer.
%%
%% THE SURFACE:
%%   ccl_ir_units(+Units, -IR)     IR the module text, an atom
%%   ccl_ir_function(+Item, -Text) one function, for the curious

:- use_module(library(ccl_infer)).
:- use_module(library(ccl_check)).
:- use_module(library(ccl_cpp)).                                          % M6: the C++ forms desugared to the C below

%% the lowering's version: part of the key of every IR the driver keeps in the
%% store (library(ccl_driver)); BUMP it whenever the check or the lowering
%% changes what they emit, as ccl_reader_version/1 is bumped for the grammar
ccl_lowering_version(295).   % 295 (1.6.133): a reference's binding is judged at more sites and over a class's value -- a class's prvalue by its form for a non-const lvalue reference and a class's lvalue for an rvalue reference (cpp_ref_class_prvalue/3, cpp_ref_class_lvalue/3), a return's value for a reference result, a member reference's initializer (cpp_ref_member_binds/3), a reference parameter's default argument (cpp_param_default_refs/1), an init-capture by reference and a static cast to a reference (cpp_cast_ref_words/3) --, and a reference bound to a moved object of a class is bound to the object, where a kept IR of a program now refused, or of one that was refused, would be served; 294 (1.6.132): a braced `new' of a plain record or an array stores its items a leaf at a time, an inner list and an array of arrays among them (cpp_new_fill_all/5), one braced list is an aggregate's own list (cpp_aggregate_args/2), a plain union's member type is named with its scope (cpp_plain_member_type/3), GCC's alias names a function template's instance by its Itanium name, one that the unit makes after the alias too (cpp_ita_own_fn_instance/7, cpp_alias_late/2), a lambda reaches a static local that it names through a reference in its closure, a constant by its value (cpp_static_shared/2), an enclosing local that a lambda names in unevaluated operands alone is written out of its body (cpp_lambda_uneval_names/4), a reference's initializer, a local's and a namespace's, is judged as a call's argument is, and an rvalue reference binds no lvalue of its own type (cpp_ref_init_check/2), and ccllib's bitset reads from a stream and takes a number as its right operand, its pointers order beside a null pointer; 293 (1.6.131): a declaration that a goto jumps past is a declaration with no initializer at the label (ck_dead_decls/2, ck_dd_all/4), a reference at namespace scope is its object's address and one bound to a constant a temporary of static storage (ir_gconst_t/5), a static local's address in another static local's initializer is the function's private global (ir_static_local_sym/3), a union class's and a local class's members are walked for the classes that they define (cpp_sco_body/2, cpp_sco_local/2), an alias of a member function's Itanium name is the member (cpp_own_itanium_fn/2) -- a kept IR of a program now refused, or of one that was refused, would be served; 292 (1.6.130): a step over a record is refused in C++ too, in clang++'s words (ir_step/7; the desugaring's cpp_builtin_op_words/4 for a prefix one), where a plain struct's postfix step reached LLVM's parser; the reader's calls of an instance's `_bool', `_not' and steps are new IR for the programs that write them; 291 (1.6.129): a `mutable' own member written in a const member function, whose call ends the caller's borrows (ck_const_owner_slot/1, ck_param_mutable_own/2), a member function's result tied to `this', a record's value of static pointers stored into new memory (ck_static_record/1), a switch over a setjmp's value (ck_switch_entry/6), a call through a pointer whose declaration has GCC's noreturn (ccl_noreturn_type/1) -- a kept IR of a program now refused, or of one that was refused, would be served; 290 (1.6.128): the C library's flows through an out-parameter (ck_lib_flow/3: strtol's end, strtok_r's save), the out-allocators of the library and of the program (ck_out_alloc/3, ck_out_allocates/3) with the result's test that says which road the caller is on (ck_out_refine/5), a plain struct handed by its address after a move or a free of its own field (ck_dropped_arg/6), the own fields of a global array of records (ck_slot_path/3, ck_slot_holder/2, the lowering's ir_static_place/1 over an element), a releaser found at any parameter (nth1/3), a function of another unit writes the own arrays and slots of external linkage (ck_extern_fns/2), a switch that no path leaves (ck_switch_never/1) and a conditional's arm that does not return, the closing brace's line of a function declared not to return, `pv[0]' and a pointer to a local pointer (ck_two_levels/3), a statement expression's value and C++'s new-expression whole (ck_whole_value/2) -- a kept IR of a program now refused, or of one that was refused, would be served; 289 (1.6.127): a local record's slot, a local array's element and a compound literal's slot hold the borrow that they are given (ck_local_slot/1), a holder's value is what it holds (ck_kind/3), a parameter's borrow stored through another parameter, through an out-parameter or in a global is a flow in C too (ck_flow_carried/2, ck_flow_locals/4), new memory for a plain parameter of the program's own function is thrown away (ck_arg_dropped/4), a pointer that a local record keeps points to the local that its slot borrows (ck_member_points_to/3), a block's own declaration of a function is the one that a call reads (ir_block_declared/1) -- a kept IR of a program now refused, or of one that was refused, would be served
%% ccl_lowering_version(288).   % 288 (1.6.126): an own pointer of static storage is an own slot -- its store frees what it held, its move, its free and an own parameter null it (ir_own_elem/1, ir_static_place/1); a computed goto beside a defer that it shares with its labels (ir_sig_agree/2); a call with no prototype built with clang's warnings and by the declarations before it (ir_arg_count/4, ir_seen_fn_type/5); the safe part's releasers, whole copies, volatile locals across a longjmp, a freed pointer's address, a for's declaration that a goto passes; 287 (1.6.125): a name's attributes over every declaration of it (ir_name_index/2, ir_fattr_of/3); a deprecated typedef's, tag's, enumerator's and member's use (ir_dep_decl/3, ir_dep_type/1, ir_dep_enumerator_use/1, ir_dep_member_use/2, ir_dep_items/6), a case label's enumerator by clang's -Wdeprecated-declarations-switch-case (ir_dep_case/1), a deprecated name in a constant initializer and an unevaluated operand (ir_dep_walk/1); gnu_inline on a function that is not inline (ir_attr_ignored/2); strncat's size (ir_strncat_warn/3); the driver's word of a deprecated name at the name's own line (dr_dep_span/6), a macro's note (dr_dep_macro/6), an item's line (dr_dep_item_line/4), the note's file by the attribute's word (dr_dep_named/4), and the tokens' words of a declaration of a tag alone and of packed (dr_ign_scan/3); 286 (1.6.124): the words of the file's text -- a multi-character constant, an unknown escape, a decimal literal that only an unsigned type holds, `/*' in a block comment, a trigraph, a backslash and a newline with a space between (the preprocessor's pp_lit_warns/2, pp_big_warns/3 and pp_rawl/6, first on their line by dr_pp_lex/2); a result thrown away of a function of warn_unused_result or [[nodiscard]] (ir_fattr_result/2), the attribute on a function of no value (ir_attr_void_warn/3), a use of a deprecated function or object (ir_deprecated_use/2), a memory function's size that is the sizeof of its pointer (ir_memaccess_call/2); the preprocessor's of a command line's macro defined again, of #line's and #include_next's extra tokens and of #include_next in the file itself (pp_next_outside/2); a typedef of no name over a tag or a typedef's name (dr_typedef_nameless/1); 285 (1.6.123): clang's warnings of a switch (ir_switch_warns/4), of a comparison against a string literal and of distinct pointer types (ir_cmp_warn/5), of an extern object's initializer, of a declaration that declares nothing, a member's too (ir_member_nothing/1, the layout's mark tagdef/2), of a null pointer's indirection (ir_null_deref_warn/1), of C's absolute value functions (ir_abs_warn/5), of sizeof over sizeof (ir_sizeof_div_warn/2, dr_sizeof_div/5), of a logical not on a comparison's left (ir_lnot_warn/3, dr_lnot_match/4) and of a dangling else (ir_trailing_else/2, dr_if_else/3); the tokens' own of a specifier written twice and a typedef of no name (dr_spec_warns/2); the preprocessor's of a macro defined again, of a builtin macro and of a directive's extra tokens (pp_redef_warn/2, pp_dir_extra/3); 284 (1.6.122): a conversion's warning at its value's line (dr_value_line/4), an item's line its statement's ('$ccl_item_line'/3), the narrowing's note, a double literal that rounds to zero (dr_tiny_warns/2), C++'s designators out of order (ir_reorder_warn/4, cpp_reorder_check/2), an enumerator's enumeration by its scope (ir_enum_conv_source/4, cpp_typed_const/4), a read whose build said a warning not kept (ccl_kb_unkeep/1), C's cast and compound literal of an undeclared name, an array member's braced items asked (cpp_agg_all_braced/2, cpp_raw_sub/3), a file's constexpr object's and a static member's constant (ir_ginit_conv_cx/2, cpp_static_conv_warn/3), a precedence warning in a line's later statement (dr_line_stmt/3), braces around a scalar (ir_gbraced/3, cpp_braced_warn/2); 283 (1.6.121): C++'s literal for a class's enumeration refused at each place (cpp_enum_raw_call/2, cpp_raw_items_call/2, cpp_static_enum_check/6), the enumeration named as the place's declaration writes it (cpp_enum_written_call/2), a constant past 2^60 for a bit-field (ir_bf_big_low/3), the one-bit word a 1's alone with its member's name (ir_bf_named/2), stdbool's true for a one-bit field quiet in C (dr_true_start/3), a macro's note of a conversion's value (dr_value_mnote/4), an assignment's conversion warnings in clang's order (ir_ca_assign/1); 282 (1.6.120): a long double literal's conversion words by its exact value and to its type's digits (ir_ld_lit/5, ir_ld_text/5), a double's 64-bit low bound itself in range, C's arrays of no bound by their composite type (ir_composite_arrays/2), a tentative one that nothing completes one element (ir_tent_one/5), sizeof of one refused in clang's words, and a new-expression's aggregate items at the statement's line (cpp_new_line/1); 281 (1.6.119): an initializer's bit-field truncation said at once in the items' order (bfi/1), a C++ comma as an lvalue says its left operand's words, a literal's token holds its value (lit/1), and a braced list at a held place is cut only where no earlier item meets it (ir_sem_cut/3), and a global array's alignment is written as clang's (ir_galign/2); 280 (1.6.117): a local's designated items in their places' order where one place holds another's, a braced list there cut into its leaves (ir_sem_cut/3), a character array's list that brace elision makes said at every level and the program's own lists held by their identity (ir_elided_walk/2), the overrides of an item that brace elision places (ir_io_elide/3), and an argument's conversion word at the argument (ir_site_conv_warn/4); 279 (1.6.116): a label that a reached later goto names is reached (ir_gr_labels/2), a const or pure call as a comma's left operand and its words at once, a const reference's converted temporary's words, a global record's items' conversions in their places' order with the elided members, a character array's own list's fitting values unsaid, and a local's designated items evaluated in their places' order (ir_sem_order/3); 278 (1.6.115): a value thrown away names its token (mb/2) and a macro's body says none of it, sizeof's conditionals warn, C++'s __builtin_expect thrown away keeps its words, a member and a global made by a value's conversion function, C's initializer that overrides an earlier one (ir_io_check/4) with its side effects dropped, a positional item after a deep designator in its place (ir_io_deep/3), GNU's range with side effects refused after the function's words, a compound literal's overrides; 277 (1.6.114): two user conversions refused at an argument, a reference, an element, a member, a default member initializer and a default argument, a member made by its value's conversion function, a conditional's arms converted by [expr.cond]/4 and refused where neither converts, a conversion function over a conditional's value, a braced temporary of an aggregate with a destructor, and C's conditional of a pointer and an integer, of two incompatible pointers and of a record; 276 (1.6.113): a new-expression's arguments converted and copied, a copy-initialization of two user conversions refused and one by the value's conversion function, a global's cast to its own class, a C global's list elided before its designator (ir_gelide_pre/3), a statement expression's value thrown away and a call of a const or pure function (ir_call_fattr/2); 275 (1.6.112): the conversion warnings of a full expression in clang's order (ir_ca_root/1), a const object's value and characters in the fortify check (ir_cobj_fold/3, ir_fort_expr_cs/4), a value thrown away by clang's rule (ir_unused_res/2) and a comparison in parentheses (ir_paren_pair/2), a for's step's, the _chk builtins (ir_fort_chk/4) and _Generic's constraints; 274 (1.6.111): C++'s enumerator of an enum that promotes to no int is its enum's value, a format named by a const object and a C++ member's format, -Wstring-plus-int of a wide literal and in a global's initializer, a 64-bit constant's overflow, the range's words and C's enumerator of an unnamed enum in -Wenum-compare (ir_enumerator_typed/2, ir_fmt_const_str/3, ir_fmt_member/6, ir_wrap_wide/3, ir_range_const_text/3); 273 (1.6.110): clang's fortify warnings -- a size, a source string, a format's least length and scanf's field width past the destination's size -- held to the body's end (ir_fort_check/4, ir_fmt_least/3), and Microsoft's and scanf's `m' length modifiers with clang's types (ir_fmt_lm_k/6); 272 (1.6.109): clang's format warnings over printf, scanf and their kin, each a candidate of its call that the driver finds; 271 (1.6.108): a class defined in a member's declaration, a loop's empty body, structured bindings of an array, and clang's precedence warnings of a bitwise operator and a shift; 270 (1.6.107): clang's default warnings of comparisons, logical operands, casts, a string plus an integer, a floating constant's magnitude, sizeof of an array parameter, an assignment as a condition and an empty body; C++'s pointer cast to a smaller integer refused
%% ccl_lowering_version(269).   % 269 (1.6.106): C++'s warnings as clang++'s, a literal's conversion, a bit-field's truncation, the notes of a passed argument's parameter and of a member's array; an enum with no written type and no negative value an unsigned int (ccl_enum_unsigned/1), its bit-fields read with no sign and in C promoted to an unsigned int; a pseudo-destructor call void; a default member initializer's store at the member's line
%% ccl_lowering_version(268).   % 268 (1.6.105): C's warnings as clang's -- a pointer's qualifiers and sign, a pointer compared with an integer, a shift, a constant's overflow and conversion, an index out of the bound, a body's end, a value thrown away -- noted by the lowering and the check, so a kept IR would build with no word (ir_warn/1, ir_warn_order/2, ck_return_type_warn/3); 267 (1.6.104): C's excess items of an initializer a warning, dropped (ir_init_excess/1, ir_excess_warn/1, ir_init_list/3), a string the bound's characters (ir_string_cut/3); C++'s virtual call and member address of a function marked unavailable refused (cpp_unavailable_use/1, cpp_unavailable_address/1)
%% ccl_lowering_version(266).   % 266 (1.6.103): a weak alias's ambiguous name as a value in its site's words (ir_weak_amb_value/1), the init_priority's constructors (ir_item/1, cpp_ginit_put/4), a dead loop that a goto enters and whose body breaks or continues (the check's ck_loop_depth/3)
%% ccl_lowering_version(265).   % 265 (1.6.102): a class defined by a namespace's and a class's qualified name and through an inline namespace (cpp_qual_defs/2), a nested class's faults in a namespace (cpp_qd_faults/3), a nested union declared only, a member of a complete nested class's type (cpp_nested_complete/2), the access of a scoped static's value and of an enumerator in clang++'s words (cpp_check_access/4), a class template's nested class's members defined out of class (cpp_mdef_nested_path/1), an alias that the program's own header declares (ir_hdr_item/7, ir_hdr_alias/2)
%% ccl_lowering_version(264).   % 264 (1.6.101): a class defined by its qualified name in its namespace (cpp_qual_defs/2) and a nested class defined out of its class in it (cpp_qd_nested/2), a nested struct declared only a type of its holder (cpp_nested_name/3), a namespace's class defined after a member incomplete there (cpp_ns_def/2), clang's CPU builtins a bool (ir_call/4)
%% ccl_lowering_version(263).   % 263 (1.6.100): a raw literal operator's call over the literal's spelling (cpp_udl_raw/4), a C++ global array's run-time items assigned at their lines (cpp_item_line/3), an item's checks at its line (cpp_item_at/2), a scalar's braced item asked for narrowing (cpp_narrow_item/2), a namespace's class declared only (cpp_ns_fwd/1), a member's bound that calls a function declared with no constexpr
%% ccl_lowering_version(262).   % 262 (1.6.98): a C++ class template instance's member specifiers (cpp_member_specs_check/4), a qualified elaborated name's key kept, `struct n::S' (cpp_type/2), a place call over a conditional plain (ck_plain_value/3), a class's value for a scalar global (cpp_dyn_init_fits/2), a literal operator template called by name, a member of its own record's type through a typedef (cpp_self_alias_of/3), a reference member's empty initializer (cpp_ref_empty_words/5), a coroutine's declarator line
%% ccl_lowering_version(261).   % 261 (1.6.97): an integer narrower than a pointer widened by its sign before it is one (ir_convert/6); the check's loops that a goto enters, a handle's (T)-1, munmap and shmdt, C++'s integer for a pointer; a bit-field's braced narrowing
%% ccl_lowering_version(260).   % 260 (1.6.96): GNU's __float128, LLVM's fp128 (ir_base/2), and its `Q' literal (quad/1); clang's CPU builtins (ir_cpu_supports/3); a __builtin_ name that clang does not know, its words (unknown_builtin/1)
%% ccl_lowering_version(259).   % 259 (1.6.95): a C++ member of its own record's type (cpp_self_members/1), C++'s array of no constant bound at file scope (ck_decl_fault/3)
%% ccl_lowering_version(258).   % 258 (1.6.94): a compound literal's address at file scope, an internal global of its own (ir_complit_global/3)
%% ccl_lowering_version(257).   % 257 (1.6.92): a reference member's list or cast (cpp_ref_member_lists/3), a record defined in a declaration asked for its members (cpp_decl_record_members/2), an unknown member type at its line (cpp_unknown_member_line/3), a bit count that folds in a bound (ck_runtime_term/2)
%% ccl_lowering_version(256).   % 256 (1.6.91): a coroutine's promise asked in clang++'s order (cpp_coro_members_check/2), a global array of records' items with their braces elided (cpp_dyn_elements/4), a const floating object's name in a global's initializer (ir_fp_value/2), an alignment builtin's class operand as written
%% ccl_lowering_version(255).   % 255 (1.6.90): an array of no constant bound where C takes none (ck_vla_kind/3, ck_vla_bound/2), C++'s member of an incomplete class and an abstract one at its line (cpp_incomplete_members_check/2, cpp_member_line/4), a VLA's initializer in clang's words
%% ccl_lowering_version(254).   % 254 (1.6.89): the bit counts over their parameter's type and folded (ccl_bit_fold/4), a generic count's operands and a record operand's words (ir_bitg_operands/3, ir_operand_aka/4), C++17's parenthesized aggregate refused, a reference member bound to a temporary refused, an elaborated name with a scope keyed
%% ccl_lowering_version(253).   % 253 (1.6.88): GCC's nand builtins, a weak alias, a raw literal operator's and a literal operator template's calls, an override over a template-id's base
%% ccl_lowering_version(252).   % 252 (1.6.86): an array of void and a block's array of no size (ck_void_fault_item/3, ck_decl_fault/3), an integer for a pointer before the safe part (ck_int_valued/1), a string literal by its array's type (ir_str_arr_text/2), a bit-field's address in clang's words
%% ccl_lowering_version(251).   % 251 (1.6.85): a local declared again with another type in clang's words (ck_redef_kind/4), an undeclared name's value refused before the safe part (ck_plain_value/3), a literal that no operator takes (cpp_udl_check/2)
%% ccl_lowering_version(250).   % 250 (1.6.84): GCC's __sync builtins (ccl_sync_builtin/3), clang's __builtin_assume, a namespace's constant folded by its key, an undeclared call's words with clang's flag (ccl_implicit_tail/1), GCC's poison
%% ccl_lowering_version(249).   % 249 (1.6.83): a transparent union's member passed as the union; the C library's places, own storage and closers in the check (ck_library_place/3, ck_library_static/1, ck_lib_closer/1); a const object's non-const member by a typedef's name, through a const member and in a function template's instance
%% ccl_lowering_version(248).   % 248 (1.6.82): GCC's #pragma pack's layout (ccl_member_align/4, a bitfield's test against its type's size), C++'s -fsyntax-only through the lowering
%% ccl_lowering_version(247).   % 247 (1.6.81): clang's builtins of hints, sizes, bits, overflow, carries, floating classes, quiet comparisons, alignment and elementwise math, and their count's and operands' words (ccl_builtin_count/4)
%% ccl_lowering_version(246).   % 246 (1.6.80): a static table of the differences of labels' addresses (ir_gconst/3), a member operator's parameter for nullptr
%% ccl_lowering_version(245).   % 245 (1.6.79): GNU's case range lowered, its overlaps refused in clang's words (ir_case_ranges/2); a label's address and a computed goto (ir_addr_labels/1)
%% ccl_lowering_version(244).   % 244 (1.6.78): a member's auto result deduced twice, a parameter of an abstract class type, functions that differ in their result alone refused in clang++'s words; the reader's while and for of a condition's declaration test it in each pass. 243 (1.6.77): a case or a default with no switch, a switch's second default, a label twice, a block's extern with an initializer, a register variable's address, an array of functions, a function that returns an array (ck_form_errors/4, ck_decl_fault/3), a case value of no constant (ir_case_nonconst/3), C's words of an integer for a pointer (ir_int_conv_hint/5), C++'s specifiers of a class's members and bases (cpp_member_specs_check/4). 242 (1.6.76): a statement's faults refused in clang's words -- the address of an rvalue, a return against its function's result, a case value twice (ir_case_dups/2), a jump with no target and a name declared twice (ck_form_errors/4), an undeclared label, an array of a negative size (ck_neg_arrays/1), a member that its object's type does not have (ir_member_words/3), an array assigned (ir_arr_target/2); C++'s const this, abstract class, delete of no pointer, bool step and auto deduced twice. 241 (1.6.75): a narrowing conversion in a braced list refused in clang++'s words (cpp_narrow_check/2), a braced list assigned to a scalar, a scalar's braced new
%% ccl_lowering_version(240).   % 240 (1.6.74): a file-scope declaration and a do's condition walked at their lines, an array's items assigned in the unit's initialization function, a call of an object that is no function and a global's undeclared name in clang's words, a null pointer for no pointer and in arithmetic, a pointer for an array's element, a global and a default member initializer, a namespace's second definition
%% ccl_lowering_version(239).   % 239 (1.6.73): a function of another type for a pointer to a function is refused with clang++'s detail (cpp_fntype_detail/7), a member's argument of a function for a pointer parameter has its words, an auto with no initializer, in its own initializer, over a list of two element types and as a non-static member are clang++'s words (cpp_auto_var_fault/4, cpp_auto_member_check/3), a library function's call at C23 keeps its words (ir_call/4), and an allocator that nothing declares is no new memory to the check (ck_allocator/1), which a kept IR would serve; 238 (1.6.72): a program header's items are those that the run kept (cpp_run_units/2), a call's overloads those that it saw (cpp_seen_cands/3), a hidden friend joins its name's set (cpp_note_friend_fns/1), a joined set's exact ties are ambiguous (cpp_joined_tie/3), a namespace's object's and a member object's void call has clang++'s words, an elaborated name is its class's (cpp_elab_named/2), a global of a class with no constructor and a plain record given a run-time value are initialized before main (cpp_global_object/5, cpp_dyn_record_type/1), a plain struct's member of class type is called through its operator(), and a local class's decltype member is resolved in its block (cpp_local_decltypes/2), which a kept IR would serve; 237 (1.6.71): a program class's member instance is walked evaluated (cpp_evaluated/1), an assignment's and a comma's operand is asked by C++'s operators over a pointer, a void value for a file's object's operator() and an elaborated class's name are clang++'s words, a template's dependent call that neither lookup finds is refused (cpp_dep_unfound/2), and a using-declaration joins its scope's overloads (cpp_ns_rewrite_items/4), which a kept IR would serve; 236 (1.6.70): a lambda that captures `this' where there is none is refused in an unevaluated operand too, C++20's `sizeof([this] { ... })' (cpp_lambda_this_held/3), which a kept IR of its build would serve; 235 (1.6.69): C++'s operators over a pointer ask a call's, a conditional's, an operator's and a namespace's operand, and the steps and compound assignments of a pointer to void or to a function (cpp_sure_operand/1, cpp_ptr_step/1); a lambda that captures `this' where there is none is refused, nested or in a static member function (cpp_lambda_this_held/3, cpp_closure_outer/4); a typedef of a decltype has its (aka ...) (ir_desugar/2); 234 (1.6.68): a lazy class's member of a header's class loads that class, so libc++'s std::runtime_error holds its __imp_ (cpp_load_member_classes/1); C++'s built-in operators over a pointer refused in clang++'s words (cpp_ptr_operands/3); a surrogate call; NULL as __null; an alias of an instance as the instance; 233 (1.6.67): a C++ block's typedef and alias are the unit's typedefs under names of their own, an inner block's typedef of a name hides the outer one, a pointer for a floating place, an aggregate's item for its member's type and a local object's call that no operator() takes are refused, and a typedef of an incomplete type or of void is its name in the words, which a kept IR would serve otherwise (cpp_blktd_named/3, cpp_td_subst/3, cpp_int_ptr_words/4, cpp_item_int_ptr/2, cpp_local_object_call/2, ir_incomplete_type/2); 232 (1.6.66): C++'s casts of a class's value named as written, a cast to a base that constructs nothing its sub-object, a function's pointer by its noexcept and a void pointer, a template's pointer parameter, an inherited default constructor; 231 (1.6.65): the desugaring asks a class by its qualified name or its template-id (cpp_object_resolved/2), a member's and a constructor's default argument (cpp_members_defaults_check/1), a default member initializer at its line (cpp_dmi_at/4), a braced list for a parameter and its elided braces (cpp_agg_elide_take/5), an inherited constructor that a part deletes (cpp_inherited_gone/4), and gives a construction that no constructor takes clang++'s words, which a kept IR would serve otherwise; 230 (1.6.64): C++ refuses a void pointer for another pointer and a pointer that drops a qualifier in the program's own C++ (cpp_strict_misfit/3), a member function's argument that its parameter does not take by its type (cpp_member_type_misfit/5), takes a qualification conversion at a nested level (cpp_qual_conv/2), and refuses an object's name where only a type can stand and a block's alias of a name that names no type (cpp_names_no_type/1, cpp_stmts/3), and takes a member template where an argument misfits each plain member (cpp_viable_mcands/6), which a kept IR would serve otherwise; 229 (1.6.63): the desugaring refuses a type name that nothing declares wherever the program writes a type (cpp_type_unknown/2), and a member defined out of its class takes its result, its parameters and its body in the class's names (cpp_in_class/2 in cpp_item/2's out-of-class clauses); 228 (1.6.62): the desugaring asks a parenthesized `T()', a braced list's reference members, a union's and a virtual base's default constructor, and a braced new of a class with an initializer-list constructor takes the list (cpp_paren_value_fault/2, cpp_agg_ref_fault/3, cpp_union_default_gone/1, cpp_new_expr/5); 227 (1.6.61): two of the program's overloads whose arithmetic conversions of an argument are of one rank are ambiguous (cpp_rank_ambiguous/4), an object, a parameter, a result, sizeof and new of an incomplete type have clang's words in C and in C++, and C++'s site and cast words name a typedef with its (aka ...); 226 (1.6.60): C++'s plain type name that nothing declares is clang++'s `unknown type name' (ir_base/2), a member's reference words have the call's line, and a class of another tag for a class with no constructor of it is no fit (cpp_class_for_plain_class/2); 225 (1.6.59): -fsyntax-only asks not an alias's target or GCC's error attribute's call, code generation's (ir_codegen_off/0), and C++'s value of no conversion has clang++'s words of its site (ir_no_conversion/2) -- a kept IR of a program that 1.6.59 lowers otherwise is served no more; 224 (1.6.58): GCC's alias's function type is the signature's types alone, and its target one that the unit defines, else clang's words (ir_alias_def/4, ir_alias_targets_defined/1); in C++ a target that is the Itanium name of the program's function, object or static is that one's name -- a kept IR of a program that 1.6.58 lowers otherwise is served no more; 223 (1.6.57): a _BitInt past 32 bits crosses a call on x86-64 as clang passes it (ir_bitint_abi/2: one i64, two i64, an i128 or byval memory past 128 bits, the va_arg of one in its pieces), and a static member function with an ellipsis named as a value is its own body with no `this' -- a kept IR of a program that 1.6.57 lowers otherwise is served no more; 222 (1.6.56): an array's prvalue, a compound literal of the array, is bound by a reference as its storage (ir_ref_of/2), and the desugaring asks a class's, a closure's and a template's references, the defaults' and the twins' ambiguities, a call's result whose destructor is not there, and an aggregate whose member constructs -- a kept IR of a program that 1.6.56 refuses or builds otherwise is served no more
%% ccl_lowering_version(221).   % 221 (1.6.55): an object whose default constructor or destructor is not there, a user-provided constructor's parts, a deleted function named alone and a base named by its template's name -- a kept IR of a program now refused, or of one whose base was refused, would be served otherwise (cpp_default_fault/2, cpp_dtor_fault/2, cpp_ctor_parts_check/4, cpp_injected_base_inits/3); 220 (1.6.54): `__builtin_alloca' is LLVM's alloca, a borrow of the frame to the check, and the complex functions are the library's builtins, which a kept IR would serve otherwise (ir_call/4, ck_borrows_from/3); 219 (1.6.53): C++: a candidate that an argument misfits is no candidate where another takes the call, an ellipsis among them, which a kept IR would serve still (cpp_viable_cands/3, cpp_viable_mcands/6); 218 (1.6.52): C++: of the program's own overloads that take the arguments exactly the best by [over.ics.rank]/3.2 is taken, and a call that none is best for is refused, which a kept IR would serve still (cpp_exact_ranked/4, cpp_member_exact_ranked/6); 217 (1.6.51): C++: a member function's rvalue for a non-const lvalue reference, and an lvalue of another type or of more qualifiers for an lvalue reference, are refused, which a kept IR would serve still (cpp_member_lref_check/4, cpp_lvalue_lref_pair/2); 216 (1.6.50): C++: a const object of a class that is not const-default-constructible, with no initializer, is refused, which a kept IR would serve still (cpp_const_class_default/3); 215 (1.6.49): C++: an rvalue for a non-const lvalue reference parameter misfits, which a kept IR of such a call would serve still (cpp_rvalue_lref_pair/2); 214 (1.6.47): clang's library builtins in C, the library's functions and LLVM's math intrinsics, and in C++ their declarations and their counts (ccl_lib_builtin/3); 213 (1.6.45): a C++ constexpr object of a class with no initializer is its constexpr default constructor's, where 1.6.43 refused it (cpp_const_default/4); 212 (1.6.44): a C++ call of a function that GCC's error attribute marks is refused in clang++'s words (cpp_error_attr_units/2, ir_error_attr_call/1); 211 (1.6.43): a C++ const object with no initializer is refused in clang++'s words (cpp_const_defaults/4, cpp_const_default/4); 210 (1.6.42): a verbose trap's argument is its const char * parameter's first, in clang 23's words (ir_trap_param/1), and the desugaring walks the program's own headers for a clash and a second definition (cpp_live_units/2); 209 (1.6.40): GCC's weak, alias and section are spelled -- `define weak', a weak global, `extern_weak', an alias's line, a section (ccl_gattr_of/2, ir_alias_def/4, ir_gattr_section/3); 208 (1.6.39): a branch of an `if' whose condition folds to the other one and that holds no label emits nothing (ir_dead_branch/3), a verbose trap's string through a constant object's name is its initializer's (ir_note_trap_init/3), and a namespace's overload set named as a value meets its target (cpp_ns_set_key/3); 207 (1.6.38): what the desugaring emits changes -- a qualified call beside a frame's function of its name is no local's (cpp_local_object/1, the C++ gate's stdabs.cpp and fmtchrono.cpp, which 1.6.34 broke); a C++ function or member with an ellipsis beside a plain twin of one key is an overload of its own, `.z' after its key (cpp_fn_name_va/5, cpp_mark_va_twins/2), a pointer's target takes it by its ellipsis, a prototype of the program's own names its definition by the key (cpp_fn_own_def_of/2), and several static members of one name named with their class wait for their target (cpp_static_set/2); 206 (1.6.37): a block's declaration of a type name that nothing declares is clang's `use of undeclared identifier', a for's own declaration among them (ir_ut_types/6); and the check's verdict changes -- a compound literal that a pointer borrows is a key of its block, which the block's end ends (ck_complit_key/4); 205 (1.6.36): a type name that nothing declares is refused at its declaration's line in clang's words (ir_unknown_types/1), a pointer to one and a struct's member of one among them, which were built; 204 (1.6.35): the check's verdict changes -- new memory that one copy of an outer scope holds goes to it at its pointer's scope's end (ck_hand_out/4), a freed pointer's address handed to asprintf, vasprintf or posix_memalign is anchored and a held one's is a leak (ck_out_writer/2), a condition anchors the addresses it hands to a call (ck_cond_expr/3), a record that carries a pointer is a static result (ck_static_result_type/1), and a local record copied from static storage holds static pointers (ck_note_static_copy/3); 203 (1.6.34): a qualified call of a global function beside a local of its name calls the function (cpp_global_callee/2, global_fn/1 in ir_call/4 and ir_expr_/4), a local pointer to a function of a name the program declares is called through (cpp_local_fn_pointer/1); and the check's verdict changes -- a free on one path gives maybe_freed at the join, realloc's old block is realloced until its result's null test (ck_realloc_loose/3, ck_realloc_refine/4), the null test of an assignment tests its left operand (ck_set_null/3), and a loop's condition is evaluated again after each pass (ck_loop_cond_again/3); 202 (1.6.33): the check's verdict changes -- a borrow of an object whose name a block declares again is the outer object's while the block runs (ck_sh_borrows/4, ck_shadowed_keys/3), where the block's end dangled it; and the desugaring calls an enclosing class's base's static member function from a closure (cpp_static_held/3), and reads a bracketed attribute's error and unavailable in their own scope (the reader 218); 201 (1.6.32): the check's verdict changes -- a plain pointer that free, fclose or a deallocator consumed is freed, a state of no owner whose read, second free and write through it are `use after free' (ck_free_loose/3, ck_read/2); and 1.6.28's misfits ask no null pointer constant and no unknown type, its const places a library's body and no dereferenced call, its static bodies a library's body too (1.6.28's broken copies); 200 (1.6.31): the check's verdict changes -- a compound literal of a block is a borrow of the block's object, its address and an array's value (ck_borrows_from/3), and a pointer read out of a plain slot of the program's global object is static storage (ck_global_slot/1); C++ takes no compound literal's address, in clang++'s words (cpp_complit_addr_words/2), a captureless generic lambda converts out and the desugaring's own call of an allocation function is no misfit (cpp_converts_out/1, cpp_no_overload_fits/2); 199 (1.6.30): a void value cast to a decltype type of a name names the type as written (cpp_decltype_void_cast/3), and a C block's enumerator its block's (the reader 216); 198 (1.6.29): a lambda that captured no this names no member of its class (cpp_closure_uncaptured/2), an enumeration given a pointer and a scalar member's initializer in clang++'s words (cpp_assign_int_ptr/3), a const member function's write of a member of a base that is not the primary one (cpp_member_kept/3), a builtin named as an auto's initializer, and a call of a function that GCC's error attribute marks (ir_error_attr_call/1); 197 (1.6.28): a C++ call whose argument fits no candidate by its type in the overloads' words (cpp_type_misfit_pair/2), a pointer to another type and a floating value for a pointer at the three sites (cpp_pointees_misfit/2), the operand pairs of a built-in operator that no guess of the reader's makes (ir_cpp_operands_bad/3), a const place that a call gives (cpp_assignable_named/2), and the kinds through the program's own header and a namespace (cpp_kind_seed/3, cpp_kind_walk_ns/4), a static member function's body (cpp_static_body_now/1), and five guards of a name that nothing declares out (cpp_declared_nowhere/2); 196 (1.6.27): a C++ name that nothing declares in clang++'s words (ir_undeclared/1, cpp_declared_nowhere/2, cpp_undeclared_args/1), sizeof of one, a void value through a pointer to a function and through printf's ellipsis with its format's type (ir_format_expected/2), a qualified call beside a local of its name (cpp_qualified_name/2, ir_callable_type/1), and a set with a member template (cpp_mt_quals/2); 195 (1.6.26): C's sites of a value of no conversion in clang's words (ir_site/3, ir_site_from_type/3), C++'s casts of a floating value and a pointer (cpp_fp_ptr_cast_check/3), a qualified call's count (cpp_count_words/5), a member named with its class (cpp_member_misfit/5), a closure's object for a qualified member call, and an unavailable member or overload (ir_unavailable_call/1); 194 (1.6.25): a flexible array member's initializer (ir_flex_count/2), a jump past a cleanup's, a destructor's or a C++ initialization refused in clang's words (ck_jump_bypass/3), and C++'s return of an integer and a pointer (cpp_return_int_ptr/1); 193 (1.6.24): a NaN converted to an integer type is 0 (ir_fp_cast/3), a typedef's type has clang's (aka ...) in clang's words (ir_type_aka/2), and C++ refuses a const member function's writes, an integer and a pointer for each other, a second definition and another kind of symbol at file scope; 192 (1.6.23): C's pointers of incompatible types refused (ir_ptr_clash/4), a floating constant converted to an integer type saturates (ccl_w_sat_float/4), C++'s const places refused (cpp_const_assign/2), the program's __builtin_unreachable() kept as LLVM's terminator, and an integer type spelled as clang spells it; 191 (1.6.22): in C a const-qualified place and an operator's value are no modifiable lvalue (ir_c_assignable/1, ir_c_const_place/2), `->' over no pointer in clang's words (ir_arrow_operand/1); 190 (1.6.21): the -g IR of a static local is the embedded LLVM's -- from LLVM 23 its function's retainedNodes, before it the compile unit's globals (ir_dbg_locals_form/1, ir_dbg_retain/3): LLVM 23 stripped a module's whole debug information over the old form; 189 (1.6.20): the check's verdict changes -- a plain pointer declared null is a key of its frame, none, so a label's join no longer takes it for a skipped declaration, a static local's kept as it was (ck_decls/3); a volatile local is no key changed across a setjmp (ck_volatile_local/1); 188 (1.6.19): the check's verdict changes -- a loop's body is walked again while a pass changes what the next one finds (ck_loop_passes/8, ck_do_passes/8), a loop that does not settle in eight passes is refused by name (ck_loop_more/2), each pass starts with the labels noted at the loop's start (ck_loop_at/1), a continue's state joins its pass's end, a setjmp that a later pass reaches again replaces its note (ck_sj_at/3); 187 (1.6.18): the check's verdict changes -- a loop's condition refines its body and the path after it (ck_refine_cond/4), a do's body runs once at least and a do-while(0) once (ck_do_loop/5), an owner that a loop's body leaves null is kept (ck_frames_kept/3), a loose pointer found null is no owner (ck_set_null/3), its copy is null (ck_plain_copy/3) and its address anchors it (ck_anchor_local/3), a join takes an own field from the side whose owner is not null (ck_null_base/2); 186 (1.6.17): the check's verdict changes -- a function whose body returns never ends its caller's path (ck_noreturn_fns/1; the lowering ends no block after its call, as clang's does not), a throw ends its path, a function declared not to return that returns is refused in clang's words (ck_noreturn_no_return/2), and a longjmp is followed (ck_jump_call/3, ck_longjmp_fns/1, ck_sj_write/1); 185 (1.6.16): the check's verdict changes -- it walks the functions of a namespace and of an `extern "C"' block, a namespace's class's members among them (ck_item_container/2), and the three passes before the walk know them (ck_unit_item/2: the static results, the writes of the static own arrays, the flows), where the units' top level alone was walked and `namespace ns { void f(int x) { int *p = new int(x); } }' was compiled with its leak; 184 (1.6.15): a call of a function that does not return ends its block, `unreachable', as clang's; and the check's verdict changes -- such a call, a trap that does not go on or `__builtin_unreachable()' ends its path (ck_noreturn_call/1), and a loop whose condition is left out or an integer constant other than zero ends by its breaks alone (ck_loop_ends/2), where new memory still live there was `plain pointer not consumed'; 183 (1.6.14): a void value where a value is taken is refused at its line in clang's words, C's by the place and C++'s by the object (ir_void_check/3 and its kin), where `sext void none' reached LLVM's parser, and a C++ cast of one by its target's kind (ir_void_cast_kind/4); a C cast takes a scalar type and a scalar operand, but GNU's record of the operand's own type and union of a member's (ir_c_cast_check/3), where `(_Bool)s' and `(int)u' built; a landing pad leaves its call's statement at its own line and column (ir_line_state/1), where the cleanups' lines stood after it; a switch, a subscript and an indirection take C's operands (ir_switch_operand/2, ir_subscript/10, ir_pointer_operand/2) -- `2[a]' is lowered, where it was refused by name; a C call's value is no lvalue (ccl_c_no_lvalue/1), so a member of one is read from its value; a C conditional of one void arm is void, GNU's; a C++ conditional with a throw arm has the other arm's type and value; a block's function and `extern' object are in scope (ir_local_extern/2); C's `sizeof' of a function is GNU's 1 (ccl_sizeof_value/2); a class copy-initialized from a void value is `no viable conversion' (cpp_copy_init_void/4), a class's parameter alike, a class assigned one `no viable overloaded', a local plain struct by its source name (ck_cpp_local_name/2); decltype of a conditional with a throw arm is the other arm's, its value category kept (cpp_decltype_of/2); 182 (1.6.13): in C++ a comma over a place, an assignment and a prefix ++ or -- are places -- a reference bound to one binds the place, where it took a temporary of the value, and `(g(), b) = 5', `(a = 1) = 2', `++(++a)' and `(a += 2) = 21' are lowered, where each was refused by name (ir_lval_/4, ir_effect_lvalue/1); the desugaring takes them for lvalues (cpp_lvalue/1), so a copy constructor, an overload and a forwarding reference see an lvalue; 181 (1.6.10): the traps are lowered, where each was `undeclared' -- `__builtin_trap()' and `__builtin_verbose_trap(category, message)' are LLVM's `llvm.trap' and `unreachable', `__builtin_debugtrap()' `llvm.debugtrap', and under -g a verbose trap's place is in its artificial function `__clang_trap_msg$CATEGORY$MESSAGE' (ir_trap_call/2); a trap's call of another count, an argument of the verbose trap that is no constant string or holds a `$', and a trap taken as a value are refused in clang's words; 180 (1.6.8): GCC's constructor and destructor are the unit's @llvm.global_ctors and @llvm.global_dtors, C++'s initialization of the unit's globals after the constructors, and on a Mac a destructor registered with __cxa_atexit (ir_inits_emit/0); a cleanup's call is its object's defer (ccl_cleanup_decl/2); 179 (1.6.7): an `extern' object with an initializer at file scope is its definition (ir_globals/2), where it was no global; 178 (1.6.6): a free operator is taken only where its parameters take the operands, a binary one too (cpp_operands_misfit/2): `M{} * 2.0' beside `W operator*(W, W)' is the built-in operator over M's conversion, where the free one was called; a C-style cast to an lvalue reference is an lvalue (cpp_lvalue/1); 177 (1.6.5): an instance's object at file scope with no storage word is `linkonce_odr global' (ccl_inst_linkonce/2), and the check's verdict changes in C++ -- an own parameter's store is the owner's, no borrow's flow (ck_flow_value/3), so a call that hands an own local to a function that stores its own parameter is taken, where it was `borrow_stored'; 176 (1.6.2): a type that holds a typeof of an expression is resolved at each ask, never kept by its term (ir_scoped_type/1), and a C block's typedef is its block's (ccl_block_typedefs/1); ccllib's folds read each operand once; 175 (1.6.1): the operands that C's operators take are asked, and refused in clang's words (ir_binary_operands/7 in C, ir_unary_operand/3 in C and C++): a shift, a multiplication, a remainder or a bit operation over a pointer, a pointer and a floating value, two pointers added, an integer less a pointer, two pointers to incompatible types subtracted, a record where C takes a scalar, unary `-', `+' and `~' over a pointer; unary `+' gives the promoted operand; C++'s `+x' is its class's operator's call or its conversion's value, and `+p' a cast to the pointer's type (cpp_expr/3), where the form gave the operand; 174 (1.1.2): a name that nothing declares is refused in C in clang's words, a call's and a value's (ir_undeclared/1, dr_call_text/2); 173 (0.310): the safe part walks a braced list of an array's elements as the lowering takes it, by one elision (ccl_arr_elide/3), where a table whose rows have no braces of their own was refused, `no owner behind'; a file-scope declaration's refusal stands at its own line after a function's definition ('$ir_fn' file); 172 (0.309): new memory thrown away is refused -- an allocator's, C++'s new, an own result's, by an expression statement, a cast to void, a comma, a conditional or a for's clause (dropped_memory, ck_dropped_memory/2) --, where it built and leaked; 171 (0.307): the own arrays of static storage are own arrays to the check -- an element given to an owner with no move, a borrow that a store or a call that may store ends, an untied result that borrows one, each refused by name -- and the store's and the drain's free is the C library's, declared where the program declares none (ir_free_known/0); a local array of another type under an own array's name is no own array, and writes none; a C++ namespace's own array is one by its qualified name; 170 (0.303): the check keys a place through a local pointer or a local reference as the place it names (ck_resolved_key/3), `(*p).f' as `p->f' and `&*p' as p, so a borrow through a pointer to an owner, handed to a call that may replace the owner's own fields, is refused, and a call through such a pointer ends the borrows of them -- what the check refuses changes; 169 (0.302):an initializer that gives more than its object holds is refused in clang's words (ir_init_refuse/1) -- an array's element past its bound, a struct's member past its last, a union's second, a scalar's second value, a designator outside its array, a literal longer than its array -- and a literal that fills its array exactly has no terminator in C; a literal in braces is the literal (ir_char_array_lit/2), a designator any constant expression (ir_at_index/3), a scalar global's braced value its value; a call of another count than its prototype's (ir_arg_count/4) and an integer and a pointer converted as if by assignment (ir_int_ptr_check/4) are refused in C, so what the lowering emits and refuses changes; 168 (0.299): a pointer value that holds no memory the check follows -- a null, stateless or anchored plain local's, and its sum with an integer -- is no new memory to a plain local and a plain slot (ck_plain_value/3), and an own slot takes an anchored pointer's value as new memory still, so what the check accepts changes; 167 (0.298): an array of wide characters at file scope or static, made of a wide literal, is a constant of its units (ir_gconst/3), where it was refused, global_init; 166 (0.297): the check's verdict changes -- a row of a static array and an array member of a static object are static storage (ck_static_array_place/1), and a name that a block declares again hides the outer one's states (ck_shadow_outer/3); 165 (0.295): the check's verdict changes -- a view's instance is a borrow of what it sees (ck_view_type/1: its braces, its tied functions, its copies), a result tied to a parameter whose argument is static storage is a borrow of it (ck_tie_source/3), and a view handed beside its owner to a call that may replace it is refused (ck_alias_source/3); 164 (0.294): a conditional's arms decay where its value is taken (ir_expr_/4); a static local's debug variable is its function's subprogram's, in whatever block it stands (ir_dbg_static_local/3); and the check's verdict changes -- a function of the program whose every return is static storage answers no new memory (ck_static_results/1), and static storage is a borrow that nothing ends, so its free and its store into an owner are refused (ck_kind/3, ck_static_name/2); 163 (0.293): a named parameter's register is `%arg.<name>' (ir_params/5), and the check refuses a borrow handed to a call that may replace its owner (ck_args_alias/3); 162 (0.291): a raw-read header's definition that the preprocessed read of the header the program includes does not hold is taken from the preprocessed read of the header that holds it (ir_hdr_resolve/2): a macro file's header reached through another header's macro file; and a pointer where a record is needed -- an argument of a struct parameter, a struct's result -- is refused by name, `no conversion from 'char *' to 'struct A'' (ir_record_mismatch/2), where it went to LLVM's parser; 161 (0.290): the check's verdict changes -- a `continue' in a `switch' in a loop is checked, where it stopped the check (ck_exit_to_loop/2, ck_continue_to/3); a value read out of a plain slot is no new memory, so a plain local given one is no loose pointer and a store of one has its owner behind it (ck_loaded_value/1, ck_plain_read/1, ck_into_plain/6); a null test refines a loose pointer, null on that path (ck_set_null/3, ck_merge_state/3); 160 (0.288): a floating value where a pointer is needed, and a pointer where a floating value is, are refused by name at the line (`no conversion from 'double' to 'char *'': ir_convert/6), by a cast too, where `fptoui double ... to ptr' went to LLVM's parser; a struct with no tag is `struct <unnamed>' in such a message, where its term was printed; 159 (0.287): an assignment over an object that its scope drops, named by its name, drops the old value first -- the right side's value, the drop, the store (ir_autodropped/2 over the defers marked `'$autodrop'(V)'), and the check takes it where it refused `owner_overwritten' (ck_fill/7, ck_fill_drop/4); the check's verdict changes for an object with own fields that hides another of its name, which was refused at its declaration (ck_under_states/3, ck_innermost/3); 158 (0.286): a record where another type is needed is refused by name -- `a = b' over two structs of two types, an initializer, an argument and a `return' of another type, and a scalar where a record is needed, each `no conversion from ... to ...' at its line (ir_no_conversion/2, ir_record_mismatch/2), and a unary `-' or `~' over a record is `invalid argument type ... to unary expression' (ir_unary_operand/2), where each went to an integer conversion, to none or to an integer's instruction and LLVM's parser refused the text; 157 (0.285): brace elision into an array member whose elements are records or arrays -- a scalar given to such a member begins its first element, and the member takes the items that its elements need, each in turn (ir_init_items/4 and ir_gelide/4 over ccl_elide_elems/5; C17 6.7.9/20): `struct S { struct P a[2]; int n; } s = {0};' was refused by LLVM, and `struct U { int m[2][2]; int k; } u = {1, 2, 3, 4, 5};' was refused as a list of too many items; 156 (0.274): the check's verdict changes -- an element of an own buffer that carries no pointer is a plain value's slot, so `b->data[i] = q[i]' over a parameter q is taken, where it was `borrow_stored' (ck_expr/3's assignment by the place's type). 155 (0.272): the check's verdicts change in C++ -- the safety rules of 0.265 to 0.267 hold there too: `&a[i]' over a pointer is a borrow of what the pointer borrows, a call that may replace a struct's own fields ends the caller's borrows of them (a member function that is not const, an lvalue reference parameter), a result tied to a struct with own fields is a borrow of them, a null own field that such a call may fill is live after it, and an own field of a const object is not assigned (a const member function's, a reference to const's); 154 (0.267): the check's verdicts change -- a null own field that a call may fill is live after it (ck_null_filled/3), so `buf v = {0, NULL}; grow(&v);' with no free is refused, and in C++ an own field that a braced list leaves out is null (ck_unlisted_null/3), autodrop's rules hold, and a terminate handler ends its path (ck_catches/4): a stored IR of a program that the check now refuses must not be served; 153 (0.266): the check's verdicts change -- a call's result tied to a struct with own fields is a borrow of its first own field (ck_tied_own/4), which a call that may replace the fields ends, so `int *p = &m[3]; m[9] = 1; *p' over a dictionary is refused: a stored IR of a program that the check now refuses must not be served; 152 (0.265): the check's verdicts change -- `&a[i]' over a pointer is a borrow of what it points to, `&v.data[0]' and `return &p[1]' taken, and a call that may replace a struct's own fields ends the caller's borrows of them, `borrow_after_call' (ck_borrows_from/3, ck_replaced_args/5): a stored IR of a program that the check now refuses must not be served; 151 (0.262): autodrop -- the check takes an object's drop at its scope's exits ('$autodrop'), and refuses an object that its scope drops when it is dropped by hand, copied whole or has an owner taken out of it (dropped_by_hand, dropped_copied, dropped_field), and an array of objects that have a drop: what the check emits changes, so no IR stored before is served; 150 (0.258):a call of the program's function that is not constexpr is no constant (cpp_note_nce/4), only a constexpr aggregate is a value, a lambda's body reads its function's constants, the evaluator computes with `float' and `double' values, a deleted constructor of the program's class is asked in the library's body, and an instance the evaluator alone made and nothing names is no item (cpp_drop_evonly/3): what the desugaring emits changes; 149 (0.257): a C23 constexpr structure's member and a block's enumerator fold where the lowering asks a constant; the desugaring refuses a call of a deleted function and a static assertion that does not fold, and folds C++20's constant evaluation (try, unions, new and delete, virtual calls, dynamic_cast, std::vector, std::string): a program's IR that holds such a constant or such a call differs, so none stored is served; 148 (0.252): a base sub-object of a class the library ships is destroyed by its base-object destructor, D2, where the class has no virtual base -- D1, which a Mach-O library keeps apart and makes a trap for an abstract class, killed libc++'s __assoc_sub_state and the pmr resources on the Mac -- and a member's auto result is deduced unevaluated, no temporary of its return registered in the caller's statement (optional::transform destroyed two never constructed): a program's IR that destroys such a base or calls such a member differs, so none stored is served.
%% ccl_lowering_version(147).   % 147 (0.250): a static constant holds its type's value -- a library class's static of 32 bits or fewer kept the raw fold of its initializer, libc++'s __independent_bits_engine::_Rp over a 32-bit engine 2^32 where C++ has 0 -- and a struct that a declaration alone names is defined (macOS's fpos<mbstate_t> by value): a program's IR that names such a static or such a struct differs, so none stored is served.; 146 (0.248): a temporary that holds a struct and its pieces is as long as the longer, as clang's -- AAPCS64's i64 of a composite of 8 bytes or fewer and [2 x i64] of one of 9 to 15 were loaded and stored past the end of a temporary the struct's size, undefined under -O1: an Arm program's IR with such a struct by value differs, so none stored is served.; 145 (0.247): a variadic call's function type is the callee's, its fixed parameters then `...', as clang's -- the arguments past them had been listed as fixed ones, which Apple's arm64 passes in registers where the callee reads them from the stack -- and on Darwin an asm label spelled `\01' first, as clang's, where it took LLVM's `_': every variadic call's IR differs, and a Mac's asm label's, so none stored is served.; 144 (0.244): the ABI as clang lowers it -- a narrow integer signext or zeroext on x86-64 and on Apple's arm64, a _Bool i1 at a call, an Arm result of eight bytes or fewer an integer of its size and an HFA result its struct, an x86-64 aggregate of eight bytes with no integer register left an integer, AAPCS64's zero-width bit-field on Linux: a program's IR differs, so none stored is served.; 143 (0.243): every decimal routine the compiler's own, __ccl_bid_* defined in the module, internal, with the routines it calls, where libgcc's __bid_* were declared: a decimal program's IR differs, so none stored is served.; 142 (0.242): under -g each expression its own line and column, as clang's: a name at itself, an operator at its operator, a call at its callee's first token, a member at its name, an index at its first token, an instruction of constants at its statement's anchor, a block's end at its brace, a for's init branch at the init: a stored IR's debug metadata differs, so none is served.; 141 (0.239): a header read under the configuration at its own #include (the feature-test macros as they stand there, __config's names at the first, NDEBUG for a local header): a program's declarations and macros differ, so neither a stored IR nor a stored read is served.; 140 (0.238): an allocator's block is fresh memory (allocate an owner's, deallocate a free), and an arithmetic value returned takes no block: the check refuses what it accepted, so a stored IR of such a program is not served; 139 (0.237): the defer rule -- an owner live where a call that may throw is made, outside every try, freed by a defer the unwinding runs, or the program refused (owner_across_throw); a stored IR of a program the rule refuses is not served; 138 (0.236): a program's type information named as clang++ names it -- a local class, a closure (`$_N', `Ul'), an unnamed class (`Ut'), a class's ABI tags (`B'), a template argument that is an address (`L_Z'), a function template's instance in its pattern's words (`Dp', `DT', `X'); two lambdas of one text two classes, a local class one per place and function, an unnamed plain local struct named, a lambda's result deduced as its call operator's body; 137 (0.235): the virtual bases against clang -- a held virtual base's tail padding, the empty bases in their order and every empty subobject in the way, an empty virtual base's place and slot, the tables inside a later virtual base at its member, the VTT's names and parts, a virtual base's table stored through its slot, a base-variant form's alignment, a virtual base's name in its namespace; 136 (0.234): an immediate function not emitted, the evaluator's unions by their active member, C++26's __builtin_is_within_lifetime, `if consteval''s compile-time branch an immediate context: what the desugaring and the lowering emit changes; 135 (0.233): a call in a library function's body takes the program's own functions of the name only by argument-dependent lookup, and a bare use in a nested namespace the innermost enclosing namespace's keyed name: a call may take another function; 134 (0.232): a call of a callee that does not throw a plain call marked nounwind, and a noexcept body the desugaring did not guard guarded by terminate; 133 (0.231): GNU's `asm goto' lowered as a callbr, its labels the call's indirect destinations, where it was refused by name; 132 (0.229): argument-dependent lookup asks a compound type's parts and a template template argument's namespace, so a call may take another function; 131 (0.227): libc++ 22 -- a program's function named once the header's functions of its name have joined the set, a union's copies asked of its members' own copies, a capture by reference of the entity's own type, a captured reference's item and a string literal bound to a reference to an array by their addresses, the saturating builtins lowered, a C function a header declares in C++'s words declared with its types resolved, a call qualified by a namespace that is not std taking that namespace's functions across the reads: what the desugaring and the lowering emit changes; 130 (0.225): `__builtin_expect' lowered, a NaN builtin's payload that is none folded in a global's initializer, sixteen bytes lock-free on a Mac, the macros of -fdebug-macro under DWARF 4 on a Mac, an `if''s comparison at its operator's column: what the lowering emits changes; 129 (0.221): a C prototype's `(void)' by the level's year, a cross-read class's own namespace keyed beside another read's function of its name, and a shipped function template's instance named by its parameters' declarations (TnDa); a library header's static assertions asked, a class template's instance asking its own once it is complete, and the program's failed one kept; the argument pass on a call through an object's operator() and on a qualified method's call; a template argument that names no parameter matched exactly; `T{}' and `T()' of a scalar typedef a value of T; argument-dependent lookup of a keyed name through the bases; a plain struct named as a base by a qualified name a class; a class's instance named by its scalar typedef arguments' types; `__is_signed' and `__is_unsigned' by the inference's test; what a function stores of a pointer parameter moved by an integer followed: what the desugaring and the lowering emit and what the check accepts change; 128 (0.221): a call through an object whose operator() nothing fits is a refusal, and a name of the program's namespace that a library header declares too is keyed apart and found by argument-dependent lookup: what the desugaring emits changes; 127 (0.219): an unqualified class name that two headers' reads declare in two namespaces is registered in its item's namespace's words, and the address of a pointer or array parameter is a borrow of the parameter's own storage: what the desugaring emits and what the check accepts change; 126 (0.218): a static data member defined out of its class takes its resolved type (a library class's is constructed before main and destroyed at exit), an inline one with no initializer is its class's definition, default-initialized, and a header read in the build's own process is registered from the AST its read wrote: what the desugaring emits changes; 125 (0.217): the safe part keeps what a local's storage holds under keys of its own, refuses a local's address where it outlives the function -- C's plain slots, a function of the program's or a free library function's store, a parameter's own storage --, follows a store through references, local pointers and iterators, keeps the borrow that dangles first, and takes the address of a local that holds a borrow as a borrow of the local: what the check accepts changes; 124 (0.216): the safe part follows the borrows a library object holds -- a vector of pointers, a view, a std::function, an iterator -- and refuses one that leaves or is stored where it outlives its local; a value of another class assigned through its own conversion operator: what the check accepts and what a unit emits change; 123 (0.215): GNU's inline assembly lowered as clang lowers it, `module asm' lines and calls of an inline asm: what a unit emits changes; 122 (0.213): under -g a definition a C header makes is described in its header's file, its blocks and variables with it; 121 (0.212): the definitions a C header makes are the unit's -- its functions and its objects, the program's own header's external ones always, a `static' one where the unit names it, C99's inline definition available_externally; 120 (0.208): a compound assignment and an increment of an `_Atomic' object that no one instruction does a compare-exchange loop, an x86 `long double's through libatomic's; an `_Atomic' object of a size that is no lock-free width loaded and stored through libatomic's routines, a C11 exchange and compare-exchange of any type through temporaries; an atomic pointer atomic, its addition one atomicrmw over an i64; an address constant of a global's initializer a symbol and a byte offset; a braced argument to a reference to an array of objects a temporary array of them; a parameter naming a given and a deduced template parameter deduced. 119 (0.207): a by-value parameter of a class with a destructor is the caller's object, a temporary of its statement built where the callee reads it and destroyed at the end of the full-expression, and on unwinding where it was built; the callee destroys no parameter; every temporary of a statement flagged where it is built, an expression's or a declaration's destroyed on unwinding while the statement runs (eh_cleanup, dropped by eh_drop at its end), and destroyed in the reverse of the order they were built; a conditional of two such temporaries passed as the one built; the check walks a by-value parameter's destructor as a defer at the callee's head. 118 (0.206): a `std::nullptr_t' value converts to a null of the target's kind, `ptr null', a null pointer to member, `false' and 0, and a conditional's arm of the type takes the other arm's type; its debug type `decltype(nullptr)'; a final class's `__is_final'; the traits of `std::nullptr_t', `__has_unique_object_representations', `__is_scoped_enum', `__is_implicit_lifetime' and `__is_aggregate' of a plain struct; a declaration's noexcept merged with its definition; the nearer base breaking a tie; an initializer_list's array of objects built in place and destroyed at the full-expression's end, an aggregate's prvalue in its place, a local initializer_list and `auto x = {a, b}'; a braced argument by value the parameter, one to a reference to an array of scalars a temporary array, `P (&&)[N]' deduced from a list; decltype of a member and inside a template-id's arguments, no object's alignment; a recursive class's implicit copy made once; a callee `std::move(f)'; a deduced result's first return typed unevaluated, its temporaries none of the caller's statement; a class prvalue converted through its conversion function a temporary of the statement; a member template with an explicit object parameter called with its arguments given; `auto x = {e}' an initializer_list; a function's name as a template argument settled, its address bound to a placeholder or pointer parameter; a floating atomic's `fadd' and `fsub', an `_Atomic' float's steps, an atomic class object moved as an integer, an atomic type of a power-of-two size aligned at it, an x86 `long double' atomic through libatomic; the byte swaps; a C library function's pointer result a borrow of its first argument. 117 (0.205):a coroutine's promise constructed once its state is allocated, none where `get_return_object_on_allocation_failure' answers a null state; alignof_expr(E) folded; an enum that GCC's `aligned' raised aligned as an alloca and a global; a lambda's noexcept on its call operator and on the pointer its invoker converts to; the noexcept operator's answers over member calls, temporaries, deduced templates' parameters and calls of objects; a static assertion among a class's members checked; an atomic object's alignment kept from its type, a typedef's taligned(E) among them, so that a lock-free width aligned to its size is LLVM's instruction and no libatomic call. 116 (0.203): a struct LLVM cannot lay as C does is LLVM's packed one, its members loaded and stored at their places' alignment; a natural struct's element at its LLVM alignment and padded to C's offset, an align forcer where its elements align below C's alignment; a union's aligned size; an aligned array's and a pointer's own alignment; a member of a volatile object volatile; SysV's unaligned field in memory; an enumeration's value argument typed; a global placement allocation function over a pointer to an object; a member template allocation function. 115 (0.202): a new-expression's block from its allocation function and a delete-expression's given back to its deallocation function -- the program's replacements of the global ones under their Itanium symbols (`_Znwm', `_ZdlPv' ...), a class's own static ones and its bases', the aligned forms past an alignment of 16, the nothrow form's null result skipping the initialization, the matching deallocation (a placement one for a placement new) where an initialization throws, a sized `delete[]''s cookie -- where they were malloc and free; a class with a virtual destructor deleted through its deleting destructor (the Itanium D0) in its table, a secondary table's through a thunk; no destructor on a null pointer; libc++'s __builtin_operator_new and __builtin_operator_delete and a written `::operator new' the global functions; 114 (0.201): a constructor's cleanups of the bases and members it has built, run only while an exception unwinds (eh_cleanup), and a function-try-block; an integer literal of the first type that holds its value, a switch at its promoted type; a conditional of two prvalues built in place arm by arm and a conditional of two reference results an lvalue; a cast of a glvalue to its class a temporary; an xvalue argument by value move-constructed; the program's plain local structs keyed apart, one defined with its declarators too, and C's block-scope tags of one name given names of their own (ir_block_tags/2); a new-expression's block freed, an array's built elements, a virtual base and a delegated object destroyed, and a static local's guard aborted, where an initialization throws; a static local scalar with a run-time initializer guarded; `int()' written the type's zero; libc++'s facilities read and compiled (<mdspan>, <future>, <regex>, <memory_resource>, <expected>, <stop_token>, <barrier>, <latch>, <semaphore>, <shared_mutex>, <flat_map>); 113 (0.200): the traits of a construction, a conversion and an assignment answered by the members that take the values (`is_constructible', `is_convertible', `is_assignable': deleted and implicit special members, references, one user-defined conversion), which choose the library's overloads and its SFINAE; a class value no converting constructor's non-class argument, a constructor template's substituted parameter taking its value by a standard conversion; 112 (0.199): a named local returned built in the caller's object (NRVO: `$nrvo.' locals at `%agg.result'); a value template argument of its parameter's type, which names the instance (`5ul' for a size_t), a function with a conditional noexcept its instance's mark (`nxif'), a noexcept body that throws and a function template's noexcept instance guarded by terminate; 111 (0.198): a noexcept function type's ellipsis mark read through its q(V, Qs) (ir_variadic/1); an empty data member no data and a class of them empty, an empty subobject inside a member in the way of another of its type (ccl_no_data_members/1, ccl_empty_subs/2: libc++'s views over a lambda laid out as clang++ lays them); 110 (0.197): an assignment's and a compound assignment's right operand evaluated first, then the place (C++17 [expr.ass]/1, clang's order in C too); a class prvalue handed to a by-value parameter that crosses by invisible reference constructed in place (a temporary, a copy, a call through the hidden pointer); a variably modified parameter's bounds evaluated on entry; 109 (0.196): a symbol past ASCII spelled quoted (@"caf\C3\A9"), a struct's and a type information's too; a local's, a parameter's and a label's register name past ASCII `.u' and its bytes in hex; a type's name string, __func__ and a contract's message a name's UTF-8 bytes; a u8 literal's char8_t type; 108 (0.195): the program's file-scope constants fold in an array's bound, a case label and a C23 block's `constexpr' its own; a `const' parameter or local shadows a constant of its name; an enumerator over another enum's its value; 107 (0.194): an asm label's symbol spelled for its name (a declaration's, its call's, its definition's, a global's), FLT_ROUNDS `llvm.get.rounding', C23's signaling NaNs, GCC's lock-free builtins and its generic atomic builtins (`__atomic_load' ...), brace elision into a struct or union member, a name `names' no longer the named caches' index (its type, its asm label); new IR for such programs; 106 (0.193): every C++ program in libc++'s exceptions configuration lowers its calls under the EH rules -- a call under a try or a scope with defers an invoke, its landing pad running the defers -- and guards its noexcept functions with a terminate handler: new IR for C++ programs; no C text moves; 105 (0.192): a closure's and a local class's name carry the unit's tag, an unnamed namespace's names are keyed by its path and its types' information is internal, a static constructed at compile time registers its destructor, an inline variable and a static data member initialized in its class are linkonce and initialized and registered once, under a guard, before the unit's ordered initializations (a header class's at its place among the header's variables), a namespace-scope const variable is internal, the program's header's variables are defined, a static data member of a class type with a constructor that the evaluator cannot construct is constructed before main, and a statement's temporary that a call returns through the hidden pointer is constructed in place: new IR for such programs; 104 (0.182): the injected class name as a template template argument names its template, a template-id qualified by a namespace never finds a member template of the class being walked, a class declares its members' names and a function its parameters': new IR for such programs (libc++ 22's vector and views); 103 (0.181): a pointer to member function keeps its cv- and ref-qualifiers -- the type information's names (`_ZTIM1AKFiiE' over `_ZTIKFiiE'), the mangled names of functions that take one, an instance's name over one, the overloaded member a target's qualifiers choose -- and a call through one checks the object's rights: new IR for such programs; a definition beside a declared overload of surely other parameters is named by its keys (`g.const_char_p'), and an overload set named by a global's initializer or by its address is chosen by the target: new names and calls; 102 (0.180): the type information of every other type, emitted as clang does -- an enum's, an array's, a function's, a pointer to member's, a vector's and a pointer to any type's (each was refused, `typeid_of'), a builtin's that libc++abi does not export (`_ZTIDB37_', a link error) -- std::nullptr_t's libc++abi's `_ZTIDn' (it was `void *''s), `throw nullptr' a std::nullptr_t and a std::nullptr_t caught null: new IR for such programs; 101 (0.179): a complex type's type information, `_ZTICd' (`__fundamental_type_info') and a pointer to one, emitted as clang does -- it was the real type's; <complex>'s literal operators where visible, else GNU's imaginary literal; a pointer global from an integer constant null or its address (`int *p = 0;' was `global ptr 0', `= NULL' refused) and an array's bound any constant expression in a global's constant, the ABI's leaves and the debug subrange; `3ll' a long long; the type information of a pointer to a class (`_ZTIP1A', it was refused) and a pointer caught, the pointer __cxa_begin_catch answers (it was loaded from where it points, `catch (int *p)' a crash): new IR for such programs; 100 (0.178): a nearly empty primary virtual base whose virtual bases lie outside it laid as its base-variant form, the class holding every one of them (`C : virtual I' over `I : virtual A'); a cached answer one answer, so no layout that skipped members is served (ccl_cached/4): new IR for such classes; 99 (0.177): the slots of a class's primary table in the Itanium ABI's order (clang's AddMethods) -- an override of a function of a base that is no primary, a virtual first base's among them, a slot of the class's own table; a destructor virtual by a base's at its place; the implicit destructor last -- and a defaulted virtual destructor a destructor of its own (a class whose one virtual function it was had no table); the implicit destructor of a class over a later base with one (std::tuple destroyed only its first element); a virtual base's vcall offsets in that order; no C text moves; 98 (0.176): a primary virtual base further in than the class's own bases -- one clang steals from the base that took it (`D : virtual X' over `X : virtual I', the first nearly empty one the walk met) or one no base takes (`D : virtual X' over `X : P, virtual I') -- the class's first base, a virtual one no base wrote, at the class's own address; a primary moved first looked up after the bases written after it; one construction table for the virtual bases at the object's own address; a sub-object's own construction table its final overriders, a thunk's offset from the object's own address 0; no C text moves; 97 (0.175): clang's choice of a primary virtual base -- the first nearly empty one of a depth-first walk that is no indirect primary, a direct base whose own virtual bases lie inside it (`XJ : virtual I, virtual J', `XJ2 : virtual K, virtual I', `C : virtual N' over `N : virtual V'); the vbase offsets in the walk's order after the primary's vcall offsets; the virtual first base built in its place among the held ones; a virtual base's own tables carrying its vcall offsets after its vbase offsets, a virtual base laid in a virtual base among them; a claimed virtual base with virtual bases of its own built by its base variant at its claimant's place, its part of the VTT there; no C text moves; 96 (0.174): a nearly empty virtual base the primary of a class with no non-virtual dynamic base (the Itanium ABI 2.4 II.1b) -- at the class's own address, sharing its table pointer, the class's table its slots first and the vcall offsets of its functions before the vbase offsets; a holder lays no member for a virtual base a base sub-object takes as its primary, which lies at that sub-object; a slot of such a base left to it where it lies apart a thunk to it; a vcall offset in every table that has one; the type information's bases in the order written; no C text moves; 95 (0.173): a later virtual base with virtual bases of its own held as its base-variant form, built and destroyed by its base-variant constructor and destructor with its part of the VTT, its own virtual bases built before it (the standard's order, a post-order of the bases); a virtual first base's own virtual bases reached through its table where a later virtual base or a path shares them; an empty virtual base reached through a path held at the object's own address, its place a cast through `void *'; a construction table of a virtual base with virtual bases of its own carrying their offsets; no C text moves; 94 (0.172): a class with a later virtual base -- `X : virtual A, virtual W', `Y : B, virtual A', a virtual first base beside a primary one, an empty one -- laid as the Itanium ABI lays it, the later one reached through its own vbase-offset slot, its type information flagged virtual; the VTT: every base-variant constructor and destructor takes its part (`$vtt') and stores its own construction tables from it, made for every base-variant sub-object at any depth, offset to top 0, with its secondary pointers (a sub-object that is no primary and holds virtual bases); a secondary or construction table typed by its sub-object's own slots; a member's address as a global's constant; no C text moves; 93 (0.171): a class over several virtual bases through its paths laid as the Itanium ABI lays it -- every path its `.nv' form, every virtual base at the end (`$vb', `$vb$2' ...), its tables one vbase offset a slot -- and the final overrider of a slot that a later base holds in every table; no C text moves; 92 (0.168): a C++ aggregate's class item converted to its scalar member's type -- a captureless lambda's item for a function-pointer member its invoker's constant address -- and a braced argument to a plain struct or union parameter a compound literal of it, where LLVM refused an inttoptr of the closure and the lowering a bare braced list; no C text moves; 91 (0.167): a C++ reference to an array binds a string literal's own global (ir_ref_to/3), where a temporary pointer to it was bound; no C text moves; 90 (0.166): C's `__PRETTY_FUNCTION__' is the signature clang spells (`int main(void)', ir_c_pretty/1), where it was the function's name; 89 (0.164): brace elision of a scalar item for an array member of scalars whatever the count (`struct W { int a[1]; } w = {7};' was `[1 x i32] 7'); the constants a library class's consteval constructor check makes of its statics (`basic_format_string's `__types_', now defined); 88 (0.163): every class over one virtual base laid out as the Itanium ABI lays it -- a holder's base its `.nv' form, its own virtual base last (`$vb'), the base-variant twins of every class with a `.nv' form, the diamond whose paths hold the virtual base further in; a holder's sub-object's table pointer stored through its base; an empty virtual base's table offset the complete object's own place; an object of a derived class assigned to a base's its base sub-object; the type information's diamond mask where a virtual base is reached twice; 87 (0.162): vector types -- LLVM's `<N x T>' (a bool vector's lanes `i1'), the operators lane by lane, a scalar operand splatted, a comparison a mask, a lane a place, a braced vector, a vector global, `__builtin_convertvector', `__builtin_shufflevector' and `__builtin_reduce_*', va_arg of a vector, and each crossing a call as clang has it on both machines, in a struct too; the comparison's two operands lowered by the one clause (ir_cmp_values/8, no output changed by that); 86 (0.161): a pointer to member function in ARM's form on arm64 (the virtual mark in adj, adj twice the adjustment), a pointer to a data member's null -1 (its conversions, tests, comparisons and every zero-initialization), every location of -g at its statement's column, a loop's step and branch back at the loop's line; 85 (0.160): an enumerator a literal of its value (a value no int holds was an `i32'), Apple's arm64 `va_arg' of an aggregate expanded as clang's and its va_list's ADDRESS taken, every static member function defined and called with no `this', `&C::f' of a static a pointer to function, every class over a virtual base a table of its own, a scalar static whose initializer does not fold a linkonce zero set before main, a decimal to and from a `_BitInt' past 128 bits through the runtime's limbs, and the 124 split predicates regrouped (no output changed by that); 84 (0.155): a bitfield past 60 bits stored and packed exactly -- the store's masks and a global's packed bits in the wide arithmetic, a constant past 59 bits spelled whole (a 64-bit field's mask `(1 << 64) - 1' was 0 and its store wrote nothing, a field of 61 to 63 bits cleared the field above it, a global's field at bit 61 or above lost its value, a global's value past 60 bits was refused); libc++'s string spells its 63-bit mask whole; 83 (0.154): a long double literal's text rounded once to the long double's own format (an x87's 64 bits, a quad's 113), in a function and in a global's fold; a long double constant's arithmetic exact and rounded once, its casts to an integer and to a narrower type from its exact value, and its conversion to a decimal type folded as gcc folds it; a cast to a double makes a double (`(double) 1 / 3' was an integer division, 0); an integer converted to a long double keeps its 64 bits; 82 (0.143): floating constants folded as clang folds them -- a negative zero keeps its sign (ir_double, ir_x87, ir_quad over ir_neg_zero/1: cocolog 1.10.28 keeps the sign of `-0.0'), a constant divided by a negative zero is the infinity of the other sign, the builtins' infinities and NaNs fold in a global's initializer (`NAN', `-NAN', `INFINITY', `HUGE_VAL'), an invalid operation (`0.0 / 0.0', `1e999 - 1e999') is the quiet NaN, a NaN keeps its sign through a negation (nan(S) in ir_fp_value/2), and no NaN reaches ir_double/2, whose first test would take it for a zero (cocolog's =:= holds for a NaN against any number); 81 (0.141): cpp_thunk_params/4 and cpp_param_types/2 written once each (two definitions of each were joined, the second answering on backtracking); 80 (0.139): under -g a destructor run at a scope's end has the line of the scope's closing brace; 79 (0.138): a goto into a block records the defers and the VLAs of each frame of a label and of a forward goto, refuses a jump over a defer or into a VLA's scope, and a backward goto into a block runs the defers its shared frame gained since the label; 78 (0.137): a decimal to and from a 128-bit integer through the compiler's own helpers (library/ccl_bidrt.pl), a decimal constant's infinity, NaN and division by zero folded; 77 (0.136): the coroutine ramp's return object outside the frame (`!coro.outside.frame' on its alloca); a pseudo-destructor call keeps its operand's side effects; a conversion function defined out of its class under its declaration's name; 76 (0.135): classes laid out as the Itanium ABI lays them -- the table pointer first, a base or a [[no_unique_address]] member of a class that is no POD taking its data size (a packed element, its whole stores by the data size); a class with a table assigning memberwise, a base sub-object assigned, a derived object copying its base, a diamond copied and assigned memberwise; 75 (0.134): the macros in the debug information under -fdebug-macro (the IR's signature folds them); two virtual overloads of one name and arity are two slots and a call dispatches through the slot of the method it chose; a partial ordering's pattern qualifiers stripped; a C tag in a mangled name; an alias of an alias of a template-id; a range-for by the free begin and end of the range's namespace; an unnamed by-value parameter destroyed; a pointer or a reference to a base converts down to the derived class by the base's offset; 74 (0.133): a goto runs the defers of the scopes it leaves and the check follows it as an edge of the flow; `this' handed out of a constructor with an own field unset is refused; a constructor defined out of its class is emitted; -g describes a static data member in its class; a nested expansion sees the whole pack, a variable template's lambda called in place folds, a frame is popped however its walk ends, a scoped enumerator read as a type matches its value, a constructor template callable with no argument is a default constructor (range and tuple formatting); 73 (0.132): a decimal global's initializer folds its arithmetic and its binary floating constants, a binary global its decimal ones, a float's operation rounds to a float; the views of C++23 (decltype(auto), `auto &&' of an lvalue, a written `-> auto &&', CTAD through a template template parameter, a guide's SFINAE and its class's constraints, `auto...' packs, unevaluated operands, the tuple protocol's `get' by its namespace, a braced list assigned to a class); 72 (0.131): another machine -- AAPCS64's HFA before the size, a 16-aligned composite as an i128, Linux aarch64's long double an fp128 (constants, conversions, its complex runtime), plain char and wchar_t unsigned there, va_arg of every type expanded by AAPCS64's rules; x86-64's va_arg of an x87 long double from the overflow area; 71 (0.130): -g's variables (llvm.dbg.declare), types, lexical blocks, each function's type and C++'s names and scopes, no location in the prologue, and -gline-tables-only's kind; 70 (0.129): the decimal floating types (BID values in float, double and fp128 carriers, libgcc's runtime, an SSE class in an aggregate), an explicit specialization of a function template as the body of the instance it matches, a bit builtin's call an int, a folded constant past 64 bits a 128-bit integer, a floating constant under a cast to an integer folded, a floating global's fold through a cast to an integer type and a wide integer, an integer global from a floating initializer converted; 69 (0.128): -g's line tables (a function's subprogram, an instruction's location; the IR's signature folds the option) and the unsigned constants typed; 68 (0.127): the C++ types of expressions -- a comparison, `!', `&&' and `||' are a bool (an i8), a conditional over two arms of one arithmetic type has that type, an enumerator is of its enum and a prvalue (bound to a reference through a temporary), an enum promotes to its underlying type, and an integral or floating promotion ranks above a conversion in overload resolution; 67 (0.126): what the desugaring emits for libc++ 21 -- a bare static member function named as a value is its thunk (or waits for its target when several share the name: `'$staticfn'(C, N)`); a qualified enumerator is the value its OWN enum gives it (`B::X` beside `A::X` took the first of the table; a nested enum named bare in a `case` label folds); a plain struct or union member initialized by parentheses from a value of another type is aggregate initialization (`basic_string() : __rep_(__short())`); a requires-expression's parameter pack expands with the bindings; a pointer to a data member of a plain struct (`&Pt::x`) and `__builtin_invoke` of one; `__builtin_clz*`, `ctz*` and `popcount*` and a pointer cast fold in the constexpr evaluator; a free operator template's declaration is registered (its default lends to the definition); a template parameter that two function parameters deduce deduces one type; a function given to `T &` deduces the function type; a deleted nullary function is indexed (the poison pills); `__builtin_common_type` is not a builtin here; a pointer operand that is a reference to a pointer is read through (`*static_cast<A0 &&>(a0)`, ir_ptr_operand); `*` of an arithmetic value is refused, `x.*pm` carries the object's const and xvalue, and a plain struct is its own base (libc++ 18's `__invoke` for a data member); a later EMPTY base is a base to the deduction (`__pipeable<_Fn> : _Fn, __range_adaptor_closure<__pipeable<_Fn>>') and a header's class being loaded is a class to `__is_class' (the views); the type of a call of a function template that names the template's own parameter is raw whatever a typedef of that name says (`std::addressof(m)' in a base initializer), one function template declared by two headers' summaries is one candidate (`back_inserter' under `<string>' and `<format>'), and a generic lambda's parameter that names its own template parameter stays as written where the tables know the name (`__synth_three_way', a vector's `<=>'); 66 (0.125): a parameter that stands twice deduces one type in the partial ordering of function templates (`f(I1, I1, I2, I2)' beats `f(I1, I1, I2, P)'); 65 (0.122): the move of a plain struct is an xvalue (`static_cast<S &&>(s)', so `f(const S &)' beside `f(S &&)' chooses by the value category) and a return reads a reference value through; a member initialized from a prvalue of its own class is constructed in place; a value-initialized plain struct or union is every byte zero; 64 (0.121): what the desugaring and the lowering emit for std::variant and std::visit -- a method a class brings in from a base by `using Base::f;' is a forwarder, a pack of bases (`struct X : Ts...') and `using Ts::operator()...;' expand over the bound pack, an aggregate with (empty) bases is built from its own items, a local class is a class of its own, `p->f<T>()' reaches a member template through a base, the value category of a forwarded object decides a copy or a move (a member of an xvalue, `decltype(name)' of a reference, a member of a const object is const), a braced list handed to an array reference is checked for narrowing, a scalar conversion ranks among templates, a union class's destructor destroys no member, an aggregate member built from a prvalue of its own class is elided, a call through a temporary callee takes the copy pass; a reference member of an aggregate binds its item (ir_init_sub), a union at namespace scope with a constructor, a destructor or a method is a union class and `U u = {5}' names its first member (ccl_data_members); a prvalue (a temporary's block, a returned local moved into its result, a call that returns through the hidden pointer) is constructed IN the object it initializes -- a local, a returned result, an aggregate member -- never copied bitwise (ir_prvalue_block, ir_in_place, ir_sret_call, '$ir_sret_into'): a std::function, a list or a map holds its own address; the top-level const of a pointer is dropped by the deduction, a class converts to another class through the target's constructor in the traits, and a comparison is rewritten through a free or a reversed `operator<=>' (std::string and std::variant at C++20); 63 (0.120): the drain functions of the tagged structs follow the tags' BUCKETS (the tags table is 128 globals now, and the functions come bucket by bucket, newest first within one: the same functions, in another order); 62 (0.117): an arithmetic value bound to a reference to ANOTHER arithmetic type (`const size_t &' handed an int: std::max<size_t>(2 * n, 1), every std::deque that grew) converted into a temporary of the referent's type (ir_ref_converts), a call whose result is a reference to an array is the array's address (it decays), a function template-id named as a value (`&__thread_proxy<_Gp>') is the address of its instance, an enum's underlying type named through a dependent typedef is settled and the typedef OUTPUT (the lowering reads the enum's size through it; every `-std=c++20' program that stored into a std::atomic), a plain aggregate member from a braced default initializer built by a compound literal (std::mutex), a member template of a plain class defined out of its class emitted, a deferred instance whose base is still registering; 61 (0.117): the SysV register budget (a struct that does not fit the free registers goes wholly on the stack, declare, define and call alike), va_arg of a struct, a union, a complex and an __int128 expanded by the ABI, a VLA zeroed by `= {}', __int128 as i128, a folded wide constant as a global's initializer, a library function's pointer result a borrow of what its arguments borrow, `c ? 0 : p' a pointer (it was an int and truncated the address), an array member's element type resolved before its leaves are taken (`ir_leaves_': a struct with a `size_t __first_[2]' passed or assigned by value), `sizeof' and `_Static_assert' folded to one answer, the dynamic initialization of a scalar global and of a static local array in `$cpp_ginit'; 60 (0.115): a wide literal, or a pointer into one, as a global's constant (ir_wide_lit); 59 (0.112): a compound assignment's and an increment's place taken once, a reference result bound through a statement expression; 58 (0.112): a u"..." literal's surrogate pairs, the `imagl' constant, `dynamic_cast<void *>' through offset-to-top, `@llvm.global_ctors' for `$cpp_ginit', a pointer into a literal as a global's constant; 57 (0.112): a bitfield in a union read and written through its bits (ir_union_slot), a reference handed to a by-value aggregate parameter read through; 56 (0.112): a type's sign written once (a bool bitfield read unsigned, a scoped enum by its underlying type), a qualified data member through the base hops; 55 (0.112): an instance keyed by one spelling per integer type, a hex literal past 2^60 folded as hex, an enum no arithmetic type to the traits and its operators the program's, a captureless lambda's invoker, an init-capture a member; 54 (0.110): a virtual base reached through the table's vbase offset, a diamond's `.nv' paths as their data size of bytes, a global's braced list elided, a virtual base flagged in the type_info; 53 (0.110): a noexcept function guarded by a terminate handler that runs no cleanup, std::terminate; 52 (0.108): the coroutines (LLVM's switch-resumed intrinsics), RTTI and the Itanium vtable prefix, exceptions (invoke, landingpad), secondary vtables and thunks, the array cookie, tentative definitions, _Bool; 51 (0.108): long double as x86_fp80, float and floating global constants folded, va_arg and the va intrinsics, offsetof, anonymous members, designated global initializers normalized; 50 (0.104): the integer imaginary literal's real type from its suffix, a big one spelled whole; 49 (0.103): sizeof a string literal is its bytes; 48 (0.103): _Complex int, two integer components, the integer imaginary literal; 47 (0.101): the imaginary literal, Annex G's multiplication and division through the runtime's __muldc3 and __divdc3, the components as places; 46 (0.100): a function bound to a reference to a pointer converts into a materialized pointer temporary; 45 (0.100): a pointer to member function as the ABI's { ptr, adj }, C's complex types as two components; 44: the VLA's bounds kept in its type, a VLA of a VLA flat, _Alignas on an object, a wide string into an array with the rest zero, a data-member pointer as an offset, a null pointer to a base at an offset, the C11 atomic builtins and _Atomic objects atomic (0.99); 43: an empty `[[no_unique_address]]' member has no element and its address is the ABI's byte offset; 42: a conditional over two void arms has no phi
%% ccl_lowering_version(41).   % 41: a literal past 2^60 spelled whole; 40.   % 40: a base clause naming a bound type parameter takes its class, a scope name is the class's own typedef first (libc++ 18), -lc++ on Linux; 39: C23 (_BitInt as iN, the overflow builtins, unreachable), a VLA at run time, thread_local, the wide literals, [[assume]]; 38: a conditional over two lvalues is an lvalue, and its address the phi of theirs;  % 37: wchar_t, char16_t and char32_t have LLVM types, and a function template's shipped instance its Itanium symbol;  % 36: an rvalue prefers `T &&' where a TEMPLATE's candidate is judged (cpp_ref_rank), so std::get answers `int &&' and not `int &';  % 35: a CAST TO A REFERENCE converts from the operand's class to the cast's own target, so a reference or a pointer to a SECOND base is offset (ir_ref_to);  % 34: an empty class is one byte, an `alignas' one padded to its alignment, and a `[[no_unique_address]]' empty member a zero-sized element -- every struct's shape may move

ccl_ir_units(Units00, IR) :-
    ir_reset, ccl_scope_init, ir_composite_arrays(Units00, Units0), ir_note_units(Units0),                    % the symbol table, once; C's arrays of no bound by their composite type (1.6.120)
    (   ccl_lang(cpp)                                                    % C++ (M6): classes and kin desugared to the C below, over that table,
    ->  ir_cpp_note_tags(Units0), ( ccl_cpp_units(Units0, Units) -> true ; ir_fail(phase(desugaring)) ),   % each phase says its own name when it merely FAILS, or the driver can only say `without saying why'
        ccl_scope_init, ir_note_units(Units), ir_cpp_prelude              % then the table again from what came out; the allocation functions declared
    ;   ir_unknown_types(Units0), ir_block_tags(Units0, Units1), ir_header_defs(Units1, Units) ),
    ( ccl_lang(cpp), ( \+ nb_current('$ccl_exceptions', no) ; nb_current('$cpp_eh_used', yes) ) -> nb_setval('$ir_eh', yes) ; nb_setval('$ir_eh', no) ),   % a program that throws or catches lowers its calls under the EH rules (0.108), and every C++ program in libc++'s exceptions configuration, whose calls may throw (0.193)
    ir_cpp_trace(phase(check)),
    ( ccl_check_noted(Units) -> true ; ir_fail(phase(check)) ),          % the safe part first: a violation is a compile error
    nb_setval('$ir_fdefs', 0), nb_setval('$ir_gdefs', []), nb_setval('$ir_tent', []), nb_setval('$ir_tent_warns', []),               % a function's text is a global of its own, `'$ir_fdef:K'' (below): a list of every text so far was COPIED at each addition
    ir_drain_functions(Drains), ccl_items_note(Drains),                 % one drain per struct with an own array (below)
    ir_cpp_trace(phase(lowering)),
    ( ( ir_units(Units), ir_items(Drains) ) -> true ; ir_fail(phase(lowering)) ),
    ir_cpp_trace(phase(assemble)),
    ir_flush_tentatives, ir_assemble(IR).

%% C++ (M6): what the desugaring's own code calls, declared here when the file did not -- the replaceable allocation and deallocation
%% functions under their symbols (0.202; cpp_alloc_declare_implicit/0, [basic.stc.dynamic]/2: every unit declares them), which took the
%% place of malloc and calloc, the C library's free (a delete-expression is a free to the check, and a drain frees an own array's
%% elements) and the memory builtins' functions
ir_cpp_prelude :- cpp_alloc_declare_implicit,
    ( ccl_gdeclared(free, _) -> true ; ccl_gdeclare([free-fn(base([], [void]), [param(ptr([], base([], [void])), p)], false)]) ),
    ir_prelude_mem(memcpy), ir_prelude_mem(memmove), ir_prelude_mem(memset).      % what the memory builtins become (cpp_builtin_call), when the file declared none
ir_prelude_mem(N) :- ( ccl_gdeclared(N, _) -> true
    ; V = ptr([], base([], [void])), ccl_gdeclare([N-fn(V, [param(V, dst), param(V, src), param(base([], [unsigned, long]), n)], false)]) ).
%% THE COMPOSITE TYPE OF A FILE'S ARRAY (1.6.120; C17 6.2.7/3, 6.9.2/2): a declaration at file scope of an array of no bound and
%% another of the name with a bound are one object of that bound, `int a[]; int a[5];' an array of five -- the reader gives a
%% later bound to an earlier declaration's name (ccl_prior_bound/3, 0.310), and the program's own items are given an earlier one's
%% here, before the table: it was [0 x i32], the program's writes past its object, and `sizeof a' not lowered. C alone
ir_composite_arrays(Us0, Us) :- \+ ccl_lang(cpp),
    findall(N-B, ( ir_ut_own_item(Us0, none, _, declaration(_, Sto, _, Vs)), Sto \== typedef, member(var(N, T, _), Vs), atom(N), catch(ccl_resolve_type(T, arr(B, _)), _, fail), B \== none ), NBs), NBs \== [],
    once(( ir_ut_own_item(Us0, none, _, declaration(_, Sto, _, Vs)), Sto \== typedef, member(var(N, T, _), Vs), atom(N), memberchk(N-_, NBs), catch(ccl_resolve_type(T, arr(none, _)), _, fail) )), !,
    maplist(ir_ca_unit(NBs), Us0, Us).
ir_composite_arrays(Us, Us).
ir_ca_unit(NBs, unit(Is0), unit(Is)) :- !, maplist(ir_ca_item(NBs), Is0, Is).
ir_ca_unit(_, U, U).
ir_ca_item(NBs, include(L, S, file(H, K, unit(Js0))), include(L, S, file(H, K, unit(Js)))) :- catch(ccl_own_header(H), _, fail), !, maplist(ir_ca_item(NBs), Js0, Js).
ir_ca_item(NBs, '$splice'(Js0), '$splice'(Js)) :- !, maplist(ir_ca_item(NBs), Js0, Js).
ir_ca_item(NBs, declaration(L, Sto, Base, Vs0), declaration(L, Sto, Base, Vs)) :- Sto \== typedef, !, maplist(ir_ca_var(NBs), Vs0, Vs).
ir_ca_item(_, I, I).
ir_ca_var(NBs, var(N, T, Init), var(N, arr(B, E), Init)) :- atom(N), memberchk(N-B, NBs), catch(ccl_resolve_type(T, arr(none, E)), _, fail), !.
ir_ca_var(_, V, V).
ir_note_units([]).
ir_note_units([unit(Is)|Us]) :- ccl_items_note_program(Is), ir_note_units(Us).   % the program's named constants with it (0.195)
%% A BLOCK'S STRUCT IS ITS BLOCK'S OWN TYPE in C (C17 6.2.1/4, 6.7.2.3/5; 0.201): a struct or a union that a block defines
%% under a tag the unit defines otherwise too -- another block's, the file's -- is renamed `N.local_K' for the rest of its
%% block, its declarators' types with it, and the table noted again from the renamed units. The tables hold one tag a
%% name and the lowering one layout a tag (`%struct.S', the first met): `struct S { long a; } s; s.a = 5000000000L;' in g
%% after f's `struct S { int a; }' stored and read through f's i32, a silent wrong answer, and a member f's S lacked was
%% `no_member'. A tag defined once keeps its name, and so does a block's definition of a tag the unit defines alike.
%% C++'s are the desugaring's (cpp_stmts/3, a plain local struct).
ir_block_tags(Units0, Units) :-
    findall(N-Ms, ( member(U, Units0), ir_btag_item(U, I), I = function(_, _, _, _, _, _, B), compound(B), ir_btag_def_in(B, N, Ms) ), Ds),
    findall(N, ( member(N-Ms, Ds), ( member(N-Ms2, Ds), Ms2 \== Ms ; ccl_tab_member('$ccl_tags', N, Ms2), is_list(Ms2), Ms2 \== Ms ) ), Dups0),
    (   Dups0 == []
    ->  Units = Units0
    ;   sort(Dups0, Dups), nb_setval('$ir_btag_n', 0), ir_btag_units(Units0, Dups, Units), ccl_scope_init, ir_note_units(Units) ).
ir_btag_item(unit(Is), I) :- member(I0, Is), ir_btag_item(I0, I).
ir_btag_item(include(_, _, file(_, _, U0)), I) :- ( U0 = partial(U, _, _) -> true ; U = U0 ), U = unit(_), ir_btag_item(U, I).
ir_btag_item('$splice'(Is), I) :- member(I0, Is), ir_btag_item(I0, I).
ir_btag_item(I, I) :- I = function(_, _, _, _, _, _, _).
ir_btag_def_in(T, N, Ms) :- compound(T), ( ir_btag_def(T, _, N, Ms) ; T =.. [_|As], member(A, As), ir_btag_def_in(A, N, Ms) ).
ir_btag_def(declare(_, base(_, [S])), K, N, Ms) :- ir_btag_spec(S, K, N, Ms).
ir_btag_def(declaration(_, _, base(_, [S]), _), K, N, Ms) :- ir_btag_spec(S, K, N, Ms).
ir_btag_spec(S, K, N, Ms) :- compound(S), S =.. [K, N, Ms], memberchk(K, [struct, union]), atom(N), N \== anon, is_list(Ms).
ir_btag_units([], _, []).
ir_btag_units([U0|Us0], Dups, [U|Us]) :- ir_btag_unit(U0, Dups, U), ir_btag_units(Us0, Dups, Us).
ir_btag_unit(unit(Is0), Dups, unit(Is)) :- !, ir_btag_items(Is0, Dups, Is).
ir_btag_unit(U, _, U).
ir_btag_items([], _, []).
ir_btag_items([I0|Is0], Dups, [I|Is]) :- ir_btag_item_r(I0, Dups, I), ir_btag_items(Is0, Dups, Is).
ir_btag_item_r(include(L, Sp, file(P, K, U0)), Dups, include(L, Sp, file(P, K, U))) :- !,
    ( U0 = partial(U1, A, B) -> ir_btag_unit(U1, Dups, U2), U = partial(U2, A, B) ; ir_btag_unit(U0, Dups, U) ).
ir_btag_item_r('$splice'(Is0), Dups, '$splice'(Is)) :- !, ir_btag_items(Is0, Dups, Is).
ir_btag_item_r(function(L, Sto, R, N, Ps, V, B0), Dups, function(L, Sto, R, N, Ps, V, B)) :- compound(B0), !, ir_btag_term(B0, Dups, [], B).
ir_btag_item_r(I, _, I).
%% the walk: a block's statements in order, a definition of a tag of Dups renaming it for the statements after it and
%% for itself (its own members' `struct N *' too), a nested block's definitions ending with the block; a use renamed where
%% the innermost definition in force is the one it names, by the elaborated name alone (`struct(N, none)') or by the
%% definition's own members
ir_btag_term(T, _, _, T) :- \+ compound(T), !.
ir_btag_term(block(Is0), Dups, Map, block(Is)) :- is_list(Is0), !, ir_btag_stmts(Is0, Dups, Map, Is, _).
ir_btag_term(S0, Dups, Map, S) :- S0 =.. [K, N, X0], memberchk(K, [struct, union]), atom(N), memberchk(N-Name-Ms, Map), ( X0 == none ; X0 == Ms ), !,
    ( X0 == none -> X = none ; ir_btag_term(X0, Dups, Map, X) ), S =.. [K, Name, X].
ir_btag_term(T0, Dups, Map, T) :- T0 =.. [F|As0], ir_btag_args(As0, Dups, Map, As), T =.. [F|As].
ir_btag_args([], _, _, []).
ir_btag_args([A0|As0], Dups, Map, [A|As]) :- ir_btag_term(A0, Dups, Map, A), ir_btag_args(As0, Dups, Map, As).
ir_btag_stmts([], _, Map, [], Map).
ir_btag_stmts([S0|Ss0], Dups, Map0, [S|Ss], Map) :-
    (   ir_btag_def(S0, _, N, Ms), memberchk(N, Dups)
    ->  nb_getval('$ir_btag_n', K0), K is K0 + 1, nb_setval('$ir_btag_n', K), atomic_list_concat([N, '.local_', K], Name),
        Map1 = [N-Name-Ms|Map0], ir_btag_term(S0, Dups, Map1, S)
    ;   S0 = '$splice'(Is0)
    ->  ir_btag_stmts(Is0, Dups, Map0, Is, Map1), S = '$splice'(Is)
    ;   Map1 = Map0, ir_btag_term(S0, Dups, Map0, S) ),
    ir_btag_stmts(Ss0, Dups, Map1, Ss, Map).
%% THE DEFINITIONS A C HEADER MAKES ARE THE UNIT'S (C17 6.9/5 and 6.9.2/2: an included header's text is the translation
%% unit's own; 0.212): its functions and its objects, lowered with the unit's own as clang emits them -- the program's own
%% header's external definitions always, a `static' function or object where the unit names it, the C library's `static'
%% ones alike (glibc's `__bswap_32' behind `bswap_32'), and C99's inline definition, `inline' alone (6.7.4/7),
%% available_externally, the external definition another unit's -- this one's where the program declares the function
%% without `inline'; a library header's `extern inline' (GNU's, glibc's `__extern_inline') is never emitted, the C
%% library defining the symbol. They go first, a unit of their own, so a header's object meets the program's tentative
%% definition of it as one unit's would (ir_globals/2); a library's functions are not the safe part's ('$ir_hlib'/1,
%% ck_library_fn/1). None was emitted, and a call of one was an undefined symbol at the link.
ir_header_defs(Units0, Units) :-
    cpp_reset('$ir_hlib'/1),
    findall(I, ( member(unit(Is), Units0), member(I, Is), I = include(_, _, _) ), Incs),
    ir_hdr_incs(Incs, no, none, [], _, Cs, []),
    (   Cs == []
    ->  Units = Units0
    ;   ir_hdr_number(Cs, 0, Cands),
        findall(I, ( member(unit(Is), Units0), member(I, Is), I \= include(_, _, _) ), Prog),
        ir_hdr_defines(Prog, Own), ir_hdr_decls(Prog, Ds), ir_refs(Prog, [], R1), sort(R1, R0),
        findall(C, ( member(C, Cands), C = c(_, N, _, _, _, _), \+ memberchk(N, Own), ir_hdr_mode(C, always) ), As),
        ir_hdr_take(As, Ds, [], T0, R0, R2), ir_hdr_grow(Cands, Own, Ds, T0, R2, T),
        keysort(T, Sorted), findall(I, member(_-I, Sorted), Sel),
        ( Sel == [] -> Units = Units0 ; Units = [unit(Sel)|Units0] ) ).
%% the definitions of the headers that the items include, in their order, and of the headers those include: c(Name, fn
%% | obj, Item, Lib, s(Top, How, Path)), a function once, its first definition, an object at each declaration that may define it
%% (ir_globals/2 makes one of them), a header once (path(P) among the names seen); Lib yes in a library's header -- one
%% under a system path (cpp_system_path/1) or among the compiler's own (ccl_own_include_dirs/1), or one that a library's
%% header includes; Top the header the program includes, How the read and Path the file of the header that holds the item
ir_hdr_incs([], _, _, S, S, C, C).
ir_hdr_incs([I|Is], Lib0, Top0, S0, S, C0, C) :-
    (   I = include(_, _, file(P, How, U0)), atom(P), \+ memberchk(path(P), S0), ( U0 = partial(U, _, _) -> true ; U = U0 ), U = unit(Js)
    ->  ( ( Lib0 == yes ; ir_hdr_lib_path(P) ) -> Lib = yes ; Lib = no ), ( Top0 == none -> Top = P ; Top = Top0 ),
        ir_hdr_items(Js, Lib, s(Top, How, P), [path(P)|S0], S1, C0, C1)
    ;   S1 = S0, C1 = C0 ),
    ir_hdr_incs(Is, Lib0, Top0, S1, S, C1, C).
ir_hdr_lib_path(P) :- cpp_system_path(P), !.
ir_hdr_lib_path(P) :- ccl_own_include_dirs(Ds), member(D, Ds), atom_concat(D, '/', D1), sub_atom(P, 0, _, _, D1), !.
ir_hdr_items([], _, _, S, S, C, C).
ir_hdr_items([I|Is], Lib, Src, S0, S, C0, C) :- ir_hdr_item(I, Lib, Src, S0, S1, C0, C1), ir_hdr_items(Is, Lib, Src, S1, S, C1, C).
ir_hdr_item(I, Lib, s(Top, _, _), S0, S, C0, C) :- I = include(_, _, _), !, ir_hdr_incs([I], Lib, Top, S0, S, C0, C).
ir_hdr_item('$splice'(Is), Lib, Src, S0, S, C0, C) :- !, ir_hdr_items(Is, Lib, Src, S0, S, C0, C).
ir_hdr_item(I, Lib, Src, S0, [N|S0], [c(N, fn, I, Lib, Src)|C], C) :- I = function(_, _, _, N, _, _, B), atom(N), B \== none, \+ memberchk(N, S0), !.
ir_hdr_item(declaration(GL, Sto, T, Vs), no, Src, S0, S, C0, C) :- Sto \== typedef, member(var(N, VT, _), Vs), atom(N), ir_hdr_alias(T, VT), !,   % AN ALIAS THAT THE PROGRAM'S OWN HEADER DECLARES (1.6.102):
    findall(c(N1, obj, declaration(GL, Sto, T, [V]), no, Src), ( member(V, Vs), V = var(N1, VT1, _), atom(N1), ir_hdr_alias(T, VT1) ), Cs), append(Cs, C1, C0),   % GCC's alias and `#pragma weak A = B', its alias emitted
    findall(V, ( member(V, Vs), \+ ( V = var(N2, VT2, _), atom(N2), ir_hdr_alias(T, VT2) ) ), Os),   % the declaration's other declarators, `int x, f(void) __attribute__((alias("g")));'
    ( Os == [] -> S = S0, C1 = C ; ir_hdr_item(declaration(GL, Sto, T, Os), no, Src, S0, S, C1, C) ).
ir_hdr_item(declaration(GL, Sto, T, Vs), Lib, Src, S, S, C0, C) :- Sto \== extern, Sto \== typedef, !, ir_hdr_objs(Vs, GL, Sto, T, Lib, Src, C0, C).
ir_hdr_item(_, _, _, S, S, C, C).
%% ... its declarator's type or its specifiers' name a target, `alias(T)' (ir_globals/2's ir_alias_def/4); it was a declaration,
%% `declare extern_weak', and a call of it met a null pointer -- a program that clang builds crashed, or its link named the alias
ir_hdr_alias(T, VT) :- ( catch(ccl_resolve_type(VT, T1), _, fail), ccl_gattr_of(T1, alias(_)) -> true ; catch(ccl_resolve_type(T, T2), _, fail), ccl_gattr_of(T2, alias(_)) ), !.
ir_hdr_objs([], _, _, _, _, _, C, C).
ir_hdr_objs([V|Vs], GL, Sto, T, Lib, Src, C0, C) :-
    (   V = var(N, VT, _), atom(N), \+ catch(ccl_resolve_type(VT, fn(_, _, _)), _, fail)
    ->  C0 = [c(N, obj, declaration(GL, Sto, T, [V]), Lib, Src)|C1]
    ;   C1 = C0 ),
    ir_hdr_objs(Vs, GL, Sto, T, Lib, Src, C1, C).
ir_hdr_number([], _, []).
ir_hdr_number([c(N, K, I, Lib, Src)|Cs], X, [c(X, N, K, I, Lib, Src)|Ds]) :- X1 is X + 1, ir_hdr_number(Cs, X1, Ds).
%% when a header's definition is emitted: `always' -- an external definition of the program's own header --, `used' -- a
%% `static' one, and C99's inline definition of the program's header -- or `never', a library's that is not `static'
ir_hdr_mode(c(_, _, fn, function(_, Sto, _, _, _, _, _), Lib, _), M) :- !, ( Sto == static -> M = used ; Lib == yes -> M = never ; Sto == inline -> M = used ; M = always ).
ir_hdr_mode(c(_, _, obj, declaration(_, Sto, _, _), Lib, _), M) :- ( Sto == static -> M = used ; Lib == yes -> M = never ; M = always ).
%% the definitions taken, Index-Item: each `always' one, then each `used' one that the program or a taken definition names
%% (ir_refs/3), until none is added; never one the program defines itself
ir_hdr_grow(Cands, Own, Ds, T0, R, T) :-
    findall(C, ( member(C, Cands), C = c(X, N, _, _, _, _), memberchk(N, R), \+ memberchk(X-_, T0), \+ memberchk(N, Own), ir_hdr_mode(C, used) ), New),
    ( New == [] -> T = T0 ; ir_hdr_take(New, Ds, T0, T1, R, R1), ir_hdr_grow(Cands, Own, Ds, T1, R1, T) ).
ir_hdr_take([], _, T, T, R0, R) :- sort(R0, R).
ir_hdr_take([C|Cs], Ds, T0, T, R0, R) :- C = c(X, N, K, _, Lib, s(_, _, P)),
    ir_hdr_resolve(C, I0), ir_hdr_link(I0, Ds, I), ( Lib == yes, K == fn -> assertz('$ir_hlib'(N)) ; true ), assertz('$ir_hfile'(N, P)),
    ir_refs(I, R0, R1), ir_hdr_take(Cs, Ds, [X-I|T0], T, R1, R).
%% A RAW READ'S DEFINITION IS TAKEN FROM THE HEADER THE PROGRAM INCLUDES, READ PREPROCESSED (ccl_pp_parse/4, once a process
%% and level): raw, a body keeps the lines of an `#if' as statements and its macros unexpanded -- glibc's `__bswap_16'
%% returned both `__builtin_bswap16(x)' and `__bswap_constant_16(x)' --, and an inner header read alone may refuse to be
%% (bits/byteswap.h's `#error'); where the preprocessed read has no such definition, the raw one stands.
%% THE HEADER THAT HOLDS IT, READ PREPROCESSED ALONE, WHERE THE ONE THAT THE PROGRAM INCLUDES DOES NOT REACH IT (0.291):
%% a macro file's header that another header reaches through the macro file -- <string.pl>'s string.pl.h includes
%% <basic_string.pl>, and the reader includes basic_string.pl.h with it, where the preprocessor passes a `.pl' on and
%% reads no header for it -- is in no preprocessed read of the header that the program includes, so its functions kept
%% their raw text: errno and INT_MIN were `undeclared'. An inner header that refuses to be read alone gives no
%% definition there, and the raw one stands, as before
ir_hdr_resolve(c(_, N, K, I, _, s(Top, raw, P)), I1) :- !,
    (   ir_hdr_pp_items(Top, Is), ir_hdr_find(K, N, I, Is, I2) -> I1 = I2
    ;   P \== Top, ir_hdr_pp_items(P, Is), ir_hdr_find(K, N, I, Is, I2) -> I1 = I2
    ;   I1 = I ).
ir_hdr_resolve(c(_, _, _, I, _, _), I).
ir_hdr_pp_items(P, Is) :- ccl_path_cfg(P, Cfg), !, pp_with_cfg(Cfg, ir_hdr_pp_items_(P, Is)).   % under the configuration at its #include (0.239)
ir_hdr_pp_items(P, Is) :- ir_hdr_pp_items_(P, Is).
ir_hdr_pp_items_(P, Is) :- ccl_read_level(Std), atomic_list_concat(['$ir_hpp:', P, '@', Std], Key),   % the read's level and mode (0.214): an ISO mode's header declares other names
    ( nb_current(Key, U) -> true ; ( catch(ccl_pp_parse(P, U, _, _), _, fail) -> true ; U = none ), nb_setval(Key, U) ), U = unit(Is).
ir_hdr_find(K, N, Raw, Is, I) :- member(I0, Is), ir_hdr_flat(I0, I1), ir_hdr_found(K, N, Raw, I1, I), !.
ir_hdr_found(fn, N, _, I, I) :- I = function(_, _, _, N, _, _, B), B \== none.
ir_hdr_found(obj, N, declaration(_, _, _, [var(_, _, Init0)]), declaration(GL, Sto, T, Vs), declaration(GL, Sto, T, [V])) :-   % an object's declaration with an initializer where the raw one has one
    Sto \== extern, Sto \== typedef, member(V, Vs), V = var(N, _, Init), ( Init0 == none -> true ; Init \== none ).
%% C99's inline definition: available_externally, or this unit's external definition where the program declares the
%% function without `inline'
ir_hdr_link(function(FL, inline, R, N, Ps, V, B), Ds, function(FL, Sto, R, N, Ps, V, B)) :- !, ( memberchk(N, Ds) -> Sto = none ; Sto = available_externally ).
ir_hdr_link(I, _, I).
%% the names the program defines -- a function with a body, an object with an initializer -- and the ones it declares as
%% functions without `inline', whose C99 inline definition is then this unit's external definition (6.7.4/7)
ir_hdr_defines(Prog, Own) :- findall(N, ( member(I0, Prog), ir_hdr_flat(I0, I), ir_hdr_def_name(I, N) ), Own).
ir_hdr_def_name(function(_, _, _, N, _, _, B), N) :- atom(N), B \== none.
ir_hdr_def_name(declaration(_, Sto, _, Vs), N) :- Sto \== extern, Sto \== typedef, member(var(N, _, Init), Vs), atom(N), Init \== none.
ir_hdr_decls(Prog, Ds) :- findall(N, ( member(I0, Prog), ir_hdr_flat(I0, I), ir_hdr_noninline(I, N) ), Ds).
ir_hdr_noninline(function(_, Sto, _, N, _, _, none), N) :- atom(N), Sto \== inline, Sto \== static.
ir_hdr_noninline(declaration(_, Sto, _, Vs), N) :- Sto \== inline, Sto \== static, Sto \== typedef, member(var(N, T, _), Vs), atom(N), catch(ccl_resolve_type(T, fn(_, _, _)), _, fail).
ir_hdr_flat('$splice'(Is), I) :- !, member(I0, Is), ir_hdr_flat(I0, I).
ir_hdr_flat(I, I).
%% the names a term mentions, `id(N)': a callee, a function's address, an object
ir_refs(T, R0, R) :- compound(T), !, ( T = id(N), atom(N) -> R = [N|R0] ; T =.. [_|As], ir_refs_(As, R0, R) ).
ir_refs(_, R, R).
ir_refs_([], R, R).
ir_refs_([A|As], R0, R) :- ir_refs(A, R0, R1), ir_refs_(As, R1, R).

ir_units([]).
ir_units([unit(Is)|Us]) :- ir_items(Is), ir_units(Us).
ir_items([]).
ir_items([I|Is]) :- ( nb_current('$cpp_trace', yes) -> ir_item_name(I, W0), ir_mem(M), write(lower(W0, M)), nl, flush_output ; true ),   % under the C++ trace, each item as it is taken, with the heap and the store in KB: which one a silent runaway is in
    ( catch(\+ \+ ir_item(I), E, ir_item_error(I, E)) -> true ; ir_item_name(I, W), ir_fail(item(W)) ), ir_items(Is).   % INSIDE `\+ \+': an item's text goes to the globals, and every intermediate of its lowering is reclaimed (cocolog reclaims on backtracking and by nothing else)
%% the phases named under the C++ trace, so a run killed for its memory says which pass it was in
ir_cpp_trace(T) :- ( nb_current('$cpp_trace', yes) -> ir_mem(M), write(T-M), nl, flush_output ; true ).
ir_mem(kb(G, S)) :- ( catch(( statistics(globalused, G0), statistics(store_used, S0) ), _, fail) -> G is G0 // 1024, S is S0 // 1024 ; G = 0, S = 0 ).   % cocolog 1.2.13's honest instrument (the process's RSS reads low on Darwin after a remap)
%% an error out of an item carries the ITEM with it, so a raw type_error says which one raised it
ir_item_error(I, error(not_lowered(X), Y)) :- !, ( nb_current('$cpp_trace', yes) -> write(item_failed(X, I)), nl, flush_output ; true ), throw(error(not_lowered(X), Y)).   % under the C++ trace, the whole item: which local, which cast carried the type it could not take
ir_item_error(I, E) :- ir_item_name(I, W), ir_fail(item(W, raised(E))).
%% which item the lowering could not take, when it merely FAILS: its shape and its name, not the whole term
ir_item_name(function(_, _, _, N, _, _, B), function(N, BS)) :- !, ( B == none -> BS = none ; compound(B) -> functor(B, BF, BA), BS = BF/BA ; BS = B ).
ir_item_name(declaration(_, _, _, [var(N, _, _)|_]), declaration(N)) :- !.
ir_item_name(declare(_, base(_, [S])), declare(W)) :- !, ( S =.. [K, N|_] -> W = K/N ; W = S ).
ir_item_name(I, W) :- ( compound(I) -> functor(I, F, A), W = F/A ; W = I ).

%% ---- state -----------------------------------------------------------------------
ir_reset :- nb_setval('$ir_fail_file', none), nb_setval('$ir_deps', none), nb_setval('$ir_attr_names', none), nb_setval('$ir_dep_any', none), nb_setval('$ir_dep_case', no), nb_setval('$ir_dep_plain', none),
    ccl_ensure_globals, ( once(catch(os_env('CCL_IR_TRACE', Tr), _, fail)), Tr \== '' -> nb_setval('$ir_trace', yes) ; nb_setval('$ir_trace', no) ),
    nb_setval('$ir_tcache', []), nb_setval('$ir_abicache', []), nb_setval('$ir_reg', 0), nb_setval('$ir_anons', []), nb_setval('$ir_fn', file), nb_setval('$ir_line', 0), nb_setval('$ir_line_seen', 0), nb_setval('$ir_col', 1), nb_setval('$ir_dbg_cur', none), nb_setval('$ir_ret', none), nb_setval('$ir_sret_into', none), nb_setval('$ir_body', []), nb_setval('$ir_allocas', []), nb_setval('$ir_term', no), nb_setval('$ir_env', [[]]), nb_setval('$ir_defers', [[]]), nb_setval('$ir_loops', []), nb_setval('$ir_strings', []), nb_setval('$ir_structs', []),
    nb_setval('$ir_externs', []), nb_setval('$ir_noproto_defs', []), nb_setval('$ir_seen_fns', []), nb_setval('$ir_defined', []), nb_setval('$ir_aliases', []), nb_setval('$ir_gmap', []), nb_setval('$ir_trap_inits', []), nb_setval('$ir_dead', no), nb_setval('$ir_gdecl', []), nb_setval('$ir_gfmt', []), nb_setval('$ir_gcobj', []), nb_setval('$ir_fdecls', []), nb_setval('$ir_ret_abi', scalar), nb_setval('$ir_inits', []), nb_setval('$ir_cpp_ginit', no),
    nb_setval('$ir_maps', []), nb_setval('$ir_packed', []), nb_setval('$ir_statics', 0), nb_setval('$ir_dbg_file', '!3'), nb_setval('$ir_dbg_hfiles', []), cpp_reset('$ir_hfile'/2),
    nb_setval('$ir_dbg_md', []), nb_setval('$ir_dbg_n', 5), nb_setval('$ir_dbg_sp', none), nb_setval('$ir_dbg_locs', []), nb_setval('$ir_fn_line', 0),
    nb_setval('$ir_dbg_types', []), nb_setval('$ir_dbg_globals', []), nb_setval('$ir_dbg_retained', []), nb_setval('$ir_dbg_gvars', []), nb_setval('$ir_dbg_args', []), nb_setval('$ir_gline', 0), nb_setval('$ir_dbg_nss', []), nb_setval('$ir_dbg_smembers', []),
    nb_setval('$ir_dbg_prologue', no), nb_setval('$ir_dbg_scopes', []), nb_setval('$ir_dbg_top', no), nb_setval('$ir_dbg_traps', []),
    nb_setval('$ir_masm', []),                                            % the module's asm lines (0.215, ir_module_asm/1)
    ir_arch_init.
ir_get(K, V) :- nb_getval(K, V).                                       % every '$ir_*' key is set by ir_reset / ir_function
%% the host's architecture, once per process: sysv (x86-64) or aapcs (arm64)
ir_arch_init :-                                                                  % the module's compile-time arch (ccl_host_arch/1); uname only without it
    (   once(nb_current('$ir_arch', _)) -> true
    ;   once(catch(ccl_host_arch(M0), _, fail)) -> ( M0 == arm64 -> A = aapcs ; A = sysv ), nb_setval('$ir_arch', A)
    ;   ( once(catch(proc_run('uname -m', 5000, Out, 0), _, fail)), ir_text_atom(Out, M), ( sub_atom(M, _, _, _, arm64) ; sub_atom(M, _, _, _, aarch64) ) -> A = aapcs ; A = sysv ),
        nb_setval('$ir_arch', A) ).
ir_text_atom(Out, A) :- ( atom(Out) -> A = Out ; is_list(Out) -> atom_codes(A, Out) ; A = '' ).
ir_arch(A) :- nb_getval('$ir_arch', A).
ir_fresh(R) :- nb_getval('$ir_reg', N), N1 is N + 1, nb_setval('$ir_reg', N1), atomic_list_concat(['%t', N1], R).
ir_label(L) :- nb_getval('$ir_reg', N), N1 is N + 1, nb_setval('$ir_reg', N1), atomic_list_concat(['L', N1], L).
ir_emit(Parts) :-
    ( ir_get('$ir_trace', yes) -> write('| '), write(Parts), nl ; true ),          % CCL_IR_TRACE=1: every line as it is emitted
    atomic_list_concat(Parts, Line), nb_getval('$ir_body', B), nb_setval('$ir_body', [Line|B]).
ir_terminated(T) :- nb_getval('$ir_term', T).
ir_set_term(T) :- nb_setval('$ir_term', T).
%% an instruction: a terminated block gets a fresh (dead) label first
ir_ins(Parts) :- ir_live_block, ir_dbg_parts(Parts, Parts1), ir_emit(['  '|Parts1]).
ir_live_block :- ( ir_terminated(yes) -> ir_label(L), ir_emit([L, ':']), ir_set_term(no) ; true ).
%% ... at a location of its own, the metadata's number K (a verbose trap's, ir_trap_call/2; 1.6.10)
ir_ins_at(Parts, K) :- ir_live_block, atom_concat(', !dbg !', K, D), append(['  '|Parts], [D], Line), ir_emit(Line).
%% a terminator
ir_end(Parts) :- ( ir_terminated(yes) -> true ; ir_dbg_parts(Parts, Parts1), ir_emit(['  '|Parts1]), ir_set_term(yes) ).
%% a block starts: fall in from the block before unless it ended
ir_block(L) :- ( ir_terminated(yes) -> true ; ir_dbg_parts(['br label %', L], Br), ir_emit(['  '|Br]) ), ir_emit([L, ':']), ir_set_term(no).
%% DEBUG INFORMATION, LINE TABLES (`-g', 0.128): under the driver's `debug' option ('$ccl_debug' = file(Path)) a function the
%% program defines gets a DISubprogram and every instruction of its body a DILocation of the statement's line ('$ir_line',
%% the function's own line where none is set yet), the metadata gathered in '$ir_dbg_md' and spelled by ir_assemble. A
%% library function gets none: its lines are a header's, and the line table names one file. The locations are
%% one per line and function ('$ir_dbg_locs'). LLVM asks a location of every call in a function that has a
%% subprogram; every instruction here gets one.
ir_dbg_on(F) :- nb_current('$ccl_debug', file(F)).
ir_dbg_full :- nb_current('$ccl_debug_kind', K), K \== lines.                % the variables and the types (0.130): not under -gline-tables-only and -g1
%% ... but NO LOCATION IN THE PROLOGUE, where the parameters are stored (0.130), as clang has it: LLVM puts the prologue's end,
%% where a debugger stops at a breakpoint on the function, at the first instruction with a location, and a parameter read
%% there was not stored yet
ir_dbg_parts(Parts, Parts1) :- ( nb_getval('$ir_dbg_sp', sp(SP, L0)), \+ nb_getval('$ir_dbg_prologue', yes) -> ir_dbg_loc_of(Parts, SP, L0, M), atom_concat(', !dbg !', M, D), append(Parts, [D], Parts1) ; Parts1 = Parts ).
%% ... AN INSTRUCTION OF CONSTANTS AT ITS STATEMENT'S PLACE (0.242): clang's builder folds an operation whose operands are all
%% constants -- `sext i32 0 to i64', a `getelementptr' of a global by constant indices, `add i64 4, 4' -- and has no row for it;
%% under an expression's own column (ir_xenter/2) such an instruction of this lowering takes its statement's line and column
ir_dbg_loc_of(Parts, SP, L0, M) :-
    (   nb_current('$ir_xcols', on), \+ ccl_lang(cpp), nb_current('$ir_spos', x(L, C)), ir_dbg_const_ins(Parts)
    ->  nb_getval('$ir_line', L1), nb_getval('$ir_col', C1), nb_setval('$ir_line', L), nb_setval('$ir_col', C), ir_dbg_loc(SP, L0, M), nb_setval('$ir_line', L1), nb_setval('$ir_col', C1)
    ;   ir_dbg_loc(SP, L0, M) ).
ir_dbg_const_ins(Parts) :- atomic_list_concat(Parts, T), sub_atom(T, B, 3, _, ' = '), !, B1 is B + 3, sub_atom(T, B1, _, 0, R),
    atomic_list_concat([Op|_], ' ', R), memberchk(Op, [add, sub, mul, sdiv, udiv, srem, urem, shl, lshr, ashr, and, or, xor, fadd, fsub, fmul, fdiv, frem, fneg, icmp, fcmp,
        sext, zext, trunc, fptosi, fptoui, sitofp, uitofp, fpext, fptrunc, ptrtoint, inttoptr, bitcast, getelementptr, select]),
    atom_codes(R, Cs), \+ ir_dbg_has_value(Cs).
%% a `%' that names a value -- a type's name is `%struct.', `%union.', `%class.' or quoted
ir_dbg_has_value([37|Cs]) :- \+ ir_dbg_type_name(Cs), !.
ir_dbg_has_value([_|Cs]) :- ir_dbg_has_value(Cs).
ir_dbg_type_name([34|_]) :- !.
ir_dbg_type_name(Cs) :- member(A, ['struct.', 'union.', 'class.']), atom_codes(A, P), append(P, _, Cs), !.
ir_dbg_loc(SP, L0, M) :- nb_getval('$ir_line', L1), ( integer(L1), L1 > 0 -> L = L1, ( nb_current('$ir_col', C0) -> C = C0 ; C = 1 ) ; L = L0, C = 1 ), ir_dbg_scope(SP, Sc), ir_dbg_loc_at(L, C, Sc, M).
ir_dbg_loc_at(L, C, Sc, M) :- nb_getval('$ir_dbg_locs', Ls),
    ( memberchk(at(L, C, Sc, M0), Ls) -> M = M0 ; ir_dbg_next(M), atomic_list_concat(['!', M, ' = !DILocation(line: ', L, ', column: ', C, ', scope: !', Sc, ')'], T), ir_dbg_md(T), nb_setval('$ir_dbg_locs', [at(L, C, Sc, M)|Ls]) ).
ir_dbg_next(N) :- nb_getval('$ir_dbg_n', N), N1 is N + 1, nb_setval('$ir_dbg_n', N1).
ir_dbg_md(T) :- nb_getval('$ir_dbg_md', Ms), nb_setval('$ir_dbg_md', [T|Ms]).
%% A STATEMENT'S COLUMN (`-g', 0.161): every instruction of a statement has the column where the statement begins on its line --
%% its declared variable's name, its keyword, the first name of its expression (ir_stmt_anchor/2, which ir_stmt/1 sets before the
%% statement is lowered; ir_line/1 asks this) -- found in the line's text (the debug file's lines, read once: ir_dbg_src_line/2)
%% from the column of the statement before it on that line, else from the line's start; a statement whose anchor is not there
%% (a name the compiler made, a destructor run at a closing brace) has the column of the line's first character that is no blank.
%% It was column 1 for every location. clang gives each EXPRESSION its own column: a statement's is the column of its first.
ir_dbg_col(L, C) :-
    (   ir_dbg_src_line(L, Text)
    ->  ( nb_current('$ir_anchor', A) -> true ; A = none ),
        ( nb_current('$ir_dbg_cur', cur(L, F0)) -> From = F0 ; From = 0 ),
        (   A \== none, ( ir_dbg_find(Text, A, From, C0) -> true ; From > 0, ir_dbg_find(Text, A, 0, C0) ) -> C = C0
        ;   ir_dbg_first_col(Text, C) ),
        nb_setval('$ir_dbg_cur', cur(L, C))
    ;   C = 1 ).
%% ... a variable's column, its name on its line (a parameter's on the function's), where `llvm.dbg.declare' has it
ir_dbg_name_col(L, N, C) :- ( integer(L), L > 0, atom(N), ir_dbg_src_line(L, Text), ir_dbg_find(Text, N, 0, C0) -> C = C0 ; C = 1 ).
%% the first place at or past the offset From where A stands -- a name as a whole word -- as a column from 1, in bytes as clang counts
ir_dbg_find(Text, A, From, C) :- atom_length(A, N), N > 0, sub_atom(Text, B, N, _, A), B >= From, ir_dbg_word_ok(Text, B, N, A), !, ir_dbg_byte_col(Text, B, C).
ir_dbg_word_ok(Text, B, N, A) :- sub_atom(A, 0, 1, _, A0), sub_atom(A, _, 1, 0, A1),
    ( ir_dbg_word_char(A0), B > 0 -> B1 is B - 1, sub_atom(Text, B1, 1, _, P), \+ ir_dbg_word_char(P) ; true ),
    ( ir_dbg_word_char(A1), E is B + N, sub_atom(Text, E, 1, _, Q) -> \+ ir_dbg_word_char(Q) ; true ),
    ( A1 == '=', E2 is B + N, sub_atom(Text, E2, 1, _, Q2) -> Q2 \== '=' ; true ),   % an assignment's operator: never the start of `=='
    ( A == '=', B > 0 -> B2 is B - 1, sub_atom(Text, B2, 1, _, P2), \+ sub_atom('=!<>+-*/%&|^', _, 1, _, P2) ; true ),   % ... nor the end of `==', `<=', `+='
    ( memberchk(A, ['<', '>']) -> ( B > 0 -> B3 is B - 1, sub_atom(Text, B3, 1, _, P3), \+ memberchk(P3, ['-', '<', '>']) ; true ), E3 is B + 1, ( sub_atom(Text, E3, 1, _, Q3) -> \+ memberchk(Q3, ['<', '>', '=']) ; true ) ; true ).   % a comparison's `<' or `>' alone (0.225): never a part of `->', `<<', `>>=' or `<='
ir_dbg_word_char(Ch) :- char_code(Ch, K), ( K >= 97, K =< 122 ; K >= 65, K =< 90 ; K >= 48, K =< 57 ; K =:= 95 ), !.
ir_dbg_byte_col(Text, B, C) :-
    (   catch(current_prolog_flag(text_units, bytes), _, fail) -> C is B + 1
    ;   sub_atom(Text, 0, B, _, Pre), atom_codes(Pre, Cs),
        ( ir_dbg_ascii(Cs) -> C is B + 1 ; catch(string_bytes(Pre, Bs, utf8), _, fail) -> length(Bs, NB), C is NB + 1 ; C is B + 1 ) ).
ir_dbg_ascii([]).
ir_dbg_ascii([K|Ks]) :- K < 128, ir_dbg_ascii(Ks).
ir_dbg_first_col(Text, C) :- atom_codes(Text, Cs), ir_dbg_blanks(Cs, 0, B), C is B + 1.
ir_dbg_blanks([K|Ks], N0, N) :- ( K =:= 32 ; K =:= 9 ), !, N1 is N0 + 1, ir_dbg_blanks(Ks, N1, N).
ir_dbg_blanks(_, N, N).
ir_dbg_src_line(L, Text) :- ir_dbg_on(F), ( nb_current('$ir_dbg_srcf', F) -> true ; ir_dbg_load_src(F) ), atom_concat('$ir_dbg_l:', L, K), nb_current(K, Text).
ir_dbg_load_src(F) :- nb_setval('$ir_dbg_srcf', F),
    ( catch(read_file_to_codes(F, Cs), _, fail) -> atom_codes(A, Cs), atomic_list_concat(Ls, '\n', A), ir_dbg_note_lines(Ls, 1) ; true ).
ir_dbg_note_lines([], _).
ir_dbg_note_lines([T|Ts], N) :- atom_concat('$ir_dbg_l:', N, K), nb_setval(K, T), N1 is N + 1, ir_dbg_note_lines(Ts, N1).
%% where a statement begins: the anchor its column is found by
ir_stmt_anchor(declaration(_, _, _, [V|_]), N) :- compound(V), arg(1, V, N), atom(N), ir_dbg_src_name(N), !.
ir_stmt_anchor(if(_, C, _, _), A) :- !, ( ir_cond_anchor(C, A0) -> A = A0 ; ir_expr_anchor(C, A0) -> A = A0 ; A = if ).   % an `if' at its condition, as clang's branch has it
ir_stmt_anchor(ifce(_, _, _), if) :- !.
ir_stmt_anchor(while(_, _, _), while) :- !.
ir_stmt_anchor(do(_, _, _), do) :- !.
ir_stmt_anchor(for(_, _, _, _, _), for) :- !.
ir_stmt_anchor(for_each(_, _, _, _), for) :- !.
ir_stmt_anchor(switch(_, _, _), switch) :- !.
ir_stmt_anchor(return(_), return) :- !.
ir_stmt_anchor(return(_, _), return) :- !.
ir_stmt_anchor(break(_), break) :- !.
ir_stmt_anchor(continue(_), continue) :- !.
ir_stmt_anchor(goto(_, _), goto) :- !.
ir_stmt_anchor(try(_, _, _), try) :- !.
ir_stmt_anchor(defer(_, _, _), defer) :- !.
ir_stmt_anchor(expr(_, E), A) :- ir_expr_anchor(E, A), !.
ir_dbg_src_name(N) :- \+ sub_atom(N, 0, 1, _, '$'), \+ sub_atom(N, _, _, _, '.').
%% a comparison at its operator (0.225), where clang 21's line table has the branch's condition -- clang 18's has both the
%% operator and the first name, so the operator is in either
ir_cond_anchor(bin(Op, _, _), Op) :- memberchk(Op, ['<', '>', '<=', '>=', '==', '!=']).
ir_expr_anchor(id(N), N) :- atom(N), ir_dbg_src_name(N), !.
ir_expr_anchor(call(F, As), A) :- !, ( ir_expr_anchor(F, A0) -> A = A0 ; As = [X|_], ( X = addr(Y) -> true ; Y = X ), ir_expr_anchor(Y, A) ).   % a method's call: its object, the first argument
ir_expr_anchor(assign(Op, _, _), Op) :- atom(Op), !.   % an assignment at its operator, where clang's store is
ir_expr_anchor(bin(_, X, _), A) :- !, ir_expr_anchor(X, A).
ir_expr_anchor(member(X, _), A) :- !, ir_expr_anchor(X, A).
ir_expr_anchor(arrow(X, _), A) :- !, ir_expr_anchor(X, A).
ir_expr_anchor(index(X, _), A) :- !, ir_expr_anchor(X, A).
ir_expr_anchor(postinc(X), A) :- !, ir_expr_anchor(X, A).
ir_expr_anchor(postdec(X), A) :- !, ir_expr_anchor(X, A).
ir_expr_anchor(comma(X, _), A) :- !, ir_expr_anchor(X, A).
ir_expr_anchor(cond(X, _, _), A) :- !, ir_expr_anchor(X, A).
ir_expr_anchor(cast(_, X), A) :- !, ir_expr_anchor(X, A).
ir_expr_anchor(ccast(_, _, X), A) :- !, ir_expr_anchor(X, A).
ir_expr_anchor(preinc(_), '++') :- !.
ir_expr_anchor(predec(_), '--') :- !.
ir_expr_anchor(deref(_), '*') :- !.
ir_expr_anchor(delete(_), delete) :- !.
%% AN EXPRESSION'S OWN COLUMN (`-g', 0.242). clang gives each expression a location of its own -- a name at itself, an operator at
%% its operator, a call at its callee's first token, a member at the member's name, an index at its base's, a conditional at its
%% condition's first token, a cast at its parenthesis -- and an instruction has the location of the innermost expression being
%% emitted; 0.161 gave every instruction of a statement the statement's column. Each statement of a function described in the
%% unit's file (`!3') is aligned with the tokens of its text: the debug file's lines, lexed once a build with their columns in
%% bytes (ir_xtoks_ready/0), from the token after the statement before it on the statement's own line (`'$ir_xcur'',
%% ir_xstmt_frame/2). Each node of its expressions gets its line and column, kept in a frame of Node-n(Position, Begin, Kids)
%% pairs (`'$ir_xstack''); ir_expr/4, ir_lval/4 and ir_cond/2 take their node from the top frame -- the first pair whose node is
%% ==, used up -- set its line and column for what they emit, and give the parent's back after (ir_xenter/2, ir_xleave/1). A node
%% the lowering made has no pair and leaves them as they are. A statement whose text does not align -- a macro's expansion, a
%% form the desugaring made -- keeps 0.161's column for every instruction.
ir_xbegin(L) :- nb_setval('$ir_xstart', none),
    (   nb_current('$ir_dbg_sp', sp(_, _)), nb_current('$ir_dbg_file', '!3'), integer(L), L > 0, ir_xtoks_ready
    ->  nb_setval('$ir_xcols', on), nb_setval('$ir_xcur', p(L, 0)), nb_setval('$ir_xstack', []), nb_setval('$ir_xmiss', 0)
    ;   nb_setval('$ir_xcols', off) ).
ir_xenter(E, s(L0, C0, P)) :- nb_getval('$ir_line', L0), ( nb_current('$ir_col', C0) -> true ; C0 = 1 ),
    (   nb_getval('$ir_xstack', [Top|Rest]), ( ir_xtake(Top, E, Top1, N) -> true ; ir_xlazy(Top, E, Top1, N) )
    ->  N = n(X, _, Kids), nb_setval('$ir_xstack', [Kids, Top1|Rest]), ( X = x(L, C) -> nb_setval('$ir_line', L), nb_setval('$ir_col', C) ; true ), P = yes
    ;   P = no ).
ir_xleave(s(L0, C0, P)) :- nb_setval('$ir_line', L0), nb_setval('$ir_col', C0), ( P == yes, nb_getval('$ir_xstack', [_|St]) -> nb_setval('$ir_xstack', St) ; true ).
ir_xtake([K-N|Ps], E, Ps, N) :- K == E, !.
ir_xtake([P|Ps], E, [P|Ps1], N) :- ir_xtake(Ps, E, Ps1, N).
%% a do-while's condition is aligned as it is lowered: its text comes after the body's
ir_xlazy(Top, E, Top1, N) :- ir_xtake(Top, do_cond(E), Top1, _), nb_getval('$ir_xcur', P0), ir_xseek(P0, while, 12, P1),
    ir_xp(P1, '(', P2), ir_xa(E, P2, P3, N), ir_xp(P3, ')', P4), nb_setval('$ir_xcur', P4).
%% a declarator's own column for its store, as clang's (ir_locals/2), and a for's init's first token for the branch after it
ir_xvar(N) :- ir_xkey('$var'(N)).
ir_xkey(K) :-
    (   nb_current('$ir_xcols', on), nb_getval('$ir_xstack', [Top|Rest]), ir_xtake(Top, K, Top1, n(x(L, C), _, _))
    ->  nb_setval('$ir_xstack', [Top1|Rest]), nb_setval('$ir_line', L), nb_setval('$ir_col', C)
    ;   true ).
%% the statement's frame: its expressions aligned from the cursor, at a token of its own line
ir_xstmt_frame(S, F) :-
    (   compound(S), arg(1, S, L), integer(L), L > 0, nb_getval('$ir_xcur', P0), ir_xfrom(P0, L, P1), ir_xstmt_at(S, P1, L, P, F0)
    ->  F = F0, nb_setval('$ir_xcur', P), ( S = expr(_, _), F0 = [_-n(_, B, _)], \+ ccl_lang(cpp) -> nb_setval('$ir_xstart', B) ; nb_setval('$ir_xstart', none) )
    ;   F = [], nb_setval('$ir_xstart', none), ( compound(S), arg(1, S, L1), integer(L1), L1 > 0, nb_current('$ir_xmiss', M) -> M1 is M + 1, nb_setval('$ir_xmiss', M1) ; true ) ).
%% THE END OF A BLOCK (clang ends its lexical block at the closing brace, and what follows the block -- a loop's branch, a
%% destructor, a function's last `ret' -- has the brace's place): the `}' after the cursor, taken where every statement of
%% the block aligned, so the cursor stands after the block's last one
ir_xblock_begin(K) :- ( nb_current('$ir_xcols', on), \+ ccl_lang(cpp), nb_current('$ir_xmiss', K0) -> K = K0 ; K = none ).
ir_xblock_end(K, Is) :-
    (   K \== none, nb_current('$ir_xcols', on), ( ir_xblock_close(Is, E) -> true ; E = none ),
        (   nb_current('$ir_xmiss', K), nb_getval('$ir_xcur', P0), ir_xclose(P0, 0, 64, x(L, C), P), ( E == none ; L =:= E )
        ->  nb_setval('$ir_xcur', P)
        ;   E \== none, atom_concat('$ir_xl:', E, KE), nb_current(KE, Ts), findall(x(E, C0), member(x(E, C0, punct, '}'), Ts), [x(L, C)])   % ... else the one `}' of its closing line
        )
    ->  nb_setval('$ir_line', L), nb_setval('$ir_col', C)
    ;   true ).
%% the line of a block's `}' as the reader noted it, by its first statement's line (b(First, Close), ccl_note_scope_end/2)
ir_xblock_close(Is, E) :- member(I, Is), compound(I), arg(1, I, L1), integer(L1), L1 > 0, !, nb_current('$ccl_scope_ends', Es), memberchk(b(L1, E), Es).
ir_xclose(P0, D, Max, X, P) :- Max > 0, ir_xnext(P0, x(L, C, K, T), P1), Max1 is Max - 1,
    (   K == punct, T == '}', D =:= 0 -> X = x(L, C), P = P1
    ;   K == punct, memberchk(T, ['(', '[', '{']) -> D1 is D + 1, ir_xclose(P1, D1, Max1, X, P)
    ;   K == punct, memberchk(T, [')', ']', '}']) -> D > 0, D1 is D - 1, ir_xclose(P1, D1, Max1, X, P)
    ;   ir_xclose(P1, D, Max1, X, P) ).
ir_xfrom(p(L0, I), L, P) :- ( L0 < L -> P = p(L, 0) ; P = p(L0, I) ).
ir_xstmt_at(S, P0, L, P, F) :- ir_xnext(P0, x(L1, _, _, _), P1), L1 =< L, ( L1 =:= L, ir_xstmt(S, P0, P, F) -> true ; ir_xstmt_at(S, P1, L, P, F) ).
ir_xstmt(expr(_, E), P0, P, [E-N]) :- ir_xa(E, P0, P1, N), ir_xp(P1, ';', P).
ir_xstmt(return(_, E), P0, P, [E-N]) :- ir_xp(P0, return, P1), ir_xa(E, P1, P2, N), ir_xp(P2, ';', P).
ir_xstmt(return(_), P0, P, []) :- ir_xp(P0, return, P1), ir_xp(P1, ';', P).
ir_xstmt(declaration(_, Sto, _, Vs), P0, P, F) :- Sto \== static, ir_xvars(Vs, P0, P1, F), ir_xp(P1, ';', P).
ir_xstmt(if(_, C, _, _), P0, P, [C-N]) :- ir_xp(P0, if, P1), ir_xparen(C, P1, P, N).
ir_xstmt(while(_, C, _), P0, P, [C-N]) :- ir_xp(P0, while, P1), ir_xparen(C, P1, P, N).
ir_xstmt(switch(_, E, _), P0, P, [E-N]) :- ir_xp(P0, switch, P1), ir_xparen(E, P1, P, N).
ir_xstmt(do(_, _, C), P0, P, [do_cond(C)-none]) :- ir_xp(P0, do, P).
ir_xstmt(for(_, I, C, St, _), P0, P, F) :- ir_xp(P0, for, P1), ir_xp(P1, '(', P2), ( I \== none, \+ ccl_lang(cpp), ir_xnext(P2, x(Li, Ci, _, _), _) -> F0 = [for_init-n(x(Li, Ci), x(Li, Ci), [])] ; F0 = [] ),
    ir_xfor_init(I, P2, P3, F1), ir_xopt(C, ';', P3, P4, F2), ir_xopt(St, ')', P4, P, F3), append([F0, F1, F2, F3], F).
ir_xstmt(case(_, _, _), P0, P, []) :- ir_xp(P0, case, P1), ir_xto(P1, ':', P2), ir_xp(P2, ':', P).
ir_xstmt(default(_, _), P0, P, []) :- ir_xp(P0, default, P1), ir_xp(P1, ':', P).
ir_xstmt(break(_), P0, P, []) :- ir_xp(P0, break, P1), ir_xp(P1, ';', P).
ir_xstmt(continue(_), P0, P, []) :- ir_xp(P0, continue, P1), ir_xp(P1, ';', P).
ir_xparen(E, P0, P, N) :- ir_xp(P0, '(', P1), ir_xa(E, P1, P2, N), ir_xp(P2, ')', P).
ir_xfor_init(none, P0, P, []) :- !, ir_xp(P0, ';', P).
ir_xfor_init(decl(_, Vs), P0, P, F) :- !, ir_xvars(Vs, P0, P1, F), ir_xp(P1, ';', P).
ir_xfor_init(E, P0, P, [E-N]) :- ir_xa(E, P0, P1, N), ir_xp(P1, ';', P).
ir_xopt(none, Close, P0, P, []) :- !, ir_xp(P0, Close, P).
ir_xopt(E, Close, P0, P, [E-N]) :- ir_xa(E, P0, P1, N), ir_xp(P1, Close, P).
%% a declaration's declarators: each name found in its order (`'$var'(Name)' its column), and its initializer aligned after `='
ir_xvars([], P, P, []).
ir_xvars([var(N, _, I)|Vs], P0, P, ['$var'(N)-n(X, X, [])|F]) :- atom(N), ir_xseek_id(P0, N, 24, X, P1),
    (   I == none -> P2 = P1, F = F1
    ;   ir_xto(P1, '=', Pe), ir_xp(Pe, '=', Pq),
        (   I = init(_) -> ir_xp(Pq, '{', Pb), ir_xskip(Pb, ['}'], 2000, P2), F = F1
        ;   ir_xa(I, Pq, P2, NI), F = [I-NI|F1] ) ),
    ir_xvars(Vs, P2, P, F1).
%% the alignment of an expression with the tokens from P0 on: N = n(Position, Begin, [Kid-KN ...]), each position x(Line, Column)
ir_xa(E, P0, P, N) :- ir_xa0(E, P0, P, N0), N0 = n(_, B, Ks), ( ( E = cast(_, _) ; ir_xconst(E) ) -> N = n(none, B, Ks) ; N = N0 ).
ir_xa0(E, P0, P, N) :- ir_xa_(E, P0, P, N).
ir_xa0(E, P0, P, n(X, x(L, C), Ks)) :- ir_xnext(P0, x(L, C, punct, '('), P1), ir_xa0(E, P1, P2, n(X, _, Ks)), ir_xp(P2, ')', P).   % parenthesized: the inner's position, its parenthesis its first token
%% a value clang's builder folds -- literals, enumerators, `sizeof' and the operators over them -- emits no instruction there, so it
%% has no column of its own: the instructions this lowering makes of it take the parent's (`sizeof x + sizeof(int)' an `add i64 4, 4')
ir_xconst(E) :- \+ compound(E), !.
ir_xconst(id(N)) :- !, atom(N), \+ ir_lookup(N, _), catch(ccl_enum_value(N, _), _, fail).
ir_xconst(E) :- functor(E, F, 1), ir_xlit(F, _), !.
ir_xconst(sizeof(_)) :- !.
ir_xconst(sizeof_type(_)) :- !.
ir_xconst(cast(_, A)) :- !, ir_xconst(A).
ir_xconst(bin(_, A, B)) :- !, ir_xconst(A), ir_xconst(B).
ir_xconst(cond(Q, A, B)) :- !, ir_xconst(Q), ir_xconst(A), ir_xconst(B).
ir_xconst(E) :- ir_xprefix(E, Op, A), memberchk(Op, ['-', '+', '!', '~']), !, ir_xconst(A).
ir_xa_(id(N), P0, P, n(X, B, [])) :- !, atom(N), ir_xqual(P0, P1, B0), ir_xnext(P1, x(L, C, id, N), P), X = x(L, C), ( B0 == none -> B = X ; B = B0 ).
ir_xa_(bin(Op, A, B), P0, P, n(x(L, C), BA, [A-NA, B-NB])) :- !, ir_xa(A, P0, P1, NA), NA = n(_, BA, _), ir_xnext(P1, x(L, C, punct, Op), P2), ir_xa(B, P2, P, NB).
ir_xa_(assign(Op, A, B), P0, P, n(x(L, C), BA, [A-NA, B-NB])) :- !, ir_xa(A, P0, P1, NA), NA = n(_, BA, _), ir_xnext(P1, x(L, C, punct, Op), P2), ir_xa(B, P2, P, NB).
ir_xa_(call(F, As), P0, P, n(BF, BF, [F-NF|Ks])) :- !, is_list(As), ir_xa(F, P0, P1, NF), NF = n(_, BF, _), ir_xp(P1, '(', P2), ir_xargs(As, P2, P3, Ks), ir_xp(P3, ')', P).
ir_xa_(member(E, F), P0, P, n(x(L, C), BE, [E-NE])) :- !, atom(F), ir_xa(E, P0, P1, NE), NE = n(_, BE, _), ir_xp(P1, '.', P2), ir_xnext(P2, x(L, C, id, F), P).
ir_xa_(arrow(E, F), P0, P, n(x(L, C), BE, [E-NE])) :- !, atom(F), ir_xa(E, P0, P1, NE), NE = n(_, BE, _), ir_xp(P1, '->', P2), ir_xnext(P2, x(L, C, id, F), P).
ir_xa_(index(A, I), P0, P, n(BA, BA, [A-NA, I-NI])) :- !, ir_xa(A, P0, P1, NA), NA = n(_, BA, _), ir_xp(P1, '[', P2), ir_xa(I, P2, P3, NI), ir_xp(P3, ']', P).
ir_xa_(cond(Q, A, B), P0, P, n(BQ, BQ, [Q-NQ, A-NA, B-NB])) :- !, ir_xa(Q, P0, P1, NQ), NQ = n(_, BQ, _), ir_xp(P1, '?', P2), ir_xa(A, P2, P3, NA), ir_xp(P3, ':', P4), ir_xa(B, P4, P, NB).
ir_xa_(comma(A, B), P0, P, n(x(L, C), BA, [A-NA, B-NB])) :- !, ir_xa(A, P0, P1, NA), NA = n(_, BA, _), ir_xnext(P1, x(L, C, punct, ','), P2), ir_xa(B, P2, P, NB).
ir_xa_(cast(_, E), P0, P, n(X, X, [E-NE])) :- ir_xnext(P0, x(L, C, punct, '('), P1), X = x(L, C), ir_xskip(P1, [')'], 200, P2), ir_xa(E, P2, P, NE), !.
ir_xa_(cast(_, E), P0, P, n(X, B, [E-NE])) :- !, ir_xa(E, P0, P, NE), NE = n(X, B, _).   % a cast the text does not spell: its operand's place
ir_xa_(sizeof(E), P0, P, n(X, X, [])) :- !, ir_xnext(P0, x(L, C, id, sizeof), P1), X = x(L, C), ( ir_xp(P1, '(', P2), ir_xskip(P2, [')'], 200, P3) -> P = P3 ; ir_xa(E, P1, P, _) ).
ir_xa_(sizeof_type(_), P0, P, n(X, X, [])) :- !, ir_xnext(P0, x(L, C, id, sizeof), P1), X = x(L, C), ir_xp(P1, '(', P2), ir_xskip(P2, [')'], 200, P).
ir_xa_(E, P0, P, n(X, X, [A-NA])) :- ir_xprefix(E, Op, A), !, ir_xnext(P0, x(L, C, punct, Op), P1), X = x(L, C), ir_xa(A, P1, P, NA).
ir_xa_(E, P0, P, n(x(L, C), BA, [A-NA])) :- ir_xpostfix(E, Op, A), !, ir_xa(A, P0, P1, NA), NA = n(_, BA, _), ir_xnext(P1, x(L, C, punct, Op), P).
ir_xa_(E, P0, P, n(X, X, [])) :- compound(E), functor(E, F, 1), ir_xlit(F, K), !, ir_xlit_tok(K, E, P0, P, X).
%% `std::', `::', `ns::inner::' before a name, its first token kept
ir_xqual(P0, P, B) :- ( ir_xnext(P0, x(L, C, K, T), P1), ( K == id, ir_xp(P1, '::', P2) ; K == punct, T == '::', P2 = P1 ) -> ir_xqual(P2, P, _), B = x(L, C) ; P = P0, B = none ).
ir_xargs([], P, P, []).
ir_xargs([A|As], P0, P, [A-N|Ks]) :- ir_xa(A, P0, P1, N), ( As == [] -> P2 = P1 ; ir_xp(P1, ',', P2) ), ir_xargs(As, P2, P, Ks).
ir_xprefix(deref(A), '*', A).    ir_xprefix(addr(A), '&', A).     ir_xprefix(neg(A), '-', A).      ir_xprefix(pos(A), '+', A).
ir_xprefix(not(A), '!', A).      ir_xprefix(bitnot(A), '~', A).   ir_xprefix(preinc(A), '++', A).  ir_xprefix(predec(A), '--', A).
ir_xpostfix(postinc(A), '++', A).  ir_xpostfix(postdec(A), '--', A).
ir_xlit(int, num).   ir_xlit(uint, num).   ir_xlit(long, num).   ir_xlit(ulong, num).   ir_xlit(float, num).   ir_xlit(ldbl, num).
ir_xlit(wb, num).    ir_xlit(uwb, num).    ir_xlit(imag, num).   ir_xlit(imagf, num).   ir_xlit(imagl, num).
ir_xlit(chr, chr).   ir_xlit(wchr, chr).   ir_xlit(u16chr, chr). ir_xlit(u32chr, chr).  ir_xlit(u8chr, chr).
ir_xlit(str, str).   ir_xlit(wstr, str).   ir_xlit(u16str, str). ir_xlit(u32str, str).  ir_xlit(u8str, str).  ir_xlit(bool, bool).
ir_xlit_tok(num, _, P0, P, x(L, C)) :- ir_xnext(P0, x(L, C, K, T), P1), ( K == num -> P = P1 ; K == punct, T == '-', ir_xnext(P1, x(_, _, num, _), P) ).
ir_xlit_tok(chr, _, P0, P, x(L, C)) :- ir_xnext(P0, x(L, C, chr, _), P).
ir_xlit_tok(str, _, P0, P, x(L, C)) :- ir_xnext(P0, x(L, C, str, _), P1), ir_xstrs(P1, P).
ir_xlit_tok(bool, bool(V), P0, P, x(L, C)) :- ir_xnext(P0, x(L, C, id, T), P), ( ( V == true ; V == 1 ) -> T == true ; T == false ), !.
ir_xstrs(P0, P) :- ( ir_xnext(P0, x(_, _, str, _), P1) -> ir_xstrs(P1, P) ; P = P0 ).
%% the token at P and the place after it, a line's end crossed to the next line's first token
ir_xnext(p(L, I), T, P) :- atom_concat('$ir_xl:', L, K), nb_current(K, Ts), ir_xnth(I, Ts, T0), !, T = T0, I1 is I + 1, P = p(L, I1).
ir_xnext(p(L, _), T, P) :- nb_current('$ir_xmax', M), L < M, L1 is L + 1, ir_xnext(p(L1, 0), T, P).
ir_xnth(0, [T|_], T) :- !.
ir_xnth(I, [_|Ts], T) :- I1 is I - 1, ir_xnth(I1, Ts, T).
ir_xp(P0, A, P) :- ir_xnext(P0, x(_, _, K, T), P), T == A, K \== str, K \== chr.
%% the place after the next A within Max tokens; the place of name N (a declarator's) before a `;'
ir_xseek(P0, A, Max, P) :- Max > 0, ir_xnext(P0, x(_, _, K, T), P1), ( T == A, K \== str, K \== chr -> P = P1 ; Max1 is Max - 1, ir_xseek(P1, A, Max1, P) ).
ir_xseek_id(P0, N, Max, X, P) :- Max > 0, ir_xnext(P0, x(L, C, K, T), P1), ( K == id, T == N -> X = x(L, C), P = P1 ; \+ ( K == punct, T == ';' ), Max1 is Max - 1, ir_xseek_id(P1, N, Max1, X, P) ).
%% the place of the next A outside brackets, never past a `;' or a `,' there
ir_xto(P0, A, P) :- ir_xto_(P0, A, 0, 200, P).
ir_xto_(P0, A, D, Max, P) :- Max > 0, ir_xnext(P0, x(_, _, K, T), P1), Max1 is Max - 1,
    (   K == punct, D =:= 0, T == A -> P = P0
    ;   K == punct, D =:= 0, ( T == ';' ; T == ',' ) -> fail
    ;   K == punct, memberchk(T, ['(', '[', '{']) -> D1 is D + 1, ir_xto_(P1, A, D1, Max1, P)
    ;   K == punct, memberchk(T, [')', ']', '}']), D > 0 -> D1 is D - 1, ir_xto_(P1, A, D1, Max1, P)
    ;   ir_xto_(P1, A, D, Max1, P) ).
%% the place after the bracket that closes a group, the closers awaited innermost first
ir_xskip(P0, [C|Cs], Max, P) :- Max > 0, ir_xnext(P0, x(_, _, K, T), P1), Max1 is Max - 1,
    (   K == punct, T == C -> ( Cs == [] -> P = P1 ; ir_xskip(P1, Cs, Max1, P) )
    ;   K == punct, ir_xopen(T, C2) -> ir_xskip(P1, [C2, C|Cs], Max1, P)
    ;   ir_xskip(P1, [C|Cs], Max1, P) ).
ir_xopen('(', ')').  ir_xopen('[', ']').  ir_xopen('{', '}').
%% THE DEBUG FILE'S TOKENS, once a build: `'$ir_xl:Line'' = [x(Line, Column, Kind, Text) ...], a column in bytes from 1, as
%% clang counts; Kind id, num, str, chr or punct; a comment, `//' or `/* */' across lines, is no token
ir_xtoks_ready :- ir_dbg_on(F), ( nb_current('$ir_xtoked', F) -> true ; ir_xtokenize(F) ).
ir_xtokenize(F) :- nb_setval('$ir_xtoked', F), ( nb_current('$ir_dbg_srcf', F) -> true ; ir_dbg_load_src(F) ), ir_xlines(1, out).
ir_xlines(N, St) :- atom_concat('$ir_dbg_l:', N, K),
    (   nb_current(K, Text) -> atom_codes(Text, Cs), ir_xlex(Cs, 1, N, St, St1, Ts), atom_concat('$ir_xl:', N, KT), nb_setval(KT, Ts), N1 is N + 1, ir_xlines(N1, St1)
    ;   M is N - 1, nb_setval('$ir_xmax', M) ).
ir_xlex([], _, _, St, St, []) :- !.
ir_xlex(Cs, C, L, cmt, St, Ts) :- !, ( ir_xcmt_end(Cs, C, Cs1, C1) -> ir_xlex(Cs1, C1, L, out, St, Ts) ; St = cmt, Ts = [] ).
ir_xlex([K|Cs], C, L, out, St, Ts) :- memberchk(K, [32, 9, 13, 12, 11]), !, C1 is C + 1, ir_xlex(Cs, C1, L, out, St, Ts).
ir_xlex([47, 47|_], _, _, out, out, []) :- !.
ir_xlex([47, 42|Cs], C, L, out, St, Ts) :- !, C1 is C + 2, ir_xlex(Cs, C1, L, cmt, St, Ts).
ir_xlex(Cs, C, L, out, St, [x(L, C, Kind, A)|Ts]) :- ir_xtok(Cs, Kind, Tok, Rest), !, atom_codes(A, Tok), ir_xbytes(Tok, C, C1), ir_xlex(Rest, C1, L, out, St, Ts).
ir_xlex([K|Cs], C, L, out, St, Ts) :- ir_xbytes([K], C, C1), ir_xlex(Cs, C1, L, out, St, Ts).   % a character no token starts with
ir_xcmt_end([42, 47|Cs], C, Cs, C1) :- !, C1 is C + 2.
ir_xcmt_end([K|Cs], C, Cs1, C1) :- ir_xbytes([K], C, C0), ir_xcmt_end(Cs, C0, Cs1, C1).
ir_xbytes([], C, C).
ir_xbytes([K|Ks], C0, C) :- ( K < 128 -> C1 is C0 + 1 ; K < 2048 -> C1 is C0 + 2 ; K < 65536 -> C1 is C0 + 3 ; C1 is C0 + 4 ), ir_xbytes(Ks, C1, C).
ir_xtok([K|Cs], Kind, Tok, Rest) :- ir_xid_start(K), !, ir_xid_rest(Cs, Is, R0), Id = [K|Is],
    (   R0 = [Q|_], ( Q =:= 34 ; Q =:= 39 ), memberchk(Id, [[76], [117], [85], [117, 56]]) -> ir_xquoted(R0, Kind, Lit, Rest), append(Id, Lit, Tok)   % L"", u'', U"", u8""
    ;   Kind = id, Tok = Id, Rest = R0 ).
ir_xtok([K|Cs], num, [K|Ns], Rest) :- ( ir_xdigit(K) ; K =:= 46, Cs = [D|_], ir_xdigit(D) ), !, ir_xnum(Cs, Ns, Rest).
ir_xtok([Q|Cs], Kind, Tok, Rest) :- ( Q =:= 34 ; Q =:= 39 ), !, ir_xquoted([Q|Cs], Kind, Tok, Rest).
ir_xtok(Cs, punct, P, Rest) :- ir_xpunct(P), append(P, Rest, Cs), !.
ir_xid_start(K) :- ( K >= 97, K =< 122 ; K >= 65, K =< 90 ; K =:= 95 ; K =:= 36 ; K >= 128 ), !.
ir_xid_rest([K|Cs], [K|Is], R) :- ( ir_xid_start(K) ; ir_xdigit(K) ), !, ir_xid_rest(Cs, Is, R).
ir_xid_rest(R, [], R).
ir_xdigit(K) :- K >= 48, K =< 57.
ir_xnum([K, S|Cs], [K, S|Ns], R) :- memberchk(K, [101, 69, 112, 80]), ( S =:= 43 ; S =:= 45 ), !, ir_xnum(Cs, Ns, R).   % e+ p-
ir_xnum([K|Cs], [K|Ns], R) :- ( ir_xid_start(K) ; ir_xdigit(K) ; K =:= 46 ; K =:= 39, Cs = [D|_], ( ir_xdigit(D) ; ir_xid_start(D) ) ), !, ir_xnum(Cs, Ns, R).
ir_xnum(R, [], R).
ir_xquoted([Q|Cs], Kind, [Q|Body], Rest) :- ( Q =:= 34 -> Kind = str ; Kind = chr ), ir_xquoted_(Cs, Q, Body, Rest).
ir_xquoted_([], _, [], []).
ir_xquoted_([92, K|Cs], Q, [92, K|Bs], R) :- !, ir_xquoted_(Cs, Q, Bs, R).
ir_xquoted_([Q|Cs], Q, [Q], Cs) :- !.
ir_xquoted_([K|Cs], Q, [K|Bs], R) :- ir_xquoted_(Cs, Q, Bs, R).
ir_xpunct(P) :- member(A, ['%:%:', '...', '<<=', '>>=', '->', '++', '--', '<<', '>>', '<=', '>=', '==', '!=', '&&', '||', '*=', '/=', '%=', '+=', '-=', '&=', '^=', '|=', '##', '::', '<:', ':>', '<%', '%>', '%:']), atom_codes(A, P).
ir_xpunct([K]) :- member(K, [40, 41, 91, 93, 123, 125, 46, 38, 42, 43, 45, 126, 33, 47, 37, 60, 62, 94, 124, 63, 58, 59, 61, 44, 35]).
%% a function's subprogram: its name as the source spells it (C++'s qualified name, cpp_dbg_fn_name/2; this compiler's own
%% symbol is the ELF symbol's), its line, its type (the result and the parameters' types), the one file
ir_dbg_begin(Name, Line, Ret, Params, Att) :-
    (   ir_dbg_on(_), \+ catch(cpp_library_function(Name), _, fail)
    ->  ( integer(Line), Line > 0 -> L = Line ; L = 0 ),
        ir_dbg_fn_scope(Name, Src, Scope), ir_dbg_escape(Src, EN),
        ( ir_dbg_full -> ir_dbg_fn_type(Ret, Params, FT) ; FT = '!4' ), ir_dbg_def_file(Name, FRef), nb_setval('$ir_dbg_file', FRef), ir_dbg_next(SP),
        atomic_list_concat(['!', SP, ' = distinct !DISubprogram(name: "', EN, '", scope: ', Scope, ', file: ', FRef, ', line: ', L, ', type: ', FT, ', scopeLine: ', L, ', flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0)'], T),
        ir_dbg_md(T), nb_setval('$ir_dbg_sp', sp(SP, L)), nb_setval('$ir_dbg_locs', []), nb_setval('$ir_dbg_scopes', []), nb_setval('$ir_dbg_top', yes), atom_concat(' !dbg !', SP, Att)
    ;   nb_setval('$ir_dbg_sp', none), Att = '' ).
%% THE FILE A DEFINITION IS DESCRIBED IN: its header's, where a header defines it ('$ir_hfile'/2, ir_header_defs/2; 0.213),
%% a `DIFile' made once for each header -- else the unit's, !3; a header's function was described at its header's line in
%% the unit's file, its blocks and its variables with it
ir_dbg_def_file(N, FRef) :- ( atom(N), catch('$ir_hfile'(N, P), _, fail) -> ir_dbg_hfile(P, FRef) ; FRef = '!3' ).
ir_dbg_hfile(P, FRef) :- nb_getval('$ir_dbg_hfiles', Fs),
    (   memberchk(P-FRef, Fs) -> true
    ;   ir_dbg_next(K), atom_concat('!', K, FRef), ir_dbg_dir_base(P, Dir, Base), ir_dbg_escape(Base, EB), ir_dbg_escape(Dir, ED),
        atomic_list_concat([FRef, ' = !DIFile(filename: "', EB, '", directory: "', ED, '")'], T), ir_dbg_md(T), nb_setval('$ir_dbg_hfiles', [P-FRef|Fs]) ).
%% a path's directory and its last name: `.' the directory of a bare name, `/' of a name at the root
ir_dbg_dir_base(F, Dir, Base) :-
    ( sub_atom(F, B, 1, _, '/'), \+ ( sub_atom(F, B2, 1, _, '/'), B2 > B ) -> sub_atom(F, 0, B, _, Dir0), B1 is B + 1, sub_atom(F, B1, _, 0, Base) ; Dir0 = '.', Base = F ),
    ( Dir0 == '' -> Dir = '/' ; Dir = Dir0 ).
%% ... in C++ a method's scope is its class and its name the member's, a free function's scope its namespace (cpp_dbg_fn/2)
ir_dbg_fn_scope(Name, Src, Scope) :-
    (   ccl_lang(cpp), catch(cpp_dbg_fn(Name, D), _, fail)
    ->  (   D = member(C, Src), ir_dbg_class_ref(C, Scope) -> true
        ;   D = free(P, Src) -> ir_dbg_ns_ref(P, '!3', Scope)
        ;   Src = Name, Scope = '!3' )
    ;   Src = Name, Scope = '!3' ).
%% the type of a function: its result (`null' for void) and its parameters' types
ir_dbg_fn_type(Ret, Params, FT) :-
    findall(R, ( member(P, [param(Ret, '$ret')|Params]), arg(1, P, PT), ( catch(ir_dbg_type(PT, R0), _, fail) -> R = R0 ; R = null ) ), Rs0),
    ( Rs0 = [_|_] -> Rs = Rs0 ; Rs = [null] ), atomic_list_concat(Rs, ', ', RJ), ir_dbg_next(K),
    atomic_list_concat(['!', K, ' = !DISubroutineType(types: !{', RJ, '})'], T), ir_dbg_md(T), atom_concat('!', K, FT).
%% THE LEXICAL BLOCKS (0.130): a block of statements is a `DILexicalBlock' inside the scope around it, which its variables and
%% its instructions' locations name -- but the function's own body, whose scope is the subprogram ('$ir_dbg_top')
ir_dbg_scope(SP, Sc) :- ( nb_getval('$ir_dbg_scopes', [Sc0|_]) -> Sc = Sc0 ; Sc = SP ).
ir_dbg_block_enter(Is) :-
    (   nb_getval('$ir_dbg_sp', sp(SP, L0))
    ->  nb_getval('$ir_dbg_scopes', Ss),
        (   nb_getval('$ir_dbg_top', yes) -> nb_setval('$ir_dbg_top', no), nb_setval('$ir_dbg_scopes', [SP|Ss])
        ;   ( ir_dbg_first_line(Is, L) -> true ; nb_getval('$ir_line', L1), ( integer(L1), L1 > 0 -> L = L1 ; L = L0 ) ),
            ir_dbg_scope(SP, P), ir_dbg_next(B), nb_getval('$ir_dbg_file', FRef),
            atomic_list_concat(['!', B, ' = distinct !DILexicalBlock(scope: !', P, ', file: ', FRef, ', line: ', L, ', column: 1)'], T), ir_dbg_md(T),
            nb_setval('$ir_dbg_scopes', [B|Ss]) )
    ;   true ).
ir_dbg_block_leave :- ( nb_getval('$ir_dbg_sp', sp(_, _)), nb_getval('$ir_dbg_scopes', [_|Ss]) -> nb_setval('$ir_dbg_scopes', Ss) ; true ).
ir_dbg_first_line([S|_], L) :- compound(S), arg(1, S, L), integer(L), L > 0, !.
ir_dbg_first_line([_|Ss], L) :- ir_dbg_first_line(Ss, L).
ir_dbg_escape(N, E) :- atom_codes(N, Cs), ir_dbg_esc(Cs, Es), atom_codes(E, Es).
ir_dbg_esc([], []).
ir_dbg_esc([C|Cs], Es) :- ( ( C =:= 34 ; C =:= 92 ) -> Es = [92, C|Es1] ; Es = [C|Es1] ), ir_dbg_esc(Cs, Es1).
%% THE VARIABLES (0.130): every named local and parameter of a function with a subprogram is a `DILocalVariable' of the scope it
%% is declared in, declared at its place by `llvm.dbg.declare' (ir_local/3, which every local and parameter passes through; a
%% parameter carries its number, `this' the flags of the object pointer); every global the program defines is a
%% `DIGlobalVariableExpression' on its definition, which the compile unit lists, and a static local one in its function's
%% scope. A name the compiler made (`$tmp1', `$ret') is not described. The declaration has the variable's line (a parameter's,
%% the function's), its own location even in the prologue.
ir_dbg_var(_, _, Addr) :- sub_atom(Addr, 0, 1, _, '@'), !.                  % a static local: described as a global (ir_dbg_static_local)
ir_dbg_var(N, T, Addr) :-
    (   nb_getval('$ir_dbg_sp', sp(SP, L0)), ir_dbg_full, atom(N), \+ sub_atom(N, 0, 1, _, '$'), catch(ir_dbg_type(T, TI), _, fail)
    ->  nb_getval('$ir_line', L1), ( integer(L1), L1 > 0 -> L = L1 ; L = L0 ),
        ( nb_getval('$ir_dbg_args', As), memberchk(N-K, As) -> atomic_list_concat([', arg: ', K], ArgT) ; ArgT = '' ),
        ( N == this -> FlT = ', flags: DIFlagArtificial | DIFlagObjectPointer' ; FlT = '' ),
        ir_dbg_scope(SP, Sc), ir_dbg_next(V), ir_dbg_escape(N, EN), nb_getval('$ir_dbg_file', FRef),
        atomic_list_concat(['!', V, ' = !DILocalVariable(name: "', EN, '"', ArgT, ', scope: !', Sc, ', file: ', FRef, ', line: ', L, ', type: ', TI, FlT, ')'], Text), ir_dbg_md(Text),
        ir_dbg_name_col(L, N, C), ir_dbg_loc_at(L, C, Sc, M),
        ir_note_extern('llvm.dbg.declare', raw('declare void @llvm.dbg.declare(metadata, metadata, metadata)')),
        ( ir_terminated(yes) -> ir_label(Lb), ir_emit([Lb, ':']), ir_set_term(no) ; true ),
        ir_emit(['  call void @llvm.dbg.declare(metadata ptr ', Addr, ', metadata !', V, ', metadata !DIExpression()), !dbg !', M])
    ;   true ).
ir_dbg_global(N, T, Att) :-
    (   ir_dbg_on(_), ir_dbg_full, atom(N), \+ sub_atom(N, 0, 1, _, '$'), ir_dbg_global_scope(N, Src, Scope, DeclAtt), catch(ir_dbg_type(T, TI), _, fail)
    ->  (   nb_getval('$ir_dbg_gvars', Gv), memberchk(N-E0, Gv) -> E = E0             % a tentative definition and the definition: one variable
        ;   nb_getval('$ir_gline', L),
            ir_dbg_next(G), ir_dbg_next(E), ir_dbg_escape(Src, EN), ir_dbg_def_file(N, FRef),
            atomic_list_concat(['!', G, ' = distinct !DIGlobalVariable(name: "', EN, '", scope: ', Scope, ', file: ', FRef, ', line: ', L, ', type: ', TI, ', isLocal: false, isDefinition: true', DeclAtt, ')'], GT), ir_dbg_md(GT),
            atomic_list_concat(['!', E, ' = !DIGlobalVariableExpression(var: !', G, ', expr: !DIExpression())'], ET), ir_dbg_md(ET),
            nb_getval('$ir_dbg_globals', Gs), nb_setval('$ir_dbg_globals', [E|Gs]), nb_getval('$ir_dbg_gvars', Gv1), nb_setval('$ir_dbg_gvars', [N-E|Gv1]) ),
        atom_concat(', !dbg !', E, Att)
    ;   Att = '' ).
%% ... in C++ a static data member is `Class::name' in its class's namespace (gdb reads `ns::Class::name' so), a namespace's
%% global its name in its namespace, and a global no rule answers (a table, a type's information) is not described
ir_dbg_global_scope(N, N, '!0', '') :- \+ ccl_lang(cpp), !.
ir_dbg_global_scope(N, Src, Scope, DeclAtt) :- catch(cpp_dbg_global(N, D), _, fail),
    (   D = member(C, M), catch(ir_dbg_class_ref(C, _), _, fail), nb_getval('$ir_dbg_smembers', SMs), memberchk(N-SM, SMs)   % A STATIC DATA MEMBER (0.133): its own name in its class's namespace, the declaration the class holds (as clang's)
    ->  catch(cpp_dbg_class_path(C, P, _), _, fail), Src = M, ir_dbg_ns_ref(P, '!0', Scope), atomic_list_concat([', declaration: !', SM], DeclAtt)
    ;   D = member(C, M) -> catch(cpp_dbg_class_path(C, P, Chain), _, fail), append(Chain, [M], Ss), atomic_list_concat(Ss, '::', Src), ir_dbg_ns_ref(P, '!0', Scope), DeclAtt = ''
    ;   D = free(P, Src), ir_dbg_ns_ref(P, '!0', Scope), DeclAtt = '' ).
%% a namespace's `DINamespace', made once per path
ir_dbg_ns_ref([], D, D) :- !.
ir_dbg_ns_ref(P, _, Ref) :- nb_getval('$ir_dbg_nss', Ns),
    (   memberchk(P-Ref0, Ns) -> Ref = Ref0
    ;   append(P0, [Last], P), ir_dbg_ns_ref(P0, null, Parent), ir_dbg_next(K), atom_concat('!', K, Ref), ir_dbg_escape(Last, EL),
        (   sub_atom(Last, 0, 11, _, '_GLOBAL__N_') -> atomic_list_concat([Ref, ' = !DINamespace(scope: ', Parent, ')'], T)   % an unnamed namespace has no name (0.192), as clang's has none
        ;   atomic_list_concat([Ref, ' = !DINamespace(name: "', EL, '", scope: ', Parent, ')'], T) ), ir_dbg_md(T),
        nb_getval('$ir_dbg_nss', Ns1), nb_setval('$ir_dbg_nss', [P-Ref|Ns1]) ).
%% a class's type, by its name
ir_dbg_class_ref(C, Ref) :- atom(C), catch(ccl_resolve_type(base([], [typedef(C)]), R), _, fail), R = base(_, [X]), compound(X), functor(X, F, _), memberchk(F, [struct, union]),
    ir_dbg_type(R, Ref), Ref \== null.
%% A STATIC LOCAL'S SCOPE IS ITS FUNCTION'S SUBPROGRAM, in whatever block it is declared (0.294), as clang's is: one in a
%% nested block was a variable of the block's `DILexicalBlock', and LLVM's DWARF writer -- 18's, 21's and 22's, in
%% `DwarfCompileUnit::getOrCreateGlobalVariableDIE' -- met a block that has no DIE yet and died of SIGSEGV, the command
%% with it (`f17.c' of the Ambitious session's twelfth phase: `if (n > 0) { static int count = 0; ... }' with -g)
ir_dbg_static_local(N, T, Att) :-
    (   nb_getval('$ir_dbg_sp', sp(SP, L0)), ir_dbg_full, atom(N), \+ sub_atom(N, 0, 1, _, '$'), catch(ir_dbg_type(T, TI), _, fail)
    ->  nb_getval('$ir_line', L1), ( integer(L1), L1 > 0 -> L = L1 ; L = L0 ), ir_dbg_next(G), ir_dbg_next(E), ir_dbg_escape(N, EN), nb_getval('$ir_dbg_file', FRef),
        atomic_list_concat(['!', G, ' = distinct !DIGlobalVariable(name: "', EN, '", scope: !', SP, ', file: ', FRef, ', line: ', L, ', type: ', TI, ', isLocal: true, isDefinition: true)'], GT), ir_dbg_md(GT),
        atomic_list_concat(['!', E, ' = !DIGlobalVariableExpression(var: !', G, ', expr: !DIExpression())'], ET), ir_dbg_md(ET),
        (   ir_dbg_locals_form(retained) -> nb_getval('$ir_dbg_retained', Rs), nb_setval('$ir_dbg_retained', [SP-E|Rs])
        ;   nb_getval('$ir_dbg_globals', Gs), nb_setval('$ir_dbg_globals', [E|Gs]) ),
        atom_concat(', !dbg !', E, Att)
    ;   Att = '' ).
%% WHERE A STATIC LOCAL'S VARIABLE IS LISTED IS THE EMBEDDED LLVM'S (1.6.21): LLVM 23's verifier takes a function-local
%% variable only in its function's `retainedNodes', as clang 23 lists one, and one in the compile unit's `globals' is
%% `function-local variables are not allowed in a DICompileUnit's global variables list' -- invalid debug info, which it
%% strips from the WHOLE module, every function's lines and variables with it; LLVM 18, 21 and 22 take it only in
%% `globals' and call the other `invalid retained nodes'. So: retained from 23, globals before it
ir_dbg_locals_form(F) :- ir_llvm_major(M), ( M >= 23 -> F = retained ; F = globals ).
%% THE EMBEDDED LLVM'S MAJOR VERSION (1.6.21), where a form of the IR is the LLVM's (ir_dbg_locals_form/1, the result of
%% `llvm.coro.end', ir_coro_end_type/1): library(ccl_llvm)'s, the pins' 23 where no LLVM answers; asked once a process. The
%% IR caches' keys fold it (dr_ir_sig/3, dr_cxx_ir_file/3), so that no IR kept for one LLVM is served to another
ir_llvm_major(M) :- nb_current('$ir_llvm_major', M0), !, M = M0.
ir_llvm_major(M) :-
    (   catch(( ccl_llvm_ready, ccl_llvm_version(V) ), _, fail), atom_codes(V, Cs), ir_major_digits(Cs, Ds), Ds \== [], number_codes(M0, Ds)
    ->  M = M0
    ;   M = 23 ),
    nb_setval('$ir_llvm_major', M).
ir_major_digits([C|Cs], [C|Ds]) :- C >= 0'0, C =< 0'9, !, ir_major_digits(Cs, Ds).
ir_major_digits(_, []).
%% ... each subprogram's static locals in its `retainedNodes', in their order, the line ir_dbg_begin/5 wrote ending in
%% `unit: !0)'
ir_dbg_retain(Ms, [], Ms) :- !.
ir_dbg_retain([], _, []).
ir_dbg_retain([M0|Ms0], Rs, [M|Ms]) :-
    (   atom(M0), once(sub_atom(M0, B, _, _, ' = distinct !DISubprogram(')), B > 1, B1 is B - 1, sub_atom(M0, 1, B1, _, SPa),
        catch(atom_number(SPa, SP), _, fail), findall(E, member(SP-E, Rs), Es), Es \== [], sub_atom(M0, _, 1, 0, ')')
    ->  sub_atom(M0, 0, _, 1, Head), atomic_list_concat(Es, ', !', EJ), atomic_list_concat([Head, ', retainedNodes: !{!', EJ, '})'], M)
    ;   M = M0 ),
    ir_dbg_retain(Ms0, Rs, Ms).
%% THE TYPES (0.130), DWARF's from the C types, each described once per module ('$ir_dbg_types', keyed by the type, a tag by
%% its kind and name, so `struct point' named through a pointer and through a typedef is one type): the base types by their
%% encoding, pointers, references, cv, typedefs, arrays, structs, unions and classes with their members at their bit offsets
%% (a bitfield flagged, a base sub-object an inheritance, an anonymous member unnamed), enums with their enumerators. A
%% type's number is taken BEFORE its members are described, so a struct that points to itself names its own number; a type
%% with no description here is described by its size alone.
ir_dbg_type(T, Ref) :- ir_dbg_key(T, K), nb_getval('$ir_dbg_types', Ts), ( memberchk(K-Ref0, Ts) -> Ref = Ref0 ; ir_dbg_type_new(T, K, Ref) ).
ir_dbg_key(base(Q, [S]), tag(F, N, Cv)) :- compound(S), functor(S, F, _), memberchk(F, [struct, union, enum, enum_class]), arg(1, S, N), atom(N), N \== anon, !, ir_dbg_cv(Q, Cv).
ir_dbg_key(base(Q, [typedef(N)]), K) :- atom(N), !, ir_dbg_cv(Q, Cv),   % C++'s class name: its tag, one type
    ( catch(ccl_resolve_type(base([], [typedef(N)]), base(_, [X])), _, fail), compound(X), functor(X, F, _), memberchk(F, [struct, union, enum, enum_class]), arg(1, X, N) -> K = tag(F, N, Cv) ; K = typedef(N, Cv) ).
ir_dbg_key(T, T).
ir_dbg_cv(Q, Cv) :- findall(X, ( member(X, [const, volatile]), memberchk(X, Q) ), Cv).
ir_dbg_type_new(T, K, Ref) :-
    (   ccl_resolve_type(T, base(Q, [void])), ir_dbg_cv(Q, []) -> Ref = null, ir_dbg_type_keep(K, Ref)
    ;   ir_dbg_next(N), atom_concat('!', N, Ref), ir_dbg_type_keep(K, Ref),
        ( catch(ir_dbg_type_text(T, Ref, Text), _, fail) -> true ; ir_dbg_sized(T, Ref, Text) ), ir_dbg_md(Text) ).
ir_dbg_type_keep(K, Ref) :- nb_getval('$ir_dbg_types', Ts), nb_setval('$ir_dbg_types', [K-Ref|Ts]).
ir_dbg_sized(T, Ref, Text) :- ( catch(ccl_size_of(T, B), _, fail), integer(B) -> Bits is B * 8 ; Bits = 0 ),
    atomic_list_concat([Ref, ' = !DIBasicType(name: "?", size: ', Bits, ', encoding: DW_ATE_unsigned)'], Text).
ir_dbg_type_text(base(Q, S), Ref, Text) :- ( memberchk(const, Q) ; memberchk(volatile, Q) ), !,
    ( memberchk(const, Q) -> Tag = 'DW_TAG_const_type', ir_dbg_drop(Q, const, Q1) ; Tag = 'DW_TAG_volatile_type', ir_dbg_drop(Q, volatile, Q1) ),
    ir_dbg_type(base(Q1, S), B), atomic_list_concat([Ref, ' = !DIDerivedType(tag: ', Tag, ', baseType: ', B, ')'], Text).
ir_dbg_type_text(base(_, [typedef(N)]), Ref, Text) :- atom(N), ccl_resolve_type(base([], [typedef(N)]), R), R \= base(_, [typedef(_)]),
    \+ ( R = base(_, [X]), compound(X), arg(1, X, N) ), !,                                         % C++'s class name is its class, never a typedef of it
    ir_dbg_type(R, B), ir_dbg_escape(N, EN), atomic_list_concat([Ref, ' = !DIDerivedType(tag: DW_TAG_typedef, name: "', EN, '", file: !3, baseType: ', B, ')'], Text).
ir_dbg_type_text(ptr(_, E), Ref, Text) :- !, ( ccl_resolve_type(E, fn(_, _, _)) -> B = '!4' ; ir_dbg_type(E, B) ),
    atomic_list_concat([Ref, ' = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: ', B, ', size: 64)'], Text).
ir_dbg_type_text(ref(_, E), Ref, Text) :- !, ir_dbg_type(E, B), atomic_list_concat([Ref, ' = !DIDerivedType(tag: DW_TAG_reference_type, baseType: ', B, ', size: 64)'], Text).
ir_dbg_type_text(rref(_, E), Ref, Text) :- !, ir_dbg_type(E, B), atomic_list_concat([Ref, ' = !DIDerivedType(tag: DW_TAG_rvalue_reference_type, baseType: ', B, ', size: 64)'], Text).
ir_dbg_type_text(arr(NE, E), Ref, Text) :- ir_arr_count(NE, K), !, ir_dbg_type(E, B), ( catch(ccl_size_of(E, ES), _, fail), integer(ES) -> Bits is K * ES * 8 ; Bits = 0 ),
    ir_dbg_next(SR), atomic_list_concat(['!', SR, ' = !DISubrange(count: ', K, ')'], ST), ir_dbg_md(ST),
    atomic_list_concat([Ref, ' = !DICompositeType(tag: DW_TAG_array_type, baseType: ', B, ', size: ', Bits, ', elements: !{!', SR, '})'], Text).
ir_dbg_type_text(base(_, [vec(K, N, E)]), Ref, Text) :- !, ir_dbg_type(E, B), ccl_size_of(base([], [vec(K, N, E)]), VB), Bits is VB * 8,   % a vector (0.162): DWARF's array flagged a vector, as clang describes it
    ir_dbg_next(SR), atomic_list_concat(['!', SR, ' = !DISubrange(count: ', N, ')'], ST), ir_dbg_md(ST),
    atomic_list_concat([Ref, ' = !DICompositeType(tag: DW_TAG_array_type, baseType: ', B, ', size: ', Bits, ', flags: DIFlagVector, elements: !{!', SR, '})'], Text).
ir_dbg_type_text(base(_, [struct(Tag, Ms0)]), Ref, Text) :- ir_dbg_tag_members(Tag, Ms0, Ms), !, ir_dbg_composite(struct, Tag, Ms, Ref, Text).
ir_dbg_type_text(base(_, [union(Tag, Ms0)]), Ref, Text) :- ir_dbg_tag_members(Tag, Ms0, Ms), !, ir_dbg_composite(union, Tag, Ms, Ref, Text).
ir_dbg_type_text(base(_, [E]), Ref, Text) :- compound(E), ccl_enum_spec_members(E, Ms0), arg(1, E, Tag), ir_dbg_tag_members(Tag, Ms0, Ms), !,
    ( atom(Tag), Tag \== anon -> ir_dbg_tag_scope(Tag, TN, ScT), ir_dbg_escape(TN, EN), atomic_list_concat([', name: "', EN, '"', ScT], NameT0) ; NameT0 = '' ),
    ( ( functor(E, enum_class, _) ; catch(ccl_scoped_enum(Tag), _, fail) ) -> atom_concat(NameT0, ', flags: DIFlagEnumClass', NameT) ; NameT = NameT0 ),
    findall(I, ( member(enumerator(EN0, _), Ms), atom(EN0), catch(ccl_enum_value(EN0, V0), _, fail), integer(V0), ir_dbg_next(I), ir_dbg_escape(EN0, EE), atomic_list_concat(['!', I, ' = !DIEnumerator(name: "', EE, '", value: ', V0, ')'], IT), ir_dbg_md(IT) ), Is),
    ( Is == [] -> Els = '!{}' ; atomic_list_concat(Is, ', !', IJ), atomic_list_concat(['!{!', IJ, '}'], Els) ),
    ( memberchk(enum_base(UT), Ms) -> true ; UT = base([], [int]) ), ir_dbg_type(UT, IB), ( catch(ccl_size_of(UT, UB), _, fail), integer(UB) -> UBits is UB * 8 ; UBits = 32 ),
    atomic_list_concat([Ref, ' = !DICompositeType(tag: DW_TAG_enumeration_type', NameT, ', file: !3, size: ', UBits, ', baseType: ', IB, ', elements: ', Els, ')'], Text).
ir_dbg_type_text(base(_, [nullptr_t]), Ref, Text) :- !, atomic_list_concat([Ref, ' = !DIBasicType(tag: DW_TAG_unspecified_type, name: "decltype(nullptr)")'], Text).   % `std::nullptr_t', as clang describes it (0.206)
ir_dbg_type_text(T, Ref, Text) :- ccl_resolve_type(T, R), R \== T, !, ir_dbg_type_text(R, Ref, Text).   % a typedef that names no type of its own, a template-id's instance: the type it is
ir_dbg_type_text(base(_, S), Ref, Text) :- ccl_size_of(base([], S), B), integer(B), Bits is B * 8, ir_dbg_encoding(base([], S), Enc), ir_dbg_base_name(S, Name),
    atomic_list_concat([Ref, ' = !DIBasicType(name: "', Name, '", size: ', Bits, ', encoding: ', Enc, ')'], Text).
ir_dbg_drop(Q, X, Q1) :- findall(Y, ( member(Y, Q), Y \== X ), Q1).
%% a tag's members: the ones written in the type term, else the tag table's (a struct named by its tag alone: `struct point *')
ir_dbg_tag_members(_, Ms, Ms) :- is_list(Ms), !.
ir_dbg_tag_members(Tag, _, Ms) :- atom(Tag), Tag \== anon, catch(( ccl_tag(Tag, Ms0), ccl_tag_type(Tag, Ms0, [], base(_, [X])), functor(X, _, 2), arg(2, X, Ms) ), _, fail), is_list(Ms).
%% a tag's name and scope: in C++ its own name in its namespace or in the class that holds it (cpp_dbg_class_path/3)
ir_dbg_tag_scope(Tag, Name, ScT) :-
    (   ccl_lang(cpp), catch(cpp_dbg_class_path(Tag, P, Chain), _, fail), ccl_last(Chain, Name0)
    ->  Name = Name0,
        (   Chain = [_, _|_], catch(cpp_dbg_holder_tag(Tag, E), _, fail), ir_dbg_class_ref(E, ER) -> atom_concat(', scope: ', ER, ScT)
        ;   ir_dbg_ns_ref(P, none, NR), NR \== none -> atom_concat(', scope: ', NR, ScT)
        ;   ScT = '' )
    ;   Name = Tag, ScT = '' ).
ir_dbg_composite(Kind, Tag, Ms, Ref, Text) :-
    ( Kind == union -> TagKind = 'DW_TAG_union_type' ; TagKind = 'DW_TAG_structure_type' ),
    ( atom(Tag), Tag \== anon, \+ sub_atom(Tag, 0, 1, _, '$') -> ir_dbg_tag_scope(Tag, TN, ScT), ir_dbg_escape(TN, EN), atomic_list_concat([', name: "', EN, '"', ScT], NameT) ; NameT = '' ),
    Spec =.. [Kind, Tag, Ms], ( catch(ccl_size_of(base([], [Spec]), B), _, fail), integer(B) -> Bits is B * 8 ; Bits = 0 ),
    (   Kind == union -> ir_dbg_union_members(Ms, Ref, Is0)
    ;   catch(ccl_members_layout(Ms, Lays, _, _), _, fail) -> ir_dbg_members(Lays, Ref, Is0)
    ;   Is0 = [] ),
    ( ccl_lang(cpp), atom(Tag), catch(cpp_class_l(Tag, cls(_, _, Statics, _, _)), _, fail) -> ir_dbg_static_members(Statics, Tag, Ref, SIs), append(Is0, SIs, Is) ; Is = Is0 ),
    ( Is == [] -> Els = '!{}' ; atomic_list_concat(Is, ', !', IJ), atomic_list_concat(['!{!', IJ, '}'], Els) ),
    atomic_list_concat([Ref, ' = distinct !DICompositeType(tag: ', TagKind, NameT, ', file: !3, size: ', Bits, ', elements: ', Els, ')'], Text).
%% a member's kind: a base sub-object (`$base', `$base$2' ...) is an inheritance, an anonymous member (`$anonK') a member with no
%% name, the table pointer and the other names the compiler made are not described
ir_dbg_member_kind(N, base) :- sub_atom(N, 0, 5, _, '$base'), !.
ir_dbg_member_kind(N, anon) :- ( sub_atom(N, 0, 5, _, '$anon') ; N == anon ), !.
ir_dbg_member_kind(N, named) :- \+ sub_atom(N, 0, 1, _, '$').
%% A STATIC DATA MEMBER IS DECLARED IN ITS CLASS (0.133; the "Not done" of 0.130): a `DW_TAG_variable' member with
%% `DIFlagStaticMember', of the type its global `Class.name' is declared with; the global's own description (ir_dbg_global)
%% names it by its member's name and points at it (`declaration:'). It was a global named `Class::name' in the class's
%% namespace, which `ptype' did not list among the class's members.
ir_dbg_static_members([], _, _, []).
ir_dbg_static_members([N-_|Ss], Tag, Ref, Is) :-
    (   atom(N), atomic_list_concat([Tag, '.', N], GName), catch(ccl_declared(GName, ST), _, fail), catch(ir_dbg_type(ST, TI), _, fail), TI \== null
    ->  ir_dbg_next(I), ir_dbg_escape(N, EN),
        atomic_list_concat(['!', I, ' = !DIDerivedType(tag: DW_TAG_variable, name: "', EN, '", scope: ', Ref, ', file: !3, baseType: ', TI, ', flags: DIFlagStaticMember)'], MT), ir_dbg_md(MT),
        nb_getval('$ir_dbg_smembers', SMs), nb_setval('$ir_dbg_smembers', [GName-I|SMs]), Is = [I|Is1]
    ;   Is = Is1 ),
    ir_dbg_static_members(Ss, Tag, Ref, Is1).
ir_dbg_members([], _, []).
ir_dbg_members([lay(N, T, Off, Bits)|Ls], Scope, Is) :-
    (   atom(N), Bits \== empty, ir_dbg_member_kind(N, Kind), catch(ir_dbg_type(T, TI), _, fail)
    ->  ir_dbg_next(I), ir_dbg_member_text(Kind, I, N, T, TI, Off, Bits, Scope, MT), ir_dbg_md(MT), Is = [I|Is1]
    ;   Is = Is1 ),
    ir_dbg_members(Ls, Scope, Is1).
ir_dbg_member_text(base, I, _, _, TI, Off, _, Scope, MT) :- !, OffBits is Off * 8,
    atomic_list_concat(['!', I, ' = !DIDerivedType(tag: DW_TAG_inheritance, scope: ', Scope, ', baseType: ', TI, ', offset: ', OffBits, ', flags: DIFlagPublic)'], MT).
ir_dbg_member_text(Kind, I, N, T, TI, Off, Bits, Scope, MT) :-
    ( Kind == named -> ir_dbg_escape(N, EN), atomic_list_concat([' name: "', EN, '",'], NameT) ; NameT = '' ),
    (   Bits = bits(BO, W, _) -> OffBits is Off * 8 + BO, Store is Off * 8, atomic_list_concat([', size: ', W, ', offset: ', OffBits, ', flags: DIFlagBitField, extraData: i64 ', Store], SzT)
    ;   ( catch(ccl_size_of(T, SB), _, fail), integer(SB) -> S8 is SB * 8 ; S8 = 0 ), OffBits is Off * 8, atomic_list_concat([', size: ', S8, ', offset: ', OffBits], SzT) ),
    atomic_list_concat(['!', I, ' = !DIDerivedType(tag: DW_TAG_member,', NameT, ' scope: ', Scope, ', file: !3, baseType: ', TI, SzT, ')'], MT).
ir_dbg_union_members([], _, []).
ir_dbg_union_members([M|Ms], Scope, Is) :-
    (   M = member(T, N, _), atom(N), ir_dbg_member_kind(N, Kind), Kind \== base, catch(ir_dbg_type(T, TI), _, fail)
    ->  ir_dbg_next(I), ir_dbg_member_text(Kind, I, N, T, TI, 0, none, Scope, MT), ir_dbg_md(MT), Is = [I|Is1]
    ;   Is = Is1 ),
    ir_dbg_union_members(Ms, Scope, Is1).
ir_dbg_encoding(T, E) :- ccl_resolve_type(T, base(_, S)),
    (   ( memberchk(bool, S) ; memberchk('_Bool', S) ) -> E = 'DW_ATE_boolean'
    ;   memberchk('_Complex', S) -> E = 'DW_ATE_complex_float'
    ;   catch(ccl_decimal_spec(S, _), _, fail) -> E = 'DW_ATE_decimal_float'
    ;   ( memberchk(double, S) ; memberchk(float, S) ; memberchk('_Float16', S) ; memberchk('__float128', S) ) -> E = 'DW_ATE_float'
    ;   ( memberchk(char8_t, S) ; memberchk(char16_t, S) ; memberchk(char32_t, S) ) -> E = 'DW_ATE_UTF'
    ;   memberchk(char, S) -> ( memberchk(unsigned, S) -> E = 'DW_ATE_unsigned_char' ; E = 'DW_ATE_signed_char' )
    ;   ir_signed(T) -> E = 'DW_ATE_signed'
    ;   E = 'DW_ATE_unsigned' ).
ir_dbg_base_name(S, Name) :- findall(W, ( member(X, S), ( atom(X) -> W = X ; X = bitint(int(K)) -> atomic_list_concat(['_BitInt(', K, ')'], W) ; fail ) ), Ws), ( Ws == [] -> Name = '?' ; atomic_list_concat(Ws, ' ', Name) ).
%% the module's own: the compile unit over the one file, the two flags LLVM asks, the type every subprogram shares
ir_dbg_module(Lines) :-
    (   ir_dbg_on(F)
    ->  ( ccl_lang(cpp) -> Lang = 'DW_LANG_C_plus_plus_14' ; Lang = 'DW_LANG_C11' ), ( catch(ccl_version(V0), _, fail) -> V = V0 ; V = '' ),
        ir_dbg_dir_base(F, Dir, Base), ir_dbg_escape(Base, EBase), ir_dbg_escape(Dir, EDir),
        nb_getval('$ir_dbg_globals', GVs0), reverse(GVs0, GVs), ( GVs == [] -> GT = '' ; atomic_list_concat(GVs, ', !', GJ), atomic_list_concat([', globals: !{!', GJ, '}'], GT) ),
        ( ir_dbg_full -> EK = 'FullDebug' ; EK = 'LineTablesOnly' ),
        ( ir_dbg_full, nb_current('$ccl_debug_macros', events(MEs)), MEs \== [] -> ir_dbg_macros(MEs, EDir, MacT) ; MacT = '' ),
        atomic_list_concat(['!0 = distinct !DICompileUnit(language: ', Lang, ', file: !3, producer: "cicilang ', V, '", isOptimized: false, runtimeVersion: 0, emissionKind: ', EK, GT, MacT, ', nameTableKind: None)'], CU),
        ( MacT \== '', catch(pp_os(darwin), _, fail) -> DV = 4 ; DV = 5 ), atomic_list_concat(['!1 = !{i32 7, !"Dwarf Version", i32 ', DV, '}'], DVL),   % -fdebug-macro on a Mac: DWARF 4's .debug_macinfo (0.225, ir_dbg_macros/3)
        atomic_list_concat(['!3 = !DIFile(filename: "', EBase, '", directory: "', EDir, '")'], FL),
        nb_getval('$ir_dbg_md', Ms0), reverse(Ms0, Ms1), nb_getval('$ir_dbg_retained', Rs0), reverse(Rs0, Rs), ir_dbg_retain(Ms1, Rs, Ms),
        Lines = ['', '!llvm.dbg.cu = !{!0}', '!llvm.module.flags = !{!1, !2}', CU, DVL, '!2 = !{i32 2, !"Debug Info Version", i32 3}', FL, '!4 = !DISubroutineType(types: !{null})'|Ms]
    ;   Lines = [] ).
%% -fdebug-macro (0.134): THE MACROS, as clang describes them -- the main file's `DIMacroFile' (its `#define's and `#undef's
%% at their lines; each header it enters a `DIMacroFile' of its own at the line of the `#include', a `DIFile' per header),
%% then every predefined macro and every `-D' at line 0: the compile unit's `macros:'. The events are the driver's
%% standalone run's (dr_macro_trace/2). The lines are made in one list and added at once: a libc++ header brings
%% thousands, and `ir_dbg_md/1' copies the whole list at each line. ON A MAC THE MODULE IS DWARF 4 UNDER IT (0.225), its macros
%% DWARF 4's `.debug_macinfo': LLVM's DWARF 5 `.debug_macro' crashes on Mach-O (18 and 21, in emitDebugMacinfoImpl's
%% emitDwarfSymbolReference), and clang 21 with it for macOS 15 and later, where its DWARF is 5; clang's for macOS 14 is 4
ir_dbg_macros(Es0, Dir, MacT) :-
    ( Es0 = [enter(_, _)|Es] -> true ; Es = Es0 ),
    nb_setval('$ir_dbg_mfiles', []),
    ir_dbg_mfile(Es, Dir, Ids, _, Md0, Md1),
    ir_dbg_next(MF), ir_dbg_ids(Ids, IT), atomic_list_concat(['!', MF, ' = !DIMacroFile(file: !3, nodes: !{', IT, '})'], MFT), Md1 = [MFT|Md2],
    ir_dbg_predef_macros(PIds, Md2, []),
    ir_dbg_ids([MF|PIds], AT), atomic_list_concat([', macros: !{', AT, '}'], MacT),
    nb_getval('$ir_dbg_md', Ms0), reverse(Md0, RMd), append(RMd, Ms0, Ms), nb_setval('$ir_dbg_md', Ms).
ir_dbg_mfile([], _, [], [], Md, Md).
ir_dbg_mfile([leave|Es], _, [], Es, Md, Md) :- !.
ir_dbg_mfile([enter(L, P)|Es], Dir, [N|Ns], Rest, Md0, Md) :- !,
    ir_dbg_mfile(Es, Dir, Sub, Es1, Md0, Md1), ir_dbg_mfile_ref(P, Dir, FR, Md1, Md2), ir_dbg_next(N), ir_dbg_ids(Sub, ST),
    atomic_list_concat(['!', N, ' = !DIMacroFile(line: ', L, ', file: ', FR, ', nodes: !{', ST, '})'], T), Md2 = [T|Md3],
    ir_dbg_mfile(Es1, Dir, Ns, Rest, Md3, Md).
ir_dbg_mfile([def(L, Name, V)|Es], Dir, [N|Ns], Rest, [T|Md1], Md) :- !, ir_dbg_next(N), ir_dbg_mesc(Name, EN),
    ( V == '' -> VT = '' ; ir_dbg_mesc(V, EV), atomic_list_concat([', value: "', EV, '"'], VT) ),
    atomic_list_concat(['!', N, ' = !DIMacro(type: DW_MACINFO_define, line: ', L, ', name: "', EN, '"', VT, ')'], T),
    ir_dbg_mfile(Es, Dir, Ns, Rest, Md1, Md).
ir_dbg_mfile([undef(L, Name)|Es], Dir, [N|Ns], Rest, [T|Md1], Md) :- !, ir_dbg_next(N), ir_dbg_mesc(Name, EN),
    atomic_list_concat(['!', N, ' = !DIMacro(type: DW_MACINFO_undef, line: ', L, ', name: "', EN, '")'], T),
    ir_dbg_mfile(Es, Dir, Ns, Rest, Md1, Md).
ir_dbg_mfile([_|Es], Dir, Ns, Rest, Md0, Md) :- ir_dbg_mfile(Es, Dir, Ns, Rest, Md0, Md).
ir_dbg_mfile_ref(P, _, FR, Md, Md) :- nb_getval('$ir_dbg_mfiles', Fs), memberchk(P-FR, Fs), !.
ir_dbg_mfile_ref(P, Dir, FR, [T|Md], Md) :- ir_dbg_next(N), atom_concat('!', N, FR), ir_dbg_mesc(P, EP),
    atomic_list_concat([FR, ' = !DIFile(filename: "', EP, '", directory: "', Dir, '")'], T),
    nb_getval('$ir_dbg_mfiles', Fs), nb_setval('$ir_dbg_mfiles', [P-FR|Fs]).
ir_dbg_ids(Ids, T) :- findall(A, ( member(I, Ids), atom_concat('!', I, A) ), As), atomic_list_concat(As, ', ', T).
%% every predefined macro this run answers (pp_predef_macro/3: the level's, the target's, the host's) that the command line
%% does not take away, and every `-D' after them, at line 0; sorted by name
ir_dbg_predef_macros(Ids, Md0, Md) :-
    findall(N, pp_predef(N, _, _), Ns0), sort(Ns0, Ns),
    findall(N-V, ( member(N, Ns), \+ pp_cmdline(N, _), catch(pp_predef_macro(N, obj, Cs), _, fail), pp_mt_squash(Cs, V) ), Ps),
    ( nb_current('$pp_cmdline', CL) -> true ; CL = [] ),
    findall(Nm-V, ( member(N-def(Prm, Cs), CL), ( Prm == obj -> Nm = N ; pp_mt_params(Prm, PT), atomic_list_concat([N, '(', PT, ')'], Nm) ), pp_mt_squash(Cs, V) ), Ds),
    append(Ps, Ds, All), ir_dbg_predef_lines(All, Ids, Md0, Md).
ir_dbg_predef_lines([], [], Md, Md).
ir_dbg_predef_lines([N-V|Ps], [I|Is], [T|Md1], Md) :- ir_dbg_next(I), ir_dbg_mesc(N, EN),
    ( V == '' -> VT = '' ; ir_dbg_mesc(V, EV), atomic_list_concat([', value: "', EV, '"'], VT) ),
    atomic_list_concat(['!', I, ' = !DIMacro(type: DW_MACINFO_define, name: "', EN, '"', VT, ')'], T),
    ir_dbg_predef_lines(Ps, Is, Md1, Md).
%% a metadata string: `"' and `\' and every code outside the printable ASCII as LLVM's two hex digits (`\22')
ir_dbg_mesc(A, E) :- atom_codes(A, Cs), ir_dbg_mesc_(Cs, Es), atom_codes(E, Es).
ir_dbg_mesc_([], []).
ir_dbg_mesc_([C|Cs], Es) :-
    (   ( C =:= 34 ; C =:= 92 ; C < 32 ; C > 126 ) -> ( C > 255 -> ccl_utf8(C, Bs, []) ; Bs = [C] ), ir_dbg_hexbytes(Bs, Es, Es1)
    ;   Es = [C|Es1] ),
    ir_dbg_mesc_(Cs, Es1).
ir_dbg_hexbytes([], Es, Es).
ir_dbg_hexbytes([B|Bs], [92, H1, H2|Es], Es0) :- Hi is B >> 4, Lo is B /\ 15, ir_dbg_hexdigit(Hi, H1), ir_dbg_hexdigit(Lo, H2), ir_dbg_hexbytes(Bs, Es, Es0).
ir_dbg_hexdigit(D, C) :- ( D < 10 -> C is 0'0 + D ; C is 0'A + D - 10 ).
ir_alloca(R, LL) :- nb_getval('$ir_allocas', A), atomic_list_concat(['  ', R, ' = alloca ', LL], Line), nb_setval('$ir_allocas', [Line|A]).
ir_alloca_aligned(R, LL, Al) :- nb_getval('$ir_allocas', A), atomic_list_concat(['  ', R, ' = alloca ', LL, ', align ', Al], Line), nb_setval('$ir_allocas', [Line|A]).
%% an alloca that CoroSplit leaves in the ramp's own stack frame (LLVM's `coro.outside.frame', 0.136): the coroutine's return object
ir_alloca_outside(R, LL, Al) :- nb_getval('$ir_allocas', A), atomic_list_concat(['  ', R, ' = alloca ', LL, ', align ', Al, ', !coro.outside.frame !{}'], Line), nb_setval('$ir_allocas', [Line|A]).
%% a temporary for a struct crossing a call, over-aligned so every piece's load and store is aligned
ir_tmp(LL, Tmp) :- ir_fresh(Tmp), ir_alloca_aligned(Tmp, LL, 16).
ir_store_at(PL, V, Addr, 0) :- !, ir_ins(['store ', PL, ' ', V, ', ptr ', Addr]).
ir_store_at(PL, V, Addr, Off) :- ir_fresh(G), ir_ins([G, ' = getelementptr inbounds i8, ptr ', Addr, ', i64 ', Off]), ir_ins(['store ', PL, ' ', V, ', ptr ', G]).
ir_load_at(PL, Addr, 0, V) :- !, ir_fresh(V), ir_ins([V, ' = load ', PL, ', ptr ', Addr]).
ir_load_at(PL, Addr, Off, V) :- ir_fresh(G), ir_ins([G, ' = getelementptr inbounds i8, ptr ', Addr, ', i64 ', Off]), ir_fresh(V), ir_ins([V, ' = load ', PL, ', ptr ', G]).
ir_callable_type(T) :- catch(ccl_resolve_type(T, R), _, fail), ( R = fn(_, _, _) -> true ; ( R = ptr(_, X) ; R = ref(_, X) ; R = rref(_, X) ), catch(ccl_resolve_type(X, fn(_, _, _)), _, fail) ), !.
ir_where(where(F, line(L))) :- nb_getval('$ir_fn', F), nb_getval('$ir_line', L0),
    ( L0 == 0, nb_current('$ir_line_seen', L1) -> L = L1 ; L = L0 ).   % a statement the desugaring made, of line 0, refuses at the last line seen (1.6.14): `new int(f())' was refused at no line
ir_fail(What) :- ir_where(W), throw(error(not_lowered(What), W)).
%% A TYPE NAME THAT NOTHING DECLARES IS REFUSED AT ITS DECLARATION'S LINE (1.6.36; C17 6.7.2/2, 6.7.8/3: a typedef name is
%% one that a typedef declares), in clang's words, `unknown type name 'foo'': in a declaration of the file or of a header
%% of the program's own -- a member of a struct at its declaration's line, a parameter and a result at the function's --
%% and in a function's own declarations. A pointer to such a type was built, and so was a struct with such a member that
%% nothing reads; a local or a global was `not lowered yet: typedef(foo)', most at no line. Not asked where a header's
%% read stopped or was not made: the name may be one that the part not read declares. A block's typedef names are its
%% function's here, and a typedef of the program's anywhere in the file is known
ir_unknown_types(Units) :- \+ ir_ut_stopped(Units), forall(ir_ut_own_item(Units, none, P, I), ir_ut_item(P, I)), !.
ir_unknown_types(_).
ir_ut_stopped(Units) :- member(unit(Is), Units), ir_ut_stopped_in(Is), !.
ir_ut_stopped_in(Is) :- member(include(_, _, F), Is), ( F = file(_, unreadable, _) -> true ; F = file(_, _, partial(_, _, _)) -> true ; F = file(_, _, unit(Js)), ir_ut_stopped_in(Js) ), !.
ir_ut_own_item(Units, P0, P, I) :- member(unit(Is), Units), ir_ut_own_in(Is, P0, P, I).
ir_ut_own_in(Is, P0, P, I) :- member(I0, Is),
    (   I0 = include(_, _, file(H, _, unit(Js))) -> catch(ccl_own_header(H), _, fail), ir_ut_own_in(Js, H, P, I)
    ;   I0 = '$splice'(Js) -> ir_ut_own_in(Js, P0, P, I)
    ;   P = P0, I = I0 ).
ir_ut_item(P, function(L, _, Ret, N, Ps, _, B)) :- !,
    findall(T, ( ck_sub_term(typedef(_, Vs), B), is_list(Vs), member(var(T, _, _), Vs) ), Local),
    ir_ut_types(P, N, L, Local, Ret), forall(member(Pm, Ps), ir_ut_types(P, N, L, Local, Pm)),
    forall(ck_sub_term(declaration(L2, _, Base, Vs), B), ( ir_ut_types(P, N, L2, Local, Base, use), forall(member(var(_, T, _), Vs), ir_ut_types(P, N, L2, Local, T, use)) )),
    forall(( ck_sub_term(for(L5, decl(_, Vs5), _, _, _), B), is_list(Vs5), member(var(_, T5, _), Vs5) ), ir_ut_types(P, N, L5, Local, T5, use)),
    forall(ck_sub_term(declare(L3, Base3), B), ir_ut_types(P, N, L3, Local, Base3)),
    forall(( ck_sub_term(typedef(L4, Vs4), B), is_list(Vs4), member(var(_, T4, _), Vs4) ), ir_ut_types(P, N, L4, Local, T4)).
ir_ut_item(P, declaration(L, _, Base, Vs)) :- !, ir_ut_types(P, file, L, [], Base), forall(member(var(_, T, _), Vs), ir_ut_types(P, file, L, [], T)).
ir_ut_item(P, declare(L, Base)) :- !, ir_ut_types(P, file, L, [], Base).   % a tag's declaration alone: `struct bag { foo items; };'
ir_ut_item(P, typedef(L, Vs)) :- is_list(Vs), !, forall(member(var(_, T, _), Vs), ir_ut_types(P, file, L, [], T)).
ir_ut_item(_, _).
ir_ut_types(P, Fn, L, Local, T) :- ir_ut_types(P, Fn, L, Local, T, type).
%% ... A BLOCK'S DECLARATION IS AN EXPRESSION TO CLANG, its name `use of undeclared identifier 'foo'' (1.6.37): a local's,
%% a for's own -- which was `not lowered yet: typedef(foo)' -- and a tag's member keep `unknown type name'
ir_ut_types(P, Fn, L, Local, T, use) :- !,
    forall(( ir_ut_outer(T, N), \+ memberchk(N, Local) ), ir_ut_known(P, Fn, L, N, use)),
    forall(( ck_sub_term(member(MT, _, _), T), ck_sub_term(base(_, [typedef(N)]), MT), atom(N), \+ memberchk(N, Local) ), ir_ut_known(P, Fn, L, N, type)).
ir_ut_types(P, Fn, L, Local, T, K) :- forall(( ck_sub_term(base(_, [typedef(N)]), T), atom(N), \+ memberchk(N, Local) ), ir_ut_known(P, Fn, L, N, K)).
%% a type name of a declaration that no member of a tag holds
ir_ut_outer(base(_, [typedef(N)]), N) :- atom(N), !.
ir_ut_outer(member(_, _, _), _) :- !, fail.
ir_ut_outer(T, N) :- compound(T), T =.. [_|As], member(A, As), ir_ut_outer(A, N).
ir_ut_known(_, _, _, N, _) :- catch(ccl_resolve_type(base([], [typedef(N)]), R), _, fail), R \= base(_, [typedef(_)]), !.
ir_ut_known(P, Fn, L, N, K) :- ( P == none -> true ; nb_setval('$ir_fail_file', P) ), ( K == use -> W = undeclared_use(N) ; W = unknown_type(N) ), throw(error(not_lowered(W), where(Fn, line(L)))).
%% CLANG'S CPU BUILTINS (1.6.96; clang's CGBuiltin, EmitX86CpuInit, EmitX86CpuSupports, EmitX86CpuIs and EmitAArch64CpuSupports):
%% `__builtin_cpu_init()', `__builtin_cpu_supports("sse2")' and `__builtin_cpu_is("intel")' were `call to undeclared function'.
%% On x86-64 they read the C runtime's tables, libgcc's, which the link through cc brings: the init calls `__cpu_indicator_init',
%% a feature is a bit of `__cpu_model''s fourth word (word 0) or of a word of `__cpu_features2' (1 to 3), a CPU name a word of
%% `__cpu_model' -- its vendor (0), its type (1) or its subtype (2) -- equal to its number. On aarch64 a feature string, one name
%% or several joined by `+', is a mask of `__aarch64_cpu_features', every bit of it set, and the init and the name are clang's
%% `builtin is not supported on this target'. The tables below are clang 23's own: its IR for each name of LLVM's
%% X86TargetParser.def (X86_FEATURE_COMPAT, X86_MICROARCH_LEVEL, X86_VENDOR, X86_CPU_TYPE, X86_CPU_SUBTYPE) and of the FMV list
%% of AArch64TargetParserDef.inc, and the driver gate holds them to it. A feature string that names none is 0, as clang has it
%% (its warning), a CPU name that names none clang's `invalid cpu name for builtin', and an operand that is no string literal
%% clang's `expression is not a string literal'
ir_cpu_arch(A) :- ( dr_cpu_x86 -> A = x86 ; ( nb_current('$ccl_target', target(H, _, _)) -> true ; catch(ccl_host_arch(H), _, fail) ), memberchk(H, [arm64, aarch64]) -> A = aarch64 ; A = none ).
ir_cpu_text(str(Cs), S) :- is_list(Cs), !, ( append(Cs0, [0], Cs) -> true ; Cs0 = Cs ), atom_codes(S, Cs0).
ir_cpu_text(cast(_, E), S) :- !, ir_cpu_text(E, S).
ir_cpu_text(_, _) :- ir_fail(not_string_literal(cpu)).
ir_cpu_model :- ir_note_extern('__cpu_model', raw('@__cpu_model = external global { i32, i32, i32, [1 x i32] }')).
ir_cpu_supports(x86, S, V) :- ir_cpu_feature(x86, S, W, M), !,
    (   W =:= 0 -> ir_cpu_model, A = 'getelementptr inbounds (i8, ptr @__cpu_model, i64 12)'
    ;   ir_note_extern('__cpu_features2', raw('@__cpu_features2 = external global [3 x i32]')), Off is 4 * (W - 1),
        ( Off =:= 0 -> A = '@__cpu_features2' ; atomic_list_concat(['getelementptr inbounds (i8, ptr @__cpu_features2, i64 ', Off, ')'], A) ) ),
    ir_cpu_test(i32, 4, A, M, V).
ir_cpu_supports(aarch64, S, V) :- atomic_list_concat(Ns, '+', S), ir_cpu_masks(Ns, 0, M), !,
    ir_note_extern('__aarch64_cpu_features', raw('@__aarch64_cpu_features = external global { i64 }')), ir_cpu_test(i64, 8, '@__aarch64_cpu_features', M, V).
ir_cpu_supports(_, _, '0').
ir_cpu_masks([], M, M).
ir_cpu_masks([N|Ns], M0, M) :- ir_cpu_feature(aarch64, N, _, M1), M2 is M0 \/ M1, ir_cpu_masks(Ns, M2, M).
ir_cpu_test(LL, Al, A, M, V) :- ir_fresh(X), ir_ins([X, ' = load ', LL, ', ptr ', A, ', align ', Al]), ir_fresh(Y), ir_ins([Y, ' = and ', LL, ' ', X, ', ', M]),
    ir_fresh(Z), ir_ins([Z, ' = icmp eq ', LL, ' ', Y, ', ', M]), ir_fresh(V), ir_ins([V, ' = zext i1 ', Z, ' to i8']).
%% ... each a bool of LLVM's i8, as clang's Builtins.td types them and as the overflow builtins' are (1.6.101: `_Generic' and sizeof
%% named an int)
ir_cpu_is_value(S, V) :- ( ir_cpu_is(S, F, X) -> true ; ir_fail(cpu_name(S)) ), ir_cpu_model, Off is 4 * F,
    ( Off =:= 0 -> A = '@__cpu_model' ; atomic_list_concat(['getelementptr inbounds (i8, ptr @__cpu_model, i64 ', Off, ')'], A) ),
    ir_fresh(R), ir_ins([R, ' = load i32, ptr ', A, ', align 4']), ir_fresh(Z), ir_ins([Z, ' = icmp eq i32 ', R, ', ', X]), ir_fresh(V), ir_ins([V, ' = zext i1 ', Z, ' to i8']).
%% x86-64's features: ir_cpu_feature(x86, Name, Word, Mask), Word 0 `__cpu_model''s fourth, 1 to 3 `__cpu_features2''s
ir_cpu_feature(x86, 'cmov', 0, 1). ir_cpu_feature(x86, 'mmx', 0, 2). ir_cpu_feature(x86, 'popcnt', 0, 4).
ir_cpu_feature(x86, 'sse', 0, 8). ir_cpu_feature(x86, 'sse2', 0, 16). ir_cpu_feature(x86, 'sse3', 0, 32).
ir_cpu_feature(x86, 'ssse3', 0, 64). ir_cpu_feature(x86, 'sse4.1', 0, 128). ir_cpu_feature(x86, 'sse4.2', 0, 256).
ir_cpu_feature(x86, 'avx', 0, 512). ir_cpu_feature(x86, 'avx2', 0, 1024). ir_cpu_feature(x86, 'sse4a', 0, 2048).
ir_cpu_feature(x86, 'fma4', 0, 4096). ir_cpu_feature(x86, 'xop', 0, 8192). ir_cpu_feature(x86, 'fma', 0, 16384).
ir_cpu_feature(x86, 'avx512f', 0, 32768). ir_cpu_feature(x86, 'bmi', 0, 65536). ir_cpu_feature(x86, 'bmi2', 0, 131072).
ir_cpu_feature(x86, 'aes', 0, 262144). ir_cpu_feature(x86, 'pclmul', 0, 524288). ir_cpu_feature(x86, 'avx512vl', 0, 1048576).
ir_cpu_feature(x86, 'avx512bw', 0, 2097152). ir_cpu_feature(x86, 'avx512dq', 0, 4194304).
ir_cpu_feature(x86, 'avx512cd', 0, 8388608). ir_cpu_feature(x86, 'avx512vbmi', 0, 67108864).
ir_cpu_feature(x86, 'avx512ifma', 0, 134217728). ir_cpu_feature(x86, 'avx512vpopcntdq', 0, 1073741824).
ir_cpu_feature(x86, 'avx512vbmi2', 0, -2147483648). ir_cpu_feature(x86, 'gfni', 1, 1). ir_cpu_feature(x86, 'vpclmulqdq', 1, 2).
ir_cpu_feature(x86, 'avx512vnni', 1, 4). ir_cpu_feature(x86, 'avx512bitalg', 1, 8). ir_cpu_feature(x86, 'avx512bf16', 1, 16).
ir_cpu_feature(x86, 'avx512vp2intersect', 1, 32). ir_cpu_feature(x86, 'adx', 1, 256). ir_cpu_feature(x86, 'cldemote', 1, 1024).
ir_cpu_feature(x86, 'clflushopt', 1, 2048). ir_cpu_feature(x86, 'clwb', 1, 4096). ir_cpu_feature(x86, 'clzero', 1, 8192).
ir_cpu_feature(x86, 'cx16', 1, 16384). ir_cpu_feature(x86, 'enqcmd', 1, 65536). ir_cpu_feature(x86, 'f16c', 1, 131072).
ir_cpu_feature(x86, 'fsgsbase', 1, 262144). ir_cpu_feature(x86, 'sahf', 1, 4194304). ir_cpu_feature(x86, '64bit', 1, 8388608).
ir_cpu_feature(x86, 'lwp', 1, 16777216). ir_cpu_feature(x86, 'lzcnt', 1, 33554432). ir_cpu_feature(x86, 'movbe', 1, 67108864).
ir_cpu_feature(x86, 'movdir64b', 1, 134217728). ir_cpu_feature(x86, 'movdiri', 1, 268435456).
ir_cpu_feature(x86, 'mwaitx', 1, 536870912). ir_cpu_feature(x86, 'pconfig', 1, -2147483648). ir_cpu_feature(x86, 'pku', 2, 1).
ir_cpu_feature(x86, 'prfchw', 2, 4). ir_cpu_feature(x86, 'ptwrite', 2, 8). ir_cpu_feature(x86, 'rdpid', 2, 16).
ir_cpu_feature(x86, 'rdrnd', 2, 32). ir_cpu_feature(x86, 'rdseed', 2, 64). ir_cpu_feature(x86, 'rtm', 2, 128).
ir_cpu_feature(x86, 'serialize', 2, 256). ir_cpu_feature(x86, 'sgx', 2, 512). ir_cpu_feature(x86, 'sha', 2, 1024).
ir_cpu_feature(x86, 'shstk', 2, 2048). ir_cpu_feature(x86, 'tbm', 2, 4096). ir_cpu_feature(x86, 'tsxldtrk', 2, 8192).
ir_cpu_feature(x86, 'vaes', 2, 16384). ir_cpu_feature(x86, 'waitpkg', 2, 32768). ir_cpu_feature(x86, 'wbnoinvd', 2, 65536).
ir_cpu_feature(x86, 'xsave', 2, 131072). ir_cpu_feature(x86, 'xsavec', 2, 262144). ir_cpu_feature(x86, 'xsaveopt', 2, 524288).
ir_cpu_feature(x86, 'xsaves', 2, 1048576). ir_cpu_feature(x86, 'amx-tile', 2, 2097152).
ir_cpu_feature(x86, 'amx-int8', 2, 4194304). ir_cpu_feature(x86, 'amx-bf16', 2, 8388608).
ir_cpu_feature(x86, 'uintr', 2, 16777216). ir_cpu_feature(x86, 'hreset', 2, 33554432). ir_cpu_feature(x86, 'kl', 2, 67108864).
ir_cpu_feature(x86, 'widekl', 2, 268435456). ir_cpu_feature(x86, 'avxvnni', 2, 536870912).
ir_cpu_feature(x86, 'avx512fp16', 2, 1073741824). ir_cpu_feature(x86, 'avxifma', 3, 8).
ir_cpu_feature(x86, 'avxvnniint8', 3, 16). ir_cpu_feature(x86, 'avxneconvert', 3, 32). ir_cpu_feature(x86, 'cmpccxadd', 3, 64).
ir_cpu_feature(x86, 'amx-fp16', 3, 128). ir_cpu_feature(x86, 'prefetchi', 3, 256). ir_cpu_feature(x86, 'raoint', 3, 512).
ir_cpu_feature(x86, 'amx-complex', 3, 1024). ir_cpu_feature(x86, 'avxvnniint16', 3, 2048). ir_cpu_feature(x86, 'sm3', 3, 4096).
ir_cpu_feature(x86, 'sha512', 3, 8192). ir_cpu_feature(x86, 'sm4', 3, 16384). ir_cpu_feature(x86, 'apxf', 3, 32768).
ir_cpu_feature(x86, 'usermsr', 3, 65536). ir_cpu_feature(x86, 'avx10.1', 3, 262144).
ir_cpu_feature(x86, 'avx10.2', 3, 1048576). ir_cpu_feature(x86, 'amx-avx512', 3, 2097152).
ir_cpu_feature(x86, 'amx-fp8', 3, 16777216). ir_cpu_feature(x86, 'movrs', 3, 33554432).
ir_cpu_feature(x86, 'amx-movrs', 3, 67108864). ir_cpu_feature(x86, 'avx512bmm', 3, 134217728).
ir_cpu_feature(x86, 'x86-64', 2, -2147483648). ir_cpu_feature(x86, 'x86-64-v2', 3, 1). ir_cpu_feature(x86, 'x86-64-v3', 3, 2).
ir_cpu_feature(x86, 'x86-64-v4', 3, 4).
%% aarch64's features: ir_cpu_feature(aarch64, Name, 0, Mask), the mask with the features that the name implies
ir_cpu_feature(aarch64, 'aes', 0, 33536). ir_cpu_feature(aarch64, 'bf16', 0, 134218496).
ir_cpu_feature(aarch64, 'bti', 0, 1125899906842624). ir_cpu_feature(aarch64, 'crc', 0, 1024).
ir_cpu_feature(aarch64, 'dit', 0, 131072). ir_cpu_feature(aarch64, 'dotprod', 0, 784).
ir_cpu_feature(aarch64, 'dpb', 0, 262144). ir_cpu_feature(aarch64, 'dpb2', 0, 786432).
ir_cpu_feature(aarch64, 'f32mm', 0, 18253676800). ir_cpu_feature(aarch64, 'f64mm', 0, 35433545984).
ir_cpu_feature(aarch64, 'fcma', 0, 2097920). ir_cpu_feature(aarch64, 'flagm', 0, 2). ir_cpu_feature(aarch64, 'flagm2', 0, 6).
ir_cpu_feature(aarch64, 'fp', 0, 256). ir_cpu_feature(aarch64, 'fp16', 0, 65792). ir_cpu_feature(aarch64, 'fp16fml', 0, 66312).
ir_cpu_feature(aarch64, 'frintts', 0, 16777472). ir_cpu_feature(aarch64, 'i8mm', 0, 67109632).
ir_cpu_feature(aarch64, 'jscvt', 0, 1048832). ir_cpu_feature(aarch64, 'lse', 0, 128).
ir_cpu_feature(aarch64, 'memtag', 0, 17592186044416). ir_cpu_feature(aarch64, 'mops', 0, 576460752303423488).
ir_cpu_feature(aarch64, 'rcpc', 0, 4194304). ir_cpu_feature(aarch64, 'rcpc2', 0, 12582912).
ir_cpu_feature(aarch64, 'rcpc3', 0, 288230376164294656). ir_cpu_feature(aarch64, 'rdm', 0, 832).
ir_cpu_feature(aarch64, 'rng', 0, 1). ir_cpu_feature(aarch64, 'sb', 0, 70368744177664).
ir_cpu_feature(aarch64, 'sha2', 0, 4864). ir_cpu_feature(aarch64, 'sha3', 0, 13056). ir_cpu_feature(aarch64, 'simd', 0, 768).
ir_cpu_feature(aarch64, 'sm4', 0, 800). ir_cpu_feature(aarch64, 'sme', 0, 4398180795136).
ir_cpu_feature(aarch64, 'sme-f64f64', 0, 36033195199759104). ir_cpu_feature(aarch64, 'sme-i16i64', 0, 72061992218723072).
ir_cpu_feature(aarch64, 'sme2', 0, 144119586256651008). ir_cpu_feature(aarch64, 'ssbs', 0, 562949953421312).
ir_cpu_feature(aarch64, 'sve', 0, 1073807616). ir_cpu_feature(aarch64, 'sve2', 0, 69793284352).
ir_cpu_feature(aarch64, 'sve2-aes', 0, 344671224576). ir_cpu_feature(aarch64, 'sve2-bitperm', 0, 619549098240).
ir_cpu_feature(aarch64, 'sve2-sha3', 0, 1169304924928). ir_cpu_feature(aarch64, 'sve2-sm4', 0, 2268816540448).
ir_cpu_feature(aarch64, 'wfxt', 0, 18014398509481984). ir_cpu_feature(aarch64, 'cssc', 0, 2048).
%% x86-64's CPU names: ir_cpu_is(Name, Word, Number), Word 0 the vendor, 1 the type, 2 the subtype
ir_cpu_is('intel', 0, 1). ir_cpu_is('amd', 0, 2). ir_cpu_is('other', 0, 5). ir_cpu_is('bonnell', 1, 1).
ir_cpu_is('core2', 1, 2). ir_cpu_is('corei7', 1, 3). ir_cpu_is('amdfam10h', 1, 4). ir_cpu_is('amdfam15h', 1, 5).
ir_cpu_is('silvermont', 1, 6). ir_cpu_is('knl', 1, 7). ir_cpu_is('btver1', 1, 8). ir_cpu_is('btver2', 1, 9).
ir_cpu_is('amdfam17h', 1, 10). ir_cpu_is('knm', 1, 11). ir_cpu_is('goldmont', 1, 12). ir_cpu_is('goldmont-plus', 1, 13).
ir_cpu_is('tremont', 1, 14). ir_cpu_is('amdfam19h', 1, 15). ir_cpu_is('zhaoxin_fam7h', 1, 16).
ir_cpu_is('sierraforest', 1, 17). ir_cpu_is('grandridge', 1, 18). ir_cpu_is('clearwaterforest', 1, 19).
ir_cpu_is('amdfam1ah', 1, 20). ir_cpu_is('hygonfam18h', 1, 21). ir_cpu_is('atom', 1, 1). ir_cpu_is('amdfam10', 1, 4).
ir_cpu_is('amdfam15', 1, 5). ir_cpu_is('slm', 1, 6). ir_cpu_is('amdfam1a', 1, 20). ir_cpu_is('nehalem', 2, 1).
ir_cpu_is('westmere', 2, 2). ir_cpu_is('sandybridge', 2, 3). ir_cpu_is('barcelona', 2, 4). ir_cpu_is('shanghai', 2, 5).
ir_cpu_is('istanbul', 2, 6). ir_cpu_is('bdver1', 2, 7). ir_cpu_is('bdver2', 2, 8). ir_cpu_is('bdver3', 2, 9).
ir_cpu_is('bdver4', 2, 10). ir_cpu_is('znver1', 2, 11). ir_cpu_is('ivybridge', 2, 12). ir_cpu_is('haswell', 2, 13).
ir_cpu_is('broadwell', 2, 14). ir_cpu_is('skylake', 2, 15). ir_cpu_is('skylake-avx512', 2, 16). ir_cpu_is('cannonlake', 2, 17).
ir_cpu_is('icelake-client', 2, 18). ir_cpu_is('icelake-server', 2, 19). ir_cpu_is('znver2', 2, 20).
ir_cpu_is('cascadelake', 2, 21). ir_cpu_is('tigerlake', 2, 22). ir_cpu_is('cooperlake', 2, 23).
ir_cpu_is('sapphirerapids', 2, 24). ir_cpu_is('alderlake', 2, 25). ir_cpu_is('znver3', 2, 26). ir_cpu_is('rocketlake', 2, 27).
ir_cpu_is('zhaoxin_fam7h_lujiazui', 2, 28). ir_cpu_is('znver4', 2, 29). ir_cpu_is('graniterapids', 2, 30).
ir_cpu_is('graniterapids-d', 2, 31). ir_cpu_is('arrowlake', 2, 32). ir_cpu_is('arrowlake-s', 2, 33).
ir_cpu_is('pantherlake', 2, 34). ir_cpu_is('znver5', 2, 36). ir_cpu_is('diamondrapids', 2, 38). ir_cpu_is('novalake', 2, 39).
ir_cpu_is('znver6', 2, 40). ir_cpu_is('c86-4g-m4', 2, 41). ir_cpu_is('c86-4g-m6', 2, 42). ir_cpu_is('c86-4g-m7', 2, 43).
ir_cpu_is('c86-4g-m8', 2, 44). ir_cpu_is('emeraldrapids', 2, 24). ir_cpu_is('raptorlake', 2, 25).
ir_cpu_is('meteorlake', 2, 25). ir_cpu_is('gracemont', 2, 25). ir_cpu_is('lunarlake', 2, 33). ir_cpu_is('wildcatlake', 2, 34).
%% A NAME THAT NOTHING DECLARES (1.1.2): in C the program's error, in clang's words (dr_call_text/2) -- the reader refused
%% a name that a later declaration names (ccl_uses_check/1), and a builtin is lowered before it is looked up; in C++ a
%% name of the desugaring's that it did not settle, refused by name -- but a plain name of the program's, no implementation's
%% `_', which is clang++'s words too (1.6.27): `return nowhere(1);' was `not lowered yet: undeclared(nowhere)'
ir_undeclared(N) :- atom(N), ( ccl_trap_builtin(N, _, _, _) ; N == '__builtin_unreachable' ; ccl_lib_builtin(N, _, _) ), !, ir_fail(builtin_value(N)).   % a builtin that is only called, taken as a value: clang's words (1.6.10; a library builtin, 1.6.47)
ir_undeclared(N) :- ccl_lang(c), atom(N), !, ir_fail(undeclared_use(N)).
ir_undeclared(N) :- atom(N), sub_atom(N, 0, _, _, '__builtin_'), !, ir_fail(undeclared_use(N)).   % C++: a builtin's name that clang++ does not know (1.6.96)
ir_undeclared(N) :- atom(N), ir_plain_cpp_name(N), \+ sub_atom(N, 0, _, _, '_'), !, ir_fail(undeclared_use(N)).
ir_undeclared(N) :- ir_fail(undeclared(N)).


%% ---- the environment: locals in frames, then the globals, then the table ------------
ir_env_push :- nb_getval('$ir_env', E), nb_setval('$ir_env', [[]|E]), nb_getval('$ir_defers', D), nb_setval('$ir_defers', [[]|D]), ccl_scope_push, ir_bpath_push.
ir_env_pop :- nb_getval('$ir_env', [_|E]), nb_setval('$ir_env', E), nb_getval('$ir_defers', [_|D]), nb_setval('$ir_defers', D), ccl_scope_pop, ir_bpath_pop.
ir_local(N, T, Addr) :- nb_getval('$ir_env', [F|E]), nb_setval('$ir_env', [[N-loc(Addr, T)|F]|E]), ccl_declare(N, T), ir_dbg_var(N, T, Addr).
ir_lookup(N, loc(Addr, T)) :- nb_getval('$ir_env', E), ir_in_frames(E, N, loc(Addr, T)), !.
ir_lookup(N, loc(Addr, T)) :- nb_getval('$ir_gmap', G), memberchk(N-T, G), !, ir_gname(N, T, S), atom_concat('@', S, Addr).
ir_lookup(N, loc(Addr, T)) :- ccl_declared(N, T), !, ir_gname(N, T, S), atom_concat('@', S, Addr), ir_note_extern(S, T).
%% A NAME'S SYMBOL (0.194): its own, or the asm label its declaration gave it (`extern long strtol(...) __asm__
%% ("__isoc23_strtol")', the reader's asm(Sym) qualifier): every spelling of a function's or a global's `@' name, its
%% definition, its declare line and its address in a constant, asks it
ir_gname(N, T, S) :- ( ccl_asm_of(T, N, S0) -> ir_asm_sym(S0, S) ; ccl_asm_label(N, S0) -> ir_asm_sym(S0, S) ; ir_sym_text(N, S) ).   % ... or another declaration's
ir_in_frames([F|Fs], N, L) :- ( memberchk(N-L0, F) -> L = L0 ; ir_in_frames(Fs, N, L) ).
ir_note_extern(N, T) :- nb_getval('$ir_externs', Es), ( memberchk(N-_, Es) -> true ; nb_setval('$ir_externs', [N-T|Es]) ).
ir_defer_push(Body) :- nb_getval('$ir_defers', [F|D]), nb_setval('$ir_defers', [[Body|F]|D]).
%% the local N of the innermost scope that has the name is an object that its scope drops, by the drop D (0.287)
ir_autodropped(N, D) :- atom(N), nb_current('$ir_autodrops', As), As \== [], nb_getval('$ir_env', E), ir_in_frames(E, N, loc(Addr, _)), memberchk(Addr-D, As).
%% run the defers of the innermost K frames (all, for a return), each frame LIFO
ir_run_defers(all) :- !, nb_getval('$ir_defers', D), ir_run_exit(D, D).
ir_run_defers(K) :- nb_getval('$ir_defers', D), ir_take(K, D, Fs), ir_run_exit(Fs, D).
%% A CLEANUP RUN AT A NORMAL EXIT RUNS UNDER WHAT IS LEFT TO RUN (0.201): while a frame's bodies run, the defer stack holds the
%% bodies not run yet and the frames outside, so a call in one that throws -- a destructor declared `noexcept(false)', a
%% defer's call -- unwinds through the rest alone ([except.ctor]/2: what is destroyed is what has not been). A landing pad
%% made there ran the whole frame again, the body that threw among it: `~D() noexcept(false)' at the end of `{ D d; }' ran
%% twice and the second throw, during the unwinding, was terminate's. AND UNDER THE TRIES THAT ENCLOSE ITS FRAME
%% ([except.throw]/2: the nearest handler is one whose try was entered and not exited; `ir_tries_within/3'): a try entered in the frame or
%% deeper, which a `return', a `break' or a `goto' has left, catches nothing of its cleanups -- `D d; try { return 5; }
%% catch (int) {...}' caught the exception of d's destructor in the handler the return had left, and d was destroyed
%% again at the next return. A try recorded with D frames (`ir_try/3') encloses a frame with D frames or more outside it.
%% A landing pad's own run (`'$ir_unwinding'') makes no call that unwinds, and keeps the stack as it is. The stack and
%% the tries are the caller's again afterwards.
ir_run_exit(Fs, D) :- ( nb_current('$ir_unwinding', yes) -> ir_run_frames(Fs) ; ir_run_exit_(Fs, D), nb_setval('$ir_defers', D) ).
ir_run_exit_([], _).
ir_run_exit_([F|Fs], [_|Outer]) :- ir_run_exit_bodies(F, all, Outer), ir_run_exit_(Fs, Outer).
ir_run_exit_bodies([], _, _) :- !.
ir_run_exit_bodies(_, 0, _) :- !.
ir_run_exit_bodies([B|Bs], N, Outer) :- nb_setval('$ir_defers', [Bs|Outer]), length(Outer, LO), nb_getval('$ir_tries', T0), ir_tries_within(T0, LO, T1),
    nb_setval('$ir_tries', T1), ir_run_bodies([B]), nb_setval('$ir_tries', T0), ( N == all -> N1 = all ; N1 is N - 1 ), ir_run_exit_bodies(Bs, N1, Outer).
ir_tries_within([t(D, _)|Ts], LO, Ts1) :- D > LO, !, ir_tries_within(Ts, LO, Ts1).
ir_tries_within(Ts, _, Ts).
ir_run_frames([]).
ir_run_frames([F|Fs]) :- ir_run_bodies(F), ir_run_frames(Fs).
ir_run_bodies([]).
ir_run_bodies([eh_only(B)|Bs]) :- !, ( nb_current('$ir_unwinding', yes) -> ir_stmt(B) ; true ), ir_run_bodies(Bs).   % a cleanup that only a landing pad runs (ir_stmt_(eh_cleanup), 0.201)
ir_run_bodies([B|Bs]) :- ir_stmt(B), ir_run_bodies(Bs).
ir_take(0, _, []) :- !.
ir_take(_, [], []) :- !.
ir_take(K, [F|Fs], [F|Gs]) :- K1 is K - 1, ir_take(K1, Fs, Gs).
ir_depth(K) :- nb_getval('$ir_defers', D), length(D, K).
%% A GOTO RUNS THE DEFERS OF THE SCOPES IT LEAVES (0.133; [stmt.jump]/2: leaving a block by any jump destroys its
%% objects, and the language's `defer' runs at every exit of its scope): it was a bare branch, so `goto out;' from a
%% block skipped a C++ local's destructor and a `defer'. Each frame the lowering pushes has an id, `'$ir_bpath'' the ids
%% of the open ones (innermost first); a label records its path and how many defers its own frame holds. A goto to a
%% label already lowered (backward) runs the frames from its own down to the one it shares with the label, and, where
%% the label's frame is one of its own, the defers that frame gained since the label (`retry: std::string s = f();
%% ... goto retry;' jumps back past s, which dies); a goto to a label still ahead branches to a block of its own,
%% emitted where the label is lowered, which runs those frames under the goto's own scope (its locals, its defers),
%% then branches on. A goto from scopes with no defer branches straight to the label.
%% A goto INTO a block or over a declaration (0.138): a label records the defers of each of its frames; a goto past a
%% defer of the frame it shares with the label, or into a frame that holds a defer before the label, is refused,
%% `goto_over_defer(L)' -- the defer would run at its scope's end with its operands never set (the check refuses it
%% where it walks; this covers a defer in code only a goto skips). A backward goto into a block runs, as one in the
%% label's own frame does, the defers its shared frame gained since the label. A goto into the scope of a VLA is
%% refused, `goto_into_vla(L)' (C 6.8.6.1/1): the array's size was never computed.
ir_bpath_push :- ( nb_current('$ir_bpath', P) -> true ; P = [] ), ( nb_current('$ir_bid', N0) -> true ; N0 = 0 ),
    N is N0 + 1, nb_setval('$ir_bid', N), nb_setval('$ir_bpath', [N|P]).
ir_bpath_pop :- ( nb_current('$ir_bpath', [_|P]) -> nb_setval('$ir_bpath', P) ; true ).
ir_bpath_root(P) :- ( nb_current('$ir_bpath', P0) -> true ; P0 = [] ), reverse(P0, P).
ir_goto(L, Ln, LL) :- ir_bpath_root(GP), ( nb_current('$ir_labels', Ls) -> true ; Ls = [] ),
    (   memberchk(L-lab(LP, Counts, Vlas), Ls)
    ->  ir_common_prefix(GP, LP, CP), length(GP, NG), length(LP, NL), length(CP, NC), K is NG - NC, Enter is NL - NC,
        ir_skip_check(L, Enter, Counts, Vlas, none),
        ir_run_defers(K), nth0(Enter, Counts, LCount), ir_run_since_label(K, LCount),
        ir_end(['br label %', LL])
    ;   ir_fwd_note(L, GP), fail
    ;   nb_getval('$ir_defers', D), forall(member(F, D), F == [])
    ->  ir_end(['br label %', LL])
    ;   ir_label(G), ir_end(['br label %', G]), nb_getval('$ir_defers', D), nb_getval('$ir_env', E), nb_getval('$ccl_scope', Sc), nb_getval('$ir_tries', Tr),
        ( nb_current('$ir_fwd', Fw) -> true ; Fw = [] ), nb_setval('$ir_fwd', [fwd(L, G, Ln, GP, D, E, Sc, Tr)|Fw]) ).
ir_run_since_label(K, LCount) :- nb_getval('$ir_defers', D), length(Skip, K), append(Skip, [F|Outer], D), !, length(F, N), New is N - LCount,
    ( New > 0 -> ( nb_current('$ir_unwinding', yes) -> length(Bs, New), append(Bs, _, F), ir_run_bodies(Bs) ; ir_run_exit_bodies(F, New, Outer), nb_setval('$ir_defers', D) ) ; true ).   % under what is left to run (ir_run_exit/2, 0.201)
ir_run_since_label(_, _).
%% GNU'S ADDRESS OF A LABEL AND ITS COMPUTED GOTO (1.6.79; GCC's manual, Labels as Values): `&&L' and `goto *p;' were the reader's
%% `syntax error: could not read this item'. The address is LLVM's `blockaddress(@f, %L.L)', a `void *', in a static local's
%% table too; the goto is `indirectbr' to every label of the function whose address it takes. A goto that leaves a scope
%% whose defers, drops or destructors are pending, and a label taken so that stands where some are, are clang's `cannot
%% jump from this indirect goto statement to one of its possible targets' at the goto's line: the jump cannot run them
ir_addr_labels(Body) :- findall(N, ( ck_sub_term(X, Body), nonvar(X), X = label_addr(_, N), atom(N) ), Ns0), sort(Ns0, Ns), nb_setval('$ir_addr_labels', Ns), nb_setval('$ir_igoto_sigs', []), nb_setval('$ir_alabel_sigs', []).
ir_label_addr_text(N, V) :- nb_getval('$ir_fn', F), ir_fn_sym(F, Sym), ir_reg_name(N, LR), atomic_list_concat(['blockaddress(@', Sym, ', %L.', LR, ')'], V).
%% ... ONLY A JUMP OUT OF SUCH A SCOPE OR INTO ONE IS REFUSED (1.6.126): the goto and each label whose address the function takes
%% are compared by their blocks and the defers pending in each ('$ir_igoto_sigs', '$ir_alabel_sigs', ir_sig_agree/2) -- the
%% frames that both stand in hold the same count at the two, and a frame that the jump leaves or enters holds none. A defer
%% pending at the goto and at every label alike runs at the scope's exit after the jump as before it: `defer(p) { free(p);
%% } goto *tab[i]; one: ... two: ...' in one block was refused, as every computed goto beside a defer was. A label in the
%% scope of an array of no constant bound stays refused
ir_igoto_scope(Ln) :- ir_jump_sig(S), ( nb_current('$ir_alabel_sigs', Ls) -> true ; Ls = [] ),
    ( member(LS, Ls), \+ ir_sig_agree(S, LS) -> ir_fail(igoto_scope) ; true ),
    ( nb_current('$ir_igoto_sigs', Gs) -> true ; Gs = [] ), nb_setval('$ir_igoto_sigs', [Ln-S|Gs]).
ir_addr_label_check(L) :- nb_current('$ir_addr_labels', Ns), memberchk(L, Ns), !,
    ( ir_vla_counts(Vs), member(V, Vs), V > 0 -> S = bad ; ir_jump_sig(S) ),
    ( nb_current('$ir_igoto_sigs', Gs0) -> reverse(Gs0, Gs) ; Gs = [] ),
    ( member(GL-GS, Gs), \+ ir_sig_agree(GS, S) -> ir_line(GL), ir_fail(igoto_scope) ; true ),
    ( nb_current('$ir_alabel_sigs', Ls) -> true ; Ls = [] ), nb_setval('$ir_alabel_sigs', [S|Ls]).
ir_addr_label_check(_).
ir_jump_sig(sig(P, Cs)) :- ir_bpath_root(P), nb_getval('$ir_defers', D), findall(N, ( member(F, D), length(F, N) ), Cs0), reverse(Cs0, Cs).
ir_sig_agree(sig(GP, GC), sig(LP, LC)) :- ir_common_prefix(GP, LP, CP), length(CP, NC), K is NC + 1,
    length(GH, K), append(GH, GT, GC), length(LH, K), append(LH, LT, LC), GH == LH, \+ ( member(X, GT), X > 0 ), \+ ( member(X, LT), X > 0 ).
%% the goto's operand converts to `const void *' as clang's Sema converts it: an integer is C's `incompatible integer to pointer
%% conversion passing' with its flag and C++'s `... assigning to', another type `passing' or `assigning' of an incompatible type;
%% a function that takes no label's address has no target, clang's `indirect goto in function with no address-of-label expressions'
ir_igoto_operand(_, LL) :- LL == ptr, !.
ir_igoto_operand(T, _) :- ir_rvalue_text(T, A), ( catch(ccl_resolve_type(T, R), _, fail), ccl_is_integer(R) -> ( ccl_lang(cpp) -> W = int_conversion(int_ptr, assigning, A, 'const void *') ; W = c_int_conversion(int_ptr, passing, A, 'const void *', none) ) ; ccl_lang(cpp) -> W = igoto_assign(A) ; W = igoto_pass(A) ), ir_fail(W).
ir_label_here(L, LL) :- ir_bpath_root(LP), nb_getval('$ir_defers', D0), findall(N, ( member(F, D0), length(F, N) ), Counts),
    ir_vla_counts(Vlas), ir_fwd_check(L, LP, Counts, Vlas),
    ( nb_current('$ir_labels', Ls) -> true ; Ls = [] ), nb_setval('$ir_labels', [L-lab(LP, Counts, Vlas)|Ls]),
    ( nb_current('$ir_fwd', Fw) -> true ; Fw = [] ),
    findall(X, ( member(X, Fw), X = fwd(L, _, _, _, _, _, _, _) ), Mine),
    (   Mine == [] -> ir_block(LL)
    ;   findall(X, ( member(X, Fw), \+ X = fwd(L, _, _, _, _, _, _, _) ), Rest), nb_setval('$ir_fwd', Rest),
        ir_end(['br label %', LL]),
        ir_trampolines(Mine, LP, LL),
        ir_block(LL) ).
%% a forward goto notes its path and the defers and VLAs of its frames; its label checks what the jump skips
ir_fwd_note(L, GP) :- nb_getval('$ir_defers', D), findall(N, ( member(F, D), length(F, N) ), Counts), ir_vla_counts(Vlas),
    nb_getval('$ir_line', GLn), ( nb_current('$ir_fwdk', K0) -> true ; K0 = [] ), nb_setval('$ir_fwdk', [k(L, GP, Counts, Vlas, GLn)|K0]).   % the goto's line, for its words (1.6.79)
ir_fwd_check(L, LP, Counts, Vlas) :- ( nb_current('$ir_fwdk', K0) -> true ; K0 = [] ), nb_getval('$ir_line', Ln0), reverse(K0, K1),
    forall(member(k(L, GP, GC, GV, GLn), K1),
           ( ir_common_prefix(GP, LP, CP), length(GP, NG), length(LP, NL), length(CP, NC), Enter is NL - NC, GI is NG - NC,
             nth0(GI, GC, GN), nth0(GI, GV, GVN), nb_setval('$ir_line', GLn), ir_skip_check(L, Enter, Counts, Vlas, GN-GVN) )),   % at the goto's line, the first goto first (1.6.79)
    nb_setval('$ir_line', Ln0).
%% the frames a jump enters (the first Enter of the label's, innermost first) hold no defer and no VLA before the label;
%% the frame it shares gained none between the goto and the label (a forward goto: G its counts there)
ir_skip_check(L, Enter, Counts, Vlas, G) :-
    length(EC, Enter), append(EC, [SC|_], Counts), length(EV, Enter), append(EV, [SV|_], Vlas),
    ( member(N, EC), N > 0 -> ir_fail(goto_over_defer(L)) ; true ),
    ( member(N, EV), N > 0 -> ir_fail(goto_into_vla(L)) ; true ),
    ( G = GN-GVN -> ( SC > GN -> ir_fail(goto_over_defer(L)) ; true ), ( SV > GVN -> ir_fail(goto_into_vla(L)) ; true ) ; true ).
ir_vla_counts(Vs) :- nb_getval('$ir_env', E), findall(N, ( member(F, E), aggregate_all(count, member(_-loc(_, arr(vla(_), _)), F), N) ), Vs).
ir_trampolines([], _, _).
ir_trampolines([fwd(L, G, Ln, GP, D, E, Sc, Tr)|Ts], LP, LL) :- ir_block(G), ir_line(Ln),   % under the goto's tries too (0.201): a destructor of a frame inside a try that the jump leaves throws to that try's handlers
    ir_common_prefix(GP, LP, CP), length(GP, NG), length(CP, NC), K is NG - NC,
    ( nb_current('$ir_asm_tramps', AT), memberchk(G, AT), ir_take(K, D, Fs), ir_frames_run(Fs) -> ir_fail(asm_goto_over_defer(L)) ; true ),   % an `asm goto''s edge runs no cleanup (ir_asm_goto/3, 0.231)
    nb_getval('$ir_env', E0), nb_getval('$ir_defers', D0), nb_getval('$ccl_scope', Sc0), nb_getval('$ir_tries', Tr0),
    nb_setval('$ir_env', E), nb_setval('$ir_defers', D), nb_setval('$ccl_scope', Sc), nb_setval('$ir_tries', Tr),
    (   catch(ir_run_defers(K), Err, ( nb_setval('$ir_env', E0), nb_setval('$ir_defers', D0), nb_setval('$ccl_scope', Sc0), nb_setval('$ir_tries', Tr0), throw(Err) ))
    ->  nb_setval('$ir_env', E0), nb_setval('$ir_defers', D0), nb_setval('$ccl_scope', Sc0), nb_setval('$ir_tries', Tr0)
    ;   nb_setval('$ir_env', E0), nb_setval('$ir_defers', D0), nb_setval('$ccl_scope', Sc0), nb_setval('$ir_tries', Tr0), fail ),
    ir_end(['br label %', LL]), ir_trampolines(Ts, LP, LL).
ir_common_prefix([X|Xs], [Y|Ys], [X|Zs]) :- X == Y, !, ir_common_prefix(Xs, Ys, Zs).
ir_common_prefix(_, _, []).
%% `ASM GOTO''S EDGE RUNS NO CLEANUP (0.231): a jump to its label that would run a frame's body at its exit -- a destructor,
%% a `defer', an own array's drain, a handler's end -- is refused, `asm_goto_over_defer(L)', as clang refuses it ("cannot
%% jump from this asm goto statement to one of its possible targets"; g++ 13 takes it and runs no destructor). A label
%% behind is asked here: the frames the jump leaves, and what the frame it shares gained since the label; one ahead where
%% it is lowered, the edge's trampoline marked in `'$ir_asm_tramps'' (ir_trampolines/3). Leaving a VLA's scope runs
%% nothing and is taken; entering it, or passing a defer forward, is refused as a goto's is (ir_skip_check/5)
ir_asm_goto(L, Ln, LL) :- ir_bpath_root(GP), ( nb_current('$ir_labels', Ls) -> true ; Ls = [] ), nb_getval('$ir_defers', D),
    (   memberchk(L-lab(LP, Counts, _), Ls)
    ->  ir_common_prefix(GP, LP, CP), length(GP, NG), length(LP, NL), length(CP, NC), K is NG - NC, Enter is NL - NC,
        ir_take(K, D, Fs), ( ir_frames_run(Fs) -> ir_fail(asm_goto_over_defer(L)) ; true ),
        (   length(Skip, K), append(Skip, [SF|_], D), nth0(Enter, Counts, LCount), length(SF, NS), New is NS - LCount, New > 0,
            length(Nb, New), append(Nb, _, SF), ir_frames_run([Nb])
        ->  ir_fail(asm_goto_over_defer(L))
        ;   true ),
        ir_goto(L, Ln, LL)
    ;   forall(member(F, D), F == []) -> ir_goto(L, Ln, LL)
    ;   ir_goto(L, Ln, LL), nb_getval('$ir_fwd', [fwd(_, G, _, _, _, _, _, _)|_]),
        ( nb_current('$ir_asm_tramps', T0) -> true ; T0 = [] ), nb_setval('$ir_asm_tramps', [G|T0]) ).
ir_frames_run(Fs) :- member(F, Fs), member(B, F), B \= eh_only(_), !.

%% ---- types -------------------------------------------------------------------------
ir_type(T, LL) :- ir_scoped_type(T), !, ir_type_nocache(T, LL).                % a type that a scope's object gives: never kept (1.6.2)
ir_type(T, LL) :- ccl_cached('$ir_tcache', T, LL, ir_type_nocache(T, LL)).      % asked 2300 times for 170 lines: kept per type term
%% A TYPE THAT AN OBJECT OF A SCOPE GIVES IS THAT SCOPE'S (1.6.2; the forms beside the review's ninth item): `__typeof__(b)'
%% is the type of the b in scope where the type stands, and two blocks that declare b with two types give one term,
%% base([], [typeof(id(b))]), two types. The cache kept the term's first answer: `{ int b = 1; __typeof__(b) u = b; } {
%% double b = 2.5; __typeof__(b) u = b; }' made the second u an i32 that the lowering read as a double (9.88131e-324),
%% and ccllib's gcd over a long, whose text declares `__typeof__(alg_a) alg_t' in each expansion, looped for ever. A
%% term that holds a typeof of an expression -- in its specifiers, an array's element or a function's parts -- is
%% resolved again at each ask: in C++, where the reader keeps a typeof outside a C text for the passes (GNU's __typeof__
%% of a block's object printed 9.88131e-324 for 2.5), and in C where the reader could not type the operand -- it resolves
%% every other typeof as it reads it (ccl_typeof_here/2); a pointer is a `ptr' whatever it points to
ir_scoped_type(base(_, S)) :- !, memberchk(typeof(X), S), \+ ccl_type_term(X).
ir_scoped_type(arr(_, E)) :- !, ir_scoped_type(E).
ir_scoped_type(fn(R, Ps, _)) :- ( ir_scoped_type(R) -> true ; member(P, Ps), compound(P), arg(1, P, PT), ir_scoped_type(PT) -> true ).
ir_type_nocache(T, LL) :- ccl_resolve_type(T, T1), ir_type_(T1, LL).
ir_type_(base(_, S), LL) :- !, ir_base(S, LL).
ir_type_(ptr(_, _), ptr) :- !.
ir_type_(ref(_, _), ptr) :- !.                                           % C++: a reference is a pointer in memory
ir_type_(rref(_, _), ptr) :- !.
ir_type_(block(_, _), ptr) :- !.
ir_type_(fn(_, _, _), ptr) :- !.
ir_type_(memptr(_, _, F), '{ ptr, i64 }') :- ccl_resolve_type(F, fn(_, _, _)), !.   % A POINTER TO MEMBER FUNCTION IS `{ ptr, adj }' (0.100), the Itanium ABI's 16 bytes: the function's address, or 1 + the slot's byte offset for a virtual one; the desugaring reads `.ptr' and tests the bit (cpp_memptr_call)                           % A POINTER TO MEMBER FUNCTION IS THE ADDRESS of the function this compiler emits for that method, whose first parameter is the object
ir_type_(memptr(_, _, _), i64) :- !.                                      % a pointer to a DATA member: its byte offset (0.99)
ir_type_(arr(NE, E), LL) :- !, ir_type(E, EL), ( ccl_const_eval(NE, N) -> true ; N = 0 ), atomic_list_concat(['[', N, ' x ', EL, ']'], LL).   % a flexible member: [0 x T]
ir_type_(T, _) :- ir_fail(type(T)).
ir_base(S, void) :- memberchk(void, S), !.
ir_base(S, ptr) :- memberchk(nullptr_t, S), !.   % `std::nullptr_t' (0.206): a null `ptr'
ir_base(S, LL) :- memberchk('_Complex', S), !, ccl_complex_real(base([], S), R), ir_type(R, E), atomic_list_concat(['{ ', E, ', ', E, ' }'], LL).   % C's complex types: two components (0.100); `{ i32, i32 }' for a `_Complex int' (0.103)
ir_base(S, fp128) :- memberchk('__float128', S), !.   % GNU's quad (1.6.96)
ir_base(S, LL) :- memberchk(double, S), memberchk(long, S), !, ( ccl_long_double(x87) -> LL = x86_fp80 ; ccl_long_double(quad) -> LL = fp128 ; LL = double ).   % an IEEE quad on Linux aarch64 (0.131)   % LONG DOUBLE IS x87's 80-BIT TYPE on x86-64 (0.108), sixteen bytes aligned sixteen, as the SysV ABI and glibc have it; a double elsewhere
ir_base(S, double) :- memberchk(double, S), !.
ir_base(S, float) :- memberchk(float, S), !.
ir_base(S, half) :- memberchk('_Float16', S), !.
ir_base(S, LL) :- memberchk(bitint(E), S), !, ccl_bitint_width(E, W), atom_concat(i, W, LL).   % C23's _BitInt(N) is LLVM's iN, exactly
ir_base(S, LL) :- ccl_decimal_spec(S, K), !, ir_dec_ll(K, LL).   % C23's decimal floating types (0.129): carried as float, double, fp128 (below)
ir_base(S, i128) :- memberchk('__int128', S), !.   % GNU's 128-bit integer (0.117): LLVM's own i128, sixteen bytes aligned sixteen
ir_base(S, i8) :- ( memberchk(char, S) ; memberchk('_Bool', S) ; memberchk(bool, S) ; memberchk(char8_t, S) ), !.   % C++'s bool: a byte in memory, as clang has it; char8_t too
ir_base(S, i16) :- ( memberchk(short, S) ; memberchk(char16_t, S) ), !.
ir_base(S, i32) :- ( memberchk(wchar_t, S) ; memberchk(char32_t, S) ), !.   % LP64: wchar_t is four bytes and signed, char32_t four and unsigned -- libc++'s __find of an int goes through __constexpr_wmemchr
ir_base(S, i64) :- memberchk(long, S), !.
ir_base(S, i32) :- ( memberchk(int, S) ; memberchk(unsigned, S) ; memberchk(signed, S) ), !.
ir_base([enum(_, [enum_base(T)|_])], LL) :- !, ir_type(T, LL).   % `enum E : size_t' is an i64, and a conversion to size_t is none
ir_base([enum(Tag, Ms0)], i64) :- ccl_enum_tag_members(Tag, Ms0, Ms), ccl_enum_best(Ms, base(_, S)), memberchk(long, S), !.   % an enum that a long holds (1.6.109, ccl_enum_best/2)
ir_base([enum(_, _)], i32) :- !.
ir_base([enum_class(_, _)], i32) :- !.
ir_base([class(_, N, _, _)], _) :- !, ir_fail(class(N)).                 % M6's next step
ir_base(S, _) :- memberchk(auto, S), !, ir_fail(auto).
ir_base([struct(Tag, Ms)], LL) :- !, ir_struct(Tag, Ms, LL).
%% a union is a scalar of its alignment (so it lies where C puts it) padded
%% to its size; every member is read and written at its address
ir_base([union(Tag, Ms0)], LL) :- !,
    ( Ms0 == none -> ( ccl_tag(Tag, Ms) -> true ; ir_fail(union(Tag)) ) ; Ms = Ms0 ),
    ccl_union_layout(Ms, 0, 1, N0, A0), ccl_tag_size(Ms, N0, A0, N, A), ir_union_type(N, A, LL).   % the size ccl_size_align/3 gives it, an `alignas' or `aligned' union's too (0.203: it was the members' alone)
%% A VECTOR TYPE (0.162) is LLVM's `<N x T>' of its element, a bool vector of clang's `ext_vector_type' `<N x i1>' (its lanes
%% bits, its bytes the layout's: ccl_size_align/3)
ir_base([vec(K, N, E)], LL) :- !, ( K == ext, ccl_vector_bool_elem(E) -> EL = i1 ; ir_type(E, EL) ), atomic_list_concat(['<', N, ' x ', EL, '>'], LL).
ir_base([typedef(N)], _) :- ir_cpp_unknown_name(N), !, ir_type_refuse(unknown_type(N)).   % C++: A PLAIN TYPE NAME OF THE PROGRAM'S THAT NOTHING DECLARES is clang++'s `unknown type name 'U'' (1.6.60, ir_cpp_unknown_name/1), where it was `typedef(U)'
ir_base([typedef(N)], _) :- !, ir_fail(typedef(N)).
ir_base(S, _) :- ir_fail(specs(S)).
ir_union_type(N, A, LL) :-
    ( A >= 8 -> H = i64, HS = 8 ; A =:= 4 -> H = i32, HS = 4 ; A =:= 2 -> H = i16, HS = 2 ; H = i8, HS = 1 ),
    Pad is N - HS,
    ( HS =:= 1 -> atomic_list_concat(['[', N, ' x i8]'], LL)
    ; Pad =:= 0 -> atomic_list_concat(['{ ', H, ' }'], LL)
    ; atomic_list_concat(['{ ', H, ', [', Pad, ' x i8] }'], LL) ).
ir_is_union(T) :- ccl_resolve_type(T, base(_, [union(_, _)])).
%% a struct type is named once, shaped from its layout (ir_struct_shape/3)
ir_struct(Tag, Ms0, Name) :-
    ( Ms0 == none -> ( ccl_tag(Tag, Ms) -> true ; ir_fail(struct(Tag)) ) ; Ms = Ms0 ),
    ( Tag == anon -> ir_anon_name(Ms, Name) ; atom_concat('struct.', Tag, N0), ir_sym_text(N0, N1), atom_concat('%', N1, Name) ),   % quoted past ASCII (0.196)
    nb_getval('$ir_structs', Ss),
    (   memberchk(Name-_, Ss) -> true
    ;   nb_setval('$ir_structs', [Name-pending|Ss]),
        ir_struct_shape(Ms, Elems, Map, Pk), ir_join(Elems, ', ', Body),
        ( Pk == packed -> nb_getval('$ir_packed', Pks), nb_setval('$ir_packed', [Name|Pks]), atomic_list_concat([Name, ' = type <{ ', Body, ' }>'], Def)
        ; atomic_list_concat([Name, ' = type { ', Body, ' }'], Def) ),
        nb_getval('$ir_structs', Ss1), ir_replace(Ss1, Name, Def, Ss2), nb_setval('$ir_structs', Ss2),
        nb_getval('$ir_maps', Maps), nb_setval('$ir_maps', [Name-shape(Elems, Map)|Maps]) ).
%% the LLVM shape of a struct, from its C layout: an element per plain member,
%% one [K x i8] per run of bitfields (the bytes their bits span; runs split
%% where a byte is not shared), padding wherever C's offset is past LLVM's
%% natural one and at the tail; the map says which element a member is and,
%% for a bitfield, its bits within the run: m(Name, Index, T, none | bf(RunLL, BitOff, Width, Signed))
ir_struct_shape(Ms, Elems, Map, Mode) :-
    ccl_members_layout(Ms, Lays, Size0, A0), ccl_tag_size(Ms, Size0, A0, Size, Al),   % the LLVM shape agrees with ccl_size_align: an EMPTY C++ class is one byte there (so two of them have two addresses and an array of three is three bytes), and an `alignas' class is padded to the size its alignment gives it
    ir_overlap_names(Ms, Ov), ( ir_lays_unaligned(Lays) -> Mode = packed ; Mode = natural ),   % a member C lays where LLVM cannot put it, a PACKED struct's (0.203): LLVM's packed struct, its padding explicit
    ir_shape(Mode, Ov, Lays, 0, 0, Elems0, Map0, Cur),
    ( Mode == packed -> ir_map_ualign(Map0, Lays, Al, Map) ; Map = Map0 ),
    ( Size > Cur -> Pad is Size - Cur, atomic_list_concat(['[', Pad, ' x i8]'], PadEl), append(Elems0, [PadEl], Elems1) ; Elems1 = Elems0 ),
    ( Mode == natural, Al > 1, ( member(E, Elems1), sub_atom(E, 0, 2, _, '<{') ; ir_lays_ll_align(Lays, LA), LA < Al ) -> ir_align_forcer(Al, F), append(Elems1, [F], Elems) ; Elems = Elems1 ).   % a struct holding a PACKED base keeps its own alignment to LLVM (0.135): a zero-length array of it, last, which takes no byte -- and so does one whose elements LLVM aligns below C's alignment (0.203: an `alignas' struct, one holding a packed struct)
%% A MEMBER THAT C LAYS WHERE LLVM CANNOT PUT IT (0.203): its offset no multiple of its LLVM alignment -- GCC's `packed' on a struct
%% or a member lays them so; LLVM's natural struct puts each element at its own alignment
ir_lays_unaligned(Lays) :- member(lay(_, T, Off, none), Lays), ir_type_ll_align(T, A), A > 1, Off mod A =\= 0, !.
%% the LLVM alignment of the elements of a natural shape: the largest of its plain members'
ir_lays_ll_align(Lays, LA) :- findall(A, ( member(lay(_, T, _, none), Lays), ( once(ccl_resolve_type(T, T1)), ccl_vbase_kind(T1, nv(_)) -> A = 1 ; ir_type_ll_align(T, A) ) ), As), ( As == [] -> LA = 1 ; max_list(As, LA) ).   % a `.nv' base is bytes there, aligned at one (0.235): `C3.nv' over a `C2.nv' of twelve bytes and an int was aligned at four to LLVM, and a class laid it at 12 where C lays it at 16
%% THE ALIGNMENT LLVM GIVES A TYPE (0.203): C's own, its `aligned' and `packed' qualifiers apart, but for a struct whose LLVM type is
%% PACKED (aligned at one, ir_struct/3) and a union's, whose LLVM type is a scalar of at most eight bytes (ir_union_type/3)
ir_type_ll_align(T, A) :- once(ccl_resolve_type(T, T1)), ir_type_ll_align_(T1, A).
ir_type_ll_align_(arr(_, E), A) :- !, ir_type_ll_align(E, A).
ir_type_ll_align_(base(_, [struct(Tag, Ms)]), A) :- !, ir_type(base([], [struct(Tag, Ms)]), LL), nb_getval('$ir_packed', Pks), ( memberchk(LL, Pks) -> A = 1 ; ccl_size_align(base([], [struct(Tag, Ms)]), _, A0) -> A = A0 ; A = 1 ).
ir_type_ll_align_(base(_, [union(Tag, Ms)]), A) :- !, ( ccl_size_align(base([], [union(Tag, Ms)]), _, A0) -> A is min(A0, 8) ; A = 1 ).
ir_type_ll_align_(base(_, S), A) :- !, ( ccl_size_align(base([], S), _, A) -> true ; A = 1 ).
ir_type_ll_align_(ptr(_, _), 8) :- !.
ir_type_ll_align_(T, A) :- ( ccl_size_align(T, _, A) -> true ; A = 1 ).
%% A PACKED STRUCT'S MEMBER IS LOADED AND STORED AT THE ALIGNMENT ITS PLACE HAS (0.203): the largest power of two that divides both
%% the struct's alignment and the member's offset, where it is below the member's own -- the qualifier `ualign(K)' on the member's
%% type in the shape's map, which a load and a store read (ir_ualign_q/2); a member C lays at its own alignment needs none
ir_map_ualign([], _, _, []).
ir_map_ualign([m(N, Idx, T, none)|Ms], Lays, Al, [m(N, Idx, T1, none)|Ms1]) :- integer(Idx), memberchk(lay(N, _, Off, none), Lays), ir_type_ll_align(T, NA), ir_place_align(Al, Off, K), K < NA, !,
    ir_add_ualign(K, T, T1), ir_map_ualign(Ms, Lays, Al, Ms1).
ir_map_ualign([M|Ms], Lays, Al, [M|Ms1]) :- ir_map_ualign(Ms, Lays, Al, Ms1).
ir_place_align(Al, Off, K) :- ( Off =:= 0 -> K = Al ; K0 is Off /\ (-Off), K is min(Al, K0) ).
ir_add_ualign(K, base(Q, S), base([ualign(K)|Q], S)) :- !.
ir_add_ualign(K, ptr(Q, T), ptr([ualign(K)|Q], T)) :- !.
ir_add_ualign(K, arr(N, E), arr(N, E1)) :- !, ir_add_ualign(K, E, E1).
ir_add_ualign(_, T, T).
ir_ualign_q(T, K) :- ( T = base(Q, _) ; T = ptr(Q, _) ), memberchk(ualign(K), Q), !.
ir_ualign_q(T, K) :- ir_talign_low(T, K).
%% A TYPE A TYPEDEF ALIGNS BELOW ITS NATURAL ALIGNMENT (0.203; GCC's `aligned' on a typedef, `taligned(E)'): every load and store of
%% it at that alignment -- `*(const u32u *) p' over `typedef uint32_t u32u __attribute__((aligned(1)))' is the idiom of an unaligned read
ir_talign_low(T, K) :- ( T = base(Q, S) ; T = ptr(Q, _), S = none ),
    ( memberchk(taligned(E), Q) -> true ; S = [typedef(N)], atom(N), catch(once(ccl_resolve_type(T, T1)), _, fail), ( T1 = base(Q1, _) ; T1 = ptr(Q1, _) ), memberchk(taligned(E), Q1) ),
    ccl_const_eval(E, K), ir_type_ll_align(T, NA), K < NA, !.
%% A BASE THAT LENDS ITS TAIL PADDING (0.135; ccl_data_size/2) is a PACKED struct of its own elements to its data size, `<{ ptr, i32 }>'
%% for `struct B { virtual int f(); int x; }', so what follows lies inside B's sixteen bytes as C lays it; its members are reached
%% through B's own type from its address, as any base's are. A struct holding one ends with `[0 x i64]', which gives it back the
%% alignment the packed element (aligned 1) would take from it -- an element of it in another struct lies where C puts it.
ir_overlap_names(Ms, Ov) :- findall(N, ( member(member(_, N, W), Ms), ccl_overlapping(N, W) ), Ov).
ir_packed_shape(T1, DS, Elems, Map) :- ccl_members_of_(T1, Ms), ccl_members_layout(Ms, Lays, _, _), ir_overlap_names(Ms, Ov),
    ir_shape(packed, Ov, Lays, 0, 0, Elems0, Map, Cur),
    ( DS > Cur -> Pad is DS - Cur, atomic_list_concat(['[', Pad, ' x i8]'], PadEl), append(Elems0, [PadEl], Elems) ; Elems = Elems0 ).
ir_packed_base(T1, DS, LL) :- ir_packed_shape(T1, DS, Elems, _), ir_join(Elems, ', ', Body), atomic_list_concat(['<{ ', Body, ' }>'], LL).
ir_align_forcer(A, F) :- ( A =:= 2 -> T = i16 ; A =:= 4 -> T = i32 ; A =:= 8 -> T = i64 ; atomic_list_concat(['<', A, ' x i8>'], T) ), atomic_list_concat(['[0 x ', T, ']'], F).
ir_shape(_, _, [], Cur, _, [], [], Cur).
ir_shape(Mode, Ov, [lay(N, T, Off, empty)|Ls], Cur, Idx, Elems, Map, End) :- !,   % a `[[no_unique_address]]' empty member: NO element (0.96) -- its offset is the ABI's (ccl_members_layout_: 0, or past the data where its own type is there already), which may lie BEFORE the running position, so its address is a byte offset from the object (ir_member_slot), not an element's
    Map = [m(N, empty(Off), T, empty)|Map1],
    ir_shape(Mode, Ov, Ls, Cur, Idx, Elems, Map1, End).
ir_shape(Mode, Ov, [lay(N, T, Off, none)|Ls], Cur, Idx, Elems, Map, End) :- !,
    ccl_resolve_type(T, T1), ccl_size_align(T1, S0, _),
    (   ccl_vbase_kind(T1, nv(_)) -> atomic_list_concat(['[', S0, ' x i8]'], LL), Nat = Cur, S = S0   % a `.nv' base is its data size of bytes, so what follows may use its tail padding
    ;   memberchk(N, Ov), ccl_overlap_size(T1, S0, DS) -> ir_packed_base(T1, DS, LL), Nat = Cur, S = DS   % ... and so is a base that lends its tail padding (0.135), packed
    ;   S = S0, ir_type(T, LL), ( Mode == packed -> Nat = Cur ; ir_type_ll_align(T, LA), ccl_round_up(Cur, LA, Nat) ) ),   % where LLVM puts the element: at ITS alignment (0.203), which an `_Alignas' member's C offset passes -- padded so, LLVM's offset is C's
    ir_pad_to(Off, Nat, Cur, Idx, Elems, Elems1, Idx1),
    Elems1 = [LL|Elems2], Cur1 is Off + S, Idx2 is Idx1 + 1,
    Map = [m(N, Idx1, T, none)|Map1],
    ir_shape(Mode, Ov, Ls, Cur1, Idx2, Elems2, Map1, End).
ir_shape(Mode, Ov, [lay(N, T, Off, Bits)|Ls], Cur, Idx, Elems, Map, End) :-
    ir_bit_run([lay(N, T, Off, Bits)|Ls], none, none, Run, Rest, Start, Last),
    K is Last - Start + 1,
    ir_pad_to(Start, Start, Cur, Idx, Elems, Elems1, Idx1),
    atomic_list_concat(['[', K, ' x i8]'], El), Elems1 = [El|Elems2], RBits is K * 8, atom_concat(i, RBits, RunLL),
    ir_run_map(Run, Idx1, Start, RunLL, Map1), append(Map1, Map2, Map),
    Cur1 is Start + K, Idx2 is Idx1 + 1,
    ir_shape(Mode, Ov, Rest, Cur1, Idx2, Elems2, Map2, End).
%% padding when the member's offset is past where LLVM would put it
ir_pad_to(Off, Nat, Cur, Idx, Elems, Elems1, Idx1) :-
    ( Off > Nat, Off > Cur -> Pad is Off - Cur, atomic_list_concat(['[', Pad, ' x i8]'], PadEl), Elems = [PadEl|Elems1], Idx1 is Idx + 1 ; Elems = Elems1, Idx1 = Idx ).
%% the consecutive bitfields whose bytes chain (each one's first byte within the run so far)
ir_bit_run([lay(N, T, Off, bits(BOff, W, U))|Ls], S0, L0, [lay(N, T, Off, bits(BOff, W, U))|Run], Rest, Start, Last) :-
    First is Off + BOff // 8, LastB is Off + (BOff + W - 1) // 8,
    ( S0 == none -> true ; First =< L0 + 0 ), !,
    ( S0 == none -> S1 = First ; S1 = S0 ), ( L0 == none -> L1 = LastB ; L1 is max(L0, LastB) ),
    ir_bit_run(Ls, S1, L1, Run, Rest, Start, Last).
ir_bit_run(Ls, Start, Last, [], Ls, Start, Last).
ir_run_map([], _, _, _, []).
ir_run_map([lay(N, T, Off, bits(BOff, W, _))|Ls], Idx, Start, RunLL, [m(N, Idx, T, bf(RunLL, ROff, W, Signed))|Ms]) :-
    ROff is Off * 8 + BOff - Start * 8, ( ir_signed(T) -> Signed = true ; Signed = false ),
    ir_run_map(Ls, Idx, Start, RunLL, Ms).
%% a member's slot: an address, or bf(Address, RunLL, BitOff, Width, Signed) for a bitfield
ir_class_pointee(T, Name) :- ccl_resolve_type(T, ptr(_, PT)), ccl_resolve_type(PT, base(_, [struct(Name, _)])), atom(Name).
%% ... and a class may have SEVERAL base sub-objects since 0.88 (`$base', then `$base$2' ...: std::tuple's leaves),
%% so the route is found once and walked, rather than each walk finding its own
ir_base_path(D, A) :- ir_base_route(D, A, _), !.
ir_base_route(D, A, Route) :- ir_empty_base_of(D, A, Route), !.   % AN EMPTY BASE at its place in the class that names it (0.235): `C0 *' of a `C3 : virtual C1' over `C1 : C0 { ... }' is C1's, where no route was found and the pointer stayed the object's
ir_base_route(D, A, [BN|Rest]) :- ccl_members_of(base([], [struct(D, none)]), Ms0), ( ccl_vbase_kind(base([], [struct(D, none)]), nv(VT)) -> Ms1 = [member(VT, '$base', none)|Ms0] ; Ms1 = Ms0 ), ccl_vbase_refs(base([], [struct(D, none)]), Rs), append(Ms1, Rs, Ms), member(member(MT, BN, _), Ms), ir_base_member(BN),   % a later virtual base's slot too (0.172)
    ccl_resolve_type(MT, base(_, [struct(B, _)])), ( ( B == A ; atom(A), atom_concat(A, '.nv', B) ) -> Rest = [] ; ir_base_route(B, A, Rest) ).   % a diamond's later path is the class's `.nv' form (0.110)
ir_base_member('$base') :- !.
ir_base_member(N) :- atom(N), sub_atom(N, 0, 6, _, '$base$').
ir_empty_base_of(D, A, ['$empty'(E)|Rest]) :- catch(ccl_tag(D, Ms), _, fail), is_list(Ms), member(empty_sub(T, _), Ms), catch(ccl_resolve_type(T, base(_, [struct(E, _)])), _, fail), ( E == A -> Rest = [] ; E \== D, ir_empty_base_of(E, A, Rest) ), !.   % its place `$empty'(E)' (ccl_empty_bases_at/11)
ir_base_hops(V, D, A, V1) :- ir_base_route(D, A, Route), !, ir_base_walk(V, D, Route, V1).
ir_base_walk(V, _, [], V) :- !.
ir_base_walk(V, D, [BN|Rest], V1) :- ir_member_slot(V, base([], [struct(D, none)]), BN, S, MT), ir_slot_addr(S, P), ccl_resolve_type(MT, base(_, [struct(B, _)])), ir_base_walk(P, B, Rest, V1).   % an empty base's place is an address, of no element (0.235)
%% ... and the same walk for a REFERENCE bound to a derived object (`const A &r = x', `f(x)' over an `A &'): the
%% address the bind takes is the sub-object's
%% A CAST TO A REFERENCE IS A CONVERSION OF ITS OWN, and the offset is from the OPERAND's class to the
%% CAST's target: `ccl_type_of' of the cast answers that target, so taken whole the two classes were
%% equal, no hops were walked and the object's own address went out --
%% `L1::sw(static_cast<L1 &>(o))', which is how libc++'s tuple swaps its leaves, then swapped the
%% second leaf of `this' with the FIRST of the argument. The cast's own conversion is made here, and
%% whatever the binding still needs after it (a base of the target) follows on the result.
ir_ref_to(E, RefT, P) :- ir_string_literal(E), ir_ref_pointee(RefT, PT), ccl_resolve_type(PT, arr(_, _)), !, ir_expr(E, P, _, _).   % A STRING LITERAL IS AN LVALUE ARRAY ([expr.prim.literal]/1; 0.167): a reference to an array binds the literal's own global, where a temporary pointer to it was bound and read as the characters
ir_ref_to(E0, RefT, P) :- ir_ref_cast(E0, T, E), !, ir_ref_to(E, T, P0), ( catch(ccl_type_of(E, ET), _, fail) -> ir_ref_hops_down(P0, ET, T, P1) ; P1 = P0 ), ir_ref_hops(P1, T, RefT, P).
ir_ref_to(E, RefT, P) :- ir_ref_converts(E, RefT, RT), !, ir_ref_convert(E, RT, P).
ir_ref_to(E, RefT, P) :- ir_ref_of(E, P0), ( ccl_type_of(E, ET) -> true ; ET = unknown ),
    (   ir_fn_designator(ET), ir_ref_pointee(RefT, PT), ccl_resolve_type(PT, ptr(_, _))
    ->  ir_fresh(P), ir_alloca_typed(P, ptr([], base([], [void]))), ir_ins(['store ptr ', P0, ', ptr ', P])   % A FUNCTION BOUND TO A REFERENCE TO A POINTER converts first ([conv.func]) and the reference binds the TEMPORARY pointer ([dcl.init.ref]/5): the function's address IS the value a reference to a function carries, and handed on as the pointer's address libc++'s `__tuple_leaf(_Tp &&)' over `int (*const &)(int, int, int)' loaded the CODE of `add3' as the pointer -- std::bind_front jumped into its own callee's bytes
    ;   ir_ref_hops(P0, ET, RefT, P) ).
ir_fn_designator(T) :- ccl_resolve_type(T, T1), ( T1 = ref(_, F) ; T1 = rref(_, F) ; T1 = F ), ccl_resolve_type(F, fn(_, _, _)), !.
ir_ref_pointee(ref(_, T), T).
ir_ref_pointee(rref(_, T), T).
ir_string_literal(str(_)).
ir_string_literal(wstr(_)).
ir_string_literal(u16str(_)).
ir_string_literal(u32str(_)).
ir_string_literal(u8str(_)).
ir_ref_cast(cast(T, E), T, E) :- ( T = ref(_, _) ; T = rref(_, _) ).
ir_ref_cast(ccast(_, T, E), T, E) :- ( T = ref(_, _) ; T = rref(_, _) ).   % a C++ cast keeps its word to here
%% A REFERENCE TO AN ARITHMETIC TYPE BOUND TO AN EXPRESSION OF ANOTHER ARITHMETIC TYPE binds a TEMPORARY of the referent's
%% type, initialized from the expression ([dcl.init.ref]/5.4; 0.117). `std::max<size_t>(2 * n, 1)' hands the int `1' to a
%% `const size_t &', and the temporary was made as wide as the int -- four bytes read as eight, the upper four whatever the
%% stack held -- so `std::deque' asked for a map of 8589934593 pointers and crashed; `const size_t &r = 3' alike. The two
%% types are compared by their LLVM types (an int and a `const unsigned &' share their bits and need no copy), and a `bool'
%% by its own rule: whatever is not 0 becomes 1. A reference MEMBER bound in a constructor is bound so too (ir_bind_into).
ir_ref_converts(E, RefT, RT) :-
    (   RefT = rref(_, PT) -> true ; RefT = ref(_, PT) ), ccl_resolve_type(PT, RT), ir_arith_value(RT),
    (   RefT = rref(_, _) -> true ; RT = base(Qs, _), memberchk(const, Qs) ),   % only a reference that may bind a temporary: a `T &&', a `const T &' -- a non-const lvalue reference binds a reference-related lvalue and nothing else, so it keeps the lvalue's address whatever the inference says of its type
    catch(ccl_type_of(E, ET0), _, fail), ET0 \== unknown, ccl_unref(ET0, ET1), ccl_resolve_type(ET1, ET), ir_arith_value(ET),
    ir_type(RT, RL), ir_type(ET, EL),
    (   RL \== EL -> true ; ir_is_bool(RT), \+ ir_is_bool(ET) ).
ir_ref_convert(E, RT, P) :-
    ir_type(RT, RL), ir_expr(E, V0, T0, L0), ir_const_conv_warn(E, T0, RT), ir_convert(V0, T0, L0, RT, RL, V),   % its conversion's words (1.6.116)
    ir_fresh(P), ir_alloca_typed(P, RT), ir_ins(['store ', RL, ' ', V, ', ptr ', P]).
ir_arith_value(T) :- ccl_is_arith(T), \+ ccl_is_complex(T).
ir_ref_hops(P0, ET, RefT, P) :- ( ET \== unknown, ccl_unref(ET, ET1), ccl_resolve_type(ET1, base(_, [struct(D, _)])), ccl_unref(RefT, RT), ccl_resolve_type(RT, base(_, [struct(A, _)])), D \== A, ir_base_path(D, A) -> ir_base_hops(P0, D, A, P) ; P = P0 ).
ir_ref_hops_down(P0, ET, RefT, P) :- ( ET \== unknown, ccl_unref(ET, ET1), ccl_resolve_type(ET1, base(_, [struct(B, _)])), ccl_unref(RefT, RT), ccl_resolve_type(RT, base(_, [struct(D, _)])), D \== B, \+ ir_base_path(B, D), ir_down_offset(D, B, Off), Off > 0 -> Neg is -Off, ir_fresh(P), ir_ins([P, ' = getelementptr inbounds i8, ptr ', P0, ', i64 ', Neg]) ; P = P0 ).   % `static_cast<D &>(rb)' (0.134): the downward conversion of a reference, which no null can be
%% the offset of the base B in the derived class D, along a route of non-virtual bases (a virtual base's offset is the
%% table's to say, and no static_cast goes down from one)
ir_down_offset(D, B, Off) :- atom(D), atom(B), ir_base_route(D, B, Route), ir_route_plain(D, Route), ir_route_desig(Route, Des), ccl_offsetof(base([], [struct(D, none)]), Des, Off), !.
ir_route_plain(_, []).
ir_route_plain(C, [H|Hs]) :- ( H == '$base' -> \+ ccl_vbase_kind(base([], [struct(C, none)]), _) ; true ), ir_member_slot_type(C, H, MT), ccl_resolve_type(MT, base(_, [struct(N, _)])), ir_route_plain(N, Hs).
ir_member_slot_type(C, H, MT) :- ccl_members_of(base([], [struct(C, none)]), Ms), memberchk(member(MT, H, _), Ms).
ir_member_slot(Base, ST, N, Slot, T) :- ccl_resolve_type(ST, memptr(_, _, F)), ccl_resolve_type(F, fn(_, _, _)), !,   % the two fields of a pointer to member function (0.100): `pm.ptr' and `pm.adj', which the call the desugaring builds reads
    ( N == ptr -> Idx = 0, T = ptr([], base([], [void])) ; N == adj -> Idx = 1, T = base([], [long]) ; ir_fail(no_member(N, ST)) ),
    ir_fresh(Slot), ir_ins([Slot, ' = getelementptr inbounds { ptr, i64 }, ptr ', Base, ', i32 0, i32 ', Idx]).
ir_member_slot(Base, ST, '$base!', Slot, T) :- !, ir_member_slot_(Base, ST, '$base', Slot, T).   % the virtual base where the COMPLETE object lays it: its constructor and destructor, before and after the table is the object's
%% A VIRTUAL BASE IS REACHED THROUGH THE VTABLE ([class.mi]; the Itanium ABI's vbase offset, 0.110): the object's
%% table pointer, the offset at `vptr[-3]', the base at that many bytes from the object -- the same code whether the
%% object is complete or a base sub-object of a diamond, where the shared base lies elsewhere
ir_member_slot(Base, ST, '$base', Slot, T) :- ccl_vbase_kind(ST, K), !,
    (   ccl_vbase_ref(ST, '$base', T0, Off) -> ( K = nv(T) -> true ; T = T0 )   % a nearly empty primary virtual base (0.174): its offset's place after the vcall offsets of its functions
    ;   Off = -24, ( K = nv(T) -> true ; ccl_members_of(ST, Ms), memberchk(member(T, '$base', _), Ms) ) ),
    ir_member_slot_(Base, ST, '$vptr', VS, _), ir_fresh(VP), ir_ins([VP, ' = load ptr, ptr ', VS]),
    ir_fresh(Q), ir_ins([Q, ' = getelementptr inbounds i8, ptr ', VP, ', i64 ', Off]), ir_fresh(O), ir_ins([O, ' = load i64, ptr ', Q]),
    ir_fresh(Slot), ir_ins([Slot, ' = getelementptr inbounds i8, ptr ', Base, ', i64 ', O]).
%% ... AND A LATER VIRTUAL BASE (0.172) through its own slot: the struct's `vbase_ref(Slot, T, Off)' names the pseudo-member
%% `$base$K' and the offset's place in the table, -24 - 8I; the table pointer is the struct's own or, where it shares its
%% primary base's, the one the `$base' chain lays (ir_vptr_slot)
ir_member_slot(Base, ST, N, Slot, T) :- atom(N), sub_atom(N, 0, 6, _, '$base$'), ccl_vbase_ref(ST, N, T, Off), !,
    ir_vptr_slot(Base, ST, VS), ir_fresh(VP), ir_ins([VP, ' = load ptr, ptr ', VS]),
    ir_fresh(Q), ir_ins([Q, ' = getelementptr inbounds i8, ptr ', VP, ', i64 ', Off]), ir_fresh(O), ir_ins([O, ' = load i64, ptr ', Q]),
    ir_fresh(Slot), ir_ins([Slot, ' = getelementptr inbounds i8, ptr ', Base, ', i64 ', O]).
ir_member_slot(Base, ST, N, Slot, T) :- ir_member_slot_(Base, ST, N, Slot, T).
ir_vptr_slot(Base, ST, VS) :- ccl_members_of(ST, Ms),
    (   memberchk(member(_, '$vptr', _), Ms) -> ir_member_slot_(Base, ST, '$vptr', VS, _)
    ;   memberchk(member(BT, '$base', _), Ms) -> ir_member_slot_(Base, ST, '$base', B1, _), ir_vptr_slot(B1, BT, VS)
    ;   ir_fail(no_member('$vptr', ST)) ).
ir_member_slot_(Base, ST, N, Slot, T) :-
    (   ir_is_union(ST) -> ( ccl_members_of(ST, UMs), memberchk(member(T0, N, W0), UMs) -> ir_union_slot(Base, T0, W0, Slot), ir_union_member_type(ST, W0, T0, T) ; ccl_anon_route(ST, N, A, AT) -> ir_member_slot(Base, AT, N, Slot, T), A = A ; ir_fail(no_member(N, ST)) )
    ;   ir_type(ST, SLL), nb_getval('$ir_maps', Maps), memberchk(SLL-shape(_, Map), Maps), memberchk(m(N, Idx, T0, BF), Map)
    ->  ( BF == none, ir_ualign_q(ST, KS) -> ir_inner_ualign(ST, N, KS, T0, T1) ; T1 = T0 ), ( ir_volatile_q(ST), \+ ir_volatile_q(T1) -> ir_add_volatile(T1, T) ; T = T1 ), ir_fresh(P),   % a member of an object that lies below its alignment, a packed struct's member (0.203): the place's alignment
        (   BF == empty -> Idx = empty(Off), ir_ins([P, ' = getelementptr inbounds i8, ptr ', Base, ', i64 ', Off]), Slot = empty(P)   % the marked empty member's address, by its byte offset (0.96)
        ;   ir_ins([P, ' = getelementptr inbounds ', SLL, ', ptr ', Base, ', i32 0, i32 ', Idx]),
            ( BF == none -> Slot = P ; BF = bf(RunLL, Off, W, Signed), Slot = bf(P, RunLL, Off, W, Signed) ) )
    ;   ccl_anon_route(ST, N, A, AT) -> ir_member_slot(Base, ST, A, S1, _), ir_slot_addr(S1, B1), ir_member_slot(B1, AT, N, Slot, T)   % C11: a member of an anonymous struct or union (0.108)
    ;   ir_no_member(N, ST) ).
ir_inner_ualign(ST, N, KS, T0, T) :- once(ccl_resolve_type(ST, ST1)), ccl_members_of_(ST1, Ms0), ccl_members_layout(Ms0, Lays, _, _), memberchk(lay(N, _, Off, none), Lays),
    ir_place_align(KS, Off, K), ir_type_ll_align(T0, NA), ( ir_ualign_q(T0, K0) -> NA1 is min(NA, K0) ; NA1 = NA ), K < NA1, !, ir_add_ualign(K, T0, T).
ir_inner_ualign(_, _, _, T, T).
%% A UNION'S MEMBER lies at the union's address, and its place's alignment is the union's (0.203): a PACKED union's, one, or the
%% alignment its place has where the union is a packed struct's member; a member of a volatile union is volatile, as a struct's is
ir_union_member_type(ST, W0, T0, T) :-
    (   ccl_plain_width(W0), ccl_members_of_(ST, Ms0), ( ir_ualign_q(ST, _) ; memberchk(packed(_), Ms0) ),
        ccl_union_layout(Ms0, 0, 1, N0, UA0), ccl_tag_size(Ms0, N0, UA0, _, UA), ( ir_ualign_q(ST, KS) -> K is min(KS, UA) ; K = UA ),
        ir_type_ll_align(T0, NA), ( ir_ualign_q(T0, K0) -> NA1 is min(NA, K0) ; NA1 = NA ), K < NA1
    ->  ir_add_ualign(K, T0, T1)
    ;   T1 = T0 ),
    ( ir_volatile_q(ST), \+ ir_volatile_q(T1) -> ir_add_volatile(T1, T) ; T = T1 ).
%% A MEMBER OF A VOLATILE OBJECT IS VOLATILE (C 6.5.2.3/3, [expr.ref]/6.2; 0.203), a bitfield's run too: `s.x = 1' over `volatile
%% struct S s' is a volatile store, which 0.201's rule gave the object whole and not its members
ir_add_volatile(base(Q, S), base([volatile|Q], S)) :- !.
ir_add_volatile(ptr(Q, T), ptr([volatile|Q], T)) :- !.
ir_add_volatile(arr(N, E0), arr(N, E)) :- !, ir_add_volatile(E0, E).
ir_add_volatile(T, T).
%% A BITFIELD IN A UNION is the low bits of the union's first bytes (SysV, little-endian; 0.112): its slot is a
%% `bf' over the bytes its bits span, so a read masks and a write keeps the other bits. Why: every union member was
%% read at the union's address as a whole value, so `p.al' of a 3-bit `al' read the byte `std_' had written (9 for 1;
%% libc++'s `__parsed_specifications' reads `__alignment_' so, beside its `__std_' and `__chrono_').
ir_union_slot(Base, T, W0, bf(Base, RunLL, 0, W, Signed)) :- \+ ccl_plain_width(W0), ccl_bit_width(W0, W), W > 0, !,
    K is (W + 7) // 8, RB is K * 8, atom_concat(i, RB, RunLL), ( ir_signed(T) -> Signed = true ; Signed = false ).
ir_union_slot(Base, _, _, Base).
ir_slot_addr(bf(_, _, _, _, _), _) :- !, ir_fail(address_of_bitfield).
ir_slot_addr(vlane(_, _, _), _) :- !, ir_fail(address_of_a_bool_vector_lane).   % a bool vector's lane is a bit (0.162)
ir_slot_addr(empty(P), A) :- !, A = P.        % a `[[no_unique_address]]' member HAS an address (C++ gives it one, possibly shared); what it has not is bytes
ir_slot_addr(A, A).
%% a load from a slot (an array decays to its address); a bitfield's bits shifted out of its run
ir_load_slot(Slot, T, V) :- ir_type(T, LL), ir_load_slot(Slot, T, LL, V).
ir_load_slot(bf(P, RunLL, Off, W, Signed), T, LL, V) :- !,
    ir_load_op(T, Ld), ir_fresh(U), ir_ins([U, Ld, RunLL, ', ptr ', P, ', align 1']),   % a volatile object's bitfield, a volatile load of its run (0.203)
    ir_bits(RunLL, K), Sh1 is K - Off - W, Sh2 is K - W,
    ( Sh1 =:= 0 -> V1 = U ; ir_fresh(V1), ir_ins([V1, ' = shl ', RunLL, ' ', U, ', ', Sh1]) ),
    ( Signed == true -> Op = ashr ; Op = lshr ),
    ( Sh2 =:= 0 -> V2 = V1 ; ir_fresh(V2), ir_ins([V2, ' = ', Op, ' ', RunLL, ' ', V1, ', ', Sh2]) ),
    ir_int_convert(V2, RunLL, Signed, LL, V).
%% A MEMBER THAT OWNS NO STORAGE MOVES NO BYTES: a `[[no_unique_address]]' member of an empty class occupies
%% nothing, and its address may be one past its holder's own bytes -- a load answers the type's zero (there is no
%% state to read) and a store writes nothing. The desugaring says the same at its own doors (cpp_zero_fill); this
%% is the net under every road that reaches a member slot.
ir_load_slot(vlane(P, VL, I), _, LL, V) :- !, ir_fresh(X), ir_ins([X, ' = load ', VL, ', ptr ', P]), ir_fresh(B), ir_ins([B, ' = extractelement ', VL, ' ', X, ', i64 ', I]),   % a bool vector's lane (0.162): the vector loaded, the lane taken
    ir_fresh(V), ir_ins([V, ' = zext i1 ', B, ' to ', LL]).
ir_load_slot(empty(_), _, LL, V) :- !, ir_zero(LL, V).
ir_load_slot(_, T, LL, V) :- ir_empty_class(T), !, ir_zero(LL, V).                     % AN EMPTY CLASS VALUE MOVES NO BYTES (0.94): its one byte is padding as a complete object and, as an EMPTY BASE reached through a reference, somebody else's -- libc++ 18's compressed pair swaps its deleter, `swap(second(), __x.second())' over `static_cast<_Base2 &>(*this)', and the byte stored at the pair's address was the pointer's low byte (unique_ptr::swap left one pointer clobbered, and its destructor freed it)
ir_load_slot(A, T, LL, V) :- atom(A), ir_atomic_q(T), ir_atomic_scalar_ll(LL), !, ir_atomic_align(T, Al), ir_fresh(V), ir_ins([V, ' = load atomic ', LL, ', ptr ', A, ' seq_cst, align ', Al]).   % an `_Atomic' object (0.99)
ir_load_slot(A, T, LL, V) :- atom(A), ir_atomic_q(T), ir_atomic_int(T, IL, Al), !, ir_atomic_align(T, A0),   % ... OF CLASS TYPE (0.206): as the integer of its size, through a temporary -- `load atomic %struct.Pt' LLVM refused
    ir_fresh(X), ir_ins([X, ' = load atomic ', IL, ', ptr ', A, ' seq_cst, align ', Al]), ir_fresh(Tm), ir_alloca_typed(Tm, T), ir_ins(['store ', IL, ' ', X, ', ptr ', Tm, ', align ', A0]), ir_fresh(V), ir_ins([V, ' = load ', LL, ', ptr ', Tm]).
ir_load_slot(A, T, LL, V) :- atom(A), ir_atomic_q(T), !, ir_fresh(Tm), ir_alloca_typed(Tm, T),   % ... AND ANY OTHER, by libatomic's generic routine through a temporary, as clang's: an x86 `long double' (0.206; `load atomic x86_fp80' LLVM refused), an object of a size that is no lock-free width (0.208: a plain load)
    ir_atomic_lib('__atomic_load', T, [A, Tm], [int(5)], void, _), ir_fresh(V), ir_ins([V, ' = load ', LL, ', ptr ', Tm]).
ir_load_slot(A, T, LL, V) :- ir_load_or_decay(A, T, LL, V).
%% a store to a slot; a bitfield's bits masked into its run
ir_store_slot(Slot, T, V) :- ir_type(T, LL), ir_store_slot(Slot, T, LL, V).
ir_store_slot(bf(P, RunLL, Off, W, _), T, LL, V) :- !,
    ir_bits(RunLL, K), ir_low_ones(W, Mask), ir_iconst(Mask, K, MaskLit),
    ir_low_ones(K, All), ccl_w_shl(Mask, Off, MaskAt), ccl_w_sub(All, MaskAt, Clear), ir_iconst(Clear, K, ClearLit),
    ir_load_op(T, Ld), ir_fresh(U), ir_ins([U, Ld, RunLL, ', ptr ', P, ', align 1']),
    ir_fresh(C), ir_ins([C, ' = and ', RunLL, ' ', U, ', ', ClearLit]),
    ir_int_convert(V, LL, false, RunLL, V1),
    ir_fresh(M), ir_ins([M, ' = and ', RunLL, ' ', V1, ', ', MaskLit]),
    ( Off =:= 0 -> S = M ; ir_fresh(S), ir_ins([S, ' = shl ', RunLL, ' ', M, ', ', Off]) ),
    ir_fresh(R), ir_ins([R, ' = or ', RunLL, ' ', C, ', ', S]),
    ( ir_volatile_q(T) -> Op = 'store volatile ' ; Op = 'store ' ), ir_ins([Op, RunLL, ' ', R, ', ptr ', P, ', align 1']).
ir_store_slot(vlane(P, VL, I), _, LL, V) :- !, ir_fresh(B), ir_ins([B, ' = trunc ', LL, ' ', V, ' to i1']), ir_fresh(X), ir_ins([X, ' = load ', VL, ', ptr ', P]),   % ... and written: the lane put in, the vector stored
    ir_fresh(X1), ir_ins([X1, ' = insertelement ', VL, ' ', X, ', i1 ', B, ', i64 ', I]), ir_ins(['store ', VL, ' ', X1, ', ptr ', P]).
ir_store_slot(empty(_), _, _, _) :- !.
ir_store_slot(_, T, _, _) :- ir_empty_class(T), !.
ir_store_slot(A, T, LL, V) :- atom(A), ir_atomic_q(T), ir_atomic_scalar_ll(LL), !, ir_atomic_align(T, Al), ir_ins(['store atomic ', LL, ' ', V, ', ptr ', A, ' seq_cst, align ', Al]).   % an `_Atomic' object (0.99)
ir_store_slot(A, T, LL, V) :- atom(A), ir_atomic_q(T), ir_atomic_int(T, IL, Al), !, ir_atomic_align(T, A0),   % ... of class type, as its load (0.206)
    ir_fresh(Tm), ir_alloca_typed(Tm, T), ir_ins(['store ', LL, ' ', V, ', ptr ', Tm]), ir_fresh(Y), ir_ins([Y, ' = load ', IL, ', ptr ', Tm, ', align ', A0]), ir_ins(['store atomic ', IL, ' ', Y, ', ptr ', A, ' seq_cst, align ', Al]).
ir_store_slot(A, T, LL, V) :- atom(A), ir_atomic_q(T), !, ir_fresh(Tm), ir_alloca_typed(Tm, T), ir_ins(['store ', LL, ' ', V, ', ptr ', Tm]),   % ... and any other, as its load (0.206, 0.208)
    ir_atomic_lib('__atomic_store', T, [A, Tm], [int(5)], void, _).
ir_store_slot(A, T, LL, V) :- atom(A), ir_overlap_store(T, DS), !, ir_store_data(A, T, LL, V, DS).
ir_store_slot(A, T, LL, V) :- atom(A), ir_ualign_q(T, K), !, ( ir_volatile_q(T) -> Op = 'store volatile ' ; Op = 'store ' ), ir_ins([Op, LL, ' ', V, ', ptr ', A, ', align ', K]).   % a packed struct's member, at its place's alignment (0.203)
ir_store_slot(A, T, LL, V) :- atom(A), ir_volatile_q(T), !, ir_ins(['store volatile ', LL, ' ', V, ', ptr ', A]).   % ... and written (0.201)
ir_store_slot(A, _, LL, V) :- ir_ins(['store ', LL, ' ', V, ', ptr ', A]).
ir_empty_class(T) :- ccl_lang(cpp), ccl_resolve_type(T, RT), ccl_empty_layout(RT).
%% A VOLATILE OBJECT IS READ AND WRITTEN AS THE ABSTRACT MACHINE DOES (C 6.7.3/7, [dcl.type.cv]/5; 0.201): each load and
%% store through a slot of a volatile-qualified type -- a scalar, a pointer's own `volatile', a struct whole, an array's
%% element -- is LLVM's `load volatile' and `store volatile', which no pass removes, merges or moves across another (and an
%% alloca with one is never promoted to a register). The qualifier was read and dropped: at -O1 `volatile double z = 0.0;
%% 1.0 / z' was folded at compile time and raised no exception, a division after `fesetround' rounded as the compiler
%% did, and a volatile local changed after `setjmp' lost its value across the `longjmp'. A bitfield's run is loaded as before.
ir_volatile_q(T) :- ccl_resolve_type(T, RT), ( RT = base(Q, _) ; RT = ptr(Q, _) ), memberchk(volatile, Q), !.
%% A WHOLE VALUE OF A CLASS THAT LENDS ITS TAIL PADDING IS STORED BY ITS DATA SIZE (0.135), as clang copies an object that may be
%% a base sub-object: the bytes past it may be a derived class's members, and a store of the whole struct wrote over them --
%% `B &r = d; r = b2;' with d's member in B's tail. The value goes through a temporary and `llvm.memcpy' takes its data size.
ir_overlap_store(T, DS) :- ccl_lang(cpp), ccl_resolve_type(T, T1), T1 = base(_, [struct(_, Ms)]), Ms \== none, memberchk('$nonpod', Ms), ccl_size_align(T1, S, _), ccl_overlap_size(T1, S, DS).
ir_store_data(A, _, _, zeroinitializer, DS) :- !,
    ir_note_extern('llvm.memset.p0.i64', raw('declare void @llvm.memset.p0.i64(ptr, i8, i64, i1)')),
    ir_ins(['call void @llvm.memset.p0.i64(ptr ', A, ', i8 0, i64 ', DS, ', i1 false)']).
ir_store_data(A, T, LL, V, DS) :- ir_fresh(Tmp), ir_alloca_typed(Tmp, T), ir_ins(['store ', LL, ' ', V, ', ptr ', Tmp]),
    ir_note_extern('llvm.memcpy.p0.p0.i64', raw('declare void @llvm.memcpy.p0.p0.i64(ptr, ptr, i64, i1)')),
    ir_ins(['call void @llvm.memcpy.p0.p0.i64(ptr ', A, ', ptr ', Tmp, ', i64 ', DS, ', i1 false)']).
%% an integer constant as LLVM writes it for iK: two's complement when the top bit is set. A WIDE CONSTANT IS EXACT (0.155):
%% past 59 bits the value and the test are the wide arithmetic's, since cocolog's integers have 61 bits -- a 63-bit
%% bitfield's mask `(1 << 63) - 1' is -1, and through cocolog 1.13.7, whose `<<' took its count modulo 64, a 64-bit
%% one's was 0 and the store wrote nothing
ir_iconst(Val, K, Lit) :- integer(Val), K < 60, !, ( Val >= 1 << (K - 1) -> Lit is Val - (1 << K) ; Lit = Val ).
ir_iconst(Val, K, Lit) :- K1 is K - 1, ccl_w_shl(1, K1, H), ( ccl_w_cmp(Val, H, C), C \== (<) -> ccl_w_shl(1, K, P), ccl_w_sub(Val, P, V1) ; V1 = Val ),
    ( V1 = big(A) -> ir_big_text(A, Lit) ; Lit = V1 ).
%% 2^W - 1, W ones, exact at any width
ir_low_ones(W, M) :- W < 60, !, M is (1 << W) - 1.
ir_low_ones(W, M) :- ccl_w_shl(1, W, P), ccl_w_sub(P, 1, M).
%% an integer of one width to another
ir_int_convert(V, FL, Signed, TL, V1) :-
    ir_bits(FL, FB), ir_bits(TL, TB),
    (   FB =:= TB -> V1 = V
    ;   FB > TB -> ir_op1(trunc, FL, V, TL, V1)
    ;   Signed == true -> ir_op1(sext, FL, V, TL, V1)
    ;   ir_op1(zext, FL, V, TL, V1) ).
%% an anonymous struct is named by its members, in a registry of its own --
%% not in '$ir_structs', where a name means "defined"
ir_anon_name(Ms, Name) :-
    nb_getval('$ir_anons', As),
    ( member(N-Ms0, As), Ms0 == Ms -> Name = N
    ; length(As, K), atomic_list_concat(['%struct.anon.', K], Name), nb_setval('$ir_anons', [Name-Ms|As]) ).
ir_replace([], _, _, []).
ir_replace([N-_|T], N, D, [N-D|T]) :- !.
ir_replace([X|T], N, D, [X|T1]) :- ir_replace(T, N, D, T1).
ir_member_index(T, N, I, MT) :- ccl_members_of(T, Ms), ir_member_index_(Ms, N, 0, I, MT), !.
ir_member_index(T, N, _, _) :- ir_no_member(N, T).
ir_member_index_([member(MT, N, _)|_], N, I, I, MT) :- !.
ir_member_index_([_|Ms], N, I0, I, MT) :- I1 is I0 + 1, ir_member_index_(Ms, N, I1, I, MT).
%% A MEMBER THAT ITS OBJECT'S TYPE DOES NOT HAVE (1.6.76; C17 6.5.2.3/1, [expr.ref]/2) is clang's words by that type: a
%% pointer's `.', `member reference type 'struct S *' is a pointer; did you mean to use '->'?'; a scalar's, `member
%% reference base type 'int' is not a structure or union'; a record's, `no member named 'nope' in 'struct S''. The C++
%% desugaring's own sites ask the same (cpp_no_member/2)
ir_no_member(N, T) :- ir_member_words(N, T, W), !, ir_fail(W).
ir_no_member(N, T) :- ir_fail(no_member(N, T)).
ir_member_words(N, T, W) :- atom(N), \+ sub_atom(N, 0, 1, _, '$'), catch(ccl_resolve_type(T, R), _, fail), ir_type_text(T, TT), atom(TT),
    (   R = ptr(_, _) -> W = member_ref_ptr(TT)
    ;   R = base(_, Ss), member(S, Ss), compound(S), ( S = struct(_, _) ; S = union(_, _) ) -> W = member_ref_none(N, TT)
    ;   R = base(_, Ss), \+ ( member(S, Ss), compound(S) ) -> W = member_ref_base(TT) ).   % a scalar's specifiers are words

%% ---- the ABI of a struct by value --------------------------------------------------
%% ir_abi(+T, -Abi): scalar | direct([piece(LL, ByteOffset) ...]) | memory(LL, Align) | indirect(LL, Align)
ir_abi(T, Abi) :- ccl_cached('$ir_abicache', T, Abi, ir_abi_nocache(T, Abi)).      % once per type: a struct's leaves and eightbytes are walked at every call site
ir_abi_nocache(T, Abi) :-
    ccl_resolve_type(T, T1),
    (   ir_is_aggregate(T1) -> ir_type(T1, LL), ccl_size_align(T1, N, A), ir_arch(Arch), ir_abi_(Arch, T1, LL, N, A, Abi)
    ;   T1 = base(_, [vec(_, VN, _)]) -> ir_type(T1, LL), ccl_size_align(T1, N, A), ir_arch(Arch), ir_vec_abi(Arch, param, T1, LL, VN, N, A, Abi)
    ;   ir_arch(sysv), ir_bitint_bits(T1, W), W > 32, W =\= 64 -> ir_bitint_abi(W, Abi)
    ;   Abi = scalar ).
%% A _BitInt PAST 64 BITS CROSSES A CALL AS clang PASSES IT ON x86-64 (1.6.57; the psABI's classification, measured with clang
%% 23): of 33 to 63 bits as one INTEGER eightbyte, `i64'; of 65 to 127 bits as two, `{ i64, i64 }' as a result; of 128 as `i128'; past 128 in memory, `byval'
%% of its storage's bytes aligned 8 and returned through `sret'. Where fewer than two registers are left, one of 65 to 128 bits
%% goes in memory whole (ir_regs_take_/5). It crossed as its `iN': LLVM put an `i100''s low half in the last register and its
%% high half on the stack, where clang's code reads the stack, and one past 128 bits in registers. AAPCS64 passes the `iN', as
%% clang does
ir_bitint_bits(base(_, S), W) :- memberchk(bitint(E), S), ccl_bitint_width(E, W).
ir_bitint_type(T) :- catch(ccl_resolve_type(T, T1), _, fail), ir_bitint_bits(T1, _), !.   % its value converts as a scalar's, whatever class it crosses in
ir_bitint_abi(W, direct([piece(i64, 0)])) :- W < 64, !.   % of 33 to 63 bits one INTEGER eightbyte, `i64', as clang coerces it; the callee reads the low bits
ir_bitint_abi(W, scalar) :- W =:= 128, !.
ir_bitint_abi(W, direct([piece(i64, 0), piece(i64, 8)])) :- W < 128, !.
ir_bitint_abi(W, memory(LL, 8)) :- K is ((W + 63) // 64) * 8, atomic_list_concat(['[', K, ' x i8]'], LL).
%% A VECTOR CROSSES A CALL AS clang PASSES IT (0.162; measured with clang 18 on both machines). x86-64: sixteen bytes in one SSE
%% register as the vector itself (an `__int128' one as `<2 x i64>'), eight in one as a `double' (a `<1 x double>' in memory, as
%% gcc has it), four or fewer and a bool vector of four or fewer bytes in an INTEGER one, past sixteen in memory -- and RETURNED
%% past sixteen as the vector itself. AAPCS64: a legal vector (eight bytes, or sixteen of more than one lane, the lanes a power of
%% two) as itself; an illegal one as `i32' up to four bytes, `<2 x i32>' at eight, `<4 x i32>' at sixteen, past sixteen by a pointer
%% to a copy -- and RETURNED up to sixteen bytes as itself, past them through the hidden pointer
ir_vec_abi(sysv, _, _, _, _, S, _, direct([piece(P, 0)])) :- S =< 4, !, Bits is S * 8, atom_concat(i, Bits, P).
ir_vec_abi(sysv, Kind, T, LL, VN, 8, A, Abi) :- !, ( VN =:= 1, ccl_vector_parts(T, _, _, E), ir_type(E, double) -> ( Kind == return -> Abi = scalar ; Abi = memory(LL, A) ) ; Abi = direct([piece(double, 0)]) ).
ir_vec_abi(sysv, _, T, LL, _, 16, _, direct([piece(P, 0)])) :- !, ir_vec_byte_type(T, LL, P).
ir_vec_abi(sysv, Kind, _, LL, _, _, A, Abi) :- !, ( Kind == return -> Abi = scalar ; Abi = memory(LL, A) ).
ir_vec_abi(aapcs, return, _, LL, _, S, A, Abi) :- !, ( S =< 16 -> Abi = scalar ; Abi = indirect(LL, A) ).
ir_vec_abi(aapcs, param, T, LL, VN, S, A, Abi) :-
    (   S =:= 8, ir_pow2(VN), \+ ir_bool_vec(T) -> Abi = scalar
    ;   S =:= 16, VN > 1, ir_pow2(VN), \+ ir_bool_vec(T) -> Abi = scalar
    ;   S =< 4 -> Abi = direct([piece(i32, 0)])
    ;   S =:= 8 -> Abi = direct([piece('<2 x i32>', 0)])
    ;   S =:= 16 -> Abi = direct([piece('<4 x i32>', 0)])
    ;   Abi = indirect(LL, A) ).
ir_vec_byte_type(T, LL, P) :- ( ccl_vector_parts(T, _, 1, E), ir_type(E, i128) -> P = '<2 x i64>' ; P = LL ).   % clang's GetByteVectorType: the vector itself, `<1 x i128>' as two i64 lanes
ir_pow2(N) :- integer(N), N > 0, N /\ (N - 1) =:= 0.
ir_bool_vec(T) :- ccl_vector_parts(T, ext, _, E), ccl_vector_bool_elem(E), !.
ir_is_aggregate(base(_, [struct(_, Ms)])) :- Ms \== none.
ir_is_aggregate(base(_, S)) :- memberchk('_Complex', S).
ir_is_aggregate(base(_, [union(_, Ms)])) :- Ms \== none.
%% A CLASS THAT IS NOT TRIVIALLY COPYABLE OR DESTRUCTIBLE crosses a call BY INVISIBLE REFERENCE -- a pointer to the
%% caller's temporary -- and comes back through a hidden pointer, whatever its size: the Itanium C++ ABI's rule on
%% both architectures, which the shipped library follows. `ios_base::getloc()' returns a `locale', one pointer wide
%% with a destructor, through sret; taken as a register value, the library wrote its result over `this'. The
%% desugaring marks such classes ('$cpp_nontrivial', 0.73), and the program's own follow the same rule on both
%% sides of every call.
ir_abi_(_, base(_, [struct(C, _)]), LL, _, A, indirect(LL, A)) :- ir_nontrivial_class(C), !.
ir_abi_(_, _, _, 0, _, direct([piece(i8, 0)])) :- !.   % an EMPTY class (an allocator, a comparator, a tag): C++ gives it size one, and one byte crosses a call -- with no leaves it classified as no pieces at all, which has no type
ir_abi_(sysv, T, LL, N, A, Abi) :- ( N > 16 -> Abi = memory(LL, A) ; ir_leaves(T, 0, Ls), ( ( memberchk(leaf(_, x87), Ls) ; memberchk(leaf(_, mem), Ls) ) -> Abi = memory(LL, A) ; ir_eightbytes(Ls, N, 0, Ps), Abi = direct(Ps) ) ).   % an X87 class goes in memory (0.108), and a MEMORY one (a vector's, 0.162)
ir_abi_(aapcs, T, LL, N, A, Abi) :-                                                 % AAPCS64 (proven under qemu, 0.131)
    (   ir_leaves(T, 0, Ls), ir_hfa(Ls, K, FT) -> atomic_list_concat(['[', K, ' x ', FT, ']'], P), Abi = direct([piece(P, 0)])   % AN HFA FIRST, whatever its size: three doubles go in v0-v2, never by reference
    ;   N > 16 -> Abi = indirect(LL, A)
    ;   N =< 8 -> Abi = direct([piece(i64, 0)])
    ;   A >= 16 -> Abi = direct([piece(i128, 0)])                                          % aligned 16: an even register pair, as clang passes it
    ;   Abi = direct([piece('[2 x i64]', 0)]) ).
ir_nontrivial_class(C) :- atom(C), nb_current('$cpp_nontrivial', L), memberchk(C, L).
%% A RESULT HOLDING X87 CLASSES COMES BACK ON THE x87 STACK (SysV 3.2.3, 0.108): a struct of one long double in %st0, a
%% complex long double in %st0 and %st1 -- as LLVM's x86_fp80 and { x86_fp80, x86_fp80 } returned directly; any other
%% result with an X87 class is returned in memory, as an argument always is
ir_ret_abi(T, Abi) :- ccl_resolve_type(T, T1), T1 = base(_, [vec(_, VN, _)]), !, ir_type(T1, LL), ccl_size_align(T1, N, A), ir_arch(Arch), ir_vec_abi(Arch, return, T1, LL, VN, N, A, Abi).   % a vector's result (0.162): ir_vec_abi/8
ir_ret_abi(T, Abi) :- ir_abi(T, A0),
    (   A0 = memory(_, _), ir_arch(sysv), ir_x87_ret(T, RLL) -> Abi = direct([piece(RLL, 0)])
    ;   A0 = direct([piece(P, 0)]), ir_arch(aapcs), ir_aapcs_ret(T, P, P1) -> Abi = direct([piece(P1, 0)])
    ;   Abi = A0 ).
%% AN ARM RESULT IN REGISTERS IS clang's (0.244), on Linux and on Apple's arm64: an aggregate of eight bytes or fewer comes back as
%% an integer of its own size (three bytes an `i24', where a parameter of them is an `i64'), and an HFA as its struct itself
%% (a parameter of it is the array of its members): the registers are the same, and the IR is clang's
ir_aapcs_ret(T, P, P1) :- ccl_resolve_type(T, T1),
    (   sub_atom(P, 0, 1, _, '['), ir_leaves(T1, 0, Ls), ir_hfa(Ls, _, _) -> ir_type(T1, P1)
    ;   P == i64, ccl_size_align(T1, N, _), N < 8 -> Bits is N * 8, atomic_list_concat([i, Bits], P1) ).
ir_x87_ret(T, LL) :- ccl_resolve_type(T, T1), ir_leaves(T1, 0, Ls),
    ( Ls = [leaf(0, x87), leaf(8, x87up)] -> LL = x86_fp80 ; Ls = [leaf(0, x87), leaf(8, x87up), leaf(16, x87), leaf(24, x87up)], T1 = base(_, S), memberchk('_Complex', S) -> LL = '{ x86_fp80, x86_fp80 }' ).
%% the scalar leaves of a type, each at its byte offset: int | float | double
ir_leaves(T, Off, Ls) :-
    ccl_resolve_type(T, T1),
    (   T1 = base(_, [struct(_, Ms)]), Ms \== none -> ir_member_leaves(Ms, Off, 0, Ls)
    ;   T1 = base(_, [union(_, Ms)]), Ms \== none -> ir_union_leaves(Ms, Off, Ls)
    ;   T1 = arr(NE, E0), ir_arr_count(NE, K) -> once(ccl_resolve_type(E0, E)), ccl_size_align(E, ES, _), ir_array_leaves(K, E, ES, Off, Ls)   % the ELEMENT resolved first (0.117): `unsigned long __first_[2]' of a bitset's base holds `typedef(size_t)' here, which has no size, and the failure backtracked into the resolver and every statement before it -- the body was lowered twice
    ;   T1 = memptr(_, _, F), ccl_resolve_type(F, fn(_, _, _)) -> Off8 is Off + 8, Ls = [leaf(Off, int), leaf(Off8, int)]   % a pointer to member function: two INTEGER eightbytes (0.100)
    ;   T1 = base(_, [vec(_, VN, VE)]) -> ir_vec_leaves(T1, VN, VE, Off, Ls)   % a vector member (0.162)
    ;   T1 = base(_, S), memberchk('_Complex', S) -> ccl_complex_real(T1, R), ccl_size_align(R, ES, _), Off2 is Off + ES, ir_leaves(R, Off, L1), ir_leaves(R, Off2, L2), append(L1, L2, Ls)   % a complex crosses a call as its two components (SysV: SSE eightbytes for a floating one, INTEGER ones for a _Complex int; 0.100, 0.103)
    ;   ir_is_fp(T1), ir_type(T1, LLx), LLx == x86_fp80 -> Off8 is Off + 8, Ls = [leaf(Off, x87), leaf(Off8, x87up)]   % a long double: the X87 and X87UP classes (0.108)
    ;   ir_is_fp(T1), ir_type(T1, LLq), LLq == fp128 -> Ls = [leaf(Off, fp128)]          % ... an IEEE quad on Linux aarch64 (0.131)
    ;   ccl_decimal_kind(T1, DK) -> ( DK =:= 32 -> Ls = [leaf(Off, float)] ; DK =:= 64 -> Ls = [leaf(Off, double)] ; Off8 is Off + 8, Ls = [leaf(Off, fp128), leaf(Off8, sseup)] )   % A DECIMAL is SSE, as gcc classes it (0.129): a _Decimal128 SSE and SSEUP, one register
    ;   ir_is_fp(T1) -> ( T1 = base(_, S), memberchk(float, S) -> Ls = [leaf(Off, float)] ; Ls = [leaf(Off, double)] )
    ;   Ls = [leaf(Off, int)] ).
ir_member_leaves(Ms, Base, _, Ls) :- ccl_members_layout(Ms, Lays, _, _), ir_lay_leaves(Lays, Base, Ls).
ir_lay_leaves([], _, []).
ir_lay_leaves([lay(_, T, Off, Bits)|Lays], Base, Ls) :-
    AbsOff is Base + Off,
    ( Bits == none -> ( ir_arch(sysv), ir_type_c_align(T, NA), AbsOff mod NA =\= 0 -> L1 = [leaf(AbsOff, mem)] ; ir_leaves(T, AbsOff, L1) ) ; L1 = [leaf(AbsOff, int)] ),   % AN UNALIGNED FIELD, a packed struct's (0.203): the class MEMORY (SysV 3.2.3, clang's rule: its offset no multiple of its type's alignment)
    ir_lay_leaves(Lays, Base, L2), append(L1, L2, Ls).
%% a member TYPE's own C alignment, as clang's getTypeAlign has it: the member's `packed', `aligned' and `ualign' marks are its
%% declaration's and its place's, never its type's (0.203)
ir_type_c_align(T, A) :- once(ccl_resolve_type(T, T1)), ir_unqual_layout(T1, T2), ( ccl_size_align(T2, _, A0) -> A = A0 ; A = 1 ).
ir_unqual_layout(base(Q, S), base(Q1, S)) :- !, ir_drop_layout_q(Q, Q1).
ir_unqual_layout(ptr(Q, T), ptr(Q1, T)) :- !, ir_drop_layout_q(Q, Q1).
ir_unqual_layout(arr(N, E), arr(N, E1)) :- !, ( once(ccl_resolve_type(E, E0)) -> ir_unqual_layout(E0, E1) ; E1 = E ).
ir_unqual_layout(T, T).
ir_drop_layout_q([], []).
ir_drop_layout_q([Q|Qs], Out) :- ( ( Q == packed ; Q = aligned(_) ; Q = ualign(_) ) -> Out = Out1 ; Out = [Q|Out1] ), ir_drop_layout_q(Qs, Out1).
%% A VECTOR MEMBER'S CLASSES (0.162), as clang classifies one: four bytes or fewer (a bool vector of them too) INTEGER, eight
%% SSE (a `<1 x double>' MEMORY, gcc's rule), sixteen SSE and SSEUP -- one register of the vector itself (ir_vec_byte_type/3)
%% --, more MEMORY; on AAPCS64 one of eight or sixteen bytes is a member of a homogeneous short-vector aggregate (ir_hfa/3)
ir_vec_leaves(T, VN, VE, Off, Ls) :- ccl_size_align(T, S, _), ir_type(T, LL),
    (   S =< 4 -> Ls = [leaf(Off, int)]
    ;   ir_arch(aapcs) -> ( ( S =:= 8 ; S =:= 16 ) -> Ls = [leaf(Off, vec(LL))] ; Ls = [leaf(Off, int)] )
    ;   S =:= 8 -> ( VN =:= 1, ir_type(VE, double) -> Ls = [leaf(Off, mem)] ; Ls = [leaf(Off, double)] )
    ;   S =:= 16 -> ir_vec_byte_type(T, LL, P), Off8 is Off + 8, Ls = [leaf(Off, vec16(P)), leaf(Off8, sseup)]
    ;   Ls = [leaf(Off, mem)] ).
ir_union_leaves([], _, []).
ir_union_leaves([member(MT, _, _)|Ms], Off, Ls) :- !, ir_leaves(MT, Off, L1), ir_union_leaves(Ms, Off, L2), append(L1, L2, Ls).
ir_union_leaves([_|Ms], Off, Ls) :- ir_union_leaves(Ms, Off, Ls).   % a mark holds no leaf: `union_tag', which a C++ plain union's tag carries since 0.201 -- a union passed by value had no ABI (`int first(U u)')
ir_array_leaves(0, _, _, _, []) :- !.
ir_array_leaves(K, E, ES, Off, Ls) :- ir_leaves(E, Off, L1), K1 is K - 1, Off1 is Off + ES, ir_array_leaves(K1, E, ES, Off1, L2), append(L1, L2, Ls).
%% SysV: each eightbyte is INTEGER when any integer or pointer lies in it, else SSE
ir_eightbytes(_, N, Off, []) :- Off >= N, !.
ir_eightbytes(Ls, N, Off, [piece(P, Off)|Ps]) :- End is Off + 16, ir_leaves_in(Ls, Off, End, Cs), Cs = [vec16(P), sseup], !, ir_eightbytes(Ls, N, End, Ps).   % a sixteen-byte vector member: SSE and SSEUP, one register of the vector (0.162)
ir_eightbytes(Ls, N, Off, [piece(fp128, Off)|Ps]) :- End is Off + 8, ir_leaves_in(Ls, Off, End, Cs), memberchk(fp128, Cs), \+ memberchk(int, Cs), !, Off16 is Off + 16, ir_eightbytes(Ls, N, Off16, Ps).   % SSE and SSEUP: one piece of sixteen bytes (0.129)
ir_eightbytes(Ls, N, Off, [piece(P, Off)|Ps]) :-
    End is Off + 8, ir_leaves_in(Ls, Off, End, Cs), Bytes is min(N - Off, 8),
    (   memberchk(int, Cs) -> Bits is Bytes * 8, atom_concat(i, Bits, P)
    ;   memberchk(double, Cs) -> P = double
    ;   ( memberchk(vec16(_), Cs) ; memberchk(sseup, Cs) ) -> P = double   % a vector's half beside another member's (a union): SSE (0.162)
    ;   Cs == [float, float] -> P = '<2 x float>'
    ;   Cs == [float] -> P = float
    ;   Bits is Bytes * 8, atom_concat(i, Bits, P) ),
    ir_eightbytes(Ls, N, End, Ps).
ir_leaves_in([], _, _, []).
ir_leaves_in([leaf(O, C)|Ls], Off, End, Cs) :- ( O >= Off, O < End -> Cs = [C|Cs1] ; Cs = Cs1 ), ir_leaves_in(Ls, Off, End, Cs1).
%% AAPCS64: a homogeneous floating-point aggregate, up to four of one kind
ir_hfa([leaf(_, FT0)|Ls], K, FT) :- ( memberchk(FT0, [float, double, fp128]) -> FT = FT0 ; FT0 = vec(FT) ), ir_all_leaves(Ls, FT0), length(Ls, K0), K is K0 + 1, K =< 4.   % an fp128: Linux aarch64's long double (0.131); a homogeneous short-vector aggregate, `[K x <N x T>]' (0.162)
ir_all_leaves([], _).
ir_all_leaves([leaf(_, C)|Ls], C) :- ir_all_leaves(Ls, C).
%% the LLVM type a direct struct is passed or returned as
ir_pieces_type([], i8) :- !.
ir_pieces_type([piece(P, _)], P) :- !.
ir_pieces_type([piece(P1, _), piece(P2, _)], CL) :- atomic_list_concat(['{ ', P1, ', ', P2, ' }'], CL).
%% A TEMPORARY THAT HOLDS A STRUCT AND ITS PIECES IS AS LONG AS THE LONGER (0.248), as clang's coerced loads and stores have it:
%% AAPCS64 passes a composite of 8 bytes or fewer as an `i64' and one of 9 to 15 as `[2 x i64]', longer than the struct, and a
%% piece's load or store past a temporary's end is no defined value -- at -O1 a 12-byte struct returned on an Arm machine lost
%% its last int (`unionbits.c' on Apple silicon, the CI's run of 0.247's push), a packed one of 7 bytes its tail (`packed.c').
%% It is `[E x i8]', E the pieces' extent, at the call's result, an argument, the return and a parameter; a piece of no known
%% size leaves the struct's own type
ir_cover_ll(T, _, Pcs, CL) :- ir_pieces_extent(Pcs, E), catch(( ccl_resolve_type(T, T1), ccl_size_align(T1, S, _) ), _, fail), E > S, !, atomic_list_concat(['[', E, ' x i8]'], CL).
ir_cover_ll(_, LL, _, LL).
ir_pieces_extent([], 0).
ir_pieces_extent([piece(P, Off)|Ps], E) :- ir_piece_bytes(P, N), ir_pieces_extent(Ps, E0), E is max(E0, Off + N).
%% a piece's bytes: an integer's (`i24' three), a floating value's, a pointer's, a vector's or an array's elements'
ir_piece_bytes(P, N) :- atom(P), sub_atom(P, 0, 1, _, i), sub_atom(P, 1, _, 0, Ds), catch(atom_number(Ds, B), _, fail), integer(B), !, N is (B + 7) // 8.
ir_piece_bytes(P, N) :- memberchk(P-N, [half-2, bfloat-2, float-4, double-8, fp128-16, x86_fp80-16, ptr-8]), !.
ir_piece_bytes(P, N) :- atom(P), ( sub_atom(P, 0, 1, _, '[') ; sub_atom(P, 0, 1, _, '<') ), !, sub_atom(P, 1, _, 1, In),
    once(sub_atom(In, B, 3, A, ' x ')), sub_atom(In, 0, B, _, K0), sub_atom(In, _, A, 0, E), atom_number(K0, K), ir_piece_bytes(E, N0), N is K * N0.
ir_piece_lls([], []).
ir_piece_lls([piece(P, _)|Ps], [P|Ls]) :- ir_piece_lls(Ps, Ls).
ir_sret_attr(memory(LL, A), S) :- atomic_list_concat(['ptr sret(', LL, ') align ', A], S).
ir_sret_attr(indirect(LL, A), S) :- atomic_list_concat(['ptr sret(', LL, ') align ', A], S).
%% a parameter's type (an array decays) and its ABI
ir_param_abi(T, PT, Abi) :- ccl_resolve_type(T, T1), ( T1 = arr(_, E) -> PT = ptr([], E) ; PT = T ), ir_abi(PT, Abi).
%% a parameter's LLVM types with their attributes (a define, a declare), and plain (a call's type list)
ir_abi_lls(scalar, T, [LLA]) :- ir_scalar_abi_ll(T, LL), ir_ext(T, LL, E), ir_ext_param(E, LL, LLA).
ir_abi_lls(direct(Pcs), _, LLs) :- ir_piece_lls(Pcs, LLs).
ir_abi_lls(memory(LL, A), _, [S]) :- atomic_list_concat(['ptr byval(', LL, ') align ', A], S).
ir_abi_lls(indirect(_, _), _, [ptr]).
%% A NARROW INTEGER CROSSES A CALL EXTENDED TO 32 BITS (0.244), as clang marks it on x86-64 and on Apple's arm64: a `_Bool', a
%% char, a short, an enumeration over one and a `_BitInt' below 32 bits is `signext' where it is signed and `zeroext' where not,
%% on a parameter, an argument and a result -- the caller extends it and the callee reads the register whole, as Apple's ABI
%% asks of the caller ("the caller of a function is responsible for signing or zero-extending any argument with fewer than 32
%% bits") and clang's code does on x86-64; Linux's AAPCS64 leaves the bits above undefined, and clang marks nothing there. A
%% `_BOOL' CROSSES AS `i1' (0.244), as clang passes it on every machine: a byte in memory and in every value here, its call's
%% argument and result truncated to it, its parameter and the result of its call widened back (ir_scalar_abi_ll/2)
ir_ext(T, LL, E) :- ir_ext_target, ir_int_ll(LL), atom_codes(LL, [_|Ds]), number_codes(N, Ds), N < 32, !, ( ir_signed(T) -> E = signext ; E = zeroext ).
ir_ext(_, _, none).
ir_ext_target :- ir_arch(sysv), !.
ir_ext_target :- ir_arch(aapcs), catch(pp_os(darwin), _, fail).
ir_ext_param(none, LL, LL) :- !.
ir_ext_param(E, LL, A) :- atomic_list_concat([LL, ' ', E], A).
ir_ext_ret(none, LL, LL) :- !.
ir_ext_ret(E, LL, A) :- atomic_list_concat([E, ' ', LL], A).
ir_scalar_abi_ll(T, LL) :- ir_type(T, LL0), ( LL0 == i8, ir_is_bool(T) -> LL = i1 ; LL = LL0 ).
%% a value of the scalar's type to and from its ABI type: a bool's byte truncated to `i1' and widened back
ir_to_abi(LL, LL, V, V) :- !.
ir_to_abi(LL, AL, V, W) :- ir_fresh(W), ir_ins([W, ' = trunc ', LL, ' ', V, ' to ', AL]).
ir_from_abi(LL, LL, V, V) :- !.
ir_from_abi(LL, AL, V, W) :- ir_fresh(W), ir_ins([W, ' = zext ', AL, ' ', V, ' to ', LL]).
%% a function type's signature: the return LL (void, with an sret parameter
%% first, when the struct is returned in memory) and the parameters' LLs
ir_fn_sig(RT, Ps, Var, RetLL, RetAbi, ParamLLs) :-
    ir_ret_abi(RT, RetAbi),
    (   RetAbi = scalar -> ir_scalar_abi_ll(RT, RetLL), Lead = []
    ;   RetAbi = direct(Pcs) -> ir_pieces_type(Pcs, RetLL), Lead = []
    ;   ir_sret_attr(RetAbi, Sret), RetLL = void, Lead = [Sret] ),
    ir_regs_start(RetAbi, R0), ir_params_lls(Ps, R0, PLs), append(Lead, PLs, ParamLLs0),
    ( ir_variadic(Var) -> append(ParamLLs0, ['...'], ParamLLs) ; ParamLLs = ParamLLs0 ).
%% a function type's ellipsis mark: `true', or a noexcept or member function type's q(true, Qs) (0.198)
ir_variadic(V) :- V == true, !.
ir_variadic(V) :- nonvar(V), V = q(W, _), W == true.
ir_params_lls([], _, []).
ir_params_lls([param(T, _)|Ps], R0, LLs) :- ir_param_abi(T, PT, Abi, R0, R1), ir_abi_lls(Abi, PT, L1), ir_params_lls(Ps, R1, L2), append(L1, L2, LLs).
%% THE REGISTER BUDGET (SysV 3.2.3, 0.117). A struct is passed in registers only when the registers still FREE hold every
%% one of its eightbytes: "if there are no registers available for any eightbyte of an argument, the whole argument is
%% passed on the stack", and the registers taken for it are given back. ir_abi/2 classifies a type alone, so the
%% parameter list is walked here, in order, with `regs(Integer, SSE)' left -- six and eight, the first less when the
%% result comes back through a hidden pointer -- and a `direct' struct that does not fit becomes `memory' (byval). A
%% scalar takes one register of its class when one is free (an `x86_fp80' none: it is always in memory), a by-invisible-
%% reference class its pointer's. One walk serves the declaration (ir_params_lls), the definition (ir_params) and the
%% call (ir_args_), the variadic tail of a call included, so the three agree and agree with clang-built code. Else
%% `f(a, b, c, d, e, struct { long x, y; })' put x in the last register and y on the stack, and a `va_arg' that
%% reads the area by the ABI's rule read the wrong place. AAPCS64's rule differs and is not modelled.
ir_regs_start(RetAbi, regs(I, 8)) :- ( ( RetAbi = memory(_, _) ; RetAbi = indirect(_, _) ) -> I = 5 ; I = 6 ).
ir_param_abi(T, PT, Abi, R0, R) :- ir_param_abi(T, PT, Abi0), ir_regs_take(R0, PT, Abi0, Abi, R).
ir_regs_take(R0, PT, Abi0, Abi, R) :- ir_arch(sysv), !, ir_regs_take_(Abi0, PT, R0, Abi, R).
ir_regs_take(R, _, Abi, Abi, R).
ir_regs_take_(direct(Pcs), PT, regs(I0, S0), Abi, regs(I, S)) :- !,
    ir_piece_classes(Pcs, 0, 0, NG, NS),
    (   NG =< I0, NS =< S0 -> Abi = direct(Pcs), I is I0 - NG, S is S0 - NS
    ;   I0 =:= 0, ccl_resolve_type(PT, PT1), ccl_size_align(PT1, N, A), N =< 8, A =< 8 -> Bits is N * 8, atomic_list_concat([i, Bits], P), Abi = direct([piece(P, 0)]), I = I0, S = S0   % no integer register left at all: an integer of its size on the stack, its eightbyte's slot as a copy's (0.244, clang's getIndirectResult)
    ;   ccl_resolve_type(PT, PT1), ir_type(PT1, LL), ccl_size_align(PT1, _, A), Abi = memory(LL, A), I = I0, S = S0 ).
ir_regs_take_(scalar, PT, regs(I0, S0), memory(i128, 8), regs(I0, S0)) :- I0 < 2, ccl_resolve_type(PT, PT1), ir_bitint_bits(PT1, 128), !.   % a _BitInt(128) with fewer than two registers left: in memory whole, as clang passes it (1.6.57); an __int128 stays LLVM's
ir_regs_take_(scalar, PT, regs(I0, S0), scalar, regs(I, S)) :- !,
    ir_type(PT, LL),
    (   memberchk(LL, [float, double, half, fp128]) -> I = I0, ( S0 > 0 -> S is S0 - 1 ; S = S0 )   % an fp128 (a _Decimal128's carrier, 0.129): one SSE register
    ;   LL == x86_fp80 -> I = I0, S = S0
    ;   LL == i128 -> S = S0, ( I0 >= 2 -> I is I0 - 2 ; I = I0 )
    ;   S = S0, ( I0 > 0 -> I is I0 - 1 ; I = I0 ) ).
ir_regs_take_(indirect(LL, A), _, regs(I0, S0), indirect(LL, A), regs(I, S0)) :- !, ( I0 > 0 -> I is I0 - 1 ; I = I0 ).
ir_regs_take_(Abi, _, R, Abi, R).

ir_signed(T) :- ccl_resolve_type(T, T1), ir_signed_(T1).
%% A TYPE'S SIGN, written once (0.112): an enum with a written underlying type has ITS sign ([dcl.enum]/5), so
%% `enum class __alignment : uint8_t' is unsigned; `bool' and the C++ character types char8_t, char16_t and char32_t
%% are unsigned ([basic.fundamental]). A bitfield is read by it -- a `bool f : 1' holding true read as -1 before.
ir_signed_(base(_, [enum(_, [enum_base(B)|_])])) :- !, ir_signed(B).
ir_signed_(base(_, [E])) :- compound(E), ccl_enum_spec_members(E, Ms), is_list(Ms), !,   % ... AN ENUM WITH NO WRITTEN TYPE has its values' sign (1.6.106, ccl_enum_unsigned/1)
    ( memberchk(enum_base(B), Ms), \+ ( B = base(BQ, [int]), memberchk(packed_enum, BQ) ) -> ir_signed(B) ; \+ ccl_enum_unsigned(Ms) ).
ir_signed_(base(_, S)) :- \+ memberchk(unsigned, S), \+ memberchk(bool, S), \+ memberchk('_Bool', S),
    \+ memberchk(char8_t, S), \+ memberchk(char16_t, S), \+ memberchk(char32_t, S), \+ ccl_plain_char_unsigned(S).
ir_is_ptr(T) :- ccl_is_pointer(T).
ir_is_fp(T) :- ccl_is_float(T).
ir_is_int(T) :- ccl_is_integer(T).
ir_int(base([], [int])).
ir_long(base([], [long])).
ir_elem(ptr(_, E), E) :- !.
ir_elem(arr(_, E), E) :- !.
ir_elem(T, E) :- ccl_resolve_type(T, T1), ( T1 = ptr(_, E) ; T1 = arr(_, E) ; T1 = block(_, E) ), !.
ir_elem(T, _) :- ir_fail(not_a_pointer(T)).
%% A POINTER TO VOID OR TO A FUNCTION STEPS BY ONE BYTE (1.6.80; GCC's manual, Pointer Arithmetic, clang's -Wpointer-arith): `p + 2'
%% over a `void *' was LLVM's parser's `void type only allowed for function results', a getelementptr over void; it steps over
%% an i8, and a difference of two such pointers counts bytes. C's alone: C++ refuses such arithmetic before the lowering (1.6.68)
ir_step_ll(E, i8) :- catch(ccl_resolve_type(E, R), _, fail), ( R = base(_, [void]) ; R = fn(_, _, _) ), !.
ir_step_ll(E, EL) :- ir_type(E, EL).
ir_step_size(E, 1) :- catch(ccl_resolve_type(E, R), _, fail), ( R = base(_, [void]) ; R = fn(_, _, _) ), !.
ir_step_size(E, Sz) :- ccl_size_of(E, Sz).
ir_zero(LL, Z) :- ( LL == ptr -> Z = null ; ( LL == double ; LL == float ; LL == half ) -> Z = '0.0' ; LL == x86_fp80 -> Z = '0xK00000000000000000000' ; LL == fp128 -> Z = '0xL00000000000000000000000000000000' ; sub_atom(LL, 0, 1, _, 'i') -> Z = 0 ; Z = zeroinitializer ).

%% ---- conversions -------------------------------------------------------------------
ir_convert(V, From, To, V1) :- ir_type(From, FL), ir_type(To, TL), ir_convert(V, From, FL, To, TL, V1).
%% with both LLVM types in hand (the value's travels with it, the target's the caller has)
%% a REFERENCE where a value is wanted is read through: its value is an address (a cast to a reference type binds)
ir_convert(V, From, _, To, TL, V1) :- ( From = ref(_, RT) ; From = rref(_, RT) ), \+ ( To = ref(_, _) ; To = rref(_, _) ), !,
    ccl_resolve_type(RT, T),
    (   T = arr(_, E) -> ir_convert(V, ptr([], E), ptr, To, TL, V1)          % A REFERENCE TO AN ARRAY IS THE ARRAY'S ADDRESS, which decays ([conv.array]; 0.167): libc++'s `__invoke' writes `static_cast<_Args &&>(__args)', and over a string literal's `const char (&)[5]' the cast's value was loaded whole, an `inttoptr' of `[5 x i8]'
    ;   T = fn(_, _, _) -> V1 = V                                            % A REFERENCE TO A FUNCTION IS THE FUNCTION'S ADDRESS: there is nothing to load ([conv.func]) -- `std::forward<_Func>(__f)' over `optional<int> (&)(int)' loaded the first eight bytes of the code and called them (the C++23 monadic `and_then', given a function name)
    ;   ir_type(T, LL), ir_fresh(L), ir_ins([L, ' = load ', LL, ', ptr ', V]), ir_convert(L, T, LL, To, TL, V1) ).
%% A `std::nullptr_t' VALUE IS NULL WHATEVER ITS REGISTER HOLDS (0.206; [conv.ptr]/1, [conv.mem]/1, [conv.bool]): to a pointer
%% `ptr null', to a pointer to member its null form (-1 for a data member, `{ null, 0 }' for a function), to `bool' and to an
%% integer (a reinterpret_cast) zero -- a variable of the type converted where only the literal did
ir_convert(_, From, _, To, TL, V1) :- ccl_nullptr_type(From), \+ ccl_nullptr_type(To), \+ ( To = ref(_, _) ; To = rref(_, _) ), !, ir_null_value(To, TL, V1).
%% A POINTER TO A CLASS CONVERTS TO A POINTER TO ITS BASE BY THE BASE'S OFFSET: every base sat at offset 0 until
%% 0.72, and a VIRTUAL base is placed after the class's own members (the ABI's complete-object layout), so `A *base
%% = &x' copied the B * unchanged and base->twice() read b's bytes. The base sub-object is the `$base' member, or
%% the `$base' of that, down to the one whose type is the target's (ir_base_path); a pointer to anything else, or
%% to the class itself, converts as it did. A null pointer is not spared the offset (not done).
ir_convert(V, From, ptr, To, ptr, V1) :- ir_class_pointee(From, D), ir_class_pointee(To, A), D \== A, ir_base_path(D, A), !, ir_base_hops(V, D, A, V0),
    ( V == null -> V1 = null ; ir_fresh(Z), ir_ins([Z, ' = icmp eq ptr ', V, ', null']), ir_fresh(V1), ir_ins([V1, ' = select i1 ', Z, ', ptr null, ptr ', V0]) ).   % A NULL POINTER STAYS NULL ([conv.ptr]/3; 0.99): it was given the base's offset
%% ... AND A POINTER TO A BASE CONVERTS DOWN TO THE DERIVED CLASS BY THE SAME OFFSET, SUBTRACTED ([expr.static.cast]/11;
%% 0.134): `static_cast<D *>(pb)' over the second base of `struct D : A, B' kept pb and read D's members four bytes off --
%% a silent wrong answer since a later base had a sub-object of its own (0.88). Never through a virtual base, which no
%% static_cast reaches down from (ir_down_offset fails, and the pointer converts as it did); a null pointer stays null.
ir_convert(V, From, ptr, To, ptr, V1) :- ir_class_pointee(From, B), ir_class_pointee(To, D), D \== B, ir_down_offset(D, B, Off), Off > 0, !,
    (   V == null -> V1 = null
    ;   Neg is -Off, ir_fresh(P), ir_ins([P, ' = getelementptr inbounds i8, ptr ', V, ', i64 ', Neg]),
        ir_fresh(Z), ir_ins([Z, ' = icmp eq ptr ', V, ', null']), ir_fresh(V1), ir_ins([V1, ' = select i1 ', Z, ', ptr null, ptr ', P]) ).
%% A POINTER TO A BASE'S MEMBER FUNCTION CONVERTED TO THE DERIVED CLASS'S ([conv.mem]; 0.108): its `adj' grows by the
%% base sub-object's offset, which the call adds to `this' (cpp_memptr_call)
ir_convert(V, From, '{ ptr, i64 }', To, '{ ptr, i64 }', V1) :- ccl_resolve_type(From, memptr(B, _, _)), ccl_resolve_type(To, memptr(D, _, _)), B \== D,
    ccl_resolve_type(base([], [typedef(D)]), base(_, [struct(DT, _)])), ccl_resolve_type(base([], [typedef(B)]), base(_, [struct(BT, _)])),
    ir_base_route(DT, BT, Route), !, ir_route_desig(Route, Des), ccl_offsetof(base([], [typedef(D)]), Des, Off0),
    ( ccl_memptr_arm -> Off is 2 * Off0 ; Off = Off0 ),   % ARM's adj is twice the adjustment (0.161)
    ir_fresh(A), ir_ins([A, ' = extractvalue { ptr, i64 } ', V, ', 1']), ir_fresh(A1), ir_ins([A1, ' = add i64 ', A, ', ', Off]),
    ir_fresh(V1), ir_ins([V1, ' = insertvalue { ptr, i64 } ', V, ', i64 ', A1, ', 1']).
%% A NULL POINTER CONSTANT TO A POINTER TO MEMBER FUNCTION ([conv.mem]/1; 0.161) is `{ ptr null, i64 0 }' on both machines'
%% ABIs: it was a `ptrtoint' to the pair, which LLVM refused (memptr_main.cpp's `CM none = nullptr')
ir_convert(V, _, FL, _, '{ ptr, i64 }', zeroinitializer) :- FL \== '{ ptr, i64 }', ( V == null ; V == 0 ; V == '0' ), !.
%% ... and A POINTER TO A DATA MEMBER (0.161): its null is -1 on both machines (the Itanium ABI's, ARM's alike: offset 0 is the first
%% member's), and a base's converted to the derived class's grows by the base's offset, null kept null ([conv.mem]/2). It was 0, so
%% `&C::a' of a first member tested as null, and `int C::*t = s;' over B's member kept B's offset. The desugaring's own offsets are
%% `long' literals (cpp_member_address/3), never a null pointer constant's `int'.
ir_convert(V, _, FL, To, i64, -1) :- FL \== i64, ( V == null ; V == 0 ; V == '0' ), ir_data_memptr(To), !.
ir_convert(V, From, i64, To, i64, V1) :- ir_data_memptr(From), ir_data_memptr(To), ccl_resolve_type(From, memptr(B, _, _)), ccl_resolve_type(To, memptr(D, _, _)), B \== D,
    ccl_resolve_type(base([], [typedef(D)]), base(_, [struct(DT, _)])), ccl_resolve_type(base([], [typedef(B)]), base(_, [struct(BT, _)])),
    ir_base_route(DT, BT, Route), !, ir_route_desig(Route, Des), ccl_offsetof(base([], [typedef(D)]), Des, Off),
    (   integer(V) -> ( V =:= -1 -> V1 = -1 ; V1 is V + Off )
    ;   ir_fresh(A), ir_ins([A, ' = add i64 ', V, ', ', Off]), ir_fresh(Z), ir_ins([Z, ' = icmp eq i64 ', V, ', -1']),
        ir_fresh(V1), ir_ins([V1, ' = select i1 ', Z, ', i64 -1, i64 ', A]) ).
ir_convert(V, From, FL, To, TL, V1) :- ( ir_vec_ll(FL) ; ir_vec_ll(TL) ), !, ir_vec_convert(V, From, FL, To, TL, V1).   % a vector (0.162)
ir_convert(V, From, FL, To, TL, V1) :- ( ccl_is_complex(From) ; ccl_is_complex(To) ), !, ir_complex_convert(V, From, FL, To, TL, V1).
ir_convert(V, From, FL, To, TL, V1) :- ( ccl_is_decimal(From) ; ccl_is_decimal(To) ), !, ir_dec_convert(V, From, FL, To, TL, V1).   % a decimal floating value: libgcc's conversions (0.129)   % by the C TYPES: an ABI piece `{ i64, i64 }' is no complex (0.103)   % a complex from a real (the imaginary part zero), a real from a complex (its real part), one complex to another (0.100)
ir_convert(V, From, FL, To, TL, V1) :-
    (   ir_is_bool(To), \+ ir_is_bool(From) -> ir_to_bool(V, From, FL, V1)   % C++: a bool is 0 or 1, whatever came
    ;   FL == TL -> V1 = V
    ;   ( ir_named_ll(FL) ; ir_named_ll(TL) ) -> ir_no_conversion(From, To)   % a record where another type is needed (0.286)
    ;   ( ir_fp_ll(FL), TL == ptr ; FL == ptr, ir_fp_ll(TL) ) -> ir_no_conversion(From, To)   % a floating value and a pointer (0.288)
    ;   ir_fp_ll(FL), ir_fp_ll(TL) -> ( ir_fp_wider(TL, FL) -> Op = fpext ; Op = fptrunc ), ir_op1(Op, FL, V, TL, V1)
    ;   ir_fp_ll(FL) -> ( ir_signed(To) -> Op = fptosi ; Op = fptoui ), ir_op1(Op, FL, V, TL, V1)
    ;   ir_fp_ll(TL) -> ( ir_signed(From) -> Op = sitofp ; Op = uitofp ), ir_op1(Op, FL, V, TL, V1)
    ;   ( FL == ptr ; ir_isfn(From) ), TL == ptr -> V1 = V
    ;   FL == ptr -> ir_op1(ptrtoint, FL, V, TL, V1)
    ;   TL == ptr, ir_bits(FL, FB), FB < 64 -> ( ir_signed(From) -> Op = sext ; Op = zext ), ir_op1(Op, FL, V, i64, V0), ir_op1(inttoptr, i64, V0, TL, V1)   % widened by its sign first, as clang widens it (1.6.97)
    ;   TL == ptr -> ir_op1(inttoptr, FL, V, TL, V1)
    ;   ir_bits(FL, FB), ir_bits(TL, TB), FB > TB -> ir_op1(trunc, FL, V, TL, V1)
    ;   ir_signed(From) -> ir_op1(sext, FL, V, TL, V1)
    ;   ir_is_bool(From), memberchk(V, ['0', '1', 0, 1]) -> V1 = V   % a bool's constant widened is the constant, as clang's IR folds it (1.6.101: `__builtin_cpu_supports("nosuch")')
    ;   ir_op1(zext, FL, V, TL, V1) ).
%% A VALUE OF A RECORD TYPE HAS NO CONVERSION TO ANOTHER TYPE, NOR A VALUE OF ANOTHER TYPE TO A RECORD (0.286; C17
%% 6.5.16.1/1, 6.5.2.2/7, 6.8.6.4/1): `a = b' over two structs of two types and `struct A a = b;' went to the integer
%% conversions above, and a struct of another type handed to a struct parameter or given back as a struct result went
%% with no conversion at all; LLVM's parser refused the text in its own words, with no line (`sext %struct.B %t9 to
%% %struct.A'). The lowering refuses each by name, at its line: `no conversion from 'struct B' to 'struct A''. A
%% record's LLVM type is a named one, `%struct.A'; two instances of one type macro are two such types (`bitset<8>' and
%% `bitset<12>', whose `a & b' met it)
ir_named_ll(LL) :- atom(LL), sub_atom(LL, 0, 1, _, '%').
%% a value of the LLVM type L0 handed, with no conversion, to a record's place of the type LL -- a parameter, a function's
%% result --, which is no value of that record's: a record of another type, a scalar, or a pointer (0.291: `f("bob")'
%% and `f(&t)' over a struct parameter, and `return p;' from a function whose result is a struct, went to LLVM's parser)
ir_record_mismatch(L0, LL) :- L0 \== LL, ir_named_ll(LL), ( ir_named_ll(L0) ; ir_bits(L0, _) ; ir_fp_ll(L0) ; L0 == ptr ).
ir_no_conversion(From, To) :- ccl_lang(c), nb_current('$ir_conv_site', site(S, E)), !, ir_site_from_type(E, From, F1), ir_type_aka(F1, A), ir_type_aka(To, B),
    ( E = addr(X), catch(ccl_type_of(X, XT), _, fail), catch(ccl_type_canon(XT, K1), _, fail), catch(ccl_type_canon(To, K2), _, fail), K1 == K2 -> H = remove_amp ; H = none ),
    ir_fail(site_conversion(S, A, B, H)).
%% ... AND IN C++, clang++'s words of the site (1.6.59): an initialization's `no viable conversion from 'S' to 'int *'', an
%% assignment's to a scalar `assigning to 'int *' from incompatible type 'S'' and to a class `no viable overloaded '=''', a
%% return's `no viable conversion from returned value of type 'S' to function return type 'int *''; a closure is spelled
%% `(lambda at FILE:LINE:COLUMN)' (cpp_closure_spelled/2). A call's site, whose words name the callee, and a cast keep the
%% plain words below
ir_no_conversion(From, To) :- ccl_lang(cpp), nb_current('$ir_conv_site', site(S, _)), memberchk(S, [initializing, assigning, returning]), !,
    ir_cpp_type_words(From, A), ir_cpp_type_words(To, B),
    ( S == assigning, catch(( ir_type(To, TL), ir_named_ll(TL) ), _, fail) -> ir_fail(no_viable_assign) ; ir_fail(cpp_no_conversion(S, A, B)) ).
ir_no_conversion(From, To) :- ir_type_text(From, A), ir_type_text(To, B), ir_fail(no_conversion(A, B)).
ir_cpp_type_words(T, W) :- ( nonvar(T), T = base(_, [typedef(C)]) -> true ; catch(ccl_resolve_type(T, base(_, [struct(C, _)])), _, fail) ), atom(C), catch(cpp_closure_spelled(C, W0), _, fail), !, W = W0.
ir_cpp_type_words(T, W) :- ir_type_aka(T, W).   % a typedef's name with its (aka ...) (1.6.61)
%% ... AT A SITE OF C'S, CLANG'S WORDS OF THE SITE (1.6.26; C17 6.5.16.1/1, which an argument and a return take as by
%% assignment): `assigning to 'struct A' from incompatible type 'struct B'', `initializing ... with an expression of
%% incompatible type', `passing ... to parameter of incompatible type', `returning ... from a function with incompatible
%% result type' -- a record for another type, a number for a record, a floating value and a pointer for each other --,
%% where the words were cicilang's own, `no conversion from 'struct B' to 'struct A''; a cast keeps those, and C++'s are
%% the desugaring's. The site is the lowering's, set around its conversion with the value's expression (ir_site/3): a
%% literal or an array is named by its array's type, `'char[4]'', a value whose type a typedef names by that name, `'U''
%% for a struct with no tag, `'I' (aka 'int')', and `&a' for a parameter of a's type takes clang's `; remove &'
ir_site(S, id(N), G) :- ir_weak_amb_value(N), ( G = ir_convert(_, _, _, To, _, _) ; G = ir_no_conversion(_, To) ), !, ir_type_aka(To, B),   % A WEAK ALIAS'S AMBIGUOUS NAME AS A VALUE (1.6.103)
    ir_fail(site_conversion(S, '<overloaded function type>', B, none)).
ir_site(S, E, G) :- ( nb_current('$ir_conv_site', S0) -> true ; S0 = none ), nb_setval('$ir_conv_site', site(S, E)),
    ( catch(G, X, ( nb_setval('$ir_conv_site', S0), throw(X) )) -> nb_setval('$ir_conv_site', S0) ; nb_setval('$ir_conv_site', S0), fail ).
%% ... A FUNCTION'S NAME THAT A WEAK ALIAS MAKES AMBIGUOUS (1.6.98's `ccl_weak_top/4'), TAKEN AS A VALUE after its pragma's line,
%% is clang 23's words of its site with `'<overloaded function type>'': `initializing 'int (*)(void)' with an expression of
%% incompatible type ...', `assigning to ...', `passing ... to parameter of incompatible type ...' (1.6.103). It built: the
%% reader's note of a value refuses an object's name alone, and a call's is `call to 'w1' is ambiguous'
ir_weak_amb_value(N) :- ccl_lang(c), atom(N), nb_current('$ccl_weak_amb', As), As \== [], memberchk(N-Lp, As), nb_getval('$ir_line', L), integer(L), L > Lp,
    catch(ccl_type_of(id(N), T), _, fail), catch(ccl_resolve_type(T, fn(_, _, _)), _, fail), !.
ir_site_from_type(str(Cs), _, arr(int(N), base([], [char]))) :- is_list(Cs), !, length(Cs, K), N is K + 1.
ir_site_from_type(E, _, T) :- catch(ccl_type_of(E, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, arr(_, _)), _, fail), !.
ir_site_from_type(E, F, T) :- catch(ccl_type_of(E, T), _, fail), ir_has_typedef(T), catch(ccl_type_canon(T, K1), _, fail), catch(ccl_type_canon(F, K2), _, fail), K1 == K2, !.   % the value's type as written, its typedef's name
ir_site_from_type(_, T, T).
%% A UNARY `-' OR `~' OVER A RECORD (0.286; C17 6.5.3.3/1) is refused in clang's words, `invalid argument type 'struct P' to
%% unary expression': it was lowered as `sub nsw %struct.P 0, ...', which LLVM's parser refused in its own words
%% A FLOATING VALUE HAS NO CONVERSION TO A POINTER, NOR A POINTER TO A FLOATING VALUE (0.288; C17 6.5.4/4, by a cast
%% too): `f(2.5)' over a pointer parameter and `(double)p' were lowered as `fptoui double ... to ptr' and `uitofp ptr
%% ... to double', which LLVM's parser refused in its own words, with no line; each is `no conversion from 'double' to
%% 'char *'' at its line now (the clause of ir_convert/6 above)
%% A UNARY `-', `+' OR `~' OVER A POINTER, `+' OVER A RECORD AND `~' OVER A FLOATING VALUE (1.6.1; C17 6.5.3.3/1: `-'
%% and `+' take an arithmetic operand, `~' an integer one), in the same words: `-p' negated an address, `+s' gave the
%% struct and `~d' was lowered as `xor double', which LLVM's parser refused in its own words. In C++ too: C++'s `+' never
%% reaches the lowering over a class or a pointer -- the desugaring makes `+x' over a class its operator's call or its
%% conversion's value, and `+p' over a pointer, an array or a function a cast to the pointer's type, its value (cpp_expr/3)
ir_unary_operand(Op, T0, L0) :- ( ir_unary_bad(Op, T0, L0) -> ir_rvalue_text(T0, A), ir_fail(unary_operand(A)) ; true ).
ir_unary_bad(_, T0, L0) :- ir_void_operand(T0, L0), !.   % a void operand (1.6.14)
ir_unary_bad(_, _, L0) :- ir_named_ll(L0), !.
ir_unary_bad(_, _, ptr) :- !.
ir_unary_bad(bitnot, T0, L0) :- ( ir_fp_ll(L0) -> true ; catch(ccl_decimal_kind(T0, _), _, fail) ), !.
%% a type in the message: C's spelling (ck_c_type_text/2), a struct that a typedef of its own tag names by that name --
%% an instance's `bitset_12', which `typedef struct bitset_12 { ... } bitset_12;' declares
ir_type_text(base(Q, [struct(Tag, _)]), Text) :- atom(Tag), catch(ccl_resolve_type(base([], [typedef(Tag)]), base(_, [struct(Tag1, _)])), _, fail), Tag1 == Tag, !,
    ir_type_text(base(Q, [typedef(Tag)]), Text).
ir_type_text(base(_, [struct(anon, _)]), 'struct <unnamed>') :- !.   % a struct with no tag, which a typedef names (0.288: the term was printed)
ir_type_text(base(_, [union(anon, _)]), 'union <unnamed>') :- !.
ir_type_text(T, Text) :- ( catch(ck_c_type_text(T, Text0), _, fail) -> Text = Text0 ; Text = T ).
%% ... AND CLANG'S `(aka ...)' (1.6.24): where the words are clang's -- a void value's, a const place's, an integer's and a
%% pointer's conversions, a redefinition's -- a type that a typedef names is spelled as written and then, where its
%% typedefs taken away spell it otherwise, as they leave it: `'I' (aka 'int')', `'I *' (aka 'int *')', `'size_t' (aka
%% 'unsigned long')', `'S' (aka 'struct S')'. A struct, a union or an enumeration with no tag that a typedef names is that
%% name, `'P'', as clang spells it -- it has no spelling of its own (ck_c_spec_text/2) --, and a C++ class's name is no
%% typedef (1.6.25: the two guards for them were dead, their broken copies caught by nothing). The words of cicilang's
%% own, `no conversion from', keep the type as written
ir_type_aka(T, Text) :- ir_type_text(T, Text0),
    ( atom(Text0), catch(ir_aka_text(T, Text0, A), _, fail) -> char_code(K, 1), atomic_list_concat([Text0, ''' (aka ''', A, K], Text) ; Text = Text0 ).   % the driver closes it at the mark, code 1 (dr_aka_close/2)
ir_aka_text(T, Text0, A) :- ir_has_typedef(T), ir_desugar(T, D), ck_c_type_text(D, A), atom(A), A \== Text0.
ir_has_typedef(base(_, S)) :- !, is_list(S), memberchk(typedef(_), S).
ir_has_typedef(T) :- compound(T), T =.. [_|As], member(A, As), compound(A), ir_has_typedef(A), !.
ir_desugar(base(Q, [typedef(N)]), D) :- atom(N), ir_aka_typedef(N, T0), !, ir_qualify(T0, Q, T1), ir_desugar(T1, D).
ir_desugar(base(Q, [decltype(E)]), D) :- catch(ccl_resolve_type(base(Q, [decltype(E)]), D0), _, fail), \+ D0 = base(_, [decltype(_)]), !, ir_desugar(D0, D).   % a decltype's type: libc++'s `size_t', `decltype(sizeof(int))', is `'size_t' (aka 'unsigned long')' (1.6.69)
ir_desugar(base(Q, S), base(Q, S)) :- !.
ir_desugar(ptr(Q, T), ptr(Q, D)) :- !, ir_desugar(T, D).
ir_desugar(block(Q, T), block(Q, D)) :- !, ir_desugar(T, D).
ir_desugar(ref(Q, T), ref(Q, D)) :- !, ir_desugar(T, D).
ir_desugar(rref(Q, T), rref(Q, D)) :- !, ir_desugar(T, D).
ir_desugar(arr(N, T), arr(N, D)) :- !, ir_desugar(T, D).
ir_desugar(memptr(C, X, T), memptr(C, X, D)) :- !, ir_desugar(T, D).
ir_desugar(fn(R, Ps, V), fn(DR, DPs, V)) :- is_list(Ps), !, ir_desugar(R, DR), maplist(ir_desugar_param, Ps, DPs).
ir_desugar(T, T).
ir_desugar_param(param(X, N), param(D, N)) :- !, ir_desugar(X, D).
ir_desugar_param(param(X, N, M), param(D, N, M)) :- !, ir_desugar(X, D).
ir_desugar_param(P, P).
ir_aka_typedef(N, T0) :- catch(ccl_typedef_of(N, T0), _, fail).
ir_qualify(T, [], T) :- !.
ir_qualify(base(Q0, S), Q, base(Q1, S)) :- !, union(Q, Q0, Q1).
ir_qualify(ptr(Q0, X), Q, ptr(Q1, X)) :- !, union(Q, Q0, Q1).
ir_qualify(block(Q0, X), Q, block(Q1, X)) :- !, union(Q, Q0, Q1).
ir_qualify(arr(N, X), Q, arr(N, X1)) :- !, ir_qualify(X, Q, X1).
ir_qualify(T, _, T).
%% ... AND A VALUE'S TYPE, ITS QUALIFIERS DROPPED (C17 6.3.2.1/2, [conv.lval]/1; 1.6.14): an operand that is read as a value --
%% a condition's, a unary operator's, `*''s, a cast's, a switch's -- is named as clang names it, `'struct S'' for a `const
%% struct S', `'int'' for a `volatile' or an `_Atomic(int)'; a binary operator's operands keep theirs, as clang's do
ir_rvalue_text(T, Text) :- ( ir_unqual(T, U) -> true ; U = T ), ir_type_text(U, Text).
%% AN INTEGER AND A POINTER DO NOT CONVERT AS IF BY ASSIGNMENT (C17 6.5.16.1/1, a constraint, which a call's arguments (6.5.2.2/7),
%% an initializer (6.7.9/11) and a return (6.8.6.4/3) take; 0.302): a pointer to an integer other than _Bool, an integer to a
%% pointer unless it is a null pointer constant -- clang's errors, its -Wint-conversion, in its words. `f(p)' of `int f(int)'
%% passed the address's low bits, and `g(5)' of `int g(char *)' the pointer 5; a cast says so where it is meant, `(int) p'
%% (finding 34's neighbours: its own form, a pointer for a `double', has been refused since 0.288). C alone: C++'s conversions
%% are the desugaring's
ir_int_ptr_check(_, E, ET, T) :- ccl_lang(cpp), !, ir_const_conv_warn(E, ET, T).   % C++ refused its pointers' faults before; its constants' conversions are clang++'s warnings (1.6.106)
ir_int_ptr_check(Site, E, ET, T) :-
    (   ir_int_ptr_clash(E, ET, T, Dir) -> ( ir_str_arr_text(E, A) -> H = none ; catch(ccl_type_of(E, ET0), _, fail), catch(ccl_resolve_type(ET0, arr(_, _)), _, fail) -> ir_type_aka(ET0, A), H = none ; ir_type_aka(ET, A), ir_int_conv_hint(Dir, E, ET, T, H) ), ir_type_aka(T, B), ir_fail(c_int_conversion(Dir, Site, A, B, H))   % an array by its own type, a hint, C's flag (1.6.77)
    ;   ir_ptr_clash(E, ET, T, K) -> ( catch(ccl_type_of(E, ET0), _, fail), catch(ccl_resolve_type(ET0, R0), _, fail), ( R0 = arr(_, _) ; R0 = fn(_, _, _) ) -> ir_type_aka(ET0, A) ; ir_type_aka(ET, A) ), ir_type_aka(T, B), ir_fail(ptr_conversion(K, Site, A, B))   % an array by its own type, `'char[4]''
    ;   ir_ptr_warn(Site, E, ET, T), ir_site_conv_warn(Site, E, ET, T) ).
%% ... AND THE POINTERS THAT CLANG TAKES WITH A WARNING (1.6.105): a pointee of an integer type of the other sign, `converts between
%% pointers to integer types with different sign [-Wpointer-sign]', or where one is plain `char', `... where one is of the unique
%% plain 'char' type and the other is not'; else a pointee's qualifier that the target's has not, `discards qualifiers
%% [-Wincompatible-pointer-types-discards-qualifiers]', a `void *''s too; else pointees that differ in their qualifiers below the
%% first level alone, either way, `discards qualifiers in nested pointer types' -- each built with no word. A null pointer constant
%% and a function are none of them
ir_ptr_warn(Site, E, ET, T) :- ET \== unknown, catch(ir_ptr_warn_kind(E, ET, T, K), _, fail), !,
    (   E = str(_), ccl_literal_bytes(E, NB) -> format(atom(A), 'char[~w]', [NB])   % a string literal by its array's type, `'char[4]''
    ;   catch(ccl_type_of(E, ET0), _, fail), catch(ccl_resolve_type(ET0, arr(_, _)), _, fail) -> ir_type_aka(ET0, A)
    ;   catch(ccl_type_of(E, ET1), _, fail), ET1 \== unknown, ir_has_typedef(ET1) -> ir_type_aka(ET1, A)   % the source by its typedef's name: `'ctext' (aka 'const char *')' (1.6.105)
    ;   ir_type_aka(ET, A) ), ir_type_aka(T, B),
    (   Site == passing, nb_current('$ir_arg_note', a(C, DL, I, PN)) -> nb_setval('$ir_arg_note', none), ir_warn(noted(ptr_warn(K, Site, A, B), param(C, DL, I, PN)))
    ;   ir_warn(ptr_warn(K, Site, A, B)) ).
ir_ptr_warn(_, _, _, _).
%% C'S INTEGER CONSTANT THAT ITS TARGET TYPE DOES NOT HOLD (1.6.105; C17 6.3.1.3/2 and /3, which clang warns of where the value
%% changes): an integer constant expression for a narrower integer at an initializer, an assignment, an argument and a return is
%% `implicit conversion from 'int' to 'char' changes value from 300 to 44 [-Wconstant-conversion]', the source named by its type
%% after the promotions; a signed target holds its own range, an unsigned one its width's values and the negative ones that fit
%% its width as signed (`unsigned u = -1;' is the sign's warning, which clang says not by default), and `_Bool' every value.
%% It built with no word
ir_const_conv_warn(E, ET, T) :- ir_const_conv_word(E, ET, T, W), !, ir_warn(W).
ir_const_conv_warn(_, _, _).
ir_const_conv_word(E, ET, T, W) :- ET \== unknown, catch(( ccl_resolve_type(ET, RT), ir_const_conv(E, RT, T, W0) ), _, fail), !, ir_const_conv_source(ET, RT, W0, W1), ir_enum_conv_source(E, RT, W1, W).
ir_const_conv_word(E, _, T, W) :- catch(ir_lit_conv(E, T, W), _, fail).
%% ... AN ARGUMENT'S AT ITS OWN LINE (1.6.117; clang says the conversion at the argument, and no note of a parameter): the word given
%% the declared callee and the argument's index ('$ir_arg_note', ir_arg_note/2), the driver's to place (dr_arg_line/5); `g(1, 2),
%% g(\n 300, 4);' said it at the statement's line
ir_site_conv_warn(passing, E, ET, T) :- nb_current('$ir_arg_note', a(C, _, I, _)), ir_const_conv_word(E, ET, T, W), !, ir_warn(noted(W, arg(C, I))).
ir_site_conv_warn(_, E, ET, T) :- ir_const_conv_warn(E, ET, T).
%% C AND C++: A FLOATING LITERAL FOR AN INTEGER (1.6.106; clang's -Wliteral-conversion): a literal, `-' before it too, whose value
%% the target holds not as it is -- `implicit conversion from 'double' to 'int' changes value from 3.5 to 3', `... to true' for a
%% boolean, and past the target's range `implicit conversion of out of range value from 'double' to 'int' is undefined' -- the
%% value printed as clang's APFloat prints it to the type's digits (ir_fp_text/3); a cast, an expression of literals and an
%% integral literal none. It built with no word
ir_lit_conv(E, T, W) :- catch(ir_ld_lit(E, Neg, M, X, P), _, fail), !, ccl_resolve_type(T, R), ccl_is_integer(R), ir_canon_top_noq(T, TU), ir_type_aka(TU, B), S = 'long double',   % a long double's exact value (1.6.120)
    (   R = base(_, Sp), ( memberchk('_Bool', Sp) ; memberchk(bool, Sp) )
    ->  M \== [], ir_ld_trunc(M, X, IP, Fr), \+ ( Neg == no, IP == [1], Fr == no ), ir_ld_text(Neg, M, X, P, VT), W = lit_conv(S, B, VT, true)
    ;   ir_ld_trunc(M, X, IP, _), ir_lit_mag_bound(R, Neg, Lim), ccl_mag_cmp(IP, Lim, (>)) -> W = lit_range(S, B)
    ;   ir_ld_trunc(M, X, IP, yes), ir_ld_text(Neg, M, X, P, VT), ccl_mag_dec(IP, IDs), ( Neg == yes, IP \== [] -> atom_codes(T1, [0'-|IDs]) ; atom_codes(T1, IDs) ), W = lit_conv(S, B, VT, T1) ).
ir_lit_conv(E, T, W) :- ir_float_lit(E, V, S, P), ccl_resolve_type(T, R), ccl_is_integer(R), ir_canon_top_noq(T, TU), ir_type_aka(TU, B),
    (   R = base(_, Sp), ( memberchk('_Bool', Sp) ; memberchk(bool, Sp) )
    ->  V =\= 0, V =\= 1, ir_lit_fp_text(V, P, VT), W = lit_conv(S, B, VT, true)
    ;   ir_lit_bounds(R, Lo, Hi), ( ( Lo - 1.0 =:= Lo -> V < Lo ; V =< Lo - 1.0 ) ; V >= Hi + 1.0 ) -> W = lit_range(S, B)   % a 64-bit low bound, which `Lo - 1.0' rounds to Lo, holds Lo itself (1.6.120)
    ;   T1 is truncate(V), T1 =\= V, ir_lit_fp_text(V, P, VT), W = lit_conv(S, B, VT, T1) ).
%% the target's range as floating values: cocolog's integers stop at 64 bits
ir_lit_bounds(R, Lo, Hi) :- ccl_size_align(R, Sz, _), N is Sz * 8, ( ir_signed(R) -> Lo is -(2.0 ** (N - 1)), Hi is 2.0 ** (N - 1) - 1.0 ; Lo = 0.0, Hi is 2.0 ** N - 1.0 ).
ir_float_lit(float(F), F, double, 16) :- number(F), !.
ir_float_lit(cast(base([], [float]), float(F)), F, float, 8) :- number(F), !.
ir_float_lit(cast(base([], [long, double]), ldbl(A)), F, 'long double', 16) :- ( atom(A) -> atom_codes(A, Cs0) ; is_list(A), Cs0 = A ), exclude([C]>>memberchk(C, `lL`), Cs0, Cs), catch(number_codes(F0, Cs), _, fail), F is float(F0), !.
ir_float_lit(neg(X), F, S, P) :- ir_float_lit(X, F0, S, P), F is -F0.
%% a value's text to P digits: the shortest decimal of its rounding, in plain digits where no more than three zeros lead its
%% fraction, else `2.5E-4' (APFloat's toString, its padding 3); ir_fp_text/3 is a constant's text for its LLVM type, another rule
ir_lit_fp_text(V, P, Text) :- P1 is P - 1, atomic_list_concat(['~', P1, 'e'], Fmt), format(atom(A), Fmt, [V]), atom_codes(A, Cs0),
    ( Cs0 = [0'-|Cs] -> Sg = "-" ; Cs = Cs0, Sg = "" ), append(Ms, [0'e, ES|ECs], Cs), number_codes(E1, ECs), ( ES == 0'- -> E0 is -E1 ; E0 = E1 ),
    exclude(==(0'.), Ms, Ds0), reverse(Ds0, Rs0), ir_fp_strip(Rs0, Rs), reverse(Rs, Ds), ir_fp_layout(Sg, Ds, E0, P, Text).
%% ... the digits Ds, the first of the power E0, laid out (1.6.120: a long double's too, ir_ld_text/5)
ir_fp_layout(Sg, Ds, E0, P, Text) :- length(Ds, ND), Exp is E0 - (ND - 1),
    (   Exp >= 0 -> ( ( Exp > 3 ; ND + Exp > P ) -> ir_fp_sci(Ds, E0, Body) ; length(Zs, Exp), maplist(=(0'0), Zs), append(Ds, Zs, Body) )
    ;   E0 >= 0 -> K is E0 + 1, length(Int, K), append(Int, Frac, Ds), append(Int, [0'.|Frac], Body)
    ;   -E0 > 3 -> ir_fp_sci(Ds, E0, Body)
    ;   Z is -E0 - 1, length(Zs, Z), maplist(=(0'0), Zs), append([0'0, 0'.|Zs], Ds, Body) ),
    append(Sg, Body, All), atom_codes(Text, All).
%% A LONG DOUBLE LITERAL'S WORD AS CLANG SAYS IT (1.6.120; APFloat's toString): its value as the long double holds it, x87's
%% 64 bits of significand or the IEEE quad's 113, the text rounded once (ir_ld_value/2, 0.154), M * 2^X; where long double is a
%% double (Apple's arm64) the double's rule stands. Its word is that value to the type's digits, (p * 59 + 195) / 196 -- 20 for
%% x87, 35 for the quad --, the exact digits cut to what the digits need and rounded half up (ir_ld_text/5); its range and its
%% fraction are the exact value's. `int a = 2.9L;' said 2.9, x87's 2.9000000000000000001, and `18446744073709551615.0L',
%% which x87 holds, was past an unsigned long long's range by the double's 2^64
ir_ld_lit(cast(base([], [long, double]), ldbl(A0)), no, M, X, P) :- !, ir_type(base([], [long, double]), LL), ir_ld_digits_of(LL, P),
    ( atom(A0) -> A = A0 ; is_list(A0), atom_codes(A, A0) ), ir_ld_value(A, bv(_, T, X)), ccl_wide(T, w(_, M)).
ir_ld_lit(neg(E), N, M, X, P) :- ir_ld_lit(E, N0, M, X, P), ( N0 == no -> N = yes ; N = no ).
ir_ld_digits_of(x86_fp80, 20).
ir_ld_digits_of(fp128, 35).
%% ... its integer part toward zero, and whether a fraction is left
ir_ld_trunc(M, X, IP, Fr) :- ( X >= 0 -> ccl_mag_shl(M, X, IP), Fr = no ; S is -X, ccl_mag_shr(M, S, IP, Rem), ( Rem == nonzero -> Fr = yes ; Fr = no ) ).
%% ... the largest integer part that the target holds on the value's side
ir_lit_mag_bound(R, Neg, Lim) :- ccl_size_align(R, Sz, _), N is Sz * 8,
    (   ir_signed(R) -> N1 is N - 1, ccl_pow2_mag(N1, P2), ( Neg == yes -> Lim = P2 ; ccl_mag_sub(P2, [1], Lim) )
    ;   Neg == yes -> Lim = []
    ;   ccl_pow2_mag(N, P2), ccl_mag_sub(P2, [1], Lim) ).
%% ... its text: APFloat's toString of M * 2^X to P digits, its padding 3
ir_ld_text(Neg, M, X, P, Text) :- ir_mag_tz(M, TZ), ccl_mag_shr(M, TZ, M1, _), X1 is X + TZ,
    ( X1 >= 0 -> ccl_mag_shl(M1, X1, Sig0), E0 = 0 ; T is -X1, ir_mag_pow5(T, P5), ccl_mag_mul(M1, P5, Sig0), E0 = X1 ),
    ir_mag_bitlen(Sig0, Bits), BR is (P * 196 + 58) // 59,
    ( Bits > BR, TR is (Bits - BR) * 59 // 196, TR > 0 -> ir_mag_pow5(TR, F5), ccl_mag_shl(F5, TR, D10), ccl_mag_divmod(Sig0, D10, Sig, _), E1 is E0 + TR ; Sig = Sig0, E1 = E0 ),
    ccl_mag_dec(Sig, Ds0), ir_dig_trail(Ds0, Ds1, NZ), E2 is E1 + NZ, ir_dig_round(Ds1, P, E2, Ds, E3),
    length(Ds, ND), Ef is E3 + ND - 1, ( Neg == yes -> Sg = "-" ; Sg = "" ), ir_fp_layout(Sg, Ds, Ef, P, Text).
ir_dig_trail(Ds, Out, NZ) :- reverse(Ds, Rs), ir_dig_zeros(Rs, Rs1, 0, NZ), reverse(Rs1, Out).
ir_dig_zeros([0'0, D|Rs], Out, N0, N) :- !, N1 is N0 + 1, ir_dig_zeros([D|Rs], Out, N1, N).
ir_dig_zeros(Rs, Rs, N, N).
ir_dig_round(Ds, P, E, Ds, E) :- length(Ds, N), N =< P, !.
ir_dig_round(Ds, P, E, Out, E1) :- length(Ds, N), length(Keep, P), append(Keep, [Nx|_], Ds), Drop is N - P,
    (   Nx < 0'5 -> ir_dig_trail(Keep, Out, NZ), E1 is E + Drop + NZ
    ;   reverse(Keep, RK), ir_dig_carry(RK, RO, NC), ( RO == [] -> Out = [0'1], E1 is E + N ; reverse(RO, Out), E1 is E + Drop + NC ) ).
ir_dig_carry([0'9|Rs], RO, NC) :- !, ir_dig_carry(Rs, RO, NC0), NC is NC0 + 1.
ir_dig_carry([D|Rs], [D1|Rs], 0) :- !, D1 is D + 1.
ir_dig_carry([], [], 0).
%% ... the limbs' trailing zero bits
ir_mag_tz(M, TZ) :- ccl_mag_bits_be(M, Bits), reverse(Bits, Rs), ir_bits_zeros(Rs, 0, TZ).
ir_bits_zeros([0|Bs], N0, N) :- !, N1 is N0 + 1, ir_bits_zeros(Bs, N1, N).
ir_bits_zeros(_, N, N).
ir_fp_strip([0'0, D|Rs], Out) :- !, ir_fp_strip([D|Rs], Out).
ir_fp_strip(Rs, Rs).
ir_fp_sci([D], E0, Body) :- !, number_codes(E0, Es0), ( Es0 = [0'-|_] -> Es = Es0 ; Es = [0'+|Es0] ), append([D, 0'., 0'0, 0'E], Es, Body).
ir_fp_sci([D|Ds], E0, Body) :- number_codes(E0, Es0), ( Es0 = [0'-|_] -> Es = Es0 ; Es = [0'+|Es0] ), append([D, 0'.|Ds], [0'E|Es], Body).
%% C AND C++: A CONSTANT THAT A BIT-FIELD TRUNCATES (1.6.106; clang's -Wbitfield-constant-conversion): at an initializer's item,
%% an assignment and a global's braces, `implicit truncation from 'int' to bit-field changes value from 5 to 1', a signed
%% one-bit field's `... to a one-bit wide bit-field changes value from 1 to -1 [-Wsingle-bit-bitfield-constant-conversion]';
%% a boolean field none. It built with no word. A field of 64 bits takes any constant, whose type is no wider, and 1 << 64 is past
%% cocolog's integers: the mask is made of 1 << (W - 1) (mended before the chain)
ir_bitfield_warn(bf(_, _, _, W, Signed0), T, E, ET) :- integer(W), W > 0, W < 64, catch(( ccl_resolve_type(T, RM), \+ ( RM = base(_, Sp), ( memberchk('_Bool', Sp) ; memberchk(bool, Sp) ) ),
    ccl_resolve_type(ET, RT), ccl_is_integer(RT), ccl_const_eval(E, V0), ( integer(V0) ; V0 = big(_), W =< 60 ) ), _, fail),
    ( Signed0 == true, \+ ir_scoped_enum_type(RM) -> Signed = true ; Signed = false ), H is 1 << (W - 1), Mk is H - 1 + H,
    ( integer(V0) -> V = V0, ir_bf_width(E, V, RT, OW), OW > W, M is V /\ Mk ; ir_bf_big_low(V0, W, M), V0 = big(V) ),   % a constant past 2^60, its digits (1.6.121)
    ( Signed == true, M >= H -> V1 is M - H - H ; V1 = M ), ( integer(V) -> V1 =\= V ; true ), !,
    ir_bitfield_source(E, ET, S), ( nb_current('$ir_bf_name', Nm), Nm \== no -> true ; Nm = none ),   % the member's name and its item's place (1.6.121)
    ( W =:= 1, Signed == true, V == 1 -> X = bitfield_one(S, V, V1, Nm) ; X = bitfield_trunc(S, V, V1, Nm) ),   % the one-bit word is a 1's alone (1.6.121)
    ( nb_current('$ir_bf_init', yes) -> ir_warn(bfi(X)) ; ir_warn(X) ).
ir_bitfield_warn(_, _, _, _).
%% ... AN ASSIGNMENT NAMES ITS MEMBER (1.6.121), at(N): the driver finds `N = true' on the line (dr_true_start/3)
ir_bf_named(L, G) :- ( L = member(_, N) ; L = arrow(_, N) ), atom(N), !, ir_with_flag('$ir_bf_name', at(N), G).
ir_bf_named(_, G) :- call(G).
%% ... A CONSTANT PAST 2^60 (1.6.121), which the evaluator holds as its digits, big(Text): its W low bits by the limbs, two's complement
%% where it is negative; no field of 60 bits or fewer holds it, so the word is said
ir_bf_big_low(B, W, M) :- ccl_wide(B, w(Sg, Mag)), ccl_pow2_mag(W, P), ccl_mag_divmod(Mag, P, _, R), ccl_narrow(w(1, R), R1), integer(R1), ( Sg < 0, R1 =\= 0 -> M is (1 << W) - R1 ; M = R1 ).
%% ... AN INITIALIZER'S ITEM SAYS IT AT ONCE (1.6.119): clang checks a bit-field's initialization as it initializes the member,
%% member by member in the items' order, before the conversion warnings of the full expression that it holds (ir_ca_full/1);
%% w(bfi(W), P, L) stays in the walk's order where W's would be turned back. `struct B b = {5, 2, 1, 9};' said 9 first
%% ... A CONSTANT NO WIDER THAN THE FIELD IS NONE (mended before the chain, as clang's AnalyzeBitFieldAssignment has it): the
%% source's width is its type's, a bool's one bit, and a negated or complemented constant's the significant bits of its value as a
%% signed number of its type's width, where the value is negative or its type unsigned -- `u = -1' over `unsigned u : 3' is one bit,
%% and `t = -5LL' over a field of 62 bits four; each was a warning that clang says not
ir_bf_width(E, V, RT, OW) :- ( RT = base(_, Sp), ( memberchk('_Bool', Sp) ; memberchk(bool, Sp) ) -> OW0 = 1 ; ccl_size_align(RT, Sz, _), OW0 is Sz * 8 ),
    (   ( E = neg(_) ; E = bitnot(_) ), ( V < 0 ; \+ ir_signed(RT) )
    ->  ( OW0 < 64, V >= 1 << (OW0 - 1) -> Vs is V - (1 << OW0) ; Vs = V ), ( Vs < 0 -> X is -Vs - 1 ; X = Vs ), ir_bit_length(X, BL), OW is BL + 1
    ;   OW = OW0 ).
%% ... A SCOPED ENUM'S FIELD IS NO SIGNED INTEGER TYPE to the warning (1.6.106), as clang's isSignedIntegerType has it, whatever
%% its underlying type: `Sg s : 2' given `Sg::m', -2, is `changes value from -2 to 2', which the field holds
%% A BIT-FIELD'S VALUE IS PROMOTED BY ITS WIDTH (1.6.106; C17 6.3.1.1/2, [conv.prom]/5, as clang's isPromotableBitField): one
%% narrower than an int is an int, one of an int's width an int or an unsigned int by its sign, and a wider one keeps its type, a
%% _BitInt's and a scoped enumeration's too. `unsigned w : 3' holding 6 was an unsigned int, so `w > -1' was false and `w - 7 < 0'
%% too; an enum's field the enum's promotion, C's unsigned int
ir_bf_promote(bf(_, _, _, W, _), V0, T0, L0, V, T, LL) :- integer(W), catch(( ccl_resolve_type(T0, R0), ccl_is_integer(R0), \+ ir_bitint_type(R0), \+ ir_scoped_enum_type(R0) ), _, fail),
    ( W < 32 -> T = base([], [int]) ; W =:= 32 -> ( ir_signed(R0) -> T = base([], [int]) ; T = base([], [unsigned, int]) ) ), !, LL = i32, ir_convert(V0, T0, L0, T, LL, V).
ir_bf_promote(_, V, T, LL, V, T, LL).
ir_scoped_enum_type(base(_, [E])) :- compound(E), ( E = enum_class(_, _) -> true ; E = enum(Tag, _), catch(ccl_scoped_enum(Tag), _, fail) ), !.
%% ... and the source by its own type, as written, no promotion (1.6.106): `(char)5' is a `'char'', an enumerator in C++ its
%% enum's, `'U''
ir_bitfield_source(E, ET, S) :- ccl_lang(cpp), catch(ccl_resolve_type(ET, RT), _, fail), ir_enum_of(E, RT, Tag), ir_enum_scoped_text(Tag, S), !.   % by its scope (1.6.122)
ir_bitfield_source(_, ET, S) :- ir_type_aka(ET, S).
%% ... the source by its typedef's name where no promotion changes its type: `(myint)305' is `'myint' (aka 'int')'
ir_const_conv_source(ET, RT, const_conv(_, SB, V, V1, Now), const_conv(SA, SB, V, V1, Now)) :- ir_has_typedef(ET), catch(( ccl_promote(RT, PT), ccl_resolve_type(PT, RP), RP == RT ), _, fail), ir_type_aka(ET, SA), !.
ir_const_conv_source(_, _, W, W).
%% ... C++'S ENUMERATOR IS OF ITS ENUMERATION ([dcl.enum]/5; 1.6.122): `char a = S::Big;' over `enum E { Big = 300 }' in S is
%% `implicit conversion from 'S::E' to 'char'', the enumeration by its scope wherever it is said -- a class's `'S::E'', a
%% namespace's `'N::H'' ('$cpp_type_ns'), a file's `'G''; a sum of enumerators is an int, and C's enumerator is. It said `'int''
ir_enum_conv_source(E, RT, const_conv(_, SB, V, V1, Now), const_conv(SA, SB, V, V1, Now)) :- ccl_lang(cpp), ir_enum_of(E, RT, Tag), ir_enum_scoped_text(Tag, SA), !.
ir_enum_conv_source(_, _, W, W).
ir_enum_of(_, base(_, [X]), Tag) :- compound(X), X = enum(Tag, _), atom(Tag), Tag \== anon, !.
ir_enum_of(id(N), _, Tag) :- atom(N), nb_current('$ccl_enums', L), ccl_enumerator_tag(N, L, Tag), atom(Tag), Tag \== anon.
ir_enum_scoped_text(Tag, S) :- catch(ck_cpp_member_enum(Tag, S0), _, fail), !, S = S0.
ir_enum_scoped_text(Tag, S) :- catch('$cpp_type_ns'(Tag, NP), _, fail), is_list(NP), findall(A, ( member(A, NP), atom(A), A \== global ), As), As \== [], !,
    atomic_list_concat(Ps, '.', Tag), last(Ps, Bare), append(As, [Bare], Qs), atomic_list_concat(Qs, '::', S).
ir_enum_scoped_text(Tag, Tag).
ir_const_conv(E, ET, T, const_conv(SA, SB, V, V1, Now)) :- \+ E = chr(_), ccl_is_integer(ET), ccl_resolve_type(T, R), R = base(_, S), \+ memberchk('_Bool', S), \+ memberchk(bool, S),
    ccl_is_integer(R), \+ ccl_resolve_type(ET, base(_, ['_Bool'])), ir_const_wrapped(E, ET, V),
    ccl_size_align(R, Sz, _), N is Sz * 8, N < 64, ( ir_signed(R) -> Lo is -(1 << (N - 1)), Hi is (1 << (N - 1)) - 1 ; Lo is -(1 << (N - 1)), Hi is (1 << N) - 1 ),
    ( V < Lo ; V > Hi ), !, M is V mod (1 << N), ( ir_signed(R), M >= 1 << (N - 1) -> V1 is M - (1 << N) ; V1 = M ),
    ( ir_signed(R), V > Hi, V < 1 << N -> Now = now ; Now = later ),   % said at once where the value has the width, the sign alone changed; later where it is wider
    ccl_promote(ET, PT), ir_type_aka(PT, SA), ( ccl_lang(cpp) -> TU = T ; ir_canon_top_noq(T, TU) ), ir_type_aka(TU, SB).   % the target by its own name, `'u8' (aka 'unsigned char')', its qualifiers C++'s alone (1.6.106)
ir_ptr_warn_kind(E, ET, T, K) :- ccl_resolve_type(T, ptr(_, Y)), ccl_resolve_type(ET, R), ( R = ptr(_, X) ; R = arr(_, X) ), !,
    \+ ir_null_ptr_const(E), \+ E = u8str(_),
    ccl_resolve_type(X, RX), ccl_resolve_type(Y, RY), \+ RX = fn(_, _, _), \+ RY = fn(_, _, _),
    (   RX = base(_, SX), RY = base(_, SY), ir_sign_free(SX, KX), ir_sign_free(SY, KY), KX == KY, KX \== [void], ir_signs(SX, GX), ir_signs(SY, GY), GX \== GY
    ->  ( ( SX == [char] ; SY == [char] ) -> K = plain_char ; K = sign )
    ;   ir_top_quals(RX, QX), ir_top_quals(RY, QY), member(Q, QX), \+ memberchk(Q, QY) -> K = discards
    ;   RX = ptr(_, _), RY = ptr(_, _), catch(ccl_compat_canon(RX, CX0), _, fail), catch(ccl_compat_canon(RY, CY0), _, fail),
        ir_canon_noq(CX0, NX), ir_canon_noq(CY0, NY), NX == NY, ir_canon_top_noq(CX0, CX), ir_canon_top_noq(CY0, CY), ir_canon_c_quals(CX, CX1), ir_canon_c_quals(CY, CY1), CX1 \== CY1 -> K = nested ).
%% the language's own qualifiers are none of C's (1.6.126): `own' and a tie at a nested level made `&o' of an `own char *o' for a
%% `char **' parameter `passing 'char **' to parameter of type 'char **' discards qualifiers in nested pointer types'
ir_canon_c_quals(base(Q, S), base(Q1, S)) :- !, ir_c_quals(Q, Q1).
ir_canon_c_quals(ptr(X), ptr(X1)) :- !, ir_canon_c_quals(X, X1).   % the canonical form's pointer (ccl_type_canon_/2)
ir_canon_c_quals(arr(B, X), arr(B, X1)) :- !, ir_canon_c_quals(X, X1).
ir_canon_c_quals(T, T).
ir_c_quals(Q, Q1) :- ( is_list(Q) -> exclude(ir_own_qual, Q, Q1) ; Q1 = Q ).
ir_own_qual(Q) :- ( Q == own ; nonvar(Q), Q = tie(_) ).
ir_top_quals(base(Q, _), Qs) :- !, ir_cv_quals(Q, Qs).
ir_top_quals(ptr(Q, _), Qs) :- !, ir_cv_quals(Q, Qs).
ir_top_quals(_, []).
ir_cv_quals(Q, Qs) :- ( is_list(Q) -> findall(X, ( member(X, Q), memberchk(X, [const, volatile]) ), Qs) ; Qs = [] ).
ir_signs(S, G) :- ( memberchk(unsigned, S) -> G = unsigned ; memberchk(signed, S) -> G = signed ; S == [char] -> G = plain ; G = signed ).
ir_canon_top_noq(base(_, S), base([], S)) :- !.
ir_canon_top_noq(ptr(_, X), ptr([], X)) :- !.
ir_canon_top_noq(T, T).
%% A NULL POINTER CONSTANT (C17 6.3.2.3/3): an integer constant expression of value 0, or one cast to `void *' with no qualifier;
%% `(const char *)0' and `(const void *)0' are none, and clang warns of the qualifiers they drop
ir_null_ptr_const(cast(T, X)) :- !, catch(ccl_resolve_type(T, ptr(_, base(Q, [void]))), _, fail), ir_cv_quals(Q, []), ir_null_ptr_const(X).
ir_null_ptr_const(E) :- catch(( ccl_type_of(E, T), T \== unknown, ccl_resolve_type(T, R), ccl_is_integer(R), ccl_const_eval(E, V) ), _, fail), V == 0.
%% C'S WORDS OF AN INTEGER FOR A POINTER AND OF A POINTER FOR AN INTEGER (1.6.77) are clang's whole: `... with an expression of
%% type 'int *'; dereference with * [-Wint-conversion]' where the pointee is the target's type, `...; take the address with &'
%% where the source is an lvalue whose address the target's type takes, an array by its own type, and C's flag after them
ir_int_conv_hint(ptr_int, _, ET, T, deref) :- catch(ccl_resolve_type(ET, ptr(_, P)), _, fail), catch(ccl_type_canon(P, K1), _, fail), catch(ccl_type_canon(T, K2), _, fail), K1 == K2, !.
ir_int_conv_hint(int_ptr, E, ET, T, addr) :- ir_c_lvalue(E), catch(ccl_type_canon(ptr([], ET), K1), _, fail), catch(ccl_type_canon(T, K2), _, fail), K1 == K2, !.
ir_int_conv_hint(_, _, _, _, none).
%% ... a string literal by its array's type, `'char[4]'' for "str", as clang names it (1.6.86): it was `'char *''
ir_str_arr_text(str(Cs), A) :- is_list(Cs), length(Cs, N), N1 is N + 1, atomic_list_concat(['char[', N1, ']'], A).
ir_c_lvalue(id(N)) :- atom(N), \+ catch(ccl_enum_value(N, _), _, fail), catch(ccl_type_of(id(N), T), _, fail), nonvar(T), \+ ( compound(T), T = fn(_, _, _) ), !.
ir_c_lvalue(deref(_)).
ir_c_lvalue(member(_, _)).
ir_c_lvalue(arrow(_, _)).
ir_c_lvalue(index(_, _)).
%% POINTERS OF INCOMPATIBLE TYPES (1.6.23; C17 6.5.16.1/1, which a call's argument and a return take as by assignment):
%% where a value is taken as if by assignment, a pointer -- or an array or a function, which become one -- for a pointer
%% whose pointee is not compatible with its own is refused in clang's words (its -Wincompatible-pointer-types is an error
%% since clang 20, GCC 14's too), `incompatible pointer types initializing 'int *' with an expression of type 'char *'',
%% and `incompatible function pointer types ...' over two functions; it was taken. Every qualifier is set aside at each
%% level, as clang only warns that one is discarded; so is the sign of an integer pointee, `char *' for `unsigned char
%% *', which it warns of; a `void *' on either side and a null pointer constant are taken, an enumeration is its
%% integer type (ccl_canon_compat/2)
ir_ptr_clash(E, ET, T, K) :- ET \== unknown, ccl_resolve_type(T, ptr(_, Y)), ccl_resolve_type(ET, R),
    ( R = ptr(_, X) ; R = arr(_, X) ; R = fn(_, _, _), X = R ), !,
    \+ ir_void_pointee(X), \+ ir_void_pointee(Y), \+ ( catch(ccl_const_eval(E, V), _, fail), V == 0 ),
    catch(ccl_compat_canon(X, KX0), _, fail), catch(ccl_compat_canon(Y, KY0), _, fail), ir_canon_noq(KX0, KX), ir_canon_noq(KY0, KY),
    \+ ccl_canon_compat(KX, KY), \+ ir_sign_only(KX, KY),
    ( KX = fn(_, _, _), KY = fn(_, _, _) -> K = function ; K = object ).
ir_void_pointee(X) :- catch(ccl_resolve_type(X, base(_, [void])), _, fail).
ir_canon_noq(base(_, [W]), K) :- ir_wide_char_int(W, S), !, ccl_compat_canon(base([], S), K0), ir_canon_noq(K0, K).   % a wide literal's own type is its typedef's integer type
ir_canon_noq(base(_, S), base([], S)) :- !.
ir_canon_noq(T, T) :- \+ compound(T), !.
ir_canon_noq(T, T1) :- T =.. [F|As], ir_canon_noq_l(As, As1), T1 =.. [F|As1].
ir_canon_noq_l([], []).
ir_canon_noq_l([A|As], [B|Bs]) :- ir_canon_noq(A, B), ir_canon_noq_l(As, Bs).
ir_wide_char_int(wchar_t, [int]).
ir_wide_char_int(char16_t, [unsigned, short]).
ir_wide_char_int(char32_t, [unsigned, int]).
ir_wide_char_int(char8_t, [unsigned, char]).
ir_sign_only(base(_, S1), base(_, S2)) :- ir_sign_free(S1, K), ir_sign_free(S2, K), K \== [void].
ir_sign_free(S, K) :- is_list(S), subtract(S, [signed, unsigned], K0), ( K0 == [] -> K = [int] ; K = K0 ), forall(member(X, K), atom(X)).
%% A VOID VALUE IS NO VALUE (1.6.14; C17 6.3.2.2/1, "the (nonexistent) value of a void expression shall not be used in any
%% way"; [basic.fundamental]/13, [expr.type.conv]): where a value is taken as if by assignment -- an initializer, an assignment,
%% an argument, a return -- a void one is refused at its line in clang's words, C's by the place (`initializing 'int' with an
%% expression of incompatible type 'void'', `assigning to', `passing 'void' to parameter of incompatible type', `returning
%% 'void' from a function with incompatible result type') and C++'s by the object (`cannot initialize a variable of type 'int'
%% with an rvalue of type 'void'', a member subobject, an array element, a return object, a parameter; `no viable conversion
%% from 'void' to 'S'' for a class). Through 1.6.13 each went on as a value `none' of LLVM type void, `%t2 = sext void
%% none to i32', which LLVM's parser refused at a line of the IR, none of the program's. A void value is the one a call of a function that returns void, a cast to void, a
%% comma over one and a conditional over one give (ccl_void_typed/1, of the type the lowering answered with the value)
ir_void_operand(T, LL) :- ( LL == void ; ccl_void_typed(T) ), !.
ir_void_expr(E) :- catch(ccl_type_of(E, T), _, fail), ccl_void_typed(T).
ir_void_check(Site, ET, T) :- ( ccl_void_typed(ET), \+ ccl_void_typed(T) -> ir_type_aka(T, B), ir_void_word(Site, T, S), ir_fail(void_value(S, B)) ; true ).
ir_void_word(Site, _, Site) :- ccl_lang(c), !.
ir_void_word(initializing, T, conversion) :- ir_record_type(T), !.
ir_void_word(initializing, _, K) :- !, ( nb_current('$ir_init_of', K0), K0 \== [] -> K = K0 ; K = variable ).   % an aggregate's item is a member's or an element's (ir_init_slot/5)
ir_void_word(returning, T, return_conversion) :- ir_record_type(T), !.
ir_void_word(returning, _, return_object) :- !.
ir_void_word(passing, T, conversion) :- ir_record_type(T), !.   % a class's parameter is copy-initialized
ir_void_word(passing, _, parameter) :- !.
ir_void_word(assigning, T, overloaded_assign) :- ir_record_type(T), !.   % a class's assignment is its operator=, `no viable overloaded '=''
ir_void_word(Site, _, Site).
ir_record_type(T) :- catch(ccl_resolve_type(T, R), _, fail), R = base(_, [S]), ( S = struct(_, _) ; S = union(_, _) ), !.
%% ... an aggregate's item initializes a member or an element, which C++'s words name: the kind for the items' time
ir_init_as(K, G) :- ( nb_current('$ir_init_of', K0) -> true ; K0 = [] ), nb_setval('$ir_init_of', K),
    (   catch(G, X, ( nb_setval('$ir_init_of', K0), throw(X) )) -> nb_setval('$ir_init_of', K0)
    ;   nb_setval('$ir_init_of', K0), fail ).
%% ... AND THROUGH AN ELLIPSIS (C17 6.5.2.2/7, [expr.call]/12): `argument type 'void' is incomplete', C++'s `cannot pass
%% expression of type 'void' to variadic function'
ir_void_vararg(A, T) :- ( ccl_void_typed(T) -> ( ccl_lang(cpp), ir_format_expected(A, X) -> ir_fail(void_vararg_fmt(X)) ; ir_fail(void_vararg) ) ; true ).
%% ... the call's callee and arguments, the lowering's while it lowers them, for the format's type of a void argument
%% (1.6.27, ir_format_expected/2)
ir_with_call(F, Args, G) :- ( nb_current('$ir_vcall', C0) -> true ; C0 = none ), nb_setval('$ir_vcall', c(F, Args)),
    ( catch(G, X, ( nb_setval('$ir_vcall', C0), throw(X) )) -> nb_setval('$ir_vcall', C0) ; nb_setval('$ir_vcall', C0), fail ).
ir_int_ptr_clash(_, ET, T, ptr_int) :- ET \== unknown, ccl_resolve_type(ET, R), ( R = ptr(_, _) ; R = arr(_, _) ; R = fn(_, _, _) ),
    ccl_resolve_type(T, RT), RT = base(_, S), ccl_is_integer(RT), \+ memberchk('_Bool', S), \+ memberchk(bool, S), !.
ir_int_ptr_clash(E, ET, T, int_ptr) :- ET \== unknown, ccl_resolve_type(T, ptr(_, _)), ccl_resolve_type(ET, R), ccl_is_integer(R),
    \+ ( catch(ccl_const_eval(E, V), _, fail), V == 0 ), !.   % a null pointer constant, an integer constant expression of 0 (6.3.2.3/3)
ir_null_value(_, ptr, null) :- !.
ir_null_value(_, '{ ptr, i64 }', zeroinitializer) :- !.
ir_null_value(To, _, -1) :- ir_data_memptr(To), !.
ir_null_value(_, TL, 0) :- ir_bits(TL, _), !.
ir_null_value(To, _, _) :- ir_fail(nullptr_conversion(To)).
ir_route_desig([N|Ns], D) :- ir_route_desig_(Ns, id(N), D).
ir_route_desig_([], D, D).
ir_route_desig_([N|Ns], D0, D) :- ir_route_desig_(Ns, member(D0, N), D).
ir_isfn(T) :- ccl_resolve_type(T, fn(_, _, _)).
ir_complex_convert(V, _, FL, _, TL, V) :- FL == TL, !.
ir_complex_convert(V, From, FL, To, TL, V1) :- ccl_is_complex(From), ccl_is_complex(To), !, ir_complex_parts(V, FL, R, I), ir_complex_elem(FL, FE), ir_complex_elem(TL, TE),
    ccl_complex_real(From, FR), ccl_complex_real(To, TR), ir_convert(R, FR, FE, TR, TE, R1), ir_convert(I, FR, FE, TR, TE, I1), ir_complex_make(TL, R1, I1, V1).
ir_complex_convert(V, From, FL, To, TL, V1) :- ccl_is_complex(To), !, ir_complex_elem(TL, EL), ccl_complex_real(To, RT), ir_convert(V, From, FL, RT, EL, R), ir_zero(EL, Z), ir_complex_make(TL, R, Z, V1).
ir_complex_convert(V, From, FL, To, TL, V1) :- ir_complex_parts(V, FL, R, _), ir_complex_elem(FL, EL), ccl_complex_real(From, RT), ir_convert(R, RT, EL, To, TL, V1).
ir_is_bool(T) :- ccl_resolve_type(T, base(_, S)), ( memberchk(bool, S) ; memberchk('_Bool', S) ), !.   % C's _Bool too (0.108): `_Bool b = 42' is 1
ir_to_bool(V, From, FL, V1) :- ccl_decimal_kind(From, K), !, ir_dec_nonzero(K, FL, V, C), ir_fresh(V1), ir_ins([V1, ' = zext i1 ', C, ' to i8']).   % a decimal is true where it is no zero (0.129)
ir_to_bool(V, From, FL, V1) :-
    ir_fresh(C),
    (   FL == '{ ptr, i64 }' -> ir_memfn_nonnull(V, C)   % a pointer to member function is null when its `ptr' is (0.100): std::function's `__not_null(_Rp _Class::*)' tests it
    ;   ir_data_memptr(From) -> ir_ins([C, ' = icmp ne i64 ', V, ', -1'])   % a pointer to a data member is null at -1 (0.161)
    ;   ir_fp_ll(FL) -> ir_zero(FL, Z0), ir_ins([C, ' = fcmp une ', FL, ' ', V, ', ', Z0])   % the type's own zero: x86_fp80 takes no `0.0'
    ;   ( FL == ptr ; ir_isfn(From) ) -> ir_ins([C, ' = icmp ne ptr ', V, ', null'])
    ;   ir_ins([C, ' = icmp ne ', FL, ' ', V, ', 0']) ),
    ir_fresh(V1), ir_ins([V1, ' = zext i1 ', C, ' to i8']).
ir_data_memptr(T) :- ccl_resolve_type(T, memptr(_, _, F)), \+ ccl_resolve_type(F, fn(_, _, _)), !.   % a pointer to a data member, an i64 offset
ir_memfn_nonnull(V, C) :- ir_fresh(P), ir_ins([P, ' = extractvalue { ptr, i64 } ', V, ', 0']),
    (   ccl_memptr_arm   % ARM's form (0.161): a virtual member at the table's first slot has a null ptr and the mark in adj
    ->  ir_fresh(C0), ir_ins([C0, ' = icmp ne ptr ', P, ', null']), ir_fresh(A), ir_ins([A, ' = extractvalue { ptr, i64 } ', V, ', 1']),
        ir_fresh(A1), ir_ins([A1, ' = and i64 ', A, ', 1']), ir_fresh(C1), ir_ins([C1, ' = icmp ne i64 ', A1, ', 0']), ir_ins([C, ' = or i1 ', C0, ', ', C1])
    ;   ir_ins([C, ' = icmp ne ptr ', P, ', null']) ).
ir_op1(Op, FL, V, TL, R) :- ir_fresh(R), ir_ins([R, ' = ', Op, ' ', FL, ' ', V, ' to ', TL]).
ir_bits(LL, N) :- atom_concat(i, A, LL), atom_codes(A, Cs), catch(number_codes(N, Cs), _, fail), !.
%% C23'S DECIMAL FLOATING TYPES (0.129), as gcc builds them: a `_Decimal32', `_Decimal64', `_Decimal128' value is its BID encoding
%% (IEEE 754-2008's binary integer decimal), CARRIED in LLVM as a float, a double and an fp128 -- never computed on as one -- so the
%% SysV ABI passes it where gcc does, in an SSE register (one xmm for the fp128 too), and every operation is a call of the
%% compiler's own decimal runtime (0.243; libgcc's until then), libgcc's routines by name: `__ccl_bid_adddd3', `__ccl_bid_ltdd2',
%% `__ccl_bid_floatsidd', `__ccl_bid_truncdddf' ... (the suffix sd, dd or td the kind). A comparison answers a long whose sign tells
%% (eq and ne zero where equal, lt below zero ...); a negation flips the sign bit, as gcc does; a literal is encoded here from its
%% text, exactly, rounded half to even past the precision.
ir_dec_ll(32, float).  ir_dec_ll(64, double).  ir_dec_ll(128, fp128).
ir_dec_ill(32, i32).  ir_dec_ill(64, i64).  ir_dec_ill(128, i128).
ir_dec_sfx(32, sd).  ir_dec_sfx(64, dd).  ir_dec_sfx(128, td).
%% kind: precision, bias, the least and the greatest quantum exponent, the coefficient's bits in the short form, the width
ir_dec_params(32, 7, 101, -101, 90, 23, 32).
ir_dec_params(64, 16, 398, -398, 369, 53, 64).
ir_dec_params(128, 34, 6176, -6176, 6111, 113, 128).
%% THE DECIMAL RUNTIME IS THE COMPILER'S (0.243): module/bidrt.c, which cicilang compiles into library/ccl_bidrt.pl
%% (module/gen-bidrt.sh); a call notes its routine's definition in the module, internal, and the definitions of the routines it
%% calls (ccl_bidrt_calls/2), each once -- so a machine without libgcc's decimal runtime links, and two objects that call one
%% routine link
ir_dec_rt(F) :- ir_bidrt_ready, ( ccl_bidrt_text(F, _) -> ir_dec_rt_note([F]) ; ir_fail(decimal_runtime_routine(F)) ).
ir_dec_rt_note([]).
ir_dec_rt_note([F|Fs]) :- nb_getval('$ir_externs', Es),
    ( memberchk(F-_, Es) -> ir_dec_rt_note(Fs) ; ccl_bidrt_text(F, T), ir_note_extern(F, raw(T)), ccl_bidrt_calls(F, Cs), append(Cs, Fs, Fs1), ir_dec_rt_note(Fs1) ).
ir_dec_call(F, Ret, ArgLLs, Vals, V) :- ir_dec_rt(F), ir_dec_args(ArgLLs, Vals, Ps), atomic_list_concat(Ps, ', ', PA), ( var(V) -> ir_fresh(V) ; true ), ir_ins([V, ' = call ', Ret, ' @', F, '(', PA, ')']).   % a name already made (a step's) is taken
ir_dec_args([], [], []).
ir_dec_args([L|Ls], [V|Vs], [P|Ps]) :- atomic_list_concat([L, ' ', V], P), ir_dec_args(Ls, Vs, Ps).
ir_dec_arith(Op, K, LL, A, B, V) :- ir_dec_arith_into(Op, K, LL, A, B, V).
ir_dec_arith_into(Op, K, LL, A, B, V) :- ( ir_dec_opname(Op, N) -> true ; ir_fail(decimal_operator(Op)) ), ir_dec_sfx(K, S), atomic_list_concat(['__ccl_bid_', N, S, '3'], F), ir_dec_call(F, LL, [LL, LL], [A, B], V).
ir_dec_opname('+', add).  ir_dec_opname('-', sub).  ir_dec_opname('*', mul).  ir_dec_opname('/', div).
ir_dec_cmp(Op, K, LL, A, B, C) :- ir_dec_cmpname(Op, N, P), ir_dec_sfx(K, S), atomic_list_concat(['__ccl_bid_', N, S, '2'], F), ir_dec_call(F, i64, [LL, LL], [A, B], R), ir_fresh(C), ir_ins([C, ' = icmp ', P, ' i64 ', R, ', 0']).
ir_dec_cmpname('==', eq, eq).  ir_dec_cmpname('!=', ne, ne).  ir_dec_cmpname('<', lt, slt).  ir_dec_cmpname('<=', le, sle).  ir_dec_cmpname('>', gt, sgt).  ir_dec_cmpname('>=', ge, sge).
ir_dec_nonzero(K, LL, V, C) :- ir_zero(LL, Z), ir_dec_cmp('!=', K, LL, V, Z, C).   % the carrier's all-zero bits are a decimal zero (exponent the least)
ir_dec_negate(K, LL, V0, V) :- ir_dec_ill(K, IL), ir_dec_params(K, _, _, _, _, _, N), N1 is N - 1, ccl_w_shl(1, N1, SB0), ccl_w_sub(0, SB0, SB), ir_dec_num_text(SB, SBT),
    ir_fresh(I), ir_ins([I, ' = bitcast ', LL, ' ', V0, ' to ', IL]), ir_fresh(X), ir_ins([X, ' = xor ', IL, ' ', I, ', ', SBT]), ir_fresh(V), ir_ins([V, ' = bitcast ', IL, ' ', X, ' to ', LL]).
ir_dec_one(K, One) :- ir_dec_text(K, d(0, [0'1], 0, no), One).
ir_dec_literal(K, A, V) :- ( ir_dec_parse(A, Ds, E) -> ir_dec_fit(K, d(0, Ds, E, no), D), ir_dec_text(K, D, V) ; ir_fail(decimal_literal(A)) ).
%% the text of a literal (`0.1', `1.0e5', `.5'): its digits, leading zeros dropped, and the exponent of the last one
ir_dec_parse(A, Ds, E) :- atom_codes(A, Cs),
    ( append(Ms, [X|Es0], Cs), ( X =:= 0'e ; X =:= 0'E ) -> ir_dec_exp(Es0, Ex) ; Ms = Cs, Ex = 0 ),
    ( append(Is, [0'.|Fs], Ms) -> true ; Is = Ms, Fs = [] ), append(Is, Fs, Ds0), length(Fs, F), ir_dec_strip(Ds0, Ds), E is Ex - F.
ir_dec_exp([0'-|Ds], E) :- !, number_codes(E0, Ds), E is -E0.
ir_dec_exp([0'+|Ds], E) :- !, number_codes(E, Ds).
ir_dec_exp(Ds, E) :- number_codes(E, Ds).
ir_dec_strip([0'0|Ds], R) :- !, ir_dec_strip(Ds, R).
ir_dec_strip(Ds, Ds).
%% d(Sign, Digits, Exponent, Inf) fitted to the kind: at most its precision, rounded half to even; an exponent past the greatest
%% clamped by padding the coefficient with zeros where it holds them, else an infinity; one past the least rounded away
ir_dec_fit(_, d(S, Ds, E, I), d(S, Ds, E, I)) :- ( I == yes ; I == nan ), !.   % an infinity or a NaN stays one (0.137)                         % an infinity stays one (0.13x: an overflow folded twice was a zero)
ir_dec_fit(K, d(S, Ds0, E0, _), d(S, Ds, E, Inf)) :- ir_dec_params(K, P, _, Emin, Emax, _, _),
    ir_dec_round_to(Ds0, E0, P, Ds1, E1),
    (   Ds1 == [] -> Ds = [], E is max(Emin, min(Emax, E1)), Inf = no
    ;   E1 > Emax -> D is E1 - Emax, length(Ds1, N), ( N + D =< P -> length(Z, D), ir_dec_zeros(Z), append(Ds1, Z, Ds), E = Emax, Inf = no ; Ds = [], E = Emax, Inf = yes )
    ;   E1 < Emin -> D is Emin - E1, ir_dec_drop_round(Ds1, D, Ds), E = Emin, Inf = no
    ;   Ds = Ds1, E = E1, Inf = no ).
ir_dec_zeros([]).
ir_dec_zeros([0'0|Zs]) :- ir_dec_zeros(Zs).
ir_dec_round_to(Ds, E, P, Ds1, E1) :- length(Ds, N),
    (   N =< P -> Ds1 = Ds, E1 = E
    ;   D is N - P, ir_dec_drop_round(Ds, D, Ds2), E2 is E + D, length(Ds2, N2),
        ( N2 > P -> append(Ds3, [_], Ds2), Ds1 = Ds3, E1 is E2 + 1 ; Ds1 = Ds2, E1 = E2 ) ).   % 9...9 rounded up to 10...0: one digit fewer, the exponent one more
%% the last D digits dropped, the rest rounded half to even
ir_dec_drop_round(Ds, D, R) :- length(Ds, N),
    (   D > N -> R = []
    ;   D =:= N -> ( Ds = [F|Rest], ( F > 0'5 ; F =:= 0'5, member(X, Rest), X =\= 0'0 ) -> R = [0'1] ; R = [] )
    ;   Keep is N - D, length(K0, Keep), append(K0, Dropped, Ds), Dropped = [F|Rest], last(K0, LastK),
        ( ( F > 0'5 ; F =:= 0'5, ( member(X, Rest), X =\= 0'0 -> true ; (LastK - 0'0) mod 2 =:= 1 ) ) -> ir_dec_incr(K0, R0) ; R0 = K0 ),
        ir_dec_strip(R0, R) ).
ir_dec_incr(Ds, R) :- reverse(Ds, Rv), ir_dec_incr_(Rv, 1, Rv1), reverse(Rv1, R).
ir_dec_incr_([], 0, []) :- !.
ir_dec_incr_([], 1, [0'1]).
ir_dec_incr_([D|Ds], Cy, [D1|Ds1]) :- V is D - 0'0 + Cy, ( V =:= 10 -> D1 = 0'0, Cy1 = 1 ; D1 is 0'0 + V, Cy1 = 0 ), ir_dec_incr_(Ds, Cy1, Ds1).
%% the BID bits, spelled as the carrier: `bitcast (i64 N to double)', N the signed reading of the pattern
ir_dec_text(K, D, Text) :- ir_dec_bits(K, D, N), ir_dec_ill(K, IL), ir_dec_ll(K, LL), ir_dec_num_text(N, NT), atomic_list_concat(['bitcast (', IL, ' ', NT, ' to ', LL, ')'], Text).
ir_dec_num_text(N, T) :- ( integer(N) -> atom_number(T, N) ; N = big(A), T = A ).
ir_dec_bits(K, d(S, Ds, E, Inf), N) :- ir_dec_params(K, _, Bias, _, _, Sh, W),
    (   Inf == yes -> W8 is W - 8, ccl_w_shl(120, W8, U)                                   % 0x78 in the top byte: an infinity
    ;   Inf == nan -> W8 is W - 8, ccl_w_shl(124, W8, U)                                   % 0x7c: a quiet NaN (0.137)
    ;   ir_dec_digits_value(Ds, C), BE is E + Bias, ccl_w_shl(1, Sh, Lim),
        (   ccl_w_cmp(C, Lim, <) -> ccl_w_shl(BE, Sh, X), ccl_w_add(X, C, U)              % the short form: the exponent, then the coefficient
        ;   Sh2 is Sh - 2, ccl_w_shl(BE, Sh2, X1), W3 is W - 3, ccl_w_shl(3, W3, X0), ccl_w_sub(C, Lim, Low), ccl_w_add(X0, X1, X2), ccl_w_add(X2, Low, U) ) ),   % the long form: `11', the exponent, the coefficient's low bits (its top `100' implied)
    (   S =:= 1 -> W1 is W - 1, ccl_w_shl(1, W1, H), ccl_w_sub(U, H, N) ; N = U ).        % the sign bit set: the pattern read as a signed integer
ir_dec_digits_value([], 0) :- !.
ir_dec_digits_value(Ds, V) :- ccl_limbs_of_dec(Ds, [], Ls0), ccl_mag_norm(Ls0, Ls), ccl_narrow(w(1, Ls), V).
%% a decimal global's constant (0.129): a literal of any decimal kind, re-encoded in the global's own; its negation; an integer constant
ir_dec_fold(E, K, D) :- ir_dec_fold_(E, D0), ir_dec_fit(K, D0, D).
ir_dec_fold_(dec32(A), d(0, Ds, E, no)) :- !, ir_dec_parse(A, Ds, E).
ir_dec_fold_(dec64(A), d(0, Ds, E, no)) :- !, ir_dec_parse(A, Ds, E).
ir_dec_fold_(dec128(A), d(0, Ds, E, no)) :- !, ir_dec_parse(A, Ds, E).
ir_dec_fold_(neg(X), d(S1, Ds, E, I)) :- !, ir_dec_fold_(X, d(S, Ds, E, I)), S1 is 1 - S.
ir_dec_fold_(pos(X), D) :- !, ir_dec_fold_(X, D).
ir_dec_fold_(paren(X), D) :- !, ir_dec_fold_(X, D).
ir_dec_fold_(cast(T, X), D) :- ccl_decimal_kind(T, K), !, ir_dec_fold_(X, D0), ir_dec_fit(K, D0, D).   % a cast rounds to its type's digits
%% THE ARITHMETIC OF A DECIMAL CONSTANT (IEEE 754-2008's, as gcc folds it): the operation's type is the operands' wider
%% decimal one, each operand converted to it (an integer of more digits rounded), the exact result rounded half to even
%% to its digits (ir_dec_fit/3): a sum at the smaller exponent, a product at the exponents' sum, a quotient exact at the
%% exponents' difference where it can be, its trailing zeros dropped toward it, else to the type's digits with a sticky
%% digit for the rounding. An infinity, a division by zero and anything else is not folded.
ir_dec_fold_(bin(Op, A, B), D) :- memberchk(Op, ['+', '-', '*', '/']), catch(ccl_type_of(bin(Op, A, B), T), _, fail), ccl_decimal_kind(T, K), !,
    ir_dec_fold_(A, DA0), ir_dec_fold_(B, DB0), ir_dec_fit(K, DA0, DA), ir_dec_fit(K, DB0, DB), ir_dec_op(Op, K, DA, DB, D0), ir_dec_fit(K, D0, D).
%% A BINARY FLOATING CONSTANT converted to a decimal type (0.132; C23 6.3.1.5), as gcc folds it: the value of the floating
%% expression (ir_fp_value/2, rounded to a float for a float's), taken apart into an odd integer M and a power of two,
%% is exactly M x 2^E x 10^0 for E >= 0 and M x 5^-E x 10^E below; then gcc's own steps -- its text of the value (57
%% digits, trailing zeros cropped to `d.d': 100.0 is 10E1, 2.5 25E-1, 0.0 0E-1), a _Decimal128 of it (34 digits), the
%% type's digits (ir_dec_fit/3), each rounded half to even. A LONG DOUBLE takes the same steps from its own exact value
%% (0.154; bv/3): it was refused, `decimal_constant(E)', while its literal held a double's value.
ir_dec_fold_(X, D) :- ir_binary_fp_type(X, F), catch(ir_fp_value(X, V0), _, fail), number(V0), !,
    ir_fp_float(V0, V1), ( F == float -> ir_float_round(V1, V) ; F == half -> ir_half_round(V1, V) ; V = V1 ), ir_dec_exact(V, D).
ir_dec_fold_(X, D) :- ir_long_double_type(X), catch(ir_fp_value(X, V0), _, fail), ( V0 = bv(_, _, _) ; float(V0) ), !, ir_dec_exact(V0, D).
ir_dec_fold_(X, d(S, Ds, 0, no)) :- catch(ccl_const_eval(X, N), _, fail), ( integer(N) ; N = big(_) ), !,
    ( ccl_w_cmp(N, 0, <) -> S = 1, ccl_w_neg(N, M) ; S = 0, M = N ), ( integer(M) -> number_codes(M, Cs) ; M = big(A), atom_codes(A, Cs) ), ir_dec_strip(Cs, Ds).
%% AN INFINITY, A NaN AND A DIVISION BY ZERO (0.137; IEEE 754-2008 7.2, 7.3), as gcc folds them: a NaN is the answer of
%% a NaN, of inf - inf, inf x 0, 0 / 0 and inf / inf, positive; an infinity of inf with a finite value and of a nonzero value
%% divided by zero, its sign the operands' (the exclusive or for x and /); a finite value divided by an infinity is a zero of
%% that sign at the least exponent
ir_dec_op(_, _, d(_, _, _, I1), d(_, _, _, I2), d(0, [], 0, nan)) :- ( I1 == nan ; I2 == nan ), !.
ir_dec_op(Op, K, A, B, D) :- A = d(Sa, Da, _, Ia), B = d(Sb, Db, _, Ib), ( Ia == yes ; Ib == yes ; Op == '/', Db == [] ), !, ir_dec_special(Op, K, Sa, Da, Ia, Sb, Db, Ib, D).
ir_dec_op('+', _, A, B, D) :- !, ir_dec_add(A, B, D).
ir_dec_op('-', _, A, d(Sb, Db, Eb, I), D) :- !, Sb1 is 1 - Sb, ir_dec_add(A, d(Sb1, Db, Eb, I), D).
ir_dec_op('*', _, d(Sa, Da, Ea, _), d(Sb, Db, Eb, _), d(S, Ds, E, no)) :- !,
    ir_dec_digits_value(Da, Ca), ir_dec_digits_value(Db, Cb), ccl_w_mul(Ca, Cb, C), E is Ea + Eb, S is Sa xor Sb, ir_dec_value_digits(C, Ds).
ir_dec_op('/', K, d(Sa, Da, Ea, _), d(Sb, Db, Eb, _), d(S, Ds, E, no)) :- Db \== [], !, S is Sa xor Sb, Pref is Ea - Eb,
    (   Da == [] -> Ds = [], E = Pref
    ;   ir_dec_params(K, P, _, _, _, _, _), ir_dec_digits_value(Da, Ca), ir_dec_digits_value(Db, Cb), length(Da, NA), length(Db, NB),
        K0 is P + NB - NA + 1, ( K0 > 0 -> Kx = K0 ; Kx = 0 ), ir_dec_scale(Ca, Kx, N), ccl_w_div(N, Cb, Q), ccl_w_mod(N, Cb, R), E0 is Pref - Kx,
        (   R == 0 -> ir_dec_value_digits(Q, Qd), ir_dec_reduce(Qd, E0, Pref, Ds, E)
        ;   ccl_w_mul(Q, 10, Q10), ccl_w_add(Q10, 1, Qs), ir_dec_value_digits(Qs, Ds), E is E0 - 1 ) ).
ir_dec_special('-', K, Sa, Da, Ia, Sb, Db, Ib, D) :- !, Sb1 is 1 - Sb, ir_dec_special('+', K, Sa, Da, Ia, Sb1, Db, Ib, D).
ir_dec_special('+', _, Sa, _, Ia, Sb, _, Ib, D) :- !,
    (   Ia == yes, Ib == yes -> ( Sa =:= Sb -> D = d(Sa, [], 0, yes) ; D = d(0, [], 0, nan) )
    ;   Ia == yes -> D = d(Sa, [], 0, yes)
    ;   D = d(Sb, [], 0, yes) ).
ir_dec_special('*', _, Sa, Da, Ia, Sb, Db, Ib, D) :- !, S is Sa xor Sb,
    ( ( Ia == yes, Ib \== yes, Db == [] ; Ib == yes, Ia \== yes, Da == [] ) -> D = d(0, [], 0, nan) ; D = d(S, [], 0, yes) ).
ir_dec_special('/', K, Sa, Da, Ia, Sb, Db, Ib, D) :- S is Sa xor Sb,
    (   Ia == yes, Ib == yes -> D = d(0, [], 0, nan)
    ;   Ia == yes -> D = d(S, [], 0, yes)
    ;   Ib == yes -> ir_dec_params(K, _, _, Emin, _, _, _), D = d(S, [], Emin, no)
    ;   Da == [] -> D = d(0, [], 0, nan)                                                   % 0 / 0
    ;   D = d(S, [], 0, yes) ).                                                            % x / 0
ir_dec_add(d(Sa, Da, Ea, _), d(Sb, Db, Eb, _), d(S, Ds, E, no)) :-
    E is min(Ea, Eb), ir_dec_digits_value(Da, Ca0), ir_dec_digits_value(Db, Cb0), SA is Ea - E, SB is Eb - E, ir_dec_scale(Ca0, SA, Ca), ir_dec_scale(Cb0, SB, Cb),
    ( Sa =:= 1 -> ccl_w_neg(Ca, A1) ; A1 = Ca ), ( Sb =:= 1 -> ccl_w_neg(Cb, B1) ; B1 = Cb ), ccl_w_add(A1, B1, Sum),
    (   ccl_w_cmp(Sum, 0, <) -> S = 1, ccl_w_neg(Sum, M)
    ;   ccl_w_cmp(Sum, 0, =) -> ( Sa =:= 1, Sb =:= 1 -> S = 1 ; S = 0 ), M = 0
    ;   S = 0, M = Sum ),
    ir_dec_value_digits(M, Ds).
ir_binary_fp_type(X, F) :- catch(ccl_type_of(X, T), _, fail), ccl_resolve_type(T, base(_, S)), \+ memberchk('_Complex', S),
    ( memberchk(float, S) -> F = float ; memberchk('_Float16', S) -> F = half ; memberchk(double, S), \+ memberchk(long, S) -> F = double ), !.
ir_long_double_type(X) :- catch(ccl_type_of(X, T), _, fail), ccl_resolve_type(T, base(_, S)), \+ memberchk('_Complex', S), memberchk(long, S), memberchk(double, S), !.
ir_dec_exact(bv(S, M, BE), d(S, Ds, E, no)) :- !, ( M == 0 -> Ds = [], E = -1 ; ir_dec_binary_digits(M, BE, Ds, E) ).   % a long double's T x 2^Lsb (0.154)
ir_dec_exact(V, d(S, [], 0, yes)) :- ccl_float_infinite(V), !, ( V < 0 -> S = 1 ; S = 0 ).
ir_dec_exact(V, d(S, Ds, E, no)) :- ( V < 0 -> S = 1 ; S = 0 ), X is abs(V),
    ( X =:= 0 -> Ds = [], E = -1 ; ccl_float_parts(X, N, BE), ir_dec_binary_digits(N, BE, Ds, E) ).   % gcc's "0.0" for a zero
%% GCC'S TEXT OF N x 2^BE (real_to_decimal): its digits to 57, then 34, as below. Only its top 60 to 62 digits are made, on
%% limbs, and a sticky digit `1' after them stands for any rest, so the 57 round as the whole expansion would (0.154: an
%% x87's LDBL_MIN has 11,500 digits, spelled in 7 s)
ir_dec_binary_digits(N, BE, Ds, E) :- ccl_wide(N, w(_, M)), ir_mag_bitlen(M, BN), J is floor((BN + BE) * 0.30102999566398120) - 61,
    (   J >= 0 -> ir_mag_pow5(J, P5), X is BE - J,                                  % N x 2^BE / 10^J
        ( X >= 0 -> ccl_mag_shl(M, X, Num), Den = P5 ; Y is -X, Num = M, ccl_mag_shl(P5, Y, Den) ),
        ccl_mag_divmod(Num, Den, Q, Rm), ccl_mag_norm(Rm, Rn), ( Rn == [] -> St = 0 ; St = 1 )
    ;   K is -J, ir_mag_pow5(K, P5), ccl_mag_mul(M, P5, Num0), X is BE + K,          % N x 2^BE x 10^K
        ( X >= 0 -> ccl_mag_shl(Num0, X, Q), St = 0 ; Y is -X, ccl_mag_shr(Num0, Y, Q, Rem), ( Rem == nonzero -> St = 1 ; St = 0 ) ) ),
    ccl_narrow(w(1, Q), QV), ir_dec_value_digits(QV, Ds0), ( St =:= 1 -> append(Ds0, [0'1], Ds1), E1 is J - 1 ; Ds1 = Ds0, E1 = J ),
    ir_dec_round_to(Ds1, E1, 57, Ds2, E2), ir_dec_crop(Ds2, E2, Ds3, E3), ir_dec_round_to(Ds3, E3, 34, Ds, E).
%% gcc's text of the value (real_to_decimal): its digits to 57, the trailing zeros cropped down to two digits, `d.d'
ir_dec_crop([D], E, [D, 0'0], E1) :- !, E1 is E - 1.
ir_dec_crop(Ds, E, R, ER) :- Ds = [_, _, _|_], append(D1, [0'0], Ds), !, E1 is E + 1, ir_dec_crop(D1, E1, R, ER).
ir_dec_crop(Ds, E, Ds, E).
%% A DECIMAL CONSTANT AS A BINARY FLOATING VALUE (0.132; C23 6.3.1.5), the nearest, ties to even, in a format of MB
%% significant bits and the exponents EMin to EMax: the exact quotient C x 10^E taken to MB + 2 bits and more, the rest
%% a sticky part, rounded on the format's grid -- the normal one, or 2^(EMin - MB + 1) below the normal range. The answer is
%% the sign, the integer T and its scale, T x 2^Lsb; an infinity or a value past the range is not folded.
ir_dec_binary(D, V) :- ir_dec_binary_bits(D, 53, -1022, 1023, S, T, Lsb), T \== inf, V0 is float(T) * 2.0 ** Lsb, ( S =:= 1 -> V is -V0 ; V = V0 ).
ir_dec_binary_bits(d(S, _, _, yes), _, _, _, S, inf, 0) :- !.
ir_dec_binary_bits(d(_, _, _, nan), _, _, _, _, _, _) :- !, fail.                  % a NaN has no value (ir_dec_binary_text spells it, 0.137)
ir_dec_binary_bits(d(S, [], _, _), _, EMin, _, S, 0, EMin) :- !.
ir_dec_binary_bits(d(S, Ds, E, _), _, _, EMax, S, inf, 0) :- length(Ds, N), (N + E - 1) * 3.3219280948873622 > EMax + 4, !.   % FAR PAST THE RANGE, told by the exponent alone (0.132): `9.99e6144dl' as a long double is an infinity, no 20,000-bit product
ir_dec_binary_bits(d(S, Ds, E, _), MB, EMin, _, S, 0, Lsb) :- length(Ds, N), (N + E) * 3.3219280948873622 < EMin - MB - 4, !, Lsb is EMin - MB + 1.   % ... and far below the least subnormal: a zero
ir_dec_binary_bits(d(S, Ds, E, _), MB, EMin, EMax, S, T, Lsb) :- ccl_limbs_of_dec(Ds, [], C0), ccl_mag_norm(C0, C),
    (   E >= 0 -> ir_mag_pow5(E, P), ccl_mag_mul(C, P, M), Sh is -E, ir_mag_round(M, Sh, 0, MB, EMin, EMax, T, Lsb)   % C x 5^E x 2^E
    ;   K is -E, ir_mag_pow5(K, Den), ir_mag_bitlen(C, BN), ir_mag_bitlen(Den, BD), Sh0 is MB + 3 + BD - BN, ( Sh0 > 0 -> Sh1 = Sh0 ; Sh1 = 0 ),
        ccl_mag_shl(C, Sh1, Num), ccl_mag_divmod(Num, Den, Q, Rm), ccl_mag_norm(Rm, Rn), ( Rn == [] -> R = 0 ; R = 1 ), Sh is Sh1 + K,
        ir_mag_round(Q, Sh, R, MB, EMin, EMax, T, Lsb) ).                                                               % C / 5^K x 2^-K
%% Q x 2^-Sh, Q > 0, a non-zero R below it counting as more than nothing, ROUNDED TO NEAREST, TIES TO EVEN, on the grid of a
%% format of MB significant bits and the exponents EMin to EMax -- the normal grid, or 2^(EMin - MB + 1) below the normal
%% range: T x 2^Lsb, T of at most MB bits (past 2^60 for an x87 or a quad: big(_)), or `inf' past the range, as gcc and
%% clang have it. One rounding for a decimal constant (0.132) and a long double's literal and arithmetic (0.154), made on
%% the magnitude's limbs (ir_mag_round/8): through ccl_w_*/3, which spell each result past 2^60 as its decimal digits,
%% `LDBL_MAX' took 3.4 s, its 16,000 bits spelled and read again at every step
ir_bin_round(Q, Sh, R, MB, EMin, EMax, T, Lsb) :- ccl_wide(Q, w(_, M)), ir_mag_round(M, Sh, R, MB, EMin, EMax, T, Lsb).
ir_mag_round(M, Sh, R, MB, EMin, EMax, T, Lsb) :- ir_mag_bitlen(M, BQ), E2 is BQ - 1 - Sh,
    (   E2 > EMax -> T = inf, Lsb = 0                                       % past the format's range: its infinity
    ;   E2 < EMin - MB -> T = 0, Lsb is EMin - MB + 1                       % below half the least subnormal: a zero, no shift of thousands of bits
    ;   ( E2 >= EMin -> Lsb0 is E2 - MB + 1 ; Lsb0 is EMin - MB + 1 ), Drop is Lsb0 + Sh,
        (   Drop =< 0 -> N is -Drop, ccl_mag_shl(M, N, T0)                  % no bit dropped
        ;   D1 is Drop - 1, ccl_mag_shr(M, D1, H, Rem), ccl_mag_shr(H, 1, T00, _), ir_mag_low_bit(H, Half),   % the half bit, and the rest below it
            ( Half =:= 1, ( Rem == nonzero ; R \== 0 ; ir_mag_low_bit(T00, 1) ) -> ccl_mag_add(T00, [1], T0) ; T0 = T00 ) ),
        ir_mag_bitlen(T0, BT),
        ( BT > MB -> ccl_mag_shr(T0, 1, T1, _), Lsb1 is Lsb0 + 1 ; T1 = T0, Lsb1 = Lsb0 ),     % 1.11..1 rounded up to 10.00..0
        ir_mag_bitlen(T1, BT1), ccl_narrow(w(1, T1), T2),
        ( T2 \== 0, BT1 + Lsb1 > EMax + 1 -> T = inf, Lsb = 0 ; T = T2, Lsb = Lsb1 ) ).
ir_mag_bitlen([], 0) :- !.
ir_mag_bitlen(M, N) :- length(M, NL), last(M, Top), ir_msb(Top, 0, B), N is (NL - 1) * 30 + B.
ir_mag_low_bit([], 0) :- !.
ir_mag_low_bit([L|_], B) :- B is L /\ 1.
ir_mag_pow5(0, [1]) :- !.
ir_mag_pow5(K, P) :- K mod 2 =:= 0, !, H is K // 2, ir_mag_pow5(H, Q), ccl_mag_mul(Q, Q, P).
ir_mag_pow5(K, P) :- K1 is K - 1, ir_mag_pow5(K1, Q), ccl_mag_mul_small(Q, 5, 0, P).
%% the text of a binary global from a decimal constant: a double's, a float's or a half's value, an x87 or a quad by its bits
ir_dec_binary_text(d(S, _, _, nan), LL, Text) :- !, ir_fp_nan_text(LL, S, Text).   % a decimal NaN as a binary global: the format's quiet NaN, its sign kept (0.137)
ir_dec_binary_text(D, LL, Text) :- ir_fp_inf_bits(LL, MB, EMin, EMax, PosT, NegT), ir_dec_binary_bits(D, MB, EMin, EMax, S, T, Lsb), !,   % the bits once (0.132: 1e-4940dl was 2.5 s a conversion)
    (   T == inf -> ( S =:= 1 -> Text = NegT ; Text = PosT )
    ;   ir_dec_binary_bits_text(LL, S, T, Lsb, Text) ).
ir_dec_binary_bits_text(x86_fp80, S, T, Lsb, Text) :- !,
    ccl_w_shl(1, 63, Top), ( ccl_w_cmp(T, Top, O), O \== (<) -> BE is Lsb + 63 + 16383 ; BE = 0 ), SE is S * 32768 + BE,     % the integer bit set: a normal x87; else a denormal, exponent 0
    ir_hexn(SE, 4, HE), ir_w_hex(T, 16, HM), atomic_list_concat(['0xK', HE, HM], Text).
ir_dec_binary_bits_text(fp128, S, T, Lsb, Text) :- !, ccl_w_shl(1, 112, Imp),
    ( ccl_w_cmp(T, Imp, O), O \== (<) -> BE is Lsb + 112 + 16383, ccl_w_sub(T, Imp, F) ; BE = 0, F = T ),
    ccl_w_shr(F, 64, FH0), ccl_w_shl(FH0, 64, FHB), ccl_w_sub(F, FHB, FL), SE is S * 32768 + BE, ccl_w_shl(SE, 48, SEH), ccl_w_add(SEH, FH0, H),
    ir_w_hex(H, 16, HH), ir_w_hex(FL, 16, HL), atomic_list_concat(['0xL', HL, HH], Text).
ir_dec_binary_bits_text(LL, S, T, Lsb, Text) :- V0 is float(T) * 2.0 ** Lsb, ( S =:= 1 -> V is -V0 ; V = V0 ), ir_fp_const(V, LL, Text).
%% a decimal constant that folds to an infinity or a NaN, under casts to a floating type and negations (0.137)
ir_dec_special_value(neg(X), S, I) :- !, ir_dec_special_value(X, S0, I), S is 1 - S0.
ir_dec_special_value(pos(X), S, I) :- !, ir_dec_special_value(X, S, I).
ir_dec_special_value(paren(X), S, I) :- !, ir_dec_special_value(X, S, I).
ir_dec_special_value(cast(T, X), S, I) :- ( ir_fp_global(T, _) ; ccl_decimal_kind(T, _) ), !, ir_dec_special_value(X, S, I).
ir_dec_special_value(X, S, I) :- catch(ccl_type_of(X, T), _, fail), ccl_decimal_kind(T, K), ir_dec_fold(X, K, d(S, _, _, I)), ( I == yes ; I == nan ), !.
ir_fp_nan_text(double, 0, '0x7FF8000000000000').  ir_fp_nan_text(double, 1, '0xFFF8000000000000').
ir_fp_nan_text(float, 0, '0x7FF8000000000000').   ir_fp_nan_text(float, 1, '0xFFF8000000000000').
ir_fp_nan_text(half, 0, '0x7FF8000000000000').    ir_fp_nan_text(half, 1, '0xFFF8000000000000').
ir_fp_nan_text(x86_fp80, 0, '0xK7FFFC000000000000000').  ir_fp_nan_text(x86_fp80, 1, '0xKFFFFC000000000000000').
ir_fp_nan_text(fp128, 0, '0xL00000000000000007FFF800000000000').  ir_fp_nan_text(fp128, 1, '0xL0000000000000000FFFF800000000000').
%% a SIGNALING NaN (C23's FLT_SNAN; 0.194): the quiet bit clear and the bit below it set, as clang's __builtin_nans("")
%% spells it; a float's and a half's in the double hex LLVM takes for them
ir_fp_snan_text(double, 0, '0x7FF4000000000000').  ir_fp_snan_text(double, 1, '0xFFF4000000000000').
ir_fp_snan_text(float, 0, '0x7FF4000000000000').   ir_fp_snan_text(float, 1, '0xFFF4000000000000').
ir_fp_snan_text(half, 0, '0x7FF4000000000000').    ir_fp_snan_text(half, 1, '0xFFF4000000000000').
ir_fp_snan_text(x86_fp80, 0, '0xK7FFFA000000000000000').  ir_fp_snan_text(x86_fp80, 1, '0xKFFFFA000000000000000').
ir_fp_snan_text(fp128, 0, '0xL00000000000000007FFF400000000000').  ir_fp_snan_text(fp128, 1, '0xL0000000000000000FFFF400000000000').
ir_fp_inf_bits(double, 53, -1022, 1023, '0x7FF0000000000000', '0xFFF0000000000000').
ir_fp_inf_bits(float, 24, -126, 127, '0x7FF0000000000000', '0xFFF0000000000000').
ir_fp_inf_bits(half, 11, -14, 15, '0x7FF0000000000000', '0xFFF0000000000000').
ir_fp_inf_bits(x86_fp80, 64, -16382, 16383, '0xK7FFF8000000000000000', '0xKFFFF8000000000000000').
ir_fp_inf_bits(fp128, 113, -16382, 16383, '0xL00000000000000007FFF000000000000', '0xL0000000000000000FFFF000000000000').
ir_fp_target_ll(double, 53, -1022, 1023).
ir_fp_target_ll(float, 24, -126, 127).
ir_fp_target_ll(half, 11, -14, 15).
ir_w_hex(X, K, A) :- ( integer(X) -> ir_hexn(X, K, A) ; ccl_w_shr(X, 32, H), ccl_w_shl(H, 32, HB), ccl_w_sub(X, HB, L), K1 is K - 8, ir_w_hex(H, K1, AH), ir_hexn(L, 8, AL), atom_concat(AH, AL, A) ).
ir_w_bitlen(X, N) :- ccl_wide(X, w(_, M)), ir_mag_bitlen(M, N).   % from the limbs (0.132), never a list of every bit
ir_msb(0, B, B) :- !.
ir_msb(X, B0, B) :- X1 is X >> 1, B1 is B0 + 1, ir_msb(X1, B1, B).
ir_dec_scale(C, 0, C) :- !.
ir_dec_scale(C, N, R) :- ccl_w_mul(C, 10, C1), N1 is N - 1, ir_dec_scale(C1, N1, R).
ir_dec_value_digits(M, Ds) :- ( integer(M) -> number_codes(M, Cs) ; M = big(A), atom_codes(A, Cs) ), ir_dec_strip(Cs, Ds).
%% an exact quotient's trailing zeros dropped while its exponent is below the preferred one
ir_dec_reduce(Ds, E, Pref, Ds, E) :- E >= Pref, !.
ir_dec_reduce(Ds, E, Pref, R, ER) :- append(D1, [0'0], Ds), D1 \== [], !, E1 is E + 1, ir_dec_reduce(D1, E1, Pref, R, ER).
ir_dec_reduce(Ds, E, _, Ds, E).
%% the conversions: decimal to decimal, to and from an integer (the width's own routine: si for 32 bits and below, di for 64), to
%% and from a standard floating type (sf, df, xf; a _Float16 through a float), to a bool by the test
ir_dec_convert(V, From, FL, To, TL, V1) :- ir_is_bool(To), \+ ir_is_bool(From), !, ir_to_bool(V, From, FL, V1).
ir_dec_convert(V, From, FL, To, TL, V1) :- ccl_decimal_kind(From, KF), ccl_decimal_kind(To, KT), !,
    (   KF =:= KT -> V1 = V
    ;   ir_dec_sfx(KF, SF), ir_dec_sfx(KT, ST), ( KT > KF -> W = extend ; W = trunc ), atomic_list_concat(['__ccl_bid_', W, SF, ST, '2'], F), ir_dec_call(F, TL, [FL], [V], V1) ).
ir_dec_convert(V, From, FL, To, TL, V1) :- ccl_decimal_kind(To, KT), !, ir_dec_sfx(KT, ST),
    (   ir_fp_ll(FL) -> ( FL == half -> ir_op1(fpext, half, V, float, V0), FL0 = float ; V0 = V, FL0 = FL ), ir_dec_fpname(FL0, FS),
        ir_dec_fp_width(FL0, FW), ( DW = KT, FW > DW -> W = trunc ; W = extend ), atomic_list_concat(['__ccl_bid_', W, FS, ST], F), ir_dec_call(F, TL, [FL0], [V0], V1)
    ;   ir_is_int(From), ir_bits(FL, B) ->
        (   B > 128 -> ir_bitint_buf(B, Buf), ir_ins(['store ', FL, ' ', V, ', ptr ', Buf]), ( ir_signed(From) -> Prec is -B ; Prec = B ),   % a _BitInt past 128 bits: its limbs and its width (0.160)
            atomic_list_concat(['__ccl_bid_floatbitint', ST], F), ir_dec_call(F, TL, [ptr, i32], [Buf, Prec], V1)
        ;   B > 64 -> ( ir_signed(From) -> U = '', X = sext ; U = uns, X = zext ),   % a 128-bit integer: the helpers of module/bidrt.c (0.137)
            ( FL == i128 -> V0 = V ; ir_op1(X, FL, V, i128, V0) ),
            atomic_list_concat(['__ccl_bid_float', U, ti, ST], F), ir_dec_call(F, TL, [i128], [V0], V1)
        ;   ( ir_signed(From) -> U = '' ; U = uns ), ( B =< 32 -> IW = si, IL = i32 ; IW = di, IL = i64 ),
            ( FL == IL -> V0 = V ; ( ir_signed(From) -> X = sext ; X = zext ), ir_op1(X, FL, V, IL, V0) ),
            atomic_list_concat(['__ccl_bid_float', U, IW, ST], F), ir_dec_call(F, TL, [IL], [V0], V1) )
    ;   ir_fail(decimal_conversion(From, To)) ).
ir_dec_convert(V, From, FL, To, TL, V1) :- ccl_decimal_kind(From, KF), ir_dec_sfx(KF, SF),
    (   ir_fp_ll(TL) -> ( TL == half -> TL0 = float ; TL0 = TL ), ir_dec_fpname(TL0, TS),
        ir_dec_fp_width(TL0, TW), ( DW = KF, DW >= TW -> W = trunc ; W = extend ), atomic_list_concat(['__ccl_bid_', W, SF, TS], F), ir_dec_call(F, TL0, [FL], [V], V0),
        ( TL == half -> ir_op1(fptrunc, float, V0, half, V1) ; V1 = V0 )
    ;   ir_is_int(To), ir_bits(TL, B) ->
        (   B > 128 -> ir_bitint_buf(B, Buf), ( ir_signed(To) -> Prec is -B ; Prec = B ), atomic_list_concat(['__ccl_bid_fix', SF, bitint], F),   % into a _BitInt's limbs (0.160)
            ir_dec_rt(F), ir_ins(['call void @', F, '(ptr ', Buf, ', i32 ', Prec, ', ', FL, ' ', V, ')']), ir_fresh(V1), ir_ins([V1, ' = load ', TL, ', ptr ', Buf])
        ;   B > 64 -> ( ir_signed(To) -> U = '' ; U = uns ),   % a 128-bit integer: the helpers of module/bidrt.c (0.137)
            atomic_list_concat(['__ccl_bid_fix', U, SF, ti], F), ir_dec_call(F, i128, [FL], [V], V0),
            ( TL == i128 -> V1 = V0 ; ir_op1(trunc, i128, V0, TL, V1) )
        ;   ( ir_signed(To) -> U = '' ; U = uns ), ( B =< 32 -> IW = si, IL = i32 ; IW = di, IL = i64 ),
            atomic_list_concat(['__ccl_bid_fix', U, SF, IW], F), ir_dec_call(F, IL, [FL], [V], V0),
            ( TL == IL -> V1 = V0 ; ir_op1(trunc, IL, V0, TL, V1) ) )
    ;   ir_fail(decimal_conversion(From, To)) ).
%% THE 128-BIT CONVERSIONS (0.137): libgcc has no __bid_floattidd nor __bid_fixddti, and gcc's own link fails on them; they were
%% the first routines of module/bidrt.c, every one of which is the compiler's since 0.243 (ir_dec_rt/1)
%% a _BitInt past 128 bits in memory for the helpers (0.160): its 64-bit limbs, the least first, in a slot of its own
ir_bitint_buf(B, Buf) :- K is (B + 63) // 64, atomic_list_concat(['[', K, ' x i64]'], BL), ir_fresh(Buf), ir_alloca_aligned(Buf, BL, 16).
ir_bidrt_ready :- once(nb_current('$ccl_bidrt', yes)), !.
ir_bidrt_ready :- ccl_library_dirs(Ds), member(D, Ds), atomic_list_concat([D, '/ccl_bidrt.pl'], P), exists_file(P), !, ensure_loaded(P), nb_setval('$ccl_bidrt', yes).
ir_bidrt_ready :- ir_fail(decimal_runtime_missing).
ir_dec_fpname(float, sf).  ir_dec_fpname(double, df).  ir_dec_fpname(x86_fp80, xf).  ir_dec_fpname(fp128, tf).
%% libgcc names a conversion `extend' or `trunc' by the formats' widths (the kind is the decimal's): a 32-bit decimal to a double
%% extends, a 64-bit one truncates, and between formats of one width a decimal truncates to binary and a binary extends to decimal
ir_dec_fp_width(float, 32).  ir_dec_fp_width(double, 64).  ir_dec_fp_width(x86_fp80, 80).  ir_dec_fp_width(fp128, 128).
%% `new T' is the global allocation function's block (0.202; malloc's before): `_Znwm(sizeof(T))'; `new T(v)' for a scalar T stores
%% v into it. The desugaring makes every new-expression an `alloc' (below); these serve a form that reaches the lowering as it is.
ir_new(T, [], alloc(garbage, T, call(id('_Znwm'), [sizeof_type(T)]))) :- !.
ir_new(T, [A], stmt_expr(block([declaration(0, none, T, [var(P, ptr([], T), alloc(garbage, T, call(id('_Znwm'), [sizeof_type(T)])))]), expr(0, assign('=', deref(id(P)), A)), expr(0, id(P))]))) :-
    ccl_resolve_type(T, T1), \+ T1 = base(_, [struct(_, _)]), \+ T1 = base(_, [class(_, _, _, _)]), !, ccl_gensym('$new', P).
ir_new(T, _, _) :- ir_fail(new_with_constructor(T)).
%% a value as a condition (i1)
ir_cond(E, C) :- \+ nb_current('$ir_xroot', in), !, ir_ca_root(ir_cond_x(E, C)).   % a condition is a full expression (1.6.112)
ir_cond(E, C) :- ir_cond_x(E, C).
ir_cond_x(E, C) :- nb_current('$ir_xcols', on), !, ir_xenter(E, S), ( ir_cond_(E, C) -> ir_xleave(S) ; ir_xleave(S), fail ).   % -g: as ir_expr/4 (0.242)
ir_cond_x(E, C) :- ir_ptr_bool_warn(E), fail.
ir_cond_x(E, C) :- ir_cond_(E, C).
ir_cond_(E, C) :- ir_cmp_op(E, _), !, ir_expr_i1(E, C).
ir_cond_(E, C) :-
    ir_expr(E, V, T, LL),
    ( ir_void_operand(T, LL) -> ir_void_scalar(statement)   % a void value that no form's own check saw (1.6.14): C++'s `&&' and `||', a conditional's place or object
    ; ccl_decimal_kind(T, K) -> ir_dec_nonzero(K, LL, V, C)   % a decimal (0.129)
    ; LL == '{ ptr, i64 }' -> ir_fresh(C), ir_memfn_nonnull(V, C)   % `if (pm)' of a pointer to member function
    ; ir_data_memptr(T) -> ir_fresh(C), ir_ins([C, ' = icmp ne i64 ', V, ', -1'])   % `if (pm)' of a pointer to a data member: null is -1 (0.161)
    ; ir_fp_ll(LL) -> ir_fresh(C), ir_zero(LL, Z0), ir_ins([C, ' = fcmp une ', LL, ' ', V, ', ', Z0])
    ; LL == ptr -> ir_fresh(C), ir_ins([C, ' = icmp ne ptr ', V, ', null'])
    ; ir_fresh(C), ir_ins([C, ' = icmp ne ', LL, ' ', V, ', 0']) ).
ir_cmp_op(bin(Op, _, _), Op) :- memberchk(Op, ['<', '>', '<=', '>=', '==', '!=']).
%% A RECORD WHERE C TAKES A SCALAR (1.6.1, the forms beside the operands' finding; C17 6.5.3.3/1, 6.5.13/2, 6.5.14/2,
%% 6.5.15/2, 6.8.4.1/1, 6.8.5/2, 6.5.2.4/1): a struct or a union as the operand of `!', `&&' or `||', as the condition of
%% `?:', `if', `while', `do' or `for', or as the object of `++' or `--' is refused in clang's words -- `invalid argument
%% type 'struct P' to unary expression', `invalid operands to binary expression ('struct P' and 'int')', `used type
%% 'struct P' where arithmetic or pointer type is required', `statement requires expression of scalar type ('struct P'
%% invalid)', `cannot increment value of type 'struct P''. Through 1.6.0 each was lowered as `icmp ne %struct.P ..., 0' or
%% `add nsw %struct.P ..., 1', which LLVM's parser refused in its own words, with no line. C alone: a C++ class reaches a
%% condition through its operator bool, which the desugaring calls
ir_record_expr(E, T) :- catch(ccl_type_of(E, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, R), _, fail),
    R = base(_, [S]), ( S = struct(_, _) -> true ; S = union(_, _) ), !.
%% ... AND A VOID VALUE WHERE A SCALAR IS TAKEN (1.6.14, C17 6.3.2.2/1), in both languages: C's words are a record's, with
%% 'void'; C++'s for a condition, `&&' and `||' are `value of type 'void' is not contextually convertible to 'bool'' ([conv]/4),
%% and `!' takes C's. Each was `icmp ne void none, 0', which LLVM's parser refused
ir_scalar_expr(Ctx, E) :-
    (   ir_void_expr(E) -> ir_void_scalar(Ctx)
    ;   ccl_lang(c), ir_record_expr(E, T) -> ir_rvalue_text(T, A), ir_scalar_fail(Ctx, A)
    ;   true ).
ir_scalar_fail(unary, A) :- ir_fail(unary_operand(A)).
ir_scalar_fail(cond, A) :- ir_fail(scalar_required(A)).
ir_scalar_fail(statement, A) :- ir_fail(scalar_statement(A)).
ir_void_scalar(Ctx) :- ( ccl_lang(cpp), Ctx \== unary -> ir_fail(void_condition) ; ir_scalar_fail(Ctx, void) ).
ir_scalar_pair(A, B) :-
    (   ccl_lang(c), ( ir_not_scalar(A) -> true ; ir_not_scalar(B) )
    ->  ccl_type_of(A, TA), ccl_type_of(B, TB), ir_type_text(TA, SA), ir_type_text(TB, SB), ir_fail(binary_operands(SA, SB))
    ;   true ).
ir_not_scalar(E) :- ( ir_record_expr(E, _) -> true ; ir_void_expr(E) ).
%% an i1 as a C int value
ir_bool(C, V) :- ir_fresh(V), ir_ins([V, ' = zext i1 ', C, ' to i32']).
%% ... the value of a comparison, `!', `&&' and `||': C's int, C++'s BOOL (0.127; ccl_truth_type/1 is the inference's twin)
ir_truth(C, V, T, LL) :- ( ccl_lang(cpp) -> T = base([], [bool]), LL = i8, ir_fresh(V), ir_ins([V, ' = zext i1 ', C, ' to i8']) ; ir_int(T), LL = i32, ir_bool(C, V) ).

%% ---- constants ------------------------------------------------------------------------
ir_wstring(S, EL, Ref) :-
    ir_utf8_decode(S, Us0), ir_wide_units(EL, Us0, Us), append(Us, [0], Us1), length(Us1, N), ir_wstring_elems(Us1, EL, Es), ir_join(Es, ', ', Body),
    nb_getval('$ir_strings', Ss), length(Ss, K), atomic_list_concat(['@.wstr.', K], Ref),
    atomic_list_concat([Ref, ' = private unnamed_addr constant [', N, ' x ', EL, '] [', Body, ']'], Def),
    nb_setval('$ir_strings', [Def|Ss]).
%% a `u"..."' literal is UTF-16 ([lex.string]/10; 0.112): a code point past U+FFFF is a SURROGATE PAIR, two units,
%% where it was one i16 that kept only the low bits; `wchar_t' and `char32_t' hold a code point each
ir_wide_units(i16, Us, Ws) :- !, ir_utf16(Us, Ws).
ir_wide_units(_, Us, Us).
ir_utf16([], []).
ir_utf16([U|Us], Ws) :- U > 65535, !, V is U - 65536, H is 55296 + (V >> 10), Lo is 56320 + (V /\ 1023), Ws = [H, Lo|Ws1], ir_utf16(Us, Ws1).
ir_utf16([U|Us], [U|Ws]) :- ir_utf16(Us, Ws).
ir_wstring_elems([], _, []).
ir_wstring_elems([U|Us], EL, [E|Es]) :- atomic_list_concat([EL, ' ', U], E), ir_wstring_elems(Us, EL, Es).
ir_utf8_decode([], []).
ir_utf8_decode([A|Bs], [U|Us]) :- A >= 240, Bs = [B, C, D|Bs1], !, U is (A - 240) * 262144 + (B - 128) * 4096 + (C - 128) * 64 + (D - 128), ir_utf8_decode(Bs1, Us).
ir_utf8_decode([A|Bs], [U|Us]) :- A >= 224, Bs = [B, C|Bs1], !, U is (A - 224) * 4096 + (B - 128) * 64 + (C - 128), ir_utf8_decode(Bs1, Us).
ir_utf8_decode([A|Bs], [U|Us]) :- A >= 192, Bs = [B|Bs1], !, U is (A - 192) * 64 + (B - 128), ir_utf8_decode(Bs1, Us).
ir_utf8_decode([A|Bs], [A|Us]) :- ir_utf8_decode(Bs, Us).
ir_string(S, Ref) :-
    nb_getval('$ir_strings', Ss), length(Ss, K), atomic_list_concat(['@.str.', K], Ref),
    length(S, N0), N is N0 + 1, ir_escape(S, Esc),
    atomic_list_concat([Ref, ' = private unnamed_addr constant [', N, ' x i8] c"', Esc, '\\00"'], Def),
    nb_setval('$ir_strings', [Def|Ss]).
%% A TEXT IN IR's QUOTES, A BYTE PAST PRINTABLE ASCII, A QUOTE AND A BACKSLASH AS `\XX': its codes made in one walk, then one
%% atom (0.298). Each byte was an atom of the text after it, joined in front of it -- a cost as the square of the text's
%% size, 1.9 GB and 3.2 s for one literal of 60 KB, where the read of the file took 82 MB and 0.2 s
ir_escape(Cs, A) :- ir_escape_codes(Cs, Es), atom_codes(A, Es).
ir_escape_codes([], []).
ir_escape_codes([C|Cs], Es) :-
    ( ( C < 32 ; C > 126 ; C =:= 34 ; C =:= 92 ) -> ir_hex2(C, H), atom_codes(H, Hs), Es = [92|Es0], append(Hs, Es1, Es0) ; Es = [C|Es1] ),
    ir_escape_codes(Cs, Es1).
ir_hex2(C, H) :- Hi is C // 16, Lo is C mod 16, ir_hexd(Hi, A), ir_hexd(Lo, B), atom_concat(A, B, H).
ir_hexd(D, A) :- ( D < 10 -> C is 0'0 + D ; C is 0'A + D - 10 ), atom_codes(A, [C]).
%% a double as LLVM's hex literal: sign, 11 exponent bits, 52 fraction bits
ir_fp_text(K, LL, A) :- ir_fp_const(K, LL, A).   % spelled for its LLVM type (0.108): a float rounded, an x86_fp80 in its 0xK form
ir_num_const(float(F), F) :- !.
ir_num_const(quad(A), V) :- !, ir_ld_parts(A, fp128, V).            % a __float128's bits (1.6.96)
ir_num_const(neg(quad(A)), V) :- !, ir_ld_parts(A, fp128, V0), ir_fp_neg(V0, V).
ir_num_const(ldbl(A), V) :- !, ir_ld_value(A, V).                    % a long double's bits (0.154)
ir_num_const(neg(float(F)), V) :- !, V is -F.
ir_num_const(neg(cast(T, ldbl(A))), V) :- !, ir_num_const(cast(T, ldbl(A)), V0), ir_fp_neg(V0, V).
ir_num_const(cast(_, E), V) :- !, ir_num_const(E, V).
ir_num_const(E, V) :- ccl_const_eval(E, V).   % a component's constant: a double's hex; for a float element LLVM takes the same spelling where the value is exact in a float
ir_double(F, A) :- ccl_float_infinite(F), !, ( F > 0 -> A = '0x7FF0000000000000' ; A = '0xFFF0000000000000' ).   % an infinity (0.132): a constant expression's overflow
ir_double(F, A) :-
    ( F =:= 0.0 -> ( ir_neg_zero(F) -> A = '0x8000000000000000' ; A = '0x0000000000000000' )
    ; X is abs(F), ( F < 0 -> Sg = 8 ; Sg = 0 ),
      E0 is floor(log(X) / log(2)), ccl_float_norm(X, E0, E, M),
      (   E < -1022 -> Frac is round(X * 2.0 ** 537 * 2.0 ** 537), Ex = 0    % a SUBNORMAL double (0.132): its 52 bits on the 2^-1074 grid; `double x = 1e-310;' was spelled `0x/F9...'
      ;   Frac is round((M - 1) * 4503599627370496), Ex is E + 1023 ),
      D1 is Sg + (Ex >> 8), D23 is Ex mod 256,
      ir_hexd(D1, H1), ir_hex2(D23, H23), ir_hexn(Frac, 13, HF),
      atomic_list_concat(['0x', H1, H23, HF], A) ).
%% a floating constant for its LLVM type (0.108): a double's hex for a double; for a float the double's hex of the value
%% ROUNDED TO A FLOAT's precision, since LLVM takes a float constant only where a float holds it exactly; for x86_fp80 its
%% own `0xK' form -- sign and 15 exponent bits, then the 64-bit mantissa with its explicit integer bit
%% an ARITHMETIC CONSTANT EXPRESSION's value (6.6/8), which a floating global's initializer is: floating literals, integer
%% constants, casts, the four operations and a sign -- the integer constant evaluator (ccl_const_eval) takes none of the
%% floating forms, as an array bound or a case label must not
ir_fp_value(float(F), F) :- !.
ir_fp_value(quad(A), V) :- !, ir_ld_parts(A, fp128, V).                  % a __float128 literal: its text rounded once to the quad's format (1.6.96)
ir_fp_value(ldbl(A), V) :- !, ir_ld_value(A, V).                          % a long double literal: its text rounded once to the long double's format (0.154)
ir_fp_value(call(id(B), As), V) :- ir_fp_builtin_value(B, As, V), !.   % `INFINITY', `HUGE_VAL', `NAN' in a global's initializer (0.143)
ir_fp_value(E, V) :- catch(ccl_type_of(E, T), _, fail), ccl_decimal_kind(T, K), !, ir_dec_fold(E, K, D), ir_dec_binary(D, V).   % a decimal constant, rounded to the nearest double (0.132)
ir_fp_value(E, V) :- E \= float(_), catch(ccl_type_of(E, T), _, fail), ccl_is_integer(T), catch(ccl_const_eval(E, V0), _, fail), ( integer(V0) ; V0 = big(_) ), !, V = V0.   % AN INTEGER-TYPED OPERAND IS THE INTEGER IT IS, exactly (0.154): its operations the integer evaluator's in its type, then converted once where it is used; `double g = 0x0FFFFFFFFFFFFFFFLL + 0x0FFFFFFFFFFFFFFFLL;' was -2.0 (the sum wrapped at cocolog's 61 bits), and `((__int128) 1 << 64) + 2048 + 1' rounded twice
ir_fp_value(cast(T, E), V) :- ir_fp_global(T, LL), memberchk(LL, [float, half]), catch(ccl_type_of(E, ET), _, fail), ccl_decimal_kind(ET, K), !,
    ir_dec_fold(E, K, D), ir_fp_target_ll(LL, MB, EMin, EMax), ir_dec_binary_bits(D, MB, EMin, EMax, S, T1, Lsb), T1 \== inf, V0 is float(T1) * 2.0 ** Lsb, ( S =:= 1 -> V is -V0 ; V = V0 ).   % to a float once, never through a double
ir_fp_value(cast(T, E), V) :- !, ir_fp_value(E, V0), ir_fp_cast(T, V0, V).
ir_fp_value(ccast(_, T, E), V) :- !, ir_fp_value(E, V0), ir_fp_cast(T, V0, V).
ir_fp_value(neg(E), V) :- !, ir_fp_value(E, V0), ir_fp_neg(V0, V).
ir_fp_value(pos(E), V) :- !, ir_fp_value(E, V).
ir_fp_value(paren(E), V) :- !, ir_fp_value(E, V).
ir_fp_value(id(N), V) :- atom(N), nb_current('$ccl_consts', L), memberchk(N-fconst(E), L), !, ir_fp_value(E, V0),   % A CONST FLOATING OBJECT'S NAME (1.6.91): its initializer's value, rounded to its type
    ( catch(ccl_declared(N, T), _, fail), ir_fp_global(T, _) -> ir_fp_cast(T, V0, V) ; V = V0 ).
ir_fp_value(bin(Op, A, B), V) :- memberchk(Op, ['+', '-', '*', '/']), !, ir_fp_value(A, VA), ir_fp_value(B, VB), ir_fp_op(Op, VA, VB, V0),
    ( ir_binary_fp_type(bin(Op, A, B), F), F \== double -> ir_fp_to(F, V0, V) ; V = V0 ).   % a float's operation rounds to a float, its overflow the infinity (0.132)
ir_fp_value(E, V) :- ccl_const_eval(E, V0), ( number(V0) -> V = V0 ; V0 = big(_), ccl_w_float(V0, V) ).   % an integer past 2^60, a double rounded to nearest (0.129): `double d = (double) ((__int128) 1 << 100)'
%% A CAST TO AN INTEGER TYPE inside a floating initializer truncates and wraps (0.129): `(double) (int) 2.5' was 2.5, the cast
%% passed over; a value past 2^60 stays the integer it is (big(_)), converted where it is used (0.154). A CAST TO A DOUBLE
%% OR A LONG DOUBLE makes the value of that type (0.154): `double g = (double) 1 / 3;' kept the integer, and the division
%% was an integer one, 0; a long double's is its exact form (bv/3)
ir_fp_cast(T, snan(S), V) :- !, ir_fp_cast(T, nan(S), V).   % a signaling NaN converted is quiet (0.194: gcc's answer; clang keeps its payload)
ir_fp_cast(T, nan(S), V) :- !, ( ccl_resolve_type(T, RT), ccl_cast_shape(RT, _, Signed) -> ( Signed == bool -> V = 1 ; V = 0 ) ; V = nan(S) ).   % a NaN stays itself in a floating type, and is 0 in an integer type, as clang's fold and gcc's make it (1.6.24: no value, `global_init'), a _Bool's 1
ir_fp_cast(T, V0, V) :- ccl_resolve_type(T, RT), ccl_cast_shape(RT, _, _), !, ir_fp_int(T, V0, V).
ir_fp_cast(T, V0, V) :- ir_fp_global(T, LL), ( ir_fp_wide_ll(LL) ; LL == double ; V0 = bv(_, _, _) ; integer(V0) ; V0 = big(_) ), !, ir_fp_exact(V0, X), ir_fp_round_to(LL, X, V).   % an integer to a float or a half once, never through a double (0.154)
ir_fp_cast(T, V0, V) :- ir_fp_narrow(T, V0, V).
%% A CAST TO `float' OR `_Float16' ROUNDS to that type's precision (0.132): `double d = (float) 0.1;' was 0.1, clang has
%% 0.100000001490116; a value past the type's range is left to the spelling, which makes it the infinity
ir_fp_narrow(T, V0, V) :- ccl_resolve_type(T, base(_, S)), \+ memberchk('_Complex', S), ir_fp_float(V0, F),
    (   memberchk(float, S), abs(F) < 3.4028235677973366e38 -> ir_float_round(F, V)
    ;   memberchk('_Float16', S), abs(F) < 65520.0 -> ir_half_round(F, V) ), !.
ir_fp_narrow(_, V, V).
%% A LONG DOUBLE IN A CONSTANT (0.154), as clang folds it: an x87's or a quad's value is bv(Sign, T, Lsb), exactly T x 2^Lsb
%% on its format's grid (T of at most 64 or 113 bits); a literal's text is rounded once to that grid (ir_ld_value/2), an
%% integer or a double converts to it exactly or rounded once (ir_fp_exact/2, ir_fp_round_to/3), and its arithmetic is
%% exact, then rounded once (ir_ld_op/4). Its infinity is a float infinity and its NaN nan(S), as a double's; Apple's long
%% double is a double, and its values are floats
ir_ld_value(A, V) :- ir_type(base([], [long, double]), LL), ir_ld_parts(A, LL, V).
ir_ld_parts(A, LL, V) :- sub_atom(A, 0, 2, _, '0x'), !, ir_ld_hex(A, Q, E), ir_fp_round_to(LL, x(0, Q, E), V).   % `0x1.8p1': its hex digits times two to the exponent, exactly
ir_ld_parts(A, LL, V) :- ir_dec_parse(A, Ds, E), !, ir_fp_inf_bits(LL, MB, EMin, EMax, _, _), ir_dec_binary_bits(d(0, Ds, E, no), MB, EMin, EMax, _, T, Lsb), ir_fp_bits_value(LL, 0, T, Lsb, V).
ir_ld_parts(A, _, _) :- ir_fail(long_double_literal(A)).
ir_ld_hex(A, Q, E) :- atom_codes(A, [_, _|Cs]), append(Ms, [0'p|Es], Cs), !, ( append(Is, [0'.|Fs], Ms) -> true ; Is = Ms, Fs = [] ),
    append(Is, Fs, Hs), ir_ld_hexval(Hs, 0, Q), ir_dec_exp(Es, X), length(Fs, NF), E is X - 4 * NF.
ir_ld_hexval([], Q, Q).
ir_ld_hexval([D|Ds], Q0, Q) :- ( D =< 0'9 -> V is D - 0'0 ; D >= 0'a -> V is D - 0'a + 10 ; V is D - 0'A + 10 ), ccl_w_mul(Q0, 16, Q1), ccl_w_add(Q1, V, Q2), ir_ld_hexval(Ds, Q2, Q).
%% a constant's value taken apart exactly: x(Sign, M, E) for (-1)^Sign x M x 2^E (M an integer, maybe big(_), 0 a zero of
%% that sign), inf(Sign), nan(Sign)
ir_fp_exact(bv(S, M, E), x(S, M, E)) :- !.
ir_fp_exact(nan(S), nan(S)) :- !.
ir_fp_exact(snan(S), nan(S)) :- !.   % a signaling NaN taken apart is the quiet one: a conversion quiets it (IEEE 754 6.2; 0.194)
ir_fp_exact(X, x(S, M, 0)) :- ( integer(X) ; X = big(_) ), !, ( ccl_w_cmp(X, 0, <) -> S = 1, ccl_w_neg(X, M) ; S = 0, M = X ).
ir_fp_exact(F, nan(0)) :- ir_fp_nan(F), !.
ir_fp_exact(F, inf(S)) :- ccl_float_infinite(F), !, ( F > 0 -> S = 0 ; S = 1 ).
ir_fp_exact(F, x(S, 0, 0)) :- F =:= 0.0, !, ( ir_neg_zero(F) -> S = 1 ; S = 0 ).
ir_fp_exact(F, x(S, M, E)) :- ccl_float_parts(F, M0, E), ( M0 < 0 -> S = 1, M is -M0 ; S = 0, M = M0 ).
%% ... rounded once to the format of an LLVM floating type: r(Sign, Q, Sh, R) is Q x 2^-Sh with R the sticky rest of a quotient
ir_fp_round_to(_, nan(S), nan(S)) :- !.
ir_fp_round_to(_, snan(S), nan(S)) :- !.
ir_fp_round_to(LL, inf(S), V) :- !, ir_fp_bits_value(LL, S, inf, 0, V).
ir_fp_round_to(LL, x(S, M, E), V) :- !, Sh is -E, ir_fp_round_to(LL, r(S, M, Sh, 0), V).
ir_fp_round_to(LL, r(S, Q, Sh, R), V) :- ir_fp_inf_bits(LL, MB, EMin, EMax, _, _), ( Q == 0 -> T = 0, L = 0 ; ir_bin_round(Q, Sh, R, MB, EMin, EMax, T, L) ), ir_fp_bits_value(LL, S, T, L, V).
ir_fp_bits_value(_, S, inf, _, V) :- !, ccl_float_infinity(I), ( S =:= 1 -> V is -I ; V = I ).
ir_fp_bits_value(LL, S, T, L, bv(S, T, L)) :- ir_fp_wide_ll(LL), !.
ir_fp_bits_value(_, S, T, L, V) :- V0 is float(T) * 2.0 ** L, ( S =:= 1 -> V is -V0 ; V = V0 ).   % a double's, a float's or a half's value is a float, a zero's sign kept (float(T): 2.0 ** 0 is the integer 1 since cocolog 2.2.0)
ir_fp_wide_ll(x86_fp80).
ir_fp_wide_ll(fp128).
ir_fp_neg(nan(S0), nan(S)) :- !, S is 1 - S0.
ir_fp_neg(snan(S0), snan(S)) :- !, S is 1 - S0.   % a negation flips a signaling NaN's sign and quiets nothing (IEEE 754 5.5.1)
ir_fp_neg(bv(S0, T, L), bv(S, T, L)) :- !, S is 1 - S0.
ir_fp_neg(X, V) :- X = big(_), !, ccl_w_neg(X, V).
ir_fp_neg(V0, V) :- V is -V0.
%% to an integer type: a long double's value truncated toward zero, exactly, then wrapped (to bool its test)
ir_fp_int(T, bv(S, M, L), V) :- !, ccl_resolve_type(T, RT), ccl_cast_shape(RT, Bits, Signed),
    (   Signed == bool -> ( M == 0 -> V = 0 ; V = 1 )
    ;   L >= Bits -> V = 0                                                         % a multiple of 2^Bits wraps to zero, no shift of thousands of bits
    ;   ir_bv_trunc(bv(S, M, L), N), ccl_w_wrap(N, Bits, Signed, V) ).
ir_fp_int(T, V0, V) :- ccl_w_cast(T, V0, V).
ir_bv_trunc(bv(S, M, L), N) :- ( L >= 0 -> ccl_w_shl(M, L, N0) ; L1 is -L, ccl_w_shr(M, L1, N0) ), ( S =:= 1 -> ccl_w_neg(N0, N) ; N = N0 ).
%% A LONG DOUBLE'S ARITHMETIC (0.154): the operands exactly, the sum, the difference and the product exactly, the quotient to
%% 116 bits and a sticky rest, each rounded once to the long double's format; IEEE 754's infinities, NaNs and signed zeros
ir_ld_op(Op, A, B, V) :- ir_type(base([], [long, double]), LL), ir_ld_operand(LL, A, XA), ir_ld_operand(LL, B, XB), ir_x_op(Op, XA, XB, X), ir_fp_round_to(LL, X, V).
ir_x_op(_, nan(S), _, nan(S)) :- !.
ir_x_op(_, _, nan(S), nan(S)) :- !.
ir_x_op('-', A, B, X) :- !, ir_x_neg(B, B1), ir_x_op('+', A, B1, X).
ir_x_op('+', inf(Sa), inf(Sb), X) :- !, ( Sa =:= Sb -> X = inf(Sa) ; X = nan(0) ).
ir_x_op('+', inf(S), _, inf(S)) :- !.
ir_x_op('+', _, inf(S), inf(S)) :- !.
ir_x_op('+', A, B, x(S, M2, E1)) :- ir_x_far(A, B, x(S, M, E), Ss, G), !, G1 is G + 1, ccl_w_shl(M, G1, M1),   % the smaller operand far below the larger's last bit (ir_x_far/5)
    ( Ss =:= S -> ccl_w_add(M1, 1, M2) ; ccl_w_sub(M1, 1, M2) ), E1 is E - G1.
ir_x_op('+', x(Sa, Ma, Ea), x(Sb, Mb, Eb), x(S, M, E)) :- !, E is min(Ea, Eb), Da is Ea - E, Db is Eb - E, ccl_w_shl(Ma, Da, A0), ccl_w_shl(Mb, Db, B0),
    ( Sa =:= 1 -> ccl_w_neg(A0, A1) ; A1 = A0 ), ( Sb =:= 1 -> ccl_w_neg(B0, B1) ; B1 = B0 ), ccl_w_add(A1, B1, Sum),
    (   ccl_w_cmp(Sum, 0, <) -> S = 1, ccl_w_neg(Sum, M)
    ;   ccl_w_cmp(Sum, 0, =) -> ( Sa =:= 1, Sb =:= 1 -> S = 1 ; S = 0 ), M = 0                 % x + -x is +0, -0 + -0 is -0
    ;   S = 0, M = Sum ).
ir_x_op('*', A, B, X) :- !, ir_x_sign(A, Sa), ir_x_sign(B, Sb), S is Sa xor Sb,
    (   ( A = inf(_), B = x(_, 0, _) ; B = inf(_), A = x(_, 0, _) ) -> X = nan(0)              % inf x 0
    ;   ( A = inf(_) ; B = inf(_) ) -> X = inf(S)
    ;   A = x(_, Ma, Ea), B = x(_, Mb, Eb), ccl_w_mul(Ma, Mb, M), E is Ea + Eb, X = x(S, M, E) ).
ir_x_op('/', A, B, X) :- ir_x_sign(A, Sa), ir_x_sign(B, Sb), S is Sa xor Sb,
    (   A = inf(_), B = inf(_) -> X = nan(0)
    ;   A = inf(_) -> X = inf(S)
    ;   B = inf(_) -> X = x(S, 0, 0)
    ;   B = x(_, 0, _) -> ( A = x(_, 0, _) -> X = nan(0) ; X = inf(S) )                           % 0 / 0, x / 0
    ;   A = x(_, 0, _) -> X = x(S, 0, 0)
    ;   A = x(_, Ma, Ea), B = x(_, Mb, Eb), ir_w_bitlen(Ma, BA), ir_w_bitlen(Mb, BB), K0 is 116 + BB - BA, ( K0 > 0 -> K = K0 ; K = 0 ),
        ccl_w_shl(Ma, K, N), ccl_w_divmod(N, Mb, Q, R0), ( R0 == 0 -> R = 0 ; R = 1 ), Sh is K + Eb - Ea, X = r(S, Q, Sh, R) ).
ir_x_neg(x(S0, M, E), x(S, M, E)) :- !, S is 1 - S0.
ir_x_neg(inf(S0), inf(S)) :- !, S is 1 - S0.
ir_x_neg(X, X).
ir_x_sign(x(S, _, _), S).
ir_x_sign(inf(S), S).
%% an operand of a long double's operation is converted to the long double first (C 6.3.1.8): an integer past the
%% format's bits rounds there, `(((__int128) 1 << 64) + 1) * 3.0L' is 3 x 2^64 as clang folds it, never the exact product
%% rounded once; a double and a long double are on the grid already
ir_ld_operand(_, bv(S, M, E), x(S, M, E)) :- !.
ir_ld_operand(LL, V, X) :- ir_fp_exact(V, X0), ir_fp_round_to(LL, X0, V1), ir_fp_exact(V1, X).
%% A SUM WHOSE SMALLER OPERAND LIES WHOLLY BELOW THE LARGER'S UNIT u = 2^(E - G), G making the larger's bits at least 120,
%% more than any format keeps (113, a quad's), is the larger plus or minus u/2 (0.154): every rounding boundary of such a
%% format near the sum is a multiple of u, the larger is one, so the exact sum and this one lie strictly between the same
%% two multiples and round alike. It is no exact sum: ir_ld_op/4 rounds it at once. Aligned exactly, `LDBL_MAX +
%% LDBL_TRUE_MIN' was a sum of 32,000 bits, 3.7 s through ccl_w_*/3
ir_x_far(A, B, Big, Ss, G) :- A = x(Sa, Ma, Ea), B = x(Sb, Mb, Eb), Ma \== 0, Mb \== 0, ir_w_bitlen(Ma, La), ir_w_bitlen(Mb, Lb),
    TA is Ea + La, TB is Eb + Lb,
    (   TA >= TB -> Big = A, Ss = Sb, TS = TB, EB = Ea, LB = La
    ;   Big = B, Ss = Sa, TS = TA, EB = Eb, LB = Lb ),
    G is max(0, 120 - LB), TS =< EB - G.
%% A NaN IN A FLOATING CONSTANT (0.143) is nan(S), S its sign, since cocolog writes no NaN's sign and has no copysign/2:
%% an operand that is a NaN gives itself, the first of two, and an invalid operation -- `0.0 / 0.0', `1e999 - 1e999',
%% `0.0 * INFINITY' -- the quiet NaN, positive, as clang's constant folder makes it. An operand that is a long double
%% makes it a long double's operation (0.154). A DOUBLE'S OPERATION TAKES THE SAME EXACT ROAD (0.158): each operand
%% converted to a double first (an integer, one past 2^60 too, rounded to nearest), the exact result rounded once, as IEEE
%% 754 has + - * / -- the infinities, NaNs and signed zeros ir_x_op/4's. It was the engine's own float arithmetic, which
%% raises at an infinity, at a NaN and at a division by a float zero since cocolog 2.2.0, where it answered IEEE's value;
%% two integers keep the integer arithmetic the fold had where the integer evaluator gave up
ir_fp_op(_, nan(S), _, nan(S)) :- !.
ir_fp_op(_, _, nan(S), nan(S)) :- !.
ir_fp_op(_, snan(S), _, nan(S)) :- !.   % an operation on a signaling NaN gives the quiet one (0.194)
ir_fp_op(_, _, snan(S), nan(S)) :- !.
ir_fp_op(Op, A, B, V) :- ( A = bv(_, _, _) ; B = bv(_, _, _) ), !, ir_ld_op(Op, A, B, V).
ir_fp_op(Op, A, B, V) :- integer(A), integer(B), !, ir_fp_op_(Op, A, B, V).
ir_fp_op(Op, A, B, V) :- ir_ld_operand(double, A, XA), ir_ld_operand(double, B, XB), ir_x_op(Op, XA, XB, X), ir_fp_round_to(double, X, V).
ir_fp_op_('+', A, B, V) :- V is A + B.
ir_fp_op_('-', A, B, V) :- V is A - B.
ir_fp_op_('*', A, B, V) :- V is A * B.
ir_fp_op_('/', A, B, V) :- B =\= 0, V is truncate(A / B).
%% a value rounded to a float or a half, an overflow its infinity
ir_fp_to(_, nan(S), nan(S)) :- !.
ir_fp_to(_, snan(S), nan(S)) :- !.
ir_fp_to(float, V0, V) :- ir_fp_float(V0, F), ( abs(F) >= 3.4028235677973366e38 -> ccl_float_infinity(I), ( F > 0 -> V = I ; V is -I ) ; ir_float_round(F, V) ).
ir_fp_to(half, V0, V) :- ir_fp_float(V0, F), ( abs(F) >= 65520.0 -> ccl_float_infinity(I), ( F > 0 -> V = I ; V is -I ) ; ir_half_round(F, V) ).
ir_fp_global(T, LL) :- ccl_resolve_type(T, base(_, S)), \+ memberchk('_Complex', S), ( memberchk(double, S) ; memberchk(float, S) ; memberchk('_Float16', S) ; memberchk('__float128', S) ), !, ir_type(T, LL).
ir_fp_const(nan(S), LL, A) :- !, ir_fp_nan_text(LL, S, A).   % a NaN (0.143): the format's quiet NaN, its sign kept
ir_fp_const(snan(S), LL, A) :- !, ir_fp_snan_text(LL, S, A).   % a signaling NaN (0.194): C23's FLT_SNAN, DBL_SNAN, LDBL_SNAN
ir_fp_const(bv(S, T, L), LL, A) :- !, ir_fp_round_to(LL, x(S, T, L), V), ( V = bv(S1, T1, L1) -> ir_dec_binary_bits_text(LL, S1, T1, L1, A) ; ir_fp_const(V, LL, A) ).   % a long double's bits (0.154), rounded once to a narrower type
ir_fp_const(X, LL, A) :- ( integer(X) ; X = big(_) ), !, ir_fp_exact(X, E), ir_fp_round_to(LL, E, V), ir_fp_const(V, LL, A).   % an integer rounded once to the type: `long double g = 9007199254740993;' keeps its last bit (0.154)
ir_fp_const(V, LL, A) :- ir_fp_float(V, F), ir_fp_const_(LL, F, A).
ir_fp_const_(x86_fp80, F, A) :- !, ir_x87(F, A).
ir_fp_const_(fp128, F, A) :- !, ir_quad(F, A).                                     % an IEEE quad (0.131)
ir_fp_const_(float, F, A) :- abs(F) >= 3.4028235677973366e38, !, ( F < 0 -> A = '0xFFF0000000000000' ; A = '0x7FF0000000000000' ).   % past a float's range: its infinity
ir_fp_const_(float, F, A) :- !, ir_float_round(F, R), ir_double(R, A).
ir_fp_const_(half, F, A) :- abs(F) >= 65520.0, !, ( F < 0 -> A = '0xFFF0000000000000' ; A = '0x7FF0000000000000' ).
ir_fp_const_(half, F, A) :- !, ir_half_round(F, R), ir_double(R, A).
ir_fp_const_(_, F, A) :- ir_double(F, A).
ir_float_round(F, R) :- ir_round_bits(F, 23, -126, 127, R).
ir_half_round(F, R) :- ir_round_bits(F, 10, -14, 15, R).
ir_round_bits(F, _, _, _, R) :- ( F =:= 0.0 ; ccl_float_infinite(F) ), !, R = F.
ir_round_bits(F, MB, EMin, EMax, R) :-
    X is abs(F), E0 is floor(log(X) / log(2)), ccl_float_norm(X, E0, E, _),
    (   E > EMax -> R0 = X
    ;   ( E >= EMin -> K is MB - E ; K is MB - EMin ), Y is X * 2.0 ** K, ir_round_even(Y, N), R0 is float(N) * 2.0 ** (-K) ),
    ( F < 0 -> R is -R0 ; R = R0 ).
%% to the nearest integer, a tie to the even one, as IEEE 754 rounds (0.154): round/1 takes a tie away from zero, so `float
%% g = 16777217.0;' was 16777218 and `_Float16 h = 2049.0;' 2050, where clang has 16777216 and 2048. Y is exact: a double
%% times a power of two
ir_round_even(Y, N) :- T is truncate(Y), D is Y - T, ( D > 0.5 -> N is T + 1 ; D < 0.5 -> N = T ; T mod 2 =:= 0 -> N = T ; N is T + 1 ).
ir_x87(F, A) :- F =:= 0.0, !, ( ir_neg_zero(F) -> A = '0xK80000000000000000000' ; A = '0xK00000000000000000000' ).
ir_x87(F, A) :- ccl_float_infinite(F), !, ( F > 0 -> A = '0xK7FFF8000000000000000' ; A = '0xKFFFF8000000000000000' ).
ir_x87(F, A) :-
    X is abs(F), ( F < 0 -> Sg = 1 ; Sg = 0 ),
    E0 is floor(log(X) / log(2)), ccl_float_norm(X, E0, E, M),
    Frac is round((M - 1) * 4503599627370496),                 % the double's 52 fraction bits, exact
    SE is Sg * 32768 + E + 16383,
    Sig is 4503599627370496 + Frac,                             % the 53 significant bits with the integer bit
    Hi is Sig >> 21, Lo is (Sig /\ 2097151) << 11,               % shifted to 64 bits: the high and the low 32
    ir_hexn(SE, 4, HE), ir_hexn(Hi, 8, HH), ir_hexn(Lo, 8, HL),
    atomic_list_concat(['0xK', HE, HH, HL], A).
%% A NaN (0.143): neither `<' nor `>' holds for it, and cocolog writes it `1.5NaN', as SWI does -- through 2.1.1 its `=:='
%% held for a NaN against ANY number, 0.0 among them (since 2.1.2 only `=\=' holds), so a NaN that reached ir_double/2
%% was spelled +0.0; the fold keeps it as nan(S)
ir_fp_nan(F) :- float(F), \+ F > 0.0, \+ F < 0.0, format(atom(A), '~w', [F]), sub_atom(A, _, 3, 0, 'NaN').
%% the builtins' constants in a global's initializer, as ir_float_builtin/4 spells them in a function: an infinity, and a
%% NaN with no payload, `__builtin_nan("")' (glibc's `NAN')
ir_fp_builtin_value(B, [], V) :- memberchk(B, ['__builtin_inf', '__builtin_inff', '__builtin_infl', '__builtin_huge_val', '__builtin_huge_valf', '__builtin_huge_vall']), !, ccl_float_infinity(V).
ir_fp_builtin_value(B, [str([])], nan(0)) :- memberchk(B, ['__builtin_nan', '__builtin_nanf', '__builtin_nanl']).
%% ... AND A NaN WITH A PAYLOAD THAT IS NONE (0.225): the string read as clang reads it, an integer in decimal, octal or
%% hexadecimal as strtoull reads it, cut to the format's payload bits (the significand's but its quiet bit) -- Apple's
%% <math.h> writes NAN as `__builtin_nanf("0x7fc00000")', which so cut is none; a payload that is something is not lowered
ir_fp_builtin_value(B, [str(Cs)], nan(0)) :- Cs \== [], ir_nan_width(B, W), ir_nan_payload(Cs, P), ( W >= 63 -> P =:= 0 ; P /\ ((1 << W) - 1) =:= 0 ).
ir_fp_builtin_value(B, [str([])], snan(0)) :- memberchk(B, ['__builtin_nans', '__builtin_nansf', '__builtin_nansl']).   % C23's FLT_SNAN and kin (0.194)
%% the payload bits of a quiet NaN of the builtin's format, its significand's but the quiet bit (APFloat's makeNaN cuts to them)
ir_nan_width('__builtin_nanf', 22).
ir_nan_width('__builtin_nan', 51).
ir_nan_width('__builtin_nanl', W) :- ( ccl_long_double(x87) -> W = 62 ; ccl_long_double(quad) -> W = 111 ; W = 51 ).
%% the payload's string an integer as strtoull reads it at base 0: `0x' hexadecimal, a leading `0' octal, else decimal; no more
%% than 56 bits are read (cocolog's integers are 64 bits), a longer string is no payload this reads
ir_nan_payload([0'0, X|Hs], P) :- memberchk(X, [0'x, 0'X]), !, Hs \== [], ir_nan_digits(Hs, 16, 0, P).
ir_nan_payload([0'0|Os], P) :- !, ir_nan_digits(Os, 8, 0, P).
ir_nan_payload(Ds, P) :- ir_nan_digits(Ds, 10, 0, P).
ir_nan_digits([], _, P, P).
ir_nan_digits([C|Cs], B, A, P) :- A < 72057594037927936, ir_nan_digit(C, D), D < B, A1 is A * B + D, ir_nan_digits(Cs, B, A1, P).
ir_nan_digit(C, D) :- ( C >= 0'0, C =< 0'9 -> D is C - 0'0 ; C >= 0'a, C =< 0'f -> D is C - 0'a + 10 ; C >= 0'A, C =< 0'F -> D is C - 0'A + 10 ).
%% A NEGATIVE ZERO (0.143): a float equal to zero that is written with its sign. cocolog keeps the sign of `-0.0' in its
%% reader and in -/1 since 1.10.28, writes it `-0.0' as SWI does, and has no copysign/2; the sign was lost before, and a
%% floating constant `-0.0' -- a global's, a static's, an array's item, `0.0 * -1.0' -- was spelled +0.0
ir_neg_zero(F) :- float(F), F =:= 0.0, format(atom(A), '~w', [F]), sub_atom(A, 0, 1, _, '-').
%% a value as a float with no arithmetic on a float (0.158): `X * 1.0' raises at an infinity since cocolog 2.2.0
ir_fp_float(X, F) :- ( float(X) -> F = X ; F is float(X) ).
%% AN IEEE QUAD's 0xL form (0.131): the low 64 bits, then the high 64 (sign, 15 exponent bits biased 16383, the fraction's
%% top 48); the double's 52 fraction bits fill the top of the quad's 112, exactly
ir_quad(F, A) :- F =:= 0.0, !, ( ir_neg_zero(F) -> A = '0xL00000000000000008000000000000000' ; A = '0xL00000000000000000000000000000000' ).
ir_quad(F, A) :- ccl_float_infinite(F), !, ( F > 0 -> A = '0xL00000000000000007FFF000000000000' ; A = '0xL0000000000000000FFFF000000000000' ).
ir_quad(F, A) :-
    X is abs(F), ( F < 0 -> Sg = 1 ; Sg = 0 ),
    E0 is floor(log(X) / log(2)), ccl_float_norm(X, E0, E, M),
    Frac is round((M - 1) * 4503599627370496),
    SE is Sg * 32768 + E + 16383, FH is Frac >> 4, D is Frac /\ 15,
    ir_hexn(SE, 4, HE), ir_hexn(FH, 12, HF), ir_hexd(D, HD),
    atomic_list_concat(['0xL', HD, '000000000000000', HE, HF], A).
ir_hexn(_, 0, '') :- !.
ir_hexn(N, K, A) :- D is N mod 16, N1 is N // 16, K1 is K - 1, ir_hexn(N1, K1, A1), ir_hexd(D, H), atom_concat(A1, H, A).

%% ---- expressions: a value, its C type, and its LLVM type ------------------------------------
%% ir_expr(+E, -V, -T, -LL): the value, the C type (resolved where the
%% lowering resolved it) and the LLVM type of the value -- `ptr' for an array
%% that decayed, whatever ir_type/2 says of the array. The LLVM type travels
%% with the value so the consumers (a conversion, a store, an arithmetic
%% instruction, a condition) stop deriving it again from the C type: half
%% the lowering's 50,000 calls were the type machinery asked twice.
ir_expr(E, V, T) :- ir_expr(E, V, T, _).
%% under -g each expression's own line and column for what it emits, its parent's back after (ir_xenter/2, 0.242)
ir_expr(E, V, T, LL) :- \+ nb_current('$ir_xroot', in), !, ir_ca_root(ir_expr_x(E, V, T, LL)).   % a full expression: its conversion warnings in clang's order (1.6.112)
ir_expr(E, V, T, LL) :- ir_expr_x(E, V, T, LL).
ir_expr_x(E, V, T, LL) :- nb_current('$ir_xcols', on), !, ir_xenter(E, S), ( ir_expr_(E, V, T, LL) -> ir_xleave(S) ; ir_xleave(S), fail ).
ir_expr_x(E, V, T, LL) :- ir_expr_(E, V, T, LL).
ir_expr_(bin('/', sizeof(E), R), V, T, LL) :- ( R = sizeof(_) ; R = sizeof_type(_) ), X = bin('/', sizeof(E), R), \+ ( nb_current('$ir_szdiv', X0), X0 == X ), !,   % sizeof over sizeof that counts no elements, said after its operands' own words (1.6.123, ir_sizeof_div_warn/2)
    nb_setval('$ir_szdiv', X), ( catch(ir_expr_(X, V, T, LL), Ball, ( nb_setval('$ir_szdiv', none), throw(Ball) )) -> nb_setval('$ir_szdiv', none) ; nb_setval('$ir_szdiv', none), fail ),
    ( catch(ir_sizeof_div_warn(E, R), _, fail) -> true ; true ).
ir_expr_(call(id(F), [A]), _, _, _) :- ccl_lang(c), ir_abs_fn(F, Pre, K, I), ( catch(ir_abs_warn(F, Pre, K, I, A), _, fail) -> true ; true ), fail.   % C's absolute value functions over an argument of another kind (1.6.123, ir_abs_warn/5)
ir_expr_(int(big(A)), V, T, LL) :- !, ccl_big_type(A, T), ir_type(T, LL), ir_big_text(A, V).   % past 64 bits an i128 (0.129)             % a literal past 2^60 (0.94): spelled into the IR as it is, `u0x...' for the hex form
ir_expr_(uint(big(A)), V, base([], [unsigned, long]), i64) :- !, ir_big_text(A, V).
ir_expr_(long(big(A)), V, T, i64) :- !, ccl_big_type(A, T), ir_big_text(A, V).   % `0x8000000000000000l' past LONG_MAX an unsigned long (0.201), as the inference has it
ir_expr_(ulong(big(A)), V, base([], [unsigned, long]), i64) :- !, ir_big_text(A, V).
ir_expr_(int(N), N, T, LL) :- !, ( ( N > 2147483647 ; N < -2147483648 ) -> ir_long(T), LL = i64 ; ir_int(T), LL = i32 ).
ir_expr_(dec32(A), V, base([], ['_Decimal32']), float) :- !, ir_dec_literal(32, A, V).      % C23's decimal floating literals (0.129): encoded exactly
ir_expr_(dec64(A), V, base([], ['_Decimal64']), double) :- !, ir_dec_literal(64, A, V).
ir_expr_(dec128(A), V, base([], ['_Decimal128']), fp128) :- !, ir_dec_literal(128, A, V).
ir_expr_(uint(N), N, T, LL) :- !, ( integer(N), N > 4294967295 -> T = base([], [unsigned, long]), LL = i64 ; T = base([], [unsigned]), LL = i32 ).   % the suffixes: what the literal is -- a `u' one past UINT_MAX an unsigned long (0.201: `i32 4294967296' was 0)
ir_expr_(long(N), N, base([], [long]), i64) :- !.
ir_expr_(ulong(N), N, base([], [unsigned, long]), i64) :- !.
ir_expr_(wb(N), N, T, LL) :- !, ccl_type_of(wb(N), T), ir_type(T, LL).
ir_expr_(uwb(N), N, T, LL) :- !, ccl_type_of(uwb(N), T), ir_type(T, LL).
ir_expr_(float(F), _, _, _) :- ir_lit_mag_double(F), fail.
ir_expr_(float(F), A, base([], [double]), double) :- !, ir_double(F, A).
ir_expr_(quad(A), V, T, fp128) :- !, T = base([], ['__float128']), ir_ld_parts(A, fp128, X), ir_fp_const(X, fp128, V).   % `1.5Q' (1.6.96)
ir_expr_(ldbl(A), _, _, _) :- ir_ldbl_mag_warn(A), fail.
ir_expr_(ldbl(A), V, T, LL) :- !, T = base([], [long, double]), ir_type(T, LL), ir_ld_value(A, X), ir_fp_const(X, LL, V).   % `1.5L' (0.154): its text rounded once to the long double's format
ir_expr_(imag(F), V, base([], ['_Complex', double]), LL) :- !, LL = '{ double, double }', ir_double(F, A), ir_complex_make(LL, '0.0', A, V).   % the imaginary literal `2.0i' (0.101): the constant { 0, F }
ir_expr_(imagf(F), V, T, LL) :- !, ir_expr(imag(F), V0, T0, L0), T = base([], ['_Complex', float]), LL = '{ float, float }', ir_complex_convert(V0, T0, L0, T, LL, V).
ir_expr_(imagl(A), V, T, LL) :- !, T = base([], ['_Complex', long, double]), ir_type(T, LL), ir_complex_elem(LL, EL), ir_fp_const(0.0, EL, Z), ir_ld_value(A, X), ir_fp_const(X, EL, I), ir_complex_make(LL, Z, I, V).   % `1.0li' (0.112): { 0, its text rounded to the long double's format } (0.154)
ir_expr_(imagi(Sp, N), V, T, LL) :- !, T = base([], ['_Complex'|Sp]), ir_type(T, LL), ( integer(N) -> Txt = N ; N = big(A), ir_big_text(A, Txt) ), ir_complex_make(LL, 0, Txt, V).   % `3i', `2ui', `3li': the constant { 0, N } of its kind (0.103; the kind from the suffix and a literal past 2^60 spelled as it is, 0.104)
ir_expr_(chr(C), C, base([], [char]), i8) :- ccl_lang(cpp), !.   % C++: a char, as the inference types it
ir_expr_(chr(C), C, T, i32) :- !, ir_int(T).
ir_expr_(str(S), Ref, ptr([], base([], [char])), ptr) :- !, ir_string(S, Ref).
ir_expr_(u8str(S), Ref, T, ptr) :- !, ir_string(S, Ref), ( ccl_lang(cpp) -> T = ptr([], base([], [char8_t])) ; T = ptr([], base([], [unsigned, char])) ).   % u8"..." (0.196): a narrow literal's bytes, char8_t's
%% the WIDE LITERALS: the UTF-8 bytes both lexers keep, decoded into code points, one element each (i32 for wchar_t
%% and char32_t, i16 for char16_t), a private constant like a plain string's
ir_expr_(wstr(S), Ref, ptr([], base([], [wchar_t])), ptr) :- !, ir_wstring(S, i32, Ref).
ir_expr_(u16str(S), Ref, ptr([], base([], [char16_t])), ptr) :- !, ir_wstring(S, i16, Ref).
ir_expr_(u32str(S), Ref, ptr([], base([], [char32_t])), ptr) :- !, ir_wstring(S, i32, Ref).
ir_expr_(wchr(C), C, base([], [wchar_t]), i32) :- !.
ir_expr_(u16chr(C), C, base([], [char16_t]), i16) :- !.
ir_expr_(u32chr(C), C, base([], [char32_t]), i32) :- !.
ir_expr_(id(N), _, _, _) :- \+ ccl_lang(cpp), atom(N), ir_dep_table([_|_]), \+ ir_lookup(N, _), ir_dep_enumerator_use(N), fail.   % a deprecated enumerator (1.6.125)
ir_expr_(id(N), V, T, LL) :- \+ ir_lookup(N, _), ccl_enum_value(N, V0), !, ( ir_enumerator_typed(N, ET) -> ir_expr(cast(ET, int(V0)), V, T, LL) ; ir_expr(int(V0), V, T, LL) ).          % C's of an enum past an int its enum's type (1.6.110); an enumerator is its value, typed as a literal of it: an int, or a value no int holds the type its literal has (0.160: `i32 18446744073709551600', or a big(A) term in the text) -- unless A LOCAL SHADOWS IT (0.94): libc++'s <format> has a scoped enum with an enumerator `__ptr' (14), every enumerator is a global name here, and `iterator __r(__ptr)' in the tree's node removal built its iterator from 14 where `__ptr' was the parameter (every erase by iterator in a C++20 program over <set> segfaulted)
ir_expr_(id(N), V, T, LL) :- \+ ir_lookup(N, _), ccl_func_name(N), !, ir_own_name(N, F), ccl_atom_bytes(F, Cs), ir_expr(str(Cs), V, _, LL), T = ptr([], base([const], [char])).   % `__func__' (0.108); C's `__PRETTY_FUNCTION__' as clang spells it, `int main(void)' (0.166, ir_c_pretty)
ir_expr_(id(N), V, T, LL) :- !,
    ( ir_lookup(N, loc(Addr0, T00)) -> true ; ir_undeclared(N) ), ir_deprecated_use(N, Addr0, T00),
    ir_ref_slot(Addr0, T00, Addr, T0),
    ccl_resolve_type(T0, T1),
    (   T1 = arr(_, E) -> V = Addr, T = ptr([], E), LL = ptr
    ;   T1 = fn(_, _, _) -> ir_unavailable_call(id(N)), V = Addr, T = ptr([], T0), LL = ptr   % a function's name: one marked unavailable refused here too (1.6.25)
    ;   ir_type(T1, LL), ir_fresh(V), ir_load_op(T1, Ld), ir_ins([V, Ld, LL, ', ptr ', Addr]), T = T1 ).   % a volatile one's load volatile (0.201, ir_volatile_q/1)
%% THE FLOATING CONSTANTS' BUILTINS, which glibc's <math.h> writes INFINITY, NAN, HUGE_VAL and HUGE_VALF on (0.101):
%% `__builtin_inf()', `__builtin_inff()', `__builtin_nan("")', `__builtin_nanf("")', `__builtin_huge_val()', `__builtin_huge_valf()'
ir_expr_(call(id(B), _), V, T, LL) :- ir_float_builtin(B, V, T, LL), !.
ir_expr_(coro_size, V, base([], [unsigned, long]), i64) :- !, ir_coro_decls, ir_fresh(V), ir_ins([V, ' = call i64 @llvm.coro.size.i64()']).   % a coroutine state's size and the block llvm.coro.free gives back (0.202)
ir_expr_(coro_mem, V, ptr([], base([], [void])), ptr) :- !, nb_getval('$ir_coro_mem', V).
ir_expr_(coro_retval, V, T, LL) :- !, nb_getval('$ir_coro', coro(_, _, _, _, _, _, slot(Tmp, T, LL))), ir_fresh(V), ir_ins([V, ' = load ', LL, ', ptr ', Tmp]).   % the ramp's return object (0.108)
ir_expr_(call(id(B), Args), V, T, LL) :- ir_coro_builtin(B, Args, V, T, LL), !.   % libc++'s coroutine_handle: __builtin_coro_resume and kin (0.108)
%% ... AND THE CLASSIFICATION BUILTINS glibc's isnan, isinf, isfinite and signbit expand to under a clang-shaped compiler
%% (0.101): `fcmp' over the value, an int answered
ir_expr_(call(id(B), [X]), V, T, i32) :- ir_fp_class(B), !, ir_int(T), ir_fp_operand(X, V1, L1), ir_fp_class_(B, V1, L1, V).
%% ... THE FLOATING COMPARISONS THAT RAISE NOTHING (1.6.81; ccl_fp_compare/2): LLVM's quiet `fcmp' over the common floating type;
%% `__builtin_isfpclass(x, mask)' LLVM's `llvm.is.fpclass', and `__builtin_fpclassify(nan, inf, normal, subnormal, zero, x)'
%% the value of x's class, tested as clang's code generation tests it: zero, NaN, infinite, normal, else subnormal
ir_expr_(call(id(B), [X, Y]), V, T, i32) :- ccl_fp_compare(B, P), !, ir_int(T), ir_expr(X, XV0, XT0, XL), ir_expr(Y, YV0, YT0, YL), ccl_unref(XT0, XT), ccl_unref(YT0, YT),
    ( ir_fp_cmp_arith(XT), ir_fp_cmp_arith(YT), catch(ccl_usual(XT, YT, U0), _, fail), ccl_is_float(U0) -> U = U0 ; ir_type_aka(XT, SX), ir_type_aka(YT, SY), ir_fail(fp_compare_args(SX, SY)) ), ir_type(U, L), ir_convert(XV0, XT0, XL, U, L, XV), ir_convert(YV0, YT0, YL, U, L, YV),
    ir_fresh(C), ir_ins([C, ' = fcmp ', P, ' ', L, ' ', XV, ', ', YV]), ir_fresh(V), ir_ins([V, ' = zext i1 ', C, ' to i32']).
ir_expr_(call(id('__builtin_isfpclass'), [X, M]), V, T, i32) :- !, ir_int(T), ( catch(ccl_const_eval(M, K), _, fail) -> true ; ir_fail(builtin_const_arg('__builtin_isfpclass')) ), ( K >= 0, K =< 1023 -> true ; ir_fail(arg_range(K, 0, 1023)) ), ir_fp_operand(X, XV, L), ir_fp_test(XV, L, K, C), ir_fresh(V), ir_ins([V, ' = zext i1 ', C, ' to i32']).
ir_expr_(call(id('__builtin_fpclassify'), [Nn, In, Nm, Sb, Zr, X]), V, T, i32) :- !, ir_int(T), ir_fp_class_args([Nn, In, Nm, Sb, Zr], [NV, IV, MV, SV, ZV]), ir_fp_operand(X, XV, L),
    ir_fp_test(XV, L, 96, Z), ir_fp_test(XV, L, 3, Na), ir_fp_test(XV, L, 516, Inf), ir_fp_test(XV, L, 264, Nr),
    ir_fresh(R1), ir_ins([R1, ' = select i1 ', Nr, ', i32 ', MV, ', i32 ', SV]), ir_fresh(R2), ir_ins([R2, ' = select i1 ', Inf, ', i32 ', IV, ', i32 ', R1]),
    ir_fresh(R3), ir_ins([R3, ' = select i1 ', Na, ', i32 ', NV, ', i32 ', R2]), ir_fresh(V), ir_ins([V, ' = select i1 ', Z, ', i32 ', ZV, ', i32 ', R3]).
ir_expr_(call(id('__builtin_complex'), [A, B]), V, T, LL) :- !, ccl_type_of(A, TA0), ccl_complex_of(TA0, T), ir_type(T, LL), ir_complex_elem(LL, EL), ccl_complex_real(T, RT),   % C11's CMPLX(x, y), and I (0.100)
    ir_expr(A, VA, TA, LA), ir_expr(B, VB, TB, LB), ir_convert(VA, TA, LA, RT, EL, R), ir_convert(VB, TB, LB, RT, EL, I), ir_complex_make(LL, R, I, V).
ir_expr_(call(F, Args), V, RT, LL) :- !, ir_fmt_count(F, Fc),
    ir_moved_args(F, Args, Args1),
    (   F = id(free), Args1 = [E], ir_drain_free(E, S) -> ir_expr(S, V, RT, LL)
    ;   ir_unavailable_call(F), ir_error_attr_call(F), ir_deprecated_call(F), ir_with_call(F, Args1, ir_call(F, Args1, V0, RT0)),
        (   ( RT0 = ref(_, RT1) ; RT0 = rref(_, RT1) ), ccl_resolve_type(RT1, RT2), RT2 = fn(_, _, _) -> V = V0, RT = RT2, ir_type(ptr([], RT2), LL)   % a reference TO A FUNCTION is the function's address, nothing to load ([conv.func]): `std::forward<_Func>(__f)' of a function name, which C++23's `and_then' calls -- the load took the first eight bytes of the code
        ;   ( RT0 = ref(_, RT1) ; RT0 = rref(_, RT1) ), ccl_resolve_type(RT1, RT2), RT2 = arr(_, _) -> V = V0, RT = RT2, LL = ptr   % a reference TO AN ARRAY is the array's address, which decays: nothing to load (0.117) -- libc++'s charconv `__pow()' returns `const uint32_t (&)[10]', and `__pow() + 1' added to a loaded [10 x i32]
        ;   ( RT0 = ref(_, RT1) ; RT0 = rref(_, RT1) ) -> ccl_resolve_type(RT1, RT), ir_type(RT, LL), ir_fresh(V), ir_ins([V, ' = load ', LL, ', ptr ', V0])   % C++: a reference result is what it refers to
        ;   V = V0, RT = RT0, ir_type(RT, LL) ) ), ir_memaccess_call(F, Args), ir_strncat_call(F, Args), ir_fmt_call(Fc, Args).   % a memory function's size (1.6.124, before its fortify word, as clang says them), a format's warnings after its arguments' (1.6.109)
%% C++ (M6): the forms that are C with names
ir_expr_(bool(true), 1, base([], [bool]), i8) :- !.
ir_expr_(bool(false), 0, base([], [bool]), i8) :- !.
ir_expr_(label_addr(_, N), V, ptr([], base([], [void])), ptr) :- !, ir_label_addr_text(N, V).   % GNU's address of a label (1.6.79)
ir_expr_(nullptr, null, base([], [nullptr_t]), ptr) :- !.   % a `std::nullptr_t' (0.206)
ir_expr_(scoped(_, N), V, T, LL) :- !, ir_expr(id(N), V, T, LL).
ir_expr_(global_fn(N), V, ptr([], T0), ptr) :- !, ccl_gdeclared(N, T0), ir_gname(N, T0, S), atom_concat('@', S, V), ir_note_extern(S, T0).   % the file's function beside a local of its name, as a value (1.6.34, cpp_global_callee/2)
ir_expr_(ccast(K, T, E), V, T1, LL) :- !, ( \+ ccl_void_typed(T), ir_void_expr(E) -> ir_void_cast(K, T) ; true ), ir_cpp_record_cast_check(K, T, E), ir_expr(cast(T, E), V, T1, LL).   % a named cast of a void value (1.6.14, ir_void_cast/2)
ir_expr_(new(T, Args), V, T1, LL) :- !, ir_new(T, Args, E), ir_expr(E, V, T1, LL).
ir_expr_(new_array(T, N), V, T1, LL) :- !,
    ir_expr(alloc(garbage, T, call(id('_Znam'), [bin('*', cast(base([], [unsigned, long]), N), sizeof_type(T))])), V, T1, LL).
ir_expr_(delete(E), V, T, LL) :- !, ir_expr(dealloc(none, call(id('_ZdlPv'), [E]), E), V, T, LL).
%% `::delete p' OF A CLASS WITH A VIRTUAL DESTRUCTOR (0.108; the global deallocation function's since 0.202, [expr.delete]/10): the complete
%% object, `p + vptr[-2]', taken before the destructor runs, then the destructor through the table, then the global usual deallocation
%% function over the complete object -- the alignment its static type asks for given to it (none, or ulong(A)); nothing where p is null
ir_expr_(delete_poly(E, D, A), none, base([], [void]), void) :- !, ir_expr(E, P, _, _),
    ir_fresh(NN), ir_ins([NN, ' = icmp ne ptr ', P, ', null']), ir_label(LD), ir_label(LE), ir_end(['br i1 ', NN, ', label %', LD, ', label %', LE]), ir_block(LD),
    ir_fresh(VP), ir_ins([VP, ' = load ptr, ptr ', P]), ir_fresh(G), ir_ins([G, ' = getelementptr inbounds i64, ptr ', VP, ', i64 -2']),
    ir_fresh(O), ir_ins([O, ' = load i64, ptr ', G]), ir_fresh(C), ir_ins([C, ' = getelementptr inbounds i8, ptr ', P, ', i64 ', O]),
    ir_expr(D, _, _, _),
    (   A = ulong(N) -> ir_note_extern('_ZdlPvSt11align_val_t', raw('declare void @_ZdlPvSt11align_val_t(ptr, i64)')), ir_ins(['call void @_ZdlPvSt11align_val_t(ptr ', C, ', i64 ', N, ')'])
    ;   ir_note_extern('_ZdlPv', raw('declare void @_ZdlPv(ptr)')), ir_ins(['call void @_ZdlPv(ptr ', C, ')']) ),
    ir_block(LE).
ir_expr_(delete_array(E), V, T, LL) :- !, ir_expr(dealloc(none, call(id('_ZdaPv'), [E]), E), V, T, LL).
%% A NEW-EXPRESSION'S BLOCK (0.202): `alloc(Mode, T, Call)', the allocation function's call, the block's address a T *; value-initialization's
%% zero bytes are LLVM's `llvm.memset' over it (zeroed(Size)), and under a function that may answer null only where it did not (nzeroed(Size))
ir_expr_(alloc(M, T, Call), V, ptr([], T), ptr) :- !, ir_expr(Call, V, _, _),
    (   M = zeroed(S) -> ir_zero_bytes(V, S)
    ;   M = nzeroed(S) -> ir_fresh(NN), ir_ins([NN, ' = icmp ne ptr ', V, ', null']), ir_label(LZ), ir_label(LD), ir_end(['br i1 ', NN, ', label %', LZ, ', label %', LD]),
        ir_block(LZ), ir_zero_bytes(V, S), ir_block(LD)
    ;   true ).
%% A DELETE-EXPRESSION'S END (0.202): `dealloc(Destroy, Free, X)', where X is not null ([expr.delete]/7: no destructor runs on a null
%% pointer) its destructor, the drain of its own arrays, then the deallocation function's call
ir_expr_(dealloc(D, F, X), none, base([], [void]), void) :- !, ir_expr(X, P, _, _),
    ir_fresh(NN), ir_ins([NN, ' = icmp ne ptr ', P, ', null']), ir_label(LD), ir_label(LE), ir_end(['br i1 ', NN, ', label %', LD, ', label %', LE]),
    ir_block(LD), ( D == none -> true ; ir_expr(D, _, _, _) ), ir_dealloc_drain(X), ( F == none -> true ; ir_expr(F, _, _, _) ), ir_block(LE).
%% dynamic_cast through libc++abi's __dynamic_cast(sub, &src_type, &dst_type, hint), -1 the hint that says nothing;
%% a null pointer stays null and is never handed to it; a reference that does not convert aborts
ir_expr_('$memaddr'(C, N), _, _, _) :- !, ir_fail(overloaded_member_address(C, N)).   % an overloaded member's address no target chose (cpp_conv_to)
ir_expr_(dyncast(X, void, void, T), V, T, ptr) :- !, ir_expr(X, P, _, _),   % `dynamic_cast<void *>' (0.112): the object's address plus the offset-to-top its table holds at vptr[-2]; null stays null
    ir_tmp(ptr, Tmp), ir_ins(['store ptr null, ptr ', Tmp]), ir_fresh(NN), ir_ins([NN, ' = icmp ne ptr ', P, ', null']),
    ir_label(LC), ir_label(LM), ir_end(['br i1 ', NN, ', label %', LC, ', label %', LM]), ir_block(LC),
    ir_fresh(VP), ir_ins([VP, ' = load ptr, ptr ', P]), ir_fresh(G), ir_ins([G, ' = getelementptr inbounds i64, ptr ', VP, ', i64 -2']),
    ir_fresh(O), ir_ins([O, ' = load i64, ptr ', G]), ir_fresh(R), ir_ins([R, ' = getelementptr inbounds i8, ptr ', P, ', i64 ', O]),
    ir_ins(['store ptr ', R, ', ptr ', Tmp]), ir_block(LM), ir_fresh(V), ir_ins([V, ' = load ptr, ptr ', Tmp]).
ir_expr_(dyncast(X, SC, DC, T), V, T, ptr) :- !, ir_expr(X, P, _, _), ir_rtti_emit(SC, SS), ir_rtti_emit(DC, DS), ir_dyncast_decl,
    ir_tmp(ptr, Tmp), ir_ins(['store ptr null, ptr ', Tmp]), ir_fresh(NN), ir_ins([NN, ' = icmp ne ptr ', P, ', null']),
    ir_label(LC), ir_label(LM), ir_end(['br i1 ', NN, ', label %', LC, ', label %', LM]), ir_block(LC),
    ir_fresh(R), ir_ins([R, ' = call ptr @__dynamic_cast(ptr ', P, ', ptr @', SS, ', ptr @', DS, ', i64 -1)']), ir_ins(['store ptr ', R, ', ptr ', Tmp]),
    ir_block(LM), ir_fresh(V), ir_ins([V, ' = load ptr, ptr ', Tmp]).
ir_expr_(dyncast_ref(X, SC, DC, T), V, T, ptr) :- !, ir_expr(X, P, _, _), ir_rtti_emit(SC, SS), ir_rtti_emit(DC, DS), ir_dyncast_decl,
    ir_fresh(V), ir_ins([V, ' = call ptr @__dynamic_cast(ptr ', P, ', ptr @', SS, ', ptr @', DS, ', i64 -1)']),
    ir_fresh(NN), ir_ins([NN, ' = icmp eq ptr ', V, ', null']), ir_label(LA), ir_label(LM), ir_end(['br i1 ', NN, ', label %', LA, ', label %', LM]),
    ir_block(LA), ir_note_extern('__cxa_bad_cast', raw('declare void @__cxa_bad_cast()')), ir_emit_call(none, void, '@__cxa_bad_cast', ''), ir_end(['unreachable']), ir_block(LM).   % THROWS std::bad_cast (0.193), as clang++ has it: libc++abi's __cxa_bad_cast, which a handler catches (it called abort)
%% a C++26 CONTRACT VIOLATED (0.108): the `enforce' semantic -- what failed written on stderr, then abort
ir_expr_(contract_violation(K, F, L), none, base([], [void]), void) :- !,
    ( F == none -> nb_getval('$ir_fn', Fn) ; Fn = F ), ( K == pre -> KW = precondition ; K == post -> KW = postcondition ; KW = assertion ),
    atomic_list_concat(['contract violation: ', KW, ' of ', Fn, ' (line ', L, ')'], Msg), ccl_atom_bytes(Msg, Cs0), append(Cs0, [10], Cs), length(Cs, Len),
    ir_expr(str(Cs), SV, _, _),
    ir_note_extern(write, raw('declare i64 @write(i32, ptr, i64)')), ir_note_extern(abort, raw('declare void @abort()')),
    ir_ins(['call i64 @write(i32 2, ptr ', SV, ', i64 ', Len, ')']), ir_ins(['call void @abort()']).
ir_expr_(lambda(_, _, _, _), _, _, _) :- !, ir_fail(lambda).
ir_expr_(throw(_), _, _, _) :- !, ir_fail(throw).
ir_expr_(eh_alloc(S), V, ptr([], base([], [void])), ptr) :- !, ir_expr(S, SV, ST, SL), ir_convert(SV, ST, SL, base([], [unsigned, long]), i64, S1),
    ir_note_extern('__cxa_allocate_exception', raw('declare ptr @__cxa_allocate_exception(i64)')), ir_fresh(V), ir_ins([V, ' = call ptr @__cxa_allocate_exception(i64 ', S1, ')']).
ir_expr_(eh_throw(P, rtti(Ch), D), none, base([], [void]), void) :- !, ir_expr(P, PV, _, _), ir_rtti_emit(Ch, Sym),
    ( D == nullptr -> DV = null ; ir_expr(D, DV, _, _) ),
    ir_note_extern('__cxa_throw', raw('declare void @__cxa_throw(ptr, ptr, ptr)')),
    atomic_list_concat(['ptr ', PV, ', ptr @', Sym, ', ptr ', DV], Args), ir_emit_call(none, void, '@__cxa_throw', Args), ir_end(['unreachable']).
ir_expr_(eh_terminate, none, base([], [void]), void) :- !, ir_note_extern('_ZSt9terminatev', raw('declare void @_ZSt9terminatev()')), ir_ins(['call void @_ZSt9terminatev()']), ir_end(['unreachable']).   % std::terminate, where an exception leaves a noexcept function (0.110)
ir_expr_(eh_rethrow, none, base([], [void]), void) :- !, ir_note_extern('__cxa_rethrow', raw('declare void @__cxa_rethrow()')), ir_emit_call(none, void, '@__cxa_rethrow', ''), ir_end(['unreachable']).
ir_expr_(drain_free(E), V, RT, LL) :- !, ir_free_known, ir_call(id(free), [E], V, RT), ir_type(RT, LL).          % the lowering's own free, past the drain
%% AN ASSIGNMENT OVER AN OBJECT THAT ITS SCOPE DROPS, NAMED BY ITS NAME, DROPS THE OLD VALUE FIRST (0.287; what C++'s
%% assignment does, and what a string's `s = t' needs): the right side's value is made, then the object's drop runs, then
%% the value is stored -- so `a = clone(a)' and `s = s + t' read the old value before it goes, and `a = a', whose right
%% side the reader moved, drops the empty object that the move left. Until 0.287 the store alone, and the check refused
%% the assignment where the object held memory (`owner_overwritten'); where it held none the drop frees nothing, so a
%% program that was taken runs as it did. An assignment through a pointer, to a member or to an element stays the store
%% alone: a type's own functions write their object's bytes so (a swap, the drop's own `*v = zero')
ir_expr_(assign('=', deref(E), _), _, _, _) :- ir_null_deref_warn(E), fail.
ir_expr_(assign('=', id(N), R), V, LT, LL) :- ir_autodropped(N, D), !,
    ir_expr(R, V0, RT, RL), ir_lval(id(N), Slot, LT, LL), ir_void_check(assigning, RT, LT), ir_convert(V0, RT, RL, LT, LL, V),
    ir_expr(call(id(D), [addr(id(N))]), _, _, _), ir_store_slot(Slot, LT, LL, V).
ir_expr_(assign('=', L, R), V, LT, LL) :- ir_own_elem(L), !, ir_elem_assign(L, R, S), ir_expr(S, V, LT, LL).   % an own array's element: the old one freed
ir_expr_(assign(Op, L, R), V, LT, LL) :- !, ir_assign(Op, L, R, _, V, LT, LL).   % the store and the value stored (ir_assign/7)
ir_expr_(bin('&&', A, B), V, T, LL) :- !, ir_scalar_pair(A, B), ir_logic_const_warn('&&', A, B),
    ir_label(LB), ir_label(LE), ir_cond(A, CA), ir_arm_join(false, ['br i1 ', CA, ', label %', LB, ', label %', LE], InA),
    ir_block(LB), ir_dead_when(A, zero, ir_cond(B, CB)), ir_arm_join(CB, ['br label %', LE], InB),
    ir_block(LE), ir_phi(i1, [InA, InB], C), ir_truth(C, V, T, LL).
ir_expr_(bin('||', A, B), V, T, LL) :- !, ir_scalar_pair(A, B), ir_logic_const_warn('||', A, B),
    ir_label(LB), ir_label(LE), ir_cond(A, CA), ir_arm_join(true, ['br i1 ', CA, ', label %', LE, ', label %', LB], InA),
    ir_block(LB), ir_dead_when(A, nonzero, ir_cond(B, CB)), ir_arm_join(CB, ['br label %', LE], InB),
    ir_block(LE), ir_phi(i1, [InA, InB], C), ir_truth(C, V, T, LL).
ir_expr_(bin(Op, A, B), V, T, BL) :- memberchk(Op, ['==', '!=']), ccl_type_of(A, TA0), ccl_type_of(B, TB0), ( ccl_is_complex(TA0) ; ccl_is_complex(TB0) ), !,   % two complex values are equal when both components are (0.100)
    ccl_complex_usual(TA0, TB0, CT), ir_type(CT, LL), ir_complex_elem(LL, EL),
    ir_expr(A, VA, TA, LA), ir_expr(B, VB, TB, LB), ir_convert(VA, TA, LA, CT, LL, A1), ir_convert(VB, TB, LB, CT, LL, B1),
    ir_complex_parts(A1, LL, Ar, Ai), ir_complex_parts(B1, LL, Br, Bi),
    ( ir_fp_ll(EL) -> Cmp = 'fcmp oeq' ; Cmp = 'icmp eq' ),                                       % an integer complex compares its integer components (0.103)
    ir_fresh(C1), ir_ins([C1, ' = ', Cmp, ' ', EL, ' ', Ar, ', ', Br]), ir_fresh(C2), ir_ins([C2, ' = ', Cmp, ' ', EL, ' ', Ai, ', ', Bi]),
    ir_fresh(C3), ir_ins([C3, ' = and i1 ', C1, ', ', C2]), ( Op == '==' -> C = C3 ; ir_fresh(C), ir_ins([C, ' = xor i1 ', C3, ', true']) ), ir_truth(C, V, T, BL).
ir_expr_(bin(Op, A, B), V, T, LL) :- ir_cmp_op(bin(Op, A, B), _), !, ir_warn_mark(M0), ir_expr(A, VA, TA, LA), ir_warn_mark(M1), ir_expr(B, VB, TB, LB), ir_warn_mark(M2), ir_cmp_warn(Op, A, TA, B, TB), ir_ca_blocks([M0, M1, M2], keep),
    ( ( ir_vec_ll(LA) ; ir_vec_ll(LB) ) -> ir_vec_cmp(Op, VA, TA, LA, VB, TB, LB, V, T, LL) ; ir_cmp_values(Op, VA, TA, LA, VB, TB, LB, C), ir_truth(C, V, T, LL) ).   % a vector's comparison is its mask (0.162)
ir_expr_(bin(Op, A, B), V, T, LL) :- memberchk(Op, ['+', '-', '*', '/']), ccl_type_of(A, TA0), ccl_type_of(B, TB0), ( ccl_is_complex(TA0) ; ccl_is_complex(TB0) ), !,   % COMPLEX ARITHMETIC (Annex G's formulas without the special cases; 0.100)
    ccl_complex_usual(TA0, TB0, T), ir_type(T, LL), ir_complex_elem(LL, EL),
    ir_expr(A, VA, TA, LA), ir_expr(B, VB, TB, LB), ir_convert(VA, TA, LA, T, LL, A1), ir_convert(VB, TB, LB, T, LL, B1),
    ir_complex_parts(A1, LL, Ar, Ai), ir_complex_parts(B1, LL, Br, Bi), ccl_complex_real(T, RT), ir_complex_op(Op, RT, EL, Ar, Ai, Br, Bi, Rr, Ri), ir_complex_make(LL, Rr, Ri, V).
ir_expr_(bin(Op, A, B), V, T, LL) :- !, ( Op == '+' -> ir_str_plus_warn(A, B) ; true ), ir_expr(A, VA, TA, LA), ir_binary(Op, A, VA, TA, LA, B, V, T, LL).
ir_expr_(neg(E), V, T, LL) :- ccl_type_of(E, T0), ccl_is_complex(T0), !, ir_expr(E, V0, T, LL), ir_complex_parts(V0, LL, R, I), ir_complex_elem(LL, EL),   % the negation of a complex: both components
    ( ir_fp_ll(EL) -> ir_fresh(R1), ir_ins([R1, ' = fneg ', EL, ' ', R]), ir_fresh(I1), ir_ins([I1, ' = fneg ', EL, ' ', I])
    ; ir_fop(sub, EL, 0, R, R1), ir_fop(sub, EL, 0, I, I1) ), ir_complex_make(LL, R1, I1, V).                    % an integer complex negates by subtraction (0.103)
ir_expr_(real_part(E), V, T, LL) :- !, ir_expr(E, V0, T0, L0), ( ir_complex_ll(L0) -> ir_complex_elem(L0, LL), ccl_complex_real(T0, T), ir_fresh(V), ir_ins([V, ' = extractvalue ', L0, ' ', V0, ', 0']) ; V = V0, T = T0, LL = L0 ).   % `__real__ z' (0.100)
ir_expr_(imag_part(E), V, T, LL) :- !, ir_expr(E, V0, T0, L0), ( ir_complex_ll(L0) -> ir_complex_elem(L0, LL), ccl_complex_real(T0, T), ir_fresh(V), ir_ins([V, ' = extractvalue ', L0, ' ', V0, ', 1']) ; T = T0, LL = L0, ir_zero(LL, V) ).   % `__imag__ x' of a real is its type's zero
ir_expr_(neg(E), V, T, LL) :- ccl_type_of(E, T0), ccl_decimal_kind(T0, K), !, ir_expr(E, V0, T, LL), ir_dec_negate(K, LL, V0, V).   % a decimal's negation flips its sign bit, as gcc does (0.129)
ir_expr_(neg(E), V, T, LL) :- !, ir_expr(E, V0, T0, L0), ir_unary_operand(neg, T0, L0), ir_neg_warn(E, T0),
    (   ir_vec_ll(L0) -> T = T0, LL = L0, ir_vec_unary(neg, V0, T0, L0, V)   % a vector, lane by lane (0.162)
    ;   ccl_promote(T0, T), ir_type(T, LL), ir_convert(V0, T0, L0, T, LL, V1),
        ir_fresh(V), ( ir_fp_ll(LL) -> ir_ins([V, ' = fneg ', LL, ' ', V1]) ; ir_signed(T) -> ir_ins([V, ' = sub nsw ', LL, ' 0, ', V1]) ; ir_ins([V, ' = sub ', LL, ' 0, ', V1]) ) ).
ir_expr_(pos(E), V, T, LL) :- !, ir_expr(E, V0, T0, L0), ir_unary_operand(pos, T0, L0),   % C17 6.5.3.3/2: the promoted operand (1.6.1)
    ( ir_bits(L0, _), \+ catch(ccl_decimal_kind(T0, _), _, fail) -> ccl_promote(T0, T), ir_type(T, LL), ir_convert(V0, T0, L0, T, LL, V) ; V = V0, T = T0, LL = L0 ).
ir_expr_(bitnot(E), V, T, LL) :- !, ir_expr(E, V0, T0, L0), ir_unary_operand(bitnot, T0, L0),
    (   ir_vec_ll(L0) -> T = T0, LL = L0, ir_vec_unary(bitnot, V0, T0, L0, V)   % a vector, lane by lane (0.162)
    ;   ccl_promote(T0, T), ir_type(T, LL), ir_convert(V0, T0, L0, T, LL, V1), ir_fresh(V), ir_ins([V, ' = xor ', LL, ' ', V1, ', -1']) ).
ir_expr_(not(E), V, T, LL) :- !, ir_scalar_expr(unary, E), ir_cond(E, C), ir_fresh(C1), ir_ins([C1, ' = xor i1 ', C, ', true']), ir_truth(C1, V, T, LL).
ir_expr_(addr(E), Addr, ptr([], T), ptr) :- !, ( nb_current('$ir_in_addr', E0) -> true ; E0 = none ), nb_setval('$ir_in_addr', E), ir_lval(E, Slot, T, _), nb_setval('$ir_in_addr', E0), ir_slot_addr(Slot, Addr).   % the place whose address is taken, for an index one past the end (1.6.105, ir_index_warn/2)
ir_expr_(deref(E), _, _, _) :- ir_null_deref_warn(E), fail.
ir_expr_(deref(E), V, T, LL) :- !, ir_lval(deref(E), Slot, T, LT), ir_load_slot(Slot, T, LT, V), ir_value_ll(LT, LL).
ir_expr_(index(A, I), V, T, LL) :- !, ir_lval(index(A, I), Slot, T, LT), ir_load_slot(Slot, T, LT, V), ir_value_ll(LT, LL).
ir_expr_(member(E, N), V, T, LL) :- !, ir_lval(member(E, N), Slot, T0, LT), ir_load_slot(Slot, T0, LT, V0), ir_value_ll(LT, LL0), ir_bf_promote(Slot, V0, T0, LL0, V, T, LL).
ir_expr_(arrow(E, N), V, T, LL) :- !, ir_lval(arrow(E, N), Slot, T0, LT), ir_load_slot(Slot, T0, LT, V0), ir_value_ll(LT, LL0), ir_bf_promote(Slot, V0, T0, LL0, V, T, LL).
ir_expr_(preinc(E), V, T, LL) :- !, ir_step(E, add, pre, _, V, T, LL).
ir_expr_(predec(E), V, T, LL) :- !, ir_step(E, sub, pre, _, V, T, LL).
ir_expr_(postinc(E), V, T, LL) :- !, ir_step(E, add, post, _, V, T, LL).
ir_expr_(postdec(E), V, T, LL) :- !, ir_step(E, sub, post, _, V, T, LL).
%% A CAST TO A REFERENCE TYPE IS A BIND, never a conversion: `static_cast<_Tp &&>(__t)' is std::forward's whole
%% body, and taken as a value conversion it loaded the int and made a pointer of it (`inttoptr'), so every element
%% a libc++ container constructed held the low half of an address. The value of a reference is its address.
%% ... BUT THE VALUE OF A CAST TO A REFERENCE TO A SCALAR IS THE SCALAR'S ([expr.type]/1: an expression of type `T &' or
%% `T &&' is adjusted to T; 0.201): where a value is wanted -- an operand, a condition, an argument by value or through an
%% ellipsis -- the cast is the conversion to its referent, and where a reference is bound to it the operand's address is
%% taken (ir_ref_of/2, ir_ref_to/3 and ir_lval/4, which never come here; forward's `return static_cast<_Tp &&>(__t)' too).
%% `static_cast<int &&>(x) + 1' was the address, `not_a_pointer', and a condition over one tested the address: `std::move'
%% of a scalar is such a cast since 0.201 (cpp_scalar_xvalue/2).
ir_expr_(cast(T, _), _, _, _) :- \+ ccl_lang(cpp), ir_dep_any, ir_dep_type_use(T), fail.   % a deprecated type's name in a cast (1.6.125)
ir_expr_(cast(base(_, [float]), float(F)), _, _, _) :- ir_lit_mag_float(F), fail.   % `1e40f' (1.6.107, ir_lit_mag_float/1)
ir_expr_(cast(base(_, [typedef(N)]), _), _, _, _) :- ccl_lang(c), atom(N), \+ ( catch(ccl_resolve_type(base([], [typedef(N)]), R), _, fail), R \= base(_, [typedef(_)]) ), !, ir_fail(undeclared_use(N)).   % C's: `(foo)1' is an expression in parentheses to clang, `use of undeclared identifier 'foo'' (1.6.122); it was `not lowered yet: typedef(foo)'
ir_expr_(cast(base(_, [typedef(N)]), _), _, _, _) :- ir_cpp_unknown_name(N), !, ir_fail(undeclared_use(N)).   % C++: a C-style cast to a type name that nothing declares is clang++'s `use of undeclared identifier' (1.6.60, ir_cpp_unknown_name/1)
ir_expr_(cast(T, E), V, T1, LL) :- ( T = ref(_, RT) ; T = rref(_, RT) ), ir_scalar_referent(RT), !, ir_expr(cast(RT, E), V, T1, LL).
ir_expr_(cast(T, E), P, T, ptr) :- ( T = ref(_, _) ; T = rref(_, _) ), !, ir_ref_to(E, T, P).
ir_expr_(cast(T, memfn(PE, AE)), V, T, '{ ptr, i64 }') :- !,   % ARM's form on arm64 (0.161, ccl_memptr_arm): a virtual member's slot offset and its mark in adj
    ir_expr(PE, P0, PT, PL), ir_convert(P0, PT, PL, base([], [long]), i64, PI), ir_fresh(P), ir_ins([P, ' = inttoptr i64 ', PI, ' to ptr']),
    ir_expr(AE, A0, AT, AL), ir_convert(A0, AT, AL, base([], [long]), i64, AI),
    ir_fresh(V1), ir_ins([V1, ' = insertvalue { ptr, i64 } undef, ptr ', P, ', 0']), ir_fresh(V), ir_ins([V, ' = insertvalue { ptr, i64 } ', V1, ', i64 ', AI, ', 1']).
ir_expr_(cast(T, E), V, T, LL) :- ccl_resolve_type(T, memptr(_, _, F)), ccl_resolve_type(F, fn(_, _, _)), !, LL = '{ ptr, i64 }',   % INTO A POINTER TO MEMBER FUNCTION (0.100): from a function's address, `&C::m', or from the int `1 + slot offset' of a virtual one; adj is 0
    ir_expr(E, V0, T0, L0),
    (   L0 == '{ ptr, i64 }' -> V = V0
    ;   ( L0 == ptr -> P = V0 ; ir_convert(V0, T0, L0, base([], [long]), i64, VI), ir_fresh(P), ir_ins([P, ' = inttoptr i64 ', VI, ' to ptr']) ),
        ir_fresh(V1), ir_ins([V1, ' = insertvalue { ptr, i64 } undef, ptr ', P, ', 0']),
        ir_fresh(V), ir_ins([V, ' = insertvalue { ptr, i64 } ', V1, ', i64 0, 1']) ).
ir_expr_(cast(T, E), V, T, LL) :- !, ir_expr(E, V0, T0, L0), ir_cast_warn(T, E, T0),
    (   ccl_resolve_type(T, base(_, [void])) -> V = V0, LL = void
    ;   ccl_lang(c) -> ir_c_cast_check(T, T0, L0), ir_type(T, LL), ( ir_union_cast_of(T, T0, MT) -> ir_union_value(V0, T0, L0, MT, LL, V) ; ir_convert(V0, T0, L0, T, LL, V) )
    ;   ir_void_operand(T0, L0) -> ir_void_cast(cstyle, T)
    ;   ir_record_type(T0), \+ ir_record_type(T) -> ir_cpp_record_cast(cstyle, T, T0)   % a class's value cast to a scalar (1.6.59, below)
    ;   ir_ptr_trunc_cast(T, T0, S) -> ir_fail(ptr_trunc_cast(S))   % ... and a pointer to a smaller integer (1.6.107)
    ;   ir_type(T, LL), ir_convert(V0, T0, L0, T, LL, V) ).
ir_expr_(sizeof(E), _, _, _) :- ir_sizeof_param_warn(E), fail.
ir_expr_(sizeof(E), _, _, _) :- \+ ccl_lang(cpp), ir_dep_expr(E), fail.   % a deprecated name in an unevaluated operand (1.6.125, ir_dep_walk/1)
ir_expr_(sizeof_type(T), _, _, _) :- \+ ccl_lang(cpp), ir_dep_any, ir_dep_type_use(T), fail.
ir_expr_(alignof_type(T), _, _, _) :- \+ ccl_lang(cpp), ir_dep_any, ir_dep_type_use(T), fail.
ir_expr_(alignof_expr(E), _, _, _) :- \+ ccl_lang(cpp), ir_dep_expr(E), fail.
ir_expr_(sizeof(E), _, _, _) :- \+ ccl_lang(cpp), ir_unevaluated_conds(E), fail.   % ... and the conditionals of its operand, which no walk reaches (1.6.115, ir_cond_mismatch_warn/4)
ir_expr_(sizeof(E), N, T, i64) :- ir_vla_expr_type(E, VT), ir_vla_bytes(VT, N), !, ccl_size_type(T).   % a VLA's, from the bounds it was made with (0.99)
ir_expr_(sizeof(E), N, T, i64) :- ccl_literal_bytes(E, N), !, ccl_size_type(T).                             % sizeof a STRING LITERAL is its array's bytes (0.103): typed as the pointer it decays to, `sizeof("abc")' was 8
ir_expr_(sizeof(E), N, T, i64) :- !, ccl_size_type(T), ccl_type_of(E, ET),
    (   ir_cpp_sizeof_refused(ET) -> true
    ;   ccl_resolve_type(ET, arr(NE, ElT)), NE \== none, \+ ccl_const_eval(NE, _), ccl_size_of(ElT, ES)                % sizeof a VLA, asked FIRST (the layout gives an unsized array no bytes, as a flexible member has none): its bound's value times the element, at run time (the bound read where sizeof is, not where the array was declared: named)
    ->  ir_expr(NE, NV0, NT, NL), ir_convert(NV0, NT, NL, base([], [long]), i64, NV), ir_fresh(N), ir_ins([N, ' = mul i64 ', NV, ', ', ES])
    ;   \+ ccl_lang(cpp), catch(ccl_resolve_type(ET, arr(none, _)), _, fail) -> ir_sizeof_refuse(ET)   % an array of no bound, which the layout gives no bytes (1.6.120)
    ;   ccl_sizeof_value(ET, N) -> true
    ;   E = id(X), atom(X), \+ ir_lookup(X, _), \+ ccl_enum_value(X, _) -> ir_undeclared(X)   % sizeof of a name that nothing declares, its words (1.6.27): it was `not lowered yet: sizeof(id(nowhere))'
    ;   ir_fail(sizeof(E)) ).

ir_expr_(va_arg(AP, T0), V, T, LL) :- !, ccl_resolve_type(T0, T), ir_type(T, LL), ir_va_list_addr(AP, P),
    (   ir_arch(aapcs), \+ catch(pp_os(darwin), _, fail) -> ir_va_arg_aapcs(P, T, LL, V)   % Linux aarch64: every type expanded by AAPCS64's own rules (0.131)
    ;   ir_arch(aapcs), ir_is_aggregate(T) -> ir_va_arg_darwin(P, T, LL, V)                   % Apple's arm64: an aggregate expanded as clang expands it (0.160); a scalar, __int128 among them, is LLVM's own va_arg there, as clang has it
    ;   ( ir_is_aggregate(T) ; LL == i128 ; LL == x86_fp80 ; ir_vec_ll(LL) ; ir_bitint_bits(T, W), W > 32, W =\= 64 ), \+ ir_arch(aapcs)   % a _BitInt by its classes too (1.6.57: LLVM's va_arg read an i100 as no caller passes it), a vector by its classes too (0.162): LLVM's va_arg read an integer vector from the general registers
    ->  ( ir_va_arg_aggregate(P, T, LL, V0) -> V = V0 ; ir_fail(va_arg_of_aggregate(T0)) )   % a struct, a union, a complex, or an __int128 (two INTEGER eightbytes, 16-aligned in the overflow area) (0.117: x86-64's expansion below)
    ;   ir_fresh(V), ir_ins([V, ' = va_arg ptr ', P, ', ', LL]) ).
ir_expr_(offsetof(T0, D), N, T, i64) :- !, ccl_size_type(T), ( ccl_offsetof(T0, D, N) -> true ; ir_fail(offsetof(T0, D)) ).
ir_expr_(sizeof_type(ET), N, T, i64) :- !, ccl_size_type(T), ( ir_cpp_sizeof_refused(ET) -> true ; \+ ccl_lang(cpp), catch(ccl_resolve_type(ET, arr(none, _)), _, fail) -> ir_sizeof_refuse(ET) ; ccl_sizeof_value(ET, N) -> true ; ir_sizeof_refuse(ET) ).   % an array of no bound refused in C (1.6.120)
ir_expr_(alignof_type(ET), N, T, i64) :- !, ccl_size_type(T), ( ccl_const_eval(alignof_type(ET), N) -> true ; ir_fail(alignof_type(ET)) ).
ir_expr_(alignof_expr(E), N, T, i64) :- !, ccl_size_type(T), ( ccl_const_eval(alignof_expr(E), N) -> true ; ir_fail(alignof_expr(E)) ).   % GNU's `__alignof__(e)' (0.205): a constant, its operand never evaluated
%% A CONDITIONAL OVER TWO VOID ARMS IS VOID ([expr.cond]/2): both arms are evaluated for their effects and the form
%% has no value, so there is nothing to phi -- `phi void' is what LLVM refused (0.95: libc++ 18's string algorithms,
%% found once stdalgorithmstr built inside the cap)
%% A CONDITIONAL WITH A THROW ARM HAS THE OTHER ARM'S TYPE AND VALUE ([expr.cond]/2.1; 1.6.14): `return c ? throw 1 : 2;'
%% gives 2 where c is false, and the throw's arm ends at its unreachable. Through 1.6.13 such a conditional was void, its
%% value `none', which reached LLVM's parser
ir_expr_(cond(C, A, B), V, T, LL) :- ccl_lang(cpp), ( ccl_throw_arm(A) -> X = B, Arms = [A, X] ; ccl_throw_arm(B) -> X = A, Arms = [X, B] ), \+ ccl_throw_arm(X), !,
    ir_scalar_expr(cond, C), ir_label(LT), ir_label(LF), ir_label(LE), ir_cond(C, CC), ir_end(['br i1 ', CC, ', label %', LT, ', label %', LF]),
    Arms = [EA, EB], ir_block(LT), ir_expr(EA, VA, TA, LA), ir_arm_join(VA, ['br label %', LE], InA),
    ir_block(LF), ir_expr(EB, VB, TB, LB), ir_arm_join(VB, ['br label %', LE], InB),
    ( X == EA -> T = TA, LL = LA ; T = TB, LL = LB ), ir_block(LE), ( LL == void -> V = none ; ir_phi(LL, [InA, InB], V) ).
%% ... AND ONE WITH ONE VOID ARM IS REFUSED IN C++ ([expr.cond]/2; 1.6.14), `left operand to ? is void, but right operand is
%% of type 'int'': it was taken for a void conditional, or its void arm's `none' was converted to the other's type. C takes
%% it, GNU's, as a void conditional (below), as clang does
ir_expr_(cond(_, A, B), _, _, _) :- ccl_lang(cpp), ir_one_void_arm(A, B, Side, OT), !, ir_type_text(OT, O), ir_fail(void_arm(Side, O)).
ir_expr_(cond(C, A, B), none, base([], [void]), void) :- ccl_type_of(A, TA), ccl_type_of(B, TB), ( ccl_void_typed(TA) ; ccl_void_typed(TB) ), !,
    ir_scalar_expr(cond, C), ir_label(LT), ir_label(LF), ir_label(LE), ir_cond(C, CC), ir_end(['br i1 ', CC, ', label %', LT, ', label %', LF]),
    ir_block(LT), ir_dead_when(C, zero, ir_expr(A, _, _, _)), ir_end(['br label %', LE]),
    ir_block(LF), ir_dead_when(C, nonzero, ir_expr(B, _, _, _)), ir_end(['br label %', LE]),
    ir_block(LE).
%% ... AND ITS ARMS' VALUES DECAY (C17 6.5.15/3 by 6.3.2.1/3 and /4, [expr.cond]/7; 0.294): an array arm is a pointer to its
%% first element, a function arm a pointer to it. The array's own type was the conditional's, `[8 x i8]', and the pointer
%% that each arm's value is was cast to it: `c ? buf : "none"' over `char buf[8]' was LLVM's `invalid cast opcode for cast
%% from 'ptr' to '[8 x i8]'' (`f14.c' of the Ambitious session's twelfth phase)
ir_expr_(cond(_, A, B), _, _, _) :- \+ ccl_lang(cpp), ccl_type_of(A, TA0), ccl_type_of(B, TB0), ccl_arm_decay(TA0, TA), ccl_arm_decay(TB0, TB), ir_cond_records_misfit(TA, TB), !,
    ir_type_aka(TA, SA), ir_type_aka(TB, SB), ir_fail(cond_incompatible(SA, SB)).   % C: A RECORD BESIDE ANOTHER TYPE (1.6.114; C17 6.5.15/3), clang's words; it was `no conversion from'
ir_expr_(cond(C, A, B), V, T, LL) :- !, ir_warn_mark(M0), ir_scalar_expr(cond, C),
    ccl_type_of(A, TA0), ccl_type_of(B, TB0), ccl_arm_decay(TA0, TA), ccl_arm_decay(TB0, TB),
    ( ccl_is_arith(TA), ccl_is_arith(TB) -> ccl_cond_arith(TA, TB, T)   % one arithmetic type in C++ is the conditional's (0.127)
    ; ccl_null_constant(A), ccl_is_pointer(TB) -> T = TB      % `c ? 0 : p' is a POINTER, the literal zero a null pointer constant ([expr.cond]/7, C 6.5.15/6): it was an int, the pointer arm went through `ptrtoint ... to i32' and back, and a heap address lost its high half (libc++'s `deque::end()': `__map_.empty() ? 0 : *__mp + ...', a crash at the first push_back)
    ; ccl_nullptr_type(TA), \+ ccl_nullptr_type(TB) -> ( TB \== unknown -> T = TB ; T = ptr([], base([], [void])) )   % A `std::nullptr_t' ARM TAKES THE OTHER'S TYPE ([expr.cond]/7, as ccl_type_of/2 has it; 0.206): `refuse ? nullptr : std::malloc(n)' was a `std::nullptr_t', null whichever arm was taken
    ; \+ ccl_lang(cpp), ccl_is_integer(TA), ccl_is_pointer(TB) -> T = TB   % C: an integer beside a pointer is the pointer (1.6.114): `c ? 7 : p' cut the pointer to 32 bits
    ; T = TA ), ir_type(T, LL), ir_cond_mismatch_warn(A, TA, B, TB),
    ir_label(LT), ir_label(LF), ir_label(LE), ir_cond(C, CC), ir_end(['br i1 ', CC, ', label %', LT, ', label %', LF]), ir_warn_mark(M1),
    ir_block(LT), ir_dead_when(C, zero, ir_expr(A, VA0, TA1, LA)), ir_convert(VA0, TA1, LA, T, LL, VA), ir_arm_join(VA, ['br label %', LE], InA), ir_warn_mark(M2),
    ir_block(LF), ir_dead_when(C, nonzero, ir_expr(B, VB0, TB1, LB)), ir_convert(VB0, TB1, LB, T, LL, VB), ir_arm_join(VB, ['br label %', LE], InB),
    ir_block(LE), ir_phi(LL, [InA, InB], V), ir_ca_blocks([M0, M1, M2], rev).
ir_expr_(comma(A, B), V, T, LL) :- !, ir_comma_warn(A), ir_expr(A, _, _, _), ir_expr(B, V, T, LL).
ir_expr_(move(E), V, T, LL) :- ir_own_elem(E), !, ir_lval(E, Slot, T, LL), ir_load_slot(Slot, T, LL, V), ir_store_slot(Slot, T, LL, null).   % out of an own array: the slot nulled
ir_expr_(move(E), V, T, LL) :- ir_lvalue_form(E), ir_lval(E, Slot, T, LL), ccl_resolve_type(T, T1), T1 = base(_, [struct(_, _)]), ir_has_own_fields(T1), !,   % a struct with owners moved: its own fields nulled behind it (C++: its destructor then frees nothing)
    ir_load_slot(Slot, T, LL, V), ir_slot_addr(Slot, Addr), ir_moved_behind(Addr, T1, LL).
ir_expr_(move(E), V, T, LL) :- !, ir_expr(E, V, T, LL).                        % a move is the value; the checker did the rest
ir_expr_(compound_lit(base(_, [typedef(N)]), _), _, _, _) :- ccl_lang(c), atom(N), \+ ( catch(ccl_resolve_type(base([], [typedef(N)]), R), _, fail), R \= base(_, [typedef(_)]) ), !, ir_fail(undeclared_use(N)).   % C's `(foo){1}', as the cast's (1.6.122)
ir_expr_(compound_lit(T, I), _, _, _) :- \+ ccl_lang(cpp), ir_dep_any, ir_dep_type_use(T), ir_dep_init(T, I, none), fail.   % a compound literal's type and its members (1.6.125)
ir_expr_(compound_lit(T, Init0), V, T1, LL) :- !,
    ir_fresh(Addr), ir_alloca_typed(Addr, T), ir_io_check('$complit', T, Init0, Init), ir_init(Addr, T, Init), ir_load_or_decay(Addr, T, V), ccl_resolve_type(T, RT), ( RT = arr(_, E) -> T1 = ptr([], E), LL = ptr ; T1 = T, ir_type(T, LL) ).
ir_expr_(stmt_expr(block(Is)), V, T, LL) :- !,
    ir_env_push, ( append(Init, [expr(LE, E)], Is) -> ir_stmts(Init), ( integer(LE), LE > 0 -> ir_line(LE) ; true ), ir_expr(E, V, T, LL) ; ir_stmts(Is), V = none, T = base([], [void]), LL = void ),   % the last expression at its own line (1.6.114): its comma's and comparison's words took the line of the statement before it
    ir_run_defers(1), ir_env_pop.
ir_expr_(generic(C, _), _, _, _) :- !, catch(( ccl_type_of(C, T0), ccl_decay(T0, T1), ccl_strip_quals(T1, T2), ir_type_aka(T2, S) ), _, fail), ir_fail(generic_none(S)).   % _GENERIC WHOSE TYPE NO ASSOCIATION TAKES (1.6.112; C17 6.5.1.1/2), in clang's words: it was `not lowered yet: expr(generic(...))'
ir_expr_(generic_dup(T2, T1), _, _, _) :- !, ir_type_aka(T2, S2), ir_type_aka(T1, S1), ir_fail(generic_dup(S2, S1)).   % ... AND TWO ASSOCIATIONS OF COMPATIBLE TYPES (ccl_generic_dup/3)
ir_expr_(E, _, _, _) :- ir_fail(expr(E)).
%% C++'S `sizeof' OF VOID AND OF A FUNCTION TYPE (1.6.14; [expr.sizeof]/1): `invalid application of 'sizeof' to an incomplete
%% type 'void'' and `to a function type', where C's is GNU's 1 (ccl_sizeof_value/2): each was 1 and 8
ir_cpp_sizeof_refused(T) :- ccl_lang(cpp), ( ccl_void_typed(T) -> ir_fail(void_sizeof) ; catch(once(ccl_resolve_type(T, R)), _, fail), R = fn(_, _, _) -> ir_fail(fn_sizeof) ).
%% A C CAST'S TYPE AND OPERAND (1.6.14; C17 6.5.4/2, the forms beside a void operand), in clang's words and order: the type
%% is void or a scalar -- a record `used type 'struct S' where arithmetic or pointer type is required', but a record of the
%% operand's own type and a union one of whose members has the operand's type, GNU's casts, and a union of no such member
%% `cast to union type from type 'char' not present in union' --, the operand a scalar, `operand of type 'struct S' where
%% arithmetic or pointer type is required' and a void one's alike, and a pointer and a floating value convert to neither,
%% `operand of type 'double' cannot be cast to a pointer type' and `pointer cannot be cast to type 'double''. Through 1.6.13
%% `(_Bool)s' and `(int)u' over a struct and a union built, a void operand reached LLVM's parser, and the rest were `no
%% conversion from', 0.286's and 0.288's words
ir_c_cast_check(T, T0, L0) :-
    (   ir_record_type(T) -> ( ir_same_record(T, T0) -> true ; ir_union_cast(T, T0) )
    ;   ( ir_void_operand(T0, L0) -> true ; ir_record_type(T0) ) -> ir_rvalue_text(T0, A), ir_fail(cast_operand(A))
    ;   ir_type(T, LL), ( LL == ptr, ir_fp_ll(L0) -> ir_rvalue_text(T0, A), ir_fail(cast_to_pointer(A)) ; ir_fp_ll(LL), L0 == ptr -> ir_type_text(T, B), ir_fail(pointer_cast_to(B)) ; true ) ).
ir_same_record(T, T0) :- catch(( ccl_resolve_type(T, base(_, [S])), ccl_resolve_type(T0, base(_, [S0])) ), _, fail),
    ( S = struct(Tag, _), S0 = struct(Tag0, _) ; S = union(Tag, _), S0 = union(Tag0, _) ), ( Tag \== anon -> Tag == Tag0 ; S == S0 ), !.
ir_union_cast(T, T0) :- catch(ccl_resolve_type(T, base(_, [union(_, _)])), _, fail), !,
    ( catch(ccl_members_of(T, Ms), _, fail), member(M, Ms), arg(1, M, MT), ir_same_unqual(MT, T0) -> true ; ir_type_text(T0, A), ir_fail(union_cast(A)) ).
ir_union_cast(T, _) :- ir_type_text(T, B), ir_fail(scalar_required(B)).
%% ... AND GNU'S CAST TO A UNION IS LOWERED (1.6.14), as clang's and GCC's builds have it: the value, converted to the member's
%% type, stored at the union's start, and the union read. It was `sext i32 9 to { i32 }', which LLVM's parser refused
ir_union_cast_of(T, T0, MT) :- \+ ir_same_record(T, T0), catch(ccl_resolve_type(T, base(_, [union(_, _)])), _, fail),
    catch(ccl_members_of(T, Ms), _, fail), member(M, Ms), arg(1, M, MT), ir_same_unqual(MT, T0), !.
ir_union_value(V0, T0, L0, MT, LL, V) :- ir_type(MT, ML), ir_convert(V0, T0, L0, MT, ML, V1), ir_tmp(LL, P),
    ir_ins(['store ', ML, ' ', V1, ', ptr ', P]), ir_fresh(V), ir_ins([V, ' = load ', LL, ', ptr ', P]).
ir_same_unqual(A, B) :- catch(( ccl_resolve_type(A, RA), ccl_resolve_type(B, RB) ), _, fail), ir_unqual(RA, UA), ir_unqual(RB, UB), UA =@= UB, !.
ir_unqual(base(_, S), base([], S)) :- !.
ir_unqual(ptr(_, T), ptr([], T)) :- !.
ir_unqual(block(_, T), block([], T)) :- !.
ir_unqual(T, T).
%% A VOID VALUE CAST TO ANOTHER TYPE IN C++ (1.6.14; [expr.static.cast]/1 and kin) is refused in clang++'s words, by the
%% cast's spelling and its target's kind (ir_void_cast_kind/4) -- `C-style cast from 'void' to 'int' is not allowed', and `static_cast', `functional-style cast',
%% `reinterpret_cast' and `const_cast' alike; a pointer or a member pointer that no reinterpret_cast and no const_cast names,
%% `cannot cast from type 'void' to pointer type 'int *''; a reference, a static_cast's binding as a reference's
%% (ir_void_ref/2) and any other cast's `C-style cast from rvalue to reference type 'int &''; a class, `no matching
%% conversion for static_cast from 'void' to 'C'' (the desugaring's first, cpp_void_cast_check/3); and a const_cast to a
%% type that is no reference or pointer, `const_cast to 'int', which is not a reference, pointer-to-object, or
%% pointer-to-data-member'. It was `sext void none to i32', which LLVM's parser refused
%% C++: A CLASS'S VALUE CAST TO A SCALAR OR A POINTER, which no conversion function of its class takes (1.6.59; [expr.cast]/4,
%% [expr.static.cast], [expr.reinterpret.cast]/1, [expr.const.cast]/2), in clang++'s words by the cast: `cannot convert 'S' to
%% 'long' without a conversion operator', `cannot cast from type 'S' to pointer type 'int *'', `reinterpret_cast from 'S' to
%% 'long' is not allowed', `const_cast ...'. They were `no conversion from 'S' to 'long'', and `(bool) s' reached LLVM's
%% parser, `icmp ne %struct.S'. A class with such a function is the desugaring's call of it, which reaches no cast here
ir_cpp_record_cast_check(K, T, E) :- ccl_lang(cpp), \+ ccl_void_typed(T), catch(ccl_type_of(E, T00), _, fail), T00 \== unknown, catch(ccl_unref(T00, T0), _, fail),
    ir_record_type(T0), \+ ir_record_type(T), \+ catch(ccl_resolve_type(T, ref(_, _)), _, fail), \+ catch(ccl_resolve_type(T, rref(_, _)), _, fail), !, ir_cpp_record_cast(K, T, T0).
ir_cpp_record_cast_check(_, _, _).
ir_cpp_record_cast(K, T, T0) :- ir_cpp_type_words(T0, A), ir_type_aka(T, B), ir_cpp_record_cast_word(K, T, A, B, W), ir_fail(W).
%% ... the words by the cast, A the class's and B the target's as the words name it: the desugaring's too, which names the target as
%% written (1.6.66, cpp_cast_value_words/5)
ir_cpp_record_cast_word(K, T, A, B, W) :-
    (   memberchk(K, [reinterpret, const]) -> W = named_cast_not_allowed(K, A, B)
    ;   catch(ccl_resolve_type(T, ptr(_, _)), _, fail) -> W = record_to_pointer_cast(A, B)
    ;   W = record_no_conversion_operator(A, B) ).
ir_void_cast(K, T) :- ir_void_cast_word(K, T, W), ir_fail(W).
ir_void_cast_word(K, T, W) :- catch(once(ccl_resolve_type(T, R)), _, fail), ir_void_cast_kind(K, T, R, W), !.
ir_void_cast_word(K, T, void_cast(K, B)) :- ir_type_text(T, B).
ir_void_cast_kind(static, _, R, void_bind(S, B)) :- ( R = ref(_, X) -> ( ir_const_type(X) -> S = other ; S = nonconst ) ; R = rref(_, X), S = other ), !, ir_type_text(X, B).
ir_void_cast_kind(K, T, R, void_cast_rvalue_ref(K, B)) :- ( R = ref(_, _) ; R = rref(_, _) ), !, ir_type_text(T, B).
ir_void_cast_kind(K, T, R, W) :- memberchk(K, [static, cstyle, functional]),
    (   R = ptr(_, _) -> ir_type_text(T, B), W = void_cast_pointer(B)
    ;   R = memptr(_, _, _) -> ir_type_text(T, B), W = void_cast_memptr(B)
    ;   ir_record_type(T) -> ir_type_text(T, B), W = void_cast_class(K, B) ), !.
ir_void_cast_kind(const, T, R, void_cast(const_kind, B)) :- \+ R = ptr(_, _), \+ R = memptr(_, _, _), ir_type_text(T, B).
%% AN ASSIGNMENT'S STORE: V the value stored, Slot the place stored into, which a C++ assignment is (1.6.13, ir_lval_/4)
%% THE RIGHT OPERAND OF AN ASSIGNMENT IS EVALUATED FIRST (C++17 [expr.ass]/1: it is sequenced before the left one; C leaves
%% the order unspecified, and clang takes the right first there too; 0.197): `a[i] = i = 2' stores into a[2], and
%% `m[next()] = next()' gives the key the second call. The place was taken first, a[0] and the first call's key.
ir_assign('=', L, R, Slot, V, LT, LL) :- !, ir_c_assignable(L), ir_warn_mark(M0),
    ir_expr(R, V0, RT, RL), ir_warn_mark(M1), ir_lval(L, Slot, LT, LL), ir_warn_mark(M2), ir_arr_target(LT, assign), ir_void_check(assigning, RT, LT), ir_int_ptr_check(assigning, R, RT, LT), ir_site(assigning, R, ir_convert(V0, RT, RL, LT, LL, V)), ir_bf_named(L, ir_bitfield_warn(Slot, LT, R, RT)), ir_ca_assign([M0, M1, M2]), ir_store_slot(Slot, LT, LL, V).
%% A COMPOUND ASSIGNMENT EVALUATES ITS LEFT OPERAND ONCE ([expr.ass]/6, C 6.5.16.2/3): the place is taken once and the
%% atomic test asked of it after (0.112). The `_Atomic' road was a clause of its own that took the place to decide,
%% and a lowering emits as it goes -- backtracking undoes no instruction -- so `slot() += 5' called slot twice. Its
%% RIGHT operand comes first, then the place and the load of the left (0.197, as `='): `n += next()' over a next() that
%% increments n read the n it left, where the load came before the call.
ir_assign(Op, L, R, Slot, V, LT, LL) :-
    atom_concat(BinOp, '=', Op), ir_c_assignable(L), ir_expr(R, RV0, RT, RL), ir_lval(L, Slot, LT, LL), ir_arr_target(LT, operands(RT)), ir_binary_operands(BinOp, LT, LT, LL, RT, RT, RL), ir_arith_warn(BinOp, L, LT, R, RT),   % the pair, before the atomic roads too (1.6.14), and C's warnings of a shift and a division (1.6.105)
    (   ir_atomic_binop(BinOp, RmwOp0), atom(Slot), ir_atomic_q(LT), ( ir_int_ll(LL) ; memberchk(LL, [float, double, half, fp128]), memberchk(RmwOp0, [add, sub]) )   % `x += n' on an `_Atomic' object: one atomicrmw (0.99), a float's `fadd' or `fsub' (0.206; C17 6.5.16.2/3)
    ->  ir_rmw_fp(LL, RmwOp0, RmwOp), ir_convert(RV0, RT, RL, LT, LL, RV), ir_fresh(Old), ir_ins([Old, ' = atomicrmw ', RmwOp, ' ptr ', Slot, ', ', LL, ' ', RV, ' seq_cst']),
        ir_fresh(V), ir_ins([V, ' = ', RmwOp, ' ', LL, ' ', Old, ', ', RV])
    ;   atom(Slot), ir_atomic_q(LT), ir_cas_ll(LL, _) -> ir_atomic_loop(Slot, LT, LL, ir_assign_new(BinOp, LT, LL, RV0, RT, RL), _, V)   % ... any other, one compare-exchange loop (0.208)
    ;   ir_load_slot(Slot, LT, LL, Cur), ir_assign_new(BinOp, LT, LL, RV0, RT, RL, Cur, V), ir_store_slot(Slot, LT, LL, V) ).
%% C: AN ASSIGNMENT TO A FORM THAT IS NO LVALUE AND A STEP OF ONE ARE REFUSED IN CLANG'S WORDS (1.6.13,
%% ccl_c_no_lvalue/1), `expression is not assignable'; its address the check refuses first (ck_expr/3). Until 1.6.13 the
%% lowering took `(c ? a : b) = 5' -- the conditional's place, C++'s -- and refused the others by name
ir_c_assignable(L) :- ( ccl_c_no_lvalue(L) -> ( L = cast(_, _) -> ir_fail(lvalue_cast) ; ir_fail(not_assignable) ) ; ccl_lang(c), ir_c_const_place(L, W) -> ir_fail(W) ; true ).
%% AN ARRAY IS NO MODIFIABLE LVALUE (1.6.76; C17 6.3.2.1/1, 6.5.16/2, [expr.ass]/1, [basic.lval]/1): an assignment to one is
%% clang's `array type 'int[2]' is not assignable', a compound assignment its `invalid operands to binary expression
%% ('int[2]' and 'int')', a step its `cannot increment value of type 'int[2]''; the lowering's store was LLVM's parser's
%% error. C++'s desugaring refuses `=' itself, which it made a copy (cpp_arr_target/1)
ir_arr_target(T, K) :- catch(ccl_resolve_type(T, R), _, fail), R = arr(_, _), ir_type_text(T, A), atom(A), !, ir_arr_words(K, A, W), ir_fail(W).
ir_arr_target(_, _).
ir_arr_words(assign, A, arr_assign(A)).
ir_arr_words(operands(RT), A, binary_operands(A, B)) :- ( ir_type_text(RT, B0), atom(B0) -> B = B0 ; B = '?' ).
ir_arr_words(step(Op), A, step_record(Op, A)).
%% A CONST-QUALIFIED PLACE IS NO MODIFIABLE LVALUE (C17 6.3.2.1/1, 6.5.16/2, 6.5.2.4/1, 6.5.3.1/1; 1.6.22), and an assignment,
%% a compound assignment and a step of one are refused in clang's words (its Sema's DiagnoseConstAssignment): the variable
%% whose type makes the place const is named, through a member and an array's element, and through `->' the pointer's own
%% variable; a const member is named by itself; a struct with a const member, assigned whole, names the member; any other
%% place is `read-only variable is not assignable'. `const int a = 1; a = 2;' and `*p = 3' over a `const int *p' built and
%% ran. C alone: the C++ desugaring writes a constructor's member initializers as assignments
ir_c_const_place(E, W) :- ir_c_const_obj(E, W), !.
ir_c_const_place(id(N), const_data_member(N, F)) :- catch(ccl_type_of(id(N), T), _, fail), T \== unknown, ir_const_member_of(T, F), !.
ir_c_const_place(E, read_only) :- \+ E = id(_), catch(ccl_type_of(E, T), _, fail), T \== unknown, ir_top_const(T), !.
ir_c_const_obj(id(N), const_var(N, A)) :- !, catch(ccl_type_of(id(N), T), _, fail), T \== unknown, ir_top_const(T), ir_type_aka(T, A).
ir_c_const_obj(member(X, F), W) :- !, ( ir_member_decl_type(X, F, MT), ir_top_const(MT) -> ir_type_aka(MT, A), W = const_member(F, A) ; ir_c_const_obj(X, W) ).
ir_c_const_obj(arrow(P, F), W) :- !,
    (   ir_member_decl_type(deref(P), F, MT), ir_top_const(MT) -> ir_type_aka(MT, A), W = const_member(F, A)
    ;   ir_pointee_const(P), ( P = id(N), catch(ccl_type_of(P, PT), _, fail) -> ir_type_aka(PT, A), W = const_var(N, A) ; W = read_only ) ).
ir_c_const_obj(index(A, _), W) :- !, catch(ccl_type_of(A, AT), _, fail), catch(ccl_resolve_type(AT, RA), _, fail),
    ( RA = arr(_, _) -> ir_c_const_obj(A, W) ; ir_pointee_const(A), W = read_only ).
ir_c_const_obj(deref(P), read_only) :- !, ir_pointee_const(P).
ir_top_const(T) :- catch(ccl_resolve_type(T, R), _, fail), ( R = base(Q, _) -> memberchk(const, Q) ; R = ptr(Q, _) -> memberchk(const, Q) ; R = arr(_, E) -> ir_top_const(E) ), !.
ir_pointee_const(P) :- catch(ccl_type_of(P, PT), _, fail), PT \== unknown, catch(ccl_resolve_type(PT, R), _, fail), ( R = ptr(_, E) ; R = arr(_, E) ), ir_top_const(E), !.
ir_member_decl_type(X, F, MT) :- catch(ccl_type_of(X, XT), _, fail), XT \== unknown, catch(ccl_members_of(XT, Ms), _, fail), memberchk(member(MT, F, _), Ms).
ir_const_member_of(T, F) :- catch(ccl_resolve_type(T, R), _, fail), R \= ptr(_, _), R \= arr(_, _), catch(ccl_members_of(R, Ms), _, fail), member(member(MT, F, _), Ms), atom(F), ir_top_const(MT), !.
%% a compound assignment's new value from the left operand's Cur and the right operand's value, of the left operand's type
ir_assign_new(BinOp, LT, LL, RV0, RT, RL, Cur, V) :- ir_binary_operands(BinOp, LT, LT, LL, RT, RT, RL),   % a compound assignment's pair (1.6.1)
    ir_binary_v(BinOp, Cur, LT, LL, RV0, RT, RL, V0, T0, L0), ir_convert(V0, T0, L0, LT, LL, V).
ir_scalar_referent(RT) :- catch(ccl_resolve_type(RT, R), _, fail), ( R = ptr(_, _) ; ccl_is_arith(R) ), !.   % an arithmetic, enumeration or pointer referent (0.201)
ir_fp_class('__builtin_isnan'). ir_fp_class('__builtin_isinf'). ir_fp_class('__builtin_isinf_sign'). ir_fp_class('__builtin_isfinite'). ir_fp_class('__builtin_signbit'). ir_fp_class('__builtin_isnormal').
ir_fp_class('__builtin_issubnormal'). ir_fp_class('__builtin_iszero'). ir_fp_class('__builtin_issignaling').   % LLVM's `llvm.is.fpclass' (1.6.81, below)
ir_fp_class_('__builtin_isnan', X, L, V) :- ir_fresh(C), ir_ins([C, ' = fcmp uno ', L, ' ', X, ', ', X]), ir_fresh(V), ir_ins([V, ' = zext i1 ', C, ' to i32']).
ir_fp_class_('__builtin_isinf', X, L, V) :- ir_fp_inf(X, L, P, N), ir_fresh(C), ir_ins([C, ' = or i1 ', P, ', ', N]), ir_fresh(V), ir_ins([V, ' = zext i1 ', C, ' to i32']).
ir_fp_class_('__builtin_isinf_sign', X, L, V) :- ir_fp_inf(X, L, P, N), ir_fresh(A), ir_ins([A, ' = zext i1 ', P, ' to i32']), ir_fresh(B), ir_ins([B, ' = zext i1 ', N, ' to i32']), ir_fresh(V), ir_ins([V, ' = sub i32 ', A, ', ', B]).
ir_fp_class_('__builtin_isfinite', X, L, V) :- ir_fp_inf(X, L, P, N), ir_fresh(O), ir_ins([O, ' = fcmp ord ', L, ' ', X, ', ', X]), ir_fresh(I), ir_ins([I, ' = or i1 ', P, ', ', N]), ir_fresh(NI), ir_ins([NI, ' = xor i1 ', I, ', true']), ir_fresh(C), ir_ins([C, ' = and i1 ', O, ', ', NI]), ir_fresh(V), ir_ins([V, ' = zext i1 ', C, ' to i32']).
ir_fp_class_('__builtin_isnormal', X, L, V) :- ir_fp_class_('__builtin_isfinite', X, L, F), ( L == float -> Min = '0x3810000000000000' ; L == x86_fp80 -> Min = '0xK00018000000000000000' ; L == fp128 -> Min = '0xL00000000000000000001000000000000' ; Min = '0x0010000000000000' ),   % finite, and no smaller than the least normal
    ir_fresh(Ab), ir_ins([Ab, ' = call ', L, ' @llvm.fabs.', L, '(', L, ' ', X, ')']), atomic_list_concat(['declare ', L, ' @llvm.fabs.', L, '(', L, ')'], D), atomic_list_concat(['llvm.fabs.', L], IN), ir_note_extern(IN, raw(D)),
    ir_fresh(G), ir_ins([G, ' = fcmp oge ', L, ' ', Ab, ', ', Min]), ir_fresh(Gi), ir_ins([Gi, ' = zext i1 ', G, ' to i32']), ir_fresh(V), ir_ins([V, ' = and i32 ', F, ', ', Gi]).
ir_fp_class_('__builtin_signbit', X, L, V) :- ( L == float -> IL = i32, Sh = 31 ; L == x86_fp80 -> IL = i80, Sh = 79 ; L == fp128 -> IL = i128, Sh = 127 ; IL = i64, Sh = 63 ), ir_fresh(B), ir_ins([B, ' = bitcast ', L, ' ', X, ' to ', IL]), ir_fresh(S), ir_ins([S, ' = lshr ', IL, ' ', B, ', ', Sh]), ( IL == i32 -> V = S ; ir_fresh(V), ir_ins([V, ' = trunc ', IL, ' ', S, ' to i32']) ).
ir_fp_class_(B, X, L, V) :- memberchk(B-M, ['__builtin_issubnormal'-144, '__builtin_iszero'-96, '__builtin_issignaling'-1]), !, ir_fp_test(X, L, M, C), ir_fresh(V), ir_ins([V, ' = zext i1 ', C, ' to i32']).
ir_fp_inf(X, L, P, N) :- ir_fp_infs(L, PI, NI), ir_fresh(P), ir_ins([P, ' = fcmp oeq ', L, ' ', X, ', ', PI]), ir_fresh(N), ir_ins([N, ' = fcmp oeq ', L, ' ', X, ', ', NI]).
ir_fp_infs(x86_fp80, '0xK7FFF8000000000000000', '0xKFFFF8000000000000000') :- !.   % x87's own spelling (0.108)
ir_fp_infs(fp128, '0xL00000000000000007FFF000000000000', '0xL0000000000000000FFFF000000000000') :- !.   % a quad's (0.131)
ir_fp_infs(_, '0x7FF0000000000000', '0xFFF0000000000000').
%% a floating operand of a class test -- an operand of no floating type refused in clang's words, a decimal one brought to a double; LLVM's `llvm.is.fpclass' of a mask (1.6.81): 1 a signaling
%% NaN, 2 a quiet one, 4 -inf, 8 a negative normal, 16 a negative subnormal, 32 -0, 64 +0, 128, 256 and 512 the positive ones
ir_fp_operand(X, V, L) :- ir_expr(X, V0, T0, L0),
    (   ir_fp_ll(L0) -> V = V0, L = L0
    ;   ccl_unref(T0, T1), \+ ( catch(ccl_resolve_type(T1, R), _, fail), ccl_is_decimal(R) ) -> ir_type_aka(T1, S), ir_fail(fp_class_arg(S))   % clang's words (1.6.81)
    ;   ir_convert(V0, T0, L0, base([], [double]), double, V), L = double ).
ir_fp_test(X, L, M, C) :- ir_lib_intrinsic_type(L, S), atomic_list_concat(['llvm.is.fpclass.', S], I), atomic_list_concat(['declare i1 @', I, '(', L, ', i32)'], D),
    ir_note_extern(I, raw(D)), ir_fresh(C), ir_ins([C, ' = call i1 @', I, '(', L, ' ', X, ', i32 ', M, ')']).
%% an elementwise builtin's other operands brought to the first one's type (1.6.81), its intrinsic's suffix and name
ir_elem_args([], _, _, []).
ir_elem_args([E|Es], T, L, [V|Vs]) :- ir_expr(E, V0, T0, L0), ir_builtin_param(E, T0, T), ir_convert(V0, T0, L0, T, L, V), ir_elem_args(Es, T, L, Vs).
%% a typed builtin's operands, clang's words of a pointer for its integer parameter, before the cast that brings them to it, and
%% a builtin's operand of a fixed parameter type (1.6.81): C's words, `incompatible pointer to integer conversion passing ...', and
%% C++'s, `cannot initialize a parameter of type 'unsigned int' with an lvalue of type 'char *''
ir_typed_fits([], _).
ir_typed_fits([E|Es], PT) :- ( catch(ccl_type_of(E, ET0), _, fail), ET0 \== unknown -> ccl_unref(ET0, ET), ir_builtin_param(E, ET, PT) ; true ), ir_typed_fits(Es, PT).
ir_builtin_param(X, XT, PT) :- ir_record_type(XT), !, ir_operand_aka(X, XT, keep, SA), ir_type_aka(PT, SP),   % a record: C's `passing 'struct S' to parameter of
    ( ccl_lang(c) -> ir_fail(site_conversion(passing, SA, SP, none)) ; ir_fail(no_viable_conversion(SA, SP)) ).   % incompatible type 'unsigned int'', C++'s `no viable conversion from 'S' to 'unsigned int''
ir_builtin_param(X, XT, PT) :- ccl_lang(c), !, nb_setval('$ir_arg_note', none), ir_int_ptr_check(passing, X, XT, PT).
ir_builtin_param(X, XT0, PT) :- ccl_unref(XT0, XT), ( ir_int_ptr_clash(X, XT, PT, _) -> ( ir_trap_lvalue(X) -> Cat = lvalue ; Cat = rvalue ), ( Cat == rvalue -> ir_unqual(XT, T1) ; T1 = XT ), ir_type_aka(T1, SA), ir_type_aka(PT, SP), ir_fail(param_mismatch(SP, Cat, SA)) ; true ).
ir_elem_mangle(EL, M) :- ( ir_lib_intrinsic_type(EL, M0) -> M = M0 ; ir_vec_mangle(EL, M) ).
ir_elem_vals([], []).
ir_elem_vals([E|Es], [v(V, T, L)|Vs]) :- ir_expr(E, V, T0, L), ccl_unref(T0, T), ir_elem_vals(Es, Vs).
ir_elem_conv([], _, _, []).
ir_elem_conv([v(V0, T0, L0)|Vs], T, L, [V|Ws]) :- ir_convert(V0, T0, L0, T, L, V), ir_elem_conv(Vs, T, L, Ws).
%% an operand's kind (1.6.81): `1st argument must be a scalar or vector of floating-point types (was 'int')', `... of integer
%% types', `... of signed integer or floating-point types' for abs, `1st argument must be a vector, integer or floating-point type
%% (was 'char *')' for max and min; then the operands of one type, `arguments are of different types ('int' vs 'double')'
ir_elem_kinds(_, [], _).
ir_elem_kinds(K, [T|Ts], N) :- ( ir_elem_scalar(T, E), ir_elem_kind_ok(K, E) -> true ; ir_type_aka(T, S), ir_ordinal(N, O), ( K == minmax -> ir_fail(elementwise_minmax_arg(O, S)) ; ir_elem_kind_words(K, W), ir_fail(elementwise_arg(O, W, S)) ) ),
    N1 is N + 1, ir_elem_kinds(K, Ts, N1).
ir_elem_scalar(T, E) :- catch(ccl_resolve_type(T, R), _, fail), ( catch(ccl_vector_parts(R, _, _, E0), _, fail) -> catch(ccl_resolve_type(E0, E), _, fail) ; E = R ).
ir_elem_kind_ok(fp, E) :- ccl_is_float(E), !.
ir_elem_kind_ok(int, E) :- ccl_is_integer(E), !.
ir_elem_kind_ok(sfp, E) :- ( ccl_is_float(E) ; ccl_is_integer(E), ir_signed(E) ), !.
ir_elem_kind_ok(minmax, E) :- ( ccl_is_float(E) ; ccl_is_integer(E) ), !.
ir_elem_kind_ok(any, _).
ir_elem_kind_words(fp, 'floating-point types').  ir_elem_kind_words(int, 'integer types').  ir_elem_kind_words(sfp, 'signed integer or floating-point types').
ir_elem_same(_, []).
ir_elem_same(T1, [T|Ts]) :- ( ir_elem_text(T1, A), ir_elem_text(T, A) -> ir_elem_same(T1, Ts) ; ir_type_aka(T1, S1), ir_type_aka(T, S2), ir_fail(elementwise_types(S1, S2)) ).
ir_elem_text(T, A) :- catch(ccl_resolve_type(T, R), _, fail), ( R = base(_, S) -> R1 = base([], S) ; R1 = R ), ir_type_text(R1, A).
ir_ordinal(1, '1st').  ir_ordinal(2, '2nd').  ir_ordinal(3, '3rd').
ir_fp_cmp_arith(T) :- catch(ccl_resolve_type(T, R), _, fail), ccl_is_arith(R), !.   % a floating comparison's operand, an arithmetic one (1.6.81)
%% an overflow builtin's operand and its result's pointee, an integer or a bool (1.6.81): `operand argument to overflow builtin
%% must be an integer type ('double' invalid)'
ir_overflow_operand(T) :- ccl_unref(T, T1), ( catch(ccl_resolve_type(T1, R), _, fail), ir_overflow_int(R) -> true ; ir_type_aka(T1, S), ir_fail(overflow_operand_arg(S)) ).
ir_overflow_int(T) :- ( ccl_is_integer(T) ; T = base(_, S), ( memberchk(bool, S) ; memberchk('_Bool', S) ) ), !.
ir_elem_intr(abs, _, EL, I, X, XT) :- !, ( ir_fp_ll(EL) -> I = fabs, X = '', XT = '' ; I = abs, X = ', i1 false', XT = ', i1' ).
ir_elem_intr(I, _, _, I, ', i1 false', ', i1') :- memberchk(I, [ctlz, cttz]), !.
ir_elem_intr(Op, E, EL, I, '', '') :- memberchk(Op, [max, min]), !, ( ir_fp_ll(EL) -> atom_concat(Op, num, I) ; ir_signed(E) -> atom_concat(s, Op, I) ; atom_concat(u, Op, I) ).
ir_elem_intr(I, _, _, I, '', '').
ir_fp_class_args([], []).
ir_fp_class_args([E|Es], [V|Vs]) :- ir_expr(E, V0, T0, L0), ir_convert(V0, T0, L0, base([], [int]), i32, V), ir_fp_class_args(Es, Vs).
ir_dyncast_decl :- ir_note_extern('__dynamic_cast', raw('declare ptr @__dynamic_cast(ptr, ptr, ptr, i64)')).
%% the type_info objects of a chain, the class's first: `__class_type_info' at the root, `__si_class_type_info' over it
ir_rtti_emit(ext(Sym), Sym) :- !, atomic_list_concat(['@', Sym, ' = external constant ptr'], D), ir_note_extern(Sym, raw(D)).
ir_rtti_emit(fund(N), Sym) :- !, ir_rtti_sym('_ZTI', N, Sym), ir_rtti_link(Sym, LK), ir_rtti_string(N, SN), V = '_ZTVN10__cxxabiv123__fundamental_type_infoE',   % A COMPLEX TYPE's (0.179): `_ZTICd', as clang emits it
    atomic_list_concat(['@', Sym, LK, '{ ptr, ptr } { ptr getelementptr inbounds (ptr, ptr @', V, ', i64 2), ptr @', SN, ' }'], D),
    atomic_list_concat(['@', V, ' = external global [0 x ptr]'], DV), ir_note_extern(V, raw(DV)), ir_note_extern(Sym, raw(D)).
ir_rtti_emit(pointer(N, F, P), Sym) :- !, ir_rtti_emit(P, PS), ir_rtti_sym('_ZTI', N, Sym), ir_rtti_link(Sym, LK), ir_rtti_string(N, SN), V = '_ZTVN10__cxxabiv119__pointer_type_infoE',   % ... a pointer to one: __pbase_type_info's flags and pointee
    atomic_list_concat(['@', Sym, LK, '{ ptr, ptr, i32, ptr } { ptr getelementptr inbounds (ptr, ptr @', V, ', i64 2), ptr @', SN, ', i32 ', F, ', ptr @', PS, ' }'], D),
    atomic_list_concat(['@', V, ' = external global [0 x ptr]'], DV), ir_note_extern(V, raw(DV)), ir_note_extern(Sym, raw(D)).
ir_rtti_emit(vmi(N, C, Bs), Sym) :- !, ir_rtti_sym('_ZTI', N, Sym), ir_rtti_link(Sym, LK), ir_rtti_string(N, SN),
    findall(E, ( member(b(Ch, S), Bs), ir_rtti_emit(Ch, BS), ( S == virtual -> F = -6141 ; S = virtual(VO) -> F is VO * 256 + 3 ; ( S == none -> Off = 0 ; ccl_offsetof(base([], [typedef(C)]), id(S), Off) ), F is Off * 256 + 2 ),   % a VIRTUAL base (0.110): public and virtual, its offset the vbase offset's place in the table, -24 (-24 * 256 + 3)
                 atomic_list_concat(['{ ptr, i64 } { ptr @', BS, ', i64 ', F, ' }'], E) ), Es),
    length(Es, NB), atomic_list_concat(Es, ', ', EsT), V = '_ZTVN10__cxxabiv121__vmi_class_type_infoE', ( catch(cpp_diamond_shaped(C), _, fail) -> DF = 2 ; DF = 0 ),   % __diamond_shaped_mask: a virtual base reached through two of the class's bases, as clang sets it (0.163: a holder of one path is none)
    atomic_list_concat(['@', Sym, LK, '{ ptr, ptr, i32, i32, [', NB, ' x { ptr, i64 }] } { ptr getelementptr inbounds (ptr, ptr @', V, ', i64 2), ptr @', SN,
                        ', i32 ', DF, ', i32 ', NB, ', [', NB, ' x { ptr, i64 }] [', EsT, '] }'], D),
    atomic_list_concat(['@', V, ' = external global [0 x ptr]'], DV), ir_note_extern(V, raw(DV)), ir_note_extern(Sym, raw(D)).
ir_rtti_emit([N|Rest], Sym) :- ir_rtti_sym('_ZTI', N, Sym), ir_rtti_link(Sym, LK), ir_rtti_string(N, SN),
    (   Rest == [] -> V = '_ZTVN10__cxxabiv117__class_type_infoE',
        atomic_list_concat(['@', Sym, LK, '{ ptr, ptr } { ptr getelementptr inbounds (ptr, ptr @', V, ', i64 2), ptr @', SN, ' }'], D)
    ;   ir_rtti_emit(Rest, BS), V = '_ZTVN10__cxxabiv120__si_class_type_infoE',
        atomic_list_concat(['@', Sym, LK, '{ ptr, ptr, ptr } { ptr getelementptr inbounds (ptr, ptr @', V, ', i64 2), ptr @', SN, ', ptr @', BS, ' }'], D) ),
    atomic_list_concat(['@', V, ' = external global [0 x ptr]'], DV), ir_note_extern(V, raw(DV)), ir_note_extern(Sym, raw(D)).
%% AN ENUM'S, AN ARRAY'S AND A FUNCTION'S (0.180): the type_info alone, under its kind's table
ir_rtti_emit(simple(K, N), Sym) :- !, ir_rtti_sym('_ZTI', N, Sym), ir_rtti_link(Sym, LK), ir_rtti_string(N, SN), ir_rtti_vtable(K, V),
    atomic_list_concat(['@', Sym, LK, '{ ptr, ptr } { ptr getelementptr inbounds (ptr, ptr @', V, ', i64 2), ptr @', SN, ' }'], D),
    atomic_list_concat(['@', V, ' = external global [0 x ptr]'], DV), ir_note_extern(V, raw(DV)), ir_note_extern(Sym, raw(D)).
%% ... A POINTER TO MEMBER'S: __pbase_type_info's flags and pointee, then the class's own (0.180)
ir_rtti_emit(memptr(N, F, P, C), Sym) :- !, ir_rtti_emit(P, PS), ir_rtti_emit(C, CS), ir_rtti_sym('_ZTI', N, Sym), ir_rtti_link(Sym, LK), ir_rtti_string(N, SN), V = '_ZTVN10__cxxabiv129__pointer_to_member_type_infoE',
    atomic_list_concat(['@', Sym, LK, '{ ptr, ptr, i32, ptr, ptr } { ptr getelementptr inbounds (ptr, ptr @', V, ', i64 2), ptr @', SN, ', i32 ', F, ', ptr @', PS, ', ptr @', CS, ' }'], D),
    atomic_list_concat(['@', V, ' = external global [0 x ptr]'], DV), ir_note_extern(V, raw(DV)), ir_note_extern(Sym, raw(D)).
ir_rtti_vtable(enum, '_ZTVN10__cxxabiv116__enum_type_infoE').
ir_rtti_vtable(array, '_ZTVN10__cxxabiv117__array_type_infoE').
ir_rtti_vtable(function, '_ZTVN10__cxxabiv120__function_type_infoE').
%% THE TYPE INFORMATION OF A TYPE OF AN UNNAMED NAMESPACE IS INTERNAL (0.192), as clang emits it: its name `N12_GLOBAL__N_1...' is every
%% unit's, and linkonce_odr the link kept one unit's for every unit's type of that name; any other is linkonce_odr
ir_rtti_link(Sym, ' = internal constant ') :- sub_atom(Sym, _, _, _, '12_GLOBAL__N_1'), !.
ir_rtti_link(Sym, ' = internal constant ') :- sub_atom(Sym, _, _, _, '$_'), !.   % ... AND OF A TYPE OF NO LINKAGE (0.236): clang's `$_N' and what holds one,
ir_rtti_link(Sym, ' = internal constant ') :- catch('$cpp_nolink'(T), _, fail), sub_atom(Sym, _, _, _, T), !.   % a local class of a function no other unit defines (`Z4mainE1L', `ZL2sfvE1L'): two units' of one name are two types
ir_rtti_link(_, ' = linkonce_odr constant ').
%% the type information's name, `_ZTS<N>': one string a type, linkonce
ir_rtti_string(N, SN) :- ir_rtti_sym('_ZTS', N, SN), ir_rtti_link(SN, LK), ccl_atom_bytes(N, Bs), length(Bs, K), K1 is K + 1, ir_escape(Bs, Esc),
    atomic_list_concat(['@', SN, LK, '[', K1, ' x i8] c"', Esc, '\\00"'], DS), ir_note_extern(SN, raw(DS)).   % its bytes, a name past ASCII's UTF-8 (0.196)
ir_rtti_sym(P, N, Sym) :- atom_concat(P, N, S0), ir_sym_text(S0, Sym).
ir_complex_ll(LL) :- ir_complex_elem(LL, _).
ir_complex_elem('{ double, double }', double).
ir_complex_elem('{ x86_fp80, x86_fp80 }', x86_fp80).   % a complex long double (0.108)
ir_complex_elem('{ fp128, fp128 }', fp128).           % ... a quad's (0.131)
ir_complex_elem('{ float, float }', float).
ir_complex_elem('{ i64, i64 }', i64).   ir_complex_elem('{ i32, i32 }', i32).   % `_Complex long', `_Complex int' (0.103)
ir_complex_elem('{ i16, i16 }', i16).   ir_complex_elem('{ i8, i8 }', i8).
ir_complex_parts(V, LL, R, I) :- ir_fresh(R), ir_ins([R, ' = extractvalue ', LL, ' ', V, ', 0']), ir_fresh(I), ir_ins([I, ' = extractvalue ', LL, ' ', V, ', 1']).
ir_complex_make(LL, R, I, V) :- ir_complex_elem(LL, EL), ir_fresh(V1), ir_ins([V1, ' = insertvalue ', LL, ' undef, ', EL, ' ', R, ', 0']), ir_fresh(V), ir_ins([V, ' = insertvalue ', LL, ' ', V1, ', ', EL, ' ', I, ', 1']).
ir_fop(Op, EL, A, B, V) :- ir_fresh(V), ir_ins([V, ' = ', Op, ' ', EL, ' ', A, ', ', B]).
ir_complex_op('+', _, EL, Ar, Ai, Br, Bi, Rr, Ri) :- ( ir_fp_ll(EL) -> Op = fadd ; Op = add ), ir_fop(Op, EL, Ar, Br, Rr), ir_fop(Op, EL, Ai, Bi, Ri).
ir_complex_op('-', _, EL, Ar, Ai, Br, Bi, Rr, Ri) :- ( ir_fp_ll(EL) -> Op = fsub ; Op = sub ), ir_fop(Op, EL, Ar, Br, Rr), ir_fop(Op, EL, Ai, Bi, Ri).
%% AN INTEGER COMPLEX MULTIPLIES AND DIVIDES BY THE TEXTBOOK FORMULAS (0.103), as clang does for `_Complex int' -- no
%% runtime helper, no infinities to recover: (a + bi)(c + di) = (ac - bd) + (ad + bc)i, and the quotient's components
%% are (ac + bd) / (cc + dd) and (bc - ad) / (cc + dd), each an integer division of the real type's signedness
ir_complex_op('*', _, EL, Ar, Ai, Br, Bi, Rr, Ri) :- \+ ir_fp_ll(EL), !,
    ir_fop(mul, EL, Ar, Br, AC), ir_fop(mul, EL, Ai, Bi, BD), ir_fop(sub, EL, AC, BD, Rr), ir_fop(mul, EL, Ar, Bi, AD), ir_fop(mul, EL, Ai, Br, BC), ir_fop(add, EL, AD, BC, Ri).
ir_complex_op('/', RT, EL, Ar, Ai, Br, Bi, Rr, Ri) :- \+ ir_fp_ll(EL), !, ( ir_signed(RT) -> D = sdiv ; D = udiv ),
    ir_fop(mul, EL, Br, Br, CC), ir_fop(mul, EL, Bi, Bi, DD), ir_fop(add, EL, CC, DD, Den),
    ir_fop(mul, EL, Ar, Br, AC), ir_fop(mul, EL, Ai, Bi, BD), ir_fop(add, EL, AC, BD, Nr), ir_fop(D, EL, Nr, Den, Rr),
    ir_fop(mul, EL, Ai, Br, BC), ir_fop(mul, EL, Ar, Bi, AD), ir_fop(sub, EL, BC, AD, Ni), ir_fop(D, EL, Ni, Den, Ri).
%% ANNEX G's MULTIPLICATION AND DIVISION are the C runtime's own (0.101): `__muldc3' and `__divdc3' (`__mulsc3',
%% `__divsc3' for a complex float), which recover the infinities the textbook formulas turn into NaNs and which
%% clang calls at every `*' and `/' of two complex values -- libgcc's and compiler-rt's alike, linked by cc. A
%% complex double comes back as two SSE eightbytes, `{ double, double }'; a complex float as one, `<2 x float>'.
ir_complex_op('*', _, EL, Ar, Ai, Br, Bi, Rr, Ri) :- !, ir_complex_rt(mul, EL, Ar, Ai, Br, Bi, Rr, Ri).
ir_complex_op('/', _, EL, Ar, Ai, Br, Bi, Rr, Ri) :- !, ir_complex_rt(div, EL, Ar, Ai, Br, Bi, Rr, Ri).
ir_complex_rt(Op, double, Ar, Ai, Br, Bi, Rr, Ri) :- !, atomic_list_concat(['__', Op, 'dc3'], F), atomic_list_concat(['declare { double, double } @', F, '(double, double, double, double)'], D), ir_note_extern(F, raw(D)),
    ir_fresh(V), ir_ins([V, ' = call { double, double } @', F, '(double ', Ar, ', double ', Ai, ', double ', Br, ', double ', Bi, ')']), ir_complex_parts(V, '{ double, double }', Rr, Ri).
ir_complex_rt(Op, x86_fp80, Ar, Ai, Br, Bi, Rr, Ri) :- !, atomic_list_concat(['__', Op, 'xc3'], F), atomic_list_concat(['declare { x86_fp80, x86_fp80 } @', F, '(x86_fp80, x86_fp80, x86_fp80, x86_fp80)'], D), ir_note_extern(F, raw(D)),   % a complex long double's product and quotient: __mulxc3, __divxc3, returned on the x87 stack (0.108)
    ir_fresh(V), ir_ins([V, ' = call { x86_fp80, x86_fp80 } @', F, '(x86_fp80 ', Ar, ', x86_fp80 ', Ai, ', x86_fp80 ', Br, ', x86_fp80 ', Bi, ')']), ir_complex_parts(V, '{ x86_fp80, x86_fp80 }', Rr, Ri).
ir_complex_rt(Op, fp128, Ar, Ai, Br, Bi, Rr, Ri) :- !, atomic_list_concat(['__', Op, 'tc3'], F), atomic_list_concat(['declare { fp128, fp128 } @', F, '(fp128, fp128, fp128, fp128)'], D), ir_note_extern(F, raw(D)),   % a quad complex: libgcc's __multc3, __divtc3 (0.131)
    ir_fresh(V), ir_ins([V, ' = call { fp128, fp128 } @', F, '(fp128 ', Ar, ', fp128 ', Ai, ', fp128 ', Br, ', fp128 ', Bi, ')']), ir_complex_parts(V, '{ fp128, fp128 }', Rr, Ri).
ir_complex_rt(Op, float, Ar, Ai, Br, Bi, Rr, Ri) :- ir_arch(aapcs), !, atomic_list_concat(['__', Op, 'sc3'], F), atomic_list_concat(['declare { float, float } @', F, '(float, float, float, float)'], D), ir_note_extern(F, raw(D)),   % AAPCS64 returns a complex float as an HFA, s0 and s1 (0.131)
    ir_fresh(V), ir_ins([V, ' = call { float, float } @', F, '(float ', Ar, ', float ', Ai, ', float ', Br, ', float ', Bi, ')']), ir_complex_parts(V, '{ float, float }', Rr, Ri).
ir_complex_rt(Op, float, Ar, Ai, Br, Bi, Rr, Ri) :- atomic_list_concat(['__', Op, 'sc3'], F), atomic_list_concat(['declare <2 x float> @', F, '(float, float, float, float)'], D), ir_note_extern(F, raw(D)),
    ir_fresh(V), ir_ins([V, ' = call <2 x float> @', F, '(float ', Ar, ', float ', Ai, ', float ', Br, ', float ', Bi, ')']),
    ir_fresh(Rr), ir_ins([Rr, ' = extractelement <2 x float> ', V, ', i32 0']), ir_fresh(Ri), ir_ins([Ri, ' = extractelement <2 x float> ', V, ', i32 1']).
ir_has_own_fields(T) :- ccl_members_of(T, Ms), member(member(MT, _, _), Ms), ( ck_own_type(MT) ; ccl_resolve_type(MT, MT1), MT1 = base(_, [struct(_, _)]), ir_has_own_fields(MT1) ), !.
ir_null_own_fields(Addr, T) :-
    ccl_members_of(T, Ms),
    forall(( member(member(MT, N, _), Ms), N \== anon ),
           (   ck_own_type(MT), ccl_resolve_type(MT, ptr(_, _)) -> ir_member_slot(Addr, T, N, Slot, _), ir_slot_addr(Slot, A), ir_ins(['store ptr null, ptr ', A])
           ;   ccl_resolve_type(MT, MT1), MT1 = base(_, [struct(_, _)]), ir_has_own_fields(MT1) -> ir_member_slot(Addr, T, N, Slot, _), ir_slot_addr(Slot, A), ir_null_own_fields(A, MT1)
           ;   true )).
%% WHAT A MOVE LEAVES BEHIND: the own fields null; in C, an object of a type that has a drop all zero, the empty object
%% that its declaration with no initializer makes, so that its drop at the scope's end frees nothing and its plain
%% fields say it is empty (0.262; library(ccl_syntax)'s autodrop)
ir_moved_behind(Addr, T, LL) :- \+ ccl_lang(cpp), ck_type_drop(T, _), !, ir_ins(['store ', LL, ' zeroinitializer, ptr ', Addr]).
ir_moved_behind(Addr, T, _) :- ir_null_own_fields(Addr, T).
%% the LLVM type of a loaded value: an array decays to its address
ir_value_ll(LT, LL) :- ( sub_atom(LT, 0, 1, _, '[') -> LL = ptr ; LL = LT ).
ir_fp_ll(double). ir_fp_ll(float). ir_fp_ll(half). ir_fp_ll(x86_fp80). ir_fp_ll(fp128).   % fp128: Linux aarch64's long double (0.131); a decimal's carrier is taken apart by its C type first
ir_fp_wider(double, float). ir_fp_wider(double, half). ir_fp_wider(float, half).
ir_fp_wider(x86_fp80, double). ir_fp_wider(x86_fp80, float). ir_fp_wider(x86_fp80, half).
ir_fp_wider(fp128, double). ir_fp_wider(fp128, float). ir_fp_wider(fp128, half). ir_fp_wider(fp128, x86_fp80).   % GNU's quad beside x86's long double (1.6.96)

%% the label of the block the last instruction went into (for phis)
ir_cur_label(L) :- nb_getval('$ir_body', B), ir_last_label(B, L).
ir_last_label([Line|T], L) :- ( sub_atom(Line, _, 1, 0, ':'), \+ sub_atom(Line, 0, 1, _, ' ') -> sub_atom(Line, 0, _, 1, L) ; ir_last_label(T, L) ).
ir_last_label([], entry).
%% AN ARM THAT DOES NOT REACH ITS JOIN (1.6.10): a trap or `__builtin_unreachable()' ends the arm's block, which then branches
%% nowhere, and the join's phi lists only the blocks that branch to it (ir_arm_join/3 ends an arm by its terminator and answers
%% its value and block, or `none'; ir_phi/3): `x ? 5 : (__builtin_trap(), 7)', `(__builtin_trap(), 0) && y' named the dead
%% arm's block, and LLVM refused the text, `PHINode should have one entry for each predecessor of its parent basic block'. Of
%% one arm that reaches the join, the value is that arm's; of none, `poison', in a block that nothing reaches
ir_arm_join(V, Term, In) :- ( ir_terminated(yes) -> In = none ; ir_cur_label(L), ir_end(Term), In = in(V, L) ).
ir_one_void_arm(A, B, Side, OT) :- catch(ccl_type_of(A, TA), _, fail), catch(ccl_type_of(B, TB), _, fail), TA \== unknown, TB \== unknown,
    (   ccl_void_typed(TA), \+ ccl_void_typed(TB) -> Side = left, OT = TB
    ;   ccl_void_typed(TB), \+ ccl_void_typed(TA) -> Side = right, OT = TA ).
ir_phi(LL, Ins, V) :- ir_live_ins(Ins, Live),
    (   Live == [] -> V = poison
    ;   Live = [in(X, _)] -> V = X
    ;   ir_phi_parts(Live, Ps), atomic_list_concat(Ps, ', ', PT), ir_fresh(V), ir_ins([V, ' = phi ', LL, ' ', PT]) ).
ir_live_ins([], []).
ir_live_ins([I|Is], Ls) :- ( I == none -> Ls = Ls1 ; Ls = [I|Ls1] ), ir_live_ins(Is, Ls1).
ir_phi_parts([], []).
ir_phi_parts([in(X, L)|Is], [P|Ps]) :- atomic_list_concat(['[ ', X, ', %', L, ' ]'], P), ir_phi_parts(Is, Ps).

ir_load_or_decay(Addr, T, V) :- ir_type(T, LL), ir_load_or_decay(Addr, T, LL, V).
%% A FUNCTION DESIGNATOR'S VALUE IS ITS ADDRESS (1.6.57; C17 6.3.2.1/4, [conv.func]): `(*p)(3)' over `int (*p)(int)' loaded
%% from the function's code and called what it read, and `(*getp(1))(2)' so; the call of `*p' calls p
ir_load_or_decay(Addr, T, _, Addr) :- catch(ccl_resolve_type(T, fn(_, _, _)), _, fail), !.
ir_load_or_decay(Addr, T, LL, V) :-
    ( ccl_resolve_type(T, arr(_, _)) -> V = Addr ; ir_fresh(V), ir_load_op(T, Ld), ( ir_ualign_q(T, K) -> ir_ins([V, Ld, LL, ', ptr ', Addr, ', align ', K]) ; ir_ins([V, Ld, LL, ', ptr ', Addr]) ) ).   % a member where its place is below its alignment (0.203)
ir_load_op(T, Op) :- ( ir_volatile_q(T) -> Op = ' = load volatile ' ; Op = ' = load ' ).   % a volatile object's load (0.201, ir_volatile_q/1)

ir_expr_i1(bin(Op, A, B), C) :-
    ir_warn_mark(M0), ir_expr(A, VA, TA, LA), ir_warn_mark(M1), ir_expr(B, VB, TB, LB), ir_warn_mark(M2), ir_cmp_warn(Op, A, TA, B, TB), ir_ca_blocks([M0, M1, M2], keep),
    ( ( ir_vec_ll(LA) ; ir_vec_ll(LB) ) -> ir_fail(vector_condition(Op)) ; ir_cmp_values(Op, VA, TA, LA, VB, TB, LB, C) ).   % a vector's comparison is no truth value (0.162)
%% C'S POINTER COMPARED WITH AN INTEGER (1.6.105; C17 6.5.9/2 and 6.5.8/2, constraints that clang takes with a warning): an integer that
%% is no null pointer constant beside a pointer, an array or a function -- each named by its pointer, the operands in their order --
%% is `comparison between pointer and integer ('int *' and 'int') [-Wpointer-integer-compare]', and `<', `>', `<=' and `>=' are
%% `ordered comparison between pointer and integer (...)', which no group names; a character constant zero is `comparing a pointer
%% to a null character constant; did you mean to compare to (void *)0? [-Wpointer-compare]'. Each was compared with no word
ir_cmp_warn(Op, A, _, B, _) :- memberchk(Op, ['==', '!=', '<', '>', '<=', '>=']), ir_lnot_warn(Op, A, B), fail.   % a logical not on its left (1.6.123), said first, as clang's CheckCompareOperands says it
ir_cmp_warn(Op, A, TA, B, TB) :- ir_cmp_more(Op, A, TA, B, TB), fail.
%% ... A COMPARISON AGAINST A STRING LITERAL, AND C'S COMPARISON OF TWO POINTERS TO OTHER TYPES (1.6.123; clang's -Wstring-compare and
%% -Wcompare-distinct-pointer-types; C17 6.5.8/2 and 6.5.9/2): an operand that is a string literal, through casts, beside one that
%% is no null pointer constant is `result of comparison against a string literal is unspecified (use an explicit string
%% comparison function instead)'; two pointers whose types have no composite but a pointer to void (ccl_cond_pointers/3), or two
%% pointers to functions of other types, neither a pointer to void and neither a null pointer constant, are `comparison of
%% distinct pointer types ('int *' and 'long *')', an array by its pointer. C++ refuses the second (1.6.68). Each compared silently
ir_cmp_warn(Op, A, _, B, _) :- memberchk(Op, ['==', '!=', '<', '>', '<=', '>=']), ( ( ir_str_operand(A), \+ ir_null_operand(B) ; ir_str_operand(B), \+ ir_null_operand(A) ) -> ir_warn(str_cmp) ; true ), fail.
ir_cmp_warn(Op, A, TA, B, TB) :- ccl_lang(c), memberchk(Op, ['==', '!=', '<', '>', '<=', '>=']),
    catch(( ir_cmp_ptrish(TA, PA), ir_cmp_ptrish(TB, PB), ir_ptr_distinct(PA, PB), ir_type_aka(PA, SA), ir_type_aka(PB, SB) ), _, fail), ir_warn(ptr_distinct(SA, SB)), fail.
ir_cmp_warn(Op, A, TA, B, TB) :- ccl_lang(c), memberchk(Op, ['==', '!=', '<', '>', '<=', '>=']), catch(ir_cmp_pair(A, TA, B, TB, W), _, fail), !, ir_cmp_words(Op, W, What), ir_warn(What).
ir_cmp_warn(_, _, _, _, _).
ir_cmp_pair(A, TA, B, TB, W) :-
    (   ir_cmp_ptrish(TA, PA), ir_cmp_int(TB) -> I = B, ir_type_aka(PA, SA), ir_type_aka(TB, SB)
    ;   ir_cmp_ptrish(TB, PB), ir_cmp_int(TA) -> I = A, ir_type_aka(TA, SA), ir_type_aka(PB, SB) ),
    (   I = chr(0) -> W = null_char
    ;   catch(ccl_const_eval(I, V), _, fail), V == 0 -> fail
    ;   W = pair(SA, SB) ).
ir_cmp_ptrish(T, P) :- ccl_resolve_type(T, R), ( R = ptr(_, _) -> P = T ; R = arr(_, E) -> P = ptr([], E) ; R = fn(_, _, _) -> P = ptr([], T) ).
ir_cmp_int(T) :- ccl_resolve_type(T, R), \+ R = ptr(_, _), \+ R = arr(_, _), \+ R = fn(_, _, _), ccl_is_integer(R).
ir_str_operand(E) :- nonvar(E), ( E = str(_) -> true ; E = cast(_, X) -> ir_str_operand(X) ).
ir_ptr_distinct(PA, PB) :- \+ ccl_void_ptr_quals(PA, _), \+ ccl_void_ptr_quals(PB, _),
    (   ir_fn_pointee(PA, FA), ir_fn_pointee(PB, FB) -> \+ catch(( ccl_type_canon(FA, K), ccl_type_canon(FB, K) ), _, fail)
    ;   catch(( ccl_cond_pointers(PA, PB, T0), T0 == ptr([], base([], [void])) ), _, fail) ).
ir_cmp_words(_, null_char, ptr_null_char) :- !.
ir_cmp_words(Op, pair(A, B), ptr_int_cmp(K, A, B)) :- ( memberchk(Op, ['==', '!=']) -> K = equality ; K = ordered ).
%% ... AND A COMPARISON WHOSE RESULT ITS OPERANDS FIX (1.6.107; clang's -Wtautological-compare, -Wtautological-pointer-compare and
%% -Wtautological-constant-out-of-range-compare): an operand compared with itself -- a name, a member, an element by the same index,
%% no floating one -- is `self-comparison always evaluates to true'; an array, a function or a name's address compared with a null
%% pointer `comparison of array 'a' equal to a null pointer is always false', a function's with clang's two notes; and a constant
%% that the other operand's type does not hold, in the comparison's type, `result of comparison of constant 256 with expression
%% of type 'unsigned char' is always false', which clang holds to the body's end. Each was compared with no word
ir_cmp_more(Op, A, TA, B, TB) :- ir_enum_cmp_warn(Op, A, B), ( ir_self_cmp_warn(Op, A, TA, B) -> true ; ir_null_cmp_warn(Op, A, B) -> true ; ir_range_cmp_warn(Op, A, TA, B, TB) -> true ; true ).
%% ... AND A COMPARISON OF TWO ENUMERATION TYPES (1.6.109; clang's -Wenum-compare): an operand of one enumeration -- a name, a member,
%% a cast, an enumerator of a named enum -- beside one of another is `comparison of different enumeration types ('enum A' and 'enum
%% B')', each by its type as written, `'TA' (aka 'enum A')', an enumerator by its enum, `'enum A'' in C and `'A'' in C++; a cast to an
%% integer none. It compared with no word
ir_enum_cmp_warn(Op, A, B) :- memberchk(Op, ['==', '!=', '<', '>', '<=', '>=']), ir_enum_side(A, KA, SA), ir_enum_side(B, KB, SB), KA \== KB, !, ir_warn(enum_cmp(SA, SB)).
ir_enum_cmp_warn(_, _, _).
ir_enum_side(id(N), K, S) :- atom(N), nb_current('$ccl_enums', L), ccl_enumerator_tag(N, L, Tag), atom(Tag), Tag \== anon, !, ( ccl_lang(cpp) -> S = Tag ; atom_concat('enum ', Tag, S) ),
    ( catch(( ccl_typedef_of(Tag, TT), ccl_resolve_type(TT, base(_, [enum(anon, Ms)])) ), _, fail) -> K = Ms ; K = Tag ).   % a typedef's unnamed enum by its members (1.6.111): `a == A1' of `AT a' compares one enumeration
ir_enum_side(id(N), Ms, S) :- atom(N), nb_current('$ccl_enums', L), memberchk('$ta'(N)-TD, L), catch(( ccl_typedef_of(TD, T), ccl_resolve_type(T, base(_, [enum(anon, Ms)])) ), _, fail), !, ir_type_aka(base([], [typedef(TD)]), S).   % C's enumerator of an unnamed enum by the typedef that names it, `'AT'' (1.6.111)
ir_enum_side(X, K, S) :- catch(( ccl_type_of(X, T), T \== unknown, ccl_resolve_type(T, base(_, [E])) ), _, fail), compound(E), E = enum(Tag, Ms), !, ( atom(Tag), Tag \== anon -> K = Tag ; K = Ms ), ir_type_aka(T, S).
ir_self_cmp_warn(Op, A, TA, B) :- memberchk(Op-R, ['=='-true, '<='-true, '>='-true, '!='-false, '<'-false, '>'-false]), ir_same_operand(A, B),
    \+ catch(ccl_const_eval(A, _), _, fail), catch(( ccl_resolve_type(TA, RT), \+ ccl_is_float(RT), \+ ccl_is_complex(RT) ), _, fail), !, ir_warn(self_cmp(R)).
ir_same_operand(id(N), id(M)) :- atom(N), N == M, !.
ir_same_operand(this, this) :- !.
ir_same_operand(member(X, F), member(Y, G)) :- atom(F), F == G, !, ir_same_operand(X, Y).
ir_same_operand(arrow(X, F), arrow(Y, G)) :- atom(F), F == G, !, ir_same_operand(X, Y).
ir_same_operand(index(X, I), index(Y, J)) :- !, ir_same_operand(X, Y), ( ir_same_operand(I, J) -> true ; ground(I), I == J, catch(ccl_const_eval(I, _), _, fail) ).
ir_null_cmp_warn(Op, A, B) :- memberchk(Op, ['==', '!=']), ( ir_null_operand(B), X = A ; ir_null_operand(A), X = B ), ir_never_null(X, K, N), !,
    ( Op == '==' -> R = false ; R = true ), ir_warn(null_cmp(K, N, Op, R)).
ir_null_operand(E) :- ( E == nullptr -> true ; catch(ir_null_ptr_const(E), _, fail) ).
%% ... an operand that no null pointer is: an array, a function, a name's address
ir_never_null(id(N), K, N) :- atom(N), catch(( ccl_type_of(id(N), T), ccl_resolve_type(T, R) ), _, fail), ( R = arr(_, _) -> K = array ; R = fn(_, _, _) -> K = function ), \+ ir_never_null_weak(T, R), !.
ir_never_null(addr(id(N)), address, N) :- atom(N), catch(( ccl_type_of(id(N), T), T \== unknown ), _, fail), \+ ir_never_null_weak(T, T), !.
ir_never_null_weak(T, R) :- ( catch(ccl_gattr_of(T, weak), _, fail) ; R = fn(Ret, _, _), catch(ccl_gattr_of(Ret, weak), _, fail) ), !.   % GCC's weak may be null (1.6.107's mend)
ir_range_cmp_warn(Op, A, TA, B, TB) :- memberchk(Op, ['==', '!=', '<', '>', '<=', '>=']),
    ( ir_int_const(B, K), \+ ir_int_const(A, _) -> E = A, ET = TA, Side = right, Cst = B ; ir_int_const(A, K), \+ ir_int_const(B, _) -> E = B, ET = TB, Side = left, Cst = A ),
    catch(( ccl_resolve_type(ET, RE), ccl_is_integer(RE), ir_int_range(RE, Lo, Hi), ccl_usual(TA, TB, CT0), ccl_resolve_type(CT0, CT), ccl_is_integer(CT), ir_wrap_to(K, CT, KC) ), _, fail),
    \+ ( Lo < 0, \+ ir_signed(CT) ),   % A SIGNED OPERAND IN AN UNSIGNED COMPARISON holds every value of it, as clang's PromotedRange has it (1.6.111): `i < 4294967295u' said its words
    ( KC > Hi -> Out = above ; KC < Lo -> Out = below ), !, ir_range_result(Op, Side, Out, R), ( ccl_lang(cpp), RE = base(_, [enum(_, _)]), catch(ccl_type_of(E, ST), _, fail), ST \== unknown -> ir_type_aka(ST, S) ; ir_type_aka(ET, S) ),   % C++'s enum as written, `'Y'' (1.6.111)
    ir_range_const_text(Cst, K, KT), ir_warn(range_cmp(KT, S, R)).
%% ... AN ENUMERATOR CONSTANT BY ITS NAME AND ITS VALUE (1.6.111), as clang says it: `result of comparison of constant 'E1' (300) with
%% expression of type 'unsigned char' is always false'; it said the value alone
ir_range_const_text(id(N), K, T) :- atom(N), nb_current('$ccl_enums', L), memberchk(N-_, L), !, ir_bare_name(N, M), format(atom(T), '\'~w\' (~w)', [M, K]).
ir_range_const_text(_, K, K).
ir_bare_name(N, M) :- ( sub_atom(N, B, 2, _, '::'), \+ ( sub_atom(N, B2, 2, _, '::'), B2 > B ) -> B1 is B + 2, sub_atom(N, B1, _, 0, M) ; M = N ).
ir_int_const(E, K) :- catch(ccl_const_eval(E, K), _, fail), integer(K).
ir_int_range(base(_, S), 0, 1) :- ( memberchk(bool, S) ; memberchk('_Bool', S) ), !.
ir_int_range(base(_, [E]), Lo, Hi) :- ccl_lang(cpp), compound(E), catch(ccl_enum_spec_members(E, Ms), _, fail), is_list(Ms), \+ memberchk(enum_base(_), Ms),
    ir_enum_bits(Ms, P, Ng), !, ( Ng =:= 0 -> B = P, B < 64, Lo = 0, Hi is (1 << B) - 1 ; B is max(P + 1, Ng), B < 64, Lo is -(1 << (B - 1)), Hi is (1 << (B - 1)) - 1 ).
ir_int_range(R, Lo, Hi) :- ccl_size_align(R, Sz, _), N is Sz * 8, N < 64, ( ir_signed(R) -> Lo is -(1 << (N - 1)), Hi is (1 << (N - 1)) - 1 ; Lo = 0, Hi is (1 << N) - 1 ).
%% AN ENUMERATOR'S VALUE IN ITS TYPE: C's of an enum past an int its enum's (1.6.110), and C++'s of an enum that promotes to no
%% int its enum's too (1.6.111; [dcl.enum]/5): `V1 > -1' of `enum V { V0 = 5, V1 = 0xFFFFFFFF }' compares in the unsigned int and
%% is false, as clang has it, where the literal 4294967295 was a long and the answer true
ir_enumerator_typed(N, ET) :- catch(ccl_type_of(id(N), ET), _, fail), ET \== unknown, ET \= base([], [int]),
    ( ccl_lang(c) -> true ; catch(( ccl_promote(ET, P), P \= base([], [int]) ), _, fail) ), !.
%% C++'S ENUM OF NO FIXED TYPE BY ITS BITS (1.6.111; [dcl.enum]/8, clang's IntRange::forValueOfCanonicalType): with no negative
%% value its values' bits, at least one, unsigned; with one the larger of the positive bits and one and of the negative ones,
%% signed -- `y > 5' of `enum Y { Y0, Y1, Y2 }' is `result of comparison of constant 5 with expression of type 'Y' is always
%% false', which the int's range said not
ir_enum_bits(Ms, P, Ng) :- findall(X, ( member(enumerator(N, _), Ms), catch(ccl_enum_value(N, X), _, fail) ), Xs), Xs \== [], forall(member(X, Xs), integer(X)),
    foldl(ir_enum_bits_, Xs, 0-0, P0-Ng), ( P0 =:= 0, Ng =:= 0 -> P = 1 ; P = P0 ).
ir_enum_bits_(X, P0-N0, P-N) :- ( X >= 0 -> ir_bit_length(X, B), P is max(P0, max(B, 1)), N = N0 ; Y is -X - 1, ir_bit_length(Y, B0), B is B0 + 1, N is max(N0, B), P = P0 ).
%% ... the result of `E Op K' where K stands above or below every value of E, the constant on the left mirrored
ir_range_result(Op0, Side, Out, R) :- ( Side == left -> memberchk(Op0-Op, ['<'-'>', '>'-'<', '<='-'>=', '>='-'<=', '=='-'==', '!='-'!=']) ; Op = Op0 ),
    ( Out == above -> memberchk(Op-R, ['<'-true, '<='-true, '>'-false, '>='-false, '=='-false, '!='-true]) ; memberchk(Op-R, ['<'-false, '<='-false, '>'-true, '>='-true, '=='-false, '!='-true]) ), !.
%% A CONSTANT FOR A LOGICAL OPERATOR'S RIGHT OPERAND (1.6.107; clang's -Wconstant-logical-operand): over an integer that is no
%% bool, `x && 2' is `use of logical '&&' with constant operand' with clang's notes, C's where the constant is neither 0 nor 1,
%% C++'s for any constant that is no bool and no enumerator
ir_logic_const_warn(Op, A, B) :- catch(( ccl_type_of(A, TA), ccl_resolve_type(TA, RA), ccl_is_integer(RA), \+ ir_bool_type(RA),
      ccl_type_of(B, TB), ccl_resolve_type(TB, RB), ccl_is_integer(RB), \+ ir_bool_type(RB), ccl_const_eval(B, V), integer(V) ), _, fail),
    \+ ( B = id(N), atom(N), nb_current('$ccl_enums', L), memberchk(N-_, L) ),
    ( ccl_lang(cpp) -> true ; V =\= 0, V =\= 1 ), !, ir_warn(logic_const(Op)).
ir_logic_const_warn(_, _, _).
ir_bool_type(base(_, S)) :- ( memberchk(bool, S) ; memberchk('_Bool', S) ), !.
%% AN ADDRESS IN A TRUTH CONTEXT (1.6.107; clang's -Wpointer-bool-conversion): an array, a function or a name's address as a
%% condition, an operand of `!', `&&' or `||', is `address of array 'a' will always evaluate to 'true'', a function's with clang's
%% note
ir_ptr_bool_warn(E) :- ir_never_null(E, K, N), !, ir_warn(ptr_bool(K, N)).
%% two lowered operands compared, the answer an i1
ir_cmp_values(Op, VA, TA, LA, VB, TB, LB, C) :- ir_binary_operands(Op, TA, TA, LA, TB, TB, LB),   % the pair (1.6.14): a void operand, and C's record
    (   memberchk(Op, ['==', '!=']), ( ir_memptr_type(TA) ; ir_memptr_type(TB) ) -> ir_memptr_cmp(Op, VA, TA, LA, VB, TB, LB, C)
    ;   ( LA == ptr ; LB == ptr ) -> ir_to_ptr(VA, TA, LA, PA), ir_to_ptr(VB, TB, LB, PB), ir_icmp(Op, false, ptr, PA, PB, C)
    ;   ccl_usual(TA, TB, T), ccl_decimal_kind(T, K) -> ir_type(T, LL), ir_convert(VA, TA, LA, T, LL, A1), ir_convert(VB, TB, LB, T, LL, B1), ir_dec_cmp(Op, K, LL, A1, B1, C)   % decimals: libgcc's comparisons (0.129)
    ;   ccl_usual(TA, TB, T), ir_type(T, LL), ir_convert(VA, TA, LA, T, LL, A1), ir_convert(VB, TB, LB, T, LL, B1),
        ( ir_fp_ll(LL) -> ir_fcmp(Op, LL, A1, B1, C) ; ( ir_signed(T) -> S = true ; S = false ), ir_icmp(Op, S, LL, A1, B1, C) ) ).
ir_to_ptr(V, T, L, P) :- ( L == ptr -> P = V ; V == 0 -> P = null ; ir_convert(V, T, L, ptr([], base([], [void])), ptr, P) ).
%% TWO POINTERS TO MEMBERS COMPARED ([expr.eq]/4; 0.161): both brought to one member pointer type, the null side's -1 or `{ null, 0 }'
%% (ir_convert/6), a data member's as integers, a member function's as clang's Itanium ABI has it -- equal when the ptrs are and either
%% the ptr is null or the adjs are; ARM's: the ptrs equal and either the adjs are or the ptr is null and neither adj marks a virtual. It
%% compared a pointer with `ptr null' (`p == nullptr' was false for a null p) and two of them had no type at all
ir_memptr_type(T) :- ccl_resolve_type(T, memptr(_, _, _)), !.
ir_memptr_cmp(Op, VA, TA, LA, VB, TB, LB, C) :-
    ( ir_memptr_type(TA) -> T = TA ; T = TB ), ir_type(T, LL), ir_convert(VA, TA, LA, T, LL, A1), ir_convert(VB, TB, LB, T, LL, B1),
    (   LL == i64 -> ir_icmp(Op, false, i64, A1, B1, C)
    ;   ir_memfn_eq(A1, B1, E), ( Op == '==' -> C = E ; ir_fresh(C), ir_ins([C, ' = xor i1 ', E, ', true']) ) ).
ir_memfn_eq(A, B, E) :-
    ir_fresh(PA), ir_ins([PA, ' = extractvalue { ptr, i64 } ', A, ', 0']), ir_fresh(PB), ir_ins([PB, ' = extractvalue { ptr, i64 } ', B, ', 0']),
    ir_fresh(AA), ir_ins([AA, ' = extractvalue { ptr, i64 } ', A, ', 1']), ir_fresh(AB), ir_ins([AB, ' = extractvalue { ptr, i64 } ', B, ', 1']),
    ir_fresh(EP), ir_ins([EP, ' = icmp eq ptr ', PA, ', ', PB]), ir_fresh(EA), ir_ins([EA, ' = icmp eq i64 ', AA, ', ', AB]),
    ir_fresh(NP), ir_ins([NP, ' = icmp eq ptr ', PA, ', null']),
    (   ccl_memptr_arm
    ->  ir_fresh(OR), ir_ins([OR, ' = or i64 ', AA, ', ', AB]), ir_fresh(M), ir_ins([M, ' = and i64 ', OR, ', 1']),
        ir_fresh(NV), ir_ins([NV, ' = icmp eq i64 ', M, ', 0']), ir_fresh(N2), ir_ins([N2, ' = and i1 ', NP, ', ', NV]),
        ir_fresh(R), ir_ins([R, ' = or i1 ', EA, ', ', N2])
    ;   ir_fresh(R), ir_ins([R, ' = or i1 ', NP, ', ', EA]) ),
    ir_fresh(E), ir_ins([E, ' = and i1 ', EP, ', ', R]).
ir_icmp(Op, S, LL, A, B, C) :- ir_icmp_pred(Op, S, P), ir_fresh(C), ir_ins([C, ' = icmp ', P, ' ', LL, ' ', A, ', ', B]).
ir_icmp_pred('==', _, eq). ir_icmp_pred('!=', _, ne).
ir_icmp_pred('<', true, slt). ir_icmp_pred('<', false, ult). ir_icmp_pred('>', true, sgt). ir_icmp_pred('>', false, ugt).
ir_icmp_pred('<=', true, sle). ir_icmp_pred('<=', false, ule). ir_icmp_pred('>=', true, sge). ir_icmp_pred('>=', false, uge).
ir_fcmp(Op, LL, A, B, C) :- ir_fcmp_pred(Op, P), ir_fresh(C), ir_ins([C, ' = fcmp ', P, ' ', LL, ' ', A, ', ', B]).
ir_fcmp_pred('==', oeq). ir_fcmp_pred('!=', une). ir_fcmp_pred('<', olt). ir_fcmp_pred('>', ogt). ir_fcmp_pred('<=', ole). ir_fcmp_pred('>=', oge).

%% a binary arithmetic/bitwise/shift operator over a lowered left operand, and over two lowered operands (ir_binary_v/10,
%% a compound assignment's, whose right operand is evaluated first)
ir_binary(Op, A, VA, TA, LA, B, V, T, LL) :- ir_expr(B, VB, TB, LB),
    ir_operand_shown(A, TA, SA), ir_operand_shown(B, TB, SB), ir_binary_operands(Op, SA, TA, LA, SB, TB, LB), ir_arith_warn(Op, A, TA, B, TB), ir_prec_warn(Op, A, B),
    ir_binary_v(Op, VA, TA, LA, VB, TB, LB, V, T, LL).
%% C'S SHIFT BY A CONSTANT PAST ITS LEFT OPERAND'S WIDTH OR BELOW ZERO, AND C'S INTEGER DIVISION BY A CONSTANT ZERO (1.6.105; C17 6.5.7/3
%% and 6.5.5/5, undefined behaviour that clang warns of): `shift count >= width of type [-Wshift-count-overflow]', the promoted
%% left operand's width, `shift count is negative [-Wshift-count-negative]', `division by zero is undefined [-Wdivision-by-zero]'
%% and `remainder by zero is undefined', a compound assignment's too; each built with no word. A floating division is none
ir_arith_warn(Op, A, TA, B, TB) :- catch(( ccl_resolve_type(TA, RA), ccl_resolve_type(TB, RB), ir_arith_warn_kind(Op, A, RA, B, RB, W) ), _, fail), !, ir_warn(W).   % a typedef's operand by its type: `-(lg)1 << 3'
ir_arith_warn(_, _, _, _, _).
%% A BITWISE OPERATOR WITH ONE COMPARISON OPERAND AND A SHIFT WITH AN ADDITIVE ONE (1.6.108; clang's DiagnoseBitwisePrecedence and
%% DiagnoseAdditionInShift): `& has lower precedence than ==; == will be evaluated first [-Wparentheses]' and `operator '<<' has lower
%% precedence than '+'; '+' will be evaluated first [-Wshift-op-parentheses]', a candidate at the statement's line that the driver's
%% tokens confirm (dr_prec_match/6), since the read keeps no parentheses; none where both operands of the bitwise operator compare
ir_prec_warn('&', A, B) :- ir_lnot_warn('&', A, B), fail.   % ... and a logical not on the left of a bitwise and (1.6.123)
ir_prec_warn(Op, A, B) :- memberchk(Op, ['&', '|', '^']), !,
    ( ( ir_prec_cmp(A, C), \+ ir_prec_cmp(B, _) -> S = left ; ir_prec_cmp(B, C), \+ ir_prec_cmp(A, _) -> S = right ) -> nb_getval('$ir_line', L), ir_kw_warn(prec_bit(Op, C, S), L) ; true ).
ir_prec_warn(Op, A, B) :- memberchk(Op, ['<<', '>>']), !, nb_getval('$ir_line', L),
    ( A = bin(C, _, _), memberchk(C, ['+', '-']) -> ir_kw_warn(prec_shift(Op, C, left), L) ; true ),
    ( B = bin(C2, _, _), memberchk(C2, ['+', '-']) -> ir_kw_warn(prec_shift(Op, C2, right), L) ; true ).
ir_prec_warn(_, _, _).
ir_prec_cmp(bin(C, _, _), C) :- memberchk(C, ['==', '!=', '<', '>', '<=', '>=']).
%% CLANG'S FORMAT WARNINGS (1.6.109; C17 7.21.6.1 and 7.21.6.2, clang's Sema checkFormatString and FormatString.cpp's
%% ArgType::matchesType): a call of the C library's printf or scanf, or of one of their kin, whose format is a string
%% literal has its format read as clang reads it, each conversion's argument held to the type that the conversion and its
%% length modifier name, with clang's words -- `format specifies type 'int' but the argument has type 'long' [-Wformat]',
%% `more '%' conversions than data arguments', `data argument not used by format string', an incomplete specifier, an
%% invalid conversion, a flag, a length modifier, a field width or a precision that the conversion does not take, a `*'
%% amount that is no int, positional arguments --, and a format that is no literal with no data argument is `format
%% string is not a string literal (potentially insecure) [-Wformat-security]'. Each built with no word. The read keeps
%% no argument's line, so each warning is a candidate of the K-th call of its name at its statement's line, which the
%% driver finds among the file's tokens with the argument's line or the format's piece's (dr_fmt_where/3); a call that the
%% file's tokens do not show -- a macro's -- says nothing
ir_fmt_count(id(N), f(N, c(TN, C1), K, FI, AI)) :- atom(N), \+ ir_fmt_lib_body, ( ir_fmt_fn(N, K, FI0, AI0) -> true ; ir_fort_kind(N, _, _) -> K = none, FI0 = 0, AI0 = 0 ), \+ nb_current('$ir_quiet', yes), nb_current('$ir_line', L), integer(L), L > 0, !,
    ir_fmt_member(N, FI0, AI0, TN, FI, AI),   % a C++ member by its name as written, its object no argument of the tokens (1.6.111)
    ( nb_current('$ir_fn', Fn) -> true ; Fn = none ), ( nb_current('$ir_fmt_seen', S0) -> true ; S0 = [] ), Key = k(Fn, TN, L),
    ( memberchk(Key-C0, S0) -> C1 is C0 + 1 ; C1 = 1 ), nb_setval('$ir_fmt_seen', [Key-C1|S0]).
ir_fmt_count(_, none).
%% A C++ MEMBER FUNCTION OF THE FORMAT ATTRIBUTE (1.6.111): the desugaring passes its object first, a static one's a null pointer,
%% where its call's tokens show none -- the name as written and the shift of the arguments' places for the driver (dr_fmt_shift/3)
%% --, and a static one's attribute counts no object, so its places are one further among the desugared arguments
ir_fmt_member(N, FI0, AI0, shift(TN, 1), FI, AI) :- catch(( ccl_type_of(id(N), T), ccl_gattr_of(T, src(TN, Kd)), ccl_resolve_type(T, fn(_, [param(_, this)|_], _)) ), _, fail), !,
    ( Kd == static -> FI is FI0 + 1, ( AI0 > 0 -> AI is AI0 + 1 ; AI = 0 ) ; FI = FI0, AI = AI0 ).
ir_fmt_member(N, FI, AI, TN, FI, AI) :- ccl_lang(cpp), atom(N), atom_concat('__', R, N), ( ir_fmt_chk(R, _, _) ; atom_concat(B, '_chk', R), ir_fort_fn(B, _) ), !, atom_concat('__builtin___', R, TN).   % a C++ _chk form by the builtin's name as written (1.6.112)
ir_fmt_member(N, FI, AI, N, FI, AI).
ir_fmt_lib_body :- nb_current('$ir_fn', F), atom(F), F \== file, ck_library_fn(F), !.   % a library's function, which says no warning (ir_warn/1): its calls are counted not
%% ... the call counted before its arguments are lowered, as the file's tokens name it, and its format checked after them, as
%% clang says their words first; then its sizes (1.6.110, ir_fort_check/4), whose words the body's end says
ir_fmt_call(f(N, C, K, FI, AI), Args) :- !, ( K == none -> true ; catch(ir_fmt_check(K, C, Args, FI, AI), _, true) ),
    ( ir_fort_kind(N, B, FK) -> catch(ir_fort_check(FK, B, C, Args), _, true) ; true ).
ir_fmt_call(_, _).
%% ... the C library's functions of a format, clang's builtins and glibc's of the format attribute: the format's argument and
%% the first data argument's, 0 where the function takes a va_list
ir_fmt_fn(printf, printf, 1, 2).    ir_fmt_fn(fprintf, printf, 2, 3).   ir_fmt_fn(sprintf, printf, 2, 3).   ir_fmt_fn(snprintf, printf, 3, 4).
ir_fmt_fn(dprintf, printf, 2, 3).   ir_fmt_fn(asprintf, printf, 2, 3).  ir_fmt_fn(vprintf, printf, 1, 0).   ir_fmt_fn(vfprintf, printf, 2, 0).
ir_fmt_fn(vsprintf, printf, 2, 0).  ir_fmt_fn(vsnprintf, printf, 3, 0). ir_fmt_fn(vdprintf, printf, 2, 0).  ir_fmt_fn(vasprintf, printf, 2, 0).
ir_fmt_fn(scanf, scanf, 1, 2).      ir_fmt_fn(fscanf, scanf, 2, 3).     ir_fmt_fn(sscanf, scanf, 2, 3).     ir_fmt_fn(vscanf, scanf, 1, 0).
ir_fmt_fn(vfscanf, scanf, 2, 0).    ir_fmt_fn(vsscanf, scanf, 2, 0).
ir_fmt_fn(N, printf, FI, AI) :- atom(N), atom_concat('__builtin___', R, N), ir_fmt_chk(R, FI, AI), !.   % the _chk forms' formats (1.6.112)
ir_fmt_fn(N, printf, FI, AI) :- ccl_lang(cpp), atom(N), atom_concat('__', R, N), ir_fmt_chk(R, FI, AI), !.   % ... in C++, the library's name that the desugaring gives them
ir_fmt_fn(N, K, FI, AI) :- \+ ir_fmt_lib(N), catch(( ccl_type_of(id(N), T), T \== unknown, ccl_resolve_type(T, fn(R, _, _)) ), _, fail), ccl_gattr_of(R, format(K, FI, AI)), !.   % GCC's format attribute (ccl_format_kind/2)
ir_fmt_chk(printf_chk, 2, 3).   ir_fmt_chk(fprintf_chk, 3, 4).   ir_fmt_chk(sprintf_chk, 4, 5).   ir_fmt_chk(snprintf_chk, 5, 6).
ir_fmt_chk(vprintf_chk, 2, 0).  ir_fmt_chk(vfprintf_chk, 3, 0).  ir_fmt_chk(vsprintf_chk, 4, 0).  ir_fmt_chk(vsnprintf_chk, 5, 0).
ir_fmt_lib(N) :- memberchk(N, [printf, fprintf, sprintf, snprintf, dprintf, asprintf, vprintf, vfprintf, vsprintf, vsnprintf, vdprintf, vasprintf, scanf, fscanf, sscanf, vscanf, vfscanf, vsscanf]), !.
%% ... the format: a literal, a cast's, and gettext's, whose format_arg attribute hands its argument on; a format that is
%% none of them, read from a place, with no data argument is the security warning, with clang's note for printf's kin; a
%% conditional and a const object's initializer are read as clang reads them not; in a function of the format attribute as in any other
%% (1.6.110), and the caller's format parameter of the other kind passed on is `passing 'scanf' format string where 'printf' format
%% string is expected [-Wformat]'
ir_fmt_check(K, C, Args, FI, AI) :- nth1(FI, Args, FA0), ir_fmt_literals(FA0, Ls), !,
    ( AI =:= 0 -> DAs = none ; AI1 is AI - 1, length(Pre, AI1), ( append(Pre, DAs, Args) -> true ; DAs = [] ) ),
    nb_setval('$ir_fmt_unc', none), forall(member(lit(Cs, B), Ls), ( ir_fmt_scan(Cs, B, K, Items), ir_fmt_walk(Items, K, C, FI, AI, DAs, Cs, st(0, unknown, [])) )),
    ( nb_getval('$ir_fmt_unc', max(J)) -> I is AI + J, ir_warn(fmt(C, arg(I), extra)) ; true ).
ir_fmt_check(K, C, Args, FI, AI) :- nth1(FI, Args, id(X)), atom(X), ir_fmt_const_str(X, Cs, DL), !, nth1(FI, Args, _, Rest), nth1(FI, Args1, str(Cs), Rest),
    ir_warn_mark(M0), ir_fmt_check(K, C, Args1, FI, AI), ir_fmt_defined(M0, DL).   % a const object's literal (1.6.111)
ir_fmt_check(K, C, Args, FI, _) :- nth1(FI, Args, id(X)), atom(X), ir_fmt_caller_kind(X, K0), K0 \== K, !, ir_warn(fmt(C, arg(FI), kind(K0, K))).   % the caller's format of the other kind (1.6.110)
ir_fmt_check(K, C, Args, FI, AI) :- AI > 0, length(Args, NA), NA < AI, nth1(FI, Args, FA), ir_fmt_place(FA), !, ir_warn(fmt(C, arg(FI), security(K))).
ir_fmt_check(_, _, _, _, _).
%% ... the formats that a literal gives: a literal, a literal plus a constant in its bound (its rest, by its offset), a cast's,
%% gettext's, and each arm of a conditional whose arms are formats, clang checking each and saying an argument that no arm takes
%% at the highest place that an arm leaves first
ir_fmt_literals(cond(_, A, B), Ls) :- !, ir_fmt_literals(A, L1), ir_fmt_literals(B, L2), append(L1, L2, Ls).
ir_fmt_literals(bin('+', X, I), [lit(Cs1, N)]) :- ( X = str(Cs) -> J = I ; I = str(Cs), J = X ), is_list(Cs), catch(ccl_const_eval(J, N), _, fail), integer(N), N >= 0, length(Cs, Len), N =< Len, !, length(P, N), append(P, Cs1, Cs).
ir_fmt_literals(X, [lit(Cs, 0)]) :- ir_fmt_literal(X, Cs).
ir_fmt_literal(str(Cs), Cs) :- is_list(Cs), !.
ir_fmt_literal(cast(_, X), Cs) :- !, ir_fmt_literal(X, Cs).
ir_fmt_literal(call(id(G), As), Cs) :- memberchk(G-I, [gettext-1, dgettext-2, dcgettext-2]), nth1(I, As, X), ir_fmt_literal(X, Cs).
ir_fmt_caller_kind(X, K0) :- nb_current('$ir_fn', Fn), atom(Fn), Fn \== file, catch(( ccl_type_of(id(Fn), T), ccl_resolve_type(T, fn(R, Ps, _)) ), _, fail), ccl_gattr_of(R, format(K0, FI0, _)), nth1(FI0, Ps, param(_, X)), !.   % the parameter that the caller's format attribute names (1.6.110)
ir_fmt_place(id(X)) :- !, catch(( ccl_type_of(id(X), T), ccl_resolve_type(T, R) ), _, fail), ( R = ptr(_, _) ; R = arr(_, _) ), !.   % a const one too, a parameter's and one of no literal (1.6.111)
ir_fmt_place(index(_, _)).
ir_fmt_place(member(_, _)).
ir_fmt_place(arrow(_, _)).
ir_fmt_place(deref(_)).
%% A FORMAT NAMED BY A CONST OBJECT (1.6.111; clang's checkFormatStringExpr of a DeclRefExpr): an array of const characters, or a
%% const pointer to them, whose initializer is a literal -- `static const char fmt[] = "%d\n"; printf(fmt, "x");' -- is checked as
%% that literal, each warning at the call's argument as before and with clang's note `format string is defined here' at the
%% declaration's line (the driver's dr_warn_note/3). A plain pointer, a parameter and one whose initializer is no literal are no
%% literal, `format string is not a string literal (potentially insecure)' where no data argument follows, a `char *const'
%% parameter too, which the check took for a const object; it said nothing of them. The literals noted beside the declaration's
%% line, a function's locals apart from the file's ('$ir_lfmt', '$ir_gfmt'), a local by its slot, so that a block's object of the
%% name hides the outer one in its block alone; `data argument not used by format string' has no note, as clang says it
ir_fmt_strs_note('$ir_gdecl', Vs, L) :- !, ( nb_current('$ir_gfmt', F0) -> true ; F0 = [] ),
    findall(N-f(T, Cs, L, global), ( member(var(N, T, I), Vs), atom(N), ir_fmt_init_str(I, Cs) ), New), append(New, F0, F1), nb_setval('$ir_gfmt', F1).
ir_fmt_strs_note(_, _, _).
ir_fmt_strs_local(Vs, L) :- integer(L), L > 0, findall(N-f(T, Cs, L, A), ( member(var(N, T, I), Vs), atom(N), ir_fmt_init_str(I, Cs), nb_getval('$ir_env', E), ir_in_frames(E, N, loc(A, _)) ), New), New \== [], !,
    ( nb_current('$ir_lfmt', F0) -> true ; F0 = [] ), append(New, F0, F1), nb_setval('$ir_lfmt', F1).
ir_fmt_strs_local(_, _).
ir_fmt_init_str(str(Cs), Cs) :- is_list(Cs), !.
ir_fmt_init_str(init([str(Cs)]), Cs) :- is_list(Cs), !.
ir_fmt_init_str(init([init([str(Cs)])]), Cs) :- is_list(Cs).
ir_fmt_const_str(X, Cs, DL) :- ( nb_getval('$ir_env', Env), ir_in_frames(Env, X, loc(A, _)) -> nb_current('$ir_lfmt', Fs), once(( member(X-f(T, Cs, DL, A0), Fs), A0 == A )) ; nb_current('$ir_gfmt', Fs), memberchk(X-f(T, Cs, DL, _), Fs) ),
    catch(ccl_resolve_type(T, R), _, fail), ( R = arr(_, E) -> ir_fmt_const_elem(E) ; R = ptr(Q, E) -> memberchk(const, Q), ir_fmt_const_elem(E) ), !.
ir_fmt_const_elem(E) :- catch(ccl_resolve_type(E, base(Q, _)), _, fail), memberchk(const, Q).
%% ... the warnings that its check said, each at its place in the call and with the note at the declaration's line
ir_fmt_defined(M0, DL) :- ( nb_current('$ir_warnings', Ws) -> true ; Ws = [] ), length(Ws, N), K is N - M0, K >= 0, length(New, K), append(New, Old, Ws), !,
    maplist(ir_fmt_def_one(DL), New, New1), append(New1, Old, Ws1), nb_setval('$ir_warnings', Ws1).
ir_fmt_defined(_, _).
ir_fmt_def_one(DL, w(fmt(C, Wh, X), P, L), w(fmt(C, def(Wh, DL), X), P, L)) :- X \== extra, !.
ir_fmt_def_one(_, W, W).
%% CLANG'S FORTIFY WARNINGS (1.6.110; Sema's checkFortifiedBuiltinMemoryFunction and its EstimateSizeFormatHandler): a call of
%% the C library's memcpy, memmove, mempcpy, memset, bzero, strcpy, stpcpy, strcat, strncpy, stpncpy, strncat, sprintf,
%% snprintf, vsnprintf, scanf, fscanf or sscanf, or of clang's builtin of the name (none of sprintf's and scanf's), whose
%% destination's size clang knows and whose constant size, source string, format's least length or scanf's field width
%% passes it. The words are clang's -- `'memcpy' will always overflow; destination buffer has size 4, but
%% size argument is 8 [-Wfortify-source]', `... but the source string has length 7 (including NUL byte)', `'strncpy' size
%% argument is too large', `'sprintf' will always overflow; ... but format string expands to at least 7 [-Wformat-overflow]'
%% (`-non-kprintf' where the format has a `%p'), snprintf's `will always be truncated; specified size is 4' before its size's
%% words, scanf's `may overflow; destination buffer in argument 2 has size 4, but the corresponding specifier may require size
%% 6' at the argument's line --, each held to the body's end as clang's DiagRuntimeBehavior holds it (ir_warn_at_once/1), at
%% the call's line
ir_fort_fn(memcpy, size).     ir_fort_fn(memmove, size).    ir_fort_fn(mempcpy, size).    ir_fort_fn(memset, size).
ir_fort_fn(bzero, size).      ir_fort_fn(strcpy, src).      ir_fort_fn(stpcpy, src).      ir_fort_fn(strcat, src).
ir_fort_fn(strncpy, bound).   ir_fort_fn(stpncpy, bound).   ir_fort_fn(strncat, bound).   ir_fort_fn(sprintf, fmt).
ir_fort_fn(snprintf, snfmt).  ir_fort_fn(vsnprintf, snfmt). ir_fort_fn(scanf, scanf(1)).  ir_fort_fn(fscanf, scanf(2)).
ir_fort_fn(sscanf, scanf(2)).
%% ... a call's kind and the name of its words: a builtin's of the library's name, and the library's function, which a
%% declaration of its name makes clang's builtin
ir_fort_kind(N, B, K) :- atom(N), ( atom_concat('__builtin_', B, N) -> ir_fort_fn(B, K), \+ memberchk(B, [sprintf, scanf, fscanf, sscanf]) ; B = N, ir_fort_fn(N, K) ), !.
ir_fort_kind(N, B, chk(K)) :- atom(N), atom_concat('__builtin___', R, N), atom_concat(B, '_chk', R), ir_fort_fn(B, K), !.   % a _chk form (1.6.112)
ir_fort_kind(N, B, chk(K)) :- ccl_lang(cpp), atom(N), atom_concat('__', R, N), atom_concat(B, '_chk', R), ir_fort_fn(B, K), !.   % ... in C++, by the library's name that the desugaring gives it
%% ... each kind's check
ir_fort_check(size, B, C, Args) :- !, ( Args = [D|_], last(Args, SA), ir_fort_dest(D, DS), ir_fort_size(SA, Sz, Tx), ir_fort_more(Sz, DS) -> ir_warn(fmt(C, call, fort_size(B, DS, Tx))) ; true ).
ir_fort_check(src, B, C, Args) :- !, ( Args = [D, X|_], ir_fort_dest(D, DS), ir_fort_strlen(X, L0), L is L0 + 1, L > DS -> ir_warn(fmt(C, call, fort_src(B, DS, L))) ; true ).
ir_fort_check(bound, B, C, Args) :- !, ( Args = [D|_], last(Args, SA), ir_fort_dest(D, DS), ir_fort_size(SA, Sz, Tx), ir_fort_more(Sz, DS) -> ir_warn(fmt(C, call, fort_bound(B, DS, Tx))) ; true ).
ir_fort_check(fmt, B, C, Args) :- !, ( Args = [D, str(Cs)|_], ir_fort_dest(D, DS), ir_fmt_least(Cs, Min, P), Min > DS -> ir_warn(fmt(C, call, fort_fmt(B, DS, Min, P))) ; true ).
ir_fort_check(snfmt, B, C, Args) :- !,
    (   Args = [D, SA|Rest], ir_fort_size(SA, Sz, Tx)
    ->  ( integer(Sz), Sz > 0, Rest = [str(Cs)|_], ir_fmt_least(Cs, Min, P), Min > Sz -> ir_warn(fmt(C, call, fort_trunc(B, Tx, Min, P))) ; true ),
        ( ir_fort_dest(D, DS), ir_fort_more(Sz, DS) -> ir_warn(fmt(C, call, fort_bound(B, DS, Tx))) ; true )
    ;   true ).
ir_fort_check(scanf(FI), B, C, Args) :- !, ( nth1(FI, Args, str(Cs)), ir_fmt_scan(Cs, 0, scanf, Items) -> ir_fort_scanf(Items, 0, FI, B, C, Args) ; true ).
ir_fort_check(chk(K), B, C, Args) :- !, ( ir_fort_chk(K, B, Args, W) -> ir_warn(fmt(C, call, W)) ; true ).
ir_fort_check(_, _, _, _).
%% ... A _chk FORM'S (1.6.112; clang's checkFortifiedBuiltinMemoryFunction of its IsChkVariant): the destination's size is the
%% explicit object size, a constant or `__builtin_object_size' of a place whose size is known, `(size_t)-1' none; a size or a
%% bound past it is `'memcpy' will always overflow; destination buffer has size 4, but size argument is 9
%% [-Wbuiltin-memcpy-chk-size]', snprintf's too, by the function's own name; a source string and a format's least length have
%% the plain forms' words
ir_fort_chk(K, B, [_, _, SA, OS], fort_chk(B, DS, Tx)) :- memberchk(K, [size, bound]), ir_fort_osize(OS, DS), ir_fort_size(SA, Sz, Tx), ir_fort_more(Sz, DS).
ir_fort_chk(src, B, [_, X, OS], fort_src(B, DS, L)) :- ir_fort_osize(OS, DS), ir_fort_strlen(X, L0), L is L0 + 1, L > DS.
ir_fort_chk(fmt, B, [_, _, OS, str(Cs)|_], fort_fmt(B, DS, Min, P)) :- ir_fort_osize(OS, DS), ir_fmt_least(Cs, Min, P), Min > DS.
ir_fort_chk(snfmt, B, [_, SA, _, OS|_], fort_chk(B, DS, Tx)) :- ir_fort_osize(OS, DS), ir_fort_size(SA, Sz, Tx), ir_fort_more(Sz, DS).
ir_fort_osize(E, DS) :- ir_fort_size(E, V, _), !, integer(V), DS = V.
ir_fort_osize(cast(_, X), DS) :- !, ir_fort_osize(X, DS).
ir_fort_osize(call(id(B), [P, _]), DS) :- memberchk(B, ['__builtin_object_size', '__builtin_dynamic_object_size']), ir_fort_dest(P, DS).
%% ... scanf's field widths (ScanfDiagnosticFormatHandler): a `%Ns' and a `%N[...]' need N + 1 bytes, a `%Nc' N, held to the
%% destination of the argument that the conversion takes -- the next, or its position's; a `*' takes none -- in the order of
%% the conversions, an invalid one taking none
ir_fort_scanf([], _, _, _, _, _).
ir_fort_scanf([It|Its], N0, FI, B, C, Args) :-
    (   It = spec(_, Pos, Fs, _, _, _, Ch, _, Tx), \+ memberchk(f(0'*, _), Fs)
    ->  ( integer(Pos) -> I is Pos - 1, N1 = N0 ; I = N0, N1 is N0 + 1 ),
        (   memberchk(Ch-Nul, [0's-1, 0'[-1, 0'c-0]), ir_fort_scanf_width(Tx, W), Need is W + Nul, J is FI + I + 1, nth1(J, Args, A), ir_fort_dest(A, DS), DS < Need
        ->  ir_warn(fmt(C, arg(J), fort_scanf(B, J, DS, Need)))
        ;   true )
    ;   N1 = N0 ),
    ir_fort_scanf(Its, N1, FI, B, C, Args).
ir_fort_scanf_width(Tx, W) :- atom_codes(Tx, [_|Cs0]), ( Cs0 = [0'*|Cs1] -> true ; Cs1 = Cs0 ), ir_fmt_pos(Cs1, 0, _, Cs2, _), ir_fmt_digits(Cs2, 0, W, _, _, D), D > 0.
%% ... a size: an integer constant as clang folds it -- sizeof, an enumerator, a constant's name, a conditional of constants --
%% as a size_t, so that -1 is 18446744073709551615 (`huge' past cocolog's integers, its words the decimal digits)
ir_fort_size(E, V, Tx) :- ( catch(ccl_const_eval(E, V0), _, fail) -> true ; ir_cobj_fold(E, 4, E1), E1 \== E, catch(ccl_const_eval(E1, V0), _, fail) ),   % a const object's value too (1.6.112)
    (   integer(V0) -> ( V0 >= 0 -> V = V0, Tx = V0 ; ir_fort_u64(V0, Tx), V = huge )
    ;   V0 = big(A), atom(A), \+ sub_atom(A, 0, 1, _, '-') -> V = huge, Tx = A ), !.
ir_fort_more(huge, _) :- !.
ir_fort_more(V, D) :- integer(V), integer(D), V > D.
ir_fort_u64(V0, Tx) :- N is -V0, atom_codes('18446744073709551616', Ds), reverse(Ds, Rs), ir_fort_dsub(Rs, N, 0, Out), reverse(Out, O1), ir_fort_nz(O1, O2), atom_codes(Tx, O2).
ir_fort_dsub([], _, _, []).
ir_fort_dsub([D|Ds], N, B0, [C|Cs]) :- X is D - 0'0 - N mod 10 - B0, ( X < 0 -> Y is X + 10, B1 = 1 ; Y = X, B1 = 0 ), C is Y + 0'0, N1 is N // 10, ir_fort_dsub(Ds, N1, B1, Cs).
ir_fort_nz([0'0|Cs], R) :- Cs \== [], !, ir_fort_nz(Cs, R).
ir_fort_nz(Cs, Cs).
%% ... THE DESTINATION'S SIZE, clang's object size of type 0: the whole object that the pointer points into, less its offset
%% there -- an array, an element's address and an array plus or less a constant, either order, a record's member to the end of
%% the whole record, a member of a member, a row of an array of arrays, a local, a static, a global and a pointer's own object;
%% none of a pointer's value, a parameter (an array parameter is a pointer), a member through `->' or `this', whose whole
%% object clang knows not
ir_fort_dest(E, S) :- ir_fort_ptr(E, R, Off), ir_fort_root_size(R, Sz), S0 is Sz - Off, ( S0 >= 0 -> S = S0 ; S = 0 ), !.
ir_fort_ptr(cast(_, X), R, O) :- !, ir_fort_ptr(X, R, O).
ir_fort_ptr(addr(P), R, O) :- !, ir_fort_place(P, R, O).
ir_fort_ptr(bin('+', A, I), R, O) :- ir_fort_int(I, K), !, ir_fort_elem(A, ES), ir_fort_ptr(A, R, O0), O is O0 + K * ES, O >= 0.
ir_fort_ptr(bin('+', I, A), R, O) :- ir_fort_int(I, K), !, ir_fort_elem(A, ES), ir_fort_ptr(A, R, O0), O is O0 + K * ES, O >= 0.
ir_fort_ptr(bin('-', A, I), R, O) :- ir_fort_int(I, K), !, ir_fort_elem(A, ES), ir_fort_ptr(A, R, O0), O is O0 - K * ES, O >= 0.
ir_fort_ptr(P, R, O) :- ir_fort_is_array(P), ir_fort_place(P, R, O).
ir_fort_place(id(X), id(X), 0) :- !, atom(X), ir_fort_object(X).
ir_fort_place(member(P, F), R, O) :- !, atom(F), ir_fort_place(P, R, O0), ir_fort_moff(P, F, MO), O is O0 + MO.
ir_fort_place(index(A, I), R, O) :- !, ir_fort_int(I, K), ir_fort_elem(A, ES), ir_fort_ptr(A, R, O0), O is O0 + K * ES, O >= 0.
ir_fort_place(deref(E), R, O) :- ir_fort_ptr(E, R, O).
ir_fort_is_array(P) :- catch(( ccl_type_of(P, T), ccl_resolve_type(T, R) ), _, fail), R = arr(_, _).
ir_fort_elem(A, ES) :- catch(( ccl_type_of(A, T), ccl_resolve_type(T, R), ( R = arr(_, E) ; R = ptr(_, E) ), ccl_sizeof_value(E, ES) ), _, fail), integer(ES), ES > 0, !.
ir_fort_moff(P, F, MO) :- catch(( ccl_type_of(P, T), ccl_resolve_type(T, R), ccl_offset_member_of(R, F, _, MO) ), _, fail), integer(MO), !.
ir_fort_object(X) :- catch(( ccl_type_of(id(X), T), ccl_resolve_type(T, R) ), _, fail), \+ R = fn(_, _, _), \+ R = ref(_, _), \+ R = rref(_, _), !.   % a pointer's own object too, `&p'
ir_fort_root_size(id(X), S) :- catch(( ccl_type_of(id(X), T), ccl_sizeof_value(T, S) ), _, fail), integer(S), S > 0.
ir_fort_int(E, K) :- catch(ccl_const_eval(E, K), _, fail), integer(K).
%% ... a source string's length: a literal's up to its first NUL, a cast's, and a literal's rest from a constant offset
ir_fort_strlen(str(Cs), L) :- !, is_list(Cs), ir_fmt_upto_nul(Cs, Cs1), length(Cs1, L).
ir_fort_strlen(cast(_, X), L) :- !, ir_fort_strlen(X, L).
ir_fort_strlen(addr(index(str(Cs), I)), L) :- !, ir_fort_rest(Cs, I, L).
ir_fort_strlen(bin('+', str(Cs), I), L) :- !, ir_fort_rest(Cs, I, L).
ir_fort_strlen(bin('+', I, str(Cs)), L) :- ir_fort_rest(Cs, I, L).
ir_fort_strlen(E, L) :- ( E = id(_) ; E = bin('+', _, _) ; E = addr(index(_, _)) ), ir_fort_expr_cs(E, 4, Cs), ir_fmt_upto_nul(Cs, Cs1), length(Cs1, L).   % a const object's characters (1.6.112)
ir_fort_rest(Cs, I, L) :- is_list(Cs), ir_fort_int(I, K), K >= 0, length(Cs, N), K =< N, length(P, K), append(P, R, Cs), ir_fort_strlen(str(R), L).
%% A CONST OBJECT IN THE FORTIFY CHECK (1.6.112; clang's EvaluateAsInt and tryEvaluateStrLen, which read an object that is const
%% and not volatile, its initializer a constant): a size named by a const integer -- `const int n = 8; memcpy(b, src, n);', a
%% static one, a global, C++'s constexpr local, and an expression over them, `n + 2' -- is its value converted to the object's
%% type, and a source named by an array of const characters or by a const pointer -- `const char s[] = "abcdefgh";', a braced
%% list of characters, `char *const r = "..."', a pointer to another such object, a constant offset into one -- has its
%% characters up to a NUL, an array of a bound that its characters fill with no NUL none. Each was no constant here, and
%% clang's -Wfortify-source was not said. The objects noted beside their declarations, a function's apart from the file's
%% ('$ir_lcobj', '$ir_gcobj'), a local by its slot, as a format's literal is (ir_fmt_strs_local/2); a name whose object is no
%% such object is none, a depth of four the end of a chain
ir_cobj_local(Vs, Sto) :- ( Sto == static -> St = static ; St = auto ), findall(N-o(T, I, A, St), ( member(var(N, T, I), Vs), atom(N), I \== none, ir_cobj_ok(T), nb_getval('$ir_env', E), ir_in_frames(E, N, loc(A, _)) ), New), New \== [], !,
    ( nb_current('$ir_lcobj', O0) -> true ; O0 = [] ), append(New, O0, O1), nb_setval('$ir_lcobj', O1).
ir_cobj_local(_, _).
ir_cobj_global('$ir_gdecl', Vs) :- findall(N-o(T, I, global, static), ( member(var(N, T, I), Vs), atom(N), I \== none, ir_cobj_ok(T) ), New), New \== [], !,
    ( nb_current('$ir_gcobj', O0) -> true ; O0 = [] ), append(New, O0, O1), nb_setval('$ir_gcobj', O1).
ir_cobj_global(_, _).
ir_cobj_ok(T) :- catch(ccl_resolve_type(T, R), _, fail), ( R = arr(_, E) -> catch(ccl_resolve_type(E, base(Q, _)), _, fail) ; R = ptr(Q, _) -> true ; R = base(Q, _) ), memberchk(const, Q), \+ memberchk(volatile, Q), !.
ir_cobj(X, T, I, St) :- ( nb_getval('$ir_env', Env), ir_in_frames(Env, X, loc(A, _)) -> nb_current('$ir_lcobj', Os), once(( member(X-o(T, I, A0, St), Os), A0 == A )) ; nb_current('$ir_gcobj', Os), memberchk(X-o(T, I, _, St), Os) ).
ir_cobj_init(init([item([], E)]), E) :- !.
ir_cobj_init(init([E]), E) :- E \= item(_, _), E \= init(_), !.
ir_cobj_init(E, E) :- E \= init(_), E \== none.
%% ... a size: each const integer's name replaced by its initializer converted to its type, under an operator, a cast and a
%% conditional, never under sizeof
ir_cobj_fold(id(X), D, cast(T, E)) :- atom(X), D > 0, ir_cobj(X, T, I0, _), catch(ccl_is_integer(T), _, fail), ir_cobj_init(I0, I), !, D1 is D - 1, ir_cobj_fold(I, D1, E).
ir_cobj_fold(bin(Op, A, B), D, bin(Op, A1, B1)) :- !, ir_cobj_fold(A, D, A1), ir_cobj_fold(B, D, B1).
ir_cobj_fold(cast(T, A), D, cast(T, A1)) :- !, ir_cobj_fold(A, D, A1).
ir_cobj_fold(cond(C, A, B), D, cond(C1, A1, B1)) :- !, ir_cobj_fold(C, D, C1), ir_cobj_fold(A, D, A1), ir_cobj_fold(B, D, B1).
ir_cobj_fold(E0, D, E) :- E0 =.. [F, A], memberchk(F, [neg, pos, bitnot, not]), !, ir_cobj_fold(A, D, A1), E =.. [F, A1].
ir_cobj_fold(E, _, E).
%% ... a source: the characters that a pointer expression points at, an offset a constant or a const integer's; an array that a
%% pointer's initializer names is of static storage, `const char *const p = s + 1;' of a local `s' no constant, as clang has it
ir_fort_expr_cs(E, D, Cs) :- ir_fort_expr_cs(E, D, any, Cs).
ir_fort_expr_cs(str(Cs), _, _, Cs) :- !, is_list(Cs).
ir_fort_expr_cs(cast(_, E), D, W, Cs) :- !, ir_fort_expr_cs(E, D, W, Cs).
ir_fort_expr_cs(id(X), D, W, Cs) :- !, atom(X), D > 0, ir_cobj(X, T, I, St), catch(ccl_resolve_type(T, R), _, fail), ( R = arr(_, _) -> ( W == any -> true ; St == static ) ; true ), D1 is D - 1, ir_cobj_cs(R, I, D1, Cs).
ir_fort_expr_cs(bin('+', A, I), D, W, Cs) :- ir_cobj_int(I, K), !, ir_fort_expr_cs(A, D, W, Cs0), ir_cobj_drop(K, Cs0, Cs).
ir_fort_expr_cs(bin('+', I, A), D, W, Cs) :- ir_cobj_int(I, K), !, ir_fort_expr_cs(A, D, W, Cs0), ir_cobj_drop(K, Cs0, Cs).
ir_fort_expr_cs(addr(index(A, I)), D, W, Cs) :- ir_cobj_int(I, K), ir_fort_expr_cs(A, D, W, Cs0), ir_cobj_drop(K, Cs0, Cs).
ir_cobj_int(I, K) :- ( ir_fort_int(I, K) -> true ; ir_cobj_fold(I, 4, I1), I1 \== I, ir_fort_int(I1, K) ).
ir_cobj_drop(K, Cs0, Cs) :- K >= 0, length(P, K), append(P, Cs, Cs0), !.
ir_cobj_cs(arr(N, El), I, _, Cs) :- !, catch(ccl_sizeof_value(El, 1), _, fail), ir_cobj_chars(I, Cs0),
    ( ( integer(N) -> K = N ; N = int(K), integer(K) ) -> length(Cs0, L0), ( L0 < K -> append(Cs0, [0], Cs) ; length(Cs, K), append(Cs, _, Cs0), memberchk(0, Cs) ) ; append(Cs0, [0], Cs) ).
ir_cobj_cs(ptr(_, _), I, D, Cs) :- ir_cobj_init(I, E), ir_fort_expr_cs(E, D, static, Cs).
ir_cobj_chars(I, Cs) :- ir_fmt_init_str(I, Cs), !.
ir_cobj_chars(init([item([], str(Cs))]), Cs) :- is_list(Cs), !.
ir_cobj_chars(init(Is), Cs) :- is_list(Is), maplist(ir_cobj_char, Is, Cs).
ir_cobj_char(item([], E), C) :- catch(ccl_const_eval(E, C), _, fail), integer(C).
ir_fmt_upto_nul(Cs, Cs1) :- ( append(Cs1, [0|_], Cs) -> true ; Cs1 = Cs ), !.
%% ... A FORMAT'S LEAST LENGTH, clang's estimate: the literal's characters up to a NUL and the NUL, each conversion's text
%% replaced by its least output -- an integer's width or precision (1 where none is written), a character's one, a string's
%% width, a pointer's `0x' and its precision, %f's and %e's by their precision (6 where none is written, 0 where a `*' gives
%% it), %a's, %g's one; a sign's flag one more where no width is written, `#' one more where a floating precision is 0 --,
%% `%%' one, an invalid conversion its own text; none where the format stops, incomplete or at a position 0. P is yes where
%% it has a `%p', whose flag is clang's `-non-kprintf' one
ir_fmt_least(Cs0, Min, P) :- is_list(Cs0), ir_fmt_upto_nul(Cs0, Cs), length(Cs, L), S0 is L + 1, ir_fmt_est_walk(Cs, 0, S0, Min, no, P).
ir_fmt_est_walk([], _, S, S, P, P).
ir_fmt_est_walk([0'%|Cs], O, S0, S, P0, P) :- !, O1 is O + 1,
    (   Cs = [0'%|Cs1] -> O2 is O1 + 1, S1 is S0 - 1, ir_fmt_est_walk(Cs1, O2, S1, S, P0, P)
    ;   ir_fmt_spec(printf, O, Cs, O1, It, Rest, O2),
        (   It = spec(_, _, Fs, W, Pr, _, Ch, _, Tx) -> ir_fmt_spec_est(Fs, W, Pr, Ch, Tx, E), atom_length(Tx, TL), S1 is S0 + E - TL, ( Ch =:= 0'p -> P1 = yes ; P1 = P0 ), ir_fmt_est_walk(Rest, O2, S1, S, P1, P)
        ;   It = pct -> TL is O2 - O, S1 is S0 + 1 - TL, ir_fmt_est_walk(Rest, O2, S1, S, P0, P)
        ;   It = invalid(_, _, _, _) -> ir_fmt_est_walk(Rest, O2, S0, S, P0, P) ) ).
ir_fmt_est_walk([_|Cs], O, S0, S, P0, P) :- O1 is O + 1, ir_fmt_est_walk(Cs, O1, S0, S, P0, P).
ir_fmt_spec_est(Fs, W, P0, Ch, Tx, E) :-
    ( W = num(_) -> ir_fmt_amount_value(width, Tx, FW) ; FW = 0 ),
    ( P0 = num(_) -> ir_fmt_amount_value(precision, Tx, Pr) ; P0 == none -> ir_fmt_default_prec(Ch, Pr) ; Pr = 0 ),
    ir_fmt_est(Ch, FW, Pr, E0),
    ( FW =:= 0, ( memberchk(f(43, _), Fs) ; memberchk(f(32, _), Fs) ) -> E1 is E0 + 1 ; E1 = E0 ),
    ( memberchk(f(35, _), Fs), memberchk(Ch, `aAeEfFgG`), Pr =:= 0 -> E is E1 + 1 ; E = E1 ).
ir_fmt_default_prec(Ch, 1) :- memberchk(Ch, `diuoxXp`), !.
ir_fmt_default_prec(Ch, 6) :- memberchk(Ch, `fFeEgG`), !.
ir_fmt_default_prec(_, 0).
ir_fmt_est(Ch, FW, _, E) :- memberchk(Ch, `cC`), !, E is max(FW, 1).
ir_fmt_est(Ch, FW, Pr, E) :- memberchk(Ch, `diouxX`), !, E is max(FW, Pr).
ir_fmt_est(Ch, _, _, 1) :- memberchk(Ch, `gG`), !.
ir_fmt_est(Ch, FW, Pr, E) :- memberchk(Ch, `fF`), !, ( Pr > 0 -> D is 1 + Pr ; D = 0 ), E is max(FW, 1 + D).
ir_fmt_est(Ch, FW, Pr, E) :- memberchk(Ch, `eE`), !, ( Pr > 0 -> D is 1 + Pr ; D = 0 ), E is max(FW, 1 + D + 3).
ir_fmt_est(Ch, FW, Pr, E) :- memberchk(Ch, `aA`), !, ( Pr > 0 -> D is 1 + Pr ; D = 0 ), E is max(FW, 3 + D + 3).
ir_fmt_est(Ch, FW, _, FW) :- memberchk(Ch, `sS`), !.
ir_fmt_est(0'p, FW, Pr, E) :- !, E is max(FW, 2 + Pr).
ir_fmt_est(_, _, _, 0).
%% ... a width's or a precision's written value, read from the conversion's text after its position and its flags
ir_fmt_amount_value(Wh, Tx, V) :- atom_codes(Tx, [_|Cs0]), ir_fmt_pos(Cs0, 0, _, Cs1, _), ir_fmt_flags(Cs1, 0, _, Cs2, _),
    ( Wh == width -> ir_fmt_digits(Cs2, 0, V, _, _, _) ; ir_fmt_skip_amount(Cs2, Cs3), Cs3 = [0'.|Cs4], ir_fmt_digits(Cs4, 0, V, _, _, _) ), !.
ir_fmt_skip_amount([0'*|Cs0], Cs) :- !, ir_fmt_pos(Cs0, 0, _, Cs, _).
ir_fmt_skip_amount(Cs0, Cs) :- ir_fmt_digits(Cs0, 0, _, Cs, _, _).
%% ... THE FORMAT'S ITEMS, each a conversion with its offset in the literal: spec(Off, Pos, Flags, Width, Precision, Length,
%% Conversion, ConvOff, Text), a `%' that the literal ends in (incomplete), a conversion that is none (invalid), a NUL in
%% the body, a position 0, and Microsoft's length modifiers and a scanset, which no word here reads (unread: the rest is
%% read not)
ir_fmt_scan([], _, _, []) :- !.
ir_fmt_scan([0|_], O, _, [nul(O)]) :- !.
ir_fmt_scan([0'%|Cs], O, K, Items) :- !, O1 is O + 1,
    (   Cs = [0'%|Cs1] -> O2 is O1 + 1, ir_fmt_scan(Cs1, O2, K, Items)
    ;   ir_fmt_spec(K, O, Cs, O1, It, Rest, O2) -> ( It = pct -> Items = Items1 ; Items = [It|Items1] ), ( memberchk(It, [unread, incomplete(_), pos0(_)]) -> Items1 = [] ; ir_fmt_scan(Rest, O2, K, Items1) )
    ;   Items = [unread] ).
ir_fmt_scan([_|Cs], O, K, Items) :- O1 is O + 1, ir_fmt_scan(Cs, O1, K, Items).
ir_fmt_spec(printf, Off, Cs0, O0, It, Rest, O) :-
    ir_fmt_pos(Cs0, O0, Pos, Cs1, O1),
    ( Pos == zero -> It = pos0(Off), Rest = [], O = O1
    ;   ir_fmt_flags(Cs1, O1, Fs, Cs2, O2), ir_fmt_amount(Cs2, O2, W, Cs3, O3),
        ( Cs3 = [0'.|Cs3a] -> O3a is O3 + 1, ir_fmt_amount(Cs3a, O3a, P0, Cs4, O4), ( P0 = star(_, Q) -> P = star(O3, Q) ; P = num(O3) ) ; P = none, Cs4 = Cs3, O4 = O3 ),
        ir_fmt_spec_end(printf, Off, Cs0, Pos, Fs, W, P, Cs4, O4, It, Rest, O) ).
ir_fmt_spec(scanf, Off, Cs0, O0, It, Rest, O) :-
    ( Cs0 = [0'*|Cs1] -> O1 is O0 + 1, Fs = [f(0'*, O0)] ; Cs1 = Cs0, O1 = O0, Fs = [] ),
    ir_fmt_pos(Cs1, O1, Pos, Cs2, O2),
    ( Pos == zero -> It = pos0(Off), Rest = [], O = O2
    ;   ir_fmt_digits(Cs2, O2, _, Cs3, O3, W0), ( W0 > 0 -> W = num(O2) ; W = none ),
        ir_fmt_spec_end(scanf, Off, Cs0, Pos, Fs, W, none, Cs3, O3, It, Rest, O) ).
ir_fmt_spec_end(K, Off, Cs0, Pos, Fs, W, P, Cs4, O4, It, Rest, O) :-
    ir_fmt_lm_k(K, Cs4, O4, LM, Cs5, O5),
    (   Cs5 = [] -> It = incomplete(Off), Rest = [], O = O5
    ;   Cs5 = [Ch|Rest0], O6 is O5 + 1,
        ( Ch =:= 0'[, K == scanf -> ( ir_fmt_scanset(Rest0, O6, Rest1, O7) -> Rest = Rest1, O = O7 ; Rest = [], O = O6 ) ; Rest = Rest0, O = O6 ),
        (   Ch =:= 0'% -> It = pct
        ;   Ch =:= 0'[, O == O6, Rest == [] -> It = unread
        ;   ir_fmt_conv(K, Ch) -> N is O - Off, length(Sp, N), append(Sp, _, [0'%|Cs0]), atom_codes(Tx, Sp), It = spec(Off, Pos, Fs, W, P, LM, Ch, O5, Tx)
        ;   Ch >= 1, Ch =< 127 -> It = invalid(Off, Ch, O5, Pos)
        ;   It = unread ) ).
ir_fmt_pos(Cs0, O0, Pos, Cs, O) :- ir_fmt_digits(Cs0, O0, N, Cs1, O1, D), D > 0, Cs1 = [0'$|Cs], !, O is O1 + 1, ( N =:= 0 -> Pos = zero ; Pos = N ).
ir_fmt_pos(Cs, O, none, Cs, O).
ir_fmt_digits(Cs0, O0, N, Cs, O, D) :- ir_fmt_digits_(Cs0, O0, 0, N, Cs, O, 0, D).
ir_fmt_digits_([C|Cs], O0, N0, N, Rest, O, D0, D) :- C >= 0'0, C =< 0'9, !, N1 is N0 * 10 + C - 0'0, O1 is O0 + 1, D1 is D0 + 1, ir_fmt_digits_(Cs, O1, N1, N, Rest, O, D1, D).
ir_fmt_digits_(Cs, O, N, N, Cs, O, D, D).
ir_fmt_flags([C|Cs], O0, [f(C, O0)|Fs], Rest, O) :- memberchk(C, [45, 43, 32, 35, 48, 39]), !, O1 is O0 + 1, ir_fmt_flags(Cs, O1, Fs, Rest, O).
ir_fmt_flags(Cs, O, [], Cs, O).
ir_fmt_amount([0'*|Cs0], O0, star(O0, Q), Cs, O) :- !, O1 is O0 + 1, ( ir_fmt_pos(Cs0, O1, P, Cs, O), P \== none -> Q = P ; Q = next, Cs = Cs0, O = O1 ).
ir_fmt_amount(Cs0, O0, W, Cs, O) :- ir_fmt_digits(Cs0, O0, _, Cs, O, D), ( D > 0 -> W = num(O0) ; W = none ).
ir_fmt_lm([0'h, 0'h|Cs], O0, lm(hh, O0), Cs, O) :- !, O is O0 + 2.
ir_fmt_lm([0'l, 0'l|Cs], O0, lm(ll, O0), Cs, O) :- !, O is O0 + 2.
ir_fmt_lm([C|Cs], O0, lm(M, O0), Cs, O) :- memberchk(C-M, [0'h-h, 0'l-l, 0'j-j, 0'z-z, 0't-t, 0'L-'L', 0'q-q]), !, O is O0 + 1.
ir_fmt_lm(Cs, O, none, Cs, O).
%% ... Microsoft's length modifiers (1.6.110), read on as clang reads them: `I64', and in printf `I32', where two characters
%% follow the `I', else `I' alone -- scanf's `I' before two characters is no modifier, so that it is the conversion, an invalid
%% one --, `w', and scanf's `m', the allocating one
ir_fmt_lm_k(K, [0'I|Cs], O0, LM, Cs1, O) :- !,
    (   Cs = [0'6, 0'4|Cs2] -> LM = lm('I64', O0), Cs1 = Cs2, O is O0 + 3
    ;   Cs = [_, _|_], K == scanf -> LM = none, Cs1 = [0'I|Cs], O = O0
    ;   Cs = [0'3, 0'2|Cs2] -> LM = lm('I32', O0), Cs1 = Cs2, O is O0 + 3
    ;   LM = lm('I', O0), Cs1 = Cs, O is O0 + 1 ).
ir_fmt_lm_k(_, [0'w|Cs], O0, lm(M, O0), Rest, O) :- ccl_c23_, ir_fmt_c23_w(Cs, P, Ds), Ds = [D|_], D >= 0'1, D =< 0'9, !, ir_fmt_digits(Ds, 0, N, Rest, _, ND), atom_concat(P, N, M), atom_length(P, PL), O is O0 + PL + ND.
ir_fmt_lm_k(_, [0'w|Cs], O0, lm(w, O0), Cs, O) :- !, O is O0 + 1.
ir_fmt_lm_k(scanf, [0'm|Cs], O0, lm(m, O0), Cs, O) :- !, O is O0 + 1.
ir_fmt_lm_k(_, Cs0, O0, LM, Cs, O) :- ir_fmt_lm(Cs0, O0, LM, Cs, O).
ir_fmt_c23_w([0'f|Ds], wf, Ds) :- !.
ir_fmt_c23_w(Ds, w, Ds).
ir_fmt_conv(printf, C) :- memberchk(C, `diouxXbBcspnaAeEfFgGCSm`).
ir_fmt_conv(scanf, C) :- memberchk(C, `diouxXbBcspnaAeEfFgGCS[`).
%% ... a scanset's characters up to its `]', a `]' first among them its own (C17 7.21.6.2/12)
ir_fmt_scanset(Cs0, O0, Cs, O) :- ( Cs0 = [0'^|Cs1] -> O1 is O0 + 1 ; Cs1 = Cs0, O1 = O0 ), ( Cs1 = [0']|Cs2] -> O2 is O1 + 1 ; Cs2 = Cs1, O2 = O1 ), ir_fmt_scanset_(Cs2, O2, Cs, O).
ir_fmt_scanset_([0']|Cs], O0, Cs, O) :- !, O is O0 + 1.
ir_fmt_scanset_([_|Cs0], O0, Cs, O) :- O1 is O0 + 1, ir_fmt_scanset_(Cs0, O1, Cs, O).
%% ... THE WALK, as clang's handler takes each conversion: a positional argument beside a sequential one stops it, then
%% the `*' amounts and their int, then the argument -- a conversion with none (`%m') is done --, then the width, the
%% precision, the flags and the length modifier that the conversion does not take, then the argument's number and its
%% type; at the end, the first argument that no conversion took. st(Next, Mode, Covered)
ir_fmt_walk([], _, _, _, _, DAs, _, st(_, _, Cov)) :- !, ( DAs == none -> true ; length(DAs, NA), NA1 is NA - 1, between(0, NA1, J), \+ memberchk(J, Cov) -> ir_fmt_unc(max(J)) ; ir_fmt_unc(all) ).
ir_fmt_walk([It|Its], K, C, FI, AI, DAs, Cs, St) :- ir_fmt_item(It, K, C, FI, AI, DAs, St, St1), ( St1 == stop -> true ; ir_fmt_walk(Its, K, C, FI, AI, DAs, Cs, St1) ).
ir_fmt_item(nul(O), _, C, FI, _, _, _, stop) :- !, ir_warn(fmt(C, at(FI, O), nul)).
ir_fmt_item(unread, _, _, _, _, _, _, stop) :- !.
ir_fmt_item(incomplete(O), _, C, FI, _, _, _, stop) :- !, ir_warn(fmt(C, at(FI, O), incomplete)).
ir_fmt_item(pos0(O), _, C, FI, _, _, _, stop) :- !, ir_warn(fmt(C, at(FI, O), pos_zero)).
ir_fmt_item(invalid(_, Ch, CO, Pos), _, C, FI, _, DAs, st(N0, M, Cov), St) :- !, ( integer(Pos) -> I is Pos - 1 ; I = 0 ), ir_fmt_spec_name(Ch, A), ir_warn(fmt(C, at(FI, CO), invalid(A))),
    ( DAs == none -> St = st(N0, M, Cov) ; length(DAs, NA), I < NA -> St = st(N0, M, [I|Cov]) ; ir_fmt_unc(all), St = stop ).
ir_fmt_item(spec(_, _, Fs, W, P, _, Ch, CO, _), K, C, FI, AI, DAs, st(N0, M0, Cov0), St) :- ( Ch =:= 0'm ; memberchk(f(42, _), Fs) ), !,
    ir_fmt_amounts(K, W, P, C, FI, AI, DAs, CO, N0, Cov0, N1, Cov1, Go), ( Go == stop -> St = stop ; St = st(N1, M0, Cov1) ).
ir_fmt_item(spec(_, Pos, Fs, W, P, LM, Ch, CO, Tx), K, C, FI, AI, DAs, st(N0, M0, Cov0), St) :-
    ( Pos == none -> M1 = seq ; M1 = pos ),
    (   M0 \== unknown, M0 \== M1 -> ir_warn(fmt(C, at(FI, CO), mix)), St = stop
    ;   ir_fmt_amounts(K, W, P, C, FI, AI, DAs, CO, N0, Cov0, N1, Cov1, Go),
        (   Go == stop -> St = stop
        ;   ir_fmt_index(Pos, N1, I, N2), ( DAs \== none, length(DAs, NA), I < NA -> Cov2 = [I|Cov1] ; Cov2 = Cov1 ),
            ir_fmt_shape(K, Fs, W, P, LM, Ch, C, FI),
            (   DAs == none -> St = st(N2, M1, Cov2)
            ;   length(DAs, NA), I >= NA -> ( Pos == none -> ir_warn(fmt(C, at(FI, CO), few)), ir_fmt_unc(all) ; ir_warn(fmt(C, at(FI, CO), pos_range(Pos, NA))) ), St = stop
            ;   nth0(I, DAs, A), J is AI + I, ( catch(ir_fmt_arg(K, Ch, LM, Tx, A, C, J), _, true) -> true ; true ), St = st(N2, M1, Cov2) ) ) ).
ir_fmt_spec_name(Ch, A) :- Ch >= 32, Ch =< 126, !, char_code(A, Ch).   % an invalid conversion's name, a control byte's `\x0a' (1.6.110)
ir_fmt_spec_name(Ch, A) :- H is Ch >> 4, L is Ch /\ 15, nth0(H, `0123456789abcdef`, HC), nth0(L, `0123456789abcdef`, LC), atom_codes(A, [0'\\, 0'x, HC, LC]).
ir_fmt_index(none, N0, N0, N1) :- !, N1 is N0 + 1.
ir_fmt_index(P, N0, I, N0) :- I is P - 1.
%% ... the first argument that no conversion took, the highest of the formats' (max(J)), or none where one took them all or ran short
%% (all): clang's UncoveredArgHandler
ir_fmt_unc(all) :- !, nb_setval('$ir_fmt_unc', all).
ir_fmt_unc(max(J)) :- nb_getval('$ir_fmt_unc', U0), ( U0 == all -> true ; U0 = max(J0), J0 >= J -> true ; nb_setval('$ir_fmt_unc', max(J)) ).
%% ... the `*' amounts of a width and a precision: each an argument, an int after the promotions, or `field width should
%% have type 'int', but argument has type 'long'' and the walk ends; none left is `'*' specified field width is missing a
%% matching 'int' argument'
ir_fmt_amounts(_, W, P, C, FI, AI, DAs, CO, N0, Cov0, N, Cov, Go) :- ir_fmt_amount_arg(width, W, C, FI, AI, DAs, CO, N0, Cov0, N1, Cov1, G1),
    ( G1 == stop -> Go = stop, N = N1, Cov = Cov1 ; ir_fmt_amount_arg(precision, P, C, FI, AI, DAs, CO, N1, Cov1, N, Cov, Go) ).
ir_fmt_amount_arg(Wh, star(_, Q), C, FI, AI, DAs, CO, N0, Cov0, N, Cov, Go) :- DAs \== none, !, ( Q == next -> ir_fmt_index(none, N0, I, N) ; I is Q - 1, N = N0 ), length(DAs, NA),
    (   I >= NA -> ir_warn(fmt(C, at(FI, CO), amount_missing(Wh))), Go = stop, Cov = Cov0
    ;   Cov = [I|Cov0], nth0(I, DAs, A), J is AI + I,
        (   catch(( ccl_type_of(A, T0), ir_fmt_shown(A, T0, T1), ir_fmt_kind(T1, Kd) ), _, fail), Kd \== unknown, \+ ir_fmt_int_after(Kd) -> ir_fmt_promoted_type(T1, Kd, T2), ir_fmt_tx(T2, Tx), ir_warn(fmt(C, arg(J), amount_type(Wh, Tx))), Go = stop
        ;   Go = go ) ).
ir_fmt_amount_arg(_, star(_, Q), _, _, _, none, _, N0, Cov, N, Cov, go) :- !, ( Q == next -> N is N0 + 1 ; N = N0 ).
ir_fmt_amount_arg(_, _, _, _, _, _, _, N, Cov, N, Cov, go).
ir_fmt_int_after(K) :- memberchk(K, [bool, char, schar, uchar, short, ushort, int, uint]), !.
ir_fmt_int_after(enum(K, _)) :- ir_fmt_int_after(K).
ir_fmt_promoted_type(_, enum(_, U), U) :- !.
ir_fmt_promoted_type(_, K, base([], [int])) :- memberchk(K, [bool, char, schar, uchar, short, ushort]), !.
ir_fmt_promoted_type(_, float, base([], [double])) :- !.
ir_fmt_promoted_type(T, _, T).
%% ... the width, the precision, the flags and the length modifier that the conversion takes not (clang's hasValidFieldWidth,
%% hasValidPrecision, hasValid...Prefix, hasValidLengthModifier), each at its offset, and the flags that another hides
ir_fmt_shape(scanf, _, _, _, LM, Ch, C, FI) :- !, ir_fmt_lm_check(scanf, LM, Ch, C, FI).
ir_fmt_shape(printf, Fs, W, P, LM, Ch, C, FI) :-
    ( W = num(WO), Ch =:= 0'n -> ir_warn(fmt(C, at(FI, WO), amount_used(width, Ch))) ; W = star(WO, _), Ch =:= 0'n -> ir_warn(fmt(C, at(FI, WO), amount_used(width, Ch))) ; true ),
    ( P \== none, memberchk(Ch, `cpnC`) -> ir_fmt_amount_off(P, PO), ir_warn(fmt(C, at(FI, PO), amount_used(precision, Ch))) ; true ),
    forall(( member(F, [39, 48, 43, 32, 35, 45]), memberchk(f(F, FO), Fs), \+ ir_fmt_flag_ok(F, Ch) ), ir_warn(fmt(C, at(FI, FO), flag(F, Ch)))),
    ( memberchk(f(32, SO), Fs), memberchk(f(43, _), Fs) -> ir_warn(fmt(C, at(FI, SO), flag_ignored(32, 43))) ; true ),
    ( memberchk(f(48, ZO), Fs), memberchk(f(45, _), Fs) -> ir_warn(fmt(C, at(FI, ZO), flag_ignored(48, 45))) ; true ),
    ir_fmt_lm_check(printf, LM, Ch, C, FI).
ir_fmt_amount_off(num(O), O).
ir_fmt_amount_off(star(O, _), O).
ir_fmt_flag_ok(39, Ch) :- memberchk(Ch, `diufFgG`).
ir_fmt_flag_ok(48, Ch) :- memberchk(Ch, `diouxXbBaAeEfFgG`).
ir_fmt_flag_ok(43, Ch) :- memberchk(Ch, `diaAeEfFgG`).
ir_fmt_flag_ok(32, Ch) :- memberchk(Ch, `diaAeEfFgG`).
ir_fmt_flag_ok(35, Ch) :- memberchk(Ch, `oxXbBaAeEfFgG`).
ir_fmt_flag_ok(45, Ch) :- Ch =\= 0'n.
ir_fmt_lm_check(_, none, _, _, _) :- !.
ir_fmt_lm_check(K, lm(M, MO), Ch, C, FI) :- ( ir_fmt_lm_ok(K, M, Ch) -> true ; ir_warn(fmt(C, at(FI, MO), length(M, Ch))) ).
ir_fmt_lm_ok(_, M, Ch) :- memberchk(M, [hh, h, ll, q, j, z, t, w8, w16, w32, w64, wf8, wf16, wf32, wf64]), !, memberchk(Ch, `diouxXbBn`).
ir_fmt_lm_ok(printf, l, Ch) :- !, memberchk(Ch, `diouxXbBnaAeEfFgGcs`).
ir_fmt_lm_ok(scanf, l, Ch) :- !, memberchk(Ch, `diouxXbBnaAeEfFgGcs[`).
ir_fmt_lm_ok(scanf, m, Ch) :- !, memberchk(Ch, `csCS[`).
ir_fmt_lm_ok(_, 'L', Ch) :- memberchk(Ch, `aAeEfFgGdiouxX`).
%% ... THE ARGUMENT'S TYPE (ArgType::matchesType and checkFormatExpr): the type that the conversion and its length modifier
%% name, its words clang's, `'size_t' (aka 'unsigned long')'; and the argument's, before its promotion -- an enumeration
%% its underlying type, `underlying type', an array its pointer, a character literal of C a char --, held to it as clang
%% holds the promoted type and then the type before the promotion: the sign apart, a char, a short and a bool for an
%% int, a float for a double, a bool to `%c' its own words
ir_fmt_arg(K, Ch, LM, Tx, A, C, J) :- ir_fmt_want(K, Ch, LM, Want), Want \== none,
    ccl_type_of(A, T0), ir_fmt_shown(A, T0, T1), ir_fmt_kind(T1, U), U \== unknown,
    (   K == printf, Ch =:= 0'c, ( U == bool ; U = enum(bool, _) ), ( LM == none ; LM = lm(l, _) ) -> ir_warn(fmt(C, arg(J), bool_char(Tx)))
    ;   ir_fmt_lit_char(A, LM) -> ( Want = want(E, _), ir_fmt_m(E, int, match) -> true ; ir_fmt_words(Want, base([], [char]), no, W), ir_warn(fmt(C, arg(J), W)) )
    ;   ir_fmt_ok(Want, U) -> true
    ;   ( U = enum(_, UT) -> ir_fmt_words(Want, UT, yes, W) ; ir_fmt_words(Want, T1, no, W) ), ir_warn(fmt(C, arg(J), W)) ).
ir_fmt_lit_char(chr(V), LM) :- ccl_lang(c), integer(V), V >= 0, V =< 255, LM \= lm(hh, _).
ir_fmt_lit_char(wchr(V), LM) :- ccl_lang(c), \+ ccl_char_unsigned, integer(V), V >= 0, V =< 255, LM \= lm(hh, _).   % a wide one whose type is an int (1.6.110)
ir_fmt_words(want(_, Rep), T, Under, type(Rep, Tx, Under)) :- ir_fmt_tx(T, Tx).
ir_fmt_tx('$size_t', Tx) :- !, char_code(K, 1), atomic_list_concat(['__size_t'' (aka ''unsigned long', K], Tx).
ir_fmt_tx(T, Tx) :- ir_type_aka(T, Tx).
%% ... the decision: the promoted type first, then, where an integer promotion made it, the type before
ir_fmt_ok(want(E, _), U0) :- ( U0 = enum(U, _) -> true ; U = U0 ), ir_fmt_promote(U, P), ir_fmt_m(E, P, M1),
    (   M1 == match -> true
    ;   P \== U, memberchk(P, [int, uint]) -> ir_fmt_m(E, U, M2), ( M1 == promo -> \+ M2 == ptc ; M2 == match ; M2 == tc )
    ;   M1 == promo ).
ir_fmt_promote(K, int) :- memberchk(K, [bool, char, schar, uchar, short, ushort]), !.
ir_fmt_promote(float, double) :- !.
ir_fmt_promote(wchar, P) :- !, ( ccl_char_unsigned -> P = uint ; P = int ).   % C++'s wchar_t (1.6.110)
ir_fmt_promote(K, K).
ir_fmt_m(anychar, A, M) :- !, ( memberchk(A, [char, schar, uchar, bool]) -> M = match ; memberchk(A, [int, uint]) -> M = promo ; memberchk(A, [short, ushort, wchar]) -> M = ptc ; M = nomatch ).
ir_fmt_m(cstr, A, M) :- !, ( A = ptr(P, _), memberchk(P, [char, schar, uchar]) -> M = match ; M = nomatch ).
ir_fmt_m(wcstr, A, M) :- !, ( A = ptr(P, _), ir_fmt_wchar(P) -> M = match ; M = nomatch ).
ir_fmt_m(voidp, A, M) :- !, ( ( A = ptr(_, _) ; A == nullptr ) -> M = match ; M = nomatch ).
ir_fmt_m(ptrto(T), A, M) :- !, ( A = ptr(P, Q), Q \== const, ir_fmt_pointee(T, P) -> M = match ; M = nomatch ).
ir_fmt_m(T, A, M) :- ( A == T -> M = match ; ir_fmt_twin(A, T) -> M = match ; ir_fmt_m_(A, T, M) -> true ; M = nomatch ).
ir_fmt_m_(A, T, M) :- memberchk(A, [bool, char, schar, uchar]), memberchk(T, [short, ushort]), !, M = tc.
ir_fmt_m_(A, T, match) :- memberchk(A, [bool, char, schar, uchar]), memberchk(T, [schar, uchar]), !.
ir_fmt_m_(bool, T, promo) :- memberchk(T, [int, uint]), !.
ir_fmt_m_(A, T, promo) :- memberchk(A, [int, uint]), memberchk(T, [schar, uchar, short, ushort, wchar]), !.
ir_fmt_m_(char, T, promo) :- ccl_plain_char_unsigned([char]) -> T == uint ; T == int.
ir_fmt_m_(A, T, ptc) :- memberchk(A, [short, ushort]), memberchk(T, [schar, uchar]), !.
ir_fmt_m_(float, double, promo) :- !.
ir_fmt_m_(wchar, T, ptc) :- T \== wchar.
ir_fmt_twin(A, T) :- memberchk(A-T, [short-ushort, ushort-short, int-uint, uint-int, long-ulong, ulong-long, llong-ullong, ullong-llong, schar-uchar, uchar-schar]), !.
ir_fmt_pointee(T, P) :- ( P == T ; ir_fmt_twin(P, T) ), !.
ir_fmt_pointee(anychar, P) :- memberchk(P, [char, schar, uchar]), !.
ir_fmt_pointee(T, P) :- memberchk(T, [schar, uchar]), memberchk(P, [char, schar, uchar]), !.
ir_fmt_pointee(anyptr, ptr(_, _)) :- !.
ir_fmt_pointee(anyptr, cptr) :- !.
ir_fmt_wchar(P) :- ( ccl_lang(cpp) -> P == wchar ; catch(ccl_resolve_type(base([], [typedef(wchar_t)]), R), _, fail), ir_fmt_kind(R, K) -> P == K ; P == int ).
%% ... the argument's type as clang shows it: an array its element's pointer, a function its pointer, a literal of C a
%% `char *' and of C++ a `const char *'
ir_fmt_shown(wchr(_), _, T) :- ccl_lang(c), !, ir_fmt_wint(T).   % C's wide literals, the target's integer (1.6.110)
ir_fmt_shown(wstr(_), _, ptr([], T)) :- ccl_lang(c), !, ir_fmt_wint(T).
ir_fmt_shown(str(_), _, T) :- !, ( ccl_lang(cpp) -> T = ptr([], base([const], [char])) ; T = ptr([], base([], [char])) ).
ir_fmt_shown(X, _, '$size_t') :- compound(X), functor(X, F, 1), memberchk(F, [sizeof, sizeof_type, alignof_type, alignof_expr]), !.   % clang 23's sizeof, `'__size_t' (aka 'unsigned long')'
ir_fmt_shown(_, T0, T) :- ( T0 = arr(_, E) -> T = ptr([], E) ; catch(ccl_resolve_type(T0, R), _, fail), ( R = arr(_, E) -> T = ptr([], E) ; R = fn(_, _, _) -> T = ptr([], T0) ; ( R = ref(_, X) ; R = rref(_, X) ) -> T = X ; T = T0 ) ), !.
ir_fmt_shown(_, T, T).
ir_fmt_wint(T) :- ( ccl_char_unsigned -> T = base([], [unsigned, int]) ; T = base([], [int]) ).
%% ... a type's kind: an integer's or a floating type's, an enumeration's enum(Kind, Underlying), a pointer's ptr(Pointee,
%% const or none), other for a record; unknown for a _BitInt, a decimal, a vector, a complex and __float128, which no word
%% here names
ir_fmt_kind('$size_t', ulong) :- !.
ir_fmt_kind(T, K) :- catch(ccl_resolve_type(T, R), _, fail), ( ir_fmt_kind_(R, K0) -> K = K0 ; K = unknown ), !.
ir_fmt_kind(_, unknown).
ir_fmt_kind_(ptr(_, P), ptr(PK, Q)) :- !, ( catch(ccl_resolve_type(P, PR), _, fail) -> true ; PR = unknown ), ( PR = base(PQ, _), is_list(PQ), memberchk(const, PQ) -> Q = const ; Q = none ),
    ( PR = ptr(_, _) -> ( ir_fmt_cptr(PR) -> PK = cptr ; PK = ptr(x, none) ) ; PR = fn(_, _, _) -> PK = fn ; ir_fmt_kind_(PR, PK0) -> ( PK0 = enum(PK, _) -> true ; PK = PK0 ) ; PK = other ).
ir_fmt_kind_(arr(_, E), ptr(PK, Q)) :- !, ir_fmt_kind_(ptr([], E), ptr(PK, Q)).
ir_fmt_kind_(fn(_, _, _), ptr(fn, none)) :- !.
ir_fmt_kind_(base(_, [E]), enum(K, U)) :- compound(E), E =.. [F|_], memberchk(F, [enum]), ccl_enum_spec_members(E, Ms), !, ( is_list(Ms), \+ memberchk(enum_base(_), Ms), ccl_enum_best(Ms, U0) -> U = U0 ; ccl_enum_underlying(Ms, U) ), ir_fmt_kind_(U, K).   % clang's integer type of it, a C++ enum's of no negative value an unsigned int
ir_fmt_kind_(base(_, [E]), other) :- compound(E), E =.. [F|_], memberchk(F, [enum_class, struct, union, class]), !.
ir_fmt_kind_(base(_, [nullptr_t]), nullptr) :- !.
ir_fmt_kind_(base(_, S), K) :- is_list(S), \+ memberchk('_Complex', S), \+ ( member(X, S), compound(X), X = bitint(_) ),
    \+ ( member(X, S), memberchk(X, ['_Float16', '__float128', '_Decimal32', '_Decimal64', '_Decimal128', char8_t, char16_t, char32_t, void]) ),
    \+ ( member(X, S), compound(X) ), ir_fmt_kind_s(S, K).
ir_fmt_cptr(ptr(_, P)) :- catch(ccl_resolve_type(P, base(_, S)), _, fail), is_list(S), memberchk(char, S), !.   % a char's, a signed char's or an unsigned char's pointer (1.6.110)
ir_fmt_kind_s(S, bool) :- ( memberchk('_Bool', S) ; memberchk(bool, S) ), !.
ir_fmt_kind_s(S, wchar) :- memberchk(wchar_t, S), !.
ir_fmt_kind_s(S, K) :- memberchk(double, S), !, ( memberchk(long, S) -> K = ldouble ; K = double ).
ir_fmt_kind_s(S, float) :- memberchk(float, S), !.
ir_fmt_kind_s(S, K) :- memberchk('__int128', S), !, ( memberchk(unsigned, S) -> K = u128 ; K = i128 ).
ir_fmt_kind_s(S, K) :- memberchk(char, S), !, ( memberchk(unsigned, S) -> K = uchar ; memberchk(signed, S) -> K = schar ; K = char ).
ir_fmt_kind_s(S, K) :- memberchk(short, S), !, ( memberchk(unsigned, S) -> K = ushort ; K = short ).
ir_fmt_kind_s(S, K) :- ccl_count(long, S, 2), !, ( memberchk(unsigned, S) -> K = ullong ; K = llong ).
ir_fmt_kind_s(S, K) :- memberchk(long, S), !, ( memberchk(unsigned, S) -> K = ulong ; K = long ).
ir_fmt_kind_s(S, K) :- ( memberchk(int, S) ; memberchk(unsigned, S) ; memberchk(signed, S) ), !, ( memberchk(unsigned, S) -> K = uint ; K = int ).
%% ... the type that a conversion and its length modifier name, and its words, as clang's getArgType has them on an LP64
%% target -- intmax_t, ssize_t, ptrdiff_t and size_t a long's, wint_t an unsigned int, wchar_t an int --; none where it
%% names none, a length modifier that the conversion does not take leaving it as it is
ir_fmt_want(printf, Ch, LM, W) :- memberchk(Ch, `di`), !, ir_fmt_lm_name(LM, M), ( ir_fmt_sint(M, E, Rep) -> W = want(E, Rep) ; W = none ).
ir_fmt_want(printf, Ch, LM, W) :- memberchk(Ch, `ouxXbB`), !, ir_fmt_lm_name(LM, M), ( ir_fmt_uint(M, E, Rep) -> W = want(E, Rep) ; W = none ).
ir_fmt_want(printf, 0'c, LM, W) :- !, ( ( LM = lm(l, _) ; LM = lm(w, _) ) -> W = want(uint, '\'wint_t\' (aka \'unsigned int\')') ; LM == none -> W = want(int, '\'int\'') ; W = none ).
ir_fmt_want(printf, 0'C, _, want(int, '\'wchar_t\' (aka \'int\')')) :- ccl_lang(c), !.
ir_fmt_want(printf, 0'C, _, want(wchar, '\'wchar_t\'')) :- !.
ir_fmt_want(printf, 0's, LM, W) :- !, ( ( LM = lm(l, _) ; LM = lm(w, _) ) -> ir_fmt_wcstr(W) ; W = want(cstr, '\'char *\'') ).
ir_fmt_want(printf, 0'S, _, W) :- !, ir_fmt_wcstr(W).
ir_fmt_want(printf, 0'p, _, want(voidp, '\'void *\'')) :- !.
ir_fmt_want(printf, 0'n, LM, W) :- !, ir_fmt_lm_name(LM, M), ( memberchk(M, ['L', 'I', 'I32', 'I64', w]) -> W = none ; ir_fmt_sint(M, E, Rep) -> ir_fmt_ptr_rep(E, Rep, W) ; W = none ).
ir_fmt_want(printf, Ch, LM, W) :- memberchk(Ch, `aAeEfFgG`), !, ( LM = lm('L', _) -> W = want(ldouble, '\'long double\'') ; W = want(double, '\'double\'') ).
ir_fmt_want(scanf, Ch, LM, W) :- memberchk(Ch, `din`), !, ir_fmt_lm_name(LM, M), ( memberchk(M, ['I', w, m]) -> W = none ; M == hh -> W = want(ptrto(anychar), '\'char *\'') ; ir_fmt_sint(M, E, Rep) -> ir_fmt_ptr_rep(E, Rep, W) ; W = none ).
ir_fmt_want(scanf, Ch, LM, W) :- memberchk(Ch, `ouxXbB`), !, ir_fmt_lm_name(LM, M), ( memberchk(M, ['I', w, m]) -> W = none ; ir_fmt_uint(M, E, Rep) -> ir_fmt_ptr_rep(E, Rep, W) ; W = none ).
ir_fmt_want(scanf, Ch, LM, W) :- memberchk(Ch, `aAeEfFgG`), !, ( LM = lm(l, _) -> W = want(ptrto(double), '\'double *\'') ; LM = lm('L', _) -> W = want(ptrto(ldouble), '\'long double *\'') ; LM == none -> W = want(ptrto(float), '\'float *\'') ; W = none ).
ir_fmt_want(scanf, Ch, LM, W) :- memberchk(Ch, `cs[`), !, ( ( LM = lm(l, _) ; LM = lm(w, _) ) -> ir_fmt_wcstr(W) ; LM = lm(m, _) -> W = want(ptrto(cptr), '\'char **\'') ; LM == none -> W = want(ptrto(anychar), '\'char *\'') ; W = none ).
ir_fmt_want(scanf, Ch, _, W) :- memberchk(Ch, `CS`), !, ir_fmt_wcstr(W).
ir_fmt_want(scanf, 0'p, _, want(ptrto(anyptr), '\'void **\'')) :- !.
ir_fmt_want(_, _, _, none).
ir_fmt_lm_name(none, none) :- !.
ir_fmt_lm_name(lm(M, _), M).
ir_fmt_sint(M, E, Rep) :- memberchk(M-E-Rep, [none-int-'\'int\'', hh-anychar-'\'char\'', h-short-'\'short\'', l-long-'\'long\'', ll-llong-'\'long long\'', q-llong-'\'long long\'',
    'L'-llong-'\'long long\'', 'I64'-llong-'\'__int64\' (aka \'long long\')', 'I'-llong-'\'__int64\' (aka \'long long\')', 'I32'-int-'\'__int32\' (aka \'int\')', w8-schar-'\'int8_t\' (aka \'signed char\')', w16-short-'\'int16_t\' (aka \'short\')', w32-int-'\'int32_t\' (aka \'int\')', w64-long-'\'int64_t\' (aka \'long\')', w128-i128-'\'int128_t\' (aka \'__int128\')', wf8-schar-'\'int_fast8_t\' (aka \'signed char\')', wf16-short-'\'int_fast16_t\' (aka \'short\')', wf32-int-'\'int_fast32_t\' (aka \'int\')', wf64-long-'\'int_fast64_t\' (aka \'long\')', j-long-'\'intmax_t\' (aka \'long\')', z-long-'\'signed size_t\' (aka \'long\')', t-long-'\'ptrdiff_t\' (aka \'long\')']), !.
ir_fmt_uint(M, E, Rep) :- memberchk(M-E-Rep, [none-uint-'\'unsigned int\'', hh-uchar-'\'unsigned char\'', h-ushort-'\'unsigned short\'', l-ulong-'\'unsigned long\'', ll-ullong-'\'unsigned long long\'',
    q-ullong-'\'unsigned long long\'', 'L'-ullong-'\'unsigned long long\'', 'I64'-ullong-'\'unsigned __int64\' (aka \'unsigned long long\')', 'I'-ullong-'\'unsigned __int64\' (aka \'unsigned long long\')', 'I32'-uint-'\'unsigned __int32\' (aka \'unsigned int\')', w8-uchar-'\'uint8_t\' (aka \'unsigned char\')', w16-ushort-'\'uint16_t\' (aka \'unsigned short\')', w32-uint-'\'uint32_t\' (aka \'unsigned int\')', w64-ulong-'\'uint64_t\' (aka \'unsigned long\')', w128-u128-'\'uint128_t\' (aka \'unsigned __int128\')', wf8-uchar-'\'uint_fast8_t\' (aka \'unsigned char\')', wf16-ushort-'\'uint_fast16_t\' (aka \'unsigned short\')', wf32-uint-'\'uint_fast32_t\' (aka \'unsigned int\')', wf64-ulong-'\'uint_fast64_t\' (aka \'unsigned long\')', j-ulong-'\'uintmax_t\' (aka \'unsigned long\')', z-ulong-'\'size_t\' (aka \'unsigned long\')',
    t-ulong-'\'unsigned ptrdiff_t\' (aka \'unsigned long\')']), !.
ir_fmt_ptr_rep(E0, Rep0, want(ptrto(E), Rep)) :- ( E0 == anychar -> E = schar ; E = E0 ),
    (   E0 == anychar -> Rep = '\'signed char *\''
    ;   sub_atom(Rep0, B, _, A, '\' (aka \'') -> sub_atom(Rep0, 0, B, _, R1), sub_atom(Rep0, _, A, 0, R2), sub_atom(R2, 0, _, 2, R3), atomic_list_concat([R1, ' *\' (aka \'', R3, ' *\')'], Rep)
    ;   sub_atom(Rep0, 0, _, 1, R1), atomic_list_concat([R1, ' *\''], Rep) ).
ir_fmt_wcstr(want(wcstr, Rep)) :- ( ccl_lang(cpp) -> Rep = '\'wchar_t *\'' ; Rep = '\'wchar_t *\' (aka \'int *\')' ).
%% ... AND IN C++ THE FORMAT'S TYPE OF A VOID ARGUMENT (1.6.27, ir_void_vararg/2), as clang++ adds it: `printf("%d", f())' is
%% `cannot pass expression of type 'void' to variadic function; expected type from format string was 'int'' -- the call's
%% callee and arguments are the lowering's while it lowers them (ir_with_call/3), and the argument's type is the one that the
%% conversion that takes it names, by its position or in the order of the items, read as the warnings read them; a `*' amount's
%% and scanf's kin's none, as clang++ names none (1.6.109: the reader of 1.6.27 was a second one, of fewer conversions, and gave
%% an amount `int' and a positional argument the type of its place)
ir_format_expected(A, X) :- nb_current('$ir_vcall', c(id(F), Args)), atom(F), ir_fmt_fn(F, printf, FI, AI), AI > 0, nth1(FI, Args, FA), ir_fmt_literals(FA, [lit(Cs, B)|_]),
    nth1(J, Args, A0), A0 == A, !, P is J - AI, P >= 0, ir_fmt_scan(Cs, B, printf, Items), ir_fmt_consumed(Items, 0, Map), memberchk(P-R, Map), R \== none, ir_fmt_rep_words(R, X).
ir_fmt_consumed([], _, []).
ir_fmt_consumed([spec(_, Pos, _, W, P, LM, Ch, _, _)|Is], N0, Map) :- !, ir_fmt_star_idx(W, N0, N1, M1), ir_fmt_star_idx(P, N1, N2, M2),
    ( Ch =:= 0'm -> N3 = N2, M3 = [] ; ir_fmt_index(Pos, N2, I, N3), ( ir_fmt_want(printf, Ch, LM, want(_, R)) -> M3 = [I-R] ; M3 = [I-none] ) ),
    ir_fmt_consumed(Is, N3, Map0), append([M1, M2, M3, Map0], Map).
ir_fmt_consumed([invalid(_, _, _, Pos)|Is], N0, [I-none|Map]) :- !, ir_fmt_index(Pos, N0, I, N1), ir_fmt_consumed(Is, N1, Map).
ir_fmt_consumed([_|Is], N0, Map) :- ir_fmt_consumed(Is, N0, Map).
ir_fmt_star_idx(star(_, Q), N0, N, [I-none]) :- !, ( Q == next -> I = N0, N is N0 + 1 ; I is Q - 1, N = N0 ).
ir_fmt_star_idx(_, N, N, []).
%% ... a type's words with its quotes taken off, an aka's closed by the driver at its mark (dr_aka_close/2)
ir_fmt_rep_words(R, X) :- sub_atom(R, Bf, _, Af, '\' (aka \''), !, Bf1 is Bf - 1, sub_atom(R, 1, Bf1, _, T), sub_atom(R, _, Af, 0, Rest), sub_atom(Rest, 0, _, 2, Ak), char_code(K, 1), atomic_list_concat([T, '\' (aka \'', Ak, K], X).
ir_fmt_rep_words(R, X) :- sub_atom(R, 1, _, 1, X).
%% ... AND A GLOBAL'S INITIALIZER'S, which no lowering of an operator folds (ir_gconst/3): its shifts and divisions in their order
ir_ginit_warns(Init) :- Init \== none, !,   % ... a global scalar's constant that its type does not hold too (ir_ginit_conv/2)
    forall(( ck_sub_term(X, Init), ir_ginit_term(X) ), ir_ginit_term_warn(X)).
ir_ginit_warns(_).
%% A FLOATING CONSTANT THAT ITS TYPE DOES NOT HOLD (1.6.107; clang's -Wliteral-range): one that rounds to an infinity is `magnitude of
%% floating-point constant too large for type 'float'; maximum is 3.40282347E+38', one whose nonzero value rounds to zero `... too
%% small ...; minimum is 1.40129846E-45', a float's (`1e40f', `1e-46f'), a double's past its largest, a long double's by its text, in
%% a function and in a global's initializer. A float's double inside its literal is said not ('$ir_lit_inner'); a double that rounds
%% to zero the reader keeps as 0.0, and no word is said of it
ir_lit_mag_float(F) :- nb_setval('$ir_lit_inner', F), number(F), catch(( A is abs(F), ( A >= 3.4028235677973366e38 -> M = large ; A > 0.0, A =< 7.006492321624085e-46 -> M = small ) ), _, fail), !, ir_warn(lit_mag(M, float)).
ir_lit_mag_float(_).
ir_lit_mag_double(F) :- nb_current('$ir_lit_inner', F0), F0 == F, !, nb_setval('$ir_lit_inner', none).
ir_lit_mag_double(F) :- number(F), catch(abs(F) > 1.7976931348623157e308, _, fail), !, ir_warn(lit_mag(large, double)).
ir_lit_mag_double(_).
ir_ldbl_mag_warn(A) :- atom(A), catch(( ir_ld_log10(A, X), ir_type(base([], [long, double]), LL) ), _, fail), ir_ldbl_bounds(LL, Hi, Lo), ( X > Hi -> M = large ; X < Lo -> M = small ), !, ir_warn(lit_mag(M, ldbl(LL))).
ir_ldbl_mag_warn(_).
ir_ldbl_bounds(x86_fp80, 4932.0754422, -4950.7393186) :- !.
ir_ldbl_bounds(fp128, 4932.0754422, -4965.4897829) :- !.
ir_ldbl_bounds(double, 308.2547155, -323.6072533).
%% ... a decimal text's magnitude, as its base-10 logarithm: `1e4933' 4933; a hexadecimal one is none
ir_ld_log10(A, X) :- atom_codes(A, Cs0), exclude(ir_ld_suffix, Cs0, Cs), \+ ( Cs = [0'0, Xc|_], memberchk(Xc, [0'x, 0'X]) ),
    ( append(Ms, [E|Es], Cs), memberchk(E, [0'e, 0'E]) -> number_codes(Ex, Es) ; Ms = Cs, Ex = 0 ),
    exclude(==(0'.), Ms, Ds0), ( append(Ip, [0'.|_], Ms) -> length(Ip, NI) ; length(Ms, NI) ), ir_ld_lead(Ds0, NI, Ds, NI1), Ds = [D1|Rest], D1 > 0'0,
    length(Rest, NR), ( NR > 15 -> length(Take, 15), append(Take, _, Rest) ; Take = Rest ), number_codes(Mv, [D1, 0'.|Take]), X is log10(Mv) + Ex + NI1 - 1.
ir_ld_lead([0'0|Ds0], NI, Ds, NI1) :- !, NI0 is NI - 1, ir_ld_lead(Ds0, NI0, Ds, NI1).
ir_ld_lead(Ds, NI, Ds, NI).
ir_ld_suffix(C) :- memberchk(C, [0'l, 0'L, 0'f, 0'F]).
%% A STRING LITERAL PLUS AN INTEGER (1.6.107; clang's -Wstring-plus-int): `"abc" + x', of any integer, a constant in the literal's bound
%% too (1.6.109: clang 18 and 23 say it of `"abc" + 1', where 1.6.107 said none), is `adding 'int' to a string does not append to
%% the string' with clang's note; a wide, a UTF-16, a UTF-32 and a UTF-8 literal's too, and in a global's initializer (1.6.111,
%% ir_ginit_term_warn/1), of which it said none
ir_str_plus_warn(A, B) :- ( ir_str_lit(A, Cs), I = B ; ir_str_lit(B, Cs), I = A ), is_list(Cs), catch(( ccl_type_of(I, IT), ccl_resolve_type(IT, RI), ccl_is_integer(RI) ), _, fail),
    !, ir_type_aka(IT, S), ir_warn(str_plus(S)).
ir_str_plus_warn(_, _).
ir_str_lit(X, Cs) :- compound(X), X =.. [F, Cs], memberchk(F, [str, wstr, u16str, u32str, u8str]), !.
%% C'S CONDITIONAL OF A POINTER AND AN INTEGER, AND OF TWO INCOMPATIBLE POINTERS (1.6.114; C17 6.5.15/3 and /6, GNU's as clang
%% takes them): `c ? p : 7' is `pointer/integer type mismatch in conditional expression ('int *' and 'int')
%% [-Wconditional-type-mismatch]', the integer a pointer, a null pointer constant none; `c ? ip : fp' over an `int *' and a `float
%% *' is `pointer type mismatch ('int *' and 'float *') [-Wpointer-type-mismatch]', a pointer to void, a function's none. Each said
%% none, and `c ? 7 : p' was an int
ir_cond_mismatch_warn(A, TA, B, TB) :- \+ ccl_lang(cpp), ( ccl_is_pointer(TA), ccl_is_integer(TB), \+ ir_null_arm(B) ; ccl_is_integer(TA), ccl_is_pointer(TB), \+ ir_null_arm(A) ), !,
    ir_cond_arm_words(TA, SA), ir_cond_arm_words(TB, SB), ir_warn(cond_ptr_int(SA, SB)).   % an integer arm by its promoted type, `'int'' of a char, as clang names it
ir_cond_mismatch_warn(_, TA, _, TB) :- \+ ccl_lang(cpp), ccl_is_pointer(TA), ccl_is_pointer(TB), \+ ccl_void_ptr_quals(TA, _), \+ ccl_void_ptr_quals(TB, _),
    catch(( ccl_cond_pointers(TA, TB, T0), T0 == ptr([], base([], [void])) ), _, fail), !, ir_type_aka(TA, SA), ir_type_aka(TB, SB), ir_warn(cond_ptr_mismatch(SA, SB)).
ir_cond_mismatch_warn(_, TA, _, TB) :- \+ ccl_lang(cpp), ir_fn_pointee(TA, FA), ir_fn_pointee(TB, FB),   % ... and two pointers to functions of other types
    \+ catch(( ccl_type_canon(FA, K), ccl_type_canon(FB, K) ), _, fail), !, ir_type_aka(TA, SA), ir_type_aka(TB, SB), ir_warn(cond_ptr_mismatch(SA, SB)).
ir_cond_mismatch_warn(_, _, _, _).
%% ... in sizeof's operand too (1.6.115): its conditionals, typed and not walked, each as the lowering's walk asks it
ir_unevaluated_conds(E) :- forall(( ir_sub_cond(E, cond(_, A, B)), catch(( ccl_type_of(A, TA0), ccl_type_of(B, TB0) ), _, fail), TA0 \== unknown, TB0 \== unknown ),
    ( ccl_arm_decay(TA0, TA), ccl_arm_decay(TB0, TB), ir_cond_mismatch_warn(A, TA, B, TB) )).
ir_sub_cond(E, E) :- compound(E), E = cond(_, _, _).
ir_sub_cond(E, C) :- compound(E), E \= stmt_expr(_), E =.. [_|As], member(A, As), ir_sub_cond(A, C).
ir_cond_arm_words(T, S) :- ccl_is_integer(T), catch(ccl_promote(T, P), _, fail), !, ir_type_aka(P, S).
ir_cond_arm_words(T, S) :- ir_type_aka(T, S).
ir_fn_pointee(T, F) :- catch(ccl_resolve_type(T, ptr(_, P)), _, fail), catch(ccl_resolve_type(P, F), _, fail), F = fn(_, _, _), !.
ir_null_arm(X) :- ccl_null_constant(X), !.
ir_null_arm(X) :- catch(ccl_const_eval(X, V), _, fail), V == 0.
%% ... and a record beside another type, or two records of other types (6.5.15/3): clang's `incompatible operand types ('struct S'
%% and 'int')'
ir_cond_records_misfit(TA, TB) :- ( ccl_is_pointer(TA), ccl_is_float(TB) ; ccl_is_float(TA), ccl_is_pointer(TB) ), !.   % ... a floating arm beside a pointer
ir_cond_records_misfit(TA, TB) :- TA \== unknown, TB \== unknown, \+ ccl_void_typed(TA), \+ ccl_void_typed(TB), ( ir_record_arm(TA) ; ir_record_arm(TB) ),
    \+ catch(( ccl_strip_quals(TA, UA), ccl_strip_quals(TB, UB), ccl_type_canon(UA, K), ccl_type_canon(UB, K) ), _, fail).
ir_record_arm(T) :- catch(ccl_resolve_type(T, base(_, [S])), _, fail), ( S = struct(_, _) ; S = union(_, _) ), !.
%% AN ASSIGNMENT AS A CONDITION AND AN EMPTY BODY (1.6.107; clang's -Wparentheses and -Wempty-body): an if's, a while's, a do's and a
%% for's condition that is an assignment, `if (x = 2)', is `using the result of an assignment as a condition without parentheses'
%% with clang's two notes, at the `='; an if with no else and a switch whose body is `;' on the line of the `)' are `if statement has
%% empty body' with clang's note, at the `;'. The read keeps no parentheses and no `;''s line, so each is a candidate here, the K-th
%% of its kind at its statement's line ('$ir_kw_seen'), and the driver finds it among the file's tokens, its line there, and says
%% none where the parentheses wrap the assignment or the `;' stands on a line of its own (dr_token_line/4)
ir_cond_word(K, L, C) :- ( C = assign('=', _, _) -> ir_kw_warn(assign_cond(K), L) ; true ).
ir_kw_warn(W0, L) :- integer(L), L > 0, W0 =.. [F|As], ( nb_current('$ir_fn', Fn) -> true ; Fn = none ), ( nb_current('$ir_kw_seen', S0) -> true ; S0 = [] ),
    Key = k(Fn, F, As, L), ( memberchk(Key-N0, S0) -> N is N0 + 1 ; N = 1 ), nb_setval('$ir_kw_seen', [Key-N|S0]), append(As, [N], As1), W =.. [F|As1], !, ir_warn(W).
ir_kw_warn(_, _).
%% ... a range-based for's empty body, as each of its desugarings writes it: the element's declaration, then the program's `;', and
%% a step over the generated iterator or index, which no program can name (1.6.108)
ir_range_empty(Step, block([_, empty])) :- ck_sub_term(id(B), Step), atom(B), sub_atom(B, 0, 1, _, '$'), !.
%% AN INTEGER AND A POINTER CAST TO EACH OTHER ACROSS THEIR WIDTHS (1.6.107): an integer narrower than a pointer, no constant, no bool and
%% no enumeration, cast to a pointer is `cast to 'void *' from smaller integer type 'int' [-Wint-to-void-pointer-cast]' and
%% `[-Wint-to-pointer-cast]' for another pointer; in C a pointer cast to a narrower integer `cast to smaller integer type 'int' from
%% 'int *' [-Wpointer-to-int-cast]', from a void pointer `[-Wvoid-pointer-to-int-cast]', to an enumeration `[-Wpointer-to-enum-cast]',
%% and in C++ clang++'s error `cast from pointer to smaller type 'int' loses information' (ir_ptr_trunc_cast/3); each was cast with no
%% word
ir_cast_warn(T, E, T0) :- catch(( ccl_resolve_type(T, RT), ccl_resolve_type(T0, R0), ir_cast_warn_kind(RT, R0, E, W0) ), _, fail), !, ir_type_aka(T, S), ir_type_aka(T0, S0), W0 =.. [F|As], append(As, [S, S0], As1), W =.. [F|As1], ir_warn(W).
ir_cast_warn(_, _, _).
ir_cast_warn_kind(ptr(_, P), R0, E, int_to_ptr(K)) :- ccl_is_integer(R0), \+ ir_bool_type(R0), \+ ir_enum_rtype(R0), ccl_size_align(R0, Sz, _), Sz < 8,
    \+ catch(ccl_const_eval(E, _), _, fail), !, ( catch(ccl_resolve_type(P, base(_, [void])), _, fail) -> K = void ; K = plain ).
ir_cast_warn_kind(RT, R0, _, ptr_to_int(K)) :- ccl_lang(c), ( R0 = ptr(_, P) ; R0 = arr(_, P) ), ccl_is_integer(RT), \+ ir_bool_type(RT), ccl_size_align(RT, Sz, _), Sz < 8, !,
    ( ir_enum_rtype(RT) -> K = enum ; catch(ccl_resolve_type(P, base(_, [void])), _, fail) -> K = void ; K = plain ).
ir_enum_rtype(base(_, [E])) :- compound(E), ( E = enum(_, _) ; E = enum_class(_, _) ), !.
ir_ptr_trunc_cast(T, T0, S) :- catch(( ccl_resolve_type(T0, R0), ( R0 = ptr(_, _) ; R0 = arr(_, _) ), ccl_resolve_type(T, RT), ccl_is_integer(RT), \+ ir_bool_type(RT), ccl_size_align(RT, Sz, _), Sz < 8 ), _, fail),
    \+ ( nb_current('$ir_fn', F), atom(F), F \== file, ck_library_fn(F) ), !, ir_type_aka(T, S).
ir_ginit_term(bin(Op, _, _)) :- memberchk(Op, ['<<', '>>', '/', '%', '+', '-', '*']).
ir_ginit_term(neg(_)).
ir_ginit_term(float(_)).
ir_ginit_term(cast(base(_, [float]), float(_))).
ir_ginit_term(ldbl(_)).
ir_ginit_term_warn(bin(Op, A, B)) :- catch(ccl_type_of(A, TA), _, fail), catch(ccl_type_of(B, TB), _, fail), !, ( Op == '+' -> ir_str_plus_warn(A, B) ; true ), ir_arith_warn(Op, A, TA, B, TB).
ir_ginit_term_warn(neg(E)) :- catch(ccl_type_of(E, T), _, fail), !, ir_neg_warn(E, T).
ir_ginit_term_warn(cast(base(_, [float]), float(F))) :- !, ir_lit_mag_float(F).
ir_ginit_term_warn(float(F)) :- !, ir_lit_mag_double(F).
ir_ginit_term_warn(ldbl(A)) :- !, ir_ldbl_mag_warn(A).
ir_ginit_term_warn(_).
ir_ginit_conv(T1, Init) :- ir_ginit_cv(T1, Init, no).
%% BRACES AROUND A SCALAR'S INITIALIZER (1.6.122; C17 6.7.9/11, [dcl.init.aggr]; clang's InitListChecker, warn_braces_around_init
%% and warn_many_braces_around_init): a scalar SUB-OBJECT's item in braces of its own -- `struct S s = {{1}, 2};', an element's
%% `{{1}, 2}', a designated `.a = {1}' and C++20's `.a{1}', a pointer's `{"x"}' -- is `braces around scalar initializer
%% [-Wbraced-scalar-init]'; a scalar's value in two pairs or more -- `int g = {{2}};', a member's `{{{4}}, 5}' -- is `too many braces
%% around scalar initializer [-Wmany-braces-around-scalar-init]' for each pair past the first, and that member's first pair says
%% nothing. A scalar object's one pair, `int x = {5};', says nothing, and a character array's literal in braces is the literal. A
%% local's list says them where it is walked (ir_init/3, ir_init_sub/4), a global's and a static local's here, in the list's order
%% (ir_ginit_rec/4 places a record's items); the words are said at once, as clang's parse says them. Each said none
ir_gbraced_warns(T, Init) :- ( catch(ir_gbraced(T, Init, top), _, fail) -> true ; true ).
ir_gbraced(T1, Init, Lv) :- nonvar(Init), Init = init(Items), !,
    (   catch(ccl_resolve_type(T1, arr(_, E)), _, fail) -> ( Items = [item([], S)], catch(ir_char_array_lit(T1, S), _, fail) -> true ; forall(member(item(_, X), Items), ir_gbraced(E, X, sub)) )
    ;   catch(ccl_resolve_type(T1, R), _, fail), R = base(_, [S0]), ( S0 = struct(_, _) ; S0 = union(_, _) ), catch(ccl_members_of(R, Ms), _, fail)
    ->  ( catch(ir_ginit_rec(Items, Ms, 0, Ps0), _, fail) -> msort(Ps0, Ps), forall(member(p(_, _, MT, X, _), Ps), ir_gbraced(MT, X, sub)) ; true )
    ;   Items = [item([], X)], ir_braced_scalar(T1)
    ->  ( nonvar(X), X = init([item([], _)]) -> ir_warn(many_braces), ir_gbraced(T1, X, top) ; Lv == sub -> ir_warn(braced_scalar) ; true )
    ;   true ).
ir_gbraced(_, _, _).
ir_braced_scalar(T) :- catch(ccl_resolve_type(T, R), _, fail), \+ R = arr(_, _), \+ R = ref(_, _), \+ R = rref(_, _), \+ R = base(_, [vec(_, _, _)]), \+ ( R = base(_, S), catch(ccl_members_of(base([], S), _), _, fail) ), \+ catch(ccl_is_complex(R), _, fail), !.
%% ... A FILE'S constexpr OBJECT'S INITIALIZER IS A CONSTANT-EVALUATED CONTEXT (1.6.122; [expr.const]/14, clang's DiagRuntimeBehavior,
%% which says nothing there): `constexpr unsigned char u = 300;' and `constexpr short s = 70000;' at file scope or in a namespace
%% say no word, where the words were a const object's; a value as wide as its signed target, `constexpr signed char c = 200;', is
%% said, clang's parse saying it at once (ir_warn_at_once/1). A block's, a static local's and a class's member's say theirs
ir_ginit_conv_cx(T, Init) :- ccl_lang(cpp), nb_current('$ir_gbase', GB), nonvar(GB), GB = base(Q, _), is_list(Q), memberchk(constexpr, Q), !,   % the declaration's own specifiers ('$ir_gbase', ir_item/1)
    ( nb_current('$ir_warnings', W0) -> true ; W0 = [] ), ir_ginit_conv(T, Init), ( nb_current('$ir_warnings', W1) -> true ; W1 = [] ),
    ( append(New, W0, W1), New \== [] -> findall(W, ( member(W, New), ir_warn_at_once(W) ), Keep), append(Keep, W0, W2), nb_setval('$ir_warnings', W2) ; true ).
ir_ginit_conv_cx(T, Init) :- ir_ginit_conv(T, Init).
%% ... A RECORD'S ITEMS TOO, AND A LIST'S LATER ITEM FIRST (1.6.116; clang's AnalyzeImplicitConversions takes a list's items from the
%% right in the members' order, as a local's list says them, ir_ca_root/1, ir_sem_order/3): each item to its place's type, a record's by its members or its designator, an
%% elided member's items taken from the list (ir_ginit_rec/4); a character array's own list (not an elided one) says no word of a
%% value that the character's width holds signed or unsigned (ir_char_item_ok/2)
ir_ginit_cv(T1, Init, Eli) :-
    (   Init = init(Items), catch(ccl_resolve_type(T1, arr(_, E)), _, fail)
    ->  reverse(Items, RI), forall(( member(item([], X), RI), \+ ( Eli == no, X \= init(_), ir_char_item_ok(E, X) ) ), ir_ginit_cv(E, X, no))
    ;   Init = init(Items), catch(ccl_resolve_type(T1, R), _, fail), R = base(_, [S]), ( S = struct(_, _) ; S = union(_, _) ), catch(ccl_members_of(R, Ms), _, fail)
    ->  ir_ginit_rec(Items, Ms, 0, Ps0), msort(Ps0, Ps), reverse(Ps, RPs), forall(member(p(_, _, MT, X, E1), RPs), ir_ginit_cv(MT, X, E1))
    ;   Init = init([item([], X)]) -> ir_ginit_cv(T1, X, Eli)
    ;   Init \= init(_), Init \== none, catch(ccl_type_of(Init, ET), _, fail) -> ir_const_conv_warn(Init, ET, T1)
    ;   true ).
ir_ginit_rec([], _, _, []).
ir_ginit_rec([item(Ds, X)|Is], Ms, I, Ps) :- length(Is, Back),   % each pair by its member's place, then its item's
    (   ( Ds == [] -> I0 = I ; Ds = [field(F)], ccl_member_pos(Ms, F, 0, I0) ), I1 is I0 + 1, ccl_nth(I1, Ms, member(MT, _, _))
    ->  (   X \= init(_), catch(ccl_resolve_type(MT, MR), _, fail), MR = arr(B, ET), \+ ir_string_literal(X), catch(ccl_const_eval(B, K), _, fail), integer(K), K >= 1
        ->  K1 is K - 1, ir_elide_take(K1, Is, More, Rest), findall(item([], W), member(W, [X|More]), Sub), Bk is -Back, Ps = [p(I0, Bk, arr(int(K), ET), init(Sub), yes)|Ps1], ir_ginit_rec(Rest, Ms, I1, Ps1)
        ;   X \= init(_), catch(ccl_record_elided(MT, X), _, fail)
        ->  ccl_elide_record(MT, [item([], X)|Is], Sub, Rest), Bk is -Back, Ps = [p(I0, Bk, MT, init(Sub), yes)|Ps1], ir_ginit_rec(Rest, Ms, I1, Ps1)
        ;   Bk is -Back, Ps = [p(I0, Bk, MT, X, no)|Ps1], ir_ginit_rec(Is, Ms, I1, Ps1) )
    ;   Ps = [] ).
ir_char_item_ok(E, X) :- catch(ccl_resolve_type(E, base(_, S)), _, fail), memberchk(char, S), catch(ccl_const_eval(X, N), _, fail), integer(N),
    catch(ccl_size_of(E, Sz), _, fail), W is Sz * 8, Lo is -(1 << (W - 1)), Hi is 1 << W, N >= Lo, N < Hi.
%% ... AND A CONSTANT'S OVERFLOW (1.6.105; C17 6.5/5): `+', `-' and `*' over two integer constants whose signed result its type does
%% not hold, `overflow in expression; result is -2'147'483'648 with type 'int' [-Winteger-overflow]', the wrapped result in clang
%% 23's groups of three digits (ir_digit_groups/2), and a unary minus's too (ir_neg_warn/2); a signed shift of a constant whose
%% result needs more than the type's width and its sign, `signed shift result (0x100000000) requires 34 bits to represent, but
%% 'int' only has 32 bits [-Wshift-overflow]', and of a negative constant, `shifting a negative signed value is undefined
%% [-Wshift-negative-value]'
ir_arith_warn_kind(Op, _, TA, B, _, W) :- memberchk(Op, ['<<', '>>']), ccl_const_eval(B, N), integer(N), ccl_is_integer(TA),
    ( N < 0 -> W = shift_negative ; ccl_promote(TA, PT), ccl_size_align(PT, Sz, _), N >= Sz * 8 -> W = shift_overflow ), !.
ir_arith_warn_kind('<<', A, TA, B, _, W) :- ccl_is_integer(TA), ccl_promote(TA, PT), ir_signed(PT), ir_const_wrapped(A, PT, VA), ccl_const_eval(B, N), integer(N), N >= 0,
    ( VA < 0 -> W = shift_neg_value ; ccl_size_align(PT, Sz, _), Wd is Sz * 8, R is VA << N, ir_bit_length(R, BL), Bits is BL + 1, Bits > Wd + 1, format(atom(H), '0x~16R', [R]), ir_type_aka(PT, S), W = shift_result(H, Bits, S, Wd) ), !.
ir_arith_warn_kind(Op, _, TA, B, TB, W) :- memberchk(Op, ['/', '%']), ccl_is_integer(TA), ccl_is_integer(TB), ccl_const_eval(B, N), N == 0,
    ( Op == '/' -> W = div_zero(division) ; W = div_zero(remainder) ), !.
ir_arith_warn_kind(Op, A, TA, B, TB, overflow(G, S)) :- memberchk(Op, ['+', '-', '*']), ccl_is_integer(TA), ccl_is_integer(TB), ccl_usual(TA, TB, T), ir_signed(T),
    ir_const_wrapped(A, TA, VA), ir_const_wrapped(B, TB, VB), ( Op == '+' -> ccl_w_add(VA, VB, X) ; Op == '-' -> ccl_w_sub(VA, VB, X) ; ccl_w_mul(VA, VB, X) ),
    ir_wrap_wide(X, T, V), ir_wide_codes(X, CX), ir_wide_codes(V, CV), CX \== CV, ir_digit_groups(V, G), ir_type_aka(T, S).
%% ... A 64-BIT ONE TOO (1.6.111): the sum, the difference and the product by the evaluator's wide arithmetic, past 2^60 a big(Digits),
%% and its wrap to the type's width -- `9223372036854775807LL + 1' is `overflow in expression; result is -9'223'372'036'854'775'808 with
%% type 'long long''; the host's is/2 stopped with int_overflow past 2^63, and no word was said
ir_wrap_wide(X, T, V) :- ccl_size_align(T, Sz, _), N is Sz * 8, ( N >= 64 -> ccl_w_wrap(X, N, true, V) ; integer(X) -> ir_wrap_to(X, T, V) ; ccl_w_wrap(X, N, true, V) ).
ir_wide_codes(X, Cs) :- integer(X), !, number_codes(X, Cs).
ir_wide_codes(big(A), Cs) :- atom_codes(A, Cs).
%% an integer constant's value as its type holds it: the evaluator's sum is exact, and C's is the type's
ir_const_wrapped(E, T, V) :- ccl_const_eval(E, V0), integer(V0), ccl_promote(T, PT), ir_wrap_to(V0, PT, V).
ir_const_wrapped(E, T, V) :- ccl_const_eval(E, V0), V0 = big(_), ccl_promote(T, PT), ccl_size_align(PT, Sz, _), N is Sz * 8, ( ir_signed(PT) -> Sg = true ; Sg = false ), ccl_w_wrap(V0, N, Sg, V).   % past 2^60 (1.6.111)
ir_wrap_to(V0, T, V) :- ccl_size_align(T, Sz, _), N is Sz * 8, ( N >= 64 -> V = V0 ; M is V0 mod (1 << N), ( ir_signed(T), M >= 1 << (N - 1) -> V is M - (1 << N) ; V = M ) ).   % a 64-bit value as it is: the host's integers are not exact past 2^52, and its overflow is not asked
ir_bit_length(R, 0) :- R =< 0, !.
ir_bit_length(R, N) :- N is msb(R) + 1.
ir_digit_groups(V, G) :- ir_wide_codes(V, Cs0), ( Cs0 = [0'-|Cs] -> Sg = '-' ; Cs = Cs0, Sg = '' ), reverse(Cs, Rs), ir_groups3(Rs, Gs), reverse(Gs, Ds), atom_codes(D, Ds), atom_concat(Sg, D, G).
ir_groups3([A, B, C, D|T], [A, B, C, 0''|R]) :- !, ir_groups3([D|T], R).
ir_groups3(Cs, Cs).
%% a unary minus over a constant whose negation its signed type does not hold
ir_neg_warn(E, T0) :- catch(( ccl_resolve_type(T0, T), ccl_is_integer(T), ccl_promote(T, PT), ir_signed(PT), ir_const_wrapped(E, PT, V), X is -V, ir_wrap_to(X, PT, V1), V1 =\= X, ir_digit_groups(V1, G), ir_type_aka(PT, S) ), _, fail), !, ir_warn(overflow(G, S)).
ir_neg_warn(_, _).
%% the type that a message shows of an operand: an array's own, as clang shows it (`int[3]'), else the operand's type as
%% the lowering took it
ir_operand_shown(E, T, S) :- ( catch(ccl_type_of(E, S0), _, fail), S0 \== unknown, catch(ccl_resolve_type(S0, arr(_, _)), _, fail) -> S = S0 ; S = T ).
ir_binary_v(Op, VA, TA, LA, VB, TB, LB, V, T, LL) :-
    (   ( ir_vec_ll(LA) ; ir_vec_ll(LB) ) -> ir_vec_binary(Op, VA, TA, LA, VB, TB, LB, V, T, LL)   % a vector (0.162)
    ;   Op == '-', LA == ptr, LB == ptr ->                                          % p - q
            ir_elem(TA, E), ir_step_size(E, Sz), ir_long(T), LL = i64,
            ir_op1(ptrtoint, ptr, VA, i64, A1), ir_op1(ptrtoint, ptr, VB, i64, B1),
            ir_fresh(D), ir_ins([D, ' = sub i64 ', A1, ', ', B1]), ir_fresh(V), ir_ins([V, ' = sdiv exact i64 ', D, ', ', Sz])
    ;   memberchk(Op, ['+', '-']), LA == ptr -> ir_ptr_add(Op, VA, TA, VB, TB, LB, V), ir_decayed(TA, T), LL = ptr
    ;   Op == '+', LB == ptr -> ir_ptr_add('+', VB, TB, VA, TA, LA, V), ir_decayed(TB, T), LL = ptr
    ;   ccl_usual(TA, TB, T), ccl_decimal_kind(T, K) -> ir_type(T, LL), ir_convert(VA, TA, LA, T, LL, A1), ir_convert(VB, TB, LB, T, LL, B1), ir_dec_arith(Op, K, LL, A1, B1, V)   % decimals: libgcc's arithmetic (0.129)
    ;   ccl_usual(TA, TB, T0), ( memberchk(Op, ['<<', '>>']) -> ccl_promote(TA, T) ; T = T0 ),
        ir_type(T, LL), ir_convert(VA, TA, LA, T, LL, A1), ir_convert(VB, TB, LB, T, LL, B1),
        ir_arith_op(Op, T, LL, Ins), ir_fresh(V), ir_ins([V, ' = ', Ins, ' ', LL, ' ', A1, ', ', B1]) ).
%% THE OPERANDS THAT A BINARY OPERATOR TAKES (1.6.1; C17 6.5.5/2, 6.5.6/2 and /3, 6.5.7/2, 6.5.10/2 to 6.5.12/2, and
%% C++'s [expr.mul], [expr.add], [expr.shift], [expr.bit.and] alike): `*' and `/' take arithmetic operands; `%', `<<',
%% `>>', `&', `^' and `|' integer ones; `+' two arithmetic ones, or a pointer and an integer; `-' those, a pointer less an
%% integer, and two pointers to compatible types. Another pair is refused in clang's words, `invalid operands to binary
%% expression ('int' and 'const char *')', and two pointers to incompatible types subtracted are `'int *' and 'char *'
%% are not pointers to compatible types'. The binary expression asks its pair (ir_binary/9), an array operand shown by
%% its own type (`int[3]'), and a compound assignment its operator's pair (ir_assign_new/8). Through
%% 1.6.0 `1 << s' over a `const char *' shifted by the pointer's bits, `p * 2' and `p & 1' worked on an address, `p + q'
%% added two, and `cout << "a" << 1 << endl', whose first `<<' gives an int, shifted that int by `endl' with no word. A
%% vector's operands are its own rules' (0.162), and an operand of a kind not named here (a complex value's pair, which
%% `+', `-', `*' and `/' take apart first) is not asked; a pointer to a function plus an integer stays, as clang takes it
%% (GNU's arithmetic of such pointers). C ALONE: a type that C++'s desugaring gives is not always the program's -- the
%% reader types `auto d = p - f()', whose f's result is `auto', as p's pointer (ccl_type_of/2), and libc++ 22's
%% `__to_buffer' adds such a `d' to a pointer: the rule refused programs over <format> that 1.6.0 built and ran as
%% clang++ does
ir_binary_operands(_, SA, TA, LA, SB, TB, LB) :- ( ir_void_operand(TA, LA) ; ir_void_operand(TB, LB) ), !, ir_type_text(SA, A), ir_type_text(SB, B), ir_fail(binary_operands(A, B)).   % a void operand, C's and C++'s (1.6.14)
ir_binary_operands(Op, SA, TA, LA, SB, TB, LB) :- \+ ccl_lang(c), !,   % C++'s pairs that no guess of the reader's makes (1.6.28)
    ( ir_operand_kind(TA, LA, KA), ir_operand_kind(TB, LB, KB), ir_cpp_operands_bad(Op, KA, KB) -> ir_type_text(SA, A), ir_type_text(SB, B), ir_fail(binary_operands(A, B)) ; true ).
ir_binary_operands(Op, SA, TA, LA, SB, TB, LB) :- ir_operand_kind(TA, LA, KA), ir_operand_kind(TB, LB, KB),
    (   ir_operands_bad(Op, KA, KB) -> ir_type_text(SA, A), ir_type_text(SB, B), ir_fail(binary_operands(A, B))
    ;   Op == '-', KA == ptr, KB == ptr, \+ ir_pointees_compatible(TA, TB)
    ->  ir_type_text(SA, A), ir_type_text(SB, B), ir_fail(incompatible_pointers(A, B))
    ;   true ).
%% an operand's kind by its LLVM type, and a decimal's by its C type: a decimal's carrier is an integer (0.129)
ir_operand_kind(_, LL, vec) :- ir_vec_ll(LL), !.
ir_operand_kind(_, ptr, ptr) :- !.
ir_operand_kind(T, _, fp) :- catch(ccl_decimal_kind(T, _), _, fail), !.
ir_operand_kind(_, LL, fp) :- ir_fp_ll(LL), !.
ir_operand_kind(_, LL, rec) :- ir_named_ll(LL), !.
ir_operand_kind(_, LL, int) :- ir_bits(LL, _), !.
ir_operand_kind(_, _, other).
%% the pairs that an operator refuses; a vector or an operand of another kind asks nothing here
ir_operands_bad(_, KA, KB) :- ( memberchk(KA, [vec, other]) ; memberchk(KB, [vec, other]) ), !, fail.
ir_operands_bad(_, KA, KB) :- ( KA == rec ; KB == rec ), !.
ir_operands_bad(Op, KA, KB) :- memberchk(Op, ['*', '/']), !, ( KA == ptr ; KB == ptr ), !.
ir_operands_bad(Op, KA, KB) :- memberchk(Op, ['%', '<<', '>>', '&', '|', '^']), !, ( KA \== int ; KB \== int ), !.
ir_operands_bad('+', KA, KB) :- !, ( KA == ptr, KB \== int ; KB == ptr, KA \== int ), !.
ir_operands_bad('-', KA, KB) :- ( KB == ptr, KA \== ptr ; KA == ptr, KB == fp ), !.
%% ... IN C++, THE PAIRS THAT NO GUESS OF THE READER'S MAKES (1.6.28; [expr.mul], [expr.add], [expr.shift], [expr.bit.and]):
%% `*' and `/' over a pointer, `%', the shifts and the bitwise operators over a pointer or a floating value, a pointer and a
%% floating value added or subtracted, and an integer less a pointer, in clang++'s words, `invalid operands to binary
%% expression ('int *' and 'int')'. They were `not lowered yet: type(unknown)', LLVM's words (`shl ptr'), or built --
%% `d % 2' and `1 << d' over a double, `p + 1.5'. The reader's guess of an `auto' difference is a pointer, so the pairs of
%% two pointers and of a pointer and an integer stay C's alone (the topic above)
ir_cpp_operands_bad(Op, KA, KB) :- memberchk(Op, ['*', '/']), ( KA == ptr ; KB == ptr ), !.
ir_cpp_operands_bad(Op, KA, KB) :- memberchk(Op, ['%', '<<', '>>', '&', '|', '^']), ( memberchk(KA, [ptr, fp]) ; memberchk(KB, [ptr, fp]) ), !.
ir_cpp_operands_bad(Op, KA, KB) :- memberchk(Op, ['+', '-']), ( KA == ptr, KB == fp ; KB == ptr, KA == fp ), !.
ir_cpp_operands_bad('-', KA, ptr) :- KA == int, !.
%% two pointers' targets compatible, their qualifiers aside (C17 6.5.6/3); a type that is not known is not refused
ir_pointees_compatible(TA, TB) :- ( ir_pointee(TA, PA), ir_pointee(TB, PB) -> ck_same_type(PA, PB) ; true ).
ir_pointee(T, P) :- catch(ccl_resolve_type(T, R), _, fail), ( R = ptr(_, P) -> true ; R = arr(_, P) ).
ir_decayed(T, D) :- ccl_resolve_type(T, T1), ( T1 = arr(_, E) -> D = ptr([], E) ; D = T ).
ir_ptr_add(Op, P, PT, I, IT, IL, V) :-
    ir_elem(PT, E), ir_step_ll(E, EL), ir_convert(I, IT, IL, base([], [long]), i64, I1),
    ( Op == '-' -> ir_fresh(N), ir_ins([N, ' = sub i64 0, ', I1]) ; N = I1 ),
    ir_fresh(V), ir_ins([V, ' = getelementptr inbounds ', EL, ', ptr ', P, ', i64 ', N]).
%% signed overflow is undefined in C, so signed integer arithmetic is `nsw':
%% LLVM then widens loop counters and drops the sign extensions before an
%% index (every address is `inbounds' for the same reason: past the object
%% is undefined too); together a third of a B-tree's search time
ir_arith_op('+', T, LL, Ins) :- ( ir_fp_ll(LL) -> Ins = fadd ; ir_signed(T) -> Ins = 'add nsw' ; Ins = add ).
ir_arith_op('-', T, LL, Ins) :- ( ir_fp_ll(LL) -> Ins = fsub ; ir_signed(T) -> Ins = 'sub nsw' ; Ins = sub ).
ir_arith_op('*', T, LL, Ins) :- ( ir_fp_ll(LL) -> Ins = fmul ; ir_signed(T) -> Ins = 'mul nsw' ; Ins = mul ).
ir_arith_op('/', T, LL, Ins) :- ( ir_fp_ll(LL) -> Ins = fdiv ; ir_signed(T) -> Ins = sdiv ; Ins = udiv ).
ir_arith_op('%', T, LL, Ins) :- ( ir_fp_ll(LL) -> Ins = frem ; ir_signed(T) -> Ins = srem ; Ins = urem ).
ir_arith_op('&', _, _, and). ir_arith_op('|', _, _, or). ir_arith_op('^', _, _, xor). ir_arith_op('<<', _, _, shl).
ir_arith_op('>>', T, _, Ins) :- ( ir_signed(T) -> Ins = ashr ; Ins = lshr ).

%% ---- VECTOR TYPES (0.162) ------------------------------------------------------------------
%% GCC's `vector_size' and clang's `ext_vector_type' vectors are LLVM's own: the arithmetic, bitwise and shift operators lane by
%% lane (a scalar operand converted to the element and splatted, as clang does), a comparison a mask of the element's size whose
%% lanes are -1 or 0 (sext of the `<N x i1>' it makes), `-' and `~' lane by lane, a lane read and written through its address. A
%% lane wraps: clang's `add', never `add nsw'. A bool vector's lanes are bits: `& | ^' and `~' on it, its lanes read by value.
ir_vec_ll(LL) :- atom(LL), sub_atom(LL, 0, 1, _, '<'), \+ sub_atom(LL, 0, 2, _, '<{'), !.   % a vector's type, never a packed struct's `<{ ... }>' (0.135)
ir_vec_lane_ll(T, EL) :- ( ir_bool_vec(T) -> EL = i1 ; ccl_vector_parts(T, _, _, E), ir_type(E, EL) ).
ir_vec_indexed(A, VT) :- ccl_type_of(A, T0), T0 \== unknown, ccl_unref(T0, T1), ccl_resolve_type(T1, VT), VT = base(_, [vec(_, _, _)]), !.   % `v[i]' of a vector, a reference to one too
%% a vector converted: to itself nothing; to a vector of the same size its bits (GCC's and clang's cast); a scalar SPLATTED, as an
%% ext_vector_type takes it; anything else refused by name
ir_vec_convert(V, _, FL, _, TL, V) :- FL == TL, !.
ir_vec_convert(V, From, FL, To, TL, V1) :- ccl_size_of(From, S), ccl_size_of(To, S1), S =:= S1, ir_vec_bits(From, FL, B), ir_vec_bits(To, TL, B1), B =:= B1, !, ir_op1(bitcast, FL, V, TL, V1).   % the sizes asked unbound, then compared
ir_vec_convert(V, From, FL, To, TL, V1) :- \+ ir_vec_ll(FL), ccl_vector_parts(To, _, N, E), \+ ir_bool_vec(To), !, ir_type(E, EL), ir_convert(V, From, FL, E, EL, S), ir_vec_splat(S, EL, N, TL, V1).
ir_vec_convert(_, From, _, To, _, _) :- ir_fail(vector_conversion(From, To)).
ir_vec_bits(T, LL, B) :- ( ir_vec_ll(LL) -> ccl_vector_parts(T, _, N, _), ir_vec_lane_ll(T, EL), ir_lane_bits(EL, EB), B is N * EB ; ir_lane_bits(LL, B) ).
ir_lane_bits(LL, B) :- ( ir_bits(LL, B) -> true ; memberchk(LL-B, [float-32, double-64, half-16]) ).
%% one lane of a vector from a scalar: converted to the element, a bool lane the scalar's truth
ir_vec_lane(V, T0, L0, _, i1, S) :- !, ir_to_bool(V, T0, L0, B8), ir_fresh(S), ir_ins([S, ' = trunc i8 ', B8, ' to i1']).
ir_vec_lane(V, T0, L0, E, EL, S) :- ir_convert(V, T0, L0, E, EL, S).
ir_vec_splat(S, EL, N, LL, V) :- ir_fresh(I), ir_ins([I, ' = insertelement ', LL, ' poison, ', EL, ' ', S, ', i64 0']),
    ir_fresh(V), ir_ins([V, ' = shufflevector ', LL, ' ', I, ', ', LL, ' poison, <', N, ' x i32> zeroinitializer']).
%% the vector a binary operator works on: the vector operand's type, unqualified
ir_vec_operand_type(TA, LA, TB, T) :- ( ir_vec_ll(LA) -> T0 = TA ; T0 = TB ), ccl_resolve_type(T0, T1), ccl_strip_quals(T1, T).
ir_vec_side(V, _, L0, _, LL, _, _, V) :- L0 == LL, !.
ir_vec_side(V, T0, L0, T, LL, _, _, V1) :- ir_vec_ll(L0), !, ir_convert(V, T0, L0, T, LL, V1).
ir_vec_side(V, T0, L0, T, LL, N, _, V1) :- ccl_vector_parts(T, _, _, E), ir_vec_lane_ll(T, EL), ir_vec_lane(V, T0, L0, E, EL, S), ir_vec_splat(S, EL, N, LL, V1).
ir_vec_binary(Op, VA, TA, LA, VB, TB, LB, V, T, LL) :-
    ir_vec_operand_type(TA, LA, TB, T), ir_type(T, LL), ccl_vector_parts(T, _, N, E), ir_vec_lane_ll(T, EL),
    (   EL == i1 -> ( memberchk(Op-Ins, ['&'-and, '|'-or, '^'-xor]) -> true ; ir_fail(vector_operator(Op, T)) )   % a bool vector: its lanes' bits
    ;   memberchk(Op, ['+', '-', '*', '/', '%', '&', '|', '^', '<<', '>>']), \+ ( ir_fp_ll(EL), memberchk(Op, ['%', '&', '|', '^', '<<', '>>']) )
    ->  ir_arith_op(Op, E, EL, Ins0), ( atom_concat(Ins, ' nsw', Ins0) -> true ; Ins = Ins0 )
    ;   ir_fail(vector_operator(Op, T)) ),
    ir_vec_side(VA, TA, LA, T, LL, N, E, A1), ir_vec_side(VB, TB, LB, T, LL, N, E, B1),
    ir_fresh(V), ir_ins([V, ' = ', Ins, ' ', LL, ' ', A1, ', ', B1]).
%% a vector comparison: the mask, `sext' of the lanes' `<N x i1>' to the signed integer of the element's size (ccl_vector_mask/2)
ir_vec_cmp(Op, VA, TA, LA, VB, TB, LB, V, T, LL) :-
    ir_vec_operand_type(TA, LA, TB, VT), ir_type(VT, VL), ccl_vector_parts(VT, _, N, E), ir_vec_lane_ll(VT, EL),
    ( EL == i1 -> ir_fail(vector_operator(Op, VT)) ; true ),
    ir_vec_side(VA, TA, LA, VT, VL, N, E, A1), ir_vec_side(VB, TB, LB, VT, VL, N, E, B1),
    ( ir_fp_ll(EL) -> ir_fcmp(Op, VL, A1, B1, C) ; ( ir_signed(E) -> S = true ; S = false ), ir_icmp(Op, S, VL, A1, B1, C) ),
    ccl_vector_mask(VT, T), ir_type(T, LL), atomic_list_concat(['<', N, ' x i1>'], CL), ir_fresh(V), ir_ins([V, ' = sext ', CL, ' ', C, ' to ', LL]).
%% `-v' and `~v' lane by lane; `~' of a bool vector flips its lanes
ir_vec_unary(neg, V0, T, LL, V) :- ir_vec_lane_ll(T, EL), ( EL == i1 -> ir_fail(vector_operator('-', T)) ; ir_fp_ll(EL) -> ir_fresh(V), ir_ins([V, ' = fneg ', LL, ' ', V0]) ; ir_fresh(V), ir_ins([V, ' = sub ', LL, ' zeroinitializer, ', V0]) ).
ir_vec_unary(bitnot, V0, T, LL, V) :- ir_vec_lane_ll(T, EL), ( ir_fp_ll(EL) -> ir_fail(vector_operator('~', T)) ; true ), ccl_vector_parts(T, _, N, _),
    ( EL == i1 -> One = true ; One = '-1' ), atomic_list_concat([EL, ' ', One], Lane), ir_null_items(N, Lane, Ls), ir_join(Ls, ', ', Body),
    ir_fresh(V), ir_ins([V, ' = xor ', LL, ' ', V0, ', <', Body, '>']).
%% a braced initializer of a vector: its items lane by lane from the zero vector, each converted to the element (a bool lane its truth);
%% `[i] = x' moves the lane, as a designator does; the lanes past the items zero
ir_vec_init_value(Items, T, V) :- ir_type(T, LL), ccl_vector_parts(T, _, N, E), ir_vec_lane_ll(T, EL), ir_vec_items(Items, 0, N, E, EL, LL, zeroinitializer, V).
ir_vec_items([], _, _, _, _, _, V, V).
ir_vec_items([item(Ds, X)|Is], I0, N, E, EL, LL, V0, V) :-
    ( Ds = [at(int(K))|_] -> I = K ; I = I0 ),
    ( I >= N -> ir_fail(vector_initializer(N, I)) ; true ),
    ir_expr(X, XV0, XT, XL), ( ir_vec_ll(XL) -> ir_fail(vector_initializer(X)) ; true ),
    ir_vec_lane(XV0, XT, XL, E, EL, XV),
    ir_fresh(V1), ir_ins([V1, ' = insertelement ', LL, ' ', V0, ', ', EL, ' ', XV, ', i64 ', I]),
    I1 is I + 1, ir_vec_items(Is, I1, N, E, EL, LL, V1, V).
%% a vector global's constant: `<i32 1, i32 2, i32 0, i32 0>', each item folded as the element's global would be, the rest zero
ir_vec_gconst(Items, T, Text) :- ccl_vector_parts(T, _, N, E), ir_vec_lane_ll(T, EL), length(Ls0, N), ir_vec_glanes(Items, 0, E, EL, Ls0),
    findall(L, ( member(X, Ls0), ( var(X) -> ( EL == i1 -> L0 = false ; ir_zero(EL, L0) ) ; L0 = X ), atomic_list_concat([EL, ' ', L0], L) ), Ls), ir_join(Ls, ', ', Body), atomic_list_concat(['<', Body, '>'], Text).
ir_vec_glanes([], _, _, _, _).
ir_vec_glanes([item(Ds, X)|Is], I0, E, EL, Ls) :- ( Ds = [at(int(K))|_] -> I = K ; I = I0 ), I1 is I + 1,
    ( nth1(I1, Ls, C) -> true ; ir_fail(vector_initializer(I)) ),
    ( EL == i1 -> ( catch(ccl_const_eval(X, B), _, fail), integer(B) -> ( B =:= 0 -> C = false ; C = true ) ; ir_fail(global_init(X)) ) ; ir_gconst(X, E, C) ),
    ir_vec_glanes(Is, I1, E, EL, Ls).
%% the element conversion __builtin_convertvector makes, lane by lane: a bool vector from the lanes' truth, a bool vector's lanes
%% to 0 and 1, else the scalar rule of ir_convert/6 between the two element types
ir_vec_elem_convert(V, FT, FL, TT, TL, V1) :-
    ccl_vector_parts(FT, _, N, FE), ccl_vector_parts(TT, _, N, TE), ir_vec_lane_ll(FT, FEL), ir_vec_lane_ll(TT, TEL),
    (   FL == TL -> V1 = V
    ;   TEL == i1 -> ( ir_fp_ll(FEL) -> ir_fresh(V1), ir_ins([V1, ' = fcmp une ', FL, ' ', V, ', zeroinitializer']) ; ir_fresh(V1), ir_ins([V1, ' = icmp ne ', FL, ' ', V, ', zeroinitializer']) )
    ;   FEL == i1 -> ( ir_fp_ll(TEL) -> Op = uitofp ; Op = zext ), ir_op1(Op, FL, V, TL, V1)
    ;   ir_fp_ll(FEL), ir_fp_ll(TEL) -> ( ir_fp_wider(TEL, FEL) -> Op = fpext ; Op = fptrunc ), ir_op1(Op, FL, V, TL, V1)
    ;   ir_fp_ll(FEL) -> ( ir_signed(TE) -> Op = fptosi ; Op = fptoui ), ir_op1(Op, FL, V, TL, V1)
    ;   ir_fp_ll(TEL) -> ( ir_signed(FE) -> Op = sitofp ; Op = uitofp ), ir_op1(Op, FL, V, TL, V1)
    ;   ir_bits(FEL, FB), ir_bits(TEL, TB), FB > TB -> ir_op1(trunc, FL, V, TL, V1)
    ;   ir_bits(FEL, FB), ir_bits(TEL, TB), FB =:= TB -> V1 = V
    ;   ir_signed(FE) -> ir_op1(sext, FL, V, TL, V1)
    ;   ir_op1(zext, FL, V, TL, V1) ).
%% __builtin_reduce_*: LLVM's `llvm.vector.reduce' of the lanes, a signed or an unsigned max and min by the element, a floating one fmax
%% and fmin; a bool vector's and, or and xor its lanes' bits, the result a bool
ir_vec_reduce_name(Op, T, EL, Name) :-
    (   memberchk(Op, [max, min]), ir_fp_ll(EL) -> atom_concat(f, Op, I)
    ;   memberchk(Op, [max, min]) -> ccl_vector_parts(T, _, _, E), ( ir_signed(E) -> atom_concat(s, Op, I) ; atom_concat(u, Op, I) )
    ;   ir_fp_ll(EL) -> ir_fail(vector_reduce(Op, T))
    ;   I = Op ),
    ccl_vector_parts(T, _, N, _), ir_vec_mangle(EL, M), atomic_list_concat(['llvm.vector.reduce.', I, '.v', N, M], Name).
ir_vec_mangle(EL, M) :- ( EL == float -> M = f32 ; EL == double -> M = f64 ; EL == half -> M = f16 ; M = EL ).

%% ++ and --, on integers, floats and pointers; Slot the place stepped, which a C++ prefix step is (1.6.13, ir_lval_/4)
ir_step(E, Op, When, Slot, V, T, LL) :- ( ir_void_expr(E) -> ir_fail(step_record(Op, void)) ; true ),   % `f()++' (1.6.14): `cannot increment value of type 'void''
    ir_c_assignable(E), ir_lval(E, Slot, T, LL), ir_arr_target(T, step(Op)),   % the place taken ONCE, as a compound assignment's (0.112)
    ( ir_named_ll(LL) -> ir_type_text(T, A), ir_fail(step_record(Op, A)) ; true ),   % `sp++' over a record (1.6.1, ir_record_expr/2's words); in C++ too (1.6.130), where a plain struct's postfix step reached LLVM's parser
    ir_step_(Slot, Op, When, V, T, LL).
ir_step_(Slot, Op, When, V, T, LL) :- atom(Slot), ir_atomic_q(T), ir_int_ll(LL), !,   % `x++' on an `_Atomic' object: one atomicrmw (0.99)
    ir_fresh(Old), ir_ins([Old, ' = atomicrmw ', Op, ' ptr ', Slot, ', ', LL, ' 1 seq_cst']), ( When == pre -> ir_fresh(V), ir_ins([V, ' = ', Op, ' ', LL, ' ', Old, ', 1']) ; V = Old ).
ir_step_(Slot, Op, When, V, T, LL) :- atom(Slot), ir_atomic_q(T), memberchk(LL, [float, double, half, fp128]), !,   % ... and on an `_Atomic' FLOATING object, `atomicrmw fadd' or `fsub' of one, as clang's (0.206): it was a load and a store
    ir_rmw_fp(LL, Op, F), ir_fp_const(1.0, LL, One), ir_fresh(Old), ir_ins([Old, ' = atomicrmw ', F, ' ptr ', Slot, ', ', LL, ' ', One, ' seq_cst']),
    ( When == pre -> ir_fresh(V), ir_ins([V, ' = ', F, ' ', LL, ' ', Old, ', ', One]) ; V = Old ).
ir_step_(Slot, Op, When, V, T, LL) :- atom(Slot), ir_atomic_q(T), ir_cas_ll(LL, _), !,   % ... and any other `_Atomic' object, a pointer's and an x86 `long double's among them: a compare-exchange loop (0.208, ir_atomic_loop/6)
    ir_atomic_loop(Slot, T, LL, ir_step_new(Op, T, LL), Old, New), ( When == pre -> V = New ; V = Old ).
ir_step_(Slot, Op, When, V, T, LL) :-
    ir_load_slot(Slot, T, LL, Cur), ir_step_new(Op, T, LL, Cur, New), ir_store_slot(Slot, T, LL, New),
    ( When == pre -> V = New ; V = Cur ).
%% the value one step from Cur
ir_step_new(Op, T, LL, Cur, New) :-
    ir_fresh(New),
    (   ccl_decimal_kind(T, K) -> ( Op == add -> DOp = '+' ; DOp = '-' ), ir_dec_one(K, One), ir_dec_arith_into(DOp, K, LL, Cur, One, New)   % a decimal steps by its one (0.129)
    ;   LL == ptr -> ir_elem(T, El), ir_step_ll(El, ELL), ( Op == add -> D = 1 ; D = -1 ), ir_ins([New, ' = getelementptr inbounds ', ELL, ', ptr ', Cur, ', i64 ', D])
    ;   ir_fp_ll(LL) -> ( Op == add -> F = fadd ; F = fsub ), ir_fp_const(1.0, LL, One), ir_ins([New, ' = ', F, ' ', LL, ' ', Cur, ', ', One])
    ;   ir_signed(T) -> ir_ins([New, ' = ', Op, ' nsw ', LL, ' ', Cur, ', 1'])
    ;   ir_ins([New, ' = ', Op, ' ', LL, ' ', Cur, ', 1']) ).

%% ---- own arrays: the drains the source did not write ---------------------------------------
%% `own node *c[4]' holds owners the check cannot tell apart, so the lowering
%% keeps them: every non-null element freed (its own struct drained first)
%% when the struct holding the array is freed -- through one generated
%% function per struct with an own array, ccl_drain_<tag>(T *x), recursive as
%% the type is -- or when a local array's scope ends (a defer registered at
%% the declaration); the old element freed when one is overwritten; the slot
%% nulled when an element is moved out or handed to a consumer.
ir_own_elem(index(A, _)) :- ccl_type_of(A, AT), AT \== unknown, ck_own_array_type(AT).
%% ... and an own pointer of static storage, an own array of one element (1.6.126, the check's ck_static_slot/1): a global's or a
%% static local's own pointer, or an own pointer member of one held by value -- its store frees what it held, and its
%% move, its free and an own parameter null it
ir_own_elem(E) :- ( E = id(_) ; E = member(_, _) ), ir_static_place(E), catch(ccl_type_of(E, T), _, fail), T \== unknown, ck_own_type(T), ck_is_pointer_type(T), \+ ck_own_array_type(T).
ir_static_place(id(N)) :- atom(N), catch(ir_lookup(N, loc(Addr, _)), _, fail), atom(Addr), sub_atom(Addr, 0, 1, _, '@').
ir_static_place(member(E, _)) :- ir_static_place(E).
ir_static_place(index(E, _)) :- ir_static_place(E), catch(ccl_type_of(E, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, arr(_, _)), _, fail).   % an element of a global array of records (1.6.128): its own field is an own slot
ir_needs_drain(T) :- ccl_resolve_type(T, T1), T1 = base(_, [struct(_, _)]), ck_has_own_array(T1).
ir_struct_tag(T, Tag) :- ccl_resolve_type(T, base(_, [struct(Tag, _)])).
ir_drain_name(T, D) :- ir_struct_tag(T, Tag), atom_concat(ccl_drain_, Tag, D).
%% the functions: one per tagged struct in the symbol table with an own array
ir_drain_functions(Fns) :-
    ccl_tab_list('$ccl_tags', Tags),
    findall(F, ( member(Tag-Ms, Tags), Tag \== anon, Ms \== none, T = base([], [struct(Tag, Ms)]), ck_has_own_array(T), ir_drain_function(Tag, Ms, F) ), Fns).
ir_drain_function(Tag, Ms, function(0, static, base([], [void]), D, [param(ptr([], base([], [struct(Tag, none)])), x)], false, block(Loops))) :-
    atom_concat(ccl_drain_, Tag, D), ir_array_loops(Ms, id(x), arrow, Loops).
ir_array_loops([], _, _, []).
ir_array_loops([member(MT, F, _)|Ms], Base, How, Loops) :-
    ( How == arrow -> P = arrow(Base, F) ; P = member(Base, F) ),
    (   F \== anon, ck_own_array_type(MT) -> ir_array_bound(MT, Base, How, Bound), ir_drain_loop(P, MT, Bound, Loop), Loops = [Loop|Loops1]
    ;   F \== anon, ccl_resolve_type(MT, MT1), MT1 = base(_, [struct(_, _)]), ck_has_own_array(MT1) -> ccl_members_of(MT1, Sub), ir_array_loops(Sub, P, member, L0), append(L0, Loops1, Loops)
    ;   Loops = Loops1 ),
    ir_array_loops(Ms, Base, How, Loops1).
%% the bound of an own array member: its constant, or the sibling field it names (`own T *a[n]')
ir_array_bound(MT, Base, How, Bound) :-
    ccl_resolve_type(MT, arr(NE, _)),
    ( ck_const(NE, N) -> Bound = int(N) ; NE = id(B), ( How == arrow -> Bound = arrow(Base, B) ; Bound = member(Base, B) ) ).
%% for (int i = 0; i < Bound; i++) if (a[i]) { ccl_drain_T(a[i]); free(a[i]); }
ir_drain_loop(Path, T, Bound, for(0, decl(base([], [int]), [var(I, base([], [int]), int(0))]), bin('<', id(I), Bound), postinc(id(I)), if(0, Elem, block(Calls), none))) :-
    ccl_resolve_type(T, arr(_, ET)), ccl_gensym(i, I), Elem = index(Path, id(I)),
    (   ccl_resolve_type(ET, ptr(_, PT)), ir_needs_drain(PT), ir_drain_name(PT, D) -> Calls = [expr(0, call(id(D), [Elem])), expr(0, drain_free(Elem))]
    ;   Calls = [expr(0, drain_free(Elem))] ).
%% free(p) of a struct with an own array: the drain first
ir_drain_free(E, S) :-
    ck_strip_move(E, E0), ccl_type_of(E0, T), T \== unknown, ccl_resolve_type(T, ptr(_, PT)), ir_needs_drain(PT), ir_drain_name(PT, D),
    (   E = id(_) -> S = stmt_expr(block([expr(0, call(id(D), [E])), expr(0, drain_free(E))]))
    ;   ccl_gensym(drain, Tmp), ccl_base_of(T, Base),
        S = stmt_expr(block([declaration(0, none, Base, [var(Tmp, T, E)]), expr(0, call(id(D), [id(Tmp)])), expr(0, drain_free(id(Tmp)))])) ).
%% ... and a delete-expression's (0.202): its pointee's drain before the deallocation function (dealloc/3)
ir_dealloc_drain(X) :- ck_strip_move(X, X0), catch(( ccl_type_of(X0, T), T \== unknown, ccl_resolve_type(T, ptr(_, PT)) ), _, fail),
    ir_needs_drain(PT), ir_drain_name(PT, D), !, ir_expr(call(id(D), [X0]), _, _, _).
ir_dealloc_drain(_).
%% value-initialization's zero bytes over a new-expression's block (alloc/3, 0.202): LLVM's own `llvm.memset' of Size bytes at P
ir_zero_bytes(P, S) :- ir_expr(cast(base([], [unsigned, long]), S), SV, _, _),
    ir_note_extern('llvm.memset.p0.i64', raw('declare void @llvm.memset.p0.i64(ptr, i8, i64, i1)')),
    ir_ins(['call void @llvm.memset.p0.i64(ptr ', P, ', i8 0, i64 ', SV, ', i1 false)']).
%% an element handed to a consumer (free, fclose, an own parameter) is moved out: the slot nulled
%% A CALL OF A FUNCTION MARKED UNAVAILABLE, OR ANY USE OF ITS NAME (1.6.25; ccl_unavailable_note/2): clang's `'g' is
%% unavailable' and its message, the declaration's line in a note. C alone: C++'s callee is the desugaring's name
ir_unavailable_call(id(N)) :- atom(N), ir_fn_result_quals(N, Q), memberchk(unavailable(L, M, B), Q), !, ir_fail(unavailable(B, M, L)).   % C++'s, by the name it declares (1.6.26): a member's and an overload's
ir_unavailable_call(id(N)) :- atom(N), ( ccl_lang(c) -> true ; ir_plain_cpp_name(N) ), ir_fn_result_quals(N, Q),
    memberchk(unavailable(L, M), Q), !, ir_fail(unavailable(N, M, L)).
ir_unavailable_call(_).
%% A CALL OF A FUNCTION MARKED WITH GCC'S `error("msg")' (1.6.29; ccl_error_attr_note/1): clang's `call to 'f' declared with
%% 'error' attribute: msg', where it built. In C: C++ names the function with its parameters, `'f()''
%% ... AND ONLY AS CODE IS GENERATED (1.6.59): clang's `-fsyntax-only' gives neither this nor an alias's target's words, both
%% its code generation's; the driver's `-fsyntax-only' sets `'$ccl_codegen'' to no, and the IR cache's signature holds it
ir_codegen_off :- nb_current('$ccl_codegen', no).
%% A CODE GENERATION ERROR IS SAID AFTER ITS FUNCTION'S WORDS (1.6.115), as clang generates a function's code after its parse: the
%% first one noted ('$ir_cg_fail', ir_io_ranges/3) is thrown as the function's lowering ends (ir_item/1)
ir_cg_fail_now :- nb_current('$ir_cg_fail', f(What, W)), !, nb_setval('$ir_cg_fail', none), throw(error(not_lowered(What), W)).
ir_cg_fail_now.
ir_error_attr_call(_) :- ir_codegen_off, !.
ir_error_attr_call(id(N)) :- ccl_lang(c), atom(N), \+ nb_getval('$ir_dead', yes), ir_fn_result_quals(N, Q), memberchk(error_attr(M), Q), !, ir_fail(error_attr_call(N, M)).
ir_error_attr_call(id(N)) :- ccl_lang(cpp), atom(N), \+ nb_getval('$ir_dead', yes), ir_fn_result_quals(N, Q), memberchk(error_attr(M, S), Q), \+ ( ir_invoke_needed, \+ ir_nothrow_callee(N) ), !, ir_fail(error_attr_call(S, M)).   % C++'s by its spelling (1.6.44, cpp_error_attr_units/2), below
%% ... AND ONLY A PLAIN CALL, AS CLANG++'S (1.6.44): its back end marks the callee `dontcall-error' and asks the calls alone,
%% so that an invoke -- a call that may throw where a try or a destructor waits (ir_invoke_needed/0) -- builds: `D d;
%% k();' builds, and `k();' before `D d;' does not   % ... in a branch that clang's code generation emits (1.6.39, ir_dead_branch/3)
ir_error_attr_call(_).
ir_fn_result_quals(N, Q) :- catch(ccl_type_of(id(N), T), _, fail), T \== unknown, catch(ccl_resolve_type(T, fn(base(Q, _), _, _)), _, fail).
%% ... a C++ name that is the program's own spelling: no overload's key (`g.int'), no member's class (`C.g'), no mangled symbol
ir_plain_cpp_name(N) :- \+ sub_atom(N, _, _, _, '.'), \+ sub_atom(N, 0, 2, _, '_Z'), \+ sub_atom(N, 0, 1, _, '$').
ir_moved_args(F, Args, Args1) :-
    (   F = id(_) -> Callee = F
    ;   ccl_type_of(F, FT), FT \== unknown, ck_fn_params(FT, Ps) -> Callee = params(Ps)
    ;   Callee = none ),
    ir_moved_args_(Args, Callee, 1, Args1).
ir_moved_args_([], _, _, []).
ir_moved_args_([A|As], Callee, I, [A1|As1]) :-
    ( Callee \== none, ir_own_elem(A), ck_consumes(Callee, I) -> A1 = move(A) ; A1 = A ),
    I1 is I + 1, ir_moved_args_(As, Callee, I1, As1).
%% a[i] = R: ({ T *n = R; T **p = &a[i]; if (*p) { drain(*p); free(*p); } *p = n; }), the right side first (0.197)
ir_elem_assign(L, R, stmt_expr(block([declaration(0, none, Base, [var(N, ET, R)]),
                                      declaration(0, none, Base, [var(P, ptr([], ET), addr(L))]),
                                      if(0, deref(id(P)), block(Calls), none),
                                      expr(0, assign('=', deref(id(P)), id(N)))]))) :-
    ( L = index(A, _) -> ccl_type_of(A, AT), ccl_resolve_type(AT, arr(_, ET)) ; ccl_type_of(L, ET) ), ccl_base_of(ET, Base),   % an array's element's type, or the slot's own (1.6.126)
    ccl_gensym(slot, P), ccl_gensym(new, N),
    (   ccl_resolve_type(ET, ptr(_, PT)), ir_needs_drain(PT), ir_drain_name(PT, D) -> Calls = [expr(0, call(id(D), [deref(id(P))])), expr(0, drain_free(deref(id(P))))]
    ;   Calls = [expr(0, drain_free(deref(id(P))))] ).
%% a local own array: drained at every exit of its scope, as a defer
ir_array_defers([], _).
ir_array_defers([var(N, T, _)|Vs], Sto) :-
    ( Sto \== extern, ck_own_array_type(T) -> ccl_resolve_type(T, arr(NE, _)), ck_const(NE, K), ir_drain_loop(id(N), T, int(K), Loop), ir_defer_push(block([Loop])) ; true ),
    ir_array_defers(Vs, Sto).
%% THE LOWERING'S OWN `free' (0.307): an own array's store and its drain free an element with the C library's `free',
%% declared here where the program declares none -- an own array of FILE pointers in a file that includes <stdio.h>
%% alone was `not lowered yet: undeclared(free)', with no line
ir_free_known :- ( catch(ccl_declared(free, _), _, fail) -> true ; ccl_gdeclare([free-fn(base([], [void]), [param(ptr([], base([], [void])), p)], false)]) ).

%% ---- calls ------------------------------------------------------------------------------
%% THE VECTOR BUILTINS (0.162): `__builtin_convertvector(v, T)' lane by lane (ir_vec_elem_convert/6); `__builtin_shufflevector(a, b,
%% i...)' LLVM's shufflevector over the two, the indices folded (-1 a lane of no value, poison); `__builtin_reduce_*' LLVM's vector
%% reductions, the element answered (a bool vector's a bool). libc++ 21's vector algorithms are written on the three (simd_utils.h).
%% A BUILTIN CALLED WITH ANOTHER COUNT OF ARGUMENTS (1.6.81; ccl_builtin_count/4), in clang's words, before any clause takes it
ir_call(id(B), Args, _, _) :- ccl_builtin_count(B, Lo, Hi, F), length(Args, M), ( M < Lo ; M > Hi ), !,
    (   M < Lo -> ( F == at_least -> ir_fail(too_few_args_at_least(Lo, M)) ; ir_fail(too_few_args(Lo, M)) )
    ;   Lo =:= Hi -> ir_fail(too_many_args(Hi, M))
    ;   ir_fail(too_many_args_at_most(Hi, M)) ).
ir_call(id('__builtin_convertvector'), [X, type(T0)], V, T) :- !, ir_expr(X, XV, XT, XL), ccl_resolve_type(T0, T), ir_type(T, TL),
    ( ir_vec_ll(XL), ir_vec_ll(TL) -> ir_vec_elem_convert(XV, XT, XL, T, TL, V) ; ir_fail(vector_conversion(XT, T)) ).
ir_call(id('__builtin_shufflevector'), [A, B|Is], V, T) :- !, ir_expr(A, AV, AT, AL), ir_expr(B, BV, _, BL),
    ( ir_vec_ll(AL), AL == BL -> true ; ir_fail(vector_shuffle(A, B)) ),
    ccl_resolve_type(AT, AT1), ccl_vector_parts(AT1, K, _, E), length(Is, M), T = base([], [vec(K, M, E)]),
    findall(Ix, ( member(I, Is), ( catch(ccl_const_eval(I, N0), _, fail), integer(N0) -> ( N0 < 0 -> Ix = 'i32 poison' ; atom_concat('i32 ', N0, Ix) ) ; Ix = bad(I) ) ), Ixs),
    ( memberchk(bad(I1), Ixs) -> ir_fail(vector_shuffle_index(I1)) ; true ),
    ir_join(Ixs, ', ', Body), ir_fresh(V), ir_ins([V, ' = shufflevector ', AL, ' ', AV, ', ', BL, ' ', BV, ', <', M, ' x i32> <', Body, '>']).
ir_call(id(B), [X], V, RT) :- ccl_vec_reduce(B, Op), !, ir_expr(X, XV, XT, XL), ( ir_vec_ll(XL) -> true ; ir_fail(vector_reduce(B)) ),
    ccl_resolve_type(XT, XT1), ccl_vector_parts(XT1, _, _, E), ccl_resolve_type(E, RT), ir_vec_lane_ll(XT1, EL), ir_vec_reduce_name(Op, XT1, EL, Name),
    atomic_list_concat(['declare ', EL, ' @', Name, '(', XL, ')'], Decl), ir_note_extern(Name, raw(Decl)),
    ir_fresh(R), ir_ins([R, ' = call ', EL, ' @', Name, '(', XL, ' ', XV, ')']),
    ( EL == i1 -> ir_fresh(V), ir_ins([V, ' = zext i1 ', R, ' to i8']) ; V = R ).
%% THE BIT BUILTINS AT RUN TIME are LLVM's intrinsics -- 0.60 folded them where the argument was a constant:
%% __builtin_clz*, __builtin_ctz*, __builtin_popcount*, and the generic `g' forms, over the argument's own width; a
%% zero is defined (the count is the width), which is what libc++'s __countl_zero guards for in any case. An int
%% comes back, as C has it. The intrinsic's declaration is a raw line (an `i1' has no C spelling for the table).
ir_call(id(B), [X|Rest], V, base([], [int])) :- ir_bit_builtin(B, Intr), ( Rest = [] ; Rest = [_] ), !,   % the generic forms take a second argument: the value for a zero
    (   ccl_bit_param(B, PT) -> ir_expr(X, XV0, XT, XL0), ir_builtin_param(X, XT, PT), ir_type(PT, XL), ir_convert(XV0, XT, XL0, PT, XL, XV)   % over the parameter's type (1.6.89)
    ;   ir_expr(X, XV, XT, XL), ir_bitg_operands(X, XT, Rest) ),
    ir_bit_width(XL, W), atomic_list_concat(['llvm.', Intr, '.i', W], Name),
    (   Intr == ctpop -> atomic_list_concat(['declare i', W, ' @', Name, '(i', W, ')'], Decl), Extra = ''
    ;   atomic_list_concat(['declare i', W, ' @', Name, '(i', W, ', i1)'], Decl), Extra = ', i1 false' ),
    ir_note_extern(Name, raw(Decl)),
    ir_fresh(R), ir_ins([R, ' = call i', W, ' @', Name, '(i', W, ' ', XV, Extra, ')']),
    (   W =:= 32 -> C = R
    ;   W > 32 -> ir_fresh(C), ir_ins([C, ' = trunc i', W, ' ', R, ' to i32'])
    ;   ir_fresh(C), ir_ins([C, ' = zext i', W, ' ', R, ' to i32']) ),
    (   Rest = [Fb] -> ir_expr(Fb, FV0, FT, FL), ir_convert(FV0, FT, FL, base([], [int]), i32, FV),
        ir_fresh(Z), ir_ins([Z, ' = icmp eq i', W, ' ', XV, ', 0']), ir_fresh(V), ir_ins([V, ' = select i1 ', Z, ', i32 ', FV, ', i32 ', C])
    ;   V = C ).
%% ... AND GCC'S `ffs', `parity' AND `clrsb' (1.6.81; ccl_bit_builtin2/3), as clang's code generation emits them: `x ? cttz(x) + 1 :
%% 0', `ctpop(x) & 1' and `ctlz(x ^ (x >> (w - 1))) - 1', each over the argument brought to the parameter's type; they were undeclared
ir_call(id(B), [X], V, base([], [int])) :- ccl_bit_builtin2(B, K, PT), !, ir_expr(X, XV0, XT, XL0), ir_builtin_param(X, XT, PT), ir_type(PT, XL), ir_convert(XV0, XT, XL0, PT, XL, XV),
    ir_bit_width(XL, W), atomic_list_concat([i, W], IL),
    (   K == ffs -> atomic_list_concat(['llvm.cttz.', IL], N), atomic_list_concat(['declare ', IL, ' @', N, '(', IL, ', i1)'], D), ir_note_extern(N, raw(D)),
        ir_fresh(T0), ir_ins([T0, ' = call ', IL, ' @', N, '(', IL, ' ', XV, ', i1 true)']), ir_fresh(T1), ir_ins([T1, ' = add ', IL, ' ', T0, ', 1']),
        ir_fresh(Z), ir_ins([Z, ' = icmp eq ', IL, ' ', XV, ', 0']), ir_fresh(R), ir_ins([R, ' = select i1 ', Z, ', ', IL, ' 0, ', IL, ' ', T1])
    ;   K == parity -> atomic_list_concat(['llvm.ctpop.', IL], N), atomic_list_concat(['declare ', IL, ' @', N, '(', IL, ')'], D), ir_note_extern(N, raw(D)),
        ir_fresh(T0), ir_ins([T0, ' = call ', IL, ' @', N, '(', IL, ' ', XV, ')']), ir_fresh(R), ir_ins([R, ' = and ', IL, ' ', T0, ', 1'])
    ;   atomic_list_concat(['llvm.ctlz.', IL], N), atomic_list_concat(['declare ', IL, ' @', N, '(', IL, ', i1)'], D), ir_note_extern(N, raw(D)), Sh is W - 1,
        ir_fresh(A), ir_ins([A, ' = ashr ', IL, ' ', XV, ', ', Sh]), ir_fresh(Xo), ir_ins([Xo, ' = xor ', IL, ' ', XV, ', ', A]),
        ir_fresh(T0), ir_ins([T0, ' = call ', IL, ' @', N, '(', IL, ' ', Xo, ', i1 false)']), ir_fresh(R), ir_ins([R, ' = sub ', IL, ' ', T0, ', 1']) ),
    ( W =:= 32 -> V = R ; W > 32 -> ir_fresh(V), ir_ins([V, ' = trunc ', IL, ' ', R, ' to i32']) ; ir_fresh(V), ir_ins([V, ' = zext ', IL, ' ', R, ' to i32']) ).
%% THE BYTE SWAPS ARE LLVM'S `llvm.bswap' (0.206; ccl_bswap_builtin/3): the argument brought to the width, its bytes reversed
ir_call(id(B), [X], V, RT) :- ccl_bswap_builtin(B, W, RT), !, ir_expr(X, XV0, XT, XL), ir_builtin_param(X, XT, RT), atomic_list_concat([i, W], IL), ir_convert(XV0, XT, XL, RT, IL, XV),
    atomic_list_concat(['llvm.bswap.', IL], Name), atomic_list_concat(['declare ', IL, ' @', Name, '(', IL, ')'], Decl), ir_note_extern(Name, raw(Decl)),
    ir_fresh(V), ir_ins([V, ' = call ', IL, ' @', Name, '(', IL, ' ', XV, ')']).
%% ... AND THE GENERIC ONE, clang 23's `__builtin_bswapg' (1.6.21; libc++ 23's std::byteswap is written on it): the argument's
%% own type, its bytes reversed, a byte its own value
ir_call(id('__builtin_bswapg'), [X], V, RT) :- !, ir_expr(X, XV, XT, XL), ccl_unref(XT, XT1), ccl_resolve_type(XT1, RT),
    (   XL == i8 -> V = XV
    ;   atomic_list_concat(['llvm.bswap.', XL], Name), atomic_list_concat(['declare ', XL, ' @', Name, '(', XL, ')'], Decl), ir_note_extern(Name, raw(Decl)),
        ir_fresh(V), ir_ins([V, ' = call ', XL, ' @', Name, '(', XL, ' ', XV, ')']) ).
%% THE INTEGER ABSOLUTE VALUES ARE LLVM'S `llvm.abs' (1.6.21; ccl_abs_builtin/2): the argument brought to the parameter's
%% type, the minimum poison, as clang's call has it (C's abs of INT_MIN is undefined)
ir_call(id(B), [X], V, RT) :- ccl_abs_builtin(B, RT), !, ir_expr(X, XV0, XT, XL), ir_builtin_param(X, XT, RT), ir_type(RT, IL), ir_convert(XV0, XT, XL, RT, IL, XV),
    atomic_list_concat(['llvm.abs.', IL], Name), atomic_list_concat(['declare ', IL, ' @', Name, '(', IL, ', i1)'], Decl), ir_note_extern(Name, raw(Decl)),
    ir_fresh(V), ir_ins([V, ' = call ', IL, ' @', Name, '(', IL, ' ', XV, ', i1 true)']).
%% THE SATURATING SUM AND DIFFERENCE ARE LLVM'S `llvm.sadd.sat', `llvm.uadd.sat', `llvm.ssub.sat' and `llvm.usub.sat' (0.227;
%% ccl_sat_builtin/2): both operands brought to the first one's type, signed or unsigned as that type is, the result of its width
ir_call(id(B), [X, Y], V, RT) :- ccl_sat_builtin(B, Op), !, ir_expr(X, XV0, XT, XL), ir_expr(Y, YV0, YT, YL),
    ccl_unref(XT, XT1), ccl_resolve_type(XT1, RT), ir_type(RT, IL), ir_convert(XV0, XT, XL, RT, IL, XV), ir_convert(YV0, YT, YL, RT, IL, YV),
    ( ir_signed(RT) -> S = s ; S = u ), atomic_list_concat(['llvm.', S, Op, '.sat.', IL], Name),
    atomic_list_concat(['declare ', IL, ' @', Name, '(', IL, ', ', IL, ')'], Decl), ir_note_extern(Name, raw(Decl)),
    ir_fresh(V), ir_ins([V, ' = call ', IL, ' @', Name, '(', IL, ' ', XV, ', ', IL, ' ', YV, ')']).
%% THE OVERFLOW BUILTINS, `__builtin_add_overflow(a, b, &r)' and kin, which C23's <stdckdint.h> is written on
%% (`ckd_add(&r, a, b)'): the exact result, computed in i128 over the operands widened by their own signedness (a
%% 64-bit product fits), stored truncated to the result's type, and a bool saying whether that truncation lost
%% anything -- the value read back and widened again differs from the exact one. Any integer types on either side.
ir_call(id(B), [A, C, R], V, base([], [bool])) :- ccl_overflow_builtin(B, Op), !,
    ir_expr(A, AV, AT, AL), ir_overflow_operand(AT), ir_expr(C, CV, CT, CL), ir_overflow_operand(CT), ir_expr(R, RV, RT, _),   % clang's words of an operand and a result of no integer (1.6.81)
    ccl_resolve_type(RT, RT1), ( RT1 = ptr(_, ET0), ccl_resolve_type(ET0, ET), ET = base(EQ, _), \+ memberchk(const, EQ), ir_overflow_int(ET) -> true ; ccl_unref(RT, RT2), ir_type_aka(RT2, RS), ir_fail(overflow_result_arg(RS)) ), ir_type(ET, EL),
    ir_widen128(AV, AT, AL, AW), ir_widen128(CV, CT, CL, CW),
    ir_fresh(X), ir_ins([X, ' = ', Op, ' i128 ', AW, ', ', CW]),
    ( EL == i128 -> T = X ; ir_fresh(T), ir_ins([T, ' = trunc i128 ', X, ' to ', EL]) ),
    ir_ins(['store ', EL, ' ', T, ', ptr ', RV]),
    ir_widen128(T, ET, EL, Y),
    ir_fresh(Cm), ir_ins([Cm, ' = icmp ne i128 ', X, ', ', Y]),
    ir_fresh(V), ir_ins([V, ' = zext i1 ', Cm, ' to i8']).
%% FLT_ROUNDS (C 5.2.4.2.2/8, C23 5.2.5.3.3; 0.194): `__builtin_flt_rounds()', the CURRENT rounding direction, as clang's
%% <float.h> reads it -- LLVM's own intrinsic, which fesetround moves; it was the constant 1
ir_call(id('__builtin_flt_rounds'), [], V, base([], [int])) :- !, ir_note_extern('llvm.get.rounding', raw('declare i32 @llvm.get.rounding()')), ir_fresh(V), ir_ins([V, ' = call i32 @llvm.get.rounding()']).
%% CLANG'S SOURCE-LOCATION BUILTINS IN C (0.201): `__builtin_FILE()', `__builtin_FILE_NAME()', `__builtin_LINE()',
%% `__builtin_COLUMN()' and `__builtin_FUNCTION()' answer their own place, which no default argument moves in C (the
%% desugaring's cpp_srcloc_value/3 in C++): the file the compiler was given and its base name, the builtin's line and column
%% found in the statement's text (cpp_srcloc_place/5), the function's name
ir_call(id(B), [], V, T) :- cpp_srcloc_builtin(B, K), !, ( nb_current('$ccl_src_file', File), atom(File) -> true ; File = '' ), nb_getval('$ir_line', L0),
    ( catch(cpp_srcloc_place(File, L0, tok(B, call), Line, Col), _, fail) -> true ; Line = L0, Col = 1 ),
    (   K == line -> format(atom(V), '~w', [Line]), T = base([], [unsigned])
    ;   K == column -> format(atom(V), '~w', [Col]), T = base([], [unsigned])
    ;   ( K == file -> A = File ; K == file_name -> atomic_list_concat(Ps, '/', File), last(Ps, A) ; nb_getval('$ir_fn', A) ),
        ccl_atom_bytes(A, Cs), ir_expr(str(Cs), V, _, _), T = ptr([], base([const], [char])) ).
%% `__builtin_unreachable()' -- C23's `unreachable()' in <stddef.h> -- is LLVM's terminator of that name
ir_call(id('__builtin_unreachable'), [], none, base([], [void])) :- !, ir_end(['unreachable']).
%% THE TRAPS (1.6.10; ccl_trap_builtin/4): `__builtin_trap()' is LLVM's `llvm.trap', which does not return, and its block ends
%% there as after `__builtin_unreachable()'; clang 19's `__builtin_verbose_trap(category, message)' is the same trap, its two
%% arguments constant strings that the program never reads (ir_trap_strings/2) -- under `-g' the trap's place is in an
%% artificial function, `__clang_trap_msg$CATEGORY$MESSAGE', inlined where the call stands, which a debugger shows as the
%% reason the program stopped (ir_trap_call/2); `__builtin_debugtrap()' is LLVM's `llvm.debugtrap', a breakpoint after which
%% the program goes on. A call of another count is refused in clang's words, in C and in C++ (ir_arg_count/4 of a builtin), and
%% the name taken as a value (ir_undeclared/1). libc++'s hardening modes are written on them: an assertion of the fast and the
%% extensive mode is `__builtin_verbose_trap("libc++", "FILE:LINE: assertion ... failed: ...\n")' in libc++ 21 and 22, and
%% `((void)message, __builtin_trap())' in libc++ 18, where the debug mode's calls __libcpp_verbose_abort. They were `undeclared',
%% and `-D_LIBCPP_HARDENING_MODE=_LIBCPP_HARDENING_MODE_FAST' refused a program that indexes a vector
ir_call(id(B), Args, none, base([], [void])) :- atom(B), ccl_trap_builtin(B, Ps, I, After), !, ir_arg_count(builtin(B), Ps, false, Args),
    ( B == '__builtin_verbose_trap' -> ir_trap_strings(Args, Ss) ; Ss = [] ),
    atomic_list_concat(['declare void @', I, '()'], Decl), ir_note_extern(I, raw(Decl)), ir_trap_call(I, Ss),
    ( After == ends -> ir_end(['unreachable']) ; true ).
%% `__builtin_expect(e, c)' and `__builtin_expect_with_probability(e, c, p)' (0.225): e's value as a long, through LLVM's
%% `llvm.expect.i64' over c, as clang has it (the probability dropped) -- Apple's <assert.h> writes `assert' over it
ir_call(id(B), [E, C|_], V, base([], [long])) :- memberchk(B, ['__builtin_expect', '__builtin_expect_with_probability']), !,
    ir_expr(E, EV0, ET, EL), ir_convert(EV0, ET, EL, base([], [long]), i64, EV),
    ir_expr(C, CV0, CT, CL), ir_convert(CV0, CT, CL, base([], [long]), i64, CV),
    ir_note_extern('llvm.expect.i64', raw('declare i64 @llvm.expect.i64(i64, i64)')),
    ir_fresh(V), ir_ins([V, ' = call i64 @llvm.expect.i64(i64 ', EV, ', i64 ', CV, ')']).
%% CLANG'S BUILTINS OF HINTS AND SIZES (1.6.81; clang's Builtins.td and CGBuiltin.cpp): `__builtin_constant_p(x)' was `call to
%% undeclared function'; it is 1 where x is a constant, 0 where x has an effect, which it does not run, and else LLVM's
%% `llvm.is.constant' over x's value, as clang emits it -- false at -O0, folded where the optimizer finds x constant.
%% `__builtin_prefetch(p, rw, locality)' is `llvm.prefetch' (rw 0 and locality 3 where they are left out),
%% `__builtin_object_size(p, type)' `llvm.objectsize', the least size for a type of 2 or 3, and
%% `__builtin_assume_aligned(p, a)' p itself, a `void *'
ir_call(id('__builtin_constant_p'), [X], V, base([], [int])) :- !,
    (   catch(ccl_const_eval(X, _), _, fail) -> V = 1
    ;   ck_sub_term(S, X), compound(S), ( S = call(_, _) ; S = assign(_, _, _) ; memberchk(S, [preinc(_), predec(_), postinc(_), postdec(_)]) ) -> V = 0
    ;   ir_expr(X, XV, _, XL), ( XL == ptr -> Suf = p0 ; Suf = XL ), memberchk(Suf, [i8, i16, i32, i64, float, double, p0])
    ->  atomic_list_concat(['llvm.is.constant.', Suf], I), atomic_list_concat(['declare i1 @', I, '(', XL, ')'], D), ir_note_extern(I, raw(D)),
        ir_fresh(B), ir_ins([B, ' = call i1 @', I, '(', XL, ' ', XV, ')']), ir_fresh(V), ir_ins([V, ' = zext i1 ', B, ' to i32'])
    ;   V = 0 ).
ir_call(id('__builtin_prefetch'), [P|Rest], none, base([], [void])) :- !, ir_expr(P, PV, _, _),
    ( Rest = [RW|R1] -> ir_const_int(RW, W) ; W = 0, R1 = [] ), ( R1 = [Lc|_] -> ir_const_int(Lc, K) ; K = 3 ),
    ir_note_extern('llvm.prefetch.p0', raw('declare void @llvm.prefetch.p0(ptr, i32, i32, i32)')),
    ir_ins(['call void @llvm.prefetch.p0(ptr ', PV, ', i32 ', W, ', i32 ', K, ', i32 1)']).
ir_call(id(B), [P, Ty], V, base([], [unsigned, long])) :- memberchk(B-Dy, ['__builtin_object_size'-false, '__builtin_dynamic_object_size'-true]), !, ir_expr(P, PV, _, _), ir_const_int(Ty, T),
    ( T /\ 2 =:= 0 -> Min = false ; Min = true ),
    ir_note_extern('llvm.objectsize.i64.p0', raw('declare i64 @llvm.objectsize.i64.p0(ptr, i1, i1, i1)')),
    ir_fresh(V), ir_ins([V, ' = call i64 @llvm.objectsize.i64.p0(ptr ', PV, ', i1 ', Min, ', i1 true, i1 ', Dy, ')']).
ir_call(id('__builtin_assume_aligned'), [P, _|_], V, ptr([], base([], [void]))) :- !, ir_expr(P, V, _, _).
ir_call(id('__builtin_extract_return_addr'), [P], V, ptr([], base([], [void]))) :- !, ir_expr(P, V, _, _).   % ... and the frame's and the caller's addresses, LLVM's `llvm.frameaddress' and `llvm.returnaddress' of a constant level
ir_call(id(B), [N], V, ptr([], base([], [void]))) :- memberchk(B-I, ['__builtin_frame_address'-'llvm.frameaddress.p0', '__builtin_return_address'-'llvm.returnaddress']), !, ir_const_int(N, K),
    atomic_list_concat(['declare ptr @', I, '(i32)'], D), ir_note_extern(I, raw(D)), ir_fresh(V), ir_ins([V, ' = call ptr @', I, '(i32 ', K, ')']).
%% ... THE BIT REVERSALS AND THE ROTATIONS (1.6.81; ccl_bits_builtin/4): `llvm.bitreverse' of the value brought to its width, and
%% `llvm.fshl' or `llvm.fshr' of the value with itself and the count brought to the width, as clang's code generation emits them
ir_call(id(B), [X|Ns], V, RT) :- ccl_bits_builtin(B, I, W, RT), ( I == bitreverse -> Ns = [] ; Ns = [_] ), !, atomic_list_concat([i, W], IL),
    ir_expr(X, XV0, XT, XL), ir_builtin_param(X, XT, RT), ir_convert(XV0, XT, XL, RT, IL, XV), atomic_list_concat(['llvm.', I, '.', IL], Name),   % clang's words of a pointer for the integer parameter (1.6.81)
    (   Ns = [N] -> ir_expr(N, NV0, NT, NL), ir_builtin_param(N, NT, RT), ir_convert(NV0, NT, NL, RT, IL, NV), atomic_list_concat(['declare ', IL, ' @', Name, '(', IL, ', ', IL, ', ', IL, ')'], D),
        ir_note_extern(Name, raw(D)), ir_fresh(V), ir_ins([V, ' = call ', IL, ' @', Name, '(', IL, ' ', XV, ', ', IL, ' ', XV, ', ', IL, ' ', NV, ')'])
    ;   atomic_list_concat(['declare ', IL, ' @', Name, '(', IL, ')'], D), ir_note_extern(Name, raw(D)), ir_fresh(V), ir_ins([V, ' = call ', IL, ' @', Name, '(', IL, ' ', XV, ')']) ).
%% ... THE TYPED OVERFLOW BUILTINS (1.6.81; ccl_typed_overflow/3): the generic one over the operands converted to the name's type
ir_call(id(B), [A, C, R], V, T) :- ccl_typed_overflow(B, G, PT), !, ir_typed_fits([A, C], PT), ir_call(id(G), [cast(PT, A), cast(PT, C), R], V, T).
%% ... THE ALIGNMENT BUILTINS (1.6.81; clang's LanguageExtensions): `__builtin_align_up(x, a)' and `__builtin_align_down(x, a)'
%% answer x's own type -- an array's pointer --, a pointer through `llvm.ptrmask' as clang emits it, after a step of a - 1 bytes
%% for the way up, an integer `(x + a - 1) & ~(a - 1)' and `x & ~(a - 1)'; `__builtin_is_aligned(x, a)' is the bool
%% `(x & (a - 1)) == 0', a pointer's address tested
ir_call(id(B), [X, A], V, RT) :- memberchk(B-K, ['__builtin_align_up'-up, '__builtin_align_down'-down, '__builtin_is_aligned'-is]), !,
    ir_expr(X, XV, XT, XL), ccl_unref(XT, XT1), ( catch(ccl_resolve_type(XT1, R), _, fail) -> true ; R = XT1 ),
    ( XL == ptr ; ccl_is_integer(R) -> true ; ir_operand_aka(X, XT1, keep, XS), ir_fail(align_operand(XS)) ),   % clang's words of an operand of no integer and no pointer, and of a constant alignment of no power of 2
    ( catch(ccl_const_eval(A, AK), _, fail) -> ( AK < 1 -> ir_fail(align_min_one) ; AK /\ (AK - 1) =\= 0 -> ir_fail(alloca_align_pow2) ; true ) ; true ),
    ( XL == ptr -> IL = i64, MT = base([], [unsigned, long]) ; IL = XL, MT = R ),
    ir_expr(A, AV0, AT, AL), ir_convert(AV0, AT, AL, MT, IL, AV), ir_fresh(M), ir_ins([M, ' = sub ', IL, ' ', AV, ', 1']),
    (   K == is -> RT = base([], [bool]), ( XL == ptr -> ir_fresh(XI), ir_ins([XI, ' = ptrtoint ptr ', XV, ' to i64']) ; XI = XV ),
        ir_fresh(An), ir_ins([An, ' = and ', IL, ' ', XI, ', ', M]), ir_fresh(Cm), ir_ins([Cm, ' = icmp eq ', IL, ' ', An, ', 0']), ir_fresh(V), ir_ins([V, ' = zext i1 ', Cm, ' to i8'])
    ;   ir_fresh(NM), ir_ins([NM, ' = xor ', IL, ' ', M, ', -1']),
        (   XL == ptr -> ( R = arr(_, E) -> RT = ptr([], E) ; RT = XT1 ),
            ( K == up -> ir_fresh(P), ir_ins([P, ' = getelementptr i8, ptr ', XV, ', i64 ', M]) ; P = XV ),
            ir_note_extern('llvm.ptrmask.p0.i64', raw('declare ptr @llvm.ptrmask.p0.i64(ptr, i64)')),
            ir_fresh(V), ir_ins([V, ' = call ptr @llvm.ptrmask.p0.i64(ptr ', P, ', i64 ', NM, ')'])
        ;   ( R = base(_, S) -> RT = base([], S) ; RT = R ),
            ( K == up -> ir_fresh(P), ir_ins([P, ' = add ', IL, ' ', XV, ', ', M]) ; P = XV ),
            ir_fresh(V), ir_ins([V, ' = and ', IL, ' ', P, ', ', NM]) ) ).
%% ... THE INLINE COPIES (1.6.81): `__builtin_memcpy_inline(d, s, n)' and `__builtin_memset_inline(d, c, n)', of a constant n,
%% LLVM's `llvm.memcpy.inline' and `llvm.memset.inline', which call no library function; `__builtin_unpredictable(e)' e as a long
ir_call(id('__builtin_memcpy_inline'), [D, Sr, N], none, base([], [void])) :- !, ir_expr(D, DV, _, _), ir_expr(Sr, SV, _, _), ir_const_int(N, K),
    ir_note_extern('llvm.memcpy.inline.p0.p0.i64', raw('declare void @llvm.memcpy.inline.p0.p0.i64(ptr, ptr, i64, i1)')),
    ir_ins(['call void @llvm.memcpy.inline.p0.p0.i64(ptr ', DV, ', ptr ', SV, ', i64 ', K, ', i1 false)']).
ir_call(id('__builtin_memset_inline'), [D, C, N], none, base([], [void])) :- !, ir_expr(D, DV, _, _), ir_expr(C, CV0, CT, CL), ir_convert(CV0, CT, CL, base([], [unsigned, char]), i8, CV), ir_const_int(N, K),
    ir_note_extern('llvm.memset.inline.p0.i64', raw('declare void @llvm.memset.inline.p0.i64(ptr, i8, i64, i1)')),
    ir_ins(['call void @llvm.memset.inline.p0.i64(ptr ', DV, ', i8 ', CV, ', i64 ', K, ', i1 false)']).
ir_call(id('__builtin_unpredictable'), [E], V, base([], [long])) :- !, ir_expr(E, EV0, ET, EL), ir_convert(EV0, ET, EL, base([], [long]), i64, V).
%% ... THE ELEMENTWISE BUILTINS (1.6.81; ccl_elementwise/4): LLVM's intrinsic over the first operand's own type, a scalar's or a
%% vector's, the other operands brought to it; abs over an integer `llvm.abs' whose minimum is no poison, as clang emits it
ir_call(id(B), [X|Ys], V, RT) :- ccl_elementwise(B, I0, N, K0), length([X|Ys], Mc), ( Mc =:= N ; Mc =:= 2, memberchk(I0, [ctlz, cttz]) ), !, ir_expr(X, XV, XT, XL), ccl_unref(XT, XT1), ir_elem_vals(Ys, Vs),
    findall(T0, member(v(_, T0, _), Vs), Ts0), ( memberchk(I0, [max, min]) -> K = minmax ; I0 == abs -> K = sfp ; K = K0 ), ir_elem_kinds(K, [XT1|Ts0], 1), ir_elem_same(XT1, Ts0),   % each operand's kind, then one type, in clang's words
    ( catch(ccl_resolve_type(XT1, base(_, S)), _, fail) -> RT = base([], S) ; RT = XT1 ), ir_elem_conv(Vs, RT, XL, YVs),
    ( ir_vec_ll(XL) -> ccl_resolve_type(RT, R1), ccl_vector_parts(R1, _, Len, E), ir_type(E, EL), ir_elem_mangle(EL, M0), atomic_list_concat([v, Len, M0], M) ; E = RT, EL = XL, ir_elem_mangle(XL, M) ),
    (   I0 == frem -> YVs = [YV], ir_fresh(V), ir_ins([V, ' = frem ', XL, ' ', XV, ', ', YV])   % fmod is LLVM's own instruction
    ;   ( Mc > N -> YVs = [Fb], Ops = [XV] ; Ops = [XV|YVs] ), ir_elem_intr(I0, E, EL, I, Extra, ExtraT), atomic_list_concat(['llvm.', I, '.', M], Name),
        findall(XL, member(_, Ops), Ts), atomic_list_concat(Ts, ', ', TsA), atomic_list_concat(['declare ', XL, ' @', Name, '(', TsA, ExtraT, ')'], D), ir_note_extern(Name, raw(D)),
        findall(A, ( member(Vv, Ops), atomic_list_concat([XL, ' ', Vv], A) ), As), atomic_list_concat(As, ', ', AsA),
        ir_fresh(V0), ir_ins([V0, ' = call ', XL, ' @', Name, '(', AsA, Extra, ')']),
        (   Mc > N -> ( ir_vec_ll(XL) -> Z0 = zeroinitializer ; Z0 = 0 ), ir_fresh(Zc), ir_ins([Zc, ' = icmp eq ', XL, ' ', XV, ', ', Z0]),   % clzg's and ctzg's value of a zero
            ( ir_vec_ll(XL) -> ccl_vector_parts(R1, _, Len1, _), atomic_list_concat(['<', Len1, ' x i1>'], CL) ; CL = i1 ), ir_fresh(V), ir_ins([V, ' = select ', CL, ' ', Zc, ', ', XL, ' ', Fb, ', ', XL, ' ', V0])
        ;   V = V0 ) ).
%% ... THE ADDITIONS AND SUBTRACTIONS WITH A CARRY (1.6.81; ccl_carry_builtin/3): two steps of `llvm.uadd.with.overflow' or
%% `llvm.usub.with.overflow', the second over the carry in, and the carry out, either step's, stored, as clang emits them
ir_call(id(B), [X, Y, Ci, Co], V, T) :- ccl_carry_builtin(B, Op, T), !, ir_type(T, L), ir_elem_args([X, Y, Ci], T, L, [XV, YV, CV]), ir_expr(Co, CoV, _, _),
    atomic_list_concat(['llvm.', Op, '.with.overflow.', L], I), atomic_list_concat(['{', L, ', i1}'], P), atomic_list_concat(['declare ', P, ' @', I, '(', L, ', ', L, ')'], D), ir_note_extern(I, raw(D)),
    ir_fresh(R1), ir_ins([R1, ' = call ', P, ' @', I, '(', L, ' ', XV, ', ', L, ' ', YV, ')']), ir_fresh(S1), ir_ins([S1, ' = extractvalue ', P, ' ', R1, ', 0']), ir_fresh(C1), ir_ins([C1, ' = extractvalue ', P, ' ', R1, ', 1']),
    ir_fresh(R2), ir_ins([R2, ' = call ', P, ' @', I, '(', L, ' ', S1, ', ', L, ' ', CV, ')']), ir_fresh(V), ir_ins([V, ' = extractvalue ', P, ' ', R2, ', 0']), ir_fresh(C2), ir_ins([C2, ' = extractvalue ', P, ' ', R2, ', 1']),
    ir_fresh(C3), ir_ins([C3, ' = or i1 ', C1, ', ', C2]), ir_fresh(C4), ir_ins([C4, ' = zext i1 ', C3, ' to ', L]), ir_ins(['store ', L, ' ', C4, ', ptr ', CoV]).
%% ... AND C'S OWN SPELLINGS OF WHAT C++'S DESUGARING WRITES OUT (1.6.81; cpp_builtin_call/3): `__builtin_launder(p)' p,
%% `__builtin_addressof(x)' &x, `__builtin_char_memchr' memchr's call; `__builtin_readcyclecounter()' LLVM's own,
%% `__builtin_assume_separate_storage(p, q)' its operands and nothing more, `__builtin_allow_runtime_check("name")' true, as
%% LLVM lowers it with no sanitizer, and `__builtin_canonicalize' and its f and l forms `llvm.canonicalize'
ir_call(id('__builtin_launder'), [P], V, T) :- !, ir_expr(P, V, T, _).
ir_call(id('__builtin_addressof'), [X], V, T) :- !, ir_expr(addr(X), V, T, _).
ir_call(id('__builtin_char_memchr'), As, V, ptr([], base([], [char]))) :- !, ir_call(id('__builtin_memchr'), As, V, _).
ir_call(id('__builtin_readcyclecounter'), [], V, base([], [unsigned, long, long])) :- !, ir_note_extern('llvm.readcyclecounter', raw('declare i64 @llvm.readcyclecounter()')), ir_fresh(V), ir_ins([V, ' = call i64 @llvm.readcyclecounter()']).
ir_call(id('__builtin_assume_separate_storage'), [P, Q], none, base([], [void])) :- !, ir_expr(P, _, _, _), ir_expr(Q, _, _, _).
ir_call(id('__builtin_allow_runtime_check'), [_], 1, base([], [bool])) :- !.
ir_call(id(B), [X], V, T) :- memberchk(B-T, ['__builtin_canonicalize'-base([], [double]), '__builtin_canonicalizef'-base([], [float]), '__builtin_canonicalizel'-base([], [long, double])]), !,
    ir_type(T, L), ir_expr(X, XV0, XT, XL), ir_convert(XV0, XT, XL, T, L, XV), ir_lib_intrinsic_type(L, M), atomic_list_concat(['llvm.canonicalize.', M], I),
    atomic_list_concat(['declare ', L, ' @', I, '(', L, ')'], D), ir_note_extern(I, raw(D)), ir_fresh(V), ir_ins([V, ' = call ', L, ' @', I, '(', L, ' ', XV, ')']).
%% THE VARIABLE ARGUMENT LIST (0.108): `va_start', `va_end' and `va_copy' are LLVM's intrinsics over the list's
%% address -- a local va_list decays to it, a va_list parameter is it -- and `va_arg' LLVM's own instruction, which
%% the x86-64 and AArch64 backends expand by the ABI's rules for a scalar or a pointer; a struct read by va_arg is
%% refused by name (clang expands that one itself)
ir_call(id(B), [AP|Rest], none, base([], [void])) :- ir_va_intrinsic(B, I, N), length([AP|Rest], K), K >= N, !,
    ir_va_list_addr(AP, P), ( N == 2 -> Rest = [S|_], ir_va_list_addr(S, PS), As = ['ptr ', P, ', ptr ', PS], D = '(ptr, ptr)' ; As = ['ptr ', P], D = '(ptr)' ),
    atomic_list_concat(['declare void @', I, D], Decl), ir_note_extern(I, raw(Decl)), append(['call void @', I, '(' | As], [')'], Ins), ir_ins(Ins).
%% THE ATOMIC BUILTINS ARE LLVM'S OWN INSTRUCTIONS, never a call to anything: `__atomic_add_fetch(p, -1,
%% __ATOMIC_ACQ_REL)' is how libc++'s shared_ptr counts its owners (__libcpp_atomic_refcount_decrement), and the
%% compiler is asked for it by name. An `atomicrmw' answers the OLD value, so a `*_fetch' form applies the
%% operation once more to it and a `fetch_*' form takes it as it is; a load and a store carry the ordering and the
%% type's alignment. The memory order is the constant the header spells -- clang's own numbering, which this
%% preprocessor predefines (__ATOMIC_RELAXED 0 .. __ATOMIC_SEQ_CST 5) -- and anything that does not fold is
%% sequentially consistent, the standard's own default.
ir_call(id(B), [P, X, MO], V, ET) :- ir_atomic_rmw(B, Op0, After0), memberchk(Op0, [add, sub]), ir_atomic_ptr_place(P), !, ir_atomic_ptr_rmw(B, P, X, MO, no, Op0, After0, V, ET).   % a pointer's (0.208)
ir_call(id(B), [P, X, MO], V, ET) :- ir_atomic_rmw(B, Op0, After0), !,
    ir_atomic_place(B, P, PV, ET, EL), ir_expr(X, XV0, XT, XL), ir_convert(XV0, XT, XL, ET, EL, XV), ir_atomic_order(MO, Ord), ir_rmw_fp(EL, Op0, Op), ir_rmw_fp(EL, After0, After),
    ir_fresh(R), ir_ins([R, ' = atomicrmw ', Op, ' ptr ', PV, ', ', EL, ' ', XV, ' ', Ord]),
    (   After == none -> V = R
    ;   After == nand -> ir_fresh(A1), ir_ins([A1, ' = and ', EL, ' ', R, ', ', XV]), ir_fresh(V), ir_ins([V, ' = xor ', EL, ' ', A1, ', -1'])   % nand's value after (1.6.88)
    ;   ir_fresh(V), ir_ins([V, ' = ', After, ' ', EL, ' ', R, ', ', XV]) ).
ir_call(id('__atomic_load_n'), [P, MO], V, ET) :- !,
    ir_atomic_place('__atomic_load_n', P, PV, ET, EL), ir_atomic_order(MO, Ord), ir_atomic_align(ET, A),
    (   ir_atomic_scalar_ll(EL) -> ir_fresh(V), ir_ins([V, ' = load atomic ', EL, ', ptr ', PV, ' ', Ord, ', align ', A])
    ;   ir_fresh(Tm), ir_alloca_typed(Tm, ET),   % AN OBJECT OF CLASS TYPE (0.206): as the integer of its size where that is lock-free, else libatomic's routine, through a temporary
        (   ir_atomic_int(ET, IL, Al) -> ir_fresh(X), ir_ins([X, ' = load atomic ', IL, ', ptr ', PV, ' ', Ord, ', align ', Al]), ir_ins(['store ', IL, ' ', X, ', ptr ', Tm, ', align ', A])
        ;   ir_atomic_lib('__atomic_load', ET, [PV, Tm], [MO], void, _) ),
        ir_fresh(V), ir_ins([V, ' = load ', EL, ', ptr ', Tm]) ).
ir_call(id('__atomic_store_n'), [P, X, MO], none, base([], [void])) :- !,
    ir_atomic_place('__atomic_store_n', P, PV, ET, EL), ir_expr(X, XV0, XT, XL), ir_convert(XV0, XT, XL, ET, EL, XV),
    ir_atomic_order(MO, Ord), ir_atomic_align(ET, A),
    (   ir_atomic_scalar_ll(EL) -> ir_ins(['store atomic ', EL, ' ', XV, ', ptr ', PV, ' ', Ord, ', align ', A])
    ;   ir_fresh(Tm), ir_alloca_typed(Tm, ET), ir_ins(['store ', EL, ' ', XV, ', ptr ', Tm]),   % an object of class type, as its load (0.206)
        (   ir_atomic_int(ET, IL, Al) -> ir_fresh(Y), ir_ins([Y, ' = load ', IL, ', ptr ', Tm, ', align ', A]), ir_ins(['store atomic ', IL, ' ', Y, ', ptr ', PV, ' ', Ord, ', align ', Al])
        ;   ir_atomic_lib('__atomic_store', ET, [PV, Tm], [MO], void, _) ) ).
%% GCC'S GENERIC ATOMIC BUILTINS (0.194): `__atomic_load(p, ret, mo)', `__atomic_store(p, val, mo)', `__atomic_exchange(p,
%% val, ret, mo)' and `__atomic_compare_exchange(p, expected, desired, weak, success, failure)' move an object of any type
%% through pointers, where the `_n' forms take and give values; libc++ 21's atomic_ref is written on them, and they were
%% `undeclared'. As clang lowers them: an object whose size is a lock-free width and whose type is aligned to it moves as
%% the integer of its size, by the instructions of the `_n' forms (ir_atomic_int/3); any other is the call of libatomic's
%% generic routine of that name, its size first -- `__atomic_load(i64 8, ptr, ptr, i32 5)' -- which the link takes with
%% `-latomic', as clang's does (ir_atomic_lib/6). A weak flag that does not fold asks the strong instruction, which never
%% fails spuriously, and an order that does not fold is sequentially consistent, as for the `_n' forms.
ir_call(id('__atomic_load'), [P, R, MO], none, base([], [void])) :- !,
    ir_atomic_place('__atomic_load', P, PV, ET, _), ir_expr(R, RV, _, _),
    (   ir_atomic_int(ET, IL, Al)
    ->  ir_atomic_order(MO, Ord), ir_fresh(X), ir_ins([X, ' = load atomic ', IL, ', ptr ', PV, ' ', Ord, ', align ', Al]),
        ir_ins(['store ', IL, ' ', X, ', ptr ', RV, ', align ', Al])
    ;   ir_atomic_lib('__atomic_load', ET, [PV, RV], [MO], void, _) ).
ir_call(id('__atomic_store'), [P, X, MO], none, base([], [void])) :- !,
    ir_atomic_place('__atomic_store', P, PV, ET, _), ir_expr(X, XV, _, _),
    (   ir_atomic_int(ET, IL, Al)
    ->  ir_atomic_order(MO, Ord), ir_fresh(Y), ir_ins([Y, ' = load ', IL, ', ptr ', XV, ', align ', Al]),
        ir_ins(['store atomic ', IL, ' ', Y, ', ptr ', PV, ' ', Ord, ', align ', Al])
    ;   ir_atomic_lib('__atomic_store', ET, [PV, XV], [MO], void, _) ).
ir_call(id('__atomic_exchange'), [P, X, R, MO], none, base([], [void])) :- !,
    ir_atomic_place('__atomic_exchange', P, PV, ET, _), ir_expr(X, XV, _, _), ir_expr(R, RV, _, _), ir_atomic_xchg_mem(ET, PV, XV, RV, MO).
ir_call(id('__atomic_compare_exchange'), [P, E, D, W, SO, FO], V, base([], [bool])) :- !,
    ir_atomic_place('__atomic_compare_exchange', P, PV, ET, _), ir_expr(E, EV, _, _), ir_expr(D, DV, _, _), ir_atomic_cas_mem(ET, PV, EV, DV, W, SO, FO, Ok),
    ir_fresh(V), ir_ins([V, ' = zext i1 ', Ok, ' to i8']).
ir_call(id('__atomic_thread_fence'), [MO], none, base([], [void])) :- !, ir_atomic_order(MO, Ord), ir_ins(['fence ', Ord]).
%% GCC'S LEGACY `__sync_*' BUILTINS (1.6.84, ccl_sync_builtin/3): the `__atomic_*' builtin with the order as its last operand;
%% the lock's release a store of zero, the barrier a fence, and the two compare-and-swaps one cmpxchg, which answers the old
%% value or whether it held the expected one
ir_call(id(B), As, V, ET) :- atom(B), ccl_sync_builtin(B, A, O), !, append(As, [int(O)], As1), ir_call(id(A), As1, V, ET).
ir_call(id('__builtin_assume'), [E], none, base([], [void])) :- !,   % CLANG'S `__builtin_assume(e)' (1.6.84), told to LLVM as C++23's [[assume(e)]] is; an operand with an effect -- a call, an assignment, a step -- is dropped, as clang drops it. It was `call to undeclared function'
    ( ir_assume_effects(E) -> true ; ir_cond(E, C), ir_note_extern('llvm.assume', raw('declare void @llvm.assume(i1)')), ir_ins(['call void @llvm.assume(i1 ', C, ')']) ).
ir_call(id('__builtin_cpu_init'), [], none, base([], [void])) :- !,   % clang's CPU builtins (1.6.96, ir_cpu_supports/3)
    ( ir_cpu_arch(x86) -> ir_note_extern('__cpu_indicator_init', raw('declare void @__cpu_indicator_init()')), ir_ins(['call void @__cpu_indicator_init()']) ; ir_fail(builtin_target(cpu)) ).
ir_call(id('__builtin_cpu_supports'), [E], V, base([], [bool])) :- !, ir_cpu_text(E, S), ir_cpu_arch(A), ( A == none -> ir_fail(builtin_target(cpu)) ; ir_cpu_supports(A, S, V) ).
ir_call(id('__builtin_cpu_is'), [E], V, base([], [bool])) :- !, ir_cpu_text(E, S), ( ir_cpu_arch(x86) -> ir_cpu_is_value(S, V) ; ir_fail(builtin_target(cpu)) ).
ir_call(id('__sync_lock_release'), [P], V, ET) :- !, ir_call(id('__atomic_store_n'), [P, int(0), int(3)], V, ET).
ir_call(id('__sync_synchronize'), [], V, ET) :- !, ir_call(id('__atomic_thread_fence'), [int(5)], V, ET).
ir_call(id(B), [P, O, N], V, T) :- memberchk(B, ['__sync_val_compare_and_swap', '__sync_bool_compare_and_swap']), !,
    ir_atomic_place(B, P, PV, ET, EL), ir_expr(O, OV0, OT, OL), ir_convert(OV0, OT, OL, ET, EL, OV), ir_expr(N, NV0, NT, NL), ir_convert(NV0, NT, NL, ET, EL, NV),
    ( ir_cas_ll(EL, EL) -> true ; ir_fail(atomic_builtin(B)) ),
    ir_fresh(R), ir_ins([R, ' = cmpxchg ptr ', PV, ', ', EL, ' ', OV, ', ', EL, ' ', NV, ' seq_cst seq_cst']),
    (   B == '__sync_val_compare_and_swap' -> ir_fresh(V), ir_ins([V, ' = extractvalue { ', EL, ', i1 } ', R, ', 0']), T = ET
    ;   ir_fresh(K), ir_ins([K, ' = extractvalue { ', EL, ', i1 } ', R, ', 1']), ir_fresh(V), ir_ins([V, ' = zext i1 ', K, ' to i8']), T = base([], [bool]) ).
%% THE C11 BUILTINS (0.99): what <stdatomic.h> -- the compiler's own, library/include -- and libc++'s <atomic> under
%% `__has_extension(c_atomic)' are written on: the same instructions as the `__atomic_*' family's, and cmpxchg
ir_call(id(B), [P, X, MO], V, ET) :- ir_c11_rmw(B, Op0), memberchk(Op0, [add, sub]), ir_atomic_ptr_place(P), !, ir_atomic_ptr_rmw(B, P, X, MO, yes, Op0, none, V, ET).   % a pointer's (0.208)
ir_call(id(B), [P, X, MO], V, ET) :- ir_c11_rmw(B, Op0), !,
    ir_atomic_place(B, P, PV, ET, EL), ir_expr(X, XV0, XT, XL), ir_convert(XV0, XT, XL, ET, EL, XV),
    (   ir_atomic_scalar_ll(EL) -> ir_atomic_order(MO, Ord), ir_rmw_fp(EL, Op0, Op), ir_fresh(V), ir_ins([V, ' = atomicrmw ', Op, ' ptr ', PV, ', ', EL, ' ', XV, ' ', Ord])
    ;   Op0 == xchg   % AN EXCHANGE OF AN OBJECT THAT NO INSTRUCTION TAKES AS IT IS (0.208): through temporaries of its values, the integer of its size or libatomic's routine
    ->  ir_fresh(Tx), ir_alloca_typed(Tx, ET), ir_ins(['store ', EL, ' ', XV, ', ptr ', Tx]), ir_fresh(Tr), ir_alloca_typed(Tr, ET),
        ir_atomic_xchg_mem(ET, PV, Tx, Tr, MO), ir_fresh(V), ir_ins([V, ' = load ', EL, ', ptr ', Tr])
    ;   ir_cas_ll(EL, _) -> ir_rmw_fp(EL, Op0, Op), ir_atomic_loop(PV, ET, EL, ir_rmw_new(Op, EL, XV), V, _)   % ... and an x86 `long double's fetch_add, a compare-exchange loop (ir_atomic_loop/6)
    ;   ir_fail(atomic_builtin(B)) ).
ir_call(id('__c11_atomic_load'), [P, MO], V, ET) :- !, ir_call(id('__atomic_load_n'), [P, MO], V, ET).
ir_call(id('__c11_atomic_store'), [P, X, MO], V, ET) :- !, ir_call(id('__atomic_store_n'), [P, X, MO], V, ET).
ir_call(id('__c11_atomic_init'), [P, X], none, base([], [void])) :- !,
    ir_atomic_place('__c11_atomic_init', P, PV, ET, EL), ir_expr(X, XV0, XT, XL), ir_convert(XV0, XT, XL, ET, EL, XV), ir_ins(['store ', EL, ' ', XV, ', ptr ', PV]).
ir_call(id('__c11_atomic_thread_fence'), [MO], V, ET) :- !, ir_call(id('__atomic_thread_fence'), [MO], V, ET).
ir_call(id('__c11_atomic_signal_fence'), [MO], V, ET) :- !, ir_call(id('__atomic_signal_fence'), [MO], V, ET).
ir_call(id('__c11_atomic_is_lock_free'), [N], V, base([], [int])) :- !, ( ccl_const_eval(N, K), ( K =< 8 ; ccl_lock_free_width(K) ) -> V = '1' ; V = '0' ).   % every scalar up to a word is lock-free on the two hosts, 16 bytes too on aarch64 (0.194)
%% GCC'S `__atomic_is_lock_free(size, ptr)' (0.194; libc++ 21's atomic_ref::is_lock_free): a lock-free width on a pointer
%% aligned to it -- known from its type, else asked of the address -- as clang answers (a 16-byte width is no lock-free one
%% here, libatomic's question)
ir_call(id('__atomic_is_lock_free'), [N, P], V, base([], [bool])) :- !,
    (   ccl_const_eval(N, K), ccl_lock_free_width(K) ->
        (   ccl_lock_free_at(K, P) -> V = '1'
        ;   ir_expr(P, PV, _, _), K1 is K - 1, ir_fresh(I), ir_ins([I, ' = ptrtoint ptr ', PV, ' to i64']), ir_fresh(A), ir_ins([A, ' = and i64 ', I, ', ', K1]),
            ir_fresh(C), ir_ins([C, ' = icmp eq i64 ', A, ', 0']), ir_fresh(V), ir_ins([V, ' = zext i1 ', C, ' to i8']) )
    ;   V = '0' ).
ir_call(id('__atomic_always_lock_free'), [N, P], V, base([], [bool])) :- !, ( ccl_const_eval(call(id('__atomic_always_lock_free'), [N, P]), 1) -> V = '1' ; V = '0' ).
ir_call(id('__builtin_classify_type'), [E], V, base([], [int])) :- !,   % a constant, the operand never evaluated (0.194)
    ( ccl_const_eval(call(id('__builtin_classify_type'), [E]), K) -> format(atom(V), '~w', [K]) ; ir_fail(classify_type(E)) ).
ir_call(id(B), [P, E, D, SO, FO], V, base([], [int])) :- ( B == '__c11_atomic_compare_exchange_strong' -> W = '' ; B == '__c11_atomic_compare_exchange_weak' -> W = 'weak ' ), !,
    ir_atomic_place(B, P, PV, ET, EL), ir_expr(E, EV, _, _),
    (   ( ir_int_ll(EL) ; EL == ptr )
    ->  ir_fresh(Exp), ir_ins([Exp, ' = load ', EL, ', ptr ', EV]),
        ir_expr(D, DV0, DT, DL), ir_convert(DV0, DT, DL, ET, EL, DV), ir_atomic_order(SO, Ord1), ir_atomic_order(FO, Ord2f), ir_cmpxchg_fail(Ord2f, Ord2),
        ir_fresh(R), ir_ins([R, ' = cmpxchg ', W, 'ptr ', PV, ', ', EL, ' ', Exp, ', ', EL, ' ', DV, ' ', Ord1, ' ', Ord2]),
        ir_fresh(Old), ir_ins([Old, ' = extractvalue { ', EL, ', i1 } ', R, ', 0']), ir_ins(['store ', EL, ' ', Old, ', ptr ', EV]),   % `*expected' takes the value found (on success it is the same value)
        ir_fresh(Ok), ir_ins([Ok, ' = extractvalue { ', EL, ', i1 } ', R, ', 1'])
    ;   ir_expr(D, DV0, DT, DL), ir_convert(DV0, DT, DL, ET, EL, DV), ir_fresh(Td), ir_alloca_typed(Td, ET), ir_ins(['store ', EL, ' ', DV, ', ptr ', Td]),   % ... AND ANY OTHER OBJECT (0.208), a floating one as the integer of its bits, as GCC's generic form: `cmpxchg' takes no other type
        ( W == '' -> WF = int(0) ; WF = int(1) ), ir_atomic_cas_mem(ET, PV, EV, Td, WF, SO, FO, Ok) ),
    ir_fresh(V), ir_ins([V, ' = zext i1 ', Ok, ' to i32']).
ir_call(id('__atomic_signal_fence'), [MO], none, base([], [void])) :- !, ir_atomic_order(MO, Ord), ir_ins(['fence syncscope("singlethread") ', Ord]).
ir_call(id(N), [A0|Args], V, RT) :- atom(N), catch('$cpp_static_abi'(N), _, fail), ccl_declared(N, fn(RT, [_|Ps], Var)), !,   % A SHIPPED STATIC MEMBER FUNCTION is called by its ABI's own signature (0.127): the desugaring's null `this' goes nowhere
    ( A0 == nullptr -> true ; ir_expr(A0, _, _, _) ),
    atom_concat('@', N, Addr), ir_note_extern(N, fn(RT, Ps, Var)), ( ir_nothrow_callee(N) -> Callee = nothrow(Addr) ; Callee = Addr ), ir_call_(Callee, RT, Ps, Var, Args, V).
%% A LIBRARY BUILTIN IN C (1.6.47; ccl_lib_builtin/3) calls the library's function by its prototype, which the module declares:
%% `__builtin_memcpy(b, a, 4)' and `__builtin_printf(...)' were `call to undeclared function'. The math functions that clang 23
%% lowers to LLVM's intrinsics whatever errno is (its CGBuiltin) are those intrinsics here too -- fabs, copysign, floor, ceil,
%% trunc, rint, nearbyint, round, roundeven, fmin, fmax and fma, `llvm.floor.f64', `llvm.minnum.f32', `llvm.fabs.f80' --,
%% so that a program links where clang's does: an intrinsic that is an instruction on the target needs no libm. A program's
%% own declaration of the builtin's name keeps it the builtin, as clang has it: `unsigned long __builtin_strlen(const char *);'
%% `__builtin_alloca(n)' -- glibc's `alloca', a macro of it -- is LLVM's `alloca' of n bytes in the frame, aligned to 16 as
%% clang's is (1.6.54): the C library has no function of the name, so that the call that the table's prototype makes would
%% not link
%% `__builtin_alloca_uninitialized' is the same, and `__builtin_alloca_with_align(n, b)' aligned to b bits, a constant power of 2
%% of 8 or more -- else clang's `argument to '__builtin_alloca_with_align' must be a constant integer', `requested alignment is not
%% a power of 2' and `requested alignment must be 8 or greater'
ir_call(id(B), Args, V, RT) :- memberchk(B, ['__builtin_alloca', '__builtin_alloca_uninitialized', '__builtin_alloca_with_align']),
    ccl_lib_builtin(B, _, fn(RT, Ps, Var)), !, ir_arg_count(callee(B), Ps, Var, Args), Args = [A|Rest], Ps = [param(PT, _)|_],
    ( Rest = [Bits] -> ir_alloca_align(Bits, Al) ; Al = 16 ),
    ir_expr(A, V0, T0), ir_convert(V0, T0, PT, V1), ir_fresh(V), ir_ins([V, ' = alloca i8, i64 ', V1, ', align ', Al]).
ir_call(id(B), Args, V, RT) :- ccl_lang(c), atom(B), ccl_lib_builtin(B, F, fn(RT, Ps, Var)), !, ir_arg_count(callee(B), Ps, Var, Args),
    ( ir_lib_intrinsic(F, RT, I) -> atom_concat('@', I, Addr), ir_note_extern(I, fn(RT, Ps, Var)) ; atom_concat('@', F, Addr), ir_note_extern(F, fn(RT, Ps, Var)) ),
    ir_call_(Addr, RT, Ps, Var, Args, V),
    ( ccl_noreturn_type(fn(RT, Ps, Var)) -> ir_end(['unreachable']) ; true ).   % `__builtin_abort()' ends its block, as clang's
ir_call(id(N), Args, V, RT) :-
    ir_lookup(N, loc(Addr, T0)), ccl_resolve_type(T0, fn(RT, Ps0, Var0)), !, ( ir_file_fn_addr(Addr), \+ ir_block_declared(N) -> ir_seen_fn_type(N, Ps0, Var0, Ps, Var) ; Ps = Ps0, Var = Var0 ), ir_arg_count(callee(N), Ps, Var, Args),   % the file's function by the declarations before the call (1.6.126); a block's own declaration of it is the one in scope (1.6.127, ir_block_declared/1)
    ( ir_nothrow_callee(N) -> Callee = nothrow(Addr) ; Callee = Addr ), ir_call_(Callee, RT, Ps, Var, Args, V),
    ( ccl_noreturn_type(fn(RT, Ps, Var)) -> ir_end(['unreachable']) ; true ).   % A CALL THAT DOES NOT RETURN ends its block (1.6.15), as clang's
%% A C++ CALL OF A FUNCTION WHOSE NAME A LOCAL THAT IS NO FUNCTION SHARES (1.6.27) calls the function: the desugaring
%% flattens `n::g(2)', `::g(2)' and `std::puts("x")' to a call of the bare name, which the local hid -- `double g = 1.0;
%% return n::g(2);' was `not lowered yet: call(id(g))'. A valid program calls no local that is no function and no pointer
%% to one (a class's call is its operator's), so the name's function at file scope is the callee
ir_call(id(N), Args, V, RT) :- ccl_lang(cpp), atom(N), nb_getval('$ir_env', E), ir_in_frames(E, N, loc(_, TL)), \+ ir_callable_type(TL),
    ccl_gdeclared(N, T0), ccl_resolve_type(T0, fn(_, _, _)), !, ir_global_call(N, T0, Args, V, RT).
%% ... AND A QUALIFIED CALL BESIDE A LOCAL OF ITS NAME THAT IS A FUNCTION OR A POINTER TO ONE (1.6.34; [basic.lookup.qual]):
%% the desugaring names the file's function `global_fn(N)' (cpp_global_callee/2), since the flattened name took the local --
%% `::k(6)' beside `int (*k)(int) = dbl;' called dbl
ir_call(global_fn(N), Args, V, RT) :- atom(N), ccl_gdeclared(N, T0), ccl_resolve_type(T0, fn(_, _, _)), !, ir_global_call(N, T0, Args, V, RT).
ir_call(id(N), _, _, _) :- ccl_lang(c), atom(N), \+ ir_lookup(N, _), \+ ccl_enum_value(N, _), !,   % a call of a name that nothing declares, in clang's words (1.1.2, ir_undeclared/1)
    ( sub_atom(N, 0, _, _, '__builtin_') -> ir_fail(unknown_builtin(N)) ; ccl_c_at_least(23), \+ dr_lib_fn(N, _, _) -> ir_fail(undeclared_use(N)) ; ir_fail(undeclared_call(N)) ).   % a builtin's name that clang does not know, its own words (1.6.96)   % a library function's at C23 too, as clang 23 says it (1.6.73, dr_lib_fn/3)
ir_call(F, Args, V, RT) :-
    ir_expr(F, FV, FT), ccl_resolve_type(FT, FT1),
    ( FT1 = ptr(_, FnT) -> true ; FnT = FT1 ), ccl_resolve_type(FnT, fn(RT, Ps, Var)), !, ir_arg_count(pointer, Ps, Var, Args),
    ir_call_(FV, RT, Ps, Var, Args, V).
ir_call(F, _, _, _) :- ir_uncallable(F, B), !, ir_fail(not_callable(B)).   % ... AN OBJECT THAT IS NO FUNCTION (1.6.74)
ir_call(F, _, _, _) :- ir_fail(call(F)).
%% A CALL OF AN OBJECT THAT IS NO FUNCTION AND NO POINTER TO ONE is clang's words (1.6.74; C17 6.5.2.2/1, [expr.call]/1), `called
%% object type 'int' is not a function or function pointer': `x(2)' of a local, a global, a parameter, a pointer to an object, an
%% enumerator and a member were `not lowered yet: call(id(x))'. A record's call is C++'s operator's, and keeps its words
ir_uncallable(F, B) :- catch(ccl_type_of(F, T0), _, fail), nonvar(T0), T0 \== unknown, ccl_unref(T0, T), catch(ccl_resolve_type(T, R), _, fail),
    \+ ir_callable_type(R), \+ R = base(_, [struct(_, _)]), \+ R = base(_, [union(_, _)]), \+ R = base(_, [void]), catch(ir_type_aka(T, B), _, fail), !.
%% a library builtin's LLVM intrinsic, by its stem and its floating type (1.6.47, ir_call/4's clause of the library builtins)
ir_alloca_align(Bits, Al) :- ( catch(ccl_const_eval(Bits, N0), _, fail), integer(N0) -> N = N0 ; ir_fail(alloca_align_const) ),
    ( N > 0, N /\ (N - 1) =:= 0 -> true ; ir_fail(alloca_align_pow2) ), ( N >= 8 -> true ; ir_fail(alloca_align_min) ), Al is N // 8.
ir_lib_intrinsic(F, RT, I) :- cpp_math_stem(F, Stem, _), ir_lib_intrinsic_stem(Stem, S), ir_type(RT, L), ir_lib_intrinsic_type(L, X), atomic_list_concat(['llvm.', S, '.', X], I).
ir_lib_intrinsic_stem(fabs, fabs).  ir_lib_intrinsic_stem(copysign, copysign).  ir_lib_intrinsic_stem(floor, floor).  ir_lib_intrinsic_stem(ceil, ceil).
ir_lib_intrinsic_stem(trunc, trunc).  ir_lib_intrinsic_stem(rint, rint).  ir_lib_intrinsic_stem(nearbyint, nearbyint).  ir_lib_intrinsic_stem(round, round).
ir_lib_intrinsic_stem(roundeven, roundeven).  ir_lib_intrinsic_stem(fmin, minnum).  ir_lib_intrinsic_stem(fmax, maxnum).  ir_lib_intrinsic_stem(fma, fma).
ir_lib_intrinsic_type(float, f32).  ir_lib_intrinsic_type(double, f64).  ir_lib_intrinsic_type(x86_fp80, f80).  ir_lib_intrinsic_type(fp128, f128).
%% the call of the file's function N of type T0 by its symbol (1.6.27, 1.6.34): its arguments counted, a noreturn's end
ir_global_call(N, T0, Args, V, RT) :- ccl_resolve_type(T0, fn(RT, Ps0, Var0)), ir_seen_fn_type(N, Ps0, Var0, Ps, Var), ir_gname(N, T0, S), atom_concat('@', S, Addr), ir_note_extern(S, T0), ir_arg_count(callee(N), Ps, Var, Args),
    ( ir_nothrow_callee(N) -> Callee = nothrow(Addr) ; Callee = Addr ), ir_call_(Callee, RT, Ps, Var, Args, V),
    ( ccl_noreturn_type(fn(RT, Ps, Var)) -> ir_end(['unreachable']) ; true ).
%% A CALL GIVES ITS PROTOTYPE'S COUNT OF ARGUMENTS (C17 6.5.2.2/2, a constraint; 0.302): as many as the parameters, or at least
%% as many where an ellipsis ends them, refused in clang's words. `pick("serif", 1)' of `int pick(const char *, int, int)'
%% passed nothing for the third, which the callee read from what its register held (finding 34), `f(1, 2, 3)' of two
%% parameters handed the third on as a variadic tail, and `printf()' read a format from nowhere. A function with NO PROTOTYPE
%% (ccl_empty_params/1) takes any count where its parameters are unknown -- `int f();', and a pointer of its type -- and a K&R
%% definition's count is its parameters', whose breach is undefined behaviour (6.5.2.2/6) that clang names in words of its
%% own. C alone: the desugaring has chosen each C++ call among the overloads that fit (cpp_call/4) -- but a builtin's, which no
%% overload chose, in C++ too (1.6.10, the traps)
ir_arg_count(Who, _, _, _) :- ccl_lang(cpp), Who \= builtin(_), !.
ir_arg_count(Who, [], V, Args) :- V == q(false, [noproto]), !,
    (   Args == [] -> true
    ;   Who = callee(F) -> ( ir_noproto_defined(F) -> ir_warn(knr_arg_count(many, F)) ; true ), ir_warn(noproto_args(F))
    ;   Who == pointer -> ir_warn(noproto_args(none))
    ;   true ).
ir_arg_count(Who, Ps, V, Args) :- length(Ps, N), length(Args, M),
    (   V == q(false, [noproto]) -> ( M =:= N -> true ; Who = callee(F) -> ( M > N -> D = many ; D = few ), ir_warn(knr_arg_count(D, F)) ; true )
    ;   ir_variadic(V) -> ( M >= N -> true ; ir_arg_words(few_at_least, Who, Ps, N, M, W), ir_fail(W) )
    ;   M =:= N -> true
    ;   M > N -> ir_arg_words(many, Who, Ps, N, M, W), ir_fail(W)
    ;   ir_arg_words(few, Who, Ps, N, M, W), ir_fail(W) ).
%% A CALL OF A FUNCTION WITH NO PROTOTYPE IS BUILT WITH CLANG'S WARNINGS (1.6.126; C17 6.5.2.2/6: undefined where the count or
%% the promoted types differ, no constraint; clang's -Wdeprecated-non-prototype): a K&R definition's other count of
%% arguments was refused, `too few arguments in call to 'h'', where clang says the words as a warning and builds the call
%% with the arguments that it has; arguments for a function whose declarations hold no parameter, `int f();', are
%% `passing arguments to 'f' without a prototype is deprecated in all versions of C and is not supported in C23', through
%% a pointer `... to a function without a prototype ...', and after its definition `int f() { ... }' ('$ir_noproto_defs',
%% the definitions lowered before the call) `too many arguments in call to 'f'' first; a K&R definition with parameters
%% says at its line `a function definition without a prototype is deprecated in all versions of C and is not supported
%% in C23' (ir_noproto_note/4). Each was said by nothing, or refused
ir_noproto_defined(F) :- nb_current('$ir_noproto_defs', Ds), memberchk(F, Ds).
%% ... AND A CALL READS THE DECLARATIONS THAT STAND BEFORE IT (1.6.126; C17 6.2.1/7, 6.2.7/3: a name's scope begins after its
%% declarator, and its type there is the composite of the declarations so far): the table holds one type a name, so a call
%% after `int g(); int g(int a) { ... }' was held to no prototype, and one before a later definition with a prototype to
%% that prototype -- `too many arguments to function call', where clang builds it. The file's function declarations and
%% definitions are noted as they are lowered ('$ir_seen_fns', s(Name, Type, Line, Kind), the newest first): the call
%% takes the newest prototype among them, or, where none has one, no prototype -- a K&R definition's count among them;
%% a name that the file declares nowhere before the call, a header's, keeps the table's type
ir_seen_fn_type(N, _, _, Ps, Var) :- ccl_lang(c), nb_current('$ir_seen_fns', Ss), findall(P-V, member(s(N, fn(_, P, V), _, _), Ss), Es), Es \== [], !,
    (   member(P1-V1, Es), V1 \== q(false, [noproto]) -> Ps = P1, Var = V1
    ;   member(P2-_, Es), P2 \== [] -> Ps = P2, Var = q(false, [noproto])
    ;   Ps = [], Var = q(false, [noproto]) ).
ir_seen_fn_type(_, Ps, Var, Ps, Var).
ir_file_fn_addr(Addr) :- atom(Addr), sub_atom(Addr, 0, 1, _, '@').   % a global's symbol, no local's slot
%% a function that a block of the function in hand declares (ir_local_extern/2): its declaration there hides the file's
%% (C17 6.2.1/4), so the call reads it -- `int f(int a) { ... } ... { int f(int); f(1, 2); }' said the file's parameter's
%% name, `expected single argument 'a'', where clang says the block's, `expected 1, have 2' (the driver gate's check of 1.6.61)
ir_block_declared(N) :- nb_current('$ir_env', Fs), member(F, Fs), memberchk(N-_, F), !.
%% ... AND A DECLARATION WITH NO PROTOTYPE BESIDE ONE WITH PARAMETERS IS CLANG'S WARNING AT THE FORMER'S LINE, with its note at
%% the latter's: `a function declaration without a prototype is deprecated in all versions of C and is treated as a
%% zero-parameter prototype in C23, conflicting with a subsequent definition' (`declaration', and `a previous ...' where
%% the prototype came first), `conflicting prototype is here'; before a K&R definition with parameters there is no note
ir_seen_fn_note(Name, T, FL, Kind) :- atom(Name), ccl_lang(c), integer(FL), FL > 0, \+ ck_library_fn(Name), T = fn(_, Ps, V), !,
    ( nb_current('$ir_seen_fns', Ss) -> true ; Ss = [] ),
    (   append(_, [s(Name, fn(_, P0, V0), L0, K0)|Older], Ss)
    ->  (   V \== q(false, [noproto]), Ps \== [], V0 == q(false, [noproto]), K0 == declaration
        ->  ( member(s(Name, fn(_, PP, VV), _, _), Older), VV \== q(false, [noproto]), PP \== [] -> W = noproto_decl(note(FL)) ; W = noproto_conflict(subsequent, Kind, note(FL)) ),   % a prototype stood before it too: clang's shorter words
            ir_warn_file(W, Name, L0)
        ;   V == q(false, [noproto]), Kind == definition, Ps \== [], V0 == q(false, [noproto]), K0 == declaration -> ir_warn_file(noproto_conflict(subsequent, Kind, none), Name, L0)
        ;   V == q(false, [noproto]), Kind == declaration, V0 \== q(false, [noproto]), P0 \== [] -> ir_warn_file(noproto_conflict(previous, K0, note(L0)), Name, FL)
        ;   true )
    ;   true ),
    nb_setval('$ir_seen_fns', [s(Name, T, FL, Kind)|Ss]).
ir_seen_fn_note(_, _, _, _).
ir_warn_file(W, Name, L) :- ( catch('$ir_hfile'(Name, P), _, fail), atom(P) -> true ; P = none ), ( nb_current('$ir_warnings', Ws) -> true ; Ws = [] ), nb_setval('$ir_warnings', [w(W, P, L)|Ws]).
ir_noproto_note(Name, FL, Params, Var) :- atom(Name), Var == q(false, [noproto]), ccl_lang(c), !,
    ( nb_current('$ir_noproto_defs', Ds) -> true ; Ds = [] ), nb_setval('$ir_noproto_defs', [Name|Ds]),
    ( Params \== [], \+ ck_library_fn(Name) -> ir_warn_file(knr_definition, Name, FL) ; true ).
ir_noproto_note(_, _, _, _).
%% clang's words (Sema's ConvertArgumentsForCall): a callee by its name whose one parameter has a name is told by that name
ir_arg_words(many, callee(_), [P], 1, M, too_many_args_one(Nm, M)) :- ir_param_named(P, Nm), !.
ir_arg_words(many, _, _, N, M, too_many_args(N, M)).
ir_arg_words(few, callee(_), [P], 1, _, too_few_args_one(Nm)) :- ir_param_named(P, Nm), !.
ir_arg_words(few, _, _, N, M, too_few_args(N, M)).
ir_arg_words(few_at_least, callee(_), [P], 1, _, too_few_args_at_least_one(Nm)) :- ir_param_named(P, Nm), !.
ir_arg_words(few_at_least, _, _, N, M, too_few_args_at_least(N, M)).
ir_param_named(P, Nm) :- compound(P), arg(2, P, Nm), atom(Nm), Nm \== anon.
%% THE VERBOSE TRAP'S ARGUMENTS (1.6.10) point to constant strings with no `$' in them -- clang names its debug frame by them,
%% `__clang_trap_msg$CATEGORY$MESSAGE' --, else the call is refused in clang's words (its Sema's checkBuiltinVerboseTrap). The
%% strings read here: a literal, a cast of one to a pointer, one moved by a constant (`"abc" + 1', `&"abc"[1]'), a conditional
%% whose condition folds, the function's own name (`__func__'), each up to its first null character. Refused in clang's words
%% (ir_trap_no_string/1): a value of no pointer to characters (`0', a wide literal), the name of an object that is no constant.
%% Any other form is refused by name, not lowered yet -- a constant object's name, which clang's evaluator reads (a const array
%% of characters, a `const char *const', in C++ a constexpr pointer, whose type here holds its const on the characters), a call
ir_trap_strings([], []).
ir_trap_strings([A|As], [S|Ss]) :-
    ir_trap_param(A),
    (   ir_trap_string(A, S0) -> ( memberchk(36, S0) -> ir_fail(verbose_trap_arg(dollar)) ; S = S0 )
    ;   ir_trap_no_string(A) -> ir_fail(verbose_trap_arg(string))
    ;   ( A = id(N) -> W = N ; functor(A, W, _) ), ir_fail(verbose_trap_string(W)) ),
    ir_trap_strings(As, Ss).
ir_trap_string(str(Cs), S) :- !, ( append(S0, [0|_], Cs) -> S = S0 ; S = Cs ).
ir_trap_string(cast(T, E), S) :- !, ccl_resolve_type(T, ptr(_, _)), ir_trap_string(E, S).
ir_trap_string(ccast(_, T, E), S) :- !, ccl_resolve_type(T, ptr(_, _)), ir_trap_string(E, S).
ir_trap_string(bin('+', A, K), S) :- !, ir_str_plus_warn(A, K), ir_trap_string(A, S0), ir_trap_from(K, S0, S).   % its -Wstring-plus-int (1.6.110)
ir_trap_string(addr(index(A, K)), S) :- !, ir_trap_string(A, S0), ir_trap_from(K, S0, S).
ir_trap_string(cond(C, A, B), S) :- !, ccl_const_eval(C, V), ( V \== 0 -> ir_trap_string(A, S) ; ir_trap_string(B, S) ).
ir_trap_string(id(N), S) :- \+ ir_lookup(N, _), ccl_func_name(N), ir_own_name(N, F), ccl_atom_bytes(F, S).
ir_trap_string(id(N), S) :- atom(N), ir_lookup(N, loc(A, _)), ir_trap_key(A, K), nb_getval('$ir_trap_inits', Is), memberchk(K-I, Is), !, ir_trap_string(I, S).   % a constant object's initializer (1.6.39, below)
ir_trap_from(K, S0, S) :- ccl_const_eval(K, N), integer(N), N >= 0, length(P, N), append(P, S, S0).
%% A TRAP'S ARGUMENT IS ITS `const char *' PARAMETER'S FIRST (1.6.42; clang 23's Sema converts a builtin's arguments to the
%% parameters of its signature before checkBuiltinVerboseTrap reads them): a value that no `const char *' takes is refused in
%% the words of a call's argument -- in C `incompatible pointer types passing 'int[5]' to parameter of type 'const char *'',
%% an integer's `incompatible integer to pointer conversion passing 'int' ...', a record's and a floating value's `passing
%% 'struct S' to parameter of incompatible type 'const char *''; in C++ `cannot initialize a parameter of type 'const char *'
%% with an lvalue of type 'const wchar_t[2]'', and a class's `no viable conversion from 'S' to 'const char *''. A wide, a
%% UTF-16, a UTF-32 and C++20's UTF-8 literal is named by its array's type, as clang names it, C's `int[5]', `unsigned
%% short[2]' and `unsigned int[2]', C++'s `const wchar_t[2]' and `const char8_t[2]'; in C a wide literal's element is its
%% integer type, `int *' for `L"ab" + 1'. A null pointer constant passes, and the string's own words follow; a name that
%% nothing declares is `use of undeclared identifier', where the trap named it as no string. Each was
%% `argument to __builtin_verbose_trap must be a pointer to a constant string', clang 21's words, which clang 23 gives after
%% these
ir_trap_param(id(N)) :- atom(N), \+ ir_lookup(N, _), \+ ccl_func_name(N), \+ catch(ccl_declared(N, _), _, fail), \+ catch(ccl_const_eval(id(N), _), _, fail), !, ir_undeclared(N).   % a name that nothing declares: `use of undeclared identifier' (1.6.42)
ir_trap_param(A) :- catch(ir_trap_arg_type(A, T), _, fail), T \== unknown, \+ ccl_void_typed(T), ir_trap_misfit(A, T, W), !, ir_fail(W).
ir_trap_param(_).
ir_trap_arg_type(A, T) :- compound(A), A =.. [K, Cs], ir_trap_wide(K, Cs, T), !.
ir_trap_arg_type(A, T) :- ccl_type_of(A, T0), ( ccl_lang(c) -> ir_trap_c_wide(T0, T) ; T = T0 ).
%% ... a literal's array, its count of units and its null
ir_trap_wide(K, Cs, arr(int(N), base(Q, E))) :- is_list(Cs), ir_trap_wide_elem(K, Q, E, U), ( U == 16 -> ccl_utf16_count(Cs, M) ; ccl_utf8_count(Cs, M) ), N is M + 1.
ir_trap_wide_elem(wstr, Q, E, 32) :- ( ccl_lang(c) -> Q = [], E = [int] ; Q = [const], E = [wchar_t] ).
ir_trap_wide_elem(u16str, Q, E, 16) :- ( ccl_lang(c) -> Q = [], E = [unsigned, short] ; Q = [const], E = [char16_t] ).
ir_trap_wide_elem(u32str, Q, E, 32) :- ( ccl_lang(c) -> Q = [], E = [unsigned, int] ; Q = [const], E = [char32_t] ).
ir_trap_wide_elem(u8str, [const], [char8_t], 8).   % C's is no misfit: the pointer test sets a char8_t element aside
%% ... C's wide element by its integer type, as the literal's own
ir_trap_c_wide(ptr(Q, base(QE, [K])), ptr(Q, base(QE, E))) :- memberchk(K-E, [wchar_t-[int], char16_t-[unsigned, short], char32_t-[unsigned, int]]), !.
ir_trap_c_wide(T, T).
ir_trap_misfit(A, T, W) :- ccl_lang(c), !, CP = ptr([], base([const], [char])),
    (   ir_int_ptr_clash(A, T, CP, Dir) -> ir_type_aka(T, SA), W = c_int_conversion(Dir, passing, SA, 'const char *', none)
    ;   ir_ptr_clash(A, T, CP, K) -> ir_type_aka(T, SA), W = ptr_conversion(K, passing, SA, 'const char *')
    ;   ccl_resolve_type(T, R), R = base(_, _), \+ ccl_is_integer(R) -> ir_unqual(R, R1), ir_type_aka(R1, SA), W = site_conversion(passing, SA, 'const char *', none) ).
ir_trap_misfit(A, T, W) :- ccl_resolve_type(T, R),
    (   ir_record_type(R) -> ir_unqual(R, R1), ir_type_aka(R1, SA), W = no_viable_conversion(SA, 'const char *')
    ;   ir_trap_cpp_misfit(A, R) -> ( ir_trap_lvalue(A) -> Cat = lvalue ; Cat = rvalue ), ( Cat == rvalue -> ir_unqual(T, T1) ; T1 = T ), ir_type_aka(T1, SA),
        W = param_mismatch('const char *', Cat, SA) ).
%% ... C++'s: an integer, an enumeration and a bool but a null pointer constant, a floating value, a pointer or an array of no
%% plain `char'
ir_trap_cpp_misfit(A, R) :- ccl_is_integer(R), !, A \== int(0).
ir_trap_cpp_misfit(_, R) :- ccl_is_float(R), !.
ir_trap_cpp_misfit(_, R) :- ( R = ptr(_, P) ; R = arr(_, P) ), !, \+ ( ccl_resolve_type(P, base(_, [char])) ).
ir_trap_lvalue(id(N)) :- atom(N), ir_lookup(N, loc(_, _)), !.
ir_trap_lvalue(A) :- compound(A), functor(A, F, _), memberchk(F, [str, wstr, u16str, u32str, u8str, index, deref, member, arrow]), !.
%% A CONSTANT OBJECT NAMED AS A TRAP'S STRING IS ITS INITIALIZER'S (1.6.39; clang's evaluator reads it): `static const char m[]
%% = "x"', a `const char *const k = "x"', C++'s `constexpr const char *m', of the file or of the function. It was refused by
%% name, `not lowered yet: verbose_trap_string(m)'. An object of such a type keeps its initializer for the unit's traps -- a
%% constant array of characters or a constant pointer to characters, and no other, so that the list stays the traps' own --
%% keyed by its address: a global's and a static local's symbol (ir_globals/2, ir_static_locals/1), a local's register in its
%% function, so that a local that hides a global of its name, or another function's local of the register, is its own
ir_note_trap_init(K, T0, Init) :- Init \== none, ccl_resolve_type(T0, T), ir_trap_chars(T), ir_trap_const_obj(T), !,
    nb_getval('$ir_trap_inits', Is), nb_setval('$ir_trap_inits', [K-Init|Is]).
ir_note_trap_init(_, _, _).
ir_trap_key(A, A) :- sub_atom(A, 0, 1, _, '@'), !.
ir_trap_key(A, F-A) :- nb_getval('$ir_fn', F).
ir_note_local_traps([]).
ir_note_local_traps([var(N, T, Init)|Vs]) :- ( atom(N), Init \== none, ir_lookup(N, loc(A, _)), ir_trap_key(A, K) -> ir_note_trap_init(K, T, Init) ; true ), ir_note_local_traps(Vs).
ir_trap_no_string(A) :- catch(ccl_type_of(A, T0), _, fail), T0 \== unknown, ccl_resolve_type(T0, T), \+ ir_trap_chars(T), !.
ir_trap_no_string(A) :- ( A = cast(_, E) ; A = ccast(_, _, E) ), ir_trap_wide_lit(E), !.   % a cast of a wide literal (1.6.42), whose characters are no string
ir_trap_no_string(id(N)) :- atom(N), ir_lookup(N, loc(_, T0)), ccl_resolve_type(T0, T), \+ ir_trap_const_obj(T).
ir_trap_wide_lit(E) :- compound(E), functor(E, K, 1), memberchk(K, [wstr, u16str, u32str]).
ir_trap_chars(ptr(_, E)) :- ccl_resolve_type(E, base(_, Ss)), memberchk(char, Ss).
ir_trap_chars(arr(_, E)) :- ccl_resolve_type(E, base(_, Ss)), memberchk(char, Ss).
ir_trap_const_obj(arr(_, E)) :- ccl_resolve_type(E, base(Q, _)), memberchk(const, Q).
ir_trap_const_obj(ptr(Q, P)) :- ( memberchk(const, Q) -> true ; ccl_lang(cpp), ccl_resolve_type(P, base(QP, _)), memberchk(const, QP) ).
%% the function's own name, `__func__' and `__FUNCTION__', and C's `__PRETTY_FUNCTION__' as clang spells it
ir_own_name(N, F) :- ( N == '__PRETTY_FUNCTION__', catch(ir_c_pretty(F0), _, fail) -> F = F0 ; nb_getval('$ir_fn', F) ).
%% the trap's call; under `-g' a verbose trap's place is in its artificial function (clang's CGDebugInfo, CreateTrapFailureMessageFor):
%% a `DISubprogram' of that name, artificial, made once a name in the unit, and the call's location line 0 of it, inlined at the
%% call's own place
ir_trap_call(I, [Cat, Msg]) :- nb_getval('$ir_dbg_sp', sp(SP, L0)), \+ nb_getval('$ir_dbg_prologue', yes), !,
    ir_dbg_loc(SP, L0, At), ir_dbg_trap_sp(Cat, Msg, TSP), ir_dbg_next(K),
    atomic_list_concat(['!', K, ' = !DILocation(line: 0, scope: !', TSP, ', inlinedAt: !', At, ')'], T), ir_dbg_md(T), ir_ins_at(['call void @', I, '()'], K).
ir_trap_call(I, _) :- ir_ins(['call void @', I, '()']).
ir_dbg_trap_sp(Cat, Msg, SP) :- atom_codes(Pre, "__clang_trap_msg$"), atom_codes(CA, Cat), atom_codes(MA, Msg), atomic_list_concat([Pre, CA, '$', MA], Name),
    nb_getval('$ir_dbg_traps', Ts),
    (   memberchk(Name-SP, Ts) -> true
    ;   ir_dbg_next(SP), ir_dbg_mesc(Name, EN), nb_getval('$ir_dbg_file', FRef),
        atomic_list_concat(['!', SP, ' = distinct !DISubprogram(name: "', EN, '", scope: ', FRef, ', file: ', FRef, ', type: !4, flags: DIFlagArtificial, spFlags: DISPFlagDefinition, unit: !0)'], T),
        ir_dbg_md(T), nb_setval('$ir_dbg_traps', [Name-SP|Ts]) ).
%% an atomic exchange and a compare-exchange of an object through pointers to its values (GCC's generic forms, 0.194, and C11's of
%% an object that no instruction takes as it is, 0.208): an object whose size is a lock-free width and whose type is aligned to it
%% as the integer of its size, by one instruction; any other through libatomic's generic routine
ir_atomic_xchg_mem(ET, PV, XV, RV, MO) :-
    (   ir_atomic_int(ET, IL, Al)
    ->  ir_atomic_order(MO, Ord), ir_fresh(Y), ir_ins([Y, ' = load ', IL, ', ptr ', XV, ', align ', Al]),
        ir_fresh(O), ir_ins([O, ' = atomicrmw xchg ptr ', PV, ', ', IL, ' ', Y, ' ', Ord, ', align ', Al]),
        ir_ins(['store ', IL, ' ', O, ', ptr ', RV, ', align ', Al])
    ;   ir_atomic_lib('__atomic_exchange', ET, [PV, XV, RV], [MO], void, _) ).
ir_atomic_cas_mem(ET, PV, EV, DV, W, SO, FO, Ok) :-
    (   ir_atomic_int(ET, IL, Al)
    ->  ( ccl_const_eval(W, K) -> ( K =\= 0 -> Wk = 'weak ' ; Wk = '' ) ; ir_expr(W, _, _, _), Wk = '' ),
        ir_atomic_order(SO, Ord1), ir_atomic_order(FO, Ord2f), ir_cmpxchg_fail(Ord2f, Ord2),
        ir_fresh(Exp), ir_ins([Exp, ' = load ', IL, ', ptr ', EV, ', align ', Al]), ir_fresh(Des), ir_ins([Des, ' = load ', IL, ', ptr ', DV, ', align ', Al]),
        ir_fresh(R), ir_ins([R, ' = cmpxchg ', Wk, 'ptr ', PV, ', ', IL, ' ', Exp, ', ', IL, ' ', Des, ' ', Ord1, ' ', Ord2, ', align ', Al]),
        ir_fresh(Old), ir_ins([Old, ' = extractvalue { ', IL, ', i1 } ', R, ', 0']), ir_ins(['store ', IL, ' ', Old, ', ptr ', EV, ', align ', Al]),   % `*expected' takes the value found (on success it is the same value)
        ir_fresh(Ok), ir_ins([Ok, ' = extractvalue { ', IL, ', i1 } ', R, ', 1'])
    ;   ir_expr(W, _, _, _), ir_atomic_lib('__atomic_compare_exchange', ET, [PV, EV, DV], [SO, FO], i1, Ok) ).   % libatomic's routine has no weak flag
%% a fetch operation's new value, the operation over the old value and the operand
ir_rmw_new(Op, EL, XV, Old, New) :- ir_fresh(New), ir_ins([New, ' = ', Op, ' ', EL, ' ', Old, ', ', XV]).
%% A POINTER'S ATOMIC ADDITION AND SUBTRACTION (0.208): one `atomicrmw' over the pointer as an i64 -- `atomicrmw add ptr, ptr' LLVM
%% refused, libc++'s `atomic<T *>::fetch_add' among them -- the delta in elements for C11's builtin, as clang scales it, in bytes for
%% GCC's, as GCC has it; the result the old pointer, or the new for an `_add_fetch'
ir_atomic_ptr_rmw(B, P, X, MO, Scaled, Op, After, V, ET) :-
    ir_atomic_place(B, P, PV, ET, _), ir_expr(X, XV0, XT, XL), ir_convert(XV0, XT, XL, base([], [long]), i64, XV),
    ( Scaled == yes, ccl_resolve_type(ET, ptr(_, PE)), catch(ccl_size_of(PE, ES0), _, fail) -> ES = ES0 ; ES = 1 ),
    ( ES =:= 1 -> D = XV ; ir_fresh(D), ir_ins([D, ' = mul i64 ', XV, ', ', ES]) ),
    ir_atomic_order(MO, Ord), ir_fresh(Old), ir_ins([Old, ' = atomicrmw ', Op, ' ptr ', PV, ', i64 ', D, ' ', Ord]),
    ( After == none -> R = Old ; ir_fresh(R), ir_ins([R, ' = ', After, ' i64 ', Old, ', ', D]) ),
    ir_fresh(V), ir_ins([V, ' = inttoptr i64 ', R, ' to ptr']).
%% the object P points to is a pointer: its type asked, nothing emitted
ir_atomic_ptr_place(P) :- catch(ccl_type_of(P, PT0), _, fail), ccl_resolve_type(PT0, PT1), ( PT1 = ptr(_, AT) ; PT1 = arr(_, AT) ), ccl_resolve_type(AT, ptr(_, _)), !.
ir_bit_builtin(B, I) :- ccl_bit_builtin(B, I).   % the table is the inference's (0.129: it types the call)
%% A `g' FORM'S OPERANDS (1.6.89), in clang's words: `1st argument must be a scalar unsigned integer type (was 'int')' and `2nd argument must be
%% a scalar 'int' type (was 'long')'; a struct's was `not lowered yet', and a signed operand was counted
ir_bitg_operands(X, XT0, Rest) :- ccl_unref(XT0, XT), ( ccl_bit_unsigned(XT) -> true ; ir_operand_aka(X, XT, drop, A), ir_fail(bitg_first(A)) ),
    ( Rest = [Fb], catch(ccl_type_of(Fb, FT0), _, fail), FT0 \== unknown, ccl_unref(FT0, FT), \+ ccl_bit_int_arg(FT) -> ir_operand_aka(Fb, FT, drop, B), ir_fail(bitg_second(B)) ; true ).
%% AN OPERAND'S TYPE AS CLANG SPELLS IT (1.6.89): its type as the inference has it, written -- a typedef's name and its aka, a record's
%% qualifiers where Cv is keep (the conversion's words keep them; a `g' form's drop them), and in C++ an elaborated name with its tag,
%% `struct n::S', where the class's name alone was
ir_operand_aka(X, XT0, Cv, A) :- ( catch(ccl_type_of(X, T0), _, fail), T0 \== unknown -> true ; T0 = XT0 ), ccl_unref(T0, T1), ( Cv == keep -> T = T1 ; ir_unqual(T1, T) ),
    ( ir_elab_text(T, A0) -> A = A0 ; ir_type_aka(T, A) ).
ir_elab_text(base(Q, [X]), A) :- ccl_lang(cpp), compound(X), X =.. [Tag, N, none], memberchk(Tag, [struct, class, union]),
    ( atom(N) -> ( catch(ck_c_type_text(base([], [typedef(N)]), S0), _, fail), atom(S0) -> S = S0 ; S = N ) ; N = scoped(Ns, M), is_list(Ns), atom(M) -> append(Ns, [M], Ps), atomic_list_concat(Ps, '::', S) ),   % a class's flat name as the program spells it, `n::S' (1.6.98)
    findall(W, ( member(W, [const, volatile]), is_list(Q), memberchk(W, Q) ), Ws), atomic_list_concat(Ws, ' ', Cv), ( Cv == '' -> P = '' ; atom_concat(Cv, ' ', P) ),
    atomic_list_concat([P, Tag, ' ', S], A).
ir_bit_width(LL, W) :- atom(LL), atom_concat(i, A, LL), atom_number(A, W), integer(W), W > 0.   % any integer width (0.129): an `unsigned __int128' is `i128' -- libc++ 21's __countl_zero calls __builtin_clzg on one, libc++ 18 split it in two 64-bit calls -- and a `_BitInt(N)' its own `iN'
ir_widen128(V, T, LL, W) :- ( LL == i128 -> W = V ; ir_is_bool(T) -> ir_op1(zext, LL, V, i128, W) ; ir_signed(T) -> ir_op1(sext, LL, V, i128, W) ; ir_op1(zext, LL, V, i128, W) ).
%% THE ADDRESS OF A va_list (0.160), which `va_arg' and the intrinsics take: an array va_list (x86-64's, AAPCS64's on Linux) is its
%% address as a value, and so is the pointer a parameter of that type decayed to; Apple's arm64 has a `char *', an object, whose
%% address is its variable's place -- its value had been taken for the address, and `va_arg' read through the char pointer
ir_va_list_addr(AP, P) :- ( ir_arch(aapcs), catch(pp_os(darwin), _, fail) -> ir_lval(AP, P, _, _) ; ir_expr(AP, P, _, _) ).
ir_va_intrinsic('__builtin_va_start', 'llvm.va_start', 1).
ir_va_intrinsic('__builtin_va_end', 'llvm.va_end', 1).
ir_va_intrinsic('__builtin_va_copy', 'llvm.va_copy', 2).
%% `va_arg' OF A STRUCT, A UNION OR A COMPLEX ON x86-64 (SysV 3.5.7, 0.117). LLVM's `va_arg' instruction cannot expand an
%% aggregate -- clang writes that expansion itself, and so does this lowering -- over the list's four fields: gp_offset
%% (i32 at 0), fp_offset (i32 at 4), overflow_arg_area (ptr at 8) and reg_save_area (ptr at 16). A value that ir_abi
%% passes in registers (`direct') takes them when the saved registers still hold all its eightbytes -- gp_offset
%% <= 48 - 8 * INTEGER eightbytes and fp_offset <= 176 - 16 * SSE eightbytes -- and then each eightbyte is read from
%% the slot of its own class (an INTEGER one 8 bytes on from the last, an SSE one 16) into a temporary, and the two
%% offsets move on; otherwise, and always for a value that goes in memory, it lies in the overflow area, which is
%% aligned to 16 for a type that needs more than 8, and moves on by the size rounded up to 8. The value is then
%% loaded from the temporary or from the area.
ir_va_arg_aggregate(P, T, LL, V) :-
    ( LL == i128 -> Abi = direct([piece(i64, 0), piece(i64, 8)]) ; LL == x86_fp80 -> Abi = memory(LL, 16) ; ir_abi(T, Abi) ), ccl_size_align(T, Size, Align),   % a long double is X87: always the overflow area, aligned 16 (0.131: LLVM's own va_arg read it wrong)
    ir_label(LM), ir_label(LJ),
    (   Abi = direct(Pcs), Size > 0
    ->  ir_piece_classes(Pcs, 0, 0, NG, NS), ir_label(LR), ir_tmp(LL, Tmp),
        ir_fresh(FpP), ir_ins([FpP, ' = getelementptr i8, ptr ', P, ', i64 4']),
        ir_fresh(RsP), ir_ins([RsP, ' = getelementptr i8, ptr ', P, ', i64 16']),
        ir_fresh(Gp), ir_ins([Gp, ' = load i32, ptr ', P]), ir_fresh(Fp), ir_ins([Fp, ' = load i32, ptr ', FpP]),
        GpMax is 48 - NG * 8, FpMax is 176 - NS * 16,
        ir_fresh(C1), ir_ins([C1, ' = icmp ule i32 ', Gp, ', ', GpMax]), ir_fresh(C2), ir_ins([C2, ' = icmp ule i32 ', Fp, ', ', FpMax]),
        ir_fresh(C), ir_ins([C, ' = and i1 ', C1, ', ', C2]), ir_end(['br i1 ', C, ', label %', LR, ', label %', LM]),
        ir_block(LR), ir_fresh(Rs), ir_ins([Rs, ' = load ptr, ptr ', RsP]),
        ir_va_fetch(Pcs, Rs, Gp, Fp, 0, 0, Tmp),
        ( NG > 0 -> GpN is NG * 8, ir_fresh(Gp2), ir_ins([Gp2, ' = add i32 ', Gp, ', ', GpN]), ir_ins(['store i32 ', Gp2, ', ptr ', P]) ; true ),
        ( NS > 0 -> FpN is NS * 16, ir_fresh(Fp2), ir_ins([Fp2, ' = add i32 ', Fp, ', ', FpN]), ir_ins(['store i32 ', Fp2, ', ptr ', FpP]) ; true ),
        ir_cur_label(LR1), ir_end(['br label %', LJ]),
        ir_block(LM), ir_va_overflow(P, Size, Align, Oa), ir_cur_label(LM1), ir_end(['br label %', LJ]),
        ir_block(LJ), ir_fresh(Addr), ir_ins([Addr, ' = phi ptr [ ', Tmp, ', %', LR1, ' ], [ ', Oa, ', %', LM1, ' ]'])
    ;   Abi = memory(_, _)
    ->  ir_end(['br label %', LM]), ir_block(LM), ir_va_overflow(P, Size, Align, Addr), ir_end(['br label %', LJ]), ir_block(LJ)
    ),
    ir_fresh(V), ir_ins([V, ' = load ', LL, ', ptr ', Addr]).
%% `va_arg' ON LINUX AARCH64 (AAPCS64 B.4, as clang expands it; 0.131). The va_list is { ptr __stack, ptr __gr_top, ptr
%% __vr_top, i32 __gr_offs, i32 __vr_offs }; LLVM's own `va_arg' takes it for Apple's `char *', and read a scalar wrong
%% here. A floating scalar or an HFA is read from the SIMD registers' save area (__vr_offs, 16 bytes a register, an HFA's
%% members one register each, gathered into a temporary), anything else from the general registers' (__gr_offs, 8 bytes a
%% register, a 16-aligned value from an even one), a composite past 16 bytes as the pointer it was passed by. An offset
%% that is already 0 or more, or that the value takes past 0, sends it to the stack (__stack: aligned 16 for a type that
%% needs it, moved on by the size rounded up to 8), and the registers it took are not given back (AAPCS64's rule).
ir_va_arg_aapcs(P, T, LL, V) :-
    ccl_size_align(T, Size, Align), ( ( ir_is_aggregate(T) ; ir_vec_ll(LL) ) -> ir_abi(T, Abi) ; Abi = scalar ),
    (   Abi = indirect(_, _) -> Ind = yes, Fpr = no, RegSize = 8, NElt = 0
    ;   ir_va_fpr(LL, Abi, NElt, EltLL, EltSize) -> Ind = no, Fpr = yes, RegSize is 16 * NElt
    ;   Ind = no, Fpr = no, NElt = 0, RegSize is (Size + 7) // 8 * 8 ),
    ( Fpr == yes -> OffsAt = 28, TopAt = 16 ; OffsAt = 24, TopAt = 8 ),
    ir_label(LMaybe), ir_label(LReg), ir_label(LStack), ir_label(LEnd),
    ir_fresh(OffsP), ir_ins([OffsP, ' = getelementptr i8, ptr ', P, ', i64 ', OffsAt]),
    ir_fresh(Offs0), ir_ins([Offs0, ' = load i32, ptr ', OffsP]),
    ir_fresh(C0), ir_ins([C0, ' = icmp sge i32 ', Offs0, ', 0']), ir_end(['br i1 ', C0, ', label %', LStack, ', label %', LMaybe]),
    ir_block(LMaybe),
    (   Fpr == no, Ind == no, Align > 8 -> ir_fresh(O1), ir_ins([O1, ' = add i32 ', Offs0, ', 15']), ir_fresh(Offs), ir_ins([Offs, ' = and i32 ', O1, ', -16'])
    ;   Offs = Offs0 ),
    ir_fresh(New), ir_ins([New, ' = add i32 ', Offs, ', ', RegSize]), ir_ins(['store i32 ', New, ', ptr ', OffsP]),
    ir_fresh(C1), ir_ins([C1, ' = icmp sle i32 ', New, ', 0']), ir_end(['br i1 ', C1, ', label %', LReg, ', label %', LStack]),
    ir_block(LReg),
    ir_fresh(TopP), ir_ins([TopP, ' = getelementptr i8, ptr ', P, ', i64 ', TopAt]), ir_fresh(Top), ir_ins([Top, ' = load ptr, ptr ', TopP]),
    ir_fresh(O64), ir_ins([O64, ' = sext i32 ', Offs, ' to i64']), ir_fresh(RA), ir_ins([RA, ' = getelementptr i8, ptr ', Top, ', i64 ', O64]),
    ( Fpr == yes, NElt > 1 -> ir_tmp(LL, Tmp), ir_va_hfa_copy(0, NElt, EltLL, EltSize, RA, Tmp), RegAddr = Tmp ; RegAddr = RA ),
    ir_cur_label(LR1), ir_end(['br label %', LEnd]),
    ir_block(LStack), ir_fresh(SP0), ir_ins([SP0, ' = load ptr, ptr ', P]),
    (   Ind == no, Align > 8
    ->  ir_fresh(I0), ir_ins([I0, ' = ptrtoint ptr ', SP0, ' to i64']), ir_fresh(I1), ir_ins([I1, ' = add i64 ', I0, ', 15']),
        ir_fresh(I2), ir_ins([I2, ' = and i64 ', I1, ', -16']), ir_fresh(SP), ir_ins([SP, ' = inttoptr i64 ', I2, ' to ptr'])
    ;   SP = SP0 ),
    ( Ind == yes -> Step = 8 ; Step is (Size + 7) // 8 * 8 ),
    ir_fresh(SN), ir_ins([SN, ' = getelementptr i8, ptr ', SP, ', i64 ', Step]), ir_ins(['store ptr ', SN, ', ptr ', P]),
    ir_cur_label(LS1), ir_end(['br label %', LEnd]),
    ir_block(LEnd), ir_fresh(A0), ir_ins([A0, ' = phi ptr [ ', RegAddr, ', %', LR1, ' ], [ ', SP, ', %', LS1, ' ]']),
    ( Ind == yes -> ir_fresh(A), ir_ins([A, ' = load ptr, ptr ', A0]) ; A = A0 ),
    ir_fresh(V), ir_ins([V, ' = load ', LL, ', ptr ', A]).
%% `va_arg' OF AN AGGREGATE ON APPLE'S ARM64 (0.160), as clang's EmitDarwinVAArg expands it: the va_list is a `char *', every
%% variadic argument lies on the stack in 8-byte slots, a value aligned past 8 rounds the pointer up to its alignment first,
%% the pointer moves on by the size rounded up to 8, and a composite past 16 bytes that is no HFA was passed by a pointer,
%% which is read and then its value (an HFA of any size lies there by value); an empty record takes no slot. It was refused,
%% `va_arg_of_aggregate'. No Apple machine is here: the driver gate runs this expansion and clang's for arm64-apple-macos,
%% both retargeted to this host, over one buffer (test/c/link/va_darwin.c), and compares what they read
ir_va_arg_darwin(P, T, LL, V) :-
    ccl_size_align(T, Size, Align), ir_abi(T, Abi),
    ( Abi = indirect(_, _) -> Ind = yes, DSize = 8, DAlign = 8 ; Ind = no, DSize = Size, DAlign = Align ),
    ir_fresh(Cur), ir_ins([Cur, ' = load ptr, ptr ', P]),
    (   DAlign > 8
    ->  M is DAlign - 1, ir_fresh(I0), ir_ins([I0, ' = ptrtoint ptr ', Cur, ' to i64']), ir_fresh(I1), ir_ins([I1, ' = add i64 ', I0, ', ', M]),
        ir_fresh(I2), ir_ins([I2, ' = and i64 ', I1, ', -', DAlign]), ir_fresh(A0), ir_ins([A0, ' = inttoptr i64 ', I2, ' to ptr'])
    ;   A0 = Cur ),
    (   ( Size =:= 0 ; ir_empty_class(T) ) -> true
    ;   Step is (DSize + 7) // 8 * 8, ir_fresh(N), ir_ins([N, ' = getelementptr inbounds i8, ptr ', A0, ', i64 ', Step]), ir_ins(['store ptr ', N, ', ptr ', P]) ),
    ( Ind == yes -> ir_fresh(A), ir_ins([A, ' = load ptr, ptr ', A0]) ; A = A0 ),
    ir_fresh(V), ir_ins([V, ' = load ', LL, ', ptr ', A]).
%% the SIMD registers' kind: a floating scalar one register, an HFA (`[K x T]', ir_abi_/6) K registers of its member's type
ir_va_fpr(LL, scalar, 1, LL, Sz) :- memberchk(LL-Sz, [float-4, double-8, half-2, fp128-16]), !.
ir_va_fpr(LL, scalar, 1, LL, 16) :- ir_vec_ll(LL), !.                                   % a legal vector: one SIMD register (0.162)
ir_va_fpr(LL, direct([piece(P, 0)]), 1, LL, 16) :- ir_vec_ll(P), !.                    % an illegal one passed as `<2 x i32>' or `<4 x i32>' too
ir_va_fpr(_, direct([piece(P, 0)]), K, ET, Sz) :- atom(P), atom_concat('[', R0, P), once(sub_atom(R0, B, 3, _, ' x ')), sub_atom(R0, 0, B, _, KA), B3 is B + 3, sub_atom(R0, B3, _, 0, Rest), atom_concat(ET, ']', Rest),
    ( memberchk(ET-Sz, [float-4, double-8, fp128-16]) -> true ; ir_vec_ll(ET), ir_vec_ll_bytes(ET, Sz) ), atom_number(KA, K).   % an HFA, or a short-vector one (0.162)
ir_vec_ll_bytes(LL, S) :- atom_concat('<', R0, LL), once(sub_atom(R0, B, 3, _, ' x ')), sub_atom(R0, 0, B, _, NA), atom_number(NA, N), B3 is B + 3, sub_atom(R0, B3, _, 0, R1), atom_concat(EL, '>', R1), ir_lane_bits(EL, EB), S is N * EB // 8.
%% an HFA's members, each from its own 16-byte register slot into the temporary, one after the other
ir_va_hfa_copy(I, N, _, _, _, _) :- I >= N, !.
ir_va_hfa_copy(I, N, ET, Sz, RA, Tmp) :- SO is I * 16, DO is I * Sz,
    ir_fresh(S), ir_ins([S, ' = getelementptr i8, ptr ', RA, ', i64 ', SO]), ir_fresh(X), ir_ins([X, ' = load ', ET, ', ptr ', S]),
    ir_fresh(D), ir_ins([D, ' = getelementptr i8, ptr ', Tmp, ', i64 ', DO]), ir_ins(['store ', ET, ' ', X, ', ptr ', D]),
    I1 is I + 1, ir_va_hfa_copy(I1, N, ET, Sz, RA, Tmp).
%% the INTEGER and the SSE eightbytes of a direct value: an integer piece is INTEGER, a floating one SSE
ir_piece_classes([], G, S, G, S).
ir_piece_classes([piece(PLL, _)|Ps], G0, S0, G, S) :-
    ( ir_sse_piece(PLL) -> G1 = G0, S1 is S0 + 1 ; G1 is G0 + 1, S1 = S0 ), ir_piece_classes(Ps, G1, S1, G, S).
ir_sse_piece(PLL) :- ( memberchk(PLL, [double, float, '<2 x float>', fp128]) -> true ; atom(PLL), sub_atom(PLL, 0, 1, _, '<') ).   % a vector piece is one SSE register (0.162)
%% each piece from the saved registers into the temporary: the INTEGER ones from gp_offset on, 8 bytes apart, the SSE ones from fp_offset on, 16 apart
ir_va_fetch([], _, _, _, _, _, _).
ir_va_fetch([piece(PLL, Off)|Ps], Rs, Gp, Fp, GA, FA, Tmp) :-
    (   ir_sse_piece(PLL) -> Base = Fp, Add = FA, GA1 = GA, FA1 is FA + 16
    ;   Base = Gp, Add = GA, GA1 is GA + 8, FA1 = FA ),
    ( Add == 0 -> Ix = Base ; ir_fresh(Ix), ir_ins([Ix, ' = add i32 ', Base, ', ', Add]) ),
    ir_fresh(Ix64), ir_ins([Ix64, ' = zext i32 ', Ix, ' to i64']),
    ir_fresh(Src), ir_ins([Src, ' = getelementptr i8, ptr ', Rs, ', i64 ', Ix64]),
    ir_fresh(Val), ir_ins([Val, ' = load ', PLL, ', ptr ', Src]),
    ir_fresh(Dst), ir_ins([Dst, ' = getelementptr i8, ptr ', Tmp, ', i64 ', Off]), ir_ins(['store ', PLL, ' ', Val, ', ptr ', Dst]),
    ir_va_fetch(Ps, Rs, Gp, Fp, GA1, FA1, Tmp).
%% the overflow area: the argument's address (aligned to 16 when its type needs more than 8) and the area moved on by its size rounded up to 8
ir_va_overflow(P, Size, Align, Addr) :-
    ir_fresh(OvP), ir_ins([OvP, ' = getelementptr i8, ptr ', P, ', i64 8']), ir_fresh(Oa), ir_ins([Oa, ' = load ptr, ptr ', OvP]),
    (   Align > 8
    ->  ir_fresh(I0), ir_ins([I0, ' = ptrtoint ptr ', Oa, ' to i64']), ir_fresh(I1), ir_ins([I1, ' = add i64 ', I0, ', 15']),
        ir_fresh(I2), ir_ins([I2, ' = and i64 ', I1, ', -16']), ir_fresh(Addr), ir_ins([Addr, ' = inttoptr i64 ', I2, ' to ptr'])
    ;   Addr = Oa ),
    Step is (Size + 7) // 8 * 8,
    ir_fresh(Next), ir_ins([Next, ' = getelementptr i8, ptr ', Addr, ', i64 ', Step]), ir_ins(['store ptr ', Next, ', ptr ', OvP]).
ir_c11_rmw('__c11_atomic_fetch_add', add). ir_c11_rmw('__c11_atomic_fetch_sub', sub). ir_c11_rmw('__c11_atomic_fetch_and', and).
ir_c11_rmw('__c11_atomic_fetch_or', or).   ir_c11_rmw('__c11_atomic_fetch_xor', xor). ir_c11_rmw('__c11_atomic_exchange', xchg).
%% A FLOATING OBJECT'S ADDITION AND SUBTRACTION ARE LLVM'S `fadd' AND `fsub' (0.206): C++20's `std::atomic<float>::fetch_add'
%% is `__c11_atomic_fetch_add' over a float, and `atomicrmw add' of one LLVM refused (`operand must be an integer')
ir_rmw_fp(EL, add, fadd) :- ir_fp_ll(EL), !.
ir_rmw_fp(EL, sub, fsub) :- ir_fp_ll(EL), !.
ir_rmw_fp(_, Op, Op).
ir_cmpxchg_fail(release, monotonic) :- !.                                                         % a failure ordering is never a release
ir_cmpxchg_fail(acq_rel, acquire) :- !.
ir_cmpxchg_fail(O, O).
%% AN `_Atomic' OBJECT IS READ AND WRITTEN ATOMICALLY (C11 6.7.3, 7.17.7; 0.99: its loads and stores were plain): a
%% load or a store through its slot is the sequentially consistent instruction, `x++', `x += n', `x |= m' an atomicrmw
ir_atomic_q(T) :- ccl_resolve_type(T, RT), ( RT = base(Q, _) ; RT = ptr(Q, _) ), memberchk('_Atomic', Q), !.   % an atomic pointer too, `_Atomic(int *)' and `int *_Atomic' (0.208): its loads and stores were plain
ir_int_ll(LL) :- atom(LL), atom_codes(LL, [0'i|Ds]), Ds \== [], catch(number_codes(_, Ds), _, fail).
ir_atomic_binop('+', add). ir_atomic_binop('-', sub). ir_atomic_binop('&', and). ir_atomic_binop('|', or). ir_atomic_binop('^', xor).
ir_atomic_rmw('__atomic_add_fetch', add, add).     ir_atomic_rmw('__atomic_fetch_add', add, none).
ir_atomic_rmw('__atomic_sub_fetch', sub, sub).     ir_atomic_rmw('__atomic_fetch_sub', sub, none).
ir_atomic_rmw('__atomic_and_fetch', and, and).     ir_atomic_rmw('__atomic_fetch_and', and, none).
ir_atomic_rmw('__atomic_or_fetch', or, or).        ir_atomic_rmw('__atomic_fetch_or', or, none).
ir_atomic_rmw('__atomic_xor_fetch', xor, xor).     ir_atomic_rmw('__atomic_fetch_xor', xor, none).
ir_atomic_rmw('__atomic_nand_fetch', nand, nand).   ir_atomic_rmw('__atomic_fetch_nand', nand, none).   % ~(old & v) after (1.6.88)
ir_atomic_rmw('__atomic_exchange_n', xchg, none).
ir_atomic_place(B, P, PV, ET, EL) :-
    ir_expr(P, PV, PT, _), ccl_resolve_type(PT, PT1),
    ( PT1 = ptr(_, ET0) -> true ; PT1 = arr(_, ET0) -> true ; ir_fail(atomic_builtin(B)) ),
    ir_atomic_plain(ET0, ET), ir_type(ET, EL).                             % `volatile _Tp *' is the same object to the instruction
ir_atomic_plain(base(Q, S), base(Q1, S)) :- !, findall(X, ( member(X, Q), ( X = taligned(_) ; X = aligned(_) ; X == '_Atomic' ) ), Q1).   % its alignment kept (0.205): a TYPEDEF's, libc++ 21's atomic_ref `_Aligned_Tp'; an `_Atomic' type's (0.206, ccl_size_align/3)
ir_atomic_plain(T, T).
%% an operand of `__builtin_assume' that does something (1.6.84): a call, an assignment or a step anywhere in it
ir_assume_effects(E) :- compound(E), ( E = call(_, _) ; E = assign(_, _, _) ; memberchk(E, [preinc(_), predec(_), postinc(_), postdec(_)]) ), !.
ir_assume_effects(E) :- compound(E), E =.. [_|As], member(A, As), ir_assume_effects(A), !.
ir_atomic_align(T, A) :- ccl_resolve_type(T, T1), ( ccl_size_align(T1, _, A0) -> A = A0 ; A = 8 ).
%% the LLVM types an atomic load and store take as they are: an integer, a floating type of a power-of-two size, a pointer (0.206);
%% x86's `x86_fp80' is 80 bits, which LLVM's atomic instructions refuse, and moves through libatomic as clang's does (ir_load_slot/4)
ir_atomic_scalar_ll(EL) :- ( ir_int_ll(EL) ; memberchk(EL, [float, double, half, fp128]) ; EL == ptr ), !.
ir_atomic_order(MO, Ord) :- ( ccl_const_eval(MO, K), ir_atomic_ord(K, Ord0) -> Ord = Ord0 ; Ord = seq_cst ).
ir_atomic_ord(0, monotonic).  ir_atomic_ord(1, acquire).  ir_atomic_ord(2, acquire).
ir_atomic_ord(3, release).    ir_atomic_ord(4, acq_rel).  ir_atomic_ord(5, seq_cst).
%% the integer a generic atomic builtin moves an object as (0.194): its size a lock-free width, its type aligned to it
ir_atomic_int(ET, IL, Al) :- ccl_resolve_type(ET, T1), ccl_size_align(T1, S, Al), ccl_lock_free_width(S), Al >= S, !, Bits is S * 8, atomic_list_concat([i, Bits], IL).
%% libatomic's generic routine (0.194): the object's size, the pointers, the orders as the program gives them at run time
ir_atomic_lib(B, ET, Ptrs, Ords, RL, R) :-
    ccl_resolve_type(ET, T1), ( ccl_size_align(T1, S, _) -> true ; ir_fail(atomic_builtin(B)) ),
    ir_atomic_lib_ords(Ords, OAs),
    findall(A, ( member(PV, Ptrs), atomic_list_concat(['ptr ', PV], A) ), PAs), atomic_list_concat(['i64 ', S], SA),
    append([SA|PAs], OAs, As), ir_join(As, ', ', ArgTxt),
    findall(ptr, member(_, Ptrs), PLs), findall(i32, member(_, Ords), OLs), append([i64|PLs], OLs, Ls), ir_join(Ls, ', ', LTxt),
    ( RL == i1 -> RS = 'zeroext i1' ; RS = RL ),
    atomic_list_concat(['declare ', RS, ' @', B, '(', LTxt, ')'], Decl), ir_note_extern(B, raw(Decl)),
    (   RL == void -> ir_ins(['call void @', B, '(', ArgTxt, ')'])
    ;   ir_fresh(R), ir_ins([R, ' = call ', RS, ' @', B, '(', ArgTxt, ')']) ).
ir_atomic_lib_ords([], []).
ir_atomic_lib_ords([MO|Ms], [A|As]) :- ir_expr(MO, V0, T0, L0), ir_convert(V0, T0, L0, base([], [int]), i32, V), atomic_list_concat(['i32 ', V], A), ir_atomic_lib_ords(Ms, As).
%% A READ-MODIFY-WRITE OF AN `_Atomic' OBJECT THAT NO ONE INSTRUCTION DOES IS A COMPARE-EXCHANGE LOOP (C17 6.5.16.2/3, 6.5.2.4/2;
%% 0.208), as clang's: `x *= 3', `x /= 2', `x %= 7', the shifts, a floating `*=' and `/=', a pointer's `p++', and every one of an x86
%% `long double', through libatomic's routine -- each was a load and a store, another thread's write between them lost. The object is
%% loaded once into a temporary; the new value is computed from the old and exchanged where the object still holds the old, else the
%% loop goes again from what the exchange found there. Step makes New from Old; the temporary holds the object's own bytes, so an x86
%% `long double's padding compares equal, and the new one's padding is zero
ir_atomic_loop(Slot, T, LL, Step, Old, New) :-
    ir_atomic_align(T, Al), ir_fresh(Exp), ir_alloca_typed(Exp, T),
    (   LL == x86_fp80 -> ir_atomic_lib('__atomic_load', T, [Slot, Exp], [int(5)], void, _)
    ;   ir_fresh(I0), ir_ins([I0, ' = load atomic ', LL, ', ptr ', Slot, ' seq_cst, align ', Al]), ir_ins(['store ', LL, ' ', I0, ', ptr ', Exp]) ),
    ir_label(LLoop), ir_label(LDone), ir_block(LLoop),
    ir_fresh(Old), ir_ins([Old, ' = load ', LL, ', ptr ', Exp]),
    call(Step, Old, New),
    (   LL == x86_fp80
    ->  ir_fresh(Des), ir_alloca_typed(Des, T), ccl_resolve_type(T, T1), ccl_size_align(T1, S, _),
        ir_note_extern('llvm.memset.p0.i64', raw('declare void @llvm.memset.p0.i64(ptr, i8, i64, i1)')),
        ir_ins(['call void @llvm.memset.p0.i64(ptr ', Des, ', i8 0, i64 ', S, ', i1 false)']), ir_ins(['store ', LL, ' ', New, ', ptr ', Des]),
        ir_atomic_lib('__atomic_compare_exchange', T, [Slot, Exp, Des], [int(5), int(5)], i1, Ok)
    ;   ir_cas_ll(LL, IL), ir_bits_to(LL, IL, Old, OI), ir_bits_to(LL, IL, New, NI),
        ir_fresh(P), ir_ins([P, ' = cmpxchg ptr ', Slot, ', ', IL, ' ', OI, ', ', IL, ' ', NI, ' seq_cst seq_cst, align ', Al]),
        ir_fresh(CI), ir_ins([CI, ' = extractvalue { ', IL, ', i1 } ', P, ', 0']), ir_fresh(Ok), ir_ins([Ok, ' = extractvalue { ', IL, ', i1 } ', P, ', 1']),
        ir_bits_to(IL, LL, CI, Cur), ir_ins(['store ', LL, ' ', Cur, ', ptr ', Exp]) ),
    ir_end(['br i1 ', Ok, ', label %', LDone, ', label %', LLoop]), ir_block(LDone).
%% the type a compare-exchange takes a value as: an integer or a pointer as it is, a floating value as the integer of its bits, an
%% x86 `long double' through libatomic
ir_cas_ll(LL, LL) :- ( ir_int_ll(LL) ; LL == ptr ), !.
ir_cas_ll(float, i32) :- !.
ir_cas_ll(double, i64) :- !.
ir_cas_ll(half, i16) :- !.
ir_cas_ll(fp128, i128) :- !.
ir_cas_ll(x86_fp80, x86_fp80).
%% a value as another type of its bits
ir_bits_to(LL, LL, V, V) :- !.
ir_bits_to(LL, IL, V, W) :- ir_fresh(W), ir_ins([W, ' = bitcast ', LL, ' ', V, ' to ', IL]).
%% a call under the ABI: a struct returned in memory gets a temporary as its
%% sret argument, one returned in pieces is stored to a temporary and loaded
%% back as the struct; a struct argument is handed over the same way
ir_call_(Callee, RT, Ps, Var, Args, V) :-
    ir_ret_abi(RT, RetAbi),
    nb_getval('$ir_sret_into', Into), nb_setval('$ir_sret_into', none),   % THE DESTINATION OF THIS CALL'S RESULT, if its consumer named one (ir_init, the return of a call): read first, so that no call in the arguments takes it
    (   ( RetAbi = memory(_, _) ; RetAbi = indirect(_, _) )
    ->  ir_type(RT, RLL), ( Into \== none -> Sret = Into ; ir_tmp(RLL, Sret) ), ir_sret_attr(RetAbi, SA), atomic_list_concat([SA, ' ', Sret], LeadPart), Lead = [LeadPart], LeadLL = [ptr], CL = void
    ;   Lead = [], LeadLL = [], ( RetAbi = direct(Pcs) -> ir_pieces_type(Pcs, CL) ; ir_scalar_abi_ll(RT, CL) ) ),
    ir_regs_start(RetAbi, R0), ir_args_noted(Callee, Ps, ir_args_(Args, Ps, R0, Parts0, PLLs0)), append(Lead, Parts0, Parts), append(LeadLL, PLLs0, PLLs), ir_join(Parts, ', ', ArgTxt),
    ( RetAbi == scalar, CL \== void -> ir_ext(RT, CL, RE) ; RE = none ), ir_ext_ret(RE, CL, CLA),
    ( ir_variadic(Var) -> ( PLLs == [] -> PL = '...' ; ir_join(PLLs, ', ', PL0), atom_concat(PL0, ', ...', PL) ), atomic_list_concat([CLA, ' (', PL, ')'], Sig) ; Sig = CLA ),
    (   CL == void
    ->  ir_emit_call(none, Sig, Callee, ArgTxt),
        ( RetAbi == scalar -> V = none ; Into \== none -> V = Sret ; ir_fresh(V), ir_ins([V, ' = load ', RLL, ', ptr ', Sret]) )
    ;   ir_fresh(R), ir_emit_call(R, Sig, Callee, ArgTxt),
        (   RetAbi = direct(RPcs) -> ir_type(RT, RLL2), ir_cover_ll(RT, RLL2, RPcs, TL2), ir_tmp(TL2, T2), ir_ins(['store ', CL, ' ', R, ', ptr ', T2]), ir_fresh(V), ir_ins([V, ' = load ', RLL2, ', ptr ', T2])
        ;   ir_type(RT, RLL3), ir_from_abi(RLL3, CL, R, V) ) ).
%% ---- EXCEPTIONS (0.108): a call is an INVOKE where an exception it lets out has somewhere to go -- a try around it,
%% or a scope with destructors or defers to run -- and its unwind edge is a landing pad made at the call: it lists
%% every enclosing handler's type_info (innermost first) and `cleanup', runs the defers of the scopes it leaves up to
%% the innermost try, tests the selector against that try's handlers, then the next try's, and else resumes. Code
%% run while unwinding makes plain calls (an exception out of a destructor there is terminate's business).
ir_emit_call(R, Sig, Callee, ArgTxt) :- atom(Callee), ir_invoke_needed, !,
    ir_live_block,
    ir_label(Lok), ir_label(Llp),
    ( R == none -> Pre = [] ; Pre = [R, ' = '] ),
    append(Pre, ['invoke ', Sig, ' ', Callee, '(', ArgTxt, ') to label %', Lok, ' unwind label %', Llp], Ins), ir_end(Ins),
    ir_landing_pad(Llp), ir_block(Lok).
%% ... A CALL OF A CALLEE THAT DOES NOT THROW IS A PLAIN CALL (0.232), marked `nounwind' as clang marks it: no landing pad,
%% and no entry of the function's call-site table, so an exception that breaks the callee's noexcept meets the personality
%% routine's terminate where the caller has a table, and the callee's own guard where it has none (ir_nx_guard/4). It was
%% an invoke under a try or a scope with defers whatever its callee
ir_emit_call(R, Sig, nothrow(Callee), ArgTxt) :- !, ir_plain_call(R, Sig, Callee, ArgTxt, ' nounwind').
ir_emit_call(R, Sig, Callee, ArgTxt) :- ir_plain_call(R, Sig, Callee, ArgTxt, '').
ir_plain_call(none, Sig, Callee, ArgTxt, A) :- !, ir_ins(['call ', Sig, ' ', Callee, '(', ArgTxt, ')', A]).
ir_plain_call(R, Sig, Callee, ArgTxt, A) :- ir_ins([R, ' = call ', Sig, ' ', Callee, '(', ArgTxt, ')', A]).
%% a callee that does not throw: a function the desugaring found noexcept ('$cpp_nxfns', its emission's: a member's
%% `noexcept', a destructor's, a free function's of one declaration), and a C function a header declares noexcept, glibc's
%% `__THROW' in C++ (its name is its symbol, of no overload)
ir_nothrow_callee(N) :- atom(N), ccl_set_has('$cpp_nxfns', N), !.
ir_nothrow_callee(N) :- atom(N), ccl_lang(cpp), ( cpp_header_c_name(N), ccl_lib_nothrow(N) -> true ; cpp_c_name(N), ccl_nothrow(N) ), !.
ir_nothrow_callee(N) :- atom(N), ccl_lang(cpp), catch(cpp_alloc_sym(D, _, N), _, fail), ( D == delete ; D == 'delete[]' ), !.   % a deallocation function ([except.spec]/10: non-throwing with no noexcept-specifier)
ir_invoke_needed :- nb_current('$ir_eh', yes), nb_getval('$ir_unwinding', no),
    ( nb_getval('$ir_tries', [_|_]) -> true ; nb_getval('$ir_defers', Fs), member(F, Fs), F \== [] ), !.
ir_eh_slots(E, S) :- nb_getval('$ir_ehslots', X), ( X = slots(E, S) -> true ; ir_tmp(ptr, E), ir_tmp(i32, S), nb_setval('$ir_ehslots', slots(E, S)) ).
ir_landing_pad(Llp) :- ir_line_state(St),
    ir_block(Llp), nb_setval('$ir_personality', yes),
    nb_getval('$ir_tries', Tries), findall(C, ( member(t(_, Hs), Tries), member(h(K, _), Hs), ( ( K == any ; K == terminate ) -> C = ' catch ptr null' ; atomic_list_concat([' catch ptr @', K], C) ) ), Cs),
    ir_fresh(LP), atomic_list_concat(Cs, CsT), ir_ins([LP, ' = landingpad { ptr, i32 } cleanup', CsT]),
    ir_eh_slots(ES, SS), ir_fresh(X), ir_ins([X, ' = extractvalue { ptr, i32 } ', LP, ', 0']), ir_ins(['store ptr ', X, ', ptr ', ES]),
    ir_fresh(Y), ir_ins([Y, ' = extractvalue { ptr, i32 } ', LP, ', 1']), ir_ins(['store i32 ', Y, ', ptr ', SS]),
    nb_getval('$ir_defers', Frames), length(Frames, Len),
    nb_setval('$ir_unwinding', yes), ir_unwind_to(Tries, Frames, Len), nb_setval('$ir_unwinding', no), ir_line_state_set(St).
%% THE CALL'S STATEMENT GOES ON AT ITS OWN LINE AND COLUMN after its landing pad (1.6.14): the cleanups that the unwind edge
%% runs are statements of their own, each setting the line it stands at, and a void value refused after a call under a
%% destructor's scope was refused at the destructor's line, and under -g the statement's instructions after the call took it
ir_line_state(st(L, S, C, P)) :- nb_getval('$ir_line', L), ( nb_current('$ir_line_seen', S) -> true ; S = 0 ), ( nb_current('$ir_col', C) -> true ; C = 1 ), ( nb_current('$ir_spos', P) -> true ; P = none ).
ir_line_state_set(st(L, S, C, P)) :- nb_setval('$ir_line', L), nb_setval('$ir_line_seen', S), nb_setval('$ir_col', C), ( P == none -> true ; nb_setval('$ir_spos', P) ).
ir_unwind_to([], Frames, _) :- ir_run_frames(Frames), ir_eh_slots(ES, SS),
    ir_fresh(X), ir_ins([X, ' = load ptr, ptr ', ES]), ir_fresh(Y), ir_ins([Y, ' = load i32, ptr ', SS]),
    ir_fresh(A), ir_ins([A, ' = insertvalue { ptr, i32 } poison, ptr ', X, ', 0']), ir_fresh(B), ir_ins([B, ' = insertvalue { ptr, i32 } ', A, ', i32 ', Y, ', 1']),
    ir_end(['resume { ptr, i32 } ', B]).
ir_unwind_to([t(_, [h(terminate, Lh)])|_], _, _) :- !, ir_end(['br label %', Lh]).   % a noexcept function's boundary: terminate, running no destructor on the way (0.110)
ir_unwind_to([t(D, Hs)|Ts], Frames, Len) :- K is Len - D, ir_take(K, Frames, Fs), length(Fs, KF), length(Pre, KF), append(Pre, Rest, Frames),
    ir_run_frames(Fs), ir_eh_dispatch(Hs), ( ir_terminated(yes) -> true ; ir_unwind_to(Ts, Rest, D) ).
ir_eh_dispatch([]).
ir_eh_dispatch([h(any, Lh)|_]) :- !, ir_end(['br label %', Lh]).
ir_eh_dispatch([h(Sym, Lh)|Hs]) :- ir_eh_slots(_, SS), ir_fresh(S), ir_ins([S, ' = load i32, ptr ', SS]),
    ir_note_extern('llvm.eh.typeid.for', raw('declare i32 @llvm.eh.typeid.for(ptr)')),
    ir_fresh(T), ir_ins([T, ' = call i32 @llvm.eh.typeid.for(ptr @', Sym, ')']), ir_fresh(C), ir_ins([C, ' = icmp eq i32 ', S, ', ', T]),
    ir_label(Ln), ir_end(['br i1 ', C, ', label %', Lh, ', label %', Ln]), ir_block(Ln), ir_eh_dispatch(Hs).
%% the try: its handlers' labels made first, the body lowered with the try on the stack, then each handler --
%% __cxa_begin_catch over the exception, the parameter bound to the object (a reference, or a scalar's value; a
%% class caught by value is bound to the object itself), the body, and __cxa_end_catch as the handler scope's defer,
%% so a return, a break or an exception out of the handler ends the catch too
ir_try(L, Body, Catches) :- ir_line(L), nb_getval('$ir_defers', Fr), length(Fr, D), ir_label(La),
    findall(h(K, Lh)-Cat, ( member(Cat, Catches), ir_label(Lh), ( Cat = catch(any, _) -> K = any ; Cat = catch(terminate, _) -> K = terminate ; Cat = catch(rtti(Ch), _, _, _), ir_rtti_emit(Ch, K) ) ), HCs),
    findall(H, member(H-_, HCs), Hs),
    nb_getval('$ir_tries', T0), nb_setval('$ir_tries', [t(D, Hs)|T0]),
    ir_stmt(Body), nb_setval('$ir_tries', T0), ir_end(['br label %', La]),
    forall(member(h(_, Lh)-Cat, HCs), ir_handler(Cat, Lh, La)),
    ir_block(La).
ir_handler(Cat, Lh, La) :- ir_block(Lh), ir_eh_slots(ES, _), ir_fresh(X), ir_ins([X, ' = load ptr, ptr ', ES]),
    ir_note_extern('__cxa_begin_catch', raw('declare ptr @__cxa_begin_catch(ptr)')), ir_note_extern('__cxa_end_catch', raw('declare void @__cxa_end_catch()')),
    ir_fresh(O), ir_ins([O, ' = call ptr @__cxa_begin_catch(ptr ', X, ')']),
    ir_env_push, ir_defer_push(eh_end_catch),
    (   ( Cat = catch(any, B) ; Cat = catch(terminate, B) ) -> true
    ;   Cat = catch(_, T, N, B), ( N == anon -> true ; ir_catch_bind(N, T, O) ) ),
    ir_stmt(B), ir_run_defers(1), ir_env_pop, ir_end(['br label %', La]).
ir_catch_bind(N, T, O) :- ccl_resolve_type(T, T1),
    (   ( T1 = ref(_, _) ; T1 = rref(_, _) ; ccl_resolve_type(T1, base(_, [struct(_, _)])) ; ccl_resolve_type(T1, base(_, [union(_, _)])) )
    ->  ( T1 = base(_, _) -> RT = ref([], T1) ; RT = T1 ), ir_fresh(A), ir_alloca_typed(A, ptr([], base([], [void]))), ir_ins(['store ptr ', O, ', ptr ', A]), ir_local(N, RT, A)
    ;   cpp_nullptr_param(T) -> ir_fresh(A), ir_alloca_typed(A, T1), ir_ins(['store ptr null, ptr ', A]), ir_local(N, T1, A)   % A STD::NULLPTR_T CAUGHT holds null (0.180): __cxa_begin_catch answers the exception object's address, which is no value of it
    ;   T1 = ptr(_, _) -> ir_fresh(A), ir_alloca_typed(A, T1), ir_ins(['store ptr ', O, ', ptr ', A]), ir_local(N, T1, A)   % A POINTER CAUGHT is the pointer __cxa_begin_catch answers, adjusted to the handler's type, as clang stores it (0.179): it was loaded from where it points, `catch (int *p)' a crash
    ;   ir_type(T1, LL), ir_fresh(A), ir_alloca_typed(A, T1), ir_fresh(V), ir_ins([V, ' = load ', LL, ', ptr ', O]), ir_ins(['store ', LL, ' ', V, ', ptr ', A]), ir_local(N, T1, A) ).
%% the arguments: each as its parts (a struct in pieces is several), and the plain type of each part
ir_args_([], _, _, [], []).
ir_args_([A|As], [param(PT0, _)|Ps], R0, Parts, PLLs) :- ( PT0 = ref(_, _) ; PT0 = rref(_, _) ), !,   % C++: a reference parameter takes the argument's address -- of the base sub-object, for a derived object over a base at an offset
    ir_ref_to(A, PT0, V), atomic_list_concat(['ptr ', V], P1), ir_regs_take(R0, PT0, scalar, _, R1), ir_args_(As, Ps, R1, P2, PLLs2), Parts = [P1|P2], PLLs = [ptr|PLLs2].
%% A CLASS PRVALUE HANDED TO A PARAMETER BY INVISIBLE REFERENCE IS THE PARAMETER ([class.copy.elision]/1, the Itanium ABI's
%% `indirect' class; 0.197): its address goes out, the call that makes it constructing it there (ir_sret_call/2) and a
%% temporary the desugaring built (`$tmp') going as it lies -- a copy of its bytes held the original's addresses, and
%% `sum(std::list<int>{1, 2, 3})' over `int sum(std::list<int> l)' walked the list for ever
ir_args_([A|As], [param(PT0, _)|Ps], R0, Parts, PLLs) :- ir_param_abi(PT0, PT, Abi, R0, R1), Abi = indirect(LL, _), ir_arg_in_place(A, PT, LL, P), !,
    atomic_list_concat(['ptr ', P], P1), ir_args_(As, Ps, R1, P2, L2), Parts = [P1|P2], PLLs = [ptr|L2].
ir_args_([A|As], [param(PT0, PN0)|Ps], R0, Parts, PLLs) :- !,
    ir_param_abi(PT0, PT, Abi, R0, R1), ir_expr(A, V0, T0, L0), ir_void_check(passing, T0, PT),
    (   ( Abi == scalar ; ir_bitint_type(PT) ) -> ir_type(PT, PL), ir_arg_note(Ps, PN0), ir_int_ptr_check(passing, A, T0, PT), ir_site(passing, A, ir_convert(V0, T0, L0, PT, PL, V))   % ... and a _BitInt that crosses in pieces or in memory (1.6.57): `h48(x / 7, 7)' stored the i64 as its i48
    ;   ir_transparent_union(PT), ir_type(PT, PL), L0 \== PL -> ir_tmp(PL, Tmp), ir_ins(['store ', L0, ' ', V0, ', ptr ', Tmp]), ir_fresh(V), ir_ins([V, ' = load ', PL, ', ptr ', Tmp])   % GCC'S TRANSPARENT UNION (1.6.83): an argument of a member's type is the union of it, passed as the first member, as its bytes lie
    ;   ir_ref_value_type(T0, RV) -> ir_type(PT, PL), ir_convert(V0, RV, L0, PT, PL, V)   % A REFERENCE HANDED TO A BY-VALUE AGGREGATE PARAMETER IS READ THROUGH (0.112): its value is the address, and `std::invoke' of a generic lambda forwards `_Args &&' to an `auto' parameter -- stored as the struct, LLVM refused `store %struct.monostate ptr'
    ;   ir_type(PT, PL), ir_record_mismatch(L0, PL) -> ir_site(passing, A, ir_no_conversion(T0, PT))   % a value of another type handed to a record parameter (0.286): it was stored as the parameter's type, and LLVM refused the text
    ;   V = V0 ),
    ir_arg_parts(Abi, PT, V, P1, L1), ir_args_(As, Ps, R1, P2, L2), append(P1, P2, Parts), append(L1, L2, PLLs).
%% THE VARIADIC TAIL: the default promotions, each argument's parts after the fixed ones. They are no parameter of the callee,
%% so they add no type to the call's function type (0.247): that type is the callee's, its fixed parameters then `...', as
%% clang has it, and the backend passes what follows them as variadic -- on Apple's arm64 on the stack, where they had gone in
%% registers, listed as fixed parameters, and printf read what the registers held
ir_args_([A|As], [], R0, Parts, []) :-
    ir_expr(A, V0, T0), ir_void_vararg(A, T0), ir_promote_arg(V0, T0, V, T), ir_abi(T, Abi0), ir_regs_take(R0, T, Abi0, Abi, R1),
    ir_arg_parts(Abi, T, V, P1, _), ir_args_(As, [], R1, P2, _), append(P1, P2, Parts).
%% a parameter of GCC's transparent union (1.6.83): the union's own `transparent' marker, or its typedef's qualifier
ir_transparent_union(T) :- catch(ccl_resolve_type(T, R), _, fail), R = base(Q, [union(_, Ms)]), ( memberchk(transparent_union, Q) ; is_list(Ms), memberchk(transparent, Ms) ), !.
ir_arg_parts(scalar, T, V, [Part], [AL]) :- ir_type(T, LL), ir_scalar_abi_ll(T, AL), ir_to_abi(LL, AL, V, VA), ir_ext(T, AL, E), ir_ext_param(E, AL, ALA), atomic_list_concat([ALA, ' ', VA], Part).
ir_arg_parts(direct(Pcs), T, V, Parts, LLs) :- ir_type(T, LL), ir_cover_ll(T, LL, Pcs, TL), ir_tmp(TL, Tmp), ir_ins(['store ', LL, ' ', V, ', ptr ', Tmp]), ir_piece_loads(Pcs, Tmp, Parts, LLs).
ir_arg_parts(memory(LL, A), T, V, [Part], [ptr]) :- ( ir_type(T, VL) -> true ; VL = LL ), ir_tmp(LL, Tmp), ir_ins(['store ', VL, ' ', V, ', ptr ', Tmp]),   % the value's own type: a _BitInt past 128 bits is `byval' of its storage's bytes (1.6.57)
    atomic_list_concat(['ptr byval(', LL, ') align ', A, ' ', Tmp], Part).
ir_arg_parts(indirect(LL, _), _, V, [Part], [ptr]) :- ir_tmp(LL, Tmp), ir_ins(['store ', LL, ' ', V, ', ptr ', Tmp]), atomic_list_concat(['ptr ', Tmp], Part).
ir_arg_in_place(A, PT, LL, P) :- ir_sret_call(A, PT), !, ir_tmp(LL, P), nb_setval('$ir_sret_into', P), ir_expr(A, _, _, _), nb_setval('$ir_sret_into', none).
ir_arg_in_place(stmt_expr(block(Is)), PT, _, P) :- last(Is, expr(_, id(N))), atom(N), ( sub_atom(N, 0, _, _, '$tmp') ; sub_atom(N, 0, _, _, '$copy') ), catch(ccl_type_of(stmt_expr(block(Is)), T), _, fail), ir_same_object(T, PT), !,
    ir_ref_of(stmt_expr(block(Is)), P).
ir_arg_in_place(cond(C, A, B), _, _, P) :- ir_stmt_temp_arm(A), ir_stmt_temp_arm(B), !,   % A CONDITIONAL OF TWO TEMPORARIES OF THE STATEMENT (0.207): the address of the one its arm built, the caller's to destroy (cpp_byval_arg/3)
    ir_label(LT), ir_label(LF), ir_label(LE), ir_cond(C, CC), ir_end(['br i1 ', CC, ', label %', LT, ', label %', LF]),
    ir_block(LT), ir_ref_of(A, VA), ir_arm_join(VA, ['br label %', LE], InA),
    ir_block(LF), ir_ref_of(B, VB), ir_arm_join(VB, ['br label %', LE], InB),
    ir_block(LE), ir_phi(ptr, [InA, InB], P).
ir_arg_in_place(cond(C, A, B), PT, LL, P) :- ir_init_in_place(PT, A), ir_init_in_place(PT, B), !, ir_tmp(LL, P), ir_init(P, PT, cond(C, A, B)).   % a conditional of two, arm by arm (0.201)
%% an arm that names a temporary its statement declares and destroys (0.207): a `$tmp' or `$copy' block with no declaration of it
ir_stmt_temp_arm(stmt_expr(block(Is))) :- last(Is, expr(_, id(N))), atom(N), ( sub_atom(N, 0, _, _, '$tmp') ; sub_atom(N, 0, _, _, '$copy') ),
    \+ ( member(declaration(_, _, _, Vs), Is), memberchk(var(N, _, _), Vs) ), !.
%% a type that is a reference, resolved: what a by-value aggregate parameter reads through
ir_ref_value_type(T0, R0) :- ccl_resolve_type(T0, R0), ( R0 = ref(_, _) ; R0 = rref(_, _) ), !.
ir_piece_loads([], _, [], []).
ir_piece_loads([piece(P, Off)|Ps], Tmp, [Part|Parts], [P|LLs]) :- ir_load_at(P, Tmp, Off, V), atomic_list_concat([P, ' ', V], Part), ir_piece_loads(Ps, Tmp, Parts, LLs).
ir_promote_arg(V0, T0, V, T) :-
    ( ccl_resolve_type(T0, arr(_, E)) -> V = V0, T = ptr([], E)                         % an array member or element passed on: its address (0.108; the value was, the type was not)
    ; ccl_resolve_type(T0, base(_, S)), memberchk(float, S) -> T = base([], [double]), ir_convert(V0, T0, T, V)
    ; ir_is_int(T0), ccl_int_rank(T0, R, _), R < 3 -> ir_int(T), ir_convert(V0, T0, T, V)
    ; V = V0, T = T0 ).

%% ---- lvalues: an address and the C type there --------------------------------------------
%% ir_lval(+E, -Slot, -T, -LL): the slot, the C type there (resolved) and its LLVM type
ir_lval(E, Slot, T) :- ir_lval(E, Slot, T, _).
ir_lval(E, Slot, T, LL) :- nb_current('$ir_xcols', on), !, ir_xenter(E, S), ( ir_lval_(E, Slot, T, LL) -> ir_xleave(S) ; ir_xleave(S), fail ).   % -g: as ir_expr/4 (0.242)
ir_lval(E, Slot, T, LL) :- ir_lval_(E, Slot, T, LL).
ir_lval_(id(N), Addr, T, LL) :- !, ( ir_lookup(N, loc(Addr0, T00)) -> true ; ir_undeclared(N) ), ir_deprecated_use(N, Addr0, T00), ir_ref_slot(Addr0, T00, Addr, T0), ccl_resolve_type(T0, T), ir_type(T, LL).
ir_lval_(scoped(_, N), Addr, T, LL) :- !, ir_lval(id(N), Addr, T, LL).
ir_lval_(global_fn(N), Addr, T0, ptr) :- !, ccl_gdeclared(N, T0), ir_gname(N, T0, S), atom_concat('@', S, Addr), ir_note_extern(S, T0).   % ... and its address (1.6.34)
ir_lval_(call(F, Args), Addr, T, LL) :- !,                                 % C++: a call's reference result is a place
    ir_call(F, Args, V, RT),
    (   ( RT = ref(_, T0) ; RT = rref(_, T0) ) -> ccl_resolve_type(T0, T), ir_type(T, LL), Addr = V
    ;   ccl_resolve_type(RT, T), ir_type(T, LL), ir_fresh(Addr), ir_alloca_typed(Addr, T), ir_ins(['store ', LL, ' ', V, ', ptr ', Addr]) ).   % a PRVALUE used as a place, `end()[-1]' or `f().x': the temporary C++ materializes for it
%% ... and `*' of a function designator is the function again ([expr.unary.op]/1, C17 6.5.3.2/4 over the designator converted
%% to its pointer): `(**p)(4)' was refused `indirection requires pointer operand ('int (int)' invalid)' (1.6.57)
ir_lval_(deref(E), Addr, T, LL) :- !, ir_ptr_operand(E, Addr, PT0), ( catch(ccl_resolve_type(PT0, fn(_, _, _)), _, fail) -> PT = ptr([], PT0) ; PT = PT0 ), ir_pointer_operand(indirection, PT), ir_elem(PT, T), ir_type(T, LL).
%% A CONDITIONAL OVER TWO LVALUES IS AN LVALUE ([expr.cond]/4), so its ADDRESS is the phi of the arms' -- where
%% the value form phis the values. `std::min' is `return __b < __a ? __b : __a;' in a `const _Tp &'-returning
%% function, and with no clause here the conditional was a prvalue: `ir_ref_of' materialized a temporary, stored
%% the STRUCT into it and returned its address, so `std::min(a, b).c_str()' read a dead temporary's bytes.
ir_lval_(cond(C, A, B), Addr, T, LL) :- ir_cond_arm(A), ir_cond_arm(B), !,
    ir_label(LT), ir_label(LF), ir_label(LE), ir_cond(C, CC), ir_end(['br i1 ', CC, ', label %', LT, ', label %', LF]),
    ir_block(LT), ir_lval(A, SA, T, LL), ir_slot_addr(SA, VA), ir_arm_join(VA, ['br label %', LE], InA),
    ir_block(LF), ir_lval(B, SB, _, _), ir_slot_addr(SB, VB), ir_arm_join(VB, ['br label %', LE], InB),
    ir_block(LE), ir_phi(ptr, [InA, InB], Addr).
%% A VECTOR'S LANE IS A PLACE (0.162): its address, the lane's element in the vector's slot (a prvalue vector stored in a temporary first);
%% a bool vector's lane is a bit, read and written through the vector (`vlane', ir_load_slot/4 and ir_store_slot/4)
ir_lval_(index(A, I), Slot, T, LL) :- ir_vec_indexed(A, VT), !, ccl_vector_parts(VT, _, _, E), ccl_resolve_type(E, T), ir_type(T, LL), ir_type(VT, VL),
    (   ir_lvalue_form(A) -> ir_lval(A, S0, _, _), ir_slot_addr(S0, Base)
    ;   ir_expr(A, AV, _, AL), ir_fresh(Base), ir_alloca_typed(Base, VT), ir_ins(['store ', AL, ' ', AV, ', ptr ', Base]) ),
    ir_expr(I, IV, IT, IL), ir_convert(IV, IT, IL, base([], [long]), i64, I1),
    ( ir_bool_vec(VT) -> Slot = vlane(Base, VL, I1) ; ir_vec_lane_ll(VT, EL), ir_fresh(Slot), ir_ins([Slot, ' = getelementptr inbounds ', EL, ', ptr ', Base, ', i64 ', I1]) ).
ir_lval_(index(A, I), Addr, T, LL) :- !, ir_index_warn(A, I),
    ir_ptr_operand(A, P0, PT0), ir_expr(I, IV0, IT0, IL0), ir_subscript(P0, PT0, IV0, IT0, IL0, P, PT, IV, IT, IL),
    ir_elem(PT, T), ir_index_operand(IT, IL), ir_convert(IV, IT, IL, base([], [long]), i64, I1),
    (   ir_vla_bytes(T, Bytes)                                                                     % a row of a VLA of a VLA: i * (the row's bytes) into the flat allocation
    ->  ir_fresh(Off), ir_ins([Off, ' = mul i64 ', I1, ', ', Bytes]), ir_fresh(Addr), ir_ins([Addr, ' = getelementptr inbounds i8, ptr ', P, ', i64 ', Off]), LL = ptr
    ;   ir_type(T, LL), ir_fresh(Addr), ir_ins([Addr, ' = getelementptr inbounds ', LL, ', ptr ', P, ', i64 ', I1]) ).
%% `__real__ z' AND `__imag__ z' ARE PLACES (GNU's, as clang has them; 0.101): the component's own address inside the
%% complex's slot, so `__real__ z = 5.0' and `__imag__ z += 1.0' write one component
ir_lval_(real_part(E), Slot, T, LL) :- !, ir_complex_slot(E, 0, Slot, T, LL).
ir_lval_(imag_part(E), Slot, T, LL) :- !, ir_complex_slot(E, 1, Slot, T, LL).
ir_lval_(member(E, N), Slot, T, LL) :- !,   % a member of a C value is taken from the value's temporary (1.6.13, ccl_c_no_lvalue/1): `(g(), s).m' was refused by name
    ( \+ ccl_c_no_lvalue(E), ir_lval(E, Base0, ST, _) -> ir_slot_addr(Base0, Base) ; ir_expr(E, SV, ST, SLL), ir_fresh(Base), ir_alloca_typed(Base, ST), ir_ins(['store ', SLL, ' ', SV, ', ptr ', Base]) ),
    ir_dep_member_use(ST, N), ir_member_slot(Base, ST, N, Slot0, T0), ir_ref_member(Slot0, T0, Slot, T), ir_type(T, LL).   % a deprecated member (1.6.125)
ir_lval_(arrow(E, N), Slot, T, LL) :- !, ir_ptr_operand(E, P, PT), ir_arrow_operand(PT), ir_elem(PT, ST), ir_dep_member_use(ST, N), ir_member_slot(P, ST, N, Slot0, T0), ir_ref_member(Slot0, T0, Slot, T), ir_type(T, LL).
ir_lval_(ccast(_, T, E), S, T1, LL) :- !, ir_lval(cast(T, E), S, T1, LL).
ir_lval_(cast(T, E), P, RT, LL) :- ( T = ref(_, RT0) ; T = rref(_, RT0) ), !, ir_ref_to(E, T, P), ccl_resolve_type(RT0, RT), ir_type(RT, LL).   % the bind as a place
%% A STATEMENT EXPRESSION IS A PLACE when the expression it ends with is one -- which is what every temporary this
%% compiler builds is (`({ C $tmp; ctor(&$tmp); $tmp; })'), so a reference to it binds to the OBJECT. Materialized
%% as a prvalue instead, the temporary was copied and a class holding an owner had two holders, one of them freed.
ir_lval_(stmt_expr(block(Is)), Slot, T, LL) :- !,
    ir_env_push, append(Init, [expr(_, E)], Is), ir_stmts(Init), ir_lval(E, Slot, T, LL), ir_run_defers(1), ir_env_pop.
%% RTTI (0.108): a type_info object is a place, the global of its name; a polymorphic object's is read off its table's
%% prefix, the word before the slots
ir_lval_(rtti(Ch), Addr, T, LL) :- !, ir_rtti_emit(Ch, Sym), atom_concat('@', Sym, Addr), ccl_resolve_type(base([const], [typedef(type_info)]), T), ir_type(T, LL).
ir_lval_(rtti_dyn(X), Addr, T, LL) :- !, ir_lval(X, Slot, _, _), ir_slot_addr(Slot, P),
    (   X = deref(_)   % `typeid(*p)' of a null p THROWS std::bad_typeid ([expr.typeid]/3; 0.193), libc++abi's __cxa_bad_typeid, as clang++ has it (the table was read through null)
    ->  ir_fresh(NN), ir_ins([NN, ' = icmp eq ptr ', P, ', null']), ir_label(LB), ir_label(LK), ir_end(['br i1 ', NN, ', label %', LB, ', label %', LK]),
        ir_block(LB), ir_note_extern('__cxa_bad_typeid', raw('declare void @__cxa_bad_typeid()')), ir_emit_call(none, void, '@__cxa_bad_typeid', ''), ir_end(['unreachable']), ir_block(LK)
    ;   true ),
    ir_fresh(VP), ir_ins([VP, ' = load ptr, ptr ', P]),
    ir_fresh(G), ir_ins([G, ' = getelementptr inbounds ptr, ptr ', VP, ', i64 -1']), ir_fresh(Addr), ir_ins([Addr, ' = load ptr, ptr ', G]),
    ccl_resolve_type(base([const], [typedef(type_info)]), T), ir_type(T, LL).
ir_lval_(compound_lit(T, I), _, _, _) :- \+ ccl_lang(cpp), ir_dep_any, ir_dep_type_use(T), ir_dep_init(T, I, none), fail.   % ... and as a place (1.6.125)
ir_lval_(compound_lit(T, Init0), Addr, T, LL) :- !, ir_fresh(Addr), ir_alloca_typed(Addr, T), ir_io_check('$complit', T, Init0, Init), ir_init(Addr, T, Init), ir_type(T, LL).
%% C++: A COMMA, AN ASSIGNMENT AND A PREFIX ++ OR -- ARE PLACES (1.6.13). The comma's is its right operand's, after its
%% left operand is made and thrown away ([expr.comma]/1); the assignment's is its left operand's, the store made, the
%% right operand first (ir_assign/7, [expr.ass]/1); the step's is its operand's, the step made ([expr.pre.incr]/1).
%% Each place is taken once: `(a = 1) = 2' and `++(++a)' store twice into one place, and `int &r = (v[i++] = 5);'
%% steps i once. Until 1.6.13 each was refused here by name, and a reference bound to one took a temporary of its
%% value (ir_ref_of/2's last clause), so `int &r = (g(), b); r = 9;' left b as it was. C has none of them: `(a, b) = 5'
%% and `&(a = 1)' stay refused there
ir_lval_(comma(A, B), Slot, T, LL) :- ccl_lang(cpp), !, ir_comma_warn(A), ir_expr(A, _, _, _), ir_lval(B, Slot, T, LL).   % its left operand's words, as the value's (1.6.119)
ir_lval_(assign(Op, L, R), Slot, T, LL) :- ccl_lang(cpp), !, ir_assign_place(Op, L, R, Slot, T, LL).
ir_lval_(preinc(E), Slot, T, LL) :- ccl_lang(cpp), !, ir_step(E, add, pre, Slot, _, T, LL).
ir_lval_(predec(E), Slot, T, LL) :- ccl_lang(cpp), !, ir_step(E, sub, pre, Slot, _, T, LL).
ir_lval_(E, _, _, _) :- ir_fail(lvalue(E)).
%% C'S CONSTANT INDEX OUTSIDE ITS ARRAY (1.6.105; C17 6.5.6/8, undefined behaviour that clang warns of): an array's element by a
%% constant past its bound is `array index 5 is past the end of the array (that has type 'int[2]') [-Warray-bounds]', and below
%% zero `array index -1 is before the beginning of the array'; the address of the element one past the end is none, and so is
%% an index of a struct's last member, which clang takes for a flexible array, and of a pointer. Clang's note of the array's
%% declaration is not said. Each built with no word
ir_index_warn(A, I) :- catch(ir_index_warn_kind(A, I, W0), _, fail), !, ir_index_note(A, I, W0, W), ir_warn(W).
ir_index_warn(_, _).
ir_index_warn_kind(A0, I0, W) :- ( catch(ccl_type_of(A0, T0), _, fail), catch(ccl_resolve_type(T0, arr(_, _)), _, fail) -> A = A0, I = I0, AT = T0 ; catch(ccl_type_of(I0, T0), _, fail), catch(ccl_resolve_type(T0, arr(_, _)), _, fail) -> A = I0, I = A0, AT = T0 ),
    ccl_resolve_type(AT, arr(NE, _)), ir_arr_count(NE, K), K > 0, \+ ir_trailing_member(A), ccl_const_eval(I, N), integer(N),
    (   N < 0 -> W = index_before(N)
    ;   N >= K, \+ ( N =:= K, nb_current('$ir_in_addr', E), E == index(A0, I0) ) -> ir_array_shown(AT, AT1), ir_type_aka(AT1, S), W = index_past(N, S) ).
%% ... and clang's note `array 'a' declared here' at the line where the declaration of the array's name begins, a local's
%% ('$ir_ldecl') or a global's ('$ir_gdecl'), a row's of it too (`m[1][5]'); a member's array has none here
ir_index_note(A, I, W0, W) :- ( ( ir_index_base(A, Nm) ; ir_index_base(I, Nm) ), ir_decl_line(Nm, DL) -> Nt = note(Nm, DL) ; Nt = none ),
    ( W0 = index_before(N) -> W = index_before(N, Nt) ; W0 = index_past(N, S), W = index_past(N, S, Nt) ).
ir_index_base(id(Nm), Nm) :- !, atom(Nm), catch(ccl_type_of(id(Nm), T), _, fail), catch(ccl_resolve_type(T, arr(_, _)), _, fail).
ir_index_base(index(X, _), Nm) :- ir_index_base(X, Nm), !.
ir_index_base(member(X, F), member(Tag, F)) :- atom(F), catch(( ccl_type_of(X, T), ccl_resolve_type(T, base(_, [S])) ), _, fail), ir_record_tag(S, Tag).   % a member's array, by its record's tag: the driver finds its line (1.6.106)
ir_index_base(arrow(X, F), member(Tag, F)) :- atom(F), catch(( ccl_type_of(X, T), ccl_resolve_type(T, ptr(_, P)), ccl_resolve_type(P, base(_, [S])) ), _, fail), ir_record_tag(S, Tag).
ir_record_tag(S, Tag) :- ( S = struct(Tag, _) ; S = union(Tag, _) ; S = class(_, Tag, _, _) ), atom(Tag), \+ sub_atom(Tag, 0, _, _, '$'), !.
ir_decl_line(member(Tag, F), member(Tag, F)) :- !.
ir_decl_line(Nm, DL) :- ( nb_current('$ir_ldecl', Ls), memberchk(Nm-DL, Ls) -> true ; nb_current('$ir_gdecl', Gs), memberchk(Nm-DL, Gs) ), !.
ir_decl_lines_note(Key, Vs, L) :- integer(L), L > 0, !,   % C++'s too (1.6.106)
    ( nb_current(Key, Ds0) -> true ; Ds0 = [] ), findall(N-L, ( member(V, Vs), compound(V), arg(1, V, N), atom(N) ), New), append(New, Ds0, Ds), nb_setval(Key, Ds),
    ir_fmt_strs_note(Key, Vs, L), ir_cobj_global(Key, Vs).
ir_decl_lines_note(_, _, _).
%% the array's type as clang names it: a typedef of the whole array is its definition, `row' `int[4]', an element's kept
ir_array_shown(base(Q, [typedef(N)]), T1) :- catch(ir_aka_typedef(N, T0), _, fail), !, ir_qualify(T0, Q, T2), ir_array_shown(T2, T1).
ir_array_shown(T, T).
ir_trailing_member(M) :- ( M = member(X, F) ; M = arrow(X0, F), catch(ccl_type_of(X0, PT), _, fail), catch(ccl_resolve_type(PT, ptr(_, X1)), _, fail), X = '$type'(X1) ), !,
    ( X = '$type'(ST) -> true ; catch(ccl_type_of(X, ST), _, fail) ), catch(ccl_members_of(ST, Ms), _, fail), last(Ms, member(_, F, _)).
%% C'S STATEMENT WHOSE VALUE IS THROWN AWAY WITH NO EFFECT (1.6.105; clang's -Wunused-comparison and -Wunused-value): a comparison
%% at the statement's top is `equality comparison result unused [-Wunused-comparison]' (`inequality' for `!=', `relational' for
%% `<' and its kin), its operands' effects aside, as clang has it; a value whose every part has no effect -- a name, a literal,
%% an operator over such, a load through a pointer that is not volatile, a member, a conditional, a cast to no void type --
%% `expression result unused [-Wunused-value]'; a comma's value is its right operand's, and its left operand is warned of where
%% the comma stands, at the top or not (ir_comma_warn/1): of no effect `left operand of comma operator has no effect', a
%% comparison its words. A for's init too, each said after its operands' own words, as clang says them. A parenthesized comparison, which the read keeps no group of, takes the comparison's words where clang says
%% the value's. Each built with no word
ir_unused_warn(E) :- catch(ir_unused_kind(E, W), _, fail), !, ir_unused_tok(E, Tok), ir_paren_pair_at(Tok, W, unused_value).
ir_unused_warn(_).
ir_unused_kind(bin(Op, A, _), unused_cmp(K, Nt)) :- ir_cmp_word(Op, K), !, ir_cmp_note(K, A, Nt).
ir_unused_kind(call(F, _), fattr_unused(A)) :- catch(ir_call_fattr(F, A), _, fail), !.   % a call of a const or pure function (1.6.113, below)
ir_unused_kind(cond(_, call(FA, _), call(FB, _)), fattr_unused(A)) :- catch(ir_call_fattr(FA, _), _, fail), catch(ir_call_fattr(FB, A), _, fail), !.   % a conditional of two such calls: the last arm's words (1.6.124, clang's isUnusedResultAWarning)
ir_unused_kind(E, W) :- ir_unused_res(E, WE), !, ( WE = cast(ptr([], base([], [void])), _) -> W = unused_voidptr ; WE = se(L2, _) -> W = se(L2, unused_value) ; W = unused_value ).   % `(void *)p;' clang's own words, a comparison under a comma the value's (1.6.112)
%% A CALL OF A FUNCTION OF GCC'S CONST OR PURE ATTRIBUTE THROWN AWAY (1.6.113; clang's Expr::isUnusedResultAWarning of a CallExpr):
%% `fc(x);' over `__attribute__((const)) int fc(int);' is `ignoring return value of function declared with const attribute
%% [-Wunused-value]', `pure' its own, glibc's strlen and abs by their declarations, and clang's builtins that its table marks const
%% -- __builtin_expect, the absolute values, the bit counts and swaps, the floating classes and roundings, inf and huge_val --
%% or pure, nan's, as clang 23 says them (ir_builtin_fattr/2). A call has its effects, and each said nothing
ir_call_fattr(id(N), A) :- atom(N), ( ir_builtin_fattr(N, A0) -> A = A0 ; ccl_declared(N, T), ( ir_fattr_result(N, T, A0) -> A = A0 ; ir_fattr_of(N, T, fattr(const)) -> A = const ; ir_fattr_of(N, T, fattr(pure)), A = pure ) ), !.   % each over every declaration of the name (1.6.125, ir_fattr_of/3)
%% ... C'S `warn_unused_result' AND `[[nodiscard]]' FIRST (1.6.124; clang's DiagnoseNoDiscard, before the const and pure words):
%% `ignoring return value of function declared with 'warn_unused_result' attribute [-Wunused-result]', `... 'nodiscard'
%% attribute', and with the attribute's words `... 'nodiscard' attribute: keep it'; a function of no value says none
ir_fattr_result(N, T, A) :- ( ir_fattr_of(N, T, fattr(wur)) -> A = wur ; ir_fattr_of(N, T, fattr(wur(S))) -> A = wur(S) ; ir_fattr_of(N, T, fattr(nodiscard(M))), A = nodiscard(M) ), \+ ir_fn_void(T).   % `[[gnu::warn_unused_result]]' with its scope as written (1.6.125)
ir_fn_void(fn(R, _, _)) :- catch(ccl_resolve_type(R, base(_, Ss)), _, fail), is_list(Ss), memberchk(void, Ss).
ir_builtin_fattr(N, pure) :- memberchk(N, ['__builtin_nan', '__builtin_nanf', '__builtin_nanl', '__builtin_nans', '__builtin_nansf', '__builtin_nansl']), !.
ir_builtin_fattr(N, const) :- atom(N), atom_concat('__builtin_', B, N), ir_const_builtin(B), !.
ir_const_builtin(B) :- memberchk(B, [abs, labs, llabs, popcount, popcountl, popcountll, popcountg, parity, parityl, parityll, ffs, ffsl, ffsll, clz, clzl, clzll, clzg,
    ctz, ctzl, ctzll, ctzg, clrsb, clrsbl, clrsbll, classify_type, constant_p, unpredictable, bswap16, bswap32, bswap64, bswapg, bitreverse8, bitreverse16,
    bitreverse32, bitreverse64, rotateleft8, rotateleft16, rotateleft32, rotateleft64, rotateright8, rotateright16, rotateright32, rotateright64, expect,
    expect_with_probability, fabs, fabsf, fabsl, fabsf128, isnan, isinf, isfinite, isnormal, signbit, iszero, issubnormal, issignaling, isinf_sign,
    ceil, ceilf, ceill, floor, floorf, floorl, trunc, truncf, truncl, round, roundf, roundl, rint, rintf, rintl, nearbyint, nearbyintf, nearbyintl,
    canonicalize, canonicalizef, canonicalizel, copysign, copysignf, copysignl, fmax, fmaxf, fmaxl, fmin, fminf, fminl, isgreater, isgreaterequal, isless,
    islessequal, islessgreater, isunordered, inf, inff, infl, huge_val, huge_valf, huge_vall, assume_aligned, is_aligned, align_up, align_down,
    fpclassify, isfpclass]), !.
ir_const_builtin(B) :- atom_concat(elementwise_, _, B), !.
%% ... at the statement's line, after its operands: a statement expression's own statements moved it
ir_unused_warn_at(L, E) :- ( nb_current('$ir_line', L1) -> true ; L1 = 0 ), nb_setval('$ir_line', L), ir_unused_warn(E), nb_setval('$ir_line', L1).
%% A COMMA'S LEFT OPERAND WHEREVER THE COMMA STANDS (1.6.105; clang's DiagnoseCommaOperator): `y = (x, 3);', `f((x, 5));' and a
%% macro's `(a, b)' are `left operand of comma operator has no effect [-Wunused-value]', a comparison `equality comparison result
%% unused [-Wunused-comparison]' and its kin; a cast to void, a call, an assignment and a step have their effects. Only a
%% statement's comma said it
ir_comma_warn(A) :- catch(ir_comma_kind(A, W), _, fail), !, ir_unused_tok(A, Tok), ir_paren_pair_at(Tok, W, comma_left).
ir_comma_warn(_).
ir_comma_kind(bin(Op, A, _), unused_cmp(K, Nt)) :- ir_cmp_word(Op, K), !, ir_cmp_note(K, A, Nt).
ir_comma_kind(call(F, _), fattr_unused(A)) :- catch(ir_call_fattr(F, A), _, fail), !.   % a const or pure function's call (1.6.116, as a statement's: ir_unused_kind/2)
ir_comma_kind(A, W) :- ir_unused_res(A, WE), ( WE = se(L2, _) -> W = se(L2, comma_left) ; W = comma_left ).
%% ... and clang's note where the left operand is an lvalue, a const one too: `use '=' to turn this equality comparison into an
%% assignment', `use '|=' to turn this inequality comparison into an or-assignment' (the driver's dr_warn_note/3)
ir_cmp_note(K, A, note) :- K \== relational, catch(ir_cmp_assignable(A), _, fail), !.
ir_cmp_note(_, _, none).
%% ... a comparison's words, and the value's beside them for a comparison in parentheses, which the read keeps no group of: the
%% driver says one, by the file's tokens (dr_paren_cmp/3; 1.6.112)
ir_paren_pair(unused_cmp(K, Nt), Alt) :- !, ir_warn(pc(unused_cmp(K, Nt), cmp(Alt))), ir_warn(pc(Alt, paren)).
ir_paren_pair(W, _) :- ir_warn(W).
%% ... AND NONE OF AN EXPRESSION THAT A MACRO'S BODY WRITES (1.6.115; clang's DiagnoseUnusedExprResult suppresses its words where
%% the expression's location is a macro body's expansion, SourceManager::isMacroBodyExpansion): `CMPB;' over `#define CMPB (x == 2)',
%% `VAL;' over `#define VAL x + 1' and `int y = C2;' over `#define C2 (x, 3)' say nothing, and `PAIR(x, 4)' over `#define PAIR(a, b)
%% (a, b)' says the comma's left operand, an argument. Each word names the token where clang's expression stands -- an operator, a
%% name, a callee, a literal -- `mb(Tok, W)', and the driver says it only where the file's line holds that token or no macro's name
%% (dr_macro_body_word/3). Each was said
ir_paren_pair_at(Tok, unused_cmp(K, Nt), Alt) :- !, ir_warn(mb(Tok, pc(unused_cmp(K, Nt), cmp(Alt)))), ir_warn(mb(Tok, pc(Alt, paren))).
ir_paren_pair_at(Tok, W, _) :- ir_warn(mb(Tok, W)).
ir_unused_tok(bin(Op, _, _), p(Op)) :- !.
ir_unused_tok(comma(_, _), comma) :- !.   % clang asks the comma's own place, IgnoreParenImpCasts
ir_unused_tok(cond(_, _, _), p('?')) :- !.
ir_unused_tok(neg(_), u('-')) :- !.
ir_unused_tok(pos(_), u('+')) :- !.
ir_unused_tok(not(_), u('!')) :- !.
ir_unused_tok(bitnot(_), u('~')) :- !.
ir_unused_tok(addr(_), u('&')) :- !.
ir_unused_tok(deref(_), u('*')) :- !.
ir_unused_tok(index(_, _), p('[')) :- !.
ir_unused_tok(member(_, M), id(M)) :- atom(M), !.
ir_unused_tok(arrow(_, M), id(M)) :- atom(M), !.
ir_unused_tok(id(N), id(N)) :- atom(N), !.
ir_unused_tok(call(id(F), _), id(F)) :- atom(F), !.
ir_unused_tok(sizeof(_), id(sizeof)) :- !.
ir_unused_tok(sizeof_type(_), id(sizeof)) :- !.
ir_unused_tok(E, Tok) :- compound(E), functor(E, F, 1), memberchk(F, [int, uint, long, ulong, llong, ullong, float, chr, str]), !,
    ( arg(1, E, V), number(V) -> Tok = lit(V) ; Tok = lit ).   % a number's token by its value (1.6.119): `F(6, 7), PACK(1, 2)' named F for PACK's 1
ir_unused_tok(_, none).
ir_cmp_assignable(id(N)) :- !, atom(N), ir_lookup(N, loc(_, T)), \+ catch(ccl_resolve_type(T, fn(_, _, _)), _, fail).
ir_cmp_assignable(member(X, _)) :- !, ir_cmp_assignable(X).
ir_cmp_assignable(E) :- ( E = index(_, _) ; E = deref(_) ; E = arrow(_, _) ), !.
ir_cmp_assignable(E) :- ccl_lang(cpp), ( E = assign(_, _, _) ; E = preinc(_) ; E = predec(_) ), !.   % C++'s lvalues: an assignment and a prefix step (1.6.112)
ir_cmp_word('==', equality).
ir_cmp_word('!=', inequality).
ir_cmp_word(Op, relational) :- memberchk(Op, ['<', '>', '<=', '>=']).
%% A VALUE THROWN AWAY, BY CLANG'S RULE (1.6.112; Expr::isUnusedResultAWarning, which names the part that it warns of): an
%% operator's value is thrown away whatever effects its operands have -- `g() + 1;', `-g();', `*p++;', `a[g()];', `(char)g();'
%% are `expression result unused' --; `&&' and `||' only where both operands' values are, `x && (g(), 1);' but not `g() && x;';
%% a conditional's where both arms' are; a comma's its right operand's, but a literal zero there none, `(g(), 0)'; a name,
%% a function's too, a literal, a compound literal and sizeof; a place of a volatile type none, which C reads; a call, an
%% assignment, a step and a cast to void none. Each was said only where no part had an effect, a function's name none
ir_unused_res(comma(_, B), W) :- !, B \= int(0), ir_unused_res(B, W).
%% ... AND A STATEMENT EXPRESSION'S, ITS LAST EXPRESSION'S (1.6.113; clang's Expr::isUnusedResultAWarning of a StmtExpr, and
%% DiagnoseUnusedExprResult, which says none of one that a macro made): `({ g(); x; });' is `expression result unused' at x's
%% line, a nested one's innermost; the driver says it where the file writes `({' at the statement's line (dr_ir_warnings_/3), so
%% that a macro's, `#define M ({ g(); 5; })' and `M;', says none. It said none
ir_unused_res(stmt_expr(block(Is)), se(L2, W)) :- last(Is, expr(L1, X)), !,
    (   X = stmt_expr(_) -> ir_unused_res(X, se(L2, W))
    ;   X = id(N), member(declaration(_, _, _, Vs), Is), member(var(N, T, _), Vs) -> L2 = L1, \+ ir_volatile_type(T), W = X   % a name that the block declares, out of scope where the value is asked: `({ int z = 3; z; });'
    ;   L2 = L1, ir_unused_res(X, W) ).
ir_unused_res(bin(Op, A, B), bin(Op, A, B)) :- memberchk(Op, ['&&', '||']), !, ir_unused_res(A, _), ir_unused_res(B, _).
ir_unused_res(bin(Op, A, B), bin(Op, A, B)) :- !.
ir_unused_res(cond(_, A, B), W) :- !, ir_unused_res(A, _), ir_unused_res(B, W).
ir_unused_res(cast(T, X), cast(T, X)) :- !, \+ catch(ccl_resolve_type(T, base(_, [void])), _, fail).
ir_unused_res(E, E) :- ( E = neg(_) ; E = pos(_) ; E = not(_) ; E = bitnot(_) ; E = addr(_) ), !.
ir_unused_res(E, E) :- ( E = deref(_) ; E = member(_, _) ; E = arrow(_, _) ; E = index(_, _) ; E = id(_) ), !, catch(ccl_type_of(E, T), _, fail), T \== unknown, \+ ir_volatile_type(T).
ir_unused_res(E, E) :- ( E = int(_) ; E = uint(_) ; E = long(_) ; E = ulong(_) ; E = llong(_) ; E = ullong(_) ; E = float(_) ; E = chr(_) ; E = str(_) ; E = sizeof(_) ; E = sizeof_type(_) ; E = compound_lit(_, _) ), !.
ir_volatile_type(T) :- catch(ccl_resolve_type(T, R), _, fail), ( R = base(Q, _) ; R = ptr(Q, _) ), is_list(Q), memberchk(volatile, Q), !.
%% an assignment's place, the store made as ir_expr_/4 makes it: an object that its scope drops is dropped first, and
%% its name is its place again, which takes nothing twice; an own array's element is freed in a block of its own
%% (ir_elem_assign/3), whose place no reference takes: refused by name
ir_assign_place('=', id(N), R, Slot, T, LL) :- ir_autodropped(N, _), !, ir_expr(assign('=', id(N), R), _, _, _), ir_lval(id(N), Slot, T, LL).
ir_assign_place('=', L, R, _, _, _) :- ir_own_elem(L), !, ir_fail(lvalue(assign('=', L, R))).
ir_assign_place(Op, L, R, Slot, T, LL) :- ir_assign(Op, L, R, Slot, _, T, LL).
%% C++ (M6): a reference's slot holds the address of what it refers to, so a
%% use of the name loads that address first and goes on as the referent
ir_ref_slot(A0, T0, A, T) :- ( T0 = ref(_, T) ; T0 = rref(_, T) ), !, ir_fresh(A), ir_ins([A, ' = load ptr, ptr ', A0]).
ir_ref_slot(A, T, A, T).
%% what a reference is bound to: an lvalue's address, or a call's reference result as it is
ir_ref_of(move(E), R) :- !, ir_ref_of(E, R).   % a reference bound to `std::move(x)' binds x (the move stays on a class value since 0.83)
ir_ref_of(E, P) :- ir_effect_lvalue(E), !, ir_lval(E, Slot, T, LL), ir_effect_ref(Slot, T, LL, P).   % A PLACE THAT AN EFFECT MAKES, the effect made once (1.6.13, ir_effect_ref/4)
ir_ref_of(E, P) :- ir_lvalue_form(E), !, ir_lval(E, Slot, _, _), ir_slot_addr(Slot, P).   % the ADDRESS, through the one door: a slot may be a bitfield's or a member that owns no storage, and neither is a pointer
ir_ref_of(stmt_expr(block(Is)), P) :- append(Init, [expr(_, E)], Is), ir_ref_result(E, Init), !,   % A STATEMENT EXPRESSION ENDING IN A CALL WHOSE RESULT IS A REFERENCE binds that reference, as the bare call does (0.112): cpp_memptr_call makes `(o.*pm)(args)' one, and libc++'s __invoke returned an `int &' member's result through a temporary it materialized, so `std::invoke(pm, s) += 2' wrote into a dead copy
    ir_env_push, ir_stmts(Init), ir_ref_of(E, P), ir_run_defers(1), ir_env_pop.
%% C++: A COMPOUND LITERAL OF AN ARRAY TYPE BINDS ITS OWN STORAGE (1.6.56): the desugaring's array prvalue, `A3{1, 2, 3}'
%% over `using A3 = int[3]' (cpp_array_named/2), is a compound literal, a place (ir_lval_/4); its value is its first
%% element's address, which the last clause stored into a temporary of its own, and `auto &&r = A3{4, 5, 6}; r[1]'
%% read the temporary's bytes
ir_ref_of(compound_lit(T, I), P) :- ccl_resolve_type(T, arr(_, _)), !, ir_lval(compound_lit(T, I), Slot, _, _), ir_slot_addr(Slot, P).
ir_ref_of(ccast(_, T, E), P) :- !, ir_ref_of(cast(T, E), P).                          % a C++ cast keeps its word to here
ir_ref_of(cast(T, E), P) :- ( T = ref(_, _) ; T = rref(_, _) ), !, ir_ref_of(E, P).   % the bind again: no temporary between
ir_ref_of(call(F, Args), P) :- !, ir_call(F, Args, V, RT),
    (   ( RT = ref(_, _) ; RT = rref(_, _) ) -> P = V                                     % a reference RESULT is the address already
    ;   ccl_resolve_type(RT, T), ir_type(T, LL), ir_fresh(P), ir_alloca_typed(P, T), ir_ins(['store ', LL, ' ', V, ', ptr ', P]) ).   % a call's VALUE bound to a const reference, `std::min<size_type>(a.max_size(), n)': the temporary C++ materializes for it
ir_ref_of(E, P) :- ir_expr(E, V, T, LL), !,                                % a PRVALUE bound to a const reference: C++ materializes a temporary, and a reference needs an address
    ir_fresh(P), ir_alloca_typed(P, T), ir_ins(['store ', LL, ' ', V, ', ptr ', P]).
ir_ref_of(E, _) :- ir_fail(reference_to_value(E)).
%% a reference to a place that an effect made: its address, or a bit-field's value in a temporary, which a const
%% reference binds, as before 1.6.13 for these forms (a bit-field has no address; a plain member that is one stays
%% refused by name, ir_slot_addr/2)
ir_effect_ref(Slot, T, LL, P) :- Slot = bf(_, _, _, _, _), !, ir_load_slot(Slot, T, LL, V), ir_fresh(P), ir_alloca_typed(P, T), ir_ins(['store ', LL, ' ', V, ', ptr ', P]).
ir_effect_ref(Slot, _, _, P) :- ir_slot_addr(Slot, P).
%% a call whose declared result is a reference, read off the form: through a cast to the function's type, a local of
%% that type the block declares, or a function the table declares
ir_ref_result(call(cast(ptr(_, fn(R, _, _)), _), _), _) :- !, ir_ref_type(R).
ir_ref_result(call(id(F), _), Init) :- member(declaration(_, _, _, Vs), Init), memberchk(var(F, ptr(_, fn(R, _, _)), _), Vs), !, ir_ref_type(R).
ir_ref_result(call(id(F), _), _) :- atom(F), ccl_declared(F, fn(R, _, _)), !, ir_ref_type(R).
ir_ref_type(ref(_, _)).
ir_ref_type(rref(_, _)).
ir_lvalue_form(rtti(_)).
ir_lvalue_form(rtti_dyn(_)).
ir_lvalue_form(id(N)) :- \+ ir_enumerator(N).   % AN ENUMERATOR IS A PRVALUE (0.127): `v.push_back(Green)' bound it to `const Color &' through ir_lval, and it was `undeclared'; it takes the temporary C++ materializes (ir_ref_of's last clause)
ir_lvalue_form(scoped(_, _)).
ir_lvalue_form(index(_, _)).
ir_lvalue_form(member(_, _)).
ir_lvalue_form(arrow(_, _)).
ir_lvalue_form(stmt_expr(block(Is))) :- append(_, [expr(_, E)], Is), ir_lvalue_form(E).   % a temporary: the block ends with its object
ir_lvalue_form(deref(_)).
ir_lvalue_form(cond(_, A, B)) :- ir_cond_arm(A), ir_cond_arm(B).   % [expr.cond]/4: both arms lvalues of one type, so the conditional IS one
ir_lvalue_form(E) :- ir_effect_lvalue(E).   % ... AND A PLACE THAT AN EFFECT MAKES, in C++ (1.6.13): a comma over a place, an assignment, a prefix step
%% AN ARM THAT IS A CALL RETURNING A REFERENCE, OR A CAST TO ONE, IS AN LVALUE ARM TOO (0.201): `c ? f() : g()' over
%% `T &f()' bound a temporary copy of the object, and a pointer to it pointed into a dead slot -- <regex>'s sub_match
%% chose its `first' so and crashed
ir_cond_arm(X) :- ir_lvalue_form(X), !.
ir_cond_arm(X) :- X = call(_, _), ir_ref_result(X, []), !.
ir_cond_arm(call(id(F), _)) :- atom(F), ccl_declared(F, fn(R0, _, _)), once(ccl_resolve_type(R0, R)), ir_ref_type(R), !.
ir_cond_arm(cast(T, _)) :- ir_ref_type(T), !.
ir_cond_arm(ccast(_, T, _)) :- ir_ref_type(T).
%% C++: A PLACE THAT AN EFFECT MAKES (1.6.13, ir_lval_/4): a comma whose right operand is a place, an assignment, a
%% prefix ++ or --. Asked before the place is taken, as every test here: taking it makes the effect, and a lowering
%% emits as it goes
ir_effect_lvalue(comma(_, B)) :- ccl_lang(cpp), ir_cond_arm(B).
ir_effect_lvalue(assign(_, _, _)) :- ccl_lang(cpp).
ir_effect_lvalue(preinc(_)) :- ccl_lang(cpp).
ir_effect_lvalue(predec(_)) :- ccl_lang(cpp).
ir_enumerator(N) :- atom(N), \+ ir_lookup(N, _), ccl_enum_value(N, _).   % a name that is no object of the function or the file and has a value: ir_expr(id(N))'s test
%% A POINTER OPERAND THAT IS A REFERENCE TO A POINTER IS READ THROUGH (0.126): `*static_cast<A0 &&>(a0)' with A0 `Pt *' -- the cast to a
%% reference is a bind, so its value is the ADDRESS of the pointer and its type `Pt *&&', and `ir_elem' found no pointer in it
%% (`not_a_pointer(rref(...))'). libc++ 18's `__invoke' for a pointer to a data member of an object given by pointer is written so
%% (`(*static_cast<_A0 &&>(__a0)).*__f'). A named reference or a call's reference result is read through where it is made.
ir_ptr_operand(E, P, PT) :- ir_expr(E, P0, PT0, L0),
    (   ir_ref_to_pointer(PT0, PT1) -> ir_convert(P0, PT0, L0, PT1, ptr, P), PT = PT1
    ;   P = P0, PT = PT0 ).
ir_ref_to_pointer(T0, PT) :- ccl_resolve_type(T0, R), ( R = ref(_, X) ; R = rref(_, X) ), ccl_resolve_type(X, PT), PT = ptr(_, _), !.
%% THE OPERANDS OF `*' AND OF A SUBSCRIPT (1.6.14; C17 6.5.3.2/2, 6.5.2.1/1, [expr.unary.op]/1, [expr.sub]/1): `*' takes a
%% pointer, `indirection requires pointer operand ('int' invalid)'; a subscript takes a pointer or an array and an integer, in
%% either order (`2[a]' is `a[2]'), `subscripted value is not an array, pointer, or vector' and `array subscript is not an
%% integer'. Through 1.6.13 the pointer's was `not lowered yet: not_a_pointer(...)', `2[a]' among them, and an index of a
%% floating value or a pointer went on as its conversion's integer, of a void value to LLVM
ir_pointer_operand(Ctx, PT) :- ( ir_pointer_like(PT) -> true ; ir_rvalue_text(PT, A), ir_fail(pointer_operand(Ctx, A)) ).
%% ... AND OF `->' (1.6.22; C17 6.5.2.3/2, [expr.ref]/3): a pointer, `member reference type 'struct S' is not a pointer; did
%% you mean to use '.'?' over a struct or a union, and without the question over another type, in clang's words; it was
%% `not lowered yet: not_a_pointer(...)'
ir_arrow_operand(PT) :- ir_pointer_like(PT), !.
ir_arrow_operand(PT) :- ( catch(ccl_resolve_type(PT, base(_, [S])), _, fail), compound(S), ( S = struct(_, _) ; S = union(_, _) ; S = class(_, _, _, _) ) -> K = record ; K = other ),
    ir_rvalue_text(PT, A), ir_fail(pointer_operand(arrow(K), A)).
ir_pointer_like(T) :- ( T = ptr(_, _) ; T = arr(_, _) ), !.
ir_pointer_like(T) :- catch(ccl_resolve_type(T, R), _, fail), ( R = ptr(_, _) ; R = arr(_, _) ), !.   % never Apple's block pointer, which clang refuses under `*' and `[]'
ir_subscript(P0, PT0, IV0, IT0, IL0, P, PT, IV, IT, IL) :-
    (   ir_pointer_like(PT0) -> P = P0, PT = PT0, IV = IV0, IT = IT0, IL = IL0
    ;   ir_pointer_like(IT0), \+ ccl_void_typed(PT0) -> P = IV0, PT = IT0, IV = P0, IT = PT0, ir_type(PT0, IL)   % the integer first, `2[a]'
    ;   ir_pointer_operand(subscript, PT0) ).
ir_index_operand(IT, IL) :- ( ir_bits(IL, _), \+ catch(ccl_decimal_kind(IT, _), _, fail) -> true ; ir_fail(index_operand) ).
ir_complex_slot(E, I, Slot, T, LL) :- ir_lval(E, Slot0, T0, L0), ir_slot_addr(Slot0, Base),
    (   ir_complex_ll(L0) -> ccl_complex_real(T0, T), ir_type(T, LL), ir_fresh(Slot), ir_ins([Slot, ' = getelementptr inbounds ', L0, ', ptr ', Base, ', i32 0, i32 ', I])
    ;   I =:= 0 -> Slot = Slot0, T = T0, LL = L0
    ;   ir_fail(imaginary_part_of_a_real_as_a_place) ).
%% C++: a member that is a reference (a lambda's capture by reference) holds an address, read through
ir_ref_member(Slot0, T0, Slot, T) :- ( T0 = ref(_, _) ; T0 = rref(_, _) ), !, ir_slot_addr(Slot0, A0), ir_ref_slot(A0, T0, Slot, T).
ir_ref_member(Slot, T, Slot, T).
%% BINDING a reference member: the address goes into the SLOT, where every use of that member reads through it
ir_bind_ref(arrow(E, N), V) :- !, ir_expr(E, P, PT, _), ir_elem(PT, ST), ir_member_slot(P, ST, N, Slot, MT), ir_bind_into(Slot, MT, V).
ir_bind_ref(member(E, N), V) :- !, ir_lval(E, Base, BT, _), ccl_resolve_type(BT, ST), ir_member_slot(Base, ST, N, Slot, MT), ir_bind_into(Slot, MT, V).
%% A STRING LITERAL IS AN LVALUE OF ITS ARRAY TYPE ([expr.prim.literal]/1; 0.227): a reference to an array binds it directly, its
%% own global ([dcl.init.ref]/5.1) -- `struct H { const char (&r)[4]; } h{"abc"};' bound a temporary holding the literal's address;
%% a reference to a pointer still binds the temporary of the pointer it converts to
ir_bind_into(Slot, MT, V) :- ir_slot_addr(Slot, A),
    (   ir_ref_converts(V, MT, RT) -> ir_ref_convert(V, RT, R)
    ;   ir_string_literal(V), ir_ref_pointee(MT, PT), ccl_resolve_type(PT, arr(_, _)) -> ir_expr(V, R, _, _)
    ;   ir_ref_of(V, R) ), ir_ins(['store ptr ', R, ', ptr ', A]).
%% an alloca for a value of a C type: a struct or a union aligned as C aligns it
ir_alloca_typed(Addr, T) :-
    ir_type(T, LL), ccl_resolve_type(T, T1),
    (   ir_aligned_q(T1, A0) -> ( ccl_size_align(T1, _, A1) -> A is max(A0, A1) ; A = A0 ), ir_alloca_aligned(Addr, LL, A)   % `_Alignas(16) int x' ([dcl.align]; 0.99)
    ;   ir_laid_tag(T1), ccl_size_align(T1, _, A) -> ir_alloca_aligned(Addr, LL, A) ; ir_alloca(Addr, LL) ).
ir_aligned_q(base(Q, _), A) :- ( memberchk(aligned(E), Q) ; memberchk(taligned(E), Q) ), ccl_const_eval(E, A), !.
ir_aligned_q(ptr(Q, _), A) :- ( memberchk(aligned(E), Q) ; memberchk(taligned(E), Q) ), ccl_const_eval(E, A), !.   % a POINTER OBJECT's own (0.203: `_Alignas' moved to it, ccl_align_fold/3), never its pointee's
ir_aligned_q(arr(_, E), A) :- ir_aligned_q(E, A).                    % AN ARRAY's, its element's (0.203): `_Alignas(16) char g[24]' had no `align' of its own, and lay where LLVM put it
ir_aligned_q(arr(_, T), A) :- ir_aligned_q(T, A).
%% a tag type laid out with its own alignment: a struct, a union, and an enum that GCC's `aligned' raised (0.205)
ir_laid_tag(base(_, [struct(_, _)])) :- !.
ir_laid_tag(base(_, [union(_, _)])) :- !.
ir_laid_tag(base(_, [enum(_, [enum_base(base(BQ, _))|_])])) :- memberchk(aligned(_), BQ).

%% ---- initializers -------------------------------------------------------------------------
ir_init(_, _, none) :- !.
ir_init(Slot, T, init(Items)) :- once(ccl_resolve_type(T, T1)), T1 = base(_, [vec(_, _, _)]), !, ir_vec_init_value(Items, T1, V), ir_type(T1, LL), ir_store_slot(Slot, T1, LL, V).   % a vector's braced list, lane by lane (0.162)
%% A BRACED LIST ON A SCALAR is its one value, or the type's zero when empty ([dcl.init.list]/3: `int b{2}', `int n{}',
%% and C++20's brace-designated `.b{2}' inside an aggregate, which libc++ 18's <format> writes; 0.93): walked as an
%% aggregate's list it asked a scalar for its members and refused initializer(0, int)
ir_init(Slot, T, init(Items)) :- once(ccl_resolve_type(T, T1)), \+ T1 = arr(_, _), \+ ( T1 = base(_, S), ccl_members_of(base([], S), _) ), !,   % the resolver's FIRST answer (0.99): on backtracking it answered the element, and `int arr[9] = {}' became `sext i32 0 to [9 x i32]'
    (   Items = [] -> ir_init(Slot, T, int(0)) ; Items = [item([], V)] -> ( nonvar(V), V = init([item([], _)]) -> ir_warn(many_braces) ; true ), ir_init(Slot, T, V)   % a second pair of braces (1.6.122, ir_gbraced/3)
    ;   Items = [item([], V1), _|_], \+ ccl_is_complex(T1), ccl_lang(c) -> ir_excess_warn(excess_elements(scalar)), ir_init(Slot, T, V1)   % C's warning, the first item's value (1.6.104, ir_excess_warn/1)
    ;   Items = [item([], _), _|_], \+ ccl_is_complex(T1) -> ir_init_refuse(excess_elements(scalar))   % `int x = {1, 2}' (0.302, ir_init_refuse/1)
    ;   ir_fail(initializer_of_a_scalar(T)) ).
%% A STRING LITERAL IN BRACES INITIALIZES AN ARRAY OF ITS CHARACTERS as the literal alone does (C17 6.7.9/14-15, "optionally
%% enclosed in braces"; [dcl.init.string]/1; 0.302): `char s[4] = {"abc"}' was an array's list of one item, and the literal's
%% address went into s[0] -- the program printed nothing
ir_init(Slot, T, init([item([], E)])) :- ir_char_array_lit(T, E), !, ir_init(Slot, T, E).
ir_init(Slot, T, init(Items)) :- !,
    ir_slot_addr(Slot, Addr), ir_type(T, LL), ir_null_const(T, LL, Z), ir_store_slot(Addr, T, LL, Z), ir_init_list(Items, Addr, T).   % through the slot's store (0.135): a base's zero is its data size; a pointer to a data member's is -1 (0.161)
%% A FRESH TEMPORARY THAT INITIALIZES AN OBJECT OF ITS OWN CLASS IS CONSTRUCTED IN THAT OBJECT (C++17, [class.copy.elision]/1; 0.121): the desugaring hands such an initializer on as the statement expression that
%% built the temporary (cpp_temporary: its declaration inside the block, its name last), and lowered as a value it was built in a slot of its own and copied bitwise into the object -- which breaks a class that holds its
%% own address: `std::function<int(int)> f = std::function<int(int)>(g)' freed an invalid pointer, the small buffer left behind. The temporary's name is bound to the OBJECT's address instead, and the constructor
%% works there. `prvalueinplace.cpp'.
ir_init(Slot, T, E) :- ir_prvalue_block(E, Tmp, TT, Pre), ir_same_object(T, TT), !,
    ir_slot_addr(Slot, Addr), ir_in_place(Tmp, TT, Addr, Pre).
%% ... AND SO IS THE RESULT OF A CALL that returns the object's class through the hidden pointer (0.121): `std::map<int, int> m = build();' passes m's address as the callee's result, where the call made a slot of its own
%% and the value was copied bitwise into m -- a class that holds its own address (the map's end node, a list's sentinel) pointed into the dead slot, and the first `m[5] = 6' ran for ever.
ir_init(Slot, T, E) :- ir_sret_call(E, T), !,
    ir_slot_addr(Slot, Addr), nb_setval('$ir_sret_into', Addr), ir_expr(E, _, _, _), nb_setval('$ir_sret_into', none).
%% ... AND A CONDITIONAL WHOSE ARMS BOTH BUILD THE OBJECT, ARM BY ARM ([class.copy.elision]/1, [expr.cond]/7; 0.201): `T x
%% = c ? T(1) : T(2);' is built where the arm taken builds it, never copied from a phi of two values
ir_init(Slot, T, cond(C, A, B)) :- ir_init_in_place(T, A), ir_init_in_place(T, B), !,
    ir_label(LT), ir_label(LF), ir_label(LE), ir_cond(C, CC), ir_end(['br i1 ', CC, ', label %', LT, ', label %', LF]),
    ir_block(LT), ir_init(Slot, T, A), ir_end(['br label %', LE]),
    ir_block(LF), ir_init(Slot, T, B), ir_end(['br label %', LE]),
    ir_block(LE).
ir_init(Slot, T, E) :-
    ccl_resolve_type(T, T1),
    (   T1 = arr(_, El), ( E = str(S) ; E = u8str(S) ) -> ir_slot_addr(Slot, Addr), ir_type(El, _), ir_init_zero(Addr, T), ir_init_string(Addr, T1, S)
    ;   T1 = arr(_, El), ( E = wstr(S) ; E = u16str(S) ; E = u32str(S) ) -> ir_slot_addr(Slot, Addr), ir_type(El, EL), ir_init_zero(Addr, T),   % `wchar_t a[6] = L"..."' (0.99): the code points, one element each, the rest zero
        ir_utf8_decode(S, Us0), ir_wide_units(EL, Us0, Us), ir_string_bound(T1, Us, Us1), ir_init_chars(Us1, EL, Addr, 0)
    ;   ir_expr(E, V0, ET, EL), ir_void_check(initializing, ET, T), ir_type(T, TL), ir_int_ptr_check(initializing, E, ET, T), ir_site(initializing, E, ir_convert(V0, ET, EL, T, TL, V)), ir_with_flag('$ir_bf_init', yes, ir_bitfield_warn(Slot, T, E, ET)), ir_store_slot(Slot, T, TL, V) ).
ir_sret_call(call(id(N), _), T) :- atom(N), ccl_declared(N, fn(RT, _, _)), ir_same_object(T, RT), ir_ret_abi(RT, Abi), ( Abi = memory(_, _) ; Abi = indirect(_, _) ), !.
ir_prvalue_block(stmt_expr(block(Is)), Tmp, TT, Pre) :-
    append(Pre0, [expr(_, id(Tmp))], Is), atom(Tmp), ( sub_atom(Tmp, 0, _, _, '$tmp') ; sub_atom(Tmp, 0, _, _, '$ret') ), ir_take_tmp_decl(Pre0, Tmp, TT, Pre).
ir_take_tmp_decl([declaration(_, none, TT, [var(Tmp, TT, none)])|Is], Tmp, TT, Is) :- !.
ir_take_tmp_decl([I|Is], Tmp, TT, [I|Js]) :- ir_take_tmp_decl(Is, Tmp, TT, Js).
ir_same_object(T, TT) :- ir_type(T, L1), ir_type(TT, L2), L1 == L2, ccl_resolve_type(T, R), ( R = base(_, [struct(_, _)]) ; R = base(_, [union(_, _)]) ), !.
ir_init_in_place(T, E) :- ir_prvalue_block(E, _, TT, _), ir_same_object(T, TT), !.
ir_init_in_place(T, E) :- ir_sret_call(E, T), !.
ir_init_in_place(T, cond(_, A, B)) :- ir_init_in_place(T, A), ir_init_in_place(T, B).
ir_in_place(Tmp, TT, Addr, Pre) :- ir_env_push, ir_local(Tmp, TT, Addr), ir_stmts(Pre), ir_run_defers(1), ir_env_pop.
ir_init_zero(Addr, T) :- ( ir_type(T, LL), \+ sub_atom(LL, 0, _, _, '[0 x') -> ir_ins(['store ', LL, ' zeroinitializer, ptr ', Addr]) ; true ).   % the elements past the literal are ZERO ([dcl.init.string], C 6.7.9/21): `char b[6] = "ab"' left them as the stack had them
ir_init_string(Addr, T1, S) :- ir_string_bound(T1, S, Cs), ir_init_chars(Cs, i8, Addr, 0).
%% A STRING LITERAL THAT INITIALIZES AN ARRAY FITS ITS BOUND (C17 6.7.9/2 and /14, [dcl.init.string]/2; 0.302): its
%% characters, and the terminator where there is room -- C takes a literal that fills the bound with none, `char s[3] =
%% "abc"', and C++ counts the terminator; a longer one is refused in clang's words. The whole literal and its terminator were
%% written whatever the bound: `char s[3] = "abc"' wrote a fourth byte past the array and `char s[2] = "abc"' two, and the
%% program died. The units of a wide literal are its characters (ir_init/3), and a global's constant asks the same (ir_gconst/3)
ir_string_bound(T1, Cs0, Cs) :- T1 = arr(NE, _), ir_arr_count(NE, K), !, length(Cs0, L),
    (   L < K -> append(Cs0, [0], Cs)
    ;   L =:= K, \+ ccl_lang(cpp) -> Cs = Cs0
    ;   ccl_lang(cpp) -> L1 is L + 1, ir_init_refuse(string_too_long(K, L1))
    ;   ir_excess_warn(string_too_long), length(Cs, K), append(Cs, _, Cs0) ).   % C's warning, the characters that the bound holds (1.6.104)
ir_string_bound(_, Cs0, Cs) :- append(Cs0, [0], Cs).
%% an array of characters that a string literal initializes: a narrow literal's elements are of a byte, a wide one's of its
%% unit (C17 6.7.9/14-15) -- never an array of pointers, whose list of one literal is its first element
ir_char_array_lit(T, E) :- ir_string_lit_unit(E, U), once(ccl_resolve_type(T, T1)), T1 = arr(_, El), ccl_resolve_type(El, R), ccl_is_integer(R), ccl_size_of(R, U), !.
ir_string_lit_unit(str(_), 1).
ir_string_lit_unit(u8str(_), 1).
ir_string_lit_unit(u16str(_), 2).
ir_string_lit_unit(u32str(_), 4).
ir_string_lit_unit(wstr(_), U) :- ( ccl_size_of(base([], [wchar_t]), U0) -> U = U0 ; U = 4 ).
%% AN INITIALIZER THAT GIVES MORE THAN ITS OBJECT HOLDS IS REFUSED (0.302; C17 6.7.9/2, a constraint: "No initializer shall
%% attempt to provide a value for an object not contained within the entity being initialized"; [dcl.init.aggr]/16 and
%% [dcl.init.string]/2): an element past an array's bound, a member past a struct's last, a second member of a union, a second
%% value of a scalar, a designator outside its array, a literal longer than its array -- in clang's words, which are a C
%% program's warnings and a C++ program's errors; this compiler has no warning channel, and the object it would write is not
%% there. A local's elements were written past the array (finding 33's neighbours: a fault, or the stack's next object), a
%% global's array counted its bound down past zero and made zeros until the stack was gone, and a struct's member was refused
%% by no name. At the declaration's line: a global's is the item's (`$ir_gline'), where no function's line stands
ir_init_refuse(What) :-
    (   nb_getval('$ir_fn', file), nb_current('$ir_gline', GL), integer(GL), GL > 0 -> throw(error(not_lowered(What), where(file, line(GL))))
    ;   ir_fail(What) ).
%% ... AND IN C THEY ARE CLANG'S WARNINGS, `[-Wexcess-initializers]' (1.6.104; C17 6.7.9/2 is a constraint, and clang takes the
%% initializer with its items past the object dropped, unevaluated): `int a[2] = {1, 2, 3};' builds and a[1] is 2. A list's
%% excess element or member ends the list (ir_init_list/3, which a local's braced list enters): no later item is lowered, a
%% call among them never runs, as clang's object has it; a scalar's braces keep their first item, a string its bound's
%% characters, a global's constant its items in the bound. The words are noted at the object's line ('$ir_warnings') and
%% said by the driver after the lowering (dr_ir_warnings/1), and a unit that noted any is not kept in the IR store (dr_ir/3).
%% C++ refuses each in clang++'s words, as before
ir_init_excess(What) :- ccl_lang(c), !, throw(ir_excess(What)).
ir_init_excess(What) :- ir_init_refuse(What).
ir_init_list(Items0, Addr, T) :- ccl_lang(c), !, ( nb_current('$ir_elided', yes), \+ ir_own_list(Items0) -> E = yes ; E = no ),   % a list that elision made, or the program's own (1.6.117)
    ir_io_ranges(local, Items0, ItemsR), ir_io_deep(T, ItemsR, ItemsD), ir_sem_order(T, ItemsD, Items), ( E == no -> ir_char_list_mode(T, Mode) ; Mode = no ),
    ir_with_flag('$ir_char_list', Mode, ir_with_flag('$ir_elided', E, catch(ir_init_items(Items, Addr, T, 0), ir_excess(What), ir_excess_warn(What)))).   % a positional item after a deep designator in its place (1.6.115)
ir_init_list(Items, Addr, T) :- ir_init_items(Items, Addr, T, 0).
%% a character array's own list (1.6.116, ir_char_item_ok/2), not one that brace elision makes ('$ir_elided')
ir_char_list_mode(T, yes) :- catch(ccl_resolve_type(T, arr(_, El)), _, fail), catch(ccl_resolve_type(El, base(_, S)), _, fail), memberchk(char, S), !.
ir_char_list_mode(_, no).
%% THE LISTS THAT BRACE ELISION MAKES, AT EVERY LEVEL (1.6.117; clang's checker writes an implicit list for each subobject that an
%% elision fills, and its conversion check spares only a character array's list that the program wrote): an elision's walk keeps
%% the elided mark through the lists that ccl_elide_one/5 and its kin make, `struct T t = { 200, 100, 4 };' over an array of
%% records said none of 200, and the program's own lists among its items, held by their identity, clear it; `{ 1, 2, { 200, 1 } }'
%% gives a record's character array its own list
ir_elided_walk(Is, Goal) :- ir_own_lists_of(Is, New), ( catch(b_getval('$ir_own_lists', Old0), _, fail), is_list(Old0) -> Old = Old0 ; Old = [] ),
    append(New, Old, All), b_setval('$ir_own_lists', All), ir_with_flag('$ir_elided', yes, Goal), b_setval('$ir_own_lists', Old).
ir_own_lists_of([], []).
ir_own_lists_of([item(_, V)|Is], Ls) :- ( nonvar(V), V = init(L) -> Ls = [L|Ls1] ; Ls = Ls1 ), ir_own_lists_of(Is, Ls1).
ir_own_list(L) :- catch(b_getval('$ir_own_lists', Ls), _, fail), is_list(Ls), member(X, Ls), same_term(X, L), !.
ir_with_flag(K, V, G) :- ( nb_current(K, O) -> true ; O = no ), nb_setval(K, V), ( catch(G, X, ( nb_setval(K, O), throw(X) )) -> nb_setval(K, O) ; nb_setval(K, O), fail ).
ir_excess_warn(What) :- ir_warn(What).
%% AN ITEM THAT OVERRIDES AN EARLIER ONE OF THE SAME SUBOBJECT (1.6.115; C17 6.7.9/19, clang's diagnoseInitOverride, its
%% -Winitializer-overrides): `{ .a = 1, .b = 2, .a = 3 }', `{ [1] = 4, [1] = 5 }', `{ .x = { 1, 2 }, .x.a = 7 }', a union's second
%% member, a braced list over a subobject that items gave, are clang's `initializer overrides prior initialization of this
%% subobject' at the new item, `note: previous initialization is here' at the overridden one; an item into a whole value of its
%% record, `{ .x = p0, .x.a = 7 }', `initializer partially overrides'. An overridden item whose value has side effects is noted
%% `previous initialization with side effects is here (side effects will not occur at run time)', and its value is not
%% evaluated: its item takes the zero of its type (ir_io_blank/5) -- `{ [0] = f(), [0] = 2 }' called f. The walk follows C's
%% cursor (a designator's, the next place's) as clang's structured list holds the items, a node a place: leaf(Ref, Drops) a
%% scalar's item, whole(Ref, Drops) a record's or an array's whole value, list(Ref, Kids) a braced list or one that a designator
%% opens, upd(Ref, Drops, Kids) a whole value that later items update; Ref is v(K), the K-th item's value, or i(K), its first
%% token, the driver's lines (dr_io_lines/5). Brace elision, a positional item after a designator of two steps, and anything else
%% that the walk does not follow, say nothing (ir_io_stop). C alone: C++20's designators are in order, refused by the reader
ir_io_check(N, T, init(Items0), Init1) :- ccl_lang(c), ir_io_designated(Items0), once(ccl_resolve_type(T, T1)), ir_io_ranges_all(Items0, Items), ir_io_deep(T1, Items, ItemsD), ir_io_elide(T1, ItemsD, ItemsW),
    catch(ir_io_items(ItemsW, T1, 0, list(v(0), []), _, 0, _, [], Ws0, [], Bs), ir_io_stop, fail), Ws0 \== [], !,
    ir_io_count(Items, 0, Total), reverse(Ws0, Ws), forall(member(ov(K, NR, OR, SE), Ws), ir_warn(init_over(K, NR, OR, SE, N, Total))),
    ( Bs == [] -> Init1 = init(Items0) ; Items \== Items0 -> Init1 = init(Items0) ; ir_io_blank(Items0, Bs, 0, _, Items1), Init1 = init(Items1) ).   % a range that a side effect keeps whole is refused below
ir_io_check(_, _, Init, Init).
%% GNU's range that the reader kept whole, its value's side effects (ccl_range_effects/1): a local's list refuses it as clang's code
%% generation does, after the function's other words (ir_cg_fail_now/0), -fsyntax-only's takes its places, and a global's -- no
%% constant -- takes them for its own refusal
ir_io_ranges(_, Items, Items) :- \+ memberchk(item([at_range(_, _)|_], _), Items), !.
ir_io_ranges(local, Items0, Items) :- \+ ir_codegen_off, !, ( nb_current('$ir_cg_fail', f(_, _)) -> true ; ir_where(W), nb_setval('$ir_cg_fail', f(gnu_range_effects, W)) ),
    ir_io_ranges(global, Items0, Items).
ir_io_ranges(_, Items0, Items) :- findall(I, ( member(item(Ds, V), Items0), ir_io_range_one(Ds, V, I) ), Items).
ir_io_range_one([at_range(A, B)|Dr], V, I) :- catch(ccl_const_eval(A, Lo), _, fail), catch(ccl_const_eval(B, Hi), _, fail), integer(Lo), integer(Hi), !, between(Lo, Hi, K), I = item([at(int(K))|Dr], V).
ir_io_range_one(Ds, V, item(Ds, V)).
ir_io_ranges_all([], []).
ir_io_ranges_all([item(Ds, V0)|Is], Out) :- ( V0 = init(S0) -> ir_io_ranges_all(S0, S), V = init(S) ; V = V0 ),
    findall(I, ir_io_range_one(Ds, V, I), Ex), ir_io_ranges_all(Is, Rest), append(Ex, Rest, Out).
ir_io_designated(Items) :- member(item(Ds, V), Items), ( Ds \== [] -> true ; V = init(Sub), ir_io_designated(Sub) ), !.
ir_io_items([], _, _, N, N, O, O, W, W, B, B).
ir_io_items([item(Ds, V)|Is], T, Cur, N0, N, O0, O, W0, W, B0, B) :- O1 is O0 + 1,
    (   Ds == [] -> ( Cur == deep -> throw(ir_io_stop) ; T = base(_, [union(_, _)]), Cur > 0 -> throw(ir_io_stop) ; Path = [Cur] )
    ;   ir_io_path(T, Ds, Path) ),
    ( Path = [I0] -> Cur1 is I0 + 1 ; Cur1 = deep ), ir_io_type_path(Path, T, TT),
    (   V = init(Sub0) -> ( ir_io_aggr(TT) -> true ; throw(ir_io_stop) ), ir_io_deep(TT, Sub0, SubD), ir_io_elide(TT, SubD, Sub),   % a braced list replaces what the place held, its items walked after
        ir_io_items(Sub, TT, 0, list(v(O1), []), New, O1, O2, [], WS, B0, B1)
    ;   O2 = O1, B1 = B0, WS = [], ( ir_io_effects(V) -> ir_io_zero(TT, Z), D = [O1-Z] ; D = [] ),
        ( ir_io_aggr(TT) -> ( ir_io_whole(V, TT) -> New = whole(v(O1), D) ; throw(ir_io_stop) ) ; New = leaf(v(O1), D) ) ),
    ir_io_put(Path, T, N0, New, O1, N1, W0, W1, B1, B2), append(WS, W1, W2),
    ir_io_items(Is, T, Cur1, N1, N, O2, O, W2, W, B2, B).
%% the place's last step: an item there is overridden, a union's other member too; an item that enters a whole value overrides it
%% in part, each time, before its own place's word (ir_io_open/6)
ir_io_put([I], T, N0, New, O1, N, W0, W, B0, B) :- !, ir_io_open(N0, Ks0, Mk, O1, W0, Wa), ir_io_switch(T, I, Ks0, O1, Ks1, Wa, W1, B0, B1),
    (   select(I-E, Ks1, Ks2) -> ir_io_ref(E, ER), ir_io_drops(E, ED), ( ED == [] -> SE = no ; SE = yes ), W = [ov(overrides, v(O1), ER, SE)|W1], append(ED, B1, B)
    ;   Ks2 = Ks1, W = W1, B = B1 ),
    call(Mk, [I-New|Ks2], N).
ir_io_put([I|Rest], T, N0, New, O1, N, W0, W, B0, B) :- ir_io_open(N0, Ks0, Mk, O1, W0, Wa), ir_io_switch(T, I, Ks0, O1, Ks1, Wa, W1, B0, B1),
    ir_io_type_at(T, I, TI), ( select(I-E, Ks1, Ks2) -> true ; E = list(i(O1), []), Ks2 = Ks1 ), ( E = leaf(_, _) -> throw(ir_io_stop) ; true ),
    ir_io_put(Rest, TI, E, New, O1, E1, W1, W, B1, B), call(Mk, [I-E1|Ks2], N).
ir_io_open(list(R, Ks), Ks, ir_io_mk(list, R, []), _, W, W).
ir_io_open(upd(R, D, Ks), Ks, ir_io_mk(upd, R, D), O1, W, [ov(partially, i(O1), R, no)|W]).
ir_io_open(whole(R, D), [], ir_io_mk(upd, R, D), O1, W, [ov(partially, i(O1), R, no)|W]).
ir_io_mk(list, R, _, Ks, list(R, Ks)).
ir_io_mk(upd, R, D, Ks, upd(R, D, Ks)).
ir_io_switch(T, I, Ks0, O1, Ks, W0, W, B0, B) :- T = base(_, [union(_, _)]), select(J-E, Ks0, Ks), J \== I, !,   % a union's other member
    ir_io_ref(E, ER), ir_io_drops(E, ED), ( ED == [] -> SE = no ; SE = yes ), W = [ov(overrides, i(O1), ER, SE)|W0], append(ED, B0, B).
ir_io_switch(_, _, Ks, _, Ks, W, W, B, B).
ir_io_ref(leaf(R, _), R).
ir_io_ref(whole(R, _), R).
ir_io_ref(list(R, _), R).
ir_io_ref(upd(R, _, _), R).
ir_io_drops(leaf(_, D), D).
ir_io_drops(whole(_, D), D).
ir_io_drops(list(_, Ks), D) :- findall(X, ( member(_-E, Ks), ir_io_drops(E, Ds), member(X, Ds) ), D).
ir_io_drops(upd(_, D0, Ks), D) :- ir_io_drops(list(none, Ks), D1), append(D0, D1, D).
ir_io_path(_, [], []) :- !.
ir_io_path(T, [at(X)|Ds], [K|P]) :- T = arr(_, _), catch(ccl_const_eval(X, K), _, fail), integer(K), K >= 0, !, ir_io_type_at(T, K, TK), ir_io_path(TK, Ds, P).
ir_io_path(T, [field(F)|Ds], [I|P]) :- T = base(_, _), ccl_init_route(T, [field(F)|Ds], [field(G)|Ds1]), ccl_members_of(T, Ms), ccl_member_pos(Ms, G, 0, I), !,
    ir_io_type_at(T, I, TI), ir_io_path(TI, Ds1, P).
ir_io_path(_, _, _) :- throw(ir_io_stop).
ir_io_type_path([], T, T).
ir_io_type_path([I|P], T, TT) :- ir_io_type_at(T, I, T1), ir_io_type_path(P, T1, TT).
ir_io_type_at(arr(NE, El), I, TT) :- !, integer(I), ( ir_arr_count(NE, K) -> I < K ; true ), ccl_resolve_type(El, TT), !.
ir_io_type_at(T, I, TT) :- T = base(_, _), ccl_members_of(T, Ms), I1 is I + 1, ccl_nth(I1, Ms, member(MT, _, _)), ccl_resolve_type(MT, TT), !.
ir_io_type_at(_, _, _) :- throw(ir_io_stop).
ir_io_aggr(arr(_, _)) :- !.
ir_io_aggr(T) :- T = base(_, [S]), ( S = struct(_, _) ; S = union(_, _) ), !, ( ccl_members_of(T, _) -> true ; throw(ir_io_stop) ).
ir_io_whole(V, arr(_, _)) :- !, ( V = str(_) ; V = wstr(_) ), !.
ir_io_whole(V, TT) :- catch(ccl_type_of(V, VT), _, fail), catch(ir_same_object(TT, VT), _, fail), !.
ir_io_effects(V) :- ck_sub_term(X, V), compound(X), ( X = call(_, _) ; X = assign(_, _, _) ; X = preinc(_) ; X = predec(_) ; X = postinc(_) ; X = postdec(_) ; X = stmt_expr(_) ), !.
ir_io_zero(TT, init([])) :- ir_io_aggr(TT), !.
ir_io_zero(_, int(0)).
ir_io_count([], C, C).
ir_io_count([item(_, V)|Is], C0, C) :- C1 is C0 + 1, ( V = init(Sub) -> ir_io_count(Sub, C1, C2) ; C2 = C1 ), ir_io_count(Is, C2, C).
%% A POSITIONAL ITEM AFTER A DESIGNATOR OF TWO STEPS OR MORE TAKES THE PLACE AFTER THE DESIGNATED ONE AT ITS OWN DEPTH (1.6.115;
%% C17 6.7.9/17, "the next subobject in order after the designated one"; clang's InitListChecker): `{ .x.a = 1, 2, 3 }' is x.a 1,
%% x.b 2 and c 3, a scalar for an aggregate in its first scalar; the lowering put 2 in c and called 3 an excess element. Each such
%% item is given its place's designators before the lowering's walk (a local's list, ir_init_list/3, and a global's constant,
%% ir_gconst_t/5), and the walk above; one past the object stays positional, an excess item as before
%% ... AND AN ITEM THAT BRACE ELISION PLACES (1.6.117; C17 6.7.9/20, clang's checker), for the analysis of the overrides alone: a
%% scalar for an aggregate place takes its first scalar, and each positional item after it the next leaf (ir_io_next/3), given
%% those designators; `{ 1, 2, 3, .p.x = 4 }' over a member p of two ints was stopped, and clang says that 4 overrides 1. An item
%% past the object, or one at a top place after another, stays positional
ir_io_elide(T, Items0, Items) :- once(ccl_resolve_type(T, T1)), catch(ir_io_elide_(Items0, T1, none, Items), ir_io_stop, fail), !.
ir_io_elide(_, Items, Items).
ir_io_elide_([], _, _, []).
ir_io_elide_([item(Ds, V)|Is], T, Cur, [item(Ds1, V)|Is1]) :-
    (   Ds \== [] -> ir_io_path(T, Ds, P), Ds1 = Ds, Cur1 = P
    ;   ( Cur == none -> NP0 = [0] ; ir_io_next(T, Cur, NP0) ) -> ( V = init(_) -> NP = NP0 ; ir_io_descend(T, NP0, V, NP) ),
        ( NP = [_], ( Cur == none ; Cur = [_] ) -> Ds1 = [] ; ir_io_desig(T, NP, Ds1) ), Cur1 = NP
    ;   Ds1 = [], Cur1 = Cur ),
    ir_io_elide_(Is, T, Cur1, Is1).
ir_io_deep(T, Items0, Items) :- once(ccl_resolve_type(T, T1)), catch(ir_io_deep_(Items0, T1, none, Items), ir_io_stop, fail), !.
ir_io_deep(_, Items, Items).
ir_io_deep_([], _, _, []).
ir_io_deep_([item(Ds, V)|Is], T, Cur, [item(Ds1, V)|Is1]) :-
    (   Ds \== [] -> ir_io_path(T, Ds, P), Ds1 = Ds, ( P = [_, _|_] -> Cur1 = P ; Cur1 = none )
    ;   Cur == none -> Ds1 = [], Cur1 = none
    ;   ir_io_next(T, Cur, NP0) -> ir_io_descend(T, NP0, V, NP), ir_io_desig(T, NP, Ds1), ( NP = [_, _|_] -> Cur1 = NP ; Cur1 = none )
    ;   Ds1 = [], Cur1 = none ),
    ir_io_deep_(Is, T, Cur1, Is1).
ir_io_next(T, Path, NP) :- append(Pre, [I], Path), ir_io_type_path(Pre, T, CT), I1 is I + 1,
    (   CT = arr(NE, _), ( ir_arr_count(NE, K) -> I1 < K ; Pre == [] ) -> append(Pre, [I1], NP)
    ;   CT = base(_, [struct(_, _)]), ccl_members_of(CT, Ms), length(Ms, K), I1 < K -> append(Pre, [I1], NP)
    ;   Pre \== [] -> ir_io_next(T, Pre, NP) ).
ir_io_descend(T, P, V, NP) :- ir_io_type_path(P, T, TT), ( V \= init(_), ir_io_aggr(TT), \+ ir_io_whole(V, TT) -> append(P, [0], P1), ir_io_descend(T, P1, V, NP) ; NP = P ).
ir_io_desig(_, [], []).
ir_io_desig(arr(_, El), [K|P], [at(int(K))|Ds]) :- !, once(ccl_resolve_type(El, E1)), ir_io_desig(E1, P, Ds).
ir_io_desig(T, [I|P], [field(N)|Ds]) :- ccl_members_of(T, Ms), I1 is I + 1, ccl_nth(I1, Ms, member(MT, N, _)), atom(N), once(ccl_resolve_type(MT, M1)), ir_io_desig(M1, P, Ds).
%% A LIST'S DESIGNATED ITEMS IN THEIR PLACES' ORDER (1.6.116; clang's InitListChecker makes a semantic list of the object's places in
%% their order, which its code generation evaluates and its conversion checks walk): each item given its place's designators, and the
%% items sorted by their places, two of one place in their own order; `{ .c = f(3), .a = f(1), .b = f(2) }' called f(3) first. Where
%% one item's place holds another's (1.6.117), a braced list at the outer place is cut into its leaves, each with its designators
%% (ir_sem_cut/3), as clang's checker writes the later item into the outer one's list: `{ .z = f(1), .p = { f(2), f(3) }, .p.y =
%% f(4) }' calls f2 f4 f1, where the written order called f1 f2 f4. A union's list, brace elision, a whole value written after
%% an item inside its place, and a list that an earlier item's place meets keep the written order (1.6.119): its leaves alone left
%% the earlier item's members that the list names not, `{ .x = p0, .x.a = 7, .x = { 6 } }' x.b 4 where the list makes it 0
ir_sem_order(T, Items0, Items) :- ir_io_designated(Items0), once(ccl_resolve_type(T, T1)), \+ T1 = base(_, [union(_, _)]),
    catch(ir_sem_paths(Items0, T1, 0, 0, Ks0), ir_io_stop, fail), findall(k(P, [N], I), member(k(P, N, I), Ks0), Ks1),
    catch(ir_sem_cut(Ks1, T1, Ks), ir_io_stop, fail),
    \+ ( member(k(P1, N1, I1), Ks), member(k(P2, N2, _), Ks), append(P1, [_|_], P2), ( I1 = item(_, init(_)) ; N1 @> N2 ) ), !,
    msort(Ks, Ks2), findall(I, member(k(_, _, I), Ks2), Items).
ir_sem_order(_, Items, Items).
ir_sem_cut(Ks0, T, Ks) :- select(k(P1, N1, item(Ds1, init(Sub))), Ks0, Rest), member(k(P2, _, _), Rest), append(P1, [_|_], P2),
    \+ ( member(k(P3, N3, _), Rest), N3 @< N1, ( append(P1, _, P3) ; append(P3, _, P1) ) ), !,   % no earlier item at its place, inside it or around it: the list clears what it names not (1.6.119)
    ir_io_type_path(P1, T, TT0), once(ccl_resolve_type(TT0, TT)), \+ TT = base(_, [union(_, _)]), ir_io_aggr(TT),
    ir_sem_paths(Sub, TT, 0, 0, SKs),
    findall(k(P, N, item(Ds, V)), ( member(k(SP, SN, item(SDs, V)), SKs), append(P1, SP, P), append(N1, [SN], N), append(Ds1, SDs, Ds) ), Cut),
    append(Rest, Cut, Ks1), ir_sem_cut(Ks1, T, Ks).
ir_sem_cut(Ks, _, Ks).
ir_sem_paths([], _, _, _, []).
ir_sem_paths([item(Ds, V)|Is], T, Cur, N, [k(P, N, item(Ds1, V))|Ks]) :-
    (   Ds == [] -> P = [Cur], ir_io_type_path(P, T, TT), ( V \= init(_), ir_io_aggr(TT), \+ ir_io_whole(V, TT) -> throw(ir_io_stop) ; true ), ir_io_desig(T, P, Ds1)
    ;   ir_io_path(T, Ds, P), Ds1 = Ds, ir_io_type_path(P, T, TD),   % ... a designated place that brace elision fills too (1.6.117)
        ( V \= init(_), ir_io_aggr(TD), \+ ir_io_whole(V, TD) -> throw(ir_io_stop) ; true ) ),
    P = [Top|_], Cur1 is Top + 1, N1 is N + 1, ir_sem_paths(Is, T, Cur1, N1, Ks).
ir_io_blank([], _, O, O, []).
ir_io_blank([item(Ds, V)|Is], Bs, O0, O, [item(Ds, V1)|Is1]) :- O1 is O0 + 1,
    ( V = init(Sub) -> ir_io_blank(Sub, Bs, O1, O2, Sub1), V2 = init(Sub1) ; O2 = O1, V2 = V ),
    ( memberchk(O1-Z, Bs) -> V1 = Z ; V1 = V2 ), ir_io_blank(Is, Bs, O2, O, Is1).
%% A WARNING OF THE LOWERING (1.6.105; 1.6.104's channel made general): noted at the object's line, a global's at its declaration's,
%% beside the file of the program's own header that defines the function or the global, and said by the driver after the lowering
%% in clang's words and flag (dr_warn_words/3)
%% A WARNING THAT CLANG HOLDS TO THE BODY'S END IS SAID ONLY WHERE A PATH REACHES IT (1.6.105; Sema's DiagRuntimeBehavior over the
%% CFG, its trivially false edges pruned): after a return, a break, a continue, a goto or a declared call that does not return
%% up to the next label ('$ir_unreached', ir_stmts/1), in a branch that a constant condition drops ('$ir_dead', ir_dead_branch/3),
%% the body of `while (0)' and of a for whose condition is 0, and the operand that `0 &&', `1 ||' and a constant conditional do
%% not evaluate (ir_dead_when/3); and none in a cleanup's call, which the attribute makes ('$ir_quiet'). Each said
ir_warn(_) :- nb_current('$ir_quiet', yes), !.
ir_warn(_) :- nb_current('$ir_fn', F), atom(F), F \== file, ck_library_fn(F), !.   % none in a library's function: clang says none in a system header (1.6.106)
ir_warn(What) :- \+ ir_warn_at_once(w(What, _, _)), ( nb_current('$ir_unreached', yes) ; nb_current('$ir_dead', yes) ), !.
ir_warn(What) :-
    (   nb_getval('$ir_fn', file), nb_current('$ir_gline', GL), integer(GL), GL > 0 -> L = GL, ( nb_current('$ir_gname', D) -> true ; D = none )
    ;   nb_current('$ir_line', L0), integer(L0) -> L = L0, nb_getval('$ir_fn', D) ; L = 0, D = none ),
    ( atom(D), catch('$ir_hfile'(D, P), _, fail), atom(P) -> true ; P = none ),   % the program's own header's file, where it defines the object or the function
    ( nb_current('$ir_warnings', Ws) -> true ; Ws = [] ), nb_setval('$ir_warnings', [w(What, P, L)|Ws]).
%% THE ORDER OF A FUNCTION'S WARNINGS (1.6.105), as clang says them: first those that its parse says at once, in their order --
%% an excess item, a pointer's conversion or comparison, a comparison thrown away, a constant's overflow --, then those that it
%% keeps to the body's end and says where a path reaches them (Sema's DiagRuntimeBehavior: a value thrown away, a comma's left
%% operand, a shift, a division by zero, a constant's conversion, an index out of the bound), then the check's word of the
%% body's end ('$ck_return_warns', ck_return_type_warn/3). The lowering notes them in its walk's order, and the check before it
ir_warn_mark(N) :- ( nb_current('$ir_warnings', Ws) -> length(Ws, N) ; N = 0 ).
ir_warn_order(N0, Name) :- ( nb_current('$ir_warnings', Ws) -> true ; Ws = [] ), length(Ws, N), K is N - N0, K >= 0, length(New, K), append(New, Old, Ws), !,
    reverse(New, Fwd), ir_warn_split(Fwd, Now, Late),
    ( nb_current('$ck_return_warns', Rs0), atom(Name), select(Name-R, Rs0, Rs1) -> nb_setval('$ck_return_warns', Rs1), Rs = [R] ; Rs = [] ),
    append([Now, Late, Rs], Fwd1), reverse(Fwd1, New1), append(New1, Old, Ws1), nb_setval('$ir_warnings', Ws1).
ir_warn_order(_, _).
ir_warn_split([], [], []).
ir_warn_split([W|Ws], Now, Late) :- ( ir_warn_at_once(W) -> Now = [W|Now1], Late = Late1 ; Now = Now1, Late = [W|Late1] ), ir_warn_split(Ws, Now1, Late1).
ir_warn_at_once(w(fmt(_, _, W), _, _)) :- compound(W), functor(W, F, _), sub_atom(F, 0, _, _, fort_), !, fail.   % a size's warning, held to the body's end (1.6.110)
ir_warn_at_once(w(W, _, _)) :- functor(W, F, _), memberchk(F, [abs_unsigned, abs_small, abs_kind, sizeof_ptr_div, sizeof_arr_div, lnot, dangling_else, switch_bool, switch_overflow, switch_not_enum, switch_missing, str_cmp, ptr_distinct, extern_init, no_declaration, braced_scalar, many_braces, reorder_init, fattr_unused, deprecated, strncat_size, init_over, enum_cmp, fmt, prec_bit, prec_shift, excess_elements, string_too_long, ptr_warn, ptr_int_cmp, ptr_null_char, unused_cmp, unused_voidptr, overflow, shift_result, lit_conv, lit_range, bitfield_trunc, bitfield_one, logic_const, self_cmp, null_cmp, ptr_bool, sizeof_arr, lit_mag, str_plus, int_to_ptr, ptr_to_int, assign_cond, empty_body]), !.
ir_warn_at_once(w(const_conv(_, _, _, _, now), _, _)).
ir_warn_at_once(w(noted(W, _), P, L)) :- ir_warn_at_once(w(W, P, L)).
ir_warn_at_once(w(bfi(W), P, L)) :- ir_warn_at_once(w(W, P, L)).   % an initializer's bit-field truncation (1.6.119, ir_bitfield_warn/4)
ir_warn_at_once(w(ca_done(W), P, L)) :- ir_warn_at_once(w(W, P, L)).   % a sealed conversion warning (1.6.113, ir_ca_seal/2)
ir_warn_at_once(w(mb(_, W), P, L)) :- !, ir_warn_at_once(w(W, P, L)).   % a value thrown away, with its token (1.6.115, ir_paren_pair_at/3)
ir_warn_at_once(w(pc(W, _), P, L)) :- ir_warn_at_once(w(W, P, L)).   % one of a comparison's two candidates (1.6.112, ir_paren_pair/2)   % a value of the target's width that its sign changes, `200' for a signed char (ir_const_conv/4)
%% THE CONVERSION WARNINGS OF A FULL EXPRESSION IN CLANG'S ORDER (1.6.112; Sema's CheckCompletedExpr, whose
%% AnalyzeImplicitConversions takes a work list: a node's own warning, then its operands from the RIGHT to the left, the last
%% one pushed taken first; a comparison's own, then its left operand's whole and its right's (AnalyzeComparison), a
%% conditional's condition's, then its arms' in their order (CheckConditionalOperator)). The warnings of a constant's
%% conversion and of a literal's, a bit-field's truncation and a comparison's range (`printf("%d %d", c > 300, c < 256)' is 256
%% first, then 300) are said after the expression's others -- those that its parse says at once and those that a path reaches
%% --, in that order. The lowering notes them in its walk's order, each node's after its operands', so that the order is the
%% walk's turned back, a comparison's and a conditional's blocks turned before it ('$ir_xroot': an expression that no other
%% holds is a root; a statement in one, GNU's statement expression, has roots of its own). They were said from the left to the
%% right
ir_ca_root(G) :- nb_setval('$ir_xroot', in), ir_warn_mark(M),
    ( catch(G, X, ( nb_setval('$ir_xroot', out), throw(X) )) -> nb_setval('$ir_xroot', out), ir_ca_full(M) ; nb_setval('$ir_xroot', out), fail ).
ir_ca_full(M) :- ir_ca_take(M, Fwd, Old), !, ir_ca_split(Fwd, N, C), reverse(C, RC), append(N, RC, Fwd1), ir_ca_seal(Fwd1, Fwd2), ir_ca_put(Fwd2, Old).
ir_ca_full(M) :- ir_ca_seal_from(M).
%% ... AND A STATEMENT'S ROOTS IN AN EXPRESSION KEEP THEIR ORDER (1.6.113; clang checks each full expression when it is complete, a
%% statement expression's own before the expression that holds it): a root that ends while an outer one holds the statement
%% ('$ir_ca_nest', counted by ir_stmt/1) seals its conversion warnings, w(ca_done(W), P, L), which the outer root's split leaves where
%% they stand, before its own; the outermost unseals them. `f(({ char k = 0; int r = k > 300; r; }), s == 70000)' says 300 first, as
%% clang does; the outer root turned the inner one's warnings back with its own, 70000 first
ir_ca_seal(Fwd1, Fwd2) :- ( nb_current('$ir_ca_nest', K), integer(K), K > 0 -> maplist(ir_ca_done, Fwd1, Fwd2) ; maplist(ir_ca_undone, Fwd1, Fwd2) ).
ir_ca_done(W, w(ca_done(X), P, L)) :- ir_ca_warn(W), !, W = w(X, P, L).
ir_ca_done(W, W).
ir_ca_undone(w(ca_done(X), P, L), w(X, P, L)) :- !.
ir_ca_undone(W, W).
ir_ca_seal_from(M) :- nb_current('$ir_warnings', Ws), length(Ws, N), K is N - M, K > 0, !, length(New, K), append(New, Old, Ws), reverse(New, Fwd), ir_ca_seal(Fwd, Fwd2), ir_ca_put(Fwd2, Old).
ir_ca_seal_from(_).
%% ... Ms = [M0, M1, ..., Mk]: the blocks [Mi, Mi+1) and the last one from Mk; their conversion warnings put in the blocks'
%% reverse order, the last one's after them where a comparison's own warning is (keep) or before them (rev)
ir_ca_blocks(Ms, How) :- Ms = [M0|_], ir_ca_take(M0, Fwd, Old), !, ir_ca_cut(Ms, Fwd, Segs), maplist(ir_ca_split, Segs, Ns, Cs), append(Ns, N),
    ( How == keep -> append(Cs0, [CT], Cs), reverse(Cs0, RC0), append(RC0, [CT], Cs1) ; reverse(Cs, Cs1) ), append(Cs1, C), append(N, C, Fwd1), ir_ca_put(Fwd1, Old).
ir_ca_blocks(_, _).
%% ... AN ASSIGNMENT'S LEFT OPERAND FIRST (1.6.121; clang's AnalyzeAssignment takes the left operand's whole, then the right one's,
%% the conversion to the left's type its first node): the walk's blocks -- the right operand's, the left's, the assignment's own --
%% put as right, own, left, which the root turns back; `arr[b.c = 300] = 400;' said 400 first
ir_ca_assign(Ms) :- Ms = [M0|_], ir_ca_take(M0, Fwd, Old), !, ir_ca_cut(Ms, Fwd, [A, B, C]), maplist(ir_ca_split, [A, B, C], Ns, [CA, CB, CC]),
    append(Ns, N), append([N, CA, CC, CB], Fwd1), ir_ca_put(Fwd1, Old).
ir_ca_assign(_).
ir_ca_take(M, Fwd, Old) :- nb_current('$ir_warnings', Ws), length(Ws, N), K is N - M, K > 1, length(New, K), append(New, Old, Ws), reverse(New, Fwd).
ir_ca_put(Fwd, Old) :- reverse(Fwd, New), append(New, Old, Ws), nb_setval('$ir_warnings', Ws).
ir_ca_cut([_], Fwd, [Fwd]) :- !.
ir_ca_cut([A, B|Ms], Fwd, [S|Ss]) :- K is B - A, length(S, K), append(S, R, Fwd), ir_ca_cut([B|Ms], R, Ss).
ir_ca_split([], [], []).
ir_ca_split([W|Ws], N, C) :- ( ir_ca_warn(W) -> C = [W|C1], N = N1 ; N = [W|N1], C = C1 ), ir_ca_split(Ws, N1, C1).
ir_ca_warn(w(noted(W, _), P, L)) :- !, ir_ca_warn(w(W, P, L)).
ir_ca_warn(w(W, _, _)) :- functor(W, F, _), memberchk(F, [range_cmp, const_conv, lit_conv, lit_range, bitfield_trunc, bitfield_one]).
ir_string_cut(S, S0, S1) :- length(S, L), length(S0, L0), L0 < L, !, S1 = S0.   % the characters that the bound held, where C's warning dropped the rest
ir_string_cut(S, _, S).
%% AN ARRAY'S DESIGNATOR NAMES ONE OF ITS ELEMENTS (C17 6.7.9/6, a constraint; 0.302): `[K]' is an integer constant expression,
%% folded wherever it is written -- `[1 + 1] = 5' took the cursor's place, the item put where no designator stood -- and an
%% index past the bound, or below zero, is refused in clang's words
ir_at_index(T1, E, K) :-
    ( catch(ccl_const_eval(E, K0), _, fail), integer(K0) -> K = K0 ; ir_fail(designator(E)) ),
    (   K < 0 -> ir_init_refuse(designator_negative(K))
    ;   T1 = arr(NE, _), ir_arr_count(NE, N), K >= N -> ir_init_refuse(designator_bounds(K, N))
    ;   true ).
ir_init_chars([], _, _, _).
ir_init_chars([C|Cs], EL, Addr, I) :- ir_fresh(P), ir_ins([P, ' = getelementptr inbounds ', EL, ', ptr ', Addr, ', i64 ', I]), ir_ins(['store ', EL, ' ', C, ', ptr ', P]), I1 is I + 1, ir_init_chars(Cs, EL, Addr, I1).
ir_init_items([], _, _, _).
%% A UNION TAKES ONE ITEM BY ITS PLACE, ITS FIRST MEMBER's (C17 6.7.9/17; 0.302): an item with no designator after the first
%% is excess (ir_init_refuse/1) -- `union u x = {1, 2}' stored the 2 into the second member over the first
ir_init_items([item([], _)|_], _, T, I) :- I > 0, ccl_resolve_type(T, base(_, [union(_, _)])), !, ir_init_excess(excess_elements(union)).
%% BRACE ELISION ([dcl.init.aggr]/15, and C's own rule): a STRUCT member that is an ARRAY, given an item
%% that is no braced list of its own, takes as many of the items that FOLLOW as it has elements --
%% `struct S { int a[4]; } s = {1, 2, 3, 4}' in C, and every `std::array<T, N>' in C++, which libc++
%% writes as exactly one such member. The guard is that MORE ITEMS THAN MEMBERS remain, which is what
%% tells this from an array member given a whole array VALUE, where its bytes are meant. AN ARRAY MEMBER WHOSE ELEMENTS
%% ARE RECORDS OR ARRAYS, given a scalar (0.285; C17 6.7.9/20), takes the items that its elements need, each element in
%% turn (ccl_elide_elems/5): `struct S { struct P a[2]; int n; } s = {0};' reached LLVM as `sext i32 0 to [2 x
%% %struct.P]', and `struct U { int m[2][2]; int k; } u = {1, 2, 3, 4, 5};' was refused, `initializer(2, ...)': the rule
%% below gave m two of the items, and three were left for k
ir_init_items([item([], V)|Is], Addr, T, I) :- V \= init(_),
    ccl_resolve_type(T, T1), T1 = base(_, _), ccl_members_of(T1, Ms), I1 is I + 1,
    ccl_nth(I1, Ms, member(MT, _, _)), ccl_resolve_type(MT, arr(B, ET)), catch(ccl_const_eval(B, K), _, fail), K >= 1,
    ccl_elem_elided(ET, V), !,
    ccl_elide_elems(K, ET, [item([], V)|Is], Sub, Rest),
    ir_elided_walk(Is, ir_init_slot(Addr, T1, I, [], init(Sub))), ir_init_items(Rest, Addr, T, I1).
ir_init_items([item([], V)|Is], Addr, T, I) :- V \= init(_),
    ccl_resolve_type(T, T1), T1 = base(_, _), ccl_members_of(T1, Ms), I1 is I + 1,
    ccl_nth(I1, Ms, member(MT, _, _)), ccl_resolve_type(MT, arr(B, ET)), catch(ccl_const_eval(B, K), _, fail), K >= 1,
    ( K > 1, length(Ms, NM), length(Is, NI), NI > NM - I1 -> true ; ccl_elided_item(V, ET) ), !,   % ... or the item is a SCALAR for an array of scalars, never the array's value (0.164)
    K1 is K - 1, ir_elide_take(K1, Is, More, Rest),
    findall(item([], W), member(W, [V|More]), Sub),
    ir_with_flag('$ir_elided', yes, ir_init_slot(Addr, T1, I, [], init(Sub))), ir_init_items(Rest, Addr, T, I1).
ir_init_items([item(Ds, V)|Is], Addr, T, I) :- V \= init(_),   % ... and a STRUCT OR UNION member given a scalar or a string (0.194): the items its members need (ccl_elide_record/4),
    ccl_resolve_type(T, T1), T1 = base(_, _), ccl_members_of(T1, Ms), ir_elide_at(Ds, T1, I, I0), I1 is I0 + 1,   % its own designator too (6.7.9/17)
    ccl_nth(I1, Ms, member(MT, _, _)), ccl_record_elided(MT, V), !,
    ccl_elide_record(MT, [item([], V)|Is], Sub, Rest),
    ir_elided_walk(Is, ir_init_slot(Addr, T1, I0, [], init(Sub))), ir_init_items(Rest, Addr, T, I1).
ir_init_items([item(Ds, V)|Is], Addr, T, I) :- V \= init(_),   % ... and an ARRAY's element that is a record or an array (0.194): `int a[2][2] = {1, 2, 3, 4};' (ccl_elem_elided/2)
    ccl_resolve_type(T, T1), T1 = arr(_, El), ir_elide_at(Ds, T1, I, I0), ccl_elem_elided(El, V), !,
    ccl_elide_one(El, V, Is, W, Rest), ir_elided_walk(Is, ir_init_slot(Addr, T1, I0, [], W)), I1 is I0 + 1, ir_init_items(Rest, Addr, T, I1).
ir_init_items([item(Ds, V)|Is], Addr, T, I) :-
    ccl_resolve_type(T, T1),
    (   Ds = [at(X)|Rest] -> ir_at_index(T1, X, I0), Ds1 = Rest   % any constant expression, within the bounds (0.302, ir_at_index/3)
    ;   Ds = [field(_)|_], ccl_init_route(T1, Ds, [field(F)|Rest]) -> ir_member_index(T1, F, I0, _), Ds1 = Rest, ir_reorder_warn(T1, F, I0, I)   % through an anonymous member (0.108); C++'s order (1.6.122)
    ;   I0 = I, Ds1 = [] ),
    ir_init_slot(Addr, T1, I0, Ds1, V), I1 is I0 + 1, ir_init_items(Is, Addr, T, I1).
%% the position an item begins at: the next one, or the one its single designator names (`[1] = 7, 8, 9', `.q = 1, 2')
%% C++: DESIGNATORS OUT OF THE DECLARATION'S ORDER (1.6.122; [dcl.init.aggr]/3.1, clang's ext_designated_init_reordered in
%% CheckDesignatedInitializer): a designator that names a member before the one initialized last is `ISO C++ requires field
%% designators to be specified in declaration order; field 'two' will be initialized after field 'one' [-Wreorder-init-list]',
%% with the note of the earlier item, said at once, an outer list's before its item's own list's; C takes any order. It said none
ir_reorder_warn(T1, F, I0, I) :- ( ccl_lang(cpp), catch(ccl_members_of(T1, Ms), _, fail) -> ir_reorder_warn_(Ms, F, I0, I) ; true ).
ir_reorder_warn_(Ms, F, I0, I) :- ( ccl_lang(cpp), integer(I0), integer(I), I0 < I - 1, ccl_nth(I, Ms, member(_, Prev, _)), atom(Prev), atom(F) -> ir_warn(reorder_init(Prev, F)) ; true ).
%% ... a global's list, before it is made positional (ccl_init_norm/3)
ir_reorder_list(T1, Items) :- ( ccl_lang(cpp), catch(ccl_members_of(T1, Ms), _, fail) -> ir_reorder_walk(Items, Ms, 0) ; true ).
ir_reorder_walk([], _, _).
ir_reorder_walk([item(Ds, _)|Is], Ms, I) :- ( Ds = [field(F)|_], catch(ir_member_index_(Ms, F, 0, I0, _), _, fail) -> ir_reorder_warn_(Ms, F, I0, I), I1 is I0 + 1 ; I1 is I + 1 ), ir_reorder_walk(Is, Ms, I1).
ir_elide_at([], _, I, I) :- !.
ir_elide_at([at(X)], T1, _, K) :- T1 = arr(_, _), !, ir_at_index(T1, X, K).
ir_elide_at([field(F)], T, _, I0) :- T = base(_, _), ccl_members_of(T, Ms), ccl_member_pos(Ms, F, 0, I0), !.
ir_elide_take(0, Is, [], Is) :- !.
ir_elide_take(_, [], [], []) :- !.
ir_elide_take(K, [item(_, W)|Is], [W|More], Rest) :- K1 is K - 1, ir_elide_take(K1, Is, More, Rest).
ir_init_slot(Addr, arr(NE, El), I, Ds, V) :- !,
    ( ir_arr_count(NE, K), I >= K -> ir_init_excess(excess_elements(array)) ; true ),   % an element past the bound (0.302): it was written past the array
    ir_type(El, LL), ir_fresh(P), ir_ins([P, ' = getelementptr inbounds ', LL, ', ptr ', Addr, ', i64 ', I]),
    ( nb_current('$ir_char_list', yes), Ds == [], V \= init(_), ir_char_item_ok(El, V) -> ir_with_flag('$ir_quiet', yes, ir_init_as(element, ir_init_sub(P, El, Ds, V))) ; ir_init_as(element, ir_init_sub(P, El, Ds, V)) ).
ir_init_slot(Addr, ST, I, Ds, V) :-
    ( ccl_members_of(ST, Ms) -> true ; Ms = [] ), I1 is I + 1,
    (   ccl_nth(I1, Ms, member(_, N, _)) -> true
    ;   Ms \== [] -> ( ccl_resolve_type(ST, base(_, [union(_, _)])) -> RK = union ; RK = struct ), ir_init_excess(excess_elements(RK))   % a member past the last (0.302)
    ;   ir_fail(initializer(I, ST)) ),   % which TYPE has no such member: `initializer(0)' alone named nothing
    ir_member_slot(Addr, ST, N, Slot, MT), ir_with_flag('$ir_bf_name', item(N, I), ir_init_as(member, ir_init_sub(Slot, MT, Ds, V))).   % the member's name and its place, for a one-bit field's word (1.6.121)   % the SLOT's type (0.203): a packed member's carries the alignment of its place, ualign(K), and a volatile object's member is volatile
%% A REFERENCE MEMBER OF AN AGGREGATE BINDS ITS ITEM (0.121; [dcl.init.aggr]/4.2, [dcl.init.ref]): the slot holds the item's ADDRESS, as a constructor's member initializer stores it (ir_bind_ref); the item
%% was loaded and converted to a pointer, an inttoptr of a struct. libc++ 18's `__value_visitor<_Visitor>{std::forward<_Visitor>(__visitor)}' of std::visit has `_Visitor &&' as its one member.
%% The item a CLOSURE gives its reference member is the captured object's address already (cpp_closure_value, `[&x]' and `[this]'): a pointer to the referent, stored as it is.
%% ... A CAPTURED REFERENCE's too (0.227): `addr(id(a))' of a reference `a' is a pointer to its referent, its pointee read through
%% the reference -- compared as `ref(arr(...))' with the member's `arr(...)', the capture of libc++ 22's `emplace_back' lambda
%% (`[&] { __emplace_back_assume_capacity(std::forward<_Args>(__args)...); }' over `const char (&)[6]') was bound to a temporary
%% holding the address, and the string was made from the temporary's bytes
ir_init_sub(P, T, [], V) :- ( T = ref(_, R) ; T = rref(_, R) ), V \= init(_), \+ ir_address_item(V, R), !, ir_bind_into(P, T, V).
ir_init_sub(P, T, [], V) :- !, ( nonvar(V), V = init([item([], X)]), X \= init(_), ir_braced_scalar(T) -> ir_warn(braced_scalar) ; true ), ir_init(P, T, V).   % braces around a scalar sub-object's item (1.6.122, ir_gbraced/3)
ir_init_sub(P, T, Ds, V) :- ir_init_items([item(Ds, V)], P, T, 0).
ir_address_item(V, R) :- catch(ccl_type_of(V, VT), _, fail), ccl_resolve_type(VT, ptr(_, E0)), ccl_unref(E0, E), ccl_type_canon(E, K), ccl_type_canon(R, K1), ir_canon_core(K, U), ir_canon_core(K1, U1), U == U1.
ir_canon_core(base(_, S), base([], S)) :- !.
ir_canon_core(ptr(K), ptr(K1)) :- !, ir_canon_core(K, K1).
ir_canon_core(K, K).

%% ---- statements ---------------------------------------------------------------------------
ir_stmts([]).
ir_stmts([S|Ss]) :- ir_stmt(S), ( Ss = [_|_], \+ nb_current('$ir_unreached', yes), catch(ir_ends(S), _, fail) -> ir_stmts_unreached(Ss) ; ir_stmts(Ss) ).
%% the statements after one that ends its path, up to a label (ir_warn/1)
ir_stmts_unreached([]).
ir_stmts_unreached([S|Ss]) :- ( ir_reached_label(S) -> ir_stmts([S|Ss]) ; ir_in_unreached(ir_stmt(S)), ir_stmts_unreached(Ss) ).
%% a case's label, a label whose address the function takes, and one that a goto at or before its line names; a label that only
%% a later goto names is reached from no path before it
ir_reached_label(S) :- ( S = case(_, _, _) ; S = default(_, _) ), !.
ir_reached_label(label(Ln, N, _)) :- ( nb_current('$ir_addr_labels', As), memberchk(N, As) ; nb_current('$ir_gotos', Gs), member(N-GL, Gs), integer(GL), integer(Ln), GL =< Ln
    ; nb_current('$ir_reach_labels', Rs), memberchk(N, Rs) ), !.   % ... or a later one that a reached path takes (1.6.116, ir_gr_labels/2)
ir_labeled(S) :- ( S = label(_, _, _) ; S = case(_, _, _) ; S = default(_, _) ), !.
%% THE LABELS THAT A REACHED GOTO NAMES (1.6.116; clang's CFG, whose label is reached where a reached goto jumps): a walk of the body
%% in its order, a statement reached where the one before it does not end its path or a label of the set or a case stands before
%% it, the targets of the reached gotos added until the set holds; `again:' after a return, which only `goto again;' in the reached
%% block of a later label names, said none of its block's late words. A function with no goto asks nothing
ir_gr_labels(_, []) :- !, nb_setval('$ir_reach_labels', []).
ir_gr_labels(Body, _) :- ( nb_current('$ir_addr_labels', As0), is_list(As0) -> As = As0 ; As = [] ), ( catch(ir_gr_fix(Body, As, R), _, fail) -> true ; R = [] ), nb_setval('$ir_reach_labels', R).
ir_gr_fix(Body, R0, R) :- ir_gr_walk(Body, R0, yes, _, [], G), append(R0, G, R1a), sort(R1a, R1), sort(R0, R0s), ( R1 == R0s -> R = R1 ; ir_gr_fix(Body, R1, R) ).
ir_gr_walk(V, _, In, In, G, G) :- \+ compound(V), !.
ir_gr_walk(block(Is), R, In, Out, G0, G) :- is_list(Is), !, ir_gr_list(Is, R, In, Out, G0, G).
ir_gr_walk(label(_, N, S), R, In, Out, G0, G) :- !, ( ( In == yes ; memberchk(N, R) ) -> In1 = yes ; In1 = no ), ir_gr_walk(S, R, In1, Out, G0, G).
ir_gr_walk(goto(_, N), _, In, no, G0, G) :- !, ( In == yes -> G = [N|G0] ; G = G0 ).
ir_gr_walk(case(_, _, S), R, _, Out, G0, G) :- !, ir_gr_walk(S, R, yes, Out, G0, G).
ir_gr_walk(default(_, S), R, _, Out, G0, G) :- !, ir_gr_walk(S, R, yes, Out, G0, G).
ir_gr_walk(S, R, In, Out, G0, G) :- S =.. [_|As], ir_gr_args(As, R, In, G0, G), ( catch(ir_ends(S), _, fail) -> Out = no ; Out = In ).
ir_gr_list([], _, In, In, G, G).
ir_gr_list([S|Ss], R, In, Out, G0, G) :- ir_gr_walk(S, R, In, Mid, G0, G1), ir_gr_list(Ss, R, Mid, Out, G1, G).
ir_gr_args([], _, _, G, G).
ir_gr_args([A|As], R, In, G0, G) :- ( is_list(A) -> ir_gr_list(A, R, In, _, G0, G1) ; ir_gr_walk(A, R, In, _, G0, G1) ), ir_gr_args(As, R, In, G1, G).
ir_in_unreached(G) :- ( nb_current('$ir_unreached', U0) -> true ; U0 = no ), nb_setval('$ir_unreached', yes), ( call(G) -> nb_setval('$ir_unreached', U0) ; nb_setval('$ir_unreached', U0), fail ).
%% G under '$ir_unreached' where C, a constant, is zero (Side zero) or not (nonzero); a statement that holds a label is reached
ir_dead_when(C, Side, G) :- C \== none, catch(ccl_const_eval(C, V), _, fail), integer(V), ( Side == zero -> V =:= 0 ; V =\= 0 ),
    \+ ( G = ir_stmt(S), ir_sub_stmt(X, S), ir_labeled(X) ), !, ir_in_unreached(G).
ir_dead_when(_, _, G) :- call(G).
%% A STATEMENT THAT ENDS ITS PATH BY CLANG'S RULES: a return, a jump, a call of a function declared not to return (the safe part's
%% own, '$ck_noreturn_fns', aside), an `if' whose branches end so or whose constant condition takes one that does, a block one
%% of whose statements ends so with no label after it, a loop that never ends and a switch that ends (ck_cl_ends/1)
ir_ends(return(_)) :- !.
ir_ends(return(_, _)) :- !.
ir_ends(break(_)) :- !.
ir_ends(continue(_)) :- !.
ir_ends(goto(_, _)) :- !.
ir_ends(igoto(_, _)) :- !.
ir_ends(expr(_, E)) :- !, ir_clang_rules(ck_noreturn_call(E)).
ir_ends(block(Is)) :- !, append(_, [S|After], Is), ir_ends(S), \+ ( member(X, After), ir_labeled(X) ), !.
ir_ends(if(_, C, T, E)) :- !, ( catch(ccl_const_eval(C, V), _, fail), integer(V) -> ( V =\= 0 -> ir_ends(T) ; ir_ends(E) ) ; ir_ends(T), ir_ends(E) ).
ir_ends(label(_, _, S)) :- !, ir_ends(S).
ir_ends(S) :- ( S = while(_, _, _) ; S = do(_, _, _) ; S = for(_, _, _, _, _) ; S = switch(_, _, _) ), ir_clang_rules(ck_cl_ends(S)).
ir_clang_rules(G) :- ( nb_current('$ck_noreturn_fns', Fs) -> true ; Fs = [] ), nb_setval('$ck_noreturn_fns', []), ( catch(G, _, fail) -> R = yes ; R = no ), nb_setval('$ck_noreturn_fns', Fs), R == yes.
%% THE STATEMENT'S ANCHOR (-g, 0.161): what its column is found by (ir_stmt_anchor/2, ir_line/1), set before it is lowered
ir_stmt(S) :- nb_current('$ir_xroot', in), !, nb_setval('$ir_xroot', out), ( nb_current('$ir_ca_nest', K0), integer(K0) -> true ; K0 = 0 ), K1 is K0 + 1, nb_setval('$ir_ca_nest', K1),
    ( catch(ir_stmt(S), X, ( nb_setval('$ir_xroot', in), nb_setval('$ir_ca_nest', K0), throw(X) )) -> nb_setval('$ir_xroot', in), nb_setval('$ir_ca_nest', K0) ; nb_setval('$ir_xroot', in), nb_setval('$ir_ca_nest', K0), fail ).   % a statement in an expression: its own full expressions (1.6.112)
ir_stmt(S) :- ( nb_current('$ir_dbg_sp', sp(_, _)) -> ( ir_stmt_anchor(S, A) -> nb_setval('$ir_anchor', A) ; nb_setval('$ir_anchor', none) ) ; true ),
    (   nb_current('$ir_xcols', on)                                      % -g: the statement's expressions aligned with its text (0.242)
    ->  ir_xstmt_frame(S, F), nb_getval('$ir_xstack', St0), nb_setval('$ir_xstack', [F|St0]),
        ( ir_stmt_(S) -> nb_setval('$ir_xstack', St0) ; nb_setval('$ir_xstack', St0), fail )
    ;   ir_stmt_(S) ).
ir_stmt_(block(Is)) :- !, ir_dbg_block_enter(Is), ir_env_push, ir_xblock_begin(K), ir_stmts(Is), ir_xblock_end(K, Is), ir_run_defers(1), ir_env_pop, ir_dbg_block_leave.
ir_stmt_('$splice'(Is)) :- !, ir_stmts(Is).
ir_stmt_(declaration(_, _, Base, _)) :- \+ ccl_lang(cpp), ir_member_nothing(Base), fail.   % C's members that declare nothing (1.6.123)
ir_stmt_(declaration(L, Sto, Base, Vs)) :- \+ ccl_lang(cpp), ( Sto == static -> Mode = init ; Mode = noinit ), ir_dep_at(L, ir_dep_decl(Base, Vs, Mode)), fail.   % the deprecated names of a declaration (1.6.125)
ir_stmt_(typedef(L, Vs)) :- \+ ccl_lang(cpp), ir_dep_at(L, ir_dep_block_typedef(Vs)), fail.
ir_stmt_(declare(L, B)) :- \+ ccl_lang(cpp), ir_dep_at(L, ir_dep_decl(B, [], noinit)), fail.
ir_stmt_(static_assert(L, E, _)) :- \+ ccl_lang(cpp), ir_dep_at(L, ir_dep_expr(E)), fail.
ir_stmt_(case(L, E, _)) :- \+ ccl_lang(cpp), ir_dep_at(L, ir_dep_case(E)), fail.
ir_stmt_(declaration(L, Sto, Base, Vs)) :- !, ( integer(L), L > 0 -> ir_line(L) ; true ), ir_decl_lines_note('$ir_ldecl', Vs, L), ir_incomplete_vars(Vs, Sto, local), ( Sto == static -> ir_static_locals(Vs) ; ir_locals(Vs, Sto), ir_array_defers(Vs, Sto), ir_dep_inits(Vs) ), ir_note_local_traps(Vs), ir_fmt_strs_local(Vs, L), ir_cobj_local(Vs, Sto),   % the line of a declaration too: its initializer's calls are its own (0.128, -g)
    ccl_note_block_constants(Base, Vs).   % a C23 `constexpr' local is a constant of its block (0.195)
ir_stmt_(typedef(_, Vs)) :- !, ( ccl_lang(c) -> ccl_block_typedefs(Vs) ; true ).   % a C block's typedef is its block's (1.6.2)
ir_stmt_(declare(L, B)) :- !, ( ccl_lang(cpp) -> true ; ir_member_nothing(B) ), ( ir_declares_nothing(B) -> ir_warn_at(L, no_declaration) ; true ).
ir_stmt_(directive(_, _)) :- !.
ir_stmt_(include(_, _, _)) :- !.
ir_stmt_(static_assert(_, _, _)) :- !.
ir_stmt_(expr(_, bind_ref(Slot, V))) :- !, ir_bind_ref(Slot, V).      % a reference member bound in a constructor
ir_stmt_(empty) :- !.
ir_stmt_(ifce(_, _, RT)) :- !, ir_stmt(RT).                                              % `if consteval': the run-time branch (0.108)
%% A STATEMENT'S TEMPORARY GIVEN ITS VALUE BY A CALL THAT RETURNS THROUGH THE HIDDEN POINTER is constructed in place
%% (0.192): the desugaring declares a temporary of a class with a destructor by the statement and gives it its value
%% by `$tmp = f()' (cpp_temp_call: `ha()(5)'); copied bitwise from the call's own slot, a class that holds its own
%% address -- a std::function's small buffer -- pointed into that slot, and its destructor freed the stack.
ir_stmt_(expr(L, assign('=', id(N), R))) :- atom(N), sub_atom(N, 0, 4, _, '$tmp'), ir_lookup(N, loc(Addr, T0)), T0 \= ref(_, _), T0 \= rref(_, _),
    ccl_resolve_type(T0, T), ir_sret_call(R, T), !, ir_line(L),
    nb_setval('$ir_sret_into', Addr), ir_expr(R, _, _, _), nb_setval('$ir_sret_into', none).
ir_stmt_(expr(L, E)) :- !, ir_line(L), ir_expr(E, _, _), ir_unused_warn_at(L, E).
%% C++20 COROUTINES (0.108), LLVM's switch-resumed lowering: the desugaring makes the body a skeleton of these nodes
%% -- the promise declared, `coro_begin' (the frame allocated through operator new and begun over the promise),
%% `coro_ret' (the return object kept for the ramp), the initial await, `coro_body' (the user's body, whose
%% co_return is `coro_return': its scopes' defers run, then the final await), the final await and `coro_done'
%% (every defer run, the frame freed, the ramp's return). A suspension is `coro_suspend': coro.save, the awaiter's
%% await_suspend (void: suspend; bool: suspend when true; a handle: resume that coroutine), coro.suspend and the
%% switch -- resumed goes on, destroyed runs every defer and frees the frame, suspended returns from the ramp.
%% CoroSplit (in every pipeline, default<O0> included) cuts the function at the suspensions.
ir_stmt_(coro_begin(L, P, A, F)) :- !, ir_line(L), ir_lookup(P, loc(Addr, _)), ir_coro_decls,
    ir_fresh(Id), ir_ins([Id, ' = call token @llvm.coro.id(i32 16, ptr ', Addr, ', ptr null, ptr null)']),
    ir_expr(A, M, _, _),   % THE STATE'S ALLOCATION FUNCTION (0.202): the promise's or the global one, over `coro_size' (`_Znwm' alone before)
    (   F == none -> true   % ... and where the promise asks it, null answered by the ramp's return of `get_return_object_on_allocation_failure()'
    ;   ir_fresh(Nz), ir_ins([Nz, ' = icmp eq ptr ', M, ', null']), ir_label(LF), ir_label(LOK), ir_end(['br i1 ', Nz, ', label %', LF, ', label %', LOK]),
        ir_block(LF), ir_stmt(F), ir_block(LOK) ),
    ir_fresh(H), ir_ins([H, ' = call ptr @llvm.coro.begin(token ', Id, ', ptr ', M, ')']),
    ir_label(Clean), ir_label(Susp), nb_setval('$ir_coro', coro(Id, H, Clean, Susp, none, 0, none)).
ir_stmt_(coro_ret(L, E)) :- !, ir_line(L), ir_expr(E, V, T, LL), ir_fresh(Tmp), ir_alloca_outside(Tmp, LL, 16), ir_ins(['store ', LL, ' ', V, ', ptr ', Tmp]),   % THE RETURN OBJECT IS NEVER IN THE FRAME (0.136): the ramp reads it after an eager coroutine has freed its frame; LLVM kept it out by its own choice (the read lies past coro.end), and the mark makes it a rule
    nb_getval('$ir_coro', coro(Id, H, C, S, F, D, _)), nb_setval('$ir_coro', coro(Id, H, C, S, F, D, slot(Tmp, T, LL))).
ir_stmt_(coro_body(L, S)) :- !, ir_line(L), ir_label(Fin), ir_depth(D),
    nb_getval('$ir_coro', coro(Id, H, C, Su, _, _, R)), nb_setval('$ir_coro', coro(Id, H, C, Su, Fin, D, R)),
    ir_stmt(S), ir_block(Fin).
ir_stmt_(coro_return(L)) :- !, ir_line(L), nb_getval('$ir_coro', coro(_, _, _, _, Fin, D0, _)), ir_depth(D), K is D - D0, ir_run_defers(K), ir_end(['br label %', Fin]).
ir_stmt_(coro_suspend(L, Kind, E, SK)) :- !, ir_line(L), nb_getval('$ir_coro', coro(_, H, Clean, Susp, _, _, _)),
    ir_fresh(Sv), ir_ins([Sv, ' = call token @llvm.coro.save(ptr ', H, ')']),
    ir_label(Resume), ir_label(Destroy),
    (   SK == bool -> ir_cond(E, Cn), ir_label(SL), ir_end(['br i1 ', Cn, ', label %', SL, ', label %', Resume]), ir_block(SL)
    ;   SK == handle -> ir_expr(E, V, _, LL), ir_fresh(Pt), ir_ins([Pt, ' = extractvalue ', LL, ' ', V, ', 0']), ir_ins(['call void @llvm.coro.resume(ptr ', Pt, ')'])
    ;   ir_expr(E, _, _, _) ),
    ( Kind == final -> Fl = true, ir_label(R0) ; Fl = false, R0 = Resume ),
    ir_fresh(Sw), ir_ins([Sw, ' = call i8 @llvm.coro.suspend(token ', Sv, ', i1 ', Fl, ')']),
    ir_end(['switch i8 ', Sw, ', label %', Susp, ' [i8 0, label %', R0, ' i8 1, label %', Destroy, ']']),
    ir_block(Destroy), ir_run_defers(all), ir_end(['br label %', Clean]),
    ( Kind == final -> ir_block(R0), ir_end(['unreachable']) ; true ),
    ir_block(Resume).
ir_stmt_(coro_done(L, D)) :- !, ir_line(L), nb_getval('$ir_coro', coro(Id, H, Clean, Susp, _, _, R)),
    ir_run_defers(all), ir_end(['br label %', Clean]),
    ir_block(Clean), ir_fresh(M), ir_ins([M, ' = call ptr @llvm.coro.free(token ', Id, ', ptr ', H, ')']),
    ir_fresh(Nz), ir_ins([Nz, ' = icmp ne ptr ', M, ', null']), ir_label(Fr), ir_end(['br i1 ', Nz, ', label %', Fr, ', label %', Susp]),
    ir_block(Fr), nb_setval('$ir_coro_mem', M), ir_expr(D, _, _, _), ir_end(['br label %', Susp]),   % its deallocation function over `coro_mem' (0.202; `_ZdlPv' before)
    ir_block(Susp), ir_coro_end_type(ET), ( ET == void -> ir_ins(['call void @llvm.coro.end(ptr ', H, ', i1 false, token none)']) ; ir_fresh(En), ir_ins([En, ' = call i1 @llvm.coro.end(ptr ', H, ', i1 false, token none)']) ),
    nb_getval('$ir_defers', D0), nb_setval('$ir_defers', [[]]),
    ( R = slot(_, _, _) -> ir_stmt(return(L, coro_retval)) ; ir_stmt(return(L)) ),
    nb_setval('$ir_defers', D0).
ir_stmt_(assume(L, E)) :- !, ir_line(L), ir_cond(E, C), ir_note_extern('llvm.assume', raw('declare void @llvm.assume(i1)')), ir_ins(['call void @llvm.assume(i1 ', C, ')']).   % C++23's [[assume(e)]]: told to LLVM as its own intrinsic
%% AN OBJECT THAT ITS SCOPE DROPS IS NOTED WITH ITS PLACE (0.287): the reader's defer marked `'$autodrop'(V)' over `D(&V)'
%% (ccl_autodrop_decl/2) names the object, the innermost one of its name here; `'$ir_autodrops'' keeps the place with the
%% drop for the function, and an assignment over the object asks it (ir_autodropped/2). The check takes such an
%% assignment over a live object since it is dropped first (ck_fill/7), so a marked defer that is not noted would be a
%% leak with no message: one whose body has another shape, or whose object no frame holds, is refused by name
ir_stmt_(defer(L, ['$autodrop'(V)], Body)) :- !, ir_line(L),
    (   Body = block([expr(_, call(id(D), [addr(id(V))]))]), atom(V), atom(D), nb_getval('$ir_env', E), ir_in_frames(E, V, loc(Addr, _))
    ->  nb_getval('$ir_autodrops', As), nb_setval('$ir_autodrops', [Addr-D|As])
    ;   ir_fail(autodrop_of(V)) ),
    ir_defer_push(Body).
ir_stmt_(defer(L, ['$cleanup'(_)], Body)) :- ccl_lang(c), !, ir_line(L), ir_defer_push('$quiet'(Body)).   % GCC's cleanup's call, which says no warning (ir_warn/1)
ir_stmt_(defer(L, _, Body)) :- !, ir_line(L), ir_defer_push(Body).
ir_stmt_('$quiet'(S)) :- !, ( nb_current('$ir_quiet', Q0) -> true ; Q0 = no ), nb_setval('$ir_quiet', yes), ( ir_stmt(S) -> nb_setval('$ir_quiet', Q0) ; nb_setval('$ir_quiet', Q0), fail ).
%% A CLEANUP THAT ONLY THE UNWINDING RUNS (0.201): the desugaring's `eh_cleanup(L, Body)', a destructor of a base or a member a
%% constructor has built (cpp_member_cleanup/4, [except.ctor]/3) -- pushed into its scope's frame as `eh_only(Body)', which a
%% landing pad runs (ir_unwind_to/3, `'$ir_unwinding'' yes) and a normal exit, a return or a goto skips (ir_run_bodies/1)
ir_stmt_(eh_cleanup(L, Body)) :- !, ir_line(L), ir_defer_push(eh_only(Body)).
%% ... AND DROPPED WHERE ITS STATEMENT ENDS (0.207): `eh_drop(L, Body)' takes that cleanup out of its frame, so a temporary of an
%% expression or a declaration statement is destroyed by the unwinding only while the statement runs (cpp_temp_scope/4), and a
%% block's frame keeps no cleanup per statement for every later landing pad to run
ir_stmt_(eh_drop(_, Body)) :- !, nb_getval('$ir_defers', [F|D]), ( ir_drop_body(F, eh_only(Body), F1) -> nb_setval('$ir_defers', [F1|D]) ; true ).
ir_stmt_(if(L, C, T, E)) :- !, ir_line(L), ir_scalar_expr(statement, C),
    ir_label(LT), ir_label(LE), ir_label(LM), ir_cond(C, CC), ir_cond_word(if, L, C), ( T == empty, E == none -> ir_kw_warn(empty_body(if), L) ; true ),
    ( E == none -> ir_end(['br i1 ', CC, ', label %', LT, ', label %', LM]) ; ir_end(['br i1 ', CC, ', label %', LT, ', label %', LE]) ),
    ir_block(LT), ir_dead_branch(C, then, T), ir_end(['br label %', LM]),
    ( E == none -> true ; ir_block(LE), ir_dead_branch(C, else, E), ir_end(['br label %', LM]) ),
    ir_block(LM), ( E == none, ir_trailing_else(T, IL), integer(IL) -> nb_getval('$ir_line', L9), nb_setval('$ir_line', IL), ir_kw_warn(dangling_else, IL), nb_setval('$ir_line', L9) ; true ).   % a dangling else, after its statement's own words, at the inner if's line (1.6.123)
ir_stmt_(while(L, C, S)) :- !, ir_line(L), ir_pos(P), ir_scalar_expr(statement, C),
    ir_label(LC), ir_label(LB), ir_label(LE), ir_block(LC), ir_cond(C, CC), ir_cond_word(while, L, C), ir_end(['br i1 ', CC, ', label %', LB, ', label %', LE]),
    ( S == empty -> ir_kw_warn(empty_body(while), L) ; true ),   % a loop's empty body, the driver's columns its rule (1.6.108)
    ir_block(LB), ir_loop_push(LE, LC), ir_dead_when(C, zero, ir_stmt(S)), ir_loop_pop, ir_pos_set(P), ir_end(['br label %', LC]), ir_block(LE).
ir_stmt_(do(L, S, C)) :- !, ir_line(L), ir_scalar_expr(statement, C),
    ir_label(LB), ir_label(LC), ir_label(LE), ir_block(LB), ir_loop_push(LE, LC), ir_stmt(S), ir_loop_pop,
    ir_block(LC), ir_cond(C, CC), ir_cond_word(do, L, C), ir_end(['br i1 ', CC, ', label %', LB, ', label %', LE]), ir_block(LE).
ir_stmt_(for_each(L, D, R, S)) :- !, ( ccl_for_each_as_for(for_each(L, D, R, S), For) -> ir_stmt(For) ; ir_fail(range_for_over_non_array) ).   % C++ (M6)
ir_stmt_(using(_, _)) :- !.
ir_stmt_(try(L, Body, Catches)) :- !, ir_try(L, Body, Catches).
ir_stmt_(eh_end_catch) :- !, ir_ins(['call void @__cxa_end_catch()']).
ir_stmt_(for(L, decl(Base, Vs), _, _, _)) :- \+ ccl_lang(cpp), ir_dep_at(L, ir_dep_decl(Base, Vs, noinit)), fail.   % the deprecated names of a for's declaration (1.6.125)
ir_stmt_(for(L, Init, C, Step, S)) :- !, ir_line(L), ir_pos(P),
    ir_env_push,
    ( Init = decl(_, Vs) -> ir_dbg_init_pos(L, Vs), ir_locals(Vs, none), ir_pos_set(P) ; Init == none -> true ; ir_expr(Init, _, _), ir_unused_warn_at(L, Init) ),   % the init's declaration at its name (-g), as clang has it
    ir_label(LC), ir_label(LB), ir_label(LS), ir_label(LE), ir_xkey(for_init), ir_block(LC), ir_pos_set(P),   % -g: the init's branch at its first token, as clang's (0.242)
    ( C == none -> ir_end(['br label %', LB]) ; ir_scalar_expr(statement, C), ir_cond(C, CC), ir_cond_word(for, L, C), ir_end(['br i1 ', CC, ', label %', LB, ', label %', LE]) ),
    ( Step == none -> true ; ir_unused_warn_at(L, Step) ),   % the step's value thrown away, before the body's words (1.6.112)
    ( S == empty -> ir_kw_warn(empty_body(for), L) ; ir_range_empty(Step, S) -> ir_kw_warn(empty_body(range_for), L) ; true ),
    ir_block(LB), ir_loop_push(LE, LS), ir_dead_when(C, zero, ir_stmt(S)), ir_loop_pop,
    ( Step == none, nb_current('$ir_xcols', on), \+ ccl_lang(cpp) -> ir_pos_set(P) ; true ), ir_block(LS), ir_pos_set(P), ( Step == none -> true ; ir_expr(Step, _, _) ), ir_end(['br label %', LC]),   % no step: the body's end at the loop's place, as clang's (-g, 0.242)
    ir_block(LE), ir_run_defers(1), ir_env_pop.
ir_stmt_(return(L)) :- ccl_lang(c), nb_getval('$ir_ret', RT), \+ catch(ccl_resolve_type(RT, base(_, [void])), _, fail), nb_getval('$ir_fn', F), atom(F), !, ir_line(L), ir_fail(ret_novalue(F)).   % A RETURN WITH NO VALUE IN A FUNCTION THAT HAS ONE (1.6.76; C17 6.8.6.4/1): `return;' in `int f(void)' was LLVM's `value doesn't match function result type'
ir_stmt_(return(L)) :- !, ir_line(L), ir_run_defers(all), ir_end(['ret void']).
ir_stmt_(return(L, E)) :- nb_getval('$ir_ret', RT), ( RT = ref(_, _) ; RT = rref(_, _) ), !, ir_line(L),   % C++: a reference result is the address
    ir_ref_of(E, P), ir_run_defers(all), ir_end(['ret ptr ', P]).
%% ... AND A RETURNED ONE IS CONSTRUCTED IN THE RESULT (0.121): a function that returns its class through the hidden pointer builds `return T(args)' over `%agg.result', where it was built in a slot and stored there
%% (`return std::list<int>{1, 2, 3};' left the list's sentinel pointing into the dead frame, and `std::map<int, int> mk() { return std::map<int, int>{{1, 2}}; }' crashed at its first use).
ir_stmt_(return(L, id(N))) :- nb_getval('$ir_ret_abi', Abi), ( Abi = memory(_, _) ; Abi = indirect(_, _) ), ir_lookup(N, loc(A, _)), A == '%agg.result', !, ir_line(L),   % THE NAMED RETURN VALUE (0.199): it lives in the result already
    ir_run_defers(all), ir_end(['ret void']).
ir_stmt_(return(L, E)) :- nb_getval('$ir_ret_abi', Abi), ( Abi = memory(_, _) ; Abi = indirect(_, _) ), nb_getval('$ir_ret', RT),
    ir_prvalue_block(E, Tmp, TT, Pre), ir_same_object(RT, TT), !, ir_line(L),
    ir_in_place(Tmp, TT, '%agg.result', Pre), ir_run_defers(all), ir_end(['ret void']).
ir_stmt_(return(L, E)) :- nb_getval('$ir_ret_abi', Abi), ( Abi = memory(_, _) ; Abi = indirect(_, _) ), nb_getval('$ir_ret', RT), ir_sret_call(E, RT), !, ir_line(L),   % `return build();' hands the callee OUR result pointer
    nb_setval('$ir_sret_into', '%agg.result'), ir_expr(E, _, _, _), nb_setval('$ir_sret_into', none), ir_run_defers(all), ir_end(['ret void']).
ir_stmt_(return(L, E)) :- !, ir_line(L),
    nb_getval('$ir_ret', RT), nb_getval('$ir_ret_abi', Abi), ir_expr(E, V0, T0, L0), ir_void_check(returning, T0, RT),
    ( ccl_lang(c), ccl_resolve_type(RT, base(_, [void])), \+ ccl_void_typed(T0), nb_getval('$ir_fn', F), atom(F) -> ir_fail(ret_value(F)) ; true ),   % ... AND A VALUE IN A VOID FUNCTION (1.6.76; C17 6.8.6.4/1): `return 5;' in `void f(void)' built, the value dropped
    (   ccl_resolve_type(RT, base(_, [void])) -> ir_run_defers(all), ir_end(['ret void'])
    ;   Abi = direct(Pcs) -> ir_type(RT, LL), ir_pieces_type(Pcs, CL), ir_cover_ll(RT, LL, Pcs, TL), ir_tmp(TL, Tmp), ( ir_bitint_type(RT) -> ir_site(returning, E, ir_convert(V0, T0, L0, RT, LL, VD)) ; ir_ref_value_type(T0, _) -> ir_convert(V0, T0, L0, RT, LL, VD) ; ir_record_mismatch(L0, LL) -> ir_site(returning, E, ir_no_conversion(T0, RT)) ; VD = V0 ), ir_ins(['store ', LL, ' ', VD, ', ptr ', Tmp]),
            ir_fresh(C), ir_ins([C, ' = load ', CL, ', ptr ', Tmp]), ir_run_defers(all), ir_end(['ret ', CL, ' ', C])
    ;   ( Abi = memory(_, _) ; Abi = indirect(_, _) ) -> ir_type(RT, LL), ( ir_bitint_type(RT) -> ir_site(returning, E, ir_convert(V0, T0, L0, RT, LL, V1)) ; ir_ref_value_type(T0, _) -> ir_convert(V0, T0, L0, RT, LL, V1) ; ir_record_mismatch(L0, LL) -> ir_site(returning, E, ir_no_conversion(T0, RT)) ; V1 = V0 ), ir_ins(['store ', LL, ' ', V1, ', ptr %agg.result']), ir_run_defers(all), ir_end(['ret void'])   % a value that is a REFERENCE (`return std::move(s);' of a plain struct, `static_cast<S &&>(s)'; 0.122) is read through: its value is the address
    ;   ir_type(RT, LL), ir_int_ptr_check(returning, E, T0, RT), ir_site(returning, E, ir_convert(V0, T0, L0, RT, LL, V)), ir_scalar_abi_ll(RT, AL), ir_to_abi(LL, AL, V, VA), ir_run_defers(all), ir_end(['ret ', AL, ' ', VA]) ).
ir_stmt_(break(L)) :- !, ir_line(L), ir_loop_top(LE, _, Depth), ir_depth(D), K is D - Depth, ir_run_defers(K), ir_end(['br label %', LE]).
ir_stmt_(continue(L)) :- !, ir_line(L), ir_continue_target(LC, Depth), ir_depth(D), K is D - Depth, ir_run_defers(K), ir_end(['br label %', LC]).
ir_stmt_(igoto(Ln, E)) :- !, ir_line(Ln), ir_expr(E, V, T, LL), ir_igoto_operand(T, LL), ( nb_getval('$ir_addr_labels', []) -> ir_fail(igoto_nolabels) ; true ), ir_igoto_scope(Ln),   % GNU's computed goto (1.6.79)
    nb_getval('$ir_addr_labels', Ns), findall(D, ( member(N, Ns), ir_reg_name(N, LR), atomic_list_concat(['label %L.', LR], D) ), Ds), ir_join(Ds, ', ', DL),
    ir_end(['indirectbr ptr ', V, ', [', DL, ']']).
ir_stmt_(goto(Ln, L)) :- !, ir_line(Ln), ir_reg_name(L, LR), atom_concat('L.', LR, LL), ir_goto(L, Ln, LL).
ir_stmt_(label(_, L, S)) :- !, ir_reg_name(L, LR), atom_concat('L.', LR, LL), ir_label_here(L, LL), ir_addr_label_check(L), ir_stmt(S).
%% A SWITCH COMPARES AT ITS CONDITION'S PROMOTED TYPE (C 6.8.4.2/5, [stmt.switch]/2; 0.201): the integer promotions on the
%% controlling expression, each case's constant converted to that type (ir_switch_type/3, ir_case_value/3) -- a switch over a
%% long or an unsigned long long compares at i64, where every switch was an `i32' one: `switch (x)' of `long x = 0x100000001'
%% took `case 1:', and a case of 18446744073709551615ULL raised a type error
ir_stmt_(switch(L, E, block(Is))) :- !, ir_line(L),
    ir_expr(E, V0, T0, L0), ir_switch_operand(T0, L0), ir_switch_type(T0, PT, PL), ir_convert(V0, T0, L0, PT, PL, V),
    ir_label(LE), ir_case_dups(Is, PT), ir_case_ranges(Is, PT), ir_switch_cases(Is, Cases, Default),   % a case value twice refused (1.6.76, ir_case_dups/2), and a range's overlap (1.6.79)
    ( Default = none -> DL = LE ; Default = DL ),
    ir_case_lines(Cases, PT, PL, Lines), ir_join(Lines, ' ', CL),
    ir_case_range_jumps(Cases, PT, PL, V), ir_end(['switch ', PL, ' ', V, ', label %', DL, ' [ ', CL, ' ]']),
    ir_env_push, ir_loop_push(LE, none), ir_xblock_begin(K), ir_switch_body(Is, Cases, Default), ir_xblock_end(K, Is), ir_loop_pop, ir_run_defers(1), ir_env_pop,   % -g: its block's end at the brace (0.242)
    ir_block(LE), ir_switch_warns(L, E, T0, Is).   % its warnings at its end, as clang's ActOnFinishSwitchStmt says them (1.6.123)
ir_stmt_(switch(L, E, S)) :- !, ir_stmt(switch(L, E, block([S]))), ( S == empty -> ir_kw_warn(empty_body(switch), L) ; true ).
ir_stmt_(case(_, _, S)) :- !, ir_stmt(S).
ir_stmt_(default(_, S)) :- !, ir_stmt(S).
ir_stmt_(gnu_asm(L, A)) :- !, ir_line(L), ir_asm(A, L).       % GNU's asm statement (0.215)
ir_stmt_(S) :- ir_fail(stmt(S)).
%% A BRANCH OF AN `if' WHOSE CONDITION FOLDS TO THE OTHER ONE, AND THAT HOLDS NO LABEL, IS ONE THAT CLANG'S CODE GENERATION DROPS
%% (1.6.39; its CodeGenFunction's EmitIfStmt, ConstantFoldsToSimpleInteger and ContainsLabel): a call of a function marked
%% with GCC's `error' in it is no call that clang names -- `if (0) f();' was refused, where clang builds and runs it -- and
%% a function that it alone calls needs no definition. The branch is walked still, so that what the lowering refuses in it,
%% as clang's Sema does, is refused, under the mark '$ir_dead' that ir_error_attr_call/1 asks; the lines that it emits are
%% dropped, the body and the block's state put back as they stood before it
ir_dead_branch(C, Side, S) :- catch(ccl_const_eval(C, V), _, fail), integer(V), ( Side == then -> V =:= 0 ; V =\= 0 ),
    \+ ( ir_sub_stmt(X, S), ( X = label(_, _, _) ; X = case(_, _, _) ; X = default(_, _) ) ), !,
    nb_getval('$ir_dead', D0), nb_getval('$ir_body', B0), ir_terminated(T0),
    nb_setval('$ir_dead', yes), ir_stmt(S), nb_setval('$ir_dead', D0), nb_setval('$ir_body', B0), ir_set_term(T0).
ir_dead_branch(_, _, S) :- ir_stmt(S).
ir_sub_stmt(T, T).
ir_sub_stmt(X, T) :- compound(T), T =.. [_|As], member(A, As), ir_sub_stmt(X, A).
%% THE CONTROLLING EXPRESSION OF A SWITCH HAS AN INTEGER TYPE (1.6.14; C17 6.8.4.2/1, [stmt.switch]/2 after the desugaring has
%% converted a class): a void value, a record, a floating value, a pointer, a complex or a vector one is refused in clang's
%% words, `statement requires expression of integer type ('double' invalid)'. Through 1.6.13 a floating value and a pointer
%% were switched over by the integer of their conversion, a record was `no conversion from', and a void value reached LLVM
ir_switch_operand(T, LL) :- ( ir_bits(LL, _), \+ catch(ccl_decimal_kind(T, _), _, fail) -> true ; ir_rvalue_text(T, A), ir_fail(switch_operand(A)) ).
%% GNU'S INLINE ASSEMBLY (0.215), lowered as clang lowers it. A file-scope asm is the module's, a `module asm' line for
%% each of its lines (ir_module_asm/1, '$ir_masm', ir_assemble/1). A statement is a call of an inline asm: basic asm (no
%% colon after its template) its text with `$' doubled, a side effect; extended asm's template takes `%N' and `%[name]'
%% as `$N', `%mN' as `${N:m}', `%=' as `${:uid}', `%%' as `%' and `$' as `$$' (ir_asm_tpl/3), and its constraints are the
%% outputs' -- by value where no memory is allowed, else `=*' over the output's address -- then the inputs' (one that
%% allows only memory `*' over its address, `g' as `imr'), then each in-out output's input (its number, or `*' over the
%% same address), then the clobbers and, on x86-64, `~{dirflag},~{fpsr},~{flags}'; x86's `a', `b', `c', `d', `S' and `D'
%% are `{ax}' and kin. The register outputs are the call's result, a value or a struct of them, stored to their places.
%% It is a side effect where `volatile' says so or it outputs nothing. `ASM GOTO' (0.231) is a `callbr', as clang lowers it:
%% its labels the operands after the inputs and the in-out ties, `!i' each, so its template's `%lN' and `%l[name]' are
%% `${N:l}'; the call goes on to the fall-through block, which takes the outputs, or to a block of each label's that
%% takes them too and goes to the label as a `goto' does (ir_goto/3: the defers of the scopes it leaves run). It was
%% refused by name, `asm_goto'
ir_asm(basic(T), _) :- !, ir_asm_dollars(T, T1), ir_escape(T1, ET), ir_asm_implicit(Imp), atomic_list_concat(Imp, ',', IC),
    ir_ins(['call void asm sideeffect "', ET, '", "', IC, '"()']).
ir_asm(ext(Qs, T, Os, Is, Cs, Ls), Ln) :- ( memberchk(goto, Qs) ; Ls \== [] ), !,
    findall(N, member(op(N, _, _), Os), ONs), ir_asm_outs(Os, 0, OCons, Res, OArgs, Ties),
    ir_asm_ins(Is, ONs, ICons, IArgs), ir_asm_ties(Ties, TCons, TArgs), findall('!i', member(_, Ls), LCons),
    ir_asm_clobbers(Cs, CCons), ir_asm_implicit(Imp),
    append([OCons, ICons, TCons, LCons, CCons, Imp], Cons), atomic_list_concat(Cons, ',', CA),
    findall(N, ( member(op(N, _, _), Os) ; member(op(N, _, _), Is) ), Names0), findall(label(Lb), member(Lb, Ls), LNs), append(Names0, LNs, Names), ir_asm_tpl(T, Names, T1), ir_escape(T1, ET),
    append([OArgs, IArgs, TArgs], Args), atomic_list_concat(Args, ', ', AA),
    ( ( memberchk(volatile, Qs) ; Os == [] ) -> SE = 'sideeffect ' ; SE = '' ),
    (   Res == [] -> ST = void, Pre = []
    ;   Res = [r(LL, _)] -> ST = LL, ir_fresh(R), Pre = [R, ' = ']
    ;   findall(LL, member(r(LL, _), Res), LLs), atomic_list_concat(LLs, ', ', LT), atomic_list_concat(['{ ', LT, ' }'], ST), ir_fresh(R), Pre = [R, ' = '] ),
    ir_label(Lft), ir_asm_goto_labels(Ls, Lts), findall(D, ( member(Lt, Lts), atomic_list_concat(['label %', Lt], D) ), Ds), atomic_list_concat(Ds, ', ', DT),
    append(Pre, ['callbr ', ST, ' asm ', SE, '"', ET, '", "', CA, '"(', AA, ') to label %', Lft, ' [', DT, ']'], Ins), ir_end(Ins),
    ir_asm_goto_edges(Ls, Lts, Ln, Res, ST, R),
    ir_block(Lft), ir_asm_taken(Res, ST, R).
ir_asm(ext(Qs, T, Os, Is, Cs, _), _) :-
    findall(N, member(op(N, _, _), Os), ONs), ir_asm_outs(Os, 0, OCons, Res, OArgs, Ties),
    ir_asm_ins(Is, ONs, ICons, IArgs), ir_asm_ties(Ties, TCons, TArgs),
    ir_asm_clobbers(Cs, CCons), ir_asm_implicit(Imp),
    append([OCons, ICons, TCons, CCons, Imp], Cons), atomic_list_concat(Cons, ',', CA),
    findall(N, ( member(op(N, _, _), Os) ; member(op(N, _, _), Is) ), Names), ir_asm_tpl(T, Names, T1), ir_escape(T1, ET),
    append([OArgs, IArgs, TArgs], Args), atomic_list_concat(Args, ', ', AA),
    ( ( memberchk(volatile, Qs) ; Os == [] ) -> SE = 'sideeffect ' ; SE = '' ),
    (   Res == [] -> ir_ins(['call void asm ', SE, '"', ET, '", "', CA, '"(', AA, ')'])
    ;   Res = [r(LL, Addr)] -> ir_fresh(R), ir_ins([R, ' = call ', LL, ' asm ', SE, '"', ET, '", "', CA, '"(', AA, ')']), ir_ins(['store ', LL, ' ', R, ', ptr ', Addr])
    ;   findall(LL, member(r(LL, _), Res), LLs), atomic_list_concat(LLs, ', ', LT), atomic_list_concat(['{ ', LT, ' }'], ST),
        ir_fresh(R), ir_ins([R, ' = call ', ST, ' asm ', SE, '"', ET, '", "', CA, '"(', AA, ')']), ir_asm_stores(Res, 0, ST, R) ).
%% `asm goto''s blocks: one of the IR's for each C label, each an edge that stores the outputs and goes to its label
ir_asm_goto_labels([], []).
ir_asm_goto_labels([_|Ls], [Lt|Lts]) :- ir_label(Lt), ir_asm_goto_labels(Ls, Lts).
ir_asm_goto_edges([], [], _, _, _, _).
ir_asm_goto_edges([Lab|Ls], [Lt|Lts], Ln, Res, ST, R) :- ir_block(Lt), ir_asm_taken(Res, ST, R),
    ir_reg_name(Lab, LR), atom_concat('L.', LR, LL), ir_asm_goto(Lab, Ln, LL), ir_asm_goto_edges(Ls, Lts, Ln, Res, ST, R).
%% the outputs a register held, stored to their places
ir_asm_taken([], _, _) :- !.
ir_asm_taken([r(LL, Addr)], _, R) :- !, ir_ins(['store ', LL, ' ', R, ', ptr ', Addr]).
ir_asm_taken(Res, ST, R) :- ir_asm_stores(Res, 0, ST, R).
ir_module_asm(T) :- ir_asm_lines(T, Ls), findall(A, ( member(L, Ls), ir_escape(L, E), atomic_list_concat(['module asm "', E, '"'], A) ), As),
    nb_getval('$ir_masm', M0), append(M0, As, M), nb_setval('$ir_masm', M).
ir_asm_lines(Cs, Ls) :- ( append(L, [10|R], Cs) -> Ls = [L|Ls1], ( R == [] -> Ls1 = [] ; ir_asm_lines(R, Ls1) ) ; Ls = [Cs] ).   % a last newline makes no empty line
ir_asm_dollars([], []).
ir_asm_dollars([0'$|Cs], [0'$, 0'$|Out]) :- !, ir_asm_dollars(Cs, Out).
ir_asm_dollars([C|Cs], [C|Out]) :- ir_asm_dollars(Cs, Out).
%% each output: its constraint, the register result it makes, r(LL, Addr), or the address it takes, and an in-out's
%% input to come, tie(Constraint, LL, Addr) where a register is allowed -- the output's number (`+rm' too, as clang has
%% it), or a register variable's own register -- or ind(Letters, LL, Addr)
ir_asm_outs([], _, [], [], [], []).
ir_asm_outs([op(_, C, E)|Os], I, [OC|OCs], Res, Args, Ties) :-
    atom_codes(C, Cs0), findall(X, ( member(X, Cs0), \+ memberchk(X, [0'=, 0'+, 0'&]) ), Body), ( memberchk(0'&, Cs0) -> Ea = '&' ; Ea = '' ),
    ir_lval(E, Addr, _, LL), ir_asm_letters(Body, BL), number_codes(I, ICs), atom_codes(IA, ICs),
    (   ir_asm_mem_allowed(Body)
    ->  atomic_list_concat(['=', Ea, '*', BL], OC), Res = Res1, atomic_list_concat(['ptr elementtype(', LL, ') ', Addr], A), Args = [A|Args1],
        (   memberchk(0'+, Cs0) -> ( ir_asm_mem_only(Body) -> Ties = [ind(BL, LL, Addr)|Ties1] ; Ties = [tie(IA, LL, Addr)|Ties1] )
        ;   Ties = Ties1 )
    ;   ( ir_asm_regvar(E, RC) -> atomic_list_concat(['=', Ea, RC], OC), ( Ea == '' -> TC = RC ; TC = IA ) ; atomic_list_concat(['=', Ea, BL], OC), TC = IA ),
        Res = [r(LL, Addr)|Res1], Args = Args1,
        ( memberchk(0'+, Cs0) -> Ties = [tie(TC, LL, Addr)|Ties1] ; Ties = Ties1 ) ),
    I1 is I + 1, ir_asm_outs(Os, I1, OCs, Res1, Args1, Ties1).
%% each input: tied to an output by its number or its `[name]', one that allows only memory over its address, else a value
ir_asm_ins([], _, [], []).
ir_asm_ins([op(_, C, E)|Is], ONs, [IC|ICs], [A|As]) :-
    atom_codes(C, Cs0),
    (   Cs0 = [D|_], D >= 0'0, D =< 0'9 -> IC = C, ir_expr(E, V, _, LL), atomic_list_concat([LL, ' ', V], A)
    ;   Cs0 = [0'[|R0] -> ir_asm_name(R0, NCs, _), atom_codes(N, NCs), ( nth0(K, ONs, N) -> true ; ir_fail(asm_operand(N)) ), number_codes(K, KCs), atom_codes(IC, KCs), ir_expr(E, V, _, LL), atomic_list_concat([LL, ' ', V], A)
    ;   ir_asm_mem_only(Cs0) -> ir_asm_letters(Cs0, BL), atom_concat('*', BL, IC), ir_lval(E, Addr, _, LL), atomic_list_concat(['ptr elementtype(', LL, ') ', Addr], A)
    ;   ( ir_asm_regvar(E, IC) -> true ; ir_asm_letters(Cs0, IC) ), ir_expr(E, V, _, LL), atomic_list_concat([LL, ' ', V], A) ),
    ir_asm_ins(Is, ONs, ICs, As).
ir_asm_ties([], [], []).
ir_asm_ties([tie(IC, LL, Addr)|Ts], [IC|Cs], [A|As]) :- ir_fresh(V), ir_ins([V, ' = load ', LL, ', ptr ', Addr]), atomic_list_concat([LL, ' ', V], A), ir_asm_ties(Ts, Cs, As).
ir_asm_ties([ind(BL, LL, Addr)|Ts], [IC|Cs], [A|As]) :- atom_concat('*', BL, IC), atomic_list_concat(['ptr elementtype(', LL, ') ', Addr], A), ir_asm_ties(Ts, Cs, As).
%% A REGISTER VARIABLE'S OWN REGISTER, as clang's AddVariableConstraints has it: an operand that names a local given an asm
%% label -- `register long r10 asm("r10") = a;', a system call's argument -- is `{r10}' where a register is asked, an
%% in-out one's input too unless it is early-clobbered
ir_asm_regvar(id(N), RC) :- atom(N), nb_getval('$ir_env', Env), ir_in_frames(Env, N, loc(Addr, T)), atom(Addr), sub_atom(Addr, 0, 1, _, '%'),
    T = base(Q, _), memberchk(asm(_, S), Q), atom(S), ( sub_atom(S, 0, 1, _, '%') -> sub_atom(S, 1, _, 0, R) ; R = S ), atomic_list_concat(['{', R, '}'], RC), !.
ir_asm_clobbers([], []).
ir_asm_clobbers([C|Cs], [K|Ks]) :- atom_codes(C, Cs0), ( Cs0 = [0'%|R] -> true ; R = Cs0 ), atom_codes(N, R), atomic_list_concat(['~{', N, '}'], K), ir_asm_clobbers(Cs, Ks).
ir_asm_implicit(['~{dirflag}', '~{fpsr}', '~{flags}']) :- ir_arch(sysv), !.
ir_asm_implicit([]).
ir_asm_letters(Cs, A) :- findall(P, ( member(C, Cs), ir_asm_letter(C, P) ), Ps), atomic_list_concat(Ps, A).
ir_asm_letter(0'g, imr) :- !.
ir_asm_letter(C, P) :- ir_arch(sysv), ir_asm_x86_reg(C, P), !.
ir_asm_letter(C, P) :- atom_codes(P, [C]).
ir_asm_x86_reg(0'a, '{ax}').
ir_asm_x86_reg(0'b, '{bx}').
ir_asm_x86_reg(0'c, '{cx}').
ir_asm_x86_reg(0'd, '{dx}').
ir_asm_x86_reg(0'S, '{si}').
ir_asm_x86_reg(0'D, '{di}').
ir_asm_mem_letter(C) :- memberchk(C, [0'm, 0'o, 0'V, 0'<, 0'>, 0'g]), !.
ir_asm_mem_letter(0'Q) :- ir_arch(aapcs).
ir_asm_mem_allowed(Cs) :- member(C, Cs), ir_asm_mem_letter(C), !.
ir_asm_mem_only(Cs) :- Cs \== [], forall(member(C, Cs), ( ir_asm_mem_letter(C), C \== 0'g )).
ir_asm_stores([], _, _, _).
ir_asm_stores([r(LL, Addr)|Rs], I, ST, R) :- ir_fresh(X), ir_ins([X, ' = extractvalue ', ST, ' ', R, ', ', I]), ir_ins(['store ', LL, ' ', X, ', ptr ', Addr]), I1 is I + 1, ir_asm_stores(Rs, I1, ST, R).
%% the template in LLVM's spelling: `%%' a percent sign, `%=' a number of its own, an operand by its number or its name,
%% with one modifier letter, `$' doubled; any other `%' as written
ir_asm_tpl([], _, []).
ir_asm_tpl([0'%, 0'%|Cs], Ns, [0'%|Out]) :- !, ir_asm_tpl(Cs, Ns, Out).
ir_asm_tpl([0'%, 0'=|Cs], Ns, Out) :- !, atom_codes('${:uid}', U), append(U, Out1, Out), ir_asm_tpl(Cs, Ns, Out1).
ir_asm_tpl([0'%|Cs], Ns, Out) :- ir_asm_opref(Cs, Ns, Mod, I, Rest), !, number_codes(I, ICs),
    ( Mod == [] -> append([0'$|ICs], Out1, Out) ; append([0'$, 0'{|ICs], [0':|Mod], P0), append(P0, [0'}|Out1], Out) ), ir_asm_tpl(Rest, Ns, Out1).
ir_asm_tpl([0'$|Cs], Ns, [0'$, 0'$|Out]) :- !, ir_asm_tpl(Cs, Ns, Out).
ir_asm_tpl([C|Cs], Ns, [C|Out]) :- ir_asm_tpl(Cs, Ns, Out).
ir_asm_opref(Cs, _, [], I, R) :- ir_asm_digits(Cs, Ds, R), Ds \== [], !, number_codes(I, Ds).
ir_asm_opref([0'[|Cs], Ns, [], I, R) :- !, ir_asm_name(Cs, NCs, R), atom_codes(N, NCs), nth0(I, Ns, N), !.
ir_asm_opref([0'l, 0'[|Cs], Ns, [0'l], I, R) :- ir_asm_name(Cs, NCs, R), atom_codes(N, NCs), nth0(I, Ns, label(N)), !.   % `asm goto''s `%l[name]' (0.231): a label by its C name, after every operand, never an operand of its name
ir_asm_opref([M|Cs], Ns, [M], I, R) :- ( M >= 0'a, M =< 0'z ; M >= 0'A, M =< 0'Z ), ir_asm_opref(Cs, Ns, [], I, R).
ir_asm_digits([D|Cs], [D|Ds], R) :- D >= 0'0, D =< 0'9, !, ir_asm_digits(Cs, Ds, R).
ir_asm_digits(R, [], R).
ir_asm_name([0']|R], [], R) :- !.
ir_asm_name([C|Cs], [C|Ns], R) :- ir_asm_name(Cs, Ns, R).
ir_drop_body([X|Xs], B, Xs) :- X == B, !.
ir_drop_body([X|Xs], B, [X|Ys]) :- ir_drop_body(Xs, B, Ys).
ir_coro_decls :- ir_coro_end_type(ET), atomic_list_concat(['declare ', ET, ' @llvm.coro.end(ptr, i1, token)'], CE),
    forall(member(N-D, ['llvm.coro.id'-'declare token @llvm.coro.id(i32, ptr, ptr, ptr)', 'llvm.coro.size.i64'-'declare i64 @llvm.coro.size.i64()',
        'llvm.coro.begin'-'declare ptr @llvm.coro.begin(token, ptr)', 'llvm.coro.save'-'declare token @llvm.coro.save(ptr)',
        'llvm.coro.suspend'-'declare i8 @llvm.coro.suspend(token, i1)', 'llvm.coro.free'-'declare ptr @llvm.coro.free(token, ptr)',
        'llvm.coro.end'-CE, '_Znwm'-'declare ptr @_Znwm(i64)', '_ZdlPv'-'declare void @_ZdlPv(ptr)',
        'llvm.coro.resume'-'declare void @llvm.coro.resume(ptr)']), ir_note_extern(N, raw(D))).
%% THE RESULT OF `llvm.coro.end' IS THE EMBEDDED LLVM'S (1.6.21): none from LLVM 22, as clang 22 and 23 declare it, an i1
%% before -- LLVM 23 refused the i1 (`intrinsic return type expected void'), 18 and 21 refuse the void; nothing reads it
ir_coro_end_type(T) :- ir_llvm_major(M), ( M >= 22 -> T = void ; T = i1 ).
%% the handle's builtins over a frame's address
ir_coro_builtin('__builtin_coro_frame', [], V, ptr([], base([], [void])), ptr) :- ir_note_extern('llvm.coro.frame', raw('declare ptr @llvm.coro.frame()')), ir_fresh(V), ir_ins([V, ' = call ptr @llvm.coro.frame()']).
ir_coro_builtin('__builtin_coro_noop', [], V, ptr([], base([], [void])), ptr) :- ir_note_extern('llvm.coro.noop', raw('declare ptr @llvm.coro.noop()')), ir_fresh(V), ir_ins([V, ' = call ptr @llvm.coro.noop()']).
ir_coro_builtin('__builtin_coro_resume', [P], none, base([], [void]), void) :- ir_expr(P, V0, _, _), ir_note_extern('llvm.coro.resume', raw('declare void @llvm.coro.resume(ptr)')), ir_ins(['call void @llvm.coro.resume(ptr ', V0, ')']).
ir_coro_builtin('__builtin_coro_destroy', [P], none, base([], [void]), void) :- ir_expr(P, V0, _, _), ir_note_extern('llvm.coro.destroy', raw('declare void @llvm.coro.destroy(ptr)')), ir_ins(['call void @llvm.coro.destroy(ptr ', V0, ')']).
ir_coro_builtin('__builtin_coro_done', [P], V, base([], [bool]), i8) :- ir_expr(P, V0, _, _), ir_note_extern('llvm.coro.done', raw('declare i1 @llvm.coro.done(ptr)')),
    ir_fresh(B), ir_ins([B, ' = call i1 @llvm.coro.done(ptr ', V0, ')']), ir_fresh(V), ir_ins([V, ' = zext i1 ', B, ' to i8']).
ir_coro_builtin('__builtin_coro_promise', [P, A, F], V, ptr([], base([], [void])), ptr) :- ir_expr(P, V0, _, _),
    ccl_const_eval(A, AV), ( ccl_const_eval(F, FV) -> true ; FV = 0 ), ( FV =:= 0 -> FB = false ; FB = true ),
    ir_note_extern('llvm.coro.promise', raw('declare ptr @llvm.coro.promise(ptr, i32, i1)')),
    ir_fresh(V), ir_ins([V, ' = call ptr @llvm.coro.promise(ptr ', V0, ', i32 ', AV, ', i1 ', FB, ')']).
ir_line(L) :- nb_setval('$ir_line', L), ( integer(L), L > 0 -> nb_setval('$ir_line_seen', L) ; true ), ( nb_current('$ir_dbg_sp', sp(_, _)), integer(L), L > 0 -> ir_dbg_col(L, C0), ( nb_current('$ir_xstart', x(L, C1)) -> C = C1 ; C = C0 ), nb_setval('$ir_col', C), nb_setval('$ir_spos', x(L, C0)) ; true ).   % ... and under -g its column (0.161, ir_dbg_col/2)
%% a statement's place, kept over a nested statement: a loop's step and its branch back are the loop's, never its body's last line
ir_pos(pos(L, C)) :- nb_getval('$ir_line', L), ( nb_current('$ir_col', C) -> true ; C = 1 ).
ir_pos_set(pos(L, C)) :- nb_setval('$ir_line', L), nb_setval('$ir_col', C).
ir_dbg_init_pos(L, Vs) :- ( nb_current('$ir_dbg_sp', sp(_, _)), Vs = [V|_], compound(V), arg(1, V, N), atom(N) -> ir_dbg_name_col(L, N, C), nb_setval('$ir_col', C) ; true ).

ir_locals([], _).
ir_locals([V|Vs], Sto) :- V = var(_, _, I), compound(I), I = init(_), \+ nb_current('$ir_xroot', in), !, ir_ca_root(ir_locals([V], Sto)), ir_locals(Vs, Sto).   % a braced list is one full expression (1.6.112)
ir_locals([var(N, T, Init)|Vs], Sto) :-
    ir_xvar(N), ccl_resolve_type(T, T1),
    (   ( T1 = ref(_, _) ; T1 = rref(_, _) )                             % C++: a reference, bound once to an address
    ->  nb_getval('$ir_reg', K), K1 is K + 1, nb_setval('$ir_reg', K1), ir_reg_name(N, RN), atomic_list_concat(['%', RN, '.', K1], Addr),
        ir_alloca_typed(Addr, T1), ir_local(N, T1, Addr),
        ( Init == none -> ir_fail(reference_unbound(N)) ; ir_void_ref(T1, Init), ir_ref_to(Init, T1, P), ir_ins(['store ptr ', P, ', ptr ', Addr]) )   % of the base sub-object, for a derived object over a base at an offset (ir_ref_to)
    ;   Sto == nrvo, nb_getval('$ir_ret_abi', Abi), ( Abi = memory(_, _) ; Abi = indirect(_, _) ), nb_getval('$ir_ret', RT), ir_same_object(RT, T1)   % THE NAMED RETURN VALUE (0.199, the desugaring's cpp_nrvo/3): the result object itself
    ->  ir_local(N, T1, '%agg.result'), ir_init('%agg.result', T1, Init)
    ;   T1 = fn(_, _, _) -> ir_note_extern(N, T), ir_local_extern(N, T1)   % a local prototype
    ;   Sto == extern -> ir_note_extern(N, T), ir_local_extern(N, T1)
    ;   ccl_void_typed(T1) -> ( ir_typeof_words(T, W) -> ir_fail(void_variable_as(W)) ; ir_void_typedef_words(T, W) -> ir_fail(void_variable_as(W)) ; ir_fail(void_variable) )   % `void x;', `auto x = f();' (1.6.14): `variable has incomplete type 'void''; a typeof type as written (1.6.41)
    ;   ir_has_vla(T1)                                                     % A VARIABLE LENGTH ARRAY (C99, mandatory in C17): allocated HERE, in the body, with the bound's value -- the entry block's allocas are fixed
    ->  ( Init == none -> true ; Init == init([]) -> true ; ir_fail(vla_initialized(N)) ),   % C23 6.7.10: `{}' is the one initializer a VLA takes (0.117)
        %% THE BOUNDS ARE EVALUATED ONCE, at the declaration ([dcl.array], C 6.7.6.2/5), and kept in the type the
        %% lowering holds for the local, `arr(vla(Reg), E)' (0.99): `sizeof(a)' reads them back where it stands, so
        %% `int v[n]; n = 10; sizeof(v)' is the size v was made with (it re-read n before); and a VLA OF A VLA is ONE
        %% allocation of the flattened element count, `int a[n][m]' n*m ints, whose row `a[i]' lies i*m*4 bytes in
        %% (ir_lval(index) over ir_vla_bytes) -- `[0 x i32]' had been the row's LLVM type and every row lay at a[0]
        ir_vla_dims(T1, Dims, Inner), ir_vla_values(Dims, Vals), ir_vla_type(Vals, Inner, VT), ir_vla_product(Vals, Total), ir_type(Inner, EL),
        nb_getval('$ir_reg', K), K1 is K + 1, nb_setval('$ir_reg', K1), ir_reg_name(N, RN), atomic_list_concat(['%', RN, '.', K1], Addr),
        ir_ins([Addr, ' = alloca ', EL, ', i64 ', Total, ', align 16']), ir_local(N, VT, Addr),
        %% `= {}' (C23 6.7.10) zeroes every element: the bytes are the element count times the element's size, and the
        %% fill is LLVM's own `llvm.memset' (it vanishes for a VLA that is never read)
        (   Init == init([])
        ->  ccl_size_of(Inner, IS), ir_fresh(Bytes), ir_ins([Bytes, ' = mul i64 ', Total, ', ', IS]),
            ir_note_extern('llvm.memset.p0.i64', raw('declare void @llvm.memset.p0.i64(ptr, i8, i64, i1)')),
            ir_ins(['call void @llvm.memset.p0.i64(ptr ', Addr, ', i8 0, i64 ', Bytes, ', i1 false)'])
        ;   true )
    ;   ir_sized_type(T, T1, Init, ST),                                     % int xs[] = {...}: sized by its initializer
        nb_getval('$ir_reg', K), K1 is K + 1, nb_setval('$ir_reg', K1), ir_reg_name(N, RN), atomic_list_concat(['%', RN, '.', K1], Addr),
        ir_alloca_typed(Addr, ST), ir_local(N, ST, Addr), ir_io_check(N, ST, Init, Init1), ir_init_as(variable, ir_init(Addr, ST, Init1)) ),   % an item that a later one overrides (1.6.115)
    ir_locals(Vs, Sto).
ir_has_vla(arr(NE, E)) :- ( \+ ccl_const_eval(NE, _) -> true ; ir_has_vla(E) ).
%% A FUNCTION AND AN `extern' OBJECT THAT A BLOCK DECLARES ARE IN SCOPE THERE (1.6.14; C17 6.2.1/4, 6.2.2/4, 6.7/7): the
%% name answers a call or a use in the block, by the file's own symbol -- `int k(int); k(1);' was `call to undeclared
%% function 'k'' and `extern int seen; seen' `use of undeclared identifier 'seen'' where no declaration at file scope came
%% after them, a function and an object that another unit defines. C alone: C++'s name is its mangled one, the desugaring's
ir_local_extern(N, T) :- ccl_lang(c), !, ir_gname(N, T, S), atom_concat('@', S, A), nb_getval('$ir_env', [F|E]), nb_setval('$ir_env', [[N-loc(A, T)|F]|E]), ccl_declare(N, T).
ir_local_extern(_, _).
%% A REFERENCE TO VOID AND A REFERENCE BOUND TO A VOID VALUE (1.6.14; [dcl.ref]/1, [dcl.init.ref]/5) are refused in clang's
%% words: `auto &r = f();' deduces a reference to void, `cannot form a reference to 'void'', and `int &r = f();' is `non-const
%% lvalue reference to type 'int' cannot bind to a temporary of type 'void'', a const or an rvalue one `reference to type 'const
%% int' could not bind to an rvalue of type 'void''. Through 1.6.13 each was `alloca void', which LLVM's parser refused
ir_void_ref(T1, _) :- ( T1 = ref(_, R) ; T1 = rref(_, R) ), ccl_void_typed(R), !, ir_fail(void_reference).
ir_void_ref(_, Init) :- ( Init = ccast(K, CT, E) -> true ; Init = cast(CT, E), K = cstyle ), \+ ccl_void_typed(CT), ir_void_expr(E), !, ir_void_cast(K, CT).   % a cast's void operand, which the desugaring did not trust (an overloaded call's)
ir_void_ref(T1, Init) :- ir_void_expr(Init), !, ( T1 = ref(_, R) -> K = lvalue ; T1 = rref(_, R), K = rvalue ), ir_type_text(R, B),
    ( K == lvalue, \+ ir_const_type(R) -> ir_fail(void_bind(nonconst, B)) ; ir_fail(void_bind(other, B)) ).
ir_void_ref(_, _).
ir_const_type(T) :- catch(ccl_resolve_type(T, R), _, fail), R = base(Q, _), memberchk(const, Q), !.
ir_vla_dims(arr(NE, E), [NE|Ds], Inner) :- ir_has_vla(arr(NE, E)), !, ir_vla_dims(E, Ds, Inner).
ir_vla_dims(T, [], T).
ir_vla_values([], []).
ir_vla_values([NE|Ds], [NV|Vs]) :- ir_expr(NE, NV0, NT, NL), ir_convert(NV0, NT, NL, base([], [long]), i64, NV), ir_vla_values(Ds, Vs).
ir_vla_type([], Inner, Inner).
ir_vla_type([NV|Vs], Inner, arr(vla(NV), T)) :- ir_vla_type(Vs, Inner, T).
ir_vla_product([V], V) :- !.
ir_vla_product([V|Vs], P) :- ir_vla_product(Vs, P0), ir_fresh(P), ir_ins([P, ' = mul i64 ', V, ', ', P0]).
ir_vla_dims_vals(arr(vla(V), E), [V|Vs], Inner) :- !, ir_vla_dims_vals(E, Vs, Inner).
ir_vla_dims_vals(T, [], T).
ir_vla_bytes(T, B) :- ir_vla_dims_vals(T, Vals, Inner), Vals \== [], ccl_size_of(Inner, IS), ir_vla_product([IS|Vals], B).   % the bytes of a type with runtime dims
ir_vla_expr_type(id(N), T) :- ir_lookup(N, loc(_, T)), T = arr(vla(_), _).
ir_vla_expr_type(index(E, _), ET) :- ir_vla_expr_type(E, arr(_, ET)).
ir_vla_expr_type(deref(E), ET) :- ir_vla_expr_type(E, arr(_, ET)).
ir_vla_expr_type(index(id(N), _), ET) :- ir_lookup(N, loc(_, ptr(_, ET))), ET = arr(vla(_), _).   % a row of a variably modified parameter (ir_vm_params/1)
ir_vla_expr_type(deref(id(N)), ET) :- ir_lookup(N, loc(_, ptr(_, ET))), ET = arr(vla(_), _).
%% a static local is a private global of the function's, initialized once, constant
ir_static_locals([]).
ir_static_locals([var(N, T, Init)|Vs]) :-
    ccl_resolve_type(T, T1), ir_sized_type(T, T1, Init, GT), ir_io_check(N, GT, Init, _), ir_gbraced_warns(T, Init), ir_ginit_warns(Init), ir_ginit_conv(T, Init), ir_gconst_typed(Init, GT, LL, C), ir_galign(GT, Al),   % a static local's warnings as a global's (1.6.105)
    nb_getval('$ir_fn', F), nb_getval('$ir_statics', K), K1 is K + 1, nb_setval('$ir_statics', K1),
    atomic_list_concat([F, '.', N, '.', K1], A0), ir_sym_text(A0, A1), atom_concat('@', A1, Addr),   % quoted past ASCII (0.196)
    ( ir_tls(T) -> TL = 'internal thread_local global ' ; TL = 'internal global ' ),
    ir_dbg_static_local(N, GT, SDbg), atomic_list_concat([Addr, ' = ', TL, LL, ' ', C, Al, SDbg], Def),
    nb_getval('$ir_gdefs', Gs), nb_setval('$ir_gdefs', [Def|Gs]),
    ir_local(N, GT, Addr), ir_static_locals(Vs).
%% the `thread_local' qualifier sits in the innermost base's list, whatever the declarator wrapped around it
ir_tls(base(Q, _)) :- memberchk(thread_local, Q), !.
ir_tls(ptr(_, T)) :- ir_tls(T).
ir_tls(arr(_, T)) :- ir_tls(T).

%% the loop stack: break target, continue target (none in a switch), and the defer depth at entry
ir_loop_push(LE, LC) :- ir_depth(D), nb_getval('$ir_loops', L), nb_setval('$ir_loops', [loop(LE, LC, D)|L]).
ir_loop_pop :- nb_getval('$ir_loops', [_|L]), nb_setval('$ir_loops', L).
ir_loop_top(LE, LC, D) :- nb_getval('$ir_loops', [loop(LE, LC, D)|_]), !.
ir_loop_top(_, _, _) :- ir_fail(break_outside_loop).
ir_continue_target(LC, D) :- nb_getval('$ir_loops', L), ( member(loop(_, LC, D), L), LC \== none -> true ; ir_fail(continue_outside_loop) ).

%% a switch body's cases, at the top level of its block
%% CLANG'S WARNINGS OF A SWITCH (1.6.123; Sema's ActOnFinishSwitchStmt; clang's -Wswitch-bool and -Wswitch): at the switch's end,
%% in clang's order -- a condition of a boolean value, a _Bool's, a comparison's, a logical operator's or a `!''s, `switch
%% condition has boolean value'; a case's value that the condition's own type does not hold, before the promotion, `overflow
%% converting case value to switch condition type (300 to 44)', the cases from the last to the first, as clang walks its list of
%% them; over a condition of an enumeration's type, with no cast and no arithmetic, a case's value that is no enumerator's,
%% `case value not in enumerated type 'enum color'', by the values' order, and, where the switch has no default, the
%% enumerators that no case and no range holds, by their values, one of a value: `enumeration value 'B' not handled in switch',
%% `enumeration values 'A' and 'B' ...', `'A', 'B', and 'C'', and past three `5 enumeration values not handled in switch: 'A',
%% 'B', 'C'...'. The first and the last stand at the switch's line, a case's at its own. Each was said by no word
ir_switch_warns(L, E, T0, Is) :- ( catch(ir_switch_warns_(L, E, T0, Is), _, fail) -> true ; true ).
ir_switch_warns_(L, E, T0, Is) :-
    ( ir_bool_valued(E, T0) -> ir_warn_at(L, switch_bool) ; true ),
    ir_case_all(Is, Cs, Def), ( ccl_lang(c) -> reverse(Cs, RCs), forall(member(c(CL, V, V), RCs), ir_switch_overflow(T0, CL, V)) ; true ),   % C's: C++ converts a case to the promoted type
    (   ( ir_switch_enum(T0, Text, Pairs) -> true ; catch(ccl_type_of(E, TE), _, fail), TE \== unknown, ir_switch_enum(TE, Text, Pairs) )   % a bit-field of an enumeration's type, promoted where it is read
    ->  findall(V-CL, ( member(c(CL, V, V), Cs), \+ memberchk(_-V, Pairs) ), Ns0), msort(Ns0, Ns), forall(member(_-CL, Ns), ir_warn_at(CL, switch_not_enum(Text))),
        ( Def == no -> ir_switch_missing(L, Cs, Pairs) ; true )
    ;   true ).
ir_warn_at(L, W) :- ( integer(L), L > 0, nb_current('$ir_line', L0) -> nb_setval('$ir_line', L), ir_warn(W), nb_setval('$ir_line', L0) ; ir_warn(W) ).
ir_bool_valued(_, T0) :- catch(ccl_resolve_type(T0, base(_, S)), _, fail), is_list(S), ( memberchk('_Bool', S) ; memberchk(bool, S) ), !.
ir_bool_valued(not(_), _) :- !.
ir_bool_valued(bin(Op, _, _), _) :- memberchk(Op, ['==', '!=', '<', '>', '<=', '>=', '&&', '||']), !.
ir_bool_valued(bin(Op, A, B), _) :- memberchk(Op, ['&', '^', '|']), !, ir_known_bool(A), ir_known_bool(B).   % ... and what is made of boolean values, as clang's isKnownToHaveBooleanValue has it
ir_bool_valued(pos(E), _) :- !, ir_known_bool(E).
ir_bool_valued(comma(_, B), _) :- !, ir_known_bool(B).
ir_bool_valued(assign('=', _, B), _) :- !, ir_known_bool(B).
ir_bool_valued(cond(_, A, B), _) :- !, ir_known_bool(A), ir_known_bool(B).
%% the labels of the switch's own statements, each with its line and its values, and whether one is the default
ir_case_all([], [], no).
ir_case_all([case(L, E, S)|Is], Cs, D) :- !, ( ir_case_span(E, Lo, Hi) -> Cs = [c(L, Lo, Hi)|Cs1] ; Cs = Cs1 ), ir_case_all([S|Is], Cs1, D).
ir_case_all([default(_, S)|Is], Cs, yes) :- !, ir_case_all([S|Is], Cs, _).
ir_case_all([_|Is], Cs, D) :- ir_case_all(Is, Cs, D).
ir_case_span(gnu_range(A, B), Lo, Hi) :- !, catch(ir_const_int(A, Lo), _, fail), integer(Lo), catch(ir_const_int(B, Hi), _, fail), integer(Hi).
ir_case_span(E, V, V) :- catch(ir_const_int(E, V), _, fail), integer(V).
ir_switch_overflow(T0, CL, V) :- ( catch(( ccl_resolve_type(T0, R), ccl_cast_shape(R, Bits, Signed), ( Signed == bool -> W is V /\ 1 ; ccl_w_wrap(V, Bits, Signed, W) ) ), _, fail), integer(W), W =\= V -> ir_warn_at(CL, switch_overflow(V, W)) ; true ).   % a _Bool's by its one bit, as clang truncates it
%% the condition's enumeration: its words and its enumerators with their values, in the declaration's order
ir_switch_enum(T0, Text, Pairs) :- catch(ccl_resolve_type(T0, base(_, [X])), _, fail), compound(X), X = enum(Tag, Ms0), catch(ccl_enum_tag_members(Tag, Ms0, Ms), _, fail), is_list(Ms),
    findall(E0, ( member(E0, Ms), E0 = enumerator(_, _) ), Es), catch(ccl_enum_values(Es, 0, [], Vs), _, fail),   % the values by the list itself (ccl_enum_values/4): a name's value is another enumeration's where two of C++'s scopes hold the name
    findall(N-V, ( nth0(K, Es, enumerator(N, _)), atom(N), nth0(K, Vs, V), integer(V) ), Pairs), Pairs \== [], ( ccl_lang(cpp), atom(Tag), Tag \== anon -> ir_enum_scoped_text(Tag, Text) ; ir_type_aka(T0, Text) ).   % C++ names it with no `enum', by its scope
ir_switch_missing(L, Cs, Pairs) :- findall(V-N, member(N-V, Pairs), VNs0), msort(VNs0, VNs1), ir_first_of_value(VNs1, Pairs, VNs),
    findall(N, ( member(V-N, VNs), \+ ( member(c(_, Lo, Hi), Cs), V >= Lo, V =< Hi ) ), Ms), Ms \== [], !, length(Ms, K), ( K > 3 -> length(M3, 3), append(M3, _, Ms) ; M3 = Ms ), ir_warn_at(L, switch_missing(K, M3)).
ir_switch_missing(_, _, _).
%% ... one name of a value, the first that the enumeration declares
ir_first_of_value([], _, []).
ir_first_of_value([V-_|Vs], Pairs, [V-N|Out]) :- memberchk(N-V, Pairs), findall(V1-N1, ( member(V1-N1, Vs), V1 =\= V ), Rest), ir_first_of_value(Rest, Pairs, Out).
%% A DECLARATION THAT DECLARES NOTHING (1.6.123; C17 6.7/2, clang's -Wmissing-declarations): `int;', `long;' and an unnamed struct's
%% or union's definition with no declarator, `struct { int a; };', declare no name, no tag and no enumerator, and are clang's
%% `declaration does not declare anything'; a tag's declaration, `struct T;', and an enumeration's with its enumerators declare
%% theirs. They were taken with no word
ir_const_object_type(T) :- ( T = arr(_, E) -> ir_const_object_type(E) ; T = base(Q, _), is_list(Q), memberchk(const, Q) ; T = ptr(Q, _), is_list(Q), memberchk(const, Q) ), !.
%% ... AND A MEMBER'S (1.6.123): a struct's or a union's declaration of no declarator that is no anonymous struct or union -- `int;',
%% `struct V { int q; };', the reader's mark tagdef(Line, Base) -- is the same warning at the member's line, said where the
%% declaration that holds the body is lowered, a nested body's too, in the members' order
ir_member_nothing(B) :- forall(( ck_sub_term(X, B), compound(X), X = tagdef(L, _), integer(L) ), ir_warn_line(L, no_declaration)).
ir_warn_line(L, W) :- ( nb_current('$ir_fn', file) -> ( nb_current('$ir_gline', G0) -> true ; G0 = 0 ), nb_setval('$ir_gline', L), ir_warn(W), nb_setval('$ir_gline', G0) ; ir_warn_at(L, W) ).
ir_declares_nothing(base(_, S)) :- is_list(S), ccl_lang(cpp), !, S \== [], \+ ( member(X, S), compound(X) ).   % C++'s: type words alone; a class's or an enumeration's declaration is one, and a struct of no name at file scope an error of its own
ir_declares_nothing(base(_, S)) :- is_list(S), \+ ( member(X, S), compound(X), ( X = struct(Tag, _) ; X = union(Tag, _) ), Tag \== anon ), \+ ( member(X, S), compound(X), ( X = enum(_, _) ; X = typedef(_) ; X = typeof(_) ; X = typeof_type(_) ) ).
%% THE INDIRECTION OF A NULL POINTER (1.6.123; clang's CheckForNullPointerDereference, -Wnull-dereference): `*' over a null pointer
%% constant, through casts, whose pointee is not volatile, read or assigned to, is `indirection of non-volatile null pointer will
%% be deleted, not trap' with clang's note `consider using __builtin_trap() or qualifying pointer with 'volatile'', held to the
%% body's end and said where a path reaches it; a member's access through one and an index say none. It was lowered silently
ir_null_deref_warn(E) :- nonvar(E), E = cast(T, X), catch(ccl_resolve_type(T, ptr(_, P)), _, fail), \+ ( catch(ccl_resolve_type(P, base(Q, _)), _, fail), is_list(Q), memberchk(volatile, Q) ),
    ir_null_const_in(X), !, ir_warn(null_deref).
ir_null_const_in(X) :- nonvar(X), catch(ir_const_int(X, V), _, fail), V == 0.   % the constant fold reads through the casts
%% A USE OF A DEPRECATED FUNCTION OR OBJECT (1.6.124; clang's -Wdeprecated-declarations, C23 6.7.12.3): a name whose declaration in
%% the file has `deprecated', `'old1' is deprecated', with the attribute's words `'old2' is deprecated: use new1', and clang's
%% note at the attribute's line, `'old1' has been explicitly marked deprecated here'; a use in a function that is deprecated
%% itself says none, as clang has it. The driver finds the file of the note among the file and its headers
%% (dr_deprecated_place/3)
ir_deprecated_use(N, A, T) :- atom(N), ( nonvar(T), ccl_gattr_of(T, deprecated(L, M)) -> true ; atom(A), atom_concat('@', N, A), ir_name_index(N, deprecated(L, M)) ), \+ ir_in_deprecated_fn, !, ir_warn(deprecated(N, M, L)).   % ... the object's own declaration, or another of the file's (1.6.125, ir_name_index/2)
ir_deprecated_use(_, _, _).
ir_deprecated_call(id(N)) :- ccl_lang(c), atom(N), catch(ccl_declared(N, T), _, fail), !, ( ir_lookup(N, loc(A0, _)) -> A = A0 ; atom_concat('@', N, A) ), ir_deprecated_use(N, A, T).   % a call by the name
ir_deprecated_call(_).
%% ... AND THE ATTRIBUTE ON A FUNCTION OF NO VALUE (1.6.124; clang's -Wignored-attributes): `attribute 'warn_unused_result' cannot be
%% applied to functions without return value' at each declaration of the file that has it, `'nodiscard'' alike
ir_attr_void_warn(N, L, T) :- ccl_lang(c), T = fn(R, _, _), ccl_gattr_of(R, fattr(A)), memberchk(A, [wur, wur(_), nodiscard(_)]), ir_fn_void(T), atom(N), integer(L), !, ( catch('$ir_hfile'(N, P), _, fail), atom(P) -> true ; P = none ),   % in the program's own header, the header's
    ( A == wur -> W = warn_unused_result ; A = wur(_) -> W = 'gnu::warn_unused_result' ; W = nodiscard ), ( nb_current('$ir_warnings', Ws) -> true ; Ws = [] ), nb_setval('$ir_warnings', [w(attr_void(W), P, L)|Ws]).   % the C23 spelling's scope is `gnu' however it is written (1.6.125)
ir_attr_void_warn(_, _, _).
ir_in_deprecated_fn :- nb_current('$ir_fn', Fn), atom(Fn), Fn \== file, catch(ccl_gdeclared(Fn, FT), _, fail), ( ccl_gattr_of(FT, deprecated(_, _)) -> true ; ir_name_index(Fn, deprecated(_, _)) ), !.   % ... by any declaration of it (1.6.125)
%% A NAME'S ATTRIBUTES ARE THOSE OF EVERY DECLARATION OF IT (1.6.125; C17 6.7/4 and clang's mergeDeclAttributes: a later
%% declaration inherits an earlier one's): `int hres(int) __attribute__((warn_unused_result));' in a header and `int hres(int x)
%% { ... }' in the file -- the table answers a name with one declaration's type, the definition's, and the attribute was lost
%% in that file, as `deprecated', `[[nodiscard]]', `pure' and `const' were, and an object's `extern int hobj
%% __attribute__((deprecated));' before `int hobj = 4;'. The names whose declarations differ in these attributes are found once
%% a unit ('$ir_attr_names', a list of Name-Attributes: every entry of the file scope asked once, then each such name's
%% declarations, ccl_tab_all/3), and a use asks its own declaration's type first. A local of the name hides it (the slot's
%% address is no `@name'). The attribute of a declaration after the use counts too, where clang takes those before it
ir_name_index(N, G) :- atom(N), ir_attr_names(Ns), Ns \== [], memberchk(N-Gs, Ns), memberchk(G, Gs), !.
ir_attr_names(Ns) :- nb_current('$ir_attr_names', Ns0), Ns0 \== none, !, Ns = Ns0.
ir_attr_names(Ns) :- catch(ccl_tab_list('$ccl_gscope', All), _, All = []), findall(N, ( member(N-T, All), atom(N), ir_type_attrs(T, [_|_]) ), Ns0), sort(Ns0, Ns1), ir_attr_merge(Ns1, Ns), nb_setval('$ir_attr_names', Ns).
ir_attr_merge([], []).
ir_attr_merge([N|Ns0], Out) :- catch(ccl_tab_all('$ccl_gscope', N, Ts), _, Ts = []), findall(Gs, ( member(T, Ts), ir_type_attrs(T, Gs0), sort(Gs0, Gs) ), Sets0), sort(Sets0, Sets),
    ( Sets = [_, _|_] -> findall(G, ( member(S, Sets), member(G, S) ), U0), sort(U0, U), Out = [N-U|Out1] ; Out = Out1 ), ir_attr_merge(Ns0, Out1).
ir_type_attrs(T, Gs) :- ( ir_type_quals(T, Q), is_list(Q) -> findall(G, ( member(gattr(G), Q), ir_attr_kept(G) ), Gs) ; Gs = [] ).
ir_type_quals(T, Q) :- nonvar(T), ( T = base(Q, _) -> true ; T = ptr(Q, _) -> true ; T = arr(_, T1) -> ir_type_quals(T1, Q) ; T = fn(R, _, _), ir_type_quals(R, Q) ).
ir_attr_kept(deprecated(_, _)).
ir_attr_kept(fattr(_)).
ir_fattr_of(N, T, G) :- ( ccl_gattr_of(T, G) -> true ; ( ir_lookup(N, loc(A, _)) -> atom(A), atom_concat('@', N, A) ; true ), ir_name_index(N, G) ).
%% C'S `deprecated' ON A TYPEDEF, A TAG, AN ENUMERATOR AND A MEMBER (1.6.125; clang's -Wdeprecated-declarations, C23 6.7.12.3):
%% a use of the name is `'oldint' is deprecated' with the note at the attribute's line. A TYPEDEF'S NAME is said once for the
%% declaration that names it among its specifiers, for each parameter, for the result, for a member's declaration, for another
%% typedef, for a cast and for sizeof and _Alignof of the type; A TAG'S once for each declarator of a declaration whose
%% specifiers name it -- `struct T1 t1a, t1b;' says it twice, as clang does --, the declaration that defines it among them,
%% and none for a declaration of the tag alone; AN ENUMERATOR'S at its use, and each enumerator of a deprecated enumeration
%% with the note at the enumeration's name; A MEMBER'S at `.' and `->' and at the item of an initializer that gives it a value,
%% designated or by its place (a place after an item that elides a brace is not followed). The parameters' words come before
%% the result's and the specifiers', as clang says them. A declaration that is deprecated itself says none, nor does the body
%% of a deprecated function. The words are said at the declaration's or the statement's line, and the driver finds the
%% name's own line among the tokens (dr_dep_lines/4). The reader's marks are the tags' and enumerators' table (ir_dep_table/1,
%% of '$ccl_enums': '$dt'(Tag), '$de'(Name), and '$dm'(any) where some type has the attribute) and the qualifier of a
%% typedef's and of a member's type. The file's items and the definitions that it takes from the program's own headers are
%% walked, a header's words in its name; a header's declarations that define nothing are not (Not done). They said nothing
ir_dep_table(Ds) :- nb_current('$ir_deps', Ds0), Ds0 \== none, !, Ds = Ds0.
ir_dep_table(Ds) :- ( nb_current('$ccl_enums', L) -> true ; L = [] ), findall(K-D, ( member(K-D, L), ir_dep_key(K) ), Ds), nb_setval('$ir_deps', Ds).
ir_dep_key(K) :- compound(K), functor(K, F, 1), memberchk(F, ['$dt', '$de', '$dm']).
ir_dep_tag(Tag, L, M) :- atom(Tag), ir_dep_table(Ds), memberchk('$dt'(Tag)-d(L, M), Ds).
ir_dep_enumerator(N, L, M, NN) :- atom(N), ir_dep_table(Ds), Ds \== [], ( memberchk('$de'(N)-d(L, M), Ds) -> NN = N ; nb_getval('$ccl_enums', Es), memberchk('$t'(N)-Tag, Es), memberchk('$dt'(Tag)-d(L, M), Ds), NN = Tag ).
ir_dep_enumerator_use(N) :- ir_dep_enumerator(N, L, M, NN), \+ ir_in_deprecated_fn, !, ( nb_current('$ir_dep_case', yes) -> K = case ; K = enumerator ), ir_warn(deprecated(N, M, at(L, NN, K))).   % in a case label -- with no words of its own clang's -Wdeprecated-declarations-switch-case, the driver's to tell
ir_dep_case(E) :- nb_setval('$ir_dep_case', yes), ir_dep_expr(E), nb_setval('$ir_dep_case', no).
ir_dep_any :- nb_current('$ir_dep_any', A), A \== none, !, A == yes.
ir_dep_any :- ( ir_dep_table(Ds), ( memberchk('$dt'(_)-_, Ds) ; memberchk('$dm'(_)-_, Ds) ) -> A = yes ; A = no ), nb_setval('$ir_dep_any', A), A == yes.
%% ... a declaration: its record's members, then each declarator
ir_dep_decl(Base, Vs, Mode) :- ccl_lang(c), ( ir_dep_any -> true ; Mode == init ), \+ ir_in_deprecated_fn, !,
    ( ir_dep_any -> ir_dep_defs(Base) ; true ), ir_dep_vars(Vs, Base, first, Mode).
ir_dep_decl(_, _, _).
ir_dep_gdecl(Base, Vs) :- ( Vs = [var(N, _, _)|_], atom(N) -> G = N ; G = none ), nb_setval('$ir_gname', G),   % a definition of the program's own header: its words the header's ('$ir_hfile'/2 by the name); a library's says none
    ( ir_dep_lib(G) -> true ; ir_dep_decl(Base, Vs, init) ).
ir_dep_lib(N) :- atom(N), catch('$ir_hfile'(N, P), _, fail), atom(P), ir_hdr_lib_path(P).
ir_dep_vars([], _, _, _).
ir_dep_vars([var(N, T, Init)|Vs], Base, First, Mode) :-
    (   ir_dep_own(N, T) -> true
    ;   ( ir_dep_any -> ir_dep_params(T), ( First == first -> ir_dep_base(Base, typedefs) ; true ), ir_dep_base(Base, tags), ir_dep_base(Base, defined) ; true ),
        ( Mode == init -> ir_dep_expr(Init) ; true ),
        ( Mode == init -> ir_dep_init(T, Init, []) ; true ) ),   % a list's members after its values, as clang says them; a local's after its lowering (ir_dep_inits/1)
    ir_dep_vars(Vs, Base, rest, Mode).
ir_dep_own(N, T) :- ( nonvar(T), ccl_gattr_of(T, deprecated(_, _)) -> true ; atom(N), nb_current('$ir_fn', file), ir_name_index(N, deprecated(_, _)) ).
ir_dep_params(T) :- nonvar(T), ( T = ptr(_, T1) -> ir_dep_params(T1) ; T = arr(_, T1) -> ir_dep_params(T1) ; T = fn(R, Ps, _) -> ir_dep_param_list(Ps), ir_dep_params(R) ; true ), !.
ir_dep_params(_).
ir_dep_param_list([]) :- !.
ir_dep_param_list([P|Ps]) :- !, ( ( P = param(PT, _) ; P = param(PT, _, _) ), nonvar(PT), \+ ccl_gattr_of(PT, deprecated(_, _)) -> ir_dep_type(PT) ; true ), ir_dep_param_list(Ps).
ir_dep_param_list(_).
ir_dep_type(T) :- ir_dep_params(T), ( ir_type_base(T, B) -> ir_dep_base(B, typedefs), ir_dep_base(B, tags) ; true ).
ir_type_base(T, B) :- nonvar(T), ( T = base(_, _) -> B = T ; T = ptr(_, T1) -> ir_type_base(T1, B) ; T = arr(_, T1) -> ir_type_base(T1, B) ; T = fn(R, _, _), ir_type_base(R, B) ).
ir_dep_base(base(Q, Ss), What) :- is_list(Ss), !, ( What == defined -> ( is_list(Q), member(gattr(tagdep(Tag, L, M)), Q), member(S, Ss), compound(S), S =.. [_, Tag, Ms], is_list(Ms) -> ir_warn(deprecated(Tag, M, at(L, Tag, tag))) ; true ) ; ir_dep_specs(Ss, What) ).
ir_dep_base(_, _).
ir_dep_specs([], _).
ir_dep_specs([S|Ss], What) :- ir_dep_spec(S, What), ir_dep_specs(Ss, What).
ir_dep_spec(typedef(N), typedefs) :- atom(N), \+ ir_dep_plain(N), catch(ccl_typedef_of(N, TT), _, fail), nonvar(TT), ccl_gattr_of(TT, deprecated(L, M)), !, ir_warn(deprecated(N, M, at(L, N, typedef))).
ir_dep_spec(S, tags) :- compound(S), S =.. [K, Tag, Ms], Ms == none, memberchk(K, [struct, union, enum]), ir_dep_tag(Tag, L, M), !, ir_warn(deprecated(Tag, M, at(L, Tag, tag))).   % a tag named, not defined: the lowering's own casts hold the definition
ir_dep_spec(_, _).
ir_dep_defs(base(Q, Ss)) :- is_list(Ss), member(S, Ss), compound(S), S =.. [K, _, Ms], memberchk(K, [struct, union]), is_list(Ms), !, ( is_list(Q), memberchk(gattr(tagdep(_, _, _)), Q) -> true ; ir_dep_members(Ms) ).
ir_dep_defs(_).
ir_dep_members([]).
ir_dep_members([M|Ms]) :- ( M = member(T, _, _), nonvar(T), \+ ccl_gattr_of(T, deprecated(_, _)) -> ( ir_type_base(T, B) -> ir_dep_defs(B) ; B = none ), ir_dep_type(T), ir_dep_base(B, defined) ; true ), ir_dep_members(Ms).   % ... and the tag that a member's declaration defines
ir_dep_typedef(Vs) :- Vs = [var(_, T, _)|_], ir_type_base(T, B), !, ir_dep_decl(B, Vs, noinit).
ir_dep_typedef(_).
%% ... a block's typedef of a deprecated typedef's name, `typedef oldint blk_t;', is not deprecated itself: the block's table
%% keeps its resolved type, the attribute with it, so the function's block typedefs that have none of their own are kept by name
ir_dep_block_typedef(Vs) :- nb_getval('$ir_fn', Fn), ( nb_current('$ir_dep_plain', Fn-Ps0) -> true ; Ps0 = [] ),
    findall(N, ( member(var(N, T, _), Vs), atom(N), nonvar(T), \+ ccl_gattr_of(T, deprecated(_, _)) ), Ns), append(Ns, Ps0, Ps), nb_setval('$ir_dep_plain', Fn-Ps), ir_dep_typedef(Vs).
ir_dep_plain(N) :- nb_current('$ir_dep_plain', Fn-Ps), nb_current('$ir_fn', Fn0), Fn0 == Fn, memberchk(N, Ps).
ir_dep_fn(Name, FL, Ret, Ps) :- ccl_lang(c), atom(Name), ir_dep_any, \+ ir_dep_lib(Name), \+ ( nonvar(Ret), ccl_gattr_of(Ret, deprecated(_, _)) ), \+ ir_name_index(Name, deprecated(_, _)), !,
    nb_getval('$ir_fn', F0), ( nb_current('$ir_gline', G0) -> true ; G0 = 0 ), ( nb_current('$ir_gname', N0) -> true ; N0 = none ),
    nb_setval('$ir_fn', file), nb_setval('$ir_gname', Name), ( integer(FL) -> nb_setval('$ir_gline', FL) ; true ), ir_dep_param_list(Ps), ir_dep_type(Ret),
    nb_setval('$ir_fn', F0), nb_setval('$ir_gline', G0), nb_setval('$ir_gname', N0).
ir_dep_fn(_, _, _, _).
ir_dep_type_use(T) :- ( ccl_lang(c), ir_dep_any, \+ ir_in_deprecated_fn -> ( ir_type_base(T, B) -> ir_dep_defs(B) ; true ), ir_dep_type(T) ; true ).
ir_dep_at(L, G) :- ( integer(L), L > 0, nb_current('$ir_line', L0) -> nb_setval('$ir_line', L), ( catch(G, _, fail) -> true ; true ), nb_setval('$ir_line', L0) ; ( catch(G, _, fail) -> true ; true ) ).
ir_dep_file(L, G) :- ( integer(L) -> nb_setval('$ir_gline', L) ; true ), nb_setval('$ir_fn', file), nb_setval('$ir_gname', none), ( catch(G, _, fail) -> true ; true ).
%% ... a member: at its access, and at the item of a list that gives it a value
ir_dep_members_any :- ir_dep_table(Ds), memberchk('$dm'(_)-_, Ds).
ir_dep_member_use(ST, N) :- ccl_lang(c), atom(N), ir_dep_members_any, \+ ir_in_deprecated_fn, catch(ccl_member_type(ST, N, MT), _, fail), nonvar(MT), ccl_gattr_of(MT, deprecated(L, M)), !, ir_warn(deprecated(N, M, at(L, N, member))).
ir_dep_member_use(_, _).
ir_dep_init(T, Init, P) :- nonvar(Init), Init = init(Items), ccl_lang(c), ir_dep_members_any, \+ ir_in_deprecated_fn, !, ir_dep_init_(T, Items, P).   % P the item's path so far, innermost first, [] at a declaration's list -- the driver finds a place's own line by it (dr_dep_item_line/4) --, none where none is kept
ir_dep_init(_, _, _).
ir_dep_inits(Vs) :- \+ ccl_lang(cpp), ir_dep_members_any, !, forall(( member(var(_, T, I), Vs), nonvar(T), \+ ccl_gattr_of(T, deprecated(_, _)) ), ir_dep_init(T, I, [])).
ir_dep_inits(_).
ir_dep_init_(T, Items, P) :- catch(ccl_resolve_type(T, T1), _, fail), !,
    (   T1 = arr(_, ET) -> ir_dep_init_elems(Items, ET, 0, P)
    ;   T1 = base(_, [S]), compound(S), S =.. [K, _, _], memberchk(K, [struct, union]), catch(ccl_members_of(T1, Ms0), _, fail) -> findall(M, ( member(M, Ms0), M = member(_, N, _), N \== anon ), Ms), ir_dep_items(Items, Ms, Ms, K, 0, P)
    ;   true ).
ir_dep_init_(_, _, _).
ir_dep_init_elems([], _, _, _).
ir_dep_init_elems([I|Is], ET, X, P) :- ( I = item(_, V), nonvar(V), V = init(Sub) -> ir_dep_path(P, X, P1), ir_dep_init_(ET, Sub, P1) ; true ), X1 is X + 1, ir_dep_init_elems(Is, ET, X1, P).
ir_dep_path(P, X, P1) :- ( P == none -> P1 = none ; P1 = [X|P] ).
ir_dep_items([], _, _, _, _, _).
ir_dep_items([item(D, V)|Is], Rest0, All, K, X, P) :-
    (   D = [field(F)|Deep], append(_, [member(MT, F, _)|After], All) -> Found = yes, Kd = member
    ;   D == [], Rest0 = [member(MT, F, _)|After] -> Found = yes, Deep = [], ( P == none -> Kd = member ; reverse([X|P], Path), Kd = pos(Path) )
    ;   Found = no ),
    (   Found == no -> true
    ;   ( nonvar(MT), ccl_gattr_of(MT, deprecated(L, Msg)) -> ir_warn(deprecated(F, Msg, at(L, F, Kd))) ; true ),
        ( Deep == [], nonvar(V), V = init(Sub) -> ir_dep_path(P, X, P1), ir_dep_init_(MT, Sub, P1) ; Deep \== [] -> ir_dep_deep(Deep, MT) ; true ),
        (   Deep == [], \+ ( nonvar(V), V = init(_) ), \+ ( nonvar(V), V = str(_) ), ir_dep_aggregate(MT) -> true   % an item that elides a brace: the places after it are not followed
        ;   K == union, D == [] -> true
        ;   X1 is X + 1, ir_dep_items(Is, After, All, K, X1, P) ) ).
ir_dep_deep([], _) :- !.   % a designator's later steps, `.in.c = 1': each member that it names
ir_dep_deep([field(F)|D], T) :- catch(ccl_member_type(T, F, MT), _, fail), nonvar(MT), !, ( ccl_gattr_of(MT, deprecated(L, M)) -> ir_warn(deprecated(F, M, at(L, F, member))) ; true ), ir_dep_deep(D, MT).
ir_dep_deep([at(_)|D], T) :- catch(ccl_resolve_type(T, arr(_, ET)), _, fail), !, ir_dep_deep(D, ET).
ir_dep_deep(_, _).
ir_dep_aggregate(T) :- catch(ccl_resolve_type(T, T1), _, fail), ( T1 = arr(_, _) ; T1 = base(_, [S]), compound(S), functor(S, K, _), memberchk(K, [struct, union]) ), !.
%% ... AND IN A CONSTANT INITIALIZER AND AN UNEVALUATED OPERAND (1.6.125), which no lowering of an expression reaches: a
%% global's and a static local's initializer, `int *gp = &oldv;' and `struct P gpp = { old, &oldv };', the operand of sizeof
%% and of GNU's __alignof__, a static assertion's expression and a case label's value are walked for the names that they use
%% (ir_dep_walk/1): an object, a function, an enumerator, a member and a type. A `typeof' operand, an array's bound and a
%% _Generic's controlling expression are no part of the AST (Not done)
ir_dep_expr(E) :- ccl_lang(c), nonvar(E), E \== none, !, ( catch(ir_dep_walk(E), _, fail) -> true ; true ).
ir_dep_expr(_).
ir_dep_walk(E) :- var(E), !.
ir_dep_walk(E) :- atomic(E), !.
ir_dep_walk(id(N)) :- !, ir_dep_id(N).
ir_dep_walk(member(X, N)) :- !, ir_dep_walk(X), ( catch(ccl_type_of(X, TX), _, fail) -> ir_dep_member_use(TX, N) ; true ).
ir_dep_walk(arrow(X, N)) :- !, ir_dep_walk(X), ( catch(( ccl_type_of(X, TX0), ccl_resolve_type(TX0, TX1) ), _, fail), ( TX1 = ptr(_, TX) ; TX1 = arr(_, TX) ) -> ir_dep_member_use(TX, N) ; true ).
ir_dep_walk(cast(T, X)) :- !, ir_dep_type_use(T), ir_dep_walk(X).
ir_dep_walk(sizeof_type(T)) :- !, ir_dep_type_use(T).
ir_dep_walk(alignof_type(T)) :- !, ir_dep_type_use(T).
ir_dep_walk(compound_lit(T, I)) :- !, ir_dep_type_use(T), ir_dep_init(T, I, none), ir_dep_walk(I).
ir_dep_walk(E) :- functor(E, F, 1), memberchk(F, [str, wstr, u8str, u16str, u32str]), !.
ir_dep_walk([X|Xs]) :- !, ir_dep_walk(X), ir_dep_walk(Xs).
ir_dep_walk(E) :- E =.. [_|As], ir_dep_walk(As).
ir_dep_id(N) :- atom(N), ( ir_lookup(N, loc(A, T)) -> ir_deprecated_use(N, A, T) ; ir_dep_table([_|_]), ir_dep_enumerator(N, _, _, _) -> ir_dep_enumerator_use(N) ; true ), !.
ir_dep_id(_).
%% AN ATTRIBUTE THAT CLANG IGNORES (1.6.125; -Wignored-attributes): GNU's `gnu_inline' on a function that is not declared
%% inline, `'gnu_inline' attribute requires function to be marked 'inline', attribute ignored', at the attribute's line, at
%% each declaration of the file that has it (the reader's mark, ccl_ginl_mark/3)
ir_attr_ignored(N, T) :- ccl_lang(c), nonvar(T), ( T = fn(R, _, _) -> true ; R = T ), nonvar(R), ccl_gattr_of(R, ignored(W, L)), integer(L), \+ ( atom(N), catch('$ir_hlib'(N), _, fail) ), !,
    ( atom(N), catch('$ir_hfile'(N, P), _, fail), atom(P) -> true ; P = none ), ( nb_current('$ir_warnings', Ws) -> true ; Ws = [] ), nb_setval('$ir_warnings', [w(attr_ignored(W), P, L)|Ws]).
ir_attr_ignored(_, _).
%% strncat'S SIZE (1.6.125; clang's CheckStrncatArguments, -Wstrncat-size): the size that is the sizeof of the destination,
%% `strncat(buf, src, sizeof(buf))', or that less the destination's length, `sizeof buf - strlen(buf)', is `the value of the
%% size argument in 'strncat' is too large, might lead to a buffer overflow' where the destination is an array of a constant
%% bound past one, with clang's note `change the argument to be the free space in the destination buffer minus the
%% terminating null byte', and `the value of the size argument to 'strncat' is wrong' where it is not; the sizeof of the
%% source, alone or less anything, `size argument in 'strncat' call appears to be size of the source', with the note over
%% such an array. The operands are names, through casts, as clang's referToTheSameDecl has them. In C alone. It said nothing
ir_strncat_call(id(N), Args) :- \+ ccl_lang(cpp), atom(N), memberchk(N, [strncat, '__builtin_strncat']), Args = [D0, S0, L0|_], !, ( catch(ir_strncat_warn(D0, S0, L0), _, fail) -> true ; true ).
ir_strncat_call(_, _).
ir_strncat_warn(D0, S0, L0) :- ir_strip_casts(D0, D), ir_strip_casts(S0, S), ir_strip_casts(L0, Len),
    (   Len = sizeof(X0) -> ir_strip_casts(X0, X), ( ir_same_name(X, D) -> P = 1 ; ir_same_name(X, S), P = 2 )
    ;   Len = bin(-, A0, B0), ir_strip_casts(A0, sizeof(X0)), ir_strip_casts(X0, X), ir_strip_casts(B0, B),
        (   ir_same_name(X, D), B = call(id(SL), [Y0|_]), memberchk(SL, [strlen, '__builtin_strlen']), ir_strip_casts(Y0, Y), ir_same_name(Y, D) -> P = 1
        ;   ir_same_name(X, S), P = 2 ) ),
    ( catch(ccl_type_of(D, DT0), _, fail), catch(ccl_resolve_type(DT0, arr(Bd, _)), _, fail), nonvar(Bd), catch(ccl_const_eval(Bd, NB), _, fail), integer(NB), NB > 1 -> Known = yes ; Known = no ),
    ( P == 2 -> W = src ; Known == yes -> W = large ; W = wrong ), ir_warn(strncat_size(W, Known)).
ir_strip_casts(E, X) :- nonvar(E), E = cast(_, E1), !, ir_strip_casts(E1, X).
ir_strip_casts(E, E).
ir_same_name(id(A), id(B)) :- atom(A), A == B.
%% A MEMORY FUNCTION'S SIZE THAT IS THE sizeof OF ITS POINTER (1.6.124; clang's CheckMemaccessArguments, -Wsizeof-pointer-memaccess):
%% over memset, bzero, memcpy, mempcpy, memmove, memcmp, bcmp, strncpy, strncmp, strncasecmp and strndup, where the size is
%% `sizeof' of the very expression that is the destination or the source, a pointer -- `memset(s, 0, sizeof(s))' -- `'memset'
%% call operates on objects of type 'struct S' while the size is based on a different type 'struct S *'', with clang's note:
%% `did you mean to dereference the argument to 'sizeof' (and multiply it by the number of elements)?', `remove the addressof
%% ...' for an `&x', `provide an explicit length?' where the pointee is one byte; and where the size is `sizeof' of the
%% argument's own pointer type, the pointee a record, `argument to 'sizeof' in 'memset' call is the same pointer type 'struct S
%% *' as the destination; expected 'struct S' or an explicit length'. The first argument that fits says it, the body's end
%% its place, as clang's DiagRuntimeBehavior has it. Each built with no word
ir_memaccess_call(id(N), Args) :- atom(N), ir_memaccess_fn(N, LenI), !, ( catch(ir_memaccess_warn(N, LenI, Args), _, fail) -> true ; true ).
ir_memaccess_call(_, _).
ir_memaccess_fn(N, LenI) :- ( atom_concat('__builtin_', B, N) -> true ; B = N ), ( memberchk(B, [bzero, strndup]) -> LenI = 2 ; memberchk(B, [memset, memcpy, mempcpy, memmove, memcmp, bcmp, strncpy, strncmp, strncasecmp]), LenI = 3 ), !.   % the place of the size, each argument before it asked
ir_memaccess_warn(N, LenI, Args) :- nth1(LenI, Args, Len), ( Len = sizeof(SE) -> K = expr(SE) ; Len = sizeof_type(ST), K = type(ST) ), Last is LenI - 1,
    between(1, Last, I), nth1(I, Args, D), catch(ccl_type_of(D, DT0), _, fail), DT0 \== unknown, ccl_resolve_type(DT0, ptr(_, Pe)), ir_memaccess_fits(K, D, DT0, Pe, N, I, W), !, ir_warn(W).
ir_memaccess_fits(expr(SE), D, DT0, Pe, N, _, memaccess_expr(N, PeTx, DTx, Act)) :- SE == D, !, ir_type_aka(Pe, PeTx), ir_type_aka(DT0, DTx),
    ( catch(ccl_size_of(Pe, 1), _, fail) -> Act = length ; D = addr(_) -> Act = addressof ; Act = deref ).
ir_memaccess_fits(type(ST), _, DT0, Pe, N, I, memaccess_type(N, STx, Side, PeTx)) :- catch(ccl_resolve_type(Pe, base(_, [S0])), _, fail), ( S0 = struct(_, _) ; S0 = union(_, _) ),
    catch(ccl_resolve_type(ST, ST1), _, fail), ccl_resolve_type(DT0, DT1), ( ST1 == DT1 -> true ; ir_same_record_ptr(ST1, DT1) ), ir_type_aka(ST, STx), ir_type_aka(Pe, PeTx), ( I =:= 1 -> Side = destination ; Side = source ).
ir_same_record_ptr(ptr(Q, base(B, [R1])), ptr(Q, base(B, [R2]))) :- R1 =.. [K, Tag|_], R2 =.. [K, Tag|_], memberchk(K, [struct, union]), atom(Tag), Tag \== anon.   % a block's record, named with its members at one place and by its tag at the other
ir_switch_cases([], [], none).
ir_switch_cases([case(_, E, S)|Is], [case(E, L)|Cs], D) :- !, ir_label(L), ir_switch_cases([S|Is], Cs, D).
ir_switch_cases([default(_, S)|Is], Cs, L) :- !, ir_label(L), ir_switch_cases([S|Is], Cs, _).
ir_switch_cases([_|Is], Cs, D) :- ir_switch_cases(Is, Cs, D).
%% A CASE VALUE TWICE IN ONE SWITCH (1.6.76; C17 6.8.4.2/3, [stmt.switch]/2) is clang's words at the later label of the
%% least value that two labels share, as Sema's sort of the labels by value meets them: `duplicate case value 'V'' where both
%% labels name the same thing -- an enumerator or a variable by its name, any other value by its number, `'97'' for `'a'',
%% `'2'' for `1 + 1'' -- else `duplicate case value: 'P' and 'C' both equal 'V''. LLVM's parser met it, `duplicate case
%% value in switch'. The labels of the switch's own statements, as ir_switch_cases/3 walks them; the C++ desugaring asks
%% the same of the labels as written and as folded (cpp_switch_dups/4), the value converted to the promoted condition's type
ir_case_dups(Is, PT) :- ir_case_list(Is, Ps), findall(L-E-E, member(L-E, Ps), Es), ir_case_named(Es, PT, Cs), ( ir_case_dup(Cs, L, W) -> ir_line(L), ir_fail(W) ; true ).
ir_case_list([], []).
ir_case_list([case(_, gnu_range(_, _), St)|Is], Ps) :- !, ir_case_list([St|Is], Ps).   % a range, ir_case_ranges/2's
ir_case_list([case(L, E, St)|Is], [L-E|Ps]) :- !, ir_case_list([St|Is], Ps).
ir_case_list([default(_, St)|Is], Ps) :- !, ir_case_list([St|Is], Ps).
ir_case_list([_|Is], Ps) :- ir_case_list(Is, Ps).
ir_case_named([], _, []).
ir_case_named([L-R-F|Es], PT, [L-N-V|Cs]) :- catch(ir_const_int(F, V0), _, fail), integer(V0), !, ir_case_wrap(V0, PT, V), ir_case_name(R, N), ir_case_named(Es, PT, Cs).
ir_case_named([_-_-F|Es], PT, Cs) :- ir_case_wide(F), !, ir_case_named(Es, PT, Cs).   % a literal that the fold does not hold is a constant still, left out of the duplicates' test (1.6.77, mended after its chain: `case 18446744073709551615ULL:', littype.c)
ir_case_named([L-_-F|_], PT, _) :- integer(L), ir_line(L), ir_case_nonconst(F, PT, W), ir_fail(W).
%% A CASE VALUE OF NO CONSTANT (1.6.77; C17 6.8.4.2/3, [stmt.switch]/2): clang's `expression is not an integer constant
%% expression', a floating one's `integer constant expression must have integer type, not 'double''; clang++'s `case value
%% is not a constant expression' and `conversion from 'double' to 'int' is not allowed in a converted constant expression'.
%% It was `not lowered yet: case(...)'
ir_case_nonconst(F, PT, W) :- catch(ccl_type_of(F, T0), _, fail), nonvar(T0), catch(ccl_resolve_type(T0, R), _, fail), ccl_is_float(R), ir_type_text(R, A), atom(A), !,
    ( ccl_lang(cpp), PT \== none, ir_type_text(PT, P), atom(P) -> W = case_float_cpp(A, P) ; W = case_float(A) ).
ir_case_nonconst(_, _, W) :- ( ccl_lang(cpp) -> W = case_nonconst_cpp ; W = case_nonconst ).
ir_case_wide(cast(_, X)) :- !, ir_case_wide(X).
ir_case_wide(X) :- compound(X), X =.. [K, V], memberchk(K, [int, uint, long, ulong]), ( integer(V) ; V = big(_) ), !.
ir_case_wrap(V0, PT, V) :- PT \== none, catch(ccl_cast_shape(PT, Bits, Signed), _, fail), ccl_w_wrap(V0, Bits, Signed, W), integer(W), !, V = W.
ir_case_wrap(V, _, V).
ir_case_name(cast(_, X), N) :- !, ir_case_name(X, N).
ir_case_name(id(N), N) :- atom(N), \+ memberchk(N, [true, false, nullptr]), !.
ir_case_name(scoped(_, N), N) :- atom(N), !.
ir_case_name(_, '').
ir_case_dup(Cs, L, W) :- findall(V, ( append(_, [_-_-V|R], Cs), memberchk(_-_-V, R) ), Ds), Ds \== [], min_list(Ds, V), append(_, [_-P-V|R], Cs), !, memberchk(L-C-V, R), ir_case_words(P, C, V, W).
ir_case_words(P, P, V, dup_case(T)) :- !, ( P == '' -> T = V ; T = P ).
ir_case_words(P, C, V, dup_case2(PT, CT, V)) :- ( P == '' -> PT = V ; PT = P ), ( C == '' -> CT = V ; CT = C ).
ir_case_lines([], _, _, []).
ir_case_lines([case(gnu_range(A, B), L)|Cs], PT, PL, Ls) :- !, ir_case_bounds(A, B, PT, Lo, Hi),   % a range of fewer than 65 values, each its value's line, as clang's code generation lists them
    ( Hi >= Lo, Hi - Lo < 64 -> numlist(Lo, Hi, Vs), findall(Line, ( member(V, Vs), ir_case_value(V, PT, N), atomic_list_concat([PL, ' ', N, ', label %', L], Line) ), Ls0) ; Ls0 = [] ),
    ir_case_lines(Cs, PT, PL, Ls1), append(Ls0, Ls1, Ls).
ir_case_lines([case(E, L)|Cs], PT, PL, [Line|Ls]) :- ir_const_int(E, N0), ir_case_value(N0, PT, N), atomic_list_concat([PL, ' ', N, ', label %', L], Line), ir_case_lines(Cs, PT, PL, Ls).
%% GNU'S CASE RANGE (1.6.79; GCC's manual, Case Ranges; clang's Sema ActOnFinishSwitchStmt): `case 1 ... 3:' was the reader's
%% `syntax error: could not read this item'. Its bounds are integer constants, converted to the promoted condition's type;
%% a range whose high bound is below its low one is empty and takes nothing, as clang's warning says. A range that overlaps a
%% single value or the range before it, in the order of their low bounds, is clang's `duplicate case value 'V'' at the
%% range's label -- V the largest single value in it, or the range before it's high bound, that one first, after the single
%% values' own duplicates. A range of fewer than 65 values is its values' lines of the switch, a longer one a compare of
%% the operand less the low bound with the span, before the switch, as clang's code generation emits them
ir_case_ranges(Is, PT) :- ir_case_range_list(Is, Rs0), Rs0 \== [], !, ir_case_list(Is, Ps), findall(L-E-E, member(L-E, Ps), Es), ir_case_named(Es, PT, Cs),
    findall(Lo-(L-Hi), ( member(L-A-B, Rs0), ir_line(L), ir_case_bounds(A, B, PT, Lo, Hi), Hi >= Lo ), Rs1), keysort(Rs1, Rs),
    ( ir_case_overlap(Rs, Cs, none, L, V) -> ir_line(L), ir_fail(dup_case(V)) ; true ).
ir_case_ranges(_, _).
ir_case_range_list([], []).
ir_case_range_list([case(L, gnu_range(A, B), St)|Is], [L-A-B|Rs]) :- !, ir_case_range_list([St|Is], Rs).
ir_case_range_list([case(_, _, St)|Is], Rs) :- !, ir_case_range_list([St|Is], Rs).
ir_case_range_list([default(_, St)|Is], Rs) :- !, ir_case_range_list([St|Is], Rs).
ir_case_range_list([_|Is], Rs) :- ir_case_range_list(Is, Rs).
ir_case_bounds(A, B, PT, Lo, Hi) :- ir_case_bound(A, PT, Lo), ir_case_bound(B, PT, Hi).
ir_case_bound(F, PT, V) :- catch(ir_const_int(F, V0), _, fail), integer(V0), !, ir_case_wrap(V0, PT, V).
ir_case_bound(F, PT, _) :- ir_case_nonconst(F, PT, W), ir_fail(W).
ir_case_overlap([Lo-(L-Hi)|Rs], Cs, PH, LO, VO) :-
    (   PH \== none, Lo =< PH -> LO = L, VO = PH
    ;   findall(V, ( member(_-_-V, Cs), V >= Lo, V =< Hi ), Vs), Vs \== [] -> max_list(Vs, VO), LO = L
    ;   ir_case_overlap(Rs, Cs, Hi, LO, VO) ).
ir_case_range_jumps([], _, _, _).
ir_case_range_jumps([case(gnu_range(A, B), L)|Cs], PT, PL, V) :- ir_case_bounds(A, B, PT, Lo, Hi), Hi - Lo >= 64, !,
    ir_case_value(Lo, PT, LoT), Span is Hi - Lo, ir_case_value(Span, PT, ST), ir_fresh(D), ir_ins([D, ' = sub ', PL, ' ', V, ', ', LoT]),
    ir_fresh(C), ir_ins([C, ' = icmp ule ', PL, ' ', D, ', ', ST]), ir_label(N), ir_end(['br i1 ', C, ', label %', L, ', label %', N]), ir_block(N),
    ir_case_range_jumps(Cs, PT, PL, V).
ir_case_range_jumps([_|Cs], PT, PL, V) :- ir_case_range_jumps(Cs, PT, PL, V).
ir_switch_type(T0, PT, PL) :- ccl_promote(T0, P1), ccl_resolve_type(P1, PT), ccl_is_integer(PT), ir_type(PT, PL), atom_concat(i, Bs, PL), atom_number(Bs, _), !.
ir_switch_type(_, T, i32) :- ir_int(T).
ir_case_value(N0, PT, N) :- ( ccl_cast_shape(PT, Bits, Signed), ccl_w_wrap(N0, Bits, Signed, W) -> true ; W = N0 ), ( W = big(A) -> ir_big_text(A, N) ; N = W ).
ir_const_int(int(N), N) :- !.
ir_const_int(uint(N), N) :- !.
ir_const_int(long(N), N) :- !.
ir_const_int(ulong(N), N) :- !.
ir_const_int(wb(N), N) :- !.
ir_const_int(uwb(N), N) :- !.
ir_const_int(chr(C), C) :- !.
ir_const_int(neg(int(N)), M) :- !, M is -N.
ir_const_int(E, V) :- ccl_const_eval(E, V), !.
ir_const_int(E, _) :- ir_fail(case(E)).
ir_switch_body([], _, _).
ir_switch_body([case(L, E, _)|_], _, _) :- \+ ccl_lang(cpp), ir_dep_at(L, ir_dep_case(E)), fail.   % a case label's deprecated names (1.6.125)
ir_switch_body([case(_, E, S)|Is], Cases, D) :- !, memberchk(case(E, L), Cases), ir_block(L), ir_switch_body([S|Is], Cases, D).
ir_switch_body([default(_, S)|Is], Cases, D) :- !, ir_block(D), ir_switch_body([S|Is], Cases, D).
ir_switch_body([S|Is], Cases, D) :- ir_stmt(S), ir_switch_body(Is, Cases, D).

%% ---- functions and globals -------------------------------------------------------------------
ir_item(function(_, _, _, operator(Op), _, _, _)) :- !, ir_fail(operator(Op)).                     % C++: the class step's
ir_item(function(_, _, _, Name, _, _, _)) :- \+ atom(Name), !, ir_fail(member_of_class(Name)).
ir_item(dtor_def(_, _, _, _)) :- !, ir_fail(destructor).
ir_item(declaration(_, _, _, Vs)) :- member(var(N, _, _), Vs), \+ atom(N), !, ir_fail(member_of_class(N)).
ir_item(I) :- ( I = declare(_, B) ; I = declaration(_, _, B, _) ), \+ ccl_lang(cpp), nb_setval('$ir_fn', file), nb_setval('$ir_gname', none), ir_member_nothing(B), fail.   % C's members that declare nothing (1.6.123, below)
ir_item(declare(L, B)) :- \+ ccl_lang(cpp), ir_dep_file(L, ir_dep_decl(B, [], noinit)), fail.   % the deprecated names of a record's members (1.6.125)
ir_item(typedef(L, Vs)) :- \+ ccl_lang(cpp), ir_dep_file(L, ir_dep_typedef(Vs)), fail.
ir_item(static_assert(L, E, _)) :- \+ ccl_lang(cpp), ir_dep_file(L, ir_dep_expr(E)), fail.
ir_item(declare(L, B)) :- ir_declares_nothing(B), ( integer(L) -> nb_setval('$ir_gline', L) ; true ), nb_setval('$ir_fn', file), nb_setval('$ir_gname', none), ir_warn(no_declaration), fail.   % C's `int;' and `struct { int a; };' (1.6.123)
ir_item(declare(_, base(_, [class(_, N, _, _)]))) :- !, ir_fail(class(N)).
ir_item(ctor(_, _, _, _, _)) :- !, ir_fail(constructor).
ir_item(dtor(_, _, _)) :- !, ir_fail(destructor).
ir_item(method(_, _, _, N, _, _, _)) :- !, ir_fail(method(N)).
ir_item(function(_, _, _, Name, _, _, _)) :- atom(Name), catch('$cpp_consteval'(Name), _, fail), !.   % AN IMMEDIATE FUNCTION IS NOT EMITTED (0.234; [dcl.constexpr]/2): every call of it is folded where it stands (cpp_free_call/5, cpp_consteval_fold/2) or refused, as clang emits none -- libc++'s `__buffer_size' and `__determine_arg_t' were dead functions, and libc++ 22's `is_within_lifetime' holds a builtin no run time has
ir_item(function(FL, _, Ret, Name, Ps, Var, none)) :- atom(Name), !, ir_fdecl_note(Name, FL), ir_seen_fn_note(Name, fn(Ret, Ps, Var), FL, declaration).                 % a PROTOTYPE: nothing to define, and its `declare' line comes from the externals a call names (declval and kin, declared and never defined)
ir_item(function(FL, nxif(_, Sto), Ret, Name, Params0, Var, Body)) :- !, ir_item(function(FL, Sto, Ret, Name, Params0, Var, Body)).   % a noexcept condition the desugaring left (0.199): the storage alone
ir_item(function(FL, Sto, Ret, Name, Params0, Var, Body)) :- !, nb_setval('$ir_fn_line', FL), ir_fdecl_note(Name, FL), ir_noproto_note(Name, FL, Params0, Var), ir_seen_fn_note(Name, fn(Ret, Params0, Var), FL, definition), ir_attr_void_warn(Name, FL, fn(Ret, [], no)), ir_attr_ignored(Name, Ret), ir_dep_fn(Name, FL, Ret, Params0),
    ( Name == '$cpp_ginit' -> nb_setval('$ir_cpp_ginit', yes) ; atom(Name), atom_concat('$cpp_ginit.', PA, Name), atom_number(PA, P) -> nb_getval('$ir_inits', Es0), append(Es0, [init(ctor, P, Name)], Es1), nb_setval('$ir_inits', Es1) ; true ),   % C++'s dynamic initialization of the unit's globals, run before main (0.112), the last constructor of the unit's list (1.6.8, ir_inits_emit/0); one of an init_priority at its priority (1.6.103, cpp_ginit_put/4)
    (   Params0 = [P0|Params], ( P0 = param(TT, this) ; P0 = param(TT, this, _) ), catch('$cpp_static_abi'(Name), _, fail)   % A STATIC MEMBER FUNCTION of the program is defined with no `this' (0.160), as it is called (ir_call) ...
    ->  ( Body = block(Is), ir_names_this(Is) -> Body1 = block([declaration(FL, none, TT, [var(this, TT, nullptr)])|Is]) ; Body1 = Body )   % ... and a body that still NAMES it -- a lambda made there that captured it, libc++'s variant `__make_fmatrix_impl' -- has the null the desugaring kept, as a local
    ;   Params = Params0, Body1 = Body ),
    ir_arr_params_note(Name, FL, Params), ir_nx_guard(Name, FL, Body1, Body2), ir_warn_mark(WM0), nb_setval('$ir_fn_wmark', WM0), nb_setval('$ir_cg_fail', none), ir_function(Sto, Ret, Name, Params, Var, Body2, Text), ir_warn_order(WM0, Name), ir_cg_fail_now,
    ir_add_fdef(Text),
    ir_fn_sym(Name, Sym), nb_getval('$ir_defined', Ds), nb_setval('$ir_defined', [Sym|Ds]), ir_inits_note(Name, Ret, Sym).
ir_item(declaration(GL, Sto, GB, Vs)) :- !, nb_setval('$ir_gbase', GB), ( integer(GL) -> nb_setval('$ir_gline', GL) ; true ), nb_setval('$ir_fn', file), ir_dep_gdecl(GB, Vs), ir_decl_lines_note('$ir_gdecl', Vs, GL), ir_fdecl_vars(Vs, GL), ir_incomplete_vars(Vs, Sto, global), ir_globals(Vs, Sto).   % AT FILE SCOPE (0.310): '$ir_fn' kept the last function's name, and a global's refusal after a function's definition named that function's line (ir_init_refuse/1)
ir_item(extern_c(_, Is)) :- !, ir_items(Is).                              % C++ (M6): C linkage is what every name has
ir_item(namespace(_, _, Is)) :- !, ir_items(Is).                          % a namespace flattens to bare names (the symbol table's view too)
ir_item(using(_, _)) :- !.
ir_item(template(_, _, _)) :- !, ir_fail(template).
ir_item(gnu_asm_file(_, T)) :- !, ir_module_asm(T).            % GNU's file-scope asm (0.215)
ir_item(_).
%% a defined function's symbol: its name, or the asm label its prototype gave it (GCC's and clang's rule, 0.194)
ir_fn_sym(Name, Sym) :- ( ccl_asm_label(Name, S) -> ir_asm_sym(S, Sym) ; ir_sym_text(Name, Sym) ).
%% A SYMBOL PAST ASCII IS SPELLED QUOTED (0.196), its bytes past ASCII as \XX, as clang spells it: `@"caf\C3\A9"' for `café',
%% `_ZN3\C3\B1s6na\C3\AFveEi' for C++'s `ñs::naïve(int)' -- LLVM reads a name unquoted of [-a-zA-Z$._0-9] alone. The test is
%% a name's largest code, a sort of its codes in one step (a walk of every name cost a microsecond a code)
ir_sym_text(N, S) :- atom(N), atom_codes(N, Cs), msort(Cs, O), last(O, M), M < 128, !, S = N.
ir_sym_text(N, S) :- atom(N), !, ccl_atom_bytes(N, Bs), ir_escape(Bs, Esc), atomic_list_concat(['"', Esc, '"'], S).
ir_sym_text(S, S).
%% AN ASM LABEL IS THE SYMBOL AS THE ASSEMBLER WRITES IT (0.247; GCC's manual, Controlling Names Used in Assembler Code): a
%% Mach-O C name takes `_' (LLVM's global prefix), and a label takes none, so on Darwin it is spelled `\01' first, as clang
%% spells it -- `@"\01my_twice"', and `@"\01_fputs"' for Apple's `__asm("_" "fputs")' -- which tells LLVM to add nothing;
%% elsewhere it is the name. It took the prefix: a program's label met its C name, and every function Apple's headers name by
%% a label (fputs, fwrite, fopen) was `__fputs', which no library defines
ir_asm_sym(S0, S) :- catch(pp_os(darwin), _, fail), !, ccl_atom_bytes(S0, Bs), ir_escape(Bs, Esc), atomic_list_concat(['"\\01', Esc, '"'], S).
ir_asm_sym(S0, S) :- ir_sym_text(S0, S).
%% A LOCAL'S, A PARAMETER'S AND A LABEL'S NAME PAST ASCII in a register (0.196): LLVM reads a local name unquoted of
%% [-a-zA-Z$._0-9] alone, and a register takes suffixes (a parameter's `.addr', a piece's `.J'), which a quoted name cannot,
%% so the name is spelled `.u' and its bytes in hex, `%.uCEBB.4' for the local `λ', a spelling that no C name has: the
%% register is no name the debug information or anything else reads (a variable's is its DILocalVariable's)
ir_reg_name(N, R) :- atom(N), atom_codes(N, Cs), msort(Cs, O), last(O, M), M >= 128, !, ccl_atom_bytes(N, Bs), ir_hex_bytes(Bs, H), atom_concat('.u', H, R).
ir_reg_name(N, N).
ir_hex_bytes([], '').
ir_hex_bytes([B|Bs], A) :- ir_hex2(B, H), ir_hex_bytes(Bs, A1), atom_concat(H, A1, A).
ir_names_this(T) :- T == id(this), !.
ir_names_this(T) :- compound(T), T =.. [_|As], member(A, As), ir_names_this(A), !.
%% A NOEXCEPT FUNCTION'S BOUNDARY (0.232; [except.spec]/5): a function a call of which is plain (ir_nothrow_callee/1) and
%% whose body calls or throws is lowered inside a handler of kind terminate, as clang's terminate landing pad -- a library's
%% member, a constructor and a destructor, which the desugaring's guard (cpp_nx_wrap/3, the program's functions and
%% methods) does not reach -- so an exception that breaks its noexcept ends there and never passes its caller's cleanups
ir_nx_guard(Name, L, block(Is), block([try(L, block(Is), [catch(terminate, block([expr(L, eh_terminate)]))])])) :-
    nb_current('$ir_eh', yes), ccl_set_has('$cpp_nxfns', Name), \+ memberchk(try(_, _, [catch(terminate, _)]), Is), cpp_nx_may_throw(Is), !.
ir_nx_guard(_, _, B, B).

%% C++: A PLAIN TYPE NAME OF THE PROGRAM'S THAT NOTHING DECLARES (1.6.60; [dcl.type.simple]/2, [basic.lookup]/1), where the
%% lowering asks the type, is clang++'s `unknown type name 'U'' at its declaration's line -- a local's at its own, a parameter's
%% and a result's at the function's, a global's at its own, a named cast's --, and a C-style cast's `use of undeclared identifier
%% 'U'', which clang++ reads as an expression in parentheses: each was `not lowered yet: typedef(U)', a global's, a parameter's
%% and a result's at no line. A name of the implementation's, `_' first, is not asked. Only the words change: the lowering
%% refused each such type, and a name behind a pointer or a reference, which it does not ask, may be a class's alias that the
%% desugaring left as written -- a walk of such types (the step's first form) refused ten of the C++ gate's programs
ir_cpp_unknown_name(N) :- ccl_lang(cpp), atom(N), ir_plain_cpp_name(N), \+ sub_atom(N, 0, _, _, '_'), \+ ( catch(ccl_resolve_type(base([], [typedef(N)]), R), _, fail), R \= base(_, [typedef(_)]) ),
    \+ catch(cpp_class_l(N, _), _, fail), \+ ir_cpp_class_spelled(N).
%% ... and A CLASS THAT THE PROGRAM DECLARES AND DOES NOT DEFINE, `struct Fwd; Fwd f;', is no unknown name. The desugaring
%% registers no class of it, and the table that the lowering builds from its output holds no tag of it, so the names of the
%% classes that the program's own items spell, its own headers' among them, are noted before the desugaring
ir_cpp_class_spelled(N) :- ccl_lang(cpp), nb_current('$ir_cpp_tags', Ts), memberchk(N, Ts).
%% AN OBJECT OF AN INCOMPLETE TYPE -- a class or a tag that the program declares and does not define -- IS CLANG'S WORDS AT
%% ITS DECLARATION'S LINE (C17 6.7/7, 6.9.1/3, 6.9.2/3, 6.5.3.4/1; [basic.def]/5, [dcl.fct.def.general]/2, [expr.sizeof]/1,
%% [expr.new]/1): a local `variable has incomplete type 'Fwd'' (in C `'struct Fwd'') -- 1.6.60's, of C++'s class alone --, a
%% global the same in C++ and in C `tentative definition has type 'struct Fwd' that is never completed', a parameter of a
%% function's definition `variable has incomplete type', its result `incomplete result type 'Fwd' in function definition',
%% `sizeof' of it `invalid application of 'sizeof' to an incomplete type', and C++'s `new' of it `allocation of incomplete
%% type' (1.6.61, cpp_new_incomplete/1 in the desugaring, which makes the allocation). Each was `not lowered yet: struct(Fwd)', `typedef(Fwd)' or `sizeof_type(...)', a global's, a parameter's
%% and a result's at no line. The outermost type alone, which no alias can be; an `extern' object is none
ir_incomplete_type(base(_, [typedef(N)]), N) :- ir_cpp_incomplete_name(N), !.
ir_incomplete_type(base(Q, [typedef(N)]), W) :- atom(N), catch(ccl_typedef_of(N, T0), _, fail), ir_incomplete_type(T0, _), !, ir_type_aka(base(Q, [typedef(N)]), W).   % A TYPEDEF OF ONE (1.6.67): `'IC' (aka 'C')', a C++ block's among them (cpp_blktd_named/3), where its words named the type it names
ir_incomplete_type(base(_, [S]), W) :- compound(S), ( S = struct(Tag, none), K = struct ; S = union(Tag, none), K = union ), atom(Tag), Tag \== anon, \+ catch(ccl_tag(Tag, _), _, fail), !,
    atomic_list_concat([K, ' ', Tag], W).
%% a name that the program spells as a class's and that resolves to no class: one of its own items' that the desugaring did not register
ir_cpp_incomplete_name(N) :- atom(N), ir_cpp_class_spelled(N), \+ catch(cpp_class_l(N, _), _, fail), \+ ( catch(ccl_resolve_type(base([], [typedef(N)]), R), _, fail), R \= base(_, [typedef(_)]) ).
ir_incomplete_vars(Vs, Sto, K) :- Sto \== extern, member(var(_, T, _), Vs), ir_incomplete_type(T, W), !,
    ( K == global, ccl_lang(c) -> ir_type_refuse(incomplete_tentative(W)) ; ir_type_refuse(incomplete_var(W)) ).
ir_incomplete_vars(_, _, _).
ir_incomplete_sig(Ret, _) :- ir_incomplete_type(Ret, W), !, ir_type_refuse(incomplete_result(W)).
ir_incomplete_sig(_, Params) :- member(P, Params), ( P = param(T, _) ; P = param(T, _, _) ), ir_incomplete_type(T, W), !, ir_type_refuse(incomplete_var(W)).
ir_incomplete_sig(_, _).
ir_sizeof_refuse(ET) :- ir_incomplete_type(ET, W), !, ir_fail(incomplete_sizeof(W)).
ir_sizeof_refuse(ET) :- catch(ccl_resolve_type(ET, arr(none, _)), _, fail), ir_type_aka(ET, W), !, ir_fail(incomplete_sizeof(W)).   % an array of no bound, `'char[]'' (1.6.120)
ir_sizeof_refuse(ET) :- ir_fail(sizeof_type(ET)).
ir_cpp_note_tags(Units) :- findall(N, ( ir_ut_own_item(Units, none, _, I), ir_cpp_tag_spelled(I, N) ), Ns0), sort(Ns0, Ns), nb_setval('$ir_cpp_tags', Ns).
ir_cpp_tag_spelled(I, N) :- ck_sub_term(S, I), compound(S), ( S = struct(N, _) ; S = union(N, _) ; S = class(N, none) ; S = class(_, N, _, _) ), atom(N).
%% ... at a global's line where no function stands, at the function's where no statement's line does
ir_type_refuse(What) :-
    (   nb_getval('$ir_fn', file), nb_current('$ir_gline', GL), integer(GL), GL > 0 -> throw(error(not_lowered(What), where(file, line(GL))))
    ;   nb_getval('$ir_line', 0), nb_current('$ir_fn_line', FL), integer(FL), FL > 0 -> nb_getval('$ir_fn', F), throw(error(not_lowered(What), where(F, line(FL))))
    ;   ir_fail(What) ).
ir_function(Sto, Ret, Name, Params, Var, Body, Text) :-
    nb_setval('$ir_fsig', c(Ret, Name, Params, Var)),   % what C's `__PRETTY_FUNCTION__' says (0.166)
    nb_setval('$ir_fn', Name), nb_setval('$ir_line', 0), nb_setval('$ir_col', 1), nb_setval('$ir_dbg_cur', none), nb_setval('$ir_body', []), nb_setval('$ir_allocas', []), nb_setval('$ir_term', no),
    ir_incomplete_sig(Ret, Params),   % a parameter or a result of an incomplete type, at the function's line (1.6.61)
    nb_getval('$ir_fn_line', FL), ir_dbg_begin(Name, FL, Ret, Params, DbgAtt), ir_xbegin(FL),
    nb_setval('$ir_env', [[]]), nb_setval('$ir_defers', [[]]), nb_setval('$ir_autodrops', []), nb_setval('$ir_loops', []), nb_setval('$ir_bpath', []), nb_setval('$ir_labels', []), nb_setval('$ir_fwd', []), nb_setval('$ir_fwdk', []), nb_setval('$ir_asm_tramps', []), nb_setval('$ir_ret', Ret), nb_setval('$ir_reg', 0),
    nb_setval('$ir_tries', []), nb_setval('$ir_unreached', no), nb_setval('$ir_quiet', no), nb_setval('$ir_ldecl', []), nb_setval('$ir_lfmt', []), nb_setval('$ir_lcobj', []), nb_setval('$ir_personality', no), nb_setval('$ir_ehslots', none), nb_setval('$ir_unwinding', no), nb_setval('$ir_coro', none),
    ir_ret_abi(Ret, RetAbi), nb_setval('$ir_ret_abi', RetAbi),
    ccl_scope_push, ir_addr_labels(Body), findall(N-GL, ( ck_sub_term(X, Body), nonvar(X), X = goto(GL, N) ), Gs), nb_setval('$ir_gotos', Gs), ir_gr_labels(Body, Gs),   % the gotos, for a label in code that no path reaches (ir_reached_label/1)
    ir_regs_start(RetAbi, R0), ir_params(Params, 0, R0, Sigs0, Stores),
    (   RetAbi = scalar -> ir_scalar_abi_ll(Ret, RL), ir_ext(Ret, RL, RE), Sigs = Sigs0
    ;   RetAbi = direct(Pcs) -> ir_pieces_type(Pcs, RL), RE = none, Sigs = Sigs0
    ;   ir_sret_attr(RetAbi, SA), atom_concat(SA, ' %agg.result', S0), RL = void, RE = none, Sigs = [S0|Sigs0] ),
    ir_join(Sigs, ', ', SigTxt),
    ( ir_variadic(Var) -> ( Sigs == [] -> Sig = '...' ; atom_concat(SigTxt, ', ...', Sig) ) ; Sig = SigTxt ),
    findall(PN-K, ( nth1(K, Params, P), ( P = param(_, PN) ; P = param(_, PN, _) ), atom(PN), PN \== anon ), PArgs), nb_setval('$ir_dbg_args', PArgs),   % -g: the parameters' numbers, and no location in the prologue (0.130)
    nb_setval('$ir_dbg_prologue', yes), ir_run_lines(Stores), nb_setval('$ir_dbg_prologue', no), nb_setval('$ir_dbg_args', []),
    ir_vm_params(Params),
    ir_stmt(Body),
    ( ir_terminated(yes) -> true
    ; RL == void -> ir_end(['ret void'])
    ; Name == main -> ir_end(['ret i32 0'])
    ; ir_zero(RL, Z), ir_end(['ret ', RL, ' ', Z]) ),
    ccl_scope_pop,
    ( Sto == static -> Link = 'define internal ' ; Sto == linkonce -> Link = 'define linkonce_odr ' ; Sto == available_externally -> Link = 'define available_externally ' ; ccl_gattr_of(Ret, weak) -> Link = 'define weak ' ; Link = 'define ' ),   % linkonce: a header's class or a template's instance, the same in every unit; GCC's weak (1.6.40)
    ir_gattr_section(Ret, ' ', Sec),
    nb_getval('$ir_allocas', As0), reverse(As0, As), nb_getval('$ir_body', B0), reverse(B0, B),
    ( nb_getval('$ir_personality', yes) -> Pers = ' personality ptr @__gxx_personality_v0', ir_note_extern('__gxx_personality_v0', raw('declare i32 @__gxx_personality_v0(...)')) ; Pers = '' ),
    ( nb_getval('$ir_coro', none) -> Coro = '' ; Coro = ' presplitcoroutine' ),
    ir_fn_sym(Name, Sym), ir_ext_ret(RE, RL, RLA), atomic_list_concat([Link, RLA, ' @', Sym, '(', Sig, ')', Coro, Sec, Pers, DbgAtt, ' {'], Head), nb_setval('$ir_dbg_sp', none), nb_setval('$ir_xcols', off),
    append([Head, 'entry:'|As], B, Lines0), append(Lines0, ['}', ''], Lines),
    ir_join(Lines, '\n', Text).
%% A VARIABLY MODIFIED PARAMETER'S BOUNDS ARE EVALUATED ON ENTRY (C 6.9.1/10; 0.197): `int a[n][n]' is the pointer `int (*a)[n]', whose
%% row is n ints; the bounds are kept in the parameter's type, `ptr(Q, arr(vla(Reg), E))', as a VLA local keeps them, so `a[i]' steps i
%% rows of the bytes they make (ir_lval(index) over ir_vla_bytes) and `sizeof(a[0])' and `sizeof(*a)' read them. The row's LLVM type
%% was `[0 x i32]', every row lay at a[0], and `sizeof(*a)' was 0.
ir_vm_params([]).
ir_vm_params([P|Ps]) :-
    (   ( P = param(T0, N) ; P = param(T0, N, _) ), atom(N), N \== anon, once(ccl_resolve_type(T0, R)), ( R = ptr(Q, A) -> true ; R = arr(_, A), Q = [] ),   % an array parameter is the pointer to its element
        A = arr(_, _), ir_has_vla(A), ir_lookup(N, loc(Addr, _))
    ->  ir_vla_dims(A, Dims, Inner), ir_vla_values(Dims, Vals), ir_vla_type(Vals, Inner, VT), nb_getval('$ir_env', [F|E]), nb_setval('$ir_env', [[N-loc(Addr, ptr(Q, VT))|F]|E])
    ;   true ),
    ir_vm_params(Ps).
%% the parameters: a scalar is stored to its alloca; a struct in pieces arrives
%% as one register per piece, stored into an alloca of the struct; a struct
%% in memory (byval) or by a pointer to a copy is used where it is.
%% A NAMED PARAMETER'S REGISTER IS `%arg.<name>' (0.293), a spelling that no other name of the function's IR has: its
%% values and its blocks share one namespace, and the lowering names the entry block `entry', a temporary `%t<N>', a
%% block `L<N>', a C label `L.<name>', a local `%<name>.<K>' and a parameter with no name `%p<I>'. The register was the
%% parameter's own name, `%<name>': a parameter named `entry' met the entry block (`unable to create block named
%% 'entry''), one named `t1' a temporary, one named `L2' a block, and C23's parameter with no name beside one named `p0'
%% the same register (`redefinition of argument '%p0''). Its `.addr' and its pieces' `.<J>' follow the prefix
ir_params([], _, _, [], []).
ir_params([param(T, N)|Ps], I, R0, Sigs, Stores) :-
    ir_param_abi(T, PT, Abi, R0, R1),
    ( N == anon -> atomic_list_concat(['%p', I], R) ; ir_reg_name(N, RN), atomic_list_concat(['%arg.', RN], R) ),
    ir_param_sig(Abi, PT, N, R, Sigs0, Stores0),
    I1 is I + 1, ir_params(Ps, I1, R1, Sigs1, Stores1), append(Sigs0, Sigs1, Sigs), append(Stores0, Stores1, Stores).
ir_param_sig(scalar, PT, N, R, [Sig], Stores) :-
    ir_type(PT, LL), ir_scalar_abi_ll(PT, AL), ir_ext(PT, AL, E), ir_ext_param(E, AL, ALA), atomic_list_concat([ALA, ' ', R], Sig),
    ( N == anon -> Stores = [] ; atom_concat(R, '.addr', Addr), ( AL == LL -> St = store(LL, R, Addr) ; St = store_wide(AL, R, LL, Addr) ), Stores = [alloca(Addr, LL), St, local(N, PT, Addr)] ).
ir_param_sig(direct(Pcs), PT, N, R, Sigs, Stores) :-
    ir_type(PT, LL), ir_cover_ll(PT, LL, Pcs, TL), ir_piece_sigs(Pcs, R, 0, Sigs, Pieces),
    ( N == anon -> Stores = [] ; atom_concat(R, '.addr', Addr), ir_piece_stores(Pieces, Addr, St1), append(St1, [local(N, PT, Addr)], St2), Stores = [alloca_al(Addr, TL, 16)|St2] ).
ir_param_sig(memory(LL, A), PT, N, R, [Sig], Stores) :- atomic_list_concat(['ptr byval(', LL, ') align ', A, ' ', R], Sig), ( N == anon -> Stores = [] ; Stores = [local(N, PT, R)] ).
ir_param_sig(indirect(_, _), PT, N, R, [Sig], Stores) :- atomic_list_concat(['ptr ', R], Sig), ( N == anon -> Stores = [] ; Stores = [local(N, PT, R)] ).
ir_piece_sigs([], _, _, [], []).
ir_piece_sigs([piece(P, Off)|Ps], R, J, [Sig|Sigs], [pc(P, Reg, Off)|Pcs]) :-
    atomic_list_concat([R, '.', J], Reg), atomic_list_concat([P, ' ', Reg], Sig), J1 is J + 1, ir_piece_sigs(Ps, R, J1, Sigs, Pcs).
ir_piece_stores([], _, []).
ir_piece_stores([pc(P, Reg, Off)|Pcs], Addr, [store_at(P, Reg, Addr, Off)|Ss]) :- ir_piece_stores(Pcs, Addr, Ss).
ir_run_lines([]).
ir_run_lines([alloca(A, LL)|T]) :- ir_alloca(A, LL), ir_run_lines(T).
ir_run_lines([alloca_al(A, LL, Al)|T]) :- ir_alloca_aligned(A, LL, Al), ir_run_lines(T).
ir_run_lines([store(LL, R, A)|T]) :- ir_ins(['store ', LL, ' ', R, ', ptr ', A]), ir_run_lines(T).
ir_run_lines([store_wide(AL, R, LL, A)|T]) :- ir_from_abi(LL, AL, R, V), ir_ins(['store ', LL, ' ', V, ', ptr ', A]), ir_run_lines(T).   % a bool's `i1' (0.244)
ir_run_lines([store_at(PL, R, A, Off)|T]) :- ir_store_at(PL, R, A, Off), ir_run_lines(T).
ir_run_lines([local(N, T0, A)|T]) :- ir_local(N, T0, A), ir_run_lines(T).

ir_globals([], _).
ir_globals([var(N, T, Init)|Vs], Sto) :-
    nb_setval('$ir_gname', N),   % the global whose constant a warning's words name the file of (1.6.104, ir_excess_warn/1)
    ccl_resolve_type(T, T1),
    ( nb_current('$ir_gline', GL0) -> ir_attr_void_warn(N, GL0, T1) ; true ), ir_attr_ignored(N, T1),   % a function of no value with warn_unused_result (1.6.124); gnu_inline on one that is not inline (1.6.125)
    (   ccl_gattr_of(T1, alias(Tg)), Sto \== typedef -> ir_alias_def(N, T, T1, Tg)   % GCC's alias (1.6.40): the declaration names the target's symbol, used or not
    ;   ( T1 = fn(_, _, _) ; Sto == extern, Init == none ; Sto == typedef ) -> true   % AN `extern' OBJECT WITH AN INITIALIZER IS ITS DEFINITION (1.6.7; C17 6.9.2/1, [basic.def]/2): `extern int w = 4;' was an undefined symbol at the link
    ;   ( Sto == extern, Init \== none, ( ccl_lang(c) -> true ; \+ ir_const_object_type(T1) ) -> ir_warn(extern_init) ; true ),   % clang's `'extern' variable has an initializer' (1.6.123, -Wextern-initializer): C's each, C++'s that is not const
        ir_sized_type(T, T1, Init, GT0), ir_tent_one(Sto, T1, Init, GT0, GT), ir_io_check(N, GT, Init, _), ir_gbraced_warns(T, Init), ir_ginit_warns(Init), ir_ginit_conv_cx(T, Init), ( ir_gconst_typed(Init, GT, LL, C) -> true ; ir_cpp_trace(global_failed(N, GT, Init)), fail ), ir_galign(GT, Al),
        ( Sto == static -> Link0 = 'internal global' ; Sto == linkonce -> Link0 = 'linkonce_odr global' ; ccl_gattr_of(T, weak) -> Link0 = 'weak global' ; Link0 = 'global' ),   % linkonce: a class's static with its initializer, the same in every unit; GCC's weak (1.6.40)
        ( ir_tls(T) -> atom_concat(Link0, '', L0), ( L0 == global -> Link = 'thread_local global' ; sub_atom(L0, B, _, 0, ' global'), sub_atom(L0, 0, B, _, Pre), atomic_list_concat([Pre, ' thread_local global'], Link) ) ; Link = Link0 ),   % _Thread_local, thread_local: one per thread
        ir_dbg_global(N, GT, GDbg), ir_gname(N, GT, GS), ir_gattr_section(T, ', ', GSec), atomic_list_concat(['@', GS, ' = ', Link, ' ', LL, ' ', C, GSec, Al, GDbg], Def),
        nb_getval('$ir_gmap', M), nb_setval('$ir_gmap', [N-GT|M]), atom_concat('@', GS, GA), ir_note_trap_init(GA, GT, Init),
        nb_getval('$ir_defined', Ds),
        (   memberchk(GS, Ds) -> true                                                    % defined already: a tentative one after it is nothing
        ;   Init == none, \+ ccl_lang(cpp) -> nb_getval('$ir_tent', Ts), nb_setval('$ir_tent', [GS-Def|Ts])   % A TENTATIVE DEFINITION (C 6.9.2): emitted at the unit's end, unless a definition with an initializer came
        ;   nb_getval('$ir_gdefs', Gs), nb_setval('$ir_gdefs', [Def|Gs]), nb_setval('$ir_defined', [GS|Ds]) ) ),
    ir_globals(Vs, Sto).
ir_flush_tentatives :- nb_getval('$ir_tent', Ts), reverse(Ts, Ts1), ir_flush_tentatives(Ts1),
    ( nb_current('$ir_tent_warns', TWs), TWs \== [] -> nb_getval('$ir_warnings', Ws0), append(TWs, Ws0, Ws1), nb_setval('$ir_warnings', Ws1) ; true ).   % said at the unit's end, as clang's ActOnEndOfTranslationUnit
%% A TENTATIVE DEFINITION OF AN ARRAY OF NO BOUND THAT NO DECLARATION COMPLETES IS AN ARRAY OF ONE ELEMENT (1.6.120; C17 6.9.2/2
%% and its example 5): clang's `tentative array definition assumed to have one element' at the declaration's line, said at the
%% unit's end; `char e[];' was [0 x i8]
ir_tent_one(Sto, arr(none, E), none, _, arr(int(1), E)) :- Sto \== extern, \+ ccl_lang(cpp), !,
    ( nb_current('$ir_gline', GL), integer(GL), GL > 0 -> L = GL ; L = 0 ), ( nb_current('$ir_gname', G), atom(G), catch('$ir_hfile'(G, P), _, fail), atom(P) -> true ; P = none ),
    nb_getval('$ir_tent_warns', Ws), nb_setval('$ir_tent_warns', [w(tent_array, P, L)|Ws]).
ir_tent_one(_, _, _, GT, GT).
ir_flush_tentatives([]).
ir_flush_tentatives([N-Def|Ts]) :- nb_getval('$ir_defined', Ds),
    ( memberchk(N, Ds) -> true ; nb_getval('$ir_gdefs', Gs), nb_setval('$ir_gdefs', [Def|Gs]), nb_setval('$ir_defined', [N|Ds]) ), ir_flush_tentatives(Ts).
%% an unsized array, global or local, takes its size from its initializer
ir_sized_type(_, arr(none, E), init(Items), arr(int(K), E)) :- !, length(Items, K).
ir_sized_type(_, arr(none, E), W, arr(int(K), E)) :- ( W = str(S) ; W = u8str(S) ), !, length(S, K0), K is K0 + 1.
ir_sized_type(T, _, _, T).
ir_float_builtin('__builtin_inf', '0x7FF0000000000000', base([], [double]), double).
ir_float_builtin('__builtin_huge_val', '0x7FF0000000000000', base([], [double]), double).
ir_float_builtin('__builtin_inff', '0x7FF0000000000000', base([], [float]), float).
ir_float_builtin('__builtin_huge_valf', '0x7FF0000000000000', base([], [float]), float).
ir_float_builtin('__builtin_nan', '0x7FF8000000000000', base([], [double]), double).
ir_float_builtin('__builtin_nanf', '0x7FF8000000000000', base([], [float]), float).
ir_float_builtin('__builtin_nans', '0x7FF4000000000000', base([], [double]), double).   % C23's signaling NaNs (0.194): DBL_SNAN, FLT_SNAN, LDBL_SNAN
ir_float_builtin('__builtin_nansf', '0x7FF4000000000000', base([], [float]), float).
ir_float_builtin('__builtin_infl', '0xK7FFF8000000000000000', base([], [long, double]), x86_fp80) :- ccl_long_double(x87), !.   % the long double forms (0.108), x87's where a long double is
ir_float_builtin('__builtin_huge_vall', '0xK7FFF8000000000000000', base([], [long, double]), x86_fp80) :- ccl_long_double(x87), !.
ir_float_builtin('__builtin_nanl', '0xK7FFFC000000000000000', base([], [long, double]), x86_fp80) :- ccl_long_double(x87), !.
ir_float_builtin('__builtin_nansl', '0xK7FFFA000000000000000', base([], [long, double]), x86_fp80) :- ccl_long_double(x87), !.
ir_float_builtin('__builtin_infl', '0xL00000000000000007FFF000000000000', base([], [long, double]), fp128) :- ccl_long_double(quad), !.   % ... a quad's where a long double is one (0.131)
ir_float_builtin('__builtin_huge_vall', '0xL00000000000000007FFF000000000000', base([], [long, double]), fp128) :- ccl_long_double(quad), !.
ir_float_builtin('__builtin_nanl', '0xL00000000000000007FFF800000000000', base([], [long, double]), fp128) :- ccl_long_double(quad), !.
ir_float_builtin('__builtin_nansl', '0xL00000000000000007FFF400000000000', base([], [long, double]), fp128) :- ccl_long_double(quad), !.
ir_float_builtin('__builtin_infl', '0x7FF0000000000000', base([], [long, double]), double).
ir_float_builtin('__builtin_huge_vall', '0x7FF0000000000000', base([], [long, double]), double).
ir_float_builtin('__builtin_nanl', '0x7FF8000000000000', base([], [long, double]), double).
ir_float_builtin('__builtin_nansl', '0x7FF4000000000000', base([], [long, double]), double).
ir_imag_const(imag(F), F).
ir_imag_const(imagf(F), F).
ir_imag_const(imagl(A), V) :- ir_ld_value(A, V).   % its text rounded to the long double's format (0.154)
ir_imag_const(imagi(_, N), N).   % `3i' (0.103); a `big(A)' spelled by ir_complex_text
ir_imag_const(neg(X), F) :- ir_imag_const(X, F0), ir_fp_neg(F0, F).
ir_gconst(E, T, Text) :- ccl_is_complex(T), !, ccl_complex_real(T, RT), ir_type(RT, EL),                          % a complex global's constant: `{ double R, double I }' (0.100)
    (   E == none -> R = 0, I = 0 ; E = call(id('__builtin_complex'), [A, B]) -> ir_num_const(A, R), ir_num_const(B, I)
    ;   ir_imag_const(E, I) -> R = 0                                                                       % `2.0i' (0.101)
    ;   E = bin('+', A, Im), ir_imag_const(Im, I) -> ir_num_const(A, R)                                   % `1.0 + 2.0i'
    ;   E = bin('+', Im, A), ir_imag_const(Im, I) -> ir_num_const(A, R)
    ;   E = bin('-', A, Im), ir_imag_const(Im, I0) -> ir_num_const(A, R), ir_fp_neg(I0, I)                % `1.0 - 2.0i'
    ;   ir_num_const(E, R), I = 0 ),
    ir_complex_text(R, EL, RT1), ir_complex_text(I, EL, IT1), atomic_list_concat(['{ ', EL, ' ', RT1, ', ', EL, ' ', IT1, ' }'], Text).
ir_gconst(label_addr(_, N), _, Text) :- !, ir_label_addr_text(N, Text).   % a static local's table of labels' addresses (1.6.79)
ir_gconst(bin('-', label_addr(_, A), label_addr(_, B)), T, Text) :- !, ir_label_addr_text(A, TA), ir_label_addr_text(B, TB),   % ... AND OF THEIR DIFFERENCES, GCC's relative table (1.6.80): `&&bar - &&foo', LLVM's constant expression as clang emits it
    atomic_list_concat(['sub (i64 ptrtoint (ptr ', TA, ' to i64), i64 ptrtoint (ptr ', TB, ' to i64))'], D), ir_type(T, LL), ( LL == i64 -> Text = D ; atomic_list_concat(['trunc (i64 ', D, ' to ', LL, ')'], Text) ).
ir_gconst(none, T, Z) :- !, ir_type(T, LL), ir_null_const(T, LL, Z).   % zero-initialized: a pointer to a data member's null is -1 (0.161)
ir_gconst(E, T, Text) :- E \= init(_), ccl_decimal_kind(T, K), !, ( ir_dec_fold(E, K, D) -> ir_dec_text(K, D, Text) ; ir_fail(decimal_constant(E)) ).   % a decimal global (0.129): a literal, its negation, an integer constant
ir_gconst(E, T, Text) :- E \= init(_), ir_fp_global(T, LL), catch(ccl_type_of(E, ET), _, fail), ccl_decimal_kind(ET, K), !,   % a binary global from a decimal constant (0.132): rounded once, to its own format
    ( ir_dec_fold(E, K, D), ir_dec_binary_text(D, LL, Text) -> true ; ir_fail(decimal_constant(E)) ).
ir_gconst(E, T, Text) :- E \= init(_), ir_fp_global(T, LL), ir_dec_special_value(E, S, I), !,   % a decimal infinity or NaN converted to a binary global (0.137): the format's own
    ( I == yes -> ir_fp_inf_bits(LL, _, _, _, PosT, NegT), ( S =:= 1 -> Text = NegT ; Text = PosT ) ; ir_fp_nan_text(LL, S, Text) ).
ir_gconst(E, T, Text) :- E \= init(_), ir_fp_global(T, LL), ir_fp_value(E, V), !, ir_fp_const(V, LL, Text).   % A FLOATING GLOBAL (0.108): its initializer folded and spelled for ITS type -- `float g = 1.5f', `float h = 2', `long double x = 3.5L'; LLVM takes a float only as a double's hex that a float holds exactly, and an x86_fp80 only as its own 0xK form
%% A POINTER GLOBAL FROM AN INTEGER CONSTANT (0.179; C 6.3.2.3/3 and /5, 6.6/9): a null pointer constant is null -- `0', `0L',
%% `NULL' as our <stddef.h> spells it, `((void *)0)', `(int *) 0', `(long) 0' -- and any other integer constant the address it
%% names; a pointer constant cast to another pointer type is that constant, every pointer one `ptr' to LLVM. `int *p = 0;' was
%% `global ptr 0', which LLVM refused, and `int *p = NULL;' was refused, global_init (a local and a pointer with no initializer
%% were right, and no fixture held a pointer global given one)
ir_gconst(cast(T0, E), T, C) :- nonvar(T), ir_gptr_type(T), ir_gptr_type(T0), \+ ir_gint_const(E, _), !, ir_gconst(E, T, C).
ir_gconst(E, T, C) :- nonvar(T), ir_gptr_type(T), ir_gint_const(E, V), !, ( V =:= 0 -> C = null ; atomic_list_concat(['inttoptr (i64 ', V, ' to ptr)'], C) ).
ir_gconst(int(big(A)), _, V) :- !, ir_big_text(A, V).
ir_gconst(uint(big(A)), _, V) :- !, ir_big_text(A, V).
ir_gconst(long(big(A)), _, V) :- !, ir_big_text(A, V).
ir_gconst(ulong(big(A)), _, V) :- !, ir_big_text(A, V).
ir_gconst(neg(long(big(A))), _, V) :- !, \+ sub_atom(A, 0, 2, _, '0x'), atom_concat('-', A, V).   % LLVM takes a negative decimal, never `-u0x'
ir_gconst(neg(int(big(A))), _, V) :- !, \+ sub_atom(A, 0, 2, _, '0x'), atom_concat('-', A, V).
ir_gconst(int(0), T, -1) :- nonvar(T), ir_data_memptr(T), !.   % the null pointer constant 0 as a pointer to a data member (0.161)
ir_gconst(int(N), _, N) :- !.
ir_gconst(uint(N), _, N) :- !.
ir_gconst(long(N), _, N) :- !.
ir_gconst(ulong(N), _, N) :- !.
ir_gconst(wb(N), _, N) :- !.
ir_gconst(uwb(N), _, N) :- !.
ir_gconst(neg(long(N)), _, M) :- !, M is -N.
ir_gconst(bool(true), _, 1) :- !.                                         % C++
ir_gconst(bool(false), _, 0) :- !.
ir_gconst(nullptr, T, Z) :- nonvar(T), ( ir_data_memptr(T) -> Z = -1 ; ccl_resolve_type(T, memptr(_, _, _)) -> Z = zeroinitializer ), !.   % a null pointer to member (0.161): -1 for a data member's, `{ ptr null, i64 0 }' for a function's
ir_gconst(nullptr, _, null) :- !.
ir_gconst(neg(int(N)), _, M) :- !, M is -N.
ir_gconst(id(N), _, Ref) :- ccl_declared(N, T), ccl_resolve_type(T, fn(_, _, _)), !, ir_gname(N, T, S), atom_concat('@', S, Ref), ir_note_extern(S, T).   % a function's address (a C++ table)
ir_gconst(cast(T, E), _, Text) :- ir_data_memptr(T), !,   % a pointer to a data member as a constant (0.161): the desugaring's offset, a `long' literal (cpp_member_address/3), or a null pointer constant's -1; `int C::*g = &C::a;' was refused, global_init
    ( E = long(N), integer(N) -> Text = N ; ( E == nullptr ; E = int(0) ) -> Text = -1 ; ir_fail(global_init(cast(T, E))) ).
ir_gconst(cast(T, E), _, Text) :- ccl_resolve_type(T, memptr(_, _, F)), ccl_resolve_type(F, fn(_, _, _)), !,   % a pointer to member function as a constant (0.100): `{ ptr @f, i64 0 }', or the virtual bits
    ( E = addr(id(N)) -> ir_sym_text(N, NS), atom_concat('@', NS, Ref), atomic_list_concat(['{ ptr ', Ref, ', i64 0 }'], Text)
    ; E = memfn(PE, AE), ccl_const_eval(PE, K), ccl_const_eval(AE, A) -> atomic_list_concat(['{ ptr inttoptr (i64 ', K, ' to ptr), i64 ', A, ' }'], Text)   % ARM's form on arm64 (0.161)
    ; ccl_const_eval(E, K) -> atomic_list_concat(['{ ptr inttoptr (i64 ', K, ' to ptr), i64 0 }'], Text) ).
%% A STATIC LOCAL'S ADDRESS IN ANOTHER STATIC LOCAL'S INITIALIZER (1.6.131; C17 6.6/9, an address constant): `static struct S s;
%% static int *p = &s.b;' in a function named `@s', a symbol that nothing defines -- LLVM's parser refused the unit --, where
%% the object is the function's private global, `@f.s.1' (ir_static_locals/1). A name in a constant address is the static
%% local's symbol where the function that is lowered now has one of that name (ir_static_local_sym/3), else the global's
ir_gconst(addr(id(N)), _, Ref) :- ir_static_local_sym(N, _, Ref), !.
ir_gconst(addr(id(N)), _, Ref) :- ccl_declared(N, T), !, ir_gname(N, T, S), atom_concat('@', S, Ref).
ir_gconst(addr(compound_lit(CT, I)), _, Ref) :- !, ir_complit_global(CT, I, Ref).   % A COMPOUND LITERAL'S ADDRESS AT FILE SCOPE (1.6.94)
ir_gconst(compound_lit(CT, I), T, Ref) :- ccl_resolve_type(CT, arr(_, _)), nonvar(T), ccl_resolve_type(T, ptr(_, _)), !, ir_complit_global(CT, I, Ref).   % ... and an array's, which decays
ir_gconst(addr(member(id(N), F)), _, C) :- ir_static_local_sym(N, T, Ref), ir_type(T, LL), nb_getval('$ir_maps', Maps), memberchk(LL-shape(_, Map), Maps), memberchk(m(F, Idx, _, none), Map), integer(Idx), !,
    atomic_list_concat(['getelementptr inbounds (', LL, ', ptr ', Ref, ', i32 0, i32 ', Idx, ')'], C).
ir_gconst(addr(member(id(N), F)), _, C) :- ccl_declared(N, T), ir_type(T, LL), nb_getval('$ir_maps', Maps), memberchk(LL-shape(_, Map), Maps), memberchk(m(F, Idx, _, none), Map), integer(Idx), !,   % THE ADDRESS OF A GLOBAL'S MEMBER (0.172): a table's slots, `&D.ctvtable$base.$vt', as the VTT holds them
    ir_sym_text(N, NS), atomic_list_concat(['getelementptr inbounds (', LL, ', ptr @', NS, ', i32 0, i32 ', Idx, ')'], C).
ir_gconst(chr(C), _, C) :- !.
ir_gconst(bin('+', str(S), int(K)), _, C) :- integer(K), !, ir_string(S, R), atomic_list_concat(['getelementptr inbounds (i8, ptr ', R, ', i64 ', K, ')'], C).   % a pointer into a literal, folded by the constexpr evaluator (0.112)
%% ... A WIDE LITERAL as a pointer's constant, or a pointer into one (0.115): `wstring_view{L"true"}' folded by the
%% evaluator, std::format's `__bool_strings<wchar_t>' (`widesv.cpp')
ir_gconst(bin('+', W, int(K)), T, C) :- integer(K), ir_wide_lit(W, S, EL), \+ ccl_resolve_type(T, arr(_, _)), !, ir_wstring(S, EL, R), atomic_list_concat(['getelementptr inbounds (', EL, ', ptr ', R, ', i64 ', K, ')'], C).
ir_gconst(W, T, R) :- ir_wide_lit(W, S, EL), \+ ccl_resolve_type(T, arr(_, _)), !, ir_wstring(S, EL, R).
%% ... AND AN ARRAY OF WIDE CHARACTERS MADE OF ONE (C17 6.7.9/14-15; 0.298): its units, one element each, then zeros to its
%% bound -- the terminator where the literal gave the bound, none where the literal fills it. `static const wchar_t t[] =
%% L"abc";' was refused, global_init, where a block's array was made so (ir_init/3, 0.99)
ir_gconst(W, T, C) :- ir_wide_lit(W, S, EL), ccl_resolve_type(T, arr(NE, ET)), ir_arr_count(NE, K), !, ir_type(ET, ELL),
    ir_utf8_decode(S, Us0), ir_wide_units(EL, Us0, Us), ir_string_bound(arr(NE, ET), Us, _), length(Us, L),   % no longer than the bound (0.302): the units past it were dropped
    ( L >= K -> length(Es, K), append(Es, _, Us) ; Z is K - L, findall(0, between(1, Z, _), Zs), append(Us, Zs, Es) ),
    ir_wstring_elems(Es, ELL, Ts), ir_join(Ts, ', ', Body), atomic_list_concat(['[', Body, ']'], C).
ir_gconst(float(F), T, A) :- !, ( ir_fp_global(T, LL) -> ir_fp_const(F, LL, A) ; ir_int_of_float(T, F, A) -> true ; ir_double(F, A) ).
ir_gconst(u8str(S), T, C) :- !, ir_gconst(str(S), T, C).   % C23's and C++20's u8 literal (0.196): a narrow one's bytes
ir_gconst(str(S), T, C) :- !,
    ccl_resolve_type(T, T1),
    ( T1 = arr(K, _) -> ir_string_bound(T1, S, S0), ir_string_cut(S, S0, S1), ir_escape(S1, Esc), ir_str_tail(K, S1, Tail), atomic_list_concat(['c"', Esc, Tail, '"'], C) ; ir_string(S, C) ).   % no longer than the bound (0.302): a constant longer than its type, which LLVM refused
ir_gconst(init([item([], E)]), T, C) :- ir_char_array_lit(T, E), !, ir_gconst(E, T, C).   % a literal in braces (0.302): the literal's constant
ir_gconst(rtti(Ch), _, C) :- !, ir_rtti_emit(Ch, Sym), atom_concat('@', Sym, C).   % the table's prefix names its class's type_info (0.108)
ir_gconst(init(Items), T, C) :- nonvar(T), ccl_resolve_type(T, T1), T1 = base(_, [vec(_, _, _)]), !, ir_vec_gconst(Items, T1, C).   % a vector global (0.162)
ir_gconst(compound_lit(_, init(Items)), T, C) :- !, ir_gconst(init(Items), T, C).   % C++: a global of an EMPTY class made by its type's name, `inline constexpr piecewise_construct_t piecewise_construct = piecewise_construct_t();' (the desugaring's temporary of a class with nothing to construct is a compound literal)
ir_gconst(init([]), T, Z) :- ccl_resolve_type(T, T1), \+ T1 = base(_, [struct(_, _)]), \+ T1 = base(_, [union(_, _)]), \+ T1 = arr(_, _), !, ir_type(T, LL), ir_null_const(T, LL, Z).   % `int{}': the type's zero
%% A SCALAR'S BRACED VALUE (C17 6.7.9/11, "optionally enclosed in braces"; 0.302): its one item, as a local's is (ir_init/3) --
%% `static int g = {5};' was refused, global_init -- and a second item is excess (ir_init_refuse/1)
ir_gconst(init([item([], V)]), T, C) :- ccl_resolve_type(T, T1), ir_gscalar(T1), !, ir_gconst(V, T, C).
ir_gconst(init([item([], V), _|_]), T, C) :- ccl_lang(c), ccl_resolve_type(T, T1), ir_gscalar(T1), !, ir_excess_warn(excess_elements(scalar)), ir_gconst(V, T, C).   % C's warning, the first item's constant (1.6.104)
ir_gconst(init([item([], _), _|_]), T, _) :- ccl_resolve_type(T, T1), ir_gscalar(T1), !, ir_init_refuse(excess_elements(scalar)).
ir_gconst(init(Items0), T, C) :- !,
    ccl_resolve_type(T, T1),   % a designated list made positional (0.108), in ir_gconst_agg/5
    (   ir_gconst_aggregate(T1) -> ir_type(T1, LL0), ir_gconst_agg(T1, Items0, LL0, _, C)   % the type is written by whoever holds the constant (ir_gconst_t/5)
    ;   ir_fail(global_init(T)) ).
ir_gconst(E, T, C) :- E \= init(_), ccl_resolve_type(T, RT), ccl_is_integer(RT), catch(ccl_const_eval(E, V), _, fail), ( integer(V) -> atom_number(C, V) ; V = big(A), ir_big_text(A, C) ), !.   % any integer constant expression: a secondary table's offset-to-top, `-offsetof(C, $base$2)' (0.108)
%% AN INTEGER GLOBAL FROM A FLOATING INITIALIZER converts (C 6.3.1.4, [conv.fpint]; 0.129): `int g = 2.5;' and `unsigned __int128 g =
%% 3e38;' were spelled as a double's hex, which LLVM refuses for an integer, and `int g = -2.5;' was refused, global_init
ir_gconst(E, T, C) :- E \= init(_), ccl_resolve_type(T, RT), ccl_is_integer(RT), catch(ir_fp_value(E, F), _, fail), ( number(F) ; F = bv(_, _, _) ; F = big(_) ), ir_int_of_float(T, F, C), !.   % a long double's value truncated exactly (0.154): `unsigned long long g = 18446744073709551615.0L;'
ir_gconst(E, T, C) :- nonvar(T), ir_gptr_type(T), ir_gaddr(E, Ref, Off), !, ir_gaddr_text(Ref, Off, C).   % an address constant (0.208, ir_gaddr/3)
ir_gconst(E, _, _) :- ir_ginit_undeclared(E, N), !, ( nb_current('$ir_gline', GL), integer(GL), GL > 0 -> nb_setval('$ir_line', GL) ; true ), ( ccl_lang(c), sub_atom(N, 0, _, _, '__builtin_'), ck_sub_term(X, E), X = call(F, _), F == id(N) -> ir_fail(unknown_builtin(N)) ; ir_undeclared(N) ).   % ... A NAME THAT NOTHING DECLARES (1.6.74), a builtin's that clang does not know called in its words (1.6.96)
%% C: A STATIC OBJECT'S INITIALIZER THAT IS NO CONSTANT (1.6.105; C17 6.7.9/4) -- a variable's value, a call of the program's
%% function, a division or a remainder by zero -- is clang's `initializer element is not a compile-time constant' at the
%% declaration's line, a global's or a static local's, the declaration's own warnings said after it, as clang says them
%% ('$ir_late_warns'); it was `not lowered yet: global_init(...)' at no line
ir_gconst(E, _, _) :- ccl_lang(c), E \= init(_), ir_gnot_constant(E), !,
    ( nb_getval('$ir_fn', file), nb_current('$ir_gline', GL), integer(GL), GL > 0 -> nb_setval('$ir_line', GL) ; true ), nb_getval('$ir_line', L), ir_late_warns(L), ir_fail(not_constant_init).
ir_gconst(E, _, _) :- ir_fail(global_init(E)).
ir_gnot_constant(E) :- ck_sub_term(X, E), compound(X), ir_gnot_constant_(X), !.
ir_gnot_constant_(bin(Op, _, B)) :- memberchk(Op, ['/', '%']), catch(ccl_const_eval(B, V), _, fail), V == 0.
ir_gnot_constant_(call(id(N), _)) :- atom(N), \+ sub_atom(N, 0, _, _, '__builtin_'), catch(ir_lookup(N, loc(_, T)), _, fail), catch(ccl_resolve_type(T, fn(_, _, _)), _, fail).
ir_gnot_constant_(id(N)) :- atom(N), \+ ccl_enum_value(N, _), catch(ir_lookup(N, loc(_, T)), _, fail), catch(ccl_resolve_type(T, R), _, fail), \+ R = fn(_, _, _), \+ R = arr(_, _).
%% ... the declaration's own warnings and, in a function, those that clang holds to the body's end (ir_warn_order/2)
%% SIZEOF OF A PARAMETER DECLARED AS AN ARRAY (1.6.107; clang's -Wsizeof-array-argument): `sizeof on array function parameter will
%% return size of 'int *' instead of 'int[4]'', with clang's note `declared here' at the parameter; the function's parameters of an
%% array type are kept as it is lowered ('$ir_arr_params')
ir_arr_params_note(Name, FL, Ps) :- findall(PN-T-I, ( nth0(I, Ps, P), ( P = param(T, PN) ; P = param(T, PN, _) ), atom(PN), catch(ccl_resolve_type(T, arr(_, _)), _, fail) ), L),
    nb_setval('$ir_arr_params', p(Name, FL, L)),
    findall(PN-I, ( nth0(I, Ps, P), ( P = param(_, PN) ; P = param(_, PN, _) ), atom(PN) ), AL), nb_setval('$ir_fn_params', p(Name, FL, AL)).   % ... and each parameter's index, for a note at its declaration (1.6.123)
ir_sizeof_param_warn(id(N)) :- atom(N), nb_current('$ir_arr_params', p(Fn, FL, L)), memberchk(N-T-I, L), catch(( ccl_resolve_type(T, arr(_, E)), ir_type_aka(ptr([], E), PS), ir_type_aka(T, AS) ), _, fail), !,
    ir_warn(sizeof_arr(PS, AS, param(Fn, FL, I, N))).
%% SIZEOF OVER SIZEOF THAT COUNTS NO ELEMENTS (1.6.123; clang's DiagnoseDivisionSizeofPointerOrArray, -Wsizeof-pointer-div and
%% -Wsizeof-array-div): `sizeof(p) / sizeof(X)' where p is a pointer -- a parameter declared as an array is one -- and X's type
%% is its pointee's, no pointer, is `'sizeof (p)' will return the size of the pointer, not the array itself' with the note `pointer
%% 'p' declared here'; and where the left operand is an array of one dimension whose elements are no characters and X's size is
%% not an element's, `expression does not compute the number of elements in this array; element type is 'int', not 'char'' with
%% the notes `array 'a' declared here' and `place parentheses around the 'sizeof(char)' expression to silence this warning'. The
%% read keeps no parentheses, so each is a candidate at its statement's line, the K-th of its operand's name, and the driver
%% finds it among the file's tokens, where a division whose operand stands in parentheses of its own says nothing
%% (dr_sizeof_div/5)
ir_sizeof_div_warn(E, R) :- ir_sizeof_operand_type(E, LT), ( R = sizeof_type(RT) -> RK = type ; R = sizeof(E2), ir_sizeof_operand_type(E2, RT), RK = expr ),
    ccl_resolve_type(LT, LR), ccl_resolve_type(RT, RR), nb_getval('$ir_line', L), ( E = id(N), atom(N) -> Nm = N ; Nm = none ),
    (   LR = ptr(_, PT) -> ( \+ RR = ptr(_, _), ck_same_type(PT, RT) -> ir_sizeof_decl_note(Nm, Note), ir_kw_warn(sizeof_ptr_div(Nm, Note), L) ; true )
    ;   LR = arr(_, ET), ccl_resolve_type(ET, ER), \+ ER = arr(_, _), \+ ir_plain_char(ER), ccl_size_of(ET, ES), ccl_size_of(RT, RS), ES =\= RS
    ->  ir_type_aka(ET, ETx), ir_type_aka(RT, RTx), ( RK == type -> ir_type_text(RT, RTp) ; RTp = expr ), ir_sizeof_decl_note(Nm, Note), ir_kw_warn(sizeof_arr_div(Nm, ETx, RTx, RTp, Note), L)
    ;   true ).
ir_sizeof_operand_type(E, T) :- ccl_type_of(E, T0), T0 \== unknown, ccl_unref(T0, T).
ir_plain_char(base(_, S)) :- is_list(S), memberchk(char, S).
%% ... the operand's declaration, for the note: a local's line, a parameter's place in its function, a global's line
ir_sizeof_decl_note(none, none) :- !.
ir_sizeof_decl_note(Nm, Note) :-
    (   nb_current('$ir_ldecl', Ls), memberchk(Nm-DL, Ls) -> Note = line(DL)
    ;   nb_current('$ir_fn_params', p(Fn, FL, Ps)), nb_current('$ir_fn', Fn0), Fn0 == Fn, memberchk(Nm-I, Ps) -> Note = param(Fn, FL, I, Nm)
    ;   nb_current('$ir_gdecl', Gs), memberchk(Nm-DL, Gs) -> Note = line(DL)
    ;   Note = none ).
%% CLANG'S -Wabsolute-value IN C (1.6.123; Sema's CheckAbsoluteValueFunction): a call of abs, labs, llabs, fabsf, fabs, fabsl,
%% cabsf, cabs or cabsl, or of its __builtin_ form, is held to its one argument's own type, before the conversion to the
%% parameter's. An unsigned argument, a _Bool among them, is `taking the absolute value of unsigned type 'unsigned int' has no
%% effect' with the note `remove the call to 'abs' since unsigned values cannot be negative'; an argument of the function's kind and wider than its
%% parameter is `absolute value function 'abs' given an argument of type 'long' but has parameter of type 'int' which may cause
%% truncation of value'; and an argument of another kind is `using integer absolute value function 'abs' when argument is of
%% floating point type'. The note names the function that fits, `use function 'labs' instead': the first of the argument's kind,
%% from the called one's rank up, whose parameter holds the argument, a later one of the argument's very type before it
%% (getBestAbsFunction); a second note names the header where no declaration of the name is in scope, and a name that is declared
%% and is no function has no note. Each is said at once, before the argument's own conversion's words
ir_abs_fn(F, Pre, K, I) :- atom(F), ( atom_concat('__builtin_', B, F) -> Pre = '__builtin_' ; B = F, Pre = '' ), ir_abs_table(B, K, I), !.
ir_abs_table(abs, int, 1).  ir_abs_table(labs, int, 2).  ir_abs_table(llabs, int, 3).
ir_abs_table(fabsf, fp, 1).  ir_abs_table(fabs, fp, 2).  ir_abs_table(fabsl, fp, 3).
ir_abs_table(cabsf, cx, 1).  ir_abs_table(cabs, cx, 2).  ir_abs_table(cabsl, cx, 3).
ir_abs_param(int, 1, base([], [int])).  ir_abs_param(int, 2, base([], [long])).  ir_abs_param(int, 3, base([], [long, long])).
ir_abs_param(fp, 1, base([], [float])).  ir_abs_param(fp, 2, base([], [double])).  ir_abs_param(fp, 3, base([], [long, double])).
ir_abs_param(cx, 1, base([], ['_Complex', float])).  ir_abs_param(cx, 2, base([], ['_Complex', double])).  ir_abs_param(cx, 3, base([], ['_Complex', long, double])).
ir_abs_words(int, integer).  ir_abs_words(fp, 'floating point').  ir_abs_words(cx, complex).
ir_abs_header(int, 'stdlib.h').  ir_abs_header(fp, 'math.h').  ir_abs_header(cx, 'complex.h').
ir_abs_warn(F, Pre, K, I, A) :- ( Pre == '' -> ir_declared_type(F, FT), ccl_resolve_type(FT, fn(_, _, _)) ; true ),
    ccl_type_of(A, TA0), TA0 \== unknown, ccl_unref(TA0, TA1), ir_abs_arg_type(A, TA1, TA), ccl_resolve_type(TA, R),
    (   ir_abs_unsigned(R) -> ir_type_aka(TA, S), ir_warn(abs_unsigned(S, F))
    ;   ir_abs_kind(R, AK), ccl_size_of(R, ASz), ir_abs_param(K, I, PT), ccl_size_of(PT, PSz),
        (   AK == K -> ( ASz =< PSz -> true ; ir_abs_text(TA, S), ir_type_aka(PT, PS), ( ir_abs_best(K, I, R, ASz, J) -> ir_abs_note(Pre, K, J, Note) ; Note = none ), ir_warn(abs_small(F, S, PS, Note)) )
        ;   ir_abs_best(AK, 1, R, ASz, J) -> ir_abs_note(Pre, AK, J, Note), ir_abs_words(K, KW), ir_abs_words(AK, AW), ir_warn(abs_kind(F, KW, AW, Note))
        ;   true ) ).
ir_abs_unsigned(R) :- ccl_cast_shape(R, _, Sg), Sg \== true.
ir_abs_text(T, S) :- ( T = base(Q, Sp), is_list(Sp), memberchk('_Complex', Sp) -> ccl_specs_without(Sp, '_Complex', S1), ir_type_aka(base(Q, ['_Complex'|S1]), S) ; ir_type_aka(T, S) ).   % a complex type as clang prints it, `_Complex double'
ir_abs_kind(R, int) :- ccl_cast_shape(R, _, _), !.
ir_abs_kind(R, fp) :- ccl_is_float(R), !.
ir_abs_kind(base(_, S), cx) :- is_list(S), memberchk('_Complex', S).
ir_abs_best(K, I0, R, ASz, J) :- findall(I-PT, ( between(I0, 3, I), ir_abs_param(K, I, PT), ccl_size_of(PT, PSz), PSz >= ASz ), [J0-_|More]), ( member(J1-PT1, More), ir_abs_same(PT1, R) -> J = J1 ; J = J0 ).
ir_abs_same(PT, R) :- ir_type_text(PT, X), ir_type_text(R, Y), X == Y.   % a qualified argument's type is no parameter's very type: `volatile long long' takes `labs'
%% ... the argument's own type: an lvalue's with its qualifiers, a value's with none
ir_abs_arg_type(A, T0, T) :- ( nonvar(A), ( A = id(_) ; A = member(_, _) ; A = arrow(_, _) ; A = deref(_) ; A = index(_, _) ) -> T = T0 ; T0 = base(Q, S), Q \== [], is_list(S) -> T = base([], S) ; T = T0 ).
ir_abs_note(Pre, K, J, Note) :- ir_abs_table(B, K, J), atom_concat(Pre, B, N),
    (   Pre \== '' -> Note = use(N)
    ;   ir_declared_type(N, T) -> ( catch(ccl_resolve_type(T, fn(_, _, _)), _, fail) -> Note = use(N) ; Note = none )
    ;   ir_abs_header(K, H), Note = use(N, H) ).
%% ... a name's declared type, a local's, a global's or a declared function's, with no note of a use (ir_lookup/2 notes one)
ir_declared_type(N, T) :- ( nb_getval('$ir_env', E), ir_in_frames(E, N, loc(_, T0)) -> T = T0 ; nb_getval('$ir_gmap', G), memberchk(N-T0, G) -> T = T0 ; ccl_declared(N, T) ), !.
%% A LOGICAL NOT ON THE LEFT OF A COMPARISON (1.6.123; clang's diagnoseLogicalNotOnLHSofCheck, -Wlogical-not-parentheses): `!a == b',
%% `!a < b' and `!a & b', where neither `a' nor the right operand is known to have a boolean value (Expr's
%% isKnownToHaveBooleanValue: a _Bool, a comparison, a logical operator, a `!', and what is made of them), is `logical not is only
%% applied to the left hand side of this comparison' (`this bitwise operator') with clang's two notes. `(!a) == b' is none, and the
%% read keeps no parentheses: every such operator is counted at its statement's line, said or not, and the driver finds the K-th
%% among the file's tokens (dr_lnot_match/4), its `!''s line, and says none where parentheses wrap the left operand
ir_lnot_warn(Op, not(X), B) :- !, nb_getval('$ir_line', L),
    ( integer(L), L > 0 -> ir_kw_count(lnot(Op), L, N), ( \+ ir_known_bool(B), \+ ir_known_bool(X) -> ( Op == '&' -> K = 'bitwise operator' ; K = comparison ), ir_warn(lnot(Op, K, N)) ; true ) ; true ).
ir_lnot_warn(_, _, _).
ir_kw_count(W0, L, N) :- W0 =.. [F|As], ( nb_current('$ir_fn', Fn) -> true ; Fn = none ), ( nb_current('$ir_kw_seen', S0) -> true ; S0 = [] ),
    Key = k(Fn, F, As, L), ( memberchk(Key-N0, S0) -> N is N0 + 1 ; N = 1 ), nb_setval('$ir_kw_seen', [Key-N|S0]).
ir_known_bool(E) :- catch(ccl_type_of(E, T), _, fail), T \== unknown, !, ir_bool_valued(E, T).
ir_known_bool(E) :- ir_bool_valued(E, none).
%% A DANGLING ELSE (1.6.123; clang's parser, -Wdangling-else): an if with no else whose statement, with no braces, ends in the
%% else of an inner if -- the if itself, or the body of a while or a for, as clang's ParseStatement hands the place on -- is `add
%% explicit braces to avoid dangling else' at that else, whose line the driver finds among the file's tokens (dr_if_else/3)
ir_trailing_else(if(L, _, _, E), L) :- E \== none, !.
ir_trailing_else(while(_, _, S), L) :- !, ir_trailing_else(S, L).
ir_trailing_else(for(_, _, _, _, S), L) :- !, ir_trailing_else(S, L).
%% A PASSED ARGUMENT'S WARNING AND ITS PARAMETER (1.6.106): clang's note `passing argument to parameter 'p' here' at the parameter
%% of the callee's declaration that the call sees, the last one before it ('$ir_fdecls', the items in their order); the call's
%% callee and count ('$ir_call_note', a nested call's its own) and the argument's index and parameter name ('$ir_arg_note')
ir_fdecl_note(Name, FL) :- ( atom(Name), integer(FL), FL > 0 -> ( nb_current('$ir_fdecls', Ds) -> true ; Ds = [] ), nb_setval('$ir_fdecls', [Name-FL|Ds]) ; true ).
ir_fdecl_vars(Vs, GL) :- forall(( member(V, Vs), V = var(N, T, _), atom(N), catch(ccl_resolve_type(T, fn(FR, FP, FV)), _, fail) ), ( ir_fdecl_note(N, GL), ir_seen_fn_note(N, fn(FR, FP, FV), GL, declaration) )).   % a C prototype is a declaration
ir_args_noted(Callee, Ps, G) :- ( nb_current('$ir_call_note', O) -> true ; O = none ), length(Ps, NP), nb_setval('$ir_call_note', c(Callee, NP)),
    ( call(G) -> nb_setval('$ir_call_note', O) ; nb_setval('$ir_call_note', O), fail ).
ir_arg_note(Ps, PN) :-
    (   nb_current('$ir_call_note', c(Callee, NP)), atom(Callee), atom_concat('@', C, Callee), nb_current('$ir_fdecls', Ds), memberchk(C-DL, Ds)
    ->  length(Ps, Rem), I is NP - Rem - 1, nb_setval('$ir_arg_note', a(C, DL, I, PN))
    ;   nb_setval('$ir_arg_note', none) ).
ir_late_warns(L) :- ( nb_current('$ir_warnings', Ws) -> true ; Ws = [] ),
    (   \+ nb_getval('$ir_fn', file), nb_current('$ir_fn_wmark', M), integer(M), length(Ws, N), K is N - M, K >= 0, length(New, K), append(New, Old, Ws)
    ->  findall(W, ( member(W, New), ( W = w(_, _, L) -> true ; \+ ir_warn_at_once(W) ) ), Late), findall(W, ( member(W, New), \+ W = w(_, _, L), ir_warn_at_once(W) ), Keep), append(Keep, Old, Rest)
    ;   ir_late_split(Ws, L, Late, Rest) ),
    nb_setval('$ir_warnings', Rest), nb_setval('$ir_late_warns', Late).
ir_late_split([w(W, P, L)|Ws], L, [w(W, P, L)|Late], Rest) :- !, ir_late_split(Ws, L, Late, Rest).
ir_late_split(Ws, _, [], Ws).
%% A GLOBAL'S INITIALIZER THAT NAMES WHAT NOTHING DECLARES is clang's words at the declaration's line (1.6.74; C17 6.5.1/2,
%% [basic.lookup]/1): `int g = undeclared_thing;' and an array's item of it were `not lowered yet: global_init(id(...))' at no line,
%% in C and in C++
ir_ginit_undeclared(E, N) :- ck_sub_term(X, E), compound(X), X = id(N), atom(N), \+ ir_lookup(N, _), \+ ccl_enum_value(N, _), \+ ccl_func_name(N), !.
%% a scalar type: no aggregate, no vector, no complex, no pointer to member -- each of which has its own braced form
ir_gscalar(T1) :- \+ T1 = base(_, [struct(_, _)]), \+ T1 = base(_, [union(_, _)]), \+ T1 = arr(_, _), \+ T1 = base(_, [vec(_, _, _)]), \+ T1 = memptr(_, _, _), \+ ccl_is_complex(T1).
%% AN ADDRESS CONSTANT (C17 6.6/9, [expr.const]; 0.208): a pointer to a static object made by an array's name or a member array's,
%% decayed, by an element's or a member's address, and by an integer constant added or taken -- its object's symbol and a byte
%% offset, `getelementptr inbounds (i8, ptr @arr, i64 8)'. `int *p = arr;', `arr + 2', `&arr[3]', `&s[1].m[2]' and `char *q = buf;'
%% at file scope were refused, `global_init', where only `&x', `&x.m', a literal and a function's address were taken
ir_gaddr(cast(_, E), Ref, Off) :- !, ir_gaddr(E, Ref, Off).
ir_gaddr(ccast(_, _, E), Ref, Off) :- !, ir_gaddr(E, Ref, Off).
ir_gaddr(addr(L), Ref, Off) :- !, ir_glval(L, Ref, Off, _).
ir_gaddr(bin(Op, A, K), Ref, Off) :- memberchk(Op, ['+', '-']), ir_gint_const(K, V), !, ir_gaddr_elem(A, Ref, Off0, ES), ( Op == '+' -> Off is Off0 + V * ES ; Off is Off0 - V * ES ).
ir_gaddr(bin('+', K, A), Ref, Off) :- ir_gint_const(K, V), !, ir_gaddr_elem(A, Ref, Off0, ES), Off is Off0 + V * ES.
ir_gaddr(L, Ref, Off) :- ir_glval(L, Ref, Off, T), ccl_resolve_type(T, arr(_, _)).   % an array decayed to its first element's address
%% an address constant and the size of what it points to
ir_gaddr_elem(A, Ref, Off, ES) :- ir_gaddr(A, Ref, Off), catch(ccl_type_of(A, AT), _, fail), ccl_resolve_type(AT, RT), ( RT = ptr(_, ET) ; RT = arr(_, ET) ), ccl_size_of(ET, ES), !.
%% a static object's lvalue: its symbol, its byte offset, its type
ir_glval(id(N), Ref, 0, T) :- ir_static_local_sym(N, T, Ref), !.
ir_glval(id(N), Ref, 0, T) :- ccl_declared(N, T), \+ ccl_resolve_type(T, fn(_, _, _)), ir_gname(N, T, S), atom_concat('@', S, Ref).
ir_glval(index(E, I), Ref, Off, ET) :- ir_glval(E, Ref, Off0, AT), ccl_resolve_type(AT, arr(_, ET)), ir_gint_const(I, V), ccl_size_of(ET, ES), Off is Off0 + V * ES.
ir_glval(member(E, F), Ref, Off, FT) :- ir_glval(E, Ref, Off0, T), ccl_resolve_type(T, R), ccl_offset_member_of(R, F, FT, MO), Off is Off0 + MO.
ir_static_local_sym(N, T, Ref) :- atom(N), nb_current('$ir_env', E), catch(ir_in_frames(E, N, loc(Ref, T)), _, fail), atom(Ref), sub_atom(Ref, 0, 1, _, '@'), !.
ir_gaddr_text(Ref, 0, Ref) :- !.
ir_gaddr_text(Ref, Off, C) :- atomic_list_concat(['getelementptr inbounds (i8, ptr ', Ref, ', i64 ', Off, ')'], C).
ir_complex_text(big(A), _, T) :- !, ir_big_text(A, T).
ir_complex_text(V, EL, A) :- ( ir_fp_ll(EL) -> ir_fp_text(V, EL, A) ; V = bv(_, _, _) -> ir_bv_trunc(V, N), ir_complex_text(N, EL, A) ; A is truncate(V) ).   % an integer complex's components are integers (0.103); a floating constant truncates as a conversion does
ir_big_text(A, V) :- ( sub_atom(A, 0, 2, _, '0x') -> sub_atom(A, 2, _, 0, H), atom_concat('u0x', H, V) ; V = A ).
%% a literal shorter than its array is ZERO-FILLED to the bound (C's rule: `char s[33] = "abc"'), and one that fills
%% it exactly has no terminator; a bound the literal alone gives takes its one `\00' -- the constant's type must be
%% the global's, and `[17 x i8]' into a `[33 x i8]' was refused by LLVM (libc++'s __num_get_base::__src[33])
ir_wide_lit(wstr(S), S, i32).
ir_wide_lit(u32str(S), S, i32).
ir_wide_lit(u16str(S), S, i16).
ir_str_tail(NE, S, Tail) :- ir_arr_count(NE, K), length(S, L), Z is K - L, Z >= 0, !, ir_zeros(Z, Tail).
ir_str_tail(_, _, '\\00').
ir_zeros(0, '') :- !.
ir_zeros(N, Z) :- N1 is N - 1, ir_zeros(N1, Z1), atom_concat('\\00', Z1, Z).
%% AN ARRAY'S BOUND IS A CONSTANT EXPRESSION (0.179; C 6.7.6.2/1, [dcl.array]/1): its count, a literal's or the fold of any other,
%% as the layout and the LLVM type read it (ccl_size_align/3, ir_type_/2) -- a global's constant, the call ABI's leaves and the
%% debug subrange took a literal alone, and `long arr[1 + 1] = { 7, 16 };' at file scope was refused, global_init
ir_arr_count(int(K), K) :- integer(K), !.
ir_arr_count(NE, K) :- NE \== none, catch(once(ccl_const_eval(NE, K)), _, fail), integer(K).
%% a pointer type, and an integer constant under the pointer casts around it (0.179, ir_gconst/3)
ir_gptr_type(T) :- ccl_resolve_type(T, T1), T1 = ptr(_, _), !.
ir_gint_const(cast(T, E), V) :- ir_gptr_type(T), !, ir_gint_const(E, V).
ir_gint_const(E, V) :- E \= init(_), E \= str(_), E \= u8str(_), E \= compound_lit(_, _), catch(once(ccl_const_eval(E, V)), _, fail), integer(V).
ir_int_of_float(T, F, C) :- ccl_resolve_type(T, RT), ccl_cast_shape(RT, _, _), ir_fp_int(T, F, V), ( integer(V) -> atom_number(C, V) ; V = big(A), ir_big_text(A, C) ).
%% a global's constant with its type: a union initialized takes the literal
%% type of the member given, padded to the union's size
ir_gconst_typed(Init, T, LL, C) :- ir_type(T, LL0), ir_gconst_t(Init, T, LL0, LL, C).
%% A HOLDER'S TYPE FOLLOWS ITS CONSTANTS' TYPES (0.203; C 6.7.9/17, as clang types it): a union's constant has the literal type of
%% the member given, and a struct or an array that holds a constant of another type than its element's is LLVM's packed literal
%% struct of its constants' types, the padding before each explicit at the offset its named type has; else the named type, LL0.
%% `static struct S g = { 1, { .i = 5 }, 2 };' over a union of a char, an int and a long long was `{ i64 } { i32 5, ... }', which
%% LLVM refused, so a static table of tagged unions did not build
%% A REFERENCE AT NAMESPACE SCOPE IS ITS OBJECT'S ADDRESS (1.6.131; [dcl.init.ref]/5, [basic.start.static]/2): `int &r = g;', `int &m =
%% s.a;' and `int &e = arr[2];' over objects of static storage are constant initializations, the address that `int *p = &s.a;'
%% has; each was `not lowered yet: global_init(...)', the initializer asked as a value of the reference's type
ir_gconst_t(V, T, LL0, LL0, C) :- nonvar(V), ccl_lang(cpp), catch(ccl_resolve_type(T, RT), _, fail), ( RT = ref(_, OT) ; RT = rref(_, OT) ),
    ir_gref_object(V), !, ir_gconst(addr(V), ptr([], OT), C).
%% ... AND ONE BOUND TO A CONSTANT IS THE ADDRESS OF A TEMPORARY OF STATIC STORAGE ([class.temporary]/6, [basic.stc.static]): `const
%% int &lit = 42;' and `const double &d = 2.5;' name an object of the unit's that holds the value, made as a compound literal's
%% is (ir_ref_temp_global/3); it was `@lit = global ptr 42', which LLVM's parser refused
ir_gconst_t(V, T, LL0, LL0, C) :- nonvar(V), ccl_lang(cpp), catch(ccl_resolve_type(T, RT), _, fail), ( RT = ref(_, OT) ; RT = rref(_, OT) ),
    V \= addr(_), V \= init(_), catch(ccl_resolve_type(OT, OR), _, fail), OR = base(_, _), \+ ir_named_type(OR), !, ir_ref_temp_global(OT, V, C).
ir_gconst_t(V, T, LL0, LL0, C) :- nonvar(V), V = init([item([], E)]), ir_char_array_lit(T, E), !, ir_gconst(E, T, C).   % a literal in braces is the literal (0.302): its bytes went to the array's first element as an address
ir_gconst_t(V0, T, LL0, LL, C) :- ( nonvar(V0), V0 = compound_lit(_, V) -> true ; V = V0 ), nonvar(V), V = init(Items0), ccl_resolve_type(T, T1), ir_gconst_aggregate(T1), !,
    ( ccl_lang(c) -> ir_io_ranges(global, Items0, ItemsR), ir_io_deep(T1, ItemsR, Items1) ; Items1 = Items0 ), ir_gconst_agg(T1, Items1, LL0, LL, C).   % a positional item after a deep designator in its place (1.6.115, ir_io_deep/3)
%% A FLEXIBLE ARRAY MEMBER'S INITIALIZER (1.6.25; GNU's extension, which clang takes): its items, or a literal's bytes and
%% the terminator, make it an array of their count, `[3 x i32]', so its struct's constant is the literal struct of its
%% constants' types (above), `{ i32 3, [3 x i32] [...] }' as clang lays it, and the object's type and size stay the
%% struct's own; it was refused, `global_init(arr(none, ...))'. A designated item leaves it refused
ir_gconst_t(V0, T, _, LL, C) :- ( nonvar(V0), V0 = compound_lit(_, V) -> true ; V = V0 ), nonvar(V), ccl_resolve_type(T, arr(none, E)), ir_flex_count(V, K), !,
    ir_type(arr(int(K), E), LL1), ( V = init(Items) -> ir_gconst_agg(arr(int(K), E), Items, LL1, LL, C) ; LL = LL1, ir_gconst(V, arr(int(K), E), C) ).
ir_gconst_t(V, T, LL0, LL0, C) :- ir_gconst(V, T, C).
ir_ref_temp_global(OT, V, Ref) :- ir_type(OT, LL0), ir_gconst_t(V, OT, LL0, LL, C), nb_getval('$ir_strings', Ss), length(Ss, K),
    atomic_list_concat(['@.reftemp.', K], Ref), atomic_list_concat([Ref, ' = internal global ', LL, ' ', C], Def), nb_setval('$ir_strings', [Def|Ss]).
ir_named_type(base(_, [S])) :- compound(S), functor(S, F, _), memberchk(F, [struct, union]).
%% the object that a reference at namespace scope names: a name, a member of one, an element of one at a constant place
ir_gref_object(id(N)) :- atom(N).
ir_gref_object(member(E, M)) :- atom(M), ir_gref_object(E).
ir_gref_object(index(E, I)) :- ir_gref_object(E), catch(once(ccl_const_eval(I, K)), _, fail), integer(K).
%% A COMPOUND LITERAL AT FILE SCOPE (1.6.94; C17 6.5.2.5/5, static storage): an internal global of its own, its constant the one
%% a global of its type would have; its name is clang's, `.compoundliteral', with the unit's count of such texts
ir_complit_global(CT, I, Ref) :- ir_type(CT, LL0), ir_gconst_t(compound_lit(CT, I), CT, LL0, LL, C), nb_getval('$ir_strings', Ss), length(Ss, K),
    atomic_list_concat(['@.compoundliteral.', K], Ref), atomic_list_concat([Ref, ' = internal global ', LL, ' ', C], Def), nb_setval('$ir_strings', [Def|Ss]).
ir_flex_count(init(Items), K) :- Items \== [], forall(member(I, Items), I = item([], _)), length(Items, K).
ir_flex_count(str(S), K) :- is_list(S), length(S, K0), K is K0 + 1.
ir_gconst_aggregate(arr(NE, _)) :- ir_arr_count(NE, _).
ir_gconst_aggregate(base(_, [struct(_, _)])).
ir_gconst_aggregate(base(_, [union(_, _)])).
ir_gconst_agg(T1, Items0, _, LL, C) :- T1 = base(_, [union(_, _)]), !,
    ( append(Pre, [item([], _)|_], Items0), Pre = [_|_], ccl_lang(c) -> ir_excess_warn(excess_elements(union)), Items1 = Pre   % C's warning, the items before the excess one (1.6.104)
    ; append(_, [_, item([], _)|_], Items0) -> ir_init_refuse(excess_elements(union)) ; Items1 = Items0 ),   % one item by its place, the first (0.302, as a local's): the rest were dropped
    ccl_init_norm(T1, Items1, Items), ir_gunion(Items, T1, LL, C).
ir_gconst_agg(T1, Items0, LL0, LL, C) :- T1 = base(_, [struct(_, _)]), !, ir_reorder_list(T1, Items0), ir_gelide_pre(T1, Items0, ItemsP), ir_gexcess_cut(T1, ItemsP, ItemsC), ccl_init_norm(T1, ItemsC, Items), ir_gstruct_t(Items, T1, LL0, LL, C).
ir_gconst_agg(arr(NE, E), Items0, LL0, LL, C) :- ir_arr_count(NE, K),
    forall(member(item([at(X)|_], _), Items0), ir_at_index(arr(NE, E), X, _)),   % each designator within the bounds (0.302): the list made positional ran past them
    ir_gelide_pre(arr(NE, E), Items0, ItemsP), ir_gexcess_cut(arr(NE, E), ItemsP, ItemsC), ccl_init_norm(arr(NE, E), ItemsC, Items), ir_type(E, EL),
    ccl_arr_elide(Items, E, Items1), ir_gitems(Items1, K, E, EL, Ts), ir_gtyped_body(Ts, Body),
    (   \+ ( member(X-Y-_, Ts), X \== Y ) -> LL = LL0, atomic_list_concat(['[', Body, ']'], C)
    ;   ir_gtypes(Ts, Types), atomic_list_concat(['<{ ', Types, ' }>'], LL), atomic_list_concat(['<{ ', Body, ' }>'], C) ).
%% ... C'S EXCESS ITEM ENDS A GLOBAL'S LIST BEFORE ITS DESIGNATORS ARE PLACED (1.6.104): clang drops the items from the first
%% positional one past the bound or the last member on, a designated one after it too -- `int g[2] = {1, 2, 3, [0] = 9};' keeps
%% g[0] 1 -- and the list made positional (ccl_init_norm/3) had placed the designator before the bound was met. A list whose
%% items are elided into its elements' braces is counted by no such walk and goes on as before (ir_gitems/5, ir_gvalues/4)
ir_gexcess_cut(T1, Items0, Items) :- ccl_lang(c), member(item([_|_], _), Items0), ir_gcut_shape(T1, K, Ms, RK),
    catch(ir_gcut(Items0, T1, K, Ms, 0, Pre), _, fail), Pre \== Items0, !, ir_excess_warn(excess_elements(RK)), Items = Pre.
ir_gexcess_cut(_, Items, Items).
%% ... AND A LIST WHOSE POSITIONAL ITEMS ARE ELIDED INTO ITS ELEMENTS' OR MEMBERS' BRACES BEFORE A DESIGNATOR (1.6.113; C17 6.7.9/17,
%% /20): the items before the first designator are braced first, each element or member taking the items that it needs
%% (ccl_arr_elide/3, ccl_elide_members/4), so that the designator lands where the cursor reached: `struct p g[2] = {1, 2, 3, 4,
%% [0].a = 9};' is {{9, 2}, {3, 4}}, as clang and a local have it, and `struct q g3 = {1, 2, 3, .x.b = 7};' says no excess. The list
%% made positional took each scalar for a whole element: g was {{9, 0}, {2, 3}}, a static local's too
ir_gelide_pre(T1, Items0, Items) :- ccl_lang(c), once(append(Pre, [item([D|Ds], V)|Post], Items0)), Pre \== [], !,
    ir_gelide_items(T1, Pre, PreE), append(PreE, [item([D|Ds], V)|Post], Items).
ir_gelide_pre(_, Items, Items).
ir_gelide_items(arr(_, E), Pre, PreE) :- !, ccl_arr_elide(Pre, E, PreE).
ir_gelide_items(T1, Pre, PreE) :- ccl_members_of(T1, Ms0), ccl_initialized_members(Ms0, Ms), ccl_elide_members(Ms, Pre, Sub, Rest), append(Sub, Rest, PreE).
ir_gcut_shape(arr(NE, _), K, none, array) :- ir_arr_count(NE, K), !.
ir_gcut_shape(T1, K, Ms, struct) :- T1 = base(_, [struct(_, _)]), ccl_members_of(T1, Ms), length(Ms, K).
ir_gcut([], _, _, _, _, []).
ir_gcut([item([], _)|_], _, K, _, P, []) :- P >= K, !.
ir_gcut([item([], V)|Is], T1, K, Ms, P, [item([], V)|Out]) :- !, \+ ir_gcut_elided(T1, Ms, P, V), P1 is P + 1, ir_gcut(Is, T1, K, Ms, P1, Out).
ir_gcut([item([D|Ds], V)|Is], T1, K, Ms, _, [item([D|Ds], V)|Out]) :- ir_gcut_at(T1, Ms, D, P0), Ds == [], \+ ir_gcut_elided(T1, Ms, P0, V), P1 is P0 + 1, ir_gcut(Is, T1, K, Ms, P1, Out).   % a designated item elided into its element's braces, `[1] = 7, 8, 9', or one that names a member of a member, is counted by no such walk
ir_gcut_at(arr(NE, E), _, at(X), P) :- !, ir_at_index(arr(NE, E), X, P).
ir_gcut_at(_, Ms, field(F), P) :- is_list(Ms), ccl_member_pos(Ms, F, 0, P).
ir_gcut_elided(_, _, _, V) :- ( V = init(_) ; V = str(_) ), !, fail.
ir_gcut_elided(arr(_, E), _, _, _) :- !, ccl_resolve_type(E, R), ( R = arr(_, _) ; R = base(_, [struct(_, _)]) ; R = base(_, [union(_, _)]) ), !.
ir_gcut_elided(_, Ms, P, _) :- P1 is P + 1, ccl_nth(P1, Ms, member(MT, _, _)), ccl_resolve_type(MT, R), ( R = arr(_, _) ; R = base(_, [struct(_, _)]) ; R = base(_, [union(_, _)]) ), !.
ir_gtyped_body(Ts, Body) :- findall(P, ( member(_-L-K, Ts), atomic_list_concat([L, ' ', K], P) ), Ps), ir_join(Ps, ', ', Body).
ir_gtypes(Ts, Types) :- findall(L, member(_-L-_, Ts), Ls), ir_join(Ls, ', ', Types).
ir_galign(T, Al) :- ccl_resolve_type(T, T1),
    (   ir_aligned_q(T1, A0) -> ( ccl_size_align(T1, _, A1) -> A is max(A0, A1) ; A = A0 ), atomic_list_concat([', align ', A], Al)
    ;   ir_laid_tag(T1), ccl_size_align(T1, _, A) -> atomic_list_concat([', align ', A], Al)
    ;   T1 = arr(_, _), catch(ccl_size_align(T1, Sz, A0), _, fail), integer(Sz), Sz > 0, integer(A0)   % AN ARRAY'S AS CLANG WRITES IT (1.6.119): on x86-64 one of
    ->  ( ir_arch(sysv), Sz >= 16 -> A is max(A0, 16) ; A = A0 ), atomic_list_concat([', align ', A], Al)   % 16 bytes or more at least 16 (the psABI's), elsewhere its element's; LLVM raised one past 16 bytes to 16 everywhere
    ;   Al = '' ).
%% an array's elements, each `ElementType-ConstantType-Constant'
ir_gitems([], 0, _, _, []) :- !.
ir_gitems([_|_], 0, _, _, []) :- ccl_lang(c), !, ir_excess_warn(excess_elements(array)).   % C's warning, the items past the bound dropped (1.6.104)
ir_gitems([_|_], 0, _, _, _) :- !, ir_init_refuse(excess_elements(array)).   % AN ITEM PAST THE BOUND (0.302): the count went below zero, and the clause below made zeros until the stack was gone -- finding 33, two minutes and 1.3 GB for `defs[2] = {{"a", 0}, {"b", 1}, {"c", 0}}'
ir_gitems([], K, E, EL, [EL-EL-Z|Zs]) :- ir_type(E, _), ir_null_const(E, EL, Z), K1 is K - 1, ir_gitems([], K1, E, EL, Zs).
ir_gitems([item(_, V)|Is], K, E, EL, [EL-L-C|Ps]) :- ir_gconst_t(V, E, EL, L, C), K1 is K - 1, ir_gitems(Is, K1, E, EL, Ps).
%% a struct constant over its shape: a plain member's constant, a run of
%% bitfields packed into its bytes, padding zero
ir_gstruct_t(Items0, ST, SLL, LL, C) :-
    ccl_members_of(ST, Ms), ir_gelide(Items0, Ms, 0, Items), ir_gvalues(Items, Ms, 0, Vals),
    nb_getval('$ir_maps', Maps), memberchk(SLL-shape(Elems, Map), Maps),
    ir_gelems(Elems, 0, Map, Vals, Ts), nb_getval('$ir_packed', Pks), ( memberchk(SLL, Pks) -> Mode = packed ; Mode = natural ),
    (   \+ ( member(X-Y-_, Ts), X \== Y )
    ->  LL = SLL, ir_gtyped_body(Ts, Body), ( Mode == packed -> atomic_list_concat(['<{ ', Body, ' }>'], C) ; atomic_list_concat(['{ ', Body, ' }'], C) )   % a packed struct's constant is LLVM's packed one (0.203)
    ;   ( Mode == packed -> Ts1 = Ts ; ir_gnat_padded(Ts, 0, Map, 0, Ts1) ),
        ir_gtyped_body(Ts1, Body), ir_gtypes(Ts1, Types), atomic_list_concat(['<{ ', Types, ' }>'], LL), atomic_list_concat(['<{ ', Body, ' }>'], C) ).
ir_gstruct(Items, ST, C) :- ir_type(ST, SLL), ir_gstruct_t(Items, ST, SLL, _, C).
%% a natural shape's elements at the offsets LLVM gives them -- each at its alignment -- the padding before each made explicit,
%% for a packed literal struct of other types of one size each
ir_gnat_padded([], _, _, _, []).
ir_gnat_padded([E-L-K|Ts], Idx, Map, Cur, Out) :-
    ir_gelem_size_align(E, Idx, Map, S, A), Off is (Cur + A - 1) // A * A, Gap is Off - Cur,
    ( Gap > 0 -> atomic_list_concat(['[', Gap, ' x i8]'], G), Out = [G-G-zeroinitializer, E-L-K|Out1] ; Out = [E-L-K|Out1] ),
    Cur1 is Off + S, Idx1 is Idx + 1, ir_gnat_padded(Ts, Idx1, Map, Cur1, Out1).
ir_gelem_size_align(E, Idx, Map, S, A) :-
    findall(M, ( member(M, Map), M = m(_, Idx, _, _) ), Here),
    (   Here = [m(_, _, MT, none)], \+ sub_atom(E, 0, 2, _, '<{') -> ccl_resolve_type(MT, T1), ccl_size_align(T1, S, _), ir_type_ll_align(MT, A)
    ;   Here = [m(_, _, MT, none)] -> ccl_resolve_type(MT, T1), ccl_data_size(T1, S), A = 1
    ;   ir_array_count(E, S), A = 1 ), !.
%% BRACE ELISION in a GLOBAL's constant too (0.91's rule for a local and the desugaring, 0.110): `static constexpr
%% std::array<K, 2> ks{K::a, K::c}' -- the array member takes as many of the items that follow as it has elements
ir_gelide([], _, _, []).
ir_gelide([item([], V)|Is], Ms, I, [item([], init(Sub))|Out]) :- V \= init(_), I1 is I + 1,   % an array member whose elements are records or arrays, given a scalar: its elements' items, each in turn (0.285)
    ccl_nth(I1, Ms, member(MT, _, _)), ccl_resolve_type(MT, arr(B, ET)), catch(ccl_const_eval(B, K), _, fail), K >= 1,
    ccl_elem_elided(ET, V), !,
    ccl_elide_elems(K, ET, [item([], V)|Is], Sub, Rest), ir_gelide(Rest, Ms, I1, Out).
ir_gelide([item([], V)|Is], Ms, I, [item([], init(Sub))|Out]) :- V \= init(_), I1 is I + 1,
    ccl_nth(I1, Ms, member(MT, _, _)), ccl_resolve_type(MT, arr(B, ET)), catch(ccl_const_eval(B, K), _, fail), K >= 1,
    ( K > 1, length(Ms, NM), length(Is, NI), NI > NM - I1 -> true ; ccl_elided_item(V, ET) ), !,   % ... or a scalar for an array of scalars (0.164)
    K1 is K - 1, ir_elide_take(K1, Is, More, Rest), findall(item([], W), member(W, [V|More]), Sub), ir_gelide(Rest, Ms, I1, Out).
ir_gelide([item([], V)|Is], Ms, I, [item([], init(Sub))|Out]) :- I1 is I + 1,   % ... and a struct or union member's (0.194)
    ccl_nth(I1, Ms, member(MT, _, _)), ccl_record_elided(MT, V), !,
    ccl_elide_record(MT, [item([], V)|Is], Sub, Rest), ir_gelide(Rest, Ms, I1, Out).
ir_gelide([It|Is], Ms, I, [It|Out]) :- I1 is I + 1, ir_gelide(Is, Ms, I1, Out).
ir_gvalues([], _, _, []).
ir_gvalues([item([], _)|_], Ms, I, []) :- ccl_lang(c), I1 is I + 1, \+ ccl_nth(I1, Ms, _), !, ir_excess_warn(excess_elements(struct)).   % C's warning, the items past the last member dropped (1.6.104)
ir_gvalues([item(Ds, V)|Is], Ms, I, [N-V|Vs]) :-
    (   Ds = [field(F)|_] -> N = F, ir_member_index_(Ms, F, 0, I0, _), I1 is I0 + 1
    ;   I1 is I + 1, ( ccl_nth(I1, Ms, member(_, N, _)) -> true ; ir_init_refuse(excess_elements(struct)) ) ),   % a member past the last (0.302): the constant failed with no name
    ir_gvalues(Is, Ms, I1, Vs).
%% a shape's elements, each `ElementType-ConstantType-Constant'
ir_gelems([], _, _, _, []).
ir_gelems([LL|Ls], Idx, Map, Vals, [LL-L-C|Ps]) :-
    findall(M, ( member(M, Map), M = m(_, Idx, _, _) ), Here),
    (   Here == [] -> ir_zero(LL, C), L = LL
    ;   Here = [m(N, _, MT, none)], sub_atom(LL, 0, 2, _, '<{') -> ( memberchk(N-V, Vals) -> ir_gpacked(V, MT, L, C) ; L = LL, ir_zero(LL, C) )   % a base that lends its tail padding: its constant in its packed shape (0.135)
    ;   Here = [m(N, _, MT, none)] -> ( memberchk(N-V, Vals) -> ir_gconst_t(V, MT, LL, L, C) ; L = LL, ir_null_const(MT, LL, C) )
    ;   ir_gpack(Here, Vals, 0, Packed), ir_array_count(LL, K),
        ir_le_bytes(Packed, K, Bytes), ir_escape(Bytes, Esc), atomic_list_concat(['c"', Esc, '"'], C), L = LL ),
    Idx1 is Idx + 1, ir_gelems(Ls, Idx1, Map, Vals, Ps).
%% ... a packed shape keeps its offsets whatever types of one size its elements' constants have
ir_gpacked(V0, MT, LL, C) :- ccl_resolve_type(MT, T1), ccl_data_size(T1, DS), ir_packed_shape(T1, DS, Elems, Map),
    ( V0 = compound_lit(_, V) -> true ; V = V0 ), ( V = init(Items0) -> true ; ir_fail(global_init(V0)) ),
    ccl_init_norm(T1, Items0, Items1), ccl_members_of(T1, Ms), ir_gelide(Items1, Ms, 0, Items), ir_gvalues(Items, Ms, 0, Vals),
    ir_gelems(Elems, 0, Map, Vals, Ts), ir_gtyped_body(Ts, Body), ir_gtypes(Ts, Types), atomic_list_concat(['<{ ', Body, ' }>'], C), atomic_list_concat(['<{ ', Types, ' }>'], LL).
%% THE ZERO OF A TYPE THAT HOLDS A POINTER TO A DATA MEMBER (0.161): zero-initializing a pointer to member gives its null value
%% ([dcl.init]/6), which is -1 (the ABI's), so such a type's zero is no `zeroinitializer' -- a global with no initializer, an
%% aggregate's missing items, an array's rest, a local's `{}' (clang's "not zero-initializable" record). A type that holds none
%% through its arrays and its members by value is the plain zero; a union is zero (its first member is not looked into).
ir_null_const(T, _, C) :- ir_nonzero_null(T), ccl_resolve_type(T, R), ir_null_const_(R, C), !.
ir_null_const(_, LL, C) :- ir_zero(LL, C).
ir_null_const_(memptr(_, _, _), -1).
ir_null_const_(arr(B, E), C) :- catch(ccl_const_eval(B, K), _, fail), integer(K), ir_type(E, EL), ir_null_const(E, EL, C0),
    atomic_list_concat([EL, ' ', C0], P), ir_null_items(K, P, Ps), ir_join(Ps, ', ', Body), atomic_list_concat(['[', Body, ']'], C).
ir_null_const_(R, C) :- R = base(_, [struct(_, _)]), ir_gstruct([], R, C).
ir_null_items(0, _, []) :- !.
ir_null_items(K, P, [P|Ps]) :- K1 is K - 1, ir_null_items(K1, P, Ps).
ir_nonzero_null(T) :- ccl_resolve_type(T, R), ir_nonzero_null_(R), !.
ir_nonzero_null_(memptr(_, _, F)) :- \+ ccl_resolve_type(F, fn(_, _, _)).
ir_nonzero_null_(arr(_, E)) :- ir_nonzero_null(E).
ir_nonzero_null_(R) :- R = base(_, [struct(_, _)]), ccl_members_of(R, Ms), member(member(MT, _, _), Ms), ir_nonzero_null(MT).
%% the K of a `[K x i8]'
ir_array_count(LL, K) :- atom_codes(LL, [0'[|Cs]), ir_digits(Cs, Ds), number_codes(K, Ds).
ir_digits([C|Cs], [C|Ds]) :- C >= 0'0, C =< 0'9, !, ir_digits(Cs, Ds).
ir_digits(_, []).
ir_gpack([], _, Acc, Acc).
ir_gpack([m(N, _, MT, bf(_, Off, W, Sg))|Ms], Vals, Acc, Packed) :-
    ( memberchk(N-V, Vals) -> ir_gbit_value(V, I), ( catch(ccl_type_of(V, VT), _, fail) -> ( nth0(Pos, Vals, N-V0), V0 == V -> true ; Pos = none ), ir_with_flag('$ir_bf_name', item(N, Pos), ir_bitfield_warn(bf(x, x, x, W, Sg), MT, V, VT)) ; true ) ; I = 0 ), ccl_w_wrap(I, W, false, Bits),   % exact at any width (0.155)
    ccl_w_shl(Bits, Off, At), ccl_w_bit(or, Acc, At, Acc1), ir_gpack(Ms, Vals, Acc1, Packed).
%% a bitfield's value in a global's constant: a HOLE between two designators is `init([])', the type's zero (ccl_init_norm),
%% and a braced scalar is its one item -- `.a = 1, .c = 1' over `int a : 1, b : 1, c : 1' met `case(init([]))' (0.112)
ir_gbit_value(init([]), 0) :- !.
ir_gbit_value(init([item(_, V)]), I) :- !, ir_gbit_value(V, I).
ir_gbit_value(bool(true), 1) :- !.
ir_gbit_value(bool(false), 0) :- !.
ir_gbit_value(V, I) :- ir_const_int(V, I).
ir_le_bytes(_, 0, []) :- !.
ir_le_bytes(V, K, [B|Bs]) :- ccl_w_bit(and, V, 255, B), ccl_w_shr(V, 8, V1), K1 is K - 1, ir_le_bytes(V1, K1, Bs).
%% a union constant: the member given (the first, or the designated one) in its own type, padded
ir_gunion(Items, UT, LL, C) :-
    ccl_members_of(UT, Ms), ( ccl_members_of_(UT, Ms0) -> true ; Ms0 = Ms ), ccl_union_layout(Ms0, 0, 1, N0, UA0), ccl_tag_size(Ms0, N0, UA0, N, UA),   % the layout over the tag's members, a packed union's marker in, its `aligned' size (0.203)
    (   Items = [item(Ds, V)|_] -> ( Ds = [field(F)|_] -> memberchk(member(MT, F, _), Ms) ; Ms = [member(MT, _, _)|_] ),
        ir_type(MT, MLL0), ir_gconst_t(V, MT, MLL0, MLL, MC), ccl_resolve_type(MT, MT1), ccl_size_align(MT1, S, _), Pad is N - S,
        ( UA =:= 1, ir_type_ll_align(MT, MA), MA > 1 -> O = '<{ ', Cl = ' }>' ; O = '{ ', Cl = ' }' ),   % a packed union's constant: LLVM's packed struct of its member, at its size (0.203)
        ( Pad =:= 0 -> atomic_list_concat([O, MLL, Cl], LL), atomic_list_concat([O, MLL, ' ', MC, Cl], C)
        ; atomic_list_concat([O, MLL, ', [', Pad, ' x i8]', Cl], LL), atomic_list_concat([O, MLL, ' ', MC, ', [', Pad, ' x i8] zeroinitializer', Cl], C) )
    ;   ir_type(UT, LL), C = zeroinitializer ).

%% ---- the module -----------------------------------------------------------------------------------
%% THE DECLARATIONS ARE SPELLED BEFORE THE STRUCTS ARE TAKEN (0.250): a declaration's types are noted as it is spelled
%% (ir_struct/3), and a struct that a declaration alone names was used and never defined -- on x86-64 a class of more than 16
%% bytes by value is `ptr byval(%struct...)', and macOS's fpos<mbstate_t>, 136 bytes (its mbstate_t a 128-byte union, glibc's
%% 8 bytes), is basic_streambuf::seekpos's parameter, declared in every stream's table: `use of undefined type named
%% 'struct.fpos.mbstate_t'' failed every C++ program with a stream on the Intel Mac
ir_assemble(IR) :-
    ir_inits_emit, nb_getval('$ir_externs', Es), nb_getval('$ir_defined', Ds), ir_alias_targets_defined(Ds), ir_declares(Es, Ds, Decls),
    nb_getval('$ir_structs', Ss), ir_struct_defs(Ss, SDefs),
    nb_getval('$ir_strings', Strs), reverse(Strs, Strings),
    nb_getval('$ir_gdefs', Gs0), reverse(Gs0, Gs),
    nb_getval('$ir_fdefs', NF), ir_fdef_texts(1, NF, Fs),
    nb_getval('$ir_masm', MAs), append(['; cicilang'|MAs], [''|SDefs], L0), append(L0, Strings, L1), append(L1, Gs, L2), append(L2, [''|Fs], L3), append(L3, Decls, L4),
    ir_dbg_module(DL), append(L4, DL, L5),
    ir_join(L5, '\n', IR).
%% GCC'S CONSTRUCTOR AND DESTRUCTOR (1.6.8; GCC's manual, Common Function Attributes; clang's CodeGenModule): a function
%% defined with the mark on its result, or with a declaration of its name that has it, is an entry of the unit's list at
%% its priority, in the order of the definitions (ir_inits_note/3); the module has one @llvm.global_ctors of the
%% constructors, C++'s initialization of the unit's globals ('$cpp_ginit', 65535) after them, as clang orders them, and
%% on Linux one @llvm.global_dtors of the destructors, which the C library runs after the atexit handlers, the highest
%% priority first; on a Mac clang registers each priority's destructors with __cxa_atexit in a constructor of that
%% priority, `__GLOBAL_init_<P>', after every other constructor (-fregister-global-dtors-with-atexit, its default there)
ir_inits_note(Name, Ret, Sym) :-
    ccl_init_of(Ret, Own), findall(KP, ( atom(Name), catch(ccl_tab_member('$ccl_gscope', Name, fn(R, _, _)), _, fail), ccl_init_of(R, KPs), member(KP, KPs) ), Decl),
    append(Own, Decl, All0), sort(All0, All),
    ( All == [] -> true ; nb_getval('$ir_inits', Es0), findall(init(K, P, Sym), member(K-P, All), New), append(Es0, New, Es), nb_setval('$ir_inits', Es) ).
ir_inits_emit :-
    nb_getval('$ir_inits', Es), ( nb_current('$ir_cpp_ginit', yes) -> G = [65535-'$cpp_ginit'] ; G = [] ),
    findall(P-S, member(init(ctor, P, S), Es), Cs0), append(Cs0, G, Cs1), findall(P-S, member(init(dtor, P, S), Es), Ds),
    (   Ds == [] -> Cs = Cs1
    ;   catch(pp_os(darwin), _, fail) -> ir_dtor_regs(Ds, Rs), append(Cs1, Rs, Cs)
    ;   Cs = Cs1, ir_xtors_line('llvm.global_dtors', Ds) ),
    ( Cs == [] -> true ; ir_xtors_line('llvm.global_ctors', Cs) ).
ir_xtors_line(G, PSs) :- length(PSs, N), findall(X, ( member(P-S, PSs), atomic_list_concat(['{ i32, ptr, ptr } { i32 ', P, ', ptr @', S, ', ptr null }'], X) ), Xs),
    atomic_list_concat(Xs, ', ', XL), atomic_list_concat(['@', G, ' = appending global [', N, ' x { i32, ptr, ptr }] [', XL, ']'], Line), ir_note_extern(G, raw(Line)).
ir_dtor_regs(Ds, Rs) :- findall(P, member(P-_, Ds), Ps0), sort(Ps0, Ps),
    findall(P-F, ( member(P, Ps), atomic_list_concat(['__GLOBAL_init_', P], F), findall(S, member(P-S, Ds), Ss), ir_dtor_reg_fn(F, Ss) ), Rs),
    ir_note_extern('__cxa_atexit', raw('declare i32 @__cxa_atexit(ptr, ptr, ptr)')), ir_note_extern('__dso_handle', raw('@__dso_handle = external hidden global i8')).
ir_dtor_reg_fn(F, Ss) :- findall(C, ( member(S, Ss), atomic_list_concat(['  call i32 @__cxa_atexit(ptr @', S, ', ptr null, ptr @__dso_handle)'], C) ), Cs),
    atomic_list_concat(Cs, '\n', Body), atomic_list_concat(['define internal void @', F, '() {\n', Body, '\n  ret void\n}'], Text), ir_add_fdef(Text).
%% a function's text under its own key: `nb_getval/2' copies what it answers, and a list of every function's text
%% so far, read and written once per function, was quadratic over libc++'s six hundred items
ir_add_fdef(Text) :- nb_getval('$ir_fdefs', N), N1 is N + 1, nb_setval('$ir_fdefs', N1), atomic_list_concat(['$ir_fdef:', N1], K), nb_setval(K, Text).
ir_fdef_texts(I, N, []) :- I > N, !.
ir_fdef_texts(I, N, [T|Ts]) :- atomic_list_concat(['$ir_fdef:', I], K), nb_getval(K, T), I1 is I + 1, ir_fdef_texts(I1, N, Ts).
ir_struct_defs([], []).
ir_struct_defs([_-pending|T], D) :- !, ir_struct_defs(T, D).
ir_struct_defs([_-Def|T], [Def|D]) :- ir_struct_defs(T, D).
ir_declares([], _, []).
ir_declares([_-raw(D)|Es], Ds, [D|Decls]) :- !, ir_declares(Es, Ds, Decls).       % an intrinsic's line, spelled where it was used
ir_declares([N-_|Es], Ds, Decls) :- memberchk(N, Ds), !, ir_declares(Es, Ds, Decls).
ir_declares([N-T|Es], Ds, [D|Decls]) :-
    ccl_resolve_type(T, T1),
    (   T1 = fn(RT, Ps, Var) -> ir_fn_sig(RT, Ps, Var, RL, RA, PLs), ir_join(PLs, ', ', PL), ( ir_returns_twice(N) -> Attr = ' returns_twice' ; Attr = '' ),
            ( RA == scalar -> ir_ext(RT, RL, RE) ; RE = none ), ir_ext_ret(RE, RL, RLA),
            ( ccl_gattr_of(T1, weak) -> Dk = 'declare extern_weak ' ; Dk = 'declare ' ), atomic_list_concat([Dk, RLA, ' @', N, '(', PL, ')', Attr], D)   % GCC's weak (1.6.40)
    ;   ir_type(T, LL), ( ccl_gattr_of(T1, weak) -> Ek = ' = extern_weak global ' ; Ek = ' = external global ' ), atomic_list_concat(['@', N, Ek, LL], D) ),
    ir_declares(Es, Ds, Decls).
%% A VOID VARIABLE OF A `typeof' TYPE NAMES THE TYPE AS WRITTEN (1.6.41), as clang's words do: `'typeof (f())' (aka 'void')',
%% `typeof' and `__typeof__' alike, where they said `'void''. The reader keeps a void operand's spelling, typeof(spelled(S, T))
%% (ccl_typeof_here/2), and any other operand keeps the plain words -- one that the read could not type was spelled here too,
%% and 1.6.41's broken copy TV5 found that no program reaches it
ir_typeof_words(T, W) :- nonvar(T), T = base(_, [typeof(spelled(S, _))]), atomic_list_concat(['typeof (', S, ')'], W).
%% ... and a typedef's name, `typedef void V; V x;' `variable has incomplete type 'V' (aka 'void')' (1.6.67), a C++ block's
%% among them (cpp_blktd_named/3): its words were `'void''
ir_void_typedef_words(T, W) :- nonvar(T), T = base([], [typedef(N)]), atom(N), catch(ir_type_text(T, W), _, fail), atom(W), W \== void.
%% GCC'S `section("name")' (1.6.40): `, section "name"' after a global's constant, ` section "name"' after a function's attributes,
%% as clang writes them; and `alias("target")' a line of its own, `@f = alias i32 (i32), ptr @target', the declared name
%% noted defined, so that no declare line stands beside it (ir_declares/3)
ir_gattr_section(T, Lead, Sec) :- ccl_gattr_of(T, section(S)), !, ccl_atom_bytes(S, Bs), ir_escape(Bs, E), atomic_list_concat([Lead, 'section "', E, '"'], Sec).
ir_gattr_section(_, _, '').
%% ... ITS FUNCTION TYPE IS THE SIGNATURE'S TYPES ALONE (1.6.58), as clang writes it, `alias i32 (i8, i64)' and `alias void (ptr,
%% i32)' over an sret: `(i8 signext, i64)' was LLVM's `argument attributes invalid in function type', in C and in C++. AND ITS
%% TARGET IS A FUNCTION OR AN OBJECT THAT THE UNIT DEFINES (GCC's manual: "it is an error if the alias target is not defined in
%% the same translation unit"), asked at the unit's end (ir_alias_targets_defined/1), where a later definition is in: clang's
%% `alias must point to a defined variable or function' at the alias's line, where it was LLVM's `use of undefined value'
ir_alias_def(N, T, T1, Tg) :- ir_gname(N, T, GS), ir_sym_text(Tg, TS),
    (   T1 = fn(RT, Ps, Var) -> ir_fn_sig(RT, Ps, Var, RL, _, PLs0), ir_lls_bare(PLs0, PLs), ir_join(PLs, ', ', PL),
        atomic_list_concat([RL, ' (', PL, ')'], LT)
    ;   ir_type(T, LT) ),
    ( ccl_gattr_of(T1, weak) -> K = ' = weak alias ' ; K = ' = alias ' ),   % `#pragma weak A = B' and GCC's weak with alias (1.6.88)
    atomic_list_concat(['@', GS, K, LT, ', ptr @', TS], Def),
    nb_getval('$ir_gdefs', Gs), nb_setval('$ir_gdefs', [Def|Gs]), nb_getval('$ir_defined', Ds), nb_setval('$ir_defined', [GS|Ds]),
    nb_getval('$ir_gline', GL), nb_getval('$ir_aliases', As), nb_setval('$ir_aliases', [alias(Tg, GL)|As]).
ir_lls_bare([], []).
ir_lls_bare([A|As], [B|Bs]) :- ( sub_atom(A, 0, 4, _, 'ptr ') -> B = ptr ; atom_concat(B0, ' signext', A) -> B = B0 ; atom_concat(B0, ' zeroext', A) -> B = B0 ; B = A ), ir_lls_bare(As, Bs).
ir_alias_targets_defined(_) :- ir_codegen_off, !.   % -fsyntax-only asks it not, as clang's (1.6.59)
ir_alias_targets_defined(Ds) :- nb_getval('$ir_aliases', As), reverse(As, As1),
    forall(member(alias(Tg, GL), As1), ( memberchk(Tg, Ds) -> true ; throw(error(not_lowered(alias_undefined), where(file, line(GL)))) )).
%% A FUNCTION THAT RETURNS TWICE (C 7.13.1.1; 0.201): `setjmp' (glibc's macro is `_setjmp'), `sigsetjmp' (`__sigsetjmp'),
%% `savectx', `vfork' and `getcontext' are declared `returns_twice', as clang marks them, so that LLVM does not move or merge a
%% function's frame across the second return (its stack colouring, a tail call, an inline of the caller)
ir_returns_twice(N) :- memberchk(N, [setjmp, '_setjmp', sigsetjmp, '__sigsetjmp', savectx, vfork, getcontext]).
%% joins go through codes: atomic_list_concat/2 dies silently past ~8 KB
%% (a cocolog finding), atom_codes/2 takes hundreds of KB
%% the builtin joins 5000 lines in no time where a walk over their codes took
%% 0.3 s (the walk was for cocolog before 1.1.0, whose atomic_list_concat died
%% past 8 KB; it takes 16 MB since)
ir_join(Xs, Sep, A) :- atomic_list_concat(Xs, Sep, A).
%% C'S `__PRETTY_FUNCTION__' (0.166), as clang spells it: the result, the name and the parameters' types, `(void)' for a
%% prototype of none -- C23's `()' is one, an earlier level's is not, and the function's type says which (0.302: the mark
%% of no prototype, ccl_empty_params/1; the definition's line was read for it), gcc's is the name alone, `__func__'
ir_c_pretty(T) :- \+ ccl_lang(cpp), nb_current('$ir_fsig', c(Ret, Name, Ps, V)), atom(Name),
    cpp_pf_ret(Ret, RT),
    (   Ps == [], V \== true -> ( V == q(false, [noproto]) -> PT = '()' ; PT = '(void)' )
    ;   cpp_pf_params(Ps, V, [], PT) ),
    atom_concat(Name, PT, D), cpp_pf_with_ret(RT, D, T).
