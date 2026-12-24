/* a record's member that is a plain pointer to the object */
#include <stdio.h>
#include <stdlib.h>
struct buf { own int *data; int n; };
struct ctx { struct buf *b; };
static void growb(struct buf *b) { own int *d = (int *)malloc(4096); if (!d) exit(1); d[0] = 1; free(b->data); b->data = move(d); }
static int two(struct ctx *c) { int *q = &c->b->data[0]; growb(c->b); return *q; }
int main(void) { struct buf b; b.data = (int *)malloc(16); if (!b.data) return 1; b.data[0] = 42; b.n = 4; struct ctx c = { &b }; printf("%d\n", two(&c)); free(b.data); return 0; }
