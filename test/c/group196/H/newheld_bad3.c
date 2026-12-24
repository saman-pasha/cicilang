#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct N { struct N *next; int v; };
static struct N *push(struct N *h, int v) { struct N *n = malloc(sizeof *n); if (!n) exit(1); n->next = h; n->v = v; return n; }

int main(void) { struct N *h; { struct N x = { 0, 5 }; h = push(&x, 1); } printf("%d\n", h->next->v); free(h); return 0; }
