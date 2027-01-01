/* a swap that puts a dead local's address into an outer pointer */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
static void sw(const char **a, const char **b) { const char *t = *a; *a = *b; *b = t; }
int main(void) { static char x[4] = "ab"; const char *p = x; { char y[4] = "cd"; const char *q = y; sw(&p, &q); } printf("%s\n", p); return 0; }
