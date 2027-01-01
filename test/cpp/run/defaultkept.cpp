// What the rules of 1.6.65 keep: a qualified class and a template-id valued and declared, a C++17 aggregate whose default
// constructor is deleted given braces, members' and constructors' default arguments of a class that constructs, default
// member initializers, braced lists for a parameter, elided braces, inherited constructors that leave no part
// uninitialized, one deleted and never called among them, a namespace's function called by its qualified name, and a
// library class constructed by a constructor it has
#include <stdio.h>
#include <functional>
namespace n { struct Q { int a = 4; }; struct X { X() = delete; int a; }; int f() { return 3; } }
template <class T> struct B { T v{}; };
struct D { int d; D() : d(9) {} D(int x) : d(x) {} };
struct M { int k; int m(D x = D()) { return x.d; } static int s(D x = D{}) { return x.d + 1; } M(D x = D()) : k(x.d) {} };
struct W { D x{}; D y = D(3); };
struct R { int k; int *p; };
static int h(R r) { return r.k + (r.p ? *r.p : 0); }
struct R2 { int k; int j; };
struct O { R2 a; int z; };
struct A { int a; A(int v = 5) : a(v) {} };
struct E : A { using A::A; int e = 1; };
struct E2 : A { using A::A; };
struct E4 : A { using A::A; const int c; E4() : A(1), c(2) {} };
int main() {
    n::Q q = n::Q(); n::Q q2; n::X x = n::X{}; x.a = 2;
    B<int> b = B<int>(); B<int> b2;
    M m; int r1 = m.m(), r2 = M::s(), r3 = m.k;
    W w;
    int i = 7;
    O o = { 1, i, 2 };
    E e(6); E e0; E2 e2; E4 e4;
    std::reference_wrapper<int> rw(i);
    printf("%d %d %d %d %d\n", q.a, q2.a, x.a, b.v, b2.v);
    printf("%d %d %d %d %d\n", r1, r2, r3, w.x.d, w.y.d);
    printf("%d %d %d %d %d\n", h({}), h({3, &i}), o.a.k, o.a.j, o.z);
    printf("%d %d %d %d %d %d\n", e.a, e.e, e0.a, e0.e, e2.a, rw.get());
    printf("%d %d %d\n", e4.a, e4.c, n::f());
    return 0;
}
