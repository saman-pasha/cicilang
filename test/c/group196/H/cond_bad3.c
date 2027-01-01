/* a free where both operands hold, then another */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
int main(int c, char **v) { (void)v; char *q = malloc(4); if (q && c < 5) { free(q); } free(q); return 0; }
