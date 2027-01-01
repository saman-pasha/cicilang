#include <cstdio>
union U { int i; float f; }; typedef union U UT; union U a = {.f = 2.5f}; union U b = {.i = 3}; UT c = {.f = 1.5f}; struct S { int k; union U u; } s = {1, {.f = 3.5f}}; static const union U d = {.f = 4.5f};
int main(void) { printf("%g %d %g %g %g\n", a.f, b.i, c.f, s.u.f, d.f); return 0; }
