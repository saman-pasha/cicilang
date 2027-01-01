/* a borrow of a field, the field freed through such a pointer */
#include <stdlib.h>
#include <string.h>
#include <stdio.h>
struct S { own char *a; int n; }; struct P { struct S *in; }; struct A { struct S *in[2]; };
static void f(struct P *p, struct S *s) { p->in = s; const char *b = s->a; free(p->in->a); p->in->a = NULL; if (b) puts(b); } int main(void) { struct S s = { NULL, 1 }; struct P p; f(&p, &s); return 0; }
