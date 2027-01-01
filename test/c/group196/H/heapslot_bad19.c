/* a slot given to a releaser that leaves the freed pointer in it */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int n; };
static void xfree(char **p) { free(*p); } int main(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; v[1].a = strdup("x"); xfree(&v[1].a); free(v[1].a); free(v); return 0; }
