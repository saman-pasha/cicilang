// a bound that divides by a constant zero, and arrays of functions among a record's members
int a[1 / 0], a1[2];
int b[3][2 % 0], *c[1 / 0];
int (*d)[4 / 0];
struct S { int b[1 / 0]; int c; };
struct S1 { struct { int z[2][1 % 0]; } u; };
union U { int f[2](int); }; union U1 { int (*g[2])(int); int i[2][2](char); };
typedef int F(void); struct T { F a[2]; }; struct T1 { F *b[2]; };
int f0(void) { int d[1 / 0]; static int e[1 / 0]; (void)d; return 0; }
int f1(void) { struct L { int m[2 % 0]; }; struct L1 { F n[1]; }; extern int e[1 / 0]; return 0; }
enum { A = 0 && 1 / 0, B = 1 || 1 / 0, C = 1 || (0 && 2 % 0) }; int ok[1 || 1 / 0]; _Static_assert(!(0 && 1 / 0) && B && C, "x");
typedef int G[1 / 0]; extern int n; int h[n && 1 / 0];
int f2(int n) { switch (n) { case 0 && 1 % 0: return A; case 1 || 1 / 0: return B; } int v[n / 0]; return sizeof v > 0; }
