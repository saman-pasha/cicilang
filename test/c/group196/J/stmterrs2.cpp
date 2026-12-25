struct S { int a; }; int gf(int a, int b); struct I; struct K { K(int); int m(int); int v; }; int ov(int); int ov(char, char);
template<class T> int tf(T a, T b) { return a.zz + b.yy; }
int f1(int p, S *s, I *i, K &k) {
  K k2(p.a, s->zz);
  K k3 = s->zz + p.a;
  int a[2] = { p.a, s->zz };
  auto x = k.m(p.a) + k.m(s->zz);
  k.m(s->zz, p.a);
  ov(s->zz, p.a, 1);
  const S &r = p.a;
  return ov(1, 2, 3) + p.a ? nosuch : gf(1);
}
int f2(int p, S *s) {
  switch (p.a + s->zz) { case 1: return p.b; }
  for (int i = p.a + s->zz; i < s->yy + p.c; i += p.d) { }
  do { p.a = 1; } while (p.a + s->zz);
  tf(p.a, s->zz);
  delete p.a;
  throw p.a + s->zz;
}
int f3(int p, S *s) { return tf(1, 2); }
int f4(int p, S *s) { return s->a + (p.a ? s->zz : p.b) + (s->a = p.c, s->yy); }
struct M { int q; int g(int p) { q.a = p.b; return this->zz + p.c; } M() : q(p.a) { q.z = q.y; } };
template<class T> int tg(T a, T b) { a.zz = b.yy; int v = a.zz + b.yy; return v; }
int f5(int p) { return tf(1L, 2L) + tg(1, 2); }
