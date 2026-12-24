int neu2(int); int old() __attribute__((unavailable("use neu")));
struct S { int m() __attribute__((unavailable)); int v() __attribute__((unavailable("vv"))); };
int g(S &s) {
  decltype(s.m()) q = 0;
  int z = sizeof(s.v());
  z += noexcept(old());
  int k = sizeof(old());
  return q + z + k;
}
int s2 = noexcept(old());
int s4 = sizeof(old());
int f(int x = old(), int y = S().m());
int ok(S *p) { return p != 0 ? 1 : neu2(3); }
