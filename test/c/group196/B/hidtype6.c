#include <stdio.h>
typedef int T; typedef long U;
static int q(int a) { return a * 2; }
static int g(void) { int q(int T); T y = 1; T *p = &y; return q(y) + *p + (int)sizeof(T *); }
static int g2(void) { int (*fp)(int T, long U) = 0; T y = 1; U z = 2; return y + (int)z + (fp != 0); }
static int g3(void) { struct S { int T; long U; } s = { 1, 2 }; T a = s.T; U b = s.U; return a + (int)b; }
static int g4(void) { extern int puts(const char *U); U b = 3; return (int)b; }
static int g5(void) { typedef int F(int T); F q; T a = 3; return q(a); }
static int g6(void) { { int T = 1, U = 2; (void)T; (void)U; } T a = 3; U b = 4; return a + (int)b; }
static int g7(void) { int r = 0; for (int T = 0; T < 2; T++) r += T; T a = r; if (r) { int U = 3; r += U; } U z = 1; return a + (int)z; }
static int g8(void) { int k = sizeof(int (*)(int T)); T a = k; return a > 0; }
static int g9(int (*cb)(int T)) { T a = cb(2); T b; b = a; return b; }
int main(void) { printf("%d %d %d %d %d %d %d %d %d\n", g(), g2(), g3(), g4(), g5(), g6(), g7(), g8(), g9(q)); return 0; }
