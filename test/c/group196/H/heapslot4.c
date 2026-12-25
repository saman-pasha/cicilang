/* an array whose elements were freed, freed under another name */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int n; };
int main(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; v[1].a = strdup("r"); puts(v[1].a); for (int i = 0; i < 2; i++) free(v[i].a); own struct S *w = v; free(w); return 0; }
