int x1 = 2 ^ 16; int x2 = 10 ^ 5; int x3 = 2 ^ 0x10; int x4 = 0x2 ^ 16; int x5 = 3 ^ 4; int x6 = 2 ^ 31; int x7 = 2 ^ 32; int x8 = 2 ^ 64;
int h(int a) { int b = 2 ^ 8; return b + (10 ^ 3) + (2 ^ a) + (a ^ 2) + (2 ^ 0) + (2 ^ -1) + (10 ^ -2); }
#define TWO 2
#define X (2 ^ 9)
#define POW(a, b) ((a) ^ (b))
int m1 = TWO ^ 8; int m2 = X; int m3 = POW(2, 8); int m4 = 2 ^ TWO; int m5 = 10 ^ 0; int m6 = 02 ^ 8; int m7 = 2 ^ 8u; int m8 = 2u ^ 8; long m9 = 2L ^ 40; int ma = (2) ^ 8; int mb = 0b10 ^ 8;
int main(void) { return 0; }
int f2(int c) { switch (c) { case 2^4: return c ? 2 ^ 5 : 10^+2; } int v[2 ^ 3]; (void)v; /* 2 ^ 9 */ const char *s = "x = 2 ^ 9;"; (void)s; return c * 2 ^ 8; } // 2 ^ 8
#if 0
int no = 2 ^ 8;
#endif
#if (2 ^ 8) == 10
int g3 = 1 + 2 ^ 8; int g4 = 2 ^ 8 + 1; int g5 = 2 ^ 8 | 1; int g6 = 2 ^ 8 ^ 1; int g7 = 1 ^ 2 ^ 8; int g8 = 12 ^ 8; unsigned long ga = sizeof(2 ^ 7);
#endif
int g9 = 2 ^ 4294967296;
#define ID(x) x
int gb = ID(2 ^ 8); int gc = ID((2 ^ 8)); enum { EA = 2 ^ 6 };
