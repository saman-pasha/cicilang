struct S { int k; }; int g(int, int); int h(int, struct S); int v(const char *, ...);
int f1(struct S s, int *p) {
  g(1,
    s);
  g(s,
    2);
  return g(1,
     2,
     3);
}
int f2(struct S s, int *p, double d) {
  int a = *p
    + *d
    + p[0]
    + a[1];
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
int f3(struct S s, int *p, double d) {
  int a = 1 + g(1,
      h(2, 3));
  a = d %
      2;
  a = 1 ? d
    % 2 : 3;
  a = (1 +
     s.k +
     s.zz) *
     p->k;
  &a
    = 5;
  1 +
    a = 6;
  a
    ();
  a.
    b = 5;
  return
     s;
}
int f4(struct S s, const int c, int *p) {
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
      s.m) ;
  switch (1 +
      s) { }
  return b +
    d(1);
}
