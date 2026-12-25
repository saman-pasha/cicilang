#include <stdio.h>
struct M { int e[3]; int *q; }; struct N { struct M m[2]; };
int *f(struct M *m) { return &m->e[0]; } int *g(struct M *m) { return &m->q[1]; } int *h(struct N *n) { return &n->m[1].e[2]; } struct M gm = {{4, 5, 6}, 0}; struct M *gp = &gm;
int main(void) { int k[2] = {7, 8}; struct M m = {{1, 2, 3}, k}; int *p = f(&m), *q = g(&m); struct N n = {{{{1}, 0}, {{2, 3, 9}, 0}}}; int *r = h(&n); int *s = &gp->e[1]; int *t = &gp->q[0]; printf("%d %d %d %d %d\n", *p, *q, *r, *s, t == 0); return 0; }
