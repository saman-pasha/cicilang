/* a free of a field of malloc's bytes */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int n; }; struct T { own struct S *v; int n; int cap; }; struct Q { own struct S *in; int z; };
int main(void) { own struct S *v = malloc(3 * sizeof *v); if (!v) return 1; free(v[1].a); free(v); return 0; }
