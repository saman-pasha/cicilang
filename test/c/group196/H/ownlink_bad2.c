/* ... by a function that was given it */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct node { int v; own char *s; own struct node *next; }; struct list { own struct node *head; int n; };
static void drop(own struct node *l) { while (l) { own struct node *t = move(l->next); free(l->s); free(l); l = move(t); } }
static void push(struct list *l, own struct node *n) { n->next = move(l->head); l->head = move(n); l->n++; }
static void f(struct list *l, own struct node *n) { push(l, move(n)); }
int main(void) { struct list l = {0}; own struct node *n = calloc(1, sizeof *n); if (!n) return 1; n->next = calloc(1, sizeof *n); f(&l, move(n)); drop(move(l.head)); return 0; }
