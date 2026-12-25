/* ... a borrow of the field read after its free */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct s { own char *a; int n; };
static void g(struct s *x, int c) { struct s *p = x; const char *b = x->a; if (c) { struct s *q = p; free(q->a); q->a = NULL; puts(b); } }
int main(int c, char **z) { struct s v = {strdup("k"), 1}; g(&v, c); free(v.a); return 0; }
