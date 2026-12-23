#include <stdio.h>
typedef struct { long a, b, c; } B3; typedef struct { long a, b; } B2; typedef struct { float x, y; } F2;
static B3 s3(int n, B3 b); static B3 t3(int n, B3 b) { if (n == 0) return b; b.a++; [[clang::musttail]] return s3(n - 1, b); }
static B3 s3(int n, B3 b) { if (n == 0) return b; b.b += b.a; [[clang::musttail]] return t3(n - 1, b); }
static B2 s2(int n, B2 b) { if (n == 0) return b; b.b += n; __attribute__((musttail)) return s2(n - 1, b); }
static F2 f2(int n, F2 b) { if (n == 0) return b; b.y += 1; [[clang::musttail]] return f2(n - 1, b); }
static _Bool bo(int n, _Bool b) { if (n == 0) return b; [[clang::musttail]] return bo(n - 1, !b); }
static signed char ch(int n, signed char b) { if (n == 0) return b; [[clang::musttail]] return (ch(n - 1, b + 1)); }
static void vo(int n, long *p) { if (n == 0) return; ++*p; [[clang::musttail]] return vo(n - 1, p); }
static int (*fp)(int, int); static int fi(int n, int k) { if (n == 0) return k; [[clang::musttail]] return fp(n - 1, k + 1); }
static double many(int n, double a, double b, long c, long d, long e, long f, long g, long h, double i) { if (n == 0) return a + b + c + d + e + f + g + h + i; [[clang::musttail]] return many(n - 1, b, a + 1, d, c, f, e, h, g, i); }
int main(void) { fp = fi; long v = 0; vo(3000000, &v); B3 r = t3(3000001, (B3){1, 2, 3}); B2 q = s2(3000000, (B2){1, 2}); F2 w = f2(3000000, (F2){1, 2});
    printf("%ld %ld %ld %ld %ld %g %g %d %d %ld %d %g\n", r.a, r.b, r.c, q.a, q.b, w.x, w.y, bo(3000001, 1), ch(3000005, 0), v, fi(3000000, 1), many(2000001, 1, 2, 3, 4, 5, 6, 7, 8, 9)); return 0; }
