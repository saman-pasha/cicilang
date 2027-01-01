// the errors of a template's own text, once and with no note, whatever its instances
struct S { int a; };
template<class T> struct W { T t;
  int h(S *s) { return s->zz + s->yy; }
  int k(S *s) { return s->zz; }
  int m(T a) { return a.q; } };
template<class T> int tf(T a, S s) {
  s.b = 1;
  return a + s.c; }
int f2(W<int> w, W<long> v, S *s) { return w.h(s) + w.k(s) + v.h(s) + v.k(s) + tf(1, *s) + tf(2L, *s) + w.m(1); }
