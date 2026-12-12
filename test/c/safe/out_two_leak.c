/* an allocator of two pointers that leaves the first block where the second fails: the caller's road of failure holds it (1.6.128) */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static int twice(const char *s, char **a, char **b) { *a = strdup(s); if (!*a) { *b = NULL; return -1; } *b = strdup(s); if (!*b) return -1; return 0; }
int main(void) { char *a, *b; if (twice("x", &a, &b)) return 1; printf("%s %s\n", a, b); free(a); free(b); return 0; }
