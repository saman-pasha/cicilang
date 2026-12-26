struct B { int b; }; struct D : B { int d; };
struct C1 { operator const char *() const; };
struct C2 { operator const char *() const; operator bool() const; };
struct C3 { operator D *() const; };
struct C4 { operator int() const; };
struct C5 { operator char *(); };
int f(void *); int f(B *);
int g(void *);
int h(int *); int h(double *);
int k(const void *); int k(B *);
struct M { int m(void *); int m(B *); int n(void *); };
void t(C1 a, C2 b, C3 c, C4 d, const C5 e, M m) {
  f(a); f(b);
  f(c);
  g(a); g(b);
  g(c);
  h(a);
  h(d);
  k(a); k(b); k(c);
  k(d);
  k(e);
  m.m(a);
  m.m(c);
  m.n(b);
}
