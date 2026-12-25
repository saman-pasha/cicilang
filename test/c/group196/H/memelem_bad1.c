/* an element read after the block of what it holds */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; int n; };
struct vec { const char *v[4]; int n; };
int main(void) { const char **v = calloc(3, sizeof *v); if (!v) return 1; { char w[4] = "abc"; v[0] = w; puts(v[0]); } puts(v[0]); free(v); return 0; }
