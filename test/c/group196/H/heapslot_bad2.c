/* ... behind a holder's own pointer */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int n; }; struct T { own struct S *v; int n; int cap; }; struct P { own struct S *in; };
int main(void) { struct P p = { calloc(1, sizeof(struct S)) }; if (!p.in) return 1; p.in->a = strdup("x"); puts(p.in->a); free(p.in); return 0; }
