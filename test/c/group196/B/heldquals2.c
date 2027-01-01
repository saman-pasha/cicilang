// ... through typedefs, arrays and pointers, and in comparisons (1.6.214)
#include <stdint.h>
typedef int64_t num; typedef double *dp;
struct d { double *r; int k; int a[3]; num v; dp w; char *t; struct d *n; }; struct s { struct d d; const int c; int m[2][3]; };
int cmp(const struct s *s, const struct s u, int *q) {
  if (s->d.r == 3) return 1;
  if (s->d.r < s->d.k) return 2;
  if (s->d.r == s->d.t) return 3;
  if (s->d.t == 'a') return 4;
  if (u.d.n == q) return 5;
  return s->d.v < s->d.t;
}
void bin(const struct s *s, const struct s u, const struct s *const *pp) {
  double x = s->d.v * "a";
  x = s->d.w * 2;
  x = s->d.w + s->d.w;
  x = s->m * 2;
  x = s->m[1] * 2;
  x = (*s).d.r * 2.;
  x = (*pp)->d.r * 2.;
  x = pp[0]->d.n->r * 2.;
  x = (&s->d)->r * 2.;
  x = s->d.r * s->d.r;
  x = s->d.r | 1;
  x = s->d.r << 2;
  x = s->d.v % 2.0;
  x *= s->d.r;
  x -= s->d.w;
}
