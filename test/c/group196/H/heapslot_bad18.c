/* a borrow by a pointer to an element of a static array, the element freed by its index */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int n; }; struct T { own struct S *v; int n; int cap; }; struct Q { own struct S *in; int z; };
static struct S g[4]; int main(void) { g[1].a = strdup("x"); struct S *p = &g[1]; char *b = p->a; free(g[1].a); puts(b); return 0; }
