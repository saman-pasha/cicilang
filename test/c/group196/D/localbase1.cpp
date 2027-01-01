#include <cstdio>
struct G { int g; int h; };
struct Empty { };
static G early = { 1, 2 };
int f1(int k) { struct M : G { int z; }; M m; m.g = 2; m.h = 3; m.z = 4; G &b = m; return b.g * 100 + b.h * 10 + m.z + k; }
int f2(int k) { struct L { int l; }; struct M : public L { int z; int s() { return l + z; } }; M m; m.l = 5; m.z = 6; return m.s() + k + (int)sizeof(M); }
int f3() { struct T : Empty { int v; }; return (int)sizeof(T); }
int f4() { struct A { int a = 7; }; struct B : A { int b = 8; }; struct C : B { int c = 9; }; C c; return c.a * 100 + c.b * 10 + c.c; }
template <class T> int f5(T t) { struct P { T p; }; struct Q : P { T q; }; Q q; q.p = t; q.q = t + 1; return (int)(q.p * q.q); }
struct K { int m() { struct N : G { int n; }; N n; n.g = 3; n.n = 4; return n.g + n.n + early.h; } };
int main() {
  G later = { 5, 6 }; K k;
  std::printf("%d %d %d %d %d %d %d %d\n", f1(1), f2(1), f3(), f4(), f5(3), f5(2.5), k.m(), later.g + early.g + (int)sizeof(G));
  auto lam = [](int x) { struct R : G { int r; }; R r; r.g = x; r.r = 1; return r.g + r.r; };
  std::printf("%d\n", lam(4));
}
