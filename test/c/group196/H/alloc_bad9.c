/* two allocations, the first freed twice */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
static int two(char **a, char **b) { *a = malloc(4); if (!*a) return -1; *b = malloc(4); if (!*b) { free(*a); return -1; } return 0; }
int main(void) { char *p, *q; if (two(&p, &q) != 0) return 1; free(p); free(q); free(p); return 0; }
