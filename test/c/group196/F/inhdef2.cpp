#include <cstdio>
#include <new>
#include <cstring>
struct A { int v; A() : v(7) {} A(int k) : v(k) {} };
struct B : A { using A::A; int w; };
struct S { long a; S() = default; S(long k) : a(k) {} };
struct T : S { using S::S; long b; };
template <class X> struct U : S { using S::S; X b; };
struct R0 { int k; template <class Z> R0(Z z) : k(z) {} R0() : k(1) {} };
struct R : R0 { using R0::R0; int m = 2; };
struct D3 : A { using A::A; D3(const char *) : A(1) {} };
struct Def { int k; Def(int a = 6) : k(a) {} };
struct E : Def { using Def::Def; int j = 1; };
struct E2 : Def { using Def::Def; int j = 1; E2(const char *) {} };
int main() {
    alignas(16) char buf[64];
    memset(buf, 1, 64); B *b = new (buf) B(); printf("%d %d\n", b->v, b->w);
    memset(buf, 1, 64); B *b2 = new (buf) B{}; printf("%d %d\n", b2->v, b2->w);
    memset(buf, 1, 64); T *t = new (buf) T(); printf("%ld %ld\n", t->a, t->b);
    memset(buf, 1, 64); U<int> *u = new (buf) U<int>(); printf("%ld %d\n", u->a, u->b);
    R r; R r2(5); D3 d; D3 d2("x"); E e; E e1(3); E2 e2; E2 e3(9); E2 e4("s");
    printf("%d %d %d %d %d %d\n", r.k, r.m, r2.k, r2.m, d.v, d2.v);
    printf("%d %d %d %d %d %d %d\n", e.k, e.j, e1.k, e2.k, e2.j, e3.k, e4.k);
    B g = B(); B h = {}; T tt{}; T ta[3] = {}; printf("%d %d %ld %ld\n", g.w, h.w, tt.b, ta[1].b);
    static_assert(__is_constructible(B) && __is_constructible(U<int>) && __is_constructible(E2));
}
