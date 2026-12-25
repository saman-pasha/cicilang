// an operand that is a member or an element of a const or a volatile object (1.6.214)
struct d { double *r; int k; int a[3]; struct d *n; }; struct s { struct d d; const int c; volatile int v; };
double f(const struct s *s, struct s t, const struct s u, const int *const q, volatile struct s *w) {
  double x = 2.0 * s->d.r;
  x = s->d.n * 2;
  x = t.d.r * 2.0;
  x = u.d.r * 2.0;
  x = 2.0 * q;
  x = 2.0 * w->d.r;
  x = 2.0 * u.d.a;
  x = u.d * 2.0;
  x = s->d + u;
  x = s->d.r - 2.0;
  x = s->d.r % s->c;
  x = -s->d.r;
  x = ~s->d;
  x = !s->d;
  if (s->d) return 1;
  return s->d.r;
}
