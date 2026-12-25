#include <cstdio>
struct J { int k = 1; J() = default; J(int a) : k(a) {} };
template <class T> struct X : T { using T::T; };
template <class Base> struct Y : Base { using Base::Base; int z = 2; };
namespace n { template <class T> struct W { T t; W(T a) : t(a) {} }; }
template <class T> struct Z : n::W<T> { using n::W<T>::W; };
int main() {
    X<J> a(5); X<J> b; Y<J> c(6); Y<X<J>> d(8); Z<int> e(4); Y<n::W<long>> f(9);
    printf("%d %d %d %d %d %d %d %ld\n", a.k, b.k, c.k, c.z, d.k, d.z, e.t, f.t);
    printf("%d%d\n", noexcept(X<J>()), noexcept(J()));
}
