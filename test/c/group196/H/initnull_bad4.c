/* a node of malloc's, handed to a function that reads its tail */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct node { int v; own char *s; own struct node *next; }; struct list { own struct node *head; int n; };
static void drop(own struct node *l) { while (l) { own struct node *t = move(l->next); free(l->s); free(l); l = move(t); } }
static void push(struct list *l, own struct node *n) { if (n->next) puts("tail"); n->next = move(l->head); l->head = move(n); l->n++; }
int main(void) { struct list l = {0}; push(&l, malloc(sizeof(struct node))); drop(move(l.head)); return 0; }
