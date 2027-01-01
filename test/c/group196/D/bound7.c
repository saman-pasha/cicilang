#include <stddef.h>
#include <limits.h>
enum { A = 3, B = A + 1 };
struct S { char c[A]; int b; char d[offsetof(struct S0 { char q; int r; }, r)]; char e[sizeof(((struct S0 *)0)->r) + B]; unsigned f : A, g : sizeof(int); char h[CHAR_BIT * sizeof(long)]; };
struct T { struct T *n; struct S s[2]; char u[sizeof(struct S) + offsetof(struct S, b)]; int (*fp[B])(int x[A]); };
#define N 4
struct U { int v[N][N * 2]; int w[(int)sizeof(struct T *)]; int x[_Generic(1, int: 2, default: 3)]; int y[1 ? A : B]; int z[__builtin_offsetof(struct S, d) > 1 ? 2 : 3]; };
const int cn = 5; int g1[A], g2[sizeof(g1)], g3[sizeof g1 / sizeof g1[0]]; extern int g4[]; int g4[B]; typedef int R[A]; R r1, r2[2];
int k(int *a, int n) { struct L { int q[N];  } l; enum { Z = 2 }; struct M { int z[Z]; } m; int v[n]; struct P { int o[sizeof(n)]; } p; return sizeof l + sizeof p + (int)sizeof v; }
int main(void) { return k(g4, 2) + (int)sizeof(struct U) + (int)sizeof(struct T) == 0; }
