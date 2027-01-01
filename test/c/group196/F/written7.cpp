struct O {
  struct P { struct N { int a; }; N n; P::N m; O::P::N o; };
  P p;
  void h(int *);
  void k() {
    h(p.n);
    h(p);
    auto q = p.n;
    h(q);
    int *i = p.n;
    int *j = q;
    int *l = p.m;
    int *r = p.o;
  }
};
int main() {
  O o;
  int *i = o.p.n;
  O::P::N n;
  int *j = n;
  return 0;
}
