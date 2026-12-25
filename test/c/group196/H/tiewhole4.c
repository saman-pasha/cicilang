/* a struct whose tied member dangles, handed to a function that gives it its first values */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct b { own char *d; char *e tie d; };
static void init(struct b *b, const char *s) { b->d = strdup(s); b->e = b->d; }
int main(void) { struct b b; init(&b, "a"); if (b.e) puts(b.e); free(b.d); init(&b, "b"); if (b.e) puts(b.e); free(b.d); return 0; }
