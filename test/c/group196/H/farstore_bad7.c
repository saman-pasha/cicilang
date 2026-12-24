/* the same through a plain pointer of new memory */
#include <stdio.h>
#include <stdlib.h>
struct B { int *q; int n; };
static int clobber(void) { volatile int a[16]; for (int i = 0; i < 16; i++) a[i] = 7; return a[3]; }
int main(void) {
    struct B *b = calloc(1, sizeof *b);
    if (!b) return 1;
    { int x = 42; b->q = &x; }
    { int y = clobber(); printf("%d %d\n", *b->q == 42, y); }
    free(b);
    return 0;
}
