// ... in a member's, a base's, a return's, an argument's and an array's list, and in a constructor's member initializer (1.6.196)
#include <cstdio>
#include <cstdlib>
struct S { int a; struct { int b, c; }; int d; };
typedef struct { int a; struct { int b, c; }; } TS;
namespace n { struct N { struct { int p, q; }; S s; }; }
struct O { S s; int k = 3; S t = { 1, { 2, 3 }, 4 }; };
struct D { int a; struct { int b = 5; int c = 6; }; int d = 7; };
struct Arr { int n; struct { int v[2]; S s; }; };
struct W { div_t q; struct { int a, b; }; };
S f(S x) { return { 1, { x.b, 3 }, 4 }; }
int sum(const S &s) { return s.a * 1000 + s.b * 100 + s.c * 10 + s.d; }
struct M { S m; S get() const { return { m.a, { m.c, m.b }, m.d }; } M() : m{ 9, { 8, 7 }, 6 } {} };
constexpr S cs = { 1, { 2, 3 }, 4 };
static_assert(cs.c == 3 && cs.d == 4, "");
int main() {
  TS t = { 1, { 2, 3 } }; n::N m = { { 1, 2 }, { 3, { 4, 5 }, 6 } }; const S c[] = { { 1, { 2, 3 }, 4 }, { 5, { 6 }, 7 } };
  std::printf("%d %d %d\n", t.a, t.b, t.c); std::printf("%d %d %d %d\n", m.p, m.q, m.s.c, m.s.d); std::printf("%d %d %d\n", sum(c[0]), sum(c[1]), (int)(sizeof(c) / sizeof(c[0])));
  auto y = S{ 1, { 2, 3 }, 4 }; std::printf("%d %d\n", sum(y), sum(f({ 1, { 2, 3 }, 4 }))); S *p = new S{ 1, { 2, 3 }, 4 }; std::printf("%d\n", sum(*p)); delete p;
  static S s{ 1, { 2, 3 }, 4 }; std::printf("%d %d\n", sum(s), sum(S({ 4, { 3, 2 }, 1 }))); O o = { { 1, { 1, 1 }, 1 } }; std::printf("%d %d %d\n", sum(o.s), o.k, sum(o.t));
  D d = { 1, { 2 } }; std::printf("%d %d %d %d\n", d.a, d.b, d.c, d.d); Arr a = { 1, { { 2, 3 }, { 4, { 5, 6 }, 7 } } }; std::printf("%d %d %d\n", a.v[1], a.s.b, a.s.d);
  W w = { { 1, 2 }, { 3, 4 } }; std::printf("%d %d %d\n", w.q.rem, w.a, w.b); std::printf("%d\n", sum(M().get())); auto l = [](int k) -> S { return { k, { k, k }, k }; }; std::printf("%d\n", sum(l(2)));
}
