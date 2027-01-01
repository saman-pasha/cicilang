#include <cstdio>
struct S { int k; int *me() { return &k; } }; struct D : S { int z; }; struct Q { int k; Q *operator&() { return nullptr; } };
int f(bool b) { int a = 3, c = 4; int *p = &(b ? a : c); *p += 1; int *q = &(a++, c); ++*q; const int *r = &(b ? a : c); int *s = &(a = 9); *s += 1; int *t = &++c; (*t)++; return a * 1000 + c * 10 + *r; }
int g(bool b) { S x{1}, y{2}; S *p = &(b ? x : y); p->k = 7; int *k = &(b ? x : y).k; ++*k; const S cs{5}; const S *cp = &(b ? cs : cs); return x.k * 100 + y.k * 10 + cp->k; }
int h(bool b) { int a[2] = {1, 2}, c[2] = {3, 4}; int *p = (b ? a : c); int (*q)[2] = &(b ? a : c); (*q)[1] = 9; p[0] = 8; return a[0] * 1000 + a[1] * 100 + c[0] * 10 + c[1]; }
int k(bool b) { D x{{1}, 2}; S y{3}; S *p = &(b ? static_cast<S &>(x) : y); p->k++; return x.k * 10 + y.k; }
int main() { printf("%d %d %d %d %d %d %d %d\n", f(true), f(false), g(true), g(false), h(true), h(false), k(true), k(false)); return 0; }
