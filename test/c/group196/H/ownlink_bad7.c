/* a field that no road gave a value, moved out through a record that keeps the node */
#include <stdio.h>
#include <stdlib.h>
struct node { int v; own struct node *next; }; struct reg { struct node *cur; };
int main(void) { own struct node *x = malloc(sizeof *x); if (!x) return 1; x->v = 1; struct reg r; r.cur = x; own struct node *t = move(r.cur->next); free(x); if (t) free(t->next); free(t); return 0; }
