/* ... in C, over an own record, a local's and a global's */
#include <stdio.h>
#include <stdlib.h>
struct s { int v; int w; struct { int a[3]; } in; }; static struct s g = {5, 6};
static int *w(struct s *p) { return p ? &p->w : NULL; } static const int *el(const struct s *p, int i) { if (i > 2) return NULL; return &p->in.a[i]; }
int main(void) { own struct s *p = calloc(1, sizeof *p); if (!p) return 1; int *q = w(p); *q = 3; const int *e = el(p, 1); printf("%d %d ", p->w, *e); free(p); int *z = w(&g); printf("%d\n", *z); return 0; }
