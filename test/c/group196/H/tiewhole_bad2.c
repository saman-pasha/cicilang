#include <stdlib.h>
#include <stdio.h>
struct b { own char *d; char *e tie d; };
static struct b f(void) { struct b b = {malloc(4), NULL}; b.e = b.d; free(b.d); b.d = malloc(3); return b; }
int main(void) { struct b b = f(); if (b.e) *b.e = 1; free(b.d); return 0; }
