x9 a;
int a;
int b;
x9 b;
x9 c;
double c;
x9 g1, g2; int h1 = g2;
x9 g3, g4 = 1; int h2 = g4;
x9 g5, g6; int g6;
namespace n { x9 k; int k; x9 k1, k2; int k2 = k1; int k3 = k2 + zz; }
extern x9 e; int e;
x9 f; extern int f;
struct S9 s9; int s9;
struct S2 { x9 m1; x9 *m2 = 0; x9 m3[2]; x9 &m4; int f() { return m2; } int g() { return m3; } char *h() { return m4; } char *k() { return m1; } };
int u(S2 &s) { char *q = s.m2; char *r = s.m1; return s.m3; }
