/* a free on one road of an &&, then another */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
int main(int c, char **v) { (void)v; char *q = malloc(4); if (!q) return 1; c < 5 && (free(q), 1); free(q); return 0; }
