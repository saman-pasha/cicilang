struct S { int k; int m(int, int) const; int n(int); }; int g(int, int); struct U { U(int, int); };
int x1 = g(1,
    2) + g(1);
int f1(S s) {
  auto l = [&](int a) {
    return a +
      g(a);
  };
  U u(1,
    "2");
  U *p = new U(1,
    s);
  U v(s,
    2);
  int a = l(1);
  g(1, 2),
    g(3);
  int q = 1,
    &r = 2;
  S s1 = s,
    s2 = 3;
  int q1 = nope3 +
    nope3;
  s.n(1), s.m(1,
    "3");
  int b[2] = { 1,
    s };
  return static_cast<int>(
     s);
}
int f2(const S &cs, S *p, int (*fp)(int)) {
  cs
    .n(1);
  if (cs.m(1, 2) ||
     p->n("a"))
    return 1;
  return fp(1,
     2) + fp(
       p) +
     *
     cs;
}
struct T { int a; T(S s) : a(1 +
    s) { } T(int); int h(S s) { return a +
    s; } };
