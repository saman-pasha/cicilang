#include <cstdio>
struct K { int a; long b; float f; }; struct D { char c; K k; int x[2]; }; int f(K k) { return k.a + k.b; } const int ten = 10;
int main() { K z = {.a = 3, .b = 1}; K y{.a = 'c', .f = 1}; D v = {.c = 100, .k = {.a = ten}, .x = {1, 2}}; const long lg = 7; K w = {.a = lg, .b = 2u}; D u = {.k = {1, 2}}; std::printf("%d %d %d %d %d %d\n", f({.a = 1, .b = 2}), f(K{.a = 4}), z.a + y.a, v.k.a + v.c, w.a, u.k.a); return 0; }
