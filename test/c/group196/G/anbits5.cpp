#include <stdio.h>
struct W { int i; int : 0; int j; W() : i(1), j(3) {} }; struct Q { W a; int k; }; struct C { int a = 1; int : 7; int b = 2; bool operator==(const C &) const = default; }; struct K { const int a = 4; int : 2; int b = 5; };
struct V { int : 5; int a; virtual int f() { return a; } V(int x) : a(x) {} }; struct D : V { int : 9; int q; D() : V(6), q(7) {} }; template<class T> struct T1 { T a; int : 3; T b; T1(T x) : a(x), b(x + 1) {} };
int main() { W w; Q q = { w, 2 }, r = q; w = W(); printf("%d %d\n", r.a.j, r.k); C c, d; d.b = 3; K k, k2 = k; printf("%d %d %d %d\n", c == d, c != d, k2.a, k2.b);
  D x, y = x; y.q = 8; x = y; printf("%d %d %d\n", x.f(), x.q, y.a); T1<int> t(5), u = t; u = t; auto [a, b] = c; printf("%d %d %d %d\n", u.a, u.b, a, b); return 0; }
