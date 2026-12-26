struct S { int m(int); int v; };
int g(int, int);
int f(S s, S *p, const S c) {
 int a = s.v +
  s.m() +
  p->w;
 a += g(1,
    2) +
  g(1);
 s
  .m("x");
 if (a > 1 &&
    s.q)
  return 1;
 return g(s.v,
   p);
}
int k(const S c, int a) {
 a = c.v +
   c.m(1);
 g(c.v,
   c.m(2));
 return a;
}
