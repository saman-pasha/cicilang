#include <stddef.h>
typedef int (^B)(void);
int g0(void);
int a1(B b) {
  int x = b;
  return x;
}
int a2(B b) {
  void *p = b;
  B c = p;
  c = 0;
  c = NULL;
  _Bool t = b;
  char *q = b;
  return p && c && t && q;
}
B a3(int *p) {
  B c = p;
  c = p;
  c = 5;
  return p;
}
B a4(void) {
  B c = g0;
  c = &g0;
  return c;
}
void take(B b, int k);
void a5(B b, int *p) {
  take(p, 1);
  take(1, 2);
  take(b, b);
}
double a6(B b) {
  double d = b;
  return d;
}
int a7(B b) {
  if (b) return 1;
  if (!b) return 2;
  if (b == 0) return 3;
  if (b != NULL) return 4;
  return b ? 5 : 6;
}
int a8(B b, B c) {
  int n = b == c;
  n += b < c;
  b++;
  *b;
  b + 1;
  return n + sizeof(b) + sizeof *b;
}
int a9(B b, void (^v)(int)) {
  b = v;
  v = b;
  b(3);
  v();
  int k = v(3);
  return b == v;
}
