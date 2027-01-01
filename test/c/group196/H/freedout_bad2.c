/* a block that points to itself: what was read out of it ends with it */
#include <stdio.h>
#include <stdlib.h>
struct n { struct n *next; int v; };
int main(void) { struct n *p = malloc(sizeof *p); if (!p) return 1; p->next = p; p->v = 3; struct n *q = p->next; free(p); printf("%d\n", q->v); return 0; }
