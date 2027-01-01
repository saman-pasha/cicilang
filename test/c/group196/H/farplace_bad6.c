/* a borrow of one of two owners by a branch, the call replacing the second road's */
#include <stdio.h>
#include <stdlib.h>
struct buf { own int *data; int n; };
struct ctx { struct buf *a, *b; };
static void growb(struct buf *b) { own int *d = (int *)malloc(4096); if (!d) exit(1); d[0] = 9; free(b->data); b->data = move(d); }
static int f(struct ctx *c, int k) { int *q; if (k) q = c->a->data; else q = c->b->data; growb(c->b); return *q; }
int main(void) { struct buf a = { (int *)calloc(4, sizeof(int)), 1 }, b = { (int *)calloc(4, sizeof(int)), 1 }; if (!a.data || !b.data) exit(1); struct ctx c = { &a, &b }; printf("%d\n", f(&c, 0)); free(a.data); free(b.data); return 0; }
