struct S { int a; }; int gf(int a, int b); struct I;
int f1(int p, S *s, I *i) {
  gf(s->zz, p.a);
  int v = s->zz + p.a;
  v = s->zz + p.a + i->b;
  if (s->zz && p.a) return 1;
  while (s->zz) { v = p.a; }
  gf(nosuch, s->zz);
  gf(1, s->zz + nosuch);
  S t = { s->zz, p.a };
  t.zz = p.a;
  return s->zz + p.a;
}
