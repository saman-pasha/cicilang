// ... a constant's value where a statement, a new-expression, a class's list and a throw take it, and in a class that the body defines, its members' initializers too.
extern "C" int printf(const char*,...);
namespace l13 {
struct Q { int q; Q(int x) : q(x) {} Q(int x, int y) : q(x * y) {} }; struct Ag { int a, b; };
enum class C : int { a, h = 7 };
int gl(int x, int y = 5) { return x + y; }
int run() { const int kc = 7; const bool kb = true; constexpr C ke = C::h; const char *const s = "abc"; const long long kl = 1LL << 40;
  auto a = [] { if (int q = kc; q > 1) return q; return 0; };
  auto b = [] { Q q(kc); Q r = kc; Q t{kc, kc}; return q.q + r.q + t.q + Q(kc).q + Q(kc, 2).q; };
  auto c = [] { int *p = new int(kc); int v = *p; delete p; int *w = new int[kc]; w[0] = kc; v += w[0]; delete[] w; return v; };
  auto d = []() -> int { try { throw kc; } catch (int e) { return e; } return 0; };
  auto e = [] { Ag g{kc, kc}; Ag h = {1, kc}; return g.a + g.b + h.b + Ag{kc, 1}.a; };
  auto f = [] { return (int)ke + (ke == C::h) + static_cast<int>(kl >> 38); };
  auto h = [](int x) -> int { while (x < kc) { ++x; if (x == kc) break; else continue; } return x; };
  auto i = [] { return !kb ? 1 : kb && kc ? gl(kc) + gl(kc, kc) : 2; };
  auto j = [] { int m[2][kc] = {}; m[1][kc - 1] = kc; int z = kc; z += kc; z <<= kb; return m[1][kc - 1] + z + (int)sizeof(m); };
  auto k = [] { static int st = kc; unsigned u = kc; long l = kc; char ch = kc; float fl = kc; return st + (int)u + (int)l + ch + (int)fl; };
  auto l = [] { goto e; e: return kc; };
  auto m = [] { struct L { int q = kc; int r() { return q + kc; } }; return L().r(); };
  printf("%d %d %d %d %d %d %d %d %d %d %d %d\n", a(), b(), c(), d(), e(), f(), h(1), i(), j(), k(), l(), m());
  return 0; }
}
namespace l14 {
int run() { const int kc = 7;
  auto k = [] { static int st = kc; return st; };
  auto m = [] { struct L { int q = kc; int r() { return q + kc; } }; return L().r(); };
  auto n = [] { struct L { int r() { return kc; } }; return L().r() + kc; };
  struct M { int r() { return kc; } };
  printf("%d %d %d %d\n", k(), m(), n(), M().r()); return 0; }
}
int main() { l13::run(); l14::run(); return 0; }
