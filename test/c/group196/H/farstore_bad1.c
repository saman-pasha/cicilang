/* a store through a call's result: the object that outlives the function holds a dead local's address */
#include <stdio.h>
struct S { int *p; int n; };
static struct S g;
static struct S *get(void) { return &g; }
static void put(void) { int x = 41; x++; get()->p = &x; }
static int clobber(void) { volatile int a[16]; for (int i = 0; i < 16; i++) a[i] = 7; return a[3]; }
int main(void) { put(); int c = clobber(); printf("%d %d\n", *g.p == 42, c); return 0; }
