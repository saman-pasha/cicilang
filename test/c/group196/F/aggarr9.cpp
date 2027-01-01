#include <cstdio>
#include <string>
struct T { int i; T(int x) : i(x) { printf("+%d ", i); } T(const T &o) : i(o.i + 100) { printf("c%d ", i); } ~T() { printf("-%d ", i); } };
struct A { T t; std::string s; int k = 4; };
A g1{.t = 12, .k = 13};
int main() { A g{.t = 12, .k = 13}; const A h[] = {{11, "e"}, {.t = 12, .k = 13}}; printf("%d %d", g.k, h[1].k); }
