/* the same in C++, and a list that the run time makes (1.6.196) */
int t[] = { (1, 2),
  3 && 4, 5 };
struct R { int a; double d; int b[2]; } r = { (1, 2), 1.5, { (3, 4),
  1 || 2 } };
struct R rs[] = { { .a = (1, 2) }, { 1, 2.0, { 1 << 2 + 1 } } };
int f(void) { static int u[] = { (1, 2), 3 && 4 }; int v[] = { (1, 2), 3 && 4 }; return u[0] + v[0]; }
double d[] = { (1.5, 2.5), 1 << 1 + 1 };
int h();
int rt[] = { (1, 2), h(), 3 && 4 };
struct M { int a[2] = { (1, 2), 3 }; } m;
#include "initsys/sysl.h"
#include <sysl2.h>
int q = sysl[0] + sysl2[0];
