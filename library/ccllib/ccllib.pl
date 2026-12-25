%% what ccllib's macro files share (0.275; CCLLIB.md's phase 1). A module loads this file by a directive,
%% `:- ensure_loaded(library(ccllib/ccllib)).', so a predicate that two modules need is written once, here: the flow
%% gate refuses a predicate in two files. No program includes this file.
%%
%% A PLAIN ELEMENT IS A VALUE WITH NO POINTER IN IT (CCLLIB.md's decision 2): a key, a span's element, a smart
%% pointer's object, an any's value and a mutex's guard refuse another where the type is written -- the containers that
%% take an element that owns ask ccllib_element/3 below (1.6.141, 1.6.142). What is the head of the message, `a set''s
%% element'
ccllib_plain_element(What, T) :-
    (   ccl_holds_pointer(T)
    ->  ccl_arg_words([T], [W]),
        atomic_list_concat([What, ' is a value with no pointer in it, and ', W, ' holds one'], M), ccl_macro_error(M)
    ;   true ).

%% AN ELEMENT THAT OWNS IS TRUSTED TO THE TYPE MACRO'S C TEXT (1.6.141; the owner's decision of 2026-12-14, CCLLIB.md's
%% decision 2): an element whose type has a drop -- an instance's object, or a struct of the program that holds
%% instances (1.6.145) -- or an own pointer, its release free or the function that its own(fn) names, is taken, and the
%% instance N is marked trusted(N) beside the unit's instances: the safe part does not walk the C text of its functions
%% (ck_trusted_fn/1), whose stores of an element into the buffer are moves, whose reads of one by value move it out, and
%% whose drop drops each element. The program's own code is checked as before. A STRUCT OF THE PROGRAM THAT HOLDS
%% INSTANCES is dropped by its drop's C name (library(ccl_syntax)'s ccl_sdrop_name/2, `__ccl_drop_typedef_bag'); it has
%% no clone, so a function that copies an element of it is refused by name (the helper _eclone below,
%% ccllib_part_clone/3), and it is no key (ccllib_key_element/3). Until 1.6.145 it was refused as an element: its drop
%% was `typedef.bag.drop', which no C text could write. AN ELEMENT THAT BORROWS IS TIED TO ITS SOURCES (1.6.153; the
%% owner's decision of 2026-12-15, CCLLIB.md's decision 2): an element that holds a pointer it does not own -- a
%% borrow, a view, a struct with a plain pointer -- is taken, and the instance is marked borrows(N) beside trusted(N):
%% the safe part does not walk its C text, and the program's calls of its functions hold what they hand the
%% instance (library(ccl_check)'s ck_ccl_borrowing_fn/2): the instance is a borrow of each source, refused where a
%% source ends, is freed or is moved before the instance's next use. Until 1.6.153 it was refused where the type is
%% written, `a vector's element holds no pointer or owns what it points to'
ccllib_element(_, T, N) :-
    (   ccllib_owning(T, _) -> ccllib_trust(N)
    ;   ccl_holds_pointer(T) -> ccllib_trust(N), ccllib_borrows(N)
    ;   true ).
ccllib_borrows(none) :- !.   % a key asked before its instance is named (table.pl)
ccllib_borrows(N) :- ccl_global('$ccl_instances', Is, []), ( memberchk(borrows(N), Is) -> true ; nb_setval('$ccl_instances', [borrows(N)|Is]) ).
%% AN OBJECT THAT OWNS (1.6.143): a smart pointer's object and a span's element that own are an instance's object,
%% taken as an element is; an own pointer is refused there, as the smart pointer owns its object already and a pointer
%% to an owner owns nothing more
ccllib_object_element(What, T, _) :- ccllib_owning(T, release(_)), !, ccl_arg_words([T], [W]),
    atomic_list_concat([What, ' that owns is an instance''s object, and ', W, ' is an own pointer: the object is the pointee'], M), ccl_macro_error(M).
ccllib_object_element(What, T, N) :- ccllib_element(What, T, N).
%% A KEY THAT OWNS (1.6.144) is an instance's object, ordered by its type's `<' or hashed by its type's hash; a struct of
%% the program that holds instances has neither, and is refused (1.6.145), as an own pointer is
ccllib_key_element(What, T, _) :- ccllib_owning(T, drop(_)), \+ catch(ccl_iop_inst_type(T, _), _, fail), !, ccl_arg_words([T], [W]),
    atomic_list_concat([What, ' that owns is an instance''s object, and ', W, ' is a struct of the program that holds instances, which has no `<'' and no hash'], M),
    ccl_macro_error(M).
ccllib_key_element(What, T, N) :- ccllib_object_element(What, T, N).
ccllib_owning(T, drop(D)) :- catch(ccl_autodrop_type(T, D), _, fail), !.
ccllib_owning(T, release(F)) :- catch(ccl_resolve_type(T, R), _, fail), R = ptr(_, base(Q, _)), is_list(Q), memberchk(own, Q), !,
    ( memberchk(release(F0), Q) -> F = F0 ; F = free ).
ccllib_trust(N) :- ccl_global('$ccl_instances', Is, []), ( memberchk(trusted(N), Is) -> true ; nb_setval('$ccl_instances', [trusted(N)|Is]) ).
%% the type of an own buffer of T: `own T *', and over an own pointer the pointer to it owns, its own word on the outer
%% pointer, as `own @T *' would put it on the element's base, which owns already
ccllib_buffer_type(T, ptr([own], T)) :- ccllib_owning(T, release(_)), !.
ccllib_buffer_type(T, B) :- ccl_c_type('own @T *', ['T' = type(T)], B).
%% the type of a slot of an array in a node that holds an element: an own pointer's without its own word, as the C text
%% owns what such a slot holds by hand -- an array of own pointers is an own array, whose every store the lowering
%% drains (library(ccl_ir)'s own arrays), where the text moves its entries from slot to slot
ccllib_slot_type(ptr(Q, base(BQ, S)), ptr(Q, base(BQ1, S))) :- is_list(BQ), memberchk(own, BQ), !, exclude(ccllib_own_word, BQ, BQ1).
ccllib_slot_type(T, T).
ccllib_own_word(own).
ccllib_own_word(release(_)).
%% A MAP'S OWNING VALUE (1.6.141): the helpers above over the value's type, each by the value's name -- __vdrop,
%% __vxdrop, __vtake, __vclone -- and @V for its type, for library(ccllib/tree) and library(ccllib/table); A SET'S AND A
%% MAP'S OWNING KEY (1.6.144): __kdrop and __kclone, and @K for its type
ccllib_value_fn(Name, V, Line) :-
    V \== none, ccllib_part_fn(['_vdrop'-'_edrop', '_vxdrop'-'_xdrop', '_vtake'-'_take', '_vclone'-'_eclone'], '@V', Name, V, Line).
ccllib_key_fn(Name, K, Line) :- ccllib_part_fn(['_kdrop'-'_edrop', '_kclone'-'_eclone'], '@K', Name, K, Line).
ccllib_part_fn(Table, Hole, Name, T, Line) :-
    memberchk(Name-From, Table), ccllib_owning(T, _), ccllib_owning_fn(From, T, T0),
    ( is_list(T0) -> atom_codes(A0, T0) ; A0 = T0 ),
    atom_concat('_', From, F2), atom_concat('_', Name, N2),
    atomic_list_concat(Ps, F2, A0), atomic_list_concat(Ps, N2, A1),
    atomic_list_concat(Qs, '@T', A1), atomic_list_concat(Qs, Hole, A2), atom_codes(A2, Line).
%% A KEY THAT OWNS (1.6.144; CCLLIB.md's decision 2): an instance's object, a string, a vector. A tree's node and a hash
%% table's slot hold it in a union of one member, `@{N}_kb', which has no drop: the inner helpers take and give keys by
%% value, as bits that no autodrop of a parameter or a local drops, and compare them by their member `@E' (`.k'); a
%% plain key is @K itself and @E nothing. ccllib_key_holes(+N, +K, -Holes) gives the holes @J and @E
ccllib_key_holes(N, K, ['J' = name(B), 'E' = name('.k')]) :- ccllib_owning(K, _), !, atom_concat(N, '_kb', B).
ccllib_key_holes(_, K, ['J' = type(K), 'E' = name('')]).
%% the statement that drops the element at the place X, a C expression: its type's drop over its address, or the
%% release over the pointer; none for a plain element
ccllib_edrop_stmt(T, X, S) :- ( ccllib_owning(T, drop(D)) -> atomic_list_concat([D, '(&(', X, '));'], S)
                              ; ccllib_owning(T, release(F)) -> atomic_list_concat([F, '(', X, ');'], S) ; S = '' ).
%% the inner helpers of a container of owning elements, each by its name after the instance's: _edrop drops the element
%% at e; _take moves it out of e and leaves e zero, an empty object or a null pointer, which a drop takes; _eclone copies
%% it by its type's clone, and an own pointer has none: refused by name, as no copy of an owner is
ccllib_owning_fn('_edrop', T, Text) :- ccllib_edrop_stmt(T, '*e', S), atomic_list_concat(['static void @{N}__edrop(@T *e) { ', S, ' }'], Text).
%% _xdrop drops a parameter that the call keeps nowhere: an own pointer by its release, and an instance's object by
%% nothing, as the parameter's autodrop drops it at the function's end
ccllib_owning_fn('_xdrop', T, Text) :- ( ccllib_owning(T, release(_)) -> ccllib_edrop_stmt(T, '*e', S) ; S = '(void)e;' ), atomic_list_concat(['static void @{N}__xdrop(@T *e) { ', S, ' }'], Text).
ccllib_owning_fn('_take', _, "static @T @{N}__take(@T *e) { @T r = *e; __builtin_memset((void *)e, 0, sizeof(@T)); return r; }").
%% _swap trades the elements at a and b as bytes (1.6.145; <algorithm.pl>'s sorts and reverse), with no local of the
%% element's type, which the autodrop would drop
ccllib_owning_fn('_swap', _, "static void @{N}__swap(@T *a, @T *b) { unsigned char t[sizeof(@T)]; __builtin_memcpy(t, (void *)a, sizeof(@T)); __builtin_memcpy((void *)a, (void *)b, sizeof(@T)); __builtin_memcpy((void *)b, t, sizeof(@T)); }").
ccllib_owning_fn('_eclone', T, Text) :-
    (   ccllib_owning(T, drop(_)), catch(ccl_iop_inst_type(T, EN), _, fail)   % an instance's: a struct that holds instances has no clone (1.6.145)
    ->  atomic_list_concat(['static @T @{N}__eclone(const @T *e) { return ', EN, '_clone(e); }'], Text)
    ;   ccl_arg_words([T], [W]), ccllib_no_copy(T, Why),
        atomic_list_concat(['an element of ', W, Why, ' has no copy: a function that copies an element is no function of this instance'], M), ccl_macro_error(M) ).
%% A LITERAL'S ELEMENTS ARE ITS OWN (1.6.142): `[a, b]' moves a and b into the compound literal that the container's
%% from takes (library(ccl_syntax)'s ccl_lit_resolve/3), and nothing drops that literal; from moves each element into
%% the container, by its push, where a copy left the literal's elements to leak
ccllib_from_moves("@N @{N}_from(const @T *a, size_t n) { @N v = {0}; for (size_t i = 0; i < n; i++) @{N}_push(&v, a[i]); return v; }").
%% THE PARTS OF A VALUE THAT HOLDS OWNING ONES (1.6.142): a pair's and a tuple's members, an optional's value, a
%% variant's alternatives. ccllib_parts_drop(+Parts, -Text) is the drop's statements over Parts, a list of Type-Place, an
%% owning part's drop or release each; ccllib_part_clone(+T, +X, -E) is the copy of the part at X: a plain part itself,
%% an instance's object by its type's clone, and an own pointer refused, as no copy of an owner is. The plain swap,
%% `t = *a; *a = *b; *b = t', is right for such values too: the reader moves t at its last use. __take calls clang's
%% __builtin_memset, which no header of a module declares, over `void *', as a call whose first argument is an
%% instance's object is a call by name
ccllib_parts_drop(Ps, Text) :- findall(S, ( member(T-X, Ps), ccllib_edrop_stmt(T, X, S), S \== '' ), Ss), atomic_list_concat(Ss, ' ', Text).
ccllib_part_clone(T, X, X) :- \+ ccllib_owning(T, _), !.
ccllib_part_clone(T, X, E) :- ccllib_owning(T, drop(_)), catch(ccl_iop_inst_type(T, EN), _, fail), !,
    atomic_list_concat([EN, '_clone(&(', X, '))'], E).
ccllib_part_clone(T, _, _) :- ccl_arg_words([T], [W]), ccllib_no_copy(T, Why),
    atomic_list_concat(['a part of type ', W, Why, ' has no copy: clone is no function of this instance'], M), ccl_macro_error(M).
%% why a part that owns has no copy: an own pointer owns what it points to; a struct of the program holds instances
%% (1.6.145)
ccllib_no_copy(T, ', a struct of the program that holds instances,') :- ccllib_owning(T, drop(_)), !.
ccllib_no_copy(_, ' owns what it points to and').

%% AN OPERAND READ ONCE (1.6.2; the review of 1.1.3 to 1.6.0, its ninth item): C++ reads each argument of min, max,
%% clamp, count, find, lower_bound, upper_bound and binary_search once, where a text that named an operand at each of
%% its uses read `min(i++, 10)' two times and `count(v, f())' once an element. ccllib_once(+Kind, +Text, +Ops, +Holes,
%% -Out) reads Text, a C text of Kind expr or stmts whose hole @K is the operand K = E of Ops: an operand with no effect
%% of its own (ccllib_pure/1) stands where the text names it, so that a constant stays a constant -- `int a[max(3, 4)]'
%% --, and each other operand is read once, in the order of Ops, into a fresh local of its own type, which the text
%% names in its place. The locals' names are fresh and reserved (`__ccl_once_N', C17 7.1.3), so that no name of the
%% program's in an operand means one of them
ccllib_once(Kind, Text0, Ops, Hs0, Out) :-
    ( is_list(Text0) -> atom_codes(Text, Text0) ; Text = Text0 ),
    ccllib_once_bind(Ops, Ds, Hs1), append(Hs1, Hs0, Hs),
    (   Ds == [] -> T1 = Text
    ;   atomic_list_concat(Ds, D), ccllib_once_wrap(Kind, D, Text, T1) ),
    ccllib_once_read(Kind, T1, Hs, Out).
ccllib_once_bind([], [], []).
ccllib_once_bind([K = E|Ops], Ds, [K = expr(E)|Hs]) :- ccllib_pure(E), !, ccllib_once_bind(Ops, Ds, Hs).
ccllib_once_bind([K = E|Ops], [D|Ds], [KV = expr(E), K = name(G)|Hs]) :-
    (   catch(ccl_type_of(E, ET), _, fail), ET \== unknown -> true
    ;   ccl_macro_error('an operand with an effect of its own is read once, into a local of its type, and the read knows no type of it: name it first') ),
    ccl_gensym('__ccl_once', G), atom_concat(K, '_value', KV),
    atomic_list_concat(['__typeof__(@', KV, ') ', G, ' = @', KV, '; '], D), ccllib_once_bind(Ops, Ds, Hs).
ccllib_once_wrap(expr, D, Text, T) :- atomic_list_concat(['({ ', D, Text, '; })'], T).
ccllib_once_wrap(stmts, D, Text, T) :- atomic_list_concat(['{ ', D, Text, ' }'], T).
ccllib_once_read(expr, T, Hs, E) :- ccl_c_expr(T, Hs, E).
ccllib_once_read(stmts, T, Hs, S) :- ccl_c_stmts(T, Hs, S).
%% an operand with no effect of its own: a name, a constant, a string, sizeof, alignof and offsetof, and a member, an
%% element, a dereference, an address, a cast or an operator over such -- not a call, an assignment, `++' or `--', a
%% statement expression, a compound literal, a lambda, a move, va_arg, new or delete
%% A FUNCTION THAT A TYPE NAMES, WHOSE PARAMETERS ARE POINTERS TO THE ELEMENT (1.6.214): `map<pt, int, pt_less>' over `int
%% pt_less(const pt *, const pt *)', C's own form for a struct, is handed the elements' addresses; each such name was handed
%% two values, clang's `passing 'pt' to parameter of incompatible type'. A key that owns takes such a function alone
ccllib_takes_pointer(F, T) :- atom(F), F \== none, catch(ccl_declared(F, FT), _, fail), catch(ccl_resolve_type(FT, fn(_, [P|_], _)), _, fail), ( P = param(PT, _) -> true ; P = param(PT, _, _) ),
    catch(ccl_resolve_type(PT, ptr(_, E)), _, fail), catch(ccl_resolve_type(E, base(_, S1)), _, fail), catch(ccl_resolve_type(T, base(_, S2)), _, fail), S1 = S2, !.
ccllib_pure(E) :- var(E), !, fail.
ccllib_pure(E) :- atomic(E), !.
ccllib_pure(E) :- functor(E, F, _), memberchk(F, [id, int, long, uint, ulong, chr, wchr, str, wstr, float, ldbl, bool, wb, uwb,
    imag, imagf, imagi, imagl, sizeof, sizeof_type, alignof_type, alignof_expr, offsetof, scoped]), !.
ccllib_pure(E) :- ccllib_pure_parts(E, Ps), !, ccllib_pure_all(Ps).
ccllib_pure_parts(member(E, _), [E]).
ccllib_pure_parts(arrow(E, _), [E]).
ccllib_pure_parts(deref(E), [E]).
ccllib_pure_parts(addr(E), [E]).
ccllib_pure_parts(not(E), [E]).
ccllib_pure_parts(neg(E), [E]).
ccllib_pure_parts(pos(E), [E]).
ccllib_pure_parts(bitnot(E), [E]).
ccllib_pure_parts(real_part(E), [E]).
ccllib_pure_parts(imag_part(E), [E]).
ccllib_pure_parts(cast(_, E), [E]).
ccllib_pure_parts(index(A, B), [A, B]).
ccllib_pure_parts(bin(_, A, B), [A, B]).
ccllib_pure_parts(comma(A, B), [A, B]).
ccllib_pure_parts(cond(C, A, B), [C, A, B]).
ccllib_pure_all([]).
ccllib_pure_all([E|Es]) :- ccllib_pure(E), ccllib_pure_all(Es).

%% A MERGE SORT BY THE LINKS OF AN ARENA'S NODES (<list.pl>, <forward_list.pl>): the text of `@{N}__NAME', which sorts
%% the n nodes from the place p on by their `next' and gives the run's first node, the node after the run in *rest. No
%% element moves, each keeps its place, and equal elements keep their order. Param and Arg are the comparison's
%% parameter and argument (`, int (*lt)(@T, @T)' and `, lt', or nothing), Lt is `the element at b comes before the one
%% at a'
ccllib_msort_text(Name, Param, Arg, Lt, Text) :-
    append(["static size_t @{N}__", Name, "(@N *v, size_t p, size_t n, size_t *rest", Param, ") {
    size_t a, b, q, h = 0, t = 0;
    if (n == 1) { *rest = v->data[p - 1].next; v->data[p - 1].next = 0; return p; }
    a = @{N}__", Name, "(v, p, n / 2, &q", Arg, ");
    b = @{N}__", Name, "(v, q, n - n / 2, rest", Arg, ");
    while (a && b) {
        size_t e;
        if (", Lt, ") { e = b; b = v->data[b - 1].next; }
        else { e = a; a = v->data[a - 1].next; }
        if (t) v->data[t - 1].next = e; else h = e;
        t = e;
    }
    v->data[t - 1].next = a ? a : b;
    return h;
}"], Text).

%% A TEXT THAT A FEW CONTAINERS SHARE (0.283; the tree of <set.pl> and <map.pl>, the table of the unordered ones): a
%% list of lines, where a line with a condition is kept where the condition holds -- `multi-"..."' where `multi' is one
%% of Holds, `multi+map-"..."' where both are; the lines that are kept are joined, each with its end.
%% ccllib_text_lines(+Holds, +Lines, -Text)
ccllib_text_lines(_, [], []).
ccllib_text_lines(H, [L|Ls], Text) :-
    (   L = C-Codes -> ( ccllib_text_holds(C, H) -> Line = Codes ; Line = none ) ; Line = L ),
    ccllib_text_lines(H, Ls, Rest),
    (   Line == none -> Text = Rest ; append(Line, [10|Rest], Text) ).
ccllib_text_holds(A+B, H) :- !, ccllib_text_holds(A, H), ccllib_text_holds(B, H).
ccllib_text_holds(C, H) :- memberchk(C, H).
%% AN INDEX IN A FUNCTION'S NAME (0.305; the typed call `get<1>(t)', whose function is `<instance>_get_1'): the word after
%% the name's `_' is a number written as a number -- digits, no `0' before another digit -- and I its value. A call by
%% name asks `<name><count>' first (`get_01' for `get_0(t)', `get_11' for `get_1(t)'), so a word that is not written so
%% is no index, and a module's table makes no function of it; nor of an index past the end, which it does not fail on
%% with an error for the same reason. ccllib_index_word(+Word, -I)
ccllib_index_word(W, I) :- atom(W), atom_codes(W, Cs), Cs = [C|_], C >= 0'0, C =< 0'9,
    forall(member(D, Cs), ( D >= 0'0, D =< 0'9 )), number_codes(I, Cs), number_codes(I, Cs1), Cs1 == Cs.

%% A RANDOM-ACCESS RANGE OF AN INSTANCE, for <algorithm.pl> and <numeric.pl> (phase 1c): V is an object of
%% vector<T>, array<T, N>, deque<T>, span<T>, basic_string<char>, or basic_string_view<char>; Kind is the type
%% macro's name, N the instance's, T the element's. The five mutable kinds have `_index', which gives a place; a view
%% is read-only. ccllib_alg_range(+V, -Kind, -N, -T)
ccllib_alg_range(V, Kind, N, T) :-
    ccl_type_of(V, VT), ccl_iop_inst_type(VT, N), nb_getval('$ccl_instances', Is),
    member(inst(Kind, As, IT, _), Is), ccl_inst_type_name(IT, N), ccllib_alg_kind(Kind, As, T).
ccllib_alg_kind(vector, [T], T).
ccllib_alg_kind(array, [T, _], T).
ccllib_alg_kind(deque, [T], T).
ccllib_alg_kind(span, [T], T).
ccllib_alg_kind(span, [T, _], T).
ccllib_alg_kind(basic_string, [base([], [char])], base([], [char])).
ccllib_alg_kind(basic_string_view, [base([], [char])], base([], [char])).
%% a kind whose elements a mutating algorithm may write: all but the view
ccllib_alg_mutable(Kind) :- memberchk(Kind, [vector, array, deque, span, basic_string]), !.
%% the element type of a range, for a variable in a generated loop
ccllib_alg_element_type(V, T) :- ccllib_alg_range(V, _, _, T).

%% a range that a mutating algorithm may write, or the module's refusal by name
ccllib_alg_mut(V, Kind, N, T, What) :- ccllib_alg_range(V, Kind, N, T),
    ( ccllib_alg_mutable(Kind) -> true ; atomic_list_concat([What, ' over a view: a view is read-only'], M), ccl_macro_error(M) ).

%% AN ALGORITHM OVER ELEMENTS THAT OWN (1.6.145; CCLLIB.md's decision 2): a read by value of an element that owns moves
%% it out of its range, as a container's at does, so the algorithms that compare elements read them in place -- each
%% `@{N}_at(&@V, ' of their text a `*@{N}_index(&@V, ', ccllib_alg_read/5 --, and the sorts and reverse trade two places
%% by the instance's __swap; an algorithm that names each element by value, stores one value in many places or folds
%% the values is refused by name, ccllib_alg_plain/2. Through 1.6.144 count_if(v, s, len(s) > 3) over a vector of
%% strings moved each string out of the vector, with no word, and sort(v) was refused in the words of the operator `<'
ccllib_alg_plain(What, T) :- ccllib_owning(T, _), !,
    atomic_list_concat([What, ' over elements that own reads each by value or stores one value in many places, and a value that owns moves once: a loop names them in place, as v[i]'], M),
    ccl_macro_error(M).
ccllib_alg_plain(_, _).
%% ccllib_alg_read(+T, +Hole, +Range, +Text0, -Text): Hole is the text's hole of the instance's name, Range of the range
ccllib_alg_read(T, Hole, Range, Text0, Text) :- ccllib_owning(T, _), !,
    atomic_list_concat(['@{', Hole, '}_at(&@', Range, ', '], From), atomic_list_concat(['*@{', Hole, '}_index(&@', Range, ', '], To),
    atom_codes(A0, Text0), atomic_list_concat(Ps, From, A0), atomic_list_concat(Ps, To, A1), atom_codes(A1, Text).
ccllib_alg_read(_, _, _, Text, Text).

%% AN INSTANCE OF THE UNIT BY ITS NAME (1.6.130; a stream that writes a string, a bitset that gives one): Kind is the
%% type macro's name and As its arguments. ccllib_instance(+N, -Kind, -As)
ccllib_instance(N, Kind, As) :- atom(N), nb_current('$ccl_instances', Is),
    member(inst(Kind, As, IT, _), Is), ccl_inst_type_name(IT, N0), N0 == N, !.

%% THE HASH OF A SCALAR (1.6.130; <functional.pl>'s hash, and the hash of an optional and of a variant, which are their
%% value's): Text is the C text of the hash of X, an expression's text, of the type T -- an integer's, an enum's and a
%% pointer's one FNV-1a step over the value as an unsigned long long, as hash(x) has been since 1.1.4; a floating
%% number's the same step over the bits of its double, zero for both zeros, which are equal ([unord.hash]/5.3: equal
%% values hash alike). It fails for another type. ccllib_hash_text(+T, +X, -Text)
ccllib_hash_text(T, X, Text) :- catch(( ccl_is_integer(T) ; ccl_is_pointer(T) ), _, fail), !,
    atomic_list_concat(['(((unsigned long long)(', X, ') ^ 2166136261ULL) * 16777619ULL)'], Text).
ccllib_hash_text(T, X, Text) :- catch(ccl_is_float(T), _, fail), !,
    atomic_list_concat(['({ double __ccl_hd = (double)(', X, '); unsigned long long __ccl_hb = 0; ',
                        'if (__ccl_hd != 0) __builtin_memcpy(&__ccl_hb, &__ccl_hd, sizeof __ccl_hb); ',
                        '(__ccl_hb ^ 2166136261ULL) * 16777619ULL; })'], Text).

%% THE CHARACTER TYPES OF A STRING AND OF A VIEW (1.6.214; [char.traits], the types whose traits C++ has): char, wchar_t, char8_t,
%% char16_t and char32_t, any other refused where the type is written. The texts of <basic_string.pl> and <basic_string_view.pl>
%% are written for char, and an instance of another of them has each text with its own type in it: `char' the type, a function's
%% word at its name's end the type's -- C's wide literal is an array of the target's __WCHAR_TYPE__, so its word is int's or uint's
%% there --, and the C library's functions over bytes the instance's own over characters (ccllib_char_helper/2). The numbers of a
%% text are char's alone
ccllib_char_element(_, T, W) :- ccl_arg_words([T], [W]), memberchk(W, [char, wchar_t, char8_t, char16_t, char32_t]), !.
ccllib_char_element(What, _, _) :- atomic_list_concat([What, '''s element is char, wchar_t, char8_t, char16_t or char32_t'], M), ccl_macro_error(M).
%% ccllib_char_text(+T, +Table, +Name, -Text): the text of the function Name of an instance over T, Table the module's own
ccllib_char_text(T, Table, Name, Text) :- ccl_arg_words([T], [char]), !, call(Table, Name, Text).
ccllib_char_text(T, Table, Name, Text) :- ccl_arg_words([T], [W]),
    ( memberchk(W-Lit, [wchar_t-wchr(0), char16_t-u16chr(0), char32_t-u32chr(0)]), ccl_type_of(Lit, WT), ccl_type_word(WT, W1) -> true ; W == char8_t, \+ ccl_lang(cpp) -> W1 = uchar ; W1 = W ),
    ( member(S0, [W, W1]), atom_concat('_', S0, E), atom_concat(P, E, Name) -> S = S0, atom_concat(P, '_char', Name0) ; S = W1, Name0 = Name ),
    \+ sub_atom(Name0, 0, _, _, to_string), \+ sub_atom(Name0, 0, _, _, sto),
    ( ccllib_char_helper(Name0, Text0) -> true ; call(Table, Name0, Text0) ), ccllib_char_subst(Text0, W, S, Text).
ccllib_char_helper('_slen', "static size_t @{N}__slen(const char *s) { size_t n = 0; while (s[n]) n++; return n; }").
ccllib_char_helper('_cpy', "static void @{N}__cpy(char *a, const char *b, size_t n) { for (size_t i = 0; i < n; i++) a[i] = b[i]; }").
ccllib_char_helper('_move', "static void @{N}__move(char *a, const char *b, size_t n) {
    if (a <= b) for (size_t i = 0; i < n; i++) a[i] = b[i];
    else for (size_t i = n; i > 0; i--) a[i - 1] = b[i - 1];
}").
ccllib_char_helper('_set', "static void @{N}__set(char *a, char c, size_t n) { for (size_t i = 0; i < n; i++) a[i] = c; }").
ccllib_char_helper('_has', "static int @{N}__has(const char *s, char c, size_t n) {
    for (size_t i = 0; i < n; i++) if (s[i] == c) return 1;
    return 0;
}").
ccllib_char_helper('_diff', "static int @{N}__diff(const char *a, const char *b, size_t n) {
    for (size_t i = 0; i < n; i++) if (a[i] != b[i]) return a[i] < b[i] ? -1 : 1;
    return 0;
}").
%% ccllib_char_subst(+Text0, +W, +S, -Text): W the type's word, S a function's word of it
ccllib_char_subst([], _, _, []).
ccllib_char_subst([0'", 0'"|Cs0], W, S, [0'0|Cs]) :- !, ccllib_char_subst(Cs0, W, S, Cs).
ccllib_char_subst([C|Cs0], W, S, Cs) :- ccllib_char_first(C), !, ccllib_char_ident(Cs0, I0, Rest0), atom_codes(I, [C|I0]),
    (   I == unsigned, append(" char", Rest1, Rest0) -> O = 'unsigned long long', Rest = Rest1
    ;   ccllib_char_word(I, W, S, O) -> Rest = Rest0
    ;   O = I, Rest = Rest0 ),
    atom_codes(O, Os), append(Os, Cs1, Cs), ccllib_char_subst(Rest, W, S, Cs1).
ccllib_char_subst([C|Cs0], W, S, [C|Cs]) :- ccllib_char_subst(Cs0, W, S, Cs).
ccllib_char_first(C) :- ( C >= 0'a, C =< 0'z ; C >= 0'A, C =< 0'Z ; C =:= 0'_ ), !.
ccllib_char_ident([C|Cs], [C|I], Rest) :- ( ccllib_char_first(C) -> true ; C >= 0'0, C =< 0'9 ), !, ccllib_char_ident(Cs, I, Rest).
ccllib_char_ident(Cs, [], Cs).
ccllib_char_word(char, _, _, '@C').
ccllib_char_word(strlen, _, _, '@{N}__slen').
ccllib_char_word(memcpy, _, _, '@{N}__cpy').
ccllib_char_word(memmove, _, _, '@{N}__move').
ccllib_char_word(memset, _, _, '@{N}__set').
ccllib_char_word(memchr, _, _, '@{N}__has').
ccllib_char_word(memcmp, _, _, '@{N}__diff').
ccllib_char_word(basic_string_char, W, _, O) :- atom_concat(basic_string_, W, O).
ccllib_char_word(basic_string_view_char, W, _, O) :- atom_concat(basic_string_view_, W, O).
ccllib_char_word(I, W, S, O) :- atom_concat(P, '_char', I), !, ( ( sub_atom(P, _, _, 0, basic_string) ; sub_atom(P, _, _, 0, basic_string_view) ) -> E = W ; E = S ), atomic_list_concat([P, '_', E], O).
