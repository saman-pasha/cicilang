#include <stdio.h>
struct B { int k = 3; virtual int f() { return k; } virtual ~B() {} }; struct C { int k; virtual int f() { return k + 1; } };
struct O { int n; B a[2]; C c[2]; C d; }; struct P { C c[2]; int z; }; struct Q { B b; C c; };
int main() { O o{1, {}, {}, {}}; B *p = &o.a[1]; C *q = &o.c[1], *r = &o.d; printf("%d %d %d\n", p->f(), q->f(), r->f()); P x{}; q = &x.c[1]; printf("%d %d\n", q->f(), x.z); Q y{}; q = &y.c; p = &y.b; printf("%d %d\n", q->f(), p->f()); C a[3] = {}; q = &a[2]; printf("%d\n", q->f()); C *h = new C[2](); q = h + 1; printf("%d\n", q->f()); delete[] h; static P s; q = &s.c[1]; printf("%d\n", q->f()); O w = O(); q = &w.c[0]; printf("%d %d\n", q->f(), w.n); }
P gp; Q gq{}; O go{5}; struct Sy { Sy() { C *q = &gp.c[1]; B *p = &gq.b; C *r = &go.c[1]; printf("%d %d %d\n", q->f(), p->f(), r->f()); } } sy;
