/* the same through a call that answers its argument, in the caller's own local read after its block */
#include <stdio.h>
struct S { int *p; int n; };
static struct S *id_(struct S *s) { return s; }
static int clobber(void) { volatile int a[16]; for (int i = 0; i < 16; i++) a[i] = 7; return a[3]; }
static struct S make(void) { struct S s = {0, 1}; int x = 42; id_(&s)->p = &x; return s; }
int main(void) { struct S s = make(); int c = clobber(); printf("%d %d\n", *s.p == 42, c); return 0; }
