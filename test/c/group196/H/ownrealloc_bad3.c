/* a block that realloc could not grow, lost */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int n; }; struct T { own struct S *v; int n; int cap; }; struct Q { own struct S *in; int z; };
int main(void) { size_t n = 2; own struct S *v = calloc(n, sizeof *v); if (!v) return 1; v[0].a = strdup("p"); own struct S *w = realloc(v, 4 * sizeof *v); if (!w) { return 1; } v = w; for (size_t i = n; i < 4; i++) { v[i].a = NULL; v[i].n = 0; } v[3].a = strdup("last"); for (int i = 0; i < 4; i++) { if (v[i].a) puts(v[i].a); free(v[i].a); } free(v); return 0; }
