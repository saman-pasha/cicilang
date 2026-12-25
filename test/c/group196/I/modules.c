/* THE MODULES' FORMS OF 1.6.214: a span's fixed extent and its bytes, extract and an insert's hint, a unique_ptr of an array and
   with a deleter, visit of two variants, the alternative named by its place */
#include <stdio.h>
#include <stdlib.h>
#include <span.pl>
#include <vector.pl>
#include <array.pl>
#include <string.pl>
#include <set.pl>
#include <map.pl>
#include <unordered_set.pl>
#include <unordered_map.pl>
#include <algorithm.pl>
#include <memory.pl>
#include <variant.pl>
#include <tuple.pl>
#include <string_view.pl>
static int sum3(span<const int, 3> s) { int t = 0; for (size_t i = 0; i < len(s); i++) t += s[i]; return t; }
static int sum(span<const int> s) { int t = 0; for (const int *p = begin(s); p != end(s); p++) t += *p; return t; }
static int dels;
static void del(own int *p) { dels += *p; free(p); }
static int sh_int_int(int a, int b) { return a + b; }
static int sh_int_double(int a, double b) { return a * 10 + (int)b; }
static int sh_double_int(double a, int b) { return (int)a * 100 + b; }
static int sh_double_double(double a, double b) { return (int)(a * b); }
int main(void) {
    int a[3] = {3, 1, 2}; span<int, 3> s = a; s[1] = 5; printf("%zu %d %d %d %d\n", len(s), sizeof s == sizeof(int *), sum3(a), sum3(s), sum(s));
    span<int> d = s; span<int> f = first(s, 2), g = subspan(s, 1); printf("%zu %zu %d %zu\n", len(d), len(f), g[0], size_bytes(s));
    vector<int> v = [7, 8, 9]; span<int, 3> w = v; printf("%d\n", back(w)); sort(s); printf("%d %d %d\n", a[0], a[1], a[2]);
    a[0] = 0x01020304; span<const unsigned char> b = as_bytes(s); printf("%zu %d\n", len(b), b[0] + b[1] + b[2] + b[3]); as_writable_bytes(s)[4] = 0; printf("%d\n", a[1]);
    array<int, 1 + 2> r = {4, 5, 6}; span<int, 3> x = r; printf("%d\n", x[2]);
    set<int> q = [1, 2, 3]; int e = extract(q, 2); printf("%d %zu %d\n", e, len(q), contains(q, 2)); insert(q, end(q), 4); printf("%zu\n", len(q));
    map<string, int> m = ["a": 2, "b": 4]; int got = extract(m, "b"); printf("%d %zu\n", got, len(m)); insert(m, begin(m), "c", 6); printf("%zu %d\n", len(m), m["c"]);
    set<string> t = ["x", "y"]; string y = extract(t, "x"); printf("%s %zu\n", c_str(y), len(t));
    unordered_set<int> u = [1, 2, 3]; int k = extract(u, 1); printf("%d %zu\n", k, len(u)); insert(u, end(u), 8); max_load_factor(u, 0.5); printf("%zu %g\n", len(u), max_load_factor(u));
    unordered_map<int, double> n; insert(n, 1, 2.5); double z = extract(n, 1); printf("%g %zu\n", z, len(n));
    unique_ptr<int[]> p = make_unique<int[]>(4); p[1] = 3; printf("%d %d %zu %d\n", p[0], p[1], len(p), p ? 1 : 0); unique_ptr<string[]> ps = make_unique<string[]>(2); ps[1] = "long enough to be on the heap"; printf("%zu\n", len(ps[1]));
    { own(del) int *raw = (int *)malloc(sizeof(int)); if (!raw) return 1; *raw = 7; unique_ptr<int, del> h = move(raw); printf("%d %d\n", *h, get_deleter(h) == del); } printf("%d\n", dels);
    own(fclose) FILE *fp = fopen("/dev/null", "r"); unique_ptr<FILE, fclose> file = move(fp); printf("%d\n", file ? 1 : 0); reset(file); printf("%d\n", file ? 1 : 0);
    variant<int, double> i = 1, j = 2.5; printf("%d %d %d %d\n", visit<sh>(i, i), visit<sh>(i, j), visit<sh>(j, i), visit<sh>(j, j));
    variant<int, int> o = in_place_index<1>(4); printf("%zu %d\n", index(o), get<1>(o)); emplace<0>(o, 6); printf("%zu\n", index(o)); o = in_place_index<1>(5); printf("%zu\n", index(o));
    variant_alternative<1, variant<int, double> > alt = 2.5; tuple_element<0, tuple<char, double> > el = 'c'; printf("%g %zu\n", alt, sizeof el);
    printf("%s %zu\n", c_str("suf"s), len("a\0b"s)); string_view sv = "view"sv; printf("%zu\n", len(sv));
    return 0;
}
