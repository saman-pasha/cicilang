/* unknown pragmas, recursion on every path, misleading indentation, loops that change nothing of their condition (1.6.214; -Wall) */
#include <stddef.h>
const int q1(void) { return 1; }
volatile int q2(void);
const char *q3(void); char *const q4(void); static const volatile int q5(int a) { return a; }
typedef const int ci; ci q6(void); int const q7(void); const int *const q8(void); _Atomic int q9(void);
struct S { int a; }; const struct S q10(void); const void q11(void);
#pragma foo bar
#pragma GCC optimize ("O2")
#pragma omp parallel
#pragma ivdep
int r1(int a) { return r1(a) + 1; }
int r2(int a) { if (a) return r2(a - 1); return r2(a + 1); }
int r3(int a) { if (a) return 0; return r3(a + 1); }
void r4(void) { for (;;) r4(); }
int r5(int a) { return a ? r5(a - 1) : 0; }
void r6(int a) { while (a) r6(a); }
int mi(int a) {
  if (a)
    a++;
    a--;
  for (; a < 3; a++)
    a++;
    q5(a);
  if (a) a = 1; else
    a = 2;
    a = 3;
  while (a--)
    ;
    q5(a);
  return a; }
int lp(int n, int m) { int i, j = 0; for (i = 0; i < n; ) m++; for (i = 0; i < n; m++) { j++; } for (i = 0; i < n; i++) i++; for (; n != m;) { q1(); } while (n < m) j++; do j++; while (n); for (i = 0; i < 10; i++) { j++; continue; i++; } for (i = 0; i < n; j++) m++; return j + i; }
void np(char *p) { int d = p - (char *)0; (void)d; (void)((void (*)(int))np); }
int lp2(int n) { static int s; volatile int v = 0; int w = 0, *p = &w;
  for (int i = 0; i < n; ) { if (n) break; }
  for (int i = 0; i < 3;) return 1;
  for (; s < n;) ;
  for (; v < n;) ;
  for (; n > 3;) ;
  for (; w < *p;) ;
  for (int k = 0, m = 1, o = 2, q = 3; k + m < o + q;) ;
  for (int k = 0, m = 1; !k && -m;) lp2(k);
  for (int k = 0; k < n;) { for (;;) { p++; } }
  return 0; }
