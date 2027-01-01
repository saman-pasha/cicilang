// a reference's initializer that is a value with a drop lives as long as the reference, `const auto &', `auto &&' and `const auto' over an instance's
// value and over a struct that holds one, and a const object of such a struct (1.6.214)
#include "../../run/autodrop.pl"
#include <vector.pl>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct two { int k; track<int> t; };
struct cnt { int k; vector<int> v; };
static two mk(const char *n, int k) { return {k, tracked<int>(n, k)}; }
static vector<int> row(int a, int b) { vector<int> v; push(v, a); push(v, b); return v; }
struct hol { cnt c; cnt make() const { return {c.k + 1, row(c.k, 5)}; } static cnt &glob() { static cnt g = {3, row(40, 41)}; return g; } };
struct cls { vector<int> v; int h() const { return (int)len(v); } };
static cls mc(int k) { cls c = {row(k, k + 1)}; return c; }
int main() { const auto &cr = mc(12); auto &&cs = mc(13); const auto cv = mc(14); printf("%d %d %d\n", cr.v[1], cs.v[0], cv.v[1]);
    { const two &a = mk("a", 1); two &&b = mk("b", 2); const auto &c = mk("c", 3); auto &&d = mk("d", 4); const two &e = two{5, tracked<int>("e", 5)}; const two f = mk("f", 6); const auto g = mk("g", 7);
      printf("%d %d %d %d %d %d %d\n", a.k, b.k, c.t.val, d.k, e.t.val, f.k, g.k); const two h[2] = {mk("h0", 8), mk("h1", 9)}; printf("%d\n", h[1].k); }
    vector<int> v = row(1, 2); const auto &r = v; auto &&s = v; const auto *p = &v; const auto w = row(3, 4); auto &&x = row(5, 6); const vector<int> &y = row(7, 8); const auto &z = row(9, 10); push(s, 11);
    printf("%d %d %d %d %d %d %d %d\n", r[1], s[2], (int)len(*p), w[0], x[1], y[0], z[1], (int)len(v));
    hol o; o.c.k = 6; printf("%d %d %d\n", o.make().v[0], hol::glob().v[1], (int)len(o.make().v)); const auto &m = o.make(); auto q = o.make(); o.make(); printf("%d %d\n", m.v[1], q.v[0]); return 0;
}
