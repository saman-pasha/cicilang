#include <vector>
#include <string>
#include <queue>
#include <utility>
#include <cstdio>
#include <map>
#include <set>
namespace n1 {
int go() {
  auto cmp = [](const std::string &a, const std::string &b) { return a < b; }; std::pair<std::string, int> p{"a", 0};
  std::priority_queue<std::string, std::vector<std::string>, decltype(cmp)> q(cmp); { auto &[n, c] = p; q.push(n); }
  while (q.size()) { q.pop(); } return 0; }
}
namespace n2 {
int go() {
  auto cmp = [](const std::string &a, const std::string &b) { return a < b; }; std::pair<std::string, int> p{"a", 0};
  std::priority_queue<std::string, std::vector<std::string>, decltype(cmp)> q(cmp); { auto &n = p.first; q.push(n); }
  while (q.size()) { q.pop(); } return 0; }
}
namespace n3 {
int go() {
  auto cmp = [](const std::string &a, const std::string &b) { return a < b; }; std::map<std::string, int> in{{"a", 0}, {"b", 1}};
  std::priority_queue<std::string, std::vector<std::string>, decltype(cmp)> q(cmp); for (auto &[n, c] : in) q.push(n);
  while (q.size()) { auto n = q.top(); q.pop(); printf("%s\n", n.c_str()); }
  std::set<std::string, decltype(cmp)> s(cmp); for (auto &[n, c] : in) s.insert(n); for (auto &[n, c] : in) s.emplace(n + "x"); printf("%zu %s\n", s.size(), s.begin()->c_str());
  std::map<std::string, std::string, decltype(cmp)> m(cmp); for (auto &[n, c] : in) m[n] = n; for (auto &[n, c] : in) m.insert({n + "y", n}); printf("%zu %s\n", m.size(), m["ay"].c_str()); return 0; }
}
namespace n4 {
int go() {
  auto cmp = [](const std::string &a, const std::string &b) { return a < b; }; std::map<std::string, int> in{{"a", 0}, {"b", 1}};
  std::map<std::string, std::string, decltype(cmp)> m(cmp); for (auto &[n, c] : in) m[n] = n; return m.size();
}
}
namespace n5 {
int go() {
  auto cmp = [](const std::string &a, const std::string &b) { return a < b; }; std::map<std::string, int> in{{"a", 0}, {"b", 1}};
  std::map<std::string, std::string, decltype(cmp)> m(cmp); for (auto &[n, c] : in) m.insert({n + "y", n}); return m.size();
}
}
namespace n6 {
int go() {
  auto cmp = [](const std::string &a, const std::string &b) { return a < b; }; std::map<std::string, int> in{{"a", 0}, {"b", 1}};
  std::map<std::string, std::string, decltype(cmp)> m(cmp); for (auto &[n, c] : in) m.emplace(n, n); return m.size();
}
}
namespace n7 {
struct R { int k; std::string s; };
int go() { int z = 1; auto cmp = [&z](int a, int b) { return a * z < b; }; std::map<int, R, decltype(cmp)> m(cmp); std::map<int, int, decltype(cmp)> c(cmp); { R r{ 3, "a" }; int i = 4; const R &rr = r; const int &ri = i; m[1] = rr; c[ri] = ri; m[2].s = rr.s; } return m[1].k + c[4] + m.size(); }
}
int main() {
  printf(" = %d\n", n1::go());
  printf(" = %d\n", n2::go());
  printf(" = %d\n", n3::go());
  printf(" = %d\n", n4::go());
  printf(" = %d\n", n5::go());
  printf(" = %d\n", n6::go());
  printf(" = %d\n", n7::go());
}
