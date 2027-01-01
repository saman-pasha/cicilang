/* a literal of a parameter's member and a local's address stored through a local pointer that a parameter gives */
#include <stdio.h>
struct R { const char *p; struct R *q; };
static void f(struct R *a, struct R *b) { struct R u = { "u", 0 }; struct R *w = a->q; *w = (struct R){ b->p, &u }; }
int main(void) { struct R x = { "x", 0 }, y = { "y", &x }; f(&y, &x); printf("%s\n", x.q->p); return 0; }
