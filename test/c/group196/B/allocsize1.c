#include <stdlib.h>
typedef struct node { int v; struct node *next; } node;
struct big { char b[100]; };
void f(int n) {
  node *n1 = malloc(sizeof(node *)); node *n2 = malloc(8); node *n3; n3 = malloc(sizeof n3); node *n4 = calloc(1, 8); node *n5 = realloc(n1, 4);
  node *n6 = (node *)malloc(8); node *n7 = malloc(sizeof *n7); node *n8 = malloc(0); node *n9 = malloc(n); int *i1 = malloc(2); char *c = malloc(1); void *v = malloc(1);
  struct big *b = malloc(99); long *l = calloc(2, 2); long *l2 = calloc(2, 4); node **pp = malloc(4); struct inc *q = malloc(1); int (*fp)(void) = malloc(1); int (*ap)[4] = malloc(8); node *m = aligned_alloc(16, 8);
  n1 = malloc(sizeof(int) * 2); free(malloc(1)); f(*(int *)malloc(2)); n1 = n ? malloc(8) : 0; double *d = malloc(4);
}
node *g(void) { return malloc(sizeof(node *)); }
void h(node *); void k(void) { h(malloc(8)); }
