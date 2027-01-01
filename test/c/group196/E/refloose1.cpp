// references own nothing
#include <cstdio>
struct S { int k; int a[3]; S *n; }; S gs{1, {2, 3, 4}, nullptr}; S *p = &gs; S **pp = &p; enum E { A = 4 }; namespace n { enum { B = 6 }; int *q = &gs.k; } struct C { enum { D = 7 }; };
int g(S *s) { int &r = s->k; int &t = s->a[1]; const int &c = C::D; return r + t + c; }
int main() { int &g1 = p->k; g1 = 8; int &h = (*pp)->a[0]; h = 5; for (int &x : p->a) x++; const int &a = n::B; const double &d = A; const long &l = n::B; int &m = *n::q; m++; auto &u = p->a; u[2] = 9; auto &&w = p->k; w++; S &s2 = *p; s2.k++;
  for (auto &x : u) printf("%d ", x); printf("%d %d %g %ld %d %d\n", gs.k, a, d, l, g(p), s2.a[2]); { enum F : long { G = 1 }; auto &&e = G; const auto &f = G; printf("%d %d\n", (int) e, (int) f); } }
