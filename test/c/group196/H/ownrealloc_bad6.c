/* ... the roads in the other order */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int n; };
int main(void) { own char *p = malloc(4); if (!p) return 1; own char *q = realloc(p, 8); if (q) { q[0] = 0; } else { free(p); q = malloc(8); } if (!q) { free(p); return 1; } free(q); return 0; }
