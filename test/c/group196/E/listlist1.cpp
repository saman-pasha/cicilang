#include <initializer_list>
#include <string>
#include <vector>
#include <map>
extern "C" int printf(const char *, ...);
struct T { int n; T(int n) : n(n) {} T(const T &o) : n(o.n) { printf("c%d ", n); } ~T() { printf("~%d ", n); } };
struct M { int s = 0; M(std::initializer_list<std::initializer_list<T>> l) { for (const auto &r : l) { s = s * 10 + (int)r.size(); for (const auto &x : r) s += x.n; } } };
struct S { std::string s; S(std::initializer_list<std::initializer_list<std::string>> l) { for (auto &r : l) { for (auto &x : r) s += x + ","; s += ";"; } } };
int f(std::initializer_list<std::initializer_list<int>> l) { int k = 0; for (auto r : l) k = k * 10 + (r.size() ? *r.begin() : 9); return k; }
struct D3 { int s = 0; D3(std::initializer_list<std::initializer_list<std::initializer_list<int>>> l) { for (auto &a : l) for (auto &b : a) for (auto &c : b) s = s * 10 + c; } };
int main() {
  { M m{{1, 2}, {3}}; printf("%d\n", m.s); } printf("\n"); S s{{"a", "b"}, {}, {std::string("c")}}; printf("%s\n", s.s.c_str());
  printf("%d %d\n", f({{1, 2}, {}, {3}}), D3{{{1, 2}, {3}}, {{4}}}.s); std::vector<std::vector<int>> v{{1, 2}, {3}}; std::vector<std::pair<int, std::vector<int>>> w{{1, {2, 3}}, {4, {}}}; std::map<std::string, std::vector<int>> mp{{"x", {1, 2}}, {"y", {}}};
  printf("%zu %zu %zu %zu\n", v[0].size(), w[0].second.size(), w[1].second.size(), mp["x"].size());
}
