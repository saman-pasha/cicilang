/* an array in the block */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; int n; };
struct vec { const char *v[4]; int n; };
int main(void) { own struct vec *t = calloc(1, sizeof *t); if (!t) return 1; { char w[4] = "abc"; t->v[t->n++] = w; } puts(t->v[0]); free(t); return 0; }
