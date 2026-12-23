#include <stdio.h>
#include <limits.h>
int a = -INT_MIN < 0, b = INT_MIN / -1 < 0, c = INT_MIN % -1;
int d = 0x7fffffff + 0x7fffffff == -2;
long e = LONG_MIN - 1, f = -LONG_MIN, g = LONG_MIN / -1, h = LONG_MAX * 2;
long long i = LLONG_MAX * LLONG_MAX;
short s = (short)32767 + (short)1;
int j = (short)32767 + (short)1;
unsigned k = 0u - 1, l = 4294967295u + 2;
int m = (4294967295u + 2) == 1;
int n = 65536 * 65536 + 7;
int o = 65536 * 65536 * 65536 + 7;
long p = 65536 * 65536 + 7L;
long q = (long)65536 * 65536 + 7;
int r = 1 + 2147483647 + 2147483647 + 2147483647;
char t = 'a' + 2147483647;
int u = 2147483647 - -1;
int v = 1 ? 2147483647 + 1 : 0;
int w = !(2147483647 + 1);
double x = 2147483647 + 1;
float y = 2147483647 * 2;
_Bool z = 65536 * 65536;

int main(void) {
  printf("%d %d %d %d %ld %ld %ld %ld %lld %d %d %u %u %d %d %d %ld %ld %d %d %d %d %d %g %g %d\n", a, b, c, d, e, f, g, h, i, s, j, k, l, m, n, o, p, q, r, t, u, v, w, x, y, z);
  return 0;
}
