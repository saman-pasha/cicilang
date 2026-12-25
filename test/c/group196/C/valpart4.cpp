// 1.6.214: what is a place there: a reference member, a pointer's target, a static member, a call that gives a reference
extern "C" int printf(const char *, ...); struct Q { int i; }; struct P { int v; int a[2]; Q q; static int s; int f() { return v; } }; int P::s = 4; P gp{1, {2, 3}, {4}}; P pv() { return gp; } P &pr() { return gp; } struct R { int &r; int *p; P *pp; P &pq; }; int g = 5; R rv() { return R{g, &g, &gp, gp}; }
struct W { P *operator->() { return &gp; } P &operator*() { return gp; } P &operator[](int) { return gp; } }; W wv() { return {}; }
int main() { int *a = &pr().v, *b = &pr().a[1], *c = &rv().r, *d = &rv().p[0], *e = &rv().pp->v, *f = &rv().pq.v, *h = &rv().pq.a[1], *i = &wv()->v, *j = &(*wv()).v, *k = &wv()[0].v; const int *l = &static_cast<const P &>(gp).v; int *m = &static_cast<P &>(gp).v, *o = &(g, gp).v, *p = &pv().s; Q *q = &pr().q; int P::*x = &P::v; int (P::*y)() = &P::f; int *z = &(gp.*x);
  static_cast<P>(gp).s = 6; pv().s++; ((P)gp).s += 2;
  printf("%d %d %d %d %d %d %d %d %d %d %d %d %d %d %d %d %d %d %d\n", *a, *b, *c, *d, *e, *f, *h, *i, *j, *k, *l, *m, 1, *o, *p, q->i, 4, (gp.*y)(), *z); }
