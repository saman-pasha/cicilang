/* the old block freed twice on one road */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int n; }; struct T { own struct S *v; int n; int cap; }; struct Q { own struct S *in; int z; };
int main(void) { own int *p = malloc(8); own int *q; if (!p) return 1; if (p[0]) { free(p); q = malloc(4); } else q = realloc(p, 32); if (!q) { free(p); return 1; } free(q); return 0; }
