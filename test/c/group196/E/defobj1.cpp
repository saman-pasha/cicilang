extern "C" int printf(const char *, ...);
struct T { int a; } g1 = { 6 }, garr[2] = { { 7 }, { 8 } }, *gp = &garr[1];
auto g2 = g1; auto g3 = gp; auto g4 = garr; auto g5 = *gp; auto &g6 = g1; decltype(g1) g7 = { 9 }; const auto g8 = g1; auto *g9 = &g1;
namespace n { union U { int i; float f; } u = { 3 }; auto u2 = u; struct T { long b; } t = { 77 }; auto t2 = t; decltype(t) t3 = t; }
struct C1 { int k; C1(int x) : k(x) { } int get() const { return k; } } c1(5); auto c2 = c1; auto c3 = c1.get();
template <class X> int tf(X x) { auto y = x; return (int) sizeof(y); }
struct Hold { struct In { int z; } in; int w; } hold = { { 1 }, 2 }; auto hin = hold.in; auto hold2 = hold;
int main() {
  struct L { int a; } a = { 1 }, b = { 2 }; auto c = b; auto &d = a; d.a = 10; auto e = &b; decltype(a) f = a; static auto s = b;
  struct M { int m; int get() { return m * 2; } } m1 = { 4 }; auto m2 = m1; m2.m = 5;
  auto lam = [&] { auto q = b; struct Z { int z; } z = { 6 }; auto z2 = z; return q.a + z2.z; };
  { auto T = g1; T.a = 60; printf("%d ", T.a); }
  for (auto x : garr) printf("%d ", x.a);
  printf("%d %d %d %d %d %d %d %d\n", g2.a, g3->a, g4[0].a, g5.a, g6.a, g7.a, g8.a, g9->a);
  printf("%d %ld %ld %d %d %d %d %d %d\n", n::u2.i, n::t2.b, n::t3.b, c2.get(), c3, tf(g1), tf(n::t), hin.z, hold2.in.z + hold2.w);
  printf("%d %d %d %d %d %d %d %d\n", c.a, a.a, e->a, f.a, s.a, m1.get(), m2.get(), lam());
}
