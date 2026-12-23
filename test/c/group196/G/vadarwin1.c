// no line of LIST runs this: built for arm64-apple-macos15 to IR by clang and by cicilang, both retargeted to aarch64-linux-gnu and run under qemu, it prints the same (1.6.196)
#include <stdarg.h>
int printf(const char *, ...);
typedef struct { int x; } S4; typedef struct { char c[3]; } S3; typedef struct { double a, b; } HD; typedef struct { float a, b, c, d; } HF; typedef struct { double a, b, c, d; } HD4; typedef struct { long a, b, c; } S24; typedef struct { _Alignas(16) int a; } A16; typedef union { double d; int i; } U; typedef float V4 __attribute__((vector_size(16))); typedef struct { V4 a, b; } HV; typedef float V8 __attribute__((vector_size(32))); typedef struct { } E0; typedef struct { _Alignas(32) int a; } A32; typedef struct { char c[17]; } S17; typedef struct { char c; } S1; typedef struct { _Float16 a; } H1; typedef float V3 __attribute__((ext_vector_type(3)));
void *memcpy(void *, const void *, unsigned long);
static unsigned long b2[256][8]; static _Alignas(64) unsigned long b[256];
void dec(const char *t, const void *p, int n) { unsigned long v = 0; if (n > 8) n = 8; memcpy(&v, p, n); unsigned long m = n == 8 ? ~0ul : (1ul << 8 * n) - 1; for (int i = 0; i < 256; i++) { if (((unsigned long)&b2[i] & m) == v) { printf("%s w%d\n", t, i); return; } if (((i + 1000) & m) == v) { printf("%s p%d\n", t, i); return; } } printf("%s ?\n", t); }
#define P(T) { T x = va_arg(ap, T); dec(#T, &x, sizeof(T)); }
void walk(va_list ap) { P(int) P(S4) P(S3) P(HD) P(HF) P(int) P(S24) P(__int128) P(int) P(A16) P(U) P(long double) P(V4) P(int) P(HV) P(HD4) P(double) P(A32) P(int) P(S17) P(S1) P(H1) P(char *) P(float _Complex) P(double _Complex) P(int) P(_BitInt(40)) P(int) P(V8) P(long long) }
int main(void) { for (int i = 0; i < 256; i++) { b[i] = (unsigned long)&b2[i]; for (int k = 0; k < 8; k++) b2[i][k] = i + 1000; } walk((va_list)b); return 0; }
