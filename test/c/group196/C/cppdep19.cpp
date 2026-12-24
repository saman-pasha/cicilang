int old() __attribute__((deprecated("use neu")));
struct S { int m() __attribute__((deprecated)); int v() __attribute__((deprecated("vv"))); };
int g(S &s) {
  decltype(s.m()) q = 0;
  int z = sizeof(s.v());
  z += noexcept(old());
  int k = sizeof(old());
  return q + z + k;
}
int s2 = noexcept(old());
int s3 = old();
constexpr bool b4 = sizeof(old()) == 4;
