#include <stdio.h>
struct S { int a; int : 0; int b; struct { int : 3; int c; }; int d[2]; }; union U { int : 4; int u; }; struct O { struct S s; int e; };
struct S f(int k) { return (struct S){k, k + 1, {k + 2}, {k + 3, k + 4}}; }
int main(void) { int k = 1; struct S s = f(k); union U u = {k}; struct O o = {{k, 2, {3}, {4, 5}}, 6}; struct S *p = &(struct S){.b = k, 9}; printf("%d %d %d %d %d\n", s.a, s.b, s.c, s.d[0], s.d[1]); printf("%d %d %d %d %d %d\n", u.u, o.s.b, o.s.c, o.s.d[1], o.e, p->c); return 0; }
