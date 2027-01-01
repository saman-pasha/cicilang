// ... a row of an array of arrays
#include <stdio.h>
#include <stdlib.h>
struct in { int k; char t[8]; };
struct box { struct in i; char rows[4][8]; };
static char *f(struct box *b, int n) { (void)n; return b->rows[n]; }
int main(void) { struct box *b = malloc(sizeof *b); if (!b) return 1; char *p = f(b, 0); p[0] = 1; free(b); printf("%d\n", p[0]); return 0; }
