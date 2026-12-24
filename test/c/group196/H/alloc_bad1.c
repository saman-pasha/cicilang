/* a block that the road of failure freed, freed again with no test of the result */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
static int make(char **out, int c) { *out = malloc(4); if (!*out) return -1; if (c > 5) { free(*out); return -1; } (*out)[0] = 65; return 0; }
int main(void) { char *p; int r = make(&p, 9); free(p); return r != -1; }
