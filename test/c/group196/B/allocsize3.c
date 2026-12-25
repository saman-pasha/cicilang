#include <stdlib.h>
struct node { int v; struct node *next; };
struct node *mk(int n) {
  struct node *a =
      malloc(4);
  struct node *b =
      (struct node *)
      malloc(8);
  a = realloc(a,
     3);
  free(b); free(a); return
     malloc(sizeof(int));
}
