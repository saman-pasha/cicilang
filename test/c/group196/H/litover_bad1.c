/* an empty literal over a live field */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct mat { own double *a; own char *name; int n; };
int main(void) { struct mat m = {0}; m.name = strdup("b"); m = (struct mat){0}; free(m.a); free(m.name); return 0; }
