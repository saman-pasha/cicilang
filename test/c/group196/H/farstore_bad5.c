/* a pointer that the function computes and then writes again is not followed: a dead local's address leaves */
#include <stdio.h>
struct H { int *p, *q; };
static void put(struct H *h, int c) { int x = 42; int **slot = &h->p; if (c) slot = &h->q; *slot = &x; }
static int clobber(void) { volatile int a[16]; for (int i = 0; i < 16; i++) a[i] = 7; return a[3]; }
int main(int argc, char **argv) { struct H h = {0, 0}; put(&h, argc > 5); int c = clobber(); printf("%d %d\n", *h.p == 42, c); (void)argv; return 0; }
