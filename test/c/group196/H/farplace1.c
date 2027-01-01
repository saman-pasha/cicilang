/* H66: borrows through a pointer to a pointer */
#include <stdio.h>
#include <stdlib.h>
struct buf { own int *data; int n; };
static void growb(struct buf *b, int *from) { own int *d = (int *)malloc(4096); if (!d) exit(1); d[0] = 1; int v = *from; free(b->data); b->data = move(d); b->data[1] = v; }
static void a1(struct buf **pp) { int k = 3; growb(*pp, &k); int *q = &(*pp)->data[0]; printf("%d\n", *q); growb(*pp, &(*pp)->n); (*pp)->n++; }
static int a2(struct buf **pp) { int *q = &(*pp)->data[0]; int r = *q; growb(*pp, &r); return r; }
struct ctx { struct buf **pp; int k; };
static int a3(struct ctx *c) { int *q = &(*c->pp)->data[0]; int r = *q; growb(*c->pp, &c->k); return r + (*c->pp)->data[1]; }
int main(void) { struct buf b; b.data = (int *)malloc(16); if (!b.data) return 1; b.data[0] = 42; b.n = 4; struct buf *p = &b; printf("%d\n", a2(&p)); a1(&p); struct ctx c = { &p, 5 }; printf("%d\n", a3(&c)); free(b.data); return 0; }
