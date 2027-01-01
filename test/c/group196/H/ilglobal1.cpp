// an object of static storage made of a braced list by its class's initializer-list constructor ([over.match.list]/1.1; 1.6.214)
#include <cstdio>
#include <initializer_list>
#include <string>
#include <vector>
struct C { int n; constexpr C(int a) : n(100 + a) {} constexpr C(std::initializer_list<int> l) : n((int)l.size()) {} constexpr C(int a, int b) : n(a * b) {} };
constexpr C c1 = {5}; const C c2{5, 6}; constexpr C c3(5), c4(5, 6); static_assert(c3.n == 105 && c4.n == 30);
struct M { C a; int k; }; M m1 = {{7}, 2}; static C arr[2] = {{1}, {2, 3}}; std::vector<int> v = {5}; std::string s = {'a'};
struct D { std::string s; D(const char *p) : s(p) {} D(std::initializer_list<const char *> l) : s("list") { for (auto x : l) s += x; } }; D d1 = {"x"}, d2{"x", "y"}, d3("z");
int main() { std::printf("%d %d %d %d %d %d %d %zu %zu %s %s %s\n", c1.n, c2.n, c3.n, c4.n, m1.a.n, arr[0].n, arr[1].n, v.size(), s.size(), d1.s.c_str(), d2.s.c_str(), d3.s.c_str()); return 0; }
