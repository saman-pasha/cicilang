/* a borrow through a pointer to a pointer that is a parameter's: grown in the callee, its old block read; taken */
#include <stdio.h>
#include <stdlib.h>
struct buf { own int *data; int n; };
static void growb(struct buf *b, int *from) {
    own int *d = (int *)malloc(4096);
    if (!d) exit(1);
    d[0] = 1; free(b->data); b->data = move(d);
    b->data[1] = *from;
}
static void two(struct buf **pp) { growb(*pp, &(*pp)->data[0]); }
int main(void) { struct buf b; b.data = (int *)malloc(16); if (!b.data) return 1; b.data[0] = 42; b.n = 4; struct buf *p = &b; two(&p); printf("%d\n", b.data[0]); free(b.data); return 0; }
