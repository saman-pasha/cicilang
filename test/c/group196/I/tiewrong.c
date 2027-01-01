/* refused: a result tied to one field that answers another (1.6.214) */
#include <stdlib.h>
typedef struct { own int *a; own int *b; } two;
int *getb(two *t) tie t->a { return t->b; }
int main(void) { two t = {malloc(4), malloc(4)}; t.a[0] = 1; t.b[0] = 2; int *p = getb(&t); free(t.b); int k = *p; free(t.a); return k; }
