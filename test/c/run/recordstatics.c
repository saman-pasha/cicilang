// A RECORD'S VALUE WHOSE POINTERS ARE STATIC STORAGE'S, STORED THROUGH A POINTER INTO NEW MEMORY (1.6.129; found at 1.6.69 in C++'s
// braced new-expression): the compound literal holds a pointer to a global, which outlives the block -- it was `no owner behind'
#include <stdio.h>
#include <stdlib.h>
struct R { int k; int *p; };
struct O { struct R a; int z; };
static int g = 5;
int main(void) {
    struct R *r = malloc(sizeof *r);
    if (!r) return 1;
    *r = (struct R){1, &g};
    struct O *o = malloc(sizeof *o);
    if (!o) { free(r); return 1; }
    *o = (struct O){{2, &g}, 3};
    printf("%d %d %d %d %d\n", r->k, *r->p, o->a.k, *o->a.p, o->z);
    free(o);
    free(r);
    return 0;
}
