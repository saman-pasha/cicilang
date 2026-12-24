/* a store through an own pointer's pointee: the block leaves the function with a dead local's address in it */
#include <stdio.h>
#include <stdlib.h>
struct B { int *q; int n; };
static own struct B *make(void) {
    own struct B *b = (struct B *)calloc(1, sizeof(struct B));
    int x = 42;
    if (b) b->q = &x;
    return b;
}
static int clobber(void) { volatile int a[16]; for (int i = 0; i < 16; i++) a[i] = 7; return a[3]; }
int main(void) { own struct B *b = make(); if (!b) return 1; int c = clobber(); printf("%d %d\n", *b->q == 42, c); free(b); return 0; }
