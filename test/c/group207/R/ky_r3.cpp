#include <cstdio>
#include <vector>
#include <ranges>
struct F { int operator()(std::vector<int> &v) const { return v.size() * 2; } }; F filter; F reverse; int split = 4; template <class T> struct elements { T t; int f() { return 1; } }; template <class T> T values = T(3); auto keys = [](auto v) { return v.size(); };
int main() { std::vector<int> v{ 5, 6, 7 }; elements<int> e{ 2 }; printf("%d %d %d %d %d %d\n", filter(v), reverse(v), split, e.f() + e.t, values<int>, (int)keys(v)); return 0; }
