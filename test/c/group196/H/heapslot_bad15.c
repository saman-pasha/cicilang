/* ... of an element behind such a pointer, by a call */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int n; }; struct T { own struct S *v; int n; int cap; }; struct Q { own struct S *in; int z; }; struct C { struct S *x, *y; struct S *tab; };
static void rel(struct S *s) { free(s->a); s->a = NULL; } static void f(struct C *c) { char *b = c->tab[1].a; rel(&c->tab[1]); puts(b); } int main(void) { struct S s[2] = { { 0 }, { strdup("m"), 1 } }; struct C c = { 0, 0, s }; f(&c); return 0; }
