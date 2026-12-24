/* new memory that holds a local's address while the local lives */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
// new memory that holds a local's address while the local lives
struct box1 { int *q; int n; };
static int main1(void) {
    int x = 5; struct box1 *b = malloc(sizeof *b); if (!b) return 1; b->q = &x; b->n = 1; printf("%d\n", *b->q);
    { int y = 6; b->q = &y; printf("%d\n", *b->q); b->q = &x; } printf("%d %d\n", *b->q, b->n); free(b);
    struct box1 *c = malloc(sizeof *c); if (!c) return 1; { int z = 1; c->q = &z; *c->q = 2; } c->n = 4; printf("%d\n", c->n); free(c);
    own struct box1 *d = malloc(sizeof *d); if (!d) return 1; { int z = 1; d->q = &z; *d->q = 2; } d->n = 4; printf("%d\n", d->n); free(d); return 0; }
int main(void) { return main1(); }
