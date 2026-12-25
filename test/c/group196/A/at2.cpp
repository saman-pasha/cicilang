/* GCC's greater and lesser one atomically, C11's by clang's names, and the flag of a byte */
#include <stdio.h>
#include <cstddef>
static int g = 5; static unsigned u = 5; static signed char c = -3; static unsigned long ul = 1; static long long ll = -9;
static char flag; static bool bf;
int main(void) {
  printf("%d ", __atomic_fetch_max(&g, 9, 5)); printf("%d ", g);
  printf("%d ", __atomic_fetch_min(&g, -2, __ATOMIC_RELAXED)); printf("%d\n", g);
  printf("%u ", __atomic_max_fetch(&u, -1, __ATOMIC_ACQ_REL)); printf("%u ", u);
  printf("%u ", __atomic_min_fetch(&u, 3, __ATOMIC_ACQUIRE)); printf("%u\n", u);
  printf("%d %d ", __atomic_max_fetch(&c, -7, 0), c); printf("%d %d\n", __atomic_min_fetch(&c, -7, 0), c);
  printf("%lu %lld\n", __atomic_fetch_max(&ul, 1ul << 40, 0) + ul, __atomic_min_fetch(&ll, -10ll, 0) * 2);
  auto r = __atomic_fetch_max(&g, 12, 5); auto t = __atomic_test_and_set(&flag, 0); printf("%d %d %d\n", r, t, (int)sizeof(t));
  printf("%d ", __atomic_test_and_set(&flag, 5)); printf("%d ", __atomic_test_and_set(&flag, __ATOMIC_ACQUIRE)); __atomic_clear(&flag, __ATOMIC_RELEASE); printf("%d ", flag);
  if (!__atomic_test_and_set(&bf, 0)) printf("free "); if (__atomic_test_and_set(&bf, 0)) printf("held\n"); __atomic_clear(&bf, 0);
  auto q1 = __atomic_fetch_add(&ul, 1, 0); auto q2 = __atomic_exchange_n(&c, 2, 0); auto q3 = __atomic_sub_fetch(&ll, 1, 0);   // the object's type
  printf("%d %d %d %d\n", (int)sizeof q1, (int)sizeof q2, (int)sizeof q3, (int)sizeof(__sync_fetch_and_add(&c, 1)));
  return bf;
}
