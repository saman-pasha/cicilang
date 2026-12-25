/* ... handed beside its element */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int n; }; struct T { own struct S *v; int n; int cap; }; struct Q { own struct S *in; int z; };
static void set(struct S *s, const char *x) { free(s->a); s->a = strdup(x); } int main(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; v[0].a = strdup("abc"); set(&v[0], v[0].a); puts(v[0].a); free(v[0].a); free(v); return 0; }
