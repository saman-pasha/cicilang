struct S { int k; int m(int, int) const; int n(int); }; int g(int, int);
int f1(S s) {
  int b[2] = { 1,
    s };
  int c[2] = { 1,
    g(1) };
  return static_cast<int>(
     s) + s.k
      ();
}
int f2(S s) {
  return static_cast<int>(s) + s.k ();
}
int f3(S s, S *p, int (*fp)(int)) {
  if (1 &&
     s) return 1;
  if (s &&
     1) return 1;
  return fp(
     p);
}
int f4(S s) { return 1; }
int f6(S s) { return static_cast<int>(s); }
int f7(S s) { return s.k() + static_cast<int>(s); }
int f8(S s) { return s.k + static_cast<int>(s) + (int)s; }
struct Z { int z; };
int k1(S s) { return s.k() + *(int *)s + *reinterpret_cast<int *>(s) + ((Z)s).z; }
int k2(S s, S *p) { return s.k() + (float)p + static_cast<int>(p) + *static_cast<int *>(p) + *dynamic_cast<int *>(p); }
