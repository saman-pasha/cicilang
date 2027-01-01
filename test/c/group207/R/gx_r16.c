int printf(const char *, ...);
unsigned long long a1 = -0x1dc35c7f65718ddc;
long a2 = -0x1dc35c7f65718ddc;
unsigned long a3 = -2305843009213693952;
unsigned long a4 = -0x7fffffffffffffffl;
volatile unsigned long long a5 = -0x7fffffffffffffffl;
unsigned long a6 = -1152921504606846976, a7 = -576460752303423488, a8 = -1152921504606846977;
unsigned a9 = -0x7fffffffffffffffl;
unsigned char a10 = -0x7fffffffffffffffl;
unsigned long b1[2] = {-0x7fffffffffffffffl, ~0x7ffffffffffffff0l};
struct S { unsigned long x : 63; unsigned long y; unsigned long long z : 40; } b2 = {-0x7fffffffffffffffl, -0x7fffffffffffffffl - 1, -0x7fffffffffffffffl};
unsigned long b3 = ~0x7ffffffffffffff0l, b4 = -0x7fffffffffffffffl - 1, b5 = -0x7ffffffffffffffl * 8;
union U { unsigned long u; long l; } b6 = {-0x6fffffffffffffffl};
int main(void) { static unsigned long s1 = -0x7fffffffffffffffl; static long s2 = -0x7fffffffffffffffl;
  printf("%llx %lx %lx %lx %llx %lx %lx %lx %x %x\n", a1, a2, a3, a4, a5, a6, a7, a8, a9, a10);
  printf("%lx %lx %lx %lx %llx %lx %lx %lx %lx %lx %lx\n", b1[0], b1[1], (unsigned long)b2.x, b2.y, (unsigned long long)b2.z, b3, b4, b5, b6.u, s1, s2); return 0; }
