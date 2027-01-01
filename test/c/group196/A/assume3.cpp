/* which operand of an assumption has an effect in C++ (1.6.218, ir_assume_effects/1) */
#include <string.h>
#include <stdlib.h>
#include <math.h>
#define AS(e) __builtin_assume(e)
int f(int x, const char *s) {
  __builtin_assume(__builtin_expect(x > 0, 1));
  __builtin_assume(abs(x) > 0);
  AS(strlen(s) > 0);
  AS(isnan((double)x) == 0);
  __builtin_assume(abs(x++) > 0);
  AS(strchr(s, 'a') != 0);
  __builtin_assume(fabs(x) > 0); __builtin_assume(sqrt(x) > 0);
  __builtin_assume(rand() > 0); AS(rand());
  AS((x > 1 && rand()));
  __builtin_assume(({ int y = x; y > 0; }));
  __builtin_assume(*(volatile int *)&x > 0);
  return x;
}
int main(void) { return f(1, "a") - 2; }
