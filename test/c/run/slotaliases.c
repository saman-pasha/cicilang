/* WHAT 1.6.155'S RULES KEEP IN C: a local pointer that names one slot for good, stored through over storage that outlives
   it, and an index into a pointer to one object handed beside it to a call that does not replace it */
#include <stdio.h>
#include <stdlib.h>
struct H { int *p; int a[2]; };
typedef struct buf { own int *data; int len; } buf;
static int g = 9;
static void kept(struct H *h) { int **slot = &h->p; *slot = &g; int *e = &h->a[1]; *e = 4; }
static int peek(const buf *b, const int *p) { return b->len + *p; }
static volatile int zero = 0;
int main(void) {
    struct H h = {0, {0, 0}}; kept(&h); int y = 5; { int **s2 = &h.p; *s2 = &y; }
    struct H o = {0, {0, 0}}; int **r = &h.p; r = &o.p; { int z = 1; *r = &z; }   /* r names o.p when z is given: no slot for good */
    printf("%d %d %d\n", *h.p, h.a[1], g);
    buf b = { 0, 1 }; b.data = malloc(8); if (!b.data) return 1; b.data[0] = 7;
    buf *bp = &b; int i = zero; int arr[3] = { 1, 2, 3 }; int *ap = arr;
    printf("%d\n", peek(&bp[i], &bp[i].data[0]) + ap[i + 2]);
    free(b.data);
    return 0;
}
