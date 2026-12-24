/* the old block read after the call through a pointer to a pointer */
#include <stdio.h>
#include <stdlib.h>
struct buf { own int *data; int n; };
static void growb(struct buf *b) { own int *d = (int *)malloc(4096); if (!d) exit(1); d[0] = 1; free(b->data); b->data = move(d); }
static int two(struct buf **pp) { int *q = &(*pp)->data[0]; growb(*pp); return *q; }
int main(void) { struct buf b; b.data = (int *)malloc(16); if (!b.data) return 1; b.data[0] = 42; b.n = 4; struct buf *p = &b; printf("%d\n", two(&p)); free(b.data); return 0; }
