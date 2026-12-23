#define _Bool bool
void g(bool, int); bool h();
void f0(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { bool x = i ? 1 : 2; }
void f1(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { bool x = 1 << 3; }
void f2(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { bool x = i ? 3 : 4; }
void f3(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { if (i ? 1 : 2) i++; }
void f4(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { if (1 << 3) i++; }
void f5(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { if (i << 3) i++; }
void f6(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { j = !(1 << 3); }
void f7(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { bool x = i ? 0 : 1; }
void f8(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { bool x; x = i ? 1 : 2; }
void f9(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { bool x; x = 1 << 3; }
void f10(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { j = (1 << 3) && i; }
void f11(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { j = (i ? 3 : 4) || i; }
void f12(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { g(i ? 1 : 2, 0); }
void f13(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { g(1 << 3, 0); }
void f14(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { if (0 << 3) i++; }
void f15(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { bool x = i ? 2 : j; }
void f17(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { j = (i < j) < 0; }
void f18(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { j = (i < j) == 1; }
void f19(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { j = (i < j) > 1; }
void f20(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { j = (i < j) >= 0; }
void f21(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { j = b > 1; }
void f22(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { j = b < 0; }
void f23(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { j = b == 2; }
void f24(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { j = b >= 1; }
void f25(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { j = b <= 0; }
void f26(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { j = b > 0; }
void f27(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { j = b != 0; }
void f28(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { j = 1 < b; }
void f29(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { j = !i == 2; }
void f30(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { j = (i && j) > 1; }
void f31(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { j = (bool)i > 1; }
void f32(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { j = b > true; }
void f33(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { j = b < false; }
void f34(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { j = h() > 1; }
void f35(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { bool x = i ? true : 2; }
void f36(int i, int j, unsigned u, float f, double d, char c, long l, int *p, _Bool b) { bool x = 1 ? 1 : 2; }
