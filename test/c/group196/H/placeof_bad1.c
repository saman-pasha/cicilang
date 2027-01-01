/* an address in an own record that a function gives, read after the record's free */
#include <stdio.h>
#include <stdlib.h>
struct s { int v; int w; }; static int *w(struct s *p) { return &p->w; }
int main(void) { own struct s *p = calloc(1, sizeof *p); if (!p) return 1; int *q = w(p); free(p); printf("%d\n", *q); return 0; }
