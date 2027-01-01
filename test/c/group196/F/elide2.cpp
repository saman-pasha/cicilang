#include <cstdio>
enum Dir { l, r }; struct V { Dir d[2]; int n; }; struct W { V v; Dir e; };
struct C { char s[4]; int n; }; struct N { C c[2]; char t[3]; };
struct Cv { operator int() const { return 7; } };
V mk() { return {l, r, 5}; }
V g = {r, l, 2}; W gw = {l, r, 3, r}; C gc[2] = {"ab", 1, "cd", 2};
int main() { V a[2] = {l, r, 3, r, l, 4}; W w = {{l, r, 3}, l}; W w2 = {mk(), r}; N n = {"ab", 1, "cd", 2, "xy"}; Cv cv; int m[2][2] = {cv, 2, cv, 4}; V v2 = {l, r, cv}; int p[2][3] = {{1, 2}, 3, 4}; const V k = {r, r, 9}; W wa[2] = {a[1], r, {{l, l, 6}, l}};
 printf("%d %d %d %d %d %d %d %d\n", a[1].d[0], a[1].n, w.v.n, w2.v.n, w2.e, g.d[0], g.n, gw.e); printf("%s %d %s %s %d %d %d %d %d %d %d %s\n", n.c[1].s, n.c[1].n, n.t, gc[1].s, m[0][0], m[1][0], v2.n, p[1][1], k.n, wa[0].v.n, wa[1].v.n, n.c[0].s); }
