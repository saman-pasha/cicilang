/* ... moved out and never given a value again */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct s { own char *a; int n; };
static void g(struct s *x, int c) { struct s *p = x; if (c) { struct s *q = p; own char *t = move(q->a); free(t); } }
int main(int c, char **z) { struct s v = {strdup("k"), 1}; g(&v, c); free(v.a); return 0; }
