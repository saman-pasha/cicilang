#include <stdio.h>
#include <stdlib.h>
#include <vector.pl>
#include <array.pl>
#include <deque.pl>
#include <list.pl>
#include <span.pl>
#include <string.pl>
#include <string_view.pl>
#include <set.pl>
#include <map.pl>
typedef struct pt { int x, y; } pt;
static int sum(span<int> s) { int n = 0, k = 1; for (r := rbegin(s); r != rend(s); r++) n += k++ * *r; return n; }
int main(void) {
    vector<int> v = [1, 2, 3, 4]; for (r := rbegin(v); r != rend(v); ++r) printf("%d ", *r); r := rbegin(v); *r = 9; int i = 1; printf("| %d %d %d %d %td %d\n", v[3], r[1], r[i], *(r + 2), rend(v) - r, r < rend(v));
    printf("%d %td %d %d\n", *base(r + 1), base(r) - begin(v), *r++, *r); r += 1; --r; r -= 1; printf("%d %d %d\n", *r, r == rbegin(v), sum(v)); int a[3] = {5, 6, 7}; span<int> s = a; printf("%d %d\n", *rbegin(s), sum(a));
    array<pt, 2> p = {{{1, 2}, {3, 4}}}; for (q := rbegin(p); q != rend(p); ++q) printf("%d %d ", q->x, q->y); string t = "abc"; for (c := rbegin(t); c != rend(t); ++c) putchar(*c); *rbegin(t) = 'd'; string_view w = "xyz"; for (c := crbegin(w); c != crend(w); ++c) putchar(*c); printf(" %s\n", c_str(t));
    set<int> e = [3, 1, 2]; for (k := rbegin(e); k != rend(e); ++k) printf("%d ", *k); set<string> f = ["b", "a", "c"]; for (k := rbegin(f); k != rend(f); ++k) printf("%s ", c_str(*k)); map<int, double> m = [1: 1.5, 2: 2.5]; for (k := rbegin(m); k != rend(m); k++) { printf("%d=%g ", key(k), *value(k)); *value(k) = 0; } printf("%g\n", m[2]);
    list<int> l = [1, 2, 3]; for (k := rbegin(l); k != rend(l); ++k) *k *= 2; for (k := rbegin(l); k != rend(l); ++k) printf("%d ", *k); deque<int> d = [1, 2]; push_front(d, 0); for (k := rbegin(d); k != rend(d); ++k) printf("%d ", *k); printf("%zu\n", base(rbegin(d)));
    return 0; }
