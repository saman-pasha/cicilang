%% ccllib's <map.pl> (0.281; CCLLIB.md's phase 1a): std::map and std::multimap for cicilang's C, and for cicilang++
%% beside libc++'s.
%%
%%   #include <map.pl>
%%   map<int, double> m;            an empty map; dropped where its scope ends (autodrop)
%%   m[5] = 2.5;  m[7] += 1;  x := at(m, 5);  if (contains(m, 7)) erase(m, 7);
%%   e := [int:double; 1: 2.5, 2: 0.5];                         a literal makes one
%%   for (size_t p = begin(m); p != end(m); p = next(m, p)) printf("%d=%g ", key(m, p), value(m, p));
%%   map<int, double, later> d;     the order is the function's: `int later(int a, int b)' answers whether the key a
%%                                  comes before the key b, as C++'s comparison type does
%%   multimap<int, double> mm;      a key may have several values, in the order of their insert
%%
%% The instance is a B-tree whose nodes stand in one own buffer: library(ccllib/tree) holds its text, which <set.pl>
%% shares, and says what a place is. type_map/3 and type_multimap/3 give `map_int_double' and `multimap_int_double',
%% and with a comparison's name `map_int_double_later'; fn_map/3 and fn_multimap/3 give ONE function of the instance
%% at its first call. The names are std::map's. What differs from C++:
%%   a key and a value hold no pointer or own what they point to, as a vector's element (CCLLIB.md's decision 2): a map
%%     of string values is taken since 1.6.141, and a map of string keys since 1.6.144 -- a key that owns is an
%%     instance's object, moved in by insert and put, which drop it where the map holds it already; m[k], at, find,
%%     contains, count, erase and the bounds take its address, which a call by name gives of an lvalue, and m[k] of a
%%     new key copies it, as C++ takes a const reference; key(m, p) gives a pointer to it, tied to the map;
%%   `w = m' and `f(m)' move, as every object of an instance's type does; clone(m) copies;
%%   A PLACE ENDS WHERE THE MAP TAKES A NEW ENTRY OR LOSES ONE, and at clear, swap and merge, where C++'s iterator of
%%     a map stays: one used after it stops the program (abort), as a place that is no entry's does. A write to a key
%%     that is there -- m[k] = v, insert_or_assign, set_value --, an insert that finds its key and an erase that finds
%%     none change no entry, and end no place. erase_at gives the place after the erased entry;
%%   &m[k] is a borrow of the arena, tied to the map, which each function that takes the map not as const ends;
%%   at(m, k) and get(m, k) stop the program at a key that the map has not, where C++'s at throws; m[k] makes the
%%     entry with a value of zero, as C++'s does;
%%   insert, emplace and try_emplace give 1 for a new key and 0 for one that was there (its value stays);
%%     insert_or_assign gives the same and writes the value, and put is its short name; C++ gives a pair;
%%   find gives a place, which is end(m) for none; key(m, p) and value(m, p) give what stands there, and
%%     set_value(m, p, v) writes the value; erase takes a KEY and gives the count that it took away, and erase_at
%%     takes a place -- C++ calls both erase, and tells them by their types;
%%   a multimap has no at, no index and no insert_or_assign, as C++'s has none; its find gives the first entry of
%%     the key, where C++ says any of them;
%%   merge takes the other map's entries one by one, and the other's places end; an entry whose key this map holds
%%     stays in the other, as in C++;
%%   equal_range(m, k) gives the two places of lower_bound and upper_bound, `first' and `second' (1.6.130);
%%   extract(m, k) takes the entry of k out and gives its value, as C++'s node handle holds it, and insert(m, p, k, x) is an insert whose
%%     place is a hint (1.6.214); rbegin(m) and rend(m) walk it back, key(r) and value(r) the entry (reverse_iterator.pl).
:- ensure_loaded(library(ccllib/ccllib)).
:- ensure_loaded(library(ccllib/tree)).
type_map(As, base([], [typedef(N)]), Items) :-
    ccllib_map_opts(map, unique, As, O), O = tree(_, _, _, N, K, V),
    ccllib_key_element('a map''s key', K, N), ccllib_element('a map''s value', V, N), ccllib_tree_cmp_owner(map, keys, O),
    ccllib_tree_type(O, Items).
fn_map(Name, As, Items) :- ccllib_map_opts(map, unique, As, O), ccllib_tree_fn(O, Name, Items).
type_multimap(As, base([], [typedef(N)]), Items) :-
    ccllib_map_opts(multimap, multi, As, O), O = tree(_, _, _, N, K, V),
    ccllib_key_element('a multimap''s key', K, N), ccllib_element('a multimap''s value', V, N),
    ccllib_tree_cmp_owner(multimap, keys, O), ccllib_tree_type(O, Items).
fn_multimap(Name, As, Items) :- ccllib_map_opts(multimap, multi, As, O), ccllib_tree_fn(O, Name, Items).
%% a map's arguments: the key's type and the value's, and maybe the name of the function that orders two keys
ccllib_map_opts(Base, Multi, [K, V], tree(map, Multi, none, N, K, V)) :- !, ccl_instance_name(Base, [K, V], N).
ccllib_map_opts(Base, Multi, [K, V, id(F)], tree(map, Multi, F, N, K, V)) :- atom(F), !,
    ccl_instance_name(Base, [K, V], N0), atomic_list_concat([N0, '_', F], N).
ccllib_map_opts(Base, _, _, _) :-
    atomic_list_concat(['a ', Base, ' takes its key''s type and its value''s, and after them the name of a function ',
                        'that orders two keys'], M),
    ccl_macro_error(M).
%% a braced list over an instance makes the object of its values (1.6.214; library(ccl_syntax)'s ccl_braced/3): the fields are
%% the macro's own
made_map.
made_multimap.
