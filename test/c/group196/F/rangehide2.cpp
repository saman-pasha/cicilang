#include <vector>
#include <map>
#include <string>
#include <cstdio>
namespace n { std::vector<int> v{1, 2, 3}; std::map<std::string, int> m{{"a", 1}, {"b", 2}}; int g[2][2] = {{1, 2}, {3, 4}}; struct P { int a, b; } ps[2] = {{5, 6}, {7, 8}}; std::vector<int> mk(int k) { return std::vector<int>(k, k); } }
struct S { std::vector<int> x{4, 5}; int f() { int s = 0; for (auto x : x) s += x; for (auto &x : this->x) x++; for (int x : n::mk(3)) s += x; return s; } };
int main() {
  int t = 0; for (int v : n::v) t += v; for (auto &v : n::v) v *= 2; for (const auto &[k, m] : n::m) t += m; for (auto &g : n::g) for (int g : g) t += g; std::printf("%d %d\n", t, n::v[2]);
  for (auto [ps, b] : n::ps) t += ps * b; for (auto &[a, ps] : n::ps) ps = a; std::printf("%d %d\n", t, n::ps[1].b); S s; std::printf("%d %d\n", s.f(), s.x[1]);
  std::vector<std::string> w{"p", "q"}; for (std::string w : w) std::printf("%s ", w.c_str()); for (auto x : { 1, 2 }) t += x; int x[2] = {3, 4}; for (long x : x) t += x; for (int k = 2; int x : x) t += x * k; std::printf("%d\n", t);
}
