#include <cstdio>
struct S { int v; }; struct P { int v; P(int a) : v(a) {} };
struct B { operator S() const { return S{5}; } operator int() const { return 6; } operator const char *() const { return "seven"; } operator P() const { return P(8); } explicit operator bool() const { return true; } };
struct D : B { int q; }; struct D2 : D { };
int f(S s) { return s.v; }
int f1(const S &s) { return s.v; }
int f2(S &&s) { return s.v; }
int g(int i) { return i; }
int g1(const int &i) { return i; }
const char *h(const char *p) { return p; }
int k(P p) { return p.v; } int k1(const P &p) { return p.v; }
struct M { int m(S s) { return s.v; } int n(int i) { return i; } M(S s) : z(s.v) {} int z; };
int main() {
  D d; D2 e; const D2 c{};
  printf("%d %d %d %d %d %s %d %d\n", f(d), f1(d), f2(d), g(d), g1(d), h(d), k(d), k1(d));
  printf("%d %d %d %d %d %s %d %d\n", f(e), f1(e), f2(e), g(e), g1(e), h(e), k(e), k1(e));
  printf("%d %d %s %d\n", f(c), g(c), h(c), k(c));
  M m(d); M m2(e); printf("%d %d %d %d\n", m.m(e), m.n(d), m.z, m2.z);
  S s = d; S s2(e); const S &r = e; int i = e; P p = d; const char *q = e; int (*pf)(S) = f; int (*pg)(int) = g;
  printf("%d %d %d %d %d %s %d %d\n", s.v, s2.v, r.v, i, p.v, q, pf(d), pg(e));
  if (d) printf("yes\n"); printf("%d\n", d + 1); s = d; i = d; printf("%d %d %d\n", s.v, i, d ? 1 : 0);
  auto l = [](S x) { return x.v; }; printf("%d\n", l(d)); S arr[2] = {d, e}; printf("%d\n", arr[1].v); int ia[2] = {d, e}; printf("%d\n", ia[1]);
}
