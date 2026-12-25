// THE NAMES THAT A LAMBDA'S BODY DECLARES ITS OWN, an enumerator and a structured binding among them, beside locals of the names outside.
extern "C" int printf(const char*,...);
int run1() { double R = 0.5; int q = 1, w = 2, i = 3; struct T { int z; }; int z = 4;
  auto a = [] { enum M : short { R = 3 }; M r = R; return (int)sizeof(r) + r; };
  auto b = [] { enum { R = 5, S = R + 1 } e = S; return (int)e + R; };
  auto c = [] { struct L { int q = 6; int f() { return q; } static int w() { return 7; } int g() { return w() + this->q; } }; return L().f() + L().g(); };
  auto d = [] { int s = 0; for (int i = 0, z = 2; i < z; ++i) s += i + z; if (int q = s) s += q; while (int w = 5 - s) { s += w; break; } switch (int z = 1) { case 1: s += z; } return s; };
  auto f = [] { typedef int i; i z = 8; return z; };
  auto g = [] { int a[2] = {1, 2}; int s = 0; for (int q : a) s += q; auto [w, z] = a; return s + w + z; };
  auto h = [] { T t{5}; return t.z + T{.z = 6}.z; };
  auto k = [](auto q, int w = 3) { return q + w; };
  auto l = [] { goto z; z: return 1; };
  auto m = [] { extern int printf(const char *, ...); return sizeof(q) > 0 ? 2 : 3; };
  printf("%d %d %d %d %d %d %d %d %d %d\n", a(), b(), c(), d(), f(), g(), h(), k(1), l(), m()); return 0; }
struct P { int a, b; };
int run2() { int q = 1, w = 2, u = 3, g = 9;
  auto a = [] { P ps[2] = {{1, 2}, {3, 4}}; int s = 0; for (auto [w, u] : ps) s += w * u; for (auto &[w, u] : ps) w += u; return s + ps[0].a; };
  auto b = [] { struct L { int q = 6, w; int f() { return q + w; } int g() { return f() + w; } }; L l{1, 2}; return l.g(); };
  auto c = [] { P p{5, 6}; if (auto [q, w] = p; q < w) return q * w; return 0; };
  auto d = [] { union { int q; float w; }; q = 8; return q; };
  auto e = [] { class K { int u; public: K(int u) : u(u) {} int get() const { return u; } }; return K(4).get(); };
  auto f = [] { enum class E { q, w = 5 }; using enum E; return (int)w + (int)E::q; };
  printf("%d %d %d %d %d %d\n", a(), b(), c(), d(), e(), f()); return 0; }
int main() { run1(); run2(); return 0; }
