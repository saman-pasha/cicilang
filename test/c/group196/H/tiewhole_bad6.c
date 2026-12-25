#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct b { own char *d; char *e tie d; int n; };
static void grow(struct b *b) { free(b->d); b->d = strdup("q"); own char *t = realloc(b->d, 40); if (!t) return; b->d = move(t); b->e = b->d; }
int main(void) { return 0; }
