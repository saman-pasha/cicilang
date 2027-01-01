// a pointer returned as a truth value is no borrow (1.6.214)
#include <stdio.h>
static int g[3];
_Bool f(void) { int k = 1; int *p = &k; return p; }
_Bool h(int *q) { return q; }
_Bool a(void) { return &g[1]; }
int main(void) { int n = 2; printf("%d %d %d %d\n", f(), h(&n), h(0), a()); return 0; }
