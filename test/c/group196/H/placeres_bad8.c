// ... under a cast
#include <stdio.h>
#include <stdlib.h>
struct in { int k; char t[8]; };
struct box { struct in i; char rows[4][8]; };
static unsigned char *f(struct in *b, int n) { (void)n; return (unsigned char *)b->t; }
int main(void) { struct in *b = malloc(sizeof *b); if (!b) return 1; unsigned char *p = f(b, 0); p[0] = 1; free(b); printf("%d\n", p[0]); return 0; }
