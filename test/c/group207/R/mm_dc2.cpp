#include <cstdio>
struct S { int a; double d; int f() { return a; } int g(int x) const { return a + x; } }; struct D : S { int e; }; typedef S TS; using IP = int S::*;
const int ci = 7; struct R { const int &r; int v; }; constexpr R cr{ci, 2}; constexpr int k = cr.r + cr.v;
template <class T, class C> T rd(T C::**p, C &c) { return c.*(*p); }
template <class C> struct Q { int C::*m; int C::**p() { return &m; } };
int two(int S::**p, S &s) { return s.**p; } int two(double S::**p, S &s) { return (int)(s.**p * 10); }
typedef int (S::*FP)(); typedef int (S::*GP)(int) const; int call(int (S::**p)(), S &s) { return (s.**p)(); }
int main() { S s{3, 1.5}; int TS::*q = &S::a; int S::**p = &q; IP *ip = &q; double S::*dm = &S::d; const IP cq = &S::a; int S::*const *cp = &cq; void *v = &q;
  FP f = &S::f; int (S::**pf)() = &f; GP g = &S::g; GP *pg = &g; Q<S> t{&S::a}; IP arr[2] = {&S::a, &S::a}; int S::**ap = arr;
  printf("%d %d %d %d %d %d %d %d %d %d %d\n", s.**p, s.**ip, two(&q, s), two(&dm, s), s.**cp, (s.**pf)(), (s.**pg)(4), rd(&q, s), s.**t.p(), s.*ap[1], v != nullptr); printf("%d %d\n", k, call(&f, s)); }
