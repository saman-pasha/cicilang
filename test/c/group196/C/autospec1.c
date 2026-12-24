#include <stdio.h>
typedef struct { int a, b; } P; enum E { X = 3 };
P mk(void) { return (P){ 1, 2 }; }
#define SHOW(x) printf("%d %zu\n", _Generic(&(x), int *: 1, const int *: 2, double *: 3, const double *: 4, char **: 5, const char **: 6, P *: 7, unsigned long *: 8, long *: 9, float *: 10, default: 0), sizeof(x))
static const __auto_type gd = 2.5; __auto_type volatile gv = 'a'; const __auto_type gs = "abc";
int main(void) {
  double arr[3] = { 1, 2, 3 }; static const __auto_type z = 7UL; __auto_type const pc = arr; __auto_type _Alignas(32) al = 1;
  const __auto_type p = mk(); __auto_type __attribute__((aligned(64))) q = 1.5f; const __auto_type e = X;
  SHOW(gd); SHOW(gs); SHOW(z); SHOW(al); SHOW(p); SHOW(q); SHOW(pc[0]);
  printf("%d %d %d\n", (int)((unsigned long)&al % 32), (int)((unsigned long)&q % 64), p.b + e + gv);
  for (__auto_type i = 0.5; i < 2; i += 0.5) printf("%g ", i);
  __auto_type a = 1, b = 2; printf("%d\n", a + b); { static __auto_type n = 5; n++; printf("%d\n", n); }
  return 0;
}
