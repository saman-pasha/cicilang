struct C { int z; int y[2]; mutable int m; int *p; int f() const; int *g() const { return &z; } const int *h() const { return &z; } int *k() const { return p; } int *l() const { return y; } int *n() { return &z; } };
struct H { int *q; H(const C &c) : q(&c.z) {} };
struct A { int *q; }; struct KK { const int k; };
int main() {
  C c = {}; const C &r = c; const C *p = &c;
  int *q = &r.z;
  int *q2 = r.y;
  q = &p->z;
  q = p->y;
  A a = { &r.z };
  const int *k = &r.z; int *w = r.p; int *v = &r.m; int e = r.z; const char *s = "x"; q = r.p; const int (*ar)[2] = &r.y;
  double d = r.z; int *n = new int(r.z); bool b = true; long l = r.y[1] + r.z; const void *vp = &r.z; void *vq = &r.z;
  int (*as)[2] = &r.y;
  int *z = (int *) &r.z; int *zz = const_cast<int *>(&r.z); int *cd = b ? &r.z : nullptr;
  delete n; const KK kk = { 1 }; const KK &rk = kk; int *kq = &rk.k; int *kr = &r.y[1] - 1; return 0; }
