#include <stdio.h>
node { int v; node *next; node **pp; int (*f)(node *, node); };
int g(node *a, node b) { return a->v + b.v; }
int main(void) { node a = {1, 0, 0, g}, b = {2, &a}; b.pp = &b.next; node *q = &b; printf("%d %d\n", (*b.pp)->v, a.f(q, a)); }
