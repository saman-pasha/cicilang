extern "C" int printf(const char *, ...);
int a(int *) { return 1; } int a(const int *) { return 2; }
int b(int &) { return 1; } int b(const int &) { return 2; }
struct I { int w; int q[2]; };
struct C { int z; int y[2]; mutable int m; int &r; int *p; I i; I ia[2]; I *ip; static int s; const int k;
  int f() const { return a(&z) * 100000 + a(y) * 10000 + b(z) * 1000 + b(y[1]) * 100 + b(m) * 10 + a(&m); }
  int g() const { return a(&this->z) * 100000 + a(p) * 10000 + b(*p) * 1000 + b(r) * 100 + a(&r) * 10 + b(s); }
  int h() const { return a(&i.w) * 100000 + a(i.q) * 10000 + b(i.w) * 1000 + b(ia[1].w) * 100 + a(&ip->w) * 10 + b(ia[1].q[0]); }
  int f() { return a(&z) * 100000 + a(y) * 10000 + b(z) * 1000 + b(y[1]) * 100 + b(m) * 10 + a(&m); }
  int h() { return a(&i.w) * 100000 + a(i.q) * 10000 + b(i.w) * 1000 + b(ia[1].w) * 100 + a(&ip->w) * 10 + b(ia[1].q[0]) + a(&k); } };
int C::s = 4; int gx = 7; I gi;
int main() { C c = { 1, { 2, 3 }, 4, gx, &gx, { 5, { 6, 7 } }, {}, &gi, 9 }; const C &r = c; const C *p = &c; static const C ca[1] = { { 1, { 2, 3 }, 4, gx, &gx, { 5, { 6, 7 } }, {}, &gi, 9 } };
  printf("%d %d %d %d %d\n", r.f(), r.g(), r.h(), c.f(), c.h());
  printf("%d%d%d%d%d%d\n", a(&r.z), a(r.y), a(&r.y[1]), a(&r.m), a(&r.r), a(r.p)); printf("%d%d%d%d%d%d\n", b(r.z), b(*r.y), b(r.y[1]), b(r.m), b(r.r), b(*r.p));
  printf("%d%d%d%d%d%d\n", a(&p->i.w), a(p->i.q), a(&p->ia[1].w), a(&p->ip->w), a(&(*p).z), a(&(p->z)));
  printf("%d%d%d%d%d\n", a(&ca[0].z), a(ca[0].y), b(ca[0].z), b(ca[0].i.w), a(p->ia[1].q + 1)); printf("%d%d%d%d\n", a(&c.z), a(c.y), a(&c.k), a(&r.s)); printf("%d%d\n", a((int *) &r.z), b(const_cast<C &>(r).z));
  return 0; }
