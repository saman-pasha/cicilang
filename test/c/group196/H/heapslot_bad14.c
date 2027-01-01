/* a field through a pointer that a holder keeps, freed under its borrow */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int n; }; struct T { own struct S *v; int n; int cap; }; struct Q { own struct S *in; int z; }; struct C { struct S *x, *y; struct S *tab; };
static void f(struct C *c) { char *b = c->x->a; free(c->x->a); c->x->a = NULL; puts(b); } int main(void) { struct S s = { strdup("m"), 1 }; struct C c = { &s, 0, 0 }; f(&c); return 0; }
