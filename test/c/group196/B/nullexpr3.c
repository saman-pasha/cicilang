#include <stdbool.h>
#define Z0 0
#define ZM (1 - 1)
enum { Z }; struct S { int *p; int a[2]; char *q[2]; };
int *g1 = 1 - 1; int *g2 = (int)0; int *g3 = '\0'; int *g4 = Z; int *g5 = false; int *g6 = (0); int *g7 = 0L; int *g8 = -0; int *g9 = +0; int *g10 = (void *)0; int *g11 = Z0; int *g12 = ZM; int *g13 = !1;
int f(int *p, const char *);
int *h(int c) { if (c) return 1 - 1; return '\0'; }
int main(void) {
  int *p = 0 * 1;
  p = '\0';
  return 0; }
int k(int *p, int c) {
  struct S s = { 1 - 1, { 1 }, { '\0', (char)0 } }; s.p = Z; f(0 * 1, false);
  const int n = 0; int *q = sizeof(int) - 4;
  int *r2 = 1 ? 0 : 0; int *r3 = _Generic(1, int: 0); 
  void (*fp)(void) = 1 - 1; void *v = (long)0; int *t = 0 == 1; int *u = 0u; int *w = 0x0; int *x = 00; int *y = 0ULL; int *z = c ? p : 1 - 1; int *z2 = c ? 1 - 1 : p;
  if (p == 1 - 1) return 1; if (p != '\0') return 2; p = p ? p : Z;
  int *yy = (int *)(1 - 1); return p == false; }
