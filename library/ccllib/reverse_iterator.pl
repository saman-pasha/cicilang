%% ccllib's reverse iterators (1.6.214; CCLLIB.md's phase 1): std::reverse_iterator, by the name and the argument that C++ gives it,
%% `reverse_iterator<int *>', and one over a container whose place is a number, `reverse_iterator<set<int> >'. No program includes
%% this file: <vector.pl>, <array.pl>, <deque.pl>, <list.pl>, <span.pl>, <string.pl>, <string_view.pl>, <set.pl> and <map.pl> load it,
%% and rbegin and rend of their objects give one.
%%
%%   for (r := rbegin(v); r != rend(v); ++r) printf("%d ", *r);       *r, r->m, r[i], ++r, r++, --r, r--, r + n, r - n, r2 - r1, ==, <
%%   int *p = base(r);                                                 the place after the one that r names, as C++'s base()
%%   for (r := rbegin(m); r != rend(m); ++r) printf("%d %g ", key(r), value(r));      a map's entry is its key and its value
%%
%% It holds the place after its own, as C++'s does, and is a view (the fact `view_reverse_iterator' below): a borrow of the elements,
%% refused after a call that may replace them. One over a container holds the container's address and the place, whose functions
%% check it, so it ends where the container's places end. crbegin and crend are rbegin and rend with const elements, of the
%% containers whose place is a pointer
:- ensure_loaded(library(ccllib/ccllib)).
view_reverse_iterator.
pointer_reverse_iterator.
type_reverse_iterator([T], base([], [typedef(N)]), Items) :- ccl_instance_name(reverse_iterator, [T], N),
    (   T = ptr(_, E) -> ccl_c_items("typedef struct @N { @T *at; } @N;", ['N' = name(N), 'T' = type(E)], Items)
    ;   ccllib_reverse_of(T, _, S, _) -> ccl_c_items("typedef struct @N { const @S *of; size_t at; } @N;", ['N' = name(N), 'S' = name(S)], Items)
    ;   ccl_macro_error('a reverse_iterator is of a pointer, or of a set, a map, a list or a deque of ccllib') ).
fn_reverse_iterator(Name, [ptr(Q, E)], Items) :- !, ccllib_reverse_ptr(Name, Text), ccl_instance_name(reverse_iterator, [ptr(Q, E)], N),
    ccl_c_items(Text, ['N' = name(N), 'T' = type(E)], Items).
fn_reverse_iterator(Name, [T], Items) :- ccllib_reverse_of(T, Kind, S, E), ccllib_reverse_place(Name, Kind, E, Text, Hs), ccl_instance_name(reverse_iterator, [T], N),
    ccl_c_items(Text, ['N' = name(N), 'S' = name(S)|Hs], Items).
%% the container of a place's iterator: its kind, its instance's name and its type arguments
ccllib_reverse_of(T, K, S, As) :- ccl_iop_inst_type(T, S), ccllib_instance(S, K0, As), memberchk(K0-K, [set-set, multiset-set, map-map, multimap-map, list-list, deque-deque]), !.
%% -- over a pointer
ccllib_reverse_ptr(deref, "@T *@{N}_deref(const @N *r) tie r { return r->at - 1; }").
ccllib_reverse_ptr(arrow, "@T *@{N}_arrow(const @N *r) tie r { return r->at - 1; }").
ccllib_reverse_ptr(index, "@T *@{N}_index(const @N *r, ptrdiff_t i) tie r { return r->at - 1 - i; }").
ccllib_reverse_ptr(base, "@T *@{N}_base(const @N *r) tie r { return r->at; }").
ccllib_reverse_ptr(inc, "@N @{N}_inc(@N *r) tie r { r->at--; return *r; }").
ccllib_reverse_ptr(dec, "@N @{N}_dec(@N *r) tie r { r->at++; return *r; }").
ccllib_reverse_ptr(post_inc, "@N @{N}_post_inc(@N *r) tie r { @N old = *r; r->at--; return old; }").
ccllib_reverse_ptr(post_dec, "@N @{N}_post_dec(@N *r) tie r { @N old = *r; r->at++; return old; }").
ccllib_reverse_ptr(Name, Text) :- memberchk(Name-Op, [add_long-"-", sub_long-"+"]), atom_codes(Name, NC),
    append(["@N @{N}_", NC, "(const @N *r, long n) tie r { return (@N){ r->at ", Op, " n }; }"], Text).
ccllib_reverse_ptr(Name, Text) :- memberchk(Name-Op, [add_assign_long-"-=", sub_assign_long-"+="]), atom_codes(Name, NC),
    append(["void @{N}_", NC, "(@N *r, long n) { r->at ", Op, " n; }"], Text).
