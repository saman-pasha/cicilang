int g1, g2; enum { EE }; int fn(void); typedef int TT; static int g3;
int s1(int g1, int fn, int EE, int TT) { return g1 + fn + EE + TT; }
int s2(int a) { int a2 = a; for (int a = 0; a < 2; a++) { int a = 1; a2 += a; } { typedef int a; enum { a2x, g2 }; a q = 1; int fn = 2; a2 += q + fn; } { extern int g3; int g2 = g3; static int a3; { int a3 = g2; a2 += a3; } a2 += a3; } return a2; }
int s3(int n) { int k = ({ int n = 2; n; }); int k2 = n, k3 = ({ int k2 = 1; k2; }); struct S { int n; } s = { 1 }; return k + k2 + k3 + s.n; }
