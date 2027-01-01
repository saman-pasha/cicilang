#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct N { struct N *next; int v; };
static struct N *push(struct N *h, int v) { struct N *n = malloc(sizeof *n); if (!n) exit(1); n->next = h; n->v = v; return n; }

static struct N *bad(void) { struct N x = { 0, 5 }; return push(&x, 1); } int main(void) { struct N *h = bad(); printf("%d\n", h->next->v); free(h); return 0; }
