/* one struct by two pointers, its field freed twice */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct s { own char *a; int n; };
static void g(struct s *x, int c) { struct s *p = x; if (c) { struct s *q = p; free(q->a); free(p->a); q->a = NULL; } }
int main(int c, char **z) { struct s v = {strdup("k"), 1}; g(&v, c); free(v.a); return 0; }
