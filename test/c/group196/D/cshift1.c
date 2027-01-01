#include <stdio.h>
int a = 1 << -1, b = 7 >> -1, c = 1 << -40, d = 1 << 32, e = 1 << 63, f = 5 >> 32, g = -5 >> 64, h = 3 >> -31, i = 1 >> -35;
unsigned j = 1u << -1, k = 7u >> -1, l = 1u << 32, m = 7u >> 100, n = 5u << 31;
long o = 1L << -1, p = 1L << 64, q = 1L << 63, r = 7L >> -62, s = 1L << 100, t = 3L >> 99;
unsigned long u = 1ul << 64, v = 3ul >> -63;
int w = 1 << 2147483648u, x = 1 << 4294967296L, y = 1 << -4294967296L;
char ch = (char)1 << 9; short sh = (short)1 << 33; long mix = 1 << 40L; long mix2 = 1L << 40;
int main(void) {
  static int st = 1 << -1; static long sl = (1 << 40) + 1L;
  int lo = 1 << -1;
  printf("%d %d %d %d %d %d %d %d %d\n", a, b, c, d, e, f, g, h, i);
  printf("%u %u %u %u %u\n", j, k, l, m, n);
  printf("%ld %ld %ld %ld %ld %ld %lu %lu\n", o, p, q, r, s, t, u, v);
  printf("%d %d %d %d %d %ld %ld %d %ld\n", w, x, y, ch, sh, mix, mix2, st, sl);
  return lo == 77;
}
