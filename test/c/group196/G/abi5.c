// vectors wider than sixteen bytes: registers under -mavx, their alignment in memory, on the stack and through `...' (1.6.196)
#include <stdarg.h>
#include <stdio.h>
typedef int V8 __attribute__((vector_size(32))); typedef int V16 __attribute__((vector_size(64))); typedef long L1 __attribute__((vector_size(8))); typedef _Bool B9 __attribute__((ext_vector_type(9))); typedef _Bool B40 __attribute__((ext_vector_type(40))); struct SV { V8 v; }; struct SM { int a; V8 v; };
#pragma clang diagnostic ignored "-Wpsabi"
static int f(int n, ...) { va_list ap; va_start(ap, n); V8 a = va_arg(ap, V8); int i = va_arg(ap, int); V16 d = va_arg(ap, V16); struct SV s = va_arg(ap, struct SV); int k = va_arg(ap, int); struct SM m = va_arg(ap, struct SM); va_end(ap); return a[7] + i * 10 + d[15] * 100 + s.v[7] * 1000 + k * 10000 + m.v[7] * 100000; }
static int l(L1 x, int z) { return x[0] * 10 + z; } static L1 lr(int a) { return (L1){ a }; } static int b(B9 x, B40 y, int z) { return x[8] * 100 + y[39] * 10 + z; }
static struct SV sv(int a) { struct SV r = { { 0 } }; r.v[7] = a; return r; } static V8 v8(V8 a, struct SV c, int k) { a[7] += c.v[7] * k; return a; }
#ifdef __AVX__
typedef double D2 __attribute__((vector_size(16)));
static int lo(D2 a, D2 b) { return (int)a[0] * 10 + (int)b[0]; }
#endif
int main(void) { V8 a = { 0 }; V16 d = { 0 }; a[7] = 1; d[15] = 3; struct SM m = { 4, a }; B9 b9 = { 0 }; b9[8] = 1; B40 b40 = { 0 }; b40[39] = 1;
  printf("%d\n", f(0, a, 2, d, sv(4), 5, m)); printf("%d %d %d\n", l((L1){ 3 }, 5), (int)lr(6)[0], b(b9, b40, 7)); printf("%d %d\n", v8(a, sv(3), 4)[7], (int)sizeof(struct SM));
#ifdef __AVX__
  typedef double D4 __attribute__((vector_size(32))); struct S4 { D4 d; }; D4 x = { 4 }, y = { 5 }; struct S4 s = { x }; printf("%d %d\n", ((int (*)(D4, D4))(void *)lo)(x, y), ((int (*)(struct S4, D4))(void *)lo)(s, y));
#endif
  return 0; }
