/* a copy of the borrow read after the call */
#include <stdio.h>
#include <stdlib.h>
struct buf { own int *data; int n; };
struct ctx { struct buf *a; };
static void growb(struct buf *b) { own int *d = (int *)malloc(4096); if (!d) exit(1); d[0] = 9; free(b->data); b->data = move(d); }
static int f(struct ctx *c) { int *q = c->a->data; int *r = q + 1; growb(c->a); return *r; }
int main(void) { struct buf a = { (int *)calloc(4, sizeof(int)), 1 }; if (!a.data) return 1; struct ctx c = { &a }; printf("%d\n", f(&c)); free(a.data); return 0; }
