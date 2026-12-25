/* a borrow of an element's field after a call that frees it */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int n; }; struct T { own struct S *v; int n; int cap; }; struct Q { own struct S *in; int z; };
static void rel(struct S *s) { free(s->a); s->a = NULL; } int main(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; v[1].a = strdup("x"); char *b = v[1].a; rel(&v[1]); puts(b); free(v); return 0; }
