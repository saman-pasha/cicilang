/* a result that is no constant says nothing of the pointer: the road of failure holds the memory (1.6.128) */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static int make(char **out, int n) { *out = malloc(4); if (!*out) return n; strcpy(*out, "abc"); return n + 1; }
int main(void) { char *p; if (make(&p, 1) < 0) return 1; puts(p); free(p); return 0; }
