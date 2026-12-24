#ifdef __linux__
#error linux
#endif
#ifndef __FreeBSD__
#error no FreeBSD
#endif
int v = __FreeBSD__; long c = __FreeBSD_cc_version; __WINT_TYPE__ w = __WINT_MAX__;
#ifdef __PIC__
#error pic
#endif
#include <stddef.h>
#include <stdarg.h>
int g; static int s; extern int e; __thread int t; int f(int a) { static int k; return a + g + s++ + e + t + k++; }
long double ld(long double x) { return x * 2; }
int va(int n, ...) { va_list a; va_start(a, n); int r = va_arg(a, int); va_end(a); return r; }
double sq(double x) { return __builtin_sqrt(x); }
struct S { long a, b, c; } h(struct S s) { return s; }
_Atomic int at; int inc(void) { return at++; }
