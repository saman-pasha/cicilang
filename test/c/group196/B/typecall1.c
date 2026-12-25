// C++'s functional cast in C: a type's name that is called (1.6.214)
#include <stdint.h>
typedef struct { int x, y; } P; typedef int T;
int puts(const char *);
int f(int n, double d) {
  uint8_t b = uint8_t(d);
  int k = T(bad) + T(d);
  P p = P(1, 2);
  while (T(n)) n--;
  for (int i = T(0); i < T(n); i++) puts("x");
  switch (T(n)) { case 1: break; }
  int a[] = { T(1), 2 };
  { int T(int); k = T(3); }
  { int (*T)(int) = 0; k = T(3); }
  return a[0] + b + k + p.x;
}
void g(int, T);
int f2(int n) {
  g(T(n), bad);
  n = T(3) + bad;
  return T(n) * 2;
}
T gx = T(3);
