#include <stdlib.h>
struct node { int v; own struct node *next; };
void nfree(own struct node *n);
void f(own struct node *q) { own struct node *h = move(q); q = move(h->next); nfree(move(h)); nfree(move(q)); }
