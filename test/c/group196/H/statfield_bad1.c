// ... read after a call that may move the elements
#include <stdio.h>
#include <vector.pl>
struct bag { vector<int> v; int n; };
static void add(struct bag *b, int x) { push(b->v, x); b->n++; }
int main(void) { static struct bag g; add(&g, 1); int *p = &g.v[0]; add(&g, 2); printf("%d\n", *p); return 0; }
