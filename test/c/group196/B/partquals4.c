struct U { int i; }; struct S { const double d; const struct U u; double e; struct U w; };
void t(int *); int f(const struct S *s, const struct S v, const double cd, const struct U cu, volatile double vd) {
  int *p = s->d; p = s->e; t(s->d); int i = s->u; i = s->w; i = cu; struct S z = s->w; z = cu; char *c = cd; c = vd; t(v.w); double *d = s->u; i = s->u + 1; i = -s->w; i = *s; if (s->w) return 1; i = (int)s->w; s->w = 3; s->w.i = 4; v.e = 2; return s->w;
}
