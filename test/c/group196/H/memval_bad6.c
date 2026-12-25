/* two elements swapped, the dead one read at its new place */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
int main(void) { const char **v = calloc(2, sizeof *v); if (!v) return 1; { char w[4] = "abc"; v[0] = w; v[1] = "a"; const char *t = v[0]; v[0] = v[1]; v[1] = t; } printf("%s %s\n", v[0], v[1]); free(v); return 0; }
