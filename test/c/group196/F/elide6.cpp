#include <stdio.h>
struct C { char s[4]; int n; }; struct N { struct C c[2]; char t[3]; int z; };
struct N g = {"ab", 1, "cd", 2, "xy", 9}; struct N ga[] = {"ab", 1, "cd", 2, "xy", 9, "e"};
struct P { const char *p[2]; int k; };
int main(void) { struct N n = {"ab", 1, "cd", 2, "xy", 9}; static struct N s = {"ab", 1, "cd", 2, "xy", 9}; struct P p = {"a", "b", 3}; char m[2][2][3] = {"ab", "cd", "ef"};
 printf("%s %d %s %d %s %d\n", n.c[1].s, n.c[1].n, n.t, n.z, g.c[1].s, g.z); printf("%s %d %zu %s %s %d %s\n", s.t, s.z, sizeof ga / sizeof *ga, ga[1].c[0].s, p.p[1], p.k, m[1][0]); return 0; }
