// clang's builtins in C++ (1.6.81): the constant test folds in the program's code, a prefetch is the lowering's, a null pointer's
// type has no class, and the builtins that C takes run in C++ too
#include <cstdio>
#include <cmath>
#include <cstdint>
#include <climits>
#include <cfloat>
typedef int v4i __attribute__((ext_vector_type(4)));
static char gbuf[64];
int main() {
  int x = 5; char buf[12];
  __builtin_prefetch(&x); __builtin_prefetch(buf, 1, 2);
  int *p = static_cast<int *>(__builtin_assume_aligned(&x, 4));
  std::printf("%d %d %d %d %d\n", __builtin_constant_p(3 + 4), __builtin_constant_p(x), (int)__builtin_object_size(buf, 0), *p, __builtin_classify_type(nullptr));
  unsigned u = 0x12345678u; int r; unsigned c;
  std::printf("%x %x %d %d %u\n", __builtin_rotateleft32(u, 4), __builtin_bitreverse32(1u), __builtin_smul_overflow(65536, 65536, &r), r, __builtin_addc(0xFFFFFFFFu, 1u, 0u, &c) + c);
  char *q = gbuf + 3; q = __builtin_align_up(q, 16); char *z = nullptr; z = static_cast<char *>(__builtin_assume_aligned(z, 8)); char *w = nullptr; w = __builtin_align_down(w, 8);
  std::printf("%d %d %d %d\n", (int)((std::uintptr_t)q % 16), z == nullptr, w == nullptr, __builtin_is_aligned(1024, 512));
  float f = 1.5f; double v[] = { 0.0, NAN, INFINITY, 1.0, DBL_MIN / 4 };
  std::printf("%d %d %d %d ", std::isgreater(f, 1.0), std::isunordered(f, NAN), __builtin_isgreater(2.0, 1.0), __builtin_islessgreater(1.0, 1.0));
  for (double d : v) std::printf("%d", __builtin_fpclassify(0, 1, 2, 3, 4, d));
  v4i a = {-1, 2, -3, 4}; v4i m = __builtin_elementwise_abs(a);
  std::printf(" %d %d %d %d %g\n", m[0], m[2], __builtin_elementwise_max(3, 9), (int)__builtin_elementwise_popcount(255u), __builtin_elementwise_sqrt(16.0));
  return 0;
}
