// ... by a typedef's, an alias's, a using-directive's and an inline namespace's name, in a constructor defined out of its class and in templates (1.6.196)
#include <cstdio>
namespace n { struct W { int a; struct { int b, c; }; int d; }; struct S { int a; struct { int b, c; }; int d; }; inline namespace v1 { struct V { int a; struct { int b, c; }; int d; }; } }
struct S { struct { int a, b; }; int c; }; typedef S A[2]; using B = S; typedef struct { int k; struct { int l, m; }; int o; } T;
namespace { struct U { int a; struct { int b, c; }; int d; }; } namespace q { struct Z { S s; int k; Z(); int f(); }; }
q::Z::Z() : s{ { 7 }, 8 }, k(1) {}
int q::Z::f() { S t = { { 3 }, 4 }; S u; u = { { 5 }, 6 }; return t.b * 1000 + t.c * 100 + u.b * 10 + u.c; }
using namespace n;
template <class X> struct G { X x; struct { X y, z; }; X w; X s() const { return x * 1000 + y * 100 + z * 10 + w; } };
template <class X> struct H { G<X> g = { 1, { 2 }, 3 }; };
int sum(::S s) { return s.a * 100 + s.b * 10 + s.c; }
int main() {
  n::S a = { 1, { 2 }, 3 }; A b = { { { 1 }, 2 }, { { 3 }, 4 } }; B c = { { 1 }, 2 }; T d = { 1, { 2 }, 3 }; U e = { 1, { 2 }, 3 }; n::V f = { 1, { 2 }, 3 }; U g = { 1, { 2 }, 3 }; q::Z z;
  std::printf("%d %d|%d %d|%d %d|%d %d|%d %d|%d %d|%d %d|%d %d %d\n", a.c, a.d, b[1].b, b[1].c, c.b, c.c, d.m, d.o, e.c, e.d, f.c, f.d, g.c, g.d, z.s.b, z.s.c, z.f());
  a = { 1, { 2 }, 3 }; c = { { 1 }, 2 }; d = { 1, { 2 }, 3 }; e = { 1, { 2 }, 3 }; f = { 1, { 2 }, 3 }; b[0] = { { 4 }, 5 }; std::printf("%d %d|%d %d|%d %d|%d %d|%d %d|%d %d\n", a.c, a.d, c.b, c.c, d.m, d.o, e.c, e.d, f.c, f.d, b[0].b, b[0].c);
  H<int> h; G<long> i; i = { 4, { 5 }, 6 }; std::printf("%d %ld %d\n", h.g.s(), i.s(), sum({ { 1 }, 2 })); auto l = [](int k) { ::S s = { { k }, k + 1 }; return s; }; std::printf("%d %d\n", l(4).b, l(4).c);
  W w = { 1, { 2 }, 3 }; std::printf("%d %d\n", w.c, w.d);
  { typedef n::S S; S s = { 1, { 2 }, 3 }; std::printf("%d %d\n", s.c, s.d); } { ::S s = { { 1 }, 2 }; std::printf("%d %d\n", s.b, s.c); }
}
