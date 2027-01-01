/* a field freed through a pointer to const */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int n; }; struct T { own struct S *v; int n; int cap; }; struct Q { own struct S *in; int z; };
static void bad(const struct S *v) { free(v[1].a); } int main(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; v[1].a = strdup("abc"); bad(v); free(v); return 0; }
