/* clang's builtins of floating classes, of the quiet comparisons and the elementwise ones (1.6.81): each was undeclared */
#include <stdio.h>
#include <math.h>
#include <float.h>
typedef float v4f __attribute__((ext_vector_type(4)));
typedef int v4i __attribute__((ext_vector_type(4)));
int main(void) {
  double v[] = { 0.0, -0.0, NAN, INFINITY, -INFINITY, 1.0, DBL_MIN / 4, -2.5 };
  for (int i = 0; i < 8; i++)
    printf("%d%d%d%d ", __builtin_fpclassify(FP_NAN, FP_INFINITE, FP_NORMAL, FP_SUBNORMAL, FP_ZERO, v[i]), __builtin_issubnormal(v[i]), __builtin_iszero(v[i]),
           __builtin_isfpclass(v[i], 0x204));
  printf("\n");
  float f = 1.5f; long double ld = 2.0L;
  printf("%d %d %d %d %d %d\n", isgreater(f, 1.0), isless(ld, f), islessgreater(NAN, 1.0), isunordered(f, NAN), isgreaterequal(2, 2.0), islessequal(f, ld));
  printf("%d %d %d %d %d\n", __builtin_fpclassify(5, 6, 7, 8, 9, (float)1e-40), __builtin_iszero(-0.0f), __builtin_issubnormal(1e-4950L), __builtin_issignaling(1.0),
         fpclassify(1e-310) == FP_SUBNORMAL);
  /* the elementwise builtins over scalars, which keep their operand's type, and over vectors */
  signed char c = -5; short s = 3; unsigned char uc = 200;
  printf("%zu %zu %zu %d %d\n", sizeof(__builtin_elementwise_abs(c)), sizeof(__builtin_elementwise_max(s, s)), sizeof(__builtin_elementwise_popcount(uc)),
         __builtin_elementwise_abs(c), __builtin_elementwise_max(uc, (unsigned char)100));
  v4f a = {1, -4, 9, 16}; v4f r = __builtin_elementwise_sqrt(__builtin_elementwise_abs(a));
  v4i x = {-1, 2, -3, 4}, y = {0, 0, 0, 0}; v4i m = __builtin_elementwise_max(x, y);
  printf("%g %g %g %g %d %d %d %d\n", r[0], r[1], r[2], r[3], m[0], m[1], m[2], m[3]);
  printf("%g %g %g %g %g\n", __builtin_elementwise_floor(2.7), __builtin_elementwise_ceil(2.1), __builtin_elementwise_trunc(-2.7), __builtin_elementwise_copysign(3.0, -0.0),
         __builtin_elementwise_maximum(1.0, 2.0));
  printf("%g %g %u %d %d %g\n", __builtin_elementwise_sqrt(16.0), __builtin_elementwise_fma(2.0, 3.0, 1.0), __builtin_elementwise_bitreverse(1u), __builtin_elementwise_min(-3, 2),
         __builtin_elementwise_popcount(255u), __builtin_canonicalize(1.5));
  printf("%g %g %d\n", __builtin_huge_valf(), __builtin_inff(), __builtin_nans("") != __builtin_nans(""));
  double h = 0.5; typedef unsigned v4u __attribute__((ext_vector_type(4))); v4u za = {0, 1, 2, 16}, zf = {9, 9, 9, 9}; v4u zc = __builtin_elementwise_clzg(za, zf);
  printf("%.6f %.6f %.6f %.6f %.6f %.6f %.6f %.6f\n", __builtin_elementwise_asin(h), __builtin_elementwise_acos(h), __builtin_elementwise_atan(h), __builtin_elementwise_atan2(h, 2.0),
         __builtin_elementwise_sinh(h), __builtin_elementwise_cosh(h), __builtin_elementwise_tanh(h), __builtin_elementwise_fmod(7.5, 2.0));
  printf("%d %d %d %u %u %g %g %u %u %u %u\n", __builtin_elementwise_clzg(1u), __builtin_elementwise_ctzg(0u, 7u), __builtin_elementwise_clzg(0u, 99u), __builtin_elementwise_fshl(1u, 0u, 4u),
         __builtin_elementwise_fshr(1u, 0u, 4u), __builtin_elementwise_maximumnum(1.0, 2.0), __builtin_elementwise_minimumnum(1.0, 2.0), zc[0], zc[1], zc[2], zc[3]);
  return 0;
}
