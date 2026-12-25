#include <stdlib.h>
#include <stdio.h>
struct msg { int k; own struct msg *next; }; struct q { own struct msg *head; struct msg *tail tie head; int n; }; struct b { own char *d; char *e tie d; };
static void f(struct b *b) { free(b->d); b->d = malloc(4); if (b->d) b->e = b->d; }
int main(void) { struct b b = {malloc(4), NULL}; f(&b); free(b.d); return 0; }
