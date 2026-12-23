int f(void); int k;
struct S { int a[2]; int b; };
void g(void) {
  struct S s = {
    k, k, k,
    k };
  struct S t[2] = {
    { k, k, k,
      k },
    { k, k, k,
      k }
  };
  int m[2][2] = {
    k, k,
    k, k,
    k };
  (void)s; (void)t; (void)m;
}
