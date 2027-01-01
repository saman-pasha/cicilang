extern "C" int printf(const char *, ...);
#include <string>
#include <array>
struct P { int a, b; constexpr int sum() const { return a + b; } int two() { return 2 * sum(); } };
static const P sp[] = {{1, 2}, {3, 4}}; constexpr P cp[2] = {{5, 6}, {7, 8}}; P gp[3] = {{1, 1}};
template <class T, int N> struct Arr { T v[N]; int total() const { int s = 0; for (auto &x : v) s += x.sum(); return s; } int tw() { int s = 0; for (auto &x : v) s += x.two(); return s; } T *begin() { return v; } };
template <int N> int tot(const P (&a)[N]) { int s = 0; for (auto &p : a) s += p.sum(); for (auto p : a) s += p.two(); return s; }
constexpr int csum() { int s = 0; for (auto p : cp) s += p.sum(); for (auto &p : cp) s += p.sum(); return s; }
static_assert(csum() == 52);
struct Lit { const char *n; int (*f)(int); }; int inc(int x) { return x + 1; } int dbl(int x) { return x * 2; }
enum class E { A, B, C };
const char *name(E e) { switch (e) { case E::A: return "A"; case E::B: return "B"; default: return "C"; } }
struct Node { const char *k; Node *next; P p[2]; int all() { int s = 0; for (auto &q : p) { for (auto &r : next->p) s += q.sum() * r.sum(); } return s; } };
int calls = 0; Node &nd(Node &n) { calls++; return n; }
int main() {
  int s = 0; for (auto &p : sp) s += p.sum(); for (const auto p : cp) s += p.sum(); for (auto &p : gp) { p.a += 2; s += p.two(); } printf("%d %d\n", s, gp[2].a);
  Arr<P, 2> a{{{1, 2}, {3, 4}}}; printf("%d %d %d %d\n", a.total(), a.tw(), tot(sp), csum());
  Lit ls[] = {{"inc", inc}, {"dbl", dbl}}; for (auto &l : ls) printf("%s=%d ", l.n, l.f(20)); for (auto [n, f] : ls) printf("%s=%d ", n, f(5)); printf("\n");
  for (auto e : {E::A, E::C}) printf("%s ", name(e)); E es[] = {E::B, E::C}; for (auto e : es) printf("%s ", name(e)); for (E e : es) printf("%s ", name(e)); printf("\n");
  Node m{"m", nullptr, {{1, 1}, {2, 2}}}; Node n{"n", &m, {{3, 3}, {4, 4}}}; printf("%d\n", n.all());
  for (auto &p : nd(n).p) printf("%d ", p.sum()); printf("%d\n", calls);
  int k = 0; for (auto p : gp) { switch (p.sum()) { case 5: k += 1; break; case 2: k += 10; continue; default: break; } if (p.a == 99) break; k += 100; } printf("%d\n", k);
  auto lam = [&] { int t = 0; for (auto &p : gp) t += p.sum(); for (auto p : a.v) t += p.sum(); return t; }; printf("%d\n", lam());
  std::string w[] = {"x", "yy", "zzz"}; size_t len = 0; for (const auto &x : w) len += x.length(); for (const std::string &x : w) len += x.length(); printf("%zu\n", len);
  std::array<P, 2> sa{{{1, 2}, {3, 4}}}; for (auto p : sa) printf("%d ", p.sum()); for (auto &p : sa) printf("%d ", p.two()); printf("\n");
  const int ci[] = {1, 2}; for (auto x : ci) { x++; printf("%d ", x); } const char *names[] = {"p", "q"}; for (auto nm : names) { nm = "z"; printf("%s", nm); } for (auto &nm : names) nm = "r"; printf("%s\n", names[1]);
  static P st[2] = {{9, 9}}; for (auto &p : st) printf("%d ", p.sum()); int g[2][3] = {{1, 2, 3}, {4, 5, 6}}; int t = 0; for (auto r : g) t += r[1]; for (const auto &r : g) for (auto x : r) t += x; printf("%d\n", t);
}
