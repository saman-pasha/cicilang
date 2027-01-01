struct Fo { int a; } fo; struct Go { int a; };
struct S { S(Fo *); S(Go *, int); void m(Fo *); void m(int, int); };
struct T { T(Go *); };
void f(Fo l, Go g) {
  S s(l);
  S t(g, 1);
  s.m(l);
  T u(g);
  T v = g;
}
