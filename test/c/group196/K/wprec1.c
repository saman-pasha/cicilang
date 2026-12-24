#include <assert.h>
#define OR(a, b) (a || b)
int f(int a, int b, int c) {
  int r = a && b || c; r += a || b && c; r += (a && b) || c; r += a && 1 || b; r += a && "x" || b; r += 0 && b || c;
  r += a & b ^ c; r += a & b | c; r += a ^ b | c; r += (a & b) | c; r += a | b & c; r += a & b & c;
  if (a && b ||
      b && c)
    r++;
  r += a == 1 && b == 2 || c == 3 && a; r += OR(a && b, c); assert(a && b || c);
  return a & b == c || (r << 1 + 2) > 1;
}
