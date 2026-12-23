#ifndef __x86_64__
int main(void) { return 0; }
#else
#include <stdio.h>
#include <stdarg.h>
typedef struct { int a; } S4; typedef struct { long a, b; } S16; typedef struct { char c[3]; } S3; typedef struct { double d; } SD; typedef struct { float a, b; } SF;
__attribute__((ms_abi)) S4 m1(S4 a, S16 b, S3 c, SD d, SF e, _Bool f, char g, long double h, __int128 i) { b.a = 9; a.a += b.b + c.c[1] + d.d + e.b + f + g + (int)h + (int)i; return a; }
__attribute__((ms_abi)) S16 m2(int x) { S16 s = {x, 2}; return s; }
__attribute__((ms_abi)) S3 m3(void) { S3 s = {{1, 2, 3}}; return s; }
__attribute__((ms_abi)) SD m4(void) { SD s = {1.5}; return s; }
__attribute__((ms_abi)) __int128 m5(__int128 x) { return x + 1; }
__attribute__((ms_abi)) _Complex double m9(_Complex double x, _Complex float y) { return x + y; }
__attribute__((ms_abi)) int mv(int a, ...) { __builtin_ms_va_list ap, bp; __builtin_ms_va_start(ap, a); __builtin_ms_va_copy(bp, ap); int r = __builtin_va_arg(ap, int); long l = __builtin_va_arg(ap, long); S16 s = __builtin_va_arg(ap, S16); double d = __builtin_va_arg(ap, double); d += __builtin_va_arg(ap, double); S4 q = __builtin_va_arg(ap, S4); r += __builtin_va_arg(bp, int); __builtin_ms_va_end(ap); __builtin_ms_va_end(bp); return r + l + s.a + s.b + d + q.a; }
__attribute__((regcall)) long rc(long a, S4 b, S16 c, _Bool d) { return a - b.a - c.b - d; }
[[clang::vectorcall]] S16 vc2(double d) { S16 s = {(int)d, 2}; return s; }
int pm(int a, S16 b) __attribute__((preserve_most)); int pm(int a, S16 b) { return a - b.b; }
__attribute__((swiftcall)) int sw(int a) { return a + 5; } __attribute__((preserve_none)) int pn(int a) { return a - 5; }
typedef int (__attribute__((ms_abi)) *MT)(int); __attribute__((ms_abi)) int mt(int x) { return x * 3; }
int (__attribute__((ms_abi)) *mp)(int) = mt; int (*mq)(int) __attribute__((ms_abi)) = mt;
static __attribute__((ms_abi)) int rec(int n, int m) { return n ? rec(n - 1, m + n) : m; }
struct O { MT f; int (__attribute__((ms_abi)) *g)(int); };
extern long g(long a, long b, double c, long d, long e) __attribute__((ms_abi));
#ifdef __ELF__
__asm__(".globl g\ng: mov %rcx, %rax\nadd %r9, %rax\nadd 40(%rsp), %rax\nret");
#else
__asm__(".globl _g\n_g: mov %rcx, %rax\nadd %r9, %rax\nadd 40(%rsp), %rax\nret");
#endif
extern int prc(void) __asm__("__regcall3__rc") __attribute__((weak));
int main(void) { S4 a = {1}; S16 b = {2, 3}; S3 c = {{4, 5, 6}}; SD d = {7}; SF e = {8, 9}; struct O o = {mt, mt}; MT l = mt;
    printf("%d %ld\n", m1(a, b, c, d, e, 1, 2, 3, 4).a, b.a); S16 r = m2(6); S3 t = m3(); printf("%ld %ld %d %g %d\n", r.a, r.b, t.c[2], m4().d, (int)m5(8));
    _Complex double z = m9(1.0 + 2.0i, 3.0f + 0.0fi); printf("%g %g\n", __real__ z, __imag__ z);
    printf("%d\n", mv(1, 2, 3L, b, 2.5, 1.5f, a)); printf("%ld %ld %d %d %d\n", rc(9, a, b, 1), vc2(4.5).a, pm(5, b), sw(1), pn(1));
    printf("%d %d %d %d %d %d\n", mp(1), mq(2), o.f(3), o.g(4), l(5), ((int (__attribute__((ms_abi)) *)(int))(void *)mt)(6));
    printf("%d %ld\n", rec(4, 0), g(7, 8, 9, 10, 11)); return 0; }
#endif
