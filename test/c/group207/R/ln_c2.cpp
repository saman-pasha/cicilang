struct S { int k; S(int); int m(int, int) const; int n(int); static int st(int); int operator+(int); }; int g(int, int); int h(int, S); void o(int); void o(const char *);
struct T : S { using S::S; };
int f1(S s, int *p) {
  g(1,
    s);
  g(s,
    2);
  return g(1,
     2,
     3);
}
int f2(S s, int *p, double d) {
  int a = *p
    + *d
    + p[0]
    ;
  a =
    s;
  a
    = s;
  a = 1 +
    -s;
  a = !s +
    1;
  a = (int)
    s;
  return a ? 1
    : s;
}
int f3(S s, int *p, double d) {
  int a = 1 + g(1,
      h(2, "3"));
  a = d %
      2;
  a = (1 +
     s.k +
     s.zz) *
     p->k;
  &a
    = 5;
  a
    ();
  a.
    b = 5;
  return
     s;
}
int f4(S s, const int c, int *p) {
  int b = 1,
      d = s,
      e = p->k;
  c
   = 5;
  p =
   &c;
  for (int i = 0;
       i < s;
       i += s)
    ;
  if (1 &&
      s)
    return 1;
  while (s.k ||
      s.m2) ;
  switch (1 +
      s) { }
  return b +
    d(1);
}
int f5(S s, const S cs) {
  o(
    s);
  s.m(1,
      s);
  s
    .m(1)
    ;
  cs.
    n(1);
  S::st(1,
    2);
  S q(1,
      2);
  S *z = new S(
     "a");
  return s
    + "x" + S(
     1, 2);
}
