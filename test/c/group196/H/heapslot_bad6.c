/* ... after its free, over a plain pointer */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int n; }; struct T { own struct S *v; int n; int cap; }; struct Q { own struct S *in; int z; };
int main(void) { struct S *v = calloc(2, sizeof *v); if (!v) return 1; v[1].a = strdup("x"); char *b = v[1].a; free(v[1].a); puts(b); free(v); return 0; }
