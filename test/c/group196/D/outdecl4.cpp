struct P { int q; };
struct A { A(int a); void m(int a); void m(const char *b, int); void m(P p) const; void o(int); void o(char, char) const; };
void A::m(const char *x1, int x2) { }
void A::m(int x3) { }
typedef const A CA;
void f(const A c, CA d, const A *e, const A &g) { c.m(1);
  d.m(1); e->m(1); g.m(1);
  c.o(1); }
void A::m(P x4) const { m(1); this->m(1); }
void A::o(int) { }
void h(const A c) { c.m(1);
  c.o(1); auto l = [c]() { c.o(1); c.m(2); }; }
