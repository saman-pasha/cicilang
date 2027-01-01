#include <stdio.h>
#include <stdlib.h>
struct A { int x; A(int x) : x(x) {} ~A() { x = 0; } virtual int f() { return x; } }; struct P { int a, b; };
static int k1(int n) { { A a(n); A &b = a; n += b.f(); } { P p{1, 2}; auto &[a, b] = p; a += b; n += p.a; } { A *a = new A(n); A *b = a; n += b->x; delete b; } return n; }
static int k2(int n) { auto g = [n](int k) { { int t[2] = {k, n}; k += t[1]; } { int *t = new int(k); int *q = t; k += *q; delete q; } return k; }; { int *t = (int *)malloc(4); *t = 4; int *q = t; n += *q; free(q); } return g(n) + g(1); }
template <class T> T k3(T n) { { T t = n; T &q = t; q += 1; n += t; } { T *t = new T(n); T *q = t; n += *q; delete q; } return n; }
static int k4(int n) { try { int t[2] = {1, 2}; if (n > t[1]) throw n; n += t[0]; } catch (int t) { n -= t; } int *t = new int[2]; t[0] = 3; int *q = t; n += *q; delete[] q; return n; }
static int k5(int n) { { int t = n; n += t; } { int *t = new int(4); int *u = t; try { if (n) throw n; } catch (int t) { n -= t; n += *u; } delete u; } return n; }
int main() { printf("%d ",k5(3)); printf("%d %d %d %ld %d %d\n", k1(3), k2(2), k3(4), k3(5L), k4(1), k4(9)); }
