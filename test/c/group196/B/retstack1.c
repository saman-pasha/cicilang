// the address of the function's own frame returned as another type (1.6.214)
unsigned long h(int k) { char buf[4]; if (k) return &k; if (k > 2) return buf; return &buf[1]; }
char *j(int k) { char *p; int q; if (k) return &q; if (k > 2) return &p; return p + 1; }
int l(int k) { int q[3]; struct s { int a; } s; if (k) return q; if (k > 1) return &s; if (k > 4) return &s.a; return q + 1; }
double m(int k) { int q; if (k) return &q; return 1; }
struct s { int a; int b[3]; struct s *n; }; static int glob[3];
int f1(struct s v, struct s *p, int a[4], int k) { int m[2][2]; if (k == 1) return &v.b[1]; if (k == 2) return p->b; if (k == 3) return a; return m[1]; }
long f2(int k, int *p) { static int st[2]; extern int glob2[]; if (k == 1) return st; if (k == 2) return glob; if (k == 3) return glob2; if (k == 4) return p; return k ? &k : p; }
char *f3(int k) { int b[2]; int *p = b; if (k == 1) return (int *) b; if (k == 2) return &p[1]; if (k == 3) return &*b; if (k == 4) return (k, b); if (k == 5) return b + k; return 1 + b; }
int *f5(int k) { char c; double d[2]; if (k) return &c; return d; }
int f6(void) { return f6; }
