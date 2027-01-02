%% cicilang -- library(ccl_infer): what a macro can ask, as the parser
%% stands at the call. The parser (library(ccl_syntax)) keeps the scope of
%% declared names, the typedef definitions and the struct tags as it reads;
%% a macro predicate from an included .pl runs at that point and may ask:
%%
%%   ccl_type_of(+Expr, -Type)        the type of an expression AST, or unknown
%%   ccl_resolve_type(+T, -T1)        typedef names unwrapped, a tag's members filled
%%   ccl_declared(+Name, -Type)       a name in scope, innermost first
%%   ccl_typedef_of(+Name, -Type)     a typedef's definition
%%   ccl_tag(+Tag, -Members)          a struct/union's members, an enum's enumerators
%%   ccl_members_of(+Type, -Members)  the members of a struct or union type
%%   ccl_member_type(+Type, +Name, -T)
%%   ccl_is_integer(+T) ccl_is_float(+T) ccl_is_arith(+T) ccl_is_pointer(+T)
%%   ccl_size_of(+T, -Bytes)          LP64: char 1 short 2 int 4 long 8 float 4 double 8 pointer 8
%%   ccl_enum_value(+Name, -Int)      an enumerator's value
%%   ccl_const_eval(+Expr, -Int)      an integer constant expression, folded as C folds it
%%   ccl_scope(-Frames)               every frame, innermost first
%%   ccl_gensym(+Prefix, -Atom)       a fresh identifier for a macro's temporary
%%   ccl_here(-File, -Line)           where the parser is
%%   ccl_macro_error(+Message)        stop the read with a message and the place
%%   ccl_c_items(+Text, +Holes, -Items)   C text read as file-scope items (0.260, library(ccl_syntax));
%%   ccl_c_stmts(+Text, +Holes, -Stmts)   as block items in the call's scope; ccl_c_expr(+Text, +Holes, -Expr),
%%   ccl_c_type(+Text, +Holes, -Type)     as an expression, as a type name. Holes: Name = type(T), expr(E), stmt(S)
%%                                        or name(Atom), written @Name in the text; @{Name} pastes a name hole
%%   type_NAME(+Args, -Type, -Items)  a macro file's TYPE MACRO (0.261): NAME<args> in C is Type, the instance
%%                                    that Items define, made once in a unit, at file scope, its functions linkonce;
%%                                    a function <name>_drop(<name> *) among Items is the instance's DROP (0.262),
%%                                    run on each of its objects where the object's scope ends (autodrop)
%%   ccl_autodrop_type(+Type, -Drop)  the drop of Type, an instance's type that has one (a container's drop of its
%%                                    elements calls it)
%%   ccl_instance_name(+Base, +Args, -Name)  the instance's name, Base and each argument's word (vector_int)
%%   ccl_type_word(+Type, -Word)      a type's word: int, ulong, ptr_char, const_char, point_t
%%   ccl_hoist(+Items)                items at file scope, before the item that the reader reads now
%%
%% Types are the AST's: base(Quals, Specs), ptr(Quals, T), arr(Size, T),
%% fn(Ret, Params, Variadic), block(Quals, T); and unknown.

%% no catch on a read of a global here: the keys are set once per process
%% (ccl_ensure_globals/0, library(ccl_include)), and a catch costs in
%% proportion to the terms bound inside it (a cocolog finding, in RULES.md)
ccl_scope(Fs) :- ccl_locals(Ls), ccl_tab_list('$ccl_gscope', G), append(Ls, [G], Fs).   % every frame, the file scope's last
ccl_locals(Ls) :- nb_getval('$ccl_scope', Fs), ccl_fr_lists(Fs, Ls).                                                   % the open frames alone, innermost first
ccl_declared(N, T) :- ( ccl_fr_find('$ccl_scope', N, T0) -> T = T0 ; ccl_gdeclared(N, T) ).
%% A FILE'S ENUMERATOR IS DECLARED BY ITS ENUM'S TAG (1.6.196; ccl_declare_enumr/2): the type of C's enumerator of a named enum is
%% `enum(Tag, Es)' with every enumerator in it, and the table held that list once a name, copied with its bucket at each -- an enum
%% of 2,000 names took 14 s and 1.1 GB, one of 4,000 100 s. The entry is `$enumr'(Tag, First), its enum's tag and its first
%% enumerator, and a question of its type finds the list among the tag's (ccl_enumr_members/3: a block's enum of the tag may stand
%% before it); one that asks only whether the name is known, or whether the enumerator is an int, asks the entry (ccl_known/1,
%% ccl_enumr_int/2)
ccl_gdeclared(N, T) :- var(T), !, ccl_gentry(N, E), ( E = '$enumr'(Tag, F) -> ccl_enumr_members(Tag, F, Es), T = base([], [enum(Tag, Es)]) ; T = E ).
ccl_gdeclared(N, T) :- ccl_nm_get('$ccl_g:', N, '$enumr'(Tag, F)), !, ccl_enumr_members(Tag, F, Es), T = base([], [enum(Tag, Es)]).
ccl_gdeclared(N, T) :- nonvar(T), !, ccl_gdeclared(N, T0), T = T0.   % a question that gives a form asks the name's own type, the first (1.6.296): one of `fn(rref(_, _), _, _)' found another overload's further down, and the cache kept it as the name's
ccl_gdeclared(N, T) :- ccl_cached_named('$ccl_g:', N, T, ( ccl_tab_member('$ccl_gscope', N, E), ( E = '$enumr'(Tag, F) -> ccl_enumr_members(Tag, F, Es), T = base([], [enum(Tag, Es)]) ; T = E ), ! )).
ccl_gentry(N, E) :- ccl_cached_named('$ccl_g:', N, E, ccl_tab_find('$ccl_gscope', N, E)).
ccl_declared_id(N, T) :- ( ccl_fr_find('$ccl_scope', N, T0) -> T = T0 ; ccl_gentry(N, E), ( E = '$enumr'(Tag, F) -> ( ccl_enumr_int(Tag, F) -> T = base([], [int]) ; ccl_enumr_members(Tag, F, Es), T = base([], [enum(Tag, Es)]) ) ; T = E ) ).
ccl_known(N) :- ( ccl_fr_find('$ccl_scope', N, _) -> true ; ccl_gentry(N, _) ).
ccl_enumr_members(Tag, F, Es) :- ccl_tab_member('$ccl_tags', Tag, Es), is_list(Es), memberchk(enumerator(F, _), Es), !.
%% ... C's enumerator of an enum whose values an int holds, and that names no type of its own, is an int (ccl_c_int_enumerator/2): told
%% once an enum
ccl_enumr_int(Tag, F) :- ccl_cached_named('$ccl_ek:', F, K, ( ccl_enumr_members(Tag, F, Es), ccl_c_int_enumerator(F, base([], [enum(Tag, Es)])) -> K = yes ; K = no )), K == yes.
%% a small answer cache in a global -- the Key-Value pairs found so far; a
%% copy of a dozen pairs is microseconds where the table's is a millisecond.
%% For keys that are terms (a type, a member list) whose values are small.
%% ONE ANSWER, as a hit gives one (0.178): the goal of a miss runs under once/1. A caller that backtracked into a first ask
%% got the goal's next answer, and the cache kept that one for every later ask -- a struct's layout that skipped members:
%% cpp_vprim_inside/1 tests `S =:= 8' after the size of `I : virtual A', 24 bytes, and backtracking laid I out without A, 8.
%% THE PAIRS ARE KEPT BY A WORD OF THE KEY (1.6.196; ccl_cache_word/2), a list a word: they were one list, copied at each new key, so
%% that a file of 1,000 structs wrote its 5,000 LLVM types in 0.5 s and one of 4,000 in 8 s
ccl_cached(Cache, Key, Value, Goal) :-
    ccl_cache_word(Key, W), ( ccl_nm_get(Cache, W, C) -> true ; C = [] ),
    (   memberchk(Key-V0, C) -> Value = V0
    ;   once(Goal), ( ccl_nm_get(Cache, W, C1) -> true ; C1 = [] ), ccl_nm_put(Cache, W, [Key-Value|C1]) ).
%% the name in a type or in a member list that tells it from most others: a tag's, a typedef's, the first member's, a bound with its
%% element's word; a term with none has the word `-'
ccl_cache_word(T, W) :- var(T), !, W = (-).
ccl_cache_word(base(_, [S|_]), W) :- !, ( atom(S) -> W = S ; compound(S), arg(1, S, A), atom(A) -> ( A == anon, functor(S, _, 2), arg(2, S, Ms) -> ccl_cache_word(Ms, W) ; W = A ) ; W = (-) ).
ccl_cache_word(ptr(_, T), W) :- !, ccl_cache_word(T, W).
ccl_cache_word(arr(B, T), W) :- !, ccl_cache_word(T, W0), ( nonvar(B), B = int(N), integer(N) -> atomic_list_concat([W0, N], ' ', W) ; W = W0 ).
ccl_cache_word(fn(T, _, _), W) :- !, ccl_cache_word(T, W).
ccl_cache_word([M|Ms], W) :- !, ( nonvar(M), ( M = member(_, N, _) ; M = enumerator(N, _) ), atom(N) -> W = N ; ccl_cache_word(Ms, W) ).
ccl_cache_word(q(_, E), W) :- !, ccl_cache_word(base([], [E]), W).
ccl_cache_word(_, -).
%% the same for a NAME whose value may be large -- a tag's members, a
%% typedef's resolution, a function's type: a global per name, so a lookup
%% copies that one value and not every value found so far (nb_getval/2
%% copies what it answers); the names found are an index of atoms
ccl_cached_named(Prefix, Name, Value, Goal) :-
    (   ccl_nm_get(Prefix, Name, V0), V0 \== '$ccl_recheck' -> V0 \== '$ccl_miss', Value = V0
    ;   atom(Name), var(Value), ccl_caches_misses(Prefix)
    ->  ( call(Goal) -> ccl_nm_put(Prefix, Name, Value) ; ccl_nm_put(Prefix, Name, '$ccl_miss'), fail )
    ;   once(Goal), ccl_nm_put(Prefix, Name, Value) ).   % one answer, as a hit gives (0.178)
%% A GENERATION TELLS THE NAMES FOUND (1.6.196; ccl_nm_get/3): an index beside the values, a list of the names, was copied at each ask
%% and at each new name, 5,500 times in a file of 500 functions, and an ask walked it
%% THE KEY OF A NAME THAT IS NO ATOM (0.254) is the prefix and the name's writing, the key cocolog 2.x made of a compound
%% given to atom_concat/3 as text; 3.0.0 raises type_error(atomic, T) there, as swipl does -- the check's own-array cache
%% (ck_has_own_array/1) is asked of a union whose tag is a template-id, libc++ 18's `__union<_DestructibleTrait, _Index>'
%% (ccl_nm_key/3)
%% THE CACHE'S OWN GLOBAL IS ONE THAT NO NAME'S IS (0.194): the prefix alone, where a name's is the prefix, `=' and the name
%% (1.6.196). It was the prefix and `names', which is the global of the name `names' too: the first
%% ask of that name wrote its value there and the index over it, and every later ask answered the index, a list of names
%% -- a C global `names' (test/c/run/memory.c) took the list as its asm label at 0.194, whose lowering asks the label of
%% every global, and a typedef, a tag or a file-scope name `names' asked twice took it as its type since 2026-09-06
%% A MISS IS REMEMBERED TOO (0.112), where the table is written only through ccl_tables_changed, which forgets it with
%% the answers: a name that is no tag copied the whole tags table at every ask -- `cpp_path_class(std, _)' asks
%% `ccl_tag(std, _)' at every `std::' call, 3 ms each over libc++'s ranges, 17,000 times in a 150 s build. Only for a
%% caller that asks with the value unbound, since a bound one fails for its value and not for the name.
ccl_caches_misses('$ccl_tag:').
ccl_caches_misses('$ccl_td:').
ccl_caches_misses('$ccl_ts:').
ccl_caches_misses('$ccl_g:').     % ... and the file scope's, whose writer marks a remembered miss of each name it declares for a new look (ccl_gdeclare)
ccl_caches_misses('$ccl_asm:').   % ... and its asm labels' (0.194), marked with it
ccl_named_caches(['$ccl_td:', '$ccl_tag:', '$ccl_r:', '$ccl_g:', '$ck_oa:', '$ccl_ts:', '$ccl_asm:', '$ccl_ek:', '$ccl_et:']).
%% nb_getval/2 COPIES the term it answers, 0.05 ms for the typedef table and
%% 0.15 ms for the tags, and the lowering of 170 lines asks 2000 typedefs
%% and 1100 tags; the names a file uses are a dozen, so each answer is kept
%% in a small cache (a copy of a dozen pairs is microseconds), emptied by
%% ccl_tables_changed/0 wherever a table is written
ccl_typedef_of(N, T) :- atom(N), ccl_builtin_typedef(N, T0), !, T = T0.
ccl_typedef_of(N, T) :- ccl_cached_named('$ccl_td:', N, T, ccl_typedef_find(N, T)).
%% A TYPEDEF OF ITS OWN NAME IS ONE OF INT IN THE NAME'S PLACE (1.6.214; clang's recovery): `typedef T T;' of a T that names nothing was resolved without end. The reader says the name (ccl_note_item/1)
ccl_typedef_find(N, T) :- ccl_tab_find('$ccl_typedefs', N, T0), ( ccl_typedef_self(T0, N, T1) -> T = T1 ; T = T0 ).
ccl_typedef_self(base(Q, [typedef(M)]), N, base(Q, [int])) :- M == N, !.
ccl_typedef_self(ptr(Q, T0), N, ptr(Q, T)) :- ccl_typedef_self(T0, N, T).
ccl_typedef_self(ref(Q, T0), N, ref(Q, T)) :- ccl_typedef_self(T0, N, T).
ccl_typedef_self(arr(B, T0), N, arr(B, T)) :- ccl_typedef_self(T0, N, T).
ccl_typedef_self(fn(T0, Ps, V), N, fn(T, Ps, V)) :- ccl_typedef_self(T0, N, T).
ccl_builtin_typedef('__builtin_ms_va_list', ptr([], base([], [char]))).       % an ms_abi function's list (1.6.196)
ccl_builtin_typedef('__int128_t', base([], ['__int128'])).                   % the compiler's own 128-bit typedefs, which clang predefines (0.117)
ccl_builtin_typedef('__uint128_t', base([], [unsigned, '__int128'])).
ccl_tag(Tag, Ms) :- ccl_cached_named('$ccl_tag:', Tag, Ms, ccl_tag_find(Tag, Ms)).
%% C23's opaque enumeration, `enum E : long;', gives way to its definition wherever that stands (1.6.196)
ccl_tag_find(Tag, Ms) :- ccl_tab_find('$ccl_tags', Tag, Ms0), Ms0 \== '$own', ( Ms0 = [enum_base(_)], ccl_tab_member('$ccl_tags', Tag, Ms1), Ms1 = [_, _|_] -> Ms = Ms1 ; Ms = Ms0 ).

%% ---- constants ---------------------------------------------------------------------
ccl_enum_value(N, V) :- ccl_en_find(N, V).
%% THE PROGRAM'S NAMED CONSTANTS (0.195), a table of their own beside the enumerators' ('$ccl_consts', a name's
%% newest value; ccl_note_own_constants/1): an object is no enumerator to the passes that ask one (`decltype((K))' is a reference,
%% an enumerator is a prvalue), and a library header's are not in it, as a summary carries none
ccl_named_constant(N, V) :- atom(N), ccl_consts_get(N, V0), !, V0 \= agg(_, _), V0 \= fconst(_), V = V0.   % ... nor a floating one's initializer (1.6.89)   % a structure's aggregate is no integer (0.257, ccl_const_agg/3)
%% AN ENUMERATOR'S TYPE IS ITS ENUM IN C++ ([dcl.enum]/5; 0.127), and the enum's name is a type. The table that keeps
%% the values ('$ccl_enums', Name-Value) keeps the enum too, as an entry of its own, `'$t'(Name)-Tag', beside the value;
%% and a SCOPED enum's tag as `'$s'(Tag)-1' (C++ asks it: a scoped enum converts to nothing implicitly). An entry of
%% that shape never answers a lookup of a value by name -- the key is a compound, a name is an atom -- so every writer,
%% save and restore of the table carries the two kinds of entry without a word, and a summary's `enum/2' lines too
ccl_enumerator_tag(N, Tag) :- atom(N), ccl_en_find('$t'(N), Tag0), !, Tag = Tag0.
ccl_scoped_enum(Tag) :- atom(Tag), ccl_en_find('$s'(Tag), _), !.
ccl_scoped_enumerator(N) :- ccl_enumerator_tag(N, Tag), ccl_scoped_enum(Tag).   % an enumerator of a scoped enumeration, by its bare name (1.6.84, mended)
%% an integer constant expression, as C folds it
ccl_const_eval(int(big(A)), big(A)) :- !.     % A LITERAL PAST 2^60 (big(Atom), the lexers' term; 0.94) IS ITS OWN VALUE: the 64-bit arithmetic below takes it
ccl_const_eval(uint(big(A)), big(A)) :- !.
ccl_const_eval(long(big(A)), big(A)) :- !.
ccl_const_eval(ulong(big(A)), big(A)) :- !.
ccl_const_eval(wb(big(A)), big(A)) :- !.   % (1.6.286: a _BitInt literal past 2^60 folded nowhere)
ccl_const_eval(uwb(big(A)), big(A)) :- !.
ccl_const_eval(int(N), N) :- !.
ccl_const_eval(uint(N), N) :- !.
ccl_const_eval(long(N), N) :- !.
ccl_const_eval(ulong(N), N) :- !.
ccl_const_eval(wchr(N), N) :- !.
ccl_const_eval(u16chr(N), N) :- !.
ccl_const_eval(u32chr(N), N) :- !.
ccl_const_eval(wb(N), N) :- !.
ccl_const_eval(uwb(N), N) :- !.
ccl_const_eval(bool(true), 1) :- !.                                            % C++
ccl_const_eval(comma(A, B), V) :- !, ( ccl_const_eval(A, _) -> true ; A = cast(base(_, [void]), _) -> true ; A = id(N), atom(N), catch(ccl_type_of(id(N), fn(_, _, _)), _, fail) ), ccl_const_eval(B, V).   % THE COMMA OPERATOR IS A CONSTANT EXPRESSION (C++11, [expr.const]): the right operand's value, the left one a constant or a `(void)' cast of anything. libc++ writes its conjunction as `_IsSame<__all_dummy<_Preds...>, __all_dummy<((void)_Preds, true)...>>', and unfolded the second instance was keyed by the term's spelling, so `__all<true, true, true>' was FALSE and every tuple constructed from another tuple lost its converting constructor (0.93)
ccl_const_eval(bool(false), 0) :- !.
ccl_const_eval(chr(C), C) :- !.
%% A STRING LITERAL'S ELEMENT AT A CONSTANT INDEX (1.6.182; C 6.6/10's other forms, which clang folds): `"ab"[1]' and `L"\xff"[0]'
%% are the element's value as its type has it, the NUL at the literal's length -- a global's initializer, an enumerator, a case's
%% label, a static assertion; each was `not lowered yet: global_init(index(str(...), int(1)))' or `expression is not an integer
%% constant expression'
ccl_const_eval(index(Lit, I), V) :- ccl_lit_units(Lit, Us), !, ccl_const_eval(I, N), integer(N), N >= 0, length(Us, Len), N =< Len,
    ( N =:= Len -> V0 = 0 ; nth0(N, Us, V0) ), ccl_type_of(index(Lit, int(0)), ET), ccl_w_cast(ET, V0, V).
%% ... AND SO IS AN ELEMENT OF A CONST ARRAY OF THE FILE'S, `const int a[2] = {1, 2}; int b = a[1];', which clang's evaluator reads (1.6.286; C23 6.6/7 of a constexpr one, C17 6.6/10): by position,
%% by designator, through elided braces, of an array of arrays or of records, of a string's array, and 0 past the last item that the list gives
%% ... A COMPOUND LITERAL, WHOSE INITIALIZER CLANG'S EVALUATOR READS (1.6.300): `enum { A = (int){1} };', `int x = *&(int){1};', `(struct P){1, 2}.a', an array's element where the array is const; not a volatile one
ccl_const_eval(compound_lit(T, I), V) :- ccl_lang(c), ccl_const_read(compound_lit(T, I), ET, X), !, ccl_item_int(ET, X, V).
ccl_const_eval(index(O, I), V) :- ccl_lang(c), ccl_const_item(index(O, I), ET, X), !, ccl_item_int(ET, X, V).
ccl_const_eval(deref(E), V) :- ccl_lang(c), ccl_const_place(deref(E), L), !, ccl_const_eval(L, V).   % `*&a[0]', `*(a + 1)'
ccl_const_eval(arrow(E, F), V) :- ccl_lang(c), ccl_const_place(arrow(E, F), L), !, ccl_const_eval(L, V).
ccl_const_eval(scoped(P, N), V) :- ccl_lang(cpp), is_list(P), atom(N), last(P, E), atom(E), \+ ccl_tag(E, _), catch(cpp_enum_alias_value(P, N, V0), _, fail), !, V = V0.   % through an ALIAS of an enumeration, `Q::none' over `using Q = q::K;' (1.6.196)
%% ... a class's nested enumerator, `K::e' of `struct K { enum { e = 8 }; };', by the class's own enumeration (1.6.214): the bare name was asked, the file's `e' where it has one
ccl_const_eval(scoped(P, N), V) :- ccl_lang(cpp), is_list(P), atom(N), ccl_path_tag(P, C, Ms), ccl_nested_enum_of(C, Ms, Es), ( memberchk(enumerator(N, _), Es) -> N1 = N ; catch(cpp_enum_key_name(P, N, N1), _, fail), memberchk(enumerator(N1, _), Es) ), !,   % ... by its key where two namespaces declare the name: `(int)n2::Mode::Fast' was n1's Fast, with no word
    ( nb_current('$ccl_ebad', B0) -> true ; B0 = no ), nb_setval('$ccl_ebad', no), ( catch(ccl_collect_enumerators(Es, 0, [], Ps, []), _, fail) -> true ; Ps = [] ), nb_getval('$ccl_ebad', B), nb_setval('$ccl_ebad', B0), B == no, memberchk(N1-V0, Ps), V = V0.
ccl_const_eval(scoped(P, N), V) :- is_list(P), atom(N), ( ccl_lang(cpp), catch(cpp_ns_key(P, N, K), _, fail) -> true ; K = N ), ( catch(cpp_ns_only(P), _, fail), ccl_named_constant(K, _) -> true ; \+ ccl_scoped_enumerator(K), \+ ( last(P, Tg), ccl_scoped_enum(Tg) ) ), !, ccl_const_eval(id(K), V).   % a bare key that a scoped enumeration's enumerator holds is left to the desugaring's road (1.6.84, mended after chain87: `n::y' beside `enum class A { y }' was A::y)   % A NAMESPACE'S CONSTANT (1.6.84), by its key where two namespaces declare the name (cpp_ns_key/3): `case n::lo:' and `enum { X = n::hi };' were no constant
ccl_const_eval(index(X, I), V) :- ( X = cast(_, _) ; X = bin('+', _, _) ), ccl_str_run(X, Us), !, ccl_const_eval(I, N), integer(N), N >= 0, ( nth0(N, Us, V0) -> true ; length(Us, N), V0 = 0 ), ( ccl_type_of(X, T0), ccl_resolve_type(T0, ptr(_, ET)) -> ccl_w_cast(ET, V0, V) ; V = V0 ).   % ... of a literal's address (1.6.196)
ccl_const_eval(id(N), V) :- !, nb_getval('$ccl_scope', Ls),   % a name is a constant only where no PLAIN local shadows it (0.94; the locals, ccl_frame_constant/3)
    ( ccl_frame_with(Ls, N, F) -> ccl_frame_constant(F, N, V) ; ccl_body_constant(N, V0) -> V = V0 ; ccl_named_constant(N, V0) -> V = V0 ; ccl_enum_value(N, V), \+ ( nb_current('$ccl_cv_bare', yes), ccl_enum_elsewhere(N) ) ).   % (ccl_cv_strict/1)
%% ---- 64-BIT CONSTANT ARITHMETIC (0.94) ------------------------------------------------------------------
%% cocolog's integers are 61-bit (the finding): `_Tp(1) << 63' folded to 0 and `type(type(~0) ^ __min)' -- how libc++
%% computes every numeric_limits<...>::max() -- to -1, so a string read, bounded by numeric_limits<streamsize>::max(),
%% never looped. A folded value is a cocolog integer where it fits in 61 bits and `big(Atom)' beyond (the lexers'
%% term for a literal past 2^60: its decimal digits, `-' first when negative); an operation whose result could pass
%% 61 bits computes on base-2^30 limbs (ccl_w_* over ccl_mag_*), and a CAST TO AN INTEGER TYPE WRAPS to its width
%% and signedness ([conv.integral]), which is where a 64-bit two's complement pattern is made: `(long long) (1ULL <<
%% 63)' is -2^63. The bitwise operators are the mathematical two's complement (`~0' is -1, as cocolog and C have it),
%% which with the casts gives C's answer; `/' and `%' truncate toward zero as C does, `>>' of a negative is arithmetic.
ccl_const_eval(neg(E), V) :- !, ccl_const_eval(E, V0), ccl_w_neg(V0, V1), ccl_cv_unary(E, V1, V).
ccl_const_eval(pos(E), V) :- !, ccl_const_eval(E, V).
ccl_const_eval(bitnot(E), V) :- !, ccl_const_eval(E, V0), ccl_w_sub(-1, V0, V1), ccl_cv_unary(E, V1, V).
ccl_const_eval(not(E), V) :- !, ccl_const_truth(E, V0), ( V0 == 0 -> V = 1 ; V = 0 ).
%% A FLOATING CONSTANT THAT IS THE OPERAND OF A CAST TO AN INTEGER TYPE is part of an integer constant expression (C 6.6/6,
%% [expr.const]; 0.129): `(int) 2.5', `(__int128) 1e30' and `(long) -3.75' fold, truncated toward zero and wrapped; a
%% floating literal alone still folds nowhere (a folded floating static would become an integer)
ccl_const_eval(cast(T, F), V) :- ccl_float_operand(F, X), ccl_resolve_type(T, RT), ccl_cast_shape(RT, _, _), !, ccl_w_cast(T, X, V).
ccl_const_eval(ccast(_, T, F), V) :- ccl_float_operand(F, X), ccl_resolve_type(T, RT), ccl_cast_shape(RT, _, _), !, ccl_w_cast(T, X, V).
ccl_const_eval(cast(T, E), V) :- ccl_ptr_shaped(E), ccl_null_ptr(E, V0), !, ccl_w_cast(T, V0, V).   % `(long)&((struct s *)0)->b[2]' (1.6.286)
ccl_const_eval(cast(T, E), V) :- !, ccl_const_eval(E, V0), ccl_w_cast(T, V0, V).
ccl_const_eval(ccast(_, T, E), V) :- !, ccl_const_eval(E, V0), ccl_w_cast(T, V0, V).
ccl_const_eval('$narrow_checked'(_, E), V) :- !, ccl_const_eval(E, V).   % `int{x}' as the reader marks it (1.6.79)      % C++'s own casts, a functional one among them: `type(~0)' folds as `(type) ~0' does
ccl_const_eval(sizeof_type(T), V) :- nb_current('$ccl_cv_ub', none), !, ccl_cv_unwatched(sizeof_type(T), V).   % ... an operand's undefined step is no step of the constant (1.6.196, ccl_const_ub/2)
ccl_const_eval(sizeof_type(T), V) :- !, \+ ccl_c_vla_type(T), \+ ccl_size_varies(T), ccl_sizeof_value(T, V).   % C's array type whose bound is no constant expression is no constant's operand (1.6.185, ccl_c_vla_type/1). A SIZE IS ONE ANSWER (0.117): the resolver leaves alternatives, and a test that backtracked into the fold (a static assertion) met a 0 after the right 16
%% GCC'S `__atomic_always_lock_free(size, ptr)' (0.194), which libc++'s `is_always_lock_free' asks and libc++ 21's atomic_ref with
%% an aligned pointer: 1 for a size of 1, 2, 4 or 8 bytes -- the default CPU's lock-free widths; 16 needs cmpxchg16b -- where
%% the pointer is null or its pointee is aligned to the size at least, as clang answers; 0 else. It was no builtin at all
ccl_const_eval(call(id('__atomic_always_lock_free'), [S, P]), V) :- !, ccl_const_eval(S, K), ccl_lock_free_answer(K, P, V).
%% GCC'S `__builtin_classify_type(e)' (0.194): the class of e's type, an integer constant, clang's numbers -- glibc's <tgmath.h>
%% chooses its function by it where the compiler is no GCC 8 (clang's `__GNUC__' is 4). It was no builtin
ccl_const_eval(call(id('__builtin_classify_type'), [E]), V) :- !, catch(ccl_type_of(E, T), _, fail), T \== unknown, ccl_type_class(T, V).
%% GCC'S `__builtin_constant_p(e)' (0.257): 1 where e folds, else 0, as clang folds it in a constant expression -- a static
%% assertion over it passed unasked until a condition that does not fold was refused (ccl_assert_holds/3), and then refused
ccl_const_eval(call(id('__builtin_constant_p'), [E]), V) :- !, ( ( ccl_lit_start(E) ; ccl_const_eval(E, _) ) -> V = 1 ; V = 0 ).
%% THE BIT COUNTS FOLD (1.6.89), as clang's constant evaluator folds them: clz, ctz and popcount over their parameter's type, a `g' form over
%% its operand's own, an undefined zero not folded where no second operand gives its value; ffs, parity and clrsb over theirs. C folded none
%% -- `int a[__builtin_popcount(0xFFFFFFFFFFLL)];' at file scope was an array whose bound did not fold, and a static assertion over
%% `__builtin_ffs(8)' failed -- and C++'s desugaring counted popcount over the operand's own width, 40 where clang counts 32
ccl_const_eval(call(id(B), [X|Rest]), V) :- atom(B), ccl_bit_fold(B, X, Rest, V), !.
%% CLANG'S STRING BUILTINS OVER A LITERAL ARE CONSTANTS (1.6.196; clang's Language Extensions, String builtins): `int a[__builtin_strlen("abc")];',
%% a case label, a static assertion, a global's initializer, and an enable_if's and a diagnose_if's condition over a call's literal
ccl_const_eval(call(id(B), As), V) :- atom(B), ccl_str_fold(B, As, V), !.
ccl_const_eval(call(id(B), As), V) :- atom(B), sub_atom(B, 0, 10, _, '__builtin_'), ccl_num_fold(B, As, V), !.
ccl_const_eval(noexcept_expr(E), 1) :- ( atomic(E) ; E = id(_) ; compound(E), functor(E, F, 1), memberchk(F, [int, uint, long, ulong, chr, bool, float, str]) ), !.   % only an operand that can throw nothing, a literal or a name, folds raw (0.199): the desugaring answers a call -- every `noexcept(e)' was 1 here since 0.109, when no library function threw, and libc++'s `__nothrow_invokable_r_imp<...>::value', a static of `noexcept(std::__invoke(...))', was folded raw, so `is_nothrow_invocable_v<void (*)()>' held
ccl_const_eval(offsetof(T, D), V) :- !, ccl_offsetof(T, D, V).
%% A MEMBER OF A NAMED CONSTANT OF STRUCTURE TYPE IS A NAMED CONSTANT (0.257; C23 6.6/7, "even recursively"): `cp.y' over `constexpr
%% struct P cp = {1, 2};' is its initializer's item for y, by position or by designator, converted to y's type, and 0 where the
%% list names none (6.7.10/11). A C program's such object is noted beside its integers, `agg(T, Items)', which no integer use takes
%% (ccl_note_own_constant/1, ccl_note_block_constants/2; ccl_named_constant/2 and ccl_frame_constant/3 pass it by). It was no
%% constant: a static assertion over it passed unasked until one that does not fold was refused (ccl_assert_holds/3)
ccl_const_eval(member(O, F), V) :- atom(F), ccl_agg_member(O, F, MT, E), !, ( E == none -> V = 0 ; E = init(_) -> fail ; ccl_const_eval(cast(MT, E), V) ).
ccl_const_eval(alignof_type(T), V) :- !, once(( ccl_resolve_type(T, T1), ccl_size_align(T1, _, V) )).   % `alignof(T)' ([expr.alignof]): the alignment the layout already computes
ccl_const_eval(alignof_expr(E), V) :- !, once(( ccl_type_of(E, T), T \== unknown, ccl_resolve_type(T, T1), ccl_size_align(T1, _, V) )).   % GNU's `__alignof__(e)' (0.205): the alignment of the object it names, its declared `_Alignas' with it, else its type's
ccl_const_eval(sizeof(E), V) :- !, ( ccl_literal_bytes(E, V) -> true ; once(ccl_type_of(E, T)), \+ ccl_open_bound(T), \+ ccl_size_varies(T), ccl_sizeof_value(T, V) ).   % a string literal's bytes (0.103); a variable length array's size is no constant (1.6.214): it was 0, and `sizeof v / sizeof v[0]' had the word of a division by zero
ccl_const_eval(cond(C, A, B), V) :- !, ccl_const_truth(C, CV), ( CV \== 0 -> ccl_const_eval(A, V0) ; ccl_const_eval(B, V0) ), ccl_cond_typed(cond(C, A, B), V0, V).
%% A LEFT SHIFT WRAPS IN THE PROMOTED TYPE OF ITS LEFT OPERAND ([expr.shift]/1, [expr.const]; 0.117): `intmax_t(1) << 63' is -2^63, which clang folds so,
%% and libc++'s `-((intmax_t(1) << (sizeof(intmax_t) * CHAR_BIT - 1)) + 1)' is INTMAX_MAX -- it was +2^63 here, the sum 2^63 + 1, the negation
%% -2^63 - 1, and every `__no_overflow<...>::value' of <chrono> false, so no duration converted to another. An operand with no type
%% (a name the tables lack) keeps the mathematical shift.
%% ... AND A COUNT THAT C LEAVES UNDEFINED IS CLANG'S (1.6.196; C17 6.5.7/3, clang's VisitBinaryOperator): a negative count is the other
%% shift by its magnitude, and a count past the width is held to the width less one, so that `1 << -1' is 0, `7 >> -1' 14 and `(1 << 40)'
%% the shift by 31, the type's least value -- the word of the shift was said and the value was the mathematical one's: `2 + (1 << 40)' was
%% 2 for clang's -2147483646, `1u << 35' 0 for 2147483648, and `int e = 1 << -1;' was `not lowered yet' (ccl_cv_shift/5)
ccl_const_eval(bin(Op, A, B), V) :- ( Op == '<<' ; Op == '>>' ), !, ccl_const_eval(A, X), ccl_const_eval(B, Y), ccl_cv_shift(Op, A, X, Y, V).
ccl_const_eval(bin(Op, A, B), V) :- memberchk(Op-Z, ['&&'-0, '||'-1]), !, ccl_const_truth(A, X), ( X \== 0 -> X1 = 1 ; X1 = 0 ),   % ... no undefined step is met in a logical operator's operand that is not evaluated
    ( X1 == Z -> V = Z ; ccl_const_truth(B, Y), ( Y \== 0 -> V = 1 ; V = 0 ) ).
ccl_const_eval(bin(Op, A, B), V) :- memberchk(Op, ['+', '-']), ( ccl_ptr_shaped(A) -> true ; ccl_ptr_shaped(B) ), !, ccl_null_arith(Op, A, B, V).
ccl_const_eval(bin(Op, A, B), V) :- ccl_const_eval(A, X), ccl_const_eval(B, Y), ( ( float(X) -> true ; float(Y) ), memberchk(Op, ['<', '>', '<=', '>=', '==', '!=']) -> ccl_const_fcmp(Op, A, B, X, Y, V) ; ccl_const_op(Op, X, Y, V0), ccl_cv_binary(Op, A, B, X, Y, V0, V) ), !.   % one value: the floating comparison below gave `U1 > -1' of an unsigned enumerator a second one, and neither branch of its if was built (1.6.218)
%% ... `0 && 1 / 0' and `1 || 1 / 0' are the constants 0 and 1, the division by zero never evaluated (1.6.214; C17 6.5.13/4, 6.5.14/4, 6.6/3): an
%% enumerator, a bound, a case and a static assertion over one were refused, `expression is not an integer constant expression'. An operand that
%% is no constant but for such a division alone is meant; a call's, `0 && f()', is no integer constant expression as before
ccl_const_eval(bin(Op, A, B), V) :- memberchk(Op-Z, ['&&'-0, '||'-1]), ccl_const_eval(A, X), ( X \== 0 -> X1 = 1 ; X1 = 0 ), X1 =:= Z, ccl_cv_undivided(B, B1), B1 \== B, catch(ccl_const_eval(B1, _), _, fail), !, V = Z.
%% ... AND C'S COMPARISON OF FLOATING CONSTANTS AND THEIR TRUTH VALUE (1.6.214; clang's constant evaluator): `_Static_assert(FLT_EPSILON < 1e-5, "m")', `enum { A = 1.5 > 1 };' and `case
%% 2.0 < 3:' were refused, an operand that folds to no integer; a value past a double's own form is left alone (ir_fp_value/2)
ccl_const_eval(bin(Op, A, B), V) :- memberchk(Op, ['<', '>', '<=', '>=', '==', '!=']), ccl_const_fv(A, X0), ccl_const_fv(B, Y0), ccl_fcmp_common(A, B, X0, Y0, X, Y), catch(ir_gfp_cmp(X, Y, C), _, fail), ( ir_gcmp(Op, C) -> V = 1 ; V = 0 ).
ccl_const_truth(E, V) :- ccl_const_eval(E, V0), !, ( float(V0) -> ( V0 =:= 0.0 -> V = 0 ; V = 1 ) ; V = V0 ).   % (`(double)0 && 1' was 1, 1.6.300)
ccl_const_truth(E, V) :- ccl_ptr_shaped(E), ccl_null_ptr(E, V0), !, ( V0 =:= 0 -> V = 0 ; V = 1 ).
ccl_const_truth(E, V) :- E \= not(_), \+ ( E = bin(Op, _, _), memberchk(Op, ['&&', '||']) ), ccl_const_fv(E, F), catch(ir_gfp_cmp(F, 0.0, C), _, fail),   % (a logical operator has asked its operands so: a chain of n was 2^n, 1.6.218)
    !, ( C == (=) -> V = 0 ; V = 1 ).
ccl_const_truth(E, V) :- ccl_lang(c), ccl_c_at_least(23), ccl_c_nulls(E, E1), E1 \== E, ccl_const_eval(E1, V0), !, V = V0.
%% AN INTEGER CONSTANT CAST TO A FLOATING TYPE IS A FLOATING VALUE, COMPARED IN THE TWO OPERANDS' COMMON TYPE (1.6.300; C17 6.3.1.8/1, [expr.rel], [expr.eq]): `(double)3 == 3' was 0 and `(double)3 < 4' too, `(double)3 != 3' 1, in an
%% enumerator, a case, a bound, a static assertion and a global, WITH NO WORD, in every version: the operator of the integers compared the two terms
ccl_const_fcmp(Op, A, B, X, Y, V) :- ( ccl_fcmp_single(A, B) -> T = float ; T = double ), ccl_fcmp_as(T, X, F), ccl_fcmp_as(T, Y, G), ( ccl_fp_holds(Op, F, G) -> V = 1 ; V = 0 ).
ccl_fcmp_common(A, B, X0, Y0, X, Y) :- ( ccl_fcmp_held(X0), ccl_fcmp_held(Y0), ccl_fcmp_single(A, B) -> ccl_fcmp_as(float, X0, X), ccl_fcmp_as(float, Y0, Y) ; X = X0, Y = Y0 ).   % `(float)16777217 == 16777217' is a comparison of two floats
ccl_fcmp_held(X) :- ( number(X) -> true ; nonvar(X), X = big(_) ).
ccl_fcmp_single(A, B) :- ccl_fcmp_kind(A, J), ccl_fcmp_kind(B, K), \+ ( J == wide ; K == wide ).
ccl_fcmp_kind(E, K) :- catch(( ccl_type_of(E, T0), T0 \== unknown, ccl_unref(T0, T1), ccl_resolve_type(T1, T) ), _, fail), ( ccl_is_integer(T) -> K = int ; T = base(_, S), memberchk(float, S), \+ memberchk('_Complex', S) -> K = float ; K = wide ), !.
ccl_fcmp_as(T, X, F) :- ( X = big(_) -> ccl_w_float(X, F0) ; F0 is X * 1.0 ), ( T == float, catch(ir_fp_cast(base([], [float]), F0, F1), _, fail), number(F1) -> F = F1 ; F = F0 ).
%% ... a conditional's arm is of the two arms' common type (1.6.300; C17 6.5.15/5): `(0.3 ? -17 : 100ul)' in a floating sum was -17
ccl_cond_typed(E, V0, V) :- ( \+ ( integer(V0), V0 >= 0 ), \+ float(V0), catch(( ccl_type_of(E, T0), T0 \== unknown, ccl_resolve_type(T0, T), ccl_is_integer(T) ), _, fail) -> ccl_w_cast(T, V0, V) ; V = V0 ).
%% C23'S NULL POINTERS IN A CONSTANT (1.6.219; 6.7.1/5, a constexpr pointer is null): `p == nullptr', `!p', `p ? 0 : 1' and `nullptr == nullptr' over
%% `constexpr int *p = nullptr;' were `static assertion expression is not an integral constant expression', valid programs
ccl_c_nulls(E, int(0)) :- ccl_c_null(E), !.
ccl_c_nulls(bin(Op, A, B), int(V)) :- memberchk(Op-V, ['=='-0, '!='-1]), ( ccl_c_null(A) -> X = B ; ccl_c_null(B), X = A ), catch(ir_never_null(X, _, _), _, fail), !.   % an object's address beside one
ccl_c_nulls(E, E1) :- compound(E), memberchk(E, [not(_), bin(_, _, _), cond(_, _, _)]), !, E =.. [F|As], findall(B, ( member(A, As), once(ccl_c_nulls(A, B)) ), Bs), E1 =.. [F|Bs].
ccl_c_nulls(E, E).
ccl_c_null(nullptr).
ccl_c_null(cast(T, X)) :- X == int(0), catch(ccl_resolve_type(T, ptr(_, _)), _, fail).
ccl_c_null(member(O, F)) :- atom(F), ccl_agg_member(O, F, MT, E), catch(ccl_resolve_type(MT, ptr(_, _)), _, fail), ( E == none -> true ; E == int(0) -> true ; ccl_c_null(E) ).
ccl_c_null(id(N)) :- atom(N), nb_getval('$ccl_scope', Fs), ( ccl_frame_with(Fs, N, F) -> ccl_fr_in(F, '$cv'(N), V) ; ccl_consts_get(N, V) ), V == agg(null, []).
%% ... a value by its exact form, a long double's among them (1.6.300): `enum { A = 1.25L + 1u > 0.0 };' was `expression is not an integer constant expression'
ccl_const_fv(E, V) :- \+ E = str(_), catch(( ccl_type_of(E, T), T \== unknown, ccl_resolve_type(T, R), ( ccl_is_float(R) -> true ; ccl_is_integer(R) ), \+ ccl_decimal_kind(R, _), ir_fp_value(E, V) ), _, fail), !.
ccl_const_fp(neg(E), F) :- !, ccl_const_fp(E, F0), F is -F0.
ccl_const_fp(cast(T, X), F) :- X = ldbl(_), T = base(_, S), memberchk(long, S), memberchk(double, S), !, ccl_const_fp(X, F).
ccl_const_fp(ldbl(A), F) :- ccl_lang(c), atom(A), ( catch(atom_number(A, F0), _, fail), number(F0) -> F is float(F0) ; F is inf ), !.   % a long double by its double, one past it an infinity
ccl_const_fp(E, F) :- ccl_lang(c), \+ E = str(_), catch(( ccl_type_of(E, T), T \== unknown, ccl_resolve_type(T, R), ( ccl_is_float(R) ; ccl_is_integer(R) ), \+ ccl_decimal_kind(R, _), ir_fp_value(E, F) ), _, fail), number(F), !.
ccl_fp_holds('<', X, Y) :- X < Y.
ccl_fp_holds('>', X, Y) :- X > Y.
ccl_fp_holds('<=', X, Y) :- X =< Y.
ccl_fp_holds('>=', X, Y) :- X >= Y.
ccl_fp_holds('==', X, Y) :- X =:= Y.
ccl_fp_holds('!=', X, Y) :- X =\= Y.
%% ... a term with each division by a constant zero in it made a 1 (1.6.214)
ccl_cv_undivided(bin(Op, _, B), int(1)) :- memberchk(Op, ['/', '%']), catch(ccl_const_eval(B, V), _, fail), V =:= 0, !.
ccl_cv_undivided(X, Y) :- compound(X), \+ is_list(X), X =.. [F|As], !, ccl_cv_undivided_(As, Bs), Y =.. [F|Bs].
ccl_cv_undivided(X, X).
ccl_cv_undivided_([], []).
ccl_cv_undivided_([A|As], [B|Bs]) :- ccl_cv_undivided(A, B), ccl_cv_undivided_(As, Bs).
%% a class's enumerations that are not scoped, as its members have them or, once the desugaring has split them out, by their tags, `K.E' and `K.anon' (1.6.214)
ccl_path_tag(P, C, Ms) :- \+ ( member(S, P), \+ atom(S) ), ( P = [global|P1] -> true ; P1 = P ), P1 \== [], ( P1 = [_, _|_], atomic_list_concat(P1, '.', C), ccl_tag(C, Ms) -> true ; P1 = [K|R], ccl_tag(K, Ms0), ccl_path_in(R, Ms0, Ms) -> atomic_list_concat(P1, '.', C) ; last(P1, C), ccl_tag(C, Ms) ), is_list(Ms), !.
ccl_path_in([], Ms, Ms).
ccl_path_in([N|R], Ms0, Ms) :- is_list(Ms0), member(nested(base(_, [S])), Ms0), ( S = class(_, N, _, Ms1) ; S = struct(N, Ms1) ; S = union(N, Ms1) ; S = enum(N, Ms1) ), !, ccl_path_in(R, Ms1, Ms).
ccl_nested_enum_of(_, Ms, Ms) :- \+ ( member(M, Ms), \+ M = enumerator(_, _), \+ M = enum_base(_) ).   % the path's last names the enumeration, `K::E::y'
ccl_nested_enum_of(_, Ms, Es) :- member(nested(base(_, [enum(_, Es)])), Ms), is_list(Es).
ccl_nested_enum_of(C, _, Es) :- atom_concat(C, '.', Pre), catch('$cpp_nested_out'(T), _, fail), atom(T), sub_atom(T, 0, K, A, Pre), sub_atom(T, K, A, _, R), \+ sub_atom(R, _, _, _, '.'), ccl_tag(T, Es), is_list(Es), member(enumerator(_, _), Es).
%% ... C'S ARRAY TYPE WHOSE BOUND IS NO INTEGER CONSTANT EXPRESSION (1.6.185; C17 6.5.3.4/2, 6.6/6): a variable length array's
%% type, at any level that no pointer stands above -- `sizeof(int[(1, 2)])', `sizeof(int[k])' of a const object --, whose size
%% the run time computes, so that sizeof over it is no constant: a static object's initializer is `initializer element is not a
%% compile-time constant', an enumerator `expression is not an integer constant expression', a file's bound a variable length
%% array, as clang's; each was its size, taken. C++'s constant expressions take them (ccl_nonice/1)
ccl_c_vla_type(arr(B, E)) :- ccl_lang(c), ( B \== none, compound(B), catch(ccl_nonice(B), _, fail) -> true ; ccl_c_vla_type(E) ).
ccl_size_varies(T) :- ccl_lang(c), catch(once(ccl_resolve_type(T, arr(N, E))), _, fail), ( compound(N), N \= int(_), \+ catch(ccl_const_eval(N, _), _, fail) -> true ; ccl_size_varies(E) ).
%% ... a string literal's elements, each a value (1.6.182): a narrow one's bytes, a wide one's code points (the body is UTF-8, the
%% lowering's ir_utf8_decode/2), a char16_t one's units
ccl_lit_units(str(S), S).
ccl_lit_units(u8str(S), S).
ccl_lit_units(wstr(S), Us) :- ir_utf8_decode(S, Us).
ccl_lit_units(u32str(S), Us) :- ir_utf8_decode(S, Us).
ccl_lit_units(u16str(S), Ws) :- ir_utf8_decode(S, Us), ir_utf16(Us, Ws).
%% clang's string builtins over literals (1.6.196): a length, a comparison's -1, 0 or 1 over unsigned bytes, a memory comparison no
%% further than its literals. An operand is a literal, or one under casts and an offset within it
ccl_str_fold(B, [X], V) :- memberchk(B, ['__builtin_strlen', '__builtin_wcslen']), !, ccl_str_run(X, Us), ccl_str_len(Us, 0, V).
ccl_str_fold(B, [X, Y|R], V) :- memberchk(B-K, ['__builtin_strcmp'-str, '__builtin_strncmp'-strn, '__builtin_memcmp'-mem, '__builtin_bcmp'-mem]), ccl_str_run(X, Us0), ccl_str_run(Y, Ws0), append(Us0, [0], Us), append(Ws0, [0], Ws),
    ( K == str -> R = [], N = none ; R = [NX], ccl_const_eval(NX, N), integer(N), N >= 0 ), ccl_str_cmp(Us, Ws, N, K, V).
ccl_str_run(X, Us) :- ccl_lit_units(X, Us), !.
ccl_str_run(paren(X), Us) :- ccl_str_run(X, Us).
ccl_str_run(cast(T, X), Us) :- ccl_str_run(X, Us), catch(ccl_resolve_type(T, ptr(_, _)), _, fail).
ccl_str_run(ccast(_, T, X), Us) :- ccl_str_run(X, Us), catch(ccl_resolve_type(T, ptr(_, _)), _, fail).
ccl_str_run(bin('+', X, I), Us) :- ccl_str_run(X, Us0), ccl_const_eval(I, N), integer(N), N >= 0, length(P, N), append(P, Us, Us0).
ccl_str_len([], N, N).
ccl_str_len([U|Us], N0, N) :- ( U =:= 0 -> N = N0 ; N1 is N0 + 1, ccl_str_len(Us, N1, N) ).
ccl_str_cmp(_, _, 0, _, V) :- !, V = 0.
ccl_str_cmp([U|Us], [W|Ws], N, K, V) :- ( U =\= W -> ( U < W -> V = -1 ; V = 1 ) ; U =:= 0, K \== mem -> V = 0 ; ( N == none -> N1 = none ; N1 is N - 1 ), ccl_str_cmp(Us, Ws, N1, K, V) ).
%% CLANG'S OTHER BUILTINS OVER CONSTANTS ARE CONSTANTS (1.6.286; clang's Language Extensions, constexpr use of builtins): the byte swaps, the bit reversals, the rotations, the absolute values, the
%% hints, the saturated sums, the alignments and the elementwise forms of a scalar -- `int i = __builtin_bswap32(0x01020304);' at file scope was `use of unknown builtin' --, and by the lowering's exact
%% floating values the classifications and the quiet comparisons (ir_fp_fold/3)
ccl_num_fold(B, [X], V) :- ccl_bswap_builtin(B, W, T), !, ccl_const_eval(cast(T, X), V0), N is W // 8, ccl_units_back(N, 8, V0, 0, V).
ccl_num_fold('__builtin_bswapg', [X], V) :- !, ccl_num_int(X, T, W), W mod 16 =:= 0, ccl_const_eval(X, V0), ccl_w_wrap(V0, W, false, V1), N is W // 8, ccl_units_back(N, 8, V1, 0, V2), ccl_w_cast(T, V2, V).
ccl_num_fold(B, [X], V) :- ccl_bits_builtin(B, bitreverse, W, T), !, ccl_const_eval(cast(T, X), V0), ccl_units_back(W, 1, V0, 0, V).
ccl_num_fold(B, [X, N], V) :- ccl_bits_builtin(B, I, W, T), !, ccl_const_eval(cast(T, X), V0), ccl_const_eval(N, N0), integer(N0), K0 is N0 mod W, ( I == fshl -> K = K0 ; K is (W - K0) mod W ), ccl_w_shl(V0, K, A), R is W - K, ccl_w_shr(V0, R, C), ccl_w_bit(or, A, C, O), ccl_w_wrap(O, W, false, V).
ccl_num_fold(B, [X], V) :- ccl_abs_builtin(B, T), !, ccl_const_eval(cast(T, X), V0), ccl_num_abs(T, V0, V).
ccl_num_fold(B, [X|_], V) :- memberchk(B, ['__builtin_expect', '__builtin_expect_with_probability']), !, ccl_const_eval(cast(base([], [long]), X), V).
ccl_num_fold(B, [X, N], V) :- memberchk(B-K, ['__builtin_is_aligned'-is, '__builtin_align_up'-up, '__builtin_align_down'-down]), !, ccl_num_int(X, _, _), ccl_const_eval(X, X0), integer(X0), ccl_const_eval(N, A), integer(A), A > 0, A /\ (A - 1) =:= 0,
    ( K == is -> ( X0 mod A =:= 0 -> V = 1 ; V = 0 ) ; K == up -> V is (X0 + A - 1) // A * A ; V is X0 // A * A ).
ccl_num_fold(B, [X, Y], V) :- ccl_sat_builtin(B, K), !, ccl_num_int(X, T, _), ccl_num_int(Y, _, _), ccl_const_eval(X, X0), ccl_const_eval(cast(T, Y), Y0), ( K == add -> ccl_w_add(X0, Y0, V0) ; ccl_w_sub(X0, Y0, V0) ), ccl_num_sat(T, V0, V).
ccl_num_fold(B, As, V) :- memberchk(B-K, ['__builtin_elementwise_max'-max, '__builtin_elementwise_min'-min, '__builtin_elementwise_abs'-abs, '__builtin_elementwise_popcount'-pop, '__builtin_elementwise_bitreverse'-rev]), As = [X|R], ccl_num_int(X, T, W), !, ccl_const_eval(X, X0),
    (   ( K == max ; K == min ) -> R = [Y], ccl_num_int(Y, _, _), ccl_const_eval(Y, Y0), ccl_w_cmp(X0, Y0, O), ( ( K == max -> O == (<) ; O == (>) ) -> V = Y0 ; V = X0 )
    ;   K == abs -> R = [], ( ccl_w_cmp(X0, 0, <) -> ccl_w_neg(X0, V1), ccl_w_cast(T, V1, V) ; V = X0 )
    ;   R = [], ccl_w_wrap(X0, W, false, V0), ( K == rev -> ccl_units_back(W, 1, V0, 0, V1), ccl_w_cast(T, V1, V) ; ccl_units_ones(W, V0, 0, V) ) ).
ccl_num_fold(B, As, V) :- catch(ir_fp_fold(B, As, V), error(existence_error(procedure, _), _), fail).
ccl_num_int(X, T, W) :- catch(ccl_type_of(X, T0), _, fail), T0 \== unknown, ccl_unref(T0, T), ccl_resolve_type(T, R), ccl_is_integer(R), ccl_cast_shape(R, W, S), S \== bool.
ccl_num_abs(T, V0, V) :- ( ccl_w_cmp(V0, 0, <) -> ccl_w_neg(V0, V), ccl_w_cast(T, V, V1), V1 == V ; V = V0 ).   % (the least value has none: no constant)
ccl_num_sat(T, V0, V) :- ccl_resolve_type(T, R), ccl_cast_shape(R, W, S), ccl_w_bounds(W, S, Min, Max), ( ccl_w_cmp(V0, Min, <) -> V = Min ; ccl_w_cmp(V0, Max, >) -> V = Max ; V = V0 ).
ccl_units_back(N, _, _, V0, V) :- N =:= 0, !, V = V0.   % (steadfast: a value asked of a bound V ran without end)
ccl_units_back(N, S, X, V0, V) :- M is (1 << S) - 1, ccl_w_bit(and, X, M, U), ccl_w_shl(V0, S, V1), ccl_w_bit(or, V1, U, V2), ccl_w_shr(X, S, X1), N1 is N - 1, ccl_units_back(N1, S, X1, V2, V).
ccl_units_ones(N, _, V0, V) :- N =:= 0, !, V = V0.
ccl_units_ones(N, X, V0, V) :- ccl_w_bit(and, X, 1, U), V1 is V0 + U, ccl_w_shr(X, 1, X1), N1 is N - 1, ccl_units_ones(N1, X1, V1, V).
%% a string literal's first character's address, which clang's __builtin_constant_p takes for a constant (1.6.286)
ccl_lit_start(E) :- compound(E), ( ccl_string_item(E) -> true ; E = paren(A) -> ccl_lit_start(A) ; E = cast(T, A) -> catch(ccl_resolve_type(T, ptr(_, _)), _, fail), ccl_lit_start(A) ; E = addr(index(A, I)) -> ccl_lit_start(A), catch(ccl_const_eval(I, 0), _, fail) ).
%% the bit counts' fold (1.6.89): the operand's value and the width it is counted over, then the count
ccl_bit_fold(B, X, Rest, V) :- ccl_bit_builtin(B, I), !, ccl_bit_dir(I, Dir), ccl_bit_operand(B, X, W, V0),
    ( Dir \== pop, ccl_bit_zero(V0, W) -> Rest = [Fb], ccl_const_eval(Fb, V), integer(V) ; ccl_bit_count(Dir, W, V0, V) ).
ccl_bit_fold(B, X, [], V) :- ccl_bit_builtin2(B, K, PT), ccl_bit_typed(X, PT, W, V0),
    (   K == ffs -> ( ccl_bit_zero(V0, W) -> V = 0 ; ccl_bit_count(ctz, W, V0, C), V is C + 1 )
    ;   K == parity -> ccl_bit_count(pop, W, V0, C), V is C /\ 1
    ;   ccl_w_wrap(V0, W, true, Sg), integer(Sg), ( Sg < 0 -> X1 is -Sg - 1 ; X1 = Sg ), ( X1 =:= 0 -> V is W - 1 ; ccl_bit_count(clz, W, X1, C), V is C - 1 ) ).
ccl_bit_operand(B, X, W, V) :- ccl_bit_param(B, PT), !, ccl_bit_typed(X, PT, W, V).
ccl_bit_operand(_, X, W, V) :- ccl_const_eval(X, V), ( integer(V) ; V = big(_) ),   % a `g' form: its operand's own width, 64 where its type is not known (libc++'s `__builtin_popcountg(~__make_unsigned_t<type>(0))', 0.94)
    ( catch(ccl_type_of(X, T0), _, fail), T0 \== unknown -> ccl_unref(T0, T), ccl_bit_unsigned(T), ( ccl_resolve_type(T, base(_, S)), memberchk(bitint(E), S) -> ccl_bitint_width(E, W) ; ccl_size_of(T, Sz), Sz > 0, W is Sz * 8 ) ; W = 64 ).
ccl_bit_typed(X, PT, W, V) :- ccl_const_eval(X, V), ( integer(V) ; V = big(_) ), \+ ( catch(ccl_type_of(X, T0), _, fail), T0 \== unknown, ccl_unref(T0, T), \+ ccl_is_integer(T) ),
    ccl_size_of(PT, S), W is S * 8.
ccl_bit_zero(V, W) :- ccl_w_wrap(V, W, false, U), U == 0.
%% the count of a value WRAPPED TO ITS WIDTH, unsigned, limb by limb (30 bits a limb): its bits, its leading zeros and its trailing ones; a zero
%% has no leading or trailing bit (the caller tests it first). Written once (1.6.89): the evaluator's bit counts and the desugaring's popcount read it
ccl_bit_count(Dir, W, V, R) :- ccl_w_wrap(V, W, false, U), ccl_wide(U, w(_, Ls)),
    (   Dir == pop -> ccl_limbs_ones(Ls, 0, R)
    ;   Ls == [] -> fail
    ;   Dir == clz -> reverse(Ls, [Top|_]), length(Ls, K), ccl_bits_in(Top, 0, B), R is W - ((K - 1) * 30 + B)
    ;   ccl_zero_limbs(Ls, 0, K, L), ccl_trailing_bits(L, 0, T), R is K * 30 + T ).
ccl_limbs_ones([], P, P).   % the ones of the limbs (1.6.89; the decimal division's ccl_limb_bits/3 is another's)
ccl_limbs_ones([L|Ls], P0, P) :- ccl_ones(L, P0, P1), ccl_limbs_ones(Ls, P1, P).
ccl_ones(0, P, P) :- !.
ccl_ones(V, P0, P) :- P1 is P0 + (V /\ 1), V1 is V >> 1, ccl_ones(V1, P1, P).
ccl_bits_in(0, B, B) :- !.
ccl_bits_in(V, B0, B) :- B1 is B0 + 1, V1 is V >> 1, ccl_bits_in(V1, B1, B).
ccl_zero_limbs([0|Ls], K0, K, L) :- !, K1 is K0 + 1, ccl_zero_limbs(Ls, K1, K, L).
ccl_zero_limbs([L|_], K, K, L).
ccl_trailing_bits(V, T0, T) :- ( V /\ 1 =:= 1 -> T = T0 ; T1 is T0 + 1, V1 is V >> 1, ccl_trailing_bits(V1, T1, T) ).
%% the aggregate a named constant of structure type holds, its own or a member's that is one in turn: its type and its items
ccl_const_agg(id(N), T, Items) :- !, nb_getval('$ccl_scope', Ls), ( ccl_frame_with(Ls, N, Fr) -> ccl_fr_in(Fr, '$cv'(N), A) ; ccl_consts_get(N, A) ), A = agg(T, Items).
ccl_const_agg(member(O, F), MT, Items) :- atom(F), ccl_agg_member(O, F, MT, X), ( X = init(Is) -> Items = Is ; X == none -> Items = [] ; ccl_string_item(X) -> Items = lit(X) ).
ccl_const_agg(compound_lit(T, I), T, Items) :- ccl_lang(c), ccl_const_clit(T), ( I = init([item([], S)]), ccl_string_item(S) -> Items = lit(S) ; I = init(Items) ).
ccl_const_agg(index(O, I), ET, Items) :- ccl_lang(c), ccl_const_item(index(O, I), ET, X), ( X = init(Is) -> Items = Is ; X == none -> Items = [] ; ccl_string_item(X) -> Items = lit(X) ).
ccl_const_agg(E, T, Items) :- ccl_lang(c), ( E = deref(_) ; E = arrow(_, _) ; E = paren(_) ), ccl_const_place(E, L), ccl_const_agg(L, T, Items).
%% the item that initializes an element of a const array (1.6.286): its type, and the item, none past the list, or unit(U) of a string's
ccl_const_item(index(O0, I), ET, X) :- ccl_const_named(O0), ccl_const_eval(I, K0), integer(K0), ccl_const_row(O0, O, K1), K is K0 + K1, K >= 0, ccl_const_agg(O, T, Items), ccl_resolve_type(T, arr(B, ET)),
    (   Items = lit(S) -> ccl_lit_units(S, Us), ( B == none -> length(Us, L), K =< L ; ccl_const_eval(B, N), K < N ), ( nth0(K, Us, U) -> X = unit(U) ; X = none )
    ;   ccl_arr_elide(Items, ET, Is1), ccl_init_norm(arr(B, ET), Is1, Is2), ( nth0(K, Is2, item([], X0)) -> ( X0 == init([]) -> X = none ; X = X0 ) ; B \== none, ccl_const_eval(B, N), integer(N), K < N, X = none ) ).
%% ... a compound literal that the evaluator reads: not a volatile one, nor an array's that is not const
ccl_const_clit(T) :- catch(ccl_resolve_type(T, R), _, fail), ( R = base(Q, _) ; R = ptr(Q, _) ; R = arr(_, E), ccl_const_clit(E), catch(ccl_resolve_type(E, RE), _, fail), arg(1, RE, Q), is_list(Q), memberchk(const, Q) ), !, is_list(Q), \+ memberchk(volatile, Q).
%% ... a place of a const object, its type and its item, whatever the type is: an element, a member, and what a pointer to one names
ccl_const_read(compound_lit(T, init([item([], X)])), T, X) :- ccl_lang(c), ccl_const_clit(T), X \= init(_), catch(ccl_resolve_type(T, R), _, fail), ( R = ptr(_, _) -> true ; ccl_is_arith(R) ), !.
ccl_const_read(E, ET, X) :- ccl_lang(c), compound(E), ( E = id(N) -> atom(N), ccl_const_agg(E, ET, ptr(X)) ; E = index(_, _) -> ccl_const_item(E, ET, X) ; E = member(O, F) -> atom(F), ccl_const_named(O), ccl_agg_member(O, F, ET, X0), ( X0 == init([]) -> X = none ; X = X0 ) ; ( E = deref(_) ; E = arrow(_, _) ; E = paren(_) ), ccl_const_place(E, L), L \== E, ccl_const_read(L, ET, X) ), !.
%% ... an element's address and an array moved by a constant, `(&a[0])[1]', `(a + 1)[0]', are the array and a place in it
ccl_const_row(paren(A), O, K) :- !, ccl_const_row(A, O, K).
ccl_const_row(addr(index(A, I)), O, K) :- !, ccl_const_eval(I, K0), integer(K0), ccl_const_row(A, O, K1), K is K0 + K1.
ccl_const_row(bin('+', A, I), O, K) :- !, ccl_const_eval(I, K0), integer(K0), ccl_const_row(A, O, K1), K is K0 + K1.
ccl_const_row(O, O, 0).
ccl_const_named(E) :- compound(E), ( E = id(N), atom(N) -> true ; E = compound_lit(T, _) -> ccl_lang(c), ccl_const_clit(T) ; ( E = member(O, _) ; E = index(O, _) ; E = arrow(O, _) ; E = paren(O) ; E = deref(O) ; E = addr(O) ; E = bin(_, O, _) ), ccl_const_named(O) ).
ccl_const_place(paren(E), L) :- !, ( compound(E), ccl_const_place(E, L0) -> L = L0 ; L = E ).
ccl_const_place(deref(paren(E)), L) :- !, ccl_const_place(deref(E), L).
ccl_const_place(deref(addr(L)), L) :- !.
ccl_const_place(deref(cast(PT, A)), L) :- ccl_lang(c), ccl_const_place(deref(A), L), L = compound_lit(T, _), catch(( ccl_resolve_type(PT, ptr(_, P)), ccl_type_canon(P, K), ccl_type_canon(T, K) ), _, fail), !.   % (1.6.300)
ccl_const_place(deref(bin('+', A, K)), index(A, K)) :- ccl_const_named(A), !, ccl_const_agg(A, T, _), ccl_resolve_type(T, arr(_, _)).
ccl_const_place(deref(A), index(A, int(0))) :- ccl_const_named(A), ccl_const_agg(A, T, _), ccl_resolve_type(T, arr(_, _)).
ccl_const_place(arrow(E, F), member(L, F)) :- ccl_const_place(deref(E), L).
ccl_item_int(ET, X, V) :- ccl_is_integer(ET), ( X == none -> V = 0 ; X = unit(U) -> ccl_w_cast(ET, U, V) ; X = init([item([], Y)]) -> ccl_const_eval(cast(ET, Y), V) ; X \= init(_), ccl_const_eval(cast(ET, X), V) ).
%% the member F of the aggregate O names: its type, and the item that initializes it, the last that does, or none; a bit-field
%% and a nested designator are no constant here
ccl_agg_member(O, F, MT, E) :- ccl_const_agg(O, T, Items), ccl_agg_struct(T), ccl_members_of(T, Ms), \+ ( nb_current('$ccl_mut_any', yes), ccl_lang(cpp), ck_sub_term(Mu, Ms), compound(Mu), Mu = mutable(F0), F0 == F ), ccl_member_pos(Ms, F, 0, I),   % (a mutable member's value is none, 1.6.291)
   
    I1 is I + 1, ccl_nth(I1, Ms, member(MT, F, W)), W == none, ( \+ ( member(item(Ds, _), Items), Ds \== [] ), catch(ccl_elide_record(T, Items, Is1, _), _, fail) -> true ; Is1 = Items ), ccl_agg_slots(Is1, Ms, 0, Slots),
    ( findall(X, member(I-X, Slots), Xs), last(Xs, E0) -> E = E0 ; E = none ).
ccl_agg_slots([], _, _, []).
ccl_agg_slots([item(Ds, X)|Is], Ms, C, [P-X|Ss]) :- ( Ds == [] -> ccl_init_at(Ms, C, P) ; Ds = [field(G)], ccl_member_pos(Ms, G, 0, P) ), C1 is P + 1, ccl_agg_slots(Is, Ms, C1, Ss).
ccl_agg_struct(T) :- catch(ccl_resolve_type(T, RT), _, fail), RT = base(_, [S]), compound(S), functor(S, struct, 2).
%% ... a `const' local with a constant initializer IS the constant (0.63's rule 11, `cpp_note_const'): libc++'s `__mu' writes
%% `const size_t __indx = is_placeholder<_Ti>::value - 1;' and indexes a tuple by it, and refused as a shadow it never folded.
%% A LOCAL SHADOWS A CONSTANT UNLESS IT IS ITSELF ONE (0.195): a `const' local was taken for one whatever it held, so a
%% `const int K' PARAMETER -- or a const local of a value no fold knows -- named the file-scope constant or the enumerator
%% K: `void g(const int K) { int a[K]; }' had the global's 8 elements where g(2) has 2. A local constant is an entry
%% `'$cv'(N)-V' of the frame that declares N, so that it leaves with its block -- C++'s const local (cpp_note_const), C23's
%% `constexpr' at block scope (6.7.1, 6.6/7, ccl_note_block_constants/2), made by the reader, the check and the lowering
%% where each declares the local -- and the innermost frame that holds N decides: a local of an inner block shadows it. A
%% C++ body's constants are kept for its walk too ('$cpp_lconsts', dropped where their block's walk ends, cpp_in_frame/1),
%% for what the walk makes apart from its frames: a lambda's body uses one with no capture ([expr.prim.lambda.capture]/7).
%% A name no frame holds is the file's: a named constant (ccl_named_constant/2), else an enumerator.
ccl_frame_with([F|Fs], N, F1) :- ( ( ccl_fr_in(F, N, _) ; ccl_fr_in(F, '$cv'(N), _) ) -> F1 = F ; ccl_frame_with(Fs, N, F1) ).
ccl_frame_constant(F, N, V) :- ccl_fr_in(F, '$cv'(N), V0), V0 \= agg(_, _), V = V0.   % ... nor in a block's frame (0.257)
ccl_body_constant(N, V) :- nb_current('$cpp_lconsts', LC), memberchk(N-V0, LC), !, V = V0.
%% UNSIGNED ARITHMETIC WRAPS, AND A NEGATIVE OPERAND OF AN UNSIGNED OPERATION IS CONVERTED FIRST (0.128; C 6.3.1.8, 6.2.5/9,
%% [expr.arith.conv], [basic.fundamental]/2): `~0u / 3' folded to 0 -- `~0u' was -1 and -1 / 3 is 0 -- where it is 0x55555555, `0u - 1' was
%% -1, `-1 < 0u' held, and `_Static_assert(~0UL / 3 == 0x5555555555555555UL)' failed. The values themselves stay untyped mathematical
%% integers; an operation whose operands and result are all small and not negative is the same in every type and is answered at once,
%% and only the rest asks the operands' types: where their common type is unsigned, the operands are converted to it, the operation is
%% done, and the result wraps to it (a comparison answers 0 or 1). `#if' has an evaluator of its own, every type 64 bits wide there
%% (1.6.196, pp_eval/2)
%% A SIGNED OPERATION WHOSE RESULT ITS TYPE DOES NOT HOLD IS WRAPPED AT ITS STEP (1.6.196; C17 6.5/5, undefined, as clang's evaluator
%% folds it under its word of the overflow, `result is -2'147'483'648'): `(2147483647 + 1) < 0' is 1, `(2147483647 + 1) / 2' is
%% -1073741824 -- a global's initializer, an enumerator and a static assertion computed the mathematical
%% sum, 0 and 1073741824, under that very word
ccl_cv_unary(E, V1, V) :-
    (   ccl_cv_small(V1), \+ nb_current('$ccl_bitint_read', yes) -> V = V1
    ;   catch(( ccl_type_of(E, T0), T0 \== unknown, ccl_promoted_or_unknown(T0, T1), T1 \== unknown, ccl_is_integer(T1) ), _, fail) -> ccl_cv_wrapped(T1, V1, V)
    ;   V = V1 ).
ccl_cv_binary(Op, A, B, X, Y, V0, V) :-
    (   ccl_cv_small(X), ccl_cv_small(Y), ccl_cv_small(V0), \+ nb_current('$ccl_bitint_read', yes) -> V = V0   % ... a file that names a _BitInt, whose arithmetic promotes nothing (C23 6.3.1.1/2), asks each operation's type (1.6.196): `(unsigned _BitInt(8))200 + (unsigned _BitInt(8))100' is 44
    ;   ccl_cv_typed_op(Op, Rel),
        catch(( ccl_type_of(A, TA), ccl_type_of(B, TB), TA \== unknown, TB \== unknown, ccl_is_integer(TA), ccl_is_integer(TB), ccl_usual(TA, TB, T) ), _, fail)
    ->  ( ccl_cv_unsigned(T) -> ccl_w_cast(T, X, X1), ccl_w_cast(T, Y, Y1), ccl_const_op(Op, X1, Y1, V1) ; V1 = V0 ), ( Rel == yes -> V = V1 ; ccl_cv_wrapped(T, V1, V) )
    ;   V = V0 ).
%% ... a value wrapped to its type, a signed one that changes noted where the caller asks for the undefined steps (ccl_const_ub/2)
ccl_cv_wrapped(T, V0, V) :- ccl_w_cast(T, V0, V), ( V \== V0, nb_current('$ccl_cv_ub', none), \+ ccl_cv_unsigned(T) -> ccl_cv_ub(range(V0, T)) ; true ).
%% a shift by clang's rule, its left operand's promoted type T of W bits: the operand as T holds it, a negative count the
%% other shift, a count past the width W - 1; an operand of no known type keeps the mathematical shift, its count not negative
ccl_cv_shift(Op, A, X, Y, V) :- catch(( ccl_type_of(A, AT), AT \== unknown, ccl_promoted_or_unknown(AT, T), T \== unknown, ccl_is_integer(T) ), _, fail), !,
    ( ccl_resolve_type(T, base(_, BS)), memberchk(bitint(BE), BS) -> ccl_bitint_width(BE, W) ; ccl_size_of(T, Sz), W is Sz * 8 ), ccl_w_cast(T, X, X1),
    ( ccl_w_cmp(Y, 0, <) -> ccl_w_neg(Y, Y1), ( Op == '<<' -> Op1 = '>>' ; Op1 = '<<' ) ; Y1 = Y, Op1 = Op ),
    ( integer(Y1), Y1 < W -> Y2 = Y1 ; Y2 is W - 1 ), ccl_const_op(Op1, X1, Y2, V0), ccl_w_cast(T, V0, V),
    ( nb_current('$ccl_cv_ub', none), ( ( Op1 \== Op ; Y2 \== Y1 ) -> U = shift(Y, T) ; Op1 == '<<', \+ ccl_cv_unsigned(T), \+ ( ccl_lang(cpp), ccl_std_at_least(20) ), ( ccl_w_cmp(X1, 0, <) -> U = shl_negative(X1) ; ccl_w_wrap(V0, W, false, V0) -> fail ; U = shl_discards ) ) -> ccl_cv_ub(U) ; true ).
ccl_cv_shift(Op, _, X, Y, V) :- ccl_const_op(Op, X, Y, V).
ccl_cv_small(X) :- integer(X), X >= 0, X < 2147483648.
ccl_cv_unsigned(T) :- ccl_is_integer(T), \+ ccl_is_bool_type(T), ccl_int_rank(T, _, true), !.
ccl_is_bool_type(T) :- ccl_resolve_type(T, base(_, S)), ( memberchk(bool, S) ; memberchk('_Bool', S) ), !.
ccl_cv_typed_op('+', no). ccl_cv_typed_op('-', no). ccl_cv_typed_op('*', no). ccl_cv_typed_op('/', no). ccl_cv_typed_op('%', no).
ccl_cv_typed_op('&', no). ccl_cv_typed_op('|', no). ccl_cv_typed_op('^', no).
ccl_cv_typed_op('<', yes). ccl_cv_typed_op('>', yes). ccl_cv_typed_op('<=', yes). ccl_cv_typed_op('>=', yes). ccl_cv_typed_op('==', yes). ccl_cv_typed_op('!=', yes).
%% THE UNDEFINED STEPS OF A CONSTANT'S EVALUATION (1.6.196): the first signed overflow or shift by a bad count that the evaluation of E
%% meets, in no arm that it does not take: range(Value, Type), shift(Count, Type), shl_negative(Value) or shl_discards, a signed left
%% shift whose bits its type does not hold as an unsigned one either
ccl_const_ub(E, U) :- ( nb_current('$ccl_cv_ub', Old) -> true ; Old = off ), nb_setval('$ccl_cv_ub', none), ( catch(once(ccl_const_eval(E, _)), _, true) -> true ; true ), nb_getval('$ccl_cv_ub', U0), nb_setval('$ccl_cv_ub', Old), U0 \== none, U = U0.
ccl_cv_ub(U) :- nb_setval('$ccl_cv_ub', U), ( nb_current('$cpp_eval_line', L) -> nb_setval('$cpp_eval_ub_at', L) ; true ).   % ... with the statement of a C++ evaluation that met it (cpp_ub_watched/4)
ccl_cv_unwatched(E, V) :- nb_setval('$ccl_cv_ub', off), ( catch(once(ccl_const_eval(E, V0)), _, fail) -> nb_setval('$ccl_cv_ub', none), V = V0 ; nb_setval('$ccl_cv_ub', none), fail ).
ccl_const_op('+', X, Y, V) :- ccl_w_add(X, Y, V).
ccl_const_op('-', X, Y, V) :- ccl_w_sub(X, Y, V).
ccl_const_op('*', X, Y, V) :- ccl_w_mul(X, Y, V).
ccl_const_op('/', X, Y, V) :- Y \== 0, ccl_w_div(X, Y, V).
ccl_const_op('%', X, Y, V) :- Y \== 0, ccl_w_mod(X, Y, V).
ccl_const_op('<<', X, Y, V) :- integer(Y), Y >= 0, ccl_w_shl(X, Y, V).
ccl_const_op('>>', X, Y, V) :- integer(Y), Y >= 0, ccl_w_shr(X, Y, V).
ccl_const_op('&', X, Y, V) :- ccl_w_bit(and, X, Y, V).
ccl_const_op('|', X, Y, V) :- ccl_w_bit(or, X, Y, V).
ccl_const_op('^', X, Y, V) :- ccl_w_bit(xor, X, Y, V).
ccl_const_op('<', X, Y, V) :- ( ccl_w_cmp(X, Y, <) -> V = 1 ; V = 0 ).
ccl_const_op('>', X, Y, V) :- ( ccl_w_cmp(X, Y, >) -> V = 1 ; V = 0 ).
ccl_const_op('<=', X, Y, V) :- ( ccl_w_cmp(X, Y, >) -> V = 0 ; V = 1 ).
ccl_const_op('>=', X, Y, V) :- ( ccl_w_cmp(X, Y, <) -> V = 0 ; V = 1 ).
ccl_const_op('==', X, Y, V) :- ( ccl_w_cmp(X, Y, =) -> V = 1 ; V = 0 ).
ccl_const_op('!=', X, Y, V) :- ( ccl_w_cmp(X, Y, =) -> V = 0 ; V = 1 ).
ccl_const_op('&&', X, Y, V) :- ( X \== 0, Y \== 0 -> V = 1 ; V = 0 ).
ccl_const_op('||', X, Y, V) :- ( ( X \== 0 ; Y \== 0 ) -> V = 1 ; V = 0 ).
%% the operations: a fast path in the engine's own arithmetic where the result cannot pass 61 bits, else the limbs
ccl_w_fits(X) :- integer(X), X < 576460752303423488, X > -576460752303423488.          % |X| < 2^59
ccl_w_neg(X, V) :- integer(X), !, V is -X.
ccl_w_neg(X, V) :- ccl_wide(X, w(S, M)), S1 is -S, ccl_narrow(w(S1, M), V).
ccl_w_add(X, Y, V) :- ccl_w_fits(X), ccl_w_fits(Y), !, V is X + Y.
ccl_w_add(X, Y, V) :- ccl_wide(X, A), ccl_wide(Y, B), ccl_w_add_(A, B, C), ccl_narrow(C, V).
ccl_w_sub(X, Y, V) :- ccl_w_fits(X), ccl_w_fits(Y), !, V is X - Y.
ccl_w_sub(X, Y, V) :- ccl_wide(X, A), ccl_wide(Y, w(S, M)), S1 is -S, ccl_w_add_(A, w(S1, M), C), ccl_narrow(C, V).
ccl_w_mul(X, Y, V) :- integer(X), integer(Y), X < 1073741824, X > -1073741824, Y < 1073741824, Y > -1073741824, !, V is X * Y.
ccl_w_mul(X, Y, V) :- ccl_wide(X, w(SA, MA)), ccl_wide(Y, w(SB, MB)), S is SA * SB, ccl_mag_mul(MA, MB, M), ccl_narrow(w(S, M), V).
ccl_w_divmod(X, Y, Q, R) :- integer(X), integer(Y), !, Q is X // Y, R is X - Q * Y.   % the quotient and the remainder of one division (0.132), truncated as C has them
ccl_w_divmod(X, Y, Q, R) :- ccl_wide(X, w(SA, MA)), ccl_wide(Y, w(SB, MB)), ccl_mag_divmod(MA, MB, Q0, R0), S is SA * SB, ccl_narrow(w(S, Q0), Q), ccl_narrow(w(SA, R0), R).
ccl_w_div(X, Y, V) :- integer(X), integer(Y), !, V is X // Y.                            % `//' truncates, as C does
ccl_w_div(X, Y, V) :- ccl_wide(X, w(SA, MA)), ccl_wide(Y, w(SB, MB)), ccl_mag_divmod(MA, MB, Q, _), S is SA * SB, ccl_narrow(w(S, Q), V).
ccl_w_mod(X, Y, V) :- integer(X), integer(Y), !, V is X - (X // Y) * Y.                 % the remainder takes the dividend's sign, as C has it
ccl_w_mod(X, Y, V) :- ccl_wide(X, w(SA, MA)), ccl_wide(Y, w(_, MB)), ccl_mag_divmod(MA, MB, _, R), ccl_narrow(w(SA, R), V).
ccl_w_shl(X, N, V) :- integer(X), N < 30, X < 1073741824, X > -1073741824, !, V is X << N.
ccl_w_shl(X, N, V) :- ccl_wide(X, w(S, M)), ccl_mag_shl(M, N, M1), ccl_narrow(w(S, M1), V).
ccl_w_shr(X, N, V) :- integer(X), !, V is X >> N.   % arithmetic: the floor, as every compiler here has it; past its 61 bits an integer shifts to its sign, as cocolog 1.14.0's `>>' answers any count (0.155: through 1.13.7 it took the count modulo 64, `1 >> 64' was 1, and 0.154 tested the count here)
ccl_w_shr(X, N, V) :- ccl_wide(X, w(S, M)), ccl_mag_shr(M, N, M1, Rem), ( S < 0, Rem == nonzero -> ccl_mag_add(M1, [1], M2) ; M2 = M1 ), ccl_narrow(w(S, M2), V).
ccl_w_bit(Op, X, Y, V) :- integer(X), integer(Y), !, ccl_w_bit_int(Op, X, Y, V).
ccl_w_bit(Op, X, Y, V) :- ccl_wide(X, A), ccl_wide(Y, B), ccl_w_tc(A, TA), ccl_w_tc(B, TB), ccl_mag_bit(Op, TA, TB, TC), ccl_w_untc(TC, C), ccl_narrow(C, V).
ccl_w_bit_int(and, X, Y, V) :- V is X /\ Y.
ccl_w_bit_int(or, X, Y, V) :- V is X \/ Y.
ccl_w_bit_int(xor, X, Y, V) :- V is xor(X, Y).
ccl_w_cmp(X, Y, O) :- integer(X), integer(Y), !, compare(O, X, Y).
ccl_w_cmp(X, Y, O) :- ccl_wide(X, w(SA, MA)), ccl_wide(Y, w(SB, MB)),
    ( SA < SB -> O = (<) ; SA > SB -> O = (>) ; ccl_mag_cmp(MA, MB, O0), ( SA < 0 -> ccl_w_flip(O0, O) ; O = O0 ) ).
ccl_w_flip(<, >). ccl_w_flip(>, <). ccl_w_flip(=, =).
%% a cast to an integer type wraps to its width, then to its signedness; to bool it is the test; to anything else the value
ccl_w_cast(T, X, V) :- X = bv(_, _, _), !, ccl_resolve_type(T, RT), ccl_cast_shape(RT, _, _), ir_fp_int(T, X, V).   % a long double's exact value (0.160), truncated as the lowering truncates it
ccl_w_cast(T, X, V) :- float(X), ccl_resolve_type(T, RT), ccl_cast_shape(RT, Bits, Signed), !, ( Signed == bool -> ( X =:= 0.0 -> V = 0 ; V = 1 ) ; ccl_w_sat_float(X, Bits, Signed, V) ).   % a floating value to an integer type truncates toward zero (6.3.1.4), and saturates (1.6.23)
ccl_w_cast(T, X, V) :- ccl_resolve_type(T, RT), ccl_cast_shape(RT, Bits, Signed), !, ccl_w_wrap(X, Bits, Signed, V).
ccl_w_cast(T, X, V) :- integer(X), ccl_is_float(T), !, V is X * 1.0.   % an integer to a floating type is a floating value
ccl_w_cast(T, X, V) :- X = big(_), ccl_is_float(T), !, ccl_w_float(X, V).   % ... a wide one too (0.129)
ccl_w_cast(_, X, X).
%% A FLOATING VALUE THAT THE INTEGER TYPE DOES NOT HOLD IS ITS MAXIMUM OR ITS MINIMUM (1.6.23): the conversion is undefined
%% (C17 6.3.1.4/1), and clang's fold, LLVM's APFloat, saturates -- `int a = 1e10;' is 2147483647, `unsigned u = -5.0;' 0,
%% `unsigned long long ull = 2e19;' 18446744073709551615, as gcc's too --, where the fold wrapped (0.108): 1410065408. An
%% infinity is the bound of its sign; a value in range is truncated toward zero, as before
ccl_w_sat_float(X, Bits, Signed, V) :- ccl_w_bounds(Bits, Signed, Min, Max),
    (   ccl_float_infinite(X) -> ( X > 0 -> V = Max ; V = Min )
    ;   ccl_float_int(X, X1), ( ccl_w_cmp(X1, Min, (<)) -> V = Min ; ccl_w_cmp(X1, Max, (>)) -> V = Max ; V = X1 ) ).
ccl_w_bounds(Bits, true, Min, Max) :- !, B1 is Bits - 1, ccl_pow2_mag(B1, P), ccl_mag_sub(P, [1], M), ccl_narrow(w(1, M), Max), ccl_narrow(w(-1, P), Min).
ccl_w_bounds(Bits, _, 0, Max) :- ccl_pow2_mag(Bits, P), ccl_mag_sub(P, [1], M), ccl_narrow(w(1, M), Max).
%% FLOATING VALUES AND WIDE INTEGERS (0.129): `truncate/1' and `* 1.0' have the engine's 61 bits, so `(__int128) 1e30' did not
%% fold (a global's initializer refused, global_init) and `(double) ((__int128) 1 << 100)' kept the integer as a double's value.
%% A double past 2^59 is an integer m * 2^e with m below 2^53 -- halving it is exact -- and the wide value is m shifted; a wide
%% integer is a double rounded to nearest, ties to even, from its top 53 bits, the next one and whether any lower bit is set.
%% An infinity or a NaN converts to no integer, and does not fold.
ccl_float_operand(float(X), X) :- float(X), !.
ccl_float_operand(neg(float(X)), Y) :- float(X), !, Y is -X.
ccl_float_operand(pos(float(X)), X) :- float(X), !.
%% ... AND ANY OTHER FLOATING CONSTANT (0.160): a long double's literal (`(int) 2.5L'), a float's (`(int) 9.5f', the cast of a
%% double it amounts to) and their arithmetic (`(int) (2.5L + 1.0L)', which C++ takes and clang folds in C too) are the
%% lowering's exact fold (ir_fp_value/2: the literal rounded once to its type, the operation exact, then rounded) where the
%% compiler is loaded. Their enumerator SILENTLY took the value after the one before it -- `enum { A = 7, B = (int) 2.5L, C, D =
%% (int) 9.5f }' was 7 8 9 10 where clang has 7 2 3 9 -- and `_Static_assert((int) 2.5L == 3, "")' passed. The shape is asked
%% first, so a cast of no floating operand costs one failed match: a floating literal, a cast to a real floating type, a sign
%% and the four operations over one of them
ccl_float_operand(E, X) :- ccl_float_shaped(E), catch(ir_fp_value(E, X0), error(existence_error(procedure, _), _), fail), ccl_float_folded(X0, X).
ccl_float_shaped(float(_)).
ccl_float_shaped(ldbl(_)).
ccl_float_shaped(quad(_)).
ccl_float_shaped(cast(T, _)) :- ccl_float_cast_type(T).
ccl_float_shaped(ccast(_, T, _)) :- ccl_float_cast_type(T).
ccl_float_shaped(neg(E)) :- ccl_float_shaped(E).
ccl_float_shaped(pos(E)) :- ccl_float_shaped(E).
ccl_float_shaped(paren(E)) :- ccl_float_shaped(E).
ccl_float_shaped(bin(Op, A, B)) :- memberchk(Op, ['+', '-', '*', '/']), ( ccl_float_shaped(A) -> true ; ccl_float_shaped(B) ).
ccl_float_shaped(cond(_, A, B)) :- ( ccl_float_shaped(A) -> true ; ccl_float_shaped(B) ).   % (1.6.300)
ccl_float_shaped(E) :- ccl_const_read(E, ET, _), catch(( ccl_resolve_type(ET, RT), ccl_is_float(RT) ), _, fail), !.   % (1.6.286)
ccl_float_shaped(id(N)) :- atom(N), ccl_consts_float(N, _), !.   % a const floating object's name (1.6.92; ir_fp_value/2 of 1.6.91 gives its value)
ccl_float_cast_type(T) :- catch(ccl_resolve_type(T, RT), _, fail), ccl_is_float(RT), !.
ccl_float_folded(X, X) :- float(X), !.
ccl_float_folded(X, X) :- X = bv(_, _, _).
ccl_float_int(X, V) :- A is abs(X), A =< 1.7976931348623157e308,
    (   A < 576460752303423488.0 -> V is truncate(X)
    ;   ccl_float_halve(A, 0, M, E), ccl_w_shl(M, E, V0), ( X < 0.0 -> ccl_w_neg(V0, V) ; V = V0 ) ).
ccl_float_halve(A, E0, M, E) :- ( A < 9007199254740992.0 -> M is truncate(A), E = E0 ; A1 is A / 2.0, E1 is E0 + 1, ccl_float_halve(A1, E1, M, E) ).
%% A DOUBLE AS M x 2^E EXACTLY, M odd (0 for a zero; `inf' and the sign for an infinity): one normalization for the
%% library (0.132), the lowering's constants (ccl_float_norm/4) and the stored reads below
ccl_float_parts(F, inf, S) :- ccl_float_infinite(F), !, ( F > 0 -> S = 1 ; S = -1 ).
ccl_float_parts(F, 0, 0) :- F =:= 0.0, !.
ccl_float_parts(F, M, E) :- A is abs(F), E0 is floor(log(A) / log(2)), ccl_float_norm(A, E0, BE, Mant), N0 is round(Mant * 4503599627370496),
    BE1 is BE - 52, ccl_float_odd(N0, BE1, N, E), ( F < 0 -> M is -N ; M = N ).
%% X = M x 2^E, M in [1, 2), from the estimate E0 held to a double's exponents, -1074 to 1023 (0.158): the estimate
%% `floor(log(X) / log(2))' is 1024 for the largest double, and 2.0 ** 1024 is an infinity, which cocolog 2.2.0 raises at
ccl_float_norm(X, E0, E, M) :- E1 is max(-1074, min(1023, E0)), ccl_float_norm_(X, E1, E, M).
ccl_float_norm_(X, E0, E, M) :- M0 is X / (2.0 ** E0), ( M0 >= 2.0 -> E1 is E0 + 1, ccl_float_norm_(X, E1, E, M) ; M0 < 1.0 -> E1 is E0 - 1, ccl_float_norm_(X, E1, E, M) ; E = E0, M = M0 ).
ccl_float_odd(N, E, N, E) :- N mod 2 =:= 1, !.
ccl_float_odd(N0, E0, N, E) :- N1 is N0 // 2, E1 is E0 + 1, ccl_float_odd(N1, E1, N, E).
ccl_float_of(inf, S, F) :- !, ccl_float_infinity(I), ( S > 0 -> F = I ; F is -I ).
ccl_float_of(M, E, F) :- F is float(M) * 2.0 ** E.   % float(M): since cocolog 2.2.0 `2.0 ** 0' is the integer 1, and 3.0 came back the integer 3 (0.158)
%% AN INFINITY WITHOUT ARITHMETIC (0.158): since cocolog 2.2.0 an arithmetic function raises at a float result that is an
%% infinity or a NaN (float_overflow, undefined), and at such an operand first, as swipl's check_float() does at its
%% float flags' defaults; a comparison, abs/1 and unary minus are not checked. So an infinity is told by comparing it with
%% the largest double, never by `F =:= F * 2', and made from its text, never by `1.0e308 * 10.0'; unary minus negates it
ccl_float_infinite(F) :- float(F), ( F > 1.7976931348623157e308 ; F < -1.7976931348623157e308 ), !.
ccl_float_infinity(1.0Inf).
%% A FLOAT KEPT EXACTLY WHERE A READ IS STORED (0.132): cocolog writes a float with 15 digits (`%.15g' in its
%% lib/term.cicili), which reads back as ANOTHER double for most values -- `0.1 + 0.2' writes `0.3', and the largest
%% double writes past itself and reads back as an infinity -- so a read served from the C store or from a C++ summary
%% held other literals than a fresh read, a silent wrong answer, and `0x1.fffffffffffffp1023' served from the store made
%% the lowering recurse without end (test/c/run/hexfloat.c, a second compile gate over one store: 7 GB). An item that
%% holds a float is stored as '$fz'(Item), each float in it as '$fl'(M, E) (ccl_float_parts/3); an item without one is
%% stored as it is, so a served read walks only the items that need it.
ccl_float_freeze(T0, T) :- ( ccl_has_float(T0) -> ccl_ff(T0, T1, no, _), T = '$fz'(T1) ; T = T0 ).
ccl_ff(X, Y, _, yes) :- float(X), !, ccl_float_parts(X, M, E), Y = '$fl'(M, E).
ccl_ff(X, X, F, F) :- \+ compound(X), !.
ccl_ff(X, Y, F0, F) :- functor(X, N, A), functor(Y, N, A), ccl_ff_args(1, A, X, Y, F0, F).
ccl_ff_args(I, A, _, _, F, F) :- I > A, !.
ccl_ff_args(I, A, X, Y, F0, F) :- arg(I, X, XI), arg(I, Y, YI), ccl_ff(XI, YI, F0, F1), I1 is I + 1, ccl_ff_args(I1, A, X, Y, F1, F).
%% A WALK THAT BUILDS NOTHING FIRST (0.188): the freeze built a copy of every item it was given and threw it away where no
%% float was found, nearly every item; an item is copied only where a float is in it. The last argument is the walk's last
%% call, so a list's tail goes on in the same frame
ccl_has_float(X) :- float(X), !.
ccl_has_float(X) :- compound(X), functor(X, _, A), ccl_hf_args(1, A, X).
ccl_hf_args(I, A, X) :- arg(I, X, XI), ( I =:= A -> ccl_has_float(XI) ; ccl_has_float(XI) -> true ; I1 is I + 1, ccl_hf_args(I1, A, X) ).
ccl_float_thaw('$fz'(X), Y) :- !, ccl_ft(X, Y).
ccl_float_thaw(X, X).
ccl_ft('$fl'(M, E), F) :- !, ccl_float_of(M, E, F).
ccl_ft(X, X) :- \+ compound(X), !.
ccl_ft(X, Y) :- functor(X, N, A), functor(Y, N, A), ccl_ft_args(1, A, X, Y).
ccl_ft_args(I, A, _, _) :- I > A, !.
ccl_ft_args(I, A, X, Y) :- arg(I, X, XI), arg(I, Y, YI), ccl_ft(XI, YI), I1 is I + 1, ccl_ft_args(I1, A, X, Y).
ccl_float_thaw_list([], []).
ccl_float_thaw_list([X|Xs], [Y|Ys]) :- ccl_float_thaw(X, Y), ccl_float_thaw_list(Xs, Ys).
ccl_w_float(X, F) :- ccl_wide(X, w(S, M)), ccl_mag_bits_be(M, Bits), length(Bits, N),
    (   N =< 53 -> ccl_bits_int(Bits, 0, I), F0 is I * 1.0
    ;   length(Hi, 53), append(Hi, [R|Lo], Bits), ccl_bits_int(Hi, 0, H0),
        ( R =:= 1, ( memberchk(1, Lo) ; H0 /\ 1 =:= 1 ) -> H is H0 + 1 ; H = H0 ),
        E is N - 53, F1 is H * 1.0, ccl_float_scale2(E, F1, F0) ),
    ( S < 0 -> F is -F0 ; F = F0 ).
ccl_bits_int([], I, I).
ccl_bits_int([B|Bs], I0, I) :- I1 is I0 * 2 + B, ccl_bits_int(Bs, I1, I).
ccl_float_scale2(0, F, F) :- !.
ccl_float_scale2(E, F0, F) :- F1 is F0 * 2.0, E1 is E - 1, ccl_float_scale2(E1, F1, F).
ccl_cast_shape(base(_, S), 1, bool) :- ( memberchk(bool, S) ; memberchk('_Bool', S) ), !.
ccl_cast_shape(base(_, S), Bits, Signed) :- memberchk(bitint(E), S), !, ccl_bitint_width(E, Bits), ( memberchk(unsigned, S) -> Signed = false ; Signed = true ).   % a _BitInt's own width, not its bytes' (1.6.196): `(_BitInt(5))20' was 20 for -12
ccl_cast_shape(RT, Bits, Signed) :- ccl_is_integer(RT), ccl_size_of(RT, Bytes), Bits is Bytes * 8, ( ccl_int_rank(RT, _, true) -> Signed = false ; Signed = true ).
ccl_w_wrap(X, 1, bool, V) :- !, ( X == 0 -> V = 0 ; V = 1 ).
ccl_w_wrap(X, Bits, Signed, V) :- integer(X), Bits =< 32, !, P is 1 << Bits, M0 is X mod P, ( M0 < 0 -> M is M0 + P ; M = M0 ), H is P // 2, ( Signed == true, M >= H -> V is M - P ; V = M ).
ccl_w_wrap(X, Bits, Signed, V) :- integer(X), Bits >= 61, ( X >= 0 ; Signed == true ), !, V = X.   % a value that fits in 61 bits is unchanged by a 64-bit wrap, unless it is negative and the type is unsigned
ccl_w_wrap(X, Bits, Signed, V) :- ccl_wide(X, w(S, M)), ccl_pow2_mag(Bits, P), ccl_mag_lowbits(M, Bits, L0),
    ( S < 0, L0 \== [] -> ccl_mag_sub(P, L0, L) ; L = L0 ),
    B1 is Bits - 1, ( Signed == true, ccl_mag_bit_set(L, B1) -> ccl_mag_sub(P, L, M1), ccl_narrow(w(-1, M1), V) ; ccl_narrow(w(1, L), V) ).
%% a value between the engine's integers and the limbs: w(Sign, Limbs), little-endian base 2^30, no trailing zero limb
ccl_wide(V, W) :- integer(V), !, ( V < 0 -> M is -V, S = -1 ; M = V, S = 1 ), ccl_limbs_of_int(M, Ls), ccl_w_norm(S, Ls, W).
ccl_wide(big(A), W) :- atom_codes(A, Cs), ( Cs = [0'-|Ds] -> S = -1 ; Ds = Cs, S = 1 ),
    ( Ds = [0'0, X|Hs], ( X == 0'x ; X == 0'X ) -> ccl_limbs_of_hex(Hs, [], Ls) ; ccl_limbs_of_dec(Ds, [], Ls) ), ccl_w_norm(S, Ls, W).   % a HEX, octal or binary literal past 2^60 is `big('0x...')' (0.94): read as decimal digits, `0xF000000000000000ull >> 60' folded to 0 and an array of that bound had no bytes (test/c/run/bighex.c)
ccl_w_norm(S, Ls0, w(S1, Ls)) :- ccl_mag_norm(Ls0, Ls), ( Ls == [] -> S1 = 1 ; S1 = S ).
ccl_narrow(w(S, M), V) :-
    (   M == [] -> V = 0
    ;   M = [L0] -> V is S * L0
    ;   M = [L0, L1] -> V is S * (L0 + L1 * 1073741824)
    ;   ccl_mag_dec(M, Ds), ( S < 0 -> atom_codes(A, [0'-|Ds]) ; atom_codes(A, Ds) ), V = big(A) ).
ccl_w_add_(w(SA, MA), w(SB, MB), C) :-
    (   SA =:= SB -> ccl_mag_add(MA, MB, M), ccl_w_norm(SA, M, C)
    ;   ccl_mag_cmp(MA, MB, O), ( O == (<) -> ccl_mag_sub(MB, MA, M), ccl_w_norm(SB, M, C) ; ccl_mag_sub(MA, MB, M), ccl_w_norm(SA, M, C) ) ).
ccl_w_tc(w(S, M), T) :- ( S >= 0 -> T = M ; ccl_pow2_mag(128, P), ccl_mag_sub(P, M, T) ).                    % two's complement at 128 bits
ccl_w_untc(T, C) :- ( ccl_mag_bit_set(T, 127) -> ccl_pow2_mag(128, P), ccl_mag_sub(P, T, M), C = w(-1, M) ; C = w(1, T) ).
%% the magnitudes
ccl_limbs_of_int(0, []) :- !.
ccl_limbs_of_int(M, [L|Ls]) :- L is M mod 1073741824, M1 is M // 1073741824, ccl_limbs_of_int(M1, Ls).
ccl_limbs_of_dec([], Ls, Ls).
ccl_limbs_of_dec([D|Ds], Acc0, Ls) :- V is D - 0'0, ccl_mag_mul_small(Acc0, 10, V, Acc1), ccl_limbs_of_dec(Ds, Acc1, Ls).
ccl_limbs_of_hex([], Ls, Ls).
ccl_limbs_of_hex([D|Ds], Acc0, Ls) :- ( D >= 0'a -> V is D - 0'a + 10 ; D >= 0'A -> V is D - 0'A + 10 ; V is D - 0'0 ), ccl_mag_mul_small(Acc0, 16, V, Acc1), ccl_limbs_of_hex(Ds, Acc1, Ls).
ccl_mag_norm(Ls, N) :- reverse(Ls, R0), ccl_drop_zeros(R0, R), reverse(R, N).
ccl_drop_zeros([0|Xs], R) :- !, ccl_drop_zeros(Xs, R).
ccl_drop_zeros(Xs, Xs).
ccl_mag_add(A, B, C) :- ccl_mag_add_(A, B, 0, C0), ccl_mag_norm(C0, C).
ccl_mag_add_([], [], 0, []) :- !.
ccl_mag_add_([], [], Cy, [Cy]) :- !.
ccl_mag_add_([], Bs, Cy, C) :- !, ccl_mag_add_([0], Bs, Cy, C).
ccl_mag_add_(As, [], Cy, C) :- !, ccl_mag_add_(As, [0], Cy, C).
ccl_mag_add_([A|As], [B|Bs], Cy, [D|Ds]) :- T is A + B + Cy, D is T mod 1073741824, Cy1 is T // 1073741824, ccl_mag_add_(As, Bs, Cy1, Ds).
ccl_mag_sub(A, B, C) :- ccl_mag_sub_(A, B, 0, C0), ccl_mag_norm(C0, C).                  % A >= B
ccl_mag_sub_([], [], 0, []) :- !.
ccl_mag_sub_(As, [], Bw, C) :- !, ccl_mag_sub_(As, [0], Bw, C).
ccl_mag_sub_([A|As], [B|Bs], Bw, [D|Ds]) :- T is A - B - Bw, ( T < 0 -> D is T + 1073741824, Bw1 = 1 ; D = T, Bw1 = 0 ), ccl_mag_sub_(As, Bs, Bw1, Ds).
ccl_mag_cmp(A, B, O) :- length(A, LA), length(B, LB), ( LA < LB -> O = (<) ; LA > LB -> O = (>) ; reverse(A, RA), reverse(B, RB), compare(O, RA, RB) ).
ccl_mag_mul_small([], _, Cy, Ls) :- ( Cy =:= 0 -> Ls = [] ; Ls = [Cy] ).               % K and the carry below 2^30
ccl_mag_mul_small([L|Ls], K, Cy, [R|Rs]) :- T is L * K + Cy, R is T mod 1073741824, Cy1 is T // 1073741824, ccl_mag_mul_small(Ls, K, Cy1, Rs).
ccl_mag_mul([], _, []) :- !.
ccl_mag_mul([A|As], B, C) :- ccl_mag_mul_small(B, A, 0, P), ccl_mag_mul(As, B, C1), ( C1 == [] -> ccl_mag_norm(P, C) ; ccl_mag_add(P, [0|C1], C) ).
ccl_mag_divmod(A, [K], Q, R) :- !, ccl_mag_divmod_small(A, K, Q, R0), ( R0 =:= 0 -> R = [] ; R = [R0] ).
ccl_mag_divmod(A, B, Q, R) :- ccl_mag_bits_be(A, Bits), ccl_mag_bits_be(B, BB), length(Bits, NA), length(BB, NB),   % THE DIVIDEND'S TOP NB-1 BITS ARE BELOW THE DIVISOR (0.132): they are the first remainder, one shift; the bits below are divided one at a time -- from the first bit, 10^4940's quotient was 16,400 steps over 550 limbs, 9 s for `long double x = 1e-4940dl;'
    (   NA < NB -> Q = [], R = A
    ;   Top is NB - 1, Low is NA - Top, ccl_mag_shr(A, Low, R0, _), length(Pre, Top), append(Pre, LowBits, Bits),
        ccl_mag_ldiv(LowBits, B, R0, QBits, R), ccl_mag_of_bits_be(QBits, Q) ).
ccl_mag_divmod_small(A, K, Q, R) :- reverse(A, BE), ccl_mag_dms_(BE, K, 0, QBE, R), reverse(QBE, Q0), ccl_mag_norm(Q0, Q).
ccl_mag_dms_([], _, R, [], R).
ccl_mag_dms_([L|Ls], K, R0, [Q|Qs], R) :- T is R0 * 1073741824 + L, Q is T // K, R1 is T mod K, ccl_mag_dms_(Ls, K, R1, Qs, R).
ccl_mag_bits_be(M, Bits) :- reverse(M, BE), ccl_limbs_bits_be(BE, Bits0), ccl_drop_zeros(Bits0, Bits).
ccl_limbs_bits_be([], []).
ccl_limbs_bits_be([L|Ls], Bits) :- ccl_limb_bits(29, L, B0), ccl_limbs_bits_be(Ls, B1), append(B0, B1, Bits).
ccl_limb_bits(-1, _, []) :- !.
ccl_limb_bits(I, L, [B|Bs]) :- B is (L >> I) /\ 1, I1 is I - 1, ccl_limb_bits(I1, L, Bs).
ccl_mag_ldiv([], _, R, [], R).
ccl_mag_ldiv([Bit|Bits], B, R0, [QB|QBs], R) :-
    ccl_mag_shl(R0, 1, R1a), ( Bit =:= 1 -> ccl_mag_add(R1a, [1], R1) ; R1 = R1a ),
    ( ccl_mag_cmp(R1, B, O), O \== (<) -> ccl_mag_sub(R1, B, R2), QB = 1 ; R2 = R1, QB = 0 ), ccl_mag_ldiv(Bits, B, R2, QBs, R).
ccl_mag_of_bits_be(Bits, M) :- ccl_mag_of_bits_(Bits, [], M0), ccl_mag_norm(M0, M).
ccl_mag_of_bits_([], M, M).
ccl_mag_of_bits_([B|Bs], Acc, M) :- ccl_mag_shl(Acc, 1, A1), ( B =:= 1 -> ccl_mag_add(A1, [1], A2) ; A2 = A1 ), ccl_mag_of_bits_(Bs, A2, M).
ccl_mag_shl(M, N, R) :- Q is N // 30, Rm is N mod 30, K is 1 << Rm, ccl_mag_mul_small(M, K, 0, M1), ( M1 == [] -> R = [] ; length(Z, Q), ccl_fill_zeros(Z), append(Z, M1, R0), ccl_mag_norm(R0, R) ).
ccl_fill_zeros([]).
ccl_fill_zeros([0|Z]) :- ccl_fill_zeros(Z).
ccl_mag_shr(M, N, R, Rem) :- Q is N // 30, Rm is N mod 30, ccl_mag_drop(Q, M, M1, Rem0), K is 1 << Rm, ccl_mag_divmod_small(M1, K, R, Rm2), ( ( Rem0 == nonzero ; Rm2 =\= 0 ) -> Rem = nonzero ; Rem = zero ).
ccl_mag_drop(0, M, M, zero) :- !.
ccl_mag_drop(_, [], [], zero) :- !.
ccl_mag_drop(Q, [L|Ls], M, Rem) :- Q1 is Q - 1, ccl_mag_drop(Q1, Ls, M, Rem1), ( ( L =\= 0 ; Rem1 == nonzero ) -> Rem = nonzero ; Rem = zero ).
ccl_mag_lowbits(M, Bits, L) :- Q is Bits // 30, Rb is Bits mod 30, ccl_mag_take(Q, M, Full, Rest), ( Rb > 0, Rest = [X|_] -> Mask is (1 << Rb) - 1, Y is X /\ Mask, append(Full, [Y], L0) ; L0 = Full ), ccl_mag_norm(L0, L).
ccl_mag_take(0, M, [], M) :- !.
ccl_mag_take(_, [], [], []) :- !.
ccl_mag_take(Q, [X|Xs], [X|Ys], Rest) :- Q1 is Q - 1, ccl_mag_take(Q1, Xs, Ys, Rest).
ccl_mag_bit_set(M, I) :- Q is I // 30, Rb is I mod 30, nth0(Q, M, L), (L >> Rb) /\ 1 =:= 1.
ccl_pow2_mag(Bits, P) :- ccl_mag_shl([1], Bits, P).
ccl_mag_bit(Op, A, B, C) :- length(A, LA), length(B, LB), Lm is max(LA, LB), ccl_mag_pad(A, Lm, A1), ccl_mag_pad(B, Lm, B1), ccl_mag_bit_(Op, A1, B1, C0), ccl_mag_norm(C0, C).
ccl_mag_pad(M, N, P) :- length(M, L), ( L >= N -> P = M ; K is N - L, length(Z, K), ccl_fill_zeros(Z), append(M, Z, P) ).
ccl_mag_bit_(_, [], [], []).
ccl_mag_bit_(Op, [A|As], [B|Bs], [C|Cs]) :- ccl_w_bit_int(Op, A, B, C), ccl_mag_bit_(Op, As, Bs, Cs).
ccl_mag_dec([], [0'0]) :- !.
ccl_mag_dec(M, Ds) :- ccl_mag_dec_(M, [], Ds).
ccl_mag_dec_([], Acc, Acc) :- !.
ccl_mag_dec_(M, Acc, Ds) :- ccl_mag_divmod_small(M, 10, Q, R), D is 0'0 + R, ccl_mag_dec_(Q, [D|Acc], Ds).

ccl_here(File, Line) :- ccl_ensure_globals, nb_getval('$ccl_file', File), nb_getval('$ccl_far', Line).
%% THE TAIL OF CLANG'S WORDS OF A CALL THAT NOTHING DECLARES, its flag among them (1.6.84): clang 23 names the warning that it
%% makes an error, `[-Wimplicit-function-declaration]', after a library function's words and any other's; the four places that
%% say the words read it
ccl_implicit_tail('; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]').
ccl_gensym(Prefix, Atom) :-
    ccl_ensure_globals, nb_getval('$ccl_gensym', N0), N is N0 + 1, nb_setval('$ccl_gensym', N),
    atomic_list_concat([Prefix, '_', N], Atom).
ccl_macro_error(Msg) :- ccl_here(F, L), throw(error(macro_error(Msg, here(F, L)), _)).
%% AN INSTANCE'S NAME (0.261; CCLLIB.md's phase 0.2): the type macro's name and its arguments' words, `vector<int>'
%% vector_int, `map<ulong, char *>' map_ulong_ptr_char -- readable, and the same in every unit, which the link needs. A
%% type's word: a basic type's short word (uint, ulong, llong, ldouble ...), a typedef's or a tag's name, ptr_ before a
%% pointer's target, a qualifier's word before what it qualifies (const_char, own_int); a value its digits
ccl_instance_name(Base, As, N) :- ccl_arg_words(As, Ws), atomic_list_concat([Base|Ws], '_', N).
ccl_arg_words([], []).
ccl_arg_words([A|As], [W|Ws]) :- ( integer(A) -> W = A ; A = int(V), integer(V) -> W = V ; ccl_type_word(A, W) ), ccl_arg_words(As, Ws).
ccl_type_word(base(Q, Ss), W) :- !, ccl_specs_word(Ss, W0), ccl_quals_word(Q, W0, W).
ccl_type_word(ptr(Q, T), W) :- !, ccl_type_word(T, W0), atom_concat(ptr_, W0, W1), ccl_quals_word(Q, W1, W).
ccl_type_word(arr(int(N), T), W) :- !, ccl_type_word(T, W0), atomic_list_concat([arr, N, W0], '_', W).
ccl_type_word(T, _) :- term_to_atom(T, A), atom_concat('no word for the type ', A, M), ccl_macro_error(M).
ccl_quals_word([], W, W) :- !.
ccl_quals_word(Q, W0, W) :- findall(X, ( member(X, [own, const, volatile, restrict, '_Atomic']), memberchk(X, Q) ), Xs), append(Xs, [W0], Ws), atomic_list_concat(Ws, '_', W).
ccl_specs_word([typedef(scoped(P0, N))], W) :- atom(N), !, ( append([global], P, P0) -> true ; P = P0 ), append(P, [N], Ws), atomic_list_concat(Ws, '__', W).   % a namespace's (1.6.214)
ccl_specs_word([typedef(N)], N) :- !.
ccl_specs_word([S], N) :- compound(S), functor(S, F, 2), memberchk(F, [struct, union, enum]), arg(1, S, N), atom(N), !.
ccl_specs_word(Ss, W) :- msort(Ss, S), ccl_basic_word(S, W), !.
ccl_specs_word(Ss, _) :- term_to_atom(Ss, A), atom_concat('no word for the type ', A, M), ccl_macro_error(M).
%% the basic types' words, by their specifiers sorted: the spellings of one type, one word
ccl_basic_word([char], char).                ccl_basic_word([char, signed], schar).         ccl_basic_word([char, unsigned], uchar).
ccl_basic_word([short], short).              ccl_basic_word([int, short], short).           ccl_basic_word([short, signed], short).
ccl_basic_word([int, short, signed], short). ccl_basic_word([short, unsigned], ushort).     ccl_basic_word([int, short, unsigned], ushort).
ccl_basic_word([int], int).                  ccl_basic_word([signed], int).                 ccl_basic_word([int, signed], int).
ccl_basic_word([unsigned], uint).            ccl_basic_word([int, unsigned], uint).
ccl_basic_word([long], long).                ccl_basic_word([int, long], long).             ccl_basic_word([long, signed], long).
ccl_basic_word([int, long, signed], long).   ccl_basic_word([long, unsigned], ulong).       ccl_basic_word([int, long, unsigned], ulong).
ccl_basic_word([long, long], llong).         ccl_basic_word([int, long, long], llong).      ccl_basic_word([long, long, signed], llong).
ccl_basic_word([int, long, long, signed], llong).  ccl_basic_word([long, long, unsigned], ullong).  ccl_basic_word([int, long, long, unsigned], ullong).
ccl_basic_word([float], float).              ccl_basic_word([double], double).              ccl_basic_word([double, long], ldouble).
ccl_basic_word(['_Bool'], bool).             ccl_basic_word([bool], bool).                  ccl_basic_word([void], void).
ccl_basic_word([wchar_t], wchar_t).          ccl_basic_word([char8_t], char8_t).            ccl_basic_word([char16_t], char16_t).         ccl_basic_word([char32_t], char32_t).   % C++'s own character types, by the names of C's typedefs (1.6.214)
ccl_basic_word([nullptr_t], nullptr_t).      % the type of `nullptr' (1.6.130): `p == nullptr' over an instance asks `<name>_eq_nullptr_t'

%% ---- resolving ------------------------------------------------------------------
%% a typedef resolves to its end in one step: the chain (size_t -> __darwin_size_t
%% -> unsigned long) is walked once per name and kept (the lowering of 170 lines
%% asked 16,600 resolutions, most of them links of a chain)
%% (asked 12,000 times in the lowering of 170 lines, most for a pointer or a
%% plain base type: the functor decides the clause, one try)
ccl_resolve_type(base(Q, [S|Ss]), base(Q, [S|Ss])) :- atom(S), !.               % a plain specifier list, the commonest: one call
ccl_resolve_type(base(Q, S), T) :- !, ccl_resolve_base(S, Q, T).
ccl_resolve_type(T, T).
ccl_resolve_base([S|Ss], Q, base(Q, [S|Ss])) :- atom(S), !.                      % a plain specifier list, the common case: one try
%% THE VARIABLE ARGUMENT LIST, `__builtin_va_list' (0.108): the platform ABI's own type -- on x86-64 SysV a
%% `struct __va_list_tag[1]' of 24 bytes (two 4-byte offsets and two pointers), on AAPCS64 Linux a 32-byte struct,
%% on Apple's arm64 a `char *' -- kept here as an array of words of that size, since nothing reads its fields but
%% LLVM's own `va_arg' instruction: a local is the object, a parameter the pointer it decays to, as C has it
ccl_resolve_base([typedef('__builtin_va_list')], Q, T) :- !, ccl_va_list_type(Q, T).
ccl_resolve_base([typedef(N)], Q, T) :- atom(N), ccl_cached_named('$ccl_r:', N, T1, ccl_resolve_typedef(N, T1)), !, ccl_add_quals(Q, T1, T).
ccl_resolve_base([typedef(N)], Q, T) :- atom(N), ccl_lang(cpp), ccl_tag(N, Ms), !, ccl_tag_type(N, Ms, Q, T).   % C++: a tag's name is a type name; a template-id (a compound) stays as it is
ccl_resolve_base([typedef(scoped(P, N))], Q, T) :- ccl_lang(cpp), nb_current('$ccl_ns_held', [_|_]), ccl_ns_alias(scoped(P, N), T0), !, ccl_resolve_type(T0, T1), ccl_add_quals(Q, T1, T).   % a namespace's typedef of an instance's type (1.6.214, ccl_ns_alias/2)
ccl_resolve_base([typedef(scoped([global], N))], Q, T) :- atom(N), ccl_lang(cpp), !, ccl_resolve_base([typedef(N)], Q, T).   % C++: `::N' is the global N, which keeps the bare name (0.201): libc++ 18's `typedef ::timespec __libcpp_timespec_t;' at file scope resolved to nothing, and `std::barrier''s wait met `decltype(__ts.tv_sec)' of no type
%% typeof(x): the TYPE when a type was written (GNU's, and C23's own), else the expression's -- nothing
%% resolved it before, so a `typeof' reached the lowering as a specifier it could not take
ccl_resolve_base([typeof(spelled(_, X))], Q, T) :- !, ccl_resolve_base([typeof(X)], Q, T).   % a void operand's spelling kept for the words (1.6.41, ccl_typeof_here/2)
ccl_resolve_base([typeof(unqual(X))], Q, T) :- !, ccl_resolve_base([typeof(X)], [], T0), ccl_strip_quals(T0, T1), ccl_add_quals(Q, T1, T).   % C23's typeof_unqual: the top-level qualifiers off
ccl_resolve_base([typeof(X)], Q, T) :- ccl_type_term(X), !, ccl_resolve_type(X, T0), ccl_add_quals(Q, T0, T).
ccl_resolve_base([typeof(X)], Q, T) :- ( ccl_literal_type(X, T0) -> true ; ccl_type_of(X, T0) ), T0 \== unknown, !, ccl_resolve_type(T0, T1), ccl_place_free(T1, T2), ccl_add_quals(Q, T2, T).   % the type alone, where its object lies off (0.203)
ccl_resolve_base([decltype(E)], Q, base(Q, [unsigned, long])) :- ccl_lang(cpp), ccl_sizeof_expr(E), !.   % C++: libc++ spells size_t `decltype(sizeof(int))', and the type of a sizeof is size_t: the concrete type here, or the chain turns
ccl_resolve_base([decltype(paren(E))], _, T) :- ccl_lang(cpp), ccl_type_of(E, T0), T0 \== unknown, !,   % `decltype((x))': an lvalue's, a reference (0.197; the desugaring's cpp_decltype_paren/2 decides it in full)
    ( E = id(N), atom(N), ccl_enum_value(N, _) -> T = T0 ; ccl_unref(T0, T1), T = ref([], T1) ).
ccl_resolve_base([decltype(E)], Q, T) :- ccl_lang(cpp), ccl_type_of(E, T0), T0 \== unknown, !, ccl_add_quals(Q, T0, T).
ccl_resolve_base([struct(Tag, none)], Q, base(Q, [struct(Tag, Ms)])) :- ccl_tag(Tag, Ms), !.
ccl_resolve_base([class(Tag, none)], Q, base(Q, [struct(Tag, Ms)])) :- atom(Tag), ccl_lang(cpp), ccl_tag(Tag, Ms), !.   % C++: `class Fo fo;' over `struct Fo' or `class Fo' -- the desugared program's classes are C's structs -- was `not lowered yet: specs([class('Fo',none)])' (1.6.72)
ccl_resolve_base([class(Tag, none)], Q, base(Q, [struct(Tag, none)])) :- atom(Tag), ccl_lang(cpp), \+ catch(cpp_class_l(Tag, _), _, fail), !.   % ... and one declared alone, as `struct K' is (1.6.214): `struct K *a; class K *b = a;' was refused
ccl_resolve_base([union(Tag, none)], Q, base(Q, [union(Tag, Ms)])) :- ccl_tag(Tag, Ms), !.
ccl_resolve_base([enum(Tag, none)], Q, base(Q, [enum(Tag, Ms)])) :- atom(Tag), ccl_tag(Tag, Ms), Ms = [enum_base(_)|_], !.   % an enum with a FIXED underlying type named `enum E' is its base's size and type (C23 6.7.2.2, [dcl.enum]; 0.194): it was an int's
%% A VECTOR TYPE (0.162): the reader's `vector(size, Bytes, E)' (GCC's `vector_size') or `vector(ext, N, E)' (clang's `ext_vector_type')
%% resolves to `vec(K, N, E)', N its element count, where the count folds and the element resolves; over a template's own parameter
%% (libc++'s `__simd_vector<_Tp, _Np>') it stays as written until the instance binds them
ccl_resolve_base([vec(K, N, E)], Q, base(Q, [vec(K, N, E)])) :- !, nb_setval('$ccl_vecs', yes).
ccl_resolve_base([vector(K, X, E0)], Q, base(Q, [vec(K, N, E)])) :- ccl_resolve_type(E0, E), ccl_vec_count(K, X, E, N), !, nb_setval('$ccl_vecs', yes).   % a unit that has a vector ('$ccl_vecs'), whose operators ask their operands' types (1.6.196)
ccl_resolve_base(S, Q, base(Q, S)).
ccl_vec_count(ext, swizzle(N), _, N) :- !.
ccl_vec_count(ext, X, _, N) :- catch(ccl_const_eval(X, N), _, fail), integer(N), N > 0, !.
ccl_vec_count(size, X, E, N) :- catch(ccl_const_eval(X, B), _, fail), integer(B), catch(ccl_size_of(E, S), _, fail), integer(S), S > 0, N is B // S, N > 0, !.
ccl_vector_type(T) :- nonvar(T), T \== unknown, ccl_resolve_type(T, base(_, [vec(_, _, _)])), !.
ccl_vector_parts(T, K, N, E) :- nonvar(T), ccl_resolve_type(T, base(_, [vec(K, N, E)])), !.
%% the type a vector comparison answers ([expr.rel] for vectors, GCC's and clang's): a vector of the signed integer of the element's
%% size, of the same count and kind, its lanes -1 or 0
ccl_vector_mask(T, base([], [vec(K, N, M)])) :- ccl_vector_parts(T, K, N, E), ccl_size_of(E, S), ccl_signed_of_size(S, M), !.
ccl_signed_of_size(1, base([], [signed, char])).
ccl_signed_of_size(2, base([], [short])).
ccl_signed_of_size(4, base([], [int])).
ccl_signed_of_size(8, base([], [long])).   % clang's GetSignedVectorType: a long before a long long (1.6.196)
ccl_signed_of_size(16, base([], ['__int128'])).
ccl_vector_bool_elem(E) :- ccl_resolve_type(E, base(_, S)), ( S == [bool] ; S == ['_Bool'] ), !.
ccl_ext_swizzle(T, N, E, Is) :- nonvar(T), catch(ccl_vector_parts(T, ext, C, E), _, fail), \+ ccl_vector_bool_elem(E), atom(N), atom_codes(N, Cs), ccl_swizzle_ixs(Cs, C, Is), Is \== [], !.
ccl_swizzle_ixs(Cs, C, Is) :- memberchk(Cs-K, ["lo"-lo, "hi"-hi, "even"-even, "odd"-odd]), !, H is (C + 1) // 2, H1 is H - 1,
    \+ ( C =:= 1, memberchk(K, [hi, odd]) ),
    findall(I, ( between(0, H1, J), ( K == lo -> I = J ; K == hi -> I is H + J ; K == even -> I is 2 * J ; I is 2 * J + 1 ) ), Is).   % AN ODD COUNT IS TAKEN AS THE NEXT EVEN ONE (1.6.193; clang's ExtVectorType accessors): `.lo' of three elements is two, and `.hi' and `.odd' name one past the vector's end, which no read defines and a store leaves out
ccl_swizzle_ixs([S|Ds], C, Is) :- memberchk(S, [0's, 0'S]), !, Ds \== [], findall(I, ( member(D, Ds), ccl_swizzle_hex(D, I) ), Is), length(Is, L), length(Ds, L), forall(member(I, Is), I < C).
ccl_swizzle_ixs(Cs, C, Is) :- ( forall(member(X, Cs), memberchk(X, "xyzw")) -> L = "xyzw" ; forall(member(X, Cs), memberchk(X, "rgba")) -> L = "rgba" ),
    findall(I, ( member(X, Cs), nth0(I, L, X) ), Is), forall(member(I, Is), I < C).
ccl_swizzle_hex(D, I) :- ( D >= 0'0, D =< 0'9 -> I is D - 0'0 ; D >= 0'a, D =< 0'f -> I is D - 0'a + 10 ; D >= 0'A, D =< 0'F -> I is D - 0'A + 10 ).
ccl_type_term(T) :- compound(T), functor(T, F, _), memberchk(F, [base, ptr, arr, fn, ref, rref]).
%% what a C++ tag's name stands for, told by its members' shape: enumerators,
%% plain members (a struct), or a class's (a constructor, a method, a label)
ccl_tag_type(N, Ms0, Q, base(Q, [union(N, Ms)])) :- ccl_is_union_tag(Ms0), !, ccl_tag(N, Ms).   % a UNION with constructors: a class whose members share storage
ccl_tag_type(N, Ms0, Q, base(Q, [enum(N, Ms)])) :- ccl_is_enum_tag(Ms0), !, ccl_tag(N, Ms).
ccl_tag_type(N, Ms, Q, base(Q, [struct(N, Ms2)])) :- ccl_class_shape(Ms), ccl_tag_struct(N, Ms2), !.   % the class desugared: its struct, noted beside the raw class
%% ... a class whose registration runs is not complete yet (1.6.284; [class.pre]/2): `struct J { std::vector<J> a; bool operator==(const J &) const = default; };' put the class as the reader wrote it into the
%% instances that vector<J> asked, `not lowered yet: class('J') (function forward.c1.const_J_r)'
ccl_tag_type(N, Ms, Q, base(Q, [struct(N, none)])) :- ccl_class_shape(Ms), nb_current('$cpp_reg_open', Os), is_list(Os), memberchk(N, Os), !.
ccl_tag_type(N, Ms, Q, base(Q, [class(class, N, [], Ms)])) :- ccl_class_shape(Ms), !.
ccl_tag_type(N, Ms, Q, base(Q, [struct(N, Ms)])).
%% A TAG'S MEMBERS TELL AN ENUM FROM A STRUCT: its enumerators, or the underlying type kept before them
%% (ccl_enum_members//3 in the reader) -- which is the only thing that tells `enum class C : size_t { }',
%% libc++'s strong typedef for a count, from an empty struct. Asked wherever a tag's name is resolved,
%% cast to, or taken as a scope.
%% ... and a marker before them tells a UNION-CLASS from a struct, the same way: libc++'s `basic_string::__rep'
%% is a union with four constructors -- a class whose members share storage, so its LAYOUT is a union's while its
%% constructors and methods are a class's
ccl_is_union_tag([union_tag|_]).
ccl_is_enum_tag([enumerator(_, _)|_]).
ccl_is_enum_tag([enum_base(_)|_]).
ccl_tag_struct(N, Ms) :- ccl_cached_named('$ccl_ts:', N, Ms, ( ccl_tab_member('$ccl_tags', N, Ms), \+ ccl_class_shape(Ms) )).
%% a member list that is a CLASS's and not a plain struct's: something in it is no data member. The
%% `align_as' a class states is LAYOUT and not a member, so it counts for neither shape -- read as one,
%% an `alignas' struct answered its raw class where its desugared struct was meant and `sizeof' had
%% nothing to lay out.
ccl_class_shape(Ms) :- member(M, Ms), \+ ccl_layout_marker(M), M \= member(_, _, _), !.
ccl_layout_marker(align_as(_)).
ccl_layout_marker(tagdef(_, _)).                                   % C'S DECLARATION OF NO MEMBER AMONG THE MEMBERS (1.6.123): `int;' and `struct V { int q; };' in a struct, no storage; the reader's mark, its line for clang's warning
ccl_layout_marker(virtual_base).                                   % a class whose FIRST base is VIRTUAL (0.110): its `$base' is reached through the vtable's vbase offset
ccl_layout_marker(virtual_base_of(_)).                             % ... and its base-subobject form `C.nv', the shared base not laid out (a diamond's later path)
ccl_layout_marker(vbase_ref(_, _, _)).                           % A LATER VIRTUAL BASE's slot `$base$K' (0.172): a pseudo-member of no storage, reached through the table's vbase offset at its place
ccl_layout_marker(empty_sub(_, _)).                                % AN EMPTY BASE (0.199): no storage, an empty subobject in the way of a member of its type -- laid after the base member it names, or first (0.235; ccl_empty_bases_at/11)
ccl_layout_marker(abi_at(_)).                                      % THE ABI'S PLACES of a class's bases and members (1.6.196; cpp_abi_mark/5, ccl_members_layout/5)
ccl_layout_marker(empty_vsub(_, _)).                               % ... and an EMPTY VIRTUAL BASE the class does not hold (0.235): laid after the non-virtual part -- a plain base takes offset 0 before it -- and no route of the lowering stops at a class that names it
ccl_layout_marker(twin(_)).                                        % C'S SECOND RECORD OF NO TAG OF THE SAME MEMBERS (1.6.218): a type of its own (ccl_class_twin//4)
ccl_layout_marker(transparent).                                    % GCC'S `transparent_union' (1.6.83): a call's argument of a member's type builds the union (ir_args_/5)
ccl_layout_marker(pack(_)).                                        % GCC'S `#pragma pack(N)' (1.6.82): each member's alignment capped at N (ccl_member_align/4)
ccl_layout_marker(packed(_)).                                      % GCC'S `packed' ON A STRUCT OR A UNION (0.203): its members aligned at one, a bitfield at the next bit (ccl_member_align/4)
ccl_layout_marker('$nonpod').                                      % A CLASS THAT IS NOT A POD FOR THE PURPOSE OF LAYOUT (the Itanium ABI's term, as clang decides it; 0.135): as a base or a `[[no_unique_address]]' member it takes its DATA size and lends its tail padding (ccl_data_size/2)
ccl_layout_marker(final_class).                                    % A CLASS DECLARED `final' (0.206): no member, the mark `__is_final' asks
ccl_layout_marker(ms_struct(_)).                                   % GCC'S `ms_struct' AND `gcc_struct' AND #pragma ms_struct (1.6.196): attr, gcc or pragma (ccl_ms_record/1)
ccl_layout_marker(vis(_)).                                         % A CLASS'S VISIBILITY (1.6.196): its own attribute's or the pragma's in force, which its tables and its typeinfo take (ir_vis_word/5)
ccl_layout_marker(cppattr(_, _)).                                  % AN ATTRIBUTE OF A CLASS OR OF A MEMBER THAT THE DESUGARING ASKS (1.6.196): cppattr(tag, nodiscard(Words)), cppattr(member(N), deprecated(Line, Words)), cppattr(ctor(Line), A)
ccl_layout_marker(abi_tag(_)).                                     % A CLASS'S ABI TAGS (0.236): no member, the strings the mangler spells after its name
%% which kind of virtual-base struct a type is: `complete' (the base laid LAST, at a place only the complete object knows)
%% or `nv(T)' (the base elsewhere in the complete object); either is reached through the vtable, never statically
ccl_vbase_kind(T, K) :- ccl_members_of_(T, Ms), ( memberchk(virtual_base, Ms) -> K = complete ; memberchk(virtual_base_of(VT), Ms) -> K = nv(VT) ).
%% a later virtual base's slot N of a struct, its type and its offset's place in the table (0.172); and every such slot as a member
ccl_vbase_ref(T, N, VT, Off) :- ccl_members_of_(T, Ms), memberchk(vbase_ref(N, VT, Off), Ms).
ccl_vbase_refs(T, Rs) :- ( ccl_members_of_(T, Ms) -> findall(member(VT, N, none), member(vbase_ref(N, VT, _), Ms), Rs) ; Rs = [] ).
ccl_resolve_typedef(N, T) :- ccl_typedef_of(N, T0), ccl_resolve_type(T0, T).
ccl_add_quals([], T, T) :- !.
ccl_add_quals(Q, base(Q0, S), base(Q1, S)) :- !, append(Q, Q0, Q1).
ccl_add_quals(Q, ptr(Q0, T), ptr(Q1, T)) :- !, append(Q, Q0, Q1).
ccl_add_quals(Q, block(Q0, T), block(Q1, T)) :- !, append(Q, Q0, Q1).   % `const B b' of a block's typedef: its const was lost, and `b = 0' was built (1.6.214)
ccl_add_quals(Q, memptr(C, Q0, T), memptr(C, Q1, T)) :- !, append(Q, Q0, Q1).   % `const PM &' of a typedef of `int U::*' (1.6.285): its const was lost, and the reference bound no `&U::n'
ccl_add_quals(Q, arr(N, E), arr(N, E1)) :- !, ccl_add_quals_cv(Q, Q1), ccl_add_quals(Q1, E, E1).   % an array typedef's const is its elements' (1.6.214; [basic.type.qualifier]/3, C17 6.7.3/9): `typedef int A3[3]; const A3 a;' lost it, `a[0] = 1' built and `const T &' deduced none
ccl_add_quals(_, T, T).
ccl_add_quals_cv(Q, Q1) :- findall(X, ( member(X, Q), memberchk(X, [const, volatile]) ), Q1).
%% the one door for a struct's members, so the LAYOUT MARKERS a tag carries beside them (`align_as')
%% are taken out here: the check's field walks and the lowering's member roads read this, and a marker
%% where a member/3 is expected fails a walk without a word (`phase(check)')
ccl_members_of(T, Ms) :- ccl_members_of_(T, Ms0), ccl_data_members(Ms0, Ms).
ccl_data_members([], []) :- !.
ccl_data_members([M|Ms], Out) :- ( ( ccl_layout_marker(M) ; M == union_tag ) -> Out = Out1 ; Out = [M|Out1] ), ccl_data_members(Ms, Out1).   % ... and a UNION CLASS's tag mark (0.121): `U u = {5}' initializes the first MEMBER, which the mark stood in front of
ccl_members_of_(memptr(_, _, F), [member(ptr([], base([], [void])), ptr, none), member(base([], [long]), adj, none)]) :- ccl_resolve_type(F, fn(_, _, _)), !.   % the two fields of a pointer to member function (0.100), read as `pm.ptr' by the call the desugaring makes
ccl_members_of_(base(_, [struct(_, Ms)]), Ms) :- Ms \== none, !.                 % resolved already: no resolution
ccl_members_of_(base(_, [union(_, Ms)]), Ms) :- Ms \== none, !.
ccl_members_of_(T, Ms) :- ccl_resolve_type(T, T1), ( T1 = base(_, [struct(_, Ms)]) ; T1 = base(_, [union(_, Ms)]) ), Ms \== none, !.
ccl_members_of_(T, Ms) :- ccl_resolve_type(T, base(_, [class(_, _, _, Ms0)])), !, findall(member(MT, N, I), ( member(member(MT, N, I), Ms0), \+ ( MT = base(Q, _), memberchk(static, Q) ) ), Ms).   % C++: a class's data members, the statics apart
%% C 6.7.9: A DESIGNATED INITIALIZER LIST MADE POSITIONAL (0.108), for a global's constant, which is written
%% member by member and element by element: `.f = v' and `[k] = v' move the cursor, a later designation of the
%% same slot replaces it, `.a.b = v' and `[1].x = v' gather under their slot as a sub-list (itself normalized where
%% it is emitted), a member of an anonymous struct or union goes through the member that holds it, a hole is
%% `init([])', the type's zero; a union keeps the one member given last, which stands first among the slots (1.6.196: a global
%% `union u g = { .i = 5, .c = { 'a' } };' kept the first one, 5 where clang gives 97, with no word). A list with no designator is
%% as written. A SLOT PAST EVERY ONE BEFORE IT IS A NEW ONE, and the list is written out from the slots sorted by their places
%% (1.6.196): each item was looked for among the slots of all before it, and a table of `[i] = v' took the square of its items
ccl_init_norm(_, Items, Out) :- \+ ( member(item(Ds, _), Items), Ds \== [] ), !, Out = Items.
ccl_init_norm(T, Items, Out) :- ccl_resolve_type(T, T1), ccl_init_place(Items, T1, 0, -1, [], Slots),
    (   T1 = base(_, [union(_, Ms)]) -> ( Slots = [I-V|_] -> ccl_nth0_member(Ms, I, N), Out = [item([field(N)], V)] ; Out = [] )
    ;   findall(I, member(I-_, Slots), Is), max_list(Is, Max), keysort(Slots, Sorted), ccl_init_fill(0, Max, Sorted, Out0), ( T1 = base(_, [struct(_, _)]), ccl_members_of(T1, SMs), memberchk(member(_, anon, _), SMs) -> ccl_init_named(Out0, SMs, Out) ; Out = Out0 ) ).
ccl_nth0_member(Ms, I, N) :- I1 is I + 1, ccl_nth(I1, Ms, member(_, N, _)).
ccl_init_fill(I, Max, _, []) :- I > Max, !.
ccl_init_fill(I, Max, Slots, [item([], V)|Out]) :- ccl_init_take(Slots, I, V, Slots1), I1 is I + 1, ccl_init_fill(I1, Max, Slots1, Out).
%% ... an unnamed bit-field takes no item, nor a hole of the list (1.6.196; C17 6.7.9/9): `struct { int a; long : 0; int b, d; } g = { 1, 2, .d = 4 };'
%% at file scope had one item more than its members, `excess elements in struct initializer', and its d the zero
ccl_init_named([], _, []) :- !.
ccl_init_named([I|Is], [M|Ms], Out) :- !, ( M = member(_, anon, W), W \== none -> Out = Out1 ; Out = [I|Out1] ), ccl_init_named(Is, Ms, Out1).
ccl_init_named(Is, _, Is).
%% the value of the place I and the slots after it: of two slots of one place the later one, which stands first, is its value
ccl_init_take([], _, init([]), []).
ccl_init_take([J-V0|Ss], I, V, Ss1) :- ( J < I -> ccl_init_take(Ss, I, V, Ss1) ; J =:= I -> V = V0, Ss1 = Ss ; V = init([]), Ss1 = [J-V0|Ss] ).
%% the slots, the newest first, with the greatest place so far
ccl_init_place([], _, _, _, S, S).
ccl_init_place([item(Ds0, V)|Is], T, Cur, Mx, S0, S) :-
    ccl_init_route(T, Ds0, Ds),
    (   Ds = [] -> ( ccl_record_type(T), ccl_members_of(T, Ms0) -> ccl_init_at(Ms0, Cur, I) ; I = Cur ), Rest = []
    ;   Ds = [at(K)|Rest] -> ccl_const_eval(K, I)
    ;   Ds = [field(F)|Rest] -> ccl_members_of(T, Ms), ccl_member_pos(Ms, F, 0, I) ),
    (   Rest == [] -> ccl_init_set(S0, I, Mx, V, S1)
    ;   ( I =< Mx, select(I-init(L), S0, S2) -> append(L, [item(Rest, V)], L1) ; S2 = S0, L1 = [item(Rest, V)] ), S1 = [I-init(L1)|S2] ),
    Cur1 is I + 1, Mx1 is max(I, Mx), ccl_init_place(Is, T, Cur1, Mx1, S1, S).
ccl_init_set(S0, I, Mx, V, [I-V|S1]) :- ( I =< Mx, select(I-_, S0, S1) -> true ; S1 = S0 ).
ccl_member_pos([member(_, N, _)|_], N, I, I) :- !.
ccl_member_pos([_|Ms], N, I0, I) :- I1 is I0 + 1, ccl_member_pos(Ms, N, I1, I).
%% `.u' of a member of an anonymous struct or union is `.$anonK.u'
ccl_init_route(T, [field(F)|Rest], Ds) :- ccl_members_of(T, Ms), \+ memberchk(member(_, F, _), Ms), ccl_anon_route(T, F, A, _), !, Ds = [field(A), field(F)|Rest].
ccl_init_route(_, Ds, Ds).
%% C99's `__func__' (6.4.2.2), and GNU's `__FUNCTION__' and `__PRETTY_FUNCTION__' beside it: the enclosing function's name (0.108)
ccl_func_name(N) :- memberchk(N, ['__func__', '__FUNCTION__', '__PRETTY_FUNCTION__']), \+ ccl_declared(N, _), !.
%% AN EXT VECTOR'S SWIZZLE (1.6.165; clang's ext_vector_type, ExtVectorElementExpr): `v.x', `v.wzyx', `v.s3', `v.hi' over a vector
%% of ext_vector_type are its elements by their names -- x, y, z, w or r, g, b, a, the first four, not mixed; s or S and a hex digit
%% each, any element; lo, hi, even and odd, a half of an even count --, one element its type, several a vector of them. It was
%% `not lowered yet: no_member(x, ...)' and `__has_feature(attribute_ext_vector_type)' answered 0
ccl_member_type(T, N, MT) :- atom(N), ccl_ext_swizzle(T, N, E, Is), !, length(Is, K), ( K =:= 1 -> MT = E ; MT = base([], [vector(ext, swizzle(K), E)]) ).   % its own form, which names itself by the program's typedef of it (1.6.196, ir_vec_text/2)
ccl_member_type(T, '$base!', MT) :- !, ccl_member_type(T, '$base', MT).   % the virtual base AT ITS PLACE in the complete object: a constructor's and a destructor's name for it
ccl_member_type(T, '$base', MT) :- ccl_vbase_ref(T, '$base', MT0, _), !, MT = MT0.   % a nearly empty primary virtual base's pseudo-member (0.174)
ccl_member_type(T, '$base', MT) :- ccl_vbase_kind(T, nv(MT0)), !, MT = MT0.
ccl_member_type(T, N, MT) :- atom(N), sub_atom(N, 0, 6, _, '$base$'), ccl_vbase_ref(T, N, MT0, _), !, MT = MT0.   % a later virtual base's slot (0.172)
ccl_member_type(T, N, MT) :- ccl_members_of(T, Ms), ( memberchk(member(MT, N, _), Ms) -> true ; ccl_anon_route(T, N, A, AT), A \== N, ccl_member_type(AT, N, MT) ).
%% the anonymous member of a C struct or union that holds a member N, directly or through another anonymous one
ccl_anon_route(T, N, A, AT) :- ccl_members_of(T, Ms), member(member(AT, A, _), Ms), atom(A), sub_atom(A, 0, _, _, '$anon'), ccl_anon_has(AT, N), !.
ccl_anon_has(T, N) :- ccl_members_of(T, Ms), ( memberchk(member(_, N, _), Ms) -> true ; member(member(AT, A, _), Ms), atom(A), sub_atom(A, 0, _, _, '$anon'), ccl_anon_has(AT, N) ), !.

%% ---- classes ----------------------------------------------------------------------
%% the literal zero, a null pointer constant ([conv.ptr]/1)
ccl_null_constant(int(0)). ccl_null_constant(uint(0)). ccl_null_constant(long(0)). ccl_null_constant(ulong(0)).
ccl_null_constant(cast(base([], [long, long]), long(0))). ccl_null_constant(cast(base([], [unsigned, long, long]), ulong(0))).   % `0ll', `0ull' (0.179)
ccl_null_constant(E) :- ccl_gnu_null(E).
%% C++'S NULL IS AN INTEGER (1.6.214; clang's GNUNullExpr, `__null', which the compiler's <stddef.h> gives as clang's does): a null pointer constant of the
%% type long, of a pointer's width, `f(NULL)' of `int f(int)', `double d = NULL;', `x + NULL', each with clang++'s word (ir_null_conv_warn/2, cpp_null_arith/4).
%% The tree is a cast of a long zero to `long int', which no program's text gives, the specifiers in their order; it was a void pointer's (1.6.68)
ccl_gnu_null(E) :- E == cast(base([], [long, int]), long(0)).
ccl_is_pointer(T) :- ccl_resolve_type(T, T1), ( T1 = ptr(_, _) ; T1 = arr(_, _) ; T1 = block(_, _) ), !.
ccl_is_float(T) :- ccl_resolve_type(T, base(_, S)), \+ memberchk('_Complex', S), ( memberchk(double, S) ; memberchk(float, S) ; memberchk('_Float16', S) ; memberchk('__float128', S) ), !.   % a complex type is no real floating type
%% C's COMPLEX TYPES (C11 6.2.5, Annex G; 0.100): `_Complex double' and `_Complex float', two components of the real type;
%% the usual arithmetic conversions make a complex of the common real type where either operand is complex
ccl_is_complex(T) :- ccl_resolve_type(T, base(_, S)), memberchk('_Complex', S), !.
%% -- and `_Complex int', GNU's integer complex (0.103): the real type is whatever specifiers stand beside `_Complex'
%% (`_Complex' alone is a complex double), and the usual arithmetic conversions over two complex integers are the
%% integers' own, so `3i + 2' is a `_Complex int' and `7u + 3i' a `_Complex unsigned', as clang has them
ccl_complex_real(T, R) :- ccl_resolve_type(T, base(_, S)), ccl_specs_without(S, '_Complex', S1), ( S1 == [] -> R = base([], [double]) ; R = base([], S1) ).
ccl_complex_of(R, base([], ['_Complex'|S1])) :- ccl_resolve_type(R, base(_, S)), ccl_specs_without(S, '_Complex', S1).
ccl_complex_usual(A, B, T) :- ccl_real_of(A, RA), ccl_real_of(B, RB), ccl_usual(RA, RB, R0), ( R0 == unknown -> R = base([], [double]) ; R = R0 ), ccl_complex_of(R, T).
ccl_complex_arms(A, B) :- ( ccl_is_complex(A) -> ( ccl_is_arith(B) -> true ; ccl_is_complex(B) ) ; ccl_is_arith(A), ccl_is_complex(B) ), !.
ccl_specs_without([], _, []).
ccl_specs_without([X|Xs], X, Ys) :- !, ccl_specs_without(Xs, X, Ys).
ccl_specs_without([Y|Xs], X, [Y|Ys]) :- ccl_specs_without(Xs, X, Ys).
ccl_real_of(T, R) :- ( ccl_is_complex(T) -> ccl_complex_real(T, R) ; R = T ).
ccl_is_integer(T) :- ccl_resolve_type(T, base(_, S)), \+ memberchk(double, S), \+ memberchk(float, S), \+ memberchk(void, S), \+ memberchk('_Complex', S),   % a complex integer is no integer (0.103)
    ( memberchk(int, S) ; memberchk(char, S) ; memberchk(short, S) ; memberchk(long, S) ; memberchk('__int128', S) ; memberchk(signed, S)
    ; memberchk(unsigned, S) ; memberchk('_Bool', S) ; memberchk(bool, S) ; memberchk(char8_t, S) ; memberchk(wchar_t, S) ; memberchk(char16_t, S) ; memberchk(char32_t, S) ; S = [enum(_, _)] ; S = [enum_class(_, _)] ; memberchk(bitint(_), S) ), !.   % C23's _BitInt(N) is an integer
ccl_is_arith(T) :- ( ccl_is_integer(T) ; ccl_is_float(T) ; ccl_is_decimal(T) ), !.
ccl_nullptr_type(T) :- nonvar(T), catch(ccl_resolve_type(T, base(_, [nullptr_t])), _, fail), !.   % `std::nullptr_t' (0.206)
%% AN ITEM THAT ONLY BRACE ELISION READS ([dcl.init.aggr]/15, C 6.7.9/20; 0.164): a SCALAR item for an array member of
%% scalars is never the array's value, so it is the array's first element and the items after it the rest, however many
%% items and members remain -- `struct S { int a[2]; int b; } s = {1, 2};', `struct W { int a[1]; } w = {7};' and
%% `std::array<int, 1> a = {5};', where the guard that MORE ITEMS THAN MEMBERS remain read the item as the array's value
%% (`[1 x i32] 7', which LLVM refused). The desugaring and the lowering's two roads ask it (cpp_agg_inits, ir_init_items,
%% ir_gelide); an item whose type is unknown keeps the old guard.
ccl_elided_item(E, ET) :- \+ ccl_string_item(E), ccl_scalar_value_type(ET), catch(ccl_type_of(E, T0), _, fail), T0 \== unknown, ccl_unref(T0, T), ( ccl_scalar_value_type(T) -> true ; ccl_decayed_item(T, ET) ), !.
%% ... AND A FUNCTION'S OR AN ARRAY'S NAME, WHICH IS A POINTER THERE (C17 6.3.2.1/3 and /4, [conv.array], [conv.func]; 1.6.214): `struct F s[] = {g, 1, g, 2};'
%% over a function g and `struct P r[2] = {b, 1, b, 2};' over a `char b[4]' were `initializing 'struct F' with an expression of incompatible type', and
%% `char *q[][2] = {b, b, b, b};' had 4 rows for 2, in every version up to 1.6.213. An array of the very elements is the member's value, a copy's
ccl_decayed_item(T, ET) :- catch(once(ccl_resolve_type(T, T1)), _, fail), ( T1 = fn(_, _, _) ; T1 = arr(_, X), \+ ( catch(once(ccl_resolve_type(X, X1)), _, fail), catch(once(ccl_resolve_type(ET, E1)), _, fail), ccl_strip_quals(X1, U), ccl_strip_quals(E1, U) ) ), catch(once(ccl_resolve_type(ET, ptr(_, _))), _, fail), !.
ccl_string_item(E) :- compound(E), E =.. [K, _], memberchk(K, [str, wstr, u16str, u32str, u8str]), !.   % a string literal is a char array's VALUE (`struct N { char name[16]; int v; } g = { "global", 1 };'), though the inference types it as a pointer
ccl_scalar_value_type(T) :- catch(ccl_resolve_type(T, T1), _, fail), ( T1 = ptr(_, _) ; ccl_is_arith(T1) ; T1 = base(_, [nullptr_t]) ), !.   % `nullptr' an item too (0.206)
ccl_lock_free_at(K, P) :- ccl_lock_free_width(K), ( ( ccl_null_constant(P) ; P == nullptr ) -> true ; catch(ccl_type_of(P, PT), _, fail), ccl_aligned_for(PT, K) ), !.
ccl_lock_free_width(K) :- ( memberchk(K, [1, 2, 4, 8]) -> true ; K == 16, once(( catch(pp_arch(arm64), _, fail) ; catch(pp_os(darwin), _, fail) )) ).   % 16 bytes too on aarch64 (its pair loads and stores) and on a Mac (0.225: the x86-64 CPU clang's Darwin targets has cmpxchg16b), as clang answers
%% the folded answer: in C++ a pointer that is no null constant folds nowhere here, and the desugaring answers over its
%% desugared form (cpp_builtin_call/3): the raw form of libc++ 21's `std::addressof(__get_aligner_instance<...>::__instance)'
%% is typed by addressof's own signature, `_Tp *', and the raw fold of atomic_ref's static `is_always_lock_free' answered 0
ccl_lock_free_answer(K, P, V) :-
    (   \+ ccl_lock_free_width(K) -> V = 0
    ;   ( ccl_null_constant(P) ; P == nullptr ) -> V = 1
    ;   \+ ccl_lang(cpp), catch(ccl_type_of(P, PT), _, fail), PT \== unknown -> ( ccl_aligned_for(PT, K) -> V = 1 ; V = 0 ) ).
%% the GCC type class of a type, as clang answers it (EvaluateBuiltinClassifyType): void 0, an integer 1 (a character type, and
%% an enum in C), an enum in C++ 3, a bool 4, a pointer, an array or a function 5 (both decay), a pointer to a data member 7,
%% a real floating type 8 (a decimal one too, as gcc has it), a complex type 9, a struct, a class or a pointer to a member
%% function 12, a union 13, a _BitInt 18, a vector 19
ccl_type_class(T0, K) :- once(ccl_resolve_type(T0, T)), ccl_type_class_(T, K), !.
ccl_type_class_(ptr(_, _), 5).
ccl_type_class_(arr(_, _), 5).
ccl_type_class_(fn(_, _, _), 5).
ccl_type_class_(block(_, _), -1).
ccl_type_class_(memptr(_, _, T), K) :- ( once(ccl_resolve_type(T, fn(_, _, _))) -> K = 12 ; K = 7 ).
ccl_type_class_(T, 9) :- ccl_is_complex(T).
ccl_type_class_(base(_, S), K) :-
    (   memberchk(void, S) -> K = 0
    ;   memberchk(nullptr_t, S) -> K = -1   % the null pointer's type, of no class (1.6.81): `__builtin_classify_type(nullptr)' was refused
    ;   ( memberchk(bool, S) ; memberchk('_Bool', S) ) -> K = 4
    ;   ( S = [enum(_, _)] ; S = [enum_class(_, _)] ) -> ( ccl_lang(cpp) -> K = 3 ; K = 1 )
    ;   memberchk(bitint(_), S) -> K = 18
    ;   S = [vec(_, _, _)] -> K = 19
    ;   S = [union(_, _)] -> K = 13
    ;   S = [struct(_, _)] -> K = 12
    ;   ccl_is_integer(base([], S)) -> K = 1
    ;   ( ccl_is_float(base([], S)) ; ccl_is_decimal(base([], S)) ) -> K = 8 ).
ccl_aligned_for(PT, K) :- ccl_resolve_type(PT, ptr(_, E)), once(( ccl_resolve_type(E, E1), ccl_size_align(E1, _, A) )), A >= K.
%% BRACE ELISION INTO A STRUCT OR A UNION MEMBER (C 6.7.9/20, [dcl.init.aggr]/16; 0.194): a member that is a struct or a
%% union, given an item that is no braced list and can be no value of its type -- a scalar, a string -- takes as many of
%% the items as its own members need, member by member (a union its first member alone), an aggregate member in turn, a
%% braced item or any other filling one member whole; a designator ends it, since it is the outer list's (6.7.9/17).
%% `struct sigaction sa = {0};' (glibc's begins with a union) reached LLVM as `sext i32 0 to { i64 }', and `struct P {
%% struct Q q; int c; } p = {1, 2, 3};' gave q the 1 as its value. The lowering's two roads ask it (ir_init_items,
%% ir_gelide); only an array member was elided before (0.91, 0.164)
ccl_record_elided(MT, V) :- V \= init(_), ccl_record_type(MT), \+ ccl_built_class(MT), ( ccl_string_item(V) -> true ; catch(ccl_type_of(V, T0), _, fail), T0 \== unknown, ccl_unref(T0, T), ( ccl_scalar_value_type(T) -> true ; catch(once(ccl_resolve_type(T, T1)), _, fail), ( T1 = fn(_, _, _) ; T1 = arr(_, _) ) ) ), !.
ccl_record_elided(MT, V) :- V \= init(_), ccl_lang(cpp), ccl_record_type(MT),   % ... AND IN C++ A CLASS'S VALUE THAT NO CONVERSION MAKES A VALUE OF THE PLAIN RECORD (1.6.156; [dcl.init.aggr]/16): `O o = { X(), 2 };' over
    catch(( ccl_type_of(V, T0), T0 \== unknown, ccl_unref(T0, T), cpp_class_of_type(T, XC), ( cpp_class_of_type(MT, C) -> XC \== C, \+ ccl_built_class(MT), \+ cpp_derives(XC, C) ; true ), \+ cpp_conv_op(implicit, V, XC, MT, _, _) ), _, fail), !.   % `struct O { I i; int b; }' gives `i.a' X's `operator int()', where it was `no viable conversion from 'X' to 'I''
ccl_record_elided(MT, V) :- V \= init(_), ccl_lang(cpp), ccl_record_type(MT), \+ ccl_built_class(MT), ccl_read_class(V, XC, XR), ccl_resolve_type(MT, base(_, [R])), ccl_tag_name(R, C), XC \== C, \+ ccl_read_converts(V, XR, XC, C, MT), !.   % ... at the read, where no class is registered yet, by the class's own words: `W w[] = {1, 2, Q{6}, 7};' (1.6.196); never a class of constructors, whose own the item is (1.6.214): `S s[2] = {Circle{1}, Rect{2, 3}};' over `S(Circle)' and `S(Rect)'
ccl_record_elided(MT, V) :- V \= init(_), \+ ccl_lang(cpp), ccl_record_type(MT), catch(( ccl_type_of(V, T0), T0 \== unknown, ccl_unref(T0, T), ( ccl_record_tag(T, A), ccl_record_tag(MT, B) -> true ; ccl_record_type(T), ccl_type_canon(T, A), ccl_type_canon(MT, B) ) ), _, fail), A \== B, !.   % ... AND A RECORD'S VALUE THAT IS NONE OF THE MEMBER'S IS ITS FIRST MEMBER'S (1.6.196; C17 6.7.9/13, /20): `struct W ws[2] = {a, r, {{l, l, 6}, l}};' over `struct W { struct V v; enum Dir e; }' and a V `a'
ccl_record_tag(T, A) :- ccl_resolve_type(T, base(_, [S])), ( S = struct(A, _) ; S = union(A, _) ), atom(A), A \== anon.
%% the class of an item as the reader has it, `Q{6}', `E(3)', a name or a call of the type, and its term
ccl_read_class(V, C, R) :- ( ( V = braced_temp(call(id(N), _)) ; V = call(id(N), _) ), atom(N), catch(ccl_resolve_type(base([], [typedef(N)]), T), _, fail), T = base(_, [R]), ccl_tag_name(R, C) -> true ; catch(( ccl_type_of(V, T0), ccl_unref(T0, T1), ccl_resolve_type(T1, T) ), _, fail), T = base(_, [R]), ccl_tag_name(R, C) ).
ccl_tag_name(R, C) :- ( R = struct(C, _) ; R = union(C, _) ; R = class(_, C, _, _) ), atom(C), !.
%% ... it converts, and the item is the element: by the registered class, else, at the read, where it has a base or a conversion function
ccl_read_converts(V, _, XC, C, MT) :- catch(cpp_class_l(XC, _), _, fail), !, ( cpp_derives(XC, C) ; catch(cpp_conv_op(implicit, V, XC, MT, _, _), _, fail) ), !.
ccl_read_converts(_, class(_, _, Bs, Ms), _, _, _) :- ( Bs \== [] -> true ; member(M, Ms), nonvar(M), M = method(_, _, _, operator(conv(_)), _, _, _) ), !.
ccl_built_class(T) :- ccl_lang(cpp), catch(( cpp_class_of_type(T, C), \+ cpp_aggregate_class(C) ), _, fail), !.   % a class of constructors takes one item, `struct O { M m; int n; } os[2] = {1, 2, 3, 4};' over `M(int)' (1.6.196)
ccl_record_type(T) :- catch(ccl_resolve_type(T, T1), _, fail), T1 = base(_, [R]), ( R = struct(_, _) ; R = union(_, _) ; R = class(_, _, [], Ms), ccl_class_aggregate(Ms) ), !.
%% ... the reader's own term of a C++ class with a member function or a destructor that is an aggregate still ([dcl.init.aggr]/1): `P d[] = {1, 2, 3, 4};' has two elements (1.6.196)
ccl_class_aggregate(Ms) :- is_list(Ms), \+ ( member(M, Ms), nonvar(M), ( M = ctor(_, _, _, _, _) ; M = template(_, _, ctor(_, _, _, _, _)) ; M = access(A), A \== (public) ; ( M = method(_, Q, _, _, _, _, _) ; M = dtor(_, Q, _) ), is_list(Q), memberchk(virtual, Q) ) ).
%% ... and AN ARRAY'S ELEMENT that is a record or an array, given an item that is no braced list (a scalar; a string only for a
%% record, since it is a char array's own value): `int a[2][2] = {1, 2, 3, 4};', `struct P ps[2] = {1, 2, 3, 4, 5, 6};'
ccl_elem_elided(El, V) :- V \= init(_), ( ccl_record_elided(El, V) -> true ; catch(ccl_resolve_type(El, arr(_, E1)), _, fail), \+ ccl_literal_of(E1, V) ), !.
%% a string literal is the value of an array of characters alone: of an array of records, of pointers or of arrays it is the first element's
%% (1.6.196; C17 6.7.9/14, /20): `struct N n = {"ab", 1, "cd", 2, "xy", 9};' over `struct C c[2]' and `char m[2][2][3] = {"ab", "cd", "ef"};' were refused
ccl_literal_of(E, V) :- ccl_string_item(V), catch(ccl_resolve_type(E, R), _, fail), ccl_is_integer(R).
ccl_elide_record(MT, Is0, Sub, Rest) :- ccl_resolve_type(MT, MT1), ccl_members_of(MT1, Ms00), ccl_base_parts(MT1, Ms00, Ms0), ccl_initialized_members(Ms0, Ms1),
    ( MT1 = base(_, [union(_, _)]), Ms1 = [M1|_] -> Ms = [M1] ; Ms = Ms1 ), ccl_elide_members(Ms, Is0, Sub, Rest).
%% ... a C++17 aggregate's direct bases before its members (1.6.218; [dcl.init.aggr]/2, /15): `S s[] = {1, 2, 3, 4};' over `struct S : B { int b; }' had four elements where clang++ has two, and `sizeof s' was wrong with no word
ccl_base_parts(MT1, Ms, Ns) :- ( ccl_lang(cpp), catch(ccl_record_tag(MT1, N), _, fail), atom(N), ccl_cls_bs_of(N, Bs), is_list(Bs), \+ ( member(B, Bs), \+ B = base(_, _) ), \+ ( member(member(_, BN, _), Ms), atom(BN), sub_atom(BN, 0, _, _, '$base') )
    -> findall(member(T, '$base', none), ( member(base(_, Q), Bs), T = base([], [typedef(Q)]), \+ ( catch(( ccl_resolve_type(T, R), ccl_members_of(R, BMs) ), _, fail), ccl_base_parts(R, BMs, []) ) ), Ps), append(Ps, Ms, Ns) ; Ns = Ms ).   % (the desugared record has its base's own member; an empty base takes no item)
%% ... THE BASES OF THE CLASS THAT THE NAME IS THERE (1.6.280): of two classes of one name, `c0::V' with none and `c3::V : B', the last one declared gave the bases of both, so that
%% `V s[] = {1, 2, 3, 4};' of the first was `excess elements in struct initializer', a valid program. By the class's path: the reader looks from the class and the namespace that it
%% reads outwards, the desugaring asks the class's own
ccl_cls_bs_of(N, Bs) :- ( nb_current('$ccl_reading', [_|_]) -> ccl_cls_bs_near([], N, K) ; catch(dr_class_spelled(N, S), _, fail), atom(S), atom_concat('::', S, K) ), ccl_nm_get('$ccl_cls_bsq', K, Bs0), !, Bs = Bs0.
ccl_cls_bs_of(N, Bs) :- ccl_nm_get('$ccl_cls_bs', N, Bs).
ccl_cls_bs_near(P1, N, K) :- is_list(P1), \+ ( member(X, P1), \+ atom(X) ), ccl_cls_key_enc(E), ( E \== none -> atomic_list_concat(Ls, '::', E), Ls = [_|P0] ; ccl_ns_path_now(P0) ), findall(P, append(P, _, P0), Ps0), reverse(Ps0, Ps), member(P, Ps), append([''|P], P1, P2), append(P2, [N], L), atomic_list_concat(L, '::', K), ccl_nm_get('$ccl_cls_bsq', K, _), !.
%% AN ITEM'S PLACE PASSES THE UNNAMED BIT-FIELDS (1.6.196; C17 6.7.9/9, [dcl.init.aggr]/8: the unnamed members take no part in an
%% initialization): the first member at I0 or past it that a list's item can initialize. A local's list gave one to `int : 4' --
%% `struct { int a; int : 4; int b; } z = { k, k + 1 };' had b zero --, and `int : 0' was `no member named 'anon''
ccl_init_at([], I, I).
ccl_init_at([M|Ms], I0, I) :- ( I0 > 0 -> I1 is I0 - 1, ccl_init_at(Ms, I1, I2), I is I2 + 1 ; M = member(_, anon, W), W \== none -> ccl_init_at(Ms, 0, I1), I is I1 + 1 ; I = 0 ).
%% ... and the members past the first K that an item can initialize
ccl_init_left(Ms, K, N) :- ccl_drop(K, Ms, Ms1), ccl_initialized_members(Ms1, Ms2), length(Ms2, N).
ccl_drop(K, [_|Ms], R) :- K > 0, !, K1 is K - 1, ccl_drop(K1, Ms, R).
ccl_drop(_, Ms, Ms).
ccl_initialized_members([], []).
ccl_initialized_members([M|Ms], Out) :- ( M = member(_, anon, W), W \== none -> Out = Out1 ; Out = [M|Out1] ), ccl_initialized_members(Ms, Out1).   % an unnamed bitfield no initializer names (6.7.9/9)
ccl_elide_members(_, [], [], []) :- !.
ccl_elide_members([], Is, [], Is) :- !.
ccl_elide_members(_, [item(Ds, V)|Is], [], [item(Ds, V)|Is]) :- Ds \== [], !.
ccl_elide_members([member(T, _, _)|Ms], [item([], V)|Is], [item([], W)|Sub], Rest) :- ccl_elide_one(T, V, Is, W, Is1), ccl_elide_members(Ms, Is1, Sub, Rest).
ccl_elide_one(T, V, Is, init(S), Is1) :- ccl_record_elided(T, V), !, ccl_elide_record(T, [item([], V)|Is], S, Is1).
ccl_elide_one(T, V, Is, init(S), Is1) :- V \= init(_), catch(ccl_resolve_type(T, arr(B, E)), _, fail), \+ ccl_literal_of(E, V), catch(ccl_const_eval(B, K), _, fail), K >= 1, !,
    ccl_elide_elems(K, E, [item([], V)|Is], S, Is1).   % an array member of the record: its elements, each in turn
ccl_elide_one(_, V, Is, V, Is).
ccl_elide_elems(0, _, Is, [], Is) :- !.
ccl_elide_elems(_, _, [], [], []) :- !.
ccl_elide_elems(_, _, [item(Ds, V)|Is], [], [item(Ds, V)|Is]) :- Ds \== [], !.
ccl_elide_elems(K, E, [item([], V)|Is], [item([], W)|Sub], Rest) :- ccl_elide_one(E, V, Is, W, Is1), K1 is K - 1, ccl_elide_elems(K1, E, Is1, Sub, Rest).
%% AN ARRAY'S ELEMENTS THAT ARE RECORDS OR ARRAYS, GIVEN ITEMS THAT ARE NO BRACED LIST (0.194; C17 6.7.9/20), braced: each
%% element takes the items that it needs (ccl_elide_one/5) -- `int g[2][2] = {1, 2, 3, 4};', `css_prop t[2] = {"color",
%% 0, "margin", 1};'. ONE WALK (0.310) for a global's constant (ir_gconst_agg/5), the bound of an array of no bound
%% (ccl_sized_by_init/3) and the safe part's walk of a braced list (ck_init_slots/5): the bound counted the items as
%% written, so `T[] = {"color", 0, "margin", 1}' had 4 elements where clang has 2, and the safe part read the items
%% against the elements, so the list was refused, `no owner behind: 'T[]''. It was the lowering's ir_garr_elide/3
ccl_arr_elide([], _, []).
ccl_arr_elide([item([], V)|Is], E, [item([], W)|Out]) :- ccl_elem_elided(E, V), ccl_elide_one(E, V, Is, W, Rest), Rest \== [item([], V)|Is], !, ccl_arr_elide(Rest, E, Out).   % (a record of no member takes no item, 1.6.219: `struct B { }; B a[2] = {1, 2};' read for ever)
ccl_arr_elide([It|Is], E, [It|Out]) :- ccl_arr_elide(Is, E, Out).
%% C23'S DECIMAL FLOATING TYPES (6.2.5/11; 0.129): `_Decimal32', `_Decimal64' and `_Decimal128', real floating types of their own,
%% kept apart from the standard ones (ccl_is_float/1 is false for them): their arithmetic is libgcc's BID routines (the lowering)
ccl_is_decimal(T) :- ccl_resolve_type(T, base(_, S)), ccl_decimal_spec(S, _), !.
ccl_decimal_kind(T, K) :- ccl_resolve_type(T, base(_, S)), ccl_decimal_spec(S, K), !.
ccl_decimal_spec(S, K) :- ( memberchk('_Decimal32', S) -> K = 32 ; memberchk('_Decimal64', S) -> K = 64 ; memberchk('_Decimal128', S) -> K = 128 ).
ccl_decimal_type(32, base([], ['_Decimal32'])).  ccl_decimal_type(64, base([], ['_Decimal64'])).  ccl_decimal_type(128, base([], ['_Decimal128'])).

%% integer rank and signedness, for the usual arithmetic conversions
ccl_int_rank(T, Rank, Unsigned) :- ccl_resolve_type(T, base(_, [E])), compound(E), ccl_enum_spec(E), !, ccl_enum_under(E, U), ccl_int_rank(U, Rank, Unsigned).   % AN ENUM RANKS AS ITS UNDERLYING TYPE (0.127): an int unless one is written
ccl_int_rank(T, Rank, Unsigned) :-
    ccl_resolve_type(T, base(_, S)),
    ( memberchk(unsigned, S) -> Unsigned = true ; memberchk(char16_t, S) -> Unsigned = true ; memberchk(char32_t, S) -> Unsigned = true ; memberchk(char8_t, S) -> Unsigned = true ; ccl_plain_char_unsigned(S) -> Unsigned = true ; Unsigned = false ),   % C++'s char16_t, char32_t and char8_t are UNSIGNED; wchar_t is signed on this ABI
    (   memberchk(bitint(E), S) -> ccl_bitint_width(E, W), ccl_bitint_rank(W, Rank)           % C23: below the standard type of its width, above every narrower one (6.3.1.1)
    ; memberchk('__int128', S) -> Rank = 6                                                                      % GNU's __int128 (0.117): above long long
    ; ccl_count(long, S, 2) -> Rank = 5 ; memberchk(long, S) -> Rank = 4 ; memberchk(short, S) -> Rank = 2 ; memberchk(char16_t, S) -> Rank = 2
    ; memberchk(char, S) -> Rank = 1 ; memberchk(char8_t, S) -> Rank = 1 ; memberchk('_Bool', S) -> Rank = 0 ; memberchk(bool, S) -> Rank = 0 ; Rank = 3 ).
ccl_bitint_width(E, W) :- ( ccl_const_eval(E, W0) -> W = W0 ; W = 32 ).
ccl_bitint_rank(W, R) :- ( W =< 8 -> R0 = 0 ; W =< 16 -> R0 = 1 ; W =< 32 -> R0 = 2 ; W =< 64 -> R0 = 3 ; W =< 128 -> R0 = 5 ; R0 = 6 ), R is R0 + 0.1 + W / 100000000.   % (two of one standard width by their own, 1.6.254)
ccl_is_bitint(T) :- ccl_resolve_type(T, base(_, S)), memberchk(bitint(_), S), !.
ccl_count(_, [], 0).
ccl_count(X, [Y|T], N) :- ccl_count(X, T, N0), ( X == Y -> N is N0 + 1 ; N = N0 ).
ccl_promote(T, P) :- ( ccl_resolve_type(T, base(_, S)), memberchk(char32_t, S) -> P = base([], [unsigned, int])   % C++'s char32_t and wchar_t PROMOTE TO THEIR UNDERLYING TYPES ([conv.prom]/8; 0.112): `false ? c32 : u' is an unsigned int, which libc++'s common_reference of `const char32_t &' and `const unsigned &' asks (ranges::less over the grapheme table)
                     ; ccl_resolve_type(T, base(_, S)), memberchk(wchar_t, S) -> P = base([], [int])
                     ; ccl_resolve_type(T, base(_, [E])), compound(E), ccl_enum_spec(E) -> ccl_enum_memo(promoted, E, P1, ( ccl_enum_spec_members(E, Ms), ( ccl_enum_cpp_promoted(Ms, P0) -> P1 = P0 ; ccl_enum_underlying(Ms, U), ccl_promote(U, P1) ) )), P = P1   % C++'s of an unsigned long whose bits fill it not a long (1.6.111); AN ENUM PROMOTES TO ITS UNDERLYING TYPE, promoted ([conv.prom]/3-4, C23 6.3.1.1; 0.127): it stayed itself, so `c + 1' of a Color was a Color
                     ; \+ ccl_is_bitint(T), ccl_int_rank(T, R, _), R < 3 -> P = base([], [int]) ; P = T ).   % a _BitInt is never promoted (C23 6.3.1.1/2)
%% C++: AN ENUM OF NO FIXED TYPE PROMOTES BY ITS VALUES' BITS (1.6.111; [conv.prom]/3, clang's ActOnEnumBody): with no negative
%% value and a bit to spare in its unsigned long, the long -- `enum X { X0, X1 = 0x100000000 }', and `x > -1' is true, as clang
%% has it, where it promoted to the unsigned long and was false
ccl_enum_cpp_promoted(Ms, base([], [long])) :- ccl_lang(cpp), is_list(Ms), \+ memberchk(enum_base(_), Ms), \+ ccl_enum_negative(Ms), ccl_enum_wide(Ms),
    ccl_enum_best(Ms, base(_, [unsigned, long])), forall(( member(enumerator(N, _), Ms), catch(ccl_enum_value(N, X), _, fail) ), integer(X)), !.
%% WHAT AN ENUM'S VALUES SAY OF ITS TYPE IS TOLD ONCE (1.6.196): its underlying type, its promoted one, its sign and whether a long holds
%% it are each a walk of every enumerator, asked at every operation over a value of the enum -- `case N0:' to `case N999:' over an
%% enum of 1,000 walked it 2,000 times, 4 s, and a switch of 2,000 16 s. Kept by the specifier, which names the tag; a table that is
%% written empties it (ccl_tables_changed/0, ccl_en_add/1)
ccl_enum_memo(K, E, V, Goal) :- ccl_cached('$ccl_ecache', q(K, E), V, Goal).
ccl_enum_spec(enum(_, _)).
ccl_enum_spec(enum_class(_, _)).
ccl_enum_under(E, U) :- ccl_enum_memo(under, E, U, ( ccl_enum_spec_members(E, Ms), ccl_enum_underlying(Ms, U) )).
%% ... the specifiers of the long that holds it, where an int holds not each value
ccl_enum_long(E, S) :- ccl_enum_memo(long, E, S0, ( ccl_enum_spec_members(E, Ms), ccl_enum_best(Ms, base(_, S1)), memberchk(long, S1) -> S0 = S1 ; S0 = no )), S0 \== no, S = S0.
ccl_enum_spec_members(enum(Tag, Ms0), Ms) :- ccl_enum_tag_members(Tag, Ms0, Ms).
ccl_enum_spec_members(enum_class(Tag, Ms0), Ms) :- ccl_enum_tag_members(Tag, Ms0, Ms).
ccl_enum_underlying(Ms, U) :- ( is_list(Ms), memberchk(enum_base(B), Ms) -> ccl_enum_base_plain(B, U0), U = U0 ; \+ ccl_lang(cpp), ccl_enum_best(Ms, U0) -> U = U0 ; ccl_enum_wide(Ms), ccl_enum_best(Ms, U0) -> U = U0 ; U = base([], [int]) ).   % C++'s with a value that an int holds not too (1.6.109)
%% AN ENUM'S MEMBERS BY ITS TAG (1.6.106): C's `enum U x' names the enum by its tag alone, `enum(U, none)', and the members
%% that its type and its sign ask are the tag's
ccl_enum_tag_members(Tag, Ms0, Ms) :- ( Ms0 == none, atom(Tag), catch(ccl_tag(Tag, Ms1), _, fail), is_list(Ms1) -> Ms = Ms1 ; Ms = Ms0 ).
%% AN ENUM WITH NO WRITTEN TYPE AND NO NEGATIVE VALUE IS AN UNSIGNED INT (1.6.106), as clang's integer type of it: a bit-field of
%% it is read with no sign, a conversion to a wider type takes no sign, and in C it promotes to an unsigned int, so that `e > -1'
%% is false (C++ promotes it to an int, [conv.prom]/3)
ccl_enum_unsigned(Ms) :- is_list(Ms), member(enumerator(_, _), Ms), \+ ccl_enum_negative(Ms), !.
%% ... AND ONE THAT AN INT OR AN UNSIGNED INT HOLDS NOT IS THE LONG THAT HOLDS IT (1.6.109; clang's ActOnEnumBody): with a negative
%% value an int where each value fits one, else a long, else a long long; with none an unsigned int, else an unsigned long. `enum F
%% { F0 = -1, F1 = 0x100000000 }' was four bytes, its F1 stored as 0, where clang's is a long of eight
ccl_enum_best(Ms, U) :- is_list(Ms), member(enumerator(_, _), Ms), !, ccl_enum_vals(Ms, Xs),
    (   member(X0, Xs), number(X0), X0 < 0 -> ( forall(member(X, Xs), ( integer(X), X >= -2147483648, X =< 2147483647 )) -> U = base([], [int]) ; forall(member(X, Xs), ccl_enum_fits(X, '-9223372036854775808', '9223372036854775807')) -> U = base([], [long]) ; U = base([], [long, long]) )
    ;   forall(member(X, Xs), ( integer(X), X =< 4294967295 )) -> U = base([], [unsigned, int])
    ;   U = base([], [unsigned, long]) ).
%% the values: in C the list's own, which the read keeps as literals -- the table holds one value a name, and two blocks' enumerations
%% may each have an A (1.6.193) --, else the table's
ccl_enum_vals(Ms, Xs) :- ccl_enum_vals_own(Ms, 0, Xs0), !, Xs = Xs0.   % (C++'s too where each is a literal, 1.6.300: two classes' enumerations may each have a q)
ccl_enum_vals(Ms, Xs) :- findall(X, ( member(enumerator(N, _), Ms), catch(ccl_enum_value(N, X), _, fail) ), Xs).
ccl_enum_vals_own([], _, []).
ccl_enum_vals_own([enumerator(_, E)|Es], Next, [V|Vs]) :- !, ( E == none -> V = Next ; E = int(V), integer(V) ; E = neg(int(J)), integer(J), V is -J ), ccl_w_add(V, 1, Next1), ccl_enum_vals_own(Es, Next1, Vs).
ccl_enum_vals_own([_|Es], Next, Vs) :- ccl_enum_vals_own(Es, Next, Vs).
ccl_enum_wide(Ms) :- ccl_enum_vals(Ms, Xs), member(X, Xs), ccl_wide_enum_value(X), !.
ccl_enum_fits(X, _, _) :- integer(X), !.
ccl_enum_fits(big(A), Lo, Hi) :- ccl_big_fits(A, Lo, Hi).
ccl_enum_negative(Ms) :- ccl_enum_vals(Ms, Xs), member(X, Xs), number(X), X < 0, !.
%% the base without GCC's marks (0.205): a promoted enum is no aligned type
ccl_enum_base_plain(base(Q, S), base(Q1, S)) :- !, findall(X, ( member(X, Q), X \= aligned(_), X \== packed_enum ), Q1).
ccl_enum_base_plain(B, B).
ccl_float_rank(T, R) :- ccl_resolve_type(T, base(_, S)), ( memberchk('__float128', S) -> R = 4 ; memberchk(double, S) -> ( memberchk(long, S) -> R = 3 ; R = 2 ) ; memberchk(float, S) -> R = 1 ; R = 0 ).
ccl_usual(A, B, T) :- ccl_usual_(A, B, T0), ( T0 = base(_, S) -> T = base([], S) ; T = T0 ).   % THE RESULT IS AN UNQUALIFIED VALUE (0.112): an operand's const stayed on it, and `false ? declval<const char32_t &>() : declval<const unsigned &>()' typed `const const char32_t'
ccl_usual_(A, B, T) :-
    (   ( ccl_is_decimal(A) ; ccl_is_decimal(B) ) -> ccl_decimal_usual(A, B, T)   % a DECIMAL operand decides (C23 6.3.1.8/1): the wider decimal type, an integer converted to it (0.129)
    ;   ccl_is_float(A), ccl_is_float(B) -> ( ccl_float_rank(A, FA), ccl_float_rank(B, FB), FA >= FB -> T = A ; T = B )   % the wider of the two (6.3.1.8): long double, double, float, _Float16 (0.108: a double took a long double's place)
    ;   ccl_is_float(A) -> T = A
    ;   ccl_is_float(B) -> T = B
    ;   ccl_is_integer(A), ccl_is_integer(B) ->
            ccl_promote(A, PA), ccl_promote(B, PB), ccl_int_rank(PA, RA, UA), ccl_int_rank(PB, RB, UB),
            ( RA > RB -> ccl_usual_wide(PA, UA, PB, UB, T) ; RB > RA -> ccl_usual_wide(PB, UB, PA, UA, T) ; UA == true -> T = PA ; UB == true -> T = PB ; T = PA )
    ;   T = unknown ).
%% ... the operand of the greater rank decides, but a signed one that holds not every value of the other's unsigned type gives its own unsigned one (1.6.254; C17 6.3.1.8/1,
%% [expr.arith.conv]/1.4.5): a `long long' beside an `unsigned long', each of 64 bits, is an unsigned long long. It was a long long, and `ll < ul', `ll % ul' and `(ll | ul) >> 1' of a
%% negative ll another value, with no word
ccl_usual_wide(PA, UA, PB, UB, T) :- ( UA \== true, UB == true, ccl_int_width(PA, WA), ccl_int_width(PB, WB), WA =< WB, ccl_resolve_type(PA, base(_, S)) -> T = base([], [unsigned|S]) ; T = PA ).
ccl_int_width(T, W) :- ccl_resolve_type(T, base(_, S)), ( memberchk(bitint(E), S) -> ccl_bitint_width(E, W) ; ccl_size_of(T, N), W is N * 8 ).
%% `__builtin_add_overflow(a, b, &r)' and kin, the lowering's exact arithmetic with a bool for `did not fit'
ccl_decimal_usual(A, B, T) :- ( ccl_decimal_kind(A, KA) -> true ; KA = 0 ), ( ccl_decimal_kind(B, KB) -> true ; KB = 0 ), K is max(KA, KB), ccl_decimal_type(K, T).
ccl_overflow_builtin('__builtin_add_overflow', add).  ccl_overflow_builtin('__builtin_sub_overflow', sub).  ccl_overflow_builtin('__builtin_mul_overflow', mul).
%% ... AND THEIR TYPED FORMS (1.6.81; clang's Builtins.td): `__builtin_sadd_overflow(a, b, &r)' and the rest -- s or u, then add,
%% sub or mul, then nothing, l or ll -- the generic one over its operands converted to the int, long or long long that the name
%% gives, signed or unsigned (the lowering's ir_call/4 reads this table); they were undeclared
ccl_typed_overflow(B, G, T) :- atom(B), atom_concat('__builtin_', R0, B), sub_atom(R0, Bf, 9, 0, '_overflow'), Bf >= 4, sub_atom(R0, 0, Bf, _, R1),
    sub_atom(R1, 0, 1, _, S), memberchk(S, [s, u]), sub_atom(R1, 1, 3, _, Op), memberchk(Op, [add, sub, mul]), sub_atom(R1, 4, _, 0, Sz),
    memberchk(Sz-Ws, [''-[int], l-[long], ll-[long, long]]), atomic_list_concat(['__builtin_', Op, '_overflow'], G),
    ( S == u -> T = base([], [unsigned|Ws]) ; T = base([], Ws) ), !.
%% the bit builtins and the LLVM intrinsic each one is (the lowering's ir_bit_builtin/2 reads this table): every one answers an int
ccl_bit_builtin('__builtin_clzg', ctlz).  ccl_bit_builtin('__builtin_clz', ctlz).  ccl_bit_builtin('__builtin_clzl', ctlz).  ccl_bit_builtin('__builtin_clzll', ctlz).  ccl_bit_builtin('__builtin_clzs', ctlz).
ccl_bit_builtin('__builtin_ctzg', cttz).  ccl_bit_builtin('__builtin_ctz', cttz).  ccl_bit_builtin('__builtin_ctzl', cttz).  ccl_bit_builtin('__builtin_ctzll', cttz).  ccl_bit_builtin('__builtin_ctzs', cttz).   % (the shorts' two, 1.6.286)
ccl_bit_builtin('__builtin_popcountg', ctpop).  ccl_bit_builtin('__builtin_popcount', ctpop).  ccl_bit_builtin('__builtin_popcountl', ctpop).  ccl_bit_builtin('__builtin_popcountll', ctpop).
%% ... THE PARAMETER'S TYPE of each one but the `g' forms (1.6.89): clang brings the operand to it first, so `__builtin_popcount(x)' over a
%% `long long' counts its low 32 bits and `__builtin_clz(c)' over an `unsigned char' counts from bit 31 -- they counted over the operand's
%% own width, 40 and 7; a `g' form counts over its operand's own type, an unsigned integer (ccl_bit_unsigned/1)
ccl_bit_param(B, base([], [unsigned|Ws])) :- atom(B), member(P, ['__builtin_clz', '__builtin_ctz', '__builtin_popcount']), atom_concat(P, Sz, B), memberchk(Sz-Ws, [''-[int], l-[long], ll-[long, long], s-[short]]), !.
ccl_bit_dir(ctlz, clz).  ccl_bit_dir(cttz, ctz).  ccl_bit_dir(ctpop, pop).
%% ... a `g' form's operand, a scalar unsigned integer as clang takes it (1.6.89): `bool', an enumeration with an unsigned written type or with no
%% negative enumerator, a `_BitInt' marked unsigned; not a plain `char' where it is signed, nor a scoped enumeration
ccl_bit_unsigned(T) :- ccl_is_integer(T), ccl_resolve_type(T, R), R = base(_, S), \+ ( member(E, S), compound(E), ( functor(E, enum_class, _) ; E = enum(Tag0, _), ccl_scoped_enum(Tag0) ) ), !,
    (   S = [enum(Tag, Ms0)], \+ ( is_list(Ms0), memberchk(enum_base(_), Ms0) ) -> ( is_list(Ms0) -> Ms = Ms0 ; ccl_tag(Tag, Ms1), is_list(Ms1) -> Ms = Ms1 ; Ms = [] ),
        \+ ( catch(ccl_enum_values(Ms, 0, [], Vs), _, fail), member(V, Vs), V < 0 )
    ;   \+ ir_signed_(R) ).
%% ... and its second operand, the value of a zero, an int once promoted
ccl_bit_int_arg(T) :- ccl_is_integer(T), \+ ccl_is_bitint(T), ccl_promote(T, P), ccl_resolve_type(P, base(_, S)), memberchk(S, [[int], [signed, int], [signed], [int, signed]]), !.
%% ... AND GCC'S `ffs', `parity' AND `clrsb' (1.6.81), each an int over its own parameter's type (the lowering's ir_call/4 reads this table)
ccl_bit_builtin2('__builtin_ffs', ffs, base([], [int])).  ccl_bit_builtin2('__builtin_ffsl', ffs, base([], [long])).  ccl_bit_builtin2('__builtin_ffsll', ffs, base([], [long, long])).
ccl_bit_builtin2('__builtin_parity', parity, base([], [unsigned, int])).  ccl_bit_builtin2('__builtin_parityl', parity, base([], [unsigned, long])).  ccl_bit_builtin2('__builtin_parityll', parity, base([], [unsigned, long, long])).
ccl_bit_builtin2('__builtin_clrsb', clrsb, base([], [int])).  ccl_bit_builtin2('__builtin_clrsbl', clrsb, base([], [long])).  ccl_bit_builtin2('__builtin_clrsbll', clrsb, base([], [long, long])).
%% THE BYTE SWAPS (0.206), GCC's and clang's `__builtin_bswap16' to `__builtin_bswap128', which C++23's std::byteswap is written on:
%% each answers the unsigned integer of its width (the lowering's ir_call/4 reads this table: LLVM's `llvm.bswap'); they were undeclared
ccl_bswap_builtin('__builtin_bswap16', 16, base([], [unsigned, short])).  ccl_bswap_builtin('__builtin_bswap32', 32, base([], [unsigned, int])).
ccl_bswap_builtin('__builtin_bswap64', 64, base([], [unsigned, long])).   ccl_bswap_builtin('__builtin_bswap128', 128, base([], [unsigned, '__int128'])).
%% ... AND THE BIT REVERSALS AND THE ROTATIONS (1.6.81; clang's Builtins.td): `__builtin_bitreverse8' to `64', LLVM's
%% `llvm.bitreverse', and `__builtin_rotateleft8' to `64' and `__builtin_rotateright8' to `64', LLVM's `llvm.fshl' and
%% `llvm.fshr' of the value with itself, each over and answering the unsigned integer of its width, as the byte swaps (the
%% lowering's ir_call/4 reads this table); they were undeclared
ccl_bits_builtin(B, I, W, T) :- atom(B), ccl_bits_prefix(P, I), atom_concat(P, Ws, B), ccl_bits_width(Ws, W, T), !.
ccl_bits_prefix('__builtin_bitreverse', bitreverse).  ccl_bits_prefix('__builtin_rotateleft', fshl).  ccl_bits_prefix('__builtin_rotateright', fshr).
ccl_bits_width('8', 8, base([], [unsigned, char])).  ccl_bits_width('16', 16, base([], [unsigned, short])).
ccl_bits_width('32', 32, base([], [unsigned, int])).  ccl_bits_width('64', 64, base([], [unsigned, long])).
%% THE INTEGER ABSOLUTE VALUES (1.6.21), clang's `__builtin_abs', `__builtin_labs' and `__builtin_llabs': each answers its
%% parameter's type (the lowering's ir_call/4 reads this table: LLVM's `llvm.abs'). C refused them as undeclared, and C++
%% called the C library's abs, labs and llabs by name, a name that libc++ 23's `template <class = int> int abs(int)'
%% resolved to its own overloads: std::abs(-4) beside <chrono> instantiated chrono's abs over an int (`template_argument_free')
ccl_abs_builtin('__builtin_abs', base([], [int])).  ccl_abs_builtin('__builtin_labs', base([], [long])).  ccl_abs_builtin('__builtin_llabs', base([], [long, long])).
%% THE SATURATING SUM AND DIFFERENCE (0.227), clang's `__builtin_elementwise_add_sat' and `__builtin_elementwise_sub_sat' over two
%% integers, which libc++ 22 writes std::add_sat and std::sub_sat on (from `_LIBCPP_CLANG_VER >= 2101'): each answers its first
%% operand's type, the exact value clamped to that type's range (the lowering's ir_call/4 reads this table: `llvm.sadd.sat' and kin)
ccl_sat_builtin('__builtin_elementwise_add_sat', add).  ccl_sat_builtin('__builtin_elementwise_sub_sat', sub).
%% ... AND THE OTHER ELEMENTWISE BUILTINS (1.6.81; clang's LanguageExtensions, `Vector Builtins'): `__builtin_elementwise_F(x, ...)'
%% over a scalar or a vector, each operand brought to the first one's type and the result of that type, with no promotion -- LLVM's
%% intrinsic of the table's name, over a floating type, an integer or either (the lowering's ir_call/4 reads this table: abs is
%% `llvm.fabs' over a float, max and min `llvm.maxnum' and `llvm.minnum', or the signed or unsigned ones); they were undeclared
ccl_elementwise(B, I, N, K) :- atom(B), atom_concat('__builtin_elementwise_', F, B), ccl_elementwise_(F, I, N, K), !.
ccl_elementwise_(abs, abs, 1, any).  ccl_elementwise_(max, max, 2, any).  ccl_elementwise_(min, min, 2, any).
ccl_elementwise_(maximum, maximum, 2, fp).  ccl_elementwise_(minimum, minimum, 2, fp).
ccl_elementwise_(popcount, ctpop, 1, int).  ccl_elementwise_(bitreverse, bitreverse, 1, int).
ccl_elementwise_(F, F, 1, fp) :- memberchk(F, [sqrt, ceil, floor, round, roundeven, rint, nearbyint, trunc, sin, cos, tan, asin, acos, atan, sinh, cosh, tanh, exp, exp2, exp10, log, log2, log10, canonicalize]).
ccl_elementwise_(F, F, 2, fp) :- memberchk(F, [pow, copysign, atan2, maximumnum, minimumnum]).
ccl_elementwise_(fmod, frem, 2, fp).   % LLVM's `frem', no intrinsic
ccl_elementwise_(fma, fma, 3, fp).  ccl_elementwise_(fshl, fshl, 3, int).  ccl_elementwise_(fshr, fshr, 3, int).
ccl_elementwise_(clzg, ctlz, 1, int).  ccl_elementwise_(ctzg, cttz, 1, int).   % ... and a second operand, the value of a zero
%% THE ADDITIONS AND SUBTRACTIONS WITH A CARRY (1.6.81; clang's Builtins.td): `__builtin_addc(x, y, carry_in, &carry_out)' and
%% `__builtin_subc', with b, s, nothing, l or ll for unsigned char, short, int, long and long long: the sum of the three, or the
%% difference, and whether either step carried (the lowering's ir_call/4 reads this table: LLVM's `llvm.uadd.with.overflow')
ccl_carry_builtin(B, Op, T) :- atom(B), ( atom_concat('__builtin_addc', Sz, B) -> Op = uadd ; atom_concat('__builtin_subc', Sz, B) -> Op = usub ),
    memberchk(Sz-Ws, [b-[char], s-[short], ''-[int], l-[long], ll-[long, long]]), T = base([], [unsigned|Ws]), !.
%% GCC'S LEGACY `__sync_*' BUILTINS (1.6.84; GCC's manual, Legacy __sync Built-in Functions, which clang reads): each the
%% `__atomic_*' builtin of its operation at the order that follows it -- a full barrier, __ATOMIC_SEQ_CST (5), but the lock's
%% acquire (2) -- and of its pointer's element type (the lowering's ir_call/4 reads this table). Each was `call to undeclared
%% THE ATOMIC BUILTINS THAT CLANG HOLDS AS ONE EXPRESSION, AN AtomicExpr (1.6.196), and what each gives: a value of the pointee's type,
%% a bool or nothing. Each has a side effect to clang, a load's too (ir_side_effect_node/1); the lock-free questions and the fences
%% are calls
ccl_atomic_expr(B, K) :- atom(B), ( atom_concat('__atomic_', R, B) -> true ; atom_concat('__c11_atomic_', R, B) ), ccl_atomic_expr_(R, K), !.
ccl_atomic_expr_(R, value) :- memberchk(R, [load, load_n, exchange, exchange_n, add_fetch, sub_fetch, and_fetch, or_fetch, xor_fetch, nand_fetch, max_fetch, min_fetch]).
ccl_atomic_expr_(R, value) :- sub_atom(R, 0, _, _, fetch_).
ccl_atomic_expr_(R, bool) :- sub_atom(R, 0, _, _, compare_exchange).
ccl_atomic_expr_(R, void) :- memberchk(R, [store, store_n, init]).
%% function'
ccl_sync_builtin('__sync_fetch_and_add', '__atomic_fetch_add', 5).   ccl_sync_builtin('__sync_add_and_fetch', '__atomic_add_fetch', 5).
ccl_sync_builtin('__sync_fetch_and_sub', '__atomic_fetch_sub', 5).   ccl_sync_builtin('__sync_sub_and_fetch', '__atomic_sub_fetch', 5).
ccl_sync_builtin('__sync_fetch_and_and', '__atomic_fetch_and', 5).   ccl_sync_builtin('__sync_and_and_fetch', '__atomic_and_fetch', 5).
ccl_sync_builtin('__sync_fetch_and_or', '__atomic_fetch_or', 5).     ccl_sync_builtin('__sync_or_and_fetch', '__atomic_or_fetch', 5).
ccl_sync_builtin('__sync_fetch_and_xor', '__atomic_fetch_xor', 5).   ccl_sync_builtin('__sync_xor_and_fetch', '__atomic_xor_fetch', 5).
ccl_sync_builtin('__sync_fetch_and_nand', '__atomic_fetch_nand', 5). ccl_sync_builtin('__sync_nand_and_fetch', '__atomic_nand_fetch', 5).   % GCC 4.4's nand, ~(*p & v), as clang gives it (1.6.88)
ccl_sync_builtin('__sync_lock_test_and_set', '__atomic_exchange_n', 2).
%% THE COUNT OF A BUILTIN'S ARGUMENTS (1.6.81), its least and its most, and the words of a call of fewer -- `exact', clang's
%% `expected N', or `at_least' where its prototype is variadic: a call of another count is refused in clang's words, `too few
%% arguments to function call, expected N, have M', `... expected at most N' (the lowering's ir_call/4 reads this table); such
%% a call was `call to undeclared function', or taken with a word too many
ccl_builtin_count(B, Lo, Hi, F) :- atom(B), sub_atom(B, 0, 10, _, '__builtin_'), ccl_builtin_count_(B, Lo, Hi, F), !.
ccl_builtin_count(B, N, N, exact) :- atom(B), ( atom_concat('__atomic_', R, B) -> K = gnu ; atom_concat('__c11_atomic_', R, B), K = c11 ), ccl_atomic_count(R, K, N), !.   % the atomic ones (1.6.214)
ccl_builtin_count('__sync_synchronize', 0, 0, exact).
ccl_atomic_count(R, _, 1) :- memberchk(R, [thread_fence, signal_fence]).
ccl_atomic_count(R, _, 2) :- memberchk(R, [load_n, test_and_set, clear, init, always_lock_free]).
ccl_atomic_count(is_lock_free, K, N) :- ( K == gnu -> N = 2 ; N = 1 ).
ccl_atomic_count(load, K, N) :- ( K == gnu -> N = 3 ; N = 2 ).
ccl_atomic_count(R, _, 3) :- memberchk(R, [store_n, store, exchange_n]).
ccl_atomic_count(exchange, K, N) :- ( K == gnu -> N = 4 ; N = 3 ).
ccl_atomic_count(R, K, N) :- sub_atom(R, 0, _, _, compare_exchange), ( K == gnu -> N = 6 ; N = 5 ).
ccl_atomic_count(R, _, 3) :- ( sub_atom(R, 0, _, _, fetch_) ; sub_atom(R, _, _, 0, '_fetch') ).
%% ... the names of the compiler's own that no declaration gives, `__atomic_*' and `__sync_*'
ccl_atomic_name(B) :- atom(B), ( ccl_builtin_count(B, _, _, exact), \+ sub_atom(B, 0, 10, _, '__builtin_') ; ccl_sync_builtin(B, _, _) ; memberchk(B, ['__sync_val_compare_and_swap', '__sync_bool_compare_and_swap', '__sync_lock_release', '__sync_synchronize']) ), !.
ccl_builtin_count_('__builtin_prefetch', 1, 3, at_least).
ccl_builtin_count_('__builtin_assume_aligned', 2, 3, exact).
ccl_builtin_count_(B, 1, 2, exact) :- memberchk(B, ['__builtin_clzg', '__builtin_ctzg', '__builtin_elementwise_clzg', '__builtin_elementwise_ctzg']).
ccl_builtin_count_('__builtin_fpclassify', 6, 6, exact).
ccl_builtin_count_('__builtin_setjmp', 1, 1, exact).
ccl_builtin_count_('__builtin_longjmp', 2, 2, exact).
ccl_builtin_count_(B, 0, 0, exact) :- memberchk(B, ['__builtin_readcyclecounter', '__builtin_flt_rounds', '__builtin_thread_pointer']).
ccl_builtin_count_(B, N, N, exact) :- ccl_elementwise(B, _, N, _).
ccl_builtin_count_(B, 4, 4, exact) :- ccl_carry_builtin(B, _, _).
ccl_builtin_count_(B, 3, 3, exact) :- ( ccl_overflow_builtin(B, _) ; ccl_typed_overflow(B, _, _) ; memberchk(B, ['__builtin_memcpy_inline', '__builtin_memset_inline', '__builtin_expect_with_probability', '__builtin_char_memchr']) ).
ccl_builtin_count_(B, 2, 2, exact) :- ( ccl_bits_builtin(B, I, _, _), I \== bitreverse ; ccl_fp_compare(B, _) ; ccl_sat_builtin(B, _)
    ; memberchk(B, ['__builtin_align_up', '__builtin_align_down', '__builtin_is_aligned', '__builtin_isfpclass', '__builtin_object_size', '__builtin_dynamic_object_size', '__builtin_expect', '__builtin_assume_separate_storage']) ).
ccl_builtin_count_(B, 1, 1, exact) :- ( ccl_bits_builtin(B, bitreverse, _, _) ; ccl_bswap_builtin(B, _, _) ; ccl_abs_builtin(B, _) ; ccl_bit_builtin2(B, _, _) ; ccl_bit_builtin(B, _)
    ; memberchk(B, ['__builtin_constant_p', '__builtin_classify_type', '__builtin_frame_address', '__builtin_return_address', '__builtin_extract_return_addr', '__builtin_unpredictable', '__builtin_launder',
                   '__builtin_addressof', '__builtin_canonicalize', '__builtin_canonicalizef', '__builtin_canonicalizel', '__builtin_bswapg', '__builtin_allow_runtime_check', '__builtin_isnan', '__builtin_isinf',
                   '__builtin_isinf_sign', '__builtin_isfinite', '__builtin_signbit', '__builtin_isnormal', '__builtin_issubnormal', '__builtin_iszero', '__builtin_issignaling']) ).
%% THE FLOATING COMPARISONS THAT RAISE NOTHING (1.6.81; C17 7.12.14, which glibc's <math.h> writes isgreater and kin over):
%% `__builtin_isgreater(x, y)' and the rest, each an int, LLVM's quiet `fcmp' over the two operands brought to their common
%% floating type (the lowering's ir_expr_/4 reads this table); they were undeclared, and so was each of C's macros
ccl_fp_compare('__builtin_isgreater', ogt).  ccl_fp_compare('__builtin_isgreaterequal', oge).  ccl_fp_compare('__builtin_isless', olt).
ccl_fp_compare('__builtin_islessequal', ole).  ccl_fp_compare('__builtin_islessgreater', one).  ccl_fp_compare('__builtin_isunordered', uno).
%% THE TRAPS (1.6.10): `__builtin_trap()', clang 19's `__builtin_verbose_trap(category, message)' and `__builtin_debugtrap()',
%% each a call of no value, its prototype's parameters here (the lowering's ir_call/4 reads this table: the LLVM intrinsic, and
%% whether the program goes on after it -- a trap does not return, a debug trap is a breakpoint)
ccl_trap_builtin('__builtin_trap', [], 'llvm.trap', ends).
ccl_trap_builtin('__builtin_verbose_trap', [P, P], 'llvm.trap', ends) :- P = param(ptr([], base([const], [char])), anon).
ccl_trap_builtin('__builtin_debugtrap', [], 'llvm.debugtrap', goes_on).
%% CLANG'S LIBRARY BUILTINS (1.6.47; clang 23's Builtins.td, the `__builtin_' forms of the C library's functions): `__builtin_F'
%% is the library's F, called with no declaration by the prototype that clang gives it -- `abort', the allocation functions, the
%% memory and string functions, the printf and scanf families that name no FILE, and the math functions of the desugaring's
%% table (cpp_math_fn/4). C refused each as `call to undeclared function'; C's lowering calls them (ir_call/4), a call's type is
%% the prototype's result, and C++'s desugaring takes the ones that its own clauses do not map (cpp_builtin_call/3). A type is a
%% code: v void, n a void that does not return, i int, z size_t, p `void *', q `const void *', s `char *', c `const char *', l
%% a va_list; d, f and e the reals, dx, fx and ex their complex (1.6.54)
ccl_lib_builtin(B, F, T) :- atom(B), atom_concat('__builtin_', F, B), ccl_lib_builtin_fn(F, T), !.
ccl_lib_builtin_fn(F, fn(Ret, Ps, false)) :- cpp_math_fn(F, F, Ret, Ps), !.
ccl_lib_builtin_fn(F, fn(Ret, Ps, Var)) :- ccl_lib_proto(F, R, Ss, Var), ccl_lib_code(R, Ret), findall(param(T, anon), ( member(S, Ss), ccl_lib_code(S, T) ), Ps).
ccl_lib_proto(abort, n, [], false).
ccl_lib_proto(malloc, p, [z], false).           ccl_lib_proto(calloc, p, [z, z], false).        ccl_lib_proto(realloc, p, [p, z], false).
ccl_lib_proto(alloca, p, [z], false).   % the frame's memory, LLVM's `alloca' (1.6.54, ir_call/4), a borrow of the frame to the check (ck_borrows_from/3)
ccl_lib_proto(alloca_uninitialized, p, [z], false).  ccl_lib_proto(alloca_with_align, p, [z, z], false).   % ... and its forms, the second's alignment a constant in bits
ccl_lib_proto(free, v, [p], false).
ccl_lib_proto(memcpy, p, [p, q, z], false).     ccl_lib_proto(memmove, p, [p, q, z], false).    ccl_lib_proto(memset, p, [p, i, z], false).
ccl_lib_proto(memcmp, i, [q, q, z], false).     ccl_lib_proto(memchr, p, [q, i, z], false).     ccl_lib_proto(bcmp, i, [q, q, z], false).
ccl_lib_proto(bzero, v, [p, z], false).         ccl_lib_proto(mempcpy, p, [p, q, z], false).   % glibc's (1.6.110)
ccl_lib_proto(strlen, z, [c], false).           ccl_lib_proto(strcpy, s, [s, c], false).        ccl_lib_proto(strncpy, s, [s, c, z], false).
ccl_lib_proto(stpcpy, s, [s, c], false).        ccl_lib_proto(stpncpy, s, [s, c, z], false).    ccl_lib_proto(strcat, s, [s, c], false).
ccl_lib_proto(strncat, s, [s, c, z], false).    ccl_lib_proto(strcmp, i, [c, c], false).        ccl_lib_proto(strncmp, i, [c, c, z], false).
ccl_lib_proto(strchr, s, [c, i], false).        ccl_lib_proto(strrchr, s, [c, i], false).       ccl_lib_proto(index, s, [c, i], false).
ccl_lib_proto(rindex, s, [c, i], false).        ccl_lib_proto(strstr, s, [c, c], false).        ccl_lib_proto(strpbrk, s, [c, c], false).
ccl_lib_proto(strspn, z, [c, c], false).        ccl_lib_proto(strcspn, z, [c, c], false).       ccl_lib_proto(strdup, s, [c], false).
ccl_lib_proto(strndup, s, [c, z], false).
ccl_lib_proto(printf, i, [c], true).            ccl_lib_proto(sprintf, i, [s, c], true).        ccl_lib_proto(snprintf, i, [s, z, c], true).
ccl_lib_proto(scanf, i, [c], true).             ccl_lib_proto(sscanf, i, [c, c], true).
ccl_lib_proto(vprintf, i, [c, l], false).       ccl_lib_proto(vsprintf, i, [s, c, l], false).   ccl_lib_proto(vsnprintf, i, [s, z, c, l], false).
ccl_lib_proto(vscanf, i, [c, l], false).        ccl_lib_proto(vsscanf, i, [c, c, l], false).
ccl_lib_proto(F, i, [fp, c|Ss], Var) :- ccl_lib_stream(F, Ss, Var), once(ccl_typedef_of('FILE', _)).   % (1.6.196) ... over a FILE, where the unit declares the type
%% ... AND THE WIDE FUNCTIONS (1.6.173; clang 23's Builtins.td): `__builtin_wcslen', `__builtin_wcscmp', `__builtin_wcsncmp',
%% `__builtin_wcschr' and the wide memory functions, each over the target's wchar_t -- w the character, ws `wchar_t *', wc
%% `const wchar_t *'. C refused each as `use of unknown builtin'
ccl_lib_proto(wcslen, z, [wc], false).          ccl_lib_proto(wcscmp, i, [wc, wc], false).      ccl_lib_proto(wcsncmp, i, [wc, wc, z], false).
ccl_lib_proto(wcschr, ws, [wc, w], false).      ccl_lib_proto(wmemchr, ws, [wc, w, z], false).  ccl_lib_proto(wmemcmp, i, [wc, wc, z], false).
ccl_lib_proto(wmemcpy, ws, [ws, wc, z], false). ccl_lib_proto(wmemmove, ws, [ws, wc, z], false).
%% ... AND THE _chk FORMS (1.6.112; clang 23's Builtins.td, the C library's `__memcpy_chk' and kin, which glibc and Apple's libc
%% define and which check the object's size at run time): `__builtin___memcpy_chk(d, s, n, __builtin_object_size(d, 0))' is the
%% library's `__memcpy_chk' by its prototype -- the object's size the last argument, before the format where one follows,
%% printf's flag before the format --, as clang calls it where the size is not known to fit. C and C++ refused each as `use of
%% unknown builtin', the form that glibc's headers give under _FORTIFY_SOURCE
ccl_lib_proto('__memcpy_chk', p, [p, q, z, z], false).   ccl_lib_proto('__memmove_chk', p, [p, q, z, z], false).  ccl_lib_proto('__mempcpy_chk', p, [p, q, z, z], false).
ccl_lib_proto('__memset_chk', p, [p, i, z, z], false).   ccl_lib_proto('__strcpy_chk', s, [s, c, z], false).      ccl_lib_proto('__stpcpy_chk', s, [s, c, z], false).
ccl_lib_proto('__strcat_chk', s, [s, c, z], false).      ccl_lib_proto('__strncpy_chk', s, [s, c, z, z], false).  ccl_lib_proto('__stpncpy_chk', s, [s, c, z, z], false).
ccl_lib_proto('__strncat_chk', s, [s, c, z, z], false).  ccl_lib_proto('__strlcpy_chk', z, [s, c, z, z], false).  ccl_lib_proto('__strlcat_chk', z, [s, c, z, z], false).
ccl_lib_proto('__sprintf_chk', i, [s, i, z, c], true).   ccl_lib_proto('__snprintf_chk', i, [s, z, i, z, c], true).
ccl_lib_proto('__vsprintf_chk', i, [s, i, z, c, l], false).  ccl_lib_proto('__vsnprintf_chk', i, [s, z, i, z, c, l], false).
ccl_lib_proto('__printf_chk', i, [i, c], true).          ccl_lib_proto('__fprintf_chk', i, [p, i, c], true).
ccl_lib_proto('__vprintf_chk', i, [i, c, l], false).     ccl_lib_proto('__vfprintf_chk', i, [p, i, c, l], false).
%% ... AND THE COMPLEX FUNCTIONS (1.6.54; C17 7.3, clang 23's Builtins.td): `__builtin_creal', `__builtin_cabsf',
%% `__builtin_cexpl' and kin, each the library's function of its name by its prototype -- the real part, the imaginary part,
%% the magnitude and the angle a real of the complex, the others a complex, `cpow' of two. C refused each as `call to
%% undeclared function'
ccl_lib_proto(F, R, Ss, false) :- ccl_cx_fn(F0, Shape), member(Suf-K, [''-d, f-f, l-e]), atom_concat(F0, Suf, F), atom_concat(K, x, KX),
    ( Shape == real -> R = K, Ss = [KX] ; Shape == cx -> R = KX, Ss = [KX] ; R = KX, Ss = [KX, KX] ).
ccl_cx_fn(creal, real).  ccl_cx_fn(cimag, real).  ccl_cx_fn(cabs, real).  ccl_cx_fn(carg, real).  ccl_cx_fn(cpow, cx2).
ccl_cx_fn(F, cx) :- member(F, [conj, cproj, cexp, clog, csqrt, csin, ccos, ctan, casin, cacos, catan, csinh, ccosh, ctanh, casinh, cacosh, catanh]).
ccl_lib_stream(fprintf, [], true).   ccl_lib_stream(fscanf, [], true).   ccl_lib_stream(vfprintf, [l], false).   ccl_lib_stream(vfscanf, [l], false).
ccl_lib_code(fp, ptr([], base([], [typedef('FILE')]))).
ccl_lib_code(v, base([], [void])).  ccl_lib_code(n, base([noreturn], [void])).  ccl_lib_code(i, base([], [int])).  ccl_lib_code(z, base([], [unsigned, long])).
ccl_lib_code(p, ptr([], base([], [void]))).  ccl_lib_code(q, ptr([], base([const], [void]))).
ccl_lib_code(s, ptr([], base([], [char]))).  ccl_lib_code(c, ptr([], base([const], [char]))).
ccl_lib_code(l, T) :- ccl_va_list_type([], T).   % an array type, which a parameter's lowering makes a pointer
ccl_lib_code(w, base([], Ws)) :- ir_wchar_words(Ws).   % the target's wchar_t: C++'s own type, in C the type of __WCHAR_TYPE__ (1.6.173)
ccl_lib_code(ws, ptr([], base([], Ws))) :- ir_wchar_words(Ws).
ccl_lib_code(wc, ptr([], base([const], Ws))) :- ir_wchar_words(Ws).
ccl_lib_code(d, base([], [double])).  ccl_lib_code(f, base([], [float])).  ccl_lib_code(e, base([], [long, double])).   % the reals, and the complex of each (1.6.54)
ccl_lib_code(dx, base([], ['_Complex', double])).  ccl_lib_code(fx, base([], ['_Complex', float])).  ccl_lib_code(ex, base([], ['_Complex', long, double])).
ccl_size_type(T) :- ccl_lang(cpp), !, T = base([], [unsigned, long]).   % C++ (1.6.171): the type itself, never the name `size_t', which a namespace may declare by it -- libc++'s `using size_t = decltype(sizeof(int));' was its own name's typedef, a cycle
ccl_size_type(T) :- ( ccl_typedef_of(size_t, _) -> T = base([], [typedef(size_t)]) ; T = base([], [unsigned, long]) ).
ccl_sizeof_expr(sizeof(_)).
ccl_sizeof_expr(sizeof_type(_)).

%% ---- the type of an expression ----------------------------------------------------
ccl_type_of(int(big(A)), T) :- !, ccl_big_type(A, T).                                  % a literal past 2^60 (0.94): the first of long and unsigned long that holds it
ccl_type_of(uint(big(_)), base([], [unsigned, long])) :- !.
%% AN INTEGER LITERAL IS THE FIRST TYPE THAT HOLDS ITS VALUE (C 6.4.4.1/5, [lex.icon]/3; 0.201): a decimal one past INT_MAX is a
%% long, a `u' one past UINT_MAX an unsigned long, an `l' one past LONG_MAX (a big(A)) an unsigned long; the lowering had
%% them so, and the inference had an int and an unsigned whatever the value -- `nanoseconds(2500000000)' deduced `_Rep2' an int,
%% the `const int &' bound a temporary of the truncated value, and <__threading_support>'s __convert_to_timespec gave -1 s. A
%% hex, octal or binary one past INT_MAX that an unsigned int holds is the lexers' `uint' (ccl_int_end//4)
ccl_type_of(int(N), T) :- integer(N), ( N > 2147483647 ; N < -2147483648 ), !, T = base([], [long]).
ccl_type_of(int(_), base([], [int])) :- !.
ccl_type_of(uint(N), T) :- integer(N), N > 4294967295, !, T = base([], [unsigned, long]).
ccl_type_of(uint(_), base([], [unsigned])) :- !.
ccl_type_of(long(big(A)), T) :- !, ccl_big_type(A, T).
ccl_type_of(long(_), base([], [long])) :- !.
ccl_type_of(ulong(_), base([], [unsigned, long])) :- !.
ccl_type_of(wb(N), base([], [bitint(int(W))])) :- !, ccl_wb_width(N, W0), W is W0 + 1.   % C23's 9wb: a _BitInt of the width the value needs, plus the sign
ccl_type_of(uwb(N), base([], [unsigned, bitint(int(W))])) :- !, ccl_wb_width(N, W).
ccl_type_of(bool(_), base([], [bool])) :- !.                          % C++
%% `nullptr' IS A `std::nullptr_t', A TYPE OF ITS OWN ([basic.fundamental]/15, [lex.nullptr]; C23 6.4.4.6; 0.206), the builtin
%% `base([], [nullptr_t])', eight bytes, LLVM's `ptr' and its value null: it was a `void *', and `std::is_null_pointer_v<std::nullptr_t>'
%% was 0, `std::is_same_v<std::nullptr_t, void *>' 1, and C23's `_Generic(nullptr, nullptr_t: 1, void *: 2)' 2
ccl_type_of(nullptr, base([], [nullptr_t])) :- !.
ccl_type_of(float(_), base([], [double])) :- !.
ccl_type_of(quad(_), base([], ['__float128'])) :- !.               % GNU's `1.5Q' (1.6.96)
ccl_type_of(ldbl(_), base([], [long, double])) :- !.                  % a long double literal's text (0.154)
ccl_type_of(imag(_), base([], ['_Complex', double])) :- !.
ccl_type_of(imagf(_), base([], ['_Complex', float])) :- !.
ccl_type_of(dec32(_), base([], ['_Decimal32'])) :- !.     % C23's decimal floating literals (0.129)
ccl_type_of(dec64(_), base([], ['_Decimal64'])) :- !.
ccl_type_of(dec128(_), base([], ['_Decimal128'])) :- !.
ccl_type_of(imagl(_), base([], ['_Complex', long, double])) :- !.
ccl_type_of(imagi(Sp, _), base([], ['_Complex'|Sp])) :- !.   % `3i', `2ui', `3li', `4uli' (0.104): the specifiers its suffix and its value give
ccl_type_of(chr(_), base([], [char])) :- ccl_lang(cpp), !.   % C++: a character literal is a char (C's is an int): `cout << ' '' takes the char inserter, not operator<<(int)
ccl_type_of(chr(_), base([], [int])) :- !.
ccl_type_of(str(_), ptr([], base(Q, [char]))) :- !, ccl_literal_quals(Q).   % the pointer a literal decays to: `const char *' in C++, whose literal is `const char[N]' ([lex.string]/10; 0.167), `char *' in C, whose is `char[N]' (6.4.5/6)
ccl_type_of(wstr(_), ptr([], base(Q, Ws))) :- !, ccl_literal_quals(Q), ir_wchar_words(Ws).   % C's wchar_t is the target's __WCHAR_TYPE__, an int or an unsigned int (1.6.181)                          % L"...": wchar_t's, u"..." char16_t's, U"..." char32_t's
ccl_type_of(u16str(_), ptr([], base(Q, Ws))) :- !, ccl_literal_quals(Q), ccl_wide_of(u16str, Ws).   % C's char16_t and char32_t are typedefs of unsigned short and unsigned int (1.6.230; C17 7.28/2): `_Generic(u'a', unsigned short: 1, default: 2)' was 2
ccl_type_of(u32str(_), ptr([], base(Q, Ws))) :- !, ccl_literal_quals(Q), ccl_wide_of(u32str, Ws).
ccl_type_of(u8str(_), ptr([], base(Q, [char8_t]))) :- ccl_lang(cpp), !, ccl_literal_quals(Q).   % u8"...": C++20's `const char8_t[N]', C23's `char8_t[N]', the typedef of unsigned char (0.196; the node is C23's and C++20's alone, ccl_string_node/3)
ccl_type_of(u8str(_), ptr([], base([], [unsigned, char]))) :- !.
ccl_type_of(wchr(_), base([], Ws)) :- !, ir_wchar_words(Ws).
ccl_type_of(u16chr(_), base([], Ws)) :- !, ccl_wide_of(u16str, Ws).
ccl_type_of(u32chr(_), base([], Ws)) :- !, ccl_wide_of(u32str, Ws).
ccl_type_of(global_fn(N), T) :- !, ( ccl_gdeclared(N, T0) -> T = T0 ; T = unknown ).   % the file's function that a qualified call names beside a local of its name (1.6.34, cpp_global_callee/2)
ccl_type_of(id(N), T) :- nb_current('$ccl_ns_held', [_|_]), ccl_lang(cpp), catch(ccl_ns_obj_type(id(N), T0), _, fail), !, ccl_unref(T0, T).   % a namespace's object, by its path (1.6.214)
ccl_type_of(id(N), unknown) :- nb_current('$ccl_vparams', [_|_]), atom(N), ccl_value_param(N), !.   % a template's value parameter, whatever the file declares by its name (1.6.214): `template <class T, unsigned N> struct R { T a[N]; };' beside `enum class D { N };' was `value of type 'D' is not implicitly convertible to '__size_t'', and beside `double N;' a floating bound
ccl_type_of(id(N), T) :- !, ( ccl_declared_id(N, T0) -> ccl_unref(T0, T1), ( ccl_c_int_enumerator(N, T1) -> T = base([], [int]) ; T = T1 ) ; atom(N), ccl_en_find(N, _) -> ccl_enumerator_type(N, T) ; ccl_func_name(N) -> T = ptr([], base([const], [char])) ; atom(N), ccl_cls_member_type(N, T0) -> ccl_unref(T0, T) ; T = unknown ).   % a class's data member in a member's body, for the format macros alone (1.6.73, ccl_cls_member_type/2); AN ENUMERATOR is an int in C, its ENUM in C++ (0.127; ccl_enumerator_type): the parser declares one in scope, the bulk noter keeps its value and its enum in the table of values, so after the passes' rebuild it is found there (0.100: it was `unknown' when the table held only the value -- libc++'s __to_failure_order)
ccl_type_of(call(F, _), T) :- nb_current('$ccl_ns_held', [_|_]), ccl_lang(cpp), ccl_ns_fn_result(F, T0), !, ccl_unref(T0, T).   % a namespace's function, by its path (1.6.214)
ccl_type_of(call(id(F), As), T) :- nb_current('$ccl_ovl', Os), Os \== [], ccl_ovl_pick(F, As, R), R \== ok(F), !, ( R = ok(N), memberchk(o(F, N, fn(T, _, _)), Os) -> true ; T = unknown ).   % clang's overloadable (1.6.196)
ccl_type_of(call(id(B), _), base([], [bool])) :- ( ccl_overflow_builtin(B, _) ; ccl_typed_overflow(B, _, _) ), !.
ccl_type_of(call(id(B), [_, _]), base([], [bool])) :- memberchk(B, ['__atomic_always_lock_free', '__atomic_is_lock_free', '__atomic_test_and_set']), !.   % GCC's lock-free questions (0.194), and the flag's value (1.6.200)
ccl_type_of(call(id(B), _), base([], [void])) :- memberchk(B, ['__atomic_load', '__atomic_store', '__atomic_exchange']), !.   % GCC's generic atomic builtins (0.194): through pointers, no value
ccl_type_of(call(id(B), _), base([], [bool])) :- memberchk(B, ['__atomic_compare_exchange', '__atomic_compare_exchange_n']), !.   % ... and the value's (1.6.164)
ccl_type_of(call(id(B), _), base([], [void])) :- memberchk(B, ['__sync_lock_release', '__sync_synchronize']), !.   % GCC's legacy builtins (1.6.84, ccl_sync_builtin/3)
ccl_type_of(call(id('__sync_bool_compare_and_swap'), _), base([], [bool])) :- !.
ccl_type_of(call(id('__builtin_assume'), [_]), base([], [void])) :- !.
ccl_type_of(call(id('__builtin_cpu_init'), []), base([], [void])) :- !.   % clang's CPU builtins (1.6.96, ir_cpu_supports/3)
ccl_type_of(call(id(B), [_]), T) :- memberchk(B, ['__builtin_cpu_supports', '__builtin_cpu_is']), !, ( ccl_lang(cpp) -> T = base([], [bool]) ; T = base([], ['_Bool']) ).   % a bool, as clang's Builtins.td has it; C's _Generic names it _Bool (1.6.101: it was an int)
ccl_type_of(call(id(B), [P|_]), T) :- atom(B), ( ccl_sync_builtin(B, _, _) ; B == '__sync_val_compare_and_swap' ), !,   % ... the others answer the pointer's element
    ccl_type_of(P, PT0), ccl_unref(PT0, PT), catch(ccl_resolve_type(PT, R), _, fail), ( R = ptr(_, T0) -> true ; R = arr(_, T0) ), ccl_strip_quals(T0, T).
%% ... AND SO DO THE __atomic BUILTINS THAT GIVE A VALUE (1.6.196; clang's AtomicExpr, whose type is the pointee's, no qualifier
%% and no _Atomic on it): `sizeof(__atomic_fetch_add(&i, 1, 5))' and `__typeof__(__atomic_load_n(&l, 5)) k' were `not lowered yet'
ccl_type_of(call(id(B), [P|_]), T) :- atom(B), ccl_atomic_expr(B, K), !,
    (   K == bool -> T = base([], [bool]) ; K == void -> T = base([], [void])
    ;   ccl_type_of(P, PT0), ccl_unref(PT0, PT), catch(ccl_resolve_type(PT, R), _, fail), ( R = ptr(_, T0) -> true ; R = arr(_, T0) ), ccl_strip_quals(T0, T) ).
ccl_type_of(call(id('__builtin_classify_type'), [_]), base([], [int])) :- !.   % a type's class (0.194)
ccl_type_of(call(id(B), _), base([], [void])) :- atom(B), ccl_trap_builtin(B, _, _, _), !.   % the traps, of no value (1.6.10): `c ? (void)0 : __builtin_verbose_trap(...)'
ccl_type_of(call(id('__builtin_constant_p'), [_]), base([], [int])) :- !.   % clang's hints and sizes (1.6.81), ir_call/4's
ccl_type_of(call(id('__builtin_is_constant_evaluated'), []), base([], [bool])) :- !.   % (1.6.218)
ccl_type_of(call(id('__builtin_prefetch'), [_|_]), base([], [void])) :- !.
ccl_type_of(call(id('__builtin_object_size'), [_, _]), base([], [unsigned, long])) :- !.
ccl_type_of(call(id('__builtin_assume_aligned'), [_, _|_]), ptr([], base([], [void]))) :- !.
ccl_type_of(call(id('__builtin_dynamic_object_size'), [_, _]), base([], [unsigned, long])) :- !.
ccl_type_of(call(id(B), [P, _]), T) :- memberchk(B, ['__builtin_align_up', '__builtin_align_down']), !, ccl_type_of(P, T0), ccl_unref(T0, T1),   % its operand's own type, an array's pointer
    ( catch(ccl_resolve_type(T1, R), _, fail), R = arr(_, E) -> T = ptr([], E) ; T1 = base(_, S) -> T = base([], S) ; T = T1 ).
ccl_type_of(call(id('__builtin_is_aligned'), [_, _]), base([], [bool])) :- !.
ccl_type_of(call(id(B), [_, _, _]), base([], [void])) :- memberchk(B, ['__builtin_memcpy_inline', '__builtin_memset_inline']), !.
ccl_type_of(call(id('__builtin_unpredictable'), [_]), base([], [long])) :- !.
ccl_type_of(call(id(B), [X|_]), T) :- ccl_elementwise(B, _, _, _), !, ccl_type_of(X, T0), ccl_unref(T0, T1), ( catch(ccl_resolve_type(T1, base(_, S)), _, fail) -> T = base([], S) ; T = T1 ).
ccl_type_of(call(id(B), [_, _, _, _]), T) :- ccl_carry_builtin(B, _, T), !.
ccl_type_of(call(id('__builtin_launder'), [P]), T) :- !, ccl_type_of(P, T0), ccl_unref(T0, T).   % C's own (1.6.81); C++'s desugaring writes them out (cpp_builtin_call/3)
ccl_type_of(call(id('__builtin_addressof'), [X]), T) :- !, ccl_type_of(addr(X), T).
ccl_type_of(call(id('__builtin_char_memchr'), [_, _, _]), ptr([], base([], [char]))) :- !.
ccl_type_of(call(id('__builtin_readcyclecounter'), []), base([], [unsigned, long, long])) :- !.
ccl_type_of(call(id('__builtin_assume_separate_storage'), [_, _]), base([], [void])) :- !.
ccl_type_of(call(id('__builtin_allow_runtime_check'), [_]), base([], [bool])) :- !.
ccl_type_of(call(id(B), [_]), T) :- memberchk(B-T, ['__builtin_canonicalize'-base([], [double]), '__builtin_canonicalizef'-base([], [float]), '__builtin_canonicalizel'-base([], [long, double])]), !.
ccl_type_of(call(id(B), [_, _]), base([], [int])) :- ( ccl_fp_compare(B, _) ; B == '__builtin_isfpclass' ), !.
ccl_type_of(call(id('__builtin_fpclassify'), [_, _, _, _, _, _]), base([], [int])) :- !.
ccl_type_of(call(id('__builtin_setjmp'), _), base([], [int])) :- !.   % (1.6.214)
ccl_type_of(call(id('__builtin_longjmp'), _), base([], [void])) :- !.
ccl_type_of(call(id('__builtin_thread_pointer'), _), ptr([], base([], [void]))) :- !.   % (1.6.196)
ccl_type_of(call(id(B), [_]), ptr([], base([], [void]))) :- memberchk(B, ['__builtin_return_address', '__builtin_frame_address', '__builtin_extract_return_addr']), !.
ccl_type_of(call(id(B), [_, _|_]), base([], [long])) :- memberchk(B, ['__builtin_expect', '__builtin_expect_with_probability']), !.   % its first operand's value as a long (0.225): Apple's <assert.h> writes assert over __builtin_expect
ccl_type_of(call(id(B), []), T) :- ccl_srcloc_builtin_type(B, T), !.   % clang's source-location builtins (0.201)
ccl_type_of(call(id(B), _), base([], [int])) :- ( ccl_bit_builtin(B, _) ; ccl_bit_builtin2(B, _, _) ), !.   % the bit counts answer an int (0.129): `c ? 64 + __builtin_clzll(x) : __builtin_clzll(y)' had no type, in C as in C++ (libc++'s `__libcpp_clz(__uint128_t)')
ccl_type_of(call(id(B), _), T) :- ccl_tb_name(B), ccl_tb_type(B, T), !.   % clang's builtins of the machine (1.6.214, library(ccl_tbuiltin))
ccl_type_of(call(id(B), _), T) :- ccl_bswap_builtin(B, _, T), !.
ccl_type_of(call(id(B), _), T) :- ccl_bits_builtin(B, _, _, T), !.   % a bit reversal or a rotation answers the unsigned integer of its width (1.6.81)   % a byte swap answers the unsigned integer of its width (0.206)
ccl_type_of(call(id(B), _), T) :- ccl_abs_builtin(B, T), !.   % an integer absolute value answers its parameter's type (1.6.21)
ccl_type_of(call(id(B), _), T) :- ccl_lib_builtin(B, _, fn(T, _, _)), !.   % a library builtin answers its prototype's result (1.6.47)
ccl_type_of(call(id('__builtin_bswapg'), [X]), T) :- !, ccl_type_of(X, T0), ccl_unref(T0, T).   % clang 23's generic byte swap answers its argument's own type (1.6.21; libc++ 23's std::byteswap)
ccl_type_of(call(id(B), [X, _]), T) :- ccl_sat_builtin(B, _), !, ccl_type_of(X, T0), ccl_unref(T0, T).   % a saturating sum or difference answers its first operand's type (0.227)
ccl_type_of(call(id(B), _), T) :- ccl_float_builtin_type(B, T), !.
ccl_type_of(call(id(B), [_]), base([], [int])) :- memberchk(B, ['__builtin_isnan', '__builtin_isinf', '__builtin_isinf_sign', '__builtin_isfinite', '__builtin_signbit', '__builtin_isnormal', '__builtin_issubnormal', '__builtin_iszero', '__builtin_issignaling']), !.   % glibc's classification macros (0.101)                                   % INFINITY, NAN, HUGE_VAL (0.101)
ccl_type_of(call(id('__builtin_complex'), [A, _]), T) :- ccl_type_of(A, AT), AT \== unknown, !, ccl_complex_of(AT, T).   % C11's CMPLX and I, in the compiler's <complex.h> (0.100)   % C23's <stdckdint.h> is written on them
ccl_type_of(call(id(B), _), T) :- ccl_coro_builtin_type(B, T), !.   % C++20's coroutine builtins, libc++'s coroutine_handle (0.108)
%% THE VECTOR BUILTINS (0.162): a conversion is its type, a shuffle a vector of its first operand's element counted by its indices, a
%% reduction the element
ccl_type_of(call(id('__builtin_nondeterministic_value'), [X]), T) :- !, ccl_type_of(X, T0), ccl_unref(T0, T1), ccl_strip_quals(T1, T).   % clang's value of any bits, and its stores and loads past the caches (1.6.214)
ccl_type_of(call(id('__builtin_nontemporal_load'), [P]), T) :- !, ccl_type_of(P, PT0), ccl_unref(PT0, PT), ccl_resolve_type(PT, R), ( R = ptr(_, T0) -> true ; R = arr(_, T0) ), ccl_strip_quals(T0, T).
ccl_type_of(call(id('__builtin_nontemporal_store'), [_, _]), base([], [void])) :- !.
ccl_type_of(call(id('__builtin_convertvector'), [_, type(T0)]), T) :- !, ccl_unref(T0, T).
ccl_type_of(call(id('__builtin_ccl_select'), [C, A, B]), T) :- !, ccl_type_of(A, AT), ccl_type_of(B, BT),   % C++'s conditional over a vector (1.6.196, cpp_expr/3): the arms' vector type, or a vector of the scalars' type in the condition's lanes
    (   ccl_vector_type(AT) -> ccl_strip_quals(AT, T) ; ccl_vector_type(BT) -> ccl_strip_quals(BT, T)
    ;   ccl_type_of(C, CT), ccl_vector_parts(CT, K, N, _), ccl_cond_arith(AT, BT, E), T = base([], [vec(K, N, E)]) ).
ccl_type_of(call(id('__builtin_shufflevector'), [A, _|Is]), T) :- ccl_type_of(A, AT), ccl_vector_parts(AT, K, _, E), !, length(Is, N), T = base([], [vec(K, N, E)]).
ccl_type_of(call(id(B), [A]), T) :- ccl_vec_reduce(B, _), !, ( ccl_type_of(A, AT), ccl_vector_parts(AT, _, _, E) -> T = E ; T = unknown ).
ccl_type_of(braced_temp(E), T) :- !, ccl_type_of(E, T).   % `T{a, b}' (reader version 113): the call it was before
ccl_type_of(call(id(F), _), T) :- atom(F), nb_current('$ir_implicit_fns', Ns), Ns \== [], ( memberchk(F, Ns) ; memberchk(out(F), Ns) ), ccl_lang(c), !, T = base([], [int]).   % a function that nothing declares, after its error (1.6.214): `printf("%g\n", nosuch(1))' said its format nothing
ccl_type_of(call(F, _), T) :- !,
    (   F = id(N), ccl_declared(N, fn(R, _, _)) -> ccl_unref(R, T)
    ;   ccl_type_of(F, FT), ccl_resolve_type(FT, FT1),
        ( FT1 = fn(R, _, _) -> ccl_unref(R, T) ; ( FT1 = ptr(_, P) ; FT1 = block(_, P) ), ( P = fn(R, _, _) -> true ; ccl_resolve_type(P, fn(R, _, _)) ) -> ccl_unref(R, T) ; T = unknown ) ).   % ... through a typedef of the
                                                                                % function's own type (1.6.214): `typedef int F(int); F *g;' had no type at `g(1)' -- _Generic took its default, WITH NO WORD, and C++ walked `g(1) - 1 - 1 - 1 - 1' five times at each operator
ccl_type_of(block_lit(_, R, Ps, V, _), block([], fn(R, Ps, V))) :- !.   % clang's block literal (1.6.214)
ccl_type_of(member(E, N), T) :- !, ccl_type_of(E, ET), ( ccl_member_type(ET, N, T0) -> ccl_unref(T0, T) ; T = unknown ).
ccl_type_of(arrow(X, N), T) :- X == this, atom(N), ccl_cls_member_type(N, T0), !, ccl_unref(T0, T).   % `this->n' in a member's body, for the format macros alone (1.6.73)
ccl_type_of(arrow(E, N), T) :- !, ccl_type_of(E, ET), ccl_resolve_type(ET, ET1),
    ( ( ET1 = ptr(_, ST) ; ET1 = arr(_, ST) ), ccl_member_type(ST, N, T0) -> ccl_unref(T0, T) ; T = unknown ).
%% ... AN OBJECT IS NO OWNER (1.6.231): an element of `own C *p' has C for its type, no `own C', which is the pointer's word. In C++ the desugaring's pointer to `p[0]' was an owner
%% itself (`p[0] = x;' was `a borrow stored where it cannot be followed'), and the program's own `move', whose result is `typename rmref<T>::type &&', was new memory
ccl_type_of(index(A, I), T) :- !, ccl_type_of(A, AT), ccl_resolve_type(AT, AT1), ( ( AT1 = ptr(_, T0) ; AT1 = arr(_, T0) ) -> ccl_unref(T0, T1), ccl_own_object(T1, T) ; AT1 = base(_, [vec(_, _, T0)]) -> T = T0 ; AT1 \== unknown, ccl_unref(AT1, AT2), ccl_is_integer(AT2), ccl_type_of(I, IT), IT \== unknown, ccl_unref(IT, IT1), ccl_resolve_type(IT1, IT2), ( IT2 = ptr(_, _) ; IT2 = arr(_, _) ) -> ccl_type_of(index(I, A), T) ; T = unknown ).   % (`1[p]' too, 1.6.296)   % a vector's element (0.162)
ccl_type_of(deref(E), T) :- !, ccl_type_of(E, ET), ccl_resolve_type(ET, ET1), ( ET1 = fn(_, _, _) -> T = ET1 ; ( ET1 = ptr(_, T0) ; ET1 = arr(_, T0) ) -> ccl_unref(T0, T1), ccl_own_object(T1, T) ; T = unknown ).
%% C++ (M6): a reference is the thing it refers to wherever a value is asked;
%% a qualified name is its bare name (a namespace flattens); the casts, new
ccl_type_of(scoped(P, N), T) :- nb_current('$ccl_ns_held', [_|_]), ccl_lang(cpp), catch(ccl_ns_obj_type(scoped(P, N), T0), _, fail), !, ccl_unref(T0, T).
ccl_type_of(scoped(P, N), T) :- atom(N), ccl_lang(cpp), ( cpp_hidden_global(P, N, T0) ; cpp_hidden_through(P, N, T0) ; cpp_hidden_function(P, N), ccl_gdeclared(N, T0) ), !, T = T0.   % `n::t' beside a local t (1.6.193)
%% A QUALIFIED NAME NAMES NO LOCAL (1.6.196; [basic.lookup.qual]/1): `int f = 1; auto p = n::f;' and `auto a = n::arr;' beside a local
%% arr gave the auto the local's type in the reader, and the initializer was refused for it; the type is not known there, and
%% the desugaring deduces it, where the namespaces' names are. A class's data member that a method's body names by its class
%% stands in a frame of its own ('$ccl_cls_frame'), and keeps its type
ccl_type_of(scoped(_, N), T) :- ccl_lang(cpp), atom(N), nb_getval('$ccl_scope', Fs), ccl_frame_with(Fs, N, _), \+ ( nb_current('$ccl_cls_frame', f(Cs)), memberchk(N, Cs) ), !, T = unknown.
%% ... an enumerator's by the enumeration that names it (1.6.218): two scoped enumerations of one enumerator, `Z::q' and `Y::q', were both the first's, so that `auto z = Y::q;' was refused
ccl_type_of(scoped(P, N), T) :- ccl_lang(cpp), atom(N), is_list(P), last(P, Tag), atom(Tag), Tag \== global, catch(ccl_tag(Tag, Es), _, fail), is_list(Es), memberchk(enumerator(N, _), Es), \+ ccl_ns_declares(P, N), !, ccl_enum_named_type(Tag, T).   % (a namespace's own name, `n::t' beside another namespace's `enum class n', is no enumerator)
ccl_type_of(scoped([P0, P1|Ps], N), T) :- ccl_lang(cpp), atom(N), last([P0, P1|Ps], Tag), atom(Tag), ccl_enumerator_tag(N, Tag2), Tag2 \== Tag, ccl_scoped_enum(Tag2), \+ catch(ccl_typedef_of(Tag, _), _, fail), !, T = unknown.   % ... a class's enumeration, `S::In::red', which the read knows not by this name
ccl_type_of(scoped(P, N), T) :- ccl_lang(cpp), atom(N), catch(ccl_gdeclared(N, _), _, fail), catch(( cpp_scope_class(P, C), cpp_static_member(C, N, K) ), _, fail), catch(ccl_gdeclared(K, _), _, fail), !, ccl_type_of(id(K), T).   % a class's static member beside an object of its bare name, a namespace's among them (1.6.294): `K::a' of an `int a[3]' had the type of `namespace n { extern int a[]; }'
ccl_type_of(scoped(_, N), T) :- !, ccl_type_of(id(N), T).
ccl_type_of(ccast(_, T0, _), T) :- !, ccl_unref(T0, T).   % a C++ cast to a REFERENCE type names the object, as every other lvalue does: `const_cast<value_type &>(*p)' has the value's type here (deduction took the reference as the argument's type and addressof's `_Tp &' became a reference to a reference)
ccl_type_of(new(T, _), ptr([], T)) :- !.
ccl_type_of(new_brace(T, _), ptr([], T)) :- !.
ccl_type_of(new_default(T), ptr([], T)) :- !.
ccl_type_of(new_at(_, N), T) :- !, ccl_type_of(N, T).                              % placement new: the type the plain one has
ccl_type_of(new_array(T, _), ptr([], T)) :- !.
ccl_type_of(new_array_init(T, _, _), ptr([], T)) :- !.
ccl_type_of(delete(_), base([], [void])) :- !.
ccl_type_of(delete_array(_), base([], [void])) :- !.
ccl_type_of(global(E), T) :- !, ccl_type_of(E, T).                                 % `::new', `::delete' (0.202): the form they mark
ccl_type_of(coro_size, base([], [unsigned, long])) :- !.                         % a coroutine state's size and block (0.202)
ccl_type_of(coro_mem, ptr([], base([], [void]))) :- !.
ccl_type_of(alloc(_, T, _), ptr([], T)) :- !.                                      % an allocation function's block, of the type it is made for (0.202)
ccl_type_of(dealloc(_, _, _), base([], [void])) :- !.
ccl_type_of(label_addr(_, _), ptr([], base([], [void]))) :- !.   % GNU's address of a label, a `void *' (1.6.79)
ccl_type_of(addr(id(N)), ptr([], ptr([], E))) :- atom(N), ccl_lang(cpp), ccl_arr_param(N), ccl_type_of(id(N), T), catch(ccl_resolve_type(T, arr(_, E)), _, fail), !.   % the address of a parameter declared as an array is a pointer to the pointer that it is ([dcl.fct]/5; 1.6.218): `int **p = &a;' of `int a[8]' was refused, `an rvalue of type 'int (*)[8]''
ccl_type_of('$narrow_checked'(_, E), T) :- !, ccl_type_of(E, T).   % a braced item as the desugaring marks it (1.6.214)
ccl_type_of(addr(E), T) :- !, ( ccl_literal_type(E, ET) -> true ; ccl_type_of(E, ET) ), ( ET == unknown -> T = unknown ; T = ptr([], ET) ).
ccl_type_of(neg(E), T) :- ccl_type_of(E, ET), ccl_is_complex(ET), !, T = ET.
ccl_type_of(pos(E), T) :- ccl_type_of(E, ET), ccl_is_complex(ET), !, T = ET.   % `+z' is the complex itself (6.5.3.3/2; 0.194): <tgmath.h> types its argument by `__typeof__ (+(expr))'
ccl_type_of(real_part(E), T) :- !, ccl_type_of(E, ET), ( ccl_is_complex(ET) -> ccl_complex_real(ET, T) ; ccl_is_arith(ET) -> T = ET ; T = unknown ).   % GNU's `__real__ z', `__imag__ z' (0.100)
ccl_type_of(imag_part(E), T) :- !, ccl_type_of(E, ET), ( ccl_is_complex(ET) -> ccl_complex_real(ET, T) ; ccl_is_arith(ET) -> T = ET ; T = unknown ).
ccl_type_of(neg(E), T) :- !, ccl_operand_type(E, ET), ccl_promoted_or_unknown(ET, T).
ccl_type_of(pos(E), T) :- !, ccl_operand_type(E, ET), ccl_promoted_or_unknown(ET, T).
ccl_type_of(bitnot(E), T) :- !, ccl_operand_type(E, ET), ( ccl_is_complex(ET) -> T = ET ; ccl_promoted_or_unknown(ET, T) ).   % GNU's conjugate of a complex (1.6.196)
ccl_type_of(not(E), T) :- nb_current('$ccl_vecs', yes), ccl_type_of(E, ET), ET \== unknown, ccl_unref(ET, ET1), ccl_vector_parts(ET1, K, _, _), ( K == ext -> true ; ccl_lang(cpp) ), !, ccl_vector_mask(ET1, T).   % clang's ext vectors in C (1.6.196): `!v', `v && w' and `m ? v : w' lane by lane
ccl_type_of(not(_), T) :- !, ccl_truth_type(T).
ccl_type_of(preinc(E), T) :- !, ccl_type_of(E, T).
ccl_type_of(predec(E), T) :- !, ccl_type_of(E, T).
ccl_type_of(postinc(E), T) :- !, ccl_type_of(E, T).
ccl_type_of(postdec(E), T) :- !, ccl_type_of(E, T).
ccl_type_of(sizeof(_), T) :- !, ccl_size_type(T).
ccl_type_of(sizeof_type(_), T) :- !, ccl_size_type(T).
ccl_type_of(offsetof(_, _), T) :- !, ccl_size_type(T).
ccl_type_of(noexcept_expr(_), base([], [bool])) :- !.
ccl_type_of(rtti(_), base([const], [typedef(type_info)])) :- !.          % a type_info object (0.108)
ccl_type_of(rtti_dyn(_), base([const], [typedef(type_info)])) :- !.
ccl_type_of(dyncast(_, _, _, T), T) :- !.
ccl_type_of(eh_alloc(_), ptr([], base([], [void]))) :- !.
ccl_type_of(eh_throw(_, _, _), base([], [void])) :- !.
ccl_type_of(eh_rethrow, base([], [void])) :- !.
ccl_type_of(eh_terminate, base([], [void])) :- !.
ccl_type_of(throw(_), base([], [void])) :- !.
ccl_type_of(dyncast_ref(_, _, _, T), T) :- !.
ccl_type_of(va_arg(_, T0), T) :- !, T = T0.
ccl_type_of(alignof_type(_), T) :- !, ccl_size_type(T).
ccl_type_of(alignof_expr(_), T) :- !, ccl_size_type(T).
ccl_type_of(cast(memptr(C, Q0, T), _), memptr(C, Q, T)) :- select(mname(_), Q0, Q), !.   % the member that a template's argument names is no part of the type (1.6.196, cpp_member_targ/2)
ccl_type_of(cast(base([], [long, int]), E), T) :- E == long(0), !, T = base([], [long]).   % ccl_gnu_null/1's
ccl_type_of(cast(T, _), T) :- !.
ccl_type_of('$gtype'(T), T) :- !.   % _Generic's control by a type's name (1.6.286)
ccl_type_of(move(E), T) :- !, ccl_type_of(E, T).
ccl_type_of(compound_lit(T, _), T) :- !.
ccl_type_of('$mv'(E), T) :- !, ccl_type_of(E, T).   % a member of one (1.6.214, ccl_itmp_member/3)
ccl_type_of('$itmp'(T, _), T) :- !.   % a value of an instance in the temporary that the reader gives it (1.6.214, ccl_inst_address/3)
ccl_type_of('$item_set'(_, V), T) :- !, ccl_type_of(V, T).
ccl_type_of('$init'(E), T) :- !, ccl_type_of(E, T).
ccl_type_of(assign(_, L, _), T) :- !, ccl_type_of(L, T).
ccl_type_of(comma(_, B), T) :- !, ccl_type_of(B, T0), ( ccl_lang(c), catch(ccl_resolve_type(T0, arr(_, _)), _, fail) -> ccl_decay(T0, T) ; T = T0 ).   % C's comma is no lvalue, so an array decays there (1.6.196; C17 6.3.2.1/3): `sizeof(i, a)' over `int a[3]' is 8, a pointer's; C++'s is the array's 12
ccl_type_of(cond(C, A, B), T) :- nb_current('$ccl_vecs', yes), ccl_type_of(C, CT), CT \== unknown, ccl_unref(CT, CT1), ccl_vector_parts(CT1, K, _, _), ( K == ext -> true ; ccl_lang(cpp) ), !, ccl_type_of(call(id('__builtin_ccl_select'), [C, A, B]), T).
ccl_type_of(cond(_, A, B), T) :- !, ( ccl_lang(c) -> ccl_operand_type(A, AT), ccl_operand_type(B, BT) ; ccl_type_of(A, AT), ccl_type_of(B, BT) ), ( AT == BT, ccl_one_arith(AT) -> T = AT ; ccl_cond_type(A, B, AT, BT, T) ).
ccl_type_of(stmt_expr(block(Is)), T) :- !,            % its declarations are in scope for its last expression
    ccl_scope_push, ccl_note_items(Is),
    ( append(_, [expr(_, E)], Is) -> ccl_type_of(E, T) ; T = base([], [void]) ),
    ccl_scope_pop.
ccl_type_of(bin(Op, A, B), T) :- nb_current('$ccl_vecs', yes), memberchk(Op, ['&&', '||']), ( ccl_type_of(A, VT0), VT0 \== unknown, ccl_vector_type(VT0) -> VT = VT0 ; ccl_type_of(B, VT), VT \== unknown, ccl_vector_type(VT) ), ccl_vector_parts(VT, VK, _, _), ( VK == ext -> true ; ccl_lang(cpp) ), !, ccl_vector_mask(VT, T).
ccl_type_of(bin(Op, _, _), T) :- memberchk(Op, ['&&', '||']), !, ccl_truth_type(T).   % its operands' types say nothing of it (1.6.196)
ccl_type_of(bin(Op, A, B), T) :- !,
    ccl_operand_type(A, AT), ccl_operand_type(B, BT),
    (   AT == BT, ccl_one_arith(AT), \+ memberchk(Op, ['<', '>', '<=', '>=', '==', '!=', '<=>']) -> T = AT
    ;   Op == '<=>', ccl_lang(cpp) -> T = unknown   % <compare>'s category, which the desugaring makes ([expr.spaceship]/7; 0.186): two doubles were a double, and `auto p = 1.0 <=> 2.0;' a double the ordering was converted to
    ;   memberchk(Op, ['<', '>', '<=', '>=', '==', '!=']), ( ccl_vector_type(AT) -> VT = AT ; ccl_vector_type(BT) -> VT = BT ) -> ccl_vector_mask(VT, T)   % a vector comparison: the mask vector (0.162)
    ;   memberchk(Op, ['<', '>', '<=', '>=', '==', '!=']) -> ( ccl_lang(cpp), ( ccl_class_operand(AT) ; ccl_class_operand(BT) ; ccl_unsettled_type(AT) ; ccl_unsettled_type(BT) ) -> T = unknown ; ccl_truth_type(T) )   % a CLASS operand: the operator the desugaring chooses decides (its declared result), never the built-in's; an UNSETTLED one, the desugaring's types (0.162)
    ;   ( ccl_vector_type(AT) -> VT = AT ; ccl_vector_type(BT) -> VT = BT ) -> ccl_strip_quals(VT, T)   % vector arithmetic, a scalar operand made a vector of it (0.162)
    ;   memberchk(Op, ['<<', '>>']) -> ccl_promoted_or_unknown(AT, T)
    ;   memberchk(Op, ['+', '-']), ccl_is_pointer(AT), ccl_is_pointer(BT) -> T = base([], [long])
    ;   memberchk(Op, ['+', '-']), ( ccl_is_pointer(AT), ( BT = base(_, [auto]) ; ccl_unsettled_type(BT) ) ; ccl_is_pointer(BT), ( AT = base(_, [auto]) ; ccl_unsettled_type(AT) ) ) -> T = unknown   % ... AND AN OPERAND OF A TYPE NOT SETTLED NONE, an `auto' result the table holds still (1.6.107, found by 1.6.109's net): `l - self(f)' was the left pointer's type
    ;   ccl_lang(cpp), ( ccl_class_operand(AT) ; ccl_class_operand(BT) ; AT == unknown, Op == '+', ccl_is_pointer(BT) ) -> T = unknown   % a class beside a pointer (1.6.287): the operator that the desugaring chooses decides; `B("app: " + m)' in a constructor's initializers took B's constructor of a `const char *', a valid program refused
    ;   memberchk(Op, ['+', '-']), ccl_is_pointer(AT) -> ccl_decay(AT, T)
    ;   Op == '+', ccl_is_pointer(BT) -> ccl_decay(BT, T)
    ;   memberchk(Op, ['+', '-', '*', '/']), ( ccl_is_complex(AT) ; ccl_is_complex(BT) ) -> ccl_complex_usual(AT, BT, T)   % complex arithmetic (0.100)
    ;   ccl_is_arith(AT), ccl_is_arith(BT) -> ccl_usual(AT, BT, T)
    ;   T = unknown ).
ccl_type_of(_, unknown).
%% TWO OPERANDS OF ONE PLAIN TYPE THAT PROMOTES TO ITSELF GIVE THAT TYPE (1.6.196; C17 6.3.1.8/1): what the roads of a conditional
%% and of an operator come to for an int beside an int, answered before them. The type of a chain is asked at each of its levels
%% by the check and by the lowering, so a chain of 40 conditionals asked 4,760 types, each through all the roads
ccl_one_arith(base([], S)) :- memberchk(S, [[int], [long], [double], [unsigned, long], [unsigned]]).
%% A BIT-FIELD AS AN OPERAND IS OF THE TYPE THAT ITS WIDTH PROMOTES IT TO (1.6.286; C17 6.3.1.1/2, [conv.prom]/5; ir_bf_promote/7 has its value): `sizeof(+s.b)' of an
%% `unsigned long b : 5' was 8 where clang gives 4, and `_Generic(s.u - 1, int: 1, unsigned: 2)' of an `unsigned u : 3' chose the unsigned int's, with no word. Through
%% parentheses, a comma, an assignment and a step before it, as clang's getSourceBitField goes
ccl_operand_type(E, T) :- ccl_type_of(E, T0), ( compound(E), ccl_bf_source(E, P), T0 \== unknown, catch(( cpp_bitfield_width(P, W), integer(W), W =< 32, ccl_resolve_type(T0, R), ccl_is_integer(R), \+ ir_bitint_type(R), \+ ir_scoped_enum_type(R) ), _, fail) -> ( W =:= 32, \+ ir_signed(R) -> T = base([], [unsigned, int]) ; T = base([], [int]) ) ; T = T0 ).
ccl_bf_source(E, P) :- compound(E), ( ( E = member(_, _) ; E = arrow(_, _) ) -> P = E ; ( E = paren(A) ; E = comma(_, A) ; E = assign(_, A, _) ; E = preinc(A) ; E = predec(A) ) -> ccl_bf_source(A, P) ).
%% a conditional's type by its arms' types
ccl_cond_type(A, B, AT0, BT0, T) :- ccl_lang(cpp), ccl_cond_cv(A, B, AT0, BT0, T), !.
ccl_cond_type(A, B, AT0, BT0, T) :- ccl_cond_decay(AT0, BT0, AT, BT),
    (   ccl_lang(c), ( ccl_void_typed(AT) ; ccl_void_typed(BT) ) -> T = base([], [void])   % C: ONE VOID ARM MAKES IT VOID, GNU's, as clang has it (1.6.14)
    ;   ccl_throw_arm(A), \+ ccl_throw_arm(B) -> T = BT   % C++: A THROW ARM TAKES THE OTHER'S TYPE ([expr.cond]/2.1; 1.6.14): a lambda's `return v ? throw 1 : v + 1;' deduced void; a third arm's is the last line's, the second arm's
    ;   ccl_is_arith(AT), ccl_is_arith(BT) -> ccl_cond_arith(AT, BT, T)
    ;   ccl_complex_arms(AT, BT) -> ccl_complex_usual(AT, BT, T)   % a complex arm beside a real one, whichever is first (1.6.196): `c ? 1.0 : z' was a double, and the imaginary part was lost
    ;   A == nullptr -> T = BT          % a null pointer constant takes the OTHER arm's type ([expr.cond]), unknown included: typed `void *' by its
    ;   ccl_nullptr_type(AT), \+ ccl_nullptr_type(BT) -> T = BT   % ... and a value of `std::nullptr_t' that is no literal (0.206)
    ;   ccl_nullptr_type(BT), \+ ccl_nullptr_type(AT) -> T = AT
    ;   B == nullptr -> T = AT          % nullptr while the other arm was still unknown, `__nbc > 0 ? allocate(...) : nullptr' chose unique_ptr's `reset(nullptr_t)' and dropped the buckets
    ;   ccl_null_constant(A), ccl_is_pointer(BT) -> T = BT      % `c ? 0 : p': the literal zero is a null pointer constant and takes the pointer's type ([expr.cond]/7), where the arm `0' made it an int (0.117): libc++'s `deque::begin()' passes `__map_.empty() ? 0 : *__mp + __start_ % __block_size' to an iterator taking a pointer, and no constructor fit
    ;   ccl_null_constant(B), ccl_is_pointer(AT) -> T = AT
    ;   ccl_void_null(A), ccl_is_pointer(BT) -> T = BT          % C's `(void *) 0' is a null pointer constant too (6.3.2.3/3; 0.194)
    ;   ccl_void_null(B), ccl_is_pointer(AT) -> T = AT
    ;   ccl_void_ptr_quals(AT, QA), ccl_is_pointer(BT) -> ccl_pointee_quals(BT, QB), ccl_cv_union(QA, QB, Q), T = ptr([], base(Q, [void]))   % a pointer to void and another: a pointer to void, qualified by both (6.5.15/6, [expr.cond]/7.3; 0.194)
    ;   ccl_void_ptr_quals(BT, QB), ccl_is_pointer(AT) -> ccl_pointee_quals(AT, QA), ccl_cv_union(QA, QB, Q), T = ptr([], base(Q, [void]))
    ;   \+ ccl_lang(cpp), ccl_is_integer(AT), ccl_is_pointer(BT) -> T = BT   % C: AN INTEGER BESIDE A POINTER IS THE POINTER (1.6.114; GNU's, as clang has it, -Wconditional-type-mismatch)
    ;   ccl_cond_pointers(AT, BT, T0) -> T = T0   % C's two object pointers (0.219, below)
    ;   nb_current('$ccl_vecs', yes), BT \== unknown, ccl_vector_type(BT), \+ ( AT \== unknown, ccl_vector_type(AT) ) -> T = BT   % a value for the lanes beside a vector (1.6.196)
    ;   AT \== unknown -> T = AT ; T = BT ).
%% C++'S CONDITIONAL OF TWO PLACES OF ONE TYPE, OF WHICH ONE IS CONST OR VOLATILE, IS A PLACE OF BOTH'S QUALIFIERS ([expr.cond]/4.1; 1.6.247): `f(c ? s : cs)' over a
%% `const S cs' was `f(S &)', which wrote the const object, with no word, and `auto &r = c ? i : ci;' was refused
ccl_cond_cv(A, B, AT0, BT0, base(Q, S)) :- ccl_unref(AT0, base(QA, S)), ccl_unref(BT0, base(QB, S1)), S == S1, is_list(QA), is_list(QB), ccl_cv_union(QA, QB, Q), Q \== [], ccl_cond_place(A), ccl_cond_place(B).
ccl_cond_place(X) :- ( X = member(_, _) ; X = arrow(_, _) ; X = deref(_) ; X = index(_, _) ), !.   % (the read, which types an `auto &', has no tables of the desugaring yet)
ccl_cond_place(X) :- catch(cpp_lvalue(X), _, fail).
%% clang's `__builtin_LINE()' and `__builtin_COLUMN()' are an `unsigned int', its `__builtin_FILE()', `__builtin_FILE_NAME()' and
%% `__builtin_FUNCTION()' a `const char *' (0.201; the desugaring's cpp_srcloc_value/3, the lowering's ir_call/4)
ccl_srcloc_builtin_type(B, base([], [unsigned])) :- memberchk(B, ['__builtin_LINE', '__builtin_COLUMN']), !.
ccl_srcloc_builtin_type(B, ptr([], base([const], [char]))) :- memberchk(B, ['__builtin_FILE', '__builtin_FILE_NAME', '__builtin_FUNCTION']).
ccl_literal_quals(Q) :- ( ccl_lang(cpp) -> Q = [const] ; Q = [] ).
%% THE ARMS OF A CONDITIONAL DECAY (C17 6.5.15/3 by 6.3.2.1/3 and /4, [expr.cond]/7; 0.294): an array arm is a pointer to
%% its first element and a function arm a pointer to it -- but in C++ two arms of one type are of that type ([expr.cond]/4
%% and /6: `c ? a : b' over two `char[8]' is an lvalue `char[8]'). An array arm's own type was the conditional's: `c ? buf
%% : "none"' and `c ? 0 : buf' over `char buf[8]' were the array, and `sizeof' of one its bytes. The lowering takes the
%% value, each arm decayed (ir_expr_/4)
ccl_cond_decay(AT, BT, AT, BT) :- ccl_lang(cpp), AT == BT, !.
ccl_cond_decay(AT0, BT0, AT, BT) :- ccl_arm_decay(AT0, AT), ccl_arm_decay(BT0, BT).
ccl_arm_decay(T0, T) :- ( catch(ccl_decay(T0, T1), _, fail) -> T = T1 ; T = T0 ).
%% C'S CONDITIONAL OF TWO OBJECT POINTERS (0.219; C17 6.5.15/6): to differently qualified versions of one type, a pointer to
%% the type qualified by both arms; to incompatible types, a constraint violation (6.5.15/3) that clang and GCC type as a
%% plain `void *', with a warning ("pointer type mismatch"). It took the first arm's type, so `_Generic(c ? p : q, void *: 1,
%% default: 0)' over an `int *' and a `float *' chose the default where both compilers choose `void *'. Arms of one type, and
%% C++ ([expr.cond]/7, the desugaring's), go on as before
%% ... AND C++'S, THE COMPOSITE POINTER TYPE (1.6.214; [expr.type]/3.4 and 3.6): `c ? &i : &ci' over a `const int ci' was an `int *', and `c ? &d : &b' of
%% a class derived from B its first arm's
ccl_cond_pointers(AT, BT, T) :- ccl_lang(cpp), !, nb_current('$cpp_in_lib', no), catch(( ccl_resolve_type(AT, ptr(_, PA0)), ccl_resolve_type(BT, ptr(_, PB0)), ccl_resolve_type(PA0, PA), ccl_resolve_type(PB0, PB) ), _, fail), PA = base(_, _), PB = base(_, _),
    ccl_pointee_quals(AT, QA), ccl_pointee_quals(BT, QB), ccl_cv_union(QA, QB, Q), ccl_strip_quals(PA0, UA), ccl_strip_quals(PB0, UB),
    ( ccl_type_canon(UA, K), ccl_type_canon(UB, K) -> U = UA ; cpp_class_of_type(PA, CA), cpp_class_of_type(PB, CB), ( cpp_derives(CA, CB) -> U = UB ; cpp_derives(CB, CA) -> U = UA ) ), ccl_add_quals(Q, U, P), T = ptr([], P).
ccl_cond_pointers(AT, BT, T) :- \+ ccl_lang(cpp), catch(ccl_resolve_type(AT, ptr(_, PA0)), _, fail), catch(ccl_resolve_type(BT, ptr(_, PB0)), _, fail),
    catch(ccl_resolve_type(PA0, PA), _, fail), catch(ccl_resolve_type(PB0, PB), _, fail), PA \= fn(_, _, _), PB \= fn(_, _, _), PA \== unknown, PB \== unknown,
    ccl_strip_quals(PA, UA), ccl_strip_quals(PB, UB), ccl_type_canon(UA, KA), ccl_type_canon(UB, KB),
    (   KA == KB -> ccl_pointee_quals(AT, QA), ccl_pointee_quals(BT, QB), ccl_cv_union(QA, QB, Q), \+ ( msort(QA, Q1), msort(Q, Q1) ), ccl_add_quals(Q, UA, P), T = ptr([], P)
    ;   KA = arr(NA, _), KB = arr(_, _), ccl_canon_compat(KA, KB)   % two arrays, one of a bound that is not known or the run time has: the composite type, the known bound's (1.6.196; C17 6.2.7/3)
    ->  ccl_pointee_quals(AT, QA), ccl_pointee_quals(BT, QB), ccl_cv_union(QA, QB, Q), ( integer(NA) -> UC = UA ; UC = UB ), ccl_add_quals(Q, UC, P), T = ptr([], P)
    ;   T = ptr([], base([], [void])) ).
%% C's NULL POINTER CONSTANT CAST TO `void *' (6.3.2.3/3; 0.194): `(void *) E' with E an integer constant 0, or such a cast
%% itself, as clang reads it (the pointee void, unqualified). glibc's <tgmath.h> chooses a type by `__typeof__ (0 ? (T *) 0 :
%% (void *) (E))': T's where E is 0, and `void *' else (the rule beside it)
ccl_void_null(cast(T, E)) :- \+ ccl_lang(cpp), ccl_void_ptr_quals(T, []), ( ccl_void_null(E) -> true ; catch(ccl_const_eval(E, V), _, fail), V == 0 ), !.
ccl_void_ptr_quals(T, Q) :- catch(ccl_resolve_type(T, ptr(_, P)), _, fail), once(ccl_resolve_type(P, base(Q, [void]))), !.
ccl_pointee_quals(T, Q) :- ( catch(ccl_resolve_type(T, ptr(_, P)), _, fail), once(ccl_resolve_type(P, base(Q0, _))) -> Q = Q0 ; Q = [] ).
ccl_cv_union(QA, QB, Q) :- findall(X, ( member(X, [const, volatile]), ( memberchk(X, QA) -> true ; memberchk(X, QB) ) ), Q0), ( ( member(gattr(as(N)), QA) ; member(gattr(as(N)), QB) ) -> append(Q0, [gattr(as(N))], Q) ; Q = Q0 ).   % ... and clang's address space of either (1.6.196)
%% the vector reductions ccl_type_of/2 types (0.162): each answers its vector's element
ccl_vec_reduce('__builtin_reduce_add', add).
ccl_vec_reduce('__builtin_reduce_mul', mul).
ccl_vec_reduce('__builtin_reduce_and', and).
ccl_vec_reduce('__builtin_reduce_or', or).
ccl_vec_reduce('__builtin_reduce_xor', xor).
ccl_vec_reduce('__builtin_reduce_max', max).
ccl_vec_reduce('__builtin_reduce_min', min).
%% ... and a value past 64 bits, which only a fold makes (a 128-bit type's constant: libc++'s numeric_limits<__int128>), the
%% first of __int128 and unsigned __int128 that holds it (0.129: it was an unsigned long, lowered as an i64 and cut to its low
%% half); a negative value is a long where it fits one (it was an unsigned long)
ccl_big_type(A, T) :-
    (   ccl_big_fits(A, '-9223372036854775808', '9223372036854775807') -> T = base([], [long])
    ;   ccl_big_fits(A, 0, '18446744073709551615') -> T = base([], [unsigned, long])
    ;   ccl_big_fits(A, '-170141183460469231731687303715884105728', '170141183460469231731687303715884105727') -> T = base([], ['__int128'])
    ;   T = base([], [unsigned, '__int128']) ).
ccl_big_fits(A, Lo, Hi) :- ccl_big_bound(Lo, L), ccl_big_bound(Hi, H), ccl_w_cmp(big(A), L, O1), O1 \== (<), ccl_w_cmp(big(A), H, O2), O2 \== (>).
ccl_big_bound(B, V) :- ( integer(B) -> V = B ; V = big(B) ).
ccl_wb_width(big(A), W) :- !, ccl_wide(big(A), w(_, M)), ccl_mag_bits_be(M, Bits), length(Bits, W).   % a literal past 64 bits (1.6.286): `0xfffffffffffffffffuwb' stopped the compiler with an error of its own
ccl_wb_width(N, W) :- ( N =:= 0 -> W = 1 ; W is msb(N) + 1 ).
ccl_float_builtin_type('__builtin_inf', base([], [double])).      ccl_float_builtin_type('__builtin_huge_val', base([], [double])).
ccl_float_builtin_type('__builtin_inff', base([], [float])).      ccl_float_builtin_type('__builtin_huge_valf', base([], [float])).
ccl_float_builtin_type('__builtin_nan', base([], [double])).      ccl_float_builtin_type('__builtin_nanf', base([], [float])).    % the imaginary literal (0.101)
ccl_float_builtin_type('__builtin_infl', base([], [long, double])).  ccl_float_builtin_type('__builtin_huge_vall', base([], [long, double])).   % the long double forms (0.194: only the lowering typed them)
ccl_float_builtin_type('__builtin_nanl', base([], [long, double])).
ccl_float_builtin_type('__builtin_nans', base([], [double])).     ccl_float_builtin_type('__builtin_nansf', base([], [float])).   % C23's signaling NaNs, FLT_SNAN and kin (0.194)
ccl_float_builtin_type('__builtin_nansl', base([], [long, double])).
ccl_float_builtin_type('__builtin_flt_rounds', base([], [int])).   % FLT_ROUNDS, the current rounding direction (0.194)
%% a string literal is an ARRAY whose bytes `sizeof' counts (6.5.3.4, [expr.sizeof]; 0.103): the narrow one its codes
%% and the NUL, a wide one a code point per element (the body is UTF-8 bytes, ccl_utf8_count), `wchar_t' and
%% `char32_t' four bytes each, `char16_t' two -- the type stays the pointer it decays to everywhere else
ccl_literal_bytes(comma(_, B), N) :- !, ccl_lang(cpp), ccl_literal_bytes(B, N).   % C++'s comma is the literal still (1.6.196)
ccl_literal_bytes(E, N) :- ccl_literal_count(E, C, W), N is C * W.
%% ... its characters with the null one, and the bytes of each
ccl_literal_count(str(S), N, 1) :- length(S, L), N is L + 1.
ccl_literal_count(u8str(S), N, 1) :- length(S, L), N is L + 1.
ccl_literal_count(wstr(S), N, 4) :- ccl_utf8_count(S, K), N is K + 1.
ccl_literal_count(u32str(S), N, 4) :- ccl_utf8_count(S, K), N is K + 1.
ccl_literal_count(u16str(S), N, 2) :- ccl_utf16_count(S, K), N is K + 1.   % UTF-16 units, a code point past U+FFFF two (0.112)
ccl_literal_count(id(N), C, 1) :- ccl_own_name_codes(N, S), length(S, L), C is L + 1.
%% ITS ARRAY'S TYPE (1.6.218; C17 6.4.5/6), which the operands of `&' and of `typeof' keep: `&"abc"' is a pointer to an array of
%% four characters, and `__typeof__("abc") x' an array of four. The first was a pointer to a pointer and refused, the second a
%% pointer. The function's own name is such an array of const (6.4.2.2): `sizeof __func__' was 8, a pointer's, with no word
ccl_literal_type(E, arr(int(N), ET)) :- ccl_literal_count(E, N, _), once(ccl_type_of(E, PT)), ( PT = ptr(_, ET) -> true ; PT = arr(_, ET) ).
%% the text of the own name N of the function that is read or lowered now: C's frame of the body holds what the definition wrote
%% (ccl_own_name_enter/4), the lowering its own ('$ir_fsig'); C++'s name is a literal once the desugaring has walked it (cpp_fsig_literal/2)
ccl_own_name_codes(N, S) :- ccl_lang(c), atom(N), ccl_func_name(N), ( ccl_fr_find('$ccl_scope', '$fnn'(fn), Sig) -> true ; nb_current('$ir_fn', F0), F0 \== file, nb_current('$ir_fsig', Sig) ),
    ( N == '__PRETTY_FUNCTION__', catch(ir_c_pretty(Sig, T0), _, fail) -> T = T0 ; Sig = c(_, F1, _, _), atom(F1), ccl_ovl_written(F1, F2), ccl_name_shown(F2, T) ), !, ccl_atom_bytes(T, S).
ccl_coro_builtin_type('__builtin_coro_frame', ptr([], base([], [void]))).
ccl_coro_builtin_type('__builtin_coro_noop', ptr([], base([], [void]))).
ccl_coro_builtin_type('__builtin_coro_promise', ptr([], base([], [void]))).
ccl_coro_builtin_type('__builtin_coro_resume', base([], [void])).
ccl_coro_builtin_type('__builtin_coro_destroy', base([], [void])).
ccl_coro_builtin_type('__builtin_coro_done', base([], [bool])).
ccl_own_object(base(Q, S), base(Q1, S)) :- is_list(Q), memberchk(own, Q), !, subtract(Q, [own], Q1).
ccl_own_object(T, T).
ccl_unref(ref(_, T), T) :- !.
ccl_unref(rref(_, T), T) :- !.
ccl_unref(T, T).
%% THE TYPE OF A COMPARISON, `!', `&&' AND `||': an int in C (6.5.8/6, 6.5.9/3, 6.5.13/3, 6.5.3.3/5), a BOOL in C++
%% ([expr.rel]/1, [expr.eq]/1, [expr.log.and]/1, [expr.unary.op]/9; 0.127). It was an int in both: `decltype(x < y)',
%% `auto b = x < y' (sizeof 4), `std::cout << std::boolalpha << (x < y)' (`1') and `f(x < y)' beside `f(int)' and
%% `f(bool)' (the int overload) all said so. The lowering makes the value the type says (ir_truth/4).
ccl_truth_type(T) :- ( ccl_lang(cpp) -> T = base([], [bool]) ; T = base([], [int]) ).
ccl_class_operand(T) :- T \== unknown, ccl_resolve_type(T, base(_, [S])), compound(S), ( S = struct(_, _) ; S = class(_, _, _, _) ; S = union(_, _) ), !.
%% a type the tables leave raw, a template-id or a qualified name (0.162): an alias template's instance may name a
%% vector, whose comparison is a mask -- `auto eq = l == r;' over `simd<int, 4>' was a bool at the read
ccl_unsettled_type(T) :- T \== unknown, ccl_resolve_type(T, base(_, [typedef(X)])), compound(X), !.
%% an enumerator's type: its enum in C++ where the table names a named enum still in the tag table, else an int
%% (C's, and an unnamed enum's)
ccl_enumerator_type(N, T) :- ccl_enumerator_tag(N, Tag), ccl_enum_named_type(Tag, T), !.   % best, of C: an enum one of whose values an int holds not types every enumerator by the enum (C23 6.7.2.2, clang in C17 too; 1.6.110); named, C++'s; fixed, C23 (6.7.2.2/15; 0.194): an enumerator of an enum with a FIXED underlying type is of the enum's type, its size the base's -- `sizeof(Y)' of `enum Big : unsigned long long' was an int's 4; at every level of C since 1.6.84, as clang reads the fixed type
ccl_enumerator_type(N, T) :- atom(N), ccl_en_find('$tb'(N), T0), !, T = T0.   % (ccl_enum_anon_base/3)
ccl_enumerator_type(N, T) :- ccl_en_find(N, V), ccl_wide_enum_value(V), !, ( \+ ccl_lang(cpp), ccl_enumerator_tag(N, Tag), catch(ccl_tag(Tag, Ms), _, fail), is_list(Ms), ccl_enum_best(Ms, U) -> T = U ; V = big(A) -> ccl_big_type(A, T) ; T = base([], [long]) ).   % C's of its enum's type that holds every value (1.6.109)   % a value no int holds is typed as a literal of it (0.160), as the lowering spells it
ccl_enumerator_type(_, base([], [int])).
%% ... told once a tag (1.6.196): the enum's list was copied, and each of its values looked up, at each question of one enumerator's type
%% ... the type of the enumerators of the enumeration Tag
ccl_enum_named_type(Tag, T) :- ccl_enum_kind(Tag, K), K \== other, ( K = best(U) -> T = U ; K == named -> T = base([], [typedef(Tag)]) ; ccl_tag(Tag, Ms), T = base([], [enum(Tag, Ms)]) ).
ccl_enum_kind(Tag, K) :- ccl_cached_named('$ccl_et:', Tag, K, ccl_enum_kind_(Tag, K)).
ccl_enum_kind_(Tag, K) :- ccl_lang(cpp), !, ( ccl_tag(Tag, Ms), Ms \== none -> K = named ; ccl_typedef_of(Tag, _) -> K = named ; K = other ).
ccl_enum_kind_(Tag, K) :- catch(ccl_tag(Tag, Ms), _, fail), ( Ms = [enum_base(B)|_], \+ ( B = base(BQ, _), memberchk(packed_enum, BQ) ) -> K = fixed ; is_list(Ms), \+ memberchk(enum_base(_), Ms), ccl_enum_past_int(Ms), ccl_enum_best(Ms, U) -> K = best(U) ), !.
ccl_enum_kind_(_, other).
ccl_enum_past_int(Ms) :- member(enumerator(N, _), Ms), catch(ccl_enum_value(N, X), _, fail), \+ ( integer(X), X >= -2147483648, X =< 2147483647 ), !.
ccl_c_int_enumerator(N, T) :- ccl_lang(c), T = base(_, [enum(_, Es)]), is_list(Es), memberchk(enumerator(N, _), Es), \+ memberchk(enum_base(_), Es), \+ ccl_enum_past_int(Es), !.   % C: the enumerator of an enum whose values fit an int is an int (1.6.110)
ccl_wide_enum_value(V) :- ( V = big(_) -> true ; integer(V), ( V > 2147483647 ; V < -2147483648 ) ).
%% THE CONDITIONAL OVER TWO ARMS OF ONE ARITHMETIC TYPE HAS THAT TYPE in C++ ([expr.cond]/7.1: the usual arithmetic
%% conversions only bring two DIFFERENT types to one; 0.127), where C converts them always (6.5.15/5): `std::cout <<
%% (c ? 'Y' : 'N')' printed 89, the char inserter passed over for the int one, and `c ? Red : Green' was no Color
ccl_cond_arith(AT, BT, T) :- ccl_lang(cpp), ccl_resolve_type(AT, base(_, SA)), ccl_resolve_type(BT, base(_, SB)),
    ccl_type_canon(base([], SA), K), ccl_type_canon(base([], SB), K), !, ( AT = base(_, S0) -> T = base([], S0) ; T = base([], SA) ).
ccl_cond_arith(AT, BT, T) :- ccl_usual(AT, BT, T).
%% a range-for over an array as the for it is: `for (T x : xs) S' is
%% `for (int i = 0; i < N; i++) { T x = xs[i]; S }', an `auto &' binding a
%% reference to the element; the check and the lowering both walk the for
ccl_for_each_as_for(for_each(L, var(N, T, none), Range, S),
                    for(L, decl(base([], [int]), [var(I, base([], [int]), int(0))]), bin('<', id(I), NE), postinc(id(I)),
                        block([declaration(L, none, ET, [var(N, T1, index(Range, id(I)))]), S]))) :-
    ccl_type_of(Range, RT), ccl_resolve_type(RT, arr(NE, ET)),
    ccl_gensym('$i', I), ccl_range_var_type(T, ET, T1).
ccl_range_var_type(base(_, [auto]), ET, ET) :- !.
ccl_range_var_type(ref(Q, base(_, [auto])), ET, ref(Q, ET)) :- !.
ccl_range_var_type(rref(Q, base(_, [auto])), ET, ref(Q, ET)) :- !.
ccl_range_var_type(ptr(Q, base(_, [auto])), ET, T) :- !, ( ccl_resolve_type(ET, ptr(_, _)) -> T = ET ; T = ptr(Q, ET) ).
ccl_range_var_type(T, _, T).
ccl_promoted_or_unknown(ET, T) :- ( ccl_is_integer(ET) -> ccl_promote(ET, T) ; ccl_is_float(ET) -> T = ET ; ccl_is_decimal(ET) -> T = ET ; ccl_vector_type(ET) -> T = ET ; T = unknown ).   % a vector's unary `-', `+', `~' and shifts are its own (0.162)
ccl_pow2_at_least(X, P0, P) :- ( P0 >= X -> P = P0 ; P1 is P0 * 2, ccl_pow2_at_least(X, P1, P) ).   % steadfast: asked with P bound it stops at the first power past X
%% an array decays to a pointer to its element, a function to a pointer to
%% itself; anything else keeps its name (a typedef stays a typedef)
%% the canonical form of a resolved type, for `_Generic' (the reader) -- every typedef resolved through the pointers,
%% arrays and functions, the specifiers sorted with `signed' dropped (but on a char), `int' dropped beside short or
%% long and supplied for a bare `unsigned', so `unsigned' and `unsigned int' are one type as C has them
ccl_type_canon(T, K) :- ccl_resolve_type(T, T1), ccl_type_canon_(T1, K).
%% C'S `_Bool' AND C23'S `bool' ARE ONE TYPE (1.6.218; C23 6.7.3.1/5): `_Generic(b, _Bool: 1, default: 0)' of a `bool b' was 0, and so were the values
%% of the overflow's, the lock's and the compare-and-swap's built-ins in every C, whose type the table has as `bool'
ccl_type_canon_(base(Q, ['_Bool']), K) :- !, ccl_type_canon_(base(Q, [bool]), K).
ccl_type_canon_(base(Q, S), base(Q1, K)) :- !, ccl_layout_free(Q, Q0), msort(Q0, Q1), msort(S, S1), ( memberchk(char, S1) -> S2 = S1 ; delete(S1, signed, S2) ),
    ( ( memberchk(short, S2) ; memberchk(long, S2) ) -> delete(S2, int, S3) ; S2 == [unsigned] -> S3 = [int, unsigned] ; S2 == [] -> S3 = [int] ; S3 = S2 ), ccl_canon_specs(S3, K).   % `signed' alone an int (1.6.24)
ccl_type_canon_(ptr(_, T), ptr(K)) :- !, ccl_type_canon(T, K).
ccl_type_canon_(arr(N, T), arr(V, K)) :- !, ( ccl_const_eval(N, V) -> true ; V = N ), ccl_type_canon(T, K).
ccl_type_canon_(fn(R, Ps, V), fn(RK, PKs, V)) :- !, ccl_type_canon(R, RK0), ( ccl_fn_convs(R, Ks) -> RK = conv(Ks, RK0) ; RK = RK0 ), findall(PK, ( member(P, Ps), ( P = param(PT, _) ; P = param(PT, _, _) ), ccl_type_canon(PT, PK0), ccl_canon_param(PK0, PK) ), PKs).   % ... C++'s parameter with a default argument among them, which was no parameter of the type (1.6.214)
ccl_type_canon_(T, T).
%% A FUNCTION TYPE'S PARAMETER OF ARRAY TYPE IS A POINTER, ITS OWN QUALIFIERS NO PART OF THE TYPE (1.6.214; C17 6.7.6.3/7, /8 and /15,
%% [dcl.fct]/5): `int (*p)(int *) = f;' over `int f(int x[3])', a member's, an argument's and an array of functions' item too, was
%% `incompatible function pointer types', a valid program refused in C and in C++
ccl_canon_param(arr(_, K), ptr(K)) :- !.
ccl_canon_param(base(Q, S), base(Q1, S)) :- !, subtract(Q, [const, volatile, register], Q1).
ccl_canon_param(K, K).
%% the qualifiers that say where an object lies, not what it is -- GCC's `packed' and `aligned', a typedef's `aligned', a place's
%% alignment (0.203) -- are no part of a type's identity: `_Generic(&p.i, int *: 1, default: 0)' over a packed member is 1, as clang has it
ccl_layout_free([], []).
ccl_layout_free([X|Xs], Ys) :- ( ( ccl_layout_q(X) ; ccl_fn_mark_q(X) ) -> Ys = Ys1 ; Ys = [X|Ys1] ), ccl_layout_free(Xs, Ys1).
ccl_layout_q(packed).
ccl_layout_q(thread_local).   % a thread's storage (1.6.214): `_Generic(&tl, int *: 1, default: 0)' of a `_Thread_local int tl' was 0
ccl_layout_q(aligned(_)).
ccl_layout_q(taligned(_)).
ccl_layout_q(ualign(_)).
%% ... nor a function's marks on its result (1.6.15; C17 6.7.4: `_Noreturn' is a function specifier, no part of the type): a
%% constructor's and a destructor's (1.6.8), and a function's that does not return -- `void (*f)(int) = exit;' takes glibc's exit
ccl_fn_mark_q(noreturn).
ccl_fn_mark_q(gnu_init(_, _)).
ccl_fn_mark_q(gattr(G)) :- G \= as(_).   % ... nor GCC's and clang's attributes that the read keeps there (1.6.214): `_Generic(&d, int (*)(int): 1, default: 0)' of a deprecated d was 0
%% ... BUT ITS CALLING CONVENTION IS (1.6.214; clang's FunctionType::ExtInfo): the conventions of a function type by its result's qualifiers,
%% those that the target has (ir_cc_word/2), and clang's no_caller_saved_registers. `int (*p)(int) = f;' over an ms_abi f was built, and the
%% call through p handed its argument in another register
ccl_fn_convs(R, Ks) :- compound(R), arg(1, R, Q), is_list(Q), findall(K, ( member(gattr(G), Q), nonvar(G), ( G = cc(K), catch(ir_cc_word(K, _), _, fail) ; G == ncsr, K = no_caller_saved_registers ) ), Ks), Ks \== [].
%% WHERE AN OBJECT LIES IS NO PART OF THE TYPE `typeof' NAMES (0.203; GCC's manual, Typeof: the type of the expression): a packed
%% member's `packed', an object's `aligned(E)' and a place's `ualign(K)' are off, through an array to its element -- a typedef's own
%% alignment, `taligned(E)', stays, as clang has it. `__typeof__(q.i)' of `int i __attribute__((packed))' was aligned at one
ccl_place_free(base(Q0, S), base(Q, S)) :- !, ccl_place_free_q(Q0, Q).
ccl_place_free(ptr(Q0, P), ptr(Q, P)) :- !, ccl_place_free_q(Q0, Q).
ccl_place_free(arr(N, E0), arr(N, E)) :- !, ccl_place_free(E0, E).
ccl_place_free(T, T).
ccl_place_free_q([], []).
ccl_place_free_q([X|Xs], Ys) :- ( ( X == packed ; X = aligned(_) ; X = ualign(_) ) -> Ys = Ys1 ; Ys = [X|Ys1] ), ccl_place_free_q(Xs, Ys1).
ccl_canon_specs([], []).
ccl_canon_specs([S|Ss], [K|Ks]) :- ( S =.. [F, anon, Ms], is_list(Ms), memberchk(F, [struct, union]), ccl_lang(c) -> K =.. [F, anon(Ms)] ; S = struct(Tag, _) -> K = struct(Tag) ; S = union(Tag, _) -> K = union(Tag) ;   % C's unnamed record by its members (1.6.214): `A *p = b;' over `typedef struct { int k; } A;' and a B of others was built
     S = enum(Tag, _) -> K = enum(Tag) ; K = S ), ccl_canon_specs(Ss, Ks).
%% GCC'S __builtin_types_compatible_p(T1, T2) IN C (0.258; GCC's manual, Other Builtins; C17 6.2.7): 1 where the two types, their top
%% qualifiers set aside, are compatible, else 0 -- an integer constant, which `_Static_assert' and an array's bound take. Two types are
%% where their canonical forms (ccl_type_canon/2, `_Generic''s) are one, arrays where their elements are and a bound is unknown or both
%% are equal, pointers where they point to compatible types of the same qualifiers, functions where their results and parameters are,
%% and an enumeration with the integer type its values have -- its fixed one (C23), else `unsigned int' where none is negative and `int'
%% where one is, as clang and GCC choose (6.7.2.2/4) -- never with another enumeration. The reader refused the builtin as a syntax
%% error (0.257's limits); C++ has none, and clang++ refuses it
%% ... an enumeration of no name with no other enumeration too, and with its integer type (1.6.286): `__builtin_types_compatible_p(enum { A }, unsigned)' was 0
ccl_types_compat(T1, T2, V) :- catch(( ccl_resolve_type(T1, base(_, [enum(N1, Es1)])), ccl_resolve_type(T2, base(_, [S2])) ), _, fail), N1 == anon, is_list(Es1), \+ ( compound(S2), functor(S2, enum, _) ), ccl_enum_underlying(Es1, U), !, ccl_types_compat(U, T2, V).
ccl_types_compat(T1, T2, V) :- catch(( ccl_resolve_type(T2, base(_, [enum(N2, Es2)])), ccl_resolve_type(T1, base(_, [S1])) ), _, fail), N2 == anon, is_list(Es2), \+ ( compound(S1), functor(S1, enum, _) ), ccl_enum_underlying(Es2, U), !, ccl_types_compat(T1, U, V).
ccl_types_compat(T1, T2, V) :- ( ccl_compat_canon(T1, K1), ccl_compat_canon(T2, K2), ccl_canon_compat(K1, K2) -> V = 1 ; V = 0 ).
ccl_compat_canon(T, K) :- ccl_resolve_type(T, R), ccl_strip_quals(R, R1), ccl_type_canon(R1, K).
ccl_canon_compat(K, K) :- !.
ccl_canon_compat(arr(N1, E1), arr(N2, E2)) :- !, ( integer(N1), integer(N2) -> N1 =:= N2 ; true ), ccl_canon_compat(E1, E2).
ccl_canon_compat(ptr(A), ptr(B)) :- !, ccl_canon_compat(A, B).
ccl_canon_compat(fn(R1, P1, V1), fn(R2, P2, V2)) :- ( V1 == q(false, [noproto]) ; V2 == q(false, [noproto]) ), !, ccl_canon_compat(R1, R2), ccl_noproto_compat(P1, V1, P2, V2).
ccl_canon_compat(fn(R1, P1, V), fn(R2, P2, V)) :- !, ccl_canon_compat(R1, R2), ccl_canon_compat_list(P1, P2).
ccl_canon_compat(base(Q, [enum(Tag)]), base(Q, S)) :- !, S \= [enum(_)], ccl_enum_compat_specs(Tag, S).
ccl_canon_compat(base(Q, S), base(Q, [enum(Tag)])) :- S \= [enum(_)], ccl_enum_compat_specs(Tag, S).
ccl_canon_compat_list([], []).
ccl_canon_compat_list([A|As], [B|Bs]) :- ccl_canon_compat(A, B), ccl_canon_compat_list(As, Bs).
%% A FUNCTION TYPE WITH NO PROTOTYPE (0.302, ccl_empty_params/1) and another of a compatible result (C17 6.7.6.3/15): two with no
%% prototype are compatible, and one with a prototype where it has no ellipsis and each parameter keeps its type under the
%% default promotions -- no char, short, _Bool or float; a K&R definition's parameters are the prototype's, one by one
ccl_noproto_compat(P1, V1, P2, V2) :- V1 == V2, !, ( ( P1 == [] ; P2 == [] ) -> true ; ccl_canon_compat_list(P1, P2) ).
ccl_noproto_compat(P1, V1, P2, V2) :- ( V1 == q(false, [noproto]) -> PK = P1, P = P2, V = V2 ; PK = P2, P = P1, V = V1 ), V \== true,
    ( PK == [] -> forall(member(K, P), ccl_canon_promoted(K)) ; ccl_canon_compat_list(PK, P) ).
ccl_canon_promoted(base(_, S)) :- !, \+ memberchk(float, S), \+ memberchk(char, S), \+ memberchk(short, S), \+ memberchk('_Bool', S), \+ memberchk(bool, S).
ccl_canon_promoted(_).
ccl_enum_compat_specs(Tag, S) :- ccl_tag(Tag, Es), is_list(Es),
    (   memberchk(enum_base(B), Es) -> ccl_type_canon(B, base(_, S0))
    ;   ( member(enumerator(N, _), Es), ccl_enum_value(N, V), ( integer(V) -> V < 0 ; true ) ) -> S0 = [int]
    ;   S0 = [int, unsigned] ), !, S == S0.
ccl_decay(T, D) :- ccl_resolve_type(T, T1), ( T1 = arr(_, E) -> D = ptr([], E) ; T1 = fn(_, _, _) -> D = ptr([], T1) ; D = T ).

%% ---- sizes, LP64 ---------------------------------------------------------------------
ccl_size_of(T, N) :- ccl_resolve_type(T, T1), ccl_size_align(T1, N, _).
%% THE SIZE THAT `sizeof' GIVES (1.6.14): a function type's is GNU's 1 in C, as clang's (C17 6.5.3.4/1 forbids the operand,
%% clang takes it as an extension), where the layout answers a pointer's 8 for a function type, and `sizeof(f)' was 8
ccl_sizeof_value(T, V) :- ccl_lang(c), catch(once(ccl_resolve_type(T, R)), _, fail), R = fn(_, _, _), !, V = 1.
ccl_sizeof_value(T, V) :- once(ccl_size_of(T, V)).
%% C++: an array whose bound does not fold here -- a static member's name at the read -- has no size yet (1.6.214), where it was none's 0
ccl_open_bound(T) :- ccl_lang(cpp), catch(once(ccl_resolve_type(T, arr(B, E))), _, fail), ( B \== none, \+ ccl_const_eval(B, _) -> true ; ccl_open_bound(E) ).
ccl_size_align(ptr(Q, _), 8, A) :- memberchk(packed, Q), !, ccl_q_align(Q, 1, A).   % GCC's `packed' on a member (0.203): its alignment one, or what its own `aligned' says
ccl_size_align(ptr(Q, _), 8, A) :- memberchk(taligned(E), Q), ccl_const_eval(E, A0), !, ccl_q_align(Q, A0, A).   % a TYPEDEF's own (0.203): the type's alignment, lower or higher, which an object's own may raise
ccl_size_align(ptr(Q, _), 8, A) :- memberchk(aligned(_), Q), ccl_q_align(Q, 8, A), !.   % ... and GCC's `aligned' on a pointer variable or member, `_Alignas' on a pointer object (0.203)
ccl_size_align(ptr(_, _), 8, 8) :- !.
ccl_size_align(block(_, _), 8, 8) :- !.
ccl_size_align(fn(_, _, _), 8, 8) :- !.
ccl_size_align(memptr(_, _, F), 16, 8) :- ccl_resolve_type(F, fn(_, _, _)), !.   % A POINTER TO MEMBER FUNCTION IS THE ITANIUM ABI'S `{ ptr, adj }' (0.100): the function's address, or 1 + the slot's byte offset in the table for a virtual one, and the this adjustment (0 here: a base's address is made by the conversion at the call)
ccl_size_align(memptr(_, _, _), 8, 8) :- !.                                    % a pointer to member: a function's is the address of the one function emitted for it, a data member's its byte offset (0.99)                          % a pointer to member function: the address of the one function emitted for it
ccl_size_align(arr(NE, E), N, A) :- !, ( ccl_size_align(E, EN0, A0) -> EN = EN0, A = A0 ; ccl_resolve_type(E, E1), ccl_size_align(E1, EN, A) ), ( ccl_const_eval(NE, K) -> ccl_w_mul(K, EN, N) ; N = 0 ).   % a flexible member, `T a[]' or `own T *a[n]': no bytes of its own; the ELEMENT resolved (the resolver leaves an array as it is, and `std::string s[2]' had no size)
%% AN ATOMIC TYPE OF A POWER-OF-TWO SIZE UP TO SIXTEEN BYTES IS ALIGNED AT ITS SIZE (C17 6.2.5/27: its alignment need not be the
%% unqualified type's; clang's rule, the target's widest atomic promotion; 0.206): libc++'s std::atomic<T> holds an `_Atomic(T)', and
%% `std::atomic<Pt>' of `struct Pt { int x, y; }' was aligned four, its loads libatomic's routine the link did not find, where clang's
%% are one 8-byte instruction. Another size keeps the type's own layout here (clang rounds it up to a power of two).
ccl_size_align(base(Q, S), N, A) :- memberchk('_Atomic', Q), !, ccl_delete_one(Q, '_Atomic', Q1), ccl_size_align(base(Q1, S), N, A0),
    ( N > 0, N =< 16, N /\ (N - 1) =:= 0 -> A is max(A0, N) ; A = A0 ).
ccl_size_align(base(Q, S), N, A) :- memberchk(packed, Q), !, ccl_size_align(base([], S), N, _), ccl_q_align(Q, 1, A).   % a PACKED MEMBER (GCC's, 0.203): its own size, aligned at one or at what its `aligned' says
ccl_size_align(base(Q, S), N, A) :- memberchk(taligned(E), Q), ccl_const_eval(E, A0), !, ccl_size_align(base([], S), N, _), ccl_q_align(Q, A0, A).   % a TYPEDEF's own (0.203): its size unchanged, as clang has it
ccl_size_align(base(Q, S), N, A) :- memberchk(aligned(_), Q), ccl_q_align(Q, 1, A0), !, ccl_size_align(base([], S), N, A1), A is max(A0, A1).   % `_Alignas(E)' on a member or an object ([dcl.align]; 0.99): never below the natural alignment -- and THE SIZE UNCHANGED (0.112): an alignment specifier moves where an object or a member lies, never how big it is; rounded, `_Alignas(16) int x' had `sizeof x' 16, the member after it lay 16 bytes on, and on an array, whose element carries the qualifier, every element counted at the alignment: `alignas(S) unsigned char buf[sizeof(S)]' was 192 bytes to sizeof for 24, and a loop over it wrote past the stack slot
ccl_size_align(base(_, S), N, A) :- memberchk(bitint(E), S), !, ccl_bitint_width(E, W),     % _BitInt(N): the smallest integer type that holds it up to 64 bits; past that, whole eightbytes aligned 8 (the psABI), or on arm64 quadwords aligned 16 (AAPCS64, ccl_bitint_quads/0)
    (   W =< 8 -> N = 1 ; W =< 16 -> N = 2 ; W =< 32 -> N = 4 ; W =< 64 -> N = 8
    ;   ccl_bitint_quads -> N is ((W + 127) // 128) * 16
    ;   N is ((W + 63) // 64) * 8 ),
    ( N =< 8 -> A = N ; ccl_bitint_quads -> A = 16 ; A = 8 ).
ccl_size_align(base(_, S), N, A) :- memberchk('_Complex', S), !, ccl_complex_real(base([], S), R), ccl_size_align(R, A, _), N is 2 * A.   % a complex: two components, aligned as one (0.100; an integer's too, 0.103)
ccl_size_align(base(_, S), N, A) :- ccl_basic_size(S, N), !, A = N.
ccl_size_align(base(_, [vec(K, C, E)]), N, A) :- !, ( K == ext, ccl_vector_bool_elem(E) -> Raw is (C + 7) // 8 ; ccl_size_of(E, ES), Raw is C * ES ), ccl_pow2_at_least(Raw, 1, N), ccl_vector_align(N, A).   % a vector (0.162): its elements' bytes (a bool vector's bits packed) rounded up to a power of two, aligned at its size, as clang lays it
ccl_size_align(base(_, [struct(_, Ms)]), N, A) :- Ms \== none, memberchk(virtual_base_of(_), Ms), !, ccl_members_layout(Ms, Lays, _, A),   % A BASE-SUBOBJECT FORM takes its DATA size (the Itanium ABI's dsize, 0.110): what follows it in the complete object may lie in its tail padding, as clang lays `int d' of `struct D : B, C' at 28, inside C's 16 bytes
    findall(E, ( member(lay(Mn, T, Off, K), Lays), ( K = bits(BO, W, _) -> E is Off + (BO + W + 7) // 8 ; ccl_resolve_type(T, T1), ccl_size_align(T1, S, _), ( ( member(member(_, Mn, W0), Ms) -> true ; W0 = none ), ccl_overlapping(Mn, W0), ccl_overlap_size(T1, S, DS) -> E is Off + DS ; E is Off + S ) ) ), Es), ( Es == [] -> N = 0 ; max_list(Es, N) ).   % a bit-field its own bits, a base and a `[[no_unique_address]]' member its own data (1.6.214): `struct K : virtual V { int k : 3; }; struct L : K { int l : 7; char m; };' laid m at 13, where clang has it at 10, WRONG WITH NO WORD
ccl_size_align(base(_, [struct(_, Ms)]), N, A) :- Ms \== none, !, ccl_struct_layout(Ms, 0, 1, N0, A0), ccl_tag_size(Ms, N0, A0, N, A).
ccl_size_align(base(_, [union(_, Ms)]), N, A) :- Ms \== none, !, ccl_union_layout(Ms, 0, 1, N0, A0), ccl_tag_size(Ms, N0, A0, N, A).
ccl_size_align(base(_, [enum(_, [enum_base(T)|_])]), N, A) :- !, ( ccl_size_align(T, N, A) -> true ; ccl_resolve_type(T, T1), ccl_size_align(T1, N, A) ).   % `enum E : size_t' is eight bytes; a typedef'd underlying type is RESOLVED first (0.112): `enum class __alignment : uint8_t' had no size, so libc++ 18's format-spec parser lost its bitfields from the layout
ccl_size_align(base(_, [enum(Tag, Ms0)]), N, A) :- ccl_enum_long(enum(Tag, Ms0), S), !, ccl_size_align(base([], S), N, A).   % an enum that a long holds (1.6.109)
ccl_size_align(base(_, [enum(_, _)]), 4, 4) :- !.
ccl_size_align(base(_, [enum_class(_, _)]), 4, 4) :- !.
ccl_size_align(ref(_, _), 8, 8) :- !.                                            % C++: a reference is a pointer in memory
ccl_size_align(rref(_, _), 8, 8) :- !.
ccl_q_align(Q, Min, A) :- findall(V, ( member(aligned(E), Q), once(ccl_const_eval(E, V)) ), Vs), max_list([Min|Vs], A).   % the strictest of several (1.6.286; C17 6.7.5/6, [dcl.align]/4): `_Alignas(int) _Alignas(8) char c;' was aligned at 4, with no word
%% a tag's size and alignment: the members' own, the empty class's byte, and `alignas' where the class
%% states one ([dcl.align]: never smaller than the natural alignment, and the size rounds up to it)
ccl_tag_size(Ms, N0, A0, N, A) :- ccl_class_size(Ms, N0, N1), ccl_align_as(Ms, A0, A), ccl_round_up(N1, A, N).
ccl_align_as(Ms, A0, A) :- findall(V, ( member(align_as(E), Ms), ccl_const_eval(E, V) ), Vs), ccl_max_align(Vs, A0, A).
ccl_max_align([], A, A).
ccl_max_align([V|Vs], A0, A) :- ( V > A0 -> A1 = V ; A1 = A0 ), ccl_max_align(Vs, A1, A).
%% AN EMPTY CLASS HAS SIZE ONE ([class]/4): two objects of it must have two addresses, an array of
%% them n, and `new' must hand back something. In C an empty struct is a GNU extension of no bytes
%% and stays so. The rule cannot be written without the one beside it -- an empty BASE takes no
%% bytes (cpp_base_layout, the empty base optimization) -- or every class deriving from an empty one
%% would grow by a byte where C++ gives it none, and libc++'s allocators, comparators and tuple
%% leaves are empty bases everywhere.
ccl_class_size(Ms, 0, N) :- ccl_lang(cpp), ccl_no_data_members(Ms), !, N = 1.   % NO DATA MEMBERS AT ALL is what [class]/4 asks: a class whose one member is a zero-length array (libc++'s compressed-pair padding, `char __padding_[sizeof(T) - __datasizeof_v<T>]') HAS a member and keeps the no bytes the GNU extension gives it
ccl_class_size(_, N, N).
%% LONG DOUBLE (0.108): x87's 80 bits in sixteen bytes aligned sixteen on x86-64, as the SysV ABI has it; a double on
%% arm64 as Apple has it (Linux on arm64 has an IEEE quad, which no gate here runs on)
ccl_va_list_type(Q, T) :- ( once(catch(pp_arch(A), _, fail)) -> true ; A = x86_64 ),     % the target's (0.131)
    ( A == arm64, once(catch(pp_os(darwin), _, fail)) -> T = ptr(Q, base([], [char]))
    ; A == arm64 -> T = arr(int(4), base(Q, [unsigned, long]))
    ; T = arr(int(3), base(Q, [unsigned, long])) ).
%% offsetof(T, designator) (C 7.19/3, `__builtin_offsetof'): the byte offset the layout computes, a member name,
%% `.m' and `[i]' along the path; an index is a constant expression times the element's size
ccl_offsetof(T, D, Off) :- ccl_offset_steps(D, Steps), ccl_offset_walk(Steps, T, 0, Off).
ccl_offset_steps(id(N), [m(N)]) :- !.
ccl_offset_steps(member(X, N), S) :- !, ccl_offset_steps(X, S0), append(S0, [m(N)], S).
ccl_offset_steps(index(X, I), S) :- !, ccl_offset_steps(X, S0), append(S0, [i(I)], S).
ccl_offset_walk([], _, Off, Off).
ccl_offset_walk([m(N)|Ss], T, Acc, Off) :- ccl_resolve_type(T, R), ccl_offset_member_of(R, N, MT, MO), !, Acc1 is Acc + MO, ccl_offset_walk(Ss, MT, Acc1, Off).
ccl_offset_walk([i(I)|Ss], T, Acc, Off) :- ccl_resolve_type(T, arr(_, E)), ccl_const_eval(I, V), ccl_size_of(E, Sz), !, Acc1 is Acc + V * Sz, ccl_offset_walk(Ss, E, Acc1, Off).
%% ... in a base-variant form whose primary base is a virtual one that it took (1.6.196): that base lies at its own address, `$base' names it, and what the form has not
%% is looked up in it -- `C5 : C4' over `C4 : virtual C3' and `C3 : C2' names C2 in the tables of C5
ccl_offset_walk([m(N)|Ss], T, Acc, Off) :- ccl_resolve_type(T, base(_, [struct(_, Ms)])), is_list(Ms), memberchk(virtual_base_of(_), Ms), memberchk(vbase_ref('$base', VT, _), Ms), ccl_resolve_type(VT, VR), VR = base(_, [struct(V, _)]), atom(V), atom_concat(V, '.nv', VN),
    ( catch(ccl_tag(VN, _), _, fail) -> P = base([], [struct(VN, none)]) ; P = VR ), ( N == '$base' -> Ss1 = Ss ; Ss1 = [m(N)|Ss] ), !, ccl_offset_walk(Ss1, P, Acc, Off).
%% A POINTER MADE OF A CONSTANT IS ONE, AND ITS ARITHMETIC IS THE POINTEE'S (1.6.286; C17 6.5.6/8, /9; clang's evaluator of an lvalue with no base): `(int *)8 + 1' was 9 and `(int *)8 - (int *)0'
%% 8, each with no word, and the hand-written offsetof, `(long)&((struct s *)0)->b[2]', no constant in an enumerator, an assertion, a case and a static initializer. ccl_null_ptr(E, V) is the address
%% of a pointer whose base is an integer constant, ccl_null_place(L, V, T) of the place L of the type T
ccl_ptr_shaped(E) :- compound(E), ( E = addr(_) ; E = paren(X), ccl_ptr_shaped(X) ; E = cast(T, _), nonvar(T), ( T = ptr(_, _) -> true ; T = base(_, [typedef(N)]), atom(N), catch(ccl_resolve_type(T, ptr(_, _)), _, fail) ) ; E = bin(Op, A, B), memberchk(Op, ['+', '-']), ( ccl_ptr_shaped(A) -> true ; ccl_ptr_shaped(B) ) ; E = arrow(_, _) ; E = index(X, _), ccl_ptr_shaped(X) ; E = member(X, _), ccl_place_shaped(X) ), !.
ccl_place_shaped(E) :- compound(E), ( E = deref(_) ; E = arrow(_, _) ; E = member(X, _), ccl_place_shaped(X) ; E = index(X, _), ( ccl_ptr_shaped(X) -> true ; ccl_place_shaped(X) ) ), !.
ccl_null_ptr(paren(E), V) :- !, ccl_null_ptr(E, V).
ccl_null_ptr(cast(T, E), V) :- !, catch(ccl_resolve_type(T, ptr(_, _)), _, fail), ( ccl_ptr_shaped(E) -> ccl_null_ptr(E, V) ; ccl_const_eval(E, V), integer(V) ).
ccl_null_ptr(addr(L), V) :- !, ccl_lang(c), ccl_null_place(L, V, _).
ccl_null_ptr(bin(Op, A, K), V) :- memberchk(Op, ['+', '-']), ccl_ptr_shaped(A), !, \+ ccl_ptr_shaped(K), ccl_null_ptr(A, V0), ccl_const_eval(K, N), integer(N), ccl_null_step(A, Z), ( Op == '+' -> V is V0 + N * Z ; V is V0 - N * Z ).
ccl_null_ptr(bin('+', K, A), V) :- ccl_ptr_shaped(A), !, \+ ccl_ptr_shaped(K), ccl_null_ptr(bin('+', A, K), V).
ccl_null_ptr(L, V) :- ccl_lang(c), ccl_null_place(L, V, T), ccl_resolve_type(T, arr(_, _)).
ccl_null_step(A, Z) :- once(ccl_type_of(A, T0)), T0 \== unknown, ccl_resolve_type(T0, T), ( T = ptr(_, X) ; T = arr(_, X) ), !, ( catch(ccl_resolve_type(X, base(_, [void])), _, fail) -> Z = 1 ; ccl_size_of(X, Z) ).
ccl_null_place(paren(L), V, T) :- !, ccl_null_place(L, V, T).
ccl_null_place(deref(E), V, T) :- !, ccl_null_ptr(E, V), once(ccl_type_of(E, T0)), ccl_resolve_type(T0, T1), ( T1 = ptr(_, T) ; T1 = arr(_, T) ), !.
ccl_null_place(arrow(E, F), V, T) :- !, ccl_null_place(deref(E), V0, T0), ccl_resolve_type(T0, R), ccl_offset_member_of(R, F, T, O), V is V0 + O.
ccl_null_place(member(L, F), V, T) :- !, ccl_null_place(L, V0, T0), ccl_resolve_type(T0, R), ccl_offset_member_of(R, F, T, O), V is V0 + O.
ccl_null_place(index(E, I), V, T) :- ccl_const_eval(I, N), integer(N), ( ccl_null_place(E, V0, T0), ccl_resolve_type(T0, arr(_, T)) -> true ; ccl_null_place(deref(E), V0, T) ), ccl_size_of(T, Z), V is V0 + N * Z.
ccl_null_arith('-', A, B, V) :- ccl_ptr_shaped(A), ccl_ptr_shaped(B), !, ccl_null_ptr(A, X), ccl_null_ptr(B, Y), ccl_null_step(A, Z), Z > 0, V is (X - Y) // Z.
ccl_null_arith(Op, A, B, V) :- ccl_null_ptr(bin(Op, A, B), V).
%% a member of an anonymous struct or union is the holder's own, at the anonymous member's offset plus its own
ccl_offset_member_of(R, N, MT, MO) :- ccl_members_of(R, Ms), ( R = base(_, [union(_, _)]) -> findall(lay(M, T, 0, none), member(member(T, M, _), Ms), Lays) ; ( ccl_members_of_(R, Ms0) -> true ; Ms0 = Ms ), ccl_members_layout(Ms0, Lays, _, _) ),   % the layout over the members AS THE TAG HOLDS THEM, its markers in (0.199: an empty base's place moves a member)
    ( memberchk(lay(N, MT, MO, _), Lays) -> true
    ; member(lay(A, AT, AO, _), Lays), ccl_anon_member(A), ccl_resolve_type(AT, AR), ccl_offset_member_of(AR, N, MT, O2), MO is AO + O2 ), !.
ccl_offset_member_of(R, '$base', MT, 0) :- ccl_members_of_(R, Ms), memberchk(vbase_ref('$base', MT, _), Ms), \+ memberchk(virtual_base_of(_), Ms), !.   % A NEARLY EMPTY PRIMARY VIRTUAL BASE, `$base' of no storage, lies at the COMPLETE object's own address (0.235; the Itanium ABI 2.4 II.1b) -- the tables that name its sub-objects are the complete object's: `C5 : virtual C4' over a nearly empty C4 refused `global_init(offsetof(C5, $base.$base))' for C4's construction table. Not in a base-variant form, where the complete object claims it (cpp_vbase_loc/3): such a table is refused by name still
ccl_anon_member(A) :- atom(A), sub_atom(A, 0, _, _, '$anon'), !.
ccl_long_double(K) :- ccl_fopt(ldbl, B), !, ( B =:= 64 -> K = double ; K = quad ).   % -mlong-double-64's and -mlong-double-128's, x86's (1.6.214)
ccl_long_double(K) :- nb_current('$ccl_ldbl', K0), !, K = K0.
ccl_long_double(K) :- ( once(catch(pp_arch(A), _, fail)) -> true ; A = x86_64 ),   % the target's (0.131): an IEEE quad on Linux aarch64, a double on Apple's arm64, x87's on x86-64
    ( A == arm64, once(catch(pp_os(linux), _, fail)) -> K0 = quad ; A == arm64 -> K0 = double ; K0 = x87 ), nb_setval('$ccl_ldbl', K0), K = K0.
%% A _BitInt PAST 64 BITS IS QUADWORDS ON ARM64 (AAPCS64's mapping, 2023Q3; 1.6.21): one of 65 to 128 bits is the smallest
%% fundamental integer type that holds it, __int128, 16 bytes aligned 16, and one past 128 bits is laid out as an
%% `unsigned __int128[M]', M * 128 >= N -- on Linux's aarch64 and on Apple's arm64, as clang 21, 22 and 23 lay both (clang
%% 18 aligned one of 65 to 128 bits at 8, and cicilang with it: c23b.c's alignof(_BitInt(100)) under the cross gate);
%% clang refuses one past 128 bits there, and the mapping is AAPCS64's words alone. x86-64's psABI keeps eightbytes
%% aligned 8
ccl_bitint_quads :- once(catch(pp_arch(arm64), _, fail)).
%% PLAIN CHAR AND wchar_t ARE UNSIGNED ON LINUX AARCH64 (AAPCS64; 0.131), as clang has them (`__CHAR_UNSIGNED__', `__WCHAR_UNSIGNED__')
%% ... AND AS THE FLAGS SAY (1.6.214): -funsigned-char and -fsigned-char are plain char's on every target, -fshort-wchar's wchar_t an
%% `unsigned short'. Both signs were the target's alone, so `char c = 200' under -funsigned-char printed -56
ccl_char_unsigned :- ccl_fopt(char, V), !, V == unsigned.
ccl_char_unsigned :- once(catch(pp_arch(arm64), _, fail)), once(catch(pp_os(linux), _, fail)).
ccl_wchar_unsigned :- ccl_fopt(wchar, short), !.
ccl_wchar_unsigned :- once(catch(pp_arch(arm64), _, fail)), once(catch(pp_os(linux), _, fail)).
%% A BUILTIN OF THE MACHINE BY ITS NAME (1.6.214): library(ccl_tbuiltin) and its tables are loaded at a run's first one. `_mm_pause' and
%% its kin are builtins that a header of clang's declares, and `__rdtsc' one that none does
ccl_tb_name(B) :- atom(B), sub_atom(B, 0, 1, _, '_'), ( sub_atom(B, 0, 15, _, P), ( P == '__builtin_ia32_' ; P == '__builtin_neon_' ; sub_atom(P, 0, 14, _, '__builtin_arm_') ) -> true ; ccl_tb_header_name(B), ( B == '__rdtsc' -> true ; catch(ccl_declared(B, _), _, fail) ), \+ catch(ir_defined(B), _, fail) ), !, ccl_tb_on.
ccl_tb_header_name(B) :- memberchk(B, ['_m_prefetch', '_m_prefetchw', '_mm_clflush', '_mm_getcsr', '_mm_lfence', '_mm_mfence', '_mm_pause', '_mm_prefetch', '_mm_setcsr', '_mm_sfence', '__rdtsc']).
ccl_tb_on :- ( nb_current('$ccl_tb_on', yes) -> true ; ensure_loaded(library(ccl_tbuiltin)), nb_setval('$ccl_tb_on', yes) ).
%% A SETTING OF THE BUILD'S FLAGS (1.6.214; library/ccl_fflags.pl's table, dr_fflags/1): `Key-Value', where a flag of the command gave
%% one; it fails where none did, which is the target's and the language's own default
ccl_fopt(K, V) :- nb_current('$ccl_fopts', Ss), Ss = [_|_], memberchk(K-V, Ss).
%% A ZERO-WIDTH BIT-FIELD ALIGNS THE STRUCT ON LINUX AARCH64 (AAPCS64; 0.244), as clang lays it (`UseZeroLengthBitfieldAlignment'):
%% `struct { char a; int : 0; char b; }' is eight bytes aligned four there, where x86-64 and Apple's arm64 have five aligned one --
%% the next member at four on all three
ccl_zero_width_aligns :- once(catch(pp_arch(arm64), _, fail)), once(catch(pp_os(linux), _, fail)).
ccl_plain_char_unsigned(S) :- ( memberchk(char, S) -> \+ memberchk(signed, S), ccl_char_unsigned ; memberchk(wchar_t, S), \+ memberchk(signed, S), ccl_wchar_unsigned ).
%% A POINTER TO MEMBER FUNCTION IS ARM'S ON arm64 (0.161), Linux's and Apple's (clang's ItaniumCXXABI with UseARMMethodPtrABI):
%% `{ ptr, adj }' with the virtual mark in adj's low bit and adj twice the `this' adjustment, ptr the slot's byte offset for a
%% virtual member -- where x86-64's marks ptr itself (1 + the offset), which an arm64 function's address may also be
ccl_memptr_arm :- once(catch(pp_arch(arm64), _, fail)).
ccl_basic_size(S, N) :- ( memberchk(nullptr_t, S) -> N = 8 ; memberchk('__float128', S) -> N = 16 ; memberchk(double, S) -> ( memberchk(long, S), ( ccl_long_double(x87) ; ccl_long_double(quad) ) -> N = 16 ; N = 8 ) ; memberchk(float, S) -> N = 4 ; memberchk('_Float16', S) -> N = 2 ; memberchk('_Decimal32', S) -> N = 4 ; memberchk('_Decimal64', S) -> N = 8 ; memberchk('_Decimal128', S) -> N = 16 ; ccl_count(long, S, 2) -> N = 8
    ; memberchk('__int128', S) -> N = 16
    ; memberchk(long, S) -> N = 8 ; memberchk(short, S) -> N = 2 ; memberchk(char, S) -> N = 1 ; memberchk('_Bool', S) -> N = 1 ; memberchk(bool, S) -> N = 1 ; memberchk(char8_t, S) -> N = 1 ; memberchk(char16_t, S) -> N = 2 ; memberchk(wchar_t, S) -> N = 4 ; memberchk(char32_t, S) -> N = 4
    ; memberchk(int, S) -> N = 4 ; memberchk(unsigned, S) -> N = 4 ; memberchk(signed, S) -> N = 4 ; memberchk(void, S) -> N = 1 ; fail ).
%% A VECTOR'S ALIGNMENT IS CAPPED BY THE MACHINE (1.6.196; clang's getMaxVectorAlign): sixteen bytes on aarch64, Linux's and Apple's, and on
%% an x86-64 Mac but where the CPU has AVX, 32, or AVX-512, 64; x86-64's Linux has no cap. `struct { int a; V8 v; }' over a vector of
%% 32 bytes was 64 bytes with v at 32, where clang's has 48 and 16
ccl_vector_align(N, A) :- ( N =< 16 -> A = N ; once(catch(pp_arch(arm64), _, fail)) -> A = 16 ; once(catch(pp_os(darwin), _, fail)) -> ( catch(pp_predef_macro('__AVX512F__', obj, _), _, fail) -> C = 64 ; catch(pp_predef_macro('__AVX__', obj, _), _, fail) -> C = 32 ; C = 16 ), A is min(N, C) ; A = N ).
ccl_struct_layout(Ms, _, _, N, Al) :- ccl_members_layout(Ms, _, N, Al).
%% ccl_members_layout(+Members, -Lays, -Size, -Align): where every member lies --
%% lay(Name, T, ByteOff, none) for a plain member, lay(Name, T, UnitByteOff,
%% bits(BitOffInUnit, Width, UnitBytes)) for a bitfield. The packing is the
%% SysV one (clang's): a bitfield lands at the next bit unless it would cross
%% a boundary of its declared type's alignment, then at that boundary; a zero
%% width closes the unit; a plain member is aligned as usual; the struct's
%% alignment counts every member's, a bitfield's declared type included.
%% a struct's layout is asked at every member access: kept per member list
ccl_members_layout(Ms, Lays, Size, Align) :- ccl_members_layout(Ms, Lays, Size, Align, _).
ccl_members_layout(Ms, Lays, Size, Align, DSize) :- ccl_cached('$ccl_laycache', Ms, lay(Lays, Size, Align, DSize), ccl_members_layout_nocache(Ms, Lays, Size, Align, DSize)).   % ... and the DATA SIZE beside them (0.135): the bytes up to the end of the last data member, the tail padding left out
ccl_members_layout_nocache(Ms, Lays, Size, Align, DSize) :- ccl_ms_record(Ms), !, ccl_ms_pack(Ms, Pk, Cap), ccl_ms_layout(Ms, Pk, Cap, 0, 0, 0, 1, Lays, Bits, Align), DSize is (Bits + 7) // 8, ccl_round_up(DSize, Align, Size).   % 1.6.196
ccl_members_layout_nocache(Ms, Lays, Size, Align, DSize) :- ccl_ms_packing(Ms, Pk0), ( Pk0 == natural, memberchk(abi_at(Ps), Ms) -> Pk = abi(Ps) ; Pk = Pk0 ),   % a PACKED struct (GCC's, 0.203); a class whose bases lie where the ABI puts them (1.6.196, cpp_abi_mark/5)
    ccl_vprim_seed(Ms, SeenP), ccl_start_bits(Ms, StB), ccl_empty_bases_at(Ms, start, StB, 1, SeenP, 0, Seen0, EE0, Al0, Lays0, Lays1),
    ccl_members_layout_(Ms, 0, Al0, acc(Seen0, EE0, Pk, Ms), Lays1, Bits, Align, EE), Lays = Lays0, ( Pk = abi(Ps), memberchk('$nv'-NV, Ps) -> DSize = NV ; DSize is (Bits + 7) // 8 ), ( Pk = abi(Ps), memberchk('$size'-Size0, Ps) -> Size = Size0 ; Bytes is max(DSize, EE), ccl_round_up(Bytes, Align, Size) ).
%% A RECORD LAID AS MICROSOFT'S COMPILER LAYS ITS BIT-FIELDS (1.6.196; GCC's manual, x86 Variable Attributes: ms_struct; clang's
%% ItaniumRecordLayoutBuilder::LayoutBitField under IsMsStruct): a bit-field takes a whole unit of its declared type, aligned as
%% the type, and the next one shares it where its type is of the same size and it fits; one of another size, one that fits not and
%% a plain member begin anew; a width of zero closes the unit after a bit-field and is nothing after any other member. #pragma
%% pack's cap is the unit's alignment, `packed' aligns it at one, and in a union each takes its type's size and no
%% alignment. The attribute and `#pragma ms_struct on' were dropped with no word: `struct { char a : 3; int b : 5; }' was four
%% bytes where clang's is eight. The walk's state: the bits laid, those left in the last unit, that unit's bits, the alignment
ccl_ms_record(Ms) :- memberchk(ms_struct(_), Ms), ( memberchk(ms_struct(attr), Ms) -> true ; memberchk(ms_struct(pragma), Ms), \+ memberchk(ms_struct(gcc), Ms) ).
%% a record's packing: `packed', #pragma pack's cap, else -fpack-struct's, which every record with no cap of its own takes (1.6.214;
%% clang's RecordLayoutBuilder, LangOptions::PackStruct), a library header's among them; it was taken and ignored
ccl_ms_packing(Ms, Pk) :- ( ccl_ms_cap(Ms, K) -> ( memberchk(packed(_), Ms) -> Pk = packed_cap(K) ; Pk = pack(K) ) ; memberchk(packed(_), Ms) -> Pk = packed ; Pk = natural ).   % (both, 1.6.300: the cap is the alignment of a bit-field of the record, above `packed')
ccl_ms_cap(Ms, K) :- ( memberchk(pack(K0), Ms) -> K = K0 ; ccl_fopt(pack, K), K > 0 ).
ccl_ms_pack(Ms, Pk, Cap) :- ( ccl_ms_cap(Ms, K) -> Cap is K * 8 ; Cap = 0 ), ( memberchk(packed(_), Ms) -> Pk = packed ; Cap > 0 -> K1 is Cap // 8, Pk = pack(K1) ; Pk = natural ).
ccl_ms_layout([], _, _, Bits, _, _, Al, [], Bits, Al).
ccl_ms_layout([member(T, N, W0)|Ms], Pk, Cap, D0, U0, L0, Al0, Lays, Bits, Al) :- ccl_resolve_type(T, T1), ccl_size_align(T1, S, A0), !,
    (   \+ ccl_plain_width(W0), ccl_bit_width(W0, W)
    ->  U is S * 8, ( ( L0 =\= U ; U0 < W ) -> ( L0 =:= 0, W =:= 0 -> FA00 = 1 ; FA00 = U ), UL = 0 ; FA00 = U, UL = U0 ), ( Pk == packed, W > 0 -> FA0 = 1 ; FA0 = FA00 ), ccl_ms_field_align(T1, Own), FA1 is max(FA0, Own),
        ( Cap > 0, W > 0 -> FA is min(FA1, Cap) ; FA = FA1 ), Off0 is D0 - UL,
        ( ( W =:= 0 ; W > UL ) -> ccl_round_up(Off0, FA, Off), UL1 = 0 ; Off = Off0, UL1 = UL ),
        (   W =:= 0 -> ccl_round_up(Off, 8, D1), U1 = 0, ( ( L0 =\= U ; U0 < W ) -> L1 = 0 ; L1 = L0 ), Lays = Lays1
        ;   ( UL1 =:= 0 -> D1 is Off + U, UL2 = U ; D1 = D0, UL2 = UL1 ), U1 is UL2 - W, L1 = U, US is D1 - U, UO is US // 8, BO is Off - US, Lays = [lay(N, T, UO, bits(BO, W, S))|Lays1] ),
        Al1 is max(Al0, FA // 8)
    ;   ccl_member_align(Pk, T1, A0, A), AB is A * 8, ccl_round_up(D0, AB, Off), OB is Off // 8, D1 is Off + S * 8, U1 = 0, L1 = 0, Al1 is max(Al0, A), Lays = [lay(N, T, OB, none)|Lays1] ),
    ccl_ms_layout(Ms, Pk, Cap, D1, U1, L1, Al1, Lays1, Bits, Al).
ccl_ms_layout([_|Ms], Pk, Cap, D, U, L, Al0, Lays, Bits, Al) :- ccl_ms_layout(Ms, Pk, Cap, D, U, L, Al0, Lays, Bits, Al).
ccl_ms_field_align(T, B) :- ( ( T = base(Q, _) ; T = ptr(Q, _) ), member(aligned(E), Q), catch(ccl_const_eval(E, N), _, fail), integer(N) -> B is N * 8 ; B = 1 ).
%% THE EMPTY BASES ARE PLACED IN THE BASES' ORDER (0.199; their order since 0.235; the Itanium ABI 2.4 II.3, clang's EmptySubobjectMap):
%% the class marks each `empty_sub(T, After)', After the member of the base before it, or `start' (cpp_empty_base_align/3), and the
%% walk lays it there -- at offset 0, or where an empty subobject of its type lies at 0 already, past the data, on by its alignment --
%% taking no byte, its place a layout entry `$empty'(Tag)' of no element, which the lowering's route to it walks (ir_base_route/3).
%% A member of its type, `[[no_unique_address]]' or plain, is put past it: `struct X : E { [[no_unique_address]] E e; }' is two bytes,
%% e at 1, `struct Z : E { E e; }' too, as clang++ lays them; e lay at 0. A base before it keeps offset 0 and the empty base moves: `C3
%% : C1, C0' over `C1 : C0 { virtual int f1(); int m; }' lays C1 at 0 and the C0 at 12, 24 bytes, as clang does -- every empty base lay
%% at 0 first, and the walk moved C1 to 8, 32 bytes (0.235's first form)
%% ... the data that lies there already is the class's own table pointer, or its nearly empty primary virtual base (1.6.196; the Itanium ABI 2.4
%% II.1): an empty base that another of its type moves goes past it, `struct C : A, B { virtual int f(); }' over an empty `B : A' with B at 8 and 16
%% bytes, where B lay at 1 and C was 8, with no word
ccl_start_bits(Ms, 64) :- ( memberchk(member(_, '$vptr', _), Ms) -> true ; memberchk(vbase_ref('$base', _, _), Ms), \+ memberchk(virtual_base_of(_), Ms) ), !.
ccl_start_bits(_, 0).
ccl_empty_bases_at(Ms, After, Bit0, Al0, Seen0, EE0, Seen, EE, Al, Lays0, Lays) :-
    findall(K-T, ( member(M, Ms), ( M = empty_sub(T, A), K = '$empty' ; M = empty_vsub(T, A), K = '$vempty' ), A == After ), Ts), ( Ts \== [], memberchk(abi_at(Ps), Ms) -> true ; Ps = [] ), ccl_empty_bases_place(Ts, Ps, Bit0, Al0, Seen0, EE0, Seen, EE, Al, Lays0, Lays).
ccl_empty_bases_place([], _, _, Al, Seen, EE, Seen, EE, Al, Lays, Lays).
ccl_empty_bases_place([K-T|Ts], Ps, Bit0, Al0, Seen0, EE0, Seen, EE, Al, [lay(KT, T, Off, empty)|Lays0], Lays) :-
    ccl_resolve_type(T, T1), ccl_empty_layout(T1), ccl_size_align(T1, S, A), !, ccl_empty_tag(T1, Tag), KT =.. [K, Tag],   % a virtual one `$vempty'(Tag)', no route's
    ccl_empty_subs(T1, Subs), ( memberchk(KT-Off, Ps) -> true ; ccl_empty_offset(Subs, A, Bit0, Seen0, Off) ), ccl_subs_at(Subs, Off, Seen0, Seen1), EE1 is max(EE0, Off + S), Al1 is max(Al0, A),
    ccl_empty_bases_place(Ts, Ps, Bit0, Al1, Seen1, EE1, Seen, EE, Al, Lays0, Lays).
ccl_empty_bases_place([_|Ts], Ps, Bit0, Al0, Seen0, EE0, Seen, EE, Al, Lays0, Lays) :- ccl_empty_bases_place(Ts, Ps, Bit0, Al0, Seen0, EE0, Seen, EE, Al, Lays0, Lays).
%% A NEARLY EMPTY PRIMARY VIRTUAL BASE lies at the class's own address, laid first (the Itanium ABI 2.4 II.1b; 0.235): it has no member
%% -- its slot `vbase_ref('$base', ...)' -- and its empty subobjects start the walk: `C5 : virtual C4' over `C4 : virtual C0, C2' and
%% `C2 : C1, C0' lays the virtual C0 that C5 holds at 12, past C2's own C0 at 0, as clang does, where it shared offset 0
ccl_vprim_seed(Ms, Seen) :- memberchk(vbase_ref('$base', VT, _), Ms), \+ memberchk(virtual_base_of(_), Ms),
    catch(ccl_resolve_type(VT, base(_, [struct(V, _)])), _, fail), atom(V), atom_concat(V, '.nv', VNV),
    ( catch(ccl_resolve_type(base([], [struct(VNV, none)]), T1), _, fail), T1 = base(_, [struct(_, M1)]), is_list(M1) -> true ; ccl_resolve_type(VT, T1) ),
    ccl_class_empty_subs(T1, Seen), !.
ccl_vprim_seed(_, []).
%% the empty subobjects of the empty bases a class marks, each at the place its own layout gives it (ccl_empty_subs/2)
ccl_empty_seed(Ms, Seen) :- ccl_members_layout(Ms, Lays, _, _), findall(Tg-R1, ( member(lay('$empty'(_), T, O, empty), Lays), ccl_resolve_type(T, T1), ccl_empty_subs(T1, Ss), member(Tg-R, Ss), R1 is O + R ), Seen).
%% THE EMPTY SUBOBJECTS PLACED SO FAR travel with the walk (acc(Seen, EmptyEnd): the empty subobjects' tags and offsets,
%% and the byte past the last of them), since an EMPTY `[[no_unique_address]]' MEMBER IS PLACED BY THE ABI'S RULE
%% (Itanium 2.4 II.3, measured against clang++, 0.96): at offset ZERO, whatever lies there, unless an empty subobject of
%% ITS OWN TYPE is there already -- then at the current data size, rounded to its alignment, and on by its alignment
%% while such a subobject is in the way. It takes no bytes of the data, and the class's size still covers its byte.
%% `struct { int x; [[no_unique_address]] E a, b; }' is `a' at 0, `b' at 4, eight bytes; `struct { [[no_unique_address]]
%% E a; char c; }' one byte, `c' at 0. Before, such a member lay one past the members before it (0.89's not-done).
ccl_members_layout_([], Bits, Al, acc(_, EE, _, _), [], Bits, Al, EE).
ccl_members_layout_([member(T, N, W0)|Ms], Bit0, Al0, acc(Seen, EE0, Pk, All), Lays, Bits, Al, EE) :-
    ccl_resolve_type(T, T1), ccl_size_align(T1, S, A0), !, ccl_member_align(Pk, T1, A0, A), ABits is A * 8,   % a member that has a size is laid, ONCE (0.201): the last clause skips only one that has none
    (   W0 == no_unique_address, ccl_empty_layout(T1)
    ->  ccl_empty_subs(T1, Subs), ( Pk = abi(Ps), memberchk(N-Off, Ps) -> true ; ccl_empty_offset(Subs, A, Bit0, Seen, Off) ), Bit1 = Bit0, Al1 is max(Al0, A),   % no bytes, its ALIGNMENT kept -- libc++ marks every container's allocator and comparator with it
        EE1 is max(EE0, Off + S), ccl_subs_at(Subs, Off, Seen, Seen1),
        Lays = [lay(N, T, Off, empty)|Lays1]
    ;   ccl_plain_width(W0)
    ->  ccl_round_up(Bit0, ABits, B10), Off0 is B10 // 8, Al1 is max(Al0, A),
        (   Pk = abi(Ps), memberchk(N-Off, Ps) -> B1 is Off * 8
        ;   ccl_lang(cpp), ccl_empty_layout(T1) -> ccl_empty_subs(T1, Subs0), ccl_empty_step(Subs0, A, Seen, Off0, Off), B1 is Off * 8   % a plain member of an empty class past an empty subobject of its type (0.199)
        ;   ccl_lang(cpp), Seen \== [], ccl_class_empty_subs(T1, Subs0), Subs0 \== [] -> ccl_empty_step(Subs0, A, Seen, Off0, Off), B1 is Off * 8   % ... and a base or a member of a class that is not empty, past one of the empty subobjects IN it (0.235, ccl_class_empty_subs/2)
        ;   Off = Off0, B1 = B10 ),
        ( ccl_overlapping(N, W0), ccl_overlap_size(T1, S, DS) -> Bit1a is B1 + DS * 8, ccl_base_extent(N, T1, S, SE), EE1 is max(EE0, Off + SE) ; Bit1a is B1 + S * 8, EE1 = EE0 ), ( Pk = abi(_) -> Bit1 is max(Bit0, Bit1a) ; Bit1 = Bit1a ),   % a base or a `[[no_unique_address]]' member of a class that is no POD takes its DATA size (0.135, below)
        (   ccl_empty_layout(T1) -> ccl_empty_subs(T1, Subs), ccl_subs_at(Subs, Off, Seen, Seen1)   % a plain member of an empty class is an empty subobject too, and its byte is in the way of a marked one of its type
        ;   ccl_lang(cpp), ccl_class_empty_subs(T1, Subs), Subs \== [] -> ccl_subs_at(Subs, Off, Seen, Seen1)   % ... and so are the empty subobjects in a base or a member that is not empty (0.235)
        ;   Seen1 = Seen ),
        Lays = [lay(N, T, Off, none)|Lays1]
    ;   ccl_bit_width(W0, W), Seen1 = Seen, EE1 = EE0,
        ccl_bit_place(Pk, T1, N, W, S, Bit0, Start, FA), Al1 is max(Al0, FA),
        (   W =:= 0 -> Bit1 = Start, Lays = Lays1
        ;   UnitStart is (Start // ABits) * ABits, Off is UnitStart // 8, BOff is Start - UnitStart,
            Bit1 is Start + W,
            Lays = [lay(N, T, Off, bits(BOff, W, S))|Lays1] ) ),
    ccl_empty_bases_at(All, N, Bit1, Al1, Seen1, EE1, Seen2, EE2, Al2, Lays1, Lays2),   % the empty bases after this one (0.235)
    ccl_members_layout_(Ms, Bit1, Al2, acc(Seen2, EE2, Pk, All), Lays2, Bits, Al, EE).
%% A LAYOUT IS OVER DATA MEMBERS: a C++ class's tag carries its constructors, methods and typedefs beside them, and
%% a nested one reaches the layout as the reader gave it -- libc++'s `union __rep' has three constructors.
ccl_members_layout_([_|Ms], Bit0, Al0, Acc, Lays, Bits, Al, EE) :- ccl_members_layout_(Ms, Bit0, Al0, Acc, Lays, Bits, Al, EE).
%% A PACKED STRUCT'S MEMBER (GCC's `packed', 0.203; clang's FieldPacked) is aligned at one, or at what its own `aligned' says, and a
%% packed bitfield lies at the next bit, whatever unit of its type it crosses -- a zero-width one moves nothing there, as clang lays it
ccl_member_align(packed, T1, A0, A) :- ccl_nonpod_field(T1), \+ once(catch(pp_os(darwin), _, fail)), !, A = A0.
ccl_member_align(packed, T1, _, A) :- !, ccl_packed_align(T1, A).
ccl_member_align(packed_cap(K), T1, A0, A) :- !, ccl_member_align(packed, T1, A0, A1), A is min(A1, K).
ccl_member_align(pack(K), _, A0, A) :- !, A is min(A0, K).   % #pragma pack(N) (1.6.82): the lesser of its own and N
ccl_member_align(_, _, A, A).
%% A MEMBER OF A CLASS THAT IS NO POD IS NOT PACKED (0.203; clang's FieldPacked since its ABI 16, but on Apple's platforms): a packed
%% struct's member of a class that is no POD for the purpose of layout keeps its alignment, unless the class or the member says
%% `packed': `struct __attribute__((packed)) H { char c; NP n; }' over a class with a user-provided constructor lays n at four, as
%% clang does, where it lay at one. An ARRAY of such a class is packed: its type is no class, as clang asks it
ccl_nonpod_field(base(Q, [K])) :- ( K = struct(_, Ms) ; K = union(_, Ms) ), !, Ms \== none, memberchk('$nonpod', Ms), \+ memberchk(packed(_), Ms), \+ memberchk(packed, Q).
ccl_packed_align(T, A) :- ( T = base(Q, _) ; T = ptr(Q, _) ), !, ccl_q_align(Q, 1, A).
ccl_packed_align(arr(_, E), A) :- !, ( ccl_resolve_type(E, E1) -> ccl_packed_align(E1, A) ; A = 1 ).
ccl_packed_align(_, 1).
%% A BIT-FIELD'S FIRST BIT AND THE ALIGNMENT THAT IT GIVES ITS RECORD (1.6.255; clang's LayoutBitField): its type's alignment, or what its own `aligned' says; `packed' takes the type's
%% away but where the width is zero, and `#pragma pack(N)' caps it there alone and never moves a field. One that would cross its type's size starts at its alignment, one of a width of zero ends the
%% unit, one with an `aligned' of its own starts there. An unnamed one gives the record no alignment, but on AArch64's Linux. `struct { short a : 9; char : 0; char b : 4; }
%% __attribute__((packed))' had b in a's byte, and `struct { long long : 6; short f : 9; }' was 8 bytes for clang's 2
ccl_bit_place(_, _, _, W, S, Bit0, Start, FA) :- W > S * 8, !, ( W >= 64 -> FA = 8 ; W >= 32 -> FA = 4 ; W >= 16 -> FA = 2 ; FA = 1 ), B is FA * 8, ccl_round_up(Bit0, B, Start).   % ... past its type's bits (C++'s; the ABI's 2.4), as the largest integer type of no more bits, whatever the packing
ccl_bit_place(Pk, T1, N, W, S, Bit0, Start, FA) :- ( ( T1 = base(Q, _) ; T1 = ptr(Q, _) ) -> true ; Q = [] ), ( T1 = base(_, Sp) -> T2 = base([], Sp) ; T2 = T1 ), ccl_size_align(T2, _, NA), ccl_q_align(Q, 0, X), ( ccl_packed_field(Pk, T1) -> P = yes ; P = no ),
    ( ( Pk = pack(K) ; Pk = packed_cap(K) ), W > 0 -> Cap = K ; Cap = 0 ), ( P == yes, W > 0 -> A1 = X ; A1 is max(NA, X) ), ( Cap =:= 0 -> A2 is max(1, A1) ; P == yes -> A2 is min(max(NA, X), Cap) ; A2 is min(A1, Cap) ), B is A2 * 8,
    ( W =:= 0 -> ccl_round_up(Bit0, B, Start) ; Cap =:= 0, \+ ( P == yes, X =:= 0 ), (Bit0 mod B) + W > S * 8 -> ccl_round_up(Bit0, B, Start) ; X > 0, ( Cap =:= 0 ; X =< Cap ) -> XB is X * 8, ccl_round_up(Bit0, XB, Start) ; Start = Bit0 ),
    ( N == anon, \+ ccl_zero_width_aligns -> FA = 1 ; FA = A2 ).
ccl_packed_field(packed, _) :- !.
ccl_packed_field(packed_cap(_), _) :- !.
ccl_packed_field(_, T1) :- ( T1 = base(Q, _) ; T1 = ptr(Q, _) ), memberchk(packed, Q), !.
ccl_empty_tag(base(_, [struct(Tag, _)]), Tag) :- !.
ccl_empty_tag(base(_, [union(Tag, _)]), Tag) :- !.
ccl_empty_tag(T, T).
ccl_empty_offset(Subs, A, Bit0, Seen, Off) :-
    (   \+ ccl_subs_clash(Subs, 0, Seen) -> Off = 0
    ;   Bytes is (Bit0 + 7) // 8, ccl_round_up(Bytes, A, C0), ccl_empty_step(Subs, A, Seen, C0, Off) ).
ccl_empty_step(Subs, A, Seen, C, Off) :- ( ccl_subs_clash(Subs, C, Seen) -> C1 is C + A, ccl_empty_step(Subs, A, Seen, C1, Off) ; Off = C ).
%% THE EMPTY SUBOBJECTS OF AN EMPTY CLASS (0.198; the Itanium ABI 2.4 II.3 counts every one, clang's EmptySubobjectMap): the class
%% itself at 0 and, inside it, each of its own empty members at its offset, so that `struct T { [[no_unique_address]] E e;
%% [[no_unique_address]] H h; }' over `struct H { [[no_unique_address]] E e; }' lays h at 1, H's E being in the way at 0, as
%% clang++ lays it -- the top tag alone was asked, and h lay at 0
ccl_empty_subs(T1, [Tag-0|Subs]) :- ccl_empty_tag(T1, Tag),
    (   ( T1 = base(_, [struct(_, Ms)]) ; T1 = base(_, [union(_, Ms)]) ), is_list(Ms), memberchk(member(_, _, _), Ms), ccl_members_layout_nocache(Ms, Lays, _, _, _)
    ->  findall(Tg-R1, ( member(lay(_, MT, O, empty), Lays), ccl_resolve_type(MT, MT1), ccl_empty_subs(MT1, Ss), member(Tg-R, Ss), R1 is O + R ), Subs0)
    ;   Subs0 = [] ),
    (   ( T1 = base(_, [struct(_, Ms1)]) ; T1 = base(_, [union(_, Ms1)]) ), is_list(Ms1) -> ccl_empty_seed(Ms1, BSubs), append(BSubs, Subs0, Subs)   % ... and its own empty bases' at 0 (0.199)
    ;   Subs = Subs0 ).
ccl_subs_at([], _, Seen, Seen).
ccl_subs_at([Tg-R|Ss], Off, Seen0, [Tg-O|Seen]) :- O is Off + R, ccl_subs_at(Ss, Off, Seen0, Seen).
%% THE EMPTY SUBOBJECTS OF A CLASS THAT IS NOT EMPTY (0.235; the Itanium ABI 2.4 II.3, clang's EmptySubobjectMap): its empty bases at
%% offset 0 and each empty member at its offset, with theirs, and those inside each base or member of a class at that one's offset. A
%% base or a member that is not empty is placed where none of them meets an empty subobject of its type already there, on by its
%% alignment, and they are in the way of what follows ([intro.object]/9: two subobjects of one type are never at one address): `struct
%% X : E, Y { int x; }' over `struct Y : E { int y; }' lays Y at 4, its E apart from X's own at 0, in twelve bytes, as clang lays it,
%% where Y lay at 0, its E at X's, in eight. A union's members are no such subobjects
ccl_class_empty_subs(T1, Subs) :- T1 = base(_, [struct(_, Ms)]), is_list(Ms), memberchk(member(_, _, _), Ms), \+ ccl_empty_layout(T1),
    ccl_cached('$ccl_esubcache', Ms, Subs, ccl_class_empty_subs_(Ms, Subs)).
ccl_class_empty_subs_(Ms, Subs) :- ccl_members_layout(Ms, Lays, _, _, _),   % the empty bases' places among them (`$empty'(Tag)')
    findall(Tg-R1, ( member(lay(_, MT, O, K), Lays), K \= bits(_, _, _), catch(ccl_resolve_type(MT, MT1), _, fail),
                     ( ccl_empty_layout(MT1) -> ccl_empty_subs(MT1, Ss) ; ccl_class_empty_subs(MT1, Ss) ), member(Tg-R, Ss), R1 is O + R ), Subs).
ccl_subs_clash(Subs, C, Seen) :- member(Tg-R, Subs), O is C + R, memberchk(Tg-O, Seen), !.
ccl_plain_width(none).
ccl_plain_width(no_unique_address).                                              % the mark is no bitfield width: a member carrying it over a type with bytes lies where it always did
%% A POTENTIALLY-OVERLAPPING SUBOBJECT ([intro.object]/7: a base sub-object, `$base' and `$base$K', or a `[[no_unique_address]]'
%% member) of a class that is NOT A POD FOR THE PURPOSE OF LAYOUT takes only its DATA SIZE, the bytes up to the end of its last data
%% member, and what follows lies in its TAIL PADDING (the Itanium ABI 2.4 II.2, measured against clang 18 and 21; 0.135): `struct D :
%% B { int y; }' over `struct B { virtual int f(); int x; }' lays y at 12 and is sixteen bytes, where it lay at 16 in twenty-four;
%% `struct B { B() {} int a; char c; }; struct D : B { char d; }' lays d at 5. A POD keeps its whole size (the desugaring decides
%% which class is one and marks the other `$nonpod', cpp_layout_pod/7); the class's own size still covers the sub-object's.
ccl_overlapping(_, no_unique_address) :- !.
ccl_overlapping(N, _) :- atom(N), ( N == '$base' -> true ; sub_atom(N, 0, 6, _, '$base$') ), !.
ccl_overlapping(N, _) :- atom(N), ( N == '$vb' -> true ; sub_atom(N, 0, 4, _, '$vb$') ), !.   % ... and a VIRTUAL base the class holds (0.235): the next one lies in its tail padding, as clang lays it
ccl_overlap_size(T1, S, DS) :- once(ccl_part_size(T1, DS)), DS > 0, DS < S.
ccl_part_size(T1, DS) :- ccl_data_size(T1, DS0), ccl_empties_end(T1, EE), DS is max(DS0, EE).
%% ... its NON-VIRTUAL SIZE, which covers its empty members and bases (1.6.214; clang's getNonVirtualSize, max(it, the data size) for a marked
%% member): `struct W { W(); char c; [[no_unique_address]] E a, b; }; struct Z : W { char m; };' lays m at 2, past b, where it lay at 1, WRONG WITH NO WORD
ccl_empties_end(T1, EE) :- T1 = base(_, [struct(_, Ms)]), is_list(Ms), memberchk('$nonpod', Ms), !, ccl_members_layout(Ms, Lays, _, _),
    findall(X, ( member(lay(N, T, O, empty), Lays), N \= '$vempty'(_), catch(ccl_size_of(T, S), _, fail), X is O + S ), Xs), max_list([0|Xs], EE).
ccl_empties_end(_, 0).
%% ... AND A BASE'S EXTENT IN THE CLASS'S SIZE IS ITS NON-VIRTUAL SIZE (0.235; the Itanium ABI 2.4 II.2): the empty virtual bases a
%% base laid whole holds at its end are none of it -- the 0.110 model's virtual first base `C2' over `C2 : C0, C1' and `C1 : virtual
%% C0' holds its virtual C0 at 16, past the plain one at 0, and `C3 : virtual C2' was 40 bytes for clang's 32
ccl_base_extent(N, T1, S, SE) :- atom(N), ( N == '$base' ; sub_atom(N, 0, 6, _, '$base$') ), T1 = base(_, [struct(_, Ms)]), is_list(Ms),
    memberchk(member(_, VN, no_unique_address), Ms), atom(VN), sub_atom(VN, 0, 3, _, '$vb'), !,
    findall(M, ( member(M, Ms), \+ ( M = member(_, VN1, no_unique_address), atom(VN1), sub_atom(VN1, 0, 3, _, '$vb') ) ), Ms1), ccl_members_layout(Ms1, _, SE, _).
ccl_base_extent(_, _, S, S).
%% THE DATA SIZE of a type (the ABI's dsize; clang's `__datasizeof'): a class that is no POD, its bytes up to the end of its last
%% data member (an empty one's 0); any other type, and a diamond path's base-subobject form (its size is its data size already),
%% its whole size
ccl_data_size(T, DS) :- ccl_resolve_type(T, T1),
    (   T1 = base(_, [struct(_, Ms)]), Ms \== none, memberchk('$nonpod', Ms), \+ memberchk(virtual_base_of(_), Ms) -> ccl_members_layout(Ms, _, _, _, DS)
    ;   ccl_size_align(T1, DS, _) ).
%% AN EMPTY CLASS IS ONE WITH NO DATA MEMBERS AT ALL ([class]/4) -- the same test `ccl_class_size' asks, and
%% written once. NOT "lays out to zero": `ccl_members_layout_' SKIPS a member whose type it cannot size yet (its
%% last clause takes anything), so a class whose members are not resolvable at the moment of asking lays out to
%% zero and would read as empty. libc++'s compressed pair marks `__rep_' ITSELF with `[[no_unique_address]]', and
%% by the weaker test basic_string's 24-byte union became a member of no bytes -- the struct came out
%% `{ {}, padding, {}, {} }' with no `__rep_' in it, every string was its own first byte, and `a + ", "' was empty.
ccl_empty_layout(T) :- ( T = base(_, [struct(_, Ms)]) ; T = base(_, [union(_, Ms)]) ), Ms \== none, ccl_no_data_members(Ms).
ccl_no_data_members(Ms) :- \+ ( member(member(T, _, W), Ms), \+ ccl_empty_data_member(T, W) ).
%% ... AND AN EMPTY DATA MEMBER IS NO DATA (0.198; the Itanium ABI's term: a `[[no_unique_address]]' member of empty class type;
%% [meta.unary.prop]'s is_empty: "subobjects of zero size"): libc++'s `__movable_box<F>' of a captureless lambda holds only such a
%% member, `__movable_box_holder<F>', which holds only one of F, and each was a class of one byte where clang++ lays none --
%% `transform_view' over a lambda sixteen bytes for clang++'s eight, `struct P { [[no_unique_address]] H h; int *p; }' over
%% `struct H { [[no_unique_address]] E e; }' sixteen for eight. The member's type resolved for real: one that does not resolve is data
ccl_empty_data_member(T, W) :- W == no_unique_address, catch(ccl_resolve_type(T, T1), _, fail), ccl_empty_layout(T1).
ccl_bit_width(int(W), W) :- !.
ccl_bit_width(W, W) :- integer(W), !.
ccl_bit_width(E, W) :- ccl_const_eval(E, W0), integer(W0), !, W is max(0, W0).   % a negative width, refused at its member, lays nothing (1.6.214): the build ended in an evaluation error, with none of clang's words
ccl_bit_width(E, W) :- ccl_lang(cpp), compound(E), nb_getval('$cpp_in_lib', no), ck_sub_term(S, E), nonvar(S), S = scoped(_, _), catch(cpp_unevaluated(( cpp_expr(none, E, E1), cpp_const_int(E1, W) )), _, fail), integer(W), !.   % ... a name with its scope among them (1.6.218): `unsigned x : std::is_constant_evaluated() ? 4 : 5;', `int b : n::f(3);'
ccl_bit_width(E, W) :- ccl_lang(cpp), catch(cpp_const_int(E, W), _, fail), integer(W).   % C++'s of a constexpr function's call (1.6.196): the class is registered before the function is walked, and `struct Y { int bf : f8(3); int dm; };' was `no member named 'dm' in 'Y''
%% A PACKED UNION (GCC's `packed', 0.203) lays each member at alignment one, or at what its own `aligned' says, and a bitfield in
%% it takes the bytes its width needs, as clang lays it: `union __attribute__((packed)) { int a : 3; char c; }' is one byte
ccl_union_layout(Ms, S0, Al0, N, Al) :- ccl_ms_packing(Ms, Pk), ( ccl_ms_record(Ms) -> Pk1 = ms(Pk) ; Pk1 = Pk ), ccl_union_layout_(Ms, Pk1, S0, Al0, N, Al).
ccl_union_layout_([], _, S, Al, N, Al) :- ccl_round_up(S, Al, N).
ccl_union_layout_([member(T, _, W)|Ms], ms(Pk), S0, Al0, N, Al) :- !, ccl_resolve_type(T, T1), ccl_size_align(T1, S, A0),   % (1.6.196)
    ( \+ ccl_plain_width(W), ccl_bit_width(W, BW) -> ( BW =:= 0 -> SM = 1 ; SM = S ), A = 1 ; SM = S, ccl_member_align(Pk, T1, A0, A) ), S1 is max(S0, SM), Al1 is max(Al0, A), ccl_union_layout_(Ms, ms(Pk), S1, Al1, N, Al).
ccl_union_layout_([member(T, F, W)|Ms], Pk, S0, Al0, N, Al) :-
    ccl_resolve_type(T, T1), ccl_size_align(T1, S, A0), !,   % ONE answer (0.201): the clause below skipped a member it had laid, and backtracking gave a union of four bytes the data sizes 1 and 0
    ( \+ ccl_plain_width(W), ccl_bit_width(W, BW) -> ccl_bit_place(Pk, T1, F, BW, S, 0, _, A), SM is (BW + 7) // 8 ; ccl_member_align(Pk, T1, A0, A), SM = S ),   % (a bit-field's bytes alone, and an unnamed one's alignment none, 1.6.255)
    S1 is max(S0, SM), Al1 is max(Al0, A), ccl_union_layout_(Ms, Pk, S1, Al1, N, Al).
ccl_union_layout_([_|Ms], Pk, S0, Al0, N, Al) :- ccl_union_layout_(Ms, Pk, S0, Al0, N, Al).      % the data members alone, as above
ccl_round_up(X, A, Y) :- Y is ((X + A - 1) // A) * A.

%% ---- the tie, `x tie y' -------------------------------------------------------
%% `x tie y' declares x to live within y. The reader keeps it as the qualifier
%% tie(Y) in the OUTERMOST qualifier list of x's type -- through an array to
%% its element, through a function to its result, which is how a result is
%% tied to a parameter. The check reads it (library(ccl_check)); the lowering
%% and the layout never look at a qualifier, so it costs them nothing.
ccl_add_tie(Y, base(Q, S), base([tie(Y)|Q], S)) :- !.
ccl_add_tie(Y, ptr(Q, T), ptr([tie(Y)|Q], T)) :- !.
ccl_add_tie(Y, block(Q, T), block([tie(Y)|Q], T)) :- !.
ccl_add_tie(Y, arr(N, T0), arr(N, T)) :- !, ccl_add_tie(Y, T0, T).
ccl_add_tie(Y, fn(R0, Ps, V), fn(R, Ps, V)) :- !, ccl_add_tie(Y, R0, R).
ccl_add_tie(Y, ref(Q, T), ref([tie(Y)|Q], T)) :- !.   % C++: `node &at(scene &s, int i) tie s' (1.6.214): the tie was dropped with no word, so what the reference named was used after its object's memory was freed
ccl_add_tie(_, T, T).
%% the field that a tie names, `tie t->a' (1.6.214): the qualifier tie_field(Path) beside tie(t), the path as the check keys it
ccl_add_tie_field(F, base(Q, S), base([tie_field(F)|Q], S)) :- !.
ccl_add_tie_field(F, ptr(Q, T), ptr([tie_field(F)|Q], T)) :- !.
ccl_add_tie_field(F, block(Q, T), block([tie_field(F)|Q], T)) :- !.
ccl_add_tie_field(F, arr(N, T0), arr(N, T)) :- !, ccl_add_tie_field(F, T0, T).
ccl_add_tie_field(F, fn(R0, Ps, V), fn(R, Ps, V)) :- !, ccl_add_tie_field(F, R0, R).
ccl_add_tie_field(F, ref(Q, T), ref([tie_field(F)|Q], T)) :- !.
ccl_add_tie_field(_, T, T).
ccl_tie_field_of(fn(R, _, _), F) :- !, ccl_tie_field_of(R, F).
ccl_tie_field_of(arr(_, T), F) :- !, ccl_tie_field_of(T, F).
ccl_tie_field_of(T, F) :- ( T = base(Q, _) ; T = ptr(Q, _) ; T = block(Q, _) ; T = ref(Q, _) ), !, memberchk(tie_field(F), Q).
ccl_tie_of(base(Q, _), Y) :- memberchk(tie(Y), Q), !.
ccl_tie_of(ptr(Q, _), Y) :- memberchk(tie(Y), Q), !.
ccl_tie_of(block(Q, _), Y) :- memberchk(tie(Y), Q), !.
ccl_tie_of(ref(Q, _), Y) :- memberchk(tie(Y), Q), !.
ccl_tie_of(arr(_, T), Y) :- !, ccl_tie_of(T, Y).
ccl_tie_of(fn(R, _, _), Y) :- !, ccl_tie_of(R, Y).
%% an ASM LABEL, `int f(void) __asm__("g")' (0.194): the declared name's symbol, kept as the qualifier asm(Name, Sym) where a
%% tie is kept -- through an array to its element, through a function to its result; the lowering spells it (ir_gname/3).
%% It names its OWNER: a type taken from the declaration -- `auto g = strtol(s, 0, 10);', `__typeof__ (strtol) h;' --
%% carries the qualifier and is no label of the new name, as an asm label belongs to a declaration and not to its type
ccl_add_asm(N, S, base(Q, B), base([asm(N, S)|Q], B)) :- !.
ccl_add_asm(N, S, ptr(Q, T), ptr([asm(N, S)|Q], T)) :- !.
ccl_add_asm(N, S, arr(K, T0), arr(K, T)) :- !, ccl_add_asm(N, S, T0, T).
ccl_add_asm(N, S, fn(R0, Ps, V), fn(R, Ps, V)) :- !, ccl_add_asm(N, S, R0, R).
ccl_add_asm(N, S, ref(Q, T0), ref(Q, T)) :- !, ccl_add_asm(N, S, T0, T).   % a function that returns a reference (1.6.196): `int &g(int *) __asm__("foo")' kept no label, an undefined symbol
ccl_add_asm(N, S, rref(Q, T0), rref(Q, T)) :- !, ccl_add_asm(N, S, T0, T).
ccl_add_asm(_, _, T, T).
%% GCC's weak, alias and section where the asm label stands (1.6.40, ccl_gattr_take/2), and read back by the lowering
ccl_add_gattr(cc(K), T0, T) :- !, ( ccl_add_cc(K, T0, T1) -> T = T1 ; T = T0 ).   % a calling convention is the function type's (1.6.196)
ccl_add_gattr(G, base(Q, B), base([gattr(G)|Q], B)) :- !.
ccl_add_gattr(G, ptr(Q, T), ptr([gattr(G)|Q], T)) :- !.
ccl_add_gattr(G, block(Q, T), block([gattr(G)|Q], T)) :- !.   % clang's block (1.6.214)
ccl_add_gattr(G, arr(K, T0), arr(K, T)) :- !, ccl_add_gattr(G, T0, T).
ccl_add_gattr(G, fn(R0, Ps, V), fn(R, Ps, V)) :- !, ccl_add_gattr(G, R0, R).
ccl_add_gattr(G, T0, T) :- ( T0 = ref(Q, T1), T = ref([gattr(G)|Q], T1) ; T0 = rref(Q, T1), T = rref([gattr(G)|Q], T1) ), is_list(Q), \+ \+ memberchk(G, [fattr(_), deprecated(_, _), nnull(_, _), rnnull(_), sentinel(_, _), enif(_, _, _)]), !.   % a function's that gives a reference (1.6.196)
ccl_add_gattr(_, T, T).
ccl_add_cc(K, fn(R0, Ps, V), fn(R, Ps, V)) :- !, ( ccl_gattr_of(R0, cc(_)) -> R = R0 ; ccl_add_cc_q(R0, K, R) ).
ccl_add_cc(K, ptr(Q, T0), ptr(Q, T)) :- !, ccl_add_cc(K, T0, T).
ccl_add_cc(K, ref(Q, T0), ref(Q, T)) :- !, ccl_add_cc(K, T0, T).
ccl_add_cc(K, rref(Q, T0), rref(Q, T)) :- !, ccl_add_cc(K, T0, T).
ccl_add_cc(K, memptr(C, Q, T0), memptr(C, Q, T)) :- !, ccl_add_cc(K, T0, T).
ccl_add_cc(K, arr(N, T0), arr(N, T)) :- ccl_add_cc(K, T0, T).
ccl_add_cc_q(base(Q, B), K, base([gattr(cc(K))|Q], B)).
ccl_add_cc_q(ptr(Q, T), K, ptr([gattr(cc(K))|Q], T)).
%% AN OPERAND SPELLED AS CLANG'S WORDS PRINT IT (1.6.41; a typeof's and a decltype's in a void variable's words): a name, an integer
%% literal, a call of a name over such operands; since 1.6.196 each operator too (clang's StmtPrinter), the parentheses those that the precedences ask,
%% since the tree has not the written ones, and a comma operator's its own, `(1 , 2)'
ccl_spell_operand(E, S) :- ccl_spell_at(E, 0, S).
ccl_spell_at(id(N), _, N) :- atom(N), !.
ccl_spell_at(int(K), _, K) :- integer(K), !.
ccl_spell_at(call(id(F), As), _, S) :- atom(F), !, ccl_spell_operands(As, Ss), atomic_list_concat(Ss, ', ', A), atomic_list_concat([F, '(', A, ')'], S).
ccl_spell_at(member(E, M), _, S) :- atom(M), !, ccl_spell_at(E, 15, A), atomic_list_concat([A, '.', M], S).
ccl_spell_at(arrow(E, M), _, S) :- atom(M), !, ccl_spell_at(E, 15, A), atomic_list_concat([A, '->', M], S).
ccl_spell_at(index(E, I), _, S) :- !, ccl_spell_at(E, 15, A), ccl_spell_at(I, 0, B), atomic_list_concat([A, '[', B, ']'], S).
ccl_spell_at(E, P, S) :- E =.. [K, A], memberchk(K-Op, [neg-'-', pos-'+', not-'!', bitnot-'~', addr-'&', deref-'*', preinc-'++', predec-'--']), !, ccl_spell_at(A, 14, X), atom_concat(Op, X, S0), ccl_spell_in(14, P, S0, S).
ccl_spell_at(E, _, S) :- E =.. [K, A], memberchk(K-Op, [postinc-'++', postdec-'--']), !, ccl_spell_at(A, 15, X), atom_concat(X, Op, S).
ccl_spell_at(cast(T, A), P, S) :- !, ck_c_type_text(T, X), ccl_spell_at(A, 14, Y), atomic_list_concat(['(', X, ')', Y], S0), ccl_spell_in(14, P, S0, S).
ccl_spell_at(sizeof_type(T), _, S) :- !, ck_c_type_text(T, X), atomic_list_concat(['sizeof(', X, ')'], S).
ccl_spell_at(bin(Op, A, B), P, S) :- ccl_binop_level(Op, Q), !, Q1 is Q + 1, ccl_spell_at(A, Q, X), ccl_spell_at(B, Q1, Y), atomic_list_concat([X, ' ', Op, ' ', Y], S0), ccl_spell_in(Q, P, S0, S).
ccl_spell_at(cond(C, A, B), P, S) :- !, ccl_spell_at(C, 4, X), ccl_spell_at(A, 0, Y), ccl_spell_at(B, 3, Z), atomic_list_concat([X, ' ? ', Y, ' : ', Z], S0), ccl_spell_in(3, P, S0, S).
ccl_spell_at(comma(A, B), _, S) :- !, ccl_spell_at(A, 1, X), ccl_spell_at(B, 1, Y), atomic_list_concat(['(', X, ' , ', Y, ')'], S).
ccl_spell_in(Q, P, S0, S) :- ( Q >= P -> S = S0 ; atomic_list_concat(['(', S0, ')'], S) ).
ccl_binop_level(Op, L) :- member(L-Ops, [13-['*', '/', '%'], 12-['+', '-'], 11-['<<', '>>'], 9-['<', '>', '<=', '>='], 8-['==', '!='], 7-['&'], 6-['^'], 5-['|'], 4-['&&'], 3-['||']]), memberchk(Op, Ops), !.
ccl_spell_operands([], []).
ccl_spell_operands([A|As], [S|Ss]) :- ccl_spell_operand(A, S), ccl_spell_operands(As, Ss).
ccl_gattr_of(base(Q, _), G) :- memberchk(gattr(G), Q), !.
ccl_gattr_of(ptr(Q, _), G) :- memberchk(gattr(G), Q), !.
ccl_gattr_of(block(Q, _), G) :- memberchk(gattr(G), Q), !.
ccl_gattr_of(ref(Q, _), G) :- is_list(Q), memberchk(gattr(G), Q), !.
ccl_gattr_of(rref(Q, _), G) :- is_list(Q), memberchk(gattr(G), Q), !.
ccl_gattr_of(arr(_, T), G) :- !, ccl_gattr_of(T, G).
ccl_gattr_of(fn(R, _, _), G) :- ccl_gattr_of(R, G).
ccl_asm_of(base(Q, _), N, S) :- memberchk(asm(N, S), Q), !.
ccl_asm_of(ptr(Q, _), N, S) :- memberchk(asm(N, S), Q), !.
ccl_asm_of(ref(_, T), N, S) :- !, ccl_asm_of(T, N, S).
ccl_asm_of(rref(_, T), N, S) :- !, ccl_asm_of(T, N, S).
ccl_asm_of(arr(_, T), N, S) :- !, ccl_asm_of(T, N, S).
ccl_asm_of(fn(R, _, _), N, S) :- !, ccl_asm_of(R, N, S).
%% GCC'S `constructor' AND `destructor' (1.6.8): a function's mark, the qualifier gnu_init(K, Prio) where a tie is kept, on its
%% result, once each
ccl_add_init(K, P, base(Q, B), base(Q1, B)) :- !, ( memberchk(gnu_init(K, P), Q) -> Q1 = Q ; Q1 = [gnu_init(K, P)|Q] ).
ccl_add_init(K, P, ptr(Q, T), ptr(Q1, T)) :- !, ( memberchk(gnu_init(K, P), Q) -> Q1 = Q ; Q1 = [gnu_init(K, P)|Q] ).
ccl_add_init(_, _, T, T).
ccl_init_of(T, Is) :- ( T = base(Q, _) ; T = ptr(Q, _) ), !, findall(K-P, member(gnu_init(K, P), Q), Is).
ccl_init_of(_, []).
%% A FUNCTION THAT DOES NOT RETURN (1.6.15; library(ccl_syntax)'s ccl_noreturn_note/1): the qualifier `noreturn' on its result,
%% once, where a constructor's mark is kept -- a result of no base type takes none, as no program asks it; ccl_noreturn_type/1
%% of a function's type. A pointer to a function is the pointer's declared type: one declared without the mark calls a function
%% that may return, as clang has it
ccl_add_noreturn(base(Q, B), base(Q1, B)) :- !, ( memberchk(noreturn, Q) -> Q1 = Q ; Q1 = [noreturn|Q] ).
ccl_add_noreturn(T, T).
ccl_noreturn_type(fn(base(Q, _), _, _)) :- memberchk(noreturn, Q), !.
ccl_noreturn_type(ptr(_, F)) :- nonvar(F), F = fn(_, _, _), ccl_noreturn_type(F).   % a pointer to a function that does not return, GCC's attribute on the pointer's declaration (1.6.129)
%% the label of a name at file scope, from ANY of its declarations: a prototype's is its definition's (`int f(int)
%% __asm__("g"); int f(int x) { ... }' defines @g) and an extern's its definition's, as GCC and clang have it. The answer,
%% a miss among them, is kept per name, since the lowering asks it of every global it names
ccl_asm_label(N, S) :- atom(N), nb_current('$ccl_asm:', _), ccl_cached_named('$ccl_asm:', N, S, ccl_asm_search(N, S)).
ccl_asm_search(N, S) :- ccl_tab_member('$ccl_gscope', N, T), ccl_asm_of(T, N, S), !.
%% a struct (or union) with an own member, at any depth held by value: its copy
%% would own the same memory twice, so clone refuses it
ccl_has_own_member(T) :- ccl_members_of(T, Ms), member(member(MT, _, _), Ms), ( ccl_own_quals(MT) -> true ; ccl_has_own_member(MT) ), !.
ccl_own_quals(ptr(Q, B)) :- ( memberchk(own, Q) ; B = base(Q2, _), memberchk(own, Q2) ), !.
ccl_own_quals(base(Q, _)) :- memberchk(own, Q), !.
ccl_own_quals(arr(_, T)) :- ccl_own_quals(T), !.
%% A TYPE WHOSE VALUE HOLDS A POINTER TO MEMORY (0.274), for a macro author: a pointer but to a function, an array of
%% such, a struct or a union with such a member at any depth -- what a container of plain values does not take
%% (ccllib's vector, CCLLIB.md's open decision 2)
ccl_holds_pointer(T) :- catch(ccl_resolve_type(T, T1), _, fail), ccl_holds_pointer_(T1).
ccl_holds_pointer_(ptr(_, F)) :- !, \+ catch(ccl_resolve_type(F, fn(_, _, _)), _, fail).
ccl_holds_pointer_(arr(_, E)) :- !, ccl_holds_pointer(E).
ccl_holds_pointer_(T) :- catch(ccl_members_of(T, Ms), _, fail), member(member(MT, _, _), Ms), ccl_holds_pointer(MT), !.
%% C: A COMMA, A CONDITIONAL, AN ASSIGNMENT AND A STEP ARE NO LVALUES (C17 6.5.15, 6.5.16/3, 6.5.17, 6.5.2.4 and
%% 6.5.3.1; 1.6.13): an assignment to one, a step of one and its address are refused in clang's words, by the
%% lowering's assignment and step (ir_c_assignable/1) and by the check's address (ck_expr/3). C++ takes three of them for
%% lvalues, and a conditional of two (ir_effect_lvalue/1, ir_cond_arm/1). A MEMBER OF ONE IS NONE EITHER, nor a member
%% of a call's value (C17 6.5.2.3/3: the member of an lvalue is one): `(g(), s).m', `(c ? s : t).m' and `f().m' are
%% values, taken by the member's value road (ir_lval_/4), and an assignment to one is refused. NOR IS A CALL'S VALUE
%% (C17 6.5.2.2/5, footnote; 1.6.14): `h() = 4' and `h()++' ran, the value stored into a temporary, and `&h()' was `plain
%% pointer not consumed' at the function's end, where clang refuses each at its line
ccl_c_no_lvalue(E) :- ccl_lang(c), ccl_c_rvalue_form(E), !.
ccl_void_typed(T) :- nonvar(T), T \== unknown, catch(once(ccl_resolve_type(T, R)), _, fail), R = base(_, [void]), !.   % a void type (1.6.14), the resolver's first answer
%% a throw-expression as an arm of a conditional, the desugaring's alone or the last of the statement expression that makes
%% its object (1.6.14): no type is asked of the reader's
ccl_throw_arm(E) :- ( E = eh_throw(_, _, _) ; E = eh_rethrow ), !.
ccl_throw_arm(stmt_expr(block(Is))) :- is_list(Is), last(Is, expr(_, E)), ccl_throw_arm(E).
ccl_c_rvalue_form(comma(_, _)).
ccl_c_rvalue_form(cond(_, _, _)).
ccl_c_rvalue_form(assign(_, _, _)).
ccl_c_rvalue_form(preinc(_)).
ccl_c_rvalue_form(predec(_)).
ccl_c_rvalue_form(postinc(_)).
ccl_c_rvalue_form(postdec(_)).
ccl_c_rvalue_form(call(_, _)).
%% AN OPERATOR'S VALUE IS NONE EITHER (1.6.22; C17 6.5.3.2 to 6.5.14): `(p * q).a' over two structs was refused
%% `lvalue(bin(...))', where clang says `invalid operands to binary expression', which the member's value road gives now
%% (ir_lval_/4 of a member); `(a + b) = 3' and `&(a + b)' are refused in clang's words
ccl_c_rvalue_form(bin(_, _, _)).
ccl_c_rvalue_form(neg(_)).
ccl_c_rvalue_form(pos(_)).
ccl_c_rvalue_form(not(_)).
ccl_c_rvalue_form(bitnot(_)).
ccl_c_rvalue_form(cast(_, _)).
ccl_c_rvalue_form(addr(_)).
ccl_c_rvalue_form(member(stmt_expr(block([expr(0, _)])), _)).   % `s->m' over a record, whose object clang reads (1.6.214, ir_rc_dots/4)
ccl_c_rvalue_form(member(E, _)) :- ccl_c_rvalue_form(E).
ccl_c_rvalue_form(X) :- compound(X), functor(X, F, 1), memberchk(F, [sizeof, sizeof_type, alignof_expr, alignof_type]).   % nor a sizeof's value (1.6.214): `sizeof(int) = 3' was `not lowered yet'
ccl_c_rvalue_form(X) :- compound(X), X =.. [F, V], memberchk(F, [int, uint, long, ulong, llong, ullong, float, ldbl, chr]), atomic(V).   % A LITERAL IS NO LVALUE (1.6.76; C17 6.5.1/4, 6.4.4): `&5' was the safe part's `plain pointer not consumed', a string literal aside, which is one
%% THE CONDITIONS OF CLANG'S `enable_if' ON A FUNCTION (1.6.196; ccl_enif_put/4), of its parameters, or none; and whether each is a
%% constant that is not zero over a call's arguments, each converted to its parameter's type: one that is no constant holds not
ccl_enif_of(Ps, Cs) :- Ps = [_|_], append(_, [P], Ps), !, compound(P), arg(1, P, T), compound(T), arg(1, T, Q), is_list(Q), memberchk(gattr(enif(Cs0)), Q), Cs = Cs0.
ccl_enif_holds(Cs, Ps, As) :- \+ ccl_enif_miss(Cs, Ps, As, _).
ccl_enif_miss(Cs, Ps, As, M) :- findall(N-T, ( nth0(I, Ps, P), arg(1, P, T0), ccl_enif_bare(T0, T), atom_concat('$fp', I, N) ), NTs), ir_diagif_map(NTs, As, Map), member(c(E0, M, _), Cs), ir_diagif_put(E0, Map, E), \+ ccl_enif_true(E), !.   % the first one's words, clang's `candidate disabled: M'
ccl_enif_taut(Cs) :- \+ ( member(c(E, _, _), Cs), \+ ccl_enif_true(E) ).
ccl_enif_true(E0) :- ( ccl_lang(cpp) -> ccl_enif_null(E0, E), ( catch(cpp_const_bool(E, V), _, fail) -> V == true ; ir_diagif_true(E) ) ; ir_diagif_true(E0) ), !.
ccl_enif_null(E0, E) :- ( E0 == nullptr -> E = int(0) ; compound(E0) -> E0 =.. [F|Xs], findall(Y, ( member(X, Xs), ccl_enif_null(X, Y) ), Ys), E =.. [F|Ys] ; E = E0 ).
ccl_enif_off(Ps0, Ps) :- append(Ps1, [P0], Ps0), !, P0 =.. [param, T0|Xs], ccl_enif_bare(T0, T), P =.. [param, T|Xs], append(Ps1, [P], Ps).
%% clang's pass_object_size of a parameter's type (1.6.196, ccl_pos_note/4), and the type without it
ccl_pos_of(ptr(Q0, X), K, Dy, ptr(Q, X)) :- is_list(Q0), memberchk(gattr(pos(_, _, _)), Q0), !, member(gattr(pos(K, Dy, _)), Q0), !, findall(Y, ( member(Y, Q0), Y \= gattr(pos(_, _, _)) ), Q).
ccl_enif_bare(T0, T) :- T0 =.. [F, Q0|Xs], is_list(Q0), !, findall(X, ( member(X, Q0), X \= gattr(enif(_)) ), Q), T =.. [F, Q|Xs].
ccl_enif_bare(T, T).
%% A CALL OF AN OVERLOADED NAME IN C (1.6.196; clang's Attributes in Clang, overloadable: C++'s ranking, with two ranks more, a
%% conversion that C alone has, `void *' to `int *' and a pointer to an incompatible type): ccl_ovl_pick(Name, Args, R), R ok(Symbol),
%% ambiguous(Cands) or none(Cands), each candidate o(Name, Symbol, Type); a name that a block's object hides is none of it. A
%% function that has the name with no attribute is a candidate by its plain name
ccl_ovl_pick(F, As, R) :- atom(F), nb_current('$ccl_ovl', Os), findall(o(F, N, T), member(o(F, N, T), Os), Cs0), Cs0 \== [], ccl_ovl_plain(F, Cs0, Cs1), ccl_ovl_enif(Cs1, As, Cs),
    findall(TA, ( member(A, As), ( catch(ccl_type_of(A, TA0), _, fail) -> TA = TA0 ; TA = unknown ) ), TAs), length(As, NA), length(TAs, NA),
    findall(v(Rs, Va, C), ( member(C, Cs), C = o(_, _, fn(_, Ps0, V)), ccl_ovl_params(Ps0, Ps), ( ccl_ovl_variadic(V) -> Va = 1 ; Va = 0 ), ccl_ovl_ranks(As, TAs, Ps, Va, Rs) ), Vs),
    (   Cs == [] -> R = none(Cs1)
    ;   Cs = [o(_, N, _)] -> R = ok(N)   % one alone: a call of it, with a call's own words
    ;   Vs == [] -> R = none(Cs)
    ;   member(v(Rs, _, o(_, N, _)), Vs), \+ ( member(v(Rs2, _, o(_, N2, _)), Vs), N2 \== N, \+ ccl_ovl_better(Rs, Rs2) ) -> R = ok(N)
    ;   findall(C, member(v(_, _, C), Vs), Am), R = ambiguous(Am) ).
%% ... those that clang's `enable_if' leaves (1.6.196, cpp_enif_cands/3)
ccl_ovl_enif(Cs0, As, Cs) :- member(o(_, _, fn(_, Ps0, _)), Cs0), ccl_enif_of(Ps0, _), !, findall(C, ( member(C, Cs0), C = o(_, _, fn(_, Ps, _)), ( ccl_enif_of(Ps, Es) -> ccl_enif_holds(Es, Ps, As) ; true ) ), Cs1),
    findall(C-B-N, ( member(C, Cs1), C = o(_, _, fn(_, Ps, _)), cpp_enif_core(Ps, B, N) ), KCs), findall(C, ( member(C-B-N, KCs), \+ ( member(_-B1-N1, KCs), B1 == B, N1 > N ) ), Cs).
ccl_ovl_enif(Cs, _, Cs).
%% ... the name with no call, chosen by the type that it is taken for, `int (*p)(int) = f;' ([over.over]); the symbol's own name, F where
%% nothing overloads the name
ccl_ovl_target(E0, T, E) :- nb_current('$ccl_ovl', Os), Os = [_|_], ccl_ovl_named(E0, F, K), atom(F), memberchk(o(F, _, _), Os), !, ccl_resolve_type(T, ptr(_, X)), ccl_resolve_type(X, FT), FT = fn(_, _, _),
    ccl_ovl_plain(F, Os, Cs), member(o(F, N, NT), Cs), ccl_ovl_bare(FT, FT1), ccl_type_canon(FT1, K1), ccl_ovl_bare(NT, NT1), ccl_type_canon(NT1, K2), ccl_canon_compat(K1, K2), !, ( K == addr -> E = addr(id(N)) ; E = id(N) ).
ccl_ovl_bare(fn(R0, Ps, V0), fn(R, Ps, V)) :- ( catch(ccl_resolve_type(R0, R1), _, fail) -> true ; R1 = R0 ), ccl_strip_quals(R1, R), ( ccl_ovl_variadic(V0) -> V = true ; V = false ).
ccl_ovl_named(id(F), F, id).
ccl_ovl_named(addr(E), F, addr) :- ccl_ovl_named(E, F, _).
ccl_ovl_named(paren(E), F, K) :- ccl_ovl_named(E, F, K).
%% ... a symbol's written name, for the read's words
ccl_ovl_written(N, F) :- ( nb_current('$ccl_ovl', Os), memberchk(o(F0, N, _), Os) -> F = F0 ; atom(N), sub_atom(N, _, _, _, '.'), ccl_gdeclared(N, T), nonvar(T), ccl_gattr_of(T, mv(F0)) -> F = F0 ; F = N ).   % ... and a version's function (1.6.214, library(ccl_mv))
%% ... the notes of the unit's reads, the last declaration of each symbol
ccl_ovl_last([], []).
ccl_ovl_last([K-O|Os0], Os) :- ( memberchk(K-_, Os0) -> Os = Os1 ; Os = [O|Os1] ), ccl_ovl_last(Os0, Os1).
ccl_ovl_plain(F, Cs0, Cs) :- (   catch(ccl_declared(F, T0), _, fail), nonvar(T0) -> ( catch(ccl_resolve_type(T0, fn(R, Ps, V)), _, fail) -> ( ( ccl_gattr_of(R, ovl(F, _)) ; ccl_gattr_of(R, overloadable) ) -> Cs = Cs0 ; append(Cs0, [o(F, F, fn(R, Ps, V))], Cs) ) ; fail ) ; Cs = Cs0 ).
ccl_ovl_params(Ps0, Ps) :- ( Ps0 = [P], ( P = param(base(_, [void]), _) ; P = param(base(_, [void]), _, _) ) -> Ps = [] ; findall(T, ( member(P, Ps0), ( P = param(T, _) ; P = param(T, _, _) ) ), Ps) ).
ccl_ovl_ranks([], [], [], _, []).
ccl_ovl_ranks([_|As], [_|TAs], [], 1, [9|Rs]) :- !, ccl_ovl_ranks(As, TAs, [], 1, Rs).
ccl_ovl_ranks([A|As], [TA|TAs], [P|Ps], Va, [R|Rs]) :- catch(ccl_ovl_rank(A, TA, P, R), _, fail), ccl_ovl_ranks(As, TAs, Ps, Va, Rs).
ccl_ovl_better(Rs1, Rs2) :- ccl_ovl_no_worse(Rs1, Rs2), ccl_ovl_some_better(Rs1, Rs2).
ccl_ovl_no_worse([], []).
ccl_ovl_no_worse([A|As], [B|Bs]) :- A =< B, ccl_ovl_no_worse(As, Bs).
ccl_ovl_some_better([A|As], [B|Bs]) :- ( A < B -> true ; ccl_ovl_some_better(As, Bs) ).
%% ... an argument's conversion to a parameter: 0 the same type, 1 a qualifier added, 2 a promotion, 3 a conversion of C++'s, 5 a
%% qualifier dropped or a pointer from `void *', 6 a pointer to an incompatible type
ccl_ovl_rank(A, TA0, TP0, R) :- ccl_resolve_type(TP0, TP1), ccl_ovl_decay(TP1, TP), ( TA0 == unknown -> R = 3 ; ccl_resolve_type(TA0, TA1), ccl_ovl_decay(TA1, TA), ccl_ovl_rank_(A, TA, TP, R) ).
ccl_ovl_decay(arr(_, E), ptr([], E)) :- !.
ccl_ovl_decay(T, ptr([], T)) :- T = fn(_, _, _), !.
ccl_ovl_decay(T, T).
ccl_ovl_rank_(_, TA, TP, 0) :- ccl_strip_quals(TA, A1), ccl_strip_quals(TP, P1), ccl_type_canon(A1, K), ccl_type_canon(P1, K2), K == K2, !.
ccl_ovl_rank_(_, TA, TP, R) :- ( ccl_is_integer(TA) ; ccl_is_float(TA) ), ( ccl_is_integer(TP) ; ccl_is_float(TP) ), !,
    (   ccl_is_integer(TA), ccl_promote(TA, Pr), ccl_type_canon(Pr, K), ccl_strip_quals(TP, P1), ccl_type_canon(P1, K2), K == K2 -> R = 2
    ;   TA = base(_, [float]), TP = base(_, [double]) -> R = 2
    ;   R = 3 ).
ccl_ovl_rank_(_, ptr(_, _), TP, 3) :- TP = base(_, S), ( memberchk('_Bool', S) ; memberchk(bool, S) ), !.
ccl_ovl_rank_(A, TA, ptr(_, _), 3) :- ccl_is_integer(TA), !, catch(ccl_const_eval(A, V), _, fail), V == 0.
ccl_ovl_rank_(A, ptr(_, X0), ptr(_, Y0), R) :- ccl_resolve_type(X0, X), ccl_resolve_type(Y0, Y), ( ( X = base(QX, _) ; X = ptr(QX, _) ) -> true ; QX = [] ), ( ( Y = base(QY, _) ; Y = ptr(QY, _) ) -> true ; QY = [] ),
    ccl_strip_quals(X, X1), ccl_strip_quals(Y, Y1), ( member(Q, [const, volatile]), memberchk(Q, QX), \+ memberchk(Q, QY) -> Drop = yes ; Drop = no ),
    (   ccl_type_canon(X1, K), ccl_type_canon(Y1, K2), K == K2 -> ( Drop == yes -> R = 5 ; R = 1 )
    ;   A = cast(_, int(0)), X1 = base(_, [void]) -> R = 3
    ;   Y1 = base(_, [void]) -> ( Drop == yes -> R = 5 ; R = 3 )
    ;   X1 = base(_, [void]) -> R = 5
    ;   R = 6 ).
