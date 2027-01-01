/* ... through a pointer that a function stored into the record */
#include <stdlib.h>
#include <string.h>
#include <stdio.h>
struct S { own char *a; int n; }; struct P { struct S *in; }; struct A { struct S *in[2]; };
static void f(struct P *p, struct S *s) { p->in = s; free(s->a); free(p->in->a); s->a = NULL; } int main(void) { struct S s = { NULL, 1 }; struct P p; f(&p, &s); return 0; }
