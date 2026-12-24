// complex values by their elements, literals past 60 bits, and GNU's complex integers compared with themselves (1.6.214)
#include <limits.h>
int f(double _Complex z, float _Complex w, int _Complex k) {
  unsigned long e = ULONG_MAX;
  w = z; z = w; z = k;
  int _Complex b = z;
  long m = LONG_MAX; unsigned long long q = LLONG_MAX; int i = 9223372036854775807;
  return (k != k) + (z != z) + (b == b) + (int)e + (int)m + (int)q + i;
}
