int g(void);
int main(void) {
  int v = 3;
  __auto_type const a = v; const __auto_type b = v; __auto_type _Nonnull p = &v; static __auto_type c = 4;
  __auto_type __attribute__((unused)) d = g(); __auto_type volatile e = v; __auto_type _Alignas(16) k = v;
  __auto_type _Nonnull const q = &v;
  return a + b + *p + c + d + e + k + *q;
}
int g(void) { return 1; }
int m2(void) { __auto_type x1 = 1, x2 = 2; for (__auto_type i = 0; i < 3; i++) x1 += i; return x1 + x2; }
