/* ... that a pointer may call */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct node { int v; own char *s; own struct node *next; }; struct list { own struct node *head; int n; };
static void drop(own struct node *l) { while (l) { own struct node *t = move(l->next); free(l->s); free(l); l = move(t); } }
static void push(struct list *l, own struct node *n) { n->next = move(l->head); l->head = move(n); l->n++; }
int main(int c, char **v) { struct list l = {0}; void (*p)(struct list *, own struct node *) = push; if (c > 5) p = NULL; own struct node *n = calloc(1, sizeof *n); if (!n) return 1; n->next = calloc(1, sizeof *n); if (p) p(&l, move(n)); drop(move(l.head)); return 0; }
