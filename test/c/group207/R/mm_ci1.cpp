struct C { int c; };
void f(void *); void g(void *const &); void h(void *const); void k(const void *const &); void l(int *const &); void m(const void *);
void n(int *); void o(C *const &); void p(C *&);
void t(const int *pc, int *pi, int i, C c, const C cc) {
  f(pc); f(c); f(i); f(cc);
  g(pc); g(c); g(i);
  h(pc); h(c);
  k(i); k(c); k(cc);
  l(i); l(c); l(pc);
  m(i); m(c); m(cc);
  n(pc); n(i);
  o(c); o(cc); p(c);
}
