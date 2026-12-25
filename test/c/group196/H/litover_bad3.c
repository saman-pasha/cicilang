/* a literal that names one field and leaves a live one out */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct mat { own double *a; own char *name; int n; };
int main(void) { struct mat m = {0}; m.name = strdup("b"); m.a = calloc(1, 8); m = (struct mat){.name = move(m.name), .n = 2}; puts(m.name); free(m.a); free(m.name); return 0; }
