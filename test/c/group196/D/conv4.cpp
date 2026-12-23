char g1 = 1 ? 1 : 300; char g2 = 1 ? 1 : 128; int g3 = 1 ? 1 : 1.5; float g4 = 1 ? 1 : 16777217; char g5 = 1 ? 300 : 300;
void f0(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { i = 1 ? 1.5 : 2.5; }
void f1(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { c = 1 ? 128 : 300; }
void f2(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { c = 0 ? 128 : 300; }
void f3(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { c = 0 ? 300 : 128; }
void f4(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { i = 0 ? 1.5 : 2.5; }
void f5(int i, int j, unsigned u, float f, double d, char c, long l, int *p) { f = 1 ? 16777217 : 33554435; }
