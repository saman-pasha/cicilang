/* an owner that a compound literal took into an element, freed */
#include <stdlib.h>
#include <string.h>
#include <stdio.h>
struct S { own char *a; int n; };
int main(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; own char *s = strdup("s"); v[0] = (struct S){ s, 1 }; free(s); free(v[0].a); free(v); return 0; }
