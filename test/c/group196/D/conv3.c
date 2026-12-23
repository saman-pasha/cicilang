
void f0(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { f = 18446744073709551615u; }
void f1(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { f = -9223372036854775807; }
void f2(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { f = 33554435; }
void f3(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { f = 16777219; }
void f4(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { f = 16777218; }
void f5(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { f = 1 << 30; }
void f6(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { f = (1 << 30) + 1; }
void f7(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { _Float16 x = 70000; }
void f8(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { _Float16 x = 2049; }
void f9(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { f = 2147483647 + 0; }
void f10(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { f = 'a'; }
void f11(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { (f > 16777217) ? 1 : 2; }
void f12(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { if (f > 16777217) i++; }
void f13(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { f = i ? 1 : 16777217; }
void f14(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { f = (f + 16777217) * 2; }
void f15(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { p[16777217] = 1; }
void f16(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { f = -(16777217); }
void f17(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { i = f + 16777217; }
void f18(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { 1.0f + 16777217; }
void f19(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { 1.0 + 16777217; }
void f20(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { f += i ? 16777217 : 1; }
void f21(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { f -= 16777217; }
void f22(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { f *= 16777217; }
void f23(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { f <= 16777217 && i; }
void f24(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { return 16777217; }
