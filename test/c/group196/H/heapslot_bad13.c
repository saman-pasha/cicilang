/* the elements copied by memcpy, then freed in both blocks */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int n; }; struct T { own struct S *v; int n; int cap; }; struct Q { own struct S *in; int z; };
int main(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; v[0].a = strdup("x"); own struct S *w = calloc(2, sizeof *w); if (!w) { free(v[0].a); free(v); return 1; } memcpy(w, v, 2 * sizeof *v); free(v[0].a); free(w[0].a); free(v); free(w); return 0; }
