struct S { char *const k; int *const r; const int i; }; typedef char *const CK; typedef char *CP; struct T { int a[2][3]; };
void t(int *); int *g(char *const a, const struct S *s, CK b, const CP c, char *const v[2], int n) {
  int *p = a; p = a; t(a); int *q = s->k; q = s->k; t(s->k); int *r = b; int *u = c; t(c); int *w = v[0]; t(v[1]);
  if (p == a) return 0; if (a == s->r) return 0; if (s->k == p) return 0; n = a; n = s->k; int m = a; int *x = s->i; x = s->i; return a;
}
int *h(const struct T *x, const struct T y, int n) { int (*p)[3] = x->a; p = &x->a[1]; p = y.a + 1; int *e = n ? x->a[0] : y.a[1]; int (*q)[2][3] = &x->a; e = n ? 0 : x->a[1]; const int (*ok)[3] = x->a; return n ? x->a[0] : e; }
