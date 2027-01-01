/* abiwords.c: AN ARGUMENT'S AND A RESULT'S REGISTERS, READ BY A FUNCTION OF PLAIN WORDS (1.6.196). Each call goes through a pointer
   of another type to a function whose parameters are the registers themselves, so a record that takes a register too many, or one
   too few, or goes in memory, shows another number: alignment padding, unnamed bit-fields, empty records, _Atomic members, flexible
   array members, half-precision and over-aligned members. The cross gate runs it on Linux's aarch64, whose registers are its own. */
#include <stdio.h>
typedef struct { _Alignas(16) long a; } A16; typedef struct { _Alignas(16) double d; } AD; typedef struct { long : 64; long b; } NC; typedef struct { long : 64; double b; } ND;
typedef struct { int n; char c[]; } FL; typedef struct { _Atomic int a; int b; } AT; typedef struct { _Atomic(float) a; float b; } AF; typedef struct { } E0; typedef struct { int : 3; } EB; typedef struct { E0 e[2]; } EA;
typedef struct { _Float16 a, b, c; } H3; typedef struct __attribute__((aligned(16))) { long a, b; } S16; typedef struct { _Alignas(16) long a; long b; } F16; typedef struct { double d; } H1; typedef struct { _Float16 a[2]; } AH; typedef struct { int *p; int i; } PI; 
static long w(long a, long b, long c, long d) { return (int)a * 1000 + (int)b * 100 + (int)c * 10 + (int)d; }
static double v(double a, double b, double c, double d) { return a * 1000 + b * 100 + c * 10 + d; }
static int s(long a, long b, long c, long d, long e, long f, long g) { return (int)(g & 0xffffffff) * 10 + (int)(g >> 32) * 1000 + (int)a; }
#ifdef __aarch64__
static long pr(long a, long x, long b, long c, long d) { (void)x; (void)c; return (int)a * 100 + (int)b * 10 + (int)d; }   /* a pair of registers begins at an even one */
static long hi(long a, long b, long c, long d) { return ((unsigned long)a >> 48) * 100 + (int)(sizeof(int) * 0 + (d ? c * 10 + d : b * 10 + c)); }
static double sf(double a, double b, double c, double d) { (void)a; (void)b; (void)c; return d; }
#endif
static long rw(void) { return 7; }
static double rv(void) { return 2.5; }
static int bad;
static void is(const char *n, double got, double want) { if (got != want) { bad++; printf("%s: %g for %g\n", n, got, want); } }
#define AS(T, f) ((T)(void *)(f))
int main(void) {
  A16 a16 = { 3 }; AD ad = { 3 }; NC nc = { 4 }; ND nd = { 4 }; FL fl = { 5 }; AT at = { 5, 6 }; AF af = { 1.5f, 2 }; E0 e0 = { }; EB eb = { }; EA ea = { }; S16 s16 = { 4, 5 }; F16 f16 = { 4, 5 }; PI pi = { 0, 6 }; H3 h3 = { 4, 5, 6 }; AH ah = { { 1, 2 } };
  is("empty", AS(long (*)(E0, int, EB, int, EA, int, int), w)(e0, 1, eb, 2, ea, 3, 4), 1234);
  is("empty last", AS(long (*)(int, int, int, int, E0), w)(4, 3, 2, 1, e0), 4321);
  is("pointer and int", AS(long (*)(PI, int, int), w)(pi, 5, 4), 654);
  is("results", AS(A16 (*)(void), rw)().a, 7);
  is("results 2", AS(H1 (*)(void), rv)().d, 2.5);
#ifdef __x86_64__
  is("a16", AS(long (*)(A16, int, int, int), w)(a16, 4, 5, 6), 3456);
  is("a16 second", AS(long (*)(int, A16, int, int), w)(4, a16, 5, 6), 4356);
  is("ad", AS(double (*)(AD, double, double, double), v)(ad, 4, 5, 6), 3456);
  is("nc", AS(long (*)(NC, int, int, int), w)(nc, 5, 6, 7), 4567);
  is("nd", AS(double (*)(ND, double, double, double), v)(nd, 5, 6, 7), 4567);
  is("flexible", AS(int (*)(FL, int, int, int, int, int, int), s)(fl, 1, 2, 3, 4, 5, 6) % 1000, 51);
  is("atomic", AS(int (*)(AT, int, int, int, int, int, int), s)(at, 1, 2, 3, 4, 5, 6), 6051);
  is("atomic float", AS(int (*)(AF, int, int, int, int, int, int), s)(af, 1, 2, 3, 4, 5, 6), (int)(0x3fc00000u * 10 + 0x40000000 * 1000u + 1));
  is("aligned record", AS(long (*)(S16, int, int), w)(s16, 6, 7), 4567);
  is("ad result", AS(AD (*)(void), rv)().d, 2.5);
  is("nc result", AS(NC (*)(void), rw)().b, 7);
  is("nd result", AS(ND (*)(void), rv)().b, 2.5);
#else
  is("a16", AS(long (*)(A16, int, int), w)(a16, 5, 6) % 100, 56);
  is("a16 pair", AS(long (*)(int, A16, int), pr)(4, a16, 5), 435);
  is("ad", AS(long (*)(AD, int, int), hi)(ad, 5, 6), 0x4008 * 100 + 56);
  is("half", AS(double (*)(H3, double), sf)(h3, 7), 7);
  is("half array", AS(double (*)(AH, double, double), sf)(ah, 9, 7), 7);
  is("atomic float", AS(long (*)(AF, int, int, int), hi)(af, 5, 6, 0), 0x4000 * 100 + 56);
  is("aligned record", AS(long (*)(int, S16, int), w)(3, s16, 6), 3456);
  is("aligned member", AS(long (*)(int, F16, int), pr)(3, f16, 6), 346);
#endif
  printf("%d bad\n", bad);
  return 0; }
