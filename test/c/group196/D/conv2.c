
void f0(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { int x = i ? 1.5 : 2; }
void f1(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { int x = (i, 1.5); }
void f2(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { int x = i ? j ? 300 : 1.5 : 2.5; }
void f3(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { char x = 1 ? 1 : 300; }
void f4(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { char x = 0 ? 300 : 1; }
void f5(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { char x = i ?: 300; }
void f6(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { char x = (i, j, 300); }
void f7(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { char x = (i, 300 + 5); }
void f8(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { char x = (300, i); }
void f9(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { float x = i ? 16777217 : 1; }
void f10(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { float x = 16777217; }
void f11(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { float x = 16777217 + 0; }
void f12(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { float x = 16777216 + i; }
void f13(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { float x = (i, 16777217); }
void f14(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { float x = 16777217u; }
void f15(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { float x = 9007199254740993; }
void f16(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { double x = 9007199254740993; }
void f17(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { double x = 9007199254740993ull; }
void f18(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { float x = 0x1000001; }
void f19(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { float x = -16777217; }
void f20(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { float x = (int)16777217; }
void f21(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { float x = (float)16777217; }
void f22(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { f = 16777217; }
void f23(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { f += 16777217; }
void f24(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { f == 16777217; }
void f25(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { f < 16777217; }
void f26(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { 16777217 < f; }
void f27(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { f + 16777217; }
void f28(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { f * 16777217; }
void f29(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { f ? 16777217 : f; }
void f30(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { d = 9007199254740993 * 2; }
void f31(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { d + 9007199254740993; }
void f32(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { long double x = 9007199254740993; }
void f33(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { f = 2147483647; }
void f34(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { f = 2147483648; }
void f35(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { f = 4294967295u; }
void f36(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { f = i + 16777217; }
void f37(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { f = u & 16777217; }
void f38(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { int x[2] = { 1.5, i ? 2.5 : 3 }; }
void f39(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { _Bool x = i ? 1.5 : 0; }
void f40(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { _Bool x = i ? 300 : 0; }
void f41(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { unsigned char x = i ? -1 : 256; }
void f42(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { signed char x = i ? -129 : 128; }
void f43(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { u = i ? -1 : 2; }
void f44(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { short x = c ? 40000 : 50000; }
void f45(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { if (i ? 1.5 : 0) i++; }
void f46(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { c = i ? 300 : 1; }
void f47(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { c += i ? 300 : 1; }
void f48(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { c += 300; }
void f49(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { c += 1.5; }
void f50(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { i += 1.5; }
void f51(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { i -= 0.5; }
void f52(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { i *= 1.5; }
void f53(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { ; }
void f54(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { i = 1.5 * 2; }
void f55(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { i = f ? 1.5 : 2.5f; }
void f56(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { ; }
