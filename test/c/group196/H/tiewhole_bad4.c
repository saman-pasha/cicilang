#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct b { own char *d; char *e tie d; int n; };
static void eat(struct b b) { if (b.e) puts(b.e); free(b.d); }
int main(void) { struct b b = {strdup("a"), NULL, 1}; b.e = b.d; free(b.d); b.d = strdup("c"); eat(move(b)); return 0; }
