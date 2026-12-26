#include <stdlib.h>
struct node { int v; own struct node *next; };
void nfree(own struct node *n);
void f(own struct node *q) { own struct node *h = move(q); q = move(h->next); free(h); { own struct node *z = move(q->next); nfree(move(z)); } nfree(move(q)); }
