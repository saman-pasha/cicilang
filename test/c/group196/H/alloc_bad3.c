/* a block freed on a road that answers as success does */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
static int make(char **out, int c) { *out = malloc(4); if (!*out) return -1; if (c > 5) { free(*out); return 0; } (*out)[0] = 65; return 0; }
int main(void) { char *p; if (make(&p, 9) != 0) return 1; free(p); return 0; }
