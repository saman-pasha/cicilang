/* a member that is no own field keeps the name of the pointer in the words */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; own char *c; int k; };
static own struct S *mk(void) { own struct S *h = calloc(1, sizeof *h); if (h) h->a = strdup("mk"); return h; }
int main(void) { own struct S *h = calloc(1, sizeof *h); if (!h) return 1; struct S *q = h; free(h); return q->k; }
