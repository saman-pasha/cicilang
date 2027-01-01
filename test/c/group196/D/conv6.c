
void f0(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { if (1.5) i++; }
void f1(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { if (i ? 1.5 : 0) i++; }
void f2(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { if (!1.5) i++; }
void f3(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { j = !1.5; }
void f4(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { j = 1.5 || i; }
void f5(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { j = i && 0.5; }
void f6(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { j = 0.5 && 0.25; }
void f7(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { while (0.3) i++; }
void f8(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { do i++; while (0.3); }
void f9(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { for (; 0.3; ) i++; }
void f10(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { j = 2.5 ? 1 : 2; }
void f11(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { j = (i, 2.5) ? 1 : 2; }
void f12(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { j = 1.5f ? 1 : 2; }
void f13(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { j = 1.5L ? 1 : 2; }
void f14(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { j = 1.0 ? 1 : 2; }
void f15(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { j = 0.0 ? 1 : 2; }
void f16(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { j = -1.5 ? 1 : 2; }
void f17(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { j = 1.5 * 2 ? 1 : 2; }
void f18(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { j = !(1.5 * 2); }
void f19(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { if (d) i++; }
void f20(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { j = !(i ? 1.5 : 0); }
void f21(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { j = (1.5) || i; }
void f22(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { j = (_Bool)1.5; }
void f23(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { if ((1.5)) i++; }
void f24(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { if (1.5 && i) i++; }
void f25(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { if ('a') i++; }
void f26(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { if (i ? 2.5 : d) i++; }
void f27(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { j = !!1.5; }
void f28(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { j = sizeof(!1.5); }
void f29(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { if (1.5 > 1) i++; }
void f30(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { return (void)!1.5; }
void f31(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { if ((d, 1.5)) i++; }
void f32(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { if (d = 1.5) i++; }
