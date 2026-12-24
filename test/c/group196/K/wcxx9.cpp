#include <initializer_list>
#include <cstdio>
struct P2 { int x, y; }; P2 mk(); enum E { E1, E2 }; enum class SC { A };
class Base { public: virtual ~Base(); virtual int v(int a, int b) { return 1; } virtual int o(int); };
class Der : public Base { int priv; int *pp = nullptr; static int st; const int cst = 4; public: int o(int k) override; int v(int a, int) override { return a; } Der() {} };
int Der::o(int k) { int loc = k; auto l = [this](int z) { return 1; }; return l(1); }
int f(int a, int &r, const int *cp, E e) {
  auto [x, y] = mk();
  auto [x2, y2] = mk();
  int s = 0; for (auto q : {1, 2}) { }
  E un = E1; SC sc = SC::A; const char *str = "a"; const char arr[] = "abc"; int &rr = r; int *np = nullptr;
  int cnt; cnt = 1; cnt += 2; int c3 = 0; c3++; ++c3;
  P2 ps; ps.x = 1; P2 pz = mk(); P2 pn = {1, 2};
  Der dd; Der *hp = new Der; delete hp;
  unsigned u = 1; if (u == a) return 1; if (a < 0u) return 2; if (e == a) return 3;
  static_assert(sizeof(int) == 4);
  return x2; }
template <typename F> int call(F f2) { return f2(1); }
static inline int si(int a) { return a; } static int sf() { return 1; } static int sg(); extern int eg; static const int K1 = 3; const int K2 = 4; constexpr int K3 = 5; static int sv; const char *const nm = "x"; namespace { const int K4 = 1; struct An { int m(int q) { return 1; } }; void anf(); }
int h(int argc, char **argv) { return call([](int w) { return 2; }) + call([=](int w2) { return argc + w2; }); }
int sw(E e) { switch (e) { case E1: { int inn; } return 1; case E2: ; } return 0; }
int ov(int p, int); int ov(int p, int q) { p = 3; return q; }
int main() { try { h(1, nullptr); } catch (...) { int cc; } int x = 1, y = x; return 0; }
