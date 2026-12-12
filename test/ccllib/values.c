/* What 1.6.130 gives ccllib's values (CCLLIB.md's phases 1a and 1b): hash of a string, a view, a bitset, an optional,
   a variant, a unique_ptr, a shared_ptr and a floating number; the truth value of a unique_ptr, a shared_ptr and an
   optional, and their relations with a null pointer; variant_size and variant_npos; equal_range over a set, a
   multiset and a multimap; compare of a part of a string with a view. A hash's number is the library's own, so the
   lines say which hashes are equal. cicilang builds this file as C and cicilang++ as C++; values.cpp is its twin over
   std::, which clang++ builds. The three print values.expect. */
#include <stdio.h>
#include <stddef.h>
#include <string.pl>
#include <string_view.pl>
#include <bitset.pl>
#include <variant.pl>
#include <optional.pl>
#include <memory.pl>
#include <set.pl>
#include <map.pl>
#include <functional.pl>

int main(void) {
    /* the hashes: equal values hash alike, and a view as the string of its characters */
    string s = "hello", s2 = "hello", s3 = "hellp";
    string_view v = "hello";
    printf("%d %d %d\n", hash(s) == hash(s2), hash(s) == hash(s3), hash(s) == hash(v));
    string e;
    string_view ev;
    printf("%d %d\n", hash(e) == hash(ev), hash(e) == hash(s));
    string big = "a string of more than fifteen characters";
    string_view bigv = "a string of more than fifteen characters";
    printf("%d\n", hash(big) == hash(bigv));
    bitset<70> b, b2, b3;
    set(b, 69);
    set(b2, 69);
    set(b3, 68);
    printf("%d %d\n", hash(b) == hash(b2), hash(b) == hash(b3));
    optional<int> o = 7, o2 = 7, o3 = 8, oe, oe2;
    printf("%d %d %d %d %d\n", hash(o) == hash(o2), hash(o) == hash(o3), hash(oe) == hash(oe2), hash(o) == hash(oe), hash(o) == hash(7));
    optional<double> od = 2.5, od2 = 2.5;
    printf("%d %d\n", hash(od) == hash(od2), hash(od) == hash(2.5));
    reset(o3);
    printf("%d\n", hash(o3) == hash(oe));
    variant<int, double> x = 3, y = 3.0, z = 3;
    printf("%d %d\n", hash(x) == hash(z), hash(x) == hash(y));
    variant<int, long> a = 3, a2 = 3L;
    variant<monostate, int> m1, m2, m3 = 5;
    printf("%d %d %d\n", hash(a) == hash(a2), hash(m1) == hash(m2), hash(m1) == hash(m3));
    printf("%d %d %d\n", hash(0.0) == hash(-0.0), hash(1.5) == hash(2.5), hash(1.5) == hash(1.5));
    unique_ptr<int> p = make_unique<int>(5);
    unique_ptr<int> q;
    shared_ptr<int> sp = make_shared<int>(6);
    shared_ptr<int> sq;
    printf("%d %d %d\n", hash(p) == hash(get(p)), hash(sp) == hash(get(sp)), hash(q) == hash(sq));

    /* the truth values, and the relations with a null pointer */
    printf("%d %d %d %d\n", p ? 1 : 0, q ? 1 : 0, !p, !q);
    if (p && !q) printf("p and not q\n");
    if (q || sq) printf("one of the empty ones\n"); else printf("neither\n");
    printf("%d %d %d %d\n", p == NULL, q == NULL, p != NULL, NULL == q);
#if defined(__cplusplus) || __STDC_VERSION__ >= 202311L
    printf("%d %d %d %d %d\n", p == nullptr, q == nullptr, nullptr != p, sp == nullptr, sq == nullptr);
#else
    printf("%d %d %d %d %d\n", p == NULL, q == NULL, NULL != p, sp == NULL, sq == NULL);
#endif
    printf("%d %d %d %d\n", sp ? 1 : 0, sq ? 1 : 0, sp == NULL, sq == NULL);
    /* a literal zero is a null pointer constant, and the order beside a null pointer (1.6.132) */
    printf("%d %d %d %d %d %d\n", p == 0, q == 0, p != 0, 0 == q, sp == 0, 0 != sq);
    printf("%d %d %d %d %d %d %d %d\n", p < NULL, p > NULL, p <= NULL, p >= NULL, q < NULL, q > NULL, q <= NULL, q >= NULL);
    printf("%d %d %d %d %d %d %d %d\n", NULL < p, NULL > p, NULL <= q, NULL >= q, sp < NULL, sp > NULL, sq <= NULL, sq > NULL);
    printf("%d %d %d %d\n", sq < NULL, sq >= NULL, sp <= NULL, sp >= NULL);
    reset(p);
    printf("%d %d\n", p ? 1 : 0, p == NULL);
    optional<double> on;
    printf("%d %d %d %d\n", od ? 1 : 0, on ? 1 : 0, !od, !on);
    int passes = 0;
    while (od) { reset(od); passes++; }
    for (; !on; on = 1.5) passes++;
    do passes++; while (od);
    printf("%d %d\n", passes, on && !od ? 1 : 0);

    /* a variant's count, and the index of none */
    variant<int, double, char> vv;
    printf("%zu %zu %d\n", variant_size(vv), variant_size(x), variant_npos == (size_t)-1);

    /* equal_range: the places of a key */
    multiset<int> ms;
    for (int i = 0; i < 12; i++) insert(ms, i % 4);
    r := equal_range(ms, 2);
    int n = 0;
    for (size_t at = r.first; at != r.second; at = next(ms, at)) n += key(ms, at) == 2;
    printf("%d %d\n", n, key(ms, r.second));
    r9 := equal_range(ms, 9);
    printf("%d %d\n", r9.first == r9.second, r9.first == end(ms));
    set<int> st;
    insert(st, 5);
    insert(st, 7);
    rs := equal_range(st, 5);
    printf("%d %d\n", key(st, rs.first), key(st, rs.second));
    r6 := equal_range(st, 6);
    printf("%d %d\n", r6.first == r6.second, key(st, r6.first));
    multimap<int, long> mm;
    insert(mm, 1, 10);
    insert(mm, 2, 20);
    insert(mm, 1, 11);
    rm := equal_range(mm, 1);
    long sum = 0;
    for (size_t at = rm.first; at != rm.second; at = next(mm, at)) sum += value(mm, at);
    printf("%ld %d\n", sum, key(mm, rm.second));

    /* a part of a string with a view, and a part of a view with a string */
    int c = compare(s, 1, 3, v);
    printf("%d %d %d\n", c < 0 ? -1 : c > 0, compare(v, 0, 5, s), compare(s, 0, 5, v));
    return 0;
}
