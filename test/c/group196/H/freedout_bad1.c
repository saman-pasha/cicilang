/* read out of the block after its free */
#include <stdlib.h>
struct n { struct n *next; int v; };
static int walk(struct n *(*get)(void)) { int t = 0; struct n *p = get(); if (p) { free(p); t = p->v; } return t; }
static struct n *none(void) { return 0; }
int main(void) { return walk(none); }
