#include <cstdio>
struct A { int v; A() : v(7) {} A(int k) : v(k) {} A(int, int); };
struct B : A { using A::A; B() = default; B(const B &) = default; };
template <class T> struct C : B { using B::B; int w = 3; };
template <class T, bool = true> struct St { T t; St() : t() {} template <class U> St(U u, int) : t(u) {} };
template <class T, bool = true> struct Cb : St<T> { using St<T>::St; };
template <class T> struct Cb<T, true> : St<T> { using St<T>::St; Cb() = default; Cb(const Cb &o) : St<T>(o.t, 1) {} };
template <class T> struct Mv : Cb<T> { using base = Cb<T>; using base::base; };
struct H { Mv<int> m; C<int> c; };
struct D : A { D() : A(9) {} using A::A; };
int main() {
    B b; B b2(5); C<int> c; C<int> c2(6); H h; Mv<long> m; Mv<long> m2(8, 0); D d; D d2(4);
    printf("%d %d %d %d %d %d\n", b.v, b2.v, c.v, c.w, c2.v, h.c.v);
    printf("%d %ld %ld %d %d\n", h.m.t, m.t, m2.t, d.v, d2.v);
}
