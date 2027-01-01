int a1(); int a1(void) { return 1; }
int a2() { return 1; }
int (*a4)(); typedef int a5(); void a6(int (*cb)()); struct S { int (*m)(); };
void a7(void) { int a8(); int (*a9)(); (void)a9; }
static int a10() { return 1; }
inline int a11(void) { return 1; }
extern int a12(void); int a12(void) { return a10(); }
int
a13(void)
{ return 1; }
const char *a14(void) { return 0; }
__attribute__((noinline)) int a15(void) { return 1; }
int b1; extern int b2; int b2; static int b3; const int b4 = 1; int b5 = 2, b6; int b1; extern int b7; struct { int x; } b8;
int c1(int n) { typedef int v1[n]; int v2[n][3], v3[4][n]; v1 v4; v4[0] = 1; return sizeof v2 + sizeof v3; }
void c2(int n, int a[n], int b[n][n]);
void c3(int n) { n++; int c = 1; typedef int T; n++; int d = 2; { n++; ; int z; (void)z; } for (int q = 0; q < 2; q++) { int r = q; r++; } switch (n) { int w; case 1: w = 1; int w2 = w; (void)w2; } c += d; }
void c4(int n) { ; int c = 1; c += n; struct Q { int a; }; }
