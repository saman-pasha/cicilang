/* ... into a local's array, stored where it outlives it */
#include <stdio.h>
struct ps { const char *p; };
static void f(struct ps *l) { char w[4] = "abc"; const char *q = w; l->p = ++q; }
int main(void) { struct ps l = {0}; f(&l); puts(l.p); return 0; }
