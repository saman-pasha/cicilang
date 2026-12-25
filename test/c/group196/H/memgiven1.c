/* an own element of one node given to another is no borrow of the array that it leaves: a node's split */
#include <stdio.h>
#include <stdlib.h>
typedef struct node { int n; int key[4]; own struct node *C[4]; } node;
static own node *new_node(int k) { own node *x = calloc(1, sizeof *x); if (!x) abort(); x->key[0] = k; x->n = 1; return move(x); }
static void upper(node *y, node *z) { for (int j = 0; j < 2; j++) z->C[j] = move(y->C[j + 2]); z->n = 2; }
static void split(node *x, int i) {
  node *y = x->C[i];
  own node *z = new_node(7);
  upper(y, z);
  for (int j = 2; j > i; j--) x->C[j + 1] = move(x->C[j]);
  x->C[i + 1] = move(z);
}
int main(void) {
  own node *r = new_node(1); r->C[0] = new_node(2);
  for (int j = 0; j < 4; j++) r->C[0]->C[j] = new_node(10 + j);
  split(r, 0);
  printf("%d %d\n", r->C[1]->key[0], r->C[1]->C[1]->key[0]);
  free(r); return 0;
}
