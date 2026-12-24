/* the same through a member that is a pointer to a pointer */
#include <stdio.h>
#include <stdlib.h>
struct buf { own int *data; int n; };
struct ctx { struct buf **pp; };
static void growb(struct buf *b, int *from) {
    own int *d = (int *)malloc(4096);
    if (!d) exit(1);
    d[0] = 1; free(b->data); b->data = move(d);
    b->data[1] = *from;
}
static void two(struct ctx *c) { growb(*c->pp, &(*c->pp)->data[0]); }
int main(void) { struct buf b; b.data = (int *)malloc(16); if (!b.data) return 1; b.data[0] = 42; b.n = 4; struct buf *p = &b; struct ctx c = { &p }; two(&c); printf("%d\n", b.data[0]); free(b.data); return 0; }
