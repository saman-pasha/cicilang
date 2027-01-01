#include <cstdio>
struct H { typedef struct { int a; int f() { return a + 1; } } T; T t; typedef struct W { int a; W() : a(9) { } } W, *WP, WA[2]; W w; WP wp; WA wa; typedef union Un { int i; int f() { return i; } } Un; Un un; };
template <class X> struct Q { typedef struct M { X x; X g() { return x; } } M; M m; X h() { M n; n.x = 5; return n.g() + m.g(); } };
class P { typedef struct I { int v; I() : v(3) { } } I; I i; public: int g() { return i.v; } };
int main() { H h; h.t.a = 1; h.wp = &h.wa[1]; h.un.i = 4; printf("%d %d %d %d %d\n", h.t.f(), h.w.a, h.wp->a, h.un.f(), (int) sizeof(H::WA)); H::T t2 = { 7 }; H::W w2; printf("%d %d\n", t2.f(), w2.a);
  Q<int> q; q.m.x = 2; printf("%d %d\n", q.h(), P().g()); Q<int>::M m2 = { 8 }; printf("%d\n", m2.g()); }
