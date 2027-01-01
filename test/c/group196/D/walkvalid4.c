#include <stdint.h>
int f(int n) {
  int k = (int) sizeof n * 10 + (int) (n / 3);
  uint8_t z = (uint8_t) n;
  printf("%d", _Generic(n, int: 1, default: 2));
  return n +;
}
