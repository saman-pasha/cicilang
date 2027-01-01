#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct b { own char *d; char *e tie d; };
static void eat(own struct b *b) { if (b->e) puts(b->e); free(b->d); free(b); }
int main(void) { own struct b *h = calloc(1, sizeof *h); if (!h) return 1; h->d = strdup("a"); h->e = h->d; free(h->d); h->d = strdup("b"); eat(move(h)); return 0; }
