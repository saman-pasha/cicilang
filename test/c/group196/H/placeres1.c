// a place in an array member of what a parameter points to, given back: a borrow of the argument (1.6.214)
#include <stdio.h>
#include <stdlib.h>
struct arena { char buf[64]; int used; };
static char *put2(struct arena *a, int n) { return a->buf + n; }
static struct arena g;
static char *leave(void) { return put2(&g, 1); }
int main(void) { struct arena *a = malloc(sizeof *a); if (!a) return 1; a->used = 0; char *q = put2(a, 3); q[0] = 2; printf("%d\n", q[0]); free(a); struct arena b = {0}; char *r = put2(&b, 2); r[0] = 5; printf("%d %d\n", b.buf[2], leave()[0]); return 0; }
