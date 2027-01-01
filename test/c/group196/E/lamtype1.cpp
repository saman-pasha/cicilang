// the types that a lambda's body defines (1.6.196): in its result, beside its parameters and beside outer objects of their names
extern "C" int printf(const char *, ...);
enum E { A = 1 }; struct Q { long z; };
int main() {
  auto a = [](int k) { struct P { int a; int f() { return a + 1; } }; enum { X = 3, Y }; enum class Z { q = 8 }; typedef long TL; using UL = short; P p{k}; TL t = X; UL u = Y; auto z = Z::q; auto y = Y; return p.f() + (int) t + u + (int) z + y + (int) sizeof(TL); };
  auto b = [] { enum { X = 3 }; enum class Z { q = 8 }; auto z = Z::q; return (int) z + X; }; auto c = [] { struct Q { int a; } q = {6}; return q; }; auto d = [] { struct R { int a, b; }; return R{7, 8}; };
  struct { } M = { }; auto e = [] { enum M : short { R = 3 }; M r = R; return (int) sizeof(r) + r; }; auto l = [] { enum l : int { S2 = 2 }; l e = S2; return (int) e; };
  auto g = [] { enum M : short { R = 3 }; auto &&r = R; const auto &s = R; return (int) r + s; }; auto h = [](auto x) { enum class Z : char { v = 5 }; Z z = Z::v; return (int) z + x + (int) sizeof(z); };
  auto i = [] { enum E { A = 40 }; E e = A; return (int) e; }; auto j = [] { enum { Q1 = 4 }; auto &&r = Q1; return r + 1; }; auto m = [](int k) { union U { int i; float f; } u = {k}; return u; }; auto n = [](int k) { struct { int a; } o = {k}; return o; };
  auto v = []() -> int { enum M : short { R = 4 }; M r = R; return r + (int) sizeof(r); };
  auto o = [](bool t) { if (t) { enum class K { one = 1 }; auto k = K::one; return (int) k; } return 0; };
  printf("%d %d %d %d %d %d %d %d %d %d %d %d %d %d %d\n", a(1), b(), c().a, d().b, e(), l(), g(), h(2), i(), j(), m(9).i, n(10).a, o(true), (int) sizeof(c()), A + v());
}
