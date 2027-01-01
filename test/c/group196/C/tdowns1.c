// 1.6.214: the struct of a typedef has a tag of its own, so an own array in it is drained by it
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { int n; own char *name[4]; } box;
typedef struct { own int *slot[2]; } *cell;
int main(void) {
  own box *b = calloc(1, sizeof(box)); if (!b) return 1;
  b->name[0] = strdup("a"); b->name[2] = strdup("b"); b->n = 2; b->name[0] = strdup("c"); printf("%s %s %d\n", b->name[0], b->name[2], b->n); free(b);
  own cell c = calloc(1, sizeof *c); if (!c) return 1; c->slot[1] = malloc(sizeof(int)); if (c->slot[1]) *c->slot[1] = 5; printf("%d\n", c->slot[1] ? *c->slot[1] : 0); free(c); return 0; }
