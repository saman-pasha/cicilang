/* the static locals of C's inline definitions (1.6.214) */
#include "inlinestatic1.h"
typedef const int cint;
inline int a(int k) {
  static cint t[2][2] = { { 1 } };
  static volatile const int v = 1;
  static struct { int x; } s;
  static int *const p = 0;
  static const int *q;
  static int
    u;
  return t[0][0] + v + s.x + !p + !q + u + k;
}
int main(void) { return a(1) + h1(2) + h2(3); }
static int s1;
static int sf(void);
static const int sc = 4;
inline int il(void) {
  static int q;
  static const int c = 3;
  static int a[2], *p;
  return s1 + q + c + a[0] + (p != 0) + sf() + sc;
}
static inline int il2(void) { static int q; return q; }
extern inline int il3(void) { static int q; return q; }
inline int il4(void) {
  static int a[3];
  {
    static int in = 5;
    a[0] += in++;
  }
  extern int e;
  return a[0] + e;
}
int il4(void);
int il5(void);
inline int il5(void) { static int w; return ++w; }
inline __attribute__((gnu_inline)) int il6(void) { static int w; return ++w; }
inline __attribute__((always_inline)) int il8(void) { static int w; return ++w; }
inline int il9(void);
int il9(void) { static int w; return ++w; }
inline int il10(void) { static const char *names[] = { "a" }; static const char *const n2[] = { "a" }; static _Thread_local int t; return !names[0] + !n2[0] + t; }
static int sf(void) { return 1; }
