/* a field of a grown block that holds memory where the block is freed */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int n; }; struct T { own struct S *v; int n; int cap; }; struct Q { own struct S *in; int z; };
int main(void) { own struct S *h = calloc(1, sizeof *h); if (!h) return 1; h->a = strdup("h"); own struct S *g = realloc(h, 2 * sizeof *g); if (!g) { free(h->a); free(h); return 1; } free(g); return 0; }
