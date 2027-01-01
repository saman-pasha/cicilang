// 1.6.214: a floating value beside a pointer, the operands before the site
struct S { int a; }; typedef S *P;
int f(P p, int *q, S *s) { double d = p + 1.5; return q + 1.5; }
int g(int *q) { return q + 1.5; }
int *h(int *q, float f) { q = q - 2.0; q += 1.5; q -= f; return f + q; }
int i(P p) { return p * 2; }
bool j(P p, int *q) { return p < 1.5; }
int k(P p, int *q) { return 1.5f == q; }
double l(P p, int *q) { return 1.5f - q; }
double m(P p, int *q) { return q * 1.5f; }
int *n(int *q) { return q + 1.5L; }
int *o(double *d) { return *d + d; }
