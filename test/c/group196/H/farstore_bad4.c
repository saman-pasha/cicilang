/* a local pointer whose type is not the borrowed local's: a store through it is not followed */
#include <stdio.h>
struct In { int *q; };
struct S { struct In in; int n; };
static struct S make(void) {
    struct S s = { {0}, 1 };
    struct In *i = (struct In *)&s;
    int x = 42;
    i->q = &x;
    return s;
}
static int clobber(void) { volatile int a[16]; for (int i = 0; i < 16; i++) a[i] = 7; return a[3]; }
int main(void) { struct S s = make(); int c = clobber(); printf("%d %d\n", *s.in.q == 42, c); return 0; }
