#include <cstdio>
constexpr int f(int a) { return a + 1; }
struct A { int x : f(2); int y : f(4); unsigned z : f(1) + 1; };
struct B { union { int a[f(2)]; long l; }; struct { char q[f(3)]; } in; };
struct Base { char c[f(4)]; }; struct Der : Base { char d[f(1)]; }; struct Der2 : Der { char e; };
struct V { virtual int g() { return 1; } char c[f(8)]; }; struct W : V { int g() { return 2; } char d[f(0)]; };
struct X : virtual Base { int i[f(2)]; };
int main() { A a = { 3, -5, 7 }; B b; b.in.q[3] = 1; Der2 d; d.e = 5; d.c[4] = 1; d.d[1] = 2; W w; V *p = &w; w.c[8] = 3; w.d[0] = 4; X x; x.i[2] = 3; x.c[4] = 9;
  printf("%d %d %d %d %d %d %d\n", (int) sizeof(A), a.x, a.y, a.z, (int) sizeof(B), (int) sizeof(Der2), d.e + d.c[4] + d.d[1]); printf("%d %d %d %d %d\n", (int) sizeof(W), p->g(), w.c[8] + w.d[0], (int) sizeof(X), x.i[2] + x.c[4]); }
