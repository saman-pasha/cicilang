#include <cstdio>
constexpr int f(int a) { return a + 1; }
typedef int A[f(2)]; A ga;
int main() { typedef struct { int a[f(2)]; } T1; struct { int a[f(3)]; } l1; T1 t; t.a[2] = 1; l1.a[3] = 2; typedef int B[f(4)]; B b; b[4] = 3;
  struct M { struct { char c[f(6)]; } u; } m; m.u.c[6] = 9; auto p = new int[f(5)]; p[5] = 1; printf("%d %d %d %d %d %d\n", (int) sizeof ga, (int) sizeof(T1), (int) sizeof l1, (int) sizeof b, (int) sizeof(M), p[5] + t.a[2] + l1.a[3] + b[4] + m.u.c[6]); delete [] p; }
