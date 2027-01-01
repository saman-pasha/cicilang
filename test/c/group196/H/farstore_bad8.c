/* new memory of a plain pointer that holds a local's address, returned */
#include <stdio.h>
#include <stdlib.h>
struct B { int *q; int n; };
static struct B *make(void) { struct B *b = malloc(sizeof *b); int x = 42; if (b) b->q = &x; return b; }
int main(void) { struct B *b = make(); if (!b) return 1; printf("%d\n", *b->q); free(b); return 0; }
