struct Fo { int a; } fo;
struct Mo { int k; struct Fo m; };
int i;
auto lam = [] { };
void h(int *);
void hk(int, int *, struct Fo *);
struct Q { enum Dir { Up }; void t(Dir); void go(); };
void Q::go() { t(Up); }
void f(struct Fo p, Mo &r) {
  struct Fo l, *lp = &l;
  h(p);
  h(l);
  h(&l);
  h(lp);
  hk(1, 0, &r);
  h(r.m);
  decltype(lam) q = lam;
  h(q);
  auto z = l;
  h(z);
  typeof(i) n = 2;
  h(n);
  const struct Fo cf = l;
  h(cf);
  h(&cf);
}
