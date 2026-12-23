/* GCC's greater and lesser one atomically, C11's by clang's names, and the flag of a byte */
#include <stdio.h>
static int g = 5; static unsigned u = 5; static signed char c = -3; static unsigned long ul = 1; static long long ll = -9; static _Atomic int a = 4; static _Atomic unsigned au = 4;
static char flag; static _Bool bf;
int main(void) {
  printf("%d ", __atomic_fetch_max(&g, 9, 5)); printf("%d ", g);
  printf("%d ", __atomic_fetch_min(&g, -2, __ATOMIC_RELAXED)); printf("%d\n", g);
  printf("%u ", __atomic_max_fetch(&u, -1, __ATOMIC_ACQ_REL)); printf("%u ", u);
  printf("%u ", __atomic_min_fetch(&u, 3, __ATOMIC_ACQUIRE)); printf("%u\n", u);
  printf("%d %d ", __atomic_max_fetch(&c, -7, 0), c); printf("%d %d\n", __atomic_min_fetch(&c, -7, 0), c);
  printf("%lu %lld\n", __atomic_fetch_max(&ul, 1ul << 40, 0) + ul, __atomic_min_fetch(&ll, -10ll, 0) * 2);
  printf("%d %d %u %d\n", __c11_atomic_fetch_max(&a, 8, 5), __c11_atomic_fetch_min(&a, -8, 5), __c11_atomic_fetch_max(&au, 0x80000000u, 5), __c11_atomic_fetch_nand(&a, 3, 5));
  printf("%d ", __atomic_test_and_set(&flag, 5)); printf("%d ", __atomic_test_and_set(&flag, __ATOMIC_ACQUIRE)); __atomic_clear(&flag, __ATOMIC_RELEASE); printf("%d ", flag);
  if (!__atomic_test_and_set(&bf, 0)) printf("free "); if (__atomic_test_and_set(&bf, 0)) printf("held\n"); __atomic_clear(&bf, 0);
  return bf + a - a;
}
