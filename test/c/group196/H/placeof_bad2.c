/* ... freed */
#include <stdio.h>
#include <stdlib.h>
struct s { int v; int w; }; static int *w(struct s *p) { return &p->w; }
int main(void) { struct s l = {1, 2}; int *q = w(&l); free(q); return 0; }
