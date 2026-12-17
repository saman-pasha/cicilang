// AN UNNAMED NAMESPACE'S NAMES IN THE TEMPLATE ARGUMENTS OF A QUALIFIED NAME (1.6.165): `T<X>::get()' and `T<&an>::get()' over an
// unnamed namespace's class, object and function, which were `variable has incomplete type 'X'', `use of undeclared identifier
// 'an'' and `not lowered yet: typedef('X')' -- the instance was made over the bare name, which no later read finds
#include <stdio.h>
namespace { int an = 10; struct X { int v() { return 100; } }; int af() { return 7; } }
namespace n { namespace { struct Y { int v() { return 200; } }; } int use(); }
template<int *P> struct T { static int get() { return *P; } };
template<int &R> struct U { static int get() { return R; } };
template<int (*F)()> struct V { static int get() { return F(); } };
template<class C> struct T2 { static int get() { C c; return c.v(); } C held; };
template<class C> struct T3 { static int get(C *p) { return p->v(); } static int sz() { return sizeof(C); } };
template<class C> int fv() { C c; return c.v(); }
int n::use() { return T2<Y>::get() + fv<Y>(); }
int main() {
    X x; T2<X> t;
    printf("%d %d %d\n", T<&an>::get(), U<an>::get(), V<af>::get());
    printf("%d %d %d %d %d\n", T2<X>::get(), t.held.v(), T3<X>::get(&x), T3<X>::sz(), fv<X>());
    printf("%d\n", n::use());
    an = 11;
    printf("%d %d\n", T<&an>::get(), U<an>::get());
    return 0;
}
