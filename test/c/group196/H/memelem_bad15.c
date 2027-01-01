/* a walk of an array of pointers */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; int n; };
struct vec { const char *v[4]; int n; };
int main(void) { const char **v = calloc(3, sizeof *v); if (!v) return 1; { char w[4] = "abc"; v[1] = w; } v[0] = "a"; for (const char **q = v; *q; q++) puts(*q); free(v); return 0; }