ccllib_reverse_ptr(sub, "ptrdiff_t @{N}_sub(const @N *a, const @N *b) { return b->at - a->at; }").
ccllib_reverse_ptr(eq, "int @{N}_eq(const @N *a, const @N *b) { return a->at == b->at; }").
ccllib_reverse_ptr(lt, "int @{N}_lt(const @N *a, const @N *b) { return b->at < a->at; }").
%% -- over a container's places
ccllib_reverse_place(base, _, _, "size_t @{N}_base(const @N *r) { return r->at; }", []).
ccllib_reverse_place(eq, _, _, "int @{N}_eq(const @N *a, const @N *b) { return a->at == b->at; }", []).
ccllib_reverse_place(Name, K, _, Text, []) :- memberchk(Name-(Head-Tail), [inc-("@N @{N}_inc(@N *r) tie r { "-"return *r; }"), post_inc-("@N @{N}_post_inc(@N *r) tie r { @N old = *r; "-"return old; }")]), !,
    ( K == deque -> S = "if (r->at == 0) abort(); r->at--; " ; S = "r->at = @{S}_prev(r->of, r->at); " ), append([Head, S, Tail], Text).
ccllib_reverse_place(Name, K, _, Text, []) :- memberchk(Name-(Head-Tail), [dec-("@N @{N}_dec(@N *r) tie r { "-"return *r; }"), post_dec-("@N @{N}_post_dec(@N *r) tie r { @N old = *r; "-"return old; }")]), !,
    ( K == deque -> S = "r->at++; " ; S = "r->at = @{S}_next(r->of, r->at); " ), append([Head, S, Tail], Text).
ccllib_reverse_place(Name, set, [K|_], Text, ['T' = type(K)]) :- memberchk(Name, [deref, arrow]), !, atom_codes(Name, NC), ( ccllib_owning(K, _) -> M = ".k" ; M = "" ),
    append(["const @T *@{N}_", NC, "(const @N *r) tie r { size_t q = @{S}__pos(r->of, @{S}_prev(r->of, r->at)); return &r->of->data[(q >> 4) - 1].key[q & 15]", M, "; }"], Text).
ccllib_reverse_place(Name, map, _, _, _) :- memberchk(Name, [deref, arrow]), !, ccl_macro_error('a map''s entry is its key and its value, no one object: key(r) and value(r) of a reverse iterator r').
ccllib_reverse_place(key, map, [K|_], "@T @{N}_key(const @N *r) { return @{S}_key(r->of, @{S}_prev(r->of, r->at)); }", ['T' = type(K)]) :- \+ ccllib_owning(K, _), !.
ccllib_reverse_place(key, map, [K|_], "const @T *@{N}_key(const @N *r) tie r { return @{S}_key(r->of, @{S}_prev(r->of, r->at)); }", ['T' = type(K)]).
ccllib_reverse_place(value, map, [_, V|_], "@T *@{N}_value(const @N *r) tie r { size_t q = @{S}__pos(r->of, @{S}_prev(r->of, r->at)); return (@T *)&r->of->data[(q >> 4) - 1].val[q & 15]; }", ['T' = type(V)]).
ccllib_reverse_place(Name, K, [E|_], Text, ['T' = type(E)]) :- memberchk(Name, [deref, arrow]), atom_codes(Name, NC), ( K == deque -> P = "r->at - 1" ; P = "@{S}_prev(r->of, r->at)" ),
    append(["@T *@{N}_", NC, "(const @N *r) tie r { return @{S}_index(r->of, ", P, "); }"], Text).
%% rbegin, rend, crbegin and crend of an instance: ccllib_reverse_fn(+Name, +Kind, +N, +T, -Items), Kind `ptr' where its begin and end
%% are pointers to T, `place' where they are places, `ring' where a place is an index
ccllib_reverse_fn(Name, ptr, N, T, Items) :- memberchk(Name-B-C, [rbegin-end-"reverse_iterator<@T *>", rend-begin-"reverse_iterator<@T *>", crbegin-end-"reverse_iterator<const @T *>", crend-begin-"reverse_iterator<const @T *>"]), !,
    ccl_c_type(C, ['T' = type(T)], RT), ccl_inst_type_name(RT, R), ccl_c_items("@R @{N}_@{F}(const @N *v) tie v { return (@R){ @{N}_@{B}(v) }; }", ['N' = name(N), 'R' = name(R), 'F' = name(Name), 'B' = name(B)], Items).
ccllib_reverse_fn(Name, Kind, N, _, Items) :- memberchk(Kind-Name-At, [place-rbegin-"@{N}_end(v)", place-rend-"@{N}_begin(v)", ring-rbegin-"v->len", ring-rend-"0"]),
    ccl_c_type("reverse_iterator<@N>", ['N' = type(base([], [typedef(N)]))], RT), ccl_inst_type_name(RT, R), append(["@R @{N}_@{F}(const @N *v) tie v { return (@R){ v, ", At, " }; }"], Text),
    ccl_c_items(Text, ['N' = name(N), 'R' = name(R), 'F' = name(Name)], Items).
