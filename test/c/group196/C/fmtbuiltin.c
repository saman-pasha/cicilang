#include <stdio.h>
void f(FILE *g, char *b) {
 __builtin_printf("%d", "x");
 __builtin_sprintf(b, "%d", "x");
 __builtin_fprintf(g, "%d", "x");
 }
