#include <cstdio>
enum Dir { l, r }; struct V { Dir d[2]; int n; }; struct W { V v; Dir e; };
struct Cv { operator int() const { return 7; } };
int f1() { Cv cv; int m[2][2] = {cv, 2, cv, 4}; return m[1][0]; }
int f2() { Cv cv; V v2 = {l, r, cv}; return v2.n; }
int f3() { V a = {l, r, 5}; W wa[2] = {a, r, {{l, l, 6}, l}}; return wa[0].v.n + wa[0].e; }
int f4() { Cv cv; int m[2][2] = {{cv, 2}, {cv, 4}}; return m[1][0]; }
int main() { printf("%d %d %d %d\n", f1(), f2(), f3(), f4()); }
