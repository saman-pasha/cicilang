#include <stdio.h>
#include "overl.h"
#define OV __attribute__((overloadable))
[[clang::overloadable]] int ext(int a) { return a; } OV int ext(char *p) { printf("%s\n", __func__); return 5; }
OV int sq(int a) { return a * a; } OV long sq(long a) { return a * a; }
OV int one(int a) { return a + 1; }
typedef int (*FP)(int);
_Static_assert(sizeof(sq(1L)) == 8, "x");
int main(void) { int (*p)(int) = one; FP q = &one; printf("%d %d %d %d\n", hh(1), hh(1.5), p(1), q(2)); printf("%d %d\n", ext(3), ext("a"));
  int (*p1)(int) = sq; long (*p2)(long) = sq; p1 = sq; q = (FP)one; printf("%d %ld\n", p1(3), p2(4)); { int (*sq)(int) = one; printf("%d\n", sq(9)); }
  printf("%d\n", _Generic(sq(2L), long: 1, int: 2)); return 0; }
