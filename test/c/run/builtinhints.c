/* clang's builtins of hints, sizes, bits, overflow, carries and alignment (1.6.81): each was `call to undeclared function' */
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <limits.h>
static char gbuf[64];
static void *caller(void) { return __builtin_return_address(0); }
int main(void) {
  int x = 5; char buf[12]; volatile int vx = 5;   /* a volatile local's value is no constant at any level */
  /* hints and sizes */
  __builtin_prefetch(&x); __builtin_prefetch(buf, 1, 2);
  void *fa = __builtin_frame_address(0);
  int *ip = __builtin_assume_aligned(&x, 4);
  printf("%d %d %d %d %d %d %d\n", __builtin_constant_p(3 + 4), __builtin_constant_p(vx), (int)__builtin_object_size(buf, 0),
         (int)__builtin_dynamic_object_size(gbuf, 0), *ip, fa != 0, caller() != 0);
  printf("%ld %ld %d\n", __builtin_unpredictable(3 > 2), __builtin_expect_with_probability(5L, 5L, 0.9), __builtin_allow_runtime_check("x") ? 1 : 0);
  /* GCC's ffs, parity and clrsb; the bit reversals and the rotations */
  printf("%d %d %d %d %d %d\n", __builtin_ffs(8), __builtin_parity(7u), __builtin_clrsb(1), __builtin_ffsll(-9LL), __builtin_parityl(3UL), __builtin_clrsbll(-1LL));
  unsigned u = 0x12345678u; int n = 40;
  printf("%x %x %llx %x %x\n", __builtin_bitreverse8(1), __builtin_bitreverse16(0x8001), (unsigned long long)__builtin_bitreverse64(0xF0ULL), __builtin_bitreverse32(1u), (unsigned)__builtin_bitreverse8(0x0F));
  printf("%x %x %x %x %llx\n", __builtin_rotateleft32(u, 36), __builtin_rotateright32(u, 0), __builtin_rotateleft16(0x1234, 4), __builtin_rotateleft32(u, n),
         (unsigned long long)__builtin_rotateright64(1ULL, 1));
  /* the typed overflow builtins and the carries */
  int r; long lr; long long llr; unsigned ur; unsigned long long ullr;
  printf("%d %d %d %ld\n", __builtin_sadd_overflow(INT_MAX, 1, &r), r, __builtin_ssubl_overflow(LONG_MIN, 1, &lr), lr);
  printf("%d %lld %d %llu %d %u\n", __builtin_smulll_overflow(LLONG_MAX, 2, &llr), llr, __builtin_uaddll_overflow(ULLONG_MAX, 1, &ullr), ullr, __builtin_usub_overflow(3, 5, &ur), ur);
  unsigned c; unsigned s = __builtin_addc(0xFFFFFFFFu, 1u, 0u, &c);
  unsigned long cl; unsigned long d = __builtin_subcl(0UL, 1UL, 1UL, &cl);
  unsigned char cb; unsigned char e = __builtin_addcb(200, 100, 1, &cb);
  printf("%u %u %lu %lu %u %u\n", s, c, d, cl, e, cb);
  /* the alignment builtins, of a pointer and of an integer; the inline copies */
  char *p = malloc(64); char *q = __builtin_align_up(p, 16); q[0] = 1;
  char *g = gbuf; g = __builtin_align_down(g + 9, 8);
  char *z = 0; z = __builtin_assume_aligned(z, 8);
  int a = 37; long b = 100; unsigned char uc = 250;
  printf("%d %d %d %d %ld %d %d %d\n", (int)((uintptr_t)q % 16), (int)(g - gbuf), z == 0, __builtin_align_up(a, 16), __builtin_align_down(b, 64), __builtin_is_aligned(b, 4),
         __builtin_is_aligned(gbuf + 1, 2), __builtin_align_up(uc, 8));
  printf("%d\n", (int)(__builtin_align_up(gbuf + 1, 8) - gbuf));
  __builtin_memcpy_inline(buf, "hello", 6); __builtin_memset_inline(buf + 6, 0, 2);
  /* launder, addressof, char_memchr and the classes of types */
  int *lp = __builtin_launder(&x); int *ap = __builtin_addressof(*lp);
  printf("%s %d %c %d %d\n", buf, *ap, *__builtin_char_memchr("abc", 'b', 3), __builtin_classify_type(1.5f), __builtin_classify_type(gbuf));
  __builtin_assume_separate_storage(p, gbuf);
  free(p);
  return 0;
}
