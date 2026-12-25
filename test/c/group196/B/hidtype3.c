#include <stdio.h>
typedef int T;
typedef struct { int a[8]; } R;
static int f(int x) { int T = 30; return (T) + x; }
static int g(int x) { int T = 30; return (T) - x; }
static int h(int *x) { int T = 30; return (T) * *x; }
static int k(int T, int y) { return (T) & y; }
static int m(void) { int T = 3; return sizeof(T) + 1; }
static int n(void) { char R = 3; return (int)sizeof(R); }
static int o(int y) { int T = 7; T * y; int z = T * y; { typedef long T; z += sizeof(T); } return z + (T) + 1; }
static int p(int y) { { int T = 9; y += (T) + 1; } return (T) + y; }
static int q(void) { int s = 0; for (int T = 0; T < 3; T++) s += (T) + 1; return s + (T) + 5; }
static int r(void) { extern int T; return 0; }
enum { E1 }; 
static int s(void) { enum { T = 4, U }; return (T) + 5; }
static int t(int (*T)(int)) { return (T)(5); }
static int id(int v) { return v * 2; }
static int u(void) { int T[4] = {1,2,3,4}; return (T)[2] + sizeof T; }
int main(void) { int x = 5;
  printf("%d %d %d %d %d %d\n", f(5), g(5), h(&x), k(12, 6), m(), n());
  printf("%d %d %d %d %d %d %d\n", o(2), p(1), q(), r(), s(), t(id), u()); return 0; }
