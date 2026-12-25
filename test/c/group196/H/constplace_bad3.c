/* a pointer given the address of a local of a block that has ended */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; own char *c; int k; };
static own struct S *mk(void) { own struct S *h = calloc(1, sizeof *h); if (h) h->a = strdup("mk"); return h; }
int main(void) { struct S *q = NULL; { struct S s = {0}; s.k = 2; q = &s; printf("%d\n", q->k); } return q->k; }
