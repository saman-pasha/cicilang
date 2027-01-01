#include <stdio.h>
#include <compare>
struct M { int v; M(int a = 1) : v(a) {} M(const M &o) : v(o.v + 1) {} M &operator=(const M &o) { v = o.v + 10; return *this; } };
struct W { int i; int : 0; int j; int : 3; M m; W() : i(1), j(3) {} }; struct C { int a = 1; int : 7; int b = 2; bool operator==(const C &) const = default; auto operator<=>(const C &) const = default; };
struct K { const int a = 4; int : 2; int b = 5; }; struct V { int : 5; int a; virtual int f() { return a; } V(int x) : a(x) {} }; struct D : V { int : 9; int q; D() : V(6), q(7) {} };
template<class T> struct T1 { T a; int : 3; T b; T1(T x) : a(x), b(x + 1) {} };
int main() { W w, w2 = w; w2.i = 5; w = w2; W w3(static_cast<W &&>(w2)); printf("%d %d %d %d %d\n", w.i, w.j, w.m.v, w3.i, w3.m.v); C c, d; d.b = 3; printf("%d %d %d\n", c == d, c != d, c < d); K k, k2 = k; printf("%d %d\n", k2.a, k2.b);
  D x, y = x; y.q = 8; x = y; printf("%d %d %d\n", x.f(), x.q, y.a); T1<int> t(5), u = t; u = t; printf("%d %d\n", u.a, u.b); auto [a, b] = c; printf("%d %d\n", a, b); C arr[2] = { { 3, 4 }, { .b = 6 } }; printf("%d %d %d\n", arr[0].b, arr[1].a, arr[1].b); return 0; }
