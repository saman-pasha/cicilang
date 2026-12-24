/* a struct stored whole into an element, then freed */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int n; }; struct T { own struct S *v; int n; int cap; }; struct Q { own struct S *in; int z; };
int main(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; struct S t = { strdup("t"), 1 }; v[1] = t; free(v[1].a); free(t.a); free(v); return 0; }
