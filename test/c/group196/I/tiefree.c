/* refused: the field that the function's body returns freed before the result is read (1.6.214; it was built, a read of freed memory) */
#include <stdlib.h>
typedef struct { own int *a; own int *b; } two;
int *getb(two *t) tie t { return t->b; }
int main(void) { two t = {malloc(4), malloc(4)}; t.a[0] = 1; t.b[0] = 2; int *p = getb(&t); free(t.b); int k = *p; free(t.a); return k; }
