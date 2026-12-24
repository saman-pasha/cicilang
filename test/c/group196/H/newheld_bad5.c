#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct N { struct N *next; int v; };
static struct N *push(struct N *h, int v) { struct N *n = malloc(sizeof *n); if (!n) exit(1); n->next = h; n->v = v; return n; }

static struct N *g; static struct N *keep(struct N *h) { struct N *n = malloc(sizeof *n); if (!n) exit(1); n->next = h; g = n; return n; } int main(void) { { struct N x = { 0, 5 }; keep(&x); } printf("%d\n", g->next->v); return 0; }
