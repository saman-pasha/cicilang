// ... two classes of one name, a nested, a local and an unnamed namespace's class (1.6.196)
#include <cstdio>
struct S { int a; struct { int b, c; }; int d; };
namespace n { struct S { struct { int a, b; }; int c, d; }; int f() { S s = { { 1 }, 3, 4 }; return s.b * 100 + s.c * 10 + s.d; } S g; void h() { g = { { 1 }, 3, 4 }; } }
struct O { struct S { int a; int b; struct { int c, d; }; int e; }; S s = { 1, 2, { 3 }, 5 }; int f() { S t = { 1, 2, { 3 }, 5 }; return t.d * 10 + t.e; } };
namespace m { struct S { int x[2]; int y; }; int f() { S s = { { 1 }, 3 }; return s.x[1] * 10 + s.y; } }
int h() { int r = 0; { struct S { struct { int i, j; }; int k; }; S s = { { 1 }, 2 }; r = s.j * 10 + s.k; } S s = { 1, { 2 }, 4 }; return r * 100 + s.c * 10 + s.d; }
int lone() { struct Lone { int a; struct { int b, c; }; int d; }; Lone l; l = { 1, { 2 }, 4 }; return l.c * 10 + l.d; }
int main() { std::printf("%d\n", lone()); std::printf("%d\n", h()); S s = { 1, { 2 }, 4 }; std::printf("%d %d\n", s.c, s.d); std::printf("%d\n", n::f()); n::S t = { { 5 }, 6, 7 }; std::printf("%d %d %d\n", t.b, t.c, t.d); n::h(); std::printf("%d %d %d\n", n::g.b, n::g.c, n::g.d); O o; std::printf("%d %d %d\n", o.s.d, o.s.e, o.f());
  O::S q = { 1, 2, { 3 }, 5 }; std::printf("%d %d\n", q.d, q.e); m::S r = { { 1 }, 3 }; std::printf("%d %d %d\n", r.x[1], r.y, m::f()); s = { 1, { 2 }, 5 }; std::printf("%d %d\n", s.c, s.d); struct S { int k; struct { int l, m; }; int n; }; S u = { 1, { 2 }, 3 }; std::printf("%d %d\n", u.m, u.n); u = { 4, { 5 }, 6 }; std::printf("%d %d\n", u.m, u.n); }
