struct S { static int s(int *p, int *q) __attribute__((nonnull(1))); static int t(int *p, int *q) __attribute__((nonnull(2)));
  static int v(int *p, ...) __attribute__((sentinel)); int w(int *p, ...) __attribute__((sentinel)); S(int *p) __attribute__((nonnull)); S(); };
int z(S s, int *g) {
  S::s(0, g);
  S::s(g, 0);
  S::t(0, g);
  S::t(g, 0);
  s.t(g, nullptr);
  S::v(g, 1);
  S::v(g, 1, (void *)0);
  s.w(g, 1);
  s.w(g, 1, (void *)0);
  s.w(g);
  return 0; }
