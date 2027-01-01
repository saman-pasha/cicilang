#include <initializer_list>
#include <cstdio>
#include <string>
struct P { int a; P(int x) : a(x) { std::printf("+%d ", a); } ~P() { std::printf("~%d ", a); } };
static std::initializer_list<P> gp = {1, P(2)};
constexpr std::initializer_list<int> cl = {4, 5, 6};
constexpr std::initializer_list<std::initializer_list<int>> cll = {{4, 5}, {6}};
static_assert(cl.size() == 3);
static_assert(cll.begin()[1].size() == 1);
static const std::initializer_list<std::string> gs = {"one", "two"};
struct K { static const std::initializer_list<int> t; static constexpr std::initializer_list<int> u = {8, 9}; };
const std::initializer_list<int> K::t = {7, 7};
int f() { static std::initializer_list<int> st = {4, 5}; static const std::initializer_list<std::initializer_list<double>> su = {{1.5}, {2.5, 3.5}}; return st.begin()[1] + (int) su.begin()[1].begin()[1]; }
int main() { std::printf("main\n"); for (auto &p : gp) std::printf("%d ", p.a); for (int i : cl) std::printf("%d ", i); for (auto &r : cll) for (int i : r) std::printf("%d ", i); for (auto &s : gs) std::printf("%s ", s.c_str());
  std::printf("%d %d %zu %d %d\n", f(), f(), K::t.size(), K::u.begin()[1], K::t.begin()[0]); }
