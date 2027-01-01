#include <stdio.h>
static const char *const names[] = { "num", "+", }; static const int n3[2] = { 1, 2 }; struct { const int a = 1; const char *const p = 0; } s; const double cd = 1; typedef const int CI; CI ci = 1;
struct Q { int z; }; const Q cq = { 1 }; typedef int *const PC; PC pc = 0;
void f1(int i, const int k, const int *q, const int &r) { printf("%d %s\n", names[0], names[1][0]); printf("%s %d %s %d", n3[1], s.p, s.a, cd); printf("%s %s %s", k, *q, q[1]); printf("%s %s %s %d", r, ci, n3, pc); }
enum e { A, B }; void f2(const enum e x, enum e *y, const char *const *z) { printf("%s %s %d %d", x, *y, *z, z[1]); printf("%d %d", names[A], names[x]); }
