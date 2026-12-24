/* a constant's division by zero in a function traps nowhere, as clang's builder folds it (1.6.214) */
#include <stdio.h>
struct S { int a : 4; unsigned b; };
int f(int k) { return 1 / 0 ? k : k; }
int main(void) {
  int a = 1 / 0;
  long b = 7L % 0, e = 9L / 0;
  unsigned char c = 5u / 0u;
  short h = (short)(3 / 0);
  struct S s = { 1, 9 };
  s.a = 1 / 0;
  s.b += 3;
  a = 2;
  b = a ? 3 : 4 / 0;
  switch (a) { case 2: puts("two"); }
  _Bool q = 1 / 0;
  (void)(3 / 0); (void)e; (void)c; (void)h; (void)q; (void)f;
  printf("%ld %u\n", b, s.b);
  return 0;
}
