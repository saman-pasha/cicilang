/* ... with nothing freed */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int n; }; struct T { own struct S *v; int n; };
static int dup(struct S *s, const char *x) { s->a = strdup(x); return s->a ? 0 : -1; } int main(void) { struct S a; if (dup(&a, "x") == 0) { puts("in"); } else { puts("out"); } return 0; }
