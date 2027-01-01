#include <cstdio>
struct S { int a; S(int x) : a(x) { printf("m%d ", x); } S() : a(7) { printf("z "); } ~S() { printf("d%d ", a); } }; int h() { static int k = 0; return ++k; }
struct R { S s; int k; }; struct R2 { int k; S s = 40; int z = 5; };
R rs[2] = { { .s = S(1), .k = 2 }, { .s = 3, .k = 4 } }; S d[3] = { [0] = S(11), [1] = S(12), [2] = 15 }; S e[3] = { 21 }; R one = { .s = 31, .k = h() }; R2 r2[2] = { { .k = 1 }, { .k = h(), .z = 6 } }; R rr[2][2] = { { { S(41), 1 }, { 42, 2 } }, { { 43, h() } , { 44, 4 } } };
int v = 1; struct A { int &r; int k; }; struct B { A a; const int &c; }; A x{v, 2}; A arr[2] = { {v, 1}, {v, h()} }; B b = { {v, 3}, v }; static A s = {v, 4}; const int &cr = v; struct C { int *p; A a; } c2 = {&v, {v, h()}};
int main() { printf("\n%d %d %d %d | %d %d %d | %d %d\n", rs[0].s.a, rs[0].k, rs[1].s.a, rs[1].k, d[0].a, d[1].a, d[2].a, e[0].a, e[2].a); printf("%d %d | %d %d %d %d %d | %d %d %d\n", one.s.a, one.k, r2[0].k, r2[0].s.a, r2[0].z, r2[1].k, r2[1].z, rr[0][1].s.a, rr[1][0].k, rr[1][1].s.a);
  x.r = 7; arr[1].r++; b.a.r++; printf("%d %d %d %d %d %d\n", v, b.c, s.r, arr[0].k, arr[1].k, c2.a.k); *c2.p = 1; printf("%d %d\n", c2.a.r, cr); }
