// an argument that no conversion takes, through a pointer to a function
typedef int (*PF)(const int &); typedef int (*PG)(int, const char *); struct S { PF m; int (*n)(double); };
int f(PF pf, int *p) { return pf(p); }
int g(PG pg, int *p) { return pg(p, "a"); }
int h(S s, S *q, const char *t) { s.m(t); q->n(t); return s.m(1); }
int (*tab[2])(const int &);
int k(int *p, int i) { return tab[i](p) + (*tab[0])(i); }
