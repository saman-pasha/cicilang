// ... an element handed beside the object that owns it
#include <stdio.h>
#include <vector.pl>
struct bag { vector<int> v; int n; };
static struct bag g;
static void twice(struct bag *b, const int *x) { push(b->v, *x); push(b->v, *x); }
int main(void) { push(g.v, 1); twice(&g, &g.v[0]); printf("%d\n", g.v[2]); return 0; }
