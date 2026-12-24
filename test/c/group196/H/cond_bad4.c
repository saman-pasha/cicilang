/* memory given on a road of a condition that fails after */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
int main(int c, char **v) { (void)v; char *q = NULL; if (c < 5 && (q = strdup("a")) != NULL && c > 3) { puts(q); free(q); } return 0; }
