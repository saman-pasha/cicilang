struct M { int a; M &operator=(int *); M &operator=(double); };
void g(M m, const char *c, int **q) { m = "a"; m = c; m = q; }
struct M1 { int a; M1 &operator=(int *); };
void g1(M1 m, const char *c) { m = "a"; m = c; m = 1.5; }
struct M2 { int a; void operator+=(int *); void f(int *); void f(double); void h(int *); int operator[](int *); M2(int *); M2(double); };
void k(int *); void k(double); void j(int *);
void g2(M2 m, const char *c) { m += "a"; m += c; m.f("a"); m.f(c); m.h("a"); m.h(c); m["a"]; k("a"); k(c); j("a"); j(c); M2 z("a"); M2 x(c); }
