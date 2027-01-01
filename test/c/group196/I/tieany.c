/* refused: another unit's function, whose tie names no field: the end of each may be its result's (1.6.214) */
#include <stdlib.h>
typedef struct { own int *a; own int *b; } two;
int *getb(two *t) tie t;
int main(void) { two t = {malloc(4), malloc(4)}; t.a[0] = 1; t.b[0] = 2; int *p = getb(&t); free(t.a); int k = *p; free(t.b); return k; }
