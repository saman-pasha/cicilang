#include <stdlib.h>
struct node { int v; own struct node *next; };
void nfree(own struct node *n);
void f(own struct node *q) { own struct node *n = move(q->next); q = move(n); nfree(move(q)); }
