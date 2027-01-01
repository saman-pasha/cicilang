// a constant evaluation's steps are of their place's type (1.6.196): an unsigned int's ++ past its end was 4294967296
extern "C" int printf(const char *, ...);
constexpr unsigned a() { unsigned x = 4294967295u; ++x; return x == 0 ? 1 : 2; }
constexpr int b() { unsigned char c = 255; c++; return c == 0 ? 1 : 2; }
constexpr int c() { unsigned x = 0; x--; return x == 4294967295u ? 1 : 2; }
constexpr int d() { short s = 32767; s++; return s; }
constexpr int e() { signed char s = -128; --s; return s; }
constexpr long f() { unsigned long x = 0; x--; return x == 18446744073709551615ul; }
constexpr int g() { unsigned x = 5; x -= 6; return x > 5; }
constexpr int h() { unsigned char x = 200; x += 100; x <<= 1; return x; }
constexpr int k() { unsigned short a[2] = {65535, 1}; a[0]++; ++a[1]; return a[0] * 10 + a[1]; }
constexpr int r1 = a(), r2 = b(), r3 = c(), r4 = d(), r5 = e(), r7 = g(), r8 = h(), r9 = k(); constexpr long r6 = f();
int main() { printf("%d %d %d %d %d %ld %d %d %d\n", r1, r2, r3, r4, r5, r6, r7, r8, r9); }
