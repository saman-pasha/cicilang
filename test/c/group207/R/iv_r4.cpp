#include <cstdio>
#include <vector>
#include <map>
#include <string>
#include <set>
#include <list>
namespace n1 {
struct B { int v; }; struct D : B { int w; };
struct It { int i; int operator*() const { return i; } It &operator++() { ++i; return *this; } bool operator!=(const It &o) const { return i != o.i; } };
struct R { It begin() const { return It{0}; } It end() const { return It{3}; } };
int go() {
  std::vector<int> v{1, 2, 3}; std::map<std::string, int> m{{"a", 1}, {"b", 2}}; std::vector<bool> vb{true, false}; std::set<std::string> s{"x", "yy"}; std::vector<D> ds(2); const std::vector<std::string> cs{"q"}; int n = 0;
  for (int &x : v) x *= 2; for (const int &x : v) n += x; for (auto &x : v) n += x; for (const long &x : v) n += x; for (long &&x : v) n += x; for (auto &&x : vb) { x = true; n++; } for (bool x : vb) n += x;
  for (auto &p : m) { p.second += 1; n += p.second; } for (const auto &[k, w] : m) n += w + k.size(); for (auto &[k, w] : m) w = 7; for (std::pair<const std::string, int> &p : m) n += p.second; for (const std::pair<std::string, int> &p : m) n += p.second; for (std::pair<std::string, int> p : m) n += p.second;
  for (const std::string &t : s) n += t.size(); for (const auto &t : cs) n += t.size(); for (B &b : ds) { b.v = 4; n += b.v; } for (const B &b : ds) n += b.v; for (int x : R()) n += x; for (const int &x : R()) n += x; for (int &&x : R()) n += x; for (auto &&x : R()) n += x;
  int a[3] = {1, 2, 3}; for (int &x : a) n += x; for (const long &x : a) n += x; const char *z[] = {"a", "bc"}; for (const char *&q : z) n += *q; for (const char *const &q : z) n += *q; for (const std::string &q : z) n += q.size();
  std::printf("%d %d %d\n", n, v[0], (int)vb[1]); return 0; }
}
int main() {
  printf(" = %d\n", n1::go());
}
