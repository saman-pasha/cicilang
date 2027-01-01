#include <cstdio>
struct A { int v; A() : v(7) {} A(int k) : v(k) {} };
struct B : A { using A::A; B() = default; };
struct C : B { using B::B; int w = 3; };
struct P { int k = 4; P() = default; P(int a) : k(a) {} };
struct Q : P { using P::P; int z = 5; };
struct Qv : Q { using Q::Q; };
struct Hd { Q q; C c; Qv v; };
int main() { B b; C c; C c1(9); Q q; Q q1(8); Hd h; Qv v; Qv *p = new Qv; Qv a[2];
    printf("%d %d %d %d %d\n", b.v, c.v, c.w, c1.v, c1.w);
    printf("%d %d %d %d %d %d %d %d %d\n", q.k, q.z, q1.k, q1.z, h.q.k, h.c.v, h.v.k, v.z, p->k + a[1].z); delete p; }
