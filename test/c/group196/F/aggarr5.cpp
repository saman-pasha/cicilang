#include <cstdio>
#include <string>
struct T { int i; T(int x) : i(x) { printf("+%d ", i); } T(const T &o) : i(o.i + 100) { printf("c%d ", i); } ~T() { printf("-%d ", i); } };
struct A { T t; std::string s; int k = 4; };
struct N { A a; T u = 9; };
A mk() { return {7, "seven"}; }
A g[3] = {{1, "one"}, mk(), {3, std::string("three") + "x", 8}};
N n[2] = {{{4, "four"}}, {{5, "five", 6}, 10}};
const A cg[] = {{11, "e"}, {.t = 12, .k = 13}};
A two[2][2] = {{{21, "a"}, {22, "b"}}, {{23, "c"}, {24, "d"}}};
int main() { printf("| %d %s %d %d %s %d | %d %d %s %d | %d %d %zu %d | %s %d\n", g[0].t.i, g[0].s.c_str(), g[0].k, g[2].t.i, g[2].s.c_str(), g[2].k, n[0].u.i, n[1].u.i, n[1].a.s.c_str(), n[1].a.k, cg[0].k, cg[1].k, sizeof cg, cg[1].t.i, two[1][1].s.c_str(), two[1][0].k); }
