struct S { int k; }; struct Ab { virtual void f() = 0; }; struct Nd { Nd(int); };
int f1(S s) {
  int q = 1,
    &r = 2;
  Nd a(1),
    b;
  Nd c(1),
    d(1, 2);
  const int e = 1,
    g;
  S h,
    i = 3;
  int j = 1,
    *k = 1.5;
  int *l = 0,
    &m;
  return 0;
}
