#include <stdio.h>
#include <string.h>
typedef unsigned long long U;
static void show(const char *n, const void *p, int w) { const unsigned char *b = p; printf("%s ", n); for (int i = w - 1; i >= 0; i--) printf("%02x", b[i]); printf("\n"); }
static U pays[] = {0, 1, 5, 7, 999999, 1000000, 123456789012345ull, 999999999999999ull, 1000000000000000ull, 0x3ffffffffffffull};
static void d32(unsigned i) { _Decimal32 x; memcpy(&x, &i, 4); float f = x; double d = x; long double l = x; show("32f", &f, 4); show("32d", &d, 8); show("32l", &l, 10); }
static void d64(U i) { _Decimal64 x; memcpy(&x, &i, 8); float f = x; double d = x; long double l = x; show("64f", &f, 4); show("64d", &d, 8); show("64l", &l, 10); }
static void d128(U h, U lo) { U w[2] = {lo, h}; _Decimal128 x; memcpy(&x, w, 16); float f = x; double d = x; long double l = x; show("128f", &f, 4); show("128d", &d, 8); show("128l", &l, 10); }
static void b32(unsigned i) { float x; memcpy(&x, &i, 4); _Decimal32 a = x; _Decimal64 b = x; _Decimal128 c = x; show("f32", &a, 4); show("f64", &b, 8); show("f128", &c, 16); }
static void b64(U i) { double x; memcpy(&x, &i, 8); _Decimal32 a = x; _Decimal64 b = x; _Decimal128 c = x; show("d32", &a, 4); show("d64", &b, 8); show("d128", &c, 16); }
static void b80(U i) { struct { U m; unsigned short e; } s = {i, 0x7fff}; long double x; memcpy(&x, &s, 10); _Decimal32 a = x; _Decimal64 b = x; _Decimal128 c = x; show("l32", &a, 4); show("l64", &b, 8); show("l128", &c, 16); }
int main(void) {
  for (int i = 0; i < 10; i++) { U p = pays[i];
    d32(0x7c000000u | (unsigned)(p & 0xfffff)); d32(0xfe000000u | (unsigned)(p & 0xfffff));
    d64(0x7c00000000000000ull | (p & 0x3ffffffffffffull)); d64(0xfe00000000000000ull | (p & 0x3ffffffffffffull));
    d128(0x7c00000000000000ull | (p >> 30), p * 0x123456789ull); d128(0xfe00000000000000ull, p);
    b32(0x7fc00000u | (unsigned)(p & 0x3fffff)); b32(0xff800001u | (unsigned)(p & 0x3fffff));
    b64(0x7ff8000000000000ull | (p & 0x7ffffffffffffull)); b64(0xfff0000000000001ull | (p << 3 & 0x7ffffffffffffull));
    b80(0xc000000000000000ull | p); b80(0x8000000000000001ull | p << 5); }
  return 0; }
