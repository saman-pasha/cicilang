/* ... that a loop gave */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int n; }; struct T { own struct S *v; int n; int cap; }; struct Q { own struct S *in; int z; };
int main(void) { own struct S *v = calloc(3, sizeof *v); if (!v) return 1; for (int i = 0; i < 3; i++) v[i].a = strdup("z"); free(v); return 0; }
