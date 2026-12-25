// a conditional whose one arm's class derives from the other's, and the pairs that a composite type joins
#include <stdio.h>
struct P { int a; }; struct D : P { int b; }; struct Q { int q; }; struct M2 : Q, P { int m; };
struct S { int v; S(int x) : v(x) {} S(const S &o) : v(o.v) { printf("copy%d ", v); } ~S() { printf("gone%d ", v); } }; struct T : S { int w; T(int x) : S(x), w(1) {} };
struct B { virtual int id() const { return 1; } }; struct C : B { int id() const override { return 2; } };
int f(int c) { P p = {1}; D d = {{2}, 3}; M2 m = {{4}, {5}, 6}; (c ? d : p).a += 10; (c ? p : m).a += 100; P r = c ? d : p; const P &k = c ? m : p; printf("%d %d %d %d %d\n", p.a, d.a, m.a, r.a, k.a); return (c ? D{{7}, 8} : p).a; }
int main() { printf("%d %d\n", f(0), f(1)); S s(20); T t(30); for (int c = 0; c < 2; c++) { S r = c ? t : s; printf("%d ", r.v); const S &k = c ? s : t; printf("%d ", k.v); } printf("\n");
  B b; C cc; for (int c = 0; c < 2; c++) printf("%d ", (c ? cc : b).id()); int x = 3; const int *cp = &x; int *p = &x; void *v = &x; for (int c = 0; c < 2; c++) printf("%d %d %d ", *(c ? cp : p), (c ? v : p) == p, (c ? nullptr : p) == p); printf("\n"); return 0; }
