/* the field of one of two structs freed by its name, then through a pointer that may name it */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int n; };
static struct S g[2]; static struct S *at(int i) { return &g[i]; } int main(void) { struct S s = { strdup("x"), 1 }; struct S *p = s.n ? &s : at(0); free(s.a); free(p->a); p->a = NULL; s.a = NULL; return 0; }
