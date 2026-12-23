struct S { int m(int *p) __attribute__((nonnull)); int k(int *p, int *q) __attribute__((nonnull(2))); static int s(int *p) __attribute__((nonnull)); };
int o(int *p) __attribute__((nonnull)); int o(long *p);
int z(S s) {
  s.m(nullptr);
  s.k(nullptr, nullptr);
  S::s(0);
  o((int *)0);
  o((long *)0);
  s.k(0, 0);
  return 0; }
