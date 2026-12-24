/* A RESULT TIED TO ONE FIELD OF ITS PARAMETER (1.6.214): the tie names it, or the function's body says it, and the end of the
   other field ends no borrow */
#include <stdio.h>
#include <stdlib.h>
typedef struct { own int *a; own int *b; } two;
static int *geta(const two *t) tie t->a { return t->a; }
static int *getb(const two *t) tie t { return t->b + 1; }
static int *pick(const two *t, int k) tie t { int *p = t->a; if (k) p = &t->a[1]; return p; }
int main(void) {
    two t = {malloc(8), malloc(8)}; if (!t.a || !t.b) abort(); t.a[0] = 1; t.a[1] = 3; t.b[0] = 2; t.b[1] = 4;
    int *q = getb(&t), *p = geta(&t), *r = pick(&t, 1); printf("%d %d %d\n", *p, *q, *r); free(t.b); printf("%d %d\n", *p, *r); free(t.a); return 0;
}
