#include <stdlib.h>
#include <stdio.h>
struct b { own char *d; char *e tie d; };
static void f(struct b *b) { free(b->d); b->d = malloc(4); }
static void g(struct b *b) { if (b->e) *b->e = 1; }
int main(void) { struct b b = {malloc(4), NULL}; b.e = b.d; f(&b); g(&b); free(b.d); return 0; }
