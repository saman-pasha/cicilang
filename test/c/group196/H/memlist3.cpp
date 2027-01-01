// a member map, set and vector of strings by a mem-initializer's list, and an empty one
#include <cstdio>
#include <map>
#include <set>
#include <string>
#include <vector>
struct M { std::map<int, int> m; std::set<int> s; std::string t; std::vector<int> e; std::vector<std::string> z; M() : m{{1, 2}, {3, 4}}, s{5, 5}, t{"abc"}, e{}, z{"x", "yz"} {} };
struct V : std::vector<int> { V() : std::vector<int>{7, 8} {} };
int main() { M m; V v; std::printf("%zu %zu %s %zu %zu %zu\n", m.m.size(), m.s.size(), m.t.c_str(), m.e.size(), m.z.size(), v.size()); return 0; }
