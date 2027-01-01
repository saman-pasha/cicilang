/* a store through a pointer member, s.p->q = &x: the record says refused since 0.290 */
#include <stdio.h>
struct In { int *q; };
struct S { struct In *p; };
static struct In gi;
static void put(void) { struct S s = { &gi }; int x = 42; s.p->q = &x; }
int main(void) { put(); printf("%d\n", gi.q != 0); return 0; }
