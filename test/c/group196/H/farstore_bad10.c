/* a local's address stored into a static object that a pointer of a local record reaches, in the callee */
#include <stdio.h>
struct R { const char *p; struct R *q; };
static struct R sr = { "s", &sr };
static void f(struct R *a, struct R *b) { a->q->q = b; }
static void g(void) { struct R z = sr; f(&z, &z); }
int main(void) { g(); printf("%s\n", sr.q->p); return 0; }
