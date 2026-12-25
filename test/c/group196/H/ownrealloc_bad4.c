/* an owner given another block after realloc took its first, freed twice */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int n; };
int main(void) { own char *p = malloc(4); if (!p) return 1; own char *q = realloc(p, 8); p = malloc(2); free(p); if (!q) { free(p); return 1; } free(q); return 0; }
