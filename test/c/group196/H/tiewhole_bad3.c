#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct b { own char *d; char *e tie d; int n; };
static void show(const struct b *b) { if (b->e) puts(b->e); }
int main(void) { struct b b = {strdup("a"), NULL, 1}; b.e = b.d; free(b.d); b.d = strdup("b"); show(&b); free(b.d); return 0; }
